local PART={start=true,copter=true,liberty=true,arrival=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bps52J0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCKi$0jj9n9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtO3sf=mCi&80OY-x_58ePgGo-WN-Yv*gkAd$vsCg-FIKgO?@+a9qyQKxf{(iXI$n{Syjs%2`ZPzLZW#&oy>Zn7^h1Y>v*mstB$qmnhRvMT-ySfR*6cdvawLG5}|eI9B;2$RgKkxi1YQ&Z`F$nmaC~wd2M30^-n(;<?QKed)~%vc2|gRuWH>iTnu02D(hqR^^MeIEjf(hhp=$dwxE;6Ga;}_cB9c<&$Mc$Hz}ry^_e}Hd&=~iS5>C*!lcV~$nCg`Q4S~St83FtE>q273(j95qT&%jIq5Gho|$iSlVM5(W2^IQy<c^W3BS|M=5j5JgynN;iY;Fix$`|wYB{ztHyq{0ZI}LsqlZ>_Sac<-U6x35l)1`teX$yMO#e$1Y_SqalD~J&@4tXT`NilG+mb2rPvo^p)vKAFzj%GEeCw^jdG{K(xSnRQpOGs*D$rV<oqWwNkvXbkPFr(0nwP!Eay8EHSz<*kEE1NFNpb3j$Sj~U35vvpW}|t<e;evh*E#Fr<M!*|F-O)kHf@&6Tj^L7yRz{V9sX12nwN3dI0Fyann*}UMimGXmUj`+by*}J4~dlmj0D6)cr6+)9uMVZO&h5drLBI-;$0>pBWfaTUe;6z3Bf?Z#+RfnBqL?c(?tZyh!PpC$)Yl<NK8m0Ch~EjxwIf@kK#Z^w2A`C#3ql6Ikt>*a;!$I>THavQ8rsJR3IH`bxedrA01`P3e`anXem|kV5bw3LWm)>NOi@nl99x)c7;%@LRd#fM~Vs<CKi<v%w-AefK>eB@5)u-s18FK3#md<EJ|oCh8^s5rV?uzNL`y~0|b(qYqAjbR!9h`x!TKmRNJ)ZSm5(fb*vJKhf*n^z+|Eq3W}9tZE@;PNw8V2yYz0Z`@40&X|q<BuQ{{#7~eHpI$_<-D$|vM8#YvHiIPOL+U5Rk?s8?Cn-;e4ak1N-;ig$mvUTh#ps;#3ZnjNL#vTtpr(U-)|FX-$#Pqkz6E6EX%nVdh8P%B!*JwYEYvww2<IA!+4wEl7nqOAx!!1*5r15jUM1t||I`a)D!|{EMD_hQWJ+nRL=xcP}o3`;v*TTqKHo_$RYUHu)D6jMD<%8*yxYg60u6<;dzA=GaPIXK}N+>OVpK7)})0D(em^-J?e5bjp3As|Nri>GW2gVc6#5mRxQPV^*L#s{F#$Kos7Yh$8#PgtAe4<#1iG<`?IJ{s0ZowF3M+#67@k0W#;lU7!{W*OYXl$w`7^D@NAje`K>oYkI5Q>MgOgx*_f>p&aP1>h}eL6TmlTSw{KOGEkfG`gBnK&2+ei(iv6Uy3ktW|wZjF^l-qiXb_!JaXB>e-DYg(*&T+ug^bgDOSinjjx0wkINw5fTqJB1yRNIn&l!^34=OyxY)UGW9TZ8FOF7(v}o?yYU;@8DH{q1tpsHQQvE`^(>zX5nHd*VSBgb!=J@oF|nm7iU0iO{Orza*@Gs=)^@X2@vMj}T@g|0dNC%@vak`0R+*FtVW>h>c`_<08j_VKqe2wo`G_zoIN-qpBtW3S`m%R3HG+ha2q84SwmYiTQ38oQz)ZI#Q;q+rGy4ZD1ge1)N{~({Y3FuM)=fJ<gaVU9xWIv*_?$TLVS@9$*BWy+e@tI*Qjad1+s5laJ|>Vr0^kD^A`l^+E!CWA_TGIOSGki-0KtL>BnlMUTQ@0<FL-;3TGCQH3b#5<ry2|a26%<R!858TwUcN101?m{h!2$os-OU|KCJ44C8RN>Mj;i74k4<Q&Dc5i{(rUSu|hSA#YA%LFuKlVzA8Wec8~5|`#x25|LruJt8#*j;NVz*B=dz_vyq&J3<d|uFQm2-1}B3C12Q~r%D=Adw|DOCTR-=kuI{U^{d=z3`u{P8<C}J^*y?Y2SG_s(-R`!GkzTVw(bYLzY&2{<WcWaUKV5(As@}=$9Orxd>ia(Xd)+fXsa0*w?pgP>_VRCrldj)6)~k-6<KqFczy^=d12`Kb$9N5?A!B3&P=E#uj0Pr?F+c`GLj?*|?U~rTtF5o~wc&EUzIN_iHs_CDv%S}hx$b-a@j6HDepg2Kmd`nKn~T4h)>w5WEV9AaQCZ6@dHo)tAdP>*zF~%#+lqZ^^}#5tGd3MAGBh+K9zb$Til>Ch7(hd*KxEJ$00tw2qftO53Xzqi;ip7PwZP9xfK?VB5|da(S(MPEq&l&HR86ENeM+kQESx~n#)LBIXjL_FR~Rks$X0T|kThhFE?~gW@ImUp$uOa8PyvC80j@A2GMOxni3e;i#HMG;_O{>9lY+s+jaEALLvF3LMOS@%Wy_gr9<1$pZ*pj1Bae~CUs^V{g~f#9iWmqa5-|}L5CgG^)Y*K2m^7B+b2p3!6Jfl+7f%-gk-MyPRSb<-grEWQPyiqtk;y}1iAW%a`Q!sMGYY#;Q`3lQ4P^*mzy$cL5!R)5iF<~%Ed~4g-0}3Rdr>_|@?JpUi+HAj_LP5j5ib!2yi>H>+;@97lz{ASzRzF&7b>rJ5dH3+fro3KJrEY9%3L5B$>B7Mj^c^CK|X(A$___&!mW*7#_Zm?dYf`pP5)AOAIArXbx&Ig$RiICdDo!D^ookCr2K@87j0&jz}n7*pm4GMmjzywlCd-sPecE4MHukpmA>ADw>Q$j^qoI7tl#T37pB+~8b<UESoU2aZ+I^4(cN3M?BBVhQj2Qs5qQ24^WOGgv(FE*0ie6`?VT`+vs-fI3lc7pyy9V^_QB*2c<%L0W5oco@1DFhvq2$SFoWI}zXQ#yuBws5yJSs8QbP#|`qFu;JC49JM_?CTREu1tiV?|*F6$V*Ge9}>7h(?LIaN>kMmqpq$M;hlZvoV;)^v56F_9OtY$N+|W!$6SAhicVVz?OLPn&+*JD>!z9}bQPeBUbpl@8Ji@ho1HI|MvR7O;-ILHdk1;Y_YzKnke?3Tjwh9ih(5kgyjPPNG)Xo<2$3X)BVPWljJf75-wp#RUM8w1gR5pz8Ut#*3Ryl5BFc_gyS=BetB|HukPA<wS*F1&TtajlmiRH|}j(u^~U9XBR2qy5S6y%LRV#(LyN=AYc<3lbdK<C4G8Uw?I4*XKIogaCJLv@F|9(5~sUAHr;rIcUKJ|j9V+W{Sa-KG_90~r?>7kF07r)nN418RUxb3R&K=g=(l~XDc#-(qimoaLz4Us4=9r+4!avKV4$(*aOLaAm0!7$4Ge3_KHb?!W@Le9lI%NEQfriUHf<a2SG$09BO=?xm@!JTT@qBiijW3A+Ajuuo?J1457tZ_=Hs-F(fFyjQlU4H^eHru+KKq&9|-vnB_#>}k(#Le)IrqUQ9@GGx}tuuw`({FRM>QCD2Q-5HrFquf#!q@Vd7vO@YTM%nK_stjoEG}^Z`szHUNzTA=|5*#A=frKVuM%d_KfbsE<6qF(D&gmA~Iwrt9AcAG|gnP|4UdYx*u}iMXNROA~+Z`*DLcqSLEFWBfm^O5=%iqg8H_Q?@7DmepywY3kp>z`2F`2>$J(2aO;4Y2^W2kLBj&b&OJvCcdi%+^CQsPW(fFmGdHJ<=!=7v4yzBMbj{fMcRMl8fT<y>lv5nr<<TVcBiXlE-h?_jyuBo{#66JSBl@nY5Bl=+_*=$!v{tVY^1Pb|DxAcl2BZ@9cH_$vTB?tTBMxCKcmy0TSqi#+Obl!7wIlIv&bs5Lk(&4xKv|*lk9?)$O00Slt~8OBx)LKTUjn~#;Q{%&Hb({W_K!MSrUT_7MNzU(PLMnH*c09Kjq<2*`8w0hN#zu-@*vx7v%S!&m~}nN<i$RZK?{!XyUKrD^cBod<$v8OxU@acM>&Ooj|Qc72U*#tvk=gEHlh=9qb8JDI)9UR4HGmD5ecZb!u1(UO2H#Es?G4HfaLt85Qr54p4?nMaU4ug4CVKXD4{lwY0&kax;r0uNWQd#Z>Hy>`%cJwJo5H1^oaNL>mur97DBmc-GZ}lus9HAZ#I_OsESYd9eed&TQU$T$?Wki8N!CMG3S#C4bw54u=Huyn09B$};Icz+?cA@m}Y!4*_-@r_nEP8n|HrjYJEC4D!c5`N)P~<N*N1S-=IKm7-Xd$at&u%p;xQM`2Y1lHWe{ptL-$PhlZiPzn`PH|<ih#jv+b1a3uFGseiLdRV4Vy~pm)NjpT|s)W>#QY@_-t*wHg)L|gB$L#{)Xmj-UuUQ190KcW@-7a(NUIyv3t#K4;h#n)IzJe30>51%>4O2j6%PL1u#P5t2r|kyM=n9L9{r^Ew5^KiYSiLB39!mg0GGdW15<5ugHb~I~@HD`ddjTdwIsxAik*9Q+lu?dtl6qPOTsJMGU1E9l@>~9D2)@<Nt7brGD!bf)e;8_2Hq&KJ>qMQ)avuV(iOg1+s4F6SK62`>uLzGQL1E60oknBkHx8R9>`!F`DEv#Kmu?8d`Sp;`r2d!}0d4Ev-kJw6IkK2#smyb0Qz!>t<2I9Jb)TAed%}r2n{s2Dxa`S=J?=?*TnUn9=>T+G4cRUNT(f0!7f)<B(r$Nomz47)8(xpZAZq6i29H~uSeH6-G_Z;SFeiG+Z~Z?#)&9a<?0H8F0TTWnIh6zaVd-ujPFC0fm6!fyTzyRG9^}^@*FPELY~*qz_ebe`3$3b!$+C4eUak{rh`}i+;<I^?8;$C8^qQ3lQ_!i9EQ4h2tvZF>a48q_sF0`vbmOrx6v1L?dj$F~u^(&bt=`IV%u@2=F1fwR%YavGrH0&AlB7YH)kX;%4ek6vJ&46d)AQloXk@{5^`W(0E(q`<Z=Cd<=>p<(*^(v+hzNNoJW}I4&wp9FrT}wAtEP9orqX^X0eslsdnzgFD(PkPyJd*ybQojit0TgiK9Q@YR<Hz>c(vW?fp6I%|LrZ-v>gA8`o$eb8k-PTuW<JmzTms0xqXW+DrK~%X<dSjy|SL|kK~E;HVWt+tyaUF1nr2BIV+x^;YE4aKztCaiZ{gvBet^M5jWJidhJZk%w(kO-rV{@y4wp3+B~x*$)K|gxs6YZ+~l3l!H@Py)1z;x|CiZfe0RhvMnkHJmhjpA-F(aH{j@3epu_gVBU&uXn;pO!mR>Iwp<F7t^zoSXq2A21A_m#c2tB}v-X9qx))l_ahqn%XU0PP(+w8SQb$u8m2C$*Kw+B=3OM&1@n7Yf;i;$jo%3tpQN++a)8x+-dSpZDija{41m0|n7uEH3+ORIE$iB<RDRg<(5)PR&=W|}G?7N5QsVD$JW1g3z8z<8=$o6dU2TE85lQXt(px!|o|Jkt>+wvR=75|`sq1MC?%^9z0HYyj|y_+#uKofcU@n<V;6pef2K>ATjFX&)uc`<IS-*?obnQA-6EHaRRualon4MbkHONM36|3x7S=Q*O^Wl<1J9^S(siy=Kwy5bYOgfPFqy!vgb3HPQh%At@6eBw8NGtXYf|>+U~~cDz_<LU3uEjvCktapfv@{(}{tN=LZBc#Bu4MIB$>fgBU6+J%uFTW0tEzU(;-+?#!LLAjV2afMhHXt1-g>EM@eFfZ2Kjmw@T)d8+)NuGV*EltTnCdpj|cxifkmz!$0(ZKzE2vxw#D->I@dzoYv)*5>cKm<FN*wruhy&w@jI&c~%hIw}5lndP`%8V+2AnLrSjSK_8-@Yx;Bd;9>IIOL?{|6w(Csm)?IgFdVS&>-J>Y4uL>i?QZg}>cfVxQe>YK<}dbUQ)zNzubM<(Qet1WJ=C&qP)Md*YQDyEs#9^)pPsWcFLph#@mE;`1xnGCPm9AH3TGZc&G^M-+WhfPxPV3KPEN;Lt#dua|^>RbpJA#oGX>1XzjooTZE#h=VH3crxpD1jX&AE_ZPI*p;D^hkBChwYvt)h6NAtUjy=*Vk8d+)IL=kOYX#bl$=PF_Z_~wPTkg|?UJ>71DK7W3c@KtQ)x0AwquLQG5{P#fYpraj=8ev)(oT(E|b`rO2Pz0vstp_!SxL!DPU6dLN*LIKfk9=3Qqm2u%igzx%`Qy8c|OpF2(E+AEDi~e@dX1=ACRdAUG|D=@@G{v7<F`f5_hj92IM<0)0M4nj4qH07thW&?`weWlDNAe(jn~rZk4Kd5!G+IdU}EAjd}qDJm?+R_Ddh=2^XrjnM;VS7nM<Ha}u=X5qdgn`HjxhAg=S4<NrQgA;ck4TV=lpmA^GDrIrPD;-#x3IHKj+PnIiD}9{Ks$M_1uAJFTg<87Dh0Fbi2(mp)w-t+v5rKG|t^~=wRO3)6521*nNP<W(yL2chz!bEmu6{9&HU4wzW1Ud06@Oy@?K;C-rJu)1sC#bM_&Akl>AnFtN#5QYQ>`3AZ|GHB0c_u&s5Ddw6sc6)Zkj~|I5F9$54AwV_luNFZiO-Z`<h^n5a1(Wi+kYVRjes;L$@01bZ=oudVwdo68LIRr!G-Y+ae}Fg~<HgXQE<jIXaD_pB%w;B`KAlA2VUK`>;!AuYDDmPP<8j^|+QSj|FE!lBRnO{>kdV97iU*JZN>;Io82lSsZJxW=$Lu#}vb{xDcZZj$uG?1CBkJ9Rr8lV-0)EQA|zeG2g7mjAFhv6<yK^f#<4MCW}?K<V=-h$hZ*4A;cnWXN|4R-dgQ5pR{A=!nn2dLe;!o?QuarT;a@g{N7~_A2#Lke7bHl`iJ9`Jiezin%&SUsb30_Q?sCpV2)FS4;7Y-o&4K{vX>g4PP-nz$NnEO=C#A^jI1&mt&r}Qc|vl<Fv6Kjs0GAagk2~~wkXPlhy5_%S))y|(@g(k4D5=F4Kr8>IEQ=99$Oh9XeIS2T>@$hr6~k8j$NRcwleJO|H!W&KG0BIxuYR#MF33O%UgT*HalDX)ELndMNwaQ(y!`#J-37mB>;I{>@Yj6vfYvNHpN@fV8q&ci!|$ee<RTk2R4v+uqJj}k9xsQ^OSKsyML@{jyuhlucMMB^e1WX+WzsnS)&15>jfm9yxUG=zNiDkrXi*8DlZg5bRXc?2oyv#fTv&!tn}TlvapYD2Xhoc%W>7>F$a-pt9IhhN~4FkdQL7pWZLF`GGuH^>>BYy2HwD`UkTS{LQQn3vcPC`{R1vQB&N{evTyh&snlX86F0Nzx>8tdxj?uLZ4F&irqev|SER5Kuj1S*5b=;hD|ORxDq<PZT$=16A#~RS1S%`)H;csVi6|hc)m*t)kz2@C;(;f@3jPaTML)}cQ=n`%*l7h62G|IgYy^mc`bKgEHqX79MV|XO@Wdz!va(i4-`5pU&4O8ckKPuC{0N9Yd2`b=*;(acvh16Y3V+zeQi{_TCBW2d%s+%njr<)L#n`67izEf`=|yo!Dh4=QajD~VFkE$g-tY!sLsG&_Det2~C@x4hULr_r%@su>o2n{y@Z3!n_RGWM+iuRZlx37MVdAG_5R4HdIGe$Tq}&>W1EPDqp<mOY<{?kYTS1<abr$x0Eh^K$_+t-d6s)l(&BmWqF^N`+E|26&i6u89dneL_2uJzj1B7eo=A@$j8$}}A1b%1MmfZ~4zO1v>uGD>JSM;e*n!6&L1$Wz?H)dsUQh$(!7qYbYK$gPlXvGQHhRnQK;)$Du^cpO0eVoLVyI?bs`R-6j|9jdBgXvRY+um7AKA(tnR(|jed_y*U)A-no69H9}y@mNEN3hPbB;f*{ELI-Cz0VT-26E<bs<wIRoCJPE4;dq9y?t9REa->A;)CnvqfB-S5bjEUC{$-0Jbc87V(pFM{wkU0VKA$$LPaCCQ?@kj<QKk^41Q;)m;0{jiY<|xssW_lf~KGs2Ff`t<u6?U_x~*}E&le^1LU9`!rMwaLj<4l@7Vk%-Rx>W3H%h?`x*T)WGbo*9}yAC-D6Qv?xCC`W>Nz3v^X2jbOzmeAC@-Q_TI!V0`FnDG0!UAjQ-ctR6gqjY<66^F6;aRRN+6Kh3DNta7Dj$WCM~bVlaINXgQ=JviTUpmmR>}cM!Qq{RmAKj~v)PGqZmufsY$G7~?3N6l0gnrfe5X_$m1RVD+u;5hR%R<u;J2y{qg)&cLsM8zJKL13PZLnsMxR`Iq@*2_HeLX2*Uu>6~r}9_YY(;Z;zlQi+Z!j?T7=lNqj?oIP~_D;3xrttNsNIn@wQnV*Nl)Obz+bE9J%r9nP6OESn7)S##<_`qdw<Jcfbl!_x^?coZ3Z)<~=Pc{wmsPeZ&%A8QEb`lT0l5<bm^@gSI26V&pyvHO(Jz{tD`g$JyQXP<W0Xl@1x`Qcb4uV*ly{{ju=O)zy>LbGWqEKJzecSOhcv-tCAN!VdgaEc9{UYD^^hVFEuDfJ|y<CORLLB+B8N1vX;SzWT4Mw;pnlFGL0ws3|CGMV*L=!EfP!+v)6ih2(McBqmv|oju<auRIq-irOi`R3d23N24kD=FIRH)$VOl-}79^jtCw35wM#z5$|pqhEv5dub>Ol{f!13X0lA8rudxf*d)@G`Q+3}w0<qH;{kvSs2WT}C15H8A^q0T>904wKRS?8^QzpQNJMB2YNQUwASLH(W2CF`qga0F2=(1W;68N#Q1VAiGctD(w1q3Sx84CNVlGyg86LW>JMCuu=BQ0Yn`A36B(pe96t|<1~gMFV3!6J_FedH+NxHm@_GFtRGm#ZcHi2uD&_8Fu7E2rYSUjP-JD-ux@I1`V02Qr8i1CG#n*jN!u*tkmoZ}FJ<5N{~|&gQ6zXW^+7R$HEBH5O2`=>Qq?~dB7TRpmHsCAl$Fgkwl7&rIiT<t?9<KUB&rp)U8OEnfb58rOJ(1xm4&nh&W{9%wTBok{dXzX3|lsGBE^JoGaA^I+Q8MIIq#jE=pK4d{A50z7>!LAhz^~sX;g~ESIBGCi-1N|EUDr!ULO7Z@VbHOG_W<FJ|JWvSXR`sqRw@gOGq5(3y2lZ1#qm&!b$uITHqDg^k`{{_hueFmKD&eC=|xShD=JLud*)6Urx%J|1SwWE=gB5OpD?kr{v?UT#XFPz<KY1s_RN7VjMiQ<AmDBq9ovuFWK?G(P;<*02xVJ%p}*c8vOetX6{+j?M}6Ix`r<lS9Okn*v}VfH9c$OA}J=IBkQm-ycT^^i#j(im_e4y7OgG~{#O}{W<W}14tal*_d;-EGXXk+t7bI4%rHu5bBaz3PJ(wGec_d9*(MhgUB_vxFD)&fT8WGf6IHv>>hy3`u~MGVi8(v{E<QOEsv)PV-6@^J*|hK~EyAqqJnB-BR66#8u51BnB$q0g?A2+V^;-LZ=0DC^cu`<wA~3fZz7t(;Jwvh?^-9=vgDaxKTkU)gz2?Q@r-NCZV=83pv9K;L@NKXUG%2#-H&^l2LXQ6Yg`NuL@x*@_Ulc*ZuW@2lf(|G*tR|FV6WY1*$kmMZvge)4vQP6^re*{x8c+q{uPhl1Qa<w?p$4S+2B$@=Q+z&uQ$wuXC()DYkgZEU)Cd1!Qlk~}XebyrL1t9y$=I_z<rNde9n6DY7PhjThH%eJxQpbzUddb#=AJkhRr_jo`od-cmi`K<f71s|@1fi-OBBt&CT_p|L}%qy#8+V@0)QHsR4U=S!hl^8VX_&q@PdI>z@*kNz;c7GV?`YT3uU-atYcjnYl1t#gUluIf7_(mZsVLeech1?BJ-s3SjcnOJJntj5@RGCGaxacvH?ibK5WhV1gbv7l%dFIez&lx*VyK&HJh<>tG}~)EbIn4Iwn^UX}a7~m=hxyt0`4#+bnYr8~ztJ#>0O6rPO$%Pr`L7r?_h(P8RJ~9qgL?uM!dfn*%h8VmQ}g{DYXj|JZ*4M!f~TPU3KA7I5{3;Cufh7{Haf&=zN$j$F*0(fVOXOp8C-NBj3kO31hzu)47rllto5LBUTuSVvJ?2{9zQ%=sFF^B*pn6f7!TYYnmmuG_8V3m*(<^r93-K&wJpDbD7!X6LzExF9CS)SR*QDG(Ksza<i_bTQ2|m`yPzX2Gu@Dy7?F&O?Z1UCeLQ7rFSUH)Ag_;am+vsW^f+S5GT-%5)G^(Ay@QR8Fq;d{phBH1tgqpPp#G*Mey&0&-~O?g`g%$Ia_PW7!Edf12~>T37Npe2}Yy5f;#>Eb<Lx4+;TGNR;rnh^zi!&fMbK%r^1^`hqz%{cn$6w$I?_s6B4-K2t!3EYQaRd$IAb#`rNhdm&Pi8%F!N`PNn8Qlpf2RD}OuIH{m>0%U5ots&;ARTViBHf7I_5|}yE^&L(=W(iOXs!74;@Q>9w*R%x|fI=hV#E1_uIrc|(uUg_CW8%`?83jV&78X$@D6~Rd(5V7_17XOUWX+NlhPZObdy(JWi1r?+quM>gJ={7MHLe9e4;T#au~2`3Y8EzoVvHEJiK8t7tL}Vci7nddvc2)CRf@+JPeBH#EhDsl&?$B+MB4>LT_qiRASe@|ADOBSK1fRYhe5se%XVv8>KF<{r`5UB$NWoRxOgiiHObdzmGBBXSo2*okrVB@q=W5mO2J`WAndgcA2u{uG8%w7R$)rluuSB-f}JE%{Qc00P#+8M68PqmqBRXH$_!pLcf8hS=b6f)3PIul^CVH@o$NzM`;Tc5T7$DsdxL3INZ7`U^Js)*5*8Ee{MLHZUU_M23G|M)5e?uEr~@keYc&EKKjiu$-pEhPMndzTTJt-53ZKtt16SJ*>-4&=hWU|RCf1EjoR^n#?=5?+w)r{qu+}wv2+lE+pX|KpX|xHW%-&WXpAV?A@<y}cmvpa+0FK))us-rLEb)`km=%|1VW9Pa6-6(WjN4ilgSLh({!l?g`Nh>wdZsburchIp7%cmB&dY|oRs8gw;2DQt@1?bB@ZIZLlJ_DbBsI&-t&GWkXjLcAxt_Mp+X(<cWN^o00O2m@5SB!#(L&C~g_KH}Z`;bE7^(2st+?^#AyV5X-+i<R?qLrwsN2J>9IF%^V;mU<rd23mlwGQNnFfm6%x?M*t;j?|1YwBGk1VnRT`1O|vfk|Sh{nJ@T#P$1?*L**5hLZy=_cJ(xZ3s@j4taaa;o|+6iFxgQ1m!FyEA!pu()ug)_L4MBjj)TkCJfrW+`Z4*o==~2K%*JDv#)K&h#Gk)a!dfXoRju0w=n)1ZsDUXxvwS6eR)JEfNp8?n74){*<2DmeRlB;5}VaiJ8V`edGHOyWF@6`qprW0_rOSOMo|=)7%%P>bO{M7jyciNY^fDfluB8y2vlbdFa2I1pA(u`29|i2z_lOxtM^)=7+<M4a(ZH6+FOAUC=6ha(_MyDczAkS<sbjB2*C%g$l6u7Ag}lWlBN9=>!BD27itxJ>!z^ru+|X+ie?Hd3v2XL2~(^g9Qm&N6aZ%cd>K(^o1mo%3kT8JSq^eP%V&aB10L)qvu=-xR^uuVKl%$9%Iyda*5WNT;-sQ{L`F%4PiadcWr~*@3uZmStx|fbxpJW+OQeit=uZ3fad;4CAFfReTmvTc>~2YX(VOrb^+(Jv@mUbn|9Qd^>O`o!*su@_*`T(_Fj82sXaIwwN=|bpAVkQRG}z!XoK|fV~++Y<Pd?)p3=J$GN+j3St;8;n{82eUbxg)gFZvNQKYj$In(fZUVX<ajm=~lo0Z@Ns5k{BQFQf&Zyl2aeEvad`g-JT4Cn$#ogLV}`gA{39v_o9xvfH!z_>|O!%Wg{d4l(0vm6EGMb1!tU8d^lu6)afMoQD79k`9O!=|AGP1OvPgDj^XNB4kpujA64J8G;j3ahQn3LpD9Zp;ciU$b*fJMNBRLg`Afjs(W}f4a=3st<mM1H*)&Dg_B^zc|eTp3(c_to!Lr`_}JgFsK1w-&Kpz`Eu?5i2|-mWs-xLNuL;0Z=;jg-Qq^&$FsHECn5{dIJr;VCo-%V4L5w{`2?+t-Br2u+Z=s5Q=G5&L9<X-n8m`uiX1Bh!{^D!T!O>6d;=%Vc|K~>IK~mCZ|VCYp^irvEdXr(0Fr6wQi^MpUE93gW$oHr_fXVDy&<*haRR%~6td^H{!mqgp`ZniUNdy1<-dBZ66JltdRw<ClomLWeC(ma%0dl5rR2Q@wG<yaV9kAoQiloXW2MuKUS1-7*J}mU@+@_^J1K6n%<5gs^B=aw#HBLbW7V5BNL<47h`ZzB+$%Bz@L`ym;N4nRuQ<MyxJ_>Swyf6XIp_%b*LbhCE>r*zV-F}>_0(n1ihE|eaizlTHaTknFzKUORFEe)`&;&k_&pjq7q!s2sH6<7{K99njTcLBFL>)977N$LXKXuz<w+-2YM;<Q%-)4~KHT=yVeBMQ23Z#ca>>s7U5;4aAK;8ubXEc@=s~(cj0$lI;3igWdQ7}}a)Hx=GgPVuNe9MxB7dS|;;>PA;;Xd3!{lhh)064jopWjYk%Z31uj8p+#!O9(NhILj9mWJ_hQ9WKp;vS0^vfByz80Qx_O70{In=}4LvTT3Tt;z*b+Nb+(b_N?;`;E43Dw1fUtE-*q<&}^J)P(WW${sg{EvAcOF)R#fWKxaYet0mqs0soc_1U?p378YtD*4{cAWutGE#%$y{Mku+AK)U-dYthvDi?GQxQLxRZoki#{69n%Xu{(x$~N=M&m3n!?4X{fZI3YE4Ve0P^@)vD?U~ncf=zMRIO_Osdt7UP>pcI3;eOqgkg)Rg#?SM5U$e1E-o1i3vY>hzv9jZLN4tp&Q(jF2*S!JZTjBaP6o<jw%vd~WoE7V*|ZX)4@wTu2MdU>O-z?ll#Kit3fJ4j7MceFD?wo1CaM4@f>O-{CB&yG&wL>(p`9MV*q1*NQxb&$yJYZcEDhWtbe4MR=&6J)`u$V<uA|1&y{Pd{A6xk(UL%5Go}IO^fSpi2V+`{r0oh_Ok(5?uIk7Of@0V)~AOe9E0ySc&gUe7Sv1Ujf$sLXpBoh*O4`iX)A=+1uyxpL*r!&y0y4^X*1%F!N9PU|Q;Kd4P7>&->+Wj-2DgQ5g)3^<EL^uvB#IhHAMK|9GC7DvQ!+t04xID(%)38q=xs)4XhU#D~Md`FNvUUR?Rw#otP<oD+W1rEtYpcmt%OsybrClpm26};C7KIa>n-(#IsH%@QcrG~S1H2c)u3V2b9QBjC>wQFcEW}Se3<@PU*5js=-#7-O==F}OOWqFIxwCl_KcB)4Yz7G*r9NeK0-E{bO{kEe(jwt8(yss5Ey9I7v02J$Noy0;$V@p;mGIqoI-Za)8U~V`bL}|kD*es=dtd7&kf0tIJHQvHB2?G*Gcc4b#A|b|NiHm^jT#@5XlhO)nA2y9J6MXk7z506%$zPcJ<J~V7}6(<8I1N%G?){MP%-h=xN!7*1-W+T^!?=~(4OK&O~|Um&Ml%>zGnF-TYg^fL4Mh2J}|=-;~zT{d>0Hiw0OD_3A1$|Y(XMVY+=6-LOn4z_0E?(=0b-I->hrPFJGIF5N*{P7YK*B?VJx}Czc6SsVES`cvfD~SJN(F(+M0OwF9qdJIf_AJ^Qr+24^p{4cMBt<~bulCtLNixf0#rd@B36Zd7i*50V;M76lNLJYX+)4$ijD`%%+(Kw3|yS8X_1TZR(xdmk9Sd!@7(rjRyIhw5g{t;+MBedOjz6S12oh#V7OV`+1#%Ai~vrSe6^KCCd+E1(uL?YjjUVFoIR)j0}KR!3~o<QlNzkjP1=aa+eyO0Pb-hmOa93B1CMtPSZNdWi34l5)*!@b?uC+6r=)7Pa?Yl(=!A{&|`5I8H}uJt`sozdKHhvVok)$VgyCTJaqD%IOa})Qk`DNXyWuS1h(9IS%W0;a3!k4?LEQ^^&PN-DSJw3ck7&rP&5c=MTvC>XK1?Q6FPzIWYM{P1*BXxL>>k$dy^v4llO*UIz>CTM`K&SV|nA6_9@7#XAq}WQJZodde(3Gu_0o5DD5Ph`xlDB{XOV7nU_6)`MCjc&sQ>`_27-U|m+SErrex1`A9rUx#El)7RVSM+4(Y(`)#sc*HJ{Mj7Ai=|o-&8xer+Ew)-J<;Gxj{9HUBH(?Tnp$#lVB$%bhiX9~e8;(TuhUu|(u_n!!lAw#LJNhvO1UfR#q-joJT{p3S#D2R1VJK#dOnC$SCgE=mI2Uq(fj#118xi6!b$AufXLUNKghnZ3Wd^ufb>{y0i3{2I>n52si()0i$~01Qamof)RiG-F>5Y5jHs&mIUQUudACHJVZy>}edJTXwmFQfqRadYbs6OSZp`0=4l9<yD@!$Gc`ZH-)4++IGU0CI3v2yibSh=H|mrAYyD=b*V&OMsDzmyB<R2~b2i##nVk6syjyRojYxRmTs!ShZA*o;ecfJ=3aziim>-dh1MvR;bf0kAJsWg+veEK&hlwDgWyOga@sPcrpNdE?aH&da_s7-NX@;ev%qu_Do|rl4D%SPG&Ilc$<3#~47t%tKZvt_p^m1!BUvn>|58#3Fzr9zh*aG?$OW`J_+;3R)CmDNCH=?Sc$g*u6NWXCRiazy6A@Mj54n$_I%`)~~>@Ue*`tfLawl`wHq2xhYqk<;$jfztMpFk<X}KH*q?>3zAAXW-!-qQDxR|tw30df52A2S@yQE73HGN(=RUCBdW}jK`O*jf<1>nMkjX}6pFFP;@%t49}mR(mh0D06xjx`?^XB@A|kezJ7a(ERE%C$I?s=mp9#YA(+L&9n!z=?cD?ACp`0vi^bCeaQ^WxE5cH*zY;j7tiGtsV>Jm-Ln`g4K4t9mY)=)lmV4+M3th^$-KT3~s0C=i+ch_$Cd2U|V*Ykw43(zG0Oh>nge}ib|tEfu-3GbYsWF=u#L~~jskSa_bQ~|%Rr@_#~)k3?}!o(iVQGyhQBR0IHyU+odP8fOamSbp~S!{oU%B*|hMojiqAm$?PN+jX>x7e-Ye_%S$DU{QniwwV7_TIFaimVk_us#Qr5U}?5$2ANXDks-GsK!CN1#;1C+&rS3!XHsY$2?eU^P<Zj_FqVPPYX$pa!O^xz`{5hfXSUuQPw~4eaNX4&{uiC+CspJj^bNB)ox^rNnV4o13Y|#jA5ugrMR*W)y5?vC9rF|b0OP3A-_cuE~c5v8Q{!%S%I2Pv_YmaApUC}p4n$}idR@$9_$vD(EFEhCi{>sp(0j}unSk2P`!Qk*h;LR0-1Pt7Ctuts-XWVlQ;Yn`xJe@pi1!oT&y0D+XT=C{oQ8vT8g`wbDY6#hCZi-U>7<>+&GLJKj}%9iC!a;@PZi4-YI5pUfRllqMG1aV54Y*{Y%7o+~kUPL8W2!UC)+*c_01M=S`2w9#&Cmyd6@10+fhL?2oKZ1Ak7F%xvS+Cf!xa8B-Z(Mu@gcoprSps=x$q7cDI3G{UZJ%6L3K2Ni#+K2lC!!u}}KoL~en;XG)8ftN)J>uQq;vPjPP;5}5jX;phP2X!%c^U4e?!+>jp*0Yib%_r^>G?5CbeN5%bmEs;E@YaV(+_!zW`hr9FF?Wz2h{bTHKignb*&gQADfm=NTPzJf5(%bJ<UUwOipp}kWVv_mS$m&2<jrSYuCe{dqFoyy)|-^FzZ8<{Vv1tnL9R51^Bz0TB%@q14PQ*f`TfdT>XIFxmk{eBfTN0fEVl)QK-TfICLG<)5m^!~%>J-t<Kw~I?6I*{CMR5R`RESz*x!a&+}#;uF0|zHBONrb1)zyy@diNS#3jJ!C2+d~C@*2%0Hqzk6LEhi!1D8Y_Xe3P4)qDb%W(0uL{sYDwg^6rPfbbtW9G}_m^&b1U215+x6W!R=>3fH=Xe;aEK_^mD_8(2$x`3z*Z<h&m}slw`uIbk;yC>PF55YP2Hc{+<WgAV4=|r0lT5@Blv2lfs$l}Qn)S(!CwOHqJs;t+kLEvHQyA#k=*8%$j2S@8ZWHE($psRq0vs5i>B`TNB-lC+XG&vFLvS{&c*$Cq+%0|D)I%yLFRk>!-Q{VvqpCNu07tPx{iOuu?CX4h=R9ju(LwcpdX6dHg)EP`=F88xl?X*eJvWR&Yti`usSA>_=?2+h0YRAd8sBM;0A*S68{SCf3%V0SW1N}&v`8f4H@fp5F71T69V|X29y&c`?@5Kwg%*5v4v?E>D|Rg8_aex#=VjR?oG$o;{nylOjweBjwJ~fl2*gU#1tTTRMex+!ti9T+5KNC1D}37&=sBR4Ev$nunSL%1mdcw;H8-lrsRREr;9ypOFZiW-gDrM0uN(jnu;Q`eYszSHNFJ2GKcdZVNBeeQvTuA}2)#fMP*}Vka3;TrOXCDeMRS!HSd3%A*Mpl^XjL&sWeI{jy(w;Plp`HC?jTLkQCol1=BN>h93X-ZJhty~*tbB77QYU=Ji`}Uw2cH*H%uqC($BZut`<_=`C=hjHXf-{FN}=gHD2?5LAIYD0;pfR&=f}@haEO>&JIb#lgO|FGed>uQU`dB;@0Vt!`bA~0GfyN7(ftfs5$^Z5dgs5IP{didIp6PrbQ5Dnhj&zPBBo4yiqu_B`j{|<McvzcejbnRVJBIN-5<w72~kT0sue+oC;zAW&v~oPaA-^L{vzwSpH?YHb3XSw(s2i%lQy`a6d{y!<nF<kcpROgf1)g_qq?+nVl>Dd%uj3XkXP!Nzi0`eXsg|FU;&$&&R4D5eS1tD;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow?4UpyBuhE8p<lIfw4w^Ho==C4#C<TsRX^*^*pwfBI6}zHGVK;5Y5}&FZSJP2HLZs+%tvOcSw*sT6IuO`p1_x=r}{ozAs`(HXHv*ARk8iM;W7|LgZWpPxVFt$cq$%MUtC3==CZ<$kPL+4*}u*zIm%e+Biw6h~7Lv&)7;b18<w=h8KV@VB|Uw`+yE7eJrT=xJ8OhzSaFnYbuuDwByzmSrF=ScX+-CL)m!tyHeRyuqdpuD*6|ZuPtMv*QN+KA#H@#&v1|3^G^+tb#$bZ4y>R+JM1gg9NF8J{o+u^v&FN)=tgc^tR7G{e7=LFg8LT5^0p7)IKyIysyaIcb+~1KAvGg8$><oVULA$7z-r=WYhc@!fpL`-Iu7!9?!_ay30<dG}o1Sxny7O&38}kXaA0ptCorsq6C(0D0Ht11yT||*RIc5{WBj!XCPqgT>T+Th9AF9-FI7aI~$i6@$Vz7a5Zs$>KyxXt~E4@5<K8khJD-$#JZY1hWz~4wK{(L*meK&=x|g(VIZgqCQ6_XCE$crVR|}uXLs7+(t%4BFKiP#LQAUps_yc_*L=TF14yHDdFEn?8TQY2U!C9k!bb$1lffV`N>Xwusmtp5tLe)9V#Rs<rwm`OvqOJ>Fm-~OpvW{55z~G-p<~#Z>)`WTeV3#R9gTphCdi<23Nh+A7_1`0B41i*f5-~g-Pw7U)kCCA&O`+Uk!d)YSn(CgTiCT-KlgU+zH;yT^_c+-s7%Z*F{<uUo?G~Q^?8G<%Iod|Xyfz(T0t_DFgRQUhJqrYxt<x-sVhQd*G^ZCjz?h<n;5~{-a9FD;iDlomY56@FB}a7mTA}5yi5XJkb=c^lM2oy^A18-IaSc5ZkzIsiI-NG?Y=E-N$$t~o<fg}4pE5%(lAe7g;c~Qqma;b3b#j~5a{E>d;;d8!CYRu*PmN9E~GflH}yHxQC6q_D2ygHbk9M5eE?IK+E8pD6cI8S_z|x6TvO=%7}vVheu^hBg^Gs4>8C*GI@$knm2y}SXy&If8i*)Cf<L=-Ps#vksxh&4Pem*uyF?2IlkRP>E5k6Fj1xEC@HzFp)E>g2xUdP>MIu6I+H-~rL!#2hBYYIDl%i1KR4|%|2^xy>>#AFNC!{NgivRWX4h8a6QW;Ew0t2aVgD;(_i^5S^tX6Xj(`pWCT4`Z`SP^TjkZ9RT%Y&*UKGte$jjs3?YbRWG*%K-e>6-bU40~VH>Aq|xD2h5tS8n3mrE}GXu)7z!mH?v)wDADi5MZNO)+obz0Cm8~By-~HU|FYT(r}nqt)(@pJWiHnss^x{^EiR5^=J`2IcQj>$izXi84{NCM53LEgM=jM>fwP?wFCe;Jcy`bOdKrD2P>m_8ns&5Fi}Zq0sv?&3&SWQ(nuVqkmMA4Foh(h4UIG@MLrv<kEAp)eL6pR($GvAS~KAEVCuBUze&X8@BzT0$}m_6L_9oB)+wVsFj=OIkL2`Vl9*1X3S(lraC(qLoaX~m0F#Cx3XL#gKKLgcKrAFt$qmppT1Mtj5q&arG$_y<Iw-QyC=+G}!^om8xPSr(CV*HlNx;e?)&Q6+!%&%}@{#Ey(qMIT#15;|V6(Z%Fcz9p1X1WA!$HZxgoTBYgUAIYv$)7C77h{$usoNv9vWz5rn1_F1qTO5#^-}06KQA>%L5WoR2~PAXw>O+ba;Ee9X9W6r~ba}1`sAg!^D}uO!$;K7>84REU;&TheXPYXYz}0cj4Madt5U2TGsw%gQPyKw3^itaJX2HM?=!V?{2^awD5Quw&wPHeei<OY&svw^B07Rg2F6ZsOt98j~Ryfe=vyMtVHoH*D-_x00aONlK?0f3&-LjsZbSKOFfAC0Ft2oi!n~9dP6>V*r^HVfw5SK!T97@GhxhIp|0uYXHn`=qRQdOnic(O`69uJqF9&&f2=)G6V1<`wb%fHd^QCSDZ0*C7XW5@IFx#6R?bz5*g*cxfcTp3{(1~?VO=vY@SmY)@QoDQt3HALOFpI;Mi>BWv47d|*b;iutDo>gUvRO~TaV$<dovm_B#9NhSeK>TbG)>=UF>w)(*H<gZ^#h`AlNI8ZfQzpD$Ua}eA?crhz7L0K!$LE{B#)?P1RTHEH;yG*OQsHd=6>DPLnqF4)dYR5x(PCw1ZF+CCypf-T-B)n!4(DU_t{ixm`@MR2Z1Sf~MRuL%(oj3}FkooJEwA9^8X{cU_i3WnpGR-pscrG?c0WvI?j_v%0w?BsWGa+$FKIk71;u9d*lC!2ihSx`iRe%=<A<8jJE}z3}cN`535>wE<>#rVSyu=Nd0s`|m+Iu`o`M#5jsF6F`-RyO;G`OAv=83n2>Ltk=BmNJz4W7OJ2Qgr~CL_<#Znea7j`qtBq7<bR<!5J6*V$lhOncv_CMCHr2^f{kG_^xOjKmb*wd12&7kO>Y8@0B$wUdI24bNx>8|uuZ@?7Ix^HHmGr1Dt6NyMkv!2i=~_U>~m##e8^f={QePQ2Ta(=l4<F{fE9@V^!t){2FK)+Q6sj5mzNWzd#&DPLeGo~fmt&AzJc(@;1Zdl=Au-Rk>=86xT=<mBPgfACctS3yt@ks9}0>JbU*Z4z{<vGeT&&MP;Bs6<rO1ZlM<w__gMKW{o(`djQ~Sa32g&l&zJutf^klI?OK=zC>$AU&?OM#@L$v_G@1g=S|$kU-<p$DOil22<SVIkkrW462|XOuqR5>!^KcYoUkoxEV>I}Os#B1VkzqjmqcOCbfWAe5f#GD2Ek()5ub`VPk8!5XkuZgi;kj;lkyE8|hc(FyGxVsKpr_apMcBI?@O}VF-co&$%0zJ$##Bm(WErjh_m5EwwFnnjm8&WMQs*vS0kpBSp&hhUnk?Mo0aq@xqY}L8J7&Vv2)nOfnKeyHf&)%Y(7Vwvsd=nvNpz>m&z4W-iTp9*D1f?A{1+HWxq3M2l>}4wglR<4<I9NM-p+O>@-_`^u&Yrp{R-)h;Nj;p<yNvFsCjE`cZL1!baB0Zcx|4P=)qA{tc6KSg@z6PiW0igRA=nAZJAOpKOfHUs-=<3grWqAEPm4TOmr<tHiSzymA2Mr&A@9^62HS^@g;bE;K!0P?ksY;_&n$xm+0n;cqv9jLYaMMdI){*o~sw?)x~2SLbiH6TxR5r3eP1!!@lk-<sK!IKr^;EP}4)>$@)33!_^>*gS9SDlt{8Tm}N#OENWv9;y@6@PQn~APGYZ|oC=78)nTO}nB6br<95Nnd<(W2nNa`)NSdNm^7RaRwM!bMTcv2}N!>Dss7NbQTxs^JURX2U@KYR8IHqjW#diz!LL`fox?o;u$t`9xjiyTcS8wI98C{%ZTd+JbqK{7eSV4Y*jq)q>Vmg~o)_|$1a!d)_X-hY3_b?ngF2}XWjRjbo|Gck{G!wqX&ivuth|y+X0I64Fb_%1}q9c}%k{wqQ+?4E;nQLoha%)s9ND8P$c_bn}`L%fbA#|9|gv+{jv3wH$!SEPpXC)6Q0E2V9Tx45v2wA*#xyXnL%_U7<C)arvodvO#+a?AwgxyebaYX>$J@$R{siN2BOntlT*}}bz#WuMLZd$|TG7EFrDw83oiJtlTE$0A7x5FyFV;SSUZM2ni3cnc<*SgC4+;DA~(iQYnN3&1`M0$D@3k9Y=u0pw#yCAh^0;4Og4FOu0ip1tstSGb5TTabsl>Tu-Ianllff9JkWmFC<%_y9uUWp?-r792{Wl9aE6#2R(Zfx~Hfw10`&lJlsTb4m8U80_`wXDeE84g>LK?nlZ8!5~zUHDW{=)6p9pOeJ=&r9Sss`p@YSYa1qeLF~bQ2j|zVY%v+I(;yT5)~S^49&Zf^%gZ6AF##;R_roaO<rp#*~z(Yn6941DM{!1jMTRd7jnKj_7{3m<7#T=|3HCp+58%~ZYk(~DTimB-6_&4IP7(fniIHlwxSdA#0If8eRN^ET&)tvAwfjQ<RI5L(kr!m<05elA%WdwkkFM5@_mHbM{tXsxIzaazqK)<C&1<J+QlnnsvmeuC6^Bn429zFSIc*>!w(zH7bs|tD?bCINR-!D`lP~m*5FmvK-b4wYO}_7ky$DmsUe(8Nr;_>-uz?%BMTqaVTko042bcH3e<$4iei)xxu^PPb+R(ap`p<AE_c6*{>7TujOdDH-Jb1=VK6Cy22i1cic}J6wQ-HV{;I{yEN@v3U66_UFgl5!gV60Ge$z8~H9TR9^Ca|g;Y&S$5sqVBVA>xn@SaO%FBKU;e@NIj2^if1qh+1=hMHE3ml0)wl5IxkLf!i_Lq!F&pMI6K@XQUUijjY~UDubj7CcTgB&uEet-kjgZhx~RMFJy9V>2g)LaW5t!(5cLBABZ``^!DeZvn8x(!XK$N_+p{StK?YRsgB-;zdmsUQBT9MiZ|+o9oa(ynrqG*7<rEpBhOwD*3ZX5Ahw7gtk<)V3~MnMNHud4(9zM#5g%z4@i6>7A=r0JGt-b1bvW-_Z<HG4`eR!$KG*6PnnGvpEB&iAXfb2wCN|Y(i{Q$>tG6u@Wt$^b1>jwaR32{O&CSw8`|{KXLS1a1(dx>3BY<6DZujyZ6_^MYtzJzDL0v%O^NEG`W0<R=BOGi+o(FJ$xUA3$o`kef@em(-<<ML3X)bIQbY9ibwLOW^~{h3wq=6xaru@!xW(I3d}E4-&&%o7aZQ~MLduX-*-JBs438NJ+|O-Ef1t7NfWI_JW#%f-37}S7#Pq;&i#t^VS#GyyUiS(%3(4jd3((xJ_vsu+Zzb(WZ5=EK*&2%qk?9mC!J(H0h@#3MbPYkSop*QsZ*Jjp2#99Tf4lA=IsIL=>D5JgNM9SY3jaYK7B|3Gc)<SX*52lJ4fAlL`Jw`@7|sLU&ssTMR8*4Z=}RI*Sr3o&l=}!ma{k7I3T+p+fPl5GoEK-^>sbj}q+#vG_gf|AvOq*u8dqrAl<%UeqUZqTYwRlIh4dT+5my3x?juEEELaf+eQAf_-w%5$0Zd`aAsw}xreVCS|Ip0E*6nxnyBKBaiin#L3+Q3J1DM1Gk^{VRGwA2eY4`NMg7}z&8i!qqw&drutao(3Btp2kMYU84=zoAah4qQpoqYOanG{-mDgJx6ERk2?yU-TPb$Z;Ah!G$3_kv*Z%lUBIj5tL_@eH!tsqIY{vz25c4JsY*G5nU$N6fI9o(Az>6ZGHKp*gwI-E#Wk#rs)1K3Q9g;cj3rqoJCY2L7y8841ELzYc#IgM!41LH+TJHv5v?77*5nM{u_zm1-6_WID2i2lM48e_EEhv|~~I3-p*|i-`jH5htKn#H83{r)*+Y@mcFp5Q}-vqR`C|W1k={0pOj12E08QN6>5jg=|o4{XtZe(bbDhMFH$sPv^|j_dZ8hATmd(tamK}k*hnSiPTfIueR?VBnc{NLLT7TeA^6C1<Wa8%tgkRi3*uQBRybA+M2VQbsxz<V$BIi4UU3IYX!rhe?m#B7c=H8KCvihf>WkpA|-}fPv$0v3R3zSiL=z|$MR^g_n$_#3Yek+wVhQF%XkDpgD2rf#fg5YCZsn0P)hYz!9|-|_yZIOz#X5POa6V7u3lcW(~ut6QA1-y{Jy_xA}@B^@R&-PcjluPy!1J&Oha;QVZCXQ59ZPM0S=m3>P)|gj6!@hBwHuINjs|zD=uBKK~l9)*mzRIVIMo7hHKrz2gX^;wHc|J5FH@GuK>@rNxPF1TtG}JXTh;U6}7*VQnm*6{_<UPe9wI0j~l(LXdL-7Z91?~$%a@mT;3tyZQ?^H;0zN7&xLA2(wGwnpMz9yWUgMXKXVfrf)H6M#LVWRl<QlIN(dN|a*Et|=UOjT&gMeeKS;HHelfAAaX=K^?1$Cz(tj%wo7CH{;66q1s<JWDC~+uPm&XuKon%|Exj(NTTP7<_jpEZI?<~3CT=pHt5#)>$7hY55KE#A37WkO0Ty&zjiorRMQBA!xDq;Hocglb0RjIN8fGJG8dfmwgvfdgl`uoRtK-`*8iYAPQCBvSV0g`_0P6K;mey@e@TM`u0?Uh-`Gdl@-06YaHpJq;HrULg200VC`e=E-EVUz`_QI)B*k}#`0pQ${8(QlJEyJgb;P;(h{0Xrh|g**-Pet~^s9Bf&eW#ywj4I~01+WkV)-eGo5l+{gf%_ktbnT%puo)yL_n62I00GkYfW;=?+fZ_b)|38hwe@<OVON+r8!0#H$JZ<!m{X>ajd4mMON+OA~4<*Mu2~T^`%UOXWRa)lnC^4Sx2kC2p_sf~BIOtS{zGC|+-$G{V0e1Zq9@5ZU1xeFiJ}^ol&W7?1k%FvQ-Xu!RX_C^s9n@23K@i5$4?i1>)mhsWzf*_~sbok~!=GG*J{$K;3J1lqP+BFJ4fgNlq?|FFy+#M(<aY=Mf4jmv0=9tH1>=q(rM@`o)qkZj%bNOuxzH#=BIVs*L)hq>8Bf#6P-Wn@!iJ}K+?Sy?Fp}rXxTcgp!AWmUp=Q`~U@(1UQp*&n)wZn9Ek!R%T1tGOTv^n@wh1GkTlqU&e%&7ec%Z&`e;#Crq0k#%vmatL+w`JD^+H}wVJ{vxyg<M)HnOiGrhl)jifUhm=81ZR0^+A@4GM<34B=z1HV1}nXE2s-$Yv60dmH&qS7RD5A)J8tW|-9<#1iKi1{g0x6b_UOP4vxD$S5sB)`jL`121TLuqk5SZ)D?mFeG2(MoF68)}wh;wM@*j&z$2}kf-RS*HrsI4CrLAIQk|V&ZjlIu8S$zZwLP9S1oqAlv!+$DY`rtinAPQoG+qP8`omVR?$f>@B$e|JK!_D>R}EdTUdt%-aW#48)UIuGQA_f-tcAgpoU^abv8z_{=vDygY7>)J_4dUBO-%^wp~_LzDuaGKp~+Uz9tugKkKrE7MQH=iB9emEV|+O7MxAP>uV<VKOzqt9@4Fnv5l~J<aH*QJFiv4j3FsvIEME`q!8!VZ~RfyVahA#>lZfm3s%O6hf*vFe8NuFzaejJ%!Z}5QJSDfb~Z1$57R|7D*cBJyR$|7WQ4j^K@f8%*%FQD1ukxH6iuK^6L<R0N@mX!uET#L`|c?Pnc>c=Fd#IS=nV#B#6_k*p8Ts3JK43#u4`b!(cHPO&#ec5<Mz5s20B$Upl1p;IU_$?LSgbv&ip8SKP%*ilEC0PguucLy?Aw21BvNkcT@2$1+0yiyqmkLLZgwV(w*i2zLfruP?nc}RF7My-X9b=`hNu#VE$(~m%2=^RR8q6RXD9}HEX0^Rdnl1r3F?qQ0uf`iJZh%!(1wx`bKCUSDiuqT1rEeRt>Pj5%pC`f&|v;ijArji3C+pgigyc{x)=2op2cBWyLK8V?pDEcw7+~OW432NT#m#vGcw6+uD^L0qA?43Qx?&6$)4R@6DYLj1e9*Dod!buU5mQ7fUfyQA|+)UKD8aQdG^s$oYO}t5K~Swl(~=3#xW`O{+j4DH@+xGWj4WV*TOP7nfZD9$d1IZRy$6CsrL5v?|49X`|>@E3<AM3Sbie)k5U_&o!I1BqaG=$r9~{5uh_C;DknugNiz-Th-?#!o*=a%1*5j>+OQ5mhcyZupXkZnZpO{b`=>1plk5bw*}DM0j++e+EijA2&=Y%Uw}Yb5?d3EtB&xJ90_?>3W!|pyPIsc**eLJzNKpat$t)BkRLhqq9$$Tw73Yur@6}uAr0_cT+wbJS;wyvn|b6#M8XC5XNY2*i(df@y(q{Gynw<fpk519uH1N5;q*(RW!fuRgA$X32>60NsNR8-oGQO*WW^tUFo}@5E2YWHV_fLi$+h-0=VkgZE}TBiVZTn<xw!owtO(`R?;Cd7SE*;Tb1$Ah2ZLe%GS7dmjA<^amfcS93k}66&}Zj8dTB)dTd)6Z^}q^wA<;Y-PNGeIha@Emgt;`)ri?~*hk&hU9Iemwz!uIK7NWogs8mJ3QC{h|Sc)9<7i3&P_!l13=*ALY9`K6&zMR>+GKjJT8XiPlV_jK{i9UW<)KH<qJ8DeD?HVdOJ!Zjq2?CRJQxF6RhyO?}r7U3H)#ol9BjN=-Q|CL(LSLPyMkiOWQYaC%2=|OMJ_%x42k17ji8}p7Y?ez(5Xo-~bgOM$?#WqImHU=&TnleypG&kA;NAZGxilWijyA^}0}o9tu9ZN_*)mlypQZ-ConNd<Gi3z7#c%lcJ|p=@14mk}3$sJpW3-C4jO!%}-z`qG7NcGoOvRr5s<+*!`fx_+?5B`>YJax)lsNLR90)Uvqwaebo@BqNCDl(L@1VHGtg`$Gar~0QY}OuQS0ei580LY%UVn}*9ukUh6O&9svZlU{rX-;|MGa98axA_p)g0pj;_nb9YwHzR=3ENm`-ko7b+M*hkJg$AIYo~?V5?AOJ=aEc78r%ukhEQXK{W#$;aYXrT%r)DcBp9B*j3H9=pjL1bwXCtk3X|hRwqlU0#q;nRvcC&P+13PWD-#cOt}*w8EIO8qk)lEPe>_cN+}f~AM3RpRdS{VMgUU)Rsb#I^S;O3=}_NiYvj4A?z?i%{<-}y0(e)>ZOF~tcW*OCDd#tgQTKnD87}<ym8#FqYkAx@V6g;Ts1poWtkY*Z6}HX`nnUqHq(<{1dkVFsIMk-9WnyEp#)aX~wq%n^LTZ~#Bg-<)0PSMQ*e?nP1S+zMg0Y)fzK8_Doi)ea-k3xRcqtLcdsi<0uSWx$RCAs7R;Biz><Mw(BY6i?8%zO}(GUu7A3GDr&NO&!&a{O(E@a}ARoo6>uGp)6i@a@f+UCnBK1l^J0*NF`g`Ri$CXj`<R{1cL1;p_mhp~7hB<^{NilcFn0a9|@=ji?uI^5RD@_DL+tx`gFxN)0TLfLXxH9D{J!Y8nNhO?PfMqi#PRYFyV+6<w;bDX@AT}GYn^7R9PH|*jt1Y=?v1v#h~Q%4UBZG-l%ApsyeXAWvjV7p#Mduwqw3fAFnUN0zuJSb?=H=<zS(Q@WQmnMHH6^A!DQo<yHH{=3q@01zp#6yz{>M~@sUBy3*g@)LKK*ff3MhkXVSXj2e*#*nzmz1;2so?@NA2YCXL;9D*QC$2v3#y4GkQS7<9;oelIH>);i}Z!-V+MdS{N!VHK25DY88_^(wR-HmV;id~xCC+cIv-6Ao;42?j)!A>B)Lp7vwa7{VL?bqZ8h(ViQ{JWR{nRw&UPd9-Li)KiDikJ7Mo5X*17H>ww73~iLF-%3tSqwO+JrqFt2BZOuR?5$4k1ayG$leq%!F^T8#iZQ!cWxY*4kkIOX+m*g>RM$nYVeN=!mb>KLiK+sj5h353uvUMp-M&|OCbeq5uxTChi~Mf$~j8HsK<cMd97k`-V)x8dq9I%L&zrMo^UVF4uixepW|(fDO3*$gTN1bIrR<cWKv0cwh^^4}?~ezQsUf5P7MvICX4sOfRR1@*dheY4N*tz5_PW9{#mna=h$NP$T-@bqjEs9~N}&;xU1Yl`DE6%S?o32{WBcS1d$=Y_ZcW+7!2u(-zFgdcwA++1LdD6(<x;VzSkPo>y<(qFIPie4NEi7fN|8(K`HT^=Hot*V<C?j^vyuFJ?lW0)DY#K)B=Qe$_vvD`H<ZpK=}XkYwL6XeAM1!<;wNS(%fmq#&Z4Ot-3^0KD78+5zg8&o<YNpMW|IFMHSb<L}diz&YK$LfH557!mdH7B0U?omDagVoTv07yo%;OccxCb;Z7gU~Hf6?sTA#J1>3uv?c_oT>Y7L9J1`XmzH$tg>1K2DGCsWA^GiGrwUziEJSz(_mN=;JfKP$(!v!Zg0@uGo4WUUWK}yr~->N09aLoe9EGeI4E^<-AW{!DK|(F$ha33(Cum(WPeMLBPxF};hL<-1Gx*J0Y2j9LF_=~V9JOSN4KvI7($f=L(0C_cb+t*q_#>0m_xB({5_&jr~qZbzDq$w9sQDe;&qff_9+<P>EY=4{%lq@5Q?MwX4-sDnE;G;$v^AQU2cU`(fgLAKRGVR08m=E-U~rW()bn(*oU6UrOV1T58&Yz38$`kJ#c<hm7ae0&N{)&kJ0+FJNFZ%Y1dLjlvssP1MD3-kS(U79D?mgURx7Bm~np;*f=33u5`MB5~s2xL2r&ICKvy$zPB&94!}Yya{d4Xder&=RPaE>+TRT+WD`}d+R1IpL4azT=$15Lc5aL_gEgrVS=?jh2=P+A5iyKct!4gKT%fm1SvpeJW%piZ!pbZZzK?6(;<D4B$iS*BcrUD&ld1U8Ak+=V>SnZX3Q4Ye7(`b)+FVVg>`&Lu5jGS6xOj@By@IR3DPt+a@JOLK+$;6Hr8*5WpE(7EPtkM6W&G9j4vlo&R98T;L7*CMTmTmP_#CdMhyYHk8K`+~=Uh@vk-m5nQ>0|^)4CJFcZ7Qc?{-S^m&@@!gc;gAMtak{onY4Ywba&R&NkF^utq#4&yZ>dA5%(JO2@n!H<Ci;7bOS<76U9J09Mf<3$PV-p=D&7%}Lw|9snHx9RL%z+_fyM8!4}Q$;+XQ@a%n|f~i2I!Spmv!Qc=cKLf)|+LE`WZJg7`#GG7MZVzdtXxrtRyU#e)IMEq>)#Z>URndhYFRr<@&q|LWP4g@nYegAV2*!2A;<kMZJwZ>H)iC;QctWm)MO}s`Z+OBl7aI$LIH<CvZyVAu0t8W#DWsHXI)d;-1y!n&8xC!4n_S7wzdG(U!b2vYLu3wgnz|2BV0tl&9HYWaSkTNGjRQNZ-f;tFO#NzS&sGpIv}P|6o5F$^bS|AdX{wnWjg5u)4lveWO^EAk<uKB?JMdmNn6l{RAy+kia0~K=aEsTVQZwd8p}S_kAs$<Zx2q*6^=T!g57tkd(<E)uq3k=Cn%S6aA(NTU1fE-P`q_1q%ZS!}A~*#rJ6d!bB7We)!_Rn|?+qfdWRM80Cb-tFmO``^ED5;I84b{~VVJxHw_W5^b*xU%B?uQ3`rl^n$2GjwUs1>crwEOw`#!|!w+ao4J9H4Lh-?Si+2Z=M^8`GiC!=SU1E%u!><N0yYP_qA&Bay_Xl=^o7aK~Ct+`?!f7!;Wpz1gq@|F*mD)TE~M;GV?TOi+0R+V72D4KEEDB$?>4>JNCTFRS<uZ!(G2UlU3gFC&Bpy$6DNRlV>`?5r(lL3a1!pr*f0aPZsBqJ01R{T+}`x=IqXN0kb(<~DqwpisXEKYG}^^FS>YX2V|A;?0^^2Dh5Y+n3*baJ65-2%0R?Q2q(g(q>oS9CbBXIWIhM%P$>SYThb43?r>7j~yJc9wZcV5jTQR8m()>wDd9#xP1}n$$j8VuEi$m~TXFErFxSg{70;;@3MrzTZXzxJbVBBY5-&3m_^G?*6~JNbVM}mrr=2H)t3DHq2_H9$SbAwKLeX%OSB7brl>}N|&wrEab}lmr!m*Sx|ZdRe-d2j-#OBOT^;czc+SWfNMTj)3uomYsl@aA@Fzn6KnC4{}u$bSwOLNCg#kX-c;*;$m*K>nj^mtPp(Y@N%mk=7P7=UmjRM#gOoC=tjU;`?7NlYZ`GQ-h(@tfXMDwbXaR<g70N)RjSHB)nZne=f+e;T=N)_7Rqfgje^Ln6d<GX+;-vElz|nK)&3K`hDojCj?jVSBmCbTdr@R?$G!!iyO4faI0&=g>jUK>^76TRde=Rva>$D-ERdlB`&Q7NYg#_N7v$D0p%$A4_s9i1yU6{LU08m`ZHypHQn7!Ft9$C3l3SU$<#Dil|c`byHx)z&M$6KQcH|K-wRgx#bU)X~K<dHJ3OrWoSEUdnE9E!7O){neVM}YYFVC&4Z{P|%*)w&HIgaQ=O+2%D(v;<1xK_A&7-4GD6k7PCM1DoX(E(7%;1UeKJ?3BASAWA^Ht2r<rj(}wT=*)(i#QoBxLNLOr14(TGZjlK{Y-YSxvigdUNtrst_~(;)1VNw{F$EMw09If+3b3^U;Yxa$PI6o~05<?M0HSt=;rv4R8neR4hmeA`8GhEAx)>JmC~3;<H*k20^DCU}9EZFRA>O36TSVJK)Jq$)vhoc9QBM_~l+wOzG;NOs&5S8fY&B#u*Sp-?8BUuMGkpb;mwi7a+$Ic(68ijO{9rJk1uCRZcsvA~i$<i}+vMIk%XZ8zkrsb+m|M%j3$Lh2BlC03R;Zirrso;kTDfIcmSQ<!XK7b8SJ5VW)O<Zt1kFnl!3E9YGtEwf=B|+~NWquL8A3uVn?RXcj<exe6f6$me_Qv_$MpE`xaDqB4TNu~(;IR=v%&~qpnWh<!$1pHI)mU+S|AyYNJEN<h=>MBS`0xo&mV_4c&TC69~iaz*7oWVJn&IS=#&>}*rL7{%t^6n(h}ghHtGok*qw<BBoA4DKm}VEQZ^l1{uy~Vz~pCDe9hvWxS$P=2<;4Vm-YmBB&GTC<~>xD%EBI!kOQZPNIxfh#Ds-qf(WD}XiY#y^N^aO<Obr(Gl2!#5)O9;N0PIQ*_6VE-HtLei3)&y!**duh1id?5A)(@9fr@l4Fg?cRYvS`eHi#W4-TbYoCSkHPr&-m!+II>ifE+pE3oPJxm-jLuoV&1CgLC{5mC+wxI?V)P1}?94?FVT3(|k~Kl>lp-T6PIoKGOQ*g#~y;t~0Vg3`0kc;(=|6Sz#gX;yd;*C(NPa$QF};hz^^6X<!jgkB9PdJ(o2nT#`Dr0BV51ECRX@p|evaRT^F#tZJ-H|P4+_;0?gP{<R{W{P}>V>k$>4L7L$8)$<^*w50MR+i}d6o~bZiPpQPbv@uG{d!LpuS#*>e|q}@vumHn)Xij%tsb^ngaw`=7urc(Y-#3whxh$dG~SE`jWX5p3~Q~=oz|*6|E#xNyQ~F&>oRg(gwwZSnY)_h!y^GYqb()Ap=N8_=4=6RvR&fjmOht`Qd`990Pe1wo2%X^!@I!xduW44cFD62)(QiT2Q7I{SkxkBbh`;iKJ)e<*_{uE60#JV{|qtj>tKps0%dS<=;2();nq7sEBGB#dN~5bxOUW6@$+AH_suHIMuedow@S(j`3*3><^u6&xfMOBdwTPu_~ON@vtuvC*sUdUuEQ3)+X6pz!SdjsIqk^PyzkS`K8ika@=hq0G{ttBWqI&HFp|%TAWReN#@}RR0LHVCU*?%_cX4c4@l0{9sh5poy*T6hh+&-sl%nsqu?`378t6&(vIaQyIH{gsqpOUT1VBQ=e*q@;8=sGX<!_4BX+SZMry-xaU{Ke6r3>LejOxRH79AllTF@w{It$;_a>v^2oMOqq4==UTYmK*bcaU`?RV1D29b41Y)Rf7&zZ37|mN@Vn7{!S#n8klaB0<FAzpDbMK*`+^(4L<eiWcrI9|887n)4Q-Zr#5>KwrjJ(!@h>hc!ZrF7n8c-R=5KgJ@BYp=N&s;Bik3c*5Q#CJTl>hU=vch%XD~D9f{Or5EC_uOyS+#{#kD>udK>ks-lMXzxt}L_~>^31AXy+9!+Ct~!e<Ia04!-p2<6S<K4k%=m2wr)nWmMnm&F+OEkYKy|B;2mrja2ddaQ=eJ&K^I-)#!Sf|KswFU>gF(1%9v|VwP^hPs(7|JX)J%sA9ea==tjO1Vdl2(>lBPRQm0aR&$h_kmUj<je-A{jzvUGHRK7%tAL!H(58$zg6DsvHX$S)6cYZN$vvkiPbodtf7s{t*k{Y{yfnJx$XR=KiGt?TeuO6k1<;Io3pK97TH%@vqce#2z|>NE<4bReE{<J>v3*VwuPCh*JQFS2O4ZfbaNEd}?J^<&iBJu-0KzJ^Ddt{J(kqm2=oTo0ZvhN$Ftt9BXG>?VSMK!p;uc|<(>w?g!%n|3UyWzy)@p8V~c^N3RyPrtN$28vPX$knDSi5mPUo7KekFaT(ECaFa3wp)aujD@>{J#XyP<JBC8+%dmd3>ZrKymRgrm+&^2EAh@y&Z=i6$R+$hw^-;j8%#Mh4ED#6bE$DYii5(>`eBiaU$5P#$YW*S1$lUF%le+a<5PQmI7TDl1L-WeH@IC{9u)@<1UDYZt3_S6g661ncl>g{(!Y7G<gGV*S;oM}8GyJ#a_yjAQ*JD@i*78vPxyqz76f{PvHSmfUdJl7@A$Z>syJZnRT)Jo1cV`m-4dN|(5gR1sXF1%Xpg%1f~04(=1!E}osg~Y$90=N^|oG)m$-owfu&ka8n&24KTnyuWS}Q-A4stXoLFw~0lgE&F`M42rS+~es}A421zHrfO20q@;iRwrl5Be_ji<1(kZG*!5T2iN^*lW7=jgVia2leuUPtG1++YxFD@1p=Nninaxh5B8i50URyZ@+C;Ny(fDckAtN$HZ$67{FX*Zt<i_w;6}rD76**>`wJD8EzOiy<!0-86-oEc$nq&M!-uScLPIualE?RXWDV-#g|X<`v0w+Aai8*@K|gH#YW%eZWQVD_3!2UA7MRN2gJCJ&>lWO+sHesM4m8*suKt82+Q2e_Dc^i9cn1AH)!kd5+}hD=D<<`T)UDw=$(N`r_g|p+E|N6FO^Cdt(>QZZsXdc~`#3(oZq}oIb}F<hB>jtfmHpJx+_;4yY%Evp;f3&LJH_QZLk{3z$%P_=lHndZg7CPnZL*#GnyL!ESnwgg=TfMoR*y@4NeG=q~L{n~tNJjOeATF{^<toTvXb90N;4A-AGVrb04!dhDTf^83XxVvR3h{*_=>s^LTZ%o&l$^H9>?5~o?^+=xQKmNydw1LAF_RIz5dpp?hyz?uVGs|eI{l8_hE=%12GiQJSH!zgh5S{B^PNQ5LBn58Yp4!rR^U=sq8xbiq#dm)%65F5uUf4z!9uv!7^l>lmT;0z3)r5&NAa5Z2D0L}@`0LlQz08ut-8_zS_l(?TDG8IAAvyYU<joBx9)`eF&kf(WsFy4AdhPQk~tN{Hv7ftxLp$X3TVUUQG<>|}FM<kd!CA(fpxda_(8}o5En-VTm9X$UNjXlE$kq9;pOfU$^hM;)W62?`0nA&G6Yor#Xn3g8u@JH$P&Ku)tv$`>mN+XUoMnNqTOUM}Y*I1m6%e~kL&P^o~+}eR7A${1?W=MEBh2aBW6ymfxR6?;<C9BnAL3W{fB|$_2m29N&ahM(KdPhE#NlY0auL&i$O_81vM?r=*_oqrF3Qa|uY{oSTE9r_eEO~XEaSf%UFs91JiGxVUm^ej^FhX8ZqLLiOBE;Con~^IdO^EyTlz2!sW5>3JVRV9CL(X9#%~l~{H9F96Q+n-dB{DAA@Qqi$mQsN|@fuR{=^HfGzBGMBf`|Y|{KU~+YHbXm`e~>gPNJV{q*(!_zemkP$%Rr;6^Z1jwbxGe0?L_nQZ{uZ)2L$hY-l4wrdgW@mm%c&D+Sp@ODW^ri72mie4@RIkdQG4md$|`ATl1&Vkj&-F)!EsS>FpeDwl{DXC+IFFhn>{%v^@wnEjl5sqiIw^11Bw%N-;n6Xjf;3l3|RqUlC6h%x1MRXTlO?rgRvB`?^Z#;^J~nn@HFiK6Pa=tZ2l!PCsi9;uPiELc*m*T<P{lCa+!2_Nzb(Yz#SY{knk43BuigR&Ouq?N?xB&6ZT;`<<Xcf<FLBsvz!5%cs*l;ifAdlI7}#P&f&N%53;?}Qj48~JFRI7zbKM2>wmDrl^+d&UGc8_z`LPqfg&^m$Fj#fBnYUu?w_@vki5gFJO*o>B4<=?Xe;^D5$uj`^xnQe{&?p^)RtH3?ZGImXS6@GT<N*wf4AF1Ab+n&HSsA@8WpYAj@&xMRACt&TDi)g^-y9ZTpQp_A$s;OHxW9Uv^jknl8iKrWk@_sAvsJ|-UW7PDIV1n^83E?NYIMdFXfA)!vH787YDXQ)8uAkeG{G@-d1dzkYsPDU~-PoR||d{ImbKx&vYixZYMd1$^Cjhv++I~s?Zr~|k|v+09^5DY2|ilsB!D3_fB<4_Zez>=sig`_zr5+xZn1AvGjgHq12V_AB)VIn!Qr27kfM=YQZWvqsBA&I0bAH1?oNa8oNShb&_3t3FLVNkkzPqz{N_J=8?r4~**o5^DxYL@J%K)6jbmn_(uwjrWuVMqu)j?LhTAgqy}dUD1hzd(D1lBfw|I^iHUQb$29VE4DHx+69lz12S<zwNuCkJP(D@D7$8X#Urtk>92T&v<L~j>+w95}#J{_E*qD1>a3pT(Q8afp%23bk{}vPfqsv$S+A?2cB=$wcwjD0t+ELr|!ox?*~-bu59+SE;tz5T|_@%$baoVCr;*?&|cYjh8w(N#B&-^8#=>33LJfv08CEs)EFR!HWP|p<^M0#gqabZm)rW8qX>49d4T_-b~WMIg3{ev-%U|)!m<F+OZiN%eGJ7sTQsV+jBWlK9P#nao0Go9aSg8B4{Rk=hYl_mAy9+xZpp5UINTPP`=1@63Q=jR@s4sMi)relJ-l8vkYkO_4J^_+&`C&gj@Q9DcX(Wg1K1W+A$Aa=2m=FyXF=$pbTHdltkQ@8F&h)y`BU3dh>J5GQ9mEcV)m?WRAz9LQGob>!+*p1T$r^?lUgTZ$g~odu=<kxsKtks4YLeOiB8(@NKB;NZ5-%hmNmBI#T}DOpQAV}3wuBs5rAV}c3mI&DBZEJwAART4t*SacTaz%YrDh>SF7pY{;%HI?Dw!apbG8^{Vs`I>&StEmI|v;)1qrde%itsXLe-GV@FAmYj<ZSJetdW!g>U@vakjhE+@Eu1P7dkN)H6)Ae^oU$NXAA>g&Mh|9|<7fSSOryIak@o2w+u^Dcoa>-E~K88vFc2Yx+ZXyeTzTE!e#t^GlQL+{Q|meV)Hf`RdR^9p7emp++33%&sZbf2NODZ5twtH%9kS9r*|l}|0HjI<QiUxMQSxU)!A+en2=zu*^O><$;>bxzBLoE(qGpV906(;N%L+-r9IKI6?ErD|NLK!lCopqD0(5D{o>WCoK2atUDSuEqD(a(MEkJoUR7ELIS;q^k)Wb!z%ezd2)`2x;7LJ#fjAajjT-HhHyMfTkPuglxtUu>SlTbTBM5|Ih&P&nSDiDn89ol(9`Ch959=eI08R`evwMJ!wOBDb>dcX+D=Ygd7dvVz}41m(v;K%zhf)w%joU1h>E=?M#cCLwDPt2beL^#0RsK5!xR${<&*@5Zo2v@;tB9>54GpvwN8Xq-VvbwwzxeVI*_2=p|GvH66_j7wNz=7x60;`_MYkutK>$n4=M%6Clq6v_Dkwv~`pHJDc<c?Mv{!5(ccWZbsr~$qKtA8toR!sl()(y<LTy>*TVzx%;q@&5@SP9Q>zPT>AP=L1AuvWGadr#DX|xLq1h4BV?Mbj1OC%?|OM<mlUgu$2H`0;k{U5JDs*0I*Bw0WtdC4YFC|5#cnc&r%dH5b>qCZhO_xkC{P0QiZy<HXFQ=trf?vW0-FR<J)&;uMgaC3ma0WVg?c-`uujs3@WGb3rYd9?uzyIlKF+!(LM*P!-nrVEnnAKBx7SXMlYsPm<8RxsSP2laI?8@HXgb6FQvW%EVaAHeWMVo-6Gt4=Lq=I9e%>W`{9|n&lv%(ug>vO6{ZupFH_BWRAAC#WYfk<@3oESF2X^FbE>)PC2MB#C>DWTFAoo3wMLYV2{5{#3tMW?Rb|#z+J<dh4sQ)d8?O5h$1q4XJ{hX{yp@OsSay#P}$xmUDMO-VJR#Ik1;X(a%K0!5U<V?1azxCg1CiYX$aa8G}!8(yX{$1uM-H#O^W{%G&of*T=7ph#zTj<sr;A`QgTkWTxuSYyu%K$hsNUwO-Xc$gazB8&0#{7Vly7Mcx4TJjn5>-k8WYEXhP8mq#GY*1iTL&svR5Buf$;@iAT_Po~R`K2wNp&dGtx*SB5oR%sl)duiSV-@hHKFk8h(a52DFgsT(aain935x8t*5Uj(=~)pU7qK^6gl+YfH1ch`y*ooPE**eMIM>sH}Lg%9ul%hG@U5TD(_EENJrC%yFkp~hkW<AIg@^<2^h-TOHTwuRkjM)Wu{a?YulT@m)yI!?BCnJ+0{5s%Z7Wx;fjc$2?9k9ZsOgg7{aL2nSyVVN0xzT{GT$_M(7r6;UI9(`)$>h<d#M(q`&P>D7-8%eNqPM_!&gt>JwDp?*`9EVq+U4Xw~FB*!Q5Qlmr)&!t>)O7Kp6}62-Oy#=uBvz?WDwvk@PJ6U*m`%rQ&kRJJT2zHpsnRyl)cE4##!V?eIuA5e5NizPZXrjGXxVw6N=u>-F#PO|nlvGr~=+Tlq1<)(9o#muh(upA04VBG*3d*o?-8vs{kDm7~^YR=6JINl{U6W#saEEH0jBJXt)h>k|*385V(G|+Hx;xZbP7)}sRy>-KS%-v9poo+NaTn5*_qi^BQ8z#c&xe)=c7|cI%xUUiDqP=#ltM0-CiOh?DzGwb$DwsnUE&gHSkli?ZHblHwSg7NTWwImIfGZ}a-sHYK_zTjac)il-N<ZxQPExY3k%~GC%#yR_<Cp=!Lk@cGUUgF|UY^^n%mJ}AXpn-Jh(|R{Q@%)(RsQ^ABz17GnFBp8$*-Teh!f^T(x7*5Ihio_!P)t+5OVj~=ei~^f7YHS0Qh9S**ZJ7WKlfczKGX46)#IZ<HTPQo%7V=F4N8ga+!(M`9J{dg<ugpZqK{G6l9gmh?nLiKj#3g${MD4>xRqfl}a3)%Z8P$nuLn&WP{alWeCd8`{qcaxH<_Q!60~Tlxg&m6$<c*@Qy*=Oc*|(tQ)L!35_1opumDl!#CO>s0mlR%@`|8K?4Z}%&^mv86cL1)3m8Q)5MW#=}b-Cug)hzBeL<q3k7)-&u|<zH7i4O7*Q0A#)6H2JUHw<p7ibPXb-+7s2i@@*nK|>IAda_<UsJmpx#K&$bz^NZ!q%euN@!w)3s+q(8@RV2JL*fLKCDjBfEFzBJ2D5Z+#Lj!7qFHO;S8MTk`185d&y|;N^5%5yt!C+RkI0=$Q$#P_)LXo|~`gfl`xy<%fWcB7CJdp??Gbi?jIK6~o@uf)S>3AdoR2p&0T~C&zhmZv+7NMlV~WP(V<Zq&PHBL2gK=Qk2xpjadP5Eh?j-oyw5*c(z7-p^4*$4thHl8#-z+M=*<$W;SH6?@~df<^rG!hxIHEgpDRsd!zoETDcX_>#0l{S_Rp~i7op8)=>K0F!oy(0Kr`4cR3u66A1ygFKuNPWSsOS6!0TwGIqGWtvlQ>(k5_#K99PsM`qmW#L$1-9#`>J2;t-5M0BX1_(d7T@RCqs=6C<O4u$F}`@$oRvAjMA9BQE2lt8(4dx@rh;sh;+5|QRZKBuy?(4w%~V4kc?d*9aPZ3dkId+Yb=MtH0REmnTHj5eJ=i8@3j6p2?gS_^<GwuMT7b}nHL!AgQsc&ZuWIAt8gbowO1dGTjfNKPa0w2tt(R)!Pl<)-r(d-NI)SATt!{ig6}OK+-%qzh<CpS@AUO+yW?p1GJ02r3aS!)=zh($H5f_s2P1#1lger&yO^R*C_p0^ud{68Lu4u`{cF4132RfhN;4%7;69^08C`#}Yh@mn9C}UvY3hLOT6g^N=P@U4*zI0<AYvs%2Jp_k|WMHYkzpU$U~$TO?4#P(wq(fB}`+Q@T|(*Q55yPruCI$SUNs(9b!JKo{jk6GA3G#QXrv|MHl8RH%V#9~Y4RUxDO)ZoXHkKk;=6>fl<pjAHwDhIzp<Bqh0Mi~!7og>VCeHM3J5<v#11e-%x}mFf$7w|9Ed*4xWf69fx+)My<+1{hM!&~FdObts~+)uMH;i6rY}@ymcze~K-o()0MkW=P#g4RDaWdle*LcBVPTdmM)(8DE=~dtP>9ZXuf}tt%f(AO_z)56#g`ZIf;vv3c$d&=i7x?h!;Gb+r(5u`L^ht`;s$+vl;$6ncj?94C!n6VcYeV1Zsqis?xBFi~fl*v@>W;P^`A0(TjPHKV^F67-?>?glzq;cc4?EU-y#c_t79L|KO==tiG4{0A0tZVrYpHWh~lrpV89D=Kn;WByqc3gmw%Nb~-+ObX9re(OVD1E1mtWDy#k<2<yAuO+t6i!$#btHxJtFizRyLo}i#BwgNHvLwN&Oe7bbaT}S)@cub(pE=p$(i?myg;<>ce|!8vF-qpn@JoaR0{er)j*Dxdh3}--r&IW|DBnlGQ8~ALuu~OqLmuCZ0`xxR{rK)O{Du}^O5GX(P$(Qp0@m?^d`OOldbfa#xZ)(ZD(PyWf*g+?3PHl8ibiH$0k1^HbV<vMLF6C~2SK{!wdktgg<&n<33-FypS{abju$Ph+5MLW(`T)+i0Bi8s%T5pr8?n&WiD*;M<??}SR^hDyxI%kU@CGX;G*TpSGLDUr+)pXpKJgN7H=eO=%n{nHmZ#0^`*sBaGD1PLYNM<P7XLr4QY-RDpSJ<d0FrtklE?|`*odMBz6>YV+8X_;vmgeMeSYv-0u-Z-~$QXGA_y<c%CnID?Cr@zYUm2h9<*<2Sah5D0Gfs80IKQ*$=9SHDir8oRtTEiYZ?VAQT0aJ17A$At*A|pJxr7nL{5T^U_T52trgMHX_KQvW(0gQ*>>XPeO!i?me`%P`ZS#C8Gi5*SU16Y5K`qf#2>wqBFg;4e-~^sa+(bc*kMD`9Uy>j=m6mgA+_B>Lxw!Sxu-EU%&1O=&u{lC~xBoTyh}I58}}*bbh#e4hBCNyH9tHjZwaG8hM%>c^R=~`;UErUDq<u2Ic{Jq2_04p3E_C31C3VEh`do!$Oh1LQG|ek(9iHt=dS-fG^`q8$y4o0qvC~5e63qfBqyXmulhxD~yqjx$2A?NzQQHsoMmz*gHW&)upfKQiHmqzz0|ZHhw$-t2<<*S~ueWY3;Vu|2ip;k2h!lt9Tp8PuzWE`TZ~~gOmcJ2DzJDd)Ls#Sf~MSpdZU#=&NF8-9yNbrZpva+~_8Ym{FF#3;_%`pq%ndxXd~%ezaA|0^}2wGWi<2x8s5h;?%oH0mI)wGKvGqH(CfB@K#NW7tjUx(@eUOnCv9FJcxwKU>agEW$-#_43Y_863pWj0!<bH)zro)Ly%>h?hXmpeDQoyE~3b!90Hp4lr2Euj>c_t;Ze*G7nue*fC9YUH%bZgL<50nff|T-^oxTLv5_m*t+bJx3Y`XEk2I0U?(X82T>0919K#p`VT2d^0<{9C0v#3|hG(Do97g2t+kf1`t(8}Vo3tW)3lJ1<`pG&t#m7!btt7{FoXK%49tl9Wua#6*cJZZjzP7YdmBRDU$zYZP2DI<W6~tEX(y#tOKSM|h*DjS0&rQ>ZO=Pi5C{3Y)1T~S6pa7tlZ))dfB?WFNOF%#|Q9+t)3K;CIA*90A)HKZs6B7yRbp#hcfdxL0fRgd$xRbh(OB+jVFHo3FK>NT_{me00D3erjUO5ZtN=$AmB}j4=Y=$OiauvsJ1aw(+^m4IMYdQ0TU79r4ZLL(ED5ag!bx%-OAeL<1)YTHbH&aktps=a6xnhe0v8FDrHShYMkmzs$gW-Gey;a){(x&RIsGtEuu0S}X>lLD50ErG3@_2Ooy<+6<q5uE?x;M6<5XVCfy8MMACRI}tte89|Dh8kc5h8<z3MAV}%2sx~Up@$AJdis*K%f+Box+X46I~%udLmQM6mG=;5)%{@CM2IolRV+zVL~ynKxM5b4if}SA|3_QJY75CNlzh!m~8N^t5>*GmLPz_q+-I>dc>wA$vyyL!of~>Q%+rpj3Y2ibg1wM;r33H?>%LUJD}(=nb$F{nxY)gFm0($Sc>Ee!SF#t2H!XH6n!NKkc-Fvzm*fB=RGilBE);oi)W6fBu}UlQLhISc7zEg9v7w!VPKnFG8OjC8ayT>>P`zH=vcV70Skvmh0P>fC>%1v!vhOAJUS3EC7oe%!TNs=r`PpDWQY<2Q!6E82bzzX_ucwZGL&pSAbLCb9AeRs-WgkaJ!H>RhzZ41Exy{X&7h&8Vh`W};#s{qS4nR`Qc6S?9o-%vDCZ*y-=Lmu#hz+`8Cy#4t1G^GPkv#=jzt(VP*XQjIf$pTcmCg5mA-<Pax=zbo_VTuz?g&)M4&(d3NGkig2SUCgN6by)O)W7C1kL{1sV!?fSA}Yxz+=D&{_d_2rvN$7evru@|ZqWovyu-wisVc)tf8cQ@(eqdFM>sYH^)z5{(%<W$TF{<>Iv&b*9nlW+4zL)v5QaE>mWg^-`&Km3P7u<0(_`XyTPVN>OGy_dA-KbIl<P%e&CAa<z>>Y^zIjc}zJHI87~eR80m{Jz59H#)El%?`#%Je<Qm%kyp=ft_WHxEydBZg>hr5Rw}JTaiuTqOQ`XSUfcomgtrYqvoe=gr<t!jl?a8dBy(KN61gWD(v*AMvlf)1WsX|n6^SU}2x1~Idl4IDH6Ias5l!U9kDVF`?TeCL6^v-!e|%;X^9Lr%%tkPd7fSg5MLMwqvM$sib?JjsyhM)DR01z`vJo3uF3wfrKj`%=jaZ3B>d7p+jqDdA2oE1^34}RU&+6RBoiJ<6jc+ongu2Rj#Z}t$V!a(^9Fdh1ezPZ>9a`$r`=YKg?Btbpp2>USI&YV9y*7m5{Ti<E%QYV*!)YbMGaAh+9zJ3qgh)_)_>3*QIOb<3B~x(4^__lkoI2wO-;)oB;ij*8z7ow7omqm3AG+4YEp$yw=ln`Wp*uqfMB2>%S`A^|^!OiPWK-MK=znfL5aJGF##HW2ZHyDHROStpi$k}3>C+TNCDNf!pO=i==SnW?v7R{4>_A%OJCKYVNPYw(P>OWcZG__--YhA<+cz?o>e)%H5~qzw)!Ke&vtS1Tb)1Hb5N<ZU9m>C+cb1oMmf2aH(;Ux;ew$Ro6H-+0Y-YyW$Y9l0yKR(i8pbV~hSPCXx5aLYFm#2kh*z4aX{Eug>$=>hTk`X!N2_eK7o|q;Oi>xSI*@Z9hg!uk+9%`i0cO@lVr~2zCK));57*UcD&>Uf{19&eFMixC6FH{BY^V|8jIQfV%86LrlN<(o*Cl~eTkPcK$G1*?Xh%7dbIuC^f<n0$8s~8?3*>N|!zrAL=qsO$jO;M!0dT^s_kJ(=bWb;*rOG^>)tVz37>$Tqy0eCik;5RiHcAw%BQAO5al-f_<|UXYZPhnpi?ft4jS*8yN>;*+VU@0x4_fL)>E-+tb-&`FrfEM~Tt%u*O?ugCSh7=MD=Rkz<3iIWNHBgzQQk4b@NW8^)D*=L=Bt4ctrq%p&N8jWnU@PD$|oo3H@c>@_F}9R+S-TNO4MJRs--c4z9SiJjh~H&csrI7K1tE{_vd*3$#?p6@kBjYznZd=rY~l2x{)U-n`Jge5LYUR9rhF62z^Ttqx}PVwjIO{-)91Lo&c~O@ajv{RvA7p=!r@|AWSO{{yotu`$%4)cbYmEEhf#FR@=_!8q$$rCe#zoY%3`zbPp2W0fCs}$$_@5I1-io)g7_#Jr<YF2tynYbyIeq00*H)h-*UFbrQnMH;o5z9=XN!{yw95O!Q)0aMIi%<@s9bJ7WGq%zTfwZ89Aj4U6l!?>LXXUXXJ+oZHq#oGn`9rPt%#a~sE-l|<s_(|n?oLzeNtZbp~Kx@LOmlz?7h;zX&R5VL94u-@W$jS6(x_;~KNVH!?`WU<NxW@04fU0J@^X1A4lhVhW{Z+K+s?Nld()QN4R+K2wE=_IQTQ+d9HMCDMR<mYT8mwUSKt)e4aOj!sZZtbP0=Lu55gHDHN?DgKO>ENBJjiEa|4wE@*3g>e-hPpUeI3EQmP34{FhhU8RQi&(2qo=dhqlLJLr>n^{oqOtDq+kuUDXOEck`9zP%|#_7yXC!BqIX6qnrM#lMws!-^=7HBwV3)!Q(F43c%{lvZ))E^obI(>NsH-=a=Oe5WvS(Z=C7ttdGZ32@Tzewq60>L@yq{fdnu)@q*`05CrC+{Qkhm9n5t2_6vHF~RzBx<S_;Tu6Oe;KDWn2&fm!Xr!MH>buG2&_e~bwi9$l%0r5meI0psEphE?XQTnHUHm+4sOQT&VRE2*ynugzC}^Vxo@Di^H4%X*Ms6|Y?G@d~`z$G$Z$jBjKSq&jp<H$M9f_%2c8*-yCm=TN|)Wm;Kj>1$B}8J2hyMGy=B8&0L;F12Z4k-g?Ae|>gElxxDp^^Xj>shVTvAF_i0MP)0IgpgQBY9SLv8CS)hT}s|pZYzCB1*@eMbtMmrMBcS*OR&e&{u991!x7+MfQF@M8MY8%o`&NsNVu&Xx7n_a?l%zM91%fkCCt?KW|MW96!VS1cq4>%qA#mdn@weE5vWzRzb^P9mXF~0N%Z_{{EUM@-qDL?Sr*h8(|8GZabx3I8NVWAL_|acxeKVfOztw@y}QT^=owLqm!{3n=kw9r`uz3jT%LG&WXAGD%M%f?a)VAH_C+Y|`;5!_>)yzva=&CFxy|G_*>%=LUJ<m>i0>jMoy-WIyvscn?tu{u7b2TTt+s88ZkNf+Ny$|turf6%>2z*4JI+}+0+|Hy2yEOR)k{9^u`^bzs?lPzVi8!e8K1?b#lC*tZriqPo8_>Ba#vVnF+t4Bbyn1@%C@mZ?RI`Scgxx~cgr{b3d3Nhk(?%i*L7W$sc9?;H7j->S+OD)K~{vr9E)_=yz+%B)^zP^)_<J)V4B&z&YITbuFJYyyS!q#X1OklB`ubNKDsQ{^*WqOtjNwUaQ>y@+T+>?#Bkxp4;SA1OTaa?ygZjEW?^n&^E>YPNw+e^kKuxUxPYm~??EDwpRW6WqBbFyRgo@}M7jv=%ns#5@r#zWtr>yl$3GyD<+_5F$8UTAK#4I%TJj@%^EBUE)W%EE2={)M%2K{dYo#!?5?gyKeJ-V}HqI?Y=o2M%DET(dX^H`u1gP{hj7761fC9rn04O38Pemf3JPwmElON=ROBKoy1*Fh4NkftuWf&L$5D)+XKtKQhlr)b+qCKL(7yXo7P@U!!n5YgR{<)(o5Z}BVig03NqAKPJIwLlzoO_Wjot|PjUKc{})SC?NKiydX<@eHo{Jd~mx5~T}cmVrw_#oCfqq}0ZPOob%5(eJDYkkJ4Ihnl-(;I-Q$9RUo^*m)cHBdI9Y7QaI9Ida`fQ@s|o0?>*CdmLJJNtRzNZL`38CWVgqV9QYy~k>H*K>&|xM(s;Phmh_ohO@&#wif3S6~*ZUjl4<w9bNPuWzF+nX8v~$+YR+bXgrj2L<8%dW)IJ&gCGi4~cY6-zyzfTVcxyRkmxoj!fO!0E;tGr9`%2`>o!HU4w2_5y>=LMih+JJX-{!g%VhDiitK)RsVfAs?-4?kVXx;8I-4$tOFOWRq>=r+0RA~&bSUMUkl#K>5_i_hd6_Mf0vkGGlSs)3)j~okPlNaW;UQB7&fAK0q=AgfaKrpj&n8tm11GV7$ghf3_;p(Yz2n89b;OejffjE8GzH`rN6^j+h?sw0);LTzGhUcg#k?WZgDMC0%HKsnMXWe()2T-BCe%^?|<9ByWOfrO+)H2x3ibw?S~v+m}vawo{~&CuAdG}0)=_VlY>qZ$|HogaWqGlIV6QHZ79<yD1(=kSkh$p7op)gM(>UP#tDCIH~~c+c1FRuBcRHQwJts_^l?-<ukTO}1n2C5V!Lc%#rc)jiU;cC0;AzB;Pf#seo+Z5bjGoXu;bBzH)z_38D?3<mY7jXQ3`;hl;8i1DR67tO6Vl3OD(gZ9H3!#<D5_;<nyl!SFB8>80NBHk3?h5g>_a|ywCtSFC<*RQ)zR~aL^XoY!)iWx9IwAe`h83;@}cM))q^Oli9rsc;xdB%5dRvE&f@d%NF755WF09HBe8`iq8Bo?#kO@A}Cf4pH!z^ku;+zGj5ZNT*D-Pe*51;TlwM;GIg4Gy?toeFe&G-75$I$V~i#0xi5Uc4Fm8Lp-3x*7PU1Bn}~vZ&fXNzk<UXp3SIS9cw`Bh$nqWZ_)nbBTGo!83VA(U*<1RiHw`7eo@&wfQlK(fJLE=qHSwAff?E(Hz{$;HxQYH=A=bS1VfP-<_0~Nw_KdzWY&sU66Q(_}824+pEzC(ZME%4)L9|4;jod~)tBJ6W6L#MuwI<WZ_j0BBdrm;-d{s;Hj$rPDXzt{-k(3}QLPgNRAZLN2EkxLwY(bL*;z{B_9vQK9Bi?I_&lF_aE5|h&H3y@&6u+NFt7AmGn_IboIUk!KDnJZDap)lFGMO#3<FPp3RmESFda;PpOI+$RNy5k=Ot;t8`bdy$ZPxUaSv)i=?)wZhQ)Ke@{ooP!SN=k*wlbLAb`ou6-?iOUDmPBKlx5X5(GWZbGZ5KR(gjiKW?`dkl|(F_Xcrtpm&4NkZRY@7+h+jxdIIs>9>!(cvxb9eFU&@&hh5>hWyy;6uG<3fdU)DM@!4l7=mWAoOg4Oi2)ACfKM2RBxikk9=aV!*qpYIwhiww5e1S(Ek&Zi_A*g#+RD%q%DLbV*L0TU+7skXdx;HZpQkX0S6_`pm*z*p0Tbv|sp|0jWOcO#64#YhG>yqo}DXke0wd0QjgZwI_)*ug!(Nz9fbadPR%=PtAXZp02jD~6~-oW?ZM3~)oS#lpL4?4*oJhV*=k7oQUgB?I4qjUp9+luc{n=NfBEQJfCZDx|LY~57_SeE&n=v%K<9KgRAJMf6yhe=7hJVCdoV4JvN7hFkFuK~p9dJgIbdSz<%SQr+r+2B7dZ0Fk;Ebb4`tk?`dz5g1qyv2V481J;?P^sw&08+ncqAP))2@-_OD2+OL`H|GrgFz~%laW?jt`WZ<PPV+Nxza-`&Lfs{{@E_@bL!(BNTsnR$F6foxz0~7aFu$LoDmrHb;Q#glk;#5w#6|0dwv@!#$=&N;foVQUg=c-2gbt$XvD(j1<@S7XP`u~(AS+xE=rOxS%DAiSnk~uUlKBjjC-It`=;>tD!QOqpes1>;+W~dWK#D;PzQ~P6XJ2lI%Rez@0HF@lb-jQZc*&1u+#84e2AnAt>x__o(ggbH7XFm523nZm=5X<+1@j<O~czZiBB0)!xUYnm`Q3)UQA*E(hpJ4!P!MRG|?dgDnr}*Ahu3=H*l6W9!;#NAK?~6Jms_x92K$uOEl$z$^<fu<JkK!oVG&yoy0sLeiqFXT1RmA+P9SfL&QTroiYft(Z(Ur*3kNEwku)yNNGEslrG$8YgTFd<=Y;q(gkDX*J>m)V#8L85u0PSA25~(PG-D?)3QS~FPh|gTVBWa0_Aa^DCuV)aDQ>hpn;2n<l|FrZ|62beuqQIubq(JFz_+%ZjJ77?r$+hb~CM86QW3?ii)$BCYj2E6|lIIaVgOTygAO~zS->4sQIi|Fx=1rOJVk+Z1&G&20vT@_su8ja}u?n?`kBMCL3i6r{@RZTwTVjS)VC?lB;r#G6Yad*F!N_O`Zkw=afeyg~fO#%#mCuOFf;NEg79l!PJ}fal55Px=^Zaf<m8768(s}&v$N8QWZjudXfhkC!}&S@}wtC4qEoxZt9rusUVwlxhsD5^^KbiCFywd#*e&3q6-EiNm|DcgkgRADkjHeWA}DB(K?7k6EPb|g$!dj&Im&Wu1<KFUJ;V2ulumMh=`!$!-Q$Y#9Y0+N>nE@6fdGP^jE_^5V1P$EKD^El=lAh#W{Ure0;=9)1?sO*@?OZ*QkbIIK&bFb-GTblxMr2jOXj=f3P~N-;4M@qvfIM4!C3MdcjMU{m%zPm%u1#BYzNhPX%?S-^H8fKv&FzL94w`N$=`m>{mGeV)THcodG~XH|TgQqZ6M%AUbIOlm&D~OHK!c5^<lBzchjZo@fl)Skv#Bx+{%Zpx&6*=#2rr7}}7;Q-A{p`+7VrRMFqx-E_z1CjfeOP|H|}+Enu1O1iM^tj7bRE&W_&L56to?+NKE<lHGd_-X+mpYikxS1-s$A^wjnQB(K=PEcZO1}X4RG^kV@mjYEX3=&JoKY;KzcuioLkh39RBPF#8*edgK)D0IBYDzpNK}L>LFny-JYV*s)Xs|N8gYPLR>mSB@183zHEP{wH&QCS%sjg(Qsq&1x_pdblITbg<hAoW_0u$1t2iZ{AI^~-ORdpaE9oTL?S%C4^z&n4_7%oCXAuwfP&4d%XBPV6(-ZYo6etyJzTqulQ-b$di-^3XC4)dCO$W^|#tTSK}kL#%cP5G#?A`3-iUjIlNT|D)?0By0X(DcorolAaLjc!;QEI~hUK*s(vyGU@ZbXW;yl*D%W`(m;4g0FjbAK~cRHMcG*E0BarXW?t)S=K&6<1w6H(5GLH-emHXJFy#H^i!3ujq;Sj7-Zr?PKGPK7ry_C72*NU*W_R4_lV8~abFYt2|+=tBSTII4=IV9bZ4<{RcNG74*c}I^F6OfEtl#mKRQyqbVrUbquDEe;;*Sey3+cfm;LE^)!pF!t%R2tU<e`|+(8?fq*t0NDKT&3^mY|?!cOFCzmf|}m#CCbKxd84-_MVLvlAaUqyTq4K@=Qi>DK#M=_Oh1x4JICD50yM0hh6_cd#%n=P9(UQzm%={qTVtk&3TM7CTyYe?{`n_49g_l}@eO{aGPb5<eI|UF&vv?u(y?dl7tK7kG^QG$M>g#dpQM#5UqpIPJcXRhrI?Dr9r~3WzcPJ-_SD30Y6V0xp3AA7N&ASc%rFSVXgO&07)`;T!b}C`u3yrj4cyFTZ!vma3y%(MhY4QbF30ooC-Dl$N7MLH76Jn^7#FqS}zh9`dF3Nny4K$}_G|r00w%H=H9u6gHM`Q?f3$=B-Vs?k>fUcP$iD#1p3HU~v=qqjN~ju`<8q44XlPZBg>)wz5xa*#HJv5%#BeKqT8#22tqSRe6uo>ii%p0qODR@FGo+@vRDfZ6|j7qZINRu7fxT7jk>0-J}gYKA0~<5DhlaKgJ>wUqiwPOj{&LNKJj0`IGJSyjY8u+xlWaTZQQ4E7O4%LZ#q7N2uTG%+-y(;oKghoW&=~erGm&p`ZyId!qEH2a}78qzL@dU$m!cXQZ38&&Z7WKWVe85BxssRi^@$?`h0BDSixz5t*}vbZAKZ5N$BF^rtnEzZAoi%)dlAA9#K*nVC-;I839a*C$nh&p+h({`Dz;K*_WzuRX{4+*Y6@zhX@~vJZPHL*X)DY55CNgoL%fPl=fJJ?{mF_mdrgFFR2OO=K6X2U}5FYLpjOwj!3TMo;MHWues3RhA%WGM+SP=UeC#%0Fpr1xm>B*X7=59<035e=R2?KCB^m#fJDo#HJ67_4*e0nXa4(w9uiS#t2UaYLZ;Ak&VV!8d1FaG*s0o=RGu^_ZflCjCOX;YhZKHN?e=%LM>~&8LDwsMEEpdb2h%R-T9uQrgf5Y(*W6yNn3!3JeC%yT!+V^lR%!n8?x2{SSGuU_$pbLrb!{0-p$B799u)$Imm%H+IY97<L<7x4W=<qt(*z67nJX>*LUow5H~NI<xmBKj;)+WX@TY3cx<p{tbjBgJZRS+15`7@8i7G(98V-LfVo)}1t4*HPs7}!kY9$3xUtVZ`JG9oKq4w7Emzk1yaY?3r@Bzvv>z{ma4-b9*em|0ZKU`sCmtvUL5kQ#^{>4G$Dp3eflXDQ7#ia?tS!jHQ&`#)y=R9Gnh4Cml(Qxha4P%!0PMN!0O=y1)=|9*sMq(aPDkkJ3zjdn4ZELYN#<>nK0=C<n{qXjv?_G8VmS}EPSzI40B(LV*j3WCW+De1=hTG{3W){Vfwj&Bt)^EtCH*q$w~*pZs<y^G`QkO99t<A+`LZ^M1_TJ3)LNCLp;w*4hC(rk`&~-ILS!-c*&MG0>QpTNAdRGn=t62o8>w9^6x#q$(q{rsYB$Bi%CHviRBS6^5)p@;vGW`dbys_s&#0E-_g0hhvrj;F13=~Sgj*V@=&8(>fZ{<o$3Q6s=E10AGReB6TnCvB$?Wjaw&75EPF$eKvQM1Y;W`z|4!3FsKW@%*LEUa%=GJB!bhRhJ-Q*=nM2=HYuCW$VlBUWdQ-UUo4K?m4bekMlL0E<F-2y<04?*AL@ofjvo2**+2A>sjhdok1h4+gJX1i=!Qkw26Skc*R(W<Lsdu(D!mwQo}rn+*HFAz_4IH{!3TefpNJIQ3>Lb?biUWGBXXnF8K&9gLaRh~}L;aMu84HZE|*Fp;elav_caMax~C>H)v_{2u~P%Fo(Y_>AY_saBZSae)~c|KlNvTN9+*-N}KnU>IO#1fgJC<Xv#z^xJ&_KT%=unYV~QeFWL;zLvQ$+&S3Yz6!36xk?NI^41Zn_vQKPI#m`jB~0UZ{U)(@S|oh%j0N!Y+Y<3&{x9S_RG-9qL_XG=6oj$+U-jsFu1YP$c3nRojpW)_L`ASH${=8_K~RzoNe56!HneME()zxPGFchc0XDtR@K8MrpFdtDb3b4DT0Vxyn+>h0N@Xjb}Y-ZWf*&>w#URD&*NS-HV}E-ECLIn#Q*`g-Y#)cwbi9m0tAsKIxD5=Gd7(Zo_r>UQ24=LiXet>03I@t!SxhPj#m0?g3v+<q0`_n9!z=?8h?bR%yX#;?%Nos^5%_(94X|7_%&OXub7vg$-|U)IfFEE+A*9vz(a^=yEBaActmt{$g$lF7Lb7?h?GHrKMQ-8Vfhx&ae6QylA!?DSYc$EldnP*^_Yj!Bi~?YgPjJP)HETGz>D@9#KxaTOqJ;oSlogr+eNug_yOkYCiG8IkHBBd?C@e>OP^*j7Jd2skk>UEf?r`B=p;(+0=OA-OcnEs7H}L?d8#h2HleczDI_~7z?jECRDWt<$N(v@KZ3czl8b+aGSZSD&%;{^{jBcwaWMj%{{)cF#X9tv2r^qmJGE6dj~RFWMN}#0B$bO%8^r8j*~JHuCd*-V-;CKh4fKsl?|KLI9z5*gZ=yW!yHcKbfF1XyO%w*r47in?B#rr-!~3<Wh5d+ESXBkjYnE75%L8NmibcdbPn(YG_#@=wr^SLBe#F2LHGls4!VV(H7;5B6kQpSx91v&@=s~=JKD^CJ5e;E?nY&iJDmbMLfo*tz58Owq)XarEjxZVuC50sRc%*QzT8RyO*_vz9q4Ff68~sRG^vqy7o+eB$k@36v6&>^p=r04d+IW%Y4-TLXx*}dW6*h6)_!FBE!s-)3g^L<TH$XAI&wfV%h=WJ!K4=pllbo2~i}1-gUKt;Oy&hOiNg7UP6E;C=c=(;Bj35y6tdjXLu)QkzOo1|4rds)F2Y};*Bi@?pxZ=KVSzX5&%EkeAtcu7Js6vk~=TDU23J)l>No2mpc<<3F>p`VUjBdwUwFl4_arIIv*a`iEJJP7*hVv{i9*Z-P*YlE90|3veh5QqXpR(uzAZEIOXIO6TF8LdytiC#$>H%7A>`t|!KNKY?n;nnVQ5eFamJt!stX(vpuVxxc07ko#a{KPQ;OJxK%tg4w`rYOK&Jzj30to`7Rizf41|qUW0;9O+aeag2iLxgsIo;tw{R!2LpLG@{X~?qmBUK5sS%y$^jW~InL|-;e9T|Es6yvSNKwel{ZsIPzBo+Xax4<*3k`l0V)`w&)snbkEzD#E{Jy*jP@aGYk^{!PHPwx4C0LZkAn?#g9i$U4wU<S5jrSuBVNYJ|+r~%eZM$1l+Ur~1iK8U@K#rM5|#a%9Q3X*2}x$3UAn9H4kFiQy8TyXz({Ze|@<o-Zqt&5sw0u8fbuV84F)giKz%0@ISl=68xI^JC{JzMkf<#RW)0@n@x$Ns{8XvLdF`?*xjxF`~mSN3%KB=~x&()PG`4A^JC)a+iIYpLyLpoML)yICAfPP6rxXrVzij37UNRt%zOY)D16tvoh%36B0tap|2<HhA$c3N@}LxtY%tET6A^6u2@a%01>53HxNBxalfH$9@p(2ZLQ$Qp6H-WEV=YXEJuoz|SpT4Rw6aIW9Y(SfARvWMYxuEbOO}DRE44rESLQ2c$NDPuCJCa_J<Htuo$r7OvR3e9`(#+T1wYRfCaBCG4RrxX$lHc@aH^U=NOoybDs>axpo~+jp4){c5O(oj3SkJSiYFS9834<+R&NLj27WD2LF5r0-TU6mY!Q`ETKy)9rfGf&&k$S~hp^&4vOK+OGyCZ$3>hNFyMIoEC$}0k*0^c|UyNLr<fHIZZ1AleHkg{$wx+F^kZ?mmqarya7Of{kq3PZ<*Jx=#f-0U)PvitqWTZjfSm`$i<;|U&P)yXsr`{tJefR98+Vqz_wEdQe3^;fH|4ssg8RUAGll5?})ToZ-9xLl5Q2P@to5k<{ws6oyY@fETAuxFG*_k$X?b3#1b@mzZf(ZwXOcI&2T0adCIVYJ|kv2XJ#lxi)SrLq=*G8PQYA1CB-XKpg(dI;m`<b5<1qPX*jIZs)eC9irXT6-2)HRB_RjbdS;5W%;`g*;1{Q^6*GKUlWHSx`fEr4PZ|LmgTx~6>(Zo3j@Ma~HYD!i<yjn5Er6O0p-hUG2d?cS-mdVmT1^SunB5ZYVoToES{ZBHQFh4irv*B}2h$KU>IUba8|83Im?=}Ovb_YztrR$p3`+e1ZUzQk9F?`9G(*TeA9_ti!=Kw6lYTlNN9dr;0D;@$Ab}#pVn}x&0Q?6sM4Zrg*TvwfL2licfacp%)KtmdyN4&YiBw9CCBpDBM@KTC&<~!`wUT2%=}MtYkux}B4|)0LsaG7P7&4|V=bj>UC=In*(P+Da@9l`ETq_xFv3*q)3mnMVk-391EAsjXJdBn<N#lxie#N29IE=^*j))I$yS)D`$5<`~l0@Rt!O80Z=-L6XgXO4;t2-#itS2OfhXaG5i#`6dzUI3<Z3IJ=!4UG!AHEQj66GcLUkzdz0M-!2d##uaAmw^|F7<K%&Pxo4C`muUV-jqb)_TWb;l|e$vKOA7#d?AL_Qn`V_;o?`2(-`7b^2;n{7ehvksF!H^j$K>+%4ntJ!3QZ?6kFo!V%eZ^dTtfc~Gw`pNYR9P-2u-q1{?p)~Xw~)#Y}e!&JH;7UfutOy1&d*@!GF&P`W`dxof4NQR0-3UaV>wan(qMH$_K*y)C$1G)#<JvSFAVU8yr^u}g*D;*neOqYfrZ%sq3R`k@ceu5tiR<N4LB-}FPz<ms2V@#))nxaKHCuXd>YEa0gNAqsL0hZW|(Jc0WO6@}6(qix}F^=F0J5KC|5to_DJu|db{%@l=HuA~)4sq#fnPCZ6x^wlie*$SKOT8OXDXJK-a-}h{%0FecxpD-+-wDzByL7Yu$2kbwnAy{1m{lqk(s-f8E_TEIZ`(plNxj|&&IzWs_{K2Y#hrT{q&WoVX@Y^oUd{1zZf-srjh?7)#L=h2>)9%G0m<i{1bEufTNDE)lN-QvA{WHbv15)9V|p_!TT<5mPELNqO_EY16^CUIY$mxIdU<1!H7gD^(=4KUa9|Cj7Ckg0e5pWMX+u^(Mg)V%ngiN2g~#1*hQzlO)<`Rj!H(Qdnc$V?Wypd*AL$s93K$%{r^c#PP<VnUrp1FC?ZHrL*z(nxy!T8u3}0>e{D%qU|Jy4*1aP=<@F}#)2R{#-KWKSiisf)3xAoN^Ygd${>Us~S9|$lLdYUW0k4&Oo9`Tsu2G3r2DSN6wIYJ+55)(#I1H}=r<=a}?xg4x0Ei5t0Z*zl(AZN87e+p)=G%AAJB7SlZ65tHr;ch9<bMZl{*%u&44Mi=52)s3pgBiR7TK?qik_GPV2(aqQ*!FFX4SS8`wK4^QdNlhoArc0{hJ&btZzY7_cy+-Ko1-!FOgNNk0y->+=m5{6JlHqB2aLg<gGaw&>I?R6-7d>ACFw}Ot`ff+_B>=r7t$JL=ju|U8nt?fikK|XA`1f?KOAZ78v;Cyx|CMx8fG)*Mdx!TTCPru*EW@%lpjRV($WT$Omr$UIC$*^ArD81ECg)1PF%DHh9o#?<wQvlB#=?CmQ6!RQ2#Q}Cs2d4mmdEq4dcWw5#54jUfj2&cRXh-_V|y(HTgHL-Ms$}ignA~I)?uwWSHP^{hUJAU?<X=2h>Jwt8Y+3k?{NwwG@bu<`ek%l5y}fi~@)Ag6p?A0oYHa7C{X)Rf&9lxF_kHw;d{i6*QPDrqgOEfhdkOZ4iZ6`n2~>fXeP$mkOnp+f$i`3lm9Dyi9mT`8@EGo4N|a7ZU4#xd1Q{UD18~bzPM;yA>&kTa~{1GzKx|l|-y|-9185qv4|sqc8%$s{@8gIGX3riTfbgBTfk2RDwslhH!CE$Fy~25Rb#_UAG#chuCJ8a|tg=1ui8K-tKR&;{n_7OEp|pBYiT4)r@RL)}w#sMv_8;SbOmg1_Ex{@PNFkU4*rgu4S}KkJJ|dFQQ>f^-<AXIjTf6^HKZ~_4om%*!~v|gBx};^>jG6(!w4-Q}z4i75dD-z22o9D5YBN&!ea$ZRJ=wpd_6P<@LW$gF!1b&xiGXkqB8dG`1{f&#h_(c=&CaSjUtm_M5gN&$=0Ziad`&<+4tZ8;k)s=X75)+i!cwqgXNFKXkfiYI7C$)NDDqD4PAy9RWW^*~2p>s%)h6%nMwRne|pHgbfNu&0ANON-M#?0(wFCXYXvZDA|})L4gX?iXAxWu?uTiId>#9II$P!pErw^VGq@jJJ<=QM{0sNa4j0(CnmBbSqE*Seqto;q<0NaaFteQuK5Oby6oyBS%pdzSrSy6)zw7%`m@Baro19J=te<bv(F_Kl{i36cp{I*KN?FTzrWI{_RHSrqed^~MxRD3V&f`a1Y&Y#XR*uvOcK{{>kSN|P-^R1;p<$QDT8{uspjW6C5?~JENn|aj(EV<FntHZ9E|u%5_Ic~jNq3S={yRh2P%W=FJ|#7!U_K9y_)kC1_)vBXk{_dMu^DV)LiB>TrB@K_h=#3$Ws}N^H&Kw>(@9SyyxMCL8jlmEI}6FI=bWGR13LOxRI|=WO?_9-l_dSHfh0MMqB(1UT%B%7X%G&jJ1*C5h#vh-dYf1p2>W43W8IHQa-1*W1FF?o0vQ%yrSMYVaL6!k+np#e0QI@qlqa5&3D+$Gfq5^EWIFi4Bc;;_aAb7@)l3-dctFo<VMu#R>ZM$i_O{SRDA&EJ5BRPCH#7(ko&t#13fsGSJ$YJcIf?bWCy~CUYqwPTRTt@xO1qAMPjI+lB=Rvw+pi(=F_PN-|m3Elz)Bq*OwnV>lTB4fFZRwy##t{2tYw)@DyNJ-ZPloVojpedlr2tx(1(r+br7*&##R-w~sHMHn1IZ8t05qBX+U^*hzBw=lpBr%bOEJFdN-E$yQ0^D`Ma?IZL5aPO~Bamn}{P0-!n8RQN2a4?$S#c^m8Kv~<(f+mb03JF71KJS8h7Q7YRpBWc~^%IBPTSJRUA+?!8iAAzQ46wtpQwg!B@Q6W*lW(pCJH!;wn7N;&U7t{{VZ{EmR8}tO#<h{d({tax{w0-A^^}5Gq<uqh$wd<$`^NnF9H(vGneCdTM!Iv8GES%O?KrbUr{(;aG#o1M*e02ljJpXy;c6B!6fEx(Tkl~LQVQEC21=S`;gCvEsa>%;KumOz_#v(}cq>+mq8_ZOLK)A>8o+(?A%rx5EBszvqtRrDA?irPd5}h+oJNUsO5;VoLB6B_#1fg+3ej`g?clV)hqCqxId4P7bln^JV3NYfAsAZkWf<uRnVKIN#L}v+KMnhD{1hZ5j!+(OrRS6%_c7O<%M9a_9<<Rgvt7<+1WilgeXF@J1!;B3VaPv9!U_zhJ{dSSj>w<MF)7gLs8=avw9mt`px;ZMQ+Aa&SFBE@SH|^i(J^&Xs5e&s_yd!K?pja}2^Po52YsZ_fcRuhXK2srnHH^rN6fi0b;vGc8umTQO&NOHGawBiKKJdQ05*`p}e`JVm4=DZ?2>rw&w3y`B0bEkx9wrJF5X3pNs3~ra)w>el&V4vaHum1Q;@4Wnv@|N+QVdOn3Y*sE)v<+ea^YCTg_c{4-t`;;B?SCD8RP%JXTW_MnHwE}Sq|7ZGiL=Z*ZJlcL0v!j4C>imejOUJK3F0wb4V9#=9Lx7IPa{SBorS`CQe4=RU(I`wLp}jiqGaW)Pk1@y+8DfuF75L{7lFP!2-Kdf*;pzkg9wl{rX`!LC#BW3!g3z7pxP2w>K$0c6u5=PB~nY*G0seWvB!ZYX>+I-QMt|;kQC545wZ@L>ac5L}L`;+&LH}Cwbd+z<sO*QFr<w{3CYT+YGQ}5U+wyUhl4%L=QQ*(|ZFsTkFW2n2ej<MQvwM2#-MB#x~ZB4M)Vblq|^Yn!=);beZ4nR>YC|EqV{Jn4-E*bJ&HPY9VJl$>SxWzL$bywC#~hXscpiCo<2d%k;+%g3(UgISG}F*y-T-pHL2c2m7&crr$_7u)?w8;*|c;wuN)QK3qTe5_e5mg{~qW5UfSTz!y$=BJQ#5xcTA47r3ba+CwF`>kd2yg6@DXv*s_x0pmBs=>jpFH9e>WbgSCrb518q7<Y*gDie|P5?%z8^h}>k8#x$(PR5P9Ig`gSR8@Y?PC0VqAFz9)L_Ek1a2(c(aSj)~WAQju0e}L^1OsWx{TYZp#7vJW7AJ!%>i45MY7wntfZS#HdRasOO2t!{3HnK$L%^}A#O#01vNvgB8(~8=!<&)Gn!vg5OlDr{Yf;TMSGp{j-caL!AdU|HRDLL6?)5vHwRMcK7DWRcRhgQm7*XeucHO8rBz01TzZ?RHbk(qJoKIkA^4kOYj47Xw(^th)6VLHD{GcVf7IOS1X2pRG2$+s<7JE&_jF*(5g<UE$sJf>BPk+aKVp}Q%{>BxK5A=?v&q^1V*Ao;2iY(zM&&W=sqmw}fK%)xF%?&VGqN3@V#(a5ZT1m$L%*IsSbZutz9TkPib3*_7hLl0teN^!7TMJhmdJyqO5~$9wF~m&FG-5PzfpOjfN?;rs^<>vo$?Y7PWvp=oC|jKAbTKg?B7<mmBO(wdib!w;EI3?JX4jcjhb)Gz>-Eia-lo)9ev&h&iIUp3mng5jj}w$Os+NAcPeuV2f~0vjbx8;<TS{nwRcjxLsm~7uwZWY=)V?!JEAJRupT6`n^&pvS?7ZQ@uH<^S&5wJ@&H_yj-Dsg-O%Q4fuxe^zG9nP1;fre%gPG!*bOUIXgv0DC=;WJ+h`ne|h8IaAX=AX>$x{#YW?U#UI9)@ou?V$JLy}>8WEn72O;@|Jp%J;5b99vDeY{?Sh%K|tn#*_SQtYvTPP=ZKIFZ*xS(;;6I-UX9UEvzEV;Xa1vw9R}3H5s3yTbl2M7V*$@-`ZK@w(kpf)lCvv3gYk05)Ng!<}Wl0=YckNGH_yos!f5n4+8z-L1dkjq79%IoM1|Demu(e51J9c@}Vo=J}UV`5Cw$30b^WGW0!$Rg9L@oA8>jnLLli=0g?M-t@3(+ba|JfiK}3zKeYfM3qQoo4{XT(zoHm2)q?2N&}aCqP=_rVN^DT<J$NLS<VHPPqM~<hS!OZEe~0-OHd3wI6T2Ayp}<LlEUx1^|;$067-TuQCy4|<DRSa(NAx@=b$0DyJkP}C?qCGK@YTlWH(e5>NSPl&Y^EYx;O6hW|fDD6rUccp1*!|I&hy0Rhk#ve%pZ5Wct^NN;z682yUBkwxfjZ1`jO3h$DjSC48aREcq5;BCL~7^ahis7KNxoA-u|QU8*@vo-w+#JS`zI1zy#?XLfXK26o9G*8<VdJXK;U!kGbD+4sRiY`Z|^?%H)`@zV3hB3E>~%JzQQn77L~4EdyZg8+Q3ms(`9jA^E3Ct`nSH4pR$C4y16uf!H(Yy#+~l1{IEwA5o3&?#ig>R29?1|ok)r^kQcG6l2w$<{MkN$^EDC!C?0aWX4Ze>JAC2UJBIFpARMErB&us??{;Gc`&!yGg<hYoQI;ldftMjZ%M*?1R;H5}@Hbi{b;<e5`aS?<ct@Q-@ZyL^XpB7+@ey9*{iGb4ln_J?vifUj61ghcYaJkfP{hWrGnU8O(@4;Cw%=)Pbzri=ybI;ot8bpJN2n-V`FH8x*2ysz#OT7;sjRW5q&m;Zv2%DoAv76PmyM<91$X(6r2d5yKD*=0hz0&OBU5E1nIJ#v|B?AH*WJ%lke~e8ORd0wl@c91>wCf-dar{E6AG5|_)%#NuqIKi2wsevy}GAx*WE!XpI^0Tt=YPq-zy@%uu-Rty{IE!e8_B`^!fHAKfOb!KlsUhJ@hNvyd8OmCvw6(4U(fqJ8(I5eUhI$2|e1YsOR1M;`u2-cXZ0)(qF&?rO)#~i$cZUjg}C<TgAiH=VB(KLN1gKEiiOF2-9{6k7H2vv+*_n??+S+iaN^weyGz1Az?^Uk61QrUdVn(9vzYux@!|EXi_Ev0rG1Uy<emey>g3IrCs`D4nzR+Rx%E>HA$0+zs)d+IMYW@bUAZbM*Ok&4SHqxOxqn*|rA@Bvz8XW7{DQqOJA{}w%y#f~!KZ+eWLtBon;dY^XV(q%*L=vJ5r^f3Ukf5%6zLW;>C)96PE##e410j6VR^+mq(^45St@q)eJ0)Z*7NQ>dE$zE|Er*Q`?fH4JN5m*@N5|B8yc&Rnd@DKak?#o!q_O>t0dS{;D5AKc{@pVP8s$)BoQkaV}cBl}R5%!rRHGQQ^^RC9;tuL%)i)Rz-XZ)E>&*gOQP{U%oC`W;sL}HvVqIOe@5|j1_1Nj8j4xJ)x9*gg?l|gmro>q~Cwd;~ckCV_Kh5->}<<e?ybs)=PQuix2s~`}j|M%o6bcHjR{fQyCejE6LV{YptVI5SMt8VxhvTD>bi^n=I)cIf%M!ApoDCrc=W#|*e>o2hcbEVXgfpmTr3f!k)SFzuGN4g$t1c11KamUKwf1A;z0(O5t8U8B(>R^e|LK(wLw;K_Bimt*JPE@zYC$JCjoOqxa#gwHJme1^>WXr`+4NiNjRp3M9iBuShmn5RB&UZM2tn+&JQ9bA&2bPKD?`v}VwE>HvS0)T)kbG*jADINm*>#h9*i)FvgWS0X*CEBmmRcAh=dlRm7h4eng|ul!7%Hq_%0L-4+;#-8-QnS4oE?|wYEYx3`>F6eE2@uad_`!R1fMW^@H^q|gKXXdL7JhVhd5cy!4?6>RdbU>v4nLs6_}JenE);^T%Qdd-r1|h>^KEz04NqyQyS^T%Wi~6UQ-!xcbt7US$YZUEJ>lkq@f}_(tNY@{Cv2$WAX0@(ncL)K(%FLMgXvI7iL-h(sWG`&8M;&#ZXOoWN>jS%5{Atpq){uEFnEnaNzyb@j|P%+t#SXoETQ0G7?A){|Lw}HpsQ<))qn!a!JOPqe|xSl0T<l`x%Il!zuF5;+V=(OJI!RbT>&qSbL?S8ic<8@-_3yCd>kTXJgwn5qjWwgA=;#FusU#(?Y<6^`>cXqE`3?uifkI6&NrBQ~Q9%En|#O0mud|<xKjxoqDTW7F=22+Tf1K0V$6L1YXoQ)K3lEsXMxh&;g_d{B<wFiPa_-fBo-M$zS|s!~AlS@K?y<7L?cOZs25#pA^JkdVjJBlJqCESn3+t1kFHn#)H<5M$oLGzY9+fl9rUyxz;(*L2G)uU;^sun_}ElIPR&s+$i!HngWr=&`w04?z6F2L`LF?EgE+zQjNo5w6Czlh0@98c!0*0P|&`)F>m0Zz*59@i$-g21KRuRMjN05_EW%(Ut`RwH|n`TqYr)vy%C#4Yjc*xE6X#Hl0+3eD*F+`3oZ<i2aF&QH}Oyb4BY&3`pSwxgRDqcHV_-X5(jwGRH5X0x@;gvGHZsv)%4CZs_*=h85b&Wg}u+U4EL+Bgn;iUDeCr)^5KD=gQ4@+s%bEJlc=jJi<s5Vl@4GbtC@(A2*A7?9_h5hBjT$<@SQb<X47l|k9>JG+7!CCIda^UC9d=?MYw0Q$(D8t7||qP4&l%P&3=NA>0smh0+Le#z`Dp7mVAF@OF2e{qq00jD&s0XJW$)Lsa`vI#vIo;;2i$ZvpX|jA%_r=%^H2iU~mVtI)Nrt$-h4G{grruZGo(ItMZt?V1Fb8w!)1}M>sQ*ydFR#f8X}9LjQzvc41SVHhcD;ER=q9*Z!jEE+2xn;2z$YoK1>hK?Cn%KS-_aat$3x1dJlPf5YN!$!Cc&5IZpVZ3q~qCxm^oV25N<Ji(X~UG%3WbnQ@~&(fLWQ(!woLV@#L{2T8@gGo=p4(IF+4NPCiK^p3o4S`mW+fqvCBO?B&x!-f<ee5afe<vkWA;|2Gi1ubj%*P-sD38t1v`eJbAWxg-?(fE25MLw0Wub^8{1GlCBY_q-LyvFMf+9Y8nx$U$r)7nvc_dik-FTf2x;j4)ct3M08e7kD{{(#U0^NpeGHpV88`ITQBXJ!x2F19YoW7C#N?(a30`e1m;S<xDFK=6$9tKh93C+LW+o|EwHa1tGlf<Yzbr`!GC`7;bQVdO7Xu~NCST?Z*?~&(9`Gtw0Iry4DlIa2~P0LVNuQu(u_Kk9?M=q6Lgey2nYzxR5Kw(Y6BkFsC3$-vnaefI9Ea3eFFbU=NIVgJi@?yCFIp^gUk_3Oj1m9qiYB7^PEs}8#y1t=ikBw8RjZovZ5MDzxL>!^ez7ZwB5;j~i5T_KY(AfE1rk^wuQtd!r)FYtO4MfRx##s|?CV;$IhVD8WcGtf%9fXd0c0&I7JFLrVzC~*_j9fHqJ3Im6aog~n&CNC(6kXX)|3pG~)!Q-(7~1JY!9+*OTzabjc>Wn7_u?JQT&g(VFX>c=n`ezNLNufA`-CQQ!iu0F3OiSxT*xyapYdJiGANXtHH$V6?gyxhTw_+#2!iuh#}MJ?{S(gp3I70Di|3Ad?IS(z0RKw_H!%^M3u?2ngOBh3S46M>)+wM>g|3j~;uQo|Wik^QQAoX%C6CAK6?G;Zre~=n8w=QdeiSd+f?8qZF_8?heqMLL@RaD^{1-sikE|V~aj;H){;|k?tcP}|5YTl&b}tLidYXB(JUd1oaI-;%<RmLx<hRMPnw4YADw-eA!K@rQ0G@i)=deBG=%O3JT0V~@akKU*x^+4AfESWBK-1cP@@3nF8toK0Rj32?7s*BY<P}6q`b1ORB%iVT0M*D!u28d7XetU&V!w3n!h6bY_OER#_!C9G%W~$|RmM>51F1o@h<hF-u=fN0HjI&AA0t_Z+=#9D@az34A&jVtTb?y)w$H>Kea+?TAPA-{#xs6w2++g;((-pB8FUa(%3{^x5G!(dW4=TVPVQfdYtZ5cFI_Uh_i=qv=}miQCoX{+`PH@?+IT#9K;%zHsWGTnc7gNbk3yaFKexb17EzJNhPaH@bj)Vbx`T?~kVzJnZr6hn#DOO`_T3RgmGZy0qA1}~{p&`9OhNRg5fS~-l|wi&3^}JwvJPMeq*}+o4&6D8&?uue3n59GoJQ(@D`SV7$EkY)A4u?`mUm&3WPl<YO>igDJcf>*|Iq_%Oe23#(x)4Nzv5--U<AOO9p?hftqZ?h07r9OW2Xr2nB{&eE)J=QyPA(`*`T2AsWOhGgqO@hU`VGzX=E%&S7<xXrYjTnhyuy}=OAgi_mCafxB}w3z~2a=tS5G9N8i}n&xu4p^dGB-h2b)2UZ{wDYG#|A?x=U4{GrFtS-_lmG{p!cl^W@&Idn`(2$r4ODYCG5WYiG+DVV^V!{paLHJ??joihg65gh|w|5eR*b@P?T@&Vws8Gi_5_cM>a1Xq;yo$!j7p2*2W*^EG(SF=i0HdW2TjN=^x)z5@K>yNxrZImoW&PTRSPeQ#xyTJtsrA`X<fCBs_U8gC|$qwp#L;xz7+Ux$W&}UbSQ&UV`%X;L7onFv9MFM3Y!Mn^uYLy`j)GTcQ=$&hD71obG|M4g#t{+mq+tq}IW$fPquGW~ZPP=u~aSJ6FsWaPjUy+@$*EM1ut>C?e1k1Q1SSK23!@C9qME95AM$U&JDactjL#r&HvX~`gFe>AC2yRJQL<4Z_N;B2$p%^WJlVc>1oVsu!{GdhXK+SWTmttH9pmTVI42Djt*%x8pdzsT?AQBx=)~*kNVHyI-wPEWJ($RT5uCEyunbBm19E#*KXw#I_Avq?+nF}d07<;PsA9;UKcGTVXXw>RIH`N_Y69XywDy!|1{prmSuL@zXJ3>hI?Z**;p=J$PHD1g0vtKb~_}90EQywvplD=&><zCs}I!Yyk)ofxvt6;Oq7wuH`leA{gj;MzBlgcO_hh@{;<(QkNwnuF4tM14x22|u!Jw@OlY|hHZF~FG7hOXF{#_=i*neOglSTlub(bA?I&Hzi1l3f_=N@JUAQz8>>?UwTRG;63YL-z90_xpnQj-S#|_A<vmlL|sXz!O?PcPo|ToH-7f4X%<TijG&Ien(mY*G>3I9|@PX8>5+T2`IU{WYIFXrkuU!ACcIaM3_m&8jW?K-tjc|6FB9_hoSHJ*UP(2ly8Eod4@K##`!Z9i*}s%B5!MipNJ}AxV1Q6GE`73zh^W((*Y&}Ej{bTk5bCP!vdm3K&e>|r@jIbe!RUxUPh2&h-4KNApSvME`LE$2jBe_wXI>FnW&d6;*t+MrX>zrgBQOyEp%n@0x+54%Eea{;;=6zg$bb|deI`*5o@R?b-?6xXtB4RZ~Cq!nmIFvA(u+zk>M%&pjbl-9hN!+KJ<L~OS9RY`^XW`?j|SR{`vU?e8ltG@P0Ck$Vkm&jjPk(`(?HMxl}SyV$b>hIp`XyoM6wAtSvdF<c{S|PyT?o{eX3{MI5%_UkVhB7W6&^GqcO^uX<`|N8L(5(An1%#|hRoWPm@FFuNc0(lec$x}#pg(#O~X)gtfqs)R5qtvEG)dD~4X>8p|?U<v*Z9M$5YZ22o$HKLK6xfnjr0N6lV6I$1%dez2X%M{#4^UFWFPn(fj_MT~Dv+;m}7bDRI9UIy?F%EF*=*>VNr&kJA+qcjRfcQGiNf7T|rI)ZHU1oIOHO<wKYZ?<c$o$XKM~@_jE8G8hyP5a&ZbuwKW5auu`1uX#Ko54Lny)gF0Ej~e6W_p6szm?LvD#CB%K&k&kEGR8kx_aM4xgA#C;<@cOTs})*opGN1Vq(pE4tN-Z|`#Qf%Fq6r=-EYn6pk;6vsar^=K7r<@i}1e|7VN^Nu`mezV;LONh3<{{R}h>%N@1GMsIEHbr<ij1GbAySErAw16h3sn$DzA0bog6fLC~P3kAFPfN?~6fyL6?gPP>DSRUN!u}65<V8F&<cLc}O~E7VB0-BKHqhuDFx*s>q<39-Fo`j&MIa{QSi7aZh)OeeeZb59^xc^}@)R@Qlau`}vT7eCWd|GWQ@Ox4%D8^YevLv%9DvLvAxs(Z7WBr-3R@OpOPu4R<kngD_5b6D|E(rV%zDi4Q4&xpz_le??}{L%qXAt{M5V?{AkITgbHL^xV=6N;GsU{}M2qN_pw=*Zqf^AuX4IG29@$&a*YtLS1zcF3cghLSlQpT(Xvp7GzXgLj3K8f!XN9VTEj;UK^S{@xDgB2fZc9|6N#sQF;2{gK5##fw?j{hM?9U*kE-bn78;Z(9VcN^OWAA@J{vNzp{n#0t<5!~r$O+^a0*dZrDJ#G%sSWdImQ@k6Z!db3>b6v5<r1|9B71UWMMOl2#XdUKe3R=c3K)t45O)H*0@wl#lZuVX-rX9%1B4C-lTOj~w_E3n4+$zBI%DGVK;k-J{zE4sq9qDkmd8nk_yy9XHNt@O>X0je;jk9SF3e*9fXNUoj0J`f7(q}d0jAZWM$6=7S~{JIh)%@I5Sj2PEDuE?zyv`gnkclm-=^G-PPxAwFVIMczqgj2oW8E@-+go2$jRGHxjAQaxvo8P!}NE_&H1*kUFBYFm35}$)LeG{Wlv8WiIDqjlb8FEozvG{rYE|3?rPt*wQJ7XSQ(~rcVq7~+1q9N=IocX?f#bg$_%%;r43mXA9oS+KYc|$m9>@l*>L49!_9Jyne}F=I`g*T%$`a<!}Z%(k0v@26BH7u$uRh9cnzKlqH3mwHyZi%yjZnOuSDgtr9M$}sf8M1uu`)$K2AC(p%jLUV;V;GR5>%B(cst6_zcRR7DI{<!l0UIq(&4#db>nAZAPLId<;=YNJu6Lf$BO`R&UL|`<VwWARtHpfj|O+`ah@dJ1?tis=m#wRc~&q-_>=xe|rW9LJ3LXSS*=tY)R1QCN%kiY5`PdoLk+9RHNKvAu14vW?43-mSR<-r6w8WnLfNgf@(uamiSuj-n80}XBMC6H{<bmF@F}nM<&@?OD%V$)=~|b1m$gLcw{1YWHxwXRWl{-@mRIEcIV!<&JLm!=p*BD8f98$13&=KhbA@Nawu6M-tOE-sB3i0*1K;G9MR86V7aNg@9acx&N07d^Lwk~_W!Wz9Bu8IH-6~;ZFX)KqMI9I0`1-Hw%hN<S?BC51Z8x2AshKL)Q5*=BxEf~r2|AXO`i#4HS4*h7OYTMX`n)3Lj(P~5G6@ESzk(h=BA}aqn2w<JjzshO{IEiVzQ5?R@1O)z%Y3-*|1hm84XV=(+H%RKc5e7bYY_lSvhdhC4<xEW77P5E=p}?L)TKObIL3%W*CdlXE*kZu!Tj+3$-u`gMs3~QKJPwqe4o$@Gei<SgKA;L?|sw7aB-vrD)y+7W@r=KA#TEVv$4>Od@$CE2BU_aDjk4<sdhk$1oa=G;hKOsPP2!)>@Hhuwfuey0FnwYc!FdTqp<4rUnrl29jYQEsP%T6$Dx+FbEW2c@Yl|*fA-qkU*-qh(<Uf5=x2Z;)7yBsf9t5cpb|KC?4j(OitLZgb4-(28w)i4)mIMa6U>KI5ZJ7tsxvM!kVDSVDFO`HIXEER?zH_7N3#PFod1S740ApdZ<Ia>#O{)iL1cEsb({_#+nq&&92!rIj#9}fIKccL*Ka1+aLGw=GC?koYl<a*5+hnI9DJ=;_J491L*T{pX84GBu9eKk-xJUGo7=FCm*%=Y-I)R(t&>Q*>Oc<$8q46t;3hYQEuLv=@1;-n@w{w959X@9qL-Kd6S}<KkS{&ahn`YE1p2m54rSc>tJ4O$INjKwK{HG(bORv9yuJ&!hrg-n)!>r85tQ684!pWx)m3f-sSh8C*&Mm(c-tMgM-xRbSOF)o<w%gceHJvot`Z-L5qrs5DrjOL@>DcW?Woy6?8`}(xKzT#f2LJITsWZ7z7G*EG#N0I2IHWoQ?tu3Qk3W3r=7xFd)HVVX+hwj>>`J(UOTE2TBKnSECvvJj*0PI>4DQB$!8Ff&`VlODLrAL@I<&!QwZu@L^;uip2*WhvgxFfGBX00fCVd1Rz{oI8;c07Wh-}BoGN`^syF6f(9xpp4UL3!Fns6jt@qDep6>|uD1XO;{x3=Tce|U4I~n8i%cSsnqG*@sLk{=(n3ncqyc-HvXG)1>5?LvM)-m6GQACv^h6;c9ujVmq_+VeWYnQP)_WnIXF}phxlj>sAsE3}DIz4BOv!s4l1Rr0#o}@ai7cfge3+1c)_Ot*8cU4>=HP;XVi=hP$wETODjCMHQWyt@LjlmZh*U&$B039G(TP}?PDKRE#4tLTk`kto835tI$fbp0h={Bwf-!mxCesIVN5)?77(aXT)ntYZlQLrbR+h7VDlD%(OI_WPWiDQ2yEGkhEN@}l0Ugx;As!@%XAZ=Jdq8y&ibUt8`hy6{gT(S$6tB%%A`42bwQ<nE!F!m94Dq~G!aO985>}$|N=DCPq!glNVO>ZiB_$cPnKBXsg_Hva4H~Qr2C{VFNg@Fs9_oOA616@bp*IStMtB^e2$4u6dL$wcmXgxKvPKK;4<tXEkrO2~+hE6frc2po*g-E}%hu<kQHoMqp9-Z0d?6be&+_y6e4H)*bekGBG*&;;Hf%l&1cW`v6o@0E%w&Tj0SG2?snN=BRLf|s4hv;M79SoQB+oO#6!<t9q3ljjC!-IA2|>AxT0}xDA|VAYVw2^&s3o;5j>p20n-vubAjJR%R#w)Eipo-<z$jdtfHb4(H2KgldlyuSj7*~#+0&SjNna^l_^Pdi&a-67Y;;*ehnglV1s7f>wQ#IP!azt5>U|I&uC+pn<l+G|aw39RxpeV~k4zFF{}>*EMbdKljXIu^0kf24Hp-_*;_*&eBbVwkOs}CGdkvHH*c&}lmM#Qgo8ps(r`AWUiF_#z%5-@&J?wNnT}#zvx9{>zlnKg%Xo)hLR0fczF<CV|4T;GjSt=c%$K=64-eV~n8WJWdC$Eb`@>dv?G`d<=vaHX@8yUHLc3?hcd6c9Wj6NthsI1*!#WHz73j-vC{)-(;Wx2_0<w6!;yUV4P0w*33KAbn#PCdIRA~v^dc8#9SA@)sg+_YUw=k2=5%Z#fnu_gb?MQy0vuv3?j`B|@Q{7!q_dQ<jvsEF+Al6^OOJ3rgg^{3lp^~TziT_Zc!ls8>#R($MUY+t)lx$*P2=KS@&4Lj9Y{ag2wITcl1zqW4w?{b?%{p@zQ+Yr~AI_GjWeRZ$@%^#bptGd;;wf<&pr*5%nH~ua@CNoENz3%((5b;;_n>)9P?!B+OPJ4H`y`{SH>iWLxU4LIp*M{!swr!eo{hqv-$zGTBGr6%h_g~cQ$9HVkQX3ooBBtxc%QZU`i!qUr0$y-JsLS8h;rjA7`tqV{yqu1m(KVee|ED|Oww>-;d;7QD<#hDs4!PfZyR~l5ZZkE}Ip<vZJJ&GTtvh~0hpn-;%=|=kiSF3?<>=nj@$P#(&ePG+9ooU};c$=bqG@UeN616XC~<+!&imb~*!}J`*_U(f{@T2{?Apz&yvdo{8avnR)%VTSR_1MIf9!_-y6W`vakViwUT5$2+Z;2Mk<oQ{67xAaA)Fx$J%lt_-MY|JPj=}#8KHPQD1^G9OGgnlT$cA?>E_?uowV(LRdxUF+Zfq>$FY5>vNH1-K2%wX_;O`A^;}umT7~2GmM$6YXKU%}4q3auw$|A#CqUQ*qjeyIxtJKkjMh_Y;&|**W1h{iRSQSUL6l&nD2GmkS{O`5Mg^D!s5Esey^II|03ZM(au^^QkcUJ<i8v0UJPkiY0}K(!&x4}?EflGE6v80P7=wTT1ZIF_K!OAWs0=Ig?p!JSV-cKxmjca#3Kf8;Acv}_hIxv9*UWhqDF9v&U+|cHUerNOk%0t^#%m&IBV`N;oLIAurWGLJ@%eAyMToaJ1OVXjZ?j8kuaAlexbvdV%Nb|MQbD0Yo4WvBYzz7F(CZcT4m!{Dbj8d436EKf#~ePGCPubwjXfyw!7+>+(&S3<>d&amae$1>xpVKkbrjb1BXOn-gjSE+;n-WqVn5(FMKDc(u!-gCeTwP1YzPxMyk(eo4XZ{h-1tiqvtR2~pjj|2@Qp_WdxJsmKa-jSeM=#BnhVsu;Fc2Df`4bI7>t6Z(Ej<SZy4mS_Whh;g8GJmo)4I%u%ygkcd>vQ2;!VQ3pD^@$T347rnG!3{7x?9msPA-0=&T%X<T)GiG#xvmQvWzvRV^KAqEd6dei_(eR?wXW5%Alk%h6FM&K!W##OT2($Oznap2R+O$Q=MwzV!TieXPyel&9(XY(Qu*8pb8;tMS2%(_WvbSky`!$AcGl5a_$8P$1k+oJ(E6^No9?ZJEj7SI?`q^Red#1<4JFiYo~V))+t6NI4vJD*5w*_U~td8s?5fzf3rl{NGIZus%7GYNcz73Wab2>wHM7EEu$vd`>qr>07Z)XJ;<(04C_(jg}q+iNri)=mLtAe5jUFky-{O;)Dr(>8i)Sn=nvu*0td(!oP8BYT`$I?{^GtzaC$y@m~IQLyP`n1P@Jc4{D;0>Q8!<}U*TtyN#9Z<P}RmEc%eP8S29pu{_2tj2SWbeK#PMb6;}k`DV15Fb~?mytR!PQ}H)aR!ovC!1gH77hl*J9@r3U&MgMUJXQ@R9v+@s3lSY#D1+7BN!8<R6HPHHZ=HYLz%?ugpM<wg_2WiL7P&NvpFrH_uXT{hw6FEkFuWDx8{Oi4~xVr@+XzCmmGs;?Ihz&ylv)uX(WUb@on)lEF~PI^^5~xTmO;7FG&>rJNjlxAo^S!&2KBgPFC$*w#_c_ps6J$grrGZmM_)n<z#`<3wVDvWny`@x1tvyU|lZ_i}MDlTN2XLqn+ad;{d{!am`jrHfp;XMwG@<b}h=YKZRLVkh**8!_rJax)Oc>WqcFd>fg#ruP8vI143;kdF~O!X$0{RdjUmFh*MvHA25kH3xv8te=cm0w#Y+A0LL--D~OeyZSfaCB8$XFFp{N8JEmrzu5Hlr!0W@mbj<I!gH@>1Rfqc?4tL~+^Pw7d;-H)0tu!|o6?y49s5g5C^ylx6J>4$8^?)Gc#F7@D{C<}7J$*3M;LsP~&NB0*h>nBSt#ok-r)8Y$bQ^rd{(L@ayR<$ftUI9SCXKc+$s@ig0V-ZJyex{OlG3y~&6FYZ16DLABR9bVI>-r0@s`ZKu0)JMk$rYcAA+l>BYRj?a4S5Poe2`{%m9lF<^P1fLCAhd7W5B9s^l}|ph2iGp1q|g<F0`H0^Y-OUnkU5#0D}`>f~&J<LeTYr3#?36$nM*1?a1~(GZnMEOgvK`1L+$r6i;4*Yl>6Nf_{Qwum?PYfC0Lx8HQ%q%>f!N$lOCL;9pU)(Q>(;EtAMUkbW-hFYcBFLiPqxKge+^l$d&{?4!F(vP#mwnCy@ztEWUedU%{93{8^q_#xzl=NV4_(trT%|*hX!f8g3@lEn;V1`5-S}w?D#YeexFLH^{NT}{SF)k%8n6&uNRD0q{{>LVZ*Z~1F47D{?<VY+hi`&!Vn7PRl;4PIW1P)p74xfUAd&g>&w0RL^rBr1chBUmwSlLA1RH9WWk<{$%(?*-b!;s+nk7nz=Y|Y56vqQ^LR<^gtb%W`*ge4M^W|oQ9{Fuk9kq`=jf@0AQ{dp(tWV0Kk33~`^M6-O}Vrmelzbumt_ps=gQhsa;g1i7%5DpV=4H5)zm+FcBeU?T-*h*3#vG`ZxOQ)u^X5%z7tmqm41R9B>h_9(9;^E1W?L(ppNxY^aXWPFZDfkE_+sHfR1YsFP9Bp7tKp7>4<DUY_&rBM)i(Kz|1{`r#NA*8W?LP`T%SiB?v+&7awDv#S_^COov6`r6{mBHpnnm`ZR|lTAut~wg-o^>E)Kq45*;SHgfvz{1RB5Q#@(<R)#g&7o#+YD3!WnDjvLiAIVK*&9Ni#UF8(T7KCKA$~;(0~a!}(00=7ZpIr9{gP2<_oxQ38`*oOzDbCp0l7Q1@?}4u(0ywMFo*uat!E4JGJ>g%m!t46ViMY&14Wq@-n7P)-Ur_AJv%vajW)`0x;8##IR~j8a16IQ6%XpfFSP@rG-pvL3+<Xw)eEKt<HU0b6F9NL-4kM`W&uPE2X2D0Yek?}n!=i^8)pK5fYj*01@Qd^KvzGi+McYnLiw5byGLk_k`;mN@B=mnII&s$lcb;k!iml&wg7fh5GsMh6Gwj&W(oS#JHB0g<<X@TNzZWnbV41H&R+P;OZjzCczD4^2vpF2M@CA@eWIP_zc}hMtYYP;DpHjI%I-vm;eMj8_?}9#pJZ@R8&TT$zwy7m#&00?X=m7<?tu%K{l_<X@aOFbVSZsOQDBB%;Z)l49#uEE>U9M?h59{_u`UBx@@lHCRun#z}DD=n!R=1-tGEfM+`5+D3oETTjq1OSWQ3)xyfK&~_|gH2SNM{pd__LB?s}jK7##osg00@XtD)Y=VB8x4Amm#MeBxSvL)(9r3fOZW$>cIks1`V?u#25Y5d+l4p7y3Y)DsK1QlrqOkCjq_zkJ6qe;?wr^7G#X`#bfI{|X^tt{vso~3c(IsFMRErVQIry)LRKo^1?X4T2w84Q9>NVF=B@IF~*G3r)-67Vjqjyi#(#9gjIqK>y{;yDlyaj+WCrWZl-YtIj28CpVV3=>+2qw;bJ#hs6#RZx@Pck2GQAG|&HBLDCN97N??T@5=QpRH7FR<JNZqRsZpYI<LX~VgEPM$rJXt9^65KY0K_l-0?{8m-n_J9y3+u1VO7CJ8-;$`&8fV!}~CLeQ;KZ)r3zA5#Z!Z3XN8B`66I=>RuhjE6UA-`$`cYFXxixI0kmlPXf!jTTW3iaVp%3BbnA)XS-7rUs6iGMS3oX>}t&jP_*APGz<;_mP#G2F-qFzjjzWEaj{5ys5XC*bbXnz?={p8rt<!T?Qm)%J5jHiI;PJ7~F&qMb#vU!|s$+WU`Y{-j8M@VVzt(Uca6YyPz6T5$}-f-R&Ij5hAhc1mY$*kju73zV;LZ|>V#DD$D?aI6w#Q$dseiLfstcuX?YbF9=&`zLmwmhPlFk7kH)stDj|>agbN=^1b$lbClaCg_DX&cQt8(_5vA&AcU*;YiO($Y3;6{xeBWSB>=uRdvhMQJ9_YEsq#&8QfGb)H2LQW3s4L`&saCXt)9tN&YEq;K70M^kG2z*Ncj_>iZ7qa7kEr_k8Ll%5FX3{<MTkR_N?)`*Q!`uNWvHCL{JsfI(4k1h1}IDPGW*vx#I1D(^sOzJCa^bMqAk_-<N($)bX)DvSzsw1C=~Zjnr<h`$QE)?9jmj>gok6Y2Xfp)_}Z(m8r~j4kRuEEjD!BK0@$gjcy{ZhXX)ACbQel%W%)DvB2BR4IzP0`#MqsQQK5{2tLEo#fB9t*L!SSTiWv?z9MgO9@9y+I%VzhhfmUCA8tmm0mh@?P-Drv9UOW>9nOcmrv;0O=8B6ppP+Tdb@Y<=wf0uw6qfGA|9E?Ce?rDl*E#9+Sqx{K)+4)2dR|=EB^%hAp(BduSmx$=n9PM*c(j@XfVUW=91j2>8fy?*>;E+Hm~??$zCGzJ@r&*ObRGn2>u8qMc)-GG7U1I$^9HN0KB(1A|Jd$2DU|cIBEhU?jAU?5iq`zje-FxV;QZJ4;dGs@;dQ6-EBR^0m7L%6NBn*c}~iDkmx}$7I{HMK9y2gVwAbaDYx$}aIOjoJF6@Er*%pJf{btFl;7wZ9PFZSUS6MHX5RwwI@sXisTN615!FT*{jGc+GLi#HF|S}Vt6O~X&Aw_Z-Nn$*Pv%#U14$U=q5EI_wzR4gc6^Q3o!sU@+?RGzmF*QiHzgo2Wk(<R6%UHJq?dTw0z`S*yG7Cl4VLCLL3M#BBWpb~Ozpv=Oocwz0sF*@&D*6CFd3(ynMrDLLfU2ahy=tHpnf`KugWf71_?^?;BRXA<crcycQ^2m8pL!s?KYM!{0M5)wa4Zl(v7op#!g2<qDld)^yzfNH*Sex*E+dHl`?P)8sSmRt&o4uthT(~5#<gRX9wOeF2e4}^kdM(Ivm$ex{0s;y?P!97h6xa%0winusv#<`{E~hCvS%3be}A+a%{rNaWj|pz=oET)WdR7r_lh&P+Fx#-(R0@PFvkxhFm3eR=11hi2^CF0}nt>E3k<xI@9T?vsJdn@JFCa8X$sD_N#4~7<k5Z<+L@w#-ORTs6L<iUCO9ZK%e?fz1{cCt73P`E6I+*Q8c-?RIR>Ho?5UyC^0>$?LzvHp0!NTO;0YGjS7H+c68VLxYq}eveJ{fp?M-6spNttIo2m!P!+#!f4QAI^_@#o3MF0OKQF3ghG(Yfvtp>GASZFP(X$2`l#rjSxALYLCa$BsF|IFgNhV^cF{6SiNRVE3sYhjV_DoyKD0wOELHWM7ZI?YFKs;2LZL43XDw%KS3Ylmvb3Xpn`}_AKy~xuEsvYqbbd*z-jY+f|ChXwuyg?6X9sA>UX1<+Lzc>zb2+){=V)6kZh7fGBz2nEHs=(7RBD;B}F{7_0x;ONMUR0;OJ5q2#oejZRCz2zM{=_``f2P$b5|Rz#S>#`tl>7mvHBdV(8DUz_9h&$$`KOL`$--ovDBW;Q>+h^>JTOSghwQ*KTt!=S3!bRBOH8|hlG19KA>kGWg4aFo?iMwh5NxO(4q*1WC_zrzY9m@}P>n-;YhTmhw^Se^bdeVWmJbI_og}W~M|UMr$(1xL2>^kadq8R~sGnx2{{kp?%sqrI1LZ!lTjbmxI)o&kAky5dbMNg`8{l^D&sZ{0e_!27!3$tC&Pn9lE~gdWCszt4#-UIRUPHxZqr0fo7o~h~6%oeo^zqx?WRs&N!}wOg#8IspTo)MvCSXxQbN1_#==<R4Ryjwf$u<V}Pq3Qex4YQ!EQQzJFfVXHgO}gS^25#YKN6nTmP%Q*zPra(B>5;arUE|G@s3UvqKcoB3_i!NhK-o=ZVyN=2XOp_b61LQu+o9{aPbuW&;C_M3PTm@$C0v4;lJy$+f`gv^!Hd1Y6o;qkRlO&tGtB7fE&p9%@Ah{`sW3s6{GZm8haH@TO_2|utOmx|4<LwR1VV4W7`P%<`#+)3A4eT56EOm>HG>f2^|Y<{%yA52-vPD(i>*<-)F7FKp6ipl`I39q+_sOi@?Zx+~1_X6P!4gUy$y@8&k(c_pPfb&05a<2i1u<@uIw|EW2~|I7eJth{Y|>rlC+;rJr(i>n{+oKEvhinWX`1BT>i6+CplV(tbN<W1q-@_@xXGdY_w&tlC2W8lDewiRE{KEnaMma11cJY8OncB5g>=zuKmlKSL1H6ySy{!6O#4L%s<m%wV2q-S<GunT-d}AQQo7kfZk7T&@Eua>{HcqWdWmZ1X++M`c?H<79kAdT;8AQh|!@X;G6n01imSt4RV)aUC(l@I7m%9)BT70-Gr>TL{i!seZJ*l#K^*fxMh}DPSfdmMbcqWC1541_I_VOXMk34xSQoD1?wZ9`Ts~m`j>CXufOfF(L_H+$MaYJLee=#LLSuNhg;&o<K4A@x&*efkJw3k)Wsp6m>14ebh#;DTSDeDe@NRcKQ+50z^6mU(cyGXqoPmTmstlrN;vGF4y<p4-=<qRGV)05W*2<#(>S{tb1K1_zD&5h;@k3x2@YHAR?CI5L!`_nF_{8XM_{a_k(NqnE?qe2)AM9)7y?a83qb+L_za6r*j1f9s}=WsY6QhJP$A_ztoG18_#P5---0qJ176B3H$MDPa0H2QE-BX3Y^A>1+1mde$*!0JuNn+C%AZ}I03<60u^6)OG6~2)>G!@2yd)(4IWKgG6o2tEYb>@yiB)>a%^@wI%ch>e@(X;$-44BDJu)}!9WASEE4q{gdU>N3#tvq`)oLkT5fscpd8wyDB&Z(6((UQP%BTUXZ?L?U5<Esa$qjUXsLLs#6FK;njnG5%D){NA!AB5Ps#@zw~_!7Ycq;#uMTLlr73^2L&tzq$S|$y!1fKlqS1)^EYP1nx*Gi_0)CQkHUuy4@A{f3S(y?U%=5fYS?(-p@0D-Z_H&`!eDi)4aQ#&9cBATl1i;b*6i?}kG9HHYah!??Yfg16Qf(hs6Gn<@(#ecC+9RXTs^Er0#r__`yghA~h)R}kyJ>ziNS33NMf{&G{lTJgO3a<xT;WtcTM;C{9Sxo?C~<Rz)=^-Yj+jf2=wOe$A}yO8RC2(_8_$RJGNq485VrsRr$!OAY>)Y*%<v$d8o0!pij1ZE9<-Mc`ds*=_+g)MU6kSi(7+y6sK%#mn>0d-Zb^p#VvcwDQ)YY|-)LB)WXkV5_I2b`!J;38G58(<p~X&nIHXQ@lFuJQg0)X2mw|ks?((u<vXirBn|F}{C+38$LmgA%3kfPwqLaq7N~qi*+tdJqq0H`6p&|6MiFKQ&9)LEYp&UxI%0Wm4wW!;yjDz}y5t7&uK!<<oDem&M8<J>^j5MJCCh}h><rbR&hvKM$E5D%+9^q~UA~d*mCjcMufz3bsHnu`N+0n=ixx}6P9sSWqSd_+Y(J5h8&{m|(6I&1qOZu5zsq9$|N-mxQzQPp1CwfvA+)ZLbWbc-Lpkl$S2X48ga)XaR17ITm)AG)v=_mtrqR0P-c99knb_qam0zW=FBrs16k4U}0Lh;}>rlBVB5XA-WtivS<3RTvyVXPWvC^1Uv13+I~{RqS*1`;Q?=+gbZEGXV9gH_&D6FoSL|FDm5KyvG}mYYZo;9<7)f(rEX{8<)j{pj+<GOOl)xnWI~8Xsd!3`HMi!KQ>ATYpd}^wZz9S`YM#2q4!70Nt*CMI%f|%mKBK_|VML@7qp}m5Dk#3ZS5wsFk{&n#>lk=d&553V$~?ng+=}{OLHpem^fx<p`a5bRi-y0KCeRx_S%H+mn${g04WgDh(_Eapa7+l8k&;0J`KQmoOKSy=y`}Mg=$k=N!Ye)xYkirYn*rC-`Jjm=}1n2r9$9TGbKK!Ogc30~1D0zeQLgpUCF?ea&J1YJp@vvPT2QD0C2{HGgR%;F~P!-gf=JHbU*5r%&#g=CLxFV^2BX3mykhCJcD}(y%pUoRx+Li#P<LT*<?75&=PS(H(%`TXEwgNr5}?lhRgSwdjORWJ+=9JK*CmCq2pqR5j9#U^1m>KDCa0rpD*%AnrOQ&4^5fCpp}wM(&7N_^COVp>ORm{WGN3J<x$O82=xI+3ky8i!sTp{iibqT@XHU?5fA?P)knzyI{2IpynI#8d7BF>h%U;lu?}l3{BKL7OKfI>7?EAFlkA;2q%x(T!j<$A8#5w#w*tzBO?*MSHXz$(d#0uSZ4cK;rRvz)g~NU<Kns(I<VD`et{H$gst`mZ2k^mMmy!yqN0aMFb!S&EX#68H?U4+lpDC4s1l;nF62E)+v|9zh)E&E5hxhl>G&`hP-2?@gWtd+#os4|%2ve!J<2CejmlS6ABR#{xKxQ@1MK8}tb%ajs6_D<ECD*5QGtes2g)la)933y(u_xuTc|01i&~}JTZ<;zW<R~`#Z^B+0kAI-Fhav!YUKd-27)|?yKA#AJ)l4>m*zn}Xkdt+%xUv3Tb&~ORGy^53D5pM^{?wJvD)mJojHP>dNyV7M$S*^!}Icl8RQ3X*Mq>_K+@INQGph9-O6;mm)3O#NdOr6C}{htTPKaq%nH|vRjxa$C+WDNb&)=I?09y&lYm4_(=FH>He#Ze18%fy!evcoLy?)(@W(e(b%v8KHe;JHFn;^WVYL?gJ4b5lpBDj8OeU`d(yHf(O|e=c!0lLPuNsp>D7>cZc*RK*?WIF8rJedn<lWgXTz1}E!As=~K_k#ldI`B4MwY`6hwoYtx|{_hb7GwMg~IMx&d<Qo(g#zQ20+STqOx-dG@tQR_<xH|&0PKdZS-xHjMXnejz3MRNN`}C1s*HJ4Vs920O9_khE($zezM(9K&4h+WBs`g^O<FTZ$;M)&Vt%*dR=Z(z1Tj)qr@*sX%J%wPV!};<-a9{>Fn9!Nqrvh(+wE_<-H)sBN_!1RVFO(>w~dKAJiB5a28XMuam-Si_dM8_+~Rl((X(C)<>ImwiF;#BeoH>Uy?!zvnhDA>ok$jKD-2vgZUISbl@Xe22d!<0SIjKpHaf8Jxdf-EbG)L=#~X4SFs|p=f`$aoj-c~p+Qyh<D5OJPDcxD|13vOWI?(cQ8{k3)yAwNbY1)z>`ml$adjye{t?K!6*MAbzoBd1UPApx1zR5vsA7Q>0P_afB4$+rD$@*@77xgSmnI!-nUp(v5*{gBdhJ%U?kGi1VK<`=m)fg_?`B`D@IvGLni9lIR$nRO)yrcpZKB?!6|9J#YkW>{Ao5c3XT!V{pn>ocRbjB|uaHi%`NU`3PUfr4fb6Qk;QAhg$7@+EX{FIGnVO4&Uwxmfp>NV>om(;KG7&enkdz(%cOW=eX}IlNv8<{z4t=j|dffm(6ZwuDZzrjgdu}`wd{n?Q%P?wj$&53yN1f$ZgJ;{Z)cFrk1SeR|eYPiyIf*+<GyDbNbZngg`M<?EJiQqaw<tU^2}79_p>fLEg0*C~b0X*pIe2wuV1QL%hlH~9&6;m<Ftch|he;{d=GHtN1lupDAV7V*MqH^>C(s#V6cQJ|3c)yso*=fE`!f+2Pow=`J^*eUH;z~^C0{?CtyOPe8ldO_=(csov?ORPbR<Yo5)M2~zug?ftMdJ~?>3Xa4--sTvsfNd>24lNp0B4*e3`W4tr$R~7#_6wL&Q{Ue3XLZ5ekFIK*5oMc>;qkEvZ=C^sVR1=B(c5tG#|b^-7@)rSz~88d)Q8Cs}P!8*ueyA0V-j?X%ST(_aWxcH*rvYNIjIC}~H6A_#t#lJ!<K8*SROMlGeeQ$lbl_L`-sSJU}Tp85xlbIqh>4u^J8l*R}sb4|=Vl*`*w6@-A?g`utOK+VJ1?TyV6Q(F&{&{XG5ZJ$b2&si+2M$ZJL#1$TKd9blb;;>TE7u$?sjK7!%r7>%kFeosMQFS#tss+c$^|_%Bg+qtKVl52_V9h!5EQUujK42U9<Zh)Li0M0A6Mz_a0Fd>i(Ddg31KeWaJK!QWP=0gM7EGZ%QXL6n;wXony{^Mc(fl6ysy|-M#Tps4J^Ss!+VF9;zO9)p{5^PXq5^@Eps{7Ym>$al_~?nEirME{`3T;`r1cGSItGctI=DuShgW^nLE3VXaXfUDFhE#E^Rx!t8}I<sDg6e3mXX?MExjL2fb_n<rJqoW{YbitY1}M@v>;E2^x9_n9v?Nwmr=R6;_Uc2U)bQikC-n9;3Fu^lcx6?X5s=3h=W(gVmWZFX14GD6`pBB0u_+xyI?$)xb102SBdlPC!zz2&~O_Q00>`$I-o27CPe@>bGbp8Kc4<{9Cffg6sjXkEIXAChucC5NRX<azWPa%E&A2Hbt>5w{UOi+DiVkZ0?n?cz8@k3w|Pa@HL;ZiLWSqO!UJX>j~HJ#@)p72_f?@FN5f*nRZZ4Qp-sJi(E7(X(5ka#WUAjmxL4pM4`ZwdNt4gQ^_=xKb(6DE&EhIzFIQ3E<oLF0`>vwPYQ5N1_-VE(!laG6j1B~Z2;fKCeP!>;1i7E0{4_-4XR76`962$T#3v3fbm}C9zpOLWq3=yf>>pB23g`e)ua`idpCREjfayQf+#>x^OW1yAT#j!hirhC|x(F1{!^ChsGXDaC#a{cp9g<>_4`01gvBr6&nPj-NaZS5I%!f$vFuRZ_a-u~JA=X8X!c9gFA8<<97&+2uYq2;4`m#7myFJ84RK+58W3^D?H-7gQN4Z&jaadYK4v@i&-=rY_ky9x&LRK6l2&}k!Mf!+?p_yhXHZf+C#aRfS?5sLXVn^<A8xw7Wjup?6URFc;#H<a)M^r9sH)oaqN4q#Ze~IKavHx#Ghl03#-#>@F&&$*det=#I7#|teo_ZV3U>x^7?qN=qpWZ$0%A&J#bJ-%&16kkq|JSHuI_JkYU%M<(qS&_4t-`luDaGRQ&bFJ)r3$cX44NUz{?=KG!r@;Wd>8RK)!3LmMgS<illqqz&B~3c`B7`g55;qcrMP_<YuxAMzUHuYtAgk9u#OCdOthvL#{*yy>6@Z>LmB7AWBlXg7#t&;7}a6}xCSzbR?u2X_DQLG*W&<_<t3F-g5Wu@U3*0t78#VZxi9_6CU5{{ZUxXlomEwI?ag8eS!{v8U89^azTKje;={7^AU@bQYI1m3ybxCTa|@=5dK96dDk7tj=PnRH9<?YV<0)zTH1Y91?HF|@oBIiMovBG)l#{S8D%z7FxNV|lq{Gjeoz7znI^tZ=fL+HLT3fSK6s_iS5LWw$yWtCN>3Dp3P+SsDO-`41YfRqmF_bfs!q@Y|L89iXqw#3yRVyhGFypJ~{*+dmykwod?-xr8XZz2!W|LjSu3a5y9Qy$sw`)DOgVc|9)6x`c95#H*>(O68J}mN)INHs*#fT6HxkI>gs$;%$rCw@jnnR1rxL&rqHudmZdf;t6vxh*{k2UKN5{HKoo*&VwVUqL#+m(@_@gM{IqDuOxTg~4fe}2AgU-c8+oSj~Olwde@{USvf8$?bvB;^e`U|nSZ=qE(!W;=M=!A$4cX*SA4jdAlRnv6Lxm2{bOMY0Nnz4D`h;PGEE9<u0MCe<L(!wrY(-ASAc)ORE7o~<C{nMF5Kczg<xG}8o{Fk<#FG%qYP9y5b74!PtggE<D!1AyP~X%V~oD*)+$hmVF(z(5)B$!8Twn=q+d?nw5<E0JRsJi2&RnEw^Zv)2$6{x|yq4W6FH75Rol*P9lZR;-f7di|rP(6kVkvp=Ju61^0mm{R)^q2y|D{1M|G->5kDKS{yVRS8W!`<AK>V0xGtT-nQxO;8c=BU_RI&^Y9Dmq)3er5B_dr@xsFzqnX<N$MYdEZx=yZ=|?_)yLxAj>sQBgOnD`(uVZz@hoLw$AP=~J>CO`$3*$yA{#)Qj17t(T<;+1=N67jI4`xPU82(`*9ZG8C;TxKm^*w6;ESm1W7_?^@-xjW=x{*e(1mKS<i1#2^?=(rtm*!u=>@Qk$_k=@K}M`b%Us8y)c$!&oaQ-`PKou+l+c5q%D?gXC)Z{aZVnH6P-6=|V8%#XH5!X|v6pzErs|9p_~}CHiCAKfFjCzWD}HjP=vSu}CpGmY5#UscX3Z?uoa>f6WFvq%0>frUO6yC>&&@p=z#7qq3n!8?2B^Yc3OV>wuZpcc^BZT=(%_yruW45*yo-L=EmFliZo!G^Rs*7p<>6GLpB)U9A7PjRQJYQ0shcb(Evk0_eikB~5J%GD;#nZiUsSH$@d6AeJdUdeM3J2owbP+REC>2*U5G7sr1HFOux1zvX1KHegz>Np5sNsAn7`;MD4_%hpe_c7=s4v8uFv-=k;{=P8~G5d9|j?A5EY|E!U??mOHqO|kmL<SDm!dVGJuQiE~%rU*6@j#&9$Ss`ZNn4>oa!W4uJyRLu<_hI-$cd{V2=tBJ@gP!bfZCpg07MX<yzNbMGj(A!%u6<Z(XxM83{g4uszua4P^}zj+jZ(O`Gb#KrP5vBx1B88?nt>TsIK{w~q6Dl(Es&X5aKY>?i1Hf*DzmmAEtfpeRA&Y}awx3KoN|G-Ey`A3lr(2%+krH-8)_?(d)L6I~xwBUjx@JuSh@!<(PLdwYCesQ@r^}PZw{#0*zi}Ld_y~I6<{P$asIPw&_BhJ`?BO{{Urm}IdO9`$mHMtj2Z+hPqb<t1wsKRuy9_|Dob_2C(yb=7>H?{I~PLl_~@H2mYk*?K|%-MX_PT6742-IRBWIU(xZDAI?kAebx@OLcS$>tKbJ6}gvDtebegV`PND@kY+L3|&yArjK?NXf9XnM+5K!=^bnn6yNx(7N%%fo68O<SJm2MUgMXn_!2E?=E%i>=xa0+DqUenAmqifsYmvZn5<6knVof5%^RPSZ+F)n3WweYMtn^8f1=RQ10KJoSPos(J&#k4$-~n&8%>E(+NR^z#|&zp9sNu11q=|B5ByqQ910)umr94xr)hn{1&s|AzgZB1_QZT@CJKlyqJ-_9&GGDb%-4TE-74Dk7-Ty6S`FrrTQ6S$VkEZRydp2G20=Y`FlTS$BACVR6*55Q^KNpqE|*1qPPK1-jOk&oX|VLpxG|7rWg2P2_Ml24r$GXTq70PCtwkCX7!OFs^C8YcWbE@M5QY|(M@TwXx0a8wT4n7?0SS`=PG9(oBDVgy<44uS@|#FV|yJc;Gs2he;lB`)r8<>bqAie{;0@4XBL|-0A{dEQoJ+1qevFM;Y9ba=#nM7Bdi4?=~RfKn<rYD53I|`g;OPzdUctyhTRNyvG|D<iB`p<B>5Yl96=S{o%NW=T*{h!L#Eo|sn4lhK{RXv1h+2Y#>sG#p!a;^NV;Tb9)n!7V*V<*WnlG**WnzCB}o0Jx-n&G%9`s8$GV-DOLCi*iy{Xh_a@3L6ZV(ej&UHWebqUfnoC2U^_pQgmq(8rB(awEjDnsrY-dB!Y+=|Cc!`kuF4`DSMG9@pHgS&@c-@1(Tx&3Q5?MkhDR*s>%xVi(jY7$s(p2F)8Gnj;j;~LB3H1d^aGx)H@0!F-&Ld`6y^_9H3x;ouM=v3KcK|sQy*=nKX%p{lY`xm}zg#mv)3|_ARNfKg2DN>i!Ida%#3|I<>I3LflZV{ZaU6M2%26jZ9T$ufspR6l-Y?Itw0e2^wV{~!qg{gzyt0YQ#ENxNW;#W1{VD(8D}Clh4~XPM1tCRIxYG<tMpLU=2f~ON8je4e!Gt<61%<LW`Lp*o>^~LiU_0s#u{whpJ!9$}XfXHcm?)ALr*9{EUcd7XV_Kkg6mw1BqnA^Mc=47PWaM4pt2y_IzYSE_)8P6Zpm5wc-#ujmngI>y*?Vb_g_1bo9arpGe%GCd`M$UY2AZ9=Tjff>5vd{Rzhb9nPni2C{pQRfA>ks!=!G${k|~X{k2CYWP|*n|Cr$7gmCJrYaDYt>;Yl!dt~?CcF0<gF&>Xd9JQHb1;}^S9PI#LK>-J24Xo?jQ&>Rh70p^|+kaML07M5`QcVP6LS?fN*S^b9IPaw<YOndXo7{R!<<o6md%H7H@!%7;6N!4a7^~vWqs)7`Qy}2*{A?WpDe(L^T(jfezlrSskqy@(<xgQ@b*vgfiX!%Z0Fbk%$>c<X?>jq3+WgdX<bj|Qiv;cITO`LCpATq0d#U`~>%??4s6}HSt`<+!jx$p;<t9<Q2SvFh1r(x0NV^v@{x#$rI2SfpjQcHNwpw-w-94zsh?WJm+4chMaf(=1uYvs-rq3c45vzC}mR&BZd!8Bmx-wp^eXuzOun|i4%Do&sgg6W{4W7U24R(}~>Bd3a=0a{5oE1TT46qp51{9LIxn$_M|YQ_3xlW?Mvl9d<Vgw!O@S`?mMWsZGrs!1)qkzQ3<^b}f$9Akw=>Mgg8Fv8?OY5LH|TTT?+*83P-Vm88yKtHO%HqOcR86`Yd+(=uG6SZ`5OqO7QS7l|D^gGUQOhHpaK^2I1G%Yov7}Gpj+0|@ox2DCN&2I*Mqo`57DSidteODmrN&k>|D87M8m0qsKcQRl@jxQ78-$c;Zas}W2s|H_<9(1uJ>g!M*wp5H0Bw-Hj=i*XoOy$E}-N5|$zs)o22H7cEam5QhuzWHy_LrcB{`4%$FduE}<Jt%buRL`gNwE$9da|hC*9Dju@NywX2y!<VqLKjeyZ-*DTx(VkRS<g9rFAL{2HT!nhZ!d)bf@GPsl=vexx$p={m?(O80nZVFu862P>GHZL^=iAiHV0De_?2F5yGdFgu7G?tJOnw{YW1#F_6Q12;oL80Mynu&o130!DOZYwkzpVt$%R)21As=g+No40s{`tVc!IcoZpCW)Z+4He<};4&17)QrSFSjbOsF7pLKus4UySyYrl2{oNmxNnzz-K{D5*9POtIUJd~AE&LF>3U@S^q>+d6@2AsPMb$B+i3LDlzJj*q+G?w0$KBm^guSAb=tBis0hOF^A&&u?i6I%`Hfu%J0e);Ca<K2a7Ywk#|`c9k`D+JL?T*ShQ$z3teEvzz+B{40)ubF6F!v)YrYS{L8V1)tF0FpeQ8G(=t#Er}xal_(CLIO)j71SDSD`TZF9&C;>-3arK<kHrpv4$|7gJ+ks2aKG<y6S4|c#{hAhmz7rmM0?_qvCO&oDteEg!4lj6D{~`W;_mm;ZXA&oQ3s0)swpMC_V93U`>F~SCLM)u7z3&3>o^_89!CUPVKg6xUn#8R$=kAG|d^V`dI2l8dosiXP6tcx(Us-{>u?Bdp%kZkV|xJr^qlPc^A4&o6$9T!c9HB6ZoH;%@NI^Lxy+}EV4b?b@G%4(iE;V+KBH_5OSEU{hi<hrzUw9R3V%)V)aCI%f{vbYtrOL0w`{i7EmlVD`){zQmJIldiD6(1~@q{1A@I5cQukBuDV3mYLYjP9DW3PtXg3g6fV5z9^+kBJHl|GVRp;<Ju>v1oV{UXQ%0EaM$Y@8rU*lr(27SXX_sK~*Ia`9L%N<h0&5azMSU83sW{m3l-lxV8MAlJDjQ5hN7+62U56Me@^pZu*Nh$+6b<5MC8zZ9v~Cs0SDPvoIuTNv&ma+j2_kW?<A}_K+Cic|4w!~xSJ(JH(9+<bPrURUTV+U&Xy5t*0P&~fh$CSd!FfYu5K5bOi3?p;96(Vk3&W@uu9Al8loX#2@Ms*$w>;fa995T6oCD@cFRy(mpBH+;K_6j$C73izS7lGvSLdN!rJu<Zv8(FA4yl-oOv<nM)}-AHNH9>y8c$YfM?qnW64A319%Z)T;>Rp@NEv>@6o4dkWhhfZe%kadcj+`iZBLCNQZTX1(`V8NpvV@~CMkr$c9F$xfNYlBKEwPqPE=kA{=|uA89Y-dMWNMDeT?`*A?}0NEL}|PrO7DBS$g~%|3A@ybBYvbQ-FY$X><C)>(5XTFsY7x@C2*VS#TRd0z&zK1Xy1mAKla8xL&D<YuC|P1;!}piKZa84FHD1pj`Ws{4_@srYm_pVtPzk6Jb?4q52#>w_}7>8{`y{bJN7q_rY^l%;{43>0Vlc_@zK<d(Gbu|E3P9j-LIt8fjvORorG0ThszHBwjNb0c+h;%nnfC$7Bslw>H{~!l43L8fiiJnS=1zkEM+<q!9mjBqYNJ64IfURZrnb(16_k$b1P%qpIz<w0muV`&c_l?vHs#es=n`|DVOVGS9!MB3toMm8P)$)#nap9?uVKfWS^CWV8sT6cRa;K%$sdQHZ8gai}H~#n4<QZ`6MJ!2}G&g_bO?HOoHY%~&WI;<Z{KQ(A(C<kBunlOoZBDDme!r;Uw%Oq0(Ru){~=d^(i)>D2L#=d_OD6{o+Mi|eN(3d7RQq+EqWlT74pDlOc}%dYIi^Gu*=!hgv`h8cc1Gy#kUiKa<U#zX`4tTb3BU*sHCsoLu4_JDKBg<#DuTZgMPo2hRuP-H;R6D$e(+`lwEG(;2~y3MH&5PdAm3|xP-6WI7+75vddPPtvI1x+!5d?lgpPKNPe_eFg5d%wL+gGz+Pcr!@z>EdM^9MDekLK*=PSM4jnawwCS3yHB&+ZX%oe?0B@i9h+VA=R^5@|%5@)l$SfDj6#3bku);ojFCB^yFk{Aet??*ZkW1Q%!47*Qh)HIKHNRZ{l#;cskvo^3-gE`h%^FZ-dD=zr;_8KP^vADdQatl`Y@Fg)D}mI*q5y0}8?)dKV6AV`q~t{cOzUMN<ZC`cmXm0k1B=1^|4*2=u)-CZcchEBYLV);IPyA*7=g>Y=@vIoN7)_`YGU@c)*6l8!8Y;7x*KyuuTC#AG%xkqH0mCs3FQ!aElf`vkY~M(@=_$1O)_w$AGT2h_qoG2VB1Bz2bWFSSTZ&R`myNp_Q0d$9{NXnoGWZwaRduq{&Uh)*Q5VQ(JHtSx0e`)EivGfvI><F~uq1!`F<&oFE1DB3FO#`pA9oSzUArYO3@Y;x<W$A@guv*GpikVpzNh}bOSj0;rEjQf|7I8r5;u$yaBsM!i*#vw4%O%{r`V{Sk)Mvj3q;xs*|^zntT>;6Tyl0xF)1%iH%?@dLy$f`!=j(+0?Jv*&5z#NmVj6GLk2s6gDWo@T!uv*nWskTlu3>aRnXNCN4HE(?8c@W5kP(8UK)LLPZgra;QK*B6tV&BTS{S9w>lhfi6GQo)^I{^yBrsp(cnv`?A_j>s@Dk6v(IX0PL6|ysv2IZYQGjdS%vf!^!T_UW$sB+E6ik>6+pVP&DKr-jt2!#GAqbC#Ej5FD4No%xU@3R9AuBUGw1fO|Yen~IH&Vmo{RH`q}XFSbS)(5l?+k31&)3xM}M8=sa-EOtXMEm4GJaBsF-|6>RnqqdL8^Sb^4wZD+DtV-lGRpVp?DI!5&jO%s5}2q92vYJF2pg2dJhTaUxofe}Ya9znkQbol-Un|A4eoYSPO!u^q-6lpEL(B~*d)G!K8D3NyNgcjP(~=pzDg=cnA~yIRN=@TjSXq)Ol%6g7XL=~$HJevT)QF7lQBZ|mli0D$ydsu_a7U1%$S>DlfGIsSCLOpv_PXV6r1eD6z4Hr`i2*>czmyoltLwqQ6f?Px8J)&kO9TqXiSnRg@{|vQpg$Tm_MeuyrU9*6s)sfu<ly#aY$QsX~DjhN3x9r&ls*B74ri5h69^{QW!^fz^BOT;zY_GK8eYMpVP)9;8g=EuRx}~!As0*HyYMTliwOkU6edMOR>7=GZtUCQMpE;KFwpFKO-_N3js|SDMA@<pc`e4@ddxCS}H4{jcBDeb$ttE(0jVC$Z8S4bRypHDg9L97~=~jtyb0~<wA$y%H-^|INb1LKxWWUeo_K)!emvTEP%-w#Fla7bK3|cPTkH=`&`qFv;9xdP6~`8xNg%Q!8ryS#`(;4U_v<NB~qV!0rW8mFI7&r7085w7_U!41@C<u=r5?1W1Q(8q;k~d(5dG`zkJblOpr}Upl%m`K~%&V%!2!0kxA(^QAOm3Gi%s#*2>UCYIxo9)=F|SqBL0yThIp2Y-4B)r?k}<xe|hxUB!UD^7E9)xdj0$jj&n@LRx7amUiN52*|-ce>5Ndus}@pzQCG^!%#6#Nn1@sj16jA5L5Up=kZ^wL&c@|fJ~{Ekr2toEUL{iiY<s*6Oc2gh0k}TiRCu$T@sJPORBDy-rL~M@^L)J8Alu!{mD>dRYqW(+8KdzU{Q3CqzgMTRrQ9%PWcL|hbD`LS2^)6wq6L**7mp=(Gc+H)WLU`w7ffq4Y<X0wQ|hdFj*AGRF|Tc1v{Om7aVp(zQ9F3xhGg$g7`O*HwD?nFJdigMhdQxkc_QBvRHsYt`-b97YI-S(+8sLy@R0M0no3p7r$*UUh@xS$q$2(k2j-AUh!ZdzPCVGDGBvn8)gyYa>V!`;5W7YL&1|b`;10B;(xOX0-nVQnH}R4_n(yE7sdQ+TpO+!<<AyPS3q$EIj-c>MKh`%843UFBp-vVJk+SwM1I|k+-uZT&TT{{Vmk2I`MHRd^`1e=G=>bf!WgdSr;U!jnC_Rhx`NehZa9JS`MH&yIBWb3?NaHgeMy_TMHa;AfI(nQ;#7h!1W90UFC?+@U~b#E2_6><Vg9)vdC|I0;QWxcF-{J~SfflgU66xvN-w3h(<EIizF46-IDnHSeT|XhPAKhifud^&)rlPsTkP%d4Sme~9^lnGYg4D)<K>!$00g&mdIhy;@H`NXiFZA7Pkp3xcQ1UjqDpf7`#blgU+bdE?^0f!DM<Buo-eR2oqlSaLGv4B`^-2FVZ8P^o##wXE4R$sjQtFsFP}J7mB!h#Ac8K-sgpKRCegdeCB;$Li>9ESJ~S<v;P}rubjq^4FqJT?_>OakBB}8BBx(vZuy0RqjmJLVdmIO*9|TQ>NW4nx{p6`f*GD_8*>K=~NJc~b^I|oK^8y1?O!Voq)2h+S6&>r!V&zq{)U660?FyzsW)NRM$UGUu49U%dAu5<t2#^*^Xk7}Z1y`A9@cXQbe;Eo>;wQl9Z-j6Pn#$}NZ9SnDvn|swx%#)A$uKT}a3{<}E`wEZ;!5mvYx=U31h{ahQKH8V!NyG$+xcZ?lZ!~{&xEmK_de&Dk>^ts{t1b}{}(8=Q?YrP0xk2UY_@8zQQ6jG#Ih-O&A`Iv$}h|%A2Kqe6}S!^a>xF-GHEQaaq=#7`(W-75ixFXhhLNmtJjeaXE$Jph?%FSIMChnOTpFxxoJj!A4!_`kU3P!_THFnj_bp(+)a-$0G35F22%4!Ob&Sb46p}mx}ubJ#&)HqIbW0of!G`9R0Ack3NE|bNOjGP@a#4ols*j`nH&N3$VF7@G~SH{93LJ8*hS-@dCH{n;BG_7Yh=Zb_qWtAUc!@4;!ob|sRcMD-n-0#ds7oF{HiaAot@$){>9bqx2PaW)t1QgB6GTGnr?(PRD7%*iE~#?g5q<-@BX4ao3*Arp{A`cBMNn+2!m;67DNS9IM(+Gki;cTi1@iPQR?RPORh}8{~4<-l5dra*eMyVL%Nya7y{EVDEzqqDzKasAwY8q!vRM}$9JT8a3AvasL^`aNGX#{DU}h16w)ya0|Gt)Hvu&P94QGpEbgYG>zhu}t~JCV?&13BL6*WfK&K5)^{LibR6;X4rX5k~tM9$0+LkJf9CN&}o;6{LqO*HRsS-oRDWPy@$NN<&zFJqQDHi!i^vxe~_YwZwnrPmW;Y7(aCz|r?MV7LP^3o-wo=I0m8#*$6ctcU69b2#$<=(<Zn8Tq{H+s}6_6_Bnr!goZI}N3ZI3wcfrW{?hUR}T^VeA3524)CM1fJkQV!;(Qh(KMe9#f1*+(af6rhcEjkDZ&bd`pSQlt?q+W`uRRkdPjIAgQRvkH<rEF8sPFYb$Ous^l^!&ex7a7yh8dWFmy3RvDecPqD;QG#bjQ&HDI~NRX@**2l5H()2MU<qQcEP4tm=n>Rr-<g0|F(?B*SY|lcfN?H7CQ1uhsknGp6s>o_l(`DjPOap&;h{SPBraV(qTZ$V`Di)#9BUPqU(T7o#q0td5%_+zkkvHC%vuXJiE{9wf3QLh)ZHk^6O^IBasxmaI*9Q(O4Wwc2Ms2LPc}iu}noDNw8TX^|u9SmjVJeY`$x=iy;;$>ZEkj31E~?4uDmfvEaO0(Q7G*9WQ6#4vi5}s(i-Ps6EVZ#NXVh@LXDoGT6gSuEpGR0Nvv`qOJ~bn?J@rnM&CJrsWUgDJHw1Yq>J3Y+lhtUQ46UAXrgbx1OJ`O#7i%>bEY<Kk$>~q6zFK|Mm7|yn%`hEB*Qo!o5o*<GBod<#+n>u2tvQ;b<BA9oeYpl0P@-RWQpdY+qWz1IM?9TOyH{&grwUqThDmpXY7Rpb+_^v%BK`dwWlWqE>8_kitwofqyo@BkWQIlkY3!>fV?M)HJ7kMoKz@nH%C#KjMsvgT*SJ?@IHb)(>N1T`g!G{9!%kM51h<G+W@hy;g!a&wys3@<W1>n%NVt1UWv>cbAs)uH<nkoun_OmED<UHO7p13|Tr7=*qTNvZAyEj`%1gv!)`cA-k|}Bx4JRaTNLmSJqQ<#p?`b1xrikH42gJ4_=$=ZSnKC}BaW^gtxzu)+GwV+=i>y4Hp02zk!!{-kH|V9FH7n~Jg`{lMP^RYLJ%}ppjQq_e#By3_a+^b(aa>4)jO(4kl~t5mn-QnPDODe{5h=YUOKCnWi$f;o%w3CV$Rm~VlpbT{WJMK6923u!R#S>PbxQSq{XLG<rprK4Uu90>31?0;<NxwX&1c5JQP|xTVR^#ELPVzIv?dh$%kZ?^bpa6&1T>|v(i8>?#8Hrd1PMbOR>lG1R+t16AXq>F0|O*Lz=Q}8h6xOqVDQif3UuHC8~_NQf(jnA0tOG%r26gjBA*)l&q;|cBoPfXTnS$TX)jE%ynQT>Dxwm}>F1dRu`)#^2Sr4e^rnQPS<+g@fenvmVe<Isjd3eNH9;$<V#bd$$CT96s+L|xwrSMN7-eN9IMEBEJ_M<9$L3DWu!Ox=4x>}4(w9c@%j9C}ghGkk<rD|>xLHwu%i|grS+nBC+SJ5C%4$Z>6OE@{>&Qp6nHLuQbmM4?FX`)1JaH6Ng@<AqBb`;3VZE9dd)ngb{NLMABrz$~iN=hK#MfVzSMW5nBBj{8bh=HFA`*-#aXwO<uars*V=R<%od1#!gDSG3pidH}zM>Vc#eC}U<x-z&mA9%)BPQ7>CJp7}i)31-PRai@y0S3z;fMr@m8jH=4h~O205e7b3>1l?V4BFHoY@|9V~rGu%w)ru7)C@~5>n%c01Q9?0KpK21p<Nqm3bSJq-!B9mz1ixFzE-_tv%t7GHt)j>?q#{w41Con6rg9HWL#nEBwEkV44`PY85Y!&Gc-jrN*nmR)sJ;=2reE2IRNG8r<Aa+D>k@T8Zmev_S8(F65+Qx2c7!?;UOFvlq4YqAkEzuCk7B7tu8g1S%y*f@`rsFPtG+NS7<F7OQOD3RC=BR%Dk5H5zJ{+$O_l2RpI;`J7=nMw6@Tv?(4|pcS>j*Ym}w9W9aal**f!v$PsjUfCHp`@c1WI<blZD`12$&F~41vYT6D@p?py(nh&YOu?lKD*zzgszE;qYtWN6+Z2@dOzh<!Rhyz1-?y-}$$J$ceo>qoX!_Z~X~0G%E}(hNUVzdu$0&7M`4axgDTzGr+pk$C#Ta6hxOKDro<1%v8fDJfj*zrzpk>5Uhb)GqBoH6lp{zpbBoF>_H)xjva|tF-AzwIH++6X49MrP{^~b**S$pq+hpeKHHnPkwocqwRV{BRfmT5`yxmMx%p5r!dsx&H+Iguq$o5oa+WqO+3OX*7O?aPfMU~7oO+pWO&o#E8N#wIz?5uaRsZ~hN!!-~|mbNRfs#{uU0`<o4c8_B7v0X;7li@&Z`ZSLpPZ>(t&ZpvNZ_6ZQm3J)IOr-M{7Et@*eA(9vQVh5KgO}n<XBoxh;#eaBQQVnoZxbdU|Pz^|@b~RIymzm3FS_yp=#&gC0tUo(Ex~oy+gyOug4?;4Vq8Fon7yu|sIO_X@v6N7#1ayI1<Dnv%(Z<+O3ed`6pYyqm8;t9DJ)t88GQq^(;_UjHHnvCwfNoKyy<pH}G)iP{afuL1$y9Xl`i4=WP9|B&O0R_$8W_dlT;alH9Cf;@D3a}=mH{B~S~8n%s@>DzRTOsW$TsPjsZ`7~|D7d5UrEWE%|W2tSD}@%HIBqqt6e(xis&)^huOEcZwJzyQ;dWIB%baif=fRdghKv$8Kf)Uw2h)^#Wde>bN?&7Vcme%i7H+==Vz{m4()?{;0kvbRMUufYJ}YwFox}<3G?XgZml<1A0KU5MoRWVY!jdme`odNKYO#;J?mKosVfH+d5)s(@Yo%NQ;}vFc|?QGJ$XET)POV9>FAIkEkDOY1jKeXpcvS_1IPsLKU-1U;T;pZmX&2~dwCX<sXOuMSN^6INdP`G2&*8X+gj6CG^81^F<E1_DB%s#h^ATng#v3@+!YWeubV7m-=@@2P>Is`Yny4vNYcW=^&U(lC&8yIkSY`t$=5MoM$3-C1b`YuC4z*bj*WTs+YIX{$REZOqRgPs$J|@U(xp+EkOOe2y2_VymydEEJsUGlzD!H+=Q;<58j@coqan~VPNSLp3Cq&5(6M~d!B%>7vyF)zU@<BFm7wK|ji`}L7F>p$BwkKr#N>jks)`d9h49&GW*WPqk<?+h<7D@;z}r08bUDbSt?P-TrbLB#o+e8b_#*t#z@Fp+^i^ZWVsvKYI~}7M_`5u(uoSwuLcpLLbWdX0`ZcdS2hsHBe4EW`vgFSR=Y|lS;6LIYQuHcw4^NO<(`X;dUFNF7bjOc_G*&4;{*>td<*Myq>(3Or7KgNB(m`(b{;Z9oIH;I}5Z^&J`K^mhrB5W+=no`ag(a*2Gu*t9i`$i^-fqK8;)YomoAm_!S4<>=YSwPgI+ZJVTJ?4+FQQcm4QP|P;T#Zn`(=ed=keT)B0+igcDBH~MOyrUmlasT6~-jKlG|f2{3^=+r!f-yZb=YNYamwQZ&WP5SnEe-VyO;HZ>~Ih>cEC+tmI}F^v1|qY{Mas#_!7!k5@xhXB=R>!lOD6dQ3ruow}|%8<Hh}>{V#Bd9c>VUlQCM%?5b!aX|beYWd~^ihQH^fqL2C*|!3x`3r!SfY+nzrnxf?*=-Dk%!M59X>e}lx{f<ajgqbFr@8t{yV59fo3a{?rNAd)Ey3a8N4kd9&^J0O0*k!UNfxn~qQVJ0C5&++A|IFrU|TKajk^8}L7->vh~M!e)~~U`sWsT7`L(o=R>z@3hY(O#?LnR8n=EnAH|{@dwE!dKpfnDXOGX=*eE4(8JJ>X_4=WA>bX@~8{IQ`JgRyRmY?tRc3MfBsrA~pZ-ptomn85wX?M3-GZ;YH%!Xlbq&o>zbq10*0c+7g+0&k3k3sQoc(ArDKwRGcHV#}e7uLZ4+cgYSr9m%ygDl?zP0theVNU6L%6kGwy31-_-n#{2}J&Sldv!`6cUxBd3oP@jnwmfvef`O06!RV}FAr}jp<<*$lPOCLb%K_AlmJ$O}pxhHMPuW8ZerR{TEWs%{xoWVD71dr3#TXsL+=!A)mxt^Bwnc;yo7elz_2$OfDenc;`~WWvt`!?diOA(sxr-^VpLkjQVVUxL0Twnerb>sXQhZzd%e;xVYTvF_j8fTdVqBE%dgElnDv++lj}Gn5_WV{&#4~a0&;g<7+RytkqZ5coT8LzZ;e2z&l&M`i6zg8b5xgS+i`7`~)TV~=PP8|7j?VS09HXnyPLpy<PdIdXnxPT$Dcu8l!1Ai8G;=4hjdaSzT>0M`W;BcNgOY=g#vz0tuMu=!RIx0lRDvr(L#)ulM7)f`?~oj@HA`RYTr?D=Nhuk>bTPsO;E*>nQAo{rdr$pBIe9GjeBqMEIbk<jN@8L8Z}t+42)kf71yu??Lxo&K2W{nX+4xFSxk8xl7=zphf@Z15T=gZFr+g0`TrqtIfMVH%3c1T}dA<Jo=lI;-HFeFa-cHH%n$puZ%vFz+^(?<y^-cg$CrICZxq7H!PJ;v?N|iZ2AZKSqozr)yRA<+va7dR{QXH{>>0}|B73PlcUEEosdp)f}w&f@HegZd9d`#R?b>w9{969Hd#tQg@xtCql@tbUip!?u(r$12U2aA?B<rSMKVVG6uD0kmx>MM4xXzY*(q-z|jpfru?vm%cT>w#O_VBD&7w=6E0=$|L_=5|HB!3~aD5dl`i#UDYz%s|f{yM~BJY?i`e#@e@_W_x}-Ka-4GJboerU3$D!w`VJufTc=x)!N)Iy~QbpR8%w|cAd{$L=;j)vR9tb8FUJ=_f33$Wwsv7(u9dg3>-rLh5V{LrRunHPXE5W5zuHI_?`XC4mGH1Q<k&l98e9&nD%k7@@#?;CJMko07|eE#z|vZY<Om2D0zPQ%1(N5_i@*p3ru%{{|jWlCT&I^;h>Pu>}MCX1w0tFLPe`uu5>89d+-qFCc7E?0>GL5%Oq&17N9J->jSjoe;(!`3P~rdi&?<B%oLpynOeZ`?@Jwe0QT!#$aDpdwhrjXPQK(zXwRQwN^8g<L_Q%BUcCVhV03mZGPX2DrkDT6&Dhb<*=@=4tr@=%lM`(rBBi}Cf5WbC2fW0Z7K^NBdB&R8MAskSrbCtl??^NWN^hO$V04Si<12WB+wS~=#6I&c0!b4R5A)**EtWAnxqi=N(sm^v`V{{WP`bQG8V@BUm7u?Q?C4eXPPjhsGr-08N?=n1|2P@WtMHSSYPZ<NVa*Un)As-|crq8PPPFmWJ9g<-L8yTDq_@L~Ex<%4xq~K@&rKq92V?lk^$SG%R7#Ovpc%K-d*e>`H|;;MbZdNUe^j#FqT=rByqnBPn~Su!aDBMGcu8k`+=VSqrx|MqOdeRGrIKmc;tD4Wr07Pb%8OY?qRi_p%)9{6DxU628sL5d#6=PriYM-C-PlRDO8}#Q{>E+A3D>wPI_G6As`q6ZLG#&5XMwl(et?wP)i+j2Mx>jK9%}&JPC>}PWE#txP>y11J_6Dc7Nxv#qCU_G41OT5MB%uu<QWf@d0AVClU9s7pm9zwqQS_keE4Bv!`Y8cm))vO>8`_jJ9@~@-lk!XUM4s$1U`?yiAHZ}H0|bF2=zQ_Az3m%A;*&)gr^Z2!W{S?VWdT{=^Q`5yvq@i?U4Z<vP37CQ&u#Yv~5G7q_qfd!%l7mlvR$sxNYRz$slqB(oJ$c=FkkOF*ZhF?Y{>hkbt4Y+SPh_noEX$zk<U`z$4{jUZzlWW%ARaM3wyCzklzFU3bJ&Bt<4C+@QeTe=$8{D#VrCY6p)o%?1qlu__S-H3siA!H9O4G(s=h7C8;#ciz35fZ!JcN;5s{j^sl%H&C0H_IjmwYkIe^WcqW7R9gN)PUAA$9|nI1#5OjMXd?K<HKccayww;;?}dH+SKsE-ToWS-ph3+MOjtI`s?P*j!7;X<3E#Q~P(b%oQ$Ls|-@F9WPW8ZMm7d)!Q2qe%X6B~?ss4b=UkTO%c8f6|6^Ir%slAjDhW7joN@^7V&-<VkK-_D(**{FWTTjW%tT~&9;8vqCRbNFXC$Czxb1FkM#+~%Yc&mx<O;9`o%XMe2CUrb{URkIH&kI^F^1tFJWhteuH>L5iO#bIZeUjf#o&`+1Fu8Djc{nP_?GKDSs8>dDo0$52+FxdrcJsGoxNEBG-9rerRWT?P1eFN)av+#dj&)ZfaJ4fG{D7FrCypEX=2Wu~3H|+pT}FlYKNPUiD_-6yxvj}lF<p3pXA&jEBGF2-*R1^UsN=)J6GtkN*&=P#$1$h)5_DAx<=kUi%}~txbNgaqR~T*O@H9)MaQO$mS@uupH&lkZjS(ql!xTaE!GeqbC&}CvI}<N*fGAr{p0*J?DGh0#65o(94BDPU*n+Q%pK1=(use+dCvQfX$Rp^i9@yyJIKHl8z|wG|5DRfd$*4n0V*tLh>Z~SAgw7obF<Up+;#z%uTy<>O&dAn@tMGYoL{G2A-~Nyyu-QzWmLyD~!l$4EWNz-n6$2iOUE17KZmEkNybu{y*2vs#*-M9-!w!*m<J9AdiXy!JCmKC+hqT(59ZgJ_OT}Z!NzEPPpqbZ){%qP+wC&Va5}MSIV<e6gH%2;{G`gwwQGFtV_d5%cu9V^JOpu~;x_Xus`2t6*726uQY->^rntXQJp>P;eCe3d456y)>z$F<c(BxtlfuFX81fcfB?#nP{NGA2eEpc7it1R+N7Ous|d*t6S5RruxcbQcX{MM>~2XIe-=g7dha1d)f3KVZ8xtE%od(?0VVM<%WTvJYINnzSq?UgwzT1(wnQrR5S2DhVPRq*C-BI3XkU=SMG!6LlYg;~MsAU^}p!ub#>@yiqIZxhGUrTP+S$bVfdR-qy&8;juMrTWOQ3m$5v`tfG>`*dSzci<%)r-bVdjwkFm16urKVTVy>-ukF_OPB}@{boiy5_AoQjFOb@V?d3g9GR&eT`8>QVwZh8igrx^=3o&Ll#i8sF)|gctN{!daFpYnIZ?Y&Ql5UT^;I>`aOgd;{F~8Wd9SV;o=TJbH9yW)hDX^!20`-;&7a!-v08xoC2gVyD4Q<e6}`W?b;{op&wB28M_-QxeUt<Qi-8xu716Zt+4on~xD7+{fk!7>9uk5ujhd9Lw!+*U%h$>lwVcP$*I6Y4Wf0%x@@dpsoh<q~EhK59Hk%Mi7ak~soTiTxs<2*T1()(DI}HtVzD^UsY+W_6%)Hx9g?)zRch|z3yY<nEIbo&9`-u^1V&YV5b#l!h{^)e0_=Og;O!UohB~v{W*+!bM3GpTV=gJr7tsBrrzMee<GAAqEs(CWKLaXAg1CG&kuumi~`*h61LNyKg?-0ax{Y?`|!RZj(Y7MOiRhv7$C&Zm=0kx#&wc|t8c*?>G`v2Mr1CB%F=|^c!L6@H(gPJ&yejdArxlvB@fsPhGp7tNJg=3o-QJCb(rB~)}$Ho}aH+7^Szq^k)G5EDh$BA`bofiyvk4q;WI0uq)-n<O-HiK>Os*UqgZBx9r2*-OJ(K*3tDWC5#qFTk)GXj%MD*}R`dy2l%Y2ZK0)r2J=P|hApvlLLn%E0vuorV*nGwz4!`AXMON8QmeX~nF(6cLU1fLZdg73Dr1@hm2RLw!gWcU~fMmTu9+;-1dXD2TnGAHpBqhe=vRp66Rv$({IUZC3#ldjm=}kv28}X^h%D-KGB{edxd34r~u@2k6-l)_P^HyNVC=fV?YkiHXkL-8-d>j7>>MU4zE||4aX`1eOCM12F@PdfYt1ROuY1<KB)U-r3HlWH9nlD4kN~R=KMSl8LBJ7!QOy1-2{-ATqJ{xGsc*)Q}J=q=F<c2N)erRR2{jGjXhH9Wb1!R?Ef)<Z9J=1t@SB)2pUP`sflEqhjo)SyWVHv`a>HshhD9Z=^;R$-=R&CRi2WGF&8iNIVcIb+=j)4B!ydRiHv?7L6ppKlf^pJ~s4TG*KOa@<6c^7mH|M00mo1N+3Q+K1B%_cyz2){<WOn-*Q7P*|l_Jq+V44V-wAph)^&Qu^4W;Zr2)wxwuuu+eJ_wYef>CkG40{>E6tebWQrDND`5WK;Uj!>k6EX`J>K}Wdc_(Or`90x8r)?Hlk;X4+m3Z5Ls^6gAKY*oodV*sVV{kTK5qlP^3z!!%)lO+zR=w`8zn-gAy{2kB=@)3s-F)^=gl$uMc8_fPlpI<%_TDk{<iH?N@YNT}c!~&`FRG#qdbAT&xQdDm+*b_wHwmM8qxjf#p;WkLz-orkV%N=Psq|ynNoY<I|VUEMbn&Bb|~V(*p#U>_h~6&lA|)lOJRS*fdRi^y#jDw)AT6zvPVzTaw<%@5qmU+3Yyr`&e&AIep(H*4@if#DHL7!hsk7Qg=5Nn*=JBfml>9k*S(68Fed`SyV(4_q&9|R4pv3T2U>01HG3i2vi6lFtrT=5(w}zP=-V`wFmmN0>Xzu6-q`1qINDKB9@R4YnrIbRW5CVQn54*O2vYx?TRiI3)I<-ijT-@)R1bq(kNtDWU~-k9fFlKA#4HFxfV<dI-O3ZE~uN(q1aa#o;t1r`Zx;(0zv_s`T!{N$#^mr#wwr;1@u`82=w`QGE(JOSb!=jK3h4U<$RXo$skae$fcS*FXOR7AdsaoE3?;iO$1yOWMNTJQ57!L2V2;vcDb&I?Zz(XvzCRx_BxPo9l%UToU6-<6ec33O2NUg7#MWQSS^@JX`q-IG7tVlCIPo5RisLT1t<&DDs?E^i5QF6R3iW;BA7%00w!svx)qen#l_X@EoWWCxdQ$mQ!4$n<O*eDKSv6ujI_T(sXQ2Cd=Jv;FiJ`VI)C%zma@N@GLbl7JEG8PCZa{4Q0EJ6RxGsWSiz!gq>37aIFJ}vRNN5i1FkKB!*obkqyf}S4@(isTud3^$2+Gj{6LXFigZdSdoq1bIt<VNL4t<{5fl@?zTQY}@DM=}3iMf1A0Hk+P8p+o{ml;>enMty{*Q|On)x{)ZrtCN4CmJck$P7!bSwZy%H7nAg~kW@wS(N!p{qQ$n|^^1s`-UbG9e>ZPEH8O6(PHS{`y^meRea?c~z7%QRIL1a(;exUe@s7%oAp}dv@)v$<5@WT}ze|jGLpB)cxUW#7LjrnVUX-7#BWwM(&d__BL#%?+y9A_K(aXV@f5Y9N~2N3}t)A=kP^$2`i>?ep3&G4<BDno>WqAc9t9?Z!bGMeXrfRN`q=~Hn)+1`1_gkir?R)FKWrAY7y0)EFlUo?H?gK3spNZv9Px+V%#*Qoi$b_p_r0k?8xqsMd}O=6Xzt}{TzMvi?N|g`reR1c1LIA=E&~zC;O!TFUH4gN~iF>GHA!t=SPez-EEva8~R)+KXCpgcu%tL{h@P>((!EO6V5po()ac)b?G*e7WET5Qcc^jhOcLg@O^(v2o<=%gpAM2A#|40ZQYHXHr`D)o~vaWXi$yL4-ETvm_XY6PoKwUJfZVb>X&tZw!;7k5C4wYwIfdI%-a7gbS$gq>4zDh<@a6RCj<0e`B@czwuv=$7#BW+meB_jG8CiGEi*TZ)0sD$qL4@3&~9vqP&}RjXg#)8CSf3)$){;@2$Tx4oQl9U^sTE=s8$BzSg6*h!`kZ6d^px}Ek)$V4ezIX8t#wMVE#I=Tl!`*!r79_cKkGQbHjvzaX0<>q`$LI+84{Hbku~-gSwC=4(>2%aE9;6FoA$?MhYhlvf(vg7_12zRI^vdnGC_pzT26M{ZCmwoh}{Xj6dVj4f@a0rAPMmhNg4Mjg1W($~NiP-5%!)3zYD&Pv&NHAESCb^<wsmj#J+yLp(S*aAapH>HG$FkNv>(+2K*ka(phIl^BzJSP1Gr$09p!?H0p#jL<(m>PJS#ax8*rBldQxk;UY)e{}1?wET~B{3@Or2sGJqMHQ)|BZN?wvtLzTuhTaCq~0;e$g<0NaB!g+U?&O%6{MqpLV<K~X~~|qWD;E}i`G<^jWkU`F2YR<8=}G8M+FKMt*NS7pw`;+FvtQF@u%VwS&cvIsW=eI#l^+cFQ<d-+Fgv3!k2Qs$3+N-NhTe9&g1X9cGv7(vv)+xBpuUkTrzkZXa<N7RO3K{VX*Nb<FFI{jZ9zk^`6Y^d6i2Nz0i)Zi0#C%Ab?(f*sb~H#;nayztarqL>~XRSTP}!sh@@PO_q^~V{vxksm<oCAXgHkA-jxI;sfo!xv3VLYLeM0^^wjj|G*#c)XVAv?9<qHG+Ky9)?s|tIyGFFiAgdsRSi#Q6xiG-4g&$BMj=j}Krq3uK;mOLfKYhz#W{*|J8>=(uD^=9sP?_0s$z}P3!v-b?1!TK*9F@#=8bWrPOmMxtF0q#M|L`l#b~i_J5j}4rxS5wGcHiKu)uQ)HRXxtiTJuk?CY-k-U38eEzK9haWG}Anp!pN&vtSf&Fvud>^PpPU{N+k&1s@A6ck&kz3U5Bfvz`sfmst(=~h|Yn~SNkjmWN4BdKmgtj%Q~)h2{N_KHEH*uVPe=&09AIW_4khO%6p&=^MKFeZ$Q0vQsNMuIV?DoWbPx}g8wJo|BD+ppr=97c6DQ4sp{-W6^ez=mzA<^Zk=8V8cz*O<f7u)8DcoOv~2FdPgmJ9d9ZS7{oiwTnl!GFGG6gmiFRGSx=c6e^_3Hp?Wo?iQ;L+@`;uzQc-}V>dtMOk+>@+CS<t#+}ps{mJLu^La`+>Ccr@I)85IEm_BgOQ}=Nh>$@tmeJ^MI%eV(f9+5<12^+SjFiI3(cR7Hs%7^`c}@tU{B9Z<#@E#2Y=<x7?AY;Pq!Loc+yU*!Tn3{z$hZIf6MFoga!%RNnL_EWXZv)X5i<CCGS0$=Ek8<9(tmOpS3K96@nV4wCr9~IcKqzuDW5+YOec*#DU6cgpQQhqAI8@#z6trCMsrffA_H;fmeeUXc1KwnjgDf;4Vh(XutDjR&8EU_e|uZDgn)2}Q2vXwJ+j01=MlaLI*VTQP&wbDlAmkW#bU9Zup{*;V~kFnC;g`X9$QK&*&|2V)Y)O2PMu2H-c2<qhs=}VV;||uXZjO%w|DH`m#(>81RR?V2Nz~hK%i7f!DbOC9UB_i2V+FRfq<)Z;iwYZWzbMLRn?-#a9^bz-!jIwiZ9BZRhzS7Z6+h5BcvmPQ8~6+FtrD#!8p`%sHQO1ilxlrqnlvdP02~M>hW%CZ>g$=TryN^s%p#CR;^&FU71bPRN0EeIf_Q@tkaMfHL=I@Em+lo#j2ZOl}+VQFRC3@c^juuH7bnRg_&LD)QW=%@k*j7w43NXsZ*s2FYAPO0mR~LY-}za(_;n8Wv%+GWs4>1D1bA7g)PsjY}vP!t$mghV!m9Kd9(FV9;LGM5`?5zAGnN3gL)UI5ot`JNV1`ogc>jw1d~-mLOX?OMy*uNMV$h$q6d}1hL9;w$gF>wRJ=Z`x+z5Cngjs5V)cQuYOPS5gUtpueCevkv7a~oUPm4KyO{(#p3*sYp?#K86Y{bCB+rfyc8xuy>}+%=Vo3q8w#f+KGBVMFO$B+#h@vOGh|vgTXhM(j{qr_Y_c*D;o?hL>ScqTb?~c1W;^t)VP0=B`-J$<;gaZ+iNI23)+H5w_L#p`xdyhtsl7;XIClBtEW{^DXmp@<f5Vv7I3E`oUFvt^<IcIdq0)LJ@IPr$Yz(jO>Tya7hEDemb7iLi|Fjr+xf^9xTI4lZ}%eYWrIH2fU)d9_<;bcTO8J|f8CS$n-;BZ1SGSE0>17z6102}=I86KQa`a3|$utV<f;fy|+Od9sVAJRFa!*rOG0VCpIB%E8sFq~*H7J*x2Rf}CL3M3%0kY!{iPUT|Rij~P^6i7fML}aQq7R&ZAi6q&@*oy|tqM%?|W<}hf<HJFQNf?kAx82BHAS_H3<9UlBsTm|l1EE@LnW@%>Q(?Hk{u@R~+1)ip<6q2n3e4M~{U>wM2dY^O`et*3@3AOO0DTo7rAsy3D(h*X(ts3QOe2-A5jHiqN}cLO1#%bGUV0<7%BpFiwPIBj3kZUwu0YhX|4mf6LWRZH1Iy)eXR4UuBBLpQ(RR%fFV@o3Km4k5wNoDn-8xK89G%K{^H9>)s${x-s&$5}e?iQpi|*md*+cm|_4%jHqCQd<2jzN7x~oi$O^hoxH@ZW0qT^|b(NleJOqFuMjs=``gRvKE***ppgOC*o5vi7Isv=i)X`9MY@s5AB_q?C-bktXH#h`|LQ6{I>sN_~E#u_02007f40303^2}A;UKpuy2KKW!K%2J6=MAR@f7?uJ`h-0il#sC5XGC&{@CI|qT;`5-~*L9Y5#E5HW(5Xd(Uh`3ozULa-`8*3@5J^V~4Sl(yf(Nl{qH+#rV3@KW2?0#F9r;7o*dO?*Q3fQxt^u&!!bWZ58*d6Hf_vy|pTV-ZHEdfN-xN^j6$FJiQL?aL5GYW9NB&vJGb4E73+W8|-Li{uisVLaFnr;9naT$vLJ@BgD11GJ_l~F&|05NPLnkn#`JF_IqUivV92|ml81Xbk?V%IK2WkQ%36%>PvyJ=0wLmTXQINE8Z23)3F2oI#E=&VUSIPXH2L<Yt4?mMw)Wl=1zi&`GoH7i3I5Vp(B<km${1G46B`+8G2M|PGD(Y7u{P}bn$@PMr!fWzd+i#oxQxyyZx+uY{o@$QTlcQknwz}9hA{f1)B-rxMXzULXq(eQn0oFz@Bh8^0I&lf7W4n&m7e>XHl0E^|9NG(Yp>s=hut*>{<fraD*HwsdZQw(C9xA{jLC{0`MaR?s5;h6J1yh++!h*?vEU5~nSD2CsAWY+th;$BNi`G>`@j=6vaPN#oj?ux4&2fu$wfc3N<I{7Is(_@1f$yQV|Gzm#E6TZgg+Phy&NHK%vTuxr)qpi`&TG!8+)&fA4teOH$Eu*Lklc3({{d``sEHZFinMRGP5lc>L36vNfGG}+?*2qK+kWP7*vCWeuc)b{Qam|<J(?T-zy_SPu3UwG(zn1pE4oGp^y}nP=F4ZXuY#DfY-#{lLghwKdsG7^MCl|1C6FQ0RZY>06GM~&QVyf3%KjmN@6XQdn-|rGBbuT>gXRQoJKGV)08#|_xBW@&M{e$xwvxm${XXdZ0B!gs+?1{#+e2IzR)Qj>0@LVl-yWbL>0J{?260iA-av)VV-bywF~i6Ah2u)4YwL5&i}YvyTw)`Gk2(cm6H^rujdo>^EnM5o5U_$E+}hO)Ud7^=T^XGT>*HA^8=1tjX7I*AodOO^ot;!Jaykxctl<I=$Ge<+2f*a&iUTkMN0|BAK^(`ST{LKUA2pKNql&>sT+Y@}NibR_elZ^Hbq7v5*W@BK8~vd}8U%e4o*z;Rmf>?Xy2XqRpgRkX4|hgF!wu^XOTV)3#L9Ct3SL%L0B#by_^TCLs5sq-T28Ew48<})zA5L$RSAw^=nMEYBMz}6Q`P_Q)RaZ;v?u8St=qeh5n<k=trM}on0aEcfS+HLfp`RhSTC-u#zE4=iC5eX`8eaF{k5Casav1iZ7i?*wcHnf)J39}O!JT9`kE*vNY~&k*iA8$Q)dxm{Ta)~2~BsHP@74eK;w|B5jWy?$P5(1<p+XkIBH6KbME|kufP0Nkij@x4B!b>eB2Bnd+txK$XwU_`1xd|Q9|&!g=aVo+?K@MLGFYy5wPZF=~+#I(=>E4X{cnNE|P0Fb%6&&9@WaAKp__ZD<SM$0Km3NBH`I)#YUHM-)xKBM*MsSQ}}J$`e#9l4||`$N~T<?PH%NRik%&f#`7T$ozCe&dA#$ynsKXIPp}|oW<?E1(TVgxsyv$7<pqCy#x2mYA*p)(j>17qHsNnQ&LOTt<0O47pUv&gnvK_h4So><{?(!>2T8{Qtm~_eix>6mMBZ{x59OHjXbu)2vp{rFyI9mdM1gTYc4o9NVEcLiMpz85EOb@g{yDggXglbl9jCIbleS5BNVN%q6po9Kkv&)Z;=%KTqz8N~Uw(43JeXhunq2CWrnrw_g%(A+lO}o+od7co`7Z~Pig0temim`s1xue^@QOK?h(B?1oM*=zy9-wes_F6-%|RLfGY*1#CipX>M1>x@^;A($AFd%44r_^X1h3K#YHjgQHMjuY;xV@lF9h_MCWu<as;w78xyaJjT^=A`VG2XzLOqM>PuS%h%4mL(Jw^z&tM7PF!0^b;4|$=7L7WS$Px%`oIVTJKX`5xcRKojA+fhG>5BF2*dn`ZBrw@r*c%efRgGO-x__E)ih@N8Rv|`{ro+qE#K~}c$%pRx-5(k4V#8N6PB|Z3>bEXo%(0G8-;)WDxBS-ryz=C9bTtG8Tnq|s&a=o`pd#DvWz~tvVc(5CA!`>J%qY<6~j^eprPY(CMy5?jZ&99tdMenI{c^k*@6y;;20OTnIa<Z!|Iqrq~7&hd}6}Akw%<Pg4)rDdf+JwhBN_BPEvTZB|Dk*^?^`Y6}t|H-SHx{gTqD{z(hLn`x-<MZ(>qpV%Xd&X|04~oR3n3iIwO$ZWlDXs4HDy5XJh?Y<4O5gkdCa^16ae1zyOSVWYkKLkHG=SE;v9~MULo7D;w{i?f3Llfco1wFYP20RY*7JR%WITlbNWI+hvz%dr8?wUumJu@E4fATSv)0lFVt}>-!`Q()ygy_f$%4LRGt~doi<4u3uHVvU8jfQ;ssMy{@4aaN!qP5tJKQQtaw>1Te404EsC9h4FTWSq*;@3;ewhqUaLXfi`n5JrP(hHFXccrw6zL1o3M*lKuA<Z)&N&e5+hkzsRVfj%~H;;H530RVg1qNM(fEa0fm+yFG=Li$_^Dk?%q3*j>61}XhFVM{K;vYk1EFs_?lA`fe|j$;&!f<^%7)B$L-(#-AQ#EyafsnqEQ&L)l*O9Hi`EUbMyhORU$GS*x7J{7c2Va_sQHx;jH&POz-5%TBlSH_hLymbZ+qgLX`Z+*rDd)7)WdS2cj4fkMS^*>9#{2T`ELAOFQca4Tf@i=Xdw<%z=8kuEtSE$^uld0;yAgvDenI)?tykTy_*cv>IO&m@ys5v4h%0!NNs1>$WEZq$<IwqWne6V2?adGLq0+fN)KKt|{LI14s>T(<hShs>xki8hRQuMH%eGa9=i2-qp)ph_$nasLFHV0V#q$@IK*j_b?@LB?uh`me&?Vk6v4}8yL#!b9DYW#gFAnoaMS5tOBda);@C>W3cn3sw~T$Q@M^K(uB~S$oWyimx&aIk=$yFaDC@za`$ZIRTAaA@Bv!}D%7Re?G+}v7p5dxAW|2zbgtS2AP(6>0^r<tMf796*_d8Lt*j~@5_8W|tB;R^CqZ*t6D(xbYdFBK@1I64UC+yTDp{}3Vv9;e>6{#6BKLDt|9~y<iPO|mgP5%u+t=dUS*=@D@$R8g_^LIQG%IFPV}7@1RXXosiw*pgvIf82v#gCoo$EM8zR^JhNPsaQ_&?mO6CNo0uyTR%WR(4D{A{&3i4%JiR=2ekxSeo|<x)?G!s#H<4n$zWV-r!aocfAVrz%<SrW1>YW$<BPMs9q^LYt7HNMZ4MD{T;aPWK51h(l1Db|d*Ijhy!eBpT|14wEKNeqp7OBwRCRh4#OR>!%4(p1Nyk<nRz=(JsQ`qO+u=o2J6jBFkqI8SBYdT6O?1<mwyO=p9_=5$95K7K3%szjx8<wEPzaSN#OHb?v2u|6&3}IjFTsKvu+?pA-P7ovKjF%jw~L-sWo1j_t*J|9VX%!iteAzDq=?+CMiZ)a!2f4^(OQ6BbhS^yj2_6{*76I+Q96G<&a=rk2;ua?Q?GO!VoMTXwOj<?OU(&4(@>0~0^tZ)B`dOn`9}0xR4QsgclDE3#*-%}sP=wE~vvmD(hiY&}cmH5NeyM3p$S$q|dd5OEP!j#ltGRt1J_xBAn)bt_f@GB%ye>zG0@?D7@)K>jdNmqmtNi;aom`A~~7+!*1H5=y+?47)bi>1JkMFOEl|X(3DD5_I`odpVm&A~Dj}G>glDL%7h>4!T|h$Ekyke|GE~RJ&hNio9YFLX9DM)N93(Lp&K+EtRzPnRLS?;&JYs(1&slAm96`-?(#c!Sk+8Ih-Vpf^OqeVr8spkSLR6)LUbP6TD43CHY}?(l*|r+hdHJE4Z~_8GA6cS<!H(gnO_hZteHU{a$ViEThk1mqjL@vvDmRNHQ`*sXHN`iFeTHe`bLaJ=KA7QB==`T87(Kn>I$9^ZA}+lwpFEshi-sdSNRj%?Rs`JF=#pVB#d&z3>2n;*y5_w21{`raGW6hLZXvBvAEQ?qEyjF9~z+dO9HLE8p1FAlVnQM)6bYb53R9Z%Dbiy>J%a=mT%x6)ng$=ZZ2c;63WRRBN1d3r$%b`ciyFro|QQRu+4LezJ8At(~J|)xD9lRTTfA1hMsp=Rk5l8b`*9=pN+%>ipd5cN~|B^HH|Mk12Igah5X35l+WHFf`bPR$iBl&k5&N-j#d1NMGqO<Sq&pqDxZoIb&J=H#|lDoI<AuXQwNd;eR_$1i0p=Iq_ZtS#GQC4_WSg*+iR0$mAXXn|F4U)D@<!_7009$>vFI_O<cabDiuH0lxL2&Ce#gKb2q-QYz);nL$<1TsJ3NeJ`*-R?K1*`GBI`3Q5-cQ?r3$S+qmSmM@6XlMK60Ai*H}Iw^V)qGNiI8*Vnr43M1cH&*a~g`1PYzXkYNlSwaNgcTW**(}FhD^wBr)`&;&IC?)-8mqQ4bxJ?y*+ZyJ=xC>IkgGbTIQQJy*>w`Dh+{lZMNeUxuM%%dqgwTUN(DK+8Rzloi7H-?^nyJ08X$=0pbPDFmsGn{S@nvex*1Z`^^vNRI>%J+fwCvbkezDEdG`FE@WsO}JM$%0G-Hi|v+Euo_d!w!V3;IBa;Iz{(pb(6I>rk8KH=~#SKgG2x?cLMh7fN9!R2_#Z`!ptrslSXc3FHTc-Mdmu@xMZ7h^gA^3qV67FPkyX+))H_EJi*S4j$U%t1wIZikoX%lu42+?+?YE@Zj=w_j;RN7}y@1q3bs7^4H=h>B1sM{}dv6st@-DYS>UFa6iV{%CI@P&aViI-snFir@(%ag-en`CJV=A9gBd9#F+`Nz$3eV<K<?6(+>UV6^<YhMZb(ymvHvNuEWR)0Ci$0|BmR5Le0fM4d5om`98=kMe(NMxf^+gCt?YB>?7<gQtTz8ds#dBm<s>7XQy^?3Q>1<#@OhAI>Rph@$8E0L9qnhMsBBpunsUK>Kv{3PcXmPGc{Tt&9P$S9%D;X2cu%0Si)rK@6Z#+t$$s**UaP0lgBX1;HCx_Ukz{+P48-tvia{&SRVnT(J-**|ymbr}}fEU<+lXOYLY3BVXo*If0Y4dw>Mq4W~yUZr<ZUM-ghJ(Ji@G6QX6kTbweeV=F5-9~5Y0d&p*{xECl@!;%pFqL_rvBwc>amqaz6qdP)vNB(_Hif0wj@w(x4foQCyzV2po1z2;g(n0&Cs#t(V^rY>JH=fTqGU~iz5k{pwQbgSMF~44=jJVc0q{vD(bQi6Qx=IPLQ7mZ}L@`@h=q5;a9U2i3(L7}kLd1sCg(fBg4ZCUBgN>Ch*-ec?6@s{ZP|b*y38<j#A71t(_8hraU@4}WfTKp!w~%kK=Y;3Y@0=k|WA^D~9`KA1LFq$syfb1p2)IA;5He31F!t<KKp+7^YgDbCkkE`UBZTe>l9=iQ&682H;6Y*ZNpaVzXw28Y!1S&9#mq*WV8Kn-pl{Qf_jDme+{f16Ru>Q>V*h4c<{B6iAwVDr!)(YMP5`8L^~#adN9Q(^AmbIY03aE2CP~(Gii67Ns3JAnSx!blW1V~fMz_tzQN_V;T{Qv<AUw{#k+50Nf1?JTS&zi*cA*J0Ny2~Al|bMRZ3d(WY!zj#Ht%ZdC(0P4`72~3rMogt8E(hHGiJEE+X)*Z=ZIAY1O<H!!`uC5BigzoJFPzj4OIQLH2n&*sgxL_a2v}g|I>)xX9^SyYv(P2;<M=1^&s<Wn+_#hXQj)a00C$u@@y^0$P(VSBmxn^+5&rqd#I3#p6no{iTQN(l~!k?+1m=dBQcbG)kt86c)QahGatlrWAh0AQ0Osi6yVo1{47)=DI@`43Na5m;o(D$#;IXWIQ7lS&v$5ro@XX=!Injne@A!EZtxnhyEz$GCvxGobeh-^f{=w+tu4@xXb00Y`wU%ET~$s=AZ0i!jKCZU1-a3a^4>ph!a31vB{JbcZm6T&oUtNC`X)zpKJTQcW!+I#$Nh`T_NvF*bI{j+72L@8B7l-4TCj?!<~e3O(MXR96*MiGo9q6av6*4Sw)AL(JhGo0I>XM$)Y?Xng{Z$_UA+_9U^5C^rH@b1MKr%bYs9I;FQi)4l!47AWCQWOkbRBM(js05Z_ix*<>h*_72)Tj-tDu9#><tVBMjn$Rd%h2#_5ZQzk$#x2Y<B3u8;~P7VERpRHflkI$JR%Dx?Zhu>=s&`~~tlR2>oHnyjr<v>8Q!cj<sYz692Ha%QWdjt<P-RAlI!Eo&qSQ(|)2xk@-GlfHNwlx5M2*>|vLn>11=zg!!b%3Qx%;HA`C*=tLfnx0kZMPDpqq`c;>l8@3L(J~1jcL-_EuLRpB6Er>Ar^9*L04U>Kl@0@ko_qg?h2W|{BZX3&4D!@%iw9VSIS(DLVjWOIA$Pu4c%moO<$*MAuyJfKIW|=m#-ymW_QbI&HKJ-eFOML|Q~`L|dq8&H6lWEr%8*c2zm=NEl2<1it_o8qt72KO$z?$DL9Rk7dMQj^mSw>p!+dae^i#Za5)}|(tZv8p0=_qIinxi|QG`)GB;*U9m+egoTorcp6F|hC5D0P!3E^xy><In6a+tQglaT$@P(|wPlI(VpXN1JW8#07`7GRW6>mFsmz(Qwfi?JJgN1-e>GdD`{SLDTJRu0-i!_u=RCl764o@|Z)@<cl2m(*JI6jn3n-yOu97+$^&v2|bODGCkhNpM81Wc#86OXO&~dNC<6wpJKLhVZ<w*8Na<-A6<f5tgOI#f4@8C+zq$1t<<3CJY9OG<Bhz7`iPD#k%@b`+~FDzg&>e5I@}|iSNl~xcsv)zM-~+ervm-N(;Bt=>`orlr%CYhz!0FM%2OAmT(mIM8xb<6)j-;K`<2Y=;BZMC!|F)Vy}Y=JD&K+<4M&#lD!Gh{YM}@?^O>MA}#R+HCmVeU-S)x{9^KkTzum!<Xmx&yzD=>rvr{!N*#rw3Tq-;|Ig-+&pc8*EO)K+VV2}Z;rk>Zm#eJ)SQIBvVH50d!fJFojc){(i1vOF-BMD!#w3Ysj9s+zizXCwO#Gn<iWV2VP2mK6g<%%{KVvlSuv4d3@62A@LQpiCd5KkeQYa1>f?J2ul6|Dk8PMI(m`#T|3{7=eFkkr15NFVqqfxP~xziQbEz#LX)`$Th$nc#oA-q4<J1Y!zA$EYB6wFiR&xg$3@*ti}(mj;FDM+1&Q&(-{QpVJF>|~(!{M%=|n;yg=;mKiIJ!AF&2r{V+ipr9=7r`x!jSGSOA8VJTk{ph7s$;<nT@Cmvf4$EQcdFbi^0(BS5<b8<clM>wxrJWyya$M8j@k~a;<0Yq^vb;p(6$(Jr5O_34YpYb-VD7OOD#W7eLju&%~84>&~$Zypoy9y9){;^GT4yw8^oFk?U9h=i*PwafdB{e*5beH%7`T2tvKIGB2-~esox}#B}WzxrFJJW=EUZMLU7yQd8Ma+E;}f$wx$0=TUAgBC|{roZu`cq&ZBbx_qH)Upo%aX#vS0SI!UnAKN&wNO>u}>x+TtS@cCIh{VqeBLSwnzOzQZtr4$~y9+6uCCafkoiD1nu^BKNrrJ-6E%D%GAk8iSZPar3`fLqQd8!qiktam%FOjs`ZMV<;=<kvxm-@FGa91FLW-F=2w?ErSO4e+6p++L6Z*+>g9JdkvBbPa2<(90X34E4R><)LlR1a$Ngn2}7@d|A?woZQS~3%e_NG&Fzxh2Mu4Lsv_QvU6>fpp_`je>l`J3iSfD-$eyzOJiIzR{!F@s<!?%iT0I*XT!GS%6o<0<rXX;GYdRd$5lS^_SdB*&2G)`qxVC&i`DOT)w!StVCi$vN+dQ5FB?S{AxXsL{_%=26c9*&oojDmKWK}#@Hztn-s0c$1;h<wS;59B?iTxQFAvD4Wgw?Wa%4p2vsU=dtNg2mKb8Y+c~4F#kgW_rwI(+C8mM3cFC`g1P2)L!<0*w8D&Ttxf766A95+&ruDFRK67ilq6G@VBB29=4;Ri9AW%$~1$xlL)&r(S@sw-DXiDC=pCbZgZ<$G$vJd1CQ6(JPKA(JvP#`mr=6+kPCsfl1EMN6orzaPc_y%;Mnt1t9p&_=qF1clu7BPG&rqER;HtMCgXNLgtEmeV;dDD|EST|W#F;HPQ+609T<Fl*#_#hQsPVDSR^2IWk5{;r?d2-7iAjxR70h1RL~A;OywDQt-8PHR%}k;p9Z$Z(oR9vOhuk^A_n{~ED&*=L|hF=wILHK|B2gGRtQ>c9FWdAZte)!mcwhITeL^n2zB2Q3`!z5%c?QSAp)p3a2?jaNZ3tT6@<fYUSB63P~?U`W<?-C$nTpsvy^vrlELf!(zqV^{U_W-Cy`>kB)!z)U@q@8$}bMHlgiwIfFPABnP6a$=m)dPq`K1R=j0LqF1D*~VJp+CA~fn@moq)hwoTewPf)O|t^Ot6&Yg%;C%g18YEGBrDO#ntyIWIOF$#77$m`;a+V4dZy07DbC}^6T={1<MPAkc=;8JU>rMi{Qt`RT4^eI@?Ps+$zf)d#1JEC;wZCMRGdn~mdxvuS5Y=Rz)1&inwaRQMjib1t(gU?MW`8tb`?Xc3JT>HXLj6j>vt(Lal$zOGNOf0=<lTkA+;};A-#jD3<uB_mgU3Dq0~EjQas}h@}=2jddYlZYB$al&OfWK_jeq!b^L#Ebetx~7{3h5347@#{$FCG#WjtJFXYx)a&xl4nDCms4O|xO*)Rm1CApL^M@iO&dm^DhdgqZ=N3t9wdO*9awE@a~e?kfV1*{fSR(!IYiaTDz0g<zL$<bR384SmbjR9m6E__O#G|nPA=zA|5VQWYdZR9*26<siU;f)M6kk$yTR(T5GuEVoda>X+c&}~r%XCWW8hwdr;g`=Lxt<QN#9c601QvdU6+Q^AUQy?~v1H3wMstcUhno%JfNimgJJ<1sM62mu`s2naeV9{8Hip$59T?5v}c)}m-g5pVkh;}2iJ0EP!4I$qXEUws@gc?%PrL*2Eg%(&ydX^%}F|qxIY``2RF*kGr;BBIvUcTw(u?Ofn@auMUrBrz65vS{F=B4jh?KyzV4k?rLWMeZ$d&O7klbj3turPDC8jaxB7{W=G3icryyX64^#Mw?-1xvWbC+O}9jd2F9$5{USRIIuDZ%QKz@S}9ZEkrwXIHV6h=S;FFc6vX%k`>lJI)uqE4_yi5l0MRHV~5@V6x`HxWgiH`Abd~05_aFJmvvQw=UwbZh?Z3itM{>XuZLa=R(&Ww3<J)dE1R>vXhVxHj{Of~6Zj^RfHT_ZxLbqKohJFJ8%Xs^ja3(kXK8pdk3X%F=~k;<Z99r4O^w*rN_BqKK(S;Wxv~hC8+XT2pRntpn{6M?xx&-f*6e&k&uIK(6`n=}!Q2=UJq=Z~p{lIgD`VHpVuNksS8%Nw(A(=+7MbKU(R&*>rIK{yx)^r(@rN*JiV2dIA_z!>er+|EMUpyn9{jsVCaGk!FcJ_wJt>YooPSV8N!uC>6Oa3yxan%ZfmJ`bv59}nL8$0nJka6rtBPF{5WH&laUvuVCahvhLh^B<7d;?3l0ltK6UQsI)(4d+B@*jBnZCv}!cb!0zW;b2bL)FLs{*uaRk2I+J8c)_6}O6yEVkoiWQ#?r7a3N7PUw)Kj~hL`uHPfnYa^0JvXF$<^}#w@4*?XG!XzqCGc==&wi9+?Iko@qfa4sXYUUUeGrQ&%BU-N(xClYbNo<RkFF6THr-c#$lCGiGh3tJLnG2k2HNGvEPYEV4AL<z8bQUmr?J5nBW>7}K1sg!IA@Z1LR&C{ZE>Uf^zGMi=L!+?u_B$Ae=gi7n@;u<N`?D_9$SggoZwqh2pUi8<cib3D7~9VlNQwfj(#C1mBTTNw9`m<@80Pnv5OAQIeL|J=mAIBTsT*Ny_+5NzVu@cyB%#EeZZ#eW%^uGFh80HmA-${KI`t=V$mh~kL7Qs9=ZeOfh#*%Ba4Q?W!SU}uMI5>u;?<)~%U_^@ur3Q=aS8r-!YRLYRw!N_E<lxEqS|+-Y(XX|dUenpy9ABYRkGJ=IJsNPpa}uJHPE_t4If~BC`#SBghv<T0Z<~|04P}F8ys+-fdUf~d9gAh`OffC9x~!3IjGaV_MHkrm@%E~nuoT%pnve}^hFWLndCOc`vB-6HRq{NHn#%DjWqU7ntC8*U3&fpIV<8kMEd&lgdc7Nx%2g`XxJuSzcV;Ye0^{Yf<{?TQNw^cp7lMvE}#nqjs3f3!Xr{G%OP%wt*Lzu7|Dbhl#10Uh9_J@0A_CbJ{?#AJ%*yoj8>oXnh?gkTj^svwOgbHqPl+Nin>)$MC5kO#1pvm#o1i1*C&YT9)R9lAJvq&zg`To5n*`BxaAEq|N5UUFcrd2La~QEU64b8`^sq{j2)tYQVBTi6|nA4x0RDisYa2=)v(I)?V>MY)vb(Ot}6FZeTwGTml)V3oc|Dck`I^J*~TE?Br9CY`#Yz%ftY3JB`il_!XCJYLS7-P6W9T5SpFXDWsXupk8L*cx1g(AV6`Mfm*SyhtFKh}5v{PkSXTlkll(*T5RqoJ5RoP=>-C5>bSs~u&@JkmI+?t`*Ez@%$946j{kB9A%C?3|?9R>!UK?KM;UjkCofAb`h$}1{*PJ-))}tHYHGd!oU4=04%M7*~G|Nh($?W2iuk;Y8e3&ez=RmvoGt>wZ=K8V>)t3`_e-zmsgSpZfU0QF!^lY3WH@zVSG(gJ~N(HUKNA-8O=p2Kwsax8l0gW7b1Q8m)PZP+YFrT*bzz#`5?)cfa5<mR<dGHi$j(!qR+OlveXJaZ1zOqrq`i`!3T+p>><-T^13+9VK6($oe6`mR#Kv;yHg46{DXU}KRgb797y4LTlV@)n`;>5ybWr38sU%iBN_+7Psp&Gg+%=FevXUE)@JPl);d@lwqwpR1JwneRjRncNT9u{hL{Yz%WJ+aTF_!y|uB*yr&f*jB=;K%d%Ggc*S>{;wgy=SWa`TqZvLt##+g4h`ckaSeKLzr*wjWf3_6%(9m3p1*rK*~};!ma6yevXG}Pjz_V2r=|f_Jj9}r?S7CzaDsN0%irhnNb)YeB_P7TtwwbGF9|2AZ<o8PO=;B(fj5pPt=ucYR#MV0p*kJs@QO<*3D!dJZjU)BW^NA0VF5i5vyqHUw$}rV>G}38X;g=VljY<YsL(+^uONs5eU8M?6Lm9o9lswTg3&Gu)a!jcfD*uq<DG<!?Bl>ithp)19jm}5$!g$CVgZz3|6PsB~1AJnBecPW$J5C(@9pp3P(VFSUxr@8#tl|t4DVeH$sjli9*={s5=xfl&U7p7^zr5u~oMT<Z=hP?0!f=uz=4D@gF?n-o|_0L7a}cL5bl8r0~S4k~j%Wkl#te^q?UjGTaimha?1WhiyhayE(AdTr%17RtH{sO7e(yvP}&3+?Dnv_gZ1zw`r-ch&$RvOLq%;qaRH8rJaeCd1^h3Ngc6-i02<dFSHYc(x`=(Lx|)pkM{cPWAL~Y{!E;>XvszHm%}N+rGV;z7buq!ht$V!VDM$Ri)FtFkEM^B;ZMM?4Qi{6(z$>N>RLi$70~#A-b@=I494hq?uIO}3{p+X5(XUNAFKR&WEd<>wqY}C56#VmI$Z@_h1!`JAAxp3Sz{QT*@E!4XfdpMe1&pkfyB&K&!{&-Y>b&NByvY^$wd!Jhz|X*gegPVaYSH^&VZHcBNobo8BjNrG*j0_6wwncB7zsxzDIgHzfA)cKBcn4_-ZZMo2XNB=Wf^KVcGSUvUJXZ90L6@7rl5_`7^|3Yh-?HAGWi`O&*H4m`oop3_S8gt4Ng6bd>BqSSy!})T?Z+6^BrRT&Oty;*$Ex_4j7dCpmaQ6>@2#<GbAU$}ANE^u$U?6&9`@kkynUxI<W=)2n#j+>>M>l1B*bbYMuZ&`A-<wkn8&9lM`&R<|bvs{MQ>iM_)tO4}8-+LDS%NR3kih)Y*j!xr^>nXr-LhO^7Y%Z;|9v<;@^M1gxacl~c;hxV77?dx9)^r4Y}?#l<BC<f{gos8nmrFaiZXZ7$OQ$G<hSy{l~=<2M#S_AMELD^m)?ov9kjfKr8Na4~dWi^NSK6Td23bCeBPA1N7nDe+`6u#oP?u<oCM`{M+C<nGXy{x!-sC&1+qobF_$wS?J9SU*j^dtg#6ip=!vxEb1_WSSk`sn>b;oH589m|WTL?R)w#(QQW0qQWTJ2G&#n|DXG-|6~f10$jrM*k{^%RiM;y>o0JUL<6ptZ^*j@mk@s^u+BYe?)SJPwUV@kmi1zWfbyzC4dBBj!ES8iMR0vP<{@ZX6$Xv%(3xSfs?sTTJkd`I>A-I;ND{#doOON;MY(uzw!n0`Lj10nVPRgWTE7H(+Iw4!1nrU;T!lgf+D8nnZ!d_W(CPDGn&1bk42Kv$J`)%s3z>Wv1wT&Pz0Z)af>ab>+X{<upO^INNSk**-tNOfm1J9tquS`QBAKn%pVh{DvC4<XRhN?3Tt?}LkEv&tS0`YKgDO63<az$<x0;cPB9}xe8>TM4;<2%XTd8km{5h|!_d*8g!8P$yCe=;!2>sG^_?1=3xn&KOghM`fAG#4G#rTyo$TI^?}w%yg-rr<w=~xoA@|c2NQG;WjN>C{a#KGPi5bCUTx8Wr`W`khA)^Xa3ENl(P8z#jmoO8BKpx*%FY*BfoP3AlA9y10@4(RMj9m7con?{k^$RLQY%l-P0y*7&ZJPu4(G$6;u9;EDVzkEJN!bW@{TMdvs~uhPI`nl1_RW~GW?v)n5JrH74RQc7N<yprzXpDwkkMzhG5vulK~)g?rTmSPd%`X8%&{AZWnsAB*<z$(@#Z<^8_Z5L=jU*a2Vu#L7%7PGZfAtuPWw6@BSoMPDTb#N6!2RTOf}dNd;IDE%Jl{m%Dh+&faXk!RC8wN3er?@bqv3d&=@38F3ll-z!+7$YYAw9Un0R?qC#VwmL8WChZp5fz5SvH83nF04g7pFj3#3pr=#v=@VU-rw{FU?1HKpc-H8y(&50&D%8Yl8qn2x8vDlm;1_|_o>OscKzK(IzDda<C+L$%^e~Qn0b_V0l$ZExEzKkbeFwuED19XLBY8c24gRb7;o^^B!Lp-;0y45K7aA(wy(3Lw{zz-Lsx2u0Q9*D&}!20GfB_c;rUZ4uXN0ZbV;F32J(=y>gfAoJ`Ym+D3E6;bF1$1I>2;NO3!N9_7O`QJ$UVh-0@hPcV=!fNz@uY1qe10AdJ&5_a6p7<JPiLni(cP|&ebcl9f{t~41Zi9T9RfCll)DZ@G<r6CU!;I&Fd(8-Rs8@Il&Y)kK!LePj!YqYRGYj)Sd-MZybD@f|I=J(BP-B=<{LP4xHq(pB|8m{X>Hm9%VMtP{chNr#O2f<FF4Z?z}D*o16Le?KTKc1+DkpW@>+S=Ry|PL05HM<g<Sw$|Gp#n*vDbGm`1^vKHkAaS`kIskHF|BD}2abqTxfV=GZ_cKH^hb{H2iA0%@f&nHaN19ob$?%cR2c`rEdj?X8T$?Z7fNd^<~k!wqLDd=^B1ebLz7U+ei{Gr<DI?ItxGMjJzEA|L=o-Ijc?(JoCIimvv(d5gzaatdrf2Prd_VBgu^F~BemQO%^pnQ4t_!^d?)0TnYbTv$e?`=+D5)YW%#^~4=K!aKmhT(+K?w^%Gl4-Mor8p+)CEs;y%s0ZrCQzdORkrKK<<yQ0?G#{jW)q;$jXR=aW^{yigBMdwwJalLu1s8J-`}ZG{shEM~h_iM>RIrp<npA9{5s;)DxV_nde=WYAmbM;Ts68K(f7xdSZ>oiJaAk+;oyY=|Lr~3LdKrUhlt1SSKi-P3_yGRwJWfgWMJ-B$)pf>#bsex6N<_@bO!S3StSt%<D%wZ|C-jQ4jD<I2W1z5v0Nr<*3d|5fFzw9w@%OKZ-HK9LU#jj%X%HXM+JuY_aAhPiu6g73#U|Y4#7QG3JF{qtsYIKI5k{E>`Aee#qo!rLYx*dFO<$VZG)S=VAsVe7AK&dHC4OCKz$n<*%#y76T=mv3h)TGi9xcYxfnT5UNz{^4thcOCEs^*=BoBKva5w86Y{n|?l$d<=T25S~oOhO!LUUy5yH34=Iu&3z&bbz?&=BW$<~fS)fQ>n-G-kb-ksmpU8RQa64_mDV342y`*Nw(iyPa13BHUU5SJVs;IFhYa4n)yVxSKrXQeeheTeH)%NszUEIYo+Eu5bvt@<~<K3-K)S#We>r*3gO#Xq(A>oy()xnNPCsy6*c6eIaB?OlDIqRH`Z_jQY`wfXxtWN*^i;KQS&vTou?dgB3)re0bW6_G1+XPV=S08qt}Ku#z@Z?t$_@9Rs&}to&uq^7pl8#Jl1Np6Q%<3Hu=IW618?B5b2F|Nd1*WKWJtk#zj69x`gqc=~g)Wum1~c{jAK#3QiEeoMdrE8~IF71!J<Hmo0X(V}&he70xw>3({OwayNpK+^y16I71oU+Wk$*}UvrC&{%^@{80`vkh&;Da9o2FHhZxH#_X#MhBbCM2h~zhb=+adqAuUsTH&+9A$|JXc{;P-x_mu=k*EjonJAhU8x{TJjxZ{$y6d)UK{q)F_LVT(5BS&aIgH%57l{Y3?!w7dG^RczXsG#<q3QA3WNVsU2*N>y;*`>JSBmtC<a$d_M3B{m=U~MJ0?hr#_8GZv@UUc3iJ&m#2<Sm^4_Rh@*5kq_NZ&apZ$pi9StZA+%Kr4<pxce(VmgD^VX#5Im}|ux25pgauxs^QaBj_0a-V8DiNY9F8BFOS0(X`8&4H5@xTZE22!E{-GmF9<dRxm@kHUCoo#9s5Xies$+Hu7kf2>;CQJW=(Hv6i6BKV}N=0V@$A<6_0*zZu*vz}O%}ESeb`^-8q3r>Ke%U53@SylKK7;&>X3F-1Y9(~`2u~Xt+DJp_u$9~lUv?l33v}#!g!_n^0ZpSE^3rGUomkKiAzlw1qh5~XB&6BZD!uQURMx00Z_3uzy&JU`7?+D+F|uJ8I3-9X^wp7N(W(_uyrSx#eG4U$J2Nz;=a=~a^sDfM`rvH2Xkhp^*nLECc6bdtmP2AlY><JvNKF)yC(L3D1~x3pTBww{i?ZYj4_i?_>I>PzQhy$emOU$(I4UMtG-e!P_WSM(=;?I=NfOZ%U!3TAU9Y1~?aYt*=qJ_QQYr1xbVDvof3~l|1Z7lWSVCT*yVXci4EtH$Vu<kM!O{C5<%YWL{oTsh1iZGfmw{MrFnjES>V;F=F|Ct{XM>DSctb-K@M)8VtZ%vjP)Ti8ESB%qZ*Tqs`GqWS`W2Ig8ZPiZ7_?2iC;Pn(UeMV;ql~)HbSc<k*Yys9PQ}SKjv-B}vva>U=7Vu%g~&$p<WwI1;M-g%(u1H5&IDt9SVxN{1AYy!r|)c%!M>r8Duopdr}2P!detZF(EJ1xtH?Ny3H8!tVu+fLT%nb4GHj41R<A#+l?sk5nqb>C-qdZ816{L>f%U<~wpi0m=0?Yj8XG?8W4ZZ;a@d!L3X2(FC+Lj;=h8f^N)m=B=K#oBNKGfyi`7~ujG<{Py^~k+nP@9p@?2s~uMm)Gp_G0>etyML<brbnkk`N&GZx`#ff`*XAfF4~#RD!`0WsgV)%b&XIHE#PGE<74M^)d3ZqSLbiGcoOtr~EHg?sra9v-h*W8=IDbiCOQ=-zA$=WhLI%9xM@POsLQppUML-`<>oL2&9a9Dj}6lyjz>L5x;Vl!8bu31Yf@&Z9ZW$VRS;b9AnnuyUpqHb1V;|1QJhqeS(^axg|J%Q#1;&cM)omHLKs5CN}!psAv<%L=MGPW{3MjoLfxiybL|lW9`kdW#JX+Hn)!9GA$927``?%P_iky5Tira`6~j=I_7H1u|PSu6z|Ax+ZGjJ(OzVLIXw5o6{tcEhS%D{MDqryifXSwcU|4T|(4&m?+8DSRNl|+VMd4taLK9l*J;R4+xuWhydV-I|~ViL;>T2HWWdUbFU0ipu%UbqDgUuFM~ICm7^r80wSpuA>@wbl?mF*9p(b*vPwMYrOtC7=k0!bEfXWNt!T)F29U9qg~)Yn=)e}qpC<PcS(cp72Z?;DwMH@(#c9ueijI6$ySFm!T|-GrD{il386y9CEHfP2dt)2YHBM!G5StSfj=*Hv74t8GCJ5UXuQ}>TDCN~gJFSjF&RaEhBweaA8O_L1nNMwz5G2f|dW_qkHMnU|WnW+}m~JcJ`)GI&xJS%ghLL5?>d3g}Dw(P^iQ69w2?;D}nUkaFrv{$x(;zDuID}}M`sr<Q4vhU*e;}UEg-3$6{oqe$m*gz{qkN~<QHVf38a8~1Lh+M?o99fYT2|4DooP$UDA%~)(6HY_-Gffsu3xD_I_E4D7N7*lyS)OPF(nL<C@6Svgz!5cgI?H|Bt2cr;i{?)nOc!$azN6oj=*aSeWbqe5mkI6Tn-Lj%2Oa}_+46V1#+0iV#VcisedMBoYN^rlRhFJ@UnB)>S|a0f=$_!hgbYg6jmv#(Yo)}deXg-^WIB~SDV3V`}0X2heJHdsRxVD(}>NC&e6~eEcpqfqVF#YtBjO3i{WUE8YvG-!X>v%c>2B>3k9(k*{84Rq;QdXZ;s;b>PNEUFjQOV0A|jvIMGizej-VS3e^rLv(XfRDC+oNKlp2aXNH$}3Wm?gU93E1R5bYYLJS=+<p4G;Gi8wYi!1v7|CsrcHP%$@kqu~jN+-5HGG=|la32)%YP4o)AR)Y}n<-=WvGCc7t^DvX`bIV!Z|?I>L9gyqey>88!&GIQWrUn>5CsLgB1nR1OE8Yhf9Smmkg@C-<d+4$rQhudV}UUrzIb6j9!0}-eZLUmNs!`y{#a>McYe2deag7O+eC-+t}hT@V_1>0+aC(sh&-s#mv889ZC_aoouZ4l)5{c<G^LLho)XolgzU?=S}2yq1Uz1sGz9jSd0j6_WRmI?GEc`+LxRTKS`q>KP#eWeIr_37QNkIY2LkuWvw9^dgk%jioLmI4FvSSfg5bx}i-qtCDdv79Ws4{{HRszgwEz(HZoloB)-P1oi{5FNvoT36>AV)z{HaQ*Ae-9#qDkfj4yN$2d0Ik}kFXFcO)+>DCs0-V=<ir1VM}kwA4J1Pz#yuCi9#1YV=La!i;*JVW~kvJSHfa@9~t5j;BQ>;JepuNa&!CgJVF*IhQ>8H1p%O)Ox+bB-!7eoLlM%U4|NfgA|Y1d+BFAVsR{B|5QDp|GZGuzaCB;H$@Awk*ff$-bCC|VD&JwCmPG`5XP|!R`_`w=N4-Zi^jtuZ@4e?IMF*93R(vvpxD2m~3}$N5JCQNKL%<40JGa!=T$fA1J_KzDpMp<fzzsk-6^XCxwWJ#1M#G|poQiU>Yw<*i><M%)paFSg5H#Snu$+lV<0I2qda47W)yNLFJkwvUbG>;agVj1BLc&GQkBfeH9;5)|H@*jtHQ>umwhJMoUy?azw1B}aK2tY(QAv6C9wC8jgrlS8E;6QjEC$lUT1yU4u?fgFV}1I;VhB>Dc`i_0Fwuq#eo^900ZwUNbTU9=h+xlHw5lc`AP`vLDTgbeCy|g8@f4uF5&;8LZthk@`J4`%h)W4lJoI)oD<DN+$rMl%S{j7Be$jM-Y3mE|UfTVWu_=Ys`g71L#*#^Z3YKj5e$NdxzNg4EHBa%cvIlg+;kxm7qfH{?uATjx@{imgo^-ai;JN>#I&9V_ijN9m93>aAhSZR$x^X1Z<4}yq+FvA+cz-BVy$(v=u;!75QLP%1*}U@?brDa}XBUDd@K=^U<4;v5jn_AD=$L6ARWgWZF}Y@9_;eeJbj<R`X&q>P_9HF0hQa`Iv->e)FPKU*39OMD*LYK{mlUmgcn65m5#KOnAE`x0#Wmb(Tt&Nz6SG!`#2ArmtRsn(vK>0t)FQ`YgkaffTCWf-@Ri1jMyj{O2ZIQc&kCiq+avb%UXCt{U9Lk;>F+lfJ+^>+#8iBj_2$dISFlGMBfJzENq>06!Rg`vea8|oNxP#CnF>b1(rc5~S2TM|5l4WuHaxO+CI9osVi$*g?rf<jYQ*1KuP%xUeaNPsWW|LaH1v2cu60~Vl~}^wNmQH51<jXUWD5j>uuxk``wYAo`G@m?o3k^?F@nAC9=C1u&7-aj{b6uITRVX`mfZl;<67z_*Tgs)k;HnW=nU-?yEvqZK$1F?ipZ<fE@5IGk1a4X_s_Uvl~%jJe4%UvTvGZTjqe!RBy--ONBXI&4}vWYV35!Ze6(B>6h|9TzfkvE6sa49fNr+)wlc%IC-R<6Os;g$Fekt{5$Q8XsST=KlndHmk%^G%qocrfzYruu7d-Dk%GM(+4QD4V?^F3N6yXvc;no0{zeD1VttAbSt4L=~{v_<OTG181)#~l~23mEltjP?rP>EhdYB)A9^=au7Qza5c5ve5hV-8&H{t~d4>Fl9mT)5zbmjRwEO6|I3w4rxk(jLapmUobhyDw|}BITq9$Fm0MDTL=ymKz)M<S$-5SkCA-pmF7QYd|}GY%n<GzUQA-voOZ6HA3W>I1}tP0!Bwp;Srt7V+(%1EfuBmlvIPuk5Y=s0U~C%DnS`37?gs@u&eg6sw<*H_<D=BV3_xhA`#c&8`?WU^j16FDk|Zor0?wudsMV#P67Rq9?Eh?=&x7KdK`RhHv)vYe&9*%IgQ=0q`O(nP|+C^*FZWMh!uA{?1J7s$Mvj21vSWXlqO@`mkDNkfN>$DnwMRMr-q{)2O!&VMS0E^HjHwYeq2hdwDgu^kG6J{R3ljor*Is^Y7pMc3l2E^xY7Kmu;S$dY6zJ5Poaal`PUl45HuK(L0Wq5E3m>zhm{$)-|2rLd@2#f1I(eAwdBH?o#U4a$Hl?y$;CR202>3*hAE!6UvZMohauT$UdKR~$vJt!(Ru}o8=^dMl<9`cl2)Y-j=jE2sC-9$JEXox88oaCdH4PSN7qeC#wVmK09fQq)13*hF*{SSR@<}XRFeQd5~Vc0AaS?(UX(7f#VXBSXjuQ7r`DDlbv*dEv`<P;s0J>?jxZQ;W2~swMI$ZGylv(dx36J+r8ugb^)hVBWPrLO_8}0xsKNBBFs+d&*?u_zD!KW70TV6|BNmR+$O6-!XDJ{IXbw`kzl=9zwQ-rJu+U}umxnb@PnY`{M|mhEZQ9bH?4cN7N@Qa@ZVOB**0-(j>_bU~>PaYRmlt(Xel6UyUh)oyh)9Tz6g6bkuVPAC8rOZIT~)b0EKG>l8eSNVrO`OMkUGb6Z$NESN4g{XWRm1qT{DoLI5Fdb>xoY|n6@U#Vi07(PxuEZ;c1S-G5q1mX)}xdV~{;}#Q%0i+&}_OH=q!V<Sy0pcL9V?aRxqD&vdv0Koa_IsP?i#LAPqQ2r1#VMu>!eX*(f=k*TMIn_Z&>mAXd5^)|Ldmo4Y0P@`Uje)EEhF05<C`2LaOc4#w7wnADXo|}9b)fDYhJ{xv|ihG%IS*D$y!^_*ktcoYE@PWA0NaeUAK7J>$B#KgQz>5wVvV%-T5dsF_A<TlP_hS`7+5zZS+-4inI_g|E*)tz-@Q;p|s!-}PE|Fvejg+1qEYF#_Dm&3mJ&X(_ndFYfBmeMwFjE2lfy!og0#w<L18P*B-pKkS(hNxJWR&*LP)li-2(R|;h{jNJOo>Sx<!Yo`0;>TW&%nF?;db^^Tx)BajTRmbrnH(~I`4s%lH2aYixHrzVBq{0=lGgQfom`^mm1#r8}EM+7R^pGtmn^6p(tA@_RKFQ2`itd_TC_jpz;tusUfono2vhdd!d((OolkaX3|T!ZltcQQp}_!HwVfuo*#Gnp=E|~6dJaELr(>$L9hofbH-?+?4W3bJg*GyCz2U|nBZKt$O0ADY$`elpCXJKYFn&M2@65IhgNk(#8&HyN@r#p!HC_?6-yyrO|o@o*>eBT0)I6ehw))e#?y5XV5^>wa|_>FD=yS{IErDFjZ6DXrDdY}%vGrsT&9s{H%W;^uCV7)iA+#=&<Ap0Nf;|*sEu#6o^QV?P8Bq5A!M#d0|rfk_<$zUW7+Jq1)g%(xC`4FZB->;f@JqEYAS6}mUzVsiQ`<YhL@Orl|m?F1^y<)d3rvkRk3dpE?iK&>(rmgO>mMlJnWQkXa`t|5Sxt~f?*xN<QR*bc&dQ?{{%6T5vHKohL0|3&FjBtjt<!|+%V7wHoIov3kp$wXzl2{EyBtpPB)<}^;nG-K1?g1I3v@3lN?~bE=ABQ^r!Bxst4LAY@4!}+MC&_Wfj(w1ulW1v<IMw7&jQ&O$y@2<Zps<LpGQn1%)qjk-FBNtVvSp^6*K<W|;;JD}^teOIDU17SOk2Jf>_C0ft7MTu$kV6#>{!kC`6pfkC}R|60j(0JY3CCxB@Yaz<%E=0J3-xg(|1E@lGv#Nit|_Y1QB(a$`P68GugWsqA?%bz6S-pfrpmGq5lll`ncd9-+i#_QhOS;&oF>vut><Y;9bcW_QP5Gcbhk=@IZW~>lqKna^Md7!?(n}fQYSg~b#m-+p(IAWTZVOvL343kRn53G#j_5EbGIJg+~F|9OA+Gz^B`jF?cGPL={f6?ikUn+i;?@|0Gq{xEfDfHDIE3e?&BHGteFbPNi?w*oS<`kq5RVa#`-*BHxO{lLf+`qqEOn#Vl>+l4iX{}a)?o7UD{9f(D1*DYxCuzJMfw)aa>|F6BAUB#u=A@jM^2}>7>jN;FZ!mb0&!29EeOh3Fj`)9AAtTm+P0_#*oMN%!bc;w3>xzTD))jwe^S^+7RvEh=eeSLmiXkf8yN}$YJjOMVcn(Q3GjwryAn*!qa}`JJrWvA2z4Oi6i8h}p)VPq{%mhNR9;V+`e*423NAQQjsQ{#b3|{S?$Q$S|*~TLxKG8nGtEI@ZISsq%X2uI%>A@UD06e)oU-Z*}zjt!?4AtERI?rj?wu5DA2Wzu#ldW;0=tQL(J1%D|O=wRk%XoT9wHC(K@Su<XCfV;)MkI(LOC#e|5F-jL4+CC6&K`j`i#s$$y$|i|DP7t>EGc+Q{Mur5Eww!L_<$JFk0z4X98h!(LZ_+ljuSf<FFE8zh^cMO^iKfRG>^pWwhk)!3&^3BE`0wnF~F8}OrATtabt6z;L>7+l|PT7dsg1v{RRzj(QJnm1mHt2cVzpk<PIksntz88S_JM0Qz*h_hir;ydLJUX*9%ppM)$@yCRYI38{TB#mIhyW8n`n|(?Oi3e4ak4_<rrvJKzg#`c%_cepk@?m4h%}o;e@DY7s(Ww%RA7Nn;Xz8SAG$o$%=`Qa_2b;RxW*dVhglSVR#t{O&H+u{~+e6%f#^+8pg^aDmy%LJPV0L+<2>R&u8c>JK8x%M$6ds!0_bG!uXeAhVP!uY6(FvWIdS?@hPr158Ifr144{9uVSKAyfGxx7+NwP@a?BW(Hf|!$-?)cC7W~m}3URZkt>o9Cub+hY1+ZzlWH$sIbFyZI-|gT`G^UGs7Wv7p1h4c<#=$#&eBn@WIco;T>$fqwt>>bePk?(kSgfKSwk$59QPtVlO+cdnBN&c$sv>o88}8R|eJ4$PF%4@YsKO@MECp!kn9cA_F4b2QtO}%z1%$=@AtOD%3Xdcgt1kIVJ#0;R)W7A2f^>NLdvvo-bLn9U0s#t6eM-h}DCu?<r4GgD}EGNyn?bH#<+3Ol8DeIY*FbV+%-JT^{#iVXH)LM{26=X<Eh&{Uhe3jp22J_fhPf@OyD}W|nD8n~C2CkaB6#;-u`m4i8CYzpx;o*~X08UtB$Rt`2-w+Y^x5n2^FuD+b#lKxiQK_R8&7sb*l95<t^o2W0<OY#8<Ayc2ozS5F@d#DnmX-?bE`9l_EtH}m9%V&YZSwH+t6X(*vJWBx7@aHWZfND;j0{{TD}1d{}kCAxTJwMbnm01F%tUm~$KgwC1+f_I5tDr-}i=yR7c><}FChUCXrIkZY&Lh}c$CtIXA*9ua$;3#imCImD5V|hjekx*gxg@&1^02LhK1rN95{KFj>eFeorZ72{qx1D0`l>*(57}eT!2zmPRiUz{F&a{lr+7k+=Dgu|0An$7~Lu3Pa<wAoSxTIs0=TDS#0|!$`HRxX$ea5i~9<712^wWGdPRtQ^kxVvGjB25xyPEDJbc#x^izN!y>^+(7ov@+ba8J2MSWr=E{~=0m=JJx_*y4~W!L2U)*>%v~Msjq2+PDZ-Tht>Vws}ax8LDEb1P?0w62IrhT4jw%E?gvA;T*0rwDCh17m0NCZ&Ht8u(OJ=85=jsytBRBM?YngE_Gr;WOvs|32|+ONi^WtCTt+MqWCa-V?Hbuj5*+MFn(U6tQ?H#l?Rrv$Cd(s+As%#ai<<rLsApzIW@&`rb2+wJdw)Z<@jPdr<hET(7geyJq2<pp*ktrGNod3%Sd|WJSb`0^#0oT&}4I-uV{nD<q}SbZudi&?y;z^3^UbLco}@uA{U4YC4~v&NcgWIBBG&lh8!$Ulc-m=!yxrs30l&}82wWNgaQ47p%s~fCQI`TR8B;G5F==v#!`IwR1s4z2=Memi0uWAUWyPiYGiPW>hN{TI%xccBsKaC3}lSy28+KP3QVY}Sp0eH7FXcW%@6fL0jBPW0%fO7v8~~Z??}g_+ifh}1GZrD4;@eN$dZ0HWZG*-LWl}(VMf@fl^-egziQlis6}-uy6aO0=3quokSL>4XiT)o+%odV6mlUhL>N456Si-US#zPq5osnqfbpU)#uhXo<4?*_VYvjT6pg<HZzK|j`~Z-{YE1=ToT>^7I9!A$O1i6(+p?xQWNtq)VE%G@jZU876OBJ5!MEAwJCO}8cDvk6Ejwonw2eC`>b7xXzEa1LIl{+X#&E~CJq~>Vvq=V|v&|KLewJ-B#mcscA1}2Ne1^hSrY8`Xg2U$^y^~uDi6T<K7)SC~pA6A&dfNnC?r#(rt#}+dPdE^A4f!ljhg5l>Kl^n9IA^A*7<qB*3qs*CE8!?)emGhBY?R0epy4!&5+rN^x|`2H^6EmA1u*BigYDJG8GU#g?#+r`qpA%IU3Oo0;qME|Hy6`9>AJ^K{%ee_Ffp$dLDJ2}d50S{WhF@e&{+F6=tP(lr!f?gD3DLhWL@Zg*#V>>^*?nI2x8k$&mQsto(O7I*s2Lo?U{sTFVt9}h}Cx^jh%Y=@G<fv!p%vy7b;Kd@&E6=iPw;U4avnVvd`Ij{DPL%+)HL)6`4N>XtVt*1ybq9#QyrrMQP=u#{`|~y0iv<_&9%Gf|aocyoCdWX0lhnic$~)SW*tPpoKn=aMe@V#@bekgBtf`$1u;4NKx(^Vy(`q8A3ZTDBIA{!~fJVHVmLi{wX$-tlt11HNu&^Q&YSn(JQ<@b)L~AZK}43$cS85V~L|yl-NCD;_|EH*$;7#On_75=j8y<@0=of67wR=_6fDRX)f+UexdvULd}YXhA|;Cby;ZbY|SP60mmP^CbE=_I$fwoz-`hGTsYUeZ;^Rh8dHkV&vyB=C{s}dT4u3>G_(+{Re1#li8BcXYhn|SByWo&E~`?XU)gYQ7s>8W<!mZ0WP=*N5p4r-4*>XKB^*h9<4@CAxM@+&m(!VSTLTF791ump!)_~#t{S8lJ}o~Lp(xl%97&f)3Ci)b6sxcQg4a^&Ba%PA-Du0+ag?kCUik8yumS+-j<`q(3)eRkI9|VXwjqm0QY^(4j4DHL5w8{JpNQt9!_!bA!*bV>xKEdZFvk2VV@X!6QaKonERilqBOr&gK;X3j%v1EvL%>*s3TXUKIvSnxBm4<$=FKb3RI)&#*1f1VCp@X+4)FvEpu5qY6?(-T5(_AG<?TJYeYT57n$y8vCrsDeKrM4$!*v}KmTwFaBL^v!Wt-EQd~~E*c7lR-UI;Zo`{=z~nJUG2yOjTSnc<R@>6(O;O0A3rIEEHfw?D`dA#h;E+Vu?eS$Ji5=0J#dS`8>8#|cRa7%BpajqGfiv3_K`9wzayD`RfuSX^9rK<Q3PTxj=JfA;puE=}^R^z^8gU@>77nv&=Zi`*@Ebq7pJ?8D}K^Gx%XA<4=wB>w~z-}iASxlK?6kfi3F;b-HOepo}SD;6LB2_%+tg#{~u>7U6gG9_m+#oESsX3aWhy%Q)=x*Ksw8z?A$WUQYfSi)vAo{*8)btaxK3LjCSS{yuIlhq~|=K;n&zhD*$w$^WLC^BL4NY=9EBoF?ak0xiLzNAm|w;%&T*%SAwf!2i-tB!y<Iji=@zj^2=)e}$=0et>?5h?W9AWRR9Fpa`g#@J1R;j$r%2$+_cNNYM}cSWsk$;DiWv;t#VuZ;Z~?U5QF3wtm3lk9{;4d6^4Fzm%KOK-}ZuwBbq19pRMbO}=xe0`Q}_iQ@VAP3C5(KT0v*rs4|xoHool)Qof6{GUrLsDGD#QYe|s0^atqPER&z|qcEA{L)M-p-`lJyJu^l$c*|b1m5b5o3@<BTN|0tsnI0z=HQU((RDeS#kW_xbnmoOANBaBq0Wt{lc5GIz`nc<Q~z$!nSZ4JS-OJZ~onuVr?-*N|hxl{Jrc652XtzFZI0son9_@lCa)Q&MN#M(}#uh$es+JS6ILK`3*6N6H6{|AuYD6XJQbWM^E6#`CG}ZWm@!X*8wEnXac?d5t+(d%k+B>$Xf+6OD6qdyxxa>T9m$UNbel7Q0rwp3<2){TqsC1^4ar(;tH*30;cqp_S#n??pQ#5_97k*l`M%Ivg|qCWv0r__m8nk;7fA|6iW&_Oc}LwSNNWFX6pz(!g6_t-7D85TvNWOdxv#blg8|WI{%plz-W@$2p4p9Au@NZFe*$wDC^MFg+TBU0Pdi_#BAF(WmedP^+rYxD{%%>b*4qejF3blT!11kd0FnwiQE;;2ilz*zAOx7EFCPmOci-b@-KkyISN>~w>|n5!k&(7o6t&D*zezaM#ynVe%=p5B>EQGTtYqz3&rlG<2aP+KqAK)>x%?1)z~!3B1fIo(cK9>xnGG)m|&SCV`BYmmJ9YhqZxNS$*~VJMMn86`8Z?9xsv?7!vj82bd5P3I&2=3oKw4Ek+UDowa)+qo!SL)hg6YbCTs!Hp`?5`+Xa)}Bs~F-wQ4jD-P@qoby=$%A8kbMyezaM)m=&{z#P<jFyB<rKa3Zt#SLa;FBc<aK+aIY8r+#NhBUYgZPr8efO8+B?BL`s;GOAlU*UjWbo^Hhzm*XdL4=kaU0XdeUCrvhIL32#w2ah(BU~@RP#U8RprUMM=gsmM{5c*FdOQMkQqg+~o)QC>M;#ZCcpUsRC~W0;s3Y!N9yT4W4nlgpRS2R^(up1A!&gYm1{`^e;5Ol~D*>ebn{fm7VrjlQ0SS~EB9%5ov8)m$hrxt5oU-*{3P|z~_<41bb&kjaFlEvWVnJWmD{#j%k$@erXS+;m*{@eNp?!pp^Q#O`K>3jnl7nJRa)=mbEJz3+{s?Ql7NW+=lyXp?nkW}YduOqRts^M|(OMqHp9IfAVd%yS%otfhG_^6_ZZrHURoG^)wKdQM*rLvnhiP*v%y|GD&Fh~$r&!pcK)3nxH(vrDjh3fA7!Kt&q?BbNt07B9Cd&Z!Dsqc#Of>&=@O}LWC+eJJlfT{|%9HGcv(bnZcrPop1nn}y^By>DPoX3<^B|g8{(Ijl!6<sEepZn%(=JrEU&kF%lMU+Wn1XFcvCo2lZFF&YPxq)4DU0w&iV}@)*kNXyCe3?z^11e#j%&a)uC>|N;tV$QCVULm8pgX^_4ef`-^-!5veE?WDhZ!&a1FV`sN;@HU2y1XT-K5FvF9*4OU?bnk`UyD1@2vp`or$eud_f5KOQ;ra+NvB&~q?T*lLJ5TJJe3);0G7^$@S=6H$By$Brs<!u>|t__VYL>QYV@KTR`q{%M53n+^m!Xw{m#uOpLk&xSckBgr@2cmhGj!2HavbuhqQ!vNn!(($SFyTLYc;vHVhlxnK{HP%5*RQi}Mb_&kS%D(WezL7!HAho*Kutly?ub+&N`Fi!brow-Ik*0wNG$_S;ANE$Rf0o+_)@iJQl<!y%)NWIc6q>Q%vY}O56mwJQQNlSuB6wELWR$J)H_rduf64-&27-Q*R3`mYwFtzdAH<xLe?19YGV_R1;?<tz=t1c$ZNi{Pzx-FttD$EokJM}G_*AFYElk;tEPX6t#7=Qn&*?m%B9N+_XJjKelS3xiTp)6R$zRH2hGhfDIr9?>^C8T+Iwr`xL`>98m_6K=$zJ%R?XoC6++mQ`H8^n8fP0qMxlFle{;XqLd|G~6*$AiQXftbq$JxapF(Mnd3G@B?@A9z-kzq71$9}j*K49m3g92XZ_f+)COoTd;pk+nIYFAVmId?Qk8(DM3psQzTH)MwgA0(k4;m)($zm}ZE^&-PHbEFnZfql0T(18QTHfgd6(}|7K8LveX0AQX|tplyoPxl^Je)4yQo1pwEY$^0=+{yW^FN#IhkdNqL>zNdyYL9Rjtljfx!@)q32GZh=JA4a-F;y4FhmHSNxJJNAQVzLaNN%Mc0}~hn3U5KVDh5Njp&Ar{AVoHyU{Bxf5(I`E!>Ws8u3@O+bt+T|F7QnK0ZD;^0BM;$JGZ|~`10sO@j86iD5X-p{DUX<-rfi;mw)-uEhh6+ylR95m=gK!EhG~wh|$XZ-U!t5fd!|Ks6n>{CR5P>*M09^Bb>vBsb4Z=`^<X`FnYQdg<#QsyUcL2E2=V@*e+_XPXcH04e^a@9#=$)D=39&p-lroZo#rZuWK-peVHhLQNP9A@aRqtFe<F!U=ADl{Nzum3FsWPqJfyH2G3|=(ei`NI_hX1LSS6cSJFKr^rVFvy>6H6sJSDA=4dyT{GyxznryVhwQSaIs5Iw)vJ@+#Y&{)Hw}EmzfSg_(u|u|6&1*zbq5XV9$W_|}5q>UhnrJt)fFI@alCTBeq3EZ0kVQ8OVjFa9hZ22u1|Nq>(5^U~2<+G<ZOhkKw?OitSX--Db<rEf{Tcy&R|d#F6=vfYf<?{oW^n_lyA_UroSp?Z`u%a6aG3NWkksknITez@1wKINd<V@Y?ZP29fuag<TG@-yatqOK2tWWhlJf%o0N7uX8tcdr<OXG3x6H1I&Qi`a7ljTVy`y@_*^Qkzi=cvPEDnzTgZ&PQ;8Zu!8l>%>35eb7DEZF(>{xFidCiQz7X-)EF;TJXK9p@^AY*6}V)p6(hMM3JIV1!Sf$xS|>dS6Mc&us|=ww5Ueuj)a3`-eK;)$$1whOBwO|9eqmI<%A1-vMvpbU&wCuSFjv;ICnRK{TFJ9s6*_y+4U8k?WV9z}EJ=|S%C-?LR<`;?zF>nQ3pnrGG$%LoR*wU!G({{B4*x6F)imna01B@m68oe7F%X}I&5td5}}fdD5LIP^~m2@R6qT?^G-X_=}4&|ya_0$7^?<bNFq2Nz%DKn>CA9XSLXk{qJ1$-#xo#vJ~>F>Qu67YDMpz~VrT2HN_?P?gVxxF;e*<lDQ6v<6uaCpo1kRZgJDy2I^WNjfM@9Si^46jom*wvjNf1D{ePTXTw}P31sZ&xGfdC;lPFX9D$?4q<Vn!&@`$^FhfK{f210WLS03{Sg!|2{mXk{8o?7DQ2ne!M!7KOlR+_@Gy$<&c%qaI*?7LA0jxQD+0%@7y+9++R+Vy*ka&Ju&HzP_Opi|{<;rnTxenXNl9is+uvikF#SZpM1kosb`Nw*cxkvy`po^$*8smc8a&X6FPGM358AMa9;lizNW2Ab1QjevP&bYcOX{K0Dy)t4+4@M=;LT4O;D@#eub>m-u7QG~*4=AY-79%<)FFC}Rg{q+_G5&c6>)b!pn`QBCBm>oAX?x?N;KliQ#u!lAKVqO0#qMw9Ar|d+UpC9=h&MJ1ms1k@c~4U@e1W?JA^=Ia8X923E5qNf*wc_0RSi1)0-$)C{)yVSGrz0YZ~JK&zFB!?zsL`?)Fa6j7;x2o(|QqU2>axa%%1Vcbs^;UbT4&IUtbkzt$`W6cozs)VPZg9K(1`Eg7br2Jr0R+NrsX_ZrHARHgD63{o(1G{~Z&UIKuEy_Jd=uD`EQ@~EVp6AF~YkczupT$=rZJd0BX;u)BlVEn4=hEBbJkQ*;2V?a2^VDJ=hI>2I6b{!+;X0z)FIvN|aNVCR6+C3no5luwtH-j9W5UBrxsY|HdlDI*|sN_0Dl7NzG&?A8hy&Qz;F$a{vSL!Ar*%}-xL!xe;-XhY4iY}^6Me6?&P>vB#N<-^z@(lus()zRMKy;vVJ1O#*dbzn?jbtgpiE<ScxR^*z$-ghL^2Nt~G!de5R8p`q*FOIJ|ELv@**6y1pDK!!uIoczU;#6Un|Y{s!YOl0oNzKg6j}*uoCuO%hz;IhgHl~xHZl!X6^4cd?UKp0pvBKNrvu;(It6Z~444q%jw+kmmASDh!yx6ls2MbT?0@G&$kNdZOqd+)J2Cswsa|}q)yIV)RBJy^v7&NO%+CyL6o7nK*g)OKD6UoZP})Uc9Sp-?dWaVdb_i>N-WkS2yqf<A@SZ7oApJDLY`$J`aa95{o>Pn8h=-ICiqN!|V7f_XI~@TAmJ!OQ%-0M*e)Zy5;EoL!nzhasl!8vbG3LX^Fo(TOi}HsLIbyt+r6kzbsOHW-=+P|XmR)Z4#k4jQJ;^bn^*EWe+4?qNK4K31RAYOl_=_gaK47om?1|E9A8ZD7B)|imHh+gC>XD>tHq9Ha_`X|#=%G5c*S4BT(@Hd~3BV88cNUEr70-cp7bl?t>nO~-9;KLQsLrNXSXfYy>6>uEGF_Jl$Op+aWXisgt?RN&u$R%y$d`<l<;ZN6mD#HULuPW*7)l<|MGOZ-aOW${E9pQ9CKYBTF8Xn;us7cN_hd&vC_Hg@&L3ST>bXzobsSZ6wgL?b1dcffb0&oC7#ITaLHV><vLqzY91VsTxp6sf6_Xx1O++D}wnU>re8h@+|L<vB+@T8g@*l!cRhJvv`d%%+>{tpAMcBBMC=vJLZtDhhDX4ZAyUu9EeT*syA(5>R8fP@C-@Q_f4iWbGOQ*kw#3M3If<9`;I?F7g42<}crxcWK2jTfs;W#o??lSDq!Sq)dx#xOEv*YCD^W3xc<d4|~{$UZP>UaFv$|hqJ9{^^{RJ**q)H`;?=TfxF;#U|rya(h6ZEp7!dJ5{H86YzXJWb3eM1Ta%&gWB-yyqD*XNE;Sd|*O?^SC8SNxl|mNGE3_M6>s6(8atq`fG}f%buV?r=3N5%+#hkla~)XvKD$cz@7NbWE>fM%X@x+fWu-FjLs*qW~0QXV7w|aELI65)wLoW`Je9s_}2IcNUI}<<PU!Jn>XUK&moOaJu(EabwG}4NLxt*u^($6k``bARUjqGPkOHZn~1O-@tajl$~;JlWY-V3;soMah0J_~0`%|aB<D8>r1Zw|9oIx@DZyQ7h~4FsVJF&+r;7GbV^1AN33^}<9v9~l?YvYJQ8}-vft};7oH(f;Q|Z^v3H@<b@h~ZK1T?dka#wHRc268T%}>VJLuNm8sU4ytDmGVXdV?bBPxGyY`)8X|&5lWkr4N!9PK~PGjj#^c;W;#NUNM+0PhWC9pW`?!e5RP)eI-(ipQoNx)-3jI92omTL1x{~957TH)9SNBaj0vLl|CPmWq-^s-v5wpda9$$cEz`3`Va>gbqAv@fTo!vC9l?G4q2#_XRqD`HAg1YK=R>H&4zkMWWX);tI$d$n-wW2uRymM9GC4Okf<~0u9w?{cxRWs(D-aoCA3eCzYpCqq>!I$)8~6e>*OoYzu-r|^cBINHoB8)>k&~eu-4fgxV}6)?K8@=Eg?C^8j2+j-wg-W1hB*SmtEAAJ4<EQI7(iE4g4_~)w+A*d_8?QHI?5Y9k*uqK%po5jq${Q9!Hk%!inOHZYLZjl(E3;V>yPZe3>zrDdjlq;hn_D>T{sz$U7akxLx_GsM$rA7d0$>qU22ZCBGhklF0_(^DpptLxg{27hH_6zKp&4U9##3estq?j+73U$(7+Li9`*_00AV4G_~T->IevFGB59x@%Ralmr2`V6kadvIfz)K+8E-~V3VRi#Bf|W;n6iITGHRchnKbFgqH_>?9&f~-Lp<xwh{6iys=SfH5NIuo$yYg@OH{4$_ote(C6AI_u4EI?kyW!#_35@q!QV<X|#H8^*_a|f{y>6REqPVo1^D5Sow*?ggxkIwjO&5z~`)up)!geLTm%-Jn+6as-6aw14zU=_dgnhkY(OnS;-62jzVQmfUWLih*-GMEKTJ7j~-hg;Pq=l25Mife~ibeo6YR>qkou>T~3|Ou;%WIs;jm55|+S)`<_*u*=mu(WpS(RT;n~SqVhoyCvZBq|3$EB06eU)*hs%zk@W6{(i&As(Qj7KxmiV2OH;mZWlC70gy`e!Qn5;?(`+(=g{&-dw=`{VQ~wWUf?fqe98N9MxKWqr`*mj{l2HfBq{(Z>Vs)$Pv;en<+k)V8+B5a@Bg^)Pc(>dpi>_TKw)_WSl!z%=ElI)7$jtt>?1<$^3+>Z1`a&(+lfn2}2Qq^k*BGJso~1|C*)zf8CgKUKF|tb}H>d+mmyw2Yh@&sVVZ-B)Blq;=wOd=;cS7P<$ra&_ZCWGl_%t<$H$HVp$|kFqIj!Bx`taLMb(kGZ4uC)vQoSL}c*s2P9YjOIQqz2%bO|W7|HYqF7k6x+CO)OUsMN#2sz)gx?)0Fh@E13)wp~X<&7(adv<}frZOc!J(H8!?s;;Ajzm_X<wf)eK(7*fhJ8!RkZG@(TFdu}$m|GQY%BLIDyKl5UBzkLR&wUX{$;fSFnL?l_*{)y>XR1;H5)GKoepV&S2UDPA>FYtkIF^otJ{kTh!|6yKP<`QAlZW8mf3g+)M86nKf?Jp0r#Bk{i&)qN_Mm{tHpGyj5AVvENXvv-^cXH<7Jw=jG3a6i?HL9KBy&5p6zb-Q<uY=)n&o8d@~8iwb@Zcl{x4iocu1t9;N0u+(vl+>V+Mhvl#KDda=4rr&=_?0M&&ZP<_u_by%+CKM=J#8wx|ZdLj&}X7a~Pu=oQX`f;5RGky4CYD)hqHVtZ{wAKZtc;rR=1;|8YGVDlwJzcr%ONawR=16$FxTqo!o)H(I<(cd>9iDN1cp;$uF1`vq{kQkPNNYtv~P=fvfLcQ(BYFUaKKqhZJAsF=Zzz_Vw_7`K)6!s&IrVNMQ-lOija%yo@q0}V)>~0Xa`KYib*M(W6$==KS89v8%*AW4xY*SZ4kdf>C0YkOwU(<J}HgmC*pr3g9Ke7G*{!XLej|<U%tlQcd^@9eL9T%^1AU`Oqe4mv5E-3u;OpdeQ^#u@z3ev2C<icCy_+0-txu5{xt;{C4B&c!F9+)yM=V4qKq5*(a|8@5U!{LAcDI4GtCv==Kq!JTZopATCOwHR~B&a=?EcwDlszM2!LaEXiN`yiSQU#);XTd_Xy5)+KTjD%P;oVQ8Sq7b%fz6ML8eSKHNfs?aCMPq`J!Mk-0+YD)TK|*jDj9=2Gac66bGPw=k|!z(b6sl+5loUn4{O!$gxC6cj{Yy)-Msq43Lc*|m`EeLvjk)hr+)y-f`|kLiFuGSJ8U=1$%gcuD2a4+!Q!OIOLoh|n;7hfS5l@6$&e3Vr*eSQ`IFe5{VnK|6~)lXb?nma;xdsv701@|z%-GY#=>y!qt|hSO~ml^gLE4{j(W&woF)t;QbvX(SeU7I6+?;pE21h{^zrU2kNMzw#J=z<hCz&Mms2ON>N~s<Yd~mueaEN3JXDQ7h7z&~TcE$l&Hd?*hjlNBLi^w=LVi!uYH*MToxh6*Yp5h3`Ub1hqgXCF{_ItPY@FpV*yx%gW1VHT3qp?B#sPLgJGSMmKn(gzOdbBl62fR|ODUn~C?Vy<gI_|p$<ESl9$F0e?SfNG!D;2|AX3MgK>yMK*z2oSFTCPxgY)4tZ0hH~un`(J(0h6m#?><vtDRKPXPh~=+uRMwh93{w&AdFh0J?(r<)@fkCOMY7l6-Z({kKDIGH9^!cbXC=9Ri+=GXUzHm{-tADnJ4{irz&N*_XUP&&R$F{Fa*^5Z$~op_p<R;W;WUk6mn>YFCcJ;7+lAKJU2EgaQ$g?XC()`1R-FP<afC@K#5$a%}Y6oWGYx(tBTp5D>ERBMgTL(2JNO@I5_nJlI}L<j!Uc&(6(=%NXU|zb!cHGJzZK$h&g^yb8_XyE2Az)R>h#!QF4-`YFmz(wK~AttTf#mm)BY|31<dO6?P>XTY17C}il8*xI$TQJ^u5oU#XPj^MQrwZj%q?pMF+`hvx8#JwW2)kSkY-A1RtqM3ytIta-YLo!2^G8W9RC-p}*CtgYd7=z_UgZO|}Hqh<lvq4?@ycYpFOdJk1AdR*S03ZMu0LCB?M&kE@ZU4z1(LQC5i9@yDoN<r(8sLLcPE8_vX9{h}O?3=90Kr07FxCLf0NenPNB$U0vvPpr+sPWMIWng?u&iMW!>|Y=Oy>{;CKH_Lt4c;j*=Ak4{o(O(fjoehi(}zEoV^?g7aMtdE6*1szrgvMGlGvpWpmGM6ysYgO1d|t@TbnmrEos4Ip^B1*5Y4x*QyH<w^$DLaUD9H5MwcT_mUFAk#Va$6gu=7!3>|For@1BOnHxBQ`tL}=7UZNdQ)y>TyNOF9aa1uR*Q%@mB{SP6IY%Rf&?E8GM~xtKieQ6qJe(b|2AT}=yA2b+TXTXqp|S>Dke56lhv#M0Y2Mnl=CHoPr<l1e%4_$it4t>_s1`4U5rzOfd#fs7VRSGQ<9`l?&u`vV_NcSJ}IKx{+I60Txgt<MxUlsqv<WDcl7D<AJaaAnYt-Vjrzg5UnC`!n%nXJLyzTU5}u>b0%0%;rnypA=wq!Ewz$(FXuaQb2{%=l^G>2Nx3iZ%*^84gB)CV=tHbKqp5Q~lX;Tk<{qU@rg!V<rQA+H5E_ZEI*eh(0YlliuxUgtYcyjIOf1Q#9#<q_Pbh3?%i_4){Ygo`o5byo2LTE9VW;tH+CP}blPO^wR#zROATgHR|LQY4LoG}q2o)8g4vnU@M76|yjp#uO0;An6>co2Z$Vw&DMt-|he&TX6QO`(@qPcgu~noz*pRLcFG<|d1Qz*v1iE*=!$Oh_o6-{YZ++jO3N7EAmElj}1IB0e8Gu*lFv1l%l3IvC5W&m`DCcKu)Og1JZ(2AG5~iziJ)<gv(Ke8Gsw@49QPT7b4+i+|PWKXJU!#_1G=m8D6}s^v-0H-1joj#>x*E{&>GrcZYg$?Nb5U9<41r8-?o?-?2wOr^h$p3q9ubx5duR60q;ijq_P0rdFnIx(Or;slIJMYWmw+Osc2id)|_y=hx>zH_qcfW0{sN-Is~NiK~lzIhwJiVbNMQtY=8yK2;&Z%#P9N%P5@`8G766<Rp_%dO&<N<__3+D%PWY)w)8kHv4l_WYSxO>lJAK%i|;ai4L8o;5e#SV7oUF@(IvsdVJblEKdrk*{_k@jYl?V~9Va-gZ<8C>E9oOCloFr=&H4k3-m4=8*MiikBpOU3pw`Q;+D~{Q``yth5-qxdH%VFaS7+m`o@UNW>9w97c(JQ%xneGSYz1TQkGxZO8sX-Y$5ICQ#EM>n79znJsBB1`gEJ%x}HDYK3wWwIi(G8vM5mH6u@e9^2_BS5y8NI$*g-)a{v6zj(|Cs@~kAH&_KWJOmcZ5gGjSRdY0a^@3{3t}^L0L;P^)Sv8Kwkmm>)iUWO9D{WJY*>foU9nuc_%(^HE5z2)ENk1b8tb*{`W3?n-lm;M!&-%FO9AG(I7$3l5Q$nWMFzD=z(%Rys!M&|;SCS?1vZ2a;mb$)j8~<&e`tVA0OxIl{ki88ckd@IWaN(i}CH(`iyylaku&{S^nZz*)xT;IaALBF*OOFPJv4PxmuDkh%CO}HH!}{W``vzud@U!9E1K%peNl(-?hKFRp22`h@)dXFMW)3(yS*JK1OpZJ>QS;DnsW9pP-VP0q;dehBr7NAgqi2E@(ol-vJkM@rk4!+e0rqf9Di&OAV4C)`Nsh9)s=!}2K3L;f!PWGf){PNoUpYci{#Yb!wl0T}cx#I=be*ZGMJ3K$*`~cw0*Yac7LMWu#i5nCdMbn#YYTaiK?JHXh&#)we2%rdao^WokJ}Izq5RTe9t=+$)3XYj@A7frs#bvs#_36YxSVt@Nn#kmi4Frp3!egq7#-?F25IS1Tfr+`3N3;>E&Qie@I%94OG74^4d2y*=Zk<Y)Bubt@7RNth{S*^MzK2fFXUbUoqQ!AGRX=uYhkKgNBVGK2V9M}yMCX}7%{t;2mDe`K=-#bL(7stm-pHzK4x-%@mI?aO@KSjJoNz%n1DvMGja0U2q68dr3Xe`b<VmMq%0klD{h`w;rk-eVUbIGy|X_n=z*E9oi3K~xX0HB(F7Qzij!K8mJJtiIpwEskxxFK5^$$Y>tEg+7!9$$$2KZ-;TwrjkcTY74`)*!qE-h9()iYAjc?8p^lttOu8Q-$y+Tm3F9c7>AVFr#^?u|Hyj7&|OT50|`A~~q!zy1mwz%y<c*sdOkB2yBb%|(9C{)_&;aajv&B9K|D~QQusap(5Cvp!23162GB+1An3F^WqJ!BSMw*_pmYT}_#6GJEBtlR}{1(7c-i;a{bQdmx7n|Hm=IHK}|Oao$aO+Q6RGLlJ1aUBp^iOR_;R};8PSKnSviDV%nptZ3(4vj|faxzYWA?Z#B*`Ou(P~Dq=V*HPAz#$bIv)jZWVHAhXaIK3{N~k-i{2~|STh$O<OjyuNRDi4?8u!S-UOZfh)FRdjpU<0rImU)=Br}JG-gyeOh@=pi)kWWybuy8t=CTM_A^kGQe5<<@FsM=q)rw`OQL4sT4V3}WNL!@4Dni*MDnpC9b58b<m+cCu2s?z+Nl^6DIE}-N0GDz#<BHi~x<CHo6c8EX$x0C(W7HQv2gk&BjldRW&6<JPC>G=NqA(F?jwugy`+aVo|G*ITGpEM;8CM|etV*;MPp}hU*^7IKx<0lDs=D!sm<u{+T8eP((1pJH&;*#ctLYoRKPB}4C`pk(lNiYkNex?K`5xKFWQ2tcc}<BB=FB}4nDc_D{Pzjoi8kL~f454Q1&qayz4X7kfh$;YJZpw-2?pA7d}Bju?-PXnAd^1Gp1@SbrE5`srPqT45KTt;d2k4kKkIAE2_tQ^br^1)=l=!)BTJ7v3uxZWfVHdIUHRlsiI^$8I3!%$rCf15t=%L=zu!VM3)rVd?@f5ozBTrS;IO#J1jceB$IG3zFz<%=FFKt|_w;n1Z&kNojR-16^)96lhPlTjJ4`{Xd;3|SRWu7fDG{HIIZyPY{);SFSaA$}D2@A`Nwn{b!|tE#4O{+B47L0UR6|^JI86duLRhc&PU}dv`I79jEK?L@u0BdeuKQmsA@EKEr*i68QL|>wS9N8b%4_+al0>yeLRTL<=I<jq5shJHEhmCj?UwL=N=)<rX2Gj%=FCo@+YE{&Fkb~DcM;3fdXC?p4C3Vfb82tCQY!RzDv@FB;~a?|ea0NxT{pX(e&Im6`y5*if}~2tVN06`aj`0%=9{*a{p$(xHF4noGHw(woZ=+k0bQ<Y1M=pTu#np;^EMg>Kh8~IZchR1<5GP;AXywzpCPqy*1LeYa&xs{P0{Px#=j{gJ2s>PVK~MP?^?$_5C=PqK2)aGK9nE!SI|H1s10%CzixRk0mrl}GdEzcC^AR7Un3zP_9c&ZFJEJ?p*b%&6i-{O9vZOgupTu{(H5hd<85%~y1YLi5;PFfG)Dd1aVbWCQ?z`DR6)-Px}4>-74zJQ_8>#bpT3v&Ftw{xw@AVzLaD8?PnM1X(Or*JmvDagO$G?T9NchL>zbqGfG<`?u%iY51j7sz4yT(0F{vUlwB@>82&zvB#WkJMf50owp^i}n1lnH~Kr@wFtIbR0sbN>Rf=^=4s6(XA37n-`(}-GBr(;=wQREmlR$kqxxpv>B9@>;~p3bG%I8~LYXwT3Vm-$5-8{|f!&LMW{o`8C?943s?)fm}M@t6vb$a0YOJy02Pl^GFczz0FOj{9!hUp$xxlW53eM~bXf!A^>$Qy(ifWHw6_RjnAoF2%V-iNx{&BOaSJ=wr!PI(3eNs}46<r51$X1$6_&UWV7+peam=W|Yx~i-<W+raX0xMD11inp?6F8p5b^sty=n>(=9fPYt?58oV=}KPdk$-Eg`akrml^-k@&|dnThqF{}zsFWK<armF7>#n}!dsD8)^<(>sY`!PrA7@j1K#sE?5j*AXxjDUYVbEVqusF?1(I=BKGF4LElZa57(BTvH}%NlD*N&?xF+J>MBxq!it9sS^IpO^GfaPSIwt)N&B(%pfay5%m)g9{pD3D-}9C7;$qE;bNdSS)o}KdJmMewwvWjOFBY+;H*dfN@)|b?5_rXjBrp!%hUY6_;&mWQ*h_P&}7zIJGaP3vVcaf`hd?Wk~`xaVqomMCdh@o4p{lN}0btRHZ(GxssFrkYUNa05VV;5`J=p&Rt0>pcn~zN~YwgNGlDF4qCQ%dc~duf#QOY?VKKE*4$ka1`Cb2H`E(4AEgFWjT7b|luH&R^Gkw8nNX>lJ7O+?OQxGU88nm3F}XxAi@2WZCes=+%i6)nG-|cP{re(mLW1)pXp|^q!^O}b&oAPq9j}^)2TCmIfkA17=E{1=smKiCVe?K_X8F-vYdh6^e@;d}?Wx@0NvSg5vDBZrf1yHd(_<-=|C0yYUz{p$mq#4`r)2fQ3!T8IO0}7H%0DPyBsDz$@CYN;`jyngRsv5$nlRTV<4(`!t*u;x<cQ|mK#}{r*okpKj4^;Co$y{V?9@cDCQ<>8#L^xA=xAcU-GD$$%rJ9~`G5$roUv#v^b|Sf;DK8Atf$!a^|3uHa4jO$p%r8~wd)@<uhmcDa3{Yyddmogf4%S`8X!+}qHrR=+T#WkV}L1Br_xbTuS|ebD0_A;ma}(a*~z55NSH7z`@GX0%Q7430e3K9{ZZTLDL(z-?!)QM=!7Mf^C3Xy;c2vPd+($>v<Le%%x@y6gM5x@9dKW=ADjm;ghJ4=Qn5j}tpbd<5KZQZkx!qVW6l9CGZ@YY17LtrqX%OY)I<2Lgas7=sFWT|LINyI8-a-wLRScYCD#MZ&btr|d$37U9u#koUFTn&WEjrQwQ<m)Xwk@hEpAe)y55YyzG@!{RVvXM{g-|1G`E7D+a#zcR0MOQf1}RWCjG+A6%*+9v=2EuA*1<|Y#CpAyl9(WOpvDfWGca&!o?#9!g*%-icaB7i(rP9I=Hm$6(^NDbV=#lDb5$<sPg>XXAd@~Y&3&H*7o!pKX+#U3bqq%n4O=&KQ@L7pW5De#)AexZH{#52P>zIE5jL`EnjPy?!YizzHk10O~BVt1Te0gFawukkPdouPa($g`)oB87f)-2Dnu<y7AT-+NN5nVy9nPCy6Dg%RP9PUjxXE=hgUTCoQ;a@Vc&zggdCTm-5xZ$u;a<Xk!)bUoBI%|2;nbcXiwXjbwka+MC#8!jz<LM>r(YE`b2q3ZCX}>x^&cSsBM%|)htm9rRs^$+GI4|A%KQv7CIznxK!qXcXRdkFdLk-nDBufQd!PszN*V;(-3iw?*MsJ=&En=UM&!&Ycqo|M=XKuo@9r!(5|zrY2&!DsVK^z`1oO*M0~LlPT(U`Zt?qlYxZ<vlF-yX1yL&W-e|hVf%go{X2ylLspuE$l{Jf<<cTB4a;D$N6k{Lro9Mp36WQUIbTYUmI7TkdLX1NGl5w&;TYF*c>1moB7+HDAmv-!S0}8f+*@p&Gs+pnz6~aXHJe{~96B&?-RS6ISm4<8qI1wa?s>RzKbj$<;d*%rcdNn5alvdO{jYT9X3}oYzeb};qB}7XEIZag`0`sH1covi=e_<}`J_*h1`9kl=QwG^*MNB@A1(&Kqq}9f6xeH75zFLIgkJd}rxuW42TLL+iX2e{*0!Zl>VJ`uupPQ?Pcg}{lUJL?zdY2k~Li*uBO2dmHt}K*SH9IYrRjkyO-m~1nq7r%UVD%XDK+4Pvf(_}1X9ve<-zn%2CYO`t@RL)whq2@90`jINE%hf;IIisfdZzTogFpA|Fh#N%6}MBqLeogSk+H7rp#CBtU{=5Y=ZVvu;#mAx6x{@cE3AA!tlCu_7QgaIxB{34OMQ=x1(vWfe37;1%iTmiadBfwsb3z*Cn7hN)MNpCs8G84Eg@HM)qh&AdKR4UmH@E#C@|55qKQP1?D?g)sH0L=$kY_rLXn5?38?;1lHe#6|EL!4J)Zc@Ys;vO8RGSP$?y_qxA*HIFKq}Fb&u1~BkV+*kXV+;#;k#={E8_v;BBo;Mn4h!#Kx!>W+q@rKRFrX(CRc1VhVL?c9(q<r!Cb|N`Vg4F_EY*6Qy+uf%p>vj~BV3;<&a$cdtj3);?zdnM^|}h;(|Xq`}~E2_&ksaZF@^_CVMp0TSs63Jn@BeE4FD9WVKFElBZnb3lkWZzDFF8M|)(SX5MlxW3Ti!FtJe)A&g*fRU%MP%Qb?zRNK4hFAmuemKZZYxOY#5H9WHV4oW0fopOqqbjnfKoWp__Xg{%-sqe=6_>yhBHzvWesoznr+0<K$rK<P^SmX4YLu<uUGKF68~4aZ8siAg=|l0?eNNULsv$wByjX8P1w<h79*uUZ*g&7m$o086dm03|jk-*#iYnA>1GbsI*IeOC&WF#(N$CKZaxlj8vEv#phaY2P;X0eRi>E<Dq!~GP16vXZaN}T95UaYqlKiHO+H8dF+h?@GPtF@tc2_m_xVY6fm@~eDl71{k?f#dqC+YE%ID{}R4N2TW^<-A&p7QHXDysadaXb+cJ=6FF>R34toZj{_=Br$tgAV#BVcQwYOQa1{>reH$V1Fj+g^1Q+hn=jh>OP4dEH`os4sQg0Q^Qq?1$eV-lOT|65EaWzWk?YmM4+T0<UQS2V<&z<vUQ8j7Du~N7&iygv(VPpGbwVO(^x0)OF1pPo5kLN(I~4MPXBrNJ|(f&#v(SgF)hw=^Pgl|*+)^uU*!OvkSxH)Up~fW@VN-8PawSy%_7(m>=Q1A@Q)&bAmhopg<2bp5qU4;6V{~<d@1Z(;Nkf+h6)br<ZQ;!0fkgW^-h-AUuv9<HvCQ*18e7oq3%y?LC9}GA`n8rb_ZW>H&a~(VF3axIK7aN<;<%TmO;y_jVa00&}u!TBHBP>)I(6p>_noUcu2JD)hz!|fg?4nWX~N!`L88)nBnpzGTX65CVI9iAM_9n_CU$N9D`u|(MinI3<Bl`E489_DRfiA+d)RlSyU=-q-+v9r_Ub127R-N6kV_`!Z{WHa9K_le$RutQxTIiT-Wzw30<c{y5p7!1z`r#Cm=QN_yg6T>Fc4t<Vp-$TNm|~I*y`N*z9*NQ`eM9h(kMIh=c6eBa~DiIb0W1vLeLVp;BaNyTLtVShIajwZh8sn3g`tu>2}T|D;JSF86PQhNo>sxoG9$s0<m8?dVc&y5|A&s%}R>1=Oe=Usk00m)~DEKjZZPvJ8c}3cT#ictO=@C=GfhG&UZnHpo02CmQRI6Y1C7EX=8F%3GoMd6|8#aMW`+hJF=p-++Y(5jeEar=JVTo*n8pr~M%o&h6BV^Xb#2@*O4}1_26e?t$>0l08JPYtSx>i5-TIw`=kxKGFW@S&U#Y)*!!BJJ$xM&DfuZdu-YP*MA#qtFd@}BVMNf;Z*=ZdH^BHDP-poa<Q=+pB0J@OzlWW>zaoHFFvOX>f9VW8f*9*%-%V<6k~`APT(wnXsTDt8v4<U2WP!*8zOf-^%;sd^u&I_XP=4SZr8RM5CP?`DDpu-0Fx8c`+DJ{@JV^zH5;c;Q#H;i?V%nNlrPLk6{K@{ziY7_2HY&=3UDiKk>F<>DOtb5;+3iLyDZ`EPz=JQ>o?B<-7$<7H+15oFffNkl)Uvq6Po6Z>s5ZZ;Y5R5;ZPrwFR&?L1u(_!0_z^%ZmR~wH1~u=Rf@|WRKWv0(!=A(`WZ5@Fr4kE)Kft6JXHWZ`A)<?yh)}w(qVBMnRZ}EAy-Oc=d2Eyczc)n#CD8VV^7m@wwE2Xz>hn`^Zeg4ykZ~+u|<_bf1>F{ynWk%5cdiR!BzJns*`V>jkN)>vC7cK7&6CXc?9saPAL<b%4%n7{FZ9F;ssw~z)W%{vq9MuzP<SlmBbDx)U<w%({h;s9MX3n!WbNn(tIBeVi($9qt2*{gimb$m!L{<B^)PSedhKW!(?51iZe>|8rDG!A#PK24XZOg_!zrxRq29iS`xJhmW&3GQ)m{CDQj7L1rK=6zL|+Od)ho@=H?f0esCUoP{cZ&2`d9^x?0p|L{8TmLI;j&U8DhHjWP>w=k*24>{zA0gB<inxcZUr;Llzkv<HcTf)>8;@}%lFXiP32=D0}IVKL{=DX3gbpAFEw7OUL)jMJ&gt=+cx^erZ_33LH{WY_Q)qeI`yefrs`M3r_jEX@<?2Q*!Tm$i3<9_6Z*iZuH=nM~s{G*6*dj!+L-`2&sZk3bFKuB>C!;!J>BEW$xUx3=%MDN3s-AtP{V!6oC;L>`aexM_EynK0^Mm)P!6gVXbQ;gVmlX4F|X-HPWX2bjPywAM1rs9x{`NN*HNx`(J19<*Fa2dr3DJScsQ3H0X~S9C#v8h>Jd74ok^Lx;-c(|R8BF{oD~>Ag+hB{4^Bl1uUo>}l)7NhcEu+aKP3q<x;CkPY{#IQe-8I*zl|P2<f3Tf|pja-)NEy(lW2K5k8tCvdu71v!c&1RkrmB(~^uAprb<-kw8^hkVwdE0rW1SLB+muK3%9!@Y&Q@sT%pvMpUHn1~z`esUM5Q|Mf!J{6+9jY!zhMkLoyQzMUJCL#8icz6`6Kf?MHp*1dsKXJRu|8ZFZ)fwlQDL9{%c%=80_+V^qCE6RN8il*iU6=41R+xr+_Z)<!CB2#+)d~%1GkG_Rb&or<m+}}>!(;$}m_Yty-M;2f;#1}ASba0+dKoNB>KIUep&j&K$<b;X_zqM!+weAjsT%LHd=p{HgLY909xgnAFhl^F>^?*Q%qYZulE|lLm!Bxc@HES=+2_lxGC*`mvg+JxX;LO)G%#{*<8Fw_bso&%2ppF$G#Qy-(7@gP7loQ5_QZ$o6weDD=Z~UXzobXb51}!j<|%@tUW)HE%nVGXjz&>R@yrf{rAL0s*l$KMTKXnXAgJ35+Uk2j7Y8cDgFU$wk`Lem=O}fsZRmtyVHZHH!i~dOF;>#dP03QpjrI5ELAQ-qF+yC&YREykpf`MS+j?GXspQ^jTORPhJpoWM+0#%K@?1DS7!oYV;XjUuG%F@)%KFyB!LR{xGd9Kz+J(Uab<s)v3d%w#<QA*<LWWdYug%GxAw;eBz9~{T{7YT*!-pZSH)J?f2u2-^7H3$Av8}g#_lHoONXG)>%Uc%PO=$Xzz-<qg#X%RZo9P1uLnr~avhJ-9L<<EKId4n8p!^Hxko7+}Dh(p>9O?J$uGz+wmT?dUp{t|S9n!p|RO8G1ofDi!I<eOh+oQQS24IqPFD~MV!yCo%d2$3KOn&zlR^?8?`Z}X=gC=*4I;*V^$@YVpE9@b<wbf?K%z2j&3K33;b*I-us~4zmOOl)<NXtXdEbE7r`g!*Xo-65NKf74$xq;Z5>7`?rpanD6!859Hd@0apbl7iYYi{x9FRQ5EBix~lWg3EWqC`R$dmSuTE}vJdXN<jcB)#;Jjkqg~P5j1WxOEM)F1Bc_dBDW@=f6hG9~<@b0;)Fh5vIi3x#Icg!~GOc9+54_3QKo?!<+B&>Nj0Q7iwu><{7@aSSwFK2-#Auw~D#Oa*%A0LK^1J0)lb%m=+&ioe2I!TE;eT??Hjg&{&*B0(V?!nXXUOkV1)|Rb!G-Q+SiQ;FHeVmjtS!5z6+sNe4DD$Q0qA$0<J}VL8a4jCeO|z*cxG7V@$XD{1FpsOrq-izCJn<-SJ45Vu#NB`gHUW~me6vOJ#Y5Y7L|y8{*b*SH<MBqIh>UK$sWVKYZ7HN}1kLEyizx>K8`hf~-TsTJaWH~uY7fD_!!_TK~y6dR2FLu<X*?qaZE7V>KnzUWw&a}}-Mys@$>0KnAUhfQ#P?q#1`naN617Me!VQ`47Tu=OEKp~jaDCq;w8Ln{S49^4HM5@H2>#aV`<$18SsC)kA}3xx{PE5BRdHqP+FGeM-*o^)TJXcRHy_lbpSj@Co$B#to#hqC||abWLN>fj3Y-tfla-(uzgul~j{pBf}#BARgX=&k{wXTuI$9L#KOC3zaZl%0WLml04Dg=ki(J((2u^kyJTkgZVmJTb6^g+e7ePaV@Gh(kM!&RCZrLec^SaSM~3kiPSfcZ%=;4T$D7&=C9|y;1dc0LnX;vH+kB;EmxI<}gShI4;3j!!BqgN*|ckO~KS9x+?AmfG<F7_m6*FG9+MO;{Azm$HQ?1h`EPoDYR%16_y4*1H^8QSfY(Gx>zba9a^p8O5maxXY7dcd?mGUQrDeBDf6T-VT^z*Pf(*J7}#ux5u;*H83lF@3+&E><(dLt2spjAl*5wy9+U@IJ8F2es!8RLyOeu`b+C}SM}TfPpl%pXlZf$k*H>;EGLF=ZW2**HkJUIzJ>}ePY(4`W>(sx9C%>OG%+I#DAs_blF=J39L-se|#a)gec<^uK3OnOyw==M^k7)9LECJkiKp1VazCh{$Ba=C<SSI8{<aP%5OoS%EqhN}YGf6M%x+pPBB47QnjiWHLPPU;crU6E4)hbGQx=F@`l(2!)TVdHuzrvnwnqM$<jA~z-3YuK0_6UScM!7p~io&a*{IMh^gU@g)t>^Or)N%8VI%FXfRabU{P4m8wwb3oj?}yYkJ}rf&GO%?)a_0^*4Gtmow)j)##M=KePfK{o^*O=8;6g^7qBNIagZJsC<MzRyeOjvYDFXr*T;loAj(bhqtzPBG&~ZZB+Xg{|te<+A_A)O<aE+4T(?vhP$kEp@eC|sI7vlNqIx<#nDtco3!pGn}QviKr1^5BNkTI#}Y7{L-mQ18Ai!~AY$_?I;0p8pQlklI7v~}@Wt!?`57oc^hD*!-9NIu!Dn}P=lU{iDQoB$6yiIr_W5^@F^qlA>|bBDieGi@~%|4D4vtywv{nv$RX3p3iA01yl5ku}EyVPku;tF==kxaQ<j+@{86xwr<`2kkP<MAZUZltkugMQFuuV6uQ2|K)bVjDgk=MX^{yZ?$wui}+t@mXRQY^Dd5axDq2>Qde6;eiXhn3sHTy6s45rU4~{v8C(m-OJrzHX(D)k(90CeIy!q~hVT(P>*$9@V1VIH!Jc#-Dy%pX&%?kD&vkln78rQRG$K%<uAk<?Xq=(=NS3a~t?|Ei#>$1)bISQ9ZcPM87`b8@>F{V9nup2n(4Cn|yR&w96q{6pU#ZU$O+WKm;-So@_*`gWQ4R&p_#N0+r1+z_L$<e|_-yVcDnfGVpJmc4U!ad|I;Jsx6YxVme3d9Tjlu58R9q7CUG1=D)7LF?Y$b5}V2u=zL2>W+RYmCeXA#1&%b;Z|^rJ;$4Ma&Jb+Fc@V4sL%$HTj!EwHy;(DbF%zGn56+TLCgGG~*B>;BOE^hizETkU9Q!ns@r!m&|>W`6!E6_p`)uyWTE)t<G1grfts98-;BTHooIhuhz@phiCW>Z#aSnYONC?nTyA7m@uVb`Ayfs3nQpCed|ujRutp2B5bb5x}1*=>H7fH4GqUk5lpQo~8LdU$)VtSNrx|YCNV~a-V@ne=_+B;pd<!nT;`&Sc*)(tAlq&mB`Q(k#;uwaklDowp<%+3Rx-v=DQucZHkTpytHS<x4x!b-vQGZ{5m+qbMQ7G^wkigl2{W2ycT3>)q*zC5)*=wCvnu_;%K?t_-ay$7kp`>D*63gWIa=ri3I7a^4ZF?H|=fJD-_ha0}8)=NJKzKHR;1J><;L+2Yx`uA~*6(%3)@!Hidq8bR!lq(qfUtjG7~p=jfA+dJsbP0Ik6)Q%WhNl(Na4_7*BFjpOLUP6USpngmV+&w1+C*UE(q6&LPmxjq`sTu0%&I=q_Q^+Lyka-+G+`uG~M@N3_AYtTal^^hJUTOpNtxb$%7;V>{TFjNHY#-qHvo?W+54Sl&b8jfnN_XfoIh7~9r2Yg^70|Zr=h?t150YM0fQW+E-4P%W`I~RusM~JlOjk8FR2|>p~hOlU+>2T*f>?8NFbgT@I1V0{?;oygaedLqD^2xARr{W{?p*A4MgNFxD1a}rfGL!-n7ZD*L6o`y$#t9J=Kp7h!y0KDmz~QnOP!P#vR60XS1B8qFv|y;XU_c>IN5?6)?V0MZMD&mx2*}0ak>Sk@J|eheT$p8+l4KZ!w4yI#KIh~5|2{5i<4k0^|Lj^L(`3)z6#p~P8#*W3hK;L_%-@(V-#6>G{!P_H-S=keoeeRY>px3v$^D9q**Dg$@xPNXUn-~TE_eI=bZu<CG1pwpZRV-^pXg2h8-J>|H~Q<cX8Wm_`Pqueys>8P%=Vm`*-#M`_19aM>ApT@XJY<)+w5fQt=P<%X}4FV{&~srHJ=%Eo43~csji*cj*Hsc+V*RD_G=;{=Hq^5r*=N$cGhJZ5p4KifgmD^*!<OIju>%DLV0}`nR_-u5h3t-CLm}6V<`?8m$_`Tg8QFw{xY)lj6~)^g+n6)!6k!-iE@z=h=7{Zrk&t6eF%y;)lmV02U12dEnAJV6bQ+M47m`3D*S4MC~RC5P!M53g9Q}>P$tn7RThN?5s@QODimhc7y|+aC^S$SQTmLv1%+jRh)MtoKt>_}rvN3944<_gdxjDiumEnrN;qKuiC8eGqC)cBlOco3oF<3GgGa(3iH8WqAc(`VY(;E%U<xBbL4eq4z%XHq(1#R;TFN4-X0y&jsLO|g9#<;0jguE7&SQm=z&e2dAPt#ak;}ZYJddgqD=dx=hdK`Ef+XaiQ_V{tmRWEd7WT~?auW@Cv3hn^lWRoL#I`uBM49lZ)TO<xxjN*-WgZZEFfV1eoVj*7Cfj_70F2)>oDEH7>S%AE`eJ$-O}{7SYArKa8!F7-+~eM9GELd7R$Wp&+ob28`0_^?NzrpRU!18@`sYSnB}oxw7ozSYI}s%^6L5eCG>aw<7(@#q5~+=zKG@pf>i5Dl&1v1mj><inT*4JOO!K?AcpDU|7>vYWZjxd;+qRnK<vsgSM8w68?JIF%?#he9`st4^bzF8__9!G2nNWv9ne1Gft7VfW)8}zAr4N0r(sY>fIck29TwG`1b7@c$sEb6h&bW4(B(6(;*2qwulW|y{%7wl@l|zU|{m(r`=<CuhSJ<-dCQZ5j5iC_2N|B@=BBV`vYCn-eWR&XvJkGVvMbgXHH*Rr#i=rk?+V`Z@b-9}*^8khiGI#k28%84BByRP*F|XJEUfU0M*El5@5U<u<b<FfOHAQD$U+kGrTNQUT-|tLT{e1Y5S7u&IW$fwPdZ&538YR(y^1uN_M6c~eKfzsX&(9MTwe#4r>L`7=_wp077i<60V)!d4F@4p>NoyyEZpv;!btUH9O-Y&OQg*s1=k?;WX;vx8Hrk}45{b%f3%GJs6ls`n+tOZ0gKiWhMI&yzcyrO|1WK7DMTK+OMqD_tccoXeaf*HQ(ug{ch}T<+dZlj@PoBaN>!d?MqHhsPQzTJX_qS}7=99CiNg7Q}iMpevTX9z5_A9ma9z~Ld{?bQr)yZ%q*O+pD>MuIYdQEdPnm1qG`&FLLoK8kB{-dq4;q$5g+u6>aah79?j8AKr*}u>UaU2cTooYX6(z|+)Ks+oLrFr};J{b@~nF@<V^G1EM%TQ~D=x>`Wx8?2T@6MU~3Z@1NDwGJ*0tO2rL=*~y2oNApBuon=K!Bj&fr1GE5J(^ri6|2mD3~Bb190F#YCuUKf)FJju|PqD0W??uArdW^5TP((fdmK<g(*_-00IM)X+boJ6o^nHoC6-vU_k>24jf1dOc4f@<zR{cKq87Ph!BY)6bTI!Y~!`=>zn^)_nu{Mcjej!!&=)hccpz>E4Su?_=oDhc;Cps?7b9<bt~s*5uJP@?AegVLirDKM8?xZcYjZ1ZBd(K_JbCkXfs3S71udc*PlvG5FnsqKQ+b!agH1^`RaGQyY$JtIlI0*h}krXi{#maKGyPjFGZCly=i=oMU>hNt6QFDYr1cc^!vL#h|BR6E$hr_pR<uQ7>Ju8E@nXXp1H`JFGFsn|2A@oBDF=S@mIBLpUoi$#1kVT)N|_A*&{DBjG<c5ficjbK__y@I@e0n49h-7Txk82Qr^|fe%0`t=bE<mHhzjmgO$oBp$r!slqr>oN<_6dp>ZY|YwKEHhpf7MT}xf;ntyUdwPm(uM3HjQby?8Z45V=uG8ZB39SX$9A);c4Ys>+R3md}h-TD(Jl}S$gJJAb+2m}wLicoAZ(^~3Q^nP5$IN5lJ2`~=ksYHLUVbr$0)o88p00%<{A5FIKY)o-Knxvi5L8eGM*$Fb%+?eXvUP~M)I?g|QEk1tNa?HJ+wxIONR~~IL7{_&G6gK<Zz9g@UPZ1lpU)spn&JCR+En;LyZ0adBG;&X&hQ>BZv+P6B)%0ziu0ou?J9dK{*VSQ7edFjeZCb&YqQ#|2mJaJ}iOu-VzR&Ic<WV&v?EB{OKp8ZAmszi&4U^~gjj{Im9C5qtb&{qwDyFm72rf}~?{lmhHkSxqncVI`AblOD&&O?uD2%ftQ~`yAXy#`4D>31bU{GeQOotB<(8Yy?It=t!SilE^aUe`ZMgOvp7NE;qNC!e9o0;qvhQfsqTV9z65f-6xIS&Oyl)%7Pgey2vFEZ{Vn&UF3I<i9!7(@zALPaS<MN7jOr=EXzGW|k9NFJbyyj3pU4;(@c!Z2|GWtdx{<4P(mYl@25F(<%8;P<DtJ#T@`ry5yCsBZQOm1xnsXh;njTm%9HG(ml67FqxV2xvm&g9JMJbxro)UlD2|)A=AkaD&=b^FgrXWJp#MS`T*_4Q-nxwsjsAjul@N^GkHvB_ijpRLjS9EzkLNsLHiVvafyF7mnRj89)8sqs8@&hGMNvE8&El5F!giC{aWKZ0!&02U+v-G_}v{(jfnSyX5>9;aYz8_vp}_oBGVJcd?lluho>Y^+w6x9U)7m8JvodV4U8ml1x(>YqGWt8z1g1oz3d|J)$GRc?l=YmsW`^*JQBOXqrsgdD>`OTWgEjVSjUi4@Z)&ZTX`u{!b>qY^J<E{g_fuslPNS9$pSU8@jHZnYhoIr7!eoB00Jmh0SB*!E|smZl|4S%hSi*QH$rvP^Gwoq(g_psKyaCRQr+%>*%{b_M)dYWvTh7f5eql5BPY%bWW4h+S0-2NVi7g`Hwtr<Eg{Z>`7dG9F<&@!wj9IQ1=`UM~1~#NH~@=6vekjM@DLQhkW+<dcT$%3^TU$ta7BdXNt*M7sScnKst7IOE0N6<~@y;oT_o_4o(C*y2&=XDXJ<yysMP=1LC2`_>QgFK1+O3k!8MiJF3X|x~<fmT1MKddMyvLv1w>Jj$%Yif5jDe{FH8P6A6R<kwBsDwvR;zbL<oIFz#GKZRT8*IBM~>aR;5xZ8{u(yI0g;9{u@sv$ITF?jK_+&Rok;(4!;|hOBrjKrHt`(ecm+32J#MvsP4amdsoJ@~=luc84SF)cogs+t+^owtP;d?drax;nb8CArDKVw$#k`I2CLA`=szbJ|1RtJ|zC^V%?u@Icqyfscli?uyx{6*N_~Z!`IXsN|~xzb}ODpZL*a0s0nG{j+mEmn=>i3lIpoy?rO`Px~j_xm#*eF77R~Rms2CJi+LKuUG*59db!BlntkdD=JL;(;jcw>#*e}@j*Z&ViC{Yqj0bzS_wx1MR_Xe_MuY6Q->%D;MLThJ{pIHs%U<Sf_J3(7{diG~zKxTcqh@$hJdCHOvu^k65)Jg+%v38`Uzq8@<E=t&2}RH}YL6=w5h>c`W8OJ%i@wUexX#JU>$*;EaD?T)eFUoUk^SM@%Whq^oC}+3r0!Y{(rA<%>aqKyYlDON&)TpyWHaF))FJXb4?Hk|-u4+P=k`c{k?~~lnwt;u#a*m`EC+E!AdChCL&A%v>#;<DRA?H*ilk8N5FN%m#{Om&#8$<?c>ZNoJXQOs%3&GUTTs8xpUuRDM1u$e5eE?o3Q!^w2@+?)n;{Fkco9OP_I5Rfd~W7u1y>`bWF@uJF_rZ@qulL4`N}UvThG(^#6<}VAdy05#?$9sNsHsbdx=BI<77ynWKc4684-vVXyGEk184$*C_T05yPu=ouQYpi)-P42X(J|m)SU7eVMB?vR+Q3_b89xKw9!+R!rUe<m}>=FfUvBHMEE!V){v59R7+_R>0?7m^wTlR+xzAyZ>m?vFSGbf=1ELeobqDKrN=ZgkN224TV%Ydj1)kkDTT_06#B7_yRX$}YuT84?&RLcb|aeKe)^fZc6nJ->@dx0FU1zmEZ;vj|B=yi5p$i>u@RGDGVlZ!=5FuXZ`9mfWMxL~zgL&FP^cN0Gh)HHn-$2;x>KP!WCBa$cz93;{8$8E5z(fizq|-be#s|k+KzCUuB4DiFbFwN1%%=JC^8z1QdAND;yg!Qtbg$`V`lzbhiO}{77?857qX0}DFs7jh&>es2*U&grqM-JDP0>A)squ*;>OInY`<l+t0Qe2s<V==Qe<c{K0{ilWGzWp(Or+~<WGg5j+Uq{EDQ%%Hq1T=kQNnA2gl<9(s+PeSeuX{OP~yl3zEje0r_w~nvZiN7_8&C+2kkJc6}6bFUJobb194Y*|HaRqTjp^I8lFf5igM?>x5eZjDv|-qI}d?q;dY+79Y!$t?c(#{)C=QPcs@b@?>U-$-x4b*u0F~@-eUN+DwMWTG9OVJZ90dPQ`zeD-?m#!I(P^a~#W4vazAid2Noms~w+-BUXNF%56EFYiHGlgreEFjR(T8G{R8h?jjgfnc6m&)>tD&Us;V)xHQpesUIP>Xt6g!#5ux%1YgkHyiSG5nv(w&U8*Du0=bCToKWxY?Na}qJKyz~DGQR@+=;ZH(>{dQYLDgrem43dV{IXeR9GN#H;FY(zTc-Agp>Yu+MN@pwAQUxqNHWZ=YOy%vxBd?3s({El94I>rgFVkyK{e2VZ7JkwMXu}N6*w&b(NBBJgPr;er;pbkt6k&<6&N&QXOssN=OrI++}Qdq66Yww)<(0>CBI6(Vw-}kHtq&Q7L+G)NwU|@?k6Gl8jKlh<op??b;MGB3+xdZB@%{Lfs0H=z)TW1l(w9jj#7{$7xQ-GDe0en%>vB*#+v5dL07cYpOHxHGLfulX0T+J#J`z9bVk<Y>*_KOb}0-JNovv{dR4Z2D{OsoXhHd!RU96eUF-ylSQT6Y;5M|8Y~os9q}6tNZ4qAveCeVjRqEMG@t=xmZFZUoc(*6_$<{B;E#QyP#cbDoVdU!4GkENH?B@n@sdp%r>0E4wU!!FcDWVR*O%E&vNd2DO$U0^<M^Y9ERrH$_p7V>KNBAtFVwm2rLR&D8o1aL_FindY-t)=RHJihIr|fnQ!g7Gf`GF%8bt>;TQ_VKMCCUBf+A=NwUTw2$Y`scxM)s_OJpZivV?awPtRu$<Kpo4l8Hh^0S68ukp>PNK%k)D0i^;11rnqM7)+7K03s|fkq{w*5Q#(+G6&96WlpF}9(S@07AO#zcutMd_`!7AnNHFBspfU>^US%A*_+FyeMb47oS(fe@dbC&u{rGi`QKV{R=9W<In*Ynqs@z1NOA(|9zKem&G0%ygotRp9KL77*1o;nPnGC}#w=A3f(S;G_g|xm6mdVR7aEN3ZL8WP=A2fE@Hic87cLw}v*~a&swo<-=OxWL$k7xU?Gu)_Ew^J1Lq=#*8;dAnYgZzje(G)9(Iui@_hY-}^!j@%b-Erii`eM}s7a{wbc&U&D*y-tL688$KmZsPlS$+ec{m&p6gjOQ<UxuT%MQe&I3*fvfD&>>0z(QA2mk;800052=XFmh!0h?3N^r5fD*aLcpZ2&V6W&xPcU2d~3&1|TpWjN7cfK-b1gPs(fbgiEi+?5%=@ujpQ?eJ<X4u9zseYR3y4g!x&-gN1M(~8!|LL@9&I61`vgxIf_PV>$0SfJP3)CO4v)ndonKsYVf5@?&!>4>po#P^jO_{6A{BqelE0Vf~)ZH-`g_F-rzNC~nbHG=+_e?CFa-&JOobP)B2HP>oUE;RqEy5}D<;~SH^+zvlShgd+T%Y?&H`_GPfY)bgi%`#C^2OwGW-lqV>tIz-0pq!_87!#xP{}U&Nv~znnCrYf&6=(EHk|$EX}77)wJ)z_`kq>zO7854=$bcP%Z=A~WTvZlo2%8Zd;V;ZKk8lWT&pb}n2BYKy3|GC)$sCSApfG<+cL72IYQIT!G!KKErR3k;lw_>i7v4(*(d01lS%w{hs~hOLl4PoYGiILY74FtRmi|S9;V0JZAB7GOuxhSm!34jY~vX{&=@lk2#zo2p|F@RQXb^jtC-~++Z1dBEZVmjAc6L<To1p3o#IRanoye4@>Um5<jcCS2#2-Upf4U{VdOu15y+J5%GgZih;m7(<G_Zb3nwT<E+u<AfOSSZcdwMLKbBBg7{RR~cR=NGtKJCd=m*j5_JCr%-2hsh>Ie#fNPUB5g<0vt`OGRVNzN2I%ggwgu|uUa89h^!Wm0~tRTc#5Hhy`+<Tn+~zBF5}3KG!OUSdIYC89Z9Ub8~yl<j@h2VgNaVltcRVhp?zdpm@xX1@I_{gtsl({0GOi163lK|Ey)t98(zNgr>Mj3kH;Wb2~?Rb$I{RL=ktEX^KPQ2<~XhGet|$rr5>M3aih2V0*C@o$i*;i{Vm<As2kT2lxp4e~nw2c!W%zxP3Mw=E%Nhk)R1&pCs7gs-@q&|L?1`YmfUgII!%p*lWkd>04tiIToX|B2V^IP;YTm$D%xnRC|3S5$dcmZpds{(sCVWSzxSh`sp7@JaHs2uAGZXZNkGy?ca^#RJt`L~z=JBlZjXqkz6dLoTbUvA|BtdSzNX!52>~M&1z?3BqeVkMEX(dK%M;_sjD&m}FK#MxGyW#eV}fx64Z?xywD6;lNSanx9!hX%EDtWMY(@hup-u3y{cU1{6~8{o3)~8!{R-r;b$ORhW*F5xbssLpTKzrLpEm0#$rgpc)9m4wn__HY>@(CAx(=$whZTo=#Lyzx7t0jnuZ78a26-<CMxU7c(4$AW2(7%Fd9VB@3^WQddgFWWHph0V!vUW#wEZ#ww2MV5FJd;h}-?i#H6|lAZae39d7#*kKEg9C^8r@VaAQFAP1cFMjX^GxZR|_wW=~+AV>uycFi~2|Z~G631a)Qb3mQfAU_^dqgWXlk2EX{71IKDVkUmkU3E;BjvF=RM<88wglaiVtZQ$kQtVczXG0)&|m0iw7u%4`#A+NXi~o<mXprAm=L{n>-#C=KN6{x8yD~~aKFruu5UCDtaE$gjg7U1!C+alC+05@{hrct2W?QhS-GsMw>|08Br_4jYGuPd|50~koivm$c%^%+>Fv?RE(?t0S6~Mt^z%!nsn)z*9cV6A=3o!CngVz-i3I--O{^U-iIoD1M-{E994lKLMw4OL4U6DfaC*x@+Tbz9SFbsYaj*DJ0fRsgU|VYDR*9jM4SF+9vD-4|G~lfyf1Muf&l4K5JxwsHI9ZLM)n$aMn55oLI9S<o5)ODKak0&S+;Td>QpbgVn!1n;26LNyVuA`CKL=Tw@MxnSEu^m=3^Lvs3&<;$CP<^bnh^wsDo)Rf4%hBl0^wji)mB#SM%g$H)-+OkiH;LxIyf9go+U>rAf^zaYgKX|-hVy5Y^DI0*AxubTvh_YfN38QN|2OU4*rb@K2uD)1IS%zg$M_zfe4s2%rWA>AdatKiE%T!K_JGi1_(s*kDZoCB83u>9AY6jPNOa*^JAH-=={aj&9HK>xY7aT!r#5Gb}8H5CX;ov;JF=uhph~}8}2d<b8RDQd0X6|kUV{z8^B97TJ-&i4v|DqrYsZ&GL?(aOQeBj0hTOMPrw`RfdkxN|JFpOaz_Ec21q3}qGu6;@|q30Js~q4)pkhBixu{N7#zA}i>evdaH`IUK)<n_8p69}SBm<F2Nl@zy0V`fF##fCFKesK=>qoOM)n>mrG<XAQ@WtHvRNp|G&?^QAP?cXM!yX@-HhrYMYPP0olqd5mGq4ul8H@%?CzB6ko1lZWY_2j2o@mAt0Ot~J-supMaV>zw|S#}o?CF=)^qFElPj022KHVtcAO~jk5*hZE9KQ2P4sAm)J-l9{Q>9)i(gjXq_Ma+<8-Sg!xcAUB?azOH65K0)A$LsDiCaEVsh1Sa(E&-7qFpF0k5<FZxbshn=LTH2<5$C-Y##a<-`4*GpmT&U65O;RnO7`glF>-n^e$#@#~k^u}a>1yp`>pF+`lVvfoTvyz|^-V>xk7|JH*{(?Q@~w=QlL3>lNFf4)ZMROzQhSOgYZHV2<+7m8TGO32|<;V6Cx>%*@jOivoSS11$ytwvfROg1QpN}yc&RKuMlz`@0O0AY!~bmWR67<9^Kcj@>9h&Zc8Dy?#>K9@`6Xa{M(1;US$+4Cf(iF@~;z%>m@KkuQjV;v8sboeZEyfQH{1Wn7|Bf_Iz43q!{ui#>#7)xNMUyM)ED?s`hrRQzNpuAs%c14pOeAml1NPEzxf%d}0Lc=Kl`QqRkasCfc*-7*!SHG7ftAPJ-!VzFbwWiUM&{W6?C@_RE+*)b$z`CqJhu;K|=EWe=-OZ}CUHqa6DIvdvi`izi*O8kpz=K*WRDDWYE=WO-si(4;X=o2UXf(YEUN(E{@3c!As#+}NxOgO_iJOGARm*!H<{gzfMv069z$C!%#I;$JSvGuPOXDlt9t|K$YZcZMHIgh4l0rLu8>ash)#oAr{(Z{y@fr}rxB1|`oSE=Y^Ds_mr=1k0!}nB!&AXW{e!NJ*kx<Degx^hXHe(=_EU{t#;cd6u|5ItO)fbXqgKqEs(^O8z<HFFT(zb4{8{zv{_(aCE>NTc9mTy6(B2rs%Br=~BZ)A?<{VX!}V)VHs;jE>oQKl|BP&XknRis%qJ<JU|qI#T5uAX%x9OhXv=YqH@^rM_@0{6(=uY}GH`w4(zJl_jzdk5IIkRlL(pDs)Wnv2Uqk}QSBpc_z*;r@bS0LE<ru&JA)egV}-?Y7?Em#b|kGkf7D^J)yl8^DlXC2&KOUx_yMg6+?1togbz49!#f=f^?i`uPVmv9HbA!m*c9s|X?^J#BDRSdMy(3Kb%I1Y9VFvj!;CkFFLa3L6)II+FYVzKy3`0^-Vleqt^CB)NjWbp#zh8nK@tfeN3!3XnyXaUQ3zP5W5LY|IJC(((S<r%cmiVY=`U7RxxJ@L4{L$0^>m?0EF>9;}Hg^Is`v((I48_<ugu8%#Y1nIY?d8&i0`#S%tZVHqTlir7QGs_KP!6`+3zFm?JYQ2(VLIg|VgfieVIv#q0H%>@w?>~($uLkI6mH6txd6M*^e%{N4@gl0Mz6-9=v9kswxBhjYzf@BJCJekjmaZ7pU+%lmm{Mbc)dPz9ICdzf>u~>j%h{DhQ8v41V7WRf^l*QhvltG;e1UsM3XfF>$cjHV%0{P5euwCa0fus>CmT}Gcl9MOB{&MQA0<_TUGpzE*om!$)5n*a5Hlh{}x!Vm|DcnrI^s0Uhv#w^w-=6)Ibq&3obK^9?Kj*EQHpQXb6bx#bMz2aMQcF#ZmznsdWFx*GbZ=B~<0$$xP0(K!U$XoXKI~GZv_aS?Vb~G*O~+GC4|M*gA71y{WuF!b2S0cfJkAoe08<0l$sqh}Cb05=w7X3I>&8yok+Q;L*$HZixzjC4;xu)+9DmRok5U8MZ)I+@yHx)uzf8B+;yw=%{X6%BN~6_ZDtXJ{)d`03_w>8hDK}~1b&}Y^P~vQhlNbt2r<0wFqhWNjVL3;)#}%?OKS<ZVdWIoX=FG_NP>3dOSnP^NT(hVLV$V+MRpL6;)A+)4V%=L(p@emfCJL)>G5wTjC{%u{EtZv$W4|hcpzAT=ln@<873i5%2>??uI*mo$sss>Jfh|X5Z746!t0HPS=LCj+3;t+)DdIX0g;>k5A*4kx(eZ#*zvC}(=waUquGu&U_k~D@d&MfWT77!CN^ccGt%kkd8O8%hHwB%l{Z&nqKjHGsSWrekD1KtLSFE@nsy~-QZ8BR==LwvP$ise>*aA^D{dk3P$|E;=d!E?09qDt6XRpvgx{H4d^^NUsuOqs1w!R3!GX!ABXL@K7Ad)Jis8KUZFohDZHaTikdrojkBj2P6!If0sa8|`uxRlk8S=}M`xSgQ5H_szyQ)0*KWva?O+y{2|I-2$38nz6q_`T02I*>$I0!oXBRb6hS^*d81C@FAN79$g|U4XN1x{3XxK+6Tj0u$<ZwKzu)@;R4#Q!&y~U=re5CLUa-Cz!$Y^S&ZIIXAF<V{!S`B#DIcQmm|FSg4ee-6fc`gZ~yqp3gUd@)c)q2p*$@SV(^HVz$qFx`%YYUB7-CM=d@RoaSR;_BScPy6?C+gxMI81GjX|Pxklc#lh?s6wV`*mY-4md`3V8L2));w_p&+pGfYzN)j_NdCAf(p>7@!ZT#fPe{H|^q1W?V1#7BFfuT`}1Ol*-#C=<#cK9;aFgw<;+Sa4G8osF!jxLG(DxhrD$-RaB1Ine@gi54oTzAsZUGb#K?z_^=2C6oVkf+>qX<S0sHqY{i*CJh2+b#q+J!9?f)Tw|O(HRvi+l@o*i_)J1e;9~zPN?g0c2e~F<bGk-j7?}ZcVxo%nL)Vo<_m>hdeeE31W-6BNb(H_#?O7!RX-G4{{K`B0N#%uOO+-h3Z{5*frD2(P)>Vre46bS7uXLR(!DCBVEGMv^y;S(#TeS}oKEa@cbZAfSK$r7I7xPZU5PWr7O|v}a>`<(l$qIENsYLCaO5Ny0*ZD)s7NFW+MOFgVC5+_F-u&cSdWef!)<uEvJQh+?+le)6Ac!tz-L)(t8BUB^RI+)<9WqKpxO@VNhZTFu-=iwKUtD+b`rS=&My%=5>`L3W?rGCTnl=R+ZAwb8iXapHSpIyVk3mCdjeHomnaCfD!+F`C<H4A2yo@aRGZ2QSH75fdO8DF>g$%wW=EJbY=NqQNb$j^T<Tmoy*mIZ0;Oe!d?8>PUpm#FW)WZ&?+I^dCh!RJk0>gJ;m7wT+hLP~aZ<$IXFlq@**I+7e`&CU4U+SekY$K@TK)!U-`Q{|vmcA#%l4Wsvb@9I?I8O1l1<7GR31^K`7;t{*MnR-bO{(5SH`5;_F7D~BcKmtm_vbTe5T9UX~#nLoN1C4)qubHF-l^s+6dWItHY0F4kHm!8&If)a!)e`?#Jm*I9mnY{aQQ}!ARy#or6PryR5=9T8}I)Io(`s-~(f^a7~YXTNm-)4#Rk6EI*bnS>K!uJF}x|aRF=qC@1}h9`SlqQHen9#U~Kj7UDyV+3G{)*iG@PhP>n*fTZR?k~ZW+DD@EIcBMCnroU-w5yAk`FDo=`3^@bRvdb-s+G|9~Z6Sb$<-u|%Cszu|^{0Y#0bwP$1R5324uiKhYYBV-pe^;}_%RoVQg<aHu#<(N<qg}g!<7v8maW!Y$y9`YF0Q1q#e0;{p;kN;wFcFEHyaUzLRC<)Vr>F|=CgC^sHM(Z(%;=JTFD5o+X@$Z1+N1F4EepKaRzq~YIAX&@zc&0K!;K?G`GOl>R1-N^%x!a>d+2gjXEqN!0-m*1($QzKN1Ls$fi)RCK4<b=FL2>$)gKMXL}4V$nZoy8C7+VeU;x!`;BuFkg#S3=8<x`8aj5}@Z_FJIxjRlLQSbQmLJTTZh;zrDAHP2%q?~<L&QSPmSKllZCL--_(YUYwbctoH@}K*0#!c7al^YKoYNxYd(xTa`}s!mCM_N)!2pQ~0rSFRTZEpVQm7@w*V5VTSo;6;!}Sf~hHl{FgqloNs}+lot#8VzG#8m>swjdX4L$O$Mx4bfv11~35VtEWlcTbyhvJR}6ST*F<|AZjs5bdli%x)y=6P&!;16rw_L~jy_<5+<i>Y2V<+h_uuPi&Il&LrmC}tseUcYs<RiZ{we=byDnMxviFDDA1Pag23)}&(30bZ;ez1K>~c5vfkS%<FiU|BHq>wN=a^ir}UPBeT~95T-1Ahkdn9xMETfmNfJoh_STR)}QSP;|~4-p)W7-ELr%+5o8>?$43DE!{AKxy@U;yVQjJgjrq3Qnj*A*Hd>2E%mf;kU`5e|Cy~nvG1B7GKTcUB%is*Z~l#z!03^$f{novUvoNr??6RLhKMKFdtFNU24m{lfc&D>Ffzi>;BJxuGl|Ex0O{5iVG)+x&TpKb>`ZB2@@*~HQw=*ev4GBIMkjh<Pk|wMtN@^wF{HR|Qz&4kdV^@^rGe3!`>-Flf?8XWq}_NdC6IRaw~YuPd^=YjWyaD{S_qj%5wfP0lF*yE*bIaXe(nxSDHY|3FWJSl(sm&IL|`+YM0%oUkkc`v0?w7l3bIyO;_uU~G~^RTvANB+cje1vCoM-U`a(6%t}6ImLU%n0-uUX+icgYh%mgQ|#T#_>CaA7ut#b7*Dz@mYT(nlV)ty2=@qgZcw76-Qd=o>9q2VKDWYW{x*aWzz8=__G>CuMpl2~Df+7tS<y($}#x5RVOcB|c!H9m$zQSiAshGQaI>N^EP_|~FEy93Bo+|%RR0g!-$cWrqHhyUQeh2Bf75*{rl27z)+v&=(7Sq;KSvIH5#Zfh?nCrd<Z5>o|H8gn5?S0LS=CnFdR&N>u-A6$K6piK(<;J%>FN<@Cen6<Q_0<A&n(|+ims`ZyqIhlhb9kwxT_?p+`25_DC&*e}*$jJ;^1MRaO=%hes2|jp}^TIei){;kq3TPs*#OY!pbJEKX5|u{tLR^th;D0?6-G$(FnBZJ9QBU`DLRV}SP#?UMU{hN+&KZ%aNgpn+nq&D0IN2+sCD1?Q%2*ddGBxWj2BC`c7?+;J0sHyz@GHm<i5!{l7INZ4Avyi6{gmF5>~imF$XJRqM=F;};d0V^!jn@9>ytE(5Xb3UiX!a8CM!?}`}k+rj=*KB-XhFj-hj->Qd>?pP3jS9okKT;$-H5|42=CJeV4MgbW&om%iYu3{B0*HHg=n@;{tTvhXtZJOu4SFET>f=Z)M-Yq_0>=;kPFo-*~72jgAEX<e;@i6qSHTpIr?^*)bXP|Iq?0t5rr<oyAx~Z==dOPv}AOsAIXtT9)6CSWlhb#08B_=GFMtey9a-9JqahDMnjbLT$snPB@iNUuhM_&^!(j&_0h*<v!EP+1D-Sqii_Cs%fwoY<0H7Z;Lz6We~hwWuOwUE+Y{);I%ro|3@^0>bf9gyQc2QX%PWq{8cp<K;-_?7-={X*qaCzvl~D{8ZHAWQHfv}`r~L<R3@XB4k@P&>_wEzP<l8z@DPOsz=UbbyR^b*S2P)>B>UOj9xpg=dLba8Zp4|$G~|L<`cyRlq-|wWS%-1~*@Oiyo7n_F{4)s~5MerNAE5GGAVsrmb94Ip;*%x$q{GR`?Vy9q8%H#UdZ;iZOJLAl>@a%zm)!4@bERXoM#n}=$qS*TdTZ+O8L`TWqJb`^siHOnp^7<B{z4XSOio`O#sYrQee7#myhR1Jag7xs@SGo)Eq|brZ9+7#u!4C`sl*KnbtOsig8gAR_i?7dBLFB-wo<x{w7YUGHLZV+MzkhI*Jh9$Xc^@`oe>GNv!JlW0gMy5orls4me5`J9za|dVI8bTjSXbska<VUIzwAM*#{aGpHS-%5)E#cHox7pPuFOE)COX;_P~_Mj0SpGaARxe9vV2GZ3|Bf2W#ZJ^vJ<>J_Km?Q#E9PL@&ip8&c5Q58r~yj$`cx365#q@*cy(bhp4DQg*=e$G15<BO47Zebe;O@Lr+eaRRb4iqmuv!%#r_>0JJFIRH89r5gigPLxhs5tEs&Sk&tTTnU=pHzQgIx@R#G`j=WEY$zzqWtYtPw`pMTNB&58ZBy=AOz;HNF1#0k`04JK06>b<g1gEfqY)ty*5{g820s4zKb(y-P9-qRvnXOM&l6e5rJLEbX7B;ROLZrRdh>z<o>5n)nVTMjuy6L|sM?MV3^#z_|JT>No8c@AQ)Rp_%Gl{1qSwzC-E+5a`@k%+TESdY|4{ttJ(VsWMW-*MLI%$@eIIsz7vXuM!U`XZvhgoq{n{YXw%R@%3c1z{zpCUGFw{q#4RUuFS%#05pz=WO#=0ukQHylE0jy*)TQq?1o_kpIu#FRs|6HBJo$+3b<z)+&>YNedoj;s8;0QNrx7pPc{e?5SM`?oR)*M7ABqwaYZNF$QQ9Y=aWL{y^x%Uj_APw54=yrZmo>B)fo;Bpx&$VJZA;d%IxW?vHavUdnFH%cKd@u}ba=hZVzbw8eB>o=}A$8I4iIWNdFqE6_rW}pZx0238Gd(+5K(YB8xKSp(@lEs!UAdbnAvh3oD1T_QF?V)U{-uNtWZyYH$+HagE=<TjO+ieDh@25TvSnshz|BFRuLoUrOU4jDVwMh*3%#v?5!tEwSYRcde@5B9bv6rE$e!NoF1V^kWu@3S&26q4fC1KBR<b$)Sn%`cYXzUyn3#;YGlOOCCZ?NDnw<!W)x=iC>z~(0P))n3<0ZP0;diM}pQ#)G%~1Ir{;+#gx2&MCc#Bmc@+?wJ*Bz^Qsw0ZH^xFC>w=YKpEN*@3NW&X)Q|?Ofd-8m**_IohP{5H6#=QhEi_T=l2Y$<98b9x|fViyfO2Gba2hG69%-pI5kY7sn%gva9-g!0Kx68gDmq9rlU;{mh>@M`4mvWq9_S!dXE-+ZHS?%aDUvAynDe1iQvl1RQLCYZMq95C!^S2tR=lsvu>gnEuv!DnVwGL{fq(r-^8i(3*P-m2eweZ?EWi-zg2A;N^u~H`<_$e&?^vQS!>C&Ty(|j%ogloo)Oy;+#uH|b;^GF0T+BrHH_!?Xtf`CMkw_cA`uJL~e132LwmJ+^yFO+k)?!hHn<!LR^Ev@z|b$~wBD$<%Xsw$G^L{FL%qMqxeJJ~hNr)Aa6dnO&=-4j5vlndo2ba3W&UUDeMZA9<{aej(0IyFYrM<ER##i(*!h0^ANsoA%f3E&kPV7`<LNTD$QpHVyrjWaIwe^1!BIl}dK#&2#7W9-3X0DHuEU^~YQPR;2)iSdIoH?{~k$WOvi3va?#qt5o<DiP43xT|$GEJ{;P(rE7Vj`Xt%IfT<lp}nS*q1agW@!F}yf^4;@6x=gp%*iXt9_+|AyJ@h3Wl&O%oZ|XB$YK^fQ?~9>OEEcoS2#YirGu`M<;{Hc+>qHa76cAcAxj52G@6OH=OJE3XgPQfSOV(gm28@h_8C4AMe^lNVHN_L17tVsL2kYf(>6}ryHENbu(b^Z%V7%)zAH;WtcnxQxfeurLMWA2BRe|N2fG9vcmlN#+PeXpwJbKK<K0k~>D8`T-J&MwmO!)SjUxKNgJgDj$&HCzq#MdvS1Z6U0Y9VIkZ!}&jQvS|`5?>R5}d`<pdGyJ^IE!Y(rV~Y8dv2dsb7I{kLie&EilF%0u11GWL8FLcBP#+z$XpH0x;Pu+n#02pBLq*Rnjv+W?w)8<d^_f1kV4#4OzkWg?cEffYdL$-v`6KupmF;6N1Uj)SZ%xQS=C3eLr@hE<tW5aj|7cSYWPv+$w$&96B1Ra-W-W5u$1$lEQ7aJt9zyI4EnLzC+czjE&?nzF{-YgHxO=yNTAC4oSu;h@=_Bx=aSGs$LYifsov=4?r^l3g;|rltzqX1KW6z`(r^Q(Dj3*sj>9&AAJ8-%had5Qzi}FIS%tyXs^j9tOO2cT{6Y=4*81Xjd<?ovKn20jp}s$DZYQQ%^mbY{FmVZ%tX;%)<HTo(eJI@`xRb$XvADOO(d5OE8#-y#g6#>nfBcK9X=(<U@lL?uj$^8EQ23HHh{#E0i2m8#{Q8ljBt)5>phv7^DUTem6WCx(f?{9&kuN}69Qqc>J{mp2Y{q$u+q|X6pPaP>JFz-oSYAVdPScaD@<o2nICH{bb&}9|GnuP$R+2B=8}H1Es(bu`F44lmL}_nv}PkzxmPO`RjsqC(&j*39JPMcShr(Yt*(OLD<xfKs*#)s<x4a4UfWxIvBs#<^eI(2NejJvN<6=kt7Qcg0@jaavikJbf?Q*5w&O&p$S)LYJvZ)iPqai*>d#5r8Ap^-h<s1lWeoaj?89RlT7~>zB8kl~MXU)yJRW}R{Ib>(DL7o7#tEq;`i1!Mfp=GPso@p+acz+WUDRSmnCbA48K=2_C=-1_<<?ROMugX*?JQ;LIwF?(QvW`<D{(F}?7mgQr~?sF%D@HC%f@g%hk&P&d3~W1>-n(}+@Wr^_5ZLAyj*1!CSi-+{SZVbA=c4wfag1IJZd-$I9{jS-xdS6bcv|XvBW9>xEd}0u%3MCiwDgI90^DxU61~ehl4oDHBcGC-E`2HU1E9w`V#DbX3cc<3+8!)#wuxF*N0Hx8Bfd_5-;;CxZtE5KOtWU1~CmQ!=I>}<HvxfU{A*$rK;<+LoGN%OjP=Ileg?ve)5i5(XA@uVra;o|0W8ZTn&7^2(^k2DH0@%ZjFK2;^}r9ZZRuDih;4DgU%;Faq-aKgdu24OF7<$?kuYqn6}7SNWYXIMjaX>^AW~}H5x`6)EHP67WvVlQAJPL#CW73dfb~LABe^W8a;yXB0vV@!Bijy<)v>i^OrK_Vc!2Lq3yo2A{=#E&8ccE$rE3Ww}4Q~$6xWPH`TYSPPZw=SUo3x3TzI`NU%N%FCUEU9R%VwYKcAggb6Y(PtETr9!ETjeZ_4aD#F{s<Kuxh!r#7=TgoUJ%clox$(~Hb1B+#iLQY<Zgf`3xvb$y<wR2c2lCG@PtdmS_01_=<5i687jAnb`p1#H6GsMHgz&<#519*h}WX%p8yh#9c{V-#a1(Xks=Y~dBwzo2?3zdb?i`d$XQ4kLE^SQs~5W;(lGt4=E^qBW0Xh!$_Ea^pa^X}5hwamsKrQxFUG<oV=#j}03AdGFicAakMtDI(Kcd&j)2OK_^qe+Z}M_s9RQekq)qXq*bz0%s9H1ogV_<?@}<dz3{-l7pHmxE>NacMhgoH5cV)5}mz(tNnH!6AgjAflOGH~-Lj8WOOo#jE?QoSdvR)*=83Ui>0SvNA+!M6o7Q^a{7Bv6gp+&D*mrN4BZ=D=-YG`7ST}4w~2MKr@UhEI+V+dJ2weVJbM0kEpuUIIYDzQE<a6H9(dX`8xNUz|2~^dsYi!gQKbJEb0;X5+^H~9O9mu5-?r*&c9T?A}drZkIpX~-EuhH55IOfwJ8Mu+}{#HYCt24B1#P0<Wu$6yu9vkFn>A*79v^NSYC$x*eEU569s+%*kcou%@EwF15Nt5h*9uNFxIY|2mq3hQ=$t|mtfPcv7?=}1}=!$(PYYN!1sPp?Oo8KK0lC&Dw}ljWHGC7a@{7~&G@dxC#IN}gRzv!vRTY(0N`)FW)>FO<(kUpeO7+v`>sVBF0aQ{UXMka1}!23U4pM;=mN)VDLHt3A|cdJq$tjD<8HMr8nLHE)_V;EtOB-_I009P4^4KB4Vb7q!q>#1EebW*5DbU-2Beqhjeyzrt;iB`?MYTTvhQ=f+t|De9I|k{vKe`(>0(Ss#>3Q&G$9w>*Ei84CnKtkQozOlt%cN(?y~D)8PN^=^x`0KXyL*@m0-xzY3#qR`e5Z&dQ&v+&vbH#%yLt|(L~10va<veOcveeRr<wr7E&$?&A`~x(vh&l6Of?_x1<lDMN(toml|$R-%df7L>ew0Hd5{bk!9V=mC$mI2qos(K)12?Y74eu#0Ky3k1!gkw)Bj{R3z_}J~75~j+F^I&zU_bl04{DCWpT_IH<C4+_ZTvi#uwm9u{5s1=dE3xyrfM7lUIe$fnGh(RWWQ+;k|VzzHjKM2)8e=t4L(A8~3V5je!wPe1T~q4FPj0JN$>%e=q}0mHU9laHsYe?xfE;F}|cu2VgGa9#6n@Bn>&rGWVE4yj=&L0X=zDBT`C!Vv2&Kve;r#4Q!-YABj;3D6_ThvIJ>Wo0Wm6OLN}#yW7Eux$!v{+H7jOTG)J(rqaSAgJACKERqsy?ul~X+&O5bKdF|!HYo%Tt#QW;e(Gc`gV)th<sY^QJ&K^!^QVbeS|%TA}Bu#P$T6)u^UVi`KIV+dh~W&BSQ|26FQmr7l{SjKJ1*I7@g6XhyD_j{fk$z?x)^cF$&DK-%~XPl5ek)OKDW@a61&3(|r}N<4b-T0^I77931;}={($fqS%Y9b|oq8E^geT*|Hx@t}@BF(SnBQq4*z@*x%lpqe3ODmV-+@ZclPrSFg9lgBlBFw=_LE0~{A=rnaPvzG>$@h4QOT6L5tjqtCnwMD)=V{Bar1ZAS8U!8FHVsidO%*s{smkfs3ut(XVICV6#K&?*w#l+#_1qH9o$p*WL~XH^WhYI1wQKqzCt9IJp2cBGhDas$3jUh!X@x)2`5N59$*PEeSVg03KtXbmJaj(#uVX4sD4(5Op4gggesL{2@R^L_<ZY91=A?rj#|b(uy6?;rkhIAunIq7=`VAwOl2xTDm;n==`OHb0#o`}=u3#CWzaWA>aZTeK{PA=vVo>08W5vZW2QL6$<HmoSO)OzDn5k9@GF0}r6V<^TRah(kM975irallh0@y-}Mz1qaY!pvl;kFy=t=Oqq=Vn;K2Wsm&<3z!BcTyi4lzL4qaYXNWlkua9wv<5@RbWA801U=;>u-X~(9D*ULu)uwp`4(!tT_q`Z)4OumcB4ua1g3%H2Oje-0+^+;R5qLlj3J+$ZeR3H-O?UK%%2ID$TJgOYfN!!8Zz5kSp^1vR9k)+po-q;R3099HZ0C!S=;rf6mNET9K1-AWBz>r^Q2+&#NiIHTT%Lz^15rIFWK(N`<A<x7eLt!q$z7?V76wMxH!T6+WnQVSb81u1y~mnPmuKu{n8O-4N;3s*&*eFxblg3zSu&Adcaa$$Lf&$_14V(#+*`j%={HYaG>-NFp5+}E5VQOO%iw>uK+XK4hBL^73PeGJq3Q&xBUi2xv&Dfa2Mu>Xl3pS*khnp*ZihiU?o(k&w-;#VlV}ephiWh0eNY8DeOrSuglR0?3wG}gJ(XH5vO%<T2=%eD1+i;Wt#US`u8L()9`SpV0X-PI73t4F3zi%O^8@XnY#1DA4tjY0V4+<(SuI2huCOV8&J~@@Ss#;4X+ph1E=<IR#<KEXa#Rb$XO%txHK6Cn2aS%JHl@%-n_oZu8avGTzBX$qHEVDrQBr!qPvCr(U;qgF{%K%2@2}>?cqUkou+#^uPtd;P$q%<x@?K@N)bKvpn7)S30l$g)K~>lblBOvZJfDZ=VE|ztE?CpYpR2@%m`=5rDg;aB^0Ok&zbZ+hYCw)MS0A7HDC3<9N2-BG#rt<v=b7w%kPFx5jqpD@N&&q2^vd2)e%7yi;E*enC}BzmoZWhLa{5umO~*lQ7Q7iyjBlPVdfZF%e&|c1>5>8UA}-pHS93fvp%LwNOnVR<28(WslU?RL$+b6ibZCVr?i)e?K@#+?90LYkf@8$((uSr8at%!oi!Ma8PPy;PVaDQzJ(5pYg=$+Ef0v8t`MQC>_hfqI<l|G?HJmSVoP239CX_FDtNn+*xf7j!Vj4YKJ?HU@YuVi?@+XR1Kx#zBqn@vZpjR4v?^Vu-iqrvnN%`R-l002%qEAm}A~OF40E!$$0oGB0Q&=ENldJ_ce%$kl(*`a_WUJPUC^Aa7B%w>5Dxhlnl|)Y;TS)P#Ge&D=<ztTsasbeNNy=s<75$twfs>)|?4Cvog-W%CF(UZy1zZBi9Lf*_`~QgFMp@4#QYm;{)*9p#XIq0k&&zWE!*y^pu0Z#$kuO=0IFQV2ogDqjN*Wqa%M^YS5^O-C_&hk_>&A{{aAgOSB@$*s<(5E3Zr6KNAI(80hiZaQhUrv;$CWfwKPm-JF$vMI0_)A`t2GC7{^kKlPFjR9j&s{eWH!Q(xWN+{CQudsmcdXZEN$>4f7N1qlP;GEs=y!MCV;6z_U}_uEEko~2>aD;<Ir|6;-U=@F?ir{JR_8Liw7+`_3CY~@hNr3JlEmv@Mv)toO|%?1Y%yqqVhS~Q!j>#XNc)7(Z7Q?;#&v@^&8A4T4sGhMAmvJZ-;4eYBO`8zjxfkh_~E&U4#c^=@XKiH3#mgmlaj)@Pl`mAJM5CcKxEjeBX6;kRf1M^wX9WiFRIQKgVC{KEz@~-+0ao5sUYNhpZ_n(~t%n_Ni%tLcVl%ScEGMx%Rx5D8q}LcOwV|wY=4iY3M+-s{?uQC5d+*yvmf(3L@~ioRwbm1zn}>4A7b(8Idj^C^UfTc6<!SsxqWz2Z$`qY^#j;lQBEf!!tNM5^WVsPxg0y7S|Z#eFgRXNsiAymS+n|CnKHydMi%39c>2FGA#!Mg7EsK(^TfN>T#9uB}TNyD@ATY(N!6&1?GGK(Z}^JV^dbOY*S>lOSzc6R@&aeoRE?=CnO#bCfJzd{XPTj1dfe_=|%WmFz_)6qlV+^jT`+Mr~lJFEco-_u1X3I8*T?BI(X_nIQ9a9@dQ|S$3y#%TKQ`SWThe*iBI%Es8~T9>s#_{z0EzTb~+q^WYf96wLUue7Gh*Qh9~8rG}N$P!Wrd;da*7U)@rM~_zA%!X)77$!ZhQJX;6bOA+4YA_WzhTu4bl&yEx|YjR5$OEd)ov#<TLVY=m6!+^4M-jkium2jI6tEk0VwGoxWZ`v}v6pkOv{4dMfJSoqH|%76K8obL)qjR}ypgB9sNK^#LH%yN9D?)D-G0+Jy|ibtT!cBQ@?x2>Ct>bG~UTsXR2HE{fB^Mso!r2^YUZ=p>o7PWxulX0Vbe3_K~9_9Z0z7RSEzETooQZG&)8L?btAkslMKKLe-f42xntibQ_7By%1bV5$xueN4KT*Qoc+jw}wMtpla>}HO;*^jHdpII=M%Y-v#op-FP+#t-&BSut(ajHJV6Za$_Hmgl){ekZ(Vj*H697GR*S9aZuq{3!3w1770JxD@!x@{+O%i6C5eqOSlH9OKWZg1q_Zn;|GWq=Xkg@!DjKpw?3Zt<NtBCk#bj;0vJT;&nsW~y}5>gcpSe7O|@O~{#a%N55!1>Eu?Cxo=;+v@D6w@1L!JA^J)9m%+mj2fu65fulAp5X-71>-mtRK6^?neQkyo}f{o6$D_+_EF@xC*;Yk%adGcap*{^!HuB=L8y!-hB5$FNhP(7JVpq14AoI-0WV~N2_`m()R$II$;>=TZ35MS6g=FCk=h0#S3*t})gLZHN<f0Q9bnEq%xUl7Qt!@#<8iC=3`Oz}`%e)B?m`^HD=cjxd4MNR4KNOjmf2?>t6B+dLpxuS_ROCI7KcrF0F|^VV=*{Z?Hm(o*|PTV=1U#Oylk<@R1u_zT`GQ;=>Jz-B~-y>`iG*J*z&jAL8<!MCyof0#1Llo=%++x6_!aQ;ee~U>5yNd#VRyQd_Aj>(2r!!rEBeAvn~*BCIZj7+Fh@liUWZCLr8G4fqjd8Oww2sihM02#1F9mqv4UFRLB;;5?VQlgQO*mk`vss8L>{&)OG*3=~n7iKr-NLl7sqr2M(L0W~?StOu>ulXXeF=cp2R4IiLzma}`K26w~O$n)ZR9X)vm8jwkI?9WUGzSZs%I5)SM3JjN>*#AWhcI@F-`OKR^Gsdj|K>1L4?y9YDLSWwH8I}c|{tV8jYjbm=frhBz4`xlrhzds-t7i%_(isHy^Io3;?06y==GB#rhxiJn57q7tjZth}{AMSCL;JT0?5@{%{Z^0smEJpGqD#QTJ`VfPNR6HIzgKbp^@gW1D!3qsOE|=pi0R13vC(CqbZQB@N>X8ETg~89UwhIrE{cta)rm-lCxDbqZ8%Kin+sg=AuiSm<EAbKkhc0u7`t%Xb<9ymBFb(DOZg6Rg#Vt8v7*{2f41?4oWJ-l82|g5D%#zq~9NMu%j2DeZWV8y7CaAKm-IC4`oK79P)H||noWr;5xI|tK#Ju6z#NT0tL#p$Dwj4Y;=853V)zbYy1OpRk*~kA4sBE+{kVM@Q+ww2we;X~mhwFJHgxI&L4}D`A-YQW24@;~Xsyh8Zwbqw~>+UpI8@m4EdGFv?D6g^|ZZ*pSDXI?&LN2(tXSNXMXfzagcDn*D@mhN*G0A^a-$a5>^7i|bdSv}Vu=#c6lWC0L(+Ppjiu}YeLJ5*UAe)pvWr}7FMgB=>&LM=A1H24gMb%Iso%Q^n>!+t-Yb@i0q5@*)$Ch~A@9Pid$C=Ji;U3)PW%X*S^7t_+G*H8kmi0}T!pTe}Bpy8#t05eH^vxwQ?Btw|AX3Ivb|f!>nY7(*ISX*mDuYn}t6*m5q}p-PvLN9VY3il*pazO)1N^V{{~8=tkceW5=Q|m}t3J8t;ZqJY#5(fp79o(Gm#G?0yb?N#u6-w6-K~7mfhVIc@#+2F@#~2=#MLq}HhwkNH_e+1t9Yxd>Z5Thi2joLt-=DxS_7n>xTejvc<;DU16tMz_V84HSSK5{z3s&_o$AeM-HCKjShM9BAjs=|c`uyKDOYWUQRwbs*-m?~Sw7Tb;+FI*64jeTEy_?VwZyQ#`yu7hc$_!sH>w;UY-L)h>p+i$#<>C+IO2$z4YVp_=t72#+3KVbp#Huqz}oo&?9MstXCL`b>ygUYn*i~o1qJ}?W$du6qj7Vtq4Svn_OXUN)xE>~GZ+pE(^`?ijSqB0t;m58y$6i+oLixc9veGAi&Mn=k>AI|@082d&{_j7AEqceRN9&`?tB?fTT^kw885WXoM$b5MQ`VTPsT!;ox5F97c~DrX?zrj>SX5;e4ejSgZ9m&ec<hM*{T^~Mz{SI(rNfiu&r}A-<7(x)yPO##(u}CA=7|d13DjFC!LUfX6HXlQWj#Udvirb;KO9(HON}74J@AOQ##>g4qhp2BH<CF83}!vn8O4T7>Y&@qZCYWaj^%T?%K~==r+zR^FE~&2$%f9Z@0y<H2@Y1{1S-Pwn7G+;BfssnvrA7ykbT`B+)KRU{xCU@+R3_V9ff=wIeN(znG0iFw-SX3?s}11e{lLZ`*bUNkC!!hmPYovnp6zzZ(=4b<Bj`<Y3TaRI3;j2h5tDORti4u4j@Q!Z%yhGDsF^0x~LT>WCOSZ0Kl%ge|d2DT1t7ToK_+Vq3raPV8s7engw${FKliN`pg0WM=<O>e95ul+AV#K@Yv1T6sdDI{N8<8zn--wTuS5dw6-Xa6VC=XZCJg*l}!P$C7d$(A9Pg(fCS$0^>)`CkZnv(Y87xHvhHA2y1-}xRazGNqQHN;M$BfBz8w2V((eAtA$(PNPPXHdFSPHO7=~KE-2ChYO~R^mg#r<JextKp{AOk32pb`fM55=*&^FFwMHu&{UuP7JwU&JzPt(+0k(+mUz}(1BGKfwBIt?vm|-*$#1d$-b$DHOWBs{OKzGizrjY0}qv^u{7z6MSEUY@}Hs}6U7_A)ymo`#H5?Ptm{9DqWX7px2R84wuwkSY(GNls7jucl1YSQ8*rU4KJN7R%-*wts2PeO?a9x-vqGxINXBU!TOiBd9Pm*99Psd);8Hh6Yri0ToXWOsMIQ;4}>`r!l)-Xu*4JlrA5(Wh`yF+b6teHrMTNr<Zz&M%f@%h8o~4NgnSgCCzEFkps8GB(9cY(+3OwuOFrRPz=oe4jssQ9vm8q|+xN|CKkmSZQ-BAp|Z2=gO<z8BFpb2FVqs-at#U?iF;rac!R$0hG5Z(g%Gy%~I$tOR-xwV7^!9OC6_MS2&c^g?&RbhJ9;Q;P(@kaH&a$4(iq}uEePrr#I?M6C8;sz6QUMXwM=<R~CxslsB7}Rz6&DT}3LYcwEO6!?ghaAvSG;f(`)>wwbb;$_)^aZJ;nMh<>kvwZ5?v&if32o^b$vuG*Jq1`pR-5OFIL58Eqo=AjcaGr2xOF=bS)NPFf9`#*f$|H0h<MU;;oZ2sK-V_5+tTqgBz3Oj)6puqH+K;Kk7+Z~?iVqm<V6_BB7fYzS~**#DvoB#973pYWPz^l~9jMk|bpb`q1n}0zHwG!T5D7%X8#N;!1x)q<mMpBY0M}E)3?vH)(E3Np^)p1RhKwy(Q67IG`+1s@JkPu9$gSP`Km!b4zz%6G(k*a_|Rr5$KI1b&DV3J&C%$+lO-3uX)_bhvMb@wk50p<_FyhGx4dQt>(<Y={9Ef<zPHcUE^+1!cCGABcF*ga%f*_<p_Rxmdq?f7~HStmRKw?~i3YZMXbzJ!DBGp<I8>3me&><<gD^1ee3?mISRN4D;*E%E8NKEbmT;Jm@9CV@w~f`x?BY0Q=eb=EpsJ#P%9V&tZpSqC+Bv@6+$b@!LNP8^D+X9=KO{BD&qfA%0v^*~PSknp~SRjDY9L@Ucr0Q^9yzPtJj1Q9#}4W<!=_7TG_sLZrFC~(PrzY9Vjf&|41e{DDhjW|P<=h``B;`3}ZbIB%!B@}K-RDy`u478KcRu4j|%4|1=I<w%c(<;x{8HjkXI++DSY#n8m{lddSq_)j|o2|wu+1eU0LU53r;82mHmUK_Xt%OWD82oHRI4O*~e4dQ3ilwqzf^lBB@4D2T*rlMwt2xIlR~$`p+{b!?;1v}WL{NqQsX#RlO1%H|3nY579ceCl8GoqwnGuCDLtj!4eylbx<zYmS*RRAbIS!qrBUi>rOatrq;B4Hx{J=>qzO&-MV*k)SQcQZW3xE%(#y*hX{5D(BC9IIG2r%L2#&tmcu`ofR1BEV!d7s#533nJ&ZKEE14sSnsPqR+>Ww4)|{?SEBECq@OI;G89Mliv8Z|b<UyD`F8!ekrI^Y5c8wuTzHUOTBOKL;Q-dkgrIsNB{IX2UpyEG)b)Mg+9245)Ka&1;;3`2S4$I*FRNhu_4AYJAkoq!-Yo?oEc?JrL*r^c$dSBbJt5v(BM7^#~lyPnbxeZeX(@wRu3FfVOHaod+C;E1FtTKs1v5UttVVUx81w73bkDunrIWBXFHJ#G|h{Xh?`KT{oPygXIV45?^T0fed7>MH`Lp2sopSna^W$zl@->!ob-qu`e30W&td#;TrMJg~fyEuZ3OqU4I~b|2SSVyvGfcqVxF~JKG$Ww*5r}=S06Ixs#0r8GFQ-gc%)N6uZf=a&}AXM&$2d1Hx{MW(kIuUll+KAD+Xd2U>xv^ni1SA@KJsZ0Wq|6E5PLZ||k0j#0)quYi8paG+EK5G^^@%=AXiU6_I~DJRM_rO5gLBq2(9K<k={_;L8<pKu;`0c=R$PH)$^7HxP)hcp6LhQ_odS7pLEj?JTSqU0PNab4Gpq<+rBlMsVf%hY-r6>cf3vWjt?_}VjqX{IRHlC&lyTkZS)LTS?R1D{4)){Z{}0t5mp>EC>9#}{@TC6;=FhP54f^%Z2rx{m|cNb$hV%YamMW6uJCpOc-K2>Cx`g47;dOrzen6CuUI*UF!ki6<etO;DATN`j%S&b|Uk1!kQGb@jw}Y4b=ms(-LG*ki_|lwcEc^l@m*q|_;D-&{!w3R1H4(>uwm51C_9)Jb*ua`Ep?E*_qQhI&G)r<QR{oOa+Gt3bIt9tn2`l?A82<;TOwrm$@^!8k8ZrS~ML-HKARg96MQqL1UCx02OCaF8D5wqOD-OiB8a1Ie`r`KRHH+qM@MUG1uEZ!YPEPOXP?m^P%_o6vR7rDKAwdmR4sx`Y0zzxR?fkQMa*3!S~~<&GGF6^khax{rAvxs;CUM6QzVP*5^B@p}JECb9)<{}LDYF3Re`!<vyU5fEcDycPYE7BIPd|3vcoBK6!uMo=@L+zW`J<6k~f=4H4(QDfwFLX2FpbgMV41vu7k(pW}vu{gJcR(=4NJyomVOS7!xC4^>ofF&YKL33Sm@|6qa<$j^*h{5k+J{}y8{rA63EKbMYh2iN-O$<QjAb8Hl#hv|G@*$S04#*SU*7{<Fh3%d%oiM^!NNm_;H~DR(1Y06~`|fD69{o<|(_RcE>Oyu8HM^jw(N)dt{}w`lO_)%*py?%&F@HpjXv0fGJ++P7kheGt=AwDJ272J+H^gBk=|0e~E)ZF9_)>U9|6#ExR7*OaH8fJmnhk#x4mP4O9N0=wx&HL-$C<bDOt%xEK@&+JSa%^@J6^_rQ~CiNHbajt<OMkfq(X<FtVTLGGHgWzD9aUq%G&qJ3U#6rp>GNi+aH?}8<~d5FPOue&mfT|LjxvQbo%{y@jQS!t}oq!d>=8CA2DUA*Ia}iw$1@c`XRP+t-k0sd-UyirX!MG8C$8A_##oygng(Kb~EPELCp&ZWj?icM5i2!xc#vdjbCx~LPDA~1kJ6Rdsn7Wz~kr(P8ERgi@U@C%r33;ca2HL*<WE9$;D{b*jLiAGzjYFgdf@tjZZUVCb3+?{?#k%*X$BW3`CK$H*7?u!}P>LTyQm&N>rbyhc~w&$80_$H;Y*g5Lw}7v#WF{{PlaVI!Y8sbB9#o)lI@|=-koNd_KsELl@SdM;!!?ak<X~&q0_v*dec9Bxa>|l7WyZYlyQHS(L#apf8e=-7-{In2}$eF4|VvYzWg-1fYeCN-NC5g+W*zJ_8`=xuU8f_5@u3AA;7UZs7`knqp><ott{-xLT(FQIZCAyzi%)0=i5?KORY>SJM30;<vfPd0m+@B?z_H<2V8`+5BtQs=v|{rPBhnnrsAtT$wUUey3d)CBH|Y7gESt`6^;!q>)dEj<)AwM#LnA80yUy@b*%;cxc;%-pQo+ifpjAr6Son@zAGbROgfeJ4g>SP!uF6f@!Q3B+WH{Lx77XzIUz!U3O_);NDL43^IVC2o?6oP(wXd-jikafXS;D=ict=-VPNZ?Y^aub0h2_8v4ERzU(6NcYTV4g5Je`9W?R_b>SeBVjxh@HX5G5{<lj=0$do?0ZPz=<YE#vSLs&~q)?BXRxbt}Vh-SA=r?F~r~wwCRz`$!p1%GYcopf`xTul}df?K@iF4!IqwjiNa-xVe2$!p0B3ar5M(;5n(6MHm48&6gr-cdf#;lJ?JcL<_s*J+f5w<`1yqy7H?<&q4!j?be1eyNF9d#XtE6cYCK=7q=J&u|F8_Dv;E1&6Fa=<ZK$_tkTx%1g$BrrQgt~?OJr+1+GT~!i$@i2S#aLDh_x(32wm|3jjBR=Sc<}m2_+~G2!0o55($U)Q*^ktAH<DCu2RPIB&tPUK}100|<+<&KN@+t)G>ZOF`<&76+h+TRgs3HFQ-v}17!o%oCk{Si{zir-Ni&am})~=3WDBTR$vZD#Eqj@>zVR5r`GdHMoqY%cV@@S>2ZGI4QNzbNm45;fUh%mJY3-St%k=cx`bWc<35kF|qR2qS;p#z!tK{qgEmYRV9qWHnPFkYxW|2|sD`)%$>CLq*nj!&jUgAX(kTfcOPUU(>iHXw7OX{NVIZHcy9omvLyhMs~@*w|Xy&~oCK+#I88-=Megq&#046jH-n?r~PzH=OXfk)iK|?o`tk#8+Xi2pYxc3;04ODs71hl8*FYsobEw<1lHKDY_KBUI&J!U{U&Ll{&(q`9$^752fno(~)88X-)bv9YnIjS6Fh%bV4zSLkbsju_)*;>0ES2OzG~sfdvdCM3|o8)82I2Y$xRdg;^@i0RsTa4m7RJm17P@w$Z8;GT0?0ZK{26&cpoA6P|O%(lSNbxK4e>Y(pcStz~}XnIhe)RlILK_hPr5jCi5_50&Ow#PU4uSCfZMH~qca5#-JqQjD5LCKoYxg}v5_G0YZ<fQ;=1IaB{fmMyN9v8BriO|@Im=I%1wR73O*^e<dyakq|(5ULI}g8<S_;P-!=Mro~PGN5mi8Spg^=L{(e!iI>6ySSHBYl%yAnMafQAA_<(V4{<;vHInM^s3VS?clR3BT2vnm!tJ4kY-?_^G5IxMJsj?R3W>ZX<JcvTgUUwPMWV#+?0)Cs6q0Qjg^hPaWAE#kkYfyLA3!9R6#C|)$Sd-j?^fZ;F$aHxE{+O&PBUuT9ki%Pyd5!+!%WrbO9<-pexBm&YAwcCTY!Gc~NpL)>$EjjI~30BoQNs3bEjT0%k*n759bqnpUa%tkW#Ds(6S`a5u(d!xp50fd)h1QY+xJWbd2)(?;a2$xur&MA_*lZ3(%k6DkX7P*pVlN6on8&GcAwc3hIM#dDKOQ3XVfxI0YlK3=qR;r}PS(0CO!4-vPZTP0^rFZ&`-g*s}7$j>(}5QWdzur|JuX$hfFDcUPeVsr;p8D`#|C}BdnQvh{V=A4M_d**?g2dhEbE}y6)kHRlgSpewK78wf=ZqzOs7F}@A6$LT#<8^9ZrnMJ0Ebd)AIx9$itJ%Y!$Wzk^vDlfcevSb^p>TgAd-!xz6_CCfiV?u|WOGZzA0U{oPLGXF`_{s3${)VsOVu?eMpBek68kai2zt(GUKuKh14;XtQgqztA2KKs8T}1n1N=^<*Rv7z>L69-&05m$QR7}J4xv6FXf{knme+sTeT<X2zbXFl{6p0MQs*_OO;OFu3cJz$B8!X2Vfa2=slypYCWid1L_*Fo(538^PjzNChE$P`VjURbqd1Z!BsNb#MZlM><10vw-513}SRjUyTt(MdBh#fSG8NX%N#=L^+{<4NCbpM8ElR{GLf~(IG$<Uq=A}|=ns~1H<%Pwi&EHnB49dTFU1AV{z#x@wWjnlEB=UKVv6KGR%+2w(@@$p|%CMBYyn1MjG(%5dEi4erq+)LJ?l^fGt?k>&M1Q}ujK8)+diM~Ss7|haL8k)8VLi6=Jv`(XSbZZF57e;yQBcE!0wo^S5B^&s*>#J`!kR%=rR6<#>7!oQhRQwK!Elcm9D{YCg}~Lh)xUBh#}`F|0LTppx4XasEpA?D$fUKnrU=6M8i-B9Q$_MosYm&<`vof{1pbp&MmNZ&m+EBXs4ux!w>UM*c2iGKfI}ab%<mAd<jLn=IH=qKId8$WX-?0n;PbmU5eAW5XG?0>GsxLLm3+LnCfCCVBd3I|&U(<Ku3_Heh`2ob7FBLr_fPQUAwvgbmRIMCeURN|_u^6lpmPoV<|R*1gmdclhIZzusPf3Psuo3WtyUY}p=TkkwPzab8H9IFHlwe^-g!vr*Tn{a3+i_oX@jONalZdjtS5uQs7)F8hjB=IkC|kCjhsWc5z*8>OFIs?T?)F!5P!gB&GRJw-b>61q4!n8ZQm<iA4V^QQ$8Ez@gPEGgVZpw?g%;|kO22a<+`DMA*%t2{}T6-EuNt+oBQ5o4<dix0tuT;5O#A~SeL_KGygFw3(hd78x`RL`8~g2xJNxGq_S#}|JCYWw|PLNt03Xi^>OF&B!1k5?Qp}r!Ub^%=+r)b9p`7Iw!uIf1fjRxo2?yJgeD9l<@HjU%#<JG@6;7FU%2XBG1}Q>sWbCW-;-sRsSM{?${LC3gh;^t!$~$=nxVjAu(Xeczdekxdy8oJ7?pRyPqhBYhio?f`9KJuIVdAG5|Pt6ephkArt(hm^mu7%@%<GyAwJ4~ZnIDp|C53{Dd4%>K&-smXtWwU{8H8n6>i4=U>6f-%9eZ4X({(j{mKa3pF-vGD2?6y16ad=r+RgH(g;P-AJ;qjJFookQv-$~SmvYoWiMXC$i4B|N+M;uw3(|^uXi^}BjZPd0}aJlQZi`x7rRyT`c_|+>3C}FODV_Z&Xbeb7)^REqOVJBoev?+siAL(xvSWR$+ZasoDx9tCQil@sU>1K$ayd~Ib2B+u|#XTS7hW@N(`=-B5uCm@7w?-FzI=wY9CRqPeHnEj*Ml&#mBKH$;Y=iXet4%#?@oc(koA7!Bu?3`XJd7U`}tm-<&!poyHzKCi%$H_0@-j6nNYuzwwY40gR*~0-^~b;Z6#DP<&gz6A59@aL{nYGVGny8gqkQ*oVNQG16qli?~T5T2`G>B64>%edNjS>X~#z(M+>i)(4xtNGj@+TZQ+LRiP8C(c=`n$5b+vqP>Z&USb9*-;0pds+v%ZRPmxC-2>!)`tejFL1C`=6BK0B3K`zmbX0eC$87W(#TgAnomgHnTO#XV#TBV5WYA;k)A3$R3aOXVIi1U=JuzUKjg=CzRwd>{HnvGatf;(lhgf(Ir&42gFry374AQIDic&QAfj^~%TV!!HeeB3PNXQ;aI3#~TmyTHBL!fQ+R^aGEw}XU&JI0vXzsl_nj5P9^N<fB}4{cOa2D;nG7vI$ZN*S9%;AWXB$ezpSO}2bqn=E(_L}_U9S|f(gWj{TaggIeFv@}|nxe`o7^rb`0+dI9bqC)~1bh@q4n{Wx$z#qO9Ef$ul*V=_3ewR$c*9l=e=Bwmwv{*X8<O_Kd5od1loqR{VD>rMQcD?}T><bXKU%*v2#DM)WW1q^RzWOi?>E1goiVvPRTL2nNKj=sd^aWgSNw-b(Re?$?M4)s21;plEp&L7cqXZ%YT*>GQ{7Le?mOyY<>Uyl|OK!7ZhH_0vMi<@~K}1y=b%wepe<LdM31GnpnKYaC--yZOUy(vBc$@}FqU+GxUQ4<@>tG(&a5l&S+XbW-nljvy7bh}G_gWm&G@0cCrx|qtF0mEaPAJ_gV8dr7mbNOC%Fq03R);Dobznm)Qt^`rnbbb_1n*MPCRY3Y*X^l&Dd#eZ&`!fp;N2w0E7<hfR{I^#(Ag9xD()gUSW?`-(&qX<%r0+iLgflW2Z=d?$=r-LIuzxLztO@OU!`9o1Ak(BI48KqkJF0=C%^L4II!3tn52J1N}tk^xBu$C8>#LQ%P|^eoXaYG!mIab^p^MBQSIo^pFdb^=r&AEljq7bz7e7lr?t4bjfgUVY-$T5p_&oqh0=vM&4`&DJW2kKV&Z9q^6ut~8H|;HN2-~inDv`&$|L!7#(?I$1i0vmB^51=^J^NIHgEsl(;4T8qUtLMA9R`k*lpW0Yr^cgSNDGrIurm<in6S&Sx!S~JOG2fx=*K}Gjif=o-Zz{^%4;X$RC_g0xLW%?}^x}H#3Gbxa)w;g+*=-OF+~A^+PBArZ)w^$Xy8FPBj@2fQzDN9Hm85OZ)B$?~;>rBG+XxPRJmG-0oFm(3$=3tzor0O$zEqut+Y`%UQwcCe7_n;9)d`Fa;<!X_@Ti+)Z90tDGT<*a%suQE%g~#FGK4fT52>no}ERnkwo*K+NJ;Vk=po#Bb7)2y^F?;Qm>J<(59Te=P;d;L4Y<0Rv2<!4o}tk-Z&4qd+$v%<Qlw_(rq)>?VytRSc*h*B#4A!!^@&19wuqeK%~+(J0_e65iR7el{s-di;spY8YzCdo6^?*0~`6iCJlJpi2f<Rb~SfiieGQsEH0Yl0LKlR(_$=47gVKq42014s)oW7L}r6J&KgK4``hEH3|)3C2@}~ZVDvCD0mB*(hwQZj`J7Va2?AL`J4J%BLzUhk{#gtN*H?53Z!!{WWdO)(YBz=b-lpXytH28h2F!hBp{_cuKZ{7qJdJ|0@23XlMH6h1?(d0vG*KMwDhEMaJqY>+(k6H!v9Krckc=jdm~&C%!n@7v0V;7Ul{I`JY#i$n|ZTPCP*^CJI+DzqfM0k8Qp;<{5;o=RmoXt`6k?P2w>Ai5;#SY2f09LHEpxptCUF)JT$O|6j;Cj`=BEU;PKMQj-ZDeHB4EjxId1<^8PC<_kO9y<!KhKlnYSG-25_7N{Uvx%{gszF;k*9ta3L!r{Hy>@6fgH1VPW`4Y(*r2drW*$^X{&P2r}fD=87%V5rfnys5PtDD`9mopp28D6<qUk+H1iVTQTO-v9-8khgjV`#&;DryFEt^o&{^?9T^lN7!I;c?tvB@1g)MHulk4V8K-N0_K-+Rl&f?cp<W^-${JB5caUH%K{*CMav#2_ki$#*Z7da8Cswo$WL@MHez6A>*EP2RT)NTwGO?M|7GkBB&}W^icQELp^aqio>ykp2U1!h=Sn|-h(scwTWyXUW!WQ2P6cD{JNPOSuT4x^;oOv#e2~+`!^Ae1Vj6hklI~j>5+7fE#m^+Nz#D*nhM{a%sF=DI5-`NhefnGCpBvi-xLnZ^&#eE#&1XvaVuNDLB=|3i;FeO;f{g3?g8BEh8i=~pPw3#iXbC5%@!JFOG7k5Q<teMRh&|-8`_W@m(;tu$bYuKToAberpe6qGgIp`^7YJcwG=Y5~K(oq^J;WXjniV`?M=Yo5OR~eXyafzy83KY|DTVlNRy!farZ}OG^9KYWn!vkGQI_*W;sQZ8BB%<8wXV;Sx0iBgaHv`(COHbuhN60pG1}~}%>g7DLrb&*zGpYLn(>iPA;$Sd3s2|_@*msH*!*Ps8?>C67y&pKKY~#Qt$6-?rcNqw3Vu0iiyyMBWEe6Uz-D!>iHjDzm+_IX7~<9E()Pp$!mdVdsIToZ8-tsu%ImF?B2OleBoEk0aGrQFtbNlJGm})7)qdR0lS~L$=2R7dB{^d9(j+hl!D~SHLnH)Z(DNK-p=5kV#A%0E{Ms}{4t+f1R0K5wo+pld@@|x2r;+s1?Jn{WkS|pU69L?BL2@<TSlVAN&#ZWsLc=X`!XxqbWCE;&o$<;pJ@9cm_^<i%{;DjF;WuhxUeu}YV!b`MU{kiK2?=F&A5YHBEje2a$FKroqa_guQS4Nnpb(Me<6_r<a*d^nz%ti%%l-34qoiMq2<~&~ok@0-%Y73=*Bz2ZvAS6p*et?$I=6gl`AkMS*rJ8;ymHxD|3)j9GHS}oVP8&KC~^jek{Waja0lskR3RW5k|xCeR`X>bl>UOHXr@|oFfqL2fmqCO>jmKjau-=~$>n0rvEe|4$v81@E`N_m(P%cr%<oGq)RL97PlomSo{OR%)_^%mI>6<O5GI%OpN(U*&YInEyNp#U8n_&~^Z-53EgrSC4HT?${qAF)wc|LmQC+M$8qz5yI}cAXK$|w8Da!|2BcOUJ;krl~<(All>R0{0R#4o7C890b1ec{@c9ReVxT7Eut}%fpTV{4~mY_~EZYl68*I_*rn@l!hTq@x0xbu?95FBCCXlRColH62VqD>ffMT8#Y5?2z1;Lkj7uenr1lVm9jUo7|+aU9A}gW-rElm%D>hJSrErA0=U*EcY%ejN%LZ791~j=c~SMVX;zLDN{O+z3NR`m8ErBM@r!V!Td>^j3B5Ep@oSFFS+!N)g5d+iaD%H&Xxk2<od`>)}4%J@q8W$w9&*1*XsO?B0a6IqN-$lJrp%o^TxcQ{NVRy$^f_meJ|W1pQgb;kyJRkoj^Oa=3Y7LQm+JWbS=XrTudCIT4WyQ&oxug0}Jpf+bi7!*&H)(Hixa6jRe^fx;u5)kz8cz#@SYtFOEc$1n(sg$)%4_SR?Idof4|i{=V?VW<#@j5n2yy^PL&5&PG(jLD;s*-JlJOlJHUf>9kvaD>Dx-Cfz<^3=;<aeH<ddkb5#eH)8Kr*I?AJ)IkRFvEH1T*fLG#{B`6QQ}j5=F|w$OLxsOQu*|rOB~52nt{?Aa{(F0Ma0J@LiBHg%+TQfIQwpa-t|w6+G(Rx$UQgSef%P!C3gt9=?yO}@}dcA98}7I<aNEf7S==E|8LkvCoT@*qk_lRhNGGfi9OdkiPMA95g+#c<1?8~Nbop>$wN}XLWqaF9-~5q0-a_h1O#rXY0-9MHE|kE2f0oeQ#WIQz!d4nFa>69K_Pm--{hm(Dfhx<QOhGa(jX85BRda!V`b?Q41B_J&R-sQ2gt{!x}wZ5*HRR?igH9}G`fOY>-{UEucLu5l0Q%a_gel)n3Lp9L^<pgf;UpHtw(&JU}mGxVI2r5>m~gw{3A)S+y*F{ae{1Z5P&;Apgm{DaBVacrfHF0+gM{r7g40!6GOu#ZfH)JPM_2?n#n7!8*qb?!Y(vZ3^g%<%x|b1wRon6@rL0t`Ve+D^VB__g$aFJu%zDd%#f{HmU0&>D~0q}M|l(G*MlSO^AJCS&&$*tSSPG%GUo_3GmcA2`sO3<Nla+xBD~p8t=6J2Ps=J*mI|ic8xgu<u)F%?(?c9UE4I`k5-nX?6<p3Z3<mSkZqajq9;owL16w(L$-gG3b>5ld!}e>UOk1<P@*YZJ8jX3G65Rh}l@6iLw_~EX9N5gFX?(HEAk-*@D>7#bD(C{X%fCQs!5E{XVom4bxv%cm1#}||J~}i#dn{w3k9!4k5m=3r_bgpUf!{_vZbEYS-B91o=DE<QeMB<J=H$=uK;D1DuX5h^Zlv=}^m#{A;470K*Y&KmwB1F>0_)U?S&qx0>ubk&JQA6c-gjYMDFK1Cwg57mPLPyHKrj5Q@_GfAzWu}ypH;gza3SW2u6cVyji|VNC$iaSRpmBn1TDqBR}_RAV`e~3^1RVDdCjvh%bfr{gg<)xN{Zj64&l-3THW%g6}@6^W(opx7_iP|7-oF)lfc=%Epi8rdAQBI>@x?BAo;`Aa=O4DH){Fpb&09+Y2T=;K%;U7jJTiQAn9|>Ua@S5heLIH3xb5%SC!8#SA~w}u<Q3sL?$RWtkfsOL1x~wxn-nX%BCJK@lOh<6mmLTP6bW4Y$UprMN*2h;vhl2wi*n0N}!~LVB@W^EKjMOv2Kt?z;c3hWY=gCH+w@gS${Yr6*ohSPgjeTA^0-fWI`UNp{!bTuOzr(hk0)1%%quYmOu~}HA2P(inczAf*=J+B?aeahG`A#K%|uuM+I8a-w{vrV}O};ehWqclqbz^O$ZfnP0sK`F|eXKT-XVQGyo=p2e>2!!tUM_sx+N~&glPm95I9B$;I`rb+wryilN(<x)Dy=aO7%VV~i0PN1?2L-Pf7!<?-5qxriP2fUacA8i=?|cM*tnBG5ujBI_jREsl2sN}U(Xas--hB@#dMEtrRMD;X~++&q#vhf`jFt)HD1L=~2vlo|*(pm<2RyEA={%%{hGt((Ye&w7x!%2qm7ZKJ;;ixJ#T5P>%(s(uHegNaSpf?en~h|62*khw2CS*wT&C_14+Q(^E;MMxD3zMJkYWFUde#-S1>sXl<L&g-Xtw<``B3nN^8l5`Ji%vtX-bk-F3m}*ILP|<#_Sv)YgDjtH6Spp40NU?&l=+ld*3qumVWMiu;?+vBK7!H8-;gDBLr**yFqL1(2mI&S_v;~~}T7k)NET{}EZM^ls=t6UtZE8hM4vdqa&N{qd8&92u8r$KyeuFvIZ@NwzKecsD=*cl<x@u$jau(x9rDt%a)%yPO@+MXNSy0fgQQGKv;`TQ{j2i)IrL`tNG|!;6@F`{UT#X7y$0VtCjqHTrd)hr}%rt1;jQ-xMGrrZb&dU9S5-dKTmRMy_Jzl0Q+F&t?*R8Y;=TnDW^*?OG7C@C`j6JF-a9BarUZ`M;7la1?`vi_X?Fyixt`p<o1JkqY3y=VEH$?@h2&HnmTJoo;C8!=kUW)x9p9y@5Aj4l~ibfRmO@lF*XR3I?N86QYQDi<uG}PR&E4oCIXswyd03ef)P0>xjfpGHeEG%i5x=pI>Gq!s}1j4z2@4MhXN%<zWd^F!**InwozF*ml%TrCx@(hxx0x22zqa@4IcSagMM9c|i{?8SsWbTB;dQ1k~&^<tWAy4jW+HCToPG1wWw)|f1Wa#g{k&WsC^ny}#O&ulB$ghu^Jm$do@<7!K4VW?Wz(lGV<ju^^g&fHDh!M2D{pO{FEQtp0Z#Nz8hnUbs*xb+^Db+|E2q((&g~QV7MZkUW#{!rXWUM2s&O6!(;WidR9+iSz2i?Nkg^y_m#%uC{4c*ArH=urG*csac>pd0fAQSZ}(c1Jm7UJvT>S83iM{C1w8EqKQI*;OuAGR6)ffX{@^D0u4P_U`eehQka<EpI`V|bDf|AozGWJ7-=<PyKQ(*lwPzHD){CxZn{59baRv{ctil+oTsiE;^)gxDmpW<$VVW4oBe#o$=Q24Vt31f74)JPke(A9+soK7g8kgNp8#sPPge@;hUJ{nhX5!dS8Soj%FesOK3&0xU3LdR}+{cssyw-PBad@9*$+>+fQ#h1^0PcKFE6KR*iVCngWe+`<*U$rjbO!YZ`CYYPkWz0Jv9Fd_C5=;CULh*XUQAbBg*djU=t0wqVRll<)W-8mQDcr6E0?Z1lIQZt<D;rwXra#v{rLW=oRj@(XIWA%%$ap_UAQsrF!&VEmnC;CqMC;PA`(0p$W&}pG>+2H7v02%8>nAa-X1jSSe$R^FBJ?=;aNexsaC46!8Q&(qx@@Hlb2e(aKEtFY9Ye8nL03QE*m#UzGu#-DzxVuehMOD52$&NVgsKU8qNNio9kUdu#W8`W)J*8q|rhv}RUH7)f4gk&wfn*}S$FNj#sTb+jsv>o<;nB!9Z`O0ueMZtEF=cz;2EFdTubqbPN0Ec+hIWt_S4mnYbV)UuHWlzirTht>f1OdWkK)upmQ{8m^YRqA=yf***d>5}(6L1+71)v3;yDf2=a3=K=2#&cifobl9Y@K+pr4us)fI`uw1m0Hnc(OwvnMtL$yFt)%M6;`KoxSUl^EH$cjhz>s|?t{#pV?xTISg5=DA#^LKWjzGIcC>zH8eGRu~MhN%bEmJqP1!LF7pk5fMR!UlV<4!j551S$BSYE6LH`=R~=UfyNU0hLRc+c9jbTJvA;2OA~Mc&ed7})Hed(D+brEO$SHQcQL`Zmi&v)0<u6GA&bg;nEn$U)1Boe9%w6@pcpMqVb9s{*li4MZH)D|0wYo1g!c=rrcyB|094|rY;qep8<$*Eof|Qtw=XP4GP0Y#G$!1;+5J{s$$HO5fa!D8#|ItJdaS~e>8WK3KMJmYBN6=T$V(P@^LQba{xQLy=wo(PP?%rRrf1*a`oOj(`joN&=1=5kgk&Y8?nVu}x}O!3vJ&Yq?h|%;vfza{zOm&7qq$Ma^SMnJKTvz;wN)H$%Vv?qur2FWA#4&9qBY=I4&M>Hd`@eodk^}czD+<Nrd3I<%9D~aZ}=T*ZL1+7?*|?^2qg>~mJ=A4`cke}6K^M}2U9LYDpf?tjH5RIDuX+w*+FQxLQ6~spfo0+1VRuKlGaR$!j$<>*v6ImtpMKAwki1Hgfo|*zDL@q1@7U98(dwRB8;fi7JAStdw{%wwgS;E#455p&}|AFUqTj>r@(G$%`;6JG<-Et+EP*4A45yy0ll|&&kECVUFWo*SR;zg4K_NR8Yz!il7+CD*%5!HDz;~9>&9a(FkF`7!YNPav&k0L`XY^fl7S2&ttl5x_;1D{{w0$ZiAV(8jdWPtSqGXAmCpOgCDgj+K}gu^I{&mw#+*o|nE=PkXg1)1a)7bvl4&a>m__%rFS~)e5F}N{)|(Q%&;@Dd_8S@DPbFb>_5i1l?H=RXc2*j;wH3dgp}VU~@T(S~h7S;xDcL~A?T2|(P*(9F3CPKs9DO6;`3CIp`4pGH4O^KL?zK<^OR+NA#@1F85n@FNz}tLYG-s*2>G^uopMf8Tf_R4Q9HXfZ+(WC~E_5|=L~XIj$4S8GFeV}Kq|1N$Yd*q?TbOMk!*oU@uT#j2cDAs3ucnWan-m_c<b~uQNw^l4YXB+Be+VMsS>A`vcuqqzg&sYGiV4S!$k1=p9ub>gzuWvYX7ifbA3%7<vh6@421Fb6>;^md3(Mk>kkJ+@OFY%+%U_&OVDdb>KA67O2D-VJjBEfeU_3f;9cunl6t$i?F6M-WRgRR=`F3AkptuRsnWbPT-KZ&fCW-O~#D(>rb7xj4;8>@XthGmL@waJ^0N)HyE=$XP*l;Akv5>5}K-(%1XN66<Rc{}#+MHDj_xWW2oiz`BoXEeUUrW|GVzk$taTn~P+Bi-<hw~ceW6%>)Zj<c{qHDsg`$yS-(!bBm(D;!GsCsZ-;h5Fas_sX}$IG@*89soP*yx;5K>AT@a1<Vc2=RrYvxAFD@r25F@)FYzCa8@dg<62OW`N@-D9|qE>_&UT4ki7ebJY!;g^cpG7suNAMQHg89sZc2sd>r=;(>6vyn_NIn7k#DO*sL`w1g5r9F6cMavhpEFd_&Cdba=H6=>6cMg$F_`mVusG!V*A{F?6_8)${<cI02KUJKu7JNZIU53a&iAz(7v>S`o(0XP;hsh3$u4TH8ukUkrj=-Mlu&99~+bhI2^JO|-B0@o?rAD6&vBH$ERq}l^sQKD}!%OX2xH*A}+RPKoAT5xSMZO`;t0kq!SRFyXmIQsANO(oVCe_x3W*yP;A;s+-9CfB>%wsfJeVvscW<Dj+-3@$s4APzxKM>JV0>}t(eoixQ-%(<>JDcPq95Qn>UH0pm6=3GC<Iqk69D()F(_vRhieN<30%}aGUZz7^#YP!JZCf4yq!!_u;G(&;>e}-K?Mrb{lOBj5sM}=%f;RLvZ!u*3KUMlSOr2vr&=j)7}Un5LF$$_r@5dmtWwHHJK9MqvoMu0LWDS1|soOhwH`$noNg={`G0Xz|ej6ZMpDrbjeJHQugTn9**+L#=AZEm!Yclf^dTO(3P)1gYXlTDT0Y&S*W9Ew}LLhB+fQ!8$x&CU6g_iZ_7@{znrghZZE><f`hz|{R4?538k4SrV6;_#p$upju43Xz>3f2{!nRvdXReicB4&|fe7`Z#F#E+E{lW1*}S1{p(iyX<1FskLk=T+=v%G3B`ht5>u)^mb{d!@jFQu3@umwU9lFBuUd$i1<#3{pJPZT5$|2Xw@#Nyuum+@DLd16`g{rh1;M3*F1p?Obrg9CD2uX4b3Bv348157QAdz^RoK<SHVhDxF-Cw1+2rxLU-ff6HWl0ELL>1iVO&?*Zj!2C{IP~@kfw!bM<enkFY&XJ6N%X554@YeGO#A_0*Vnz?(!m6Jp6x<}9TtX<V@P_sNyKt=9kmcn<&W^$^QuytAT!G?Ql3Z5$4!dBi;`!lh>M+`&E-dr{?_EYN{HqpHAV@%}nZqa72PmglRtgRJ`N_-UGiluh1e;-=Tpx$evn!Thql3r1PD5u*YS4yk9s7Z*eqVyrT8Si`}HA$wDnSiZ*!t7R!TqwY@OZEFmH#7+vth}TsZdBC4cE{rui19Y2hX4g7LilmTINu6#(nBXGFd(~st)D}kThoNebMDGEkeoYy)hNI)~iN{O}Pa1|cJc1kQ+1L7PGWDR^EszI87hw96=5}Qf_EHY6x!-s&sXC&$=dUS)N-1TAcSg=KJ}~p1?0De3#D6+beq9<w+Zwjp7!sOrC8ZLw*2N#rC0Ty18KqJgg0IXpp(#`OGTyl_G#q!&7;&Ug@r$hzAzOLVh432M1fCd5C7{=owZHJ7Z91lOl>6Cita4!6*=~Rz+x74r&?aLKgMdkHC?Yw=#&wo)5Tiq$;XytK@6}MWDu60Lw61ME8S;P)B4?vu+gRxeL^6HQl;a4z@{{+7xt@hoWCUts^*uKrOGIq|3=j|uK!EKFs0Qd4iEhAaLH*V+Zvx|$c%Em9XDE73_SNq0?wyg}n>N*-)c}ACfx^@SuLJM{ZnDVG7`0B{%I$=|8jZAJkQQp5hsu{vVi(?meLJg-(2{ZQb!+gEC0GwI%jw#ijcqn@@}$<|LPg9`H)_hzf5pSKGOe#x>f8@5{Ddq%My?s1UCMINBkksIe}-6qIL^h^QOK`+8di*kn8nAj1)D=FBPPUN#Ij(RSKdV$j~D|{1{dV+POi{xMOG@61kG!xX7<krJ8HVRMnmyI#N%5Vp|9ZdfnCYh_b;D99(rXsC6Z65(s`3Jp>rQ-NJ}DEU<?McqHhlmmy1EU@7~g#r~ICjH?=<#35r*FUr#U*u)lp0<?ToqQqTDE{i9?a+$FOa!AJG!@|*L(>t<Sm&>m?5m;iqQTC<KkPy;ssJzN%!D-qC<D_xiFruQBpeb6UqG8q<xk}h~!%xddm7GC|mOF;xj*0w!<HGdx!b=$F4ChfG6J`qCxlh);!ZiSC9ArY%kB@R6Tf8yN_-$%&-gu=nap`YjBHBImzN<+s|;Z6fa--f>RIcG8r14S%GMH~TXksHxZgh6gc8d7O%AL>#7_i~$t-<Qb*{^ofk?t2o=sV31BC$!WUjd@^qLYXjadaMWT^B^?n14l!=7Xcpb+&jREaKbS%NDvN;d9&F}6Vt@%h=_KGwl2i999%7jpC;{qeu5|{8ZOI-hLjsiG$h*kODtFVgtVY>(`0h_#hxq+&6^KP^LrLwjP-q<=!qWi?|np*%VT<_P4cId^y!1Z@U*)?1BhSs$Gy>&cs0%jth^O5LH^aW#nvi(ltkdm`vCF&aBSIU=X-P`gr}13{pM+EZgBH`*1haeJ-QSWLtqC2^yRjopXRC42n?5dx)Dz|hU{{ARFYIl8H`nnnU~~Zniv`g3{Zp=Jt~hL4Sx+@1kGu$+Bs{woT}MT^>c}sDwZk#X50*?ftXeUlmiDapy6oczn2gH{lV1L?W>W<&-b4RKcRdWC9p>7{P5YnS6>53@G7U9&*fYDP(tcdVjvIWqx0#6PgY3dyLf@_kOc^*?4K`M8YK1*VWSE3>)YpS=|ZiI7b21B)j~R-!a6HQ=qN_H=&Uo@2SA+vX{URwU(V=``uh_dLrlK}z6m3(J&nxC*a19cbF^I>cWwCIYKRgD!Gh#G;1B3qfuL_>F)O4>YMc;=ge1Jj2!Y5NWrU}jv9`A+D~uRcF-%q*G72YzPNijmO6RLg$VV(kw*Vi#(|_8JKc}>=E63{o)xAd|RN_`b_YPiuskGABD$U{XI7ALLy7pYy#k!ct3ZXusbt<8-Lg~|M3q&Ro$h`Mh+_nC2195ATjJlU@)$?8{se3d8hK>LLPAWDG6dd%r3=t8U0j{Ld5fF`~n+8y8l#rk(iK6ItZaeFX5q`rssdL)jZQVJt2K)q%vAVy9Bt(b!SM8iVjPfB0@FkRyLbuX1<ozMmol5Ep|Iog-9sjAXk7bMwTI!Dk1l={ZX4e*5zjSg=IBj+B*2YJ<Pw3tn6Zn(IV27?r80(JB7^j=>;lJC~4TGaY_)*pvqpaX7cg0WXD1EMOCT8Vw-}{Ic5W#^15C!PA1J{f<V%d5#?j2ywcpymtvM}Ap>3o0$6sQ<i()j%mHnmj(O8vK$PCJp#@I+ZB_!b&>hJ%AUc?=2)G2#nw;jM&1;EWW;C`phB3Xt~_+E|^!7iE3(`Qw!(*Ca_am+9TdSbf^(poLF<t<I;U&pBLb9Ka6}4t~1ZO6OZR>+^$40EC-dVr0*M4|~>c=`}*={jnjOwr8Wl`K0s)0<Zau^4|ajC?qrvP(X5lbx5Z>wNI;Tz*^x~pG`(-sf;cq3Xvz_JD;v2eYqh2S|@ev($$x+5Ua=5GD<n2Tg*yJnb|%xcj$z3S_vT$B4MPmHa~oX@<H$BSEY<EDXm*$6BEzco)i3Fbcg0%c0fYe_9t7}wqxywav?q{>zx1aWqj6EM(3oQRx0>GBZEfAt}U?`OZ!|jUnJ4?CtVVWw$edqny`JEXaxnPuwp^;Ibd`^OBZ~;w+Rv|f%5OeoGu}e+Ho@WlOKeBms9Pj1zE8A?mj=ooSLNjR6F(D{}E$@sh_5%b<Vf2IeMeAvX0KE)@UJYmd?hIskLvql%{P{N=QH-S&h$?dQ11HuwX5W^5HAM`J@C(XuE<Q9$17mViy*??OWNl!WON=3Sky}*fY~4LG?Ma&+UVear|#M*}EC1JSSTjp%y|1AEH0%(=OEdI4?eXcr`+of9}q$cXW4n=-_yWP>93oFP%G(w^l+UFyaudk3p<CL|S2#@?(5jVMF>JdUVt}HY0S27=SbQof?@`#;9PUjkS}I;0qGY8i70oh(w`MX{Yq~(@qG9v}1jgb`IVhI8Y!WU&Cd6(?*A~-%8rm(&_FIzDL?WA*`@fC~KV(vaGZvg_2+NU?o3)Q$i2WfuCSHfx;=B&N!`{&Ztl7(e_a3VWR&zmkhsmgzcf@x4u9VMj#+8d>1K8Y9*BOn;)9P>iqw|CnV7<^wvNQThkSBLfpnqx_+Za4NJq~3m2Jw>s}cvB#FI8(s~*8s3^nIsDKew`y*mWAf}%Vn@8eE1<-R_6&29^t`SF1I&;P>A&K{@KQtU&#66?vCdbpn7R0Klwr*2JnKTnKTWmt6X^28;t+_9o61`4^qfk;eMP156Q54m>s&FdPLEM=*RRzNy*tKkm4qgO?=w3>GN6}vOIDA**jJvm*U=0=zH*-U~END77K<{3P)lAX+J`_b!k45+UV{*VfV7loh88s|7<Ktr!eF7&)73t~J%QURA*+ADavUROtIq9R)I6B94R->aU<aXbXjmSw8ulj*wt`T~W^`c~a@QN~APYo8~oX}f!kwd-WR1rQZ65{sMalRkrz4zp;C@3}$C=;jaZZ*zg>^*Ie1w~I_GoD&zqNY|G#bj~R(|EVj*>$OlnB8~uQ9VQzH?52XlRxqRgQwAO$Y?Ye`o$L?Jz;l@?Q<sm*L_+#5WpLYQ1@d!&l4kcb}^rh%6GHlgyC7>xzD|A!OfrzK`w<zj7*5N3cldgG601O);9b$XSYE|03o5?6=byhXi;%0oZl!uv#_iN_~2<kY%UW^k<M#;OxD+2QH8~}e)K*2_z5F0+}JXJ%gx-+ZKYeh6$cE5dLwsMp(a1FBZ8kGK1AXuROb+5IG(C=AJtK{+wgEW7%kzj*nB!L&6vJGN7e5gswgMoE4`wkp^VkRpqQ}m!FAy2O>bH==+(#~uZxV75B|jL&8;?<R?V>$+zCC#8gV3AqF+@(oW(fp;0DD*<0uFXr=V!c<=y}&0+=8$T$qJDVcqmm>d^XqF69H_*|0n?DBJqH$XsL||8s$$*sKP#KeyV8T%+8^C~cv%&5bB{Wt;^Q1Xxv7)sO?hi9HAUi8%-I33}7>Rr{*qXY8Ez&tOxqfnZa>sefu--GR9jRDTx?LiRXSgOAf7T-O0^HXC@+uxfbOYwzN*7&o_!0|Pbmoel=kY=UtXAaLilreY134Nsn-1u=xCg%XNTu7_IqJ`~q-{k92(B_iT=M8kp>0MlsJ<U3=*Mrui-aUi}Ni;hKigtX2b6NY#0E<@+v+M~Lt!5p^Q)kL&=EvPs^a+}szsyG2?y1`7}?8JYI#(GzZ!-D2C3m{6PVhFhi)~1fXMqs#CvRE?i-Fx4<{Y*D}+TIuq8_qb|)*Rf6z;NLMii#t;P))U@(bT0ivo!G}E%rW%-yF^(X=QMB;x}Flo%h3la5FB;P)&7pP}J~PRmF|E6Xvpt^;|el_x-BDzjN-rRaLb+p3}~`@bl<BZbnrt9$l6<`1T0iy&yoqn=a|@E_!>Ul-71i;lt=CX{8W4oRWUkP+;7z5zhJ0si#2mKzw&51q*Z@{;VFMLkFe(>byHO-iDiLKq3~td<$!QXrXP;N#%?X{)5%&<y@qD`?ibKj%!g-tUlmA;6890wpf*hi-}87K#z_}13Kn<JTIc)O)rKEZwBNX-;6~?b;0l^jjHp?g`!_q4K5^r-j&`wF+s6((Qwg_G<5f4VR3O$Rg4=a0E%4;>VlbcCzUlmU#s@~etmDoubX)wFJ}3O9?$bIde(bIv8t*l#_Oy7=<7BrypT6<4Iha*yPWDE=^Tpg`M*BY9D1}d%ljUXZOu)6I=LQC^hE1M!}tDm8Twi4oUIu{@8JwI8~vM!T2w_ePJPzCWvv&dM^sajqTJ`*>Mbx~xZU9JAxXC$%8e9+=QdtKOBHmUpAr%hQU!nP_w?ytT#1&h#C!HZ*ls@+(>>m!K$0Hq3JOKKLyG>Wc-WmYjd;3fJ<n6wuo$n~OyliNVs|Y`6-qsQjn1d&ovLHwsT<O)H#9u*c|WW5L3hOXkl0$kU*4m1;zJP)4OM1ER1F8lX$R<Xgb{krmOm&;Lt%(P5vMwSBxwD#2CW}H=uQJi`;(ptAAL(o*BJvc+~792nRc&0TK{hKE{7#%eAz|2m~&!cqCyiB&nT!p3bl1vCp7fs#&l1ZJ6&`K(^BKP_BIXOyYtPB+yV<Ci-Rq=I7AjeJYus@64&DWu5bEn9BT`V?m$>HjA`mnngo(mwdS<Brgh)dX@10Q#;5^jO&W?RhFFaM!50@07!1tKz;rMT3<mT3dUU2kb@Qd7DCP#iV1M3Nazk$lb+}RoB^pdQbQT3HS<}|@QJSVvl=GgTD(-qub1>fFSWu*m89Ry_v;|AoaI5=R^tI@RtEypLPG*v!=;xp3t5f5>{rJQ+ZKXeF2$&8A(|BGyIOqkf>ksI>X)K{@%?~`ikt}%AFXiy?cY_&ve5%LikB^>LAIk4JeAu}j?#?}~6s^~f{-bNr(<*#obo9YL-{ZY?|5x|SS;}Z$3kax^Mz--FH{iH-7^m}ZkH&NPQHURW4~W}>sMqQ9!6&1a(_QqGrc_{>ep}FVY}SW#+L&4PbH{A8SRGL7sxlMSl<_=lS3|M-Lw7LC?0lG`lQBm2oprm%Q-z{~v&Mc%A1v#G8-;DLM+H;k>ZCtkt#Tm>C_it8lrbR+<v!E-dXE^cTi0@TvMoBB^Z|WE$Q~KyDOu(=H2eoQss`ra<={2ZEDz;Zgwg}C{iwuu`90eJ4FRJt03aTciNxV}I2?@=Jrh5qfd~`JPX)-~QamgLgbd4Af{X%11_pot0006#4>*gdc54$A&!M7T*K!a0{-FW2sve?}Z8q#g>FWsrDpIl%_gQRDrkGWlvEjZs&P-a9hCNtZ-Tkb(ixtD-Mq3nru(_jwdDLLqXWg#ZbCxW6-&(uPqzCBlb^-fv8>+6huQSA_KR}h@H%@XWv~_!zWDeM&ma`4^@&o_}^a!9R8|6G+>Nj{0NY5GYt1hC`m7ZZDm$=9sP$}!|g8X%3MpI}e-|ptRtAg`=LUk4m6_^*C+y}@JaB6G|ajg%PN=1)8K#|54nwKb>wUIGKTF_e36|xkoD$we|M!A>5@UFLR^bPbBsj6_xq@*;>mB)%@01qs^e9G-gh1@MkM1C@~Virj4mIVW$5)4(*)_JVV{%%&)h)4+_`K7r>eIp9;05eKnntTbWj|9CNhU(Z8x5olo^M1M#*(xYtk5rmKO3JR~laSF(1618)-61TCD%b*Y2y5iA9VvFEI;lI9!3sW%m7_XGm=9pK&j!}r?v7nrcz+n@FA*vavUM{+Z{-NS^$lTF;RJ9;=r`5JRhMu!e`$)&RBej3!`^gs7SVd)y#^|34b8Jjoq>IlYH5JeJw!|TVNspPasO*&s@QW{bf%KMc|n>{B?CMP(nEBhrW7#63ZZIW2)ctlvTSQ_;;4d2+knxD?@9LDxy76I(YDVoun1Pc0@zgyD-2l;KMJby4i?ci6}%CT{y7SeRou1AcBPnrF(hSdotR19BMP~aZ+PJk>(%`LjTE#x+^>xt$8$`)&Ot}x1JN1TSZKKwOT3z0l?qa(&F#khsH2u$^h9FqkqbKvOSG&Pp!ip!uhQt(dMZZPC1m1aVz)dxtwd`I30GIra+?P3x7dmp$AZb1-dmzN0E%aDVU}D)y%p*(Po%N@TlSwkT^RVULsJAlECA8p()`DzK{&>%+mGbn!Q;7K_XBWpya099MV%|86#5x*Sa@_qz%jk&P-D(1+=}y@qH!-0>6+)diUc-65WLeuDUVubkX0W>_v2Cb39E$DhWd5LXX3w2=2){U05rErrxii4WXrGUrEE2Hh74Ab+M2U)AM~C7lovTGrmFU~e3X!-cdU;0Yf;K8PXk)^8gO{@(O0<?K}VickNyBF2Wv!;EUw5$MO;2Px%+`Fy-9)^>kTmg4;To8yD|8C*v`xj#)NE8bR>bD<ms!E+c|z;u#46RqEo!wFpsV%8UPQZiC<F!9*zn>8!v23lfrCw<idA#CqXzNtkusU1$$Ed4BfpyQ!8!CL@-DfGX-7AsfaH4`j}Q92)^!wq)Id#l9{m5n0txE8|hDS;{nwg>O>HRD(N>vpz|_;q6mjjJDD(D*UZG~KtDZ6&lHCG;iLmLR-efaR!3Xtm?9h+x>x;0=uK{%cDxAxoikI`(xjm*Fjy5J_g&bLi)i8LAQ*}I;qH-VaiZ-5NYd(UO-u>TsZQsNC2l}P2s!xrXsPQomU0Ru8~;S*njJ4QQmjX2PHI(Z2|YPhKc}Ox+SGw7f_I2&eKL-#>FyTeY$-DQrsJETXwc?^XIZ0qhirjMrU;U)n(svymvF*6<QnlPl)e<l^Ks|dol8MnIj3?6*(@h-#RQ?fP^T0>POTfU8GWON?+G7}`-oM!s^Q#MX-`?{Vq(nDbTy=YPlU&+)Kw-V+Q_=Gb#VC^(SC);2d!&RAeCUjG^GCC$17$aIIT@_iZaLM<br#*pIRe8<BjUbNS3nSqUZjsWp5w}uXBP<@~8y^;n(4iNQHUAgeuQAJ7$Z|;v-FMUvD}B!FIMP%65qx{A+hgq1-gCH0ue{pne|qyg50$WlG(Hsb`e%Ls~1MGqMH45GCN2#O8kylSovnSz2$mE<M4%gXd{S5`C)in%g3Yu)jagVvOnWAtjJWyR#C;<-zNFk9sP$f>POTOEuP$d!rGV^_(f>1yS@FG5%1M9)Yh=C@oMfkUVHGyp;O9948G#vdp?TH1knDR2=i57Yeqy8-Br^j0ki|_wl}B(J1@V$frXKA5IWOqLO@_5nJ2>|NWs%g28+9SQzXPPrd7j9WPR4d<f^wWdtJ@CMsVvPA>G9Qx~WHL5`SHjoGCVpJos>tpv^KeIj&LZkcSM<){Vt+f?@>2vmL8EpD~M%z%_`_n4liv=PG|U}~b>20vA@bA<J;d{#w`V{Qttrze>Ukmrqa6aC`--oBE#4z+n39lf*`8W7(9VP(Kvp}!zJbEN^0d$gACOXI!8j{qc8#wYj|69n;K+CM}EKCveaaKxjdX&r}d87YnK+uHq69DPM<yBFyg>huC$NA(k?)yi{paY&jN|HEdK=P&pO>cF}Ldux!+`}E6MkbIjB<PLHE1dC-PzOQ(r_KhTzkb{dY3!n;Tn{={>!YA{9%0OftctF{Yc0?3SRx(IG-;6Yj+X-Q&eniCmijQ&3jatSR+Mo&p5k_m4HIJf(ut`IOrmz&gvH88G{4mRNl))ZBIK>+cvw#Ybl~Y56fF+bJa^1n%RT%2PBz&`Q1JGj`&VYcXj4YWa)ipB!4)Bn64i->AXo$Nq^|{mS|DQ28%vmhOjV=@ymXDoc;pGQSie<;M2$h*)N7#a@T$@eN2>o+Yh>TslUM(ZAE7-2DehZsL?Y^BZ0!m+vg;c75^-a)oqcquU0XOSXzT*ceY(sf!e9ZDSqa9)Rb+{zDlc()ZkHL`{J?0`WESxclbrw}DiwDD<G+@A^A9L+d2^>6?C?)s|$VksXIAHUr;kSWCHgzT(#h`&)Wl^FpC9Z{u<eR&KLu{|9yc#4*SBg9=u2<g}mn~bhSln$2KlBikNmIsWW+_4xG^`Ei55g*lph3<%S>+IfFn{Wvpibwg?c?s-t40=FWdbkmm#PuD3E<zjfO_{DjgSkB%IKC{W{-;}Sc%*kZMB2a@cPJEc?8@rKbgPEaakHIApD4OsPCBFq#c|&%A-n-E~-wLW5(!edCu_%#1r7~W|3lYF#i#4ViTHly|?5(csjMNfolgGI~Y^f4=HJOrFwB^Qw(oKS<AB@2;*~J_&1k4J#Yf}`QB4~4L>7oBHWI0i;!v={x)bOl5I4ZEM5}Afew+lp1T@=rped}?FM20aCQVmwKe-~WZ!zBFITT447@>;F(OL%@q<nqWa*wA<(-)^7cc0xjT>KB{S>e{HZ6eBuhH>cA#YOrm_`t>mFDU3;dZ1oxaU_3Sj}9;BJb$+499>p8c>QdnZZkAzc^C-%trxs>hqUeY|V5aoeYf=o2V1h<K2mSrl-<qiL(a0e!#D5N%(3OV~Ct%do|)tu2cSr;if%aoi|*UR|b2!W?RBI1s8e8wmxT<pVu9~lrN97;}JRn)#7)?A|Q+9O<-Gpsb?Z-J6hOZHD&t2L3%Q(Nl@w&0qn_&ItS#D7=-#8=sT1gX=u!==mqPu?CRn+-}N9|Bu}`MOf(p6RCv&q=_tX;TZJIC`)D(>KV>JxonTYlgNCGO&kQu-y*&fYO3UQD%UeYb_3*tfJ}sPFP+eyF37l3|PgeQ7UC~9~EG9TI34~5>0#duEXB<Tk{$ZcYT(gI;HsP_XpjPv!#err((z{&XMK8AMU=ix9UpG)al*R&vf}2d6OfZ~0%!dw@;T+@iJ4P8E{~-@Dl-|%uM}~V3Djq(o+0$YO+Ij(i4$WAef{a1~6m|_O-T`$S84SN(3V!z;s=8qei?9b4f3f5G2KXBNdBC6gFz-IGksev_Vx2l5QwVe{tMa{@HgWls6cTeypuUp1p2wm*Ho```%PzF9N(v)z*N={X{*p6(Qo0ioFX~vRjLWZ98Og3t;$t3U@;S7l>a<ln9mBi*bjoognhJ49T}1~=1<}%anqC@1+uPR{{X;!#y-WV_5(b<*;<(C9No;3TNdCq-aPaQM5<F#QsuuLLcqE+F14D=9I+;PMw6y35WzK{2*&ZNb;Q86^nbS316yvc+%-3WVg?ndqf3qHZIr-$Xs^7CAqthJQ1lY5RpmxC#Y}CJJ2~kP&DjTE7fj08pWst#B1&sFEr3?r9FC{>ck&0lFzW4I^{5j(TKGIdKvN@Fc=~Xd>FAFzwsmtD4Y~`pX7whvfP}Kb+Cng)-SLj1*-I29J8LLD07u4T-lU>G><O1u&^GQ=WffdEM@C#W&1<->e#<HH1dCkgN-E26<tyj4VYf<NDqE8;DLUu7_Nt&rR+#xk-jEk&G$0CA#t};<z-niK`l!Pg2Ux4tQk@U1Fk~-<vs~>HRRcn=}1?i`z)S9@uzN2NZ*_PGMSemuDQVZ8qhoK9c)x~BJA^#S~te|Tc4##H}L>GoF(@Crwi)Emm6Xi{%DYZIGFF=c1zYQx{6N1G7wMsk2F&-xxbX`b&Q+%EwEjglYbQU7#8VMXEnXrcfW~=IT$iXKFIXO|Kqdh$y`#!moopx{EN+|hDR0iB}3FkP0)>9t;Fc}`@MYPA1S9eZ!xom7RVNfGPAER8uO7Edtd&;Q=zUVL5oMqEd(fn;<FFHv5ChkY{BW5=X$?FG5yggN3kue=BK1WWs=^;IG(!WeW<7$Ko(I-=_*#Tftt%(l-RJC*EJN_*prI9Xj2Aai)gxmTz!ZwZcixP6d?gPZS$F=D<r1$ex<oX5Bp%tt^I~)sq5isELm6xKKk?}O#+Z(`hipoI>q+ad11ANmoEkRbYl;E@*=fr`CeZG>;>#8)S^VrXoI%qj)kD4-dWxuMLaJR9u4mI^+C%Up1+JIy6f)@*Tra&WuIMzzP`V@82mJLi_lb6-Mnk#kjt9wptU#?dhBeG*L{j6q?vAjJRKXt1xx#YLPJ|lLmC=QG-<P?m_fMW{d?g<_e@4G`%YZsv2)!4{NF3F^#v`U59lCNBJVDaZq@{#WFTfwa07mH+wj$fi(c5Y1AkfSIC7#&n2f{?Ks2%$0zz$sMjNl*@}xz2q1sB1X8ot^_eY4M(-qJlUjb%&_&LoENN!7?|0qRU8HO!a1kVvkdYCzOg+KYLXm7;X)DbgN6Y=ChNLeRCaknJR8NiOWJ2HvpkV74`-iBuG*j;lg0<^#42#jiT_`6~%Vl5}pV#Ffd0Tz>ZST<@IXsOQEK&1kQ$(IHkhK(57t1iJYtK_v$zV^~$K9CD|hfZy7h-L5fhKXpRM!!a63$GR>?P0@Aa}bZ<)*KMty{GCBaDhF1zLTg5Qk`1yr)*g@$+E1Wtc?uz5^(BGzQ^%gt7RlanIoyi0K56_o&XHH{7RZcT)_rR}7EsIJ`Rg)nUI<dGi5o+1H4wilU`Ic1bV%wmL;fTTTGjhlT|CWZH)2HZRcBTlNz?VBWH?c4z@5564Zi(F$+Fagf3=#w(2UJk9g&7P&>)!IxFc9$_&n7VTyTG^ovAu`t9kW@A<kA6ZUw#YSdSndAAPooD-~taMXfb%DKsyMPJXVio6if=I@Mz)T=Z<*X1G^(=G-`)wBCU%smO(qVM_L7dUzk5Cz?UlM91q~-I2U&~Lhq1BU6uf=;r+CC8f;daapIs#r-P|6(89E^Vu*{?=c>fmLW%~kC13Nhr4iuz-UYm;qcccK)#D31MZtT@rx-d$F(-aF&)y4ubDq$xrY0T`_@d0ahW1TO^TdDmNv?~}mgq8?gasp0Pg1-?Y-<=Nw(VRt=`{O>C{06Of;E^NL3d0R{^*99Kn)=!<OWS}Lz6Hoc(`;=c)vaGqED3WI~_{X+qo*i@T03u=e>9CjJ`s`F!~*tFUfQQ3C{AB7)7#tc>|-cd}q8!EGw>jA>S;{3|h@#$efdOgjm<yerG_sHBkko<#ImpXO{+g;b8a7>Z>w+=<A7AG1fk#;k3|rKxI%NRW+%0-)GF=8Opj_>I7O;B?xWwOH<m>Y&&YYu$m8(we(*LhgN_knJnqX9Z_ki*7W8#zS+uA2-<?aG_C@xW*i1Ze8K1tXnb`l@@<^T&gmb*qkBt1SUhn{Y9JYnE{B8v?{DfmIovqacb=5}4xT?SsQowU$?7BZT^es&m1Z=_?%a5gNtnKs$1dkKf*vz+Dn2hGr0s>ey91!ezW!hf0qk+?J3FM;ws%8{emm5y7LhA$o-!X^oZnw9t?`@RXWq#b*<<vo4KVa)^=%wWkNtQ0a0{-Zt4>NIO^QOU{jYce2nmD-0sRCXf)+AUkSJkX@b7R0r|e!Q9|Ot`NUL82rsNsH^qn&=#6KJ*^o0nKR9l2-C(_9S+E3F99e4+qX}9VG@auawMnE!1%HD6->Q+7MrCgv7C0rT8ubV-d1lVq3_?ql|VV*C!#gE26UpmPBkBH(I-ze#u<+QYBqj|I{FrF$>q(p_<1!th!EcSyzUYdRBj|obl9qvehps)=4(oS4HgtP|8KS8pMn&P!J_tA(AI3Fm>4Y)f->lz+n@9_F3p7&xOe@z@RWG`v*5hAZl7iso<Fi_ONyBsvpR1=MIIZsl+la;szT1OCA<VLi8m)pmVE~w^NSEmyBf(L@{$T}(*iWCv8`N){aLJh9V9okRRCLE1PHHaw0h%yOMHLcq(y4wTdPG9E%;3NMuGHhpQhySZ)2U}ZBcCN%a<kX#9W@J>wX@nrHE@J@A!30DrtR7#pBYa_>NvGHxb?F^A2#BB?vL8`&9ccOVvye@g`$eeR;!AiS+Lq`@=ofn&7mMh@@!6FmTi*{s3<AYG^_rN8N2{%!RVlE2#fD|Y_Uzah1(^JBOVcB0n@1^#uSl3KV~rw0u~$3BmfjlhR|bTST`C+-iY+~HiC~&%8`9dO@l&A%m7z(oYZ6CY-zNX=K712VT?VSwBUj(%t-e>RmA|WsrkjfEhItH#U=n3TqVsAj%aI|h?jw-bJ0odD`zeckaLR~|Rb2i!=CQL%2`q%xhO)w{vWcpu6V}922g|VuN>}RAJtMB%od<+2)=p0+=$)r=a!o>&-Gn9Xbht*|O(w?3U!g;Rb)>8fW(^8VYnwX-2YE4Z_AFpPR>5d@tAx}a1K9@mJhwo?#}!CnCd&je(f}bYkGOJdQ6Qacd&(y&8W4U7a@A7Qk<WNZeR}hrdqE-5r#Eisl31W}vgc0S|LGPp*eh>oKA<D5l-QXZ4%YnMV{DA8HsX-<1aCcgn<GP-C(<zbySM0St`Bcw-FAn%(+k4qWvN*aRrf$wa>H`C8at^HU{st1Y0k1ddju=*=00Fqit=>%0)5!7oPsW**V)utGxkz?cyYNeRrNi6!+PY&vc@K1*J^C@xqLM;;1S4L%*tq<O-Cb5`_;&p#NK5dcys^71QZ)()B|9Zi3A^pO_iaTRZTw;i8B;Pi!1!GZPJL8Zzn!?tr-GP(8kd4SR%BiRSNg~jAwZe;8~z}r4)t$l=#WW!Jm^eDE#9RJfMGYPbTD{VClYmH;Ku*fK(G!9ir`w7*I81?0VOzVs+hcXbuZwAY>uo#w#x~m?`M^f)ih{_5W3qDa5y*$@o~wQ}~K@`5R`y@sZ(_REgIkv}gk~iJ<0Ar+=`=?vkOZhVw25#VXvQwL1zR)Bbprx>wAy#*`74)<NwzT-TvSAo0SDtU4ueI`!uQ;B*-GV<3FzfHaIqS<5aO+D^A8gqFP8PD?C?MFdi*OEMSSJ&{JP*YN#9KpGnX-rwmd#OyO9?77*gjuy8HKut}|_fQ}VhC|RF3?7Y0FAWb{9?#}dC0LAXRqG{f7Q>J5I-#p4Ff%05b68&howox1%y{M|WFxNA&SH8W#NpF`2OpX(hZ7BDpFMkMV0QZw6}hQ!*^Qo`i200U<Yb#paS;74VZCPuj{s2O-Gj^bObzrN=a@r1S843g*0RXK!&OB+YO&7q1GK9-;C_2c(P8HQQdSKkJVU4BHP*GkzMNd}XGQU>-$^3=tcDJk-jawoEW+h5LXA&q5nTr7_Jbp9rx`7|_grS+u^ytFinP!t%_cq|K!r}=foplt;Y?d%nrl2%ca#7vsIIhmG6a)p8Hrp|mj#!HHooA!uye=nTc!Pob!W{)H!>P4>34*W&nrf{VvEQxVoWDWed)!JZZ?@*k4glxA4W#uRker-j>4y#I9GQd9G^zP0wj~|8J)XVu+FR|dnKYEckPM-Xr{p*95NucIS6yMda#A69d4{$(7Bh7&-4S;8;Kt7YxP!=SU0)2GZcxFZJagzy$C^wBbYWlv&J#b3X&LHsjnVYamNFWQ*kA9b&l!EZEc$v&+;fvqLc-=*cnf{<r9J*NiGmOJBUN~YKrXiuyH|M(6<DUijo*^AIOahyYBEdL~}B#@@(7`h0nP|8B5<ifF+!V$kiqk_R8myglsT4WMz<hRZ9hpoi|kFb%&44624@S1AL2az#azH&GT@_uZ@aPVKwoO%16>TvrQa&wbNkQNr}VD=UKAu73Y5jp=UT415mKORm+*;zjQH(!@UrGnFPq;E6!=ie-$4L39=7)0AIe*SwTxNLYXg8R4StC<JF|@A@BKFqSO7*ezM=@mWd4F9mF6MrMbVquI!w94whxmkJ3jOUhZo*i^6Y|6t#*zl5hFHbt`epPn&UjAQ?Ky@8Vh*<Rjm}&(>hlnxjhhu73l~s{{v^*ls)pw2Qw28PD;Y*Gm>(FAWzCp9wleI0??{<hFr&Sy6V^HBTb6roJh6&nR$h)3-NY7QoU&J#SyV?1Z4gU?L)*2y-0#hpvoVDSHs&N5Z-VyAONUyBy%hW*8`^flQsUw=(rA-{8DCB0NiLX7p^V6!{AyD5F2A_BF0D*HD}&wp>3ZJV37B;@94_`ny;mK(sR?P*R@CNm@^koW5auMWvnGH|&Gc*#GJebx9_?QIKK28%fGUXEjQ2Ih|ns#jBi8^*H(^ui9v>fhht512s&}iXL@MmprhGa}w`#)G|39QA2Qlxu4>NzwmNV=90}JC*SiJo`^Ru@=Rr6DGm+e;{40n5!UyYmG2Q}#hqtA$3$+E9bBnjwXnV3zxuumfM3voynoZJjzG=XG${%ig=wRPeM3HNl)+QP*NWz@I}^1RoCuCH$)cT!M>XkW7|ha(Qr{zPL_Q?0d>_~>zQ2Gc|165wG}X!<`Y6?#n|}g7J<`ts4tPW>X9<`Ko-Y5&kvcc4C%W(q^)E7sA8vo~LO=S7uJ>V*N}DBR&J4I)Ewf0y5qG;hirR}~DS4yEsWt21UcY?ns6rDaz3<`iKPt6fv2!q&a~px_E%&7grxDWKJrY0LSK$~b%wbLBOb{GyGmFkCzHfT8G`q&~db1HWN<GOf(wU0-4(3R9u-5tXi0!QA&YKwn9jej(fTSuDx>FI`SU!+Mx<{s+j-jbv*T%6!UudOF5g3UlznEB>$`8X^0L=VWoWCTMFL2JCowuhVI!=CC$}#fy%9jK$Z>U)N5i+<VM(!3Ta9kBZ?*db6Q)u^qdcg`VTv5S^pw9e+Tj{}o?!AUl0?Pqhu01`r*J5%3Ycag6Of9HvS7t^4TFIybUGZo}U%Pdf`I3<0(S@km5Bu@_T$sbh`UrXWygJAX9=XU(uSh`)tsPsVqOJ)O!rEbf5EYOPG+oY9$73AHAxYA7+O4}plh<RF#hy4l*tJi9&$&BAMDTGPn&tv~Ej3z!;CyWkCzdNK2t#jMv6(3CPVpxAO)LA&h3ZAa-Lg~8WyYc@2A#C4AT495MEr^Inog12rd@`bpc#$@kJaKL@vw${f&pUi{9vlBL~>+V7&U%KkK`p)wCR?{DigAf<c81aBiO?iLO`yMLsr%c$O>2E05`Dx4xW&FJc0HDI!q@J!6>0>>e3l0pq1x!s%kBmx~)aU`ipa*eI#`7bAyT#F2cN4D#9(ZaZgG+ZW|3Q`3s>$+&!RX^H-(*tc=lHTt^{^+z>nSB~n!IjMN5r|H8>B%^Z_SVXYpZ5)uXkRyEO*?unQpEFc~i26Fa4rT#(0M;sW{@!-qIzv!`zFt#fG^L8Fb%nLQbNm?LIOrE>Y#rimld8IaGvgQQGtgA&3MMUbV((!n4>+m548V^yrA%&0x8`Nh8&m79^MWfu15ewDunLEZ1Ekgp8WOGiM>JyMAklut}P+y0W;JwH)l0RYoK+JuFtPZXFLoL9>@h&gV`VyS8R_Fgz_h)m{E;T#%Bl`EWKwEsPIT^7j5WMsoSSCMJiL@{Yv?f|A9X{M5s2yJTbEMsPw!_V_rDMr?8nK+Zy-TC@)|(U=Y1)R$Fu0jR(RNI`<>Y`mjNhIrzTrRdz&abS1tOLN7OuLY{;fA3!JF(0kRSvR9g?ZH@W1Tl6yqOU<vTM*+6$rrD+31Gq#rZVi!b{>z+0y;MR1}{1fl&cHKSe%*`E$O>`fdhkZc4KQyo#+3Q@8#DS6Tq#-iOT{!S3-5q$KD?e;rJ#Oe4HbRZ|4V(T2BV*5lq8jmdVFFj4RTo4X{Wyq=Aj-XBjoiNDkLHl<wWQhK^8HaN`nY`TNW||`iiyf+umDbl4+eJ26qrOq2r^wA=6viNXn%Br)bYLxyO}6|U{(>@-#QI->A?K~t!bG2HjACyYL<V?nHc8pWrv0OC6eZexnh~UlTaaf$(_bqio}E)#IC9`7`I_nBh+oO1>oQ}l@RFkH_Yt{9^*Q*<@OjSD1}?j@OHCz^5yjr+m)d)`VfZ9P5vm-4^vD|*l!fwkYL`&uT*piV9Bk1cW2^2RXXnD%H<mSq&-Z@IEKzJX77V*pLC{umh?Rz?MNuXLye9&%)zz!#@%gb|$SMV%|AS7I_sGE}nqZ|hn=e+-<lf9W&Q#EhZ`_m*9C-XA3qsBYQD?YZe5kNgI?$(iC3n$0H#z<fe?brWw{*@!Rr2JaBb9}@G{ovgzqG9;?svNu0&#9H=96XI_)*h(u|veyZj0_>4ewOjuCWXxQr#*sH&+%(|9*opjU&@i9GqR0V_K3}3m&Rc4l0PEnY|(~1p}77{!}j%{=HvyKwUQ9dk#^9*XFbvYdR#li*hlZ-9iR3OD35F8>YA+2tlD^2<?4LGR+3rZAx4P9$Ppadn)l<S*edvR`@VHM3m27xz{Vv@OsJGqaV)n40mGc3#{Z;fp`0Z<zujSR_v$Pqa6e4f2%5QUt2l4-G_Bv)PH0+;2WlH_R|;JLc&5>unxlt5}IegH@3VO>zUjXyAb+N#w0d_2C`M}M{70cdY(m3k+}vi8aep<RdLlKQtf{X%Bs!m)Fuh8`uitYRfg)im)Td@Rj&4PqNyW@&J|6N7{#N)zs00MZ1%^sz?w45jIWdK)z~Zo<H(M|AO)C6v;*+fMl)Q@d7)R~mzDJD{Y=wKFm1BC<7$kq(N939+-ajHHFAx6P!8}vYaz4u{j7Fc72R#m9bUKO&eRURJSiH?Xn$2}8M79CxT_Dc28B^y?fkE=|J8nF<}w?#FVit(JghA!-e;J<)TD7l6;cmq?n{#H)*zASwPwu|TUkf!@$W=_SWOr0gwT>F#|+15NgVg5o1#$aPZ$|96JMELATC;8_tKH^Si0Y!VB1v%v*$_#ZW9qr+wXm+pOC0_f@;=aOH0Kx28)1C#tmLPua1b^pVFmD%V4EPg+Z_&xiV6&$a07A+a6j_+iu%$lvXQ7{|RxAgvbj5Gl;BFlxZ+Wx$0B9Gj+#v>Y(|otV1aUWW<O9PQ5C~@eeTd#&DOJUJB?&l_CEc;Ck{e?fk`K3f_%wFJDX@1ts8r3?Telax`h_ghtTO%k)|(=VVb(Qs909&;twiewrvmxy%u0B&=ve9V$-kSlA$y)w(t9KVa>_kRU5gG6`WPt?uraeVK3`&mV<zaV&0B-MbQ}&nhC`JVE<+X7A5U%Nfi)aKn{`2fAB2d54RYFtJu)IP|jmfyn&s67x*fs65%EtC8mPRHGwqk_d^Qjzo6EJxo-U8hjU5MSHxD%-?qPaC|m7I%Y4wTq^vz0FjnMzM%-lvQJL@Gry0C=q1Yaj3!S0*czD<xmV4Q6+$hQ4wKs<Mpfp0?In*Q{G=Op%J=9d7p4cZJu!(Z9;`GxHIRjI-9SP|>nqOKujRRv6ZW6qC7};B!l`rnLzB$&x<I7L{)#q$XxXz?wiJP>?jo%6j*g|1CDM)QoD}jlivq8La(f3n{PU2R<h(;%Y{wp}awsub^wH%2&Li#`0IxL>)HRYYZtOW$+_q$P8z0pqKPrjAD7q9$I!P(jJ9waWF06@OLsOTY`N64C_QRy)Q{oLMj<9KK2yk;SI~1(a|MjaM(;<iJShhqA#lQ@T?z<vORR5oY@)PWs<r$Hrj8w=)4sL-?hL1)4#QzCgZ7f`{4G%t-bo0g8fuXpRRR~M55CiHFq0^1n_KIWg9b|)JOzECpW+O@c<sf}>xvF=0Wl|28rw?8K9?<eDDC&{PTfOeR&V2%60BgU=h%&daF-fRWfxOj2s$p3vnlzn)XzD?^FhLLQbHPf;)2?ZXnsoK34xj`}N9&v6aeXa+n?i!9s~ms9;;Tu1V5&)(X|6<I1XwC6akUmP5S^w&=`++G_?5uxih$`!6@EA90g&;-FO*oMsLhhKCRiuvCn*&J2UIDIgQ23P$3cc*R-V3Fiq;W|%mq0bE)9M0P%9liM!BdsQYbXA71j(G!~&?G8hh}V&v5mU&;-<YaL3{bgDSlHF$5V{JW+62U4puFDW{1RATd3(zStRaWcUc?ESaz>@y~Z^a1L?{3JMpp2D&|H4P5B{VI%ePWC6NoDdB7240y5C5#`7>7-&E+?ej&ESpGCPJrxRQ)NGS30^FsszMn1+DK$J6%3am&7AX#8#$6lk^nC|*gcsL9KyD?}C87w$B8@8&ZNhcy7E`1bky!wAn((8d?5Tg^JR_$)S&{&oCG_gX3eu|qg@JDadJ13$7PYpuiPh5+%j`HYTeGek)ZW|Z(|FFCioRoG@HmqZN6uy?fwqh<$=8PSaN_^>E)AxgWP*ude6hY0Jqk;i8S{z8eb1B+SlTBBqgH#`wAJ^rUKih;To;lmbE!kRs_D&9J?^34e|{_CUzw3z`7X+ukuUiJ!pT56`_I_7^p+|=SjD>Cjtf~Xgrw@SLsy;kq=2z5;m~Ts1Vzfr=&(lQxxN{3;16XMdA7GenAa+`cv|V#c|2ouCI4__Bp#+XW#$PXxHDnn!FcGM9mi<^njQG;0$fkpgBg7Q4Vz2F=DKQWFmw~cZ=NsP)XFukqk%aY?;Xct-Y(qvcUI3w6*Ghi!<#*0GCaOL#ZRGrZJb~zr0GxGWIjd4xo0&(WIE+WoL3S5?Oc&<n`n&(T8Sra>3F1)d|FRa<a_xAC(yr>n#pq~WUqSRq!xP{Y+I|O^jaMI=#c|Kj^<AGa&?Kdc0i6=J;f1E=9w;^-&XRKBQ-v0jxemfdY;4ND9_|a{KPa5l{NiP`y5?sXsw*hprP3p=@9?;Dbm8u>+U=?Y(QhlH#)NqsO_L$qe#V}zz>+=5W{FdCfc6~;Iw4=?hbrY2G@w4_#X|3KLhJh?9$D$1Mhd$p@0|)SlH$|SF~Y1`D})P7O4-rb+j;*34vzgzup^X8moTQ$NFyyg31bG_o*5&<^8WOIw_2(x}r?rr)@~F7=#wEm%+WPk%3aVX-x1jE%?+k78;oo00Jg=@&`^1NH})gdZ1^v2ln+0aN~q(IDsYp$vMYQ5`vWTQ73bQE=GoJ?73jFS?D5jD(@B!CbnBlh+RydvPiR`cDy0Yu?cemz(xOhqVeG&8m6#;lM+>k^B*E?trP;*42T$yB{&Y82;rasPj`tNk6o7TW;ZV4YbmH#aW?&V>-%$4H8{;+y_{;=!ORVSO!=c_+1ck%irQvw>IB-s!vxRPo%1y08+r}G0ljBoJEr2@8=b}uIr-vT*<+Iidd*)<iPjMftfJ9?fOSTT8)FQ0yck49(^scx&`p9<3z(vTTCvobRO=BqESjRXH@wI6cQ+NqeTy_XWb`~A+b&dcablZsWuMWw;aL`7Q$D*e6ad~l;Co&$S$nz|{Dxh-<{((@7F{5p7yUgPbI;q5l1$>2_j?YZModSYCUS;eKBB-Ykz>w&hgVYY%v|0PB_kz*%7Q13FFd7aRr*Ipz{t5VD|?GFNw}Tpj5y>b&YU#yUa9>4t)RM7;1KraPQN`LD}c8-gM*~B>a@y+J2<jICRzoUvs1#d9X<Zocg|HDxC~J|xOrlTcBbNPlo5s^I1KP=#x<XVAj6xy7yoAyhB2c%&{CwD-6#nX8M7DG%7S!o^&P_9NE<n<-!t0A1-a^3{tcs(X}C~8DZhnFJWoco7iN^;=9K|8FgdKh@<#wn3OFDcgG(w=$(|XJKQ5)!Ik7cyiKRq&oc@}zj8<@YktH|2{n=RZZ7%UXhjY_AY>7BQW$-Xf7sYrL0L!Ih#f!t1KtL=^(X($?kGUT(AMEv<D@Rf&@L|KeM{?5T^(<%3BtsJ8HfcY>f^cz(4W)n9BSP7*Vr_mSuFbajE+8c+KK?ojKn7oS>^)=0H^_;iPaMfHyh)Z3_#KHPo!_|*NG{krPmVqH*xh0x#R)H}UD1%=e7$6grK~eId)6wcjz-~C`yiC;0p~hQ_#~p0CNGpDUrIBsk_kteG^8#wJQZp+{8k4GcxGFh@3nI?`JN4K3}i!Q<~ZsYk}W|URM+5IRjItO^LN-BrhW0XfCo-i8DS?m2IrVTjj(Hc)R{_%2cV>@zatgs%L6?|H++{5EAUh{mb7g~FqyRdCTlVR0vMZ2?2ILEaO4-bK?M<bz8^s$HgC<0!u@9xG~=YL{SSJYm@Lf~C=p}{6HaGH!G*~U-3BgxeI0M;oF{QjBSM<~r2Bjr1iv~3?8qhzMx^WoT#<850vye?xmNsU4@$cJT~{l#)H$o*dl%(iK6cQi8@{NQEkH6nrYckp>3g}t6i6QDOiW8=;kV-XQ`>g&^W@!vtmT$AWt|Fxj3ITmyMn4?fGAXfk<W<>ZRRdtvU?LJ?mDzD0L%k?M7fh$!`eGO2B+KwnVz9r)FPj#9~d?u7g5Q+ABWnz(Frx{5L3O2f;7!WK`LZcD0}Cvl$Im5?*Sw#j4!@H?-S1cKTt+P$*Mb2kf?R%7W`8;`DOAku7kfz5txF{-@NP60XdAA@{7niVqyf!7bQUtLPu2@8gs&*0Ooj1l3;;ExeMU;LNeIUe)y*Y-@AsZz@UNE5H)y#<aY{!^<69mJ`WEv0TR+dRCp%}C)>oq1qFnZeDbI-acC%6BfQ4i<WK?qLnMM!@9fr|yaLqZ`%5LhJ^p+QCdPMOSUSr02C{d^4mf@Bfa(84cxwCtki`!;<Kc?L>V68rTspnByH_;h?JGmsGchayV<#qrUWE#<%Rc8s4l`l2CpHhY-_8;(Kt!-NGINl?wNfs${tx?T$(`r=PUoNUOQJ_<{TOmWXZwms)<$h@@nH47-2pH6sL-J0wVtiH`$OG*y{i6=@A__lC7)Ur1UPB~e!gE0`DbbKKMdfu!-G+Z8oWjQ&woD-h^KwBD2AXS+r|wu(m5S>J)g|BB5>!vE_@lboBdKy$m!9`&{3+yXUkkn$z8u(e<$s@xI<)iL~6VhS!W|qWPD?<#il9vV$nIS#uY5LlQzOmF+IMO<b3R<H#}Zp_b%2BC2U}d9d0!~V<><ZR@##p<rR8YzWqjwv5^>bUFBFIHJUFQ`zPwXYYsV9x~6w)`lOJ9%&Z!Yt7)%70-6ERyKSkCyNAsOhSxQ3ogE3{-!(aA**Sp*)@A3?(A&yt8?;QTrLHZ+T4mOU*i;MAAYyn~DFQ@0*mH&8ip$e*IV0|Ru1v^nmzydDmDCDZEh~%e685XXWhH1$`;_#$$50;1(JEm{67~`#=<GRL3}l{`LHSOLYNe<dKd$xw_g7Ak*6~ex*DtT@5y6acYv5oJxWkK#cHl6zAEV2Bj!wH(?b=Ws*I?R=f;#GWp+v7V;=(a-^xwnN^ZA`zQnPUm{SBQ)sp@po-`Q^<F&?P^%UQJ+CLkdERm{ig)(EL*ub>bFBI3A~mfM&RlFBAMg8qp5S{2{%^W)1;p<ZUI_3q>Vz=V6<x==;tSLkyeLX*zKIMr|Lv_#CjIxU~)#k9)Gg3(qZ`WoNHp8qX7QM;QBGMLb?=-&CxJk^Y8m~#K-r@}oa%hQ)3SaU%gV?oD;+CnrN<02>dC3t-Q9f-_2baTWX1i1}H)hQ8<r8t8Rfn<Vw*iu!bhTKi<PXY9Q=^y_t(S3}-ZS2=V`I63I^Nv9VY|#|DCcqYYRuR0^OQ}_!sYkVLA!(mj<(~oBr<l`$L&?Rm5)&2<)h#af3*kMT+a_Uc3&D<n4Oljjpu;W#9m9q0u++5u|5;WJwo?8lW+P{g2&=~A3jZFhaQDj>Du5{jH7TSktrk=#9tOj>BeJ=5duS=@pOK&AARRj97|oL5{zxjQt{tuI;$NVTA^#Pc_Ev{@qod>y|C(A4Zaur2lYKl>ET%On@&c+DIo%uRKd)xz#Ld2H@8$s3`e}~*l-P0e+dV4C;Leb8dRNyfZnVTKxX6Q(i;{QaqHB$N?L>YVr>rUBt$ZH~xCSLTjLv-+uL6RB*jzXI={D5|5FuREySy573b_+}FMX-()vV5|KhfnEM*UPX_+6UDg{(DaWaRAb2A~pK_4dF%5&p12AkV=Zxox&nd_ekSy)^8XW^CGDjedT8hn7ae(?NG=;7W=h1CeM{bh6Y#sn!kCgRje_gdHSesdk8#`igGia1P_#8a2+u7=@}fqR03xQfV`8u`uWo1sv`92alQbzfe(;u!{*wlp>{{fs#o#cT(c1n3Sak=-_aPnFFt?WCW6=LTi#Ogymd55$4Ai2snLiq+&-#NdZbj2N?;JV|ZnPmSi{>osjuC0Uxaw_nYQec=CY}o+{V|kOr$5iFtlQM~I)WhO(LnV49}Gm!iTH`QLiN00J#onGpXf=+CR;lm1_-SZKE8n@>bAgzNZ7Axe}eOwfbd`>l}`==m|Ruy_OuA><XV`V};eAFns}%ocANqbK%-Bcn4%LSsfFr&9ywPAnMPu-JXdn1QV97J*JBkCayXEAdGKz!+j^2@OR0AU0(mF#vz~5#W>{)F=A{J}?CW8UQ02CbdO_ngER3AO7L^SyFK|BH$|mU9UB(X(D|+Ww?<-tL$0l#Bzc&LKPuImm=>hKJ-!?Y1E7CPIwH9%naxU^)De2S~(ShoMDR6*iiD3f!SEH71b$a*0l`HJ=e_k@SibJY+(z<`S+DHTpssv4TiCx5}TQhm9w4gZT<8<x<GJRbM;O9MF^4!`<f#?`GZL=OA6#{QQDtZ)zP%WtZ2(yRN9;`ncbWRUz6mqM52{sEV$)zI<l)YFmdpVkacEk=gGm|Xwip%FSuE-ob@@Zd}l(g46rnCQY@GK_ZTgMrYw;NdrrkG9?)7+D3Z}50VYyH;Ufu#aU#l0OfF3CJsM3Ct|(|jQ}!2&(>X@jH35smFm2nWkW%W*FlgeRG^*JZaEc2MWW_!XnlCDqg4E!_^vSY?5+K}TRHh`LA72V#MZ|PU{cbwqG~Ad9$w*FKQj_NAQ(|{qn>NvtupG==KP$2JH*(ZXw1t)F8$Lqm?=J(3Af2CIt0BmQbrxdyjTy@sogFx*oDgQ4)ZN(X4FLItBoPp*ma^hVoX<r5T$0iL;CTpUKKUBME*vdqvO$4}6fXr362!O|e$?=#xIVd%w_jh-O$&t%&eNtti$UUfN0E0((N4ffkohrVJ4ys)^I_y`{&0+TEfJ57FN5wyDcWDt5Zui78*?B#*rvZDmYTTU%@qEgF$l<Kd{nkP!w29r3HYL&_{7ZgDuYk;)ZUk$j#`VSwsMgDFRcZ2b;epU)!dFWtxP;RJ?Noq$Iz#K-(`}u&tK-y*5HaN9emf$M-vFA;3)DNEw*5cY>sRFbUqA*LtQ8kuko&!M(wZjnCwx=t5U%kK>9yWI0v<U+~0wfQbE#%YD)WC9&Dm(bEt*<Ho~+|xPk9W+)^3~UADpgYGHaemDtcsw@~)v3LH!398AIQJaJ>1T@y!#e`#}@meG{`c#b=M=Jo99ou#bJIJr;8FD!KJ0MXjvjL+eGj2*t$B5*QEdO_Q1+({O}HDgkyT5^qdHIskn3i7gQ^ft73Qvsa|ho~xlut7c5)1x8oEv2liBQ?u@uNlkA)@FNtVti|OA_{>m>_c`eq%;j7X#2!wp_;2xva86z=zi|ik}k{!{PzX<p~6@pCKBh$Uir_+(noTg!?e<H39vz3h0YsF1rj{6t$Z{rjUl^}^vb;gNczT_842V~?(7+c8Pm_To0l~+75jRJ42oHWQYBbF;J{A2ELa%pIy4&OJHYYoZj_>p2MbEsS<4gq4pjreG!;f+5aiJq20*6~Iy`dlxME)F=A;8^b-b)9r3N67S<wAqH|ADO+ggKB?rfk@Jzgt%3<=ynE2NOrL>GUG<KI9gZBL7Y1CeK@F{yrDB#;sew$m~4Q|C+jrF>M$?VBc)9w%DymBwg*-K^}(0cJ@2;#oX+cp+XJe5mV>Lq=nb23v<)GGN$cLqcH}3*F~@+tSAuIo@!{7tOnZP354d>3b{;$!E6q2wXc|k$t-kbP@?z`D(zb>I1uf<rK#PtitMe?gn)G(b^!4$9tviD@kQb4A%c#G=~%9sYVZaV-;i=-+RR+<b&vvFbgox3ax^5WM%*;vb{Q>2D*XE^m%!P266fmN)p@!9YW8Gsks)6hC?P2Moc5K#VXmH6g71TZ<D@(nf_u@A3l#Jt<}1eGl&MjMt)?iD$1E5rqM2lj!-XP5Qm69Q5zd*pqwER+SL~%gn>)-L$=F~pvAHi13w(5qb^1Ssi?7)>luFzdb<<5EY7kYWDPwO<<;}0>Xl#a%XLA8Uu#u0>!^kJZg{j2ZO!{E)Ij8lW`S;@xw1l=`M01hDyv&Kt*F`rzFDT+SleBW2u-}XFX$SS!wC8c5*vW?ru?73=cVE4r%;M*YF2SK{P9?ui4m~Y$QF(OGARu)19s;KEynmWhSOc)>WmuoVNFViTAKVQJ>$a%J5*aW=e0n7p?B~CZyUi5aBbg&Qv<dM*ab6Fh1Z)SxoRiaf2mh7IsH)6Q15cQs7LS$=ZJTGNpmiUo2H+l7nn1tT^wfiM^eX(`h}qi#q|et(F7}&mmm5nglyM9L?~Sj<4(j9o}!W}Pi7A~<Od~F8?TByq)3&itK6rrSbJe0`!~$kl7&|p9UFo8OUgbymM|c>=7~vyK9YWE?s__K9k#YK{_KL)hEZ)$m%7y&NWJ2Mx5ybeh7ujd(DonR5m?GmIG-eT6boUC0EzS7fri(OHRolBjgjmXnppuAN{?S-N`E0Sq`epn#<e!%id-nzY(f1a_jN730aI1cJ*<_aGl=9By_3MCAg~E!L>r|ajIDhZg5Xa2d~~hl;L~k9WS5Qm`vR@;1Rn^7IgI=Wg^+dh*NRG(D({B0F&78LD(K2-BL<3LgcTr28<^vT$8{zc*(xA8yI`)z=NM^MW#X7M%JJQf1RXTRm?bci;My)sI6E5UR~_TM<HAfG$!~Kc5Fq6Ky{y3NB7%j7zYa_PJ={kR*rSE)I+e8&u#i4{z^=sGSLv&%&^}$s=A-~QUQ@W#TA4;94$;m`_6UCWU%-eovlYcFfnBz0xCpl9sT}MV2TMz_?g12X>tM`^T#8e?3N;wBQOtzVHN!HjSJX&OSu4D&1+E|7O1660aVZH_Y)?*iAvXs~H}IN<7~1j;$}1ST99@2EPCVv<?t@R@9CGusy#T<d*8S#yLqwEY9HPAPe~i|-wkQ<sT5XXFn27O{Q4h&O&7Ep=iJozxCx$5FDYgEu7mPU2;NNKkH<Iv)m;(*k{ays}XCA1N(AYkm@ir`9I-<2I4nTz|eFkSrVIqyTb1F00@X9RD>&c<jsTImG@3)t8rNj&a`4N^m%>Np_7%A2~{bAL1f!nVt(zCN+YriAf%j$gE>+HF!ktUmfCY$I-#KFN>5sjmXzEUuN>A|u^rG-=0&52=|#1$7%JCyN6+7dd2zIE*9Q_b9m<QZxPEx_q@o13djc0gWTi*1h&D3FPyz!!Glk&rWQ8u#b*X4B@un)Bu)7HY_h%A%1bZP+o0RUShuD0R3#5^>s0&1;nDlVXYcAZK_7Zwg3AOzbEeKX8`J+$g)zzh4E%7HI~JvILHdm$n^p5-7eAF|A7ln0>(U^6f4S+ZnPd>%bDVinRk6qPF%5!d!Duzyk{wZKE|l=p8C#s4758umnxtIS0gDCDj05Xs1B!!pafld2@88u7r`wSV?UwcPA;OQ=BR;R^;hRx#*mH492uJHyxYiCh;|CQ>$1SD=#@Iptc@l8I0L)=!$#v8-rTPX7NCHs@EvoMUwSYhgty0#?XY^4mnU{DeeB=slYcWH8UQ`;gJm4ARm?P?KRQ>kBa)ego4DF^ODWhhnVc!4nRyrWowVBYG;ATf}5B?jG!zRfO6~{HYP+(vn+b$^jCO4)?lKMEWVN4SukzVs<N{mgG0OTpE?80{c>Ca*aOZ1QQQ^D72YF#6sE8C^PZxPG_Q`RrVtf~CNc-k<~iSqZjk<x#fC#C!2X0B%4VfYEB=H0EoEDNQtG|oDN0t8J5tp!;BmKNef(riMdV;CMVvDKmaOXNY3Ohqn{g&xC@q+lspKXr{DG5zlV8hGH$xBT(Hjv2Y4i=0(wo2&Uz5@^AoHp*7Z4#tc^BJ%>_CMNcsC%VczcCS>6VjQX=c=H|0J+*aGkhoqlcZ-QC7Yf&3uH3=kbkw$k3?9!0kYT*lkt)arhh15*#Cd4R9&kS622XJCs^jn#O8nwe=b6n*3<qxh3qUP-bkzD6NFaiFS`8L>G+38D@qt|Jr>fVibpGJO9pL6yYRTazitNU-T_bQDIhub>m4O<26u#Qz-<xw0yfRNArX_>#adYU7wLwf&>=mUCMC@tu~}i6#$|Q$r*K%{y(id3Z-p|#ZCo~#*z}T@3q;W3S#B|`^!-@6Uxjl^aZL5X|hwX>K*ImTPeI)`FdgWw!sv1`UgRu#$>)EPuiQ>f1qQCjjEG<D97(ELW??qd6Oyza?1T$p_!SJ(5|nv{x;E&g}IE~Hl%Atq(N(dsbo3XXZb<LD;}h^ryib@2Y*NN%%zaSpImG^LBc8z2SBh&Nv7iqewsvh`&6p<e}5UmIn}lz)0AIl+&{ZxT|BW83PhD0UC!OF?lW+TacXbzC5b_rMB?L>dX4mX0x>af(R{%_|Cw^89nL5w#Bl}@zDBt>O9R<&Hyp)YE<mKEAnG_DKakYm(Ms@gbjA|&7ftg*oXT8PPW_*G!(yX|;W`fL7p0v94{j7agInMDnfO*0A9LYVAo3$vEH!nGCGbIxet+lOG89->aoq9-O@nE<`1nP|7Y*S8N*#XuZ_|1a;xt^~rv|lvbh}KBNI>N7k2RKK8s+Y-i>Os>?itXbO=NKB6q`ElL#mR^e>p^tC_qsq!1>VBUJ}t)n{uMarf>z!K>OHR)pwVy5JCcIH78YswN-n<U*g#bdB<9wTMq|=E_bpk085U4g&W}|V-PH3igCNi`!NJs&R_#3kbZ}P&oErA4K-&P?rso(rY}6Lmhg1zC4kP_LTRwNwc%0vafV+s7T!$EslU`XDA6g(IkNN<J>?h3Vi-?wOAHx<icCCJ877vLmh6C|3?6&|_$JJki7HKv6-yOOtUi{fZhct2o$MCq^forIGVtm#*{V6iv?`&;|5w!@D>M#`uylB4SJ~^^aQhkq*<sS%&mk{G85ip#-hfkd(T7@u)8sbIl>^*ig4}JTX#91pYMI8@vWyFxu^5e<IX<++6Ke!bk6p=2akGpQjHOaGo0N;LA_BBYm%};<=v?t9#OSmQeaHAwp}?h91xW++S8BlB3U{zgX_g|o1hfW9I;{#qQJA;=7(dR797}(BY1A%BOQ)#sdZhe(DpRruZnYt>HO^qi8Zi3%>7(|~5S&uiFbxB9rFw+5^EWqvU<*^+5+aQN&1g3N<^x}kQe+;qRrexeq@|t#DS5tco3>e4`I%62@E8Luec9+Z(Ht5#vOFO?g{lwErw2|Cn*7C4CGd-lelZDYkZVC-(yRSJnpUF~Y#&$xMq(4tlY|ZUrj;e7UT=h_-T2Xjcu6QjBw($AI2kw(sKiE6*$t@4t(qN;Ue|kH(##IVSf?v?Q2J9b+dM1zMXkLHFcKQ;LtH!2;ay7D(+<~2jn==Lg3=sHXrF*J_<%BLHW)UPUwYO=S_Kye(v=?Dtr59oDT+wqMl=#`d?BLGNIhqbfTjpS-Ef)01vz`w;!tOR3mxWE-Cwwr@&_9!!(neI=-T62MK2jLgY=coaOi+gVUF+8!--95DT2y#sU-3p-Sq(aelpYHrqDt?F!9v0n!O#@J3AdS2E=JpymWs8e|fDGRf`^(ShyFMKoCpbv8h3UOPal^S<03ljA}xcH?jHrjf73xQk5<WRId8%(xnJFV*a`RArJwJ7VR=uxLsnhU5DKa<P~^VgSj4Ao4-mpYO=<xySCzqC4l7f3&4z+8ccMp1PnRfig&G7@vP}oGdaX31dh*-dB26`(fy4T(Lzn%DClq**5X3;@g_zRxD};$SDLd8M7@htHWpbm9}Al6wG{*VymEUvo{^T#gWrvIOeG|cq&OqHl2{E`s+|c!nQ<?;Tv;R$09&sdPn@o8h$<#+`=4P32<0FD4wIdMQmh(c)-tm)cYz!WV7R0mWdCQUXFQT_i@FUo*B$&X>?*K882rR*&EPDv=D1opImlLqs{9$MgMDi7816S4=3Y#f0)K9)CbE=BX(;+$<iSX2uN--3)7LmkHbRB1;waF?I5Vt?7J)or(=)9~USJe_K+xus1#x*73352B#wJ?#{{H|-s}vQEZhy>qI%sF8#MIt;5kUQhT_gz}WQL!mbT4<BIX0nmL3-*$e0g2RGwdI<l5}uee9TTaniY5DXjrk3Q_0Ke3tJrqueZ7wxpgYKdn3FC3C?(m1b$b>bPx6VnHu(hCbEMNgramp0oG{g)!&@NQE9n4p9qxSRT_Q|--Ngxx?v(r5`b6yJX8B!01e8=>Tk|sy03O<SZk@s`9c_{gp30N3|qmnJcvng@$MTkfPs88!Jf>F-!DR7fH4LIMUlpNrRW!?maj}SlR}~+wE)Z(ba-&e5f%x@%ju`>-TlXmRqeOi)f_z{E(m5gCjyEtT~1$D#~Q1l<{*?+iv}KZsn5{1nvEEgg`+t!DSvZ$3F6EbfxWwQd{*M1wG_i>bp9ZhT3U&8oY1<FrJRQ#Zh0cVG$-PsMqDjHpaS}s`BRUEl?X~s=Qach+Z^3or8O^qK+3i>2Q6E5&7woN48c02@C17J%{FH^v}Iy%45q8P9xs*L?TsdrKwcK4fu^&8KN;rmV!RV1V%;cff(3JWDa#~ySR0uOyobW$O05mVpZKb@(JX3tTq^AgC+UGpZRT9HePZ&UL^XiEl8quBu(t!?z@K2Q;3q56=Ui1o(~dqVA^Hph<}|+#-kXhaCNL%>xXw<FGFcc`oMOMY#{Y>!gIsKf268`L1apFD{$K4}4o3jePpg7~BbK1XhjFXlW6W~tStQ9W+YGr4P-*W7vwF`i$ze%E1e;oB4|KR%fxq)J8ahZHHL51qNx?<5TJQc{*TqH7*;qgD5D~6B6r=*FZ=W?5-xqdA-%C-;{eujJT^dbL$6YOz;R8z;E?viz13)!<NAHX__B|ik&&$hzWU@4M1rx3fN91F>X2cvp=5YIli*XvQ=&bi~Lk|LKo{v`2V!WM-i0^7-%7)Z?Ts7F$YmT#ffW#gw(O&5!AZ^0P02Aowfm;g(IyPRILqo4#CFIH$1Y`RAC{W+%3{nBIZ7koOAc&}rp+Y>46W6IuO6a4b{M1bxz<)Uf%U5L=7ZaU_*k^Q`Sc6xH?g!*bFXdXKE79m=hJ%EV@rEvF1(Hs_X*tn6Fev+;e*kyPK)v5Luh!=nyO#cQO{soL$EONAGk)t&4**eSZ)dEgbbFdDB*J@^weyEJ^bXUF#k+Gv4B~F-<GfKdwy5v6JPZJ-<@@k2IutcI%ZM~eQZGE?KTuMx3T<&4eYx%1#@Ott%ryuW00XLZ?AeJ9o`l^@oF`o(Gt5NIfPYskL-zvxw#U{Yz|4o(C+wyJR4CyeP}Omd=kG>e;ibKse_NQEiJUIiKXbUHYfzs3LAuMP398-@>^hgD=UO#(L~I{iwS1$1w=dCX$1048hEg+eP(vuLVKNE`!;vN!i?Yu32{9$l!=($+Ga4QgflO-v)o2rYD3aiJxb2tHkWAOpKxv5D9HtO$IB<p#!oEDN!&F*2H8iX90bUnUxu*os@9Mq3>1ENf`3~K}V}VjP9!)+ofngI%-XrFdNu3>&I{Gy;8Y!Jeik4?BE5lecQbG-vz06Chw|lZNYVFIxT#QxBrzs^Qsrs|@VEO&sayjUq>=TkqlD^U?(B=3G{lor)Vg_>&y|gnave>MDDnwr~3^)ONujYHV@i_iz8?GRaA^|AVDmxk7-Gw0v6Zc1<qsMTz4_?W8a-175(|=Sp0e#-|pRWUPBu<D|L~rTJDb$9uVi{~1b5Mw95eNAL%`9uW@D`RCdyo<3@U>i<22qKovs-VVB(^cJpeuY#bpmv&n1K4OOec$-Vjwex&-t0Qz}SVWUsW+4>W``kDqvj=X0C6Q>?^kK4JhP0tyBe@qEC-iky>T@&q`GelO_*w^01_DW3ON<y8Qd+okBz(lJWfd8R&kvz_iih4Mf7tX#3mSBW5N;TpO#2lL)GRz-7P^NJk{5j+&jyOOT>s&-cdZlRLc@l_D!k@l-`GPj0<F`+i>cf7jv}Az`$~ghEyemt%Vr2%1A{#jsNCOWSfemV~gDLKtB~fMGi;B+(G`Oo0v2HyX6sQ1+x-b(W81{TxI$a-7nxcyPcpk_?-J63A}T;SH}rqTJCvM&GZPdBVH8EbaNB00Cg6Za^|5ma#BfTYx=ycub`%)i04v7?RQOuzQZLzlY!7KW%Y-wh{=b@$nJzRWsxnVZPlRyW$YOl3Z5Wa|uid)xHjZw4WQai08Fd7NJ+jScH<R4dhFkSSL9}gSdsn^70JqhxjlS@^yIy-)&Bm36P+^ICZCZP3;&?&FRX17>5{@C7@QQ!bJVP1@naUPs?<>sZ`QwR`2~XUg=G}u?V9KpeUACBR^xDNZ?O(!|(D;ka=Ce`Bz*?TRvRs%NofL4_1F^#n%66h;PWWLEy?s_84teJld2)L^D2sL-9GS@JSD;D`yH9b?rTxbj)OD-jM&XMt3iI!Jnck==(rWwdlVW9zaO;;^hsxy(r2g#(n-*5d5!hD*>z90B3|L4tP$I5fmXQLEN>TNl#XNv<1XKyZu+an9oo&GNCS|RlP!g90s-LZ<w$yPLh-;NHL9TC}FZHNFpoZZhi>0K0$>OzfOvjN0$tQ(%c|?E`RnKG;^-VvvRg~?7EuURl{|h(X0$3`E*fWGu##Q0Zo2xpwjaWAzx9dgKGhnmjNdKLtLOuBQuWepa++FM(6QyUD}_6<;VJ3YcCk8iP9{Z;wEQf&1iH<?zta%c_{&atW}SoEDtSpkhW=pNonU!33O2HPP%F+m4KauRjr{JB@peg{@)^BrmaOJUv8fC9GVt%8$moiH=a09*KXhR`5IMP%Mzbu$u`-q2|4g|B$2U{AF+Di7BG;M+@8PK?2&*95iXAKHC@7|Wc*;`V_LW-HWyKLQwEM}3ZC3RmlMMX*c?ro1Py{MszcnwM}_BH81G|wxc^+4tZfijeog>1w`n!QWJ!(lbJ0pjui}KwITIF{9S-#)deYIA%?nu>5<m>C@-F#0$@3r~8R@y`6CKQkHP8lKHf;}mCKRD4C+f-JnXv&QHXKUV1hn_=TwM1;xOb1s#X<^2k33$5mzY9PWb7D`ZZ-)ZO%Vw&qbf6-^gDX%F)|jvM>A;Kd?Hc}<=g?&ou1bYmNXqpBb!=I9z6LBz$bQkb!DTC2%Au)Z1c_*h@EKAJUktIylf5sVpB$3zkQyc1U0>a4~r-)z)2t?&F%a2m<gbK8YveXv<=(Jd7^+YM=wjs4Xc?+QnRCLS0mKIi~@0UsV3ZGPml({qH7BmCgQ3%<j&zA1)Ev$#Z+1s1C%sPb^0h41)J|ObuM;Bs-tI?@=5*Ni<lLv05^g|GL^TBla8F!i0pxMdz?Q^h_xvq3nz7XbylD*t_ZpHIQo{8)2V}HX?IaS?FuBr<08N$YyvV*2d1!ynl{ZzTe*dA(Ku9}<eY<*=g2xV_o9JnPvL!L+#6MjgxyFVjpEos54N49$k6dQO@`l6)W#Jn?BIz@kH*r?=^Rqs2zDY{@@A_Aw<HMn38L#-z_wfNu6Kd=4mKO*#j7M~`#PS@I;NQyS>3JP&mfED&yATKD>gD<zaUv(-u@pHs82bAtw<r{A&*`Sgjs-+X*%;Xy!%p!@B7rNkP9pQq?=Dcj(iqovKFwqEpDt(cp*4kPpe-4Vi?h@`SdG{QB>WPR7l1O#X=5&8M#=O?cW*AP3{!>qcQOx!{}3EA#7x}BI%&!D!exGych=JT4%4vgCo*@x+o&6Ng*QH1WZhLbD?#hgcWV41MD6YcW{{*DA0<uK3!TJfbsqsr<0f-rFMp<=$wB_{PA%IV)TI=4}MfVO>Y_0`Uw$)QsBe)f->$v-bW}xwi(n1x-fT=^!HNtpU5~Uh`M)fOR-Zl0df`X!SdEoL^)4b@K@RjG4qsVXgG-6moFkjSG+#VP=M*z4}1s6!(Jos5EfAKNwLz6l-%v?&}cD`O5_XJ#tGHM2UTDM45rH2s96R{XpW@^SrE%9cRd@UN`hqU$&Rx;c3U!Zd9+EsRf=K{_e%F9<=u-S=%oPQJ<Cux`V?>g3PcD-*wtZZ74KO?uW*UMMrrX47uUdz3s3{!=AAhK)XTrhdHoF>WDS^-*XM}N*IkkA7l)l0{)NK<)lx#lkvsQ~jC@R5_<+V_^n$es?sGpXKkB_3L==pwgo(KE<EYwWaaKPRt7=*<USOwX;lqZMk5*byE=I~|W`u{n7oq?OyC!r(k{Gmb4J|*p+clO#Y(_6Ui7fPrX9-wu2u!OW6gz>k@~VBDn7aXJVlOS{QmVDZX{W=e+?&*92;fhz-(mlmq^^QSmjJ`Rv@AcuvE`nnDOPapwuF5rjbNp5YKE|q=%1r`ao^ex&XL=M4nL3-A>eB7rKC45kre)F^(v`5;O_P`0;=fQgZFmUqum5XK}9OPiE3ViL$z=7HJQHNWAhpGU}oGilpU=h#YWvr&I)M)7Z=11do0AAKS@wE6^q##vr;Lzh`O^#1?V#Q3!y;bK}gwvF}*mUH~G&L76?#%oH8cQ=sYS}sk-(M6@DRzAFAHRliltE7Egev;W>{7SGBS>GGcg+{Y_5C%2mU%GScbNGQ#hCv%8;ruJamX#lYs<>)~0Z^DL)IJjw8m2S2Fbh!Fb)>k=O?M>ZfUeepZ)@eI0-4G|Zedh6JKgR{h?ok7~@Wp_~t`UHQ@-ofc7owgV8qN$8LP9jK+#EuH5a8Rhoa)JoX{H~tt0|!<m5g4y=5YX5vtM~FJL~BK$3hMrSZ`iCUH{AGfuj>dma8Y?Z-I;g1zJb-UM@#Zd-CGAK1|u%7Ep!H7RZ~n`wX_u!Z~Nw$4Nx+Guw#-$Wgd_g`lSCTG$r)M7gos`=DW|l)L_i2>=a72IrLuyk4l7AHw+4k3C7v6G1X{%sw<0y@ez9)7ab>R1I7S}a8Y;{P*vtmY~$nm8v2K!?w6dr6pIKu10}gJV8`!fy5uS!ohkSU#SsO(*UTz1%`#r4OrY{m(dF26vL-~0ib7#JC|VQ04O~JQ(>qe0s<@GIzXnL+yfrfUq6Es*Q{-`27C0yIm~O82U$rRHyN-C%o<AqpEU;n-x?;sz`x03^>W8RKQv+Z_H+)l@We{uIm$i)d<AW`zEqx83QV=w;vEGpdygDo^5k0M2wJa(<zbndUT^JWv#FS%+(q$zCzif!Z7sZSad9jMfBTY+Q)C<5ZpJa;1b<5Yd4j^8Xu>4s?ib7QZ-F`QVWH74tU*Q0tG*aLfjp>O{yLH1eYZXg3mu2esc3V0)^z=MKK(Hta{gN@D=F)<qoWh8Zt7;tR^9<Hd3z$0yq|M^`->Jc0q~xX*Tn+t|C(;F~4`TCR0*fCiT-J{h!9;sm9=Yz-2zsy9Qfn{#1^JMXy$2QlaaT8Koq%&{T=W+HVc-~|zrle=A!DOnh;sZnK<g<ibUotdF)b{aa)^0*?EBBMsNxEx2cK#NgtY?v<9duP`wS%;Fb6Xba~pn(ye|^vl{u83WCJuYozOWl5B}%ywc8+m>8`}BqyequPWtVS<y?bBkmzDwCnu~I#pzUH4680VJw)iq$T7DgEGE90<$DJ}Se=CO0>>tR!6wKhjE-zWLKsye&>gpV%BO&F7Q3MqozoPN)8M#pS{d>TWC(#&RT<F?Ly67FCH--uipqd#A9szghK5e$6f2Dk$|W0RPukqHcdLD3Re?9){nUe_FKhNxt8B*wZD5?b7M0K5W>C^d@hd>bRncTkzn3CQ(-Orc|D?tB>8f!gwm)mbc2boH&W4I`Mr*Rht^c15T8&nVi5;}lPehQsP=3o;Z#d$K7@?OfDef8NXQV<TpY-0G?K3qzp0dks`~VkL3W27DE2JQeEAyb~8}uGY)4l|aiBq_75f<{&a9I5qL|8b-5=pLpfcSddW=I-9W7p~vEQpK3sAJykV)9<s1g@w9@p*;paA;--d&_$3fI~;mJqZu^6<sHg&2DOY!V_-sVqCqsr73P%oZrABZY!K2vwInE9xht0z<Im9l-wJJa>};`3pW@!d*%!vBv^oq@E`Y$&_O>8+-c11pHV!-IrpO^oIKTR3j6dCZ-W`Uup$u`u@CRpU-#tPf{~9NZm;CYKO$k316&iy_!H{l`^=gaBI`gJas1iDvz{*MWIp0;*G^#m*Wxbw0D}j<FAk>+VW@Bv2;+Ua^%IM$Ocid~g=ABC%|fJ__IpEj*;cY8(um>e?~j-lzJr{_zu8@SabPZ2Tsk2<dUTK{Zarrz)53=tnR)?|CN6ncMU4urZA`(qZLy0YzHu~(LC$b2U)D<Nf;2umXXh4GU?)C^zk+h`>$7fquv%UP@q-u!+kR_<d1WkuAL>2h?U{B#{@w7+W5Dr!jnSZ@vG{TJ&Bcz`(%@w;Mx4T4ntM6jpP_gqixLoa<RcBx?G-l5S>i4^!XQ%P_e7A~?AVdrxrV4f{9!tSzB-|sQD}sqquUA*_}1WkfrHwVcop1RHy`LIdj}V~0`>^F{kTn48?X(k<6zOt1TP3OG9s9l`c~z%3&||^B!vz>-i{}4HGiE%n?j!4a@Mo%t5UD#Qnh%Oc@(fR-^XmJ9W9?@r_)k%{a(q_s$A2w5<@tsP3|A@+qTwoT?@FHIJgvyPSl4w$*|excBMYK#KSNI__pP;W5!KlYYPfUf?1-K()=&tXb|HqZe`i)6xO~Q$pI>({tct?OLEKk<<S$1WUAzTgoZOlL^W;AdY*Y?(ja6(wV9N+CT`lts^mE(E}S(>h%2#q*CyWaSZByt{bve1-j!Az6BsCrK&Z+Qr)KdPqDL0zm}O2)I#=rEaZ6fuUV!Ve{Zt#mA;?djMSCwY$M@`EIL(|G=_(~(jR&3gTy4z<LtksfB!bm4WGQ?`i@#k=Au(?Q=!;k>k-l(JYsc4VT{Q)2&41tX=3eJn2^^!npp+$#Ap8B2T*ANVa=lI38@E9Df~2SRvNCVM#_+I&zQ^SlSC8Enpylaz;bX}Xuf~{nO4GKwIUTuoR-J-T0AA2xZnF@<QiBxSJs5zO4-Bpd4;4MS`Q-*NSS$|CD8W$2Pfh}5fCNSbiylw^IbRgO{KDmZH;G=%NDV1c3PHWXAqG)iW@b!+VFOmLLG$jJmIrph+#sd*76Im}Hv{l7pNvm+<BcmP3kdIa^{r&ep+Bj%$XpH?RW1nM6~O2Jw3&FM!PNgvadcV&ezR?g8&si|^aAKs;8czp(c0+|p2ptCw--Er-ea!4hywHA`bKK$K;khDRA}2bO4lhs`|mVcLYwGf!+ONLO3lLt)3mlqI@I#&_@+;*Tx-|No{<S_wRAUKPo|xr=Z2LDKJB;6JNfdVOat8s1^FtV8%5@^o8z|A{`P6A87K2kR<UB3)Ymz`ztY-n55XGonhzFpDcMBpG$Z?lDGCV9IYT2fUY6{c<SKRyCct+f-C>`gU^L(lrd~ikY6VSuy{O>TyF;Fy-3EzQXOa@1HRd?4RLmy6@7`#cAaJx`UGz$lgj0dxvS@Z7iEY8th9Q>=zs4b1NxhVuZi4e1<t?}XP5_nznffL&I7MW_Ljf^LUT>F<t&81z&%O@3^{p`|fVvju)2*#Ygzwfy2XKMwyPjjYHZs;BNV#HkyC?-TfW~8AY_VNK{C+g#0VfSsT7SaqhXIW@e>LEgvst1;V;9O`65($Ef*_<BQJj0W{48_P=yu9)%^GYZ;)R#rY-5P-hZ(YNz5!0_+m~?hDi*Edi?bzks0@5Iqxlrr`&Jq369AjThCAML+yil>94C8tP4db+H@+7Dn_mxcciDhBA;FaDz-o(JZ-<Uqy|W<fEqs(kuJ==l^mzcA^!{L~y8xc}716!V?$(@Axdr@$c!PfJLVIkbh^C{k5Z1tnzTAV^kSbH|hpk}203i343J5-J2?56^{WOO?atsNNTC`xq5-K$$*l<)Dqgd&hxdK~6F5zw(2I-kEb2vB;<tOI3+T;UOzrUdxw(Bq%;;k#{W<Mmom>%+|;uG0^@nxUHX;#T4MaPqWPE{NqNifdAx^Zi2L+B{<-h7CB%!UjmS@z%bG~^`A!@y`&aB?xKIs_*vNAN^nQEY+JO9D+Ja?>a~C&s>WOcN+X$<1`7YYIQWXvX6zz(uq)YHnx5XXpmi5LE*6!DJ+EU8d~Ba&=ntM#X4iV%6A=vP7=(N(W!MYcCrSsV5qJu6D@zJHV5|65o~z>!DCgn_!uzC@vHG)tJ4~p|a%>Ya>nj7v}71APqB7RMe9x+3p?m3byM^k5R}5=3{I%k)npkE-l8VJhr=fVf37rc;5Y^!;613GcK4%Hq+n6ZWQ;>D?|d|p0M8>qVaD-!?2MCQs4H4CJ@KSfx8zoDrZYd{v6~?VjJBv_`Omrr*e^_)J7kJC@UcKAJZgi%`*|XDJ<k599$`Hm|}JU!YS>683?m;LJc5jNHMgr)%v^t7;~!D9d;py+CRu%tMb9?!tM>kmk#!B)9(F18>%)dzNmHL4zt9dzS!0BAP{13Q`@-6cB>=531+2A^-vEv=%b0XQ6L#4eGs|V3Zzj8@cdSdVAL_Rp^~kI*n5<1XIdQshNh9;B{oC1G{XGJpnF3|1bI3srGsKWk*{^K2%~ivysef&L?}E0Za)GDYK2ldScEJb2WoF8K;vGbr6RL^wxrzLfj^dfPpnY!oky+M!g}dqMbD2@E<lL#98m_il6yEObC^58jnVF}EGc12N=~nCD4`EH-O<zV=H+C-Kr<Sg_ml!$1iXiPcO!*Y-gNVXasdP-G4k}y_>gIgoAR<Sol{mubb~3TN!*l96u{UXa8nRL`lmzMyF+NCi4j)8ObAsfGu)YU7;~fl6)Wx(8})!p<(<8;tMu1)#I+J2|KVztFHWUl2v=meG&6U#1EF0P1aC%09yghjAPmb6H^}|~Z;mZ0MOgZk_QwKLvcZnK9_k}Td|qK6;nU5{6Xl%^mKvBTL(alYie<F&>2s9cyDJhHQ8Z?m(J)$*#ouk}uWA)m4kV&AXO<d|93H-ESMN`UGs_0Z!@<GEP0bj~lgwJ^DDR#g7lZSxu2oISBVsKO8w^~uFuRs34qsA_jLC|?T5Di!IF~y|F7XYny?6s2%nxF;I5A*s0G>(SX47+xoaOF^UzmMa<O63|r4Jy8_u>S%!$a;mjYWLx=KC@pQhFX88)Al4rp8jIwA8hFEQ{CWmtog=xz-EtMb+k<OXMfZMsVNEbgl`OoA-nRRo<Ukvz{%o&sA4J4oHPjd27lQxXs*!=Y2{YQ4D!vprcZQgE5sud%XJn^0zH4=AUy+TdN+nwJZi3=|?lGsSQP+)>EN<2A#Zcsm&d^wne8W%hX%4H7{Ge)TP7ELO>iE0@S|3-{4ezS)+4ns&Ci$4#pE$VntN`)nb;RdylV|i#%tk{0R7L#tlmO;OdeUW%AgJlXj`degXs$N~7q<4<tt<i?s&%w=L;(fj6VYB7{Rc%F!<NW{9FV7?}(;&uW9<1r8Qewl1@fuXp5F5#EDR29gfzeCb~&6pR)aKdp-klh+0#r@*?|BpItrJOI##UWRX2Kd7}OeCENdIgRKde!$l{7sj#PY=|Eww6ml^HJd1l;RM$QFqS%;l#SjfXdTjPvW)o2iI-2jJ#T}DJj^|Nz-a3#LY=~$A}zjKw6^*F30HlyeZ1yJ)XCctW0a}haMdVca~c!v{AZ2_XS`Z5RR^x){cHOc^uFPOcAb>mUiV||ANj7ld)gr`7_NL`UpkS7`+1YrlxF-{r8sY~y{y%=*}39&lxEcbBFeqEceJJvDu@xn4skGOCVu##3ivylDC<G;;0{G9pcNccgyKe1B~DK9<1TQc(YMoT^CSd<kHFuV*=Id`_`WKrz=qF0PPG4XSlxg{7z8xwY6$LdP7KN1f#FIC7P-UC7N3peem+~P-TIu8_nE#TudTYJANV{g@E|qU<2*#&#CqT2#%tM5f0UFDB%<zf6CH%Bqhc__D<UF__ncQPU<{>qO~b)!Ijo!w!Xx`>;dYM*oi<EFf+)e<%}L<KD(65l@M2>TS&TVqO}yy!El#*oR@5=(KS5H<aXII;xMTKyRCMKoax7vfvWbYpx+PE<ytpZlJ!b4PNl5rkcEFVnVG6|dK|UM>oBcuPq}a|c1AF3bP<7wV7YwO;!{pcX!h?KV7JMj#Xls#FxV%nGTj(i6*5ESK)ixnwJBq%%IV*~mGx(!<K?>*KvU(xN3b6IU=aj9F1%#HkE!Q&MYRO;=MVv8G#$u!`z6Rlh4rW+a6>v*objqsHnrU+8mOLNf!)}U#=NjnVcg^Xb|GPsSaP6r`A?)H;0I^jat$Gbf$m|?DY;l9Ds#dm51fFl8KDIKVO+XG06S#$M+($L^lJq6N^vSL)VHeK7T$_V$6eF+p36RN7TdY$TofM78u@4QRi`s+nQwbo()qTLPK`mD7vV<`XbX@EnPq-79E1Kiil0rRjvG7o~XY_3~exQQz^8<jNTWc@I=Ur!)CKn%j3xLBbj5!^{7{X+YIaU_9?U2t**9AAG8Fi|)l@Vjq`t($-<?qzo1pLL|8}cmUq}iYrItG%ee5+>q)*Mr?>heJ+eyfw;!XvoS4!>OxEGj_75dv!Iz6r$)PBj*$>CP?w2qhe-%-;Yy-smiZwH$Eht3^)dy0yJ~19i1jk)N%Q^0~sbX}UNECnMA5w&!O-E^rQT|DcPMTuAbrBRl6dXjhdH#;{iSdgGfGdp7l=*-?l&B8s13&Eg4(*X=x39vBk|K+9m&nL6+E0yGuT?E~M0POiY6lAV5P9qpKfEk0hK-W0&t=>8qI>~R8uIy%xKgCdnomaZ)t1vop-9*8qeiB4}dkzT8Jpl%CzHUbYuiE}FS4opzgkXbCqq?cwCEk@AjS_Zb4<@tp=mQmWHSW}B{=t-{5=gQ#@*$XJY9~)cI0P)8B;=wSguC<?s@bU>jIBo=ZrO5;E$_tPZrXQl8Tza7WmyPrP9!)3)rgEVBbExqIErdT}%PvF-vP3>XFw;@b=8At;ZYX6M6yXBMY=?56+&4*!D$oeu;s9ikg+5fKBO3WD#VP&gicb+XgT`}rm`c)qM<z8s+l^7{x~bjs*a4D2#68gu%8CyKY)`Z%wJIWga|1!Jh`-w{+C%I-h?BbQ!f~8jy9(TsNLs-ujai!NeHhp`!<p!nf1SNxr2i$6H$UYjZOXSkn5|sh;-bH)ewsDe9&VK25M=SQfV*<IW2my6kZsRGp)HCaWQ`!XeVUG<QxJ;pVUd+2c=iM9mJ$J>Y8`3GoIx%A4>wM32>lz}3S(CVgUn^eCD9slRAEal2}^rSGU%!4J%_=A#>A{gl{L5R+DO423^7?#H7Lpo5X<6dWjfD}P6VHrIWkDTz>{gWiyibxn?m5cX~gz=4>p<x8>AkFhgJC^F2$do7@c_ww?Lj?E)3`>8dRx%o4)xJBB#&gNdqPu@_ej*(|iNks(#J=tEs>YgIEzOXR)d+4gb6ph6Tg++f2;n$u@{P)h5B8EGQViVpN{Wca>$v6x!k}o~k@e3>Zm<rJj*`h^5w0G(QWEr=VXck%af)jJh!VaCZtHJRPRiMU7V|3%EFv!&xwl4$VYsq{Nf>9^=h=o4dxLj$Dmp$8-RJ7$4AVs#=5*0a;#=5|`i7#AO;mcuRMrh}L1|a<wEzj?svfAg!sT*Ugk8DJdCfHWXUS{}|l@7nA62uo4)J)U0E9cfpKE4T7XjD8|orc8STvzaJAMyzy6>97$&GDO_@KN01t9nuZaW0lpDtn?tW%FAH=QRsN#exm|ac|97Yf)D`YCUP7M9QZou&%8BywH3hZ@567ErjL_LRwO^khimSE6JRUB77*TP>x5HSo&%}91i%km0mPm;J;#P1vlzEbIlrslhYCr6TW3|QN3Qst#ETp{8LaptW)GRCyHOWbowtHI%u{cbiL<=<vR5Kd|)L(nNRtzmCIiQN&`j5X_Q<NeGM!h`6(Q1+vEn`>gKsl&v@ab2$PQrA+Fd;QAO$jnVfpSAFZB+9hGDrzjNk_m#1n3Ft`^#~nVqSeKMNkVJlvf`(U67WtCeeo$@11oo&E)`<pTG2geFm;<Y@X~Mwg$#DY#*sM=$n~)#4jyiW<^?t6WnT@z-(|=vsuyDWw;l{Mc7yQI-#QpjHIHH4s}teNSOUun+l%vEYDW0m9O;Nhe_RH2UU}A^nQjuZw@b(y0LVnBG<B+s>|rhu!Q)TSmlil0ZGWQQwPaVhs$zOD6*6ptY1);&Zs9!E(H|HBoWaxr=-J4&d-Q#;uLX=pSp`kADVtocIS+}h!HwrW{*TkM}=J05+!?ODXJ4iMFgz^Q$W$xM6f8*q{*Rro+9&Dttg_TP$YCj*$?EqFr2olBseN+ca$&&uNt_cz@=#rbyC|H=argOUI`8aXWGsXbbyaAi56|Y*2qZ<&RZsNXsD|m<kDT|)1Jd(B=p%p3>BlHl{`Z+lm^2K*pAh$0ytp}U>!HqmvL9hx$?cY`R01kEiy4uXKxZQ?Qe&0bQMYwiX7RP>sinN6xoG1Q4A{}zIaydsy%CSzy7IFovLDAg^eJwu%V8Z*J2n?hH~?SXzF46NDbN-ifj&r>|rP#7(*S140WMpC}pMYI~ERk26qe`wfR3AB%1&o`6DtK%2Q*3e!$T5Oxq=t!kZ#c`n-N2xn9kez1rS2YK<OOm#MjZJ)AqyKFC5f3VK_f*Pt{5>!DRUP@KZsbiHD6^e%ATJ?7|zud4!T0Udq@=VqRK4bKIks-~q%C44Ggu_Y$+84gBpm<@A`CgGAE)f^>pAbfNLBNud>@v)v~vNeR0M)kHa+@dvTQ|6V<{=C{;Zqx9lct+y0p+iW!VWOfn!dI6RlFxkLjvyb1AV-pNXEyw_klb0gI@{T71dR4K@GZGW43XfnOVR(xyw$c;rD8*o${0_QYA~G1bTD_y?o50#S_e&(b3{^bBx+fY%kczfthQo$kh1O+iRhX~hA+kTTT+3X2{J<q4|}gD>-a@3oZ(pYE7S6*T?9c1aA*QPlW`a&s$1eA%h$*f5aS%bSX2Sse>B6K1q-erhsimfBf?{BucPZkEd{>+aks+ZhgP@3lx3|@f_B{rGXoZc!tj0MTr{<1{c%Z+7Y@ha16j%7T?3^yLEB}@*U+4&g=^4@gOkRs+Jl}r?p9BHy1XGU6Ka4df-x#+D%xCTHSK3Yn&7gND~6&^olD1E-=ek6svhcIcU7aLa#!p-6nNXgyJEQ485B~kFhQ6a>>Ycw>VU2pEk{x3j-mzTtn*d{efF<0Q}beYzoy|i8uHp#6Vkxqa51gQ`w|ED!>h(i!6dUX##c%E^-1LBGW_CdP7CuZ#G|Yu{cM57B^{uNjt>W+4NtUHoZU*~M&Np>{{6;XhSQx>8Pi3C1r|@gsk=GzdGtWsXDS?}PTbvnyTao^P@Z7Nq);UbqWxKj1+i^4DSEf!_CGWbTu{~jmxvMwk#2o(C}+MPsw!7I^;XbL#6&yef#{YB97EM1&Y!S6UG^fU^7PdxBVkZ)G(CWlh#m8jQBh)wt)eFM4Af#%4=Dlyg)Z4?@O@MA1Xn*4Z7S$WHxjW*7ii;&hfOJN-qPSdMsp<8krudz5_K+O)Y6@w<n>Evc&|J9LD9MR<h~dE(6IH-=u4VC+{^Lp?R+J(HA((7D9zs6GDX4R2l5Z%gs7A|TLzZ3BSdm3{0&E|z$p!|)~SPNpgii&XvvtQ?696}tx5sRBaPVvT#UVJpZ4Oon=z6VVPaZCfI2j5`%QM+LmL{#^~&NVpkc@dlm9y9*+#qZaHZCSsD#8rW7AWBGceQ=_*#?0MvEU<&<(@IqP)XI!4F}r@_|2EVXF0i1R|lv_o|nnsV6j{tjA&g(xG!|q>5+tgC&Pad9Z<8Z#5=8@b<J{So=*v0+R^x_?O2dx3NT6{D!+8%WWZ}teOh0V$BC8FBDGqIV%b;O|$UzCjLedq&6;NM27bvXP<W2w7@f7d}C3>*doD!(K$1QeTW+*xn5<(9-<vDsg~SVETU#@oF1tUX*B1lV7s!FX7XV!qV+_>9>md?k?7<UW~(5dnZ3q_i`pO-;J&adYe;k;%a2-n|I0?r^?5s3XaNLv$VYGxAV!{nF{$NH&z|*B-P+qu6XsNgl>dlk9!ZySIB2!TsaDO4N3&4)@<RhKX!@g{m`4)sds73?MDzzf=v5+rJfTn%#)+1Q1$!dHr%}OBO(pab;qt3-SR|D~e}m}sS{vN@u=-1SYhai><zHaQT1&4sM*@006h?gwI9@?ENi0Fms81k2rYQnb9is-|@<tAG<+I(c9C)zgf7@b$9=Gb}nRG=wA3yWxst~bAJ+p_C9r7Jt>}rp!T2zZ5w!uKDx&09IhLRzs+O}rEvYzb~=&$O5`30yM@)zwFi%U`;+E?RnXHRyuu#)&rjB(sqphjKk5?jcrn7zjBiqvNaXcZ|u*0;l#Rr3=`Yn%A!RGTeBoas!*DGIhKpGLqKatnJuX(&}#gT;+8IE~O!3n+ENa~(grj^>Aku8{jl`VsTcOEAlH4t@me3yzO<wkd{aIEb$!N@pxF7Xw}ph+IppEL`|3alj@8C<Jav(e0I;hs|zvE(o1xr}NJikP~<I0)@vj3Ws3OWPG_2(hjG;xV^L0>7WtfvPA~LAb~}mp$6T~P0Cyl5l^vGaoXec@>?{M9Vmlgx%!o)t)NG?3(L}sr5XnyNA!1{-*C5<(W`V!KBz*%fNQixog#;ZS1d~7l3XJR7{TyR5a=<~Z-RY`K!?c(IKkmh{|N<k)&QWN=gcZdhQmqs;2#8BGj}wTm2w!e*b?cf02Ln~M|#>Q@IlHsbiXhiV3)M!&d8n`a`BC>&eEm5M>OrZFvZd7;7Xc*m;Sz24%lg@f>-*%4O9XOrkmXWRFJ7*sF~=b*`NF94rqV6(~olBSCn#Kg#6+7mDh%DMJ|(j_z%mrLj^qFipqLtI^DWaQIO>mXt(+;$OJLLWe<~#AKJu_doVsIRFz6GE=PMUa1mEPWJq4Hi50gw!zu0UoUA<ScODKNZpu#3lb@s6LK?;k#99V$m-zsi<$%aI&krf~O9pY#W`C)F*hIkcShgo)ZRj?{`r+KH1q4NwtPMd}yw$CKs<pU_ZYY$6W68j00pSfFzgA$Tfh^0nGXo%Y%Q8lowwlV9PD!a6?PfpB6RusGWMA?5_2x&rl!|d0&-232Q|l|}zLd04p}vQPn20usvR(Ycqd&AIk{06@fTBtLWjk&K#>7U3EQE2zItTvWtmpNV;y5CgP+u5%ShOnFBo1@&6_?JDVGf~xx5l1r0}TV)c^Da61vxke)G7V7LB}ywCy+piI5{t8@dhG4YTQ#Al=k_RI~%mAvH=AD_h478wM%^P$SE|%YEI#My-pvb=_cE=g8x3cDFA-x7DIlp!>=od6pm~E%JN1{9T*wh`{ZQD%MRlu-jT!eDE-8yo7i}ij62|RFH9KQSDM`|jb3?7ln!{iLa3O6I%aQG2t`ZyL}6Dsjdr0vaz7eL-3EhVS3{)o#fk(}I$t9=rIPe65);JKeD4_9kKzn+vL)IZpv{^|rF05*?e>qs;uZZQi0H^CbP9&(S5pF`ywz-288RW4C6IvIp5`FZAA3Tzgh|BJNDCUBMudk88e%e70U*SND(ie!`A)=*q0X%!YoJte3Oh^mf=OViKd0)P3%5?z`0qUBDr5ISsf^1>W8}<-MobaZ3Q9IqOsd%8Pce`f5~+TS8!KNJ*aZ$}8%Ee}sN{$}>H0No-_0*vjSW6E0V}QXtde4cmmXez#*1#I-~;(K)gr@rtIuYFh*@mzRBe9Mf*GZWl4|x6M-JG{#iK(lQ)&=4&2$x55;tU2kp3f_4L;Cp3n<SRNp7bBpl%YSjD#MexyDkM=LE5}6en5~1OY&jB0{+LI9v3s({s3K^Hk@AFD|b@liahzQ^lGk?L+-IE~e6wpOuG`eKS`5y6w&E7NJe#-`LCqd7ot5Oc5l)aiOFHYiE^s9ihYrn!rEu6R}?qddp(6mZ~<pzyYfZr-gl-h=Y}fFqEVMg)Bc4hh}Ljf;657p%eUeJf=+fn4h-<9&|uJpz}P-MOPhx0E-8pbVA&Su%rq6ZC+~Tj%{bdr;?;mYH$qF#)jYG`jP_&dQF4vpJDDr{ht$dF=ten>&s*KB*FxX0^0T8c{WlDN!#AWQ$S`Ic&U^@FbHgd1~0kJeqZt2rKBtczZJl|(Pl?j)O)<-LxTGrAXPWYbbP?Bm*3~Bkboe=+>n^iAVaz4GjKX$G;q$&BNXf2$lHH=c|_yCgdmqG2C$SGLSlzWg53|T=_TK6ft--`&t!2pIBAN=kd|10X%n(Iu<-G~YiL`5v7Kjk9f)~QGyg4R8b?1f-~zrK0c<rX1ORiZNM0ZQoq|MJTgYN&8(*#i=u#@@2N&hMiXB0WZE)p<*;qkBx{yAzf4i=_nGC+4EVtUiN-FBCY1X1s&V#~}08S>wi{{@>&l-+E@*YMi+XWv}h_^RWRMO>^*o^3QL9<|sz4;)j1Ee1Q%}9D=O)41$E*eFdbN!mL)m|JG3soWstC=XZ;N-x&7(MHsV6ss`Ix7h5#zJXesIwmG)pAG9XKck7JDJ9`geoNHftYP24&p*Fs5o=uJ>~l@_)@06>|<hMC1+%WfR*G+Y@`UA@*ZM+)M0C2%y=qUUWZPzLa~z66Y}Ve0Ck-HSE6ddJMJL%HzK!!eE5O7Q1e5Td(_PV@!#o4ie`WzRArRis1XD)<juCB%`$w}SYW&F)H^yBb%YLTXvZ?`9nLZ6u9rBCBn{+!FGB<-FL3KrvMC+=(&cAMgbVhw9oXnyu7zmk8X4hz@#sXQpL0-xT!3NdAIP`N8kIfU4Xz`1C~NWn$?g{E&4-k6WbFP^1pCS=nYPW$C1BuE{`*OqZM_oU?JdBg&QJhIt|;}zQ{w@S$x$x}s71mcF1?COOK3Zs5MGe<eTZL7i9@@jf--wMH%GLqW3x>=!4P>W<+lM6ue-<wl*uqhJHnE`unXEnhr~@7sjpbXNO|$`pu;^!egb^BCO9NB&p`WiA@IGb?(+*bKe!2pb!VPLVr9BTwaJfYLxb#h$lhy^v<6u3di~&~1cO6rHrk+yWr%Fxw5hdosxQUoY(Sg}sGS5)^H21y_?PxCRx*&f@GKrTj6+NW4Shlxi|b9?w#YfIzJ$V*Uzy7JQ6?&6lb|g2%hp>jj-v%`@E<^)KUs=i=RA1q6Jcp554l$hv4;R{5pG(U=;Kf-y7Bn+4^D-Wx!IYhx=)IkZlAEQp2c;PyGG^T|CI?r)-EWb44qApFv(XZe9@oifetTFTL95!w`XhbOSxgr+tCNonI)?6R^$hT-cyrSJnX%K13I+<1v5D{aQO8w%GK&|z8%c~=2^KvCeXPWWI&D}cWrV=ZYB^`@K|7E3*dvIB;6-V@+zCm6`3$~AZ*eww_K;sCqBgA&aPc|4rQ}Pg=ss?$fWmagoNGVBb1032QMj_>WhT*@l+s=`rw*$8gf>JQUZ$o*@u(Qh+L%O7EsZSsS_7_s<cEi*P+<kuZ-zTa|OHq7iEWX`PCgy_Q-KB{&%o+B3r0W5w=@rbp4@=Jg(?bismiwO@ykDQG9vsycO@=(Zct9#m|q*{<<4)1tf`D(_aL*jOzl6qtJj%gkA+LfN%g~af{=GrP}1YVY$<|O|Y%-Yy(f#j^BE3yx|$p!%fgMjz58~16rm~_=7cy7l&V+9M{N(8m3EETXY%C--Z}WlktUyZ6i%WP3d^;>{*9pIC@1Z?X>F}6%R*-iQ<V=f{)}L4@5Di_;|D3+`mEVr&X>Bps}g?v>rl;(eStRcGkc3DY3z|%8kYHPseg2$5epi+<<$1BofbBs#8LZponJ69)?D=C;~<0V}cx@b&e(AP?<7)E{q0h!$n-UASl|i1yb_I1vWfAsBX6w3eX1|NwQ!~&}&hj4bm2JV8^Tonna<7zv_vACdzN>7vjO<Lm+?m08cy(gEWB;akZ#*1>%TS;3vK-^+MJZ{NH^sLkupXS2@CY91~MLU%}aO1je*#HcKkWY!14#zuo3Hoji0D$D-%NhC6@ev%qY~^&3okn%4+zO%q2T4aWe)wS-_C1MsG9FixQQc(xk^47;S|2K;tcd1OXq1@xe{rDi9WLLf%CjL9eY9f2ATU!RkTVo9l|eEnY({gVx1VTpH>=EJ}C3D_dv2cE4&h%Fa;9U+ggFz?{Cw@mt02pbi4%;ch1Ivg`0u?w<6RC-kjznX0Qk*00%yCBRgBs^ru5@U+?nmLxeTbNQ5>!LvT(xgK%E6M)H2$JYmRt-Sy3F@4ub9TgJ!;C})%dEPdIfyBVD*qYwU5u0P1i=s~WC1O(GeHYmEaDw+PGr1GM8PJ$iJf*(I5u0j08#xN#~oP0)PEOWoig@y`8fdYrl3i%oc2Aq+u^euD5Vf;;*$;Rfvz@jK51h@?4?84;<Lw8F>N0*+Llm}SgF|yAtf>(DS&|TL(%aFOOEex8vlnPU94;g8}<f7lwl8Bp<Y{j9D5xtzk71mCsoe?(qkd!W!}La>t(4skI;w|Ty+GBSP4E-@NUNG%)mGB3_K@AY8|QoG&&N1qJ$rCmwldd`58>YtTCw35|U<!qZxu;+vbQd8mhvJQ0Z|@4fw~TOlT>kOi8AcMDDb=5ryn#2A<D29}S@c`vb27SCjFV?sVynp9EP-jkA&)Ka{NG(^%qsb~&7mio@whO?r})VKcUZv*2OEixZj?overLkU;|mg}?N_u&A)0puo5+NClJ=hA<X9ocv?0k{)fy6YtGtOXlG7WLLG@*qXH*lC5Y}*8t{1_x|d{Pqb~)^eEds?QW0Gx*&gb*A?kpM{_)5u(~QA?XDPSq!L9{Y1l_KU7Lvy{%{-;8`bjhRsCojT_vj35hF%ath%a1n{*4hisf{5M8zPzic1BqR~5?Y2n!1#4!Ke5{(Dx&YF9~>g~6<slJloG)7;fIN^$Nom=cZ%YdVhXF!@$>aYV*AzO{8#t987_8L6}7m4WottWeeL#{<Ntc3@x;*ui-!{yFF2bYwCfkz(ns`J8S;7Ib%2HH4`p7w*GUJtYo=+R(tE!R_eikTw=i?>aV-BI(%AlcT%l6z+8EBMsjtZ-h@<`qq3?3%bieq%_3|pNF(1X`Zi7odqFvv_Y8qsFhE>ys|hav0)OLsG+*Sj+UdVHn;8T?~>(fF{4pzC}%?or~G!3X^f9T=d_z)<fm@Rk1j&j3}1Xl=Y!52UwV^#Q|D4@hx(?*A+apl-O-y~HZ|<m{OEKTCDVOx`uq2$QMz1qmy=HB*-M|w=j}5?^V28Y=}sA;jFFjEWbiPO-%kIV=SC_y#`piCY+oopK7S77C8NSap`*iTxX2y}h$MvrzQ<m=I*D8cwQ+9Z*!VC80>atACq_Ak6w{8AyIs=wD2L}X!0?DV>?kFpPK363cs6J@A&HF<4HP;$b~7-Jp15!!vw)#+9Uy5`Yc=txRkOiRL4?VL#{=a;M6I-nrvl-ONV}=mW`e84MqN+U{`EDzdQZNen_;xa1h}BC;!9$J1V@{-NtbQ-WNiMd&Zqld2zgGp*nG{E4BqGOLmu?ODMS3vU-Y=)_})8$P@)}w<PR~Q{|_N`?HE>0X2fy2r6|fbk_8R$<BZW?zX#*v$?@_W$?T_e3i~VnJLt2y-8GN+f1#W+N`C5*B{%G!av3(|_wWQXGO65eI{n3c7+>V}*s;B-$Dc7$hA{GrQ#OZ~Hhk-FzPSvaKltL4G0La2-Q#<+bKG>lxAb48-5-6nPk)i;d$MIeNl!MJl-(Tv-8+nrzWm7XJ^AhKbViRm>7)-~<OdxtWRFj_zg{_CdbiIgxt~*(kG6Zz`OB0ky9p_r&n|Yu7jc6TEZ(i5pnN9jvyn~Dm&ZEM9<|!fiVh!&0|h_E0BsqH3b&y1V!@B1{nF5)r%Pu!d0(+GY>-+8o&bSwWV6@UrqSteG;~UhZcEdr!Zwk3R2}CkIFijXZ&RmWr?!k*vYZf!4U<ty#zp%@h{e8Ih<)$wQ+rcR)ti*#Xd;BTOcxUfI3RUU`3e&V6A8^5*9JsDeK3Lu!_gDo<DU~ec64o1>xLthSUfotnijSHl^p>IQ~;n$Os&0XHLOLfs$fgG2@~F9%_VuD0T5BPi(zUXKD@!yM5p_(`bj+DKBUH>d64W*n5MDtEHqrmpeQLoHX)Qf&uES|y5IqW2Mm?UQXDp5ROYK{suRxVlC215n^u>oGa(XPC!Lc{wS*8=*GI@lMYPqW^6&P~5I#xywNE(lL+|&xwS^R}Yz(reMrnh;{Ebx}=yM7&pxpghbV_4ua&pA{RThXRTXvk3AH`miFEQu`rIp%B5z5FMGGk?;Zg)tnAtGuOvB5}A;+Wa1%E0ZbSt4d@5*xb<d2$PB9~JjHF-L^C&?qSA1;u~|fY7Lt0#G~J5-iAuVge<gU=jceTzeHZiy=Y5KnqGd9vFzA1s`a$XCF=g4-TajL?AH807Ha?1Qc?@!C*2?38#aoLjtA<IA#QdlgTs{88jgpI0CBRLUWFIfIdW|2|<L9>Dz=j9U0LG2n8d;fyju6k0&#N@rZb2z;r+zjK+JEgd^hl(11iCn+qPF4F^$rHXrXl1ViE>!YKi5J|dA1M`OeSh0{U8$zY&-9Jj<M2ov%f4l)qJ-gt=UXW=38(NNM-&V$KKTf$N}!K<j4S_q1%qN19fbCPKVlL;6grG)rtVj(-d<9Y~~A-|p`Fge_P)pIOH4m1T<DTvs8DbC$<8OD7akS0kSP<q}=xyOx=B~M6!uyR!(ncM%;$ve{*KWUUn>4-8N(rYGrJQ^<iom0YYc9xLkZ!?VyH#&F2NGC>LWVr6p;l$>m8!zUVardKQFV!n&2iU2OG45=sT_8{QXtT1R+p=lRh)(E#wQQE@1vk~2-d6?j(6lH?jtpU(&T(izQP@j6J~;!y^Z^P$*wTA)Gko~d;lBLo(#II(t_4f}WKFw$WCKrGcyCT4NZ8Qx$!N1|t5?KB1eDCqR0ZIqOrP^>V18fI6as9P8WoveLd*jpOy&<BbMMA?>VXGjvviLB8(~8)`B3b%6PR{B_n>`66b4Uf9TZ%LTYK4;R-U^>HyiDT=93}DFHhcwyxxq7q@Qghzn34fd&{L%Ze#o2a9^w+ET#cW8Iy)7#57GHsAaewd%s7rjn@?e4el>=P-4+)Zyjo&A-D6nlx$~&q0X{xTeVc9+T*J78Lq8nlhU!tL?Ig}%(g5G6l&XG@H``BGR)1=Q|LUxhwKf?old*GLEn`g*N};XLWewedTktuq8|6_tahrUYFtOu5zAR=x$EjAvV#*<<SsT>6-BbNRb7}$gFhJSS{T2r$QQK@UHeCAe9h=AqQ)4?N#zdn=ps)r$-28$`>v8m-8fjf<l(exqgIj@mv<{iBC=7!X^36xm^8V1mYP+y2CA{ws@R68sszHC2G&?}AW-Z$(J+z32Bv``+7tIC2oze2U8^m-elFR2QkOh7DV_H|Y&)OSc^BJ#bS~#xcI;-`_T}H{9x1o@3+F~jk#M%7`V&4V<>dEX%9TDscOa>4>wu=8{x)_?v->A!r1bCg%t)lIZURz8Zjx!Uto3iqRG8UDNgGqB^3*~rITUK&A!+MwtyRTBx>D}PPHX$0HIyJSARcO4MpYqARm!M!H)A)l_5n4}g6e1`s)B0QhN)8B@75~Ir@qyEFn#H41b3&UUi((7nzvRpOhal<uleD+mbT|lAJ=KQh4{!C)`KrXt5u(+)3do$tP0tOPO5xGEM)=JYAZHjT~!16EFa}Z<FWR6*NUk;)}v@Rm`n##^2}Jp>PfYn?2~an!uFP?aq=JsRMq#=V)2-$PS(>|%~d%zs%1f2C!(yZ3$qP_IgrahBGuw95D4U2$5mE^S-ehEZ{b^*Udpq~7``S}HJB=k9$ZpIc-m-FmU3EMlJ%idHTJ6ymJlh`+l%GdkdVbXDccD(QHH``qm`aM#yV2SoN9;bwWIgi^jcM)x>Hs&sw>H(lAb=14++$8@L1I))e&D^o+{mCdDW`8@*G)XeQ$Q9R%v!?+ei)ML{@6c@o>C1o#})u{W<;k=A_NiBc=b;d-`O$8_XzUKU3y@80Vxk^6SV9n<BpW?w5Y@f-4{ij`5dgcyZ_x@>BTpijN;5hF_eDs9%qj7cCz?cAmvFp1rCK*FM#K)>B8GhN&VO&XssJs=6hT%NV6>$#gcSROtaEpy0vRrVi=*bS&rWZ~?(#Qa}g3al$F1f0QIx=rp!$IG>EJB{N(|JI0nCM{fDiJ=itdD(#%mmztIWQ?4m#M=4SpL4GZ{owmbvBhvmdg|7e2eeg+78S!hb%K<xg^&e-jvFir3Z}%rc9!wcb6+TRp1&0d=ib;d1gY~2~`@N5Ltpl1Klw{!QRQHjx8zvQ`V5tvE$~a(m)K1M-lTp0|hQ*r_m>O^ZJirGe3i=iXXn<do@IeO@(L#O@!n45W00cyk&H)K{0D=gB@PG>p+Cc~xctO12i;4w|-~y|HU6{x=k;;UYtu#uh9j!Lus7&Sutx9VqCKE;|jROuU?L%{A5*w7sBO9TFuGT=T$CZ&#MTCin5m4m>)Igw-j){nfYrAsoXhdS8wR?6m+O4jv670GrY&PCXc$|>Gotx+6$-JYH<QIFpe%B5d7Cv@LwYa$0z~O6%5SNS%94<2UJ-^`a!ZD<_Y^=(<>WJ!^{9iYnC{4`ftsjq4c4gg3QeU^%)1y<P9^J*HOs_GiZaQyD=xMF}Y4qsLAJ0EfJkuzqYyjj#SEHK|M(N<@A4a(s_!~NI_y1D5%ul(`-F}2^CuRDYb~l@=rbTCuu$f(Kouw`t=IoWf?oJJ0$}n9P&gZ3lky5gh99+H3{(&AZk=K^)obi9@$4jIZFs_q6om)~~%CQ+r62?X=8mZ6MZ}vX7-kUDv>5qB)Gqrk>zu^b8czU4^X$eNu(XqK?)u!xjz?I|mc@N#h+w-&lY||G5j*!}9UmKCeQGy#fq@##IXMJ!c9QA2hKi1y+O(iy_qfWNz%#pVrZj_&r4UPi{wNk5=cU_^>wF|BxLi;$Wy|yS4CJ{U^rNt&{Pt@bZY-hLCQ6)_iR$UqzZ1y)_Zk@WB54W)-9@W(H9oA%jD8rU0F!rU?b&lF-nKXSa*#?{<=f3=u>HBlkDeu9QjDn_GTIDO4Ox2dk=cB2vk6N`$U)d2$sh1BU-pLsKl~cya%o#}X(v8gT`F347c*vlE!a|43h6)TPy$+p;OoAhmkl4>Yw*NM3yjj2HEk<e75^0hatWC95Dlbi>W>RajHlsCPI|5@DecOk6y>`#8BT3WrI^=@UY#00NZimy(4nm7s7h7$@W`|QMnIIav&HI)p|KEF}UB{i%BDMX%8fACQca=3O=^sPcVtMD->u!h1q}J-g(0+WF(PkkwdHjK7^rOxe3$<v}nn|lc_Ni)BQC~KCHN&vfE^g~%sBY*AX*7*jStl9FNjBw9m+WAt<F0pl8jNI)UVpSHb8Ji{*cDiy1Oxye#Uf)(Dl{>vu*+m3PS==-sdd+@;xvtiX=tpbf#jC6u8MoAvQfu3lj6rGpTY;<l>QjbhYu(0mh?UIWXQY?<9cmW5C;c(42aF(l2WIsH58O;p^@1|_t|D?lBIU24Qmn0_5;d1mB$06Y2Pl16LCg50kTi1B-rS=5&-}JI+H*E7#=7TNyOo3IGQC{oazJg;RqB=&m`1XDI8PL9K|xyD1rb10RW5uf&>5yqbVl@Dq7;iN3Eo&BUv*O0iEZOD6EL^Bp)jJb5(HcVql($QoU3CPQ@HjMb^_N{~Nx`_k8kXx-*p=$MB5SLMl(xlFbAigFPPP#B{FJ*{|K8u?f@LU<>^ua(Yr=E41#D*G<lg@e$o&%nqoec0_gmu%Q{IfuhzX<|4k&+^xwCEv+q~(^9fC^8KFYCAtVC4pcUsIv1Jld53(lfjE1C&1lI;>SssfG1P!P!b33xS{aAa4d<XC(jGqI?qtJ?(vU?g*k5H`iL0;kMj|ZA_MEvy6tsd!j>Nd;D-d=-XH1WQ5wROn7|o};8!_9?&}A~f1MiamGFP;ynf<#h@+ySR9IIj$;8$1TY87HWuLafUQD8PjT#_m2%&Sxk2^gF`&?Z+}Pm@usax4ksMA94RVJFELiMB_cm>}5Vb`x{~L-dKI$&dj~?IN*wrTMo4KY_$Q{F2&78DCVe^@T_YwzMjAy7YvwKz65&il=OukSY_)H6~kvuZro=1{!aN|J58yPCiPG0lrTV2QE4z3!q6Q-C#xmrRXZcWDcfLs<t8^3UOpciU5N#n57|3W{?M}$#6%>{$HkbLBEewfo(D-aj04+v$1j=t1(m7WJ*qSB1S6eDQaqWaPKU0U>dQT$rg2PWO7>H)5BQ?GOXYJWBne;iuqZqaHErtJ>hz+5ko?u&Y1zzD~7L!k8Q>X$cV!UCQDnojL$*F@e5R@ndp?nG@C&mC#LG+jg}UM2T-^Dedr+*>+kv|jp!xj?b2QWa@YFbV&-JuXpuPrfjS+=Qb2#!!=jU4g)zJ>>_L09!%=Eq{Hme;7-<ji@!LSh;@67-Tz$tWO$y8SM3m3ZtNO=Dl`AE(H}4b%8@H;;y{W`SIrlM@zZ9^GfR;z&i|I1pSquK|>XI$+?#C231y4S2mmVS!RCu`by>RsvQfD<{!p4onxvj&swGFpA2Uk%bHHzi<XrhSqEjkH5<rE$fLgAq_D<3mxid6@u{lWHF;O;|{BAb^Y9g!hT6hpq^%_Q5a+N=Yi#OpY$BZL$Y0HeE(#3(Nl%RRXB3#^Gyln_7<T$*sx(r42F#$W_6tFUs(xpQ4Gt}PyR`$4lB$#XiJq{Heru*7p|kK8n)x2ZPC1`>uf(K2d8Z)9$rE$+O%F)94LZ!VOYv|#vRdZ(t(+2_Q6N?~oU2=7Ya2(_FaKET+d+I>bVbfcxUQn9jB!`)db0D_43W&6czMlXfrK*E4}UH&n#ODkSN!fYywaFcqvgDjH+hcnkc^?+lC=!1uaDEy8iG-@oI`1JJqOuukDj8w2wu$8y0l;o$lD$Kht?it+ZVujBbx6H9Yv?$9(m_VI0KnE33ENJ6KirUh1mtpN~IJ&vdBJGO<wi8qdc#jiKfw+>I$bi;uG^g^gQd(BF4+_5zip+%%3D9m4xn?VI!kdjJ*80s62crdd)V4#<h3#n*Ef)*^=nY#l83YrFy)6(BF%oopcDX?yM)q87hG-6KA4J1)(gK(uf9MGZ%w>GFC@jz#!M8Vn@<VbgDZ~G_1iLFSjpYcOW`R7(#dw0om}sQaMItbFU#UU=KxZkK8|L|%i#oB>Y>jdPjG!-S4(YDYoh%ai0y3QzmH*|~<Zoi<#va$${{0sGpn^c`L_EySdPLn-MKeqqjQG`WEiTalxG9yEey<g|7pKR9?V}3Gm#Z##lKD(u<|Yw^t$IUUg#}{NU$jQdF9qFxoWI>KA4DqhF?YW>qpY=A+}xz<wUfHn{$^;1`FGt6i!C62E*M9v1_EIsF;SFg*xWKY5?YTlJgw=tHIY}Hn0X*IG4n_YQ%qnBHJR$sbQ6Y^q<Y?chjmnm0m+9QBv2reZ1>WZkE(odP#re%vxJhDM6dyWdWNx)lsw~iTuxU&y8iYu)c}id{o-vY)G%qVk4iu&i`LUL3kH6txChyf(~|Y>f&RbhzM5iiJWys7W3^NlHRbmA9+>lxdm4p5S8OMXYaA|gPamsaDrAV=E*Y*Ck~yDWxK0<i=1j@XPNZ+%*S!}Cr$5G!;IG)r5pd3I4^hw2G^&trXN^?u;e=?tmwN>$U{0RkpPtvw=-gmNg*L;vsBfDO%Dn@oQCTnUEw0(IOyZchu-&5It*j`GuuljY5^*XmgQ&2>H}~U9C6)R?l@M?Ykj2PAKD23kn^3&!X41?&{n@nom34TC+qowODJM@S7JqaB@RhDWAHiePWL*ld$5Sz@Id3;-Qrntid-fHt!7xxqpMO!neS&*xh!d4g+yz%^=A3Lq6b^u;bfbX67zam0yOpIWh*Rj5{9G`H@#ibp^vym)bTu|kGJ<szy<sH&CX$&DT_2xd6Fte7n78{F9^!d{?25jmwQ>2ctk;TFDNv-`FZIigQA$($=;EMfyyvj$XSM#D58t3PrNFOyid)v+kVF?_7dS(6JF=r$I@@C{vx1_us0w}x8$76j5dX(jz8`!7#JE53HF*d(6WHr5W2`oKb?5Mc0<b!YErX5_RT?ZCvM6$t;kyUOM<Q}t<L0S?s%&%rS^;&FacjAD$;g95xc%k#6*+>o{YUy3zNhS1yc^J<HYADPBpopf7A3S|D8#3*THWX{sr&EPUMp8&*&#`~X4U`03Y@#a^x5KJ4i9pvt_D1epp+*;75I5nf2{{YhvvRW@M{PGdLl-s5L8k1DU2zSC(2zS)09_!O$57e*Z9v^Z3wbOc<gVjq&@OK<!a1XmpuY)x&*u_**0hiuO|?K#)f*!Zfdo!(8q>u2E&$8Ozz`N$u}tN^uk!qc*#h}$!XB3kvOy7Z0hjw@ZkgT(@|f){JIq`d0>r=1=pXA<MDd`ZyZ3x13Y$0)NWE9)%$h*XC!<<T{F%`(g=GOq5K0NG53^LT4%sI^fy(KN+QM=jFDU#7ja)Y@(Fasm6MFvt7-2X%fOCYQtD`@gIs~M(=uN#ss4bgOi}5npxakZ*jKd5te&P~7)Ce)4&$T=RO|>oi&EjZDa#5n2e08O6YIUrW~zo_@uf%qa$^8vtwpoR)ZngxPaL6_rUPq)(|iU1PV>rC``%S@)_z$)TtjtQbb9vqf{JiONAT0pM!1M=io^Xi*SvYcN9I(pDX)~&ioQ@+Fbs3VE2}`SXTUz(hGSC6TsT$jOJc}f06pNwb;N1L6*nx45FW~s@n?*YNU4@t>(E8m5t*Gxjbu19yyuN1*{cqHbQ-*Hl12gl?0N`K20Z#vPZvntQ-eokrMA~LuL8zoV|tVTuHTQ60wyc@YV}rDAJPS^1))k5Fe@TZp~X}!3O;G{OAt8VVSi&{ei}*-JQyhF)l|yWL5oWBMYB9T{o*l5B8I{hfkHl^m>YngH5wD3NNDxc)>|x=Yans;(lY*{N<(eQn2l<_8L1A*e!Ya&RLYgez!`2Sz-lPHf}swNR)~41efPBR2GoJ$d$Nz1fPUb7!Yi_iaw@ZNXxD_)Tb8Y`5unr_;53GG2z#W(aU{S4bxDdTgK;F0f!f%w7eO8o9Bo2I4xFr<WEt><ki`L2BOsXhf&Wl4b?F$zlyvQ>RG4E{wLwF{hwE2##v_e#xtRMNPGN)=P-Eq#IBh#4qQnE#1uf>UODbU|;GQ455c@bsSKcv*)kR7>pSl5JNqC}s3oz&MFqM5ny$Tt)Nc6d|75DMUmI4HMyR`C@zTBn7k8`yYK(B#TWHZ~U^b(;Kliti*SeE{%0u*soC;&2u#RW}MXXfx}0@3`W@-$+XYciGAKp_%ErRj2_v8tf|k${{m2z;Q~MqBT5>=Ed3><w76>*EkWHjOpHs#>#yT&`Gks468{7uo$dgr``D@W!yZ(XI=$G2sa%O4!ODaL!@cP2Q2wbXAaf$KF1Zr=zh4hEAE@=mAODniETkZYS2Pn^&w!ZmAI)i;nEGdsxSJFACW;cuQY#jMRT%h3yv`73<!u#GZnhh5c1R4wDH4N%fMCqk0>i?Eu5!{x4BPsYvr8S4m)&|0Gvq8^Bb8S^6>FkR;3ujHi`LC*{xrdau)-J^aNLI0HJKBrf;a&ja~^eWEnVi3`r^&eNJ*@shVQKH1mI%kNfke&<k{nMc(fzS_vln<R?|1M%f_Wf|xEj-+hT_qU|pCpCNBD6~59eoZm*0O5{PPYJv0E+M%=#m$`m7b&0)kEG3Ah7U+s_~+;OM~VE;7H4Wv4SBFpPdpn{^9gq`_6V)zD@y)>xlEtUv&z#=_b#HD3?yJNBhmTk+L+!CiiAZ0xFo}b7zJ7!FQF6=f;3{vFTS93xk!o~P$}$95=J@M=E(rh^33g`^s_S=Q{eYhuj=rrZ|__X%~2OC8TRxs+RA;;P-Yisg5(ZniE3q;3(A_5i}<XSOCUVd@_(iADGY3S(|`sx52|a8`aEO-iR5zAFKB6~pyNVn%apGPskIZ$9;D{;MJtGt=O0UW;N*2+Vx+bV%7`S@aB}={N;hu$HxVLaSHWpNW`Q$mwn7xu9s?(EV>23_A2c>Hka}sOnu81XcW>lHd937yFm4`n8>|=bBz(lT8B&zsN<kswiKpv|gi<15LMZ(BDI)$&f<`fEGmEHmJ<=#_u83&2X*hDd=6>sKQ{@q(KUy~VycQrKnqlv-#K(y;aohD(y3oen-pEsF?b=A|q`oI9*z{gKr^yXnSG)eA6mM4_`j*a|S33}d3cR|N4-%xE`$xsWLv83rocN=(A&03e=K2tfl`jWGuSRRJwX2=Fry6l32%^wn|JnFpC*YCX(L<_tgQ_<0(TFOiQ|o&19f>iR*vM2L)e0{V#B~;FzDy~Pa--D6HzHjQJGn`I0{o+dvq*>qXizxrXaAE3Zjt~jI%m(?K&^$E0p;17f0Lh8&ms`pb}1RrAR<kX=GmS4&c0LDu<ef4K)=ZIwHQ?7TSefFOU#VB1j5nIpTN&)V)DRJ8E27-BhyOaTbG#pgfI6{`K6>rhvck8OBQdG*)yBBK^kcw`s4G6EQzwk&dm-@<-9`{$4S&!CCn7t+*=Lz+#wKk^3SB@dbO&gZ+!Lzngj6UjB@gZq?hKjJiQV)3!EyU`3fyA`?5>2fGFV{g8tn?8JCq>hR!}SKcqrpn?NJ`46XISqqRKSpbR$=9D1r%`jjs%b5|Ziekf&E6!?{eq$gYSRGhU?pgj{0l4|cw-dX4|-9%Vb#13h(WmK(YqP%4UqbAj@sCL9StXN5Kpk&kVym5l7UJ5NK17dem99UI<M~II52RhrIQHpa^SD+^rOk9u6Jh)<M)Hd$G)al(eRHXO0_(=?Z>~Il}iF6uTUQkP{?MY}lOFG-J7u_h4b&9qjb<8x#+0IV=L(!t~IKYfFJ~nRLNHX?PaUj3pQ?Hx61?m?Ma7q!Bt$0i58RDo(%I`g$lY39$MhZ44oUcMc#8(A<!g-mYbe<g>-w((uhO8LnhZaA$7K@VAcCh7D=iLzmG3Xg*7(KG690n3Y_@m!tbcN8<(-+%k1W^K^_lzD=SG)rc*cn?j@&k76ADQX*$B<Rc#6b_K;&tZ96zjJqKS4mKIIK-cNYs!0hL4s;`wN_nM*<~DNCkY0014kBt<VV$ePK$O;}$&=f4ad94G0kgxs@Fwu@jyLFt}cA{DXz-KN*Bv>Ro<h7liuCOQHH$!35LrGN{0_8GtPHL60@(!gTV|7RIw(y=E{qO_~!iROLUqpXm}t?XF`8P`XK~;XDySK6gHy+Hf`3xb!8<#5EZl=i;Hwn%ijWP~YTG=bA-szf%YwE-fEyZ6F_)kVj2PuWQ=?uRFyJDk&4O8SL&o*`N!V%tqatd`Py0VvPO3TKJRwYqp(+@qQDLrP7DH(_J}|=R@ks+H|l^MsLrTb39;o%Fi%*{!B%YEgtKf@CW+?^_xG&#F?F<Y^RS5BdsdfVJWBcU`wf^a6joTigUz$y0&tS8f-JU&!%-MC<(a&w41r9cVyp>m8@a+?w0P}yqx+<?(>~oDJ<ybhoAxgWB2hYiuHp*`wlP=L!pp2GLoC}9B<})6csy!Cg^KmuwTSCd}R<jrcEBQk(Qy19?WHY-fwOKzb0B7$UzciwxR(KH>?AZmkBMB<SZB+!DPEgsK`J<eYXcdj)K7$7PVgkAwB$^#hDYnM*1+)yw>NC_5qd1_Y@vj0;$RGs0IZ;qO>E<!S>Anu?9mK0#AB;*HMMiHB71HQ>{P@PHK_w;#m<1vdtp%G`1PBKR1V+&T=kg5fm6-ZUvYr2)4;F^ZkKMwJUsdWeL{UI?ai~54y%KqgNJ8h2p6Wwq_{jbWCL={*RiVvp;zt+q5?USj+Loc$kYN_!Mk7$CZ5N!$MdY@ndv{pE=2_xgx3_VYT3}>oh3R0*Grs%*IK%Atx>nR_*r$_KeEfDqab8ximNmj`=xf2u&}6djDU2o!k0ip&y&}W}jSaD7mZi)ZtmR!b!sBv@)?5g8-PI54?ponJ*j}i5HVIpd68zhtgzYZiOhx>0%@(@mtr5*+01YkuwCJv|_ep8{NV<gm*|!XrkNE*^4e4trAgv%l6q9SUy5X?yoRM1WZH}IIQ+k4r`lb0kezYXcf6Iyt7b6zv-zEp)jOu`+m{cj?htTsGXrm^-%hQYiSdCAkW_}LDx`*E@YkLbXNecWA&!4#-dzbTT8<`(Fqz+nC#~^RQQxZhAXcaJ31gDG6U4Bg7MX;WC5YMxKB^8glM-pKh}evw^q~*;;Z7;CfJq(_4a?${K$(-I(^~9W&`HU00Ur+1oTHMOEeTfoZTAzU~f$xf8QPY!6tDW)1hE^PyOar7I){6TZgN(s7=F`{7h&+B*0|yp$klEKer?stSA!5e-$K*H&N`Kj1o3J;0RQ}feQ2ytH6;*QZ@iVsBe5oIa|?7`t?#`5u>kGl)U1-+7Ga8OQGyf!y4Q>v^97n7!C||*vAmLm9MNbhqL^;Y21lJFDTz$W$T#9HC2)$g9br%@=%mywFQ+VtGVuLqi}gSfRZyeKKZ&Poh5@6%5l|YF%XL8a%d&;H&6f{+$M8e52A@{kugVXb{zpPRO6J3x<RB0e#W~&)F(Dbn4v+jBYO&m5NFyTVvn7IirFAGpV-=vDH}v4AnTm%*JZySV}6sAxVE0jrtO`;D^X-%8Dsq%S1<r9*;_)I@R)b20hTfy2Gp1=Q<_>kXWcQ5Q-hJdS9Y}Bf#g>;e*1;(BYF|?**tEVrw*A^z7<Yr#FW^H6s1tpPf=c>xPdS*{)>-u1R^XsT!CnFLtxvmj&-{N!5QBWa4=7+EtnzIlg!+CJG(Q2<Y8Ymz|1?Pv~a}kK^~S(EKjfybRxG0Km%#e9xV}X&o;4Fq*M=WM^<UZoBTCajm{QRdQc{?)WeTG_m&i?@+1OSB|OwD<*R=sUrC_rDTplrtYW)ZE?)&%f}9YTp1{gt52)z*q=HS_r?GPp%$tvqGB#MXup_4XIleC?iacabQ~YdzW9?beplz#k;@qE;$WPldo=I5?TNSEeK97SQZW*cMVLeRULd10W^ig^kia3KAz#@%zHNr%r1fw|oI~OPBodlYhqytl|EAHM958Xz*8lIh+PQSa1`hq!_-}zKOSRKWH=13h)*P~_d0c@+rt0q3!#;Qe!3*m7aB(kA#;o;)di>xjg!8D<QM|0Jnzy)2|kawvPl>&Za(!YLICDcP!M*0kOX>8P!=vG6PhUWo6qG1`?9~sK|3b+_Af9Iq1gEO)WB%%kX-nr)&rQZ0>Wsr-GnH|yd9*;`#m=t++q4^);d2C2t5`xl*kW1?j$4YG#fpBIaiyY0oi`dv1-6iO;M?W4fhJPOTEc6r(_yC9Q+gRTqa5;WuK<?;g7z`St?BtM3E1gyPrWLsUUUHX|TFs4yv+8(S;ZlqMAJ<9K7ir$-G_a)img5L6^D@l1XPKQ&SqI~pt3QI;@SPjlt*g3GYeM4|r={TsPTi1&-wW(VVK6gt6Yaw5M|N`qj^GJ0ey_P4CGf)Qs$AJpH^M{sHYP|vMpH}%+UG3}6=(>kV!yMcI=>*$55fFX%5A#uZo;)g-)~GOOT;Cvp!vhsovRUCq+|9U=~k?TMX%nOz0icvfeKo{bN&8`#^zhVvJY~OvyE!)ARRhD#Nm><-yG+rQ>8fc0m_VdDS`SISq`)vj=1kZB6GQOlVC~)Y}M`jhPQ;04hUOw2aq(&Tplzs3e9{-xw+CDl&^=1jH}-kr*orYqqlp}<aaNro){iNG_*Y6Z#I!|%Th}(PI2cVGQv=CD{tf>@V8kT$p<lvt)F7@v#nz-SLsU;&!Fn-d$Xxqt5|unY9o>f?OvzUc?(_52h!Ryr5tQn-kZ3Yl@E1DDTE<R%tfk6?Gg2!g6pxsV9_k${4SA-W`R`lCiPu(s}W{Tn&erMa7e;+q|0;I1$odU;SV)<1<!*VP7u(KzA)aZz4PNB%Auk$oF9vlsl{0(cTD2e@>;wYJ-fueG#pL!<IB^ktnIdbT*}#5JtC}C^vTq&Y=+8h3Pu76;3|b6RM9^0yyu^*s24KqG^#qMi0fFUeXD|sXc3yx<5B-8s&+nwIXyPSEgzRz>J%pn?UPC}*Jcy++jyCy*EDrrtnp;~FKagpLUo?ds%Wds<YQzN&lCX$8sBjH%Q${nM+Nge5zJb>SY}eT2xITuu-?=aS`3tcGzd0@&^4FPCKDJgQQs8)nu*YrF!sivEnTQp05wytB*iKuQH&JpNRmJTkm_};;XV(&@(52Z48^jk%{HxpH+C76LfqpYt)W>DYWeDVg!{+fKQ31j`k5BUgkRtcsP>V+H`~O#=IvJ@+j4FY9$*-kv0-Sy-Uk^C!ZsmSqM5@3{Y?Tfhz)5>D|%j^Yh{R&8Mwn=EIZO-O9n6K$^{M;Y=)t6v-}E~fOO9$AgN_>^5;??N|&Lbf$)q7|9q2T$(*Id?aHcRn(PC(w#eMSu}z$wy-*o|CUc8iDOiNuEppk3Fnsf99|lJ)PY@+k>PWht2;GRa&@vJ>QbUn`t5o0GSm1X|Z<9-Z4>B&Yznl`h$t2f>hZOJ$2^m_J-#|HufV?f$Y0BZdNwY44t}2RDq!M|8t<fTO++p5UE0B!ERNq6Be%+>+-McE2PFz^sd{?na)V20}_Q+q9)GQ@tr?a!t3F<*UQPUqRcRFE;uwQ#dja7Ag5T_~qR&QR3!goY$DXLP+^$A6Q*--|%qCIPvkGk;R6~KdOE(QCb!^mI9t%976DaXlKj!Q`Vv~75ks4u#aKM-Q$3CtAYnn8Je=?*@~ezi!<ORMARV^lEpH(P@lpiQE>H{&!KqlUK*&nqQaqy2Z@!sE~BLqJNZU!vuOyJo+MW(6BxCWCyI)QGx-p1tDh5Ap91!30HyxD5>v9U*q8JuO`NEfGA9=m&cgI1Ci$V^z?dxaR3`dM8ph`duWZa9EE)ZLP|~%W^<<au`M+95qLB(NKjY{ALM(t8)I{oDo{yhaGC2>lnyVI!ERvq&uErsfb5WK;M!hOF~Nb^je1H4+y_JHb|a(W=_)?QlV>~<;m=^%n1{7#;*WZoms9xjycI33{5l$Xwd0|Z%47Z-q5x8^tGPF7e8}dDna&^a_u60&$kNO<oeg)Y_hd~%5M;@@#spZ6pP7>ggX#LDWX2{S`Uq9-+{rnBgGTWRsBvk8<Th(lA=ylu!Dla*<x!67n{@dD^gWcbOEil#g)HqA5NC#03Fslo_45;yDaUR0bq4DTBmCa32FcYhrt&hBwQEUtjeycg+ncGw58WW`rGEcOl~&eBN!ooIW8Xgv}G?e8Ne;KFBIMd9B?<4hOd-=zs%i^YLc4~l&`&F^mJ~`YYTuXn^gYCC@hlr-i(@&w=`vi1X9R$y!1j-kTcF~ha*}?Jd+L}6u*E<)^WqG=80tV337p2%szWfc%jviFZ#O+4j9T&Z+a3=<LZ13+0Qqw5%bMa17!9It-jvO2VIlJQ|jxET83j;qlF)I)EfxV=s1SoX6xh5!a`U+pz0-NuT46fJLy%p2nA}ilValAz(iGd+lXxrOnX41J<b7OL}J?)`WY2QsRBu0Urr&(mP_apg`!XWfIC4ZzY7mzE18sc49}P}^P8?ax6bj}q8|u(V>SK3=SN5-q%Cl}r~l{NFX53Sn3m6U#~-Bh5uR_8BS+|B-AQGJ%gEQnp`V@SI@nV571wH8_|%FZM#EQ}kXD+E{!|}{3W<=~AZaf#cDK%BlHvBAJ;?G$1ytrlRizo`1Ads#cZp?jW52ENfjT^kV5gDmdP7_WFyf&c<5JOHqd*&Gxu3F|M?}<kQ4xW5Eq$(@Pi{mD`9uWkUTJvf!t{gRUqISG!zH5;1`OYnBtUM&qP_=!2x&?_YPzrQQ26p*B31&by;eS~zc2|6BvN;m)z%P{CWwM#4Ez?0F$$9Aq6zt+2XWrm>rzyIJXE+jAbj#_uVMm_8Eor^1uP)b0@+<JwL#G1ySWq`!MJguJz(jQmsS!|VW|7{rK~Xcq9-2#w>X?R6vX`k>BFzU2V`ysFMk+`sGtY0H%}4QV+tT0&QCF#bAk!Y+^`haV_6C0_>{kly_>3_A()hj0vK`v?^QQ?#H1P89jE4pz@%2Lu7cbz!zOttJOQvm+7ti)v@gHj0#-lfo<qvIASVPKD>7t9QS24^nmB@LCRQ{x`^sfv6Q#5P*1hoG{iqe<RrF-I&AE!y6hbZ@Lu_#;BVHgQ?Ih`6Jk)x!<>8b9x#`}eeO9h;29~$TVS~2VU8Gw55p2nZKVBtQ@|1JtYcWzqH}y-%G7ODY1~&q?dT&K@d8J<_pD57us&ij>^RPAshlEDI5O(TFGB3PW5XC0<IplW0MLWQeYZ!<>-g#7p2CR5Am4B22H02%mF<VKzL;CE$j&0l{(?F`&GC29~00c;9!?bXOLik+FFCSEVK^KkGrQlDVac>4>4nTwrtX2&fd<|m9JsLp%0AB;dcXe5FQ^5s0knEA&f6-jJw8bz_^aX;GzuCv^ZIduQRI00qfsSLUX+TI8H$R8t*cU71Na3~&0Zwxe#yHY@G*JbJItYh5#hIH4fipY+#v_Am*1=*RWp*)g_r-y9L41@qZo}Moi07n1F?g-?W;;a;ca6;RH$gw9tIH*9;YTpBnc@n(D6dy%@gwXs$KLgliDZw9Ffka!UdcT{UU(JPxt;YA;OSWB8stGE@341!Gr*=H5^eR&g1u@J@a3#xbeh2|4>m=Au8vv7zH|ApoX-G{fy-5LAaEF9o4{fH0bMj3W<yK~U3ArWL<?F3UU?-h{3%#8?Dtr{R4E=L>|oTQ<WIzqDC&Lcln<j*E)4X9j%~p#O8}P=s3HAHJP>qK>D7Y|Dj<VMDcCPGxg##xn{KrZK*}zQCbTZ28EuD=(y%H~=c2~nfecuazU44Fh&%vE($BG5N<@32oQwFY0AXk!W~nQS4Vb_v7(oI|_I0v|zkqX(3|j%|BK<<gPGJK;(ye7qUjPyg>L3!KX6T3@UlM4n&f|gN`6s-JvZ#(4GSD%0jaMfOYvdP6h$yKy60o8P^fI2I4h%ze&8Z^%XiM;YMF*H8MBd_kB8sMtj#2|z6oS;_wc=Z+EX@h%G|wc=T&QP6LM@)HqVul~$(BgJ(Zw4;UJyySN>Tv{!rP^s^TX1#@aYuyBV4~Dz0vpaJONM6BTgnRpX^ce;8}fBACetYQQuHb@!{g3SWO?9M|!0G4%!uFKyL>NL-`Or@8s5xcfMGGIS@@#o=oZa6&<p`QC%Hd+g5q5{+nwWiw5u^n6pfEv)F8DNbwYR%DcyEiWVg%T)N2DChxQEK8@})vT5<c4i_O?pJo0)lkQGgrb{du$}4K_a+!XwQhQQpTU$?nc^7|al_j1$AFIQVobt%1Q1A;y<zTn*9uUoY4e%Bd0;qj+3z$u5OxHj*EErh-YM!W9Fp2>w-}JRu+#qeQ7LM&VK67-W0Fl^CHe>R^4Nj1OTxWwno5DwDVkuE+(4`tfWR^S7G|VH6T3`S%kC<c!HLEHGod;E?+uXy=AJ+l%hkIqc{iVUly!}eK{`&5}M#WJ8qWendancfw&hKtXV(8gb(IM4uUv%7Aj+}~4hsdL?gZamIU|Cxtno@Y^!Oj?F-<mEE1tl)EL5|nAVh;EVQ4~}!H~fe){LG={j*yQm0xPX+_qji-C<sAA=3Xd>_3NC!bBAdE36QEEJIHlm4!r0T4$9$|0O;1S=xH5^OhkIuNty5NKL;2p;n<ALBpgC0NdwD>zZR^Z%LFb?KT&YrT>}v!5_dE18E31OtXh;9y~(I^yz}1P=V&2*j=Kbka+3u%h9ECbWFgVu*1|gN3j8@UzRTyUGT=!VX7no6n~Ra$YnZ10rs2qYC5XnFyVB~=Yn?+Iwj)0=N7UCd=4<6g=)*<yb&L)s1*<B0p{u{j<J7Fq%2yR0@P_BamLXA$l}skzIy=1uFXwj}A<r@~&Yu!dlJBAp%54ObWL1y~vtHAzLYza3GC)Ja;iAR7D_rrBz{eE(9VdnUU>A`MxX!j?q0qFQiA80HOPOpe3Zy3;REjxg)XvY$sM*#{aROP$Im-?q0A3(}w?oZ_lDQHD+fF0x316clmLrc=O3Z~n$F@0YsH!#!;tn;{$mr*QRkOuB@0+CzV_Y5PVu*8De`_lP`qRfh)}rbu!$rjoF<gvM-6sxel21HBCMFv*EZ-)c4l{)>ySS)4jEnkY&J%n>Sl{TP%?@;<y_l=5ua2~d0B|cC%BG-K>te+)g$-8sjmJwP@7CsAjK~H3UjE#-N5`7X$!fP|RlDdaIqVUGV@Iem#;xnGiJe73#0l%vY`Xol@9#vd%E9j%|H_hfSeDFN=A3yOb8jZ5J-q7Wu)%|R?@5x0NitN@@HWt47cFQDcIz+p!WSfL2i?9!P6R5(8=cjMT!!?CG1<r^xDMMh?5$;d1%mIA$l>nkUC%h!?To%jj&76&DQJQQTX%kCNf_4SnkSSJGsF`fFFTE<)Qq?Rnh%LjQFzyKJhG+0gM$j_8c(U+Imi_O(^bB}5<|9F8I~Rb1g5RTnW&U6Gag8|*MbE~jz|djQgZeJdk#Uq62SkjLv|V~i#{RL<rs%GelN^xc5$2D0-9|+B~ZL|`NXCY7&f5UU04mug0hMSs;hca4Zjq)P>o0;ET(~ui0DcrSTgKm6Jix_w+r_|xENuI`+b44n)w9*Z@Ql-sZ)|&{l)p)?bLGWwpuTk4hlcV9ua_b*Ue+*VVU{fR^v;XEXS8P|DwVp9A9H?U?Pk}-$S5NhWMYPw6x$;u?bc7Lf9^$np|{gS<v^No|9aOcSC#1S+UG}7P?f^W&kS9ovNBA9a9w1=4UNk;av{(Z_6#j=Lxm8#v1KBMbmh~0ES;;?82n#pxYVoQ)iDcz_Em>HY;-Ck1Rw}3lHkS%;ioS9Q8?0uN!BOX06fI)L6)CR33h|ROq1e&?1VQY|#-X%!~*)K|nw2HP$WBGbC574*02r`7lEx0c^Yp7_#de#KtCCVY~-}4>UV+ht$xMXK!qo<{k|cMkb<ZC7MFdX9C)`cY@Jx!sNp%;w|!wKV$%FArYXet1c{rkN-6xbww7e@-&YGwE%V?@C9HI*dl<f9XDEfh~)|xVoW1feuZqoKLnCqduhJPLigF=5MrCt_At;Fa9?0raGN&#1QbO;BDGHTzXSwVsVSdUm#@^SE;)sqW>SWdXm!K0#YF5mOZwGO+tx4Zs9CH;m+&?s)KSt=v9yvVf%~kD1KV|B%bWGAHglm~%PGld3K^*R#YQDUCrn2rHuE4}?I~p^Z6TymQ(i6+aWt3M>1k4_q*ABpK^|*8d5O7@l<t0k6_sQlzeI^O)zDp2$?b0{g-{__tTp#xz2#ZATsSNeMf&KM?a~K2)XbJd+ksYP&Dsf(Nt#w|Jhe~&h-)OM;t`PhMa1LJWlrQa#S`JLj5x6|OH}h)W~P5oBvdS`G<**B+V$e|L<04u<d&wzXJuxLZn8eQs@=IY`UJ0KQ%SrGjuO*&Y}OA(g&^=`ji6CuL#<0Q^UgU<$KpW+P6j-OYs1b+n-P!*k@0B{#?r?9B!HN7ag5CBVIAo-^dvw=&rINQzu@U4Ap!;rwx`qe;OmbWasgtC;&_aJ0syWC18pwBF@I*D0CW(s-Vkej#S81d*oG-gRY?q+Ms*g%3Fj!yCcR`-qJ@YBIM}ox1!1>jLqml3tK?k+!?23qC{hyax~yT?f-9w-TDHBRndv^(PTSV-87Hl$Hf$Pw{)WYQEVXuFpo!e82m+Kq^7`<gm^4g0mlN@jf03}Y{OR<S?EDXyYlL4o1}WN^Q%z>L`_!*EOu}XydjlLdsKMOOh#qs{Q~*@CA)hAi(9}_w+Co8OzK1B)f@qa<141xcd06D=kD0|g+G}NR|IA}XhYd;;TE`3OjEX~}9}-B1ELjq(ekV$zD^eNUPSABp586Xom=yL1p2s@r9>#O<Q;*|A2HkB$K`WB~{b)CUY)Eno{{Es0XXBF`#Y>h5V-b29pCnTt%z3wv7s5}je&0&rrr*V(XnAvMfg`Q&7y=}xA+Wlcp1`a?cu2191qSB4=ereoV=0O%5DgzV4Y~AbA=pQls*9{Jccurn7J^ar<AFkD*_W|&58TQ_!s$eZ^2&#m=qG?@Hl!}~V~6K3QImgcLY*TpV{Q<5h~NUXP__I9_97f$+S_Xew2%C<@L=x~fw!^846((k$JWrD$nrT@7Mv<`8mSEPVUW@v7hpE|?PQQlMH+;@UB^10IPAPOCCWR_TZ_pYr~n?KLUy{YTk&xoN85mr3S}M0q}kXbn{RBj`XsK+=Y<OO$L4!;uW339WrIB5a;X!a#nJqEPoyxCs6Hs7+pI@}#(rDugm@$FpVE(8@MXa$y^Vtagg?6L&e(}NU+*Sn3T-*n&?#WCtO2SC5~(2Z_V*&=o)p;(9`>I6{-)8dq#>B~eqg{XBsZ2C)!+`HCc%O83>!JYhxP<7PBbe@#s`;K5x~}ipT?{R+sk0Nuv7Apx=<sQ7sIOD$PR#?F$V&y%K$mObsBAE-nKRDM#f9fA=dp?4V2#ykN0f;!wo;cojg8v>2GHXov>QL*)O9zl@#k-oPtYhEdjv=;&{xhqf|Mxa6>k`3r|3Nf*i-hL-)Kk8-FuBS9E4lI9O>nmo@wKrm3({W6hYvBPrSzM)P2O#MY)U@N!^goQW+$A3gU$obqGAbRic8_j~QpkSmE4J17XJLiEE9W;dFZ(;B>fqcX@O$58BJ25^?=OOQjg5T;9=KH#CIU3UfZgGNKotb3F_z!1kMpz^hq5dB=P@=#m5NIG02p%^&{Dq{-qTPnb@w|q%fh(Zl-OO7^)oD{AP88eX{;cic?h5k1#*edGRc_P9-#Go9p{oL~PqN|*Mz~8yWR{+>?4hn+fD3rb@27%?l{UuD@fhGp{SxLmbOVWO|hng3vXh^yE;v^Ij4OGmZvcq-LI|Z}kkK%#A8vd8^1M!}W51;{Zy2d3gz4|HdnF;`xr{Q<=rEJ9jHUNtl_5h*X|K1ns<_4cqvJ4v4ZsyS%*)_e^x-mT5Gi3fI{6|Z%lueC$+7kFdPOl^;M8qy|>kLORPkp3g07Ry<U3R*d#W^DVl*CR=LTbGL0JRPoP&(*F6TJ?vBl*V|MsY~<5Yv03#v?HD7OLJrid>WCB&0!BfOG9yHaLSO5OqH?DLM%v)bf*tL)Is;x1x(Q=xLX&;A*y%5)lYqoRV3D4;lU8=i*T(txMzbJL5!Pi!Kj!Wd?{t%`(^NQe#lq!i{2JDxAVJ|Hx*mK~nS;=v|h;xTDl~#O#|~st+$#d~xytb^#0-=1o#_nz~#So(lx8|KL=tbe{s*(`|aoL)7PsZy0>e>PZL!m^Z%vJDO<F$0|sBlM>E$47rI5II5FF0+bp`MH^DO2P73ysZa|_Z1VMaj;FBvU?_`I6xo}~ZSrkdlpWo~KL<}esz9(JIx%OGnp_pLn;;OY?sf(GzUHzbO)AeYEDuhWi=VIvdF4i!Ewe_j_l@LLvd^VJFlmJ9DC)F1YSE8A2UmAI+I29uWOWP!zo^%8==KiHXp%8Rtcm7)oa-@`)}LD2GfI09j`eJ={_<sJ@%U>|b`!N9V|lh;vAzF8{O>d4+BbJXGfA-o1Dl<cfk_Myn&W3z5_A$<ax|QQO$c9u?ebN2mA(t`@&Th-8d>M5Ny(+_`;#WNRO3cY(~)LJy15$hI`bUwYR`aa1G{6q+}LH>>PK4`g|y|zX|#`g>nGMz>_|2VXBz+CW-QpS5Tr`;MHtn5k_nE91K5%gi6>`(RsjSMMRd(ywZ!9wA|J6YPeO#e^DK^zfe?^7vf=p=MWrk=lTqw5y+$$xLmges%fmBB-J#wTauO5ipI!|iA;biODrEO-;>J}$giUTm*j@U(4vJ+!h^WaRB3oC&D(cnUWdtd4^0h+leG@d4v$lsD;e!4!?b}vT$`WXL<1HyCM-3nCq?mD3{lOqp5TXzclcjUuXvtTG2!s&K-xSHvS}94kQ3cE=IT=!cm(cZy3C_tZhD>I=t2VDV9bpCg;i@{q;Q<jgSPOb}j<(rjr_)9`poj<enr|bltx=Na01H_X4IQRLWx#fnlyXXnAa*`vf~4tzhFiwnI~O!Q;7E?Q#Gl?TC1EAM7gI6O8hr*;xhCx0ciCR04zY>6-u9De$4sYSyTxV)<s>`MzPf~p49iIwAVaQ?4j6c*#$_f6f=I<}zd0zb3;}|eKA_VJt)ke4(v*QDE2@(t_7(en#W!^fMN(~I#Li!seaY94CE`*lwEby4y1v6>=doOsL|P^#sKiv$LWD1GXKC_#&j{PkOBzoeDCqYEoeEf;mYUdhD<IJ)J(P9}Fkvqp?BDuIb#{mpsCciK#WQ~L>6|%WncJ5Rv_U?|Drj}NslpmM`s6I5Ag&S~J2pOQ*To7(=}8D6NF{j`lLH3z^jBCbhPt0-{Rw5MmR}S`<y_0=o+62@d*e4#^VdZ`NgKHbjBPhRLeT34Eij3<;xceb4w6}t$4G^hWN{t7P6|?4Pv2TiZ4>HO8>_>;vMudDHg)p0&3wM?0<!&z$Y5kyEsv>9rmuf`l!Umtz=Y5UOFb~2Z;{(V9sjh#Xsx>H6fp^hXwvcGm_mej2)vRHO>XAcnR0Kp%0AjQX=rk7A)4eUxP%vl=nN&*0E72}=tTB|7O7l(&z<>MBWm7BDp#uP-bmSupg1$l_TY*ZWGN<0@csVT(P<03>_n%!Zls1?q_nieFWC49SfbG90~eiKSCpEp;`U!K>0GX@le(Y<fh{mdm^0gTAGEQR(8Lgrt&0=KM+|c`@_BKJ$`_}CfG2pNOQfX$zw3Mf*~Zp$dh$tzjBa`eNE5Wpk=O{|#vijz5>@!LK)`6Jb~mTI;i<YWUMj$Uc4<7U+r{bcv0-uc(HpgHD%QO4@0I?x9*t>No()6g*{=XP|M#iJ%}h}Xul0<TQoRbrSVI_7J$PBb2buNSYEHhb9Bph)l6F#@o2ltk3OQH)9vY%9ERT5$^)O5TioGI>jVkb|2dBj8we&aZ@9F;;nwwgN(6l_X{e3$HmD$sdv~B*E-5>!Z>`=jy2T2sOC`n5_jh@HjiU;@-9+iylI3gHt?32&dPBkXwTt#s1_vw!`kb4J$DDCY|Fe*DAwT)QtBPutQx(eHEnkX}Y26K1q()Pfp^$f|lw+Ewpq%hVUW(Sdw$wAmaOjW368m<R=lEP0?T%x16WtClILigrU>IO>m#MT4OCBi$!0CGrSRu!xoya*axz_Yg>Ct7+jNh?k2tlCA9nsSzTkhWDjnef+XRVzQ&Pdt(q6tNWiX%XzGi0a@E3=hKho?vpN)X*L%BY)vUaXj-3L>+}5Z8AV28u<oeA{3E~+K<B14_&j^qnt~)QBNumjm*=%kIhrX*eR7hc)CIC3vFdL_$-kccQb|&W)&GK>q&jDj?mXqMb(md=%28t@s0;bAP}i1rB#8cM803H`%-M{wC)#LfPe+;6+DN07^Cre06q@zY85v@Na@H-K`F(jBe_p9AT6i=rnOrHidtgGC^qJAYYKQwZaS;Ss&S<8OXZ|0xw(asn3Szf_C7|+WF~?p`y>6EpLb+<LC@4tv}EmmmQbR1ZGLlWM5YE;k(9JywGr|8bD$&NcCrWmRY}TJZm`g*ZiRvjJ^0Z?COGf<<@iKkToP%5<5sEi@+F{eB%%thzcMBz5|Cy$MhsU-jdVxT-!D0$GY?C;mksljuZhiyn{~*r+YX5w6`$bHdYhyE0tOcR>3_$LK7p$|H-M39FT;YA7ldUq*2FQ~#OEKXg5d-FR8#;$c+xt&RVoSoQvzl3URHr&d4f*!Fa_lcHZI8$IXWnOn9tmtY()gn3|p#YGI|2q4g{ArrmeemTHT-CS!y%LhXz~hHDat(=^n}~u4jA9C9QVq!C}fwyMw8?Vi5q57AFw4mePBO*gatzNwniGb`Jwm!D~>cWqg5s-q8>VdDk^8s(fZ)f_{bllEd}}k^(Dwh<|Arv~&2a-#ckMk{;{`C$&!8bea!7-Xt-N7W~iB<cQmdAH?{3ze&dU*D`R{d51Hnos$Kkh#(rEZaE_vUl$0TMvh3vTCe^JNq+NykuOY!m|ET&H2CMOIpAvf6KD|N(L}KF|3Dg90I<Z?3#0p|#~x2zn8yrRgyEYC?X3U18W=J&@guUX&Vds_lHK24nESq4bJg+n_nC~JHcRv?J*9Zt7h+6rkZVOhs7bx<lnS>da@<r(>Oj1CVsg-c&yF#PETpH<0ZhK6Qd*12U~)zp3{n<-5Ik?ZY|omlnUX?$P4p?ok@8tJvQxfblRasxh3i};(ECVSNB<ig!QViFh_Kr@f;3^*WqQ*LvPa+P2~o1^*TF_8*Wd#ka(TYf660$MVy+Rwuk1^gL4HZeU>F3~+Aoa^7;T{y4%~ecuH-_?U5XL1Nh*TJ`qD_O9q@WGI>NX)-!XOVWNh$pj#9Hi8~Yk7A-{wD?3ufYE2aopQMP6qyMIAe$yQKC)Zn{5RgZbUHor-CL@OiK*f@mMM;aSGJV5kpqM9ko&F*4%@(g7kC{g999s1~??jcf9<Ixr=?TJV?KciYl@cY05sme+p1UuEc)P;PzV_RTd(#<qqq;!bJDl74rwLy5CACg1*ctv*F<T<oWie3IBF$cm^=zHS}TJ2G-Ixk7o;Kh{k-rc+Qq4OC4RDxiE=lRoSgvG-+fLp=L%RwL({gFxv9%-S`4cD@wcVS|xaNhS_=PEwngvZ;1@*p<z!w==%2J1ih(>sA)<77X!1gt?10IWbCMpNcKakO0LX{GXV4rc4ak4Hm%j$--LR*j0u-Gz0M{_Wf?5KF4(O|L0TNIw&gw@(28GH2j``$W~2s;x>^32<6fkQQ|9+9a>TsQz}YI`v+yW6@zE|34CxwqQ?z3~Mbdkkk1PK-8=p=|9amRud#2JCfp^x#?SN;n?vdY9kHxn`(OVj>Srw$cZVL8q6>6@zXPG8Aw-pGMru-mj;{AMvX>Cuf%wG@}F>iy@1gv3U^5#XCgHF7CTB>9wYrVs!27(2DTR_ZN<eMdl5$|S%sg6HL1d{++vIM+70~UTYFf<Zx0=hyEhm4b?fV_++v|9`z!<I>)-;nL?$fkjeXV^=kbWz&h?~lLBNL85ac_|6pIm{3Vuu9vH7-Tsh|5g2#^;U;@$t(pAlG2PaL!!$M3_En#Td74LM#l&dVIJ1tgDhIn-&I{c@)k7IL{q%5?~aY%#?DwYvsOC9CK9yb|~U4bw=PSmJ$x3ee@Yxi&w|$nv$;ny=>&%F^q;^}O1qjkr?CbhILa3U$OXNwqf7r$#a!(gz{_h9n6D=97QJ!88l?DPb-*WS$;zQq1_13NBO+nuR&?pj8`2c(2d~Ut&G+87)I3ob`S{%GD$36NM-rg+_E-pjA5xT-py0;xkK>E$)(_6{dUjs}Q5~)$NunsnSt@;Iv41?z$iXY3F*h+N5+=j~L(yidNZ9SH1ub-);&3rT?1Xn%=jR@wX?z4#;JcZEOe18rrb{NlrBAQI$s!McY8+TK58D5*@&E$)=!gn-Vmp$wg3zl#0%=5xNR%=PhpghzW}7ef4rj5{T*&Q|Hl#3AuQBnKr#OnR?zqGamS?B46}_CHloszHbd?y_u;yY02cIXX-+Nnu=!9mZ`fs)G+u48o=Zag*sV){AD=BKdmON>CejPmRd`cJfBWG1i{?#N?36Mt27wp{klqs70}K{F<5y^yK(|$)QIZA0P%%2b@5&IwK#mc1|K*J5SgOU(dyvu>?t`A18$qZ6LJ89$&<lgJ!eRPlz%uAiuovsR}hxw7%7dUSSO@}1L>B@4iUcucSR=%<Bc{Msz+TtpmW<dz;={YksW5~QNLa%DgvLEJq+5f<_KS$v1Loo<qna2SOpSdJWZWyijbFttOBfS7`9aZKseiGCNb#fU}^rpp;;u88UCqqFcm=ZwG;uyr8ZuIJJ1DGg@KnVgqsSRmzj2w-E86%dC5u5_YYxvrm-W{fuBK7(tpG5tMXPOD-Jv%(jZj5=@7oxB;3vb0h29(mrDrZD%F{BcL~#<eM0-k)b<3N*ZeXtz7sp=^M-vCQe&8726P7K9d86T4m&+`RCb-}9`?l&2vwfqKw86J4W!!DOq^a1?4b!<ovzE`7lWe3E~phm8~yc;koyb!AG+=oGJFqMW7%)OvBEzhbuJYv*0}bCD-$t;<)bZMg^@~Qm?WO|v$@O--JXVg!LSE6Jre?G$zTId!DN6k#uqR_*kWY4S$kQu|HH<*RxSUm>mhMUV8T!(oDJiCcXn<j)7rrXxav9*hrBE?ZDdw3yAERMk%ErbnaZbM*oS9DM^Q0az#GAF6gh+Lhxe+0T(&y2h9-_ZZtC!QWeuP@T~`2m6gUc)Y=cb`4syr|k?&@L&oExvK%t0(B{;EQ6y;{tF2M_qhNC>j=#~-BS@AQ1mG|YS1BggZh=hRX2XJ^%2$~o;%GQ6*FKdb75=73P)5C^{91DQAi~v2RJZocrGmiZarOnnTcQvO)_<28D2E`!p@JFwLZ2Gp>dfgdoy`#mtn&+tsSG%JHznZrdQy_s!_>BEWFTNnP*d@=#kNo8#1E_($ZXm>LoRT%0;Y1RB>ulmMgWxMWIA0kRn3`b1F{9l75Ql98(CSc&vLtvWYb^<-K~{CTo**DB>Gqd-R9x41a<Zeta%@-Eq|-ElMyZ}VMakJV|JDxPx!!wl^U;#I+!s80A#))j0S$%-l?$5v-P{P*mgA}`3{*<5z#0~}vo2N1x*T{)zhUG}1=YBoNEyRfz<9!d6>kT+RwJVo%oRfGA$!F=Ojat(#FsSG8g8t9SC<cP^%`M!devG9Jk+*IJ~vg*>Q<{8P9$tsQ2R>}Wz31_CF6|Uy|T>f-`*hBH9*25@b#E}trVtOMKr%@-cDqDIF5}_mQ@(Sb5&lwWFtQ3IP~qe#a0MePW|Fg@N0M%3Y%cCOGNVk3_zfIf>hIXtZme73G;`I*Wmo;3*=`mFm}xjNQ#F)GGx38>0o18pW%-q`)5d{dG{c7sN!-!Ax)jD!3_Z-uwL~U;YkA#WXS7$kD0va>Bz1=F0g6pt@fNL2%O*@eeE6X8I0V_=(zmMo&K>p4GJJ3%PAmFcQVs(1tX0{EJ1Nx)?E^3{Ax2@q@t+|q0}E9*}zsTi1V4ANs%J^%k0}TbhtpH+EMO8O@xX820ceyQ{@#P?@1;43V{!9n5;!lc!##0KT4(ergW2CI|3+>w5`_S1V&57no0{qmc(T#lRl<by6e;FF#Kbay_bBue^xeDiSb_eTW>NBFB`(fh^Jz45$TBtk=5=Hv#jlIOVaK2&0rHOM|)uz)F;Bn=KVDt3gz(OFf?Ly5V!S+O%R`{dobQVAf|DTD3Q=XYTE-sy@1zc)6To=s{vVGs>ME<&HR|0P>-2}WRO8;Yi{V`3LH7?VF~GZv4@hSl(Zd-u4!<0yJh(fW#KgwvKmAx8+^QFY{1m?ZmZc*k&(xSC8Z0zP#C^c3#t(eS8*^RkohIIh1+=MJ@@IKhh-I5t$63L=-5c)5{Br|aSN*#U3{>%OI^HsYu#WP(BO#x>f$x>d-@{qpPh9`D0@nMl|AHx_O@cGcp_Qc<zTjmoFCeAw`b=6wY;vt^R*8}s?tR2=a-T?tw7e4f~GPKFduR1gr8nJ0O^@Sr$*k<KI{LrO-7H6;PkU+Itsgd$8$cp&hhe{fW%)c!#0my&Ian8hT|(tT}wuo$Et^-F|+bm5cQttD>dNPyFI{kdE!0bcL;HNMHO%AUwlJ?4pcWTK$tS?ang?wB13w4HKGVcr`A`$Vq9-R<mZIR5OQ;mQgMNZ7a4&E?Z>?BE#-*_$?MjVY|M)$7Gj80M$LjEyKNLPzRbsV|B{l-<IHI^OiQokvJXEP<7?=(O}aSd`E+v+bTTjI$se4x)JXYT>>Qv6gJz5D(z~G*ur9smQ7JlB6!2hVUD4$k^DDj+;Wk#6jBG3(%wxG&Q0AFH*tVL#hAQ={c^c<yBZ#;u%)THLj_|85gV6oS4vjaIKQJN+13U=?!||q^FT@It@m8Q~M3l&jU>SwaXnQ3oOy8X0R3Y<^@M#5W##DlgNdQ4+4C%TgaQ-*PP?Pq&9SUen@ki>@p`2G*31iqatv8B}kqdD1&e^LFIJZ#a4YuKRHBq4-x>nnsD9w?31u&cU6}XN@%8eSS_>;kL5q1sezt!HCDWV8--{1%s=GNVHA+u;hQ;R=%Jq9WaOVees2CW;jnhul3n)E8;!Y)qnkF>+4Z0!(d!0FWrMgh=vd&Jy0qe$}%2hf0i7bwLXPpum#Wq)owz-5kds}jfcv#tkI|2w-Rky*C|GzraknmuX2_L7DS>k+_j8%3SPHgOn<(xkwVAiAylLl?ZX+jKyU1T9{&-=BOKrfGLDgUO6v$Oc$AN#K8K5=FDM165w8N$;$Ah($@b3e+#`_sM%1gA={a%{hYm<Kc!pX?STNPji25-h$-2&+I0=N{P|)L@F(9lJQIdfgNbzgs0jRQ!ZoxDj5!?v0?lV9+&M3@pf{Bo+{y~YI9AFIm1*rVwjpqeC`~mEq^wJq6t(rygppejaNYAn97+%xt(V&Hvpf77sA(N8xwW_D?#TP8G#SHJ|I-()W#LpRsu9=-5-f6$)c!GrxipwSopkkx}&Bb5EXB!3?UhP!IU;Bm#iAD2KXFUber4s=s2%a@BfhwTM6_laU;6enCaT-95EhJkXq7>8H#_3$2=bX`+Fb1|GTChNm0563k7)=j;c8&MrMF0AB0wza%sMkY($de02;LH3*6V5Q=QLZ%2qEsdNJ3Fbuad1CzTpTO}n?~Br#;<L?mI4)fJEs!Y5>0GQ#+oZ1!^gE*3|rL>uuvM<BqY{6~S>3&I*L^$v6S#KT{mI<iIHNWskn9)Mj~g)odON|CH6f;HIW3mddG20nI#(r8be!m#1$C_C0F(IBADdjh3>SJig7(e0P|EV#wY8qJ|_I=ZxRcCuS=u7Dp*D;5ycq(@rjD<&B|%pBrm%Xe+3xrQ7hBkn8=X>{0XmG<SZ0U05jYS~R;p+=VLBsmQ%vjypx$kjX!<Dkx<km4$%zGi|8eU37Wj?3WoL<zbH8i9I!ndzYogYFnMy2A(@JHq_CTBDm+<|FEw7vyx0MLZ_n|Jy4EHs)#tbIYKnCcv`c#W(2Cypg6TKW_jzO<M3GWY*|<(NNl%?||co-#@l;$QnKb73b@?IxdZ`!>|#z&~KMe6fI`D@MFze>x?Cs$>&*tsCcu-1LC3hsf+k}A!o?xQG{sK1$oI<VI+2YTrgJZNln2BHS|mTa2@<MJxHtpFJX0`2-0(NxUiL=M`Y`g#Bm7o8c@vsmoKNK8%9Zt>GTjr!d+v^W&r}Mi>|He+3JxMqCSFYXqTZcpf&2EP<Lg*1NBwPeAp4m;V=Kb+04VPB9uL&V89HHQ9z$ckPjqqa$1IRk!KCALM>bwazW7rfymCR>Ht_^WOAFbQmpj$5f_L%j{D%`q=gcZosMXN7;f|yFK-kg;qDKPSC@F0To%KyI(7OO&kn&6mKT<~?8r6YS+nqjH5^F>F2K?$bb!6cn-t2Er-)R4Qqx!SvRFFO#6v=%70;~+v_od_YZhVTtm@aKqqP{IYdq5o;#H$_0?zxGj2Fe!GycjCC7ZM~Oqq>{4ML(4n_>$j8LJ8AeH>8UxE3@=?(MDU9##%|lWvXFS^|BD9L{z~AFGjrN|&9{rV)Ue?tFJ5@>&v0t^E=fyK7Q~*8Bq~oj%CK1K~!^pR$rf#8Inmubv3=d)r)@Ry}e7|2fYtCN>ps0=XRZx&SY$TGT4aXPq&DQG#sr(hODCwrT_S_%3`yeRRO!)+n+A=Bi#nwVdAaFK45gr6AZS%ck|(*}6EpB;DJpi}&94l^GkGv&}-pepILe#upR0K_g9N{;>QFwAkUuyH?_GU$BUxd6Qj?-blU1ma>bm(b>FMsgA9UnQ!3s8$=2Liy;SG?!F@;{Se@{uf;wZ2w7+d6-F2@^=F~L*A(%Bqeck(@35|kBKHKrj*uXn%~;asPh-h2uh%L)(L^pS75)j`if>-KV9PpY6mA<a8@MT`RzEycm|g-uQ30YEF-x+DqpP9-a(&WtaA1DN_j**tf$3aLe6fh~Oz*0sE{cKD2@FrdBvUC7au$CQ?`akQw@v0c`&HZ(eTyv+VJS8h{mU}0U&n!AJRJ}Bwu$DeeJPgs3~T~yEWZ_teRTuhlPNZ>!Y8=PLSP_{SL}JflY)XYMc~WM6K)C7A(s{lz)1E`?MP^u?cL<rjicNDH+dWy;ezR!5lb6jhrW=xVwOIf`r0BemF%t}Enyy&y1K{HYu=)+8l$Xko{Z$npP<NBt&6RQkxJn2!KG}k8_=yY_lWC6rv{Lq;fHdcqaKq(&bO_@;(@|V13~?=Z|58;!UQ1s#bgFf-yEP65(#_C7V+~pBfdtWfQa)T2iWVKMRLHfjDKOMh16g>`asb+ePI*3XU=cO9;nXqjE>R0v?qcMn`YAxqi*~xJ}%lwM?8b+6kto4p(|;AygC5vc2DeYn(Oc8HsN;A<qs_SQtAI-vJ=x8jCMttIB^n{hQ)$EYS^QTT7-y|>+wyJuE1P5RKq&i17nt?BDKG!pU4Vj&Ya6zrbnySgryd_2mhpAd^GjwL+ES2UFvOE*MN&5K_G8CE2=fD4&5E%W)PxChNJsLE{BSPo{~Prs}UY8XG?ACyQZKvjxM{YUtC@;_*j{^uM;fK7-dH(_crrVwy;5@H)Bhv%fxpaRnuz!Ma$u80E~H(lrp#tM*VVG!c}O}*LFNlvSt4tNtH?6blO>a4cDCcrS>u-E-MP3&P}(Jqa*FYQgu3k`n#x%Q>c4CXH>2(+0Cf#eb57GzAbGF!c3Wl3yv2-d+g&)^fkcSx@NOLI#j|M9>pG#ppy*{BWSv9-nbK}qgjVt<pp@&=FaCp#8#P1Nfd=P8+AhPQ^dy{)-?u^+*~#8Z~b3ii_{8H*D2+wTjw%793O#$F%m#4XF;t>&MoHORw`0h&rVZ>qIq65vA92-bX>9oq?_&P&*7FE-GdugAtKEuCmR-UT3ns+#=us$iGpQZlQM{2Yne6%vl;2(h)3FoC5FR%4?uU=@#6qJjU%jL!2z1{&_XNf7~mv3GTvTM$ypZ5(}<lct$TFppb+!N^#Owi?dN5>oekl}3Gf}R)2mHpWYyxhMsIs!!>Y}g7rSaDmGPsFT$7op*AlB6k?ahV!w<PdCmdyynFVf&7K>7KWU2AXP4?T{e#EujWcVjAPtfERk@7PQM+sO1PzFZ4f~XF`AE}uBt9WsRw`_X_6`imfOY#i`{z=J%{bm0x%?D|@3bV%9V8SCnS_e2+Q&6j<@nlYsowP5`eftU0WhjBQ%@2PVP%#s{__dW-<m9pmkFdH<3R{6_41=+Ud^D%6KH3&Erg!}PND2_>#wbW~7zR6yMJAQMCWXkQDYg)@a$CyxJ>fc}U6tl51`|I?NDW5ma1MMZOsVE!87sKTA-Sm78Tv%YgTapE#V+fcY*SaHWQ=|l;rJXL5yZ((#-PZ5dlL!Y<tbhqvC=lL6DU_@>5gm;B-WF^Q(yHu-f)5Jf~eSO2^yNssCj>OvR0nKoDu#rGz=X~6h#n^9W<Z*9in!3h7NGERFizR3||fG>HEd!9Yet`qQLtYI2Ikj;K8CnkE*+fp5-S5r(oK}4qLtjZ1AA%?*z93R@j60=?_(}R@t_C9hfsQbDT38W4DL$gbo(4Jev0gHb{l$5HXH(Q~T$P`baPa{i%}sIvn1@C+vP8_mtaFy!4~}>17EMU`@2#yY+Rh-AHGRPHmURzzD8|eTu<jPFn~rKgEn1|H4vt@K|~7UnHW*eH|rql08r`Q~cb{65)dOV?{nI^td>x1UNE?cU;q&x8E|6qj2D%j0}qMq?k$YMb5anApuab1l73tM8oUJ(@0CGN#Rqm<pBmO7R<<-Boepp1A$^)^i8v;G^iQw4G-#Lz11kRE8~Wb<N~DBCC8$p3W(}8c_zsP=l2vYneNaA8Z-h6JQVni@T!2xq88QQu-I`FQVrU6jH%Ox--`ybr6BK{{u5C|_)nTiuq>bnpm&dh$P^zyPcLXcL>Royz5&F)pTRbRUyxo9lmk5GPhU}d3lA328bE!u?BL!Hf79ov61syztQ(|<4kS9nnxG81Y@;7o=Z4D=Ajno~fO2KW0YHB4%)|n4UKQI?__Hjyp;Wxsh=XXFQY)@l({XB0W>Q6o0eudh_TU<y2Qxx7qWt<9S^;`bhsq2%I&Zrk0Y<=&C(nHlBVdbF2ik^K>CAFc!7;9-`{!ll4d9^#kHWO^5E#%Z_HPM6M9-Gl)F^a}!YO2&MsXf~!N#P+n%LESeh&u+3+JeN6JKKF$9NVc5PVH{zLB93QMznW9G}jzO9G;@9wifJNg_H8Lvnz-5b&KFL;ADyqa-EV*c2oQs|0Zd0fte@+Gpq}^|0;1rT2qEdW4D%&C7txJD=RT#<w4a5-0;GNhmrDN<!^%K<Xn`=MV|M^;8d6BpRSw)MxUjB*Sy53Q4?{iQY4nX<KtBQdg?mx^=lv#=#@D={(L;-4r>V^-PxoUVmDj`poSTl6?6O3i$l!H2Le?Bqaq3xBjXOBrq93xM+l`HQ5>x<i1>}l=s4XY?k=QlKIa0N;=*qSsw8ff`(pMlz+_r&jwXY4z`gHLT8lzdej2c7<p5mBps~b_V*0W23jiPVGrJhH`f%QOlDn~vB_f}Ju~;{vPuKo2_uag^?0tpFH^xBp<+lB!DAv>eAp~V4JBAg`uXDY6mQB5WZvH8Xy0U~YJc?IKD64DBt9AFjNQk9ESu)2G<Ig$*DX>hu~lh)-8BWv>s6-Gk@^W@g1WxQsR8?tvDPUXKQ{zLqt7}_)J6io22}n|ao3nfHKf2C^(jVFRbZ`EeEeO#I6V+UCM}_8<&dyUuOB|BV6(v@8RBTrh{Qb?jHJZTv<@wM^~^oQGJ^SwU}Bs#m1y9^E=U0u^KQ_!^J}R#8Xdh9Q(2nhe+Z)?1v{!9*8kFCoFsy%!S)~sm;8iwb))JD-Hti>N6O-Sgv=ZyIF(WJn5$*!IvMgs#3aFv#3L~MGX0r6h+Kkt#c)a_U|J%^58NgaA%NNAaiQ8i3ag;vwcp+R{N$*m;Vn@b2{6rttrlZX0VR2mro}r%_OR64%UuPzZwe9u;JU+<;#1^;F;5|7)xy|g;3{%73_2~DSp2mEmuSq~=|SVaPM*x6gi!zJ>*u%647RfqzXa#Uap0Wi7j}dlV=s=2p+to}Nq<@<u^`O4;M0wX4Uq+CDL!Y1Htz}@Z$LUhs$|wDR_k>52VUkoxMwcaN(&UF_3WtahF}pQho9x&9cFs+QjnldXtBR_CU+W)$G-<cB6)$vl;HVe-;Tntp}RznM0{}&N`keE8i<ye2`UkeRIgrB{|sTIW5qVKI4OR#OUn-08&_*ObGJU^!E2rwlgMY6b=rxaQ-k9&7Gcl>YzP-itDGAzh?%oqsz_Bx$KSXhTThW>MuU}wm4-kf4K!`$d4nK9I|anGtoLbUAwbfHU{wV0q?!)d5LPoXs<&sMGejs_lX)~`0DuHVrPuPJ){R+Hl6|k&0NS`@Mzx=8`qKpNSSd80$ia9R1eqJ@Gj*bj<J==4fGNZZWr~QP(oOi2ot=xR9TWR0Q+^AkOX$?y+I!uAVhiLkt;+u67i+Egbk`SkS^yrQs`2G8LR7$$@eN1xfv?zot+a3*6VpB}8uUX~Pju*C_DBV+mYes`TC6wD=M&$?uLCTIi?xt|VDFfeDWweR2V~>aPx4K0(F~vuWt%%PWbRE@J4RN$VXS?jiuNR-v@-B~Uh5qNqzaKC2dy!o0?}NIC^jTOeeAfiyCNi<T=mF0aU`4~op2Tx)@GHOAQx42*#MaR^f_dG)|<`HX4z%w!1IKgB^OC2^&@p;gi6;vdb~-=fWs-8XH*D?IGFB(_&R`+P9t2u!Zg)3VF;&MO_6j`SnD2}9VqX&M(Ok^{>@)AqI|=_7hIAg%H_PtE(+nZpFhngKR-S2F%7>EEgr(>arlsvU^8ekSdVTqvr=L+H~de}#e5Zk1Ty8z5hKV^$j;B2aALSvr2Jy&KaK~T@h@oqj?@!jH6WYGG_T4C?Fa3lNzO6I%8O!EWnlZKT0OI#gAk#xtb{n0w30p0j3@GjlG!*TmRtHC(}E(wBT&(!u&$=tLKTAw9UWg0%%{;${JZ2z*Mj|n(?Ygu=6U9AzfSO`El-6lJKIEMngsV`|ET{FQymW=ly+JP<1;Ff?WN(c?iUe`1=A}Q3ZefV<B%<@ZO?%cJTUV#>*iKFr+Lgo$$}&+v)zBA>j2p%&TN{<;?Y~qa{(NM6&e8eqmVwE_>DoNOG*qrkGMP`RaA6GE2D#kn=C~QK{o{K0d>d^{b^}Zm?l=ac^UWJ&PPnc+mhthE@8<1b(EedmYW4e(vj(MfPB0^PL8)C3Hl)U+K_~6?ITOS_k@6ZS6PM?GM2UyRf7S)H@gG-q&=!2a^iFY6n4R-A@dm4E+xOf`784KC4`P7TNI|BpB<~JO{*PsFZZ#TOh_0e#$_o3@j^9)cn;iw7k1qy9vvbi`=Up?8#G&Tbcv>_9=ISBfyc*!F2*MGr$}C_5CSN!Q!M`!I(niMH`D&VMW|<3MyRq&m!`mkg}l(r+UhLTdC#zcp3tlvUrNEz>8JczJX={pfu!#m8~2(M{=K=*@62(Y4CJ>}SYD7oKk2T1c_SDMeS@<YCj{hcpcWtt6fK|(lEogoKCS}};}<<pVB@U-jd)WBPL3ryz*vvTmH7a=l?3v05|t>j`yND*e$xHzbPA><zN)~@x){4Bk3@O5>4gns06stU9)I}yV<{<4uqk0CKyZ%W{KJsNn1%!TI4y8JA8h**z)!osWm9`;^<Y<3H8hOkzqV<4L*M@}N+4pvNMrYv1WH?hZ)S`od6O#Vh<|*m5BFPNO8KoL{}0g3hp8WnGCdZHvp)=qT#_&Ta3T+IGPovt&o)1Dli$<xInTSiw#{F+1bIcaC#G%lWh>A5Fzg7t7FWi~o4lQ7ruUV_Mex+y&ZKk1bB6UTA3wPcRyV1ENur^Ua(9Z?^fvqUNXuFKPY?KQ=<!IRw({>;gI7+5+YKiZEz3a(U`1LWc!Ly<@g}a1hX|kQxOKjKFY;zfR6cJ;7+p<C;6UZC^@>Ms$R_{NgS-y75VXV&9PY@wEm{(4VTp^h1HB;ixUS~ILPyiGzqFL>5=9uVq?K{~KZX)@lJ@SYH`#k|%jpGlG?zz_*Y^n&jyZ9Jy6$J(N*#$NnMJ-^R<6cV!VhjKS;`Q5a0$#bSeNCIrE`UnCDVZre~WV7%dD8Lpq`JqHB6eyOuK$XFCZZ?0vA+VQ8Bwpib8o0Xl~Kj&j*Zw$_malB|`MR%5lr9aLU9!VRG}!lzxmy2{hWFK>#7ZDJ`zbhtd4)ARcZR3+9fcn+JKo=Kw1N2X=%;>PCBZYYgHpJ7#-p0Az6+3QZ+@&cm9;rLNIwO$jdEn0gdm8!ZoM99TtdX#sfdiE?t@{YUP9McV%tdJSMJF|UA&yP3H&RyrkR?P{)InlLC-D_%xQ9Ok)(E>ZZ}VaR=t0HnoGW}X3(Tse_)^_MC5#)5-eA_KxuH~0%=yesyWtY%qAU>DE>R(%5#wxss^$3KO=>-4`7jJYAcT&ZV{I0GOZii{sDD!>Y0!B{^|puL7g?oNErVbN+tp<joPI3@205CF{38N!UtU;pxhNNVt5gX=tpU^7KA`bk9W+;PCR#zsaWC=H8ZEw5{O6H!0<<rp@pF42PB%RcoF#t)%7IQ?;O-o=BJZdTA#ZPW=4A6~ITRvGD3%73+tbcJ)NTX_0|Eiax+zNaAZw$h1%toBZk8^Ra7qK)uzrVC=qaExS9z)czYBXmH?IJCG`=qM+Fm$=<#QhNN6=k4Pz@3B9%Z7I#c({<?l^U{&X)&VoeFt9UYs>;MrQ3X<IhlWiM>HokO6d{-XN3@u76Ai@gFsPT}1y!Rft4mr$5G&>3lpcD{Rd`I7W00`e_#1<eP%lARF^FGw=s7kq<e~*DV>u$Ie>kacHZnN^f#EgCjZ7ghAg|0`mQ+V3e7B~XO_!sl8r;8NYL~?rbz|DXb5Q6#`x>V{Hp5n+haIOpke5m{ux0}D&TE5TnXItV*5NO2jf+gj!A;(|L*OQT9wX~g4HIz}M$!g?{MHbvpW_EmqIO^xhlvRrQ1GWs2ms__L+pw<(yj?-d;_-O_NH-bGUDKWNhJ0&fiXvcPRCggRXC>6-sZb6H0Ou#E8-v&vAmbqj@Jq7grlnPrx?lds935on=$SqB=A2?CC=yQ&o!)JAtTc#9aqc7I^|$xq7oe;7fCFM=eCcYc1Du1pJ1)Lmf6MFkm}iN&uwctEVWX2(%>50s)^QH*>7>C(us3{$Z_gX6vdKu#H7Q1CZlfi+$u3HsYYf;j;Snij#N~&cbYi2b<ysQQYGoZ{oG3*9&C$r8WTLmxrrR}%0TA?yp9K3!y@!J)IA!&vd6O*tsJu5d?o>orv2!T))X8$O#FbWsk!WliBe-&lU(yJ*NlC0s7`cuAJC)~HurNRAYIlPs-pKA*K?fOOA*m}@>UJFs&FzLGgi!t=H4HM>j^<i>ouC_qQ^vl<!q{57FowTE#yAM!raKe<gd^Ld61vXDAXPCA{SH^i(i5jGgu;&lgsP&XKliO{XyT~$$)XkK({661mQdqu>VW0y_Qn`V7PVX9Sikn@qu{CXHnXJ#iik0CBa@=<?48yIa;~*ZdY~m78Pk#5Sq_5(&geVI@&c->&h{vNXz?8IPraeco-7l^aiE~iev8jeIAmJW4+-~WZh9APkLF%L>bn9!+<uuHXH|>pyDD%)Qr=Mb{SqMzS0%c2GRI3621fNqRVb9gL8H1v9_PdRr?!A-A-mW+}bUzL7F7J!e@a>z=1rg++y=KL9i^aIZYby#)aPlC1BGokJGxGflx5NhL@Q99b0z;C;3FJd1@snVeXjSn-ma>g2E@t9A$tU+0Z-p$Uh~j-!*fnsR=Yh94ULeT>$Su9H;lrC8&b&9HujQg)E>D(Gl~!p`$hqJ+lv8P(KClg|&>HDRVNVjrWsHu3NAhSQNwVGZek*ylpYl75rO_W-wp#bvp$xmM5sPOl-J=7$l8(-18*7e|0ZRZOIgvLl0JW`0`jPJ@-qf$5OryFAgmjy8=%Ra$vv?CSfY}$7z2@UgG`CElC_nlDa(%xb)Q)%md&VLA^FzIAo|4MSN0oJgu(4&|ER?L9*+Yf*H{Zwi4TqqFR|l5^9Pt5vDYcrwe!!F>EYM=st+W$7Ljn<L4FPp?L3}5>w2RoR}%CGS&Xs<BZu@e_d~CL95p{`CQeRtXYl(38py_K4}%RS1v1Ib>X8gd(vQ=Bf{z?thw-!M{lqu>V8R-7%b7bJ_O}yPHU}JpSECB_TDrM6&iLY+)!giDr8rwuEYev*5FQK!AGLV<+J?qA&V?^1i(dJ;fU8<hLxxbvF~SGtJb?PS?mO(gjSh5b&X>O3nn$2E&keZdNJ50z&q^BlU&)&?ZOk;cWJ8$9^YHXoJ=W@=&n5&{fRnK5(5R7Z#&6lZhL438TrSC#Nmt_HuB?10I>><vsSPevwTM*m97l{pf0-TfT1bFrvl*s?5P4Mpe6B3zSg)lEx?(ZRk=|u%a#OUC}fa^_yyB`?Y#$<%X>GQU&>gpRdu-{Qy_kK&=(x7o_XpN&k{HA<_(kra)boiMtqUM;36#Sc{B?00*m>8v%dKi0lr#f-U`(1(u*<M82|UuVEQ9!LD=}25HgmVF-fR-u{~DoW(Iz)o*S8b#GGs30LWKB-rNP%n+0Er*Nevbt<uzS?3(5}L{c4#*o|o#)g-{Xg4<q8rG#*to9@olz>XrhIB1F6NHp<sBK%tL<pS<V%l%rZ@-q@INFe>ARe}(oKQ1xw0u||@HLwl=qhsWk1ERXVjxv7}UP=*Y5WH#jZK^+{-K9%-3vieZsTHl{y(AJs&vnsrr^<sGyL*V(sSEWx&Q+>+JMxgn+dXL~QDYSD7H(?q#{#1(2i1cdp^)eLW&*Y{9SNK2r!O7&)+}6Vq1W7TJX~S`0*l_?s0P?N`}yhbrVE&Pms(IwpL`WF$+{mG-M0d5225k$?xepKF&J%22Gq?@P`iqxDR4jt#zAH_Ef{yNVVIVW!~xRm3rZrN!xq3zmeF@dGJAa50LK_DoGNkrNJ5y*Fow)K!~hQY)xiLAsTEw_&RQpFtWs1cSCSF?5w^Z4=;fpe-T^~N5=PZIFq9+UWlPrsv?9FF<D`7d(06mYG~2loa@uz;5b{xoEo6GHx+7{qN5(fY+)Z^Ipi1MzNmlO5SX+3Z5lXHNJ_##1HA~Cn=~B*AV!Rb&;OLn(UEgCYKm0lM8C#K$B%aX}m@(DIE^s&dP!lW|Nv<<w2r(mR;84=uS!GO^R`7WsXZ4+91+Ahj4~O-f#IeDf`oZiADB~}&vE;e7mA-Sq5uWBmyM)9Vx4}3S8jfWp14f`LDuYW19;KFn`j1bPpza2E-*aTX^$HtlQ#HA<-G+v>Bvr^Yk>sA>XOJ>hBiq<vm=5W`YAHNu5(E7ZW+Is6rsqW5pqPP^%|UV|=0JYeeCLO4wEVy!8v{$fO^NzwEn*|Ugw*7N>2lY+hwM~^rqqD@K=Bv?R1ShTx+wcAEHC{b13F4=2e0&HhYuZS<$eF`+_DCL8tb>98c^`#k)4^`_9(s-QK^dn{WCCDAGS1ks=aHHHi#iog2Tllqo@b0!Sr(c_*z{b&@uR>kOxw68P=CCjX+m;JT!;7z6l4&#B2N1U0zSD&q65K5LvR~<P)u#GEyVq^yTf+0$B^Ex8yBu33Z`C@PZ(GdV?4Y7b|P`!MOepiUS-HP{T`TXHD*>G{1CPZTf@dt%|<?Km<fdxc69HP+8{eM64r0WTubkG$HS3N;-E`EN6UnJavg-CjJeQPRTl>MA=E$@;tRg%>HmB8;N!-@bYf-!GC<GY~!VVZZ-(0^@W_OI_@Lga{H?OPA8LR-RNQJyjC_%l<`ahLtsf<_Ak9T(5w0l|KjxF*rq;<PgNfsHSh;JR6~+Y^u~gL7Dn*9@_WU*%W-PIoY23n3*3-TF^0!ZdRt;g6}3?Vhz8q>nOL2UjQ6_)kLUgkVZ5C1sId<!huP66f#Q^}ew-otS^!CMCvUML`rAmFU$<+z(-)15G^+gvyZW<Y##gg0%INta1W0e}kQTf<l)0Wm+P6J1<K>u`&9lzlk0=D7W$NSp{9>j0Pk-i+W9%dOTLadlE4bqc4*0Dxx7TZ?wyc!UhifRnP73k!M0A=0IX4(RnQ_phkdCf*CCfG!Ad_<T$#S8J!6&2Ar6yzFh4$6Auya(5rCSzwk~fL*EF(^c5bTW@u|#$uVHsJl0_**VRby0BY6;m0V;^f`?C(Z<7g;6D2(X&qwjYdWLrdY0gi#nQrpAf+FpN_(t^hQm-ZidcVWc@6)WRHB2SFK2t$+=H>}wv~TC?3O?bv-xLCmo#$DBT8mX6FED?ay2FWl9J7+kE`6o6OkW0^BZ^UYpOs17irk3GFoGH1detZjexKcs`+%OrDzi_0aMgNCry2BB1Iz?Ck&i6M)vU72&7bRQ^*gpg$*1jS_3EysVLBSaH`kSkntOt(dR6}T#Ju3h`e*iE2bQf1?3?U?X&6MpDbJlHqUvtwBM^@O)HBfh_Js1`bPKiyFXL$!>DVJP{HC?jrB7=(ZGPQR<B;ycn3lpbj$b);)8$W3<8`B<O;+HV8UVDFhTQx0R!rA~J~pw_v0_B!sE@l<8+-QLvYxfBCQbNx(+tr8s~_>4PMHhi5M+3F~7x)^IJhO&fNHF2Y!3$s3ouB1shd}2&F!~t7F^Jw{Nbq=qU;<^M5;<jw16JA{w2sH76eTg#A?xVF;UJ+tHKDy&=|2O<&n^!S<t53WXjxI6pt?~Tii#py%Y}E4^mZet^i`bxY1g-|c8o7&OD*D-hpp?wY-nBh2F!m<ba<R1@=pC;7rW*B#d^$Cbe9G&p1_S4v+P~*2-M_Xdw{T<S@uRz1_|&|vX_7B=(Wo7lBCN+X(6c^qME@x~m62E)rqVik=IOqcd$!GMhVj%g6`zz!MFQ{id=0yPySoKS?3EP-;Y&xbTrRIeEa#8!&Hc^*vVzfMiV)vMyAqjQ(k<Y{>`dG$4TA(%My*uY7B-XA^lpde`?KTJePRp)#=jCnp*0#1)HEz|3TJtthZH2;`f{9GU}EBwV5MwtiH@p9eXVR!oV*n|6f1hJWtODq+5DSMPjm;XN9Godp$kIcr=68jH5aBR@<0wa9R}!slp|%amCe0Xlt2|PL!i#>UAHD8nr<<@G)U0raSiFGDVXhI$cK5yS<K{AF~S#25*mF%C>6HYr`arbL)bDeAzvM?F#3!vRIG4}@`_KRLpis$TB1&Al|&IF+yZ5PkgWkAhX<rqyUk5V$ngLFe7vk*+&mNe9p#ePw}26zB$=iZnV%sB5w=7aLw8PW?>>Mx^cXB?ewAnaIYO^6XXDPJR&+^uS@t6uqVq&1^Yfa;3aMveIo58q?HxD;UMtiP1%t_7f`tIJ3V18(AO<dlc*>LQn;T7cQ)dt(%y)@v8rR2b>cJZ5J^Bv~vPRW+0|yOukXdYpLUvlG5c)~J2M(7+6d!{4$+7`4Vc<!JAY1Th3%j#EvQSXJcmJA#`R(ThBH=V2LD)m%BiBJ3!dakUgTEymK(Paa!aLtk>3vOO2K12|ptwam9LV{<D^&lPMcrDu#XgXTC?8ttd|ic^R20R1fwmb`%;@YTV|ZOspON~f@aqyCRl1&Lc^Kr$=iLXx8j*2YgC$)*EfWgOb$<j@Q5ErpLG&d7ZD88O>M?N_0A)uRDuLa6MX`QS>)ptlS4}MxdRFT200`=QuVplk$L*Ky_%<<;_(mDxd~1WZ3UC&9QM=iQbm+uk)}@&wl4<WUb9nB2a4O=fu}~<7-{BtqkM;ah(PnQ(LS{TMr$wJ-0k`nbSUyz{bnOjzGWXGTyhx_&+6w3lZ~YT2Q%CiNiDt(L=7EkTw#_9r+d|472a)iP8-%A|k7P8crF(j==+n@ez*M>k;H$q2@ecI)lQmXuIF$U(rvu_L=K-AH8BMe~IY8b-r<;NI#;{M2*?ruJJ=g7qRkKB0v$;rnjLMcASN9%E4<x2;uN*R+*my-VknD~^(*OW3JVh8X&5)$Idfa<mt;556a22oLdcx8X@tQ11`LcJ^=2w=;{33=}t!D}fz{Ag<!0BhNUTtVtGMgg{xpO)7X2xQ2_v+`ct0_Y#cbvwfq5@3w&QM1{Uu-NN@_6$I0FOE|P`o?{b^yp}=+NsPat;$VI49CV)<r|yr)cn2Y6V2Oep6gXz$jrxD3K+-E};ibyLSY+bh)YLb8~4SPE{r2Cmld`lpHbqtjsx(&|m2;4``-q^m}|LcXrhxS3ik~pMb&m!cHlDQ@y>tKJD)DwxiAu{Y&TF?w=&xR}gS+g))(vAZ%c?TRh^eRl(bBTIz>&?zBV5PC3*Gz=cyiH0N*bR?zOm>I4TLI*JBPgE^O!sUsYSl+$8RFCAiO)`MTiHp|V|Y>Xy0&4Xv6iRq9wT>c6}RsKUpWa5T5JBN<9*~eRn!34DWJ$}*<Fe@72rBsR2*ZO?Re+x*kST9LuB@{Mw{IO9oy}8_66|(J&+QA%vbZQGi|0ry=rU=q^reWnxta}slNE<CvO9lKVzD-ui<~U6UxH?o5m_^<;<3Ev|%sAM_EQ?4TkI$&)ZfUCFfJ7{-R+Vb5I!-R00lq^-DT=yr8fz}nHD#UVL3F_#0GF?-^#~64KbRE*DG*UvA015=3g}^{FyTs|E&f~29$eJ$uxeC>9M`i9!9zr$qk(J@Ih!G`bL$Pzy?w+mEm2?FU|~6ScDq`M$72jG6o1*$F1Edri1b_(v;tN;6J-|6x`dCa^-e6bo2MxTpvlvUA)v_NGSzfpqnh(_cW-9d;7qPh$b&{quBT1_c_zm!Dg^V`C$()KCK`*lQ&yKjXZ4u^mzok$VV(USdz&~?WV3d$@UXU?NwEj&YuI0`(e1`AlWl^<J>2J#e%RM6i`bo?bIp=mpc$dsQ}#`ZjD=0RV~QB#y?HTI9;8vn`G90QNk|jqT%SQVQ3~g15~jU!U|x*Tqd35maimk0-_YcEr%7T5v-r5V%$Z_0`apCetEIf8u_+lV+NxVSv~BVD6>@3iFfGZ1w;JuODakN`kZ^l$)Wu%xq-&1Cz<yALh2BPj5$H0#Cb<eoecN*>t_S=;pUF^}sNGTQGuIXh_Jpki7%LA|g1|b(%_x>Sl{fjFf~A|k7^r?>R2G=vp$xMp2O@~B+RU72dO=7pT}*De_(BFCm=56%G&KwA26Q6>>H*Fs+-VPMsGZziuoY;XOGo}v7an>mluO}6Mz6jNevj>!>VZr=_tch(B{AHQrYr~&2+JqjF`5N>EHSJ%5`UEw)QN_)@w~qhogl+eHi4vO{Yi|mYO&u9OH8=U@hrcyp`(^&lPUXb%3|0IHqn2mtA&6)gXpiwQIO$yPECSt;@~S}&ru(dBKM%i1%^qTna*rmLpI&YAfUuP99cTO=(H)_P)dpvlvn_vZSmZ1m9b@&?cb((2x<cmD_NfYa=4_HkRX)sE>I(~5vTAqf;;L(l}(Soa?ym|ImP{*0aZiVuQY4&#_Te@3W^#^FdkWb4PskKtewz}N|F#NF}*Sa7h%i`#0ecq*m1338VkK>A|2LmPzdhukOK<lfR|qI<qr9f{@)n+icI7g2004aXwh?f-Q9ZNtRArV<+jJczSE%=A;^K@b@wLOXcB@!3QHomjlY3;{v+Krw=>>MhNME-VXEEF{nz=DNz6NHM|(kiYPeBTyiU=e_=4*=m8>Q`VMI42DX~c6OPw<(Pq;{JIf=V}6D@$v)#c-FAJf~T;}2+lCvf(i=qHEtYF`Q=(3>?LZ!B1lNZ_2oUae|?0}kDX5tJM~U;+Ci5m0KzCA#aux^RtWe&G=YlM1$EL1mNMU^3r|-3gvJMjVQ@4Jky%-#hSPwk9+=TgEZo(f@-CQjBX@fwscPWbE~75-ipe7eQ3!qKI+Fl4-he#0qf)y@<fZ4&pGgE0jQng=j0T&Og3JtW+7U4r}r>-&}xhbz5W!z-^y=hoEy1+zorRbz=1{&IQn5|C}2tK`8P(4B#`D6HW=%Io-P6IaL{d?vZHC0ym%pk-)f$G#3-Jo$hubc!XToCpbHE_@>0sas72rc3&xZIfyzDBI{XWP;XVI{%jNtt5rHMfinM$a9-q28>C(Rpl%8^I1U&$Zixv<No0nJCDlk(9a2XGuKdYO5xyqWFG@}%4xT&!R)V+&P;8c*2%f0TP(B;3TBuaif{?=eIRN|1K?(m?2wgj?;r`2WeA};^-**WX&T3=S_kQCQ!4!(W<cwY)TAS?#N`7u!W%a?eO<#&q97B(mX847t1dI1HPVYvk&Is>umh?XllLrbyu>3+Z9;0@Np;)^K_G8FoUCQPmEcf891M$j;dI?8Eh-=m0st&92p(Duhk^svW5EaCz86s*6j?D>EjJu6O%##w&4tep@foCF>!pw{W+4`yZK#C{AWtOp4<hH8hNSRSB8_(tq*tB73L<@7>c`fiL`f;$m|0kd`9`Uk&|Gq{-sn&W}pL|G>T;%JvA2+eGZiN_}-;v+%+o<(i^z$;|vB#)l4Y5#44cf#2S6U+(;#0df)eu3vU>-DM!Jo>MiitD>A=jJE(*WOG)y1~`Cv>uP^3TI=RBRecryWisc5V6tgUU5W_z#fNWf^0eV#;~dnvBJ2OS-xoT@!D`$D3qIdX;vc79KU?oZ*C)E*@`KDaZ{QeFWR1G)s0e-zBGd%0=29L#nwq>gZl}m2Vl##@3lbyD|aPw9<Gl6XzOZEOnULsDP=XdOTsmnch-TmH-yHx$Jfn%47{RzIPR#+i`D?8ucvGxfI1Z|0G6YrdU$(o8bt4-rv`w=`Qw&d;_J$pPcM-pmasVcBv2S+VxF$tlg7)v8i2LM8at|<{{x?v!FzJwc>|hY&?fuWmWP}Foj@aweoEWwJ>Tp1CA@MBf>@<>w${xCtQmYbvkPQKUYumtg3PH<&&GyOWjobCDFEqfBa%2^@R@yJwJ8;vQvi_ML)G~#|h8^T^VB_Q06yQL8x`uOkycms~?lsnb@w&?JcNs+WJCP-wSC;A4s5eb?n@OFkdWOT#`q@HVB}PMQ(wiuzMPeh!y&1H;Q0w!V-BQC8iwV@kg2g7$Xj@r#e^{y`8rCS!~o0k-*Q3@#dWi7F<{Sq%&+gyfB*RYHtdO6)@4|_@@p*8_SM-Uy3yy6^yFnt0Hb{11q`_stCD&i0J$&OED(Q3N3UD8Y7j-5EaY8flcT6)r}B+pb2yGKSo;Vq~*yQh^tbA5zaAeC?`~*ZP4C}J}`qOLLeDElo#jt?s~fr6ObDyQaUVDZhw}Y%YPTMXAb6!v56`x#py~0xO2mc4nMG7pYzlPb-eGvAf}jkn?O#loFbGi&ot)2M@p(ynn9ke(piEu(LWPW2C`Xah9mcAJ={qf$~-R1XK5Y@*I&5)Q}(TufYw_lk2E*V7cw^4%wr=53SgmbOsRvrnrtN%jO%Snodj_@q8UQ>Y3~Z_#V`M1Q#EV{CC{zI=Whb<;2r9r+V-aK<f91AkOUZ@8<J`blc|rDTi+|VAz3AV5FW0_tdCA`g^E}-1|`aQs7o0T=?jG|lnE6FIM?mi9C?z?jLw^h(ALE-S~Db(%xOP5;I&o{O)?#O=EzNxr)cNTUJ9dqh_ERLN6d_UHL4=^oijs?pHOB_;<)k2sAdQ7b+Hdl&mCh8xMZ}YPVQ@lTCHOngvw#`nC{*Hh<pb+6rQ+n`^*uTX!YKAz-ne$jz-}_{vq!9i)d7TgB>Mz8G>;pnI7Vz@4u*!c)`QS^~PAeV-`l$D+-CoHOm{koNG^e$i(n~B-%#7MFtlTj%kK;#DcOK_c`eI^3jD0aLCS8m*oP5ev@H-7|Z;NhlaSzyn9A<6roY(54Jp}V$4{O0`r|@=Q(lzUCNq5Cg0L_93tE`Rj&e~Bgs>*VV6_bBIj4hd9E{<-HlJesCZr6gjBu`df%Vj=<tFZ<nX!uBtHd^*o=o%WpJjz&H7)#dhC0v(T}C2ZLExsivZC`ix^URLim`aT)V#1*}8=*_NmYg)XrI%&#54Ju&Sx;sBDsCqLn|&@d$20$!h5`|JAG=vO{cVcbEyBeGd7siDnkxhC2e~vWMG5nZl}XhL2(yT9FA*n#~M;h@x3o$*9<MD=|cK^^*SPBx^v}KrOa|L8$^xpTE;CS~~HNfDs^p5st^{$kQh4kzm_daY{Ok7kv^k{DrPP9gFKzu;ug>M_{dk6--s#{^-08hYvK6+$J9A52Rj$KqNSGruF?7_q8MQ_=H-H;B>8e=mKCNl^M(k>GF9;rph|Dx;CUFcY;({iY1O*{<KapPQKFLS~E4>31ECC5+9Eo%md>_fMK=kIU~==%l&*<(?fLp4;JXHge{)_`J~IeB`p1cQouP3d{_EIQ^RLH&=sP$uHHyU4NcW}MCe!_vHF22vYlldu}LT#(-u~^b^-j9vu3@~*IWUGM&R8(GfbN;ijh0Y<k$j9@ue*8ML|IjqR+#OMjC=tLV43l5D&k24}+4xmcidWZd_4ip-xA(9Q(odnk8dCAUbauAHXMuQnF(n7lxZHKwvdeZO52I^^gK9ysJjUwdg3R_!3#BPw@hJx3KO4G8qwG$BkOFRN{uBqV($V{SXoPW5V9Wi9--&)*cydg_7o7NeVgwRJ4)Zp_h5OQ^SSnOP~@POW?-X5Hy9)i||127y5baAeLCvjc8DB_V5$Fa&d!<Vi){Ny&c|U3926KMT>6mRrr@LvLF!rGYeXzjOO<ing2;Vr=66t>&Z~nn7#`_5!f?ssC7tRj&VoY<bDq_SlQvU)_QvErk%)HkI||wcdjKZXqyQYb#rrd3J4(loV0|DL#H(L^%${>OPD%uc?}FL7LDC~=5a5~;yaWks`}zaR}S@+9;7*jtCNC{cXGT93FCnc-O^26F%D;#RT{F4Q5?$bd@-v~JA2+F;lvlB+V~a1<8c~3Qh9l%RfIGTj4mv0uy{Nk5KTz`jc5TMXI*;P4SJ1|gZU~ypBjg`Ugpx!;<ClQG4caiw-L;m*MWvaA<rlPr<i(ImKN#2EFgd!Evj;o;*oMaQ%roqiQ{k;m~wF~4PX+4n{l+P)kc5SperGdMsSmIt(R2)l#mZ<va~1rqCr+{DbTY2ueYv-GBPznu>JypI9YNx`m$(A7|^;DSPQj_G7|(H{M9Cykgx5IMAk&wEoD-tB2_5?&;SdYHD4jZ8Dia0)IgBpipLTGeAlTbIlqI>v@yc49TJxuaBo*J`>4o$Op03j1j0EC9rSFZJav6h1Vb#foMtnssy}tMEisVvA;#{QrHYC;BXRW_6(zT_;EXS)0N{bLQvmYI5UIBE$dqJ%m2K?M@pg|~mX{d@fC-G51js7sv3XU$Co<fAsIZ+1HKDC4Sg}bG?nKG5RoB>xBju27rO7tS8L2TIoC(cXqum^d@>2(osDA6+kBhG564V%0qboA%aDc-Tc*RH9aYpG3(v;H<uA&wk#32N8L=LCu-eIq*t1oFy{56b2ze(w!=rByq02ch>PSFo>ql0I4tYQ-)>-#Z@RnEYrn&dQ=mN1BC84jBOh1@FsV?PZ+I~|ttvqIeB%JMp;{tKv#@N>9?_#g)mbyPHsX|^miod9bkNa`H6c=CZXLPWJSlF74i4yEB7coVuSvNtg##7xOY<@$5eW*6+drTwu_;BC1+$_M38OyZy)2#_Fv*$Ir=v=G5iq11NpLReeUAvQ^^V2W0q<IzLu2T{CbzHc@#p&XzTWxpR^vUb}`w>5BAq85|c@P2ksR9UMev|q&~SOE^yPgahbPJ2O?j-s&{Xg;s8j0yk@)-~JWiLdOdW1~RH756WQT!Rz(=>um%BF6JfT4b<k8UNHhT&65@{5r(IBK^E*A5kppZ;qrJ6=<7(yf^;>^HEVJHqh6vKj-s4_Ln!Wo@Wx6Bo7O@o~by=kpBz%((>W~X1j5N!NTH^3oJV_1>i{}w{qkF%n_-K#5h=f>kJXoDE*|2mm#KEBZ*E4)KN-<Qov}l@pHA_c97m|olM>B6GkLqqh7hz3>t*n24$H0w)ld0CPWfX92cKqwmcmtt&z8k(o(|nxoH;?aJIsgU)G2bPI96%idG`D{Eh|2Wd`M@Si$6|J<&b5e_>A{u=zJq<H4t~2#=l}x&i*L^%3Y@%D4L{C?CgjfzXx%e%hcn<F+~R?0wI&SI_`8xq#Q;Y6g^P0-BQ~97*7gh}tmBFvA>MtO0-e7vAi0=a>4y4RP9)r=yt0V2{2QRqa;;-|(dZ=@kX0^kk11{H}T#DYUY8Mt<)^M2Jbrg&1Q@gqat)0h<A}0sp~x7-IaiwgL)D<_nwy5qVts4i^xeP1L~r(vM!hzt*OK11tb(+p93JQAKUt;tHBFPk`W0sGzmzZvJeK$75@2k9KsItgveuCBN9o6h@1kz=!8JT&P1D-Bsqm4V+X-6AFPEgE0=4V(9H?K&hdWo(Pl$AbO`tgX-?wovH5bkU?~7<ZQqR)u<A(m7F?5dmbXX<y-<i5u7njkm3bbnX)6<bUY83<BOn)$#goA^an*h@9nI&QcY&+{cN?;O>913`%$BS@As#uW3;7Dm;d^)&A9*i8|>W0zq9>6DQ(GVltWP-PYLD8k~$6@&pXBe+yMPK>620kG?Gsc(80*$@_-Fo8;LE~$p3Zf9uW1o*Oe=b@QsXQpyJN|#~8mq+@Ma(L;~ayut32CY5@kX3ewC`YrcjEp`a6jN*(+4wH=dvr)!dav-Wnq@4w<u{T1AwwiK^dfOghd=i?Rbf%?5i09yC;Q#HcRn~5}@C+uwPykc^eaBo$?g(e}L1np9YKm`qbnn`lf*s#C`2kg4bc-Y7^0qVbJGJxQP4i6qa&U;#+TYM>KXrZc3CMUM-v-hEiN4;JstM{uZeLMfsx1LIO&KV_Vc~qi9gSZ%bFY1ldu~^$5hQWT;g)bZj^YN14Y@Z>sYsO6M!bbZgFE84DLAYMm$kM(S8|dFtU+-$CgpWZN)}GU6WA)kl8GmuTI;FIJ{Ws;CHa?}pHvwhuRu>gxP7KB_unYR{qS43vZ}5K<&dXv&3cZsvg6oF+7?wp$N-YK^qu%-WI-a**mC-q1?)~krFDUh_!dAuciGF_D`ng|IHCii2J4@N}S`%e|mzI3{UGktxEk}67^;qNO9LvV5!cQrk-osbUm6F+Imd>%0QaUjeb6x(s)rjP>5Cuw(#0QNpqu>j|pu~@iCDzkRdWZ-sLuj#e>rGfH(SQf^ASnTok;G3f0aBmG#Vpd+dU<-GVB_YX4N-J7=RN1uZ#g-XR~aFm?IQL4=wf_^#dz#q^=XmLJK=#lsVMJCVa~4<Eg~6Hwbj|A<f{I!$ODzbP;W+=QKUB=A~C9cC%OUUjvY-WBByQ<>UD>Dhf-Sa)%g`UFHI>#3zlL_R-*&Y!-hiC`{$))l+&Ly=B?6s$>0;^izr`SX+8?~LkP14<|m4tma7Y-mJm<lb5<-FC5w2jwB0rk;ko7W{9j9HGYbqXkX63Lq@tT!O0S=M-J14#^saodxZe#<w3I4`TIR;Qe*Ma&(aL14KdVf-KY}MAv<p0_EFfg?e3|k?ODKD^*&?S`@|9B>z2p!GEi_P<uOqW6o&ArwJObadXE!rnYQ`~6F%;@dCZnT+5|NlfI+Q@2!7aP1t*9*J?hHDSwN`B9fMq>fc{G5mvYjkL2vAp;Ryvtv``}W@*?oex#V+-pU9W9{QP+)IhJ36}e80A&9uJT(l}0qWHFD-QHN~c4oA;5auyHYJI@okJ^n;ec$B!c$6J;{R$=UqBZ>_sEQ5LnPLPH7?QgHB*;<XJ|a_xiXI2;T5Uy+)WL;W&Lql{uj2(HD2KP)g{XhBigwM_l@h!Ir72b+abW6^MSOZy1Dc5-&59R(N0miOXSnHQ|_-mA()18J{v7^GZK)EO-zridoNUn!N?|9oldl+tcC^(%!Z{&4<%tgNsDrIP-~P8u1D7>o%&CQU*@@_DC^?8p!F&L?*o__X|V)uw(`_ZvZs2GJXt&R8a3#wz*5$Pqa@A}|sWu(DoY^<8eD7aTC&!@~vwn2qMp7#=n-I1cDQH&|yh^i7zUn9%qpu)j=b`E(|K`nrww!vZ#D1vWM`GBP<6sYY{#lcD|nH5zF=UwH&#fq;N)ICruPoW$xca#}vW$NR`fEM}A}eMGcfZB>yHv#_iZV(Jmi{WV6h%&*g&4hPiXJgIf0&`Qg)EKPObz3W=m3~?a=C-q8|JIf6p%(8wJl3d>NDQnURwS1(LNFQ6L)e$$@$Vk5ROP9R8B|=>@#`o|A#*%dsVP>gEU``@Q&m_*X&`C-`__tO#>-^giYYcwVX)VogY<$Q#Jgr+ysr*_W!!(Bh6=p4#s3+3wXvDeAm09g+F{GY-C$sn9kKbUJy7%At9FOO_1e+Mg{zs2zet0nFGPnNI-5u>vjt5T~ZT-mk|BkzOGit_1YSfcHs1K*^Dr6M$eu*TRq)D$-TQ#_7Y)MH8q$sNd0}2eD45P=BsnfT|@+=jlWXobFF9(|wtP~l0B?q(slP~}n8jlFX;eap}4X245=m&$<2Mp0q)c&EeP@{L&Y#wA>dd9k|;Y6Eg&0zbwowrn~fe<J4kr()K*bDyu4U2h(w{X1LWt`9aYYI_UU=HyhK;c=~|7r-RXh@1@$B2$!^p0+xcGtIE{332RN<R&PcQ>Pr`4*U`1%wAyPZ|+j9aRZD4|hT$o=WPjXS(*cu~<neQm<ta)5$bX`T1go*>&)|d#dn79J8YV%|hbF>^*eE6NJjCUb78j2}ov>;v#;ihlu;E^c8}0lQ@`?Fc20dY4d?@P69z<7Tx(;f+ddek^**!cVl^P-^r7QV-3`cuUN}&ELCO+gr`Kn(KjNsDW|*+{`b294-lIAe=G3!(X^LjVbwN8oSImyhEDUUj1&8yL;P&+5tb-WbW|NfcBgmn7|3U*n9w$yNb~WP;TEy*h+k@nAD2c#b~Ac#rg6=A#qK=V($jHfOg9Ix3@2J^E)wo$mFFB?mypRe3J@v_*1(T$GW>`<>E2&uJY?y=XKVQ!z>|@I42^Jj-5yMj84l$_4DanP_>Yms@mL~?ZpaQH`eLROunq3v-tt7=rrdxUvx{R9-$1cYL+k3W;tyNxuu`NBbwwn3m2ZGH6k(SMMMk>YwU&rQvPgc5rBCT)RT^Ozpi6aqWV>4t$o?vCQ1)zsrqs5sG?$uTRQ%h*YEp5wnyXbV<8<27;dtTr>0qhY?`i-rTqOiI9jM&%=>+?+N)fp|+IT}SR%qJnLdCzF;pstM%J}`wRN$|*AQRk{YfGHf?+q@cLAJd2+uzmDIz>gSIgT1F`n?50I!Lw(ciNqHuX`Z~;-ES)<i4kq6i*67DN(%{tacQ8NKz!e6qmCtlZIe{k1{B8CUCRh@XsCC)RP!KJir@7`tlP-X5-HwW+TIaDm?s@kN~X!iQ9?({S)f&Tpj@fVc=n9lImZlgMW4*Tsx^1LX^SeJCT49$z2(-<s{d*6_s53nrV2r>|3%^ho0tVfpg{rOSc5T&xe3VpIDQNL6|s~pV8NYER21x33|nbnP$cG8!~Rzc-6K?8@z-|e^|}}Uy^HXp)y_M`@~+LN=hz|CO{j;J+5u3**#^Qh?33_CFoL2ce>BhTgM1%GTovwto%zO@UQqlP^_hFs1YMLmQ>^V`+2T$e!-Z#xU~O=sC;lAN!NyTMV+og+!I7>lABR7tJisMvVyWLRx?+#c2bTapJSa_tn@)i|AxV1G%*lFR0Nl_S<RWz26HTU?l_&MGorrz3CO_<?kb=cNLv+lxIG^wdy1=(uP3S!_S>i8>|atZ-x1%;-C)6}Uq^rm0CNF&2fo)NxY=2JlD|lp)m)#@>G6EJSDN{uolghjEiHXlG%10|Sxt7Mq1~R+%40-p#4HHX+mwJHZ*K~=KH8FO0~FPmqCo8L5tk^49-b&^o6s1CxmJz&{2Td2gM-SUQ#S`&Kaf#UI8K)3KtuUkWDEk|%iWZp@O!TznsO^#HV@!<KL+T)YEIfZ0hS`(rkrwjO*-W@sm0H?7iY|)ECiz<wa<NFgjK&=2{#irktdE6{@)j5m2_}Nc@?m$FjJcs-f0rX6IHGx9hA!^<&ri@Mj3O6G%<E^tLZh91l&TWf>C0QirzsaBSx12wA&IAkr9Igu^!VCj}w4#Pn$*A0NI%VS~g3Yff!kXP#uQ*OM|~C4BXUGEew=u2{T@U0C3BVnI(i&=hA0mcLbp9=Eb_albz7w7&fiW&}4a{g;GQOxL_`#zS9i++}qmj7iJ1D&@~z4ksQ@gd`Q<Ijm-yRTRR9L`?HvfRJs^L3ejGzriSy}4WYwHg|7fh>z1Lp#}tKW%_yLW(U&DdLAGL3e}qD$2YC1#1)qc9hCv#TxvuaMf;IGEy9jKsx=l$aC>_k=;V2!}V9f{gATUN%$dF==HkxB3X)UuLGo_Rd4Fn=;d}(Oa$Hv}ggkh;w1VU?#sH(Il^IHWrS||45IK~cqm3oDzhd2!Z$+JzLOs4b8wIwK{0Vicyuq4sm>@DiJ`LOTU+JwGd7vXD)FlZGW#7a>Ku&N3O><1OtCc5aht-)wjihL#w{p9YRfR^x}s$%6$*cY``96ZvFme0!zJLJ{h%dA9BKbRheN1>aUHNIg*Juq1KAHNba?*P9H-Lx3`M(;&VYC$0Ve{^}~9u;p1><?Ig1cIa_RF>Ix%#FY5hqWXLT-Rlu3LZ)O(?38CQ&V|vc2Zp=^u?b$jtr38gxuYc0bh6HbU3cQ#)({i%)}y*5ABB&oc_b#KY+j#+BrzfZ)hqu4M7$8F%wC|YWY5hX=|Qhj(yX_Xkg6mI|}aC>4L!wESJ~zt%(hdTXP6SE%t&Z$-?x-Qs+=VX%&H0ixw3me<Gow(o-^_6L^VVz#=Hb)uPBX(BhEszr<#n1u<nwB27#a=18?4$JV4APiInimwLrzTWofhxlta1BE*W?ao7A)&1(j8IY_BmRe^?VwEyLt)&!O>O0ceMx0^V<(AFq!F2$NuHD>tKva>f+;Yo!6!xy!8ml*L{RK8XdeT2eIJoVW)35ZH<G??Cv@u}_JXlL#7Cx`|6qzZMQau)`>l6$)qzsre-HNaAcrrc#OinnZHV;UjMpnyQSyS*Vb#d#ahXvADf3AQvhstS;<#!LFM539bR%<4ULeQL0*>K&N0`1eZrL4XvF0A7P4DboM(6w1XZL`HJ|_au={;M4af!Dk2ssB$<j0QjE`jn7x~B6cN=F6Q@98~+uUTv+nGFuT43%SCE6kSJSn*T?_ESdx(IJ6W?C{q?zC;>zsE%G{u{FU2I#%|!#!rUpM-{X<4>yH|kW!2GN05U1|`_|J$MUgQEO@POO+KIKj_fX#|iU{AD+UoF7tB~ftIjFF3H9pxEKMHi1#xm$a!Np%lH^r}3T|G{SG$;etQ%wJaBbGc@$@ady0L=#6BjkZrmeR5r+W4YE{Vz9QXAyyd@KH|;mmzEYbD#tekS!<-mfk8STpgW%)GH5Pmv(MI~HFY#2Xic>uXhVns3piY6a!b7+-XZ;d2+Y}ipS;TrsQvVpnUx6-PBf6#*6)lb^T(k}$$HZ9ABhK4)K+}J6hTWpW6#nu)~yZ2$@U7Y8V2+BOn817d8Wr0m1?KyF_F?n?>5!-e8IpKYFfdHH%DSUGM1-?!LVV_FHs7kdOTXQisALAcq_?JOXT1N+ErED=XZKJ;*8?NQT2raDfPUO5|VSzoiwELUWtaGeNyA?Vn-DHn~wc>XyiQ3j6Of0{u!UTir_f9zCb9*M)g}h$gD^SdqBrN2#UXJ!_br4+b7;(c-OQ#&Tmj%j8-WN1|Y8Du}$08$0Cv(7JyBHA}PwqQ#}`(*=6@foja(eV}HKe8)2b)t#`};(NJ+)3_)UjVmIM5b~6w83n9&bosMD5yC6<hbW=fQQo_tY`sJ3JDq5C}=11v3$oa)GJ_!HwqP4xM8$ig19q8t}-vjY6$#pOOMqUiSv}-}Xz>AmqGX(*SKbbHFPrttfF71iQmZT?oO|WLylW+Uk@1P})Cgxa5<kSlA8+kY0yPw&<R*`o*?9W7NevWX&J}F{_hQT?@)o5^4fc%u<oI!nI1=9~+Vd(!?`0gx>_;V)HMn@sHZugmXW_gD#iJy&Q+pErTf0Pw|P6-||fkf;x>gDR&h}{^1t^3F^LrQQvM3z^nt|mLM-~Jr?&HWmMLNuk%2>UDR>K1f)ihNSZvN7hvR|u!dkJ4z{w16m&#v$$1+9(js0Oq@}DVl?1v8c8&=f5<Td16&T)H!0v@m<%m&KR9BtRj`7!Fg4n$E@lX&QhCxMxTd^8u?)gTHQrKZ=)6l;+2ibqJGBC2R9a_J;!@R;ldcRdjR^9kWdFW?*KKNM&E(t&;QD#d8=xV0RBCsVb$ynuuZ!=hsxMs{x=A26ZXM{669J}^r0|9+)`K4)pme4T8dlvS3{hG77hz1J_yj&mzeW92+}AiCj0l)>aV>cn;DI1n-T(PfP)g=Km&A_<h(wGeJ-Rtj`Ed=wV^9FQE)z*4eMZ4k!o*cpr%n8f{<W=2KhqXAb^$Ku-nj|t-iJBorS@sf{uH&qOhI9(eWg#n{)I5sxe1nz+MNsQh*tVoVW|?h>T;dqpmvdqr2Da=uJ$6HWove-20qzWoFjrlXww0;9vP$?qIzT3I4<Rd54v9cw_J*M*Gk-11|QqJ*CUm^*zxtp`1c<Y`M`z*ks>g2Iz2U{L==lBs+rB{WGV!w{ina@@7je$Hl@fmbDTD$d2C_QsKm$)ej@7*6y8@35=kUdcH*WUJ~o!SGzd>_B`e)XIyZX{+~qhykuA>%LZgu@9EN9s$)6Hof?s_Kz2HKpO(Yl8Ug#cBIc<=m-!1J)$~0yfn=V0-agZA&6&&?puxUM`_%*Rs8@4SXmc!P8moB40ZztQK}ymTVnIL<F6;@X^ShZXo?wokzB|>~yXo28uX6juV!uK4z<nRs_XKI4tj4k<SK<ft$AR)dp}*)EE#+T7$aUrNfjbPVbW4%(?W9kBNWuwvIi1#9scGHj8#>0Itr@9|4+qlAD#FwklPmCbsKo%pzxicETHuel82D8MPzFxhN0=^iQo>uWRDuA7O&(@%88p`jBn*@nWZ)blk`~bL<yQ<o@Uv%E9_q^n9O$lh`iMCG81VTaF2dcHw+p%|*J`?W!b<Nhf%^%_aXs{{T6DVmbOOTrI+N9a3&34(x_+#Sx9WT^DSy1;`cO`2CfZl4WFnq-gh8|TP_VnPD(W?xQ(G%zSGtN+iL6%aq>*YzS087~e-wOvJkm86!W2fGm{ob89_>~r*xX-!!SS90Rn5;^Ex+Q>qdIs0?M@A#C({1OBNl;ql4B{^T&_e^G1}H_rZok~$gL6k^A8CHl5;i=w|fT8tpO#uw}vR$+PhmJ+B1YPiIN>#@B>2biwEkaiEjiEzTw%Xk%IAIxMu328njrB{qe^!B@Lkp4(`$>MC6B7qG({=kuJSfBca60NWHx13`_Q;ZaA-JEHS0CGLW~}Aj~4#7q=tn&9&i*Y`It`>-`Y2R6bD&{6QJEbT&nrBc+oyWod_jB@tF@%YQRSN9Nht#w-$EAfw=3X&!uo%r}c2JeUXA2rj>(Guxj+%Xf0<U0kDP3HOi>Q0Pv`Anr?ytj*eXZ}mHZ<$Qm@-AgoPhK1=WsJb;!nv|R3gz!UF+H}Oj)CQ^l+AP8jQw400I)i3hg`4sK_3=;p{nH@pg?Rk|%N#WRmhmuIJRV+rPW=~_IdiIxyB}e0gkVjfsJ)F(_w`$h%RqcCmD%sHTG&)vER*yam6VaZLG2vcL^u=JL^9^EutJx*B2H?)8s=U-k>J)o7G@QvXZ=m07hBc@a3UxGllB><4G>PD6(a32fnmRf-=(!SUTp0E8%i-XNIKam^7`kKOTyxao$B%-BboLdBl6BjSh#2uqtRgJh*cM-T3-)$DJ(s;t~lgXtSx#2%}+5J&n;onTohM!Pouv^4h`O3LZmgu{6KmhAq}xb^V3F#13aumhHNx%42J8KgkoKatH5v2at3IN7rUi-0p8l1oA<(zNgkqk6F16pb94MPLHC0)^@9}0(rV{UWc{F<=T?HxJ^yq}O4gSxs_QmzJB1NiV`!9{fv^2FN7WGQ>P%t|Izz~}kB<o9&vzwA|I+RU|KR4u>bxFwCUB<zM58lR0KP(cecUQSojBgH$OR*O!fsEPz1{mOHEp#6QC@jX1W4rzg&Y~yZ=RHYI3QMSvOah_i#?Zn#oTq#(t%phsZTlI9i$o5=VfTi*i7@AP5?u~3ie5#&;|&){Z{SJ<-M<Yvk(4Ls2bbcMp6;`ZU&W5*{CT@PI1_afS!AU16BH$hCM!DP`h*Vw(G20t-jaS;L2gRpWg2>qvKpL%+x}*v{y>KvlF)`MGA6V4OYL_arX_^vs7RA)CB<KpgYv&p2RfEcc~mh+STK=SBI+6rG#k~C<sm`470F`4*3$*6R*hE26pLJkbkmmi>HOB6^IA8P4@t_Q6@rp0~fVgM!Ie$xtSoAKu5Q4f6__SWaZ&XjRJ%s?r&WCz9Mh%+%{BjrXkjWZ-#QY0K;Bz#fH9xw0iONqRc31Y?#R?F6|9>0~J^N`X651Ph8gOu}1r#UtEA5VI?Pb78BumL@%OZ*9Ope>d|y+TvI8u**~CqcVisi=8KZ*BC5<Of$(W?g;!o|4g1nMhWkZLa-8b%p^(%n`?HGl4&hexM4P8gf_UMK+0!msK;39VFa|7XB4Ntyu2W?`jAfp=xkBzXsUv=h@q_AtGFQ&YN4(3?Jtw8z_TFB_)e%xHAff>WBbEG<PwXu2>~$=hYRn{>8*M}7!e6(N$bg^3S93DlPiZ6REx;0ebi87RWjwN2lopGW(hm?qK;EMQr#5!ST`RMKzF7aq5!5`gPx%}J)2LdKG#SQcSdX^H0GzwU@i#6qFs&Y{;ad<hoCWAhnU}FR#InA_@7BOA3Clw!9ysyPNSDBYF2In-F2D;&O*orEOc;+1)}VyI*?NmGoj-L!3LUtFVu`bk-<#$?bPtJvEvPxS*}FT%#peQc%~R@J6H51XQe=CL3yw%LAC+I`*h52o+GY(09icgv_WgGrN5PZfx?Qf2qVDVtS@VcICoe!B+ne2t=0O{|+~zj>U}L|K{J~DoQaK17I6pjzh<IEarFkP_k`W$KOYh1|P7>3I#=T-Dj{QlLY@GhmqOrlh@HEjOQoyZ6*TZV9Py0bU!ha{`hdQ%%G|E{I8}-<Tg1f#S2pG2kcoS);Cq<+am4|+~X1@PLWeL!N{}rLO*pP}u)X!(h#B{@{i?O;r{=IB$9I)ToiD^Q?e)|ZS=gtVUZ_eS#`=DY&k5B%q9f2sYTggK*S{*LExARSC#<UHnEdJKTuN`d_Rz+7hZb!-H#nEw&y;Cn7I!FU#!-Vz=(5zIwzl9hN7nmQ;yCE|VcEg}cn*MltcA=J>E(Ee1+W`!isuK7L(^jFa@TXCyL?QOAiB9a8$OwQ%6UO8&b!}hYgf{zYGe7D$Vt|hs6yBr6-uEt2UJZ|iS1KN4Z7~CbgQnM%3yGa%nFfej+z)M?3^^2D0eXv{?`k5!TnJsod>tsx6%Wa=l-!}>z|T%wkKeh?jI#Ei0jhWQ3z?<LXp<7?!uW6se+J{*RrAe20GH_DBipk{pHwThG-iD^(Ei52h75V9Fy_k$6=WsQ4%m7Q`En)+7>H+PDpHxm%LIY>|Be&Vi)Q9kIcSxyk`4CSbV{nKi^+3p9tJFMt2Dfq6%YLS_59weK;7Jhd6Jn|DGj!f46+wIAv>+jl_v9Xjb<L+@76nA+u1NvUzGR{q9-B#r;>}{rMp<9q2rWjF>cxvCF?KSjQ~N;g+UjG2xCNh8d<pEN*htK1Cl2-7S?!QAv%14-nx7~^}D(y)^i7jBL%Wj0w=)_RAr{Zn@*UA0AVP@Q#<mdOmhiQkn^n$HN+%^<;*!Iyw^GA3q2|sKxIX2B82~|7qFQ-7#TJClC(z<g!)Eo!G>O{t*CEO?|5+v*tq)cQH{b!3>4)e8(&O|40<I1jv0pHd1&^Lln(tEqD^9;TppT4L)0<D=sn=Q!&cWk?lKV9K--!35&d`dPpHd3wyaomvMw6JgmCTL0iLM)CN^j1(h~Iz0A?HpP@_&*7WUUtn%-MI1k;R};ryP_;lV!P+$jek#Ml$8Om{77R&~tpN6Ey#KMw|&f2q@n$N%+;!(^X<F0kD#=;8PMMu)=Cg<;4H8oZ9+G(I&O>aYMftc(1S-A{=bexp{5j&l^t6j&k6)VyfiBHH^{ZrC?$#mSuEyFAJW8<0=-U5P5(_hbXg@zL!{vtxX)sEc*3Gd2x7eGHqXWS|3IfC+JyRK<-FMrfS)Azz9eZIdsiI&vElz<#(?nn&>LKpck{n=8i7H&&rhB100cJ+Lxrs{15*x1>sW)`hUJat-@|=s9UsOPEn<bzr(%{_c&;J)0_6|4_Gw9Q(HO9#5j-K6h$nan-Uo&Qr|w1GE>=5mE8cXVeii$}Fg{TqVt1kdPp4D#8J*eFpFU4i(9}_9C_+;g~}8%M!xZ4sOW2(`|nQVk@%jq#C5K?sxg{M89g7mW7?q)cTNUD!}x(7`=OjuKU0Ifow|4L2}9X4Qz!bqtm)T=>SR;hF8`LXI9JKFFlB?JJ@H*pL;!cDw3`Mjr#@Ua)<O<r5-Iciqt3<{lz2hFu+o=dp8p~B<W#&qe&8t$3Tc+pe;KdAS8#s701(cF|_iU>I&Mw^HXu=kM>6G@a=b#k*b)t@W`EX1ad{O^cpEJE+JUsfzkwGdA%saa!bqJ7(hex*i}z)IeqkB85rP|V)iF>=m+(kE9z_&$DNFB-`6>w%AK!G{{UGh+10x7lB)(_UxFm#h#Zt@+fwXwAvlqHo_XEUt6cpkJn}0<+Bp{XA&CPFhUg4rcjdLLj^#X`m>)qPCGqYosuD8_;Q2!uQ)R0gprOrGL`uUp?4ExKQ;Xe1G&dE#CPCXqRNH?}I^ed{8Ee%iPU)+O)sg_3vK53~QDdyDa1<ua6tL^^(1Uk+{9clkam|0bWM#S`MrW``ey*)3dXOJ*Z(|0JpilbO5q|K(0U8J7%6nvN(lU5orZqqzGoTuanvrF+pw!k(5A?J)C~<)wGxK$=ti@Ps1h#wMYN;OqBSxjT$||4Z&c>Pmh(-p>X~oIIdELxD*I@$ilWqYx1gED1Lp6f6Iya&PX`puwXqBJdW!QRQ64Bl|yD};$MmCC~qY@+<28~mY`!a~<03h`DIl9T(*XFo!o>|mbZ?=^awPZhl-;1c5WMS-}0j07pW`Y5~=bChYH~P)9Q;u<UQKDTzfB0UD;C+!0w&i3s16<Ikz|H77`V_BP0k9)zE(d>M5d@dPeB7D>z5aw3^#%3N`%kuLFOH4+R~G1l9=q`51Uq#aKG%a#rJURQC_QyL50E)s2+n!5c-Ui7^FO6<4RUEMa09$kXT4z?l*G^}I3%d`X!eQn`rMaUvy>bajlI<V_p^HI`jpc~Q*pqH5m_(Jwd!1~9ODpt#~%zKpo+d-)IEoypgfyjz{5Nl?ugA<{^A6bw?1by%ECm~*w@)x^U1TL0K>1RHcQs^;ow|bs;emij?pNKY$9fi?~v4!tWoUc>y!@!*B1{GQEika6OZKLXx1MW$MItF5!hwvuv|!<wHR=fg1S&MAI-Oh#B^P=uPqQ$nxC!`!BJDD4&_=RtzypZv<%wI$}5=vi*7X*XDxlBEu=*s{e{guRQ>G33~L!iHpj0`3;|7DRo|3V_Mw&fN$oTgW%`Gp)8Ea0H9w7+recGcKQHw^^)jb@3mNZ!Wj>SdIeD<vA~6HQ-Pw>_r2!!j-(~*42_JFHwqP7+;7m|HQZeqGM(nSXn$$hOsSt}S@MkI($8*8MGNw7rUFp5Ia~3Lpk}NB*?}f0&XGC*ZC120(&CVWx!Nt*|L^h0C8K|M%qdlVCOiw=WD|wh5tubT9)A}7|;WapF>pnI+hQvpoNKIIdJGNog#X4g7$YM$42{POKN{Nf{3P-RUN%$tSN_%EzNFY6q`q+fJ*QgJ=$3JqmOESuSeyoK}b#gSU-U3#g*MfDzL{-x#?BqUjZy4WUtIf0pnRbHNdzlzskiv=su4BARL~h{V37`Z&BFG$@2Zc#6B=EqUv6Y0sFeI`j_*Rpmt%8zJP1DPhr5T40(fQ&=ft7LgaGLvp<Ee}?a=^ApzAzy!i)uuy(AsZoXxJ2XpZHb<nfXVxS;fdGAfe?IcVlhP5h<5wDnUlWO6N`i_cHVe^z~c}yuyAR<P@U^EpgFAD#6D0K5cF>Y^|~kf;QTGB-RORMckeSd14!^RQ?7yrzP#%i%x<sv{2|Jsl5eUgqkBBe1Eq5*F8qaU!o5z^)vnkEkFHTv$X_jyjctzaTfxm@*3_@i$P!eD!wLiIl6%eRLi(wC6qQuhzYeK_G(6daH~4=iW?Q934oVxT1TV%!m<J4t+HFgIZ_9+Q05(TJn{yf&SDNkyx<S8fr^_TXmC14s~MrX7if3ceR|=b*#cHydZ-a5dG4|Vh!iW#V>c{&Q{j9-7BU_|jF#jw9dj%EBD-aGcr9MF&fZ%rj6V9P2VdmM0@4D^Yn;(A<}V&KW6~J3<3Mb3m?-xv6Q;se2a`6x9a<DD>WvTATaa}hbH&t>;J$04i`E1f;r=9&7b#*VSk$ky85S#=3^pImZ2@_$VT&fZ@T*)z6YAz&I=q>o(Ho*zv#aTj7IE&!NhJDc0;lyF!Y;G>+E3QTj8fK0HA!)QVp0><ZKeR$+sd!7+X>#xK>opkV+_v}nT*Dqr@S|khy9_ELtCKn_#2N}_iVIZLC-wEN>w{T&xzIQtD+co{+K{7xDT6*nS4*ytTYevI&BE4zpPbZLCT<!%?TY_CbqrqR`V}N?M`Y<+qeZzmS=ncgh(+hR66v4SQ%LzlOYXoF<}eFOc#608QEqVGg@ooMJ5Xf_8~V6t#27H4*9xfX@KA>mg|7l5jzCW?Lb)-a)YS48AuVau=ZC*Wbp}0z;$%l7TB>2r?jGS^T{S!j&Vt90Q1=CDWS-5uvg{+gLc9u%Gelq8RQ)Ce{nJJqsAF@XdfmpsUH{pTzyJbV0vV~Gv*}!`=I3hWHg^BZ0^(F;dClWOjqJG#@Y2yzd6!^L~vRR(0+Pt%(23eZF}shl3x8y0I3tC;MCRLeh%NZ`0=1#7Z-0i5PKT!Eg+GNg-b)u+Si@9qw@tdj6#+fY4I6+^g59QN807-g9I)N$oG(6Qy9f%%<DXhiK?nIZmPS0O%9sKtC-;|Oz01O*J(iC(&eh=#p&0Z1k<LB+Tz}K@h!mR3YN7eyN2+YKuEYP>~`@y@CQ)oOoy*i$EcAptUDp1U4;PJWM)I)OKAYy4Z;Cy;lskYT20qv5pc2<OgW}1{YU`E#fP&PA<qS^pd1BK#d=zw3CKd(TO1UXeSiJ(pn2gX{n1NM2CppZ5UoCO4Z@_ky=|{UPF{rm6>P~~h^f%SvBi}-RrB#Qq7}&)ra-JNv+emg3yo^~1%_G6P3dR1m&P_R7qq`p#f$-ev4AM}g^UdvxqsM^;e5V@u9?IjsNh2uZq?eB)4sKP=2`QC!ZqGORLRldQ6z1;9fihAC>LHz*nbMYZWn<z#)JKj2he4}iVXJ>c$UN~%U9YI-Xj$qkF`c=CFz6~?v}<WA4b7>`;7{EUhTP|r5|MFrp4OnZ_)Vv_9QmLU$yEpNaB?mF1?nWV(+1gf@VBV-Q<n>pUQ@-Xo+>bb2TWPYn&`W`icSFBzUa66V;R8j}t1G5b!+p+wgrEI({rYOA8vu=7PGKZZbtt<-lYRe_lfU>pNiV392zNp;oP*yqOwK;~Se6VERW^W6l!09~x)}3-fk)b0CD~su5US(<9&wIukb60T;0rcOYYqNPZ#R6-=lEpzN`?Q3p<R(6L0bTNj4qEQ3wERR<`vH2-~quQrQ=+QW%OwP~xG0mdawB({lBF4DOyp!UOi-UC{H#m|=z6Q)FVj}gusu}>OvB**Jf%UYH`dzmLITdMD&CD}Zi!y?QviHk1X<7a3+&2j<=sP349<K8}|+&kYI=iGZ(Gi0F^0{Tc{8sjI=Q8Fw1ICONXvtD51oB%bUJJ4<W28XH{T*&)*=3`L+Fe&FfZ$FWHB^-@^KdouOHj{>=*0k779@Oc_Q?w0L7$!gBB~!4g{(`u|6fr$2u6+8b+#?A*mmby(sJNggMR#{La9fJ6mMTUT$~)59DlUq$sz{1o9Eu-E`dr&xQr<!+>83(9wlUe&{W5CtQJgs+t|d@?a#)5n6nBd!*Pdy(H=-Mcm<MQ}blq+{m=x*{<*@4Y-GB~GVH;Yf$R5}p7VakIkaO6M!lhR%XpBhw8PFX?m4<S<VkOa5?v!@aqm8<0I6=r3VzZjkmmfcN{QNx4899(IoT*?Vpf2GQ8wd(}?A7h{M3We+#NE(a*h|nLxazs;CL*EU8NX#_EzyPKp${Ly4(`6#jukOMrpyNxzE3CTK5->_y02gmNTx(0L_A<>RS<Ncf#`g1KM~*X^%wo}k2_0j1^5b9CygsEjt=i%nZ$=Z-Eqt5>eN2ZH?gBRYq>KkP0s-sI?>#>1MGn8&i@&R-Z|%tR-|cY-uVLZon4ct@jZO#o<1yie0N#Nn^Gafy()_eH|h)>H9fY1@s;zWsrw+E%qZVY2d=UQyKq(RAE};ngY#Z57R7ft@4{Pnn|bigIRo{EQeHzC!uWXA2l#^gFFq?@x=7OH?o4x48W)f5AxiT^uD6-@H6Xw#8S2cU{<>@TaeCu!RKK92`w<ZdJsVmSUy!+JSY<fMUgq0vSbB8VQVquKrvARb^4jrJKuJc%(5X&aGV%qyUUKh1afxR93n*p)uw7b+>$=O_l>7pE1P0JMjfx*T{cxROu*JjhwOEdH9`1fK`*BL>pd0;*UH2mOe<;}ZHBj4W;a^!4EZ^*>3zGIA^FYOCV{(OH!Pe)PH76%9)4~i%yj0(OQxt=+@!E(hE1_L7XhNbe?%&5oiuk<%YQdTf8m+O|w4$RLQvrowDwKL#Tqu(S%EpfNv&|}#4xAB1M|Y{4_xxg<vG|#Q`()xSa(JoeL<HDHF{4sKsJf=XhcCz7M}5gcG;2~II#f>T)xMP^=I7b1{tj;34NokOm)#*SXvAxjghg!m<vN^^OeZXxo<lMBYlC{k_VBws0+H}m%*bw&@=L{F9=LG^CV@Uyd;#;N#L|%-%vWI0;IF*`0hU5?dayi7RCq#AHBDL<X5+)l4fkA7fZu&Sz5ynU9fQ(uz>un0f!5PnXv5G);rO}EY-L!p!`Rk*4%(3lEF?a-?C<gc-rX#esy%+d$Mg2d6KjObv7<9~>YiNaQqxlcXCs#bD04j)trDJOKtru5NHcCxNg})HjBbYet^Yvcbts~ceNr+fE_InCQs~djk7hl=pFWY9mW%!~212;6AqE5A(kKA93m$YGIhbo67?#?sevoK3Blp^^tf+dT7_}c)ASwG;n$QC?oYxlmhW}Rzl<PnGf_IRvo0vH90V?W^BiJtxs>4LbTHvdDlpdh(fq4(XK8Y(1?1AJe`{qWy^8Q}w`}4L{5GsGy<4Y(Y`{OI<=&0K@#Q|qJqZ<a{(kIr|lU?F&LQ-g5=5Px(9<UJj1JSK&UWRGWe2*XuXMzJf>AR;bffY4r5*5v3__6T^r*?ji+AYd!#(CUQ=dv;%T&&GbV@5Ol8rp!8_02~Clsq>A|Cy6Z_{KmCMV4~-n4xadB+NdALr1Ueziu;PDE7Xzrr_?+ev>})y9<!Hqpm{Sm&~IxPDaln5|!u=_YCewISYyvqMa?@6{-Jx9D%9bUA<>B1O6hukaU6zAgt}lmj}fRcmYc5AF8b?%m9Xsnya>~^=>jYkR&8MCORFwnnjNG6`PRC8u1hp&mLPt?XqkL$~s^t5p~K$z9+ZluBISDm$S8SV5qX|@ni}*cCLOSIsOrYA6l~!_s{#soT?+L_2_}YaxUzbPBoTHIEV}lvXE_*GEZk*O~T;}iE#%6s__6Q6>ZF|TlMiD?1z!yTG%M$vJR|=UB1DDvH~`gv%AFe*<k~AKkWS!lwH>=n5eDO1b-Ns`Du7pC?;kS$D=UY;CwgFkt;)k0P=3UJn8IspukAkD*oppD9J*g%99QH8M2I$o}96X`BcY7qIDIAdu&0>B(L=!Bf<$T=lBJxzpKmTp)lza17xM*{O66)Z3(}~<sFzsaA<ogP%xFcIk9deH^fbMVJCa`CkL~T!(cG2gM*x_+s2SyZC1{zI|kf^q#8krO%*ZukM9UUkK109x{T5<Pl8blE1K#UU+D)bmrKRfljp|I5t!#2xj>a1U49}!UhfTeFK%53+wM}>w9i|Ya>*RO3!JU7`br`y1h$|f(hQWo6_8s;paLO!ge+H6OGxbrs7!OT$<114hFv4qIf9($hy0XN(+R}hPz9~5zx8#mFhEAWcrxGKtRbP_RgOq>Qyu<2=@=jOK<(SC3ud|1SKJ1Qgi@cN1?K2qJSxN0Mdq<j%nuD;*}l_i{m=I&v;x$=ZU0p|-1Qr`o-Hb+zrArP9{3T&?Ky^J3jCd9&^7Um1RIk!yt3ao`=$jrIashc=3sPgp9q~2M@h-1zXXW;1p6=EYzbi(*uw{80<av$#6{=P6ROk-Wt0TU>4MyzxHbS)_xD4!#wqI9GIj|rcEDs=1+1vg<M?)Ca&|2=fRV)nEK4deR6*8<OjS$+4b|Ej=H8KNIWT_tROXt%w+Eu$;4*(e;WSWSNhLLgcx;K@x>7leP19kj4H%s?KwWMhQx0AA+9rc2yBQP^@m{sbra!B9mgL-d6*NS(5k)JtWcVy<Oc6tnl3|EAyOO{?@vuBdo#9tl&a*3TCA7C-H%hb3&)Jd0dC4caZ3HgjBwa~-y<m1e!J`Oj6fYf*$^yp7EDk75vtKe3?H{Ag%=iKtqpuUt^$H_CceDBy%jtas{A~1{7L3?R0@UZ>`QZ}3O4IZ(Cl+gJSU?uHhrLN}uTx$X9rwP#ZM>*`j7iMmYoac8!@xS?Xg?;V1fec4S(`i2y@ONJKF%04L5DxT%6X$@S@72J9TSt2rYOieHu^Qz;2AbARf`wG4cR+%BJ2a$V*2CQ03dQ#n+^t{67}bd^~+r31j-~17MO+7W%o}(VEFM0;L@{v2fAkppxvYwcI*V2iowSUDO!UN)d9a1%p~P@_Tx4f<P)Ki${Q=zpdfTIjbqj`#$dl~@3$uWCny3Urvx@Gl(Dk}#i@f!4%)$R5xJcz<d~aojRa=UjDsR@57cO2a6+RG3eKZqhOH@eZ|kui$n`P&8qn;7mKhM68Qke7YU)*qX9C~*K{Ta$=Lr@KK5Mpy-}vysN*|Q$#J{is$PrY~>#dU^FS*X!dC`I0e%M>bV#<a+-x8^y3q0$)Ed#X}g}~mQSIrXX;c1gRFYvGyu3{L+%_A}%7~d(4A_Yg8h~ec+t{Cv*No?zn5*1+$lMbOZ{x%DX%2tBLQEQ}=%<4|5S*%h|?4ZpP=qilSIqf#XqU7JZr9n@1uH?0q<mjjxd9JLx-m)RQ7qWcK0G2#mdKQ(7z0Hq3drAJLUbhi3^Ppoo`0#mFOR~{kGGu;%guE>%LB6nBfPqefW#pS6>ABR<r(vRL+pg`6+az)@sf|2FEXLGXI~HM)<(CRiw}+Iit4@}CS>iodH-;><6C~i(cbyY4J23PB=p>)Ev$dyGD)df!PPQUWo)+N7M6O6&y1U0lY;8w;yJMs5aqq%L(Lfu2?KqH?^fLzc1ZMHgGvy9WOeg`Q7q!QZ=)F`h^=1Jksw{+V$Alh2i@&znNq}L5F5Y@*#^Xp^jGz1A@`wYb4g;!{4S6yAN0HNh>D=X+wMy8voAFi)NgJKHnTjs-ubr9DuSHU^V+%eFo{r~|iTg2>zeW2_;y&+^$*Vl+z=28SJefGI=TbdU<><Z`k3)VPO7L)G+8axep|6XL>6xr<W6Mkw9Sm#87nWTlbjsmq$4E0u`gh(^1zD2Yu3MF9bOV<f_lmX@him7rg;JKIWxq;l+=YL4{O?b~yC4`@(1$~Z^h{(7I77!D7FMm2vpl~H69JqvMxxs#@|af6<-?znD!bI_scZ1_F8_aVkQ-qBFv~9w*Y=!R>~4%#HhS1M{An^00&1Itc+ovtxhbjhdO@Il#55tPeR0}Iup4ZJTqTc104Gf&W4GG8K?kTF4qa`jRM4f!IOA+=N-%ZG!zL<f@~c>)(9QlUAjAnyWw6J0qsTDNMUPh{)J%g$J+8{<e5$nExnICHk+Lo@`~36$Vs)DpXF4IZ1^z`WdH9ayuGjQh49xu-aO>>zx>QLOovK_I1);1)RbvBhFX2;M8ZW`PiK@W9_CK=D%V2X5o8J6_3wHp*j@5gmJla@H;gC5~_>_Yq$jSrJr49N0ll+abn=mx8orLq5srj3h{8~^9S#eGhVdMIpQ0cdVRe3k2b_%x~AQZPisrxzrnD&PE_(SGCDyr2R*=yeh#2EzuA@WRBF0wH|2_T9`{6vQ8{gvf}V3w1X(f+E#7rm2ZSfcr2W$Q_JY*!~p<|un=12C<F$6<_sU-+J}GuqoXdV#8oQ(JrbD2hYV1c0UwNvPuG7tThu_iK}FlQbv4cYr}AFV%c5^B-yqsozORhG8`~X24I@dSugGZi6{mrP~^>0<Q3~759A5LQ5p5mFBTHY+ug*a<mCkFYx2DFMSMNeKRH-nYJXEMHjv%I+Q%X#Di!&phUWI)_*@h2h-Vl&?SAqlF$jHV<Bq2!59FZ-4($3bS^H^&o34a>*nH$x?tpkr5?XP6pYwX(idg7Zgun6|AE6W#6vThL|o>QP<KA;t0GPaT?1f|l7N&IRc-kSD2a)m97;rbj=!@1?OW6Hsg^|-DXDL%TF$a!Ks>v(L53z7hl5NiiGk(f#Oi-C*YXoMS80l*N`HAYF{lF-jr%c$*_J1Qd_2e`HCGZ_>XaDzoX?=KR0s%#QpW1kd;=F;-c8)cirrW&J0zsYXJWRa+fB;l?*KnJj7g{S)hyHU@B)JlHl=B-tM$w=$B%W$PmsWotbAQteK1F!UGx{(8Oye6sQEz&04YiBEH;FLMZpcRI#$(W9yxt?V0tM4D!vvhg~Pb4S8VWGP-zU{Ehg4-(-0_v%`?zpFNWa@XGW@PBIM~&pWrro(ra9k+Tc~5+qvPd_((BPCx#RAC0%uJ*bL)SA?`;^ZJ7X})4^C<aZpj*Wd{^i?J{uFMJeM-!{7uiGG5V-tPu-8-vJr?;@aAbQo_8KIY3&jb{yd{`@RJMrgCQ#;bA$>GvwDsPX5oS)B&vfrh#^dzG?ADoF6xqsU}OIxMsh+2Isg>4u0Pq`~cTW6gQr39I+XG*i!4H9mZwFWg|uv$=C;%f%dCMuk#(#boMcsnwM$8RymT7wjK3C3H+<@6&)@_&?5L4q_LEwew9ChA7!PmyTfyX2S;)Eb8n8M3i|2df-=`EW@kigc+Qkp8AvmkES`ASBdtLBI7EU|OX5C)M>s`N@m|O*qTNhJ@Y&uYM3!DI^Bk{`HXjrTA6l?JJFq=~j8K%)V7ld>{H%5Qr&gQhmv!Q#fe8+sXDhyX|5Ac9Un+wM$s)rBW38u*Ce-98^%cJV54PoT<fAi!Hs)2j{QCH%*61f5q*GrlMG6=*Y;qMsr`kr9m~?C^O*4z`f?%3$uOe*+-7Eb6%I8tXX`+r-4J*pO&h0k{;UMzWrOCCN`Q&Zh+zLOWF%TGJ2iiBTES^$okinnHyglmYL_ib2oD`W=aww>u(G7sL-yiO3b2Hfd!?0T7KpPuip*w2ccmE6{63tv%B%8$B2?HJdb*-{ZJU~mp%rBAreb##FJrC4%xMAFcr&`uEKlTA+GfM6G-~i3_UoT;dS;Sj3>dJnGN$MBhRS(@kxiYHjGS4(A7Sb`dqOX)U-P!C*D4|v7(w^$NyK&@ss{A_!23{LJg5GWrXxQK=vMfIH<`icpQNCfSesA}tcQf_-F+^n0y}XC-zRPH5!GsIu`_JgX!gtfjFQ~Vd?U{yG!W_$v7#l#moHF(u4LhJ+-CdX4Bj2h*EBQLM#_wU>3e|60$d_9;!LV(*B;on?T6Q&a0ICRfO*#qr9Yy7KGUT--Tcxp5Gr!zk8v1T|!hy@=|4{o~y|yFjY?#s_r@gk%!GWIU%#U*Y|97&mu~>Oa@KK6{!jIW(+)RDRZ!<hsLtF86Es)ob&FBd`iG>=vdb#3PhGjAw3jL@hpo352Qb5d@6}(!Sj6$XAF6w_IvmEx$xQ<1%dmWNWsB4E97CVP^C@Up_U+H?#V3(epjKN)2Xa+}4zwdDCV=dR_;~9NUN%rE@gd9G!&f;WG0ckFb9;PvSmP3}bvch|wcXk<E?~dB;n>L(dzG%1}eO+-x->9E(feJ%=0PpK{>r@1^ZqakU-tR}cKJ4lb@u$=3im}a5wtan#x`0ctv3<Y^6Y^!)mvvE8Aul~tsP}CXS|`Bjwcx$!L3}|@yh!Sg*=+%+(n^yCD|FyAr2e4_-E00YEHiY6s5ytsFN$)w0#cF~PT>HOqbCX(5E4bst}-uNA3WnccNv^D;?n-Us0pYtJ89oWY}`3oM%C9SgQ(6RXvrj6l?L%+O$8tAxoi9=RX;+WaKD(Nuz?08kv||nlp^ybkqBi-_<%8y*weM{R7FqArU|dpY-BJRv$3AxpphTLi>pw*7tT#0PQwgFjvbo+2?h3U-l+8_d{Z8#25kTD2c(DCb)u2zO1grH?C|AyZ>8HNi#-QdhA((~|H&<{&oCA_m2<|AZlwz&Bq+fumDi#~8}urxN~D$U|9jXI4FeQi{T?&Edd%smu_K5(d?6nUB~dNzq?=Z)-j#5kGZbJ8Xja=xtrF07H5s$tz5<KBKiQ39i$v^Ty&Ka7DRo<iN#Z;+23mSr*zn|LU{E*B`!Cmki@H+)I|)8*U4D$tPY(YMTnOnrk+m9Lc{2N2XgI&NX_?}QHW2m_yn_YKb-p`+R&@-Ebu`L^99EHYUqh!2jTLG%SEOkcbH^3@boo24HKE=_nUeC}&X&vrEpB8Y>m+ePgOhfunig&m&_g4KM!9yKP6)+kjB(3-)IwoL{98UfH(UOCA^AZuyT^lLumM{poD_k>KiSt&gdkXDz|Cj^gMk{&{lHK3^R<AEcIKt_MIU>{3f6cPzU~GjCCQ|E1`la{?+GE$$rj}NarJ<WvqHmpCsMcL^?dJ+SAQGfII9<!acXprB;z{)b!u%Sa0EHIQoh3=Pp?x>RN`ses1r=ylBFt<@@ykZn_j^fOr=y20RTC2SWiKybOt{Iwv%H-C#gi#!ih?0f6x>vTFr{jNj2sD?p~7HQwEPWq==OH;{?Ze7yrB-9<Woyl>bsvD>mFKmVC!SL|R2MLF*!wKT;`x_(Lk4dlIRf3}BB#%rGaBw~60PYOL$SV#-IGToThFGw3JNQoDxKp*Ey;A=%<Q%i>4RyFahIydCs1G%AEI`SOg*JpI67xmhsH^J@tIM-G}A?~={WA~P1wSHwc+#CAR8V;8MJ#-|y4c#_^7n-7g8TL%b|#%~STNMSU~NoaJG#!a@RB4IccWUU1{){Gj7Ig1)*#a7tYBV(r5!<eGc$#LvLi<g`x82?JZI~R+^AcvVW7Y9?eWi^uABl5YBS%W^{U}_nnlM@FMg;06j+n@+j8|<guRn4*69B545w^9$rjNJl*w{*69z9W<XE@ODhkZ;fIz>mlWmtUfgATz4?dI2upBV@TgNK`uNq1MY#N5>wQg{BJ<R4$2rdV<JWJ;5^Qijh60hMidf?@y(B&To*Fxu%SM_)5oQbSeAU8!~R<(C*b`re^MEWAAY2+{nS2zO89!mUXDd7h8QZ@jKh1<vf`$si~bz%>%7CZ&TYJj4hT%HSf8Tb?+DZ^n6&s`VO;v<_VSaTWIn@tcRxQX}#obe4E8TlJA@Xr-@oP!C^EzD@rsq6N*F8l)G=@dvXH1FDpOwK`=B^gIZTmUNs3{=&9R|;C|r_KmY{U@qAO(ox$12)BDY#=MO#7%P}<PjkH4oP<S%lp^3>=-HlVlexfG_NjZ0AS_wmdS~NiG(rBG=HKWRTa&fB34wZ7Gy4Q4kgZFb3n*fSDSIn0{W(FMB&Q@xSwBoQMoT;BtI&q(`Fc>Js)0R2+o7G6N2Z910C=vQXcoC(If!zJhvO;o<JdP)kfaA*pl3rMaLO#FCv0V|w_r$0h{nJ%(I4FB2J<f>5Cb-e@S2k3?PIHR@mhoNIB*|nVs7fRWsTQl$Msiz=a#hLv)-MxUAm$x2Ni9HsL}c17xX<7nfQuoRPoM_<Si8ju!W^=R|1<x&>Fs7oY$uq&BYS!-F-;H&y>w0yc0cO<p2O0F(CUQ#HYQU@p)58@c|4$<27NToF}1U%jx61JR2Q1rai<cAq=Oa_KyJ(W3A;z~`Zy1H<|gWj*6Sfs#Ve0L1sGr$(Kn=>jLAYWHhYlUeS7J(Ob7(`AO?kC^L>X}rIPu3&Z?dBBkr%hd2=EMc}^D0b0U7b4-NqZ&vQTShkY)QMf9+BRvs=r*IBC!n41~i1O?<G3Rt?enCG@HFRm|Rk5f{-7qn2;Z~W6_FE)weR|@jc=QC8Fcb!%p<`v&#)1<!=s7s`8-p6_hi=S~|3AT~DI1E~AIhL_^M9wG3{BU_Ov&5SxkmtVe>Vll0DGV|-Bs-=d#vOrODctW(<gi?(|F1vYH=yq15q@|5Z1YwE<1$0pD+mso5X|A~3#tV$gG%%uj%)OzO2mjSADgsN6O{<Ofv-LXE7aQ_PlUzB&2-Q<>itC!D^ex%vy>%!ZVF6MnrP2AqD)5!2cEMGNV67%$&<Q9(CABSG=$@pt%~S9$(S@O;5L2r+RAB(<`X5dI{e{O;5DLkvdYrIc8?ab1Rx(L%AVhU0kxY$U^>)`p6Ls6_mXvS=vqqmmQzc?|57p-vPxiTJ!9azQ4NMyr`&+Jpdr?9A&+IqxRtb2-Eq7>aILNqC9xg*>mL~Lve;}azaf%U*i2)NIG35)Ob#Fz&UP7ETu%7U1zo^o)hldvObX<6nu}+SCMl|v337wtN~iipxCG<&6-ty8Omvz68T-~J;fcv_q$A)cR@@{_w~`|kS9=;)()bLDu`4e0*A=&#E5n#ruDIIK8aaui-EGCK12<_d8)H9|AC5#Ixt_0993|CN?#U|pkX!aJao8x)aojWi*D4PCB3)4TVO=nIDK&|ATC2Fpue|9+deN9G`Ou~pJsO;OguT|{2s9OIMR4pTVTR>!Gz=n3p#(*L*P4oHp%`o3i_Ew8Q%|wh*54Rlo=bNN#8*e;P1Wwzl^EOVC@CQw!3NgRo%LeLJU%5(eH)#1bZEjhy>g&QB49fDn}ZOiwej!x<#4qpjgi0YtP~beVQ2o<^w`=I6Y~x++f~h@KtMDvLEg19FY;Ss?MY*od6h`ajpR%hvHb1CsCHjL=H=^}AFwOVWgNYy4E?Wxgr7QOSw7Mv`%>|Hnl-s6cOoAa|Ke||e-H%7bkIbw$qxC*6uSu(odII02YniGzF{nf#f%^}@;o4;1qy>@oRhsmPkMmpE<^$1{?Cs_+AKhjXkbia#PH}NGNg|4v9hzMl)$@^xta=Mw<iu<%#0^1y?-ZVu16ljP@&GEnJi#1DJQpHwZoh&pa%qr;>x6O6#`_)YTRZShtoS3x<bR)d&>~1K8ZtnEaR94K63i68psKHn}~)$Xy{jB`t`-4@R45H5p_SSbw+sYkGR_y_jw>%x*h@hM}(??e4*JeqSPt=B{1h7d3%7}9hLfW(DkDj5D5pQQ!)2Z)jFGDQ{*IrZlC#^3|`|4Ha#yH!A_+kM<KnLc+KfH41~PWN8pBe1F{Gkoz6yt31zyz!d9t^QPF+-8LtrG0DE(W1hGN{`qCm!5=swNV9AvtRCA+!%m2Bt(J*Aw7e-rHz~nNnIz%$p*SLWmn;$I>I-bvH*T_QQhTTW+hveH(mE0eSyuf@KK1dV8033+*l$M+=geqD|ZP2BIa52vC;iHn^&Rx1|vQ!+hb960ZL-Py09NIMulBU9&kc7x@d{q>{Te~9+DXm=TH4LsCC(jg2@b+#oh*5&G>m>BHDAY?-ZNgIcUtw^Ij6=G<V^s>g_YfJefcSg!MSRan7Un8nVS1qi$;+{7B0G|cr?0~%2nijH+akR=MW};8XP&5vsQFT%0eyqB%=QppW7<8*^)pf$9<cRAz$J)Ix<ca%0#kljZ@sf2S_FRuGxPF>j{<F_!E!96$5+j@<1X^qeKbT9kAhjnN^XRr#WJ3R`a<Fo3&+*2Evi@`2o94##wWgzQrSXGX8C)Q&59`Pv67%<D5}K0ELkP+{DOX-5iRqHOwm6;K)NaQzyf*I@~vlFl_~Ln4J)GsTH4Ac{EY`t#mN1~XR)!mP%(lW!T2R~O>R3<#f5p>)3jx;PmqQyOAtCVB$fAs4AWCBc(EeGY%abvUN>tD6$gNN12q=wR0Kd6`Lv-qFqAdVG>kRnF_g?$F0&|Li}FM$oHLWqnTHU+GDXK9M-`okReuX(=9M?`=vmB0`J*;TJr5{ktk8AkM2^?uCc5GQ6<9adLgQ)AUL!hB!P4{EoA<!)eEAmWoPX%TxuOA0McLtFefB9stu&2)0|+x`WR?e9A*YYTPYX7H$D|`o(oiU#qa_h3>Y`?I#=mI!Sb2m=E&03DG|&q^fTYC&tyEK0R3U<OX~MZ~u%Gtn5-3Zo1g=Br2UeRsrixt`m(;`s9GRkIXVHYrP9mhMx*blfrPcY=kZ9B*1AWyDQVG%8i!U+|!Mb3gr>Ao*(&tS}st;b!dW7TJf_B?oexBP^iZ+SYVRjgp-H-)(+Zoo_V$XK~op!2XOk@Xo;ZKs6**ZuBFdI9y^B8K-EStVXQsr;GgC&~~U7@oQCo&3e&X~Yp8`lkvYUERARbLyHMiokBtD0l+C-jKQ`mnDC!DdT;{aVZ1q}N~)UdSpYg>>$+>vi2WT0m=wEXTy9<o$*9fN1`bLw;N=e;(e(u<sr>5t-`GmMTxMuMVaFa1czdQk~6`ES!EBCWKF;og!17&&LyF9!d|luI>;{qiEt#g$x=5Za1W70k7Bil4^f4UU-CSDcAf6d;!Od*&{B|7cxHVq^ad5^&wW~w?NZ|5UMk2b8|o3Iwqo_?!C+cjk-WTSKFs&cNkMrQRx~@<DUA&%EyHQ+M<yoY4`;~%o&;^Uo_W|PHa}?WY*pec@07fz(h5Mmc9Rpz1*q*_u$=G`!=CO@+kf9=*hrQj(droVRxGKv$N9E5%L&bd(gRgVaJRz13@!o0)5OUm|2Pg-Qep~cX0XzYqZ8=^W9l8yAYF^IsOvJC~YyyVM`+kS;%+Rv=ivdSxuP#9*hQ;2MFF<ZtNzq4A0eoe9j{BrVf4q`>Pe*Vaq8%w~Ug2@cypz8zKeMPGG^zVBrz+D)?JXKH<E;@nQ1|8x>?#)Kq9(@vWS!Ps@(v<;gx0PLdQ)R_sdcekYwjvst7wx?aZqjH}IqZh_g{68MDL4Y~3RIdBwrDzM<^BL0k*V6Bt$3VMKGVuO-E0H~mEkV`eRSq|efhwD;<hAR@3gymeQaBQlSxYAGc9z!))(A4648u1Ct`2i}&R3SJ(X`BwTs~XZV3<IhlByj}#2`g1a@EK{fYQ^V4`GVJLtT*iqH3(&rDW#Mmzm(ap_P8u_n!p7Q0tx~Q0t`sdV57W~nU>3t>Mh5DjO$uhz?PHGqzHg9#-It>kM+X)O!p=r=};f}ptEvTm&zYZMJLKp6AT6?6(v#8@X}zQ2?i@mQ$dMJt_;k_(txTBl3mPeDi=l*v%Jh53<DAi!Z=zqX_7xmRbXbSMg}zyq`_cX@k;c41%#7`-;z0q0BrvpzVs>nS?{6y@b_8kadnjcV~&wH$q6$wncRP*^|?|}#BQO|RIuV4;K=T5ESo(F(KUFHaNad<fl?{9P+(AVG&~@T1}U0V1sFgS3A6;T9pGRM0)l`Vgu?XC^>sY<NP3F9OoCz|zy+ro0N2?wYxixdELo$2djxjuRmK)CTW=IqS*l3iyHz$17jS_=C<s(Pu|pnd5!a5Ia2@BK+^NnE+n8M=6$bIBHku^_GsTUs`nS!XEFQSB@vaPe9vGA@1`8*%VYQ)|Hf*YAf3_TE<&Q1>_m9Iv;VI-YTW(d$EInO&{$8?s+ik5b-_uQ|6gc<c<R_Us)*mTrw@c?dxubGJPiIRJU;t;YcVv6%fVX?|b!K+!d*~bY^nFWjcD>HIu5P1tJ#wOxIk)-z)C6u^qC*OxHa@+3t4&uxN&PK)h0SBZJeEZ#P(K-n6wY|4j0_2w@mLgCR@=xt69=>;98{SFEppF@*;g62N=9X29;mpX^02B%(CCW>%wmtT5>Ey6Hn;I<%sQDr&z^r~FWs3JKOAba)W??J*)n9*u*-ik{6G&7NC0^?ibg5rnW}D%W>PRusmX>!W=&K^V&g#ynP-xL9FWLBlMS3?P{Om-XEtr(NIKhvtjlyu9o<_h@!WI^ZA%D`9}NUt5OmVGHKZE+<}~xU1bLBUAGfjP54qi>fz|-?R|rPk-1FjHX4p*MM*_9qTmtp{(|md@9J(kPNb@i#wUnZ0bopxVN2$k*pXfgd3RemWer+qco2YMS;!usI(fqrNm6u(Ehi(m@vrc}^Yi`#D5ALPP<$RQ*<k_U18sZ{J>za5}ELgSSvM>x`mPuT&9c6cK*<!PsxG55Fp=A~zD50!?5EhE#hZp*~1WIfPII=yMJYaoPwB55F3Hvt$?8hgH1@dR=V{LVfRGTC@d+YmY^^%s<P4ABKc$$V`VgZD~+q@d3U{dhGg9%m%5>%>(5RsMO_sr*bwGmX~*XcR43jeLh+=w627*n~iS2&b&Dl3-DEra9zBW}#pmdUOgV@{D%8Q-p!9;6{o;@aqLf|?!|?3%v)xS2vw7KlhB&gNE&L?WE(VNg8C%hJA6LxGvG;7hO!5iC#Br|D~U+1Rn~H`V@rew>vf)&3~*yfm|hF42qnS*tsg;X7^g5<7#1+AOf>$h&L}1`7t{1Q8xj1PqKDZqqAElZ!aXZQgtA%_~4qM!7Of6O*jYEFDuxnQAbkLrv&b<!2N9coaE?tZb3lTG#B7anbNASzaD<bs#9hpn=oC8$dKr4qYpT#c{N#hN@vuEG$r5U?7HtSs)1Lfr)|!K^hMA={QXx2h^vW4$1H&FXtkG7!5HXj0KeScqq$3hR3ork6M{ZMJat0@OWNMBTz&IheHu`L~NWlBd=x!h)o*}CLi9I@Hz+~LYTzfb!vN8n@=ybnYlIT+50zDI%h8TbEk~Uy86%7;Q)-&L6`m_|IgxYpdj6K#N*1CwbLvUeR_tSJV3YWpJ0(dfs)vqvv?WK2nA(-TEm@ul{1GKwH^L#EFI<g9};0lv3wr$C#f%QUM?0Oz+2PuBrtm^9rLSBt~E*0&J6wOW_=lLY+lb!C%Kh93Pv?PM>Y1$8rmAWxZuEhIU}rU5DKUFOygU#MEr!arz+EN$;eQBp-{*2LXjzHQ+rI!=CmbMChHB>)O-xK(@{mV1|~Skk?my9nQ98YxqZhqz2$36Mc_&RKzFpW9UXIi(>1oP_wpL^<>Hwb>fI6(DsY=wQ)UenoDSn29y}XsZ9GtBBmn%ANWT<ZK<~EDPcyj3I+y7xhOt+o`pe2D?K$y}Ev}OyaW48ay{1D9C}U-hDy9{tLZ<{SC<Tj(fD;z5TmsG;_%`z>`t+))4ka}+XGp)+2WRa-9pj6N3x?xJW}DjTB&GVq?)mKM8!>)Q5RcqdSMm|bC6e_0%E}-0MpBcg+s4fl@#ZmV41)*}7rNErcDhM7h)aAxp?azM<?vWk*3g5N63Iih6Yxvd``rzZl(E*7UgA?rwrZ7CDJq#XGLh@dW^0Q$2t+fd$dg`vGqQR|okerlYz^;o$GGJ-ez^P^m#CvigrDU$Z{p?2s3(2u+L?@{c3Al~h5RNytBpU`c8Ve{K}|IyrfBBWtUL&hdmOzxdm+E{G3IE!S;}ROEku2rE-QP@(K^t%m$kW9jg%+VwZ02Co_x$Znq2WUdiRda|Fzfrt-K<VTdvC}dKt^%A!RybT_aVn>5G9wd6d24Q`$C$j8A6V`nfjOs$=%h0=mKN!g;T^yLqHx({735*GN;=&35Y8HcVZBE<BMvC@&^kTYz$hfs%#Xw2S}(#PG(<-X<iGp0wTE8BpZbO}<fkE_7CorFwM!v(r-3)gj%OUF2KS?QTYrv0pM+5Mhw$pqlBU&*Pvr4%UG_V1zbAtb-s2_TWH)2MWm!5KU487fH0KO49X{oTl=WlJ^PXQ^cN|+@|zMnizOwf0~jtGnMcrb#){95lJ_4x|2%E>l}TSN30~ZEuFSO0rOx07!VQ8Bm$94q{vCgzz=1y{5TOg&?pellgwkpR%c3`dwhOKDf9aXyMwTM&zwKeQa4I}{#m^qwX2{c!Cg0HDz4rJYudQ@7Ltu;s+!HiFT+m@oz<XQK5m87VwUH7|GE10K5uK#n1B8zgw%{yXrF5Wt!c4T)zuUjOZ8IJRU-LoX>K#WVx|pm6d7d4f!{8^ooWuMn_L+^q4Hf<=;dvT_uX$jV_wgLqTrRCdXe6DZD%FS??g|t(u)Jl6a7Q9(&Zsfp2S|>ckE<BUa~Zva>Tyb;guiy11cL@&%fAXXQ-irD)9N`t>cMxlcF1eRnKPPX0>oI5{bp}nfw}Hdth+s{N4uch6-~Mvbdc+gaPFULM!aeloP4~$U&ER-5tvjb46-Bi3?MwcT8EVc-MQTe=<t1_h7COC~E>-O5Vsm$)T&DrF5%re_y|$B7KiRIu6?qE~(1;-W7K$MPo%nNlDSrxGoce7*L2d_x|Zx+L*IOmpUVwDlz(ryL-d9&nzxku*JM=B}(6bgJl$u`IO#B0>x=?5jrhLAQO11$Q5MDprV$S&8rr@H{aZBlkZ<MNHTen9ptlxABCFyY88f~Prb>}3)`Ot{4;Z(o%6>y1DP~j2zbsEO%JeUnp&G<r)TH+)vf!KTQ>Y3YhlZm{i(LCRV{j8mg2_q7~li;j|vW|;d;2l@)EY|7NESOx6Ek-MpJgp6m>2X+&!D8l?XI0ukeO@^&5}@UD5Hbu}81Lmyw~n?#-GWv{<AbtqAVbSv>6`=LszEJTPSqFUNo*JanoLD}FB>NZ$hSJZbl2r{CHtfn;yC!A{eJuo^DPB^bzd25G<`lRcjr+DKit6M(^^E@|==%AR;yFpD%89O`yv2Z576d>M<j2PECB3KiJZe5Mr0<x^{bUgdNaiAW5l6~VdoF^<YZ19igCxZfrB{nnCQx)54Lv5h-3lR=v~(q%{}YzUtQ<{E8Zr13g5+@#cmqhHaigx(5u75Onk7~Z7X!nRvCPQ(0h_i5+~o$8z%ZUmJ-8nDR(whLk=+TcK7v|?1J4RM-)SLI0LGwZj8=(LRnHnTy&8+Sl$=YpHGTOw;;OEjP2UO?)UZ+5X$z0E{-f(hj_`HFltU*Wm269uAEB+x6wDF#KI`CX^>1u!X|<#Wy#T|52?d0R8)&#|Nlbhst-MCDVayF-<gYY*;L&1ZmP1C%~{wLR|&idWGQf}Us*2{q+HzGB5E&qa$(cm9E`arjUbiFhhkHd3{3w6jfhOpFn&gC5M|->@|ir&n!~alvs@h|jR{1)gL>9Q>BjP^{$E4&J<C=YU4#K#3NSXrF$BM4dqSFH-}~N??s~+f<jp$`r(stRM+py6`am0#pOr)?1)4kO5`S+hQ+0Agvr!E1T^DAGSe(Ds`Q5R|0hIkPTsSWh_t0VrYG{THqOZ#0Y%zU55*5u9`{C3Ut=(FWFlK4#k;XqXCTXROuf7dij(2&w47-b;Ei7Zl5BYKe?*J`u2Yl=hv6mb1cfP&k&m!6&c4Nz>9rp?x4DXh1(pOIJMOxfYxOeQQa!0^n*%&n-N2#UCl<`Abxx4zj!LH{Z#}f4!(|$uf4YoI(K#_10%jzWWFP%5>v%k=({)i%_p7=Ht{4o*Y4>=v>18yz;J49@i%FvM!*fh`9g^VB-!YkZ89P~E(&la6jST5)2O#>12>X=9m1^Q?@Wie&@%j?4T#qRhJF?{7dilpN0eMiHQb=ho%nca{5;;RE-V$t?r>i2qQ0$;d^+ziSul<@xm?mS952=`$L4qOfEnFQB}9#qv1;)nrN}o$DGf1$)Edgs&tRgWx&c!(Qt0o9&(@*^0-X2peH31YH}uog$?H4u{K^A^W@8IVN6n!~d%R1UF`aj#u5S43mu1K2JWA*m>hN@Jw)cz<Xtf<5^X@)6e*+-?L5un8dL*h%PTy8*xGGk(IC<yD8ehCsw+qH{Y$eSDzz^G|3hNm^ym0S?np>up7w?W+HZQF@`WN`AGH|=P*Op6FI#A|k&N1s$=%aHffJW?Mjft#_)NZOTp!db9xee=ZD2QfnOOOBupT)q4)@mXl)LWENK>+W*6KZTwst*rv3*H}5|HvCs?Td+Ots*3{^4%Uka8!Gj_09$&0^k1c;Esv-k9Cqv`5ubmUL@!-L`Gk*uJpHoDBJHpDGe-TB(8&=VzD7uJe<>stg#Iewxr}&x!~~|y&b~YR?X9udhVe?4jP}7XZBL3vg-Q3NU;JY1if^iLwi=L+B?ZlNVaJ|JVcw9$n=Rh2$ow1>^nOHhSI~Vy#xc^UeUt&kh44x6AR<HfJZmS=X%F<EAgP<yVS)IY1}%#F6{`-W(x?1>vcub2xX9+ccXaZ)u#_PkQ5et=|--9d<o;r@KIC)chId2@NgJ{`6F<P`BK#<0Hi&Hmi;47Yal}0{_%p^sdc$BH>)o}5AbQJ4a6W>yEk5y^Pz{|BjFnli_>qZ4_HM*moaGT=TpHv)KfDFpn9Y>u!XZ#s7BBephq`9`LFX_q7OI#rcALAVW0q0*>E{*r}a`Z*rzOCs2U2Vek+7E=+YxD+gGx$Fr$_734_%4a;JpZVSy5zCTx%PCBoWUcxUUAZEYhqDlpzkqyt$;e{7ZI<5+nGFaF>Qgw&eYVIXl~T-c<F3J8X1O{3Vc5zt;e%$k0~-cWvaCSp>Z(X19J`j~XqkK?Wc>ku*e$2^J-h-+pe_pqTGLe0_)t$`T=vyj)2(7+8%sw0`)Edg0z9r&uOVI_gJu+3972ByIG;|$NC5D$zYg$E@y@k7rwCA9!CG0Odd%8B?4K8q87Y5_(>p1r~KDBjcllO1B?`zC=AB|GCS;cFXtSXqWQ<vPtFw{LbC4wg}63|!EG*a^{*(}KYZ+N>r_!>$aPMjFq=s>DjZmO@N@7)~;(BK%eB<cZbvBncw8+`f){;4!;R#=aZ_e)s0@Gee-Bt^SDNc(mRUsL}T9Wnj2XF~Ba$Lu=vqWr@@th9{EnjyH|c1SNL;y!T+Gw;?Th7opxo%xtrgML5A;QBq0<c}j(qVwcNgc6NiikG$Vs`r`Brd+KPQ!Y{4PJ5f$I+B?-D$K_PrR^fRS0=eear@D`r6g(7g2?_H?_hLskOsQ_lOYrF^?_5V5xIBO3Lg@Q#nl(~PGaZQW#@Eq!I0(Y>OE-CepABK?vr;`4=6Q%LND7c|1N})Qzy;W~amBc8IFWG>@E_edaC{SDf7RrHYb4Y2(iX<tV)3-2iGHhreim-S|ARk=_*`+dT>vo*GZ9a!vb&0D_J8IX;QvCG1Qz;~RbVZu>eCkC@lpI!y>HEL#2-ui)q8i(7RZ-VAW6UL|G?L7n$X^v8t<jhvye3L2x$b{O0z)_L~~ChXNbZp86u1p>g`^5E&%>>7DP#MsK_Jk_&#(8wqA>D8PE+|bA>$dKak&~<Lk&df_HMfdDp~o7sBhL)In0nuZ7hH<MueiS#%T7SqH@cM9<~7F~uk52DbQriDiqO6+oHyED?QBZb-G=SwAj@hm`q8`b1jVX1kmYcDgnTNo&mSc*@(BQ3)-1yzxrpZe2AJ1&T3q{#6agiVj6+ZN=_VvOSurFDr--ZSfr9c_w~Q@tn)Wu>TD*$ib_$km1D)87YPCIkeJOTaT{77%0=URakRr28}10ExZ1NF5$Xs5uL3Mp0D=)+>`9{hhYJll;ljkDO5b}P2BQX0<^0stSzql`UdwCU2uIqNITU8YG6Um&@p-%+pgsTN;sJs!g2?yJ{3R1P!xh_woKDyQY9I)Q@WYbMt}wxZn(}fZtw|ZXd!Rb8@tOjNsyJ{5bX8dj+=rg-IjgYKE?(&woGJ<{B<k8y2cs@p!{ZzSs|QConxROgH<|bOp9)W#}h%3uKOlR<Rzv<k;&u{hDm6TUI%x^Gy+q<Q3UA+se^h3`K<=0A?*#^Z)hFPj$*xAFh6w0(><SDjYYBCnhzZM8lUjO+RYpC7$3>bxeckWVaxRNKJCxX2<LQSqS`A7-w)27!?kOTZX%CVq_9`-d?Bwv?4;PB$zG$Y=qbdKhH**y5--vTC;44QhOhO6whdnifY9gd3egm%dp}0cDtllb1yF3Bq~@Y&#lPPcX;fwK@pvxrB@Uq<fNPMY7O>zjNXJaDmTpKK4{+*mLh_VqCJCVKew?Q{-d{yP^f@r<ktIiwU4Sc1n?eS(vk*33X~ACOv|Murc;yI;5ZS4|pAiARd|utH!iXw?a1T&6VYeh$kdDZr2&UDiwGIOjS6>NjHvE;x@ObN!bYLD@ab#nioBhZsm%M;9^~Zi#W#HSPm_@t3DkewuaZm&YE5gTVss_ojUq{QUz65FOBJ~~&3%XSdYyD~(%az^7w56MLV?fT0<XaQDsK=eA;Up3Y1uA1;gB1~s>qk9+q+m44xT4}-Q2H3z!bP)nky%OsTC!XYc=?m8EUyLlUd0qWXbxJ(vRDIh%z^+<ZnBsdRNP%$hq*-ygd_qlmHdOf!)%f4%JB`g7t%3{x$&QY3szMHjmo?w2jDU3g5m4L_`Ksz=7J8RaakZ1b${zk=I8|oj9_v2QTdTuPL}8W_<%wT1S<nybexoLL)2%(sHP2tG5)NHoNgMaKzT)E9n0g8e&gT{;S`!{TAgd)O&S6}T&(i|S{Wlvwbx&Z8#Iv#M$+f6lFA`ClXWgTRHOR|AEy|Z1Y|2rAr0vN)H<sav8wPJ!-0Lz%6{5Z9u9*x_vg^N0w2Pt)#^L5S+}T%66<V6F(Y9{0+KFHtq8oA8Ai!$<%$KxVG(s1gV*ewBlh86xg=}FPJ&W%0v30tkH{!)C5Ni%@<E7r_YRFj)7r@Xt(*Al2K(n7(PlO=)7kw*E=t*f>Zcj6b09Bk2THap1NN%0afph1t7=ir4O4oFxxvQjE#r2?N4#pM$05AL#qWE)Lz^`3m!>DK1&3N+59!yJToS7U&EdNWKu99BLyU4X$ZqDN`XTiYsxOD*ep_VcYr#F)YJ0L_%!d<6@*6?+Z~#vpI^)UnTy#v_R~MB%PoB&et_`Cj*9k$=JsFevnlOK8o`fD<LLHZR5;rjE>3dSa7r}2*(`H9$WD68a59H|ZAn^Ca9;yb=J`$(B?;XzpY4x81{R72gQ4G_6HF7>olJMa}8y>$Ao_9~>ii6_-OZqXs-)az~$r;0i<c?X@NR4^rQ9xC73><cu$osNat5Q{#%J@R|Ls;MvPHcrrvHk)785N+)kYnwP#czM%y@id4ITjMOg)2I@WNI`NbyH(+_FZEVcc!^BvQU<zR$fpWbzI9N34H9~iZ$C>C-O@$nQ@-sxXMl?JLmgBFFf5A#S=>iGwch&H3Ty+qL;rf8XYfKM}M%Y>1ZtqURt}I3wV3r)vsvwnZry08O6B!6p3`zzn0219ly`wd@!}fl|rIlC8Y8YzuBA=FAux<%_ZyGYP**nTL!=5#EhPj5xMq{j!c8QEm5@z<>+;oGctQgV(31{{BP!uIg{n%NX#djG9yQelkS2OKF~o~zU~e?>46?z9y=X@AF|gQ+DfX?)ZkUV)MXmTnhma}o*-@G_XE^Aw<RmN{IiIzAUC$BtV$13$;dz%x<5(O(ti`Np4|`7Ew|v2U-G&0iRX?QT*iSZ>Sb0hgkuijN&;CmY9?n{Y=tf^ujUQ9V7K=Aj#pBX$Cc$HGAi=cPb&T)mmh}>SIcwFaI#y{kOFn=Jnyv&6zWZby2$&$B8T{OM8}8zrf`>Hj!s;Qh|)htOwu2_JX*wTt}$DgYK>CGu%erg1ZX^zGe|+K9+A{ASdMO~JYuK&9NH|#P@-V$M})ml>Ak}Q8-hgF<YxK5EuboxcO;!VJuJQs_-IuVs0-DsRgmX4-40L4SMYv9UqReJS9~ntPX4R9xuV^KC570tmS%p%CzG~$aVoBQgXAW;{T2g6mjrw>iD2dfpQkOw5-)=y6Z){bc^qFug-5GOwOmU@g835x71TTmbredt!h=J7Xbt=kBt1m1$zdU#T_+4^gr5Lq9dZI&khF|C$stKZl&$py)VO371g<zNMOXS|eV)s#&xdkqvu@+mSw9W-te>Dj>o?@k`e_=iU#qw9K5QA<%U$7reXfFwO1$;9$gHDizvE)O(6?e;O5xC`A`#K|hi3ZLifY)v+gY)1o&(Yp*}lZ1RH?lA&rB+oZypm@Qh<i7+KD%BrobtRfLH8j_tC@$2S-tj-=pN4j-MgXN1mtgJ9Wd5nMu!@1F*x>dyShLi8+lk@`=#`Kol!#R#RBUB@OCr+y47}?1RmpYb8hEq1c7t&l`|q6J+2j3?ZuF8K;iQ^hwdPB5@NCuSXG91s5SQ+p-OTI1yBZ`UKiPWSx7s8R#js3cPOuFwyU0u&66{@3dB7F!8Lzgb7A)3fg_~SSMpR=_dv^<ksSnTlL#W?aNc|GR$8A`o-fMm#5o70l&L@N#%~FZ`jJ&sL55AXXBA}y?6l(pmvvvoAUFz7&PlR9>Q0UlXzEvDu#f*Z-s|q4q=dW0eL-UwCjku`4{8W-mWW<+6*w{(cS|sh7&mXtpxk3$RUEB-aQcm^y{{CzY&&dcV6GT;uQC@DHMTf3s66%Nr+HIgoe2SvDY}TESE)<Xe!wYHI|w;4=h=jQ=L8-_%ipm*(}oG)LBYmW=nI9v@tRbfq7t|=(KCM01&N)oGYY_kWZjKBPUwr<So-mhYmi!)M_h-Izb4z+ni#A>(`PLXcZ)<-YCMtw$gAJh`Am6fhvqcfBCO?qxz}l^O$n|qA(=Si+~->z}%E387_1E!oHa4TPnn>z$yq;l2zY0n(q)yYNfk~lbfZPt4?IF9b_oHn{JaJTs%l1TIOdmcRJ1(wYRx}hL7DP4u0*|F5&on`TsK*lPk}(H0QD90S=>&>(*KXz@3Qp2Lpg^<{IKsymG|eu|-GZz|iw7;$pfKjl?1_=!cm|G!_id&oX+kbB3cT>~nz)=utCI&*|YO7=N-ZeVna}-%h7zVr$N05|1@WHR_Cj)0G()@m{a?3GwEgkJ(?plXa6WL-QJ0?Ej`uyVqx&29ylxA*x9bxSb>bZac8(y>BZxfiVj~UA-RSLZNcGTEA~eS;$Q>rlu?JQc=YB@vyS#RF(Cq_P5EFQe0(HEQ5d~#sxz74LTH(X(Xng*%>5@S6QF~L6a|X&*R{E-6%ai>YWeC3nH*ddYPLg_q*5lU6kp1(1B4IGzR_8iW0&J;uPrgCXoX<ojy^@Ml5Fl^%`NfycnpoDjvCbw}QW16v}~6v&IAVWHXE~9i`P9$SM*ztI}&nTIhlig<E){B!`Fype(M&M7~qQ;b~5!0UrDM$q~E@jn=@1oy28@$^Hg2XaOpJJCwp%$HlE5bWi1R?!n}PwlZqHJ#k?@_})voi*@M~FdvhvFyFNbQ`RAdHl1}EA5ja>)umTc5{Lbff9#S){KQt(rA<_l=Zp%oH0Wz#g>|TUz;c`CS5=6nBFC}k2l#Qebu2xKG&BIs4l(NCh%$rY?MQIU3fjthm5`hvF4^ET&#-^9ZkQM-PkQ<fIEYiv&_n4P+QHhJBb?Ck6LcX(Cda#Ipt>GLywt~UC3(bc1W(bZ=X3)m$z91f7-d|Obi}D=uaT6vd<PdS%K_Wm{a#gswHO=46~^O*_KgR4ne24M@g*P&P`Ve-Nc{g1;0b9i;U4A(KCd*fG(;j15gzn7dbu}C#FqBso0^P_I)za9(Rf{UaJZ8iE>9qrvb`t|T2^4@jB<qG@e{%D(bemfumA1nop??3ezCLS4w2NQrjcs&LiIDCe@Z0a2OHN+hW8n3!!1)jk)7gHzfT7$Db5I(@pi3|ia>aDQeam8qufCSQR0~@Dbyi7ZWTb42UmCyrg8qK1M)VUWh!sRNsZ?J`Sl<3haLc+BOy()%rydFY$qFsS$P(hP1GLbG=kYkHsY9}Rxob?BPJWw_bpCM@QA@>zaWvodyyac$*>mjr+#EAESGarvr(Yzkv=Nu$mF)-BMc`CT~piR-m-#hZ^@U{M-1AV6g`n=8qJuv4-`ve%g8|ZE$C_di_B{_ivR^;&KYlg-ZaI|&2I_K31CPL%SbU#9Yk>qURY;PQUQr^;zjV>Bf6@$p<S>|NCxap?YNVLSj^M87n@Ej*a4svXj1-*fw<)G$jj34d=cQBom$kyu?Z|!)rFSOXXD>8v}1rZOFqTqRN%mPgn#Ekcz0c#Q3VRgr&g#1qlIKaAZT%Chw2r%W0r@2I5TA?egUq(pUu7M)uslNb^L`S;CPD#_302q3?-4dnJe|xE;1rvugz^{x7%T-fL@(-m4nUV!;Q&9j!c+}BPB_4%14WW#<phog$QivQwxU!Y8m?;D72ODk^>r|!d^d>yiNw$W5Mb}Ck+@D%cs3Gl{^Dz`p@vS+V=WzpbAOSd{UY|e$|^QazBijB%@kBhfcD>YRIHcC_X`jZXW1mjIosL3iR``aueJ@WLSFXTQQOFhg|?B><7f6YGT5ge^|oaqI<evbQ?7yn}y_%217z{jQU)k6@R~g(kvb=*T$A1iGqZMhin5nv_S11g~*X_34qOxM9zoO%YdU()Eq~ZO-F)$7^;~i?}H$Ze_FS4X{vj}6bFy58RuM&E9@#$2fRIu0?vIrI}p(y;Kt~Q!o0Su6PI7)0lu`54e&D7%g`*->)0fV7r`Ow@K=-4tkHN9%1a4)sw7`0j9|+)`|*KVy3m^@UV@NBYV-||^|<f>R|ksWUu{hc27hVJRRzHJA-gJk<yN%4G(jw@BLU+|F{8axF16&>{KtmopKFQ@u<dT}rb$iZ1+1jLQLai%`wrnh?Zl7Agx%(r)FG873EF3%2FYQZF-uxs0{|mQ*5f1Utr8o5SeEMfUuD?70mo`giWl+%G^?K`@X@*x#(Kims^gjLDr4c80${ILR|STemDbNiatlayYb2&FH;0&Z7gbtI6p(h?to=o7HHU!@3OF)Vz!TCE@~3cuU?00MM}M>d29MW5!&h|<h0x(d)GE5ffcd$9)@Y)o>;XiyVCjQA@XLnb0p(Y&C)-i8e-$j-f$uQTxqfwp38w3nh{Pdf-OM3KDQ3L`Vtro3^fsvS^VGEHeSHT9h>QN40%?z%Ej5sd;CG_#RD{z*FSnXe*_;L0d~ZO^vJsqd=FstyYvr7?1Nbc(RRs95+@may)3=<n25k{w`0C8@msvq(VqUloyItLRARC$CGsYC<V>Sr%4;;c^{qFCe==z`#2(Tpp9?)F;u(FA?eO+j$GYZY>2nA+*V3rmAeo{?$f<@5Br9Kr;_me7imXubWWI+JXzw&@ayA2|qnEk_TuyM9*de{?5omwv<!Hn-fC`}({OYgX|3lFEN-VhuRpFF(p#DG8&7<{ltefuLF<R!)8!E`$xE%XV=81`7zDcVsWcJ4Zo(*5fEm?Z{XA<Js!6-|LRu9ysC92c#+k`2VMKC@3;G3zQ3YJl97XaS+Gk()7Vs%1m{FlLEIFXs}iwZe}evSZf}?J3QVp_x9z_kl=_(qY0s#0FV`j&o^Ccpl_?Jlp7phzRt@)#Z;(u)`#P+_8LNlAd9{K$0OP%Jxl?wDd=6xwCiT$bOZ^AMQCp>Qh<A92g_b7(_X=(9KlDD2|1Y*FZhPD^`iL04%#0g?(a80&Y$k?T~S89_iFM*3=09uPlS3v%Fmyl5Rm@@Y5d(iK4x^$<BN3wqy9P9Wb4agom_#ZSgLoiBGD42X}=V<6&qD2~@8PBH%}GGp?S`!X@czQp^bXkLNiRwVsOU(O<oT*1uZnKmRI`K9}h5FZEmE%s`@G1O)h^Kn%<SsUg)0!MGb#QV#x&qU`ShufB}ihq&^mqOVfKX#8AoB_#E8F0M5(aKOKrqC}@qHqyf5O~G`NZa1PXu?GqsnJP3L)F(jwHQ%IV`FzD)(Io{1rP@5vDJh)N97^X5IDlITT17(z@BcU+VptA$6?>-|`ApdIiyl5c9w3f`Fbyl)reL+HSCXz$0!E#??Dbe`Aiv4`aDsg4_{EZh1&|HnOz&Q6x!6{5A3pqH+PMemYsaY75vgRdu7w@u$z3P5DT#g!Iw|qxf7Qq<lrXOey8yHbOHN&>aiyYhMS8AjK0!DTillI%eJv#BThqHhR^$3gfKG?#*-50SB-bU_Uhmt+usf|V%$#wm%4a{DtB|l3{3^<UiQ^Pt@LhyQ&R1hpj3IGIf(9kGCGFWD6csAgulpH-g+ko4FPAj6(`}#%Je?K&LA)VX0Gb-`d_2G}p2gBr%1QkMr7-zY4VdBLKY6%W*h<m8_)C0$9MfoH7EqE=_2>i*i#@5?ENq?t&JEAM+{7fE8!e8ZK*#!F7D{O7ITLYxVbcmUMqFem-XDafFRg{lNqli74D9J6V2afG(@^9O`)XIF@66|iP`&+aR#Vi<H`&elYin*n!H$_93>1Q>CzfjF(<SMW@#AO)#TsbLF9249cPtVeC+?56MH4M_Q+8?@G;li?yBp!U&HQpibTS*{z+!A%lhIsJAleYzmG#5YIkCuwY^7uVza8+r4s0Ho4fdozGHZtF(81T;lb?}@*O+KaYlZh=^leT$CgrID0XN-kjB!>PNG_xK-kbK@(RNH-x$7aS@jT(H>RS4W7Wa`uT_%c#wD=Gb|J5d;K=@!OUGT$^a=qYoxEXJxtr09Du*$?4!aj)l3JT_8xeATpwZpUr(n9{scH&f4?pgj)YfxFRcRuC;NQJj?zwxqNS{y)00|=;?!*DwShmmxtEj3QJWxUvzhM^XBy%GwMytVB)mUL?=wQe{%i!Zv!l04Txgq;Bu<2XM3c$B_!v4|xjicbr$bl2e6L>*B0m9d@J$vt|rt?jS|N=36!GaN?1zD*8RI2S=r`%q^;47P>k)UwF$0RF6NuNv(#WlsAu;x1|@>>#-3U+)_0`{Ewh_x?r=z>g7-3Q;9t53-lN4VU}(Zu6#3wz1LE<ipSO`ft=M>p4++b`TXM8!iBk3|*2LaG&M9v9pMUM+Xw=#1P{NK>fh$Y>Q{YJsYw5xF+HGePu%&K}rZO%mDWnZ|>N@IJ@&4cHu&<x+e2EL^4A^3=8Ca_WExf&NAa}wXDv8))>_?DojI%&ohCEalFI;QCL;4f4myz0-JSymPB%m=OJWJFv~MwkEnx$w7G+>h`vA7gj|U6!SS3CKw>sy>$SE7nw)M4UY^#JX<BJ70UiqnSzZ0YII!Gk?jC2F^0v-5@}&YNcwM1KP#L|Vtzj<}Zd`T!WmqGIiwo$`gRrRe761Kl#a?fo7YII}$R}R6@P>NA^{mIV?)ou|h)o>)5WcRrF>fw=O}z!h2zwhx6K3<n&n_iRTVfwrhLs-v|EDsZd|LIOeu9mqpsq|X#((we-61%~Bq13-+Zd?~{PzSLc$E5Lv!)cg8iPDep<>VqC#;W(Dq4LAsb8(pWwavTesZc9-oOHAltE2@)_@^Qju^IIb?;@NlwfGFt^h&O+RLn8fTApQk!Rs=2PyYv<7<DC2V;Q1ZuOQ64Yy*3_6AF^Es*fx00f5>Zzf**2vHJvbzv6;t|x6(WQHaWo-nj3%ig}kQBeaU>Am&srg8T|g4kg;lUTI^$*F;oWp5ZdX2qhuWCiVid_GuvaXYK!VH$X1GNeViY$>K?=&3`rii(!L?TnZ;<dmPB_^nZ>_W?XlS9Jp30<9_xT(-Y`E}NZXlNl6!mN1|M7S?l&v_TPajXwwu(q@hrlB>vJm`MNWfjTt=$hOjV`e^FFW^F<YV7Cv!&}V1ppi!^Z1SFZdc@xg=kjfjom=Vx>QE_5(JpGB3=b%I-tdpH4!N{FYkN6|^LNp1HL*cgFce!NqI8sRAMd2;8c`}wJ^mHnuruO&W&Acc@k>dy8HEl5W?4}WbfYHg2_UgabkOXG<4vHHHBt6e=K(@F^J}bFjV$M9NuA54M06gk5^<Lt2_+g#~ZxLJfuFe-pft2P$@$(3nDT}$WW5-Vqh1P5%)y?ckHtU5<oj-HQQdPWWjq(Dx)fr4$V*VNdUMztwRuS3>G(+V%h_WK2ml%O)HkUmG*G3{IW*5^HInZq0D%8pgvE;*A9R%6792Z~&H;>HRS_qfUULMBeIYz&fx^i`;M~rR6(6mE0CzvK}!Sw`iVkE&ZY^j;V#E;N)UnW(Ri*&r*w+F7~HV$T`2fHjQ%F~%~Fjyk!6D)zKRRLfN?uh}@V&7tcK1mOk`(O?PD<7Kxt#@FASn@>%>6JYP%fF^6!(6AX(rDj#BzC8N`0N*rav}t>_X@se6w^Q~@@eZcx0JXKxhf5RYH|AaC}>T#K0cMnw#6aGo_A5W3riro7YX51`Wvqr3g$5>&EtSpnm{uJ$06mET=M27hzDj|32%{o8eXpokNJe>#IHMB!|AnY#F7pZ@lg<VQ3U^`8?j1mJRzEC(%lAtjQCY&=xQiP?XGtowga%r^akU9wQ7)-om99--^S~HhaI0GheALj3;3@*W)$<WGm?M)@l~*pAZBTEd!7k!>SiDioXzAN*Aicn|A>8nV2GkASwO@&M=0pg(cJReMuJueDEM*gq9yIz)<cTQD4@1ezOSi}6+hK}sI5jb@r-6N45qC5`<T<ZI30WB2T0?7<F^1W1?Q<3k#O{NZKC0<2b{UOBVx0Gsxa>DH|iEMkH;T;h>9i#8}QUIz3QC*V%>-oh8;}do}MQ{XquZY8<a0rtO+X?k?k-Ut6h;Yc0mn(I%%(?Ajsh--ONvOD{O}#f5w*fLt_3f;i_YnyD&!h9yqSTa|t>l!wHBDQ=LPHP0)LAfI&=kdQ;0G2taceoCkm5VADsRI(?3_{O)xB5xwo+!}ItEt|2*%%9~{ho6zo@S^UVycbXC@z)@lI7jtb<3=Xia!5?!G*8c2WKwkuSB-ibMiT+4I!4%qtA|*k9$t8fp@cSf*sRpapMMphpg{k7BwP?@$%qP5n_dEQ#@?~TM$|-gYgTW<hb%_tuK3ELJOzFM6JhNDjdSN8du5MldsztSG>W%WoLOasHoStMMn7dSziU#OtQT*qksCQd{i9)HGuTNjh<o+uK>^M6Ea#_K+K00jT<;K3%2n%TWfmjCdERany-myFKEydnkakayxC?f9fNZpq$PgceWr1_p7P15)Na7Pi;^Vmldh;8UxxN&gsIBM}U{;cu(TuM8^r_pWLfWx`c$@Mefi;k2pS~^~18G}?@`B=1r@V4p(7rk@_(78fib4!@@2!I-H*$JBH_7wAYXZ<WT@e@$+YXANT9d^rLcDPLg_0)Gz)$E}XTH0|o=T7<57AfwGh%x;y>VkaG5{u%m&ivroP<09)lpvRJe=2oPn0}Yqz3u#kF*erAT7}Nn=?uL~8Ulor4~TL0S=K&6%WQucyq7w#1ax+Jslr6{04CS1FeA^6sgiB})EJ01NCWwG@uUwK`Cv;M#B{|5To~3MQgK(C607NIG;uzvwiv*wZMiEXPw(?!#(yP}8UQm6eGz93)_T&v3kzCGqU)XLsT9Wp?vRllb<N|v=6+z>oZv(4eb-sZdFu8@SQC4dy<1eNtG0Z{W8Zk{&xJ}{^pyF^KmrucSzD{nQ@^zoQpOo8Yv7XNZV`^h5%>8?>Y)2eE;qU`|5GoyVj+_}C9gv%dJ68h_~{)7e*TK(f-xY&^#Ox!fO(VcW|*3(u4UUO6}MrR6krX!J5C2!QyUo?751?Z^<bBBe59mrr2e{QgsMh5lbb?K@>7XE+5fQ4e-#cg4~5)ryRBxrBSZ2Vr81OD8&8<%;mB@~4M}F|13LeInJx)(6BIOejRn^K<vp^+l6~~81U2USKjHW)dJ*dQ-mnn8jVDL}l3z?Fb!!pG<(fU|B_TC++PJP|j5F-_c9NdCa&HpJ>NK!o5!UDSLb59d{pl>U4o4+DAaj~@agLulxA*C%B^DeM7@`u`ZZzujD~sY7n&Vr%b~1UrQ-4ISdWi5b#$1vduR&hAfYB#m5mYaW|E7@(J4m)v3X!!SC75$DnYfy@JSW7{@t)r{VHjl@=i1j*Z^VB$d%aE>3)5)AFP2GAKOin0EfX@!_ipeRa&nz5Y?E+m<JGx`HOZU+H1gH=`)nhD%qv8)UA}S$e10xU<K^Ec5@|AC?kH)E4krrOP_#?bwmO2w3GN+qWMyZ<JidItv}XkSa(+}0h-`}vbEEv&4E^r7m843@Bj_8QUir5FjyZ5R;E3NEuEt?t2Zli56+tXX?c`;0dS+K{Sf7;J9TLpaSnixGA_}w{k}7AJkISj3>eD|dI<-;=rzHzRRTdfzPKl<n-)&72zR2V|qvP|LjJA0k=U07+B)X3Mynk81uN07o!lDek+<z7lRh;*cLQ6`FE)eY>TCLs?u<CYK=$NxBG3eXw&Ma^jWeltPnsRk+C75H3+*8UCO<oXGRsvnrQc7ZswV8-y0S_6}@s#>buEmb!nN#TGcqL(O+>hL_wT02z%A0gh9;<F+0u|je8UNie@VuYjaT95A@a&_h7~mFc!mW+d$7EY{PZ*Ol($>nb*vg1G)-ZR6L2y|dV3^K6lgL7^Vp_XV-i}DomONXrX8wAJXSLu7xpvIU02`wp8Ynhv{~^q}LsQ?KNC5;smBSC@w0u9s>R5P2HzS3arJ0c03lInVLqsG;9~cj!=pvGfAsN)Ne+CgL`T)i9Bi%s&3RGSxfM;lUh_f8KQ`2;g-zpFfc-Np*AP<ul)v*n-LI)g^N>v41lkdr{4uKiHo*HxLq`4i^fV))&3;0ilAy_RNgKJQFc!m2Iwz)M$o1~CpkF^)d_kAkxCtHf|g(w2yP{0piBQZtJS*6=SnIm3{tus^zCDxRB@bhn9eM=Aw-)4^VI<{_uv^aV@0)u^zC&2$Doz)in#`F^eJUE(YdNJ#EQ1};1!=w0ukn@vVby7_f`#Qje_R5%XBYU;5V)FC~SN2b4lpao#!bBjart;&qrD#dgB3?*bj|A#?WsF?zo|8@adsJ#WBDLW^;fmlspcH<%@~KPzc?&X%Xh^!iC+OK%J(a$OVgWUfTx3j<Njlx7zTncNzfFB{{VS73kWdCM@w&&bJbPNB8}$b@L?P_k{RSC~=;2M%W)@t34r~rv@mixSC>D*?BN~Z=s2Uh-3NbP2c{--;2dhP7h3r}%#ycVzDX3(!e`-vv2NK|nF<g$q0*=^^Loxt1_+vFSV3E?fzk)k<<(I4+7i4`Hp^X&Jl<qB#CPyw#Kr_a}p3Jji*0Q4^V0zd46Ar!)e}sj|RZ_Vu%PtD-l4N<XvM`g8?Ls&?T0}bwBFcx3)NDvEHInYxX}d<i?5afxSZVOr9s^u7LO1Z3d>7UfG@9fI+Rz6+lxxp$Rcp>}s;D^Bji^UzHY8qu;KujjpS&F7-osuDs;@GwcFA0jE<D4EagZYsOiYtFGO49&ABLH=-L8g7Eio%ngS2<N&N>J!pR>Np;v$k%uDgt~+2>B(8M$DfdtG7T4tY@UK)_i25i;Q@tTg7*vS*EB&;&zo>Mtq(tp&T|A+mHwwD#U<*<}Dk?FYq9AjxV11?i>=lgAP#BsMrS&D&Fs{r1;5UC0y{JdT`9H=ebS>NoDVhL<cuXmXuEu0q@m^fFIZuWpIF9#Ez2uhoidDXY1+rUD?H(ez!KG@*pAE1SU7p_TvF)1A=emJJY2B_&=vmU`V)1#zP!9KPetzgb{>4Jd_W+`)Z1{bxP&+Pom}h+dB}FIgzVW*S2=M*PzaT0z_v`+Le_-0T&$a@#u(R5ITM<;O@<{tX``6{z5et!Ox#H2!-VRgw0Ya>l*hmOjL31tYWti`9it^(S=;$^g=JI0;@CHez6g?uKQQmM7hnUsKc!rl3)jAb!ST8z2uZ=G@s`a#0se3F$>4N{i4%Er|)7AbzqOUD`+hxm7J<2ZKJxCII9CjS!y*nwOIPS|cf(IrfF>xl`jb<!YM}6qg7v+oU2zZ`6UpvjAck<h`_fnZLw9W*_IUQ>$Ox(lWL8Jhwcx81HWLZ<f>|UX{wPLMAsUzmc3^sbO7#b*wtgHlEPwIobJPvd8`rj-pi{U5%zlY=BpUv`+5YfbK;x_z7vC0HZxk`|9(H%N(-lMxBh?g?ssO4k5cKES?z1|6O=D^;BXNC%8YcnN<0e+#u5KO<s+FV<+kwBchAuL_Kv4i-Z|z5Gr6Mngao_h1$KiUKHt{w7p=q)-DQRo*L+JKvlbU1?s_I9Q-r4kKR-D2^KYtoACo2{s3zi=~EM|q1C>7GpY+2)nNOy88Ks`8{ok=cstTm<pjW3J@uyn?sj9jnfvbezjn7<tkONdBofDJ6gJoM*nZW3GSYd$=|E7}KN*d(=)TU0n2-65<dN6=?$ZV{3lL0)IADWuVtsD#`h964k=r;1qC~20G!IkR6jK!Iwp}+ZqQHt@WTk7HuEc{jBo%z53D5<`Hbl)D^R`5ZUlDp8qRZ?CDX%*yV|NOk?TuLVKqL@TzwO5fUMSCMlcm{R>jg=c*OXk-8XP6q&b2CASqedwbLxr!(IAwEW-Eb-cF4m;o0Sb9*==9laG~7>xkR-$HTbH^Lx^YPoY6%(lhZ!}5oj5b@)QFZjnf<&8ar>BQ06ZMuA1mT?tCE==D#o&TpU<<xS+l9qm*vO#1KPq8!$zV&Faq>sryQ`25yJ6+C=3GjlGCSE!&hRf{6vZSH!m<py2<{xw3wAw6<C2J{)qr*GQ9Cc!cHBmUp%S2<unhD4K2iq$dZ2*2nI1h9z^jgqqN$m4b=)T;!$s9VhiFj=>1JL+iYE-}To;LqiB*kbY}CbkmKzxA#MI^B7J>7<a%Db#1iash@BDr6esfs-$xYDM%xpbuGXo12W6OlyG+O`QhrMJt!^xE_CfBqxuDs+S-i2Hk|^D$IhV#?(SxlR_SVI6wT-{LNsnN{#t2ACOfH~)gVMbPkr-ufJ&%gv)wfl$Z?v$+9<mdY;%9x^%z$3N2AZs(P}j6O9iiLQ3yZBMn*$<o>;j@S4$>087~hYGVd@h2O!035QOor6aD=*3mXKYe%vblZzJxqCnjE=?nu7Eu3BG~LR#&d{hYltS+=V<5I*s%LjpyIvhB-fyJK$tQMsM80P!fcV?%cjv|fg8X<|Hp*?FApwM#NGM0NusT|0VMr_Xvwk==_IU&ZmfO61%n!AHHD%+;Skz#a6O4(jYQd<bVXh;hVbCsi5dh2LW;aR6xp{){GO&0}#dZpH<BowJ^B=N_Uz?ZhLa15b2m5rWZ6m`#PgxcEK!_?@ylMlZm*eN|;@l6G|-Ub#-QNQNjS5M63U535m58BXS;qM`x8_01G^=R@n`(1S-j94=9?^5ITH_c3;&Y5Z6!drPB|4p=<nxr1dk`Zk~5T~+-l#FpCwNiodBO?}sn77L(kcY(mWB(;bbpI*v#7&F12FPhmf^Y}=20H(A+-|<E)#-$o&dh>{Yi}NX!&813*UAEIs%PA=l;;m4gAn&<clS1jekZQ4cadot+Wo1%mgc@L9S?PN?A3%W!YlKi3AP%dLA3iS<I^nC{NF)#?OG)C6h*`O0Pk@3VP?Zs;xuK&ay3NCyM+2p6$VSe?J?$tkArfwIz<yL)JezW~9tloq)-Lr7J;7=jvqGtChfyn8L1p5AP=i3h%EGgO@NnYEeM{55qGA)`oRqp2j^9^J8s+jml`F(FFzbB!43RXYDXs=hI}@{ZbFat)VO`NS(m(mOAw-=y+vFxTi0x7Zm37Njzn=@`yS!XB!}CwdOnkCSi;4hG5jL(pTs-~=^A%lF$V|iDY5Fo`7KEr4r`4ZQ)as}RvQS~pd~hqUZBtV`R@)H}TCSvrw#m47VTS0Jo2%sS>2Vv7*0KG7y?T<bGTh+41Mk$5zv=}z4lfq6u}l)(NKkIdhOsi<b$@idZ51lBIp3+3qF?(6&b|7`y08^kU;CVIaUkFvoIVk+Ia(s+We%ph6&p5LR_-=*(=6h)BI1EQz61>j;_22B<-H3p#0UB32wBjYj$=tZRJ5gWL-Hp^F*4x5%cDs}C5gPCRX64MD6k!NJ6je$XYd}h@@%_!sQzP=2T)BRa7aTzxNprFTK-oTYi(s>!j!)<V-9omZa?t?>o^gIh1SSUWD23n*#W*8Ub<asl&h)XC_Kg!ofutN)&ym&`YQ$0M**5_024JJbJGC;%+vz8945d)g>ftWUFE&27p7g&d-+XSvgy5d@1<L$lqsc@k|=FuI1Et>2nj$QDFF%r8Ue5~LVpTr{Q2g6b~K1yl74y)R+V#o(V4m8)%Esvk5uYzZOFTk#Ue>BL9U>4ewMAI$*G9?S5>iM$j#D=e*Ya?m}>Xs2u8`h1fc~=kpJJh+*ZoBafDC^$?`mUQWRmfCKL=9Fko08I7pg|1;fFC;dqpQJ0zmQbmY)DG91R(g$IM-;FvTF2Z)0T?JH;njr3?V(9#GX(JVF+pwdxkIyN5yTx%fBqG&!e&=RRYX`n%(Xh=}~`TkS4{j5+1g@F-uJPg%lbR364<sH3#eBJEm`4#f0=)Q|^QjIPCvkQ;10U(~oE<hk0%H(kPMoRe^*=MWw)XnGX3i%u4aW(|9o6OqLTgcH)%2dqtkP|N6#PFC*!mjTo%fQTJU@HG&Z6h6SztVOU!i?`dUw!)j{x;Y36W`}A^GI_HJ-?mq`!C1UV>RJ_dd8Tm1Ux#t+zHclP9G8q3oUP{;8VA)-Oq31eZE`Q-@jysa@yWo>mHQg?ru!@%XJrI-uHx2B|y+;Ev_50^U5yOJ^59Tld0-!%NKIn_b?}Z+nh1m>gb&eU1Muw2h#8$Lm$nETmCvRO13fFr?)i`XQq8-6Cyew(4z+KORu{#{Bv*Zhq;(>UPvkreuws(UtqzuIbqB|Omsb4|G=Lp%NF3LB`m*ku9X(<zkU3>{;x}*=R$S#WlYs<4sv@?-^1$~mgf#&m$lKxOi5NrT$}6G4_z9_)LdF{4CyZS2OA<Z<fS;2)}p0j%tvYUD=ss~ZAt&znk+voaNe{3xqP+=)1fbe@cDpE_4N64YYb4f?O8ufJsZh~440{Cq)tsWR%;C|?%z^TZ*u1<;&r;4&BDKZ)l=)FO;-+Mvw9l|{f*q}s^0w^Ki0WW`i0eV&6az4Tha4w`b*Y*p6`Q{P=KDDGBS&^Ifasg+9}FyPu%-(BPvqT#M4(3PhLwz{Bf9PAGh%^XAZ-5pXXt#y20E=#d)et8-o<n9H!|8D=BG6*J?*HGQGEvI+`+`%%|=HO_6K8{a}Cp=X-2zeT^RPgAexqbMEZ5KDs_0uTZUoHQqespqMSvJbM|`p<2R7D0H|I4iM2KP2BJ9;jvV2zV`tk97d9wER9vMK%qb%m4<bhEb7uA$EjpQ8r6V7Ge99DqJ;o}0D-6gS)m!xB8t-{EEq6~2M`JbiCC*ud_PcLgg{VRl}vMC0)+z=n7~Ms2w4>Z0YrRoP_#IafeeU*aPU|g2tpLHA!J=L5VS%n2o|gjbeT+mG9+X|+n|85G9$9du+T=7Kp_Ph3l>PuF_gjJfr0}a85ooU1Dm`ZRZxPi{Bfcv%hXYX9j#lo^gh~lza#3wxRu8_;>}$rZ0?f0yZfvCo?HCrp8DuX`?e!>>+csXJO8I9N8O+O=v(}qdD>`StGcW9_HKNfJ<Z;AnBCpf<f6NXGS}7Bzp7nL&N=M<?bzv~lQ+)r@ZEA5G(>BZbW&_^=j8uKL!&qV5LkEN#N7u3N$TDo&USb1;R}vLtVEYuy5a~r5(8lX6c7!H1mbWw7LuxKiFs@smQgmTkW;zTeZcinQmJ>QR%CfFZ1xc6X3b#QsGKBq*;YF1RkHO5God^2osyR}PCjXSAi-;#v~$`#?wJ1>EDqhbO(u7x$#oKf-o4x|?AG0c{5Z_#$Z0eeMMqqPpPo$o9=^m+Mctmfbwc97#0*fa8pqPH1O8*?1WTf#+d~9{RFH+&JQ34B7p!ztus%9Z-EY0FlaL0ehb&lTpRKEmh6ej5CFpAdm3}<$E-D3iqBH6pN$6X0b@y09gmR`#806U%lNH0VmKHiL(SR+agy`nTXGM;CxpT0>(x955PHOeQ(KnKw5JLKPc@itk#eXHZks<>(SGIQ?5OUM4mm<%Rzfb#xU%lu1-1<_!A5(F?cXvnW5|~U{)jM6db)|2l^jbX-f>FBM$hy*fGP+-Y>W4Ly3WiMw-KO)9g(^n83$_AK(}xp^ZS!RhV4Yfxw`Eirn1vpy)|I`EAB3F>MXFvM+na%~>Fspf)y;h|dQ0bDOe6RX>fHB)t8Y)?z4GPS<&nJk$2kWflaH*e349I`gH74gDalDmZM1Pv<1Log1Wj17U87o*TP1f+SXpQ%2h3E0Al!suLA&pv@gkcX|4*Lqd&8Y`xleo_ST20f){jruG9^+qt2@$6_?OYRq=N_r*$9B}S(>naODGbthp6eGO2h7x^D2lY1jQu6T|F8B0X|Maa`_4th+_nn?gODuRxUfE<{)RX`|uOo%ak)sOMkt9{SuTgYRI^(sESr#T+ZJ5-Lhld?PkWpVXCkgB%?@n`GWKRb=!Vc`M^D%l1+ug<zdyzQ#FuwEJxn86teSRnEb&f!;%wdT$A+&tm4=0y+^pk7D(cbd`!e*1+CCPWd>1>*jmLB#G!EMdHR#>0Gc*8E_i;d(AsKljmJ@&3P2TsYu;rNb(Fc&*OOBJ;1fomEV>ib;7Y$QCs)&v{PV@Yqk)HT0s*}T7(pQOG&r4nM|I(~aBx4)3|008mA%f3>0(VA7J$Pd#)i?Okxqi`*$>~qW*|@F)G2aQ3IWcwmabOt#E375Mzmvti)|cbyyi6zh7LCEd+J?B(`dcZ=rSR)1+@CGeX~m8gssb&$4SagFeHNhO+?TOxtg;pKlS}mmG{fOG7%uaExQ)$A<ED|cWv{k4ai*sKecH-tRjY08~T8z^IHM!?r7cg22=h>@k{m*_g7?s0MNr|@fb(ehBq%aT9v)5Db8M8E1-cezN6t99Ep==-!Kh(fnz_@SsI4RGrS#~I*Mf!j1kk=5Rs<?sZ40qwC5Eyu2REyKe8mDS%QW6_9O+z;!U`z9Yq$0o1a46wWM5E{}uQ}R?5{`VFOmb6HO>G04}0_|B)iKqG^xPgWz~3yHcrYj#SU2u07LIhg4QG1v~BCTKpev-1YV3cBt~uTXU87_ueu+o!nvFHvl(_S38F<qTnUdnO^!ac90mkyR%jK+Uj86`=ZXu;R_)Pz>%7iuwPO76qbyzLYTADbEzjo?g0lYyuNftzz#XTMy8$c;SAe3KKPU!08#U7mx~Q-BG98ZEKk!(W=V&cb1Rps&rv$c>GL-!>~`#`v`1P#VKMlX^$`b4h7RnO3<9)jCjW`YVc@B<ZB|XBU9nkYA5T&^_<8<{jo1VzFDfqz3&;gGjw1Nyt=M&e1IC}!ns(vD>h4Vndjhr93v~fPSQXJQ%w(rGHI$ka4K7h3qEM4^Jt0&1@LMJ^2?|%-Z3;v^)TMj7&?F|>#Tw?<900AgUjTFRmHnWn=kmVVi_6IutDs^tvV)!R{!30aHauWN*J7})-))}Ik&YC`6>Nc;eTlb-%rOJBN7%X`tQ>@_P{q296>cWr(b!N8O?m+`35dy9jUf2yey5pytA%~!)Qy?W2LWx5<uW-+v`>L8(wEm7eB&F4S5RE~f0TQ^Cecyd@>x+)w?9H(#aqB!F?5Uc5E_lisc^))VNR)|%rM7$y6-zr!Z+=P-<Te8kST!;%v~-1bQNJNew^NQ*h~|S$glX@s@Z;8pdwwbp>2`%;Yvl5uAH_rs_J@iNxc#m_h2SF&WS>&oWG9JJ}J4ER%SuS0AQK5JgEv(U@<{X$UAC_J156PW;ShLyh(%rXpEDn;~2dFa_0lG%_cHCf#?`FjP$q&MGPfej8r`K?PMx}WpOG?|AuXW7Z3`CXjQOA?`kA53nk-QwSPq=0&?x%g9!HB>)2gwQ63xE>I0e-is;l5Y9bdfi~ddAfXaV!V{F!csp4$s-@B6d7q(6?d^iekr%D#9l<E7D_lE}?gxJqAKX_{)V4S?Cl#{qsQSJ=BC{2~g0;lhU>2E=7aaaA$r=DEF2*5G-Vbh-kqSKYa(tpK44|+W>X&8PM;696dvn*Gj370hp4GGS;vPZIESO&|sF~n%0i$n7Bk)e6Cz!AlIfVoydJF~sFvC+gd)KY-Xw@z$&JO{qIj~BoT{2(~8coHkM-!t80eJUOT7=Xn^eQ|CELqfpf9<tP^ugg}y2&drIUQ~$>V}WMjg%Y!>&@pMTwSA_EJCgxMsBO*pjH}eh14|6x+uoMgF0qZ^Iq>(0IAa)?2LwN^x31&50&1o|iZ_R_OHvC<r=fUUoiBXuO>mV9b6NDH*T5&mPWDDsJ05I*HUbt(d%;zgTea?;p->7YUg*2SJ=T-@pfrB!kH%{TTVf2W*Xkrg))9Dmw_OMrHpb0Un>I27%Ww1jwWhQ?vm`a>omXYR>r^-*w8Cqe3SaW=yyJLlqR$e#3fmojnN&#b;<5sD8MH98lhmxWE`bOG%zt<@WcuR;{!GyrZ^_VV<IGApZCP#4OU@J=s9PwrgH5jmYb8YQ45r`5VOa<5kLg-Oj`Pn3z8p8l6n}B{<G8W&<H+snHUZ<)Am>{CCp}>0o$bXJdI`p}7Y9gY`{E3~G79z~7phHZ#dT7!ZNSK&c5)%ox(asj{R)`^(b_(rjXP;gXf)WO`6JemNyz7A#v*qwY@RCa%!;XC)5}~GrD7KBc)Y(*LCXp+Ruky=DC0Ey%e*ZH84KYGJ8+7LfPOCfWtwVOS&?O;B9@W6k-l)hNm6Q(%*3L8RGhfO<4QtWx+cbV*E*yqn`_Unmxac(220t1l|K3Ej~LXaU&dwP3TK5O8tfcPY(ZAB`d;u;iAmj)7Ed2Lirn-0sBaZ*O;l>*x98yzq!H5cWHGR#Y}4E4<%<SwTq#%jA2s8k+#zG2fonp3#a<TDJO4BFi5A6$*%!6-Bmj#wen<)au{8KHnY9Y3#?WOD{5RvZ<^f(d)VAXSAuts?irbtr^1s3gO?0CxO_Rf6=;3nf%I$*NbAO*8zx_N)gXP3g<=9)2<-5&<0Q+QQM_Ve4ahNENqD!7@=?c^~2)Xooh;cW<C3g>-^vu2)6S@r<R^m4mCMFe8--CCi*i}1pQkCqy`{{gVm>csP*3at?tiaO`O~46;MfkH&l#R*wpZ&*1be46?)?{QC@c<iAOIp74qMr2Pln@N@(R!iDm@aP_W*+%0dM4%wTC7AC32%B%PUQ{O^2gdtn3rkK>wNo^boZ;mPowNpO|Y26i;79jL#d{9WiNG(rCjFx1M+_+?mdW&^<I__NV&*L5}tb>wbu|Cp)e^k8%n^_Rp#rlxPbCGsi9fdsE~!o#;*QORNAN5P6!2t<ghKe_;OPb6^gcyQNMfZ;#l!>y}l`q*_+$})_2p51Rh{ht#CI*AgOkn5e%a1s2`4Lp`ac>%aA&0#Sg7m4tzLVO<Q;Y4Q?C;9S~jPgDo%}ea<ZikpzhIzYyTjr?_XNDxzZq<JzO<d9R*XplCqNqx=kuhS%-fiMA&yFawhJgUpAboKTGm)IA7*V=VK(fgm<BxU*V)T~uM0ZD>|xnQ(tpZsqFE7DHjMDPlH>hDZrfB_rfj-ho;HfV1a+4UMOOWzs8t9&7Vb-u4B+{msf*HXse0&<pH5`Eqq<q6Ro*CO=$GItRwR5LPq_hlhYb`ZUk;EOMS!yPr6|Aja!<-BkT_sZc$ttP26bZe(x6YsjSwx{{|qgb@Fc*m2T6(@=I2Wwzicv%>*bQ{SZ%+>lPDaI!)-pyqNSrk9Yt!ax#<gCCzqa_|UTXzA8+DL@HL!24w|qQ-DR+XVX3lE1;)OwZ`l+}X6bR5l3%PP^nD53V#a@zcFy0zw<b0EE}|nKEDzIaayT4?LeO2dUuY9;WrA?o>4LhSe14$BQNDo7swR_BOOh;8EnCGnyE=&?4amr1x}>3=V!f2)ae8$Lx6Z73~Ka+&-QGbQU@P0*W+~yiMY*bDS;ozh3T@zW>{WO#2mn%_$tR!01OO?+l<}z0MrN+c?PV_P5V2uZ4z8m-uDjw5Pv_&lVH)iyC=CxJ?yEe?+i=Tg<A7NnudQg8^|C!smGlnoEp7=N$Eer;s!B&hM4hzouI3k0_D$At<}iqY4so>1FJQ4t*58R5VHD??djV4Uk~LbN(9Ag5zDue4O;@dNR$w^$f5lKPr!3>ku~o7o$7s2SZ=?Ys;2zmXAd%`c3vQkYd2wbLnPyT^nMw{;b7Yf+4fMh7AKX$|blQ-lkV{PY0_kBsH!nTl(1}@*0wF1nNFmQ4jDOYhW7%%tf`3I|X<_hA0OBypmC2{#wR~y`SCt8i@dJk&ZP@u)9nH(Ze1;Ri~J4RE5?1UIi68v$<@Si}{mXMY!mfdvgg{kpdB+I0Mk2o?f~RsmoVv0xwcrx#VckvWMvBaFOX}Ky(TLV-`Zny;WE8##ZDKWD+xMc)V!LL(7ib3E|qcYz(-!OusObTfGbwL}9;7cQKp${2_e5(d%_hW-K71dD`q1I_ooVZFiUjf+scXwz`0zk08QQ&mog7??F(R%O>NPd&3{w?KiK`Wo`m`hqn`H^;-i;tRHt*zB4RV{DGit*5r|-@#4(U-H|lp@hA_3H%nRg0vZY~UX;IyJa^#v@oU^#*!IiSjGB)z6&x>d{`u{abKYr@yw{md`OzBUoL<IguYnrZIA8@o*^FC^{5;N8;V6F#gt{LYH*0EQ0EHN_Kr246t?2+lT)u1=a>$5e^v#;GmXD{yGLyj)9zlNsXm5Lw_=xhKBB`jz@5!>mltQN!9Zm{Oii*G`oBuncfAYVr&kmbe40}E4FEhYM8mq8tTP~TLNZ?^*XIqw~`1CP^1H;(fMg8^lqHa!26c>Zv;>?RQtN*7|slNY|N?e|@+ge}BItpdEdYu2=_}(ViC5r7~gn|j-wjiXs0<m`Jh%q<nNil)mM{IjXQjrjQ`X<0PECBQT=LUuXr_fOXylc%&tB`kCMO4>2kPlLhA0y~GSt1*soHCNu-8^>)N@It2+;{7G(0!Xty}4pw%8u|S0^=*`2cJ`Mb4(Rk6M}B#*ED>{cwj+xEp@8DA}<<I@bJQsiH<fJ8&DMM;{uy@7Nee}7~>z3JX~(pS`u~Sjk;*gZy%eq>DYTDroUVtkrL<Uejuj%AI9e<Q{07tD!9fcdn9qDIOlw#g)G}~A0`-V+Ru*bWaD`=<K_(GaC{U}>Y2}(1tbZR?7;PANluW=;JC;nYdG~T7xRz}ej0f^;)B@%APE>{OTtm!-WR(Il33`dIkvr0mcw|&AVGIV$|d7sUkxZ)9D9@Y5ZUc^QPcb;k5SNG^S@TbG6|2aFxh;BR|(&8bzYoE_FCGi4Q^yRfQ~E~2_yI%!hx9>frA%`6E-}wSX;9J6Ycw0iLu(fDos3te{>+Mx=IN>eX^VVX8rr|l$4#G$Y@t~Xe*5HvU8W*RL`g8oZ<O7nQ3Xff8Ut!Jp}6(drLEQU$DhfG%t}UsBMa<F<fL%J>$988VbK<?Kk!3a3@(+8L;_cZ>&w<Er;@U!^wI$*CQBL9YR~yb2Q@{JQfhG|5m3xRE10`bJoiY43tEM?sx>p$nK#wao@x0iDhdahKcu#@u83Q^_$6Wie?RJM6aKUr7TR1EA{%fB(1l`PltOUqp;qsZRukKkfgNhOg^~exKIzOchwX(RZGa4EnZ%OGy~S$iMHNu0B^CFOYTl(6a?0MJtQI(m}x>MF6VU*zj%0*%P2ISSxUMZx!kydGZ)seL+<=BgrYis#Ixe#RFnSgYe9a|0|_-MFp4#oJPp7DB#c4PTv8@a9wU6KGXeO6AsF6&LZuM=jG@I>prpuy0|6{}felR+WJ9VABrEOh>)`zxueC`r0U`P9eBb37LF{tll}(8d69FgsB<Az=JKJf%NE}Wm280K0M3F{Il5c=;2=Imf))oJq66LmFG>w}u$7qHWt&HYKo_W~?=*+RS3l`d9=G#M2BNb8@rQzn7$O?;(wN)&;cfIon<AN6?`UL?G8t=I_d@M5F>^*}v)NTK&ZWm^<a>3fD3$r9^Kk*7W3eCJG%=&A{U*jVG;p}^#iM`}1JuVopg>2cBbWK&hFWQq2m+}&_UZ}kc<&XCW$&h)Qh9|puUWBaZ<*QiI67_Z3+ER*iBLxB4W41XT$K{cC)mDCVpO4m_18DELdbx5IC6lhL*eUayD#!Qu>V&y_iv2}(*FSuF_fGD$hK9?IsU`AxUL${DcTVoQm_Qzx2uR-Cv+mSR)Sbgw)kre446xaV2T9JAXihqF&|3QkF!3Fnf@C2&=etD;SZGeGmvWlA&fI99uvzqwc(bV%m>eo@dWN#d-ahjqMXA|lb==#YLSVCu(LG2xdjqdx1e$8H-r^2=uD&e6zwI4=nAgC;BW!0X5SFo~=PDSZPOw#h?P?)HvY5|drT8P)6<_>=bDB#X%g`V00!J5|4L!7ui$~%{apKgZ)<g7LE!PozglmkfFn|EH@wF3oMp@VD>{WD=S{c!4B*=?`Y7&_$IWT~S0kAL`d$kquda^PZRj(;+XIedD@GD-K|Is9FxWPGa{Yg%-{Y**X(nik5Fn)GossuUVUl!{l5{R@6)_sKa+oCu@?xu|w7ctf|@gxU1*brx0+D&DGP!4o&=UxzXQF7;uR%5vqJxHV!U&%=!L3`hiQlJgkGj)N5Ps9XYn!=4Uh0tuCB&xq1jzmHQqz63bB9Vl**6;MhG;t}pD|3s4I7D)8M-@EZCKH_cmzknQ60@6rD$Dl;$tU`i+DUO;g8c-|giK<@gKui@*|{v=I9@%2pGQ{@3+SD${N5mcrcX>3Nz$ImTlUtsk6^x1!RI;6l(p0c%8Xt*-A>f<zLv#%mjK1bojgn2Mzk}CxwAPZ5!pNWr4>`^4M^zRNA2KdfYb{7kF*Pr0-SdYkg!5{{23Dd{;Sj6?|{QVYKe@wSX#EjjjQ<RbiK)(hl--AHudOA(QCC|YOqJq*L}&d<TxRF8CK!r*XKwgsh!Y}Ylls+^!OZ2T3mSC>z$8B?Lx6=881(jB9SXx7I*bCD#W|DaAPovb|jWtEP`CgTnIH2^!PmMsR3!4KyHQ1PNr0ZB1xFg6R1(J;Ybjm6FS8>LPg))OkG~o|GqfwkFi>c=E=f346OW38!;ZV8p6R`?XvUFpUX2ISL+Sn<SxXoDFL(5J*I}(;!%)L&`(gSIa4nrjVhx|0iGya3@tMzKdQQ1N$V6QB?bMQD~ajsOtXf}6*`Fy@ZxO%rrbyV2^8`pEz3!KC54T(k>zFsZK5ev-9ifs<DU-fn*+^DP*LiI#V$$qpK5jz?A7}*wj%8-BRoUq?TqNeKvT+OIac2+1%tJ>yH%_Nt9$P)R-ADS%Y8>8Y1^v}$D+8g98N{Q#5c#Iq`I`c!`O~)NfibOsv-aB)I1oAtTpUp>899(E_mRd<UcZN4E#A}VTcO=nV=ksH!BU<qz5MuHPcwbxq-;e1&Tk^;&uCYcG=OXFyFx6ICb@~I6VvGr8rku9;!v7t|0$wCBjj0PqBvrR6ab)pT)2){*=0MtjcNtKtmw@kWThelGJ?xP$jF1kyH+Uq>m3(O>uOPLoH4r#dH0=FW>-C`v4ciTN1q{>nd-klL=O(wDfU_h59qNR!nPZFueBgI^t}20rpk#YQih8<%ePio^;1B#5A8o2SX)()e-Xuszj>AkE8&N&PDc*HfsFe4yrBiRkaE=E7uyKIX=ozp*!GhP8Q*-A&pZ;0aQz>zNBT_f-jWt^;xA6@E_8FooHF8K|Djfz!fd5abl47Ug@?}!^qX7I1bqalom|fwx}gi&I9d53IQOK_G5{|VRLTdd0Y)c4sNSIXKwdp@LY6Z_dND_&I+K&e<<5Q!skwlNToyuU6q=S=nP7K5Vlf~R2qVhL4D6-9(ay@$F4fCL?w9gJskrG3Y|YcV2cNWY>W)MQQH4TDz54X5N`)X3@xkd9XmcB)|Wiuq<~2bl6riP*vx{UZgTY<$Ido;;jEI;&B(ehSpSRN{&b?7sT6ohO#n@Gl?{FF$PNm&?i1e!3KuEX-yK#OR!&!ZIC5s~8&IHQpKXcU<IZgP)B&nGxK9z|+p<DW@br{Ay~HR|#;9iFmjZDHt+3|M(z#WzQIt;`T}Mi1_*&+WhMfSENp-MeuBUNeP1x62BsE}D!(%w3=dHTeFWI$&W!nVd%e{y0q80zIp^4ZRL6w3XH#Zv^rhpa6<f=g7!uRh7T^7|LD1nOR``?RHSb=B4MCz?)MN;HUOUCjG%4S-45%bvoM46&i%OgkHWlrtCmAN?P=<~F*Bta2PtoROX!q4u4f1(;n8aqM5McRb%Ml7I{iJhh*SeBa?yHE$KyGqiO08X8;!D{mquxNmW(RPoq1IQ&C1%L=7JbIX|uuJ6oqj`%SB{-Ml=N<u!sa7kT0=2bleu<q?dPyzNXwgQ~jDfx|nm^t<C`xUF;byg3!|VS8Py)sy^c{(y1&7a_qOeU2gH{3=HdQ|H0XqH4zAt*)5XO*4;Rr7j16F=J3cCK}tygv0Bg7Oi$YK3_(@uKzn#Gkd525-cXO030z7;`4)L$oKCz*wfgjB@0u&=af^A5Ou8i>(0Ez)~fAaz#-3|1KJ4|d+SCZXWkHor9#jO627N0HO|-%%C?sHK}JyqW8HJqGj0mV;To$BA<v0+{(8UT6;CxGy3>q@Y48MAy>sK7d+toAy=_p4B?+--B|ATE*=I$!QNH^sbj{0)utEMV=Efgv!LthH)d?x`?#{tlJ=!8h4MBGju|@WSQ&DYDaAD85UkbGQA8oUcEg!PN?%TSxPLq1ayIAbC)EAx?q>O0`$iMmh}<~etS&kI8}8XJq8H^@v1T?>fxUx!X8^$vQ&0rQnS`olE28VRa_-O_Uzs&#hT9?PA7<(H!9xTD!le_dCjXgS^;R}PbK?aNpM0OregcdHz;QBam`fb`qy>0s><GwY%~^gBNpAYu&zUP)w1XiC4rH(N<oX&E>@W?FjbNu(UQ^cf`bOh%2*_y7~sGXSshM*#{7$6flqY!bp{S&$Zf)#;k$M6h@`>@4+J**+md~uv`FKJHUO}th;PNfeqA0Q*CwW=FLwh}lYr{>1<M39II3bd%VdN+;Q%#kZQC&F4jPff^;Q*ia?r;J0>yx!s_+Q&K7U~z4$)nZQ1-&=yf8O2$BHmAjvPS^a0)zRI8>lUk!;p0MJ^K%r@|^+km-U1A}YOva*F^Orfrcz$YqUUvq7y!&c-RpH@BNkcDh^or;(PP4{h6NRwd0Qb8F;>k+MghQ>v^muCVaqv5dAmlj_X_=R6GQiWwo@IGMh#oHDqVx1R|G`FCK9MioG0XtUN?4MFV(BL(FbyO6TvIwHg;R4_?78kwy3MN&2fY-`H5j?l<QHMdj7h=~DAVLw<p>`Gq$316?S#_YmCti%FYXO!P%7y@(&KxMY<hLM_sJ4l;*n;ru{T}^{X|8{)5S~VD(HZ#`yI>%C1rT-8$@OmCZ0lO*xR08wx`*&3qmw8+_z-`P-?uXFY8#HIpgP(Di)~HfUoU($901J{Pr=nOTl{{*NF<m*@COZ_pLyxQ%+ocfU@96&t3cP|l(dSjSXY4iwNPK1{5*Zb1la|}PqRr~C)vg09r^Kdeyq5XPGupDZ0A{1iQBBN=Q7;0=zvc4Bp>@{eXN@B7W|6y43Ls^6gTnO{`mRH$f{RY5%sNL)0&orx<yoF5K^n`cbjBu?ORbgYEKL)|=Egd@yO}@gwU|RQeP+Nk^f9P6@A?bIPLU|PKLlt>$u<LkXdF;J!ouY-$tu5q0Em*<*yv7I#C=r_73Ml(J}2bqa51Eu%=zic4qHMqJL+{Ozs_!9Gb^vsY<_o%j}emN3ClH3mJqL@rc|4Djk4@f`&EF~Xl+bWGb2x!az6WJ!>;_Jk*N}Yr>_4(evwkQcx{A$F`n_jE{r8cTd8S`uSN}sWrn_V{aq+b*N`@4RC%#bM@Is{Ks2$S^>>sAHaGP5h-hw@qs{=C8$<@?29;qa164mzvCQ__Jo-HUmk;<Wd%j4WDhUtqr(xlMGvy&dCDb8loxB*59ta(d>6=Tal~Jte_l|@`gYRY7fxwp_PbJshU%-~zG++ls35I>Bw6v9?8Se~SgTSZ%*LX}7u4uVl<h}^lb#sU=E7G%zSJjj37FS-8x%<2Qi`w45XjCG?qOV2cwwj6{x0ZPI&&?+?4Tz!{2G9W4UTNO8Ud(V?%Ac6$4rL4@+;+QU_s1o&n#ZWOjU?zvhyBkq0~;S>iFYIab9>^Zu&|#bqor;~A+n1cpnAM{lwk$IYcD|=D^zKzAkCyYrj1`YkzX!!O1GcjoqUJ2imK@Yy6~o~hIH)-HZewrL(mW`6KQm|AxB_AZlVM5T^zsY3)nzret&Eix)C1A{;h4;(Mv=oizC#Pyib{XBGFv3*jWd4y^Wkpb8!+*0v|k-m}}Fg4bE)7Rw>kbkNeyVbwGFZU!Os_`+XIVtwtSv1W#wmRHiW0=?GMqs>rJqSuJTONR^u3Wm}wMk9rKkYo<_Zt%o&T6FFG|#Nh$3SVO~XR`O=JAwg$P`;{_o$zbF87*p@uK7{?dc8Tea;*WRj71#*Fe^*MOwa0L+X6zjE53Iq=8H=Blfe;oytceW(k-a=DCjTGpPr*&(h$(BPluD-iXo^<{tYHQ2&($j{_om&66X=yF%SXv3W4ZEY587<w%`#N@ZaR}HSoZ@S{!a?SXi+NeT!p=*8Rb4Yga(%7$b#WGSONW(_y42|&Nj03vV-N5b8GF#ZL_`*r8q4s*Z3yrD%5Xci;I1@Dh7ddX5-STxKTUUv~JDtVbm*X@^;@OYRK1QC`;j`b`Z6#gY`MsJ5ZBTZgnX@?Y-wKX_F-$rY`dLj1ILP=F%>$byM;03NI3~MxY=B2&D4+b3!uZ#n^yFfvmbLr$YmXtFVD~0+#6f!6GO1V_E@Tj1qt^ASQ~N8mVS0hU}EC$(k{Lb-;B%cslK^f*;Z5Fn^x!(}q~e^%9x5Av_u^V$M!emh(}Xkf?zfrX{^*zY8YAz=|9vD@|8RemMe#PDK|~W)ms`)%hDh*)e0fAt1O4npwK1<iUyLZ(b55L#|JpjB{Pl`N7HPAFKXQ72_GMBwm$J3si$!5j5z5P%=Qu)z@YNgf_n+)^^egt#4U=7qIk*8c$HJO?XI|HOP^=S3B3&pw266-x!sVy($#xr-#<{=UGIVbxBIsX*^H<ArpU8tXT9cmlCW@Lj-r#Dyaw18>)1M&bAK@Gh`3zuZ4Yr>ltpvv&lPO+0HUOO2QL+S2L<bqPWnyq|s6Xd=1;L#W2vD+xwi^&R6=nl>*AO)NYCnIAcfb1A3cr#9r!AG@2v#42P)yLfv95BBoh;8}y_$IO=E;NkIoRxX>s%k0HkH(^S-i&FiL%AIDN%L{3$TyjN;(@)oO3q7-s>m%1lvwhWG2SA?StB*U*HBKtJ1wB^X2D89@4-fbW?^K6yxBRdSdbs?7m?9t?CbXcCTGk+QBn0;Z46-H2t-{}X!S>k0M@2pB8XVyml*bZ#%1p4sT^;AnqWODwoBuxoL;QJQegQa{ZD~Yvhh;@M?J+?h82RUYyiN=3c=w%#1%#zfwF5d{2tY_>76xsr6!VDxvz|<6VEQ+G`9*F`H8Z$YN`196&O9Ux>(2ozY4O5h<Wmr2ikYQkC_?lea&@eXT2PUPIDajNWl0nhelx^8IMRAVnAOuVT5CRzjSH(J6_xDA_G`fMRyln%b!c;A8)R%p|??LRbf<Bt6ioJ;8!Cp9(q~kIQvr0zVVPh_Za;7#HGr5Y^@ks<iDUS|YSxGqu63y0<Vm*jd9*ws7cd1ReTtBujjYro?xm1;J&_Y$Is`Y74mFIcBeI*V$T(AQPtxZT8g%*ZbJemh<Bdb}}s4mCpl-jMfH7D|d+S3W+I608iZpE;bm9~PRJV-<!&`0EHDjq~o7%2n<b@Cj?iCEVNDUwGu5-SG@A_>+q%W|1j+7BZ@t%9n{(Xcjb(4ty3Tv^@7;JVcA7SQ%eX{}vX!`#<~bx7$CY4cy#R?9Qp-z8<h;~`<-IlmEZ<7}u&3qce3+&BCjox7VYtJasTIt~7b2!@rQGOu3OzTE=$<hts2zv@wyM=i(ku-wa|ijr~(!QqU2T6C<ChJCE6y*RME9V}R|I%2g?)oKH6YF%n-L3L$2TSZlsajiU_%!3Cf=#T;F+f`B}ZN|lbl#^A#8R5vTm#gjR6n{g0Mz&N^MI|GqEY#M47OGT(%^PiURhvizDnSIguJ6xh-(xIPEe}+<LMkU@>uYw=c<4^GJ#*<qgi#f|!5StNsE~~#9*w#rS4TFrsY;~n$e9o+os0-^CP*jFWU@?J#YQa!!<@j_0~|M|j<&x1OI3M9vJ{kxbuqE)IIV8oS}li&5+FdVOZ^h2VWkSQxT{8uTx)}nXN3?`G2AWH!rH1-4t=<WHS0B5aasvf9mYc!FO<mIx^=g@w04yQ9<EmF$+Rcu(RfoX09=?%b)+uI<9snA!{JKq=55G<zE0cP&-4oq`!J85oX0f-2P{I!Iy#!8!#!C$phRY^3))~o;HTxt-P%q~w{P`WC(~=ZvR^A!!`4I=KWm$)QzIf&!|K(QM}>l2F7-XeH0oLv5TH~W@njk!(T*akV2vzO$v_zZ7^ncUnpG8rNMn>!W?fL+!@Gy`q*SI%^9|`RFg3*o)735%p8!NqqdIb)4$ui!12P?SM#$fhI&}Kj;lHPEC1vNy2q2Idprs{SfO5~D@ku!8%Z}cW;d@I8-<y#}`0+XQ=D3-hD53-NF~WrTCwxz~jFL{L%k1rx-)x`Efy47-IAi~G8R@!w(EFQu^!X1`DPNQ`vNwG4JrjNNFeD_Su>`O@N_03pq!9?c{Y5x=S+bNdPAdIP$`MjJ=hFxwWx7x0`*#ZC{BQWvn|9BPreA0g7e4wN#$V|(em^*OHb40f%6AA^uBI~-V*$uV2n>jb5G7Hl-KjH`QGUP2&h7EVhfvD*obvyZJE70XZ@$^w-A?Iz{}-n}=f}~wZyu0=V?f5lM~4KbGyT1rnf*~XeNq~kCw+55Zgz+6kT-raeKJxwJIaMlA&iv57@I=g{@BwW%AXm3@NqT<3NDw*i8vK=CmS83<I3)n86_lvxJ@X(aXU)0X2kf%h_ZbGp8xl~BG^1x0f?7OSoncy`UeL_PD&!rdpLkV0;2N0Re8ZX-X43!DCI=G1a^l(gZV+xWy}f6LH;%ojT%}pzV7HPPyj)45+?|KRFL@KL=bu@w3zO2KRO;ia=ng6$2yHpKV!RKvCyCdWhBb?Gz6LxZVMJ6^2KMC4-g35rv$zN<tatklu39%!~4|D>0XPy9C#sPl8WKFYPd*fz+z;1aKb%3LZ9@_e~%f`NF&4V7^U-zOnb77&rZ4DVRwJS`Q*39_|Z!;NxPp;I^A8urV_^Y;Cr!OGE??$+3~$^*jJ<<CuAx4b!3OLDYti&JoloJ&VPRz-5;l*Pm=0KV}DD3*z@D`rtj=@?t8;2r`$*>JHw2=H)m|g6h;UkH#doB>5I=TWycvkc1gCgW9)Crk}{P~CFFmSznwPZm)T_M&EHMgrS$ff|Db;<1tWDD{l6b~^SgH>8F@?QciR2tl$16zWp?lB82Oy~=qNyh^QaC)LrHnqt(6b>7@_&-SS&0QT64-64aZa)3YqLmgYKe*z_ba>3fA2it%XiF5Gxx5eZmR@!@c#x72<=@|0`oyz~I4c?rx0sXl)(-oFj&%n$rJ$Ru8NUYpdq}NKR1P4L0m^5PS$h;^Tt^r^E;iDFIRfu7iEQPMvACiS$vg#vuZ;OeWL5i-DAE@`K%&l?K1P#%guTbFxBs0VGk0LlM<l62S^`wE$r$P^2`X&UQCGr>vf`Ohg73D$1owVXMEl<2rlj+&QB4#7vKKOV#z7q_90ILn|s9A(ay+_DdC2YBeRKX*3?}CBkK$IL-ATK~<+2NddA|3T9;R{u;YpVkNxCuQM>5@uGyB!Tg+`yPQ*?J;@mtZ>(VNxUP)c){w?&FhVRRFegk{+O};8v8)NprFpU1m0}yfERt1WSs*LAhIOjtKzK8<H_^=|XSWw=uVvEOl&@~Q8*E48YWTYwE@WrP&YOPtF3soy6lF_DWmi-dC4<`kOze;uf19VNwK-N(U5T^;CG%X@3d{vE8le!e7F&1P&nac}`Ltvm$H0gXA+AmeMZonk)JwfJSzj|080_Ok17aKKqH}>Ur30--#EI<N3;~B>s*lW7i<>iDrcIHuRZ$;<zPrF6WxnNvwbRvu#O9*bQYl-m)sfb!7>1iMx>U{yjtHh-bXP+_rqf8b&`qnJv`)pfW+I|(fh{b}Qbi(9ibDDP(&790j#EH<>@e_czvtMslk74YQXSQj>eFRh)Qgp?B)(g*+)A}8RaHsXhZE381vSPlN+8vtV|L6u9mj-e6!Kng>SLXBT{g8PI#=B5%B(2_%4ky8bzRp*LPW=PxzrM!J%L!KlSpdg4ZSfWbbD`RX~UuU6`zyHGda_o7(+*>nWW5&nh7%>xjRaDyUoB38oEAVvKT#f%Zcr>nQQRCj+;qoXd#{6IX?agj6OFsK9is$sPq_mB^m($AQ2EGlRy9*8V|^X@^Ca94wEDx>;n|y$Wltr1gOzEFeb%Q5XkU|Ba9%xzyK5s2+#xo7{NosI9H#1osp>etI#J30~!!jysVT37}yR+qwEK!WkYQE$FhpLLIYvRahv^z77SnA#YTniJtIj@wvXrdL@UV|p}TIvS}*42qXIjq?0Kj{rQm*4yjNCZicM4lMiH&4FyT4mfmPoIF$=c&N>|`DH1RatVoWrZ!y_wpPa3XW5zwM7B;&J#37_M8AfBio$D+WNo1e3*ZR#mF|K9{Z|5II*-e7_0CokU1dA%V#(OTTmJib&#nKQ#K23>Cm%2giDhZdMn5yfZSZ07os*@7X_C6YI3Yl)Q_swD$00TY<ENF8r<Aw=e3&4BA8{I<jZ9WW+0RpS=1oi&na<o}1!G~=oX`H}0neOV+O1ZbN00KsDb^qF`#Ud?(Ei@zs`30G%#qST*C%9>Y;79sdH?=A+zk_L1!WeHV13tFI<pKp)|b9wXmHqLDb@%dM+`_$|DmaFi)J+`1blZ#*?9Th-BiJd~OK%^$VhF-tMak21ITQWQdkOb=>oOwO~Xm)w4x;)+D38LzuN>NpM;%H`O3ctkDTYU8+%Htu}KvSn1RzcX|wzV`bOn4SxRflpcK}|o!Ct5EYo8&Dbe2wVnb3)r0>t&iG3_hj)ZOeYKP{xhZ+FqCj034TTskfxeq<~=id;iH9*i2<vHGVR7rYq(stCCot>buy;E#4~k;0~{ohP4G8F-F#u>v-U}=;Se%JA~e|f3oL+{--r@avF3j5{#Qs9Ni7JG}f{AjxHJ}o(VmEZrDgLx`}Shw8c#6Ievf^!ri<h++aB8mN*y)W~T?kJOpZa7vP5-KyIIKbRQH$mO=iX#GKqx#JI+7Pomos4Nvq>IZfpLQ!QgMwdJS*fH&*kX!kHyQz0TZ;1xAwJ|5dPA-6Q<Fd0!34sdQV)uT)Bvd&aik7N_EHvNWwD~2PoCqc(#q{yKZV*!(EHCsktuj*yE3AN^Ko7*f}W+3taDc`9vHD1{tzj4`71%c&FkAb)P;y`Jv^tgwjN|Au99dh@d;Aj$6io#2Y{qq2Y$z@H;^P$v?^wDqmG+8L{2D;@UsJ9DZ`k_h#aQRUXtB#|mypu#J5YhzWlL-deXcIjZO^PbGtmLLW^%BfV61p20xO;qL$YW8AbfwPIB5j~uz+IlC)Ers1^y{>F;UgLeZn6hBKhLuX-!%G@YW(jOO8A{6McxYBWFjm~UypU4uI{M;okJLTV%pH<-oP;n+U7>TI!9+$EB8=a8Fhli4jb{g(N?yMaP_&t8+gI8;pgrUC$NG*!|4*TysDt=I`JG`q-Px?4#1fw!RU=bMyE9%s^G-Cx(PnQ8uOx^(=qVG`D#toH1L${)e^pgeMDc}GLOUw^!10ogSv-1eLT9sB%J67kr1mI$rz{1-|Ys<Pqt%@L0l9V$U&&njEj;H4M<vG$+uerW7~f`MzMzMaJY&j0F-IZz>=!HxF=ICauAg|gIQmDpaZwka*}`!=`vaFX5i8mbC<}{w<w}a{_X-(DdiZ}YBA&?7DWu`?KTnLEnu(%<YjeH#2%R=64PW2{RI{u#>8~s$gd!(tUeAWbjU!1k1QX)a@-D)eF0n`qC0{FKS%NoP46#=Ip<f$1tCNjN3o$lDkFHQ_w`bsCGl(4h9CmL*O>m3QLGFSMWuQ7cjjsd%9T!e-qH7}6fDH!U?BPwY@Wt{sdPD*{dK<lojCSzJ3F}@{p0WA6aa{>+dM?a)91Ui27##A>4t@zLG^%y`f`Iw02^Ky_uNysb@P&!@D1o+d85&C>dDna;Qx@R0kG)<80br^Zkq8R=iA|q#ywfGw0tEKZp0EPwS+4LfHpM{tFiTxe{1%NbEL3-P%ApPjJ^=wKGbov;Bi^ENt%wZh!Kpa<5Zmj;1<I-_emd)Tl<IfH)sR|{h@oA6#Xk`Pr~rOHeToaFv?(#N`>?qhPaVlD4uO|Vi|}F+PQtJCs^4a{&W*ybz=)7het9s<>6be%2DrVz0!-s;@a<tu9)W7&Ei_-b`pvUw^elpJZ5s=4p4tokdN28noIQjv^=t49KO{JL%1S}L{Bj_sI~XSJZbN0*{R1aNx@#H5oyDnLqiu5_qUQ=n#4p?qYxnzpe8~TKSiJ|x}o)w{SOxGHZ6p;0!R<!voW_HemHy&y$GjTXyQ_G#G6)lIz97@0qu~vvlmqI3UCsqN@zvQ&6U5GHZxUlHSM|ZOYuLitwPy|h5Hbftr{Bjrfo;Jmb`1ZHKPrlz`c9ZLh;lBimA%1zpt-K$Sf`yWcuJzSHV=r<vZ40N_1FV8b;3w=@MxnJ0(21UwW;dJ>)JbkLn$|XcwXyp(t&T<1|)(ZJT&BqJg|99R!Id>cs{co?|XV3Q%{8Vn(tlOET(HXytJ*@lp82Dw{d86>cTDohJkm<Q7Bge2Zhn-fEX-iR$#}xu$L}3$!zMy?w}onfG(xK+bn-xpoIi4asCg2=lrc@s5Clra6r}Dd3=O!oLJA*A@Co3WtW}!ob>$9CM0y$gUOg645^DutWArlC&E3x*c^I!DY^#a%`)q5FAfsllMrykz}M-|E_;WuRL&EdlrOEZ*?>h+Pk=d2EcYtB~eI0v-e1l1&go{vG~+`K{ejQyQe7A4It`(KhR0R(dv{ybY2TF40ji{C1{k5u)UqXas^GBq^1YD^FuR<ao&&;(eABVp_TWH5|B9m*hkn-co(7g$!n8{z`%crT|NyryH3y-@XLLYO_cWR7t-Yi(K1cqCps<z+oI>k^w*rFl!XJ$1j3liS|WLTfw>NB6`{Bk(h=pzP&AOR2E%H*YiSRac-6LBY~m6@;t7;eNxs?*z$jp;%lj_f-ZrOP<G^+(S7b~VtmA7IyB!AMINx~}G3Ed>ps&Jgw#xq~q)H`Vj=L0K8EXdo{r8VuBeKWVh`B=KC!SIs{lWU>O9X2_QnuA26od5mT;30--K;Mje>D<5iC0M$l7$%K837WZ@lCz6=T9(}II;XE_8P>s?;83pLHa)w<4&}M)99HIXTJj_mTsH=L4!ipodN@J;{s=@zeKqB9(vO1?_?{W1xYA^0rp{}(zu}vX`fI}lv4TE#2+vj?KdS}>cKJrh48SRl^5ymPp#9!Ah}Qu{0}x0Aj4ldl7wXPjt`@6r)|>Sl6Sza3RZq$$X~hwJY%dbjr7o7w1()UZLVBn#d?I53tHhv3M`EryS33`i3^t*8|M-UNioO$k4k&pTOf;#=5q2=7B<RK(`ATD2fGwuW4L}sVq4QBNUmW4X)xYpvG(cLmr)Fj!^AQq%B{n3Aw2G6Q^p@Rz)QvhqVD>Dt@3&bnb#@0+@>LZ_M}<GepqqYJzXwSSX}N);ciywa3Ls;Tf1?x>_#dpH)B<j$nqG%0F)l-pu-M$Gv2i9i^t_|QKc!Tj)SIb*b8s!gUqYDz%8u=Tks}Zmz3Ob{}Y1Rv5y`rapZVLtSlG8o>ZQv0zFZg;)IeGKaIp!vC7cBVZ&da5jJ(85YSQUfqD&_oU9pLPHsY7x%(rx@BfaO2-+n}Rgw|>IHK>h9}LxuD%I167CVyhSmmO-d4jnq8g&@>Y#|bLyhm+@eRI84l;(RzgBnz%zg{ci05nz(-7sanO0e0GlL;HQ`#+7?ru0?O$ouYclV##?*N!q@{h|IxG+0jnuOykwM<|v=_97xiY?WPe=2+OuO)&EkgXwx0k)=*EZ*9%nBTuMfbxV}?q<n(c(#)otENo@JV@A)OZ|n!qqYYzG1gC8}hVkLXXUb5J0JPwVa*J9CsD81XL;@R<4_u=(m~cq{B#uSgEMSmVmD0Y)d-fIB7!zdICt@?k?&p~N`(kR?4&m<$=|Ew5)A<TFVw`Haq~ufBMZFA-N@<d<4Mx%#?o$awMX0fQ@W=*Z`adH5E<@3a@(bL<WbRR*<(!X!meGLq&29KBRnYxQ^pHldef>P+w~Pt0;ZLW)o0<ohZW@rTX{u){th|#UA9cva7{sspAx*Qs!@4i$4V~Lp(`vx3IMgCzaOdD~zo%}T?7rocD*`>4lQnO59=>%<1*4E*NBD3tzo_0+Qra-nE`|wwPypsdbJPn!Gs;UI%5A{I*zz);hHD1-zi_5#;q#&(&T2NDgqu1ECKO0&!=Ta@p!X~lYW3U+AJ}3T2MY=y@T_%~6eSE>vju>MX%e3!yT3_7fQa!}II5V1s#ip_1%w+(3Da1(WU28IQ-x}llU=!V6P3BQGf<<HIgo$cZ!SSTCblCITqv0xA-o1wJbT3g<J~w=ZZZsAsaOxoj-6L{-40%tEND3_dgV`EeOiQP7lW@Plt{yRi}EoDNGyX%F934|Sf@dG6k^bf7w!+1+2Skb6~vA}FN?L@{(JSH{hCc|8usMbg#Z$utHUFPpdk^=yF__%UN^6iHKn0PNpVGYv9Nc!7U)`Mzo@YQyYp|A(c*f@lPCdC-bZ(HC5>|feP+r~6a+k!^&P?6<sZy7VI*pVc+cUYxwRCe{gK1`=*(}4zgLSF6DXr^@B@5UJHP-O4BZIxMgIeL=AqA;ge-CDtxbNnyL;N8gc$9sgOHDvad4zqYw7*uOr0sVdRfkgQA)#t-kl}UC_oDQ6&zA%rQO~Tw$K?K4#+Ak9hj#Sd&b5Zs<d`vr%EB^*?e2=Aiu?hJmc|J`Sx9SB&URx4HfD1J2*?|{_4?{6_4Jnb!K}RsYKeT=V#pn5Opy{#x+qUvzS`=oyY?GTq)pZf#r2G{;|^cvmh>)LLcX30O5<wn)$d$g`0445F+u9byCGC;$dD0fZ0k=m-eDHi-I2)fUIT8P!e+vDzM4?=Ef7&P|}d-tv_X2`0y$7^2C<)lb(nfJW}c`ma?56$6|X88%qBdwtT2FhM3*LSO6JAvrOCG8}!~l3R^ru&=w~C-^RuODc29gu#OD4UoB;caa*_K_Y)p`exvpce<(W&-3t!92?pdRo~M3UojtpKlo#8PuF`QoNv%c)?z>CzrGN1=6{+-vhdISdBu`GD0eft1pRg2%ZF2Ok@ryVrx;`phmUHXNuMa6HJBjUb7Ob__2n{Y}H`hO)93)z;@koFyQwYW-B}@qo$DCH}skyKsXzopG(fZT`)=mh7cRERcG8&MbwPGzN<`!@I|Aqj8iIRh_%yffUV%55~|1K3k@nW9Y;qGy8;J~X<A>~e-EOEM2&=2j{i|U#%gC8GBGF!QbNZO-#!&fg<336lj8lvjx!?qUUMCP2mmrJRJgsVs?>RH4EF`eu$1p?&?{Y3lOUUeogBxb^l#Re%p@K#tCH@XDzwjYx9U|+!iINZ98AeAsHiZ=w>Q)-4P0_5L%zz*Nr;yLkq(FldE)ukO7U;cF-dB%`Aq|5Y9E2j1yA+lu&wP|4yg3=TJC6w39MMcN-Du_rfu)_leLSS%m1U6R8$9ST#sM4Y%cZr-E{`?)!jI)dn-5&Tt!}3q`60dsC1HDHME8IIZuAp#}nTKkdtknS7vp`hjgc4^WE+s;N7vSEmW&q*Ka$Z`=dxi8v>!_0kKX)4fBH2Kc8GQBHU}6SOq)77bh=WnPsh(=j?iV_VdRPVq6h$ckxmS>2j7A;`b!XEJIFnJD+*U1&@`W>EI-69G+`=Awnlp^=A(&^iV+ZHaY<&4(r%as@g4-{O9?oMwAwE5Gh$AQ5Lj^GJ8V#sm@nm*3T?_<(U2O~x7;Dhz!3cZF<1#D)y7(jc%9z(gS9ZfK@JDxe$iGw?2p}Bo_<J#hKy))fE^uVq5oVye=R{-d(1_*TW-eq>`)uo?c*XD#;7^fP3*b2<GzA0fs7SYuZYtA5HZt374rEQIiT%&F_7=_J{QTRcEZ=wj8#anLrK_|F^H&oNcI+pTu3v}@yeKET>&0fo(xlX>Ni@oqy#i>&wf+DtJ2N4X$%|U53qnOfvE!2ne8Gc^iC}d?GoG91o2V1id(xLH<r>+ORKq_V--XtY=)_X+9CB}ZyhcxBg)ijKo5D=xVW|t9yhX3t$)c6JAT>o8!p2)o-8}iX!UeWk*(1#`shr-{1zO7HC}O&DRucq!IK!gJlV$a%I-{6jCgwXNJRpW40=w$y^$sLd8G_yEx^<K{^{ZwOo<6%zE@1CNNB-ib4p<4RA?hSxs@3AO1Iup#H4H!JSXX$hT<6rDnqqB$yV-^j1DPnP!7;)CG)iYHoMBG}owPLE6*ZIgD|?Qzvm`60ACiv~i)R}K#K;Zj{;=YX0)(yvB&vE@dbEvp=nWRV<-e_>!(m{3@D?@sKE#I1)Qgox+6A4|{FZvOSFIJ46)2G3W3Me{6kGUN)O+2X8dM&&VThK^^gOLf`$Pih8iP4<Mh;)tGQD;XtpM%=kvL+k$I7Dwb+2@F*<k#0QfT<CY;YCO&l?In;sh)5-};Z7r5=52!l_zG(N=)i>gpuwr?mdj1Avz7TqBqem6by<f#MnIKx0?LExM;LY>WhCcPu?QLNSH4+s*^<{+ieVJZh-4jAvOmV#jH$*sqsFtf6TS$bDX_?r-8>;mWtCB88zKi5OFlHMq0a`}Yj0>s(t)3Bi|Dqr{nehI=S+)$xk%tA7T(3rxu+qnB1+GYB9Ak!Uf!|8SX3Zww6Xv=eoZ!A12R8@f!gVNIV(=Bz|oe2A5!n-sjaHhBiQ4fCNdvdWb5qzwS7Fi$tQK)T0h>V;QwVjjBa`6rcf*9a!~W62XmMx^z|00Ehm4ix`UE08=(9qF7qe{T)kMM$A4ITFC$foq4$_5RVTRgE)~jK6t!aytKgMYPK81^py3bX$`u@w$OZy|i$|K#jo`Ek4jSJFu`YFy%02yNNtNvjbTmCu~IwF3<$X>-7p|!4niU+Tl~L=sy5YZvBI~b=;aYAG8ZFeh%hf*X1hII-ZV#Qw3DxVW!AP0pPRJy`j(4_@V#?PH2TD(${+z6ErWjhgjkkWL{H{F(u)u4pQ<iAClO*CS$ClcG&$GjiXi9TfGnDsd*<emO+CMr1mJ-fe>{o`T%Ahu;pA?8Em4T25;#{o}rHaM6uK!6@#4@Y_?t7%GlhvJF&2-nd1)8-lN=?Gb8@cP4p2m5}l<^=k#qi(9IqI_RyfsKzrr=!vR#7d&{mmT9Mk+2rAgEwsOhoD$2ygLPECCDPLx`tNpUB1pU*FWd-={^(Tgd?%BTS*^kX73{__VSEf{D!P(dzfqqeyNQ9g#7a}lB67~DTQ0A7}mh^ecfw?tldz!dEGB11Q_x%h%k4MS?FrZ70ot<g}EF3E6*UE%lv|JKv=jcS+cn7+kb&2-<qIJ<!tD6UmGz<k8vnUvI;;8M$p@&8Uv?l0P93>7NF5WsZO!Pf1LEF6orq8{ZS?Ih;KEPWrj)3j*L?a&68i;8@1wgE!1MbHQj@W)Ei~}^_P%@lf+F_b@s)eB71%Ls`OcY00?Dk@#ZlO(-sdy3f-+(NN*U(2jmU8?s$ckRAmqaTEIc`=ph~Px#&CwN^B_)so!r-W>e_0hpnlPb72a#*Fa=x!vc;oS#KTj7nVPiT1oIJGp$hY#OOGFGw#N66*HWqcriBNAZB%V5bb)_w4cN2{&vIJ=>8Erl!j`YUMq=nITQOgSW4LQ^3L}1TNWM?J}As|K5L6oU9+rGaUkOs=sAy>0dA%eHU25PCe_vi9^Vu^tgx4FFyeriC^skGV=B7Zs|2V)RX0mI-du`H0qD%T!{#5tweRDKh>)xR~Etnje(|EGNt`bSRo597a&S6KM=uf6*PGV~;kkkn=niqyBJm>)_AFVh_O@gl1O8Zt&-fLf6X$a?L>oV?3Mzf?yW!4h+z7vrT7kW2sxzjo*ft@s4lcBZlmz1(nlGm+~NVMUB;g;>k)v&ViaT>o;w+PXME@k`Km;htqKNebrq0_GmY1qa&x5Km%9L6a$`T!UkMgs$0HArY>Y_#U9NKgx9{;q)-a8BG5V6?&0IK~e(9Wk%_<;ZXrr_%qR_=M#2Kw84UQpq+F%?7Xw8&Asmh+YSH@MdYFfQBo@;?i6_q=Vw4RQ-dOmFr_<O4!FAjm?QnduVVRb&?|{RRl;s^uZ(8kgZ3o07c;3<kdj@9B5p-^4Pq$VUu$@6@ZE%CEYFlDD&v>fJ!&+q?r76C*^+dC7|QN}kxFA08CvsCa3mty{d?9Q28LoHIMDUunA0Ds`CT9=z6V2P;zH=lq8e&FR7Y{3$Mr^b*&1M#oRPNczN+h>gW54(Q;z_5Ad)1`h45SC_$2su`1y>Z%%iR926;9i4Y7%Q&B12ROHnSdS&zj{p15>wl{B}vGDO(}!d?Z%XU>@4MOE`-+%rO5&<6c|AN$=*uFy}}Tkz~_ZX03#s4@alw`{H)diz<dLoWh}pD%>3<b+aK0S@eZ1XQ68T~R{<b9irs)I{|o`Px(zS~DQ+pgOE9VpmgWm%CgaL&)k{tDDB<UurBIB1d_%SUg&j$L;aEDhW9f6m#$C)6jJmVj>tJGwq4n6wDZC33C3O4+uLlMUM}MUy!5WAPhO~4-G1t<Qv)Q;@>ELMU1kcz8wFFrC2Ga4v?lL-aox87e%xX9}OE=Wz7^Jex2c6Avkz{&<ca%m{TsHop69KbBoJleolw&;FxsY2B$T2AdU;-MGHRT>p!gdg>z42fL|pF<%-wD-!-Xr?Jn(|eVo-NrD6k{Bc`woo{twvPw!xq8Kd|W6#r@r^*DS!#-)*B$R99wQeekW9WstP;|x^NOk5o+BpE-P^UjO%s9=h1rIZKIpwrkddL&Q!Lp=+@jMTN>Zx~{qRmdjF4J$FHm}<b<N2nHAXzHD80~@KGtk)8`fDqtYlVX?brfj@IGR=Q?Db{9;L{H~I?ToL~ihfX7mR$pRvlL^Ia!@!WJy{bRvUQUI5J^>9cnG|aOx#_wo#$OJgwt@{SX~x;Lel9d!<8lfd<}ToX&Urd3shDBP~p`E)tK18-ylM6sT6~6r7=yDHy)gCya9Exv?Y2xpdi@tPtd=gRt@Wt+_5|Os68x!<<W=yqu+6^&QHGmwv7^tZ+GKf*6D{MYyt4!Vvyjwb$u1?zjGy^y?1%^wT$01zOEtmR(cT?@Cx<sg}T)cz<8=1Y>@W#Fk`2U?5|W~w{<~=Ua<&oz@WlGJGzi`6+3&ONCDLNGWex{C5WisbwiY_d}&lNX0pW4lo2M?7>V=KRX^?*D*<$US#Q)ZqiVTbkoSaR)}TD)(v^w>n7U<vKruq~wN`*hK|?|BDJyaTs1mEWT+Z!)F&y8kFCMyVh7{G<b#q(RC_pDzEv{BdKZO_wtUL7?^}$$1a%d*5ELGfN6g+N}jUclK(CvEbvcR)Gn+S4I1pi0*JhUd^?1BEVE^UX``h)WFM8K9Pylhq5T^%@hSz8!5`$UV{cV>H~)!pd_M71@=MY~NdP=(cy(6&Z3iN)wbZ7$P+Q#6K5ioZK-*H})X5EY3*RyiE&wH&H)^;h^dgU14(0)-_#TT^qdw1Er-gX<%AEKLeozkbpHL>SntvJcGC5n;;eJ_}$F!_LhOtL#Cts_<d-u;FPI*MXy@(~H)5ow-a)mS;&P+GYT-(FI<d5Vzjlw2>GcdSa?FYGy3_<LCLDDxp`C=zW1tq;sx>Mj#lS$K|exubS{FD}e@AZ1uWVBjG|z6!xJu;K*iEB@C3@f;)RgzD1!0WJ9Qgz8~-!nahXcTGT7=03gXWm*%q+`kJ>9FPXD<>kR(K0qMYedv_^yiG%`$IA4EM2f=5d5k&|<o=CKqcghm|O!N$>3XfA1Gc{!IHnqSF76Pth5+e9oEptj^p(19)`)iIZV9~J#h5UifxL|mC_BTB$0>Np3YIlC%?x{;X!8sm<$Qv1ke*p@F96L|VA%p(;e4h_GAP38f1V@7X`%w*ou)oIHk1cV_+u`l_miBKu#WQN+q0uD|p>Uh#=vz$&%$B)2ZbP+Roi<`ZWw^DVZrHmMoYj>b23d<roVBk;^6q%h7R21~>5x2Bc$%3rOmkK!?Rpp#p_=hZ$k>NO)=T&GkM{)P7CMo%0wNmwNg!(+&Y^S&T|A;3oT(a5d#U63<h}h<xHZ@m;5M|Tx#l@JMeq{RHVPl!F>=l>4dH?4R0pUA4HeI$_?6TzV^R-!)Nb^4KF?#z+DwDxoi6G+lgh}_2GuMzLqVE^5tefAr=nb*w#nW8_&pWAZY_@FkjC7>H;M+oL|INtqW!>->=@70EoAYU2nB_Gw1bV(XJUIYL0_B?wTED@)l(%|{?k};Ie^ny%w0OO0`5WvAT=*EhcmAqbt84;41gb5xgQ#!Ln;%}sOMAJ57^T^oYJoK9M#$?@id^H$`#un*$x;P*CB5tm0Jlgvg-}HwyAfB%_Hp9SN8FX0NhPVG+ljVrn7k>u@n6ZXUv-mDn}78wQp}84&Q+3q-=-M%3gB;G9wQD2Zx6-dxi2jD9rV^=~72$UK#A;vdx8X%LzgP&UzgEO`(8|*_tpwWR{CYdfxQ$6qnWd>vPx)JQlP9cfs_9ZIerE>(k{Mg=QxstKv$^M-|^jS3Aas*(A@~+Po7<$Vge(_Y8hy%opg-R%LVXNuHvMNNB}>zk;3+koOdZfECE0d5KL=iA(<4z>Rwjd<R{zG?)k&T9nRAVucFv3t5s}ta(DVZ4{i*x3Q!cG&NF%QW}dd8955C2^$dtmD)J~YB-Sa-Kox<3_6t_k&M>GPtaHIeVw@KO6BbT0WKrw<RWG=)_l6lWq$cj0k2qZ(j}F-aS{Q_oz)931w-;KAIG0rbqEKkQAG}jY)WtoviF0i&2?jVCAnmJnQk(H$k_`k`XeN}h-Km)2r`Lf<mN_m`Y6a=O>*uAid;)9iodB7SbPZ;a_X+a%HO$+U!uEv?a3y+k@tTa3MQaipln`f+KqdCc8;^gCN2^8InENW8CCq=d^?#>;Ze~wvoSWN?OONYqeAPunZRA2-aH%m#ic$su9<fmog8u?6czdS;@yEmv+(he=FFh#QeNV&*j$U1cM87KW%8V%cZ?b4qVFZAEXV8stZ2X}0}6C84q1nKRcCzv&__d>)tNDX69f9R#783^V8^v4mbXDLz15zYV;b5n7MG?6+rN)|vBzmTVtm>9HIn?KMPSdf7*-~8Yk`H+z3Zh$@S_*8N1pEBtU(DEXI8Yrx%{7-UQ06P;}T{)HbH>jxXis?l2n#>-Xn|lf~><mpwDpru3~5iH=PUwpdbFA0_)3thZl*tV<v<}QW(Qx-9!;?uP5jsxdwCNa&wwr7ik>Qb#@3v5K0|I0QS%9gWf$`4z@0($Ht<{?Gs>HT=Af6!VPSv@gZSBF+OeYazE&~jQ>PbGHVP=eg;qF!|wc;t>;I{_we9oZ#4L2_pJ>59P|2;XdFzx9+b`1O+=PimH5KOD%;GJ?twgfndQ&{5@QIk!F}EPENc781BF4P6cDmdhz3trKpK7wGi>2v`>g8ZRYbH@6MAJIw5nDMt&==z2m&Tih^@EqT@pEs1RA)%fIDc1@-DG^r?ha|zDX^zgmfd8rE05ig3xHd8OEA@PYK}SPo#gpe%~OfnUg#;es3}DARkEnx@KJ<Y|H^Xxn6oJ?l{1AEzsEh%+A9|Ml;MS{MZNpn%^DBEUT>hnag9Od0QZgr~JZRFmjzWWdQVGEAkUy)Z7-wk9bjd6O$*DF|R>>lDk8<Ch3W=4?jo|9LtX<p#=Z^6dUyTOnjj~KFNmCOS3l-92c?PawDjgO~hR%oyjy2zr0IaNBL`=5%T1Y_@WkylM{!jlQ`3RlO+xSJf+3NOJSt%uhgJv5!*5_!;73^=j4kl06*k%nkv4IrDFcepZs_zF@w}U5f)@%KZoZy9OK2Lhrb!0;4;W=qrIXqKxps~swSQl?6t7WzZcW~SK}~AD>V$lh<q7#AH{vQ$?|y_$|vAx3V4a+5X`{5@4$_Fxu?9X5uFTUs8hvmH+nFQ)v26^-;ffs`Q*Qzvl0e%=uFnKrMJC8Y=IqKbYvtJ(lJ{m;(|6A+qN(=%@-;Lw$4vf2xRJ%Nd16miIVc)=2jCbuI1(zAm1P7E3*#??eF|h5n@OxH(b45uk7P9;cS4aN!n%gSCDCuT_;s=q}M}-&kOYvhCk8%ApCOskf#*wb`!h*Y$@gujciO*r<OEx8ldPGYk(b<ju$x~x41hC{Bpag<5S>dT2^0|Mrc)3FEJ=Q+U)A1@Ol^paV2DR@pxo$W<p47{CN6YyZ+Via1&~__z|xVceLEX1@6kJFmdDo!-MwJlCYfKFqM<lK=>PEa0QZ3wZYp-{HYXf`)xE^a()pGWBP0ay#*ZYWH}g&L6&l3c(3sbhC9pcpZkXaE+82oA|fLw4@rOFE0YMWvFyYsCvs8hKy!0RB}LaqR7@=9vw=EX0nFox9Mp^<Dyp<(B_Fd~na0@pQq0q5B8ekk2+96REH#(iN&*2pV0IkXK0%x${b5pT;qq8~p>2#pld6denhT!_Wh#Q}!9ERXU`cS}KDD<mj)Hmo@5nFbGUN4Oao@RbT!%EA^);p1Ia(wNzvmGjfK^+}<bIg{PdGyr`cra=Hk(&VZ_eV_ua@x|ouDmZ%X-vPItVb5ZJ+km1#5=H8?_zg6pDROZY0N;_cDGH*^EJsS`)98;O~kOowj-e6^c3cES@SZ<_`|ftHTTi`WoPGSXRF=&3D922_N2KEBv8TabE|pKS>pBy?P2LshinYY`xo~U&0|2j*{uPx9M%S&Cg^z+il|BdKS|#L--g@Jhu_inMMN_+O1_|!@p9QEi${Hr7ky1$ZBt`+jY-VD!!vqZ}hW@tn-paT8LnW=&k+gy^t@Z9`=v_d`gwxX{926T&a(7uhcwI4_pcVh7)bw^R}U!J&Cwg0)dnCnxvSj;#<uBY=V0bu;5CC8!*IvU%o^VR|%>pTaryn!o2VIE6t4-))9^RSdsC|N!%JRpHKMKk6Dxoa6e9N$(dBxM#o6O9UBycWV=u9t@OOU;vm5r5LxInAgxOIa}6x6Jz?lgI`J82!ls&2@r>Mf{sP_3W?%P<kREjgozw9e!;79hx|s^sQ`)B@aTc@80nvt7&yP4$lF0(9j#zqKToPSN83+lfi+Iy~0c-}UbH7IOO0Kg}IvUF+G05HTQSHUx7v%zZn@FGwx(!8;qs>)7!iPWuWTLBy*}d^aphKP@Y1!H}O&(K?jD3~!4q;e=jfl2BnXas|%nP*o$M}G+<}C+Zji0WyCQDLLI#I?fbtT|1NPzu08CQ>r<>GN8!Z80;>!iwHIr8_A=KfQpw?YN%FSej}pVWz!gEzL;kj3!kjP0>tFNZ_MwE@=0+_>Uf5CV6hg3mr3SDs0B<I@CH5YvFFo#3tce0KT;+!kFnl?KW1DtXER<d3vboX(`8bPnyK01lpD$}^TPpo(*z?>As6+z8yF;)a$`G3066qH(?<30keKokLMqX<&C$Y-jPoi)h$lI2S1y;#JjA=<EKa_vrJ2R>*{!5Bal-ZhO3^C07Kuw0(v)z3y1_flzJjvnReNl7}5v(K;uc(r+60@Ov~9^;2eI7+!sGlDcJh*gm*&JD{#L7;hzGdFx|$lvAXYC0h~ge~)<xial`hAK6Z}iIamZ9dYcuBxx21F$OvR2Npxgso5t1``~H-!<|^pQL>sgbI=7pb(fd6Z=xIJrhz0LYOqFPE_~nu{el#3XEDijDt%n&J7Y8D5T;=pGbqMpK6*JFl=)j4wFAcaG6RM|$C(RiScO|>So3SLh7n%zMTJ4|%*lQjIDZYRtyc))i$&<F8;Z}D{1xCrqoUF(gG@xE8Lz?E`QGCG%c}nijcpc>n?m-yBk%>{u{-YIWCbw=2=Y0W6+l6nu!_41Lo#v&bDy-w&Hoy!vR<Syy9xt=&<OsqB`S2Pxj29iqa#pneeimPS4}Y1l7RtnO~R`N=C5Wu|A@52#QQ3pRy@g1LhxA&1;)j$0@1c5#y=dRm%`a0drzC{Fkx8!Ds6Jr#06B?M;>n(hTl=l$AL%ss<;7e#!C=r{^$P4LkbBC>NchJoA03GS{O^p=_eS=FAptX(|~8i0MTO9AzrJQGJpsP(&7uzF1M`$azh<>d7US65;382rT5?P<Z{HY(HLJ2$cy-;?$laofhc@QrTfUS7_yT9%8b0a`1Yve;*EnJWm5bVP)RAe^U%#J%#cM6wnn8%!X8@@lqX1#bY@9`NJ5a&XuH%e%l8FHp-Q<HYWu_>AW!0Xfa#F5UuUkR@u$+JoYw(Y(Eq*Yyiqp*Xd-i;-ruOQ7c)-zKj$B6&}}@=<Knf+x}byN*)c^M#{`B$q@HtnN%vC6=l`MU4{s@8-*mtfwf@Y%hpWjOO5x*ADvcCv;YD<))aCa-3&HN2s_Ba%ZB>2Cd_DI>L7kJUzK0S}51^fZmbu)=yfK<0EC_ExL2tWWLu!|Xsz4da*b)&-mElN6W*N786(=oj7p=uoL&J=yv08oISekYd6Z$AKj#ZDFoTX7X!tnMwJbc>LRlSMKP3J|kwY|qAj8=k~<X8#{&I|m17M(4c#JnQ{a{gYE`M3Jd2z~6uUjyvs<N|C1Y{-m=-w;u^+gpt#Ulk3KaBntS30F{E?37(~KKrW=;DAitkH~L6eLi|tOSS$}kvfR8o$DauWLLHr3!g(m=+)cW6F8OGk?JG5dkGABf$grOil$Scqal}%i7Q3=j~y<6)~c~L-iWn+a`l+dFD&h+cxc1wCttmw{KBI^$tnOo*V?fDlzjBqg}>5NTJ^{K>c+pkxBKc=NG$Ib3T=9qaXL7O`yV}R8L$8t?F<NnH*2%fUtg91FtMNedKcJMF{J|-2Z6#`1+^v*px(6w5Q1%eQP+4nNj3QEI8JUnzQ-PC_*K0cOxlyzG*G(qVwG8#wv+ZH9SJPbwQ5Y^;V;(|A$u(5U_+Zf%Q1eYIH*DYZC*d9X1Z+V#1~uhxmsajQPB#nhKI6(&(-I6MNfvbI64>T+Wdphx9br2YIhY69A$FDs{(XJ@65VIrcLM)o6!ezBX4?)`ugD73yICg%rAKy4f4%)R@Bo(pFayxZJnK&_l|fjCwaEnNpbWkQ(@Qdr{9f>Co-Zi{c)LggN50ExN7rMHqpV_#_|p~gEKXJtN(ZPd<mN|<QZQmi%lyhUI=K%Ac!6(_4rX8a2qO7%+fL$`=tO`>tV(Mn65kPVP=S&>3uDD-D?kBGYOcV!+CkCA()A@Y8Kh9_D`dcss{Yw1s=F&iKj@gj68jOw=0=&$~wtMg+7!HdTBG-U<&qrVM4fIVd<7tB(xwU83)4PZ(z*D;jHWE;}ZW0YN|cPqXyR82vv`m6*ID!FFp=?Wp#>8uAD|_0|GzurE*84m$;c{w)KVo^dXUQ?YKWq@(<p7idd5#0SmgCBNjA%&DdxPotKULyoL(A9n>5H>YTL*H}kUSodVChj{t8i_Mv;*dZS5HB(@789{v@yj}*9ySd^l(LQ50qY{ECTnR=gBiQq;y(JETQh5@o~KM(vL<%cOM_n68ssfVQ9%B#o?zt{)pl&y~rtcZDHUhUX%+?daq1YsB`f&Vmo(_*lE?{w=gBQvM~kKyNm(l=xr=u~ebVn#I=8eQ+;AL{)B_$!bD#}zDegO`^AH^F4|3m}E=U%bOh-SAnp;tAe<QIJ&|-=7|Z4MnNDf`)*SClQzxZ$ZkiUf~R7)S{xUDzi@9zHJ8uIisy&5*!`T7Zc39q-AB}VAS7RZ<`-ht)SYogT8^IBC#})xZL{IU{rkdtC*AyE&QjtEg<z8dW#5VX5^)EXE4;kxcyw>`<BNV2(`?#4B&7KXU=ZCc&iRSvQgW;0x^(PS0tJYYdpc0>cbeX32X6nk=4aIm4eYHao03zHz`o28-+G3Q_Z3YYhH5ukyd_;Cz1JcRNO^&!-$BvH}Kw%dfz%@dihPJ!cmHYM5(c1Dr;;wv?-20VV1Vf1Fj|G6v;3PGRJxSL?%EcXMVE?=u=i^9E>=^@Ft{c_Z*+wt?R6ugW=E9a?Jy29nld=gL$fmuy}D=^-YbMU<VrfnmhoP<}J<*jvC_r9bBF#<M>4WzwmtR<@g!gw-89hjzWW}kK28E$IK40JryKMK=8p{0nIkwxpDN~3H_?GkL1w%fYERim8T$*p%Gm0UYMrQ@MQ{SkLCnOpHU#`4)eXjOl=F{2^~9TcPV+gb9U9rkE_tl@KA=SqVf=VJbmv+oYR$JJ2wT)r}@bFGa#WH-!AxAAHZTmztqmC3?r-!c3kOr6%FEqjPHm62{=^p<8NH;Sq0-jygZF5DieF<XErB_u}408G>+DVFgYR@JOYq-qX}&n((hBp=3#X;#c8}Yh0Nn1E8425o!^%rJ;-Rr1l1tfrVnz<eYkrhi(4dqf(3WKOI(tN7NUynzcK2J;S`Z3r#!;2o~EizV1WsxJ7!QA=YSV(!FVHV)Hi%O7=E4!evT9X+!9M?xjxXUb=N;Mpkga}pV^LG93F4RM|x_?KN|)<jB`vWNYBRh`V$E6*ywaKmDSKOieh>Jf(rtMWxxU~zzB(~tAq{nUr(oivIK@9r;vYn^N5zBYUWO=BOrT+)gA3O1tsdu-Wg2APB;tjdN2ZEk`hk*k)HY>XdI|mL;eg1z4IJ*{OeD&H5z=*U|lckZQELGdm&f-K6C{;KgcQiSUEhhR{t}|$On_c>iD>M2T|xS{JNKedIC(swkx0uX^}D=LKVFQQOuY6JZ-5Xr~VxHS}wT^pRym&>O~-V7gjP@s{KeC_~K6Rw?Q)4fgM*PV}NrnnBVFVR|!QJaJI0>Hh=De<3mTzD6|5ih7|GM{M}mzQi;d0#EF84t_`t|WwBFr;@mt$+u7_Qk0gvf0Y1UIa$fzu7q#3fV*pznk$fq2viDweJY44DqC6OAbZ_Tp4TSWnjD-fI(!N>JD_9b;H~T{O7q2g1+0uj?Ea&vZZ9VfAfyVW7A^mtj&P|%&U@mkNcpt>~uhAURU|+I|^=)mAk$wA<@S7XtCgNt{{0o>EHy5D(D2ig2djg(x(fnbk;3S?#T4-v0M-%N`B@H#mi`QTH_3Vl5ErH#x6YmCjVjM$Sav~#DI^~&1Ob)_##5vqxkr9mmy`+Mv&(SMOC~9u#&54}<?6Uo{G3gw{<&Z1vERVIWVp@(42TAq^{r5z<E=~+yL~uIZJ#ssEkv{7vBxI8#!)=w+gB&tAiE>F|!i#E~8!cBf>SVeu!5f=qkC5%C-Z;iejvRPICyPw%cNq?ogO=ETAGh{-v#upW6H_8T=;l~NukTg3X^eWfa0FVi9JZc4%>$A8?OdqKbKi1Ab#y-Ct44G1)ZoxC_hVO&JIs>tT|1iHF*J5R?<3wlM1mP>fn#Dw-f{NV`^DTzdN`aBErc?&f}rx2CYd^WgR${@f6)w7!EZ|762oBLD|=2*y&~mlnb}I<71@1RhPLaJ?Bw;C@$c6#zM?YvmSf>W2JMQaztFsG`k^VjyZ^vMtfl))f%h-at@Smj@3mZLL9OX!jy}_4gW!H6nh_BG2q9IeP5BJwyCRgjkA^?_Gg;lr((H48`Wv`N0HJ2|-4>ciY$8xXPHEP_OB_h>O~}?Xn%B}JATuqgGz(OZ^U%560<mbo>?bDH1BI8>+dUkh03nUx(pe_-yTNOWjP7CDC#rMU-_^nVG@`526Aa&vrh^CqMETmr8&vf8Qf4EE)I%^tdi2WF>@TujV$)8toIQfz=)^s?iBbY|DG(dwP;5@fmy=Kcwei9h9I3la>oGg<;MOmn5Lyc93>J&qG3&;p^uoYn@6g!Z2mtuHA4IsD-=unF!w%U@YtH!-&~Q^Q-?!0Mj^z&yP>8vS?h~lFaQj*|u>t^hWLY@RSV-9A+sCb6#M|{4ixo}w7!S3zMi=2n(WQ<F`Yb8^Wsro5z?<h<e%^v^`0G1H+R#uJWPei&l$XXR9uz<jQ{2DnPC@WL4YTNGa!W2hB_$O8oV$tBYPtt%A6fFdi&vt*^Mh!B%w76h9FQz@#LWBvF-rwGHQ#`we>q$T=ZuvFy@!DC_{j$^#i`f?%>_7ia^}Y7)AR?NwLa+2pmXAJ&j|xWvOoac197-~9{%bE0lFy&xDzc9&5X={<lI!vx{y&We@PRakxM<gni!x`A;o>z6A+qR5@kb2Dg#(CkwZm25>v`}==HIjEj{0znFs*E%b`*Jx1a&Qq$QI9z(Nt_GyEusDbM?FA|9-m;O9!2z8Zdv>1b|5Gs;G|B1W`<W6C=Ugu8&1Jb9v>Im;4>UlMy5BAD$Ra*q>W>Zs(j;Cf8puwN&ZO7dY<cM%`rRL?Ph;4B0XI<!o23m_iTre4!EbOh2V5z^$zX5gDqS5}5Hm#?6{FcH}Ng9ay0Et>cSF!I>ZA((@LPG&dGg=PcfjnV6!58xgUQgoj_WO1Td1RnLY6wu8|GxR-WMH`)RK&0xXZL?)BbMMX&^9R7y$*z`e(IswKBB+a-)Zp5}PI+OEDg8K01&n}HG_U}1l?u(3o|QSCEZJHY924SvPiTWFHL=0ZYKZAEDoTRz2QYOcdm~mFf{37>3Z(&6Uca`G<nxYDHLsRhTac^Dfy!U-QCLax*Yz|B>SK6?h}z<ga7+0M=l`P6pj_B7zN#0*5L>(zE%116->F#x_PSfA33TXOnYLq3i&yV+8;E9qKp!jq7wpBGQMfc~Tw}YOq)xyHHjao(FR_6sv97c~oPNFF0ytQRexBltdD^yHMmCpJ@`GlH+n@Z52yf0)Mh)T=Lwm?*gP7cm(pMYV04w9BYi{_3O@tLNyks4fbjb0;8q*J3VxkExjp=8NT`dqY2Y`1k0#tR6c|09MP+Cq6EsiXbH>|5Ny+J>83^TC%+?HReTNe5ju3Qgk@dVK^^<ikF#KfkP=Sc=lWCz4JL~E2N(f~prum;z30NlOcc=Dmn@Fn?f;XVYw`fA9`7+BZLj9gR524+XtdJq6#=q;&7K2e4AKH;NIBI@U>VNG>bu7&|AT~!=ELoF1WD54@e_5q%H%s)IE>CNWCMzX0e#*YGN6%&ydl2mZ|y@Ys#>gdV!5H3=!tp1#_F}GDpBrn*)BPN5ArLithrcHmKy;-Ej$0yo6a$q^UZ%u=rnH2c4a&#(uJ0~8{GbDi*jX2ehk?;^7<)|L&6hi$&v9RtZG8_0)lrqEkjMNI0^RW}8PbN~PitcE26;T!pAM!)4e}@;#fGb%Iw2oEzyE#JcUU>Qek@Xgb((k;-;zJmT=ni6CL7MA_Qp+^NjfjVV)2yu*TY(9S>9ul<;2RH%4j`8q0TzaCk*AOG#R<AZOq|;!#Q51*KS!ANP{xuya;XSq%x8;ksFO+|Nu~pR7}}UEN(s&l_%F1L7y`b1moWJeLNw!HH?zT1W&b59Ffw2m@^L;Je^0zZggb?)toD<ZMf_SxnlPN+vDbwmL3%W3$@JyNvYuJLiSkhgNcFXn`~!SpfXwi}QHx@32v-=bZjhQn`%GgF@>ue9=yu}vxt+G%KIJVrzBDo0_w3JEDJqTmq>;!;tu4AZa70oCp?!r_TCbR(LqKzR?Svc+gub^fBYF5y!|uV`p2u5Y%`GZ7u}wTNp)t|hagZ3@m>McRp8~fZl5_(BT30tY4G@$<_V3B>Sw|}gIUdRGd_pr(Br4iokMSBfNEbzwl#c0<a<n70nt}S=zs40QDL_H5ug9TE&{3q6bc`Kar5^SHIUcl!UPi{NuY}4=@FxD_Dq@UzjQg{TD;A)I(_mK(sR9nMGjH;Sy377^DSqUbyyL06Ay~X#><;x!BtpY%K1et9u9OGIDh;Okl}gbTwd>AOf})u4hdL5Dth#DU6Fr2*LJJ1k@u@Jsi)vpSRQ2TjX6L31UJHcLb<PFzBaLDYUt$WZ!!R+N&V>Mn0>pz6Zz*FJnEE)&d|=@b{paU23gFMejI=%VUD)@WBk|koLwG%z08T=H(l$o8@Fd|`W;YacBEyPs0n9`ivkRdr27rWuIg}Arj@$*8rjD%8&%kyO_P-*H%Nb$}(j+qjs<aGvaWhPHicVVG$VR8&RTCJ#vl;@|*>q5ebVG(<ol5qYZFyxk>gc~zp_Lps{vu{1R#Wny$$!_V?_-yb(>di3zVFhWJ{Om5h7#}_3nN|Bg24`eukM$+%w(N_@9@$ay<c}Z1yMnqbx9tXi0N7JFuYa-T2Dz~Ep4EsHp(fa$H$as8uBVM3iYc~W5D3Lc6lTg4hWhf1^WoHA%}{EbO{PUtDmJ!oD@-_7#7^*BX*#gTR*g!V4e2Bv%epV_u70DkoyLBFGnDcO)4v+!zcl_+bw}Tr`u{rfUHN1_zk@Ua^JQep~weg0ahXYU%6JR@~FweJJow}Vt{~{R#=TNAd{hod+hQvPDkUzgeT6XO{raMk>18O#){u!Ey7O#8;dttrp?mm4$}{+!aNA}ceHJi8iJ?5<;3e^733G)VmN=yzvA9VnY^fBkuT0#9rCQ^F2xV8FR7fMhxwa0gr=r1G>S#nhR%!$ae`h_p5&<Y(I>Q2^PxdwakX+jQloW%Ht)SM)fOd?Kx5tk52N}nU3hnLjHM*JyQxgcX<^zxctjZFnvV)2-<@M)as~D3BIg6t<^_~)Oi<1d-TwH$saxj?PVq|zwDxWbZH@r0zZ@)hl3%Wx7*3BY_EQR4YI92h)ndbhO9IX8)FXi+6%!k;7JUz-vCKrq6in3RvgLpdUx#7ZU^pb-y{ii%@5}qDtV*46gn4bH>VySvWo96rLxuEYRJ)BHelFu3V<5kPJa~F%01z}H&O820u?ah?Ml7ftD+c1966CY)a!4XkI%sNqoo2~27w%)BbwT)&#-XM+jBc7>4z6RN<lu@Wv<(S$A2e=#zNz_-2+{g-?7!stT4{pkWo(e}pG8$@x)IFjJ!X^=)OA3Z8wfqOCV>^LF3Zo8^JlfzWZWU@o1DGm)0_rKh7sZlK4Xq1&lVTk(J7)hwna_%Wld)LE!qm4_1>10_2DxI(c&hULx_c!I5=yh=H7Q4S2z(VB6ItKPJMTe^RA74_0&awZ|LlqZnPPIH_Y4WC_LC~gNlL9A9N6lq`2pfyk3OMpm3;-!@ZqRI`aAq0L)^}CwgRM^DvY%8v?3>v^aI@mMYj9oyRgXroac1-=PJOZNQUi<2^F**-Tzfz&(h1&sH-~vQ2Eb%p(+Fkzl(7CZ2E@syp`U$?3e1(mpk;pgoE7=@4kY4&=iIeD!%4v<?<cRz1sO`OGO_g)5Uia5S~DKox3%_p4LQkOO54vdP^cGQ3C$<5k48tKKQ=Xk>&pHb(<<A!7s`a_7qyB_y?}lktY5YZrjV+A3r5sB2!N{@3%Tfs>4I1*Z>5ETYG&^z6PBep*x#a2iLE8kl97C$mv(7B7tP5Z1tj{x!k<?IKUW){LfiEWdW4!M#V7A#kKz%}Cu(D@**{&N8X}<jO^SqCV0_Arw-$kGyPM7>+tuG=YDc*-<ad&#kj0tb!xQi|lIFi9AC3%fK5f!(cU6fO_hA+wdf;GQvEUe63w$g?|~>s+5iOY(_+iOyq;ITXcQZ>IR&!Os8Zh7D1G1Ixl@@Vr4Gst@1(gTX7C8%4OmHMxxM&Dzf&*DV4vS-kiU6dNa;)+_xHQnD1A(Iwn0O&*e8saOtpAMQ9E;@3wPaYH6-oHp{ffCDMTyOvtkS(^{lA5Y)l!mzF#3k{)pnIaEYI`<I9ed42$63Mt`+K;Vdu_@&`?rnkOGcL1<FhAJjgdKAKA=m8vnCoj97Zt;rJrZe;5p9JEFfz5UA8BsFPBDGa}uh4^5AAEli@rQOQ+9jO;pF*fyect4_J<hgF(M6`qfP!_lN$~%-fNU{S(J|iO**oo~lCFAVf?fx$Z?Mb*NupLbjvw8{+PG*KEnj1LAJ4N-`a%dmgBDg*szGaYdf%R)(jlg<&}RCOoj$XfOI<iSxn{;bwy+LW!2<FnsBqw6f7_+bCn<l`VZ5%4>-{;4Yjsi&_2gyybMTYHxP-W68GfKpAG_C|RQ_>PyIeq40Wq<^(n8VOY|D8>eBG|}$-3g<{b*kKf;+SKkKFibt<mIsR3#a;HbY~a%k*g?rJqa;pl8W-wu$n76X`@yIjP)#FRRzzm_&PM6+Rhgz~i6}!wf8!`i3yWFus9taz$vhzu)v+-~qA8elo;Ob02^WgjSp#_{`&}kFpc;>Ysd_3*hj{%9wWlA7?~a!lPxfr%N^y!kfMG{*m#=+eO+h*Kro0Ph}g*_MgzYs`^CZYYg!ES*ACM91y#bo`)J%n!n)J6Z<YKk5sBORSirVB1AyjaQ?!z1AZouFHl4=e?IZCu@v45S_pW(U_t(R;?y^v4~Q1I<+fTzPUZ?g^%AisXbZ$GSX*Igm)3X@(ZzD%hEh54cR#<+5nz0~a@#D`r)`>?u|amNOO@5)Ra2U7-x9-zSvh1&m-2GC+eh+5m+8*1#nNS<-H%8vE*jh$nFjeY%o@ENwj`=Ym3HZo!ixKIW^;o}qFr-AMID3_<iTOHDdG)bniXX-g)x?-CmfrWMhs=bziGk_eCrK~-mnB4gXx|>;$g2A<f`AW9m_Ro>;#X10h!q19R4SwR*V-q5b@Q?FK?r~C<kxB5bZ}m$Jfb0L0zf8vZ(`-^DCC#fA;=_7kKWRMCOy>k|$9G6v@*X_TbQx1d-&8fR1=uqEcio&qyRR*^PFIuS)?lkw*ivwz7tSUo3Z_2F?GukO?ic1z6<Rkd2cyn8fh=O<HkiCR+>AELK<Sslli`gw7-gkhSF2xH&VjCUCva370i;Ri|=!brs=F0`ufRzX{}Rh{q91^{gQ2Ik>cwM6uH~RSS~*Yz1qvzk1k*M&C|`Vtf=t$A(TG4LAr9L@zQIska4_y@843vCrVtA<y+<>1y%-Z2t*p)+MlRHq@)=91OEP&P?-ytV33$2vfy$C!hnYfrym|cLL}Cvzzc_a|x0IcpF%pFkO_vHq%-&oKFa>k3#f;rwVZKU~B|9P=0^}r~=7YQM!>X;3z=~LC-K)@a!O|#Lf*ZB;_L>hN72hKgvn>&(!D7q-O4YcBB|R3%W3VVP+6umdYDyF+(a%+PAF1(74VHr4ujVov?H=pSvG!7p<^yyKkdy6Rwbyd5YKa-wrDX`N`s1qmFW)9cKBu3diq=B4w4^U)mJ(dh1GPznBn=Ykd#>k*Vzlf_u`!xG>6$2l&_=JS*v;0$#@WI1Gj=@T$V^+Hx8Jz@W~?YXk7hB=A}^2vmdI1%V(T-8)$s53B1Doti}%BMz#g1VC^V_qS=BY~TCK%#+LZl8zyQ_M(0CQjl^w`M_(a+lHAHF3yS-)7Plao9S0nYo`A-#*6b@S9L2~|Nrkr1b5AHMUP3PH?rfxhYA94B*P;ciSKHNfjW1Q1^7;Y&*;p*K2F~8nM+JEDH&1W5hV%8mpZ6FP|@(?IaT3~l%-EwrLuL#1Be)7e-zC_d*kyO<|MZGd<}K5FCVeqFo5UyOc>%~Y0DKsXb_6oXHml!^H%@W2*_Q_MW*Qr6V)PtlYtM{ntia?OzjOElXv|jx4Zrb0my{gbCW&>sYo6w-17|uSR6ZUCv-<YL+cC+ouX~BekggUY}}Vi+eZ_{HT0Ed4Bg0zf5rG5ynN{$sHn)qjxBP&eFPJL6s}{25j|2&Lw<tFhJF?1@^{o-K}*iHzXXv$hhadB0Z3A6q>Zt5vf7CKZivDJYYD7lplHyaUN$*vFAU#lD#m8_^MsUw{<T}_oB|rCuo=z~oO$q<%L$w$h<1vc5hOIXnLYupbe|(mW7QxjELq3$aY+zh{i+x%{a25f$fh#IB)WPMjUY4cluuwnGlQK)%}ssY3ZjXOV-5Hyz*&2m;97;KPg&dS5h-&asYVz<dMy>}3>ykdN>}Rsf5(uL=Ku!>$JoXPD<(1Wy!*)}*BmT`fQ6irso<_~GU5NsG`zn=z}16q3eaW{z=?W<tH&r1ZXRCkhe%)>#5HyxOHG(C6u_oKsULEY304{a!OhoFlW5y6Ep!V8$RzOS0O)<Fc8bf2k)Qr6NtG^WcU*NphqW@Ah_wOF?h0d0f`1_+$3P!)%y)TI<3WF!oQO3N`1BV;+|@^hNFE?L-9I8kxbw16BRza<Rth^8aGb6|9%o(A;{`uxC}?0Ofp78>1Pd6S;0ee<IM-Wdi!<k|ao3_TWuRw%vt7`4md(Fepo6qw`igN+K$z<8$Jz$KNKt;#$9#G02tD$A&mKs4c1+$-AXm_gv!0#IV)6DKzo)R+68sBJKi(jE#W3jBXfK52tkR4%0V@EN7kX_}?p6dbWc2;&ddkaQV-@-7XqsN>lF3icYR1VAmS<WH?@^1t!og0?1^C|oN~9O%3i}CEbevE(?M8qcPi7@z(3vD^<x4leG*ZB!iQl?3k)(u1kVy9E7c;q;@hJtj!@Bmq>o=$1kjp<dD((AvacnaGx!~*kp~M_WZ+gK-ogu_zAfGODmyFXmU?(N7Y*efxJWa&5QQKI4{rv@)A>HAtPoHv;#lQ3nslc9Kt=syOfLfH@{UN2wq#k<6mGD0*Iir_Z&C|AcRSxO&`VT)8UHSKQdY(H$V|J-$69o;?0Bgvqw+nlwHJdr)9~-oum`m<!54as&s=yvk?_YiIB45Ac>P-PHE`lir%nEM5wq9+#3oK*6QuD7!bqD*|f=QrDyR6{iy`3Fidn%l&!rS$kVt`NONdB#PPnU@JW!4;&VfeoRjn&$;VJc-(s-+3-x_Vt<1wDGPs7Ch3oI7beklHn4I5OY;>AcG7G$dsS&|`aQ(+ajO05VXfmwBbF0stMmH0^?Y^9ed06q{T_O0~o1MlJ$s179`Ul?7S>BcWtE4}z*OI!~INB!TcA3XbvBCmchR32`wbN|HSBv!9CKywrf4Vb-ZA*3ViQDil%`XmFTl#}JB0(j^?b7GO1+DP^vO&*|~<8AEFONWgty{AaKT3Y;cSs|JbI_W?SWJonx$?kXc>ZrJ%?nIvNY(Y7;bvXgMKN8^y7O+RA?6^9S5w?=+*lG=9kyLfG!RooE5!<v(6k^Ldo0#G!ukS^_r$xVPRCchv=GKG4#|MB=vS^>CMFGKWT=r0*d`q_##3uD!%{QdgU)J@BI&~eAKkvjihe7i+=x<<$U#xz6!^TGq+w&mz5eqb+3H6jQ{K3b_%*;k5CzD*h5aFh3SFiv;#Tm<jHQW<Od@K4w&LZ}0PlNu^Qh}uH82ZhF|u`I4r=W1Q<c=*Lk=0yh<LLV|Dx+Ex1rORuRuf;Tvr_eTdThvW$BJVyt%<nktA9LDGbFC}q!h;;O6qg9hpsBaLs6U8jMUtV;ASYG^Zi@!MTnscj_~7XN^@<wWdE3PI<U!BqzRI+_$sn!qyaQreEu=fGib#dr!lsOJd^KbEVJ3~_tNG&37cqz2Tam-%jGcH5P{CK<2i`FrKHfsBoF(tk8`G_oO+T#5O^mwRv1itlnbSe%C(*1*-sLSv+b{~IX6oqeL{&x^m_As&Z-RAq`uWapdPqvILhh+%kL%0)EE^_p%$kdj`7t24I={h2^l0kcK{=x6q|sE<QM~A56{G06g<&_mh*3#nNt06a+$ENBEJ*zMK}F9AUQQ){VkuOe#5YH+y{^%sqRS@0BNohQ=WM2|EeUzla*25|=!xlqikrHq;wVf%122$abWuG)P)f3p*zU5()3`Tt@F+_iF=ck5VbzI;stB9-j}{Fi-lM~3_NuE5q^dJR>zW<EfwpTdeeka;Py+!qJ-jVYqmINJZau~VrB#MdH!B3#o(EW8fxWEBi%?7NWiHYSSQMEv$W}ySFQ7x8fn>D#;7i09u2z+Cxv+6+j_h;hdo$H532G*Iz#mqh=zGWi^<o$O+!W(<I?8w*)e3wgN^}YsGIQ)k#agR#oP9IO!j7vo6^{6}hnbIXx}Nq8=e<f&eB<(WV&JBAimIOA8g0(4=!nL+LLq*3t#RCz5XLkQ{6={Ds0b>bC-`yJ_a~|v&&0(2cVO(3a3Un-iF(+Bbjv4dqTvFcs@maL@ZLKP+3)A5gl^0{<-@>CZ+Em?%n6g>f+w`n56S?i$CI=Bh}m-U)Wz}TXQg?XvNJD@c9>ewk2u*VBA%|G7vhDGR0~NgXP+*8KC`;`--J(B51->4S6cU22Nagb^St%|ErRrOkqX*3@fnjY`}5d}dbU7zWqcXB{VxMecK5?!WZ*=lkCARcFr882nlAi_APMr`Hv$X4c1>$DA`o!Gvt_ZT>JCr4;fFNDO9NH2`00u+P^j$N4<y>f((YEg+9zgaW#B#rd<+u8`iuSkiCHWm-WuNUR&wrp0D6pOg)^jB2%UattI)Ut9Oe~FHdrGNR)_dc1Nvyg;-W4!ky1p1l-BP)@I|n-)k+u`W4`%r9W!YjWs7u@C&ahB8Edrn0vMG7j!!f(j(z7(hXgtNX|eHF;(1{4_3Q{tVluM3W55%m2z3v`48A~L&*#Or!w{mNUVUuHAAWK(c_m&&11p4I&2w}-3|6P@u$$*Lfu_JurF}6hSU$}!1jtod2+_XE=G^e%681}0@;wlXlNE+$XisGsD=J|M8XjIEp$qZNBo|XEmdC0Fj>$R8eoJ7Ac#bR2sHs~#z<Rsj8_m4Wo&_Dn+2}9~Q&J~YZ3+L5klxMQCBN&)?)tGlKhH3+(0++0jrBfc5uYc~5rHPD)>qV#(pQTHLKS_x7O$%YJLAKSL}mfS^xV&4ug4gGk}X^-X)mXD==N|b2M6Nm=y?G5oJ+4rPe*l8?|lPbAZ#6zS0~6=$Ld{dVnIXx8tA^7D`?Cv$uNyfqVy%)1~$?uMn~|lbtsvX$)J3so<=!wN@;*s>FlXDhC})D>gXs>5%=flhtaV}@fo+HgiMFX{C5-a`H)y0G|yKu<JYE~HZSaoH#&D^r)GgZ)~`ib5#^Rac>FH~Hy|aB!4hAa6lU2Mvu&IEX4TXNi(hk76S~izQJ=)P&%_>1L9AS(OBnqn`605Hw1}Sv>+=3S`|0(l1?U~#6OZPIYCTOFb6VTgh)x18H{z|WT|-jGvI(;8g|u}*?<@5{!~tW~o|CZZ_rR9|`P3Tyof7)Q1<fg)00D{M1Q`QR)%y2tB91+imt4J^TZEi~e`V2DX@ZWqNUTeOriWe7>gHV{&?{nSDHf8(`46mT<@tbOCxhQz@jgzo^ac*<CPDV`;E{U8)oD>qYKI@cs6<l)N;9c9L*PoLxDA+sFbEO^G#7#)k^v9^qB($5xnv{Epg-^gPpxPg<N0T)mtFf^o(_((H0<u~-WmDbNvP?wDa06K^vH(;N&}Mvasvb4U@)CvqH?i!(zX0rJ5DLmDc^m=F83pHRk<`=-kOz-beo97a8B!J^Xc!6bnKRA*|1n7e-;XP$@mlA&FAWi7rO9(E#14*VaqG<m60xnT++Qbce~-Tfgx{-N++U67Ob=VlrO%W?kyv9-*9@5A8Cxz%J&#17e)+We9I$^ZuzXN2w`{U*0QjuxG7ZyN{-MS5nU_N=PD9)knIZ582dG?PO49;#+gNYD)MMsy0^0<MIy<6(*f(;l-E@;_14xm@&;H|im_`F(k=!mkW#7E(p@%WiZ3|RhJ4BR)ff5QI!fyY-zk`Z3CGUTSr0;g)1j;G4o(*zwCdB2(8?zt+6P@n+KAu1JI&e)_V<vgC?@zh=1iC1n~t(>OW#o+q<Xr<@Dfgs7K}JDl*|f^y)iTw=PIE}W#WAU)yCRvq-n88F2iMnuKAkKCh2%L8wN{$$pWP|Ha9Fhp-d#5@Sl?yLg-1JE|IUo`L(|~))=~+Ehj@tsr?B*Nasx@$?!G5<(?X*4q0d}IXCl*o@m)%N{Uj(mhlRCjZ*bgi>A`xD2)SQk$E)uh}q~+XI*{q+fbMCL1u5jp}Su6tc$3*pq`3U&?!8P&;9ZStXo?BcEQbhNT=#_s%!hr@(r?KuC2<vqpN<q(6{>%29j-5f8AEkt@#!z6oSxN>hq`cO5e0``lQjlww(T=tgk`~sqGqH{=fX^Z=tuP^ZhH8@@te;P70rW5XuTYG(ndWzWwTTR!kY;^at%nI-g5fCmW;J>M&0EXhbxbuw*SMyDSmZSQEPUP9`78NW3e1@0tgqYoT7Zw`7@2B;1e4)z@WFl$J7D*qv`)i3kbZN3WUZgVgKbpr9sYOkJ7FvM9*X-Rgm(aS}Exw6P)Gjp#F8M*V*F;Q`770n<k68fB%P))(P~-El7u#!p(Cc|Goc3A$x9K;4f9Fd$(7n&zv}9+4|HcWlc$S~j}H(W=x1;eT#XJu6MGnqg`cua1fqD;5Ph0X#{ROV}M*UpVFE$vUhK49mkFk4K6gkDPFNxT5>N_UyMB760;FQu=s3o%sI!s$a0epb`H;mR3fCn(~@8&UiCdV*!*U+QNJ4sMGuLcq~K+1_`A2Qgs5fKZ$|mU^FC@Kmsx}lnYEi!k|bBrUVr5flz@0G>{<EG)>}5Yv+tI+9{pZX<wYt%J`n!C*L|ct-T(R$9=HDIO)S`{olR`zj}O&uF@y9v_|>$A8Ixi4QG9DT05b``hF!~Gz$+NNF+qy^u3j`LRoE;)<0HhZH>?6`zNc7vp%=BCkeAoS}zkxPcl~{lewFOv0V(#%_50;vtcpC1T`i62ptFz?j(UelK!%cP=K66(SzZQgcLM1Uj^OJ7bE)F6P8X;fuPc^uC(j2#cYA%=VmV4S?6{#I@=9#GL9;j>Z2(-ig1k39lbT*+X-b;PZ3MuYBYvK1Y2|`<T#y)P6xvS4HS6XP(=mvf85i|@B<3X3<%V@_<TCqg#JwU?4sy&vWbQ3+4RDN1^R5-W4R#D!soi~6h5GeD`h}##F@_fzg6<##$H_?es9_*UzB`(Ix1*Y7K>%}q`e`eUl0U;f|TJCzQSM*EGz9=9!rF=I#dJ@4^>_3gQ+U(lc_Kjc7ZIB1NF`w?&YfZ0y$jx-D-x_=E4d66WS-t`|0=>|8qHpP5__kf8v9=pU(tObk8<Y5DX=OAet+ciU(79x&ef#D*^~rJ%?;u9tyP3pM~};+z9l+Fu=g18$h4FAWJ1;Hx6{)yfyTEC~!QUOK~9ftcy+g?aj8YimeNawhA{0r>q(aMK|@-A$YYbf=UBj4=83XB-60K>@I39?D2Tm^Jo-ZzOb<P>!PmfEVph4cHMU@j>ge6DeHVQ#fdr--j4ek0>P!oLS4C>iggi9qaqd`)~P6$W$bh$=Dh!=8N0B}hw4}z`BjIqF4nM+-qlj`(|8g(4FYj52c!vAg9g?{g9aNQ>5`x#t_B|AbpB33!pwCy5<k~)5P(btp(MwZ-09U=gV2tvy+^uZ^>vpc)Q1EDRa{*Gs@O=D3S+FXtFeu%x*D?s4qS`F;(&BjOj#S&M#Y*HEfG~<%nu&OsOsC0=&(4h&xPq|Wv;`Z2oWSCs4C)a+s4(sI<Si&7U<(D5RY&pGF4krwo&0KHBxA0bZVu1Rparc!SY30b>8(bs4K1peVU`<R9H-1S8+m5!Uzj4NMb=1vEVtrTpTS9b+M&xTBwYFzrPU{w8VmrSRlRSNLy8Dre>z{W~#zG`BrCc_oEk=J6T;cx=_~I8{xPg?_q)DRXz`!pA3*8%J?twNW0#5vx|E!8IpyL%~gDaXSJycn~K+4#ldkY>-D1`1eZlR{5hGbE^y-ACoY!`QRq*ftZ+Ix{cUuQ(5ws#k_O6>6^dGvqF7!C#Z+}KGAi9&DGU@yAR2Uo2O#tU2T26;_Pi}`$J_8;VEyf(4Z~#gG<jSXJ*6RN7^1T7%a_CA<GM>95?g;CO<ZHN6cZdW!2O6qwr_NA1a4b!q;<lV&e|#In{{)J0U%Kf*d+5gYI(Iz{c$mjv|p?in3TqDe~)4TA<%sxQxw*4>6gSyt{^euuCIhVwO<R8DdkDr^sJ2X;e($pq6IV*m^57D<Smr(b;K%~v;KrI!Wkt7Jm4pal=k-1p5BuZ9M)f!WfIP^Y{5z_Q=MTL4#YHZ^^s`L2I=U^u7@AO6oq4-d-qbHD#FJDqVA>G<1%mn0pWmR!s9-001;{oW&(3R81q_lB;C+Qv&V)p216yd5Zp)PVPTCi@5$&M3ML936hPo6pZ4_R`s3NChVDK5<|)#Iwm2gfQ<!*jKOROGPD~hgdPLJ9kJfM=HnawK6(T&xrKs+#GxltgKET9N2FC&;P0bFYUFV0<w5=n*!lNPl`Yxjmp>x}FIyoQ3&bKbw3MqYA<*X2577eh*e(BG>iypD~4e7;ldYO;aqH(Yyb%wW6PH#Px+^e+IPHtc1kSB=nFH$QazMn7~5Gr*G4#br7{~gRQ3VrUG?df9^3l3=6FvRQC=@-s@u*tTuk?(4a?;qOe|2oc2Ydxo>8VkyU{Xe60ze4rB>aWu0@en&t+AMm|x~xy%KeP^fg#GX7j&ly|@z3@5KmB%A7q=N3oVAvQb5eZN+iOFJ-rmywqfu_uSD(twM!~G^qGuY1_*FWLZ|DmioqBb!!i~lPL-Qb~ga5!mcVV60ww|cU#MK&7CX#_t`W7S$&oFriJw`~Qobc^8{G1bO877oEkvBtwfg&j|N+=g1B|iG_>4Jk~aF9IcsGSFOE1QlWLImFr|LAn6OEIx<FDKxOy3)N)V&;r{5y|6H9+ZQI2_OJiXCD(c!zc{Hu)AQ<;Q$BgWD&n)kjJ9k(Dk@3)5xT&Vk%;)L4wECn4Fu?XjoJ}oaSBy>GBl%26v;b#!%9*j8;=;S)XjfYKGoiU$*i55SxOZ;@37xkMM<j7t;ftvW<?KGuW^0$b$sVG<ScLj=F3-Z4$%H>Ixyn(z=$OvcBrpbw}P0oQ);X?sX6Erf#-WCX6yHHX0Hb92gkfwmQxEbQ(HW>PQlcuS^5Nb|cZEut`22iL2l?Nr*o}t-)Rdx@BvlJodvXalW4%zuB;KwlCaC4!`zglG6KrvAcrYYx8SWS4~%lWVV;g{mmWnNtb~M3DI>~#34QFRq#bwEGxu*^<3grSWyItjsTMQNMt@*Hq+GEnj2d9HgUkp!7;H>p9sgf9&&lygm+yom3u22oY#_l*9AxaXjkUy$XK}JB}FT;-h?$1MR_~uOUs|;_se>8*L?WZdbj?jSHD_?7K)bVR>$fR!bl|xQ*R;k=KaLziT;!AW9|~IU9d!7TzqJti>tvFm+{BaD(cF#R$U#IjP?}PIU|{7&*a=BktBDLJPel3F&E>Z#;U`zF&IiKhK7Me#B&MhA|eO|=jY&OlnXpz{pXMW;t8#)Qt>Y*;oE&ZoFsabA+&NzpZ*f2?>U$TpReIb=zl*NrL&ARk`YRHRb1?7BZm_!75V&~dX@8bTBGtHQ1~a5lz+0`TX~D+X{-*Veb`m9+pb?_wA7npzj(d<YKUgz`SJ9&?QEq>+Lw#<OKb@jNA;JSIU?=x(=H^3^A$^pN$3_!c%k!KtEuq!W0)dBXYfaVQfI5j`Y@cyWHOS3g09t$&}y3YF0Zm~#GM1-xo~SN?**gSMXxXCax79bF~u4jDU+EN=UmJpEz-Yaei4S%jBC6cO^HwP3-1`Amq}-s3=@{rCoNb~F#gS=22aB~-xonJ!4Vs{Ar6j>uRpr<XgTe5a8Llz5=uijIGA(;1rQH7NFZS_Cwx>!J13;_g(7@3!Y5<=I^9y3dDXgvbJj?qt&&Q2TWSBaKi?N9VBi488Q+}LAG-AiWqnI$rO)eIm$S~dbw>XRVYP7nl<(oJP+Iu(Md?w(ul7GyD(#cB+UV6Oobg|^G*U}{!?4D<A55`bwB#QC-2-n_MslyTWwwktH-lorWmn@e7rm?5bT24i&=3s_4pFdos3e%FEgAp-0MG-YKmZ&Z5(xzIa6A@?f;`T&A2g!L(MnGR)KDoF6XGcdWhkNuBZ@d600e`<001e+<L(>8IyD<2y5mC^6h+QhW3}SH3tMU1jtvr_6f%3qC=Lk;VPecCCP2=QD*!{IkgGNqUZaQ|kf!atS~XS4zJJuK_vnYMLA)R_0md$&Tq;V{NE{i-n&G<pkX|q|Ab#DC9Q|D*ExZM!hbc6vLj!#cIxG$8Nk8$zGl1>}hfY{y=p&R^;{PC!U=q4Jl|6njjthK^d(UmQceDB<yOs@e#kmt67O%vCxw+q|)e_jPUF9JC$YTn@*WH>H1-GCnGQHdfiK^L2gI}H$<DmLR_*uKoGt!Qh!o2sE2AKY(NF7CFx9N%MV~jmQ*!1{s2JZ~QK^aDx1hNL&cbVH0%Rt@ho>wl1v4tkv^YDvw%miHd<GEo%YUv{hsYO{WZ869{I;Ls+m$Ei1a^uEij7?^+WBAeFv_`E_?f;if`Cxi2oSdCmNZ<t#N5}Wpn<=YZggb^xQYwOi`a^0a=_AmTBz$h51mTMn&=&o+#{dx}&B~BT-(!#sxi_6S<U5?PAPtQM77#9KKU=TUDsC#ys*>qCR9y(@Bf73^0OVQcqaj&OZ#S2I0q^+vEHoghK8AT4rAtgM_6EZ^mz5-PVFEhBO?grHTWle`{w~NIkZBWy!p8fnA~^YojfOP6hz3=1(ufpOj8On-^*?*q#kxcw2ep_mEpj~=6s!*%m`!}4S)&TO%Rugkw>5-on0Z;q>u78<f<P}$k~{M$%{=uo2}jUCRbn>*qXtK-IZ@>aO|7RuH>JQ8t)CDY>YIHqM7bKerpbfxyEtnj%UA1cCLEKeksfUP%Az`is{~0Tz$~ChzLD814nbjgkDKl3Rs<_Rj@pR9ag|4$&2@O`B-JvEQ7yd=RL0_$T-R<d5<I%XfxDa9@9f<?%i_4OqxhyW-~(}7>fQvlC%Xth`&*J=<fE5w5<lND+*yj-w_O-CGl)zNKssMR?W(fHv}`zO=OsdOOI`YcF$#*1yAjY?DWDGsAfcL6E05tClhXnwtO<irt2m*yPu)$jAiQnDL%_*NST!8A8EV4wFP4L9Ab^T1`?ti_4a_PB8~iu{Ik#LiMsG#dZ-Ge!Emc^9{GRJFCIv`e<P=kY2;^Q^46GZS{XV&&BNK6)%_~p<a;Jj-qS?u#=R#y<fHIXHy7RR(kf_F-M|S%j+R>@ODUlHw)lq{E23V~~WcS-{VppIsnm0?ASA%-GTrn0%a_kMi7v4ApE)D)QX38gdespWvn8nh7RlIYv3A?!-TgGIDT99%>u41w}96&tTK>A%7x9_W@{uK{8frXiR@=D~dDYS50RO|#mRS!pyIebxu^W%UVV@WT{^0KF%acUiBttMp^+VA@d!Qo-<O^89&%;tMIC_3y}-!7Sls#9qWmDWZoD9(GKUk2<jC~rm_;s##vbTVfO53YG|H}7`?V1-fxz@z&eNp2en?q5?w3ml#bHVY==DyS|Q2DU-T0VPgn1f*gX<T(N3Jjiltrx$nsrdPE*QJ!&pdV;R_6<94xVeL#MQBL2E4M!Ox2t9=;pbZa*MB=x&9=|q=rFxh&C;&REWCrGO?Wb*v@A!dyB8|zvf-ldAL9tfgxkbcBoJB*hNRVg;*w;@+1+xaCeJDczC*S~SpYF<;WNe1TqaB(O)A@umlA(XB*2VD1blRv_mWqrZO<uD9&=y3QGNuc$`aiRT>i{A1(}wVCyo3wbHkV7+e1H(6YVJ0{LY>`G)HrgPJ`z)gQ!Q<Liol8niV7A*np|BfJRlVffT~?D*%)#ItjywT+{#8c4(l$Ba?kXuN4JY@KSBGt97#6?_sv;;+l~<G<kWIR#R_k@gOCvyl@=w>nQDCOUHVw-5yhL<vEDZT1wu|Pm`F4dR)M(41yd{v-DpFV%b<8+@RJ*yVj#Pc&#C<L<ez~Cfuu~g=0%I@Fb3mH`Ag(KS53$E<l~^%TZ-NkMfU2B&32`370*!%BF=jNoMOVR9w(x{HO*^`4}`J&Au>EZdz9;Z#!x4l<<dg81Y-52#Vt|X7C=$ywLm?BiHOdrws7FMajdxgSu^FWpRL{$HD-R{d2AI|b5mE7cAbCBNwJirUG=j~b#FCi+?6Yu&f;3?9rhd4%cDrjsG0Svl@5wKQ64PWkWiRV9MPdCXF$y)ksuJ7{@rj-y1lds_^Q@_9e_C?>P7*M=tw0F<U}w@_wO)Dz1}~GDjr1MFXI5DsZUIb*RAx;?}J**<D{>&w#4nt)dHyws&lk}I6Sdho?P>b+4&0*?0V$UPP*I5xUz=iD0mtn;Vd|DB#1|0p#Ucbuc77=p&yCs?k2*7j->{AJ8yf@1&4*C{r8(y>!h<+4fHVbR4vCWfeyzxl#sQa$U%!i$e!rGDM=#RpeRU}Lpk@tpv}r*r4+JXOeWwhhutm!(rLM@9+6T@cMD)mN#`TitPqe(8$s3my&1%zU6WI~y~KV?j6ujFwJdU$v1qD`JQUgu?w|g=TGca>r|!<ju5KpN!1Wg;j59HflVu<{A`*0PQ|PBgOUys`LOSa|f?@Y&XZ=;l&Cb`XKu_1<#nP<=6K0^FS8&l39c;jeG|cl)1!VL@dx{{G-}FY*7_TOJ>}P33<E{5+dc>dYB!DyYQFXDkUT>pAhps>&NUCcOd;b*9HOL02<RJNx3}S^V^8+B|@GEoL&--zsiFH5-Wd=a!ray7*=P*f2A^J}*Y!>sYA(cE(c7}S*AvQ<?fmWy{tg8FfZJOGD@`5Tt^l1f~lci1pW(KHLKC8tbSebaikhHt?^3H(MvM=ze8j6oq=Y4Mj)$qj}FXn{^9TiN92mYM&>{#bk9Uie*3zprQS(2zEb2?~II^QJPFM$d5%U9VBphlA6Ok^v$GGYRWrE%=e5GE-YaPW$8+0-z&@8hraR9y3Oh%TjMjtZG2w1Ekw`Imo!>3Ym8yGNUf27mSB%54+Y@(Cgbh-9Y9M0^>T0+eY;2}qd(vjR?v>MHp{^-p*eZlIoFmUXUYs)u)aGkVQ%$T8~+uWd-WBz?O)P*9q4f)PkXQ2YLts&#sBT_l8dpk<5wg{&rN|FD=v{WPQ^zCU~d9O2R*=PFO|a;#|=B?oZG4N~u1ek<dafiwzP5`(;F!}=Sb-Chk#+ud`h#2P48@30Sq0b$M}K%Nu$q7OhsxFFHGg#k!R?GjIQeAnLtg1aFiPsGj6xg3va1eLotMaMo=g$!Grdl}dzx0YT9^6;$)JFBBgA@~uVXS`~1073WQ-z6?wiFGdHNuhGVCk|~70I<6*mg_&NB}2+j4}Rc#*_7IkLh^iJq*6@rMudaCKZ5;z1S#QkEHyqof(vTP7$=d}7Z+s&OHk#eiFDzX2!MbAB{+Z{^NGRGj5vWt?GSqatS`e*jtZ?P+tQp>9CS=#$1fc?9T2q2WrD09$IB)`QG)$qX!j>9kKbY_&B&X?JVs`02mKf{`**P$T>Ob;(23mEDQ%tCmq!-X{VjEhY>CLScJD3amqxZFeNKoFZ<(YTE=Q!rpI%R2M#ds#obn3Fc1hlux#y>?$h5~11t`D(ly@35zT=E%(N<|w3b^$&w?rG7wWhY<J(iS4OrZ#Cw!tq^%lsQm{+t`TK^|0?yluxIgyAF;T~TRPat~%1;=nH1C=Ky}xMz2BDd7T(7DWsV={|(j$smQ~zCxgDM)L?8{2DT8V|UmgI@oy3iwq-ApN)ppl@S!Am|#_<*2Ji2<u6#WESQc0!{q=80ruHAx&1L3nL$E7i=0CMVyuj~p{tD^O^hQA@@Bz8X$NJ+mmr%@9mzTI<g#x*v;5EX1G;7xg^p-?3S0Z{z{t7^ZArz(=ptMt+&)8`?|$gv*Rn|-wL%z`$HMdR%C;4hf08b1gz&+gt^(9UxdWIpZH`XA0Z44d*56M*DGkV(j)u?m3xfuObw~#7RY$pK2V9)>UAx=A{~-w>tSSt;#2D4tTsb<<JTVY+5LsvzbdANrTSfV_J>&gw-8Ku7zSsfYqp-?_3@nCR9GV$P2iI%wB|CLcI&&CsRAGBlGM>+SSzIA&b*bO(0)MP}ANJRO!!6Xvydvl&wN4z>7XI4^;9V8Y!HdB~R&krhEhG>_{(&OG0nCjXB4e&Kpc7uVE0HJ|{Js-K6p|s3`+#p!kq@2!2=-|3TIxGf;h)KP7F2%tkgS_wS!CEcT}HRVmbug<)#;ArK_@ZOHAe5N3?I$(XOqCG`=68+6niEmJjxMC!yqPoda{gQrLZ#TMLQ+K&mMgOu+9=ORMas0>W{SBXlBfMB+-DulSjw{5^XZNcAqy$LBqs*`K$N!jKLgOHWWJp;e^@*rJeO?HJ<E3^yg-|kaPe(t7vJj=&uHy4bK+hQcK<3lm)Rz>}_#Ytbfpz^n3I+_(+)S*xM$_Sx~j*12c~F!PeuYB}HUn={y}ygnnztGdr^GMr(V4Av2uj*834za_M<$6QwT(bhRft(Hy0?-oH`|Ufvc?`L2EZXpUd_d+LfXZaNn_%Epp)!df~KZ43BK8lLbu9Qn)N;8uT;bs&VOGS3pp^k=$;3X7=~huXnh!}vc{Bi_L!T}G^i_T-C9)6g6yKQIj;YD3=o-Y#yh*TGQl*MmQI2Ms`d9#Vy#KpymUaKIwny+oG$Q9pI1r#wcRo4I-~Y6*1U2A?sehT#j(_rA`Zj)0zH@yak}HU$AXFA0IZd6I`CZEjUC3?|q^KWfhgWt^<M0xjrZ{Yf~lvR3c_CsF!%!qRLWT}9;Ucv-jBg4shw_k+Gp^RnNYo*W$zAq7PxZy%T<(rDP`atw#rbr-*=v&wA!s-WlShPBKy!85r(#+Fo5;K2JS*!CdqSafh{yS=<Z^mfR1P_m{>$m}sg-#@pKNIWD$lB!{6beR|HC+((u(>NJesU17n5sq;NWObla)D=X>&TA-UY$kfO94Q>jl4C-Hbhx*VFVoJJOt^oD6$BQ5Z7g`He*~2~w~2O`J}pu$*!F<L1W6)ca706zaEp$^&z-Sdax?<NA_mE2iG-syWbMLm>FXoeSEIfS%=&owQzcY(`hyk(#X{dPH-YlLfGxStl;&k^^yJc&ItpOa@J)hYlDPuajF*&C?)F5_E`Y~q@e3LZN#wV$pZ&OY$_}{cJ+s4!!;2|AG*%QssW~4tS4L<Ail=~7jDxp6r-mI(k<OR1Xw((k8bReb1TkrpQq;UQBA#-;#55Z-IEYHN-Q3PxG&8uav#>FQLc^2w(YLBEqDR5jCYr*Q4-XvA37kU+BKtX5^c-clY-wh*3;+sV8p-_t`QREF1(89%`jW?1%a<qSpd$+>4l(@by%O1npZeuX!1VVY;#YwKEufq}FX|xjfL9wfx&6sjFeKAg6mZKLK?J!Sx&-^$)B2JlPwHYqr0Ze_`o5I}MsA}P()a~e#Gt^$W39(S^1RmJcQLI+dj9WQB>!fr{df;CToCjRp2zoKD3`@AQ0h#--%b~NA}u|N6n^q=XKqRq3U}o+Zt40Ky9Qkfzlv~OIW$o+`hoi7GY<L*FN$B5Aj1reWN-)lsLOdNvb2&!hnlkkVGjDQkhwJ_Jhc+@p|PVP4WbcU%PO3d?qbQtWzOCIvX>MhCODM|Z9*`~4&(VtUoo;iV_9@OyK;ojyA8fZhb?Josl@Oc#9GJ6au>p=qWOa~i#Z?#-P$$)5#oBT`=>TX@}UL;?pvUn`mR)0_oM*g6=(GyI{FW$<+ra^G&C8JYne)YrTW+%64e3fQd1iRxzK$>GS=DClSt`Ff@^bR3|*!%eLpzWP(3XU5mPBCHG1n>GmYCAv;h%}lA6;~(=Qr(VK9o8KU@<ar9;~w|MlKba7u?PP<n}Uf6V}`_UT-s1JBTvX#H0tn#p7Al3neRZSmcS`D6PhG7oC|2#%%aG9}oy2`wwRT_!YKm;=m&>z)9To_!{m7|j&9O+o_TgrXRcBt0J;#O1m`Y!%EDVw1QEZx|d|K|lh6om{7uxv-t!<qII}zc&RI-oL=IpoHXF9x@;`+`}?X(O|NqHwuM7o>Y2(HOg%jF#KQe+Lr|@cMV~=tLUkpDT><F6n0p2^;=0i)_p0=C^oOrG;^?0MGDnRw{T`3KaThtZ%jn<q$tYB;00Gj=k1H~14~e}1^v#)TfHE-<m(jv?tgKK1|?yHW>-aonO#Qno(A$rKkU8TAYei3E@(d-6k4MjDp)*i?j(HHCB9n3K25#>IkZ+$Wz%I4999l@QDUDd-vZRCk?u1a+DRUl;b~q|Wq!`A!>OQ*_M+Wx5RRbPggEGTUmY<K+bk=a>4}6otSTnS$Z5>a+|2T}RaogGDiU+vqWH4Q`iIv3Gn@~5;zVt2xj!~Tt0}&%9eaT;=bIy$C2Fw$Y0si8M3tSoF~h;L%pH0GsPzTuP>aef(w@-O9+yVgIKbaKU{jR<0h72Z?v7rwG#CMT)MFkoWXOSkH6Rf(e9kp8nZ)H>yPC5&w?8L!m6js|`dH!`<x)VNIIl8%;jAKj_Pe8&#HFT~gnXY)d*KxpH(aP?M(@br|D8Val-swbWg%yVSW!0vg@qdi#GekT1ib-Bg<RxFb8=bi00y^_mcu40k)*$C7ds!39*Ov!DRJu+0{1}g+eeX7a8X1x!AjKOO_Gu#Y1m^xQHBu-;Lj=L$sTBwk-*AR7$;I$QDH~Pscva(0SyoAd-(2BvJd-{YQh>OIy#W;p^>-7AYi1}XVyooTVM%C4{3heT(D>Db^mW+hJ=`~=vPIW&o`2I7>Mq5KyvIZP@I{olul^IqNmWP=^!H(K>Z@YV3u6y1F`S_6xs+rV4{V^Ak1rvX;e@96516iF2ppKrcZ1S6;KJmt-czuCQZWWu*4}F5k!otAX9}q%g9%HDd+3cP?brj7Zg-Pe^uIqx`i~kmKlWoshKMMlLzU;Pl96B6048Y)S$t8f}VvK9a;oA9P9%yp>3s+YY_T;QT>uaoP^||joGCOD<=i+7=vFai7~|$Mfr?^D%`w*oYpc>VYk;a$zVJFlF^Jl4QsO1IfD>&Ej%Hf1#%Vr5G}mb{7P1~@GQ$7iS%PLKC>S46c~BaIz2up5W-KLE*0YGX?-yqoL+}S-QJVLsxs?MbESc{((55b%Pqh7ZDmpR%x#0OH9`337Ag2s?^HN=g=NJ`IXx7*t3Igjw%>utfZ0eQsYF;%wj7Kk)I$@-&&-)ZN@KlXTBMdD%K1TavlZVe49bK4Po~*~Psl$%d6{hoRZF%Gxi1!Shijo6mS?U-L>FbgT-PWCXk=2fgh^ONs_bgapzL1%(nEu>zOS`~N7-xD0i<V+8|f-SG7xkW;=%N?OfKLxu7vi$B4Vj>R(LEAELY(Rv=&Q=5zOVwy?MtDN~4{UkL92#q7y|R6`x$+A2kl>fht5e7+3iPMiW^&VvjF?;Pm6&)q7`@(9-Mj6VZWn4dqN!K!0(=%ZL?>End;4#X_s3Irqj!t;y!VG)Q0HASB#Gh&KdbqT3MM(SYba^YT=aM)f)lI_(%C<oI}h_9~Bw=$jIL%xB#rZeyt6%_h5d0Sh?c)K~cR;IY!PSDMD~m{g8g={>6^<ERMKvQnR6ZXdYJpe0-VmMj8?G)DRUp@Bo?%=h^ZRGP8Enxr=Wy+M7<sbBh8Mtfm4ng+?4S-$J9ugZ=z+PSGxwesI1(wDM!b!63GMc%+jLWEc70oi?^rNoymhU+&BQz8hUQP#~CE8sF&|6;CWosy2;Ch+koV5{NEA*j`fpR43K(9#(UY}SHpzi46tyWmak6w^Buc>URFNdib1|M(jCQH~)ZczZ-gZiYrlG34F#sgIF%vNvSVyLWvrS0y_^$74e1ry?1EQ_AA&wcr^K1yYR%;@vWWwI@R;VtC0DeHpBOq=ldPBdVu(KmTZck&FSW?Ml&D3bDQeX4*mvl<X=IwLW@Wv6GD`s(hG~PJMk~r>0aa*X_M7DjBmO(#>2^M7(=W;t|2)n`ALM+$GXWkTkmYa<_Q&W20cAN{R`mh)>C*=i85uUcD?o&tr!+x`;+-rAi-vOwBjSLH!PWn!Z!+?*OryH;6SVIh3T0iRSuXDC;wucxuwXmcdI*yhM`2ou;psI${tpuYqGKR1Lg`{bOPgA6{)7=vAb3G*|1Z)}KLwn)Vud?VGXo*Cx`E<@v=X6_{Y}4GA_Niir!X<bT7>J~VnIvtFZNXC%8qhv;xa9S((R0dD!M6%l4xs^KSW>#qeGx@-abI9Hh90H06vvIy6e*!c64x5q|GMj1fggy6A^e88Ak1Flk0i5;`WUfv$$-^ARQRl!)EC%8#=b@8kOuUd(nT^1$Rk3JKxl#zpa{*grVq@RA^JtaJeLGGEnG(}Nz?FQ@$I(^3H6VYsV3U1%8L}yXIp0at;2NJvh;6!N%Dv<F88(t>LNirJk5o7_HiAHZkw`edI{W1ALxKSi3c%plKU}v%;n3OaPq%k}<IiEN0^YS8xB+$jqB@3Jg>8?dG(-c7;iZ#j$eCLwMP~1d0=?goAm<YL({Hy}m8jAuG!8nIrbUM+FR<4{&x&d${WrAR|POFD~jn-@DNki*W>V`8D<_OEQCN=rms}K57eL2sp#yYU5Mg{D>T(RKwD@c*|7O#CIWRVUF$)DMMAd6z6Hh<*B+h@own%vy<gw1EFU7`vj;Ik}%GY3u4tQ;*xtNx#&Dc!@|e@3YjJN1Nqx=TwnzOf`o37#)E?JsrPKr#%n!bKc1MnR-I#ieiY$2W(xz!~!T)@oh?ILjBJhN{z1`2rFwq3N?*XNFybC6vXv_17i?=Dqf`Hr^;?j032~tu*C}-E9&|ybA{D0tnU>k6N>O2I_q@B<z04N>HJ)do<Rp@K4p*@6ji0w8dOQ;>*0{Xo1jEf4+3*uys_#nQm=j`o~hlJI0p&%_M1s%l1K2gLE}@?$qwRmeeyfSf2sfPti(Xa$WvcGn%(wus;(p#`>O$gaU!T{;Xg;xVIHM9+Q_R>+9S=e}JZ2RJZ?JELHXpXu@4b6kow=usn5JDoDLC8#|O9>-Yx?wD?B3L1Bb=?)YOALfLJ^0c}wBIMFPs?ayz|2*CzJPR+xgvCU?Kq(FSro~fG{mQn9z3w$|-HNNEc8pi#b@49Vb+54RH|LByA^uEPD$34{aTlLo-t{3nLdtKcq_M5mk5TE2*>ikLn2t3;nbqFgHYYaOa)HN%<`6T5w&&~+@67Afld4YgVKL&Mwlb1s9o*M9cWA#xXkT#z*aw|~;92kVbD1%jt^X@;gM6p2%cdHA!&*#MJHJ+vbgi^ioi2|0jfwI%C^$6v#L(OU;P>0u5pv;i<4?fcPv@$g4-<mH|?+6a`O`Uez5+tDoixG1rYUtXfKbpov7kqtp2URxK1WF^B>(pd4{$|GX)n9^)lnBIdv{QlY<fk&1keb{u!<uG~uUz2NfmC5KS^p^*s5#`RE`Z#s!@*bXI`rD%n3G!7`$A*ZvjaC)i)4~=&+;k~MMY=sQxZJ#&Nv~VfI#(;6?>(<p!QFW(Ytg4U9!tuQ31I`?b%#PQ?=iCM~q3jSNYR)LP{A%f~9k?EZ|Jof)hzN$<yXqy!P80kuXI#U0V@N`wY$lB3JH4w(6~zFTEgXQmc<MgJ8CO`Ei{mX8a?I7fFMM+19C#)^C|_?w={F(j;zNF)|dxZKA#JCp?oaKKc?3!S)gw8Jtt=$FHeacDfFZQ)hDvk17cOx7(`|fGnoTY~+S3tcSXSj(;&PnO8G;5hOn&>+!%nf-8qt?36I}1Cu_GcQTn95dHgmGTK-+jtata^~(Qs32i`q61U&yf#xBFh~txGbeQ$OQ#zlVeuXm^CnGc&=hN_W%nGGgBTo4l(mAh=&S|X~_V&I@{6W#g6og`>tm7{6pe*DLCH#UXw-=Ti_92uN_+O3LKWF;2O$D4!!()l9?iSva(l~m<LGql+`dX7W(+CFXBaQqHEX$azL(NRlDt5Xjmyn7&Q)E<irWiYn=WO9a!jJe4$g08uyh@K5Ht{utgf+0ir&58$aX5p=1|U;J(F`Eai}O2P9^~(V^hr!iFT}Ie4QbecCUpf!sGP(sJd4v7?a-+l;Uq>YoT3+sl&qqe4^s3@Yhdm(H?sKj+sK7a(c}h4w$7omX7Uuhx*J(W+)&z+?@BH^h>1v4#&iN3H!x}<m!|%4L2$7+`gRHym#INFB(=FwBL3PKRQ^WHJxF0XA1MsS5oYqYDrXikG+dLf*#MJ~c)z%8$S4Sk6tf>}l8Y7&owa6I5hJf`fA`<9R&7!4!ecyXov;%S;vB(%)i>AU3mSww)1h6&yF<lT7D+ZKqj~#0q0pyK=r%PsJRNAN)RVo>*JANqeoA*S_3bxxW#r(Tuu{%9)A$?5^VW(jhS#bhRHt3CTyEvZ*Kfe6x}Z1=N(f^|c=>z#6$#M#utwg(OWrv5Ej}t(-DURjo^Y8$>TC>al?rKWd;Vr-acdrY;pC*EBIOLv`SnOo3S@~?I^bn~T{ZzQ3&+eF=GIv>bv|HCzA2!KL%0{^9exS`Mk+Be>Ms{P4&O7(&>=?huSj>0`4b{alyOHPqW9k22!JGUqi^2f<oGdw$46s_);6&wT^4gmo}XTUpj65vo&GS!ebGYmR7?-}yJ6=kKyZXqzJ+4V;#BkoTdcewtiu|p{r8`o=bN4O1xn#GpR3Q2Y>L7WYRL%cqNS#oRc~m(I?ziRL~xEqE(IP!u(M{OPK<9a^vth*f(?RE|7~rUF6xLs%L2k~-SoCq7zq~$DG9+<D!r?6>B+5YvS#tknh>1NL`cyV->wO<h|mN3&=av2bv$r!4W2kM)c#s`U?WF8-QILYu2QCN%5_0LDeXlSy^s2yw|FI@@$Ll|CeA0jemGr9pNCDD3{WI=D_zRve;l!8tWyRnt!RpqEP?`JT_Da9d-W+<Ms&&{+GS6hdQw>Qopo>4qAO`HQsCmFn9}hyk5bPvGkXe*jfS2%$&zV(w*~Pg;4d{rGYQaq!(hG%#p@;Of?VDMUPbj5{zeMSqA}-tkGxYhKL&0&;2}XbjeHVBjYtnIfBW@M@2RLgwr*&$s6e0Le%q$xz+r<gY&IW$-jUhvlN4KsUa?|O(&af`X*-!=S0fV~PgWU-FTlBZd^9!y40}(Zij41igREwwHepyWRIxQ~k`SRZV_`a;2;;0AY=cRT7--AzxBelTAFP<M>$|2;nROkno1{q<C(@(|F*PIkbqzr+d86QcXx;6VgUtsg>_9!6uL9cwFL+8+(<x}DG{I%;xIvqt)6!LUD+?eSH)vmF@MXL&m7Hl1w_6__mzphglA53y`JY%Qh5MF_!QQ&#8sLDB`M3gpI*5D8UjC0e<7ZRUo)yW<o)J^AJ7-Du9tF5AJ?}u8aDg*rc$(il8c6mT+OiZ@G3y_bP5L0K!bHa?S;aO=zD>-y7#1#^kR8vJUD&)C(E4{Sq5=LiFt*LPxDh5~#cFh;VC1AmQo~Uu|FZRQlKPct`#q)*w0U0p_eG_i3?F@UQ~q&F{xf{@<@J<PfS866QN%{I2_4R?zmw>?8O6DYwEanB^#}*LLccw869;uee>=daUvz?49uW5@{9Vr%B6fTPxa=pb8D;d(R{DcGaPi!NY$yyohvYy3ds=R3BdQcY)ChYNxyX!QY==Q^Bi^iJDJiF>Hxj@is5!xj0L2VUC#x?SA`_NMb%azL0LR{tL__7GZdYw)Ik$t&ExCmb{d(~PiH|~^xZDPprRGMaqL^2~9YMp{x|wfa@XYEvuHD3N$1*TuJEjKp0pNkkh+q`O6TS|ZCe)sqm>_H7PccuHXvFhRPy=FvUaKDEE_B&(V*4gT@f!sMsj<Rh$SRQhn&brfR}L9~paVRIe+ZTziVO~y<O(<T^s?s;E(T`0oU%HD_TfJ<y$J6{9(H+iyk;t5hkPFCyV3Dn&*d-Og>yTPkHu=9NCj^kt_)$;X9~sUw<2u9;dtk^?FpL8NI1hm4J>j=XWo;D-FFqtwm`cq2X4QXRli0*`C&pStC(h@)e9==4eEVf?X_-T71GpdX~n<0EtfL^(5QA@PlX?ok}8_I@;Xu(tnRr`_zq&+8EE@WX+6kK!PZk2W{BzRMaKj+!X!<9Ab!t`V}l|^=TA4QWLuB}xlL#_vByCL7)UKvkto$^9?#IiCR;D%k0O5~w6rdGq|jN>?zVk$(u%drb#md?`sx5>6G5n=WFUG|O$2V|Rl^s}ozX)nB>fYw#=6~m%eC^|ifj`~)F5n+sDO%eT=tOwi7;6S%BI#f`Ey~cW@QXbk!eJOQCXk4i01=6=@)7bOTfGP+#UN`%49F%ef#DyIPDnUS#KFa2R+BjW?H7EpHROoE$U3HrXex=Z%J<~mvY|qw=9Y;K=k&?+SP+y%9us{{!b?0%i83G|0b~&RK)p3rAa(z1t{V_E(?a0-zd8i;e~w_Tnq~yH;(uw-HHQ)jZwf}M++NZ+0T+^QLZ?NYW37%?Qlk4A3jg?r+G895v6^C9MLiljVU+l9~|}hQi0h-VvOeotPE{n;J8Co*(xov?{EP*N>|LH6bRPe`m0Sq{enm0BK<Lg0&tPwN<KZo9JxqSYFLD|Uze%uURW0f(Hs}m(BQ72iPm8E{NP1e!Bf%ONCxdj24L_mB;ln6j-LN4EtnuJ{ytU3Ua-!5nReU78E>VS+UL+fp}*3-uA0GXhdJSf=sBF#tX!RABoZQd=&Q&1#xmj{0ys=TpxyY+U5pptWLe<N413#_a{7K%EAlfLnwtxgvgQER4CA?Pi59sg3j2Am1+^^Jy03+iyA9h67ddlraSe^kr`Cgvf@M7NHlLjJ`iT+?{~imuPr1G{^9D=8gzF%x8&z&#@5c_6Zj%B;G+e3@oAnv0b>|~HH}1m7F!O;6f`*1fhFnB4S^j0IYr!f5$H5xcJ6m;0KB6*gwOzPuNj=eLU0eI>Cf96945J5<SkW1f9*3P#-qhIDWZbP@Q1K+%TVqdI0rCKo`6|%Re;OkI4JY_zTjl3zYlWN*N(O6vkx8Dx;V9%j<~JkSt_(2(C}`TnZcw>Lig`I;7NP3Ssx*S94YW8kX@VFO4+T-mPeP+_#=AjZogMq<K1SPZABedrPY4{Bs0sVb^t~EbQkCj;+~!f<B*)qwKH%Rl)<?s=bBca&O(iF4Cbq^RW2NL2OH41lS9GVoQE>Veyv3~Y9zP}Av8kJojv@TH)@3TFtc|jN&ve9}y`T8TfT!^0^*YS)-5i|Auk;KuY?@+dxI@{zi9l2sU}r*;3<AmblM`6u{dhx!8$_%}UNlHPCiQn-r;bj}lAKvNS$tt8Lk%Mc9WTB(EA>OA2yRF?h7L&;ktUz3R)v+ifFH0x$DFB2j1qB@4!bq+)Yi6O%5~N%qbojK!6y$a4?=kLSpQ%|KlRhxxd<XIg|4+bk_pay9|;jZFKGeWT4woXdVg>Tc7^Lg*5dPgNuY>BuEx#J<epREQGbLNaBuyU0b8nEYrS;LlJuH^U<C&Ym`hPuJi+Rw<@32`Vd6`!^=<YrxseAHOV@}2!qE2q4(u6-c^^?!lk6W?o7L2W!3zP|td|4S5D>CKLc>K8hXoH*{Dq?UY)M55LK}XEa$y|hH#nK0V;}T|?Ms_xD86Psl8m@$EC*xIv9x;tc`OT0t7!h(cqF5<2EaI?K0-67v}w@E@SD(kgd{g^7M+<;=sYJVt<q=ennb2SB-aE}OKlMtd}9VyXQZ^y=N5)p#cu-ey`YE4a(<5UGMnB=(-au;-GBc{vGeMQl!GQXKL&}Xr=?1i%l5z$l~2eZp3Jj<(u?s{s~`=Fy>VS;(GcUZORxxTTDXS4tPOD>G(;8~=K@4TYOA+dU&Zg)bb{weVqb4n8}+QDbx2iTW!q8&?L+SpGNP644Ay`4#D^<Lm%!6ryI=6uHT!BY%xAszi0{ix952dOM|4HTc&8EVOzno+3`VfSnc3r)Y5k?3W1vs};b^;-LD69@AUTAQc|dHJ&ooqmo{j>FfQimT0~>&|`Uc%Aiq{whg{V=v5ACkYeOB^d;XE`);hb`vCO4HCt83}X_OUbBRV7L^!ADi5xF|3t3A$;g>6Y|oN1$hcHj5*0(1uQ$BX9=hu$d;s>*n%9DKtdJSg3pu9kZ1pLDSj(5CrOA=<J)^ez{w6I-L_U;Y=#SFAdM3w!l$+*ZPApUJ+5Kn9rML1XsRF&n1g=&04e8I0^#Nv^DM}D|VgD0$}+0zGM$jKGk+!1%bBnN~}2>7<887zT<HVGU#eB^`P7Gey~3l_H{6LTB-<YQU<#I^|H9CfpKGo^Xrwf{QAhM6O@VWXgGs;Ofx6^vMzBepS-TrLd9QdOndNEwuTS6gsFcAs_qTU*;MYl%hEd}+CDXn%>;Oo0^^_wt-LYWv7IK18Q4QqVmLCf|JomJBSvI$+FiA@d{_UKQ{yxf!NI7-_;iQ0-V>K~S`zHg%&`~}P}lG0FOX$=gZ^t32O1PrC~Ku05>KPtO`L`!;m1dL0l;e{PmGd+PwL){<O@_JFDKP&I!wXk2w0#eeUr(4`4Tpx-{*!SLM>Z8<q*~==cZ%=Cv?Xvdo9w2LRWC@k!R-b+X3uMt(AIluH&+6uV160-Ba5`Dyp!2n1w@3&*`d589g%N3lZbSR7oNJpEFVab4MUui%#xiaxY9R57*QU{~$UCe4up_S=iQ_nvCc8pM6|Ja)g-<Qd(qkCESrlbY>VrwHB+9U>vima7#LJAIN<$I_stA6%9_I6|eNBFrMcOcESu>ZvZU-XD`kQyGwA*XEyh@Jbchx3BbAcKh(H6p^jf-7e#vzUHI_<<JDTWJ##McK^C~;Sloar$5dgIrdc4Gk>H3Hv9^OFa{^;`=wWma7$oLu&@$WOun%zHpz9>T$uI_O{g)oGA7?W11llBKp3}z}Xt;4jvny$Jj)2wxl0(LDXoJwwPjGK!(id%*Vsni)K_dkNz-)0!SdTWI!t~qUZx$xlo<EM5F|rdW&zn-X!Sr7UYPWQ#=%u#UhxHcTOjzAX9Nwh;jwFA`s52+_(GF0*4!Z#oEUR_2rDC6pTYg@OW>`0T%`_7s&&rC+9o1-C4FK!-Tkn$+Q_NFH9OefbBjM0&uIs_N;MPM0NP2xevS2L*9%}?jGBbgVX_{v18`HQay?f;1m;m;$=PcXmoA1}ciGgM^*{voGQC@Ahg<J=-xWX3ye5$&>=eFQ7TMV;>dX}8+3ljfT&S3a9106?XE76sHw8==1UghkPhoq<3X7*?5{AZf>Fe0Yj3H!tZBoRGydPvh_4HtnCzPPx@Ki|Ecdsmen_1~njJ*{66Vo{;?jCyIV$>x`)jIj~m>&0Sr=*=F}8aD#iz9z{BOObR(jEW{W#8NwW0A#!F<_j<maV4)<0R`9b7;8`b@S5rvq5I|W9xNfS19p8@kO*t6Yj6P&@*I`|;_?^(6NbdfcZM7uIA&s$`}hkPL=CRjAeLqK6faNN4-Jb~*-tA2VkDyqz3n-7*iRI{?hZ;juyFa^f0W>OVZ3B$_Pv~=w6lzGmRo*$b{RdAKk+m>1ZB&;Pv61eFL?oXtct5kRiXPv{<|AjO5cSDL!FMy6ckTA@5#KF6&Yi3MC@h`UBZ(5tB1L&No6U!S>n!uiEBT%GWK{EJBroPx09PFfzzX|(UV}AgZbj~OSnA|!>ff-6^im9_Td!A5%g^7$wKJbh(c&Aha@e;80M0miybOu$;+9tgsG_~9j6>sHy0}2rtOx0LU^N%X(UMC+=1(N*Jz${R#SzW{X9cCHB1{M-~`CTyL4L*JMq#!oFAb2eu)fS^Ap>6<cybW%vRFC6ut7V5@Au-&4EnR;5k4SFN!ttKJ!XuP^Fth3?#5)`F(O$AcI-Rpy{FK-HBq~G)rO6akPL8ZS?i2(XT<*0CV3s#H^kHdfn_Wy@Nr(jUGghOt2asai&P@fU#%@vo_-5e{z2k?RVdssOky9nXPX?ai?w3<;+0Cm9_tYciRgM^-rfB%9F;>#A*=~mbtXo7<KKYH6@*!LW1e;!E#qJW3@fTaDz@=d`lQel+ZYK>Jx;<QilGE9n`|h%pSoivt2^}jmJY4CbB&J)u``|yOL%bKR#W)A6o_b0P}C59AeU1cr+dT%hZ;duw@E25;~IJ<{=GSxv0EjCHL+ATkt$`2aY9peCO0b_NYZt*OwbkoNz*md9sqKZ(6TX&&}d=7+Z^V*IWY>TjhD37t%9khMuH!67}i$3kEV7vCPQFDWvLM!MaI6#|#Iw9HQBU$$mVE9rQ9fc?HiufKQLk?_yv3?{6{Q`k?(fwO$E{1OTPS10H*P;Ke5v+L^q!9P6Xd?JxaHAr*|Q#=`ekUq-w7)xx5+HqY2T^;F%z2b-A6<=N=$fmjNx`!hK#`I>2j|5ufs%qVg{fo`mBa&@k}t|8R2vyj2@bp?fFQp*d~1YO=cBE4YNT_-H>wNN6f2{VYQ)2k|~wPO`<Ikr=#A$OGgS`Y)*TsI1XP#nIBO7j~)!guViT`vJDKf5%daX!u*79i<Gx%47C=|Zgrz{$*NG9hHhf@>E5=L99j@<>0Z1@P?00IDBOIz*p~$EfXNw~mc<iXt&K5`XeEk^JmMj(_jvGU^`>u)@raxt=5m1Y%-@h1gkGX2BC%HaFc*=ILQF!NnqSa7ByL0u_Q~ldC^miAJk0(y>~$_4Q5bs|I+deaP4@xqXG4wR>@OHmavfz`4S0VtcNneJmm6oltUoivdwD%8daUXC&IGY!CPECE~vMgp@T4V$n4vXQEq<l+Y*@`sdJMc0^YA%DFcdW3vpgFgeT|qBBJQ1o?x_2BCGHS25gV0Ri9vktL3?auNl`-o#X(3Cf4cN+jElDlw5bG&f(oz5>&C_B^SIKo4$geQ)_-1Y*{=1taYBCL^eD9|j$NJLKC`H^Fo7>`#eN=F0INBSG)y1d#$fZst+R#-YxktW`-gDg%GKY^9-`K~yMocA@L1`wF|ni{s0;84o5X$RodlAz*Vp4PD_n1Ix@@=-yP$?h*2k_jtI+*M}-cqlA;l{m@S=8Q%CIPI9+8@c9x9vU0EtGa}03U@2pJH2d0$=g2|ZhMUtD$poc4Aa?}r^_^a&-M({$dP0RUO>XG00lLYcveKFTF)$SP2y7t%roMhOpo~4r8+ue&&k5S(F_;$)n_Dz@dm37RyV=)6{SB(h)XjAyX~aqh8$7F4#!codcZ3w<u~+g9G5GmX7viNRtUYmY&VbH)vGQRMxkp0O5DdEu@apNhTAs20RRZ7Be)2v*#<@QYN_tU_U78<yq%HW)$_Y?gKAQ8N<r09Oj5ENOS}PZ5{qfNz6D~kR%oDEH2#TLMkoNpo(keedO8aIy)OkV}V4GGJku*_G0w?4e?b8p}W@kN2ff+Bp#oXbfWf*&me_Id`(EA;h+(2Ijj0Xj7gK0jtJir4eU)O;~S_P6m6sI{xt3a6)!1GO%YYX3KNBgC!W~tOQ^m_Rx*jl%y6rQ(DwF&DD-a*=1063?=`zD62W+qZOw5}8=thj5p(mjl*D}SJ*vn$R)rNvslm^_8Mq+LmYqz*}Bj82x?LD77W=@fYZAD;WKbe?_((3(}IXI#3?qiL0_kck}_)&OGyTr94?ku*oJ&E&&YiY{OlIMp|OwN?!p#as<}A|4l`$j;qKOZKI~wT&=wsE$WmM>E8tnAmS5HL|u`_%g?_EQW!?CUR|9bAM|e!oZqLur?16bE%5jRtic*?;CB`ZmRvXg&2)OwMb&F=#_>ra+!i=R8}{;6RAX#Zo6(z6hXCgFSzPW{g=0%1Y(|_i>4^;{H~#bs>kcA=275iB`a491r{EJC7bWSC1`cW^6iU{tgnrLZ<Sq?rGWfS(naH6bfr2w;!^CGBL0DFQ|lXCr*rsU#s@nxzzLL4F-}tB>_Ofca4c#BZSS;x53FJ&be2W%)n@-&GSkXX2MhtdVRtpzQ^g3jMi7guc;VJ7pls2|SlDehJ!&XsuyWQ*r(~B|)$o7aiW1i1ExyV`1mGb5D@aL#mKW2@Vxy!+9=q*NI|fqvsH@zwn!esT3z%fFU^(DL2_6?4yDyiWCuJtt2h4<dD9OU;U(moba`i<oEda7aj}fc~+sUcjlqTk&u@G>6_=L9=a)iJrBj_jqhNxvF(qM+$w+I`eNpY*3aoa1#xgbGp`^m@@V^6{|$_W?Fq6rx`IigVyleX>kV^oE$F3Vcw_DqL?en;q8<>NCycBZNA3g}u(t6uY5w5gc*L=D)wX~Vbn?RI;X@=V!8;lRrRb@?_@5zEDb%xn}B9CYa|0FTn*`wIRD8e-++4v-d7G7BW&#EwIb7Y7{U)Ka7$_b&jcJG1xNl8u+mSOKjAx2#B{IO8<GHq67c2=<<3?Xe^YIm_%KbmT!D+^z{94nkWmo?0O<NxhCPcd@DOQp2v-_UUT2D~`%xEYKMPqqXGf9OOetfiQ?$(<=6&%iZ3mlD?ZfOfapAz1pUGdgt6>_x^Pcw6H-p*L>ii2El1zWirlkVMeSmPeT@iNcaM}`PAaPDai$qk#fioELX)rq63G%mD`l4OyH2Qwp^$Cy{zjo#ToAMJlkyz7(ztMfRJ_9iZdv)>3cJqQK>Ck6EO4NOo^qQ48U3(xO*NIL~NPK!4PHC)d3Z^<y^S(4P{MkP(laO@Umpk8UDK{l!|9J4bnjFc6*}<iL*OFE%MpXU!N$(5bWb=WF&}rk0X80x0J=EC-_)40|qr&h%VE;lT~@z$IL2foMtpeqL2;t!{BX}J;~5A2A85x5M|saHAdk1hKRzy`N=(V)?~Cl^S^f5?H}CsspYkk3iz@{)KN38jH{p8atT)^aRMX<IF=0&|GJjqoGib3I*Aj40E>aeXuJSG4zbR=RJxD_7y?3D@1qF0SwV{aNI^vG{f;}2SlLk6N{xTW%>NV$e3eCGxd4EDR}cMW8PZGBD{>m@K(^#yR)xWrLJv#OLiP<N5gTR)_R3{oDxIK_?gT_CR9j}|gr#$y6j&E*J%I)5RXXPR|Gw9*-h8{Xm>$`9@!etF@~SG*p!+jnQjq#VR=wD+*div50#U5^Zy}PrCbmyGuIn}J7`@t5!hSTx%p89Bczy4FOa|#KrK*-Bh_uh7)YGk>y2JpJ>Y0=?+^j^<4GBlE%22iB_A2}h2P$LB!;N97orMe|J~Wq=C-gn?4mbkOJ+aWeX5*r<Q!NOGbvwxPv>|8oFv0u-Qst947l^cj2AtkWIF1J}IMywCq(sHU5{GI}XkC+EUNcWVoL;J&)O=6f!Hz^-=%HY0RZ_^}0@Ui)R;u10n_7H==4S#WA{W3SqkO~#&J%#gtbgrb3dMxn<7y)OmhdXXt7<ZaZVaykL|9%G{tL1vmRX|dlsciVfpx#1W@Y$HW6Y!B;nmbRkV;LgzPUr&rM}2rjkau2GQ;h22~jnSp=ywKWZ2O$>#4@<tj+1OK_Q|FgoXtrRQ9uivJJ{vDdaavw;s_T&ui?!QKU)pGBNV$=o3j#>r_~b`<n%Y0{vPQ(!TipZ7Nlk;X!45gW5vg`Xx_X&8Y<_q%b8{s&T;Uh_38`YT$Wd!O)ib;J!fZ2p^IhNXHxy&M4*g?A-D~;KoC~+%sC*ncZ0#H#MHbyb2lSke;L+VOU<Vs@2fyP<X$wjoZu7e8V?8?lPG&lK}k){!~%s_PAXhvG4=CsaK!NajUfzz@fV#`djvbhq_%*OeYJgKifBBFN-rCm1%Z1J>}vlz_^vH_iEWbU{_xQfLW*HFMpS%=rWox&SmPjj2Xql%EdX<l+=!Kp3HS%_{|`N<d46Kq5Shm<WNX*T?x0H%kBvzPwys@hJw?ofptXy8fu$Mc(t63u9Kf}fszXi^Y1-`==u=H?|JACPbC+=!czN@!6F>T8H~S7k(x-`S3GbR_}r@BX8YU{uvTE7E3um}V?t1NJgeuORsh<J`f`+y6#+mzSmz8|UgyiwB&eq`w|i_|7cxC$&nLyeYWR~;oNQ?X5PTt>jKptk_C#DT`z`AgqVZ<GhUvoU=ZDmJ@_QW`Pk9KFi{D=<R(#RGO%Lk?^!6zUv6#iF5OMZ0h>$;y1e2YFn)qEpcBSc{W4m97n>Jaw(e*dQ`L^LTW9bESBfaq8aXC&b-GTT^C(q+V@RTT~6J83-<<aZ`Lj~`zkMs`YRi{llwC9wEgr%|Ot|Z)P4M1%PY(wa1nzsYZMOcy|;`_sdxX{;@Dt^dsVBT|jR(Ll1*U-l1J8HF2HhsXw%kg#`d4mmiITR=VfXz#=Hd|z_7OhE;xyG<%%w2Dzs06DwYoV2hG;@G*jm|>y1Z&(JImG}!Ob!R3Q)qai913hdu7rTuo79a?q3da`Mld0Y(DD^LbvC-;k-#KU)atkofsdF&<8$9bJj^{d#PHQIO~O-^eeFvAFA}vyA9=l@O5T?`l!X|twj-@Y3TI6<I@MZ^bPvS&Kh^(1{#X8gU-K?BHolhV%BB#m2~lY3=&SJHPUNEETYG&-?e4v~^9DxWJb)opwKf{A1-vbQ#DkK)BaWz5LXAbQlGWWeYXr^~t7QzJDN++uC%X@5?++9E0#!J|GRg?AoK{9pHU5;5jEj9jO;=8kd(Q_s#YRc=l$(}G40zB6h+$@E43GIwK#e!O+<}|>$H@7C@9k4)uA>I4b*T$Exdz7P<_zspq5<*Wgy8VhGvo0c53Pey09iD!NbnL)RrH98gfi`gYTK{nf5s_(>oDsCDEIN8C(QO@@Lhg@cIj5zf9|{;k#Yj~_T^|cTcWxtaGFuae;~g-0T7vnV~eSl0@9Umzfj=}Yq<sdgFLzDIQK=B4)At<KO9ise*p_KY$av4Gh>EcY9L#{R#6v0!z@#WiU$S5m6$2t5-_w4UEHUgkDG~cLRe8tlR7b0c4+mhMVWi%_sib@0D`!WGP+6s@)co;K^&uS`zP>t9$5|LlZ{64hjg~x9PB^Es;HvT>)#Qn#tOdvJ9pV={23sh1>7*==IWgz6F;fV&ch)j75?9ly6jUU_p0T*l%Q%Y^*^FaI|MZxHcRR-k;IM1q#kF}ZFEbE+o>Ilk&6&_ua8cs^_b~ncewGdJkyGyCZs{D@5oi^zG3$w!fkIoqlPP9nQ4)0U>CaeDBPfGDdJu#)vgSLhSH{g2ui@G#f^w^KWPg&4?qP~z>pdKMT@vmaKc=*Fn&Q%&X<U;|5Ootgz>RE$dwk0fBYE@JB4~#cES+>o1>}$haq9HKG`|#+y@pkxR?r3W&%W|(Bz*%)1G(+X1PQL2rZ^X0Q)L1X0R<G?7D#SnhO6Kc=4vHjMR6^XA&f!e%PX@e&x<%R|b_d4T)~r1nGA+Gy@Iqw9Oz5a`?z`sPF0zAdmpY({*n1jC{qNQ(3l@O=)=-@zhil){!AXA(7hqWk0C<O@19;qPto4`@I^n*egA<e#7y|aFm^mA-$wg^^-)gB0Ur^us}dn)Z?}}#xJxHmKLl#X9OUtD>GP-b4{!_OJVNj3RmQCxKsU3AR?XdNHIxLK%@YyaChr%PT6TW2P~WXkAmC3O3vmslJ%8TFX&plZ9+KpGO9dwybi6M?ze3=O)S@VctV8HvrmJxnLdJopRjD%l3knV8a{VI#K%iwZsCf1XHLdp>OM))QuCMp&UrL|kXwn)P33UVg-{JG9~(3ZzU1bo(SA9~E((i}CsQxddh^61wKUm@77G*?xU2rV=Pg$^VV&NK`iGBTL?V}M7j?IKzOM7|7H9pYxQx8-Tgx)gE$SkNQpbIGDVp9Q{SiOM?t*lz3S9z`goqm2*tiEhl=}pl8}~}JWG+EszZmt_v0W-YC?8LWetMDHj7;`reUiSaM+C920~BF@o)7dNy^W%)s<S+IHQCz%v}jb*I4wd8u<zOeg3Ho`#m6x?U?JjRu(niXMUfff6hZ(Mb0b7<qnf|k8UwJ=1u#VHpqn{We@vGlFddc2Emwo&u0$>gj;~X|dC-k`n%Em0NdQrXfE>4a_No#cskC+6#R#z?itL=3bc^Ci2O+Iro>=6J3HoP`MazH%xNJSv0*yq3o&YfoX72V&VypwI9u{6_cC&q8h(O1pe!^^z8q0n1;n<%y*t(SafgIbm(Wwj^4?pts_D=y!jqX01C33Bs`|6o=aY0g7L%Vbv71kG&S5Y|_<+&l)tN_*L=hQ+6pHu@PL?K(Y06*5>Uo54vbiO2Ux1o@Bf;yLp@a!-T@Ro2+=<ERyq<MtK3cI%>?NX62)NM5W^G&Kl$sB=w`|b$0$eHv!wVND*93yV=xnqTncjFxtf&^MHcxi0X5*BWBr-H9};jMg*K55*a!%qV>h*}7BHim)q`(X_+N8n@~lhqB_N;-jDZZetyzXH0-7}kD1%ug4NO1#L3!&<;UR2*r-JyDW}qG+SiEJn(pV|vg+=ToV_Q5OIJfqRX?wF0~iCY;2A#q6yTogC{L&OaR*Z^{e67`ejNO1|Iaq4R<cyWHB5VBPB&vEY{gwD1rPB_$-ma7askl1Bz{IdxQ&dos!$a9(DLq4Kqk>^-4Dkds;ap20}{PfbVx&U{cD!e@h*U-bX<6pe$y>-l!?nW=(1zS~Y!2-O!WlABoy4;C~6SBH#r(cfZop2dc-K7W<nd154eTW9TaFJY=)j~zO4^0p!y=lyN%Bl9V8!FM;(R~W4<P7o54<Jz-o;t)vlS=kVrOY`X!V%x=o7ffW}O!z7`)<f?bG^{y07sF#$zlr>}+)~Tz6=%6b#Y;4`hgtARtU{xFA@+bd4z{Gtndh1wuc3uPa8KmUvd!V|k~`twf8tE;E8%R7aA7d~JWpuW#Mu&k*h3MGaK02HdE>as>pA{n<g)UfYwY;xV0uUkSV39j!A~^$)zuXRIPSck0CMFKQnB%%ag|>_Si<rt&1sf%YB9u!v|!$)d}m@LD@zw(<Z^#W?#$|GGjZ@*?rT)Yn!-veOU8xADt|%E8rm&ot+EEGL}N^)(#s%G-dXLpSGoa;0FMM%|9Bt7&8_D{?vy-y@;Pw=T)-FL+to=dsKaH6y&({-s}xdK8Izb&n#<YV&>P^seY-*~;-Y50rTz>x7tK}6@e?2g>D{~p)u~y63F9XmYw-s0@H<6*bxjhB`FtH+W&AQ>LNy#xAkl>ag*EwIqKqB=47Qa?+Hm~t>3oZhS?%wF@v~B-JJNlXkjw>AX_fQBD=L6F!!IX1mX2Pi$`hUi@FzWgPb4z%dYr9bn9<LL$CzbNozFtbeW>1H$P9Sr-I~d;0R@j?3`nY-YWjqlOnYk2ts)<4*rXG`_-rjBj1royRV!36=1p~71?+_@^{1M3W-q}3!_Q#yUB6u<Q0nydNShp_a(S;61)on*L+`(6X7NoQQ?y?%60*&4*J$<7$mNaQtrF;2#dhpj@ed=edOZ0|ql0(Za)w0+-{@x=X~ZRg``Rm2b+9T>1htl8sVcnP;+V?O!j8zPZ7zoOQe08y`wX<wkvu3k^GO@ZG6IbC%_=4fh3!TsKe#B&<}D5G$+&td6b>OyZ3r(kA(?!0PBmO#_;B&Vrf@~$rGuTo46ZUsbsrvMhzdu;G4uXNZ#PJI{wTKzNGy076VDq$l3+A<;yxseQhA<$!I>l8vuY*BRVg>j&=cjs{cIGWRgE5Co1y+b_Gd@fv3{-Sz~c>sY-8Ex=b$bDg#~@eo~r*-uNXzjOWZTr88e1Iw5%fvPB%f@3xx#hnJLi!3*$HwQYjjP!x3EzoXhQ#dk{)PxChas-)oD-=-}e<b5;G}#yC+VoTt9eufT%2DDDPTuBzvZ_|h9&e}Ewf%982@+sU=v1f!J{13F^n_nit355#!xwM&2qkgvly;)k<t0}O0Fpgz|JEt6lT=OLNKc_jqOvCd9U)bJ!)1vnSia`1+`7;H)wZ9d2h--F9xR6<@rSs!d>=vl;=Z0}%J*hc{=3*q`x3IFTZ`-n|bGfQ%AT)JnNnP{Bf89@jHNJLinz@``^5<1enn=~r%3(snMNEA<!v=V4)f#_gk&dR&>5M)&38+k)NxIE<%?}Cc^Mry;YJ$r?`Qw4e;IqE*62-yFIz3~->Ze_4<3abF4lf0k*eR_9jls5O0Q8P3z_?JpyB>n*ZSvA%mgzgk(#4r1W=fe^3RSq@v)V3tNW(8hKFbi`V;f&q6qeglu+a(H~+}0SdQ~+*jclf7dm;l{jk-~6`x}ghtI;n+-dy%MSrzFZ3{%2~>HzERN+b+)q@vn~PJ~osdQs7FAGo6WB-&krDWGPlelh(eUBz8FFOB0({6QpRKZNMU{Ek#sQ35iZCf}T8H&~#Qe0C^b2XFBt(ccm>#>7uDhBAu}A*5Ijoz|A`M<Vfu53Arn(KcBkd)tp0b$iYyZ-cAVx1g!Y`uz}?{1`Q*l2~UYzc%HASKqOF~`pDZ-L3z4)x=ZAl;%SH$7k<RUJ_|r(KIiwJ0E4{YF(16bLw{iVZz15;zfGO7XHc5K!IVQS`yjpU5Ss1q1}{K#Lc%kwi*P32;HU=<azghUz;Y{cPEMOwvzU)Vu0StPJS27id2hS442qI#B>-h(Y4l5lkl=Ld&dH8m(+fd~AQ+p>;T4!DjqB0jArYUS2JiN|Bd96SafEAij3VM^+Da5e1$xyTt2>-3Yz(J@YN2@dS}59v3jGR|`PXmoAFYlp)TP@NdiQRj!BK2l^cK2BX>4EG`y~r}ivQmghyDOqOmbQ{$9#^jFA99UD<TtKs)E5y8qq1&ei4wWyyyfX1)7&m#z_c^QkMNUkLQBVI=29Ii7gU=Hku+Zq;(&hV^9R<7=?iaUic$@bVSrJX-7o^n>rq9tiAcYv@Y^D=pQLGl!JSc$xru1QX7X*fH94Ct_2(r4yjnYLh&cE!0sl57W_91Goeqa;xh_cJ(LLO(usnzYt-lp0wrAchq{8wE@;sLBb|K{PW)zDTBR&-?ZCVYUFM2tVTK+ti^@TjrPx~8bsN5&8!WuTqM67ku3nRwEmBpGBS`ODEpo6}PaIcLU**<262iCfV)1cOj0}UYM9pwlLaqmVe&L9#Xin@C#s_h2R0Rd+MrSeN1XIx~*y{h~^qk#|0yr@U>CnK8o1o59dm;F}yK4m<n}BaQ(s4&Wvf2f8i`r^YvcoQ@!1Wsg`e4oiiZf8(&E(=077F*aA8NUqNAfAjX|rvf<**lueY>v_RnF<fm%o5IT04%D@VS71qLn%R>EcDo3B}b5Mkb3Z|Bd@+A|je_94*4cjj%l_))p6JeKk7w$F_GGOCq6I+KLBNSs^!X4z!%iRX$}Ylu#-X;;fz$IEUw77svB$X~m)*_$xjpN3-_kgn+wEC}O-jG}7pCnauwRf~t-NBhFj_mi=!Te`vzw`qafeFq7Lkh{^E{(X+{XP)6;g5lv!~Ucfnk9jQuT%r?)Qko<?v9==5(A4erI7-}hRBE4H>C`1AWx}ps+K9w$?yPG~}<Z0GOEQ-Q`A=;ZZ8;K8v1RnObP_I<E3D;RFuF))&yM>H#L(_j1ziz-hosBhjOsw`rPai~QmumyTqaWyIvg~B){vZo6xzCLcd`Kp%5@r*LJjub94*Px|I6F~|jk@d6q%)pPp8{X`960&zCWGP85IMdNbAAOV>&F-yM6Y=qqOouKcqF3rjvKK)!UF|Oj;~}Lfd7;CGe@#+VdH1JzneuRsNrz-4f5|o(d5=ApQ!`}Lm=-KfK!|R&R88;htFMwsoW%TQJkvliHu6av(*(SRz#tH2&j2iz%F5HBaMSX2>Y8y`gikIvq_%yO=WEgcF-bR4v~Fp=ZK1oJ)eH8mGj}S(pr%=uz)kbYPUccQ($A0mLVA!Sr9(jcR-emqtAegu<R-KcU7-l_JRG~BS+&$SU0w$ECaSgQQkhNd9+&cvqiP?wh?S8W3sjZkk9LdP2)Z6)F>IHiiNAHh>5AKMyJ0$T)M7;nhDglUavby3~wQYZud#pQl?{E*u6Prn)G9i-4(pDZ2xxn-m@<UYa%df)FsB(L;I-^A*4`RI(b*O{WW=1=(c(m?J1EKcgZssbn_d}vj}(bksiU*(US@Q%;)ZpS8S@^RG-CnWp0_ie7wCr=nsy0zTM?W_$ZR}gSNr9F0Sea_UanxXMt!R7S3NF@7#r>`8Pz9;1~?OPVulQVrEz&j+CUBBzr*V#`a8GPbJ&E7)T&M0@H9uRrffl(1HmLJ}329M+2;}a;a_H)OKdT`~AZ6F^9!{Y)+ck;!a;HmuDocl!O<!7FGNnC7=r_C5$}#p!_2U4T|QHUz|<o4UfixUJ12rPhNrDZ94Cb5!1MoGvm6Ux^~9+$aBKOwl>{uIh%M4WJ$~aLZLRaoF{w;(3nhuROUjTYA2a=J@Fr%dX&;I@lsH8r!Ybbn4d7kt#{C)K?jW-4wGc}0PQ7Yv1m(#8{3!cvP8`t>(L{a{_XU;FCq;Okofs@bSWCo<N~#VX<?drIxUFZ>V`kboi9~WOp1P=A2S$xHZ!mEM5&ALExL0FYnSE1OUcWMYF3uh_BXd+{L2P_q*{1HLzo9QR3@u5d#z<nX{e-*V8k#E_964RL1fa)FCj-CI|o>QbiU$WImVAdspsp~@9yTN8vWg*c(C5@RV_xJMC5j&u#Z-WG=RRak!Xm#k1uqMwbK!UgMd2cLre;cD8nbl?>s`U6LkBq*+n)R3Dx?0L=HG{{trvsfs>w^k@K)Z#{LT~4_;Ld`B}LP&9r02ANaF|);UWq628E<KnINh2-PMsz1N~bkYlcvoL=MBH-%=z>XxJ5UioEm1JkO9u6R)Uy@<`EdlL!S@G!wbcTzbA`I_G%VYP7Ng0IRG^=VU#r=5hN9QaH9FN8la3K|w?CtOQRx9Zt_>qaYqXA1*{63+3^lqKdJ1Dd<QS+;R||LQOihq>s&BLe!;UXliiwAL?Uk#Temkzqdu24-%KJtvb6+8(KvK*w^7tnC!$K`x+Z(GZz<<H5N#-gn;C(SwsVtwpKQ+au|%CguX-hyL&gr58H0^)#E=S3|EHRsjIz`6*8Y4bIh-^2bCU&dVw?0`J@sWfGml+NaM5jBZO=GnHp`-E;R^E4Sff)sz=@Nn#_F$(y`<k?*#R&;_f6eBd0VfqO|cfr9B(l0?Fba;|M@wJ|GEbxRrj^?(0}tWpC(&ilDCANHu57@^QiYjya4wDv6ksa7n3rSX--Rm7}4Un7Fcj2UsLo2aj2%Jb<HlZYZwA8GpGVa<6T96O;>A3JhP_J+<5z`G)TlXHbQ6bP?!`vxi5`ew8xU0&1~pU&Qa#C)S@AeT+?Pen>vl3a6HPyKD(RDJ+&MsTdBhE%Q|DSSe1J^gJ#6C;|@Ia454)v^n$A0FGlJs2}OXAmj-22Sa?Lc;JGr1HK+3Shk$@c!dCen5E$7moVmhq<70;F9r+zxget|NEGB04%05q4l@wlcu%S=I#bTIya-^c`bi9<qTO~Q5<x$aZfdJ9X(HRA}9g~KE83izhfCNH_5b5m<VSjBwfiS*;?2KF7~cJyR{g$!Sxhwhz13{p}ZWU`AW3$fzrzV3o-3>v?U=6BUjs5Z$jrD2*3N`AsAl;52`+9;N(3Lt^yADD-sJb>J<c6f8WV;|Gemwc$23$7-a0ksNlB=YGtv1#S4$0Uh%g}W;8cd?RJ$m`_n|2Wb>Z~rh+uE!rC>l>-g^+=LBp4Cw7n8cdD5TB52+L($1@k3M2uJcM$fp&1!+SF-H}G{9GLVJmx|K9@}$DC)dBv5|4RRe$PC3yh;h(UJ%9x5etuMzdEh{qQz`{<1c|b1vM(p;P*);H0wjh0+spv&m><d^H2adZAY7bdmwBLJO$qb%{<wkQKV9U)M_)&Dul+jjV=BMV>rGFr>ConeJ33wg(R@_)x}|VAbghLa)U_5I?8o#wmF7cYU#y0=qi+usiIZ)AHc0rQzc#j>|ZQ0guKL$?(-md{kXB%a<UkLslp-jAmWKBj0xH0Z0P3Tu5%7O&tUu%4v%ua?F6s!Kzj0q=rszW^GIFeFQ`k+;u8sD7QFp(_%4ZN7}EwtGIujtMd&{r3(=-s`3(SS!(J}{`UvnCtM?b4!coS#t?V8z^%icVT!99V9dp<Qj#SCdTt4vWvLn=;8q|G%U7-4xV0di2+&|b5Od?iM5`IPt43Wv*$+KUQb!_>EBhkf+0ZjbE*7RkRN_3hhkdVQe-5Ulok(R#w68vtoKdW8gyZZYg1eo6aG{k1wHQ&nHDOScgb3Mf7?oyZ&8R<uW2Q_K2bq*U$W#nJ%uwswyWIxm$fT7RQM1d2}hi1J%mK5NiuTy}t^K_m{nmwLrS-${W9*|>#j@*yr_rszcvoBU;RQs&qQ;~}e@i=E;-=y@4C@kePq68PD@<+R|xYLs@JW}vD)epu_hC87qG{&o-gNc)P0q#VTFvcT>uzi>Zq@%B2269PsdI+Cdq!fyIy=tFnmwwJxoY?`aGP5XKY<eAi%t|c^`xhhVTj2+!y#DcfEnToa=FzHpKGxrYcFRV6n^K#~x^~cfLR)5THtkYJ<;!v~^C5RmMaYAdVNf;)M=V@}8)SstkE@@(d#({yY()(2dx6%)`f80|hw_g03wSJ;>LV0`p$sK|^Yb4-k0|~7Jd;bzcVWZ@btvhC>c_`+<)wVxba}H)=+p5NrOj@&Ie--piZJ#wA0O~aZ=U15MsZbfk^Fd&UvP+Wi788{Qs?2WkGfY{=lza@7MS$GO_qDopyK~Rx)J%7C0HP<WA_lvaClM|0lu<mztx<LcbTEl6SSKC=$FTI^}9Cnxg+k@uadmkFRx-KRdY-kw<b0c>4PV%Y!O5ycw}U^Kk_5WEnDx{=Ow1kpFtb~eD-8*oHfhcfz-bYH#Q|`vx+@IL)?WBSDx$p<5SHLk0`eWNJDiEbbs=|VqPF(n7|$*!lu$Vq(!%sjJo3+vr6Sb3NB{!;)60&k`oVt7tWS2U4c{0RAKPsR6yed8)4l6G$28&iXqukD*oEiGC1$w0*9<sf~G)e+lD1Brc<n4#x>ulqDWPL`a^4Bs;9J`Bve^c3i8+zc)sEntYLH@?1X`iZ{72ayOj;3`h6Yw6%6#R^M@m;8Q9X}(`5r>#P?>%^h{=Eun@z5C3N){9{nT`BBm#0P|aBdSpb)2X`B{!kBDv36^BiO3CH$0tQk9qk-gZ{kMgT_gO1Q%;`akPu>QEy><gu@ourg<$GI@}L@PH`=vbw+v;L+lL3}mW-FOL@+$uIn;}vt8f{ftrB9%2N`qKdZ6q_AFV$$Rv%;2iXmi`g0Pr;NkT@o2mTBO5?F-+;!%IIpMn)e(-Ol@UAU-ys$A}_$SH1VH#G~s^ax8`8q4F88_gU(V%@eYamClm}r_7rx8kN#!*yVBhE$XBKlE|qI&MS!oc83dhhXRQg$@L~iZ3;r1N)xSwFYR!^EYl8RL#KbL&3-w!ZS`#L$Ff<13H<7PZeBvaki0#-!-LBpn!zIbOcCZBN15><<#j9a@xf9d!^q5bPfgXG<uB+E6mT?v*9;VID^1k3g_P}ymh^ZQSR9Vu)Pp4U+&@qDHnbc}CyK|{Oly5k07V5oo7y}(4ap35^P#9^qmcdk6BGT~o<p5*(7G^ieE#&KV?qI)b$g2VqNBs%L0w(FmaYzQK3;vNo1w?8V3W5#Y)3(`9<|tJy3Ro{PL|<C9H9yxjudxcgt85k5ICgtY`ZgNg$b+|-rExJEYeLKXn8a`fXQPAWPlp%RSVswS_x}fj+?e6r#f0t!q_q8YuFDj_;)?-c8e{gV?#pnR-eVHRN~vZdanS2<I6g_b^&{KafK$f!N|N4LO6D+M!C@x&|F<CUoDOb|N+ex$1@yL9x`JnY8?^1ajmvKkA1zT^&J$6)1jN0K;g=nqtzFxr&-?0)<|u^n`P*9~UHn5!>|l`}7Ao<N5UxzPHgs+O-~>Lq)9MgNFIjF?HDKMco@0CecGrBPDnlT+ucIj2)%jbC-gM>wPK%x#2WI(~O>K+jmn%xPsb64Bx*}hsgUd<eA_L0X*mXTWxfuB+Br^9B23qoCpvn4R9!*xly4)hd*um||eam)Z_2<=Al`yH67@r7CUt<qm1&HiFLXO2<m}$W}lU0~M!6$?HPSzhwgt@6Jvx0Ug$B*5#@6-T-E}vqRoWY2PqjY7PbELO6aGKy($NgM#5`nnhbZ~R>jj^!3an#kPqD?L@wNY@n!MP>#2y!*<j=%^4db%sQ$KZAM#<66PZ0`ZBSa>Nc){T;ah;xQi?ST-pki`;rw|`{%3wm~t+9&|l)^9udcfQt7VB%vDwc}3lxd1fd%U3)}ZZsbB*dMm9>mQA8#%z5NAl7k=BQQ}X<Ty#Jsg1^F|HEaX-EFa-w~{dBzG324nR$u^O9(~nM<B!el1wBH{~z2p_n$e^`Z3|E)B&>oFr5UJi>F>?mpGif*r3|qyj!>?ayBrMBi_9Pza?ejGOZz)RNux`_D2)LYNvFH(S-!$UWiw->d`R7K`zJl7}0#diX^8<F}z!wrJ4B=ndV0L;S=s3x=1*tcf*fR_Ti==#)_f|%eZKqor^2_5D0b=Vnxa=&NX|CJ@SI1xb=gDECsHv{DCQDE$vesagntD|J%Oc&Fx*WA-a-Kn+SJDVzhK%<P^Z2E;G@9C7GS4)7A_?5APHJ<~N6|e;*nw>CfM>N;aY;Q%P{lK^KzLgfqtmpveE>U@go<a9S#7CG?q7cuNMKSBbSmA+2$z$ZEm6n}^Ip8G3dK3Z<B^{~LjTZ<msX#$)~oct*&gvUdmlJbwRhJ_kE(z%pdL+^~Q@i9H%rMQ&%O<kor+`8W-$5Rh1Qm8Lh*_+?oZfr716g0Zn`XJT#jr&l_O@-~T-CWC`>>c&-3F<<)^#VzC4vNJwA5;h7!pW_L>w*_v=8#osMm%E4Q>25>3F$tIh=ucsl?_2F~pk>@h991FGxm-%4JsF*eLNL+9fl-3c^aqrO|7h>epn)NSOk)2Q={c|z3k@RY%K{&1I26N&9NgUH5}IqRaT-}rA|3pL4dT;fp2OXu%T%)&xY%$E0Fj~=*#}1b&vN;+eH|YC1~ppZgCm$}<`d+F_;s^mZj)N7<N}L4!u4Woe4nor$9xO7M^VOZ%>GQygL3mS;2(MoFM%U`J)X1@!u-HFuz`CbVi#?|WjyusAqG$ovGT%kIWNej>qg?L05Hf|p!+Y(*_7eSXXjLp9qk1@Zp&VTPQ$>4ve{h_JqzXMG<p{yC1aM=bYFVAFvyJ{D}?M%2Otc+jMozb9!s1vf!dQ{q%GMmek#RN@Z6!33(JKc7ldQa2+2{H6D89s?tR(0)iEDg#Oq$Xh}wrV127|Ca=Ra5@xN)V0W?@n&zfr0^l6Yl_cfUQm2yw%gmigIF6!c<OR=50$vSh^z#p}b1J4aYB^D+=9-hotS&AS8@w>RC9|y2tgLza`TBG)ysAZKi<!jA_R@-L8(U8Qdcv1GSPMJN!|5M+`%;qq80{R2%uj%=iWA~UoOJ1avlapNy<ZPmXDL{}Lgu?_KSD{Z`N=eDf`2yP<7uf`nSJ)omgIAMBNwWLL*&<KQT<0aq_9RMjWYz1l&B>z;1xkPmhIL%5VjKVZ;yjBPe|?lenKZK%SxX>0&w9EF<p&3b)~}e42vuxV7#w`f`Tq^6BtHa6gg}ygq3AJtoFGa>4s6XvE-0R`+JFgacK<Dlz&UiB4dV889loyY11`R;s4(6f;x@nun_ZO_BI-&NKDBcb8Ooi8Q)A;P?_;_sVs9MqPG&tBzzv-xLljkX4X^ScZbNVM8F`Bw4!-K=8L2;H17L}@Y19s;_i(r!AX;~0Hi;7{fYVZaAOVAXHXOrL`fInmTXyW9-Xm-9&C++$R~DDT!v>|`9Z~(RksNGCVlb5)R_gqM9)GGu89Jnh%FTzg=05+L`#iR3)>;*1J_7_y_b5<jC+`xnjjy!6kxc7Nv1j9ouZw2Zx>nlO99nKxB^HiNzkcfiS0g<u$l4kT=O-vju5DOY98TCWJHST;ugkq|kSJ*n1mT=OM^N_($qy~CmL)SgtiuS<(41g$K+a*@oq6mwaD{bj)#(SM?Xmf>l)}GBs#R#jXPDS+9-08qtiqAY3-eJnPgP%$xOnp}B*BZx<LFH(Fx>KrhosjTB&T7$_(5th9>Y*+Xts{plqvvyk&FR&!XYTMOn7N!P(3GWUaokMwx8O;Xv;u72LxIE05pi|*~Cpw&ybRJzuNd7WoRB_6>Hl2hfFgD&+mB>AqbJ|Mx9d|H_Drs&qh>yWW9Wh?4QWa2Ed`b{YfG(1wr+5Bg`EiN2gQg${xEz@yc3h$my_X63+$^8P6C|E(m6WOF#4R(Ul^5*A;v_wJfcgDM3siOk8wEm4^@F69B8h{<dE(s_82G|GNr`Sl+A+*)*k%_mws_q+<W;^X<69;xaa^=U+?sk2uNWIXxR$%V-#EH{LG&{VM8pgxPV}=)tMTA%lpqklOt&E5K7TZvf{(Y<?lh1ZN&%?segf2DZK(LAyxz#$4-`!Rtw549b=NLZwl*b>f_ZuCYzWIhBT;fO(#sJI{2eSA1ZS-)@GhSEC}0GXsUM_KA|_1td04jI9%f(%Kte6L5NRtahW7`-Ji9z*U{Ra7>xHm<;i_C!G+E8mI7jy(7q6pq}@uJNTdFM5S`D%Xc_>hwXLE@Miv@QiH$hWe=o5cU#dvQ3bakVfi0WYtF_}k0Lmo(Mamiw6V=06n)RA9|ori#UXWAup`+VMIrsVlf3dJFAOZ`&RT+j%HfpxvK~&<btyEW6jRU?eW@MjFWcoMo(20?YEF7Q9~8})Lu8&T=t#9Rp6R)&4&S}Wm1LzKliS@Ox-GURSQkTAYRG=GX^L9`#Rnj-omcz7j>xufGnx!1N1cKi=?HOl|4a>OsN3Euk$?%X!e4yJ?B~mYs@2VW^Jzwq$G?m5ZIUsQz&xtPU44@S@lXo-fk#+EfYfDZ-5)R0^k@QSP)%w>lNKpaF+D-rBhhkltkMWVgSG8H3a<+iL)P@O@&zViM~9e?Xu$D_V!vL-Os70PnyNRi#u^_EuR$p7y;)&LfO)XEDJ@N&Wk{?tMD{Z65ZW3N`4cuF0(CeTZCnS4yP>XVlclS&i6P<s<TgyGz#u5k<=TypR4`$Q+%VI>U%JF*8YE%e9cTZX>~&QlFTE)R!$)ybx~h=&C2|UbUJZpn%#B_yzPUW*&U7&}Ukb+aDIX;wPc-8Z-6AhCV6w+Fr~L%%;7(VQn@&e(=m4GpdT4g!DPlsEg(j@ZZKauTnoNM)R%t-M+|{X}lw2|D_2J(!F3|!<23wcIZEky;qdq5wR6;<PlVJ%4dVWA2V@4u~6?g53Q>A&j1`f`@kC92&v~~W$B3=7_M?hk=`FjTgEw{SW-ni6(rGUcB_{C+h-dkS))_Z}{d-AVb6R!#Qb*!!-=8Cv?fKvHuI@I#4f$rCOA(lh&5M(D^a*#3gGBapC^n~$`;F~8NP(bCX3zF`AL1dXV&9$tasbba@y-}9Ry6VZhtat^#Ni@y4tc>P<4CyZ5<tuB7WxcG9Ls(bG?GN~r=)&+e5G(pPK!?2NvQo)792RE&v6J_PS&Z2wH49y^vZaSK>CHxU#7|B!llj6IRWuz$IFe_pF2EkQdyhat4&!$NA%MV0$e!<6^CBi4t#9hi;Kf;(67<ka7FSNgnbkz%Q~oniO85Ym+9~^nCe{rqvPP}>T}Vh3Bgv_0bAM=JZ(ntatuZdg3W%)~<|MvTgn#G!kGj>_e2m64N73s`AIe36DAS=bWYS#VMuvj_1-Gp*pha0bOrfC4`}<{Ipj`LlA^*9YLIzf=Z>X}81H(ii-a<4D&#6I+JD&%$6PyD0#n50bNMzYw^GoyOXVX~~<TX%oz2q-pqQ%<_mPORuiaGsxaEB$2v@9n;(K@!-!=3W!qC14?yMUwYpb#T}^FE3U5OdhBJVA$N=4`K#Q_ar@PBg){K-`Reu0`Vt?!6P|`#s&|RMyyW9?MFDlg8F?%H}}lua=zK3>UhZ>9?n91_xc0bFT1E`%CdHWx`mYhnOkEi?urg!i%^31cEi(Xp$^e?3Jslsd=jrLCh6fy1p3l{>q?iRzp|h(mU->1^|tR0UL+z8hw}VY(Z$VIa;nUbnoopI5l8lIoH*F-;}2xeytyX-uCK{lBN{bmvCx4ku21bU=uZ%QhHR(SvbV&Y3RItJn_2J&d{$6H>unwqPjv1Vi|1u1+qAw+YK&`lK)x*?mTb{@IM!?lCfi18DQ=<TT=oGl()#Pq~2f&7d`J8Mpt8GuBO*PETp@YZ)Ge`6r~#%kaKF?f1CW37<%EVsw=;|kXTn&al^fo1d^;4bLadrH>q0PncTMlGV<*snYHqv@nH*~uH-X%rPV3QR@|EGwtj7;E6Sb#@%y`bZ$5yrsaUd(?Bl=Gq&l5_0!ki&?aaa<&n5+_3Gi>yL{o$&8wbesKxhuoGQ9R50LxNe3Dt3^-+4lk0?4nJ?#&_D*pmqOm&&ESqdkPOYj*T{Xg&`SIi&P8MoTFl?p0E-bB1bl<&7VX0=G9{71zxT4W{<<riHdx9aJp{dd1WtqI}HpZh#oN4yUO~8HOf_{aEt~W>ph#=V+;p5cD=?lS}7lEcCpESLRc|i19??>M)BqDdU9|ccrqga7QPeAAKulbztt|+nEDiR7m`>fmQM)b_Mgl>)9F)(+j;+>VUC8=)F(dZxATAB(|~jE<q{;id97fF3eJx1U(&XG4|5nHO@2fVkqnR$Vl*d(qzHaRCKe?^IydG6e0m4zT;KjK->`P+&e%b!G${-I8JM8v3gZ8sDezk1=Q%eU<!Q%57g!L)BitRYr=a_8m&+aBX(O~+n6`#X{toN&3|bT3{lL<GJ8t_6g*d<qlkNRcO1X4AodV(dtrHDlyHDaK*3tk8JV3O#MVVhTAJHM=k+9&h<24`ru%KbFIq!PQ&7Zc38DYFfMJEkdswH<q2&y{n1jk~vBTNR(Q+NUOFhoFkRaSR-&c#8A8*iE9MRb{S~(F+*`$3N!KVNZlLiF>9O*49Dv4xvwM0gq+seHYJK!BtuxQ7b`Mk&9f+ZQt%WsNu0u*~G-~80r+t$Cqn3R~~Gi09CGu8TqwS=x&O=!rutyF;z2{t0QA(DYfXeGw+Yh#&wn=&VuTTnOKb(pz$Gl>(3T?sP+l2KE9#3ST@>R{28qIEuqX?9rTDnmFc%Ug*8CXfEwutA|vZrMK}Bdocx5XnrXfjlv}>_^ZbP7AnMPP`*FiJD5(H-cWl(*3-;`V~DiJW6$?U2JFL1<%ColqxX@_qcp5)iV;l=X)z4+Jt5Y`X#iHUx#E}z9X4KTPn#Jb#8hb>sC9t!6GPMpI*^aFKw?Yo`Vao51Q3nYCZO48g$uSbs}=xgk&hN(r<PS?E@hgO`<&}O$XtHZ$Mua<V)KQf~$Jh1I(rRZYidop~+I`8tp{V@qGRxp`f}|WM&1yfcKMjmaq(&V2&DWdcupqpfI`onJ~{0OTADTaVIe`6(^@tM7HN=uSFnVM8R#yjl{uT0LC<&_*@zoLlqDt4Gb%ymiY5`9e2oux2niGPd3b$V>@HGcJ@dPDwp}<UgdZt!dUmfRE5r}d#G6^!YqKp#K+MbI0)wuKf;!eN2)y2{^m!J%hNx-BU8BSyBpo8zW8i9=B64q^BU5L*uRU)&7~%;RD60vh*k4}y!=eZ6^*U$8`3{rGUzPpoC0B`sJ(~SQ#%^B@$3pjD%WNq-{gEMhK`#3<<k(V!$*^mQxKenFxN8VeZftEd*HTtMbP4&{n~?a^$Y!C2S5VbKVQu9dIoG0G_1^Z7EQOjXMFpz$~ill0Hc#Xb55t8ElbZ`Dyd6!iFTKZPCDhuQhEqK|BQP8NP^P%#%cn@V`Ukv08IcIE_?qP*N^?-+8^4s*BDP*oD-f*{$W2pv3tbpk!(hRna@Jx@y>&{S?nRe(Fg(%1#Bb|Q@O1x1kve#2IJO|z!AArir5;~lE;rNRj!-JNaFwM#EwKmQN1iM+)7fQDMMz`Y_Wwj?g+DnTu)M>*PW^`_nTdi9{@2V5<Y4|ob+A9340{Z?0!ZqGnevu6i;zeeLE)>v9_4Sn&;Vtv~4GJ0&E%f0sC<Rt2BATydGSZAwLS~f7MkQUbz1Rp44Igi%v#x(*0W2+9$t?RfZt?uXb-7jdm$54L~`2=#^)OzY2~-+2;ManE$MdfGI7~!M)I<X#3Szvy#)7632i=))xwCXrS<$q2g>M<#dYcGuBuM=*ll+LY4r0<@DCOYGj$FT^W7k!jZDYuw)MZSlI^vk8<-7c(0lf2lj$x!aYEr|EVMCQE8)#Z&2~r=g3uOtp}V8Qh$=0OT}_%NvEze2dYp?clp0Jxg6;wBhtv}-2WsT0N3)|XmbDwr%6PuLm`P@0A;_1-{C#dbj`e4TV@ED`S&Z#tqFvT@pygy7t^1b)R`I)?yoP`<pPJOb&+qTD77E=iCUIK%X-<qkaE%2{Cuxi1z&@aTr<0I%xZy3Z0iBTtBeun3U+aEu9vq(BkzA#`#i~o?JEvUC|?KohJpYlGcX2pzCMcqtcJhC+C`g3xyo&yAz6hw%REtZr&9Noo_=-01rUQ3)<_%usTr(5)RP;=VI^dYG*%atL&$oA6llh<nprgD(Nz?N-C}WEfT{9JLvNy;shAnh`;9P#r^gTtf4}=BTh};2K8v@Hj&}cixqW@B6uNGhU14BKB@o+s^3oH4A-X`)&2}`zxMw)f5utr|imQI07GiL*SXWB})#oiYFLmMu)UdqLz6+Ycp?L6Z{&^l=J{po--a8ulkQoDsSopLDq_lxi^``%29iIc(kfl6(#6xX46;0b&`oe2>UZe>;nP@!#fwtq7Yc&NCvy)bU7g^+x{{$_;-~nTRaZF$~^ezMPbEWE@VE%x;y(Qa+QPg9b3;Te;Z&C<RE@76YD&!(5k{@%>PtpS*j92UbGatg38=*uPGgrASE$ijdY=q8Qr~-+NK?w42Wxz9b3;snIBQgbwbHtlBR{cmzUp&AWAEpGUGO!R8Y4;}cZvyZGUfnd5_4sH{LFU*JVncQn^k%YkV82Jk6D(*1vyT%+8Yr2QCz&6)e<Wj#Jowh)Px0tvh(UC>VU>dtf?Wc{hR9@Z-qM7Dr{!aVZZl;{J*EAcIMQnyH<0l&h6DCR0v6yBh0`>eVW`BE7^`p^9Jmy4HeBx{?M=b7A)%xJt@!l(nuMQG+#AKrB-4$8=<>)AdLT*#v;hk%OKa2lqAL1D($VI&d2O*?Grcs8ICcYlDJ>AF@UUF#MDY1z8CNmTT(DohBs*4>)aYC`tsagJyVD<Ivm!0x*$$m(2uj!|fm<o?hPfEr%0u;!4~)vhX9P|*m&n2!C_boL%C~ieBrnvL#*|h@bx_jQbTQ39qGM+rX&+SJVxQg4vP&7!B>8POq8r!Y2F3($a(FpF#xZMu;f&+${8k50xFu(ltHH3}^$xmwId0<}fRO1CT5yBjJ4H|wIfz%OqUY$Yv7mcy;1e|GLq3TI&(JI)zJhZ-O8!}l(MSzo<CNaxQo{Z@Xi+~+e%YF)ZP@Bd2T^?9zb;M7zfiKuHOk(xl~PbZoPk3qavYN|6#z!u97o^-fffAau|qJr|M>AJzzxs`<1jN|6d@q^#}K+6=}=1o$w}~j43YuCa9V=yX_KU&i-1odE!*102DR)6f9Uy}WG4B%k(B^w6u1KyjUrUBZmhu!DbGWm(+{oK6}lrA^Ar8Aj^9=Hm!x3_<%9V?wtabcJPbojAkF|S%Nw00S(V@R)#)!KKK>eg>B=Ov)>enl$78|~8KCOcLN4#8LZI}bI^7%eYo-NYt@p5dSlCI#wo?>WTOl>Cs(nb?OF0zOTub1Sbf!~kSf)q^Lb!{$p+~G^?y<*@OxP+$$s)s}+Uda-;NKLaR_7E@w+(jXp+qEE34vvUe+QJwl9JDzt_~k*J;`UHOD3lEBQW-^s!<mj7$4q1xrq8_-Q+|FRL5gm{L2+HeR4WYG*M5`a6h6$fgZ;2O!6h~3!}oX@Q4D+Th=A<HOYB!p83lYfj0UkE;Cn>XRQY;w#LxPBTmO0p=ypK*}DHUEUPV}&cjKcTxgThvh=JDBE<>F4!P_jHKP83ps+};b-UHSX+w9z)I=S=dxahYvWLfXxuo*F;;ww*+QAAq1(T$d)^qQv4tja&njEjL@kTcB@mfr;S5F=E{G)q!JlX^d!-B2D{A5LHwWGH8^EN?XsS2lCLr5PYH8_Y8QvBqMBZv;>6XB|3yG+hBOK>JP8Put`X-Wi)qC8P2H^>cIeuBkK^h%7EC-+T%{k5NRms?!oyI3YLanx#1;JtGln?jxr;4e(+`zG~(HscZzV=DVcFYz_~WEvDC&d|^F=`!%fxaE5{7xU-wu%E4$?+7>}KJ&*C`k?!n-q{08MdqPwn@d}qU$XH_`}b%@cUTO3afemgeeshnZ@;q)B$iz<kc}`;h<Q#%(kp8S`iWQKh$eNs0$GonA^F7WDuC|70-rN=U8P>kv#xMEgn+49^v?%d_GcPLG@I=OL<97lS%6-~l<CY{Qte#*Q$>eZ?<g&cmsF&Vih?nRybaDwG-rxRJGGqR?PUpIuuy4kY28cMw|F)c<WLA!JtDFvNdv#T-I(iQYG7TP2ft!Qw($@ROn8T>5V@vev-01<Tz>2~&ezTqNYUxcajG$2Dw@(5XrrAoGOyDic79#uj*}>-3D%<jR{28VDp1gS)9oFi2=9Gjja{3?L!k>UkE|<Q!7RzYKDhO29dz(%Owe2q0^a*W=I`(XfY3icP6`1m4@-wCI6w0|+a01qDet6p-4Lg_=iT`XAs@kC^zJpGch7rR!8?eHuL<WiHRz6}#zyZ19^OJx;O#uUJJ8CpA!w=hv!=*`Nt=(}yYq)@^JlYVgxv>8^X;7GDN{&!E^bn|?Q*Ikbz~)ve(bZ-^F^M2{Y|A^r%@IgVKKscrWju6*2tb+jN*<J|L7*eW7I=r0udQEE}&Wor6U$t-l+u%Qg4KjQ##d#P(GuLMyD)JCw&D$zu0u5oM}aJ#i&zOPG(W;*IbD&7w9>?wYU4u8!slAcJ^eT|0J&KW>gDW)9lu3)qwJnfe>bS`>wzsy|34Yt-$Ykfn2uhwIW{NSh=AQYJC8gqH6xGmHB#0r&A~X#$Ap(;Fd})QZQuXbe}jznL-?Dfd}qb#dq!bV7tusD+Re+jH;#)wE-{d@!?NZZa2IO5pTphKH!Qyz()M<#}o?kNdY@F2-I57+~e?|f)sLmd@l1QCCvu?jvhUM+=6*3@_T#eUd#1iJ>CX*Js7fTj<zl&^_)xUQPH!R(PSl+MuVr5=oPaOppPSNjIDXZWct_UVOSCo1VD4UJr}IQwt&qSazNV|*GFY%_FclBnuD?TQ(1ngG-%J;<N|E{P$0stdLingKfKbh^)zD(KhxM-Y$mKPzKU?x{tAbo6*u!$Mf6!!kn5RScc(ZkW$z_q4ey~m%jh0sL?&~JE=~2*%~Vu)wMGAL3>{E*c{9NpDBt9^hRQE5ppR6Olb_&SLfU5M{(;BO(e5y--GqG|)dr>rL(Q!w$kDXiroQh~$OEgA2+Kh)Eb_@VZ0ac>PxQJ-fI`D2(BSu;k<syiPtSbb$hL!p&)pXd&aHipP{`MbfFw8-4%`@b>0;s)!+}1l>e&Scg|59Zy~h;c(rvHxrn~nL+LsRey-xfzob=0)X8EG{kIPFVJBiOM%>bDvdp;c3iFpTiaIJwdXI{)W0}t@VI)!a4<|%uRHJ`@zkO|`wwbB!!>2ux=uQe0yIA?r{UhR0!lQo_6PJ^R|jbKsLYCTje18$OeX&i5Z=6a_^eDLG|#ncPTo9g*qMb?CE)K|QstjqxKsW!61M@K#&@fsf-T0-iCC5u>c%<Z@&o_>{#IQ?%Kk?ODOq=B;7sqj|J7FHRdt|YQH$pD%q>vmXczaYK{g0T?dfv3qK{UJ13J(aFSZy`r{dXoJ81ce+t+uWEb3FwD;GXm~s3PeWYU?6L&{4N3?Z-ESGhKg9}Yb|%KpX&j*@Q(B5Rchp|-ymu`J+Tgn?wd5fk;%G<=CXM6#c^tSxUWLZJ(dc0hd)7myc+~nKrW~EC9%Syx(FjqFC=v#_OHVGNKp0F=6^R-?X{VQ_oUZ}%fj7lU<%j_X4`Ula{a7tkg{*iN%XW#tm7@Bk8mkx6XzpQbc0oYT9k^%)7p}9tV!N`LA6i_PUbKL045bd1er@Vbrt(u8<YU|bQUZh7}4fM2(XV+ko>q7-~Z|q;u$bLL{?y$y=u>5s)N2~IR27c3>@y?>3~wCnjNkP6R)N;4=+g2Dd+vy6jro!xAExt@N5}a_f2xPl{`+;lVNylmLVqQ#&2(<DkY6lo5FF&<dTMtnzxFv95-B_lF_rbRxPw>EfSU4aQ^$~0P|cMr1wQ?zHRbG8@4)(ACdjg5D-OrMG?!LOtpSVI4|V}nm=gdI*#3rAnHZ5B6mcz`VKKLOW?IXzHgv1aArqyi>FS>1K{PB@1{t%&oCFZ1j7Os%8T!PAlpY3$s0heqikdvyuE-ZK-zmQUaI;bm<A|&H)v5!p{XO&SmI!Ja~tm6r#r@8pH~t(ktXd<Jx9!kATkl6(HbvG?Erocpi$s;H4TXV86Q?U78u<kkfI0Ey=0YDl2t0g^nP_=hm0>VBF6}(%h{L;g}R0jD>^kF1}CwH+VJ-e+)FOuWOJo_$Rno$BnI@a3UGMcn=?ltXPsZ@YZd+i_;+6DjiAU0$_*7v@BQjc`<vEHvb^FF2-VFqK(;h+SWOkEw@-Ox+{2GuHIDZ;7pFirEEM+O6bS~{64?5JJ^^;!NXxB~Z?9a<Y8c-|<UX?-+@Bh?_%KfFIG7pui&uhRRJB;02Ou2@@46qfCj?+jR#JI_aMk#`8zQpZI|+Dm@fQh8HS6IMuYK31FeSo;1L)vP5K0EyWm;ac=lY@0^m9th<UAif!)XrwYX^MA2CNV4?4NJAsIWm%($~cziWC_@JETk<rQ!drivs`?VCV!vl#=)!o&vW-=go2maw@LwnZYSBA~zO&b*+L_6|6~|uCK`zncy7*+tFB_l;76`ix+F+JS+q{23;>h;7o?94e$_RSV1FKL~Kzsa}c39k-0+Kx~_E^*6*VeXwFsbIrF*HtB+iTDb{txitO&*8R;!)Q!_6S2s6wWVT2d(0@ecL0?ii{isD5%2RxWFRQGeAEO9NC3TFwr)}RN70R(DxF!#GiRIniBX5*Zq+T%9PvC6R5G7pP~j)6J|F3Wx`J-`{*+W{W&PCTJ`Q4x52DNkvSbLt4p*U!!uFXwW&sS08MK)?c11styO6%4pbA|AJI^v0>UY_2p#Rp*sa<!&s{8%l-Q$3fog4}}9yg$tp^wJr*5ZVIJ=q?X<U+jgb3+Ljfw;$AoLg#`?ZZt5@8#sbxpt3TaSIEtx)>E3oJeJkK-?x-<V1*5Od8L+KR+SrndX`K|Qs^(QaX<?*N24=lyjB8ZSbtU;7Hm;Sil&dM0u4sO#F@}XBy0oTd4TC2|Jlu$*Fcz~xiFWSuF2-VR7+ywcQ)gA)q>|ywQHdzl`G&ep#`T-QoJJvcNo*#-IA`GN6N6kLKm<57L>h!Q3}A}z0OBX8(BK5X>wPpQ5@ZptMgl(rf&eI7xDz-K0L6HEhY9~5^EoVmsiUfqfw8QPqq&;JY14+18S#?1SHf5egP|^$K_sDrk#IGd2oHrQ9p9k}+|0l*x3v~cmz{);z#j*J;2@4d(Oj9i83&C*UL*EO$6MKekdSUQt*Rvt93p5*VkDj6M;RYDQDwx>G!<<@Z!jspbhH=e{EUieWXFgxr}7370Es8Bev(%0lVootXK^^v%I5rFosaT#QKc!vb4MMg<KwTBx38qE@KwwdX;Qf$-568)(i-&KH94<@&aHQaQoX1})rYMcY77ets77~uHIaB1)cMM)U{o+JsM6e85&=mLKsN=!-tS$LkJ<FD$|$|Fucc8psIP>?LEM2z03#y6p!m&a3ZOqMx-UHH8TLIV{kMCi537{)@rq2h!xH|VH>rJ0Bfk<|Yi5p5A(LZkXiN(zXn>kM>yYyG?A-Ujs4OziU+dY_wbmX<XDuVczvx)KFp};<1qMBn#LwwR|2G&3O*1#A9n7yQtlGi-TsDm{5@jkd5AH7>Ip>^WML|Eyt4*^$l=a;$^&YFb45r_WpKdzjDy?)kP24`QG)dF+`AC;L-3A6Nkw~h1=|5b3)$U1#?%h_Bw&zwWNTO1bj7j*oUB(PQ)2$v1q&snwZl6f*6d!`SuE%1%`{_Z-l0g8b_k7|ev}h(?T>|*%{b(qrg~2R0p}5kUb8-~YgXmG*<Z0-8eeab3WgZwfsL?d2$Urg<n+e<l3k0S?BDoR_H6x($Q8<`n{Ex&*l0||C84Ht!he)#q<8~@0X2xGNymaa+25w>6(v`&`xeB+l%i{uZA=ZZ?xs(35EK0LV#cy>CS_c2Ai<kX^sX`o@uyA2PQIt*Sj-ZY5&G+*`8X>H8W1;`SXDys?O6l&B`15^@@wt>9Wdv6EVr}@yI~%dlzK0s$pRDlhPl>FND0z1Nj8WESXZ%{<+gT+K@<AdM5+9;;kUH8Bf&VOx5mM`mR^sm9mA*)Q7D6MH^XXSN-vg8nrIkP;lhS`%=kxiTl#)n<Q`-8|?Z3!_%=l2}b0}$u7UE#%n~%QF_@t~K|M@pOq}qo_d=ki$@h$!ORw5nbgN3e6INcw7@41)KRY+t)YUD|zoe%QqqcGYBS}8=nlv4V9Hy<GN{c|t=qtMP7kqr@RA@20a_!=Pfp}x1V%8w85Ige1*7+vfU<brB+_#mVq&_x<LA|a%@`|<(?;vf;;z-2&>rb{tD^_ou)L8hA>neLV{5teCsQ{QQWt9*2N%)D;qa)k9sulBQTF>Z__U2FQQc)gyS9xV#Xf9hb1j;>y|9gO8)ZePn}GhupB&nkrBu+AOaFx&&<P7d8f^FtKrCS)ucTnZ89TE6QtZ>wF4OJmBWimt+{s+=ZF8tE}xA4hZ0k^o)jAOeZ|#ZISU{C=-!QsJ-s@!tHRL`AE(cqJ-$vWfJLj_+bHF6za|>J&9;OZP>S#u;H{>UCi9zy~<+fr$YemjrQBPxQnRYan<ekaRmXH-Mr5ATg1ks09&8Olg4GvT&K)4NuExr|KsavyBNwbuG8z#;B$kjwb9fd?ZA0t})z=39l(K&8ag$f$oS1&%}et*@}>~Kgq2p5^OlP+9Wqw>!Zo|Xs$H*$)ruVBR3TF`?l%Z*mWMtD3n{Nz>Vcyv6*~45B=ea3Zo16YBKHejuyW!{Z-@s$J&Ma+wG-*0(<jUKU$q-c)raVp-)KVv_B_oJ>!h;k4ApBNGd(PdU+Pc3=2cXy|{>$B*1ka1fdC7sQy5xx`+i7Dvd*-6`F9GzrvB<!piRzH^B>Hnp6uSJn8sFhmNJcSK@?k{?91ATgD2V-&1#bZLwWq<#?fB)iEr`yJuTsMJx};=OQk^8H+}v(P%K3ii$=Pskiis_rAj8yL1Y`Y9XWZr*8hEKH`V-!UK8~fj3{QZwXl<gpty8Loi&Gbqgpoq;M%w6ADDRX?1rUTQ|o4JH186wqWz(f;Q-6buaUR&Uj<E54WIDM2**A43DV+QY8?!7P`;JjX0OHfP&W#GvuGYhUR|=KcCN3iEt{0)!pDK)Rp^x&oTE`-A{KOyJ(el?qcIc(s{alT}Tk#i`Wk{T~$e)Yp~jU_p-v`jh<K4PUmpm+(e|lP8xqTzsPW5ZQZ)3Vt&q8dZVc3s+gBt-CT8;RCO4yj8<`DqM7mdRW+|d?;>LivoLn=G&)|3GKs6|+jMK+U8pe30M%lWYz)euj%T|9RSv_AFKb>g+PZxwPdVGfP+4r_rxgQXFd%D@<Z4cb?RjgA)klk$8MZeojOo!hHl7$54`vO<>@ZdfUCc)V0VFjygD7z6b}F8iQi-m_qSc{(8`Ism{2Podkw)VhL{KDHSa7hg;6Onfxc7HCAA?Hj+^2J=@bB(IJP<%Ld9!i|*rNd_?<Etzn$T~8EBqMO0vV=)30I?E1<VmzlS?VTA=T@nu+}+Wbg(c+=*KFlJYyS%b3$YUJ~-jVG%=KnMd$z@){hd!{xtYaXg;BNgf*+v(W@7>>z&!~%VuPMMX`K0KZm@wwC3+l!#=irHX)m+G%ZS=?4kHN4eJ;Mq2>uWS_^SLOw_K3Cykz<KcYG~Rxr-_-zt2rhdOw*l%6DMG(FL1G;e}sI$A}9Qw3M|m|(4h1r#EtYyN5e$VeH?MTCsbr8965l0NFH)-)71Z7|U?^>fRMo_~+0Q*}BMhaGcPhINxg>b(F%L89(;6n#1CZZLEa43*KnoY|T~A)?cp&E1SB3oM{14IrSY1SsIa0vv8PK&T6mKwSwP(c#?77y!VDbS`J)K3~#`^swz(>#P;76^?THeC-qjTI-$OJ~<t_>2-JjiFEV}5{T_xJ|@(PRAGCJF7)@e`UY@3Yi<|*^qYbhD|UXQkSWKPv1wEaivWRzT+;d`1g<ec__T*B>p3woFB+OFz)AxlowffiP9DKpD~pL;qkYqF(DdN}!zF*YeByJLVoy_2h1M4s*7~c9j0`t%s^c_sk8?cKY(g~ADonJfV>2`6ts`6-0!(OhtSD?Y%|oOyL75Oya3-QmO!P+w$L8_a$Qp}|8!K<o0g44^z)(8s(N6JUy}9W2VVj^{d=95g)R~?HbwHij>c6L^*P1=|SEq{yaKM{Bt!oU_(dls>uGXtZ2d(1<EV~jHdra;L?W#bo(y!OM?B6=We1sl-@zNO<i55iXQdN;EjGextQS5swwWr79nGQbq@XVi=V@Aeu@&PiZmBfC4NN}$tp_3Sch2kh937RdMtE47qF&NB;U$i2g{hZQ&8sk^_()~pjId-)_rMs<?LJ1|E5ke>{ec6$^<&TxC&T>qwwov!j@7SeT=aHyY#$_S?jxAfLhC-EVe{^VFf&@4*G2s@C5%Wj)`8=;-sH8Z$sQ~~WNV7ly93B%%#NlW#6iVYb&$J)ZK}t~y4@Jp>m1t0k#vqchh%(F|U_bx}1~W+j6Kq9=U3k*X6mHC%C5v#<*M1pai8fQQe&fkZlH%=3ZRIFL-xcsQq%UPj=U<+I5Zvp&v`+$P|Gdt@(^wgrT~JNNh`m9FU}mF)MZRSp#Y0S*54z0&r@(%uE#5ex2+Z1jA*PJ5VFL-J<icyWvENa9!QOfugh!uP`KQ-)Dh&<~4npG6!$s@jwBo5ClzaZ-V;eL`6JoOz3&|p=8&;8vIyeO`6*7K{0FX)}=%zjf;o1?QQ~CG;B*6RKjk$4f4J-n{`^dex;SHv20w9pZIOVq`q8MQEHIE5_&6(TnDfRg#&VKDOU;6?6Mf{B6^Jjow^>sHj@D$c(OW`tU1M2Fc4ewHb(%>zm97s35Rha4MDxZbM6<T01mbyQ6LAJt!`2m;o$fX5dO#E^)=eFspx$}4oB}5n)((m7i;x^n3K3CR_R}`@Bl=II=vDeXL!FzKSQ>y4#@a~+ZV~s~y`;eN4TCVPh+}%4Q5^VuY=U$nHc<HEe3Xilbt&}Su?U$Pj_@q-NDnT+Xu0+!A&ocB2FhG_#q-c+&V1JK7x}oBb&R&@lhjfV~hjf)Ehjc;p|7zdl;~;0v%pcmDW`c?06H;H|(vhgVPDG+r^;;jQDQ|Pm@s1qLhb5m`gIegFSFfhnjfJl2P&{4=dE9c@wc$5Lk?0bEQc=k|TNGR~a)wE>TW=oBscI#*jOqqt2uboE-C_w=ty=%X?FUxIrFPqk{fpCWHXa0MY+vtQ1$xqzFBsjzMC`wECe^D!Ul!KaRhY~N=elq&w0uUGEgE7+ieVUs;Pe$^hWj<Is?0q8#gXc_vR(xYIBCAh%?D4Ao=6Ia`HTuE>AAj_*iDKiR!6~J#?G&KxXYFUN?s!iIw75#h`PJt9ib+qL=Kr7uXdAZ8BbcpfdCRK&4o5(%kliTDgaDCgQh0EAQEgOLyj&w8fmC|9v1L{>MDRBfn7ym5Mf7Cns!o&#QbO?(-w;NzWOvTa@7!2VGsQd{lsWHO3t4D+`7}z558Kiv3YctGEMs8KU966i5FW*^)Ic?$}>X$5g*=P`B8cowA7For}(HPiW>CsdK6^QBls5Dv*`s`APz&m+vnnxuy#?s*9_0qV%&`w`KG9=6w0o!RMcbG+W;c2y|ll7HFUHLL{}2O<-8dnC=0@agY+asIg~XB$~S}_DclIDw@93Jb1)Zy_jF8(A$Tn604X168h~5yEw41zRX$p`U-n4UU~QDcLQ5057CR_meKm(lw;SY+rV2%`p);k16yoHi3J5S0^bS=}yrl>%dp3&db<9{74=RqgR(Xct!rUIvV4jsMOWQmAscWPE=}DpnwWls|&F0mXaBwkC)WSB^#nhQY=YWDCka(RTxXGFCy>JsR(`d*1&`9bm<G!8_r8is^xQ5f$hpPDsRm$8ktLDFq!APwR5-St^y@^Z=C{R@zYTibo9ajx9j6oT~2K-f_0UcP&lhd(fBawBHnKh__L_$s6wiC$xi@Gq#R|=R$u7%3mJG1DX?qHykJ)xx=*4vB2k_I1pk(7zVoct7|O*XdE>f1pxq%VOqz57uj);M(y&py>JQ=7i?EzF>22hgfWmG=VvVR0dLk;E>?sLcIBiyb+5OPBI&Zsl?@9~PkzQWor4@3QQw53}g>L&=eo`&VwnSBGra3PnLcN@Oggx^X=TB0Etmp#^E6d*$5_$G7N;6b8!-(AFBM$HWJxD*0odV-rVDg1X-MA++$t&iT^fSccEy#sQ~JbGkW8xO=BQaYa|`?%CWzHG1qVo7X*J$GqIk0)?ZqK=KIDC5=w;wX*uRc-au)Av$b~%;g7|yg&@jwlskFOKam<Lv`Gh`Hh&nBC70AytG1HU9iN**6|1^L`w2_#cIvIQCl)`idSZbZRebhO@>VaDL|poQZ}0fwkg2;0y80<8Ruo;RoGC8JKPES!Dz5r`yNlJ?9a>z)58oHO(x4+2n@yX!l}^Nx|y?LTw_uiTGh~^`}4~)($#pZ)XBvA{N}^u3IR-~`BMk5@Olh`m0^Ug@P$TY9}u4l?^mKliIZpMKBlV+>1-yUMUyE|R9T;!f(D5hdP#sRmlHJaD5~{&kaU@>*UIw;JmJ(t>+GjsjGWZx2!#EMLu~}RoTr1pL6U~5W7CZoJ_x*fjc#-<$`@2rYY%FPDjd}Oo3pFxqu343I(lW+9D|aG4V<Hz;EKKq&Y893CLNsZ!#w6PV4vIu;8SbioUexDQ`IIgA3-<p2YY816E1v}gz4EPT<-y1;+LB6>X2z*?|mno3|F%0PzA;|UyXfA(cyu~^Qn(6n~?!!IT2U#fD_(rNLV>@fqzWM`JBsylLF5o97+5E89V=*W?Mtsj98YqnTu0%=9Y6<Xa%vqxu_B<D0yQfAxZL}LIb77a>Mw5dZ0cfViB!hd5F2?ju+xMT8I(J_&Tk{ls_p!A||*3?d=gFl!>N?5zV4rN{ZyD^F)23`4~SuXD%`IJ633TnFzoCf;m*rUkGY3OVuE#7xdmvry&Kk@XvG04_R|W6-3p`Cyi+z66-%BfZgG5hyvf}X4g)Au=ZE1QJOVIM3-24#DjjEMV36UC#Ks+hhkD^T~V_$DC5mi!Uml^IU<%VyZN7fi-#;~Fi9Au?4T;&kcljgwO#cq(<k#|c;-z-qQFy*%96BGl<NVqNv|l^L@$t@wQ~I^Nn(c^md#gv#logmx@>86;fV#1>Heu2@;T=YlzyB)wm{NPJG;7D6l*Xzu4bRbb?}xJoZ*cT*I*&OX8vdw4v1JDu?g$*7^9Pv^oAk4N0b|%SCeEBut)`)fi%ay7DK&%Usn|-z)LC9J_6@ik^t!-9%z`aD_z5tpX!x>fsJOP)YGCvUziW-c^fJ_e49zU1}smF3PC#-1v{b5FjpGN##Fp?cq#$6)QL?9Au6~B=&jFJVOJKA-e=G_qagubns=~RAZ53)KN=j2mF|jKVc=#U0~15K>m)p?U+)Bsp9d%c^&*Z)9NL*?jG|=t0F*?@ZXWGgVO}_BEhsl{7GIr$!>tlHE2Cn_mIU<5KB=0)?~wo(oNLf|5*Ee?W($Gf3Fh6f#IfsC(?xO6F!ij`s*Xtp$O3b07gP;9@e-tD%imAe9Hsyw#6ZslJ^KlnqJzi3(FVSL*0EU-96j&ET$$1rEq=43K9^z?AE#Yi?X&eAeZmx_a)6MTbQYRL<KBC{k98dQq>)1}GZ|#rd7H9W=jrF9g8N`G!dZ}=lH*GZdicN{Air%>l3?&6Vy7pDoR*QVWO^5Lc2baiGNhsi6e#lQ6+Qha&e4GNbi$z3OE0Ao7HKtU2WdDUM=5F7A@s#cQMJh)h~8Ko69RYMNS{az)NiJ|YG7-8A+jz4)bo%6Y&wlbVR)-N9%%dHb&>Jmv$DNL6<(7}UPfw&#+!f>j^$}*0@#pQ5h51z$dFqZ%{=cI#Qak<|8^tgEpfMO2-c7U;(hWaGd;_eoxp;^VDF9999=!?WWkg{>GRMo;ad`f1<t+DkYY_-dMfIkM}*#U(if*Ee>Fn)o&=JbG`CSD8-8Ij&MHM^im1r{yIEY}#%g5@TQMVQm!!TBH&}pmi{Aqd<(()EW+lO-_MQRenoea_z{lX^2witvn16hPTdwS11^{c>k``~T9)3seNEeMPgg?y$3+E1sgtw-4W(C=v<p&D8#{CO=o6t&(62piMhD-;zj4#Il0ASgRs7F@EH03hE)9cyIuE8=R+XzJamhWm@ig;5mARxtlpza2%N@yv!A=ccS@Ke@cCS{(f8)gxmp%*GzE0Vh{^-HK4=@?}Mr3HBCWd?_|ND<qU-ystRb%5=vCirF?brMOdVwI7G|32JaK=3$5Bp{=|PX__Df8SC(Q*r=d0n{gzE2-UAn2bAMN5g=#Z)ZCJ1L(MaqzYQ|F88(AG?k~}_?rDcniAv}W~<u}T{Xrb9p@;_L(N%n4202jq>Ed14Z+X_ZRr$c<ZhS^uRav3h?xBH`Z3{ACqthb3m{V_Wy7g${Q;>8x(-7{+}7X*oF&IK>j3^lEeC0i2~kLVeJ^+Br(z_&Legt&sOK^2u=Ry-jmJQ8yVaUccc`;qvjanNcGr#;^eI^%in!`OT;}xuFziPGnh&hhZu@jdDs6KRgA`CPM&8yk(ulO_hgHp!ZOU{xe>)H){2YeO<6cYcHh0=4m;PM^NFn8=Q3#rMro9SMEbsP?Kj4OYZ8TW#OvxM>%(FW@xy4A=Eu{z~GLJnH&C|RpcEjfS#)E5)j44F=Z=t?JLSJf;5=m^b9a*tKf#6Qi?TyZBeE~0%m^Y2CG|Px>6)2-uyCZ#Oxyp(-s-hLJg>(?%FgYPAQL0un%Oml6krbIkSJVL~IULth@JtIKQ_eHo5wSBssA$KF@o1-}G8U{cd5wQF>eqqPfloQtx}3^G=t>2PcPKEn1tlGh@}zyD@uc3(0y9SzpkNgm+pwE7pnLwx)V?ejKF<uxRN)T>t2n^3T|5Tg@ONRK0h8*NcVRfNA#y`aWtEv#ZLm{LT$EPycSs2BLaemZf(tv{Gmo32<8ci;SZRd<EmVI|;xsx1{IE=ztOT?HI{N@42G3MVTGn`YK`YV(LLezex}$k;ux3NiDsf~zX{hQV5Aw01;RgNwWUCFvG0r3NCjWilnfP9)f7Q|{L6xl`^Q<E@K!2G_)J6%O1r1JZ{}S1S?k?&7<C8*L<PX)*(s7h*@>{muyQRa(o&}`fWPaqm#ty$I5_H!?M%`IpB_zl@Ywu^EXHY{$*qMf`G$wqjhPGR>|BS&UZ$8=xXe3BZaw@5dCVJ|Tsv4nr;cuvJ^MaSWuMoWBrLbaGgGtVP8g<-0w~jNuJsnGNuYL{kUv|Uia3rxE=Fz=IRt3xX&w=JaKkaQQbd1(R*-9OCVftWbt2Td87XbP(jH%{YW^!}}Cx$7PK@-f(1RQ*nDE3B#n!nINy)5?<B`n+zKt0qpnofakvlr?%(fuJGGZ$P(^McFjps@gJ;o)!^**HbRga6Nm6&nI8Cg~g^Ul<F=Mu$t!a^BLDsg-woz^_TL^w&u?IG){X*1<3cXm44Oa18!-fR7exJIEyejf4N4CQ6k#gEScpD4TN&ZWejK6K4G2jycw}oq=)NVoA+87lr%+-H&PzicdaOQZREnr^Oacnym8hw=q#R_|ppkb_=)ecL*%R3Hq}zAdeFu<El<~hGyOO!eTlI;h6G$AqoxejWfl5tTFFQg0}|6dUw@@zue22#^#$AeL{uClC8>?Pt>xsC^a^WJWsLRkC&%!QBEJki37T&1j|d~LS{*k6y_?7JfRMRsZ@@D<m#zY$}jMc9yk7m+!}by@|*WbFmN_<LLB(=^*q3@-xnAEvxW#ck7-La?y_R|Iy`&}Fo#T2_R2ax#<n-T7R9KhG&<_uG7yY;5oY33AJl(wTgxZ%#|eKuhq@JoDbulPV{y3Gj*h&}gqCfeCArnPIJRgBm{Lmrc&ICd<IA8EQK#%SwBfs8;MWMD?rTo4C$L){!ls7W>(qez4>!kMQPH9l826<0^(@*YK&j1&3of^A8D3F4@?!DIc%EdD`4#^JVNiaa<tA7iD|egt;V!_5rh92x2A<VT)!=0)zj%hmnqbR2u2kdg`w|JZ{&WJ{YZr~9o^qT-fF!2};8y@d@~O2^Vb#7$kqgz^&(J*N=FBW4UKO8;qLeEpvo>Kc>d=F#?1pK)b>)}v3VJ>SnS5dgtd*r-e-$p$p(|(Y^M6)x?lg>pUUq7b=X&jM7yz49hNUNq+0gE*e?1ZB-iU_P44x%l(JxmxmW=6)jj-KGokkPr_2-wSaefN&S7SD&G$oS?{FA+#E}{Ap_#g@CGP0=qknA?th@<oKR%FEx#k{1oE+G+Z{^as+Wq(yHPy-XlH46X_hvqy#JUB@NvXj*?1rax*FZm2PbqTMZ{I-Z`nzX6%=x%vlV1lV(wz>!VyF_m$O&hz}D|N=-pd?>?R*@GU{iZ7`4x!o@`N7wwVt%jC5_>JsKA|X&t69Rnl@<NP6A??p?9#)U2B{68QegO*a~BD=K%!n8wuvLSSTryFkw3A+r;H%ctZb#8=(-xegH9xhDS`Lz!XP!x;Jt7({;5AFpK)i8lwgb?3{op_$XGO~lpxRUII~XBGIKlMS6OiQA?~5ygsGze(k0A1WYQ=#%;A`+>7QZ9P2yJPi9DDLjV}4T^?eX5N)a<Y?wd(ALiecnuw$XKHeNq{2^@4`@a3cJ7xO{R=zrpAwwK^cYQ}T`-|d=Gha&>Z$eN3HT1eu4rK}w2eRsd7kOxfoV2)4{OrXEE3^;_?1OUfK@=|a)KmjpjwEZA(6X3DuVq?eOJF`YQ2U5u7hMXbv#S6&{`lF-gf@1dY(Ng}Q5vZcn%B?zVM{`j-HQ#q}jR;BMi&=cy^vH|iEFhw!R6@`KI}RDB6FOvCuE0T21RXX-5yb2zf>aTJa3#k+G~e_5VptF4J)2ZgT+j`Y-tK}qj#v`Oc+(|LZ@Vd_3X@V=%J%k{@Ll<$lvWpNj%gsIJ!oR*BKZ7Y_EI++{YJkh*LC@mETPJ1K~A8GT3R&|7EV6{tEAo0jh6z{o$Ki5&JrsaB$m5bI+I`9-$|`WwpP9MEJ!HXr0B@wa<S*VntIZ1<Y;0ml<ES*dM{LX09EuUDbh@wl>bxe<uKo~$^))V0(9^5c`5_y1yI6+KzZ?88A9}$Mo7n-%NA`v-Et(-uu=?!w%HeQpc@tO*CS_!RcU1>Z3xgPpjyEcIexb}958&szYY|nWhmG=K#$n`{6VHXN+xzQR(M4NQ`RX}GgNBu=9bRFGAZVCEM+~`gdXDETfQRex14y(o}DdK$p8rHy^Yq%yjDS~8xh9hd6!KIiX$f32#heMkJt?aE_;re>D@M&mKn$JAT46PHAE>mDdXi`Gr?k6rjP9ISGX{kc?oDxMrh?;TG7wMdwZH<>*~D?#=ZMq8M5PKhcLhl$A-02Q97LBl`Z!|OoyNrj}TKh<;OeN<XE<jKZ0%l*rI&D26WR<%J)e&7}etY5DB`GkR1dszqlQ=gD+1;il7fl$xXWfC$2+cATiaaTCWuu4HWO=2nA2g@)jle29<8NBhR}ukY7{@b&yl=)!<I6Gs^`1eI@s!Vd(p!>9y~xDzO{O#<asV{{~QH^_}Wn6R#S|cneA0t?0S)D1`MO(GR+^b$=tkb=TDddGX86EtZ4ce`zIRsy|7pMJ)z|3v+xkwq>X+mUGNBl_ydV0_4p)-2qSFoe2pjy>oX<aZso(V7N4S43<xh5z$odVLh)Cblq3@rD0Z1RlvFzn#fFRHX&<1V()sOXFe1RejINz)(QxNG6pblGz7On(g8aaG#>jV5M@GoPXW>c7km_Ue0Uk#mEepJK5fL<F5?Kx+Oc$g7Y%N-Ak#h)qKo$cwUg!p1afGg3Ug>6JXBXLon@z^aB-v}zmr4vmkPf7=EHk$wEQ3$&1`L}qm|=|jkALKv?L`*E=70CvBe7~^@l^Ur~jCG=g^I-q0d`DzNxISGp`D?%AukEOHz)4q}+q*SRAlw<sS3ZKy0HqhHf-JB9L8Ph!`^;R-mi+yFH4#?#o3h;g80fg!I9T^g!22<OmldGCk!7aGOc3-1t9`s>*EH{lSs8W|y6$r+@Y)fz9q;@`dkjv5~Ub8LhmzckU-;=vUDs#6@#UFq-BEd3htt<juui=uPMPPrvP-H+a-LEDUL9Y_uJ*tN=#!g{hBJE}g<4e^4E*_DcFMs>MZ3(Em)lB%Q&Egc$Gj1bRz$)DFZ;a)mgoW?IY324#E%?Q(Gdt#=Fy)E(vEQ6_ubDJ%%FBu4k7DHbeape^*%bWa69y0g*InkS*L{4kJrYEVQY^1-i2it(xZ!>^Pq*l+J?TWyopOT<YygqP~J!Yzc}p+ldIhv5s7$kf{hqm>a0<70rdlXRmg8~3g?!a`QYuuC8@Y8d*JEktp;%6{^rRh^u*ha{ATMZExj$XE05)Bbct`t_c%afTpvChUUP5?hSEz*^LF<T&rx1;HdV%Ywd!<ee@!@0;}HTr3Q;_f786Oqd*+!plLgMwQa2Ntxl0(@$LYyDTXvt77Ve84Nssli$yrP)<^gwk)?|8eI<>YLaw<wrOf5AulV2`6kDe@*la*4{Ai)JsIs;v!bjm()+V*1Fvy@YFU6A#9Hp;reI?r$O_TutUqRYb<nmbhHdu_YdaKb_YENm3by1e__)1zI|pL%Py@`XmQ*PV%t1Muf!_su@Nxt2Y*lDmaT=rZ^zoL%yi;hVuNPs3KSg?6{0Bgl9kIw6v$0eJ0&P_xOq8xJhPXK7qY;^FU@s+AvaAH%s2B5c!IKuKz1NKM226@vQO|D^j?qU@qA0p~=0hL!gE8+kDFNU-uKjJ2MU@&S-73RBk=uEI$uHQFynMbx^Vn^d(;G-n$fr;f8HY2<9%!OEVh3rmT7MI4O>+JTJh=JHO_8Fq)EaQ<vT6(fihI9lcJ}#TnQDeW*r^5~@(8{7%c%<V2~iOo3*oksVaBj|&^i{hVBp$-RCBlye`)c+SdEjWziH70FK6bRO%}{sDCqKjIY<b9uW{KzXM3w>UkGH8C>1ZHx9buk_44BM44kutB4q(E=$b2}^xwYzM6+(00x}@L7ut?k-Fn>0Wi-*LBKkr48`8w(+q21`OVCgwGX27f5B0N&N<Gvq{;)(|u|VMPD6U$eCrp5i_{|DvmFF1dyJA<H3JJ6fw5zapsTLbG383ycI-r77S6|^t0MaB#88<#i<kb~H+oSJcuznpwpnXPo+Jo(dr}8#XA<TzQ&W!`CKnnp`-6Xp6#&tv3CiZ?cMQ$@C|7`@fGQ5;-RGq=Qu6{O57qol~EQ7sWmedV)u&e|ytv|Y^6<B!tX_dV3r+_vlgGdeb;2^;_{CwqFWF5jX-YlQw0oy2kax&7d=4bS&4fc5V_T#aZEe(Sj;0Qx4<r5rk)&5pv-@kuG%XbB=KPrp*^f$eZs1Ap(0Wj)3Nhbi|38vuvHq%}p$r`E^EK?SXFoW_^Y0(aXEhD<wj*o-D09}^A{c`BBW2F+2)Y9qcdq}npg-lJdrh6gl0PC?YMKygZ6=ey4A}8<;e}a>8tjJx|#KvaehW&n+M8_$WgkkL!y+)4oS)P?l^(n%?AEvB&!0yg~De@;aQeoR5-wtJM7LyWZU`A%oBBbi4I4CFYGe{d)u4cE#0sF8{)=c88_mqK32q@)~-omN`$r4+SDxP0ZaS)`>nqJ0hUy74w*>E<n!VaJx<~7r8ZAfi_v`=7IsK=ISKRSKRoB-a7i*Ru+#?xV%!t+Q8&XYoX%g?9z_Lz!vw95%USvs@wph`WF{7%mqW*CuV^Gy`wLu%S|25d~qICLhoj&wBjQ_pv^vXF6c<TRyct!hI+qexDrW>1zZe;Btr4~PE<F(N6tul&K9){Z7$<Tv^#4l-8)p-2#$8t9>7s(T9PqH@w7V84!OSNK;_D-NbJpcPcP4~b6F(%i94C(#jcmq1pcb~m^f--b^hH&z!MCGFJIqx)l%DW3~7Ae#r#1#X+mN|0T-%^`jRF|qsX78t{|gzrf0%?mdV&UhoQHhF9j#EeFxmC@ucg#^y8DT=fUbtOBN&dGvFH13rIVXxB04hHkD#RYB|IYpxfIQH@J4Z#A*BQR;lL8e`@K?2t`FLg|tEwBh~+;zFK^>VS5UWP<kgrERmLC!>tQpE?tfxI;BKo<if1!g=gdwM9ESm}cuLMWj^J8fN$H~D~Orv7;)m!?>!Jrb)W<RI1w^xsTd682(P$3~q>+hTb1<4!wp91x|ltG(x~02vyb<12ueTvhI9I+^`03O5XnOBxzlM|wJnhF^MH#)tlnY8e?$1Vl!Sc4QLVaE~6xd{Ga-X}2{61w#~<iqs=fXeQcCA*_E)kQKaaDM`;+a=OXko*y$6?k2cPh63Q&Bnq@9Do+p@)UXcS6|yBjR)q*}oNb9v4M?CyQ9?=}!sLOi+5G<k7VyY!7Q=+hMqt@(^m)VjNjS?={AkxsX1E2+mjiG=Mv0Y`mVm|^r)@WNg*4!mM5nb)U8t8=HB9A>)Z~0+SuNSwc&=A)%CMkxke!4>h%ifQdp-;qyzN8==fxq!{O3R_U-csZL@z=}Ft8C6B5+hWeG-f|jMvl5RX(^0UJuCjvu~z>qG0-PXybkC<Na1rogEgWM!p@uf<f~8nb{EeU&9zKB5hZjJKX80!t4qjKbGGpvf>-yVgUf{%4}K@iU6|GMrpqTf^(u86=<VsUlFuvh%7189qA1C6L1zl%P(tOoP`4$rzdWyiIWq31(XO+A`H&FB<*7@xYY@F>O;w0O?W8EwVv3-EAPx9dJUv}^q4kGN(wcgN)7epz!S5pK#$|Mz2w!L1b<t`KP*5jvt$-G#rn#Jo6X6kiZLSYQS(>_vsg1))(c`pWN2t87LKIXz*12~a$M1n#FbQBUGXsODN<hZC=gD>BbRD~w;Dwv@0_tN#aG8@*mMZU%q3wr53meegcK|tok5I_vzfW_TeOl}eZUSuV`t~vFV#2>NFU=V)y$zyi66x!j8uy`1Bozc*k&9wQrbqa#j_xJ0^QzGr3m<H2ckO~<uG_5xK14Jpnj-klrcJvZ;%3Ihi8aI_xAe`of^3UC=IW+gTBqy(BUJp8P%|af3i+PjA*PA>WBE+DmLb4325QHW&<qwI@C3YLvEIFs&**y<p6m^b(#ru<zj<;Ax$18MU>C!R6UxX5tUTEJ!VA(!ga}JGlJZzn0RlOY%V=?995qhR+;}=fk$L=pjzzKxz6sYvhn0F8?ei}ov=EvLRIt6C5nzqT!_BSE2U%>!3E%8*XPSZ1tV_=#fkp+<oP}PNq}L0u^2aa%*|IQaL8h_qI=9j9qh*0RfOX?C<KY{y(%g0%}H(Ccq|05?P-2KO6EBEnL1iz(NRIWAPr#R1Cr%<1_GN)dbrXGAc4A&g)Q`sWkj7NbGM9+Q|SRR>wYRt*;Ph753hD-1`RnUQ{N=4PT*sU1zwP+PHPUj|Bry7F!?hc?2%ZBHIJ<){PkLY>$Eg^IJ$V#9kloEyE+j=BN}VDD33d1%#~vS<WVkT`I3q+7_DI-$!KxrHXt*4fF*&$c#3)<?&Fbt9jwl$R`8{bL_W8ELNG!PNq{^;F@WC*kd_TAX;B3b-L#Mo{Sit9J&x?-!b+=@ouGn6klh`O$SW^){7bzELOCU0)o+A^O3S(%Q~2F>tNx-wV@zn!J*9R0Qg9#CgUV{@0;~Pv6137nJ}*il$A)^Pz&J?_|LOy*h&k2)J@?)|r}N^yPr9|vNg%mKx-(xY-ckEP-JvNO(~|uyh5Aq7b3sirsR+JuQjTTW(RuEPY}0~2=46SBKbhzUayioB)Y7$3(u|9aCno=<g$o+VX}dr^m@X0(3j*Q{#}Y&2JPzn&dfw!};9x2#mR%yvg`WRQ#wL^dT^uBqkD|wQzz0h<4Tw(Hl%n8O?7e)u(URt1*!FZ7)k+Jt&}wYB6|@PL&a0iinMDNy)nUeoZVOyUIcDDkF3a;99LgRgGMYTk>IG215`H)qGZ~h+I-2c52AFd}UX?yfOotGcM1LA&8<u`J2}e5ezeF8`A(1c!7bH}yFkjSCjK0Ed(rNT$!F%v_aqnvL=Be5MIwn}7p2?=fYeIm-dKG2er$X?OMo52`?H$DzMy;XQ7<J&J3q9SnB-nUj(XSsn{-bBejHue0DkkcXd_&G)4I#%CA@Z^qCk#pdO$KX9?&TCWLFl1D4)3g``P&o63O%px3C}IKH;6qxQ&1il00GvQIun=hV5wzT$cM|Pklc_!`Wtq81Qq;Iv5qG=4w@VDbGX^!bjV-W9M|6Az#kTpkIuwQRKF93-$uJP`;b)AGU;-$4wL}k0?V-CjIHy}m${mX#h45gV^qfiH$)bsp);B$FhZC*<(A&6KW-4}JUscptK5?CG}TwHHTL<irL4BN$)(IJ|4-Bw?&A|c8dYf)aW#Q?+XTWkf$8za1o^FXkftGzodN&8(Ruv_G$%#wwAokkf!hOkb1>7G)RQoAD||&2${5rmyEpPOUAxXXbXz|}VjV$OBti!37?b#&b|Swmpa68ZFbP@cPAvktE?z23p0Ru7haK2Sgj^&JCe5-UXSur}X<V$0e=eZ`9W`H8i{C*@BFiT_m6hGF5VA}!851hK(JEug+(DWl;;v4Tty=d<+&*5X^VNP<mv!Ex8FhgW-dW&UW5yp?PIB6yEQwi(B8cGj;uoO2%i~Sy9hJ`9o;qNdeVvrq@I7&hMUXCn+)x7>8a^=V)U7Q3q$Q{?!6WY=KYOb0fM*jU{4~mI;20<@=~{;9#$5pMbJu$HQU5=!MhIMSijWq%>;_4^6mz?rw!}ze$8ePcn&W9Wlz8VNLJtUOvJ~`nLQSZj?W8|HK=d2($T|k_e!|#&eeKPVBjrYZC@&*eaW89w3)4zeAbhyjyvo+J@ec#s(8pz`nw32ebXDT0%!ZnF(Gv8e&jJ+iuCvmVE7uA*)7C`!<E!2PmWl^<6=L)())l_dN+&A*1!T2QKHLu@Lb5f#d1H<kq3R2!lE^a90=B5^yBh@O-!`+ln>r7v2VYmSDd!?1X+7p76tg3;i3jxjl&g#+Zxl&q4W%p}0gNK`su|rs;QWA5LANZqVpz4?d`qv3Tx9)nT+FIweyUuSKLy0h<-Y9ALO-t#5M>Ofb;QdAn26Q8*mSf6#tp%1tJ0yhkctlV@A_mxK#Q_zhYAu!A0c>1dOh)4YHf|Bz1EgZN2kf~0e1L<TD2e%ll*jg@)72zOypa<2s%jkN=7;vk7Rv<^FZ`OZDzYS*CqNd6(j+Nh;TURP)jlAAY++;(Rd-8M^UqP#Cd*LYDQPNf*_V?;;@E^Cb_a?spfOi9)ZSkS6Z&2`%Pao4%N^N&3hw+bF0D(!XEtjmxdFUKt9sTFaKKKM|12!FEH^ck}-5=|D6f>Zf{h{j;@`i)FG=+Sxx^gncI)@Al#dzssSnDh#<alcQdvf0|O(|3EF`-hM_m8mem=V7U_#R?~DNdW9sEHKE6sBoU`2{Aoc>dF*`18<A%mqTpIGbd1CWl#^7N|xSlc^R97QjS$nH=a+yge<|A<-E9X9Iw+o6JGEgl_VBJHP`~o&qzJE3T92Om3LkloCkq=2~M=#gz-3BNGM_pmoR%+GoaBQ-<3h|9aRA6QKhV_(r@-{w^lG5Q2B%5wh8{eX44vD1v#x58(HVN<P9ek+#j{^*7s|l4G1DW*cD0e>MOL>sPp2ilJ()H?U2+0ck4ZCm%gQT{Uof(2qguc+Serq-~5Bg~iR3NO-De$lmJ-yxTN^cxWPIwfMl3ef5;pYpl|9y2592cZ9b@=a)G!6uMrp?%bs0}U%obfu51_Iv@#ykbS6C+Ru=cO{6X$~%)wCBLe<J94p>U<Tp5NqAZ7B9gkb|B>MF-uQUNbB>s@prTV&s$>uvE}V%aQ{e;>}M!Y1BH7QUm5KK&Sn*OD#LysT8bW`{pddA4s|^oq&U_R5%kMq<N+*bsA+aie%~^Jf`3|krXPgPYgfBv2VGrg*_TW)l{ap#8U)*KBd^dAv^zQ%e2srIBHFAnX3_0ay(tUxbzY_MZDRCm+^V|`e*wn#sZcfo|7&Z0T)rz#t5S3b7n$@6>^^+1G(HIKyCLB;jxe-b{*%&=WGNuVTPU%r)JGIyn*7j|F+pP}aAg_XD+YYoGHBrXoN|O;9_8W>z%qwsl4dwEd*J;aOAHD?2O^WQ-rACM3}pSo7h4VtxW&uvSUyNbr#x8**<mBq-UeB49n$Gty!^dv{wjz*iE0d`3n%nhf$~2p&NZn<@6}MSH`CRQiFKgor~5Y*MB&b%ZidAG!atN)!iNyjvAWy8-5hD;s)I=9X9B#eET{C!K1WusVj)zx3tbm|QuzuV&Gtwoa|S8g`hHO&)TW)jo?%Xom&l8gt!{s792%r!iMjf*BsjyM<srZEqC@MC7Sk0&Bk{_k*7SJ;hj81BbljM!6PzI?q#LWp2DL1$3(icl3sk4a+=LxGoq`}mg`$dT<2Zc`RuLS({ELKy_qg5LlNsBDeCw_s_{4rAPP4`<g!jgKd<I=mB%*fPDyC7EC=n-e5D7&NkOtnThRJ^zMoQgLLlF-s_CZ(k(ZUK1yw!_<(A51mxG9i;wTF%sd@2AdFk&LyrvQId$1;(|ESZp$2rwcqL9Om+Yd=Uz@~{fdrcHE{iS>yW;HBmfg2vyHg})x5qzH4uvlY2PHB?iWzvO-^zwqr_Icgv2xP&ML&=PtjD+%hfUcXKo@BE+P1Mx5zm=FURMeHY9Mw-M@j9-hp@H54Cj-#3TTa~JCFpBwVjtH|5po=FAxja>^MnM0ax&xBInbZuaqWKb6hMa?)soF);6B&7{J3!SKA1nv%!548il~8eN-8Dk*0Xh!60T-jZa-Wfm6LlUo9%<x4|NAF0CaBN{?o}<ik|wJd)c<P|`PjAbjQ9%YPcw8)<+At2{8#6Q>4^XjbFQSXk<1GH%e3fgv*)}muWwuWqM3}0*8skc?{(gwv(hk8VPI=`WEYd9U58giAz+|cf&$k~A8iw+o=WilgHZ_XB@bM%Mc&E&pcXH*njd2wVp7Y2rne@+Egx+GYbE?sXA_RaVZX}5bqzX1u@e|!vSXYz=p1;IWnM;8*LxY0*8xOjFPZ-JHxsV0AU-nzX6vIUl1sGu2_qGQ9{FC6Z3tHg;Wtbo_JxNSfaC;>b67<#68rCI&v#5mo0ix}up+CPwe+tinn%<T_%NjR&@;WQUDT-(IvU~a&~A#gSHid%g~6RZIxTHTV$k~GL;c=fe3H2UCh~_Wn*>{4jqC1d*rT#FM@-K=)V>y0N6Wd_aXW@e;<!|~i~`2y2JTSBC9iMJ{vRlh`PXZ2;u0~(?|U}B>#=pi^qwIg9BwfpbA|(t8~+<2q^nb4yuBfQ<eFrz124KrqnvK@bwkGG4J1YfyYWKy(TxKJZnN2g-9v729a%SWgVd=g<+N^5(!yLD)VQf%nq=(Lm_sY5;+(rD<q+I(kX?WBvHWX?GIOx8ygTN<`ZlgsD}SqYHXsp;lAM76u{pmSz=mu7%~2Ja-&ixBR5Gx)gYV(l42#5-uyS3<mSOV3{Hg`2ylC;&F2rknwedP32HKL&T=z-k`M}!1teaa9772ao6b9pROJ@D_;^c?NYJPYnLZ%T$?9q8(MQakiVj@^P-?@^dODe7Pds8A?IH14XQf3bN$^RJO`0z}HV71)74OVM>u2r`7CtIcdd9-miwSH}!KvV^zb5=5%wX0ZA+sP)(%@e=`>Gr|$$am*K{?<r~vC!2_S1R2`GJJQ@n#bSCldZ+iJ;xhO9J*I$MFCqpXG9l|9?D?Qnv&Dx`6Zbr?*j~ssUj+7J^Ww*<C9`jNm4`{?#ECBl*pCes*1B1XM%FTR2E3<Hoe0dn?Nh3G}SWv@mD50k3GjJ!a%g7Xh_=84R-`^_iE+>ITrnxyU&+WEPD^QAW~|Pj8sieL*|}uszk?Nq_3oEAoC>lyc?5+$q(SOI=J@Gs|aT=%3SmXFca{wx2UntQ3z$>99)L~NwN|l*ot!z&9%{62Nx#f?ui&igoi%HW}(z8a5lq$_Wp#)3-Rbix5lcp7SRO4kAJhn8#}IgKNax^y8G1yB?A>%r}c{LE%h5MkWKxq8b(|t0$6-HWj5J9cj^h1$VbHU?UNXRDx$*h!7+o|5umVb!ri9zctWQ$e!Z@gBnJoPEe!JWa7GFIzseIQq*SLVJdDGJ0U*db5S1mP0*)e`C;N}y<SdY={BGc-Ukl7%lO=YyQDW?tMp{F(^qrARyrHG<^3_;c3j{ZlTcp>Rvw=!f%IsT^24&1>+(jh}EHGFM6yLBee<1C^s*%?)C8{f*vO&{ULq>!ZrZ%tenWRH{IkXnmlSG7Na%dMWiYKNi@^{{9Y+r-o(PmGSb~4+mRo-@f4Q(Mp|Ga`oasz5^jeBmHg4~ehlRolQYn#W>@C8Xz`I#FxmU2N`oxc!PVXpkhe@KM3#4b_^SWnP%D*x<PtC2v6P#~!V@2P<xEne})LHAvlh;sD>Hpq*VFI8K?8@O39L}5^}j!MrLm?XsP13`_O9}~QbMgh38l=_5Xp@h3l6?^&OP*~$SQbHhlqCB)27jDqvK*Hi`?e6FSv>LrD7JQ?Z{Yee$rAXv#Bpb5&9jKtz7``yXL>+KMa0COLby}Z0D-CXhPBw+ZbsnvhRkDJ~@U}#`<3=h(rlotK&(!a8H3+Q1|5rPcgoeKF<+p20!b;T6?p)U&kq_k=%9#f<qr&xNx;ddqv3|c8o|gKE&XsEnKv0q^{JhGEDP|m%5|jUX{l(h*A&XWi*bkCHW(QR*X!x$>gOoMqE2GNkr3GO1rd@rUZYqiVdy!pzAh7@o^W@fvM;xia(z4@$6&BRC1frNP>Nzo*_bukn8&)hF6{PHv8v2?|zcIJ&o@1uf1h4d(iS@{GyS2PdN=fT_nxj3(daK@BrCY(t>IN}I@+XYn^(T~2<KJ}B?Cton5^$++yuC^Bj&oZn1_o8-5u^fF(po=^Lo3~ZY<s2v3WbduC%lcH=&@rhON&SI;iwmKRsH@7q)OxqUIpooM~If}_B4B1%n2KVY%SAXEg_dzAQ`Lb)Fw-&9S=0wRB8L*cfl4B21x)(wv>D9X&fxf@6a68_jmRoO=a)51U<%o8fHL1?s8LU6rjL*W&<H=CX<9dkSy(rq0LX0D2nlw;t(|3d|@DK+IVr`GHd}c)){^BpA@MUcIyNbaK6W?{$2wiSuerdmADzB%b1;)In!7FXlWF=A+w(&{HcQn+Sc-oG3Rt&mR_ZC6jb@OrM#I5+r>%cP*cEOQbgSzO9~gD5gt^e%bcOODKLd{$9jyI0{Bl)8KY$%I3(iK6l`TLg0)yVR_7<wY+KVkjZ$p|51@+UWHW!{A+K*yZ^Voj6cPgKkBfzXbTx&enpN9mp&YeO_sSCm^oxI|i%QLN$7-LjRQOh3#tf<u6y1ldA)(^OOiL4EMs%0=p%qqS&e0Fn0&g61Io6Bckq*Q@1qHZQ&j%OThC;Ix2_CGM@p?O!izu=~4-Stm!h`~SAY&WiM89D#-Huk=8^l9cmyvdKzHLkq9tv}O6Nq>Z66!eUYJC(P$4%Tk{vyU0xeQ4_mM;PJAH@<8{uVD1qMISzl<4s#FN`N(gLw?`jU6GD0Asi+BR*U_hOtg~Mb+^65xNB>$HhTh{1)czy8@sB_-D7PpMwLA8~IL{2!2FStuTgX;WaVl4z~nW4-gLX2>kWyO^(hQ0MPyHf`%Z|k?^<M8k4t*ry8_|*D-daqpa?ni=e4NY(jgloj`ZK+6lla_g(o~&H@NIB3tFl5P}0gui9={g_}m;s^4Ie3w3b4vca`|0DG3$c}y}V%z}o6L9D~*jmLoTg5|Drqq9eoe_rGP553V~ajdaMgn6Jk4Z7r%5+o#|qXm*LwL2b(lU8qusnDYdov5=;AWrK9uz;H)E=F15(k+(-#t^?<>inkk2R?|R4)bV`<FrQ1i8Nfhu3ADda;1dzk>oZS05DSNrn9T|Wg){LtaVZLCJ}}QsP#h7P%&tK_F-4n){4bT7G&58!17F9kGV_w>>0sxkZ=a{7Gom7Y5c`Rzd3W_tBdtx9>%$)rDfug=S*%@2ovm9B0$R+%2*H22rub6SBbK9D%fg?#Yy>V7EX~Ipp79eJTV()&RrlGF3*9cW$R>Z<Sjr52-OXj*WSS6zwTEU83be4;oX>!TyABp3S$Cn5SO!4aSW>ojTbsL70N}T0hg%-wgel~9)J3*(a^-vC$x<s?`mWEpoe9>o7j@3@&I9MHUo~6mN067_th599$FzK>1Co!(&-0UwASw*K9`@WG{D@ns;m)#+;I~!EH8VEjT2DF->6TjKXed8-vqu)&Kja$kb*&h{WS!U+ek(qVUmE5$|{Mvjvv(8K^jW+ihNMMzeTNaIu`&zqnN*}w86fxj*Honow#E@H1CV-Bt-jp7rNQ5U|=o@Xci&S=&6b{ifWk8ue703Y7J0CzM#LD;2h<=u(|3@KE|Vy8hlTrumPxAf}5*V@z19wiLk9F8b?5QLjB3=ml~sPXH4cek>@gFb4ktvSFSG7mq>#2_oe?M8A`F~7aZ2c7PCV}StYR020F&H6_i_mg1FTae`$`qol_Qkt5!RP4wDGCJF!#Pr>f2us%#;oFHqBzg@2FJxM$^vaD&AZJ0GZszoO~vV>E}vGV>yzyT+?BaMIoaA_nqVb24L?3F>PTvBPbdGAcNh$7;&y44LCP5gZ4t1C7B>D~n1gpD5)0SFK#FP^ds}wpQ<!S!QS+A30b-@6&73EU39)oiH{3A&Swy$~)^6-;rIjtEhvfq{lKD_UZ}Q$*RfmSz$u_h`X}iegra?gbEgb+K$498Po<o=`zbmdlTvx=>Mo&bvs0syk{t+6cT><%olu6l^txyUR`J?LM(sv8tHj8^8V?fNZc&SP8&v!)Y)jXO4levmS*v}naINHk~hJ{*L>`3YG(yEcjg6JLNsmtO~k9!MzCb#D%)CSK7Vi=rgD(Dest`Q(?Zvd3S~6VS1rA`%V*K@7Cf^TPfE0KI}hpRQ<ZHMO%3E59H>UnQneE%6hM3?UpCXCkc!3jqd_1B_E5Q4W56DeaX!_J6jnU)?mCG~?Q;%hC$-N5QhvYt^n{=!wl4FF`2eoIDXKR9j;OU^vgr)ZaD=dJh{JV*+4t}(x)alH&%ns)IG^~cJr+Fz0SF!bFoHqEEZ`7NErH%dZ?$)Qu~pDCpbo!nE+;%<MFxZ?Y`s0UYnMU@sam^Dek$YL+?jt(t}YhPXT4S~gpdNcJfQko46RDV<<kEhhD1BAFIO)M60o8Rw?X(c<0Q0ac_5puEv1&!f3r(;vU49u?AS>l7NSN{U59w6FUJX~OgLE0boxcO#Ea3@ceG<!JVwEPI<w2ck4MEyTyK+9U>cDy7f0VIhFj|Za;I+FqXu{F@EV__fn5EaU{dNJCW+|)W98{CI`P5RC7+ciIx#kS7K4%}w?T;Md4T<lU1>p!<}Vi2&a=F|2C>SjQ1guP_vvyx>sz7Mz^?vv(AEUJSU2+8Iry_Tcy3Ny<zi&^#FNF)%a=KzeSUofJj2|)x@N?n?h20jz!q$h2Wr~`<+=Jk+tHQ+omHe@VE0<+75EQam_;D4r}5=U$_>5e4N>a(hL8|ULjhF!9%i2<<c?`d5l0Sh6&+kT%HmjMp(0u{B~hB=KsCyH$n7HN5jS){ES`7dtb95EU%M|>pbT6AC?GZ$>2L-YA-AxbAV)HITkFh;qz!YAdgXt9w-H3f=aY8o=J&ES{QW?8Dd_V8LheYRM}(Z<pb-D^|LaavV{1{c-QPJ9Zczny+q32_nTuD*R&UT^2YFwcX*I35NSoH|>C4}T;Lq1`NthDwxUlKWvaRsBR#=`G60q2uj(e;XZy5wD6$LlSJ`yF--rAD{FbbntALlV)Er31XtoUBlW?2nRIW&?4?hDhx$^TRA%<pV81?N-tQ32G-l-?mYCdw#y`d=JbM0n<uFIf?sJ|FYyFrm^s*1d2AfGTZ=VE8?uWUvodLK$~BR}H~##5rA8?~Djb4yV}U5ZG!CZL~13Yj8xZal7|bg@)OxKyT(%0i*@#9(2kvi%kO?nlJxPV8A6{;4xu(Mg5@061A4?qG|*E-^%gfHIvy8yEgdyfPx;{OW6`7n5|UGP;u!}-KGqfd`gCZS6OHoFf8`(`f6LmD}VcT@dVB#d{}Hub^oN((TfvDeID>;WIFSX(FUHxB;JriH+1+2;TUV%%m)`Hj@Gy4gWeRQ+`5=%(K7{NH^a3L2@qLyjeT51M5BBPjf*7GDU=kGvYCW0s%*v(JBUWAS}w~H<AHMdOy3_K#JV1MC0L2RJ5)Z{S|{aLK>hAiHZ(%e15(%1gNIy3Joyh(QCNH%xZpg$2Pk!C^=I2_)iP=aWgsBLg{W>XgyY-BzNS#m;IB9n%_ZVYShMu)*~OxSNvcKP4Gj7V@SnRauq1naGFoON7u!4wYc`!ikO0vfI-+nFH*za}r*tw=;IZeka`j%<_NNT=7nmZHnI`!aWL9-}Z=m{p%ygVK9278x81Qv!OOW@WSg;fLL#-K<Za0(2<~mnW><9soL740-%RGh=*eiZWq5x2+T^hYDk85DoCRxsEgy+3ZFzscr6j`qxDvhmuF+JXe0|0K>km-@j8nd0g_yRF8x&s+fsVqHN^Ridzn0*X$rj^LMwRE?PDd#sJv2rpzfR)nnL7mFfxRI9Kc?X$#WiiK00)rge4wTQ(WIZ4<@>1u*fC(Oj8I#48P-%ovJ@%CyZQ5A?#Los)TM}5MP+~(V_IOtyb2D=cW2|U^GVRl8=Y>6$na|Qkq7plV%0GB_9skM!563^p`Sr3AtQ_^tws%6&Z=iEZ-38TF7cq6<@v?Yfa>-!mCw*b>@KGO%Nxv&<=lSznCM)3v?<5m83i6$m4@}HVgj*3yL{d&BUrp!HXVnbd*bJePiHr}K5{EUjn5?J^`{^ot$nO!Ao>XKI-N2EVgz`nqa1;F8OHU*MNia^WT4p0)O;CmjaL=~Uqsz!^DjY2Ho4&_bmNJ*+KvN1E?emT*hC2(bpV3B@WU&}lb((R+7zCuEY$4kkRz|BFIM>4MTcKUQ(9GdryNn5ldU=U}FLdSx1ue4lmGkfK#(iReEo=s|uCh;zEn!YmVr*xA^33^3Td$Ima0~%iq2P3@hw^g;ky!fZ87p+?DHU}e58RtyY^Sd7HgLoAPpp<h#y4)K3-75KbXf&-Hn#(Qmg;B^oEqc8!3G=_KU<}G-gQ~J;e!YQ(rtqz35^4ZEnsS1P+egH*9stcbz-K;jjg{jsT2E>+>S*1<3hRC!NrFHQ~v(_7p$*eB_2yrOS1bEKGmniu=DB%HC+&`R87ySknMaUZ>a~e2>;w@Tb8Y=DV^Fepy}N);dan#A|at;vPl^6J`gA_0XDDv-mM?Q(C4%+C0;JbVWB`Gu|B-C${-iR(NI-bRD<Brwia@RmNiBuPWZ?Z1OAy`FV$zt1L)d<XjDt(>sEpXdD6fa%WYob7^TMPKs**QIhEfsjYE>)#*)0C5~SgttaIhvN*GRCD(|L&T%2;A8Y2itBjM%LU{Bfo9q(*&YxtirbQG4A_``DPav{CO{16>$ANq{kk4(r?Az@52PGAGSG(&cvuDu8mF8sfTDFm+qnoi)^%$)t3`RA5U*ETOeGG0-6{8iODtcAgB1;ZpKc*Nn1A=|HVB>)zYV-T>F;H{8MC6A3^r7qWSkbY(y67y<LJ+HNDYUtW;_FuomW3huYswp`~qF;t@#?Fv2jn<9D(m%!$(c!KAk(Di#rppzT(BT~HY>@vautY24AjdbOu=>ZhPi7dU0oob@h5<mMq|sGHmtakY8PXaz7xnxE7DO7M8|RHr6X2<8?#q-N=8|P=<}sjfYy}TO2w92`Xl2u#yWO>@%VudMJJXCm6-#WV1ZUfrfdX>Y_t!OG1g}jrkO%RZQ<Mv(;kys{j+=95te%*?BA`JyDh&?(pu4EpFX5@n+XG*G1S<L$sXa2_$lNGrc<12+|6wiPGHh9l59&tZ2jrrStxiXX6V#Ya91fWh2Si}zCmXtf+kr+%k?wW&BFEur?qFWN2|6XGQ6!x_d`^E~I8jPBV?@v$p8xK!F8r<1mo0F1)EhK7VQj+>;(|T(NFrtC;vO+}bqkby=ovXMDgLQiCn22#D8d^}l_~>?8)j-~L-%wf<aWLHSA#d^*B=U)IPXyV<uL;9>bDbLJ?vY~Flw+ey?o*JW9ACvG56(l9aI5V#zUWij{l<p-w&zG_coPhA)b#QdQ@A$gMsV9M7KG!##0_~NbLHI*IMyDAq&q2v&-p|5ENArZAqU*7WlKU;qW@8**@*mS(ysyOv!2Czlz%=A+}-{U1W4&&MW0@9bPJtX3)Nzt7R40&%&69EZPQ<_MIe?Bd@5WadfH`)QvIepfSazInbNr^*bvjDHDg4VROQ)1P`uAkw=9PjiLV{;NZe<;1f7w?=qUvX9XuBPT8v$=vrM#^Hj2ol$_xZ7?JYTpo&gwHZTA~JbAp9CZpK|nz2+;vy-S}cs*SC)VrEU4Mk=5gaZ`7rzx|&nH||uXbaHsSHfHJ#RB8{4l`zDtH`Et?;*d`EUhw3lOs_uom?V0uGa*zLlUK^&a#X`Ci4hI*4%hYrxGGj#O0ckkfsHsGya*;M>&4s^n;}J3s&=oUA-?b9S^Y{ENO)!SE=@-XXb=PtOIiPiRHN?p41Z_wTmd+BTnoJwn;vm3-Mwzj4HP^OXy^S?CsJsD#)KyhEKvVDHj(U1;3M8A*O}zH=A{6EcaCzIt3%CNi;X<HV1+Oz*q<y?9lwU&cZLJbvd1z$eEg;3fzeWn`o8+@(M5T9V}E!4YpI^PksnfgT#hdFK>zcL^NP0cc*u@A+64E>JfBpF}E`w3uKQt-@ge>;k~U((ydagoPlsv8ho53Lgr5>MdVws)?PlgN^uTsV5ultHUJkHYhvs4^zwW&Z_$G%x&qP7)MrsxjsiE~&W#eFo0(Q=fgc&V!Mn*#8!Pi_)?0>DqxqgvBGugwu>ngv;wi}~;tOr;-Tj>N%e7qBYlMbI&h@EBDx;OV?m-*2=jf*B`Q!>K8e4_8w?~Ha%kWPL+MW;99z%1jolwv^geNNT^|9F~24YdiP{Fb$_*V+;+F#pWVQ@_hF=_y^Ri4bVm9gLgo*W6Os~plS(ICT=n@i^H^)MuI$R`I%6awMYCZ~Q(;%9*~j#if1d2KRjW3}eke$2H27Nu1pf4k8-p(K=t4F;vBP1NtaIi|uqB5rKB=kyYwM&Mihc3-XJ*%u}VKMk>erJPx^JzBiWA~N6b!5qW#{ys(-6a<EUbMFwCa9r{-2e^XVU21y2=!(lzi}2kg?11JypZ=BZ^!Ycw?wuIYwz10KfWrQrLup)w7{XB`XBFUd%D9Fp9>1xZpLwK<<()giEoNl&Xcsw%F~kWa0l<^@SJAF%6=#9Pj}m;0%p5fSe2zwJ#D`uQ^(We}mN)z}k2sADBo(N@N31OX?+vtt&bv1je8*rafL#h#e(&v@+Dudz^3n0;(VD-}KxUMR51@U3pw=PT<AZ-YzPVCtCh>15k!r=v{W4}CH)z1yTAy`*{Q1I~c%cae?}oc!eFx4k9{d~N`1^uQQm*SE1jzyF`@<t;iUqsf(|``w^vDi%y7U~ZsHPggYE&<}=KF1GBFy}4r2%>6QfegfGA+$*;P*;=1;bo^{$6npIor^PL2A5_++llW+At#jGPaR8!Vvn`hz%Q9!ddSW(s;O^iGhm$lP2fC9*?MOlV=t}HWaR+drT4z*RxtUj)frtoP*gL_aE}dm2t!l8@H0l*75tSaNfxm5$4rC2l_+8x^rV>9mNcu?1z&6(AVB7pW&@Dg6|D7Sn_P+#HXnTh0Fj)P@tyQu|f0{pOS_=44?i-T`6Na`3;D;a<lnf#jjFv3bHM6Fv6xA;fX$*RVVMsTHbA4E@!@CMnMJ_S40^0W!Vw0JM8tu@+i3k0Y?riKCF-XMHxUeWe;wnI1aEUGGqML#UGSACSvT%>d%o!S04r9x(apiEM{jhu|3RIg>Zlpd5OrW%v|`x%UG%;pS+Z4G}9Br(AyHEX&v{d3aZ-hL)rkYwfMhrE$cD@!C2RB`;csJ8pqps)+Cu+j*AfP5*uo|$dk}rMAuz|4w=${zEU{$`rP98YK@^^*BPL{pw9ZxN#=16@f)w6B^q7;UCAJnLd-fR<W21WEP@DtI+CTNHRHrqpv9XKa}89z<Pr`dP=uP>PbkISo6r)BFbV~g<a!N!K(V>j=)J7Ud}ZUe)_q_E!@D?Hvw7zg1*JjX1bIE%x#c4MJXY1R7yd&C&mNMr^4V>NCZgv8Mu}_)+gy}EA_Kg<!&$xFd6p5|*k;kZxxgd5!6gaxvUDS9i}8vH*N(+|aP0t2R8$-lFH=IgE~vqw6dC3huVXZ`fwH|a*f`FHzReA9Mj5gCjUHKD+q<~NEpN_VaT@mYv!$nAei=L3Y4gV=B@*i0@WL3VUl>?*!DP-ayj}Az713x4N!S{q;`tmgaHuU;d)eMvi9!w#BYNy(Tw!*3hMqi)4h28K$NgZ|v0QXxLajaAzxADlL8#q>+!Scwd?MA0!(*4kpXk>_gXBYqPY(ttHwgo|GHU<Qh+2Oazl@m$Iq=R3LkpT1p4A-jomF$9!Xg8rX7md}%kpDa>Jkw+EDA{9tD_;0Pp5G3*ii_UI`B7#GhChZ@f6OgLw!ODN5bft(Mt32FYt?0m~h9vnIsI07M4->h@#b!lyYrhPL^5Y-!vb`(_UuOc&R5<5a<q3nV?QV$44yPwZ@ht^0;5d1ee3?OLMU2<R$s6duE+|KjQ`CJ8BvWA+mS71u=rSs{lGwKbSCC?nto|*4hC;Wzf;VUs(@~azKxfBamQ%r(53ktMZ5)>@UrmZhqDJ57;P@48D(f<P2zoT;DQ{f33adZm<RWf6udGY7G%C8DXK&Qi0HAb}ueMVlu+<Ppmo5tF7pOroSLiAcx&arcY&W4I$75MlKyt`%^k45gMXIUGJPm{pxZt4}d&$2}NgECkXFL0_ga~)Y?_Nj4(_={IPh4q@B__JhYV>OYswrdX)8Sk}y*Sh^=5b6w^-E#w`fMn`2oIPblMIuoI11GR{pnU@nIvGk?0L$!fk9aiu7|O_F85<zk_iSEVc_RF~pVD(%7Ki*|*H=rKIHya)$^OZ@%P%-_E;YM*f)JSJ2xaa__qOb*jY+RJ1$HeZRCLAu`-P-wq}px})CTwKS7TRBLfqJ;W3VvM7ZGdiNciOluhOPWM?Uofy$^yp^W7j6>AB`nXU9?;d=Ldfv0l|jf_vjQn`;nb#!%&8HYFe(-%s*cE`qyF>@>w;`uN~#8sL=Q;2ecp%y?%hDLDC(j0u8m@lEZ1=;yrg&Yt^FdTi%j+YH7Rp_Barax6avsg#{gWVt^~4w@k*jA$Fbfn_o@Gm(tBVakb4Q02aw((F-*tPW7>|+!>0ga<k|Q8#(JcMpmS%D3`jvG{Na3*v|l;9%*hBKG97ZRg(t*(A=kM~55tF^3yT%+U+1#}B8KYhq3K8ibofsnGpI>+LHhY}mbiZ0C1Coo^^W@nv*&hXEklQZx>i)6LnQL~jlXM0+K-htoKz8Kq>f=@dovVkmxPAERQ;^u6}J$ug&-TVm$8#Dxnm9+br3Hi)F`Sd53K#eD=u1CHkSDhWC5_F^68+&JzAd#m9PpxKDRzQT(xv|`*6)Tgs#uR64Pzt+fB<L6Esw&SyvtIhz_uCexOxTSQjx05s<=<Mm%qC3lQ=6(+8A%u!0-<vxyE`MN*bJm-<ryeSLXZa0Sgr8#{^p>YXS?K+;BvG1MhOfhw@(fE6dHJk*!E0n^TEeSZabA<l#F{bv3#mAVKdns^L{f*-+oZ3LFG57UxgQgTa+C{Dt%bUnJtwH(FlU7vX9ayiOIWuT$5`bi`!LdfqJdZAMA4<|TD6`(OJLS%aQ1mDVsHP(=-xQHE7tMr2o)9$FD8k;RgKtIm}V9X^8QpAP*-}t3-<kC)%mm!E*kk*Q)iTnOYwoGpRA>cJ$L$ZYPY1|}2U#K~~&JUWXgRWN?-UEc6tBP_mcWEdd_y$0R@MLXPNf^qNyLy0{UmIw@(NaqSwN~Lpwm|<p)^_Rs6h)i)!+=6aUvSHK{8E5FZ!lI4-_wtkIboqnl;0XQs@J#NvsYzH4AQpRfr83=&XuWus$u~;2-47(aHxQoVsxXq<ku+IbA?t(E?E(c_9*h4sX>LbeRPYljfd}|yzen`MC=dWU5konV8MJvDqAZ{0r&(8yqpEfk})V~<@JQYlQ?B4T{@7)&;tRiAAwTIN^=@SBRTLpugKmLR7!GUu2yASxy)+_#g-XfxGGd#Hb?P?$B_iD_I|7+IvGt!h?>I1#J0RyXLMK=s=6pdB5;F>rrfWi3Ed^ofu^6&2N*f&>3Mk_NQIOgpAM3ru~F!zRJM+lP@!PlQ)ivYDL=4Ya}ROAl#kdEt^IsrE%2~_mzMTvL>I!4;$vm6Hk-D>_~U>KY2&46VmjO_DZzItHqm7ic=KP7AnGCHxOqV28=ggfM6oDI&+#!deX?wh=CG09q~5rdVA|U{tJVF}F%(;!+@O?4Qd%oI05Cko({_|}qrR*WlKdH(|4#P*z2P@wj<jr!*gKIH>9HSvuT3EBkATTr{O&{i3JH({{)D5yw4-ow+zt($A098fbjijqj#@Fx>z6#qm;e?i5{IkM>5cu{=`jb>D5xO%t!{!Ha^@gGH_fLFmp(+3l*bG3cTrKo<+(Vc<!)&`S9vU8z1(uin*)sF=ZiuSv5cD`VsG5&1Y%{*b*_L>BCeX-4`veLINlzTWF1qXDvtHWE0+{#msSz=G$U0vbq+8dwQSHOTSPLgFQUtwTpt}fI5Y6vam2k_tHnM&&HF=eVGjV9)-OIsl#azT$Rd2$#QG?Z`~7ibP$0*Z@+&-=b!7ywG$Y{lO@nw5h}zm*<$@{V2{*~#MKq0EVqr3yf%~jjq5QK_`nVG4q&g-=19RREifyV?st?bd1%qeVybOb16`$pvRK)^e_BQe;Y87te1IU4olz@c)`|SXhV=wMF*QV`}?)HLh0rV)X1}s*prZ?YQ8#F=cP<cUJuRO1^db@;~ead~5Lenuw8oEz-zhVPbjcZ~<%|aN1sx$o2$WJeMBEAiZVa~3ofN>-dprnw}a(8F`pm^PbWn`AUgx*u=F`0&xTU@laBcer)IZ#t7ZvuDmRwfsMqeP)ZI6^Re%5=71(RORpBHqR7O0_HIuxtiUrt(QOmw24?RD&xZ;5;V4@{`{d%uLlH$M={3f^in=gJZ^5wIx#3Oa2SUdh-BUEEhw(Fs;x4J2?J(zs)emM3<B{y=1CLTs{nBXryj~dy$G<Y><0hwRrCi{Q0A;v=7AcS)?gPf!!$htTHRg3?4~RrdRf4F(AwN59&K<ms?}`0wEfZJmY!+G8swfsVKg%ty#V3V-sbC0Et+v&uj_v3`4?D=xjiFcCxp97Fk?n^gC%*WPT0{=JCL(nJRam-h`juW;va~uEd}~={A{LpFcomd{y0EZ7;CCc(4qsY4IO9g!)BIhu7Hn!vM%O&x+${V8?AA16g3W>K{$kINig-*Tu&+SIzQ$82bNlzl_=ao2aFC#wy1hr0Fr#gEqX!m)^Fy4v(i-MI_reR&uMTT&TXu_HiSSi8Z{SpDb)KengHXd^jkDzBfE*#zbrn112pl+&dYEnOOShP*+a6x-2}<01P}#)O&cYjaT-FE98qYh2sx#KuBdn*db6o4toSy((-D4_yDPBa|B;gqVABa+8+LEI7y!|@`OpRgeb6;%_gh~$YC~=SA(%r`;S$5Koj8hB2-rM63s(2xrXEzj))Y)2@jU(WhL~qsrAZA)@a}33>qFMK4}(JN`%#FFqTqL>LCtjOJ(#6ErbNvR4pn5k|m=`m<s{+zUxC`1AwoN>5}we+9-v&M9!<_$JY9CYDV6sb!N4DB};9rNjRdqSSQN+U1gjw_YPyYAFiL?%nF<N$~q8XfqMMSw#EJ$g+s2<-7}fhX`fzoB7p*7#XFpCU`BSvFd<zsy6Id2rLSu8Ti;9tPN0Sk1DCqJ=QWOuJTq(Ot*$<7Dik1O)cIwFo~rH{@4_Ddv-7}9R7>OTMYfgE4O5Jjb5hRAGQS9=dHlAGwwO6ABnHR5JdoJ$zBvE>kQP|Q-?NOB(iZ6G=pYa~^9)~jDY*t=U$qs`(xEbi4}fFsj0^qa6;%EW`Ab5oya|aw@=hK~kIFn+ceJ9ahRCuwzNwx}KS+Pm#l`=W&A<&vvl&2=RqR~BnOEc-{7EckNzPL&w4@^RGl>741H%rGkTP7#^NFux08qapU#(t|%-uQ%-4&8*zAEA_#gB&}11hYNj8KQaG7S<(NzqSV6~l8v4TiR>Z7cx*m96FzW4_cf`T@TI{Zr+*JLN~H{X;Rf+&)H#((Vo8xsY^7jKWfZBxb2r!Zjm<Q^+y<Ol?7**&JVZMO=8mCoq!(oYqC~e2*QMAnkT~#+UR0ZoZmcI1g=lT^6a2kbMIUeM92Yn@5>oOGeSRS&(sSP3wNMNV4MrPwgXD`l_^E0P%C5iDYV3jlRJxHM$2%-P2&cG+Vo(%c3VK4}U;Ln`<kI#E_RLJG*{G_8V6{_@<Z!5%2~V3^$;0kwHrmmF+qHr<hoXkcg#dr#!BN>KekZOw(3<rEohzj{YU+H716%t@DnQZv`+Wo1vDiN{{Sx(S0o^7tpSTkY871g$1M2PU`aWqncDeo;oi2&pq<iVquZxS|sUH-^QdU@MwW^)W4wS`XyFP?j3=kc~THuTAz1oq&AF9wXD`KKsTRPB}fL3`|pFtkst@t(A?BG0x!NINY(l@LdPJ?|1^FjjmLPRBI=a0R$pw<3?9){jD+3t6S}y!q5=rzrHRh8zoa|rw))(l2znD0cvn=c+Md~U)?qAoEIKRv4DF_kld52GAY0tgt*On+K4@ndw_^fZ<vCV(y7mfF)^l5^RNWeD;V;QDeC7F&!in70eAn&@#9#^g5Y=fYOtXID0Ke+p@cHO=lX{_Op1!tXec)^c?Q0|G0Zjz_pgWTrpL}x)I6FhE?Y(t&hN7H+8i9dCQ%}oQf@6*x!RilbE5tb5<VFsJf9c;UR<Q<mt!bDxWuK!6DMhtPdmnyU&GA;|sO;r?yp$H3TkXXPyWVFi^Gl5(7+&qUjl;&T7`!+dIi(y~4at!$7AbD%DEpLh8K#Ef>u#Ue^`#ckk0j}zb~PMJ2H_Q1fvI~d3cyj3WV$%&y{~Jx!2>8j%ea>r4{Twfud147df!CoEWt1tI{D2J8oAmxT2rqyN7%W>Jdp_4a@W3i5N_I6H_%j%pWZ4C^~6(^eQ#OdI%;#>4xM)vJQIL`a^MG~cqGd{nsS{@|28o49qN-Oqhzz%vq=H}E1uOci|P-w@&GqDc_nTt*$@!-92rBIfW1<HZi0zc4x=P<eAbfdDcXL#4roGkDzKnUZP8#b_FcldL$b|2Sn_D=9I0$$zwSM4X>oRA_$yaHROFNEWm+6o#aPdG|D1UAn~IH!VXg&gq}&5b4;#qB{wW<j6Oh*-FvM|`$EafD{_aX<NS0z;&-qP!t`Hu(3p@VY30}we_12WG4GdpTT{ud5WTPFnuVj1vwK6fw?F;~8I~V6kWosKh4A%tE`-A0C77<lz0y>xw*C&M$6K^{F?O4vsWJ93N>rm((>m3Wt@MZ-c6JDV+xD5C@1||<0z3dj|9q-o=40z@=<lvb)Sf`(pU&k1U=yPDjE@9BwE0Iv{4c~s(iz6>C65&w+en6DQ<_c0gcw;28si{~o{Y*`-#eB)>LE?>2hG;pOT7LsrR>T8en6O79ig1K<=RpgLSH6F@w#p@s!wMNA34eK?0pn<=Qk96t9m=l$)rjIgzdYc{(x6xc^V$z)IWE1)Olo!S`aFKn!sWp=T=Dn7abOjEzfT;2dh>?qnObr}(Oe<weV1>2=GqC$Tw9QczTLp{1rAc5-j-5IdnwS)z^Jg!Z1{1G`&L_7Y=fB37{^N6{*79w%P>3r4}iWP<Tab;5~-C>_Ql*TF;vsI{aTowqeZawt*V-pj=8S}eL+P0243@mkX`XdU+i(dgONMR55|C592d0NXFR;u<q0}bw|qr6Ta#4fs5+b()D?N$jaR>J15>!$G*#MdsOps^tRk>=H<TB|v9!q1Cc`T&LWo22xdG;ykxa(QV)KjaLJ}G^mCg}s96mK$$uqqoMrii9whP%>k+?DxvUuEc2EBA`XAa&>w6T##&E@YwL}t1KZD+OEttRVZ5+fAp`&|5ffbWc`dWDUj!HA~%V3!ujtOcD+^iiV{-%3`-*Vv+%Re&<<wVbDnecH#5Z+s3S5O5PCEUq|~ywNTI+>-WVO|Pg}+2YPeU$lY#CzYOOn7+2E0smWshk`st4)cxlTE0=%c=LM@4Vy)LKTmmESIde`P5`G;GQ1jF_)A8RAr5F|yk*3cU|zGIIXkFsG81#gYRboiU&VjxkU7+s{^}Faa<KW3adSFWbvgOO2jEV3`VqER?Ia3@9OKv1%v!%I<j41v{g`g;tQUukJkVAWBk}RJ1Qq7aBDG8$;4Sjij*+ID10?>sD$~Duet>9;SLF+*o<hss1->uQpdP!<B=$SzD9z)m2)Hvz<Achb;f{Bh`Ky@;+hKJF7d+|lvQds7X6@H8(>wKX;W-e?VYFroqC@<+WDw>kAL}b;eDJ+_+!T|tC*>}g6Ji7SqDc#hswic!H|%LdHm|$ggHs{{=ty;(pakqrrd-RXxnfE+(W=VxY%kDH7pwWIvU+$t>EsiAa?Z}s--+J2%;8~)sd7m`<3MWWGua)o2g^7;1RYF6J-S55xSh)_+^K{kja0=m5OQXi_P2swx(F=)u_q}VCMf;U8O7G|Z&b(|{sZANb-FePqA(z~M6~q_wCHdlZO-S)rfFGu2#EXOgBY+?>5RA{XxnhXY3ihjzEF+<*>gUsg&a;Rt`4u_3n8XnAF3Y&);hLzQ3v;$B5x(Y_3X3!CykGphf-S_h(#lbg`MJoj8IP&><zIM9A=M{Ek~BQ{7IW?vkcO{5n&PVSPUEsxMV7h8DiM%ZeAo8V;n!nJTby~6c$S6X7zOGv|R8ts%N7h@gxesD$Wv5cK!RLakV%vpJ!FU3%>!>!>@W3*b5TnJk*xKb!Pzv&fz@|^4HDY0$^6a+MI}FecNpSJHG0lHIFSlSN}1bv8%Ki;e`?C1GL_S%>JK2+Y50HXV5r|eqRfx@JIxyblF7#E@FZ)T7uV0V;v+plXoVN7Ga~c5Wa@A(C6C-9aWxVyQxpI5+^&KRL1(kFsez+J*gYFZiN{@1=@n)V}-cK*Mo5|MyMCm4uF$vp#V+SDVp@DOzTCBlNc95a5HXiD*>T=5^m@7a|>(IL2@~nxA~kldPhS;I^K=FUWU~i*t0$$B}&XFH~vkpIUUhixsmrpm*nv7cqgSs#_X_;d8YDCO~lQ5aLnTr@(P|ymB^3vj^<eJd7oxDd4wURy&3c%qP3KeJPBRqI&Yt5Ixe7Bldng}UB+BSmG7`7zoibu#?Unpa?Q+=PqG<}Azn=wsH5DK+(KpSqv=~qnKY==s|0>{0dXH5s{)5yy9ao7sE3s5z?13+M7~%EH4AS!|2SDix@lLg@bNB2{S!Hp2(S~s9LpYQGr4G_3G6S>l5Ai!>^<dJ8A+x$^i+HX;egq!h=9K!_N=I0QhRxs^gKABXxxUamlK!Ud><V(E7Y9pk6UKz!OgivH4pE}Kh%;!2O02MO0RVOQFa8NLlo$#4ZRvsH5G80cfjcvx}ul~gGN822!dsHrfAnikXQ?mS{0I;6EeHJSu2NY?@CkMa2iJw&DqUuD-_mT4^_pbz@;nOtSsv*llhDl4iYF<Vci+E<Nn_j@3pw{jIqV7#I=oI^|e(+&INBOV5JisxRHvJwpulPR4Csy$I9)j56Y#U(`fXV*3t+oLql*MBH^@1YG-VF=Q{Z})e_e<X=YK%x7hp!>Ct7f%%7lsZf(z66|#;(0Ee+#aTZro)1A(0Nm=+HYX{M0uVPzMTy&fo#1RdtOuZ?L(Nl`ZWwR4o!-Mo#*>MEZzTf7qyg4}*f-r58425R0=0xeO@K{<AEnVGakR${gJ-uIsH<Ltp7@F96)t;e1b`Uy|n9i~po6HE(PDS4I-Ay{Gt8opo=Lvd(;j6E@lBdgEUGel)`pj%kAkVXHlGfxTj@PsXjk?IJke_Y3QBDg`*6uvA=1q?vJEhd!K7R}mm}$Mtd@p^{oIf*xtd2Y=lEXakuElNt9iPq#sCac+14mEsAIU8&KfQm3+yRFMnW)&{{{L~16P^{O>?~h0UkQrsV4Z^V3n60IA4{Pv@*u9PEjCD)%0VqHtCYu=3iH>ppKT4*F%1F=1El<D*!V4l?^@rCN6C23R^X#{&0>?J;7z0J;v*}edMmO1<rqFuzccWud%_cx8d|3hDYi@b=03-U@sI_q8WjsLOnw%;-qg9q|7Sg1TVQqQ88=xR?9t!_@zIgPLlQiKZXAr`z-Y3%lkQgCwE*rzj}WFV#iFo$Csn}^{y>`L*!|YIMln)F9YQivn!&6FuxqAYOSwu#HcfZ>#ev5nPd9UIy>d-x(3q9_1U3R&lle2@jnf=KsJ#o(8-@t_uUnr|ajQ11fK$_SOyU8J@X9wSIus{5#?Kj@`T#%wXn0M)VNy<{)RlEg;Nxr8MJTw1UedR3PMv#B9<R{jC#x<6stZVeD%>l(H516bNoV6<|0z6sbrF~{L7<szKxYUYR~t@)j8Kg%AW(mR8NUPvwA_6eR)|E+1f7KPq^aW|{S5mvq28!hW|qWi464$FCW9{%U^ocjn4SyK(3z&uHm9r-dFDQd$lI>L!({}ZIA*WRri+gDTASPX7&G0>EAdvBiVxt*UgnjJJ~g+lvd3yiZy@`bSta+jxLXXP>n{Qx3RVbrz@<n5!=ZKVbVANMs7nwAz=-o5GTc1{X6}M8;^6fMeM<2gIRlMCAfl^^E>q#bU|89PyV#EF=)8#*e?k<f{b`a&O|%NLx0;YZUoOc=a)(dvZ(Yab`$(xRDq$mVYom;{E~db*ED#k6)9V2|%rEQhb3jM5JHfuYdtNyUna^1@Di>ne8*|!O9e@IcE7Qi_b7lDP&f#Ze!F3?1W_>YdHj-2?+uAY1-@aBe^MrvCJI6e3N#bmoxpHoVk-ij;0wBD~yQKZPk<EFBKuInLtz_5;Rnyy2;#Irr89O<(C%&W5E1lavf$RDMV=iiSWemb^Fue@pB@IHH?U}e{9|G7Oi1l8n*)rne1d%MFM;^TEg$SJ0LU5^(mYZkDIiF`}sbwi^oLg;q(>ZRo>s<{hoBJQDq1V+>9uPCSc+L3!R|gik1%rp+ov<Ez#PstmhM}bAIT8_&pQ)-PrQ%z+L>;c6K0oBdr_D^31s$&Rsbwy&YJTYVx1RjabIwlr#8h)Tk>qYRM^2>43N^q^Gt6R+n+@ba<TwY`G<v)w^xA2zEhqUOC`3b+V}AS}UM*aW6ID!yYj>j~m18zI=%(AN*~~%@5^_)9Jl;x&>_Pf)xm}2kqgk&kXAK6!3nlsFt8vn6o|+ZMy%d;=Y6Lrlte(bkJPJ7*uQ$jghT3E>=Cu0i0eH5ERHJUor-vxz##mO|Q@wOba{2kvLCPbG)LWZCfN+)~vE93g_zrs`*+?*_1iV3SJPMU7ROMhufztTTW#{5eRGs~&Vf}&*2d4$aQXTO)7xL$_4?wbi@N6GYjJYcpFseWwuO~&}J#CDf7I?Zut;;dykBMdClLIZR2C?wy0H6sDgU92Ll-`f;>Le;1&YdC|c3g3mJB0m5<}x8FDCywU=<I9@y!B8a?Ln3rH84vnzB710t`dDGkldf&wQgG5HbFhSG&0=w?``iD0~`c~y3o4KiL~3B<y{PlS+Hrui>Y5HHzX+zQfmM#Eil!)EUSRr#CBQuSrRfO1o~Sto@4I!@IpefQPJHX2!agK3r49f4KZ+5m-SpsEXcy(s8Y#cVYR_RFVYf>%CEvhcs)sYD@kHJkBh{AB9=Qs1#~xVPjEUZ>Az$CYXCyEoI7!A2R)<U1`c`VJXC=2`*ExEc!oeP#Ytiv3le88zJHLc3IG%Nh>cQ17~^>*E#~`4*POg5(2=gsqeShT!mV+-AM8oU(uWNWGcw92BHCKPU-}?=hKEFF)25lh5(Feb^S^db{#(;5Y@pd+<hH$C3?|Lf{awtBi0&h5i#eL&@pepkq7RFpA~HI=KFUB<criJ=G837qW+Sk@8iz)gy98on?g3ga9BSV(=4d+#s@0Lqif2l)K+oWT0#TS$(Y*i2h6_ZM0Nq5ywOW}v_~!s?(dW&BPyNG2@?>{Ip&h(uGILZ8mvoa0!-9Q<2SHhkKK=*w`TxwlB+xNVTTNG1xsLTGrgI@veaR)Gv{|V=EZJ&bxF?|~w;4&lxFL`gYc!N#r(Y$_Ym|7@56nLx?qEg)rephZ&l5?V*w=$4VDvR&Tu3ruqcJ6~FtymQh(VT+r26-4B5q5FC=M-wv~*J)Ac82$%>JREG6_2)picmGp*tB@PB|ezwJ5%zSFM11%q?US_B3+62YEr%0*OF#Svqo0=${F`MLhCcQ3d;<-B}KeIXYqjo67@Xx<C$13z_6AiBNy-83Frg5;e;PgGjstY&R&le#yz}2-kI_lmw@xr=_i6vdyQfNV!_ZD1OI12Uhi~4e6kG7;0-edF>%%ODz=);M-rVKKU(!peY57AcFFd@SzEhO*Jb*-x?x~Y!hQC4ZNm5U9$>z(~X!~rRd$tp6%_@lC^_0$?1hv^d1#wiEMJ)KK?&PT`r)UKJ^!X2jEd_9-ks|!9f1@$^M`V5GftLJ07{pBN@Macb>swmK8Rtjbx)u>`=mF^picG)SIPKfH6C*0U^g)#=K-P$}myq3#UIZY^^9hX&Jg+?s>L*+2tx(+Epf9S8Y3+fY?uCEZR-P`u6$_5B$hTH(<8f5W)2%4Kd|~Mls~UNHEnG#+QQ{-y;LiY5cSonu7`z=z)-hx9{{P7GH*;hdLHZ#!z$pEOtNv>soS530PS`H-IIiu3PBy>cKD2OYA65h0g`QDPVk<iU8u^^h@N?hl_1EmJ>1$@3s#-DUS_SV&m_fq?}0U5H4f6)M9-6BtQ*km3~X!Y@Z2*bR!9?FGeyaq0>RMaz-*66I=AcAaD%>68oL;L=K&z*JwbGSV5BmS8=#~O>rC57<q7NK@y2~7YGRj#rV%zBcx)UhFhn=lQix%W}8HBD)*{=%}R{tJrwB-VMS!%?}bKqH6&NWq6U8*U!aH0^~9M_19w?JcTP>WvYJG^UB{P}GGTJuRNC0Auyf@93(K(Jy<7uUU=h27Iu`2R+Wn9Ko~0o1<ZJ`za8)1~in{O;hpU5_ktEom-6Vsgx1BLtq{yB=`)~LkGV&~7pLdFtaB$vENA(}8M|m7vuL^Rdf0|I49o_p$)m^jUIdDfS`Y!>-^zTGLe`SsD$UvFOiIdZfZ<HmQ4b4qX_lkV^6Y3zKJlF#rS5wkTeMtf+HqE(f;`nOC(*iy#8qBuwDxHkZdg$+PH(M49HLN;de>RHT$_U}d40T>c4=B47lXXQTa8SUr_KUd{nolw2G20e!&I$CukMq}iEQL)kkkYcmS;l9k!ykTBUYmiEP7$x@2?;Pms&^za$lsu+5z0+3kv%G#nr1Y}7=4cK3u?o=vvf&Y0*zddkvRyCM28*`iCi_1^<XLt+!pf}j_9l2+@KNLFa)iNa*A?CKIY!%vxr1up=4jj5AO9+Jn#r7loCiod#>DXbwCn)Jy;?1u=%$kbtibIr+_GiZZU(d@vE51ct5eB{<asWlhWdv-Nx7$C*?@MgO6ovF@~FzZ37G*l$+h%s&onAYHj3M9(mYNo=QNJMT0w$c)m%x&)#OhXk_-DNDg2Ra8n<<Pi@YD(fxNIQIj|uHI!Vro0p-WNi0zX5*NOGV9W-Uu<-?tl&@<#CUi`fsGgxR$H@gLV4|RzZQaQR7|BZi_s?WSSWOvjqCZok+h@A9*bi-lI%XZ!cJ#b|R%k~Yz;@wNJEv6Yk{Wu;g%eAMZ=6C;pR&v328_Qvi_w`N?+O~hj!6{Vsyl{X)KU#E;WeDRFhy?beD#0P&4~J%$0ZJs(l;i>N|iVhe7tj&D71psUJG!00z8YKcZ>>G!bKe=Ykx0-XV{^DcTy<CzQClT-U2kyy4$dF9L$M9m&Yo}LcTro?=8d)uuK4vXuUgzBrESY;o8#q#Ekj)Kit!IGVkUO4_W!Z9-~d^7?3>_wpWeggYFCm@xW}NI6a`IU{D~a;8Lk|>ON|1L4Y~mibm-pG}Rtqk7R(SsqQl=1OJarM({I$iFbBQyRQ2dU>E737?xW_U&FlSP-?0C@}r8GE}~3Qpf|tW?$!h!<)bvV)GDX7^Ad5Pk5*()HCd(8Zt{SdOW-vv@0tgGgz5mgSG6HsEF?dfFrB;e9X=!;5hN<px$|yLmoTO#c*^l5K}d|T3$A=}9;L?3aTQpga0Z%@B9W#g>OfJo(XGo$O4z*Q>zA})#4@a^Rxa2{=V~#m9=XRzhUaj*^@7!e3gFB`1}m=}N!EH)0;s-l=K+{fkWoc-=$J43aCn3hEbOq1S(oYs4rMWMx)m=94f47&3%92tSq-Wkc5#-mj<B_n$PSw@Slofgj<rewoxQWu<R~X}=(yTxt(H3|6Uk(2)vAs?-{z*^`2A?=Uns#AEqePLj(2f90$ODRAz6^@SS1rQM<f*Gm`4;3VkiR$@2%wU7E+mD2BTN=YO$AbKZzW;p^q@YC+>m6hO*;LFvwMoN4@Gk^eBYv0A_;(-iYfrNRl2Vn%vB^FStu**^x)hK9WT&YIoFgt%IdQEQ=F*G9vtRc_f$63Dr|huA+kh^Fx|Td|9GyrP9baep4^dKo-Kn!`7LdCd?x;GZ1S>AAT*5DHAbzexDg^o*9_B9#$@csX<#wcr<fnsDGvTT!V*kVV3D=9dcZi8gqWP2gPFx@Jj}%8V35ONfN0sr2<dsx=<E|0OQM_3_1t3*Jf#II)ioyOEdX`%$HIr!%E1t59j`eS#e5^4capregP1@Wh5B?w;L6}$tnBDOuOV%{=XfRMBF)tF~LvzQ${IAJO!}>u5NuK9i_In_`gXaR}4~rLk#ES<D}TxcX1j#awtQ+IK-*$*H{y?57Xnc$<fs-s7lDm^)ukv^9wrZGkN5!>*!cn*Iwp2=2SQ9ZSr**_sJ<d{So+gJj&XVh*u1UB*yVb7wjQ;i(3XqiHcALkYx^(t~G?;e5$RCq|3?q+_0gzPL2`8J2dlj>RFq1OR|0L-gNnyG7+E%iTtuJGxuzQp&`41kije=7A-T*`D0J<OLA4S;WuxK*dCd4bMjY5gPjR#DogYk(E7q;KVk4cabbo|<W@jrffQ=U4J8^nEf3a^>Tw$V!z^f{9$Qa%!Zt(Bd|2wiCqculNFxKEX{eQBHsNE4&d;1c9VGvW{;3f@;7-#+q;6qRg&{xMZqYmnAserXP^%1Gu3~a({Em&`n;ssfRvAK_AOKA(s{~?y2NsxPEF;h8wAv&l5o6fi77Lq`(TdTMzAsFi_Y#?TR&9aSpeX)nP;egi+A4X4iF3Mi)N6o|k%L>V7yhXU8|l!)$<UH06*8<98kUadv0gl~6K)iY&;%(>k;&nW!7qo_9$_^Q*YM&Kf5EsHVyN)J%&KXN$(l_Csvi^3Nd*Mc5cBP3d`rWHH-e+0Hz4X^gMJ@JdMBA+?vzg|LR%Ek0IMG|e5Snb)#;^FkQ!&Z1DJ7NS`5R61}WuZO7~82&uj5J=hDL7-jvtz2W$`s<*i#sbL3cE62;WG0mmzI9q*p0Ch&E60JhS@hCb(Z%$C>lwgAVWNZw3B$Uz`ezS=jC1|r<o4V|8#Z=U|R7QlsyUt;$Lw261JX)PA|H=h8dx#Z@lhcJMApJ+(0#Bi}kD5D&KzIAZsxMooM-`B$aQC;T?gA1c6r)tc+`qFEQ*y%jg4g4AG<G@2yU<RDCO`PS(z(13f-Py6eZF4)W8?Rch-Yr~(rbIjU@_Gk(8Z?J{o8AnX#Kc<@l1a5A^waNAv>n@9qof<TDfy<%#1yAe3(P{DG-XOWDiilhTyVRvK;$~|zhrel;s!?`E$Nb|5*A1!e~L?|NeQ7|++Pcs&W{pvk4xH<ISoDJj635+JC5o#f+0xd3qGj&)d&0r2+;B;<h~<|8lcLP^3n8mQ{8-LpNb=zPez$$ZC@>K>96tI9WGx)cbVE06Q5Gd5D0<~ZkrEy{ej<P2-NiL0kbZu75I1?TsBN#v;MZM7!ipI-uOz8m;-M`amQ;dL=m_+6Np0hnrmU?8AL{~XgSGMbp@hJJS5ru26n~PoVUkkL1+z-QWK04DHw4^GF``58(`OD%WcqjR-TNAYU1M#9hrX80PwS<Jz5BJ@kZz#?j3SeR>^Jnye0iy91x5Q)V^Ak?D2#rU<Mu7ud`$ymlwMEikkd)dyWO3N6*a8>E>UN7q=&=hK!8-6mFBWN6F4Zu4K_>AD`BY3s})AGj(3*HF>)=!-JmE&^}^4)L>mJ<0!2|nL@L}d7GvN3WuQ#9W`}U7zW4r!anA+eZcy>nXeJXPXVY_r8O-I&TrLyi?gzY)Kjk%+%2J54;i7s*2FeIuH1YC*91DG1<AlwEDQ2FY>;%dvI9qAgpG^-6#-2J?h`?9bi&MqVKb8+$GWwmdK5))Zt=`BwB@=bA%t!gB45RBQiTlMOhUdX`Afb=C`ab=7V~AOOUv>yh|(X_vbPC5f>P0HhO^nV--s9^N>gSZf|{b9Ys(Cx;vQP)?tJm}kat@BgT41F&=YcvmY*vw+L$Awit(tb9}BLgbDVoAOZPqV>=dRbEUwKxLRR}@>M9?}OmM^pGV{shqo($F7#1x?>gy#~tp10X*JfgK$xj?BLYEN*{m2deba$@VupnA%^s4@O*r+pa_lGvQ>l0fDgiEq<>1kj}p$_}VmRpF^NDjp(EG>=@dUi!gC-hM;uXStG2{55){jRnrB!63{>%tFFA$$*_BC=n4?R?RM&}4cvYMd`!E-<5(A|xk~znBsUVI<6NaQ;c{Iy5#`0oV`LyN)Wl8fIj1_JJ7K){a<GPKZXgY2kA;YS>9lKgqCL#;GSVQ-`ZFJVEz3f@mL)xyR`B?ntQl6DUSZwW?6<mA#O<IQJxoE<1xqajag3pRn*DCt%nDpqUzPj~X6+0eC#bN7A~gI`x4svDvANu%MIeeX8K^R_=y=*#sQA5As9etx%(JJO*S1-h&!|q(IO$l}D;#KBq|{L5f|r84zc+kU^>_`pQnn8xg6;Fp0m{ze4lrDeYKouY<|3x-z@riEi@=y0}8=Ld@e&ikA&BhMyk3x0aV=mppH_oB@(xTuyToY#^k5TgeU_3fwgkMBPMlQvHt#U2tSc3_{~siqqn?YJSh%>!U!NAeSJ|_IAY~5_jweLz@V;5`{LkeLUouJJQYPYs9Rnw-36Z%zYgewpj&0zNMYq;s+~U7K5DZAx_PT0f#d{horAY<dvTf<Uz^|qv$Wvp2aHUXnjLx>U}&ideSl-?YxzCC~Jv`Xq>0@rwuBCjRs_R`waTKQ-Qq!dpMn*!r(h|#t7;<UmQ>HW8UEam<g&dpGq6QrJ?7yX^`WSm^C7PAX8yP)o~gYl59x1=`x1!pzwx@(Efl1W&u|5{Z8(^Vd}a*ei6;3X|M$UYZzfhhOK}(;cZS(CV1iB6e1pkY`K*CZGx5P8(*EoT|+Tkb8!TfMeP{&GQ3G>enj3ZO{laon#ipi`$4%-iKX)}daV}e#i2|CTB6jU;2I&PV9Dlz6z41v=m;VV^)4(FhGV&b8{(45UKbY-JC@%%-E7Cut(B%pAymFH4^4*kmZC!j_Bt}A`V;MJkDEfAGq)~JUXdkL+fjSyBJx*Hn2K{OB614dx4=sSRKb>r7x}9i!?T^~5=xK9tqjChJsd8yVUDMYjTzCGC5%Fx$M&>wYsKp*J_8$m?=ZopeNO-~dmk98`Z($iApN-nDn@==`j6?&hwz)`atXaa=NxS+)!D<3Q^{RyOqT*bS%q;sfEbr1R2pOe#@sVi>nwbj9<ed=QCkR_G?!G|H(S?3OOkIaUsbCSc$*fqwJKc`-h5<52AMich7Y|;!wA10Nk}(dJ#4AOPKIbyUAsU}0_$TdAerH)`8G$QilaZO)I%{^x97kI0sj~PQ(<R{`zP;Ifb+D^bH}UN_)2p!iU%ZsK{eqAr=K|90-`cHdZPUh;WGh<RDfhU#YC;!>^-{cwn+}(RBY=&1h@vx&Cr3m57C(EO#Bo)9jDU3omB+Oht@_g)%y)S4zr;p$)1ySKqGl9gi>78YULAcP<Iu(2<y9xpr}0_n)}Q`pD8R)0EZ!6UI1hOS^ycWvMQ|tb2uHrc_u_?&=J0LZum4JDQ^m=(`VT;KKDB1`w@&z#tRK>na<-!dfyLinc(|vXb9bTP-{bbB}6(xq_&71AkRV;69E792%vhNFJpu*nU8|WI?jIt4PrG#h0B?{v2jjAeLZY+1`&OPETovhkkOoxMu%b3PkV0Ap72>f!F?>N!2(Of&}dL0Mo8og;|r$>6&UvGTIH;diB)l^tq4tqG7X1(?mo=Ym0E}^t)et;(@B&3#*ohF(E6Kj{)|)lKlBGxMmwja?{B*Q>*#ep`w($H8)uC2Ieh#4b)+yxNNYQN_qRUXyO)d})hP<uhcExt2mbt<q_bk-RhUZpYG`;!h%^Wg7&;F+4;~JV5D5@QYAb!yUyV(xebqXY)=GyK`hT779o=Kw8XtWhpFaAtS}G&7P(mu-(mLOh@88DvYVDi<aLy-V_1KY;cnj&I)0?W`u|XSUv{lmR8M%csgHXJ3mCQ;CjRDE%3{&&iGYXK7{(2fLx<57x&7)BbWmL#gO{j#Rx1yWqJ+DaO0$MON+e*Z!c0Hxk7(JosA4ye4-h!L0^I@P36I*t&vOjQnN9X`IiirUM0RP|LP=Mtl9zTQ>=Z;XASH&(7qB}2mk#dVeNbf4WDABrqRmk3^AVZQxNNOz7b{di(V2jJJ2(g5{1K?~3OleXm^K4iSkPhENQ)Wx0zey!ai2Z!BN$O5o%!?<q^|;7Nf3`z*MMCOO_PY|CrBX}$)Gxn`;08toy~5C9s$}TD=jZ4T@=XDwnaJochqG_p88m1d^4CXYtpx%^NdWtiyaH)|(qf#uZ4Zr=0SCNBSwS|0P<x`m_q)pc-&QAC=FI=`P@W2K{^O9J=P@e1t2UX?8CL`2f%a{fn%961fz%#kiC}JIqAStX5c8lkHKmwX(cw0GFH=5xs!%4#W{-Y(D&`P?A47*`{CueOmc8FD4YQd}AUrgX7osVDNRdw7^R~_31;YMMm=YT1G>r4p@hj!>BjAbma{oUF4+wH)eH&0krV|3a8h_!*wC3vUf|1*>H`G8N5NCe~gKv>?BHi0Q)*Z@kg`DLs#Pmv>4DrCWkX0G>F|Zv7s1?p_42+tItYcx@2QoCE1*r2A<XClG&TF43l^|*!&6Xc5zXPRO>R8(Tb1v(9cJSW;(HblRA!Dpd_5{Th3Z~?cH!<71s|djSZH$?D3rPaxWShjF<%la?g-D~kg(cPWaR;wN3svZEnScVRVHtH2L@fa{Ig5d3fSf|BTP-<Q#22uYmp;*<8PUUa33cdPh!v)9PcqALtH>My_a9R2@zxe29bH(}>4px*HOjxY)k<-fK)C$q&!4BrO~T!nu_Bc*&I@2`h+5<aGA#{U3qB|k0-QK1K+*zu`Ofi3h&O&G(0gu`7kRRyz4G^U%@6;H_3gxE>QxPP%Yb=9uNmK;&td@3hM$Yl_P(2Gc+RI4CR1hMqmQC5=*FJEAtDU1JTaQ^E^o!n$&qIG9_<1np*Dl}5^4Qfs_Zm*g#ZLnR(P~5u%tl3cFk#K^yLB~Mn&iSrNcLjEo=VFE~n4Tn(mR#;L}c-8^f}j+N|0iVkI$v`#ez)-3|o&Jvl)s#2$#5x$0%y7_29lp(q=}W-Jh<iPuLJe__p67`{ZffdfTbeQiTE_u_UBQq~{W*yTee52{k5Jj8OLc^mzuL{I2eC#J|xa-IM*fg~J8MI-ctK5tdlU2w(DIL<i9MY?95HO%RrAeZQ^;G5?@mVzq+-LAg9pBiSN0_mYroqa&y0csjPnGa+0a)QC1zgTzpL=>m0FD$0~an?@B)V7`>Qv#D{<L<8Z1O8x0kRPQM*;W{b7jGBRm=^{Qzeo%AbT_pNyYUa2rbmH8c`<4(;Q?JlsIes8L_`<dKDWb^k^q(<+TQYf)e>M3i_OH6UzETn!^TdLX6iWcc4TT|JrfK6!F<C&5kI%_<pd&64@-D|@)0}P&Q?>j>=KQ6%o3Rw@@xC^+;ihZ7>`bash(kDJ<sLtcJE|IGMK3VwgqA1L9d2$v>AYH+U%;V`(RE=v3Vt(G3vwpy_q}3B(cdDa2V%g23xahMC_r|CC0T-4B9WdK#I_E|3S<ZQMw21Lo8=o5q%KeHD5x%*FKvkCYt)f*Wwf3Q^7wFkB6?h<DM^LO7Rt&32>;>&-ty8e<xU{c8d++MZu>%?E7zBnu5Gj3Lu-lJPXi_u=@<arW7QRsT8Y}AmtFuO=>Y(HbxX9j`}5FP-4oz9XWBN5=vIQ?V>+3_qX=_6lS9{=^%;FteQiD?YQO7ph~6JHd4UkmWHY(zEV|IOEdth(y8OC5Bw2C;i{p8l6ADsNOcgg49>L3XUr^9t_tBSC`pPo!R#sMRuv76o2IkR<>S@eP&958-#F3xcLWQ%NbofnL*FFpk-(%~wt`hihzz)MB2db^a!41Ki75Of%d94)M2G0Iq>au=Tp){O`JL|j9!K;F0U4QoC|>~L>{i}_TD8tM6m^2XsM<KxZ6YA#xKW$Y!&+z~Ikr(lIi085l-drd=)z3YEE=V*@o@Q%Z%Z;?FwtjlA8(5y_np@<IWlTdu%MhmN+o-w7PCOPUB{pBmm?@Bk`)<CAuWoa9a*QlPGk-M)XMM!jORZzq_DT<f5aqKr)TL%GRt3KB{FZw{=YTHaoZm?5r8xuf_30+#fjRYB{y+m28<P`{sj(Oe>c)~N*4-XN!J-nBc#=3I81~ROylkXXY^yZ3uk&<18oX{g@AQcXW0fj&?V+lA$cIk&E-d#qlN$wo1r+2J6;pF2IW<RLJ}qZT73~OYA=t+{@B7Dp$aOHnt)j+ymmgiJ`8w^^C|*MKb`$9>@{IBFMv}BeTrAU$;m8#O==EP3WS%_S%Ai8uNELrnR_Xv8#ps+w61@ZN>#ZPWKj!ICRQlp$cX*wih)(IH0ua6vJQz9?@eVP(g4$s{lImQ=$9MrOlJ&f<K*Y&S-b%VKtD^;to=HfDi^CtRRAgZ<ROC;sJa*}0t=T=sFD@l(a~rJd=Jr@k-FgRD(fvj%M1sL$11pRTH73(rFFN}EAIzxJB<A*<sDsch?14RAJ^K2!fykzb8hX|79(Ks2+Uyza*qjw{1r-IJ#mWXhvEvNYNGgrf|jX*!{={+JJW>Hp*~CuWxF529`lfJM>R)Wan5#Ees)9;<vSz=A}4&zLIELmRQwp}QS*k`nCl2&Zet;nhB|Rv;?i;F48exebG9kNB&~5*?19Lp!mrD5Eu1;-{H9&5RR}ZGHx&GN04jEz4I6MtQpf>>4BDO{ap(mlb$EMML_{L{<55+GCer}g0L}oDiIJ8u>^oC=G`<;Qkh5^;L@R`obAE8|xUeHa+dze)9NV{$5fh=NC<+QJ;|U`|p)4*F%!qpWDdnO_7?H<saESHmGyNlW7NLd7T%5G_NCMS}_d)(HOfw8^5n(*ekiY~ABrv`7Gz}OumMJ`KUY(aTDhu8sxV|$Y5%v&ABy}&`XWEGt^p@IHcYc_W6*R^r7(f&v7f;mQn1Oezcf(u^e5-aGN(rA?$hOfc5trK;#HYD2g_(^pBTs}dDn>{Hixvz;q}Q(VH{zZ#5ep$kB!qS{d`2pfH(LwMgqC-(@Bjo;Z2oYqG&Ub1h>Yn<@LZANinG#+2{TQY2sr{9#<BB}!|v8bV{b#Kgv3G^B)Z^GZo=S2xI<RxPrW$$uL#reH3$F(K?Z(->|k2ZJ);DfqiqlpIgl*gh(5%i;D7)O!4%DR1q+1|n@Y{gNGG_SyozZEPZ|?s(32uugqG^${CGa+up4j`6JaXjlf@1MP!J(fu)u@e32<ZMr+k>`>5wNqEv@|iuzK|I?ZLR5`NfIQ{V_pAR0$#OJ%1c2XiyIkL9Ts5;_jv$XvEWr(L+h!!J6jiu++im>Y#k`&xeKy!=5vS-In=;%Fir8^<j3!tQ;0R6bzB%9FZkBnh)O=^mn?PTAz_{=M^|E93;7X;%NjC8KUd#;0p@izl+1MyOxMYya~ljiVjUt$Pt@K2c&w9gkGK)ny!^-I&t`eL^N@bNjO^)wUyYMpjwR#RhX+`c;s?7=<85bgDDI&VZ*3qbn-FgY}pVeJHZ=^yFg$7E1M>RZ4oyF{fcXkc(L7cgE)fqiG%qJJ{G<BGxeanVfIUZ+4#|>V;Rz-soy|HeDqt6L!{7xdBQjbq_Ic~!{~Gq68M<(j_1F$F|M?tjU#B&5;n)19^^Q!#hA;{nW<rG8VVuljah*_@DW@`Xw8$G>V>3^*i<+nv@5|>=si9aKAe%mFP;R^{I^8#B_-!UDl=D;MLg(XrI>GAixYZ!k0Wj!p{YA$7gt2(8y_y2##GAo|Bv|C(r6bm0%cey@S?hEEW=tkKK>*55~0e6NU_#3*UZn5Eo(V@7si?dh0&~oMytVY3`6u03=)b-!nj-(#Y8080YLr2QUUVT*Y9BMaE-Ut6={l1wt5@5k2qHba@Nygz|liju#EVZ_~#oosqF!BFbr0Tz@{e1UXXyh7nq&%>ILOqIHoE%u7Sn;TinU%{}e$C*RB-lK39}A{zAko>QH|ewptG2@4KjYWrRsT&yuPJhZ|5u&B`U$+sm=<e@iTgf<imV-ox2SIY7OvOtew`H_rn-j3+Mi15_pIS>(X{C>hJiF+=a%#cUmN8Ci?%aEM<aA(m4Iin+Ekt4w8|UW8;>!eJJ9h5X>uGpoZ-&)U0tm%Q~U^#!TG>Zw@&zm&N>mP3FR-TI1GQno|Y(kz`w2#pn35|<kq=%(Jo_-V-M;bNV4d@p|}vyhi_^5ul)xQ2DV&Tm?1zw@V)j)*EnfGy{|0<Ic@W=w|x%E2k6Zdw8RswwxQxLEEoGd>cbD#xWIFF@NKk(4VHOXtkVFR$YLh~$sdlJMfvvMh7~eJ^!!Iq7HYh2(WAR-q!rdeP{H#k$_LfV6>L6j8^ZT)$gbzX)@LcM?_b{Woa!0r2`St=v3r9HpAnzsK_$E<_G>96+LGmUO3FrueP4ku;wK5)Nji?>qln^ZfN;)Kgdr$GdD2ziNzby=L(~_%vN@RiW*x5=_ieW%xg2jOhi-;1KZfG~;QFJiALZRr_%LBXg%XL>-n^9X&<Qkra(sT9DCLDiZyD6l}2sb^WX7`qE>mb!DS6mZwU5(pPbTxEFA~DHG4al}tPMQ4Tc|^dgeIBT<%?&bt~{PZ_XXNGz$=S@?hflKSRDhtGUT=a(v>H46zWl|4bx-U7<sFaI<wi53w_yL)P3FkAgLJoARpFB?!ypIz`~*0}|IrkVZgFANB<cuPwga_NkQUKH5x{fW627-JDEC{ptn@0P->AquLR?WS3<?8qon_2yjX)&#n%7|x_oj@3RlKb)+{MF43#2W<?zQbg$F<%ZCpZr+wcgKz9YW6eAWrv@d(X!%6^9(->m(VAp-DC<tF>YTC28eUF_8+tz|I%4R^wWAi}qSpVnSUMFfFam(!(;~3w7SM4b^z2!+sC+M9W7I!o3vGPlG*I{DiTU1;DjWwBJT1mlCg-clOhC=KS5c;H=v3t=a3hBg=1SpOt}SpJ05~$`xTgueC<Eu_6nnkV;>J)D$KDWb%qwg&qj<xF1=;+NFKtBPi<sSN?Px0u(zL7RHQJ=js)v{OUZg#!R&BDw;<bk=i}J%%6P2q{uK(HiOtuMqzUJ=!`(n~dG2;Mi&1N@c%wx^9<0PZ|UjeeK<XmJeRr`mS;B7_=Ow6UOL6*CDTKXja8q<%fJpfSEn~OwGH%G(W&?^a~0hSD38>RS$-AL-X-@hu8VPh_2N_8@L_&$v%K&RYhuY~|C_SVOj77-gMLV8u*JXw8BoCv1l)|2PVONVf@2kf>iysM4+hH&x8;+<o}!5~89_Rga}nZEz&co(W9(E;86xbM&T|0vT2u>7KyJu3-Qj@U;(Gg1YLzb5GMD_ZG_1sAX<UEv=tPf$zS5MSD@5~u5lRU}-Tkt^&e9`e8RG=%^H`)#vF`YJ~6b*Otj3888w`2Xu&F#bM}0O^^L)ZKYSZ$0+$1-wweBlPb_rTuqXJ$gTwDp2*lvr>9Paa#lg&Yyhpmnp`zyIU1-%)vKuc39(~Uv}5|6=*ReQi0iVt^|6xqd4PDc;=yTgnHs45d77A?Iy+SF3Y<HOCAOT!0|ghL5hi47l8Q<=7cOKTY*+!optBR1UBCQ1n2sYz%BDt!80={a+pGGQt%N^OmRm5&M+r$C}W;#XtP4)f>`E;x*d)FN?*i+iYYJ|aB5#_h%3wAvk>-afin0@xOpOg3S4aU=%Cah`g`Wr|B=~3kl7a`vU0hKK=8X_!n>?-)>f=@6+Tc0<WJ!WsvX0<$!)*V4ZlGVe*Q|rf{5_BA#X<QuniS?XEjwIl;$uCSabv+*}u-wT>t*albfMYECns;Q3L`4wG%Jlv<+K_-%Q<J!q7bUJt@dlR&hVoHBh2^`VM5At@go4nGm#raqs&i6Mp2bSm13uLXnW_h(Ltk1)SG?Af&;zI{!R=PY<<p4W729VvGFC@Ygv`oW2PzhrbUO2;!#&j=H=jhQdE;zklMX;m`Y%)2B3V<=vTo9-p4x1p=u75j7v`6S&&!s;-~D^ZbTQvxG>%bQjSJwt1dn@c~}$|Aqn08|*R1e}0ypT9-#{aIpDOTJieoUgxu{KvrKflf555>L%k$i42k{qv7TqQ-yW7!s>=!9|RA^^R^6RZuqm-Y}?u>20VAh;Jn}e{N7M|t>9VTxB!oJkDH)vo}tq5F(QhZYM$!|9!A0c+7&ui`PTA#4)bs0=Q_~nN4C?r*M5P~_|zt4P;mprYkRJQmpODD;qKL2CYNQYge2zDEB*osC-`}+0tOI*VGfLo*r<mb2H1VGgV9F=vWIv0AlRs6FhIn=4tusLD!b+#fnH_KG0KAx&jU4k-(&soH36}T^8v;8oAz}0=of3=->nRU^H(`!N@ZZ@k9bE>%lHA~JLfTi3r)op#XvURfeWSg0U?f74VqgN>dK(`lK`vGIdT9#%w71f+}RlAt%j(}knf{VNfO)m4pjkLSN%l8QIu~zCAI7fW|*;BF6XkqIh8-|88UQ73B%L4W5CWfyd&oVyGb}ee*~rAg3B26qELcD4M{yf!7snYWt0kSwxwWp*H$8jV)HG+&g=LT?*D0Qwy9jd#pNY65Pu#V077C3YX{+zz_NKLPuYG1(9i0((XZr8C!2LRxh~~SO;6N}4Y+(v<6yNoVo_Ib5`Ds2fiUO|o_HP!YKEY($H`puWJ6LI@q_a*LPIDQh)-R0`%{mf55adrrV@~yc+mn`z+iz3F)6@h^XZI~mu+cP@$NA7u={It^XFMNqcTTSI8PCA`B!_FuS}s%@@VhnKht2jVkPi+NfQ##DgPswDe0G<d&0lf&xL#}J7)gXqTyAl-|tE%v%4+UbG+}LfTp7VB0!>XO4l&s3B`p=`rg-F1wVpN@7f6g>bmz-lFc$v-ZncvnAh9WSCOn##=S(u;-RtEp-&cU&K!_xyz$vJ&<4E@-+E(0!)GQ-B1?e!Fh`jt?@`YlbMS7eJl)5vbNdR0Pf>L!!h4uw#Q{NCfqM<@u9`=>JAu3(Akc>wAV*XS$Cn4+XlycbYjXd0_$iiPmkrv@sm~XrNP#o)x4|-(3ioc>{S^aWHM_dBH~E8auKweh+gl?M{)x6{l42pY++#@6K}v^YcMm$X;hv7D9*!#aoxS%H>&_yb|BV_+YHUjDg|AjEMD{@Ii<x!c*%VrN@W31O<bpJM-*voN)I7X<NUJ~!h^ua!xK37YKx~0r_?Z(W**IV~irT~PbehX=(x<0u%Wk*Vh%E45bD@}c_)*^3d{z##Z1h;X%!bcVG_f?X{yJ)xx{J198D&&_+01F%xu(I-zFC3FRS7BbC(@`w2_(mQf~3NsOURD_@-x7?WC!YAkd*Sjm7=o-R6v%$C6ISF@8p>bwcWN))5GUTQ4sTfDFgsr?&zgwQ*8FpXUM(o0k&Q5f0&4ZPNhNO*mnA3hC$dr`SU0h9uh!+^uvWn<Qgr}`OqJT`G1zj);ZaY{^eLj50Rs?Ut|vcAq6h~3*Z3DtWZ^Kv`0E8qs}*UQ3HO#`MCmq`5FiH2-rXH>en-%!dU+PL#rRKfch?g={ZP+*&`*RE%4b}gmd92EuEysV7CCy_PqVKnqjmI5U-?TTkva*4TU(cz|-G(6PZzKrR<wXB^Ci)vl0MG^A(WBdw4$VtDJ%Z-a@Hhp9Y%<{I?(ljqsEGH+!!{A3NH7!!eqkvjq+XkuJrh6Io&Nl^#4Y-%Hr`U}g@UGZGN?ZoVwVzg7x#f;>e5WP|`F{h=f9meK(*;WxookO%sSftfehDl<coWH)V5$!c$77#1haM+1WZqyV4*sED{$Gj8v1zw!kW*H=3JuXg;bzSK_Ndy$HXV64-1E4P(bYTo+PUu<Ol!~XRgUCND{eEZv+>Cfx4m=m|%E!#Kd>bYaymH&FTpS@Q8BERpq<2&!_<zBgZ@olQ-uiNFtx0<NA4tL%6^36=weMP@i?>u)DOGe!MNAAs)j`=GpkI_0;LQbU$2|AX+hzg-SAuv-ujU}<3ZGt)%0JZ5rXtB89S@aroHXRn|7XJkrr-j;tSpH9Qu{GOvHm)(4B`82BAUJ${EPQ-?d}yFy2g*)@PQ(JPH=3xhdjBC_Mo1(mfR9E-2IB$(VV8z~#>zNGU$BLyvy@>;R!lu7`$_!vQyz~7#e#9KCmycl{?C8w__^D-i66bjTd&)_$Rz=a7i(R}9BLkBtb5-xEwrQBYokUA!;utbpaKJs_7X8K+}F<d+vgEk{ai|np!4}OyC{kx46y)B$)<`B_rh#r5>UV-$-~J+DG?{FNO3q3C!xU13ieX1X7WeI$8&T=-Cd`LxSH9zP!XuKa{guAY06ZV$6WT<h9M?xm}f(SF;DWacpyOnfs)65vW#3NI+b$uDrk3;G8M-q){+hVDuq>nbMN2gXXj<w?slcE;Y-jyUJ?zYZx{V;J@a$*&(HDm=<Ml-xUjL=`uf;zFYQumW?Hq6t))kp0}h8{yi714yO#s$Shwain+Al0I;nz{O2k?rk`*GCi3cd^n5ha-nGLSh>W}}O;G7$;?|)0|B7<bjNv{Vg3-tfEPzvz?H0mzwz0R$CWQ2Hr&)YZi0)^776AJSlb#sys92SxZL{fns#V8V`);>Ht`l}+-uI$<%MQ>Nk-M>APXk$;ke8+(9NpcWl-L7r?WJm7y*xCRvzq5ty^h`6*l-XgPk03|urZE6hlYZiy?`c}AzbCUd9?|0ty<X%h<a|yy;lg;T6q6t4%*pAi<o{<Xet7i4g$<sAM3{532(yjQA}X>cP|j#{=07<m-PJXr@K0?JMB-qs=)sH2Qga>|1|c7%EnQ5p`=UTRHylj<1;ZQpA*+n7_+BSdYw&~lZ}Z{ImO9j^<{0`Ur5jM-tSag0S0cemp96bu_yx-9Kd0Qt0if6B4MP}AUqwn@m9HWj;+63SG(zL1nkkHuf}cq+m*6e~j2+pm6!P-Z0VvIOa+EL<64FSEI~IarNKYVV5A7!&NGI$U)GAQ28n%}jiUqbsxYXN};8Ps!(PfIti>B39p)w+s%*33J+s+j^v~{wsD9<87Y_S5T?NL#^gn30HIzt`%((Wn{4~7BK{0gG&FK7X(dRXYM<+p_59PvxIr<MXYCri;}oqsgJh~h}dI3XOlgqqZ>-|hqWVkZ83ZD;}Yd5&Q!#QqMaX$&?o<3@z_*1R@m6#JW$34%D(2-r>7M?^GfwA}+d<xJiQ_-SP5g_=G0y0Q0_El07B&NxXoatY$5$~wqc&Rc}QgJyAg5U-mM04^q=O-<vH8Zwg9sr&ZKKb#whuWBXkC`j~a9)v1$T1V`3lSzd2Cy0p8+6s=O2Fk+rzk;n9ZSf6|TUKL?W~dL6cLXWQ98;6&wiot&2`3LN+XrzqgCQQ2h?z_5-s@qPY70aVWkI_Cm--}J7n{v>=$g=*#Y+*gYrTCxzxKsvF&(1CA?%#-zYe$X>}Up$hz-N?;z*2OH)b`KXB7rYxIs0fdF*CeXK5<H<9w+^pJRkuWS*h!zTOtVN%LovIfZ=S(t4p|sETw(-@eT1e)+v#PQlBi`%rlCgkA>RL_<^Fb%aHoK+ATEADr<Aq*^Ibe^V&NIROB6<S08ibkGECMY%Zz;iY`~)=fh1GnGa(wbKi(&IoSB7wh|F{L;;?cDQINlsR}7$D&2czcDdk>ai(!DrN5J2@}Z3Wy)X*nc;>@8InLj-DXs-6Zq*YvQ^P&N46-~48dDKmaL(gy_kiLLqbnXazTWhD!{MCFFK3_9gAeQYv}QjShZ~FLYPTsPTXvipz5beJmAqY=TVSVr0;tJV&?@Y+ZtwTO#n1T7b>p;l5?8}4-XBc0Ldf<Eh$%2MBsHO_axo-SfAN`oC@itA0mP3T6+@<95sH_Pg`yO*)T~~2SktF<uRghH`$~qtSC*74r>T;bch92`N`wv)S49`5kPErs#rLPVQ>PN(D71P%}{Npz5)CMJGX7dYHMXtR|$|pYF9SEu#dU%jFgDMX$x=W4V}zp3Mhz|vT$l<SzEMZ>=}c%jKEYg{U$D?v1zni;gH4<t}BzrB48<_jWq}mQt1QqmVRAtRZ&})5hzpu)vL|0%3oyy*Iw=m{Q%YCCL3SU7AZd`tFK8<b;OYsWy6Ckd^iZ&Jz(n{+#!`6M<y!r5Zx|;Yz@Gc$riFRBYA99G841bZU9H#k}T8?He3ycMr=wTC3!F-HW6bJmE-TY-Zv!POx9UBl*{*1!}n`6Apy3KpR3{ywS`Xj9}|cr;kGz6+@y9cO2yit%NLN0EoWLCIv<lR#2yaWkl=U4C#>4rPw{H^-i;+o&G8hZ;;#IAA@|z+>QS5vSfe%%VyB2*(@FhmU-C6xWifB8fz2{lizxL2J(Gc0=V8(StIi-@TyT0{Sb;T9V_g2KLW6UDRqbWGEH<VL{WR55bnn^91v#`*-6i=$$KR~;Xmi+2J_&1&R0aSWbwmLc#E>264`fZdnQZ13brp%5T_$ps<Ew@tsRa)pv?U!Uyhm~PF@cGe_}A>6MP{xkICF~`+u<RPR9;zNRv3McJY?H@U@t7x$_?O(T(Vi7fL(&-jWa3@+NlE|edc5BM4Ck})d^Y4B|aU8B6RIyS%U{;rDLR<Mw-^8AB^#v=YrmXz?%W#YzAZec0{6p1?F89Vyz$D+!0L2a|Qv(*-zUq(U*eC2JTtpW^ndxz&C;-=e3+cjsjX|SmGzt@Y09z2U_Sf91b7CK2_y)H4&RPQjU5KDTk8hiXAOnwZ@UHn5;xA`zl+H!fI8BV%pK7>H%6Tv<{429tbw=??irZSj{u@Jx<)#^p98X>x8H>C4Xzj`L6@Vf%X17R<Fk@G$!YUgcmdgq6?sd8ze|}VO^#ZQ?jSIoBnLg%tpc}2-nUs<M|>36T`jcP^_(zO^Y(mR`45#s28y$SpT3Zk~7>;LGR<Aserj53<gTaf~IAV=7dQg@aCWkM1j&*Hly=PfQtSHeo0A&aic(|N+lyu0#>eOqk`h+0b#f{`ik{_mCFwQ9Zrycv)rTDITLYQCX8AN6(^7VME@<3QlBeA>=BM86F|4t!6)GgQCIUojkeaOaWer!BHWuZSy!}hh)O-FB@WuHBk57CocBg)6XjcIpe_%Ni-??chACwrF2-!dh6gAQ@8~hriNP3}T2p-)L5k~d5<;$P)Kl4z0;Gk<Mj1W)J%!<po#a0ioVup{4?n88)`Hw4$-9gVVM+0{+TQ!63#6fl-pb5amc<s?Qy#YB=PwQIH_rlUoZ@@yVqeUoDz*=}z5ePz2_>k-zwR6Yptzc&LYI6DVv?y-uMW&WUnM91d^Zq`$ztfa{O68}o46N?O+&mxe<=n(Lt}55M)LV0FyVlYOHaj3wLo{{U5cu(MAVa9(aGQvV({lThz5e+#scFwxxaQH?|^s&6H?;_``lI4wz=~}g~XVE34u=o5u!E<j2=yJh&D6&e5cAMKI?x>VX&3Tkn(2=Ek8ftQG#X+G+2KiooJF!-529y)#u106r;Ua?m~wq95zn?+&e5QXfzu7R7otmu}A~$*WVxm6y+|KZ*^E;o_Uw6H(-QlG;9pG!fJqdgF_?%i%7E<swi!MEHdG1p1lnq0BAf2`fQ$OOy*dp*lo79aDvWbtANq5G&UN~(tf@gEvzfZ!QG?S^a$cA@hU7#E5GRGa+)8X!I3R;as|YhH1Tt3_+4W}`{90SxOmF-<m|={$Ci5wU_adv&(0+Hg90nr2U>-fYjMb#$*tX}^YX!vb5AJ8LeKyxCFI1UJ!f9}?#eQJ9L6uP_HR?N7Bm_ILn)%_z!NSk-XPAiHONY&_o#St+QaTG*ndmo0`^QP(gFk|RAM(<;Wn1R@47P=e3FINQgn_{_b5C=dfh8G;sjDfzS%w|P}f0B*8qOYuNpC?>Q7gc_<@u;pwG(&w9>_x$2|gEeE2uzmXcYd$p^W&Ej?-6x9c9N-S=Q)_r#9Jw^j$Ru;!aTZlN6D@#4z|2j7_Mvv*H8;4PtZsJRjlp|a1S>h1|i$McM_G&hx)xac9NMOqVj@8e(+T89;Dgk`#?^TA_qm;2(2IfwiWU<(oOt^ySh9*86D3m|s&toS7)tm~rwN_XF;jQ-`#bP}zZbjc1vP0KUn=i1KYsyf>F;!)6zTqLT$)J!L#FHf^d-6e6hp)c#X9vjwjG?R&`?ljT1rvsg4!vH!#`(#Wcmj%qSNfU~PyIuvz-CAaw^Fb{Pt2JU7y%|m{B<AI@1vV7!r4!=CH@V51TQ3~rMuoYw)OIS7Ge_QkSrXL&R172%aLMod411V7SJH9|+IDF+tAwRpe6CS(Y7)Ct!cC*Hs3~p>8p!pkE4%<|3MYZZjM+y$=}PfG5?iqVWyyjXNu144Oi!^75QhRpdff_8>ltQU)LaP2WgS`KE9sn=0p7oTu9IMiEdA|pPCXx>(;jGu>WiEuFO}Ie#IK}==2YS(8VtPPrEs)NfQ9aC(SKKTvEqed(--dWCo_WAQipu1)qaCTO|uh{5Lzk2rFZSz%-I~Po4(KF-?Cd+K!tsc<*tfUYFk1Q_;>E*;}bj8)ykp1i#%ldWeFS5rQW<++ZV*MnGkK9v{$s5#|ip8wOE$Y1$f?guHv-wW~WGb?^sr$#mH$E=fgTz2%@Rr)$|}uW4Fu|#1Qag@(3pCorjfD_$K#7(*0v)_0DbPpZY&S^`Ec#axEn8mHYl%y6Ct9z_$ToKm`g?c?=MfwES_&BtX$SPY|g>-v03wu4nSHjqk)J)uqC}n*2ebDGJn?CzLv~G0{3O0UF+sytc9&)!r~kJK~q5C#5|NzoaE$<DJ_WCQWz@B%nQ#lHrcnLN1ueX=?dwml)emRIQq|)?LWsjTnV}1ZtddpwA`&VuBibdw*Y6%t%VUWr}&DmW`10BIN(qOnqYNh9<^pO(SV$2De>4cMayzkMyIG0yuHnB9WTzXvDW^NdAsP;v|bZBg0(ja`VS2{QS_hXlmfM#shAL*DQE;)AIj^MCX$`VzmcQHk@>%xlko#dDmCcn$FY;!*UV8OdrZD01W;!NbZu-9s|%++_T0tA^aj-J<yo(pTLiAq8LF_*Uc25zZW4$H!oEfTXyX2@$Psa<{!d=XDp=Dig3}&9!(4(0=LhnKgsO04&d{lg?4wMsTPXOP#io?!tJMliI#+acmmHOyx%EQVoRW>=@)p5gZv0Xxss)ajRV%v1y;V(NDshs6T}AG3;}vm$POmZSZM<Y*U&Cj`m;+&s1ZoV3Sht=5m6H56g_=2a43vY4;{eo1=;}D0N((TCB)GX<=h>bY(Tc5`)kgoiOGgSTdGPp+NI@IjliZ<RjZY5cXt1N{?SV--<LLgad>i^{8~Nlcl>muiu~UG&(3*!-^}5-Q4e`+?lphS7ZMbr!U@TB&Xi|w(!p*gF`l>b*ExS?h7C@TCrXAa3tu}Ie&_Ku2c7!|8(UwN&wck*R>p4{=uc%7!7WJ-2nr1d3Kkun35*Mkn^eJ^ZSx!pU?~tGo67EAf`;O!h&0tzqq^04WOIMU>aE{(H-&@pA@j@kp2z1tCd7B{12TP7*;She1J0p~j=lXWx$bW*8w4UAVE6L#_wKPtZ>RCr&+MCfe}oE2l!_j@<HydB8#dX_5PCOf!6DzHJ9mrxT*7W{O|mzR5Warb7wmodcmw@|Ouh%(dvx;c$<z+E)|zaNp`p?IJB-YHY8d&YznE}=vMBCO9v0%vxr4CvA4#uENhA@*St+=xi-|66))o^9JcE^Jib9@q*KxTyh5H;klGvCiP{NdA)f~(T(;C08bNk>vx$OSnKIcu9!+lwoiPM?O#FSxUrsp0GON9c^QFSOS<PJq@2x~3FEIqGaC>S_|1!-~SJ=T*-29gT%Sk}miNY(N%%hJ`54TV-kPNNM;<uck56{6naEPiPu$ZS>uHV``0+>;Emo-f*MHM+|u5l?5TY`(I6y)}EsGzUt({|32b^WNzFZ|J-!mX!&jL^>dc?69J)%t<3*ED@dnezmY%v&C7IiSV|5v^g2(bYR;|%<5d|bPrv}sIpyyI`a08&bjx$GH!G)dB3@DWY}J776u9o?b<*1yt&vN<Gb{iv0ZYLuwQifu>EU~A-jto-*b<fGZ{qwyYF+&+0|hwq)nkZr`}{-BS<;%?ulJCr~Py=Cu=7_XPLRVASZ+YMEt4nU|=Chi^3c~Yq3v(C3>uC;atxNL^xOIoAG>M-`H!6!+#JD{ILNiI3`gNPKf{)SR&E}lhKSoDI?HiDb#=}^*mRjAu(vlNA{!&dfn=C#cA-p+EDX7ho3WNTB}loRb?o1nz)30th<z*CKGkmk%>A<9n!}*QK6wS6c{8(21^0(Z8a{>gEasFQI8IG@pWacOD(3pZ3{F(lrpPBVL+fzXjN5TghawfK0doLKTaEZvLQX$Z$=>`oOB{S%$4$J!}G%wj~I`ZEgW_si=?c?m#MCkAOQ1F02m$)&%*(EIGzSE7zU~jlcHAgY(CQzo5MpjWkx|iV6r4;lWxQ$y&((zlw!~%w*TAb@O>l{BQ{>EOrVPgWS=ms%~>x7uTFS0+w2cb1x7fl>}bkV>fl5P`r)6JP>4b%jSf0w7A;^|!gA?*rT9dmfo3N_>6F}IIi^t1c;M^7@eHm)#Jd)ec=ULM>v2=(<;`34wCyoKk)NY$uX1k5lcOKF5CyG7ZvE@fnt2cZe%B?l`3h9LANSG+yjVxN?h^GSid({Dy@zA*G3^M0CE>D|&^U(nUEr(NDWti&I)ioJ*T`Kcb|p;r{YJUJB8`}3b0Z;%Vd%%s$vwY*(R!jEc&y^QR0&}@x)Ml;MEBj#7*EBIdtB=<ks~wEla|jM!vUiOVDQ3mYnCcENT*p!KID(FnRJY4G0fJZ7@5A)E~%Rb(q!8OBh%}YXxK36_dzpa7`;cG`0l=CM`1j9J0xsts{Zl82P71LeRRxxS+v^Q%(ftzu+eO$CGHa}ZGOQ=mNkl;Z6@e=j-#b;(6Yr68QN_vHYb&iKm-P%7JD04DdPRR;Mm@wJ?vRxk^?vXYoxju0aR*x(bV__mbV-!y3HyRN&Ju^*Z-7422loNt~W$Mh)PKI?*}%)m3e=j_?xx4?wj5WN2!=}mL%EK89>(b<jR)1+T%l1j+e1Mo5l<~3(NEq2xm;~JmM8z7*^412m>32?!Y*hoo>{wW_)?ct=5`tCU1}Ch`y>(e0@ji@|8={UEFKXT$W#hm*fR)ya`}|!v12IF~_K4g&7e`hf5W2HV_8{%qFIASDX;%!(LCV>`RG5krj*QP|uiuDk-Rft5DhxQA-!+pW;=e>Gm;JSZUq;sAr}nTxaG&t@PjF;tPlL71zWln!5iXGnxkxM#Wqo8{Y*EBzCrg2(XI_N9d%trxh_Qj(%#xzB)Mg84N>o@C(~f7QdU7j%6nI3!j)m*=z{svjg>ubh|;96;u}RE;==Ynz?|`maxy$(djBK$_>7fNE^2x?p^Ca&i%U}+#D}boo>kodnvi-#R@9nLX{o?8Hac_>$&7SP3%L<U|oiUyx#ED9VZEaAXEl1>>^HVhj*~j`ApfZNG<35AaSJxir&>}?z0N;9B!P5?~fUm$T+uY;QW6(xsE%p^dh;U*O}Sl7G4&Jnln*A*>DuX(K~k`foGMR!3Gg=CDKz~5{oZyUf}PGrl2r1+L>}{0)({N#W<`+nqVO$4)*E?Z>GspRQzTXvlFtD4U4!=K=LaIot=aUx%V)Fr~uql*v$Em1wMH*Otp5w<CJ@a%ZcwUP}CN$-G2dmrK>0F_3NE%WWKd?F}Uyx!O&oZNSGbT9nIK9Ls8TJ5qzfp>!;9Qdm3oiZV*+-g82(H3q4Vvs)4$BZSv(NL+8h1(8U9yE5y!%>GM6Ym%mK(GobA;@bBLM;tQVDxPdG46E5!vfqk4FbXd;o{WuJI5&;JGs=a=V&U!|){BF;`f-jKmR6fBj9CK5&%I-!^D;e~$tK@=!c_Oe2|3o%fGQ5)bya{g}XWP7!8oPpOEu(x`=$HVFubq!-AF{rWtb}0PVQ^IJ%VO^SG1MuV<GB2kfzU>IyX&rH3?9WwXfWDGY2$_clIY+B+`A}38m;2-0JxIy=9uoSf^gp8LFy4rm88rbOX;l$_el_j4I`nnF+o1^D9PR)xK~ANWl%ncoG#4c8U|#`M&NmD^UVOLU?KpRba#FMMh438in`Qlqb&K3LFD4u8Uw$MWzg&>qKZC%SgVyAIkj9WGqil$nMme=nhKIQ9S@lXO5BdK(E0Eae(hU<NNm=-MBsF36cZA`EF8Wvf`E>9@eOM;1-6Id`K*B?;<PQ8b&I1XWrQ1C(GbEZ|DT>7D1+>Jy-}Q)E=azfWRnZIjIW=K#w8A4KWLP^M0Poa;Wg18b*#@=6LC=-5pI_zd~`}!6GgGZBipuqv1{Dy+x5!>JPDjS;E{UBrWbXKK?=2U=#p5UC8?{F-J2`NOhFH*Vd!Vc1C<lY++a*$c<v`E!$EiqK;i9i2T1o%gHdBI-#~|Be}S4ik+oVqC70?^u)JX{U~O9?x@ZtG9hz1@hK_CcV&YX+ZA0hn?>plncxg~P<qx&Pf##><<}v%lrs4GX5%%9Ej3tr7lN0&3>gG18Lgh$=Lb3n6i9MDOzRSWw!?Yrk7`6X;L^9w_n7@O3T7U!bs5=;G3x4(VR`=&W-Qx>ifFYfnJmr`S0m8UR+X4u%2-t`__@dh+04dGpoo}jw<2db>0lsr3cBWAEix|$=DTYeJK<S8<mO8NHmrO7M1?9qnuF!i!jXw{K^1a0_X+cl2v!Z$7umQk?6447`)pxiv*&_6Z*~C0fhw?o#Xm4lh^Jnn=%;Cz6Kl0#oSQcnLv;yw-h=DyT7&$UfB0f~4tBA+&Lc&<PyTDH|1*pf3QlRZmz$>()=my&}X)I^;^cc?TPJjQ#R<SgSC`p*Fx7e#NX*8%(Mbr3OhtQI4socj)u(`hsIKL22F?&6vLk*K=<R$_7$4M~$WL&URbHaIz=NOeo37i7nMc<Ep=dp!%;sX&N$g&*;&KETYb$c4X!`bYEkb&|9xd-Jf0&AUCZ$2xkEb?U*a`_4Or8Hw?u!t#=Rbd-Ui7@(*imj#qosa?p5EiF{5=IjYrVP9@r3@A@>vc!;p!0gv9s}z)>1dMk-_nZWsZy0Tg;t_UjDkfn0lt-5@l57%z>YD@c+fvIC~p+ekT&3^S(CHOqy6IRFEsAV+%zY_b!BT=zNB|z^PQ5AYrr-x0VH*U0Y4C3^)YE*^1v!jM@L$y%TVIghxWQ)uf<GSWN1(&%Hhk5D|R`tFofT$WRSqe+%o#YMZ}L`q9vVl^h53NP~Vm&qQ68VEq;D(2a^sD9U-10b<~VEGHRNjQh^&pSxO{kDATZNWqP+!yZ+j4mQ>|hTk>yYS(9S*pG64`Ghv0#(^NtLF!u&VX>Pmts4pg$6K`MsGqbB-*&xFnh@1hcO{}NZLS_1AHUwllqLnvXGmt!`bFt$_@9y67#?5+T?>!hN26uHPmr(o0h@SV%#!h(fOys+ft6M36>sI)O|H5<6QmAXYu%?*t8P5AkA?)D>pM&4wmR#PtB<0jv_~t*5?YPq%){9n5e++4b-G#Ol-en^~_wr!RaBg#Md(hQb2Z|s-c%0otGa7k4WnG*4s(h(6Mfit7U6uf*f94)gpt9<sJ^-TvaljqQwn6|SxvmSYVLP<mN?m&*r2_I>!2m?W$+uvfUU^0o>A}RE1Qi7ndC;&x4LG8U<yUrC36YgKf)|f$eJN}njcy!4vU0FmqL|Vz0{Gr&KdI*ryHlKmE7b)LUDzMD02{?z=!#+W>?239K&KVVWSG_&0s2pppLeWB0_YlKKyj;tl3O<|PPV{Q%BaGSFfS@mv=5oNHF1{~{$G79aUGz3)_I<s%nUD-{23axak|D1{}Dzh39Mf1RynduasrK`ULTPo{x(*N8z}2%W@jA|SUV8IK=m7rw1Ht&yP?_97y`sOg%Y#W>MH!2SILhCKk$QL%3dG~+!3Psj|B==D6F5NNx*|~00b2yhD(U<umeh{&A{O0lKchhmP1l-00wi(etA(h19ct3b;6qrA~`)ShD_(EhjE1td#`3~zauxA^n{ju>b%c43f|l3!4!0@nShbDchA<YC2rt7+5(<9_-h;mC{r2bl1lJw`GxKcfTiT5->Ma0RdvLi)NLK|+L~i2#r?-LIJ(S!jtI?`%=Y0vy-D?8oMwBSf+t|vtChJ(?b|fy!P5w1S*_DqCFy8UgCNI;z0MIWXTGnpQZ)ckpkJ!;K(I9sG5E%~8|8csUXL>HnpJ8V^Xkt<EwCg=j9$NWLI0oR5_r6WC@nR)AsIh=k%h@eVrKQQxC>P&pF7nIa}ik^PvK4(F=A~qL6Y$w62{Os37GL5yGz}}bHu={GG?P2V5B<#XIti;1cR<~U}5A1JYBPTK*^3`3rx9Jt>+7c{|l}n0~pYM>SLn<r<}k&rEZmXGLt?z4e14mY)wb0Zn+%6a$hB_nvkOKF%&;1nmQjr#68?Un=jdwZK7iVet+h>b`&O&>{0kbX!^uPXr2?<$#k4J<w^gHoc>cN7|)rg3?7$^b1xCP*9U@7#Q{&(9h#1wv|Tr|;%0+8Jc(Kz3j51lex0ND!`FifS)>!N=+k8N-1j@+Mu}7z5}8`KhxL&Z`wmjX-g(sgbNG+yT=KXXg%HumL}p^{(%%HQqK%N&KO>po`3^s=qvmocJ=wYTe@rf~kcB#xwN2>5l>(X1L@YU+_eUy~fD+Xx4KD6V!$DsTvtGUPV$4U(!l@_7K^a`4981HM0s)v9Ajz(PB}T2fGy%7|s(tfQ89Sj>y%tvZHxmzc4%-TKC>0x@bVP}Q@E;(dHm-x_x0!Jwa%j`rpI}#ll2y9}VHt|m^EhP=7ic|}BgQ(e<wPB&QvZ_w^)<1C#}q+uh=CxgCl^+z?>T(%>B`EFoXAcBa#AHc)2uk(IMGrotGqcA4iIri3A-N}<zIKn>)go$QWII4M#d?>z5P8FgUVg5_Qsa6EG|6LP`M)4N>1d0euge1F-aPBv?r|2%4U~HPxWhL`RTr@oU4}USXrxfGM}&kU6)J02K@oD(kD{B^y&KW(KL1Op@ZT>c)t*AE%Vm{uOt!3!d`fQkajq)zV8o&P-45#+5#g_qe<<8xO$NPU!RVgp+@+SqU<4|Bc+XS+Knd%bdrw=vNJVio*_VME}25fO#emPL;<B2K0rP<1oOSNU6RDap?PwrU^~VCy>@)Cx9)lqmGm|}K)nqXYzq*hFT@9Y|Ht`2D}FnDoreI1HBk<)0f_|1M>%LMVezu!-;+16EPh#jmWKfVhm<UU_cO(q7fie)RjFEzN^3$GzU7dvu|(Ao5pt*eShtg$ivypWq5gKA({6#EeZpTA|49!TXeIJi$YHU3am$e`!Y)v>LN`P420Pv2t#su^KQ+>wTf1lH=mkVUr+{n!nKXLdD(HHu(_&8nQkTt~XR=AgIeewO2JA8aX|Iv!8~!%yL0h9ZetWR3r{9#cTa65Cgl>IJlHpsg>?V1wsCdrZ%(DxLu+_kxzWinNrg70@_H|QA2*lh5*=%JD?NK%27HD@1n#X_5c%FHc&t{bd`HsoAH|T{^`p=7Q4;W_~sT;OpFh*y=vLq`T2ncreb%7mlQvC_UfRwF;dAZaXW>;FT$nbJV`5N^TW{)dRx?~x09+u*o;cE`+f);?gGTMsmcVw&*6GS*hc>ko--?IIHVe(NVxi;oO_)A+Kfr8W&fr4xnUB(ub@<STRl-hv+?`38rD+yWMoi^6R>>MUB`XV4<?rhRX-cMlRScspvm_K&+OX7ApZvLpAZg#b#%vDY*;qT&B1*|wE;!vA0-yS*=UAHhmD-Ugo{Kb#mb{PVibl=lk))WUY>czWqBL9h#7Vluq$99O&z4uInpqN4uFb{dq(BFqClZ`dNCb2t2EEp(^=x-QxX|!SeX4!3J6=^Bm5J6Xc7$!0s8}KnM(5AY}+p6L*433AVB(iS{;6CrYdYjULAeMtVlmn4p=je|@K<_WcSw+=^^j-*V`7xGgroX@#Mr9NJI^WYQ>DDHGt{+=hQqRj+Z@qd$Mp2u96BnM*-6p14v?78@#z$t9l6;kg@jAPP9~SIPy*D<~;Ih*(YjU#1BDRZT)K!AzISPw5!nlLlavjAjkJWaDqD+gawFOtot_SYOF&i}$zSo>d@3(Slx~vc*7*(^yffD})IPrV>$Dd0N@VlL+Ya*}G%QBBX;1%6DH9qP^x~vh2w3DYz04BouLN%@J!kP3cOMVvE3RIhVsCYv5<gnd>`&c1H3&OM`1+_2-BxV`_;TXFv{0R_#sW_`b9jw?`6$4R|jwvRr&qd%FY#>ArE?SA77k_D1PKj4GZ<gJ4k)J5_kplhnIFhi1VqMVKc!cQyzmH?!@TVP_Dzu$;R@Em$T=uZ7XNACW9Y18wZEMB}680BFqp$MtT}N}JC|UBzYw8+(B^r*znXL|+)Shz)*!dQX8H+pMz!(BYf}!6;^K>T3SbKqZ1=vSCz^p5SUg1M6EB>m=?2tCL=+<>M$Djn>m%Ga5X3IeFl}~iJ5Z$s&nRstOnQ~CoA6++3KwGrVQ7)D)bVDo)SWsyFBDll<N2B#MSz8OcT!fp0kYsxsf(g;5fyA;tfu+05TF`f+q)!Se@B4>Oy6*av4QcX=YGersw%cpMC7v&_mxU3Wvxi`DJU|X4V{bc0GvqgNgbrsca-0;p;rdQz@`E}m%^wKrx^C~A3=}$WB+CmzhoUjkAb(TsE<`C_#Na@~EG=!T5eeQ+oSF;G%!5Mrgd9^Ia?lPOx(buy<OGfYySr@6cd)cs!F>WS!v;|BA`CAr40ZxakYPsnKH`G?lomMB;H#QtnIJU8#ujoJC7H>jj9h0h6xoUe^i4VVqJ{CA(buf5P~fAFTj29+9K=6zmg`sp36s~{QV(BVff4*vXhK~#6oL*AmnY1751~qYU;z$)TZ~Z5a8mqyMfwH9kcKh%C7Ru-4`kUmn3R^Ny>88EMb~Z>HQC3qFqQ_wT*kSq+g0`xB70j2rOTx1p^5I-DPbudeFMLo2qRXy`IvrfvS&dqQA}*5jlGMwcHIWNV)rB5YmgJ=zt2_ol^G|-03K<E1;=c*-onzO3t+Whuw7fe97i>sdqjV+rphKnO#F|0OiG}Z4ANlFQ^RUWIzd^EvE!b`YY1-yc)%lcgx2G2Zj<RRs8tae5y$Phwxfh-hT&3lo&aJ(J5dN6C2}E)3%EuUV?m;;s<g^PatwT(mIiD#%KbJ67=xsHr^HGF#a?-BnrlDdk#Lq>=U>Xd6F6d;bHUk6zzIE7E7BZf;)F4c|I}J*=Bps^Z|8IXR?QE5HHS)Z6ga!`_d*Ts9)4@lhJkfzn-OZgx)b&v`DM%E^&7E}Sr<|uJfTBS4iE$zs2AUVFO1j=V>F1oZ0=dj+F<1op~VO5d_df?YTB-y$L>N*7JL>N4ZNU`X@#EdrR$G$r7#DYibyeJbLH$=7_F>R4qP!0ahNJk>PCMpaIGQrZCu$J4A0#ORcorH2H^<u5bB9GB>8ui%4M8nt#VheQa+(-s4fM;1havc!{~sq407y6b0|_6L-j!fbNC{%A*$1^sDvH<V#!CcDh3zP%nF<}(&i6*K3^GR<~_GnE_<HkU1@Y=cI$LyUeP#V%OXDPYC%<&kmLYbul085a1Y7#o}(AV%_r?7V}YsGEl4N#8;iYv(*c&kD4_g3Ab(a%4Qf)XYZkN$UYYR40l-@_XDoGam3*UE9Vz{!1U$Q#kJ+j-hMo=;?uXNHu5n!_Secdjpdb)=R-9H;AQ7(V4At?|FbM3NsP_omuFCpvJw|sB5q2weZBuU+{USKuA-2rKMyf@A@5VSw);B}@7!iuK#>nEtltDrI!+x`w4$pqK9YQHJ2s{*!%%6k6i_{<aCFE6MA%W?Y!$txI(vb;z8`G_A*4}ER=}#)G`}s+D*n;gpfvLxd8BC0}u<*Nx_(~B&N7iWUGznlvz>#a`tv8`H6j{11Ibxvepc?)gc_-qB-Of9avybwmj(!9{wN~FM^tNO)u}J|2o56b%gPUM9HW;X9L@*ZxcJW|cg|5odk)92=AThdmV0?JCF;(C!e};cid$u?g0KvlKuL|K13G%e})^gT`FGzt1%zMYet4DU5zQ?%S7v%fCkyMJNg|Me`t`mjF0kuqB7}^I)`v3R}o|Gvqn5D+0Drb+C3)fA`;ztuJU3V_1NyQBX0N|yXFi{0fz5-L=2IrtJA6PX1cSMg<X25O4Zjn)1*0e0p4%A;EoE$9<RupGDmn*y<E^V>yCBuVeF4;K;@^$g9<tjJOi)3eEUiq(qygH5*%$XL5;_I+e{0IJ{fWI|tF{G-H+my?@(LYT-UKk^U!r=)}haNjKM`cF7WIHJpL-YQIZ!r*g^U?Bxx6aoRT~)Mql8)70l;~>EGy}rOmULo9wMy*}i^H;iAv}<l`e5ZeK%?sAncB5hd=LP!EZq`!e^HfUFj#1Y>kmuX10((+ep-zy6J(!tm}6~elX&u0Xugyfo$Zz!rt}udw?*Hgf0a2@OV`hw5HLCH_|O&Bl<XuAJYM&%NEwYX%kjF5Q`l-PEQUu~Ib}N(;F1KLbOC&f9NLI&E{4un6R)aCGeHkt)E&kx4>Vpt4-QUff8kVue#gjNT5uyC&U3`^B|=qu{tSzuS@2npa->%f+!^8Pxi}98t_AWZvBkSVk2YEo=9zckA+tm(a`z<)dc#ft16Y{igu4@Ah!E#j)}^+=fTAR9S1=xb?)uo8Ihkgzs@s^;k@Fe{U4W4+rRzrz>AO$QP@;TCyPxC#Nq0F>Og!WcNdQ<>0E&c#9NVzz9S>)obx2r?uZ{Xu$yLOSl#ydZgB7J9X$B&DhwdW8!|{LKFN%{+08Zg*UOOpytC13Hwz8vYh1Gp{G3f6r&@25DO&k{xktzGjB0!uXu(V{zWWDauWqZ_jpY)9++uzFFOF(AP^HmvWhl~V%hNUap**WIR0`ouGqK%C1)^DKn#33|H>{8ft;lchwVNZ4d9Zkg3DqD0nYJ6hMrI4lAT(?xeR9*4siBed5g_`2eI}JeTR9pUt1FKopem+-p6es#97E$;-dsEj2+tHWP#KNvGu~_A5I(*ix2UH-LvkrBVs1s*p!<|dnH`2c|-HDEIbu)q0g8Ir`&+*%0lO0NcmIam|jXL|YN9zz?^I5I(bowZKD~FCJi-j#%eFVN(cyQBZN<-oJ|4T&&gMGLmMi&Oz6!?iba8r!aRBX~N*iA=_dN<1z_h1!AWCa0c+PpM2iIjLieY<BD8#*6lr72we-e-?8M#f)tz~^+K&M@5M?gkVJTjj;*oSbaML}6s3^&`Rr!r^GXA^Os!4fDGSc^hi}<{~rbr$PknC)pezp-t47E+ZtCFeBE)w1~l^)28a^vjom5$ux=0Sn4AC`~tfW)hW~?2}OO|Zp6i|ZYo{)4xEIf4ca48I*J(m5EuX=);X0lvZB<yzdhqkIq3!%Qjil}L#l$Q=*4E>OclktK}0#bmFjs5v)*@G2~nj@C@xSE)rFj~gpNsn9+Jf|5AH)~FAxAQ>xG7PPif}U)2cRA#Ps_n1Biucz?Xt;6+%(ROMjyxv#vqFnP<3j&rX7j<XJqGAB~r~rUn7sR!Ra~pMa3`e$Ny>KG~B<hpW+nOe-B=7vX>?OmFLc8;;@kjMWJzs14voa8)(_rf7ldWj_Db7=f3(u5o{a7%vRTc)Bs$^SJsDkvWFau&lTYH$0vh0@1{jX0iEO3H^m81-bucs$@&Hnndn;46zR5RWrd7Ekch}qF+ZHnXZSs=z1*Hs_)}%IE}}S?z!1x&j%VIlqw1Hb*Oy<alQd}%}f~PB*cv&n-N`Vq}ihwQL#k&Qs4JL@~JW>VCm9(wCL47*%R;qg`RpkRex3)+Io6Mz&v|Z&%Pi)g|MH1wDj?bK%i4v=Mbs&Jj#g=oz$e%$U9laIG>PI%Xrs34=y1Cnu6W&D`GV9{-C&-%bZWagI=%K0COCzRMj`_qtDqcdtU^6o_no=0JTVYuasB(<#Uy!o3w2wnpO(nE@NZ>*aq@bTCE|O`#7TD6sQNQNy(AvhkxyUA9Vru=Ozqxv%z;j4uv@ITK93y>Wc_7I449;lgYR@zu@M0YaozY;1giSAqP#b*b`v8+juDrZ547BWIV$|osFu{!CE6`$glEmQH9k}k+CHH9|-jv%0yH^G#uf-mTY1ecOb88!yvt1tH665C?o1*3HXZ)+`Lzh$5Hpw;(Kvfoto6ugmex9I+H9LK=5v8+pMX}yqxC-a<W)ew}-X&4Wx!>)<|YRHT=Obdg&1~9~kuaPl@0QWQrFxiR|vpmz&!zFU*Hwae>1N0jB|t0h$4jG0G{V6$LdB^RS4KIF5*cn5)J~A@#UYm_;O(m%XVXGnSOKHQA2ws5JKYcU;S|$1p5opB9Q>)<3Dm$Evei<2xPg<&9|X6g!=e-G#4#8q7tEMO*xP4{}h08(4a8(E4qy!7}ldcCWc7Y&p>^x$tFOEzLLOwn@!%PP{nR#FJ$#xlG9Iw}0pKe_Y@T7rOaL^8%!3@WHHN!W;`i-mdHM|HP6Z0|pEfUzKKAM{jDS&xAt7gcDg}VEm-pv1fsR3>duILKD#G&c~D*xK%WeQ*l}5lDG7nt2Ax9_>#$7w*H0r+AM2w;C6AY2;3TSC<bf|-9b`MQ^~T<Dp@A;T-HTZo?p8vN~N+@Ae{5L))Q(K?x})xXfXF&190CV%@=vtrlMi9Y0HM%v_)T#6)mQU{Ff?`bNbvZJldkutf6=VH=X&+#x?KZws9s&P18UPgOQQ(8QS-gkAh-@qM-26(r-mUL2-dJ*ZS(Wy5*aaiWg1Rn5S)9Ynkk6nlmbcl_o=F;6?j=Eo&{4X$fzdlYtce<+Cd2;<8+#SPRag(Qr4NdXn$f3)t{YXB%^n`_$}oW>`2p%mIrLgZW!AW-E=--hyc?l9<JkjnKjpl(U(;TK!C(6FU@9blzKeg)Z{^sT9`=)#u8|$!&#L23m@t6eZht(nw1)((g!}p|A`jCxvyAk;isAinZEK+aoJmqLj-gAtv1meO3uI%6(3!T6vOwDW5c0Yh=1lkTPxmfQ@CG;(W?SgBTg8WiT0R`^tv$Ba(d6wR9U&jiqjE#?PjEnY6vJyL4YaohX7Kc^#V>`Hj|9ghqH_{inIxu27A>c1dgYwaw<S%jG*<TsVDBCGzE>b#a*qI5EK*E&Crz+1~U?*LvfraEl~$tL<{Ba%026hIHfgIeR)zX;i&W^4sroa8RDZ!_{dcd8hllo##9g)G(HZYh6yUVDEESDF2XuhE19BNix-;(pYGk+1s}b`g|^DZ?t96+T;9oY0j*D<3?nIH?Ru!9LX?m^%Rz7ONGBr({Ct1qfx0q8^t@{?2%7MMHW7O=+jhMB{SaM{e8Q_0UuBCaB5WDP7LNPBYdts7BM%0)Q5U#Oz2_E<C51Z>4+ZprSshZ6(C=wN`VXv8CAMt8cj~tX-Za3p3?>}iD<|GA1VeYU;qOKfFwGdPif!c5O+Q-uC}$bZ=F%>&W#u1Lrfq_%E9qK5I1FIr)C+YqfkhX&&oO<OR`2-yl$m9oqxzVx<_sMwyRWH8u_VvtV?+>PBST7OMZ7ti6P@phj;Cl3p;jKVWHPpd?_8|+qZE>iiTsLQg~fD?KZNei;GCY(t2)P{objBT`P1mpR%dSZp`jwkDN-?#H_nqF4;%-OuNDjs4W!|Ls}GuCEMwv(4kY6W{x+Hr?2a(^DD^i(e)ge&Se2XM-hP)V-j}T<<Ve(qgq&092@n9Q~Db&VmcigKO8Y^?Kv6mpGjRZB3nj;^L2KBx?P&pt++<o8BMaEZBaz}hXaR)!+$(W60Q=)P<Xp0cdwUY=)rO4b@BC2O%mfA6)g_86z*n^Fvzqc+e)cARqUXI&}1nIywc~-3t^R2OR*z7wGjdb1n3E-oDHGi0uCAiKu1Ud3%a2eKyv93)KF|FUK>GDm6d(~iq$O%-4uvWLWJ7wgnESMK(HB22|^;ldNi3xlRA+qgq<QJiQ2)PcA8YMup}xUDnMLX=cGzli0A{4i-TrWHbl&*S_qf873O`IFiQlb(Y;c{1Kj}QN-1K_8-m8>il}ljCFm4YxYA^jnDjnqtZAAiQUrl{GL6PEG3EOM^@!^g!f698Ax+6A?iO6>!G2sSm5vB7CY+!F#4mts%NkJ-AU#bx<pcrpAgU4rsV$^s#O-|U)}k{Uh{3+fP%>hpirYtmed@Lv(=~pigCk~8mTBA)XFV)qgicD5Qo`<Z%7~FDlp_g6Q+$z9MgB!AMGGmfMo57Yc5Ne!gk_{S*jCR7wJ6bAl+bLAUtK=GIPrAUXkez$60`y%Esd~FQAUj+kdGH9CS1c*`~-$EKNsM5kfR&j$<`^!S?BCaD|kLE$RK{_x~_O>@#5HU>28mX?JYdET_cTkunW8X4z68|R6^`OlljZ7Q~JkxptNKk!0Ep51Q3d*6yjmc_CTOsJK5>B%BQ85N2o-Y>9rcr0JAUvARv*6Ljr+37$zx_#gQKbLP*rj4o3AbB@I<9g&>l^5M=}g0AK(B5CBW$WaXMb?8T8&y|w_o@usKu_k2||T-HdFZ0Srb$O!v=W9-ZIU(yzbt|V6Oqi+G=h1A|84Os{*s+FaI4#C?pDLVM6MKle|ms3OCdq(gK=+xc!&CH3IgGJVD9Slv4$;t5Aj2`>2Xj)dM<@n56NdCa89Wiw!YN1N&FHYs|ptCql0;^^?lapCOfJnxpbOU?9_%Xj&`r!f@ze?_G$%CIA-x^=2vZs^*3;7Ir*u$%eJVfR%2jAe;iWt}VP?ai0l<PaT(V?roVPJAkqI}xn@NWQlj>J@fORM}G9*+O0_x9q}R_eL;+#tG@70Gr1c81)Ipph#b!fpqpbQ#p2^>@K|bJ$q9mVZLZrbsLDN(9`0FSIy1K;+~VaACrf3HPTg+d=TGJA3N@NX}7@sV9AIb#Q`Mw9HV|9;?IN0hk9=-cYlpRpRnJXIS<|mLR&sEz85t-_$i4V=YGvQZza~h<hX@-No(&w&RnqOzlb5GUW}pS|0TR-kwfP)P81!i5SL}UIIHCCvu<P!kneK2EkvZ(!X(F*$}G^_jBRoa*VN&P(ltuR{J?OL<S$*@;?uL6Y!4ARkF~M2vOX){ns>WDG8}@g*mI+@ZorKO@goxK3Im*AGi43|B%NZ=~Pm;3NVeUXf=?XPF*sN3emwRQcO}UVsp?dZnUa6yJ)u{sPfs5u8SK#WWX<Rj;h{dGaCGGeH%RoIdCVHF!1l+X1={8-;mtsJ#+>8tc~1uK3}J{wU@Q7n*^{LJ*9q*Ca0uem&=mm){wMS0=|i=vq1gp2Z`q+0Ul8reZs@eu(FJl3DNg;Bw0u>bPgjwJ!c==nC;2ZcttWK*Iz%ZNvCF_UA8Q1>%@LV;%-vQp$|kUoRkpt6!n(np;!i=Z1lHoY8_^6D8Ni_{qk5zYPGqOl8fJDLe$s<<+qaJPtRd{CN-ym6~+I&TrS9ZLCH-qnDI0xDWcvc{RxOU`XyBK8`&94uqyfl{9s82<vbI`KAJX2*^o^3bi90>Pmj)pUO$h6hIg5)u@K1_uBu4N&}P$ZgvRvSN*Q`_P6j8o5bA^?;1NSVl8BMBIijjVeqAmQd%RUn76Zdh0jZ0^PQmc)2<OTiIg#~DFX=IM&<aLT=8*z>iB=@0u+~9+BGS7l^HahWszEj)86rkTJ87ky#O#PM(8o`k9ozs?L;}`(b(5L6n6sPaHCfVi@AyfVc3U8qkb0Y$IY+H@-Zs<&`vVWe6)H<-^uYBVoaTrHYAkzaCn}q2MhC_HLcCt4#G%gALbe5H;4E}f5&Pfo5SwSnJX4c*u#u7o0#l9WJvAalV%wd1=v@<_i(G10ZN5wv1jv~_K~qx*S?VvNWq>q%+!bTQoh#Bor=I7@oP89HPp>6T7cAnTzTE%+V_no*U5r6a0mA++0Z(fF$oJ6G1bmHLp}0%c5Mptw=bqF?hhM}e4`TybP%-uP4D6zMLT{OXQFZkk(uab?3Hi(#ftdHtIet?k7;M|w=E&YTl2h0)tXjks8UA@Z`jTYak919Jli_W4pplrGZZKo->E1vg@K>g!#r0;YQZVKd&$8+T@`&tqhS(tpz4IJZo_SS%#BKY402|u2Tm95a=r4E^!DYyd?{I}_9_X4Xw~LQ<2qgufJIrFAtD6SH4GWF}F7#j+;0x%y?;{o|exuJx98jBBs_|W~oA)KRKC?n~Cj;<8QEOsE;Bv>8)gO`J(J)cz3&-9u5kb#*TaKP4cNQ{S_(ey?I-BH&;VE3-mu^j!G&@y0^i;uh$2E*?$B}WUD;Cu4s;|amq@%vql2ZDfJ%ve;Ps`#ceJB{v#(jeYr(!UES-MMmfVHZPOC`^2%i(>V+>3I2v_~&u?jKqm5;cf4lwgbKz5@(xXp5B?C2p{c2Utee3_3-Yi;)y?*cwGoP`cAc7<+&7evcdaD5cIRSqEfgelh+y@RGxwWy+8KML%5Q$ZCAUb<a?FTo~Afwm%SP*?R^Ge9PAXC@}-!E25P;DIo&5!k8d=G`m=CPaebpH}W#8Uj~}_9?v2#tz!LfkvK|Hda&8nTuXjDMpJ#{iM*I2oI7SGDfMDbC~B^w`~1^-D4udDocP$*S{{LIr8;~WeOCd4OG~Q|CGFKH9Z10yHZuhk<1mV)J=-cZouJCwlNDBDckxAZVlrh^#<~7P+FH8Vi6^Z0UyQXFn<wrA=EgWpAN4|xx#b+@K68!$!VT2yl}nP=GiFwDPyVc1TLgUfit%+|zCKXZX`tqP;FaH}+8Ea<4{RO%v_X@S`kWyaC+;SOk=Lg`6xY#&<ga&<2Nbwskihd|(!&z{m!hKxsmL}a;#sjZCRQ*%rMK;je1klr<j9x~2VB!@$lqqd;u+YwiEJea)&9IUw%REMnwRub=~PWBgxbyLo2&<=J2+P|?b08JKLglm6Lv#KmbcD4(3`3y&B5x(;K5xIVnA0KZ4`v2>SzZUMh;J)r?uqr%bhg+2aXn8h%vzM^SJz$GjLQY`<dYq$@!;xSH2pu=w9s5SqLnw;yghC`JD*xlxIdl6jgJuilh^8&8t$7<_+4UDgw?|tfRolvTIzely%@M;u>{qhtg@F62GN6INYqbkOd@|EY0H${Rc)sEp|{~A*vF!(z%xw<oq9i7@M#l%TS?)%8H9_2Xkhmvpixd_m$3Td~Aj?k<e#D8N>TR;>58^Hnc6t(=q+RZjHc0Dm<l!6?73(i(FTnr?#y(;ZsiLtblZQWGs@O@^7o}r=>grFu*b;b0ct}eND^qb*mab?T?Lt5&btEh|yPZO7}Im=6+mi=o&)dVO){}MqA0>JURcD>Upz5>UG){ty5=37m5+gUDbDx!6Raf)=)~9`>j2oVBcvxo^?_s-DfPssb@x(0e)&qD$?I}JP>w01?yA6`erm=A1pDE>u?$jMIbyUCq;U}pJ$}aZNyJ$!)B~h*#cF)V!;ho=zZsqx4SN;$~<j)a!9%=C3rFN7`=;Nq74(i5n@oC0^WavvrbF}o}xMtZ@Joz;RB^}8ixwlT!|PFhM5(he*>fV@;JhU@1NL+F0NWU0vI>}d9~n(0OE4k8J&I6RdEy}sN!<B3~az9?a;s8|9ua^e}^XNG~7o8%IAB)H()!N&vmZ=h~9`u&OC{lnt;`}#Mu=ifxKSTJy|Q2Y?JjC{9F*7)@-zdx~(}f)e%yHI~$f5lT5P8_?cA+QP?tfLS^#~atFNio6eG45<LB%)tf^L+auhAux>bE1a(LrWMX+gM{d?G9!HVk5D)S!7bCENc|1D3=QnjOuZ$Z_Zs7DFlL=xs(93<zHS%z}&v}2mUyD8DEZME2eb6Y2!N<P3R~?yH#T^}ui-grE^(`hI!PKr&sW9?gH!M`g;6L$JDr0*wwV>VkzV-W&02mYQ1pnBXD}$*IpVPK6fzpjGqe*!D|A4CAp3Qt<ivkJ1A!*-%lQuJR?1fn(6%TC{jTJj{RBWVtpW|c*ar`LvV+m1+6+a~P+kJYa`c>hbO(;^^?0Ur|0oWoe7wC|g)Jz|q^CkRtu;B9>%+6Gaz-dzajUwB}Cqs(ify&+C%9ZRP&$V+VGsQl<!vhi2uY6|(rTQq^uEHcfKxfTMD>n-kAOyK*T{84@%;Aa4$(V((e*_OPAW#gM{u*pSslh@%F#=D&)%6p*y!UQS(ycj#7qPpaHM*c^KoLFm+282GTR>_6as-$ml08J=5NM$Ctg?LX<t0oYU48IEYJ<s5-h^0<d5VhR*pKcm{d?@^6-o8c(KTs=l+Rcm4EmEQaN7-0AW2-POEyu(1>~WpV1bzfv@nswYz}Of--JoiZ90p$2vZ6sYBwIb#Za@>^9E8l0d{Y9ss*VR6IiWtM@y;5L^7R+y#Rj0r63k}SknxV|Ej@^)D+l=U^aiK8$MOSqnP{L-P%T*+W>G_GO3;EwK9hvdbVU}sM{TuPR*<V8K!6`Q_`wpUuw9XXvo_$uR{lFa_LJezs7p|8Ioqkbz^9i0=)4L$q1PQe`J7ktIvJ{6rp@bp-5=pYD7aDC19edd8YUn%Tmbj_^8JazB3~+XnoQRA9mQp7y-=s%gPY5ANrsdBe9d~(__(2?$MyjW_?p^8Nv*PxFbRMEE`nV1vCMU4-1Ok|4<2dwnJJ8&m0O$aO;{caL4tC9|U~|mi8Q9b^|qKQ-Vj_(I>53eL<{pu!|YW1*uPcK5YzOLE|jL0O#GbPDUpwQYy;|j6!nU7{#Xq`FN%#_s^;t<#3nEHM0KL8j;q6k;2gKw5x^d-Y(zZdt&0Y=wQH`XE#qj>v$SJEAEo{!F#<6|05;m?1q>I?KC3URei}1-WsQV&zrqI3Ju(#si_2#Nm3DgbCmbLz|Q@}zBu)LK5)dZ%Dm<;S2X88a==yn{{!Ec2Kb0ErJO4)y_4v$6I(G*{%!q(L`K_6_XAVj{8SfK$ZX`iZZ>P75B6RBk(7{1U0|<&7-3LuWXY_xd*xmVD!WnO@K!or>=WD+p-Px9Ym%V$*A(QlHd*;9svLuslu|knB65$#8r^etkuJB=70U+Q{9uFbU?B&H#4w#?{Rlp#GtQlkf4!-PYXrd$a`jIi@71HBA&3JLjW93DhX>j$GEc*O_!dyE=HUw-4BqunCQn8kn20GNOtE3-i0Zd?<qs#AQ{Z7hGlByfb>M<|WFq#V_FN9&QLX24u2=U}sl%`?6IkXl0k%OSkHq|Ov>)1T?6sk?EKIv+Y}HT0jb^GxvB^MzWZX%^-@~L_FKkH$&8|s(GVZ`4ndUFjZ5{PKQdIdAy$K6pZRpGMIZ2d9Ls$exNRUj!A_W%c%k~KphhAEtl3pC7EwlPDh;wW<+^Ub=s$0HI!X$YrR4+|^2(5EGiy6&YJ5bCkQ8gJA@kT?I17o?!o!}6?Uzv6AgS8M)XJk272Mtt&a7efQ=;1~dAfJmVu5O9^j+Zd~;CRYPgfPs=MD_V#^oe4#-_$V9$xsi3fvN)rYlQ#%ZILGN>kx#e`;49o2$2+xc8SHYTW>9F>-(bfgE61a^@u3@trH@HcAZ=|hp(LZBNEEVbs(DKjCO54)=El!_@Oe;lZcKC)O8U7t9Sva;c{z;yme485zqbdVo8~Z9T&zjNW#tNs69^0OVbn={?@C--%KMs06{<_p7|x$eqbzN&35>Ma9MpHu`IMD1;6?7APF4x4VEq?IN5_QaqgjS$bTz#85{xYTh3qo-{2On4STF3pL9D~;7M=stOFt5L)a?o3ywB`4Gf|5{Za%NP2cIQvVz|j9iXM@N(~jql=f5T#xS8&u|3n%Nh)`W;T}2JNy|5fV`$vR&&k5Oh9_HZO8(-i4h#BuB>tUvx3H)YlFa{f2f=v72UAbBcv2_1168?z7IR^YFc!_|H4ha!tA%%m4-7lrxbQ*cqG_X<LmrJKs+_UYF^lQMR*Aw*2C1=()=LYoJ%yz<lNr99C_ZQB$=fu%rTWuXrCU^%{QmI8XQjJCL&eKaW&npCUEVvZ#xp#3b<qgyw^ayNMS7;t2NS6*DyLGN=%S#T137oTTwyGCq${G`8zg&aE+Lhu96%i^M^IjZ$|$i%bBb@%pQPCRa7RaNA-pM`X)E<y*LcCj-;f+C%G~c4*}RN1YTBzv(DbWYDC3)BTYUUH(96&C@E4`gaAO-*u5bkHDp=Sfe$cAAU4|=)i0BHVhvAA(A~AZ^g%y#6y6(77y%uVZWII8yl(Vc%sa6avZ4v)8bX(}^f^>d7<s<onfj@A|{q8`@1ONv73%xXP%4JMNn?%r<%O8KfKrz&TzPc?9Urx;TyEFC%{rnNNbzf#Bm{_Vss%)c*5OAEr-Kzs`OV#uj61}pEyMht*bt2<lhQkS?_ZsJNG@t-0@0=4PfM=?a%rIT{;qn^@#pJ2>{bd0K26LCvw66jqti`+H%Lwm|B1<+4P=|0V_ERWFa-PeHN@X1;w!@2M_O)T|Hkm!lO?kZRcce8-Y3V8~!{CGqDeR3Wxv9Ft$a~p{vvF>b>R9yW=~-Z#Pz(|`rg|bekx{AS%%#X-hQJL=aHHXj)ZPfVnU$pN&yW-pJKwPve>YM)quC~l;9^e1!Y%!WrMe_d5SpK7_uV@mX>@Wc*$PIvw|wAxIg+i#Z<Jf|-2)&|NM-$sXRKi(wAK3RnfkJxK6YGycVpEUt2aC2$`SE&fDcbeujg8U#IMoLY?t7v`Ee)T|BbzFDCl?InYE;M#ygAkmc4ar%#JHgcq#t`ePjh;-btE!U@B@VV@OH=P~WDw7c;){@Zr)yzEpF3zO9T%kR3GV7o#O(v08stdC*9A3{_>{k9vJfbQ^jmF;NN(89iAS`{-^^?w+|vh<ghkn;U1zgSjG@(l16&EIlonGJDYRt3vK-2S}hec&;p3I&5xgRuz!|%K8fjIpFf`cLtM5UY_|{HZDPu@!!w+c_$Jjj0T_z+#JEW4;O7+JVt<2gLI$Ys6YL~sQ4D{xX?VAAeGK{>qh6u-z*#>*j8zigE+xZ?`Qgb;~dka5>DXm?4l+Ekg{3<!)?r|Y1g*<+q+IaCA15#hs?KrTl;eaU@HX#)f?rz>L|SD7^q1C@ht!BzROc9wqHN?{S>aUpbfxZv6MHGx>OIB&+x)`<x|_QO_|oqmrMzY=1*ar0ZtcRf*F+PIu9=kTI$iYeB9dT&z@<AhAAs5r9uv)OGqOLb~R52l058d(6{c~Eue=w4lJ9zfAmlspEN=j>TFygV|>;T5D14Vz$<~jeBZT3Y<jG;C#ERNDC`vf2nD}C?zd2(hZ{;b3EG&q&C7rlya{i{l|=E8sOvl}RZCh1>s(po%5!WdBI)M^hkYmjo-L97vYv#ZD(!W4tgY-JNC%X3xfH~Zyk*iS;E7sr`x4!z45tISG@{ezjw&Qp0;)s~F0-t`wOWa`qJJ;-4#-vl^j<y&u4p^9+Xqb06Xfp+NCe7d-6$|tD23y?&RRE|uILGv+98ENJ+du(AKw_;;s)1oSOL-2Bv&&~BM=3wzw!OD!8Cix!-j{N6qoTRHaO$+wMV2WKM7R82myr3-V3*Hw^{o^;z*ye#g7!NA&KS`*&sb`6|tS%mgu3}$&A!<_1N?8>GxyQ-^d~RE!><N1irL+6EYvH0f&;Q?#9>xL=H02thpn6lv+7DXXvejYjI$_X_<kC0!goF$yXIDwyKc<+la0NY_74K&f)H%zgCHnZg*&>$sU%fWL1+yY*iODAZDH`ge|f(Ma2_k)bQIU!A(f`{(<aOL}5n9V|nl;y>$1ji;=sEVuJk^e>4<)lT&tYC8r{V<X17irAgt<WNvZH4i+iVEnFCrg>Mrdq!-+AXb$%qT)eLlfnX*>U`ZiDv*DEKESIf&2hHRsdV#@0r-qPA^MMvt6Io!0WyVO`v>Vdg1x%f_!Gya2W#=k`H6`M%-8o*=x<-p?pZ2BX+d;D#kT>k;F9H6Np1)?6wsjt15|TU&bk+<@X?g?XGz|+#rxpCk7E3;eL13}2Bc)1fahAwYVn4c8oQNx@?yn+{5^1MhU&c1-e#_hS@h}YZM0`~NVY0H`2c*M@Sd6SomWcFZAY$W)GL}w-{G0jJ1ie6U;cj?8#_;<w7h@9qk!`%wD6zggNaYGSnc>{y6nil5YE?%?Ruk<1mo+P(G%(%pWRqNu)FM(V%^3cXK|!!Eeq91ENGXe|vq+{}sA=gyFmS83Z_8D-9RYqhWHJF<8)t0Fah6OCV=2}J2NYu_F){QZdRitx@-I_Y-~=VaydcSo+p9}9pJ7!kmi>))iP1;#=`bU8e*MtlW5iHDB8QQX@=K=fq%a6@algzZ%DJ?TC5XgUsCzQtWt()-L3gm68Wtl-8gO?ct2R@1UQ5mx?mQW=tRbg+9tgY5UUFrzG5ixzr04tY33h#)G{w%Ss<(hybx!A>OL1|wC2@C1RBtQX^LCOS<eEa%lMfREUXeXW+#z1E>AS$}Lnd1)Vmrb}j6+u9bNUg|1xsQ5LZw;@*Qi5rxLuIJgMB3*R}L?B0szl8$A#mH3<=ile2xqE)!N6^5dIN>e&*_{f6u9Ql?Q$GbA82>E~l-j)9uGPSMla1D?GE90yCb#UizI{?rc*svt1CgJMLStubH30(7C`!(P*nSw-X@p;lJ$9H;*jtr)>%{#X}R?cQc_1+O?dj#jqR|b<|d1=M^{ugaY_(kx6lOQUXUi*u^jbZQ#fs>&PkQ8?2p)(9cDD&zyyGC&K116oAmzkpw9bV3#`a8q^a9|IZ(fUZEng(TUkfz2KFOy8U!pazlxtz7%^=SpVXs_bgwh_e*TtH(dMK&_J^zc-mYU=^$N5{(#_XeUU`?C4E4x3zpPZ+lwj{QIFY;^c24NJCWKmAusNz(Q^_i2x@Ds`0{!@lMKF4df;L3LdBz{BJcIY_umA$Kf4oWupZ&Cg{6R@RP>}V84pqZO5|yJ*NS?;{)qlOT@quU+pJ<oDv^w|;Op?HD55Iu+Nu5y5AA4ZrHI2rhf8=Z&9xf~F+b3}o^L7Y#g!}Pzn2T9Fx=xo9;fpPILYGQfg%_pAVg@x446vDrm{4%rkr^aMDYUawtk^J#%^EI)mBZ@t*x|mz<5@_9Jyj0SN&pRIbxR^rmA1KPSFh?xL;f*8NdB<K#v*=1&AJnLm8Map1)mdao6eL1RU#@`^7OyzGAM!<R>XhC07MOVPicGsUWx_qJ54OCZo`*8yrnHqf$Ih$f3jUVdDl#adcK$liStM69cY9bt2!ZFNSA`UbbFME#kT5vSLi4VBa+P38M}m@{t?5S*`FkM`EuXED3E&+sGLCq@5IGO@BOaW)@-%k{~!GLZDmv-k7y8#o{%^?wbDLqM0j<@Vhh<j$qNP-1fQ0M<*<aJ?J8@<x&kp0Q@}WZmn8dHQ}+CwPB*-hi4m(zw+D~r(FdU3lb~nOql%%SVoXGe?_Z9GtXO2P*D5R*2B0ayu-ozV*M0)j?B{ym-4n4qfA?|MMC<<Ygc#{)$B<mCuoX;jsSbCU6KYPA%G=*!K_C<&Z9Kns?F`lsW#>yLb`ec)Z86TD)pm+?sQTFk-xkhgbpt(hUN?BJ6S*igxEtqi16D=Q_^YPm6e3iDkc*?erJwC9s$i*MD_))VKTd+Mo!K-09?c2L%fu(&Hm2o>e!$0yP`mrCsue7_JezC?}q{;GX~fRNzmF%^#1+ZvC*iO{CiVSS@Lq|2DzM%b}nYVFjKayx<@Z3&HhgJJJ>3bK?mzW#4|v2OPcSKKE|eD?C-BuU^CU$@y~8U)JCD#18dl0BimIVg@Y)BaD(h|fh|ppm`CC@j&IPL>~8vpcLVyMfh%da>Fh-%Nb`Nrd%wHsN-)ilq_PQvf{>P!`H)8_-tr;%n6i%?+_+W*V;HxF?tP*O@#Ib`;s9|%IkRyod5Yj-4GkyqTar4fPkPxzga?oZ1Zy_4-fmfTGa^+<p*iKsMa)x>_lL(g8&BrE{o1H~0Gp>eO-{!nsHV$-Z@$*sIqSk#t7>EMw||NemNTbpm|=@;E9O>54`N2M9m7`~hj8LCIPL-ARJ+6LfkE$#<)C-8FVsvHn)xd8n;zKM4q@HURzJU@4dO_Is+3sFt`iaY6xh}vlHgQ^2l!xFrb{K>?vao^^@vWdQ7&!M<&c8-H(Bv}%rhk2aFOODG0Bk$aK6oLT9~pT3o-TDka}f{HOn1Eez8SChhV19qDhV1dSrfk!2b>>?}iFiTlNRV{f~%NUwdP1MgQqUQha;uQNX*l06l43^EXwolwJ}8^}bc2q42!&0=<8ATaY{0g_2#lCzcsqEAA$>ASi}YdJSPI4}w|=xXguc$QB!|(r<sX@Cr*^02LvHrX@)V$%;hwaPJ^FmAz;LF3TEPSR~8T>T`AmLaLls%QmwCGfhJM(4ZJBn$N&E2d9GqF-GIh(FJF*fzVrP5T%`khsUc_@7Ez$VL`&~S6Go1wVH~hr}B#lJ~siBAqXUq>KgsjQmhd^=TM}wOdq;T#kd!oUye3=kO~(xk~bm>AmffvDJ+9$k%qz6Ow4p9S7u&*4r>O!OFi$FnJ=~q{REnV;haD;8Q*U7z;|3Rx)+{{8wkPS%sSawgZLb2%aIU?x_eQ@*95IZ6zXLwuAY>{R%mFD4uX&^7I>L7_Vb_%XTRF*`<18I>=jZY3g4x$5*3nZ6bitMOr`i|S8?#isvrA{^HN=jQY9_E_reMu(E=HkR;d#Q^H>=7C!#`Wp{4b28L*E?R=DC{O)kCE*|w;>UoaIZ{ZQYFsQX@SZh88It=FezSw*7Nj`3fhx3&!WPFMyuj`}ByQ{-{dGMc<WR)R29#}N-58?SjXo#}9g=?bCtZfH}wwUt_yBv?BLY_QM`=zWZ)$Y@(KU@G0D?^L9sDIv$)>$toZpRcfFyIFW~SD)Ii^3y#&+Vhy?XAr*367hy*X*sr!JH4FbFq<*S9};P^bns|oj(+c9a+`pibfa+S70?_=)@Z0X1rhPfof0C8H^)2;^sx=N=*@y<E-1=o*$~()c}YkujtCMl9B-8X<3vco0eC*p_>ILENes7rdBbmdWT|(uS%7S(1kSN)io;X&B;Zz4Pp4}ffc|HwhORh#gUK>WjSCvgR*NMn1V0vKsE)s6wO97&d*A$qedl7O-0_PS7-kKARHVVrYWkM_OhtbJ*eS_N4X5aR9&TBQ_4+@c6Ov<AvT-2hJ2%nvF$<T#Rs7V3=Sqt_bmIs#p(uY#@y-uTw*Vx5ZD%qOgt4p};c6)oDV_-V8BfUCB}YBVWgqcf=dHAUWp}XHO8JadkAs-OXmas^fzL^fPzbjKEaJ_u-Vp*8R#fXY^U^Bq$`{0{yJQeUE7LGpF`^bp(EDPW`Dm+yw+fMWMNo;q>0`1Z1&f~Bd1fkY6U)2}9tDqqs(Cng7U7&`h&@z>W#lS6kO`o1zhzi80ST|bqxi-LB-DvNqHn+X?YJVw6lAz_9O_Q2jVur7>KUf>HMU@?%Ple$t*wZ3K$+cNPJ-*-J*FY61NSR3yW0NZ+AGHra$!K7prtvdTl*`h7h`_B)^cMZnlQhI)7%M7vLQPi8Z7Q!;m_{oB972eu0JXU%8pv&BuC-F(n>F6WWP(FQi*C+&4deWjM}Bt;1V)SKvw{=z<i>x{`4mhQsfS?YM-0Le$eWrvE;pW=Efu{b5Dk|^G!>!po1**dFI4Zb6k9qn9rTb|7^TX&j=8W=P!#I9ZY8Wwd#vF*>OB8?9u4<xE(O)F-X7VuEh)yex8~~vAP&Yn+`LI4_VbT67kb(ogN!W^yx=cde=UC_i1WAd=VJF&ZCK5TdR3pntq)H9!x$usBX|vG#oCm45+l?X<RC-JB35@#5#KCV0x62pZ3{q<=c<?<sdI}@RX#B1InSSt_G(EVUjO;^gyT~&qr`&M5Smng&hO%u2e<zuH2C!-#5Y==ZWjbr|2J8d-q~sG4;rSzo2Kg)XaqC(Orps<8IplM8Tbb{g)k$N54F0Hqe!sB)7iN45!Gl$vy7?;V>X`ln1D^6vWQNM>*g)880)p66&1xP?>u%DCOFIL@@C~2u5CJ4&OcC8-i;zuwTi&@69{`nT)4L!Knfp4>7TIm_oOl-)Ch*8WHvQK8qt>TDemS;cdIaqoblMX+!Qe?=vJA$i+?@lAb+1G(uSr26~LqZg(MS;vntFGv<PW<~PlAGfv@!mG@mS<o^VUusASaJf>5CTEC%$oKisPXuIg@huU$H{chds8RQZ9Hwk4Ag7PmZ&K6$Ys4$y1xb7k#XKmn6Kch&YoK_I%>^c}`_8_B+oA>OipVBEHn!1ZMgqU3l&w)ASHL*%F{W@L}<hrbNT3~5K1P5bBF->we4;rMPWL+GG<|?bTkl3{&E=8f<v5pOFmYUq4ia*wG(Du*&T&C5_Fzi$Rc90JlumC-R;i9>3*-Q5rC3KFz0zJ3JKA_uRhvc1UR^H5ZW~pfo(4!=hR0bT(Xv|cNRS&^*3KPk<#EFx@xnH<!#|UH2N&H|LW<cr^*yNTaFNPA|ls8b1LMlo^B|)R2)U1yC6=hZn{`V40I+jd-F*};>A!rYNQ`1<=?z{)lGvsF_<6Y0<xeURyQAqI-D?kDhCzRYr@-hIDWui6rQwO0oQp(zPAcYkEMeY|eeeTGKu`sd=o#GwE3+Ny`i_|nLzcGt-8`i9Ue!yvUWFI1l{00>Xr_oj@P}kcUg_}0%ZO=@A&)^)nA_P0Tf`qUZA49tTu%(5<+uz9WB$SjL_Jn(09r}2+I3r1}K4%~;L$d7D?$$L~Cb4awZs@UnP#-<)Pfs(M${`*{*8@P01{uXFhXOew(KZ9H1jr`2C%W`pk!`@0a-M(QL3)29p2g4l<9aMP;^P9VP8~_HKnr{P=(6LM@-BEnMQ|#Y#Z%k=7!h$!7K0_<mW%9mP+j^B-rN*F+zJ;v;+b$AdOC0~%o8*iqK|Ow8X)^z4w3N=7u+%uz5@3fxJWrn$5QU1$(+>F&B>c(pCOaYuL0Sma3V_-I?Q+xD~8Q_d=kmg>F|KxDSmUiYccDGg^@D(uO)v(m|IswImEbieJ1_rwxT(&$dNzF>$DdMT<k6BNjOPCb|=SSBvrU!aDcPF8+kur_^@Uz&qCJ|2&ntAV{qW{xZ%)>mJG(Vun0k3Ldg8uXlzob>`#59>`x@ARt23{hEq6dJ+-k@`FyHpte&0=(X5hg?th@=7l0Ru1fr1Fre@zV)5-yLW#6YJpsqg%xXqooIf^p&lwS?b<>2L(1gpy6ehSB3i|T@x6|%c5Hu0CGIvpj{K)DBwo}3n=3h2o}eG%Lfq^+&)u@1*N;kCl?H9VQwvW((`;WLLAQ^IV@fb+)IOZG~OD6M8y9*}CQE@aUr<@xIeB4%wn)e5X97Ohp!$8~LRxRt|QlzR-hRH&z!Hf0eO=_1HI0`?o~Fy?W3Q1|8-iD>2TtWD2>HQ%N`0mfj12XP^TPY?--<z?NE6<2Xi%EVNIxn(h`YTT5ZQCN*=)*Ad-<{cxxKTa7)MRZ%y8F4A8jhD8c!ecMi``{{g_-WOz%@oEw9z0s?B6qH;HKir{#<BwWa_BO8T1a*k@22}~pIUk~C^%O_USU=;1u4Bzq1_s;7ru`!W4#UBf0T%`MwRP{;Cy9s{vvXWa*WN`lX&>3wI4v0=T#@QT@kzsgU^D!k1GEq1N~=I3lG1Ci}o&<bhTX^Fh?3z^az!W8;?)pbm`>dGhDHA8*X_x#i25s1R)Ot7S6OOa~(K+pd)zLDK&4BOvo!2<Qm`2Q6Y|R!owrMgM8y#Zls!l(9haZlzMA7Gu;|a0~k8a7SeR8T#^qQnoc)9Mia>8sCXc@KELXoLK#*`EkxQmRHn`JV35%&H=ZEDt~SV!Qnuh0DsC~OD)sXlL{+f+Mbc_)cb^uMKp!*^<8_&v(*@eB<i31xCVva$osn4osLE0x(E$~m6|%S;TU@I`fa+z2XW0i$6YGg2P&kN=6ac}Vf2*Mw1wkUMD-55r;?SnKq5pgLcgdwTe@?<0gU7wCTeM1~>?x*bDi_Hg7JI+zU$zLUVn(3{0YV*WkGn4#G261s4yK?6WKrlVZl;d$`zg~fl*q*tV|p{R49DP(xSG96!lqM(#s#n(LY8rH)z(7e*ls4<tK9u(!5*V`<K_JB7787ME!EMcl(;Bhpt!Je<BIMf-9hVa7F4xL;8CLTC@R6jP3DldW1za6Q}-Z|!Ad|Dnu0jy48bLjIU6*%srjDokp_p`H{c+#$eh?!cuh~K^ssc8q7;UOqAL&eTkzxoJX*YebAzo!lqtsQ_&#K>JUWtkhs9ii8s1LSEEJg(ON)28YkEF4(}Enzj%V+^st(<t+Bu0YF*S(DD#)(xo7<Eo88|hoyrv`ZsEJmKjb@*|TBH^9LVP}Sq6Q&&3``?jYKGbLSqt>{$TPLe|DlSmF|3kOyK)$|#3xuPatLiF6cw9e;`!T$GcVu+h}*CI8gJ2(wI2!jsKl@(LN3OK);^DY!?)MYLO`=AVcYNfM}t%SSdB|1s67;Qicr#Rpp^B}*p6{Sf?7{yq%YaSzJcd9`}dlc+d!Cy8xlNY`alK@^&6UozfdxZpqjog2SE$3WdoPh-l|!lIq4Q`GpLSpT+-p49f}9|(<FxAstFG?NhtY^_>j;~x2zEwwwcGe;FhTmmlVkZs4vzz-`@;<F#r)#ME0N_F<@2+R3=<jn98@(!IhnK70&5MxnQ~4uRsmVSk6S;Ivlp5Or`pI&5~1lqSFQQ3taHsgXC(fHSi+=xv)}QcIsMFQDkjPy)cvdJFseJ_lN;_<>hLU&W(q0vG<qrKbPNYTr<(FHDk-sWlq0YF0OLBUPn~n$fRb8ykGn7r7UtV`E%wo)x}AZ^tg2@L_9`(kc!*G^wRQ$?4-wn?kd9y>py@6<v*sLaaKzxg99XPX<evI^Ga}(^rfOruXiU0DIIM0ktvtkh+=6&-Jee`@Fv<P&k#ZvY4N_Rq5qV$AXN3Bx=y%ReW4+2j6%mVIdM4oLWbO`H=Az}o+tZZH*M?Tpe%)~b^BP`p0|&mBz3Q)7|@;{Q1vEel8`l4FXg<S7oQ;H=z`yw*fHzOOSI<7C2Oc*?v+MPg?u@s>*YWIAt;ljV(IkCKy1|E5)X9XqAkM}Wqf@E0$UH{P#vBr2!pj>_WmzX$#@~YEMC_5e#NKFYd+Lk@a{iNvJ?nNIQN8P|6WD_J(MQ-%@IW#v^GH9!JE?P@@qcALk`Ar;48yVRlo`B=!pBxOBUm6r^IPEJz_s4QQ{IMzzd-!_i@DlMIBQPOSqBGni9}LEYB2A_@IS#Hi8=vcE(c$=n8t;Kou2igf2q(&o*+qXe5{xgI{3#!=Y*PN>6$HVkCIzs7UIMHjG~6+a`}0K43AVG|DV8!ZUxQ5~%h4D@3YIdu<ez@?@}gPRae=?qrA_;x|&sP%s5O%<q}JV8YiB?rvX{Ev_Z@<M}H7YePes*NvkdzsMNVgs*;UkrXYLa{)$B3=sYlZBJLz?m+L)^B%fi<P9KtPLu)QxqJ*q`xxZ)cG5XRDzJx?HFu(xJj{`1)rqgIpAu7kgUqsseCorsQWApD5F}%k(?Oaxc31***1V*QOV&Xr4(xZ&8alP1--V_Zf{?k^wPU#Pv)%%+;m1pBIuOV)-L;ID)(6P*5StV)ssY4gMX$v|W?_ZV-o0Z0A}*^Np5|kh6WT*dD70w%5A)z&F%J+erRH6>`kv`RSr14~Fv;w5|Ep9EdRDx(J@AMkWaXS?OYA|-eKWstJUw!QpOa_t+#EI#qSU{!2!~_oU0oRjj_iBWkR4Vwt?G%GB?b;Swb+BG4QKeqUyWEo#yJ|MKoaQddF50)NMn&ek2X~T2guVX{3(pbZ3VV;qpa8OHAF_C?s1MpQnn1ymlK2B(7&oaz{|Vmn$}~_CFeWoZI?>0Pg!&?`6<|F2cM$}A$jD~bsDrWGt7B}?MHhsPN^zl9+{#N%)Fvjr_XECAIM7aXOOZbD^}m?B67HTRCWnuQVev6Y#EPWIk{YNMvq{EnM*F^7HcSFLkfK%DPfh$2o=wv(^0jsY^;pUi{bo`TE=3jE|<1DoiZx+&P4c<@Vr9Iv#a-vO*LnmI7M~4kkL9t2Yk{|L<}aDm?mj_`1^U_xI4TCtXSy$wPF^Jw=c%QF{q}MvGg-*1X>YCy~w~6J!14hc!YbjCh45GB*bxNVrwjJ2{1wJ!@Xef{OR=<D(ZSGeP+K(mNGrt*f(?ZMQs>H<U-K9b7n<1Zrd0=bC|c;7$3W9s<Rp&!zm+Ro-uye3cwhry4#29WwC_HX(>LA)D-nQM_SdCRwdkGSltB+8YZvd%mg#!Wu%=}xoV^e97}Ca(w`$#3v`uLsNywD@C!&(=-@!_sDwR_U%11(frTJJ`b881Iyk+N<?vUQOBbr!vtkbnPp$~0f{Hma8badGXJ!MZX16@F2no_CApt5^Ws%y$w&6W>v*yA@4HW%svd@|yr>;7Lp?(6{@yu?*0YyY(ZsMukmoRqY9;m-o+}|t+aCexsF9Xo81z)<SZ{H%`Jpuixny$8TcFu#nSP1Msg7GeE$Y$>NH@Du7HD&XE9VLQYro8D2`oc!pLGb$HJ)kFT{Mo&Z=A)0fEt;4rrlw(E?h6wp_#_F-0?<jQ*}E&NB&OPzJOVYew4}ktq?1Ueb~*nk`j*ASj(TYVdV0Z)5YG=;dc)T`l}SzyjB&C=V<!+}@;U=QWvJ(>872`6))^Jm;}<_2J01F}39?)4PmKtH`<~KNlYc%atNvG@O5g^?++!gxPhZ<Y92(b=OfuaL<=#V*O<W(aZJ^A>GJ+tCouNwgLeMML$t1j*udj!D1bGTQT>xJjl=LEWqUw(<q{z~=>u~c2MlF|*D@6R6SaFET!Ddvb)yt^IfHbODeLx=OB451cowE&A)5H)|X11R=S=qxx<c^@)i5skZWvk~^`!ZGIqawh!uf^4|_uhl%)0@PDvs`$a3twdQ={$U2&BI<$>@&h}cvqxTODF&LgD&^Nh3MU~1Wgv_{glt~asM%yLik@`(t)1N)!->VEN}Csmo14K3rxOd1hM)`Vtbvjm*<Xeu(f)DXQwor<V>ZbHV97eM?hp2(n_GxMm$>i>M$fsZHP`H8<H*rX-qM35Ji<r2PZy@GMh%9BK>-)u$o9tWkiXcyEY{V5m3+6q9}@Criq8eq}d|xfCm)|P17(|CDaSiEiH84|BxVh7TO$dsnX_Z8ss!h!f>J(?`1n6&KZm5_;CH-u9n&qv!vTpERt;Mz8;UMz%R#dVBM1uB588t0|80@BF*1yYWeT|*x=KRxZ~D%6HPA*(RB@;T!~FQ7@PR0HyZNMH*qyIT35F)4K37a!?9ZXB*eL>Au&p05jLfrPG~goEmNW-cT<mDBEI_c<<2@95atunQBij&hD*dx2?$yS2=`#pA|LXp0y?wJ?61RdFYz8G!F5;VKEQN7QB6&SQvg7oed|9v=HEcCSjbyaZ=N57Qve}F!xd%N%%A7bN!zq&k4Jst09OyiSn)a?0cK)q=hk%o-slf5219V72*xEwrL?EnBcvqKw7Iml;}eN|6KI5xub>kur#REiTRJR!qb7uklhmu69qdvT1q7zcUM<oVs;z@c@bdnRK_==4T@ZRjV`xu$m;g^~rRzI!6iYHd9?RHQV#|08a1~L_yN~T3@2XLnIS6JNBJokO10C0?9VK-bj1%cNNT(JB0$Au`tNTG~*9#_fw4yXLo`i{%bnI&s%PaIRWx+1Ed?8O$<H1=R#Ca(?SSQIcYs(KTAWqcTe<LOw=;s!|cWhGKLu0EHH?xe=-D@(0DJxMh+`gRBb(D;w9HId|A$Q{sM}Q}dnL`+&72**ww2!odrTYT`?UxrmiI1dsmG!6gw`ZQQj1n}Vw-CJ<LU8tB5u}64ul)#-tlQZ`T%+4016?4rD~Tg4iq<wcC_{X?ysEQd+3sfnOQ#nlp&A#U3#_Sjjhcabi9jtWix<(mm+MNKfhTg>v>%j8QDHlE_#~zT6KV8*_(S?3EwnR!q0lj4z*`*aEWmUL)}>1T*Qi*~|3Ai&(G{P{o6O=Az$|v##ry7|NS|jjEa1lMm?O%;B4;M0t{_IRONw{7uh4yx^4KSaH17m@6(9P%PcpU0bfz2KsiFh!Co8B^4U@C00FmP$0vX&4>Kv5ejS;VSa?2jGfR|#()f9Nlf)jSA%h|pWUGsxUy6}*WhTf68@MtBD7sv&t%`qmmA!q0Sqp*7RIbn?RfJ%ck0ZQNu(}3y(txaWhVnHJgYW$8_|H#p3iB<G$uLb9dmB3<4Th4PYpF%nc-#FmOM`X^DFhf5EtjdLzxOt}9eB;c{QIm~Tw#MqUQs<p=QYZht%)xk0Z{uOufM>3Dubj|C8QIac=MJ7NRSE&_F|A<wA<UO2JpwIWer<dU07@VWQZg6NkgK*TZ1q0xKHBozZ#iSrq|Ex}`t%S*M_6fj=}L^*I}9r?=haHaEwZr(U|UY=R}TGnz%shz&V8VbHRYF1@`p>ra#V5zW&i|{d*m0erMI?doOudEJYDB;&ZKRSgYz}1`I<P+%SQr#H$s6m`zTU&8d(}OiXa4bJwlm9eQcU|KvSG_HT*bvRO+7aZZ&T#?P>S3=J%j@!`S+F{$GFg3S!uY!^ll}D(+NbYlNzv)fuQ_^%N5Xa37b#b~ySq@#jWRBhn5b#hE>HG46Qs0g>3`GypB}MV4ReIZkN!4!%F}ke@!d@h)psB`@)aJPNsuCtwesQH?1<_!Z)SDosT8u<1%upX_au^F}Xd_&0VzpWg@`vSLB3tLGvRR{)9BXtMB-kqpx4P@Di){I*@_qA#O2p#?y^3?7nLB-b&Ykluv$iddOAG_~D9^y3v?ponLV;ayUGAASpywpTJEMT1U`RucJ);geu)7(TX@+uwjSaq&<S9VjT+1}zh+swH<5XZ3TQ01@Z>Ct?QWc5)Z|N+rA0B#ke&^3>f?*gi(!Hawm^pQT1X3|v!vF{M30$ySM;CYs-sM9ZmSX4BfkHejM#@Wmo=IA=gsb~ls6hlMwNGfgAY{+-h638xO<L4iWm9>1sJ#<aQXhA<l?YSn76T0AqOa*tnxKhmZv7`CeDJrUWF)Y-dW_&~YQ-__8J%Ku9%084sshsQ@MeR|_kFUdsL_J{Q41{qCmAehUemNEDjjGDYCdD@sxX(B%M1D=NYk|QZP6Exggd9lF2*O+G`@!l<mWc=t4;}KbSbg2p%P{JupRx*4R@di{L&i{D#lR+H<FV%9j2K<b3;Zr^J6{{e-ixxMAn-(_=@S6|tak;oDVmVHPqu|9&Rm`yLA;x*j_w!8P9H1cR{WMAdoNP2b6}z&5AW1(QjbSEjq4YD^=$ZNswfyftONA?T8qdQo#`T-cHy%8HvrH~!BZ}653bX;;JtfAlJR=yM^MWcx4mG>K<8uJF_<=tG$L8%!U})qVQq<9sJWVJ{F$089o}BHag9(YXKaz&1q`hPpa&@W@v((aJ4C0XcrC=|kHC?5jC`ZQ;354i@l4z!&_A`p_$qKbsPAk+hKh@+;WJm2#jTkU=HdG9~>MpGA<ZN6&nS;BbC)|xTHDX{wa1;RBgDf!IhRY%o7&ui<$5jUtB2cD?X$sTzkqk@{<#^6;wHoSymvDm<Bj;EJp-8Sa#nDBVl%~SS5kEyg9xEw{7i&ZSck4DuzwFcZ`t_0@R(pl$#s~}BM*HO`$0XtB!EtYbD$W4Z0N?K<|I84}E$&@+`RUCXW0P@4T<Bz=aCa$!_30|*lDS%#tiPBaG4_IqcOt`hp$V9nvA{_Pr&*=$i5M(t4x0vy)7WWQFF&G%#ewBn^)OQQqZr{RkNn;dTTg~@Z*i?<p}1CmRQ(C9KL48jZ=2vT{P}t+Xs9ajflw)7S^9cIfJHN#0b;T};g_?CS%I9?j}8<&0k*H6H1OPX%)r76tDWR3!pF~RHi4a;)IqQsvaDHOK2C&t1*uM{y`_{=%0&MC(VLW<fyZR!1(pDh0Ez(fj!3m@u^o9Sc|q=eD{*G@Zzjo_hQ~`QcN5SO`tmcSKsU3g7?1LbS~Q;L7zz`MrHweS*AlG-=b%xJr~Id+8(3f0xpA!i&QI;nBPAr#L8+OlA4+Xa#&@O3$kvl7{gs&rPS0aGQZfv}<fzEm3d*;c^C_d@$|jLSHa*8xTqyI^xp$+KOcjZ%yTtbQmE}$z8LRuC)9v`)(FBC*^+vWIt=1u@t^fO?6|X)n$GFzI>v#S4maTAD-`sWhVn6AaKB>;%ZD0Sa_%kp4s^iZ;R&Y>ZVKNXBpv>?qT%m|j5k3oCIZ)AT)kcrWE5Xvc(|#p&YFsBbU49f@H6V(G@Xu)VFi?%fb^~>wVuqS#8Q?1i@g=H_OkN~&nk{!*S?}sw->A+T#M)kxS{ixlnCq@zwZ$3duI2vU`kf87EH6JP_P;nLn`x~Um-GD83c2U|QkzpI;ro%4<fO9JPOE*9NY!k?{dp$WG;>$y&f^6FqxWB;cBr21Ab~hr{kNOdwKTNe4`aG-?cgxlN+S9DXFjFP84A2M3X0J`XnelDKDa1wg$5b(1sfrmFIGy2h!LUT3Sn4yfGLPBap_3NvNp3aZU%xu$PyT+2t||-ra&vcR`l5XO5(j?aJ5;j=jtnwfBo=)U|?{V`0)5{?ehO$?{}>FwtuOMgrevp7atg=>qj#|0i`!@1cJ`hffJ~oh!Oyk+DWmskZ7>fiY28wZyEa+>E?a?TGI5Um_GJCzeSG`sI+@#HG%?jAP6uxKrAQ|OhyyZ7BR}359FYVRSH(5m8cm@MGzSV4ge4U1VBIn2mlVWs{9N#w0w%d-)p4^cNrC^bLqS`#bKgXHrUNT$-wkjg5dNY-(aJ4{k~MwsV5&YSR#U+;%1zU#G&n+?4t#Lhituz?A*8_561#e)j&S2aV&yY0P!k)WXzYG$N4wPdG~(Bbr$xfdxEEu{fJsAq2Lh9a^0$Snr36d9+3z5<3KJ%tl{JxtZuIg83`hY@s!0k9Q|-}^)x!4o2Ov?2>qShiSl8UpPAxv^SP2bEMOxrd|<IW#D}c(8NXQ+RIyF9mJ1ysN%FtbZ!C=dtzA?B>g(T!z$4Dw`WBaPz+)cV^KQUAA=-RO-;GoP!1#ik!QebvZLbY3x<hkp5;tx)U7L3vvVRmEw8vR);p`m`pL#exVW~CXMVgF>at0RDvYkTBh!x-jI|u!fkX`4kGDQR5uBsf?3=`P?u<4%egD*RIDbnLnB6X)b4dPNBH=Q}qoVNK6+B9pL5Ct(}oo9}S;+YXEdbS$Fg6nRi%H9T@C%Gz(I}r8LlPY9bb5N3+wUx|ZnuFGCQ-lLMftu^6+pRTwwKi-Tuys+e^W0TsY=RyKt5h7UYM&m}TL^hhAt!U>cGp;q?6-JHsb{7wE@7CPc#g#)MqH8<tZ5hO>04JRo~C=~Svj`FbAV)9dsC|(W@01ky&zY$8zC7<8CWFFLjW3wBM3I5Krtv}<}xCix1Ite|85M4MZ=lUk07Vw-DZbD!0MA9qqZ`C!A1ZB>=rk89&N2^(Lykw#R5kiJHTO2b@f#Y9;Tj2bQMa3cNnq&fy#)+{HGVtDkUkq!l1%COo@W$tfJ8}7xwaS8ny<_o%hRviItw%8mHGkvnTa~g*`51K*G>~@6-uXAn990;zVUR2mmBhIPhlsAUlY?iu4&>;g)=zpet-Ws0Eh?6WyIu{Eu{;IC?ZQs@gnksXcAYOeop#!J8Uf`~pHD7v%Ms%4UvOQg?7piUW4U6w*n}<y<;TXlneuMi{PH3fY8&)@xCKhcDs9N<?(zYrL4Vh4DFwyXzt9d_7&LC)NQlgf%hW*ie3ghy@ol7|AMvy&1k?)EqaS!&(gLP{Z*Ali%^R+Tk&?jjkS%lmCvwz{>1YFk>eBB_VEaW-NQ9;i+ZbYyuLsHF~3NJhZ71FU+P5Je3-UEx%&tJ;(#`xrWk)@fOHGp85+HfUuk*?b$^eOcbDQOu$hYELuieEFt+|vglc}0U`RNHSYozgWJSa0{ysrtV>8m#US@qIkGVLij~_JlI|)bOjBo}4K(%zLQ6gJFFsGy%|>NWQ*Z51R-gca05A#R+Y24aQlu<WQAEN;buQ}rgerk=e5qJImJ!9p1bIp{2nijqw&R4Sxl^hCkxpXTKPhmwpIzH41E|7+*C4Y-8W+TBGqltYQ@l{wPN$k=nQ}3*+LK2XZCgl|TrI@|Nu63l1}Pg6ST3sl;a9xBD|HANi+?&s?dwN<Bi`H#EhD5bs9;lnn}mH&PS^h=ze6|iZ+_N3-o)e2n=Q|BgX;CBrJb9$Eiq9yio<lE%Hv6RkF7UHXk+xtofHrZ)_qi+!1t5eT(wJ(EaB&m=q!|I3r>}IwbLdax5D04WoRkj2r)ylZv^6=9*Co7by3s7LiO1@@cstATS%9}+mjSbXvK}j|M$Ung(zW*{5>fYTMsno6*i&#zZgXcX5R$n+#@}EZl|+~h*<HG1X;lXIhlnp;8^TkEhQIu@5I;ZH+F?qD(&c7kU^h$`Y4rnkN>YE3~ipuqnM7||B^6Yz<+}FB}#KYjKLf;vvFg0OA{Kq1U<Poxz^ds_Y4wLca0RX-dwO|3*(I~VrK&|%}JGt-RIFeCK3Z7FL#*O!&4MV>L{WVuqlYPr8k$7&DwUVBOM9U4acnl9qoz(;@3!zhmt3NK_>evv{cxg`~5e8bW=?<!iIFP#;>Ooh=(8Ty!6^5XCqU5CN={H(>_~ow<|<DD7<D)<EJ<!R)KGcB~9HXc&H-~e1i(j_ZT+^q42F%SG?<>ySU=X)^X#XVYg05NaJU*I!0L=yFp?|xk2u?5agrH>Cb)gc}&xY{FcBs-8)L&4|^RP1k2fZ1oyK>JA_>aBP~a>8>Ii)M^Y5qvMWKTC=1zkn{w*y92dLOn+3-wb0Iq~Gg0>V*@~#^^p>gD+GslsDz!hAHpY0U7e|XD5(5p!?aGBO1}12a#LDg)nX66v(NX9Np2kn-E{g3`T_A-v_1+$dVV?J!11Q$FX)62uR+f2jduAU53a%_ffMNRt5@;)lD6lwK)cX6;E7XcFbBaV$Z?$pV@Tiv-L&_k&p^2f8pVXQYLpWaH_#C`z$r?*9cbhUM*rD)wZsre51U4&vh9CfIZgkWbyP8vWzmFZpUg(qDmD?%AB7ktCEEV^ezsoGwj6bV;K`;X7p%Ht0rJp8dR&^_*4?~HOjdrz%c(zGI0F`p&K$^_5@l;#ON>j*{cUmBX;9OPtLCy>I5gTPauauHp0mI|&y!)(N9k?#*!l?CmyBR7Mk&cl<6Dwn(Oqc`K^g!o2baan!3&)w)REw7}gq+7l>eD(pSyJ_vwhDKl-X#1Hi`@J26Nil9GU}1ddWE+Dr%;f62VXDsQ-w!nb>oIe1R?~vIqo6As935Nbm-YE)q((~ezaTmQq{#P^(?a*mTN59FHI<2!m|zh{Rnryn)GXfBJmf#t`P@$F81lIJN)!sj-Iy;tmM+5{VTe)-m}#3v6j~xI67a9E~nsl1lVxybh1NH*LJ|cHi!uVnwqdGzN@TdmcZUurjSS*Gb)l*{%7im-c0FGVfv4b?!)0OGD);_z!Q}6->wz~s!p}!u1(U@o!m*K2B8+0^xPyYn^hId_cPU!9-#}ss6gDwc4;5hvmgzCH}m6uXmPojDPxfB<=s>@Agi?t0$PNDgs(d|YV}YxlL7sW!#0u}QICtSTvUT0vrDo{a-E6r7)7wxS!Fz2;m#t>7oNlyV1KM0r#m-H+}4SBi-BS2IY4THn|D+(>eGh@7oRK0gisIPp_K>IX(nk7#|hAfQe#P!)fOxYHTTj;M3Gs)k;x?Yk{xocBp;j)d_ecj(3i+-m$THdH1#II6u>HE18>{4SI&eeD3oCx)%Z4XWg&w+iNxJgAv)pz%e%5x!eRP01}kN|>4WT?VQSuza|aa^G@s-X2>vbN-F$UFQH?nHu+#>^LzQ*!RnycqRBCQ8VnB1~&RE)!w!JQWw5BOki9Q7{3qd9h5=hd1KaKw%BYdN1K;(a_pymK@P1qXqA}kF(#0v*y{Xeash(6TF5j)3|Dd#Wr;5O|i-)E>k`M6eyFSOuhaYVw;3ryBskBJ01d5z4Ze@~$z;ATb!1TO9!OAPNJUF^o=Aq?#doARXgC(JNzFV4od0@N%2If4$?uhe`LeZy_Bc>;=wiB}FEfz;E+JgEzc!cS`D=v-~?q5p|9Ix6c%TJ!?M3$8RqDsWy9rxZNH<gX18roRpiWJ;8!)&mxiNxEn;8>^UlmGjo|3`|+Pv1bH~CCpAc`+M^Uqp@6h1_X~7r(^_VOm#H!gFGaM!|W!+dUDd@hO!o$Y90pNQU+p#5316vP#U-C+H%_U#Jd<8-eVk-Ei;fbR&V4;6V0^1SbiW%Z?;D+U~4SYG!-QU-U6;T017wx8a9YUGTi^=2Z{Ofd*Hkdt9Hr~!O_3(ws@FdJK6aK%ImV)LzDX`H&~7dF<x{`ICrb^3G38zbD+)`;Ij|U15F?T^V)38tmB1=mKYs2?2)e5$8zreISXrtEnTSnDo9dPT$m4#>aygduR#|3YO^xb&O0CVw*y;l0L46s2-2Z7t?SV*{b122j}>*kW+)ot{a^-41QDM%uGa4?i;g4UHOuYf_6dAm(@Kpbr3&XUjuh*5+Q|;Hcvi}vJ$lU?HBP<S2$ZqTdntWmr$F_jY6p-;5)WsG*oun;Hj-qkaewbZ+QUC{71D4<KoE(@U<T4{6QJ_RI+PFQ*~$F|R_=am_AHO?%3=WPFMSykA>({n@~Sm0x%>wj9P`eaM263!$Ar(p?F7TbiGM@1HFBa^<nL#o$IL7I<k`q|@GWj97=D5&W22;A{zP0z%6p#T+#{i$S)K?~GMk#4dE>ED&m?i3a1#X!?HDlYK%t2UqohV6FdGUgTw41@5)A64`UZzXkfNh`Lqmu#KLtNlB)J4wV-D6VN52YKKQPhfGjhqIYe%m1X)EG(aF~#d5+F?Y&HqEUq<NMi=Zn>u?nITpUr8;(B3_Rl<%5^~n6u<&WYdR$OQvvKuFo$HSoKt7@OFCwm$x}5iw_;#!Q$HyVIQ?fz&a3A63Vw!-4bFX-y3|zn(i+vk*E&JbGoLrXTDvy0wUi0GMSM@sCPQFP}np1mma+3)%3-F^mLzoN)!QR+PqnSodhTOZ63JI&va*yE?@Y69?0GhbBd8I7+;E{lr}jLmf4!_s0o-rRxgSEDt5LLK~}((G5$B7kcWk-Xy=Ji`c`fIO6J1Vw?G|REos@gs?@=?Yc1gzf-cZ`z&vd269*HCfrmmZ_@2Jc#wmaafnN$OAXbn4dH#-w3P96FZhnL}P!~!urDRR~A^-?abl3+lpJ(j4K<8DuRwim3%@<UUiWbTvq)KDd!&lD!8an+!LellDc2Hn0jr(#Af9V-Gko=Orm$$AfrBJmzJB&i+h~z*v#w`)SvneNMH&M0Ahl-0KDyZ_K-xE^wozt@i$h;RyQnKWuk!f@c|Gzvs+D(x7%6$_G9UHGZMFL9h==17uYunKt(yzYRZ37xIzb-3tHTVo{dl^Da*SF-NvZ(@(fk<cc<*9Cwq;`$01&=8k=KcUSeJgH&m9D&owQM`GU&LQq*lQ@J<YpFUwUe|Ix`a!K0Y-_)#3r-l`TBypt9H<e!8N!7KGw_F$oCY`P9-%f2?)Op{|i?cp*93klLNDBBu^aR+E(qQNQqn+CXO5~?Xz3c$ZuG|ZQ*h#=zJs>rR9JHgo^MV${IbZh>vbymK3#M9)&VW?&C}syJ14|6zbIRYulVbkQoA(vnys?0{?z1kS{uTQug4~Y7;uLWFT>bIJsNwepr45w)=e}VSUm1?racPXh}#&benfk$=GZxe_G+{FZy#M4u8N^*6R%>+-6kFQdaOF2{5W&&pl#Hs00fVM0RV+zPZ@p1FB;#z+HF_)5s>ZBAf!HN|C<%xOXfzcnAZ@O*TqD>!_~(kyyR#xMNq4cpckq%7UnCva7aoc+lT8IZyF04xD4AW^$Baw<aNBd;W03`A6Gb)BHsEDYn0a46XO1VwEddU<Ox!d$>FR@&{GSJnK(q<I&0csJ*q4e^Mno)<zBM?h10Z!h}p!sn-sS$VvpGJN}7NSPc1AE&yXqUF&K+sR!WCeTjUUdo^3COI>;3=r4@>-4+FxtJ<Bbwy==)QLZETh#-qe^Ypn@HfoYx>|`%CtuhQ7`I<)u(XQ)dmg4v_HJYTQ{Pv>;?BQt>Z9`HL?hO@QR1g70ffA<;^F+<}V6*7HJ}!@G8I5jYfOE2%x7}QbAk{7~8`FB*-^jJdOkx{7Jy=rK2-WSV==RLMKGhy~=f{dco)WOFQD`=i3<1-$D087ln5H)8juV1<gkvz?8dN2vLZLRY+-*jWgE<0Q1RS&Jlm*~pVQ|c|%Q}ZUhw-S;XSKw>k94TAK`P}!I~5Z`C5t3%j?b(>b$?N4RVcQ$JJywJJl#-?`J#9}s8Xc*r`GI<E{(4|IA|V(c3frV%5<v;fZSJXci7<pp{ag;{2lLXTbg7LDMT~t2=vq1>_OV)_52_%;b*6t*@acFU{;*DDSg8a#~Y)k=|);BNDqaw{>AW`#|KfjB^Q+uPgSThy}0_)SPvZeiT;g>7mH03Y}p!UZiPH)RXCc+%DBFtc!h!CrfW)QXc&oE-$F&uzW~CBnnd%4o^_Y!!R1q>6ShIcQc1>*XrsfBQW8(?7oN@6IHe$$VBNAp3g%dYAl67wps<|)_J3iQy|lf}dD*p1E<n<Jm;dSd0T@~SHtUvQ*}dcHj~%$ySy(A0XT@zqjpeF(rTsT7CBSgrkFi!1(?G9l>w0BID<Vz`Qd{GD6capilf@8(OeLw~TGiub%7JjN!zUqHA>=OG++p(K)&1?Kfya(`;+BfmPTYp1DkH!EO;lAC6|au>9J(hiX{_K|vu}pGByY?6n{r!JdMRy&V>bQ`xxYU}NeUqS=NG6dq}MGe8``@jML?c59YRk*D&wQ-aioNSdrmRV*CBK#h|S?$a=E_2dMU$$ZNoU=Yg<SJ7)E@8GKIgf4m7YinOKa5S2fWDQ4@siJf<<D#QG&s8UJ@u7~~_i&THg?0FJR^RJSp@*;E%v#r0q&7giwTAsbej;q}RwiKdUSW2^@)f*mzkvA@1SVC6(%t9qspZ5H%F51HQGAFT!%C_0JE7q)d{0*#m~rZtg!hqY}N$^4;o3L<lm8W>`QzsPRadgj931b)A|ga4Iz`wDH6n%!FCQpyD7wJ*{syib~v-y&@}!5IlbE!u>47o=VMQ7z~$L#}kHT>iFyh=7Ytoa~!6*c0kaA<s~-D?DwZ#HhV_CtxC0pG@$5PAC)#q7w0M{wPVkY*c&?EYp0yL_IaEy731bPCdB?*6`K`U&QF`i)kW8kY7iPUQGE&WY~G4Lb~0ShCUJ}ad~dFEf+1{JN~uYcd5hz2}Eit9|~d?|3#x!6m1m|(ej#FXVwxeR0dDjIS~5P)k-4-w2WSR0-rp3?0YD%<zOv)4QXj}D$6J~pIr6;qAT9vX1c|J{#VMT8%M$L^Loo@0#L)?dTZ<NN58x&6Py$ZOQ}BoqX0YeR&#Ktq4CQI7*K%O2-@vNU(WOB(||vZX{k;vw<6+UmLuq4TavPzQ>Z!-wMK1Ki##$VK*}GrWhR(*OA~X!F@<J2<9p<&Ua0|(Ic;0z!HU(8{XPFMR{O7lACrd2IMul(f=q&_-CQUidiVt=>sKo25Dmld>y)Ex06Uo=Xz}Wg*9_JJs_s@B9}dj^binaUiGu1tGk{4g`5GZ>C~;x9I~Wwknm_2490ds_NZeA|_v>4yWtmr=v_U&IG`ne5_v@?F30!mXs)!lj??+)DTAFaqoRT7zBMkVVSu|z8^oc*FQFtaRg!o7jBzWMHiR%Q~BGmSNU&LW5fn>(K{c&H^hoLK!0hV@^yK7I&c~kLCDtG2pFoFoM5yU$gns#9yo7Cel4qr^N$qrj`kXK_~`FBv|R3^_mZ%^T|7WNVy$B3*xL{Jwmlf>WNw$^-f)X46-yT#4i)2NbQaw@0-bhD<gVH;k+s#2?zd}oo5rohAEz;qd#_e7A<7E{ux^kyeQ&K0OII+RtY5R_uidQHD0!*Y_ps5MptGzlT?W(vl=HRB-%s((Y1C8H#Bi&M}mi6;F*fxu?V;Q}TB08|mzOG4C-fR_Po!yx$IeJi@be5ci_FF4R#ox#X>9()*b^Kk&_^kBJ<ulh1S!!h15zAS}R40wGzXi*0>qd$o%08>&OopsUHvg9?mePtNpS8~zwm47WtPOAB~cEBa!&(cq%7j>Y?D8hmhIGBS%PCzl8PHZM1x+mf8dugLjJ`kT@sw49JV8pA1IHnl{@U?3{w7_GeXY9;2FdP8!eO~w&c(R+#?q4%yC;G&KqL8x7hknoNrT9o295j;MW+HZI1F40*5tAPlH<_Z68OyqKcwwidz28^YLnJbwqR<XyWA1`AaMCMvX*_^cn*+^E;nD^&i2K3rz24L~8Vn4Zw$+@pT|3aE?win%-`@{%KA0ro=2A^N@3O=mR86oNH}(FaOW>4VXLAtOD%y8t-0j(1pSZ7)jrrSYa%y&1R>qVgvqaSD_=7qb#gsb;52qPyk>Uttp%@*&E9*z8(?8PmPxCmn)S0Qh=wL?Ec>cqlW3I4EEosdr9OJqH%ol$uiq2xjx~5-$NP?wT3~>`v<WV&VTjwm=p7;RqWoPv6C!|k7&d^A|Y?!@i9C+X6@>j=(`m``Xi(=eo9ImdUw%yh(sAa(4cYGahCy?vb0Xxh(yKqR}s#edV$cA@`=y_W~5ht<*9bZg8Vh1V@)k8`Y1TGyA5`eUo+kLy2)j!Wk+XK!0#}udp>%*<WYnboQZEAE9A@TqcLy=ZP8PAgQqeE-hISO>gIDm`D#tM70I>AfHAYvUvWzgFiEzmJ+23v|33j7L}ouH@Z&n-9QS5!Io^RzFSg|GfdP7ta*X(N#I85I8W13djToj7v2YY4<FCx1_#2%Gps`<uxB;uOXBP1Z1mmtVW+Xx@`{VepdQl)@V2{uj!4B>a;v?+PL+%H#h`DtB-K53Y+H(Kq6ksjYlo7ecUO$#`j4bC>D5ln|hQkwKA5foX6*6}s7Ng8B+JrdTyY23*Zh$U2r-S)v58@G5xTjI|-^-ww^k`(hfCd4YH4+yIsn26HdszzEp5ZgXE5K~oSzt{}*_fW}q7c?&`BIGJt@xFE&CA$Q5cUqWjd2IUR!zIUnw68?bnG8g@n3K%ljkeexU=*D@PsC|<#^Z4>j%Qd7BJ_^Iv-f3jPVcNc5_@F6fh-u`-d$Yqqtx=2F-@RN%CnrI1c%jUVJ$F)K-PW-2y@s}gSaF}gCCw1V(u&Q&g9V`%Dr`f3xy6Uf^Fw}haY?_IttNGqrT_4#1(r}3KR=f@_Vh5lf<p8`B9ZL&ulAbiDB4Q`R<!!yE)Yle2%s<KmakX4ydK<!q8A?N>U>>PGt@HdSSvgNpJ?E*Kg+J+-^@iUE|*|uAzRM0m)6I{RPPx#x}N$=FgV*IfmpcaGANQEmQUDze3Am*+0M-t#$$QX*Y)%$1sL*#RmwDoq30w}X-v;qKT(P^W3Lj1I$Cx|g2Cp_$U5|B>^6Tk4}jQKaDd?v+wenK&yhe_LJ5F`Sc=uLUYu4peh8Q#S82NbFX5+$0MN|bRBwbrYwnRJYei8)26zr=?~x-JMnofgzrc6oJ6hLo`!&8S2)kwN1cZ*5!S2yfR580=wUE-!L4uTX&8__uVyE-Q9V#51QK4nHQ7zB|RNrB}Pl4W_g{qN|S&VGcSx;p9Tna~0TdNM9DolySI8IAaoly?bqtPc~scgIYWU!2f5U$@4SQTj#2(Vmw{IGEL69cnZs2D||aq*s_hM{7<xVf6X&0{J8w8NzNii{+Yx?^E6D5_<p+r83}X8~5n$piH=O!^v$XiQ`bC}9Y_s?4Nou1lx;XRERb)tlD#E&P*nzKsW0o}osl|EIDq@nHE{Q`7Uc(4z%vC-(T84s%j2Mrhcs{02^QrAz}7gJCXbKNEB;iH+9H#V>#2c{DU@VIwMQ65VC_Fcq&;!V`|CK(i`@*fE&Zsh}<Qq&MDcP1}U!C_7+ND59`{;AL>B5gn^~nPa3a|5Z3W9z8NaFdXn1HvlfIDWd}%S<UX7@Gq^O5<cK<D`gNOU(l``%cV;$bM=IWqaR;3D#2*aT9>0C;P8Q-_B2wILhS@|O>Ydb*vKG(oJG(dfsUF~VVy8dw`&jfA7bsfLm17s_1%Ws6a~u{{sh3BC<W4vwi3GGQbOpSt+z|X5MjFk5<RA-c~fULV67oNpMF|th)O$4xT!c*NAoVLh6#KwJvp`aQmkXJ>~>oElq-3y+3PieRa|R&ud8v`r|pfZ(0e)f<qU)Ee7)6xPDn9_Uzn5c$~;BSJlcxMkqfES;P<oGD&)%qc)S^LiG%6<a}2RYnDcBz1?oy}57AdrDsMB^q_?eM8FBlYeNmj4>7Mb%!@oe#IqCb>od_8%&8rt!Q%&;Y(yvt@T@}9(IlRe#q$E>2fE5$V6*f`x9O-lQi}@)@EL|Q%l<*g@a%_bfZlc}(#ajgcHG6l&G_{{%z5gQdj)-{k?W0d9ZYDLqcVOEYmISiuhi<XIgt_*~+GqNWyrn7CcliFMA`}>_Z=9D@)iy6K32G>tnXd^XwCbO4B%0iivQ*r~f#+$)JSG|<d<HrhH|}cU?cCEO@xoDc31!NAr!V$PMwbs76dn_*6R`nb!8u?W2k%2ac*uHaB*yJfSHIT<;b~CR@RDR+w&#4Mp%Krt%j3#Qqg-RHx<Y(lla+`O-<*%64buQ?AWWTT$K$&U4GjsnLL=3aDIN3ls2g|2z{<bzWPFlEu*5xfHt833#6^;lj`L(M%PNF{LVbVSS8B}KT?@94h)=v`kL??f0bBN`qnZ}Z&Q%D}mep!-OwhLtd3yhOPo3m;DEmcwPL-ZKL&K~T`Sqku<z2LuoH0gl{TRvT>a9mfhQ@yNX@z-Xt0W-z43^xSntw<o3=?lj{GFP$P8iCTz;dv!gZ>~cn=UmmVUa#`Tdg|aKj8@&0Z`QI2?*cgdJDP|7%NA=Fq&$m;hjzZq?ncdTx#89)huPdH5U{6KUcjJF`mCR*calK#>NwxDsfjJi{}QjK<6ORW0%xuVh{g4;WzZwJ)bnCY7na$9-LTRF16?V#tPomOqW3!uC&tL;=6%2o`N3(b*QA<jI}c$m#D9!8{&iV#APgmC-RxJVic(s`KRRHlyp8BhM;K0=9*RTep)2rlR<8UD8Wwd1iK@-*BzX~*A*My1viKBf})crZ8OWpSx!l5Z#Y_>hvznst{OXqxjtEq64P653Cs=rm?kT5T_|^N_q{{#Q+L1Gkrb)CJ9x^X1L+}TG^Sl$EFc<CpWP<`bq1Ff{J?)4H5?6HKed%!BZS8b##w^1#qx~Ro{_8`J?v5kh_c{TKX6?b`-osOV1_|$5q7&EBJOdo$;O=6S4p!sC6{n8+BjiaR37*$lK<IWH%D=!AVlK0;A(31Az}bB(;GG_+m-|6ug^h=$OVH*VYK3R+4FQL&O3$p#gFBRnLi+;Ul`(583bb-@OBZaS?jNxGMSCt>4I%USIGw1b(b?D`FiC^wBTvvgXxY_iJG}!Y)uqV5>*5!q0C0tWQ!C!gf>sZFO9D0XCw^$KT0KD;cftAgKE{H6T6T8KuSlVbb?}K=#F@f=)07bOBpjl_adE}Rux$!iZzT_fadbG^x9ATdXT#Mc^2-g-e5bIJ*iH0@-3(_dt?^@Y@rCE>B6U$t4k&UH@x?g`Q}!spf2Sm6M|4B8&^Qk^^(9Le)Bz9sc(!xEe<Eilq+(r4vO5#tnDSa_R{K2AT4K(npk%vH3)G#i97O6aIM!%V9&RSLPd%UWu2N*IAds`bv^zpijafA3ga|O$#A_tKD3QC=`g{OSOHB+q^{IUT@sAg{CYkOYjoPSgP#o%NRVRok?+Xgb#e#H1@R|euw*%u4V=(k5=6J!w)dN>>4{B@)&V=(nv)fXT6>Fof?7`PG$Dl?Ne#dRh{8l}EtIb`#?G;%X~~87k6(#8R?q<lW47B-ttsXRYA!TMGEZC*(u#2m)oca*w3Pp_b8tnlQ(s|DO)KTc>K2obA#V)t^vuBB?M`+iF-@F@rT6lh0#s`aW^Myo#n1|ML7K5Ho+-L^<sfm|efOZs#+S=_Bv0!M-vZ=esadk7uvL+`+671IJ?L=I>LXI5;{;&rUnuedrO>(Jik*x+lO}rd{{1Lso!nK^EEUAr&J+W=Jc-n?bg8S&iKJ{=@HvPp**t2TH#MUO<RyVig94(t)X%=Al(6A%Ml<@PnJcsY0uf89@kl4JQA$%@kr}YYd$*e*&`EW}oglUbyL4Uzh!*hY-413#I74QY8<?c*6#tWjFtznaF>W$<CmAsuG=OD|{H!hMxnA{uV~-xB>1lAa>|pDUY5w%;QNu}TE}?v4x-N*qukfZlz`jc<Muda;aw>qDMepf)<$Hgyw!Y=-Lu*rYQ<d!D{nUIkrIREMfF9Hn%VvGp@qk^r%CRNGZ1?N#K<=Mw<x~}H---q5k3C*ZXo4?ECy_6I-XthP^Uh0SX$pT+xAbKJBz67b;He-^4uF`QZ@FB>7NF)UIQdqjk|)qxrDiXnq7-|rub7QYb6%#hY;VU8BUkm~mS{=+_~pllBr;z4{`H`C<wZqfPr7-t@pH|e8hD<SvXX%~yqxN9pxE1NE3T(KddRTM`o6j5gdxB(J00p(Pi3ozS*?QW1LhA~-rVWd$Y-eGJHMl4ZPRic!yL>QIwgPdoFC2Ea1=ywl!Vk-g4~a<hn(uffyWd4^9*xCXOmWGACb8POsD0-tlVv+b?Zwie^rMIW>v%P$;q3@6}bYG0RtMAI2%PEQJW3`3;-O&2PLdzq<uK`Dm=0b0NV7oTH3b#q@f_sNBcdoQK1aOABY(`&`}_gs&8^9nPf^y_RdW%PbCWhoVvmUv;m$0jsg6Uyl$TeatXg8Q{H+=o6TDLI2;aD4h8wZ5kmd(jCB9wSuH8b@3U+-8ciuPF&T>Ht^=Y_`(kvA0u$p^&kzen1R5=*+6h9T>R5g?Gcz;WR~#}91xMfG2$Qkc>zdM>(P9jECJ3Y%wjeemqoTRH3tU3)!eL*lx)?bc&18ZUD`GWIU5{phgTw8ova9=;dhbbdqnQ&2h6DPflqW^P-bWJ5tgwf%gd;_~XOvlKa+vor=Ts^B?iJCCg5f;cIPAQnjnzd1&YF~Ma>9T;VX#Lt>)i6BOp&KqBBeaa6`B=Ff#EhO_Iv6K>A*-BmCJCIZ5Rep4FQEHPnx+P%{n)yOsguh!KP-j*5*zMj7+cVLeVI>R5LeTuDzB!pliBxIv@c$98X6g+i-ArDiSKrY#L3*V`ipG5@$C%r$<N3La-rVkdDstecP0)RlP15CD_VlmQ}JA+DxP3fj}5g$KT_g8~dVxDdTs)7xy{8kKI6%GFC><fvUy!%*K;r&fU)JN6}_T!(?U)K|3Ne6j<P(ncyM?El6dtTx(gS$hbf-%}OOwk5F0?g#%f~$n$JBp=EV%s!CJ^LVe<w1n^Lza(Qa4lD4S_A9euLoS3&I8zp<5LSFg$L-ES;RL}sP^gi|R!5Znl-cNsXAu9Au3sUVJ(MLuohK<0Wf~z7Ryimb@yzH<D3E}Qxp)KdZGeh@Sqx&ZBx)Qc#N$iujj>iJCpM-4X7bS9ELhtACQbBo~J}%f9Y_OrCVP-rz$)|hj$n>%5DxSayUp6&a@6aJT*5dNp-63}e?Lp7ynm!jtqD?KC_j_ADQU-+cfSK1N#E5Luq);~3x#=dzULLz1Jh=Fo=c4OABeq?dG*vaayC6?nkH-^*HUvG}o@LJjNqz{uJ(Ge%iOqS?fAw)&PfGBURR|@27HpU3<O(I^JDGlc>UVNNeMCgw`UZJgYqQkQpybpWlYZLL`dXSKjMXG!Iz#R_r*=uDk7t%IiRjBooF5`0FLERR|1AUS&27b(%P~^iaaqJi_jRgS#%)jgjmK5uvX;kNzKrz#mM_&=vmKW7ZjBrg78$~*@j?E$a&z^uq>YcpWRg`C{cJ}T4#dK7?><8zZK~tRRd1%8^x*6GCYtFC2|LXFev64|(I2sxVAfW>mi)UaH7VW}6LG3okXWF?tkv#YF{^dL`<}uoa3!`L--CR_p*pwjk}lkAuT`?__KvEp$N~&pXn)vm1sOi>Z{*d$b#Jqz8fg9yHp%asLrivWM;YOJ86&cxH+fND7=|r;E3%*+@UA7*zW$V$pN6k}MPS~44BI*C_y2A?{(pqKyF;H(?lY|1tfGDL82RTP<%2y<;x-KvNVk?*1qeac)x5cxJ$#(hM*J5ycz=;yLiY^F{r%fjRKz%J9Z+yXL+Jf#h~WZ^j~-uZSNyv_+0o3_;@JHnjO;Q6w49hsdjm5))qe~bQ%Oo_Rg{#pWP5DWITuleZvaMrH!v|e`-Vc8+Y8p;jbRc~$13YK`s9Kc+-m3W8<Vus-8(}5%c1uqd&)lZEh?Ix{tv9pz`f^DdO`?zPd=A2I$`p^`Z9!sQzvPEUznwqkMZ1kpZEX-WW9N#TkPFYCHG=+djk%kjK9ySre$aJ7V~}vsVve>K1O{k#3E`<7KTNziAgj+X_V@29&Da|pK2CyIJHwhO)|}Dv=B8xDvZ(aTpAE$AZE6^+p-B_S`@^L5^qryI}?c$HhCw>*W>Qh>q1Ep#k86UG{FZ{LrIjW`N@n_%20f`TwYTu6;3iri>Z!kfBf_beMfdVLPWG7b9%TDTDVA!gII|!7?%*{y3C1+zFpX)4v5o22AJ)IU|iP~idxjJR;_0p<aI7;Za$0uqNyiTaa)k1DPDhXfW<+&?7&@7fQN6GE0O8Os3_bgZRYkABb=Sj>PBKdjKBZNf*oxDaP#$MQ$lj|&weLPDkx*8>U1g$xCz;i=Tb>1{z;*DF2(2fe4P}d3ND(hglR%umPDF<K$+N>*5We+0+!J7rbQa+@TBTzRca1kR9@6)Ia!^EaE9(5A7hPa{P*gu#}mV}W2-~i&n4ssw`1>PZ7ESqt<`(A{%iL1;bO!^!^sEf`SXh%ap6Kd_{@y~`Q-(9!q)ruuJ7GgCA&hCGVz8jB@C_8AO%YnqC==edY5mI0CO+^6c!{9hy&t)JRT0iDAV@@!G}=^5JZdO2JzSw&|xTpGYUvz009^v7z{7~jI8Z$U|E~K#V5n3;xAwb^Xr^3mPiDA)S)LrYdbjH)6VL$j75M2>V`L7^<6i{wvwY5+wQ*$XERbTujr`vyjF~DdfJeGHUndusDH7o<5FC07nrcCO&9Uwg3#!)gpUSc-$K^tNAogD#0)GH)^>1+;1K37k?>Z<vM-TFSw!Rr#m$HNi<rLNO#t*+TgPu?ZPzFv))Mz!7p=ABnYy-qYlR<6-SB>XC2=L-eGFjW+Juj*XP|IxRNC$&VDAxUahq^!I(?kBESc{&tAOCCaCTRI_^J+X#gk~fD~D(ULQAvI>f2oPYmjP4PI3iqw~xOW{JB&CtN>}k!3b1k^>w5k6p=P@I6Hj`%@tWJc0O*43w36i>pYoGW&yUgwSme}EPhk%ni6A^j#CkstaplU{l3Tp|3^bTwL;P_0ADaZ+sc%cYO_i1D&h_aMPTAX4~a0bkYeh_y{XY*ZuzzBNPdef#)HP5s4Zw$wK%*diA#CHCXsF1kpmz~@oAOk3<VC9x^ewZ3e&z+ER0Hup8oeSMEFfB;zC2tV2m>EO&DxkMD!r7yWVoyUPS(YdbeU3n&_oENPCCr@Kn{1GG;W$r&C%V;6?<gcm?C(HMrZX7@Z`N$<;7)aq<%_+WRUBqUqb3J|A4YKNuU8gNIV#0T>i!A>>*B52K+z_Cn^k$H=3IEp~u(u{*yq<zt>kOr!S>FM*)Fkb#X-!JF?GX0<>&Kj&300mBYi^cWWfuK@_nPUprgLEKjC!w7LJ^?%R>n6Lry;SU(A{-UMA-A0;{_rb*_LoXrX4%N57HNE#`*~b)Yi+j3+B2CRJwxzrgBL>MzbK)EfC>%V4TXvr2i&2b~^jQa3FgtGZiSCzlb|I3`VE#82CwM5DlLCFEA$<U-Bs75xfmZ{%y2=QQW}R{H_>jqL(;3re^oEo)<m<De*^Pc=^~+UtGjhh=r^#{mNO+@e9Flx9ZXcu-DFII$wWTE~TS?xM$uPdFZ9fGgYo8|fU$Mqr{$ObPr~^r~`QP(9S$9{)A`08(#0iAbE;Gzn<-&CUwWe!h9e6^S?(_fq7IueaLYy_gvo$hUkIA>EJhhrvFPPv-z_;^dzuGvRW?a{CgO6}}TMOb?@dlf%qvf{z%H;MMH`Qv{xu*@uCo1DxH9K3+#I0Hrl^LwwNS~p8rB|I)Z9RmRW=w>Lrzy|d>pw{uH5b+@JE0r9Ubwc*-@0IWZ8WQ-{Ec!4%Y9EG)6)Bs3Lsc*Jsu3DpyRkmZs4AL&ag%QFPMtU9~5*%GVgdj6E(iuju9-GFxIJG2>9ZUS`syIMgIGJ;?lzrzv|8q1Tn${KPT-?qI>5;LCwiSn#SkrL*<SB{wDdI!MY^d@XaANk23{RZlyZkViH1lNZkasGxsh|EOMQUb&>|t9STkXTVE0OtJorj1#5H5G++0<OSs}5>Ma28{ukI7@fLQnOT>r9FC5VVGxo2JL>f;I;~!Tx1AaqhxUhZ(1$MfK*z@)X?8I6MHOT-9E3_b}t(^PUC+`V)o|=pW!`$ZyfH;JSTXl}qmCH~qeS<e}I%zlKAd6Cl*cIkSB=MLkng~A{>bcZ_3Go(jM8t{uTm<jAw}NQ$iU-=aVTw;?XqEHfLnc}Qa(Q=Zux)LNIn(LdC=xQT8dHzdJ1_kCjs=8}AU|K-M+eJ>476EJ^|hV-EHl^LP{RbyzX}5}^j>fWI5fQ`&Dihi=6Ky+p&m+U+Y6iIve``+-j_v;yCl5$OD9iVuXht+;tHHDWvU31Iha#<#sE6;0$_K<_ci^lPM+$k0o0z0A~r=PMai-ez8IG!L{O3!FYuY=7vHw{Gob{1x;<62097kLz~3g!0*nIroTYefMwHnRYjm1B#@2>T!7P3hf{}sNx@h;>e=g18CCf26n$wkzP)x>ScD5Nwu3Ar7H8i=K)3P9MG7GWpK!GBfycAI9;+wCXi*85G<2C)V!Waxi)MHkj>kdKJHVwLXOq^}%#`RtW6coawQXy%i<=9#Y+9sgmZQzlmBceM#H{(TjhpRpKDJ=fH&K_#r+Dh{<7)a<B!a-!#wsYn^SHkU0hv0n$a<OR=^?~qN@j1^f3Ss5>=xtyj7Fdqg0Prpr6*1*SI_vMTAz$ixj)t3UW<HmjUc0G!jqYEwf8$lpba!jCDFwCpXhW&td$cDxD@*gk+0m+pvW;v*7T!uprVJi3?GW8mxkfRJGNno<f94bZRVC@X1}A0yJD?we-0u+^reInt`2SqH;@VEm;R;Sz+BJI|&cFgB@j(YkQfl>>T=9&cONWRO7O4Ihx5w5V)3z&YR)DhEx6$Y&4LA5LvMbEH^wLH&U;kf2y8ybaBwnb{`}v&>fM8hI+5R3Sj)^ePGeI8P+jaLE0Lx&fI&!Y^Txg=a2w`WtkkvoDJEAli!MhieIqCQfxd@(UpTcuD_~by8Is{=OH%0bawX(d#TpU5W;NyN*-Mdts8G&Xsag2qm8V|@q<!R!=n}C^R@+rLI<E5B`@U-GvXXvlh4ij(Zp=Fu56A3=nrZiQ0u8pu^i&q4&lsn!o5Jl}O)LoS8&+;qC6n@G~pB{CaRMUlrG7$76ABC4E-`|aR!Q2mrKZ|fpAxAqFo~LPB)={O*G<gPpod_Hj??Fa#5T{9L`501?Uub6i7uOA^+Udr?oKeX$>g}_rDjN5asgDVSrh3eVv%aWW6kRkb1y-SZQIH;*!4Y>B=Wl8NeN;RQlAa|ADz*LN41ZcKpNar_+78N|J42@d(g2PIGp9CSbw^?qb8w=qxOsO6?n{BtckTs~P+gk59#AnT3rsNC4g|XdFpg^}&1kE!2tfxYF%fo_3vRNSqfv?}R=(jC;(vZwLyjz#c6FKBSs>dB`pp*@2aIm=d@``aCV9`ES*J01h_Ad27HzQ?w^-^@5a|iJQb?|c#cqJu<Z`bOgz(3Y?xS}3{aS_+8%pcO;x_9K1x%7C=fZ~H$}j<r9<)Z@04qg2{aRENx{9&)Ms`F(MxB#dTRW@LwoybueIMO|kq3qYMWT?^K{(&q;lYss|6M@l{_I3!&-<v;$@&HS|3_N+PCk8952(@XKT8q8!u#Whs*rOGXvdID_VqxEWJe9=czZ*zvi89599WBgGiBA!lnx*Mrx~tdgRxlQW6A%cMAjUnT0)ialr(YHwK;IBL_{Ed#LTwL)no!0ckpAvU!x6Vh_>0A?(DiXVNAC=3r3Q{K4D(|MmuBadViZL2CbZrTJ%O>dRiXW#K@N6)+bTSQY=cIslxgw#X^OTwZ{Als%pc;%w{9Q+u2)FaSO<ML0B`80o_sG+>jU<YC!$Ap%FuR8N>OK3YAuo87`I-W@O!d)kQLhOV_DB6vScQMpLbhB#T0SsMPVcc(oL0EY`O#bzfW|lqzhY0j?Y43Uo!LER1`OGY=93O&_XW<t%{U$n$8X3)Z4xkt}gg)c3&Wja+=>MC{nzv5yW*4L49Q4$XBI`66i$;SJGmuLY5mvz9l9L|W(HtT{2r*RI8vG8~P1Fjqpl1@e+CUg%)k<kV&CH(~_cIS^(W73W=cv&;lb=sBrXl|n6Ow@b$1q$->Vq+^}I#C79FROYD0x?1=!syIU+t*7--&0@Pt6U|Xw|J0$#NcUug1ZI%R_DDm_-;bxFETzGoEK9110znhvD}n^^M5u!t?t$xxaI8I1itD72*N;>-7IHSJ`gaQ(G799ove;PhX<YjgbET`Tb|IIghneAxMwfQWG+I=qYx1cLXt+mcxlM;SDcJ5~eD+6%^k)F*sdi;+k)ap7j8n|MyVMaM7B#zsV#sHNrQ!>o?HCarPR5JgkJlv5;eMz2$$p4C#2f9wRDtguR%RsARM{qcj$8>Ac1|4e2yu?6@=dhgc`tN3kC`$$dh(&VJEH|Jb^++Hf#JXsGi;iH$aFb){g!NTotKTNBgBq(1sR7~&T(qWa6aDvP|7{DV2Py#dNe%T@l7OM;SIVrraF_FMh}&g?-Wkh%{?X8JE0YW#>j8FP!BQJ*NUbJAj-;+2vg9F!U;zcVHL5*PX1<?BMFKCm!ubQmZ$VJoS`HbAgx_ZuM<=3xc3dcDQ^BbB1i1VC><buBp~#V$lDuvlWrjsSXM{>5=3B6x5Q=|V){*}^fA4|oYVEHLyzcpnUc5(2&z^K-w(oo&JurqX0gEZkmvjt3a?_bj!q0g@dn^EKR?$$BvU9N?Cr??qEL>Y#=R(a3(D`Si*1MJ%aFT|#`(p@U_U=B0rGh2V&m*G0CIdSHm26z2MEjn0BmLe%tNY?osML&vB!PMpc2UN5=%m2a&yg>s4iyIo2N!rc%w4n=*JN;fiJe-u~i+l$cJZN%R?4O!Rfpw7fPAz42e4tj_|4hvcAsu@}8RTwGYd1!A7vNV=zCTs)2_Y(st9ErDf!FL_;*DI9uX(Jd2i=b-sNF`jRF_A<OPi?Xz@e4y~sJk*h&>xT@hCtto*`eIPkfuyL-B9asyrqCyG#hz(lb)ar}|F^8Z=$zU19HKO9|MoH$X@09Bj{MZ%|()tk_klo-?72?<7h~VrNi$oBu`ou;Bolw2_VS~H3l&1s(W&e%HE=4fl<sHQsY}QBHt!YVezmFuAgZ;$#n4^6gt+iLIGJzRC2V+N2XEDEyyL7ho3yB$4*FfGPnhZKOI)Uz@pCDuPOS5`A{j?ua|B(ur6mfqHQUXt?kV`R8u;z`Q{wbx+9(3U2kCA<W&?UN9z{Y}Ei?|dY)R0tIt%-P4*S-gLz14}-%?XrC#zn7rxUMpz)k1Is7FuR_02&$VYfwFvdxXI{;^T{>0NFk%2g`P|h-!9MjJgg(Gopnj+*%gFehNSeE^;BGA|w@(gePqa-6@8dez=4fTD;QdRCK8i`c@NiDpmikGbU3PJ=6QaNf71JxW9CH&ueHNOD};BHOu)<h9z>~)&sW(FILR!P3f@JK8+}xbtz2-T*06DXe2%O6C^GS01)g6%tf1d@At;0gk-WFdn8(vo{AR4Z9kIYWws8%q|g|-0{hpg*{n>5kGP2kzATY!GHDOS)!xRYSt?7|HI8{9ieVzOa5l-r)#k;L$9$4q5!i}%5j;*T8=F>D4OAPa&LT+5`q1v=7!)Mg>mK#7ymt8_%2ES|Kmi{o62aZZg6l~Wuo`kI5KiE>L<h6+xZZvYO_!y{muQ{?fn-&4FM*t}m)GSEKR6iq&NWfb2>L@)%_n+%kYz;|+FC3k&0z-p@({PYHHsYnC+^vs^R~R0MIQnGQ!oMEC9m8QP;!3%Wu#*M<J(RKCyDhDL~pex(ABwfLpqM{WKjEo6eO0APOcG=ez8KH5>gsJAP!(=K?+!i*(|SFRH;oZ;dLi@gx!OUCiEQ8iW6;{rn9llVqiIiA_h%+X<r0|dXuvj5=}*k&wN7$6tDikGf02)dy!Gk6gV<Xz~weX;fhVwan2SKJML&w?c(K1nxYdeO@i2s_X66!UbU<S<?&dkOrZ4M{uTS+HmD-@>&Vbk@`UllGMcwy(Za(Q&|yJ9nQ_N5qfgZ2ecI$)CM^wL0EY-}=DcqS&=Cex$n2N1j%FXx98>1*LgWQG*b9<D`Q^0js?7_pO_oWMmW%xKU}`MxyMv@R`3uRu%=S^EQ;1&QM0c64Aoyq$TGWVIJ#mLOeHLGnra}(jO@gVE3teq$%e4yiojEi<=S7d?aVf0IF)q*qGZEtEXBecWt-B12eyjZP6*P=p6-$Z5yFBZ>+mjKDXE}?z#|!{~Te#v3Di|n^MOt>UnAE<|e{APq7)D*Qs)n=NE#1}hVayQN7X4#}J20{5gZM73Rp>h6)K{aCqES7s=BH7lc7jmLHlOG|a%yuGk)IIc`*sNjls~kne~7@FO0>z<5TG~1Acw7abtZi1q744S(%~DbYt_w!W`Z8z=Fjn?O+QUT#(gyM)J_|hqF7$`I(79LpE`Or9(s^Nu2_KwamM5{2!d7pu?Za`_6!kQgnlME*nt74d_;V0{LiAbNTV*ujqU?n#I=Wq$BbcKPw9*>S9$Om9@_=BPXI<vmev8L2NyHj4X*=r6Wg4FC8_blGC|sw>2bQa5T;m&l+wVfL*fPJ^F`}#6o9e3BaKeTgpIdTB)l98<bD&_u!C;1ak{GGBFyx9_kivmS#m^Ga7(BGcb5w21o*|03@wQsB{^IuFO=OI1L+!gUFat%YcREKBG6FghFD8&-6p_H#^D>Jo>ae)RDh4V7|KRzcN6mTkkP2WgKzr}aRKM>RJ$8e51LuC>USX#d{E*9@O;w3mx>d`NfU-MpEoYV?J2k$dcuijn9=~K#q!Aq{x${}%Ov=(>9d5Y_U`r(_{CZ1MP*^)Yq9)6a94t1qJKY!xd?lEu!At$6mdNY$G{gii_aLJ;QB_%$`c9}3X@F{8eMX7NFUc1`jf*hz{(qZXCfoHdQd}hI@v(P7x9EoDS4t65mT(IgI;jN23%}RzzrgT2OHPQ2F9^MD9);<`25NxL@7^%eqI!on3qNOvCGtPjSC$!TYgLsslN-V<~hmp62GliVO8zwUbxjCpiMK>MrA+1c0a2S^Efn#%84xsT_nw3tMz!I|K81}N?#5mUZ;z@D(knCo>@WJNSE5}6Z$T|KP58QXwHi=BUO6GK72$3pqut6oh5$W49j`=Pna)7?tW=u2hU#>++&WUJsCfa_a3MqAi0Nh<n`U~#asq7(4cy@i~$%><*FzbD9|O|i{BxA0cY>kA_NBry1YA(HvXj;n}d^|M4K1<MV4{oitMBVtJ^Lj1%ys{;Z!CoxMEA}u#kyvc$YMyIP<QZm~8~H&8fzW#eK%)E@q{hFDKWhZE9*+dwow;nEFJ8K*dq%6^x?v7;ZB8-!zodg5SOPyHnnNwuMhJL&yQRLHLDydINaubRdN&R()jH|FoomzBKqB{G|;Q&yng`wDGS$JnaPacmp~s3Ii*Y#`<W~dx~mEIO-BO2AJSVf6+^1NH&qmA-19IT!b!-L@W74EhFA(g+_o87DdETPfxJ>d_W*BOB}V3qXew(&Auek>n?8Pqw0}R&25Ud#$2+@^PGg#1a#6w4^HrgrGdyEn?Lk=Kq4Aw?AXL>UXlPqn7E2om%0uLl$XfI2m(m5b+x|Arpabw82?86_C3(CBdFi2QY>P?F_>owU%h|88-uxe?{hQt?(7Nc$R%Ad9Fj78_AS4=%SC~hDSGXIDaboSX^KEX{c!XiIk}?%v5i%@@EqyEwUIq4kSL*7Ht9<H1L>eQravdb$cfDdP+$8ZRn8AzGlBydbjU0}kmSL4CPRvp-XmVbkfO=Bo21Ei)^Z-_fn(HR`1XJNR-$|V2fbCiX!@21a?Aq-@#@Db6!U5PFn;stkJ_~qBcCH}&f8%9?-Ew4s7>XUtoSI<4sG?9`_mRcih<CR_n#VtC<LUz&IBKqZ;;3i79bNj$w><%jT3yJZ(*)=3G$)tCtp<&xS&|=ovvEr<SgF^sd$C1wXqoKp!cf5ZXY`NK$c;Lz?nvS{z5JUr!|V3XPy~>tE(Dy@WmV@opcccXB9#D-fnuU{!`p5tP_+`_yzT@KL;v2IdnKKV?Y&+EX-=FOW9$?PG#CnahT&j!d(=}+Qw<!@nY}s5EX<3kNF!N0ac(<-A%NtVHiy`<=B|58;jWQ-JUOsN|yMlw+XNptTsNf<c(;`dIKGeYJh}!t4^9kZPj@M>9?2!*UxmJ>9PCkiQ4LttwyHs`+DffxKVpDN4(bUc?<Ja>e9->5?~b(2~!Wk+4{)dhxH%4Jz}Ov*?<5#ky<0TZj_dFuMq%N_aG_2nfKx<B)s6waIeMyJ;LGBKM2O@PYvSfPS7Vwy-s2<WA-oAN&5naf8&XVq7|YeW=&O7J_9oc-%^PcA77P`W-2LOcg9d*lRi6}XylLMz2U!4XxuL@qxL{5GG9n3#w0m!rO*k`B&%wk;#9=&hq3nS3cL;UI(Sb#7?)zIHC%sr{tzY8_SDsJww?FwX_kY)E3j~+JZ%cRUL-s@K%vZ@Lt@DS7R@AP=Eaa_H<Q)XeR+L=eicojlN%9|Ebh-|1WR4Kl<s^LL)~wt$Pk$l2fg6FWa1Q#71F=YmI9o$%eB$b*I<HW63zSw89e&f891(xTd1<IHCXlAg+OriUWvqUaODlp@|!i2IA~@)YRgtVjIsoz6^dymi*2gh)DGCQlS9%iqI`rAg>Q3xJQSn$7@IoWo=GPV0EZ3N4V9yoorNbXn!He65O_aT@X`O70RYjXx&`cGTEOijY_HHSue5%<>-H(>L7GrG^elcfZgC%mL7~r`S@7Ikhs}x^*)3fx>zKN6ZZzV~|0G`a4`y1!^xI_<3|tQ-We6@3y7K3(AwH+QriWLyG(z%Z*<S}Ai|}0mY>O$EvvFWE2TB+3s{L_E`rS{nMO;1TaTGs171%SpTcf<LIZYCuWxAj(Q(+9WjkAf{ys^2|!=}!C!B<k6K}S)dGKJIbcwK~V_nazMWl3Df<<xbgIzx-Xt*37L7Un`vIX;Fy?uRW9y~;Ghg_~jSq?pa4vURTTuH%uUyefS!i*1jt!!y8FXne<T{~QoQ_~;4u>8;|t!_DU%{B)E$^?hiy*oD+o)WhA@;^BxJX#iNzBjkSLIWq^S3g-VURmGC$a)|t@?A84>QJu^DEcrAD43f_s)*;!juAuU`t(H90L)nBcPF>lPi^`4N;U_*O`r8)O<TNS7^<wL)nnh*uIU%XV!7v9jw-o;R((xKIE;f^|g(mj&H0P`Z0CYK=5KdUGf@7QmCc!OE#3Mzv{?uziXPB>R>D7;??B%=L<C?(Z0a^VfX#bE#*?KI_>6CzJ)dE6Ut|#jcTuDwTYfFIv=pc+KY$|Hqt(PYG%xDTVwM>d!=0)m4f0Gp5w|U}#ZHX}}84)^5y#o9anUnj$VRZdlITFGFeb2DsjwLhb`wEExS-Sz&Cz%cw9Je~QpO3a&zI9&UIV1l%Okz$Pb94gS7A4ZnHp!PHT{LI52u=l1I8zg*UNw*q!S4YOxW;+P3w}nu`LZI)B46V{?l^0w%1jvq4_`8*w1Kiz!WRWKDe5W#Mo5agWRsE=(8{n-9;(U?EDMb1um{-K&)>@ES#wG3O>zSzCzu2wR5fjL@*7&Ru~yb;+`R@j9*T9r**d0FjV3`0tPJoE*S}b%t!;fB*Uy106UV7A$$*U}-1HN%mWp$?L%YTyi(KZ~AEd8|3q6JyiMgm-r5g@bZq@mgOhAapVa@3Ky&`;7VVMa4;V)^EXuy!wTXTnPv)j*|Y8$)U<7SaE!}SYndtlkvOk^`t^9iE{9gp384MpNt+^m!+HDSJ~hYcj??>75);~OqX1A)UphG!6QBKWemTk^%BEWK+~fHIf5TTTcO2jQv?xq|uMwYd`@H1yoEWufpUVI$#GeA9RWu@NV<W`b9o3DL2{yX2Nymz<cRwyzkF*V#fsZ-ekZXeZhr^COAg3TZOrR+}+xYi+1_Q@>z(_$eAXYZm_9>sEP|g9E1ZP6%h|ildybWV1pFKV-$I$d5jY9n_dc{G9%0Jc#A;JY(&nL>dz9$=Une&r$6;7ELpuiff9&Ge)fs@{cRtCmk7mM#qjloGT1+Xs)m<xChivXrBgW^GG`zKR30x*)K)28E7X=ChJ)As~Sc^8O<Vtuu)7}+=r*rL+)D(insT0?fn+Mb^b9>{6`&J_vsf0wrRd>C)GNnd25>&Zzy^wPDRUKHj@~@msw&yk)ZzO@ftSr*0l)dEBakD+&G9IH$x4--5eIlb}ATRxS;!Kd0LCIhkXKsv0+}m>p!=J>w{sOQhC8tF!nOH7aIeF0XecQ%G$KKXGXy5M{HosDW)j52au#iAk-a#pN)psuakMSmu!)O)1D4rUA;O5vV3L+FpDQ4{v*4Ad#p6O!4M)P;n*{J*`nkXuvc2?r((>QDLF2vP8#+6<0M28EamELnI5@}&5-Fz`meO|)Q~L2(H>CoB|kHoR#c_3RdT_x$_+`);%Ye|@Gzk|{3=qbi)QU*>V+H5nm1Bk30PZ(@4slo3HZxK)0@{XnMjt1*~AOZ@{c3tn+#)y9arVQ;80S#E-=EMP3ZZ1JVk{Fq^X_f3^P+7U3yv*1N?yjC^~D+70IwEoMhw-s%HfpLB?!+@O29AdJsP|vcon`4?XJ+*d)t~YHcfzMv^u^LPHWwZv4L;gn6SDrVb&&Egx1-Ama^*nu`wCXkKyL3^)St1f`ktj&FZU)S*ecv=&^tP3Y?3M!jcuBq&M8#GmNKnTuOJ5sya$79FTYC}8h=k@)$eKRcBN;)i>+2Ey5Plkdq8>4#`I@Ey!d1Nga6C7aDMmttp~QaP-=MSnf3nixEbaO)rh48)aEwmc&wX#X3hpFD_tMf4q^JO0+b7F?kUgTr8SfZ=+F1+=7UAPla_^EbfhOq8=jHsqtBa-c3T+c^i5&dx3&o4JQ^+^bMQp*yU+?1&9(CdB2p2yB2K%@Cu$ImhYZSaC>1gKfDEmf?O*P8FQhbOnSL>O)VQ2fler87}g?MJ)gRhL>nhDHQC79EYB-(9VJriUgir5%M-CK>oLM+g2M})sR5sRx#z{`jc?2mlc|Kir1?6K~mn1;VXUsGP2|BZZ|&PW6np>kRfQfz?8JZt{u##w%u9qv02JfcJ<LCn8#KTlkwO>ZTWhV5W3J7;>a3wlod}#E<%yB&%u#Z!d*BMYmK1A6G+8TjQw_3=zxiH%rMSbJm(hPUTw!CF3#O>hd*agZ>%u;vUw`vbr`2|hsmodlw#BQ5@1*mQ7k?~0|mU@%sXwyky^SCPh>t5p~y}}=9PVnq&uHlL?{yIkNaz!pIluS>=&M^v3}7iPh(P9h;n7=^KxX6LvoB9O&3#dPKwYw%yQ23rgNTT;ElgE+1YwTH_UFmKclZZA|>dqV1<7*W0@s@eaTQJIfNX+wTYmo%Ew_}VJobfH=;2F@MpHUn6=KUP(k$z9B`a)f-#9p;xX$&T3<tnwvb};H+AJJqaqRV#peg+$lM+yR~+GB6&h_?@hRnI2g;vN=UP-;n{3pe`-834*J0tL(Y}iipvY~-95h=O)AcG=e*!;DpQ_2)B%~wOoOfOp+0j_fHOVI}#1ceei!b`AVdBi)_<cgprvoEv7y_mcM1afs=O1W@z>gR9lE%T6E;)F!0PL5dp9T|Jl}6NQghlmpnqrewO}4s}C%aDD+sYKNe+_#!QgRb;16L|O#NuNTn|S{<y3E4P2<5ROy8PXJ#_!=mCPl@W$GJZg<z9-DG+3lgp-mv(mR<mkVYIL44#}O`r4Y;3G|n~U`3!wIYZ24Uq&qvTKzh)WknzLQMnEo>4C_FTa-5WtG;e~GAy=}+I%qkG6oB)jX`M;gP-a%3(%D+JORGGd-HdgYHS-92g70my085XyA@3_oSaP$p2J%ij*ap20J3J0}Xn>!9vB}&Sg-0V&(~R4x^AoZ@jd3_O8$ybPq9|Iqm_czJ<vG7M<43<s0GBo*hyLdt@JdKa{h(7l?r}%{gk7H-0AOXKcG`@Q8tkw<MB{r^#b^EI=amN8L%=3e_R}qhW<O>0XCVunEb@(BlXMY+dzZ*mJ5RbsJG(Kvngx+^ih1ZvN#$sJOHeeU;v2Q;A!;1|JimI?B@}=H-4;Q4z3dAlGM)s>bH7{ft6&U>@8pl$U6&6()4!i@KKhn$K)O)ilY%)3YQA%QK}3daba~A?XPq@HVi13$EySA!wpE@f!Cb4ChZL0s_aj)4>ZV(o|L8Se{o$0~IUrvFV18sM06R!~W4b9q1)XEkV-B<gz@G1+`t!K%FcMSTIrFW=p0c+GC&fIF5r>tL(xBvxfU|qKQ6yu2iBgqcEEJJ6cQ5ImyZ-@U+m4cAd{_`?GPz$P8$5wb8|uAqp-W64;W%yXctm$nL|qhn019!GW=5<%D)ot?pE|18>=H95<<-b3tjL>bikP}3W6WO%(kxct?m|N9X#-2{comQ`k&BRxr*r}S$Q0^cs<o4`D}-Mpn}b&aC$P-HPWd&+<ioP$SZ`aBxZuqcbD?=$k|eqW$RNFst0EEBWtX(MDRys+HBb{YcVk-_p(&V~DvVnh6`koQavA~X5BIy<WTTlDj<QV(P&zE$t84QI@^|Z)Lrqb5NutsKccWJTQpgEF&SDEVUI6?;nwopX`QiJvxry?R3RCT>=W*^%Vwc2Xk8XcFAXJ@_YeN$`n-p9alMge5A;Ib~f*wQlPQ0Jg2v$h&H7vk2jKfs-zIKA<RcK%EklaoNs;D9_1@Z=s2#mtxMgDTVw-~(?=dfQ}r}n6&7!<xN<Qto%-WIZeq*iT4K0f3Rk1>Y}eQU%$IVUn;;Eg18pfXpnqV%Lhx}ft<f?=A+07i=FRrJvf=9VB22pm0F?D}!odl+l4AT2WzDXkS}{9Fh5MP=r|`Tyo4!WOuC)*o145{S|t5Oi%ZP8*cbA&U|^abP(vpoQZE?iV^%w9lbcK0#o34T(?xgg6JC?FM(M=e3cU4S;A<Yj}7QL`58d0U*PQE%@UPu<lC9s6B;IKF43KY+7!#N0_&i0q!bQMWu(kvX~b5O8!?pNNsUlMz!?dw|_@IiD^EDJ%i$k4dKvl3ZTUK&<0Y%x&zg@1nmlcPMj~r4c%L<{*H1dqXqsQb4P8neG0pgWv-+cQ^QB6SD9ZM2V!%c2mpFo#G0?<)kIK~4!O_nP1#}rEnl~eF&KjRK>u{JuA#Bc;jAo3iC>>k$I~uo5O{#Xv5)B`7RBQOSY5<Fy)C;NrKW^*ot7b6h?b$cXsl}wnq=5mW#`vCppv?A`0G26Z#;q^QzFG@MoY#=r!b%#gm&b8w77@yFG6t!RO^h<^;dB6IrrYlINfT(?6~Df-6+Api1t$~9C(09il^YsF5NfS=_AiiiQ&A|`i!6}*#LL%f+3`U^}!)XV{Tmw>nccV$1W6{=1Va3*xT5&@aGBamsP-Kgsel^d=#swN`alFsiQQ~n#2M_;a<4xLO0j|n@KxoZ0B@9<=2%z60XgXH`*zqD*_btoEzX7!B;XZVnFe%wK-ol0Hl&cSiJQ4ojln+TK-(GT{W+;$Ixc6yrH5aRu|Pf(n*Q`KKswKR3P+Lt)V-A{H~w<i%LG^s`h$ZlY=1XFFUI4kl(t{p9sHen>c81$xBybQ^EiVZWW=`+}7v~91rcR^!*Lk29gJ1WJ$`7O{L{?VHBEWv>>d;S6Ow9Nq)GwxD4a}lW6nyzKP@_o__1uyidbVd4L;}=dj9|;ORL1nx~fMGuy79|BT8)^0=AzL0Lck-vZl43@IJJEd7Oe23MnUn=&%0YY;@kvRM!uLNH9u8Tepo&h`*^t4utBH;;*Jsli`7L@99CI*ich3|-;lnSV{FME-{1h?WK1-@1p$62yCXN}WVbd*FIYv*@%)W=<3$#q|Xd4^alBkz7#D?hMF*hf*=o!`PlFoHYct)d<Sje=Ab2L6<)H=*~eXlQd8QmpA*w4TYt~D81Aww+a_cU;x)gv0x3A^dN0|!69iJF{kQmGbK~_%*tpx4pq{=G7M6>U{Cx;<eDL_8UUM!T_132{OISRlR(A8d;%XxSH;mazOU=cQ+}*krxYW@mpSJZ+a{Ckm-mDBBcdrMc`h044JjiALcMO|tW0dpe=igRE9;=_M0|~}ysvyv{JXH*c%@ll^MTy6U&3lr&m4Qz?OR3&gOzutSSrVbAw410wO+tx)k5g;7C(>0A(90!p?qGYRu{zT?U;BWIS@RTx5zAdp<){Ago#Dv!K<o;vy+uF93c+W7(u4;we*lK9Z-Z*UgM^AJEm@C<^P#Sa*nIAc36jK6K8U$eNgM^)|n(SGI8Jj8!u_}38t}c`8PqtpZo%W!{!Fwi&#|;7ZLM{F*8PY?PO`-%(fB_(D2C!U}DnP7%fCl96XDfE`h}xe=Q$Fa^6fjB<5Xb@~c=LjlkeL^FKre!AYolXry1(GP2285)UHpKo5-c|58UBO}`V)@3tEL>UKVHCY~Fvjo3r^q!#fyp;Vyep#4v&`ia}RWxb+8@Qq38&?CADZukq3WRG|(YZeI4(DnS>?u=w2iq7eX$`$S^`0t$IAorq5l*>XgV96t_dsM)bM->?Fg_9@LeaN+@BteKoZ7o_O11FBJyiQbniG9G3>PYfPeER^Hb4T!+O9C=~oluAp3_@h^o%>#qCP!1CfZI-lDdBOrY>Mxr<@^w_k9p4vXGY6M^q;EbhDB{7=p=*??kGp}3}Bsk6H>FxOLz^tdb^tbm)m)t9Tju2Gj-d_+7gg&Ma_sX?F|P9Oh*01M0s9SB5H`CRdRKY0>6fBSq&S_*2TXtFj9s#O?{6CzB08r6CBg#agJd7-+0EdyAzHHr)TQ+71oGmG~VWFXr{z~FMR5LESy+1(rkLxc6_|DjQ)co@2)8Fzwh2~fgw$NC0s|}K8@i5DOI81?W2;R{=cPVsC)Q>f9pHkA3BhOf4`ckvsonm8pq&1;&0i**K1TP%iF~d)3N*!SR)*rogG_x*M)<12XK~4M$)zMO+FzY$3_F|rz1Yf74QnI%~&cqo<(7K3=`CVE)z#j>r2~SYt3t@l?+d^lfT}SiXARG4H0tZIk*sTB~3(61R=G;4#!rLZF~YGlV4ke#&=&O7FYBavR)6H!EjSDMyXCbDE`o{RK4+ja6LNPk|@oO8B+NKsk1|m+mDN`q^Z<0IG-=!<+-v*gI5d1d2qIo*>3MXXGxo@N8e|FCdVJ7UE)p~@t`W&t!N{A>mqU9ROL28<dJbe`~^qUs3AT7RHD)`B>jQIHXNVf-7#U~x2a`}mbHts09F)W3@|9}$Fn}UrKOuDLAfxmc6Prc31q`Uf+W8L533(xEGgr!6SV<sDPc?YmKwu)xf%hhIriWc;;(j)1>{Iw0|?S^M9$NIdiAA5acQ6n#WBM{@|I-t6!+&a(&J;pF)k0xo?hj62Wn{=%2yh^3gu0-WJ;nY*?IE|a#6zFJWD~Wgmlz3js^_rVk#@NS23wh){QjJpb0{A+}-4Pm*^>=!?JKIq@56|fMkjF%wAQf+7Nzxj=82cWY3{i$`W4l8dn7ltVRJ1iTB{fUdD!tGvue@imthWG~6r{&tX!)es|^dyNk`Rb_pz}d{Z<AiwmC`4R;kZ-xmquo8ATJcUEbWQvP0Yqn<#E#J>1083r3AaHpt}F=H3miG~j4lIII-5f$=Dm6k1*<%vowgkjNssg(npr<={$IBynS!4_W)&3!eJAU=E=lM~sVrc2{Wk}h;idHDvm*S_he^}6x*8x#pGGC&aBuBguZz$3xJmSl1NKA%~FoGGRcO#LBSf-$$IRZ@??4CANb7h{Y?pd2?+bWVs#u!wZ+T3uUCa_)Bm)>&fy(<_u8vio_}>qiLaUY`cic-4_Z)iYDwnaX9rX{xhKj1b|*$uV~$d~d$R9-xVdu&OOA-;Vs%M*m+U>m^qucy^X!T$VzA3QRg7b6ga4O766g9a}N`AHy!Pob~Hu?C>T^9Fa;u$5i!>1cSnO#dq1|Z1IHPdL_$gaB&}<LjWPx#db4Ww={)}$_Q?%>feO1Bmw^QK<Do8^N0hYB^^b2km3gdlz9PFHQ!t>)FEi$wWimw7CIN)x7snYk-!cPIh>oKd3?ZLpt#@vdNJ}3CI6tF`M)n>{SZrAaz-sLmXlnn094j2_#C#NGJH)wL*@HFF>wptX?|;9A0Jvr_Y#e83?a75QIxrc(9BeadBcbdCz}I@^T;sic5|AeR3jPCkmyD-<o>VpEKkWK$`xqrme~vaaq+8RNL;sO+zUtl{N*17NDw77<Ew`!v<041EaqAI#3{dArc}q=ALXvOX?o2Q@hRP(=;}B{WM#%R5I4{i7?m0ExL=@?<Izx--&U;ZxAZ@hpk~!^xc`7h7T6<cD0p<6tgWK!#4y4AmP98=#uO8QX5Ym^@cRajR}{N*+1WS1Pb*ibu^^Nf^@`(0axFRPB{c_7t~1KiPTY-<>$sjIz>6$*;cbD=^8@GN5%=w=3FpA6iEf~aNO_R|%~tG!sr{Rh5?hcLt#AI+6rPaE@Tb)DWj(9anz;;Iy-B3wVYXY08A+{=$AnaPO5W6;NgT}*M`jRaop2`JA*cWrQNO0Zc3>*}k8d1AY8Qq8gKUkP5|o;t>uR<X1NSSFG2@`|US<L`vbhLy)AoI1BhYy@?zR3NDL<5qO%S86E?R5=#Y!u@Cd>h=wCr71L5A_4KP70Tb#guXNX23mUzv5u)AvPyPoks+W(&&U+099MmH{-Vr^D)6e~?+hYX=xk;a_w8?jWT1^tJTbC30*QHr*+y+}<pen5AOuL#)AU-+J(YNDlq-bi0`wzB{VrQjl>xiTV7kzsuG|a$VUv9%7)C7&m8qITv!@?|pl))JJVm=Rb|J`BTDSzBUk;!<+hQuGpT=HU?Mey`TpiCR`qjJ>K|+4Z11_AnK<-L@H1D6}^#8J{Z=ZuEa=ukrGK_Ktf$B8+sAW<G1c?A@174lRbQ(t}7CxgzPviQ%5A`S+O@AX3%3J0iaH=!|gZ1#pIBMxwAh)4uw#ZZF03m%GQuM(5V(2@)=QzzE=p(T3A97DaMOGU>H+wtSY3Po*}}?QL~seX54-M)z6q-KxEN{yR5wmrvb6g2WFra8taKHv&jeIu8oR?2S3OSfTD<X0Lp_o*DcXWK_4TXH86poVz`FYb|GV<+dG6pCWeTRO~sr|X~$qCYq`aK=JCEjhA(yvY}ttxyAb|@R6d2!VC2PZq6WN?VN7TJoKywte4B;bv<H0oVHN!LGHBuLVK~E};J5ME*}AW?pw!$nJPvvWwbB?IhO(N}<vDL)un6RFZ{*%H{?%RZUHHEg#_qQ5Atl)AVQu@kuKVkc?9A6?G)es<V;f6G2X?fhO@IPT4Mb!36d{*(Rl@Q`@A~?e3Xib<(UiS*{{-0Mjse?ec<P7!8W15{0d?E*HS|`x*BW-#?)e)fC_RNTno~w1vAJg-J$5wMn6ui*+Q-&OR$>wj>vdtz$MJK)x976MskV}=a6gmqdL$@#CBerVEw2puOZ!2XAdjyo-?=%iDrevRe|H*l6)j60R{H*UF8xhR_46UFAfo$$6g6-c*9k20o--p5{QkFal-Ypw7F=q4BQqI@p1X_3s}#8&lw_#V0D5tr%g^Cxl8Fc}A?Muh#eL!Ah*BIC1l`F{-neA-%7c<I-r^Ym*&IET%I9Ya;)1femfmCS%1oRF@kRW=jqO%hF=Y?fXfnT+$%1Fn^2do`QtH&W*h}6_9`@@s#ECgC`0x4&lh+yl3TB>|F^9lOS@So&@$0p0ftzoYkK;)vuU-CReS2vb{m+zKebv;#8Rui2Y(o{G{D%9oWz#G7c|}yyVBeHzFJX!4Hpt4zik1cYVD3Wz!}3{$CYbcufi%UOW{fFdF`uxDNdeSE-;P*-h!=4Y%JznTf?Fkw0EV$90^(|IKT_h4My?4~O0S3WhZq5>PW~8yh8ZD|@CR{lou{1W5Y-id!BCbFfev|W*N}yVMWDq)(IU`;4|!{_5zGV}S}FoDNAllhL(!)@uz?%|%FpAB@N_9_SgA&@7~6)JICKlHP=UIJt3$%eb;89Iy7<~+swbuRlA--Nd@0VT{soaP(L~UenlR8su(@yUTGk`|LX0d08XZu7L6R2GNN)&@>LD^g!R#TgPMaHg6W)_ost?e#wX&B9d49Yj&dLEClDtzP$}&MrUYJgc?J+jT3M2AV#)$Gm>xmHoEcAc~@3Ua#+TL9My8;+dI@iQ@#rW5XjxeGmR@|X&s(6*=c21%|)~sI#0FFPp00bySpUNBfTgKlm=o=OSm$kI6Q5m=0fjya3Sp$pc$J(%joVY9vt)%GrUyNNXYUsvJ)n?DuX6b7&Me&brOg#yf0nuVKZ-2})o6J6~(83O)b))auiHG}pl@yd`az%5YL^J(<^~fg##sTd2ku=;zVEokZQris)+u=<zXF+PTRGA#bxWMev#%Vs{>iE%EgSALHG`WeoAf}t0oCS1hmZHx_(`i3B0Yc&ik?Kk#PK`GDD4-7{<ZGb_mKeN+f|<1%vSvb}hT)p)6Sc-1m$IlB@baZ`A+|Qs%cwP5zj#!OAs8Tpl>!(W%J%xU5dAM{Q)*Mu%YG0pg)HZGIjNLw2*K8aX;I6Eb`M<HFwLsD7XMpKWVZ7YxL7%_nAAV~q;FWKrEu~h1jo%@WQZ|VQ_7gT0+7rx$b(T%xw1Ca4X_mO2DmeBU~mNarOrf9GxwrtQ%{Z};1$RPm&4#tXx0LxSUL%M&NFHlF<i|~u5Uu-hdnB&I5(ZVAz-eR`A1M0g3zBLDQ^2-{O7kHMLCvkBk;I<INex^aRt_ElkptV&A4`r)wm`^dxW(EA1<yOomrmVVIk8tgSaL!_%66o3xTUv0JvTr5wwnF%`LN46GMkHiIw+Q#}bYuesxivL61_X*^|Ei>oN(b^OwCKGe>>0tXL7x90jLMI7!46V}b^!c}$8n?t@~092!1+v-+etX20C<Sn$7n`xXlXi5`c9kEUnDmZ5_)Bzgq)(jm-`O)H`12HYd&lpwu|Kb1Ztov{)I)ri%l<3P21(axi?c(-2a;?bs(a`40%1VwM(P}l+-Dsg3VU#v__nS$rC+Wy-&0d($X2(HwOsg__Pg>JCmde53#*oC;Q1JtH?irR?<!7Cb|>Yw-If`3GJzTQ%8sQX}8DwiLL)6?AMlmQp`v-UBj&KnmXA~5FOfAB0PrgPLyF<~gu4fyD}5<WX3`#;X%$95zu+*A`h$mgC%W3iYoNzzu`!~Xg2;1O&+p(19c*CLwlX~uR4XZS5-AgsCO5Essi(~BmVv%A}@ZI_@np>Hp<ZY!4(sYXO+)fR`2Z)O%t4_i4D9-5jo<!ZEk_Km<4^$qEA%n-%|b4+zCxFXbEky408eYr@}EnuovaemQxa^j_x0EuyE>AzKE+R1@~*R)Mg-Bb@5q`|E7>=%?=8gaOWu+1QvT5N@vjmIoQmdHB5*1ykDO?Z+2!Vwm1mJ*kf)o7mthhO>pPJLjS7Jo)|yn)1e4xt&#3686$K_9M%a0;%*Z{i}l93Kw{=%q-*fCvU}Kpx4_kD*nF{;efu)MvRCsFx-<7^f+A2-=$KoB*L0?VpZ&d?h384Lr*Ae#%u;C=wOJP>LH06hLMqT7s;&nJ<G@FcVlK;Y~*AG<~LI(#>&DN$5aP(;t=aZ9^KcSm$qVc8U3-E3pG$nWXC?KM9=Y{YSqgxe1Z~WdABZ0eeSr;YLo}`Z=}V<D6D>-rct?)c|#?lBD&)RLaNB<cS*x#SQhqnZ?05?GD+$IPdCl6s+Bh6Rjk-R!lk6&p?B2={aX@?4+c>r9fFeaiAQx_tyts)qCRdRmD1Ho}TOqmlD11ZZ&d#dK!83`!<-tI_Gc80$J}?9z=1eSJ7dMRgImy8(&ncL07GF%nU%;lSu1K9=%9#nW<^xgQZkE7Od411fz=(BR6f0_DHIC&F=(x#G5CSB8zNUp)j(j)WDpeWZ{)xB8O%<He+JD^lax;(<+?3eQ|tfFr0QVadg>wAz(5L5vtWOfA0DX2MVC9NJ43VB`+Qp7E!X~UCFWhDL{!C`<-FPzz8@V)X(6$8a{q4tzQAx-{}Csv-mK(MmO&}VAP-{c1|bvq<8?YO|4cZT$#Xj+Z9jSnG08NStYk;2sa!fON4k)oav1>FJ7tO?4!r{s(WX61)}LF-VXfg5CCNiME!N#T1bm>mx=muiM&!sE(%62LV{?zSO!Mi)h+>?{&6|Tvf6~j^?jMijNS4usb#O_HlcYj*z~q_94+UEPrzV!wdN!8RR4{xO<%_<$B(dEa(bV)?G7~@cDwUh+`9fe)^eE{#Q%oWVTR?7pV=M!QGu1a#$+`Tu4v7-z7Jeb&OS3chkEFR=(y4O$2E`qG=TUyi={;#AVQ~nIffWf1T6ubi%2`m1kk9mO(zJKa2oNXwgp^73nzX0Z8T<=-;w}Q?K~uZTphe@i{X8P{Z)a3OGiKco|xW-oyWhzd+oQ?a`*#{2~W3sy-N3_Sa;Oa0%V25YxlVrFn-VBX}C%$W`2R0BCr2v?5Mk>*YHF_Nw*rfcIC}gF`W24!_^MGg5d9N{(S@9a+$(*$wCS596;J1VS1>Dj(<Jqu`O693fSZBEX}*`Lcm5pB%2pYy=p0h?o)0vn#zPB(G=M{Oo7u6mR%5{NtOETqiHm?_+omInuPDU&eF+x2nM~Sr)KuAfU|&sp)>ArEe+b5&-#(6)s`+;E;L1*v4)~=Y0zS8Ucdz+?rMO-q<t%R8p9tDS@Dq&#Xsk)!SV(HAZj^pXn5c_VX`iHB-wuDx*1R2p<TRmAxJbj#f$90N<(~dhuc|iyKlODCcd|+PPY(~>#;(|tcEJ-eWkj_0HBC4`+iH6BDWuNXf5Fjznsvz+eOGajn91Fo1Fffpq>v9Ppru{VsQI2wHDlx(nO8APXntnyaVd`SeXV%EmGEWhBJevFooOnXrf=7!@;-H!V|R*1vZs$;85&!g_6dQ4Ebf}<SD`4qu8zTWQQ3%g{oLMC`kK4QA(9{JOG~5;%1`+xWDHW=l3IMnbblQ!IAxi%T`6sa4ZMTKM2%S5%Et*|8nG_?N($yL0CNB%+Tm%*2fIuQE+W>z;F<c-X>ac?8^u|{8)Vf*qQKcCh6ITKRKy)7ct1dUl(nGdX*aS`_GWJsNX4VQODBOI7s2ck)~yUwV%4s=!WWwUd@xXSU!Co9>nm!0RxPc&}cSp>N&8>OP2Ln#P!aN&8XIIbSLPacwR2F-9TG=9#MZ3nznL~sf;-MkeC+hX|Qv9m*sg@6Ho^ZX=3(!>j>gj=XWH!%(|V6BUT0MrJ46eTY)fNZ{E^M{xWOBRJW85ohtIOHfseVY-QYO;xPx40a0tiifi{2VN#Aq<-UutsDwus&L|IFueiJEm3Ym~sHI0++mG0-+)4b}e!|$t+K!Tc49IZg$p$#rPxg8iOt(K~F>!OG#FDsBWxNAxnHd_yXG{Zuw;2E$bul1lgz=Ax*$NzQ3*P*%`+nufM7NACd&X=2N9&@Ec`EilMR!g)ven2!#obgMayDv@icP-X+H;_xJ4q6vhsZaCbS^1>PEX;<G@K(UK9MF`$brs`j+arb?|n1vAPzZibj@iM(m?U+DM<rzB<(o`WIzi{JOugyoo)dQzkE>!g|5+Z|F&-_oV$>EQ=cG(0*NOH9!m0(fu$k0Y)G<cpEe!N8;F7|obXwouCML4ss$m;MpEo;)-u6b$kNjsK+!Pk^RNt?5dc;aSA4Tg6(LhoJ|$2chf1qbBCuXJCFyzaanU(jHpjj>r*c+<{M6FKMKOUe=-~VBsm&jMO<c~0Aim{B=BSg(9GR74;@i_NE`ueD<4}lW*lXsj7}lLGk4PpKbZk)!ctJ;_i-9)QfKDo$3%F_GY>>8TG>IeKO9_%bIF|3L+!iR%{uyTj5D<554F9;CldKIs2LbybVv+@U!jv<8D*Z7DN<iE@S9&#!-Ux=*R}OJ@1$=_n_&K~DHh!*F;d6B(64aDQX)S+(ISE$Wy~%~&2NtlE=lqrfhoiQWZ>!$85x%paLY|Don~*1*sBWxPUSlE|5Kf2-!ee-wS_(`&*K$vhe;mD8uv8#cE-fR&I}dmHGwBu@Cw-s0K=($S<_Mweh$cwaA}AESqv>8-vx3mM0&)V<uhm1s!1gnG|9Xy-q_Oof<ETTgb@i7`d7lG=PF?ttTgHRixHAJjR{3&j03nP(=^ETg((5JAV8Ow+q!c5ZNE~6n%^)7huDs(IPu5+!M&Rti11|LsrAImH%%z=NTe5Ii!ioddox-C(96lg0eKa2TTd(i-_m}5kUcdU?1!z0(z%fUWSZI$bWvgt5{k(xwlov+?W#F8Oq@Fr4CNAm+|I=pIHjm~Fj0gSCTntMHi<1N1wxRaW0->*;fDfKxVdc>NkWUlE#8Kl2SJhx8y20Aa;|+gAF2p08#DqhebvFwtu6aL1{?>oJjCUcmAOv2>9KTtD9C&0U?0_wcy(6p|dn8z#asL7A`UX*GJ!A*`5OMda`dM*)Y|>4}tKMNxofIH;g0Zs|MN_5mmf?iAH=j~R$UIET$4AOg?jI{}$mRi*^A(t+jM=w=G6rb8gL^SBHXXwbA|OiwjW0eA{a47t;d18u%{g+vkak*RTtgkOq}mACa9b>ES#)kFDh?|p&bne;Lwen4<9wydAkWSJiIKN6(`?W)>$p?_XI9_K*U~zg?v-BbX4t(?Mc@0dp%p-ZcOqSO7m;;QHi)2eW4cn;x+ndC(p8tz_^ML@qg=B=z%o})f>(JQc(11#YIoQfkfb!);HQ5Xq<L{7hYt}Nll#J%f)D)qfQsT&As#UB<W`WAVhoFcMmg3OOAS$@Wu;-M*8l?Z**y%>PXBUu0{GLnj&q;PDf2ABcJMR7i1bxD!!5kI+{TD)ODZ)9!<Bop0<y9GqfDR(SU_@^<YC7u1oW`vOCh(lM!mQzl7TM7Em1VcuEx4h>?kph(uc@Ozr*$Vwwr$c9l-^68&0ooX*M%H_)I-V(uCH$fR=jf5z{1ut(B1M12*;gZ8M1l*7q#Yx$b=|^yJ&)X!OIm6P!3ux3{cuIR?=+0Bg`BGQ)tO5zN5r(E7~z-wG#a0r3ctdI5afsd2N{LvcbW48HT`N<*Rvu&^>P48#=8+JekW)eytDbZnPkO`wmbMDVC{$3aVL+pK%2Zo!XLKNivP!D)Qo*xZNDdNuwcmY1A2%_u5S%9YA5HRo7^JWu%U4D9svI}`W+aq$5HH~$y6WMvHkOAX*F6OD>U_J3uc^H1~g!QdDs!lxgeW7gM!O$`CE0Fb_C1xY3s^u!1JeQpw6Q;}jC=@S@0bG{a8J5psZumQ(QQm^I5D~c)g*IZYxsLL`{L_3LVi<?OSc;%BW*;56`?%(dStp_r|F%Aq$44)7$mB_REYovftpL1eK!o2X!%PuXbj&!lvJWtWIoq~bJlEeN#6L`1ph(4%X2~*)j6#&plT5dLMp}LmLLDn{|1U^lp2<+lTShHp*Oi<#C+pZnnH*l*8(y?}fpJDe%Vw0n2klIqYrgQ`BelSY^M3YARdxNQrQN&c=Ae`6?n!_D}VBwPg%~BQ@k#q;!*$n;(x+vm7zn0G}2l&lwEfps2In`AC=|D3rz6WE4D&N(03W^831{A02Q&1NoY+DY*Y`{eMT@7`?TBgS!n_+}!%?3ostNb5fwZlC@i)MqTw1I@w;Z*(6=2Hq28kS+m;tZ*=IRNMYefbCz(fAv~n~n`o%-Er_>@LzQoCnZ~o?6f)um&Qe?As`%4ailPI87%(PF4NjBbUpO%K;6${AYy^F9)=-X4Dx2pY2LHW&3ZjDa`~viG^e$V-FC7({gW-4IH6$&YJ8u2Nf7REKMLAnDtu+CCSTVRZ3sBFx22~+3ZLXiDtyY?`sP16>n3EA|oiv%sQ}Zc94!2zHN$lxXf8no_w>R0$0Mbeuv!@fSxOStpm#T!yf=ke=Am||3QV(VrGVSR>j8WIbQ}McRuL#R~9S2mGrujE>^jY(K_M}k~;vAmANaZ?+Z#;lb@*qqC!){8G>hLy2l|q?}fv+t9HbU6Q>?NVKB|+2lRW$5+VOBrgbYxN^leY-UPMd>ACX~N%G_z>57ucGk0HJ@qD1uRVEO11Eztm06^SX%*F{3oGh=oybJ?P^UvUf2K-M2E^m|Bs369Id>(y}luWf1wK9ta@2BOkI>W0)k)cRz$%=CmRdfpxy4l%rC}R6mQ^dv9Hc}M%N8>`GZ3;YNL83{0zE)z@={TjTKES}rYdp%;x*S6dUed=X<_OcX<l#xFz{8zX0~LOvCLljJbsBEpAhmT@j3hPt)7}P%znK-Y=5dzrzjYoCDxtg1$`!;}{H14Z;q{N%h#MgV?UaLA#IvkD<x9R@%BX^vf~M^1Zla`2jIBd_sA%%<#!z>7Y^HqN9c>iD#?~zZ=2dVCmaA&G5H@_3Q=vTaRuwfHia?ko{Mc&;I<>cH>v5pL+6_{wrw;i+Sow{=_K~U{WTe!^{&tjz#L$rWJ>%rxK8561DWpE4pAauzT+Jr_qxP|Vv21LJk-9Qm&}I6T%t|}fWq`liucqh|3Z%0|cfqxs>H*cY8KmAT;=i1+&a1$1`;^2SX${l*6vIQzsT-j#Y2hkv)}!@}y}HtqwmPY6gyOYbUDO?WOf(NR5)GoAb#DV;?)RF*S;GVEAkRVBK};_GRLL%D#pVivD>!GPoDqYG8!ZTUlvJEJ#gLvahg3tpM_AUxxcLWJGiK|jX4#!}`!j5=A_9&*(okSx+P8eGnRf1_64klej45VXfSjrQ(<Ax%5*0QVc%)vMi8w1VoUrsgrzK^l(~?JrWZPjiUWq=_EMe=7&!o)2&3;ricqf!Vwu>;Fb@sH5)!Cx$H-rsod-_^nLRu?vDqk59Bdp~?y$LuK_d_=xJw~j_nZYx&FK{egV{b@4Q#Ngddokwz1i7i=W*nf>ik~UQdxB+7HWvs<Cr@dNzqeS6bG5%D2d=zS^3$T7_!a>VR-a1>m<K^SMC=?^;8q=c(Qg9R)!?F}o8vGIKnpa{fEq}_GhkynX~Z(RXIBs)4V+fa{k6!DsP<LI%geQPi{zWe-!pvEVGw_MmpLpPWr+Tid09aCFcm_G*g^h@1-^TZOXqqd&`j&hR&Qk!&<GH2zr}<_mMIZNgAcStU4uUNUH08iSJC7#+A0buZZFnTZ2ChaD%}&#2kNAwClgvYY6zm{d+&LrBP7jph>!y(^p?I6sMB5(x}^=IK41grv0CLysi20bCz8P3Fp<c@O$t4eTV|s}A@@W`4wm!P<^MhKqb~0@gJh$=Fi&(kddcY}JPLVIr<AiUWNjjd$E@Eb&=benN(Kl#6BVv6-NJZLK9wocmSf>^D%J^$a@w39{@cuMMC`|h_p7qV4P^Ltl9YQ_^^Rh_>f<YUzVT5o%QbvH$0>~n%wtlsv+AU2AS83Uzy~l)`FiX)TabD)8MC>s^al5qAQ05zf3BUZI9GuBSd?<r&qX-~ULIsbeVmN&9)<78MqQeY3EopKS$DA|<-JSKUKIY9TtC=eIkDt{LGcqo#5Put>0~@!o&x`~0=l&0>m5u#x0TIlqrF;Umz?a$Opk!N8po81PK@sH`&(uhRaC}+8CJn&#vBzDBVnq94}-;+Bfk^s>J?af+tA;EMhKj2upL@H{;|xjOsgdtA|Punr{~po4B@-pfLAe#0M8{y#W00#+N4H0;3#y@I-6`Y>OVg!eVzzvY2XwmO72zIBo9{y4nrq+8RgeVbLJJMdLV2y7gKd$U}Jpe_>!v!)9Qv8Ypud%YgW<36~ldcN&qk~fk6xf7DKozzp&TV0BWKe3KKp^7SH!LRy=0Qp3nWEAKO*d$1B!*72R`49CM5oSj|P_qxx)xUkr{1C5<k|Fx4PP%TJ>dulX})yPj~4I#_)@Q_=5j;BN)$JFnpkyI&QKK2&zf0X|k_un4dS@kgVFCyY^!@M#R#)SWb|4ZMlw3-;hp%oB118fd*@{lh&Lui`CGELnFt2NYWF4_6u@DAvT|^$5bGM&L`!dALabTfD(`l*Sy25#14Hf?u#<cAu|~gBg&l22t*_&C{XSt}WEyL4j3={$!fnJop=1X{YJ#&yS$+juy8zR9X<2p>?~KChZaWquvuCwbj?+E|~1cp+YLXghJ45Cy&Eka^JiDf;`zRf!f}7#|SXJZcH6og4aMGzY$hrK^O+vwqgvMRsl8Ph5~^*=!Fk`zUJuc=B3N1Vu9?q#itevh0z6tU7y!<=K;^wSPtUq=3N`MNeAahhqYOApTRUJ!$rfIn$=>Ilk9U0OF+rU(XRs&+==SZil_fr^ho|ff>6g=@A={mN#3&%DRl&mq11G~c!&YgKS{>;meRfTp1g(N8erL-0;p&t9$XW1^4fy<<tEPgbl8L%B9N~KUvmDn*oDpqiAlRtZm`TEAuVJ#-7k~mvX#uyH@Jl#C>&e_18jgvoL(f(Ov}^bZOe!e+giV+<#v#qlWz}Cvz*EyM|3xYZ2N-tg)oLaPdhn9-!q}5`8&~oTOOyB6g3~0LJBIHTpFYe$joOEE6j7k(gZtHMl_AN)(JD&R_%mhqlB(Z`hgzdaFjI6WE51_0661QqS`ot-?ErQb7W*+C?_8Ugf365c5HzEQgWC|{+Z=J^D5&Vyc|%#$_Int;sJ7R-`{ePYE$AYK=H-e?A+qu?#!!jsxxw1yDK08l7Ia^M2`91kEuv!I?OXr;Nj-<Qf7%v$j%cKNpg<5@Zp|u@hc>6_mTG%pW82macL|*M0u~k!FvcE`=JIqjyKVgJ$SevztNkhU@MC5AEeY-uu(_D$-ib!*P0v1R4K5kctyC^fbxGYLMs9*1^0)9@+4Q>Q9)_aEoiHUy6eF6I;uimFw%O$<Aw?5O9J!m4!ka&xEjb#9c|%1*vwWxin9}0>r~Gh@*4>TpP|J~TcwI9mh60srnPtMab@5{Ke|)iGpf{byK;i%;JEkv5#HUpF5nD=(j<QYhaUEiRe{p};M>jx^h#Mmk?~g9f|H(JD1}6LllYvMeT3H3VR&Rs!!<}D=a>PMfipnza}-YBT)bIwxKHZ#UG!IJ-g!;+jIJN}qqo#S8Nmmk7X_7k!%Rp>5-lvGZ%K5|2NTv@odG;s?SEml<7;4*lo?SAY4jo3yvP#+m@G*Edm-rSWGar?p<%%lT@`~j2E_%~nhB+x$lq%!Iut;Wrm&KGdMyhX-r{g_-k0Ao^tf>0;;N>oa`|}UMq*dxa|p*E%z$B;r0f^J>eUaRVrW3@;2-w}09S$6y#Zc;1=>A48fwLUngbx$SQ#p2hq_M&UuJL~pvj5`nRhg%91yaK#vNWDd4kAog6`P1k_O}dzrG!Crd8}P!WIVO8yxYYs&xA|FeJ_J<`D&YbwEA$V8?%3>(h{Dw;t3r@H}l~OL>mgoBvfaX5ULKdN45phxgIXScM4Ye*=9VKo|5#g;OO+!^E+D0s_^jQrW?LqehYC<%<G*sOI8N<v77hL#{#++-oKo1(=BoHo|7+EFk4=U7+UrSioenjeUtO;py>tkw4~6ncy_Jr)2(a?Rn{lu^90i!t>d4Vume<LdbJ^a+g91C=j{ry9lwV=9-w$?BU@utM||+Pp<eSIwe?p_~Z{V>*Udsf$Sp1x{78;A*m|EV}b%Wt;grs{hcA8)3t9kht{G6UndnN%w>}k=>eUy1Ob|j4fF<pu$(%Ml`Q{7R@HI6{FmC*;$ft%bK}8IsZlJ@0YOnn1%Vrt?8(FjylwaFe2S0<Fx6Ir5&4B%LdwKJ!FEYW_Eo$!Q$y$AcQp2|6dQ7uP3ex7p-d72wGSb`_=Qox#Lc>D+Tp5i{NnO=&FLJ{wEQG_*Xc5=4h_nxo4!6h3kye{1%(&NDrwqO09mb|qVShHx?ldch0Ixn_t0a{a`%$BBNcmZr^RsM3XT{FO@ywh=q^De5s0U`UjVj^2yXQ)n1;0hXkDxIZL2X^OSNwm^Y#ij9~TfzTFE!1e&kIQOB~v_WGR66@6N|ylTjzSwFp&Z1_#c5Sq@6?wJZ2S1BEqX1vsTDK&4M)ATtCUO!o^aww<~&+KDx4I*d^zG2Odf6p7uc&7ZX5ALG%P-S;rP9GRC`yx<}!^P1J)WC`Y+8yRv9T%b;nFkFSd*)14tlV=TfOW>pK%y6TYele%u2cYX?v!qF7ma5MSNU`Ou_NFY|0q?i6nw%XDn7rpo%6WPX4BqvJ>naEC4(@}j6A?W1s|$I|e&W?-y{+|ckBxoJynMmbzHVsJv)=>vkMX0!d?hZmP=NdQ4W#93nPQ#h!nuD#Qh7ji?*IHWIKtfD+b4Tf8YOPf9vNDdurR7!seKYOOAZs!%k&W#^*w1}=>iY`mqv(?n}}fEF)j3YcH6u{EmlP#kc5vi``1hmkNz9{0Nr3pQzxQNGtJp%*HdBb;-fMaXqWcV)L53%^l+O`y49j)i(Lm4Ql+}M*gH7pSQa7fp7(NR6n&~-NSuiuY(s`{H;qFCltrtsyeT5+5xg0Sd`<RsqJ?>5Fzk0Au~X@ES9$$Y_xz+8+(GJ&n_}nWSeyU`MCiqlT~`>kln>06Zh5%CR`h7U=cr1YD<x`}HiVvT^hDZY2M66S>E^%+;YiPdcwp*hn7C(TNb-VsZ|+8@sF4vg)2V0COIIFrtMIqu7k<V}Hn)VH1O_7Is%KA4K4LiIz*$3FTyKab59;Xdpt=H%e1ifcG0YUj7N!cic;`m^9t<ib`8@Q*mIOcQTrUA8(xnpKci8$YjAb;QMQIIb>;~^5nVJ1#s7Kju#xOj5&TAZst9ChJ*?%A7M87-}aPPk|&qVkuaq>^NksTA5y#QtOGm_{^GfQH$(2TeyzPd7AW563v+5sx9X#ZjL4L%hIs0j>jV?_n+WgZdP7(rUd`=YF&t7cGjy_w<EY<bP4y=t0zGhDRL&lur$T!&l|9RjQ~@Gg)Mi#rHi$lsB6Q(#6(yf=lj__8&_NR=_g$5MBjjs4%;cQ<lI-Qhig9Op#m@e0r_c>(!y4(VL6pLjEoA{5wzN%ds<2UZnaC>Ciq_rpeLG>K4CvlPGEEOU2(qEsyg7f9(<Jdj~>#~^rpb<kK`@D^$HL8B3iI8NxQ9`0I|g|-U7$%(ExMSVaPMxe@Fc96HKXi&zhK?w~*aE%~S1fh=Y`OkcTpRq`-al&*(_I;on))o#6Xe_=h2``)~?j*UEKZ-DBxzjqdOaMi0gs2G@pRT$8tPhvzJ~~n8SZzw6y{pjcS0C%`8wfsN8y0n;w(NkSvj!>`KHrbJDpPv{Y0wzCfo95g$qe<|#w?y5r%lsRz^p-45M5iUVEU##u5YN)gyu?R=*S#qyT55>uSIpbLf8^<p3!Bng#-!?v4`CI&X`J+A`V{95u6XrDwR7J8s5c^tD5@oezJsu*x+b0XB9TB8y+Fe9RuuJSVvL8Ag}$bKFZbmKZg|Rff@p|AZEJ}Ye0RY0WO1u&p1DL-mr(hfV32pK4LP^bpkhFy!a++fvhBrc%NwqPMg8ENWy;AXAN4_fmQN|l@3Zz|HiVu)ZZhq;LDqON%2&^;lt21&*i`qdxFM@;31tOXKWQvX@XRh_wwmq_w<!c96b8BTt8`QyW;p8=?G1P0LXHeIXjYZdY<X6M;p@=G~W320{#036j*b{V#VM<P+6n&g<yBpj#}-&Bx{vJc(C~ZMb&sytS8|K-l)N%{7tbjZC(b#C@#>JXeft_1}(fK=GZ}dNI2?rBTWf`)9~Gq+_Hdv9<U@}Vgm%O)1TssZAX|uC!uja#AV9wkfCX>Qqr12E!%-z0{mERF!*c3R439>g2+hMUMFokAYn_;I<;SWi`mwh{Uexg5(<55`~4VVj8p7m1TgAKeF&W$jr0NfRiqF*;F3%S=o5#_vb!6${r^J<QuAi2BWtM?7Yz^56issC4qiAykh7FMZ@HzEDMd;)1gHKsGt98@7%v3=0Q>;#0NnSJqEoh8$((C$-gA3@$?dwI@43K=7qz<30K&?8Awmf{rThsSH5noC)Izi1Kz*Z<N3^&Qv{Jjt%2CQ4K7{C6qjy#TLdFwn3Qk0|VEHEpd!dx}3AW&2`WD*+1)tJ>b(hk1Hsb|_HY;bVt<7zg+r0iyOJ7=9Z32-dzd0(a+^pR;oDGnNz{eQsmJ>!}AVB)OCIVIhyp{tE&!dA~Ky+}$(Zs^{ds->p?OaA*tyVr)tJO*~t!+qMHYrugP^nayl8P_tvL1BQ+i^<g?E3w3#&1gIvRWQAw<e-d`MgV)M$4sE3P!8t-X(F+L3OeWejMO*I*$gY4iT&pG-|y(OvC`wR7`1TY;06O@dJ9->nITfL`3>asmlZ6WTx!NE;%YUm$Nc$o+6F`>h-y4?PS~WS=ny2w}vEidy|SuWs`FANVlt+u;Mb-j~Evc3Pzn<^q9uxZ{slly+Nfh<X@53$aOUmi6aViJOw@oNDDNXZ?^3GO&_KbSCaqX-L!RDo;~{|b?PQB&27??J-w-#X45uxv@3CSN>lYs%S1Y;&gHrXOdJ@D%xvP&hJ!<*kLN3;Pv7-{JROhbBY_lz=H$Qc?#|tPl2HQexP|3&bs<(h?KfqrLy?n_H~O?k$mp}Gq)K|Sk5oQh=_DkVMWld`Vj~7i-NzSW&Q7Qn22ZDZA>S`$X|<T*VQ&ixqd+ajjAz*nSF1Nk03mB+gvD71NZB-ZC!9io?0FZ%?$eg^yQ|X#UH_TeTwC{3e#@Ur`s{E1d=LNH|C>K&-TwPR{oa$h-PmO7u0AbG=D5TyZ|;4%m$-Jh*><u0tG+4MlGp2nl%U4R>hpHkh4b%=uLa6FJrgs)Mi}&rKFs=ZWeWQsiE9nARTe)~FVDLs*#)LJi>3%+#)>Q!<-SVpeetK^2zfLYWB7F~jPJeof;d+;d~QyqPmKm;x@AyV(hC14w9-E+&xQP2eHX(SgcJ;-O4w)x)FK87h7{TbjGeQezMax`&-(A)?6#$)lybjWZa%crQs~bT^Z$$m@-2NRtvi)9fJy~NIxi~l(Ex<xy(<pXvXX@?o0E|o&T^QyYikD57<qukEaLHn8e@<>R(Z@pl{(nX?u8mGGmQkpi67b+j2sA($uw4>BD)z_V~s>cqFoFdT8v$?t8&osdr8=U4o_FYnu%j1#h2^>cX%9p*JF(af>E7_;AN3`XqCfgCe*dW%;oZZz1Y%PF>9?(TTV(&JW58J(}p8vBFhA7fyf&(0pKMgX8eXiB(`^RfFn|n0U_8(+4qyt&<%$xmeZ`%`X)^P6akYk02CM$2}RO?G!{ytIE@oOrnG8@R55sK-MTO!JG_Yj7pLUK7<~4-qI`CFx0l>8WNbG)5LjVj6`t<HXwKr~erQZ(ewFUOHXu{?%7#lsiPrlx3<Ss!E|Y^7OMEd|G1#{#$XlyMQvX9kX<5hWV|=1$O|RyLI<bBwQlA7T)hF@=#p-naoU%en9KJA5LNW#8$3!gt;7i567)LHOWCmJ}sS#{vF`saVEM8NU`AGH<MUBO%tFI!;p#wZfS&1NgiZ*awqPMxx9CV<A5SH7p2mKSp!)clfFMNB&hDbr9IlXnk;3?S~*om9|{JT3d%r<|nA!<Yb)rYS8pU?u8hiB;mC2c9ef$<hr;9AMJjp5Ioh$Fe+Pv`)sDGL4BXa;yuux_&cf5zd>CF#C2WpQ|cIw{TzDd+4Ch^jpeEgyK|q6IAVmqWC^XKIdr7*)lw4p(nPL+uovaV(_zZOn-1d){5&^Fj^N1&L1)Qyo|S5lK#m)$0H0xq*e;R?gyvOyV$}g<jql`Rg+eJdu!nw@g8up9S^zvgiikw13!j7eHG)#-}tsqMK238*#`Xu#>Y9r^w@A1^^q~tzK2nvwyxW*W!>ZdEqYdk7~f3tY&EWjcZNa7rW3{4TLJDSHEaFqMetwUW!)G5n#DKl9o^HZaw@Upzxf_?A!{{6Nyh=78hGz_Omgw%G2)Xq#DHv$CX7K6V3mN3z6_J!EYV1wAUDgYw5;cnH%8Ob)=T{AstLXQC|y+aOu=OAc46iE%FxwT7<QF>?#jV=LzJuv@AT1#o|0q*qW97hzO{0kaVW%<lN3_(r<X9Kgdlo__d4ifDFO=+ByQ*W~gzS34!zh)TV)}^ca+d2uGc+K@PNT$k<va^}TO+tRd8=tF>h_a3q>If}t4I5?lXei0V#qA#6_&fCqD?to4Mwr4Wbenk#m<xg}g&qg5lTTmaUq97FZ}cD55kI#2E;u$=FlnXC*e_fml^Jx@fmCPvqwd6j(TaW11)8ZNUJD4wxz&{9>r2B^Z^i#f02IlnoK)o<&DRg6NGayUmJ1FMP9S_Mc%rgsmer7G==w><BjPOs0VN{D)|bp5mr|2V*>qAWs^Pgt1nj6r3~nAGb!N(6~Wexza^894#xEz5r_rc}-nNa0iz6Es{#<-JN$MczTB!4}2mZNs)$UmvNj;6<ILV^^rZ_42{+wgAC91E9ymm<8OOxE5;AQE!zOXKk1`GO1Sz7*h47O&D9RJPgiQ*bMR0o1gqD;!X6sIz6Bry<b=jBi$vVB{a~Z?H0AT7UQIl3^1rUC*f9*&aZWH+)INik6SD)(eI$qlp$_-0kuji!j<iffea?}h3`i37DMmAPzuoHoKYOU^fSV`UDxX)gOn2bK&xT_%0@vkVl)rlu>9fhjT?5U14G95jiFC5P=Ac=bk!dN-a{R&f_PPbbaR)h+-=$ad8{9M_WbhHX)$^-N&{aI{J)yU+$l2hcUH_Q7HCbR&$ljxQ1z<ccUrZ7TI7U?k9&KA@c5jCcf`=91BmTzCFJv2i;bmPR)=r5d2&nP1)AN@EeWYo31+PCBZxo+@6+Db79Ab4W~ssqNlGVgQe{oH*VSfwI`!jt&*ve9O&wYLK^6TOU?O~=?Q5-ocEbXzaKVZ$%iC>W#%V}};PgO?Ur7#R9vM3%MB<nk+|#d1YBs1DyVKC>lpui2Hemy}j?6QU(kq=AJ3J|vfM~s9)C)SmXA1%GMsOOJg~}O?@HM8%Xg&HveN7KUH>cSC%wD0i$y<2_mppa2O>ogo{y_PLgX#+#ay&&KszNlauG!lVK`G@@>Za)<mLO5JRp-KG$Op9<n=E+Y^LW)h|FkzdbYjI6YadhtH8J|_$iKDKu@GjNSYybH^$@sG7Jf5nM1m|idgXwmMEO#H9I_)(e?U*poqk4_DWCP;-ZQF2bSGZv?2x9G5tc_8sYw7;hAIE#A!Ku~VS-C;OSPUfQ43+>ea4yg;wQ>*Ah5?%rG8{M!*V50TRFHs-}rors7z}nn!v%O4(d>;(P>)bqOhA-u~9PtQNfprd<Ji)z|hI1s7<%C)5F$^j*$Qqb8O#%()l9;^-VQTN5HG>Xwwfa+V=DHAH=`Yg!Y#ow_CNLaGR=bs+Y&+JA!Vv+T782b8pRru8tSdZegS@PK7Ahxds$gJJ_v>K$`>6ar2hpIMDoho2y;u{*|hop${~N$KfSGj)z=r(ZghXDu&x3X8w1ECdZy}8ym0ax$&K)eZz!<?Hv$c-kF_LHqnT4vj5X$*h|QHhznCWKxTT;1qxHwFfJJ)BK9!pfzFA7!!q#z_dYbowb0o1lT07lWtY;R8XX`1k(Jc7e=UYd-{V7=?S&Dwj3BGU>fI{Qr)*+<<<68XS+@O;^YlT=w)Aq7J2#0t&h;ccS$*g!?tDolMsSGhYO2LGslUKu4OGz~K89qL7c|a+OBOX`<JR9=5Oobg&crUTz+PgIM4}uKyfJHNqr-BFJ?wh|-5?xo%m(JT-PYWKA-s_GNv2ScrDS)*#D12N9<C<M;Y-{gyQHGlr^ZK0OfYXLV=>r1ET&PC*{#6j)3k(5k=w;OKl!A7g=v^@hnOF`&~%QN)DHizg(WbF8E`vW9~N|}Fklc@DJYey<3Lxz4&gX_MXnB*A$et6=U)hhXX*gUQ*~W#YhsyTX(U*;VW&W*@4$LIBVGpQ!?uXXCS(u6g6{&Kk}%cw4BDT9HqE@YU7$=<fkGW0B}H;O@RH)U%9Hibzv}zm<iWcGx$!Pl6D(tal@77P1RSC2^JYtW{@IeQ<QKSJ6j!8D!nt*-vGLH+=nzuV98Fs}L2K8-6Z}HGaCY?}AX!_ZFRCwHl!O+E_!v*Do&kM<ic?_z)5TXlz|`nuz4on^axtKJ%eT<5GVH`KPaok75#tYj2qYE2h(LDo9Ch9`v@HGwa3RC<p3jrO7dXc!fi5D&=JTehvsmxKeT?j(UvLu^d^TCRapd^m23!^PQA#I9pzMz0xx>)D$XZN>_X(Ec<#=`dB{H#rCy{ss&~PsdKvKy%N}A;0oqOzT3Zq9z?6@$=cWu&h=$gmmDSeR%p}peX=0}1G>+0)&9j+^Z(!u4%QbA;fi^$<&sx@)G)B{jLl_;!V(k7uJF}FWtnsvgh6`Mg;#5I@9VRbd30Opt<n4@?|Tu==|gG81}VYe@0wzE;xHv<5cDUFocP*G1k9vW*KR~*mxMhkPj7LBKqRk_zNSLs?vC8}{AHF=gOZ^Gn|8_`);@arigx_hqMN4B`dsI4&M#6zv*0x*(UOVSq(w8=1%0A$Izb}kyy`Bf6d)@G|bZHvrxe+rQxohW|ng?lX9x9gLMCr|rghY3x<=pJGp1sHLXUSLW`@@}%aid_(Fau`AbTpT;d`5#5(fevcTaIlFMo_&;tb+mhb(~N<zz4PjR)_%P$(r04RX6~Ux7a!Rmt;Qhq0wZoMJ(ecbL-gj?s}2SYTG&?y<KJu2-tZ8eoB<_{<x{p7W5f<FX3I+zaD{{HsRIm#=?eAAZEQ<&haFTM1%(2+$K(%|HA165hq!5gYy3c?`+P~g1C8w7M>7R+2@!&w^k#+PoLb|Y{!*s~Ab|_BACq3pl5(P}y<{)Ge0()R?A@m=617#;ri{)fn#w>rmQ1e<%8)ZRdd*cZEPJ!WnYIn!b~$)+bwQg{Y?jX-NH3+&@=eF!k1&GuI9g08qn<~p*RI`XL^VgSW3^E43KGJyYZ`xtaaBig{<;O+Zo}7}MW~_~!{pp;HmC9{N*D`aZh(Sp5))%SFQ5mD+5_T7dd#UuglyyP$#2Ve#&`X>;l%-VUF+;oBSke_{Ue=znd1P|$FP_8<Y`^R8eP5?6+1Z3cfGZQ99!+ap7J5U$FC#>6G99lt2-&3ak<Tos8vM{?_$tYJ!ScI(p#<BIK_)5a*m7xDFuHQDWPzYyM|%>@K^DxNoG%t4^NsJBn>NKJpdAFs*$5#rNU;nl8W(lS_}+_corGht0XN7(!ppOQtcIvr#{v96@Qdd-ERhB!LxDxU!~~Xk0;0|Il?xb3&C@4qI?Ri*B%>0(f2qDK-^wOPaf4pz+E%^)j#JK;cW<yF-4_CY)ylJzYbPtl{O$JQkBjk&bF-SCCUN~>qN9D7D*vM)09QfvXV~=9^NlXRm&KGF#++nvcbNF#Gx75`103I^trGJL4(XNdbI%ELTBY?tU6el=4yBuSH23eJ-~x<cvK4r!?_Uz*ZvqI0`mIOxZ2id@)H#G9*)s5(e(re^4P}2xp(-9g8FE5&K|h9ppQuH5kd@P<hC}Wlu?~14A&d}D#kt}2n>g0-%@I{9N-Q@x(zTp9BhYO18az2i;cR1^Da<^(u3(ze$RM^E4Hy<ucj&)==m)S^Ln`t))_?xci|e>K>%+7!lVKXRG4a6R_1-|HcS6ov~=?^(oz8SLPU{5@|AK(Jk!v0`mtJua*U*a1ATIOUsI4o!Iq@FQXu@ic@`}AE$9h9Vegva$ubiMUipl7J7KPHLZ-$+`Awcn1`ttUqj+g-a3C-&x4V-)VMs5?0pS|gAv8R_`@dopx;TO%l+sI)yf)E|Q>~Ozl-{(M>+7U&p0naT2L5y4E3rn2#Sh^)?vJl`c(Q~S3sH0{N@+@8cv`t}&9R7U`g!pXV{(X3|6#|%f5oZy&9-6C7aduJUlUsadJId(_~<H&socUOX4*k&g?+@rD48r4H7vSYsM3@Q(@p{MDR!_7#VSm#-vVIqywO^2NK00jS|>8F{OeZqx~&Lrxg$viC1NSa(9OMAX@G(JW0>7G#R(4(ocr=k>K%C!^o;+TXXGMRtp2>dfGL{~CMK~qL~zX)6Xg=38Jmw1IYGo0=Md^4Nr`VHQAVaoFJtE-E@a*tm2aW{e*5NJ4zM^MXFq&@h@AQ$anWF24&bT-NDO>FTA|<*{&=EJ)MV1gp{-W***O<_83C6k{$bWhJm<~mENouheWMZaO#23{{H4rNPCf;(aoHJCE<PnzJ#-!Ru$a(A4tqv*<kD1xsZYyH6U7n89%{;<R7OZba`5m><}NakS-vBdm$S335LrGCd5+qB^vE>0lW(T4ZTEi~IH~%2#-9G~5Tc;A)dPN21$x#Pi<tBFA|%9Wb2Ru1qy0$63rNv;!0Jyfy-!JG&^M8Ls+Q@~znVwhv2&&-U0Q{vCre?LBnR1;NZn8gOr)cfbNTo)Ar1a_&*qU_b}oYDaY0(d2rPwyd7Ska4aG&bKJ>kH#qL104o3^B#MI7*>XT`^Q~MK+eoXOAK1&vFVehvVz>u_pzHD9XjX-^bj)-X);*id58!JUMf!zTy)VLzZoN(&u&6^|m6LS}B^9T0v;Y<nWsYOOc(B>I-{t~=IRrz@cIxPfsabW_r$@sS^iqs=E?2b?X=x9|37$jOYS!!m3F@zl53#odoq<Nw%HxUCIn8+dOm}9lko<&NuuJu+`F~Ly}E>QTI0QH@e0Un>#tdDM;I#9NbCH|Wo820wgR3TymryT2oY;i4E2Vt-3;_O3xqvVLJ<UCe#yHt@J5g-^-aH^%R^L8&%bOH+S1wd<$Pt}82*^mCk_V>`9a9dbXgr*}Asmb`Oh@|^3;|X$P73h4nuI3+Dtg~TJ;ziYg@J`?bY>$Tm_z}9W$)94MU-d!k3F8w#&HfV^qYQ^{dfg{7YP<6(pE`rrzdqDNT`Eg$4{3%mh=;-W%c<0zi708;y<fb<ID*O*m`#`x4R%lY^sA^|72r&zRT>;-4_xT5#%2Ieo(oW{ve-2b(59JtriUc2Ac>n4<qdNKW1L{)H<o3rfnZHk2Zv(0n065t_1V)pxgMn{aJ)<3=Rxk@vtieP7nuzinKPxUxgN5ZdYrkIINH>kfo@BI{tjEd2qQZ?+$t?%%gbe9%2GWF6>>9aO;Z#thz7w78OcUF3a}4ejDRSu`3b|{S(kgF13t@i=lFk(<t)U8)!q{9X8y}1+`WqjtKEO*{`RO+>z3xii<;_(lV;;&#MraArWb66lZakXok$Jpuc7vt{F(I{p5tRNCUw#ag)ey;<L_>MfT`nJ4BB!>VlgMPogDCNf?38=N@KD7!Um=A0sSEpX^uL}IhO*S{89|w6-ltp2#3_Ua65zEb%-fnkC#z!Xl@-7Z4OI+L9WD8wBVRFIAeq4j(&-wv0c+g%fw+X&`<w*E<8$GJ*L|QD!jvyqvm8BZD14@pP;|d!DysxUZQ)-9YSkjhm-g+Mr`Tt`pIxtr=@P*2&=j7uP5Y2)-#MZgfU7kmAGHY3RM>q$W@>zmTQsQWRFNoX+NUG*d3~dy(!ffTG#dvLEz8=c14>gb`AtG32zvn73od%UHkVQ-dS50{b{&41d~W+d6;P*r>Z-VY#ds4$eqALPRo+D)34%haGzJ=R2wP^x1u#UJ<28as0pNct}KtYTOeAj?GbPde7awFz#pBcpdtIlW_g7;v3LjCA$X`n8-y7@<0lRpK0F{28_7<%myi(0Me6%bCA(bNFhDjx0dcy4g9w|55?p#X#M<j`S+uwxH(c?ID~egdOaS~HlCfgJ5V^v;7G1*Vuj21}(lO@05NjI?Q(rdd5B_mJP8h9ei#7<4+^;c&do(#)I4rnYVWV}lQL{3g+sR5+)d#;c50=e$(<yZ7*HHtYIYDsdwzMExPzt?(hx>O*HNx{40*iUI^e@)rBsbY0(Q^C(M+aR4q)WFK@I--xB@+Kea@<wQ!^s2;U^RbaG^L?TImi^yH!YpnC)n@x+*J5}KC})Rwww+oOOi`4Lw9uyzQ`=;7GO5OwVtN6D;MVN!g800Bv)*)a#{iby+ep!l&&Pf0(@OpWNqQx8q&*I`N71PvGB<bvB{S{PAs&FSXQn$8SvAST3i}(^&>~P3cu@K70NaHBJk_+gw~^xA+x+q;6?OMi;v6`n0_2tb4VBzw`42@!~{hWurAND$A3|ya4JBRrVJ<H11*85(|K580XkUzR)SC_aZ<eOL(Nrf@GKi}@+z1UAn%;x$f(lt6%q+_#!eKNT1RU66|oXVdg^PdPT`qj(?X~SaotnS&w)mmc6*m-!vM9`9~8_oqtnZ=(pY(_jJ1G6_(_6X%f+aQQMW{ICX75a%y_?SnbD8r$hcuX<&3KYp9zV=zS%(l#!gn|+ze7lI?7v($6Qcdqp#$s=aA_pvcO^$$G}-$3%O!yp||?rERpjL9=wFalLfREPHKcWvts9HKxte^^vfI=p59iMfY&)xzlPWm*8<L$tF>TTBwP5QsBw%m;P{6AVH^)GFml3ybD!FpV{lQc3(T)J`J)CBM0O;21S@9{yGij_9`;F33C3#+5E6Xl`5rwM^QNL`ZFQ%q3i_@WWCY3!PyolxOVXl^7Bh1aN{_TePsO83yBGI7Ks(`FTWzMN(*$zJFYjWnfc!+6#(_)3UlL4>ok!vVH3&}=V4nd_C3ES;EE;hk$%)<vr$^G`&mrnl#J$Q0MSh<_kgLa#5}BFmOg6%J{xZbv*6SPf?6qy>NY7D=L&61_90Sf$xb2-Wye9mc@#NV-UxgL<V(`q*Sq!|8Cx|1Xl`9D%0(eFJsyh>A66#LmDtNq&G;cEe1o{dr4-Ij3S^5%<6fs%kM}RLSg(iXw6?rJK6W6h|%vB?dq-fXL)bK-ctimzCbV)=4NaCbtQzf^Ck)wAn93w<H%%IhYFn#1aqI2nHYp6%(NnFWCnAtXqt*l^*bZN^lS9Exq&+^dAf}JF-uJi3lWV3RJ5wfifNls{AYV1&@kdLL<9Ti+!0<48#yhpLO#Y>NS)8y%vg|<QM4Z^uOfzB;biUUX<wLrJf>wfX9WT_8uEtQOg`sSQp@4o~?Y%b=j$8csOlmG~4+@Y9#NyOjuD9u<&$bEN76aCk!qi!U@&W+q{vhHPy9;qVhcsfy%#fS4@x9=RcDYoc{Kr<7T<F~0w5mmP_tdN2Uv2Tvjw<w3O9VATY$4pKRa$AXC{$gF7FDu~1%p$z>ljMhOJ)|a+g*LuWfcI_F4DbISRq%uEfKk>^Db(m&*kWy3l-7RRt@}TT)o1pMuKgvXM{N)!y-TI><bCf!3?p8IT~}_2H2f=fQP!~%&LXgOQ9+Ud(ek}<WKq9QiHXCR3?GRwLU-3Qe#-jK=N(lZgvxJ#f}DR$%r!b*V=`tqv*#9~^hsdAau-~XpS2cnnUb%c$7q$)%~no3J10h0sXIaBV8S_H(Pu5SE3cB0Ld+oQwd|TERmyY4I)J^*Wc&-(uD6Rd<9O7Zw(c|?MYo^puW_w(Lbj$ql^DO>;VUi#$BD7oyu&+Duwdlr7S`;zbrKPI6+tW72)Z1RM8rUM2$BM_Y2@I_pvp;LW3ii*L99}J*TjFjk1~I1_Aqnx&=vuo1Ar0shVp10gPud;R*7dmWRWhhJDDk`F6m_h{wfpBIlvr~zyl%&-^a6;B;8O<`l~^fWD(3f_*S;{{tgF8Nj1u5+OWmVLrM`$w)ie1DRlPm7%gQQQU5D?3A(UVCH)1;erp^xA!!omQ%!Ckqcmi6(HKGARL5_BO0ntS4ouiSyS>6aB1!ao7-G8;k_1WjaRg$9m2qPa_rqu`!aMSA%uZ`PH+5aQ&?fgs2Gh@C)g{Dq6bx+9gE78A#FKhNb|XOf2G)5jq?c|G-{7_WK~GC0lr0ONLz2!35t=xy&&Ubfe&~cJ``@KTSg7-`RAUw1Za>08S7(qR)=|Z1R(_UxdpnD*Nt>?TdOKXV=X*vF^JaO`yLEB+H6?;yi_>@yoZOP$Ih5}O;s&Ygyq%~8J)h2i-V-N`#{OnGw{lK;IEk~*krccoNKtjS8Mf_WNxL&ESNI(Pi3T^@D)jfJTDyTH)lTXRe^;B=EYP#cgWP{x9xThgN#!oWHgXZoF!<^6px$tnqY8~vFb@rLQ9`m9Q+zT?rhwrlxneLW1^%8^zws$gb^d3Uc>m4JUNTWMoh<*r>^PMcBh391nvg~g!HudUB-Pd>>WrV0qWF?2gus4UlFp$6PBjp~<RS7W2Y`p(?aB5MbL0G%p8qTl1f~Q%)b|#ijcshK-_Kjt)FigBQ%|ua`Yrsu@CYHVM~xRD+vKE{O9qhHWz7xr#vYXY7K^h#ZdjjJ2`BX=Lf}Gh$j4b;@`mM(n+#)IB$u=`p$w)K^^(rS*;O<I=Fw6D>EbXw0<6)Fy|E5om4?~1H+r8)MF6PaGf&-t&7kDaT_PQp5@`bkrEhdarv3EKZU^j~ZAy@FADoUb3u%CQ+dx`3FE-ap7t!jZD6*Be@a-RcP%oB2G|uQOlzvTmg_4IgS*RA#&-6UU(w&-eVV~YHl<7&%p|@^teTEEgPq>@|MTL6$o7;2%=>!~V_u&Vil^F96zZ*kHym+z|M%O<QEkZObn4&r!k<|KVU|v+on~iS1^URV>>eKWh{&1zbI^d<;9Al-e7z;e<WY?);FO3e5p194j$eeuW+mrt{&-5?<+)^8c{RKmk%|-y=4B`?t(+H~)Ld*?Y%!X4(qd7f=WB%`e_gC)yH<PJ}rWgz%Xu*4D7Z!ZCg+E3*D59bQWSM&!bYe%Q4NHCZP<VN;=rzcip(A&EuPKZv=GT;_*m+=6S}E)oUXX*lK^7%J(V#Hd-zk-5P7%<IhM?2DF1`G(q_x_)f#m^CfTPo3hWEz?(IBN$okDhazdBdBW{1(QV<dus7gtQRK*g2*t<5eH`QLFuv}z=PNCQ&g1Rq!8%Uk!d^%TjRUXS;AAW$;DPte&lf)?e-*QX?j<nPcow<D%n!{{<37O-t>-{5)F*)WxhaV>c+{y|f<+@u|9|LTL!f-2D{yN!T$=zMx6+I>3vgkUVnYBoTLzB<tT+@|$VHo{<dHE;?ZpW(k!3}7cjn|G>}BCxnH4`2jOUh8Wyw(<%i={-h8Kw+f)npi$`M!SOj<6UGhJvirb)gwXTv!~h}?M+ov#iA*kZOJU2M!9oL1ReLXON53_!anTe>$zPb8SP=FR+5M3{RLuo_INr4r>?%wlae$DDe|CdaEDK@Pij_z>&y0gpML^!9ibE)|Eibn_y$1AI&={QP%!%f($E(;R)Tc4;eW<Ag-o%(+17Edyq()*EjQA`c)~_sZent;!QU9(F$_2M^{zw|LM;~|nd&cU)=q99ixEo}bbgo|yQ!5FA$x<S#6xF+=U-^W8z>|~e#V0l>X9Zzd3L0}&UYDzmo*R@=THOe+^A0{+~AY^bt*qZK<f?nSc<62n4J#}xC}BSRC6FD9}lIzK__&PgUi3@n42cq3=@)HA(0iDU%b9~7Wooc!KrQWpZ%d_Uz#Sj!=R9i=SV9wO2VC>O$xs=4XC+^9j4eW7^GVmX_JzMNQ5+dv);-tbt}D<49k=zBNH6jeTX;Wey$ed=aHBQ4>gp#BzhU$NB-xo6?>_+J5lOA%`kH|B9g&3LXLX}iJtgy*6bf6>obuNv6q(PE|?%ktRUUZ%w~soatI!pVjWb+)WPda?VJlDPbwW@{B>`>5UE=I@bcAdCw(F7O>le@&~_)ma?5_q)(q{PTPG=Nwr7HXPMH-3P<OfPGt0t2Jii>|F{y)W$F#CDGnR=C9eFf+%}u7y{ECrY{KfHEEVj4F%a9{U7xmIIMwAX1+U{5M_4S&Z*%=M4bzV5Fa<I+*CBDYX^MFJGf|e{4bw|y*?Ww1McvQd1?wX-fu=0d;(_Uw_5FNH5-%+Y&XmQ%YPF-?R!ZylB6Q4iP7dmb%m+Le*1!6J|LlT|uc0rvjs9h6lNSE2l0qgrlol-|U)vE`=lz&H~sGxAhQI+I(k!Rg?WD56Td1GTJS-Q)A+}h)X2U^RpH_my#M1y1nC`_>^d>3QH$a+`81Rwd!E~#<DhZt7PzKJJJG0KURH5E)YIK%_s{%|7!wpGS)t7e5jM$GOcewQq$1kbNGHBz}tN%X6=&lVI(kcIPFces%#;P?(OJQ{zMnNNn)(6bz7qP)ZgUAX{1Z;-usdH_7AO%%$D+_d??y25N43JB;xP-1>-q5JfL0#qh-J~NL0{*ZVC0#Bc=5Nc?#fd5}pWUX*PG*gg(6Yw~W=qhUueW(gey^-K4Mj&}neK>?frWCrFAy5aqOrXlgZoFI-T|kGknkZM*Sk913l%J+AQf<}V*>ZgH*l^O{O{%@nM(L@9=J00gIYq8>n1$1lq6J>gu?AJS7lcvh`V$A)^csyrn<lqrECupJhJtb<-X?kp0nXk1#Cc3AiB^ZSV0fHLEIv}Nr|f=i5;l`I14#oT4KHztX(@-IiQso-Rpj6lxf44!LeV&?+M#5TW0FH1y2`;Bk+6yPW4<gcQE4stbm_7bJ2D%pA-8^_JQ14+RvmkRPj%>&znpzFp-%l<bXiEiGa-_`3?2NK-(}6}hD#F%Kf&MrGPIoD8u(_XaisSgd?xJZgWBY0qU2a%$?K0vhBp%iT{NP0F9Me%IsGG1eVi%#Xo;XvGQ#fyjXB5=z?5YqmvC3C`Z<U$qF^?(7=wO+vJ?}TvERi)(<BxNLY68F**k#d=1vQ!;W3P)0otO|6BF~xlH8%|ttm48?>O<K75BIGftryCCigzu5EyY#Zuk<ir+lvq3x-UjG0RxnKwTE=&B8G;Fi)EX5`#~wKFnC9DAcy{49rXIM|3XmhL&?Pg*w{PKm{Y5>(Vx@nG6hSNBphcfRhI=?yY%%{n#;sV|CFJWICD3qI1BLFTfJWOLB5Nlxd+e0rj?==uqn%z#(b3JA3Gm{irx=SnjlPm&}EOCNWp$S6(Eo#V4sp{65*m5ArrSQ@4j|kyOTzp|ZPe11ureCUr9#aujAu_B3@h8Ms$(SCJ~pUh|T1T#~uik^+4D`b8Q(=Drx@!8U4FShN952L#sRcPkR7fEmV5&3#u^3j|D!Ri^Tv(8G37x)Y6kQynMSN^OJ)dqq{$Ih)RAnY00gM;-yCdOauFkwfgLF+i)`%vw^JAD$_MqU)H1HPknro@b=|a`*s7RIJKajL3_SD8n&-(hh=bWv`OAx=&XiP<>9J6dh6GKZkxYPyxH@$%(Gd==kjG^dja<mN}{SpbWnlO4YZxW{1QwHSVt6X}2Q5CAU<7Ca1z*BYY7ot4)xn`yM%FOX2PvvJQb`vu)0jQ#$M<@W;ggqH_UV0(T(6$<vRiLwg(L<8x~a$vr`pTRkV_zGEcZU>Uxs2be1UoeCO}!33lUwr-rX*O+s5ljW_`Rh_7*dXGUhz@fAuFs{fSEA`nd^Hnh12=ww3viLWgGbz{ngli#8_Nt^cyoM|w2#w|Y8+ehCfw43&pl+9-PskQyt;&oMxqEdHIwne_-Q|Kv$_OohbYPZXz_${Im3(BYhTwZ;z)aVZpPm-9mX0-Xs3TD3D}2i%Wuh&qN&qD-X}6^8=2XXk(&9zP%fFie4;!|+jJB0PjWhFv_&6EiIRb?^1j_nrfWWYVyOZpZe9T$~l{#zF&_G#<-AzVmJRJRkjoq=K1bJ5rVrH3P@?EKzbCo#lZ6SNe2A%f@dHqFIya;Nc@aZXq6G+7RH9HV~SuU=CG}jQHAx)UrYAgwBIS1mJQpBr4qw#(Q{R85u@0mm#o<z+_Rxu66>&?$+<k)2|Vd2flye9l_%b}HnFV*urOl<{Jt6n6J+ymzBAVfyNpOuffKpERpJP&4qcz803BtyyetSE<pM&eHNTCZ59DTBU<CwUMyWuN89pv&`w%xLP`7>$KjhtoXceG9dm_JLTQe6Jeu!coj@?O>ckT|d*AzaynNe6U-U!IVfHyI)Q^M69+6I5<lpl6Rm*t_6Re1mEMRkdjuGys*vDNI+)>h5Q%6M0W6p>iqyTw!6OZ=B<!A+i;&+>E$&0R#HrK4)PVN*e5<V`~&U*owOqT3q&^BA#TJBq=61ZUm~pd5X@=Y0!!X`(do<2{Bn-&7z*=1tYFbE3K@7i+fm%&;5p)PYQ)bkcUv;)sLLO(>b=D!KwUScXt#ZiSl>a$#Vu1HxC+feG7P@GCmm?}K|RB*D^;`DaUO-ZB(=;z%r~kQZ@kA~C?0JJK|P$k0J0T9H09I5;rMHSW>OF|ejD+)k{UB~4<uv+J4<U6PQxI=5sVgOBs15J3(t&7%avMIz;=3&%#O8PY@#_q+P9y0JR_yaD3K5@FD#y9Xa9a0OGj}!=%ZkE8po>nnX+Ks=+D&MF%&gI2%^;LsN+_>aChm*mEt6wo!n=eII3<JTNkn6Lv*y+L{Vy$;zX>e0l04T6^HvuDFZe^m8WiuHsm4ADV;Twlr2_WLNsK&>x%a0{{Qul3D>Vy!45CQ$yj}#a)JB>>Au0*@~@&9Saa_JnqL<z<G^uBydJJMX3b$ZX{8Lu(05C(wl3%{pO%!<eGm<mLCK_Y$z4+DS@zK<D2oGR;0MYeC?XN4O!MU+&GV9dPAuiqb6b1Pe}nEWtFx4Q?-uh+K(?Jp1mIXRE@gBwdr8!7W7hH5a$P=qfW%`VqY8~+NlideYhmUJ68KAS#|Z({PV4iYM-`II$UNW)cneN~kbRycsE)e#I`4_`-jmw&X+X59jh`+`CyU?ix9E&;Fu{Ewqj9Rr_5V<tg%WT{;=FC~BJLdE_b%vOC+7B9R<g-vA_-)!y3njb7VyVnT06>2v?&f7as}--2A~u9Ld;7`r!f6*mXK{*40tJ*$t6#AI-}Z5`)~4NSgo~9u^jqJNL5kHIkx8Yi50bhVMB{Er7dS`{scXCQNZo&x;$1bsNIl7wt*4}GPnr@QCn3q4Ahw|Z+Y$MxcmPXqzRDe&iF9?mllX$#f_Ro$v_iQZ{&%(L1sWD8?zv4Jc_YSg82}IjW_pz;I@bld_v$3h$Y8yF{SVPwp{RIfZr{1n)juU^Etm3E6oD0F}esuOBH!w)^Swa=renw8Bz|)Rdf;9avx&&QtxP2Yz=ij4H}<S0|{e;G<LSISBR+*U@TOA7^tcE`qeQbif$L;sgfZ2yACS7%px{EWqsDS)<i>(7_9g1htkp{%pC~UET}`R{ws&x(d4&h|6mrnPY3-rm~jIEx8z77y{@*adUF$?<U`YmRLGUs9t#lj%<+m^oh*^!@n=kaLj{={vIS2-2*2ZEgCakq!{~<Svqfj?d2Ug|Qko0|>4|F9bN1<YG;1Usp=8pZ?AawK-np%n9l&m5tcgeH^&vg+u;|O^sd;RLB+|g6mr6s;lg9cKUl0Z|9A^d8oj$pO0mk{A0BZ7d`spSHW^WyH{J8)=N1qJ(h37oI_!;(-2yN5-Kmv4_0^NCq3OtDtL%S-lhFQqH#v7UcBk;LsgevtAtigpIKku*ss5?a=$n}E%Pw0swXGi&&;PFov3*u)}N9))QN=P^(8~V^3)T~J9+!J_?5|Rkn1a+upnoK%MfUj27i_iKb%4*}!r^*hXd2+h&+m?#lJ4lvhI^f?9OqBR(I7k}--o6C0DH6JeR2?X{toUL>?!J_IP4)nPil8)ck5eMVS>Y5~g>kT-1WM=79gJY0jC9800(IHYfbNj<`(1TnrY(^waQ(aA1njF5{h!!ikJUqE-dJrP{fS$n8jwKsD4sZCrqgQK)Uu3mAw-2HHr3|y853;;<n(;i-pwsRo>^M}2{%^(CUFEb{3uapd?@ix=_zfo$<1MFRvLvSJ*5#nu8?t6#gHoWA7|gm*pDhA*%uSv-}Toc%CMfm6kUD5;}ggQRJ?!^z$D5N(<T74Mo7`1Agn=LIjLUml4I!em#!kf`^8Z_#{bT0ffA-ldJEgZmHS@@iOOIZ-+#axquI&06-SHbzUJM3M@8wfzmj3qo(WGMBCj(J^<&exZRJ~2w2O`q_$uYx``~F^;>VEoeg|sl6V*(}LVwDTUL?FVKf^bzuD@o&@U1JU?2kCOUuJMnf71qcO4lPv3z6)@)4n6|72Y#2Whwr&)Y>%%C0#1^QQ8nW3t8=xum}x5pCzL8I@GoNmYtRg91}KA=EyTa4F|tJ=0Sqg$1iIBF#Pv9y!ADtHUVOQf|f<r#wP`#YDS%Vh4SOan6pgq&_ypR_T`y#NZ#<6!-xChY_qJy?L^L{KjvkVW|YS}GW(yjs71<pEEKQS?s^`*H4Q%;eN7I>c(5K3FV~bB16N9Z@ug#zLVT6+g*G(43}KBgs<C+aI%46(mDGipzcm5`^GxmFV8FUQwjv=9f<w}RA#-rFRY7q5vwTcG-~}{<Eoj@GFfTr{z<xcRIRTrvxOs##0?mv>z9%Tuu<O<kXe6*m5uQw+)Oql&Ys;1yLK&Rd0P(Dx;Kd@SJ?PUIICBetaSWI6?v3u1e+&pGTso~ijK`Y&6>s>W-_+5V3X{){QV6<o=;*{$8Ymp%Rxye%BcEvZ(~ZSmq+G{_0HA9wK@hVdYMA|4>XepjyG%B<0fmi)EAHt_n<0CHl_l~6A9Tw#-GxDK0AB&%<jyEn7QJQJWnCb#*~>&?poGz^fUG60P;k}QFUKt&z>ha)E|Z?%%TY&%QoUglt)kwmxN2wiF!wNhb=GW1IkWram@NCqN*4@-#T9j^A4W@pmV+yaS#P-8Y;H8$%x=>(`Y00^1&XjsN?dseIiT?K6bX4O+IWd4Dz}(ajz6B((6S&K*{dY=L2b&@tJi|<BfjxAc4e{H(c~h!l|Mm#3X}LFZigbIQ($^W%Z9M1jet2>mXAe?v@B3GT?jhHhRrv$kR{B_KdxUXZ#r9efcQJJTR;Su_yBKs5dXtdkpyjkv6}}`@!~RYjhV}7)J)&udSN&-*g0jj#CB4?3R#8_R^dnaj?vi4`Mx}sxy>J?taaXufS9$}35RqguT$40$Ab&~iJ0d7@w=-<RN_4807qUIrbu3_R5l%^YcmWGTTolC_RVEbI8`C8OfC;$A?aDQe-h+AFM)7c1BN+KmQ#lVdxOee2#oZCc(i?>%OS7&#?(Rrc$dZ5c_MzWV)bBg6=%pN!iql2SUx;HKs(R5K_(+Nxw6+$FLskdXNOpQotu%9W*YE-tWp~U(=)tf!mh<d_<D=1p&({ppq0onipn!&=wKqTm{)xvrvn6nExxbFrtRs?6!;{Vcr?|6f{YFDNVXa+MN{*-sy~Lac6d)Z;Tx>~r<-31DV$4sRY4G#p+i`}`WsPUEFqIw%uf(=LScq>ZEn^%c~38I?h10Rr%UVb86?oO-S|n2zb7uS%C5I!uf$&Ptr-Be?F1v@dHYnci8&4H<cqA7(DbiFI23?AlnuUn;ortT9PoKKkyC<c>qS5}hnal<Mid0`t7|w{XlRz2L!ouBC!WRnc<-naA-}&rM6deF!ah)<*4L{8?$P*|%@G|9GxzyV{Xz#lARt_sOl{y$^%CNYwZU~TygId7dm+M{%1l|KJmVbtZ1~pj7wdsXI^m!=Dy6B0$OQ#P$=ru&Z%JU)v9F)n4&OCQ1h=ezzP=CnYAQuoMI9r~405e@VVF8-I!HH`#qfiinO~{r;EhPKuQK2UbfEtSITmdDa)rXCERjCi@)SwxzFJsp2ua-4e>pluTpY0w(m;KW`>!ZX&ITe9ys3RyZae<fmcfdT<JYjGkGP9w1_g20C8^6wK=qSMynZc_cojsf5<>Yv-70Z81VEefFmA4D^*?xi!NCOs-2Tc#IF*2$s%tiHgvRk_ovH_>?dWy9S~_D&0%$6DYgM>9Tc&N1-XaE&zV6zc-Z9MTt%a~}zWa^B$){MnyfeG875<|D^I~4U_*!UxNT*5%;@v~Gaf_^=mWA+b@gv!;J^P8Zn%sX-O#lvqd(a5R@w_q-$SGL?K4*5Ad*P9*ZucP;qRWOw-vB0@;~M+rWhhDy15;p1fNlW4Is`3h(BV*D2sP;O(DZFUrcpX_I|)ni7h1}UT3^f{+(<T+H;z_|Hqd|F9Mt>SQaqY-nGK6%zEX2)IBQQsS<(ehQmGvPsF%BLrC`0yOm>5o^|meo990=@ctPn=8+qvYneaP=Ka40k6w&S*4))~+*+Yp8Zg{1Xkw&L+q<@X^7(|K0{hQ%(d;HCZH|`phyn5t3otOc7L$p-YZv~d$?c*7<avoK+EAb$zAz&toBtY|iU=3L!9Q#1<@+qFlQc$3U2%t&yIr1WmK^@mz3s7_UoLnAqg8f!lG?w)HO$tL~c6u;I=l12pQmRpdyk?YkFU$b+Qc6u*-zlv2zxZO?U*S108LPV3nl#}@aV8_$R9yzPO&Z@(%>UbR7c{E!%WaS?Seo7O&FYgeZ$CANj*t`%OdI?^;=t(It>7_Q@Y;T9e4yarPdA~fS6TW0)8I;0Y)}Ul4TnN-@x?2BjB^~b%@!sgV{NZSk;pZpr59*gjt>x5f`3pv;J-&<oHx^OS+@^zRQ;jRQa^1mn8l8?W!J+Aq<~N_lUt?>g)6)viL^5vg^id#nHV6HF}?uZfv^Ac3Pi%vo!sCJld<-i;Rg(-N<Tif0p!PDq5=|^v>Ak|_*dRY0#0Ot#=$}Bf!v&9EbFSh&7s|L*yiwA4FI)%Mfix>;>QknipR5XdjppCS~s~_VWa%RmOKPiX)9)}BOpA{5KVkE7xb9lAtiM7$jGJ{Ma@F(Rh1?X9m<P@;%f({caWOg*0=!LfpKI)G3T?k(8o1>TCdL;J%KTHeb|FWwnF(+m=`JF(~hjXZhz@&gC|%<1EO=hFIf;Dw_=gFu_^ek9u+ad{QKt!#UBcJS7w&=q_l$Wx}nSRsS2asFIQyI*mA%NEiCympH=pO$`EjL5L+0!0jk0(R4{lvU)8MCcA&dmGu0QOs{9QOK^-|4O%ccEMK}oli;`7M%PRv|Zm6Sk5U-zWft%8-b}j8t<Hjm=Q`j5fq8|8Cb_82#%k&;7hHxIl?a)9xs@sIvu;*?l^%MZdXoeET9U2|S#v2P&d=5gJn%xs_JlR1<Ot>Z<7*I$9K;+jEh{{Ngj>~43N&GO_%ecps4>MB<e!C3==SaAT7WyR#WfVA|hna*|@E0F80e>ttg4AHcAmWX3z0Jres$|0z0LAxZE8S!Ge~EA3=X6DPF2xuW`wLhW{DgsWzd{kfqa+3cHJ1ygzdUj{PO+Mi{Z|myr^4X_INfSvsbf`LI*bGv*_jIllqjzzHvw@CbzrHaAy5hGD+jo4O2R58{<$<nmEu)M8ZR}_Nq4jS5y22>R}2qC9^OT6OCkBx@4KN;8DlKsJIP|e<3~8zY-1vW2WGr=kZ{FplOdVkog=qB8Z@6UfW!M*2#nwXaZgdw)e?0;SCs<8o71febNbK|ugVC4VQwa!6R!#;cE7T8zLBtJ!&CFeQCgE)(-_*64uN$<OFEQjT;N0*B~EL4sv-GcbHfQ+?hJyi8H7tV*uLH115q|veG-)v3RH_vid`MD9e`HqRnSVLrA5tD-wHo!#SLm9poBU%#Nu^%GDcsq*hEE3>6QDVqnVop@G&Zn8y|#Z6i`|K?YgC~HgA+0Zo85BNEvYx_FVtnS~_3z;>EyOJfs=PU(kEkVnjFGX)IHvO<iX!>l%QKu;-uBgn86Ppc{fycj;ZOUVX^o*d%caF%P_rc*a$ITdXcGp!2kiPO_1BpvvB@!}eJ4-QN4W|8M$(a2O_;Y*DPhelPqn4oS%V@)xLArp_;uqUA{kgQJKth|NnFR_4J5VD)s0kbX+Gq7vT^AXE0hIn`l`vPn|dXKvI5O;bS3H@ms#x-n50^d^MdT1S`YirA~J7=p33me9hi;vzosDY6-1^l|s$F{I8$>+|iqYgSmblsZgOgk*f=<4VIRh8oy4-p?++VB80g;GM`dX_psR_b}fiPCBisC97}w7C|75{N70j9C)zMhx`r6fel$8GFIGabhbtRd{uQHJVc(XvOx3TV<E~;i5=C%4l=AvgksWlVY%t?!!|jqM!J%dxDU|0o{((W-N*G%&ufCZNJk=-;XwQfK6~Nog9>f9x*mZDCC?3F=e3pU`;$?ShC{rXcZvvV*qGW}i1}Yk$)oQ4#<qrvWVK0qbwP-$@Y~g7q>*htp^9ph(<l{x=aI4Sj{PFKP$X8G5{!T?RMZXY5(@g{FH1OW)?P(526EOwmmp5ucOY5U)pSiyZy*IqK2!dmao3&IjscrCQ)w)aID)yc_R6YX8`-{8@7{}MADc$u1=(w7+&iO{LL}akFF3Tr`RgX*L2I7Ny|>yZouFwwz(!lm<*s!dMec2@xk`>P2eXxD8ggb=rr64eTSSOsAS7$K_lK406sYT;*OE0Cv(99VY0;gJB&)_>vZfQQQCUNJ53Q`-d>v@5X9hBb(hk<?c?Y!VbUyw2DCIc|gy@eLQwc#3?nGj$Foqv!Kma(++JyhluV!sA0gOH@SzEhRS>3=1",493296),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",19746},{"Region",55303},{"Dynamics",27011},{"Geometry",136517},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",86509},{"Mix",23462},{"Display",28518},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20331},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",22984},{"Cabin",44602},{"Chase",48143},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38593},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("copter",function() 
local V=Vector3.new local X=R.origin local S=H.copter local K=G.copter local Co=module("Copter")
assert(S and K,"no helicopters")local pr=H.profile[me]
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t0=os.clock()
while not(shelf:FindFirstChild("r72_light")and shelf:FindFirstChild("r72_mid")and shelf:FindFirstChild("r72_big"))and os.clock()-t0<60 do wait_(.5)end
local flat={floor=function()return 0,false end,block=function()return nil end}
for _,m in ipairs(Co.models)do
local s={x=0,y=0,z=0,yaw=0,vx=0,vy=0,vz=0,ground=true,power=1}
for _=1,240 do Co.step(m,s,0,0,1,1/30,flat)end local high=s.y
for _=1,900 do Co.step(m,s,0,1,0,1/30,flat)end local fast=math.sqrt(s.vx^2+s.vz^2)
for _=1,360 do Co.step(m,s,0,0,0,1/30,flat)end local slow=math.sqrt(s.vx^2+s.vz^2)
local y1=s.y for _=1,3000 do if Co.step(m,s,0,0,-1,1/30,flat)=="crash"then error("soft landing crashed")end if s.ground then break end end
report("COPTER",m.id,"climbed",math.floor(high),"top",math.floor(fast),"hover",string.format("%.1f",slow),"landed",s.ground)
assert(high>150 and math.abs(fast-m.top)<m.top*.05 and slow<4 and s.ground and s.y<.2)
for _=1,4000 do Co.step(m,s,0,1,1,1/30,flat)end assert(s.y<=Co.CEILING+1,"above the ceiling")
end
player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",true)G.limbo=false street.menu=false
pr.cash=5e6 pr.life=pr.life or{}pr.life.heli=nil S.show(me)
near(V(X+0,3,1500))S.buy(me,"sparrow",4)assert(not(pr.life.heli and pr.life.heli.own.sparrow),"bought from the other end of town")
near(V(X+6415,3,2960))frames(4)for _=1,40 do frames(2,1/30)task.wait(.03)end
report("COPTER showroom machines",#K.stands)assert(#K.stands==3)
pr.cash=1000 S.buy(me,"sparrow",4)assert(not pr.life.heli or not pr.life.heli.own.sparrow,"bought without money")
pr.cash=5e6 S.buy(me,"sparrow",99)S.buy(me,"nothing",1)assert(pr.cash==5e6)
S.buy(me,"sparrow",4)assert(pr.cash==5e6-450000 and pr.life.heli.own.sparrow==4 and player:GetAttribute("Copter"),"purchase")
S.buy(me,"sparrow",2)assert(pr.cash==5e6-450000 and pr.life.heli.own.sparrow==2,"paid twice")
near(V(X+6400,3,2925))for _=1,6 do frames(2)task.wait(.05)end local VS=Vector2.new(844,390)VIEW=VS assert(K.open(2))K.hall.paint(2,5)G.showroom.redraw()frames(3)assert(K.view,"the shop card closes at once")
local shot,pics=shooter()shot("phone_shop")VIEW=Vector2.new(1180,820)K.close()near(V(X+6290,3,2925))assert(K.open(1))frames(3)assert(K.view)shot("land_shop")K.close()VIEW=VS
for _=1,10 do frames(1)task.wait(.05)end
local o=K.shown[player]assert(o and o.u,"own machine not drawn")local q=Co.read(player:GetAttribute("Copter"))
report("COPTER stands at",math.floor(q.x-X),q.y,math.floor(q.z),"parts",#o.u.parts)
near(V(X+5600,3,2600))S.board(me)assert(not S.fly[me],"boarded from afar")
near(V(q.x-9,3,q.z))player:SetAttribute("Wanted",2)S.board(me)assert(not S.fly[me],"took off with stars")player:SetAttribute("Wanted",0)
S.board(me)assert(S.fly[me]and player:GetAttribute("Flying")=="sparrow")for _=1,8 do frames(1)task.wait(.05)end
assert(K.flying,"device did not take the controls")
local s=K.flying.s
local function fly(sec,x,y,l)K.press(x,y,l)for i=1,sec*30 do frames(1,1/30)if not K.flying then break end if i%3==0 then S.move(me,s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0)task.wait(.045)end end end
fly(2,0,0,1)report("COPTER two seconds after the start",string.format("%.1f",s.y),"power",string.format("%.2f",s.power))assert(s.y<1.5,"jumps off the ground")
do local u=K.flying.o.u local r for _,p in ipairs(u.parts)do if p.Name=="Rotor"then r=p end end local a=u.cf:ToObjectSpace(r.CFrame)frames(1,1/60)local b=u.cf:ToObjectSpace(r.CFrame)local turned=math.deg(math.acos(math.clamp(a.RightVector:Dot(b.RightVector),-1,1)))report("COPTER rotor turns",string.format("%.0f",turned),"degrees a frame, size",tostring(r.Size),"sound on",u.loud,string.format("%.2f",u.sound.Volume))assert(turned>1 and u.loud,"rotor stands")end
fly(8,0,0,1)report("COPTER up",math.floor(s.y))assert(K.flying and s.y>60,"does not take off")
do local a=player.PlayerGui:FindFirstChild("NYDArms")assert(not a or not a.Enabled,"gun buttons in the air")end task.wait(.2)frames(2)shot("phone_fly")VIEW=Vector2.new(1180,820)fly(.3,0,0,0)shot("land_fly")VIEW=VS
local f=S.fly[me]local bx=f.x task.wait(.1)S.move(me,f.x+3000,f.y,f.z,0,0,0)assert(S.fly[me].x==bx,"teleport accepted")S.move(me,0/0,1,1,0,0,0)assert(S.fly[me].x==bx)
local function put(x,y,z)s.x,s.y,s.z=x,y,z s.vx,s.vy,s.vz=0,0,0 s.ground=false local h=S.fly[me]h.x,h.y,h.z=x,y,z player.Character.HumanoidRootPart.CFrame=CFrame.new(x,y+4,z)for _=1,25 do frames(1)task.wait(.03)end local t0=os.clock()while G.cityLeft()>0 and os.clock()-t0<3 do frames(1)task.wait()end end
local W=K.world
for id,d in pairs(Co.decks)do put(X+d[1],d[2]+26,d[3])for _=1,20 do fly(.7,0,0,-1)if s.ground then break end end
report("COPTER deck",id,s.ground,"y",string.format("%.1f",s.y),"deck",d[2])assert(s.ground and math.abs(s.y-d[2])<.6,"no landing on the deck "..id)assert(S.lifts[id],"no lift")end
local tried,through=0,0
for k,w in ipairs(R.walls)do if k%37==5 and w[6]>70 and w[5]<4 then
put(X+w[1],1100,w[2])local top=0 G.bodiesAt(X+w[1],w[2],0,function(_,_,y)top=math.max(top,y)end)
if top>40 then tried+=1 put(X+w[1],top+30,w[2])for _=1,24 do fly(.7,0,0,-1)if s.ground then break end end
assert(s.ground and s.y>top-1.5 and s.y<top+3,string.format("roof at %d,%d: top %d, stands at %d",w[1],w[2],top,s.y))
local r=K.flying.m.radius put(X+w[1]+w[3]/2+70,math.max(20,top*.5),w[2])s.yaw=-math.pi/2 K.press(0,.25,0)for _=1,240 do frames(1,1/30)if not K.flying or K.flying.sent then break end end
assert(K.flying and not K.flying.sent,"a slow touch must not be a crash")local inside=false G.bodiesAt(s.x,s.z,0,function(_,low,y)if s.y>low and s.y<y-2 then inside=true end end)if inside then through+=1 end K.press(0,0,0)
end end end
report("COPTER roofs tried",tried,"flown through",through)assert(tried>=5 and through==0,"a house is hollow")
local w,top for k=40,200 do local q=R.walls[k]if q[6]>90 and q[6]<330 and q[5]<4 and q[3]>90 and q[4]>90 then top=0 G.bodiesAt(X+q[1],q[2],0,function(_,_,y)top=math.max(top,y)end)if top>70 then w=q break end end end
put(X+w[1],1000,w[2])top=0 G.bodiesAt(X+w[1],w[2],0,function(_,_,y)top=math.max(top,y)end)put(X+w[1],top+12,w[2])for _=1,20 do fly(.7,0,0,-1)if s.ground then break end end
K.press(0,0,0)fly(2,0,0,0)S.move(me,s.x,s.y,s.z,s.yaw,0,0)S.land(me,s.x,s.y,s.z,s.yaw)for _=1,8 do frames(1)task.wait(.05)end
assert(not K.flying and not player:GetAttribute("Flying"),"still flying")local at=pr.life.heli.at assert(math.abs(at[2]-s.y)<.5,"place not saved")
for _=1,30 do frames(1)task.wait(.05)end
local hrp=player.Character.HumanoidRootPart report("COPTER pilot out on a roof",string.format("%.1f above it, roof %.0f",hrp.Position.Y-s.y,top),"camera",camera.CameraType.Name)assert(not hrp.Anchored and math.abs(hrp.Position.Y-s.y)<8 and top>70 and math.abs(s.y-top)<30 and not street.menu)
near(V(s.x-8,s.y+3,s.z))S.board(me)for _=1,8 do frames(1)task.wait(.05)end assert(K.flying)s=K.flying.s f=S.fly[me]s.power=1 K.flying.o.u.rate=1
local tower=R.walls[1]put(X+tower[1]+tower[3]/2+90,300,tower[2])s.yaw=-math.pi/2 s.vx,s.vz=-150,0 s.sy=1 local cash0=pr.cash
K.press(0,1,0)for i=1,60 do frames(1,1/30)task.wait(.02)if K.flying and K.flying.sent then break end if not K.flying then break end end
local d=Co.decks[S.home(me)]
assert(K.flying==nil or K.flying.sent,"flew through a tower")S.crash(me)report("COPTER crash cost",cash0-pr.cash,"machine waits at",pr.life.heli.at[1],pr.life.heli.at[2],pr.life.heli.at[3])assert(cash0-pr.cash==Co.REPAIR and not S.fly[me]and math.abs(pr.life.heli.at[1]-d[1])<1 and math.abs(pr.life.heli.at[2]-d[2])<1,"crash")
for _=1,20 do frames(1)task.wait(.05)end assert(not K.flying)
local keep=pr.life.heli pr.life.heli="junk"S.show(me)assert(player:GetAttribute("Copter")==nil)pr.life.heli={own={sparrow=2},on="sparrow",at={0/0,1,2,3}}S.show(me)assert(player:GetAttribute("Copter")==nil)pr.life.heli=keep S.show(me)
_G.DUMP=table.concat(pics,"\n")player:SetAttribute("OnFoot",false)report("COPTER PASS")
end)
guard("arrival",function() 
local St=module("Story")local K=G.story assert(K,"no story module")local X=R.origin
local cam=workspace.CurrentCamera
if K.playing then report("ARRIVAL started by itself for a new player")K.stop("test")end
K.shown=true
local cash0=player:GetAttribute("Cash")
local onFoot=player:GetAttribute("OnFoot")
if not street.on then player:SetAttribute("OnFoot",true)frames(6)task.wait(.3)player.Character:PivotTo(CFrame.new(X-427,3.4,1121))end
local ch=player.Character local hrp=ch.HumanoidRootPart local was=hrp.CFrame
if street.menu then report("ARRIVAL a menu was open: map",G.life and G.life.isOpen and G.life.isOpen(),"phone",G.career and G.career.isOpen and G.career.isOpen(),"rise",G.rise and G.rise.playing)if G.life then G.life.close()end street.menu=false end
local t0=os.clock()while not K.can()and os.clock()-t0<30 do frames(4)task.wait(.1)end
report("ARRIVAL may start",K.can(),"foot",street.on,"menu",street.menu,"flat",player:GetAttribute("InApartment"),"park",player:GetAttribute("InParking"),"opening",G.opening~=nil,"wanted",player:GetAttribute("Wanted"),"race",G.life and G.life.race~=nil,"job",G.life and G.life.job~=nil,"ready",G.trafficReady())
local shot,pics=shooter()
assert(K.play(false),"does not start")
local rs=RaycastParams.new()rs.FilterType=Enum.RaycastFilterType.Exclude
local last,seen,waits,shotAt=nil,{},{},0
local n=0
while K.playing and n<4200 do
n+=1 local o=K.now()local i,wait=o.i,o.wait
frames(1,1/24)if wait then task.wait(.03)elseif n%3==0 then task.wait()end
if not K.playing then break end
o=K.now()local s=St.shots[o.i]
waits[s.id]=o.wait and math.max(waits[s.id]or 0,o.wait)or waits[s.id]
if not o.wait and o.t>.1 then
local q=seen[s.id]or{n=0,step=0,blocked=0,inside=0,low=99}seen[s.id]=q q.n+=1 q.left=math.max(q.left or 0,G.cityLeft())
local cf=cam.CFrame
if q.last and q.t and o.t-q.t<.1 then q.step=math.max(q.step,(cf.Position-q.last).Magnitude)end q.last=cf.Position q.t=o.t
q.low=math.min(q.low,cf.Position.Y)
for _,w in ipairs(R.walls)do if math.abs(cf.X-X-w[1])<w[3]/2 and math.abs(cf.Z-w[2])<w[4]/2 and cf.Y>w[5]and cf.Y<w[6]then q.inside+=1 end end
if q.n%8==0 then
local aim=s.from and not(s.id=="home"and o.t>=4.2)and o.car and o.car:GetPivot().Position+Vector3.new(0,2.6,0)or o.vince and o.vince.model.Parent and o.vince.model.Head.Position
if aim and not s.inside then rs.FilterDescendantsInstances={o.set,ch,flow.folder or o.set}local hit=workspace:Raycast(cf.Position,(aim-cf.Position)*.97,rs)if hit then q.blocked+=1 q.by=hit.Instance:GetFullName().." "..tostring(hit.Instance.Size)end
local v=cam:WorldToViewportPoint(aim)q.view=string.format("%.2f %.2f",v.X/cam.ViewportSize.X,v.Y/cam.ViewportSize.Y)end
if s.from and o.car then local near=99 for _,a in ipairs(flow.cars)do if a.x and a.obj then near=math.min(near,((a.x-o.car:GetPivot().X)^2+(a.z-o.car:GetPivot().Z)^2)^.5)end end q.near=math.min(q.near or 99,near)end
end
if s.id=="curb"and o.t>6 and o.t<7.4 and o.hero and o.vince then local a,b=o.hero.model.RightHand.Position,o.vince.model.RightHand.Position q.hands=math.max(q.hands or 0,(a-b).Magnitude)q.feet=string.format("%.2f %.2f",o.hero.model.LeftFoot.Position.Y-o.hero.model.LeftFoot.Size.Y/2,o.vince.model.LeftFoot.Position.Y-o.vince.model.LeftFoot.Size.Y/2)end
if s.id=="bridge"and o.hero then local c=o.car:GetPivot()q.seats=string.format("driver %s passenger %s",tostring(c:PointToObjectSpace(o.vince.model.Head.Position)),tostring(c:PointToObjectSpace(o.hero.model.Head.Position)))end
if s.id=="river"and o.t>4.4 and not q.pic then q.pic=true VIEW=Vector2.new(844,390)shot("phone_title")end
if s.id=="towers"and o.t>5 and not q.pic then q.pic=true shot("phone_words")VIEW=Vector2.new(1180,820)frames(1)shot("land_words")VIEW=Vector2.new(844,390)end
local words=player.PlayerGui.NYDStory.Words.Text if words~=""and words~=q.words then q.words=words q.lines=(q.lines or 0)+1 end
end
end
for _,s in ipairs(St.shots)do local q=seen[s.id]assert(q,"shot not shown "..s.id)report("SHOT",s.id,"frames",q.n,"waited",string.format("%.1f",waits[s.id]or 0),"step",string.format("%.2f",q.step),"low",string.format("%.1f",q.low),"in walls",q.inside,"blocked",q.blocked,q.by or "","view",q.view or "","traffic",q.near and math.floor(q.near)or "","hands",q.hands or "","feet",q.feet or "",q.seats or "","lines",q.lines or 0,"still to build",q.left)end
local function normal(why)frames(4)task.wait(.1)assert(not K.playing and not street.menu and not workspace:FindFirstChild("NYDStory")and not player.PlayerGui.NYDStory.Enabled and light.filter==nil and cam.CameraType==Enum.CameraType.Custom,"not back to normal after "..why)
assert((hrp.Position-was.Position).Magnitude<12,"the player was moved "..why)end
report("ARRIVAL over",K.over)assert(K.over=="end"and(seen.curb.hands or 9)<.9,"no handshake")normal("the whole scene")
for i=1,St.last do 
assert(K.play(false))local o=K.now()o.i=i o.t=0 o.wait=nil frames(3)K.skip()assert(i==St.last or K.playing)if K.playing then frames(3)K.skip()end normal("skip "..i)
end
assert(K.play(false))if G.quiet then G.quiet=true end St.shots[1].len=nil frames(3)task.wait(.1)for _=1,40 do frames(2)task.wait(.04)if not K.playing then break end end St.shots[1].len=9
report("ARRIVAL broken shot ends with",K.over)assert(K.over=="error")normal("an error")
_G.DUMP=table.concat(pics,"\n")
local st=G.career.state report("ARRIVAL new player: asked by the server",st and st.arrival,"started by itself in this test",K.auto,"welcome",st and st.welcome)
if st and st.arrival then
assert(K.play(true))frames(3)K.skip()if K.playing then frames(2)K.skip()end normal("a new player's skip")wait_(1.6)assert(not G.career.state.arrival,"it would start again")
wait_(26)local got=false for _,l in ipairs(G.career.state.log)do if l=="r:vince"then got=true end end report("ARRIVAL message of Vince",got)assert(got)
end
assert(player:GetAttribute("Cash")==cash0)player:SetAttribute("OnFoot",onFoot)report("ARRIVAL PASS")
end)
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
guard("liberty",function() 
local V=Vector3.new local L_,K,S=module("Liberty"),G.liberty,H.liberty assert(L_ and K and S,"module missing")local X=R.origin local pr=H.profile[me]VIEW=Vector2.new(844,390)
player:SetAttribute("OnFoot",false)player:SetAttribute("Wanted",0)player:SetAttribute("Copters",nil)street.menu=false
local function run_(x,z,yaw,speed,secs,hold)place({x=X+x,y=0,z=z,yaw=yaw})frames(3)v.speed=speed v.travel=yaw local worst,most=1e9,0 for i=1,math.ceil(secs*60)do flow.protect=flow.time+3 for _,a in ipairs(flow.cars)do if a.x and a.obj and a.kind~=9 and(a.x-v.x)^2+(a.z-v.z)^2<200^2 then flow:take(a)end end if hold then v.speed=math.max(v.speed,0)<speed and speed or v.speed end frames(1,1/60)if i%6==0 then task.wait()end end return v.x-X,v.z end
run_(4350,2609,math.pi/2,0,3)assert(#K.arms==3 and K.arms[1].list and K.gate.list,"no barriers")local arm
for _,b in ipairs(K.arms)do if b.q.id=="in"then arm=b end end
for _,speed in ipairs({30,70,140,260})do local serial=v.serial local x=run_(4300,2609,math.pi/2,speed,320/speed,true)report("LIBERTY in at",speed,"x",math.floor(x),"broken",arm.broken~=nil,"crash",v.serial-serial)if x<4560 then local h=0 report("LIBERTY why",arm.k,arm.want,arm.list~=nil,arm.hold and os.clock()-arm.hold,v.z,v.speed,player:GetAttribute("Wanted"),player:GetAttribute("OnFoot"),player:GetAttribute("Flying"),h and tostring(h))for _,o in ipairs(flow.cars)do if o.obj and math.abs(o.x-v.x)<30 and math.abs(o.z-v.z)<8 then report("  car",o.x-X,o.z,o.speed,o.id)end end end assert(x>4560 and not arm.broken and v.serial==serial,"stopped by its own barrier")run_(4300,2609,math.pi/2,0,3)assert(arm.k<.1 and arm.list,"stays open")end
for _,speed in ipairs({40,150})do local serial=v.serial local x=run_(4640,2591,-math.pi/2,speed,340/speed,true)report("LIBERTY out at",speed,"x",math.floor(x),"crash",v.serial-serial)assert(x<4400 and v.serial==serial)end
player:SetAttribute("Wanted",2)local x=run_(4400,2609,math.pi/2,18,5)report("LIBERTY wanted and slow: stands at",math.floor(x),"open",string.format("%.2f",arm.k))assert(x<4461 and arm.k<.1 and not arm.broken)
x=run_(4330,2609,math.pi/2,110,2.6,true)report("LIBERTY wanted and fast: at",math.floor(x),"broken",arm.broken~=nil,"pieces",K.bits and#K.bits)assert(x>4480 and arm.broken)
local open_={}for _,z in ipairs({2400,2440,2500,2550,2562,2638,2650,2800,3000,3300,3680})do local car=D.start({x=X+4440,z=z,y=0,yaw=math.pi/2})for _=1,240 do car.speed=60 car.travel=car.yaw D.step(R,Motors[1],car,0,0,false,1/120)end if car.x-X>4480 then open_[#open_+1]=z end end
for _,x_ in ipairs({4330,4600,4900,5100,5160,5240,5330,5830,6000,6500,6880})do local car=D.start({x=X+x_,z=2420,y=0,yaw=0})for _=1,240 do car.speed=60 car.travel=car.yaw D.step(R,Motors[1],car,0,0,false,1/120)end if car.z<2380 then open_[#open_+1]="n"..x_ end end report("LIBERTY gaps in the fence",#open_,table.concat(open_," "))assert(#open_==0)
player:SetAttribute("Wanted",0)local gate=K.gate local _,z=run_(5200,2470,0,20,5)report("LIBERTY gate without a helicopter: z",math.floor(z),"open",gate.k)assert(z>2389 and gate.k==0)player:SetAttribute("Copters","sparrow:4")_,z=run_(5200,2560,0,60,4,true)report("LIBERTY gate for a pilot: z",math.floor(z),"broken",gate.broken~=nil)assert(z<2380 and not gate.broken)player:SetAttribute("Copters",nil)_,z=run_(5200,2300,math.pi,40,5,true)assert(z>2400 and not gate.broken,"does not let out")run_(5200,2560,0,0,5)_,z=run_(5200,2560,0,90,3,true)assert(z<2385 and gate.broken,"cannot be rammed")
report("LIBERTY the alarm of the ram",next(S.field.foes)~=nil,"stars",me:GetAttribute("Wanted"),"car for the server",tostring(me:GetAttribute("CarPos")),me:GetAttribute("OnFoot"),me:GetAttribute("NoCar"))if next(S.field.foes)==nil then live_(3.2)me:SetAttribute("NoCar",false)me:SetAttribute("CarPos",V(X+5200,0,2396))assert(S.ram(me,"gate"),"the ram is not believed")end for _,g in ipairs({S.road,S.field,S.hall})do g.foes={}end me:SetAttribute("Wanted",0)local ch=onFoot(V(X+4420,4,2606))live_(6)report("LIBERTY guards at the road",#S.road.men,"hall",#S.hall.men,"field",#S.field.men)assert(#S.road.men==5)local up=0 for _,m in ipairs(S.road.men)do up+=m.r.Position.Y>2 and m.r.Position.Y<4.6 and 1 or 0 end assert(up==5,"guards fall "..up)assert(next(S.road.foes)==nil,"angry at a peaceful visitor")
assert(not S.ram(me,"gate"),"believed from afar")assert(S.ram(me,"in")and S.road.foes[me])live_(1)report("LIBERTY after the alarm stars",me:GetAttribute("Wanted"))assert(me:GetAttribute("Wanted")>=2)S.road.foes={}me:SetAttribute("Wanted",0)
ch=onFoot(V(X+5600,4,2560))live_(5)assert(#S.hall.men==4)local A_=G.airport report("LIBERTY planes",A_.a~=nil,A_.b~=nil,A_.c~=nil,"zones",A_.zones.post~=nil,A_.zones.front~=nil,A_.zones.life~=nil)
local parts=0 for _,z_ in pairs(A_.zones)do parts+=#z_:GetDescendants()end report("LIBERTY things on the island",parts)player:SetAttribute("OnFoot",false)player:SetAttribute("Wanted",0)place({x=X+300,y=0,z=1850,yaw=math.pi/2})frames(30)live_(1)report("LIBERTY PASS")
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
