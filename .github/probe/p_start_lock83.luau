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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpt7(V0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCOg60othG9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtpU#g=>eKV5)5<eINiIq?I$WOPO>-tUThyWr{tcanC`nT<)*%wy$*NGx7>|pnlmo*sI01Gjs%s<V<FMJoK9xFP>j>1i*-ELkyXc9b<G7bTdr+^OshntQ`uN3Sc%X&bdI-It*XXqLB#p`=eO#`1<Tb`r@S^X+xn-UjB@t$wLNd+HoGgtw^y}p8ZL$}a+UQl`}#&|vX&f1@k3a+X<N|A;+YUwCA-n+u4h^`)0-4i#rn*i%splL&8sTYcwy3IJLGoU#VCgp_0_d$CYPyZu?6R^5K-}npq%s<7thQ$y2&slg0a<kw%)J0#)RK#XLGq0M#AzrHN}>%iro30C$$_~nH!FB<F-rx!_h-4JS@5r)h<h<Im%q+xxQG9JEs373bt5@B+1{q=J#Jfq5NWWiEYUg`6u$)r0Ug7&tJU0R=)Mt;JkZ{TU<}G*w4rn9~EdV&rZJPm&hE|F{iCL9L>vKWVssW_bjoZ78VK1$D}y*Lu3}vnFK}RLbK7l;=c`bsOy|{@p1cg@R%cO8k;uD<*jrqie1@wiVpv&bIr>*Y@7iOAF?%(kdTZj5GE||BBJZENI)JED+L${h>7r8G+sO&%FCKIQY%VZ{glPKOhiW1MB2QpsS*-`frO1ONnJ=r%ABW*2$B&cGFp>GWmJ)vkVZ`8<3w|5LDC+@fsAMs1(b<R9v5?L8Rz6!jab#$7*(TewqU40I@0Qx2#G#A%9s_ZgCNjSs^Y;;CnSXsLuireid!WkiDB&up;m>kj*gBL6);RJDkYf964(K$_{ZOstHMzohBOvZg``-N&{_;T*y&6q)-sT~HqizMBsJG$A?&S?5K?osm-VQ&Y0<I3=cDRaB@_>(Qb2*pL@yK+E5+L4)Sr@Ivs`!S-CXx~>weQ_tu9}4X74e+YqoU4x|>y|D+M=fsMZoCiD<RU{oUN<$}~4EY~kZ#w>!g4vz%n>*i}Gb^={m3o0^P09)3=}Ze#vsmxGDvZ<i-r_H&pSsHQTiGZ(JWejL}#b?U~KWpf-RUu-nLtkj2Frq)Q~=X{9-<K1=U8%~Df`x;laoa=gKd(6?-=)N~?<CU(3k+*DwN&3~uW7|<)=hw>z(<gDOr#oHy$Si$h0=t~*n1+;4TK+!OY<s3DiJ>rePNDfub2U6&$dzI>Wt<>9FrIiO#<7-&nkI@FT5Xax_ClSwSa@I|o(J9H6U9nQBqYzm;ROS53&torQh<Vp9}<ua4~9_e&*{TJV^cN3Ag#~@ITrg^pUHWEP&|}n;@PYgtSXLa(moyR)4>6nd^$S$>0p2ZgmJLX#KAc5!|)@SP}Z(vt?F}P#AE~-Rih6L_Ke9>&u%O!OmV8)?miwJR4E$Q1o<$rJrQ|~ka(~WNy3%SnYPxFZ>AXH-G=^>sfVe{nENW0wxr10jo--5_>!M1DABZ!`d*u@XZci!*m|7~+q*3v{w(&2i7ib@{O334XLnx99yBqwwwtwzXGLV`iilFzi!p(gg^gIW%A`aHLlvURlTlI8kgPlz6`~N&M}$$q0S_J^0Rj!ym%W>*5hRpE2%+({-BGQM5=iU;X1XnzYWz=~**{<*Pz|I|f^<SjJGXPPZrb@F6qqE!1rGeg=fsH*6P)k8)|j*TWBPiNdUV;`HeLtvF@XdU03VnTfe7hrspeF(_wLiU%AITi2o^jbQJ~n~x=Cq#!P`^Rl9u98xYcPo)nEuPz$*+6o>4`qojlVAh=A5We5fo?1qF!pVO1Y2A&n_D3aL<Z2vMzU#?G<#|EoQZ6{=Y*CX(y!Ue~$ISLNs5?$Nz#->0hXznx}tRZfr*92^UfWWJDVHj>kj!QdeIh16EU;AGHXK!(Rn`Pa4m_RhV1>*s#c)qVA~f6rB0|3AiXeABKKTm3EXsyBze+ufEi(rY#-x;lr8jfRbf3?B&ar|Yj>)jOG;<9v@_ecxw)uY2YvwW_VzJ?p;KUjEH+()ByXde!lBd^|uF*x(U*0B3{b7_T8UWQ>de3ebRo(ZFOf2FPG&s6e5rJrkREwe_{WHeAlv*Ur7m=KS$%w)dJb*M09lUgyZ&@5<=j@;QfYbMZIR8mrEPMK%~aDr=b~uiqmSr14MKH_Q-oTd_~AJ{W~{#-_tXhK7d314xcZ@suzb1867}hzuG8z+hx>GzzFhA+oYG{FG>^7Wi2Su*%{?ViKz;ixQfYR3{dYs)^L3Pf3-Zg%e2Hm{2Ait*R#O3Zumx*-8!=l7<Y@1q>J(K1dxn877nsDj-lXz!gSBCX>Z6@qq1x*z`=<-u4@MQZRV9(MrdD$gQ=u=&FyeY&lcSgSB1nO%5$=<T3L2OUuT#u$XXM5d(olA|}EDVjwn=I-4&Llg3hf?uPMTB8>O<3X#IBbX5$EScISf^H2aF9FfUGVu?r~hxz0K1Ze^eS=S>kh8?tiks-U;Wp;mRt^O%g1_7Y}F)|08`(C;*xX{v`@6NSx&j7y3g+|^V=zS4ID#)Dj>n`9DA%Sv=vdwe1pP_7Ke~07zNq(VSdk6gQZd>rsuCNDX(W;OOFe4QrvuF}yx!dOR4NUXV=}ykFDG4UuJH2lxS5@~fDZ4a2pwRbJpMWHJs>?eaw3xk6k?NG6uy{FVcIjO2To?-1tG~?Q1sqwG0^&dP6Ia3xPgwcut$2Hl#+ttJtNA;%sJU2*z0<Id_5mNfOSp#TYmeN0R7<@&mr)8*%{-##FJjr-3O4ZhBEvwrHDA3GM{&AMSKdLwN60G}Cc2-QjDgR+(NwHJ!20fww`w+MLIsoD+v+>hq^eZ)N&LymR5)FL@HJo2kKJ(skU0`|^(D2Ss?->9S<$)j(K|Ypvvo;xP@U80$#n>Vqw9M=#q<^c-Rh>Rt{D^Yz-t@j8CRf78XUYm5CRGpk^BjoZ#x4^QTiBgqyh6i2!v88y$sL7qIrkpQE~xm;0;30hzYml3Wm{;I#AFJ%hnNh)C_^WsNp2Fs_wy~#GSVq<VbS_0CV9J<4;^L5J(4@-vL#ck2Hd~5hRI{V|(9XY;LmUv+ZW@bg5oc_$r_#y4nEN2`1ydGZY)}3H`T7Nv->4kX$BUdrvHsY6LivV2<46##PGWv$6%^t2oP(_<(C&X@gENl$CiZKk)8GRCxDq=)>Gvsn!qC#-wSzL_EG(u5rcM`OR#yYpViT1ux`A{D!{mo0<~#Ml;F+^*AKS@9;vIYy#cg@B#zPcn&LHe6IYIi)_KLQ`XbnMm7T$c$3V&gEF<Yw5Msa(Y~4ss2dTrO^lCGGVjtr^;HBZ@YQ}X=;h=U5q!92;vt`+{TNM8jVlFh1Ep`FfmEI7Cf|X;2Pq**_>0s=ji(Mmy^g|?q(&8mi+EeZlR)K4mxf4$l~cQZDFHMmTnG~f^8l~*-ObFw8Pb?@LqZ>5g0dCRJP6tT%1JB<+3_<5;mGGh42Am0^BWT~@>Ti!t!29Yo$$eH^8uBNO|z!&l9q@Y8oo5~_r4!DSR*>UDm2Fb<Ek{CNH<#LCOKt$vTa$NmYb&j9SodXsE^>^K6=pjp`TVB!1Y*eUS7v2^=RU|YQT*O3F5>*1XwvQa#rqLBNkhTTU;~^qgbT<N3L;3y0)HinSQznx?^{`TISNicIdbxtnXhnuzRKWO`MhwyvL1uggbm-<iJJ>JN7SnZ6yiCh1+4ayDF>3iK0cyS^P6P?YVVCgQguTMSGF%f-{S(GCS0eMvqH1_BY8cXo)N!K}nfp;7y{Yv9^`v5@)PBb<*7L%3^k>GL|JVxL|>4HXA*5MSAmQ8S+ye4wdaG_H2lHZTKyWP<}yv|M^@3W~c<jKH8?LV2mdIO1=`+Ey%Z!7R-d5t9d6;lhp~-T2#?ZeAv44Y|JvlJlDaVP?aLGZcdf*g^FU@a8##;wcv#l%hVFt%5IY;pq^3j9_avO$W(+3K`cn!nS6GFCtXV$%qlmtNb-u&!Cp+ouE_orTv6Ks+E~yJKtZ(e5XUi83x{W2JxKX<u?E5x63T?SAd(k5FzU?ay~nlra*#+fR#}ul%Tw~VP3Uk)Fwd)Z6s|0j{sT+~@EGrP4*L*b$8j3{0;ho+7SKqvK*%6}?30gd2u2<NP@Dx^@L4H}Wr>WpTF*Sv8GaO2H6Z!zQx8hZ<N6d9q6MW;L3PtEHCqgO%S7N-bTwm)e5!|K3e|h;{+zT!<gH3b4JpOay3yJy7)l)mLVMgU5RNuSfB%|AU<&YCdfx3a$L?j2PTLwsp@!%&(&;NWv6`O9UfD1ORJN>g1V#MLXmQ$Z@QkjosM!A>1SPR%+>O<X^5(Gw5F{fO2_vzClx~9*O#n{=Y`GU;BBT@W9T9m-he;Xb*e0o`Wx#dQLfR#kS1-TiuZG}T{k&=hgr>5~9r%Z#R%J6?=Cn@Kxh(e~@S4bMm5I6{vgaeG{`!jWh!Pa$?AU2EW`5(aiNgL=Mu5V<G<xZVFq~fx`Aq7Mc@faI?(MC40Fxt&S(eH?w>E`x@HK8TSyuO{iMJ=5sIw_Iwu#H0T-f8Dq{o#YX_gK^$JLPSBEU6UHh1yFh9m8Emv>1yPqN|lNDQKO{$TL9#ff#PBS!<PC;)S!m;BcM(^Ks)%*CE}#1J6i|B+KUz#o?G=HX<89Z-4cU&htPl<q-(-EsYsLC!`lM{<9Z&bQF2T9_<bXXE8Mp@tZof+9Yf7rD`>PDig<sW1hd3du4^*50a9*bSF*F^>v~DnK_L8$%H+mbOQr{}TJLhTiI}EXOP*FYc1ttGo<&#a3#_Z6!$>gjsErz|qjoAJl_bY&1O|-i<~UY*!yz+vS1)FY?Ao-<d8TPM0ldl7NVihr%N@&hz}2wQCA6SF~z+*J~>6mlD8-{k^A>qOOu&M!#Ezcut2gX1+QitmzZEYH9^bP>EODtseN69rEAaVol5O&!}JAaip;carFv!kKqfxOPbra=%P|adz#iI=-4ak+5SkLNN=Nn-qC6`%t_FW2${3u2^wCMhYiFB!K!#ud@y1w>m6}JovYW*<jhP)%I?jrAEdjzz@W`DTapYq%aGgn#K=wF`5gRcpEN!Cmim90Eyj08ykaz@nrI21-QUf(tlm$XVh=iOKRlwv!o1l5tYPW(ViC%vl1m?tX&>s%JS$?5?TpX^jOhK5L1JCu>wI|Y;Mb*P^}WqrYgE^VQDOiax_f&t1-}#su7s((JiQ3%d8hpK4xn^GI=DemeU}BmwB6XX`CJ*c@9Qdz!Mn6d_m^084_-A%D?trN31+6L5@PY`djUp|e?njicnFNA%C+gNcdYfxF)9Vpjgt%B`o%LHQDXa8v?p;n9yP$8fiu6*m(B(NpNK!k4$^6n1++<`zXY11tdhQKEt&RF(!77^sF&Rr*c!D|aAA|fauf%gDqS>vBZuU*2DI?kb3NtuoI{BYSvv1a^xbO~4G+<Np$6FJQ#C9wpHw3qfD@830YakXfy|o4Sh4Q@^JvG5g(d`-#_6bmy%1NfV&^|t@u_r#3yimTg<90{<sHZ|p{iXN*|BAI@9)c=)4;viM;DZfnGsirb%6#uE1M2}2?z6H-QBqCSyCO~nwI3*_ubNzEM$`0Re+bK$9K7@b{h@c--l2Iyu3oOCA*hNR$;BN_W(q&bBSI3a^DLQ;iChmablQfH%__GjiSt`0tlkco7%`Q0Q~LS5<T+TVSvNhn)`nMVti8dshz{P*_#!K^{k%hZ?68YiB$O8y(RY9y{6U}(@(b(WS<m0d{d5@nM|NGsq#!@6|g5>nX!vA#a2JV1WabX6^$4&6C*yqk}b3IX#2stJ>V8~7<)v~Cj}_@(4a8kTMiBlr1*MC_*W&y1zNlfkV=4+XwO;7xPdsR!i*=gZbwkue(G`uw~t*JI(eukxn8?#z-(CX5dSqGuPH|IU_k9twXx(*yhq82RC(XwyX(|#P1-J5yElN@7^)zg5;T=2vtc{7m@EUpVFXysxbB!Mi*C(88sRdDt*InTKs1{rOCDU`K#~F`RWD@2fb;Wv>ZIV*zY05w0G`XAXsQwQG~!as4)GD%UHhj5YH8ldW&?uLa+r>>mJ>T#1NVpgUBFSX#wyU~W2CupISg=g8v?zOgj1%ZSL4^N*<?y%D4W;F&YvSkgAH<gRFI;=Vr+F@9BrP}%h(t_aCTLucxCe=CTAAzJF-dUZ*ItvTkrt#yD~U&2hvb@RRkLMHm*_@C%n>urKtcAa;3eiues94>8$GYgX_wf-BhThdtA8Oe~2L4!*pA*xEK+L$LUIt+)FhMh4K)JD2gPA1hY$rf&xrIYwGG3<5=TAr#{vR<y!GK2GFiEyjA*noP@gPhK-L?iI(mgfRp6yy)o6wA@qh`)fK?@{fSCLl|Ye7#qFk9M1T{Mefm%fM0~$U$>dfT)4#6?_6Pw!61KPp9$v+oA~$rau}=3EhNKsGk}H9)26gHZ1+^_=0#u01?|mjJww9yQIQq#ETvw7(3HmV;R=W?oboSa;f$6lHL|Bh&$?{lmCM0RP=ir~L4$N_6vde>3hn-^`+?B<#_G;F|F>y>W9E%Gv%HS9V6gS}5li4wF$UWAu#~j7fbRP4~ddw*1Yg5rBoe+4gdS$X$bxY1vNrsFIaU4P{(stI^+U%{>KJ!UCb}o!tTQ5}2+tnTy^ura-OvmqC=I~)tF3+dyMx%c?PRZkYN~75gt&;ks5IHpqx(MbtMfgx*$=J!iT_}60@#(bd@q6t5A!A-U+|I}<qtOcKewimER}3SZxrACk%thFRqGXGrTzJ?I1D-Y7Bs<OYKgPhWxY#g*g@ALo*X*&C5rS4ypVB3u#!#9<P~+GInrSP;&i;@5`r!i&)s;IMvQ`AZw7tBwcW<+^<xh<fJy8_(l_&kG&ewBG$WQ{1*ToLA(<<8?NpDlU6%9tLy|+lS&i6MG{cvCdi3e+9xAmwO>@-gq$Fuv#n&!CEeEB*mSwer32CwZOubVX*z_ngL;>o-1H0FysFl-u9`mXXqAw>59evLpuL<4vVw!li?{VEIl_;xTyA+#J<Ego|anYL;t4y`nLh^y!1!b7HQ{wG7mw#2RxKV;wytooI3Z6?%2mnsX4M%O>!0z_g89WMKZf09Zqb~14@o31N`#g+?%+tAj~MP)k81Aj#dEAcAMy#f&rIkZwY9j79eA<d=9E)qg_O+cWsqJFbT%$|q>l3LA`ixs(rY$YCe60G3A;8paq3^)bKW`mtpKw*H5fXPOHD5!5FS77tpt6Ai^j{{GPvLGvKh4g)05!Ec1#rNoKambH=_>(s`O_QBfE+)&q8L9AxT`Z+IeNh5T&BpvgxYWqsfl-WY8oWqS0H0nIhooYF!xfi0UI)Wf*XIpy05&8g%#`vzDum*KbmJw0#MWF<G_t9xVh7LNWMRKNOup^rOiNitDHA4sItIZQL4vaxd`QZzK{z0~*BkmZEovU}q`Vd6Iaz06-`Aot{fj^LU`D|jYtn4|SrwCLrRefVu9R4EGqQIgO^9%mKR!UXmTpce>c3GW!cE|JW^LKcfbGjVYwb$icXmae`lPul!dY;)?RjHX1}F6gX?P(^iw|Tetd3TkkZs7!n<bvOSxB$J^47;mT)7K26PfQ0mGr--tuUBA6}Ii2wdC`OSZC!2-@rFy(>INe%{UQIMcG@JZ*m0dJWCQT;K^d;0o?m6!EYdE4yS6Hr_M>>NA!>}g4Wx&^}>RFC@em>Za&Inw*cX;^oK%q#=*l!oG8}bDDJP4c^(F{+A35uVmoC^<4%6zJIUa8c6zz*s;<})$*CGZ>MdvrdSRfP(^CG@6>$IG;?m-8Up+t$+9ABHv@=BTDgTbmZ_>@K29&^0!M&f+A48_1%J2~pq1-(d73ChvIbtRyAWw_4@l0pXt@mMRgKh6k{37rkmK*b|;?3xPJx%4aPQYfzmFu$3Pe2v^<5_s#9RyeOTSqn^xgrMBcYu~dDk7VYF?`tp+<ga;i`0+MWbw#>{WCNBcM|xxk%KXg(n&FP$!yAY!GxcJ{|{E*>K;LYd0%b=soJ~BKI9Di8n_W6UO%wo)~gxEewTllPnPfzv}$(jXOqt9mf(R7ycb>tbt;wUnBwScyEvKQy2;s72e49s&CzNiXpvJ50hRfAI82S_1TZ%`#!(vNW3wcKY(Wi*x`Gc}1~-lkf<&n}64oBB;P<vRX!&H*Adf14OQg&RwQ48v&?`Cjq+M@V`fflsOwW5vQq&`MSFf+<(J$2jSr?!~XsJ7xg61HIwb}dnv3hP&J)k}!oG%LXrQWw4UxSymoAR-5Sw{$9JJK)mjZbg%-0HeZHrUHm2ra~sFPpK;tr0GPXV74Td!qRQ2qI8&mr&yFDM>WZLJC#UYe&JfB36WLyhQs|=t-Ve=0ut{!?JiiS88zeYX2B|?L~zOzRtwf4Cn#wIZP|rY-J3DehaFZmmMKs#L3i_{Xf7{1n}Vo;hn1yM+Gk<Tg*_V+aW5)#4KATUeaY0qFw{D-xq*^kmxWO-OsM<AM;5nnk@o_L;Qs&vv9-p;u-U)lL5dOu0jAs^_3KEf(Nn-wV=YTf2SZe=WG(Alfs(=nPV1JNCF#WzZ^is(Vy^0VaS)<j6P0dDDvX$n&mT)&2V!UW`#ME^2YjsRqV!;g6!&>V+)f@<z|{f;|E1nb`9&McBj8!e_VQ_q(j3|B9^qxQVw}OBlS}Deg7{av=K#uCsQ93BUqEhL#>3I@gY_HQz7DaSX=3Dl22LLY-9V9wUh%2f5AT8OirR&QQKAOQU%D4NV!z@ty)<~YvBAykXU<&;nIJXa?P-1BPUW!2sfjFZK(}h4Vv@b$%*cv2gOh3(}~g8bb;v5$(lx`SbT-NR=o&lRK=1i4&&v~-w&@Fs7?c0^XUUZ7J_9(Ei39=hq;8rfxduP@mv7Msw|wupP&U^kxh@5rg(4W(PLQwy^2C%JZ#9MB>F1rqWtBgtoi?v(BqPHWy7>6?r};!-pbX;&<vdS9;mvmWFp4FLpx5WeJn}>4*8ND{~Mi#AOMh&w8czvEvv!5Ph#etHQnx1Tc>OILUC2+2#EcBkyg{QMlO<K0y?q|E5mEiH?^p9^MV;<xopwu(%^rU!Dt4gROXQPH+e4vH#QTXBe-ft)5{E_gf^$>#NZ@&*U=YVnU-yGG0}CL#`@CI@~M@`=rB>W8?8<cR~0Me8J(E3)9>PwGoc!Cy4s!6Ih;)kuhJsS%Fd%M6-lLIFX+k^phj}3lF443)>*H$A87vLoP`$!Rwe>-o8ddr<<>JKn^CWXT{pNQD!kRs_t0xzEPgte<vFH8wjK-X@&exm`#_T-8-8;YZ!P5L&tK@NU>;BWm+?grH2fMTW+mu=a>HsuDK?><E00{wcrSb2xh(rMk7a5`prQd)5dO-N!64-`-w|p+ns0Dg#5%?2^EWlb+I<o|sSeq?^h15{FD5lwA&-WFaT8=lrJjsE%Tr!4LEOPS_+?=$+i3{*%!Ip0?(3Dz1!3-qgHg4wW~VP~CSd8Wkoq@$(DWY4?XpDC{A=R&+fQ^>UPXKrRw4kXkx8WzzAFsaB@rf@5eqLEXa!7a4FfDU=sH%^A+S(}3&lFtm9Zwc13buF692bNs_iz;nbX%DsUR{>DvyOchrLtnH6bxZ(lG-P6Dk{kH0{IIyicI&LrfWpjOKR>n|h6Hu3EDhJGc5ftH;7_prd1Q6_KXPJ%u?jg0Y%XrMAs7_psrAabrB}$6rc~H~J)8r*ewBCgNn#e$~OQ$^R-L0kAnhqbP=REyh2H>HClU7hu#|;Ois~hh_m+ZwS8kPl5qlsS9m!#_7n#+!?JOhQze^qkXi0kEDc*%K@t!i!rIM4jvTzw1agNwUrP<vdf&WF*yI>qDjG`(zVtgTj09gYQFHnfJQG$VFa`)q?O`qPHT3ayM+s4a!kz`Yo7v9A^BS((MlK7OoQ1JV`3Kk3ZhcFJ?1=wXx7F2R(+9+pL#R)0u#>FFqDcTcysl%Qm0G@K?S{S!b#=iYR^a29!f*sH1X+)=6fxemLedBR_>l~9e3QkE;N>%VDqOrf39^UpTh^aIv8OAjmje5K=z;zu!KYjkBhkK59Z7*uFY&CKcFv|Q`7(U=w<s1evaDXChs!^WXJ-29IzJ~4{MAcqq7$xCAnd=pPO%86)rVOc}GR~|AmtZIwwG;X4@KKo?2CrBVkka>?nbmLtWqD<YSfq#h{uLd=CFuopViFU;!vJGER*65R+qnWcR8i{xK#l-JMY&6mDS=Rf0k*)CHX?&^Hi<yh+w9Sz(APhrAd0-HmAPfjX+)Gu*?ib5Y}3@biGd03QqW7pP`ovnR%gVVgMGBCzVtN0!*4tuEUepIW7OZ1EIifZ8%b`v;w3w?edCP}Eh@u?K=O5&Ds->fnQ<w0{`XYrkx_rlpRdKy+H2JAKT*1cr;ZQc{zAZB_}du!A+<H4{0}u1h-D{-zWh)&;^|>+oSilO>}8sACnTbPdZyt}EC{BE{bioe1@@055@WJ}Fw$z@p6HRddH{ZFZiiEUFMB9xzW5HQvcSgtY&d2B9@L`?NQhMumiJyf}|WNG4%1!Om~3N9~oDww6HecpK3G{(w55!oOA{!0|(_AL5Pt#B3xq52`i4v#0R+j5ct!{jg52>uQ)E>1ATw*u;5xIrrYO*J_)eLl0|R!-wD;Gx^ERo1R9SFv{$0_3`<DDl2a^JAO&`stDk?{Q~PFKf@9~8I4(SX%+@rA6QZJV#&Czbunmb*y0ZrM3i4#{iJ6aQ*H`1HHpEpU+27RxLd_f-wB>^2=-oDs|Me_t|fUdGD1?b%-qVD{D)R`@|^2w>%5%+5JU!dJO&W%at>ihlo~DMY+OjGl=-%;EQ*l|kKKwJZyqAGee&H$o8TVy0E4<c+{&>^(J{u6VPIN?5=Pmjs+Vb?xXtXQ|Ims|Bt#H~$o$A6E6{~v4Jzx+E{|vo+{4AVBl8X*h7>VU&YW)2U4^S{kHP4&jv}Y3??RDuq7Oxn!?Qb+R|ks=S8AQd?K49DrvE4jcW;)07KY9E_+_wPyQT7o9_LK&VNbojCxk}mdL(e7TT7sJ*NDb_^+!<>fZZbTkn28l1>sNWsck9!8xG#nHI<lYY}Plv53$RQtDtWUhbW-FLa+pQ!#T};VXBUc^>#6*Z;Ev7k{0;nJ)n#Ha-4_$t4Xl$nTg-;6p7H+R+5VeXl#Bs?AV~JJzK#8+|&iF(kJ)l!;sP)36uq0*(O32@ldD$dvBpK5mTlVB%Dq_uwn4$c+xX2`EJVp;I`eiah0dnsS_lZ4?0+ouyw?ol64n5w@+V4GO6s9{>h^P5ewA<xh67{Q9OFirGSe$gdau&{Npi3y(gDwoyk=W%E&*>>DLg}1AW&v$o+2Xvy_EG*j(2%>#q%)!QINOG74z!k5p1C+S!+=y^}XkT$4sp#%>pIK1&PJ*0*U#U0EO3e>Y6`tBTJ>Mq}@_7n9n9vr${M?eqEI$xIcBQinE3FF*EZkU|a-*z762J0Ww5S)P@${j=E?h3AD!jWy^q#2ZCA8<aB*ujkcwywccArm<NGUVw^IP!dH~Z}`?RNx<hHq^7S&-o}6~fYjN6{i{#+L*?-?iIdwZL<x+WR5i>b?UpBaA2!QTP+sH=)z@XJuI|dWd}yRJE!u(GNIPsAO3+lzKsm^A`f+p*IQKd(-MOR23Zt;v+N|)gpX0`?!1Fab*R<pAC?=GyB<o0Eod2iGY^wU;hd3}y7^+f`u=b17EZ`ZvFV4E3-n4K1eg=aY0QOzA7@aTI{+}q|x>P1Pn3?p6LG?B|iQO%3RDL{L%Y7oUAdQpz)O{kun$d8>SDsJMy4YQnTffcGr!&R*dLJ|kb%j|h9IVK(LNI)ujLaoCjLSE0(wyg`HjQH(VfvQ7FB0l_bkPF9<_{p5hAySJR@t@9>s{8a&2<k&UDO*=yB;U7`%EEwe(MiaRTv6d@aQ!|S6cq7*D6uo7p%8+n?h-UBgw}eI;<?z08~oeTTn~!u>;oJXDD@;fIe0_&FJMN(s#X9P%Y0=m%EeVHp{HuwLJe}TTEOk(>+$bX@kTiOpmxbF3!CoGXNiksR`b#b@htlTZ!A`#&64NZJvXUpnr|`YU@G;05SG}vQ<xA2CcYfwi{O}+-{Sz766kzszn8Pg0sJ6uZZ8Hk#kWCor_A!(8@1-M%#F?1owis4q~xzZG6VIGgzK<Vx{&8{ln~Ci08v?PaVciB4v<uQ6QJ>yx--B_5A_PXhmlwu!0_>8^ov(rvPqZ)uzY9t0xyYEjUA^YLIkboG0=pIwlSqr6;~h`#VgIMm#;4zTG*O#ve)OZ2UT&>SfH-)R;s9?%iQbaAxRhFBp0?hfcqoaqDa0DQEBMd7DE$%sm7bG{$8VXIK}D8xgGyqam&jub5C>O!&n``AO=BhSAfBeoz)470CaX2eJf&SPl4VhO%Zvm_J&~Adv?$LhiXtHMSZWFJadia3>=*DBg?e*{#ij<m|0gArp%Yr8pJwb6NGYXll&g1+ko0<B>bB$!avt0y7NTOa{1pGrodb6A8sy7q{YL#c@YG!a&u!29SDZ7y{J@H@v_f`%D<Nm|94%xC-GaP3+>5!Laa_$oDJmd?4h~uHsy^^oby>jMAp>&Fy5MJZ9Ss_)})qs-I0OG5Vn70DZ842;0PTIYr6HpP_KQO>CigAg~ey=53-1a3UzxOi)66n)1vSvJ%?q5sZELBQYgW2(U{Aug22A9YSZRr;eUV*rMM*#qT<5Jl%^L@AR>iPvSKq80Oho8w=P8<uk@Ge-e-_1`|nXWtI~QgZqBD#sDG^SRqg&hB~+mbrNfa<dNLrI6*QYk@r9rnjNBj^~l=|N_#p3ovPcNgIw^ZCC=fV1qNQMfQHfNY^~it1Df*x!Z(fEKu3h*utF?*u~&5Solue~H9PEg@{Y@6tUV3;6p~B1A!eu!)>4#CJ0oj10AhtQSOcZ!csceNeY>`rY_&}C2~^s(a%G?w_+?Qz!MSM>Lx`&Sc!TGHb3VX(A?(WaSi@02xx3y+gvUbs)We`qf@3{yI{A%bK#E@PsJi6skexf5H}Uf++`wj#@KNehRwtmDKi-5287eIj9wY7gkKH0%$P=5Ttd_JkQH{)$^Hd4nji=)Y38P^k**VvaldjU=?7#Q5ZUPDFfw2R8fht0EZ9fA;*+RTF=bGfgqS~nOF^Q(;G=e#OrnrNpsEaYcJjcxGlGDTNVUHnw!kEEm|3rg1u?Q6tZ;cB_&sUIZcTV45ZUXHoUetuFO6=SsdgW`DkFw?G1s~*>jphS0TrvK!Gr@Pka6^lyE0Hi;2f`L4^28SQ`ykX4b5rkp$zv{b$ned&w*2z7`3TWgy>WqXnA^_zKz3r8P?d@TF^p&B6@4}B0ydq%@liYQnzplCGSjnPD`0T;Lfe3?X=|P{5_GavKbtGj4bG>skLyO|=KCP2p=D73LCFL5g6H6D>%1Q|eFvoVbb8f>leJ|i5x@6=;k#E#i(v|B^K__g*4(N*@7YIgo-`4=d4k9>0XCL4m#PfP#Zf9>RP4hFQ@sLeG1I<Vpb=)El31Oi0A+Q=CQYsZD-MaAbQ-sHET#17lY8iR44A+x+{oIH?xBbHZYC+$yas<?;h?P`cWF_3??s6l2kM`fDUaiHq}HPn;{Utj#3&ociHwW{R-_frk*}QophM005RbGBje5mmOOoTTeiwd4vG~Aa*;p@`s?%MzTdv@%OHrC_uyp=_Y_BdE)fe?KmX-sPKh%^xzlHn7OMqONW$o}{yYF?d0KX-X5Q3$|0a^j+Ctkes&`xIP<)f#}!ZXuN91D@4U4rOKXjwvohHzn7Gh#icHG;>AGPU2_{|DA(CEHTy{9v%a)be#mmNR|5oqjYho;1CNkBUd^0%?@-&7Mx=wXhKZ=-y(hrBZGTR>#l919B54VHn!LLPUaDimcdCVzA*zL~ocLYZq(Mj427axVobsV?dxI<4l_76xMYU3rOs@D-eca#>kX6&~Fm{=74h{7Z}(h{<RSy{!)im0ex1db4qBGLRMygt5s+2pP#spjlXV^S+gisGOSD^H5aFBa8(7Wl9}GPM{Z-zGUw$a+4J#;*z*QLoTAqNC{u~f<yv(G+kxs+z8cCIlP-xl?GXR1pQS&OcJ+`@EYpQmeikcN4~CUH%6X~e8nD8GMeN+8x%*4GkWS^XK)A@$qVnjKv9}xR3X4n09u++AWPr`MR0p_J*Z9kZ4ez}b03++AC>{X&QdJf*-^wBtphZjXn8l=1QS>BJuaq}V?d`nmD}ynHI3F%ps1z#_&1wp|<%y*r+Aw*l*>a2l6wEwih2pAUxLF`3oV(c*G(;={IN}l1Aw_ffNSsd!MWCQXA(pblIo>YFfQ8+QV|oT+3H$4>=xUTv8mN4bsAT;L4C`fmp$@23@w2a>9+8`J<ypRLy7wCm$RGKP`gIeh)4L$4lw$^S4Hs2r{niSEwfF~Y1)ODX8(UE>>OB48qCKL@EE%LiEG5`;_+xZ(mqDQzi!AQF5&iK%tZ%t~4MmY{5c^(*{~#h_d$}|A_fEy=Wu^1{X!)5SJU^XK5v&<pqiffTo*Bx?!bZ<vcr--}P!B<0D#;e7l$$8{ji@fsq`Y}1JL_OqC~OVoQwJ8xq`=B6viqa-C<lP2ig$PIhM(u=g?&9wIJ*E%^3Qa1oA@_~X1<E5)SvLq2})KHMnyEIMFOe9<Utki3ws(2O<XOsOD#<7;T$DMaX4bbTe=G!km-bx=WaQM#+k+TH>k|ICvL=KUj<?=@~%V@u78W&I{pWy1D!%S{kh2St7Y#^o2kfJfd%VxKnVeBe}7!VfT417&4X$jv|At--Nwx$$|?L2MRd%A#WpXx3}XL<r1!Lt^eCrPHViC`qXC%Q2^D4i6W@oNN&$V9_p2=gtmr7d<x}lO#+c+a7(2kjH^>-<>Qjm<`%rCMB2ogowmTQH-4pU#B;jJ3shk1Mtd|w2=|mf3Dg)xb=HZ!rHm7)nwdKKXVF|r|8E3K&=@Kep<p{fQl?m0`caN>a3M!C^hiBn)6QBzEpE7yFPq9zY_Y0~N55UFh0l7^8ZP4FsX0N5Vn>oiB+-B%=S_pQbL&S~4$nle&WSQtSA_*^u(d?aK_U5In3@EAzz6CalHrT&JoX1VBco$R}R^Rn(8JPFcPkr9>sO(`CrN-MK^(R1yxWxX*`ZVz8G|9|1K5f!nrJOO9fo6ngyVO}%TcHX}@OII{a!w=c+NO-h^K($~r|Ki+^d;<%Ld^+A029uG78rP0q_D0wnIMbgoDbeZrJGi@M{`gYgEz0tz%mTDHfTL7iO_uFE<qEipxVb&u3RbZAp&oGn8bbChpR6*gdcMU>48`bclxspMwRVhUY&wZwY0_3@FS668b$7db)={)w@a3L_nx))i9_Ce*5w-8k1X1?5n{bbDf>$ysV=4{79QkEb2#s@^Gq_zCDZW5RGi<htfem50eT6sE&@2JsK;_!U<hO#KWoC#?HrLM(ZcKxTQ)u(+|3>vYh`l66_=0hV2}N6h{fHVLFPhBK0ney16u%^C>C!3G)`Osj9vn_JAm>M)(ueF0Xz}+hXO1=uXk^d$>LC-AiNA0PfIkV{%wok)A-bsv_EFPJdU{oBG#pb27K$Rrh?wjD1VNJvC1;F_q~DzkdiF*y?*_VZH|eyDz1+|6e^C>58$$$18Bf43QR7AMg9Qu88XR496>2{tfv|#V5?c5?0AA#_R{kaF8gTyvo(c*o{e6Nj>?z;#OyX<UYJ}Ufhxd(0h+G-EJ=c`^Khm#_A~@%(~6g@b;;e*r%gSig7VTzAKYD@W;?2SBMWd8E7V^~P|m*22YAl2HWeLI|EK4e;$6t{m}|cLj9ZCNRMd0B7_=6hACS5rDVuJP9TpITX|M5}_6Sgx6~Ez)WWJy~F*L@R*-wi^B7UPg|KZY3sN2EfQ{ti1Q}&)z2wiBwXXgO9X|`g=LVhoT9D81tUBc;tPuPD=-R5`_v{)O%7K1>nBwa94(p&^j-Obvoy$ZqfSh2#lO@W>RYT3d%2$SjO0%57Vxm0tbikv#|KLZYC1^9wrnm5>D=km${00Ao=E54?TCWquf`THZ<{C2c&2PXT*_l3|41ObJ`>j7u-o47Pipj0$hiGjs97JNOpd4*OLb5xcf$kUtR=0-WvapMls6dkqoM{SN8p~wLu_`qZP9*2Dkv}p0`u*)-i!A09hKy|}(Vk`Z8+wE#0)txUEqGjWeI`zWH7+&Kw-xp;22_k^{wF^yg6mr;M1Ly3JG(3q6D=;%uXfAbt=O}KSJ~^BX?9l+qhx8ag5NnD$06-A{z}-0Xl)rigg%hHv%t<Q)3^0I1Oxztbu4IJhlCGMyYVK}6ySd6FQ%WhN+^#~(@!tRdhyYLlV*zCWbpaJl?`Z=NmxuzAE0%wmuFcQ6ukAZ`|8hQrBHWLX&~PRwEHd%ZjL>Dp{$BSXJF|1;fA6Oe678#cDG8d4ukTg=?}eHD>iJj|Bm#9<w4#y7vI_)PQ4G32-tF#p{LQ&n-DhPEolYT=JES7U!9+~~1!y>a!OAy$cg~^v_k7h=YKfpK6Bo`zRJJ5n+@HSGwl7<5Huz2ZeY3jiYg4x-g6if=2Gc}rVk$-3ZPTajscsX#ey4NoWOPRC(KUo1QX+4B-v9bN&*$e)c`M&v(DH*06T`%cOSvCwR(AfL4|cm-*k3{YFU8SR#O$)6&|HdP@VRsiA^dIb?(JHkE(hon8a>U57%@R%E)$o9rZSnhWLXB{f@N5RW<nwv(Msj|%NuO!;OcAV=2pL3KRa&F@AKh!Fs@SzV35HIz$zF-+a_UEqzfGv7bHjxG}2(irEliGvvz9krni0m84KO(k&FtV4~aCgP--I^5Z+g0?mJH(0Uy_(pp8L2>R}IsbQlXI0>h^HF@)Rt@47Ehl|7yjg>{#mPHC<y^>WF+-ka~9+|T|XC08vKEusXLZ76iF3I$RUKG&|#S^YD=qcadNcCP*qCc}|mr|!G0xt$7^81e5TtZ+4Pe(D_ibFMWsiV{5FREB-r3dFjaJcj)I*tI%-``C5=6X|$VKw%)L3MNXhh!SwZsxUpByR$n5ap}M%ix;+u9ib&veN}gP;cLEM_yOAJT%NgDVut<m-B;)L=J<%9b21nNMoCI8C3RUne>GjXU#vKf|CHhDb$00Q52j8~6BL<7B4XMvCv*&3a~*u1tM8Izp`#H{)dU$-P9a7;2ZL2)SmaA9?GIVux;s1XvU-S=$(g9YATkXn6Dz(#c?-L?>*wCC-B<2?zdkd70hNi_B}UbK%5w{!uRd>ZRe9ZUfCB%ZRty$O86GYILqU<yT+fW^)D@w!Yp1IR$fGccO^o1e@0}Fl_<Y315|c5+3r7QiW!m*MFOxtQq+oH~q=IwFyn_%{P8D>i+orr@;-wX4yKhTdlKZj0r%<E<h^XYj&@fM5g;c~Qqma;b3b#j~5a{E>d;;d8!CYRu*PmN9E~GflH}yHxQC6q_D2ygHbk9M59l{i*HWV8MiU=7E{0P^3t||2XjBDL$KgAQ+qN1U2`Y8~)PWHcCr5siSn)#`W1|mw3;Lk4IlPoYa)tFejry>@SU8049N%uC`m0=i7#)+G6_?-G)YR|x-xUdP>MIu6I+H-~rL!#2hBYYIDl(MLBDi}?~1Pw*`b=57slc6h!ivRWX4u#>Xq%xQU1%{!*4Zd`yE{aEGv0BYBOshGlX{FV{U`edCLZW3WEfK1c7+I^WHM-(otetS#WlyL?q-*AXGVFa(r~9&*peX7nUAc*Km(Eom!tM^%shKt!CRS@{jVh6oWtpl0tmZ^cAZtaML{AMHmPs;ca99locIb(Nb|wuDB!{jZ9ynD?08qmNiE75A!P0!NG@6H6EnS$XLump4Xf3N_q#<b}k5kCu6nZd)984D)X;PAWE>s_f(!})X{N(AQnLb)O;PhbXG|9h-#MJNs;G)VpECeJXA}8yl(H@vAlg7v4^k8x@olaH8#KduWaF9692c`fjOj?F0G|Gti;GcBBU?GW0Zh%&yX=Du*(Z@pPLxI)+LXnL|nJ_yYBa6D=0tz6QfWd-E0#+um2Eb$)hRQ6Jk4zuYhXn!>L99-L%?2aGTxd!WM4<-_2PFp+7ZgekBp8_N0wc3rG)OSO@?6q-Xt0r)%4!%F9v&Ve9+~K)Nh}XYL{WJfK%!Bn1JVfz@dyd2LaLBoZ3<h6j4b&ayuIHJoA<U;f8X{32&1uK;!I#Bd`caR!>K+L*mJ={A|=MdaExz<;TlGJTr&5%UEkkqkT9EjPOCY8X|+!)t!A|Z8Zg%5*>C{icRv6FUU)nWTXTE9K6t@sHl2^;`3u5DL17jyRCRml#|*=Kh~cbMu};S|gaZHs00WZ%C>RUJ;xegFRaz?_=0dp9GwG7Z{p01;ZAMO)EzMs7^m-co0_3d9==P>0%=UVxL#FLmiqe9@1tx?u=tq`uZ>XwTNAa_`44}(2?Nj9@XSWw;{~6m2ivBweq8$h)aoU{6kPuKXwW+Iq=NCG3=cDbMt_Fs$7_{Yx8S00k#t@Ps>*+x`^1D6Qch_WYSr#%Q_^mx2#Y1IRFsK+2ubB@eA-XZM(z%H}&0sT*_@daH2IN9)YAtL#=2s|sluXnwWGH$eRni=Zqf<3!*Ax(z+X8aHy071QYODGLWNlHb`BW;tbY5GFHCFO2a~-jeV7<lKe{7QawakTt0tSl`i=n}(u74<-n6JT{j@0@xZy+AWLJ_Oq@W8d)vP}<DvjvC&XI^<Qbdh`e!Ztx71f?-tl%T?iPsIm)7~8>gHDHDfe2m=rF@tURhM<orA{xOm08K-ev0PA?WpHzBhxiI<NswfVM@=@SI{-5vf^tD^MKv+AM+Prg>(?(tl=`jF=AzHM!~FziwIGH$4C>|zM~8INq}z2ynBsb?xN&+OH+w*G2sm2?oKY#%^^iZg{DrBGA@|OzWZ<S9+#0Y(yi!kSeGgMOUHVfJ+KT|gQyZNvV9%GI=S|z`dbxDjk11?9E6`<;hV!__6f}VW-Fo(9Nidapr-(Y>_sUi%bc+-l?mS{J>WW01G^1cNQf~&IFf=mzLaVOf5v$ptwXNgx%}e6q03_sdJAVetR=QZTE%RbiS)3l3q*3XZI++tk8)%do4PpdmfgVR&x83O1vhEQUblxI;9o3O?D<f$onN~fzQ}I#p)S`2B6{^7kpPjROrPIc`hB0VTnj-)ZEO%42V;^E;aZJQ49Q|3*1!@|RqzK?qNeJ+@PH{}rlI2cbu|l8P6W&u$qXAJ+{1jM8i3LOIQjlE}4c|nc_`$8v(hGT6l1sX0Yc4Kph!wCMOHJA(h*^*!5F-Jr#tO*s{`!{`CAhq!&?8foQop9s5zfXID@FSh|IR>W8)C{2;vw?;YU>P(a|0mM#6>g~#3+O0dq}mjFCBpvC{1=i)CRV{yDgjf2h}R!0|+UTZirVP-FQ*z&a*CPPO;P6n!$&M`l%|^z7*0bHUmp{pr3a?S}sFQ4h}HH_@9aMQ;w;LL&q5cO6d<3V~35Z9def>rBTyC6D}*tKC`K#$&O2M_XCL&DOrH*tLTv(y|Jx?s2W0)Ke`k}>swj#@~p3MLGrh+y7g@Do{jt<3aZM>Pu5+gh+0&c#T7Nb>$S=oM;ziOg}tRh*m}3E_rw%~+!Z?&SEfRiNj+7<zkDN)jp|}9n*imApNGs)noDw5?1vvgFI3rlvIfjmm6LSjc7@rrT}O)9aXJ2(ZY;p!?3}MkEHCdC4E|reaihtn1?lZ_*fk7it6Ae;yWa2~Wc1nbF;~ILTqx>xsvw57@?fISa&D3NN7rHe40((GOZUC_$)(l{8(uh60)U-M<i)?9K+wUZ?}^4xXg-Ap9l72!>8!!l-o_D-Vb+(4j#m$T`LrL-Z<YR$LgM`upt&%3giFW+@SYjwmSu4r7?5g%p6tmEG}9&sq-EcfAmd*2(nPO+?RCnq;+AST&M9u!tV6)>^o0!DhN;~J%WQSxY2@XfX(hM|Rl)2Ob}Lu_bD7dS+!kkTzGbgHU*Q9lErhEDFA=McxxAMH%NvJ3-)nJ%GhYP*pv<lPz9N5b#0{H2NYQ?r^O>kVQY(jOGI}a9w#O|mBEu2OuoqhO+G7H}RSQ3zsP5SA1p29oAFl0Fa+3bHv)wM&Hp9^aS9!1zUueM%tED^K^D>jwTUw6I>r<Y$itZO+cBpC(O|O}^!wUTBYC^Qfe3_P^1CXToSwp__4;(dVdsQiL?fev>0TkT%N4P^Dq<+i^l5xp7ZK{t3)E^7~Qjx<V0LSl4!B&plIAoq!ZnjMmCs_BK5lO#6b2~tY+LhcCAbX*wJ(h45Zfh$jK$_vzOf<K(g7xxv{uoFe!;urQV_A?0rn~*1q%nO(E;&33%e70sf0P}z049+x5J|k!%BLzuK-m7tL*M>cxk1<sRY&cBrO)8Ip$j&$#rEsZ$thZF$$4R1Z`AZc{^+3RszW4Fn5mUgEE=o|o6P1O$oo>r4Ic|7Q7ppj6c$%WK{~K7^N2S28NVrU1bkZ~_=Q}4T|K$QT*U#`$+YqjfiNZxgSY<&IQ+`le1(JeIx{j%j6i>mu3Ijw<}F;y8tA%MOKsZvF50ECks`#oq=eX6DDF=lGV0{RDk#w|oEINpQh=%$uA~|CA?`!-t`O}^Dm5zmp5`uV2_U&BF(VqI+PAykF@`uw2vfKagjGuF)e1=yF2GfiF3H`NMww*5g&L#C(4*Srh#zZKz6mJC%5zhiI1#2Eps4Fu7nJ%43#{j!+e?iMutOv*oC=L@Luq9xzLBmqBW9=zFZGyv%v5#H)YRXp2Hah+_P+52(@6Ty*Xs(m)&$5Wn@PJ&okK8g((ykwO%Z`Ko#;#?Qn<*#2^cXtw^>)jH~z)q)S9YQg$s_mZX=iuL!7Od#@o@TurPM2d~a&jt1#*%o#FRP&{q)M$o8;i)mPq83@E;$uyDYcw<~zs7JrCa^cw&No5OmW*v__~JBOt(1y8_BEMjU;STNr_LXFeI^<>0nV$l}Kt&<zRC+G}&dCzgQ|4>VbZ>=3S?v&ZuI4i?0$Ku65PMdxbJI&FszYnG`gfC`SI|l;}777rM*vKd%-_VDj8fUG4UqD%#lyTR!kOn-T*kV#<)ixb)?1SlIHprq6>U*#unW1X1Y^&;|E;l)dHTsi?Y&tP&{Z_<7VYIdSlM<r0F9@MDR5*exl$MK)&&#Xi!M(<w;@HU#K5tG3&vk5?3kiFvleNte85lG2SU*`f{o&5OhJR_I%G^`1n}w~Io}ht^b}G^XzuO*eUjGzE6q5B8Th#o1b=LWi-pUPu+CEsCvzvtqAnF7wL4hwji6ZJm3@xP<BkykRZ(>G%2;gqedyVcyT)bU%@2&=V%3phY2)`l^3wOa^cu;e6S8XGH4Z3$bcF`hHg!6;;?>4;}B<dRCRF%R|u3M)%ihc`1slPE%<h5(#G{AED_=Q>bGFD<$(n6cj-&PTG*%6VI=IAu!mG9i3$Yg-=aT^Nh5k1GT2`YqMxkw2xVXgv#a<)V0`(vFIB2$=t*+<Q%85}qJA0m6P@`D|XCf1p{vO;CS3V2L!LMDBHv>{%&8R%U5TD+a9bUfy`$FXW6l=fLIXC3F16ijUHn3k{ta3A<)Q9n&~CrgwvFNLO7ih1T%H{c`sev-vHYL2!TXhh~dIzcdgIyYu(BTktip20Oc=z9|bvC;<l2832R{@>C+h8ecjzd`)h6#cg?K~Am+udJw8dw#Z`4;~mZxf|Hayr|}-fj{9<M!qu4N8{hcpf2!Y2zNYNZ+$7Z1%!&k8{B4Mjaf&XGRtiJ$9&t_pC;X}Vbs|E0zD>~VxmZX%n2xVF)2vdaXXk*j?j7p#9)%MD4cV|u>}y901eJS^WPqgt7<v_LOCk7e;{hYh{^<}nh<t8m-F^<f1e{P5Sim-*1Hyg$f-M{MCz$p>g~IVkp!4DVFvh?-!?<50_M~ad6DsLq9TUSSPwXXwu;=%x<@i{Saljwi=*JOwSwX3pHPzO#f&+NPaq2V<CGDYu4QxUfy~5mK@wj>FxxHsSo;=x?Pz2RfGHAC|63Khj%Nroz#@Ir34E7oLT=_q<*Gv!P`s(dH{g&O+;R9(^6x^}_42xvhP1$rnj9kD@B7&kS*6>A#uSjeGoQU6t<SQuJCYv@>m85$IF7~)a4<KiGxZ_{hxp!<Y>^;u?W`GAT<V|($@WTR?~xkb`sje#j&zGijFXm2bEM)*bU?&@HP1Derjrwth?rB(Vvqw9wSS~lwgz_n>|8Yb&U~St8~dtgSh*o>8lcfq8@eQ1$U(lV#fMP98PEorhP7c*n3D;ggG_&9RlTx5@DoackXSB6%;qAMsapv`2pE#`irjGLUM|+oSRv`ZNWETuH@T?wKvZ4ptJT8Ne<~6i)Z4k_UbS&6vSG$3aW_}j#}H4RWLvPcKd&EKt(!y*;?*PXEV<@f#vR7d<cu>H9uek##)Oua_(*G2c25`f5je9=Ek000!uG*$Qh&m!QhE@;DNHEy-beuC-WuNf`v>^|eLAI-%NVmIfIVNsBpq6v7I$N|r3L9*lGV}a7g)?QCkZ+Na0&vSW@gt+EldO)HoRdLMx5$rlmVrmDD$-Da8`AWDLg{aY>+jhWfJu;=5o~mdm;0^JPc(05c^~pVOh}S#iza-B2p!~>%!AsLdf_DD{XPfPZV%7AH;M#6-IS1uDX|Cn?wO-1BwJe<NL|Ie=0?PUR{!|7ULDv&$XyL-Ds#jgF~~t1PZ}QLKBA%C5CJhnAX6ObAdKhTJEFpVL96`^OpejlQZ9O)QJpzW&0`L!pO!0=KDRor=xjFl9aE1V-#W>9m_kTf`naOBodq7gwni0=%>)4AdICSKO2nQS=&{Arw|XR)R2ZOe{L0WHtx|B6a-5}X%#Vl)nAvhxj0$&8Xd&x>ku7}?KF49Zw1~~!v#YsdU439&r0PLwR;0`q0t0D%9nEuLC0?*oTiOKJ%ig8xli-BK0z&F0B@IZTPc5olinI#%dq9pOnS;>Wl&J9ZMHtJ6cv`VF7<^O#Ze901qFd_@9uK(b$AfKn|v`Hd5|%NN^N+hdWfB9+ZW}^3wk+~y?oPf2S1LHQM-zfZr-x%t7#dU6ZKkZh=*2dSs2PN1i`&p&kT#5=~y~2%}S(kWAN=9jZwe^c?86m5Vn8lC4^&mF<wI`yr>OL>$jm$;#!2S2~A=FFKT)as|b79NMifnkg&)xCCO%6f#6Y*dNB{5oX1U(oS|3VQ|*7)lasmf$sKMwVC(GCE`|WV9r;jR1=!_MCb2=L=zd;k&St3bK7du}T#HS%ib#5a4`i6@Igjb1h7}aqKphBr=LpMfki~Mz{Eh%?f-jSUnyVG0vmwd(2jvD2wEvi>2*?hKIN4aZby=^vE}@GBJ`%eA0{P&~nJX@}usn4nI{6Y{)s5u0;%pYKuRoFfqj=!tm~MrPZJfnhuB&A3e5r;uhbD;O72OlHLY_Z;>j#R58JC=|U-;NBKp7((O0gvL7e~4O4S8#0HY~7>(gYo|v$2}{s20(#>_1faj#uL+GSn?jftVLDOBCRKxVT9pH<~g^-0gQ2nRQP%&-;n2W=~bb45wDzfXG~8@gN}6F0%gl>92-w!M+B&R1^Cj=fuATw>khEI<8YP=(;uwpQ+vCj6T>Zg_Ub^@CQx$U!kYu0EVjoLl*A%#jEie5J(rx;fi-DAT7M)eY(3UIPQ5W-!u#IrMv^dviba@JKj2de?<W#`74M3^EX4d)MR?4il*P?L)X&ASu^F;hFi-jEw+z=w4?n>XCSr;*PgQJ3BvPm&2`n+B8pXLb$}s<psyYz7+@_|3`DI+m{0{p>#HpAdn16=gv7vJ5?ty%RyD7m#g(~O!U~)qJLPI0-5q?;R#*E7?Ec27d}DT;QMlq?ZQJ=^81aNrkp$oRYBgkfmn1V3#k2zO!Xv*f1u8kXluw7-8_}vlw$5Xdpeim~u{s2j5@Qp~lMk*Y+#hb|;@S=1L0k4%ls-*;Vy#O->m@|iHj93RZC1yj05JiaSct&u8DUvNLM*2%U93$p0)F2#oUn*;5U3_mtMJ@JjXYpP*`W2YydgOC6MCOvtV1LgbMSx#T}9Rb=n~%erU1G$@Tpy;Hg##l+Nz!479fDu<W_~usw=%T#X{A!0-Osy>MGlfwotU9XjJuY3$Cn0`B{%%^rX#{4wppyCU<#Z$Oa$>SG8Nbl<-AjGb6bo0^tJx4AI!&y1RfvFB&uhEXHzTxl0KZD0VapaQ%WPnc|8T5pI$ef&IW6(s$rwqtas&S#gIBEF!$@y3*wE7!x9PZ!JBA_mVz|0H;nX+OHF=9A@7aD}?dt8-|_aiL?^!T$t$6>0sF3%=3~xi`o=*Dz_6I$3r<9g3Ni3S~Qv;SLs(<J-|Yqm<T+0E8gI5kxrQcZ7vP9=w;C^Ab@TgN8ILmWRr6zgeqbKRjxY5Ft2|wRxt<h3xcmb@rMU(fV~8o2VQ5VUt&&I39xK+2@g`&?N$^EME)KYOIBu8cQs~lx+ayK60>ApL|`6n3IxIF@EgcopG6;a`G!l!hImcS)X9cX=&O^k@yYpH6iPxVfu1E5P99(Da1tgqQa5{%lV#Bx3i;TY-D<qo9|=~q^gi~DtK(Z)<`=C}e>Z)1Jc;KDM4Rgm!}BtXYd4W{K1<ciH?6^9=NqOH?6HO};ye6%ACdf{sUzK1rrEK{F|TH0#_+<&?-nCmi>Q|vQW;BsRoiYfeHf!`n$x&Fk>A>ULR?8$7>OFbQTMe9XRzPQjOr&ab5KmvR>5v$di26!GHH)-2@(A<4AV;3k3YvE8WKpkiO(k^*$`jnr5O1;MTe-b_9|Z<(HxHe;#WwLweJ;K;~WHW-2m-+x=_)MM{C8kn1WXyK1?pK+*-p;6&vLYBji?cLAwID>Do2yO`=e^>Jiag>{63F6auC7Y%u^PTU8}McMc2bcw9!%9qx~@6Y6s(30D7ypn{ZAN|{n25_A_m%OnIMN&ra!QULvOQh;|?+duu?lmGqhv{ox0Fe&AhvfX|5lrpZEqxEj<b{ofH3A&Fb;8?6vXFCx#@7{uGAPRA!P$AUaYx-PHRI;1b?adF|nad)}F7E)XLdiT<K!#(2*#uN{XO!;&IrwMq^!qm-jRH62xiWG`rECrdGO6!2e^;cBU#aw#k#^fSSw{Oz-8OTK-PPKcHteddIhZT<`nXZw`a3Q2UBC}AIfOi*>Xqlcl`rB*#GiZ?Ny5R9pGJ{rARzHxaKczrs>T36N5yEDdQ73VREOG_wF`Yqwx}o={FE#*K~ycwG<rwxDF<GqPy6m%X>7M#xlZOd`F+kPqf_f$JyyzA#wuBMGC83AcXSQm7s3EnTKEJyNxjgi7jlxn3%8HgeZnq+IP9`81f#+z2y)aZr;r|NIW)Aardsv&f=>jaUFB5bI!Cy8Kj8e{^&RUk7pLPGh0)TQ>mWBC&{&r?^|6di6l!WlhVhA!$13{b!pG}9&q}@?*IeFRL9`|$jai*NBl#7ZE;Z~sKy42o)ozJE{$j~cg>7?boi70&x(%J`i@_sdX9Wg`7ZfN`9F%kNvnCI;@7}%`)m<8uj8y0xCzi3WQ*sGfS%RwGWkp_&!!{$mS%wjwU;52rG7hEE-CkCAN&rUhNX@V^<9Q>h`s0dh?f6K6w(wn-4rN`p^Ef6~WgT?DU*a&&JI$)(PB%U&0Wm!JY7z>tXv|@V46l_2oKYoOqp}{-4mHVE;qO$a&1~|$-=Sx`?1yR`gq^wOQ0d)LFR2i4j@aw*cI*#$LNC__OxZLB@Z3NX)YS4-zypo&b=GIT0uL}gD8a=-Z6|#^ccejq#Ih73+K^g$6FhCs@#*SfEhfvAU?H2!r<ns&NjT!TelJA{9W68edv9>k)*E7<4X_))7Zm_kRg{DSZbPYRPCz2$R2%IwVwWnIxdm!x(1sMZcIYAj0Hq0u`p-@|FbaBGFwaBK96H8{k4!Haz=>CSB*|ctI~H;)R_qXV)#W6zI?eV0Ne-hj)>;7C%Vw%p=!1tj{yYGOo#5O$GLODov{slFF}eKy3@?BC6pH|7e3H}tk0?-81{#>@ncc3|m_ekGAGeeGQuJ>~l_y^zlLFH&UGQK3o{|YZ4Y$9rrw7oKRaY6&zBbG1iHSmqlwuj1+61X?YNT`tLz;v19hve)Ww>poE%b*2Nv9HeS+mTFgxy^>8p!KNPTu}7OjtGXTI|<$iwTE=R=)vAti&^LQ>j_|fi~hqO?&VZ#-OTACv6y7=@Tflhpvt??y3KeMiCx8AabcBSi>?XBvMD%8%u=AU9kzKx)Zf0RYF9vlyDO~4WOgNo(Bm9Nr>MV3~a<576Pwj&Dj=zxCO|mSDrq65Y(tM>RwrM5EI9U4na>}mTDRYwy-?2ur=VmLkrMqrRby59m$7)svAh+4+1t`i7AWmuJ91tc@t$kN1~mJErH+P2d~o*X&X7eVdLOxdqyvK!!SI3T?*Nzs;_nAw&oz1l2xx3b?`TPFeL`Lq|@5m#@6+DR(gXV0Pi>6o_}%RGP5VCl9D+4OO1oIwX`vuU-Lr2Wf?>dR5MX`S&ck89b*7w1%UY487U^0!pjmQbt>>1z9k^tie7ZYvW^N7e&Tq*7@TiZM3RVT=rn*;F<MuUVYjW5(C;bT@Mf&O&D_ypYEY><QkDqnMHv>D+Otoo>se0aAl8DwhTBT6X=r5Ztp$yOvy`Y?Xjp-8_TUZJQ#6r{?ubx97-PQ@ogNd&`u@rU`}Ryi@tEKgWikrh^*v+X%gSZU^%SOOYyWj3>m%|Xa0$D=0$SNhJ^;f*f0}^WbZEr^2DVGi<oSh}xTf<@A%)(e@@>-rTLLqlrUawYg<}Zk+Gag?es`>;A3)@{QlNOjefo4gFcSynt1rxYIh7z7xc_F*f77eIZlkbR><j`!ZQKf~nS%DKFX)uPo3!bCSBMt-)!ramrU!NPCW_k!*RAw<yhGNT$6I~{q$2<pQX>nn6?UOzWSh-N+zB869snNz!Bn8qV0s#-U~mZkH<C>&!L=A+mxZ_)zgug>={_$7A*~c`yL@x^8K)Xg+;Z2lux_Nh?j<jWHo~*_g$kv|kfwQ-jJ2YSDg@)tz%Y}x<ZWpi=kzf#Cl{9610mPKqAtUeH$35&i;YER^i`Kbo>WB_g1orq);<e@IH<CvjvL}I0tQc_t)#NFIfC#&#Z)MhYYebe1wq$>YVbpZwS}Di_4}f1W)lOhGMUw-<doppBe8{+ERvF?LHR-BXTl3@NXlj-@5Ah83sEK{zJ^5WEiC?kK-<vv6bg?m<6#qbKH{H2Drq&ZxwiBP&6S-cU^^#$fCddM<bB+T{8M$aGDlAkk}ANj${yWDhSjm7T0#X`Ay2nmh||Ir8b0ptAOIus9mvF%=nrod@bR7`S~sMaB=n&p>Mc;?oiQnwqaZ!n1epicHuZweC3&!wHVlCv#}8!jd`RAzKZ95FhgWow1;1StV^#V>LfVkRLEsuQ#T`=0PM+7gK|B*UL!XR0weEqQe>HqB2j<E%i3XR&hPXmbp2;YwG)Wnj%zgd-n%wNQ(U%WYZO`58HH2lc>D)!maA7r#3le;5AFd#%Lxj%6sDl|^Y<yvIfh17`qNweQQ+K*ef__hX+8Ym=(E?LloBBfmTdYG+ROOzq<aB!1lKli!b>*bSZp&!QUI%;KUuleaaKB}tz!o$`*!f!#(h+h^sY##yT9{AYYGZ*e;;--s8|{Pz<P`{aJ6Ks1ZVIByFW}L8Hvj+|XQR;o%Sr^jH0-zo&}N~H7Ql<E>n(kgal-}GGSoyAlDudW0B-AXAW-oUHF^8c8~X+dY*8s<LnW;f@Zg(y81fB++FG{fw*x|HdZ6tlYn`!9SEYKLWc4j#MG&(wacj2$Df=9|MQrW`+5ni&gSHAV+c`lXo9lyPTH+$!E~DM~dss<5WLOr-Ix<qR<^XrSEEG);!4m%z>mIye)w^ZGk`#*#pU-I6oOFD`ghlSQSsAi~uRT<MSJ%R?$}A3_^TpAK23=XP`Wk5*;P#BZ^cZwxFi`?G+Zp4qD7Js9D%E6xmGwU`-J<L~>w6pKY_HJ=s=4iVk8izkK#D!q06^Tv)Plxy%j&&Ua70}w9(F~)*COQkTm?3Kd^HzvIzIefSq1@|?Hw3l9aW~xM6Jq?(;6EW4|Rr4Jv7>PywIL_SfE*Etv@HM9kh)=Sdg!BT1(>vMF2{YN+Jm34Z$HLIj~)RL_U~_F6f6acqU=NvfMul>H_c8nh*@gI0EAx4crihNbg4~o5`(8kOTuz5}Ccijz+dNi|+`TjWL2)Lect;1P~@OkO5$W<^uMTY)0#YH-YhFT2y0OVxc#!n2D%E3^T&eeat3vKFh?HM$zmB1!bnyduA3W^(jK~eZM3b+#OnbZCG9x3E!Fq0J`bfNI(t3pXe*mV3t3RvKj4!z_n6-52S27Wl9g6MF6HEJ_@k41K~<~nND(CIsiKWH~=A}U~Pt<^`<U{MLbHHGW!i2p5pupCp*U>FGPqpsqGfg_7L^b#;mM-1I@Z7$!o+T@q{@TCcY_88%^6|K{I0t6k83M%=Iq!c81gD#7tj-<YnJa3AYJDqJ%#G7(W;cXn_jp6CMwuc81~nLirlA!pH~rHo14svK_Naq{SZ{=GL<C!YgXh$oyQh73$`@>3PPsR&LpqrC3hbS=v=?uA)uUQ-vp`v@ZdB)O<Zt1kFnl!3E9YGtEwf=B|+~NWquL8A3uVn?RXcj<exe6f6$me_Qv_$MpE`xaDqB-CQ&xC4_OPgFAjclhO!apn)_|!$d1jI)m_HVi+5b#E}va5y>D)W0j>kz{&wX2T|fCtgVEhVgk{mNMcRWM~Owv9^^V=<*tQ=NE8l+1~-SZjJ7EQQr&)Q=%NZFKGk+5o*80kLp}@#hjiE`H#RJo8r%71w*jz5O<}-c_H?N~7?J|+xfV$n%P><wK={q@_V+2Vh!`UjvA~gt>AxYOH@{1Vc<B2Ax9wki!GES7{YQVe|Fxd(|0~4e1g1Pa?#EM!Kzg9ytHfcvtHD!6_}4uj9qHqAx4Yt<S`gy7{5%vCfnL~u=!JcvhlFJ%Ipc_VN%S_if%NpWtp4^}{#}0a@w@wWH6eXFcOm&^s*qsx&vg2~rf~2LVcp<!!p;V7;hLqLzOvNrc{tWP_q1OA3a%F_HLo|@_3BdY)9<#=!&lmOn?g0&tEGqR6`>8+i0+PxIaQju^22-n-W%@;hru+}W+kmPwLNJa$@iXhsF{^@hTfWoTry1a?N%n&VoBPlzJ}12(H<6N%NBEne&N}!+{Q~cmky{|MBo4@R!*0{9%x|ODD+UfoJT<_Pj74`j29syFOaxs5t`ilW&(nISCGpscM3~N%Emv#+N0e<*@~XBkq`aM`W>qFUg$;QV){cT$APQod=-NJi#y+dVGkqATzG3zT#jH2_(CmE$9+;vOkKh)L{SwC&koF9nPHdqm2>1bhQ1|!s)EbY0d!jS)3MJFnrTDV`bbXLDmujgWR{Zi2M^4jQTDe9mcUt(45P@4{S)TM;N`fqEG?rD;M8oZF<*qZJ49ON3ERlhEq{X}JQFq&EYtzVFHW-Zi5AGr#t)E2QTrzdx>4sC2>zg0MT`V{zf{Y)m(RD|a~eiCyr}1gpn)EQL7#f(c^b35Cvh;%x)gsJfO>5`qYb{5gNLLb$)B`R?^v4D%@3Sh&e?J&C<U$TKmdNWU>1$iKNEy||C&O^LdVlg_?tfzWE7q*pSiF%rS%K}?}Ar?fxgJDOl5)a0JWB8Afj*~iQDax1@c}IyF<l%iXTLTzy`iGrkTJ81M|@b+fR#kl=WFag2ZF`)44?7hr1YOsKxZ@7-?pvH|M8~QBn$J@{$xMkNa)fP{ChGZs0vK^})zMi*fmJ=Ddvqsv$&vq2W5ewmYAMoetq?0)}UJI4eARe)sB6*IA$wykFuL<|qh~9>PCN%D>$f3Uyk&%6SXO$+XDYkCPe#Mev#<42s)=X@19O$p|Mz=99=VE&2+=d@Abq*CFlM3Ct7>qt(Wbg``(w%qWyuyFAj#RVV}cwtl@l<M_BYdfHvP8apL1e;OLDvXqTl(dk>V_C`hH>7WLjXK}*h8jTgXWHLZKK<Sefi6_y}EzZ};R(IOG_$mxaW-V7AgVC+Ua07l1&P<dvL#5W&rikt%H_f`wu~l7ZB4H<j8Myo|lQsQBbO{)u#5lzjw|_oFCc3<vg<7k2E@<XYk?Tiza!(2%$&#U{$sJd-WI7rFNAXrk-ohDx4rGifa<_^iq%$VY0Ibz8Q;An{gmovpCum@(sCs95TbZJ_nOP~<LJ`iJ6?y*TBg$e;A8WAV)E$%_!)?X=@DKqCi}u4_UV7>6CPw+nSQqkswVk)_^qfz5C*gLDBt*)vx@;(xS03kbV?;Fi$ZM{;_Xu&blsnFxpTW0&F0rmOn_I@n<6c8me1qYTHY=AWh>V^)eI|V6VpV}Qz}Qq3_W{RVwln5%8NZ}MD64E$pW=jx<vkGDH<{EbQ@Uq#sJ)pKeoT^2t+-PU_C9cP77;*WO>8qO|CTqXAV|z{ZX6rGs4QO7PzwL7ONDl&g%bfo2M8Y(C#;#@VJ(NQwCeP}R@GvyRhjD{gyg>Vk2CGDq<NZ93bSz44)G+OJLIW!e?@OgdXN#l$2xkx%7wvhTOY~8tpprl=So50;-sAQ{hn{Cdmm$+&e$Hsce@J<mB4%|>+FPcTJ|<M4p=4+jyxNe-ShnAJ`XWG-ma#&Wzo(nzBI9H#ooBnrM@|q0!~LT|8nO%-n=1wMcaJ`Y<dqkPv^$tum`vp{&LxFrpp6B2<Ww?<_~b`wcXK4&MS4DC$O~vg0UUc*PjTGtKt`|58xOYz&xRfuF1_-(VjjSZuQLS#pJlM6Ut2wN}=~U|1tLKxkmSxH8vXvIV}|X#goLbgy`=N5LK%IjULx%TM&Ao2>tU5$sE${qGC$8bOa%#n=kS5YL2H0qNZWu{TLeH7mTHXO1*=Hfm)VueenEjWA2V*&&&gQN(4aVqYcIWf2{typiH*$Meb8AW{GrQ`T(L;%AbpFR18`){xxM*t?fgN=G;VrGNV|(lUcL&EJpKun*$U63gT=SYuchNUvk8OwECbx^3s(zEouoy$fqQ#l$x)%n9Z(33y*Xel8{mhlf5;(2AiMHYePJ_7XfBF141STfowFK-9Xgfc8yiJmT#-8%U%J$n?OGVq(FDhFVBHV)>sqb2%B!%JLRaS!y(p6Z$L&;RUfu5o`|(wtc>)hT4G#tnmQdZQ6V>%@dIv0atNTU;0pOTu*}>98q^IbR<AGQ7Y*cI5p0nFnrZ+H44|bQBw=J5wF3a>1it{g0J;E`iXeR%Nj-AMei~lp1*&==X@nxmAp0^E(o3763z&#|4bdheBMCzzW}3uPr6g_mSUkT!lcmPkAv6kQQsqLOevn8+GxCd&LK{H`0TK))=@1iCeuKP<6r@J7nI)}-C&Zq$kJDIhWFf~${8`=@I3DT4j!ocqeWPO(QH@2h+#D4hL7`7o!tFm$8a0JUO=L<cO%PH5ObD9!!41V)RaYyDg^oJ@s-bO|>c$Bq5BtMk<dGEW)3XCgbqQ6kD8ee0XOWk%<^=h;8`sB7$&jFlk}|5EG3P<v4rBXdbC(<mK__3Tm+3_Q*ybP%OAM8ed%PUkDjHVf!w4tlXH%_Od38c^P?=`475wYxXqCj|z%iRVVsaZZ13ZFgxS@Mo8>3T1BV!BKFzq#ttN`<*D3LI^;HjzNkfgEy+3TnPQ)FK2AJ6mIRP2|@OxiimnozhIo$oYH=qT8%8N|^HOEt@B_|NT>j6F<8ZSq}Ylj=<p8k5r`G^e^G55JO7M@3Y6OgSHxxFRknti3hjjb{u)>h{V*JOR69`@ed=po5ZA6^)yn!@f8Z<&$fuhO#?IBSP~_OX`sYtM#IyQTBftM)Yk;ijq4cWRf$wg3P$|5-8ZYSj1U1CN$*;X)KZ{<{sT~x@;OAi=_0VA!?Z8Mzxzb47Wp@f(nzpR6p`MjCNAm%o0RSNAw{_Q#mSTEcs0gF}Y2Oyll7$m6^~<%Hv`Aso6S_*Cs49z%rI4N2=NVk~NZJ&^al|HN%o$Or6k+E_XyI-6l%j6tNtOj_WPwtLXCBea1H#l<-&`x^#%+dqXRL79d_>G%k)2Q0mr`E~SRa6zheg_bhv81uo*nYZk$>rl-v))A3q<Kb)Bq83W#fz_TRGI(t1vL5TF?x~Z%#VP>|ZV$T=gI8L6$mF7Q}5t?hHM32lLekTO1fL6Ylg|IX&Ayh9q$xNos!=*;VDD%7_WwhKSM5savhj*xBs4K7OgMttYFbhg$BibsM)dAxW<AThPh;R%^<D86?B+0M_SV=#u$^m4f<~27lyNQVq1RU|N(~%Q}XcEf0s{q((y{qFbj(`o_@$Wj0SJeb$g8eu%Kntxtc)#%fN2}?ACOq(GswPKE6D;#;{m5VX<tYW_|EC%|FvEp@)b$d;|1vb+Tbx~Ur*Npc09%cBD}`HXj`q43D4mI_>%gR+>Tr-xk;`ll)*J3h`axwKbNtxZMgw)kY7|j!2R=>2^6<CP2EbU7HL8mg7zz?xoX+*2og_XkMEz__#PB<|QKCcx&7@7};c`&DHCC<}5L0F8l7fvqwY_FBGvniX=*JPwo^>0QKO8p-5C?PcZ+Mw=xOUm}=wvu~xy0e9{(pY7=)>ivo}p19lJ=|(6N`EUG-v|L%`JIuW0IBR7#J2ZJHVC<K;xFX?!<nS?yRs>)T*cnWgKL9PcuqaGm90`f&IVzuZD91N5)ss5_6mNEH>s-hzH<UC&GSB>ph9O^)>TOAY_>Z9mX=KW?MK7Y2M}E?*_J&`3$()!ghZmo&ybnJ|N0Lrv4)y`~ruDGJ=ut|B^S!iqA21(KKH&_e)sdcZrIp>uaZHRL2Py_;G+0jyH`cgCw=;D2xOk+7Y3=hG&RZ0i(uB1SS_RRpNbC#kvp`$uPB)oo#Mg!}@3vJT=IaFB>TxssHY%1n42zt4O7DfC^E+sub`^ZFgwBY0IBnPmdR*5tAKwLKXzc8K2a?riYGfS}tTD0`+fjizY@C1X>n_gGraH8n{T;I=W>cJik#s`}*rEHciuabq0sNNBuHB;g~yxWDKSr6y(&1Flw9))ZIQn(@i*l%@_x?p8tZ5`keNd252CTGMwvHG{;vN@fdOZhl3h02dN5a1_Zt**~%NGx=&9dpmZgq$iOIOV2znMfkBM=hvaR`8zUh20nctqZom0_rw%s2kdYUC5T_ibJ#OQ(ME`=o<&?{+`Nt$Hf^UA{<)VxJ7(>&qzW|TP?hWosU|MQ;_{UTPw$C8bA6D#}?-Wunml_$S-FS}0d-l`zhdR@yTkfaL((|`tf+V#mu#$E&hNmTqb_-{6B$Srsm|df`m2ObUDRV)0#R*p-UE6%|PhGj(^{tM=n);vzD1re6F&H}N!`1~;fwGOm$2+=CnYYNWP;tzV+)(%&OIWV3=eZ_v3Ie6)qO;n&6REMA6V;TtedS-*@vVa}{{RYD0e!o=SpQScIFd;ns04v|fiw@-SsDnSZo?0?$52Hi?-T~#NQXUGq-z9))Bt<pr|&qaH7sJ+F1r@haBB9&4&0VM_1go|`;EVBKVyYBVilLY;-D}Yo=bg)1mlPm0W-}htGYvR016qIi|Bc?U{@ULRZ*(|->G1wQR>6lc*jU{G4wzo4Ieq-KfEfnt#8z1q8S-ZG_PNIDy`o^v|jsOl0+N!hBUf-=AL;asP_(?Jv1U#vTmpy1lxr^s7;%h3h;BfmV!yex`pkm7o1O_Z;Qw~pH?(xPvHUk>jWVnX_lGWw)>W&*IDe=y2qbOIl6Yz%W)YA-kQWhDP{?GD6Qd!pGB&qz+33ixZWFZ(h(t6EA-R4VQtoafIWdhFR&pRAKxUtnykahQ<)XR`C+w93-ve>pOgkNz%a2NnWf144dv<b1xofd8Rde>vDM~o0VQ>5@E$-()F@N8i7{HJX2Dy^qUXI_NI#ox!trXDLQ`>91VBYW{2G*ut}otJs#h%O%7JUI(sK(%O!yyln1si^fY}+&veT_7kIQ1#@J&3AH~UBic3K^kXP_s{k;35V!1mxpzE!xnoYv8l^zuB{lY|)CmL0n=rGRT~d$V-O1;kx*-uY%r#C~43P78-iL`35RA`RRmyGvGt`P03QZ^=h;Z=wkjWK|oVD<%+%KuvG-t5%R(8(ioaH&194EC6&;#(w{zJjKNccHk8T8At?e7VS5ykMEKH!J?|GUPz1Q|NaO>j&~EI<vtiAVWqP!v1n$=S>q*E;Y4S^5_u|%RgouNcW#!Q5v_eLk#Y>o>$?Y(6wZPQo$Kky-l++t%`8UR*#jWi{AQP?kH$KjG5>9n=B?PT8sg{h)&i>y;n>4G^KXkZAo$d9dl7!FIp78N-3Y1cfA=HA_y~p9sZn&ubpG#u2+kmeMTxJGw1m$<$f~Ed(_@vP)_S^Wl3>`cv!n0iuMLY}wA==PwPf=Rb2#e|n7O_7)|1Y`1nK2P6ujpLIn|iMx)uqrIcxWpJj<B9;6C>8b~A|=_P}{qt;TZg|DFV)D4ty@b*&t>OQ&SnKS(wI0W*Pe^9Y*ZbVxq*TzPdBR?MD@t6UxuFVaX7UXCZsHO=_qHLKlu_mKqIVK9d;E)ZKgys{_E3#UQh-j}9c?Lia!1uJAm=fM?TVDPMSO&Ivye76O6ZY@zvx}Cb8JGGZJIwQm1&mBn^>~=E51gp$czh{yFupL1Pey`_HU<z}^VbqYyNS51ynkp@(>}7##o+G<JRgycG5H^=;mMU_TeXd3zbjsKA4J+~LRnmS0<T-;;Y4zkPdh6BI9ckWNIc$xx%CIDLG;-2Zf!{05iU9Gcdcsj7XZ8$J96%}^<91SI2G7#)C^t3PIr*lt+;+2>D+Gx!K{kFkpn!*oOC5)uW;fITV*~}bm0%k{4^O?vB|M$g+srr7Dwe7i{;JO$&J>tM99UKuREAU**^S`hg^6_gTWW)wt`Ro`6!~V7L3e`7&4j3|XP0g+Zg~IDtpdVd!&|>#l02_|mIOPLhygTSkbAl@g}lC+vGaokox>0nicv#QKi9c>xKzsD$3hvU=tL<3=uH6l<3#wS!>}%X0h*?B65!cw))>xD3y$Bow*de^MvpC%q0C&D(>UyjQf;UkDN2Nyhgrc;Eh<F=+lqMl@#I3Rzlm#yg9|$&_9M0MQJB4vW-nZ?!GeOVmIBz$KNc?!GaC{NNJjmgz*uWQ-*d8P2NY0?6F)3@SY+u{!kB8|0fckuYUJ<=PB1ZUm0BBJkW0nOci-b33CCjFw(fB2k~ZYPO+U7@9z1xc6R^T@16)N?k;se>CwfRN<d<tH29SgbGsF4Me<+6T^)D>N87lM<<wFFTRRa92+a)Od3Fo%lkfr@Tw0bHpi#H0g4fsi;X<N*ixy_L|fM&hk-sFy@XtCn26Vc}Mj+#1v0u@<PHJm9x&9E6JX?AxB^9KV60`OSF$Z^v+qG@YJ#F*kwt*ki-?g@p2L(vT0q8AFCPtz07xW4+QBla6ij}X1P%5l47lr-BLASOMO?y7l<6F`{Db%|gz*p-5Qx?C-e=;AGL%s`5zJupb|xKt?6)RP3(?gQ*(&BY4t(4>=Oa7H=g{(GL0iqKf%1LM8%M0dD&-ETRa;aZ=h-KHKGS03O_8xS>wPQLr0iWV3<!}dBkTu4~VCn7XO^Ut6R>YE3%l@@nK4Tzs$8KL1-z^BkpAbvA|%ONF%PQDWJDX7ojF8Lr(lP}0PBfarznOU}3O!aAiFCtQl*D+-a+E-^W39K1G%!TS$LT*@~Hz`@eccG)4czuglMW#48d_iSPl*Zg|fn9Y1a20zQO$_s(L+YIC8v>FsU@3I9C@oncd7Z-e3xK3QMVj*9dHzvzqKd5=Ymk?F8WKNyQtng)&K61BA<dhMS_Z`&Mm951_c+!s2Y-`C8(mkelV%+eM7#6QX@U&j$pMR`RZduKTT$p=0l7yl$m1*1{;u2nH!us-3AN55mPnu}T1J2mNeV)PwaOnAn65J}l`d;w4WMs$Oh3rH6H#NUrrpXMm^ZIm9t?<f<=>qNa^v$x`mqVQGy^$|l(d1GY2n*f>yoJaTmSq3)8rE=!t?i9F$(cyPWQpEx;{l8$Rc+xc^+DaucfoccsBh4uEsNLRGFscVfsphOHLI02}iP78BKm%blaRrKmGHgeM&OmQZP7*6xMYvUi9V%XOsw>NR+rEu=o#hJGxzi7S<DxK5pU8l_qu{zmDSDuHRU|U#jIIG)CZC(c#qp@tww!o3;3%a$iJWy|7aWa>vB}2)s)g+5j3Wt$4ysmadi-p?LIX*b^?58fP*#y<(E`5~2}%!%4<81b>#-qQW0u)D!v&$kzudyU6QC)aZrYw9{@KwO?P$l_w;h9#oZEw=U#`qc8KH#vho>$naCqmhDO>V1wa5Hw4ZqsH2jpZ2o_$%?A6^<I@Byv<ctF2CedjK8c#z+3cZYJ^i7@7X(URhBWC|m8o__{4Wd-RPFHp`*&?q#5a`Z9tC40@=7{X1*X3xIK(3y@eT>vhE1#<i2H+fLwF|R{}-6cjU{Oh{)XZN5l(Kl;ew+_Wr3;U?~G!+iCH=P`CWN!Isz;>+JPJ(KOvH1eg0GE^dEYK`Ul2%bC9Mo?GZtiilue7`J!r5bz%g#5^qmiu_aL8QnKTrKbp&bwMsX6i@~>>CAz^NkihgydWzN(F~1YSP<Ws?#gpBG&Q_>7^yLPK?%|tNTIk7c1+=*B*4l38m{c-9?AOkP4E;V_^26$n4AozsV=~64o<@)!M?Xt!+5FYM$gYkIlz}IJ@kzr+Iv*g-gIntv{4UE$2*T*#vJZ!;_`w`Vt^kOaq~^dZL-!6*f7Jf>AtgA2C4PJUWhjMf+ysMdW4u|TjOl6f!fxa@0)tp<NO1gEtmrsK_09fw-oPyq2dIjLvTdweX~4O&RnNQ2zI)}kW3Xp=8^li>ePn2V7~&x%lA#9wcG$gZ^|e_r0T|YPmi@F>70>$OkmZy568!1E2}Zoh5{N0yaIM4!&*aFg@5FB=Dmj2GQz?`0vdtVP{q5B8$LNNChkbFtLEbEck*G0(q0E55p4PWxvNX}zfe=#3C@}%0076J)A|e0_2EoGU5c4fetw$JEndh`;NVxj%^F=Kd%ri<1&A}(w*!31<WA!gV8+e2oz9S@*kjZY?mfkyu*F$NTB2rX^H{{;SsGtj`gBPprMKVwT0*MJK!p4l9_7Tm)r>^~MEIQ5NpbQ1wgY<`XB>Gy~H$cjyG&1R89;%B4L&O^bI`_0KM9@r#xDA9B!&nGHFfwz14xkK?D2!Pffp2Y2vmq4FADUKShLi4Ni1p?0S-w@^vTvJ6WcTLMmR$MD8IMuwVVIh!0{Q~G0;U4ay41s|SLajzoR=7)L}L_*h1Vp>0_LHhh)j3^1BWT%;4lGTPC8HdI*$`CN7rEi5DyHZNM103obh`w$as<@$>1U4;7u!N0T|!_8fd`8wN<0asXiTL8?ifB5P5j+uo3;MD_7@=GipsWiKxa&%pM~rYLbcUNRHGbJ*g1KlGrAN;t}I0uVg!tF14M~=}L3LJz<(3ASj-VoaU+GXx4fmARH{n)BRFgWuC=TwUpjW9S{x_98@N@R$D8@E+NVjtq}|&Jh+mFMpT<VB1GUo!5<FC##akI-QD^B|ED=~I+^Y?$7<JUh)_I9FCyZ2h=>5<0tN^XB#-M-bUki-Q#KP=G><AdHZUjLdqHim5gZXs_~9<V3u;6J4i69u9-@v!ksFy%Ap#L;FkOtL2@euP8XN<lSE?>q2}>Nn5RuRs(`Hbo>mb2`NQ7kFyCF|e<O;YDnc$MmQ%}|5+6NC57&tJrS83{;rRx?05ELS^wzU*bQv@kTRI(9t>*Ili2oO3~%TM4MH}J^d`2Y6^0n|9hgARN)XG!U+@l&MfWHiv40SK?a0S^ubQhp#Hi%={Ka=jIBJVaBK5nw<@gIW_nF~Jex*8>!YepKMdKm;Z@GTuW*7(&EB_5T_@Ez4nm0Aq!n9v$Mwkq&xu&A3k72f=JOvu@G#qnaI@ueDRHaQjXeA`lXFTX9#15FsKWM^NF>7p?fx2xB-gIy@5F%p4bH<{yX79+oP#8d`bR`h;`E)K;9Ou8-QDzy~c4PZgrtLz9v7{m&PTo_ckn-in{J<tIkLS`Spvfd@3;0TRH#!vseJga`w8Kx?fT_y7eg5Mcn03l9<^)in>tq!a)S0XX0S5?}y@h(p>`RH|Mh?ABI1(R!)P(ydjZH{Uy1D&g!oif)ypsAd~E&5?wq$*otXj;poVuQb(rZN`*JlHWSnD$!b{==zkaROw_Tk7~`6yq?{$G)+;(UNgm#PZ!@BUF&$F0rfK)-%D?&g2H9MP*Sl&&pJhUC~s#5@+66)4SKO~s0Q26z-T5-zcVrlpO0}_nWt%6GS>5aMxPe;^#`+^D4o%xY3cmvAK#^|S?$KVlFc3ftg={5ds<%d)1lL;kgI9*LSmL?2T#py&L!pqju&D`OB`TipI3q2<sgTVk`6d=&;@dE<MI-pI~b=$J?P?o)AE{=c2r=z9I_VH7ukOYWxxzhMVbAkI^B~X1!@zfP{|>GC@8H-;5(+}d_o>gIJtPib|^atFI4y^L*BcWa#co!s(klCVj5%N@nOo+)Y2%=YH{v&X*?bwcubb;?dMaS)j>>IxYTrRZMiwp_~z)+>Ya(rf6<qwSkg^c^pse%<$|@O!o$jY4+jVff33f2;dL%2?u3;zuCl9z5?>3SbJ6ka%hS=mHJVqN@<J-`JJlU#9ZUL@@~QZAs_ankVDkQBv{P}i;Xiy(p1#rNUt%`z(f#1HGv+)ULdnt@uLOyenc1z=;c1$X*so<vE5dA3Ay)MkOBzRR98B^XCqj)A|9Q}hpv~JMO^Z|4+!&TRvD_jiff5EpJ6ZKM4rkLYB76^n>D({A<$9xdh(;kdiq>$ZEk2VIv+_YO&|sv6!>~-KQ_r$FGpy1S*(I}S)Rw_5gRf(CEU2lA#FM&AEX%UGWmj?Iqz02<FbCrWckVP}$J#ipar$ABu3(#Mf`xZg7)X`vONc<2FfCZthG&eA;U!+Rj(S<1u27ZyF5r`oWjQ%BP_?<JRXk@|kT)@fOHFP%+u~+!Gb6RmI1CpiCTa#O<1!Y-%Vb)kCo&nHmuxI7aht^6kk~5v+Q`=`p8n2$(-Q3-E%>rn!S@murp<G6QD}&bO9-W+rfnIiWh5LFyqBv(sOqY=&M6=Jq!XR2bYxg2KB3}y4ptsgfzc_h*SftivJ*l(rx<yB**+RokM8;8VC3$7YN{{MOp^46ZYelXiAC-@W+Rsnr#$9~iVPSA0i@#P^V|$C`)Z!fMLbOl->sJyP3o^@YZTJ4jHFO1FuEwkuCVchF$W=y!0!L9N3$J-&+F_@gihfG<DboKV|*^o@9)=ezqwVmMA1Mjc~?Angr|eolPcum<k#i!d6rHH+$Jwyg|Bl2E7&_;U*DeX=Qa;7!wKNg0yz57bm~6G11wDlhhrzDv7e<$U7M)s>kZG=poE;)PAa=}jUO9VMMC-Hbt*>rx`M-RJf59aYMks;CYn(@njv?uk*HI`hoJz^Cgb)LXzyKMu;hE&7T>cvyLgV)PfJ+e?kyLGG;4(=Vcl=)TYYwhm9MWNUxQ^B%Le8`!g}pDt)HjX%UJznmTgZagA}pOs_E^uOv6bE;_%X8EzLRMvS{8WAIe)y@2pcoI3Fuen$ycy$@5-RUupaW#i3wqG<C|d$t7bE`9zYTA}g`ttm{_mx1H*~Djd;$362}ROH{rGmDVBZ4*VBSDN>uAu6zjxnprS$KZA)nW+_8w5gXU-<O_JTd!1%q=>Y-9l>NZAX|46Ly(&?MohmtP5--H_$=53EY*6wi-Sj3rW0mH29)!8hXr+juW^>nI9SvHkUM@UkmNo|`>}8Uti6N$tjdQh&H60?)u~v^}l`wjwd10*ZUF$BbH{$AUr>F3Qqkl<DsQYl9?*5-tt3MUpP6wkzk(9|Ng@wykJb%K)3=@Z@m&O`4-qVz({6F?OC+u-z>=R3GitL>3q%`bAVN~Y>DMk}s+Y=c}`zA6xCLz8PHqHF;coCI2ONt`n?MUm4IMY}qE3K98?2HSn(ZdKvOGXSTC|yk^5-BD1y?(7(GW_)epVGKOsFOSk^ODDGvd<`q^(4=#p3|13C01)%^6ItmucTFJjO%&Oe(e+Eug7?f@;rS#1R4G_3m#y1QXYLi_E2zHNI%c>Xz-88NHV%3CM6`Uzx>2oe_79j1wjVu9TqW9^g_!!V#Wm1bR7c00Fj8Zf#rEDENcIDgt({L>3j(Fs84FD5I2FKZ|usDiNj(46xfNQCzwEhiweUo+u*6Vi^ex_Xs4To$*hg-G0)c9@Vx2q-Psv~xwb2Uw?YqA_?}DCT@ng|kw^@Bm?V44dJdxa291wAuAjoUG>6mMq*PT^J$&tiRRRYwFkEG6t06WtG(1nEa5jq6DDt~EO0;-w0WoM{nA~hO8?39%Tbm3^11(LoR2o=m8X%7tGXlATFS>gRt9q+esLq%lf{7YNYFga3DiSTo$!5cE4RS_gLr0v|8j03C=z#+W15ql=p1NJJYB6dO$dgDcLNYSyCNo--=n1ZP;U~a!JE(_jTH_MZ2}Pk#B%MHyP9$_bkv@64dC#&e%c_3ci<z1{67qtq+EziVl4KYe#Ol^n>#nLS>#jQMrzVrPU7~h*o@H5<L}HgJKCFV<CQ2%(K~4o}lb%4^L|WIfl1esKvFbOiZ6+7Fxvi3w)GVvA8naqbHAZ1s6jh|Cn)8oEQCTh{LxGaGHRZ{tNE&lghu#AR6<ToM+*b)Ki6g~zG$+-htBL%KZtP-LciMm8pe;DC6Wgx<fyB+WZ8#8<PrE2+yCBd8pUc}XO4B-6VY!kIM{at<;Z%*OS82LJ7l0S7t;8z+<Mm3?eKj4{X~LJYtJ96q)k*1Or$_5v>2w`qqz+|{;A?4$GN$+rr6j>8-^Dq*k6N~7la7MAG<{Kep^M4|)IRgQh!AR%XWd~mVKLNEKMm!B0hke})HJMBvnGH7(?9?yB9cyJBB?x0ld#DT<iiV9$`J*mY?h=Usf;oV3;+NKfB+yM004*s<Wx6W-<k+sXtQpL)j@QX@|{F^pqWS5m;)9gJ(rztc1Mr-xYw|tjEY|E$$uK>!tD=nWes2%pFZh(Es)9Ii#=rfJAxS>w=s-PM*|2(yXQEC;lENWuNaH55SJlL8}gaJaI=H1WqK@z(_RU1U8MPI^Vx27O~P2DBQY|AVQ@?dbrKgBPK81(07dzx2f)6xStk;Kgz(t6?YaxD9MmAEKl5{z497oYBEm!n-%!Plik|h8)kz?F52V~)8bf)6BwDVC>u3d@V9{1S8lhzXREb3cn+a=8|H<?}<Mo|zsn)Tou*QxH)O+Ns+zdDA(`tPDwe#j3{$O13y}owZD%d(dy{#ZLIavN6xPzX4=fxLP8Vg-|&qauAbPyh$W?=x?7Fs5w34PQOkd#lx&tnML8qgA|`szZ=Y*@(<nNXZNR0Z?d^kNq)Ln#b*+20f0cx+(-f`wDpLJ)<Ot8}JY=`$=jmz&HJ1$i!V@7h=M$xME|K*(C!rPj$KcLC~=69Vqmyqr2BS)95>UONPbRAU>0x@bvxgs^*>wwT;bC5MM#be|;6j1ZDrBx4J9&ZF=C4I)^sI~1)>6L`N5CfQCZIcUZIfV5bn$$IYgoxiYeykIC2GTYLJqC&W%sD`t1#9<8M{;QAf_VPR`gO->1#&mpxOKAPIVy7Zi$5J+cdg*LKiS(o@IesOOAQ=oT*RM{wwa4LR6TRg$`j8$(e@uui6wlczcd8?78d&s9&KWfAP_ZcHEU_6^<K<V($q7V;{AWRw%-lvSm_HGSy!dA}9d@>~&}j63VhT`dD?RW#ilo59C>HWrsI`&C8%{(-m}?<jf#WXn1h$x@CK}?)aJU&6fqx7yFw)Fmf@FuRdK2J?QCXh8pVq6x9K4&Yf5Rvb^e-x)20;_lI(C_~4%(Dkl6keJMPE&si1Q#Wb(0Xn027Qr;;x-bI&EE5`ijTKnn+#>ubK>Ga;YbA=A<m5n{7Q9OkH*osOK4b>?<K_lv_CEQXX(Qo?f$$j4J86agTstb6Z7bxlvpyF=D`hEvjoWQeE6<s+(N`lMG45Ykszk$!}d`Bg99A(66z?nLAC}0xgrt+l}$rmQrVx3Vu(tV1nppeX>9HF;JuHuM}4}eqiBrTBD(UCu%zeFA$Nqb39$Bd%{$3V`L&1CwxtDGTX~wNR6^18V5azhJuP)g$Zs}#JnvK%v-29MjF#9p$F%24@kPsHF-j-07NecCP`0zXOmTs$6z#m&1#*NX)3dPWz>_MwuIKp8k#F0XgCo~40BG@?vKb*(g%;MWW*u70rta&hmo+37(+3|)2cHpMHUvolH9Il%2lrHx)UtRXq^bH*Z&SA-vk?Y2&z}73+t$$qUW`3M`ov_WWKit(%@K*`a8Nw6=PH|thj7yd0L0Vnod@}7^<yU2T)A^T4U|uI{<nCWm>PYX-EKq{>j7*02vdh4dE$=de-tIrBuO(FImY*on4Yw#6eBEB;4$$QG>#(7cBnUUE_Jx$6-YyyC%n7C*`>=5MHy&@kq&7est-G=J_WhxSrggWIF6@H=2M+LO&&;c!|8yDSHP7v<c7>6)9k%O}uk~<G3N6-j^t-p0!eaAISQ-cM=xGVP+b4xN{!jx0G0DNwcV)T}sJr(<6XMeME3>ZWEChWcXxd;STH~*)Ft>a5kNiDc9^yzjOO3l`gcj{gkxaaH^hGAWX`RrXGSG)SI|lk8wAXwQWIFMxci2ZZm~NQZ9C}FguWtMXU}2F8Wp14(SL7ip@cYI?>($VcsZfVj0~JgHVEyjT~rEL|B&Sy{A>C`C4uuuL?Qk3VnNt`8fD#mnk(JqupyHJ65cX4?OkCAb>^ZA)u(C0oH7)V`z}lHl83|#Aq{DX+-7Q4yp18qf4vRyfaGPR^uTG#{_>e7A+^&yoEMkhp-6DDd@fMjxS8(aWPTSxFc}U;EELk7lY)+_ik?xW`v9nK*+c?A){cqX58)G@A2(#af}4BROb}3OrskW?>>*3(F7|oyOX6U#caGc9AMuF*$3|ZEV?n=(&8&&4no<Hcx8t_T#J2!DNj)+G^Fo>2q`Vb4GVgX0Tx{ygqA^{*FW{DQg||CswIhsiW5yb3-)1@*DHlbHxt;AER>~#n_JS1;dRXvR)cmkqDBr=R5yh}uTA#-kmvcg^imcXA-A6l1iA~P>>1hEgFXlCG;cd~Ok}FB>~*Oy4)yV!A00~8%^l`XJ!v8%4#xMZ$R5$ezE#7MJ7A4_B{b1eiG(I1m*lD(#$3;6iVV<)IGL^yNS3da@VnT$lE`y~DNgdS5gkKR9CJvH_Or^>uO$+(UywnVf*B}bDj<f+OUTiDUZtjc?KIm&T?l7&!(=WfG9Wy6JVTjT73dkO>-oo?BJ#tVc;BIAsVb0;+dq5ROU(TP)FDl*@U7q<QCv<T_if+xofqO(CP5*FG4!H0T^Jb(3V^J7TyJOBKzR;2F4lD7X$XAK+8<e=%1|ArQ%{kMjhjfLih%8TP5Wq?JWF(ieJ#)c*XetspqDvq9NCoYZ1#DE7XvN&(z`d^TKx$K59Qu6z1Lus`<tn2wq5slG&bj-3w7*JDgON^eWk#g<}n<)S%ll3&jm#ycm;70-8&G)q3Hu$hT|ZO3WdYu#lb27MTS|h-TWC1f3MnvnF%P{Zx;MgqkwIemvbd(*<wS=<C0`xrMmH{%>0c_TP9?PYI+B`w4|o`<R%UD=)^Dq6+ecb>a>To5^7WI8J*$3r;(>LUX&SIlf?;yOA`;W0=79t_8&ym;d?rmx)tsNLsiOZ&P^gN07LONrM%|zVY36Hw&?^kmo}jPDd=%1j$RLzyza#karmw$w7Mfve4DI(xKm=+MuU@@Ow%A4j2K)q=yeGA_j#Ocv6!I!gFvtR{7?kl7#l3czBqvPOwmS>O|I%nWs^}-k2DjFIgY!|?(lBy!PlUUSgcwg!70wNkdZ&F{Ym3rp3=a_zb$$byNlY?Xc*}yb3PO*FULEOyDMZv&i`I`{wh|m0CT?m{}{eUS}yp$9``2-1<8+uI9)KLD6&u`9nKtPp$&}=CiK+7y-1Nlfhs@))_??Ujvisgt5(K|?^7Mdrk(1qwhQCHu7>-iPBc4$p{tH~LErSISL{|&Hq;HR>_W-<mUzT|y&^0IQ7M&?=pHV#pD6_w(EgN3!4WEfk*~|rR#j~D>XhymEYZRor(@FQl(AKPuppfuRdid|!Sj^c;rkq06kpU??83qQ`{noRUpg>{np#);vtFq<S+%XYy2t5Om;Mj85Dbm|d7k=OdY&khwcNM_uAdNJY~RQs;L}&TV{?qkA-K2Yu|(a3lV$~jSI7XCGqV@0Y-6fe^EP|U+kh1@7%wMKGzJd?gQoO7zc-*sR7dgANjH#E584sdH{U4Sp2IhS{48NkGdAK>VMrGby`{ehv$qIpvUkwXgHy!S%*i7X0+z2*3?e3()d^nAt;9g-T9{cxibD^-W08FAb85`FGQUM(Tf<S{HssH+VxO?G*-T!I_oo|INWxSVQ^>HZeUH}a{39#D-|;}e3uBN`Bo+SHPAndybW=B|B5@G@b-_yeiy68`P@IJzOzdRDk?ADv%gwf%w&;~mfBh}_RfX2PC~D6(eG&ILO{|<Nvw<jKUvSMv*xd%;hb^_C4M}79#iu*a=#agrq2`X~xCt2o*^uPU2t491s)FBh?BYu7$SlY|=ZKjv{#tbdry`c(X%L*Remui+nYU$s^eMzN9CTT_<iy8$!!RM{PtKeV+uzIA%(XH+rf;YBv#tQ~A98a4a!x+bB;?GoJ*Rw5IUX{AV#S@VhdpyZ-`KRY@&{OegsDhcX;l04?*)PO6O4i{C{o8ol#BR+tvD7+I+H6)7|ZUUr~T!!5bx0yZ;&($PZ}ncFlZy%KV@t}CE)PuSZ{s|R)mdz&4hP;#gIm^!TdQ{(?`V`u>}B3Ctx3PdC<2ps#v(XyRRc>ZDSh^1K!mF<k8f~`_Jbcfe?-=IQx7wC%wcfo~N&<mL<FyDmp6yK9<-HTiR^2<>u&loyxiO!AHg<pCF<L#6ZaS>A)%_u$bQst)&27lL~mg<}C24%#e)FX7o;ptqK7d@_0twxm#<5yKC8o;k>8tGeL5R+WR}|JDXQAAqci;)cT;Oma~uD*m53oxU7JwPEEfD*fp;)HHK&r2=R=wjXncrva6N=RKBrOybCCY$CuGe?UQmh$Ru!p%F5mqm(e``Qc>_-9oLtd*o#0q7^E%^#RqAd?eOIi58P28MZKW)-(K-C{Qq)*rV4n54si?07QpaAlK$y3G?51lE@ptk(2E3s&pweJ3tc%tTx4(4)lC`cJNVM3BS`mESdju2xSt`C8T=$_k>dRJSjXE{3y=QUUIVtnKoAmu9N!AQ9qE**kZTVTYQUFFtAcXGpzMRzo0H8Q-9Gg%q})v^w&Xo3^t!hPrC0yUtTT!T>W4!RECGX&Qgvp-@|eVa*-)(zK^*+?<DH#4bpilD(%iJyLQ3*RN@_e5(*m&2CuAnNrU-0<EP-|E?TR;v<jhVd<{5M_>L|?TqNUqC8_5aq;VAoJ&>PXh%||La!|Yc;aVT_*xqFO36dJ2~S$Z<HgG`%bGJQ0FaAZ6OL{OaTC(acpKA2@Uu6h$cI7j}_VK?dK!ZBcU6^_6o@~XQ;PF!(7q82ZbUgW_pvDnI@$UEvTW)5@^r{dpkp{~JauWu5$$A+exSdC31Ooaf!x_X_$`$YwdUG^<0#2Oe((fPKxgsZbXp0Pxg6{-Z8V)@C{2%vJ9bdt`U-&LNS2(rFrVq_3cu^6MYUipH?D~ZJ_zOz>FIQ7tU3LsH0A&f!0CB|SmI<_%@gg+4etx;B}iGi!^@k}OroxL3FKb~wJLz$IKwIkX4%5qVHOMo7+LbjrXX&y6HtHc!lV(~lC0@yh|uStW4(2$fz-o58v-CsmS<^}r~YP~c};AH&M2O+7@xr>oE%o(ORqJ<N>FrH;#uO}0vh43cKGQG$u<^}-hRLL@O0T~he)HZ2UAn?Dg62N*=%Sc0WqCirB$y66-g=t!7y5}wzHJ>V{5}27DkJb`atYK<sW2;B3X4NM5z-Sk@W)*e-)q{{Q7Mt=KMjg;5An{{+8dC)lv>$>MfOTjQE-3Br9h}Ox>6FTqAoq(V<0iEWn~B3?vW<~=K7&gEIaUsEMV3{#miDH(m3~VQ<0T=yUowoxM^C)tBXlY-fHVOQ+nrZLVKbDY?!*vxvjKab%?mbp%;jAGAnjMX;B&`*2pr8YtNu9Ph^`LYxO>3@7RiZ*qEq0{dIakV-<r{391J9ZIDnpA7+ZFds31h;=}@}j_br2AGrVodvIH6>aOH*fHwfSRC{-k0!)^<r!Y=y0;}0lJH-R*1CDQ!GX_v($bAkq#LI33lR@2mMSpU-cK`jxr0zkkWGaFplw7_;yaZsiIZo<L6Q1Igf56l2lTK%1YX%13M>Jg;nC*A%GOZz@?lvi|l_Y~+Y65>xdzk-mTe2jIV5hPpXzqJ+cH`)fE8XGBRB9)7&Hc0Pa*~K1_49j6~+YDAZ4O*khxcd8gZxnp-w@PB{4^dtppaO^FO_WT|4B{F}(o&)v$@lf7aeagsSeOf5{O4I_$pc@Xh!w&iN3V_p$s_3byoCezeq!N>Fn_H4!YU%jLTXe=vMe6q8xZgZ>O0<&4{y9OM8nqU@VXUVMI6e8*qXn<UrwNv*UTl3BV`JOH(~BQKH7*>?WC{1c+DAiC=L>}MsK4m0yi)QPm_TMulNP{7u~uHXqWF=e_Y6e2M4I5EZJH*v1d8X{;A*KW%W5B;)|@&4N;7d&vqbC#4#%^A0!L6BquWXBKby**RFxU1`g~`$t<Tcj!g$Oe5+3LFNoWDN-|fCmsc^LsY^_ksTT&|0dN)JIAYB^uXx;Byw~wu4RGqpS8;AVYR}_t{2wKp@POC_5!quxB=@pvlIo=j=KteOI#ub`U%gj3pn{&{j!x>h7(EO0$6}ZeKEKYW1As@>g(Z!}8(9Pakjf5%!{9M5EOCtkR#VlTssz?2O{cg5C-fjG4;`;ZeJpUvrich(*5;azy=Dp_09m^daUvRFuV_Da&O+E`{n#OX=1Br!f5`=#X{e1Fvvj_Zh9MrEk-7n&M?H|DqSrlW&IpCZ&jt$&^IGkfNP7u@E&c0plSf`Mt}pjcM@VoDkn&c*E-&Ecc(P9~nG2q>*m*`?Qo?4<`XM=&6mup*DH9e==c}-V<(#n0;Oh;Fr<lYZ07>J;Gail33MgB6l#6X?FTG3NK4>PlR1GT=MthP#=hscYIijkM)qVeOX7?xY!t^^0th%c$26B-~yaFON+uSE=%v!$qyTRK-D_a7Z`SKWw;((#RQ(eO_RCW<#q4V8!(aP?vDU9a!_u<{R3iM-8A@(Zv)fI0K?fsINao&({rmWm8<zQo|hVl5?8DNjPWr};@tbJ~ufdICl360@vOlE6yzzq$q0aX3vL@_u;V=-4`f==1kGdTKXi&OOE+nD29detMJBxXL*v3z{lUr=gF(Db-l9Ool~=Qe2)9rYmC9t<`yNf8_Di(UANt;zU4mNK`FTD)VOuX9;K#c<Ug_|a!>U}-!xYl$?;OwSpPu8?Z3J|#=D_N7cfwCXh=UwE*&@kOXWHKOD6t1hZwz1!nmKs%p~l95(SV{i5ef^Via(J>Y>-vf}!@pT$=c8TDgl&34u4C4%ZrE<4FgZQH-gdToRPFKn%O?2qk`E3l}$L)5k1ppqmTDI`P^MO8WnxY04Yd#cbkQP7;gEF-q3#P$Vu|4c2++MczHcd4H+T{+c{**Ha=@!Afml<_0ya7@K{JOWfH#+KR`Gx&rRoDAmZ6sSvd&W#6nvoXFU$%#OdjA-GyVo=h4$?+3_wwNNB=**AkQ`0%RNtN!3A9@g%gU`l+QO%%L^gD5%>8uO%0C8C-RA)vE#OdLj=#iGkEF9M^p?Qz=S69A5!~ud&Dt}`5UccCodXa%@&G1MUwG<AiBYk*_XPL~Xr&OdDnKc>;uI}HIiY8LtA;a-qP0kVK-^Z)kv+p9Nj~{NThFja3$H#563uGKwJHM-YtlFJM}IvCWKiRhF<`7qzeaDW6bw*X>zmXBJjEP>Y9dfyV#~Rbju5bY*~Zl%`K^0O#*~)HF4l2)xs`>DBSf97(*2?!e0&O_p>7Am^sXFEC~IUYsRx-3-`If8$$F{TaWjA7#aUSoB_F`t^ACDgC86J)F=eI$Cek6zmk@70hZPVZ5L-IXyZL`s8*z!oA1+>v2F4)EgozhXs13+{pdKEvMMEi-#4^M6dvU1`g*JG&uC_543Y0>rAji#_E%KU^eGl>gV^lD(sOc2Jq7k^c;^EB|d^+krRanUkd*RjbFG5ES#^xOe*{Su>*)XE@WIR{Q?TVXj#u$<NIie2UE9QO6h_S5A*%Z%R0SA=Fy|e@32rNe@W$qxBSsh5D4(AuvEv9&VeYy5&vl00!h9RVaKdiyt@us8PM>h!GMzv}b$F}0>0SOlu;?lwaEUYiuK?&14jY-<Vq^#$Lg<iboo?ZTXip;;6-Vq}*i76IT@~3@-t^~@k`cF_GAKhdo(|qKz0B*2v(0iEVYEFw>54#X2(UYL4?JIdD_-rx)Ln%SF3Z2(#YpvWk@-N5V3R43Ou}<;oV3LHpk)qSG%3vZ~d^Gfalrts{oXy#uJF_(?*UE7ZVtO`=+ju_x-tD>k!t6U&7B+2;B*j3!zh{DnY~HoCMW?5t{0a6jTupU4PkKIRzRyYQrs;eT`>5~d#GiG<78INGvA;Woqj9UvNW>mkN9aPZF3gc;4G*|*j1#-z;aXDp8D4I+{u|}Mj@FTV9hd&+X9$B@K(1;Ann2)fY4nsULMt**t~^gx&1rkXbIt>dfF{nqi}voaaZdF%{`YhV%!y*r8e?0Sy$4bL&C?JFG%tBz3&BJdpE=}`xI?Ui7>E2k{f0=aFFD?@&Fz*^?iPiu8WY{VGW(`Uk$ef0G^QQT#ofZ0rUbY|Q(d%UkvKx~2%8Ssl4J*PCG&$|k}``|iIzcs>*ZXpy4R<{X?&vdTD0HG1IrY)=+!d9fFEgbn)d>lqY%W$j(ML;cwqb{ntWTZ2E77@f8>5k?7K9dN*1g6G{}&qu;TtbHA-y{%{!NRSp4H???dszmhaBwt#Wq-_SF{SKPphRpI*@|K!V$X+U2br_<5^*Tgwk7oZHi?mjxhDI@Fr0iu$PfV;}=VPi<a?)6D85qXUxgi!-*#DmIGNP3{8-EDRN6OK}2FeOp6*?r47s4@<-g@nk0_XjtvSpE24CuZjRF5<e$|gr}x@6t$FBDL(vU_IZ*pk#bI<dosJwVE*rLmuLB?RJx@r3jp@Dd}Ej6o?Rk2Qn3WBJ>tJi&H~7>4InB&v^pW!P?7PI`pIOQ5gO9@!5;xcdx9r(-r1AiLyO4EfvvAt+Xa8`?%lEsPx`|HTG)4^K7S3;Wi9Qgb9$(8OHg6tUSSq%k-(h)obw+0MgWgXU7(ec4Z|KW*gd(Ems4-TwbibF#SiGWWVH>F$#!LCy*tQ=%EM<OcY&?piHqggC^;&v3_(&d3dB5QWz($^ynh9Hi%_%eh1h9AvmE%6h#t_)O7|o14q-FaG5@g!eS|eG`0la;inemMVY4XH5+=+XK&HH7u!*+jhT2=(0t{-t5hXw8SgJWJ;)IjFe7VKLP;nU6?D_yEJoqz8#*2hKCXt<v$|Og4%P~`!NxSCKKCM<D(Bt@S14D?1&r>sMO?NuG`k-{WXI^R;GZ7L+VRB^@`7Q6+R9_fGR?*7C1@t4)DBQ`{MO~THc^{puS82x25`?i{32PCml^`-T2S0h3n<MbmyH=^t1!q6-C=VAsD8si+B|U*K1Pcc#roI`12n%1|xrPfpfi|`~L%ci{anuw+cZYo)6tMJP3PV}FG0FI?=3s-uk$Plq3Mtf!-c$cz-f$yO3G+1CMG}?7H$}Ut2%iWK5$)_$hlg(9D8hQsN47aZ+Yd9f)hGHe=aH}}Pw&9f74{afs+%>Bl+Sb971gQZ57lDwc}z+&Q4UN3ih-G~yy^Qh7+Fv;d02y&m#&qjimmDFz17bF54EO)bWFlTgvmJa`jqju$Z;_sT2=r#zcG#$Q3kzdAbGDHMT{n#%uT1K##f0=ec!Q$W!RtIQMMzaJtR{?Wg|$Q4d9eKT#;oV_^9x0-coL<{8H>yrC00Iw(~~w;n$Ed*W7CD<Y<(IZCmSWzqrtdi(M=~yjt!IV<L{&poZ`jO((Z1?5+boW@XmN6XZTBxkU+rVAC>+sNaP$Pr-Rdz%D7O7fQcYop834uEuQ@o;`+FZp}m=jwnbi_aVnZ9hcpV6q#N)rEw{8Emm^X4&56PJ;F+E4BUvuY+UX!BU)sRE_m5Uc5+=@>w<9<%5RP;eEqqZJMgq$k*JQWb^FNs>^2AF6OY|O==)HX5R$LBK~HBK4}QR@<J(pNpqk-{B`!W9UvS~xD`>}LAhc?KEzu(_LnKkn{~B{9W%;eS2NZUjlbX)9pXax;&Wyw8(GxTmFmiRv*v%D(irXDBwUSG?jVx+LJ$sbSuHTN}p0@vOoW-9YXz53O;oX2^)D1u0Lh;P<h=UN|)XS$rK@AO*^;|uBHcZ{m#P^YYXZE=ho}J69{7uLaeV5D~bAv)4O;BeZ!*LRimqiA0ODOSWtUPA@oz`G?mEa*wxkffLWhmY;i_C1)+8+S(BuRXO0w;}Z$c0>{@g5wLt1HvTopx?H83O}VuQC1dtz|?J2yK4VL1M^T85^Y7Hx?0e=hUf$Yj;||)Cx^)&X=z}=eme~phH?ay(y$`XySr8@+`paJc!uQdY?qdtJV4*bgg@S+x!JLPt!(1Zh!kew*en08V-!^B61?pSQL2b&ebmIf=N6^KO4z`&W1@tSA@f05-e4-q-JG;%UGQZhlhAnsPI|T3+hwZ+Z(HKeAA}m4ZZ0W{+2HOZL&4xqEuF?O8`O9r7WTrUaMW~6>M4}AP2EqGoaQr7IHAY9fTyCg%l!4Z(<vZLQ3H<*DM`-*1QpPG3adVIRsA3EgRT%CX+@e$Ju>6l=UFmcGu<abhuu*A2_A!dBF(31ZQYOM;RMmA&QJt{)a((i}a*QDe4BB^J?^+%jrnRe{c7RM2;WffB_P94^#_}MpYDJn-}Y%*c<G&8H-rMkGF>0vo*U2J|`rz2C=NtJTtLolgJT1S&(G7xM)-+M|94v{`e}Qn{b@Tlp`})Dg~4$2RxI$^tz9eh-P&S6#`n(eL`-6w!jEc=P$h`^N-Fta)|I7CuTudgJaPx(1sHU8RI!7F6fV={sFR(qym4;4?{!Fj6(C_ww)og!Gs)-A7`??gy7T-NfR7T;<FZ)rX;DIOoxEOe}tRXTvvxKH-A#A)wbi|eq8j!zGgqE{^Z<@M4Ude5kw8D0fZ&{x{Tg<u^oP97mx&U46jNZPGrbEQpl*_i~J}8qXL|KIihLntAKp_qE_PNldwYI_z`fr^O5q*LIM*j)qax$2jHwgYB(quvt*}eC83x})YX;dJE7p9*|fpvwmwc7(_~a|100&BVKzmTH)aQ*=rUSmV=b^4J>NMDl_2obgGZx;uT%S0H+QN691f{C4$hWb>0pcKK+P>l1Atb-=r;sr=-?tOaS$p1?v>BVd)_gh<c%J_R(Ll2HP#x^x4@pF7S3)fl$LY_W<GUhPZ4A2DR;;U!P>>7<QC^<P^$Yxhy}Vh`MH<gm8mXeGjtJP4s0?R*?Jl)PkFf(=vu@u3yB1A)DA3?0SOW5!f)nKkT7XOpE7KTM6@Vso;iX_V!z<1`F;F8qVoDM{7>*h!X;wMRKk~A4==a$Rz|32$SDE6gOOvm?$(J3uWwycHVfSF(mOZ`VhzP`p__FnMDCC&v_zy!Cf@FYn5_Tl{5(BgSGH}=T$5uJ0{Oi>!bAq8Q%GFfZ<0Q@+z&t}<qo^F{y?E*+6g(UsTP-sPLd&oVvvbouQvAkRfGf9AKNZKbwZR)P462B`wLLwfw@R1b;s2zHbM-HL`O!%)m546JP5v4Yd^qo6zBH2$IR%^uPT{k?ZpRV#7MM9EynH8Coe>7)tY=9pRyBk?uwR0h33x6%w&>hJ2ghfM%Z{topF)(6@L~U<!9}*1CRV`Hc?cH$G!o&#6Y3$;ZBlUDDn6LhCwCGKso`GgYizl^)i-KFf|KzKgy?CM0g~nJ3K#o+A?aX^2{+E%d=qtE*31I5(TQvn-pr}-B8V(#+N)(ajqE-(pmA*)%HtGpC?n}HlPwj!ojb~;ROsn3v%nU{%XHb&h%pxP}87|*$~rG#1$vfMicNC_>hsV{*!@FUW}gFLI5L^XWjMudypConx;60bCt)?=E)PY`hk^kn+`$?pTNLIuc<+!yHqg<nNxs>=g0lOEo~Ejr>)7cFS&+?OhCeSQpJ!>Tyr$I!IkMKZ*(xgZ58%W0{~Ea5xUmKd?_=nu{42YV=7BKm&54aQ5A)gjRt$6n1kO%so?j800XFmP;U!VdY!=-hj(X_zm}p&=yZ|W!f;yh#C5e~M{%0>Cpt<@EV6exGMrb%g(v|RlMGG-EpP?w7ku&r?bP^*DuXP5?9SBO-i8r=Cd9~*igmk=fM-IFB{w-L9o*X5qtX|mr(DB->BZ1MYNJ4{HHIcIJjj9D@Jb79e$%E$br9PlsmyO5AsIG*U*xJj-HzQ>j@qPQ1v8R%V1d(|IMr}i;gF1y5g>4d*RU8naqPr<gO*uLv$q{}PBjaN70lGb+b6ZIXqK8rCs68+I6q@I-SMg}gs2Vx)UXw60T_OgT!m#T61iwH8f`?tNUz+0J+nQYOA|GAduGjNgKmdAG3{9?gj-n}JOj*GiypKc8bdhNc$5g)x-JX5!j4>^w6Q<OT@9G=I)o?E5;gogbvglXo9qM<|7E?7xzKQ=qbU0olw>?wMXm7J&2s1M`$~r<*w%z!T=ftXP;86y!1PS>ikEE^B8(r&SgKB7RLPJ%kCp^6VR_i<oySs3QbH@kz_1w`ALG?DBl~5-1z-*YK-iqcKs&GuE%HbOoC*xDfudICPJOwMESvOk;qV9s&cz~6vblir9FKH6^VoUx&^Uffp2;cPgjxZTGV4n9nBE`~^<+pHWXureELX!Vq>l-B!aAt27Jv9gB;u8R9^`+rUEF5t6Q{h*5&S|DZ(PUCT8x6Uo``fNziUN3a84IY&3oK_$rfp3d+Cb$@I?y9ZX!lu$J*|O4{Qu;B7!fJcp=<bI*nm2v(B98O&}46KC(|ia9ud(Ec>*d0a59ht3zD{o^5wHqw6pMOprg=_Gqv-rAjvf=)rv4<8aJ&@1U|ptwnxusd-={eLG*hzbD$QJHl8E(YlR`1)QvxEHYZggQxTUvw&2V2kL=xhw<E3{9R~90x+jir%x|juH$3URl}C%Sn8B4h;T<a579L<GNu#Xc1Uj-=|ygb1VeRway;}E44#k$fQd8k0tM2o64tP4zNh7R{qpwRJXu0%p$mGDZ8hOPQXGKq1l9HIpn*GyVt`MV!8~66IL<fJBZc2&Idc)fFd3XY69`XaN$6ZX{BG`|UpqaCGEKs?qUy9|3kZ^i+)8+s{AerHYF4y{B5t4o4F8)%VYJEA3aQg!5<)yxGJWdkIJeAk`XaX2c5~(&<U`%)<n%(qk54BwEz@5sWLV~Xvk?7v9<I~A^g|YC-8+D-9UcS)H_rP%d`aPuhyv=6!4jU}E`mJJ?3{?%FHI7>myLyQ`+uzZ_5Z6cF*{<_EjuG^hJX#|{A0kJvxHYK-{Yoj#l?5MJ3117k+B4?xo!4`Gj9!8?vWLbNQ}Aj9(TkVBOI4zK5jJ%6A`OW-Zds<;>6Jxuwgh5xWq}$BDj<cp#U|;;}{p#(oTv=nY2_Df8={dVd-;^iRIYj)cG`UDiUK5iZvpeLC{bOaPf*+tGPbx)UTV*nZ4eaA@J?8*@Gqwx9^rdCDXVOHkI0JR`q6qvHND#O+%$%@M9?Dv@@^J#XP6tqkjah;rKr7TayTI#czUv6<u_!IP~cdTLp2^jZdSP&G+GL^v-T?*|+IgEOttfdFfH~oNPHLxA};T^9CC-rwfCXD8_)xepx<J4=4r_`Jyo?n3!_g2-pi-p0D&hFPTgk79aMa5C~X#^(dO&O812O5Ra?6fYlVAh2X+qmw+_e(q+Qwym&a<cAptr#~Wt7)uF~Ud<b{&h*uQAFr9>-S9)0TVirYU!Ie+gWPU3bG)6T<V7(LVN<5pGeumF%@?2g?V|5<G41E~X)D^SZof3R4B-s5o5WNyVb{I-M_?Wv3xD2Ar0WAq}*RK08Qm%pmAQ>>|4i}P{@PP=52`gxGcY`oZB25&J0-2nl>Q9VJ^`F2Ou%m@1g!q7!z;(m+aq9FRL7dioq00wIf=j>QaS7+)42ScOUL%Nq25_n#7<5H7w{=q<yDIdFyVZKE5CEbZ*p8~ED+cW^O~w5?Y2bo@PK%|5qE#O*8E?EOR4Nl6RHA`BGvMfOsp$bf6zR-PU(RRVH84#fa^w4IRxiRNz4c@3UJ?+4`409rJU>V~aL;YExjJ~@+OQmdKyFeNGcj<;jwqiEr<Qw@X~9;KH@!EdDlxfWcE+3@Nj+?_uOUj_e!@tw6<~mrHkP=UO7u)k-B9glN6g1N_~!|?8p?|1Ya3&r8GD`$@@Nfpv8}5_%4r0C7jJtQ>AQF&7%gS)=^Kt124sgdno~%1cpdx!QaM-&s3R8n?FY%9y*gvZ&0qq+v@ymC=ALpHSU4oTD+C(K2YLf_pW9PjIT{R{D)5qzH>c;jf{Q~JmmNW#{!w<huSPNi1`B^NR{YPB-1ca`NPa0eyvu6_SE{A1Ae@5XLj}9#=LrG_BCSqB$*MaoKQy^*v6z&Zhi_(&p?_tKxaP7p6nc=YdE776k(9EMa+JE;nJsxtQ6!<!?4&#k%9x|OA?gR%Yd}pzLh{#~X1YmshWM`=o4pcYd&e7M(CQBHsg&a_NMF_)=kJa%g>6i2+2JQ5fb;3w!HBn<W<(`Gig}q}&__<GH{r61m2g*qJ7zEBHxt~k7s>5EA>aeuF)W^Lks#o&IYA{>LxA{8O=U>_LfFY2v6Y3tOa}J=5f>AzXQKB_!2q+}S)71mlv34FSIH(g8i>R^fp#>^%o@_W)*z6y%FOtM$K4K^C=LX<@h{C&iIoNqoNAaGz?h+Z5at-#jG%U(VHe5CAXUcIeo?xRY#@x5@$(!%omJ*mfpOV|_E{SSB~iqTM1=OdsBI#k)$ZIN0W4q-1>Ed)*zA16YyE1}CuBhYVl;t$N||eA-%=z>-VbkN+EE+CohrhKkyivJ7Bb*~sjm<OO*G5^`o!p_Mx#W!1S1*cE!%zx8wbNJYxw&~(#zdCKlAd?r-JokFSJ%tPpqqQ;o&D`t-W&oZJ<W_`bkn{4NRT{v2}BzVV%4{8*R9=ST>RX(0~ZGIy^uLZAApw`KvB$qSA<x-#1kxO+RdLj_4glXq+z@?pbdGQw~>+3!>gg_z<ktnV_T>vvEHr<qk(>v2F|#OUkaukxjHw83Io#(<;p!C>_?+bw)jZZrCL|ef~)8IMb7mSBmd&9owii&=Iu4=p&nwF>+-4SE>bT3>kMj&@p8JzCvVd1sa)}afY{gT}H_M-kc7Gwu#T#<D^X7>~%ZYU;pf`-MZ5)lnUB*&l_qgH^IiPufO&GU^pI_4$@Waz(IC$N<m6LeKs73pn@^nhDtCjV)vc)agydXiZSu12gpA;xeon4%Z`amLBjc)4#9%RX?O-<Q7#7-m;=OVz$0zWwNMQ<Y_@_nmI7oSDR_X*{h2dExDOZqjA!yRYerJtNS2_aR~u1Md6W%(>MU6TeH7Y4KYnf{AcrH|T#q=uX`)L9Cz|3`==d%HWCh_yJNsozT81CZvD2pXb*;l70B9AG?`IQ5<H)l-l-eghtozrdq|LNz<6A>DhF!<tpvvtxz#A<(|E=3rDShlL?lnD(@s?~;$70!zuKABJ?;9Fzv-T>Vq^$634qkMEJNAAq1+Q@$Z3=}+gC_oMNSax@e(|wJgSQz-f>Z#nX$uM^)~10`fJ;yH>*eyx@Cq(6@Bp&rP>5F$T9Qw2V&o#Ag8vi*lkgV-a7aFb@`Wadi6TKjkbnIVoD^Iz<#mLlySPZ7mO*5l!~bi@2ReS$RwyP~wjUK5VuKTaFpAj$|HCemv#AUz6vomwm7gGl#A{>{^`Ha*3nG7=;nxI_2{3OK)aA~U-Su9X2%)21i2(n;4lCKUZq>gUMh*?z$5(&>+%|S^c7vG_abq^k@0#GPd2@*Zdb7`O73eUTOV}5(<b=4%&Dp`U!Uk~nd#LJ^x!q%oeKU8y_W^b8WXtG2Ve(p$3klNvGw&SU+=$-0aCgfdO#>d1)^BaKCYXQA8Z46CKat#@_6tCE^W2=T0HohC;5G@zCI+#oA!xLA?Ax980O%6XI{CAzytghj1Bk||40l2Uzp0nGoQjz}OQ$TuWGc<FvCz6tLE~%Ind6UiP;w!*>UB6@qd?zg(E_xW(qf_`j`Ea{KNi}@o&XtLV!9&v2Dbt(+M4mpGp%<Hat(N<qVmT3ewaK^vx>j0p4mViv(h_OutWg<b$&*57e^wDB{MA}GiztQaObJ~yq)wFy*pDBO>7}c)Jic|#R2Fx9ZjWAjF7XC@-~x9dKr_C6pg*Z2HWn3n4$nC^h%p6&`R%S{QQ=Vk5k0DEBWP$E3DG~DiuYy|LiRjdyq7+XVx1Kd8Xy4{L?{BC)8emd4%&0c`J=3J&qOZx?^V+dR&@lccYiF!2*pWZkxZGZ_q0sdM1sFo7>KXFbGy~uou*+Sc3|MeJbP%%5&bP!b$?_8q*nC<e%EkRLbK?DUp&6{A3WVtjOdCH-#G2|L%bki25Q`4Y>^a=%{Audeao)xk*Qs)XN7&!p1CUGQro9s-_=<MA6|=E$jw?45&zGFQTW_l}_6;I6IG%WNcxFrCR^PRN}3UgpF`b10ms-Opnxu3W6IqPek`b`<by>{iDJ-$zUiX%L?z*bpPVs^mGR1HjRw7Cio467wRSA;9(RVTh8OmtJk?*i$<5dx0egbn&t9RTv39Ec{ROi2SUNxs-hT{lF`gU-bn~UX&o#C4H3MY%{P<&2+(nV<{+-Wcb1*eI4t5C*Kf3-xZ90>=h`saSBa3F+GMc6X5!K}%BTqFG<E#m5!`j9yBkH;4+ktD%{+KF0s&(q&8Rt3hLtk)j_fG;wTv>L5)2gHVvam{$e)^=RVFYbOx~G?DU(wYFi1#G=}%HWT!6;SkcPncpIN|{prU?9CtB#S?XF0Vg9rpIY$oI5P_KFDy(%!!{Y`kY`kU7><ES>|d=!0tB^ZS(51yCcwil&u34madd>Y7{NO;H3;YfoLeOuH81>>}vii{AeN||qf=>=V`s8J`0y32M*=L{-=snXvEK})k!@qdKSZx8wzemOeK`=)4jq!Mh+N)3DYR9&ZFTe5=b9jAXGHXexfx<;&ei^JDYW*LWwb*6u9N>w9+8V&~>$>lKRR=VM4a&rSSi=TDlB1-X-AT3FVG;mi@H(kkIX?l|;9K8gR)x|?)65>FiVn@LoEQ**FqK>CIAY93>l@Mm2SwkxZgCzp4)^h+hyWt#X^S2C>j#>@rnZO{K8BJ%$pe*MD_xhYeywh*7@xn|4v6sF7q$ak)1w(&})_?!UQ%!CXG+n__8Qt#IA1*ifT*!vqJzU*0UtS0d08<E{@p398A7ZCQwhk_o9y~)1X+6u6Cw=@aQ`tngx5@a%WR33}XD75D^1KJ~&u{cP(?<Sth??^Nj;XTmj$t7X>`}K2zc*hZs6=HJXOC#k9HHp|sOP@b?453!*LC5-hA#{#a&nM_4+6|o)(VrjG<RaR5pv1D*X!U=4^#T7$!T62a^EG)Jf@Dy%*6e(Q9&961nY}<Zl;nfg~)<@<2p*2>v*B`=hD1`y>d(`#^a*AXcU)VP@8+REY8SqDA;>GvF=u4nc1qbld~?=)U2sLwn`r&3`FyPSKc!TQxa~J-*0cz0GtU$(Ny$aOlpn1C}xeMTXp#oi-2O0_pJ8}H^3zC=R?9rRIxaCfFY`mR1x%u^x-BEl=lYm(giJs5-glR=2a<k@d1q*kPH|c4IL)f3`-3X8nWT*T5z$Ce3{mM5h~LZ3`hzWJp7!H{qI#eObY`c3KQ9}_KSoRR7_e%gFUv)<7+KZ&WVpL>QoY*S`Xku#u`!RXzJsCtltt^y~cJ#BSU!PHbIlM371bGAPn>pm#lVViA;Xxu2~E&9c<I@REec03;7UGZr2#)@clXmaDh9Oi+y+^|A!cBgSF67!}FUTS}-|U81X4Q<3o!<)n(G&7%sWI_`WPRPOxOi&{0NA_nM=Z#C7sjlpj!p{BD1y7H_v#0EA~Xz^zfqVY7H@I8_3OB@lX=EEkr7;jhTXCJlkf#e94QXe}T|_{m8LsxC>drW-4Yy9s?{GKsa`7(6-49t#U<!HkL#x4Gy!xVOVVslyI22&JSKsev*8S?KiEaBBCWb;unFQls&1U2d9q+Ze?8hVV|GyCN!C*^tkpv5rsN4t)q3qb0HA$#0MbdekCagwBYEksS^q_=evSimgqL;b#{10Th3I4B5!aR`Y*wNOn5G34j105)MPhPW%ie)N4gn>0bwZ(Jv>0^`Pa7CVEQtV*t%&b#l~MGTG_WhfnMAN8r>SJ!x6&TddBm++gdAc8h@?>nmHJJsgZQ8BWgGeT2p{euR+#T9m*uW%mUB#pK+5gk=kLwx7~{T2kL;NYGmlWP~b7^NA`EPlF`U=!%M-n_T@8%VK#~$FhC0^y%?igsGI+<9p%sNJy}jChv`w7cVuE1hw<^&9C<}NWU}4E6yyGQ>GdnD;2~e>11;|%5?lzqMa;Sy%i3NfnG+JYjPICFupAv4_t!%$t4pYhfR^!D8fmCTAdOJKnbvOFNReG0~rgocgK`{PkPg}MO2!yB86mc>R4?;MBSsg<8RxMPc*U%#oJQ2p^KT^Zq2^Yoe$3i{dN*Met@d-JQ?u-%mLKZrx%5o>d}2==T?Tc$Es+K0+X3%z4d#SHKk(M*jw-e&6-OT2$!&sh#1J*jF^Ym$De0n&agDvZ{-^gDYVAzMtJuDX{JEykx}fJO`Kyt05sJh;sZmsa-KP&xjnGNGLDWQ{Wtn1)Pl!D2VBEYB*8^l#L9Xol7peiZa*;=%3~@R?j@}EXs$E-UL}lOXw?gNdj=Ejb+$GoOU2x`Y2Y%P+4Htl%Trru5{k!O&G1POdXD^;wk0Y9y70Mrl%jSV)2SHXPSl4u0Y2F-K}UQwQ&}zU{~EnYi`2X|3U9i+jON3N{@FGKW5&bberBq6pA$p33giPs4`2A|kQG+!d)II+x+-0Gj<_~yr_U3oG%NKW|9E!2^qKWla9-vpR2u@S>mVsEuxPTh0rPJb;+&_x2V)ro2JMGn(M|hJj4g_`xw$E6mK=-cJ;v<^{Ri7WI2UvRv;w^XOnOL0c^mD8H$bYeWhg-U)hIViXb?FVEe`<z3q=Sm5te0O#6XP%Fky-sVaU6ra5xYQ9EL~XG3A$_hAIhQVh{>VB`NN?Z8J}|&7Qf&&qs&9x2CSG&c5y6eRIsRwVAc;=DgD>yY}5J)!%71=gb_Lw;49x#Z+DED!2D@ySnB_1La?=&CNdBTb<phx~8uyWBbO9x#rESccpGK*4De#cILEw^Yy$MGxkmSw^wp=xGj4(KbbT2U!6T(cQw>}ZHdafGJ~#lFP6bwU*1l<*E7*yiO+4Zkpri};h{k>7X*I^FQHS(T+Ed4Mjwyg*t>0dAWC_mdd*c-m<u`p6@wNVA{-GA3BtuKOy_#Lt(U)8^h;p*2#cV2LTb=~pxCldOeg^9F@|=^j6xszR*r~7qNxGFF1y@bZ>*j9RS!roK#*VoK?8&J|5oSs=3du!otr~mXWfv!uVd=|?GMP$NCyc9qFh*8m;h!opvezZ3qY}pbG(_*Vw8tqruuMTcxhV-Rj(T1hFnx<^0Wa7>?VLHh$Am!8K&6d7tR-YzG%G0ZV&crTy!C#LU*MQRm&EQybBABO9PF|MPKml1;jO8s}#rFn{i`r=TPdiadA40F70vwKmeZ&j9NU@fS`vnckUV1v2?xg-8W4$u<ta$-PYYRWt!fc>wZ_(?`&PSe+6FOY-6r@YX!!hSv$wPz*x7{2HLx0W{#h=4LfgN9V4U4>$uRTJ~|L3lMIf~G<l{8#^7_P3^*w{SzuCfv5I*mxEauajn9HYxme3GVX^q=sPfSuLy|cEmk3`25tge$mwy-nJ(*0Sk7DidcrvpGnZ;~X;iSqXr_9E*>hV;R;>*P%D#diV9AGa?gvY}d{6?9ABB_Kzi?U3NXl&F70kBv=r9F6+Ctctwk&w_x3hu!INg)a5DS(onX^+Q~VL=or<gg^s6X8X1a3peYJXN8Y%tIKBMwq9-#)qZI=OLanEXXVllqze43P+P@L_$@tH7#J+ERM_KNa@sghcJ-xFkyfIl*gc;$&6{&0tqCDO6X(bA&r1^BsLx#ltN3U)a;fv80jp{3K3b)4IvW`6X~(RIlwqXW8+bqfPra%VcUU$4bb6%Vm*&m)Fevqt$?*gBc6hyB`BFH^Uo(8#6XPMdHa7gSwV!`Ro2;BuRe6M_SLq!Y0Vkq({aia^ep+Cna6pYHE-jE4X>&;TehK~@P^0-&0l63&Bx<$9_<YED29I0v!5yJRP_ySig-5Sm2E3<r|$Ed->xBAyN#xswhZUZX1h6CRbRkh#@beyLSymF$XLfVS+hQ{ZcjT?wsEYR4cio9un%(D*_P4G%Ut)y8^qRiYlybKp!wWvHfZ@U53lNTK2uOoEKn?DQY=GAR2XxACp#eL>6;PHZ8aK+!{Iz|COVq!pU-IAUYWW!RsC>oYBD(R0KsrT#hF5)qO5>%HbPx`I!IKSE#yYx;bFo60i1{kh=)zYgTscSAmU*Ik)V<e69yE}fD#eG4-TG-F{06Qc_hXNXQCOS5*j)f!XO>kOcs&l8E_Egu2%tpEM7=~@+rW64w!F(0w1ssyba1ju&_XY1jWLHIv8LeA)$e2_!!_%!IM6s&u9Ztlwg6$N#`Y$EWmft$?#0*>$mmp<`@&OnUF~L)W*`&{WgnkvfOsYTI<&^;A|}FHXVEB*g2;{0tf|0;qZDulQpTYz+qqr5~@KWf{zI#@epM$An#>J9vP#Nh)M<Ifl4K?5hD5^cR&Z)QcT6FkT^iCiHiZcIzZYcmxX~O3&Vn;0I;ZdKrnC^IB0?3FrbA4!GJQY362E>WLaDWV1U3!C1p)`c;NGx7`=p$X=Ax(C&PEEe|<Wy_R3}<8LfUN=!-oQl-GXgB5S%-v3VEcs#^}_p~W?+S^r;9kQTl-3kpsl*Fz%>Oj*|zJVq2Gl$W9!Gl(7sN+D({7F4`vVbG4wLy)B*X@D#ciw81#8Y87LF$X9ifq;NqRA#zJ>jP316$=(1#p1v{cv47!4Gncb01$<q4bU5bb{jm55JM;w3O!MXW08=gpy24h{c)%#^C6-nwlbN4zZQ4#r7IXZ@<NXXqc)|6uPUX4d>t1SztrRLczj`dSep_qEO<Q=CuBT}gQGjS)Cc3TD<qQwAaGDrqm$35lo29lfi9qk4Gj#@>x?V}Y>13Tm=#bWqYY*07^#d>JU}QOAO(+sb?K`plu{7mp<pP@oS2k+HUlW&<OEMlOwgocl}LziuujD^WCPRdRZ?wsE{y8z4zqkr`${e5tA?1)6=b?(mRCZCniN0<mF6X-U@%6qEJzCKc`{!jB1nlO6h0p!9u`zwY!UyM8an<VJOn68seEQ#Pl{l{U6+jV>4`L+2(wV!eT3;HFt=X9B)#=UzjmnuG2o_JB;hIaD0I+AqS>|BS?#o2c6Cj6xgEdL4^bf_3Ly+#GP(#H4->*_dKgg%ico1qYD^l7<Gn?~abeLAVj}X37?QuTq=Z>aK}A8&$NTuGyk?}n1v^So2aGmKG$zOwtx%@U2PZf{>5uJ}?o!rXsF)~@%;*x6*e_;El0_0>N2Ojh(-ebI=opdCu9bdODTb@5YvU=#BxDvKOr47+AhPL#2@JKh+fB#bwq0GevukJmRA&0hT-mE*?e*5%wjIlM=UTgOR@R%JjBzqYM&0i3b=zLKS##!=>g&&zUz>HZ_r}`4)8=wt8FR_a*)!SOdMmfK{dK?pjkQ@>`mV#qt+8jl%&p^W%UC{herhjIZpYZ2|6M-IO~<ZV|2N$k|1!H}%-qbIu5a_Q^E<}u@0{w}(mfrwjC01?Jaai!*Dv?JYPa_0{+!F~^F5hsx-45hXR2eZ(N{SS*s0lBk`fzGF84Qf$<F;Ootx9O=2q9<>8ozJ|J9vyW2WvJbLQWexz*E~yKMH(n6<{*w`0}Sbj~@a{?4`3cI=+t(q(JCO;ulWou<2mkDl&rT{C~D<2o4`EMqg;I~eY>Nwn3?zyLXjbv8&OYj1wWc$2YrzuJz@x%)3`UT$B;y0=+dm0N4)%Z&G(m6vTdGjIQ7E&Z3*?dvCR>u$~7&f0VHRNc-_m(kJG$KZ6df)ex$Gz1yjgSIQexF|9j>1dRISWBm#p=`-0&x696e{(0&nEmgr`*-Ko+3q=R@lz92)nED21UK{P3A%MXL2V5J#WnM$PFM14YwGMS7jyq@jVWuY00TB)ga<AbiD@m%2%o|U<F!j|xi+_0VUAD}N`NFv!+}s}u~1x;NNQ#tQz)dS*WoTIGd+xSKynFLu-=j!kZeY(kc6gDZse;>?;<3<P)A2c)G3nmE&%8lWvC5&ucPxqL>-ct5vWv^>$Hpr001BW19BK39FT`ZLWwvIqde_CM59X)$j^hb2rU$;coO0u%pik+0R(1%WH3Pj0t@u<QUzmj<hLFJrD_|UfPha?ztf)O6AU3Fxaam8y~z#H8yYc_0A<xM<uyQfF)>S-41*0wA@DbmQ8I!8^*>?_co0HPxZdMPGdmQ?#Zn)w5_Jj#I$oxrgnF63Mq~Zflo>a-HcyWjUSWLY{+Iv|2yli1M+ia%1Hf{Tq+g6e(<?VQ|Jw+xAbU*V1kzNvl;0gNHik_=^wvUja{$5{jCX6==cd1D0h>t*vh2lKN-It^m;05je`2~{V~-{0n2NWoVJ|LqQ;!Xqy~LPHHr7PSlfjeED}XN2#25jaA6|HNs)Gi68sAiaQQceaA^=33f4b=cJP=%2!%a^1fRFycT_a~H3ONlcgZ?LfOJmJ)rWaR?x{wEC`8^j6C<m7uw|ct3d)uG1d}=gA6J$?A=|Vi!We*f1h0RpOSHJYiZePiKo)o6Y{{e9QAKjkq%(E;4KS->m?ws>x9RQ8CBklfI2d-R?L^mqviB`o|P5F;Lv>WPrbz_`CkNSV!^rvutd#oPvS1hgD^z4*=2b@LfGD&GgokdiloxsG%Jv#%!E?*L19K$P)4v+u0OACnifL<q@4yV69LMgEl{r|h|0hZF0mV=a=?Y}cu8;Iv!G@$NGi>m;o<hc<lM?bOIsKKO-tY@!pI{kPcjT}IzZ?^RCO>@cKbT<+{re|ngt@T_zEiMSgFVI*~fmFI)Qc|1hpKLpEzJ})ONkY|#DT@iTMDZYP8Q+0z&AUn2$zRdV>RU;I<}-G*c`E_CaMZHimPl|CG>s|YhM}5kd`naB8T*%}fMaGy6O+ycPIMp)))m|E%xJLKl7=S3D?1n%aUfu6Znmame9BH_Bxx*N)}nkXewYgdsm(VrES1#es&WD-f0>X#|9n=OPB9Gt5YA?X=N?&*L_i;b7o5~I+nNPbv`hq8K&af|bGrt?hTOae0M?z<GC<oMS^V`RqFa0fAD*u?<J#=gbrxCv&p!N@j{o9zu!c(Eb+FgN!47Y*_fW$^mJAfk&kK|xkykz#dKcV)KH+YulW?&Z2RMk5m^tzL>1W&bW&u;pg1(631S^3?2pI&kHO7lfCgZfAVS=xC0_O*9Z~9Y$uLG(s(r6->Jms50tKzG}7pBys<oi}<LK*rzxZ~zB6(}X3SDY|sZ)wcaPznJQTr>Fg#c>Nc!WWf33KMf!GX9M|=I75)GEeBSf}~1PLH{6zS{;oPo3c$_jkOfEPI%ZQ;WIpUj)y+PW+3zJ&&y`J-!h`IOm61cH*Q#8fL1j#4*8~tMfN_ZT<-~WN>()F$^~@NGI%O?7n<gNYRSyQ_MC>K#2QRh#y$JkQoiQ`x|+N{xV;ImPo9yr?xDV$R&?eIMjzJ?_<i<^e-kpORZxLY2t+impH(rQaOHLsj{0ct&D=!%l(c2!`$a|aeaXVd;1D2){KjQFU`E=+t1q6|1+lu|UA}k~Rum*b!Iz&!r3>+)*8LhAzxf?W=zsu9k_I<@qa|?D(e0@QnuX=gn3w;FJ%=nNhrJ2m-VAA!EO-%FDHSCSgBD&%t6))PEn3c0oqX`7e)DArMs)i9M}>77S!tdn@<YoAm0jqLyTRJGYu0*%oXCV_epc~n<Ohn)q+&H=)V-6xV)GS!|2<>^MO<XIf;PgE2$#ABDOd_lDYL|as9rQG$Td9oLV~QaA3lT#BX2+;Z0)X(c=>nnrR_*HYa6Lu&v<;Gu{p)CntC#2qk#A+3Z;;=l&B)xKG2fpDxu_G-6=@~mQi7}!5<!!QDM12eh{h5<b}J~{&MG<7H5s0|IuFmk;i#U#1qHmSQw0Nzw(U{nA47>5Y;$6o%+>T?^MES_mm5@)EeexSRsj~qN+nyC1C_~lYq&1L%5cIoed1Hm_?O<2{t^gMeFDt5lzUrr7@K6!B^bqm)X~mFyIsqIJ&~iX9}GUq9a%8Pj(Pz4_}Tlnatsxe5@9s890HxA9-}%&KW*0Vt0M4tdutpKrg7$^5IWtC|&0hWs_zyR)!7aB*y4VnW!ZAEi8x+BfW66nApNd1rYI9Z-w9ryF{OhS)<AH2xcXt-O?FUU_Ct3!e}B3EUubbb47g;O%r>uh&p(OpR(N8pY6P9>#?vj+h_QzX<Pnb)2v@3s>n$w=kH2NKr1lDNe{X-371t(ElEcrBf<e`MT!R!BfA|Ps4sUcVndoaG|&t>Z-dsB9(gGHA|%_5a=IX%WfgT^Up4SGhN*cu4M2dHduiO!8iWFdKLSUsRIHKc!bD>S<NIOXm9coxVr9Xlk}n#{1cF^?^5NVmtB&K-x^*x6KfK64nm3>;$V;i77iK4R&rdSN#zX-%?u~^3F?9c-E0svmPJXOly_v>or^4YvlxhpMhq4OhsfcS7|AcovK|_}8`65;8s$rpRv4qj+uR`|GnZ*SemxZGZF|~q_(ca;oJ)V37{l>Am<JrX5b8fRP4W&8aXQ@sy61Z|~RI|g9;xW*`+(ppmdL0OxEk90-u(yLE;*_TCh{G0^()&!`RNRY9%C7@Oxn?AK!P}(Gmo!5HKsQkfH~{D9e-Tl`2H4o7H^AuT5=PM2TnmwPhehm!GHyC)tXTu!Fx1kFmKr)_>dpTzfE0M+C^Rlea!cMQex;4Sq-eqLu(}b5jv#n(1Sl6$G&}2LKIx*m4M?Fk;etiwo9MQhllD^vb^t_RZv}27vuFF<jPghupZPhdN+!ewCZ_V0f(y_$jP#JK>PXuVA+EBsi!=;_aZltv=ox@IX${&)c8fpl)A#OHeQeZV_>7AD+BkKf68@Ut956#-(Ms-oga<Z*Hg_^98e&4@4nu_!YEjChBBOzic~s1~xISxYWa3MoSImbx!6Fb9%m(68@n<odfC^meM*Db&Wn3G^`qPOt@9^4tzm$ppMu1QN?Ohf9ok9jd@WEZP@E%1DxtWNi(lWJ|6Y>bvOC?^$Aff2=ES2vO>ULY=8^k~s(rhdh7teOhGk91!+w-O8KR7n_Z8<C>!ErjSLM3Ek6aB^Ry%jt!$>BM6-KL2LHN6EjQuSLi>p1mid_U!*dD_GbL}bzu!F37R|Aq+gI@#~-sXEqii6D;AIuf9!dpgu*=Tob3C}LIri<*iz=6k9m)?WsHlvHaOHqa`*sB1?H9$*03ha%ZLrOhz%5l$bBt)hLQ+kAh2kjO3t3Gc?7dPUg>Q`{d0aCrkFyNfS#AAaQ#C2lfe-2_M<yhmX5s>R?1+BloWQo%}PLUT2Tn|JO+aT<4{ZJ?Gus6fJaOoX<nnVOqqI7W1+KD1`$BdrlleVxcl8WW7ULoA((he!RXdkuC`mm{LQ<|piG^=ac{Q34Q&Hc%WoB&zbiPz1^6$OiNp%~<LeA>#KAfOJAUTWwFhGlGjj(5_QPs4L|>I>Gr-6>}Ja&MmUS<deMWAdp8VCGBmoaBNCj>s(%mF4KvbbgV{=G2^z84pRR&zo^R3a@PVfPj|x;q+}$P%W2cXa|Zs})*nP65Bm@whPe>{->)nhztI)^uY(zyI@4eZfz9nlVuNPkxDwmJeeDdc7Rqph=JWiypz$dXeIZyQIt9+ulgJumP%2jt$m)7;+p(r_G#NXK*l-wDNuE7$)kp9{CCfspDwQ3r>jx1>R~3u*DXAfVmSfPF`3$uxR*t%Mo}n)|pj47pbw1ixi33@kk%BWdGtgWWz>KUQL9JzBL4?eo50xHtD>~Sb)4aSmS={mh@h8|g;;Chlnj@-#EBagdRC&~mmSSFF)5D>GBFlbZEb9FFkVIymYlJ))52Kq^oUk;!izxov*PSsqLl%~HPt5HKNH-<s`fdj-3AZd`D2bGK#ROoZv7b`Xt_zl<tEsveQ^pP&GF0&3%SQ#nI$6V6SQ)-cC1M#nKr=_j<RrJtJdXqc9`ix1w%27Buf!?1<l&dp-bTj3p8m4&up88Jc-QllE)WH^E~{tL>vQAmJtJ;+BGGT&aDsAu)ThBL*>yv135Dz&gEnlGI%A~od9y8VQACh~#n1USjBBzRcmk1cV#Dq~C^X@#MgA@i9QXi~r)moc*rvxd{?QGplaq;odb$CG@*FB=rOM2O0ANGP-`}%b^3!M>WGLfeOn<SUE>-KgJwuA>I#1e#<`adM*Qy@CMJtVoD`cj-)TuXYEn7z*6b&#mG(=bXn3zDZT~=2(u`+0KuoXy9_?8N=bR?*_Q*MBW6UKK}Sf8@);bcs%)U7EH(N9Wj4_g>5YP%~ymNu>Gp#77JW}^n6Ry(>iKj86^ba4KOVr!nrrc?qGo{lyMCs@%t%+HpnPJZW7u|i3<N6*BvR04ZwM^hA(-7HIlBdVo*8j90X8m!cej?pWK?t+UXaY7z(n~4EI6^wZo>3628+<i<rHQ+PteZ+s?drov8k9lJiCcV+1v^vOE?rbJWgE6iD>izzONH3Omg3eaF1%}KiM`M0Ohe>|ea$eGhlt=Tp^)O!{CNT&C9Yz{JpqOR=5gQLSd*5N7khJ>L50Om_Xw2kRla^R`I$lWLK9Q(Zpw9G->#5TbxqM>4{vQh!Rb<ANesB5L`i}`D`HlIWnnoDxbAe{Fr-%u}x=fL+r(4yGr<+DL2p*Ur;?s3tY9i4V<O5H@KNLTxpeD3hK(lbm>fqJjg|kKVD?B3VlK^N#7xlvlgj$OJHpSz%Z@sGN@I18>5exDHgky+`vQCN{Ba&ZD+`E#cOJWt6wFjgQBKvV3)gZ3fhe(A$ofw9S?694<xDO519ALSO;NFX08;0uMYhJaGD_@;8f)`Bx=Om>rOsAD8c~~YVc3->)(S#h###2%KC`!q&ifHL~tMFS{5@{nK!uY8`%Td`*hIe;@HQ=SCKl}BW==)%mtDHt>z&eQgXY-nJ*xl9e?1kg;&@OOIf>+ebBG}Eio5!9P)TXRXzq`m+tazyzqt#~;Y-by7NcVRv18V#_>2#-}xd$hf!yx|0IeOw-p>-f%xOk-YH^53sXYZc+wrHMGh|_gZ?y4F(GqhWT00Hfr*_Zg*XI>v+)4jAdW+fYI{k)WE;VQk5#hDfP6sa>ds!+(uDXIq*a+A0FvG+uMh#<vDc4#o(j-%vQ8vl`|EXP8Vcbgpe3APhOYJ(ZX`>e4r5ZE7vB+I}i=ost+BQS|i)fe<v2G-0qE+7r}UC?a;e2dSN{*p5Zz>h3Iya>*MWf!15OA*)px44mK)ATB>lGNP1iwe|OAMe6EP;0<!k#R)QV#toFv|2}IT2LL5{aZr?{XES$tJorduX2to((<ffn<ltMI0kxM>B6b02r|L%UpXmep0VR;p6iCM@)5UkNR{MZ(=(H;t86&)v}3$y^a;)R#x?!+nMtsVY?(DrbpC9D$b8TLXwar-3=CNz;EgCn=~2<YE%FeDU;$}VYO)s^d+jb6C}(ZW<If0+Z!_h~`Zsfi(T^RFvSFGpkdAX+`mpW9>WX2nVsH<}1JN8ciagKCAzoaCLa0<753eV^%)$~q&EJlC;7Yz1-h{XBdOl-?*sXF5=VYNy@hWCcIPuP>rI7Ls5)^O%1)W8)j@s-sr5$)Nt-RIQjz+k*pf5|o-0M_k%1d`2mjKGXjAVhZ$o1*>+s0JdX4AVp1ZhNhI$$z60|l3P$3g}>+7)6AVRN_yjH*plnO5&fwgT4Ln-;?({=rQ?Gd<u};o@Wj)w4rTh5_XqISrBiY_4G6V~{u*bV%fz=h-WD-g*(L-)&EcJlE^TbN?S%upiO&NrNI3B`1_ft7$;z$`bo2_iXZAr`)@=1Q#TVllGYELB+9eIYyeP^`VIzVV#v*gP)B{E{=`O`ClQLmzY*j47jLL#_08Qa_KhHT94d?v}#@-d?XO)BCXNE?I9W=Y$a$o=3*tP<OV4Y`s+$U5<b#hF(?dqk`K!4SL?V2qiOEUN_L4!OZi*PxOv322}TiV^X*Cs8QW%Cem<axmBd4$c1DEuimqX{;PWpybbz5M8qTUr+XN+lG&<*Jf#c!bRo{N1f+q=rMttQlt~rX*BRiA9><?50A)F;jURkKT-&BVCig#Uske}*pH-7k!K#?9x@yMbmV|Q3L)~WakI~C7TZu{sIVWft0vdjqUJMx!SbvB&U&EKfy&6;+Jyt4fEn#P(zk}-(vCl29K85UDdX~4Nt3&v&7g8E6}S?P9-vfBzT9EHYo1W<Zp9rj3`v~J%)=>tA8ET?#*so*a`x)KEdkElxR@|90K%nS+FFqU|$Yg<I%A=Pam-^F_uKj@<XQx#W@{0qjCd-M9FG{Uw>001N!C9^CBr@;Hc&-WpQlBwBuh1a+F&_^#8#$f&!L5sHS!5~fDDP4a!4Z=H>wt;A&b_mEXUR%u9Y~Eo-f#!st4q~Q6J<^6m$&rnbD<N=$tXKepbD7<fL9O)DhzXph&IoN3M>*7gl{>D>SUkR2MTG6faFR?=Yez}-bn#H?0+Ls8M;am=J@QaYuC>k1KtYIsE65NAj{s!_!2_;+69A0($KW4)8^?Z5ZMx-^T*6&8kN#*M7Nu{uh)S3UXrfX!!iJ=Ug>`1qRrcV3@;aUa6mrDiD7}>hkWIozbmNw%uVNvi17Ex)?<3GaL-dgUdjt7E^(aF*k>dXu-K8!JWg1gZ9^sJs6PP=P=U}~GvUtoML!jrlzv6N`%lc2LM3oh_C#)JPN=z#CfvYcWZAAYP!-$hRdg;0^3n?!e;7xBtih5t;AI}XvXx&;$%imK2yq9e@KxIBX4>rq}kh?`<;j8&y*|378wx(uKhT?~LJ~ZKL)*qw`CgTsT)C1v00?73ZfJ)c@_z2UD<$zi!J~X{a`nChD%0$IS0YqXZs(y!0(%Aw;^K3S&V6dAe(;%P@Kd8mmm5Rv6IYQPMU9ijxa96RpuHFJr>w5r}xD^Q3sDT9-hMy5vQW@VBfSzcu5ipKq&&p7b1Pcy;SPt>Fniu;;aTV0_sXJ^684TW}1`PnL>uZ5@9P%w;uni;Mw5X+cC0uiEt&QY#js2L9ctGv(kKJUo(O(P^sa&<XF=T(JeO624>63d*^Q}zAwx@?|HcSE1FkpZ{2TQ%n&NN)kXC$2D_UY6oE@$N5!xI!yzPE}*vEPB~NoNzl#Y1cgmEyf`uaDsrcvL#BDyLI{IZN4m>i9>SJjmCkSU4t`0NHmwiPvPU(=lFevMwd8|Mz%`Z%Dr%Fo`oL$xW}>@+p2;Zjud(_-A5WkR$6bK*mfp-Jz=Yz-XMHX5R4{bUkzhE-bOXq&mKaCSQFl2qTB-ch0H8G@pitle;U6Ya(^Tn-U)rW7QszA{nw*(a!n2>cTYDvua#ndjroKEKFzP659)BuvMsE3>JZ2%f$mO&K-i)PSL8O;=<7MLlnO`Xwhgjz56o#A>0i#2{FblxK5(-wcEqQB&TqMC$^92GwjyTF|9|#ld%x^51E3qRquwbBT>|b%**Oy8By+0{sEXs@eoPHE}S5mWPC2mTMuNyp{MwOa*LBGP{j{413=^-iVnXvRVl#MGDzF(OE3Gws-MsRtal_sXrL;^Ie-uYKhNQowAmvM=&3*IQAqn(VK!*?cIV6f$km{pB=d8x85;Dy9v(qfgO0bXlUP*Gp$r}?0u@?#UQd`seg^KE3A`@I9TaO7zNF68OxNqu8g7t`1Cx(}5@&VGrO^qi>l#qyxsP{}dRH{Yvfzdq&y*{PhtWFy1$%2OCc0+|hndM<`e_xnn`^py;4*(_ee}hi?ir)U4_yfj$g;i~q{b&FIRFY^8d^ZDDo(yBS4#xB8^hGA3MvT2mXtlAcxn2*bQmd3qmND9@!0|eXU{ItRL&4EfK;RxkZV#jI&^jGuI1*-IYVkBN{U}-?B?P8OeiglFts#*1aYR;or_Mh3SSlcThwmG!uJLTEV5Lreu;TQZ&C%$b8>d+SRpXzF6BcC_ZKIonoaOa)jx41wHlf4&qbKmmVF+_U#D;uD!bL{a)HZu_<#T<jBBcSbVK0vmsl<NR^lYvdbv?nc`ymx00U6aO9LKJ@K6M>#lW!-HeC83bmfEdm{q>+3!gOP3POob@Qo5DeaW-KxvhFjqJV-}An0~sJd}V)!Al+-jx_MYns^)_sz9Lo6;U`)5b<Y#Xj@PiDX!|7N8Zm8k?BK2ud;HFwFVoB3Y?G8(PJhWyxWgMY5F@;+80r|I@&4=()5e!K)bD<2_Pfx;uo+PBKMigci|qwgLqcMh-UjquF)?O${!W-`g}kYIZ^<(b(I$J8!R9)XQ(uIs2IGI?~uAlIe|&Aa|@G9AEfo96Zf=HGb(h{JrKnEMX{y5n48X?kho_ZD&O|qHQK`_Di&JdN&MW%_X8`!X3U>~@&XLmhhL@2idA8SxF++RsX;oaL~USXRSOJg_b3ssyJJZo$72b+Trqx0`-BL6k-p=k!AY6X>)0Bs%DCi_JMXU%Rp<NSM5Q_UdvP<&28ff*UpP3v$!~vl4V0j=fb*0WDfE?z%J2>Kj=>FHZRb+w2f;m@K<O0;m=DZ(;A@^yScH=a=?tb6Ea#;6W`ufCc%~!_iA@Qfv?sJy<8C*KKqVC8)usXi6bvZp+R}HHuK;(r+OCQ_DNogHOFHOqU(l>XoxD_6sX`^tnPL<Y*BlGcIftwv7PLrd;x3+8{a>j7MtqA7DxDHsKN8mp?_g@6=;`UU1*l*CWG$o-Wb+*kqDGEt4i>w3|L1l!!r#Q0rffJ&pX9llhnMGBB`H(y+^Z|b_$a;)GWa1%yEHysbR3DhYovpk<R@>XiOh5oEN+uANaj-kAO6wa1^nKt@E}vVSWl8Pkhpqw->3!QB(ockW}Wu=>iy}?8Q^o`6}top8p%q4ZG+<E=S!Dj%RP`X4FjZ^4DqmhTZGknS<2OLe#4>u@v@zbCJ^bNCud3%_sT4RBd^@$ZBn&FK$akBRx?oZ@N8aUNQtqDGu3kHzF5PiSPGyStP?@c1fj$wPq;jcu}OGRDY1+lD+A*nfaGf|n(Z|-jQ3Kn-yZ6Mqx5`kP>ekYsdL1DFxfPQwS}!{#!_s<m)w=fX;){&U>zV(54xkXiYR)HC&2U<b^t~49Li7R*FqioOrkI$V87?AwpSS;s=ePM|MiEcxrn2QwpY15VVJq0PPfHj3$X`bnrPCX1TiGvFUyPND<5@S>{9y+D<7aW@jHJ5ITnNSvL4z{GQw+O$q?q8A{d@UrV~9^ky663s}0ySpNh)?s9L0UCQ0v86X+%Vd;b#_u^;}BVj9Z6LLCr!MXhazeUEIFliyAST~T)2ohxY&_#<Y?;i{1f)6dhTH#50`ro=&oafci@SM#r+0OUUEBjwT{=ciySmiQFYh^P{j-4ddsme9~WCVX7qx;oG+;9QFDH8XpI@*JL8xx_kP9860iT*yRn&JktV0uo^>C~W=unF0NP-s(#jED}QLGb*CT1OZYVS<4R{f!lDBb?t0z3Q_Ub-r|9qk1NNQw%moF==(ZQkTX8xfT||*p}3|%A-erz__VrIUY<g40^GlO$sidkM$%+H^1QPi+}&i`RCBC~nTRd)ws$P-Dz;DPBBIwZD!gf1ZT02G&~Z%wLI(KZ?!L5l<)`*j$bLL~{M>ALTVqzfpbVao7k%T&(qA?a?&f<UwDupM6M*CZvDZl;%Fp0?{nPzt^}mw!s0y}U-B-ms(sgSBf4v35>3U*5I5Ncn>1dk&UW}wT3*e*NsnBo7YHqSKFS)f{VTmxwF6?(*<UyRf1Bj-(BLc;{Lyc(Y>)jo#wpFSfo_N&`P;MjL=x86rMwnWd>Rw1JwxjgkupOZOBXJ{>fnjU{yEY$6^rsyo1XlWWMOKW1*`=9AoERdS!deJTb5?nk1*GnAy8&(Pz>1F6IU`q2>#ZBXtu(hhZ&{_aqdg(LT1m>9bp7`Z=0gO3f04ufRes(A;ecLhjMs+MO?n%VSdPo9>97xwpN2l}O2pZ@&@ChK19;!||JSHuI>*`=sXf@D1lgAJR>6>G$RhjlU)#;TNDUB&TFo5wS=N~m>ymJ6+;M`O(9k%H5dcj~o>JNu&9^oy%2)y<xMH$mG2GzBD(mwsP;*zk5y68z?Ahi5CW3v;^?^T=d`==_M31xN3jS$-426*in(DX#n^c<Y&T9K2{-pHYy>LLK@)9#ct%6o-*Iv*zi;zm%yqEs05ukv=u>!16XWk;Z_G~frSZwI*E>g}I$!^i7_F{Q@5Fc#(w>lFR?;WW8xDOMhdIZqWoShMga}x*;j~XtO`jqIWn)nM;Z5nl#QOc`6meWXPo&Wk5wfn@i-8Q2c5zM=HrwuWB356~w0awI_+5(pqidNelu*?3$eXa#uI-V1cK%H!-CRd2~swD3WCYTwSa5Z@tNL2pnAO=4qC`+USY+AqiO7PKIK3T`Z%lm1~*$(}L*<_{KwOI!s#}=AnbVX!8B0;2qiFD&-I9sw(-}F2{XBU|!_I-BmKccmS$su%l>;TlcdXK9#U8Kd7hA+=uB=ztuJziQ*{3BiU8=Ljbi35Wya#FNZm}GsxHidg=c5TLFJhVQ#RgDiFKOazAseb=FXQ!-RnHdhDUnD3azsSjjq<A~3t_uwS#)T-kYzIp_nCZMN%|_g)F>V}1lQAQt$|AEUNLGQrw|4Y4eE*BbFN=W7q#Pt_y7Ev~JBgXW;D-b%u@%fbvutDv?@s}bW>P`ZGmJRR>)}P?@k%ILB0rDt%#o~mVE7FU7HPddr6C>j^2sa(Dw%;VJ~@%K$$|>0jnprm68UAJpp|b0z%Q(vyE38odb%In;Oum>G;*YLy_n6q#VSPBn>@D)%|Xtb?KfWY^ppcd1eQ!%$XQ46j#ztq(9f~{CJ$3y?P}=RpKOZIm2A!b%HH8HK~oMtB1@EP;X~P7vZJmeJ%X-np=q@3VgcZ#SAXcdv~C-c5#35mJ{D8u1iYadrf7j2l}>NYGaU=Nu3Mhx@ivsAjPF6^*#L!duMvKCz0uRJIEit>zZL$K6MmoB#rA*BNo9^O_gagdgakchP^|mNqsfC%4^<n@)#tFZsoR$Q0Cf@vUkI+I7r=KRAf#2uk<h=ETsuOkO^zlI&ZpHy6OKt}!a1Qzk@30E*XE?RMBg8D+5+L3F%GU?jRi#PRpFzig3O98pW*#PY@SD0Xx%lXwEQ&byD9i1VUl?W2326Q_Etdmx^)5B7+`|H5OTlh53}HNlpkHNUgYP(v822Ks`L*8IsDnCBIV5V#7S5wz@uD;+m)FwN3HCxR5A9;d26~SpFN{HoWkI@4~G5{h7p*^ACs|nME<#jk`61K1@V3P7g}K7Hx@%ng&OSFK)nL4`8dELgO$Ra#4UDmIOfC)gay)7Qgr~URbe5voheQv2}>0i#iP*v8<c_~Bmhm_z~DsODWh?LzmHl&*Q>04hiD=)`|HWAbQ}qnmdmdK6MO<#*{)m(XKP{sICOU=7*}eBPx0SeBkF}GWO&-}vS{`e6l7Ggsm^!`dzQ$fx<WKo^DzpSt6bp1AwH%(@z#HPr@0L|TO=cm<Lnc`fM`J%w*AAU4AAh+YZYbzYeW+t9ZFG;gY95!9NSU{eNy$iT*j*S)hOXbF7N<LU3b`)wvpbQn(uwjYvlPt=O(^l?W_Kck!JEQMYd=HbV>{zb9BJTfehy&>1ev(27|zJBEyH5llcTMBLhA}Wo;_G1l~=mw=6+r-ZH(pf{qODA70`pA-bcez5^FY#GM<Veene(xV&g`BvKBS!OL}FobUs~^rarQ2}0$88t)AgP}R2+{peh?8DMXNZ0U&J)DbIQep{W>VQdj-8deAe*Xo<Y^uGZGKOE@qh}X%+CYrzpNVF?@gh3;`#__7I<!GS|A9P3<W>o0Sux;Z>vErbnxjF@DiO3LS;|KZ8db#BOnjIr8Eky{j!};%kx|YK>t8`k$Z7gWeYfouNp37kTKgJ6X;OPaQW(7I7045gWZKmUiZlYc@>lu``pMTCxh2$DYkorn=3B7(Q93(m<&@%CGMG6urI(g6v&;@E~n0gYtj5NrFwkz{uvW!oRS@5JY+~I60TbHBZcgALBgwT7g9a9Z4Mc|f_>xD5b4*f(cl?17u$87{DR^Pg8^BT><%$aZZb#|Y~L62(SPBdQ_okz;KWFQL^@CA2>1-K7AAQ&jyeyh0!UrfOxx@I7++1!7mgUt~FXC4TX@<uI~THv``s$i*J$`cJlzYC###8&G@H^N;V(d2~SY<W}bZrOIL(lIOP==gAlp;8!KGslku#I~WxA76JI#nul&wC6c0cE0fROMoe(@l=Xr^9={x!*rK9*d4+y5IaUgJa3-8@O)rLjJKa4ph?k+%Vu_c&>`ogC<;du4@j~EK&}K+cz41Wk?EAR{3%bhiD#bEnc`_xg9mC|>}|=Ff~xn-+>zW@yFBm;+r=Qt<ROaa=O2eE7iT*4`(h*D(iA=48GP$@m0aRBEj5bF>MrnG-Hb9{Hc1V^=6%(^i8jg&L+6^o>|A#5D3pAaH4KBEzu0HP-)wK#FS<l#{tnw1cSS3cyI66L8cO#FecfoV`zUVGI%)Bqyi9B3!^rYwNYl<P$P6JBeU9S}6UC2%5{Kn9&<{;AX6NB!OkG9at9gcRz%8QqzB{<w-`^f|n86h9bhln?Y<9zWZfRT`dO`$=a<<sM&fp)tHsXcq?XUsl0hdRM)ln(=K+93opbqqd6WMU#u0wc5S6aP1CE8FX?&z)ogI;NeGVzp|)Td6BvBb}h@;QFj=zkdlPZj1Ovsu=vVyCfH(1F8cN0g+8uLr>qm<n&{A!^twuGjl+e$9>&66>wT8O)>^Q&Xe?C95N#DC%O(G;xR)h5ja^8MTC%6Q~fq$U3Agzr+_K2o)Z{^Pc!;pn}8(m-hw=vo<tnplm=fpdmE-Y7LT9lEJ*wiuG3d_7O6_7uO&SveOo+z(xj<$VxI!td8sebID;PqV*LLXb?u09uwjk6P$fSn8FK<Xu|!Z(Oz?Od9n_74yeIDR%2A;$%n0z#SRJ0p)S|6V?uTdyc2iA+g`9HTIvr|pq7AG(Fzve;#uh+S5&Y~tjTK!)^S@>>eCbH_fqygQEY-woBwxc4BM8?-nE#+t$bdr)RdU&&+t;av9XN$HN_N_du7cqdg1e@Wd9c(2+OS}w)PZ3CpjE}kmhnshM=a2EOSEqf@C$3yD95BF!QO5#N#7to4gYhfX-%<_&1`6Jm3&y0$!@-LhQK0^m8I2&RAM5eB%XDiJNE^%M1``Sj6FI72qb9KO%XZD6-494$m3X8iy0ZQeU!N7_xRn+wWkqVXADe(Yd0lZb;Bz9dDYdErSu5_TK$l5kW!?2+?g(FLh4^Wf~4M9q@2$V#&Q@vJVcyDJlC04Vcf6Y3?Q}tz{){QvGw`K5s!O3I$+fkMBE8hBaO;@BE|dO5yd6qkFFY9Bq0dXR8uGDDVim<q8qhTf-R%4-*!x8PWHWoOm?^Ffq7<IfU!LP$bsdiF@8hCyc3BL;C<1Rp~4{$%dtAdR2YtcQVDXk7W$iF^E@t8Zjb@`Z-Hkg<)%ThQyU;18IGK`6w-2{G!;sJ^Aoti6BugzC@8KN28MIGysn5r0THW_?WOoGQMi9LMRcvU1J^PuNT3%ARZG%4wBsA#AV=_Dn-2N#1!_wiyk0*wf42b#A|sV$jM;r#ifSh^cIw%D=mCDY*I=nGB@5gu^rfZGP@|gXuvRF(1nT-BrX0#fg<HM{k^jdx2+%=TzQTwzVyfpsH(T#V4N*Bn^H5<Bq-3Tv?<2(p?~Tu;PHO21KK&E^6vzX6e`n;HV+wN!_efSW9Kmmcl1zR$%p#*NU(l5VMlx1bBw}|nAKBwEsaP58A!obR}_wfe+cQmo~YB&z{{$l!M_oDjtTS<X#`>XVrI$`BUh1$Ny3<|U)B#zez4V-?bV#sjLeX+J@FM;x}_Xv{!q4b3>1D%P0oXG>^qhM)&EKXY|&_`B(E9Y!|$7t7k9KtcUVlyv-Zr2SV=5*Kjj#Inm(p&WeP%{ur}mG98+LUgc=y;Eyc6`<=d2-_lgE@9b)RmMdAP*G05(^U;xr$xW2Q$wGWe65{m^mH51DXXaK5Uo9J8*DPn9G(3%ImBQ%zwxG~`)HWk22cs~h|fsO;;id2WWC@WRw9X;F)E-fpdPc@)(OzfN~rWi@wu2NPP&$E*D(3cvov`UiSE5!Gi6j2Dn^*=P3dcc`Bv*WlFhPWN#jC7v|=IITu!x=a9%OoAeDyO=2)@LizkeSGo{3(and2hE4lY~jL8kSvarZM2EFR*-;59gsgGx(P_N1-V+&Ejvo+#?{!C9`OpCjmf7R-N32PUsoE;4OgOH~a_A{y^-NX@HQlE{Hww{`od0k&mw2d6Opb9-i!mt|O#RQ#BaWhDZKw#SR4Ru8sAouJPo@Uf<@9UO+}}iDUsI@uK^jHGVZ|W^vML2SjUM4r(MkE|o=^m?@c$oNUzctHN`aRW3Pnk7ix)9Lb}h-g(O<iqf2&lxe#XVT@}%D0T0^mIxYHw&$d@QZHd9!dwD{O<qqu!XpV(TK>j+vtpg%TYdGxGWYimm6Dl=R``JI_YF~2<Z*yyrW-txDH`6wN-~{$psUl4fSD>wIT2O1Oppj>6NK0A#Ib~n>>$y{wiqSGqH&tO?d8ZJf@t`h+c3vT(6n_R0Cp~N5-!6uIpBs!L8xOH6AiRt94Vsy8iwP}2~5t?si*#zuyEY4ZtY4bE}`gCHitJ%i(5+%-w*VH_g`XiN@yjpW6hp9sm{ZFRj}UlSy#(~9d4L7nGCM=t+}2J$TPg96?|E}9T~$uN?dN~DQaw`#G{Vb;R1fb6fsH?%D}?IY0Uo30QBr$g3rq=()(jD)Q4LWQjsmd4dRi(evzd#fM3?#U<MvFPH0}mh?EoBGO)`iMYz=vNsZW#0voQ_J*-cuOOq$a`SjS=X}-Ei=MXSu7YYI^noYIytXE2-i(-uT!O7W8Cs8(plnEgLF+gvfi*lyJam3_bIB1VDOhUuxiEdGD+X#k^E@#gsPbsk`awNI=74{Xwp#)b9x)hXju=O%cH%KEB57XW=`m1zT9M+}#(!Cr9QEB187LmVq{7qvujC+1?ePqfG1C5>U<EZ6fNPK2AIoG;tF|44#pUDlDE@-rOlpIIHa-?-4UI)n&QA>*!@gW}Lv1!AX%z7fQHmM4W*Sy?+#;7tdrpnB>p7fd->|-Nc?$77GCXN4VCsxqBGOve;zHH(NDibVy5+q(4fn-g98YNCyknyOTs+r|=gEZSvrL;uxFH3n+3R+xIgeanQAvHou)Rzz)*4Bv^q+o+)869v*Ucw?TB5DJnWEQouq{P1SY`z`+nf!dVVSgXJqO}6?C8;A2U(h-RBgWun2G?&iQP?>%vhUiSSL&?0X{u=0oIBcywK0K?1gFSJ859)vKmibsHjSB{jB*;DS!t>cv*;$QH0;Fl=-c8HXce0%L#|gFHd7y6?8|@yDJ&NBiT`NM_L8VX0-K;Ac6#TFHLgE+5o9!dRrmp5PmEeD1kDe^f6JlDj<@mQoF)D05q=k%1_gs|C|IcGd&L19rXokeOf~DVuTpB@i7AtXSI*q8?PJ?3ef7j%2t4`OL<*Z*@}u}Hsx`(u&R(0@x!WlpIu_`g#N=e0HJZ}git`H+zxLUnP6dGkalNJ%^yC_tAv@PY>D_D$a**%M!AFg8e#%cxdRkyk@!b=5ew)(46}ET<B{ZIb2XKeq^)9G!n|CLT`jLXoR#T$e^d*y*0=`|<Ml|>}2=pbEC!&w?SM&u(>+74~A*j(2I+c8u8L~QYxV}NI@U}}oWsf=^;3oN7Ug3#6>SXRDQ+)n)5GYJu$ubutQq~Q0BeF54Sw15Hv(AH#q_<>xFkZ}Ela<W(mij|`3K;IsdEFAA?VBWO@jiTDe8T);cMHlox&z7kusaU`7DJiJ5KT~?K~ba8aeQ57fi~2d4;Oap_`IWScY82Z7M(B=MmSseY*Y=j2lT)(+1Ts7kjQ&9!B|`t(q#!i{}VQd#xd4h+70efx`?;NP!Jf(W*~C5B{zH)N6t{(Viq2&w8v7Vb$!G^N$`IAI)7=%_D!igvm~RzZb{?DK6WYxwj5&8BbRW~zqrPut8zy-Cpz^5tNuJ-02tP|XM=n>-fu*Fn-S=et3Ar=*jlv$5k;UOWabhNU?-L1wxsCN0eJ3Z+W+Gx#{fj-Xy+|OTM_302>1n1)DTc7S{aMiRv{Qjs#hQ{{mB8Acy+3B;tA{PUy)xv{vRTkSLY?e0~|+41P`-e`Ab6CM(^agF{6oHOWKZ5a6J#wFexo>DJS;woiQKaS*gCPp7DfPS)Y_XY%lPBrfZ#q7e{BRiqM_NyX|e4Lc;Bxe;G+z2a0)vZYZ(sI=%tM_4^|*8E@nl+9wybpX`FV2_?=KhNgHlkOfg-@{l|M@*ZJxu5n@_!7rHgy?0U+5Uc{I2f<Q?kR9uL=a$JWU|&iMoR~iT(Jq{^gV6qQzpR>-P^n`OsREM?CT-G>F4-&a1L?t$k|{p0+@T=@pfMEnH=QW->DSCz^Zyok!<idpmcClFY^D!fv_LI96r1d|@<$mbD!g~<KOWP~OQE-NmG~kG4(VNZ$nY^YpC(CKl*K}3fyo)53?ZiZ<;{{})bz8zi=k~{oS(F3b%lD&bJzyFXTPqul<)<`3I}Fa+@Yf?@X65Y93kZmpLre>v(RP^aESq8UI9vPB|rOxe>6Nw^H^+5u;o2sO97$zH-RrkS-BQakI_q>EUq-|j{xLop{vYj_ZsCoO@lA0S~|7PrhpUPuf8p1aD3<RvRbC!@U(G6Z~fGym<1(F>r|FkxhVILWP0OT#MVGEAmz}bU-6V&VKOEdD0z|vIEy9nOwo|=Id1=veZK7;*(4;RCq>Q(lG{9Aa0ftujSKa{w8B#6k)<Y=7F6A_uSUY4mGK1cr@8k-h3Cf(G!NACVnpp832~I<==|q%7{0)0?AoUEpcWKQ8dRJ&;j+!YC=-%3y@l+<1sd7XpKa54YAD^BYnizj4%b`QF6jIq?)5YV-7MZ0`3NJ(E@nV~oP0|D@uE=`U-&7@@L0fw?VrW9T+BE;5cJ10(9TXfH~<&KaZA*$46ch2Wm|(6&J@1Hsic7GVzDR;FcXvJB1G{x2e&Uq;SeorPUMUr@L{U#o^!jUOPrH<X7vbmzcyvFFpR`#4GHCQJpm?JjR`za4JS|!SX2rm^}&Ts&OIZr6ZwLQx5+amTdp2Q>qVus*j`vhJOMmZbr9f^8g>Fy18zLMr{ejtCJXR@b~#G25T_e(CB`fc9q{CH@`MN08UwZtPCCu~m{q0jWg&`^lR+&c%mOAAxOBocg#gY+`hYYgL2UmWO#U_O@n*7%HuQnOyd;e9U3R~mF$iw{x9c0`h4h{_Ku>pLxcCTPBTxUK;Qkwm?3#S=#kh+Cp7su8z7<IEpTNK`BJSDfZMdT3wB4?*AmreMqVn2BwpKlUDig{>KIX0bsY}?z{kptd+AIw5+p<hdbpRIfa}kyGrhpP@3?Xh6vOo{2jZSif?5A2?i`EU=5CfNOannzK*7ye9rJ@?r3Cub|FNnc_8(@v0$%)AbFvG}RWZpW|oMZzT#D)o>EaX4(qG{*A`LVZQoH&M|l9}Rkfe3}+vI<G33A(oUVuem{lqcK&s)3F^p|Hyd#qtm;hju(eT@S%09iQQQs58^nT%Ac~mjfE|3MS>$C-vKqwjmtx?RuG>ut>w)C0Hhlr)2l<U;E41C=!*Np(JoFiRzEOZJ=}=`?|UnZRwR*L8E`dVDG1G&jTu9HZpH85E>|7=5ngS#@TS`Ibc>&cgRvc(RPz~#?k7FAV57mDJ{9-_`JE<lw^4fD*=b5N6ZmL<KR(Tmed{qe9vr+_k6%dWjO302yTQ3y~^ZC#?fB?qc@sT;qWaGO>N`nA~m@4t^ote5_BXp8b<Fs-Pp-suvf(tuL=O$#%#YpAwZ%Kc+wQVlRFnf8u+MO5RIE@GYZ%VPM4T?Nm~lh8bDH#OK1m$L@~3PNsk?C9YUpI+hgm$`aPaWYA&vEC&R?xJ?nGgDD8UIyt5P!aEQH8`d47W)=d?A`Fm!Qmq@XWs-t80KH``WFH#hU2Z^c9FMwqyp?MAs+N<u{AnQ9^5vON}W&iGiL6y((Qb<0~aO4s<x`-LP)~yDRr&zD=_RDvBsq1lME(5DO^bkmF0(O45&>&evG<1`n<K5_AGT?Tnnr19n879jRl=<m_dn4y@!_Iz%OZFHek3bzB$mZWF*_ww4VEwQ`%4HfE+mAe*x%euiB<)OPTMbypDw=c~O?9&&Rn3iy`L+oMpVGdY$OJYH7g6FgzwZN&A07qYMT?-BS$XBbZ&1lA(#4POYl$;H<<m;ykuPn!tDMi?T1LhBs|h21nis^<K;>5a;&SxcM#)OKoaM$qak^@nUWK+#e4`yf>#m}L(7Dd{l}o9bW3)V>rdO9E3I$`a18HZ^l?HY=;w$4#vbi*dw0x2xPxG!x`tQS?uuX+0jnf&EDcQ0^njvc#8ooTDS`NwSQAd0c4R%44n$wG-s&5ow=rB~&GLIupG^|5*T)5rXWM>@k?9#ClBF77CVb*l93@^rXa|Fsi36g(Exnr_2GXow#Qx2cvI%lh{5L>60)*}8fHt+(%hSyt|y)x0QjI@rOm!K)0x#Aym8nc2yI6X5kvB?I^Ra~ZCH5HH)8hCbQ;Sr|3qs;8U(!i0j$MiCK?3<yjpNNAZX7qXL;(`NL#msxRiU8|ng=&=;@Lu9mKJNqW7|iHKYA~arcOc4OP9l7Xk+2`GDorNB9xM-Gfvk<MbX{7Z!8oaGr#UIPR9=FDCKT<9I0p2zdI44oh-T3)v$Eo&P(g;~4&tVZM?|pzs;-<97;q~}a*zxIp}^;dl=OtXD<UEhd;kB>7dZhj0WAR+`|7N)t%o9MP{SF-Zz5E}$VZi%>!B=Ii?M`KZ5JWoyoM645k<3eZH-*<2fus>y-HTrjk|=aJ;G2%aY|T==^vs}b2IZPw}Q>8+r&Ti!#qnAFdS7#7_AKov<g$cy2oz|T`c56NghTMbOoGj>k{*fEW++kF%4uT02TlQ7{E0uKqvrBKo3Ao!eCiKh1WypgFb~eeLc3rWPrH+6YSVKMZ=rRy;brs85!--koXk(xyXn@-!9Dfj*A`o84e8mK@=oGgfOBdU+gg(SLoi;+@Ff==GrNC5MQJ>kA}b~!H3}H2Wr8gvOdDHi0?Dr<Pu1`2yH{bGn^HEG05-{rkJ#sX@nVK4oYXbln~tJF`iwH@IXUwL+&_SuL3%1%>7Yi8@NyiRRS?A!W_XG8(Ikjp6NUzkA;~-w1%LVRic%kaH<Ohr=L(Rq;pHCXTN3*k)TM~%FrR9`8-%4xo8g!CPAoVgpoGk-Dg_D(W8`3qx@tCTcJV`yCV|9y+-~<;G`2m7CW4F(Pz##bKJpUwgsn&JcPzO62^w69%*xbVPfJNQJFJxy&B$dy4h{k53_Bsy37i7l(4L_oUICiG)9kwIYT|7tdWRvh{nbjLDr1Wv{ML*!>}+;?E1xD``Bo%k%ZzTA!rGq^a_HKKrzh!ps;Y}BC&&l+dl3fkTZ1>H84usBJ2GIEWq=QQ0BlZRA$2&xUBtcX}Cd|`fx&X88Ix_McEJu(-#n0Wb5@$b5s^Hd0F8ogt550i#Hq?!VxI24=%zEr6SCgedS`(;-w3nUmiBjGk}~6l$-`m5|yFykERbjGK|F>D#P)3;P{pB?8$>rk5SfVayV>UDTKg?(8Ae~{SOg_TL=!N9)i|~9w#`kCWf$6Im9L35tP||u5?C`_z$FF?qedsQYmLbhzf0xh+~4xNKBekj!hI}dyJS6VYGP7i!@0Hv9Km&<b<&Da>_!Tqi1*-ZUx^XeO!e2OHgf1W5G{D2X!;F+)xHNh2Mm@`810;h6yhoss|C83`wt01ebLvA{y@X;V7$1D6I)ojzU^ch7WNnOkq0)gBmP<5iebl#!Y)R4a$Q?f15C~aD&_kiZl_(TsXeVQ3U0@_%{}2E0-`A9T!(##6=={Qp^w$4bwd8rM;;<1qIu|Ek^Ps=r<P{oKn=!et37Ysd7vsCfItWs7%)utr3+Tf0z-WYztnEP=tp)$mkg1CS)SAlJeG|7*FfQWUVzALuK}cO*8`X!zE{klD13)5f>9eyJj`ScxIz84Qt+EDHtX~3mhF07J>I9+{N32FrnWdl@qb?_=*c8p9{@XB;mJwBOoeQD9>}y%f%cZ5AP<-&uMgGvrT9wZ4@Kdn|0F@hF#!yk!Z|E3|}G&H9YV^MFYv%hqva+4N);WGSkqI5Dc1pGk1*DM2I%X+2{Muw<D1VVJ7b8VFZQ<YeDw;r~ZVUbSRh-6sL?*Ti$M)?XVD(9pFp&oaqn?QO_KA5l#Kaj|HKvk+9xDD(nP@4<Chiu%Y)&*@V4}=yPT&;fkfXlbHSOBM#1mL6#$z?f+;Fggh4Z_~Ew@j~IsxX>EmwA4K}GElvT6J*b3?E)IVHLxu@3NF<2DaU!c~RXSwj4HC%<MbnrR3<rTlNFs;;07C!*DHtL!5D)~D9dx_*=3AHHYu&b%mm8DQw5xsHRpYd`<N!|kpIaC&1!&G(IMF4Tlh6e?`dAE#k%jEz+E@se3L4#Eo(MMVMbJnSI;r^zvT&N@LH=h6i`=cg{OEWP@o{a<^mFD0JQEo!+q>Gy5mnKG=7IPhI9L-4aC5BDAs3>@5By`vcYpe`^Y&OQ%7kg(GF2;m=bZC+e@N+{L8&5L&uyQr_PszhCWA-!Vo1uJu|!X5unZ1=MW6u5Mnc!HS#m4umVi5{shNjNCaMRn#<pzkjlI<Hj!`K22hAp60h%|eRcoF#4ul1KXV+XIOdKCY9WF;TzQbDRM(V>SXDo1imxTKZ?@&a;ZIQQpWoSo`tsqC_Wbd;HYb!NX;bQ#WNKT5?S&q%!hlzLu<Yp&v&KwK+rvwe_sE4a4Y=r?u-E7CoJS-FN{YrD<G@4RVr|R5^?Zn7FD6Z=^_5#k7$-uHRv~tPZ1n`w-E$wV`@BY=bTS1!|K*(@`nYP9c9k4E-${6~OMlI`_`)|}0-L5;M+|alEzG)Hs2SPx%AM1v2>ZqY$tfyRAY2LdsK2(`ReOC17;3rrA5uoeA&Fz@ZW0NC0+y94GM{0>^@_?SlELP=hmR?0^9-EXsS(7me#Z+D{tYpAbxvMl?Q7a%_lqRS^nYd*#(@hwDMZRS$hE_LSpi8ek1^?*!W?2uOusPASG_PdJO_yGuq4B5+8zO2WOL%rv=w97+uh5IIoG5%;RKSx#;WP9zHp+XQ$|exQ(Fx7L4&pJu)UI$zMYV?+qiMyT#F~o9T(moPMOm)adGVF&$eT9Pie4+R{B&|jZ*6|Zdh)w-$PU)Y%v&;53U5`hj@DzHsJJDRH|<F49Z<$X+udCYd((5+w(0BbI0~~)%SO||P$JfJ*(Qw$R3aoPaAC)ABtZhgIwrj(2~dD!RU-03%lvyrnm;H1amVUR&fG+WtyUAZhFuz%A-Q2CORJGrq%uH!rv^M(#6KOCS$iMY!AM`o;bHLmg|tk@&SJuXHJ3b&Oj`HkvL!KAQe?8~SGQL`bWqdMJN009mm$}J^k2aG?XfRcx6G+8_}(S;WF~vjQSicJOaOU-0Lo=f4y~W{Q7xDBxh#kxv$~Rm+pJL5^J~j%$rm!2siHMi47e=aMMqkJVl}wkMj>#q*QK?wjH9`RmyW$u**T+LB91%;VEGiNYg%^>004Qgh4Ln`JWp%R&5h09RZ>Y>C90YARocrqj6?GgG)=HD?e`DOZEXQ&a}s}sP(;nOO5>Bf&Y17Zd*$D6!VzvIIMGv19Yi9hy|^a6*hF69QxvX&6}=O^bF)eU7<wRlL*-dIiEpu2N${h2`nl2Q;qnGb%9u;Hmo9f1W}OCwtHgqXtb9n!AAYsF6>o*x!wf=H^Z-tPA#!b1oJ}pOv#)2mpGDfPE9c5l1^~XW<1K;5mizeHydN$K3cPhn>Oo~Q@#snrY(IG!$c$zM#_Vk959WH@NOGA`5{C+}?B^qgR58ZW?Np)Z9#1N;&FlubPe=(22;L7U@3z-RJ&`WAaW9y^9h*Jw+(!_1{~@<F^5A|g7RLk!_Al_f?5Z%Tw7pEFfp-L{f+Y5Xs8%TWLQU7Do}3|157q@YuCHx_&i^xS2Gw^SBRjx*;!-jdu&pU&_`h>Nkq<{3lET~c<31xP#63(Fvtg8F<rl%K`d3mwv3zQfmJ#)iKTq)<9PKVrTI%o7(|j<Cs1>lypYqczyVbgS0Cw_1(<iW@_s0l8_bRhKb93$n`lH9@ac%kDrU<EJ$s)&5?D;q_s}oUhPHgS>p_{%?jtOvHA3=CBfrqrQ9;MPmZd9g0!jZac`1!F{Z~b{vO8(`su5CSy*w3sfYYl!t=6Aeb=xy=$8@IT03uHdQnR>(DpZ)#IBL<yH3)JgXD0evj9s9D8rBS}NcU5EmhJ(S~#mdW-o^1Bq;M0w}m6tH*rwP9E*)VImMTfB|B6Uxw1IpjgqwU#zNbyadp_tS3`(qbJ|6P5IRPqBeBp?G)5J-|Kx^`(orYxtts{uOd^5>;OGcQzYXYvY_aM*%%WUYclCfBFh4E1y!exUGV{aJ#4Hnv>u%pO0=HI1fen5j%)m&%|%mgiIdUj<fqPn&~}{~ftl9{RzO{>@;AEciv;2+cB4ZfwiCzy4QopN4pj<1}ws8C&?i@$b5kS^dbGz{<7LluwaGx=A>HR^(vlX8%6DMUy;vo3$dx{jWL*&P%;X;#y(0A9NGgq=;{lBBy@@p;R=O!GPuZy6^*NeNgLuxC`jF20R;}Z1~u1mPTbQAV;Qj5lW_Hg+(pAWt9KF>cUn0NPP;d_P2t_^+~`?&@+r%f%THf85(cZkH2Pzha&Gs2g9%lb6ZEqF5aT3HWCGo|M;+)$2z=fYFhx4mn=&CJ2iaeN`Iyq{Qc!m+FB+wa1f;>ZyW$LTF<x)ty4cu%zSamU~8{bD_mC*H@Ck<LL)5;nPrq`s(|F&l8KJ~x(;#zRbqfzU`FBN>L4o0Dtg%e6>NCJ)gx;`q%N&SRT`0DCSES_D%w{EA7J8YmTfqEF%8`sI)5{O4C{cz>9SYk9U!f`rK~8VffTb?_m&E&d|fEr_0KN2vyeE_rg{hEXOmYu5EW-&`uQC?D*j7G>cKSbF8HBcLVplGm;Avs0*1iJEc!g@>}zy-Sv|yh!k`HfDU(c_@uOtJ2N2QD@-SdxmT$F^sB0-YOR1hyeBK_Xb}kfw##l`*SYe>nYX;SL?OF8Tq{?bfv(ZW0zJ;NnitYybp$o+2DR*?d*brXaj=O}tgSiiRd0EE88dYBtF@O0tXWpr&(x2p1O)~n>yK|ZJ#T|Y+uz*x%_%>!#0?WQc;h%1@LBJur!SmDB*pw}2?W+La=;SQ=N`x?mf~f;VwTMLI$QcW8TGzrpaFRFG>TBTw4q)r`#^wc)rmp}(-a8=i-IoFE03WRo84=dy-o4RY9x}y0;B&SR0OZH(F7Z+(7DvXpkz+jQ|4g0L!uE#HN$KL+#>{NTTLjBpYt)M%U7fG}qE0TUEi)a-*}}$HmmgaJE<o=d-_{csV`mH?+_F`B`<#ngZI&~y?x`#Cwji>=)bh`ya^jQet5)~T{ohUHFcFfTL8Sorumx&UYJMKAYi3+OMh7U0E^KrzY5&S{olkbGN)lWV_BUl2f$$xcE0+7oTl`eQ(`)?fG!iDb*vSj>t}WF_P$+rCrFUY{qafoc^l5Z8I>JAorK%X_`jP>S=}{c(3}=bRoH#xHU^hUll*xebQi^N6cEnUgO(Zj$hYNzp<;YxNoewM(SV{SybYy8QC4n;|y0Q`7=R-zr#>{hQoy(vOAwg_D7xN2eBA#3uQrstyFM|++>d|5@j>ebr>ig5LA4fjlMvpZ*t>saGFjYMGV_<6CY_AgLAv6HMyx$YTe5#0MQMy!-x#H8cmeX=5j;QRbYKCm%okq>11C21WwrT@hK<1{u<2jG=J%SVQ|CfW)RL*me-w)=MrU#@3{e`aKa#&4|Oy9+`IEXzWbI*aaktjH0Sa}3%F^YUKS}Z=^ZK7BgPzQ_YGaq1XoXiCMdghr2bTNZDM_9Ga+XKV)Lw|=e`DzrLWO{%m2q*x4zVC#QR+zcISK}c5hTrCAGoAB4C%V{RnFmj`-j@xQ4C-$|5C;Na7DQ8O*1#0=K!8jn&0?Cf2KxsPj4g|~%>CDls?{gRN#{=ZyLI|7)L3#Bxy0i{GDPZIUjt7NlF{{yUuGXgCz}9aLd~7F|Gv`u(i2_6J};6ertRQCLa1-;$J%r{3K<U|KXI`qk4L<s8F*Kn#pM0PXrTW8VgBtYDa{nQ(pOJjgzpSGn=4-q-<fX9GupJVm#}HGBa0Lv%ZS8}DX1x*Arjw}YdE2Q-=*DuE#)KnL6_@<+vE4hF&DIMFPtA1MRH8b)lHM*N;fuBYh$haWZGb;XtGhNJ56z;Z&gkFz?r;tO2v@(Rs-ipo+4FWq_H)U(<B3n^UY6CxEy33oVrwzT?K^rCLaSG0*DcE!bMQ5%Iu*}Xl>q%5o%)A_iqR1U9YTsOdScPjRbMYCSRNvh~02$5r>a;hkm_#R)@<jSCrf|e~^e@4Y~)bn|=7kDs+QFt87x*EyMS%8O5vm6w@%TdEEJ$8qeav+>e)ORMA%DFy|9mS&e7#=Mokn6Ifm<N$YoyF`MW8&AEI|3(UzGY0-d$;|h;57_<tVI-e|I^Yrp`&ROX|h-Q!}{D~RW5Cz!Q%A#h)Mp;{=xmB{QVsusb0y;rPUbt2HkU(;@=q>5%`@@ihA_3zFL6ug}MJFV79h&ay6kPcm7fqw<Baygt@y73nP%vi<@0x61zaev<Rb>hwVQb6HaxFKjPc_D$8~677l=ayK!=d4A?2reRwN?rUQDUw_t~}6ShDHv<DL_%U*sZ0e38`iHa(S>Ef@j+28#-SY#t*)#4P<SohxgRZIS{!YLPGz?74gx}6>SIWhqN^n8j}?wftXta!<aF;0>qQrY27EyQz;$gh~TMu63Sjw8M<{d{)35W`iDMEX-aS(<=E2N7$wj8dKmpuq`F|!-vF@0USHxd%TU_PNzFF3O39&{uEvg7(&n@xCG;8gygr*QXYVubWdlt*q^;Ml+CO$d3bC`cYhytAlTTMZ`btHQexi?EAl7<U`<DD56&uj8!b@jUzjB&$X1$a86z`Kk=PNpM1}CzG#MFKv6V8H%T}pw<tip4JTFlOquex<peG1YE{y&JSnq9}U{BPc&oRaD+ly6D-0MG>*7CT<wy1Hls*4QMyO1VnSH`xl7wyoA7NNY5sH*?%xsA6}qYp>qAZ}2&kI6E5xVnILw?+8HwzyQ>!c3zAVdet<*qAhG*(75;+NzVlOtO^6)TK-PA?sg}k0*VcJZOaW%d1)X3Q<YyUg|v|LK1-$w!x2Rg6T1qjcfKli34;4Z$tzqgw!>c-l4h$4tfi^$x?l?1kYd7^R7?JvED|Umgn{4gJk&|d-WNf^Os&*f1}TJ~+e&^C;Q)htgj?g7-1Gq)rfSxW0Tl<RKh`M+t!`6%Z7C4xy_SSc<qxQ;6FSZ+eU&Aobcm&R7P^D~_?i;tF)<t}>FM2*lu^vSnkF1zWQjtwo$Hx=DKnAlJqyzfsEyd7z2;5%u9Osat&gw%pg$nMZrHJlW<2u#g|b&iZ2|~49ju9i(Ygg8TDN!QoFRE;0CazgSiS?P;4o@C(Wfy|?3r@Y*7yJ00&)32N3}1;VNA>7q`c#IBSk{Fp4(XG@g7kB)7w0B$=`QOj=G;R<sBoZ%<u7(i`1dMj`yH+ty_bOXkRh_)Ye}l!s!kLexeUsUHT^qtN?1p3R)9AIg(B5a3VDP=#x#8cLo}N&8|rZqYI(U$j<Vd$SUFU5ifDLV-{7$R22N|LeWEGf0LynaTn$iD=~^R!XRY#w5%lz_<LNDv$Fc2R^bB|RaI=ff6P#mkf3_Oy8c|X((ei>urJ7@I!>eVe=?-^`5V=(xt*dR|MI6Gpz3h+E>;-$J#eZcm~bLPCK)yBQ}{l-qP7GuMvfb=;)mw11z&n6p*yi&k?%iUcLY>jkCD2owghI`dbtUYOTd3SA!v+IVzC1#yazxs%76e%D_)b+S38+gNsP16xi&Qf%%Y>;fknLn1bG7rJ6Sh2;E0Ud@HE2=Gh*D2oH1&^^T{DUQ38Tzq&|%ETskGDPPooU*_(Ds8JSH<MEeO5m|;eq7;u^cJ_9rZPQrvL(M98mf>jeuqd}2}#N)t3bygM#&=O2_K$%dLOr*eF_pC%8`f(1TP|yb^5fxf-v55x-R5+$qguq8cEkO(V8>1-h7)EDjsGo-HQYk^gyk-N&D0o9L(STw?Gg@rSjbaeiUMos-o0vS*f+QQA<mQ#Jn|Gt=YG98b$pmI1K{sU-Q(kPWo$PfQ_ZKc`^SVsAO;tOt35^5tz4(YAy#l{b!zOS@b=ecOt3Oo}7mv0N=)feJQnt&a?4w#hZ&Z7Gk+}yS^YC|)L1MTj^)WBXZRB&pGYAOCbL(DvU039oN9Det>*7k%0D29AeB@;%OsoB5h;LznigYvkUKl`2JtNS~^zgW@hT(}CdC_%4*f<Vdv*dT_uy-Z9|N3Qw`&JsDpg}1nnDcFT%pBLfb-?t+l_U!Pj@{TJM{csZ!`0WvQREFe|GEJpZ-ek$$8zyuZ1s*9GwVu_Ljneh22udXlt@%H7a9aCl!07WRMJIbs)e!(3n*IlX23w27Z=sEm=~>i&AO8Vssj#?D9r&34p?O#4F;7&IZuZd4s_Nt(ZEPdjzvVI5)xub(sVV7h2oe{D%8e=Vo6Nuf-Duw!%+^4j)-o|kV?18EMQhdqY^q>0*x{uEP;u0B_JgLaX1{#Okk=4XJTGmR^l{{r_(AE35f<wVgw#c2Qz}HFh=oUCZ3K?Jf2Qx1QX58#f8VhqN8);(M?A;BbWmdCSs|i5r-MEJ|0hnVircP>yiezrsv|q!eTC1st=}*nkdV4K}<PRJ8D(SU>#t3AyBvwTqq>H)n!2o6cf^{fB-==GGv55E0;NWsE{5o?l}c!!BSL2i6{>im@F`7#F;1uViHKmgaDwJU=jxdNRdiYEhZQYOPiO|jkZW@2kqWU3EMGT%Cqmw7vW2G%0xQ1Pp<nH<Gc6&&OI6XJ)BTtbkI2$*>$tq3FY-VZ(N3uop;i}zyR%lKANF`^uR>6W}u=41NCheE+|c8F`<wMkpdUhQU~UQoz#MM>5#0*gO`yawBm!oi16Qs_l7GQQL!L;8R3H*S2_nF1bC2OLBxZJiufE~PQrW;F;VfcL@UCsY_nIi5_vHb6cjMFZnG2Md0+N=@SwpoXqb?A5b>ZI3N+NUB?DUd09FZ=$w+<KSbUyzkNa}BfA{0d=pWnl|MR|%@gH-HQ6uD)4>~`uLuU5|CCeD-*WJ8&eSLeCJw!BXg~;4|8+W6irs0Dd!-W)Vc^^XA?aw#<rEm8xOSk@BpD$yeI{44Zk6U{4Tj#j_SwCAT;gkC>HuQavo8R?w-wj{2@}sjHc`w4>VcaO8Y~EhD|EsJE;nF#7+NzC-`baf>=2>?JyIOA-rGpqUX<k56rAkPH3%CE<W}iwWG*p;V2C=0!B#rYYlT<{w@A<d;*~@l-XlPB+%)Z}|-9NvE(wiT9+uf>`GCuEbcl5X&rMvrg%OY&~yr%+8KH2f(e_=QMxRGB+g|PFYt7L(55_R7GdgsHoky*zVW7H>|Q>U_FgDz(0`6rg#7(d7H|2b!8_?`pHQ^0h*`n_Hln@;6WNz=@d!*^En!Nx?%_;F$G5DicAx=YvZY~$;7Ik~b9k9HKmz@xn*a?g&BvX^nY)7KVOZiM}5cyyifbR7+k_grVyd!!`R@Adh5RJx~tnV5V{cbD16W)o{Oi?3A@^zoSbQ4W!bhg<NdhtA0)3}hp<BuVYSWP<2s9$*^jE^QO~%*j9+`}Bl5ES)2n4g{@STJh`l!FhykquWgztR3euW2A=2nZ<vRp@iJl<uC6;g9BS;>CwUV-j0$nlt~EVYaSCu)Bw>C4G-<$932`Yo{KNvz6bc=9xm)DY)rg8+a|8WDs$#$@Y!81bQv2$e0-0ul0&*LY}mie{lGFt$f3`VAEX-inR%oaqw?T$+i{nfblfU+Y+@a;OpM6x+h%&hm56|V*xz0WW%P&cevVk_3*lr%A#^MqjTn=BSP7=P#(vvU+?Ip$|Lc#B`Jthq5Hx|L5OXR`$YM~p{hN+l7<vb`b=69g#}jwtf+$f($LGM*je0d(drJD?aq_kx5|mw5L<EeC04h~9m>`@66%8T`3q$6bB@K|Jy5LM@Q7FUG(<Yjvk0l<u`7cZ+Ho2u5x=h$0Vq0cq2wIKYI(mcb{i=MhrQD^eZj(Vm0Zr*LBGGL@UxA3koZHC|5;8+VrjQAuz#?RDHqdleHH@^eDuuXgq&X`b8jy>cmLs4+%aB|pL6Lt`*o>K>8tTHr;-earMWeDz)ldcj+OV#_(tT@l+}#mJxg?PLs00Qvl^hZXfVKTGXIz(JmSQGXDTZ*Mk^Zn)uYkeKjy~z6iUet6ZB$x`io9CAtsn@$ZTK--1e7~3Pt@~7!QGZq2lg&>1dd>Y5wH%$oU=iFR)V$+=Q*W^>p~$(D5Sa33e@EBQj?Z(AY($G&7?>`;gA4>js*cy(Y%({CatNovBanCs_B}z^@6I3Q5$CPT-QcBlU%>9$Bpgkzl0fkQr~S-oJcv4!(r_ILY;D;iZu=gT8hPIkd1+1qx5096uuPicuuHep6bmC{>=*2`f%Aqh;Yu#oSAKBDm4yXZg28!5PY&=594bS#il4p)1_i!I#J#jgH@i(#bscYL{%2E21A-mBcd8jD4HA)qoT5pN)y7~cBKF{F?SvFatI|V@_Csm7b{RK17a;h%D_0#U@&DEFxFEwMJibs(!F^jyQP@2qqOpdO<YOSdo6i0Who6n!!$cH2JBqOM3AsLY8OJ~K~*JaYu1%?xj=AW$j|Kjt;$drin4f2OG7gmO-Kg>3#QU<)PhAcnMPT}wA*5HLesFbOYc`L?=!Dsz4AFeN4b*?|24*LZwFm7N8boxlpYmE*xHw2Gi3byRLYjC@ozyil*w-w`_j;qcH9rL!}4y#zmzZTcenVh((Qh^F~0ZEndR?$$Fe_iKZhUr`Tf0wPqtl-M?a#n_x%8!y0gdE?;c@{kiS<x*p4H2?2Z4}a~#=5A3uiv5ronmRMv3YRvXodZ>c<gaUZ&b{4+w|&c@0pzoUE)9o#|bj@REiX7A!#cL~KP8+!)Qy$of`rMBBtq2#w|;qqe@iF(w7J<(_=OQ|a>LxvI(5dWaNm)yVoyj}lu&}#;{IU-?nPQrDKx-1ooaeVx;BmDoCy-_+#_kM;D!tLLeEPMNXY}pb@Zf3bL_1lg69P^hBeWl08%+1fN?m=Nl=jr34-#@~C=-7Gv@pA=?M76u=+wrci!t1Lm!+p_b0xz2__O(@TflxIQQ<3l9I&N<n_G?u?H^~<WnRs2u1Qjq)Vcdj(T>rMYYscOj+mU%U#;cMW5p9EQCf!Ud-%ksb?83iMuw|ZLoT$pJDn&V+su^OzOcYNQrCVvm4W!9)nKVfhrAS(vY)p=}jfk;HVs4{jux5mcH5Ef~lY=IQQJki2%nb@#X4%~~H?!JYKC2Q4`ltqSF5=9HvdTD|WdN}@92^=;hjY77v8XkjrCX^$9RzFysBFbqb1Uj9I@eNXMW0=ZMRzqi-Na4iMsC3;a&tn{kTxb~X&can^noP$QOW1wQb{0LGvuSvXKGB!++a*801KKh+2i+CZhXtwr3Ok*XU!&sY+MZiJg(TB(5yKrlNLdvdHfu<%CWDeonwffeIGMpux%r3t=mU^A<Tq)Xgj!(-#wns5kiiBHxVlefKeKZf~J9iG!rC31A<)SASVC8PkjB*xv%oZ?vFC|<JhxZjD6PqI`gZlgcc)vPWqN$?tbmA4<LY;M6!uAkw&9=kBHLh&N=!05|!xq8X~$I*g@iw9eQ+0#Op(JP{Jc4VQ(oUF~)C60__@euc03}<1*3laeae)ur@A{T9`G#xLlJp22ArI0>P>nX&RP_j0hE+t3r^GG8>G@Mx)c9aluqB1)I$$zJvS-AKtzPhxgFF?%-a0upQ#Tef;Tu{^EB-L&Jkcv_Bc+Lqv!u9WtQJg+VU`vC9V13_Y+EWKD}%Dh?2c*ry^vrH!Sc6bpmFI6y!oL`14I7s}KzNhDFtP>ctxvd~$mK>MKMBLap=7>L+Xs!+o?z#z>G*AxUr>;OS1kcpxgVy30pQ1&q}cYY7$b~lR2cZ|qwfi**Ldqa#eLS}SBx|pG!k66<xc)WTirOM1wld;4=X&{0yBnfjb2~6UpC{vmkm8W4?YGF-8O;$;goK{7tc%CQX$}=f**FaS-SXhirup0Vuq-rZLFc|`v<VKA=hE{lTe_nAe?&(8;DGq}Y1P;ZS8ku0LMZqxDskHYocJ;7^?R#Xa-jS)jr;fX9*5p4~5GI#Tup339n8dbXk%KuC=i5rs|48)#LAp$?$GLcMax@u=!IY^}pi&@2MM6Yo<&vhzRaq!aRiQM$UzBsrE;qKxEw)<EgF489p?IpM<)J9bjjZRw18v8m16kB|bcE7CCKwnP5<86TZR2kLk@Y?K9Kz@x7$F-58EntBepheYjhQ#z?tqj@IwaLJbQp<{5#S|cCPL<-fPMr9BB!dTw00`SngIX+0OLRa93B%1L;`t09*1!}`D9`W(n(Gv)HpR5mLf`sW2`~O03ri2KoAHL1OVmkzcRm7;;hmVMNB6q-|5+|ro8~5Y_BN@-x9LFL2d2^TpFeK5kP&0i~?_r<}4RA8(191^C<hN8{Z#bW^evN7mtieE*R4A!evvs5C{Yk;8*NFYS(Zl&yK7K`}Dv{?;p*E4=Jexdu(SCxv<_Fsf*;JTY3|KrgHB(E;5UYvWx&Vbl#0<1dK~Q&M}-&Dqd4xVqc`dbA%F`iTueOh*L~qOl0f=d(6X#C%1sbis4p}X0S^Z2V%UmwXIKZmC`c_Y7M0r2L%c^bTn2{`H<5itT78WP8@;dI6J`8Qg;l%TsXq!3yyvqne6(d@eG!bq(>DjHsq*aX>XEQnemIcyw`<r++CLy3avKBANG)eg>WY%F|aJpmFq3WCYayDJYaW8qJv^AJgnEsdT%G5_$WkKxdJewnC~a5tV0F%T54HnI%KqxjPu(Z&Gbr08|*J2!y<K%`=b{BL%ybda?pE{Y=AWBD|<Ku9xw%x-DArHA(!k>w$*KOKtyqIMJHu4JRY{fDP*b{g7)OyR9~lla>c5d9f8gM%cIW6M5Q|akLcIQWP*Qu<9NkXGpo26;o`q^)=dDa!<G6>3KCimxD+ip=7P*FeO-1SV4CBz)Gy}^qL=c^4Fxc4&td>CQYDTX5w7Rb{e0bZrGueQW(p-Fom(_Upuk;7Tn(ragcLPvg%0%9usF@-1d;~MEBeZ~28HgB!DMNzAIddyFTFPr&)o{x)QXPUtAr%XZV$J8-9|EfXI@Zl#r`Lk94Og7RV6EE{JQjOJChv%M+MA>vM8OP2SU69^{V4KwED0hx6C4GNx63%JO(}vbDO(<d`PeeRtB{S_+5>QtdYP=Jx(&N^QJ27F-!8y>xhjvtqndRdeYve<%WPxPuO;SZ^4Ud%<^8YtclTLvNQ+(DYHOWA-gDQB%6UTAe&`auJE0z0$40%J}tT`OeKn*Ni|Vu@{W5MopV<d(1t`N*JMxv>by)?+jJgR1RfT;Ik4FzlPHhnn}Qke<tj0$ay19sX;J?>k3B61NSAq@kKXZsh8&@_TCn772r2iXK2~y3`7<i`ykpHVxT2(>%$;Ndok&WUIuL9sL0NM^R8*j|JQY12alN>ZpO)N3um|m~&K4_GLj~Zw7<2V-4nWFl>Znw#!uDby7dHQT<n2-}GT{#xE3`R3r7zxr8qJsK$H-tb^&JNV3?9|`j~780MDU9BWh>FqG8xgI(k#WL65MBo9yOHsK24=IVXrp-0B^H-N$BiVXuFODU#>hAu@v)iE5_90*VflQ8L};2?a|A*J&0(TT1k5;nT)fSB%OFI#sQQT8Y^!bDK)opdP-Nn6dL@A?4^9$>b*y7k1{$6#C{Gz1bG9v!ES`k>CR@rV)X8j%iDWIq&dEhhG$b?_IpCOOoMcvWcl_KVBA1MZ0ai2PX6*T1{Gg<(=G3o`6gs@_7t})JL5KGx_J{DYV*Y)<zC<^ea1UFi`ILZ%>xxry$zYrpp!H87vwdc`%$!6+M0lQz~yttUV@{%ts6$<U{d#VpBpeOaqo?wMG~3B9$i<+E5Lj0eBy{}WPW6EO?QQznn#rNJEV021s9PXjMeGeAnYA;jqs+H&8ijGGVF3JPNxp&ko!&_QyquXEkF=ye{OL%3#WuAjZlte?m_@2!#h#w5lYDp%W20rE+UN@gk2BC9qT24Cc-RFWo^l*1K)N0DYZhUTXa^-^1-Ht$7F|MLx6Xj?5xQoy3jlzFKYnyVkYpAH9Jc~PB{!3YLDY*RN40xW+l2LHc+aU#Yh?~jX<6(ziMW4)pk5eXhsQRQMO=|fCJBompFQU<w(6EN9_ZUZeYZU$loy+`s7;92Q_1bx8_$$&x8xaa2uz^4(7Z(5Bbv9Qj4!T3JD#;Mspj}E4-edY@+TX>d={6s|;gWjkA#kKPI~Q-xs+b2CVNV*p0DguFzCi>IIK()F<Tag%lf+Nki@a7)XBl6GV}R9;u;W+prrQ6D}0Sr&INl4RZ3l=ZiwA<_5Ef=c1ynnnkc+Zep#-xmSy^Lcr{}uGJhXFB_k3%{APJp?y&d(Gv0<w-n(>C6=og$)cg$BP}XXA@nAo;}cxp5_dsT6UCeLiGXS=uFE!ypq~wE#sDx})4Z8ywL}+gZ1DT#CE7_~4M9Qi%0P@gOJ82GO$PvXwwavAvu&Dbjb`=vx0WaQ4gV!Bv*#|Cg9Ux7q<Onx46Rk)KyrtuT<0I9iN2m_k2A%uloT^_XtjxOeVaGA^Jb+O3BSBCfdep9%A{DbE9|_NG*=NX>5o}Dq-x~7$IgQWaAX8V_-?m0T5r^?kThfxb6}|*m<)uM(%q&UEY{p@{>-mOPe(5OGv4(ib+C8bwwkbXzR3o~6veZ4cH1!3X@ua1nnCOUy{hV{I9m01kE&KU)m}}THQBskj$?FH%llyK&qlS<ouH4l0H<3$bv&cD=pd9Oz}yjt2%oQ0pQ(lra_Ku~m4<8i?8#}yfj`JB=iB6StK8Mn6G%9mt06JQCD6a8BduE7zCu!xR|;_CCW{A1<wG?iYy9|9$6;kxMKOJ>q$vB1?o$THm7oZAV<RlBqt}F*^>xu#lYA<_U{^`9xn>T6Hf2NUr!Fz0?l{=#7BqA*NA&ZUvt-Jg9%9DEmM=CLXr;NxZ~%Q!$TzspJESfYXd%t{VRwQ5c~YsA^@|6W{0Vz?XKV>`nhBj<xGfgY4aW&S3%}65@Nl~nv-5@Wx-4OeZAA6n^%|K$E5lxV&!X@t|HPc?>#p>_wP^Q3P_&BaMM>9rwDO?sfZ{%Qmc86aEv}hmJPTO?J=QGIn8YT8;%%v(PG37sCTqc8o3%zaLCy6q*Ek=ta<jE=WY7DWduU~Ad05IPYU8eygPOM17!ehm%6@1~gD%1$*dkmqT4BJM7Fg)q>X|pDb6ADmDs?B;O$x<JI$h2N66i=#=to?2Ho!Q~(HA@87Q*EzgW^uD_{C?}G`IA6()@_#F`0O}up@JAp!uta1c^p(79bDq;L?AH*wqp|<{@@`k+fr>)_K`M_LYJNH4V`^T^1`kdGcu$EVWu;X%Lpb52|<eJTx3w{p{1!#zOZ4XkR(Yz!GtNy6vIFG8gFx(;$#eZ-q4`<Q>gvDh_R=Avir;&KUDAR2c#WgyA}{qHS9!o<a4vRn+HdrwJWM7)=y*$u-2B<!N__B*`-b#$b7v+`)8TtQe{Ksmp_y-8-k)G*%ska%bqB&wSjaCnjK_+6(R03x}%m><Jd#kp$Ed7A;BXK^qVhge2UjO*3#w)Pa88v(#HUS(Vd>PhDL`lO}gbUj}S^-R6uB6K~;Yrf+#bo+t}N5KdSJ7Lec@f%8^f8HQAITZF`N-($o}HG;LcK)L0iU#eatY-Ca1%AzM|+xE`KwR29cy4O7kM&%EbK%)NTISSnG29)yh+~4d^Gq3D=>GEJZhl+-dfjp{vjdNHbn^n5?fy3!FLg`!NmuO+drH<UUv9z0!BK9u33|&cz&k5Y}y-+Rk=TH{w_>AwlAnw!SL|imqOofA6=q}qokBS92&ZkCcgcRKaL@_)hb#t`Ub{X{h`aN-e!#Ix&;7NQUpi>`G`n(CzqH=B{m8ra(HLR8rsI8Mw?hEG6Xk?(o7f_0{qT=-m)$B5ej5v_U^$TL%gfty<OL}Ih9$j6^b?$xj#*vn?uVhX(z$y%QcPGW`r=X(dthfQ#V#WHAxzBTU49sMzHDaNBj_RQ+b-Zm`otl~REFx-CIvQR#NUn}a@;#32%vHpO;TT1zf~GL!szkeStX@q%)ez}3MVH#5g~ZGwM?sz-4N&?J#2YnhP}Ob<vc5#AZlM1{5FS|-k~+U#_`&Xzj3GN{N;=(8LglZQU6yA|>}bXS1?TG?5F0|+c;K;#c6+OA;Ha~l8BETK{Kev7HZuk;8M0owSQ{eT^ry>r)NeqnIX2F>Nh4)rPKdA3D_yG?T%N#mVaOe$G$Hs1w3DHiqWeoiq+g{i%uyHxrNJG*`@`z<2J>$g-MYBvwq4KP9D>CAp_emTem<gtf$9{naGvH@wJB27z`68?T3<T2iT%*t9-uDhY<I9&%g5!zBfXS;F!H?~Ie#uHvpQgNKNS9Xk3T~bcPemVWEMsJ=7ro&bKE<kdV}GkjO8UL$APY&$@lW(d$N0^I*1V=p0oH*gc0oY%CMWTRS9tBk`reFJuX*vUJ`%4L5tPTXyzp@3FS7pG$m+NyGx@l`+<|~v#eX@dHiB_2|)fwd)1`|ZmHLc$TVZ?Y?dl#*o?|FpI$*aEvOP`{oXn(Jx7Pu)8&g%nqrucb$f18EBKK3s~N>Yll=6vK`R#0nQbc@!s@O<+_X^owUl8@9KD#~CNgkxhmP=~?|8;k#4W8}>0Z2sAKfyHYl6JKf47*2Ji>?-x8(+bO%El56zVRdveilcHl-P!Xp&U_<nvHX!SyY1wiMUOCehal<9OHbzGOsRDZ#_V)GX#{uGXLvQdRcFA&t@&N8HsvW;rGJWfFU6{3JW>dwW*BTT1kjPlN}OHiR#FANz`kW&>>43#U|EGUzx^dxBKbjA(N36hw}vR7MA81rCv!a2X>rFIh@W*A#-pJt*hu$}CdBi(lDnNB4BR_kXF9@jyOHGZ-OMvFn6F&6)(jqR1!dWpnT_iK9${<SrAv{ZP<52q7M?CvZowuYiF|27Pt)d@|-4gvSWYRY?M?TbwA1W>E}9&?i2zR*{siKgkJPVjMMVgNnsBZMiK|>)zAAHE>rs0FH5EjR60RfYxo{V+4Bs=FN=Ll?jH(hpiE^wA%%^QzQl^I{_e_mnO>kbjtHW6d5@c?ODcyskPjEfmydHa{r6kO=$H5I3Ur>uA8vcs@2B^<m?{_A9kSzP>|{WohU2F8a@UrCh#eMS}pR5)56IZJb{=<Hl=}VoPyGhsfyf)eP4y`ESJrK4~P(P8JgQY)=J(Q_IjE^VT)AQ>IPPqf+@5Zn{xZXDF2IHzqd^a9<%4#2L<z@GZ`@>-L{0XHD^7UN&(;0$V#??k&)S!9ZC@+Lc;=&7S}nGaugVWtI38V^BSy9sad=g*hrEqpOxr<v*HrVM+td0=0;|c0fLeq@!<u4r{&>6MUsO+08^crw<R8-=qNhz=7gkgGTp_QUPO9kLNjeai3LEUmiC6N+W3`I;dvwkZkv)fzJCeXMKN3we^4i2ni9y=HC1upl-SU@j*{5>0ji+o^eb%o^Xw-DzE({*Tr#|QmYyOn%BAK}Rl~eei`vIKYNN;v9j~`Gu&2L5RyIrz_afIK?h&&vsHP<hJW;-WxK%AyJhP|%9CXn#aej(CL>`M^L_^1nS?cpfbYh3Uu<jrUNu_XwrPA3J?sApizIEi(p%gBxfs}#c6U2#BU%34WuWOPr!Gz;3f7td4^wsm@qn__;#AVAYks_pajP-tvrv>TDvyFjoP>z4J-CPlh5{Y90cB&uX(g|%j9Uc3sK`i0lV&ZK`jIa6<C_vV6DpVOoyU}HE%6#eKJ29};IJOL;ZR!}B*)Qy)!gQ#TNpz;1hRLoxy@+M&#w?fEi-M|Yl-NcLluLkLspq9W`Ls_;7<!LX>AftL5eNsSqV9;&VWRm9AT@>b>Q~ndX9+rb+|R}NkO0WwQ<jbnhjzXHQ2KJ4L|O`}fDBsIZG{1t4|^V7yqk4UfI=v~BzQuVv+xaR+_&Ly@VOjPmd!%Bw)WhyA}RSQJ8hZ}2n+=0ZVhR5m}AZ)NX>Nq)^bJE?54Gz;aiKY3_r`ow=A&%RVh3(74<Qrh)kiB!Nz>}_fpVZ>BLoN!Z@>?t6@F2yeSeJB&jGznMmw^fft&;6{u8bXvk6z7@`vdrOCf&0K*aUr|>R0y1kH{%z%od)FolC6WTMk`M`?$hx+0Tl@LcD%`zj@zZ;98@DyZnJ7alQYCgIslI@_9v^Bv}c7iAz+R8lnivW}jbjmW;s>&%?Gf3V&#GLS7z7isozRXt?64WCJL{XOQTMs<r$Y?x+a%gN-G-6D<^FlM!PA$5xj*}=XuZbJc^@af0@k4{9_&m(><vB7^LV_5MPjTvm_!#>F^_p>V;bVwh^d%ABRvVE1?}A!RZBhJ1RZdk5ic`ZF?8_-3&YUtCD#OoHFZWGxIEGY@Ayn0<j420UXvCv2SNBYiI%UL<3QFXN=IG}QRWp?vmr@|q&%mkfFB8EO>C;cBY++;pr!O>ecbzvR&NnWQ>|1+eV-K)B6oTAJ($NW3MG|R>!1lm=#?<05NvtIrpCGrx+%u-K*%~~OECc39p5Tfnh|6%7aU+(A5E+Y5EG4pzTrzK&vkPOtbcI4~A}9KI+Tu}48iw^NSeMQ}B1Wx2_8Yz0*s{ir9uaCYs@b?fgGRu-<|QcA$ewC3FSE^|*_<wtB`GB9*oEnxaXzwK02P1E(OR+I67?C$xda4A^J^53!#iWW_c?rTVz=5`o<~Xld{Xf(qn_U+-OTvEf!K+Bm)3SJG+r%JhL>thze&$~-S6BPexOjBZOA{MvA5b=LLhm#4(?qVy%T_LXic|N(ygSZ6c#HO)^=w+;Os$xJ3`<VC_lBK@cGpII`(g62!l=V-(5mmjUczA;%l>QvZN0L2ve*P+p-DneA;&??>nz1zn0H_ecn5MlMPz$Z>Ii2pdlni53f1<x;5SX@T=`~dL%f}L_cU)s=otjviPS;)9A@JJFd=B09|FCD|BIGN25fUTGNFxCOE~8wpqCA(b2n^%TTeewkZFe#EXh3l>erJt9Zjk=Mg4=%YKaGT}8|f<BFYC(dxfDEigaIp}37KUB)?oU;h$_{>soc{jvma19bcdD}|q4b5l+T6ZTKe1zYn<e1^~I(oorjva4*f^P6m37|Ka2pr|v+78E&?AG@7JCXmyfA?gV(>O!H#U*Ch(tA<<4@+d<<b^w=14EWF~|6U*fJ*@d-xK1p0UE;RUuhu~qoa91J>!~KD2{h^tm=Pu|eVNeFx}3x@CUr+QtY2^H7u<#yzm1`8L9|T-i(0%6`{B*xRO#jY|I13EF2-Pzp5JrcNPQ#MO1zh#H5=FxSKb%;OSjnpxjo{^;kXr^n)h4UZmtD}kG~%gUHi0gCa()RV1$*Ywrqp6P+j_n5IRSM?H}wI0}ukK*16`>O@p>Ug_JWeRxI8=U+!EcmeJVw`Q0MaO|whBj0ZUbk`pL$pSAFJF5JiJ@?&`gPI~=AflT$yt2Kei*M$o9cuDHv^U-bJJ7`#osQm3InoM&*J-RUUbv~#*k;ohKD_kVN<zy==hx5e<m*FKRCm$uW<d=%jI7L|{rHN~qo6w51r}t(7^Ci4JYak&#lT5s5jqmnqe}Lxm0Vv*-6z@aMZG@!tcekwIm0@`5-uGn%w3M|-yQD?m0z_$=$>5h}kWbRZSdTfbK|wzKF{&60%&RH5CD@XrgVMY?inRwPVet|`2+Do#yjnkl8zx?)yu6qrny9nyL-+S9LcDC${GwD(vyr1X$=oZC3_tWEPgn8P-5MEoO-aAtvfV;dHHpT|-Iz`To#Q{NH-WiDAgkq*ltMp*`|S5jgmZOCjF&*z7<l%Bs;B8%8tjMQSJqg+9l-0kZV5-ZcM#I+8*gwqX;8_OmdgGz)WGiAkBO`Lc`E~`Vf}><TZCXVnpA#i%A%M+2-+}4*^8t|Fxj9}X+IPzs_~E?ZciZ1Vxev=W1{-`+`r&FoYrhSmOy|k<)%G?nX3>6yS%|_0|0BPFfuCXcunQG>3pAj*$aqQ(vMheSbL`4LB)mU*hvOM{&Q7^5b^S}i{KvrbbM<(@2+WT`&3x#Q>hqc)tXb2^x~*4X<VF2LtfHhzsIF)X23~*V5pd+T9N2{_FAh4ibcE`h3G1ZSh*@C$R7D=?e?J5C*qWN0N7d!Sm=vLDUiC(t}?BCRbO`1B$QRj%t0V}&{8}(ox@AvWhtO2#Z(eJQ?{R#ZSOzsK<DHC5^bcQlSwaqbslbX-TX^nbVF+zlwPFQS?uOmVBGWS)kc3l@fmH1frYM=h9e?V6z(;n;e^Sf#UUwmz(fcNk7ffp`(hA|!WZ#dPy^x{axmq1oD7J}_AV#VV(88}3O44Tm~a`VG}0J1qP4I2bgWoI4bcXIW1(mq8;3Tyu_2m`=x9|_;Nkk0BROZ_0>PT|-7fq3uxZL#d2=}8Ar1YR?7Md<&G@~Hd*gN{8uNfK^f-p<gzaJCd5({8;U~p>;>b}Z(Yp@c0H<=ez5(N6nG0XuQFbR5G2>g2@Lv><TtKw{P`iAfc{PMJPe8Y#W)hr)B&6qExHJ`jHt_?I2I0-37%~#Jo(yZ%Evqk4c0t(kPM98maZvN!Rz<1&ft)yT5J}&UXC(;&(tU`$($fr`Dc8@Z-9E{V;)i9EyT53}o@I$nGQZeg@{4-|2!LMsHA0)_B%g?Dt_apO@e{^UpHp%7;{J?87Nh#43@E0`+i~y$svV{&M_c-|<{D^N4;?lu0`zt%$f<O6w++>N15t2uSe9KunBoQChpZ;9UIJ7}^X9g?e=^6^YXfN_zQK6GNmkNTo<mL)SHfc*(#AUq9F7(mZsEfu0m5kOabgR<b=vh+TQ;?&7*=hfQ>7u#fLvt@UAL|pdUUun_UvT+D%I0h1DEocQ_!0)H((8-UG^75ALKrU<`KfVvG(#miq^$JtyDD94KqMUlwYXQ8KBC?I%WH2gEsE1e(h^p;O1UCWD(O&L%+j;|CMAa*DJ7}k2r?!<BagI6f1R)_miu+ScWu0=Zo#y0{3O!k|=4@|2%c<Ci*3cg0=~En6OJAN|N^mNL$a88x94WNmNZo#oG#pS5@XThTvs)vn9ey;l-N{i8P`L*uCn#DwEo6;y8p>L}+d%Mq(N#>(>}7bj$VaJ0A~t^nrilEI|pYNW0{^sm)nlF&lJ|{lDDIWig<A2=1kGdZ)owE>^3>*IpoXyQ*Z#ZgR7Z3i@m;TQE_MmZ*TuP&jaHN!Wtrl>fT}r*nXxM`Y@F+ZL1zNx}<zwIDTDu?8-`c~&Z29WH|I6h>1Qg-J>>xjNT{z7<(M7Q%~8uj8!gY`spHXle(|&`z2yHgj%6G%)$E+Q8`p71~5a$p$8ur_MI_yJ~2-u5W(C1M69TYbd=yoZl7zJVL_Pj5)gLtr`1H7?A9(TUFNj(tS+sbR3hvBN-;ZFJW;)HY==3$|<<^f>I}!HGHyUCy(9|j93MU3cA$_5t`w1`VD!G@WXglMS7JG$sy@TR|RdV1)nLpQX(k4T0pF9xCf2{|0*cwa^&P5ZJK_828wknUeHbS#UO&rx3kh&_;3PM7h2VqD!lu-cQDrd6xbV7Q|Bq&Jt9T1N}(A7k2a%qJwJR%=2I$#XC{m!$P1Jb-2$+S8Y8uU8$OPRmB=eO(d|2fSQ&PS7q+n3|LTbqf@EWXvwa@m{{rZsoq^b&NQM$`;MiJVZgY-VM(bP>m-~5XK8t%8MOu1({>Rnfbm9Jd&4eGKg1r3s9B5d#pT9gfkbZs!9|A(@P(kB>D?HSfd6-aHTpAF&*3ctj+$o1(lD(!-4qK85DJTfk!3;?-vapsp|Gw(5TF%D8lsOjGLN`y;dC;Zr=#{sL8aB)wn=1iOv5QFBQHdvx)K{?w&9u}do;{mP6~M2_5lT`p^iG6%@i-Ub@$ssEdO=y}Ldj0OyFxMuQMBM;il2MP9i@`x)E*o>+|_muMU!u6A^>NV$=XHHfxsg&=v;MCs{H(V^1^1oN&vVwIws$uh39mGz|&f|bj<pk(gsqf;bmU^XSX}f!WHt87zlR%CE0edb}y;{44t;wUm%0bl95#^9}E?L4B0lLqKIhE17`~ih|K5lUPO4B)uJM$kk)Hb+R#>jk1#LP<Nag;`CjKRR#dO6R?SizB`VuqD5*N_$@FUFVrU-fE5aNN5{X-waEw!{uv_M@ZH0YHB`%7TFE!tz-IyEeWhJxQgmlD07v<x$l$ZmX#h>s-e?Ga3?`fMr<TX)5yUY7R0MP2zf~lJiy?CwprmIQUhr&=r{-LSqsGX?{PfLfOrd^}x&nG8nks*igE5cVOJZTes;Em*+JNWxT3W{GmPR*iy-t$eAkw=}1Y(xkHRtT2)ZPM8ZE@;!jB%>Xuk~_wUV%^j+19UrQPL0r65IekaXY-n0;=<`MtM$uiT-h5dnAlxb;!+NoyEn8BpI+-H5W>EEN+*12P>kIU(131p7i5Tb%P{4v?I-Ox6)lXzUZFcql;p6uvsAOsXFJJHiZg6kFy0dvkUSrG#){KMv|`WEYe97x@6uf11asO-iIF%UPVWW%chsisb0*7rpvHN-sH3bQ*mMdiT(He(hWyO_$+9;d>Z&eUaU#Ael?Be-kQwKHz;w_XNDIS`B<Ew;`<x4?@rz!2&)uO$r`k{?eUh&7m|x09);zPm^nB8&$_}TRU3BK%x;BG6;#q7JKoW@<9oL|COh7~p8I2ooCVZ_%3^-6>&x9e%iPeWpvpbqjtaVt3xE>tkN*mxJ>$7iKlHuk=+S7ZHlD`2^cSq_D(O41{D(;up<SFX`!OCc6go)qRo&SDi=FSmpt7J8baCWB;&qA6xPC@jreRgehvxk9}ILnS4-C=>DY)RehXY7?=lW2}OKsV!Mdrk_?bb(k9Q^3<v?%*srRHXErEr)Za3Rl0Y3A*4y`#;M}w>wpvAv~dY$b`Um1T)QN#V31>37kEIEMv@5W_{5P8pPn7yX3}LuNCIyH!V>Gt)oL)S{EP||LlSFtv7QrSfq!7l)RSUdMiV0Lc6bJw<>)xg<QQEw0BcJe&Q@z4z$&ECdXH8o&Vo0#ncRsOc^B(W0}9WhcQPkYH@kEPoGlc33;hihrjkeLxj}UHRd|j$;O9u^8|#fF~*wDxE(<1N<5U^`*r9&*6jX>&T1N<2Ft9t80FX2eHpA=ipMX$2P%d#JxOV%4uoe@(qYfBmC9cW7@1*vJ`N`FVidm3FR!pzr^6K`W_;=qAdF`B7y&jqJZrBbJe3E$5cp8yO`V4*ZBM|2NL~>99*a9awhkOyN`;5`%6CXKQ5Ni7-SW!=ETb~zbY9vf;_SLEB5`_o7l<L#$d6P|*gDu%790?%(#?3iPnT>~rKJwwJRpyWl@#PFUgZ+YdodbvAkcgF4|8YVd2dSnHiAc}V2~OdPvUKtOjps+pjlh6BC_~^s-`@_ou3zaf{HiWxs%i*ZIw{1H$vhb$%-&)`-M38VRuU>-eyI(t<~q8*sB;&+Lw=Q?^4k~+Io#p9HYZJd{GsbkpmuYOy6wQ46QxVV8FyqG*AzD4**-Ny+2g55&r^2UU*2$9}g&^7$&ooJuaHdy<Y##afAQfo1jUi)CTFtyIa2+HUKB+7sVer($cOpMtbf=`b&$J)f>kB)W|+#-gx&enXsC%cXHcYxUFLXiY&Pu<rxH|c61}A!nRS}LyjJQzx-++GG63#kYVX-6DU&GxiqFAY45md46y%3AC8HSYOkYPaK{p%0|6Vem<0gHj?nHn#|PXzvDNLNry!fLcuN>rOF>2v)q(ZSjB%Zj)I}u6!H*~U3YU)(u5||%vviJ~9}a>v{&DtG$at2Vh@BG0rnP$y=yvX=8G>yMuIG4b70Wb<Ed3m$PnbFYb8k0JNOL%%Pu*lXwcsT|wA`H=->PDDT8!l#X-{t&M=S&p@jue|OL^p^R_*aD1CMOWjJbD8k1fe)3qWXTDyA}VU)5LRipp4-lmn5vF!V{%cx#2A9@1zL2;4tgaMO3K3qQaQuSrP{>*HfBUDfR%J_|3&!vuAVd@4W3hVpAGkO9F~_)LD6+P1jTW^_>T$t-^$LoQDX>C6MI=Y}?2<wSUNQA}ZLWBGlH1O%U#tM2?ywyls2_Dtz!1a?$;^9=FVVu=FdeK;djIEaC50X)AYy+&d5Qz}v+ZIRmX5t@QQKjKL;!Bp$Vo+bU4&E6s7{?){-2#sXgu^uQJN`;smaJ((ngn^*GbK?&=gk0_zs#8QR&>Jx`GGX_NP9m%>7;nK~Len>nb@vflyQ-eDBxEUX&Aj({G5548wn@$%V{vvs_YT9G{-V!6xmFYRfKQ(A0#3^hWD<Z4_%R_PL6J%42f7IQfS}IuQA56>wZvtF-7ZUMW3uxWmx{qQ&(P`MI?>d$Cv-fEAy99OB!YQ6^L{hsD_%NP0!JJf-e0)DZ%_cwz)Gz5*R3d5Ibn=E;xP?jZ(UD=!BtyPbzN?1d8JS=m^AYwFy~<;H{8axa%+i^OkPbNo#efa1ehLw(&Jn9r-U}6HL_TFO<fm$gB^{4Jk)v#I|$QHr$ybwX$Ft~_XRY>lBbC-DoX2Z&8eU@#a_Y6Q2dbnrgMM}af?TjOeg!M#nx%A{ga*_n#05&yjDxIc`A>>uxRJeqUnNYvKU5Y%%iHXPiulv3=hiaM_JOW%xK4ckjt`l17yw${jz?@AR~4>0gjkQI>m&d;DO47RhcSvfML7^VRJ#|{Rv*XT(G^NW7+LQ4Q}Ws5yGpyM31er_4x?GG6F(&jc>au93So@`KQ&eCjEiI`QQNjiHGB&2|ED=*XF>0)mVF12w<zX5MVASlrFFd2Z9B#;?eZai1h-KR>7#C@;n%{pe2`!#{suSf}2g2tCM)4d{z=@X<fK(-TfJ#<ZRvGT_5!8u*{5|f$b>#-Dn^qyTTmhb=o!Zo_kV%Kg=gCK$3+DJGc0K?M#}I^_Z@B@qhV_t#z_C!*fD4F1s{b{JF!ctBl{gno)=XcFq_kcI2bCKEltBOQ`GMV!fX&X*hx6zUyTh;HAA+!wvznV8)XS9TZ{B6Sm4S|D(2_eXb0k_{{Pfd^?tJi~}bue5%`nZQ6J5%iHIfO~_Uq+>08P&|3pHz3K#v#xI!?qb#0u*SEH^dB`?hjtlH@hm13hWS86Y_WF#(RLyG==WC78t;ak^csN=It^`~1eM59#Hg#QdmC79!VMXB3y<6w-YjmM=5AV$zK?!&3yY4xTBBB+ZaHKegBq0fiYz0im=nDa_x?5^fYX}x$?*^T?1m44BG##*);JV6UE4*OSFIccl-`w*26fC39x08((!TXfEw%2dq8_wsarR}i}s^<gj0~Jo;&FUxGap~%s*UL!hkZSSmJ0{Rs(4SnQJj!430sNVj9h2-A1(5~|*BJ_Gb-*s`XfJ1(sEL8GP!tgGXk!b2tQ2M4_2>*@ph*(cG8-*5P$7f?&zal$FTZp<!6CqERLdu&Pd*|h8L~+M+elP}rr~n@&C9M8CzhP7LhdQUL_KmKVP(M>It|!Y&BuV&-Vr9-qX4zN3EWueb?yWXXE&&}QxjF*l814^>bDcS0<Ir1M`&1&y=H9)u>9;!)SoDpMXjik_xu*6RbShl!+M93=!-jnHv4?7k$EZSndPM199i}qGhZQ{XE2U5Q12$xkn4BxGK`l%z$#Um7{;9)jFj<4nU?H_JWQ{23RYFEMq8)mQptMpYOR1O9yxap$yO@|lBX)<!O3ze{66k}+36T3$=)=`GP6-vIFw!a)VwQ(cotdbnv)r8@rn)l&*ZM)C3ZLMr`mT}|H`FvY%_T>t$-)8tFj$Naq1d4P$foB-;ly*H~uH&6~6VbTBG6*&y+`d3knmb5#wROjjxtmi6bi6QUT!THykvz0GOK>fanTGVyoI5HCk-*F@nSX?)4riBJ=S2&R@AMdx%imOGomWZKZx153v)+3?Ag_ph7pdB7?TlZ*dKUJrDL$ahX43N&IXi#rC5*X=UsAqxBHgs8j&;X#hBzz&AY~NXK*s={41nY1V49I94ysHb{|&!gFl@8+9+f*}I4zQQT}ADJm-{_FwVy!E{_vH0V-rRQCHq6>t)Fk*B*`u-o8x=A44<eTbIZ6zZIwiyvj1{n%l_K=bR=h|)aa4(2<5qw~zyU7CaH2^mEf5~iHW-lJ4ygTJRLn*ERQiU|*3ntxOASEf<<Hxo<6ec{Jo5KO%qWv;)|0>tsohq_aUhx-}D!lM_0D%+?_%l@MD@Ds-*6HZmd{b(pH8Yp9orYGytTL!3eFbh0?G=)RRSxj!|f3k26vJQKx#H~=2>$8il$VM9%yi;Jsg9`k{qy#Cu2^lsGG_?d$h{Ak!x_C00AkN{G=L`H`BDIl7maY#rI;5&kC{nsU72^VK3{hbSJh7T+GjHKGHy<?H6^?q;r6w4wvrQi0G3C=ZgX+)B)Ww2og<$m&5F4tsQ5>N|EB71n`M@qLVAC90yH01W9!+EO5)(|H>EP`{9C<qCF*(M#NW<PLW54mKJg?lvlm%h)ZbdJ#dMw>c^vEEHlsTBwR}0G;RV#u)Ma4h6ER_CyW{8!pF8d2mHq;yD^0<qk-SJCcvz)BiAsRL?4(=hBL92B^kSKiTVb%l~7GRVK@4<){<*~yayQ1)`Y_^5M2SGxX-R7}zRI0LQ(WnjV2ap-C(pv{oE}}DdaTx2xc%)(uQ6luwKk~iJMAD<luUVr?C|`32${@xdhCHBK8ZjD-m8W*=My1FjNcN#WH!9n^FIR3G$kfIn2x3t@^q8pqjp1#FaK|Q|Huq2CW|b;DyKe#s-;@S`DYbfdUfzJ;p8W^ANU6X%|4f=gF7tmNv9)|pUA+puAn-raAn>B;h1nt|@E?JhLX+(iL`qhB<Nof<gDcAdvE*|}Ego*rx7g~*7akq_QjRuXN9j&WRv=#U>1<AdEmc@n>Rt>dS>ZnDE>svp`Ed&PzpeiZT#S1XMp;BIVn{fAUci9$1fo`U1$7n;*7i4UO0h^ttl6dD`QRdMTeD8)t|N(!4JYa2*aVMq*vdmAOB-;l^+p|I$~+{rB=%MI0EiGI=|pUc#hnvI&@_VHDJs20ba7kqBx23_5fHvmYJR~r|8Hq?9ft|X#=symR^VxPBweVJ&jIgJz$MFrnDB$uILN#;qM|6d&PC5hRc{0O+NrlsK+)H&PP+lXy{H~%k2k#<n~)^?>+bE0VfZdUr{yh3h^1GwCm7MS?AvRCWe}J5s76+teEu9<&YMR`5p@~KF$AV7cRgs9HL^Qb#Vwt)IBW~2giX{n|GTdko!wH8XpS;lV`L!(=S!#!Y{^$Y;B#*gz}iQd%3O3=qpH@_qkIscy`{J$kis<IB;u`NvGGAW=EBE!iS}eL9-jyaqkz-VuicOflD{neuHbWBvtedRejMSYDhrRFlpq&&*)n}DOrp|7;%m-Y4bjVh<bbAl83{fWBdjv35ep;p;z?LL(XxjtK|rms=jX|Ruu)4QK#O)RBca|XaQL8&N06i5Gn5o4`3hP&GAiQBn^m-%OJ-9*^R*(d=2+G;p$Gf3E|6ZUt%B~*dDr92h;NZODKagJN4Yd_HyBw6I@itsFGG&+WWSlz&WriL6RO*snpacy^y5>^<tuF0R#vc^b6UWKX-Za&`?rr}mt*@jwliH5DnpD|by(RcHq(G>{tye6u%tqej@m@^y-ISWRc*v&t9~QnOBKr~$a8Gisdo%Q*lZ|u@ug+p_YhU|BCLh!QZ@Mc4F?A7w7J6?S>h~;o^z&?AzYuk?XwV&<DwS5IYM3P{OQXPLz1DO8I3Yu+TG2;MmY74BeGn$7-(DQ{NZ;=hSGe>cS<LP0LaJQ+?PNoejS4QTzB5fN}$-pdbG@Ujlpjk_CVAl=xOInWSr>4!XjP)LrDJkp6c8!a8ZteDvDPKiQ5)KM=D3^8Bq39SM`u-Men|aam)e<ykqR4+_$H?8ivfs0VZlZD<b9JwME%bhgVosA)j^r^Dm9Fks>RYf<6E*B)I0!N!?fMlwB&=z%Qz>#I_=-3vR6k9UQvT0ke6v6{xoFpX7JA)1!uiuoOKG-Ogy(3C*J=S8OUO+_FX$LP1iD2(1^8{!p-5a=yJxX_v7$6dRXk{2G;oz0|RA)EigAlHD(c2o%v_X7`F&@|NS*n{=z9I$pBjOcN8ujUFuM&+wJMlCUj91jBuSU<}bMih|!OVu=A$E#PLEA<V=Z`q|mKOZEGseYvSz=nrVArIUMogg1}F+CFeLZM90%z%;yknsG+=i58}cLw*W62@^1E)!cDQ0i1Vw`G%qE3s+^%Frr!UDAodZAsE3rm0<tnAIckJnz48k^pQ(_0igy3+l9Fpz9wcrD58<)eQJn;<VBgeR9J$pK%4}5m6e&m%bjlVIw_DgV%U^2vmg5GWB?=4mtpAc)v#=o1`&(eS*^lVT1jZgrzjn7Qa1-sEOe2@u#Y`i8V;Dt%+MW<#M}>;vU|TO0*~gf_K5&rYAG2L4~;6QT|~`XL*%{g9Xyq9BBlo0PA-T9m}VmaWB??621C1EKXGEg=OTKZn){!dS_;&;+sQK~=F`7pA@9V5*}9~jbdZZ`?!u{5zKtonxJmQk0gLnQRG?yF+7R#9%_4Z#HmDAM#C0$sffzUBIEZFIz}TG{TU0K>qL%R4kMpu`d&zLqC~;fJ{b4YuH2@dL{8x;+<Q%#@`9h{EhH9ivukvZ9Pjsa-Z^z{0QM$PJqneFUSBS;9_SQjXo&>p3wdJGr!hrzv9Bo@&Go$%ZHqj)GUL<n_E4e$lWl_1`8Jb7>wEpz{Wev%go^*F*oFoL=+R?9_d8SrImtoJm!JL}3EpN<tNGiu+`Yly)*fmkGnV`MCUa+*8a5Gs_Me8g3mlPD`Y&a8>R6#CwC>BzY8L{`}H9U?Jf`;*zmdh1cd}KOHPai>a7*XL`Zi>rw-Z$YC!CR+=khbfbaoz83eh`52#`k`*5xwpNcA-K2TM2CP7J$6Rmvo~Ol|!rZ(Mf=faQ~?JA_uw)VxT&#UF3iis|vC*Rzg0QrZ}YX=R)k|1?}0t3rmxVvz7*;n;9BI1bN1C9XJ6I5nv8OSsw{Ki-fFr{vbt_><h43bCtrwr+w)Ga*~kZp|@*UaajU?Qyf5`UGe+X5vvtz7b%2I(h8o;Wf@l6&+l0wmrepLm~&k?uW~r?Jw&EDdHz3>ouPF**U!g)-z12;{@sbBgO8-~cxR*p^YbTp+uI9Ln^s!lIQ}iKoHWgSjgOEZLp4Iseq)lT_Hb(bcaZsp2}~RgMaxj&#zbF-!G3~vbLg5}zcM<8Yl>iT*33XTb#3AS#UQ%n$cGZdhS>Ot8e@;nx<ma8-nQ@-6awZB@0WSKfGP1M^o-n@$R_7rF0G?!6B0KgDq)&1a!2n=0^HCH#+r&Zu-2B1GuAX3B8ksZEzGkl)9SHewGP!ptr#tEE{!dX)UyQ41<||yPjo@ETY%>cF4-Erj)zRr-;BCjY#G`pK@ln|ke7k4nNeL^cndVL{<Mmt$i*|ggw=cm<+dUy1dK$|>w;Hp5jWx@hyV$#dIaT_o+NY|(=TiUYN9ed7RPF(STvA+P%@xq-N0}7dioc~l7bQ=#$)eP*Z$$M+e`b8rD8!?E3O*d5JZeD+?lxV@KSudTJOHk9UDROM{46U7|5HfCQuPe0>Es)mZYaZO@K#aT$ge6hG(<ghs2w^j0~d3=mq_2NEY+M2^g0KI8vC1Rl<v48QV=R$>VDCqe2^(!G}PQe%U3N#V!OvLHI{N>RV+C<VIXXs0=O2rHzumZeV#vnA4ONd&(9j5p<B46EvKNgBf_#gymnA<Jq9gNb~v8URdIOfh2Snm{(g$>=BF{&n}tFUiTeMxDp;|007?FQC!EqD^8Frv9t95PIl>s@^){vkk<+USDis<Z-p#c;(RpKb-T<;S^#3|8;GQc5REM{i}jZ8z}V+{Hpm!bE)W5W0ceUkyW1;u95HYjLya{|JLosawG_XuoNK{(z(K~+^u#OM-3BrFFH8?A8!Z*IB7V3Vkg1=a46Xq08ELgUjQXAt|MlKoaBif20eV^<6VFFlX^Hw!No{7+r6@83hy{Q*5}1*POetDsTXoD-jbR=9^f43!!<%?65?OA)Ay1m3&C#jxsc@Szc~esGXhpPl3{=Z-D84?Ut(wv2GsFRrGl7Uk74ib5YoHkxdE3Hl#{F?3jeshR+`5jJ9QL2*$Ur5Onog<_iDJy`GO~^jR1;NMv)U!lR5I<bd)W4A%q!e%dims+8N_mw-ago)%Z{=)@`~Z$JA_ba!kc)n0tO~-!j~6TUp}CkfLZ$#5>SrU%5cnru0><z`RCq;6))*gnWO04zt2rmB}6<zIe=N)KOCB@|EcUO4$N}yR}TM(jc|?Aj9%PUf@vqbJ`E--A_zRfmAS0|fXR!3m!lU-9|tJ`T!M~`z4|UPnRR|>Q%9T(I#w}xG5-+h3&$XXqDg5048kPVU8u3iI}@Nb+Y9GvE&y`Px<tQ%ct%wqubUF`s>WVOSWFglyGl*bc;0T}{gs|d4VhL&Ig6lcu&CmRNDA7hZ_bM|)v!uU3+0ye1h%bZz)lg1GZ5vd!EmlMIxe|<%da|5@ULjZ=hcXj3&DwO0rF?G)F=j^gRJiF$EmW`I9e%ObP3w!xe4dAOWce@{GgKlRQ@0a`@#P$C^REVc~M2^J5u<|{*vN+lGjiX_K3E>3=8%zlaqa;FGRfj56<;VUqo7N*EP^aRkI$pN$YK$vxI2@Z*V*$W$|1GQ0dk3+!1;5D7me!8AwB%__*ME;xi5=SmV<|0%7Op<pVpRF(>vIzQpG-vT1)vNO-roe-Ml^Ko6k%izR!xdvB_oQ<e|A0#MsCZ~zI!kX{(8wp5`OTXI{3Q*=vyBEeJXPIs@RPA8P!wJRtdBR5YkR7*V7-mseH^^#KbEpoA{>&lbQWmINISXj}v($ep7mM<SoL5M)|a!-HcI=${fP1duluvWpUA@$FG3YE%14pPLsPZ8~;E0LS#{lWvU$j<XC$Vm_EEbNR&+E!QnPOVDtHWD~n(fvn!8WM!^Q_qZQu0G9yPB^Yp(dn7ZoGD|qNbPvT5VXmx&!~3fFTRgi4Ddoz_KYV#@xEdp`(({MJ&?lGz*qG_-zGz^Q~L1iq4OYb>ljk9IkCmjTa9Q-I6j0!8F>6hZfB~BtG32!RGGumo>p_xt!3k=lzR&){8OFk|FCCrdS3A=2hu})T!O{ge}9pKC}MV6@Ne`H-XaM>nlmFcN!WSr+<ae+aPTu_K_>rQdwHefZi<|z^5sGc)2qqFE+T2EuP3D~DCZrH(WwYKN(~zorr$YgfSg1Rme@1`UybHEx`9v3m4_yy2N6wjmPOK2KdP}VkgMrwz45*U@=YO3<dL=+F%En<VtQ!aY?~0_zz`!`*uIpm#jnItk;Zsj#f{G)>?vTnD*>zu{PBihqShROJRU@GSWw_@l~Ex~>O8Z0XoXlcl;EaiG|{E@00z5E6+-lChcs0)0fw}3f_sL?|6-n?y()R;^0UA>BqS)HF&s~uDL^-h>9TNfew}WQvJ9cWCq+{;CBhF(MrF9BD=HKdYP3|{5$!<iM*PrQwPFj*FXgX*n7a=2vtkn(Nzn!k#lau7A|s9HhV35|I6`HT4mk1~Zbgt-WQ{G*`{OqSbl~bnG=%c~<L(aGlhwxB0uG%m%cL^;Z^NVNDQ8J2IXo7^HV#Y$_)Ts4z$9S)--+)2i2RfUuzL6%kp5<}c8fc6ivI_CyWl;yXwg_`Fvhd`Jp+^gx;~zG-aHNFq;dDHx>5p~WaFs`zdo<bn6peR)oS3SRMQoT#tr>_SCP%v(14?1_*buyc}G|z%g1kR0IkMv0e*n&^q@@5s58fF)y-9M@#;&`QsziK_b)67KJ*btvkO7A#po@mND;Zo^hy>(QGo&yLGPOzZ&l((7T$-3ONf$#3Giy{eH(-WMH$TKC^?<7pbqYSTo73Gi^%S6y75;ClTgB@sT0)emv>N~6MMD{>neVSB*#p9`5y3*muY^ky@I8&JcDm_zY{x$K0n>2$y-j>vJVrkGy|-@5cRd*DXD@3E7RYR%p9n%lRe11GI0w;-#39akXO5`B#q)z(2A$f_;#}4_FTHq5ncFyPq}#cA?(&)9KZtV?E+2s82tN3*XIIg)Hw@Mp=@|{O26Cp;3FaBCcSQ$Px3^a#Xbgn8vA_zpl6j1e)=31H-3~lC0@qJrP?SoQG++eVllp#7lcUGwHy1yM*7#LS0^H`L`z`pRo5E%CQCNHGa0A7%I4U-Tub08LktJqBC8NHAMFs8g6&EGsEywyXm^>~G#GqM`>kTT$PM{Ru=$1M)c<%oI{_q+N2}UH*n+eZE<7mX8G<L6s319`7H6^@!8p{bJIJaC|0KfvNuzxIyH4`*|GeBrM<xwnYp}tsST!3q@#54<zZJn)xO3amjt)-Cj7XpaCZhv>hr@t3&HrL)bWEzX1RN`osL697)U!cCdkx|Wrx6Os>fEcd4e4E&r$DP5%*o!9EQ=2Dp$R8atl8~|DvhR*>}PL$A}@8{oG8`bLfQ6!uIU1aW2jB?Hpn10?>Zh}a0Olb?~bA<$%XZ>UJ8Q|b^rT_2$XfE_j^agWQmN(u>eFuXT-S`!5PuPNw<w?(gKFpGKTQSx8Uxm#?v^^;chT4weDr#NY#VTnfWUDe-Hx~MbKxsuY+r&_6%vRs3dJt@&Gi1Jqu7>>$HLDU=qggq&{AOH;N!vwb?0f{ZlD^BpaoGU-A3Cj!~*?EVVa6l_3V7YN3TN=eGlSXLsAq<q>Gk+aL<cU^uh)4r}CPs$9?0M8d`l(w9gwD<p|DvDB9lKvRMPA(z}MnEA?*6L7>thd1G72=b1e$Z1VE6)8-zqU{01+v_a4&{(rxr-WYv0F>@JdFA&d?c5NwxlYC*yjOD^RS95^$CsVcGry6Bb<)AGotg!)I5H=)UD&k4)ZC~K#$t6e`oQLQfDb0ULb#mQ_wb;=7-S-#C8G>5ImxrCqVI~bD-V!W)LJd#`P{(mKo6Cz5y@OtoUFclkkPa#202L5qJt=C@HS2Odxi`3wvHpfT~K!-BpED8awy29W*4B}A$*SuH82QS+-O_;oGtxAES_kR0P+Ov!4oc0ckkCoX~?WKV>3^7G!vz~a%f<Ehl@!}T%2ZU=e3rcl2m}3YJSD-A|{l>Mswpl=XZKL>SyCtdZ*XOh9^#(AhVIPW&z^wHT0_#f9C=Kvl*(#FYx&Q-89m*MrY}TC}BmTPDWyn0I&W3%}Vl%n|L5RB@~3tb`1e=nH%a}=qxSp-_JC&T^Md`-%BaX?k_7*-GWD-K@63$0x`1Orb9`!$aQzx1Lk4~3sBLm{}1vhnI?fDC;GyVO&}CAbu34qGYsFgZG($G&3R!AQ;%F8h7e$cVBX@o*+3t~<UX)8jL<hVU$qWjzJ`##t)xl@#kgU(9OXC`+@Kx*7^K_H8sXx^gg_9N5-=l^5zbWH$B)u3wfR0-!Ibk^$~@aMHSzKTZg_imE8};Zs^Mqho6u1F$>w05HFACs)HU>=N|_ADM<5CYKp?Zj=7V6zL^DcFg4Vj;i%+o519RsB9qCNL#kCew-{sltLZ&FRN!g)b#{S#sUe8PL8*Nl>78cZ1S~m+&n@QxR7?eXsPH_9pe{wr8^GWdijkcW|Z5t9w7<WdLScJ;3T{297XcF*aqZV?piTiSjGIKg>4Yj6XibWBoT|%1m7_w^yKhvr^^NehDsmUR?!NX7PArjAi;)@nZxFTJ0P@5Y8Zpo+E{SPYQE(Q%u!Wb{OF^Oah?!_mI+*hCSmR%SJg27ksr%D>ZwpEXcd#^GVVe_>L_IitBx>O7*o6z-v*4irrD#4vp@kGVx*=9z0HU=GQM7;lJ^-$&gXAHFAd>P;bN`w1>{G!>KH1n70eBsP&k5Mqz<(i3M9|@WI&==8I<e@cZ7!~)@VMdtl!wi-B9hU@1(HDWv7lDeLBBdpg8>)*`LDDg`;)g0&3ZG{*CgQMQB8;fCFeoLc+#@4AW>AM|X0CxJp`}-fXU2-Gzi))>f1pufo{ATrkA@B-xZ!*vg`}C7Aw-c2wSjKNZgEFEHFf9^)qNmhZhv#^X<;mGb-&P#=@fObbpY(lAgtUTu?1J1I~A(FGtUwL`GGxj_7r|)k{&GcC}OX4xa*G={vgG$6Dv{%-8W|l>HS2aac6;esgCibW60D<NlH-u047B9<Kha5(3DgxWGY%~fiSM?Wl@i_@rf4~x#ahwk@hmbxq}+K{AOp$rz$0j2Qv8gX{b^41~*InjDwq<mw`I!9++x3^3u}Oz9k}4u9?Ao<NKy)V91$G0O@>xi_h1~zMrD9@ADl`<<{&)bf<}62o%_9S~h72MKnj!q<zedJSb02bhdgIu1>PWgj>CnkB}!UFkt;N@ulDx<4`iG+eJD9X=+VgodkmRbQ#~r)dFvyEY5w(5w6JKX8AKnyoK&suOJt7f!P)u7n;FcPLYR*z@>B6p;x;KVTOO*D^8B1MlqY9kyJR}V-MGkJp~)2&xC-vyn}6x2Tj=*ay+C37LPp<bboZDgamEL-+EbBcN%u`(va)dX?=lf`|WV6yqzZjZ6~&D(Fa3t6yAfdR?q~YevoD7E(3l!r-aK4H${i-N78FCey5R=X*~mc#Z420=tm2Sy&!T)?vYJvsc2#AaHT9hDs93GlgOFxk_LHM%O=<79*;s%s9Ba<z+5;WzJ~j=E_6?!pbQXEJX&Z05mx}NZN<L5^0I$|HgaV$kri(nC)x^c_a>whgR>3&)9cY#Yy(p^iJp=f+xiM9DI-u{JglI2q#G)*e^+vrqRrPfA}TJI83$$IiWDnqOtjV3)c8T}Z5xn_Zfr^dexI|WpPXJZm)ObqF43aI2J+4)C8TPGKU4xA73jLjtlB#FP#6K?&UQ~^sywycH4odx&!1dK?sg|@GdCKP=hjmV_QrqIwdMcL21Qz0IQm=(-C;5V`Zh*=697oa9|tU~r8VE!aGWmE&!N&eOI*nw8_yBS28Z?vTzpkVDR~Y{Q!u!xF|rR5A-(AaR_M8)Cu)P;urTwbN)KTg2o?RG?OAc0ElVdT$+U}6-~QzWRpKKkpQYV@%L)XQLInHrl6*owaj9Oo6gJl1r%rKQzkfC&mq(O%peKw<hF}njlxK4YdeW2ANdFjPC?zSD7Z)My{Ts&OOj%@g@E(Z@Ul0mV7(&GNYI~R^mmrUWDL)nb>PJ>1{jf)LJJ`f2Sf+Wie29hif;cBzlmj3V7ZU)DgPPIx0v+5q;Nr$xT=DztIM+0&gZ)m}1-rjm#(fRCkhT&ELC^FM<01>2mo<Cs5VdRt#o){sid#&=d%3_>N=|%=_)%)cJ*Ej`Z&w7&1UP^XmAZ~_*!7ptgRqqV+Uc|Z$^s<AeE7t-6r$MD2RUX|gryr9voq_#=iNTc;%!&cyScDHfjonOJ4I=+3<ZG3^OQ;+kbG%2qlyC-Zb@j`{u>x8$skZ7lxB(%faePtr0Fm@ynjS-o4pYI)QAZW8X@3FD*yatHnc*FwL}tUeetij_c>uM2xze6eC?vuc;H>+w45SzHc6zYJP?t>WQxd6!CE6b{c*whHgEA~ZF7j%{%lZitl}0`_OY9@sn!SzaE`@WgHw!!{*Ivea4Qmat)9+$JnB%CoQjy)`fT4m9zbt2?c@y%f#&k)NDO^f-#9*-ho&5~oL-SYE#PYqs$P9R#LxFQ6jpCg>OEAu5*P5`MP?>1GdKqCRDCJuT$$VjHrxH<eiGUV$sz~rMa-Mz5wLgrV>EOOF+YynIcc^8Dc}Tr4$m+#>nnQsZP&h2#zgNuO|Ir|;N6rA7f{O?>q0I_kUFZ4D+H^okeDN*!;wL?cvKN#F6RCjWyJf_PdiVV?346PO`-xO%Y_w!GNO>le1{69S@}bIB0}&-hl%DTxW0yiAH<mF!7%Y4CRBvE!t4lZR^a)Heky0`uFEEhClxWiw7&GKv;+inlPi%|G4Zh>Pt4R@;C(6i^}qdcfVPCA?d3NvUz#;F%*F0Oh&{si^-obm25zo0f&p?#-s8aq;0^U&bn=;1aDS8`9_?z6#GH!kC5v3C&;fZrj0bsO@J`!QB;tSi#J@#xeVnvNwF~2a#KZ7p>!@ARVZ@^U$O{X1+W1<|$k&qV|95tAF6*y1HgJA3oja0Klhv1*{2NUFvZ@&$<D%mse)Y5<Qln;J9<Cb{Ql2KLLMKJMYCz&3o^I^itXBjyZoRGl!fW^)8yiLuhDe@<jH(64+NF$Um%nZg5_SQv9mwN)<`5#L(49-&jES%uwE_6xi0&)Ri{_lWPgFQFp9Ot#_cQ~9k=Ob1Fs8w981gbFw&fD!0J~Sl3!>uhFLu8A;16?SYeS(40O;&Y{sjHHM{Yu!$<PE8^8BMH9~Vz{Zh@AfS=T@qFR)e3O{i@;0R9~XufW3{#%MAn7Y#g<c5EX&++(jc1MVr|gkmrfDZ`jF8(?xN=}SeSXOWs&*nDd^m7sQE+~y>w9ZFfZ<4fy7ALK&^LlfO09<`Va!b*y%*>i?Ai+naogTM!=8l`2<-1VYzIx9yL8?mb}HSd60FtHzK4*q*gE>)jT#zhWtBgEb_$H=`kHUk`DPHv1z2(GR2ANc~hxQ~zDl*|O>l8+ExrVqh={mH`3%BUxsfMH>*O<L}(X7Dafdb<o;Xlf}C7ETG$8eSU!Qa0nmn<0)zgd^Y)N64bY;v%K~;+s&{W$AAt^yH7&D8do+52L^%)S=QuNV2sMKy;JLq63yg7YDNe*L6+E*?{K~EoaA&@nHK;p23eA0>ws=Knqb2Z;3J^F!2@64$%1!lH3C*=ug#qCcXl|DZNeIwWD=wVMH?`{X1F-T;>A%l{K4q&NXD~)rGUC{DQb0BKqDTsEji#5@O^3dOEMeR%5d7JHR|Kb^y|ckM7Oa-_$;|78K(!-QOX8=z;|#4Wc6CZA=IXn<?c(BW&9uht~>{MV%xM9P>O3%mc8lc%J7M7DgV7HvfG-mSrE*4)h13Jh{#KTWxYR<6hHFn86<D*wB5J<{tyJuZreJ{XFe-*Lx7<Ibp@7X|clb&u*3&eq?5Kv+zcBx*R&}+}3e_?qcBO)XXa0t7z%aFOD(V$6kDs3H4wo#r78%XmO>GVXOk8IJ%$(N!FOMoQc$a*wGU3c9_>vL>;bpv*8-Xh9hGXzg}z@PB?T`mboeGl-o%E7-xkp%GwNUOc@{%gG}2JH^Cj0pw^SFaT;*vDOBTV(}{P%;Y@xI7QiX@=?iwJE1e-}{_uO(_dwU_L$78{A)ajOuD<idvP`=lGUFkxnMmvzYcj6;&HT&XzAF9Ri)Sgnl(fjO`e!5pV|l<n>&s|RypA4NlWlPFaUyAWd8&k>1NNDX>R`ON266pMqJvgQ-|orK8Jo#s##Zvx=r6R1A>=WUI4t-RYu&>Cut$)nHP(V;<%kSMM?dRA`t_3UnoRyBeL)k|<|W4bU_FxMewLFMR%a}_i}NQ%=x$R$6q>;l!55%lc7NmQar!4n<~^%FZ!0YF|L6Nu_yP<-eUkdFSE!~23JFINYEz7=G;R||xOFa7C3~S@=pk|_Z?Pd+zj&(V<5(e_6GC96$Dgbd8&t9X)lHuKNG3ThA}bj{rA}4$i`+36^DtBHC?#?X&!@^o1*Y|FJiWG>U#9S+vK{VpMIY*>NsBEkg0Z>WSYMPf<uqE?^$Ixt?NUq2xs(hN|FDPA5@noAxo}XXm|oh1PG@&bLJAuc)24y(Pvv8ABLg43T<Nem`#`+lh|=%jB9UDt!o`!!J~F3NRqNv1Ga|+u?OnqiNCq@StPegYedK4LtJ^*D7a8#*qjhGYn(Zvx0v9$;48YBMMHr%qg{HF*>lJ74xbDb<d7;1>I}qdPeHw2f*=LMkX-XsM9oTb`egXtzMCSoX$rO<k!C|Nqp3j30Hkveut%1x;SOCUU&=?EY1Y9oPf-FguO`}DfodE3W!M#xU%eY-xm<cTHQG|1fgu*kTz_Cki7=wmYGmbfP^b59&Slzt9-_$>(6a^=3&^66+CgF4J5BQ5VRF)(rRS*O;n#ld>8d_o$1WfQ&I#4kUx0I#zu%_`+2(4zL5%*h2AoPL1qf6<4t|0ufBAOxtJP?=?#*hvC%%VFN0R%Ua3I?PJEc;b61F|k1&?RAZ(RlrUcZ+$5L)^+-HCCjulG+LSUxDy4z2$H@iIGlUs<`j?80H*Okvzcq(uiYET0&FNKeqOOR@5qiZApAEkU}eowSEAcOeY8e=2em#HC{?j2NK|G^^zALpH-Mf6U%atSJV)(NT_YgUZYr*AyY8YZ3Xx18-LGL+9eX`(fZ(b=%1Ezn<P4bI+cS&HOz|UGT0Q#4A%ksDVLL^CZG;QIZ8$X<7S7qaq){3-)FDlV-9K3_mRKHj@Qx#&9U`a!mzn5v~Jrz+A^3IoZ@#5-4+;5wayN#ZH`}BgGhR}iooY7yZ}E+kOImMIK&K5pB`(e5RZ9vaG_J;x_8`fE{<7BUR4LZS@tN`1QyExtSOSYcZUanN||_QPFzS9P@>vhb#?B@-%nbYzx`G;ZAS@gEQ)`_7pjIrIEoppplURE4GYMsgP+{X-KUOkTkNx4IT%^c3`-%zIb3r?s+IU5S<DbfhE^A|H!Fp>3cd&iMFk>jfTerxf^p1=;fEQUU)AQrTLg(V#kZ4($kN73RxRhLjr+-Zs;WtW^J7zxL5ShVTXArf_XB`_u(*2npd^TIVTDYRFftKSG=)7R<c|IqrV52GAE364i)LlgZ?t@p88;;Y=KhoabdLhK4@ZS~iy@E&N5jen1C_s%sD9+APS*(Y@RO<zV$B*V2{qXFTD21)LNtJd@o|dymPi!wuK@bQgdiu9hiGug3BNSTiQb1fLE&t!6N5fbi9}}J1j>2cO%O*zww7$DOa?S38IdBQ%v?n>^S3&e7x)%hCm0tp!uOpl8U9NV9Q*Ito|Os>y~nzlnl3?pPT98fA<>W=3>ln-l=97~u&yV9EUo}}ai%RdNXeMp%#?V9iD$&0TXBq-ba{j<h3Q<oz%m^y<uZ44=o28^qhE^Uofx;{BOd!O0y>OEINVAh5Y3~9-7JVH?92j?9-sB@UCT%<_kukdA&{Tb`ryhYk<b<(kULnaF`p{qA#i1uMk15h+=lQqyR$}vw;HjeVomCS^p$o7f*}q$Yr%qSgO(TC5f{i46e?xqANe1!$O-;t`z29*_LlNP%Z!}bNg?jK)7pJKPLL!;!ivF)wq@B&FOi^#+foUW{aL(3j+O}lRRjP~BMum~69Mt#qtdEyqc)FwIQne-A_VjXOCyTvbVzF>uqka`H>dK2fa9!PlzEbD=Roj4L&>c$<y0%hQ{N3K#0_`67CgTuTr}bjV&{q)hsocS;Yv6yBP9=m^qU0r&Pegy6g!x3=)SHgo3fZVpnv%=HdY4+g@QUIN(XhoG#<@4j$x+(Xpr!FYUPm<e+o<esFZvxwdF=N(2&vfQvrr1#iDXbK$s|SSlk&8h$HF4A~BX)%`O4)#-OhPXF(f`C-&%}dljn?by?SpRbXMXa|{BXR5H&!11`Lt*~RC$TIq+m;X}*qbEe!3PDH^jhfJX|1bW-mB~))oEKuQ8vYp}#p`@Ve5zm6AegV~%1H<5RBNLHs1k1vZ3N(+$BGN<2)z79Pef%+sN4v3zoB28yQD{}L>AgBOaa#zvwY>D*L>5|#wM5fL)l^LUQv&ZxGD$@3-7pgYL6sn_*T}EG{wHlY$GwiJ@h6D5Zgms(aS_Dhxv@cE^g%UZY7FfIBpXWrw3pHAMctqx8}91rKSt(Y4PkS!z}W4)4D$Xw>U3squ%mFZ1@4&?A&$0*4VeR1#R)iFM=FDS(EWpc2!R`Vwh8-1gHDVo=`0fu9`uQY<<OE1!1t{%l&UiW8xz_-7K(ZYDVpoJ{f%}RtpjfQ<?tc0`AYszh?MC$2vh^K3kEqk4CKF7XcP5Ssa8$m-?@1KxQ+0pqzf<YmruFZ@2m50U=gEy%z3`y`vC}j3qFa%qL1ukK`E)_*JG0SSThW=@s#BFZ6KB~uG)if8Y$g7&|M)bUxP!;R_QHCc}-&ev~5l%DO+-J(IuFtB{ly37XBK^yTAU~-90&8zuV@KMI@O0RIG>j-kyCL(8|0~%>H)^L>XGJy)gh(G3`YI<@f($nhQ~Bk?P$D{&ECV;Ew`d*DKB)9qKE`Ukh6=iK-}qfc=qfD``rxLr^3=;oSz;v>=?$Gjb^&+=FZ*{Wp%lWnJTV2+sN4U4;Ar@k6Jba>WVi9M3k+nnD^g7VhE1{RI-k1CgENXN=q5Tx_IW{AoHFe+Mlgw4}_+RA$`;hDuB*+eev>x1D@(m^}uLINsCXa|ce-fDkNM<`ytquwJHpP=7OisK3uy<Zyd|tjm(lx7_JtEsujFl-C8Za7sWD{O#~T%?bA1g`q;kQa*n_!@XdcE$0x*<adsA*CBut37cr@sp8Q^6ISH<w2?8E5QNcq<-~#lHcgPgR3O!v=hudCBABQCEr-aBgF%Vx)Jz8q(29u(uaqbaRl~L@pJnx6>{P`}LW+a0GHG6Ghs1RFx4c0chB>VgtVGPv0%rw94eM&gO43(EsVubc;~<#~<-Ih3f9JWoCzD#ypO0^3Qt}jQ+>*(hH0JXAHO8%DhoBqBPT_or-tMHppZ9CK;Bw3-p4J3{*!81)D>F*{;(I(_Vd4rBNvE@tczLt=ObOjXqV2p$Vvy>l%tQvgxq(JEb_OI-$RT_NScT3z-|XYIm(Xx+3CH@yLkU;OTx|jHTpv2~HGtb~B3+Og@z^Y@RhmK)E#zA=s)Euq*p0nk{!2*a|D!3N@D_7Xuz?Tn^9qL}QK}MLK21kiFJn!zWKuOG07`?W4uNbWc!lTaT=qJTFZ^@nZfX`hdEI*+;pcGDd_QrzxIjFCD#@v~Ye~7UXW{ise5II{a`#r$4}X=M@VvSm{F*19J6Usu1^Z2%D}mjUh$m_(nNOWn&#JZWvDbNGopUug*2i_SJRdsT4-&D{?RvGS!O?dup&WAd(N^^e*91Xbu3^dk^|xs>{TA!^-eLMC#Mfq+ucQ7U{q-xN*(Vw>qDLbnAS1DwTL*#INlo79sY}PCgZWaw{mNhD)r2tIaRD2Q9qB_-fnrrFQ#>lj_24?~H#k2bk2LbtoE?gOQ>Y`)`9kcM#8t^i+i)Lfdk{L{F7sjhqwc-LSn<M%WXGyPPHkLFs<ON7{bQHjQe64}tR<hmXYMiVK1QeZX!!IsFw%<-U7z|$&pSKL(7k&)i=DlM`fVwEBXj)ka1_d`qSCh>?JOXF>BfgKs*U3p@9uPv;T{YeqRR;4_2nJ6C?6mh1|h;Hbohvnc-3buI(n$zEiS#ks%l6O{@NECpV$yne&Met;5D;B{HtJQ`V{eA*)<nAjh&*;?{Y&$v_DEN@?(j^zy!DfN~*4He%A`W3SQXwGkpXwDxWtvg|>fdjfTdydW6@-hqyT|QL?df>X5|Pnl@9Q_ZSb*<&Z!9jYG5}IrD-XHGl%XwFk4&H65Y10{~m&Rgd?{=M#q43irwf@-2bs{Nr`!%*EEn`_-T(%LoSPbRCB+|1=sghTXS5X6f4gf#7Gbx0QzZpkaQ@N&|^bTyQ^4;gHUC`l*bH4haKGjWCT{99&Jr9RVa`_WM!4bzBj0-dQ<5zN4p8xnesEJroxFRO_*?3*Tj18i47OHwfx+qQOh}9hSS>=n{6)?|z(h01XH~eeJ@?qe`F@WNK`=;DTKtzc8yiop<N6=X^lK(4ffrzxDnbAA=WOi;p!Wa^Brnx}&N@T6asj+${u6(ga&^Ephbpw0NFL1zGp&6dMW#<k4lqoTd$IYQ94DpkuPf19j^b_ozkulo{HrZ2e(0b-Xv-ZH-fpt=H{$U7D(6>xBK%a@xKWZjmNxWn%Hp?WZ7ky+v1kfAX-4i`}Q)C}NS=H~2JIs{upp;l8HbY<p;3K+J1a%hFk+Mr+{t36j(_R@?PYfpr6Pd_*TFeoPsh;DCE_?H+SZyVYs?QaMJYy@B_i{xv7VVXr#*CruGa*&nx>PZ@OdcBrG>VWO6YUW(i8_t?UZ!<cB__^|}GCGGlb`IK?^e<N6b3tt7_Em@&O%^zp%N8m33kOzg(#8`Q?qs?Kpz(E=naf(g>W*;QE%K|o42AW<d%V2(2%AUq3jm(YbnRaHjC~$cQGu9$nJ8{^migK%MkWm^Uk?&>(>`O@s%mI;`fGt{ucXVnwij_&eecbt+XBpL8)50Z7R9y8qxM?F~@f>Y+zJ}5f5oVV&Ex>M%cUkc_SZ`@ivc2}-{z(`-#sZIOTs36h(7}~JaaZIM?SpZpxd<E+q3X2mIA@d;WWW(Tg<HZ>G`AcB3rWfEPm!|dU$lTsN#dx(4;Lv?%P|qf<0_8#-i^X#{6pJ5JXFk)L@7SlM$(cLSN3e)^cp=theGI(;6PisVN^!t6NC&f-{#;hA{=`|Jd#8+K1p^+O7pf?Igz2VVR||r@rG7i^RPjPODz;TktV~559B2+E3IZlMK8!A-$>8>d@_~EGn63>c?CIoq>oh+&?*7=lAVM}m5YV<dL^U>luVujk_3yZ58u$TAXYrB_TL)$F81<9rwP^HK2Y~Y<+3Rim6S~Pdv{q}uBq7cDaRtx0)%k1jP=RWcdW@+{?$N9BIP3#j)zS>q2sS6rQ|}deXpQNNXOf!_}p57XT*;LW`>>A5+4>(@?>~juMsR@)7zsb!bVqqYtWwI-#p-!{Q$$5lQTCOE+0XD$(s*N58ssO^uiIRhmb6*<M2SpA%FZjNWO*zJ2W{Ri1LS`zJt(N94f58?r!Q{@6^eXEDVFKgz4n%tiYbue?37r_5{=jaV>EF|2V>4cZovyY=dN;m~;qfn>y>`G;GB3-sqwxXjx1NWC+MUf^L)O4-kp=>w3*tcPX=hT=K(`o}fvG>%*fGP-+qh32o9o)Te7=c#WaYeMCSy8Bf<#tU4TuF(^T7ze~8E;Y$-YDbr020hR}jT*T0amA6f82D_WO?un37l9ENSu6c(z@ePteZOZ!9E*T2oM8#s%aY-EM>6WGSU*LEU%n>&^zy$Ai|C;usPfSVRCrzSx6RzbEr6BKzF(P;9Rs%)cw5IIQAT4%a9$lF?^KZKDXGxR&EEi-Uq*rS+%(s=b`wFX5a2YW#<$i<8M#{5FkRx&=M&1DPZZ$O{cFNQbLOnnH@TVT1<vBM!qF{di8bGt|CNypV>^CH{h6HP0oj$!a#p*_Q6st9L_qNg0J*dHs|Bji4FuoI*m(36k(N;!<eNk_6+95~X(Lxg@z8z_~9pNS{;X8^=R?LvcxQp<)&1U?2ke?gYL8??iJ29m?h0os!13`>$AN+$@H39t(Q%4w^2oj|so?7+o5~~J!oNwOjdlh`VSO7<mm{$xJFjD0FXrr|<#Fg?9vtfZg#mFFmHR{(HBjA@+|6`<8@~A>jq!nzVqoT>xqw|6<AEs7d0r{|V8JrUb1hp-go;3xA6<m!8WGyxj2P{c;XsED@e~p~wzYGupfkE+b@b$;ygk~*L@Dk8VdA4-jEMwTC5e2bBgaL^D83V^qk?e0020cY%VCh~C@^-(-EMU5!%GO0nQRe|YW6lSrBb4NpY7HB`gt8jW+2kh?8+oAw{6?{&>eUoRm$o}bHszR<bnxCco9?rU8o*IbJ2GT~c5P1X2+`RmCc6MS;NXM+x0=$()1bcyeDKN_;#NPm5n_05X`?ZEM&aYq38S%9?@hN>&Ywg0NKrG7Z=jQR+UUq5VJx6_BfpIo{J}G5rm6<?i||qwXAi<>&H`bn^6R5A*}l!}-lkBPBq0!M><x$yU;Vn3#05rH*3?YY!|)K>mC)rhRG5BA^oE7u|KEykfIvio*oXrjEpqoc7`C^<hWoDJ6SAZIxdyaFH{IEoR?Z@qPFh|v+Q>O-n}YUSLA|8w<*+7~c={>qG*fh;Qv#4eL=A0|lH&LoID<|dfi5#rBfX`&b3bd%?~X4CK1(@QQvO#o|Ea}AZ~ki7dT%*j`Uw5UM`DEq63FnEk+NBobV-&AiM!%9axof*E<hMhN06a9SfA4_SWnbOj>kKs90m{uA)C8206)c*GDvPz4haIW4(il==FaybAFz);b%kB++<}f-<xVg`bS)DCRW78n(n*-a)r41Hs9Y(CdCf9OoRY^a*4rPR;tMk#rz2oW5=cl6DL-8$c%pzn&-VgaUZQ24^}8D+loRspWCBow<J*w+0o@4(`9otfp>2>2jo%0y8n(2Y|A!nc$|?sUjB&-&a*3I+YUsv4z;^$L;9{}kVO$q1wgKvhoESkMi#BZl%mR>z2{sta!UKXa2rT~j_n+xj`ML?TPUCHK90AWUIH55LO;t0VYF#C}d(+O8-jX&2>%LJ40fY!1ivfZGWdX_)(a@kUT_wZFHwYg~O}!%#ZC>6G)SP^vS5op(>Z~vNtmb>6p*ymM%_foZWD$pcEQ#LYXdQlBL|1d$90c`fqc#|wZOBrj7<v#mWblBn*s0RLf9Mjzg(i*;27NF(WY|ED!yrC@m=HVmvM{}4fQV=4^T4o(55yukpT}}I98O~nxN3+5%?4=xq|@PJp$W55WsVJwj0px<Mh5iZHz3_W8Zu~GW$pYvkogL#mwRLp^juO)X>9F17>VoV_t>||9ZnzfXe9-0^e2kh*KU<24^XrR1984-vwqGl^kP*v&P|B;Z0bahHEWLyf`@>WY7AJc#dl;Z`8?Ela6Ff+`R&6sZD#z+ak9UGNfH!Lr|mZHT(~X|n82Yx$9Ht>N17mzwh&DL{EC06gsT`S$Uo6n#-s-bjF)hMg3+0ngb_e95($cjEMTkzg@@(X*!JKffer-lV={DjNOv(<zO$BkD1O_1Hf*b^yI_N{<x)~sV0OcSgNKiY&4%x=Yk{OJ0&UWOrpdC2^?*9u_T%ZWzY-KbQJrXOMRcW&?0+OnM@%MIRCp*hBSG=n-Gh-u-2jHJ2nQp!ymV}FCu+C+Hd-_D`sP=VMN~uMp(0*(k{Uc8B`YZY;vte*>M%n<oI}!W2TF_UkO)Z_3l0e?48VZ}7yz&UK#&F+3=ks2oJ*nPL3JsmH2F5a$Y(HbxpYq`6m}m_(*00U8r7I!ZNf2;v0?cKC1d&hjgM?LITY#gc-mLcY`%j6Mf+L|6%ahy0sGL+j9AVG^PddopR@Vjs0@t^X<>nrSq^434+)CrQ2b^$OoHN7Tcrd)M3h%*zk%MbQL7Pc-jc^Ap5*oemuE@V81K$lNfg7cj3nuFyuDQ>vqrQtl`2}cbItACusMIn*js3Hr;SuyBnwoU+;`L)iK^D-M1v8aa8|I2u3bvkv(=l<UxQ_{jV~FWa(@Q%cVxWg?zNsSVf1F_&8@xNzef5Fjma$0fRQ5(^NP+r$;)d0KN5M?N5cy0y_SzM<0ero<iKkav4fzSlsrCWZn-qG?I;`M#=5GbTCd7>7#xlQrF_sr;pnmA{v<SS5YCFFUCPI+NSIuqRGi%4m=|c7@>1F8s6r`wUpJ3739{(%!#XoLDU?~cObIX0MduGrO~-?Uht6)Kg(pMMn~-(45ppkNQu<E+?CyM>GXEHK?k;k7oR;Z0zQ>O}kF3e})<Ngk*^Dk>_j67<+3QJu-MzD2d$Hq#ZrAlb7Aa&x1PTa5Ah*+<A}{Q0`o@jTjvef6{uEL=`h&hLn;Wt=rL3^VlJy$F9#QFPMCQ5moXT`CO+v64h(zrSDHpc14HumY6YYR2{kBfXrf|)<rlzD?U89O&J3)_0mA*TjzIfpuOWRKxPoxX7@xo|4NfP(v&gRmj_SH`-M>G$z3TR(9U3h&EVp8uhOXj2{mPq!aidSCg_dD8zvaQu)BBJRn)PEMT{_v*N8+dR*03ApGOMybVv24(7lZ`E8P{DIZ2QC*hX)l@Rx4SfG(9XK{Oen0>K81K_`}b(Pu@Fr&53TTRH&|RAKb(Bcs7LS&#2IDh8aCK@=;pI8nYF4%sxe7PmZ*gWAqb$E{DzJ*Xgg9hOR~adi6-*$=z5-Ge>IZnTc?2aXqtrYajeAT$DYa;pIV}$L~zZMVR$9N<*l}34*HC`{Fc3CJZHSeTw@knbg(0L^Old{v78s`gKO8Ea_|GY$eP=W2+G*6*__?|++^jJ-o6jI<zlfkgzCB-Sw1WB$xHMnDNU(R<byM^*R5TV@<Dd4l?o*SJHIq+W=Qu05qtm}<${0#lmZ|~yU49uJm<1I2^lAv3OZ*mvc^cU#0oQLIgxZ{=lu|Ij`N(P-kTN29h*-!U2m^^kvV2&_9DZ`ni;pV-l*qfN6E4>V&fZ0k?tSizSFRoH=8{x7mMtD{UX5SsE)b14wI6o6nObPn*eh#02mx7lSyO}c{ohNFpm$^0ZJ4K&ji#+H6B(0Aq0s9#u!o{Fak0H03ZOZp;9@Eqt@v$)0E7lc%i4*Gk0LP4z-F0{LBFX)EVkx3McTpMwZxOzu`(B_YHp*$R`KHQ54>V)U)iiaLGGfFc*7;NItL+ARkh=7PjY5uzyZ0Bbah9swc1mW4)i})vtD$JwD#{C&iEzf=yfl1?eU>N?f=mN#L|2NJOuxCIizD*lQuc4;sg^g4(imOBvOI3=9IhW|X*T38Hasvtz|M+GTw|Ew%xfC-M*pBV04>T9Pm&#ip5oPVdl0a7Jq-^i|EYaYj+rbF?5hLn>txQ2x;3qK0!YX!UPVgLV4FQHp*)cvhd^ZIliXdxl4lS#YwF#_Z3y|9QA)Cm2$Ixbh4*LCV%X_Y~q*WT7bWZ{R>dE8OjM|CF~nDT!h>?OKNesE)(9+IPVxyd8bh{>fu$QC^-I5lsb%<j1&@mo;FlFz}5aQlx_zs4ueaIpG6&H{I%UV1^h_=_zG6t*_2JLslZXpnz!Ja1I(?Y;8w#6h!KlEUqwsY`}c5mud8IW0Tk;U(2KR+(kYRSG7uuSKF^IY%%-oj1t(aK+!t~9hmreldD({N>Sdv6SX_X%IZaSFn@|=nhNsXR1{XR6?KK~f_yzl2OI_kNh1f)e0lu@?+(F1((?B2u7uAIj#KJAo6b@zzELrCjvwt*&DTSat5OZ5_er#VAwjLM&TSV@H-?&@^17iU@BPc<7&ZXTa7dvQr!^Jc;)_%95H^8IZMl<2R4_G;3Dud>zm+LiAv9%eQyKD+@cm4><q%c-SUn4MZNIoJ1U{}XJr(3%d0kUYa>{3#woL!>4Eb@UXV^Qn!+m+ZNu@u(7xW7^a$SvBIvFIaXb?@>5)9fogSPso!(X(OxM01HWa}CbngO_aLTrc>(6rV7;F)9Hz;2-h?MH2hm#D$2z}0hQX2gybt_dD1_Hds%rm6qco?n12DP?q!)Z{SO)p{x6*((S&JsTRFp6v=L(e;vmL2}pu@&z*d1J^+AqVb@${jLOv{V5tCtB356(a-dmU{4ujz<)<$ilVMyzARL|Ixg39ORF|VazYWGPP=|Z-yw;_j0FwAs14g=-CYhuPv6djCDjqzSzXVgn`9zT&8^Yj1@<KJO?Y^^z`&VH1U|pOMp`$fnjGgDbW*)h67Qo7EKjSAL~w{m=zBe%3rZ2LGt(8xU|g5|{JsoK*g5h|MB(X^PFkVgt)>u-0&pmz3MaQA4B*)11?9(`Ow8Yh1_uwc(%FP-;V0HHgJJffp?h<n#VGCLf&JB&l1U0N>@R_Sh!0rW7;~hQSaBc%l=U|kPoG%|`?t~uF*1;Wny}E}#v2Am9+II_U90nhAn?QA?1`nq2^32J*`_q0E=%y=|B3CErP^RgzjUol_Z<rf>71P<mcZ0TN6V<h4Yb~?_yWN;H9|2?0z>mfYVZQOm3BNq(;cJQ-q+Z(L0mZ48*>_|dk7gCpLA@4kAi=6u4dlbfd6>fw}Bw)`l&LK-zWjjf)3$L5_TjDLf6>dvMm|7WbRN|U<hLV+40kO8*y}Js<#g?{?5ti{z27RGpFyF3iN5mI|?($LOuP(9#@Y%in=TiNA-AoKsHfeQoU>{4I1JB3AjBm{S7_faOs<Wwhydxovb@^i!0oe4Q-MxyWsf_h8pN8H~ZRx`L=VQ>z;uYGph^0<hJkka;B3eHQx?3U-EP9h6<-%Yt&RTPlanf#}VjvejGTztMoKWj_p*h+$OBCG>ou(ji;~=`-J^FvvZ_}>qhT>+qx$d>%G-MWP-kN!0yEXKxB^iwIfqr%vN9JQ<*f7_c$vH5=@{<U~^ET4Xh6R<iM;82fs6Q?G?R-c8Wl);2``{vWychc(3H)3wH-bZ8+<<YV3${Ln>U`p5spun$~lLO(nPf>FJ+|r4J{1<htjHIsjls2rq%-`?kt5m#S9=+YBG*hBr(Gyh)gwKsJ(^5K~qUTxOxq-L_MP{U~*zI<$d!@vx<}O_xP&+}6oYs@B1Nqjg5OA;!*wY@H(F?($TuKzBEnIW2(cWy2A*3oV=Bc#K9FyQG=33SZ1bZ#b5Em_oZW__?kjb=||URT?bLCb%LA?-Nr?@<mC;GPn~7frFfEB_uWuj5%%6Dp(!4@p*BHN*r75c`lEsGR5^u#?0kzSKAJ;!r%|;vGK=g=3vJ$itryrKa#)j{Yamouyc}wp-W(Zw`J+^Ir-Vf1>=&wUs7YFT|2>*rZU*D^aZDJ@m+LJeVJgd5_6|*?BQHw7is0x)Q^G6B-;}sc)dGz^~rYZR(GIBJoQ>xgJQgE3Vcox2v1uqjzghbHb4t%PvE@Js+VemBF&>bDhBS8v)ai;8wD&%c-dFW*p2i^e;X6d2-yv%`f34VQ_h4r>hwcJG+|TONd?#9%8x$quj@qfI@FWBH><h?b1Z%MGJVX#3flS2ZwiYW@FZ->upTK(@1%=-q2R8B^uPDPUiWiC5-1_R^xk0SWx;OL@tG)})CRXgzSrNxYs)R~%zed4ZJ7~4hJA_18pDaLLW2gT<<vT&69`2zmiP1n8f}7wU|Q+zDnlqa&xXojr)?1tM}Oc!1L4kMw45p9Qjg2^1mx}H=?An65lCbUS@r0R%Z7n1Ofx>vZY4`K6GHqZi1S0h5>lCo7+^r+TirQieK3GQv~3dKOt_;JB!}`Qjo=<6+>P_zL;*vkw#`>CWe<;Spba3p1epbz1HGoelgb)mE+k>9BL%i#*I@Ii=xt5tWCI)g9uI!JwHu}`9`}3Z3PfOplWgtK*IuN)X6XUKeqllP^Rw8l$u3-kH9z6<i;E-j#0gHe>8y`5&L{bA5VDvu&;+W+Tuz)$kVqsESSu3KVmC<B7-@a)FC(GYnmI!3UX%aRVhwnBnbr-)m?^da-_HR-P^QEdQiAGtPY1h!<Zm0I*<B$;?X+PAUkFe)PGpX0UrJaJ9>gGI%wth)o8w%zw&eRWbRN|uVtNb_Ed--1xjU?M6R{o@m31*B33J*cUua3#<bYd8qn-$~<dt@ddo8^jQ>jep8DlHTmdGs=;WosJMvqGT_VC^iUObPBdtSEc+_-`Wp)72>3td4R39Q((NCGge?Gx(Up#o#NwN``<ZsE^FGIrCJ{HO3T+F7<$WHr5#8$di-co!m7B<-4ht}8UJ9D~5Xv+^9;rZ~;olqk^%3nm=GVuRx&7>Oi)UEFreIBs5;Gc|XIznw9Rai$yf5Pu|=hGl>yEUX=!$%Sfv{~tTygymuEtlPf-4fMHm8QFjwz>sp{`YIFE6umw396be$sGK?IR(45B(VPeqoTPS2KPsDzNt#p!b7v80-E@WDqxPC^kNqK1{O0s$!B-IYmnBboH&4DBSS;o&Me!;NmuCm5RlE$x+NfI#ZodH0r>)hG)BIoP*Se)LF;eQ`+y(aSxOhrW$EmmZYw#P=ev_?TLL9-&1XOK7Sy+tY<TWPo8C5_>!C4xP8ML-vxil%f7>k}v10}>pgK7<GN1drUI5O;rgDE=uU33sHRNg8>7!^pCWQ5I73!p09aBK?-7=D-?{NA;poa4|r^ahN=r95eiQ;L3ZQ)F2kn26tuJ!NC@NZo86sDN@zPKqRhoRG-$ri>nbLwHN3rxpeyKHB~1L(D3hY91Rji2S<-5u&zL2I=djcd$*Xg<Jgo<q%r%QQMRniis{OenN0&6e?+KqWR#&h=5)U_!<Vp8qs`KHi~4ga3a49D#X$I!;AhS4iq^>{t!Z@*bO%vs1(N-1}>AlZ!o*Ht>YS&+AfuwNmKz)W1@0RXxJv#dOMVQJ=%eTc%?USt+Vui%X|it6-8_kVdl5H9+kyT|J73r`Vl<74*~T<4)Kj6fGSrOV878QY|gGz``S}fteBi@>jW^PYyt#mLXKwpp95D~^dalWfzneMcf;)Gi;o(P3VMg)1=CIk{rzEnl9`_qvW^nHx(B|O0vAZ}XK}>G@YX|V3AAi|Q0ZBnRs(hNQs*_Am&*J`4IurX1V`EVHH4`*IY7EW4-mg;?I`&J4<1k@K!DRBX`j7@EIBH$qmf!ek<G_bI3{!<`}g)c%Gn`oe`km#>2ngdHY=gm*q%1*K74!aw?1}Q<KjoAjmuJ^J=7HK<#<jRR%rdhS!+cy(Por<@xCnyGDnuH&HkI;3PmcGo$XQUq4Shdc+kNTy2B%awD>$h{Y1CN{FAsQ!@06}Jm=dB{GTS2<9gKSG9Zd2Y@zHugP<VJzw83HtqB?%C6#=K&AEcX3NG5quw6^{VLzg9r{i|LT7>-<$r{qgQuCfNcFyZIwAC@Fp>?jP;ffLnKv-beS4dUD2Hd^@pm`4rXfGV;CBmvj2rb1W)8`xQmcMP&wQl+6TLu5D;y^e|3-ZY<`+wucSDipFxqMT<{@CAF68V*Li%yH|D<XJ#Gy752OH!u=J`S-42fzFrp?b6d_Z*pctY&+<Y;fhs5f;`IJo5d0(S$Bv9@hX;&N+nc8Mw=yy|ZEgBeMh4cM*<{nVNG~TYMdmuf`T<onHs~*b~e!o)Yh`O*B?RsiiAlwhE-|zm1>f8%VXEK4WfPj-C$RT$|=M%4nE-9e^0VfD2NO4KH4h;)uA;<goma7KZqP^~CyyVEcOJ6lavO9pZ+9!G0MRcF|S^4^M?B;F3_oIw9OyXM8Q_s7muyoHW;M2nzB-hF8w)KL!`_1Z|4^$y77w?&l!`Doim>8Xh^nn9`8h@Bk!nUz+VSMA?N=w?K$kQ^4?Nu=dUl-b*EU&5R;%Qt_DLP|`Vbl9FY{iUw}WIAJ9IJa~}#5`W8tYZ0VDG^atC++glNEzxL6+X?((hmm@@hIjK^rYluC-`hy5+-x#81P!-uI7oJ*QQ<*Xr|9iOfd*F?r81pdluB?LDZ=CrhBs<V$xUXtsiWJ0E!VO$1>J-P?SM83d$=K?=(@h*BkN#kD}YTOb5%0}BJxH7MO*dhNy*qYicW^cY9%9QziHoCp-e_I$|0t6n@lbugGQ{$$qV|5euZ4TW;PPH9Ssyx&FGQELe3spr*nwpOkBi%Twt3&za@Fk6X__nBRR7&Vm&fcYIy>`#?2tzO1XJ<!LO64AZJov@fZ%2=yQ+Xj2RdM$XYQah~X+YMb`4y2r4wU3KQMX_J{w^g7`H<`~xRUVLGW-5V#&M&!KQTls@b$3u78$rW29JYJ-keL1o`%fhS+{3d}m`3Q`=p#B@}Q4{~V_SZ>;+%h?(0+S)4%-mbeFpCt=YQssS?ioS%D|3XhK{~A%4Zmn9Au?(OrE2AmO!bR_uEEKS0^As_&aL5TU-D(s@f@+pX#%TazdH{}LVNEO@RQo@gK)c9g0G4n6MU|!JFVs0b{9}q&-<?Jm^Ui=Rs2*3Vow|~;J#a9QS+#I5UGY$?<{{Nm!N9+2yXx56?^Y5@Z>fBVoCy|4Ls2C9G;V7bGI_G+*@M(n97Jtfk)FljH_C3T<5v%GtfpSUzbQAY?<3CQc{8W}gh<|OKnip578k+2oT1;s8g!RM)6po2#85`hYPkWrO65kTg;(O5LITxU(71y*lC0=_u#cAiv`O{N4QV4DU&`@dJJvZhs=R#{4i#UiRxx0_O(QbvLZ{J53@F^_&|!|?Q}`kBLkZK9F<)&v5zJS!ML?@vA~hI4XPA1e`IcEEU@mBUvC_pvfpId`eTWhfL~tc8wjTQ}+;{ZJs6<Am?m(6l$rYqfFB5i3tJyXe_@&euw=*f-J@tiie_+#XQEKl3xrsE*4)4#}=khNTu#SIG9|Qo?R7yMENdS#N(7urAfkRKuUP=e$lE-qzTj*8WzKC%*<nFKWXZxCIU|8GH)q-K|kr{0?+(Dl1NmZhj;iB@KM(`~Plo(FYTwW8dFL#HVhFH;KlN7p6jl|sN;f>&jJGc)~t5a%)_||8QCuLc7|Bk~eZe8%cLQoPHs3v5<A|qQiztbe%SEw+Mc(K95Q_m&CsuVi5!Zsux;`y8hm^dbt@^p6=EA3MA+JdKNiB8Bf9P6?GXbj17bC19T{Y#vORO-@~x_p-&-U=_)3fiKs_@$`fp~Da>E(KkbScsOzjB@c6mIKu$rq>>K44>dxFqWMIrjSiW8VD)x1I{7o+^r&P0@tMgOyJN=){Zz>-TszeA=)F7>9-l?=yc!&TE=6s-?G<BuYqA5Qcf|oFA|BzNbH4c`=XT0y0h#TiKJ+*B9j->35o#};0eO<o*qz+2LvKL#v0=jbu$uTiliHVb2#Wb2c@=%6ylHek)35_FBWlJwucq@U#9F^!b^BSm7GwhSR#!|X#8L(mBt2(BD<^d%jr~zE&d(Mvxg94=UCaw8y1#e_fM>Z2^TU<HfjbTZ;QMC_-ihp9>zlpMG(p83%mx0nU5D>UWOfZhJz^<Bko0ET!5mgJi52H<bVG%Lr|Z2gx74`w=m^ZB2zxV4n~o^c!8)mV{4=m8##n?po2|I@zxFp>DxTbff094d>uGbqM45p%mi%5Nc3>0VM6}KBVkNQSpVVpl%!y#yr00FrG~0ApUa)w^MLB_JZUdLg2eBOz+ILAgOTIzX1|u8(q=tlW=LQ@ao`^?=!5AanNq3C?Z^xKgRp{VGtxd>4*Bt_eX%(MS|ja;A=~qe&ag7_LDAj;XATcp0;~O=PyUqWqC&_)!e>^>6$jVqOQ`qz8MC-(eQ+4ug!b*rabFFGyw(z6Y_#FMe58fgT|We)Z*b|VC-wP%b^m!pE@D(@Qbu^Tdz`iF2<ohNvIU5u2>3yqcu1Y~L&&JV$ibou$4V(muhN-B+MVIzUg_R2=I_W*){k3tfTHJe62j+eq3SypY;XU%x5;&x_!1#DI3oJ8`eOO4XDLiAr=CeUmb6eS0<Hb7mhUM`lyGF9#@KxaAK?O&9AhSOB4P2gMEMgLdw}!@ujMnRaYDqbLM*}eDj30C*iUVI{C;g)PV_#<xk9Y~p|_9_mDxTzMA4hgAWpjz!frP%rjYKmV<SP(Ckk{kA9*BDtd7lyrZR2=tApN{I1oO88+{f|DT~U0&c13BXi7^Y%WZ(>ZB~A2{x@;AzXEn#sdhNvCeDVRnH0wNF15ZgLoC<<_z-PKzbT8|L!^@%j^_{0TW1VpY?xag0;aW_l-BlV?C0;O4<6aD(s@A+t?|s}Z@}PCV?erl!C@kIrrE>Of^+|&kqHhtrHzIjI<Y^(CXFzuYt_y7PPL8|p0hxNY52n=Mt#=tjZDZ*UOq%r$>&;%T<bKU0z--XAp-$7eL`zB<3~!%DB-Y>+Em$hERh0R*F$pg8x=83qK05hoWfR1oTH$Chpr;90~tgG&kjTbrB??r*RvwDC9YkFYN-SlYkGD52qVq`*|3fWORo+=v(_E^XXg5;^*v-UIJqy=@la=N&M;f*|1qpREDLsAIUd%vHy~;P?rZ5WHyoTNsT6NbwUr40XK0YC{jz!tQYwioG3&BVp$4+&38(0HMhc~PjsYZeIj9<-=(FgQ8F4P)`#}AUTWH*CWa0-SCetH)itM*eEX4v7uq!s1H%lZ@5v#2o2!@OjUh-is-jz1k`-BVuJI5ClF*gXK76jx45def;M6b<Sb6SdKY-PxcAspwbJg1Kc`KoGgw=-;XC#Z7<4;Y@s+@m_vMoO(lfcKm~LlHN%J>B)mPuqFIpbLjRmRB@cR*tKgf#+|ns_!<%xE;)>K8^{+ne{?<Va~=Eo)SkPK`*9)iw^sl0k3<8x!RtnBHjC8_$?b&(nkevI9t&9pRlU2WUD0|`LawEZi0eQ4D&+ZrX3&jylj!mfLF-2qJ2GBu}*wUS@&rXua?L%azE{jd~lfkSR>xBo}nm6t(IZ@XyFd`)wS%nvg6OyBQ>wJ0CI!$s1IY_9VNC|zS|bV7Kuh^aW33g01vP(073}@a(TORfg~mztB_ky>{(Okg(S9C*!%3>5CF`Z8=CCT4$K7?_ln*$@cY)-+zP*zj+2yAsyA0ztTbr7x$EZ175iNVsxcuMJidFVfkzV}`9{|>)E~NrVuVWWY!V{ng7D4$&CnPJYUgYh?gin}pes3x8c${}muRg;ET$U8v}THF>ra?QTIq(@YmpXW!znT&rEhH<F)Y9NMeJ$bhskjQ7fm}cD7L~9WPR(bF@qHR%mXMFQKARSrPbnZwfzqpWk&J|tt1m^!Wox0e8H0#X`<jCW&-aYrB%i9go*!auzKxRC!muOAQe2Z3n;kK+KOA8l$pi>O?}~4g2#|Xm>s(6or(5_t)fHO0iSz<u0h?n8`A+XMg&Jhq0n~V?M0dGs02Kcsj>LcPhx+&I)ILtQN}q=I16-e#%f;pXXtnfBqjbdU*MGOH}~vtiG?&n+t~%h_n+LLtv|)#oCJsbo)J+8`UFVC|2$DfadP776Aj}KfoxSMk`tqh`hf3Q`a*8Gr!V&zidL3N`W%=)+EicAGCS*2`W8_BruO(MpY8A-ffC;+gcYmn4HP>O^{j>PLx~S5(?(VIXLYr(#o<>69F^?tLIXn(7QAROW;A}=CG%Zi^G-QB4CD)~1RevbhBth`1$Kg94xdVL$QL<&N#NIl$rWED@PZktJ}#RaR^tY6()se$bnk3L-$IrbP}MNPOV}4|G7QN%ne2ZEzFOG`eNX}`*aWp@oBvk|EET6lpQ9}@&1j_O$r9uy)aBf3Ppva|O3%5u0(b_5cC4HO-DrN7Y%#qazit~RCWxuZoUbv*dXXo>_yw`-qRBebaWGSfIZSN>CX&D%p``Rp562H}sM?tTR_-)ShLE5jekc6~n7ao6c<h=n%#!o(kL|;kPu=J|*>D#?eMh?Lfg;dG^n?ERuCukNa@VjS&sXJsHNaJ91{nWuzJaV`5(?<SfrRSI)nmg@jCu+Yg>|kh9HB5fLoLBZgNX1wkVaKr#6MKRyL{pIIJ|+Ot!zYf6Kx-^CFr}9l=k4!)jghkY{dq|cT=i@RRz8=rs2)8S$CQFS4I7o$MML(JpC)W%LStLOdH3Mpf*2h2qBH)t)?T&p;C3=Xsw$Arxrk$31S(w7cP@3#KWKZpA$JQE~bB*fz*$)pRc|eh;=#i^Boi(6$(`&t#l0+^xMoOog++uZCJ^MWN4FF3b%1E&{SAtL{$1PC(*cA2~Qx3sq6S{yEPLGp3F|$*M}%RdJl7^bm)4`vWjp`Y1sTi=suoBP}0P4vGC~kVT#Bve=Da?<b>dGce)v_AUGwK2Q8zF{*##Otu04bDtpS#z9Xx7$+ot-4Ozj~XLg-$l_C*p2!Ll1y{5uxtHcI44$HK#Axu-Y*qw;{gvBoDE)-M6^M23-<X&Z!e8m<tPjV3`3%}ce?i{v{+r(+yLE03Nv!6fp#WdlZ2`}%G?@4-IAYVuk@RWtIZxP}%*5Gnu$Z(ST1UoDV(yzW|_!<2rFs@iV<0yw5!;Dzhp8#}bO4`bRS?T8b(ev3<+KcgaPai)2P_cffNQr7A$Rx%xkUUfkAS>g)rFTX6@T@R5KCE&B42hYMwHR@5c;(<W^G;2IaAi5!7eC1XytoZ(B_NZOx}|1aVF&6DU~$Tu0SbH%hAfe6oF{auOU{j?8UA&ZjOSmNgJVSj_CC?}E)LU=Mch?hxSk;IM_RkS!<wx80lz`S;B6n0u`r;(3{GwB$a2@sC&cbpIQ2&Zf<VMpOA=gQ7b>`}A|)ZqC-8AtueB`L^36ip{8eD01j)&WAnEy&Pw1u7^27s*^@d^%ArtWaFrMJ7ApT)?;QZnI23*Tv7c;K4TWR@Sn<tOj13zu(OSHJ#tXj0xO-PeVq-xf{DZi4v6?|2qOe|j|4r6=f6YI4&pgwi??i}Q_JH$K#tM)Pb2BD=_+isE8&{3VJFBYX`l#L#h0pBmeWyMJkhb}>nSg-xb`0cK)a*?S}S4#_+bP!Qkx8h)x0(OE>AUlfmd<zXSFV6Jj6cjI^b7!ghbbui6b0Z@N65fHgg)AylgN85C_h5$9)3gHR8(_rvF)J2&h1-?0i$km<7pc2EQIfG3(H|~_VDV@CQUdT!jjakfuptA$%gw`_t2exl=gMW#2~poo`S!f1ox^ol>cu1?sd#Q6f))K%VD}fxm&HBLA`J-y=fA%J7!H}m1x=IKel;051u-IE^Eh4ZxcFZOjhkzUI9YW8JT}cRsRmV&*+%zfx2AKG_b?wuA1BjkP|7PAZ(GOpSPm~6BZ=$G*ls!v`eW6Ey*snj27<20u0jb_*L#xFl)X0Hn9~|YZ~5`^BwtsKMskkFn*{pWZ&9G3MUmnD8P4Pz8#_%@jslSA7H0n+GPZ%TK|)vMGqCgFljWF3FXZXdM{xMI%Xhk>a1J8hPr!DtE-(nCRZE{L^MW0ms9Ql4<LGQab(QeJe<1Cs6bL*g6|7njKkmX~tnDb~X++Gj%$$aDJR%*%0iyp<tXi9f0g}0KeYSktCF3L>OkMnNhqwC(NlpWue=OxB@?y(~LyVzdHW3x^C4Y+benQ>Y(2e|cnAbj3pcOB56Mwk?c+zbF635QRl#}}+ea!%NIEw}(1ZxZz9{A^p!TSHuZ=nl~g9Oq`&k~l84~!|gwfFGvH-?T5E5q5muLEkxS@lMinYD>Kqijf3lrEd~1_RRH1r*WWxgxS5Hs}u5xQ(F7I>v$lSbX+EDwWNjNqny4v1+EowXMR@$mwVUD_k@pdLlj2Jw78OZfz6xp&~4dvno7y39ohg>M%fyU2V3J^O)%ARosV0GVH<5zm6FL^<g9-+Kd-Q2fNuyD=3O4nkI?3VPR<!9VN<2>>!_)w;jZ`iUgy#{fN^5|8Ukzm$HWz9#Z+@^KrN6$9}RFg0+L{356uX=TEV9uls?WfAqhgp8_Td7jc()OO=$OPS~t`?`Ri*3A{t4U|uDC%MwZ&r5t<<>Q*bddgv}<R>?Qt;*e&WOkKl5i&SgaEX#a4gL8NW`Ae@0UaD<_+RzbVsB?5ww2W<<h)g%iO2P3Ib<DsC>L5ukE5QO#0Pa!nUcbG;fdd5sdiMcd5Fd@aK?j7!g$ITKP7b#oy*zXy4W66*b|{(PEEIRwk^jthb}}4mGZprBe<eb^44uaG3x;ZE2XIZq{?M0mm#Wn{&vfj6=ck%Mz#ldj74}lH6fAWO5@w&u!?6F`+rKeKx_>sW5#mgwB-sq-TJN+cW$gzZn>fk&bq7`$z8<QI*ZFPvl>wyJAmlcM%UnX}uAzgF!WTKLLWvN$^q>I8M`xDKzcSJeL*>zVX^|`ECn|HJvdpKc-apI`R5KoR`cz99N_>dJDSOeEc8xMU<`(>Y0~rvz=fHx<2mS#3Dd;8X=0(MKg5qo25>-`qjQiU|QhHjOkv^$&x$^=;4+FSaO3I@J?;=6C9x6JoVs_T)n>SBF1S!JRGWlzCFh+*0CPSb3%><l-h-GCOE+7Q*a%?6MC(92a9uD<?DgtFgD-bbvYOIT{y)G#Qra7<@RefE)$u2J7ksgd+Doz)~LbS6WSD#E|CN)cdk8c=$NsQUG!+6uo5lyFo6!NY#HUfUkhS^ip7NK*laXTs<2ZxYV1268-!gKJ`^8P`#peS7m{1g2g@xq+}AxIUH{-}~7U;m4i91`>zN3|yhgTy1wcmyz7Unvu$O;sK+ek*OoteF3907H^ChM~9&;BvT^N&*%rdad8)RETVZ#p^G?O?p^vXT2Xy(Hrwu#^=q278LXI64Z-cN##T!|5dY9w}PtGs+^g`7hxUX5VG@H&u2BF2gpW#Ru$bBO)pUrh$UU2Jt!p1BNA&Ueyuc~DBs|s&46*Bfpg;n9OoEXdX?uoU4+#E&bThw=!j0YUczb`eP5(4Lqr)1!{>&D<-S<$yyFHf5i<QiK>DWE%KZl+L%|eZtGvDn5j1pPt4S6Sb^e+BQ$eids8w^%yvBHbh2aZUh0(=yK0%7{*rXVsjEwgFc0>62y7xV9o~$%8Lp}V3div4Z@e1|EWf<jZr6R*t%_dj4OkR{oQ9)|sEm_)U{U=aKaF_WQ6nqol%NF6v(Bs&551dlVO4_y9Z8*v}o{;AWJj1k?hf!D`lRY*C)iU+4P@v%V9AcHWpSQy3qymmOhC6i>7$Z%70P+2#CGi>AEQ)@SkOJ0VwH|d;V*=oL#$_&Ipmxo;c{TjCxFKoIdT1>Ool@4UpKd&O!SwW~t!Xft#(J9DLGj9D!epz*cWIj^sAa=-9HstGXEMHZdHwooa$OM?(cVa&uGiGXv-#G<^D@5pRd^l|IN((GQe#?9TmtYv=ACj7@zu}&bk~VSpP(Fi>pEl=I}~2o@Ca0?C-Z_mfJx+9VW5oYblRCK+NS{6$7wITS`%dbOf_h7&CF|$xqtOB@kf|}qJY{3^QUR|`Y0`HKc;m$5(wwx+Q985iSNAmrl!YXDtd6&-RzPz!%CcRj|}-*tw=9VQLUvB8|Uu!487-N_ToM2#4uG77_%ddGh<)#xA?3F-?-J9<GGAmNj)CIR;VXDS~-gp2EHqw(l$K!H?i=hEZ;&PueQa2*#{Bx2#F8?A9N29@S7oSwT%7gfgvjTFg(SXKl=oCt85Wn>7+U<vow{6I3mo38~t~T9nA)2Smrwn(wYo_9yI8;O*w^{p`Z9DUe(isNBr|Yr`{Cl@IzP(vf&g#dFB{`R^g#()lpxRSX=LjWl3?FGFY3LG&MPt0rc@rPdlM82m+vDbnJavA&~%n$RIW7w^@fVEDRw@m0HS9h+)IcOqMJ`84jX<n7nP={?YUF_NJWMg>b{aZEM@BO9c{G^ND~5=m^hJOPu!XK)G<{I^>cEm&|ZPEKh(pOYFl8y0C%Ts_vQD*9!wQ;-W*lD?o)%5T&T+WKydndYj`NL&%`suqiiiSWEr(6K7w7Zz^%BPDaW68^Z=AX6V81vp$5e#Jh7hUta307cW>dLPMflmH~@<-F%&03?aK1j9GYnkPTJP*ExjA*S&v{0=YUKoJ&JIc14gMxoe<spVA-t7UO#Cx<oWD^ICmXey0<s$yc#oiY?N3zzTrrz!W))=cyiPxASCEqOer=FRjX<25XSVqe!FRN$LltnFMc8hE!OU==QD6vYE>+n9C&D8}E*<haR3)NtPt`lt?U325(&z7RT7XOLMQ}%6_)0Si%MZH*KOwtAroWNF9+;jRTjkdCCq;Wu@j8ssH8b^u5I0lpWDf+9b-wE3|5N!AkHszFw>LGX3@P@+`1lX?){9Oa_+PVdhwi<|hv(j0*gxqI#qbPiTOEq~BLlzylJGUyttj04NmNT2@#DokD2;roo1z=;xrd2{Ui(?E<ROV~0?Z=6b6bOI8nQYYM3${Ol4CQjcHwJJpF)U}~9YGq`^MGQ*9XE}F{g(ob|h6&YqGFs%npNTt76-jr7={x2=650S91$DNl0#W_@oK6-5P#fHV13p#{%C`z_a+mE8Jfmm%h4@*>MkS`9e9Z@hennH1VMYLpK`PnS3L_X`sGaa^^YP`FpqJLGdqnFBvoty_u1Y|7Pjz~?UmqHNs7Zz=XrYY&F(pNr#I3A0C#1mi(F5UeJYm68>7|m(1UetCmykKg1{sq1$k;@wuCEWP2YApa@%Kd;%>wk`67h9RXO4=_pedwvxmm?$l>{K}53qx(99>Rm_LHmOl1qYn56~6y157DC>yR(UBaAdRq*tYn)FSw1|{Ns2TtwYnvvx;!y1h`%@k@4sT=p=}xu+d3bSVtV$W-v8^4Raghkfykv2_dR~Wvo$CZES?jZr;$fRk-8>a*LyvEmuWd<CVZW5Qhf?w&ZV$Kt(o_B46*!pby1|G7#4bH1WKToH-Q{^C2)zi_sN2`^c1WP>|?M_A_~-hhe9S_t{8#j%<d&<mh+nVoPxExa4f_JFI%tT!h6qh30#mw<g5XD<$@enp$B71%FnP9ss8W#De}<<0Z4Jg(>wCm5vAI2sw5fVy(=gS*NgsPdVOHeozy2kU@hgv97b-61f5=I%H!dZp1gM!?kzi9%`El!sO`WYk9&;tzdAohS(kzl@L&%oUp+1Ou*J5*22r`y`evs9O+R!phaZ&0jlO%9nvio$(X|dvq(behDY9EfJr?%u&us#$w}vAKhA2^uX>us4eIHGNyvB^(4<p`Go<*<ZJ2u<=_WsT_d7!{a!%~A;8yOAu}=kHb%k4EG=7Ewq$U>rn?t}41Q5n&v)*040YkE>UopPqL+oyix=hF>!DTQR$VdS%+F3*zURJL<s0}l`X_qLzve~e?C1Z;-J)JnyLrPd=`He-bCTd~N$oGp69lM9Jn~F;yfQuM{g~r-lK1BgwAWxwrHo>Qe)yn7d1A1UeF#HXYOI1gn1dejwu@tr~fi}?6H~viuz36A_I&tS}&osEA^@djF)rlQPR1Z4gUHyCZg~7D}vqDWSK|X)b6_eX1VcFZ}>0bs>x!~{cN6qi`hPG0aOG5#Kwq_e_G{S!PFw641z`!+ftymXf@FoWZ!%zdDQiW7q*IN?y`J=<P_AfOC?wO+MBPkyrAo`3AZ$?ojW27)O|4c@~>@75Sj}7pB`I@Z%Y>cf?eBfr&Q3nCps<PAyLSqsp*tZd$PyitRo(}@pn<6_qG$*R_%Tx>LrjHi><B`VQuzG23^Y>={dN+Gs_P_Ac+mwJTnVyy-e%z1l{Zeb|Xz>lEPw`ugIV|Oy(T=%Kg@RgJxY$qTeZ~2%&`f0I8MBZN23mKmi4euGgxanpCaq-ds=*8v2v=DA<^3i0GPCNiYW?V@Z5Qu-qF9s?&Uu;+5ryxXxtC0+BWWslGtggZzjb|<%b?_|bQbat-(i4ZpwNzV$5hx^i>DR^3KBZ;>18l5LDLvO39+B{fwwsy;Uk?J8+YIz^BEUKvFIN0O`N<53{t-0oS^f>s9&$y{{b)BDpJ<+2D|O6^0BGI5^6tPqJ&QAD*WA(BB5+3nC7>-#z^5t!H>*~LO-*av9O@yspkNsL0{m4ElK=f{N}(T`OsJ|af%aGOePtVm>Az<L#FJ$<hPYz><6=%7z>Ki=7$uabE`#;u3ZMCt!6)V6Ki0$Jk{}RAq#3KUL7753|_&tTR8DcGx<u?mz4C*WScrHiTS1{slBz;&W7f=<%%&*4JDq0^Qlr%hhS4Hk|9F<wB-}BDteKi&JI%JrN<nu>fVD=^QTl#r=8W|dR0U$Vv_)o>1RDV6nr3GN!(+CQO`6Qj8!nkEbGv}lx`a3GDxn$0?F_=v;Xb@!S^ZI4riy@hjhR4WBMZZ!-$|KKd4xJjxv%_7>7Wp@w9O3>Fz`khKVAxo$WmiRh>?L*UHAQro#65u4-<v(Hnp_=;`GxoixyQ!Sw0<I-PO8yiE&z4F{=M#{>~v3vxKXK<%`IXTXO^{D^Nm=`uNunk2ggk0qn3hyGu{o(;>I1j(Y}v++^S-80;b#&M|Kuk$SJMiJK_(6h!-KYo};6ngP=exCgsT#|f3+CICG!oz&gQ!m3A>ZS%8fp}xM4fDIxSS$R7{|0xzE(_e<LbuvZO5PO37XNVBKFenFHmKWJoXTq<b`S)1qPRV-@uI*R3{Fm36h#4wifG3yc!(~3Db4{2WBH6@&IDPN3@=VAbm8kZ`n!Fe*h^BWb^3%MF<&HPFPguT-NB)6hY?FfY9(E1D6FX?d0Q^dWt#yDj{qD5c0uyPzooA$ea+QSL=2h3f?4`q3<_*3A6ia*f|k{Fx8Wh3aEdncb=`ppBzEL{j)CF>PvoJf{ZoYYl6UwufFGG|XMSBo*I!M_wasB8da62uP>yzsMUx4t6FM|(Bdd;W5_!}LC7~maixvVfQ9Af++kWkP8MZl~Cm}8m_RGspLW(ZP%Jhk^U}*1Rg{-!zvJ?sFM}BJd`Sc~odD9(UcnDQi5=2d-6P+0S(6DL$&Q65H>zkdrbLTTVS%%<Ea3c43h)9P~*!{Z4DE`3s)pt&?IvBq>q&eDR<5trySzd33QqM~BfuwCpL%)g~)1zD(uMAKkr+WIkDZM5qu=-o`%ZSdIh8t2n$0QH1^te(e_m|wa41EAl+<$6EVhOgfwoQ--YKFpLP1_V3qq{880c}43+*k4H4W~!crYX-(um0wWf1rMctEtj#Ap`1;u|PTysW>@B5C8xG004l1jpIK+Ka}^p!T__X+W(NMf7o%g!;7!GTN961W@cul?7u`3+E8h#syYxc2pt3&1jYlETZ@+ulPxut^i6nJgS1wFxMFOV`4xnH@ynA9N5<(?9O)YM<yI0;wU&3k?<)EBxc9Fu6TJ(J$)Yd?H8fByorZ?K<uUqLQWIOhv2Cps!qU5sAL`RiXMOU<NniO%u~uG1MuQ8T#rk->=e@0usd~jP6Qg5ujb=3&55z&ERd>@E>QM20|Fz!HH`+I4Ws}6@%fnutBQhdp*2fnAH5n4C5Es>PJ5UIlhvfre9U|$%FbGjVB0}&kuX9yU;Zd+44y8CeJRkvCSX3m-Ku-mRdomdZ%1}_SD-4JMGL8(WK}19mak;ukrw&@Wieo}#NhDOxW8v-;Y*;I@6pNP@7-kB-Pj@l<wjl@uL=B9>CFQz2OtTo49`_9A9YhRmksu@yE=A1=RVoJafCC~7+OWU^;@Ew>KAj}4&r7>(mqBJkn_JR<yyA8(F{@iBk(jqB5*{WkLu2ybfkhxdKo!yhjY0*000C8qJfPruxpv~Vt1F4LfP>LNfY|2pHPJyV<zPrO5z-H491Fbi!h2;O7i`mJq_v8(4bOSQyG2!)bZx0(9&7W+gi4h}J=u`W7cIHAQmAfSo;p>J3Zz*?WfP94vx*m5XfRgie8_DQ)zQVa#!yAud(+?ChYR@uKS(qwEL^~p9}GX(eXxs*i;E<2y7A=dD&J0R(qF62M#ITO<=uoh{&&HGIdBYYaDbo-3nUgy*k~YxBqfXqk7jK~n2f69qeH|*uNy~if<weP7%&9JQgSpN%$#R|pgtH6#o>`0$dfRf1CcBcd@vS17!~SJfIu7|X#;{je24&zFvB1MBN4E`LPA7{1Ofwjufl`|5XQy>%y+p!a3Dh&&>+IWk+2s^3rMgqN6ZF_j0;Ev<l$jyDK}y|3-4C`^C7X2kPOTRM)O8gZvc=H85oP950xYw1Bl?f-a}vX({@)sz5GSIh3dZS`Bvic_0MxhT<fs^dU5F=pQhig|7u-x-t=epm5P~osouP_8UGHy(|ut+E_>eE<-hp(+!@!dVJ>#6F2Ac|=P&JFov4Yu4wau*W2QS^f4cuVW^?nkr!HRVn1|@ddARx)?=s^1Vj}+KU0%92r>;~_KV-y1_kKmjwat0FYgh7nu53rcg`ViUm-_wB>X@C3$$fgs`mgMXjqHhccj%{%$e4`2mU~l|hK&&&9>6pp5lJYzCa=Deu%sYYTlH2q@<9?I?s*nK(1Ht<9JnwJ!zL+~-PfY)-qPk!z!Blnp~2BW28Rz6OU5Js3Fs$J(aPzkLy&|ej|&Y%m~coax>Vz+1VWO51FD0d3$FMe3mX{(G??JvfrE<zmP$m4F3Q3KiKy=^7t8MYy=Xv#g$F4kDSa)ju%I9XA}IhU2DP5*Q9u}jIwH_T6LKM0JxldqBtkAUzm5VY(y}{e4{eW~7v_#LFD`stH}fo$`ekw!hvgWOtFL3Tz(T=;hyf7@5efuYA{7b>3`6rm7*x+9ge0k{;uGPhh>DlfjM9P^OvXOUO=pZy)q}+^u9oDqM#u5=6l@5I((Ue9KIUnnI-WCEU?+JT3<-n_V++EC3`641;xJe+hyX2sAPZBT;>^C0s$Y0{_hO%1C=`v>#G`MEV|0I$#d%2!N4?LBk`s;GqL$rXV6i$WwjyL9MMR?g+n=E%;Yg2@N|b(omdGi#3r)@6$yH3AP8)}wHyjUUkiv4+9;!@4v{l>HTY=%3Fp_|R&xwS86A7YhIkB<hKmO`QrF8Qx)kvaqTRLJY)z$TBS*FosmG?JU>6v^LPDTg#a~ngZPIgfhC%GCaYEeo?ay%_8n<gcRHrb$)5=la345v_26fHnGeU+@x0;y4imW=jQt)ia83{vjG2?{4e`A!{Wn=h=I4NKdKRYsD9M61ma>%^b36}N1(Sz!?(BL8S7lxSjE%>MY7Z%VJ|CmB)L5-~@gdg*o9cb)uuN6|zhUFDOf>0me#`<2U%>3R-t+9xW;_qVQ^YijgebTC-YpM1u@$1&ZNk$WA(Ft+sep8rE+SLcMVjz4ATz4DzOCLte~jFf2m=sg(FK^zpAiti>lFT+SmiAdM4=)SJ<w|6h1dIQP>2N%l(ih}_hOo%KN2@@npuuPyhpdi6PL_&iI4JZ&y5I`gnSt>YaK#>p$00F|}fhB-QLKJ`k2Ms0&@W6qDNaUbG#6krJ6eL6zC{cq55)80V97L6ffQW^HMIgZg2M;7bfG{C|5*fgvAW$LzD2O5sCPbo$g~Edd`m3~C`L{bVt6|hsd$q|d&bM8@aO-pKHyP)4*{)~Kx31f)6KOH0-be2od?MS((1$|k&+5B9OT6y(#@zhqD~S9YCM(Ii&hb3$#Z2XkAV5I2obr1H!ulNGKu@m9yC;sTzn5{wbBE1OWJn%G2t?^>vsyA?up7R|RwO0up!m@mIkCILB%PiAIj2>mixDa6i+roeK+Ee+@0K^B-s&|Ds26tAs3(@m>rMDv)4$_4<b*VyghYBQnf895<5C%#y~w2Sunh3foD(ryj7s4p$3nKfQ*BErS2YpY)1NtyeR8t?dZV!^;e!wd3kTA2soW*4@W_E{lT#_%eydiQsxj5FZ^yl4J|ZVZmI>;0DhwLR0cjWp4hs?79ti}9+Ff1<`=#L`gNoQ~e)h_xf|PZwWX1rI1{lC3k(M6E^MpCC*-ta$AfMea$T)|V@cOyWBz-m2c-CN`W1VwP;#M^N%2SUh6Q!VYYnf<81B*`bs#PJu3YTj4<nd#Tyv`W&JVXeIXXUK<-f^<2sXFF|%<#LD%QX;5evw>t&*(CVmLJUw%|*mnU(*|A%=t@nw&>hv$Y33fqSMhNp7>LbOB!{qgC{h&D`@BIzAb0n9;BGRB5y12IQbGK#VM@69J%3L8nYjFBE{3ybi&wayDM6j*2kZ@=h*HY=_zkC()y?9<S54|AyPoZ5=975U~l)_&*JAcG2{89zAK}-b@ew~^p8&IdbfWtqhk7MW7XqbwMr8w_^c7GGe@^@CB|ZABpHX5a>13DYZEsgv+;mAhLJZpdrNpoI3N&+Pp-la#x~<G5yl#frHhvlrBY#3dK8V6lAO=^(c7`}G5~QT*!j93ujgK&v>~s>^I<=nFa^_9;>7c@%DHDFwX+fN)E6&obsbeEPO2u|e{4J%4~~W@MJxGe`E)y3@jMur(t411@L-wr8{J=0msC(Ez1xrV8uN2u;*;&sUNk@4^C81Xp-ea*o%4<GHyV$7#8>$&oeo|Pp627EBqKSy&cTUfODnwN>A<L<kaXx`qzPvY4~)kMli36M^7AxTx=m*Hc=9YweG}#@4;QC~I2<%!A0u=2@9KwXJT6SX&mJ6!b5<%YMgF|Z^#A9cRZXe+3E4Y}kGwtadtT}b@4>u<=*jG4-k$C1%(cd^FqQHcC2OWV+9BU-BsxyoyTkUh6lbaSS+_9nS0<Tj5C-W|b9o;`&&k+wJhV(Z_Lsbi`e4{eoTO*kv~!N5HXdyK&GR%?M{aG*>*&fyb=$+Vh)OvLdXnVXfD}(f2*yArJREv}Lef>an-mv%;p#`%b>+9X?QE2ciT+qCw^C=<M_)|Ioy<L&y<}WWoajLx7{25QuU1=3n|$Bilyn9H^6Z`iBI!rfVs?Dh>lO3$H0+-7RJMl1&YZQ+{+l2sUdWubGWm*HlwTsWz;d*!d-}cdg4w7ZRlROwYNl>Fm73@cCbN}HUCfB5W}aWCn*4$>4fUYi=WPmS8n@ncuJo?gJ}J|*qtP5+K01+m`^bE3GdHVN?yo7e)is*iK6UQYwJXv}Z>Q@%o))t1DsQ__w8DNFX|MGc_xli|KhH9ajlKBYTw9`Xjf#j#B^tEVA!_h5O}CHGh|lQ#6z1JcyrCbe$4rCiwdS&(_Tuhpr#iT?5*YLM5sA-Fb?EJ9O%0h-m#(3@PYq1P7^J}`u}j<TCshaMQ2C=es1DdHa1MGN1|S9&T)+Cd)XN>E>#eQm882^^{8+ZP?B*$Bt<{Qj$zc~G6^p7!aqDP17uW%0fN7kM52>MTjc|%ceu~`CA`90iO_@-XqtlfNCnS>0K@LO#ZLqcpj3$%vQnaoXt#8$0SF5{rcOBJvR=)DAkXTf%Zecv16YF-NZA=@W4GShRP3mP%u#*oj8y64nG0Oh#rY`lzNEJt3|I*P(YEE!yFq{KcBwRe1+$B{#iE(}1J(v*W@pvhNx^PZmv&-=Ste|i_I-ZY^<|8D7QiSqW0%2TakTf4o2#5pHfS4n>SRS^#Do*L-&L`cna@x)h)uM-vkF2MabY6|Hc<GvYXLt)YEBg#Gj%T8sSUma_X;{0y-h-ha=W=z0PPxWUOAJ1Y8h2L#1wsLa$E$n$=!f>I6mgwxUJ{!XyEfXcNEc(CKdBQM;drcF56f7GYLskjq?0swj_3EKD(-tI8*Q%N=e{mF#*U^9$waeZ8xOQWWn`U(nME?`LV0a6{#P@J{Gu9`P9>i6m>%7Iq{liT(i<^A!DdKQG{$te*n;ktRGB0T3bBw-T#&rI-!R>L8NJhXB@7Z%)CGtkDeBN2C$)v{>d4o6YrVP^p{Tf9?(~!OiEFM8FX$@lZ^?|6w*2$6!jn8c`ucO9yUuy0s?)qP!@ZT#KcO~jGNZa;$}}rId%tBgzeY^X?401*@XLP8+I~Z`uLILnpB)-nN*-(jLMRz*m|>*Xjpg5XPKcAC%unR|uy_5EUi<pzr@|wbm-0S1*{8`M*N#(a2}&f_J9}62=H$-LLkaBseC15KPr1|!ktjlg2!(4)uMy>cjrD2AdB;Qdf&(R@cxx}O49H``+EB=bj<rvWc%InWhlgwN)OyXYL*weKUWcc{WRjK2o#l65E9<Ls=VO{<K1?p^W_QK~dv~a}VR!Tsq+oJ_ihR7<dI5}O9ZUEI0u(k7uxubuVFLjN8whAX9BRov%|$(9cD2NNRB8@zTi&G0W+nI*SY(pM0vAv7X;v`La8>vyY^nG^Pkt?`%X!(_x=Sm_yg;T&bfCu-Kk0G$$-5OzqE_abirF3U{P--Ab*kMW8@8qdp>cX_*=D^@T}<<bNqmkaU1Z0@#Wdt=sDVY+X!4v>d~TLzNJ8ax1&!c|q!N{}fFn8a0t;T8FuZjz;VNjxZ*27BUF+%ScL~M9g#ZW;B9R9WAV{##AcEz>01YTi3K)PAi3l*EfC_~Pk%UMjqTJG8jR~>BrP65ZrxktRfPhG)k@A+`=g{F^si-KCw`HO+>*K4JZMU0@jCYLC8_|)qC!2Aq*!RwMJGwtldQ&zUr&jekl47B3sFajywKXgN2naxs0MkGK7#5RB#PN7EAd)0Gtq<hk$<|8`<fA|(jzvTWF+&MKMrH&60097i09_eqG8=+Rx{(80x-J|seRC1<?^sx83(&pdx&DkrWh*k^7Aw<;>J3LnC5Y~dKY)hY?ZvfFKU46GG!q0V%tSoIXZGZdE~dDvT;9(t0#vB6?iWXy2=IYgzqXLKzAsly{#4O4t!5djW&zzXBo>xeA{6s$&58%7?1?aa0L$2jUD*_7W8kyz?SNc0Yvr?at&9zgZbPRe!tZhiF|!y}lAVMe*@G*2k|6#hTOVzRjX&qne5OgTVD!+Mf`f@wB&9-;U!;-XX+=PP`0%N?yg|B^QJqp~d@L|ioI*g;kdO1_BMqqAdyk~Q+iqrdfPjm69&ykud@SVz@m64@Z&~pfsuQdy>Z?0&y*L1elJs?X-+CR#9bZwZlrd3~xv8FcMV)77Y>FUW|Hs6@&7aI}*JH&juT-v!0M`F~bR)cVLk|cQWtg0c*yMXq#C}0_%+Pl*B(1s{^W!uy(@cpH^zg*KX8>bS|L|IsWpA<KsWQ6re$6|H!~ZJSjQP=|{kJl>U4>-*UFOUT*C0xps>u?5H%)<*P(jHl=I%Oo>6{#LjUff@MH@}KIHQr`f~69>9rGyBOxLqr__IJ_IfnkOWF@aIT!A2FeS5_pn{t&aiEe<j#B)JjLM*Fa!d4!y-Lsf#r`$>8Kv{8D2@YaY(kAg|r`nH_B}b*8N$H2ohu7#kSr}uRoGb0<$8njBv}!p#O#FV)l07$MGaqJxLnbwN*aDm*q!&`!jxmRYF-#<iIA1VMJ!E_jrc~CphM~)n!fAYtTG~S6I7}eL>4GmRaPd0nER2FOXeH$T5n!1Y#V!iyU)04&rC%K$yN*bfz!1`3Z0j~M923$z;H?V%a!})q3(-u>DUE~HtEtRh?z|3(Whl0O8)5thB(<`<So$%*rppTb$Krh6cw=rM!*E>|&l4q+h;XO0HbEO4)~p=Mif!xh>76+qVnMT;&WWsxS|{nrm$s#K)|`6H<CT>@<ky;mVf*~DMXJ?O*Y@y>lsR}y9j5@kPbq@Gm}+yQnZ*1N@~D<M>1nmABWZ>wn^Pyc=3PIzUmHB%V4XEbF783=6hJNrVxFbu+Nu~z0j2l+6gw_6*aon!skPIiIS&a9AFm0*6NgA+X#FExf$^g}I#)5oN$~wl2gRlZB>3qB7%3NOG^78RSnD>iaWR8~(wdM`9a$6Um<NlC>dzQ^#FEFrw1?`1B0}ZUuSSQWT|>HX=%U)(mHQt*k_E>`@?D~a=?sJeB_r?1aRkIf#&r!X_rbM~$JItVz*VQ*<Z9naKq2_KM}(-7GC4qJBZ3;yZ+Fn=HM<ZYbsvZ@RX2_i?iS*a6)d3k4I2d77Da$S%Kov1@Kf|JEvj8C#5HN0q-2(z`4)#?+q$(@p2n4Oryl$brBN<rQ*UyZj}~y$nc-oZe0&3P(*mw7;g&b>4eG(uN4-&_R8ocUr|1VHVA5E#IM5EySiwymG^Ak37WIVT;5`5ZHz3g3`Wkl>k#GT^;bYqVo*>q2fLssJ_F)xboHXVFKfvH%;BaJ~aV>sQS<Lp0ZxaYlon4vK|94biV(ZEdryQ$+h)Y?!i<~Y)eh{+Hqm)MTtNEvkN7)-11)1^tu{-jR^X&8+Dd>V#N1#Y-PWUr=6tptZ%plco5@W755FR0v@nQNJ9pM23vaWQ5x$hIlyjG3~tGt98tMlA)_H7Th^`45<t<qt86l0MV_2Xy-!)6t}dJ`kBr~qhkDZ?KmI9OF>hK=~*4!F{NZE{$#WppQSx2ow<;xmm$Q0tknouS~Xi<3)g(fNeNIt;JV`5!`bU4rJ@3uTn|Bz<b$@{qgz-Ne^(w!7nQrBcswhWat-0<5Uu^~LR%__>O+_hwxNJcj7;R$7a?wPv21P%KBt>7OeqH3fmyVe3M+Ak>(Y@aJ1*KBpEM=OVC-vWw?)R4C>hEPN=Zdhht5qZ!%{@j$ZQWjdL#6|1C0re%Wyl?2+SPo3n<O9hwH1IXii=@i9_U`r^Uv(xbh;73+%th5TQ`ZkwXiml{%Zv;QKV9#kx6VTl=glm$Lex{#fG#w8a^7Jw2SYcw40?CrUc7zYS7;Iq{UU9%et0I{zez6w>=OCR4rFXz$P@uC2?Sm%0=G~KR{5nY1f%agLMds-hHQ?ZzJpU=%vaXWe<jqP+e>gD+o=3Hhh|XxL2@jwR!IRu-h<ZR-Rt_$9f=Hw_h{U_MO12B|nh2!cmvDz|7P>mJ?*-UUi&gPc2Fqm<=s7=?6Pm?nLyv=|H|@Y?ul}9>*HG=)Qtl9+Ax*tWSSX_2BTnCu&SSI%3bG~<f!&okZUEFxBT%^AK_KqeDyNBBs22!MpxrTw+&`}BuMof@0%c0Qh6sG~?|E-0*9*lu0@IXf&BFA;ryAFJ;isD&w^4Ax75RkFzF*Dy3n9tsG{$MY!*~1aQkoL=g|llg=G|YD$^khk3=S$W*VTC=ksk~3$(RCJV@m2e7i79cYLg?8l&pB2%+ZjZ6%T(*!>u+vE%7YMRI>y12ASzTbt?4m>9HfK*1zPy*A1Q-XpK2H@Kpf}<xC6Q<Gi1Iy2sd00Fm*MUe-zvFx@nTEdc*)*c|9mGma!N43N+bKrQ3Mg2jNI7Y=~A&W`$h(<kqa8M-%Dd;5C3G(YBRG1M6VPv0nTHp#C-*Jr_gf-V`wh2M<eQ(MW8tITQgmttafnYG<xn?kK3>w0<`hq_sgfO!>1N69%^l(n<Q>`*`diiSh`1)y~!KM4yBbiNgFtvEkjOFx$k>u*s&TR#q%W5`Q|pJPE$k!3s7DIC&1)iayygk<!1xA7^{Hd#{weI!>IXCJ;<7gIgQW0#B@JG_%M@dW;5-kB)<h$sKgw@icS;2;A*-Cg64p6`?e)0US(;*W^^L8+>mfyW4JhhR{rlS=pCwV^plx%eJ9Va08Da+c~M<EI|PK7rBTgYbr=@p1w%H_m(;<4W{knQ`JWEWTGEB}gQ67{l080QM*Ih!{<j$)6)9R818-qN^~z$1g;=K0X%pWn?piTN{Xfh=RjfVVO9ZE>R$;vxs1)<r#AGK*~4H#7H1r`3n#7T&W5gp+_}rUJIOd-ipFw-zvZh-GN~ho&MC4Penw>bFdLi99s9gplAVM0_atz8x|q8kiVVfud&Mq<=nj|!+#D{H3i$764M~4sgPbit%xK2Ie)~&QOU-E@}Nsl4cdaRc-AcbKef>j2>DV~v_YgP2knTIr{lS%2h#srh}T{E*+-KyxerbiuLFr%0MtlxGCbKl3w%$6%@>OOGQ(p#7*_JEU_?}7t_dXzoC%kE+sB`AIm(MFShj~=sOp~|%5-TF_t_kMzH?ooG=%(8V7FOZlwkO~r?2pv{-lL%XJCt7CFW%@n4!35(%)G<8YGo1mvd>G`H;O!@_C`vGi5HMyMv$(9Bbl_mHzYO-qam%=UL=lElbEA*cXNlgua5s8rCU0QIzWzr>Bfrp?a^zt1P{ou~nI(uC|0T)*nWs(=sVB!-!%8ln`};2*4Q(wkS>7(3z`MMNN6mSqlAD{AfBP;_@4qSYKd6)$m)w(H@QW(qDkQyZDQ4y*Q-wg-lw&VpYf130_W$w*oJV$X;`X?GDlv9H)Z1svn$Ej(e6H#LrJwH_vv5D{crl&n3Jz*;>(glg<Szu$f3~Hp^z?SfO|mQ=@~ziOu#%|4)7P3@D_7`dh4Tz@K9}Vw5Abi2#-%fcidD7a9UY>&5UjUNdVKtUE{HY0vAlq@gis$Z;k2_zwbIih*O+;*h&IC!na!Q&2WVPW4rK;Edw4yB7}XaN&h511YBO%b#vbB5(p{B66gaThaQ?90WHCRO!XYbYd4M>W6HC?<i<<6tRGZI9_4E(Q|gr-?92Zb_h(8u4P_=%iM%BI2Q3f{Zr7KBjS=>zAj0w<-CHGwUP^!4BcJAosNfZsl@YB0;zn08GC{z>Ie%Nzz0mRX--oo9v;-+t30gpGx(?Z9?ZUIDp>b47l*bnR8z*in9g&^iythD@Q^Q*mex@nSd75OoN^qr&dnguGm)t7B=IzOy%1zFqfVDQt?S8u|5`lQ!wdFZrK`zFfi05~as{v;gZs=$?GRC}@gHmMX4_hv8s%=1*nR;gt4_#wsvl%7O*-n4rt!>~MR#R2)w&NjirZXuDnhn&)01>T;Wv7x5wB0Wij_?_a4L$mUp8+9jJY#DmFy7pwO^E80e(vm<w8)s%XzIp_9^v+6%BhrqE6cpUPHEb$F~a#oq5xWA_<`XCqb(IXw&@ac#F33fBFy@p430<ZcUgqfK%dGgZHfQO?!fTn#Y$5kPRKtAyi81{HAX7N=PFD9a83;e(WWAnrULKf_%jgmh41(6=`Z?GL<2vlf?ufo(Y#NwN3fJQ$DELd>R>{f{Lt#_^u*C@TSDjY!v(wrDt@t;bF3l?jGd%_qw|@2vUL1vDgl<a>rj*2@{I*if7@sCTc`WhA~*b%;5oAGIMqfayh~;O&^IaPqubQp{H99Jjac?C^uySB!bHSH3H%tA)B5-qOao>Ph0)Gck~njN(3ZB$_oZtedV7jvTb@ygKJ&&Pnpt;aQbh7DuYPb$EOSsbK84&no$IZ%j|n0uzj|4GP6rZppoqf{h0}F!hE>`nPE6eZSZy&_u!dqrh6a9#;*zgrN%Gpgq%G>b~Vh?&Nqm7IvdUc`_T<wzT0%c@IK<b4&rGqaiI)l<hm-2F(HA6Jcx%w7X~;LWlZ9FYsKVIL17?^Gd5e}1YK2_1{Tt;c_8T_4G1Zeqv&qcM$WEUIovGsBodK10cBSxYsMH}pwrW#6$IWLc`dr;s$IDQzg<@2WTZqENl7=0FaQQ~gTghCe*8}3zaWF<!!18nezJgaR$=(A$l|x(kXA<4M?T`E*i0sZ?2Am`Nn1z@HAZnI&3%UP%PkqZI{?w=z+BpHht$<$%<UF7h%gQmHOWF3(pcPRY%+8J(o#MxijdbRfZII)ik15UC>N)!q~1>j=K_i^xJ)#Gm>te+Z;+||0w(46dh=tYh@O0<71%*z(aaoHw5v)+gf3f)!j_L6KBTykFcu<HLK#*JC{i0_@t1AH--N25^yu2813+iN^u1Dlf6_1P78#V0+uJcO_Oo8)0)XYcWj}*0B68E?mIKsUm)DM(WA?_~Yxy!^p1&B~W_6ebkbpV}2oRA55*>g^%XzV`g-C5?u;xC|qcqb4O%z=~Qt2^WMa<*+AyZlT$+TY%Cqb$Od)SmzN4}vwS0qnvnxsWXf6m2A9AWtZAC()W0jQo<yn?;hEu;_|6m1zW*Q)jU<HDIj36-H<5U}|@d~;TLpzc=QF?UYN%lC9$n(x+cRyPduKoR}Tu_D%G>j?se8rk~W7ACKyS3Lc2xcQ=?8yimSmC4*{MQWoV<*Z7sh-s#gAQ)ljF`jBfy?7ZoVzq-%;EHT=i1YL??bs(lmGsnn1m+FZKt8GH#0H~%A$SkxU`<hjwJQ{S9#p;B=|!#FHZ|^-Jm*XslJf{^781;3zOKGX)ByJ9E)vT;L1e1s#0mNnfG2fIs%iejYv$-BR7%$eH;2ob)r|+&f(fVhxd}$^k|p7wAyCE9cBT$ehuHAoz#mUoHC}d>*gUgBkirH=`Ml5W4Ak>><EWIDl+1_yxsz|r4ZB}|<}xsMEpRLG`WmIS@%nU~qIqb!t<8W84y*YWrv8LO*C=R%NH8X4U_E|pHClpIp`H%*4-UVYb^4kGDxeIZmtdIaQtAsWrtT^7qf+CW<3?kD3$B>4jV%toTI&dL;qs36Np|%vWfNbS?6RI}fJW0~Xuoq~(F*|u_R8r80O9)~1=8e&1a^v4h_iZ1V6z4v_EA>0+IEsOwZ{^@1?^s|3}S?j<(#7oDIJ)Olz)?yt5qQ~gEzH}G}z$JciFN;(Vci>U8<Gv4lX80Z!IQaCwfdF%BJ+n=>=Kgab<e^eXZ%;H(|t=+p)OQN&*c<<rMBOwBy-jh4?9ShfFP_@y#=hH2FuHgbKPa;#$jOv7OKx%xGIew|vnG+G<!3rC>sqfV9SAcft@1EkVOaz+p&F3&SSfmIg%22~Lk^gje-CKh$<Lv!pBcN8T6DNvOBlM0T`E9m>Jy(%(H7bsc!dkv{6nnkx<}s<@Hh+ag2*2k+Ya84>~9e@lP!StdPNP|yYnOx&G`?y?$zND{=|i1n*q)}AblP~%L4&u>!}q|P_p*K9^`0?uk);jbQOGsiwfFZ#1Sx!|#AEzPE&H7R|XFxavJA$Gh-=9Ww6Jf{7JrqFWJ_0Ah{IROrG+=zI9_HJG}T^3s6C14wI5?kwt2EWQDFgWOni_F8zD;x2zc_FAkXv)6~3Cat>H;kcNv*%COs-de;_IDqNlpwEM^fm#>(##lAU5!`ys0sd^>4f{(L0rOi5vi#e{X__rW0-aMK^zpF4{zd<B#a+YZVZ<bGX_cHFYu?d1j){ASHta6r%<nYczUN&Egha8Q&?4#=5b`4`cstbeZaDU^I-pehW(_Fw(9#~{DlD|2rPBQEi}!n;kF@kK~Dq>`$9eTC){01c<Ct$Cu6y@w-Z$yb_djPX*pJb1w#Q-VQZY_fXc_M<WHCo7VBAl8;rvn56wZpumE5VxYme(DIEDK*I{nBP6z!zY88`Jt^lmF;59sa%B)(>y{J4Auq<V%<u_65j`N%DJz@iVH3Br!3S^L=Z^SZBwAGK@Hem8X&}W*?dYs3j1dyP|=pbf#!S*%mdT9}7FIwoTW;5>xa_-!tf<<>V0WHqD$3)yvt<|6Zk8}vt9l*%8tGXjtV{rF8R%jPMJ3B2I`0-?f8XFd~I=~VxE(uf;0YDv^l(QXKR7Xo4rq7S;DpBTt|G<2J9Tba#i9u2S(ng`)7&468J=6;qe830s0wnBUoGGOZxnR~KMG*ipRN4F1tzAGw;VjE$3IPz?Ou}Son9kq=RLBJ!M>lW0`Co$bT1dV};WlzRec5iZEKUwpCbPf;-N}&AJG|s`pM+Ensw+4)p%h#g6``A)9>o!NSCbp;_)ZlFLV#1uSIVDwcw+|o@~RfiL-)g-231t|MmMxV1U}~D1MvqEwIM`<RVfIU={FH!W!GLv-hn@?>OSphP!a$|=2Gk1XuK=0Mr|+5(VA<5z19&VryZlfL}zR_S`$Q=;s682?%JW)150@yZx5jIRV8-txzPhzKrrthZ{z@84XXnjiyzK9gxAVDrp50U?bE|(KC~f=Q+Uq#?wuU^Eg0VFx>E*DW75J<#X?x*(|+W@E5ie14XGMPz@STUJ`E{|{`0HAzT<36(S~KTx5$pM!E}3t5lO@0N#x^zoz{(pdEX=;aUNzE;=GzRPP-x|MZl(~Gyin4IRF<-?*sNEN+);`KY;#h0>RK|)9lL`v2Zwe7bD3~YMo;Pq)3##P3NDio5AzrkM7!LBS<`n5U_T(Sp;I#-P0S;46lhM6^@QZ3`Ce+c9S0U_^UUZnPvQQFl@0MAt}#Oz7UY|8E4(&9)#5D3=!4FGaG0|-7wAk<RH*|`<$b8e5_=+MF7Ts?agBbXJ;_^qy|%sGVal|{d}o!?kd{{lHKllqD3`KQT+K|QN|ZmNZGEY2UBj}?LRMfn863BH6~54)LYNBt)zz1E7uyBt4baLQ++&aFsmI#Bloc^R37)_*Nbx<O-LUMU_d5BMFX&}XMnW^+c@#~&+#1j*(YMG{<>g^k~1Qr{l%F>5O4!Yn?0xKdoEn3Doszfrfq^Ja?1C6^+o%(>b1HgiB+^;goJxAZ?m9<iq8H?6_7g6^kh1prmpeY!9M<*hpP{@vfwyvd66JG!iP~{i^glc^vj;05M2F;2#}=_p%^MY<KUcb8#$Viwi47tQ@|FwKoRS66r;><<6GDYg}dwR5gZ`*Qoc%PBe6SGJ_QN4WKVJYlQS8r0VZ^+rhsXOsGM;qvUO%xfX+c~ml2m;HDjoun5CfLLa7BXfMBW~3M>t@Hq4T+kHx%WWS;_c7sS@1CZ*VibDKd8z&K=D>$uL2ESx;LBZ5yj1Tj0<v5#fPQzIQmnq7nfVqzBJ^>pduBy8iS0U`V@i3UJm=uQsvwEa;xgw|Lb5Nmn77HNXM96Nogb&9ys?qfB1Z-)wy#F}7?V8KZv&+l39d!@hJIGzHw>0r-nph+&1vxmT~3)7c*pO~R3HB{jfA2i^)T&UT6PRXJ2eKRmV*PhmgSQS_iC?9e*&Kzs%LWXzg8>dhl{3vtXhh<^QZIS1T-`RIcl9YZ@fM_O200iau@u@nWs3D)uf9>s;?xAqz527#Vpa2NKh=C5yxz%-XMjcqoXNl)bFKo-hz&;o&L*h|A^y{Z%isO(d>rqVvQtQ5EL6$)t+w)qmha^TKAj^)kgMswm>PIj(ip27IObi=CP#C}&1GCgM$$ObO^>>+F@(Z3Al5&0Dew6`w8m%H>(x6l@F%N%|om}d<D&6S-g}*JMZtEF^A>=Lr@>0H|k0%O>xxbbSaNGvz4%_n^gi*&Ki8v^vc<3mJ)m3INr(tT&jF~Q0XxS`m*+pt?^M8%R1K2pj#r_ow8(fcweh2)f!(xmfo(%9FZ4FFY#DRi2T>>#i_sl&5u>zSz;b<|T5G7Hw{#V}-KgiS78XRWw6gO#@XnMVxSw+Rd(NUo-xH8}w>l!u#g+*bz`c!JAwtDDgZnDQ&h^u87>|wc?l$~5)-Hd6qL{BUmh0-fb?nYO@5Rmzx&?)=2UwzAv;l+Z5GF3?Kk*hc15qmtuLr5)e+ynGN*1QsK)9Kvsi6A7295QCX^g7@HeKhp07vxs*iTv*0xEV%aLu)x~?c|3o2>@mIgaC0Gs(Tx%;8l<v$@IZ(f<BZ?>w^Q|%z7<XN)!FRaW2(0->kL_lLS6cKL^IFeqF#-b1&KRiPX@w`B`y$G2{htqlkp=5cT(79l!0Mr@!8n^0`?ZEPLm*T{pIB=)pA8P>8^9$VO@Vh(%oBt{tKn0YfRrjIXyV?)fWx($Efo3G@})zWkn}lA~uN%pSQCvd0v)0ye)hH>3ogFw_I3-dw+I{r+i)Bv{BZ{sdZMGtf)P1qD6&qK~niWFUAjEHrl+k_!z|A9w4MVB4mVuPWwN6d@^1fKvRv4af@=(g$Vj`5hXXm)M)a5S@pt;^YJ-T9G^CI*U1wW)L^KHfRkM5n`TPg18TugJdbCdtsN27{>+<?ZNZM$&o<#57JO$>HpuA_ogRVET55+h6G&_xfQV0C59EN!?~MmV0wKF#oQ5Zqq+1(7ln;FKz|zNpM>YmKPdjYv;s^-X>a!+12y57HE29G!96sTU3nqG>B9<PA#TLQ!_CKo+mb4D5?IiTo5`<fSdXme4^OrqiOE3wOb>AXQ5#0I)I`fc*4p(gI}S_Qrp;GpHPNyUSd0^buvdM>=^hLqd84!vdQi3WY0u5_tJ|$n!<=slKZP7MMw#v)nGf7rsADucC=K|?rOFkpkA743K^G$&5{KTi(~L&N-9k+em>Y^Zd8~D%O+a2;ij~z^pvUr3tpb{_)ZYbu0b^7q#oYOlUiZavL;xvOYP`)@9A%JX)49mc>H5h`R*C)fm&;m9w>wU(TI+9|<~!kM4^b+TytQXiO6BYz+2!?!rr8s3TS$fcr->xOFtINvjE=`sSv!Ih%q&mEgjA~Z3n3By(8};C_qbX!3+m-XcGK!G28>hT_DPA*K;?vJBM}X4Jw8kEaUIo4eK)@F-CdYVNp@eeVbnZA7H;qXG~FaKUpDYme!D)aj}?K~FWezJyZV2`7?`UFg+FDBT>Y?zh!Jnl3cz!sB|o?j2b{Z){ufD#_`Oum=a6R=U@=Cm>~NkO>5I(a0}dq0f(3}6$k{=hdJS}#aQ_Dy)|ar`FTsFjhvg4%=zWax#JxEmBC2Nuca}u(61A`%CuQ&xj!LkVX?P58LFHgHF(k?2OIKx`7pQeSi^Z0{isZ@NR+GGAZ*+f^@eB<)_umG;o2r3_cfD3wMan{iRIfykRXpL`iY;bNNRa|dYU_MhQv6Osn6L}lQVCZ>$N<Z{66Os{6Y1SeVE{5;Wqg>W$+d~izzkuI{Wn@s^Z@@TCJlneF(n}^8f2=`Bh`xlA|OvJju;dXeOu?ham;h||F0Y#otJ@dK=evURqA~h@a5KrSuKaP;!(dzDfl|Q3Z<i!H|Z!~In-Zb{2pG8;B40&u%J=%?-dYs%8)!Yt0TW0aV+%px8bG;T)D@m2Bs02t%6)tP$c`O$J7!}nF<Hq$tn|BxKb)?yl<?#ygVxN8qp}7pw+C!OhE%A7<>gQjBWjxq1W$9w#B1>Crf|;c1!}O3DC)UP&9baMM(aA27?kL9<Dcs8`o^>o?Rd46G)uJRwXV4;m-%3$!iWd-k_MtoC%54>6=A0wB2t$zi7rEHnytBYz#_{7rk(kxz1_F_Bjv2xZt(BzM<dA^p{=8`a^0Ze2S4Kad;kuLN8&0$svIo4DIxKnoQowk;7pI|9H|Z58cp9V%c&L!;QzK&`ASlB!x^botjkUa7SqTc)?DMzGXd@pmlXvxT@Vl_r*2InR@Jd0VsIYGD$ML0&^9#gQn<Qu_>UIE`~MUKU*a3rh*(86Q~(MUY19kSoVR2a#qOxxDP#rj%qO^IE6<vd8)~-MeL%+)h7LhP>h@x?m2?Yes=eU0K)jul$%df5%|C)D+*ZguIds@Eq!NqSLiKuRAfeH6^qky7*y|GyPVzBzQ5pS0Yd7ak&c@0`IWn7?{%k4{zMU2AhEO?x(v&K(&@Y>kMaXxbxll=KybUuHvP_pNx=tUtgJZ!4yYhkU(cd0rJ!GFH#ln*xnNYDQ@NKRfBd5ByMRT9;y^m891@L_MJM4dxlLy`6Qxm1OlesTimNlgW=E?5-|D}Yg^cEX<y)CmJM)RsqTRQ;9Y%sZ&1@QAPzDbL-we?D5VJ*8(E5o$qG7%`C?3uY(6+>4PfJ!C8Xw{dy40M5Zun1faHVvps7t`t1SNq4fj@#V&y|#YT3scg6mY0}PO>IWZWxv3Z6>*%XEsNHUp=HWZ2n}5Y8ey3cCNKNO`C*A_Dx}=Zis4Q6p&iM>kc(!XYVR@Luxk<23hC@TCiN8atwLJ8-MDnx?5?fUgF06D8*r-gxn-A8sWGp?pPAzEsF;A%HTvp51q@xLBI~{=|Wg45tu}Ui~C2(3aP>O+YUFdZ-1ktMVbw7kCX=jQMXFuO46Jo8;A*c;Bag>+Crq&#sL`pqk$q}jpLaahboagGJX1)rx{c%s5NJ?av%Y$S9KiPZ3sh^&MBsiz_R$;Qtw(c-WSh}*4iqklYg%ZbDd4$Gou+iu@Id3%CiKws1ZG;`=F8*YtQ1-Fd{G^gOg6SzX=6D@($6J1`Tt8B?K)?@g_cAbB6}ORKYjRF{F`dT*1YTf7b{49yOEq9UoH2(&)6j-bw47^awK4T|ifbEQu>A1h1i#!zGPJRKen})b+_$`dO4)BTFW5oJ2@!cm6k_(U-o9TPe3m7#9NFMIb=ehrWHJtnh@q*x*LO{DKz~1g_i8V&~#xID9)fIRYx};%?80%W&KMKG4uCL`%w%1rHH+P_!S-CM3VdJ-Q=KL?*jL6Pm-(^Q^<$%W;XkbCSqtU2L9QNfiB;H6+$Oy8_Ghhf$3o=h}lUbBeD!JfjZINngI(>9R5nfrGkc2gicDbhGL`fk!8;QIk~E#jkh2Y#9VkL>bxK_|-7?Y5!u{(6`yfW~iX6C67|3+mlqStJkzxNsSHIeV|8&2*(>uFhQ1RuI9Y2g|O6VdS4-#K4%(%On7kvf7r#jJ0P)K<U2=rv{Y2r4YkVhr0F!kg`bB)X?%4yqnah13bYF)y6X(UknpP%R%Kzg%D3G_AhctF4XaRUfhcBx+yGgp=nA-!h7AukqyJ@x9F!({a4T>pP#G;X>c)$>4cpo{AgPL<Fdp;g?$pc1-Y?NgjfBGLm(3!$WYa>%!^4Oi&ZWgEil!7Zgi?fqJDMH5IFoQ;)2VZ>zaPXyZ_kt&vulz;7KQB%ipE0UDi)}aR@@D8CJLRx;D|^aIRZ`cK`<RUUJ--*3s?t-&c7-qIE&ijAGLV{c!vN764`;~vn%Dm!RAa|GX^}BPIiGBH3+ofUC&!qop(gEWPAWHr)_*pSsXLISvB_VK>=%l8uP{iBd&l(O|4dA6|ut(sD9u7hLx^S6fCpqD>zxid%XfhSARRzgr%eYC_FS7W7cJqZ>s5Tm8JXkQkuOuA8#@V-b6%11Q8W-``$i-XvS=v$6L)bVY?~HrrW@4?7+x|)t49qNE&cDwg8$cqZ#o*p1M>Jl^umVY)wxe&LVUFqfsPtM>=ZVz(}WQk+u}_$^yZuDb`d>YTGe*#xo2<sqO=#SZsPO8W2h;ocPg{%KSzYnes7Z@NTE2SeeW{e>bTIIeBRemXiD=x}!iai$Ac}{^!jA)jzkC2GODdFl1^dnAK)U>S~Cs8eO^YaHmk_G9rV*1_5Fa2Fbrq0VXkI3iMb58iB71dlQx8Bw-Cv5uLVhf0=y&T0&a3h}-D4A+(_!D)?EOM&xWrB2_G#eWd@J6ni-BJ4inT!5?yzhPSoXk|Dz+*?l?r0BAQft5v4ID=azEI;ev>>(*rNCR7*X2oSN=SXPiHM+q!^q|?XzA$qR)5ZcS>w-id;{M6%D4j5*iLYwuMni9AQN;*F<Q#hZZVFB8s|E$|Q=8I`#ED{__Skr^&FX%OS-M?&Y-K&FLI`aNYPG1n=2^ZXaqpHk;L{gs?sn|!QVgQ@p6!_3b`%85*ISVk}K!W8!`F+X11ibU_fE+SbpIY=0-#e{B3W3Mshmoqz^xpFzme&Sr;R<w=4|tpOiYk;Z$-S$u{7%SK5usw*9#Xo+c5>FEO;X7d=0V(NaK$(8Q#?6E=l!OaMh9sr>U98UL!s}u0UC0*+th=c4F=wJ-?sS$A=grSqbP?(<lc}01bH@@@+}|23PXsSb{h&JxHYul9$bix&cNOm^Nhtdd!#n73cOm*{|*pS@^!<6_te5l+t91@S2(@rI2+tzl#?&0tNn()5f+^eK@mL)X3pD+>#XjSbS#W%K+4+cqe{N&l&;!#maa01K&ik8n^uU6Nc*&?iLUIOi5T1z0Puc@BF51PPN9Gr&6sAp@ug8KmXhoovstZcpvb^rNn(>c2|)GWdl8xp;VJ~C&e&_qmJcdIlLILZ+>&;cbfM;3LoNixN2Rr$I$WkQjPZkiFVPYNJ(RH_-v5vMvc_ue-lV?U9o7I<rEzWcNU!GpxYu6C?tqqynJ!r<pH>pvAvqObsukiOB!l!#$VRb}!skJX?;1M-fh#(oT$11qmFvMXazEXxZ8TSz1XYt$j!i@y<dLM9^;_@YAxcP^bFlnQU#Ur+^IH!-$&x+{jm~XJBDWI;RRf+Jo<Ke9vIanv5U|11yayP^H|e^nKo%qe4ht|Pfq(Qh)#IWxP3f-|HHVhHBUXmNnEL|{M<7C#e!VEoqo<l18{5|%GhL^j;W5eWJ@<6p3Ec5;iz@rkLNP?X(hzgG_P>Kc#J3T2)X$bp4$OK+5ute~<PJyYl-A7W|895_nqkx}$VGUaExjPgSsUP9o7SSV9D3)RDbjq>LzTAFV&7h82m0dKiySDqN|f?S`FH$DN&7CU5|8Ja-FH#FiqO_anf?**^GZ#d0C_vb%bHwq2)l>5MBd+Z-%Va9NaL-#X2KGpbH{$;ODx>|3RGUB6<pxvayY$cT)L`Uk3rNPX6Lv;ffo`RT>hZ!W6@81%b-*GxUH!6C$@|Z17k35C5S4Rl+1tpEc$H>svfNR@dKYvzPl9?5F`D+x{alMK5fQonOO$~oOpd&X+##hHFB-!e1^#XxiZg&G8*T)3BiVd==;(+Pf?h+Y?IMy_dYR0SJIt@Nsy8s%)W#OdTdOy{XPJ8lw-Tq^y+?3jKY{iqhG6f<6yt$&i_<7cGWzHk#gc;BHKa6Zt&g*O~3PCEC3eka-q@7DS!Cjt&|*d<<l$>gRJ2E;O%@RZ}Zyfoj|EkvIWq$$V4Y$LyU5c0qs0gh8jAT@Lr=qUo1v8uiE-3XhYak+IrsE1kE^<CRq@suBjs|{y#8|E7+NVpGAB$MTq<m8^Lkfc<TEY@sW!=_Gv?i60XyE2Jri)#RtkfGk*+dJi=@d#F!0FGX#Q6#_iLMlHKEOZ1x;dYX*?m!P4|`XXBv=W~)C_-Ck;ffY8X1VrA<}t7@*?w&{OiQ}3N2H_L8cF2@g7o`9xeoPbL_Z?T~T2p?t|Wh+-_YOqso!SAb0r$BMa9hsED|EWKg`*Te`wBo~<LOFW>d&EL;0dJw{4F4d(2~)7IJCuf)!B%n)OV|kR-i~MHV1<FMQw_xba5-MJ+19DVHp>WME<Wl`#Sutxj(7^51PxwmBaGilJw@WfAV@LM1N$`2AS3C-$qI9jCB08!P@GQrWbR&cD+!y|_7i4D8m{dv9^4(MCEgAgOI{$6>67PZ5aUktnfHY&_1tPI1x@{(tM7=SW3!i1FU^-+2sA0bPj}Qf7E{3a7uhAGJvF7X!J-2OT;3tHP1T{sg@l`d)`+MsITXuJ@It|OnV@RKa%&Wy<*8*n+G|13Jhsczm3u-|eknrb!j}hKwHk&vyecCbZ(bn-Bb9WxZKz;`qGPbpl@^(VOw_@|N<ixCGATK~N2wT44Xe(>RW4FXL8c@uiKF^MFr>{$src9C{KcGR%U}IlVQ>kw+S*Vq{II$gnb(EHSa?QDo0=Yg$*lu=2S%INGno}Nmc9`>8CY}pSMK+)7aJ^*mi}-CXjR+Ago;0_Q@r)41HGh%3}h?90<udo?^3k&qN>R#)|md~6$7UHwE;-2uMG$aF$2$M2zeH2D7(zumitOVQ|s*MdB{jPDVjxpJt&YE$Cc+2wsuIoZhCG?%i+P++gE&v12DBl@N)9R5(?9RsIiC@`B(144-tpa?2#fQNEa^`T0O@h(vpUs6Kt}fQK!rGOFr&P-|I9W`R6E-19qH)Lfld-P!q}n#HjQ$J>x}`7~EPtAU#Yg6r?D`X|Q6M`#^+gh@ei6Cqt82FT@g9e~)m&|3-Mn;}v2NZL)Vg`c3s<df=s%ouFaLd@7$G)SqPis70<zh?*(Z!T);W97m<Iv05hN3o7Ctpfi}Asd)zx#l^Jc2)j0MehiLfgfV5dK^hGgU4idz+2VXZTpD#?n~-%RLMZLa!DI&=hR{hl#N5oXkE952{T(@j)2fHUKMRB;=NNiih~q7A_k%E>EKBfBu`wXI(S?K`3Tb1#pQVt!|6cT(hCYit60GrumIxuWF%gumnEO&@@!|Xr!B<ez>9d26b8Oc&EjNq4!qTu27u*p(VY}-T2K`2ep6Z9BZ>YSQZdK-x#nd4#FH+N_bOlF~Z)Nq|*sCKHFUz~iI|3-U;ajG;fV`l@yb`nFKGxZTX9?jtPS_kX6v5o7;!mI|Hqz>k&Kso7Y7QoeM3=bgU!wmOyYwFG#v>s!Z5wgG4YA<ele+)0hnlM2GD+uGYb#!e?FxeBi-tdb=A9pfaw@RH?TReaqWPg9bObjRt_yh|FdUK5!xa!IigFKintaFV3=$kIuf9(kM{cp;v9IeWnYIF+PAK)PkeWC`Izci7@)PuF-O)Z&RIml-!=T&G_NAn$>lq5;3+Kn`y=)KMfgMiRC?LdsY`|KC@9!W|%yj04d*C%MGq1X`J9Ga{IUTU=-_e8#tix1d@6l618sY5gzF8&dTC(#1n@Y9Hi3AZq&bZuJX8{dZ<pk=(INaRa4jX-R1|&4FraHDB(V^&z;(v<#uR#C>Nf(O|2a*x2aLGk)$R$B1){$Aa(Bb1bNmb;;tB11)Hp?p4m9m+b7DI5^Md-4B$zjkn5Ldu)r2*PlZ&R?jKo7Rc^FCs;0;?~hw;EbzS6dD!{Bmoybqt5NTDN5Z_@_st(oVMJ_BKVo>V(@=bf*<W6__nFLXaLe|M5R}&#t=0jEeqcWy5G-v&ixuZ1$#Fk<MSzS+O#4C55qldS)7nhUC<`cSv7AHIlaC9fvoom(xRKpuQ18wU1TVC>|Mdw~@XkiO77O2(~i=KnS_Gi4P~F+8?9sdV~1SnnfgSF+DQYG2GnMOniKS;8-(zby-JO7z|>C6KLLGlMjMNZOj89x(CB~e#=1-ADcP=si-LY(SIN3xGU$Yq46PH2uxAxs5GWxRQ_@vzoy%WT-TE=X-qA0ic+r^PTYm0Ja@aIF3SBsb$<<rLi^66);!<2LHkmIi0CVHwQ9hyB<U`fby{_w2^Kov^X-#cTW&+biXo<P&m`(b2eO);d~{)HXR0bYZ(x#~$M6o|w87jESf1K}Yx6s>n5^G^LSA#2Lt%r$Be=*&^D=RS33O&C(0UjnW^(Gp9$va@Jk?^|#_5~jDGE#p<PLt*?3TX)Fk0Y;veq_~k((mVDaUcg9OL)JjINR7F<il{(jcNWZF2!s)(4hHTHsD+IQnF!-!y@aFii-^ujJ?LzPBd<hx8vTjw9Wwz-#@kwZqxP70Qx>0~@2@U{s<(YI^Zr@wfk;Nsljo@)6-6ffNY<tfWsz#P_hFJP8tL)+VzKreiSznj?e_xn9HYX(26zX@)CfqT)loh_}l!k~*E+U2nV*6Tt``sadBSxuakIZ^;no^v`NvUA-?8J@(=Btz_?yh2`@T11qJS0o`#kld-P`X+AyvJ6)SuX|UC-5&B;<*3h=vkff6S@<d;d{RGajDzR843)0VET`jtTBQgKLn#pRNhG}vVox%~-S0JCJJy%a62--22fQQxemuYhz#a&TLCwGIMW?QZ87?|*R_lf=j3g%VNli0Fw{{kr{k6e?(<W5eET}ItVz+%zULmv9t$G~${hVF@M#V5f=Mk9g)IG5(kM74NN-!`{uD{|KkZ2vw|wpb-*HK{L2q%V3izf}oio^uo+RGCuH!Gak#fC8y_lG6YNXd-G5Ywhxo<$j?=caQBjlokIHodG5;E89wm7W;wYOG)ul_W5BNH$#F<P|EI-`EFX~g4tUVa=dvYW$tj(HAi{EP3y#k{_JL;f5RcJMKG;cjvYsL_*EMfs5gGZX<)zxqnBqGHwomIA=tM3lc>YDWa6v*z(|2E#V1u(fNHxOKk>@Vtwc|7A!JwH7|tr3NS*}5V5tULC+oV!^JUidKdISh?}$$5Q!`7Cby@1yx&h^0eG5i9&AQ^rqzdmFaT}zp0WzNbUxJfQyF06|_E1lrrW|YWjDp6IAody@BLR6PvHFrhM8~_?IJD^E%IGRzR53Z(Pbt@e7RP(qF$zDPF#r-|r3p7C$rihSDCaHU-}{fX>J$^6dj_B#;{fQc3YW|V59eFJ<3tk=y@+y}`fY|*wi1LFW>mV7feZ!q|AxB%fVlrbgdielPTc<2TtSApOl4hOAOh+q0Ml`Cf~oXuQ9M(S0Y|?ZyFgXMtPi50JGX{3e`2T?X7Z~7lv^M5FM1{6N-#4w3Un@XOMu5vHVC3?=Q9QBR>Ht|q$KV{{{3e6ljr^FJNnV-aZRKUh>Lj&B(`PtmbU#j1hwiYp^lXbC_R~S%K;N&Dqzp+9(D`!Lib{s^vD@wn0!w(g>dj*)xKQaPsxM<BY?opOZIbe+JN|6YE`S^h9%041`VxNx6H-Ulc6voDZ{{<lUmDAwnoVB46wcLhS}iu%t8GsA~wCR^q|Wl#wgkLG>tZ!dSO}ZQcXvE$0l}vTs_u?ays%$@R$p5#^8jNz*C}NVV;H}7cQ@yHE^vDy!xv?syQ&LZB0G4N)E(e5ekC6PAo@Dzl2_%t+`8!em3sR*Fc8mfb!OcrK;5!iGG%kdZ~cAzI(w9U;{h?bLN%`?e$<6hS@W{cBkZhH(o9wu(Sk6j=$C}fX2^Y%5!rpnGSg}f-Y&LuyDeyo;D+-OMo_$?x_dKROP!}k~UjAYefr`aRvf!thUNMB*oSxv(6U~*15Db-fbSGjPll2O)-Nrk%MzUj&HVuevYPOVZlH-Fv5uo^yNZQsAXi7YZ8pW!gi;U{W&ZJO()GO{^p8Jl0zGVG6=Myk|2U=IDSe-C!wwSUy&foCsQI_L@zT7H$5{3Au|+u>H)>-yV8b?$O1ctpiveK|5=ono}lAf+T!Z+Qy{fiH_Zv^`iC{7K=5LH06U;s6d*weZFaAVr9#EXVvL^4`T?WEFm-_<u*@Wie7m6~hBgYT9+jO!!2O|99U#TbU;%XcuNNt)73f3JQ6G32#RRMUspIYL<~4(e#%?8!f3oP9=vY(hwGFBsa{%ss4<CFCs*ig?YjF-ogyp;K2?6aDnA#52Y}F~M|7TR!rU=8E=S|)yz=vv?G~Hb?wu$Un19ASRev=t&M4`oKmJ}CoJA^Y3KRsAUjDgLb-R1#@2CAb~={$rSuG5^c1EL^Z{+MO#`Y3;*OmQAv0aJLWdOoi+LwL%$gE|Qz8yAQ4wxRh+Tmpe61|S2QzHF2AL&nNzLx;L7{g;t<7B5hq<!4vx$pRpsYAd2>;%3QY<ZBU<eYOvk-_OQtce{C@RG`?Lo8w_OHygCSkjS|JStYJyk3kI{5naN#f-C=S_^q7u;EU7n_YcmzID}b(^ySwB5Xb{taOokQ0Lw7on8tYjK8vkBH+>ipL2MoHxTs@%W31WlgPDFp35pQC7i%(fA`u-5rv4`7RQL9ZhOzcUQXB$-2h^o0%n!$3Itk}X1s)R@d1flRuG%n6hwuwr>B)?Lu6BWQ6n(E&ijo69!s5CkN&N}DPC`cAL#F&`^0K=mtFns7GcswIirkc2gxpN>#nPv@X^xNoO-3YjInJ9aXzc>lGr1SF8!zlINsRW!lh_XR;ERAk??m9*E*qwu*F<^ZEy)5IRjG`Nqhw*oG+Fa=F@-&6PK2WfFBBk@F;62JOpyO06;VTfUcQA>Y6(OSCOyeiX|t*^l{>LH*k(qblpt>~`WQjW9;qnWUQ|g+5}M9*^aII=50NoJ$e>l^<l_Gg98@0p3-!2G4~^p(Xz#(a$^(VOcm&`MsR>SB%MX}ZMPkq;sgXg$a6$0ag2Y0#gM|wp(aUkrripdz8l*pTng<aidXk>Wp|BRA?9(FSHVeT;A6V74TBl_4RqRALxE0ZyuaC9K^U^U(UH5~3+F9R!jlPZUHFK2h|4UH(n|v>=zUs8=LcYg*!(2Mbbs~+Ot|$mFoL~t5dM2w1*3J<Zz+BzcgRq*DFB<q_1F#j<OJOm2_x>sC5=6qWrzXcCpy3yg9j9jHKbmcZTUa%Q=M%>0ltNs+*)0sRe(7u(>4_7v1a$G!bD5}Ig|V9@U0#9~b_W~~gB3K_tuG&&Fc0?|oz_(LnquI=aeDvG*u)idye$leS=z+_KoEi__FUXT?-LLuvhGTHLYLMTFDy<yok?pEVnAa0F8jrA=_Q;K<=R)1$(pe{pIZ!54`Uyev1SwUn@#+ynWZFSD6t9SEMwZDL|VqS*$_`)8_lV0c|-P5FgfGQ)A6bY4)f|9RyOxJf<b{mfCDUr_w=95qR1~N`K&vS8l*Y&qfp+yYvGuSgiE%hdpz#9oi{GH98Gk20%5uf>a}Bk|Mlz7d)V$%3_)h)$srXMb85lXV~~OG@TL|Ye^o1%@fM*37NK}k1Z+3#EAWyK(+sdh^BWnTW@H0~Tyzrg@Qru?SzceyRdyc<@*|Z>z`Lfy(!_BNmiZXskHexc+zM}B9nXSG3R6BQm0u4VRV-eNo|Tp~;9fR{gfW85SND!<%7u#CWxCdE8Vg*g!DbCKb8A@d3Q-08%6K8Df)akAMZCl8Kb3AxW8gSoDl9ErOvM`eEjreQAbVW#cet!6Wd_bH5+m$8dHnvKT_VW<Q9XMP6=^+8?={4D*MPZ1B@(fC^NA<O4FGbphNZfZ3Ch`QWlk3W|5RAW8iABMlS`yJ9xWu@keZs~4<zwyK`Z{KgUT`R?lV(%bgvH1=QV)Dtkhx+gs51<=f$|M$o<iK2`NaHS--*`Ir;S0m&*7+m|jJI7Dmxo<r|kQQ+4<Zi(qpFP({?CY=Kk=u1k%>Sp5md%%H5Tg3wA`gdHX2tLjj@pGpmRMMgh^NF)x>Ji5iCXo*v)GEkIY&#@vn0=L)*YJ?SVvCBC1R55pL5B^XQGcwkbG>fu?N0M%m3Age!GKqOPktICzo{P;jqbzFLo9+0;PvM%OZQZ_OWRNTq<?iN-WQB=`7p)NFQ*n)CiqLgYP|ArWomY^k()>{azMe?AlOMWFf**p@+X)WvPB>r>Fg4Vf@<O)E9-O>;vC8cZsCGxu`|dA0yfwmsXfW7I2~F>L)#YR@81xX!)j=mA+%pG?F9ymy)7J2T`(I!}3eaDA11K>RlHMVyk@A>1@ku>$rS2Pa;x+(Npx;1yvIjtbTICYT1qJ(Wz;z|$XvO|2=r7Y5Ng>?iut#|c<R1|^2zOi2Od=x>RNUisP*K~_XTcLgPNX5oI~Fw)=<sdHd5yw&dj!$(ou2{F=~IrGVSqnbq|W}wn(F$o%@WvnM)143e2xj;i;|!{n9xbRJ>X0(B?~TZKr(@Og9zz^5bkmZ1l(2RZ{>&iFNZB~#b<qZ9H*IEbU#j2Y-o;yp3g5X=o(_3G3k<TJv9vnIXu&OkSt}P+hAr8iD<wj<+?q#a8B1kSh`*^Fkaq&fzNc#IspyhPkBdh2^AhX-l>2kpt8QHiT)=b)yB+3l7>@|>CqL}V|p?Jp$}TRnebOS(Ft%{eYDWkdLG2=)U#qZhW$D%6DEO-!d?-_*xn>7b*F}QjUjqzO@7ke=tgl2(Uq!<d-K9k6sLI?j6>I_{QE3<`wJkc1jOQ+^huOx34qFDN0{zeRT<}_&C6Ujn(1Uv+ktjVl`X*m!{R|MWZMd~d2eEm94iiMzXLb-r0rf=C__HHYeOxzH*oDUubt_{)q|%msI&5DoDkEYFF+n5s<huG3p&zaPMZg9gtNxC%*0aO?;jX8BEHc_Hw}shT}!$z{al%T#Ev{)PvcU+>7aD$UqQpe)CsmE7AZ*D>!Q%gFn2M93rKgz4MaCYLxh@!@Asxt{??KYz>%e>+{geZ4q#-3u7WBvMnmsh$e>GlXix9qc_4;+R`hHEmV_$Ow&Ro_X1g2i8k$Mbo+v`Cl8bc~&|Yb@&G0X@v7@|w7JW6h{VM8>=JpCO*Pq<;Lx<szB<73ft~_h4tizv$qS>&WV`t?5$jaj?j>vprAQby<+uW`PGHOKdi9V0NvpCKn41&2sQIR>f6XtVK=;2Z0P3D#R!6@|j!)vaQ8QBDO0$_eP)h01>#_ExjRY*el5X>qWJ0`~YOi^{We}nH*W#^<p$Y~3|2puX-wArW~qMXqVW_Z}P%xx>G-m3V2v(x@H3U9JeYV}rLvSMXpAFQQxn^W=kIjAOlLbH(Nao4@m(XobdIf1{Nj{6A>Ah~GLrln%s`KLd))t0sW<!7iw3fq!|FTDxlYf>%AU7057`*~J+!fy3YHwnWpVuolwpm5l*w-x)+y{6^sK0q|9vQ!*rNHBNcAz*3Kpf<t)KnmsLmZ<us?bx*GqCVXcFj2g()3`(=iUr9E)~Kp6Kf%K;K{Y+_*UK(hYVq6@QdC2c_Yk=ycYiarbot+tR&KmXBN!2`&|f8|r57|2%t9S^<Gn`{7wE_5Y*=fVX*KYuZA!Nl@r7xE^%A+aH;ynl)hPhK7J4-LK);y{_6N(c?e<92ku38G-ZcbtttG|+s5$D#dZpbw+@fe6L%h=Hf6;2^$;K$um(HqW(;+kr4t%8wn$4yU?S~C;331_XL>Es-N($|%o{Rwc%H~)Z{)nh5_Le-f)C&|+F$wV;UmB`0Gm?I=lH6bMm!$8Uww!TO90)#7mHOP_R{>CQLB(G)HULgldbkxiT@R-)FOMa?yBZf$5gPURuRDV?B7gmt-SXUwuS{9D$-h2LEBwT|+FEK}&a)eo7nRpx5#Ur9slxyx2S&87b3*Q``-S$EUOMxpiFOVB+OxmMk$gjJD99wcsNBs`Q)&Jb8p6izEJ^HLqc?ITs*|bE1CG0%obOux^x(F=G;{G3oUR0({+Eoxk$Mg-odOWg#Y(mKB8dHJ)jy#8e=|@FwG51SX;XF%zQ*f4Ps()C?~vSlY?r=@@=)PQ$#2vTT?|e)ohh+QVa!c_7bje!@4T&ezV9zhy_yiP=pJ?{L2301*eh_9TnD7@lOS->yafruNe%m-lp2sKP2w?qn8Ii#b+`DNz8T;v`S-X-A2ouU>Jp>_!ylGB2KXWefo~NWg-OG=ZUvLT!wpbEyif+v5KPgqm8ND^5#0+L{5MeUitx%+WHJ83G=_b&1E(MFX?A~hWT|RGZV`@KtVQJGOh*0)k<b3k$WRV(N!EPsB|_zwn)CLoP1AJQ3QoR{7oiZzMYAk}S8S^yy0qi(8M$7DjsPUQIx9}ef6lzYBdFxz;i}AL-S@>=fB+bvEN_WV{<3zv&d*UoLe4()`*SH#IO)a>ZMv=-<&n{|8mkhp4jRfkZ>?&}M;Ou!f~l8QLtSF4d?wMa`Pdr=>vZI_*==4zWdEf?ld(6mO=-5BLBpnhMlwIeo<o!t(I%W>&ra7t16^ZPM4@ZU^F;jh$s-D(^s0vM1$b-#k6xOkOf&FEMF_o3P*W4kE9itt0_+=^>&Edyo(Cl0OU@g!STMS5(eG_0$ol(AB;A>yx!bR>#t-k+1B6!=$`8w+Rzv}0**TuEChGq{^1+MpR6W1A&9h1lw2Fa@ngh$rsOD}g?mgUBs1`;5i=^g_aDKS84Px5(kelq@)=h@4pS%yfXsv?aPkAVM`(J_iWx8}O{LWTLy_tWKNS5g;aJXbCF)W@Tgd5@vj<Vs-426Y=WqCAw;fKZvZwtZ4J$ZLJ$Mi2PBnAJf_7FfJ_P|}>#*#CRt|B*0wVtHgADb}bZm&QN@kuw|CLjlW=V15|#`EWvX!SdKyox>K{nRUovyOk$9@}KfzP@O5DXW`d-3TOI4(0Oyhu!VKtl0!(WR<qnc&upT*Bkp=E<e>&1CA2Vp#OSeEnb&*-%#E5-4qH+>gjxYG&0F(Fib;6l9bgA7un(}R3FDzeFSHb-C;g#f_O6C4gHY*BT)As*0ZGDoSFiiBJ&jfV}h+^g2YDJ%Eai|;&ez%;%pG-#uL}2O)&S{I)|KHIAMjWP((H_*qx&!6({AN8PIwPi6}^CBTdIFlX!BRO~wXnGywIGR^x;@T6!%J*)bKL(E4D|sUxR126E5ThnmLz9g{d<$N1<%vIcl8od59v8ww265dlRLWZI|-eKU08&LVmBa6D+@LX`TBb~a{<0a%<5<1kVQ!i)S9s$6_l!FrTWWm2DMMir0j@XSo}_w1AhZRixlGj)aK1G?f<Sfept+?T6l;zlDBTU8(#<hfT2tJOww?-=NtMa@}|8v4k}M<QZ!|LeDF)VdnpgmhFR>$GXyr(+E@kxHQh%N3`vITT3=p2ze_9S@Kcax$lTI<KeqV!)_RSUxH*m1Gjxu2JGyulYX?krfZwZk;t{E?%!mU(c`=^^I_mKMjNX72>nT;*~^*+)stza*i%}JvL9?w$b6i(aGO#ht*Y#9Crh+zt&?pt`1iMXyAO-eKldqt{`9Htgh?M+Vl-6UsYlAfk$tzOH$cnUiLtILc`rMZwQ+I>zsb0L2bS0%Xom+#SSsQ%>NRgbP`DDbQ?f#QaKdWjUwDiVqw9(m|U5}Z?YUeC^g2rc_XlfEe-s9|A;r~#@BtH?Ds|A=&WTo3j>N~!+>EA1Ma4a4A`v9*csV;Pd5jQ)a{*`qAU-5mpB!R>_oD_55x7igxWG`uqbSHBT&`gV|5q5&}U~br-2CHR}x47f0Amig$M46U5_Ptm)$Jwq%aqfp@cW|A)@}QB14T4!U$aRiA)*6QOzdJPi=CEAuhwi9x{S*(~;D5+D=88HNN#470l(pwi)z-;f#Fq0)trb;zgiwGP8WwX~utmleQx5NEL4f)$yx_rTq=1GLL^->(C6a4lJ-D8GI6<H}5;2;2~v<1WDg_-DZ-S%wNWYZe+<Co~0zK<hD<0wKp1<Lrp0ShgaRv4-S8yaj^9<sby#Ts7bXLkQkqc@bHLJ$0juNv{*Pn&jhSu+K;1$GuSfv1)ox34B1`~24)+?F{ssOxgeeI&RuUWRVqwGb&Sl|Iib=oJaV43-m-p8va!4R=I0F?gc_^f<nhY3Z}+RpX{~4mFS2kj^K+XaoMr?bnYuU*Y-47@h7#hV80K4lAJTf`IAhJ=)72al^ZI7hc_jIsLAss}1Q%ymQadp^eXiD__2S?ATXZ^6P~j?Kgy!%HI~;R9n0Uloc8jET+cQO)<q(=9Hq7z^Fuv-ycSFlIr!<TG;&QALpdn&B;KV5K>vOr!iJtBiU4+5A05&&V&g+9B!oC?*>~OcV0tP}$i@57lPamPSE^^^MEt=M0pQ=zT2}mb!T~10Vk`$nvYh59d0sr38QLEpCdi{n)vK+mxD`;!-Aj1TPMq?z@fbvq$;@+J7M0W)Inj<&AU-(n+N@R;P0aYkDb_wqdF~^)bl7s9pN5jnWzre+xO-rKY?I?k*vpAhwI%@xd3WNAoKW78>hem^TJ@gWKJH|$3Z2XYf0ns?Fmc80d@<Y`YAZNbQmXmyHCT$q*Bv_jraAW?~z?(GGv!keNQhr5qEX~D)$LwJiLgm(7Z2y9?zG&9hj7^nm1Gp3q-UzAT+JjW#c>k|{6QenEttzbWxLloPTO%*9LUTrn4&HzWDe0)FD3q_1K5BbqAeu+PEl`=p?$CDNzql;}Er+|`;ZsKG83`Nc=-&a|AWO_3-9^s>8eYuW71gh6UhC2edI<_X9Y!S~a_4gKKO1Qp=4>!XHr@zXp_U!D*G0cI6CtlZQH2gpaYo9~j>DV%l`DAnE{Lc%!Z5+qmXsYt<#2Bh!`<yOmIt_+$3(qC0{hMfA8hn!3*DcAf^0%(&+V>C*O!)TJU(m(wrvLq4luoz3%a7F2goe|Zjz-84Ftp{I|6AVXwo-V)*ac==*&~_dCkQ9<LJM5{|YI|-<u!$goW$#0@SORUw%_k+Ddnf)7BL;y@!U?EiGVSUJ9s>#MxOu;d6PIi}J~UCFUi0|Fzw!`V@v`3}PD(HFlE<6{tb+o&sZMT@E_TT)-hZ%IZhWFhy}kpz7E5%670HA|rY_15w7)QLB1wf(U(tmrRlodP6L;s{pZSo35L#US?;6A3j$2#tmgz$4TOhn=m7E-IfHK7=HIKH8VsueA9=N)zCs*M{R|HqFc0j5|%33L9M#QIF)}O&Bu-_*`NaIrz$Z<GN|WOj_428E^&4xjroc{vw?P`MPPl7^5~?cMBEd<Y>?b-V*A8(Q-G!tsUU76w(5y#qK!-Y-O6r!kP#PuZYv8C0A3&FzVo4|?z(c|iR|QouOz12SmL8ZpK`_%Oa0=_k4hCCnWDucm;Xg@cA=k(j2w9>bN-Gnkg(O4($KvyekV9}`w{Wd39mmkL-t-H?2u!%MDm+fU*H%}9sE$J5~K@3$p7mHDW0^yEUw6CzxSblz6cx}%zO1xSZ`o6!p?+WwhoiB7S6p@AAtLbR|supxd=gp0tMQVzZ(#u1^j3f%jVsWk}MaEhm5_~XYmYhIX(zMty+@^1$g^%yf+!`7uTi$QnjO{nc?r*V7K)5VNi%k`Qi%;WiEIXcH>=t4!s51&P`YYdB!b`5lX9iHj)T#Vl&DSi1_SoH;l-ZfHA7$E-t-5c6rEz&k&+MB4AG$sPt+rne`GQGdVCs6{FrD7SU(|)w6)M1o2GT!QQv67)FpvK|~0d8Oa_&0H^gG7zvROUYZj9A)<!pHN<?V0zKVfP$-J45e;*A0>2~;)Zu#<or=VaV9t|5PnHPf2`Z8}{&q!u>D>kud#MA1T9CG4Vm#=-mS<f|Nx^E0ERW&uMHztVPT=RW>klYyN4h2ay}xW02mczjnHTNUbRq95T<9tn^#l`%x)V%Vx4o4O9b*IlBaU7P50w(3Kt}^=SI(|c3}q}Axp_H1-%%v`MG^mc?%^3+5OGt{gwqu^B$up?!3uVc2r`aZ%32I2@5uMhqDNkxch)*1$)zZ=Wu-U+F5FO|fY%cYi3@-Maj3rH5-O7T3c=R>D-hx+hIKasy(aa>T;oCPhw<iv&<H|{VsJ_8YRXY-9quHPSV}IHqaa<^YY3ztl$e*#Q0Nq#wf&=uygV$<IX`xw)lm?;8F8t`5vVTBE~b5&RVx&b3_4f1KOQY&^nVRZtU>#pUY?WhKR=}4V?8|ADGJgbTx1+KQ}3%h2N)V*VAX^`QRj2s_NJ%a{kPT>JoQ?p+vaC*c`M8!38HU&u(17F83?z@%`ONicJARj1A65JtRXSyWW?g~F%iyfXtNHgQf#LjjfFW0SIrG=`mhBe+L9w1-B516{F$HTb~XG`7RTd~)MpUOxdt@TaR7oqfaL`zm!}bw(&!U-z@|N|Hw3m(>JrCML_I5`4Lt;<#**d6GY0s}@YCXskklKq?<-~-tbcOq5m9as8L+F=GA?$ic_iLR_)tH{;o{hh``#{wGQnYvf0l%zKENVW4K3|kMc7P~&zi7GjbJ7ndeL<gJqS1qB+DmHhfPeMD<EOg#aFxoyTKE}G7tHH(TDbIChmm@T5ne=I=Qr&H3St{2Wjs*QUNG-E;*v6f<>IqbgYvov?YrKreT4z9VEdpQ!GTYI8a#c-h1)!AsyxK_rlm{63LjMy6<HG>=&U&o@JP2tz4z_6K^sDFd-P^fIezi<fj|ZHeIbQ8bq`+meILL6eV@nMi#kvW6xon8wO&A2k6}JR4~DP%*s6CS^H3_QJfc-X4%4g>YkyAWV4+?`Nq^>hK-BJj7<dfZzoZv0rYWxuYzsnPmDfM`jb=}LWUB45g90VD8A{9pD=LIG}<`e(Nd?ipu2X+4a@S(+!RkdKj23N38(X&Rd6LT(|Q(%07{1|9D`hpWI89{aU3QOg@TtC4})<?WeNrUos|}l(*(cccjR`OI$BL;^pc}qzyc{n(vSNK6Jr;R(A9p^R3fTzQMZ*#5M?=o-~(@28}?I`rM58ex8<C6J@9=%4*+#V(Pb(o|DX)TdMfHmeZAHLtu6Hu4FpR5@)Ec|{1IDM5+W1j08zM@NIi-k=|jOl=|gWFiY@E0{9i$bESubh6n5bRm)s!WU3>s%&W^~((Z5jDN4<{r8rHZ)&uwfBOeyg}bHWjQf{EN$iA~0!#%M{rLJwgmK3ir!GG<Y0b0dN`wx32Hj^$jZ*5+Ao%O1wjCS1l4vh|_reX<9u<_YVVF=2oA0C8_hR2v{)NG-xTVL6c*%o;OWxN}nDSmAk!om^t<oBdiMFm~rD>r$mD!TLJVOt&%Io2EW&#3X4E3cxr+yQD>ho1XX0V2<eiGUt3lp08_Sx1i6>bONy*2IpYbwojD7F&9)=f+W_*LB~}u0jbE+A+z8+rjhR9!R!#WF9HHW`cl|Qj<z82E`x}9MWDcQWT8O5>HoX?*VkV_3|TP#Mbz?>XC?Z$Pa^sUF?RI(OSdWbt;5GHF1$Z6^)2u`7hSb4FbtT!|A9W3US|qk#`(P)Nd*&e?`T?lWdP%*o|m?;J55>WnmRIMiX4l+wvfl;$DGt))aEk@q^t}HAe$)zn-+KNg~n|YRGz-`%@p@5sW)IVo)$^-{Er?*Y4A>De9(f*?NS6SfLm8w05x&VAWU-ZMuofv!Z0m&(meP+n&K)c!loSwQ|yz&>5asZJVeUGMgS+BNk{-n07?L^@FtU{+;1w$Wq5n@gLyD0Brqy4T-76y;ebd$Fsw&?oPSN}^xR|Lh2D;e?zh*dcc{JC$9K362WSQvyUfj|&X=gFx48iZNSfsVZ~%ia1{hS~!5%rqm7{2*3Z7~dt?Nz_D^|CAp7m4>$2FYATsobc%#r5xZiwK`3&RmkKB>CoYKRZ{QIUCHnJ4u-3>-2z8O^6FjgG%AeP7(4beT;2{IeN5ojqwP2OI~Ksy}C&0h$j)epc%-T-H;4c&bur7*cX^PM!yQ!t6K$Bwq6;nOm+UQA!3I4P<a6{l$fgi3=56nBOm-Opx)AE6BM@N!PxFiRssJ<cKQg%Zk@6{$p<T^=d?zx|*>s*Lt?1(u}-|E}6WBymUi?_PoN4%ji7=D1()yH)b@)zd8h?m57cDU95@(0NE+|U9ga{;j+iX`V7d?5&;Vwm##<G*}0ECKJ{YjsWP7099|$y^+Mf}bi93Z=Rv*F{*h=v@ak=e9llsjH6DJTQmE;moH2>>y>a~Kbj*YPdI&Q{IfgZYV}^XxUN<YlUK$JZyK}vRbGc6FKotX!&b^}ygDmxu&`7hPIp2>&Ap5=7NhLOP?ApsuU?N;1&2|_=?@|cSz}Zm2e;hewW79iRS}wq7APA%_bMw=pF@x*w3n6w{C`p8?o#)aiquhJ{d7%65q1)MJJ}cmo@BX)mbKH7P_qGD?z?MG%lCPKQc<NZdD>)h^0g>ae^2Sx<076eE?kAq|wjsYb&Y|_<fq6ll8wX0z`=zEmLWn%e^UD*7cXyF(d3tA#a)l+|OB^(F9dbHhWM{ENCZ!<$3=#Jns0lonD>&?Do`>djdAM4tX4JX26K%Tj9a^K%LYba}Hd&zF(!~}7ala;bYf$>@^@2-j2o51{v~0yPl5MPXYMamX!{T!Sh-0_fLGa}H$-FCitRn#nAE!z^i(`k87ZZn~Pr$L*jKpm?InveF6?WwpWII1|OCWQH__bdQ$9mD07GT6r`*^;tl$Fly;CGHll^u$Cuj1Q7&Df5}vQ1|?6f7FH3jUj0E;XawlA?&8l(23SAZMQ6rk{jX*{6TKz?L=d5K$)Qrap}1Yrufo6Y(q@z9^6p)XnZdYiC|5JBiZKAJ7>j4tNXhcShbbLo1&4UJ(S|=8mc-*C!4?If!yKotz)i8FV*`i4W|gF}^hoe8~N-{D$OZ0@VwTlVApb52z*BezFwJ;k6a}Vd_H2r-8Fv)5FJO({D^`mtO~RdnBYy3`S1gD;f!gTl6FuvcM!8hbJkTUoC-tcq)>kzPppgL*j!_Dm2CR_TlnHD#z)#9Xi`Fo#SFdl@?%_tD5ZXiO6+hzLwqai;|1{sVhW(kiEaSDgKSQPUIE!UBLGCjIIn_DQ`t`DJyTHH_^=^v;HL%5LLYQ;Dzsl;+Gqh&D6QcD+rdjo54b_6<8N~KgR}866ny;0&u`ZRv)p=uvF9nN*H5c?l}k$ctr52O5?ZQj7Lxg6u8L}nByhzfB`MA8XPF>1**f3cgJ_As$zn(+Ke)qR}3-QFXsyywy!J-HJ*4aho@<lVW>qb3z6#@K93xxfpShN!K!jk@j1Y!n7P@qE*zkBg_f&2(-=}dtxpnSdj7V4XB}Ceo*Hzl+|XM7Nm_0|Ov_u&jla}KBzaao9We?FMFb|`0DZv8$8426uC6}M7Jk}vb78Kb_7tN31*d5LB1pC$Ikb`Hu)r=h3ecJwN%p~-V$e!DI}r!QRqt96;sjSmzA92+%9os)r};2#0{Kr5%;IS{NJIIgFpElifjGzr{LH$NDP;BF|Kf|8OR$pkf+Cy`BAQBE6rA}Sfd!>z^NX6yW~NJs;cj#AZ+acYu7C=(;U2R2l&A^0s=+h{b1Fg`abA(o;h566wkk(5Eo|zL#|gm4Ke|Eerb|j}K(?GKA~h=Kp+;>x$qs4?uo$7vC%@^p0}WQbz5|OCrBt;%)L-QMzZ>vqiPx6qq+g35u*KI0eo!JEmW!^2n1!*xIX}0zbo*958Wp;&$%UeHU}QM4H{u|w7LtS?RJLwOplu+u&}S^96&W(6p{84Wj=k*`UX_|t>sunimtrs=oRYj_j3AjoUV{xlMFjQE(*dn<`G)94oJCW0njFL>g_Zscd-Ck`KS69Fg`}W`=4@7BTf)2}<wSPpBnU3zO6>f>-LZ6qriiLb99(!6KKxy%*_5%b%dZ05=gJ#G>$ETDZim9Pz&}K&F`sM*5b3I=&gU^Ez`9DQ*5N%SpS683w5?2vL@Li-V5!Q0aDZzlKM0)*VUh4XuEReR%ZoK6Ves-GqF8&_6QZ^#9ec&;c7Ce$Npj2pLbGVKdA;NQdRg*li#6JFKW)Cq=a2Okef1Rd9m4w3V_7)(r2>LkJ6bQ)viA&pVBGOMlJSkpZm0r>|9igvOdhYBlbmiqzE750avziGcf;K2EGcie?~<iq)jTziPO)@C!9XEfOd4>E#@h@Cj&x^C9mlEAabZ0n_PqMG7Qx$khL~tKTSTQoI^PTwbja%r*PuQ-5hh^Y_c>$;qL8iy;5Sa+mJ!cw%t!dQrM}&OEfo;Yli9{1f;eL9_0`hY=ALXgn$bSbU$kH+){Kspr^+Y+d`~hNgFtlNSc}=*#ZVE$A$25Xg1_|XB~!-Ly^BfvW%d*{^_1zeb-qUbj>o#WY(4jZRgCpedJh0vhi~&%IC`8%^>m;obPvkV7dIQ1>w6+NAxuK=*+i7i&VG4Fjq_MBiQTPxz8pp(-D_UmA)a^%iYuk+%hXEQ)H;RdeSND-A;#2gJV_XB2EabOzp>mcQ(F=_QAs`2gQy#CuO+S}G1awPkRJO8Ys+->Xc@DnA|xNor@(Syq&3K2QOr^j+nO~3qwV$cAc37hov&QMUvVbNoKP-ndFLK)bC@rzu)|U_W($w8AMl^fJ(Zjj1S&uAH##6oHEjS4M3e+XLVyS$O>anjysbs=$K==TTg<J<UW?~>rg$Pz?vT7&+1<S}rMIL_^{429076(Wc>`Gkgagr0>)4FYEn)!9;BRWeq%uYZ8*Qwcg#~YraMpy#V~8j)R4VP19)H>iBawEjkJ8P-y8{ObB*^!0S>LqLq3pMkcD2+!!uLq~CxjKY3T3TRLY9@bq)_sUB&_7;Z^}mkI`9%pFHkt8(;26g(;4+iJ=z>9NnG^5rgGu;j<88|{MMCc!i0$l3*SY`l3EGn{AP*fusZ+$@A+6X`@Svo#yk!i(;0C_+(tKPTxg8irtib;g})e#lyQ(2VjPFcmrubqyaxMrRvRJZ;@<1l;3G${9$=Q!wKp5fWa8vWEvQ08%uzRL%Flm>!?iN4uU6{Z4>tUSEWSmq8J*q9a?vC0=5K$VXm~iz#n#csuXGw#j((U$$FT*QLn|rf!yd(=SeQS&i!dIs<)I9&$K9P=q1%UthXu@IC}#H02s>iBItFu);PI_ZpwHk`f?b8L|MF?%p;v}eLE#swbl&7#;Of4)4|JpzAZTEV#j>Jr5)zfmF}d&F(w(RLo|8AdsojxSOuWkbT4JGq{q2${??&Q~dd8RU-{d0UE}6{;LK@Yl%WsVYuX||>LVH3Jzy$ac(3*9E^E7Z5&%>nwxe@`LaHZ?g-Splgq!0QeNv6Y!P?V{q4W1ga+PavASAXwLK*5o<ZH`~eg(~W{W35cuX(e?ceEcV^3o_jbA7MrkEJIar=n3#8-u>`>R5+MmIH*Ll<2byg3BEId*iasL1HsW3qHlf9mrJue6pK+2Q$$+ArD!LCMQ$f_<e{ylDg|&amudJFi3EPeaV+k87R{+<(G)MV)EsS*U{^Aknk7q{p!L9Y9E1ja0D*|NB7no2dk0t%N;pOb>6wUN%$ZDPx|l9jQ&6-|v~?$@1>tH%{3L0}^V5TY0dZMUG^E_v;$hL&|5B0y<x0Ph8Zd5>NG`wFlBI!p6QVS~NAbm2U&o1@2!ekv6iF)3^oKUdpHkAN4uXTz?g9-Se$}CSqYGKQ8fODm-i){)|6<x=YZ*Q&B*2$fV&WZg%RW2bqZ=VOm2~enPgC=Qo3FF(Wl;5qF(`(>4g~1SUC~bSv}pu~%ROBRryE07sX$Dsqz=Za#mq}#W11Wu2o4X06hW0o(8FJY2SIDvt9H$ruBK{+RP9tKrU%NDe>-l6!%R%80m^{`7{CM?QdQOGHZD(o83pA$4Lj?7WR(kvT9pNQT9=Axn%t2G7i3@oI~9%7eZOk(@0xpWRaNbf*R*RY{5*Ql?WiinqssCI-wwgM6$A))(-nGwgo^|&?>Q8Atv}2}+?ph#?xkDxyjM!<poZYk6aYX;M#f=+gI?Exf&w$ZRd{HM2!_&41E@7xSWuKiVe~t<o%O{CzhRuzIqmPZ?i|?z{({F?-QPzRqDTCzcFrC~`4I;A63R%QTVXo#{t@d=CH01XXy4n8|J2vVGDZh2b;sg??iyROYm2R4Iyontwz_v~<D=XsbZ-v{e93dLL)RpWb;o9m)6Mtr-)-y0!O<c7C~J&SQt*{K<E3<RN=NB)HFGf^D(`)Q7XZP50}%%3_HN*s@lq^XZ^yj@tQij!5{NWR_i;KOAOQs`$CWgGe}qkKjbKv$ZKcynq&qlK)(O4_#@*rI;7XnY14B&k2H5acfkxnr6vn8qAQu=S?<KUcI)yLF`sQ=TAC_E`q=2bR?>@%r(>@0+eDZ5`J|%rFqEh1kez0)x)7@4&-@;j+A6x<^+~m?Cd;WXavwn>bdVg#Pr|o$uIG>dMK;Si>QT`jC0EUIf0SYKoU>(xwPVLhwAFx*V)n}7YS}LPU1%`wt;X9wMBYn9Z|5_(??9$a(y{X66GD<n2Tg*yJnb}G-Z|H<`S_vaDB4MPmHcNbj@<H$BSEY<EC#_*??Be2C+w+1Sj1Ixv%MM5=+x}!L+jgw|P&ULzWu5aMzKqYh%IM^@lEDui7(6<5ZHvWN+UKJAB8#>^=~A$0D;<=k3EQWOW?*0nGuAU71V#w7w87_lyP!Z7p!_Q_r^`q}?Km0x$qz!m%c=I%dNf#lcb}hPPEFE%s-1f74?URrX=+;Md>di(MrCCkol&jPLf9;=(t5M>=Zzs#Yo|+T+BT(y#q*KX_?3D~_sGy-EsXNvGr;+z1xslAk&s{!)&$$o;BDW^wiUK$9oEOPpu>KdCh4iqnSE{_jEv)d!^z&gIORFn$^>d5bWkGtqdsjztxxmfGl^H@Q~Bra+<Hg%h=&mni3A#PSpB8*Ci2!Q&;*#^5q|ZthqZ`ED~wWpj87|UNZ&&bEFX*aszVr#F5;e1bd%$0V(YmXR!y~ao2to#nV8vP6EaLclSymLl|6~xCc{lAshgti#GxpPYF#~O9;SPEGij;^3zJ~ivMD-v5gej>Dft~nd)3qMU5zj9-YVkJTrda?hnpFqRn{{jBA#~{#%jiBejSRUC`Y6F9g-Yy514McNk$LK?f3{~qF>+z=|OTf^)d{5$Yh{v8QHqVu$&ZnXdE46I;#=V6>__O$VcR)i&y=?G1vG!$a+ySLOk7yZinmX!6KX!daEvKs8^aQLg+z0+@3nk_nW-;p1iI?6$VBIdM<Ig?pAD?#n^k=9u16^z-BzP%S27BP7{T49`ANKyDoJRGk4!nsFH{t+~X0^@o?xDUxZr1?ikzWO!}|uv~(bVHx{36XgQ7(U8K$~=F?I6Zg!M7I14z}xfLC>A;`s$5EEv^S_W_MN@0Vw55LXXZO{-*C{S+-I$D0zs5BYQZxo+tP*wwc;5;%FiJeGSBQ#lGb43{x+xpS>Ec6maaJaE$0PpT{Gxu}*&@JAF2#$za;m+#Q<VS`;@DjwAGz``G!vS%s&4ntYY8S%MXgFFy!(#IZu{2w{0wGnu_ot$oh_CdFjD9-ShJ(Tf*8!(9ooUUUS0jtOHZD>=_!qM?x5`{vwZ>9#C-fL=q_Jp=epU5o7Sl9@9~cnEO%NWAfl;|P0E~<jfCRyz!YphFdz3n~exFMTJv<*22?k|bpBtBr%j0({6BwEGVD{%$dy#9C+t{Qjla{#=2Cs{&kRZUSs;Y*X2TtrY&ri%Xk5A8=oUhtf6+dIww0{PBg3JRO15W)@^Xd@GouK;LU=T)Vss^8?LAY)N%w#ffqhZzXve(`Qv=}$H3&iq3^qmmaOk!~r2%FoOia}H|EO~y`!|<6F$|pj(97^HqU|h=e+awqi3X0bhkBSxm!(f)=`%;mSTC!-Ghp$FsqtQ(vt#gRP;hnq7(D}CpRTn*2!&bW(igs^B#sQL}GOe*x1%T-XGktRt|0x*jT_=!=*0hReQt_x5K8}L5Y2&XE9PX7Ul#6@!-nVZ5(hZ-sH%G&VGmf?~2lpa4RQLen0TNZHrdpw$3e}ofns|~HduNjPt<gA=RtD!Lersk7h9EEKoN^oxZU@y=SNA|`MGkSh?D1p<TpUHWAp3X^(wi?XD3&%LHXaHP-R)>-Y;05&<E9CKVpoIOVA7pb*7$s_+VlJMy&b>q#euw-B@{u9^DrX7S??9as;Z(GYrfi#zV4&K`*`!#-4b<nHPt=R`4ipqfBmQV^Jrt1_d$<s%}sqexgKBiMe9ey_x^SH`C03ntr<Vh;mb1{{d<X8R8cfdebzo@trw?9R8y0hT<6{DEg*5Y?GTcrTh8Rh34(JUZ=od$HqK8A3kxaZJ#{u5*P^9s@t%DUw%bm|bkKVfNYbO7F_}n*NYSAThut~Th^LE|<2;oRi}AY6Fy8JYcGr?rq14mY=zNO4sX8{Ex+Bdx1cW1>_p@3bbV!UJiLLc}<-N%!{zGvi)n!psRRq&?#B({q_`GM!A&SCG_+d|^sg9ipT05;lYljbd(*V-`Bxk}$-;&bx#efF4!M(IQ1=4!&R_|(9V#b$kw2e70E-vbGaq*0L+M`cfm-PZfUvA6PljTmYUvDfeJ)UbX)6l&;&)mo>Dk2JmD=HCD#RL=^g|fI5?{_`ZFXLEiaP($Eqj5~rX3`>%q^h;1%{8t2u1@nKZZk#=G;6|8O!35G{19(!OjtN9mfK<3SRNLO#rXwYHdJ>-QOqsE!T!9l<c8k#*>I%}T0EGF*sKXyvZk%)n>0+LDCd1aW!&|g)^I!ovYtpAGj<d=XbqO`9K@}zqtRER9j+>fbu|~s1*4sJp07=f_qO8_$FzOU5H=Qz^9~MrJ?lCIoimLkbglUTr!!K;n|`SXhrb`p(4$j5K8HSXUUewH=Mb`ULGI2$SBlo_NB_~a$Y~WiF**wI&j-D??*HnZIZGMM>kv>SjqKw=ZlH1P(7!<s=klWuKlq@B+j^+i>GMGuy`1i%pY$Zd()8PUrem{0(rII6+0Pxb)nbJ_t*eK*u%-^jVY~W?)gL;9S!Smbos2QE@2uNBp6U}FoHh1C3bCvZHwxQg5Cv1?>ZCtk?cqKXOn%-DsbfBq$#tgl_lV)TbuD)%+oH2cA?PbY23?q^WS0xk@F9Lw4~xSK!t0_@oXM{Ur90{RjUGKH4~jQzT>7nhWz3Ky_8v*=UD%_d4$30~QdI2_#Zs7<enw;*DS?9Lxvh+h=YH3SqbHp?<F1>i1bFE=+khUUFaRJRl8NNucsLx513i;IlwnBIN)QFe@lrf4MRW|ySYr?ZLjVFm0tkQre%^Z&SaL263E_O~<2MW?rZKnNn*@rJd!~*jVVZM>oE1&lWCP5ki1X&1b1a;WK9uF<QhFF1@fPRYT>_^q^+NxsW+;W+Iey|cc7({_gFi6sose^kN?MVWDbu0j+5k%TNF@rfVJ&@<#_D_Js41DM%$isY%}HnU7%&OCt(^^4!s3v5Zj1~nb1+_3uEUbEA$l?`B}KEQ^>}Suw;u)l<m2<@dU#^Xyqx5|5cf&e4<RO5WT&*xuhXevymu3R8#jZM>*&2U2U0_TMQ8^+uHNqFpV3IfL_#xDN9y$p256b=O;PNnHHCA~3RXls4Nm(#Esno$zY55}w!PkmWBx_UiGuJc7aGB(Qip!y$2lfKPSON+IlXVZlvUZjB3hGj12SRKrT(VXH7t)d?18x}uV^w7)}L0RNXhPTSi(K^TIvUS&3tezY1LX;$;>piIB6dsdWeN)uBJi?>vPI|6vGFh7M;MN#jX@0oRo0pb`c34Qd_Wl$8F1?Zx8p`YnKuo^#EJiBNTAYU$}+VY}tk?;<k8p(~MR?*5`?}SQvYxOm+h;!X6hv@-msZq1bs)wLa#%`+uD#JOy=a6IBMh`6tcGU@|5K%3u~DgdFpSLaRF<TR_jUfg|<>0AVc^Kc2tPl!D}22<-?VyAc;i=!xEW!A3O%fJ4ZMc=>iud;%Pt$x1tHaw@5ug`>X>jRQZS<E=#;!NLSJ=@qp^T#uQ(m)R;|ln0F?1r|A-C#=ruiXO|3PF|osRJ4LDpsW5Wzm0bWk``MY^(>9X9jez26OA&cD%6e|HcdQJvy{BtR^??P=CDv3+Q4j!ufz2zJeBUt5fqr#q#pbNXC<HDDY#p=a3LP{S1<sJzUK<typyUU1mH*UMZv_s0Q!a&4qSrD$tihX0pduO%8EFYd{sADm7ZuoJP}9Ci~H0sLo4ISX2D$R=_Jv{tgFvGlt!KZBOe7GSeLwOtpasUzeEelotXCNz@Vd0NEn6xsONF+7=v=yUg3SAaNd)JoCL{xA~i4*gvtRlRQ=yZ0Dt3P9@6oBj)s&e;h&6(r@C$ru~o&hcbUQfRBYRU!0OnZ`1k<#9ipKUB2f{=ubt^Q2=>M<xE%<?CL&K3j3N;$iWC1YCQdxB8-TmP;}S7_qkA`g{7}J;@?qU-)1h)#sd;dP2HfMkYJqCT%9Z(zTM{7yB6u4*g(z&nGa*IRzZ5pU<<O<rhxL|YH#=_)B2dnfDdkFGE(#9l5Xp0PW5Hg8taNL}z9drV_+JoIxmPXmfAUrhU$zaSi7@m#C-;~W;vU*)EW<ZONr4b%8;Ho_g4FIX;QJHEx#9#k-vc5li_GwNwr{y?=eq|~@MvS&c#?r}kGV)h;{h@~3J3|<Flsn7(5zjZt41+|B3BkAnKG!gsFZxVNx@;I*S_BhMCob(34z=7ql})GE%l}OFtr_eFv^lC<6<)uA-WdA7We`G3L@4oQ8ZO^w;}wGb%f{-)P{oMZiH921zZBc>*7)#iXfd>kU>E6ejQ857KZ6`+YpY=^%1N}w#K*GTMdAKa`qS0ahadYdgXX7#?cc6h;nrAkllC%OgF{IN(miO=Q^-pF10*{5e6iI;GkxmA}^Tl5$UiAo88uv;8qmHp{ygYn;)B%sart0e9G!yoU#$4Tv4+H`_F~>39tN{C8syMK>nQW6r{%Mkxa-nLzyX@SW$u^cqRH3%{@kcPokqkYTPtk`{1b*JP&mbLf}A<Z>Cx`v$+YeewLSO^8gko(6M2wPtNbdTYK$v&$1h7K>R~35SVryEo>*s$Q-$UzwK)teph~%6l_`}!Uv}9USpFb#SYv9p}iO;EoR}qd%e;zEEx^1MVVaj*ucLyUw#r&favo4k_Q$uJ($Zp)`<ty2_#<c#I@-&Izi&x17834>s(U&w1WpCcd=c7xHDMd|F^s8k5>m4zWfzrUabpgF&>DEyt7S@iwleogi9itcj>qcRYx`4eX(fZWO-BA7GHXpNZS9+b&<z;qj3-(BGVGO`a=L^&rA-bfZzb31{?1V9Y-XMxg3~ionSSazs+~YXV&iLg&-7?mkvAl+bb6!cz=`<!{RFXXV(5%RopKaefOZ6bR$E<B)o}ejC)k@oHvk4X^Wn%_pujnYs0IH{+|FBmKD#`J6*4E(ScfOM_2}-gEIm7?ef2%Xwa^j9yLyE8owxTEGwuD9F=D905pnH0=&2ylRNmK&ULRGRCh_+0I1;06OnF?Nioxp0UM0Foc<7_6vKadfRwX0s?wU_Zh{(SR)zMs9)q^-+75!0sV>M^HULjoP0zdSo*+$N>ht-JhENp=i^%c|U@sP{Q{OzVaf#o%sv~mj`Vi>}5--x!v6Dh}VXtaGcf%92%LS0w;Rd`IciI!1sUagcb@AxJbZ3NZ1d94W49F|D$#$hHC*ibCJrzkGs7<jc!&rRlK^2ojY57ye(qv+|(VuZS#zj>lijAvLu$(gLyIG`fV`6)|Jyk#59_pZD%m!XFhZB6Rb>UOY`#FVVx#&g<PHLf{<Sb9sB9!hPhx2e?IC8n(C}_@>-b<z@I!OPvC*v7FL|5nKZ}dyY*@^d?YbWKPJh8n$Mk8KUerl<;Ua=UX(4lS~>RF4RU7!$4=-MBKsFCapHs*JrJ$%M85KdZv#+7zio<M(Nwo_!BMKG)h`wV%$v-<)6=wK|Z9OBfV#3|v23-@`cr)Owv5i0Wq@$>d1;IOep9>PxRze60T`)Z-cuS3&R=fxc+-Nkq3Yxpi`MS~a$TMWr4y)<%>$3f9l(ca0tgQBfMzqj$$r%!q|P;xZ4p9l{jyO_BQsGs0jcUlZ0fqkwtX~4XR%o!62!?!OO+!Yh+DJdy)(k+J#g)c(Ap-LAMk-Nl$I<3r-t1>tIR3(`6YV#utmz_wxzdGB^u8C-xTgpQ|&3ulQXH^6{1*`6Z-y|3LdJMkePGL`hx=#<w7gz@kU9x6~&HYu~YnL*PGoE+-{Pm}HAZ>zB90Z=<=o=)MV;BaIK^<s5$hK#%kZ)RW@gbC@qvJa{i~EEs-sBxW_sHcfQ6C74g(wsRO}9KuVbiYz{&WKm7*hV#*r^<<!9XuWH^-Ut#GUa*?fC?|&1eXWDW*+#2lID*py-gjCT@Y~ikOuL$!jJ;V!h)729;gYmG?j$PS2PRRQF|ys(lsEi#`$+FHZhqI#mDzOU#@bcUtfPf=Yal`%x)&CWLCD5fCs^;d{w-w+|>QhtDM~NKbex$-Ns=hqbVR;dm_YMZmzDD>p?u#sW87pl&>jFDgeB=&#!84(BC{F-2I(f_%wp&WRaLEd7-zrYj~)hv<G-=pd`n9w16!_wlN+58X!Y(q;2?IZ=8q=mHL~BT9iLY+P+A9|fgf<%_yJ5)Qksv*pNN4bwEa6BkQt+^^R*8|~QbenvPZw?prQp9<!G8uJ^xol&w@WJ?B+{1O^sz?|xF$rEe<|IHmJN-jVWS3BR8yp$7lG#SmHV^q2Kf!3dg<44-$$ptfq;}*>sG5Cq9cdojy;R&OZ5`D}^+$w_`NMxl904q^>kWh}$`A3uWOm5(GI|iQplw~wAp#^bIvL7OV1F`;C*tq!o^aj)DiK3YmMj5B(!}B3R`Rr8yKOECTkxp+EE1!KQ^UHNmHdRb@5`qz`2z^T0Q+(Uz7eNYV1YHKJjsMr@&;W(6auh-9e(=PGfnizu@I#b_F6XPAU3i;1669=z;uH#l#HIj`6y$Q?(XeqU)+<gAS+W;+-r{9=KENQq=xYT3#*!n5Ww!bf5~OsYq{c+<O&U~LWOS#Xs)*Yy`^0c=d`Ne@*7IrZ_MNI++&p=B_}>P#!V|>sD*rh`m&wh4%`t#G*-fjm6L$peP~ex!u*Ia}syP?bomiBoCR~iVt{+_c=?m!B#eP9o;}HX$xsKJu!DkdJpALu~e=)_>1PZN7vmgt@o*ot#@80FMna#J2-f&YP5TJr1+x&t-TDYw@S_2{9E?NTN#tXE|AGv=ho>sL@OqOa9Zi}~|zf)!*8D9E^Cn#7n0u=)*o^I`+(md-l&E2HnLho&Fm~57hdtx8A9A!Ov&bP3Jkg(wF4fQQF1D|kyC4g@^2=HRVHE}EMP=wAQak?ycR>S)(eHz@XfZ<3>S)|9Qt0{~};)T(ZH-1_~gGXqMu@6kPO`_4t^-*+Kq@xwAmHOiwK!Xw{%BLA}jACy6lx8m&&gu->txHXu5qL+L*MjyEnYO&puP9uXhpF|lJ_#>D4o~WMBeyja`MLdE#Ok!>4F~Fm*1HWE9fNq}F8n<gx%e(Z3ZBO%x`ehe>*BCHPZ&>oZt-MVBzIax!m}}3g0odA&b@Kld{FutYZ%{mWLBDW0ut*P{1_Q`22bKpI)jrOnXs;X>qN^G&y4h+!L-gfb;R*&Wcp6D+*-kZ$a3{PX?B-cdXcsB+hlgt%N(o-t-|Q{rYJ9w(?%P}EUx-R?H=d!$y*m=yZi}Mxl1C&ED{H?OJ6n<W3alyBWrEGHXu0wOYayFmOHBGk`sD7`GOV7@e*8tKCRZ30l6<Modsi13F8GHL@}6fgzaiPd5#*^Tef()v+`zaTd3t={9D(9rw*>V2R~$Vvw~*{24(+7sBBi!gRAong1UcXt@rH`WY8UK{@7``MW@GLPU-=kLfJk-CwE?}L6|yi?SZTpgg1+c8SYiDD2PKHQV~h2&P&nQ`h=hAfO_%?*Lpm%`j0VtBapdBeYal>4D=u20WG+hek#co?)Zpc_CGnTCw7qwi&HSmX1!SFPKyRw!Dn71sn!ueKqy$68?IB6Fsf%b@FUG_A!b{ZkerB;DU(P@!%K;5ub}uZ;PFXZ)@g+uK&9_3ML-DPt2bO}H7zjuTeYGw3sO^$Uqv-*RFW~)s>q8W0cgI2TDf{MKTSCKKYCU!D{<1W2+(THvw4^+**qQGNKu4pA7{XHxy$f_IM@Osii+uuAv7TcRzeBv<DD2K>~Dk~9RTqNH;ikaH-uRiX8v0iz_W*p_6Iy>?~vb57i_A9dMdJN2%RM6BbKd9;6pOkFdt+~`py9%6V*1+UM`0%**v+=YXA)2h+Q=T_Pb2gQHO8fb@ivgYu1sXQfuHDo3hZ6bxA_$E!s?q28SBu3Nc5FLDNMm*O%S*lDM^@cmU!^Wh#cfR80S$a@&cZ^;ncG4GeiMhzwvEl|D_`jIQQ!L=!XtffqHb?1?z!2CBSjum@;*&4UY^YkQ5E7-}8puJLW5Ck)k~QEYLW6RY!89eIO`W$%lDdRabJCAm!lBcV-znWx|vIpouC(6btsY`?XwS+OEH_7MT*KXMRw@N&}@526=M1~+YM#8)g3kg?wPu>92z;q#DVQ)n^ip>CsUPut~NiWq{TwMf$pTAVkDlZLlxe{i6(Tda^=vZ+g-25->`HrC1?g`#OUa@h^?5crr-(S>QVzMLD72Uzq7bnD#`ZAIQ}WIz*XY{eztWgPU_K~V=1LNB4VAw$`Ks%e6C=Dv;9-^7gp+H{>lwSC9IzRTczlNWmA(-t@+YyjzE5cgHCKmnS;vtod|JrZk4nM5p;Be7;}%cu|XNqX|xYA2SZ+ucnaGTK|rp8k10fkdS07RO98+@d&%eWYOR>Q0(l<YgP@MoEs*qv6Uqq$m+88lUuLcrF;lwoenep-f^Sc+HP=#sRtj%Zaa?(3A^<bz5TElskAt@+ZF$;ZzAut_fR)0}wRw=$mDZ)Xb(wBya)4CivRQ^5xqQJ{L<ZKvabfv1A`sLx$LiOaMQIG@|(E<loCIc`oiF&E{L4z!xX!ke#9*NR*ZG66*)qO1%IXU8pM7Q;O1IZdyF81P<V7Ez{1elK>gQS&LF*r+wbeB4Yn+9!QaaruL1#f%X5C$;yf2uCr1YK}}y;gsYuS8&zPFbQcgHXz3S7-y6of7gIE8-qU`EdnZ#f=LGm0F!Lh?6M&vG8X@=va+rso8~sS+4fjb99?F*P%N+PID;JQzgjGQ#d7U<$Rv*y^9ITYNDW#}jq1vk&v2DN=l;>#*T93}@S1kAq(pnaAb;?@Sn%e+<#rlVhG0ySLIi<QZc;uvL8%_|^pOX(dw6wdHho&*&EwFZtTUhOG`Ll423#m?}NT}Q|R68MV4jVUc%JC)Fvd6N%VT`Bo9Dx|m?EZxBcUm9?6~SrQ1OwTjZ^A(-=IXH%2e|k_sa`CjhWqKKBy637k7Jo(k>aJE!i4(bN+dlgJ=EXg4Fahti5b}bnV51+PbR~X@jo^3Sz7{{rZWqL|DV|I{@A52<6fZnZWxI>i1fVgseqTa0Dq#ka|g1c7N}=5J@mQgFMdxMdX~TvDWlKc8yb(@nwN^xC_Hx~GbfrgqtrRcz%A711~6cW*?|)Ph;{dl<>Pk&^x22>lZ~s)cO>=iD6sfUkp@+@t^q};@3UZh`?2UCa!&Qv86zI&(y<0?vSz$i?x<l!LC)Vvbs<=EN3`DHh$k$nC&mF{6}dRv#OD1_8f)!!7|45$B+$x$Bu-r}v?R7DMSZ`b*iS%EDG;5^FZs+N(Y$w<XjOUd%DfwEOQ}3*{qC&}_(Kgo;hw~~u#hc4G}I!kTzVTx8Y{<+Tj$fsioFIAuRTi^6D32Lg-L{)Al9S7;46DZhOZ_reuKk&h1#z~-6eNXkz<jR6?n$z1}G{kMKh-<>o1!eYa8U(7!OXLkX<>dK3is32&!FoP`B6qv`OXkV~g#B7WZk7nPnF0{kwCD`Lei<D*Qg05yh$Io=$uqDb7BC=%D7;zxQ2|ft&8Ts{=|aH|SQ1Bp=0c?=D@&_!W-NUebXs6t{pto-Bv?Q;hGFy|GVym`9nkoQ`<ZK4^{cuwn25D53;#a^x@+Z<EWB>P}xF7#BImk&7)9;*-z4fNXGHeuXdRR7(mqHo_wdcZ83&CDWQ++q$c7Cgnkke&X0>=^?pydyR=^ks$p!Gov8PGS613z557Lk6MX!=Z)Ucq263D2BbhnhnI7+SLsOk$Yg=-GR2caD$Wm({~Dj5h%e*s_WPdKsW);uLqSCPDvYXNU)Xl?sG9`URx{0|a$w1O3BUJ)+BaigK1)0QI=Gj!#s@2)AH9!)i}JRZZOU2q<mZt-;s-v%@M-Ukokrs}K>$>6k42kd$RoCbe=K2=R!XrA^<#Me%(8wspapm1KVVY)9m;r*;<8Yu(6Y^N*6W?hz(o&nUX&6eY?rmC@jV2Gv<4Wm1;bSd&9)hMbE*S$`o{?=f9Tsz%-yJoOkD2;Yy9UQbbN0!YeDB9d1&ocm&%PI<-mL{&mb^OW8jk0wuqzt#U$mD)Su!u!FD$2i`-()nlTrs_BNLpVChe^clR!boxPlmF1$+`oT*C5747OI&_%D{e1{4qUfno^Qo<wi4g1rHn8Er(9T5m+6l56mHfp-iBaIRxkuT8s@oHfdFPwh2l@8LYVXA<E<&=lCBGF@`Ev3)~+C-iTtZGIaoe9|dENCtxn({e{ikj0RvLAW|qOQw<URh3KGH^&V;LgwLh~ehv&hv=0g2kU@F`=o+60W_mNK8Ut(E0uhKp2#~fWc9(4&)T+IZ+R>(#c4T22n0XdM%QF@QR*NlMA7Pb!dHeBBKp~GfnFx3C(*JCep`7(%%RB=>x||upkhz1xG1x;@IwP`H<>0&OhC!2mHR(0k={)^@_PF>9S@at8;T9C8U??Ur{7xv$aJdl+ahI-Yt{VE0&Z$Gc4`0%p&!F9E|fQZZB72c#nuv9j><T{Q}mN_a;n>--Xi`mDQ_aYG>|rn_S{s<e3Vm5#_xt5--D7KL;t)Vr}D0q8n~hMHng0-xMoowv3(iXKpC1o*NG7jDq?|xJ+nRzkDJPi-^w<w;5*&m4W^Yx+=rehFWoRAE-jQwbG8}Tx+&_tFhyLXsOIh7_pUK8WuW~%fdqkX1G=|pKo$Ia1Pam+fxArPF5x5u>Ng>FKMhd(yhc1ka`iLNpB};FB;PgeO+tN@%`Ao_<;+NQvuznlSrZ+zMSKK-a!})%bm-`6UIiISYI$r!<XGqD~mOmnOOkOGESl^pzq*Kw-RLj0!d<YB~&|;o{F9ez<yl(Le$N}$jlJa8T&*<;%ZXw*p4=DK$!h#XS0`YJ#&VH38sPs;|zu*R?~r{?qZSGb}EZOZ+c)oas!rgCm)eI#dS293%32^M346J#X`7;SBC$5OEy+BxfAXPnV>7JiZ-WlZ2G(<Ux~-eU^Clw`2GrLMWYRj8?teKM22?cvNi#O9}7~eQHjdQ+G-PQnW6DUsor^z9(ToX_>hRotH{wtSiDpZ$R?#ICfBEauU`Y9z9&%CZ2sh3>;xx1fSq_S2+2n@rQ4*#lEN%l428&18=}IYJWi*G)<XNYC7Q3lR0qvOzJZrBXpnFc?Chx^9Mz9h=6_D-!e3mr05K8u38oG|bz)_%KD(FgEyB-}mwJ)XmNPCJ`~DhEidw@>Mv8hpz)cne2oramE9D(AMXZ3BE)0Fy4~4vf*dK!v)f!=yL1dAN5Mel|yYosvX3dM12`7FMCk^3U0LEsVt$3x>W2!JYH_`1x&LaX?O6JxC1KRN+8$9Q7x*_oqzc)zC467U-*^9ljA(hIrvspVBa=l?bSV`iXQJw&WSJ)9q-=Pgmx8A|hUfddKHNARqvs!<4TI<@g7Vy3Bn~`6f2j@exxzF~U+1$)5HLt@V`e}Ma3f~jZ=-4I-yL6mv=ebTy4q2C4V<8p58E!I2DQv6)fwvB>={9K{vlO_2*)U@;m(geI#j)0fn38m5X1RewCy}7Q#|c@Dgo~&uxFJ7ffI0)%QWOgT!?HS|e^Z|i3!1D7$YDMw9g)%7cYeusihT{Of^}drf8xLborCc(>CoVEy-?Tte(MpV{?Fq?aEIQ^*#n@E7}KF*-h_NtlBPMQt;STs5#<9+5)!lF5}KCcClR<GEwe{6`Ofl0d@N5{Xy2tP+p`2Jcu#0n@yLS`;OAn-5P(A*g<Q(p5ppT$PXw7Huwn<x3<>USUOB6zQr0_eU^#*aD?@d(;^p;s->_kE)SQ}e>KP6bj|JInF_LznLu>imWE&P-aH^RPsW%A>V7xyH)3j70q3Ty&2o~HYNy?7J+yB}2puh^)aDp-b8)6!nep-$9d7hHMQ9NuCQK#RG_yJ3HCpg86KnbM%K2mHn{lO24)>CCZ;bB*z)Qplh>#VqcdEFZZWWH66(EkWQV|-RHhV;iy<g$mH56oN()pk9MYSMa_buJkPYSD_J_Ev7$kdI|$fvK^oQK*$-cGGz(!IW)*_p+pO#lCNKlwZ>eX;<Lj|JG88+Bjh$iBq+v<zjIKxqYnZPf?O^(T$tNgM+l;$b&^^4-^nCi4Ua=6$zMeAnk7LEW*U+!#U`o@owfDs1}?w^y9JcFAd8W-kTJni5uNw#V&MO3Fn>302MuTAm32?`oW?@ui>Rsv`=iE)KO;!%FSRaiDfLQ`_Rmsfq`@7vR%vXwUDt^)<lXjHDhReGcrKi>uu{Jy~g@%0;tRLh38l?cxO(_VMvFyyF?dbhR5gN;AF2d@?(m_A#Chw4u0I1OC~oc(WZe$uqz9vcPsayUn+Iq%ZdetmOXIVt7JbO8D6oKKf=PDGfGdGy+G4%MR>P4AU;MdW(A=Xo9#(Z`cxHmG24pKM;umb5tNLHb-qc~wK93Jh7*GE!K`3q*wCC2{FLR`SoF(HzlH1#RWj$y)@7@416u3Q{+F~$MG7;3HN!z*tBU=NNQV9cG^?8Zhsy+9O=&+#{AH+ycA4ET14&9K30W%?p|m3B6DK^1`)95+>1Nej-K}wn8Rj~%s2Y@KopkJc406XrGddt%tuwh!J8yU<#yykX!Ot|kOvy&OcOGBJ8jd7P%92Kzq!MCM|22^G){+3-a`$R!Rm?Vf4|B;RJCjW@_AG4jv$Zq_Wn_Xp9D~ENRxmVQkpFL&{-`cxec7dIf$6wmgw|yh0gg{^eUb92l?D$u<d-z{)@V`zYmJe9R8F7q2_FPq6hs-iLZY^9W}M>`6=v`7O`KC|j0j>j+f|uPlF(bU_EHi9D$`PExE+^&i;ydaL`uoMY`@c-Bm%M8z12`}mC1^!9he6n4ivI&?pup_%u3f>3;!IGjbXwj^S#G5y}zC+cYLvo^}&vdS!!F1%O?h}k|4jA&hcxFvSEL^ZOfSK4t*X5U5o3S)B{RQX2dE5++ILv%i!<xD=^kwUrN*!#fFMC;L`HPYJQ|XBJ@Uwmc_h|2ne|PZxF5%91Z(-Mxz#b7kW)cn5}+*Ca^MTR7k?zR2>Z6pj$zMfsJF-sr-`PmJQ0Y8fhu)Ys)<!jHaU|lh8U1`Su;uClJmY_oIOpN5_pa_$v|mLPyOF(zZX${Qk|fuzl`<D2By&z{yD)>|9`{l4uQvCzH$Q)C5qR@Qq-NuOMvnM5L*n6?DY1M9s-b_?8the(C9Uz@O{Nsgot%`si@ZIwK}$=JfGf)iuAwvGA7Xo4%+!U*rT_=J3R~UKg%i^l@?z8=fhq9om0{h$!xNycr%ERL#1#UcxF+EL^U1HjJ?mHNEQWDNj;>ZekCG_(W98<(nUk3^)V0XzLda41H5fM#<+D6L7oSxO>=W1bFI2_IG8&NYz@U@jP5Y(6eg$I5-Sl2(R4hqy)5wDNGe~TrgqwPr~^4;SSlg9U!wRMYbAapEjQc<lwFj5CMfD{Q-TNy3MieHKVvYp{P-DA#4n!(LIsjrAT38&V}x|JVCd)HBA-l_)itGUj<K|5;a6XPSdg>fS-e#p}@A@xL<Zn2N)dDSBX4|fk-IIcM+Fp{Xf@OZlJTd$4I!06u0d?w+fwrg|&Xd(21!=Fr11D3Ma9#`^%h=jks7UBuBA<5#(u1Gfk_x1(o1Xs^M_VV^9C=NFL$k<1@Jw=)H1PQf|aIy5@d^7y`gl=!YO?^+I~NG>|QThx}Fb&4j9Q!XT~?@~VfT!fK`1))3UY#RhXh0zLe5;enA)+cnUF)$l2zKxtU+ZOcK;^&I>)LxQI7mS4kSR)hT5<gtt^P@iGsSSlhFy(yuW>qUpangjJfl-!+BdcDs=_)RGfScbc5P-2Nvx#hA9kG>yWNEiehY&TOFhmmg5IyMZ14uPCgp6f5MJjn2o29-YFi*tjPiwGmlLY+_II)H#!NhBg!`(*cr#jXZc;CYqb{Vuo>qjw8Kvc5$e<twvHP%xIOnt1Mr+TK&l8nFYc2~f_8^{N`Zd`shQ5j_^1x%^Z>_l7Enj{HABh|hz?uR>GH*X1)P#d<MBtJ~QjgEC&ADpE%M!r;`*14k6FRSpSICo6sMIa<RaC0UodAu8LW*n)a8GbhuBJc#ysnS=XD$LFZ=GKlr-p#)2ESGh?!U0&H*@?5V1XCy+N%85sgoK(bM;D>w}yTL5NjxJ^RQUp@j-$-3l!PaKJv?r}*#~Ze0(axYIlZ&FQk{dOy``G~0YY@yiW-EF9H_towH4=wT|I2jrnbtEyNf^?l>&@>xF6B>lqI1B%`+R7?c&MsE*y;Oo7Ry;^kA$jGqEoX%#j7YEvuE`^6`{8=ZTf&#fi0ij?GB#Y2R5((=KCG&6Zh_x@0~we*u;Q*16`$X*;Q9vnWT<bby3hNV=0#QWzdwJa_$EFa%eqqr+?%-gSAd6M<-Xw*FiMnI3zzgMI`D_JY_YMBS>sAq@=y;wjF=c0OCUuZE;+uwO39~n}-FV>S{@~*V6Uo;y03K*x1YqUZ={OjObn0;vv!9MP_<W@P`Ft^T8*pgt|y@`pYz=bU}-bSRHm!gpu?w7L$~O8x?}kJTuiRydy&;5ymONj8mc(3UxZ_sw5{Zyo<@b{KE+p-%0Q0&57)xy)bzt-hgd`FDW;RV;_3*VUK&2BLlTMM6H=)j*=u_DzkYRl@GU7+R92rl%0zjRx)E#5L2ggQV}m`nl`i%s;T`ACK^^&&OY9u+2r}carlY?ge~x&wHfBgFuIG$wgc2TjMXE@FsJ>YFubOadCoxl5&N80N@-#~w&Di{%R{hEz-C!>`vR1{L^|+wRbPTsD3D`;YMRo91=HIMzZd9z$UD)(Y$k+)jlXzr9@1F-s$tE)T<}%ZRryE7h;Z-EAJe6R$H|sL0=NAeikks6VvhiKq%Vk9g%$CCWSaR2X99b1){-W~+(}8C^q+{-4fUYTRGm=PlVA1|cEi7=6wB^DmqeDO1o0XT`7Y!caM))P{2-(A=Iq?*I0%ztSrVEvX`f=}fVyT7I|Y-(IT5PXG{3W-hu@}NkVVz75OqC7m|Cd>ToYYl?Iq?5Zj6+JXK?aj@fm5Eie{kY%0Wj#6>*Cyb%DWCguXsQvj~8i0k|nTG~od#)-KI_KYev4bNkazthJm%0XuP;cV4S33Qg$Uaz;^gy0;07-9o6<xkraJO8+%Kn-a+%qke(|Kzvpi9XE&`O8iQQ3C?ks;Gk{rB~ev^qoX?Q%n`SWekwTJn?QMiX`?;V6V^dQiO4k=7{BtKw-sXRP-Tfn`JA(%V9%eZG~&T=zQgv8<df$1lH6&#l;x0btrvwN&llM}8oSOTj(*@L?Di`S>4}&`Z>nLIRK9Kj-Q;n!>idargirWoQzGXE6t&=>NNTJ0A9)0fRvkp&>&ir=={itU8Y4q<w$v*-<l9%xpl=4lg8QVoY!mOoe=`*l1kt4{Ng|x@M?_oH5@gCmjj!AUo2(SKL-*7(LGgL=Ekln58F-+FFf{Rym{<3E1QZCkzQz0CKQJL|1wI9=!lyM+pOKzddl69#VGl;$76Yi9O11k{v8KG{5kK;8m^zC>gBW(|GyEd!O;#ACz)5Y;U#fx-psJ64{2wG^^&?bu011H}$$k!EP|r<=WD0|x1@N(_f%MYEgHw70`SMNjBFK-qM0<a^s_HP_@E_&#ZnhSM`YHgK)5^*b4sQEETZp1?-)}uiKPW#SJgjk#@KV^p1b&W$(-7-wo|-=-(g*e@C_&Lebz}`$D%2h<s^)aQ5n?8uBlgpS?xpzF8J;T(d~b>Om^{8c-xz%olJhELBJv<W169)ba(z&8ojV-#vlj@@Z9m=eaRId(4FIMJAWbYmQ5jJb4T25P2tGoNKQeptNQViMM3v<1igNBZK`g#;a-hjxY9zG-0aU|4j_7J|-FoF!f;Z!kv#r~KXv7qbSo3+_0jj0C6RwFXy^EN_Mr<|h5~N0pDRjuFAjt&*o>^#;FDHw)Rv6a#ghc+UodSWM-8Yv2$Ui{*2g$D#Qd<SdNmGgM_7yeQ{5EE_{1{HHpTPwyiGX>=6P;}1H7$crRCVEI1UV}DaGQh<`d+F;W26bt{FqB1Ed0eqpsed&m5vM?0@yU%u(J`6kC1Pq3qu?pi~8ZcRIb>Sm(K;Tsc>t{B=_neN||?f$?i+doPT#mLH*M2V{5YV{isy~jh8p5SwI7&btU_j{G&^jnCwE%Nwj5(A-A+ytvpQIRCX#FFb2T4t_xI@1?-*$Fg@pg$djjPW@kk_>l$-kAQ=K~1aj-IJmawrFFOau#!uwlqVw(R=lAlY5{}rx)2cniTrVu=YlKa>?2g7OJ0qeZy4u#8>7~H{U?8hZd=rqDo&fyne(fMgk+BR1jG{X`-W6}j2UBoko$wwF;lO<Q#$J~~Nu|OMP!_r#rbbDYC=;UJ0E4HJ`1oa>>Y$T=h3IMnA^6gP?I~u!qj_f?!o|RZl5Rl#CLrhK8fFI49cQwIxfzI5_>_v~6#fY$(T)M2xf$TGkyPHurHv@xG8?x3q-QbuQk<lx_tPmR=Do-s!t3luYeizhr$7_&GgZ|mC?$(Se(*dG2plrw?t!<zyAt%Axk|pfs67Epvu`N1^hil=-)kJ_sQYGrC?e<*ocxtwkaR}A&x!Q|?neg%8bAazeFTLPI8%y1RCiV&?YVP)AGnCd;8Zk|Xr*VNwA@Y#q0D7%Eu6FNtHto%g?5|lO>&}1|6Ka;H4?{j9_v(t$b3#iKcrB-JSZ+RL<39RKT3Ylkh4v}ef@gpb=l<ec|8T#zi|acNXv$B(9UwV{m`t%rP`f_To7jdY>xju&`Pf_Q>8RgAN<-UY<}hrjpDlAP-sTrd`ki1kg3Q@9^4QOnm0P>?jZ>;aPM2T^b(ajmbRf;d(Do8`G)67D}a}{KngS5Ms&Vl=`bulE<Mh21Bg4w=XtZIWT0Sfq9rPk+f&VO34+7+xLd4G7%0ot22y@u7L~h32`<1BO>A|zj~cwDAfN02vf12`BZ&CjL8zHK{tIlmFBl$izt(_qX(#9i!yB%@%ayu*w1(hlXAz+Cp0paQ5tp?md1o-zn9gfaS}Dib>;(M*qf?kR1}?ET<cq-=O7A-V)6iSO2r<ynh{D>W2V_)8*Qw+W<Otn@ryG}t#T-h@sG?4xOzT&;1NVzmLt4A%W`~ils(iZ_<TQgA%z<@kgRz-YB5LJn(sG(OiJH!oXQJX$G)^K`E`ETH{yjJ|qu;7YWmaKvP*3-Z>clDOhKMX21<wjgfV$3J9lj0Ia0yuSdZfKIY%(uY7kyNf6q@AkMUI$|x^aB7Akb^q7rdk^KYq;<%zxoT?q!J>wse=;pibK%;jor1qiU|25!{#ZTPM*aDdv_cMhKF=vWau_8JAm*_g*E<x(Zqf9KB2Jlpk7Y{wa_3CrDi`mRz(SRxpiNnQ;XGx@4Cpl7|&Ieug7>0%<gd8@FQs4Z_NIG^pwJKPD?RJqd+>b<>#Fg2l42t|Pa8+|Bii$YJo;Nb{)0O9hlv7=tK-jZuTz;}X`F_=BR7TyR0qoLmqoTE|YG{_+fIN$(d-V<5c(n6C9iUf_w`;crsw=9X?qhc1uX@{ik8jy>o=m2YVSgYyQzu&nu2>h4o2^KFr_kCJDOXZybr3$BkHTuyetj!r+djDN(p@1i>}&WOvdz;~dW2i(e8cO~9WkkfnP1jj=Rsy<4FA-SuMJFF%DMP-J}?PgW+4*zS1N@v^C-h9___@|>B1jo;0=pI8;icyn`v^+xvtg*%{=UdWYw5Tmzhy}PWj%MXNRZYU78v#P@qULApV2tS|!Qq;o^XU?l1pwS}$h!(DCY^A9maC@I6Vy4$)87TT@ElFLT$l(4@CI6(M`uErm`8ZkL9~vagd8m7E(^mUe!w+*{lJ_Fca$xa#N~Q)5M@CcW}pQ8@+LEriVG>>qYNB(6*4IDnYNCO1X7N~LJGwR)Hk19V=&>Cgm}V%&;ph4PMqbBMYCy7SxFHBYhiIgKDMVig{ISvT@b0ywpesl3L%4@Exo1SZ<cWXe$d`>3QVUVSQ@F-!0)AVfbztWWR&uecu%B-`m&xqyJ*A&nsc(M##wBN3kO*6^7m`35AcwO&}*1jeUZAMS7C~*@0yeZ;)PrIF%F+ga)rTRD^g~ZUuecM#MTd7&+CAd(_x6n<M!c@cTxE)?GpFvw|b1lQbm-i7y^nYAYxPAZt=kRN?PYMzbOEs&LH;W2S}rHM|SCHC6LCM*EX8-j^a>~f;1Ce3Qv}oh2%J*tXekKbSL33<lrrJOxGcoVg?>|{UIUdlhI2Cxf#w1DcW=;17nV@OJ{xRF^3+wr$X%QHToHf>K5K_q<>$@YV}+n-=G=`GDgA;pLiG>0#;h`(GdjKYoT**OG}VW*w;bxAqGUkyaE{do%iz`{xH)-tRtkj0c+<LET;myR4Gg_@hJp!zf*ki3XM|5(SYPuVF63wHZuP6|4RX(h!XGj;}v<zl6y<(>pJfB-SPLPE$*Rqk^Fhivsa|fwbZ=2*(QNcq@>`xKnxSUx0)laGd4iYCLGhUr4FTxON7fqZ`pMYGr?M$MJ;PSq-R63YvMa<n-C`#cQ2reiLknVRO%J|Ab<RrJa|dq18Q;Oaga<$M|#B#o0}<Vei{rJnF>FVsI<VPs~@__;;-$Y=y_Xip0@;6m;1x#)0nCbZ||FAgnaMMDrd!>54onc@H|=;-uRpPmZJ?jsHRN=W-tAfvoemCKs1^V&<_^2!${7>WN}hb`@beZ&fbAkG$!ZSzr?cv6v$!GwJ#(f>>>6DjiqD}w}Q9d32+KJi<9%0CQFOA;;D?HbV%tg^7-!^IFMgj1?3+^5&(P1(Gtl-Xor9o6eh&lfTM=oJ#rwJgA?xGKFx~piNNI|MK~;o`971WWzRD`0=L)+aJmy(W(JUXdQxun%6P-5W$}n52TcD}D8w)N^RC5c(nxb<`q5%^pQVq0J3jUQiOX@_c<sYw2Ii?W=sjW|U8DHIEGs%afe}~vFs@0{Sw9SoE;E6z;ir%d?yphN*6-P=MRLJ}V*UW>oEt)_#DVjAl2D5Ol<xE%Z0@l+$U^=RVOo`1g6v((a0v}J7y<UTpZjYX=m$65D%;a4aLt%Ae_DG%4x%->$37|~_pM!ii@pGyYuwR8r{B@xE*WjLOOY-FvuY>{TESh&x(+An7#IbxNhc@Gm)WPLq+}TzD<+AeOV`I&EAkIHGc@Z)Z$m3I6~Oy&h^q3JZPeohJ=%2#6Y-Kx+tuY8`B<K8hTk|KptueSBzsc6{?3j)y<89f`lHnCxAJ|;3_2rT-7mh?q@in*pNV;DaAgi)E8E+D0!soV6!Y}cR*?t~YKXQswAom2a<&ubx->EDnyW|UFDj)AYXm0{Z*rB-*D!w$C7b8bAZTH&Z^@wBLBN3o>$FRE$E#A;7+Hr9Wq;|^dDRv!hMl@zlmA%A%=koV?&m!~+E_<J6umYZYGddR3G4m9l*KQ_IaGUmv#L-H;R<e{{mC|@X?FYWlCh10f+uZ0t0-Z#NcODIAe)MS{kc#C;U{fHge-_4&$u==D8>eePH9^BHXxfig!Zfcpk5YC@GkkZKd%opMxCAnQ(lf}G`5ZE>v7<P`kLcIL9r?;QWCz;-tXdXj9It2z!IL7@8jPr7g`#A7Oa-W4!N*XDVNstU8*blV_SFx?lW6#vt1{;Rp(g_hMpxR1TIBjA5G?2{NM5BA9Opk520}tx+ONwDMg#-c!Vf5<P&wA$i2R#&KI|zMYl?fQeR&ZPesIjhFJxn(T`x{Hn*mUpLpP=4ZO$9Wp_KFZq3g-Xfjz98=|`Ds0dfWyH050v0_>3E9n_wuLL3Pb=-`Y2<gz|(Y0m}gK-SlATzDNYLXF>R(pam97>^r@jT)$Dl9gQHcX5s?|K0_;XqJ*I9eGQXsm6+II9$iR2LzkZI5={J>8!tmx&KUf##3^Eqw=o!sUFm;6rRfh#OT0v39hYN!$>9jK#NDYdIRL05DuF@s>gZ@Cudh=b#=w)mL4&7Uxp&r$lb417CJDbLwYlLGS>C5s*+)ah%yt23kiSx_+Ub<ZTD5dAGact+}>KP}s=E$J+wd(o3+Y>@;XK02qh#!4yxkO}X4f$x(6?eDamqkbFe;R&Bk{*Zu#Jgij6?zyuz^pZ#e#<_!Ws$zWAs>UUd%wV9UOO1OQXP8NO;bcK2T>88Tb;wE1<%s-5jbuc|1QHgeC7-Bz}Phke)Ww+t_tpOX1M!S)>fg6e_1lf~?0F-|z>Lm6~wO8tcya1^7?5MWT4KXxNsiexP-*MUp+(+{}JGwgJR~ctjwBA7YN4`PtN(|7Fy~VL=mv)~Sd%i8od9Mwf@C;$SOlv+E(<Y+|Y|j+J>2g+4Lt7nUDD-aw9604E*htgFE=HIX1BS<ufne&Asfwz}F4pa2U%?PpF3OZYZ^yEjuKEiTNAhp9kc%`MUkwlq%(})|MFX8$P0{$65$f8JPtrLjO-}d_Uo>eiPVg%V#D>IYQLq-pkDvJ=b!?o}uTl$@<CqS)VMIeBF~U*NQ6#&ROaZL(Tm*{FA&0pV^s272D_b*iF$XWMmN{6X*NbGa4RF0PjHFs`6o1w#$CP9XjZl7ufmkPPQKFgiTs9h`v>+=%Xr^{}zWqw@qpSOqbn0Qvh)*2e_p`p_aNj*NMl`o8r>wvLAAN8EW7j}rtsmvd4fjf#Q&}&Kj-r)MRwu&$v6UVLbyOWCr`woLWD(t+Qz9$YaTYrfy~7YWSd5Cbx<SM3u`sK`Qk~*8)WAw>JBzs4lNwW#qT(d!MiE+4@cKbtiXb%4za)}DzwsR09YdgCW*#?p<J(_YNa2fI`n_0Z<56crG9Z=vkUwAT)=FBF>bMW)Arc!L;t;KD6yxt)pKlhI)CcM_>9`~tISg6!h|jSqYha`}LQ5O@O|7=|0!Uvp^KTKs9}~_r=9@v|)k{1<8&Gqn6xKhd!G<+jbd+IN!@7($UW)hFDedL~hTg&zdr!od!^l%R6-GL*Aa6=dU|7tKoH=Yv*uF9nxABZ@B-@=!h@H&vY1%}i4@Hr;p409iUst2h^#qf_L`NmMz$nA5ZN&e)@1Y+6dN4;<DgMNTaiVoTA5#kM(MB>#%L841ZYx5*QG)mRc82uKDqOvxHHkxAHw5*6&QukHNV`+30*eHPCUDMM=5;%CwB<aQz#NU^4*g)5TMeW+gG~!!?P-w%OI@njSgACV7t(VnE_=^?${&Yxc5U(`n1pET8JN3U3o70W9QIsRMj1iFm5_VumD-ev6-sa9;S(+aelFm8@OGQFo7aq!r>mVVB9@MdsM3cXfxsYcWfUdGVXbz2o(Ba}-bXB_R1&7MnS)wqxkm*m^snrqv4`98Af95Rz~|DKzUf<q1e-|Fp<oJ9qkTMCB6>~{gS-3iY=KR^BzSV<ntwQ(c+OayP_qZ6Jxv5ei6R6YWdNPXesgg0>d^xCE6JH^T)`-q`#Xz{iV*s-TC2NfUcfV_U+2dW;V=UXkayGXOuhN*^dbUuBD7f$1_yZ4JtpvNcv@$bM&74Yb+>R_!6-}+BFLAENttGjoYK7ZE%CfE>szy*<*;w0;BO4=Y_YAm4YI3g3Zl1fYkJD&C^<F(@u2DeA?{pqmo88~Clj3VqLq;OA`-=?J%AI52$kl|nCk+$b|q_u`$$1f3>Fpp%~KU`(4Gzq&~JD<4(};Ps3t`3zK!YedH+8$*qX#q1PGz+GTSVvlr0N_K3=_;Catgh0KfXUk5#*B@e-bQo5-781?2xv2&<wUh<oAU2%@g<8Avhqb;@O(RpUd@?v%VxuY({FSSVYxd@lp$c01)QIqyFSD|A{%?i%QZ@wB<03jD+$p`|)|!e+I&i7}-MNk@2FG?^dAjk-=)F`5}Ldw};<Vr_Ngm?&}<xMz04GRBn*VBR4(@hehh$HQ0>h1F?sdn5EF7>7P|VY-AX@yszwe84`5x};H9lfd@{o>5-VTf_6Bq_eV-m>`ZjSBS0h0aWsRuI|jrf{W|7gQ`%Uon|l~AN1NOS`BEedTJCf<bd4oGfJ*og=NMQnAow9(s9zZ975xtwh{~n!TEpx{FpFG`DCfTKDkfY?c@ZF%(8+ooy#lt!jJ?JE?oL&f_}p2eMz372Q~iSp%5H3w(U{?u7wSm%LIluRcmKAxU~v4?I%rb{a@nRUZDVU89ODpE^dOL%SGtyR$BiW)xHz)RBOj_@eJNP{cd;|7af+(#n=Qt&_+Un%O2x)Ub66e5`cHIB`N-V`mjZD%@rA{)C}Y1dSB~;Rj9QwqHJ_L?cRRhpq!0Ldyg#10sda=3t!h?N_Qu=5_Wc<e{=AcD5C9r+gZsqc%|TL6TJyv;kVQ<SJ#q2JSPQj$2a~PiousnxZo&{ZRRgW6Il?+tWxkw;P|ahjYh&SEoelPcw0sw!i)<Dy8AQf+rF=GIBo*Nrb}53S+HOk8_}=sgqw|(g9;`vFq_%pLKhx3VX@F+6bMk@XHT4K-C$u}pL!Rwn~2Q9VslI=y$fKKeL7In%cUy=s|xco;LI&_aFDS`dd-8QQ!};%3GGmdH*-)uj%I&H#HbqHWYI?AvZ{uI(Z6S8W?8X?Ox5b*^&Auam=#LNxLcv-TA#azzI<OQ{tG<#r2*GT$3L@xILt70pB?X(M%s4_kWwLK!m2hKSytJoa!LlEBY>+HCO5OZYx0;wF6%XQpzr(&htz)pEP<qOLNy&DUC*JDA20Dp5J~mH!$T(PNe8AHORq^%#4xSEi0#tWw6FpPsKO{^fGJp_)e_kcxJN<gZ0(e}sHpAKR=^bvVBCSC`tta&{+yxz*-`6~pw>XNHkw9&{)X=FGi@<Iig5@$^LcFojKuZ{ha8mz6x<ZS(jtU$i^f86zZ1K!cllVONzhN{xen2@`Zp+piiYfS#2!rbL?bBkOiEh6RV%h5XO6QvC&zp`&Zir5IVh9XUV@{dM2F7iR({kAEfcvpbZdZNg-in6;DJucd>Kx{5V<tX<Gtb#UFV&&`}=u?xjxd5^ctVOd_9|PSc*QBMgu=@DfEa+0w27o73*66^Q*DBWoib~o-jwvMChG=v!@r57;Z=pLJ$D0^^kCpko4C4JK?NS!7@ie*)+)Di5%W!hpkI|3~Mma7?r<*vCbQ5pzRQz1x2T%UDW=0o-#r|@*Yfdx3FedWgZE5cDw`sEVH}G6EAIw#@@!14v~1&;{t11w*a*LHW>yu^)ybn3*lQG-g+A4EJp)OB3&jA<Y#hMwI}&J_QRVw4JMl097hE(`Bn`#g(xL^wBr>&gN=iLh+O(X|He3tuN$OqLXy0lQr3uS(LbV}{gR_dofC=>7=Du61<eoI6qg@aNIZCVen<|2g|x2hsgJWcm*A&sy;q){15h$(tkEm8l$~WHS)Ajv290w0leIEqBE9Rh^M6N6JF*TY`>3W3wuZ_Rae`V2_M&EvWOGyB<O1QJjvyC=+ENAPkIfMbod&#?Yexs;C1U!@Or;iiIAmVJ*AgNX;s&Pe=nb|JP7^R_l0&MRo~Y^cvRfLchSfD)3~NqBY7XzGEsM&cs|uevDN5SL2vK_@?T*ole!1&xk9aAI_Frp}Pl?mhw}LF=YZ3;>{b2jv{WuG_yN!9XICiIduTQ@zXUK4H0Kk4ikq%GMm`LXwOLU_J1a|`4%dJzIQD5dOMGbgWB@d4=E*m8${$yqTeQtYEG$@mOeQwX8HcO}X|3h^)4ndRj^I8kVP~3Z-9Gh)<t!y%7jzCIziBveEUenf4l*UP^@J7pbe@NEDK4Ez0b!q;7Oaoz5v)Ta3`6s*+YX_k$RD+k=*jJ|U`^u&-muKs&FWViBjr8eZ*aE*gQhnK?A`Q9Y2zJ5CvOCt!R&W~!iIcVQaMu1_vqv4xmga>uuV?~-2r3iYGmU8N!JgfuA+_W`@mlGHvDIC~z;0rzs(e5xtgRbiRqlD*`6+wpq@0%E0oDioyFW|g+IgiF{YC@{C>_=ARVkeG^4KZGIOn4?*Q-Cl(*r7t>G;8@SdW-x<x?88#su~?(d2i}7qD?p-oqE?1-`pu+V-fwPBwKLpN}#yU4V-`uKb1DbXu!QPtSw1nV|LuG7ydF3L{{$H4#m@7vR4QL9;2Wo;)ND$xu;j5zaEy+C(@}Y^i8HVJhg!=hFVRmjyUT?F>z|Y}y?f1Ro6K<Q1I#i)E@0)&3c!z@JS3Rq_-ZAz)4hkr)ra2Oi8sJR#kD0tAI6vL{UDXNbFITd2+rp=ikWr$l$4&yEqHKe1Y?7(Sai{`$RtLgTp1VJ%@{EHdW6pmhoRSL?@%&E5Xi&<Vx-mN#oFv|c1J^ioVJ8=)^_N!Fwx9bCh&1|^ZslBC5%S%9ZbT&+xDCg!w@^?00<F<9_Jytb0F+Ph?clPuGR!3k*D+EL|<#U)}S!Zm9SrRbkNbQnD6$E@WPEf4<KS&3NoLlH03At;kS!aM55SJDy(roV^^X2=WV@KWJPuNRDIW-U@9SgH-7X_UnApIB&!or>%7A<};ammHkvj(>PfT!j`B_j=XK*BhU*q=nZV#EaE^%AmXUpPPa*+;;Qvou-imbHU~o^TsaBF-Wj@54P~bLb+X~!sLE}$mt>H1wJvzYiW7xK0g(t?aa@`WO)rp-J9Ous~aB_<@^IWJ)Y~Xu7*w#(kBVS95o@KMP22KHII;qR<KD+3^9Eln2c@=1|Ule6X2VW7=AJN0#%zu@CBy)q%3KMd^$gdso*2n(Hc}o1KK8w#xr~9y$&e&8kW-Cm+$odH_u=Q&o8sPFmY+q9vrcs3;%(<(Jxh0i(eG@`@*OhZWaJ-D<&cvJ6{A^y2c0QspyUa#q6~)>5QA=jp$&R*a=YV0(r++5@~Gc2ApR(fc4=WN1d<RRt>z!m+Ec*6Xv_PK&(4a*GL%_6Q-R)X<qcVFFq3)TW%;Y$y&y^gv!}2H{e-YfbzlwgwGa!)_Ad`@g4!g%k=E0xwN%fPz$X!Vp>I_4C56zX}UW=ILf_%LCF%^fMn^=C&bU0YD!_Jm{~P~(?;UU)dO1sLRr9;&2~lk(h^VNyVh<`6=z+OUmi0LC)(}DIf(gJlfS7I?z;U_%J6P%M0s7i;`u-8Fub3sMTr|bzI$e9{ySq>I@_H&HZJro9uJ|Tt<Csi>wWhfh8lbr6Yu3?)Rm20-OmeM{Ms_NuUn#TR((7I&W69?e=Z(Wq6(icDbDb9&kp>t;W&dgs(yBr*##MAXdhZ44Y-X3zr2r7c1SD|`ZRade=RLlb<UEMW$PBp@2F`1kx&g?7=6|&`pt~Mpb39$-)!wOE-@ix(d_JasSD%!3F8;nZ#pqC$Q?9%AjjDS7f!J8zd{|^O9XgNG!hI{v4(FxR9qb&F}0;PXADN6&KS6C@*Ky(YU^w@3>Gd?IhFo0EF-4MC7oAl_9K1Nc{Q<5{N|w5eDv@7CKox+4&uR;i23(a#1$ZU``}u*Q4kO<JP3#A&kq#qO*Daz_sMHLE|dT;ld}0A07^?gy|Y4C^?XD=F9(Jfm8IQtn1E*NL_T6`%$Tp!a<^}(m^WxuW|<G_dJrsT+}!X}fX0Cx@m&c|*?b$Tv4oPk<`}`#CYggJl2vB|0znw5F(Zv07_-5soEr#p3U8m3+plaRFj5~01nS|;AeGi_V?$RD;Xrka5K=q-c__Ppgx-)4D0f@|zwg9R{8dt(+H_v{??_?#D!*_^hsu>L%C+QIqGriS2MJ|I94DsrCK-Iw3f3Pm%Q~L_<Q+56!0-E;&*xaH*8ZjTQx=JVBxZJIO8Zl808u1iXG~Kpew3~CJU^amr^Fjnj@ic7cBgw1;%-^vJfmu?so$o491MBs{O~U>6ks^ZR3>_;PHg`l2uZvPEx3)4-uK(8ZQHiYwFC+P0UbN`@EHK#(B0e|EMK}B=43Pczbnk^UhKdBV{3b`<dED){bm79DdDInzj2Sae`r^D?cJrnE$*hKhb~u?7XY_&=nrTn-6g{W;cL_Y@5SqJuYw)%P41ww-YEXtIMvYODs`%fq*(`QsGMuqWw1h)=`F`1)SmqersO<8WFfk{Mr}8DlO5n-+QjH7l6V{LP}Vxa$AubI9D{Zh2+`(?YX}A{{mUPw$z_6OGA76J7A2KiSdxb4?)?o*7cJBMo)+76lBzh*X_5~N`(E;%$ofq-c1$PjoiL+;*Li}_@??@^#-gVZYEPtXUb1}qJTpJGZwbs9da@r%Q9??Z)zX9OzrS*q!`E%2kYbXwD2?JF$2QSFE<Y%S%uVQ}&7LBQzo;lt^p%DsC)C1KFW)|?O;JXJ0C^PtpsLy;>gaxVRZ-a3AH_~RhO@qSCHF#bZuptqu4<<EdDj1YwUi_2OWzTKr7Kyfjl_y2VYJObIG#o0<PV^I<`mak2uJLVOjt*X=WiNt8qsHwxq<p^<6%Kn@Q>DcR;pqG?Cm+7EOu^yRTX>Y=gt6Z7npukAMm-qI0&O880-4y`cSeS-!?0uK<PPCeQc$AGOg<A>XQHbQ5mB~fuNPM#|r0R4L;FjWS>6_A$~{(^Xo6Ci%<@x4IclTJ#K;C0G{+$Gm{Z(U$ewXBGBIrBDBzwPGZ?nGthaVS0>jp$~b+MSF@?5>R?HZ`jX~JJlAJ)&ugphI6NCA#P%@($hhHD)E)(<IkdW4ywJY<y6kq66l*C)OW2SZ*v^wA+AEwXWkd8tgDxA&72h^z<EwdpDbbBHDJm9;2D+prW<9P10&NR&gBEZFdaT*-dlWPG^3+zAEO(G00T{V|AX#3Ou_CUYfIZwirX+UiSI#EHG*?OQo9b8G$AI6@If$P5DTmaE=h?!l8EP5DzTMAVat}k3QCAwW1V}<wzYZk8UmjVL0$UA^&@0?ngwCxk?oBzVO>$*}l!e6N<%#Eq_#KA8b$Rpewoc0jZ(ciiucvX1?HIqw>F$2&K+M!Kzn)YwQvM3W!tGi@%QQeM_3&sS`WZP_dVStlu5bf@o5iKf&Z10DXrUBvlFuwQE)=l-D^)WsAHMpM3?XC(uU~ovW{zoyvobLvaQCgfBF#=3)$Jl;Rv+G=aLCoSrH4>!GR5endvA^r=1FH>%Kz8V9V@+H3aANsJi)hGH1~x^V@Rfaahh(=2DK2HKN=MOzgIU+z~VN*xp{~K9Vg*LA~ecD_I5*LV12*Z1?0fX{__Xu!&)@jp)OlXz7jVO$N70VnD8$rkd&xJe1~f&JT>ZsmKB{c4MUATK?U)zQy|Ktl>tJjJqVxO&#opLdYye(y7pa@uBNi8(Jju{MZ^FnMJ|wLas>&oOnz3WDzLL56^PFZ*`zTR8}@?6HK5J30Gsot2cvpMavjOe{Vysxr9QB>Cx$9;X;zkkkauIvi1uraoF6GwDG5N<^~l9Mr>;1t)wIg5w6mcE`cOSayK4M|*Ij9o)zEA&=y}xtcgUB6ma-&YR+Qu(O{3{HK#xBNrW}d~lE>}s8r7%E5>ro+Z3?J^E`X{|-k8LX7-4TEB_8H4G<zhVv;^3qI9(#)H!^;JwoVMH!C;6e8-^t1nj)ne!nrWexn%P!(qt1fW)Y&|CO{LOb9G`L%fkJ4!eni{Wz?4v;Lw)P4C9j`onI5Jq>_pg`{YbO%j~eNA6ZF9Yc63*$}j_*YE@Xt=UpBoiOWbQ*N1U9jj;d?%h|a-kwL<jq7o1q2SwR5j970_x^oa_rn78aXWD8vcH+B)q5)zr_|maJpo|-$lx-b?*A&#b&al;D6N*pLI(}mTvwjBOHeY0_85-Z<mDBWEz*3O$VA+(*NeQ$+1kc1azpZS0MCj&INj)#N2N5P}`Gckd{59P0PjTSl>bDn=Ns4JYI73v^O6C<2^?Vs?@;d-PA4_@Jp)H{SgM~qSb6S?2+%P=^m1HEkc7D_@+)e<Lvo)SQ_B=B{6|AjyVIokaDmNIvl(3o8FUHfb2oLBatY@Q;2jgrwpdhg`&o(1l$oKOjF47XQ2AmQcKCZk?PWp3FBc%u8=W(v^h_$uM?U1@KzqLd;1reeGaP+{*X(++6RNDoo?+Ref`4VfUZ32eCGA38Rn1edon_19$)jEj0^t{6llgK=FcawoPw*-#%*$`FQ4*pXhCPwN?TNNZr@yR3=pjaI&%CBuKha)$qwvP(X>e(Q%kr<1+@NBBKZjFTO7!T|3VQ#kcbdL-3%QmCw#~VscJ(hgHjWo&cdF@#TJ!35zu_G@Z+ic|5^#ZuRycs_hu21a^w(`EfK<<1s>{)<#r)iFv@IGjwKDT$jq69XY={f#{inv->h+horxLCc~;}LQ=m=?Cy^u{2p>;tGNL#&di8oL=r)G5VNH0H=B04_D&ne>Ty!3JYPEiT>0jQLY+Me3iXfkkmly$22T3!SmSV@Y-d`(=)f(*UxBnSn&=F~nn=iLdQXN4CwB!$BGpVc`;cg=)37g9ji+HpB6o3h5qI(K!E@CgL&?h;aZp4scfY9KK~(|Ii3Z5`hm%2W1kuc^_qlY>RF_&>o*83D`@n{KU>d#eW}~-Hx9qP|8-(1j`1kh|-@Z-d#0OVqqyx^neg|U%o(yPI#d+Bq5?NHINaI$GFDUIR!v5C&hXiDWTc<hS5Tk#N?l$jnkA150p*`7ziq77_yAC5R;xB+z5+Ow0e>Kmza|N0l`_Cc3ZM*Jlcf5*hO<5?n&_^+K7vRJiD6b**a(k@Hr3w3giRpxv!aA04n=1s;v+yM@Nwk!PUU?I<PK$oR@U-dtW2$_u#h>%C#gVKPqIpo@t}tUmP*;01#m~02oS0T@rHtNR*H13?FbzMmVrGC4KH^(jj{9536Lv-!U;Zew<M!7C~)q@mWsGi4E+0HGJ6U{b&Fc<>IOUXS{f5O_4SsVamu(NFsoi{Lo5~yTM~}#3uW~_sBwU@GMi>4FUEFLcJ5*RbI8i8E#hq74g!JSk9R}p0;_6=)L7u;~oAG{fX^AanKYsx&Sp;{dS22+<gDDG*bYU?0ro_eAR(BmyBwL;UqDBPOKRGXiv@~ZWB2CKwN|}y~S4v-f1&Zrm7VwscI42O`-4Gf1tJ<JPS!XD?JtES9-$(K!S5PZD}=`M7+n2E9gOVj%O&f1#r$v^@1ELX#%1ucout%i8DWeqfr$L(;Cahh;Y$uXAuI>Ww{n2K;l71*-`PbX^}(8kSQP#pkk!Vm>jk1L5`;C8x$2DhaetXeaBO*-N+VCfNq9&AsTttI@`#E`y8{)?v7Q{hB3=fj-_P=%zv}1bMCLRYmiX`o7e5(Sx)DnK;800A37d<p@J_$tP2PuKAs%ef~@)ivKbOF=sNcfZhX4mvC<AUi8nigk7FWtfw1yv-6X${(NBVG|3XGZ@_vKx&nJQm_Vm!3fd&P*#O35@t0(5bjZ`@Y#@hx#(zmKeAJqxb=_1gnIwgJ>Hk(f{cUPRD65(LGsBobB#vN~4Ua^FiCwUC;1u@MylgpO?odKcM*w9w47S_buGC39x<Uc@IbCM|514t2kf_w^1pZ)O@RdUNC+GiryFp)JASjm=T`fm&=*6d7cSpLPik+0U6s<NDFN1{K*!br}G$BFa+F$pQS)R#k|3T7u}=kdMN`h%Bl<tXUNeqsa^h#MO^=5J;+VENLULP;r3L%_ynRterLFNVql$cBm{PA!x*0b5i=9_BLIGX0m<HDs*&NH#D~8M*N_YZvD|m&r5=quvQ3<ii5wbQ9!CbB+J1^<sPTi#MS8^8=d&EJGv+n-FMwG;5<NL^Ms!8`d1*i(wW=u_jek#CQxm*eu(e2|#+4&~%>lrc}VQYw3;X8NOBKuhKi{qKxRmsBuMNJB}zi@6f?!LlA~m)ZX}O(7qazh$$Uq^}@O31Fa9HE@O==iN_ljI-XZa5i1n{0@tRm3}$luZyo`jMkiR&0K6{stZsOKfMT(NvaJ06%a%?OoZ_CbD+!d3zGT>{S#ZJavM?gRRW+RSF@ZJnh0_&uZnM(;57J;1DVoy?e@cHxrLHC6gJ^m%0q5%rjru8w*wFULGpGAU1pQyDuC?U%+Wg4K76M6Iy8ml*og^ZRE^7;a`{Wu<Zcyk^$ZFIpq}6@_pfwdMY8)}_81G4@?BhK?%=?dA%wmPoSLhlTB4@zZaEYS}=4nX`crX~NxeekY?|XHiOODS^f&iLW>F5QSjsJ5x7(2VaXIu$hGIHySlV0XwIqhK)?z-&M2@UH-L^@3y!}3e60Fh(Zb4<Sx7V>UpPwZgFz;iCXz@<Pj*s!^TcaY1F5Jq<gg2yY75*0A+U^jHPbG{=&5ggA(D?_${%sz~aDudc%DUmw4#6NFTQ#m;8<Eu61@NYv-!H++}Lb8!Iqotnq4u?<7EpThRp9&@Vvg({_CB$Ix8jS2?Vb|<!rY()!d<DI@DpuCm^ipDJN|Lt3thcy6-SkI(^;hn0C5o@$Ot2xGWzBWC?f+*3u9;GD)Is_Bi3gI6fpX_Qrz0Q{M0InY!n+P6(hTw!$tT0jwfY3d<FoAQ4nII?OZ}p0zo;Zcb1gr)zQMgC`Ow#B^L?5cm;FXvAn5Cd`NCr7SgOjE9-yF^H?ggx(%8*D!4%g8BI6Y8l!q-GTH9UQ4EPF{^7El-EtoCqVFCvQJuL$~V6t$>05;Q=?a3)zo5XRs%{`&GWeWb|Jh^3X#)e%OqJFq&To>o<(kSU}7|$uIl2)I1z?BZ8G3~LWVFP+l&G&uI{|RLxK)6*U&B;?mQ<$UA^dHWkb?Ykc;>?G)0AhGDO2II254WIsvLcaCi~*+*`~C?z@EvANt0wKZG~)Pjg7<zLYU&h(*{=P@{D0yuxv=I$m~qD86w4TjxB{WSq3?3yn2P2_id{&tDUW&}QV~m)Gw!FA{D^cdxO(IxCQ9$167lbGmtOQm2awBI+eZJj69^|xJU<nhh5wAuzeoltmpiPYM1^)VrkLNh1d9@Q<Cw%COE?z8*-D#&)X#gqlZz@ABfbg00&~Fi8PwjOTVDJ4hZ)|oJ>Ld<V=P7)>ix*u`|W~Wz2S4oF!FtIupy%L_i^^l<!ZIw;ALVAp5iXe^Kz=6p*YIG5)fe&EG4Jgn{SpY%v^GpNo4ZxiGJNAz2nol4^e@<qx%eubV7>3+6dxDx3dEBmhAK*2Zd?F*tj>`AnGW!4lYy$)euzuaVtX`&>p&;9i%5oVi07BL@<B!iKU)0fG+n$I}ScpjVFgSf4hh_)eBJXX>Yr&N*&Fm^2OcI4ByiDK0c&&$3OR)PBYE5@=88>xF%^OrvDT%xld>iEl>}#8sMskf>NqFactDd`DR<xD)l4bGbUI7Y^m!NgFO;sEGYD1+7hi!=6@1LgT#LE&zis2(EHsC2k^-2AMDO50>YeJ9?w`L@k{P^IBdp<<WpA4^Q`(62B8+z$Rx8B;-;l%Wu()<4734;!ilYMZIT&xbXJyCF#kxk?%>yhg;`+)?y6y!CKjJt8p}9aT2|G#`CB*twX3E69=a~qr@<#23w|iGXeljolGhi8;>?N5P7z5pp7;3x)YcL-WN593Sa4JZvqI6e(AY(5Ip!^mUBp6*G)E`3#rPT$@~6Ufdf#$$j(rvq4mmF<6D5A(V7~;CFt0jDY?ID3ZVkR5NLI_N%-7k5G}=So>8Q(zVP6H%c=~nlk#7}Ovy+Bnf1BT&7Vh?|9`a5AFRZd4>50Jtkea4?Fr>2vC$0!Eg>$_66`LEZ0w8CR;D{scU5+wPAO;+Z9<2U{FM8nqG3!13Bsykfautb1B(BgjL-=22#3H%A0ZVYwaQAY{1KQxpNNLO#fq2!MsA9~=?jyMIMv}V#u)A7+D-q;Sb*e3>B<G9@3c|An@H2nfNzbV^k9yO|PJ)16^Y-HnWKc^L1iC*th3${%=5G+5KJIrJ_dKWefTa>pV0pg2U$%5mc#N?W+O>_+^uN%4ah-um5_GW*J@T(oonwO$Sqr-zjdJDwrayyRYs8P9iG;Ofbhmk8+|u0ThQ$S+%r^Zy`Rb^${;mr_z8$YTb}!PabK8k|^6+6C7x||qXU8b0uTi+aK62fj7aek3PgT>y*^nB!M)4cQ35bz%_BOP6LP;XYB!&bhM=vAETX~~%Fmv!nOV5H2-$I7`RWEqzT_7jU9)r=<EAE)L;@t~fDr_U)*L*apAT(N#A$pZk!qEhASxXz*qWjR(hM>fqSV{b>*v(J+dV;Is3XEI;dk-w+?B0oR_!<_%M*th;#LiR)JIuYcXETNyyRc0P*E$v>cI!bTZ8vtgEVICp>BGTs?JCwygJ*%hU8>v~puWFgX1HB@89&-_BPY#OT0dl#atw{P<!T6%d)e>OW51liG~sWkf<6R`W*lv}g;{ku((Sijg*EVST!5F~PR9_%53^z2e7c_2r7z*06@dO-zkEv=R2h<PMl(=g4_gJdPp}{yMhgR{cb<eJ1*7@J;KeJ$-B_gnIEZ>~x+@G^#O*89Ra{$cc~d$T_s+V-chylAy2e3q(hEdj1oj7$LI-;K7o91fN4IpXe+%dd@gBOg3-e<ub}9pAMSPDheB?T_q0h~EC2Zv%13Z}yFhH>9C4?V-Ctx1LkTGa@<Z00%)~eJiTZW@c9K+MK;|gpUx)kbk=p>cC*Wv8Gh2Pb4ZO!NYrU|xdc-iG!7kRUDB)yOid64A;bE5Gz2jv2bopYptU;H_VDn9b*xK4Ft)}W3cQRuJrA-b6jCr&!Uf3s|8n=lWCo2=kuK~(DyoaEI2%C+*+1<oi7F^$M2rR=;vnkUmuplL;(>FVlJ_)<o5*i``SqJ60HpYzPnO*TW61fm4=pEycGvWMmB96%v;5|1fS8#AhPhncj{l+qQkY!sTOZ1{3D5Qyyn*N3-$dz5fPA+&CSES{oByy$0Qb|#0)#IRUHH7&U?r~XWL^F%Sb2YX~YX;9-C*z=4>Aq$?X_}4|+8X`lZ7$5TJX~l%`{Jg|t?H?T>{?V+ln;!j|{#IM**ymQR41g1c{TA8AznKohe;Nq&HV~S?hK3KEp5rvnD{uL8&Y2`fde4f{0kIswMb1YXl?bAp0I6t9ldCoFQgTyx)Im7oN|`CezzPWOw?}Ot{NscQAZXjK(8fH$-~F-Xd{FJM>ltcnK$=!XgO`83Mv5@L?X4vK`+*x)jV!#im*X&GiHYLadFDYRMuMqs<CX7OMgSAvO3e!6{&S*76TQ%cG8n2SaxW6FrVxYR6_3PQV~F5Nx-P*#Shk(9IzAXIQF=~nhH5c{`6GGv28k$m1d~cwUxrg(ra5#^?{s^^mNz0?`MGzw0h&9JN|XXAbK`uzhY3ydpXAgivCp<oLU*jj^6ZKAzPIGlE2?Kb7Fa_XWtBDvv35|H>knZM=ZBEb4)`&8=WU))%)rP=A1zWK4!%`;I=cOi2M8iVL%Pi<z&bekYVU4d7>@(gawuDXph!kf-$fxar`dsf3r;>|$woKOeWHV#sfnU%_<{900$=}hcHX>%Tbg*73jBcpQL*3%u+^BO*I#7C9j%ccbWr~BYq*LKY6q(;&GH{Yts>B&4FgLXmrL8z?k5m{b-{uOGN!@FSp=IO@*Dt}3a~TS5}AQ>ztU1HKoZ4x(5L-BT*T+N+P0rObEn{`*(A5Xo3iFN!--OAD~Faf`+IlQ0*6HNlNl}Cnr!#G4IvG%%*b6swAPJr<5A}06Yc7CbU1sl0U{baM!BiAW66?Pvk>LmvF_pvo}IL+B|IXf1zG|FXF0QL_=~e^>OdV?yRWroISp43r@>bUgKNItfcM-3ky!2yBqYGI5VzU#TqC#K{oz-zFC6*e49)ft4B{<MaGB>2e#bA^{*Jze@sPUbc_R~MsWMe3b=;-C)Z>1<&Tl!m4v%Ya00F9sg}j(ES$4^Nb1#(}d5)%s5U3LP)K2SJ%a~eq`8Xh4$;=!2SK!j)UU=E3{DPuc6SIzrbsr2gC++dzI|{$;X))izF>RsrFg+(^b(0>Oc~5N^;0s^gD>GQh3m0YH<<@ne_o|+H8>{)%7p42ufNTTe@=z&BEr$j&gP1Yfv8JkVZS7!8K0B7XGDr$>DRRH+dI{vcOXY9Ie=}xM%AY=OnIe<Z%)7LENLCOaAfmMDko<HxBK)uKZ;In4veRHQnw~Wtp>q#6!=HofG{-DH)I4Y#1lT9D{D5q8F}Y_)4(E=(K4l<BL_Q4uKcN7%VEY}qxRNk%7;*}>n?=c3o#NrQK5Q@ehVTZZx3Zaeu+C{j9Pz`y)|oJ1^=2IGFyX@j7%FTc9W)dy9>7lO@KqM4MnPJ)v_(_~D2JXvaTW#+Uh**F>=t99t6=sD{FEo-BTZ{V^G}Gur0vzUJfg(BEtE!CNy62wI;E@?&<=3sWV_MllF@^Z&DGPlV;UTXhLL!T+wC=vwMkRK0s-V6aB(&s>S*SPw7kKaG;ES5c?9U}#bK~kyL2y$16G=K|D7!N^66+X7akHLTp1Ofs~I*nugg<Cqs~kCxk;^Yg&Lb^1?MKA_$brc)>XW9AiRsl<_W>M6a!a}%Xj99(H~B~uX-%3;WKj+8xVCkk2rA-1Kk<$EO@x>Liy%oxGkzUgopEIKzm($f%bHBf4U(1H+>~Kth$+>Lebb493Di|^?0fmp(wqz!EtT&$~}|y2NH~O2&D<=D)2CvLCT1T+`{vA1B_+IXlrCgTMR3Q#Ni({UB=)eLZt~4k*G?rxrG|Ix$3@52*__)L}p`-E{qp(eUc6LkP5j*{1YTtIV<J47I)kQM@1h#C>9ehL0G}yp<ENFP>o$G$i9v|P7;<{M;zdasW1m(+kvo0rGWkM;-uJZ(86%yZbYR|o-ceu!vXi}df-8RR~9@jgx0l40$pBxm<edVL)Q4v>>xTJdS_)1+=!AgiwOJx^8$`@n4@|j*BXV-dLgY0gx1BMYlKa3dBYYb;bWwLVgw_;#((M$Iamu3a2p;8%Br<B(=<O@@*KuzZ72oi8gAV8n<KgZ*#i$?wy7Zg_5w!$F@qb8;~H|#%%?hRse*}B=W7?j$A|wuCK{0%AVU`uSj9ITg?z$5PsuL}vMcD=lB25}@c@ou)K@&B$Yhd)DBy9hX*1&VAtf|bdoWs6US-^P2mEzF%!>Ojmd0?8i&f+KyKq)^(S8fzP5>^349@l{eV=12XB~b5TyWuL?Zv)+*RiIFuAP^HZr%!G*^6OpGpRoe**Bw6<tNg0dB!>;VOst(Vl10a=V=okjhb7;U#xJ0pJmX@hFY0oASKVY8Bf@HoNQISA8f^+n*3I1TNml@n-+q1URAF`fCk;SCCuP>cVVLJWaf`V!ez}I1LVgm#npd{Rt{BKfGn4}7R)!8RRbteuoVJ7R;dO|cj>HUhuGZt`_af1<iPjWb%n_tBHt;pGb*okRTyE6a)GxHe6z8KK`)wb$?XVpdyT~p5O3*ugWM8}6tIzU)q!;i^a2DL62G;+Z7$%SJ0&OdQ%~BS3)@z`mUUC;VzZpDO0s061M100OQRw!fPK2QO9c&f`Zr)!pEA$w>L|Tx?No1Telm30Fv>?N@EuT7oG-ID2T3nsEE<fUk6K>zC42aDbvRHaMGI5^-*BUX&ia*34F%GC{(jV5(KmVqv+f~e^tKB>LIUe#OC0wipR3jbq$`6l64Q?tPlS5#{Fiz-{NGb3HdL9c6X0=v&VLx6qkr8#39{^af{0dD(VB9PtM#EFy4wx3+q&gGQP)?CioqDV1zXF4ls*8{@fG>gf>X-HRb0UWgOFDA)Rq~3&(1T>vm066b|2C67}<Y<L7j&mv_&PAb&oVn3M!-j=6XS+%#=qf`u*5>R4a9@!f`cRyYASN*g=LXF0qu6cWl_228rl(_&P~pqQ4buSFgxTs+&(P096#fWvDw-{q7as9zKM@(aypWU3g2SV_34B5Ma+ep(imR!;BymHP-baQ>v=FhXq!i;C}N0oVA!h)xw}9Nu4feKLj#)ko_A43q@Xq9ht$73%51QK{1tY(yn&GWFS+;3J<&|9TQFuG3)E^+Kj?GC}x^dHT0YnI)KH~oJ2Y%oe+38bEN8gK?RFy_dMV|O@W|wCkgG<WNcJ9Hcb6B534eQSc?~Z1f9VYZpl0eU+C9yJE%H(D|(122dBg(I|JrY^gNn=3Vs7}dVU+PtBG5t%~%m5XR(^L4TWKG()~7B+k)0daHqJf!;=XG<9m#2Q^BsXfS608kIT4XrHK(Q$uMVh(z#-P)}JP0;W7577W1OR%$%Jrj2iAvwWFa`)Do=mx?!mo5p6gN13;$<w#Lgj72hwoSud(rQPdFxw(f!c5fJHvnN1FhFcdJ&Eb`{`M4N0(BcwPrM=7FXn7OBwbjUFm8&ybiiu5{IB_|aktBT#Ct@lTwTgWKJch}Wh(F7*J0@ejekv#~Kg0L`ty4WSaY4-h0@biYMf;lFhxo2(-iW^UAplZ5AL`&d@@M(@y?8`pTI#=ZK<HGB%(*goL_Y2g8hRTDHr-Wodq0<bE^U|6s+k>0&rZPt8cJ^9;(*VVzwPGHRBYp~0eC^xey)4bd8RB9yh2v2qCJ6Bu{I$wS$%IQf3NLdWcBf-QV&a7-tiCLy?q^|s`z6n;bdp-$B+BExZIn<QCdfjI1O<vlje%dnx^r0+Xt$YCMM3=sVyr3d6$7)Br^x$iqKlTDAa?k3R5nuk6>^d=ZCjY=GZfYYZcv~K!yFs66GVVh0=?c5Z7u?|)Out&4pYoj%SI8D=L_eu4D1!8r7>ajp}F<~-Aj9@Mb+jnRX?gxfWgK@f`ple`42H|Uz^I!%p>8K@<O}TEyJH~wOE*IxHXx*Xl(Xo$b_%ty}9b)XktlHQS(E06)G@hKdeoKlAa~os<q&io<omQm)k+L1s6Ts6x^Fkn^HGckM#9^HYs%}_9!f6LLY;ALo5J>P+K}l=Ic<1CWX?H((d|Mo~1PPgz8dG;&3FwoMtQ?i?`+(aR)v{Oci+VB0{tA2g&XX){9uA6E)zGsOG5FwL}#-6Rbi$v7w*_&=3L#9g2fR*>F83sV5Xc71oMsdv?tbLY7tmy%x_2MwRwQFxnk8qu{@YJ4#Xd+%GbH#dxW}ZR`N-0Sqtu7^qD>!pvFZ^x7FGttL!!0K=@Tt{yqHbfxw;i@~HX3^7y_4NEc<#~{iKj<D^k_gHYA7(gT@gD%%PSI~?OZ^JgTPJLvSr3Q2pZqrUZB({QMio)iIVHUF;2T(^55{F{Cuv77@POSE<KK$q_Le)}rc$;mc2eA!8YCUTYJz12UCqzyU=_57RzEJcz6R{6NHD?UfX=JDu%TVAci#~g}FEY%XSNxX-(i#2i7^)fnp~K;W3)36hu6Yy&?JiT?^$SUvYOd|o9^Xb)^oVnrn%Fn<-0AzeK?+pdx#f8gr5WiSnp|E=3En2oD;AA!gpzofiw(Z6SgHvW``Mp~cp5I8KM1p$A`Ep%tr9F33?J2%N=7-F4I>B05mF562xU7EayquS3%Udet=MO>8Qy8K!oe7R>b1nQ*p-(3yc(0+#5PmRm#Fa&6#HF?sHoXv%n7Rd%xBwC&an|#koDgkd_;|TC<|9fJN%8TYJbbzl3R~%L|=AE>saQk8cS8`*eO!Io?lV{!x2np=9MN6k<Uz%&?-4cJc1*GmVKp;w|vH`6Q(+;h<h#JMM~7b>&SbU)rcBGFu340>PoGYXk^WWZ8DTs#|1f*0KiGRGv4A-<7}xBLS7>i<rwF9eWfHYo&IZB7Qpcu+9PLMIU)&+Z6lqFz6nkINjWsf7Ua53R^&*KI)MjIn7Ome)H};R;-a}SE00TZSim^8VC2Exc%w_*qGp#V_6B8hFFcyQEjVc^mc9SPn$qft4g(b$7=Xrh(3q8irfr+c<_7jmxC<`ZT@gO|)M7d=!drA1ud3qe;w3jqLYC>yb8_kndRH(TjA0}N4D(|O2imb8Q6hiMm{1>usXl7nE8u%UpNE$4)NEMauQBHwjkWgG8q&aa*gLJtyu=C9QLFhH064Qu!B<Im9TmB`9Dctlr<-{fLMXJLFC&3vlHrF(Hwy<@p&l*pDR64w&gFVVqrcCQkkp+qKIm@L3Ok6^Q%N~9nL0<@Ck7nli4fg=w&8aW6b0BZTc=7ULi<y^WvXof1D3E5?0>>*T~O)&i}1`~_BTU6l*6U7s<f+}TF(1T5z$WhkH4jHHde8S^Mjo?3_s7Qx_C8CB+SbjjdO4mL2QsR8x)x_`qWNOMO|zv3S}rx(ILBu-)^Lzr0B>IQ_Y+VP9mzb;cYzmun)yeK;nCi=#vCY(k1sYRQD63w#WJ9U9^UVOSQt!way_Y?B3H4NvwZIAH3N!Tn>BQ<IT+0?EBLsX%@LHa{%jOpnn`EbV{jg8NjUF;FW*^FhH*mPFaDKCn7>><xw}Ihhdt?4&$?NBL(RA(wGC`SdYtg3Eu15jDblJ#;`TG(xHK8v)9}9XhV~ivFt<yG;uzd#ns85ZB$tix3?zbcZeJsH@yO!fqv~PUqyD<l>EShOfSB}P-Kkoh4T45S^=xoNEjpG_4oA40O)iy%`NU>-l6yEh!YyNd+B<GV)nj)oIU{zNBR2Da;*I#LV}10axyHB!7s5ym;8oV9;>TDq?}g-q@v6>H766N`#LKMSAtnMc@y}r=p`DKnWd8#!>gM9Y@Q<+FW#Ui!ex;Fle!=@us%eGO08E}G=^`+XDci>Ef$ejtqY~JSe@5-DxqEZeP$Lg7omQly^YoA%ev@9Qf5=g|Lj>$!G(JeON73#qN}iYAnSqbdjCtI=KB3RSa|`YZJ<MI93Zfnfj5J4)XtujSKS&5PSfIG#DV{a9N(x*C#;)e<3qG&{G(Yc`EpVNU|{+yj3`DDz<X0O&(!(@Fvegae>|apCC(wm@4|E<bG}glDEp<nM7Zs%anakC6z@XQDKahGYGL)?Rcoj)dCEm$$!e3PHircC_%w`@y*IdmjPu|TnbAu?>`y}lC>(MP-tq>yz-o0nZfQDz&ab)0Rv*0T=TvqHc;<ZO8@VR8a(yPW^AGu<X>l}<EJRjgM>6o!P}A+>%7%vJRz4_R1WPHlf8#u>r?CqVv(qmc6uC<hxoBTWac3Cs7-44nPNd<uGlH6x(zUqIM?ugRrH%AwG!VVikgjhR&Q^y{?rZDDF<Ke1pE&b`j@l{M;5;LNF?43^Y3IQm(i-gk8H3pqTG9q3TX?wONB>d6&;SZAKlvXqb$Y2rrYCFw-M*TT$d*mt(F1~dtx-BFiE0Wk;Xr*YXJ+%m2Z<G%oIGJxONxxI@jQ&?Drl*6o<7e%`AdbkvmN3+p7$Jr$FU>K!A(<1|HY(FYD))gDt8l^7IOxyea1SZbFR3#AUiw_&(YKB)(bMCp?08@fc5jQOt*qQMJ_Dg8KfGAJ*MujWqyN;YCX~``E<%f0+i4hC5s$-OtGlT1@M9-ASIJj)g-~8a%uT30)r+WG=f8c{ze_xyAD8^KO0w&7=e?6;2+j_P3kmLR;o2*xl5#b00SOi8tLg@;4{{9=wxBK$zIY0J0n$U$ay5X%A&34b<q%>tHL4G46X$H?et|Hr(hNxCYICnZ=n7w8074>W2Ht71J1OV(E#Y4q7~X7HC9u~_Z3<U4k3Rec^R~2Ebe7W8~&qHqA0WStsvs{1fX*ov;|q508LlF{g>b@xNK&U8G=q8xxPjVh5C{K&*}6l02iAni3-UJ%CX`QGMtY0M#<{93(mub;U@e9o$NVU4CyDnK*U8hcNuTcAO|F;^Zch=$Y}JPHm8CKsy-9TT(Lcw*oKZT*5CYgwIL`%y*6$F;jL~Js!PRPltU9bjv2$H8?gG^dW@|=6o4#?3uXqsc8eTlJZ;tFOIJy`8touI%o*37$Rthid5O)>qf+&yX*~2bo}PqY)FBeH-9ml44N;0Vy=T+&hX>|<-IPqhVF|_T+R4(n<rotKhAe1<D<&IreX}mMrxfA{Ch^oURj_C>4o@6j<tsMNk&PijKh~gqKm(x#cvd4hV-<zq92BRB(sGkys-1xZG%}n}g?1STLe%(4HLbLdUG8khrYZ#>c)v$qH6LGUg-05!@j5xD_qsP2klr_>X9c2ri&CJSq1z$(!92Y#G7>LN|Lf2j`#LaXaL)xY%ZlBOmxUvQf2E8U*>1q`1RdAG-Q2%0WpCV}TUKqwn7AHPc7-4^1$@j#RUy<-@k7V1@4V?k*YW}ybNzP=5|^cr+KSc$lz2`Ja7wlGAY{Oc>8yA4e2tow52al6A9#{A#ZtOQjO^CJ!{bj*L6BkuGUN${q*t|t(O%VDSQ#?B%OtXo(=2{??vI^G?H_uwOXR&s{ErA>6iviASRp@%e<(}%S?@a$8Dj5RMApDTatcICk%G-b;z6fl&Xr?3S?6E)lq=Hin+Y73(`L+w4~@wf;g*wZz+tjxb2TMP0%fH2Ij$!5J>ai$GVM3Q4pt=sNK3$R+Zt|u#d_q!2NVvbX&;!<24sif_^MyfW<S1nzUcxP?puB47ewB%`F_>rgcfora$r*#E(=QAZmtN7Z$+-WAT^`ECXyH{qv-YfP*3myrR|X7^<;US2EdpnQM9)-S>_sU!(=CjK}z}1q9_E2Og?SGZO1vP-JG`ks?C(G5<YRk0ZnwC9kx}hQE7MTcew5Fmn2r6SN1Kb>L+i<RksUmBKQ`{Y|zxw!N$EH(cW@P<ye1J$;q}Q8_-1fkvPPDz|dQkPs_w-vom3^dW9`)`XUaHJ**K*SK7#iG-zlR+48yZd}$g{bjj~?%13^_BJg0V1EQNptY38DkpWpe5T#DukElqR7`csD&D<p0y?w$Zm3U0CzSaHDct?YeevsO4|HJ<o292rz^};TAT2-I}r^ufZW~)Gf&XGAUlg%S(=O|L8WG=%aKX61V!NaJ1o#^a0Yv+1NWkvs1jQb%6sDwok$LkGgHkWi#i70a+p>Vxi2G9~QQBtg`bPBy0$_#`f$ANL=(2Pf@ki98v|DD3ag|iZJDicL-*fzXllmZ7=pA{x2c@R%>pR_-eLE$FS{*q~yxByd3$o#{?xS!tOvy{hnGTa`1s*W1%4wVrc{UiYwknIRyqp1)C%u-K+y1DKtHp=u;gqa=RJ{)G3b-Wr}G~X&VTVia%E3Z;`9TnHz`^*J)9cXLv6~8FD)dH37s59j`xK25b(6dziWbzBmZ*q1u98@9iky6?I8h(r19f<jo*|NkAZ#WF~f^^oM2dpxd%5XL#Wej1778E$UDG3}&)trEK%&3?b5=o4jNx22*1KxFYJpY8ci$v5pWk4|&N){uY(IjK7ca;hO^lt>3RB=2<;7+Kf12C{)57R}tIOB~)R8~-9aHLhF4(lc{2}ErjbDI+WM=MTwY|8bj)<(p9s}Ms<DN{-*GRmFycDKdu8D^L{GdKi`1K<O<13aUN%@83%%!{&SBpLLo8?`XD8Ddh1Tty|qPKz4p%n%k5Ml@i?ochjHmx>z|QI+MY9!9<%)(e{~bke+CEFv0`Dz<&wE_f|<eMMOsZ!e8!Tv@YX8;)r}W@Kn}IBc<MWMb6A!ND^(DC~#M&^Q(ETH|OoE*FkBEp)~_#-<}xd$TN4<U!jYO^!&LGAv+Vts5H~QKnky+eYS1A^i9^?(@c6w#KFo!u=jsU%%w&8S^ZwZkBt%NP4lIe=rSUoS!dS)h(N3kDWTEglAe#QCf@005LK#N2Ui2sRmOls^e!7T}v&Y(Bp=YTOGnCJHqD%S3W1Zxn$mc`?5v&uf1-(?cO&TUHkHT=p6DaTRWK<rjsP55upoG)sT~1N8)D3>tytP(7EXD-&sEBP}dzs8FwSAd<mVi#|peJ9dwr(;cNKbuB@n_Aq1aY{_{qC67GBM-#y5#4gWcJ-mr2}f!Ww-79O~b3;BecXtew5VVe@DT}+wQB#jKuULGDA4<4_nc~2|(#btIVpOYB;(q;h!4k&|$PA(U7Vni7S=K>}(5|II7!NJCc>cyqO6B8zMBv>fg#wQBRIYDsDiOEoiKmy_chr{Fn$&_Fc9Lhrj5@}{ynTeed8B;kFd&gFE$~joMj~kA5ATYNCcpw|KRz!mc4HjYRWO&>weq;$HKWR3P?O(e$#@35h;$qdg`w<T5I>M2C=k9rC-#crlJCgi9<lmRa|L>NK+xFC4Li=LVX_`C}NwCoW;(PAcxqfb?wz@F{J0GFT=AZlD+9NM};|=Y<HjMGXed%xEa`Q*1+bq|8mwZ5?g!(L_en0n?{qbXG>F?uva=YKU7a{M+N^Ym#(M8>M?%F*E--9nByT5l{-<M&2XXvjhng4lYkM7<^=O9CNP?lsm5Hj!kZ}0t_eE4slbMV>SWqkfL$|%44t!r=X_2(eFV}<ddGkbh+*|}WkB)f~f95TMHT)8c_?D*RrbG!A`bqHb9g|OX;`ojpjx8FmKozKbS==~n|ZrDR70$~k34;Mn*{G#`E>z5qcYAE{bm?BbzLN-6kj?OJxO7Ovd-p#J#!da5B%&GGNQ7SP>Og@xOOedyOBVi;IrUS&8n@_JxV5F9K)I{VcALda?BV+aqQMJaVNQ*!+Vgkx=4^m=VOy;9bO)x+mDmOs_%*Bdb>|K<^rBiFrz`4a(5e62RppGg9iEZ#~#!ixqt)pTW?L_N{7zV}>qAFP!MuM}jFyVsYf=B^64MsZ7FIa<xCTO6bfr5mDP8cpgn7h`*P$im5M_E!9Xfpu<StXm2&7_oc08v)QM~4JRsS4%K?0>r*l<U}IOZ)BY95bdZTOm_`EHNorzwYxzX^_rkQy`bwvFB1g#$eocxuYr$4l?8y<vMve1|L$ut|N_@Mz7)9{fJLuV(P@4A0%^<WGqpO_FdGXF0E{_iX<`?k)f)+aoGp!kZ^x+N~-}`CNK&L`Cv+b0vf<3kpfH_(h#UehQa|PkOaV7gp683Oe$~!5e^3h9yq}U$?KgCCjf^=$_OA16jT7=LrBQyqeNq|bTA^C44@1MIDo_ew}5zPE*(ro1<VJgK|T@MNQ@vHpZ@@1I`G=9beR#&#sviOF|mBO-~$MWhjRh3a6WKUuxvgX3x;ztMDu~uf%$++EFYN(9G=Vt4{|!(|A!@n<AX-zlks4HSeR%wLNpf$CZ4toFZr>2eCC2ncXNh=gq;P)2hW6o)FdT=Iv9bgsE}9(3aO%kl3eo;$pn%J5)hqqcqv{V8l9hd2X=cMOAe5{RUPI0dJhBapiOl^;-acM@nw#>{nTkZSQKe=<eYVKfBJgi#-19WP)h)J*}qE3`NGz^D0Dg5fG!)+W8!i+xV2wngw4FZuou4a%D1i0m${#emvnDi-JkbF#*+H1*I8ya#m73a!kB^eiQjt~IbxOG=o~CcWTY}=IWM3R`9CQcU1@b@R?*p-9vm3<BDin6Uu+Endr3B{+*mwrhXc|E9?;FuIWBL1fArReA3gf_9#pkhxSkG6W(T>zPZFGq5^Qdcrz3eGSF9g6NE+_?P7~-TS32L1&z2-Xpm`%Uz1@d>X&~+{!0oc?dzTn!0P;fL=dZ81UBpA7k~%=r=v<PJFkn|GK@$ZoVjEMdx6XBSUok1++$*V_kZxcew;{Z4-0og=-U}3cWFh#h`@QZARZ6IQ={vW&H#b;F1CTBx3sMJ3k~mDdt^Qb_K|1;@>sbuGSE<pVw{=l3jF?8@vUMgM5f9r)<5AUUHYkl|6S2reQ3buw2u*^92JSUr4OF5UG(!ao5Geei{{xE(3knJd74@iS7<<GbK|{&^#i+<h?wxQh@=`jjf8#can?A-W)qq>Qin0a}wcER!6F<R}MbRJR_L7<XwaV)K>5U~|Ya6Wbdo^WAba1oYi%*hJ5d|f|t`17FG7}x!(KI45CZ*%4*}*gd-)2a}Ok<%(91Wu~<_uv^SCwiZA2PTvOZ|%CQoj+aD8@eXu~zfa4%Cc37sI&tV(s(zO|T0Tk#S*|fV8B!xcQ8zg=)og8#{;V9HnpkF$kNpelv|O+Puf@Uvn6pZrc`_vg^J^_a~RV*N*z&6tW!+&5!LG!nn>ogc|*8Z=Z-M+kB*t?({K7k@@3ZVD!#$?1V%*9fSw<mO~`%bQr%rcA0%qHboiI$XtnyDBO_|_B;~lRGpKm(3T3J{@XC7{~d0~;o`xWlwD92ku;-=IaMz*I?VH7AN|abM$`OEp3E|%sn3j26wh>u@mRRRolvVr%CywKVw5vRu?r(&FRi%2vQ#qXFWpW_mv#8J7?o@Hx?+?^W#nWk^P)cVyG4{MiB6Qyq;y^rl{GDpj`9zBFq}%A^PConQ@sgBW4UZBBENghYnDt(i8}c7U$dt$j1t$H4>jFG3WZ~WDpAfxG1k<`m=yi!oOqC`EQ>PB_4$05lxBTCpT;(gs;G<NbAoc(Us+fuj_z94ir2(gsLtb9kx9bQ6P;XAR#a_}m>Bxh21<t$s#0<E<3q2_iEc(1=rUQZkVew&wTV8WG&egf4LQf6Pm1zPl{&LCF%@x8(M$J%3TX@mPDNSK4Dpo3nXp+DH!Er-e&1rM=ZtE^D2(c4nTUPb2aT9&I2z7HUm1I$JD2}ljFK1nlk#6WM~^GjLwxY@E`PrmrF`r7?KV?9_ujq24nEk5&cGpj<+m%|9($j{omc$(*ATqo5;VPXD15;1dmBeD3`Z?0qcP8H9_7pshgs%_jMhXr8Prsf$l-esGF%yXPiCY55IDf#CrfYn9^1kgGgLTWkX&Ev2w(JnP}}8W$Q>Pgjp1%<OMZ_dw{IE#Yp!{AW~4E;>m;dzof=P(hE5_D>U9j4U9vYfkVs!wcH?(ZT|4L}p>@1dFWBa7zS|1)@yvYGss6+W1{FvVHb{~Mh6)D?$pR@u<suf@xejhD1DNMQ0u*P)OiVmd<jLqrzm~r_!JMqv$BGP|2?NEttpJ5xC@S1S#)`!{3ib-O1xJUCQsQ2sqHrN%6?Vd-9f)=wLm9?qBV)v*awK_XGbx0F+O!s-g=BtLS^CtQ$u6ddYCa+|K!i>%EXnTm_1Iz^)V;e)%ta_sE>2B@MW91PdLVHC1CaqFK7!N$DFfaN>jEB_79atTMS~kSw;vn$<JVY56IB~`WF%IT{!8cwGMEC;9wD*p%NygyT@8icy2r}%d1iocGA$lFxPakjhYppC3m6_;sB=ES`+-A<n3Ace%9<f4EAIcyY+f`GnKO19I#GpFW5{&O97|40Y;sc7aw0jtqM6ya2%Ezg`^)Fgc{`kUm~f=fJJA5Z?>1kHuODok`R@nSV!}RmTmF9t+vOuv=S}}L(<oOyhP_4JiDA#zU-NEzY@<`<g8MW8se)9|j=w6o0wG)oFR)m5-P8W8500sf&qQD4zsi#q{j@=kz6|B6+{fDy?8hV}pY-V1MONq4J4=-t-R&y>Wm0gTyQ3{$R^-cyMN1J2Xk#N&=}>y2>S5<T%j3QsgtOmBfo9Q_0*#N!AX}LaY+uB3d&|(fx>Xw*2#x75jQ?V1eU=d!vB?Hm^xe10-}<0O<U+&XF=@mm<r_;#+1Lcfhye4nh&isN45SEXAVzvkOqM3MYSE1<n;|Naq>HjJFjwSfuFE!4FC8sILpUgj;kS!H_Q-9HC?KdincCWv!8(!TsdPN-35@#iPonEb*?i($pL85xCPm^UEEkF?5*`nRvN|Tk4qYL?>tt3ogjVBT@)bt-;_h}na8>Htea>^^i9tgJ3ltJER4!CNXpzgXndn4lbRr_uqfR?)wZl)jCX6W(Nsw|eX)+0khae&bVop|F@LC#Tb8UOBY{Rr1x8JsjB1v-mQMqJC_426dM#H|XyONc)SH)uUddEm4dSImT>Qf&4f9DBq{4_>N#I)mLa+?*uQB|a(|Bgj2h4RfW$IQ(#zen_+vxG9*m&9@BaluadQYeywF(b90<Dn*1F<mF*re!BQ)^hc4Wa@}Dg26BxRh4v1N;(m0bhxcI8_8iTa5Y%nNtUaTA%#FGK!O7R;KbrWK{N;u)MbH~c(L(CA~EJ^Q5uHfE(}b?EQq{nl|?N}R424??L_aNgD=~)i_qP6{Qi#345j<sxV@{ZzwFv+Wy}wT_IV2jt)Ox;C5bT;lSz?px4ou}!XnDdFxkc4)ltu<!=X5wjwE%eAs`#p`r57G^(yAn+X4)z8&5?<HzA8`6lKaNo!G?OQWAgBm|`*~8<`I1<AQ_8RVBf}WEl#aU!u!pmp6LZ>aV}oSwqR}Of_;lKco=Z-WxUgWSVH2+_K}&+)N6^c7~WCRHLx+##G7M))N!t?eS96B%*LdSr!UoJ(gKn+V8n~Ybke|Fkx%O*C-&imq`iLE`RN90}vf%W|Ri9I;bSr=(QRF0001!KmZsXCKL(8@n|@jC0U&62lT;6RLsvL)KDp$sc4LX8EA|$L}&m2MgTzq0KP=!q4QmgItu$t(K|%zTa*MiOHRsc$UP;^MZcy#Tle-i!{g<yoKC;@P<i4~`~+WU#h7w&&`n%bTcmeo;Y(0Is7FmhZEqVo(x`i}fW8jkK+ZCq3;*2!y!hKC&1>aZz>4e@fNBv!9rbb)YBU&RZjvbF)>rkrx%vpC|09WN`%UU-u%Gs?meU9%u6#_NL(&>h>!ddq@^s<J=(WF@RK!e7HxtAbTtAm&@;ZP(Fifx%{o6^qSVscXV+<khNok=-u@japs4iw+ltMZa1VT-6`kihf<|WzB)$Vd#Ri8-OVJ8HB%p}#lbh5WD`%AJ-gTGclQj(~%&!LxLRU{?P$f4KO6?Ck>`cyg0B3!ZfY6>+BTI_=j5UR6#wa#*BAqwF^WHXm!J$c~9uUfwv4RSn7W{a`qRTrAF`g;#cdBA%b1*a>7m4yZV8#}0v9SmXQvg%8&S__eYRInJQ-^}$+n<i>BG~2uL3sy5`#xUKqS(;;Xj+Y)&+tGJaNPaaD74dLFq4Af90u;1PP%sppEN8TGBctj%!*W!$O$VjKfLV*!{O&De3c*g`C7G~Yq3~Rpp|k*Z5LOiSDk<8-02ysA1((Vo^&P4t#UAidmQm}_7Q}4<k;~*w^KANIY4nR_0ZCrRnHaK6o=z;@=ptrYyCyv%&#6guDZmK0qEs{9?%7eT;cxBxl|!v^Fu~l1k-=Tz#aNN7F=?*cm3TTQ_z^_|+|}w3yyOlgB9?+_O)7|{5>L7<cn|%#B4Qig&JdlAjdR;@bwqF6gnttQCxkO-uHx`LmCF#X;#$t+WsT`dXQcJwnXl~mic;CF2-NTSYmVJd^SIH)SLd#0$qHrt_y-H$;gC}8jZ=yYi@YJ}hOri%S9k;2(LjX_W9`+0f?7<^8HTQpS3R#E*eTx^J^@tRU(Gg&0<;J!dKVq5tp?o>o*)TU2;EKL{e;*Sl?@$=9I0OMNxkZb+-6*QDxxZz1pgS|KgMonudOxmEaP;4k-Z|MV2&o5PDc8a-z;8NH1G_$^QdHO3`3rTU=8Z~DS7%U6_XMoWAN9~vak*(C)6yKT4IBq8!Qi1CJvKTGQmo$uS!akEUA(tk2p`O*P%nhUL;6oLJ&PM8af85sDJ8V(#ex44O=NW!LP6OX8t;vCx0S9Hjh8HuvJnYH{tRz2C>U#93L;iys2Fabcw4I2$jY@x@A*$wa>z1e>a0+%VAEWBd9<&sHkS63~0P~;7C1nty70Mo8)YI^?CUDgYeV7SHJYQ6-$(2jqL~5KZaufy+4;8fXxGPI}NB2rSR&Pcl~Q2TtZz%&a<Qvd#JwvI!vPS+?VdmfHr0FYFVmZ3;?!6*$n}3e|#he(Ah;MtJJHpn{So{2K%J%ypSi-4{1m%<Zm@ikwcT66@>>FXHoK3)JV&swD<0iBp`G|)1{aleD+9Xa}zRp*lbJ4))lOCHq})X#o$AW&e-R0?X}jrD^ys&hRAq@J4}{OSLuMh^fadhW`ctI6*+2@v@n-!DGZ!%e278F2eb2^^=B_!Y@6beel^$JP|QhFD}*Vw6dGZSqp=tgc0@&1nVDgL0l<#PB-O2vDsF0K%3lsW%#Fh|+l_nOOgAAN>JQ`37(<R?mnQ1at+3rPKW;9~bT(W78`0dW@b@TW@J{g%gPaTZG>|*YSM$+di>}it1XB90fv&7i+cx%BoI=}Rj}o-gIRvC6vW(v8A4}+ox>0M9snVs>3niQ`MOiI~e|5kK91eI`*>Ja`CQib8G+J+^l4u=t6LDuyHm@iQJeH(t6#9vPF;}T`;~BO~W5SB8mqlrMV~r&(NRoZo<YV07Dy|~<te`i$D#5tlIH4U&xkA}@2QUSgVI&PQ#{jG$lGCa34tPp?FLliESr$;-M&IPn;CZI3vi|*0O|J+Q1XBuz996QKfg@1~j{b?mLU3qAW0*5~Mot<Gz)`PWq>?;f0uy<%fVwdWZ9rI{ONWpJL*dPb{lm%8$>l6oC2w-Az};yD3(fdK-3Gxo8ZPN#^`!md1lpHK%|y25L*T85D;`uCQZ|F8R^o}sJ9)gl{9~PUc?TeNvQpE&s;!6>;jLb5fMQR?wgnKC&)C3PVuj;I&&N?}46ZZ&(j+;52^KX&8WLN?Z!WYan@_7-PGDn3v6+m4eerT-iPKj_0L(mqS@eR=m}m3J*EUi?l8A)H*j5n&h1&--Pvzh8iqGHUf}AV}aAWOCS<iFqq?W?|6MI-K|Kt(K9p{a(MzY$~wJ*p!u38D!g<@ZGg@+y@eq$JKd~_ztyYS$5Cc1QPoI9Cvfp>CT+nQ<Kv8T_#)6w(+p);*Fvb^Q2(?6r4o1Ho7Mm=+mTWZ9Rq9JLs7ajQqXI4r3xKe`V!&MoYt#qqF+#N&xs@2jzOZhJobQskOC8FMrG~0o+`~AOsA|>LwXQE1;!dND$KDN086U=EGpiAyzcVP6rTsrB86)1WgH0)t3uGrz!QI)vx&GG`suj|9WEhv3({?2)|bHy99p79xP(!Fc9is;RA;pm=McX)AMbWfH@A0kL92WZQP^SghrNuTDD#D3K52}dF4iT4AFQ3`}zoYE!i#z-=~g{*EVmtgt<)pjI7cNwB=!g6k)ry)v#KU+alv0%uXj+*18=i86k#l%PGa(}oN4D4lkbAnTzwE1+I%;Y2i3>Xq+o-Xd`C8FwE6!a3?$cj;L;$SpNp(UiQQhw`Iqy>l4?K(|i*$r!!WH-+z;8{2k&n&$=b1L<M(Di~Cq44&Y!;m0#p(n%4AA?-E=8WX*vQp2lNYnI0%Zkiw!ljK+UReV8$;@vFNoWJumQA||-90F-aVylu;v<sR6{w&!qo#+M*oIQR#KguXv-T2OKNi>BzHT0ywP;`GpaUqjKtyMxer=!gXGGg^2g5fVPa#YD<e1SP61Nqismz4-fpZUO_<qp#p|~fmv1)Qy@y`9|TGr%cFUFX<fJ$8b=Ygree`8Xzz$FfaJtUs;6$+&r!h1IYIERSOtQxF<c_a2EPg$g~;+Yv`Z!I_ypqg*jTV2Y-cf&fgPxJ~&VVV(LJ;av-Wo)*K$8=7OHELvUrRm*BB}sj3#iEJi@|^Y?U037%dsn@>J~Sz>cvj00gcC&{>p&9LaB-kg`Y%P!jR0JrB0(-gSDpHhQY)Vrh+c)(Vs95abz5~<l#WE9c+uhWJ7$VW0`ix{+uf3NAV#wxSgAMO=7%NdRN2aqg}f_>Kv453(m;ol4(axg&2J&yIqc+Q-U$e14X3~m3s5&6t??&M>2YuDD>T@COPXpJSp-xZZ{qz=kbY}OYf~uY%Yjr}O=fI&dY)m{s9}jkTzmUV@{%E~Nxvk6UoSDt<1?5=%VGz><OtGBhPMwlxm$@dk#2#b@)Ht%L*-j?LWiVQ5}Yg?%7`)>;~;4_5TWB^dX@x`#h#2Mw&f%xW4dazQ+2@<_;tA7H0A9`^ZVz=vQX4ziecRFS<N!=JPZaE2pPnKVmbq^Ka8|$3&<5(@HF&`3xPkxIhjn%CB~%=wdC<rW`>fzfS;hY1sp5xcW-mm*ih_sBB)>tQ2I1qTBa)_BOM>g1}Wc(rUdI>#Hz4t9e~^~ewPaEMth~;;KKtcS|R;p=>A65_Ji`S5R9@_S>79xXRzXvfc4O)=P8L3G~8Tj_u-Lpr;R(i3XKqx-Jia*g_BaeEa3r-Skity&q+BgKrOH10MMHz=fctR&l|qT&?gE_-P#Bd+w$V**u}j8Qo5ugb~Mt>EEZ168@eAyLYCkx(1V{8t&aoD@H2?-=A=>v9)Jqu4WHz7lLnw?<pEq3LD*_n4!*;UDqW1XwmCInii63O48@~i5{xRW<PxVYQHKuBv4QggG6cKpsko5Ajcs00vTf({w%v_(fDj8lj~PZ7kjouaVqAYi%)CwwKJ>Y7QyX;^Xz&^80ZfH!@MV69*0%gW#dgZ(;`$i!)iz-8nX1@lma*&t7V{It3>6phG3!VD`QPwlYGf<wZuuoFu?We`_X=?6Eou^?{K;#dH21jaGsR6eUfBR+f)ME27~eRdVssVOtJ8n5!2e_})TM0r$+;j5XJCrzM+zo(Ie`%O$!4fxDFJEK`~ytHOIKo?!q=7Y=jO_szFt+XfNq6c0us9{9s;l4gkd=U!O_n;cdw3Lsx>Za%`)N2_1e8swb^z%+B(-)IO;63fY0|8L%>1hBdlri%Os>rQSs$!o8Ie+xUsd_A~p@X3MVUVp(C?e_e2$wJyDghzgWvZjeO1I7e`rsA|NGqVsARzj^v>slV#;}EXBju!OJzC6guUkI(#suf)FiEckc1WC;`@+pE1Fi&rsIVN2Unb)k0X>210S`)lmp5#Em>I=f444KSd?G|KiyaIz>c6_`;&nT&Fj(xsO|6SiE=Ze{Wh&{Y&@xfv!|#bj?HS0a!mXGt0XF!a-&dmQ72M<Pb0;O_3MgOluTo`&<)|!+TIJVo;oQ5U{7Q1+p=fp>zx8WPG6hBLv%%Z9Ms4jcc}Vz=KZuLhsA)6$ud*EQVmLT*UIV&|iJ$74WB(fdq@;tw)gUfzRURgqI@)j8wC0?!tjqOYU)s1eS0!sdrRWfrqHt5mVX!W|*uI0eV3r-Q+rsXX#4JI`R!x9>ZDf<Xd@;tpr(Mkqj>1oOpzrvQBJ#B$*Z<#_?NMXUY(H1?f3_AdtEax6;K#61E;9lQ<C5_Ri>%^-xiLa&Pa+gQSmGv55V_%o`L~4sdtdNe^uVynzsNDI%XRss~A74uLkM*pPFiCHbB?z1PgmD_U3yXVOas3K#%1HIVRdQreKy7Y=LYd!&871sv;H(Oo_#I9lQioFIhiMWr6fZ(N;QbJEa<ZF_T3=3ppQ)#*V>ty<PaaeW<`v=>1FEa(wc#ari}gRSJ6j9Jng(Gfto)R-+cwR8y?*-QbhLxsnnB0S>`K>}EpQ{KlI;o>{KWDEwS?uhWkct*1zI`3pVupcn12))AF*m3|1@fHquy~y#^YJPw|MIgZo9DD4T>e4(uSTGa;DNDb1be5m?l!NLg41qY5I`g%J2_9(Y&@SOwD1*0PsK2^vkJqtwqGu~ruA>COL2#n;A31?8$bG2v1WSg?W{$mZ0BXQe<TJv^s!7v;-UNEc2T(%Pw=^;L^Nb=|)(qmS;?ySCRu}m+a}Wi|iz`1};6Sqj^=Dutt&xXz>!p?P1%|R&Q6F5Xg{tX!{lUQ&k5B8+@~K`ghc73)GuEv$eOk1d_U(lyBFi6;XbzzZC$+ZGBufNDvNeW<VaY$C%*M>AA|P7?8Q}auJE>pb#v_0m2f>nWzfhPhyi4JFh1if)FP$ZCz8CuenQfVr?dfkr{SLdvNC*aQa|`>hMV9BAd*<MIUl)LO;yzUMtE$EwGdE$Gx|+~LlbwWbrm!evFoiXA{7)Wo=^#ZnZXp(9Jc%;zvSg2I$cveW=!>pi7Fkg##6=EF0)Mu%v)d{GqM0pe?@rhf-6lv;k=AW1NYMqmL!}JCj!UAU01ix9lBJy#L=cdockUVv-T_i{`fZ<;=%_M1QtqFm<eE3FZQ8O!@1-Kso>ddrx!N3{fkP$P<of)vtYInD!JxbtL$ze>geA~1J{pWfddZIJA4uP-!J+>aexQ$|-_7IJJnN9grA=@+z+wooXXT|xKn2TgF<&!&$nzKD<_PMHt64_^^hTdHppKQgvOk<3RP0|_b|N54s)P*kB=&%$3{CaER{;ZWMZsaEvx<x}8-n=3?rxKe3V`9!(74|sHX+-j7Q4qH0H#ohgl|IC7)_m#a!+8LkiZ@pTW->^oXSnCzKwXIS*D;LPI4tVuiq70URNQy_Hk@w+hV_;gKT^|<9Tceou_tfFO0^Xui!LSNF~MW)fpZ=7!lH{8_0tc&l;jKA;yYoQoA^<QZ>LoXC*%^ey@hOmTJ{Ji1`FqHIWfCXXNU=RttE4^H1RX@C0-QY=D+=9~L&Fj%uf32OD4<y}wm=Xd4H(E?z)MDPIb#d{6R*mPdXbaOp_ytZwYo!CniwnKVb9n=aYM;A66_D!H2YI4o8J9xesPW|G<lBZLPOe>YaVWTg6pDh|y7Qw1$_Wl`RpGsz^Nj!ED3&;3HZkE+^dAlGbTOs==)TN>&!xf2a1@_#g;$g9vY<$YhP{{U)))g6;V8VQ(H@BEAl#t!<$W!zQQc$_d)k8|h|S%s;2$L}4YW;Q%n5(sNVYN|sn)`Lp=-Uiuc#Y7JMy$e6`8L3w3&ru^UUI70=-J2+t5WL|Ib#P;)Lr%+aEKk0pB!d;8qH3t946br3@tRf&;rAkYNvYjjc$`(|aVtl04DdBBK8-koFF?bKy<6_bK-o*WMh1TyYN0yV-@Nxn>}|}s0d8FdmSSmfcEMa4zTwOpvaq}ec@?gi3F0K42>$e)Ztw_RLdFA{uj&g=bzL=+Ej@?uAh{e9?RRJjC1>^_h}8g^%2Y8J79`FuHTt0v{FKD_;r~FmhDxm+6=aF)jmvjFyvEpSFf7)deJPzmb+4iqT$b;lyoCc*s{`ltOQvX4-;S`atDXASSU^BYQwQKU>{|C@b8hUa6j%L0IbuE`P&P%D0KLO=%!QH$FSFbvm=b_3mejxKmN2XXqUXE<;=nRvN=v@c8H-cyq%<qR*ONyy^_xQJcyuhjZK7)O@{7YZh<+#sEkFCqBoankE$FdQvAVQlAgalVm3a7l(X15t7@F_!LyWw_$XN3V=Td+SivKEXvuW-ELTF%W$%JB0Q`&jCTmutpoHOy|<@mb|h|H=J^%672Rwq<NVx^if+Pp#c*d>3}cxRsn3Zsbz`cE{dgJ*Qh3bTzSXO<)!$8i1ZmOO$$#%q#rLk(8Jg(ioA^z2B8D&A-sJJJQ^QqlU?kyMfe`l@ncE^TXBI$j<hyTni$ji(CmrT40+<bp>Q&DmKV5uU0A&eSEr?5=IfL*59WW(r-eqFM7iI{{%+kWARItKN*WsAFNVRWd5>A@o?!B$`pAaK2OKR5D&HAArGEiAomoH*6`bs!!Bz<7$q6L?L>|#_!O?tpH#INjyQNqJcM)l(||2Q_vbEroktdk^kj3dd}-1czY2Az$D}n#`+Io-BZUsDJUUrpx;!+HPq0~6R9_#4lDlhP2$Tlwx^*j5Ktijj-qE`KdoeS#uY4QmbAm}aVrADO%?h!U!Hr0N+6R!Tb%<hc_}zT{J?*kuBKkpQss34lPI)+%VPvO>jx0wm-$hV`^f0c#u?w{t+#DUs~cnn!;s5{42^^BJ5PgXOUR{YX7a%QMnp`oy(gfBm`Ay~v(zL9%GNK(=54X7gI{q4rJ|yLYid^(q5(Q2-%A~mpvF8sPL2-+4nr$McmN0y_vW+oIr2qqC8EW&^Z`P5lk&fj%^^K1sLXQ{;Y}(nScDjFQsG1xdV{zR1RbYu5G7i5p1H0_x7=#hCPpL4rMy2Jq2DiBpg5-4z@@~aIxg}uPC00@9M=&+3Qh?RhnDy^5G%PQ@5$<%a+o1$mNA18i6Y@wBD;fnwoMp!tuW?lCeb(**O00+oHf4nZsVjAGS-z}sY56<EF&L$)G?YHMLg`p@L4&E`h<_qbhm{jNlXz+*5Xk)s&SU1Q$zo`%-7V}I)Vvx$CVOh0{>}v<pQ17$}iDKO8ox?x?ozNg13xel$?XCz&)0#)j#StClpg{8_X9`jo+mDNrku5$PC$MhE#ol9ax$D;!BJVuYPFBXo;z*ZH<^vx(RyOh12+s8nO<AZX4v-_AS+%9ifaH0=lbufLmTQoc9AIE2!tobjjzTMl@{bfr>l)5G0of@>zzEIy3|~3b{iCT3ht%$0716S}l^PM^l_&tK#j%b<p?eZ*<AHXpzN1iA9#0_lf~8KLbUR*I@&>RR#u5do~dPOebWoD(ia_kkHD7b`bR(V{i!lAeoyG+Ofpa6nsUUzh$Y)DOudpvl`kz;K}lsCRuG7IZa_m1=C)zHtEdEC;oE=SONYzLt25$In6wnuxM~TBkiM*+t7c+^}XkodKPGYwo)^~<1MwBMdEwkTCV}<tI64LXn!ldA!O&#aZq6)N2~sq01Bme`2=ZwFc^;ec6P{(cR082JDoNJ@)$E!Jy~HR3aPV*Ed&lNGtw_4jXv@sTy1Q4fBhfUDeplRBI1~4lQsD=(+vYzH*Kxi?h4c(0eOy#FP37sR2R<ruVf7gb!@cj%Nyu#m3x_XYywR%gHMAzaO8K{AI$>Vs=Zg1n-w+i0yEsru3;`L!n<&{V>MuBg#XvDkv^YW!_opE&rNE*V=Nnf$~LwC$!~2(g~XtXL(+259gs7Bwrdh!$d$ATK*MiX;f4H>uziym-46Lt9yFa^W3<~s?nTr8g2Oxo(CbTt)5M+Jis1K+J^Q|js$-sgf@@z?_CadBIM?yI(=08PPrmT$OKa17OGy1%$N~5ujIby#AAr8ZDe|1|PE&Rjb`HTb&8pAv_Re9obsO=FgV9Q<6vjn_*pb-&B}t`cQEWmI6Q@-KEcSw7qQr!=f9j6G$$2EkNR>=FoN?5c1pcPej7ZM$AnZ3NurUyUVeX@hN=Y-Y+-d*w`IpSJB-iC(zQb@*nvJKW7@|vhA@77z2|E@7ab(PnjYBLgeWkS8MnG@<P}X2BT%_C<wh<LZx`aR^0ZVwVjor=Tsp5gXs()u`L{%@pL?zdE_9S+g`*U%dp_$lL@S&KVMTC9mq<%711gnK8t3sw|DN*o+F!#Hy`5horyf|J|zuG>y&TDv0q=196dGV<V)rBz*zp;Q6fQBPB!XP%p*a$BG$h|=p7_t|l+0xOOcN!fEYnB7VN{-S)l@D-NRI&j^>PBZ{7)C`E;%STlyNigdf&~2Uh<Lt8$QY(L59$vNwJ`_lL#z&!4H%jAq9ZY;fIJ0Achw>u;(i>=KftlaJqq~(B9{z$B^eLtxL=F1B8B&O@)F>URa$@`t|$;k6bqbMesS;~g%+%YX0&Sq^_WGjBI!W<9pfZvD96mrmzYJygg~56sYAbasfrc^qajC+BLeUe*S(UMG~>E6+5G32L~7mEiz+7GBp=2RfI8(Dq6Prs;qn_7q7`elI;4(vbr#?$k&)LjjFi@@ag9hdlPQ|oY|LdcB$#Qds(Z0(1?nagU`nLPH#7566BL9*ve?C)oEW)`v=iGm`)L2~?cJ$J+BeisWwWI)RtI9NNbSg7yILy|mMa^RcvYw*Gw00QYNUs5>XdlquoP_@oRp0D?h6X!5q(iVQJ}5w@V;>6L2Vcu39UXS9H_%>Ub6lS6dSX1*ykXdcGMu(Wch&^rMwU)1pkmK@0Fv{lyCC8w(@%l3CG`kRb`JVAb(sF-NbMS30F#x^>jcY5t=7|N>)&+HWH`Cf<MsXUMM~w@HSJTB{p338l!$O&ah_%Xoex<>dK~5z1u<b>>|7W9bGE6#dMz01cE1jGqB~{ws=u`>TeDMQ89IHf*=`9LPyMC6)QJ?^m{J?tk5cs)x!Uo6IT!@4Tl!>3cHh#G7aF(BLg<q(Pg5~j536EDg!Zt_^91D?YV*c5Gu>TGYxL?CW+Q5i~~Lj&WlV5G|_H6u?0M$%VsJdR0xg1%*wg2Lnhv0Fq$ZP+(cK2L26X4$*;rFcb&soEgGJl>%}0HkL=mK6PdZJK`OP^bZ8mOHUU*`6~mqxLwO)lkd*S7&HbLb|Ag=vC1K#sKQDaWDyX_o>VMxy>%weT+22P*ObxjJ6xlDYvxNo-i|+k?<+=LB<HSxMwRZf8oRY$uvz_`e3dx0$PG}cc4B}+oO0sKYE=^)9zp<2QZf_DQklw_kz%;erGB9!Xq!AB5a2|vf*1EuxnFR?nY?;sthYb|~1<djQ3?ChoJKK`-)6X&{r+rPkkDylpzi6L_@ONgza|VYPLH_F&*1_Uqez2Eho+oJ}`UMvL%C>?eqamd)>?fSDq>^4U(-T3f5}r{?SMvaI{&6V*ORj913{bPd`qv3C8wY+xEI=w{65we95`XNd48!X9&1nrva0x`A=s?w6<Yv5E1P~<;DP6jhLOMJiTzqxjrMWjP@#+GFvyDb<s14YrcK$JtjfwPsx>y3t6(meoTWXP@YYW0@q(4n-I58LZXv)8G$J`Q63bxR*i<6(^lf{cEl!l4wmk5TG-3>)m<n_6zaZOl0Nq^t(fD@Z0=sW=B(HAQRtzMz=#>_r6X@L|q#Z=p8o5F?Bsxh~<JCxU+e^dOx>h~Z<Q}e=Zgv^%0r66OCydTb)(F-v#To=i0B7IgFZl`ias1}c}$i~X>8Pp%%hYtnc_i81F8o=gC?#|z9a$OSIQZFxXrOID{vS=gEU+FNCf{zTMw1lA_;A7(J*Hf^MypeUH2x@C-8?z}nX*ZA+3j!<j0Tlg4hp~|If4mls8+7ff#c%r^=XM>bn>>xCGz|G55AVYTNzO7Oq$T;Lemg*~#6$*9o<$l)5hf%s_-o57ONtt)3U8!@P}^?s+2`nG%m~Ij|6cLZ(8s(zav5QLSM?@D%Lz#FdXaH*iS92ujn^2c;&Rq15};q)y|W&tzkY{Ut(5@VCoHfMEvuMvGG>7t5~giU#}H+S<Fzk0=u@Xe1l))hlqxrzjxwB19CFA04^}~5ZVLkhsPQWZnIZj~X=pCqaQ?Bw*~k<CdzYS4by>uh;45^B<Ch%j*1_9sU0)mZc~^$aBU~_ma#VI)sHhSdpbklknUmv-u6PATE~8&%5Y@PYY8Sb2GddavUyBg~QRoHV<c(q}4z#yh@O?(QRF8^76SHKXp--a_GVrtrsQ4Lz-#WkD{a53767e<qmK10Y(wLpOrsvjhEJ>*d;TmXeV*?XNF+;f8krP}KsT{NBXyxgmPjU3sTut~3zN!p`xxZB4s!zT(s;U@J>DY_6_gA1-!kTZ1a%Kdxo+T`J&+0_LzwEUrPedIuun~Xnsw@>oy{7C-(T9l2049UO`s@79kotrDn<&OT?u7S)xy}`|E5>Dip@FB1+`tA)8K+$oS1%sa6?4U@oj2a7^&=i*sV~!W#vMQa+6}sIPv;HBturL8wI_``zQ$3km>R7-4+5`c9CFn4sSVq>gW;B}rE_c&uCdblo|xhB-C@ubVmA98+RB4I_wg2M+`R(XxYz<98>R66iiLBs>|@KQ{Kg!!!HYG3s>WqjHgXTk#xai+HBAU()!Infp*%QP4k-&uuTAtiP1ZwHHl1E>8_(4_<XSy9L0&BKHZpf>L_qa>Ip5w^$AAO4rXGvuoP#Vy*MqpoZw8>D&KS46zaQ2X?NSG<Q=#e7f%UHwwF0xugYGcQSczc*Z>RG^+sxifK++?oO8}k+#a~G#tCB>hq+x8J!#i3FccvoUIeDK8vkyx5n=I-p8IYaTZ*DgKMe}TgF}M!fQ|ql$%N2^{a>()SvAv!n*zK^sy{vMkCMam42HRp@{!)nFF`6fa(h@Hh0P#ybKi>S^0KE@M=}~Z3dOWhFz=eZm=u!kJS2}<d0ZMej!UtrwCmxm`-~{F+shJ?KgE1aRc-Mj{O0Y<XdMPY>0DBH0zrM|juS5R3GK|}x)WH}hD0nZ~OYNeRssqglPlQXHV*bUHN?^r+-CYxzDxaFn=W<tar5Zb_r9(BCiPHFeyrS08i7;u{f3g+5Bxm;bhZ2Pr3iJIr?>6%bcA9nY$<*f{CjQfNsMx7P)NL`cpE{^_jy;L+*j<{&(nFW?y|c78Ih<>68qN>PGCe;M<%QGud^!!m5S`+q5_H*vPsKk}RSE;U6t>mTr7l6i|6fj$NPPeCs<YHI2zcxyP2@hXcsqq^9&$_>`skNj+Izzt@?S1xh{zL8Z_Pj3c?!k##19NVl-Y$y)j=^tqIXgsQ-CiWS7Bc0#Jzc_c$%IxyqW*51_<iwk`6b{v!k`w)^d4>ZcrZfqN#kH^nf@Sy28*A$uYC`VC^2CX4qI~qGzAnq7G=8GnQz!_hJ=|jTlokD*|hCt;20FrUr+evJ*@b^i;1Zr4|e(Cn!6jqY@3Crr{EDwRZ^7?|S586dM-XjG*2SyC9LQ#H(&B+(8iICyzzStY~2J5^NGSO*0i@+UGCC3LZD@TgZAyCu9$z8$Dm#LJo*h$MO$_#fRXt%^+c$zg8&FGmOlrFStrK{6qsqJs`EDma$Oim}v@9v9|u?+Tg5(gUzIalIzOCmW~PExl#C8bF&>@)?6%UVTln}uJ^MH9!b;1Fm&Gn&8CFBTZ;%%RnG0zdLhUZV?ji&rgu&z*=?aanT8`u6sgFBm$agPGR;9fMbp2YB0`R$Ol$S{J#Tv8a|0^WdBsHhSkPp`^A{?_)l}Lks!WMvm5EDwfzhrd!nz}G(((=dvFMvekG|JmvO{mXSyaN3B;{&m_@3*UNMq;1EdF2LolnKBxf(zXU)YJX%}mJ=Q!DDjjgcn(bm&>hWChf3mHN*?nqn|vB`e_DNOfttdX}L<(VeeHw`RL1joyRT$P~@D1FUqIr^5B*V53z!WsaaJu?+v#;&NxK;<IhP2EQ3Shkp2Fq?G}@C8O*Vl9@DmYyv_fm<v?TP_5qn(MUs=gFbq;2TB?WokBCp;c<YzNngdE;g~fS;I~-LW5;}}nq7Cx8!o~>rvwISjf0Jg6*A?&wP}${aYW`3X%+{+(ToK_Gosd7*-H@f-AFXOi%m|9Vys*?Fob`<m%KaVn6=hV!A!UvrB{wAiq^`b&XyYj<NM3>v2Ei&stIznji;yXDU6&ktS=mEn#eUp5EudEt`E<FiHwQI6%Y@_KNB{TKgPbvJpKXmNBH4xBcVRes-=g!LJk`HhTssAYv9PTLXaC8QI9U18UUT>O9<Orvvf3;yHO2+@55z{nuTU=NC-|VUk4L?GczxPybam%Ad@ka!=|Q=7TyH_X6n#L5=pW{HZ6(i-%}OuigBt{H00O5SLopu%4b8$tZkoM563tNl)gEaL5Mk3B8sGEo7^3s7?RA0pMOEj*|9rE_>zT!eT2jon{@UKTijXXCH5y*NwzBHCLsY;`i{N$IF&9tMjgq43#_{fD%dL!9h0kAhJmf_;cZ1yTFSo_l=3u<hWt8weD;k@Rfj8Bek(zNTW5f&hQO(kdU2QC_qRA8sdw2ct{U5FV+GimPpO?7-TXRKr^%0*lMYl!GdCo@m2qq>NZs{e5m}g7JI5U)BEgQ~O*9xD;wJ2$y?k-iQ)`n>3F8pb{7IEDnpEcaFfiy3%0r*Z{ABRiF%LIl_1C>6<RbCStvxx9IOJ$%1~*@%knN{S7D;>bqpjp=4$7icUAjkXe%fjrNgX#=5Sq~+j_=KgrkzKRfGj(e6jNz-io@}<)X7wdQYN-kBKIJoLAF$4P=%&=c^)3lE$Fg&C~VL{LX$y~=}zoOlX@q6a|#v7dr%a*STPH#8w8US5_fdzj0cIMODt{g$u5@K`&Jo-LbAsIXCdXIT%{#PB^VPNPMEQIK<?lP<az1SMc!!jP8a-n6X+?Y3#Rj(cxNQmM~lA?SziqMy^#q3W@A1mvsN7BG<Awpc)o4W@Echn-=|3VTeZ;UDQfSAeNZ=iD1UN&KEmWrI-Q7aO|ZKR5t62Ox;Q!C(6^xl#1^74@uTk3)x%J>_?CK#@(Gb1lN0z!VKy>kYKQ1XrQ~m-ZYFBh<(qCnnx;u(@*@zk4TY|TEr_kHV?2xTnO`Q-fqu~0gU5*j3%Uka7}V(dlbP9)ETs@SntIEpHJI0E0w*f)n2*XRlN?pp7XiR3&!Iz}*~(%w#d;tTP<Sd8Zzhqfo&)zR^}Itok$}qAECK9vnaa_^-$s8pnS`#ySx2pj?YD4Mt~cR>R#7O_ep+&JlO%<>KEj>{atSAUm=^!P@xq3vKu9Fv`L+zAj|D@pUlF?63b4NOO<yo9=Z;_!9B)DuypkX-^Y_=;^aV6`@7$fJ?;W=NLVT#vs<@nTdF3bJi@mQIMR7dyCqN1+kUy6L0XTe61_&EH%?=>uLSG0Hmv-Y*F2|&TTr=IGQJ6FCW6&7Z5!i!i4dMJhwStAB^HV06FS=nn1&`LyuIWnN&c*AXwEWfLKYhEQn9~lrmB24@YA4Z3M0n3Dy*Qr}_cK2R;s~8>AIGX$q+kzNk$0K~siuW!-E|cD;t?)QjQOfj$@9jr!6B8z`QGc1i$R53$jb)u=fZQHl66T6osp>F^uN#`)OSmzX=2F`$xn9gTc1SVYAYJZuUWSKso7#mB$|l1d3G@$QpgM7lLwu&{}9a0uoH<bIz0F~At4Wad;3m8%}!y9F%&Jgu<{g*;}e%uSW_(Bf4v4Hmr~3S@36AC4ql*eWn~5!7cfjVSjo+KYP%|KY!du@k5f@fZ`z?!7wD~&IG-!uh)|l<Ng`Na$M`N}>mr4ZtDqEC);N0ww9^(MDM#iBfWI&8D#hdpm`Sw~QtJ*|rT6omgRm5Gq#&obWTP3pO26ehJ20__5}x`a(P)Si*-&LRp=?HOTA=TAF8oyUlFN!esX4=%Egqv6L}9`EDv+lyAB_w98r|q@w^#E3+#6N8)J-{RQGU@KM|VD@-@)BvDjEh#pk8gb${jMJnGi^1L!84n*K=EKf8=dI(z~NF)@gHf(Z@2I&+)~gn^^w&$mV_+`d-_-fQT6rc=HH8mD7~~G`d^~okg)OofA7_Ih2T!GwKY?Lcbbp{ir3BZbQlr#M$Vn+cK+6IXN*cv$ks7UT;LQ<2!9|wBgx++KG$fb?r+qU7#_>%ak2WTf*!M!)9N;B#o}HfBj^BiUWAzAx0hilxKz#7UqH6e*C_-U;c$>005gAk>TVBh^3HltB9sQU&iql2K)p)Ws8fj6|a8TGG`Q0$C*6eQ+Rr(hQ*T|r`K3dVpxbI&7}Sv2|4DP7D!<;OX^cE7Fa}X;EC)a#-Th*YH`SY_56#@sNr47gC8~V9@$dsh)Jn@&ybjM?PC+?-gg8|gVi|P=nhV>Z&d}O;+B15ftFF3n_>XhUcXI_OdKFm@1{naI@8wEEZ&#G0Sirt#HzS4B<d)?IXGZ1t>XI)Tm-fQ>OLo<Td5RqSIxXyO<Ei@7iD+s!F+`6{|tIs2<#+pr*}rVHHe4zf^;M$=BlCRY=SIO93P<?Y{+($nsQ35A$F%jjHVSpBU;Agl8bti^5luP)Y~7>^<ZV>i)pd%9&=`r9`3g1ClDX#lhV2NKI6?Wh;PdQ_rdo)oIaOH>?`_-81O?P1RqD}@grS*4nwG}9PlCdSBCfZXflCLY^$rH9qO2YUeu}++SpW)Ew<kjF(fv%su4S%XI7GrT$YFfn?jqb^~U?oid{{wmhvdAmPjRrO$$+dIcue<<vk*VyPvW&VW9k8qkAiOzc|%CaBl_2KHb8!8z>vH(W3vrS1Qj#Bt)M3DqTF9CtuI;KGR%#nkLHPL1tgt*IgCXy`wSCQW%;Q=&?{}q-xzOW0akT2!e1@0WpWbY+Qf!wOUYi?3Rf>O~v-N!UP>t+4M6zv4OYZW&pml=q^oHO6Ozq%uf|Ey}a&c5mh_^y^<krjM5ab|DvR=qt>x+XY*Z7%o%P%tZEaft+$4kmQze!Jd8J!FSvkhzcSD`X}IxY)duBQy<}2u+&yYUJHi4MkmkEePXQ*dUWYV7wmVj=LvX76NcBu0LK*^x&P|nAO?tfc+xZ2Lws&c&WDlGwGYanE1vNfzIXXe$Wi&oL{-Ad%Csp?6!q$iyM-t~s+3=01zKtkym{vXfp#|xWNsWE~?45kp1SQ$=i813}LoZTVS#9X=oJBj+%tLXI&$+h&dt9;mY=8Nb8~AA!szJR45f3vqytV^vP!~Be#V?(C{&;aPJ;b`uJY$jO2^d6_Hma!-jSW8t`oWCj9%uT)!(&!A7%4an`gNol2;csXS!WXG)OApi!&alW`y2pQ)-T>G%73<W9^TZ#Y4zr4yu(#oGP*gj@naxg{aF*O(3Ck#fQ_es8QnanE8EpKs+XqQG={@|e~WQvdgHqg@WD6REJocOySCDza&;v5J+x<6|IVwVE|PqgM7gIf8w{#v7$+#^i#!<p+NWwniKW*)<Er1hpKj;}@)UcU<?d$yPz_X>R<o=r^RL<s7@Y($5?63Aa2zHpsruQmW`2%d;4k<oWU<c)0i)SI6!XMYswBtNYtQ|?0=NYtR0N@GL;qP$2iKv(%GHQs>C&6e@^S#YVnI{a&er+%;9!KN3FI97(f?u?eTS*zwMfYza-s4ZD{hT|gQXAQM=U<kS=^+`HZt>BdAT%_>T_c00XKr&oMN3kdZgCN21G86xk!`wyH7KKeJu$_YGl2#pzE}9Su^3qSI&~qOxr7+9JU~O<P9ja{QhUr;b@5JfCzdI)~3}U>n9badRRpNx}rE)Pl_UdRfCkXr;l3G5M_(TLMd{-jHn%3FtcZy%XM>-RCvtt6MY|Bn~yRpWk+bgLf;qI2C(oYSv5v8P7q;%8Y;1+zK!qR$EUNZ*gmZvafH~=M@OQmok-<-hEu3~fBgzo?-OzbhtD8|OD0Nu)~sZ*=kb6cdGm&q6hVli;He_t%&1lJZDc?`!mC@8e+?{JuE0=s=EOD)NUYnsthcIZ(RdI4bG<{s2B?|(?JV||M-nwRg*N;|I1kV+G6(@f5n8xpm9M2zqE~l-a@B~W29AN5wQ{w|>iKg)#r=A5F9%L~)@gD#Lf&qHaw|R9(`uYM?eXRGz-L^7_7}(Nsj6<M;BjP#3NhX`m|#<ox0@&r&%k9MRX2^Fj)>0Ia5Y^&EnMQTy9E&Sl92IU@)b#)O3o+vEEN_ww6e!8-LgCh-0vKxO{);%uxYtMFe_-zj-4m6FICZuAHdI<3}YLwE+W4RDB^DmlIFQ`6)qdkh3hl3AWp!{<ZLE|Bg%-unWN0kh-%GnNC5n))qUgNBA|n6OJiKC`ePEy85HrQYK{CrB$etDMEO4k?fG2t5?4LFZJDf<G)~h>29oG~KMi?lJz~hegfg})o;|=n41oquAWE)l{QrCMA*Mj6w*<6)n?f4>l3z`a-3@XSSm-VN$1>0r2>9XS#nIRFzz+vmLvgceynNL0#H3sB?MsuR(ndfK<L^CnDf=Ef=UI6j&YSj$1R_k?4#I3iq|%JfpNmJ#=asP_SIA1@-aLc37l$EA$9uyy{;TC4h}yygnNB<s5u;o<hyd0BEY*6zsQ#(9#@m$IFhd!s(ODszwZP&7V|*rHvc}bGcoJN(3+D@477N#@x_r|+F4w0cI{L_-7j6Ky8&ehTTDu=egs@Sh0@1`LH$h1%2oj#C6EwhbW+yTE_q5}*$yYr^3OQOx&PIbG%AyMb?5dXSOG9$Nq`(KI?!>5~d@Weq2^!DD35X)t-B)_vN3eC&*XRa3vk^o*ZlgwX4>}doN6m=g^gTjcrKF}lsDyHf9>^qD$xAO$x~7b{I>X-HQQKtn)SSe?pgOIP(%S%Z3GLcJ!Z+kfnyURpQaPQ-gZtP#4brvKsRx8Djx_l_Q*BJf`a0=}yG`)&Z`T#l#tzV|yDNl3w{Um7H{oM<8{m~pqvBP~M5|UqnH{wGpj?SSYeY#K=OHF}FGJG<kj};^J!iG-R%`*8p_CgXY9#mLA39inC`@j=&_&8wA|}npRT~IC9q1xQveJX#r^1xlm5=Qh3-n8ZN;8&};F(ydlB}{ejgKQKIbUl)DZJZzuegz67bb~}fut0!LHX+XO^Q%eND{vAZb*5-Zp$utzj;q5djj~FK6Xj$dKenqAIx$9Jh4=aBvLxWJQ}vi=Al<+Dy1_X?fcB-kkcuW_lfedZ8pG<rF5J9KWU~nE1gof-;ezRFz5mbC(t!+%6l5G7T6%~#Jg1d+WlqX2^!q1TzHBmqvAMnVKPa7b*>7CW!1CnUJ02d;B|+Ma^Sq*`7j?G)qySCj!4!X@VQk26}(67<}!w`t*yR(dRvQQf5OE7H4=oj;7kcvdN1?^@*pH=ezu&{_c40yjeZ4nBn9VyQ>yzya``5DMyw}5^_chC7pgU%C!h>)7UEv{BT{fUJ$P~_W-pB~hFZr>kOo4pK*BpA9}E}1XmqWTyR;uRk(+%h9f_A}Bgs8$O7CI=v<GHl#UW0ZiP$942cVC!@&V|+Y>iEA#{5TG|C9xA0-c+?hl`AL>us!VYE)^TBA~}RVA7Tt5Ee#bzxu-Mc&sM2Oe^zL*l!vF)(^9o#lTjH*HU0SFO^|taNlPFBo~KxX%Hk+1oG$<2aj>C#=w@xW6xxSoJ{HQ@-49~pZB>0b(&#+uS1H(dKr`-6=Ew}=Hf}XTdq}^B>1MT1OTA<ZAuzDcn3uVytpw~tDa`>f~qxvud@(d=JnhqT$Qn{bj86K8Y6=XRhOuyYMW@Gh8zz^PZYmR4g^B~S^O5jH0pXb;au)Kmr9qC(sXkLhaxXz!g><96&nV+SLlyD@jlIsbh;&+DRzLiZj#XxHHom&E+vzotic4X#Sih|(;=E53X;AH^FH07*ixEm?R-uer?o@C@tuWk98fT{P<V9LBpU0}F(d#Ayymx?coBsUcglv6Fu|a!-aC}hdn}<kC}|GixCYu9U1M{}im1@&xhNqewhFoaeIYlAEBMk|C}#9kAu}f1<v}80qr;jAXG*#&3CDai0>${AbGaiCqI$$k^ayQ2z|ZeZi(XB(E*}hV3TUc`H2P*qvTG<<wxwBU3EgeNl1;0p20)T!scMX0R9$is+W^`P>_~Zqnj`?clW>YO;p1I%I=f4cCN}zb#DKUcgJ~dDj}gV1G&{G4g^Yq&pvYffdJ&u1%H5U7i0=zg;43z6BYm-J5yV&?1mMZeznMsaspA>!jnm#N*c|}~<kUVVH6zL@+1v?iUCn$xX8Ivr5v)x!G&TAXM_?BY6<gfhSiGOytH>a3w+=GsP<9J}E?H%O6lnDIACe@#FMM%PoqXwUIpikNan`*?6pmY)A7266sYImnG!4~^QW_K4g|)7H#l$9rFs#a%!l2*&+VJy+qDThY1Jxj4XNVwQN@~iCO{4^K(BV`ifggzRyB`)MGs&;)(#0uRo;#N>8$z=zvm=)yK0}_Q--g{+rKL0THh6>vI{3Y58-56uIJW`3Btw8-lMqCot@CnsN7Mi93F$=~_Vk8l{CaVO6UJA_4J#J<#4vpZ(x~sAMx=8b#=cEncz~0=D8*)we!xYQge89)1g%*Om|o}L(d)rHVONy1rm7ZaQ5#vh+WAga_X`U@<ma#CWj(ayvagC|p3YR_U25#GIq8M3ZEgiMW?#Sy^O1QXPQCf3LLHn|eGM6aVR5U1JOt2HK>@x3s{n*OW?&<@hL5XjePuc9htv1MW1UgY2QVeT45QUrc%1%S+&M0(w$mFRQ>RN@xz)tv`s`}9@zqoP7dne`ff66hsxB2BsUp8HY)S(VIi?>6rrILO&rL`ie)z07ixYDf8y)=&wgT<(aLrJ>9VBfd5SuecKH&)thM4h*0C5(s=>XciA~!yN^`;xm7`Yu2UEl+3{lY2M>C5c^f+Uq2j^se30NhyWP7_(^`l9G|W&*`ud0nVa0_q0#j>3~wpH|LYE&XIIpo_6bsRnfjB_iXSGZ226U0<0(CEEKDs=%7b+o-1S*5b!#x2`;SUAd#3&Vsd>x46_!j!JmB10}bs5E0QOoZ6F$J#Po7!hGEz1Z|vxiyPt8uwCd};-HzRSJr!snJk(b*o9D|xPM!?ZXcG_kyC9qj8;~mB!z=4YQa6RK**9?r}U`5uHo^jgpYyU%bH#%$cO=%2JYmFoZ~sSKHgN@!2=y0{k(Ih;E~+G6I~0gU<g~zd-eq2rd>O8uX28X35JPHEhe)rMb5g9cuL}Bq%;z%02E2q;av|D3(*$+CjwUOO)NVoQYV;5^^|v9D#r+R(U2N$0OwQJ8UW`tXkBin6*{1xR(bLPRb5tkTG(_#yIltDQ8lvKli%2ECw7~d#jhjwwa>D_j%=XWLo#cHMQ$tFi_?s$BkSNee?m#G!Xm_FX>|^%_=?8)wVyg$3CMEB*W>SB2XQDG<ijo@{s%y5QRO3*n%XMIQMV<)SZo}F^PcC1e^B16Dm$KiJT%B~3}Q*DjoB0o?@9PqS1PH@gVdpm%Lxi%y{ks;CKQl*)y)VOjYmL+x@P}b;foQ3Y~AD95GkL2zX&qGklu|EAo7y|7QGpPC(pd}&u(Wr3i3dZ;o7OB>`h+TMp{`<!DnoPnqs;&e(*Tm0csl$;g~;m-2g-Ujgw6;&tFY!mO4=!re@=@ZE5TdVTj076+e4c7m*{d-IF|h1%RWgpg2*Pkczh8*h-&xOMDd8wGw!inWrt!g;ZOp+=@f*E>&p!CcOw!oiI?GCjbsO`!A(kZ0U4J9F(te38fifJ{^*rkEea{L}}#~qHgYxv5aMnPqN$7S+b^44vu$2?B_4ikj+yb9oBNlrWmpa(h*_|LK+c|0xm&-uE0fujc+EM0T{hUXQBnQ`=Ui>`J)y%{@2U|+am!pAyqvu6U0GWJKNmDn5%!(aSs<rCv7DP&{80F46tHj!FQI$j5iH7P4t%{Lfhcl?Q00r^mcRR(M26|8@5a?&{7e?B_*iyn%@V5=842z_3~L1@9*>0|47&i!)k~<wo%C3JF_9-Cu9Y-V3GA<)IPY3IR%}IG4T<f4Gs%}7XTW>w?DI}mz=#4*u(65_EMi$M61Umdsr>>g<Qx@eSmT^C$Cm=$BV-5P`>S@zn;JU*S$c1#ft7&o}uiwN$Ee;@~{Aio@F{APj=g%2x2YRc9|HQI5JZSpV*K515zeZ#(wNS9lpkY_b9JEj9Gf9>H^-S6~MYo`mxSHsj^YTYYvS}1EA`G0ME-~Y6IX;0D~)Ctklwg1qm7xiCkCDh30uO(ZEJjLj#+XDYh9|*hqn39fTy#3Ca*Thm*FM1yL2LDqMIo_eNFi<vPg)?FZ~~4+S7(m{M866hwAAuS5LpqmPdT!?|bF6p2}nVdrI#haTh4#g)@;z})N90}gb`Te;T@IkRVU_*+mPL{C7iO?Sp;LsFnKKK~;qeylC1Y-8o|+pFpqj4Hxiv9A_71W(L!R{*g*HDB0uVe>nZ?RbvT?l(s)^=iz187Z>TgMNUqn<K$T;z)qvIF&~~$vzlJ+Olt8EjW;kg8X8b6cdeG89zV$N>Z4Ky~7D2(B0w(^!q8pqd9Y;ey1#Ilue0VFbk>%(d!*5Ylz}k*CjwXvy=*ItTd$W8>J?h2k&{Akt8sSw5AHAn^Q4Zz`uz2B8*`&w~l2qtN$0fPKaduZbbUKj!cpPIn*pG2QC}Yt^hx8!GKuepc_>tC?`!ve*k*WVHk+$zg`>1j+r(0lCN}v`I1GZ9sSSE4m0KMESw<=+!b;KfJKckq2UImxNCBPd-|=I9(8oKLwt}-$`SibUADJOpd(J89<2T^+oejDZ#`&gG_x+XUKO@%crv$=fQ#{TZGqko!B{St4pxW}910x=L6YIk6*Z%1yVNnR+lLF+ep@rrG5fieErZm=OmZjT+TBTZWi$=9s11hLr4uY@j9|-9UgecKU7dk0+{1qzZkU+U^8wjse+(-c#EQcVYiQLgOrPhnbgli2-4Y0*-~p5W)5f1@Q3CMGaE-?9;zfD<_bNnMSsz;Ilc}LGIF(@?6Xp188YXeE>!G~-<t~aW5P%7Xh@P3hW0;KOyceP0M@epsz9}<8-+^&wjKeU4O`K%{T)dr+xQY-aEN(^x7+}Uf(o~WuqJYj<P!O_kUhBM0#%L&l98H;iGNOV(q_%2Bm0AsCe3;rc*Y6QcUU%L+EXnOHhy@92AkPV>ZDw9Ty^l@bl8lj#o<UD{`FP`<)n5NHn_q$S$heYSEvV97ISq~aE6^AfeW549spS@}W(JvwLx<lqX5d6?dg?q$^`m;9?e%)EN4=i+PO48BINFT@0mYA&6qdL>&VEQb2&d+}48`hj;b1FgT%!=v64=MI1V&s*QIDk$H;Lv0<zx16iN9IyjRWsd#L1It;8E>@T4;5;ViRSt3H{Khbk9ZqXEcPTl%uPX90zk2_&aG+5rp7w@`($1o<v*D-DGQUX#p$p^lX^Iok`2y*)e9hy`r;h*;g}2-B8vFUIAbnVvZ!b+e6Mf&4D=sTyKYd=A*Gvx0GT&(13*$AT1Xp7(TKYCymn(oh@`WkzJy3fCY*Os&|lO-t|IYh~`jzYklsfo0K2T)99bvn8}EJ*lWjYZazj2v5gJrnV7!303cDd`I!^;SV#rp?|<p?FWa$>+VEL)>H;hq?zmwP%n&rm^fQKFQy2~*qGqiwjJ5J4^FSS^jAe=yg@fl1l)~4}#B5Tz4zAReMCUI6C_0&SnNhh<2IqxkCsVQdjWUP#2gCz-P8ad_`UxTJ0mRdqf95gT@<@YP)-Ln!Nm;_^cjQCs@EK;q5`D-@cVeLgbjGZUv(>F)kBE<rrZW5>^J0TDAnN}kpIpmRgR>}W)({3Jpo_-x?~}0j4Q)wh)0Zp|#hER#Q%0WzD!49ll?PpHCmm%BSXVr_4*wi64@b&pm`F2B6zgS8#s>Pd&{R&|NI>bDLYge3f@t~5O6Alp!dH4iRpNjJiLvGkm(_|+rSSjV!PpE=0H-byS?Op2#9%^i0P@BH0!A7!a8<>~Nn^QzE!3lrLHrCIQF(2|YRG&fOzd3F9)$Zfa79bf{vLq6>7;6$K9#SwRh70Wyegg^Ng5!5Ue9%%DfLXFF-#ILQc*E0>nPP6&@{SeX3471-hkhSP6cf_v5fz&_!Q2VK28XO1qZ(51?Q~;F~}BWI{F82Z`?DQyR3NEz=sT?;^b?(Tuwnd`>wn7p@$h8fqPF6ec}|LPB)x*2`yQYV%A=W0{l6lFRk7@6iEvb<ypzW>T)GU(f0_ihu^J=Ozv)kWkxSPzRtZ*#-)S=NMXMF`bB`4RkyX?TsDu|&X9t}AEJYPYs#WT-tY{*86;rv5^IFWalR`ee!WaCxPD(pB`Jsm@}+`4`Bc#!UIcH4PSy{b2TX*D{Fw(M!Y6FBp@NeNkb9D?GGAWWLbN|}z`Lb!C@086(frAF=5RFlv1!>Alk|Ke-b(0p+RS<7wgBR1l*!Tq&Q&}KDt|cfd(o=TLxhZ>#KH)JkXpA;5NiB*%OSGEmUmc-uSiH)Ved{rbhFaR0PtOMNUGQPo==pUIu%HdtB@yIhAB7?#Egt>lf(kIAJ5V&oEngvLE<2wd=FQKS21{1Y(lOXw2t>0@P6byJ^?Zv-H)#fqAcoNYWz(t4Rvbp1DNEHT7-;3M)Lo(9EcB<!Df$(eW!0%uU|9?3m|}zjAzJ_*dwQ-?A~mmd^MAbEWgb);W6HCoW&lxfhWn-bgN(_sAJ7BB*mL#U|?E7KbK5+A<vWWgb0&MevyzxGLmf-XzN9Pn%hmJ+rs{N22GCz70u;{Bb38d$Si`8KGS;NlE%oan<p-}P%bMo$<S(spba(rfaSQ1uAo1s-LFLCTDm=02>J+93E><_+9~cEK_-+wRTGikP!E`B(oz4->2~p<JZYq$E?w>d_f`Q3$Okbw$+>ZkFdmJrPI>Zu8`2VAV<o_I9v%V5z4aDaa9ZeJSkr<u_`H4~)S<s+Vt<<R_IL$UNmipscF=9{uwk{?FcY~eJ?6KcHsBGbG`=OkBs1yS=2LbH5C!)E|4ldkE7v9p9X0>Qo4$lT9^7~G#)=ZdNrv<FqLF4Y7f-DA$Wa)P8FSeSIte8(#~#0t=<mUtC4nOaN3g#HdC1fJ?)mFmRc;74PX<O|*(Cn5Px|yoB!8J88(tdl0>U9Gubuy@HA#m;*2r1HX%fgwj?&{(8A0kvYU0%q9%^<t3-yg6q?51<ZVE74k}h?uwA`E#3n3q+R&A(v_VTG4MXoX9CDcdnJEzq2`2RvA;bZ_%dSa9&(v8afMA^ZCGzHx*A>VdDfX2e5>2Hd-V|^#r%noz)b-v!#)<pfc?kmSh+UJR#&u(zQP|Rufz9~Da?wdAtR!DKs;BMYq`~r!ZHl8Jppe2_M$Q$UWh_@rn%>h^#35opc=14*&t3Qz;+rWF%Ch#=NA6{)3uprLAErlpslyZ{MvD7vU_x?MN4<7vOpdj7IZ06bk;=VzsRjq8PC!+4-%<#lk?MMSf4Q-_bK`42rn8~eRqlcZtrnSB2GuOnnK%7?DI$w~xo$Zf>IIjHOXYlhHYhJK$=<~Q1#Maw@%^Xcsl5r>XC3+nv3N3cd+CWHtY0-EwtUo?Ty5R>t3+Qo{ustLTXpXiP$f!dH&fU^_{W9WuUHZ?Aow|4{6N=B^Tap9n#J8cOn3`eRYFkR+JLn%@H@PFLwx&OP-ic2pr8C1wdV%Ylqm2*tMop7UI{Vnd{a!&p1V6jXoh8cRFdN*MRxG88kd@+hK#JJc1DtDf(D0oAJROU<ME%ccF3GIvN)v{sqELrGiB!-ttgL8)gEpsvpdzUerU#$`jASeA<J-HJR;#=;!mJ={(D}i>z2h;hS*n$-ah_A^HXKmf7j+tTG9U`x=7~RSo1PU|VB1zKF1WLuNBLx^f44%r0Md|yG`+1YdFdD-kN>f86xArO7$ZHYx(5?Bq%1CfH3^ZUqm6=*azn`UvBD@^zX-Rp4|4~UcpHrAOdvWa3@zcu;z*HAMwNrIne+uF&xa(5iTkX773j{a#Agj7){%BZLWrA<fFY89>qio}0}!D6;-zoSI4rJ;NT8X!PwgYKr@l~joQ)9inzdN;5*nI`;d2FDM7KWf1rkC|stA0Tv1Ofz9WkFy3`NOzttfD_RGWOrjAIS%Y2@Mq52#?jsGtxf7#IC8!@HxEk5PBApIuu71hv)w4pk%u){%Id=YGd})yZ2-LBP&(T;hCp>@ZP+^i3v6%5aSQIfeXyixDUZu%Y<d<DNwhi&}|eza+iSP7${ow>P}9mwcB1{*=1*E)-Df)3Hhz%evcg#n_rzTSmasT6Mm`0xGz-?UOIv6CFXw6Dnth0<2Qqfh+1k{2^&*_URUpM)pvksTdMN3;?(1PkH;SWaT1JCC-3UUUkh}=zzIKZieFu-F;=!qo_5*-qK@U2nl?ZCFtbfCkn4sPXiF4=7mo=l83(_S)K^70y?p|4|EhW0(P31?wRPYZ)~W~LRKFksEh-D6f%Bhn`HHlSAekBl$#_3IOp@K6}9po(D4bz$3e#T_$>_Nj;1OHM75J7raL&cV+Mm8QYLAblS2R2+e8wJ$J1pm0o|p5GQCR<B5=Wgb^*hdHO2&{?JFQAH(RWHX@mIYbh%h$|2mN(MgTA%tpW6_myYs&%p1?IwD6%QGF_&v>2RV8$BAtKYqw0%>NhsS2w7Vp2#Qg5*a5J)GrhEsYt=rZ0+$t^8$<=|E_H}${;ZgnFrC`N9kVRN7`Sl2wv}tFO9&+FHEPwVNPlqkI-ZTlvF7{r<Y3iOqPhe^00Kg+cAyx#mVOt{6`Z)%WY2dluLfinh82~@t7EW8AxSTEf#<gKCbIZ#I-XmGs>bb(EJj*SRBTy10FJV{SR_YPTAV(afbUs84*~T=_#1@A>p8Ef#qnMmKRHbm(D*=BO28#O_Wl8zDwCB>!O^eVAA6f{Z4*C<rjpzlr1KbM#>-G+sHdsFF5VB);SClFd7ZUhI$3A#1tC6bPXoqXAwqFvPz8#C2g(4sYO<JdV$bDuMw)=VMKLgDDLcGSt3(Odp9pxS7Hm`wCF+N!H={1~0XT(3aKlG=ka%U0)oOX|fwO6hvUTu-25*^Nz6A>P^bB<xwEy6G7dZ+?|5e^3Fb&}0f&{8HX$mFaP+nMu_v~pjTImru^Z0ygbZ|=MMzSn$L+=-AhJgJ?1o6~5r~@I^3o#}4D8MNtkSDQG<U^>D0LTG&gAm*FS6sN^oNI2NluB3bp>o<y%;o`^mr2(#V)S66%Fjvk3p_eWPh==T{E9P;F*b`Zp&YDB`@b}E#S%Y5c-=Q1&4CIdaX=uq|1B$@1V#q3G2ag{mhE#Kxmz>r>qwDz>@7QQ?)r}PMPH99$?XX;rmjb(YD{~jtg}VO&kcFYsIaaQZ>0S1WLD6Nx9bXF58pYn`pjdoBwF_~BlF5}4j+sVl7n|@Q3*3MG<{!--aNIO1~Zycq)%VpBhf>03Zpom3HQ%?87HVyU>GMD<}y6pkhD-0a}ek>6ApYM^^YFH)UXuvZ;KI^3+wU~%V}=1PJaX!e}ArIA&+@pZIlaoI5mfYnKPVklg+O;r!u(qxq4w;?<D8rY*NrtJ~G)~TJG5+txNc8Fl$P;Onb=3r?WW%9Au7o$c{dXZ<heX7x)2^g1Fmq;kJq=Nwf07SBnv@fGkgtie_xlBZOfHri%&^Hl_^$u;4I9>r-XH$fHP%xKQ~M;M5t7<UCJ?popChj|4{TQ5N^ZhHk~)j97T$XXO`d8obRXWDAGK9}p7#MO&h0u@~=HoLsP9!r0fzA%tbi_N6wmhu#s2mHIQ4(mZCzgW9T~%(wZkOP<d00r`j@STvX591Kk9deZ70d*FbM-A~QmqcbuFS6HC3R`ZWIlasHS4=o3w9fN}uO5_+>!gMiI!<~p~iIWAPX<=Qjfzi@4;Y#R&CKv3Ep)DFcD)!LcNs#hw(sF3&IJNRe?jn&5oBIem_C<WKXF7qM9nQqS3ULqmAvEK-(#F>in>iJwB66>i!^XvTf{RgkCFpJJt%g!6)iraLZBiaYH>3sL*UG|a)f1@|4uoPLCabvwZ4{t)Dnh5ZsA;@;WM=}v2F+&Im^w0Ch#)mvO_~(m{3A9^r|q_`1!T}xP?PDI^B|+CySb@KfMUZh9$bK4*J}Bi41wYsxi<woje0{Glyo*YSZwdsQ?RW3yEtAh+{TmA1soo~o%3mTuehsW>8qaSf7=BpN={~)A~8_7H+vSdt#kZj`a*J0Xv$sKQUN<N7p*EYil=HZ+MIg6wm0|@P{lbmFb0^t_i(Dtl&YE3BB%@ufclF|nSHY`%3EEuPyB>^k?Ezl0`D7<^~Zz{)07!onHY%&OF^X&4yuDGkW}!Gg(p};yss%cj-D%#=#Yz4k&0c(Pz0&ZiorlLC;;*+-ph@Su>&45GZK5stRQWv)%I>&F0u=SQa>6;IH^P$tScAJM$DbAHPf2tO5n6U(AQrp`3B*c9Br3{D~LkLBCJw+hE*g$cPHElR#}}e#W14|9lPj&tqTuH(%bcJQg|vtZy>nZXb?$1WJHwjHy)5OV1hv2B)&3&Eb5P95wlALB{%+m8qy3KfdSII%o;~%TbS-=p4elvnL(+{=sflZj&L;eJ5|-3)N&BgWumD!MfF+Yp^KlR$=ZriRgA%zkY7Hcc!noJ@GO9FH3`m(qV|nVT*I`XStP4eX3Qf+Y7$>b+d@!HR{<Fg5_EKI1v{U{H{VAlKD`4{!eI%Sx>;m5yv^O?g0?6RJ9nlLm2*Da`TQUM0i^0{pzPpD8^dALKTFk+JZ{hhua#w_tnfmBJ7!i<SM<(S1zo^M>B`csRyUEE$@>Mmai-URr3(dVLof1F%_6*UbcYZgZwfou6Gy?hHeoEGBU^2l-jKxm)3E4&u#+R1O`R;y4dG>?{6Oo#NIt4%x@8Sl|E`RNd#5aHgG!R+hnH|Z{U!g6Q?|^4*EW>721-Cwyrk?;vQz>mc^^>2@_1-gcpnY{1F6`CLFDZafMUNZIxS<A-ZV6%<F}{i#}1WUincC5G*~VpYbpFZor*=)zN!&GxU$OFXv+g>$O*9M{i3r?!-Xush`wwa5J{-+qSz5U@W&=>a?K&LWXSf6x1pg;j)*uoRRAQ!5H5YJly+`S|5i!b8&ZHGUdTe9Vv9f(Ve{K>H#;Q)GYJ)I)ukwzXQ8wO8k7b{b=<RWs5P4ZNA)VK2>!lU3sP18DTI2(;6^X=kMSXi%K|#Yb6pU-`tpLM@#l>TC^PNE3O<01<79&T79av-g8mJHA&F2<3`DJfMfl+d3rxEez!9&j;QKIWRwx_J*^(WwACs3qFVVh6HWLIbGD!ZTpA$vZ!`Wp&StvY{f<%BP%~xGdLtJ)L1mRDiKP<yMd$T%C3WB(U-f!L9T!wwXV}b#33<9#4f@K#5j?~phT2J5ue?rcLe9iSEIUtlFT9J4QgJ<I9bkF1CAQ`KRPf8?m4yv8Q+&0~q+JsG>5}b*?oIKze1*u!1M;YLSnmy?2zr6jGrRrrpGwzYr|IPvEAKxXdIn=?e)!X8pM22hF)b^P-@Z|tzEv8al@a=(l#$1<#u%Mnsrk<@cHJEQ@{P4O(;w9KQjj+PpJwd!2bFl7_c4953UT$6y&YMQ4YKZHNb~)p#KQJZ`aRd+`hBT9a98x=Wg!&#1D}J=G#(6QlME8y;u->LH5Dj@XlDtrXyq-PS4{_bYM6kF4Cykbn4T*m80>?S%q>dnx3&(-RW1UeU8hs8`;LL2ar6iYVe1Il`)px8JEJ;fm`_0~HZ}{ELI!Z}7yhUD55pZHm39<3Js&YgeNwp(S7;-U*RooKBddrbgy4b}F_^x4p%12{1EOnb~H|h9xN^^IbC9xLUKLyg1aCJ88qPqY!t{PXJb*+48K#KhqFnEz(-M0>}N@w6_PwpY&Ji(6aZKlfp{?2pSTb^!&PbO-DNg{?J8!+Xi$}`dS77~Bx8NvaN;hQ`1H}?YH#T;aZ6zbIH_LdDEE_fiGj{rz;Tfipsd430o#i5Sokg*8`?^8X{!jTxSJf<V1rsxOo_F!^y>i*;Rzb@|oXEg}76`c3M#n~igq$vdp?q4!HvG}hSHwO;!I%eW6<^P)smUx7FH_Q-!&cDI4SSQla%bB{Pygty<8wwnoBg+?GJZk_eZa#NoswFWP+B7Te5L3CFko~=z5}x=poro`uLtSxHtf8cBAQO_jU)Fq~ZtZ9o8z;cZarN}JC72+!EFTHE5kjUGv=V@tS)8$WrZYtRFyN>1kZtuQ?Um75%pcimQB#EKRCTsh=Z1=acOoibSKf@N!RQOQ)uJJ^O(L+ia+)go&M43ZR#hWVaVG8BnHE`U*G~iT&&_U;qisSl@=dCh8Zd1d^HWW-(1F?n+cQdbenR1suRR!iMRO(2HWFLib~mea$R%NHQy1cW?-AlmAeCJZI<<FT7cqyK#QTICi~%h)L2lbNCE`K$!!4>FW;+apNRWjfhf#1&lW#c;`B3605^*p#HTKP+AtBoX1DVsv55k5e2kN>!eUg09YT}P5fYTb5>qU8H&B^$57?Kv-_T`Xo1Ql#4hjz$73-f7@ixq5$waL;(a?-oIbn@efHFyvfnYhS6GXob>Q!1(V?VC1MsZCWk<YESvk$!J0XHs)dcMSWVf1q}tR#LSd^TYc1{#DSh0DW2@7^A-um7;}<!!2SP<rzztpMY~`%1`J#1`^yGN?kuxk544>gCmhgO%!(Q?jZFJ_X#_pmMN1s-%BQi&=gk0l}pEJ7t+JyZgZ(+P0rtusPAV2KaV-Lj<aB^4o=(gjdf$H-4XZ4bwglQnlC+0#w}>bcVg+DLCUI4)3|IeWUvL`IaoTi&fMpiX&oF^8#l7rS;99ex(~`NnWDKEW!C=LCpM_tBR10*YJ$D>_v{seuT<A#i)>p9u$Gna016&0%9d?KpvziZ^j58Q&k2!eily2Yl&(}YS#&G0RmQfY;xfBfs<RqGRN~bxd1PIkL^}_vpIU+wd9wYru-$d0Cb%cgB`{_SL|+omI!1HHe^5HqQZ?YC(9kRDaWPz5+5+C7_U|X|si^ES8^&L=x$L1xlnuEk9!I<+j`L=p)07vod0wkvelQP{(rXPx>X}ArIja2C#9>Xol|{Z{LE3JK_b68D^@oA=#5Smj6HTt!Wo2N=an*8U)*)02=BHS_+Zmw#6=*@eWJ5(|JM(1dh1O*0OK)%ntA%n_d6n5ooe;f0C<H#TE?ZgHkOi?Ij*levKgsalRLGA#THSpo>MsJ$^lSYsLiw-w6y8S+>?PFij`^AOm16JlrboSI6PG%Xo_#BE7v(hr{Z{I%7^XFGt=|o(n1<v74iWA)fQ%Fz^W>NHoc?+J4Fltr2Ro_SXdy?-@b?=gX1Tn{NN5%nlJHfHOkK4|Sa{#s>1l&pd{c7Popdo}mobA}fos^b|EIHUDWq*KbR4a;yVRFmmMp_VF$Lg(+G<R&73jDiA&{P=8_>apPl*!ehAi*X3ak&IyZ7QPu6`c8w=GS63a#1cW@r+3e7!dYaEJnVIL;c%_-F``_i%)l%8uU=ri=jPuun`VTe_G5@Aw_3)wNHc1#=wJp?gg)sOk8y@x1e?GOi`xGq&Nwvb!Wy@}qrwnKF~RYdzBpLk;Q07^xVJUVmJ*xO4>~8KY*-t7RRQ0_Y7boKz;jS7`=)0xT~w>6%}Y7p8eWhdQ<g!*_gn!z4ZaE)^tbJ`s!$x{NnrOB8vOf}K*z*Nm9se@D{d>H3yN`?7SWL(Pt$wpM{hz>BBBLOrsGQL#q+QJaZnUGXqiLJY>wva=us1TuI?B_<nPxd29t*K5MWduiTnHN;LN$YW5VdopOchOF-T;=<5B@6J=i{PVUQGn_~ho5Xj7b2=i|VNK=SYSm4UT_=-O`<Y<G+9#r!R!8b}bv>|dzxoo8rZs!wpzg(*2_Jdo-PbheUlIk;B5BOGsC1fZSS!J^uTNEvo-Rj)dY&q4SJE?eNUDb`OhF)#;Ulg&32o%ElwW9M(n=jQ2TovDP^%-b%yXfK7(7B^s3=mG_5{<Q8*;R}sxh^K%#B$~t~Ni3kN3G(3<76B2CN6`@KAX9@@w7>ZQL*_rnDkj_lI16B@gKINSo#JXt|7Nl5KE$`oAHl{h`Ogw7iT!##iI4dKS+J?bwXsD<ojyB{w0l^d$OJJeH6>Q2-Y-X~xZ0j*BZ0xdX#JHyYK}PsWW<5NX^W_;sy6dqCP0e9@dln-iu`H!B(nr|W{IWr-Eml;=Z}B*E(~Fbc?)N{}Wb2I2*<i1NQtD8oDEHcnLrR|tHQBf}GjgG(OA>=X*}0fR9|l%8Y*WjSb!H%BJn?S}WT+jt!Sx!%%dCX2(S$5kPZg5<zVDz{;Cqfv!4oaZIGma*05%^))6n89wk5vzV={t5<rZz}*%mvXxvsvRB)@8ZaF$L&xek&c&_fEO+TMYZOvxau<E5qk$p8m({@;$zMQ1J=~io@gZVtS_IVtP~!qhjtYH*{~l9tOx=Nvrk<8(Ahmx`dK`ORZA`8TTj|V=-a+2es-!8)Y#pFhNto=t#S5IDH*L_dVGzkdlIQe)v%ot{tg{PjY^D=(2P{~q92raSK3JITkWm!FtOsp@)qLG9kR14zLP?u%MD_Hg;|}C6H5x;=HUv371o!oLZqB5<8^iKkaB~E?8`fBpn%{+o2$omb0GSuMsXropE@IpNmNYc?Q3h(XVqL<0EP0)mLe=_3mT7}h4YS90((*s%fc;!KDBUM#87Nmzbq%jFg$15i*s~oNOJkk`b(l(8-t@{BpCK**TOCk{UkBpLuqX%j4C^LE=UlIsgrNl4t(+BNcjOq-vaH@DY%me?I7wVNTVQA$l5$}=W2n53{~W^O+=k0l~#rOS>-on&GCt*C|NT29+u?Pm@U)bCmoE$N~XoJBTd$feXrX9G3SJbWJNGheWN_EMexr@xY+D8akCT*WC^rFQ6kAy70i~ddm|hL^b*c%=Vr!pwA6GGXXDcRPHn8_25vAz0Zo8LcHnuSR?>F4Xs4$=(FZ26$Tk>62nWFw$zUb0h$?-F=P2hJ2@AA59-`jxZJ_m@O92=Ro#e@Cn1;R|Qd+aLO54RiEDb@hk`aScfgKb2iU(M(ac&tCc-csmfZdryLwN<{4mRN&kq_kvrx&2LBN@@g1T$|8uLwqZJ+?JuL1;w(1&l?v4xD5jtcpZvI6JH83k3F)qNrWkcKc{z$SAuzFVTA*@uh@o>Z=uhe|TI54gNafajiAD;0x2OdDIPHm0ASrw>Hi^VYEw>*}JxV1(}Lca;Ts%EZ(gg13U^!@oz~O0Hu&8(w&9{Xbh03E&ijrQ`#V<my<EhKJu*ax6IQ+T8s*xHbFYY-5iL>kT$f~f-8bu3-DVw(a+k!fCOGB;MZg@1uM>)!(P&`=M!*%>_iYt<O4Z_8Nx5y)n0K)3$tT$z>cU6>Is-9G(CTKlywXnnMAOv61h9tRQ!r`(xQ(tUQBHOiT_0sTN*ykB0jQJo<Qv;#`7GLMz<X{zWhstI5EP5zA>o}k&OXpecn!^i+@?WfVs;Si;*dLSmufe<GOz|WX5al%LDDcIC=F?TwME{kx2@qF<yZX&$2*o)IgGW(T^$|!b=n2E6hWB74IQ2CZEuL5k`NwUgjoqQ3lvjdb(sYL2jf5SPe!IGch_N8sT>c-p<7u0)IKFQX@ZDkGun7O3W#L{d!Yuw1AT2OeSK5;ybc*Z27Bst#A&PwNm>Pw`vn}&Rxe&%=A0vjnRJnOI!q+q*?cdoaw7-jLVmitFzDQA2Nt$x)S5n`^cd0OMmb|(;8UvXx-M(KCl;&Jo#zA#h1!VZMBr7kJgfioe<P!Rd|>JGO|vsuNh%jquru6a}oFaLms9L6mQ|S@HZusRTFDshVIq$FmBY=Nn`$f7@lmfO?xK18E^g>sYG=kPZU|`zzcpPyVX@E1W7xEm7<Fh<`Tzo9N`fLIKZI!jTOvf!$P5s1Ro3{ut*Agw5($+v;it6|Fu!`;DouB^~Rl0N4$)qDlCR@pzY&)Qk7h8jp$B@LGDDM<<390YZn)9<ujMJA5MFF3|3Zv4#D|S**8a=Y1|$nsE&HZ%HAhhb0>U)VBtV@fwWUx@M`Yp7cHo{^PX_`PC_|w&~8NiM$+Y5@Z8ZV@4sLYX*ugcUg39dxAR%>$$$m~b_lG!DBVmu15pM3y@CHJJ&M#9wTOQ1tvZArg^d2HjKx%-G_mas`qEwV4UDT&w3tl8;BF*@`7OXhEt<VKk;z+pjNt1&CGVjU^^|pHt;+gUDeKA$^1_<<{1+%F_RFw|=zr=^wX-<)X!PYD4`<>kn~wX-KH9qVm}iaIVa3Cee9sX(w6Z^FPMc)wex7rKXByX`FP0g{xQ3Bl4cD~kZsJK1skZzA*V%K%Dr{}oSXi&M-Q;sEH7<dJ*v7TA!mFDCIjziK-{c&ue^j>0*WZ{`r|fv!{|*0G=Gcth>Iu%0qeoBtJ3K#<qNexBlln@AZ0HrlA~qx)Va$O>My|zid|3BASWyPEcWe)rj8)AQT&z$A;tp5Np|hP}J~54hnDPfzqr-V*RsVUhZk;WaTPtrR>(SFKK4~tpY0Vdwc&%MXkpW`npj$q1KK~ib%2X|NQ)ykiPSPOjHrwPii}MYLiU~=(B0(&A65|~3@_zRtZL}4#kVuD$80^>Kn)yR@SY6*xQAFuIZI4Qff&po92}(}nY9^K_4Zj5jqsXd!I-4m-dWb>r``dA9fWa1nvYafT5Ca+zZW>T<3TM60LyDH%dN_);a5kZcdu64Uu8xL=ajh0nAJQE89**?FWIn^B0sI3$>*(gyU(Q{`a31#PDqdpcjSI3NVnK||77fw=ej~Vqt5#TGCjkNvQp3JJJ833jnr0<~QFxHq2D|m`X<zK(z8+r2IgN>T+=)F%5|XZJLFygc&flzdL&SVu{tOTzLE+M@L97NbIv1-*r*$SivO=e(6yp#AybDWi;IsiyhDD^Uc3Ma%3(#kLIxpxCfK(UzjlvSBpRkdOWTU1;vYaOeM@fjVL;4P>-rYl3)FUiJzB51jJzcvp&f^ZfzUdOh;=zLw;!qOOTKAc~7}d{O#<Z2V^Bz13{8I!b3igm+g~Ddo0w7r|Jb64E87{BiH&2=_T5VCDEr==DO5dT%`k4lh9<{keZnc`aflZek%qo~ep>_8bO8T?k!>E=7aG&YX$hH9#VF*r#54V773&3Y(2Pl}Ay_Qpu&wm{q9#Heq$sRhXa{bC7_y(#l_<Yjy6`4VB+xY~QK)S$YKxerD^Jp_>pz8l!@%PUxgw|6nMnS?C`4$0+*Oe|?p%;w~wArAq<DH#+v-@Y1{h$4MOutaq3RXS-Ju$%g1wkXZPU~gO>m|q(ys1r8K=DOIlyeaKN<exMJTW~=)a72;5e`7X-m6HW|GxDuG6#@mp<)y(u$WAOc)m#)jQZ2}vwD16j4r;zhIqVL+^u>$Vs=;}wm98dfpB!EOfsI@yBqAJ$t;|%_(D}|%;6DNl>@#ZfGxDCKO+$+p8RQ%v{8;zJOo}i)mDY}ZeJDw@xELn==HM#Lk9Z&mzVUrduNIKS_Io#O%(MWiR;+465WANn8up4ujnI%+FyG=UvKz2H`Zag5-y1A0YY0B^?bAnD~H-rKIIbuk(~3ON)H%KY|b8NEoQe~>xESsC)n(Lu#(s7e*{a{F0XmJpFJjM&JGEA|Ip*3!Ca@@M<>kjAqpgyqrUtCz#ZP|`x_0DcoLGn9TwH3^5<WztIwh`QYKi+W`r-t54H2l-sZo-rtN+XGX+@q83-Ko_e#g}hQ;2Ta~1S&N2bgGcaE555c_%xd2%5qTh&`YHE(9?Xz*pn^8Oxik64<hV}kCMN66@aKn&e*_YIs=#0GXE9%L+9k9-OrtiUD|)9X)~i`#FdkiiyWkIdqG%2SEEmP@9KKii&5+GJu?GCyQY$O`0WuFk5PKLy%l|M)?c{IJ*Ik1c9^tuwaF%X<N1KK%NE^wstD`szdY&Cl$+=lL!YN5Uai>n=gJ@R{ngix9%5(XQJvcliM?kml6SlXH&>3U=C{PAMeZaR<F*^Q(f0pQ|gl&(O(Fau(#6NM)VJkBFI;dCc}mr(ciZy4f)|)3aAU@+oy56&<@nM0dF_lu=1EWM~821kstZiwyg&mGVpA=Df#L4RI!B3p}HsHZjd=pR>TQ@ILo=b}gYPrYO%XrxRv6IZ$D1&X9l5sipO7iR2%-&2OwVBEq)}r^(>n+C2WGk<t{A1I@I3CP5hI$N)hDc>>D{Ymfiua-zGY1<WJ|5h0exdsJg3>uab*B9f}ePPVR&|HZR1N90oq-G-n*g4igCyuEwSl0XK4oq^eI0Jkld(H4sqM5Z%qq^=6NsgZ-%aL;So>}_iQ>ujtUmTCo4_HIZkh^XZnh^FPcvD^w(*E71JB-YRp8dnb%zz6@`;9V+DQHmSO$E<w?ROufGH)~k!bg9NL<2ffY?SQe6Xr6{Rz_6>9n}C2JCrau<vuc;+4n`B7z?uBsDUzC-7#Vy4;Y|Lp=yv|Ku~b|0sdzK!&r@CY&IHI5==&lebOZ6A?bdq7=#*Z9?oqb^Ps*yOL&JhKXV;$m?AY1GO^_WW^vS=lY>Fjh&e<c$4NWa;UhUy)EPYtn$7asRwHxUo#vsjfT*=C@bs~izSN#_akSScL#cp<$gHB_NGKvE>(QOD^)l0U+u1U~J%wn?m8IipqK0s+@>#lySX`;5mF7^qsx$S$56Y{O(Fg|BKwwnFccS?}EV)y<DC9$x(hO#wxa44t>p!YWkXoQ7`i$nwbyWzZ=e}LyFh-&(JxYiYZ4P;A>Wx)FYmeo*|Yv`Tg=J<A<tR~-M3E6GG9C#lzDti>LVup2t2~u!xaYmg;TM)qReT4fy_CW>?WQ)-Q|C<TAK_B6P?BK&mcUou-sm!)FE~IBGGL{3X3*)^dnx$|dlR_ULzgG9l@xW4^6W?aUvMTSG1r`lmjBO|GjJU<SlNi(+Abin}EBzD3ae6-wsUj3wIFbZ+(Gz;wauIKU6QsD^1=#Pogrb(zkCt0gWr5j@&(T-cbs}_|>FCpfkjq@ir#zuY0p?pI*lCF9z7scDmZHHUBwJ@RVBy=V*)H>3iG6IibUH?tSi16+)TJsQ0ehR!+`sw8b}~!;;${h`y+SDDP?yOukXkaWP(f~_y6GfN;j3tO)YWx19j(hn2?Xb)etjdSY03w5ojb-9iN6z$H5$N7()ta^xZ+Pc)r~47Aro7{0tFY>jq!*w4J_E{t00Cf<Z0qOmNB8Q$MaA<3Sx<uocmIqzL~actp18h^1Oq`OzHsBdAzg{aX_F%uzbp|#KFqZAt-r7VA-0qz$Tq)^n)XXH4$=2LW_BZ4D)%nb4oHrSO4Lqs9lJSFe#f^h(5EsK|y_rsazGWPFbUw0(fyM<6VB%iH;8`C2Hbqoy$?)evz!4dRzYzS^$TuPKY4N=G!&m7`T8zhV>)yryk7z!l;L#S80siXv3mW(wLLqjMX3m9KIt*R&(}(h2bZHfMhdr>Aq6lhZk&SxGrUyQDHhEcxZACO!BQ*3&;~=MB=_W;-$#^-2he?OrnJxkzl}l&_7^7HKPgpY5y0Q%VzK<L1H5WsSqt(%p>$!Cnxw@S0SFD0LjEqCYsKmPd$-<!)<x>N#i9%3@TaG7fmK5odxh+VT;^|*LImNy66Ifd&#6*M_eFo_#PQ7ZO%m{*hP}V<atK$#38}7%yziDr`qN(2qn4^!|`}P+837u6=UOV5q;wbMi#>7Gi_%IPnDQEIHazpT`#3u2OAi|KJRcO-NC8GJ_7~Pt8yLvYZ<~x=`zw=0*O(A)kA<L85713408#pDw%<^BplHNhfE*>QGVps3Rx2*7Bc<BAAcqsE0IhO>MeJ&cuwwS*e)i_)@3T{K~G^GOo)5xPetKl3e?(cggp-B^>SF#HJk_wa-Awy{9r?mo+V{an&rHM{M~JJJwwr4aAM@w%`DNU-NJ#^R1hUndzLVozUp#Yk&NSRD|wks&*n6qU^4})9vdASlLk)-=A(uA!X@UhJsVPmr|)heDvhJQ5MrS&_Cj8nPEC>iSOzDoin^bXDiLwC2bKu|-eDmU(-9j_p2<4uzGnfP1MOIH8w=t9LABlKGT9jW<+!TmxUiS)49{2w8ng@2*bIlbsVq>bq~Rd7j!ghHs_$jQ{I~|QuTync{CwS$T;hw&n$=cWnW7K4>{Pj*f<1X|_LJ+u@x;_3E@8V4!|#|tF18}<_*v1HZo44rBQ~0;=&x)V$Hb)rR_jGYE4&Z))rDv&5X{N8=()qoQU5g8Rz2~iLbI9@w#zqVxiIL^t(MBzD)0cPb$>3bCv}amzbM_h$03o4>?#8`7gTOtm|^}G&6v|rT4)!xUtr1CXL^FehCQpq+DT%)ykPZUsQX>vHsN*L?Xj~w&ZUBh(=<pnZ_cG9T_l(?NpACwg*sQmP9>-GtFRZ5<f2v}%<w!mtalH#+)=O|qidUnycFs>j3hdZw6xl?oM94#UqLIZL5WE&?u-T$V<C~ZLa^N{lEcUz8i&PXdc@(CD{pX^6j$;au60&8*&K42V5tbC7&<OvC$c&{{J)~WS*JEqZBZ^d14W+0Ghf8!8|=M~><8!`DC%?zuzxIf!?Wzx5wvn{rdM`TO*7qi?Egv0m1ZNDqsost09mOEMjby)Z$AT+kE$)8kWZ;LFe-3|=VDmm)31^#^`?$@k~in6e*<nq?h3JR3Rx-=ZXWKl5n@c?nnpVh0CsFxM5EnC(U9YT0CU}eLJ8i?cm(dab7~JAry&3uF%^BO#XXsEfHkUPEG-MOo{v>EpExsUniV+P5xdDuOPuHPSV0s7^KK#O@6OZP_T>LwF3)5%M5QR{`7lQ?%9uG*O2(!q+)J3UVItQT0))^oBAD!~cs?9bb{?#|DFH|yW$75(XqA>UZYZEoPEAC|eX*Q;1!IGQF`R)-mWTz#1mRuK3%M`pLRLVqp!{BQ(Oy8sb$+3T(6mIDQ()7o@$skI7hv^<@phPn3>_R(OX>9c!Ecq~u?c~UUO<LuU7mT@#P4b@S9492W9ZyfCMg{fDM2?{Fl&Pc(Y=+EKH@+o8^JW=66lPoA6~yLYQJy=)QgkMk$U4yA~TfbKudDo8~*CdGW&2>U5!%2cvKD5Nvp|RQos);+8fgfcqf3sR0dl;D1<#{2Y3X;^f3?K#<lh)@dQS7U}yw1;g8946@;mjecmAK+TksYParCA#xRJEGz84}G<v`kfFlP2@!CQ~BWYsAP~&+#-y;|4tQT4^5!yQR7gzWSwHfvU1BCbT*$x~?hq~0PXVDUHxpJ7@-v{<dLr9|&U#^JHeGfow1t=Z(sk5?^w`M)@9i-n&)&8{fFafaz{p__3gQd{hf#PMtu*BYciIj-7m|odX;F*huk+H$gjMubo9~5P$6iCGLd19rU28Z*VVF;ehW4cKS^`5Y@^X&$_2PB#Hj*fQfXCM@Wqlo9LJ8PU42oEb;(y%s#i{M*8EHWAtr#8fIUns?&mYXoiA44-2?dz#8J?A|8Lzc6_Jtqo&>v^^T7^36?ma?TZ8>HA05!6)Ak-uP>&5hhV>Y?0nSF~|!nCfzw{HOYcBd1=wp3Z!uy?5*_PeR}o%%|&Tgm;Rx7_0JP<n#Biv#`ggbP8|ovtfkC-z}*RNRK>rUQAqtmNrh?Etya*wxnh)MpXR?8@onl1^+0_?iV5%0ihRA@n&7VT&4baQH{ioqfVz4j(;@DL)?PU)Jkant|mJz7thphJ(r{ScKm@aGCMxA`{F~~i@$+rZj~bVK9&J0as#!8GmRgfs0A^aICjlvj%u*6kesDOqwq^i3p>(~C5F*ooN})gkofk@1K?o3;$cD)b)W;2VpXu*!u;NkV3ir$;j)j%M>Q^*li~_Oz}&%GraHG{bg$?K(==4AE{{?G64r>I69Y^4_3MxNawn5+0>*MsIB;_kMzJ_3PH9AYk$)SZHNTbsm;Ay*2Xv+?B{rAI6)FqATdDQhubR-bH$-&DN3|g6V09x!k-Y<bDM;kt77yH2qg~9yC1?qEJpw|NztMhPHo1`^a}p2A?adG~BWzFlZ;)h5sw_2Am5MqYJo6h_?tpoB=Kz}8)C-eo3oEaq09Q)0CTw&UkAPq!f}W>6)XNrYz`Z^c{D7PrQ;Qp}P{GfUJu(_2^DX6BF%krP@iB7(!(r^s0!~Rbgt5zlh&x|0eE2)I+gq!;+Fhw0GPu;7BlO>5DwhTA7epPPbLyiCRW9BxO;BFF1BUIFYjN0`nGm*}1v8;ZR9>vCst-UbFQeEnvwrV|0tX*5t`3nMZ3Vi8?)ng`=hQDB18AV!bv#ViB)>tnU~T*#R9?L-#JCyK)uQ<f-eMI*Q|i0gvWc*KCA4i>9^Ppdx`+jK%O93Epen5SER;R{fS!H@`r_g0iZ9n@Xe`YUM>cD+VA1Z}lXUB*IAuM?$0C;k{stt9kC@{%Vp3Nj(&Ga6OwdRPu*CH^$s?cLG+-6in5T%_+Xqe;u#VMn!d*Lpo{}unz-yZs0i=eaZyL$EJZ_c|cubtpB<y|!SV50Gm*ujsC%jrZi~&qo@rw83K<gxVJT(3!AX;TD<EDWOoeBv_&Bo?da^!XlGaf;jWS;=j@d2KuKxH5C1cYe3Za(4$@cbZ->nnq)bh8((^I2X3QNBa}YlMNZF>;hijQNblG5MVZ+B=CCFI*YyG_8PIqXsg5%{<LQ1=ynZ7GyDq(gA?O*OF&l9$RZC(oph(v~rikm=n<t7=OoUeZ!1^8;3z-g=`3muw`x&6wBK`LP)B3c5sL3)}N+Y^mZ_;JKB+T2oZWPlu$Gy2xYCLOZ6Y7_5mS#6ICES$oO@Cnm+F9SAM0gphf`J7qAOFL*XW0mekd!^&ENWlKgm4J%e22p4&hc+Qn7UV@)YMtpL;=QV4W<nkr#q^VRA=K$D(3H84;=z^o33_0Z@P=iTU}wD-u(6XB{D>g_aU@fEp`lA;=)&^;HYql;<W1kVi=Es)`sra6%2B0@cvB~lU{WXJ{6%7sESO0>U*yyR;J9bhY^)YdZ2-vY*^d74f)I!dCuy~%}mduv29meE`Qn-r4qNI>3_wUC$iIwQg@j|x~3QLl8T@`jBk@czpNRCs1pY%UsVR0!EUseFw0yq~{}gtkQy6x(+8VAZrL`{><Ol+c3V8QNVl4sR%2KdsP*eNHc(C2Jko!6YVw^GNJK$4`W<y;rw2u$o^=#{Uda*uEP=m=X*ENPxHhq*FOL0fdlS-FI2MsJs6u7!}Vjt(9D38C{S>cI@FTqo+dxS1gtCZHkGs;;j6(Dp;PYRfh`|IXDQ_93RR-M7@rVVY@A5Z8yN*l;If!8&BK77_4ZuM%G*b8HBAkgU}}DI(9n#gf@e@ti<~`zwjKN4r#BCBfMQ^PErd&%uQMCB{DyVWljaM4xCsa)zE_-WI?tVpAxFRJ8MyCSU~or1pF9l!SDL!V*~~$p)7*Ox1()L#cy=+S@Zy0c4+t;II0jV7}ead1Sr@8g{irqzLR6n`k<-@NSqJnKt}<VcX%#$d}6(}Iw(~d^5MY*rlukPO?`e^l+bu?<p+)0e{9Zh4~di|jl%;WG_XIr7&eME`jaAQN(+$r@BBr;v+3!pCu#>CKTr1rq7C(+!2eua-b&Cd{V&*cKtT+9W-DmU$%O|PTYzgi7S@gyvMg>g-~pvtrO?4oC#J?Tx<r1<8fyGK`evG!VX9f9jZO*FQBOm7G-$K&d^g^DNN;wXsARVdtSr(P{a$*4xP$@nVm5t3g$4LcTsoek+LfUMyym6RaXF4s+r|BIOI#EHL*X|6Y&;Jq=ge@5m;{P^XA42C+~3W#f*46lp?g^V#VCbZ^?n!%z}H?8n0vgWXZye7qO~_&58$IfKcRhk0^6iFgSK__{C%(4tIxonQRN_i7pa8<ZV~%%+bHYD(poQAdNcdz)C$?if<~?Om8V~7^P-$~l9)!>XwSupx~GzV>F~MBBw{&C(wXR*y}eDtl<{Jy-m2vY*XxB)pB(CZ!gBR26a0+r7qI(!!MU}oD>yRcBU+h_wod>_vTCq08xj^2C<BHdL7iX(G1M@l3;>)8P{JRz;V1z^Mql<Gp*ED^e0<cqquoTUDdal83d3qwg`XE_*?DN<J-~PS#~)rHJ!OnWJQZW%(xgjp)T<N%Sv1e9LLGcKMLt{omRLCpCnGfy9<`uU$e33h00Ivq3bs^?&fIPd?m%&|r3$&5BqiZoLF`u^;9&(X5V_?{jDx2Hbbql{JPDBiE6XFO24gF-^&aC0dna;e<YN%v_?2fSI}MnJr=Kp(q^mAr$VO1rx18#GDk?>gl~r4$)@aoU*c2sKTwQ6`hDkVeQ%ilgmFW-@u2R(ns1UqTZ|^=bJ71F)I|a`0Ay|%i4#)Y>o%JQw4A-(nyY>=;;>CH2p)Ae|psj(gciYpfM{H@+xpQm$w`wn(dCfFV4}1q}3lNG!B)c@G2@SzZjhaZHQ7{*k6SXb<c=n33Q?gi90J`<Jq%yn7xnqeQBb<2`nA8glG6flgNRwtYGHW8CaHkL6gA!+n8*l2-Z1XmO%?SbT+r;~cxu&BOzs8c{imyM+6>JyAq6UPbOL=)qugw=4j9gr<8CV{-KNY+}FTA#rw02VRxYModws`IW-N$a4IzW(mRs?-f@y1~`vy^j4HA_<*YB?pEo?zv{)_oSbo>E%!<b`MgtPG-)XM^P@=Vzy7v&QK*kjNR@Xf<gSleyqolu*;$4{0lzhpKSw4Hf8g3EGxrP3Ao%$j$K<6!X8G6^u6HWvDel9nOQI27NF4eO@PgmbBrn$#07q?JBK|TnysntYZE3gT;olhj4#{vBM1L-@?^n2DKFbVfciswlYW$0dP$kj+fC<m#L5;!qU5=w_br<k_rx@QOIDfBYDrqI$2L~3#$`QDh`~(l}TJUsBwl*`5JCXBugX=HHl%-#|l`J$%>xJ>oKclAoe;Jl~+_!IG4UIAtT;*yX8#|iIP0%dD&~gndl<|zY`gqH<{1%bEvqj!N4W2t}I6+cDhFOlP#G-`D%(ct^gctT#RgbP!DFi>RvBFJO;=4p}a6C%(WXHh2MQl+FkmhcwEAyrJ;8BEtRfpP5ba5B=*%XFm$yruH9+Tz1=H{;4rb07Yc#c3;NM?6YWf05+VT!!~hXe&|fK*1$rNF=mWC{JM|&$(};7TLIGp41S}bmJf%KvAkP+16DcH32?A0WiP^ze@DBW%#azfHpu6f2_H7^m-FOQv0gSo=>Z=qXPT-J6Z7|Fsh8bp<1336_8?z5bQU6o==30@m<Y85x8yej=hIP+@{znVeqxJ((DjWdHuyZtorEC?IODlVGrMFB(Bp)Pc1~bfr7=8g60_Xw#0oxNhv05ExG!l76ZyVTVY<5{d_f$Ga5^)_!aD{bP?!Mi(<?bN%2=|V?3s70lIx!#0$~inJLgH`lP6SD@N*RF*8ZPX#uT&=lio`9S6jM&8)hgv9mJPwj_2z56xh-{wFP;=d=Oa^%Uv?1i{`4)oLO1J^RyrU0YrMHK|M&HEX<XR<tF=Bo&w4Bi1VXVud)jLw1X7n$fJ*=msa(}{BGgtfKnSH2O(ZU$b*8>(sQ*kY1&ORk*0g=2j1YzL0EPPh+ET5be%#>J?PMaN55RbV1-oL4+7)qX$vJ;Xj9A#3;##Vy_Sfk)J=g0^`w!#nH^cv{NB3t?`u4eiJ|p6K>#eU}Tu|ijsRZD;XS%{r_?o#B*Hs0s&o6qnSy#yU!Z3rI%nJe;e#wA=V<D%eRvjM_@YvWgy*42{HZOqtPd6E)pdlngh?h05X84m(h6foiOjTv9Ac3Hjc1eO%{_$qW@D?tR)p6>7c4>FciNNj#$HvSUWEd1w2THI$=(~|(0;_?+0u>+d#%6&AbAtoNSlM8+B4Dt>gbP}HP=SU+tI)uM8nA|HG$i1FhRhPRSmLn6(gAjEtyKGQ_9l)cQ#xyAfzV{?uu6fWkp+S{t>Yj{c_ZB_<%9+y$)pyO6PA=IWrDJxpdbomQZkjKG=GccD-#YRpz7_3yNI{hV;L!GS_ct{=^QN1mEQJo{cInDEbe=6mCfza2@pOaXK>cISz5Zu>lAKVbeL&c<ML!)W>c(AtBLA&XX>VbC4Q8jnst%BnpVQrv&IMedF7e<#dXHlq8zW+N~>=d;`|)1k?Ez@+WYrmoqy`kI%)hA5eGA-aW%DO^ro?C*oPX=e&+uJeQ0CNFkY<KTs<g#Kjh!GO;WAJnheLr&GmJrx@L!WO1iO8>hBb~hP9N#bau6bq_6Mz{&wirl{niH*KS|nd!$XD&TKw@mz{{!`7Fs)Ua3)$C&N;^@mDUb?R~Ae>D-fgaJAOf%*|vvA7-p%x;PUey31t5O1M>Y7G+dqXiAjqtv0C%l5EF_HKrM?u{*JVNEE?NKrSUi`$UNgMe=r;_+HFgj1^rwh({J7?t$-t_kC86MemeRSEnZzekp6718ZJiAwT)Rl^B-_v#4Ji_lBLkoa_wdneP-74g1e0*tOy2ty1NQcYJE#%63HCrOT7*WaWNhLH}4!<D40Ux4vaojnk2MAJV`LQik4}!NQvRg6k@A^4jtsFe5%4*|E`VU();j_dX9DY#k<k5Nm-Y2lx4tFYHQnA%zF;0tN3$deyHE0)cR@4)1#qT9=nLF-=FVvZ4HJOY@{7@BuH7YviL2cPuh<CaX$lde)mptdEsDW};-`DMqGt>P>37_-cURU=$RTXjvJ`1{NDYJ4z5}TdQ}_1zS>#m7U>D1vj?(!d($O8m%n#ub8)0R<H7nzH2Lni;%Q2q>X`Hg_ib@G44y;kR(BGW0+_!Bp`=gw#q&Mo#e#+HaG#&O9;}3J}2HVTC8|6@BGUt1*ew|I-Jm*^PrcYwlNn<vx=1!Y>#|y-{}4OmTYCl&3nIM+myc)RVKU(Vqg~%IMA(~_Q%U;Q;GLwR%+SWUU?R?M<ldZ@jxdG;j(M1|8Lhu#ity^ow_l1Lp9Axjz+%OaD;?dq}0g-h)(1(UQqjVzZkQ#^X<Mxs(G&kV+>>&#1?2fa2Wn@97u>9%e>dEPV;?SE@pLCVI6PTQm=k9{$R8Im%Dx(^S4`d{_E3<G+=V-P#x|ao4Y#KMdxlEIKsiuxuoQT(D`)id-)R8Ia#O9NmftiAO3sp?~yi%0}n1zaM8ht3-~;)?s_A@3*>@f|1p!B_Q)Z}skB+VFyT@`(;*leHmG1(`+D2@_mUFJBa9wH_h3A|>E(@#pkK4P#V-jotuGKt%~CPC13twt6tBdC*wtbM!{SzXA*m$#ueEdguRrmvb7D{D{(W6_$n!9S=Zzq&o%TbxTI?9&{1FAT^yWCRr<&VZ+v%8M8R16)mfn~jotkoNy|+?*DW&(m){a-3ew`=9*KYUHiho<d8ZpXUDz~lDY&GP3wNVE_5r8YK$rxX_x+>RrtgB<yN-L$XSbERCn#uiRO&BzpOf-{Lx|HHXfuecdjvdP(3T9?7rWtE-eQ76&i3C~;iDn^*Nq0$>RFoQ)dy^SWjiD4zrBWfd3eC?9MfwTt&jKNzA;<jW5Oas6sPPf*vGGlYB5pF2kdz=2#N`1fc>tbQW4ll12dlB6d65tv2V^{a!$SjN00`UJe8aJiA|)lo%15z1rp8OiH#_8c`$z!GEyBa2gJZKd(t37pJRF?D*GeT0-P$gd$V!y(xULmeKqaxq%zF9#B2Q5-H@Q{zq$Lvj#h7KzE!#MYiIbN+N}+FhZuoJ}$0Pc9-t=5XJhLpzIF|tkwVY*@1jZy*OD))TZhM50;~d_Y!aUt8&P^(N2~BD;h48Iei0p8v(tJ!Y-qH8jiKSI3A=H>CyKF_u)XqybYBEi_O&*BjHLVrn=X+zl^|Q~-w}`RbfOvdtE?qIj+S>W|{+4l&0&e7<>@0Zla0zu?ojkeg73*l>ivOD2gY?LEHf=xG_kcj}C|lh;_+NrRbp*6s7e_JuN-4eU$9h1zT8ZyV&;Nhu6`sYY)YzIO2ebgAKmZ&ZkVxd=crX-<hJhaF2jl@s7K)A}v~VFD7=kf~Wh5|;AVL5GKmrVa0ED%Vv%U%~NsDHDm=t=p@?qinw>Fiuiguyb%VL?nfG#{~Qf6&K1wa<IE_xO=J~Mr8*y9vES3Qc+v}6P{y&i>Ms5}u6aL}83lXRX+UWRQcGbl`0P#|qWy2E9bFXDP^TN5S@KErZL^GNdz$k##>n2<HbM<6~dUi((-CpSi1GGKL&>bM9VS+3DQm}GRZzqj__K^r^zhFM)3vCH~+LGtVe|B9E?l4V%{R^nHD{v)?C+jR!_IVIQa2N8#o`H$@F?%a5z!f_IwiFwSA7hz{O&NR%@&7gob<Q#**u4Kr;heM@(EeW?q@o+=>mMgqI3xKmx)#mh}{wRBs?yWWut_Jl6L8~2shahbYksJ-Gts;`(Q#|k%i7@&=WIx^~Z1LcE6J0_CD_2lYF3)i>CQQlGxY1*#v<bq+v5W>l`!9Yqk9|b4n_n+pZl6@yN>TfShcOq%bQt_xB1*T+Y^oZFDWg%{)c*{CC6%-UJwP`4crw`FE#OE6!93(-sXp%JHG9ZqytfUi&ViVncHZx1HvF!+t|ne@3yJ<R#2CXYB9(81(PAjtW`_&9W!v2z>O<w36FVtCyy*3Yw$qYW15HoV^9(4Gr3o{0ok+x7Tp(Q*l$?UFXKgmq@*rhr%+$@5@-_Bv9ue@f*Cu-fuA<g0&1}e(U<Ux$WZ?_p!xo9p!Wq>Vh;C3oVm?_QsK%F?9mx?gOe%aOd{!U}MS#~L41iY{<EE%*VBv>T5T@vyA!%$8f7%o<!uL>l81v$d%Vx6LRk~iDZIk+t&sS%f768gR8f!@hRU-$ab;t{rguH%2!hrh&x297Kflc5{a$;JzUtixezJ0D#t_)MNu~2t!uHe%6tin%YQyGh9Tl5Lw7OG49>)mz<`7`Tn(l89fyF3b&U3-eb!wLFarsrA1;jYdG{bW{)e#Brw9p9phK1~v)Lyf8&Uok<N;aP2+h#378_kn0=-bi{Ox><lW5fJ!Q+qcrDrOhtgUfxZmi)^NUzw&Ywrk<p?aCIT4+u*B$)X}^SX~_3G+Tv;-mNR2icK<YyuCIW5USL=ySho~ih6CNWv+;ka59nV%6vAysA}YEH>?^sYH#ngB9E3eVf|Fh%2Sb-kcToCcvWu@BsufuzS#e<6;#@!BKKFcekpkHWEYd-qb3=?;;;{*-I||=OXi*S4%3g+g_%$>LZc$=`^7gKDiBcG)x1BP_IrG(!Y@TXIDlIA$ctEMPgrcClQ*yln-rr?G4Eg`nbA>eT!lu1T4VwUaXq}i_cf?vpAGRX%j6;SLvvXH#+~;fRs<SD3)SrYL#V27gGYxK+IigZ}|3T@I`rYa7S7dF9hNn~aVyAe`Lb=1?n=m#4WkVdu@B9Me6OP7>mlYhK{k(NXN+<YhO8V8jSTHz(Bzms@+d?XAu##snYW^>3X8N9D*Ru)~B(b%1u<pitmhol3+vKGOic#jHf@H)FK|=coJnERslX-Vg*)Rc6&ol~K>?6OIQuwF+XR}GI4ftv|DQJ;RZD+7(A6QfSBtj|^Y?`{B8p;tOd}_5X8h_wRH2<uysYIu>lra2@Fs#N!@8_-%7YO<Hdg(s^xfn0K3a?ZTN8-I=ryvhKJrHE-w2rj#3h<dhbcsrpwS?;hp@toZ_q)L+&@|v*{-EK;&Y4QFN?VEx4XKO~4-;eoH~x_g;zuV&SoXT4OL!0oIUUc>2rC}Qgcau8Tc<G7r=o`f-QJ7eiyU^(oNWeE$8GMHybqRUIk3k_#}hHJA@oWqf3#siY?CY)@cP{hoUP`7s3+xvYMM=C$vjuFu<bkAr^s_R{v4Q5nlTt&K#2`;Fi07>oDUVh?bEF{r0JL~Rt!s!{jU_J8ckvwydB=fpTzyPX+72|&*I=jAyS<e&%-o8Htw%cgdTR{j2Gc}@nmi2(+XbWG!2KoHZX9H_{9D;c&+N6SpkV*?AIB}+3xrdhx!ZMpj^TP<%f1*nN`{ommJ*0YT!JHC77GegLFCA?eIeESzz$M@4gsdu(A;HJMdd|(kUeCDt?4F+V)uxQvk-KSK(j0;X#YQh|UJSDo5Z&K{Rh$_#tsAzXQ%ugR%whEjbv_>%WRD=sMiA=pCg9I*@Ek?xc0PJ@>LDNbSlBgMnWsKs*_%QjF_2#P}%76S$<5mrIE~+tzLf=R#SjoO?-A3=w`pf?>6Gxc0D@uK56;imbcN<;IbbfhsUgk&sl)0C63ef767rZ?~qzU>G~|Op5*;>>zr(0Z>uWgiv)b-A*xK3UGIeC@l|G8LLXTo$y3lslF%K-sM7q#)W4&QN??Ll;vbVra~;}V!d0WcVMLJq-93wd%_(nWcJ{ij`SIvY1nO9^nicdkKYLGp5ws|7A@69GbwlmQ*w8C$O*XVQWM=cvCO~Bo>aIRqNuyvY^R0u6nl;^Z3nEB!U{Bdx%ZI|fW=B<6OI|<gMk`5xNPeh?=Tss#ZC6BLvn<Ok#ys%OYKNMMtaH%MrcYW6Rs5WVHUK3SopXyu#;sk^pP0bdc+sb{2SFA!(})TQFE`p&jqI@r%b+Wx;@{X9{m26J3wGANDTlzLfY-H<L(KI>_JqpOm0WL!pLK4!_GzO%$nx?;5rRD`QAPOMAxAE$GZ`GFPY<bA+G+eVGecuMTZvqbfS|SBAw3;$6IvzN~zLW;`cRCLgT)O`Mo4^tx>WqNlE?TgA83u*l^@(0`zSPB}J2&2s$-|JRDiM+LE#{SCFla;6Hebi<U1choDXmq@qE5#qx+P*G|Lo0Sbn4cg{}W?c8L`63wtF6PxpJV3h^>Z?cmd1qm+^f810zJSP##80#d|rS~G_B+r>r(<rEu$cQbz`m&2Q4uowkMEu_oWGMDwBe*OXEHOMcS1;gg;zL$fd727%k~U8pmqlS>$T2TMQBX9GZ3-BnGi6variJ66Sw*EM0MxY#>WVa@2Vu`tEsvZA<<?lH9-+Z=`Xju2Y(c5E(OWgV!Zuo;s9{N0nAE_I{@3)iK?S*ti=Tp&>d1mRzE}WY+91}jN5flNTyKNRn2pY;T2LC6hltD)_4J*G&pFo?Dl}Da1-e17N^)o>o}cxGY*;N}+foQA-v$@9VyEWgb-en}H#Tgey-7!)#E0coV!Y_hny4v$iB`drlE5As3M&l0iaHb;OYR}%I2Fi<P?fcDQv(cZAzDL{_G^{~+U`nZ0`0&V|EHw86byPmh=PD6MN$?=gyNJ!pVyuRe`&h#@9-m%;|t%d%1)wwgj?3EtKedLs8z)>8bDT%r>SJ0j(khs4W(DOoC<1S)t;vQW^yyX_=5luFvz3U1%D!W6kkgH^Dp~e9<7kvyYand)RflTX`u8FU|N$Mg0-ch=}aVEgEjeEm50x$p?&7zBh!**;8a}w$>xo=3bRQ{(Q;J<VrSU-%S^4wQO&N$Ao!>?)9!huC`BeKt@W35?kNT^pt3#&IRfSa)Es#CKWD5JT?A%yf%$<8kzkONfUsqh9R=g@4&ZHR0@bOVy`oo|`=*VM6I3uK#&HT{HDs)P%gf=Jn{2lG40X)Q?{akYDq|RZEt82+Kf_Y2!1yEfdK1KjpGOIhxrs_=)zG*7k$|;KP%H95e7C%{lzb1$(fSxi9aSID+y%23cmUjntQirJn+FR<K5ULBnbV|!rR~7Lkz^5Cjp!C=<qv|Y-&9h;bA}XSctk8n)uN>wAP=9RTsRrjr3s`Y!HkcyjI_GV%08*g?lvog3C5De0kjsmi9-)YscuPyzik*(jWmO_e5i&kzNkyyH5`+r&<xL8B|?{=-A*2OX}@Y$mwQjKddF1DKeQlz0k8|h#xEOgxu8}yN?toq|99i28i7WR9_Pkq48RZ@*K3<<t*%`lq{w7nNT3LjbD6N~x~EeSQ(k~zdltdM<v{#VR0x!g=?|d>1sb~MjophXnd=2dBf3)7v%kAx!3Pb8N)XUL!F9Z|D<Zo0$0$I>ybVg${sqJ#AilVg@OG$KheS|QZx;iNDuDy=^GxF4rygR3pIr(_cTtv%U`rx4KUI&EoY!-@P~Y!67}wxL=TG>Cm;NctIBA|%qFAfxAG!}uy)g7oepPYo`Um&Mmg`B&yr6G?nu*lyX%mX17KcKABC?y{n80!{7_@u{_8sQo8Ue_UiW$kA<i7If`}|t(Twluk!4mDKQ_p@!6J#4DvZ}<SG_z?4;=$ani?UU!?%^O@hY#w{;^&+To7Hs5!TvfvE9M77BW+<cad`2ab@=iV^(mb<#Q7B(_cDU-oh8}h8$00XYgt`&{*@pAA9NOJhF?k<?Q_q?Lz1IOXA(%sKdPA8vmaFq2+B^$Wdq0MNw<q9<24uAOyG(a9+%BrLg;14$gECy7OaIh620Sk(jbgGrRjx?8A)v8qVnM<Of{M<nt0a0vDj`Y0xn*le@ZZKZNlSj=*hf{kF0nS9kWWE=w(yg%#Vz&e<v1cy1C}|2nSph6Oa{i)MU91adI)RE6w;&*uzok79<B-py_eGpswn<inBLP%+z;1e65R(Ka!o8;W}dd&htoyMueh-i*2UrHy%50;*sZ_GQSRC{o$Uv5=zD>SF=8{q=4y#TuDyIi3s>Y_PnKP5LLJ#hUPtmTW7l?kQA~Li#%n{fOdsGup2P8Y+jJ51IbB>K}qZ>w^9N7Z5E5an0l0?ZpA9OyAit7_ti%XUeg>q8!wV{4fQ%c?LPic97#;`Fu3!z_pZs-)r3k&kd!PSOta~FgCx0i1NL)_KXgh13MheoE|9j8*b^86-VQOD5NKU|IzsM?rGbbBZQFqGe`^M*x{qYwk+;o~b?txNLXs_tmy1%rG~1=y_KiH707blRtXt9}dE#M-g7m(tL+u6LBXK?XP(?eB)^wbH%ke_^z@N3L&H%eW`6??yd;Q`Cxu5)k-y6UX+Kn8Oi+TB*u3$-59Sw4p!cdUj(V7DN+h?JH=W<6EiHk&0VmTW1_Iqx-aTLL||A2BSDQvHVmMJ!`TRgEGUKjYBHP=82;BUVp>QBxKY|wN$`a_c1o$T*x$J6BxE{R)M>XF}V$nLZ397I<E^F`S7n6q_Q)HsoIT6^>Qxxxrly3Y_Xp*OpBC!twIG*#RrP!$w0nYwrM)J31(=tPE%A)147*hTEN(a8hx$VSa#PoL5WU5-kcLw`jHZH)YDMp`4$2?;qn8yiXE=wKTNK<TpKvp$K7d~0a)3Eo@bo4W6urEw+yXC2^H?t_UUfZE;k;9)qKXRn`^%Wo}Geb;b>CU!nZbuhRNg8&W%#j&KOFk~KMh!1~W|Dk<ov6)m|Y(t0y*jWh+pb@Q+%(63a&{bYN&Sn;gv`SmLQ7XT8oAPKyBvtICz%L{<5}{{agngIVK%Kk2A>06_vF5iZxRp_+b~di3Lc5_to$XCn&bsdfeT7@2q+SPyH9!!Qm~KOU@Qh;=xdTA=wYcYC7*I`t_4`aH_<eUFJ8#%&GvK}=i1XD_fF%1weew^>bWhXG;qc(68|~4gGNpI-W!%@T<9#VTc&s_jiQ+9@>E~$*Jh&|WIS#R{9s%G2)5yAB-2hDFjk4YBt}!K+`8NTUwzW(_eq#8lvP3mlYbW&rqeltDmm<8yiPiblLRyFmFqV{C3UT*8V2LVxONP&uZiHtnEfcY-gJz;aTanVB0qRB|7t-t^A#PWMw{F9GDmxGP5=a$PepC`uw6oj)u$w#IEeufFzVd#741C~0^N?thc~gy~IOVW&j4MD2h|~zvfcylz_pAMmvNf*J+i6k@Wg1L>cqPVy>t@lhaY|~^K7eA2H7zgkyWS)B2mjSr+>X$f36(bTdm&|Z=W-i-JX-Bq2pN~dH+>j&!mU`RIgZ=3Y7@jX<ivbLiuCmaNpl^8?#1L6`F3hA3bAeLc)~9H$7d{gRoWEK^UjEwshmilsgw!?K*`ag_MMdOSe=Fa@WPBvQj8V@D!Baef{{OXHc-YrlU^tK=?+2|%k=?<e6caho$!W@Cgnpp7f{$J0p=_J)OM&>&&`2A;dwt9;q;ivbbt{sQ}CK2)-AyD#=(>;UJ%`ssFgHYp3B6{uNQxiiJz!RQ4Ig<nzpKaw88T<(W=VD7Lg~dUInISvIQ~<FW*KIt`qSK<C&}rQ?pAmGa81^-<yzp(+bsiXzswTVHB)Z1kmk`$^PiwL0RNtHz0GoRh!n8h?9(%nuxUK2_`x+-jH_CUTA{WltixOfjKphB-yP!B^zkxMMdp~!l!Yr;|G2)F=q)t4T<1eCK8>99wT6*v-t9o4xN2O0~gJ*#{EsUqzP2Ej=y-1jC|D06SPg>l{%l=h@WwiPro>Ip@sKSG$kyWdu-~gJjtyz2#XrMoYN`&|J$@iw+hYd`i&5|lTY9RPm~f{mYNdwP?6!P;&CUS#RYE8`Cq!^gU0Otva5T3uoK+9mx!Ik>%R^<%)`*Q7e6WV^`bCuR9*UCfGK(H9smRtxd}n)!Zst1+S~szaCf9!jpVk+61~f)l%)g}l_uqUAu@tJ1n~!scS=s~H~_TPNm_kXzz$M-)f-D6BtKIBl-yq>{d0Xz>+icX2g7gAE&Qw*B;>}WKgkuFQuT3=BNXZ>*cK{-b^6U7Rljw2Ebu}@1D^IQdy1H5sbEKk>PQS|n+jDUEOw8gRycgSM3+v9<0M~_u(*^Ww+_^)wY`bz3%ZhUFA_kpu$;(XC@m|Acu>tCqY*{G{n~kZs&#l-wIk9bC3BQNZ3m3&XWyUFJy#4+*MZC&+HQ<WI#axKgWrt0hFGMQXH2AmzeK#Z6iPeeQ<yQg=oiqc%E2$Esm_|~*pe0+8f@CBG3F&lt$``K<nVBEGTV3Fm5BI{MM9Txmfa86EEdKy6i>)}QR6NXHKR(UQ3v4v&!6dpm$4>BeG~DM^ygJDIy?7s`Q#rZjz(=qwAjK9H`%QkA5{J6m`tnRSX4XQ!YMVjk~D^%Y}SMI*Bs_WahFRrR_Qv9Z)-&+D&UupYx+0ckMCv;H<tpA2$9M8F<a3LT@`qtQ2N&eNl1&w`!ZSPNIv562XQZQ-$HYxWnjp2uy@E+{!}QZ@Mcbw!iSZ@x6WM(bCy|DYvY`KD;hY^YijFLqIii$USN=XYNM~|nIT$$h1l?K`gwN%-?F%CL>I>uoitV(uqu6Q*EZ4%1U)w7kkYhUVRec^pM)+tIPOqIR!s2;s0_*o0Qd@cZe>MJ>s#i3aHrZ;c}e38HO?qUxCq6hDrINQFKq@<!y@$5)5-Z8{;;)n_pJed*@Nn+K75keEayUk6v>y;H{PSFPM7FtC!nOhUC7vlPqgA#)mA*WjCru7-vaOf_qLXo9x@OloZN^9(tIIe(Zn`#hm2UuRCP4-E`mx~B_BnnQnU2|)^!RHs&(<$y!92C0@!Usg6|&WCtx4qmnSprOD4AOd$1KWUn`1Il4gY|%!wP`K)0!gZrim$+LiD(R?9fr)_%ngVy`^evQtZh0U%l_P@Y?f+f=@~v2a^lC=D3UNw2}ZJFeC&%25{}E~hk<SG%Q{g=A*K#$ShVztNB4)sI9fCH0MiUfJ`I469bY&D&{+TBgcy<fQg}r-Q;_>5@=}$+Ej_2J`h=W+2>4>~07>;=dSgs19%Dz<Jn+ffIfD!MA(StwLPxvaTgbf8ju^axg0@T&v^4kdr8TDo3;xZN$3J&50Tr(<do5mh}A;J(9A5+!09qCwST3M;1j%u}Jy-tRI4%JsRT_n3uGn%#iSf89>JzC$gFn2B!j}>XRfKJ2-)ZC<zZ{nqJ(baZW)h3t}+u!f7~KV35JQ(&C`X`eDzd0tZZ3W|_e3$gzESQWe6bgQKMbBY+E%yW^w11>vCFOv<ms;8EE1M5xZ;w3E<+XskiG_P%CnGZEOrkt0ZhveaB%FA49#0#4Kj0bo-_CQm72EO{16NZ8@&OSV@-x`wGRwUaV_Is4IBn`ihiFBn!hpWboS0OF<X$@PW*!ak!7;f(-ye=`@`h!|5O$l|-c5X0!5J$?|aDkrh(o=41#q=&7)c~FtV!Q_yJ#%7{pXG}C?rwyq|fdGK>o%~;9!TnU;ziHjg7HD~F0H1;y>RA_7TDvbR2;qnye+(#kiIau=NoccA&oZW%(;v|^^wp>~xfk4(irj|dZ8D{aPB*2&D-sxS%cK7M=EBD5?;I~7DHU2g)Y0cI4Ym6!9AduE0lU!CD*lp0S_-64(o-qri>N+kd{vxp+6Ih9pDVuB?X9{Hr;RDD?k29;gr0NSIfkclTD&b8-XW)9Qeglvh;0O3!~HpW-hJc|tFLJd;~9vYS<tzVZReTZH&8&^piKy16_kTFjp~v#;*nhhGT1ElahTy^BiFNUU&=RJ=i_u*(V4J5j7-e{&*7e6FU$MfoN2!1@mLMB83njF!Ctz6x0C!dLlNW%ari0HrBDP&#t151Ha+UtY1I`BEu8l})W#Bzh>ml>JN<orcef+sFUA#NLd$}ds@wCJxQLXuqReJYu)QALm_~brkGrI08wKV1Bi=z<^r3bW#!Ymny2UZRkW$SW$5zhT2b42rCIkhAZa}Ndp<f^j&bfJ>*gfy24;BQdJSq)iPu}l2;oUW!!pws(l2fM7sAn1ElcA?2z6%+EUYTPw^&Ubn_h>>}?iO0lgSA}fUzhWw>SdFyr1v`?bGU;>07HOH;Jsa<76P@G9O_72Me4^_8dTA{i&G=A-tXqr->1OP?h#uoReBw5LQ7BpwGVjS7$S^dw)t{8e<g8P`x}s(YEVoIoXk7U+N8;Poq-P_#c~eNCo4>HCzC17j(tItWS$th8nlLK7+U%;Sby0-q8+&wBLt)PB&)B=XvJ90YO6xX`j6y?GW2w7z#k>v4CD-C11mp&uoPBzc<?H)!5ZR?@=+_C=1iga)M7Y-JmpGMS_MIp`l+Z|QW<)TzMA-~o>jvG#fZEPhNgK)>%hCeC$IZs&;_HHD<z?fNUG5u^-1t?vr3|HY9f`9fEy<{h)|W*1#!VXRr|9d60|bec7TcE@t2?BL^2O8$a%8OTo+FZ%SvwWONka?fgb|Uf!W=y)iZyO(&=G?FJSQ+V9fIatjFPS%^+kcL1IJLBKMsStC&MP@PrhW&kHt<?j%#BlXs(KWXuL|bEw)}7X^4vLbfbpLP?wxb?Ms_VTDIsV0H*H9hJbmD3Uo*LwRQpN0ZgiUX#iPZ@rEs0uUo3k&uolxbt>F9M5O2GO5mXKBz4L-*N;h3dmH)F%5_lm};hYKs_R#*sReGHBNdeCYiVKHHEHf@jiO^kAR)Wa2;i8OJ11koZ+JxM+iN`g*t2ul?B$fcQv(y3grl2$Uru~7<|I^HSFa>_vg!MxY;|cZrOeNn|NyJDX3y=4EZzG+5dIk2O)FrLs-l{SFJ0_xocd%&GG`85Gnu<8nuE(Cxkav^rRU`5|WdZa5x93ry=^^;l%Q;U&OW+ju%k<es~e4>kWB2t@B67XXTxp%tm-v%lcmY(yJJz&6QMcy55a4b6`d;Mzg`9ZT(+@ARp0km@gUe0$V}K_*54JI|vg_^_fG!D68c{ksb)?d{};xzh^UQ*CZ{e79SSNbc2c6S|A~7lp-TXwDP0Z;VUX+M?CX6BnjOABiJOG4}cI;E1kBmf_#U66o;1ZV}<;jeKfeQ<Eu04FY0w(^)2TH2UfCk!ONW)2{atV7&KBuTpCA>H-UjhbL~ToW;-pPIM{j#;_RDoBW~g+@~=WH%h~7Z&=X>~%&fC2jvF!~`@VTRWqU~LtbnQ7ik<F_O0;UA?n__`FqO#>IWDiK3(@nxOXdX|$IRtN{YCyOuAee<g2|ydH##frI%v(AVaN3&oBc)7Ki=I!-7(<+gFmDZRM~<7Tv=sotfE@#jp8psvw%FY*(&k<3)(iJ+6;5jVftMcUa_1w_kZ43i=hFNt?&>{js#tWewdbngk4;R9<k~1;$xbb-K3+MW<I?$I<qtKyXc0E+FBncDmtubebQ}5*kla{);NGO&k>y_?Wg)OwL&0d=G!@}f6`v(TeoHmpeG52#D%4pnfh9ZXN)@|aK>&|GZ!Zu2UI=Nv>qJyJl1_YYB7+$)lMHS>gM)yDyHpebqhctxKN!4oi1rbZ(tUzRP%JuWNUj5wsnM@M7xr<;$Vn-77{r}JtmK)?!XYHILC9?6Z&&>`1J1$GUGYpJv}Zo+muPO<ZQr~izvjRqD;}@LmdIOrt3YmB*%-VZwaBGjMI%0e+50$uLc>tpmIImqZy!h^UX@9=jc<9s?`qDLe4qJ%w-|>L;IDGDUjV$;V4j)jQ1O<F@BQ*_0LVv2Zs~_S}%6$(t|GxfJ*tccX@*5bc!Ln$6u^tToNH{YHY$KeGTr+S`Zv~$F_O{Nl+5EA9IKf)_&Qi*efxzGkIAuDh^?9{O^r@>%w@qJyHq7U0&pnIXmUF@dn0O@X|k!V1TOl?K<|{Zwj>8e3>5F(BaP25%L#p&3StwV>MZrLzjP5d+(pTPzqxCnb&4xT|Wly?H*W7QP(kIW|4NB9i1JLYLnF%_Tpxx61w$e|3s{2lnCe{xghM@nT_^ZxeP1p(&VsiBmgW1z)G)(dGU|tGla3aB(pE(6LXiJfDFOW?oHJh#xyl-IYsa?5HAZ+FfSd=Z!OLW+9rCW8Uyvuc~e>SYld0L(w=OtH@R_yG_^xLQtT+09`loiZx{}2pdhWiQ~YWOmz%(V4Z7b)>i_66r#Dzqrk^q|6_F(EDefX6G{b4QvU|{D42Z+u8~(Qt4y_GW$T;9vI&t<UBilQ%+MiEqD)#^vH5w~w+TL2vId^jb(#zOrs+Dn!_v<Y9@}$z(;E@ZVj?aK|8AYC#okKfGfFa1yLy~OXPCD2?yU*$ok(i#1!LN{*9nG@VETi=oXT3GJYO{XLPF&(Mn)yjf$KAZBJ?@0Y^Vwj&@&Gg2cFn@YeublHPDS`KS*7DLGXb(1!N0(~9bzCJVR@)a8)bKWtO2JwMINl40jthIfOQIkmeX0-*&VqPGkt=ajA?Ti%|0_@nfx=!aIy<d;dcgmZiK)SCSX4jkLff63)5go*r3p3s|<f3CArQ1tu8`cL^YwB$M=(^yAGey#gRsVA>(9lnwf#mD72DrUX@9H%ta^`6-IQTUU0%_m|VP1{PW06+vCYZXH*w>Y4bYcxr&fT7y&k<AbowM+f%?7hH;1hru`(48Bmy?0_j1c3^bJln;*r%`$W`YD6L*t2W`}R1knkoYWkjnBqBCzsQfNvPSdt;eNF;cs6nku;?n|iTZJJ{nvS@9^PVT<Pm+(o`dPC<(>DD%+$saLr7Vp`7zz<_eQWww#URoChi@5jRoXx)YEK+OrFk1%k_k&e^>m}O-Kw_8)fK{M>4}-7mfEBHzHDrGP|nUVBh|Golm(u-*YpPdRB`I2#_<O#KxxPlG<*~Tv*n?>y|8m!ZP##MTBz5TeoVq77wfWmh!p+IV-q90Q6VEh7#MK~SZke3h}=s3$lkMSuQFbhj`z7R3;=y3gC_!I!MLFBHTFJ?V8E(oBx#er42Y&5CeAO)1cuPo!Kle^4~R=eW$<zAmJIRBx{1()Rr;-Z(V8EO&=<$DbBZ_&73~vuh`Wj=j+_7LwzIsOjzzOI{L(kmwDIKK7e~@$=nZPE*?HU%(rzZGI2J=RlT-OwVX)c#8&8(rjKGqu7N@v3m{bXCHxne*kmJ|QO+JFAA&0U5+Y!&yfX>FWQ|24VRWk&B=#~umAEBPSeK2j*=&1)-O4pYAoS51HeH2N~54bAB;Q`f9&UarWL-Q3RYKfD29%>hwTE=i}IN96MvF**ZnhQa?$x^G$#&&SB(&Mc|Q2pjcBSH^#%gBB)8CrlZ2G`)qw7GXvZa$(hkFvH{<i4_O)Z_>bJogBXD_?1z6rj0CxlXQ)07nqk4m4JZZcwM&sU$@UYtPh*&OX6NTni}Mem%BuN*8r2KB=MQ(2+z1c)2@`By{TzrY})o%D+=#^n}OE?>XYo;)d%-!DrARA0{lR+X4L?86}H6J?g`ZXOmxkP(pq(3Z5k1<mnGnIt502tJn1V>~gDghHpWpf7Mvjs$QEQSK$!Z_8_RDsr~|iATXquz}1FC{xb0K;6YtTTwt0gLY8lC7$O@lmx1JKUw6NwAq;BLqKlwXOj`BQPQz)Abbs|h^$Xg9oG5lvSbRV8I;NP3((23zTV3`hH<8HOX6OjR_kUrx8Pw=>%e{DA|1z7w%an+>IB#A22H1>&<!O^WBitwew{B~@mGN@^fc8Nq$nRu6iaUCCClzT|3KpWsRB5mjZ(rTw9Go&IW~8g-Crws6C+oo!*i;RT1VHsUkspilu&61Nqe&`@qcw}bBGjtN!cN&Yre97FnjX_1y&cNn&$1r4;wMf)7z_jCCSs(vP2qQez1)TA!X_3uxKdDb8TXB7orftkgoxQ#)X+--RkvS0I@@Oo?Yq6RY?D&Ks47+39p^6=PYTX7xk6zDiv1aG&bM?mju<orsg#9tUfT-e`xc?bS!2=S;u&;o*)Keb>HXPJ@Z*f$3NKar51iKx3DDMZ;5cFq^aQLB#J$v60;_WR;G05xq@s>_tM<c^|ImV>Wh&)U7x=tiqwvCSnd{%ucQ0`RS^M)_bk1Ip5S-zCt@_7F;y;B;e{QETdFVROj1H%6Z&Svna(GnCPoFPYah1*;dz&ELZ>88I3@bmANJ^586GBV~_&jyj^Zjr-PKlmHGBnQ0jJ!2&a+jh~zyvA&tVaF%J0k4KwK3w>W>7zNF*Z(P7~;&Z?Ln-@#l^9JRL8Ct9@-^AKuFK4Mv%IO(tt*+O4zJ2aFMRK1CMb;$5+LsWkM5h!7h6n(K%6ojwM#dI=CqUE51-!ZLIYxOq5d7lq^7G-)}#vXu0al@|U%|w+U->2jqnTb%fay55V<T2w)SEJtZ2%oZ;sj_M};3c5RV9R+Q4mlhCoUgJworlF+j`F2X!0agi^$1nJV#Olg14T5cAV+*^Ihd*}P-oR3pBqb06EK$O%G)cEmwlpMH(90xkp9T(WZ%t4#b<Keb*fJ2T8E|%C_w1XIcm?-BiJcZ4^G+b&vyMfzY*G$$T!EKS7c~GK{r;s)fVK^j+m#={>@CC;-OeywJG1d`(8ANY37DpOJpkgCX3ajpH0JRifDpia=lvgTft9TvCJ|rnt+z|_Lc5SwcHipSZH!DR(*%+Y7VkykP74a>G33&CP`oypdk*jx0Z_l0?(Yz6t5yZR)f}+&zK7>h9tIDA+i_sf8+zKI#)=yK_kSiPPU)q#Z2rpdf%t9|BFglR#71cc%Q^ZQbR&M;m(RZwT)IfqzT9C2RH=zzcY-Krj$`@aeL2SjBdl(@BZ!!=J&tvWy^T?AdE6py&Mspa{j9m4>?g<jQHZg*n&=PYIz|ePD!G8H)I0KC`-J<q$ssHD>&V5Y^YWE)nBQUZOdB@zzRI8wGk_H6!-hO4ig-qZ`2Yt?NQUdVpmBx8vxy$b7{g`JrgU&P0>1m~X9^PO_->>D4K$;#QFtl;&zX}L2hlMkDB51OegRV$xp?Sv@@*St;)%gAz38xPMKEAJrXOdKi{Ht?B<yIO7qXds_Y7EYSwVFO?NIa!>`}YNNa3z<rf|9o<ohd1`UyGt5Wn5wlFL)fhLuX*Up+sXMc{RUq<_16GInD1*MZc`m<-tr-L_ki9?!kTY64#)g_u(Dj<{9cQf(3Lj34wgIZZu(oWe{daVmjkbQ9W8_?qOBwl~uvpyAkOiD7F$4w{QO2$q01&nW17GnR%v)*pjCeki1}dhZjq9Ilq7{1O9huO;5nK<fff3@DgBw-s`9se&-Vb8HQpWW~L?TNJYcl1~(ukQ31La=iqHE^6sG!c3%Ucofh@V124-n`sv~l9%OQ<_^L725e(4lvtM((gy=5&AW0IcZ+nVmAmCS1U`izv7y~VksIua}?069k&w({qlSf0Yn45y~sy!+SzPP&E=~RM{aBiFPgIjJBNfbg1N706H>?sn4vNxv;Eklnt1qNxeR1Xl5>H@b46Co7t%<yS0XZj<6WjQj-q>>#OCl39_Q4tCf@uq#VxXy+PETiA@)G=t*If^=~vK$L1?s-hNprxHdiSX-8m0{uio4lde-<V7-+>;5lWD%IifdJA=pV<(?(XwP=mp-R~8~%)Gn*{=$LKr=;H%f+hieEJ?tQ})x=CQ)Ou9<@W)tuaj{-sXF9e0#Nm)Pw1nGxD+=>9p*q2^loBvF|y$v(~Sw6X=s{9O)k`A8|SR-|g@e%TXa`y>`?eC!k{v7P4ABsx{yxzX7WcYx%%zH6%>$2_1>*5YZ#X;+fyD>{Q4=5cQN7O&qgiCQLACsnh}sw1gCx4JUl4<Pl4?7f`nKQ<7+`x^W!`~W`-!odKbL{fOZ=dqgB+xQPMHyhexyyYsgPe$7IjOxou!!1?(fjRtYOL64?D+S8^@wrtU921XBh<Khe`4mhoxEs|0hUpe3>Yiv1;dgx=LY=3K6nppZN76r!5wASQ&G?e3+8zi!?s^{el*q#R!!BFdVF^OuBFhNQVCMFtwdJ`ua~mQQwDu6$rG<SFsr^563)QA$=hWa4)9_B*0iMwADM6i0z1mR~=`p;(Is{v#;IrY57{XaEr`bAA=E;bq*~?<235JVyQJUPbc&6BO9gpc5wFJiruF5;D$M+e3w^zh@A0az!Z6D^s87BY;*2fA){*}Pk+YhQhy(f29AIHQz+I9+bmRS^U2y--lg%U+vtJ!v3zU!n`=7Xcgc8K+E)C>$Jr84Pl^#DZ-SHI{+YQPIC+y+K()fNUY3ZB|pEL88}(EGB4>fN$4<c-?U8Q8&zJDUTDa&f}BG1Mjw4}q+E>m;ITGbk6*ZLZ9D8Eo^vJRZ)y@FbWd=0kWy7m@h?5&4IP%jo~{I;HL;5&b{%|6;KumriHxl9L7^o`xvg9AON}8P_q9SWJS^u|tI=03t;jxBpgUAQ-M;B#4%86tYM^*0wX?>qA-Y4doeL;(0%`fsY?{=NM^yL>u<EF1pn}s&iSxf2jgq0w}(KZwb!Z=DE%pItxJkMm7xJ)&mL*sZZzUDn<3w3#-GL*Fl1oRq1g@G0c`ZmSMeX8Q@0?#4Jr()UJ|p8gL-|`%6S{PhHI)4IryNZcc8db({Nn6fq$_fm42C0?eYh8}4^=_F}GZS3cRb66xw)fg1Ta|KxOicTi9)tIg7+x|026TvVW4u}L!H^Di8P8^J}y&8M+U1LYd~dqoo}o(TD{;(F(<##uaa;fX&X@C|OU6XqWhH@A1#%7K#|Ta}v#6n{OxVkdLgIC6xm*|k5am@Y_N^=2RulSq;|x)%tyAb<n(*k)Br`IKpjR(CY0qhmcGLm!o^3$LTx%avklFGr)5z-4j19+)wQvS~Nqs4OAEzn3ynzlXy3?YW%a@V@#yqAXS{t1p+~3QK=h_%?Gysd$7IS2xp#R_qK79HzPG_4>|YE4l-hJ~o3EE-MC{OsHP`n90BJGZWazrQ1V>WomIFy~o96%7ZbIHo4mR`26t(c(Z62D%Fcc-9E9O5(kEt&Kn3&=~nmOjusngFPwmi%myJ@O;B_-|Arz6ZW%R0ITbVB6W0S!ru+SX*JwmxHikQKX3L&ftB{I=BAi3VF3zq^BMLGp@VI1ntSY3AmRUu%$XhM2!TlXgUJiPnjLIbnu)}fD8`{Pm$UG(0;~TpMq1x8q?fq1K+LU~lN(90t4T^ds#5IMk>Dp!^F6IoXsq)_4Wb<+s=1lNmuO~jRH>3ztt!+L$HU@nr$<h-NSX&afA|5s{Y*Csk>pr_9SqWVi%x7tK&YZP-;yj{Va`%9XISs%3O)o=Ckv>XE8YQsqt1iPE!=8ai(Zr-F!4M=I*7*Ugtgiylu^Wtd?vD4ZpWFMUf_l~`dS&#9cF^ADkBLiHbwkr@k4g*@yAuXBy@o763QxA)A;-Y3+xQgLnT2nO8Hu{S0n2rilwoHoB{=5-Q?}iS);oCc3+SGp3Bv{S%WYT7YAzgX0w9-F^em?=W?WYNMeOw%HV{;2ECdiTh4io>hx)tid5Z=Bl-<}Ca!XQV&TJgIyF<bJlh(lTFMZfPY3iHa(SuysgLd#ASU`fwJZ!TCiE0FoFT95bA)yYyr9kt)4qY0z0eD%4FH~Mvu_gtfd$=sKJW`hMEvbHM<?4l2iJU<I(uj&3Fen;{$fTnklGhsBsqjDM@HLD!!+sppfrCWVwu4)MU#MXo-EXa}*1dJ)1cZ+)g1cwV4G?+)Xuh-;;GzCXO%)IOCej)vgr!s!vSd+tv<h_*+;tS!18B*8|Hm4f89^I*+PWFJG3~s)3p=xvVXs##kJJoG|2$1x&z9$#8K~1J67~SpbZ(@#l?8uZ!K*D?tz-u^Z*E`sMkhu^ilp)ZhKI;pp&7+fcl9H46=5VIEu|L0a&}PGZPVKSU&V8>EYF~M%T^D^Azjq>)q%sE5=O;<5cGX;!6)f3<*1P4$fz8DW6Qtb<x}4LT|e$mresQbzOc&Q=(VW71D8=vwGl2k-?@fa`@FU#h_x3$ng2lcIT9uGmlq4H>$HcAxGj&EGKchOE}D|8Yhw<b1O$H2VfTn-19c{JN?CvPo2JL$l{3nPoT*-xK^QDUBnuP7Vt94+=)|)f$iFvI%BQ2L^&OZB3Am@o7T?L!4WpP8Dw0rZ7<q`THH)|YO_VwwgEZ1;XuCEf2O}Vc$LY=AX#P_y-0sAUg*gDb_|w&O((2Tkp-CEHA!sBMeT3QJcy6d~hHNy63viUkKyBIkC;;5c4GeK2D(t~zY5kMQX)`;|=L%mj?DA$7uSJ2aW*mc58RLg$CKRki(pV-7J{^>f$1IE60hB+y_TAGzl9es5V&7pYlZpW`@eBs0J5dGQy)`aKi6Pd&=~#Gw?>(cLF19}~a+9W*ne>YyPr>RXv8=xbl}a9uBD0Ie-<hBaq^Y-UyDHN<L2tE{DRH4D=GJyCWGba(zfwmd%M$a>Sg@SiIWQkUMMLM~nJUWQfU%$W93@7RIkzIS4K!ekO1DeTVJdLsyM>a<Kt}5)H28p!|MN!_oNE8$<(IWw!JJyL#?Nav^x`)_Y;qq0Y8AG5b$(j8`38I8+U12<KP1k5@wh3b&8<wY3w;*A!F!{_C)S1-YmMsXze7u9TbFim=H}Rxxzs5Eo2UoNuOf&7H~Yt0l;@qi$ue`Jh|ldwXQ=AbOpT)+R+-N!qEhTmd})1U+J6D)^UvlNi_@$apoFw6_5(^o)Jx2M{zYnG8uzDTDE0I1xe`xFS5SOE!|Rl*Lqp46LSB3xUIHjkT?PBv<jp&Z0rLSpTbCx+$bq$ZUc-GqI>1fgkbVFEl{^<@1rPD4Rry_%fC2Q|8XjXOVSQ$*aK$O_O(R8bk+fu#YrzEZ0k46YyqohAPW>7Tr$^!xxSoGbds7U8(YKGvh;(K8>lMQI;twKJm2L&3>;zu{M6>9TChK~4Wx2?h<tiio$-Lby7rhg2V2K)tmErGr48C(nd#L)<#+6S1&&zzlh4_NJGm?~Vw4CRYk$wBrBZ~b^lQOLjy;0pXm`uT%N5ayvleIY!bXo_QMyfea>%atK$T|WdYK4{Xn0+{=jmoBnao<B!Yve8DDqzD)RdMEn;4P6j_GA^rp?u-2m7_!4{c(*idATDE{|!PmUD_?l!tTu)D(UjZ=MKUAU^vz?utGcprB6kOVrLy;0|mH1j%lDw4d%!5Or;pW$TQ@kd9<<`5VrW1+6Cu4c=?2$qV$R_S$$b{>!vo3{y;iRBs_GYNyJtX6b$FXzA7w*@=bb}DFvhzQq{6c0c8*Sm5#*LPWMPU@!Ym!KC|!eVlucb!^+vGh%TOawc*$#1LxySmP9+rBt@$~+4xBZ^4v8YtBzKVn_T0AI>(tY1&_<ANIxFmqMAe!6V8;FXAi%Ek1GHFr9u#_3b+9;O!ZCF!HQ8?>>uVy5xHW1pxa2A%Z~vchm3K4!pB#PIOPcm4DQ$@*I0}3Bzs1U#Th>UfiJ0*I*$4sk33b;YlgEV+tyHX@e&XyN!GHM7DSUGYKYPGtATl>{4R;<bzhD7Gq4mA<Fa<i#$62-OaOsmbS+X2b3tmJr5*M${5?LSVO`UIu^s_}IEyEp(KT)mkM2q0@RyqINcB;WIsR<HSeigACypSig@KbgS64Q$Z@t@^QtDRaB5dF})jr<AuI@3e1P15(#$!B0v$L@9%hgMvJ=eyDz$HBT)Nd`S+U}T<1z#DISwcIL2rHIDnM1xgmgN7$stqW+Z@nKG^sUSyeI&uz%*LrO^=_i%RX#_sa&SuAVG6kJh2m<}aSS};z;2b0^<mu5JeE!FkeIJ=)we${^*YQL9cLfCY2`Dm;T2Az#db6v{lanyUt8uSY>NPHG_$mpW{N^4ZJlzUZZFWegoCZF0BBc6rV5(Jx+Z1Te$39Sk%Xp6rZN!6Wb$eJm`25fdQcDvbcwTlghp`w&&#*1Sws|6DYwN&Sw}L`p_#2QNZO=Pz^`cy(b-Y_0SNq~w2gzCe-^O1(m%y)nilD!6E_kZy5$#N=_XrBHh2uf=*c3(mSpXzj5gF%h#D0>*pI+|a-`8+j8^hhGWPl?QRC<*TBXybmP!Qd^=)t!LLX(L?sGy?D@{v9cT!-Qh*z_=EEXO{dzE6;IhtJORq7S7zb^C}Y}2p#>l)?bXK?d2A>YoQ(r9rEash!JjFT5ozWc$yGw;FmlN!(rUQTS_E?rU;(02o%-S4S;=DEpj{<*A{j!?}8sH!`V-b*GTQi!H1ZTwAQ60=3fuKT=QNUmB-0P{=8e4o{<>mddlY~2`a!U#d{ko5tD(~PisCF1}^Oz8VI#uVl)G+}6;<|OqmH!ff4efrX>*qQs66k8#vU0;aG&)J!JCDhGoFVcPyw>P?xe{3S}uoJwnWs24_2!GfR6dCng_w_$DeW8dD_f$^+B+yFs!ewS;7$SQQ+rCR!Y{It=<_AyO#>3<0)h{GdcK4f=SHgiTI}Hnr@VjMww`HvZygT4>yW|UN2THyO!TKBbZe{k{hUd$@OE3n_;3Sg1y<t1_;UI&8U4c_Wm!mhis|<O=lf4@2b23M;Z$#hS0w%gh88iyX)pLo6x?fQ>mTkY{7dTknoE@6g;hb-_7>m|!33`+Q^Z&Av8^7r=agN@TVQ9N*T@UiQUp;)n4!0n)dY9ib#sEsb4t>rVg8TV&2nx{{^Ke|u?I^EQO;9x`SOlX_8`pu1GOd@466#6F{Kby2-e;u@o;lSQ4fY?qn{B&rWx?RM?f1%Vy?Gk}$XK&J4<UPCq>{)Et%Kuab3&RVMh`krAK{Qye`WR0^E737Rz|IT)0)?rNx05;U{~DL8&yiUP@Pntq6K|cbt;3_9Wl|+NA5?W54&O&cF=1zRB<#uw$Ey#E}RlvTq$xw396NN<`!h@kOgfz^!&C4=Ih|yn}(eh=fn#nM4H{vAS&LeMzAXfUPbyW>A(;DFDNp2r$sY|$)_kB$*}KFpyp4a`$*V?K$x+lX{2ztJ}8azSTfjT#3*zAqNbq&?^}Ia{NoNgjjFbh0=z_)AdfMHRT{ZJ)<E!iJm3C5q8@E#2mWG`>JNnKR;9qoL8Y=`p(WOtaJw4IvZwdEs4AUymnJBk-XX)yxX_vgC;n|nbL}wyUQji8X$txuJa*XpPx|G%5u?3Nn9O{ix^83daF8C!7KvtAXMl<-Zi(6B%|W*lmh|~tYhN1no{hKid4`E`DhU}SK(E~(n4vg0sXTinqCg5+em7mY`QOv4(HhY2zD`EtIK-4siWWiY;Vbb$FR9f+o(5`I^;m-AnIVOZL$mN6c9meZ<I0$sL91vK`J>q=BNoh*)r5T)d`P!8nE3MoJ($=ZVYw!80#k~;1&Hy)SLRM(*hvs+jdDUlIyu-Ua3KxCioVs(s12uT^%RD#w7ln08%VM_)xly4PG6V6P00!+;t+F8hgvL-Kh$n$42B-zvRB+ib@W;zZ*(zPt?bn3+N8Wr_?FZEdWuZMPZA_+=!e%;u&{{L9U9WF+Wp<>K_?%kIP~NX<+f!2auDgckN?-PeF!fE9h)2*1Z=T<t_WbT2LLaM_o-cKo2BU&49Mvdm0t_)+bp1H$1G)A^vUJXWeq&_?+PQSZ%hhj;7Qf?Y6wwdoRCz;{14c^Xguh>pPKi=V(T4R`uoR$p<dv`njDNQ<O-G4)I^hjyok(|799q?+C7@8j!ko~P6F|kY*!+&854>-zN0Zz4LKr$2I9#f*;Yu>PW}qm8V*uUQhU6K-zwG4;8Yi!jpL}5@c02c+Ud5ZYErx8aiR6cHJ4@H9``y1e5NeJ|C6Uy6tb@+`A!Le1Dh0rvPCes<&p^RUb$Rch2_#Tfc>JF17apuIt2Ku#O;Rh(i5BbCD2Ej5MQV+tc%q$Uaa1SB(lh+Wv*a|KaxfLKj=>ML<lD@?r}=|eT<VhtKdVJYkL33I+_}{l8yNzV+^LTy+Xi=?IR>(7wx^x@8Jve>iT^4xj|FP{s_w9wuaF_VOR^+v~;h;&8lbbF-#B_Ye6`=Rt13pPz{CUq;9MYZ>3km{L!e0GU;80>`oK^SFyk^F1GKkP94>ukfyq-+4yvi$O*u*1~CuP<n~ABc0!tkhnk?uE36h>A@sBd)r{EY*l!}gOZNDe+09D$jAsGQcbE@gY`D1K`u4~U)RBB5`DM%#WTq0VXXpaE6AQm1rLrBNYD|VYI_7d2V7eO4D;DWbPwoL<4~hpJVe~E7a7mT`KT)xtJpRQtJt*&gu9UGXgHnS3Ap;$!L!oUmPjl6cz05$t#V&IiwWdL{tR6kC`TmW{?_`Y1Hrh0$P>MF!&(&&eNA<~I3uE)R9TvWsw)({lfKhu>hl#$=JeYidt^6fC5QS53H{bXhKkDKGE#(eJ*$4<7RWzD?oD#iO6wOdH>EAcVT~1K^C}o@ZAgl6J#p=glO<b{V9F5u$x-SC|1~8-{hcl&~^c?cVdWNKYF3^L&9B}8nbvv{BflmpZ1}<Cm^vM1xFhX<j8OkHbO11>3DFZYy8?B>DdRX6|+&F7&L$zq6x-X45((^xRLkKJ2E8yFanWdqps0&y|3R^Q|ol>_^x|pnqFzA=!H5J4IKGIkiLy-jIh#$IPi&5RiVekRfS(!OyMvyU)5b@<Pl3plDJD<Dd$f6NM4Rq9%{(WD}(6rx-7H6!f36^xcPKWod!`&kA%X~NH6s0GECY>mw-(ua6{AuLH(m9(!3D9hR<Q_<xT$^iNabw$M=NY_F_#1-34%DC>`?@%}Y{*RHe=z<Dc)RHW{wzlS%5zT_Ceb4Ca>^;f=!3eyCspbmTGLR(#$;JZP#>l_kC)yF)JGF{a8s|bsJI(DCxkOq?NlNn;Y>XOfNwDUgr7)W>B(d7QpX(=e8dDz@wysc0|V|%JP&D?GmUJZ(e`TfzbolAE(F5Gi<8m|h{p>7MbZ{MO;v8;M~k*H=gkFf<hkQ9&msMX9}2;ApXXfg$N601is(c2t^pp&)w|L&(2M!f1Ow!LDBx-sVx9}XoOC4sd)$*kWzgzb9}TMss4O5(XbK}xh9N85WTMxJ^X%`jLg?iMYeIytaipFcd*Zk^2sRagb2Ug{O>Jm2{=}FcgiB&tzT5;-;TP^)no~7ZE3-oNV+LXa2&#IOtCIeMIfDbiGr33k-3dv!^g1h@Qwg+VGsLDKM0-@jvPi83Msb)@MI0T7Of@PnzLAR7FM*fQ@&KMXDN(4iu*DGfYDcrEZIt62!tzMf(SI(lF1=~m!i6oKZ*UVt5^TJtjQ?ishb5BEBkVL$Y>dNkTQr*b%}Q3-1n>QxLgUnBQ<YMgI*M>^!9(?Hv0Ck5ixHUCQ0=jTp%9QQRPn43-9tUDXOKZ@Z#Z2T?v}>4@oK*GyVOZa(G3*bGZ6+Gx@vml%gu}Q4DsVC_GsL8V9F)wAvc*MXHzM0JWd>P$o>G6D+|t6T@cY)r_A7MGFO_*X4V@F5oK4_qHvx6T(^FxE4soa-qhez+FXIKJnd?DBfMS$u3hRkm=UU8w$P5G0G-pC$PQ9{C54#$)j$F(#pZyhDf~0o=F}VXWsk?E+0N!dUuSbV1~V*&G@DEBLy3Cibf|1@9XQ9f^%xte_BgT*bu~}2IduvwG^*?NM{ePU3EY6n&Y6T#C)gZ%d3nO&KRw|fhHCotlwfnq&sqxB?|-$|c~c7Z%r(G(B6~S88SEfplz<G8Fv}|(4H4+T@Idn%Wlcr3P&~$azc<zU6c(e_<=9vd*{6F0VtA+IU6F-%3t)G5?Eg5!f{S;|&U(OPPEM^;8;j15IW)dEz2>0Fo`*uB-JKA}R0Z^Qn#&r_9Qbns7TZizbkU!?cx)2~%o(X5VJ#;q0Gk|`DL<h&FxaYd9j5=jf$2)jH3Zwvz5EsIVY}nL4J?^8&x9=Q7*yF)<NSXhp-mldEg#j~!a(A;k`eDYd?MPihpk~w9|VaRJYLaC-4eBAiY$bRBVsY-r)rIaS6WNZVhfUwWFK&6!HvQ8>!aPFhkAgFRk{FG{HM{4sJXC{XwN1=#Axyn5%ZoaUDYLNCqL`TV^z?JWgRwfk$T>=YL7)}{4`xN91=lBZcT&FNXfmb)i%neVc={?$CqP^DmKUHGbT=UG^aJ^z1jtOk2B+>9TKm<y^GPfAYFXPDhYtU4MjsDH}sN0`FliB^hisK1N5%f5hI_XQemP}G*4ss4MfwwLa0hcUmgvklxmK|r1ANOWe<3k!>FMgU>!yG{oQM)BG#U)W!N*D;w}a(^qCbR+}YPpF~uO#zLkwe;q7KAuD4S<5Rz3<op}fg$Z8C}ooB=oCY*(VmgcUdA{rh%3Lr}EEzScM#da|K-6KvtExwZA=unDK$&KDEK<9>!2D7WMBicfM$?v#2iKM^pTsJ*M9IYyJpdONN$%<5I_`dcH6U3po1`e^N0^OZeU=g!>ERgB71|&D6yAMl3CEIyeb3XpzeUhMRWjmX)Ogm)M=vv!ws*MeZ$PXEiJ5Ij~5<<Q4Wl?CgP%19bGn<C=3}z*1;tQ|q7AqSSly(3KHBl78Osm;R3Ja%>Zm4TWtWPY%egDNlM&uHB28GeMcZ7<%`&ZOTD3H4Bcs4mkQaV=H-UJy!$H$dP-%AnrFzJ&gsv?T=L1^jT0F_BG#FvzYm8np0O5++^=m>!Q!XwCrfWZQ!;VLliApsU|oD65)>f@NGzVh%LORerzLyk~4gm*sLap+MFq`X`lp|)5OkicAs5jg0qs%uIWgCbywvC;MyGwVdQup?uB8^FmB`8<cEEJhedxNj!INS$9WgVjXmK5<s``5BT*Mm=Uhj%~RW8JBZPOdze)YB(-TrYQ$I9YhKC|L??amg}vCP^%rkgqDRHYFhMhFVjf2qU#8x;g2Ap`;nBwo&aoqwK`rpkkOrs%^$F;HHN1Ekc@QNW^sxDwsFrgm_u@znrcJ7>2h10c?}hdBDZKHLXkH!4rlh>c-(P#6l$yB#IO3A<1>%k#P-i(Im;h`CUtedVPl2Ai}^xebg%3n0qlU@TsMspJx@Z}kqiFJt7YDk;m((tf(QRY5zdvN(G<>2A3C!S^eFVP)2a!x-^k2CT#fuyNk_{}n9ZbqAPiBc$!=3p(>#kRdM>|c8CD66NySB7({K^2`C6q52$VVuNmMOjSkvY)%V6=Nt|r!&SS^kfxeqLxl{r?e*jS={CUPgGI3uzPFIhD>ko=uCwOp%>siDYm@dx^>5+@s?ZDwzbLj<b?x}KgIYH>Sn+Bs%`<?jths20?1XPaGj`j5QLx(>U*fP;q24;`<f#up2F$LVP|8Dj@_V5dqYfH2#JM6h%0{FukaBS1Fgft2EJy$8!>AiBb2J&L9DXwE}{!6{b*%!dD`S5<!kFV!BD+TcFt1z&1P%jUq$jfhQ5YyWl26r&eY9ANQOtcGh{BJ1x)k+gvK6Y=H~wru=`App_vl0!(iSa?1gAvxb^DIjzb*cz9o2wzW3m2pr&kL5a>qz*dIGE8|{rCmx}f?)LFUtKvFxhVY$r&())pkfPJ0GtIfD+Ab);neD$c)(a;{k6o^Okq#Bg9Wf?i2m64cVtyTIQ6&E8=xtgX~9_Kn5zT5gzpSZ67ibF?0$pV>-VpJn}4=csX7`h6<79S2hcs@0jn`8>BSX><j_>7{Zt26QrJx8JX8PUomh?bT4W@aGc?)#HvsC0k-dX=bHm~!VcFB?f7e-|XX)hMcPj5p&_4qz4FD030qv~}x*L3O(wLq`r6KguC|UM_DTMQ5sDX*TzpODe9<=F5qcJLuhH%0g!E?yT9sxcrVTpgnf11AVNjYxn)d6GXxHlkRx5T^~vogGR0OY%CL#z_zM-0Li+Y{X00@GzZBF`z*oH@}HOoAyBW<X3&lUKpK)c^-qfu7&QHQzu(hD1$aWAx=`C3n6WEU@D?kg$YmJhmc4w02(9YmL!Fis*s_VQYvsuUICwdJDmyD3;L49-$keSgEE(%otp2#0XHGe|P%ag^*5SImU%KoJ)<#QXQXBcLC5fQNdxU#w1I<nPsHjN?W?VwUoPdDQN3)H7nqr7WK^lsN(auGt|tS0q1$GF*E+{^vkV3$AS<Z!@wG5B7Um)SLAk8(w?uR-kux=<16W=)4}Ev@oIVxQkkoYXeNpeT0Dq|&?(mlT1XD{O&Duq82l?&Vp=&YaN<`IH*H>Q7tzgtX$A&Yenrn98NxJ`thLP^1*J9p$ln7aYs=uY<aYZvz^|C&%hO|`dZ_b{8**#!5cVXB`gU)8vL?=s(g)jIjMB?63-EKU*$vm)5c!GhdU@2IO+{ppaQiDLrt*3v{xP}3Q&ct7Kt`(<$>;4@bY9sst*Yt$%6y3FFo83l?ry}Q&73apco6(<fS9gMzUE8qzHF=@rE;u-V8Gv6iOVj8Kd-f_S%qLuVAm*#ClxRIaY{lWEx{&Hsz@^-Dx^RcM+~Hs(alc77=kv3DbG&W;P#6K2ZnKTs>=8R#BVnfL3@k;0&anb8wQo3gk-SjbEz{vD%N8np-p79gaty_U?_B<kndC(ZflZCuJ}+HOK6~Ic-m3@j1rOms3C)v5pynd7RHk*`!Ze{6K$Yt6>~ZmNs+r1sk}orjUO~~$N&lra?=D4b6JH+!LF7DaUbs^yS}b6!=9?HM=Ok2P0EZ_)?nEgr)j*aB63~e!Q7QoXgCE`Cf%x*%D#@M*W5DJdHVo^`;JF5E?BETpp!#;(o#+fqOPkm&j{(4?CViuMq;EP;t=pj6Hk|ca)~%jKh`O83KLwj&G=*3oWzKsnZqhj>3Z*D<jEj)%)X^Dc}aLfy;siT8fQ#uw1e9SvNqsfZNsn>+MWII2KsC@esODKrX`JXc^jMEZU}!2*a<-VwyW*r*Fpd#ddI;g%w?ztz^C<U*hdJ-1tPM~ciLGRr(IPe!^FRP0^{<(G{T7}FHwVp394dR6#0A6gBDn`$nLvQPuilF!kQ8scyQ_a7FY)7Vzt!%1GmJ@t;sbi43B*QH76%^)pK){NxVrX^^_ksg;)N;U^|`3(Ev2DQ0dS9V6qBh;G_6|8wF>TkRculu6*)(B6BSK4BNra&*B@BI`^f(F-;^DC+9&;m$)`Bm=DqBNr5Q16k93gy7U0VY*Ro}qGc`T{;^pEq5w-|L{p7<dpn%rW5&1r<2l81zG((R3ahbsh*Nx2hV0}YciP593*SF7;KFww=31i*){Fk&k?lsdIPtY5WZQLz*SZ<cD&L0+FyVK*Kgf?XTH3zKEY+Ih&ZuI8@7R9_ILxS)V7}xO$1%&nXd*orEgRv5{jZuAre%<dP?V<P2-BTDY>p#QUd=)-c0|*KG!_m^;uLfFFK|1-I`EVgmEUfe2_|h77CJBWw%&L?)z17*$ax^H*K!fvP$vn~QNE%kZ1=K6Npi!>P{;-}+e~Niv7iEa1Z8RLkJA&+b*1KBA0NUgP+0XX;P#6pZ-OGLEkq*?&sMG>`eA&xa9OQCyLhp#OOn8FLiV^JJkerb?9<*blX+IF2>a*rHbopqx8vw1nD(NF)uuAo;bzk~7NZthlLJ%HLt&<{2Z3?{wGfox#^4zx+ep|2;2afZP1KwhPt-e5$3(IL`ln<ZG%%0T0f3=_M7o6m(Ao&C0X<YR9$dK&gFX3Z0sjoz+&<kjGRc%uN|9g6+~nR)7^tg)1HS>h0kQ$F*=1wLzTZ^)`}uKJj#T@j$T1CJq8IhER(Ht5ciQMBb_s_H5x~)tciA5j4hb><3y9&u2Ak!b)U;els<$EnG_FfR0$Wx-Got`wj6oW-A8U#C>6`9Ns7Qx8U?Ly%^{kxLrBY8uLo3Qrl}rXJ8VW;W!)ud)Dj8IYjK<n%AcjUR56tI6fvOag-OOt$S4K0lyv&^p28;z|A}y*k$seUQFf%tkG`NAFO(xTdm!j`CESyCAmdrs4u>Fhp($Dy3y$Rj7&svYGqx>K9j>Jk<n4!w#{wJ-^m5L%}3)MygHJk>K?9OJ7Li7z{Fr0Va`~^y-__BdPEkZE?Wj1KptU@pVWjtsPur-LVW&v41%|c=N=lVuGlAhu&!?181$iS%(;4*7hmIT}_uw$<>=6Lx+6jfR7P8#WZH;s^o5-7ne6o?NNsD5e_g&p!qo49t=gzGr><W6-au+4R%!7LsXNVBwHroQUmvQ-=txU%ss4SN_!bV)dzOo~;CW=gTCp8eT!n3X@a^xr=Oo(;btxm7K*^mOg{d&%x?x3#)_PdAxv;M|9kpJeV>f26G4E}iq_jsfhYJM-cRhuSRlvE_HR3>i1<@*fR9kOT)0kXN&8lv<vt>gH&sCG(W3fM94=MQJcV9^9aLDjLWGh6bvDU`2x%o~>RJ(k7myv)zhynM)nrTT1cVbPH|E3Xh*n1zZ)h(zrFG8~o-p^SM;<BFa8)W6K|My9$TKf%$7iH}|}FmnEC&I{`rLHwQpH|1_Uoj)*SH2HHFlrIu2bjV@ml{wVe6@fH1-p)xXDGcx$Kt>mtvzM)D)KiWqt|1M+YWtV_Kw}wwAtLZndxm^=5a4%IZ=c61Y&nE5E6)vK*t_d8hN`YA!hBC`AFxZZ=FI#MO6Sw68N;HiG1SOOm(Bfio{P03wr$CAAK_r`miUigP4Q=-<40#WQ{ksD8Gg&y0KT{uTt81j%Bx!v=t)9}7y6N3nCZ4vDOb`Hd@HX#8EtnD}uwJ;JQtd*E$zt$(zR0V!pc=nU&zWub@5V;_6^${K8~a8?xw2xp+)5(vA8})*Hg??@bBdhG_;$7QD!Rf^TpQhKP}4*Pc1_=Y+)OPj6ebjjv$@qKlL@DK9T^Yuy0q`yWMFD8_yDZL!sTiDGz}5;={QXx0;o?p38dsnUJeEWI~sOC9Re)t!DCqtN}kKwJZfn)G?dbb1ryK9=>)py5OHXNk&6)L&B&|S0b*0gCX)|?RCpbP5TQ(B?>e=;tIemE+RWUV^z8kcDxEWz+nq8l>*_yShX@#_gD(A_#h)NRy6cO_l`(6lStk1Q3_BS?x9it%xv;^K*qq~d8qRlYvO(FO)^I0Z<;-D5ZHIpwOGml>ub8l-SU!*Wlhl_tF&QW*@YcM%3(Q_h$NZ|3YfYlGGedv6S)WFEJv*J`R`x6z)%YCM*fW1<f9#?}1n=dvu&P-ooZhpKZ|!pN6P!I&nGuYKhiXiQI+mD>OiG*DV`?_1FR3zFgRrLNGq9bG>Y{Pb;3QABlRamu1^DJ3d;5-Sddt_Cy1=CjKzFpW9UXIi(>1p2T`%S}W(>wNJJh=|G;H8Dv!=`_HaK0zF_7?ptOfEwsi6$`N0ELlD1qKhqMw$y$2ynkYKF0wqWa!gS*1NE{Ns!3v`CzbK25Lb5C&ze>`~3M%5><&KndM&(LmvX!FV>Hx4Df^W7f(1dG`Esn5d)4grDU$ZzAT&s3(2u+L?@{c3Al~{e8(js}O&#?G#O1f|_bZoYBmwsqrd2?s4?)?5+5vk1<E<%~J9*$F@R!n=UJR&Cy2CxtF!MSB;b>Np-F7LXamP^NuE0{OH{~HviXN^SAQ4NN%|<qv(08oRBiTVqGH*u<6TyV|kRl;#=A_iN_~1Zv9-FYt=D(h=PJ}2Isxr?&gz*O}i<MUnfmjH`}RW+b~rE%HWC0i^<k5Q0_XAB9S32M~J`<Z@dXnq$h1Rw+9rtb(3$@o(r9oW2qE1(fQ9#OHEg==*H|O-<ocBbCQhx(tv=8fkXoO=<^UzArUr$GQbO^xL5}fU<@KaV30vs1kofVa1lkDDkWV%r#vO)eX8&&V$V%(Q+gy#27IzVP05;>QaB`abtn20NjGx3lS<0#96e(Qx9OFo$xWQ(INp2g%{xF)M!7UhGn1^&EFDuxnSMwzg59e8Y(hUCMULSjv$d`n#v=p8XS0<oF^{=A5HvB6z)9c<ED|V(uC?RhI9^mk)jBdHBrY2y85ugT<H9bG1r(wZph3`w6q6RLM70flwm|{&PyiSZk&Yw+kxZt@Nyxkp!wQ;Dy&=B)mV#5PxS_=!y=qU1YUMz3kr$}}S3`oEL<->%8_p^)45+qghamnbC?BnYt~4>>q2UYAz$~|}6SXx1!k%}>Ua~-v+(Sj3^8|cqgM=ZN4dE~a=p4vK1Zrh&C+%YRUbAY_vl7GwsQa!nYNnU?#J~y*4(%=M3j>D@KJ}3`jh_+KRiCyzO+8a_88vyuv42CJcjr%NRsOqNR7km^nUVDBB_s%heb^L@!)yS?{xNq>ZQ!+@kCIRL)q=itJ5^+QiW&WoOW6&^5QDO43mnAyzU~*xiECvQ;S|Tvj{kuFO^)cFKFHw3E}qPv$bdIjY%to<(m#oZC-)n8lKZuLB3!fpUVmUR+nt1*n@I}56~TEV5Xt4UF>>xQx*zAYus4c<_X6n3T6R~r%Fc6kOR@<j?p0`k=AkFWn}?Z7OP-6%10%&e*oPYU!{+ur*%`m+cSjBD+OeC-%Nsk<+Qx~_l$)#@O^sA8Cm4<ojt6DqUHmnk?#R(l>&a@h_z_v6q&`dg&LClilKnGjQ5D&MX*L1qZ^wdF<^s>nrun|QtHUq!C3TiBYSydMZlgBjCw1N*dEO6NQtEW0bGy3PyI*#`kp*8u|5KN)sP?_X=y9veafEl{()kep>JD0>7|Z8Zg?9Q7wFZ18H7j>{HnK+gKjyvLMLJtaGu80peygMPm>VxtLA0C|vFUZaj>q1}^#;d9HB}~QS0gDiQ~eIg`I$Rxou111YzEK=jjn@`FO+u^_5nS}teU6+ty6(&_P&BmKk%797&eG`5>y+RRuCxOw?T^yn&HFQ+(OW!zh952Yivfekel27>6Y#BFJ60RWHo0Uh!a)II}~9e&U2L{Q`SRK6*ECE`^fzb7M30+5QY2wXCaeaLE^m8n-dRAc67iyP7V_I6<S8)q(o4;r(l*=JA}`+kkeI$@um5ix;~xv>}5@*&+|`Fa0a?Fda0v6dPDN|ZZE$_vZ4LZMw|N}Q{*@ZxVL%|a^?jluxD922$qsPy#n|luM^l43+uC}M;pG+hd1U{v4cYOQkNpmaqIZHwCL^@OaYO=b^oDhOmC10?q=FZ*#{3d016kvbd~)p1ckaX)SQ$9I(1tJ_+g63egrJPpUKY?!`eT@<^Da_y5bOPKSoFGBoPhKH|tB}{(aj08JVJea|V_=1oW`fm%qWV9K9C&F=tU1GX_9<Pbk_GXLVN~sF$|}_(HZU*C={I<ml20Ch)H#^8x$DlpHMz4Rmf*C>bBNbGH=f_Br4us?I~Izm;+gy5bR)?(6VYn2{BC!dUga#$CbyEr2UCit?kqfy(#?FQN5PTl={U0gP`Da)CU6pj#!kL9$)J`#(SdA@wAMkCY}B_pL7V9Kn!NJ24KeN3^YnHK02>Z#bXdL`|xTbgQjJ9~;(L<#;+qqeDdQKjwEjTdwF`*aL2Eh~rH(=!LuxXeNKhr-n$H?2Gip`U$sz&j(d~^pRw4Aq%Hvj6>P><5??;Asiaf7!L|9@oUfdNop~{W;l9|%H#4=KKmH{#sM}(o{<6G<KfhPk$qrO>w<+5!E}Br!?oK+x3Wm=E$G~aJl{-1pt2h_kb(*Y)=l7w^b)vt(>8QMWmq{GjToLugxulPEr*x~Fn}uEjKGJ%X$5QB6H_MmyU}$d4Ua?HpM9bXxWbL_P#MyC4*iiVXIQ%+YNe`L%=H6HX|*ohi(obRWdKwPmM%$%*PEV~K`Xny-HTD_Enkb?L8x~T%45((QBblMqLh-aaNZ${vdj_3>|~w8?^qyU(ZyL3_9CG<_Ray%)Qy~dOc&^#D3CMYsy=$*8MJ|n<NWOD!$Zo5f{-Rn+wGG)qtNWiE}UcWJ7kE~AgH(x-?%jN@iv0gilcSMZ*%?auC=Lz-}1}Ijp9UxF!}k)UcuQSB)drgn!bfzrV>B_qi&$qzwzT_unYc2?my1;1=$ECxSeLXXG_}@v(d!`j+XuAx-wjvn?J(*72-(6Rl5L)3R7dAlo@xGi@XpW7x4Op<_T>1loi5S6yvl--4Y9XF8k4%M-v~L`pfQYpDn;Ir-3Ac=l`>Ib5stKaOP}A-AnbW&JvUDyArOJ{f#&1&q)}bVUo8lIv6b%+D)hb0hV$+hy+Bls*DKqis`%5I&n?yC%K!?6Xn6bW4}_3OCaYq-f7&Bi|^T8aNu@HM!-e{61F7Rp2scD0{-99hzZ66JyyE>R5X~AOF$8PP_|eT07|9@+3JJgCe^e#JNEg`{DpQ!O?UG{PKg-6-FNC0%Bw)tYzfpt7d>v(sp!gA{gncx&AIxjhJ|8^BJ60z!qhmv+Z7lb7D&f>4m}^CUo?Mn`o!@34aVg_t+eOxGWU=)KKVJkx+%3C@xoXp)5P(IbsGkaSQ^a5hf*Yt<>kDbt!$oheE*Uu**k+_RhXl7r+5h9JX^BAUAzQ1QxoKhUb}T$Rv5$JBH?X&*2EOZC*LR%9b(?3r2qw#%qo_FY4mj23F2oAv~58&>`#SyD69;cRLV>vM%qKsvu!s3ZY(IcXmM!U8(Z`>*^iY$ZP=@tA2-NYzD0QSJjNO~7Lv%=@pUu5y2c;}U=3!DB|)qzon!hS<4K~=n2_$w<9UmBq-*nanY@tbP~@^CA|e&sBkhzOQrqCvTNL;FK{XK1AiLEH1xVUM9vj+&v!j@*)_ot+!0A?&yR|5+OY)Ayj_|n`=CnxS)ccX_o#d4IY^D__DrA}s#2d~9>ui;QUP-1uXW9~lj+2)Gc9f7pvT)xdGzaLGl<_jDh^AMF%2*mLjZMv7S7PK@9w+(fXw3)(OMHD&(((4BA{C}v=v`3i@O&Hv4B9+lO@S$$M|fvyG`IHi3{Y7vN~qt6%akNbU_sjkE&#yhY`k|o45)dM^*pG75y-mx6i(zkP!@sx2Vul#mK;TI0W4(N6gaw{9^0TM6!zGogIy=^wLCCFE2r8{S4`+`i}jkw5gL9_Ire{ro>`zkIznF(kf=}VHH^Ejz5?24@mC(?^A=9hrMzjSrN**0`w4Qn<T2vZ)%U{^#KzUZT-ph)>^h2|xCyk{0Y0v&`nLQF-Y+BfCG2j7)ar2`bahL#RoPCM8t*=2DuvpOn-Sbd;3nWM=xRn4AFb>NCdR-)N}HJ4lR^tgFs4z)3BmnF13aSh#qaB4FT?~05-rVpwv4SQ4$1h<CyKUKrO?ArC1?%6%)UHN^;q09Dhy~81G7R4PKf|<TfXtGH5)LSaC{fqU&>TlkbNL6f|1n@!*<3a8-O?IP$WlUOx<xkb9)XG1E?XJwLc0B<?I1an51`j68RDAOqTflh=5obSabv2EiZ*~IqUy0+;XZ&5`V#)?uR#!#Egi8F%vJ3`}B<$ayU@vjM06<1)i`-@4?*80~ckCG`C#%T3pgZ#<^<04CN_@PzKPstgbr2Ck#x#Gs%&ym_i!3|EX;hG8(25!5FHlb_*7?X+k)}yBI`w+ZA{gx%3ya`|qK6F5%Irkt89GQf1k&Y_8pzB8`df3V)3cil}46w`D&E4S;_g^2y7a1QE{(4&D7c>`~^I57K~Fh!F9NcQukU)&}AaeBz%NH$<m}Ha%iQC;yIg@!8hulQCZFK+~)ZA*rr}>ecdQI4Y8@rb%-Wl#)u!@9YS_rBqL&XY6(qJ%l&42>V|DzS;1?Yj)~haAt><vfgyHDYMF@5`4+9rC3&NWR|;9*^TA>B`EDB(DXNUx=9uW0q)6M+LH;#40t~t&<K|M06YolA5Q|!MVTLb>*9akC!YwGYbS0`Hd+4ir;Un*8S|(1iEk1nk<i&EM=zD1)@E4zK918RZPuMGxPVM3#k>SiB>qF}t2l%bO7fh8zQb9(6aOnf^`Q7yy4Um{7LEh^^SuIM!Gkx#$URVz$;FX&Ydvw?j~ECN-kGxtiyrgEp<2Z1(+jRFH4xykQTUcu7=KrnzW4&iLvd{ravQ>>m7aqK^?T51NQ`sl+}i|r+s_h>Ie&#$p+RSPnd&D+I#mV-l`DCoR06jHuomJ$ZD4hvdjg-;u?Sm4HWDfjOdd!d;-m^pB?mDW1Pwpl-g#}-6yxb<cd=;C+z$R9&t=ZMV0X@Oou?4pnmn&|RhG`iiG<B^?K7Oo#5at6`xI~Fu)oxrZPIz4_N-zGz?+7$XT{fNQ3AR^(l@8+1oQ;!d0%xV$A+3eP6Rg%fi%b9tm^5<Zc8$rV);jPnENzmjysN_J^F7-X3psU<JrbayKE!7#h>nB6+aM6Sw3!+`=kMXsX%x-f*+Ev2&`xo?`o0OJ_KmAcy25Q=$gXX2Js=aZIL@lz5Y`KGhtcVQ^u79XKH33KEFRF>aYhVGPeC;S641x87BX?KJ^e*1+wQb)n88J1=X0UWCa}4SnQ|Sbt;#WO%^A7TH1ztXHB_6&Y3NY;;O1tPL};4IUmOu&c*Yw*t$cafd%Rsy}p~hCtFOTa+fuLB@R&VwvrKjQspiwJ)Ia%6D2=KY^B?FHC6_jzC#R|s!t^d&FVJ65y0~}%ftn-02W&#4S?73e|@L&qi-93hV(=3M;E!|(sxIdItID4b+mZyktlS?CdusX47u2HKwL2d^3ICZBK&uMYU>a>F^DvlS;{=rrLJ?x)9DS^Tn%Vmd06zhRegnBm222yr-m1!EdCS7{gzyUJ_5c3M8xoc=g^?unm0yehD+@{eGcBgmS=D+w!5Wp7XI4+J$@$TJ&FiiF~f;#qNg9(BrPel$6=YVju-}%)z4ldCT5+DA~lUP%ONvKmVJK&(r@{d;#XX)phuk4p3pP3FTnhTYBy=5YBvP0+U=lP?FO)`-424a+pxdzR@Mv+iKG6H-cxydCF}cGGHVOG_z;@4w0hZ>_3Ug)Pm(+3nIycmqCAxFM>f<qn-J3tYNKM<YO~V9=S(V~w=0J$DM>}$ZF!wHQ}Pr=vMU-AD{F#@<D;m8?@{h`zt3>yJNU<OmAb9TjFe}^FmPwtv5y<-JaTPGGK|qMLs0m&DDry7<r#9%{GCiG+nFq+e~7rCtnY&3j|?cK337535Fx<p8L*CG_en=*Rpdq&uMG;T4v7$$ZMBE+jL77LQVp6O+RVLf#-Wrd3LiGhnbLPmuz>Zc=T=2wuz&8@goP5^b?vS*)`1TP{N>yYIlRT?J1THg@arWxar23TzJd17t<r5X;O#D2QW;-UnYXed&RmtoY(mqP6EEunRA9%2QB8ThK)8U8jBpnk5>Fz)fB~hi&f%fLQ4qu_7HN!GRvou(ieZ7;FV+>#HnXyOsrNsNQ3fX$Y)W5?nI@uVpeN^nuDg-$Ooc`I&WxL1lFfaFRDaOZ4M6S_nA8h}e(1Or*!qSuqU9W_RLGSVkc`x_Id2Kn+vbSDU}NSq`_noLT04s(&a<?1OM7Fc5t&UNtDLsS7I@L7%$b+8P5uN3W~A3D$KA3{8ewo9NUerB)Pf+ymKT}T29M#&OcEij_T{8MiVhh@PBQ&5zp-yng?;TY*A{OnKUESQdx-xZgXC!#usE8`6={;?GS|c{L9V>z3vokO-K!K?Rj#pSWx|_+>TZLoXnZqV6FI^`o|Jb3(qsmw4YEEhrUK0U_8H&pU9si^$L@nCyZ(PiZ~hei7Y~l7OFOrC=CR?WJ|l?hryc~*IuVt}5ddh-%i@yva%kS+g?Ge3g7X;c0=3jd0w-{!1I8;+E*SWcwWPDtl%s-W;sB`pQTCtY(AZB{{N!8ua$5(!Bc?~r-Z@Vrw%0`J!83ABn;FgGT`hEHfE;)dvoC(n*Nr^`-8Ba7U&+Guy=R0`#Eb$$+%X6|og^HrIiUI76RTvX!MOK&?+dxgbTuvVk|2@WF(w*T-l?M0_HkHc!$Xz9sdlU>TBR6jQrt75IE?Gh?a35oB)KD|Oi%OBgIA9zlLF0I<SfL&)3;ITVAVUVl3heElhkpDnB1q&@uMgY>Ose}GUPq_&lLPb9fUE^z?)Fc%<;%XDMn{GE7W_0-JxNi*`m5R@vi)#DNMu+gvp8&*xF4LVVsnfH;^@ea<)pZ8nTe>MpXImh$e@O6VR~OrimU;y<tvs^#;7KN1MOEBoGV@u-ZvaaGDKo<bxQYGKQmSo^@8-0zjQQ;&W3>LTW43-`^V*CPDa_l)G35O@Zqexx#8(tE*)lW+>I5^XrJ>cCPPU{>3dmuMA{U7V(V^tS&c^>pgzd&(g535FggD=MGE~o?pHqnt2=^F8|=iwbrrnC~Hg-G|FSRha=E~<09e7aVu!gd;1~j;<jYNZ=PZOoYLYQKpE-D)bB%Ep2i+R(a?N|xJTGK&DNHm--YxvI=)52)b%j<rA~fJrnB3~KV3#$s}I;rZqvq!DT74PsiodgH&X)k9TiMj=h*sXd+8Avg==|NIvg*lZ#>WoEz)IJ-wv`^5)AeX{ePJNqm*_S?g4pldnNa!A*vP;DWT_-%hg&U3+?CW)W$Q42%7Kn*6Uh$=3Ur${Ty&97K;?oG6S=dpd&7a<Os5lu7R%r{I_>^Mzmuq$R8~x%CC#4#;ehv>SqT1(<B3b>~YN%zTL?6`5FEc+Nn|5e?nJD=G^Cu$6<{Y0P#jC2I>;}B@bFeiKkgjp*zykRY<CMyTXJp8z&+ikh96jQn_bNIy8U8p9$GNBmtZq32Tz2u1?U_HnS4V>an;Yqe37*5sXYS3<m_NfdvyVf*``*M=>>RCDy_WMyUeheun)?nYDnPijc`{xsXoI5CiIg0n@gN;|aYqL-t5SgN+Z$mKA}PW?u#{VmsbM+<2n(g4Tp{p;*|kB7^o1#?uHTRnOV1hB6QXp8?(H_Y~tFKVHab03&%=krl@HAQbncAi_Z@wsgjcJJ#pU*#iAWPlIio8?jwARh>}OVxID~*cfBMh5*GiobtaDmCSBMP)kSTiy)D=s6|O!Phh;%C$wmtXMJn_j<M7|^4*dn5Dv^D{6qefKgQzFDkmf>#X&6q77`wTLQ8);q^rmPvoHh$f=Qa@lX1QO3)lsXH!>gx!xr+)p^9a;Ctevf%FxVBRw=kUuh@o-n%ls8eqpB%$IsXlV<+)pAmyROX_+!4>*1L4RHN`>i?V%Th`uPYMa%)U4f~#$LQw!Bfx#Z3%7sq$?e}2i)JZzn9y8J&PL(=wY7eybyHepmk*azyDL;bv97xSghP!`dCN>?Hj-jXwPBnP`<s1t{0pnp&8ThN^Tyf`kRzpHf1U}rZNLD^V`p1Zo(&jKhRLxcR_7A17EW{eA7)Op-R9+DiifpCUJVkw}k2_zP0MTf<ma+`F6|Y7aeh%sQ1F=CbL|VS(AU4e;as(>9;DNuwbR5|}9nJcK7&Z3Y2WNPEr>!WnlkUYv{5ZbG9GpC^sH#i~5aBQiJr4cwpjE4XHAWl?73r3-5q^*8gPj*-!*-d1kvNz4E`z(pSm5<KaIZ<WH#$~APEdjlPJ-M~7HkG)IX+ON3v$!cCAi8{?+*}zabX$UVkjnA^O{&{{>M4X4}j>pcJ&I%-LzY7f(%oH35%+jiQMVDYLd$&MQ8XGG}k@79d9V+N^^q+ETq0U*TUGoXD*W#{qc*`u4GG!l6ocqzO#R$c9gQTG_6kpfZUVK`AG089ejnXrxyRO4X-!g_C+f>ZC;ol`l*>eRTt~<mykj0*hZ#WTR3q5j8*p4<NdOX`@2Y@0uov=kZtOwC?=vym-<@)t=~3mz6fT`%IjAJoThv6gv>iNN|T`Q@psHQj5b2S1LCCNd!5ySP>;koE2`dr`H{bBG*J%r&=NH)!AKqnvf+GC1HA9a`P6)0h0t~=c6bP+g8kE^+yYFE;SkGhnuyPeiQj=(P_L)<ETs87Ia<6c0f7r*fPc>b`r~X%4UoeLKH#0o>ZIvqLT4@kv&^0EYRBvWWwd;9=*Z_<nM~|p<D@wn0OQJKWEnb&Ot3T9odQf+=SK5oUXekB7k*;5&yv#pa;|QS{WP(8-Rci{55?}?r$y1pL7`B9YC#1+)9+z@6Uks*ULO$(jlIYM7INT_6-{{OO-B}sR78Y6m8H{2h!-WPmCCb#BE(O3>gyPTFmu{J_=4qVOWs42Nc7awm1GCszED<tD1hEpXS-EywP8tgSUUM(AGHC2d0FtxPEYLD$W$}i7LO0x-n1Y~SP8Jlx1FM=0-SS8R!SwRi;7wJ;VrqM=J;spvT^kyjG0z6{1q}F4twzf75Y$DuOO~+&p~Gq+T+~(wZoX*b-Wl{Aia>wCblt%LgS5*hC3qxY-Al@&2%@;Pq-8)9pC^XzQ_+c(55X@^90<ZQg%VLhyc1=-GkT!9wxy)F}crA(v8O#7&XMBj0A~AOXo%{N>*tce5}%Q=&J2)0Nxy9&cH~^2T^J*<t7uQiDLuED>2WwAFIgM5hk!0rHfdz;ld|FJ1wkyZ#V@CYkI;KF^R#|Ti)FtyS02^@Vy=ii9(>cx##T(+hKkBPC4C8l85MlFdC_HijUL;2Ze+?#BpW{3A8T^j^Ib$FwW^`g`HybCZY=YPvmu#Xr4;>IJB<5)?bfQd;ZOhzC5Bg7fa)WN<hkCM#%8W03DefN#M*Hc^n9uG6bTC+IycBFT$)n9m4#dipsJXL-D!%N=MWGTnH)<K>}W9YV%H?Y?Z}UEP~`J-Ok3$Vu4g{W$IXTgpAkv7QeQpVfc#uqrX;HbRsJleoH3_UKSoPU?beh#VUH2MkA#7NMWelm9?E>u{<HrcX|~Q4q)q3gnq!`Hr1s~gCwy?>8JX?@!fzJ4*9M2fujD>-Gy{N|B;Psm<W-yY_qC3C^-xn%ej}`Yv-#ex;sg2S_?7eB3-xqDG6=y%2ML<|7e<*l`xkHJD5YER^oL5)tyR%6Vh`*`2^HJC&&oG@>(>^wx(|Z6vlK_;FudycT?#xmds1|p5EKWZf98oGIMUKD$RbjR3V96?QfP%jbmlN@U{rUo)2KS;Q(=E0DiT2uLbICxJ6YJOThaXeuYBxbuoq^Ri{v)zNJXJWDFS$Dj|wgq37%EeL+_&lDby%Bsc&QBW?8=cK_tVVaryu;nH9j`D4;cKN|Z-$ytx$(;V1mn&IG?0}!3?FnCRj^|?V~7|JcyzuiJPe!&AOmp|5Tf$#}j&{g+GZ2aOPWH-eZN@1|TKLTH*Q#&Ph{umC}W#>BXd5NePeh=J~KrJiRuzqS9`=I#7Km>zoBI3!iB=X#N5ox>_n~_-q3i3+>DEY=kf|`j_X6>Lv+gf`)HTKxRMT!lPL$}Sma@?N(ydQl1rdMe+F;$3$!rga2L>RMHX~>xBnB&(0FLj{pk!@k?_a}jx;SIXkyJ+&0D599L_GhgmJxu)O+{>o$(54_1)*riPb@?)3O=8?8HQX-DF*Hzqd#U=_)6=Tv!wXKkkGkrz6ytk*35kPhBPT;(%9gFJ%&l@An|2hYZQRxZET*yQ-MP#@5X}lKv-F$*&3CnfLxFTT{j+#LyL{xC=Tgg~vaENWQ)eL;hh%>X%XTSp0OcG0L?sRj=?L?XtV?aBWx6d}WWQ7sw|Mtl%$ej_+y1eniI$S(%Te0a?NyWVY8E3L45$Rh*69PJ^b?OqtZ&kM+5iv1yz3u%pySt2ZMmPIqo?JAj*UU7UJLah9s!$aa%PCHWor3DEA{Zf7IIU|BgX?Lv)=z!+RgGgElMKJY+eNY^KqR3_c8b<eXnn*i-DSeiVJTO&OvsCw<#1q?zT?!$yOVYoT&zC`~TLR&GU)!<Aew+ZMlGh<>(&3pzJK=Lg4ZzJXEMtcbOQu0d)$mldS3!uEdCwkHu23-+!s=BVay;VWyzJA?l8YTy}S`!?ukGR$=nsLu4TI6Ig)Tr`H?SVe5L{bC?7F&8YTKM-APVJ`+F2VG$!rVby(_@j5t5t&mc<1j;p@htNS=miK`@hYtGN=HM~Q_kE!Wr4Z?3nLQ&-GDpTp#UPV!a-ojRT#@r_FcPwYAwwrw_NIQOI0j(^>K-bs)Ao)VLNv-51b_U~Bgli^_LfvHeHp#!`X(?`hoYMio}$iK{=r9Vh^cvsslI|Wd0tP&8^H6{v;6RSvW=4<PSin&@^yI9cw?y7)MN;V54WKb?e;4CQ>A46k!fR9O`TZipI%h_8PWs&W`U)seZ9e0ojtf$h2WS<x?+evhOCzd4BWOHooEUlvAH@#z1V}Sl9ti%3J2hxj><&c-OG!uF+a58DSpzt82rxy{FHf={>TUe+MIiAw`cEzr?6s_u)gR*(%XZ(AAtZD^BUL^KOH>yYFnKe2C}edFm<4ZdqBK~0~ND<gzfB+<VrZmz@gKdt=D(M{v=*8?4tY?;ae4rp~+SjQjPV@xVy$QDWlZ-P94}Z#NIU#&zOx4)&fC5VqUt~g+u3?*vw2<wDBLh3zl4@(P{yh<{g+c(jrL~SJSc%>d*?hjCJ49i~t+*m`@)3)?(NQ0o>?%ii5YbpOV^hw~^qvSa*`MA#NJXG7dK^L_?i~I8{i%f0%7Z>kBbnfXcxlq_WpTEK3_GvC>Qb8+DLt7_q`wf&skF5Rju@tOuwmm?J3kxx<g&asge^?!4r)Q=|oIiqC;TMUs1+riw^n2S<z|??yBU&Y|#bBpO{!x*|#PDAX0+fK7Z#uCdu@g&=AJ|64ULo}lwf09<N=5&Tb)69l~JYi$GkTM5an40l7B0x2Yo?2gH<YxQf{{deX}ZF>+##4CLTcI0Opdx;nLj&(Hnp9=L~n?5lGNR1CNpGSzMjN-<0JF0l}wU#2OE~|9F=`Q5Pc@8{MA@dqF`VZBk(eUjO|7rxT@kd$+6+uq84E2Orl_rt?qYgy*81da;Pb6Y-9A(TSA7Bn{L#&7p8!VivgUD=46kvo~9Ds~8hSgz6;Zm~8sY;%4>6cVjPOlWvdYm#EkkBOrU#Ttr{sm4_LeT3C8Ix~Gz73yq>e;Te?$p``blq(X9!-z&Eb1s5nVCYcgr_Sl<C}TKT}8Ql0~QBCcM*MMAL!IWFM?v_vnl}2WhEtEdXc&GyXauq&@_#h>z7v>|C@heL;Ax>yQ@`C1X+9U(-(_kijGD8ZjHpD5}zV>NItPznKl~*qs(X5qhi@Vrffla+F1PD%_Pv^g{3}~633s0Lb8lg!<HjTi_lE@5|QNb#E>2b@ko^`@ij7P%Bxi2f%5t2^8>ag5aF~N8qq|D`Fa$OyXfhEfkp~xJF=n~AeyT+Bn`iC88?Rl%e$k%!%YBq6!5@#+gAYE;zi2K1-#w6ztF8(^zaol;)Ab^!i*NVyq#RlNx}|xq6R8@Z`Ef4(%rZa2sE?w9V*~U<3^AN8OA-dlnzqJS%rd_j`j~fjzP9EjE2K_XWQcmm!3p$OC6KiWw{=vGFJSw{ZO9{XM!5e1Ta{(>Vesu*244ZD8H~xh1=B3{#M{8jkS_f(Y0=i<vk$g$}brM1*$^F3m6$UA9^nSG7zWq-)ul8hr?$*{>OEr&MNFwAnqAZ5jLPX>)8MmqeV;*)0oUv%2*fW>qrM`yy@V*+JGPh-*z)kn_XZ#fwc2t-YXIFQJv#KEO)^rmJq&cTM{ekK9Pb}wrf1lk6O_*@Y&33JVIygoJ(oZ3~JT?S-A9_jAt~*zn*cj97bFEI#E?T6xW74sZz2sUM4gczg7#v0yc-x3hk;etBty8l=%Y~E7>nDLa=YRCF<=0{QAP34h1Bw5Q#1qC<3rIGTaK_3%^H`nEYTVcmS%2`hw~?Dv0)Ww}-%nNci(F9c@;I9y!%jFPNxgEdcw4hCoOmvMH6#_nF0_T`zhTXLa*(R*e_O6QlTl?6i5H0s1jJk9YURQ<`t9T8^hzh>NccGf`FQ{JEg|Gt*z)^B{rBIbA11=lH+PQEvR88nb}P9SHZdXVGMm8<@-s#!{5s9Va?`jw1H_T_&Dc*JQ$~Ms6=X(j|TGPv#+fswenbNvjpylXNU-3!I*ozVYDyW4!7)tvyZgxJT5>5Q^!P;S4KsG$o*(7mtk;B5i(+EZ|9aP+bN$dyEJ9u+iBa3(QK_mz$dG8V$^X)lj@UWi_^Wjy`{R{|<!?4Ps*K3z!BV()asQk`oIX$MdYwDJ7TNGKdxt$?|{04*jTE8l7#|Y_>J5)D*ssI+->7)NN1rb+O#M7Ve@HHqN)U^s{CIH|#t-^(=KDcFs@JILEAQAEsq?z(#NCJxNlxT{2ZzDG!tDQWoaP={Z$!%y&zH*bQmg$2NxaA$>m3XcL((+<<Or8u9|}>QuoB&8#NwL7@x-bhNEng{0j*9}HzzqMJt$?9k73KL4$U{XO2{Y&o&ssh%oxJc~86Eu^mr&MWQ*LYvcn=uPOl@H>OY0a{~<V3)JGD&gt@zPkd3L!GrHCcBDdtY^sp$Rp*qp>!zwR$t1vXG?WtPWwH=?Huu)tx)5;68~lXM(8#5x@uVx)>kea!mhMoGKy~A?c*c4V(49n+2F>2@4A8BVY>phq^Jwpwl2k~+06m7!HcbR0Y<bjo<@<qJ)+d?=8cby^^NGob@?zO>glH$%JPJ7ABP_d|56{cC=?7`a$9=3*$rVDl|G@&HqAxUdZahN;Yn8LgD2nb3R?2{F6hE{b8LBT%X52*F}IrEF2VaJcfRgige;vTTHyLoA1M&rIzwCiUZhSKYq7mlN=<_{2XmEGgP!!h!9a3yLG?5n#mZmbIV=fQV*P1DQ9F)FdMR_TZ(|=ny=!l+pO!Z~s58VARJ)I<`iT~`Jv1J+IN!-``A`)My|9pP$Ji>xgJcf!00Y=hs709)!x*DXw@6sFTnd0%JUSRb>9-6u^YlnpQ_J)I)))|}N}kd0WZrNWs{L|R85gGd9bVi6phkhX0Gf&vGW{Mose_h9Kv-`+cW4-z=%2tU2}{tqkVAn)TSh5j!YWs`1#z~<Lp;{x%`;x`f4V*aXRFR6$!jVMRYQ{uLQj2?xZ`0BCV?lh<lR2h4;b;yj;Ao%$uCXocatqaYJ~(Rzp->tI3j!|u|*7$d2X?LbOT#FP{MT*ndjBc7?Z0w$a4u3rt~F|=9gyqPQ68VfZQbsd^Q_-k&24=0a44?OeaCt>?GFNAsYM}Q8iKRIzSwqC2ncQ^Gq2Hz<AD&#gfH^r8s&wvqWF3kvR0C46?jG3xy^-07-Hs0Yw)G{m-pd2T@{#mQm;!g)0%Z`<>iOh{~W6kS_AW^pzlga`GA}gJ|L+Sh)$pp_a^u0sBNoVgo$OQB4uqN558fwns^#lv<S}4lhXV1Lzj?Yh!v+y}7Jv8#B~#&t(2rW8lG>>~eUL>EOXf^BUkxv1v*h^dOW8=u{t*`lhWak+YGA@y)QFhvl!d2Kz=Wj(y2oS~K}-#A)ACL`p6Z){R~t_^=Q>Nv;<2io_Q02M=`A-486YDxwXkCr(>QDh!#$A?2lgpY$rRa5XoZ!hNK<Y-}&24wwQFH<5x697J=9s4RwkP|E=+ROI6W20r=d=8;!Y6P2zqht>e`l7pFAo#^rd1HORQVucAjaJ<o@wxOSFR!)dsm5O+C%#7m@3!`gN5U$5GrzgQzb<=P?k=o^~aYe;GwF-+Des5(UTT|;u;wQj^o1sr%d692R-C|7{Nx%};{h-?jN(VhFw=hd1YMZl&sCe=_W>KnCyKjAa8n#=<3~e@h4rqs-ca7=oC_N67U>Wxx()JbQDNR2?0K~(IUX1x}qX@;~Y#=KWh#%dC#|t@DWar2zHJkb49rhw_G5D!>U75QYQfNI-x*37!#p)0Ll_DJ|TDc))`x+R|E90z+_)v&a$X}$kSwb0h9iBw5876E4PETEW(Oi%#I-Ks6TS3pWGNFt$6jR87a1ZZFN|Q?M=VY4z&f6qH4R0c8MD}R(LcS|ck@ru_aHG1R<|#BwJFP+65d^%^b83;(kAY1LlV)#95QD3gRL~<)?NnO`8zrYks86S+{hYHft&m(w$izpa5(IV9{T7XxBRB%&5ZF{J#9_IhA&zlP*3b@i>=p`AVmf6{xWfq<vvY5QsSh)yq{XDt&PGzr$mItJzumA$<Efvu)}M9E)pq|mgF^%$`8RpFMJ|(emzf)ztQ@SKN$cd1aIiMFr3HIu>81S9iJL9?rAS&l3vIIzFcN}PLROCb70AHRW~gKQn50HifC3Tj2GopZaVED#)z_GpSo3%ztqa7f5H)1YR<%B)I)F8`b_46miRDV|+rstIQh8_H?eT;+c`@<Ok`Ll2StE15bipya?JzeoOoYpvQHzLs?sYBw!!;b4i5cBT!d@h1|BYjl7U3}v0|}`s9o(TK1-H?J)lLYlI3dg;+c$MrZRa3is@|ku64J~b-0dNE;IYWb`(ozi9uXZF6xdQV9|{!F-J#NwhgDfnOgXg9+kX!G`}5W);gR5^v+=2fytHw}Yv9kaqh|IA3s2NNGIf)1`*nYOKNL`XPcrv~tIdgaExOwuB=k3X(gfDhMswAv5DD==q3;A)Zka?mQewl|N2(yu3Rr=FnB;Fcz_Zax(Z=1s7AI@gohtkM>!Z9S%Vijw^eCc;f7HM_khdLxQ<06^slh6@C+UJ(X2kyhM`!}P;jX0OcX?v-HJnTuuii!-PyH;MaqB|YpP^~m5gM#h>n^DVNi~P!fQ+^y&CW9hj?F$C2@)YHS~29mK|}LXkX#C~ZLl~8cC?E(_fVId*IiREdI&_BB6LQrvw%5-PL{jPmKxBzsuI5PKUq6yAOOk$9VdQ=NnIJf*5MS$k$*W=dX+!Q3R@?#=~69*wK7^nhus#QN5H{I;-#|00(}oL>ti#jZtu!3*VMij`XvF4^T;xPeM#Zs)k1z+GH8?HH(W^B+Ud$iBktY3<;Rgv*{2jmW{);?1djSoAeF|cNXb%{D2P;J)ds{ae(*LTrRbymv9{y0kIMy;-$b3HO@Qm$RAO*Cijs|s(4L4asBO?w-O5S8l44sa(N|I&F6N>P1mWDy3pD;jznIH=!VN17vxLA?V12YY!jpwaIs=uok}qLt5q~`a(h4YN4Xc@9y}Xaq3}S{k4jQ$Oz^eObnwlz>@n;Xue0-Pe$qVzN)idCYDu#`UXZ`d_p)I0N_>&u=o%|{|f=1ZX`=>Z}+i_x;oi_Zb5$QTRb)QcxiUS&@sJn`+q{^a&XjX6_;3U>GBY%<ykL}m$1NvU`sNlZ4X@i+}3dR#(Xs{Bk!pGxYU(OOrjd!tVJ(U@wq^UV-6g{zRmrd#{TJmRs{^_8-F&&w=G$faOwG*%l95D2x0rM7$wzWls%%O{613CXXu(CTA&r^(NJt}aBYF}4i$!FwiwK40j)&PVolW2;_(i&bP<ivFqkt~Iu%K4fa95gcJ;Cw+~0v|G{6la425aEtjZ#xfQLtWbEdkez#;vr!2o#N<B@I>?HN4QxoSDxu0v3HuFp~ucf)%EJ@Kmo=afVD5&IP*R<7%m35Dz<UU_XnCz^imP~?JNLB&SV<WEUXiDxCZY|l(h-ce<Aj|B57`uS%njb;CnLP!T^T<8|TX5IM&*UPNg|yd@mRXV!<C2H=)1t8$iPD{Cm=vnl9cXII@1Yr!+}52l`PNT{0g`0pg+vEcCvodu?p!Dtc(@JMtYSy2zfujesOjV+3n|l*b!0MAXL!F-0N-OiLF<8`u3g(VyVSRVGbXr_XYYeLYSAtWE*Sd9V~S5RsY#0PqX|H^m76bi99}C8YlXDpVda4FD7<u6tY)5z2_&l$4a@s_fD9_ES~Wfv7+{0XP9L0T#)zSRTeAz{J8dB>^%(DhtR(L;zdMV_`5XB9@0Cxq#t-gM<-5dSvHpN0!@)4+pie0fDfJLZLKxT&#GZ#%_&y3$->rAsLv>+E0jWweBW^gUtXDjyD+|5fqGx;=$P{RHr1JteOw=oRjgj_k-*0^C9z8aUsuFC?`~^9n-J(j3&2hC}eWxHI=_g<qx$P#Z|JsB34tACRbCRiAiB3-s_Dx>T8@EeM}+!wnK&y4;SAFkx@+1laer-+HU;qY=w3`Q&B@Lb*5H7NnJ_O^XKM1#0p8QN>^SN3fjvrh)WVcYb|C*momBqW|89p!N9PS%sUzxx-tViAPlSOBjo_w&{?0EBPs7VQTnPWhNq0?W>z4FoJ|xt+2m1_h*OgqKJQxQFVaPrh9aNr)Y@+uD%-YnKWvvOrS~3{9WtMK^?D5=`eHa+dR^)LH>v09wQGC&jBQ<UDdph+fdd^&31iszHcoQsr?a^hNUyTGav9MmAD)}#vmcA(ySt&Cd4GHV7;W@4Ofvi%#Ok~*!2HT<v=MQEOgBtB-xC#O0d<x_YNH;LQhv6lYiDx%o;+VZQqZp*;w|>N{Lvjv=D_gffJTG4;L-+75=|Hv+qL~@tPj&-hk@yXnY#UZ?b-3Mu=B<HKpa3VNj*9Hs$z`ZSXC=cOkQ4Q2&LV{ea(cTNRnE5jVi|KQC8B#6hyUGRjc%MRdT4an`xxfGN(e{B-YY@^wMj$C%asvIG476Mo5t}<WeKir44g|p+SQN4NM3RlBE)TczAqxI7ooG`q<`Sd2mpgrpe%Ze0X?VtPhV59jh<kg-lVDR*)vc%v%`R)2pVENtdnI#)a8jC9t#UA|vvyGxcUKpQX;PoNbf33@-+1%{=x~Ovkf7oLG3AoH#0s-eUL?dzPYD?xdUj2~mxbCY`#P^kOxhkg&r(oOD=+({RH+noP%WnndhqSVsoM5f`rJ!H>m07IrizC;K47EHf#Y+%M8X6Ngjj!*rerVrz5#x3~M6+u~v)<eL8e+s=%+@kIw25r;FVb<!-oG{v5FOS1Sjn+F8(q%pAo!cIIyK$A4-HgiZwQk&=AEIVUm;=j9dqGNZn=OtUGd0(e$$zu9^y$rLt846=a;(hn=wRWfkLO}TCMT5y0Iwls<KkBG@N0y7bPUq5edKZ(u{ggs6T<%OVf9W&(GTVJKjLE!eHs3d-AOW3>0-PZ*T8uo;Vlpa=#fcP@r$B|KgozO*gFpZhAt)(Upr||sNJcz_FqcOHG}2*&(WpERGm?RT0dsjYE-E}XGE!l6Sb)J?h2*j!pAJX?J_{l+U?4H34@UzC3l4yAY)}sj<mt+Vs+XQoyG;}oO$)VOC|PQ>>EO!jg(&})8Ln5ttAy?SVtbmI*@^3|t94^dHRMuyE`%)EJ3p1R`|uRn?OO*s;%3z;q4Y)MW5mtPYz{Y$x0(F6yGu>1F_U1!n8<7=;wC3%H8Dm}=3d6o!HJh{=x@fb4LD*gj59$|(Scb{yB!V-g8`7BnE4mXM4m@N*6b|3WoE43J4{$j3<}0tE!x)3DXf}lsSVS`NZq-3&4pk<X};~g)&BT7n}0{-@=NX1=j=upfK9G$)>+86&SDZ`gT}NX98L=(Fl#x`VBJwg`NRQ^Y^-!vTRJNebR-jT01yrhip0@qJQ@@4TBtpat8uTz;`YZ^2%lHGHeI!;(e!~?^wrB@SaKCD3IWb}*|7ei*~jV*Bhg6VI-7v|OEN)V=;1>6SU!7)$}YF9D;upT0Ul37hC?yaM$<AR5*y4!!+hi@u6?F6Fbw`@c(HL3FiQkjGML7Bq*@LtGUb&P-*M!45<h?!yTx;H36z*kC3%L6BEnzqXx^f(a24vNWhk5AuMS^`QMMmCH{A8tiU}Gu-P+;wAHk~??DiC!6%S^CmAY5qP4_hR^{V<nd}&L$w1eFZEd8&(fWMG@g;X5&ny?$Z#*eBaLXpY-TVk8V;*PTyQ75uSRc+@n)|CN+w|m9(#fySJ?_!dbD=1Ksk%L+1X*W~)EMGa{8OhepbgJKr;L{5$j26bbV0K7S>ZvY({m$g)_{V#9N{Aj`-Ygm9tH8S+XOdPem>1gZEJ!X_eRl7%o<6UaLQ%bQH9gYOx`pJwtme5`ri{R{XAp!|H1XFz4)dQ{-NwO0X0MVKh(k#h5rVF~V)Ty!-4~RW%A##SR*x6_V_LC;gG-1juQ%<&`R%(q6^02$t6&=jYM7fu!$^{K-VUr(vwpaY6e1FuxC^z++{2%S&ZLQR#wBJjs(Bscr3A)UL>HU-zqSNuOn#J^#J}M2J$)|k!(O_)_0$UTG;DWVwBEc5Not-f^Xpq^7o~WdPjtQ$#mlltHvIOIO=S8EQ255vg~lyMK!ZNi0budw95;wf-q52@TRsJ#Ga@0lneOAGV8o-vFmgU)Rc96p<JI!I9A&ZZqJ6@#*(IFNo2qwXY}!4n{8~+-Tg+=Kj*QX`8X6F9g*zHUx|rAP(7L>dL(!(`f*obCL(RW`;4QS?w7Gi4amzs@q`O2-ZwXL}#%r;j@UFKrP1H<&h4iXs#EA~#sge%l7NrPtE3$XfX*(~f=g=ilD6x0`s$ykngih50J?i*0?_P||+fN2~n*ThZ{CAVRM^I2ZYFs&w5ED5wZC%r^=>A&LQ?dPw`~acM)53ixG97`a5PwFR8UaNN>0S&k9{+bpiG@4drb8mvMGY7R%CpoeEk~C-63qg#`d96Nqlt{J-DLnFqkB+vR}Ucw2gdpUC54ii+N+u<3v*I66SpAnNABOx+OCOkwqv#{8L`3EIQVembsXg^2ygMVE?0;LjS*td3x(i)MZolVJALM1V&Gj2d~uno4GYw(6K38rVQ~@tW?2>`N=XCybVP#}0x4DHlK+3LNndOolr$`N7C^xwk4gTr=~S^s%7cQpZt9VERhMDhHfk6Rbm5MiL}WbS7dRqUe;&j6KQxc_k~-4J$*pJ{1!jj$5$3>O_hEr{13v_R7QV!yw!LIHRG%syf~l|(i24d{{-3yn<s7oDR$o`Fe%rIKs(q`H4xs|IzzZt#pwL0R*ot}jBO=MnA(Ua~d>E_LfCn-L+qY#jV*70yop9uP=s4pA00zMx`M2(2cLnUwzcAh=!tRl20e+@<jy+Kvqc^iE_jqQ}pWc8c{f_#L2-`o*#LNVau{~(1<({c~>Y`Bejw)m_++2TDAC$&T{8enMaVN%z1!Fxy%eww2>$WQj#!KA3x|~GDZwcp&f1!{z=`5-A0u;IoeF`Ryw^mk7U}FD#!!nL55q)X5Gi3%&`26BDcPy;TTPCM1?PRsJwrU`72j>0VY!fbf&_6>V3_NgX@wi=sPt~jz!etN>+@dW^$cybt3kpbx(lW~5N71rA=M9y&h@7%#f4=;a8z+~>+K-b#^5f9`*U!ZG2w`2T@kw*1yl-gcMV4Sw_Tm&ukS`7rAh6+7<f2GZ8X}Jk=R>TF9-?GuR&m3#c)waf2GQC(XZDcR9iqXv=25YZ5qRchJclvAVGB6jsl?r5<7uvzO2sqmczCxf1<40_aag_3zsBjjl|!|7ITlG3cH0yaQhK-lWx5ta;|G?hkJyH28ed&#1YaO5Xy7@$kMICTNb}po40kX=ipH1yIpt-gv4FvRRIyS<zFM0ID7TlfrR}pe&$&X@jAr>{RMq$Xekv8$KBeX9VvZU<pFdr;S|Z9y3h)~XJVK)gepK3k@}=bj`TFH=(TJ5RrQsGv&1952Xc%~5O|-6vVd0napQS!IR9q+f+FMWV#A2NVDWNQu2Ik4oSxDK4RtCXCGydcUgJna&9an>QY3$Ja=BSbXNw3gyi==U~arhyD|FI<wIUJPxH51+Kzo!JnI8M(TbVV}d{vuQWZkB(@Fa8U>XV|pGb1l~jxjiaZ-##-Ujp&j)o@)iY<fLXPfy{5>Bozij;!xjn?}Y3suobhqvvd5@ac7vWWx#CZ_1_TStBHyL3ZN9RXSpvsn{nu?2o!1TXQ*vSC!z>tY{=mfbD2HW3)ZQMU;r?#dQL`{rDc$u$j8PrA9>AU@x_R`>5=ACMzFRm)@FHmnN+>&WmhG;I24aGRK66!0+b{phIJl|8sZJ{E2mnx%n3%4zfjx|tTrxMSyv(DBP-p0?qyVlAQ}gSMVNt6KaQF?pB_sNs;t8f%?#u!S@YENp5N$BrAGgRLtqTtYz5Z-TpEP6=N<ahFW$OdXbxph*Azk7Y*q>Txan+RC5%KX45!gz!fZ1tgJ@vh4?0+>iE_)Ze_Emsy4m=Dz^-vx$ZH128Yb=dSMk9gn7%#-2Lg!!f!rnn?CV;0m!v@Sii26Ksd@5APplN}k9qV7hsArkd4S^W_YKW-=KUY0xTyay=X$)^I|1-`q3_@Xt{KyvNz7lN3ejvsE>VgJXruCaUInb<DAJndvW3<56u%=GLA1&x)TVr`1^qRBy#=h)udp5w=e^rDlVCu<PRG4N(pf?mr()ahtGkFAMp&`^UODL&fGT{j0tz@n1cYB@f;O`CJWa|M$4Ehhhi5i}^|PtM!Ke}=0s^&>lnw7B*IDqeyyg&M=ErQu$9;xV&PljzA=R>L0MtxDiB2>_Dw%@M3UxtE9zMU95W2$9h{Wf|gEJXRg9|tT))Ew;)lGTuXD|ZI@Jn0$=%)qv1|yuHQJA@3X|7b<5e9&E$<-dH)yRs__j?35H_8|wWaUkef%q`BYT>cJa|9AV1^&$KT2E@iil(b9QUd+1tP&lItq6nLh9drb6rnGp35SFhN$eoK{ClLNV1$9HTja&x-gNJ?{U9vc{xg8z9ue%YFW?Tc)mHc$@;Gf=$Oi8fmHrqk^bE7Z%g*7Q1xArUrP<MdsdbyNdE?bH72Uo~LXCAO3Nt_D(Vm<lesYEGnT`&0HW9SW771s~@nO{zwGgc2T>u&&{lmNsOeW)xEtljW7IIeF`MkpV+teTX%OEtK+McKVPN9k}y|+W2=tIIwMFEw+&AC{%!~|>4`S<Qc-*}%Sm%Nhc%>Nn#OpiV)U1|^%GX5`59O~CUyzXyH9dLg>7Ev|s+Qghh<+A6pEW;~lh_?0XFWwR~X$Gz}Oyg88LFG`!dEuR8(10ZYxF*yz1xe?{u)h%~#2}*{6fBa!){l2^3RDFdf-WFDCBwtawcN9$x!(nCfMDMuL(Cyq;{clIhP<uPa7;0j$W?><3qWvYlcslynUSg@{IoGiy<)6rWe}m%95l$dv9M3-5+OF#{LGa%a<oW$7?m6@nSSPMrw|#lo~8)5a+EwSid@d4#7rNCFPcx#vXi$$Htx0T70S14bz!DVy{r>Rr(b5c&_YDd9}<^6U76=Y!wEX>w4wLva-Y|0dyQETJE{L19G{C0J|ism7&0OD9=!^21~87D5x(bcpPWfv=47D5a69o;UoDWt$8jg-JD<ghD<J66nmpe$UK|{+yF$Z09>3i5#H_q7ps~1^N_p55ye-eq9!lH7Wxr}>)P0PhaN@*yxp5@VdA~)FS!YV%N0H=py^J=&0d`&Eb_G9?9JxrFnK`=0efgUcTz;g`(XZJ7Tf_)HO4zYA^bru3r3^y_6%oL>Srpc?(&-RrKUs7|_)K8oTTliFy!?M&6*>BQvW%H*>eRVoMWKnP$S^Zc?4Mr#!@U2ydAK>-|MxErAW>Q#+t#)`xXh(qa0S_xO{I919CCo2+S>_zJx(;ZE;x!iir@OB7d1ruQXN6))t~ai<;izjx=mSkp*dJBXIMA><q66Hy1^QubwcPT2td~%SRy*&fj1gdjC%KR_Fj5aB!r$mEB=Nz#w5es09jx!bhCj!stHLId^@Za)m1;x2Zhlw2#HgT$fGAGL)snCbBDS#c6-2m|F37UkEPT*6$}h?1QLYz>TuPOZ8>fVsv~QVqgzu>#7h~EZ;)Lj&Gjq6(TJmm*Q@){(NfsZMX_{PV4cp!*W1Gw9b4qV=d#ugQrGdgi|Tx0p^!E;d5?C}19e3Q<Ci)7&^;mJb0br<QJ|W+#>X8=cu`!BpXj>-d9ooW=wRCR4qIoFmS*ND6sB$HD2CKw%fcPZka^`uFGA^GFqZALh%*BO^`0O_CYwM5!MzOzvk=e-Fsw_$itq4m8W-fq0J+)Wz0%{H@i25Oe25iH+QmLFP&6KUd=4S9$J?x?_e^*fY)b?FLlw^?8QpwQ`9XJN=vprA;&>a}vW93-E8Bs~kqO9b1S647FcWMXf44Lh>35HvnFl$Czz?MBD#)v%H!`S42SO;Rl>F(FGkb5~|FEZYaC&~CUB}Q?I})mMpCwa0fts_H=b>aM*m%z{V-&9B{#)j35a>Q17Vi~aqEzVB6fw(imHj>A+-qS5zoq+q?Q^8>tg;Q*hx2;Yg(h#sD-ge`hx@aD@xCLlmc@I4WPCkZUsnY`S^@wnZ3_9n_TVfTJO0WMxO=P2?7OB~v8?kKX5v0tLg?3j0cQ-8qBf3|==-N)(}d@&7Ndk-6Zu=4xdgUcqw8HPq3<Iggwh_^<bw#unX(JIYpA&XT7rz(ne{r-j7M!c+P-!pe@n((^LR3(AaI<A!8B4qn#S(rgmv9R88?h_X$ciGOZu(`_#0QRD~gNhnBP4nrKmm_kI{gk#^nF@`4kD!108BKIxKABc^dEwkaU5%x#U3}LyWLYXDa)H_1%f5|JuU*nQ_NofyXQl)*d+YOEC>{*u6{`kR#|~TL-(>f2&W5834&g;2rzX93_;IS2j{8_yqiOCNZI}-)K(*aA43V$$;SGjW%esNxqG62)+dW`&Il-7v=6?<cZt-%526{v?j`tvCm}}$TD401w_HDpRb0Z<PuVZMZ<-EREzqLVXNFJ0sG*?AA%QL?AJmb?D$+eG8XZ5_P(#Sj0dQ~$F+l2uC~qM+%0|a<3YN^a+2X;*20zl$}a<j-KHns=Zw0%Rv#Bc>Iz#nKXgr%{43hm9<JLGalx{^^!4YpiOKu(4)ODUo(oRa!i%febW40Wt>;~e1g(NV?15x+el+sP;L4Sc7ER7;!vF|y(cV;Uh>~Hm)uS`N0_C&|rG1&Vr_*25<o-dkcW1d@5gG`4kXrl3^Qw9ocG&5zQ;L^yiqO=}neEPPqFw=<m4W14WPrU9Z-(bw+MK}hpoQ-r;0r%6Oj%hX+J7r~*r7QVvy{vEa`jGokj*j#0m`QE!6a94TQQWk_WH?B_NC^T)j4DPast~l#u!Ms*$r~V_>^k?-C_cJ&U2P*$viJE<_1$JtL>Zw!eT4Vxe7a}OKh3gZnGo8*8Ci1CH~lT^#MN>IgM7w_;=NX*wKZ!q1Q5!F^b=)95~@PQACh$%UuWAl4}eq1_Zj<Sg}*%((5|xD((j;h@PtEB<N2?7FGtAz!+`7fN_{?97~IsCqX!_y3-`Ivs=%r`7N!?s%`Lw+rENR|Mrxd&-5dtZPmZy_^?w`{mDW8u-G0zK{S4N;{(=jL*WEmH?1B^q*Tv~$!N;KDsFFS#gUnXa-6iCizE@}>+{O3M(j6!&_7mug-JPv_PHPFtzo}setZj`V}h+Q#g;Ru&}>u^MZ_ge!=OSUPCR{4BuA~uciM1TVM=cLxzA4=a?kAqH1cgq!l?r@R3Wa^W7EG{@_jh@tO#Y66c<jg)})yXCKfn+lkq*v!Sa@QH4m@~aP^2X@8s{750qz)#44AtJ0X&Zzm{tm^Q8+O<}?r19fLm^o%`x$HUhJ1-<t%;10MG*IgRLh5Yv;*Ir+)>&r2%_pf?~v+;_19@Bry_?SGUOAQ|L@#{fzG2y@PmFzB9hI=>Hn45S}1likyBIo#0@AJyxP);&`cc50)iE9pY3(WQqy^7ht2#*<P)_Dop;uCLakz)+inhKLSWg4f3_+bnB=zSs4AjAj=CL~G9Fr7041L8d`y*Q(m%drvW@ujq|LJDkOkE17#!GtCsA6g(BPwu!l|0Pkc*73D~#>k;udwly5N+*U({gK-ou!v+QmIGHo=i-&ZK%~G^g_SFHi+KPmTaaL%^s&lnQClY_+a`Ctt9>B3`A*&rzCSsZ*ww{723QC4PG(q%2LR@834e)4+o4YM@@)K1zHLp%?QWAjADI=!D=O(ep_@Q%hU?@%{0K$FDo)C&;)8YaNWP+kwTQ56g0|n8xO4>r#T;pE~)|>g}rBs>Ig@rZ=5<Cf%v(>bBwSnY?5sD#G`595zrYY4H`k-$v0|Sz`3oNFkSNCIYf3ZtJ4piR-Nt<UY%Ptbh74BU0Oa60mN-7-6ix1n;b+f`ir5dV>PCm!H0A|pIHKq!ST@<=V!GElubgVJU&#MKKTmoc*Zi@2#x>@)y&HlG$G8+g5L>(6h;I)gF_#@n9=Rk!q2G|H?zr!L3vOuB5x&A7EE!yo0I=wa*-i3P;k5Pai^P>&&7}oVanE*eB1pul7ghhSA%IZpn5CFBhs%UP?;RE+^7OLxx4lRL0)a`f<-)AT%1~s8v4AqjjPFbh8q0L3p8mu;i{#jNAgZC195+H_`Y-5tLhSy}0DqgQ^<)!{BcI?qH`9n-VB|aD`0m2-ax>F^3EdIs@Xc}H*8QLiI{~esW5L{IQsadsx*T^$ahUV@7?9Q+VZ(7n+W7L!yrBYOOoB!HF6kiXWk$}|@DwdL#hZ;Cwcq3fagk|zzobr`UZWu-`Cv{k82|&46;x>$0WI69_FFpk*Oj^7pE@R9&xIC^{LvFk^V`uJxX7D`iL+_=_=lNfN(*ICgzJ$*YFOo{x2K@`=9?^l6UNellQB){`*wlT`|M2+~KA~3~i$o=5@b3=xb|P{=zXsHzMOLGQ1HC^%qpBl>I5j9dYgw_**wcJ?TrvnJMLfPpuCqKM%p3&jlB;MscKl3X&Z>=WZom6N_g}N)olXr&r8vLT)LfG}3y+LPb}$cmG5bD3aM8T}-e9G8MRMKe$O+ee-UOcS^OVRb+?fx2YN<(G{}eT^E%RuC*jDQ3ON<a1%hGH>2ybgh3hRYiI&uZQW!)3jNl3j1u+BfEy$Kk^9Z{U;s5EHW1Y|l3j{`a~JhGTX-lVmmNnW!o`&5uO>OG*A&=r=|433RvpuNHpZoq8NyVx+2zN!u3CU?pYE~|>XqP%b$&Eap1ad_WnLdqGij6~9g?0jbW3m2WVfENo~4@y6Eh~yD-Z<n>&uU33f6{H7bXSD?^UAm4tOwdor7f*9(OVVT!dNI@LnYSIGPPT=$ia@?byjY8xX5E$2riAX)sTuT{*FuYiw2d~p#?I`OY|#PWZP0TZY=xnc=jX&5{wPIK2~O_4I`*{+Jq7+*A3cPftu@x#P6A3LX=dWd7|lA~t@v8)3&UKs>gDzQ0sJGQ5cGG7(3^+vo#LmZ9D`Xh4jh$F=wnVl72SzQ^bl*vEpW*T1+vNy83l<wQ`Qaonh1#l=<?owuIWj=`fKAptOq}U%IS*M01cIb=l=KA+=<-6#`09ONgjBiX<-M9JPnL$+fQU&S)h<t#a1c|-LH7wH(#NkcAN7E1*4&HzNiN@w(sO!nbA^$ir36_n(hF3p30dg0z`%JJ|wifuD4Jn!Wu<RqO722i=vCl@p}MT(=+W>(VSHa_Q3<_^09Jk#O|~Q5@xR5HG!M8xRo;}1W*;kB@Kf{M#5jNQ{e0dX>#1ZJ$QptC@0J2Znz!cR9i9o5*GA7**I`}6z!l+YO<u|<PyLO?2NnAGSo%v)LrI3n6bP^ZHKpkbnB@qa8aXz5ztiyR%tSSGZFTvl`NVP^OHHft}^+hy!>(1I#GvstL!yTb2#0`ZI3`cb%ON%<C|`ehczbW!=K9An>9g%I7~%*G2b9-?@y4-+<~g=`l_nlkmyHP4C^i4C}H(R6su)pDym=*dIiO%I#&xN-DS;#fNRMB=z~y$C~nMWaFOz&MCP-b8NiQx=(E0^a&-p87&21fZTQlbJQC@MgcBHCjFxd<C;~*jLmdWYE#m8#`4+A}<cjbBe7-CKREa=-^#wZ-oinm#r;&L>9&&*|Y_)AS@(m68lwDm#iP!g@o`^1lsVWcT+~--c-66sS$>)I-d~y+;J*FbQgCje`0Z#pY9ef$6QTRpjWRnGp=Tt}wcbP6UKqRf!EJqxeQy@2#2ss1^1qakT<ZLUIbe2m7xKHomx}hp`KCsv>**a-2Kw6_%zIRUtRH?FNxNhM$YZ)z^Npso;hhAJ`3k^SNoFZRGLm8NvxBr9!%<m|nQPn*%2(lJOgrLTSk{a`YUC0^aIs~8`s!US+>`a!vNUDYoTpIWaAOiYcPAe!ov<ksqu%BdqnERcs?|KQ2f>#Hz+7_9gp;Go`jNX-jA#ZVP$!eD8B@NDaf^2?zJJm+|V!|9s)p%^Ik+J$U_?Om|r9*D823;VE^1%Mi3XeVkkf{=9x%tu=+(yi@KZmVdkY?q1FrQ!3wri1PUsfO^2O=c<Q$etb@wkADX}WTRuIzCC4n1al(PV{)ddJn@6!0y4jjv;QYjm)1;eMg|3$6^Nt4ULS)TuF2A{IT1t9L!yYz&n7t6;3op}^v!Dh=U=LxtdoPQc5ud;q1HCT2DCui=G}gvJ0VA0$cdUSS)DgATjsAe2YsXn6(>2jbDl^YD?zLT>!Ei^QdCC3i~2M7l9-g?G~%=bIMjVR3CX&dl|uJ`d`h*A7Dts>NGx5J#U<Lfrshr{>gDD})MLh8{SO(I^Qb+0fdRH*__#_FzTK=dgP^1w(3?IoGZ16$`D*Z~dalXR<fg!%M8LxBa_?!icyEjU|JVCd3Q98J_5XNOpS+DX$Gg%A*3;yvT}JIjz3ga$n9RGAYsM!~!(T6#m!7cQ$}zTrv~b^#^*j9X0Iuia7*6bKtA{cQeEMhlM3(6^0gobjY@{;pWXiNay-h?qD;hOzz-r_2@<Jkfz5SkRi#LOZwi5B_Z9DrDthIPMq9lX_v;9Q4i4$jz6Fdl#q@@fNU)UN|6XkAPKofD>q{k2U6pS8Bd6jUp_M-1!2cC<O<iX|2(K8>;Mmd60jq%;x=calpYTvOytjYzn++~zoMO<C!b!hi}4U?9hnCf<F2jFb50)l!3!u88F6zW!>>fd<mRr1^VU^_1vbSIedNE9TvuDoU4aH1qpjx#)nyL28UMf-{h^64zvFVJEQ-7cbAcIA5Uv!Rc_Q$n(fG;ltfX#)g61g@1PfD1(qol7y+(HdfL&j2N0~@LuvcBcRYO-O?^z?Mj+erZkI3ejb9k9p;9Flsw#Tvhmrfozv{}0LIYq$LSs^#U=+YX$Zzv~qkss*td`IIKk3TC&+8?k2h7DoWvK4D<cHSwkliQT@`2B~G`<b|wbQhY*8s8FhyO6|*Yk`j=OuT60-3I4x_`WK}!A~q(%=%=L_7BIyjEVXxBrR(l?E+8v%G5m!m1+VtMRm$lMOKrBzE`Q_U3Tvr3#iBGUUR%!3qP!#P2|)P5QGQVUqgejS%GD^>0sBs2bfA^1jYa$W;}Wa@(`-A>pjt*EEVta7<dY{@VT|Q`gpUNg>}nvYpkp$y<ZFNt&DY&P~5o;)Fm#>UiOPgt&hM`aQ?Ey<~vt9N;^K%fQCBxrX3@*D>o#&FekN2VU{PCPugAiJWbGK;mr=(_}x!PRY~*>9!4gG00?t>%jv7VMH#stJHi>u_9(<q%CJVMf}z(hk7giS3v{qj%-p)}<91(P$RvC%pW8kNN)q)8TenfhZpK5v8kAgGKy1|B^)5#3Zzw1gHSA4TiJHe)W#XmfrGALob;3A0I}g-CE4Ri8P^-3Q1Zd|{11B%w`%N5bGfWq6E&8UaciUfG?3F`7JP=4L{dr(A_=_9CMSfW|)V`F4zpEaBb_NW@X@JFFD%Z5?pcsfk$U~?tj%uVFE9PrGy6`mvQPlyW;h9?5n*l!-=I|xY_rxO>j`v1RiXmhN0~2S&o`7sEooseMQ`5G)W}^)V!oce}>?-Z9{rqyhg^og9xXk8^2xR#*0M1@<iZHO^-J2P8Q^|ugQg2?OWf`)6bTt0!3jLQ!;Qx`8bKmC~HACO3HkVX0w_-D>lZs`4%&Tq828{K(G0%1=sL;0@z6-i~MEw)Y!fZT1nFS%dZ=9Vw8Pr{W+K<U`*@8k5W&NbA5BehNC`*!=+T%U}7)jT|j8mhPUrO*~*buU(!by#Y-ae!=E}M8@8<0I!e~0bMLeEeup2FUx$#(Mch9wdtc+HsdCVE-8+M~sM^tFAz_Rr8b3;sA`JG#~ZtPYAurRESFTEq_92fS&<NuN^RxHQA*8SGJO2!qAi{g{gPcKb<SaMZ0ANxB32Hfj{DYu04$(<5r2vezw)f6P*DUrwbL87Z|Kg|I6v<D?ftuIZ)oiJIS@sX~X5(0<q`)SU$~n8p;Uh+upuyrJ$71K-Tur~o`$L(2^h0##N#T8VaJ;H;hfGN#3;iyT<tqZU8GA6RdRec$&po`S;J2mQeNzE#=_;|<j-mQt$b{8{bI-I>Ve%+E*D{#<es8<(NS$0FF<_c9I=*;U>fzdcPaqaiUnu9J3*MtG@mB0u&XIrk`$pqF}+#?VBj+}^9h56qFnM|Q`C*)QaAi}u<mJ@aSf$K898lB!&~fxNg{8uYYraOaYIo~dRwPYhI_7SC$X`o&H5nV7bkBTK1~T*h&I;7yQFGg#4G4j7zKT~ZZlE;5$vxr(kT)wrdp$gIs-iwMZhARAWv#yJwKPNaIlE0Z_*YLf3d7)aW8#d?OVp8crc={j}AVc)eomOH;gH_cnU$}~@PV4{V~>&!gHb1$zSqTMN9;pr9kZ<eOvh07PM!I1?fDZ9Z@)B^EWLdX=k%n<J>);^ojZ5P4;ED#wOP&kZjiXGq6`7t%X6XVZGP%))`2=77qw>3e)!vMs8CYI}Ue*;6zgrD~i7uLzQ+p~bKVltM*$pl={!F;Ql#6G{4Oq?{4!+U{N&uz=B|BVf^C3doR$0Pb7lR&dROL13^n=3li*Yv8^)t?y5fkKVBA5ihsn&ctj&>3)3iGs|=%cHb%2lC0d7W2|AgngqNh*SY7n^29UBTjR~=(O&>mD|6HkcVssB)=JX-fBZgsPSeS!@p*b)TDR@{A(9|3N@LlMW;!NVoZ*><3EjxHAArF{4vh<CQT@U{+VKVfOTYQRY;4TUFxr!s#7M}PBr<$9bf&5HPe<~6ogr@4du?j;LblPqF==JXtV5FY3Jbm1CwkycPSY+G8<V@BSAqdXSG?W$0h0ot}*J#N&r%HIBNOQQT{SAH19s)b{G|c?xk_Sy$*|~kDRB^jz(ZgfR_UT6F+oP9d=_cebcv|u2s_B-|5Fz$qIWjp6y^OgkiWSkHq-x4AX%DfqMo_G<dvh=gr{hL22U^Ek9vea6?`ioNqff58y*i@FiCqnosm~Rpo`U!Ec=cBcD0|dX1ng0vj=SEAms?XFFCM8dF13j70)$Ee@H9)d_zcgpe>57P&hK8B{hSJtRf>QkKJfuJ@vKvZ|v`?tC~I>d45w6wQu`pvVt^_Gyc&!@{Oha5-(^C-5i475ex&VZsP7?`gnSCRkmNH_;*t1h_6umw};6O;DmgsW44lTl;d7jm%>P5Ct*r;Ly$sH-%Z^liwXE*~P7ZWR`Cj1Z8h0fUcYJIe9nLXR`|L-&ZJz=-vYTWKOZEb-ue!xeh>7e3OTZzUXZ87kmqyk7uivi9qLB;!ITTnuRx$%2e9(R;tzydxnEb-xL%=DGK^a(apSId@B-bxxlYjv1@jbWz+FLgf>2WsAck{a&ksu$TwwgvyF)%Q3a#r^$kRPO_b>+c#<){t_tSd0s><Kv|Is(xUn=KlXC%Bi$8#SNKtqhfS|h<JFjj33ybeo*CvTbo61*p@$z-+O+vP~L$;5)RZ<Y(P%<E(0Hpw<0G_g6a?v;Zq7=2GY=vm0VhGual*+PLlcT?)+M{+ZIBsDt?mWtW%%hZ^Xyg%U_^ZNg*YEEy{a|4tA;DjtSDmh_lAISm=(qddS#~|2Wu5O_Eb_CqfBZc?*seXX=498a?>RZM8x6tf@9+MvZYsN?>qqH>2q;l2$nF&U=d7gAy9fwR@JJ(o=vOSOmePn9(CN|zf<rr2^ndL38q_g&2Uk)08DmUhpO*N*KGSvpez9NFcZe^At}BsdB4(&7=|i%|5x<U*5>j30mu8b>e}69e>qY<G<q`hihf<F2OV1ktptRVSq`r*pr#|HcFA5KpYjmZ95gloJtF>hUj#Tp1#)Bo+=+r*)BE`<ybLDe@;Ku@flx9pKIfh-Yr=KV;H1u7_AH(+r%9(9_=X+NwuzoZy!3D82Lf=Xrs6UOGjhYhme$Z-(?$W!hXdFXtwdz63LWu5PtIO4{8a9}~?<0YrH$wFXfGDh~5JafLY-dH2s)(i>wrSRoY^K_yIqhh!e1PHW|0K0AE^{*TGlq_yV3fHP-QA&`dUQ9XU2XoZ2pp&7?1OKn)PH&&P0Jeh0r5N&Nba(4nRjRK;pkJwkztx<aP!@?i!;VBjPIQPqsxfSvPx9zMp%G74b`fA(>Qo@4r7&P<FeFu+mms*FV;GGdNxkh1Ttsinnb@wj4;kPVC(dU;K#q-1_`nwdn5SKG3;3WuD1QR>b$Y!S8U^Wb?n}RH@{(>8zrn|xQ3S19<MA-qw$7u7$;HNY_%?zXzd4jS|q~(MA8GbLC#im4{9-XX9Zy&pW^F3a%VG?qHOG~(@W38ysSA#V^eao((TDosFP=>kcReZkHx6;diQPsb1(oLI6NK?O5_1?Kupqft`9V!22V&*M99Jh!MGSEh4BbaQ6Qv<G(>@sV5Fo`0r|6JO8DYko@2r`_n}tCsS=bM;b9O0)_Q?zq6zn2N&uUjrZ0*Zr;ZK||5lH-8xQlbM`O~h-sL8Jl-YE<G+C2Urrq>Gy-DklWW}=A-jok;x#mVDtKyXQT>Mpzam$3jQ0{Lttc7YUHAD|mY+6^t7SxS06S$gmlx6ri<(_hS2tT-VG}&!)_Xj_(ga5_f^gI@q$~}&0)N$S!@Qs5NREf=iGJQ$l%+PWS$z8A1W<chbaBhVv(0VrR1maJewF9mV@5~IV@!XGSwwa~k_9@K3e;=wQla0?dsW20QncRbAVP2rx*p&o3Siv$R!%gB$&3D`UZI@EPe%wRn`%QUo|Hh<nXbhq+`E8dPx}UJ2LI|~3Ci^#N5L*uimPU21(<W+`1)l1qn(CoUc?m@z#G`ns%`g*nRGMTTR;1P+RgLV17wPfM)K8JbvOs@?eqXZLDLrAL!Va*5&cqvS5T%^ImymNXy*eBPR2KY_aR>&#p|=-@{;mUwOXbVdl#HxLRE*h}RL^%dA(1oLKhDaR)i0TxAsy8Q^y4|s<c{T*XrJ}7^;$>zP+GZW|Bu7?!8@!n7I4N!gRb&QgZ9^q`=;T%Z1VG(D{z-+atu&8Yd%NwF4{k(oHdRBZ7r2T_a5jDFRMDc4?@dhF<#0DaCK*)DV_CJnvxD`oQSJw&3Scd)@<`vj~g~fk=sFf=60Mvzi~Mv0Y1WBNXI(8u(?#}J~Ks*mePn^EA?=bOXB#F&j|#VJyb#uig?_jGa_3Qt?!i3;2k^&oQJ;7;s2m>y^WM5s=2o5-UW{y0iYCBpg0`2Tj;EoR}N)>$)>Kh6mlKjsY_kuSrzI8w-^f`i~7|-m16Xw6k0)JP|0fb)oK(t9M*X_(}Y@}>MA|!wC>wr;LRC;DkevsYjT~yMoW^cEDA<9JnFV#vTD?d3_Iu#oKysf#;INIZ%sqRSGfufIyA!}6y-vo*3g_H7>|*+pEbZxzQygciLY(B=djkS(=r&tG31@0qEg*FAj-<s?nTRV*Ikq7O*C|ZEp2B+UXzKjkC#^$2bBsEuZ+7UvE4+bBIr8K$1-&yny~Yd&yRHFha`#2%TaL<Z8da7OxgtTJ*dvyGu13_LJCJUBP6QXhIvwB8_=fAM7t%>N89=&>(bFk{dWh~{PB#ftR26_VT1!L>?xSi4a0j<wd=!&d`dsD%|U0&6Nd&w+PLUcOT#)9EG!UlS|uX_`fdmCyv#hXrg>oH22JVW{~cuM&FFHX_<xAgFv!s>I42_z8b^tP->|itbqA6T5*#I@0q}TOuI6SN@7$PtdrSQ=u#fZ#`5<N3f=Y8nZKww~yqEB_{KimW{+$!{8HIay7%|PokA=UOOg&Dzl&sv@tLmyp-mEjQSRt0FJkA4@_kKhJ6o%Vy6mSU2nGKu)W+wOTQp<Xr$xyvT8%7!C)CSLA>A(XG)I&x-Vo-f>DC^{JzIxU&9Eco#u!;M`F5~0Mi2&?z&k)BkY@sMrWv?>^6t6YHc2W8r!cnqk7euzm<EfD$K%iyY!P{9}BgPJF&2)iLNN|2|+Gk;8^hSIu=O>h~_jlN}Y`#IONd7kl(HtIcUFhudfOV9+*4QdAk#&QD%Fns>$4Zb-y8ZM$1QVueW5f564xHO4)2+EnwAlJ-Z#HPPmDnR0YPC2yexIrKq|{h8Omn5@FruI~8q3kM5Zwnyr1nc$!Nw?Z(E|7p0_9}DGAsZUiF{;FiTUr{E#RdD$d^-nAF6qTtEjzmGX6#)GHR<a$9Za4sQq_oa2dnF*%=0*2jn58(c-r~ja2{Zm{Bw2SCQCTfwRQ_{X|>M;ByS?3i2VhW502)b=Iduhv+(lc(0F%;4N59{~<H7a48HqRh`=qB?g0)lCwvM1!kMulhCXznyNJvmyePW|J_x4%j<}Da_=95`(-7Aa8bkuB)N!@cL8&QUd(>O16$q6xeShHI^n=4WGu<tYhymUh*d%q2Anjy-N@s}yu|bnqnr{DQkEiq9(&?q6nZ}BQ}$O(?cDH_z#h-tOMIG?>G5V4)jWg?6B;FGDF@i^I}CiMb(aQ>MDiEvoXIw!S7I|gDWZ;iMyoW3KKO(*REEq1Q=!s1>T|aY#k(`qx!`x9e@j!}K0l|Q+ZN{|0z3HU`u2F>$0mK`5aM|J6|NcZ)nx4#JWO7!j!{?ki+%MZ9BuagiHf)HPY)&zaEa5O6)~aZo^VKdL;kSnK#8Ieb(&iDX`-!FqM>A7ytwkOXYp)r%Z$PnqgTj?`5$`vh7?HY5Hr889OOXejBl`nTN;6fazTtw@0EQtZVo<9il6}Q(s;$8aSozymo1d$u`4SkL{J1mD*fLNUm)?ve(Ocz*z;YK+abRM8Zsdv%e5EkT1%}WhO8mymv~NiWtxGj;0ljUFI`>WYkM1}oZajkT(SDlbTIHRiwyd8`Gj$!^6WobaoKse_DL2HSt74x=eJ02?Co+>g&w*(R_|~R{m!($i)hdmA=LczWpfK{&S%uBSqy?zGsNe9=-uZX{7=R!U%MOmj`HWtYXgw-LeDzMB^jIt#$WF(=1%G1I3rpJ1fLgll~<c&O2(STMDBAH&HU21DH%%h2LnRclLFOE&cl(}b^_<i?y(te+?<C;HD@Loz6Pg?D%sa)7|t@HdMu@jp2NT)`q{%9yUg=kNPkz`{`I$Gz9#v-_%FMtF1<`PXL@@CK1(_NXAFN7NDy!QXw><x=EHq-`^g29buE_WJxxc%;iNvHMyR`OCac;@pyW-dU8BzIF_COqtEQ1H#4Q2nv~X!6qiQ+ro#$H)iw1N-S_yxk694+G3<n52q>=Qy%i!m3?#9^09#Vdy@+15Az3nfTx>}iF7aY<#h$g`Mug&MA0uL@_FLOwT!XYHoEBqvgq4#Uefn;86ItsZHYi1Lr1QUzo#g-o5%z51YlA<9b4`{)EV|G&yfrk*g`?=&=h(55G!w*`I;%zS`0O30z<2$uLU+92@yG1+U5|aUHYPT^K1`zZt+;?W+FCQj)=G%x1wiO4OuiWsKO}qhs__q$vesd8k4bs9^H#uuPMzH>{$Jo+#M08;@GL<@`{aNxW*g-0|#T#6f|5vpeUj27!wV{zN$nK~GYL^w7Jt!~`Q<1Uj4o~oT9B7d+Iq#C6ck8$Sklao1skS>%^C=m>Zq;ZMfY3oS_~aK0K=%;CpbQ{7PhwU)a%zzPtN@yyOSs6uVQ6bk$h{{x0*rC92^yHevD;(E<|Ni1kTB{y0Vs7&FyC`R^^eRkpcO+LD4(k2I>-Qp=MdnH_A1Q`%YWq1ERU*;QSQRSuFlATj;<!h15(jh!>nisjVqP9rPD<Dzc!KMh<Yq2Wtyn*Tb-RDM`Gsw$;2Tr|BJG?f24Ya`*&Cv^Co{Ks+DIgi`*(J$oMJoOumLK<W+6&D4}dL6H#g<9rY(aAVdPT^3z1RJIi|*e@W~~L{c=^kfSt;=_ZBJLJQ}B(|%q|G69U$=B4b!b&T^rwZc4r0BUKI@jsx@rf%w38R33PuRl55D0l|y=_tRj+t-3G-~~3fq5aHNOKN=MN*;9d&O>3K$;`m1quG+M&uHUL5HALy*1kkPq~PloHF9yrB-EX+8R(uaqK&sx5QA!rwjl=E6kliP>wt4@({#y9x`ZoBs~Q-S0(c-{r(oPebiZk(E{`~sFcxlIWfpT_PCCZRB=fFwWI~wk1Z~As6qox6BWhZuBDCPIUB-cgGB&poqsRLJ${WPKCbrP}^Ihm_=$6WYxU1Yi%~)FFT$jSH&1e$6$5?1URgOD(C*?MrGrmN_Utp}3;V+1m!8xba@G+$CwAKKs-Cxl}o@4Zk@0gs$jQ2SR3hWQZ)6V|_>6o*Gvp(7d=E)O}XdJ=M8MyQo4$N7s%W;RVVFj1turPhT1(+C3I&)K*GpRR$nn-?s$4}1U&0m+%Sp;k74;eX7B=w^x)rLOg$k=qvFMly$LK|G4u;Udu@cLn2{>KK6Xo}842Bbf440N+2z`I$ITGC!y$elRU42O*_pE$5@LI2HfTn-(>GO&$>@Jq**g`P-5Skur91Ega|R(Yk;Gh*(CC&4$Ub5Q*ljj%ux_clrj8iQ+M*lC0ukPpn$2;|&$fzkxZ&4lpyxtTepaxGq%u$2^OXV5%b4=u<AI(@>|Ix1jnEM!fU61keRl+tE6{uuSL*x(`+&#^0FhR2?Vy{q7Rb!_ejhBxn<q;$r_m<}fuK>xAdCUHG_5+@oLfUF1J(h#%%mHkwVQz<CMtdiwGS5|gPe?Vz-R;&YHKTifwEasPg1fZ4b_P_Hxs$WAB59%4RlJyRe?Vk~G79VKrJ=`9Q{KG3@odYu1c~m5Gp!1|u@00Uv5_Ho{q*X=gfUd$l3x$ts&*i`|W#QyX41;BHnsWDc$W4SV8L+tP;|2YHdn`nSd80d!{_19~A2=@5068P_Nm>i602v01NQ~4TV#IGeN}k59A_3$Wg+(4{x;QLeIE1F)dmeXFR&r$N9tsfQCl^dC<0T{5GCJ7~OA?7XF_Oo8m4e;e0NK)N)Ee;bTeHbi3URWR9j=3)m;GESP!k|V>YQ7~J`+i{aEFjey&sUWkHHnngpu}+eJ{KL^`oUF6N?`sdM14nZLSV3>a#2I2N=cxn&H2t775xYTw%0&kTP5<HC1i)<m~H!@W}C#=}dV1kh0&%YGNH7_rJbYl(go9Q7Y$0SaeOfWvOzaXQqUNQ}gU#X>(0kka-Ar!=7BC(!ZmI#lf+?gRVH6+f3Z_bsS+rW6-vfD@JFw3>EFC#oK4?I0pd!D-k&b4m1@8*^~9K&bWkThy>Vt;#gDm<$X6|C<hM8iy|+TU|OWyd`Zd7u>9`bxNnsdkkt6>9aR#BB0Hrs^Vm`KpcqtT$h)CyWL&Wl3NitU_|LSEarZe+$=)k@2Oj72eYFw-MzPDOv$xW}>~6EkBKx_=wsu46;T^VPt>2gkU}g<KI;n>!1v^%ygz6t@h}(r-_fF=ZY5E@OaLkq2t8AVaRktvhvCtxrg?K$LH@!xf-D$pi?!n-lWEkD$lfjKnqa@9nr~vDvCI;|x;oeXH1RA0i#qCnDlVjlnV2bD&L#csCcy`*z2=QG=^f||y+lwQ-C`<tJAfUrG)?Rq>U}gK(Fld6IM!9%05klC7Vu}G)T*I8o2%956VbkQ36{rk!B(x}2Y11%MjnZD2LE6huFm^^w8}-s^N3wMa9W_8AJg~r#Z9oTu7)vz%Gc(EO6O+@(ydzG8omL5GNDG^R<8a9<CJ=6;^q(o=g`P!v_`a>C{%l;V8ItGs3ny7zfx-8IMZi<`eH3;^@1R(3SYL8EjgDa);Yps&5c#a`sV|%XeWRrO1vXmhqcFoSKHfUh+$+u~46IHugTk@c%cQZk6F`cT?Gcnn4rvP+3yL1<C(R}*M0A%A3$AkYcDI?EIZza?vphi5Q-+y6itoPRF$YlgQMl)k%0TNdveWJUPBEUN2ilP)?E%qbL#JBS=K5n1{V|rsUfKVZ?$rVxwUG5L_)ebK6+$x=G7wS-tD%RA>`oZB5K$+vC$6QRhFZg>^fsq(nLG+>UH<IZ80X2e+ANSe3<#+FCPId@qa7uw5l=xOr_jY7%z@I)eY->~F8oH^?B{2;$z7x>DDtOyC?d;un3M_7$9V!LTWJ9egkcfbusJR9UeNR9N$Xo53WPkhhc;+j*}lwDm>1hzwfP#^?R07&6vE=Q9*F9ToxAsPEF^LFE?uUSSYT|Ek_y{R^AT^BcJ>nrw+JbK-Z^w#Im0NHDp(}d9p(YY?aVD`;+J%qzL#6eNlf{fBM$26nUf(7QULpN*aeya@X>;1;e&y+psStQE^w=)8=_|3_%g;47aAEcQGI4h;yeBh!@a@avZb0N2D)@T&mbyY#EECN{i?v&l19N<u3S<G#f0iM>UMcu@7ROD0a1H@&bS0QN1RK#qFxauS7SD;jFgEu!UXb}?q<k_C^%TZX<aViH3aVaq4l+V$+to1O?@{`7)SRpF*z=A-Uc6M{<Z3o=lRO>5rMD1?E7z}zAlY3-2)pqf3%>5W-wASy|aaKggQ1tECbi)915)f)fH79i}R~BFm)%aul)AKPcs)lW|Sb#;2JakG@arA91Ww2x5IP$xi&fWBs4LcMMQ2X(hvF^Tg#cCpYRf1g5WGit$i0@JoiK-W^>ESwELW21+KkD1*8jpst~6!-Ixmi@=&x@39R6B11M7}P&$*wQs_-0uUxQ435z7GgZ>_;6z+W#;Fd+8Uo_5|;db;{Mi8oirNx5N-&C0{1qCp-$Ok?k^TT*S1Q2x5^E^^2pG|HU6p{_1hSUEeE7_htE@=pbX*3urQBZ+3r0kDH_vOTPNck-_RL7pQe3uA1aljka`RYR&xIE_CtO68Hv%QnK3R7tJsMSYgdDp%SIy!l0_SGzNEY4FWodHwUGMX*gVPjiXiI4$&ZDt0LL1WuU-aBhv5}VleoB%b@*6)Fh+tv7y${T4Zf`E-jdGrzvJ#-Y&gKWs(f3x&DsU#DpV!Ru)aG9sRRrEwJ%y~Z8!C~b$!r|LFroixd>*n=R%Z&<GBjFfPc-ocNUjdD03GVHrk%-W)2#N0CBLfQWLE$#}A=rf-uy-XzaO#}i(Ftr*`z(o6!4dW%yP<gkO-KPVa3C)$DDVnsOwqK>wv?6o$LZDA+B#i<UdEPHicL?*h*)7J;%SD9*}oFqz!CP+ITOjki@H_s^z|mnJxZA)LL|eAb7oO4xh`-Ly@tra{fkLl0>>+T0;lU{oK)NgHFj{mltT2f_GNiI^Rpz84v;F$5`KH59ZtWt$_>N*M!SR}eW1ZaQTyL1L%oR(5UUfD?z}rA#Qkxo0792SL^l8YNXC@@FBTU#2qPYRxEp%&1nEox%Mj8YM)Xne9YblrI~hZ*DZ7<ol!nX9x1Erg><F8tofzddDLJ(jgt1%^8hktdUc?`sv}_mV1Zay?dD{gPsy!Y?W3Y>>A_WoX7?j|TSioJ3T2upd754p|R?1gzjNtd+#|8`LK%MA8x#Nen05q0{Ipr^y-u(pi6FI100FCW7^Itse{-jFMrbD2*!u))wqEFT5av#oq*USi6+vQDDuvC4&75O+!(RTT1#`eV>#>0xR_qS43tMfQil9!Eh@Dr1930cdfAGk3uAoeGf4~rs~i-r}DMEn&E3dkjYou@>z-IYICQaofF{gKbLKzuWd<p<o*YOP0CPHdky=tLC`SjRBE$QZEq$@gsBT8C5UBT!eD{sAbnTK~og?P0A#rGe%hcXlvgV0@}?HZ4Q613$wR=v6`w++5TE5~u}5zpG{@(1s(b1`mAyc=}a#0$#;nzIK6hK4BPx@BhhO)DTB!vnRuwDU-L}c`wnS#~UrQ>DF<Sqfl`!*@FnJUsb=R!X|C&XJc)0b|8u+J?J%T|G&7<6SMw2FKL+ChB~T~5h8ePYAiQvhY9PGFW}3ieu(O$WzDgA;mE|5`}N@D|F93xtsToHw*-RBHOVa{0wZXBiJRc9ptMUTUqk?rT!K*wFTU=HGT8?hB2^A-YxN88ljFUR{nBO6DsIt~LYFb()3;a-S-Pq(L2mc{Pq1-^#>9x)L09FHCp3DH4>E23x8OCJiw`PspH+C$BQM4M3ubdwOLAXxf!YwF13<!A-{yg5oS9XW>4nifqbFpI+=djT%-?jk1C8~Dv~CZ<#yj1!4?Ha8f{f`m?92(86r`X;z!b@SL8N|9vX<5tIylzV$pLO7FUs4rU^M&THZbd`aCNPMUzye^lJozU9)WvEc@sbvA(!)sNy+ns0_u2L!+AW~(IQ1OtQ#@D5Ro!x%}6-Sw}5u(+L(Z-$Ya8+eAO^e1k3qj@cVxkJ#mV*cpygzZCt3<W-;6gY4K&zO!o8$IM`FyD6E2Kpa?G0^wwL>EPWF=;?snyPNmg*xg@<V3@8C{a)8vm98MRH$46&lZnc98p~@6T*KuDka$X8H$cpq}gGL`?mZApsd`=339u06rRFJ-7E<oP`W^Vvf^80tNu!HrKv(OCZQMA9%nl;k8XN#^~=OCQb242kzaYG^%xw^O}AN2&r1&|^p2{(vZp8Ku;xVb)(1Bs0`OxQ8Y2#!N5G3Tp*m8%ff@Km}ko;p&9!@W6>%vvCoJxXZn0<V&gLS+o$4xoh~<>I|Tg>-_<Ltx8G_P6qXMtJgE)C{%HAV^Tp<ZiA%BQplhTIlK3F(j>t2R6$tjcfFgarcB4h)mP*8U1j(XbYQv_pQWDK9!+*PdAT&>^2pdZ*h^Kj(1QGM||_bk%_3+zH&RD&&Th1uM0b2x-i<yG1Mmiwq|(!q$zR3B<*-$esgrJ<00{hG{*dZ7-|Uv6=HBGiUg*<(%I0ui(mY~YlZ1V#XuJ%xg>wXwlWf7okl`y7G(@VtZpvQhzjz9ka6;DKE~ODH|-^$h6s|Ob2#s$JOcT2HN>)EQV*9%`HqD(+WSI^ixQcl|9K(_I!e>J&7uF__9BRR!a}1VB`6!&qv2x`0eC6}$nFG*HLru<JMw_56LiiI@;{laZ}-%mBon$36%0`zKwhxJ*#q?okIpHdLlTs}+A6d=!vnxICTg_XL3=CcR|OQ=iqF^Bz`$98%^?L=$@-qCz!DMJA|#w8b4-mJCiktDsKJuDmXD^P940#?gM;BidT>7+ZKhU_u_<0VNgA?80=1iP@7$z+khI7PgL}%Qf%)-v5JPuNl`*7o#lk7jc5!T?^eY=#$R*ThGk1->%9BJlvSi;HnS)hUssq)QOf1`~jIOev77#alH#q4L0JQuG&o}fxm`f^A_KFEvW4RLqfet2Y#IS)7(<3d6b;#;cAbf@5k!_u9aj@4QPmP%zv=`RXX|~2D0Q?Dw4*lQ1ns0_QJi-9+j-=(mUlN))`5^lgIVV+V{_*sQL+QRr{K2Y$a{#kW<iqO<u-;V+YyH*70oi6NCPMY-up}8#%X}gWEf_qB=-uv8Tf`>bA8SgA0=(7}1w&PA{kXL?f=H?fymE+9ucb1Vshg%eB7;mir#YY>hf?zN<iO?_TYIpLi;?f#|5vQ$*ePc$l!HtG-r;WHPgqU+0k^=*7bv-5UM+BBI)d^su*1#%+JL|WY)`$0vsjfdVFiF~T4@b(tp=+^5W#C`DInUWOU&sONSQMxR07%$)thA50Gi`Jrc`Hw&dF5+FrApu>p&aux+~0L0{mr^kAe327-;$D<AEcXToD@yw0kjOS41P;kk#bm1{UF2oxIbHUh;9TQ&2y^n7W23R=%RY34UZKXi!^)Z+Zzr0?s9PReKQ5wPoixbKM&E7>!9JS~(tcgN|87yg#FZr#4-yu03HS)k(&hKNxjUzPFFbK6bS{M}N=GWPdw|H(V0<HM_uWA+t^X;D_=QjyBuBz<>9fXK$7U-QT?spl9u5a7wZQ9bWj;F3Zdoi4703Y~FZz`RiDH{N!bro-DrNpA|%sUyo-bhxdz;X(8E8&RxD2sS+{Hk_F8KDm#vA-ZU=(xf1_+Ip|Lk#l%Z@Oq(g_Y2ue<o+!+MBeck#P`wk{=4UDR<Ip&kfA6()5W5tWMkP|O=VTxA3k(M04;JQT`pg9Z=u9If8}0O)x};;{08c7Z*;=t&c!G#FthNy$;BPOa4XGPnjQNy%o`2gj`E-Lp%eHk7xmt4Dy$z*!QV%sGUw9WPo1<H;{8UelwkYxR9F9aJormx1y!TF|RrFBL1~fF~z)MOocsT1x3*bNGhl7Sbb3Fucz>W5@Hj+ENANt-WUy>tgGzHGs2nipQ8c_WbmBlfxF^$VX&F6ID{_JP(Caz!Fkfk`U;2ris&ho4)oLwL3zNg;JGX@pTdxC^g)>zmM!!ULyjMWU##;<<WsgjE6?V_)}3ubz;qD%F&?~YTU9=h`oXn<#Zou?VA7?Py~=dU6yCJVs2hT;}kJDCIdl`v?@4RUwv`cJ=FK#BH4#1%VXH}w*&7VvG@LNCzTzW_?U(T9*qR%hmkRb~+SG)&FlT`cAJE@rKOCL4YRs|?Mn63TJUR+rGqA`V2$#xR3E*D09123SdMgrmOz3>ZxV*R`;lE-&!CWaFm@^0U!}!y+goQ{pq(pffmvK<Co0_bv@r*|<6G-KJ$Vp^m8cObgk)oL15JGv`f3N=c0QKTEd`w{;?5%_Dk2Y@AFk-1uVbU)4hWAqEj~+wNgqC4*x@LGrNHf*dA1YM{-<;}-%rL1fvhh&4Rndt<qvuDHKYu1f#Ezds#x(+Zzy@QlIOPyOQiT7~ec_%$?S82U>XAEd4XPc#OI=BCxi9XR5Gl?rTqg^$(ADI)-G!TSL>j7WIS2-?Du6*HOwkp2|O*G9leAS;TjS`eF{MdTQ>?ALMUYAxLh^A%JBV+PB6Lpqm?6zrfT%p-{qy|&jw+6F#u>N7Z!r{25vXv6;XO?FGH0PSgc)DK&dATFDlTD=2xS@9xd5o##uwKU+vZ~zz3K;DT5^|iR8l7^evCcc3oJ_8n2hQRF!X^naF9cx-h@30|}2SN;^BFZUhg6C_dAIeu>3htL)2OOM{MGP95`3=acko6Aw8V{fCUtTte9;8wx@OCz}uwXY)c(=D_E-BN};p|`HIE_5bEpgf~@J#na^aj7``<KNBJH41-r>CDYz4OBXd$rc5GCj@!bKy5kDmzD4F-l-KaE$!Y{n4{2ZO0UyNUcUwSP#X>=K3g7?j`m0#4shcap`E0D!DqP>~I3Yrx_^*1~4a+KUortSK{vI$FF-oG}57y6UicjTHa>uO;mCgH9&YzE<G`krN_ljdIvw}WCJf>u0E-2@Hkzl>=d&p?NQvPCh*vxM@#`ZF@eopu1;Dp{n4JNh`%47P>QP_PDo$qhD?=te`Ce28-261D%cwYbbt6-U?Vci9M?U@($ng4>arpMmMg%l3d~!}aiNyhYc5m|umGV`3R@AzUUH6bh&8H%;MHmjm!%3t7b0<_N0yIy`%G!H*R&iy`NJL)>9u1;UTlo#UZB$#D4ToK9&jy6Xe$9(UhJ}B&#m+QzE#Sn<Fc9@-+1+7=5X9LPcz1Ou4Fi4x;$wN=M;**ocYpJa&Au%O+f7(;$4@+aTy4Y(wyUE@%99Zsy_?)RoAmfjFLRVQVj5cjDo~5KvJvM5D$_gp{WfE7rUuyOo$S2itLarKPS!T*e7kj2D2F6(M&Ounyhc1z!L((xp-vb3_kK7eNUA*ul>x!)5p(@H#*K#O+ONzUJ|#i7(s~mkcNveEH^`!{*U<u{&%3$4FVG|cCWl!)_{&p<kNG{z(|xnM_OwOr#JfC;ZJ8$)UzM8tN!wE`;`P567L6birgW60QZvMIBO8sLjIs7_>is}1QuR<O|LUTVmRR!XtS5vMB+BUko)~kv}Gg~X4m2ZPqq&ONYH;{yBFgPeUxol<_3hoW!0oGCCYAnVy08@zXsO*S9;F<sL_sQ17Ju^5N-X?m9A(|vQ2c6pWsirw)2SQ(D?%ymWH|%!CMiZJ6g?sSVthO6-(H<nd8veBFLoO2D+#dPD8$VGfL6V34C4-m_E@=Mf<1^K0=W`f6D-b>v{U)Yv%Q!#9Z{c6T3EJznjdslP{8&e%@^zGkmDVcONV1i=)h4uI%EZ*=pji_%v>k2S(S2_)VluS5ws2t9^kiBA;ef0(58|LcBlA05^PQ1^y0|OgdmcH|t8x%uhv0Ui4u~vBG>w0^P(1D7m;;#$48VIVQ6#mazniBu?BL1FKtGV!Z`;n`SCypMoCKva}M0QBa3Ut+0PJrR<$tjDG1Qy^C5O`ehh0r~i^C3G#BkjHm4-sshQS4~LFcerD_bXid;(@1a3uIkDxHTR=NX_;c9nX#k*a7}%Y(rqg@plvyfe3FCe1F@k^2^c6$ysP0eJY0!@fuAAi5Su)nOdc%%y(0E>h*Q+TG=8R4y)9^(J`-BwKPd=PiEHZ4R$v)-XDC4Q80mm_=+`%6)o;r{5g8X@L^vav}{`}04cPyGd+ol9D=n(gZIFZ3Gi*=)U?lnKJy+3Up>?$>#2jyF{7anYkoBTq#)f?{qN>K|W-!ZZkX)A<t`C^`ObAN0#^)~gfautQ8=g+M#Fb+MnhYlcC3ls^yZxVBg{7Nh89{BVAl=qXiQFU=$+!v2KDU2OM&O~eL2s-wVgwt1B%lk_m2Nz}yvQS-uE>~)M;vaU?o<z?2H=;{Dnf7X$<PtRGDC6Eey#tod31SLx?Snil5vtGRUYD(d3y)KzUfGg~QFubSl0B2q?okf3T=ilV=r>~860oSvc@nPQl|Q&~Awux(VjaiN{N^DxAYsz@!4UOrC%CoB5Qn@=L#4#g%FauC6|xFrHSwit?|9AX<-y;2h_|xF;#Os8Nb1_kvqV9z{%MH!6z-JfX<PV7$07&bbW3|C-a$v^z+iDS;yRh~t1eqbXuaLbtPHzFKY|Kq4{GzK(U27#NG?M&JAMx-{?s!L%0#C<9?WQgzGy$VeF;>N@d*JTORHW;DG-ZmZ^XCXPPSo6@fd|NFZ<rEgJZ+<dnXp$XDixpDEB#;q)#W;fU+9=R1ETj;~G5E(1(z#o8tgP*e7rp)v05@V|28oxs12|jsb$8H6*_kdn(PJA6zye6nf&Z*G(LKFZBck(l^gZY-TPvE5RQr4s&xMd&l)4cZ7YZrsMxUc^1RE#rJvbr5=AwwQ_In$myP%Ov<i#%Kf@h^U3LAJv+JMbVp51-B?C<1*o<yiWX~(dI64lVs)-$xp`@mOHr?ET)N3Md%*6Z_;@IrH#F!=6s!vz9Y4mMb}thzDSR_%&Tk)Pe_i5W2)snUC>G%wklc9@h~A#d>;KbLK9Rfx;_bTcOnyMS5%@@?f2J%vYUBg5HMQ}NfCo=gzBe?j$ZjUJ;I5Kl;9{r$qXHHxL9cJf5L_c6MC2V7E=MwXf_1|Q?%e{QJZl9xwrAnftxP3QQ__+Bgo&4$=sHmN*q#A0Woh=COz1LVIZ?q5uJQNDb`|U*G%!g3etk~>0zR#fq_${5Jw}L5H%92Q%4G}HJLR(LKKy8Rb58Uv#q9;>+h@dR^!a6dI<%q?bL#GSo2PCznlW6X#8}*e$1Pj)f?8kQhM##4nfxiajY!-Ptrn*SAT?O$-$fnSD_Bt;_Ql&Z3Dk$lSO8Y>^n0cdV`2y#%p)E<qSMf`4P-4wS-;liDBz=H`7HIxHm+$ra6u=sLXo@q6g<v}io1$X+q&65I?7l3dKT2bvcUK>ldk<WxF_#lq!ja!e=CMa4Lkvt2oN>=f`B_~un_Vo<V&CbnXcwk)(Wz)_SZQo7th<U-66{i8?mN%omA~d0B>qHFqoeBJhg=o=GVTqs})Q>0meR}4sTf7uA{YUUO(8^HPgPum37#&cU?V2(bE=yHvA53bpt1pUFObXwCuEzMER!^K@ZXHnYjGi_v=-Dfv{x_Ap~y$>V||EK)@8$bV7GhH_K&k)YPpv(QaVH(vTw>i%1pUGcC$eUz{@v5qR_Zeu|kHhD<W0lu}a2D%!aY+p=wnVpCB70#N~n0crs(B+XL6!X27DSO|iPk)~n-8q3H$2Rw|ZiYg%zK*);diCBn(gtQL<4TpQ*Y<0)W4wJXB9j@k*^K*d(GzGl8fF5wE-|yJ=T{m@B&u!M`7V+Krwj(>%bk27i1V_db;v}<w5t}w|?%AzOR(6T6{JD`sC+5CuKR0)a8!l_BW9M&N*BW|zPu9iOta0Y_iV&gMOae?EBR(4;l#yLlM&HksEn9Pc*BIZWuXF$HeAlI0?HYEoTmNp|epaXYnvKHH!q=ihUhmcTy%qP@Yhr8M*1Vf-ZB*kj9ej8?G9Ms1R7^^g*>Sq&tramjl^wlzTSH`*-PqPI|0h1armC`Y-`wcW$cdc|Gsl7%ItXYI@O(fzpXX-P%w%-?{LXpiJN)0&WM1aY<*n(kx!YH7YuW9(bL*~db7{Li_qKiw<6>vYumPpwf|+z)+M4=1yP^QCS9fi7*<8BTu5C89Y-OjL-9Vp?HCxpsx5mod8kbevv2*TLOx0{=^%El2mf7r7@xM8znJ$xApEIqq<l#5~1oL?8L&Z|+u-1F2fG5Pp^O;yoD^wM`%nZPpi&au`vRbNT7*$6`6HwKRswyGDKCGrB%fA;H8O+sxK!NtQ;JD7+FEcK9fV(tRHKRiJDh@_Y&$wKC<8J;p!lW^+i;5djJ5HpqFdS}J$S&~E0pjt1bVh{OpfG^K025(hFLrG7IzsV0s@ed7nMRzW(LyQ$2tc2>s+pE*yF$gh$5V)80(PLP_ei5fVjfklk_rGYMx!?}O>d#FKe~nn?`o-<OSiMU*y*%Ho-sNs%%CGN4~m8mSeO9f;Lr^Y4uL8KMrhVV?G4ifOj_xwRkePj%Ik$D(x^B5lBt$Sx2jC0#A#I~S{gA~sW6Yy3y%vH45i|g5Hq7I)JpMzq*RTBKm&+OmZymv00c?_A^`!Au@V62fi7N&kSYV3IYE_`^D3N;O|K9knS?$y+Ho1wck?Kk_sy@SJ(VN$8NteyW<}6ts=~7nVY1b6<))c7gjSvNu7(#BQu9W8r>ygHoa0HTyLnL<aIkUk!73@NC1LdJp@NYV6_XHR4ker*aSd^$fPp`(?7Bh(0m(56$s7X+FS6oRW>QwzX6uQGNOy8aRp%Bfd^nNf8kC5b0P%D%C_xrlJo7Hk$D>Cm{CIpOl8Dsr`ohEl1QaYI-mqN>$^WhvEJQT)P8ZL|F7s!=D^@}(-qhs@n_TVKKf@M_ssIMfNl6BZvVj5tfrV%qAtm+Mm*3$xV&*z`p4;l)IMLJTXY)>Wsm-gZt^3$o*}a`nfSOZn_wJdwt-7|3xQMRZGF`H2Q%7uFrQEguW^0M+$@}V3S-s^i%6Tih@8)*SjOl>u6D39G+S<5Rzx`QVbF%x@to!ZTa_5qBK@RcXwWV9%-PF_*Cd;9B2AR}AZ<`ufAty45u?8w^sX-+HEtqEcT10HUk`3Erl(>+{kT`LvR<&MAT-J#TwV7b5C<j)BkpMHDSSF^4WO7zvK5t?lxin2V&c14|6}r<komAB~e41Tl&etYeRd;Q2w&dh!uS04h5@C>ddnrk=T2d?)&C2T5I7ibka&YsWZmiAQFqIb23d#x=P>7;dWT+33s6@!LFpH6v2nhm_h{y}*!y*XL(LsGy44@FSf+bv|sUN6B2IHAv^I=sa7$1y`Z;WJZLRiSc1zLb%G8Y~Yds9|yM7>o)0WA}+Gh8!_3=~ak`+XmM9v~cy_f%9sE8k-%YkHUr_U<ZPheRhNqv*_@h>vHR#@4c*UP|@3$oD`YChKKiT-4>6n1o7hTW2?3>~GdNz%f~7aVa88rmQ8?Y*3!)p?LgE1LI+|P$()DZ`LxgmW$Q$P$&;6B%Vi7B?d#~<MFagmYL5w35-M{5OtN>-!B!bv_^a=UlgTTqY@I$rbJN`MNuFiI4DZR8}V7BkBLMIDREer1CPe2gqQiTA`$=~5fCK9PyiSh4oQgea4?)jL69o)1GHj_6id)V)F>T{Loj3<frc=H0098N06+i)02YUr$A(}TiGhQ9L}KsD5PWJD`Hf#7gf{6_-+S}DYRD3KHV*ne1?LIOrQ(wUMW0hy;B9#2eQC3;y;gx|UeXY8sR2kdKYmV1lK=?Ay>8;lPgD=TQ1>@r_-%M$T)L<L&`nFe$2Z`a^2Xs!-RD&k8~;O#)nZNu7{`}5K&Io&=-iPUjqVF#8kdp)5<=D87Ja<{Ag2ZbYR_J>b;7-fo)q~`t%ZIr!(0fxhdLZB2wVy_+28LWKtUOFoO)^iQegOYyZS?SYu5ltM~xDXKdgaC@jF4gg0{ok$Ug^cw6r<%DkNyg5P7<4ctQZtR#*VqIg>>RG}#(Yu`O5)ZK(226x7VAm#Hd814rvTFMo?`<%v*P%>mou+G-sqstD`e?4*7mxsUz7*ZQhReqCuKOFAu+5q9wz6n@C$bCdchh5*#^zGScLUA{Us!X>@gD>NcOy0fm(4dKF8@=B7J*rZX^k_nWtA&P1v&^Cpu^)mVgi+#hisB8sPdrzoi&~$iG6h0U#;%lMdQlb%0#Zqc$>l^dXhSQI|;FVX|$@ZsYp3ar6OX=JoWR2ln_<8C-*H%$Bg2J09GV44zDou-{Gl{&T)>_q^JYn7LrG>&>E8wa7tUm+Z<gnQoa#HDo%k_$$IxZVx-8QL+)#YLY+fG;K-`Hn_hw|c)Dv^NMCz40Gj*tn6ghnW|8`LO`;lH-6b5~+tUc3x^MMCJ(2YsJo4<ZHRyA`6dTX{(`S%<2bhjHTL_{BUojI%|!%Xd3Z87#;ZUF~z$&5EK)FU;ezm+T?T6fX;tBY^W~69!H3MZ|$@D4e*12uEiK%Bv#Gn`?>^4hZe}2<+s5pqn5~NLP3YF(-x_NtR((X-2Fp<pgB64hb{SSnPg|?9E7$Ww5_0b`SzTF?*83EoR(}hSC&R0gWjoktF=&ex2qo;qjbDN|@g0*@&KYP4rTLKR{zeA?dMUkszDYY1vQlsd+)QcoTr2sHPhTp6Ex=Z_uL66+uMHWkuz`hd1?Tl!5r(vN`#Mw@nh82kLs-=7yo{kP?>H?v>6fqcchr;#_+<V*W$C?8OgCo5YKTrekfYsp4|h<9Z-udtbmwYBB2$>vBWnPLqHrI^2P6yyh4B3!5yZUL7=@1-Ffdx#su+rx4i6PvsEOvHXbI07G^RoLkj_UdPKg;#GxgvH2_!i6>BmJvi1V1EdK{J#yd0?b+v)a~0%+az!-L1(1QbXm^K!i=)K5xM~T=68!Z-<yVD2Bv`4$%5f^9j}iEQzx;1@)5nt=^-x1a(qbseqZ9nyJmN<uO4{lkp%`1||6CBQzn_V@pTeP($P>vz2~noJDWK5IVT1VJSs9TRd*^%rRBB&y>bu153+Y&nf3k1mF+&T^0&LWMSe=pvg>QTXBHkPKjg5b?cJT$Rc2`Sic%UQMKuW{X!)Qt4M!cPU0-q>&;q}Q}WMZ@<lz5m23nqmK#Ck?ztou2&P7{aZ6jAZB=c|NFzcA8BXa??MbAS)urcKg)fvJaQ)?Uc}f)zLwUzg$c(RxHd)wecRX0T#e%GU<^K9V=(M$Xu3TkLqsX0v((!&1C*KZHtyZ5Zg8uy-Cf{uVZ{B=<JN-NEKL!ZvjO9Ne}jHz3w!=YflrMGd<u&Cp^@ES5x-85k~v{e~O;NW%>^nLJ4CuWQ+A08g=fCD4;?dJU&gnn^P(Ta^#!%Yq8)bNf<qH{H7v5ER9&QSFhoNGivZwJ1rd>ocSSl#g^EVY-QC?9t*Aj}vVFO4Ak`2~CM?XuSCbGNtYUqqOq7xi?9)q^dgZj}S-z2h*cST$!GcybFf(C)I1IfP7S1Frma|Ke0e*fmBE142i)G8;{C9A*7j317eLKt<2SUQ_3@+<z_+->{l}S2gRmKagY%hc|_XF`xdtvz3Qh^3vF2Esph(%=820a?&`ewI7cM+xvttc=uMW(D6Ds4wmmE|$-IgW4}^<O-IsI43Z@m2`w%|b)xW&i2I{MdF7FA-4bg%Ep&OaGjOuG(EXREEe(jXW`~ruK?8Qa6?3_h4%z=J07xIX!APn6wL^*XD{I9N&Jf3DpgL&86S)2^Bg*KJpB(t6Sn;Kesl<_G5GyILwBRHe!<iwc{(3poJ1E|w2=OSw*MEJ$#lo)J?e&8;qVS<DC3D2Ck*MXZ~Z!-0J7tg+8XN*B<eV{aB#P=M1z+d7RwkdzV95*ORz3KUf9JzWL@|b*bOL(ZEP&qvn4&Ep-gJr-Ax~A%F5WF*ZWBLDt6KeE+0kXgW8x1}hHJv$Zq{Ss*joHln)LPOlSpXwDSl;^C7PleyjZF$Vmg3l)Z)Sl(!z8Hpcv-1M5`9!%N8ua4E*P@sF)6d7#ha~bNbQURcKc9QeSO>Ig{wQ2+{rE^r@ls@qbG}JF3&3`ai$@#9~xVchYPZc8|RWDd^b&MjPW4=tw6M+Rt3FOhT=i~G9c{Y4Sx3WJMw?w%+jQq7p0P(jOiry)Cp3%LGBUA%0UE8HNjDb=eje)mclqVDtUqblww*s@L>El#Nt6Ku`$RlKS^A(V)TWbRc7e$ZZt0K;Ujw?1q&`4LcW-6omrY~%kw`~xp_Ooz$lRw@^5_1mHRP_-ScZk4QLt>HGuT)1rpfphPiT^!VpNQ_kecbd%f2wM(e~3kdUTX9`WL#MM!pua|+;L2WywkXD2{neocB?6+O@n7HU8tR?%O$mI1r%Qf03QwgakMthLZTyASqjAmJx`k#-ltSIiFwo<0QoJyXwz^2qFN3P=8pp)n<&jPNot{<(JuTei!EM>6v<eoW)jz(}?qN6%Cr-45%HTL_UP(*Wg-9<5ajg0~Ys@oUnSs1cHr4}M6$l@|Nd5`?3Hc%=w@BfMBp{{E65JYie1h$PqW57k%gZ8<bWP8kVF{i!~$HC%xa02M{qS$}>2`Pd7MD2k;@^McT%C!#r+(fu&NSvGD@XNirLb%Fo0GpT;ODF+eoE{&MpR%zY9^qOL8HWs5w%M<KWTUQ=a-&P+Zzp{d17|w;73$I7%DM>3^J!u<tFrCm))x#$%2YR;%m!&SGlDj$<(8}NtpP4q}ni-P@tQq{?l!o|`zKDOkj}Zs?M{@^hwYb)ANG^$h@W;p+3pq&%ef+X<BC%(k3q%n8Fb@Vmq_S8$_cAq$BJK|Hu&rZQpFxKkKxlq*!^u6=7bJSXCld=FQ?YnYY~kJ)#fe~&5)pTnID8<B?Vavdws>K?q0SDC*}Yx@)fs9hx82B~vn-a{93z8HetZK@uL(&pdmx6)B%;30GzL*zBNMbo?7>Hcpr9lCogoGMf+P9_Lt-%TbcbPmo!ws7*R&%|WS4H(8g{#I^InRVU0V=UKuOPPm=iMj<SIp(v&d?>@07myCO54kU&RqC>Z5;SId?pRduvMKsnV{H!2&gY^z(#WN&nzll_+Ta5&=FyA$Tq+ubPm&leFufr-c*ob8jLWjam~@b{a!Cgkb{{qrr35aB5L9H=L*c_XliDv<%*wHE}RE!0g)n9sdk6hj}K1cfmndM6Y%UNvEwSOR={K%at8R%Cs0~6yqZy=b33K^ByHRd=WI2P}3OxAxZ-Jz?sW91`N&0<mytx<d!RKdM0rNo0|G-u%TStB+wSQSC9#8keNtY;v=T7&7}iwO3Oj0^h>B7504vK;Z9#<6A81Vc+nswn;EhbtbgkXu<^Y|9&YXh4O?*)mP5+<s;~3-jh^$7Kq(dyFf)7nlOs!Q>%*et_Mu=M$~O#3Wz*Clgd>OD;XanMhm2=Ifc45_+&qk1$&4fSSY`}np6p>pE+eXL@2AsX`9U!od!}G#I_dfHUTs{#ik}SqP%UIFt{{7G5tR=`ij%B-i5lPqT(#>b0O7M-`BolYA!(hhE1k?gvuy}KlC3xLFwJY3KpsvjMXJavjvjY=LRCADwJ2-#1cYILLLh|SjZ!cTF{z@_?cXFa8SIka)e<PmE+ffoUIU3P?12(##jBsed_?DP@Y$^KJOta^b)FEMa(Q`J*wR9*M&^J8Cwv|XFumIw<icXj?2L#w5`aB$3};NkkPz4pD<lsZ(Fn`qeq)*m9UZ!0lTaYP?x2`|b7>?g9ERd=B1z!k`Ubg8q1**$xZ6FqgyKVQEl8U?B8!*<+C}N&?I+BiGH`Ig4Iwlf12-y4+YJvY<A)?RDij>DMvsE^TSDw@%YqI5rC1E!*YtI@uX)mSTCjz;oUM)mgx0+YnZYbElDK-{kSIuSJ7cfq3DYaU4Rq`PrDqQj(qPh23pqqo3Mp21iMV?Q5Pop!U<DV^M}eQ9dy*(Cy&KIfDGmH|KuyDt=weWy3t?qvky`3AR?w1XX&^t9AEYAmzGdxd$AwAm3U4v)I4|*zD!}>mZvZXWVKrc}!=!eg#|>^NxTEODRkE7ER*+3DPIkZ=1Gt?b;Xo7BeG(T)@`<!p9in{*K4Tf;$9dd3qWf3dX!=h-c%M|TcY-Mgn?xO;2UfcwlK_;yli!alEe6oR@J)vngx9XxM2)R0Mi(&j?6A=OF5(lI7lw@HR7wCG<2uk?OG8z}Fli6l)F@jo9fsb5tcqA%a(O|O-3>IxP=q9)LyJIy<(1;cHnHRz!o+m|uB+$(7>FLc`KDEe*h2gDvSv^_geNsUr#@^#wW_i{6#dnxIm>)u=ba3^)!c^zk*^J7*D|Ny!lu1{5P)rr^wEibd<B+CC0$|#PY)Wzk%k_JA440y(y7a~<DUYd;cLeRlK{bcL*Xd?!nywI{m9i@))&bZs)?j%0(;VGISIP-)L;1kV#pa%8YYToB?<OlT#`~W97nP!a|&f+q_u$y(L*3A5ZbsE4q)Zg$!6eFo&%?h)hrmrjv7`ZE7?RAp(zfE`-rNpeN<lw^0ij~!k!@s22*!saQpudpczovo3*t|h#>hHg_OCg+&wXlkM|mVRqTOtq2I{u>Q}2TkOiQI1e`@5Jrqgzkch$6+U*#0<)XLeu<k(KUpu0LI8~AMFvNI{C9mFFnZyI}z<g*HSto@uX&O*i<~d!<pl*y7Ub0dMCa$a1U#FCZj9{o68$DqnkxGbx36UA3;NOo3GIGP|tmjOaJC8syLI;JI4+Llq#T^}2g^$*#IBp`Dar2tuO!gUtwW{f5`6)8#C9MFxZirG_7q$jK?qGY657#xj<;$^<lAYN`TM*FjfeMhLTM?TIwB_>(BL(v*2SrDFc49yMb+F_Pc{s67L$d;dMx4{<;4tj0UB#edI!T`@MP(lriU6yCXHxqn<WSp=@)2@Fhn-1Fg_bU8Ui=hdNiT@ztrN|ZD648niCDfiKX&;UV*zr+?s}YwcD)bv_AXN$lQo#}f;6Sx7-d2L)~&7s(+X@|LoAWE(Q}+zl||246Q4jF`-j6|^1{LPM*tM#x!lFVqhvm1h}6B%zU&!=<Tp{^5`gF|bvkKv%s^KtNV-g87?VoEYXXE^=k1`b*P4-nsrgp1@3M*}&sQ{xiUr72(5d}RZL#^mcO};79){@ik2DT?vPEgaPgEts(z1ZFcZzJqsYQ>d9~9#UAm?r!1N*zEUq{TFm)GWEKOa%pttlz<>puGM@O|tH5q>Q3+5phqCi5ApN&?D<(_i@#%8;id{hgy2wec`e26p3e_oy{D)xyoMj5J`u`7Da%T)ObP`p|os1;-1{3Z?~B5B+tFA&u|Zr|$a_kbmmUOqkAR;YU8taRi9V^MiQE)KI1c5ddOI+5vC5;2avn^s1mCgpy%(X{%{^N-el#JqF$;gIgSw*pe5Uqe>H(DR^=8KP$tH3)Qur+;Z?3t6R2emEg*e#0ym_o=M@KgEZ^RO9{4KIqaWIs=T6}CKOt^K}1?n&dG}9X(7Jl<Y}lgHpmE7@|BfErkX1)4KY$8W=Y?((9sc2^z_aXIOEfcAx$c~0480jSD04VXz9QK^3U&|DXERQEk^KXa!R6OmpvKC-b@(qfK*PqQ~qmS@IHFr3E0>9_Ooa~WU)f9X{k>m)Rp)6$$^Nsr@dmIvZO~Z4eiK{Ki%;0MVRQ1VFoQ3O>%LcgDyi@PCc8-Kmwzly;uoC9>)FOxKE~klE?Z(pl@*tttH>D&%Hoeouq+_ItPK}Bz=N4p_2Bx&w+{aTOJUQqrMF4Tq;kdd{^Xz2;02ii!?+^!lxGl#|SuMlW4mgIzuZ0L8c>9K}0a~hKVz(b)A3_wzh@B{WaO6P6=Dj0TX4d0#skQd|&qTb4e(e^NP*cD`pNG{ef`Ny@Cc)E~*RvKJL2Le;4uJiF!cW{#-7c1lz|fuhF!8KvEJlMqY^z%Q~jN?k)jp{mW>7``8Y0_F>DCzLO^Bp?O}n#`q9H`yj=!@v_kulzbG8do!d%0ec0tYZd}MrR;>8K(7n<QpcwVGq&yqE>2`r3EAX0j3$8(Hndo7m<6jK0rcGzC={+5AW-gKSQ6GCER>E#4;v@y$d~wgM2+?Jng;i{y&Wk-6MmrdsmvUi?|#A@X<~P2;J+V?)Z~#s^FuP*5L7E^f#BUcQNg@8`>g__YL4!x0`y4z)IEy^MC6(X-A+_jhE9xQp>tv&5onWG(tY+_v|kD7JA61#l?vfwWt!6_q^)lw|8U9dLMh;qgnHB!NOM2Z{?rXz*+SWyg<U{#xDMQZN5%gbd^5zU?t`{IfbBlh7yF^~Hl>A4z9GgR&0r?=hLdIDx3|ao(xRjQT1@;}E}@p??||ULQuTf4YJ|j+bFzJZngNvTH4z7$p?5tZ2J3=q@rssZ_zPrmo_BNrG1gL2vdBb>OPu548cl9lrN5mdhD0bmSN~}MWHj$QJu_oYh)ta$2aTB<=zP$cS65tokb*-tgL6i~=?}kSn|y2~q5h-ml_%<6g?WYOsf4FeWa<Q0*n$AB{zQ>O<VWn9Yx8F63(zwaaS2xL52AuWu@}oR6Ox!N&>Vkx7!9XWIyfqv7tCobJ&41VfKe!~ahzTm-FA+XeEro{D3^9;{v|xsKJPN4OX#?tkt)_Veb~R&o{w+UUU5h*HOA{JJpZ+de$4lL$yI#CAU}Y6y0T<2hkqT{dAe01A9NnR6OF&r1@mvp!@!hBF_k3<O808RXiuJdLcJ-98K=|5_h%SIR^dYQ5i3cqu(Um!Bh*ShqkadlAwv!m4{IVDQbl}cQcNZvm5s-dl(^6?Me3B1>FEsAj`BJ-qy16KLUdQ&EUzt6)+$^<Pv#yLS=}TCgk_a>F~km(Ng8SR`Od{xzP9q7?t)DXDbU3MTsB$#Iz4r1?xe20l+S=vIKrWYj1Bw-5^>*2F+w7Bn^xHr&@0|Wolv$lLb(#O@?H**`?YE)7ffe&;He~7R_FFi{mu_R*Q{#3w{1(uj<=iGmp6Va#}-uo9ye8N)%B(DS?7BMhj*neG&Ua^-vlU@e0cB`XcN-zg|okgmO|Vh{?abU+RFLq-C(<UK}WA>`Zplukf1@&sIHf>U*j@Cf|n0#iVrd6{00t<V^345fH#wiLqm)3z?kb4)zuL%@RcCB;w<YlGrFyttHTq`u}gW)m0sWwm3LRf0P6mwX-UJRlp*vcB&%OwIFeOYSCn>?A;%g1GNZiN5Iohc19A(Jg6P4@b!?=3DdZu6x%|;$29_Jfrg6DasaR%|>`!Q4lRgCyFzjs$5$a=rfCGvRs+5mMTuF|D_iyi#fB39-(R)qAOCs>GwQSEcE?2DjYm{HK#r)k@6I->-f1p;+DJt3)_T(y(K&&Q9B9hhDLSV}rAW}?1UW;PbZQQK+P=XhV*)S`2SS=w`w$xBJA>%AAdEjAl*;tvooxeH4|L51=kuE$kE`NyuL>bs{h7X%@#L-qAW5EVu>vP9fWTVOAixK0_er_hDkM2^Z+t-<tsY@Hao#6y%Hek$*^T|gnZoShaHl0c}gY4fK3qbh!=b%zc?mZ;xQ{a<SGnr}FnAokl94ma!!_!t54Jz$42Un$_lvfnCN?Rvl_M}7wCr`R}H$I>g=Ok4|o%fdF`SO<!eOrf++f$Dm&ZQA8xpn#q;`3%DZdPDZoMDOmn+d9FX<L%a&yO%g2p|m<M3DlZXFgi=CACG1AZG@Ytv7th!aD84O^RY=rI0q8&>QU7Xj2-UOXEg7{1tAu$d8#W=J(3T2NUecW&u;n2<c$1S@{q)xeh(I(7x1!H<AMW5z-LxX5_j%7!K0We0=~B{39=0NqY1<oNB;?hZ%)G5W*&s$CB}->i>39%V@{1qst@Yc{iQCZ<TCdwn<#_e(LCILnEdl!(C%_<Gst`ED716DSN7TTFcN#-R3{wAU+z1OpZt4DcBUsv^Ig#f)A<MK?PpHWbz>8_S0G0&vXKjZ|KA=L`1ZbCxP_haG)wwI<aKArz|#~maVAi)A#nb!Y!_*C}l%qHrFjmPX1W}@ka5&OZNV4ngLuO`so1SK||;BICrJ>k1(l&%wjj>c0NU8%T7syg?PGXE^|vGOGP$kX(dE{YZ;D|vp5xX7;IDS2#@1a!O2y`fjXo&yA$IjA(%&?6Y13t3y~et+kF=;-aLX-=nd_lvGiMPuPZ@cfQO<ZgVd^{Iw1cQmQ_OGLamq^YMce!Mrfea8E6h5>X-;zsrndvKVGG?X+UlHPSm5mM$}KU>j#Mru5TPwBujC|p!<<49?RM3DKaj!q$ahz4q#>jf}M>FAvSRTuv@7ouCjaD72w-Q2PyZ>4f;F?*oiFbV>3D#OqC`;`z-gi&Wr(5iOwEMK7$PuASihdLqP0dkc-J@RAH{xO&4`^IM@b1xE!kpx17Dx++mNDy(tLXbbcLPXq`-Ge4bZ(JYI3N{_Hu*qe>SoU>ipIE^(EE*4F7@HVSJegSz61_eT|jMlvDg^Xw$c#qRBiWEW{!EP6)&V`UQP1&5OKb25SG025mC-)|)M56GVshWzqJ#(VEswbM<s{JIT#w(w6a3~hZn3yZ4?iGmjnJO(=<w<!uL^o<MYN)uRBp4U@Zk03I<d~772s>-u})Sy2}#P`h|!aI-6OGez{Cz_-ut`oL(rKbE(0oO?;az*)c?D*ZyPHMpKzqbfH=~D5#a=rlGoz+cMi)n|8lL_gWx`dt9$Vmd3no`Artv>zQT+<kiB!^5d{7ojJboZ8su5Yqkjxs3;2zta1+Ix#QeGJ)VO_MtY;`X-Kbx&lEwfX`y7}@!Ul^b%|g{*(;q%Es$!n>$?1X_jp%_*iMajzhyK?m9_Co`WzRP;WhCT#Cj+PWX{Q4wpV95yW6wtm6KyVk3&!2LZvEH(Qz)ji!_Gv_xE*%(piY2-BwctMC~k=DnZlY{=xZzAN_a2D$k3cmb8ZvxdP#YP<5!HFpYm^7dVsf}*Xm14??`cRQY*M}Uw>dx~tBLz6Mpic(8F7kscxg%nQKZD*{ebnsKvF*3;*7P?0_@OZIIN2-ZaW{X@r9Wj9+A}VO-IX~Yh~l(%JrzlQxJT_-(4Bx5p}zAwuc>gm9?&n2O}68=N%I~<A?Dwl;eIkrDnYz%&bs^{v$;p+8D6Z#8qUHkHN#$F>LXU5{ZgFawPMmS?_rUc#`v*rNsi7jiZ&z{#MyCgos`!_$Ogk8?|(Rg^$&6cn?GiU_}nx0VC%JpBYUfFpP<LW<-vLaJK&mLeYf^xeQxYhh1gRQKZ>aQt+AT^WTMWev$H%~upXuM#f1|{*To4LbjMbQ*Z<;i9{crBc2xH%Sw2-#d`@23ICq{0^7thfhX!~r5=a9s;{9xP{|Y{ZK|u*VvQUU$Z&y(o&I>cllGbio)j24_?ot)>N<Ofv>r1UibE!oNcZp_n=Z;vHXpHz}?SCWg&{qTRV*!*>qs)H)trH08np~C`v<l~OjMiP#n04P=1bp8_`t$SkjpV(#^b_>2e|#JyZJmGCbSV%T=77%mUI-N!oMt>;i0nTA(TfLOG$dAhU_St2K5vm(-Nm}2T>j29?*+_0RT%j4UA7Z0wL#{c`N_{pz|6*gEOI({Iwm*#InyQz6EZ_i$QeY~VGdIG#a-q}kb;H&6gEmZkQ_^Y@JQv;OAR+cc3gztl5&)ufyj~1I$a1vzUO!34dq|rjL;>k$anfl-gX?OhyF~JQ(0UC216Ug%N4S3=+&Uzu|G2~@0*<M0?ubyI(~F=pS!PGsSy4uPJVDDW{dEj7z|+AuX{d>p2=d;$a#rRT3Z&j(V$T{v}1b8RdXN!d+nL2@AW2Luqh^?NDV8TlV90r5mOFjlaZkr0^U(zwi-k5ggF^rlrK1s<ZS@aF`q2;A)p~nx*<6G=(qAGmHKQza%bP!)-WSHJGF9&y4NdPKHZCs?7>nQvu0WrJV)cqH)aVq0G#0+&rehY{&h+|{II+nrTOQM#o>x>v44Rk{sYM2?*mAC;&oOu9EptXvj-M$o6RO{+rX-?SnTztq0^RgkE$$ErbnYLhE#=W@6}HqE^QB^5qZCfaUcWe5(qvTRUpx<W6Cqtp{stcv(Rv=DoQW67xQ5B!)Uk$pfC(n&K_?K<P{^AxIRSs|H>S>+o4n$0Ex5rpeT1{(vjAf^y%ZeKB%GkP1Ml&#lFJ+;j$GM;3ij6d68Ba9wwezO3CT9sa#eK=C8sBSMP)>Sobz}nxsJN&(jW-^q=D~3Z@ZeSO9bsm_x&)$WnET^>X|IR1b3#A%8Q${Y!>IiZaH_*64ls9f|Lo@VQ9FiQIA>?{4;VNy~cz6^;d@exQ`A((>4o+c5`4Wtf&MC?Wd^nZ|Zr%i}3*CyUD^ggpHTmYUGrss@5inB6&hRTP(cf6!TL*?7#d1Z?co)|u7?vVU?#nL&c<p1$r9!4lxc%!SC0Q5t4mk2LS0%`Dl8b^D=<i|a5$*I%PwKWCxW_z7D307!C=`SFXX>Jyf!qQR8HqRm!r={d7J`|WDLh7@#$I9HFIawP#K0fKF(U$F)v@w>L$oI->y%29KU?7^&aqErK|W47E{8KJI#!qd}_pi;c^>E%=D$LAn(UcF>W(!m}-Z*%_&X#tVBY5Ld!+6s77JMKCpCbZPrI9tbRwA4hFo!ND_@0UPu6fTolZftt!ZjOCn{Z#q3#^71fkW=A<MfHp+L~vqtWawMV8WIMYim}LAIBF`!wuG$lcHF%;{Fpj7NTxFS5o6Mtmt{!{Nb5z^qm#k2ON^;+{#Pm>Q`PG=Q`tUeDg<husZp>K7%c`)7kb`|wjt%0r5J{(CC>EDQ#n=Tf5-LNgvsy}CTHsR$`Hr=<?ChQcDahur?hGb&)t3FQLShpM>XNK&`dxc#jRDkys6Ln@k?=(`*Eh1+@+2@8Y{$f=Y*0WUHVL~K|ZfiRU}da5)zuFNcX&abi3i&<5<R~6w4q*h(MtVm@t-eU)F7@Owh21J4T)R^JZRy`qH#_HiO~X;vQ8Vw=T;tVA2qI{Zr#3sS~ht#O!sXs_8|_k}s?{BC^>DECix{c@4I$UA|F(F}La95xn1`+Ix)#JN{U?BrplO9p)gH23LW?(|ZM!fUaisAazNB4n=^Z#htR6WN0>$@m21Eg7Zfk#Rhy@x+>B&Z}7|?WzBuK7YR<Z%=BX|7v7`Pm4%n;5#TV#3<&jdbC4Rz^>Vw+Fas)?Ql-H|`d5_A>gg22AJo@hJRr7D-6~dc6lkF%jM3(_?XhI9<wM3I1FXi}RmCd<le`W6-wfq;F?0FGSEP|3vH?SH#o6((A=9soDZ0NU&5mKH<arGQA8Bk@Sd)sNDcMJHaqwPK=3{XTbZq$LR#-}3;9nT%*s>^A{9yMA=XOYfzOAkL!L8416Cic%6E*@Po*mlwq7ZX<F@Dq`mj9P~@$iDr@<K7k@-y>pySuZ~d=cl}_T1RNB3+#Do!PX{Abv8E+tH74iSkmFy>{V_Q9aY{-_Eohv>oFZbvx^@Z3vXx-?|p=c$>k?+v)DkPq%AXGKxsR>@g!&u?JA<kG9j;ME+*mMl7GVSegaccZb;Rz;eZQO8q2QAYD<Kf+xfIBU$YzJJ;+us#TY{-vl8FvXC+lJj_R0H+;Z_(s6RXOLdwnQHs0RteZY-0O4ZRF-XYtnOJsDc54F1xqg6?d`TFjO+In8hV?${46BhMYdqW;7c~drBPT<{K=^A&!SD*9%vgL~HNWHYS9k>!(3rWrifooU+HA*s8$G}66n0hh7uYt7$W63W9#wb^#KRZ|jgu8>3Iu6|Vp%O8q$yHd;4ox1cM%`1{<!+Cohq_Ln&P({$b}xOK)9?$W;Vmn!bFl1sS6HXy1LGW7F%dyFjo(*vq9{u3QAED>7ylH@tw9t%|Fn9UJI=s&rxTwZA<L`oKliP8D*PaoBpyxxc%xGqO&0mDg%-}7IJrjhfF`Tj&z}}KY+6@q4D0&{RjhjCp6n#dj0qI`P{X1m!{H>rk21QTAWF#xI88fqte!L&?bukWFtsjUx+x>W*U@x@_|?NKam%P33X7t{}U${dCiTC1?&NqeV!>7jg|H`OcYU8A31Xr?dapOk+%W<T`H7#>xv&`MW5@nX`k+V#O4(vWJOBFQZq@y$fh3Bvr>>eS*`#iA?lz@yt|JGY;H(lM7gAd_KC9~Pp<_vBGL2Lz133B6b3?e9T-7BZSsCf;qNO7jrfbltKwPAHS#kI;!%%?<v|{oHYO|bgZeYiqLE^%;S0@{ekmyok@)l)%6<o)V)&*FD3km1N;IpMIF(w8KhcA<=s6jo2EXMu{Dj2rD+T)7A#G#tGGR?bDfH&0>+dU(@I2cIRPA>EvT#yY$RYnpTK4ysM)W=nYg!qhX(<+1#T}__nPKg#M_A^FTHmR*2O0%sw$jH~qP!_578RLeyCx>jn$CtP={-F8w5?kAB=Di5(KMT)n50S8V5&^6c;Ql>2$0iB(e%j<8iYYSsDr;(PX>DI`_~-MoKBA0NIxkU3SDF*cW+@O8!CykX78G<<R|DLJ6OM^@BHe2osjJh&e&%1@HzM_iG6CAdOdYJ&3qB@j*S8F3@iXpt$iJqR0J&=CbBm{l77<eL3K3sMoCj$KJs2F{%Y*77*X@Y+DJ4uR<k%cy<Z6BPp{eL>?cw8dcj<&MESkNpc}T80ci2w<S~Cs18LQTFRU`o_O-mQav;mTln+3vyv)W23RLma)Sfs@bYz+V@6Lh_JXZvoF`+j_&}@dd4L|@3V+M_uGC-kW)m{ybf4?)sG+O=Qbw+zkZO~Z}rRDB36FXhY%WE^^Zl_jcclXZ7?@mJ9T_i5J!fT<&s8Iuw16%{r#gI$77S6T9rZ+I;JyB^TdUU}$+fVu8+ZmzzhSPieNMn>%zSkhRFk%SfTOMh2%V%Xp2)jGCRz*d{J*g~E@`P>)(X}Fd&LU9<*{%@%82hy<sV=D+XBF|O$fIrP-p-Dbi2OGtu+B|+UDf+Yy|wj?90HaUW0xePT?|g(q|%n|JaLLMZO9f`#`Q(5AAFzS2P%%8AB6s<Ls#7$oGw0S)u$byl}|pj54w)D5x;wPnza|~?;%x9RQNgOOxNI>j<Rk`-%%f=db-r`5>Ag6j5sokObU&?F*Fv=Swa>|<vj$|#@cM8dAUd~!)1i7`CFvp-E0^v`6HA`ZES8_STd1FI^jPjafHx|JUt>`<QpoSU;C?LjiJlgax$cp+Lthdbly~w3}5qG?#W^5P=)4_b2Go_iI)wgq$p)<8LtYjQL3JL(O4WDrEwxEGLHuzF&iD~tgA168|qR%$m|d}bk~cXbrCfe)H77jEj*3S{c;GbTUz~g!OeO|r|NX7Yx~Xe4YFabt;)QktA4xCxBC(Xl5JFf-Oj&Ip%8@DQlCGi&lkNbebdJ2lScR2a{7z1z6vd*_TMd??_a5uU!$yYQuyqHP*&)n3A&u{?N_gpV#)}oKWIPF`CQ66*%-Z6hjGeBB}5VlOV*OI>k>hYHKBX2MDh$7i7R{WnhK(Op<cJQbdg9X+z$qczAlTJw3N}p?tJq~NRZHd^qP4-NWBgY>OoD)n7T5TWl@l&yA=dS<0x!cXk$aV8_{RHjQag7L<JKG0;Y}BHOfjotuMj}yW?ISjGwgLydIap1l_VApzcQm9-uG)P4ivo3d0qfJGSK=EgPMqRjCWY|J<T_TAE%p!_+EX9Tv@EVPI+n@FY<#VRvMG;gpvr>##a7EYJ0LJW}*{<b>116y5)|XTQ~`_?PFB(#PxR#P{!4{eqSTjrb3;v@#mhl-I0r#+$hs4xldgW*T@QOd7DDC`c9)A&KU(ZUzbsY`Pj4R>1%TuI3SKxb*V-=iA!#fxlig&e~ZtJ*F1&vozDe!I0sQkZ74*E#tcZ!4k;=dUC)dahznLz-ZS=E)*bi6oQZh$oQU`B&8tmp1+3#5YD2ppq+{UivR?gV3y%JVi;){wlrfMsl%?}K$7<50>Am!bZPH0*voLSj0;vr6<Z9?KDZ8qFTVIaJUC^g*TtmQ(b}7+MBu^qKcRHfxnC_t2#=e&8kx-9B#iB1aBdb!%$p61Co0sG@F#R4M7Wa#`bhfAl3@bm9Eu(cFGHw-L-TFW4t+7ApIx~$1B(TfcC~h0X1ACvQ2g8sch<R`jLvpLoQxxjMfK4W9WlfS-O*d~y`4}t^~7K;T#d$%kiZq)2{}%u(&=cZ;6VeA8=|0K{*QZ_8Gb;anE`=17oSfjtI(ecpIsB3PFA5@&!#CC7U;8S&*g$Vl+ShDEqp)}SIU4~24_0&|5nL|8+&zq_`PYLd{OfC>8PMpT`rf|lJ<^}enAlY3Q~qw_zHtPu&lIec`gyg>QEOzJXCe952mWDPo~0D*af;o57aw<xE5E%7wEx)->qg?Z7!_PU!lFiyq}JL@jsVi=py)3|CJBsem)gE(LLKpK`@jAifFc2EFMhd=?4&|t_vVk^&GNsc_<L2Ka}=RZUp*Z9(X{~4xmq8(8a=FHx6{)yfyTEEO0!YOK~9ftcy+g?aj8YimeNawhA{0r>q(aMK|@-A$Yaxf=UBj4=83XB;!C~b{91k?D2Tm^Jo-ZzNo19>!PmfEVph4cHMU@j>ge6DeHVQ#fdr--j4ekV!@rrLT$Mmi**c|rcn`lSf`p?ma)^3nDhRdX6(W?AF5+@<X0Wax>%z^dRI3;jVGbgAQAVHK&ntZcwlWjc(5T|5|o7Nfk!x<zgv(nbKQ-kK|ugA6@-!;S8}IUV+}$(uJ+E*9jmXq%s_oeAP~jX6d;O?bg3}L8oL_XxT>o$OCZ6uI4%-=NLR&_wP9^otVz)l5e3E!p@NL6z72^Ei{tuSn2uKFIt-dHK|+G6B;0M=xVl#db}_^PeVhg26Rw0z)s~cPP&iAC6j~XbS}9-EczkKFe9=~&cRdVhimO4N=BPLn7E{+%oY0eSf`bc^a8OBb@EluQ94!uYv88TasEmKVzY`p^goBpgKzhrmEX~x+RNjnv@~zI??nf^!ce1(xa4;AK70bomN!Rjg?Kq`Kr+oJfv$!9TD~pAL#aq*|k#57_oYOkmeENGM9sA{7HZB**-(^BxGX8{j^SS!sg)Tf`OZV<{`0@*UWda<R>drc2&nD>uOgv?9DlpR2>@eEphtagHBcH;f;n#N=bqJl?p3}+sCU(Ac(N;+5%PMDu5UX&2HTFw??p^eV#cxP2meb38tQ{B4gB7Vayp?i#>#5{krKNUq`yz*&!GwR2S`y;>39}KQQm^1dOiBOW!3>+w*O~3<W0DFE7_V2SUpV){B-@63S8II#&_@5)adukkIjN>%^5FlB(*1hXU!~ClB6gm%S@fWFS)aatXeIav`#s%p?twl2x&HpA-_GjdHlu^YS!-!HC&foSLgz||-rmywqZrsnxlvzzDmR-3v$~6(X&&NN=`g;bQ#?BL>R^Q%O$CMqLQV%Cf`jhDI=yW@QI^Wp8crm#fl~S?5z0469zu^1(kLf<`wl;+#M%bQq)KGNL{4CoP*UO~KKk$}<v}()L?Cq3&V#y^O<yoU0^bk+=ya$%QK2vczNmZebrLhX$M7L}T*`xb(69&s@KL!LMqwC+-3tgxMTZ0q<8(5P_$7lp7wv|wN5y3tnRHc5G37wP<7!OKRWuqEmJg@7cR{jPcnf_s%6sal)BEvwP-4Uc45au{bpo_MX#&f^Xh>)Q1!QO@9JqjlF_9Wf3ozglAp-??AVH>Sl0xyNwR1)p?UYXIv@gzRWqi-=lW!f3_Ig0rV4U<}wf=A4gkL?rte8;xq?Xnwzy3qb=Az-O4^C?*bXean1&oFQ0YZer1y0{vDJzuKMrr+HmDbkyT)uy@+BoZTYkQ&qr_VZR%}65cC@5+niZA)S8m`%b^l0_wQ&z>sdRMO}-#&MzPtpRS*Y<~I?*>f$@s_K*-~isa<67L@m-Q$sLPZ#+HU|QbG)VU&LW7233+B&tKNYp`sXh`C{2<M0cL0hMaU1AB1Uf(g3Q#FuR|)48onQWplm-9di<j_48O<skhB^dh?1#R^>o88bFuc&7(4D4Y%~(<IFh0j&rpCLLyvchFk3M}8+5W=_w6k*jwzg9Hk^i5#t?zaGbn72WuGQoGNTf(=CH+%kYlThy!3OwdNBFb8S077ht)w>8=NJ!Eq>Kj2Q|RQH6x3j}7prU5<fDUxly<C>ewF=Bd67q3!bwBVh=J9QE{?<DIE=$wOb61Zf8;#}<KXi-ya@g8N27F>u|_h&m+*QP7dzU>;aDv4`8)M0=k2uRMVRnUC@249z1Q-W%hOmLO8c;@WVc<v%4n%K$A0m8`_&K)`}5PVZD(sCUDCF&ux=5X!o^YjC1;LEdr!OIaK2(GF$pb}@IvReR%7As$3SoJM}JahtH%lqXEK?L6rrGNwIj5erag<tP+6D3ofF});MQ1P3yfkHy}q2wxk&R{Qa2GzOtA(>%4FunITyP~>0g9lHRBpDM^EC5JmnoD^fKuUvq8d<`eX%53dX-#<lu35=ldcHDjX4l8{**D`1+$ukCxNkhld6c5RpkoJWwF%2Mr=BpnySSf;r)%GTJ#Il`j<GqY*wC<Jajn6r$6*gmczNp{<ficUx)yv_Ib+G?;(_7-xKQQh(^yAC&bios~YXZ(Yth-_{xZD}>d;`BT1!vqEX%(-$p_5`MM+u~KQDq}4{RPT`FIs-=-y`Wq%;jd4GCV!LR`LHs)i-l$CEUTMp08FOyNM8#!S<1!b$tJ!o@8cfg;4h;`cL?a8zTFY@i9)yF)vwR>nKO0~}l#zD5?`9V6vB=mWl#b0&JOj^aQx`TAueXYWL*h`@>qkKgu8VZ|b29Z7u=4H|3yTg>=ue-la5_2tZFKG)p;;R!5eLeW6tyTtvAht9s_sRGrMv57f(DU@2mPRe2<_k@a>2YkZ_C^9HoO;De|u=dFd02f9@j-bX$u;LsI2?)<*1N8uDkRhvGw=S#5G1cQQ?pQ?ne}|eWQCTaJzydtrNa<)=o*^tebNT0Ev3Q7MagUN-wY0sXs1;k@kyK1C!F&?e9%0AO*TFWNN}1F8z{t$rU6rxa-SP`$dsVCvSRIM)?uKPZv=G8VpPtu2J$9%J@2B70p?HLKxwU(gP;&(?rUT{gyuM={?C|{bgAe;Vh%rh-IoX48w_-Cayjb?b#q5UD@^ULztRy>~rs43iR=S?xon{PC!9K1O*cnj|+i<h)`oNmHWY%*P0{ghCZ4-HjF7S7>dD-5J~JJj|*#zk<mRGNE$#iu)s-}Kkezs^~bYO4c&YA%~PZaZ69$mTx?<D`|&Wkurf(^I)kP|9?gN+&>Y}hnD7Cxg{U-Gxh)z2005u`vp@hG91=+c@@O~~NuoH<lpi$W3DSzt1k^|+mWXf)Vi{=+Gln<<13(}c4FUiVdO|a0qgE6S8pG<`4w}xIGQz2S&n{UG<^=MX3rV4da8wy3lAe_eLTG4c!Pxi^YtfPH0?WHWFh2C;E?~*-dMXk<2dsU$SWbjJDuOewa{&~jXRPf9+CyBMJCl<RPd<jxJ^Ci^W|z{c-M!m@SjktsT^Ifo@b?(wa1Tv+;dC-T`2anIh|(Y61vN#8kmt$?HP7r_e2M%3A<z=6=!i89?en8kdD(+-2!IMqsgOaL^3$Lpf&LC(A^$m5B74`^K$RRsy>KW%TJvrb%8S23!PySE;@k-N{s;q<;=6OH2A-n}6!+ryBjsUT24y?@Eta}>Bf7G&-$V#sL``~*pUJ}3bop88HT5(w_dXw?d(uor_DnD|nVUp1DG$Jrm7*#M-OWImOQykOo0BQ1Bylw!Qn6@^1X8k)$l;gg!nQ;i48f!Lm8#0J<}YxUw<l>W)~=Kh%2ps&K>0`lGNeT-5+gknjkaP4u>M=PIhKPO6yTGO#~lIt4ta+(&YT=F9AvhM)lh1C3FO?!APo%Uow*j@Y&v`+CJr_xFL+-UWz2ZNTqW@~a^$fSXt@P(^KsWr){(jOx)vUnIPSrK+8m+6RgscHQrOv}r9io{4~L}g`#`jBI>Dd7T>pj^0wF9qqo1|p0sx)7{Xa@VtW|+TbEbH&sDyLLl0HRoAHqPS?#$fwyvG}Siqgc)PkqM}Ozxw(cCHF_MCv9&Ozz!}okqfK7RzbhM4_wdjdmGw8X+_H+N^FBZu)eR=;oNMXAT`YtWE!E<z1WzecL{l)mx6$)B)290pf3)*yst8`~Q6Ox+z8bGIN}Wh<yHCg8~r}?;|CxRGGvqZ7q%C7PSWr{$4#qRLP~+XGp{ioxOiYBB|GhR*TanA33c?C{l)dxOS2}xtu5%^>1%_jI+*W>B$+x8tEzkb0U9h{oi>uyqc0DOXA{EOded4Zy;eOoy3sp9-{~HszKoH<3-RWyk8c&XX+{n7?4|Bqmw9f38kI}tY?^$yR?<dX9olW7w|=VD-)#=(Ec@3wNAu?IXiLtTSN{+#mBEQGN`UG)kG~d56_TFgbFI7m%eMu@(p5251#HrBO%CBOlM!L)(u4C9dBs~d_e<d#5?Y#wDiaE8^8Ol8A>|ANfbP*2Y197S!iZe2%`p;vU=JK%Z|G}i(dD7%M1z6$eoLbz}vxl$v~K%qdcSfg%C2k+izZ!<&Y@M(L1n}0&0~?$b2M+_~FUu|4411z@VaqIS6xdiygI1z5LS^dKH2_w=TFGlA@5w=!Opj*@G6)qGy7|a3TM6J1hf{J*Udoaf$);X-toO{4*3$OP?NX8yM%iTu6$9{YA!Q{zuHW?Nt~Fuq^<6yG^wWau)Qak#R~9VIC6r;DI<&x=o3k0iR~SJ6lmn9?Z-xQwS?5ZU=UY(F(2m?&E~XC`iS%9QbZSgD1K5#}EUB{t-u0^an5vsEjjQQ5U#3Vxn6w)=yz+S`my_rl_7}^^pi~hQpfaxUA@#=k8e>QBOo7b@kJZbI<j~He3WezVAG)E2|s^Ogz4qmN)#C)oAw&#NdC;6aH~43I6Dv3Jn^0-IyYWh6-KfgG#wIb5v&ZH<C$}A!QiOoS_PLPysv;Ed#i9Ru7mKqHz;{_S7WF^;Ly(kMZZdob3Zi3EzEf`dW5XV{Z`r%SG;Bb`uIx4vqg=wTSaGN(D4h4q-XwHG?m+AZGAH-~!Z#hB}Hfv@#xvH;OkYwFk}=!N}Q3U;`alIkIe1TBGR-E_w`%8cX%LGHbE3%wuiph)dF6@QRneKAl0+W*J8HRYkHBEh2ygQc_m~J3hL{RLEU0{5}Lm89vB*oBslopf9TZ{$=R(Iuz@$js^GiesS-P%@_c25YaNiz(_ic#Ab+)-DQlp&0NVLzQEg$4QdQ^FB#rwz!^UyoRl_99DOd-^|>z84c_-R?p902Z96{(V1XfUL-`jeY{KtCeLx^?U<xhr^WJl<7{c;%Nsd_;A*jISr6RrEe-ZFUe2QIQ7KZx8STYU)8pA_!)*-}9-~2<Xr~}!w54wZ&B<S+jYNyvtFh!$832qj4;MPboMmpr&D4fFS_Xg+-SxY*zx>&I`UA~-z*VO^-KH(_wOHRNwt-&E=1RpbkZnbG-0lAMj&A(2Opf{Z!16#bwab%vUCCSfQ^869*JYzMhm9IaVXnT=DX@Jf2oQclxVC}^4CB%Gu#aND)#Qvfz#QD>pK_1b4EXD1#Jfl0Bp2Q<Oq;U@=TLrD<l)B^&^Ol2R$Mu>AS1IAC-3LP4((XjA@lbJiDH45Ldmm=KuzQTvS-L0qGQ48w0Zv;;(W>yWFrtXDpC7dP?nq8YTCVg12Z?(ef|QP!ca(EeDkj(Tz9?RhvvG7+3S1PgJ#BE0gX3GpXQ95b<5}b=LY~nt+=Hr7)KVo0&{x=(Z$kP^bx=qH+<=Q{LaVsx(`xD{pj<`s!V~GY%8d^Sp5g15cFAD@)|fQ6SO#RD*#%GOhJy_xpU6ayHaO67gCA-tT8|^S2Y3=7>lj>mx`=C6+>XC49vP9Nb;!^rKtoMOhTh==2K19AMuX*PXg?iw$-4?80u^<rRC3k&W}JOH5iMVOO|P1(OU-s%uiqs%2&x?@*_6kOl?JUcIWa%JBY!xt#Ws%<Bk<T5{6R@SapjQrf1W41T&_^^45JYSBc=DM1;|-9QJu=$QSd8i<w0F0M#O9ahTy>D9Xz~cVdbO&E$9Bq0W<x{n_MRoZSciwdm%0;T=Nj*!?hI4SCN0x=q#BWy+l8Qx+zOOS*&eoXZaN^Oc(Wxl<nu5t~_&dG%wV~gd?_exxjw-Ds)A{TJ9KOzs1*BARI@TaPgleKj3{D^9>lJ_wPlg`1txToa)@lX6=hK`Fm_PpjTkB$bux6;ZQi1qxpd1#VCPC3xRDS0qTz<?Wd%$jx8RAnS%MoS!_8&KMRVGBOf~ENIDEpmVYn-z)__eX(%~xU|hZGfyX=~a7j1@dawT=XgZjB84=-IB<o%hb1vT-<!(*znV6`IFj^I)j(ey2I*gc*4kBaUoW7<5m!%YPh0W?sno0(m2@nsDH+?^qORu_{^Ll5{fpWH1{p3{r9m;vg!yFGr1}b(0gocyv?4zrL1-BCJFG0aCi_>gnFkuCgIK+oq(><zf?D@n|wm~H|>m1|(q||uN7sATKQ=t~mrnMoi9muO0R1pegF<HL(asGUdU4M?42?dd^GNxmreA(uP;1&UAyMKz37iCpnm2T2OcWAFb{2W1yV;yLjF?{qF4RLhQ*Th(6E-B)_*>c1|EPd=VT3bHu%pri4&n(Z7@<p4h|GmM4M+_7?$ylFUb?6jmXS_>%+c<d52)R#aF&Vq|dm$u!`_<ZLb%7elDxoOcYmQjVW;bx9s$}xw(jk4{^v5#2u^gWNI2^K?F0vs~y04dZDQ#Fdhi<0vaAWB$cJ$%xS<s{^s~uLGxLcRFuO&3xBTi_uvY(SA;Pkp!6^R0B27}!lE*YEJ3M?giwd>}|ePEfk8+QMfBYD@$!Hr=A<8}+QRu*HQzvCaLFJRR+YUk)C&7Tz~?cjAHK5bj?CdFY^efmjQ`U5(DBDjOZAqau3Xf3m5hjl3Q3PNPyng?$H0dZQY-KP`P0Aarbf)TQ$*5Ex&@%h;3qrxLaJ}H%+rI<Ld88os8p%(OAYh?+Z22wESRRv-vp01Jb1fWRjt*a@Zlk5wHMyf~1l-+7p(?MNuL*;OXs(*0L$Jbh~Y2lW8$sVgDv^90&TU$7U{ug6e`BbHs-(ox(Ii2XW-yJ5h42*sgG1ZWnwY_HlIp)H3G794r!`sdYwv6;P4GRS_ZH6rc&r*B>;yI)C^I(68FsO4t@C8BuR215;WayBFH!_F5J?uhPdjJS$tS0{;<>t083+1Du%U|W&>zc6<P@qAzEEGsydo+WzuxY&f=>G8zk!piU>nv?uNpu3N(=W<ulNyrQtJ5~hu(Mw}`%<1~{9m^UUs40Jz_RwL8)4ZLG}$w?4#ydkpn=G0WoR*5iuq3N$1Z&J&twqNCKMjA_moCHznm;uZUJr&9c_s%@_*tf-qZj-j{(LPYLt~8ecwiBvSOnz)-bHa-|WG%sOHJ$ok1NyaEPEhyP~ME!Q5`BIzhXz6Z3GpoOeASDk$NL9oA^|lk3lag|K0kyPaSBt>2kx90<&{<qdLk1;A^|r^Nl-Swxu~$n^S7;%YrBO$#)v%VIqocZ=yfkEvM`h!oBAvF*X1G6E9HOq2Y;rb@vyc<4tMhlYFN&>h*D)`jhCbr~GvLz-sRdY^81qaVcKItSGkwvG7)GaLIasMser!y7;gnyTTi?EhE`H*wS-+GY5dM|X|aM21lW*?LaVa)dW<K!aT~&9sVF_n}K)BYYF4uEqyy@Z6);(~#(8J<1xX-GXOncY|k8EgOLk?(m^mAW3S4AUq5wF^$+y420q|dudpYNtj5o6vzt_wmJ!yc<O>&p(D=v)a-(|(WNRdm|cht7D%7{{gIhk+qt6k9Ib&RbpL9ey!)%unbtEeVC@qJ&!WndS+R)!tG|jHDi<=r(t}F^sNI;no6XI(4rWY1lYcPE3Mr_#;hgOP0}#O>wV7oo5rh(mpEb`F(ZSJX$~xi|kn-1Bv5EHZ(fxnY<^B5EkXAO2U2cCW(5xvcfB4C;r;My;di(f}aoM7n6)ZEQ1F}wZ2zGS^B;SG~w15n1ilLmiBNB0e;XIzPiSY1tT#Sw$S47FW-GP2_UWWGN=R}D!dE8AuHHUW?z&yKcH7|bW=tG^b4#&^+`%w_BAU2ByMOlYauUoYct3r?%Fe9{dz=NWCobaH&wu0G)-@Nm;@={-z%=<>uwCNrvl{MtGqVNs^mmADH;fiu?mQAX{pZTDw#nIzQ2mbmxJSQia8!Iu32&TYL-VKt`Cc!PSDx=Re5#X{siy^}@%GfoZBVxj+jxpVFCgX|iycY%44+$kjuVJUr6TS{6exzw>w{SHR)fl;Bpi$p*yi1c$h!f5XYN0xWA!MRYe>vv3oYVZe5=Y2xSY6y37J_CGiCD$HkHUrv9+%qBH6qfMzL$B@o728wQfM2qnfudbi5AsHCEYSk$b1RwjRwTOwwb9=9}Y*89tqT+WSA%4i0swkMDHB}P%ow@nx#qW8@{CqAneG3u0sl=vI1depuQ-j&#IIRS+|gir(i)eP~VymIr>>m)6&wNo`;*{+nBG@KQ-9!zp$QpL8rfQye+!8Gw4z%I;>o%zD-{&glDD@r7LuczsbdFU!SVTBN=iyCu;lYIZ<g(1?akYdl#hwmIu5~d~C_02hR6H2#FTK`%2c;(tVI#loP5uK6a?15LsUDAH*^cxFFQ3m2jfTU6dk>7!cKKBV;q0xQSz#$AgCY0mCHVk#8z85$Jl$U~dz;{mNF!EIbWf#Xbu^SJtf@kJ{tw#Q6*T3=}Peg$-!Uaj4Q^&)o#m9wSCCyd)G`H%g@`=ACY;Z4-xNK$SUp%s$mFEMnDn>{i>Yc4o2r2|E28i^1a*oQxs-s66qR0XJg=+os06-Nzxs-S5CX1xoXd!D~j<*5PwdLBd~HMcutc$)<*C7mEwZIdpslv<eE3yxO&3r%gxBfrtwLH)X5vaVB$Wo7H=P>4HWwae(i7`mW9lgODLHfQI5Hs*TZ6^z(cv1#NxBMNe$|L!W?xAkr|e7iP3Sx_$y?*Yub@S}$8Rf*2ihYg_76x0+28d}2{YnnuZB_jGWYIN;-+xq`wvi1Ct%eO8xEXCsm&DDk_^2vM&+oh8Li0O((O+TQ=LHkooct<m|}mlTeYSxT*#2_BQ+8v?8Art9Fi92<+?I+k7xkrzb8C_sqC0FAj}`-m;%1pDY^wKbZn(iVc#)q~Nq(RMeo@eur?lysbQ&x4fjfcXR}8`OG6m8uWNN4&Nv=OjzcMyks*cavb-XPw0TW^9?mk1rUize9>V!ft;Oc|D?w80#7O_oAVuveK_!Qv))uJ&nBQ#p#6?M65~#FwLI~<q@o`t%x|7k+8XCA)zdFD3pK#k#0rPL#HmxStI<IG&RZy=Ix+u8zIk%z{n&>v0bFG0y4p)5rFwcQn1j=r;&NWO0#w+D2~RS-qZ{fQI}aIGhnwv?t*Vs9?BVam!pWIoV#g*5=h(=q2kZ05LM97>$<rv1Mw8~yxh}-XtP{4<E*Aed+A4UHzM+O7$mb2rU}KLnoz=;P)xBHOf&-YHy}jZf?k~73m~ZJIGIMngw`z}PH)=3R_PQ-+97$N->eE5Vpt4L<DImcYmpkl-oDBgd*V7Aj~4Sqx^%LdM0-DfGM>om1_pQ2ggY}8lMkgW=2i2?{9qy%RRo8f4TUZ{J%}jQID9e$WzT#Ln<Se%M^uAv4p1;+l*N>}e+}G(NK`;y5&x$Ppx6R^vK4UY@m<}pE=q>^@uD@6yzC+FJwRHGbK}%hu2c}dTC64FyZ=@WA3$Sg*OJs+$dq=X^*67x$&~Agi1sMw!+oH`EiNr#h_Iz`GusR?fw$<(U~^1ZogDV+KQWPu7;=6RI=Ww3a<1t|>L&L6a*ZFUOI2b@<>fJ!7H(nd48B<8i$Kf5f-f*SMkDS4y?m!5+q$4v{F)BRM#v)wPH1z9+N6nKE(u%#qPcPOFp_<P);$AdcRgLpgl;9b*;u;e&Qlbi7QNYhWG2BQYEQhRp4mj*?QzYjFn9yU@VcSW6mtRi1E8cLv^kPMDeBYso-@ScFXH+3)MIe3vBa}vWz5g?vo@BpOrIVh__vh*Ojzz@QO19SjnS8~7^Qz?%>84<ws)$(N@LmKzfdcSet|D-6A_Lr^0iT^%x#t8@c0uDhJAk;7)s$r2{{ovY?0ueDR{52#P`GHab+JC8ttPBwxmq26~m>zeOs;yPkC$i#_0K@HWM9datwVfu7g-X^eAUo_}o0cM)@p2l7aadgV=y+p)yR1cS!#}e@p8f79p+ZeIQXj=cBv31{4R{Ct~Rjj2D1;fU7j>Y0h=uvn#zQ)sDH$$>5YLCH78PRI(;v=AE(tZ)*n@Y31FkwyibLZhQbl=rRkj9A%=vf0h(XO%&RY+Wi@S4Yjqyg)3#0Qp(!z#NeYpBnB6im-mu3yCl(aIjeM;hGTvtq$G)7Bz%rPf+wbOvV+@osz*JqN6BgO_Sxk2PL`r%em+*X(y51fp2=e1GzSf?io0qb8DC;3L$IlJ64<$~RYFNTpeZZ*<`3V9*7`Ji07fv8N0{LE3F{?0@-5RI0b5g+z-cA{HV*SChWHp!Zm-2(9tPdi0|e@}p{Uq&I!t(!5B=Og3S-@D1pW^iJQD?X5%E&XIIXA%Rtvdu+&|(C#+Ay5LTTBL!c|Mii9UO>-M;QfWkoT_Z6N)u%mY#-B<3F#k6pXLyR}=T|1|bi_w#Si7->HI20GD8(;q;18D|rcxv&k6(s)L9aQhaSWOa;7ArFcIGNP?v+9QBo_1yAZwNat6t^*|^kn33$Jn&?Otc51Qo<Z4EK^XJXw&;ujYS8KX)Bc%`(Wb`_><kpnf)M`*!9M+YFKjF+=jyehdHnMamy3@_^6NC~qe<!HTxTB<lar`5-`SB(0RvSdwmfaHzH@4Nh;~7lJJU3;F*M<Wd?W6tslEYlyRg|h>e>HII)>q@ahbrrz|74Vx+P589QBf4vYC)lDPEd`u%8EMKlhHO@5W`5tbk-hk|07d{a8Z;1q8~AcQr_ICw0=;ixCB(k`{~non3q)4Hzm$f(-cL>nurOj&1FRM8}Y|r!TO}-3cj{bAgeAg$8r@CNX=&B|7ZHiRn&5^C8z+tBkIA<?07{z*7*DCj3hLi_&^OaL$sdby&@ZEC6PcdHWL)bGigV+isc7o7VUvGfI;l7A8uaCILVpE%>-2W^(=4|8_rmE8s1Bf1@XfOi(Y;$5Mf9oU}sFLjF>8<eFf?4WYfAG-2|RfBIx^0Oe%=6!B|L0adm=h6AktSR(Pau+8)w{DY;D!O(?(e~A2mFbJ4z5USoh)%EBYah<u*dv%@*)nS$2eYy}z`4*hS){zzT(6&yRH!i$>#yja-bml=X7HI5Hn~9nA(L#~GdJdA2dZAGTbdx=1bI+V~r&synQc?oVwbGgWl~5}v+N!SPEzn4sBwJveQ%Y0Mru_~?ozYVFK9FJ<c7C_DU&|j-P@EU;%Xs09v70E7>;Ai#Ts@<UJtc0TekUZ}-E3%DIjRRELVcw}3#p`{%OZD&gA0~k{1gWferJU}UkEKg^j|(b0IdsNf?%ZFxGzpIxB;=<`KsSvrmH{y31s70ZBb@L`@-<)Rgg<6Yv+3x)sZ!Bo51&*-9A_W*r^wXA#F#}zko8??+VO!{#|spY@+r6ipqG$Bic^6LXQI@T;O)C`$sj7^96HMaDa>;+SU?M;_EC{*cL@Z!?QO-@(MmDOWYB{ra5}rm*zmcrxHzxfKVdyXyf<scbC4u4cV7Fhh|ZT7R1rNr$Noeb#2_g1m-JVB?3hIVzt6yk~z-P&>g*5ZyVf)2HFYHUxfyjHq1bV20bwUMzPg#QA&RJ!v#+OTQJ{iOC@=<180;dFSQOsUPKl6z7lI(Di!2K<)jI>&30Qb1lx<ZuV*HgbpQpsyf4HlGWlv{4p*eXy=sbUL~SJQEsxB9RhGbF;i!a?K$BzOKc@$0LE;!X0nS;Kg0^Zyd{p9cf*=Qg!#B~k_Jj3f*{=glnhkZFe8*1*M>Vf%O1v8~^L*#51s>UpneM_58e3c&>vHR_483gmCc~>!Q0Jw3%r2q*m9b!<fx~+QL@Eu8p*#6WGvyk`8G>L8v{`R!-{T;qt4Vgif!-VQ{Ybr}Z#bggf9W_VBIVqqe-EnZL@GnDt)nroh9kSiICh7XZxR!Ait*lYO5Kc8;VpI)i$p5u8i>?HR5Yj-MLvsn$e2bco%jkzqKuES4S<(D26-f3!`4kVQtL}fQcf!EM}3Sd4B&pR$R;mk$#FEJHqLk<s!$)RF>TY6?yU3zM|KA&!~UWgwJsHsCN}=@c+L68om2C~-mFV91BB?wr{}dhA!gx&DiO;14=JM37bF8HD9SBKua8HMzya|H+_^Ab-x5yp<LyE6{9G@44LN&IAVQy=1w7jdc79^c9?)5mXxLIf7m6aXg-#6=!443JR<0T-<4<Wm&yrJ0FB)Zbh;DY=;^^eyLTS8GgK|DP^@9eoX7N+MB;VO*847NRwZ*jgtrwf{O9^0U*XmFQ=7g4QAZ3F(filCkCYc1)0Pq|SE*uE%A!}s@Ksn69D=y6n*}o!KG^EY1tC!%P-F*$CAYfoI>jZ7tPGmf40|l;HxhF{Jq~ic;=(R8V2$xCM!ecq$1$H;GR2-0sIL=Xj-6VL37^QSQ>_Y(OiOlRucT;+grRy}>zyR+SqpGc?TOA(7TN;SLZCl+x9?Wp%r%0YR*l_!oWh35h2~q&L#a(<zP_Q%McIWwkhx64Y`SVAeO<<q49xs~8^m)Wt>v%}T5C)LOUOLTqH{2a*W@e736}UTcw1hqNPV4v^b85B}n%kNsHhvRmmmV9+T@{ajxDyNCfev~E0XF6kY@vxo2qA&dYR!%}W@qMsYuHK%>${STv!j7GUxBD|3J)Cb>)%w=b`3%cX$NBq!6Wkd_ewM7g9nh=hAdX<%yKsZ-0jJh{^9m@cfW$S0-&@9f4oHkEsp^i3v1ktWq-HAkAu`cMt$l(^9rW%sTR?p2bfxi;er_9e~Ztd`JmH@I91zB|IVjuzx6pGW*gK>sw?L@YEFp(tZL4C{Y%VFd)0&E<0inBqs02@U#Kp{=;}%OOoxC^K<w3>jc9V7VsdrL5O90O80~}s-Y<@UbiWXP!7GF#pwVX>Crf0lVFuR7lXxlYu`{Wda0*tt-^z-3ZsVlfQ?nq_1MyZ0|5|zqFD}8~L5e5APfyLB3__J;a(gSV+c`cFI<>%{$bmg1tf)kIo<YKUBS$H|%;s6p`Dw~!qaL#!&PD|dkgxNZ2S-ejR}9ChICaVOv+vUWPVbch*CT5RO`Z!B*saV4xk%p1_Fbj*Qv$)Vh$j)GhXJ|#(h{w*R4G$E4)2{mE`R{~OlBwV(QT&-m^pBE$ies+IJR#+*gFyISn`>1D1TynINxyIj&i(j3boueiWOx&W;^J?SE(}Bj$wAaoT)|3e(=!XC{ePZAgDG&v}l|#XS8X@WeEH~X#ZviEwG#sEnQ%9$YsGcv`Ph>famirRclp`+F&0vMZ#pzhZ(^6d2GsXz!j<daCpdQB2ocu0wU^ZsxRqF)emadD7DLxGZ#_+RS1&^3G#hdD$vJStu{%oPFO~ACr->I&pa5Pzo!SpL%UqHd-iT;!FC>UITJB2sk?g^Oz(r|t;!34oda740g?eEx=>LXhOhu0?{rJF^T#*^R==J}p-o}T{oA4tEjO?Z-Eb%WrVk~S!h;5#h9ljx(g=jgTxM(1!hR2Cq$B-LNppHI(5<Y}3O|0WgD(0(5F1GG5Kvs{a{vu2S?m`%(1!<?jB^XLz40zil!xHvP*M5SNM8+CfM$c&3qh-2+6rNy4&MUS8V`f;ZgpsPoUYht!>e_D`f#&0j9A;B*XQ=L+`Z*-|AuZ3tWOX&vw^<rQEOTBW}$Mpg%bmBSdE^26IVw)SqPA+p611`2|`tDY4f^JaG}uVHwk=6)T-kZ7zjbc`Zd2%$Yt+j)+xc>nBn;3Kt8*Oz{lxl(A!KWAZShj{B*ROE2*_*{(O@AfJm~B-ohvpU0#t{z(bD@c<@<hFZAUt2k0dZC?jPYDf%$2#x(ACQ#~X*n1!WL?Zw8H+w*+cAFLB{+DN0{0ODC-!5@)j`SrL8b^XK?<`EUn$=F!1WSFxiIV(iG=Ep|Dy3Ppqv&5MIh<$FPWir$(p{ABg{m-Z)2*6e}<kwK}SuPTaM%Y6!JtC3qYhf%v8;`5Wc}k^Je$CIl2kcx%i_-y0U3LlJ6^`6~SRmXBDj-aiXcwSbtlMu^dp#j@MYyI{(JzP?JJ1paKm#7h1Tgwx(!;Y}9F86Zi&ktbWm5p8`6y2wU2<&`g4XO;!qCMY14DqRiqgv&>7XaxyrBv`W7{`Pk)*uQPSAJ&Cyxm1D+(d~wxh7&S~>?tG4xT9pwxEl)4fr8)im$e2iWblld@1r_8QmHMpx+)7dqS~X5tF?j6Y&^WvLgBx0r+TuM7fkI!2<N(s#JOUoL)wPcbr93co-$C;fKG(UMCFIs7)<fL+7C1;&>fn@C|z6F^5Z`_*x$-?bm1G)S?|7m}BoKIj6M!SM%`Dy@`u_Jei+ZGvy9v?6)ks4^tQgNT_#%omv6U<i^P1n%T6=bL4Mp225@RG`O1dZcFoZkB=N-%zuxY&_<Gcg9Qo{Ur`#^t0&kD5J%eY4*j(gPOwu;fzU1JZeqs7u{!bJfl>yE+gSpZS5-@DOW1X`Q2ULqmqwh*Pp~L{1i&G+C-=^f6zP7&NdiLI`Cm|53iR{HfE-i0h&s|v1EATZ*US9$mwl$ddPT;WdIc3ku19QI2>7<bxAb`>HBWZK*7s1-J#ixkV)Th6vy|SbEu(G<*g+wtu_uZ8C)y_(f)9o82*}DNY}mO4+1FZwgAxwDC5GM5ZAAC`{9=21Q)8O5z}xNM+&d^Ao5P#j~$cU6jx5#e3SGRmD&ljs=*_svj@M!+KgVD)<VG}(J$5un*b0R!A<gj!D>$({pbPGPO1@|0rMvAAI-8_zyA^+EMnK+5UpyUKeXqsWf?R5<1Q4LzP{lF^<Q@o(O7!ATu_u<;OkTsbb%X6ZgIUv&|ctl-o*oxd*hHDvpnji02{)9gQ-ULR`GA7r{(|-Cq{!~fvhqG2fS=-D9;wtF^h3hwXHGC(-jbH;a)zOK^t@hvtqcV4L#nb+Fm6A4}LxtvJnV)AYBLgfW`?KBJALJ;T<LfN)#FByNP$8{PjN_R7XF|4<hufhS|U(@b11!G6s=Xo&+fDk2+X?v*+`WO(|2D{eW95g~f*QmGVS7xe8}cyRiIxN{|9Yag5^*7B8Hao3$4d<~bqCt?89YEPxXqpv<u)YLJs~NJTe}v8!k?7MJ@Q#wa1x#5`;?f!yzreKO|eEzsbSPk`qf5du}Bp#k}+Hv59%U}z-S@_rCxgdSoC491K_jcS&gPR>4-qHv&Ooqes$@^2}^7UiA^)}8~zg;QRUQ9-GneM7d}O|^#stHw*H{!IfVajUe)FH<XKZfsO^y!NAspi&}=5EQ)cWqz4pv8Mk}m!Q^Nis$qkCaO{$+2iT$%fjVLq-23*rUZ_#9gHR!Un~_y@O(M>@=wL#J2HyDD~K#?iUK*Wz^`>=1hug%ix{YEoT_i}n_K(8P!6lepfE~sZac}@*<*NThgkc_pS|<hy}*jOr!_<))W*wOW+sL~oh)a1OZ0ivw7du_jk3k%@8XeHnwsDau(LzTV5KHzP&tbz8O<*8t)cs<j_EblMIIF@Og{)2O!;!HHD!*oES1@~2@iJR#m(#n<#~3tV1V111zf>mFbz1(#miO267E9j$z^u>fWcc*qF}iDsSYr$T@BnzOF%}^OoH_oc=@E8rHKhNB?U|vK5pE?3lR}z8#(Gb*M?SJpKM0SAL(r+CT?lV?0m(&3#vWaQWy`7IJGUn=ak;*yO1Faj&R%~tTDYi7(cMuWr<v696f|V<_73*m(O&j`Ru0czUYUMmiy+-Y15pzKx(AvrnPUar{^lY$}`0iWu|WKw#$-{vM(37$XuX|aDbEU*NV=&xnA<4oe`DCJP&}Bz%3A(GjUuvuyk-tMoURx^nZU*XIZ0JT$Z{h3Ig~7M31jXDdx0eRn22@VhdT!>tQwtxq)o`&8vCD$ZI70=p#rdE>)>sB0n8{;i8`g=+<ekVd}>0IgaaLP}04D0g9^)fWt!6fH3C3)AljwxSPCRoDSi3rZ@4X9Yswy&GGi9AIU)~hUsRb4`8fkJk1Zd*sLVXkXlBVvJi8^B@7&I3(XsVj1ZVBOLG8Vc08^d1*3Ponv!&qo|b8tICQm^g&$)H$8(5n>&F;Yh)iJMt7|L~_<pu{?~&PjvVRPLnflG*;!~QLyhN@$^r-3Qww7~ThB9O7$j|M77y7ZoY9}|DECMz>T2lH9zg!e@MKhY-G|+b+ykUjb!A^7+3GH|>7Ikw-ka}DMiQ@d@2u{+LcM<TDfJ;XYM%ix&mND;ys-V_0!~6t?9PFbJvV{FGVViYN2ecT|r6?5O8SP1fE%k&!gdr!p!ptlWT<viDH#!md2fKX{djt*@onOI5q9&vw2tUM=8=4+d26!PNW=8wYJ1E7IzPxxqmL-57r_q_HdI<*HV!^wYyHJk#2YFi;rl{t&7|DH*f-ZxXosw0IFryF4cz^NCKPuEgnYHio1I{VYd%&1AO|N-V<Y*`}*<b*3C<gMv<7g_*FDWJvH)jth3<r=l57S52YUFKz*dJ-wc!Yoj9cFP5%GVp<St-*c&99BSF!*NKAulVk#{<Z1b_={{BNf4yhN3J$sjOu36C!_u=ft^)`o;e#WbXC&56UTa-OY|5t;tEaLo=KCiyw+Fj`st)Af+qa*P^FL15EmQYQXbI4=~;yGjm2HEMjcl=B*9G%6Y4Z@i$Dk0`UxI4AbhJUQFN6Fs!`y>XGBZ0jzL!yZ<-jEB{nI9tIbCi?OF?ve>v{WflR60N}e>;&8Emll+v9@Bl83l|>yX$sdC?&VZ}J;S<MqS_JuU9I1{bx_N4fK`1SSz7JC)l|m~Q>h2m@r>g2O)v_n#dnR9&31G`aiv)TBj-W<1e!~0DVolsi1&7w;Cl==g@rXXAb36=hWs0!EbTx40>sCHvw1gxYtSVSMB~RxFc14VOSZJ-|&aom}1R;f5;%=TK*lM)Vh9Wv{pCq93toWRV-;qQ_ffbqa%v#k*>H}B{LP3`HY;kTsQ%wRaJ;}x9OFAUS9&#Ilj!uz==G|GzF~*)ic^0R7irK!IF3fQPDu?q0yjE2@u`1nimK2nWjjVC<jIL<K3C)D1JY`k)#XAu-R}$$E9hQTho2kpc>P|k;xuz@k*Y8B}GMg_iP~Iq;^XUvcfV+brX8(^@H}6^<L1cy;cnpgf(DQA9gqCtj#ltmAVD|^#th8HY)Og>rjL_2S2r$4R`7$?nFY@QQ6PvKFp3*R(>sogI8)hu03GURl5Urolz<8rOh^V#@Jn5knZtELQj`bE6%Y(29dEzmbkrtWQ{4lH}AxsoY%5=uCT)o@q?i-TY*UwgE%5^drmJsN{WHDY<!U|u78Z)$@Sh?ewVBsm;pzy?Dwj8-q7**@_l6G2a!{Q_&zP#QxdHYEnGSq$-jW}2tf!kgSb74vF^MOS`>FjlA=m{-G$<hn%vNInOy+wp8r_!t%>78zxg8TBV*YabbZ;lBa=)&mCmva^I4u~<(jxr@BF-MG{b1P)uwXsI5@gxG+Xz?*GkeQBXRnG;=$ooyb&dNWt`LbiN$>W)X;4M>#bMiZ594<Wn{l(qy<I4YMY;MfES?K_xWJ+A?bPzo6YDnagA&B=~f`w2mvb6>~>&)DzME=a=r0KV53i-zIj^_7>->;h9#8@LCE3%u29h`^@=Ye;%Znp|<uz87^4eVpJ_tkS1kSj)y+!*YX3&{zwI9~NQAhm6<<?%MF(~7^YyN1^o&>{FlKX#W3OvUi{lXq?a->e9a0TZtYd*X@vOKL5_VUy|&mP7}H=|T~ga!&vlh$gV8TIEGb@e+@KXS{Va|He31HfXONd1>ZQs|>}m2s>-nAVQY`WEip?L1#c}6?iDh&a^6kXYr1mnI-NDt=exMr0>jeTID3MQ%c=uNT}txT!qkP{>0P1uTrZk-H5`eBNI?76oAlu=C2B#735LO1A5IaPQv<?vc)VaOm&`@ga)4@cH#<2x>vPcNPF$lYxqzX{S1_o0^{a$9KeEh_s(%g!MlhgPBn&NZmd9rGy+@%RT&E@fGjwvLb#ci;5Qyl3}m3=_7AZDB5BHmcJkc`5P(!^j0?rC3}`?kg#Nk6J)fyB4RwM%`V`@jzUGBG5#+ay8+}4eGMlaQ!f$7DT^Usoy^~`goQm+a$q_+zF+ZO;;1tbkNZaMJgCESdNpeWGAH(!}x`$k+6Xer7jKiwF0dRAB4k#(^*`q$b4Gj|<1d^Sr#H6bR2lnv;nUD+Cwxt&Ti!=PzXzVr#6!!upk|F4j;t#@gx%QyXEFt!mNzlM=VMhDex@jN;$Ke~~T>iW#nD#@oYtgmTCp|8%+O)sQ@>)Qx5H}YMx#xI!fc_`WdZaIX{#(aze}#7|Y^>^~6|%f`JJtsOID`6ac+k|y2|0XYWri+XK`7dZ;x-LAVLqzNcv@5ozXtSb)y&N>5A|z~1q#<0WkjC8NDx*b2>uie|LjmsvR`4_S7b0YH9dcAo9N@P0aTXX${-U;^H^)*2zP<5{F#+LYp5CV=*S~WC$_0NS#8DMxe7$|wS|*LKdaXI?P_|a?9g86YV3~&^;3pdTbDSJNZ4^=+@?kkcKfd#H>tsFKTlV4y#pKb`8XZP%81PLMJNhsh+2DSDdlh2UVzM^w+lN;;j+$XO*DNooxYTB5Vb6IK9y=#O`c%^r!ufgKtFQLwa#6Y3*nEQ1tG!KJpXV;oFB->gtc6Lfav>6uM<C82w7`3rcLjrsqGL67WLz2CQAqg;RuVN{{Vi-ywx~61DtCNiy1C5H{6^MF+DU*&xo|`Xd%0KivjbNMT{W#RnUYC1WMEJHhz7SJ7SQL_gK}gep7yylmNz^r>b;)0!l};GJDb>OQ>@bG`_2W@9Ewa6holFN9ZGe*I7_$)NoE$YK{Hg=T}L^WXqmP3%#!=GNKHQDjpn7_1*99PDD4EgZz@MoAGxXB#aiZlt=TQOpn~|7=vQSz}TqkGIDW`S8K25{2#?khT4KbLsnE)2E)=uV9glXuy~n222&(g@UHT!w|KAk62BvuNZ)vyos<;69q6&STlKb>b#hu~*@Y-PVk}Jj`Ci87_JTVt%-)x%;2}de;0;qv9%RFlo$XF_mrSy}NS8ws)pJ!d+QfYUxq+}*gEd{3(}bQYaFhDS2(ILvd*+bzPt^<QvZ{if|ISrufDrB>=S@B6=;&y8fAt2fnO$Gz(<nQR1{DDts6Z$)a)V;Bo^=}AuEl$Y1tvYuzUVDu*l3aWQvJgbU(w00QZyW6O`TQ%<%*nsr?_L^?pq2nILs*~mr}1ySt&Zx+7u1(VJ_x#bQEkdqO|B5PNMyvN9Q4j*tGx7wdxEs<Gl!tR$aSkeD7>BLyY4>{+RDI<?F=UuV)A{HcV>j{X>Ir*15ushIwvyUF%$}uCdrrjmK#bQ-FO}6VO$bC#+Yp&`CnfG*l%^7MXEQV+2suL?LsVV3l%OB`6Zjy;GE813Gm!a;>WNNgpS&<=@Ei`d%On<nMm^#kKi0u798*gtj3fht4|$N>YHm!Z<zLlmChWpG7C^GX9N1MXjt%2GDAwv>EVW&)@|XI^9R3JBr{F*pLFCOMTWpI0ZX_#ko_^(Lv}A6}qcWU6^r7j%gg4wG$o$Ro_ozU)m7OLSp~KFK&6jzjWi5&)&5scH}<2y0s*+3YciNKA3W4!GntMV6|=c>3u&uO2YPt4po|#tHdQ!?OlIt=C9OGbDn(BS%*SbaS<#{i91}{RPomRfo_+*Vh-04auF73M`laSU@BuP_#XpF;7_J8wt{<KxEP%BUtt#my!9h);xm$}Jk{+NXAUMP3Psae3n&=s3<REepI?Sq`=<YZrT^toldJcVg9HTdKMbw0EJn79tc`i?hXY)YNiD`S*rilH>C4<-6}SyYL=NwYsIRmKQrvEN<1GdPM#n~kOs$py%k;M*4x3EA`V|ee2hmlEq7KJ5GmKBw0ke}F`Z@MqpxYn>Tq)0lt>)^Ge7s=AmgrElnR{y+f%VwB@CPa(PsQAPNUsDW2o7fGkB^e^_(nkaa&HD-jow>%Rf$yk_L{Fd3=mGf+Hb>yI!dx&@ACif&?}ZTh276yQ^Z<jO_B>t2StjT?ba_>qU_W68<#8!wU{ZGa;x2hksaxqV4`noL>3UlZzzmIF~$ZrFQpiDxsWz!8Hh0^qj45v_6DEWE^ePT-Y{00#nE*x(_z<i$pQZ2Jh+&N7t&<B)$JL_1CoXe$tb^A{vt8GA-zn1>tfus>o8&UmQB@CP}UTWAevlE?bT8+&XwepUd!GZ?<=pr0DAG^&U$S&iKu-<#LiE#S0n;6U-n@m5!Y&cRdN+%IQj6SdD!}HY}l9E(a>3Hv#~4ZY~=x7lFy5EJydcp9sH)E64-Ju(It{KYEh3kixhuPL^zpJC|?1^t}aM2gqYlJVyW-;Qmy(qTA<v!iC3wHF<EQ@8YAC^T)DBwzqLO&5{rm4O7|~0?vjUW6h2=76~XxlS(l2-7dJ3e5~bXdwVnz&{Ld#>{8uM{%!6N>r~&qT;jYYMOj#uQ02QBIUP~u$K^ol~T9Blg?<X<MV5~l+2$${mwjGf2y4hLZiZe9`yZEzWkN&Ku#he-jNO$M8Q+;ew#};4R6=n;h&fG&~y1jyL^!?&THRI3(?ZZ%)LN+a-RaI+TiK=xZ9yF&(72&AK6Met6n)%At1Ifzneb4Lah?m&C(gur%d(;EQfRiS2VAHt#snt3Q&&x<2w-^aLET?LhtafuUFlKv=_%$fI51w`@L&C^2HiL#x7Cgq7j$t7UG>0|idN4nyN7~fBhqhYrRZp%m4ivT)f+s1WnCe``4~9<qkmA$*FJGsJcwb+xt3J^{Dqnq=(~qUB!(9XQ^pTCrBEvD5c>A7R;d{?TIV%)1ho$=I<(D1*RrtbN*U9=$xN4$DYwkfZJolE@YsJw_=Nb&TEY??Q{6nf1On}U8P1B`G@HSjzx=EciR=}MZYy}d2*`~6BCRv{z3Nzj+82u;df}E_PzAzJjb^r-tfN40a9bDn2_p@4ImgHOKDG{<^7WMWI`W+6WJJqhKXEmj@H8UE7pQK6^{=8QA0&V2@+`Xpyh|g7z|CLC_J{E1O;5p8&Qn-jxlDF&Gp{!@ZFl;+BVq^W?f-*~92HIqWyYZa`+S=cP|Cta9Qr|4Z@iqWKwHs_<5S+89Vi}0a68YdqmE($H|3wgHK7s=SX6WsVu$kMDPN-#~EFzXh7$Fd0AkHaz?&B;y)$nWts`4Vp{+_ZTu8E#h_iCpwzDszXuRuSHpvQ!R(?P}bDdkqJw_doyU6OMQcDPo)i<CmI(0uW_I!USE@203hgaJBv%W0DeV}2U)YLXUr=riT>RU>1g4oRnc>yYu*{cg06g*xe3*(Y~;pkF!DNt|0>Lkd~oKwZ>dp!vjd{|x<Z%stgaIM<u*lXi%*oa7NSKYo<L!%$D(E4-jLZ0#_r-v0XtSr|BqO}@TAp@Rzp9e6;H<pAE@H|-MG3@6k4#Br$qI+ik^wPoI^tSX2lOilwcnN?kdHxkiwi9$WV&uzx>(VXmzj|&}-<PtZ}#Fh^V=OR+IGona5oYbPA-==9#a|k@00MK-8zj<ifaKwxqqc{qDl!zCk7P3g-)jY{<Vk*w$T^uElYvV6#cfd$cP&Er;u}M~)ZQ@&Gt>|yG<~0gdo`{6JcS4ee9v14n7#Nsvxwe{;!~#^3sq<<lUtmysfNC2JqwE|aoq{MFxf&>xwP}4EXznM~qgMlxhhjuY3&iOE#m6m-qaAN_hI{Nw!Gy+W5z7W~OEGXC<xg>>-%^{GC3Q5}LWsPuxul=!q3}H}P-NSlrElco+Bz3HEb5oSq;S6mljz2x){YoOF<-G=O3(+8SSTYVu<cB}I(kWa>u*?(K`R-GrWklW&HjF<t2!_7pW=wcd&6Ql?8pjL=bU;d!Xblct`>ZjuaH%*A-!pAcX2_}qXbyz3k;b;me6xW6Ffu`knW+W|KD`9eWT2Apj^t|`V{65N}1g^@urZ-wgAKeo<$U$`~T8gAVC)+^JfDO9a!*<D&ex^D@$W%<xX!NCBH6m!JXda$G|D@wtno9NC!+N-$qxk3icX!;&)LtcuL^Ld`eG`$0RqyDn)!f;uEbHf#Mi4`{7Lq5h7NojqjSVRKT@fQ4<qRqfC{Lx@yF)hEOwhrZl|>r0(e-fUcvRoJl~Awd+WEq@yH_3rT*mPt->|VPT7(g6JbhF>238^xT%=6$wT|6EZ=`T~`VsKHEy!JZPFhpN1Ux%2HrfM8kL~IXQcb?T{jvhUaMP^)p`!RA46y^mXz+pgmE~aMG$0$t#HJcv6Fxig}MwUqnxVr{IE(pVlfNF^9Y9<^GTw8K%!zwskZCPJJ|iz_Ag#5L_6zwS_>(C-63Mq=>ZJhXOG5HZb9?-{p}m)tN*UErOOuXg`YSuzR~|07AW-1)Ee4uYv_3B@KOI%rX#?#@DU}_zEN%+O${b3Q?>$C%+d1!9QuH<C(jZCDuJpDZ@{OyVA6iq4&^tM2p8}Avq^tSC~mFJVyl_drghNxh;dm(wrL=@;5g{G@YrSg6`PdoTjzSBkp|#XTg@8irNdnFyik~hU?=o1SvyTP_2*Up4`Nt4XtfRQ!YLKwi=#O<yaND;tou2E#ODAdUB=|v_FA(FGFxZl=HhR<4iu?P4)GvZX^33GD)AYdz8Dfl^gbIEo3X<i}&dfzcW=?W-Vc+Mkheh|KyZ9+$1+P0Um;|?Z^Is-lXs-fw&^SylL;=8XN|%fpgQwYo_=WS@%6KJ!}h^(uE?LWE7;i=PMQT9ERxfxA0AI71ke-<%GgtC5b8uGljaLnWKB*@GCeQ1Ga>3nWaf29mU@K{Ae4Z3`sAHCx$)K``&euG6bJDu~9;<D-9bP5DxZbeRHC_Gi!(p30VH)YYOR1(GHstNlPN(v)IW^WI<!zp4}?z&f^qw$pk8}8biglpixm)&C?ST^A!KgKyPEv^zQ*1Kd*@Bb+N6@KwD@z5Xgtr&?vI!R7%-I7zgN{!MPXlAR<14mR3U>V?6^sTF>C}C(uJnDX+oEJ%fWxoFn-+P{PG%j9LI!dFe>3xifKt(I>$fbOeNlE-iBnm$K%&3ZOENIB1J1;!6imRTtKq=fvJUf|Io&uG5E4>p9{u9m)Cf4o5!=o`nV+VD0orvT>NJ1<{^8WC6JayHq9#3I;?T>`O3ZbrB%$$*aBW@1wQ@xf&7!1?oyG<{!R1W^f7vt=aUS=SxRu>Y64=n<^`Bj@y#k`^R1FeulWaLj9b4(Qd%JFoqr0;-#*}4BA0Yzxs;&=7>g0W;TX;Mob>^yof>Zm7s3VS(#_zIdxtd(Zo91LZykZ5n#20O#~Ng+jt{zL7g*XZT4wZ>{K$I#_%Na0vh-i^SWYQdjoky%lCZR`|cU&+7#6@c`5PbIKj@B>Da3Viv^TaGh!=c9pSz2z%#9{hFqp}=8D&$!zJ0QD|%twv8Ce0v$qW<2as(<4@(&Ifv@wU`;y0bx^k&fxEA*44h>IEV%>uI9A6@acBXTFlc`H5R^fbB?#~4YEwTIT?r>0I&}Au?0SZ)&_%XafQJC-8c*p0Tz8-H?E>B5k?C}DMKR6`0Zh5rGXyR|hr1xWp^2TmB5xfZE&MnG4=%V5%5hHrkF+qX9;-m^n0HTxgROns!;vdOIFE^_w%5-!Py2wI6(rkISd}zo*IS#)Y79ew{sEo!eKw<%>-r@=IY53dR?LtCxWfX#h9Bz#t&-4|Gq7o=xALE=%t^Y6p&{3e%ZO77&RoA3>n0C&EMcNwtZd483Iw;^L$I~oT)d5Xz;$5E)3~DYPi_oiC>j4*ZT}w}Xv&mV#?iZT19<#X?%Zpl>MVj#@Bw&Edu;myon|lg1mr5<2M>Zua)u3}KVFOKgIX!Y1xle3>y@y-fjio_yP|8kb)))gAvQV^=e~{Cow6nV*fk#Z*eJB75D25qZOTqsFyY);qjXpIzD*xpK^BwbtvbD!Jk%@)>n{S=Fi6Z(3p}of4J1YInxd<Uys3_B}_tc0hQq}OE9!Nhu55Cd(mNk#B;jOS(*i^_(vO&xT+k=ClF$KYnLoh|Scuva1%|Lp6F?-jv5ow#HJhlY~G4i@3!ihq^J!#(w;5?=MNCF*!Sv0K)8vGK3z-EHZFk`G);sVKAtIYo%?W!;Q4eO4q>15<ry|1UAcpVWc#0J2iB=r%c*@<o>4jmvHrkZu+NFX~Ga}Wcb`-J;|yvZ<RbE?fEZbCp~0Q^;$;K;^NCpGwwx5WlW>G0_mCVS5;&RY;E#N$ym%lV=S&V+sVGVmn^#wB(a2Jki1v>5(w^uU_FeFIwyfVV$RO6?k4*v|$q;+4cU(k+`mlERN(f**Riz|-kJQ-n9YfLcS;6V%)C47%{Rabj2>3jFJ}SPInapK2U4Ig#kD5YihYWa$L=klBfxuxuI+bfKTlXX1V1mrg22&FxZph)gCT?7M6pYVYK&daDK#{$%3%^vOhfgeDyQ3trd|RQ;U4Pv=2!!T%0R!=CQWxfjD!Vh3%j{m@==6sjko8-=9ShkhU8TDLVxkdDBu9he-D?A%_y%!Ge3c_pE>l=u?<&pSnWdN0(0i%&VAn%ba%;m!BYuGEJ6JEGKv-UrUwzkA!-pwYjKfcr<M0=EPoadnP9gEQ7P3><%m_burOz?mDs{nDVX#8D>2ii`qiN5Lg8pnr9tk_Hl&eZUJPuYvpyD#EgT;dT#5oO$#su44u1A1FBML`Aa%3>UbVS#``Kl@L=9<waV=U2xC}HyT2GeKQ(mE(N_lI=(^g&Ey--bsa{MTXt~q%R^#xJth~?oI)(QNEbgR6*VXm`C;@92x>aB?zTn>2+mpF`hjLsz>Ovlw!@$UwMh0v6y1O=KMg>0s5ocC?Jf_<KRa~g1D22%GzyN{7}{o11(OlS+KAi~7^s4KkHF{ZLzF0A-rr@jm?``yV{YtA<>P{?1i6JVhAs+^-z1n3BKaJEQ!4KR1T`=T9mDU;ZZ}2>?1D*e6V<#BU0+Nn3}PWsE!f(qs{9#uC;KyyhC!{EzvQUQ%Vb${LO1g@{a=n+`jobwhe0J5i(FoA3pMzJ<rq3e3<Blk;DMRC-u$<ar(t=kV?T<QKfFPJX^nHXC!Pu-BH3v+6hbgrLwAV<H<u79;K$_=f3^;Z{areBiF$i1?>M!E?SU1f$eI~)x^L-9pOmeXeq(iABdEpiMg}(!2&D<@&>g=5F7nYD-UQVlob?=^8&`C&ILbsK4Yly;NCP(L9QkFuEPf4iW|X!8x$m!M&8ug`M>S6P!RW?6K#2o@k*fX-&@-KLo=L*akFsT+07lY?9Oy1|X0lwpu?fz~Vc3s$=`AA=BR+;KD=*|YHoat-NiG*RELQr#$)4k5=b7G(fPyOo_npd@&aDF`0>&81l}pgRmrp2&XvY^V6fE^YP9cazfkT_`)s#pi=g`~qVb!KYY7?*~91ko8(T&L-Qkibw$Hg@@Es|}JuKP^!#|_O}G7>?LM7Ijx9h^ZByd;I*B19!bc#MjNr1m0-W`M4hmJVK+ae9NFCHIts<0<|7dNV!DyGZ}OmhvPgs8JzWQxzJZCc3*U0_cC|ZiJ2DVHvj@nJNGoN&d<INbj~rAh+X>4k}kK@t4YS#D8e>05#e{g}w@R#HCpV|K*6(t7sSXs%_b015sYuGz%9t!pz~IRrRqcgSh+mfGyW$so+<p65*RVhDj&x7+ToU+Du6#&=G5$axebGk{aCd1<*_-`Hm%ECPAayMf`^&rtT5Z4OQuhi9~18XilAiUUixfq2jG~1o|P0d<n&P)eYe=j|sR->q{L}l9GV%Xz=03XEdGFts?&;h`wcz>wQ&=+4j&xlUTQvdn0)2y#4(fJgF1AeggE0@y|mO32Xz<8$5Tfs<~7O3j)Tif4IgnV1vgXKlZ1oEr{n^rXUd%M%?I)g)F@#o~$Z*y<-~Eh!}qCkc|ZwV*Zl%pY0AkT7(aThJ-)3|9BxN#8T9^*aJ`+;Xu=&qCNnU?#Tby!6ctqc0!Ufb{8U$zU*Kd4lV-E9CQ>tat%T^HM4+0=3t=|xOw><6Naq)yN(c(LrMT{V+r)b72=WUR+bbV3DHaQ+CZT<;epqjC@uA)V{#^bFH>G|ut$)Kq9X~%@iXE1qut6mwFzpdqo^-#JZON^a$rX9!(v7=YY0)vXdq*`;rH<nGNTr&W=6Y`X0$Z+Tjw;RT~iwPm+`4cN#9n#fyGe-z<VYN7Ry!6@j0VKzQlsa-HV0dct~SCebbK!q!JbzGMS)yDIK47SaeFUd-##Ph*#&9EL{Sdi=adiBRCV@ZyjL42yPvP{sm$9qu--ONU$SA#Gx;#k3DOj@LqbD`BU@{*dNMSoW$T`kRm0Pm@sZoCR{p(HhO<4YrDecC$gOGCgy<u>K9)WwyOAnLe@S?!(1vvL_()(*APKct_MS%WMyZri(!*nKN=_8*%m&67;<=1x<>nQh2dSJ3ZY3QW8zZ;t&TZVAGeL7(jnJO%qgtS$*R^mmB){D{RE?-veKTo3<z~~xt7UJpE<?)z)LX#9HE@yVQ;osmmwC1^{apz0Vk}i?!~Q63-F<m#fm53LN6V^aBvjotc0M(3025y!!d4h^=Ryc;P2h--S5~0zSEYx8~$uRplAo_t>jXnfTD&tOEQ!O3C$*P1tGgdNCE@(KnL>SgVlQWJ^-IKJDDk;x==50`BkV=&?vss7a)2Z4{Z*7tVk$GGpF^;<^r>=;-rX`DM-ME*DjohC>4$~YM1~$&OUMNB7!VPMnnI&OYh8_M6zGn;fL(9!n|w_r@6`EK1*X+$~#ENtzL|^m>1kGCgcmhmF55h5PM8A-OLOa!v1|Bn2>njNTbJGnc*I6QYA+tYL@~`c{nt8NqZr<-BqB3Fz?%;ih<@E#p`Z9KrR&!DsY_`_)(D&`^#)Q1<kC#f2hOZ+bQHzRFeO)hUq5KYJ3z!BrsdHxLx5>*r<zmF@i?#772?;gfRpXFFrucrh3JYM+#pTr4H7bq;dEaU}~1ahJxU@q5J<Wv>P<fJw{GGB^t}KFA2igTf~m^>k%HBE!!i1QHVr5*5~$(hvdJNe>M?^AvpzyPrvK{XXBNz@dkS|p{29w58z_23ql##2{URvNDj|WorONjhG@nH#S1?UZ|oaA+*Vzk?0#R5_iz%AvCpOs_Akf#jUvalYW}kwYj}YUdUQCJ4N|ft(xKL8Rj352*gO8nxN~IV&K!blT@r3JS*x>{#N))ylrqW;eO+BWSU*Fb1a#h?z`$d35crY>4#tyn{{g0t6R*hXo2;-Y*#AkW81m=yUAL5E#63N5FDJk&NXybcg{d6x;kz=*oWRniyv$!<zB+x_-~#b5QJEh;z(TSkU~Ip3;mZezuN=v$WRKWV0^hM11#$Zx?cZw2%3iw_#WBdPmMSa1mV=Te1{_SPe{6k5^2Nf5*2H*e<F^_hE-c-gLCs{cZMe}L9>9xD9kBxuwmj3l?y#G0?MW$V4-bW`M8HSh=R?uAV3$$n?Q}Kx-qrpNHHs8$meAkTosEW#R=JHv*8UPH>KcRYLe)s|Jn6R=AJZf996hoDL9Fls_0|S)d+I;Tkxl5V-Irvqcl-ebjli3Yg#Sj8*34@9vK5!aFo~tb`Ln>>uSo@{ET{0&(VW<`$u2fRU!q5B3OiFhT>BvplVt7DMKZg|E7=6i=L`uxD1j;LKK0RGwVyD7FaK4K)zOKXu86d)Ap4y*@P3VX{uRNv|H{ceTPt;M&GRg{mFD3{*BThV`@HnF;6exWA5>uQOoQ^dWI}>pbod2bD63#C>&Xf{yrbtmEC$oKh?#uhP_dn94xIC`@!ZPrI(E%Zns7>586u2sT7M5A5g-aP2@H`7G1pz1>w2bGSIm|L(8Qa}gokW|mS9JrHflDZ)g(K$VofZY_vGv)N_p4{!>JXo0MkTsJ61W!Fv-&CON+FzOQJ~jEDkGSiXF$aT%@%=^=}#kyKe_TeKo(QW{(uZ{}pp#&g0BK>B&Ip<~x7qFs#wdg(sJnRU@se7X81obuqY7+cXHVkdDYAd~#1#Df_b30`kgZ2WOPt;_NnOcnm+#<=Hz(*MkP8f76)5Ln-Iir1<1p1OD!I6RpDEsytZD=~WwEPa<jZvw%&nBv$}ZyQerb*QS%pmh5y?b3tGQ5Ew@RkETer7*k|AK%D?D4qJX?%RAuHb%-<SNy7hMlBrr$KJz@nptfYb;CgYT9<oWrY3Lu1nE(>Z^0a#vDUt9H3=w6#EI=}w$e^6gitwr3yE?s*sH6&6W(#ecdfWDwsR8IlkDubacCjJOUfppeq~hTU5!z4X0CG0JWrco)e-yszAnM-86$&*8E*bZi&%b~z$F^#i&MLUTG40gTz3pG1l*}6jQR{YYqB((>U;|Xr0_TeJ`(3J2Cr-aigzpbD*Uh9leQoWwc#DR}95P7i9S;m2ITm{+e9%&*LV>QuF;%sy_is}0goU&*@wy{3Y8Kor<E|c<+O!KN%`Ozlr{EYDoTvZc@t5B)*wN!{W?~w8t+Os{%7Y|(PBiCT7xEtysr)IcKiI^J$XAIAC3&Bw!f~`d%$nUht6Ye?*RsB?CHt(rP@5#$rA%(w^2PSsHtzSV@^%d3eQa|>svQq+-+r(XQB-r?r`6_62@}M~IA0(C$7H3N3esT&n5l9P{R{-nGp&9m=9SnuKqQ;7Ca%m?(%)CJh+(A%E*Vz7#BSVyoGCS)a%{jw>VBm8hnY1eh>-3SLVcsiUD+E09hBsX3fz+XajdXamH#EunOSShO=`iagFaoo12#Urt06g?Voizkw8YzuTA%n+-J2UCt{A~~LoKNY8Yw@aD4xC@Y?Em>*7EX$YQ<&ETaypdwtFx{I${u6`E4e5Jeja6@x3&EAca-~SrGnle12#@OchS(A;#3`6yb)ei|_lE667U(0s-@TXIc!uR*<Z+)?^0-0iZV*$McGBVCxKxv`|dhBr<N*Fh+tty&ouC0(O0aA-!W|Vea;6Lotn<l`*=oOtS4HAC_gBg2Jf9a0Rkuc`Go;@DW8r7|jpR#)n~P{}lqe-BBJ-S<Y*0XGsZdJrCs_k<MUpeMI;uwSrAfmQ)M);b%!K;3a7g5bE>pIrrI%t~CsHDvLqJ%JOiBIyuz;byf88xYITLA>{>gllyLy)9#}SjZsei2ig=!71noj8c(|C?}(d_>PdRG2g^CuB+Xa)LWg$#sNA84anc85r`ehuI9gs*VY<rWk<oWoTJTstCtz|*_gVJXtI~Srzv1<E=yb9&aBQ;hNB-4OUL5^r<LmtrIG<AR#3ucaBx9QmpnG=sgD;-RhnVGq96a6W!+$?ePXvAgA5YCZ)*lP0A|PvO({f{m$0LDl`@0buUsThpcVmx`5=$WfEZ^#PydF@WWs2+|@+YUQ68&e+r<M}>0uO2;CR38NqI?O!EeNR+W41Gx3Q0n?rreu9$Y($9jBGgq48@f=%9s%4HHT3lp7S<1IN8^ILy!0w3y0gJG-5mCc0BN?+3<yxLS`npYyN@)uHkNU#JVm`FabSF;0!Z&M3YKzM-wzVAiqRf3Ax{0g(~0e)muythOsaK#H$}=;x42I#{nK-M#PIWNZd20ZLnkepX9{@z?WSVcWM?cz1LOEV4uUo<|P0YJ;NxriW1>@8tD+}n3E^PlBg~B7nelib_W#7mtWIAQOD`DRUj%k<lM<L%*k*8lV<5xMf+p-h%42Z#bWDy9i|~xh1dirZ_mPtC(QNuD0kO+m&jBwJ$Rta7wv=CV)QCL=}sz8b0cFD?|uw@3?oc%eLnQni*a@jZYkY+F!xXglt;6fGh&oDnB@VPTI9$c5j#Vv>(S}OikI@-+6-yrLOt<lv9Qu9eS;}1wU=UosCXecb6o4DGvOaL`EK<Clx4*fw48q|pAMcnVGqR=;n*L$8Nwi7s-Wfgk;{%R)*kX<bVIsAIoGQqwAm$3V2f5dD70J`onkZEvyX?=>Z`vQL8S_LP0D}40_^IN^+gY>`t!5?EwJ|h&0Gg+Q^&Nwj$<HXtkEXLwN%PU4*G-R=Zyq7*w6+AZ&06w>#ac&vMaa-+Gib~Fo<o7!D$!hgIXWb&DH^yqrC=}Y*($vVn{!sMBG1}3&m-Q$KSI>33zXe`hj_fQn>K=WOTmt?*u?!^-KI@exkIq3sOwNHiF{BJ`Q*SzUn_dzHX!zoGt^FJ=M1i(O|x1gVioc!Anv1T0BPh@TbL|K3FN}qXu&GC!~9K-x`GmDjB=4pize>P(|d|5N)Y~*+tGf;E~F%>K`)k$e+a5<7DiJ_4QvmE?aBc8hETbCK<OT%@*l0h#f5|1SxpKBex&+qXjl!?|Ag$OkGI34Fo{%iAbL0q`QNv8yQU42-L;`d&sI86v9@7+kV*l=ab*jwa{wXsBNI3CpnhL1tQ4URxxg3DmcL`O1C=cSI)7YRG#7hV?l3evql@b@d$cxwKm~h2)IoVMys6WH&)mP6BR%)3S!v~bWg#?;1-%`E;yH))v+=(=c$uUErBb*BJDD)iAEVkk@jZ;TA0;**0tH7$f6w)kCwoSmukUrJ@YUX1_MW#Z*GG=THdOEz>#kPgg+X8IEuXiVLdb6HXP5NZ#9{r$*BxhkKNI-t)6~cKf58~Z0C!LC3*0Pu6m2m_HmCzY?UWevBsD%6II39vA&8fi9LZSziNHZ5!*`|d0@xweB9{?lH6f|DR*KPMu%u+TgWBTNgLMR{1aGJbFiz7_|LCmfU$3}SX1l?&h|9gmZCQeppzoGLqkAX{DWb+!EEKMjKE33R2>>CuG29{$H*~Eq70g?(?pSKOEx+bnnl+}h$Jw&01qa}Kb^+o>1R)C5c}p_@hCRv7`mI@q0V<@VdQ&Iq|ESLk9}W|#{MgMRYK`fI*p<TAcyf6;S;o`Sb-Ei4IyONU!A{}7Z#ISv&>AaAU+%Y*k$EI{X*i26__au-G%oX;0rE3F;YsJ?Z}zBZN2x3OY-Qpx&#A)EV+gZ(gx6%n=vh~)`Uu5^gnRHt%gg%5U<#O^r3q=!QtY`15DfPcYg4Zx{}@-?$n^^F*=b)sVwq&S+R{#VQ}1pHoY?=2HHU4T&(x-f2`eh3stp$jzgdDA6$f6JR`gA?030CY4t4uesx26l#Y;#4M|7JLlUI!@*i~-fLF6HkWG9K(apk8)RIo2G`$E$1Pxj%_}r(NkX0sil}=yd(zch;w>j1uv0XogG{FTM4bd{2OkyOH?PyW{P`Qh1>;?pk(cgSKWD<twwb;9dl2VMFyI9)-&RC2dZVbFtbuZym8V}@@JQX~_a{xS3F?7;7{WtY?;4m$|FVeg4CG;S+8KNe<9akOsW(W3@Oav*q19UA9-l1ph7PJ8h)rC@!fOcA2%81y=0HW{4{mbsdHM6~C&YSv13^N2v_}g9sC;nkq*{G2pXq70B5TZ<Yw8xwQ!k5-&JB<keOJz5uYAZ%*sloR5+Y|6j_b3mJh+aofMXV0XTEXc&0|<zoDSymLE!(gb%`WdtS#rO?sB}fA8XcaJxQomI-lmcW6YRS6OnAfAR#`BPZ_`zlkkhMdJUhGVSB{O>z%KcAyYlBbSL0YzJ!M*=kiH-!pexWd^}lzg+cxWhWlRiVj%J_YSmZH0>wnw{hR+MCEXkLR6Z9YrdR<<LHFbt09(JP}Hs`b6P5^mXTr&KqbKDx~a_W@H$yW-^oy$>jpB^`CveZp*?T8aJ&ya1lwyCQa93j(sI!f+YtI~W?tjj0QskycqBn}I2qYNREJVTRv;sh;<<i@p^ADQ@1&#qM)O#ae;7<B*mNdHlKBfCrs<rK{o0C@a;#fuJyCW4mzf$=(<;dWLAtV01}u=YCI(S52$lLXQ^Z3t?ydnT&bxcxkYh%48@OE<{`RODMiOVuB>8Rpr~R5kqPVBFk){xQ?903T0Jl4XYDNnlXgt8I7See><7<o+%cqN~i=<3u9#@FnvLRVFUMnz5w%oAk2PZwJ<CP3MK)Q~(<gIsHE0)Xn&oMD;gf%K-;Tij!eTF(b<}$BSO@(f;LI;IS8w{!MSek45(DCOO86c?gj?$Jn3?u=^0GFd~GHT)^lypXM|2N-i&f3P{P@(f^65WvA08MseTTpyS(IIObkXkEqckyr-aBDly6)Ad9fyKbD!Wh9w!CCs54*y_6q7m3EsG;2#lMK{|RSvPuqVZB?Qt?x8C*G;xZlL;e#2AY&~&I=EhPvl2*8j9869^Mse>czkbYR;iltJ1!6MC+VL9hc%>R&m-+IfZjrBsF{$N1pZvl7RtL}KaAgn`_7wB!C)E24tZE~Ok58jRVlGEQgUAm3U{3Q6A@UFU0pj3DZ33x+g7r*apc%mweu;m`uUYk8m6g4NgK(*IU4oq7MQQabI{N5Y1yg14GLqhAkOgw?rj0r@&?02V_^VtMx9)U-k1dD09_fe0OPGDBI-1>6G!ohtV1qKv?nKZ;uXy_aTDW9@bt&=Au?tUX+6V`K{wc625>T3iiKF;0CU09Hyw)8AsLo?bqvoXys0u=lpo9nLJu(tGu%VX5oY*W4RqFxHG;s6i`;^e>8GUt+rBnL9S6`k`2n86WP=KAd;X5DUhdOtZM~pEPQ-dKv4i1P#7FIwZGtFkBCNj<=Rr>NWk4pxW-kE{o;?RziAR25QU%Y=h$s+k;v7%0`Veb7h!}+q$4o8+(wtUv#SJFN*%bK$<}7;n$=DUDM@IY9kmC+m<W9p3LO*n2tj5K#<}~gXp=c(b)!1__momr~VJooSzXx;-#m4g_DhwvvGXapUiG}3YDgO=bDcDNLlLO}keUL!j8H7s|MKrj;id$b+xYaQq8RFG0UgY?fv>1pXT4uiv)Dm}!V<RmA)OAg@lKv7%B=9{9(=~0U48o>BC7E?iRMpz%?rJv<_C%?Z<M^+H5U7=j@57TPR#xgrL4p*wbfydzY-}ENEsfEhGj&<zrF^X?!eyH@!Z9QuSis1O2TS)JHGyjVF|axGPvHH)>Zp5G&ymZGlB5UJ%IA*Xg(y!HDXKB#f^ZbK>WbE>Lsb%rIKa2D>ZX7ovgT$a^yAfhRg(DraZZ?=qn43G*Pg^@|JmWgwn}+)2U2Ks8Ly5@du;WlUvh0jYtxTGFjIuaB7H*282C|5L&M>~=lV6*BSNQJ6^?_i_W$D}>6wavf?G#fUxkp<E+mMXShOIuF3+0>q1iZbYTkhR5jcklXY;+iU?pacsXCWHD^5OdZh)Iao75Idj6Q=c51;zliOl2<OqF2ch3R7iKWVQ6;Ej(sI~X@QO9r1R725WLMyKKpp`lOVI&)X>6#$-*2!c3ZFV+U{Iv3v)|JFv8>#b@M=i&Y25`7>YK1JU$<kf9l-@cRbcXu0`-i~X`%~GZJmAxW`je}AW95LN2Yy`p}xtPjHM|Ma-SNgj}9=ceO!|<n&CO&;_L;+k&18GHXO9alQOJ6_&6XhZe$5$WU3`y&|H@L0HmzP|YwJvSzoi*LWC(|CA=lZQF&yhQ<AR{g*9GU+xO+GB_=jg8m9lqnrusppc)`_wZ1baCak07GS{13w(Hlw&5Rv<DAG-p8uO~8!6bB6#29tAGPs-p=onQU{_Qi54S31yNesw8yhcSwUYpOr!`-_u9go~>Ra5e;t=B)KQPjstayz_8>MpH#PSkYr5_@x$ohc_@NPvq<sfmaO3Gi|UQ(i3maAO+rkoQ1y~byj0FRTBv@GsvWNST@jMH3J7mlo?nTS?80Ro^P+@c!$aSumEs}Ok<)&gC=+6s>~2%c+|r|@!F+Y3F09te_nH04*<K1b(%b)(_VRF4KTCue;^VsM%^=%5ydqv%B;&*#QuLr`%!)|S*mf7hcY}+b;pr|5YM|`P!JhJ6rq0AECUBv&Iz;991c`)^b=Ju>IEyMBeE{=h2}L)rgPv_0X=5h@lI@{lxux~?bXW$B4Q&5l!~93v$umvIBhlKeSneC~EuFzt)F%h~a2V;~sOpfCi-{$5sxH-ldF)@n;DJR#0n|h`-g(%AU2zYh`rJqC+d44U+GTnbyfH0vC4Uv{DHl1h&_Ng7*KzX7r%GTVX6GJfYPAhIHEB4q=+aj#JRYx<IVODhMwG}G&<=QFG@T3-;<52H3#aGDDvMU>_nZ%!suHQ^B%9oN4l$*#JQ>v*Il}7|W1u-nxByV<;Aq^_0GgRs%%RB+CfCUZlKICw4S{WxJ+KU2!m3J$D&*mah5dgmIvY!-gy3{!>wF%;25}Cdfjy(3G3YHc?_Xt0iDdI{rSwj45+N-4AA$u99%C`3UbdlE`)s1IOL>V>91cwpp?I2`X((7RyB@$AlifS#;Bj^do_Y^6|9`#rOpigShx?{pl2via4(u+>b^tiR$^@yTDQTVU=!FIoeSma{dGk9vuo0sBYj8N#b$D;2A=KGDGb^Np`+He=N(@vL@qtLjpFa*TsoVXd53!cV%SR<{`^8LD{irHjAz39jN+}#hg~k$(sWHWcKc>*zqe(KLo+&m;TFr!M^hBT2q6Nlf6(E2k-4^*Ms3}NnTr&jg7vJ_C-D-VA1xGT9{eBtCoN~hiSFKqrtJ!D1grV%}oe*~Mh)s*0((2$j;oxd}L@c?tQGg+lx?mO}=0%JVr2&C`H`HBDT7p&P9`ff6XXZrqOMwvDT=@2o$ccO8X3zfpB_%d3#2RZZVgBF9(5g}kr>degeDtpp&kN~!BBy)kdXO4oE*Q&2D%9#+H(lT6ONV#@0!kU*tcF-bH|9l_NcQy1#h4u{SKV^vkm;;Bboeu5mGEv~|CQuhlB*z*+d5>zDS|@eM4*8$b5~al1?DPL_f{4bm$(J&23r~7%FJ4%qsq?=i7d>Q=B%EKdWIl3$p8^VAr^Va={k72E-Rc5n2<?V#OpkQB3<9UBfv$iDR2jm{Ho59g=22O4WLkpY$K&u??zv+{KY`YJ*`)+iPi*vb*yF*b3N}>K`HY!hf{ghE7h;nNVY>6Af#Km+>xo;nmf2Y#4h~9{PgDoC8+%7f~1kZAS|;Ub}g$ZrI>Y%-l$1s?S^@mm1V&+5@CN_*0bO5G2Iopzp`p>*2{_=!g}?%-Q!a#6$3mitY`v?4l@CrVkZ62o-k7|j-EFxAG6!zT4>c+-6SMe-fZ+l{J;oHNuIu673AT?VSUPV0jAjQ)2lWZjDi~oxrRa{`s7=9&)SQaWWf52cZOSRLo%^LGXRN4MNd`}kc0hcM_Xb-dn#5YKAM;|PKOP(=BJR5il!Y`lT`xVYDvC-rP#{ia$JDe%EFD|JN-R$&M&E3;G5%3s;14o*!Fu~6c9ljY99&C1*K*v&%eN>3bR`5wd|cQ)E{Zu2WHoKpFCu=OD_B$Z}mhoqjBJlC>IzV0*|-9#u)VH5#a<6g<pU+m=L{IPLGAA?ef`umg#xpmR;ZHj3aF8;>qO|YB&2#<3HBH;StrBlR>oJ!pFBqe7eBGsjL}-uxcvO<Zsj0;qYjw?YJj#eGl&P8d=XAec(g{z9o#CVXj)lm?r;v#tMb0jGW3r$eeXpsp0VG8ltnQ1*6sD?UwnE2hIHSR2@<0t5D9>4b=9!gm0NVLg?*j3lV1R+ko&gN`5neP5Czsi$Hso@c7h-Z$y~yvM$Xpue@YooWWoCeTLUhz$cqRyI>4mR4<{wKUm8V+Sa4XH3BzSOAV*)`wPdty6=1P^vkdI1klx9ohTXEbP0ne#*C5`Q8f(v7A9OyWt@dyKR&3=-^cT=OBWq||K_Icee(VldJFF0c_&8}qPg8E;%GK)KG4JicL4vh`zo0!merNe-@dRmpr!nSR!@2x>`>9qn;&Uw#KqP01>Qtrrt*F4?ZSz4<E!NaQx6a;f0>00zOd@^FOxy-lULjTE$KoM?qUwGr|qVJR=?8<Rb2<Nkd(#0$cFezm%5tI0F-3vBPdP8y0P2(uc=$CKC*}JkK3F10dfY-Y@K$;MU;JY`X&mXeTHu5y^TyZDVQdd`whrxYRe7AL8js(&4Ji|82@)cv&1c;QqBXN`%h8~>{k*<Cz0UpNum48_1eD!0aw|*9R@yzp2s4gKtP*`Qc4VWZz<T&Llv_X2eA<ac5f&h*CrU63Fz}cgw`Gox)}(<VQM7d$a`dv0AXJZg{ja$hK5c2kMj!qs%%AdiPaIZ-NsyM)0uADyK|w`c0O_`7?&1ThqZ{qSuYCbN?>2%lTN%5edV3i3BkqBawokgDPd;=d*VwZm0EvCKsDZR7g|fH1Konqd!Kg0AiUKwr)}?Dl2s^*RY?S`*rlopWw|ghTBJgo%uVyHt8qFbNic_h=?Y@TWj~U(h-zBXM-e&XS4Vr>flqbuAch2Lmo(FyeiX`z)uEGx%8U!%p*yH^{t!I?mX})y2$ZN=z)7b$#r&`{w*e2TiMt-9N+ju=XDuQaorjE%D;p48PDNn**4LJI9v-!b+Cu<y)Kc3h;hJ#(#ahva{g*BEEo8yMY`2Tf+evDCcrJ+y@5KI+INKA>N<0dapBr^dBn2&^VPVQlm{SEc$y4Ma^|LSB=h%3)8@|us5y_$9(Cw`r-r>IP{^t~2Iem+4qJb}hPdgqa`zTOfr043W#HZP~Nnm)+aPVy_w~;j7;q?w&_GS1tla@>t=GP?UL>Frf-)a)7LS-((-=z1LXgxDz4AnDV^1|?;Ijru4Rys0u#fP}9rEjQW)X-uvTr6u--*1C_f?2$EQwT7R(n8z8T4G-ZGa^Q5R1C!<bifVaKuXb>FiDd%EE0yIak!-fFYUK7-N33;sJi(-UJ<s)xzLPEpMY@LqaQ?EDccD+*+`MhMw+H_Jgvl5laZk0>a8R6>WY^1IC;11N}Eh)Mp&Hz**PXzGJA3>OG;rRa?jJQM`;rp3G_>7H-R3y>3m1Q4{h?0Bks7XF4m@lb52}WE}kw9EjvJiu(uB)yk0b`?Gl&Rmr3}tjp_uc`4jCxwUB?(IoOA}U|@*$ESqNGB??ra<dRm9+qNB8CkBrI%;NlRicFPAGaj86vlXR!DgTP)O?9jGnWZTM^k+he#MWbic^K^9gzW+wgt;d;QvYU+ok2K~ArXHS#jX>NZ2zLZkwCs6wQO)N5`p#_G-jgcqFNs1F33O~ekhWcxc;XeH`_(1sxCYAHsYPbQ3G&!9pOR1hfFyz8dx#Ff+b_B^ft2(YQ7+03(>WS!}J8I$6*3LYWFuo3KnMncp|-t+$-Nbsadw(jSg;a{L>x7U7=}nHp7|iKb&)G7A1!$pxzLe9`jK{eyDTB<qG^!>z_{0987cvz-+1L?V(Dg9gW#|ZUumnNGBdscs^Z<jtW2Xs0h_Tqsg~rDcBDQCL_`F#W#`ZVQur8p@rG{wLj(1WBADqfFSLKJ(0!W$loS7WNVkfW8a&Q@$JsUbtW_cTn?<{I-_n_#+p2Yc3oQ3@MOkx5}7B4bVB&KCiDbR5tN4iVQ&0aR#;)}*#x|B!RjxmeuO&*?NHCX2I_dkQ{xx7zy9%iyXSZX=(Q>^{w`D+Z+Y-O&7LYedr%3Y0FLmUtZgshADuG*ku!uI9g#(8%fev|ZVEzX<v3eSdi+;tOeh+4X)h6rU#Sj(YA9ljdu$<SAY(q|dSV~JzFLh(u;qak15`ut@R3f)%9e{bNyRg>d)R8pX-r?4n<`V~w-#Z=5Q-1hJTJ{dp|C(FP%RrB$UIIkN~@jFD|MIM*Uu(mRt;#wZ#tO3(+T@uOESt%@$87rIb~|LxK_l))h-A(l3Xg{L7~_j`e?|^U-6^c@$GrB;_Yh$9ISaBoYOrjiqD$Jb$t2;zEpt5`tp!Tf<m{6i;s?!yHlJh$<8NW&{dgqFBZTlL;KnA5!f^>RXUO|jy)E`bva1DngT9x&ILxWPERE+*bC~EyT-l#I83d}rC;*rAmPVC7|)Jg&-Y|s{mGs_6@dUM^_VNVN+lS){Q<w(&ylKUL@bW`o=L$|m>18nHs?r~rxB5D)ME?|VCLieMei-r)u?A@YKTA9DCdOE#uYLm#n~6Mm>blzGBqE<f8#JhrMRlC4&O{KrScJFYFV~&wTJkH#My@MZIa9i6dc6inrVb%wha{MHo}-f&6Ma>p%!)Fdig6NdjH32-*zg?V`X7a`ZPe@5CO~p6SYxPiAHu>Xi+@QgSC5~M^VzhfhM&6cb2(S**&t||0Oc!#u-KyE29D1=o7S9RkoZ1mB*?zimAxtcMjfqgN>7<VsNhLgthvLCfP0Uk0Zm7Y#VJR+Oy@{xc1+uQV0eN!qS60oYHmr6C~QaZ~Ia2qi5`&Ww=7J46|+wv{(Z9rAjX_!5b0_mfmm2DvEoC1D#yldGENl>~f)Cj|K6yCa{0rfAew#H{i<TP3&c%n;Qzlm!Z#L#3x%r#+R4IX?;jAkl+*~a*|~8U<8#Re8lm3a1^qY=gvQHmrI~&H~&kF;GN4>oSSEik$Y^Do8FsZ_kDrGz=MgN@JS5=8vG9BXj4|BU1)b_W2=wgmIKzkrD>n$sK@5a<pV+hD@C+g1jn1tp=qUvz)YwItsho|2x$%`Qy9mb2`$19x!NpAtX>87zFyWsluqH0!xs(@gBc^$A+oR<F?>_>N3hQ(_D7nBgR9H)9tAnu!7!;vqlkh3`T!^!$UBGPIKI16b{$)e)9@z2Z0uME4!huaZwo8+@b$`|03{O_lVHX7A75^eNBRosZ=OA4iNEePLOw7;;DNx{<Fnb(EDkyF_&YW**-RrfC{+B2U5`u4ttCIB@Ba8AxgFph7{O}1;ZVtxIID8Lb`eX!rQzD9yw@MwhJ2fZRdLhvc@tWrj*k=?or_xq<K~iSAyCsEXaggx41rDOnX1@brK2lW_=Ukrqfx2}Y5Xna%hZB5K*ujLv(d?C@?RU%LY2<H|Jf$e&kdc+CeGn#rFZ*dd@AT@^SeOd5Cz3Qk;#t18!n%5(?hkSUJlg@zX(uPdm`f|P+<Cs8Ck6>eEySvh1D);I~->ZbTL&R(K2l}YOqxzsq)^u*`<upBxw&fqE*&m5HKbn_U~n=jMI*=@CmqZrmKTp*OJrK)#$nT_v3)~awx_-ije7yS#X2#cRE5-arySjg3WX<nE-un;N{SqKl>yOJVVh)$a~VUDDkcCj9FWN%}6RGE+tc+8`ak|*?4Pdn|rRlM3dqRu_RMWDK1f#fhk(3bXzhO#JTIoMGj38#vEY8zj1K}2npa^p7sQz17x>HyIjD!F@iSGL=oz|9xmbdkq$JukDS!<W59Nm4x()6#2eNf!ic&G=A}XtcGlu!@E<<^1k#pIba4bA<-iEY<bbV)E5{m)ae1cjc7KCn*JVw+!2jGY62h=E`5!e|^gNjRv2Ek2I3-nHutDSiEv7AfT6d%0wx&!hu^fL5By;&lcw^2(8?i5qCmK-Ru>~RzsiH=7Y%DcYKCb2o<GSr<F<icoh`&3asJ7{pR8=n>bfAhZsPQ(^=V+-^ny6%i<<A2~3mZbLV?MEmOPR2NN69veNhP=kFHcU|(jI`iB?%e!qlI3H`}yP|h=bKvpc&#;{fJhGZ?aEHx_P=fPty7>_eAKIxZjWP6}}du0U9`Yuz_4e@>z#f@&l+2bjK!^IA)rCaGq$|Guh*2L<$C+kaeW&i*8J#HeTU953F0(z4)3W9S|A3j&ZJSz>RzBmBf6l*Mlvbv09O%bdIZ<BT3TPKfT4*b5LhTrB9)@NqbRxSOe9>30PFQq&sTh_3=|!XdZ%E_pjoHZvCl=M*n?_tL?D|8M?HNlHcN3K3QEB3NS^5q?EXj_hAV1R&xFvkJor{Nqjq6DsxkVA)G$Y9d<ly1SY|PT7`a6WlZ(Qw<G$S3}mYfsAok=zn$72stLhxa@i5YC{m6T)cL>6<}}iD#+qc-Q;F4-t4C2Bsnaz`09tah`B6|wtdKPLQU2=jZ-akZTtB+l|4{>|)gVW_c^&YHyu^{ahypFU6Ed{3G7(vo_`gTg{psgsp`Z+dewI<6K?ugp)WZ|b2hbZow35P6;f$rrACvB&oApHB1LBX2ENq+dP5geT=$H2D@tN*08=Sjcs+GN1+%B_!XMss92Vx+LVSa;oPX@rFt_yng*Jz0d&3FY$J<eGA3B)QO<iP@2XzB~KDa=zuVLJ-}QmqSMZMNJ(8uz7HmKV?m+*W4+U5ts7owt1LMD?dcj9fn~m6PXGqzS8rC62t~hfK8j6qTxJ)@x=l0)XeD($A$$O0Z<{O)3~ewGi_WVLbsbSj2b6T(?szSM&cdWAs>pM1dpmY@j7+D-jS8pTx)Ul5u`fra)$$&Vy5px3SeIV)%r>9GMxvUY0ZIYUVhZRgGjVdTK2%6mEg4uQ%O#Q5A{r7;9|WU|oGW>+*;?VB5{!y7V6_z}_Q8?}WnZg)OYUKLoOwBfz-+w{x-scPo*y?ckKm&*$M29cnRWX?QVl`@12&#1QhxZsZW(F%I!06Z?p#Cn}bNTuf`oDbLt&_Q<ouvJcz{?+_ofAiH$SD%5x~vI26`Y()IBJ>#3V`3Wr#65^$x=HXOGDXs$Ks*z!4*XzhY9(C+>!_Sn2^!j6-fM;M`8?DNWld~(VkIP90yMmC8)$Z6QJ8YCCP=Sbg^bnxp5X%`W7~ZKu6P_Ik<0C^AiBNuK8?jRsmreSLK)?QUqBc_*b;SY5yqrK$?5i=KH#fyO%^V-^4olSGdm<RuLD;Uyu9_xV&=_W~S-1y1Oa==%%VfI(8RBOT=x&9z*9-C*W+Os)Ay3K;IZ#T+%P6tEVpf??dC7gc<Zm1)xhmsQDMSi|jhv|x-6&H>(HNqBCX>1D4ivd-d0Dr}8Go0RhzJ>dv%nwSB<$^mS|I`i@y<K3*t<Fpk9`e;TLvYtGaF%4>ka!%3@YeRI6g|M1cwotB_<rbmXNv4dxC>z8Vc`<>+3(?_V#)^vY<yJH$L}Q|J*~cXS31LC6&X2r_j+^hQS7ZT5zZK>Jby}U)zS!b_=I~lXjE#wpOzRJid?yZJk_wm!DaeB&2T;&cA<U`7@|aeA%V|Ae4uK9lI*cs1F<1{|Fm4?RH+J5p=$W%;9|HaD)G<2RADIzL1LOO)9GEty=*?aY|zEdFVB~N9orT-rER8=E7b2*iUv-Md4~|{NKnnpj{Scz+2~o%U2C$Q&(eO2+R{!z)O3y&0cFtk9nhA6db*nzK$S^EMff^>h+Sj^!jf^-+`52u;(Nquto~IC0XQ~ng(d$UYCDRVA$08pV;$dblm^+_{;m2Zc;4aduYbI*#<%%)=y&u;#ACR;~Yy06W$m;<YQBNZaye9|HilcOlg#4_Zm0doi?uDYv3<y;wO629~<eo7tesX=o&do=w^8i<XW<Wnz()()4zj;nn$_c#lXF}>TmC4v^^eAv3v}sH@6#{F!ZUNB>f4W7kct?HZO-bW2=}|zUik~p`>+sIil#5EP}S3htM-%XEHC-@lHOfc3{a;o~JqHTCjwvo^!0p652*JhF8?JbHEM<M3x+eq<SP?=i%NY#GRP3sxU__Eu+LEu5?74`CTGXNmQLkSekZfw6xg5S`ezBtgcORlBO(qXDiyXMHs0z7JPVUHF8dW6paPHS2pAfa{8B^2_^p_fHP%q4Md8-5o5EU!Q9w^R%AvDSlkB}i@=v!aDfJ1MJxHO<%sn99)P3XZO*yMjn?-ZqGhrtR51!4k`@@TQWuf3EGb$1m*i%*B@n`2R>36m2d9taiC_>Rmy2F{P(-g=e>BjA)P-artqZs(LB*HiXXemuuLV222cQ#<7S4{bOrXyMclPNi_Dj4$N(pmU(H|wr0Q(Rf6H4*Mq>aE#7)<$du2lSI)V3UFEsop^%Fq(DphFb^FErT^d@k{*YZK44CkfY)wqW^li(3#N46U9x2{{!CcdvKi%M1oSM3BG<`-h&zWp9N?3I3A27&zR2^8vL;-5RcJAzsbWFg#tjRN57&DKLotZX=jM@a!6o_Dv<Wi#$%OC&OJzZFnr~%HIlG&5Fx#iR1pxB{eXF;KauMHe9YmA`sr%K)h+~6DsLq{U_=Hv%WT9`XXn;Z;~M!7W=Iq9d1$}F`1;PBDT>^tv?cVU&;;?E!axIU;e#gG#FNe*$4{@JVKb=y4HSpkwIh4CMw-6u>cZ=@Rw-cO#{09$(=+ehGnZ#NPbTVtbMRd9u2j^X=BIw@0da%mnr0;)ZBl-q)XZNQHub4o|-c4^#}W8w*&98cgL9S^Lo~a@Y7z=Luwv>WKvt2-vAtF$8%$#MS-3QZbbNJd{{VnV63G<N+eVlGL;l*Qz;GY{VD{SDdD7x98)DP2Z$;p=^AFr=ujSToWy@>!|7LWFUW+i<_h*9g-(Ze4(wTVD>3}rM2;$)rDiRz^}zzz=e)39K|v=dB`WZ|_bF%Z!mgX}pz>4jqMQ5x*^0nqHQZ8fo8^@;>p!*{g!eBm$bl1EC{)5JYz%fSu=N;y^0+RtrMQwmT@AHr7=96Le9k{Od?V2CVQ`juh#mL~k3uj$z*q$oAP)ntzz?Zc1z<iZDf@!7e)`=+B9ix=Ch#`&SB|OL@<1Ff5vmQ6_`{V5aN(7pPo}lYh%(lF<%fc<M=h1lc?4*NQy~6l4}5_OuE)E#f6;I;$p!_I4U0uVP(A?gkZg5SuMfB<j*14ty%QiPJ@Pq|;!KHdQs*$nDZ4cq(uvQA^;ksZT9vOVC~I+IP?Jcs_B&1c(d;}a<X);(*kJ@fY#5JqaPTvF%2b8UkdR%56jPO_wt)ev35}xEz_c><0{_Uv)Rh{LM9zitAO5p;br<CpzQK(Wb4Gr=1hZXnE|BgB4OG3+nymzO>exd-3q=n1Q+Hn-V+sZ720l@ysW8QJ?12Gz8@x5xwkTa8uc5Z5p)hlz7#tTF6^GMs$0td{XJHuRvvYb6L?0ErWKjU!<~QuNZc1x7-!bq}fvb0<H`IAjk_7Hdu1|%1T#NggM=VuhF*SJSz{{GT4CTQ^$AwWNCL4$2Bb8+~3jh)wC2FNLN^EI(mJCz|;=;rdD17VUpG;7i0n0|Hf{hNi;%&~wEoFSx_>@NK54(%zRUgQYtO5C}kaSgm4dR2>mjqClc+)=Gf|5Lc&nFIgXU?P4n*?PI5sS8^!ke>Z%d`a0bWK}@s%pXu6rGPbNN6r^a=&or7Qg~OnpU}cyPD-%0&#cnm7jsd8qqct5I~7eAyOcfl;{xOZ^l`QII18F4;+7DYTXxPih!<{ue?j?HY5`!GW<nVX(te8=G*y*wB;Uuga%}^lo-LrFr{}R7>4a_Tg&huzyq(WDpktIlHr`h!+K%EB(H?!3#@}>3wKDY4Q-NGxhwx-JACR=COFQpXV??~xXrq$$K-8N*5UiJ{=XUUP293OezHKON9riBk`#lhH?f=cTPp=~mw1NpL0f<^a<YWE=7WigIFFrihlp_*pm?6-e_A?b>VY=KF?U2}Qr+N`#!kIA^`Jf_Q8@YeFhH<C3U`@fD5#rUE8sJXd)?{PV8GGmIv9*k`hy`2f%JXv=xdLX+tWL{uOfM}OgSJWqHig1;u?pVL{Cmsk5G+r8f7!wTxN->A;m)g<2LvP6ml%C3K3X7zbG*yuGzL{ZfS#~i9}770J>+X7GHv2cui$pC!5SQ53d2xWR!X`O8wYzN%Duvv4qIAvI8mNI|Xnb#nIH==cW|7ZT(z8sP{%ptxOg35*Qv-$rrM7PvEmNGf;LbJ$|Do3_Z$Lkh`)&kY*1_QP588-zy*vT#m9l8)}-7X!k90CLo61)ZN^Qb@GU=-zqG?Wh)52Yo%=GAxV@h5IMw~Hfh&&6p<=C%2!BP$=HR=CD;S4b=SGTP4O{_vivk@mKsNkI6y0yS0sI{9a+QmT(^0d8XC!EvOQyFc?P-oW{W@R4gR!Hr0pzU<OSd+9$;ZI+h-lEt2=5u&mjb|%sS{Y767@R#k<ka?$Om(D+8;o1nLCq8a4CVwv}<fK06u&guKw~tqu?0lP?C&QJB~QRRzCO%}?(ned!oSfo#qdjSfg$9pZ9PRV3!yO>l_Un9mNSW2g|bD+-*`WXNH!HhE`xL<c{Wq=^#;^oLV{B&V32BDHi9OXxUmh@A_`xKf?Z^bHg!*<t_&aWP=v1wut9EtH&PK=L$8K6Pr~H}PLHMFn+t!Bq+dfWvzRL{#nnK~K3T-zs%2bG&xZ@a+-HnXI~cmq{%9_f~2VT;gP*#zG2<?=DZ3QjOuMt;s=Rz>fo^-8AAu1q@GsWab2lXj=vuiOE|#e?hk&Mvr=XG$Jq{>pREJG&4TxBh79sJJ{)B|HmIBeo9rma0I^Sb!mdQLcAOogczQAR2wL+TEIqjv|ji!cmXUn1nLRNFF^oHX4M9qtLppn|6RNP-U0yD9B0DE`BmSq?uOM=`k~oovV2+?BiG!A8Mx1lsFS6Yy;HKKq)jPx5&r*Q`hO+n0`>yq0#Z{o4mb-g8?9G3)=CD02dP#Qt61_tfdE)~7)f9FQN{;PR2l8J&4gpn8%%3oHeAO!|DsweZe!H8Q@LXh0BPqkZfRBQlWc#<4(oK}C7o|WI@{Xmq6%9JuK{X**6VQWeLA`ON=gd5+NDU-lI#I#c5NMl+MkoNO8ES8u28BMv8ehqRzsZ00MY1;uO<&&K^9+Ol}sg5K^0!d5(r3c0GKjU4A!~-IoaE$e^f^4-_<OQm_b}0Bo11OhXdFkfDE-ge<wh9P%u|$%P+3(C;hWKwH{I_tzHJ1s>MF|f4rw9UEMbFEActzUCYL|9&;mOU`z=lV1T&w)sV7zTGV!AXp6h^8T&RdrIbg~8_T%x9bcmrMpC{C5zRA6`yFoUpM!bW@Gf__vD-``haIS&%Sfb&XkI_8dKOL;D`R75z1Bn=3XK;!FKrHm-$~>N`|OGmBO60CEXAR~5^rYRF*_y?d*NmNC?B(YmikN!KaDA5D_f1=DQQ!`9<!9;JlSa4!&B><{G*sRqB5bBk<eH?L>NRGRBj#Kh&qx^ojTK_t>aic_*6%Xh;QNZ5Q!Y>!uyOiW5g7cc0j+jeV9k?N}T-@^cu~|cQMBKO%9*3g_2W0cVw;_)qT7+`l{&*j?3p|W0#-zLiSV>NRaBANT8`(L#$(MC2d?^wL3U8M3W*oa0Cnok;CPqCPG6|ovHKTWhmjG4+Vl01d{M!A_#BezTrYI0%x&QYOPS%G*4GM%tjY^+{Im7B9^0@Vv|}=NH0>9^}>32t%&#CT^^sC51+R8%X>QY>Vfc#VnlnB5JoFvSt}UztfCl0(SPn!+#T4n4vfKMcxuJKz*LKkc$^hAPsQAYJ(atNxOm=zbWX>GH$=ThJsy=>`Fx^QOlYh+D|uqVvS<ZG0|yB04)Q^e9*Fq1gP&0<*eU6^_rBW+TSZxX_a0lBYlZia+InCiyyOhCXIt+xwv_baw?D%_=oNv)mONU<zpST!Nu&Z9x!|J{PWOi0{a(sPACUQ=ke0}6M&w&<!FWY1YCYsjDW%VUGxDJQ{W^YI@R}1M86em7aJO2<W_ZvD?Y|<GA0x1zM<{8GFY@S7K{PsS_}~Y85C(=w_@J-8tblnuAkNnU6#+b&Dz*DmJD<J*4YP)sB~626>S^LSWh|9#O})FUYU)NvTWZREIo8&-jTU3myIR&fJ3L~PmH*a*E<TGfySO1*`IpMoGT}s+-g*(wDwJtl&l~G9&ylH<0(PSLA&PtvG!zZ0ga}iwt*kb8%vFkuTMDO&FM?H6P7$V!)Z19YIfy-g>XW#mg+<l&y;jkrvR}F5owwt|gsZ$*A0~FTZ*c62$yCsak<=+_!WPC{!CO(GsAbesfMZufvCn;|7R!Y1O7J-bIY0{_5N~6bn>m+<2nteiIL|4HJ&)rXD@|*saZo&b3)X9(uCxGOSa%0-#5!#RUPd*bw?2hE&S~NX%;vsk$J(i#rI?~1=N14Ah`<Da#;bf~0`3w=<r>{}DwIp!3R4t)UKv#?Cj!i&RJMKIqbGkP9PmU`2)U({Q6Mi<C=MjC)Dz^3sYU6<a$-)@`lhX*kjXGpf1x-OD5f6$`Mv=Hi6=2dFxBcRg=++z3Y$9O42xj&^!b9lp1h=uytE}1^Li4b+KP8EtZI3|Xh|0s*1s5bEFGij$CX@%ZYgbyDHfjKeQ9CcW+)obB{o&&oj@&UsUcD!kHSz)2Os#oPge}Z<SeX>;wB4L=}G0nS>wX0M3n0}$9kNL>h)qf&U#e#z<~hsd||6k3v!775a7fBaSWVcg7ARBLlD962C(c$b0R?$v2G;rFCJj869yoGp#cOA41j7oDVXrzF~748zE-26aiOiGud}He)_HE?P&A`u54B1RgP|^ULF8b8ad4;`kAx^2&!LFrU1*r<9E+y9&w(NA=RF>Hk4K?wYO<<zHvwzhEmVg$JUC)JMq6-93=b-K>~+ES`Mgo5b`nT%`q_Pado%F<L-_f8rV6A}Ev#zBRw1r-|GQsv@2Y;-qFaTluJ<Z9ZzP|G*;$1IVXcV#P{S3K)_V<@oBv++sC}yFHDBYodk~R&I<5GOx8uU4@#U9$s@?Xs(w#&#S+&a~W8TW5NtH!gcHydZO*AhY&no9t=wED$X_mI{-HLA+vzoM3^=|rg{i{%6ngJ@-B<UKIKO22<1*#rq-PY!uW*n<r=T14@v`|?tw{KMqgvr3hBDvL^4qdx*tx<=Ibr-sxRc3Oyjc#Wq<JiS$yD!6BsA4{w2S6+F@`5I~RI7asiz=;%afmx(+Rtc>i8h<ppn>8*K|uip1qIZ@f%pC{=VvTwJ@@(CCH(uV3?c;BOnO${z<Mh1WW8wOR}r`&mcozkFCIDPoMJVB`&#CvNgqo3?ibY#R@DX5YsSwv9WIrZ^fyh*KCLuK)AadBmpWC31uT(BsC?-^TYbf^<-+%VRnl_5j#7|hNlCUQVXv!g7uL$LK&q2BVfKlnPVpP4ta>Qezn>afD;ES{YN>sqnb5MCICTfGt@_zWObmlzRq8pXCm}^dO?i{vSlwJ}eE?}93m)8T8cb*&8U-8(-UAB*41+{cB^YW7z=|#5z$D{;Bu|no4jyPIOc){%-c6=jOibJMD~6YDy=uW@7`AX_u}H77?Cs*XFsKaJha&lt?zk`tw@SrbrLV!O!GG(;x_-e_p$$P$sGy*5LUjbMD0}wLhE{}-QVs?FhJ9Ud!YQS@OXAP|7~7@vC?Sx-j+Egc|1QWCua408-jc$<eo7>TL`h%sXN;2eHRDs-e@!Zh$bLX*TaibMMERigECvYtzN{D@ly<x%?h2e*4WWHKtZ2#k*3&mT0_8(_Ngj}CS^pQE?X#bh5=ewoUi7D5KVyW>b|_(p*F(V-4g(=Etz)=n>l?5YiDX>zm&+&itJHd!k|G>eV4CBvDlRVG)S<7#%{|`n5H|=Bgo}V+5l7x_%^gR`HUxmc;8;=GbQ^~V1A+n}lHg55fq>wTjg8LZxngrIHfpTg#Re!AAhS?D%i}dg$K~!tzaBaWs$)0Yaw3bVCCCC~F&+JWYHG)=-J8xA51@daKCkB%tY=Nn^DMobdVKJD+h8SEB5RJhJmJME(5rAWvvh6$)8z}(5o)XBg*7V@C5X?Zsv=PsEx3+Gk!!6`o*s{9KIrhwpLOHK1$#2`nDdfEjyxRHDoOYzw1ssG<xxfscqw?Pq$YS_FqqGFyhJ;>-Ln3z7@x|Q?j2v;$n^Rt-7hLFD511wgb+$<y|nz=k8~>w)_`DadCNWWzjkrg^E}Y%qPEaJN0u%`Lm|49KRUeJ!2v=*K)3~CwENM0wofb02r2tgeSrxB89=~BCXL?25In847Mlk=5=i36n*fRez{5m(peXhbNlR700oxdb%cN#_SjKCreo}4Am`GIBQmb{1Vrt=N((1y;0m6H3p=L~$L8dt|1s=fM(BOf1FnMDQ684tsc;X<#*HKA&6ZY9$d^S~@{AA)L%N&=Xi2I$C9Imd_=UJ;!D78|78O(WtGx>NT{Mm_!QH5GJ8h81Ii_aJS$}Lad&0ThzpM8Ra*7F&+MZH~k-c1^zPiV<`{hZM8J88!Ew&MO;q$NEzz4Qg+g=OKQUS0!B4v<xf>IOm%uuz<V5beB%1QIH4Lm?KLba=nAapeW+zE>W^G6vJ6N&und+l~(3N`J4!348v}D4khG3Vr*jI-R=cE|Ip47l}sS0&D#1iyv46^K9(bAc56bHk-|6gTYKxHk%kJUp~?O6CU5CKLAn+8K1xP=C|deeK;#DfJY7J*^#~_WQh<)YQxN6A*-&JKmtPvml8FhK-RKF{ngi4jq$%uPr;EX+N`Ls9DD(=6s&|ex~TyGAV{M?03042N#yZpG?b)q94O)kFFZg%J#NUMQ^*d2+ZXADO0HdAq3%Zw5Sk_5BB{vSPNM=X6f<TB@QF9kD*SN`A-3gV;@`jvY#$A*71;4n)tFN^9l%U%y~^|~GFu!PT3|xML&x!}Q<2wq{<N7vF@nfS%Kx{*FwXX+O;_edZwb(0D=B)Kgt;0!M&R?>Vq*)}!zhak{0{X*b03xg<0Av6JVOsI2tC;X!K;L`mSpv|l-!D4XrvOq_%EJKTl(esLu4Q@at;l=K<X31uZND?{#io@1f&TM$l0oJ%pD%e*v}|W8G2<AJr?3kr>sH<D4L?J`~Yk_dG54m27#!ji00-K{Amx3?~$q~*u?Sx+Jr8gY154eW~^4mqis6sWILP=N!!-4d6@DQbWzy?-G{=E&at28aCOJifcmTT!M*N%=?Hro5U%UicTn6GTY@bNdp-V=q-sQ70Fidq%r7XR4AXdv+7bD+aLW;-UXzn4&T_(M=4K(mYPN9Kh?hkHsSLEs@>xh?PInRQhGL5k?pRZUTqRR$Y0r{Loy%V+0I%v1rWB?D4BsAYq4Xxh6HVKFE$o+UvIn{(gmehzB75hCTlB7YDi!@)dYIS5=~0K&OY7NE!EGUb#bN5o6{c(7zGb154f$2zS?B(8oSpx-j&ldWIBzmXh!Wy9S1u&rFq%+S2{A9gO@`AGGCox_tR?XD^2&4h<(R-~x7|E<vG(*lu>>C`j>a(`-i@4xFQvH>sQ@Icx=m2T)xZaIq_v5owTEObK{^~=pSQ{@ZjCWSg6J~DTTez$b}Lg28Vm(M-`lzQzz~|n^CLC<M34(M(A`Ab*a${wvu`~KUqM@BemVJ6P@XQ<=_X{PMYs7=r5kn7q-o}xy{M<)Ey@kAkt%25u*huD?|D^&9Y46vo8|Qh>4AYJ^bn-2ZciV~AA1rX^E3P$1o<|?06FYlqh&DgnFA&g>_w6%4)dKW)<Ew${So6U)E0{^-jqD{?C9>meuOK;t|{lVYWL`9n(>|n>})`P4y<u>QHMI140MJ0-komKR7-L&+z4)%lp2kBd6<lIKcllqE#@aoM-C8DS5Jb5nJbAiP)C~P6ov%$f4Pas6uhCslFuCUKAbFGfKGVaA15zDcPECzv6zIK^}Q?ggQc5TI*($U=t6Xkzj)xVmkN`xF&%!lj;2h)5utW-<|0CBAxiAZV!6|4YQTzuB$@!JIKoT7fAH{upCJe`fG8YGj~<u990<YY?P7r2kO#R7haG~eW7s7}H<^i(oDpi*3y2T0M@O%MB=&H^LQSm<B6B<@Yn`;m+`XNeVs>#hDohay%slLx&y(YHU`gXJ$y=LTD^8v<TyX@hfJ*s{aGN3{;JL-aNg;{~8D#kCGsb(sDg7XCCdGufpjn3W_L>*|xVxFNU2slsgHt{VM5K&ud#4v+lu9PQURx;17a<li4W-FNz~{eAJK1df_5q*B7rjnhLY<+-G~tG2X`4;hW%?!nP5@9;cqwvswp+g@9jy<#xu^g(QHxbGXE0ltwdzTyh>31<Nqan_7xUi7(V4H5BlTAJvJ8yzUI3CAwB;R_M4GrM|F@Qx!-unqT3q`AbfNc0d~lS<-Jadlaq0GE2>msUKo|fu1xk$-vG*XJF+!_zn++ioTak3@dSuq#Ic>9(4)F?eqSg>)*6&si2mDSLz95AenLyd@07Govm|zy0B~!PVn|WmonYlE~vuSwXLbVpdlIk-Fwxu7|@C@-Qo=gVPZxN@tEHQ1^1pu%7|3+Lg?^O^JBeU3T-i;|LAfw4Nq7%k67rSAuWQAC>pxaLGGULas5hfe88j&KE(j>14CdPa<%aORc!tDSEe>x2Ah^`7-Da<*VkteL!!vBP~ceE=*i<p{NiS2NlRCEL~f^a!!F*rq&Kp4a@Qz?+0n$U*a54L!`-W)^qyM{>cNjGUi!J?2B??R;Zrl7tGNY%yd%`SdkFKpINLt0Er2{`c;ML;T7pGvz{WXekLWh1SfnlVz8gd9}5Zx(0X-2?eOO2PSXrz7!4nx;M{=nupcMm-<CFMZGYp5qd`sZGICjVFLFW5af*Vo23iYzO)UGnP2I+X>|aKaT&C*1Yb_COUN2=z@3rS>-&-0q=JDE6VkgKGg!R1d$ALyqm2GRMzjznhL*xwJ56xpWC<t5DvQ;zFGS2E>5wJ-a{w!ci@NmXEmZc(v`LiTh+aeD}Zab%}ipQx`Ud0Ts8Y;XCIig9#8@R6nr&~6Ek)d2xAvk`}#x_`=1PfGl0PxxaCK0g+`<`DbfeWdxqzIa<6f9Ms&YXCLCuIe4;#u=(FD?LN{82{HUqZg};D4C~8={FcGWKFcI28s_{!_KIteE!L`cLxzIflu*6M7kwvuRx+#@<OG{S;rQ-^Mvxa$^s*}mR(y3pw*1|3NC6HX{Ij7!@93yVjcr;8qb5_}z#hvC7t%3hb*3uiT`h$Ad=QB|CV-GKg>nTH(gY7NU(tkED&cW|B>#BQksO3uaro&43qji(bA1NbkE!q#Jc<!4`o6evw$exNKJddgrF=&aBYDrzQ3pwfWjlGM(W-F1fvHM%bcIZ%nz7nHHpOrG4QPEh$MKhx?8ps24d6M4bjniA`jb{1W9oau`erYr~>~S!sc%(9{nnl%k;w53fbV`eT=hk@oP3s4uN|`go{8Q?Zx5#NrZq@gh-r##c;Z8gjQP80RkG<qn_vhW4D0ltOp=%P@(Q62=$-X;L1)+NgSQ0eYR4Mzb&c!<w=>5)?2zf(?V~Gibcqa=r24hPE6-hOp%1QFc3dYEBZp7+jg}THTr9hHi7^HBk=Hd3{z_$S$!%3Njb}Trn#Y*@X0e2El`=?H4*Ggs~x{(?J=b#`F*{Md9wk!E3!&`lFrff*!eprMY^oP=F9wgc?uE>Y?o)~9{u`_Wsh;g;W2nAG9bC-o&2PWE(5_LK2Ye?^W?hR>$z$u$+<cGAfSiywJUs?F_2IJ%qUAvTLID&zpXLXJsDc9E8w1ue%#?s2&YuRE;QvReYkHoYmAGETUbOIn~cX)wcRu=P3D*1$g37ihpc$=LDT{9jqW+o@OXXXJFxNM?Wpn=p_=;In>Fa+8{H5%R!XW$%kMvC^fTgtjatSzWknCpTA5hS1~6=0@=+$W^bVpY-Ajsk9=2V*#EsUeSC6yoNII2A}^Z%1)>(9;A&<+P=;CizpO!tqxWbl$<9m@%QHA}GkNqHgAzHHHj9N^E0*;u=6$ZcS+$LUZ-&d#B+m{<OerM!Lac#56Qeu5g+ixSSPVt88lX3)-tOZx~8|b3dVxjyIlE&q-s7;s1-Ru|ehwF2a#!e{eZ)w#y=$sZIBkcZr{37;@{CzzI5Bz0%!DuqDMIaTn2h^ZpYmOz#^U^mSnD1x>wQJUa^luyEa@h}+mJ2BPB`69xh0>yy=TUYICs5yFh2{_t=Xw0bBX0NVn!D-EuO1Ms9lW&NhP1gZ=ZNc1eIpil_@e)&iU&17*Wv8g70JOc`9A}@lDrrs(_jEH5MJOgoVo=90%2Hj_cmHO}3pUKW>YV?3u<_kHIK8HUy$Yne+WKZ-1ez|UyJHGWO*BI)dMs&hHya*(*M^P!%c-|hC7Yd654sTynt25hEVF7ltih*R08T&(bk<xe|b2nurkxRuaL{h<eVcLQ&NM&5rCl$2j{*-anVPL$vML}>`Oc+e+MXbV$2#w?Q!qbJgQWe~XPvpjdP>NOIfhu?O>UG*Gy2({tO`U5q<>hR^v7I&I8zs`^UDrPwii2x3N!-B7E?(-?I~UfuF1qwaqq{i#xwXo&Pr)IsG-ON$bQb=GjWIkOPu{^L|A>&musq!aVu=#QdY0bMJhPno(DZMNemuy$r6HxknV3^eX$d*Ji{^2$yZ1kBsayf!jO1*l=pO(&QO-hMT5W_m`4M2?l~O|fnrRTYJ`LOo-j$L?NU6MNQE>=aGaNS=@UJTHS?MKIH?saymn8FiPJQkUuOya-W>-_c>1s5qjP>eCXqk4bf?2Y=Nclw?*8q)LD@+z0M{KiwYrh{d0B~R>VYF3V{)8lbZemknxAx6WOj&I?c6UZoWK7DWqIZMxI27JlZqz&jRt_H+GIb~8;M}}{DQ!4-rMmAP@CfVC8d^@22vy6kB?JV4!^DQD;v~lyM>ytpu{d0W)pAN0A3c54fnUbitA%})FbwxhHz<(WdTGi64}uYN-g^mS?zO=jwm}i@|6;6uOj8FuvhI1Iif<9Tx!NA3w6ogy!Vk1gba^mao-k{t-VA|87^V436*@?{O=sYSi5`b;57wsQl7i&<9;|HlS}7Dw<3oF!9?+&I-N{LkGRzpptxju}A4VEwE4nYLU<F19HzN!io30!Lcmfyfxl^TwYWVdONPZQ$?;v^|lb`rkj4S4*Gw&5t_#P5tN!F|dfH++T+FwIfsA`|c7?%#81U7aQ9Ni1zbFPwW6d0e2Y>=IV=wgG-y~ROx?~Ct#jxnA0*(BI``29v&?9I+D8_r-w63$ElaITwZ5O8zG=L#FP*94Isbg^$=9&b#dVXpro;3^+>#E?HiF3`YYDm{AO*6tkN*p@aD={dR!S~U`sJ1nSq$!8itA$oAT+ebHZeLD(k@Q|sU2nz5T;by=nwLcJooR?;>yYyc2!`y6hr>CO{G(OTH9ug3AH?3Qk9Ei~H)WPFyX;gKBLE;4lQwW{Fo||h+!Y}IX*c?!88-@ovZg&7j22n~yByoKLAj6asO$E^GRh>1OMuNWsgB#xCl6R%!gq#&P=AYS?Sw;)7TE<eR0z{@aIx<CUxHZNx8dM?uIohXsbx#zXX6TV<naR(JL8X7PkQIfzl)d*TIn&i4lOMgRP7|COLt2=BlTTU`!jlFJY6|CGTgXE|1`#3_3xLcbYk(F-of48pjE@Iw4X6AsESMv^Qw(pJRDfl9qtD6fx8N+(xI()|xj4P%aax-7ap{krwS_g_5QW|C9}I$*PdhD9b=e763C{{I1sA6sWI{w&@42PHseeKBhwKy|iZZL)`I+GtjbAb{C|evNzJHGU`HCn4=X#Ni1pP+*i(rpml#_tVFczSh1Moo<{1wdGFONB>oWlBWI>r02$C9-o>Fk6dHLiLA{XwAj^{^oVz6Q*=FtrIf7t-ldGst;({D6N$ebO?C3uyr8l~uLEHv$&(4B0^p!NW-(sEo|d_=*6=At+m@FX9Xh5%9i7Yem)worN)0aPIG+nJ7PCJvq6b9){n1OZItMq^irv>Ve2zE8HLoyB-qaML267y$TtCUNsxGqDu{#QZ_e~!8}3bN^Bgsi6)eCVjpbz{6qFIIj5&MkiFbyF>X$}KV0%&j{=N!Toh}PWP<`pL_a$mquMvP4GbizNZu9gM_fi##+8R-w6hAEN5OF`JX@w<Xw@j<a~tV%sVTjWPDX}eX<24=mtZr11RGi%W$gf){W?j={)lO~)sJg%8d<QtvJ{ZMp<j^`h&B;$6iAqjEv678nrNoYIBy)WO~l|6<C_zprE?pF@O5NF_c3-0;v&J7=h#H8xtaoxQ4jvsrnMMuS7G7`iA?AeEi}Ps@ZJvb*4%~;!y=pA;<N&V)@gKz#vYa<6K{#sJpZhK7L%1Iz?wx@8;cdln;ED0gKjwKzaVL`>&USqYXL9R-cf3W%5BkH+~#LsELG1QvmS+T`M>eTs@tbhoN3Dh2AIkXRUbgB%(_|u!C2auSc~hNobIYM2zllku<zY=)#%%ls#DJ;m&fHIRM6((FtQqO3B*v;=PgMEX9#{4_da*)#76%-ykQ@)i4we8lCOA0Xk@6Gl-LLkb~COYTVQ<X4<yc-<D@uDC)K+lA_O(Q=Qa5#dTS<h>td0`g$myVGfa^W2$=DV&V;}WU7lJ1H}Aq0W)nM>k$tuplOY<x+5-ei`>DyXtBg1v$nDOiG)O1YIZ0kE@X_cCdgw_lY>vC)%7*!x_++^RkXV^1n-xa*OV3dlh!jhfFG00@;M1FOH6V72sDR~T8<Cg+*Tj;+V=d$U5<h(j430F<Msc{C_c_?ZB1kPjf4V9=HX?I`p~*aum!bWrIO{w^P<{`IfbbP70A3>Kt^o1mqUx<k=|V1b5)^Jd&fK+um93P$lm`oCyK9WFBrkU8rCuLj>0>x8OiH4ih;>`0ut4jc{TAuQn8rZJPCDS1;60=V`)lb9t4qTL)iWUr8ZtLT-TFE*4Up8iH+_JGk7Hf(xftMczAoMa5VuA;iJ39dO!Gy}>)No_9fCKj4OIVV@&75=E&ysKiQQN3?^$_2T{8Em+cb4DKn3DrmL^)597j3;+1#6u6m`*2SqIu(;e<zW<GR3hOjnVLt(iEdvBbG@9<X#W&YPVV9Q};AqA0O>ZFv5lXeN`#E)Gz|dsA^N@Bza~F1SFrPA>ckVlSU)TVfS-*aqz|>QUtHZB+Z`ezZ8H^U2dUaZy-Qv~AwhuL(fOkl95`{Xg3RUPe(OBi83xAv2+*_NTUwxpWHIi|lsDz{U%~J<;!BIQ*D~t4y8HVNC|H`vfO1K}FYArW+W8CnD7686!zc@cMd=3K?Ml6;oyDJNbF>lnB9;-mmh`P<`BK%|UXti?Z}P5e&&B62@hNk765`Kha{0+DvvwkIS`WG9p6s@5YXS>HB0xc(A5ku)$2ukTX&u{|dSgEN?(ODD7}&Ce<E2<D^B<y-58*hlOSO_Vg`5iCXtGgI4e$b{))_JTQDGy@9$9T<?KUfkS2|4mQP)!D9H|p!?C!@yDE{QE;4E3~)n5E3+c}W{U|^<VTM%!YIp#&S663_X0Rk%X^blwl855++J?5{?UxRj0jIwI{z#`SA%si=Az1aaz=#XqXgP?M&kfRT&7MZ>8&ChH?KNZNpei+Elxa5!4K@MKU%CWb1g2>zH*5{Ickdy*nFU@s5EQvB0qz%DM-oBJm8HbK#u%$xgi<EfZjvwkbjagR8H0wRS7Nb7vQ<Xd}T~00pcFvD?F6-sC))~DRWTUHFqh89)hr0Cmls1L{c5Bh~H`_-ERv8kcX{FtcLEuB^c`>^TJ@p?znH0f!!N&DU5a*K}61~pc{hcJ~vQv2~BiEz6>t>j{J!%9-MTpJTQe2WW8iRQR!i;pa*NGZz>UiJsV4M?~}+kUI$9v4lS0)-J~gebDCTNzrwI-{K4ZS3tsS)o#h@ugv1s(gVHZw+LXFP5VR*Cr%l)BzVL>OiK4hAVUw(*2AV6sud4fTW$~E!50wvAl&r>F;CU5bt)swP0>1{XIIgIUmLVkBh7{&{Z?C@Q|08RJ*!eN6<WQI0QPN5vwd`$6G{ovLT<^3*+-{3nh5-zs2gF^LQh|lHr}eXiBJ;b69))07@&NBj8uaTXa|T*aDRTe3jQqrL$*I;2Adv}##(j;IS#KNP+y9U{tTkO&5eGt?3<8(fP>Hxcf}U41=Lt@FXp(yE_<|-m9%{~HH^HSMzg@LBy3D$!Fxmu(ic$tyj(`sr{)j*g3>!Yogx9Bif$NiqPY5vinPWiQ*`!a3ZptpCP_k9p_R_J<D4{c-L<f<|(Qyb6c>a~P3kY&_<Xt55Ab=gN5+BV->A>>`4A0sy7KdP1rABf_vK^!^&B9a_@~5h>d{;nSUGC1_be?;pfM7r?E~_$A-b6f}e(t1@5E>|W>MMp)3s{jwZC)E51XNL7{zC;(6la2mqqiqaW37r(4iwp<U67c_E>pGs&|eGiBY5G?dstzF&cwAvi%&>luGALI-e!pewIwQ}W~>FBOE~(e3LrmTiV)0xs3leA3XJcE(WnGA{6NplFG{(V8<wPy=}!)C;+BSqJ-Ko=sWdYr#F56JMv|RRcZ+#=52|4tt&xJIpi=|4BG^8L%<a%=*Bx=ZCwop|4}#`wM~PyDoTR{+Fy;nFm0%hz7+MWiI)O3L@5Cv0SsjVqw9FbHz=g5${@Kq(B2<qGlEP@!(7OdEd6}=yINnJTpuaO-`yay@l5;KJ%HRTO9S$28&LQsxw7MHQ;jJ_@byLsHe?^3sJ|XY@Ja|q>?^R}AUN%4p03PmZMU-=V>JoB8F{fY6Sr^$QXTgRZ6myO%!msSt5D^&L=ZUG=(ezppmj{JlQk9ss#acBC5Ci3_>U?7a6<91@BZs0)7TYH!LmeUbFh78#w`<89sZrFwu@Bk0JYlwr34bdOoCD3J#i`<-!;ADGD<_L#xrhEcw!D=tS6A0YV?=Bm9fy@_BB$&yB3>axgbMV9v7sSrnHp1aVTE4gVjixG7_O-F7%1tfmj_Z3yu+P3UkLtjtFv1aNc~7{{|+zWsw=0{yaSSrUIM8)@jCYg=Qjkcr@*g<E98Uo?s~u#>E_xL;Xs*j>IRwWvi%E#Y2Eo3FHv51AiP)4I!QX)e4iDksYW%Y^~SfYy<orG={&L>pk0G_^^`mt+DLuCYx{JH{eCA)JzW3Ye;5ySod<O3k|hq)FO)F>@Y1wzcFwD#69k1<TF^nK05cb|Wy?;yy71bEg*1!GYvTk6R+bH{WK@pm9GSrfXTB9pvr2+RNk4^~3QX6VDU`QOTbygY`g!=HJA$EhO$Fp;-}%U;9eCxHq8Ywhs_6oRzyT7*ApLD4BxG?EfYv^pl<GbHegQuMc{rgaA!+@g2`$Ysz4@hMa4&s!4asOANlt%(U-NMB6Su8*Eq#X;84&P3#7d0<-2sqEDP(yN?*m(xlLcDGz8JHzODw;Uc~FiZp3-F?MbADh`p4|{RxW=zH-8UAUkMr;(uLfrr+^C@9n_mt)p^w+m~*VFOLs@1@uy=qg~j1c(>Dvbd-mtM7<q;rqGQ#ozY8qS;ezGG{(&j;@>JXvr~AB>F5XJx;g(!2h4L(KIyDnKm5o5=;2n1o2A)vac0Leua<GUtocuK5T|E21fV*n0J`Ri&NM)MipYW1E1w<m|M21H0%+s^$qe|_5kVhKATU*z<E^tpbs`V8uS#v7e6fn1Grfb>MeH)g1ZH1hovb8r(XADLV{8|3(j9Y}X-`lns5aP1MYGP<KAQYXm#-HqX{Ybw4sCK4?b{kbpDVHd!tTCbs8zXb>VvHJ*|M0Vv@}!1heSGd?S69)d2@S(5t^pxG$-w4jOoCWFELD5&h56L;L?lje#%l)lh}kp4#4o|^=wCvtzN4LT0Fm5j70b?u(@o*)mlu$PLlA<3K0OOxjZ;#D4uQ0a+#)o-DZZ!fzm*~g^{sR@^eLwvZNjny4UwXJB&Q2-T_p+0-|&ISt4uJ)AcS<PVDjg*mr}&NM0YVYg%7urH@jG`axHj`v1^0~3lOl<zCCu`)UCSzi+4F3h>kOu7~_Q2R!qEv21l<Td%z$)!0MKbQq&0&gwK*i)J45kQ4=97b$T2H4ys`rqkJ=;LC0}mUVHRbib8+#Pnbfvp=Qey<~_8ORjh~qFDCM^YvUw1jx@7}IBaTXdaID(hc1)D3m)EX!@MueB>KPKVBSKsTtBD2?UIF70W)4i_}<jJc|m7~XTpvlu6UU^Gf7Y#F12O?O=k&MxGI(&JC1phoEZRF@vPo@cZ#U;!uG*;yywyu5HPBnR2pO{SPeRqYv}!S-G3@46Csf0fViC|H$HH}=Lr)F!u%rbf=5Mtm__;aWz4|`g=dwa`hrQ*0!xLdFfG7teZUg9F}fqUu~nt3m?w&zhKn+Jzez+JSSwm2W(nDaK6zUuruVcn9U(ZY!gxYybLexKS5NfVO3;G*c(oAfx82%pU6oJ|a^j!+O-%DEp;`L1veO488$&1}TR#k>j~|T>F&8YD@lEo~!P^ufRfdqjs2s&{+KUaf&(A67zx3<9i@UjC$6d(3<psatX~^#uY5}sV(X!Nq!+Jf?u`@-ry}V5B=p&-QfF~agS6FqXNQTGl)U_j%#%*AH07-1t(FnjL_M#h$azkeViJWu|jp?`riBt>t=pHeE+vq=73FIc9!X6RD<zN?;Y>r7d^mFvYACXLZEv}Re$)zLMM|ti^=>=Cl2>GA9T>f>;%X_?7{(u3lmixx)W|LPrT{ICZMou_Lx~6#&pT=Hl2i}F|=kM&(l??nQ@cm*oS4pZ@Tdw=Y8%*A3zdElf@2GtBRzz@pweh-(!46=}9PP3l_GxFJThCPpB?x_X5&=TaA>)hhNo`<9o2$oUR5Zf)jzj`DBacIr2*L4uR|;xLMzrMjTFmNjfP38vHEW2$2NB?e;+Z~F9UZ$3L>=Y2yKMI-W1{v4s$%uf{Tf>V(J?}<OR+eyuVNV5Ng~(`*Pa&C?Sm(gAm@mr#d+paq^qrFkwnD7PZcFsE(bT3j@vkdobU}cyPve8I5*adZZHRa+K{NtBj>`?JegiD0vI2tBCGDY{9qshr^}u^y6kJykH`@iELWve6;9zek21?Bvq!C4e21fF>WcXx)p7oD$sD9-0LPU{Pi)(Y9@k~}ydxk<^m9naG0Bek?R;s_XadtN+5+T0ce{eqQp_{bDp3<i5+xhU4}j3R6^+Tq;4khKFJ8q9C<T!g<!fjba1OvLx~TOYy$fa9Pa>0lud1UbP<Cfdj*{iCT5#bj4p%-fBB?k1bb3p@rs*n(c>5DH<|EKCx&)21w-8OF`AF3cHIde9ZR+Ve`rQv4oDMc+Ar&tkX&Cn~AV%$}2BLapY4AEU9aD5(?ucbqqPtL1u}R>As?~xy{XzwrsLL$hs5{=kG#uxWIhD&P$u$QARTxD7!kKH}{}(FouT-ZAkLT|L0zjq`h|0H@Y9b})IsPuIXe_?BM3o(&KeAdfTV16i?iIs`v-7j$^Fwan%qsHvr?HL>pl#k~a)R_4Q*J(yB-4eZb5Pcb#%rkl$O0P8WKxwzeA%)AZA0>mQX-UJAq|q6S7s1FWEAS-HKgbv)FO0-K_t<IGC{`54!vwRH)&rYg%qzrwuitVlz5me)v^3)mQ=whhW=84S#tx*p*5AYSv0vBaBl#dtHw8fx#1ZThVVlhi(C4F_HH0h@LE>+G3z0)6eRuF=;kbeuG8~Rmip8LdPIbzwjSe_gtB;L2?uqy=KhKQe|HuoQdR_S<$T~iVNmYiz`6qj*)#|hvk$;l+<XHBE1IIXsG}PUWvztG))RZ_btu$~dQ~5oeIol0=D&=Px}>K^RXB1WL8tQH6}wN_W&fi1#Auc4CU3^CIqxVaOi^q^ASs^+5o*DDnjYkk^GaidP)Qqq6oN-brMK~Iz)@{f{TPZ09TCX?TUq5npKGUI8UGhM6Pa1Ktn%Br@#JP|GxA=S3mj7(3^Eb`W<+)L%T&`s(_+20m{u))jLwwnE{<?$W+AZ30Z>dNsvPE0e|!>a#L0^q7j*Pta+4i?CTO(LCdihx$?HIk=_LTL2X^~He>ayzx|n3imG6qleo*%CX2AoL8jK9YuZm2eVsTV4KR`Dp*nwv;kBDp1=wC$E{8U4aP&PcST4-u-^xZznwHOvbAy$Wnh^|Y~sizrFC3E)x`!SYQa1P@O^`ZGALnr-_n7+u6lq}C@QmQB@BcVDh8x@?Jzg(1l#pj+39SdCRLuAlJJCIz`;6R<QRqKSO`guAHw3(^I*u)O<aJ{JSFB7Ufm)><njofs^`fZ$MXNo!B#h{7tQCY=TDCFno%Q(io`Z>A^vNXxSI4rbCTiHJ&2~|}2w_Y;HUY2)<`a=)(rw{dN`h{r~aj3>HLl?PA*Uwjj%dE#e5JJ_X!f1zNK@JM-W3p3Gj2#n{pVJyVjIgu)7w0O&Rw`rN9}af7LONmR<A4B{`&d~jk|NFPB_TUx&`i*!t1B?a#gD$MB}JeJ@iRAm68Pb;g(*OW&)qddrG6+@p+yCN*+1JAPi3RIW-kHZDI)|5YskcdvgtZ%D1HjMTu^I;MAa%KC$0rV(=~fYgsVwZF@XplczUdtPpGr0T!s(|>n1+gD&aT;AC?2yZ?P=&=X)8-J`){98bj!6w4<6Ixrx;`cTm%|CkpAeOH)3o08`sdy~UQ{TLl?2_>og|rM4Z69)D)4+p#;kb{+#--}e&We!$8`t+S_$RZEM-_q}g~x)`h|f{PAeDRof>Yms)Q!P_A(qJR=T)O<+{6FT%^9=S?5JO+!u7PicHCLTU=$#jp!-eFW^Te!wI9Wzv9YK;4=w)_}%Z=d8@vT%tXmmwu7431F#BbSIEw0QXuw)}aeQFvc1tO)=e%x8elXnL_k?hbkxsUBl7jFrkO6r-OnQj@|yj)ZS<7kIQ^Th;*}v9I$0DY_1(NZcTCqR4C9EN*z2WT&l(A=*Nm0`;JFSe$@DzqEMD2+@G^lNU@46pfLZ+e&eqWIT}$-|-{cj3{eOIT3s|h>hyPwNpBtuWbTL<+_Vp5&r*>rHkQKnO<<9>8m>$Hu{+h?D+77BtlJGuLVe$4;Z8$sveWfSvl9R0f@Euy%7~K5~>gY#prbIR6ePBz+#8eq#!-55dj>dr$MT(WM3yFO0-~S%R0S}#Fny+HBQ7@gB@&VT^yP4VPJvQfw-7v|NhP@78pDHyVOy=(%%9jin`Cc@IR|JVveL?_uBS4ol=*^lFp4Qvm*gZPTh3kj5uB1TLXM3$}%02kYcnZ&Hrnk$8pZkm76?eglnlfv;x2klf+|mlkOD9xv(XG0q<iB50D<UnVJ)%hT!Vby_Rskw6x3?yvZ>2tr}t8-w5i$Q#&~Lxie!Wyv{X2wkibMx7Zo_)5+yb$O%-83(Z?9#GG5b$=E)(iYt6`Ya`78!sXh3wB+_R7XNeKVPsNo>5#^zfW&Ys8|EETqZ=jAPqSkyo{%i`X6mQ}8iPPYEf|ns1Hq%AphjZ|j$ZmAtYNQ$K?g8MPA<O6AlJJH=d+0#G(NJ{!04+TKRb>Y9%Y@0G8STBxY1g-JS^Htu8qpK!>i^-1R%#vQ?JQ`F*Y7R$iC)Osa*L~Q6w@2lJb=ydf+r23NKF|5ZQ#p&H%vyIWF@gcpsl=vV(Ed_Z4$!WiOjr+jWjlos}q^pOyK&gB>O2t2=du`9<E}W0P2m&#P}7)I-;~U=S7&r;$y~;L+`kA9#5Rm6r8hM4^KI0mBMa@xn|EtSXFHC*6qBQci>U^vB?=W77X_IwozKCMwG`V*B)+J;{Me(ayBxSdQmkrisMnftRkHSxPZU69q^%Ss_o+*)Mq9jgw}N6!~_HaM%+L$}62&?1Q*?s~Q>!nLB4Jk6sITJnd>3w0Ck^VIMqga8S3R_27u6GK)h9vf=bIEJNS4+NjAuF8(q@&?lf_L_gWuX8ui{VSzjKBQ4+0Qk?4^!))zhT#FrwlNqWuSsq;}jb)gdtySPSjLPmMrl485LHmiq*L>;Nt2_$t@+Q8gw^|w#Y~zu#0eheEF8bWm8GjBc#0T)pdC$9pr%Ge<nw?1<L>L+_#jscQ&JMPk8_$LmqB+);{o@Gqy?jpO!qm1DpX5%caiq(Kiz>mXF^d0HXVnD}f-oK^C~W3K{NLpfDuQ%l)TnIKd?mv2m6t@#Kl3L!DT=htqI^afFC}jmp;ev`X3~}G=w>ntw+G)1x4vGA(Stl=@t{>N5Zj{zD}bQd;&!EFXs)tfQLMwrLrJCA#H}Y~ze00idQ>>S(4vVmy7F08J`2xm{TY%L^o(4(IbgDRml3vkLk`GrZt*N=K{XPeo%+nQRA3Qz<LcG{`L;kVwh`z6AkHUKBdQf9-gzpKoo1fG|D@Pse<Aega^X@n38D*7iGU!|?xqBr<)ZL_Q}2eMBNs2W4Ww|~pjAm)Q6(4&?F24%`}u7u4~VlzlK@-lpG~k(2xSZLloc3Cs8f4!DhB-C4*Kx4=fmNlC*&bcVPALXqQwGvrDbjl|Fq0?Gh$AfE-rgvpDZm?h#>{Sd3b&;vKYk7G(EpN`yQ>>KAWCXMcQ#L6@%;`!@P*w-Numg2N-y17ETv($ypyvr_3*bY`;&bf3+*{#JnCzWt6YzvdN-F3I>y_@4JKLc+67#Y-Y(psxN23uX9PgCG~{#*b?KEas7M{$~N_)QUiYNaJNrV%~mlwGAS@1hQ^3_V`cn8Z!sw?&(t4w-cr$s*OgGBZ^IVTGw;lr<Vw3D1K^&xc^(Pvg^69PiifA+-zRkA>0~7{V0LfUEnW>0P;Revpof%2?;g3|?FeA@7|Pzf!09T`lKeAaho*a`t{KeY%!E^Y;2WUp2c$jIO^)CW1Sw&n?pu2RV9GtBLmsegtXtCNAYCs{FtRAGGX%g+kbfZ_fujHlNUszvTEoz?w9Rrf0ZY|spIo_E7!)a3D)YD!{=}SP$TbamN{>!|mh?D`8s9HqclWjK6$7I{^2O&THfNA4sG+wi-bw~X)S5UE!oo4pb&Ah#)&idI`6MKD@0e_@MZZd$NuQ3tAn}8*7b@aHA<ZTD_n)ZNuSG?6heh1%Z_gz(j2(eZyD%Y)t#B^Rr;?K#*()Q{zCSJS881@k9(6BF01sr2(1aaU0bBzw`xz4WY|iZ7%@Vhamr9ZX6bX&y1<j5qWg}oI3_($y$N1G3djMSdTsWI$SiIY4q`lDBxP{H*r`f@$x2+QTr#1njyOpWH%0_0Am+^kg9+oH%7w1cY`wu{jDRmfuG(%_}ae;xV&4UF{pq*quW~xY|18h7TA_jtPH_4-u=p~0az~u1#HHWo30m5Bgpq}q`fOaD6KTkx#p-)6{3nrq&rH@^R;%oqxpG3((-q?c<g_uOpGK@skl|dfU2LJErO~OSh?;)0}fHCm|E9nJnB_^0c>iuL6KUftfUzL_YfJmz>&>5*5wJ&;cO2mr>gU7|CcWplp(#$0PpwiKRs!rn`@Wo=smF~eB&WcHXMGigCp(%u;F-v-1&}8BmVZSf<Y3PI~&6ti3eG`5&%x!oGkwus0V|9pV3{D_?E~Ix-vT<@-1sAYHFre{4v~1NZa+Z}1l;5LmfA=~U^8h^sWmwtn@{O8x5^VvzcPHJd5zroxo+Lfg%l*6jU)9U9jBPU~I5)dQ5&l$+H?7v`@%%Xk%J~;4?Z@50ytZ-YQMC);t2hg$BH}Djq^AwcFK8_Rp2`A<Gu`2o*uH3{d7XNUWRA4LGwC*(cN@WJi<UkbYn0{BSHGto>e~ZY$6`%7w+qJ0^Jo3`vj}C;Y5N74wH>ZVO&6aL4yCT^vvC&;?4pTDK=FOS7mdVcLVek?w%N@#cdNbt0WFn5ec5XjJ<ucAJ6S<d07le_h<;wE@$_(JT;SCR@2$<I+h{@?p?3q7mQ%cph9}a&0k>RgDVN^_2CcIAnV2|jniX7h%6!~^eJqXI(+C?!CB@YnnoHZ1(+g1hc)T@;KhY_<PDR!bN$cWy2SWT(peFpll?^lq<wIdw2IQ2yRK7rYK<YkY;<1u{(p?OVeF1}>g%?zI%Ba;606w=xJT0X@&MA<&MA)brK^h=8b9CA}XK#7t%k&|r#WZOrK)&W92_^=YhYDxGBf@Yj+?3WD;=r<gtmYhDM%R`Y`9**e>v$n&`A{e>eQ`zTL=K)Qz@=E<d_1;H+TaFrwG^hLoOsJSFo{6yTR4`=Lg`RFP5)WW>x{WE)lhj78PiPBWgPWFR!#~laupS1tBOi%DnW=YX=GMHxfU~>1f}+Z9m&=ci~_5Awvn9)H(}DZM>6_x*}<9$Ey}=+zXHfo>SPJ-O2MqHLr`UTXOHzW`l!IWSb9HBQzvHQLn__-L`19{siNYqMeDZ`2K*v3_jA89hLJY%LY6Ohl2t<s@$xIA$MHs|#F8Y~pj}f6pY&8ZrYQ<;=TT##CK$Pv?*pL@L0uv5wA;h-n*`BF`py^-N8ZaTVRaAOpI=N)Gwu|)lJr5VJz9o1Cv))Q(gr+MH=WI@g`X8T+B<z}I{v&N^2ZNbL;GmCIUyVKg7WFQk+6gW0N;hY=8eKvzPPSNNThW!1l-uhLnHOmmxOlXs(h^)>N@zvvRmcvz`w9yx7!28QXbHE7X)w21n(_y*>7A6MDwg^Yf5DMb%2*DBFp-Zx3(eMp0#b~H*ePT?968khnol!YORS0lh*Bm#U+5PV?Si+of)Q{M2N`C$d)WpB!W~%gtQpM#_$sbKZ=*YAJ*oY188CQ$h0JJHuknZkn2x=3VJ}Zw)o7syi)i@{a|Sg6u;bpp1c!I2^r-BdrnV<Mdti44D?l!*D67ePFfwMQ)7u)v!(EE9_2K$p~?U&@MC%kPdPQ6r>u8%yYAdV`zP%mg?$?=z*c@=kZ2ktd9lj3&&W5(0A*$sXEdt?cKB;LqyTQu^FZ!0{x3{1z&5Ap-oa+&lzpSWSXNqi@*;f0D}V8)tMife_>&b9lI-u%Y#0O9BQmr8qKRWt&#pv|LW8jonN~o&I)fr&?+8l7)1Df<*65VrrQe)X{StJ=Cef(NT3$6fHhBs@y;iQ|Gk!^Mj7t%v!}~jy-A|f}7j^jx$5AxihSZP>QN>a1evZQapC=i8L2(eMXhfHc61AmAUtcf5ukRXiS_3BPXMzf<K{9ar<TN-)Yz-NvY^%o~oTxAc1kP5dl0aCNLRZmN{#^J)O;zTl&FIV-zjc?|4Fof{JVOHZXyvRc{}WU;(S;8F03-T(TGMwD`5xig*SUJ)Vw*wZIVynyEyTMxtIzTnMi9_CK0;KK+nGKP!ST2e*xS+P3Vu5+-^*TkiO;4+ic4%qF}ALbkLRf2aon9Wg$Uvl=2jazo!jwfkizZjQDEW8P4p~fCV%K~R4B?4i^MPeUhwi)L4s(|hCDvN^B}n@3V$Q{vi+PZdV?iU*aZ0DMzD8rlE|7Fy{9{mYnv3Gn*Ej79RIr3`CM%ef`d206xz|pe5_S&1N;Om<ZHbbR0IDB%Bj?)IAUD;^7sO8{q1E|*Z7t)7_~Y;my`MSBfA3enQLEvj1uO`(DwJBqi-RyOgqZ_-dyGxz~dDn8?_2}U~*k&J>=bt@zlu>dINnjwN_xnqlR;X`89pBMGk5}VbdooQ2rd5a3Y5{<d<HXWuOq6l$Q?RLEB*ZwiO$2P3R<ZEeggu;ZPvW02L%oxsTZQj?sx!ej5ZW9cy$>kI{SdbfOiG2aM@M)i{&3s>t>qyOU?gp9`UMlcHf(nZW{$JSwoKg7~jj8FpM6K)R!}zR>eQm)paV$?T0=ifgpeT5bJD(9E!GnDP5NfQnAx8VG@GoP2Q-NWj)UZk%Dd*vV~(te<XTY)P|6z?zv$a|H!}fYfMj27s({>v=lDT=Ix~vCdpNN5G1Xt|E)z-k<wY&$EZC6X<Dm3h{E5W2+{h4q4xd9xRP0w2(&t@3mdHR8vnOMcmis%y0H!oyE_LIqKlYxZgsqUmz|M-jTTg@MNX!AusJ5P*N-<JtO$(;gk#Le;_w*lC-4LB6XgL597pYF*<q9IK+!E@waOF-NM6KM?{x0sBo838Cn#M`CQyhk1z{J6(AMMri<f0vEr|k(kakQF@dO2wDY7BEU>_BuoKK!p~`FsTkJ~aAauHXUZ4mIrlVPp$;)%#Zdk}28thMb#{3W&gLXspJGw-6qU5oY?OBc-W~y=_l@L0lXjpBKkkxo@|K_lRw%Q$aw@MRPBV`q1<O*D<A+=Cy;um18S$@Psr4HG^k|=b_9CZP9X6f|g!DB#Mvgw^@g1O4nt44_*1#sH}vJ#*a!gx(|_r$5}a0xf@m&|Koz3Skq%_A*6v=$oHzCT&0oS$61x6sCYp&@Sjf9}_n`@gPGq~KQYDx+CYUkUX&Z<8o`32}wt;Grty_l}_xzj!mD!<)migW<LHAtEgf*oI{2zM~CV03-)+t1Ua(8|mGJ`L5qq85_>fX)M<yPi>y*w`?m`unD-pV{;0jl0}#-H>}LgPY<I3D?>R@Is|afqJ+w_i=QFSI8tk=9bl8ef~z&x_G7M%+LyMA1i0Oa{6aO#8wth+(_U5YN*deF{JxPC#LiC))bPZL`W#;EE#H$GaND5ryAljYBDY$SVl-f$`$1N-@_yRH##<T<ACx^gN>?)Eg(T4Ja(8LzEv=OXq1KK2&dq9JX}$z1-D&fU*u}d<U-JIS%&~<%!LuI|AyyKHLk@3%)2X={x;C=;5Wz5GNtTx<pc3F@ddoS_4LOGWZ#RrQn1*(SUz~A9-W8iuKUnpB9s<~+FR<*>`HyZ`fhoQVVTt;qXUvDEv0LWSdt+#M^^S;QzJ@@8bkIa-{$cI!+T4T-OY?m3Xi=|@Pn4sKOgF>Aay?`1M}eO>{t?Iu?4@BC^&~$yb@A!JArBLKy1#U3R0)r1Wf_V@>^P`8j}KJ+HCQhzg#IS@eK?z>9P8i3a*y~Ovh6d)iah;oeB~SZ6r?1bQV^UKlWy(<qvx;rrcX`l&kl^F5xIho7+wK1O`s9X_XqqtHYYd#e^^O>!=D5Pt?nR~Kyt#zB+XZ-@)hJi<ay@R080gm^!HoqCU+Mx5NjE%G4YSp^DE@!k%Bn(J60BURsvG>5p|@M@)ZDe$>1{kZ}9Od{Robs%ff_XcrIcO25#~T^QNlT`fmcfpKCmXWESuCluOUkAl?eNj$dE|L$`jQ%&8})owKnBrm*IPK~H_uP~<~=Du_5*^8gy7wBX)NkelFF;#TnUis~j1YFPZuVNA5b<3F49r_L(9Jic`)o%u);IY}cHjUw#px+QeL7YW8rP=6T$jsW{GW&G1wL5OzFhq{4EVXv95S@vJ|{-8XA4{)Mc{b^GCz}2{{lOT9M&_XFD{)Z2@a0^g6E}}}6c?i#S87rjZQ<f5S?Tq4=x%7%Or6Y%`+Nyax37r)R7K4gw86+c+!MaG>2jO?qc-_XkO%%z?7KL{%^}nVRp73$;Ti0!M)Ji$|jM8n?zlHbOfl-%I^-lkzH;UIE%_DR_>-<y=B53)F5*I;PkrPl+GrDsH9l$)3r8bJw@SuQ74nd$Bl)Ts@P#U1fEl>Zi6@yRycFH^~LXhMt%x?;^%r`~v36q?-9=|>O6pA9e>ykA~x%XK@1H|Ub<GvkK{{H8YP?devC6n8+CzV!iYWT;kJXlRofR^?$W{Z+OfJbjQQ;m0~Z^T%&Syr2iToP|6NvH#yF0ME=hgdMsSWK^L2jpAJF5_joOT6^DJSjquDXNl}#uwh4p0eFYSP{-jzm*xUL>a~UMz2%XUR*@t7CLUPKo9$>xhGREuZ|tmoci$$3=@TJurmz$7lsc1+ida+)2{j9eCpH}3DJ5fUaEoR;?Q3<GEBuxa_CZf9kK=9&XM3iJ(Eg43$25n)8oED=$Hw*F}fBIoF{$O6%aV@K}QNPINzJ=#R^MFb)%ot8YFOp`h759xsfm!2Y581D%@p)W~|K)h%vd)@)yZxHC?P(HGQbC<!~810SiOR@?(SQmN>8u1^l{KN+AoNQ*hJRO@x|tP>bP&9RUoH#aXSKJ^}d%bUZVz(tOJdzxeA9R}^BC^zovl{nR~r*=m{$8niI7Ei=;JhJ2hNe<Wt(WdN$!c_WlETV_F(cr1Ol#$FS7zLGHmox}7<+r~M)CQ<x0P~~I~6azPFHH8ZyBFbkA(twAn9Qm~^%&d|-YFvs$?T$lb;ppfyq6f+yBw^&-N!;V<2GzF0@-7GKOM9l<&sskLTQ|v@``GrJH4jG_;P=XznT_ZH9Yg$&=jl{x%}wFs3O1oFbfC-hUR(s#WCY}&SkIhSThY7Wfw2L8J=}&Yv09T`%S>5^#Y=~X9WoumgsO8<=OMdEQ?guJ0YLR#LN7BcBgkrrFgm~tX$_L?Om|W!e;lJjGK3_19#-YMC3uK$JT`j{NC?QdV&k&pZgdlVaa(!t6D{`SXk{!0Qx;ng9aIxeoC|rhQi2GzUVUBTp<HLdq`2v~EKTU;UCM35EjO{#g*KU?qTOVa$T3bXn-9mtC2-03>=0eAs5g=2!PHRCiR7OTbJTQ#`Z7@(h6m(Pm+pTB6pY@&q;bYLuD7v)j~oO<QDVG}#A7k!f{rjv#x(X{V#Y#VhH~(iF}hg^g_{)Y60XG%XQr#wLcn=-$m9uHGehRvb<Yu^FZC#UCr=C$y(4_1qgwif^U%JLVyOZ4ZCFLs>JaKrdqLPNii&8xbEg=n%XMH1F(Gcg?fatWBD1~0Ov*0bC{P&qJw1fYx%-H;enE(*TS*vloWLFCK3&EkQvkF9=p`iU$9Fdaz;uK=re4)~00Cf(g?+!uAUmHB)~z`Fxc)66w=So={g&8eHb(#;(;;M<_(e-D>CN@=Ff=Q9VR7j9#W3M0;oi>VHJ#S#p8Dz8NHyE@*Ut}KO=%XFz>6QdfcO&bJr^H#BONaKKPDJ-h)|YC_FZob?P5%h4YpHE4CDR!u0*@!;031tvkpj+Zosw#uS>Q~gFeVA95$L5@w!l>L|l7dpO1ib?}hnT=AMv+{}cW%f|Yx8DG~NtNp|{i)a<~1=?tTddUM%z%?`_d_fw>sUO@>~dR=Z^$oO=*hT4AoYJy>)NCeP>ZGJS=yp<7f#CKrzY39L-5cJ0?vbzchS!yh!KLwNaq|1U}sB1lpmf=^Y1cd^Uu2w2jm(~RBz*a3QPF5L{H!Oxy0Mi&iDKI8ddNIGB<DZ~Yw}vY%7NDX2BlaKKA#Pp6X2}moU<<qiO{OGWT?b1$Ae(;Cm1MeHTMo%M(2%T1j)X@D{UC;NR?51EGfGlTqNS4}Fg?)02Z{p)Jvk*V;;Mn+v_Xg22@qPrWL%DX%u~-Y=9C2~#K8ZpJ6$Z7en`AbJ!VO}Rzyu4r)#XGWWz)SBK&%ihA`Q~T~PG}%CpXpN!>sAx{28e*wU<Gl9RcfIeOqb0P@JQX}3!PGk6)U09Kph0T~TmDkIQqvoBH``bW2pUH2y{JDEQ%s!sZzTE^020Q~8Up>tH8epujyJS2q-b&yxRx}|;gf?E=jwpBFeSF_GJO!ecfScrq88k!&+`iR*N-RK|@H$v%L30^YZE05AbBR4QRC#0Fu{l#`KK92Hky30uVdN%J`kU48hv?@}$ud>wJr}N?UQlK<dgQ8ro&<`HBQ??~ih#|uzpuze<mups<)*v3Lfgk!mDnvmg)~8bCi6WGbX$KbKYk^0q0_(ET6_ZdU!d7Kvq$r8s(WH1$pNN=vBq-ML56e(h(E^c3v5`1?{xr_)T=@k!v-$bh=1IqV-U$Hj5bWdAVfGmt&bcZ5tmAAnX*KTYlFqb*AD9Vq&x?X7i@4)+`=Na;aGt;`LYvTmyJNin^CS-sn-<;p>opk`;*V(JX50oz$#+5lai=Bh^R19`wJ+o-J|OZN&O|1s*uRmUBN&QDS*C~PXwPq=-55Kd9oMj^)$!6XAGSJ+K^=;u&K1QwF#N<X+fiPl4AzKZwoNMTP8R6B;Yy7;K5VYA7SVZ;RovMXrX(QkyaE$S{BFelN-dBB&j@$?(qHkGaYHk7jy|?<#KOE^B(~W)WypT=>qxJ9R35IblTvy<#KbnQC@8J`TXhCI6zR}}6V0#<Gd?^d^}-7vp{Q)aWmIt15_M^PC_5v$J;}20=FlhN^bw&@n9t3K8aIxq(&aWsU{}CxsK^lII6z0fgglQoXi4M^u;(fcNqgnE`JJ6rl&q0Zr)!ymPfl4T6c!tuOpArMF(*7m$7-C-^4uNrNNe>CPLG3ssHm_#8m0jvKIcw%6-{A;A{#_Oe0=s(=Ak{6H9ZBz@@Q9(5y)dk;5BbD;zdBusLf>>n5tY>mE9e;*2o(Rj^i0MS5j+#PsdEpPJm8|N2TaDtL~sWrb;RJ@E|tSnV0Ry7I?<u!`hRw${tw&BiEu<kx@S2Fo;VDDEJ4dzJnClC66C{6Y@wGwj>w8V6N4Y#7b&<pTQk&so^NQRshl~G?i5Wod~fd-SRba`V_<*ogDtHXpO39HGQXVA*6t~bZ$<Xb~gi3v~xIM&Yi7*e<c}#q?FilOfa5ex-FV7OmjHQ|7*rLZY@OjcA)QBq*s(J$p7HxBbvbQo{&=y!L3fAd>&1VreV)|K{TT^O1Un`>U!A~AC?6R6ry~>$OXVjr`_N}x}3)du-e<b1rzY}%j!L_Krnib^&#}BYOo}y>LqOfz#llkkwt|e7p4|A00YFCc((`USm2U6O<&lG1fUHALX8B}09vH-4ddlaIW4ZChF<<TC$!sT`Cg+bYrsAsXJR*lV+Ob`InFTPF?%vs(hmY~(tcYz8TQtM2&m%NfY2Vv@l^h++R)&J^b7*c>MQb2(r1>0c>o~^0qAV};<-*-(cfKVRjSjwBE$Bu;v%kqf>vc;>|OeEY`)W3@JbvM;+0Ky_3xSN{8+K{vi7>`+ttfZ3@$zsrbBuZ>M#~NcqbhZ^Ncu)Ao2;qWMDWYnEpB2THZYhe${_Ua@DK8>!9C``(<!}fsI<)Ib!UggEU<XRp`U-eCg-bgW<8WRk6M{{*aawunN^V`St)@$VLiDf+tH-yf~3#h7asZ(cE9Y;WP!d$Bl^_*5;jbFvH_MZVD9|*19ZdQ11gxi!y4we#N*J!7tv$1U)A3u7J>YhuC4f9?v}@zifHsK74MjXe$IRQ?YKaKtJFz>ptr~>~3Hx=M#&-XPcv0Zps11qP$?k5OGw~>;ds<t2nT%CTIyVM6hef*x^y6U?9B0m;vJ>XQ{?PR{b5HfUnT)aN0|CR9F~RQ-*P@BDjb6w*5#}7lg4HAn0jPEr>#7RE5k+(croG2oII6l9W3lJn2zd`WEJZk-rCLO7F{IMm`Pd%<7d(qHPR_0Q2hN8>9Q(keC4Ld1JV~T%Ka)NjCG<bReWay{>1ham~)lZ5E7;cst9{K3{sG0DyR|yN`fMrvw|rKpItavtI%Au4*a+V-CXzV-YK59_r>N@i@{vGl|MmuUg(zV870`M}tQV^12h>W*&_gZXn~nVd3R5{cbckim@kmLy5AIFG8h`XLh))Xs1155^~oJ<Z|vy(7#ZmBUZy5!dPj(0(c)i@8a9K@Wn(W7cA_k?QE!}L;>pq*s(UtrT6#(^#+0bQo&bVY9cNKH49RV!k&#gdQVSxHkb&XRZq?sq|dv!2uRtU+)?QKFOSCdohv}|igs)fDxgc&D1?O;R)qeicL}Iv*kv+XhBKYd`E@z~wLQ{R>=q*$!IW56Aa-+dXop)Ipn_sag>7ksQbagT%S3<ps#wF}v_IM&-jEIeB(|Do2=l`-x*9&h`ln3c?tJu6dl?irJ7?s5l=c@Zo=c%a@)7b0lI*WqmuN-;C58ORJ$y11%^aUXMdUgvKww64j@KsG5AKkrPW%en_^8nO%zHJ9Ifrk0WTP|1kbQ%BeUtL4H!}^v){f$lxt_7rn!fwJNHTk0Ppu2C9ImtuVCjdsrP$t%kN)IbSoaM|-m~v~X&~n~n6M|A_D(@WojcCSC;3ZExLxfr(K8p=08Pz+ufnfUn1qK$J_c=Bw)^dIu>POYrNx5^DPQ06SXfc<1jAB`7S1UJ)Cue9OF_RjF{T~5HL7$efG|}GEeX0qp_4~g3}akIbT!%e?I7Rdk51J~#|MvUkd-{;S+oJiXwAVc6rippk((lHlWopM2i<QFjbqj?wQ6|pn!f;eyWnI!p)I$wZpc(i%ZWkx<nt1=iP7l0;bJ`!JD7Hxn_5O#l&j5f!aEzaG05^y(y7=XiKqHL(Pl&yJ0u$PQC)SOzHcg_x$dp9fcI8fuBLTw0HQ8pzIqhFoa%H!j$Eq}GYyJIsUsfy&T3mjQ{CHQJJ^H>BdrTi_u3jxGrBhqW5VCiqqupJ?yM#-=1Wjv{Yw2FN~L<p+-E3NM2OTZNm14kurfM)h_W;#(^hV&rr~<`+tl0+@@|*PCN{HJ$9^^wA?}G*KuH1*_0CX5{JqIe0B}0j+#vzr(8}9WgRCCTge}`GSbh?7)>KI2AVv#JY2@4dn|o6dU2ef^0Mzs>ds4BY6qRb4!2JnjjvE|9m(HAMOiPt@hy(@v-h&~=bmGPl<-ENDQ!N^TfQhD(!cQWy-X|vu(uSHAZ%5Noq0xQo+WPwFw)k-=-Of%)Mq<l?!d9s1Mim7is7MqpntJc*ntAZ=3*ayADdc}fvCuPwkN$yKqH~o%K(d@PxFgV5wJ#kbNIFLlULteGP<PACzWhDhJi2bc9UY9LP;tu<573VMEI&Ko?xi}Dq3fCL1YF@4gQEPq0p5-uhxKQJkuqU>b7mqI3M)$rB)USQjxnq|(8@Y+Tk@N@Nt`CKadRbOv<cYM4rAq9Amx;c&7Lgkc+ExoGS-gmN~gLRHqm1cXcH-{+sU@_q4L(@>DUcy?BGIDA6uL+fb%p6i2VFL!7Yp91?duO{?GYAze&jnZp2?e&C5yWrfv+~3wu-nzKq=KFhd-f^0NEoPvma%3?VB9V(0OmFEhf!M6mt26ZS6D%fqAepK<s+Zy=(vkjXWm?}t^s#|mjC?h8QQ_Oa)IS<_29K5NR*TLsHg7Kx}eDI2YVADGfNl{cNuVVJ^ww~)cPv=YZ15i!h_OW+mvwx7T2yDaEh9kT|De!G(6(FLqw8$7BMrjDiwTBn(FXe>MN=|2M!Gj8a=N|Lzvg^t^qnD>UaL_k7PU{(~Gnzc0{4{Oz|-7N`u086m(F7gGt;bU*1a7YVN!oucJRul(y55NQ?LNrudK$-`$l<ysxbxGX{y#eyS%#vsE%W$)9XN4-!m+Q$Q^EHb;Z54sF$EM-28G)D|J=}aCdIR;GeV?R32tn13iPp!#Kpmh8pI;b&A$Z0xa(Z45Ey|zMLquckxh|{}tqaF*LLP&8zL-N%2!a@sUq;&R5HR<Tc5bAei+!^=37lcjBz3H4*1tUx>iRI<0lkOfa`GBS=Mqh-mswq41`1<bomaA?Xsm3#Ay@yvWA_V{1{a~Pf;HL<Hn{Yd+90ZT4qIFQaWP<ljxgGQ7-z1Fw4Jl4uzt5H!`nf($tA9n!0xI1g#r7Yz*bu?WTN*_s#9uvKMg1IYk6UueVjzvq@+Gh+?owF8(`Wpk_fTza!DuWZhNm?q;vcoS8xV>$?!0tB^u=Zgo0U0B$gn8nJD-CjuN!$SDQBzpnck-W;YbJ(A=2NVZ~VN5+LgUiIJ1^U2OdR6W?hfT_kRZsgphVZTS=9pBC6ga~tRqbc&fbXWxF0By=0~T2NEQMs2gZpPnxw@VhD@Y)V{^OmLq8MG2oFAV?xip6Av96m77BTo0U$d8w)zqI-+D6trX{Y!B90?7_BzH~$%;!z_IA^Tf3kj3BY11lSEnpzY5qfN=PL5`xyNTNq8fXU)#%1mJEXBJAk%fXZ5dJb!hm%<Ri;z%v}1F@7aVX+=){4I43iRsW(N@pPw8$YBUrH1!Ep<dZ_hd41V$*QJ~FOxVu@ZA>v83qg#BVD17;{}>V;1seGw(sFZvnFp8Z`d4osOl<LNeCO0#Z{5S#_eC7kYh9NFiD$G@313BwI}<)WNVzl2*}z1RK3k{`3wPg-IXzx`b=GKokhM?r0v%Z+biN~u2W$u(^1>yfbgUcEK{*9^SWfDuw3JI{?n;4B5xh%8S{PVG`78YdlPlOvRpkEs5^+dJ^1=x!hG#ORG(J><m=ZISs?sImwn44?nqXB44<4^T83C<Kkuw}<qBkWtNiwX7TK}PG$eLM9b~o!qGEOr{2lLjAJEO85e7=slbI*!K>fnzq3Nk^GW0_xi<n}`ns3$5ekpAd9s_wAg;6}b4lHT9$%uRHQWv<u~vDF3eG|jMc1<YkYb5ZT66NjVv@j@ag7?ILr(ZLd?B*+@{g?|qD9S8a0)!T|Ey;m7N#75PJT!X+^$Hpk?3|!Nq9TlOTEy};5@s+l%B&A_7*b`bTDssRG9m~5C@mm3B_7K^!<ou<>*sjGm1lc#j9l^GRrl%CcTTze{M!w+Yl{1#;Q5FoBuyEcHLLJf-2l9q7aeUP(b1__a!U9;)h{O|M|GwQ%Vw>|vtG5UFq)`0)apQUSvMvc&@a5HP;QHaB0_>v_cjT}@pa^IjRWb2?oA?8O^Aa6~-|2>hkZhh9M?l{uexuf@_EK@g;QS<<!+tbQyWih~Q~XQ>u>-n{qR<YFG3w*%bz&XZJ`>Icu$zH#oQvHsi;puQ6`gZFYg>R%V|5}sp>3ee2R?XDpU$%z#IOP~G=?}u(Xk@>@wH{Vj1gY{(M!602rYo-Q;KGdS2q5l2J*(G65LRF9$M!5!|e?InFpFaZYW#j4$gM!*;oD1XTxFqC<BxO>r1wmD<&o{C2pFS^f<3X`_;i3^qEX?`xMlCwZ}ehzJC;6Ryah3gJxjh4_>dfZUZ3nF0&7;R`1iixE|TX&<nwhBSdutQw^cZsHaS7C<jhFA*(XMJl&W}c-a~cvA0~Ieu?aYU`q9vW;kp{1C3YrnscZ9klX|^9`W!N1D#<<Xuz&|4*X4^<B>q1EWxEzkU?tgC`enMFS5>Zgjw|D80*PW>Nc>tf|XH|a%>fHWfdUDMjB}|lr>5Qwpk!~u3|K-J@rNrtU%W&SUlj|fwfI}A%Bs4);X6{wcn7+46w)7))Ar{rrh>_^xbTyrr!VC<uM1>-R+EdgC`wOD-RviLow-G8UKeoF|W@Q=l~5{I)a@d>abStC09FxHgF2s5>7{%9g9>Hg%N89QtLi))BR@GS<nY@>HU?dcE%=XgFU;TunL6_3Z^!gnj^!NtybasD#+pFLj7?pU18GQzvD*T6+*SRngV8ESvg^)v!|@Bmw%af)5ENvQ9L}6$sC5RLOs_vQ*JvxXy<xPN25zxb)&0H{lfJS36KaYWCRqT`;dPVdiCv2M~TuK#6cU2j({1v$A#Is=RK?J#s@0`5DUBQwzw@deK#k?(<tnbpI}>5Qt7v*6VSRE!9jw+rf0}7=5)>}hp%wr;04sK7R!1eY}%7;?%557<GT<>XOdS&Go3k6HCFgh>ugKcZyC;ruz;ry&#=|hSMG$GS+C?1hI0;b5$Sa27PW|lPFnsy?(!Gat=9(GS9b>Oa}J^++o2m*k*)m-us3u2=$RX$l9qM8j~p}vjZ|c|%YGK*M!8==sd4AI$fqF41Et#&C<Y%h?V_0nOG7s2+nPYBBPWVQWv;nv0lfdxG5wtZ&eCg4`V`#AJjL=g`e*t3m1xibvB7>oj{{9Q#^5MnVM=BaLGWJD>6Bj;qGJAZCLlAyOa-Sw8>0|Zaq<lmK4ci1mVLf8B*@cK*i2B~Vbu|!ua3J`(IRyk&*2Gt7%sqXdK4tmP~AYJAXLMd)XY%}Kx8?CC%WmN0>z^B^XPJQwxHA-Emt77fRCeifyHD)q3DKZbs_sVWV902#JF3L<7*8YULZ{@TYOrPQXz6FzZn=!!<TVe7p|-ZVY~+jQw7DMKE89RKnV??jOFa~*40QzW`7*A8SJ-!4Jlw36iTtGRqC*L<$jVoc8k38%?s-aHDR^%yDAFU6eNSpmI?2i-kTTS0nlLy$g7XK^{PWJU-@+tVwzU8`_Krn`6lO)`#lR`zlq<MZ?hxMtO>4=a^$ner^T;6J{AT>y;*c2<#=0Y2JYbTOg+A8)eV#)iSd2Vne5j8(rW@Xw@Pqe@4U*HO}|Vf5H&Wy>qp18z-ogGvtAzv>O4T;my-Yj(d9)}<nTJ9p#*Tz)F+re*@<|DPa{nE<rJ{WP&i&_YP&tc@ZT;nxI+?SRc#tw;zQfLh@GE5JY&mcOtW#!sDK@ijx^fAsmeb@-OQDvOqagX52uc09Lp}Uv6;3KnAQ2os!gasxi_=k0+KZ|hv1Q5#q19FJQIBsYU!O`+_tx1YXE`vKmMHIE(oySK9CWhdH<tF9<h-n&?po_qN@0ticbdPm~Ggx?YdN_O}PIPA%L3W(r0F()-Zpw4haN+v6(uc#QtQa>bR62rFSdm<-DqeW@AC2ZFnmS6cq}E=uIMRjPmyB2On5{#J0r^@O&0}Z&QpGE(9NH@P^{uBpn!*50<YxZUQNQF8-_xxF!0Ubrcp?^HseJa{dTE_O-RCdR^yx8vuioK3uV!_TWbNN~Ha>0m4CkYVDU>ZR&Rj0p)^RB*U91O0t#(QZ=FwgQ;?sW>?hn$RgeeT$f7q%j8^FHa~YeXZ>RO1$OaNpH0wocqrk49Dha4COtmO<Y;7i;K7r>5D8Xou}O`P+$tdF3>-Ghmxrr4ZZ+nn`?pcuyVg{;gFj}3Ui&d7Abnh%XYBbeFN^#Z1IUZr^D9HdK=94lprmVvL@egbRaLKK@YZdy!`D&YYnCk8d3#x`VRwf>R+Or(yi$MX$?xgrD9aakHQyjfE9Is294#x!0lQ|{2?J^ysv%A|KbdK|yj17f+N{+^%RpZcLzZ(y_>*yRnn;f;+7o}>jRa))Y-!N7tJZANs9O{Q0K+_9X@{o3(ZeOwQ{^LOm|m4AdWM;VRd!@m1H`@@WJ5gZQW}cNL!FXiIi>0mow9**gAg>WO)@o=>$?Zw*iyTQx<4ch)fQaFGWSB<#aWVI;%gI=l)&dJXaItg0@&_nh<ITyR@MTIy9#(9EVoou?tSN$Hh{3O<n7ccxaw~JMHPT%heL8fVSH{+k0P?B5ml{w{~8eV_Zl>l#zqy)N^nXMA+UpP&cbJc^?l&yp7`W&HY=`JC^`y=M~z9I_?%MvQ2>l_E=}fs@=0TbUlOPRZS|kI+gwQKbZX@4EMv7=b2-%`E%j1(my*6S97BGI=1&m0BHsaTy2&<SG*=pJxoymCFE|4tOm2$#y3HH32cWZyffTc5Xwb%=$ba;jc%EBp{3c=W)!Ps&W!ywVSqxaBF(u!ds5ZYb+g-N>=q5mMS05D{jMNKgDMt-ac-CTMk6pyf!t7ABIC8{ljD^KX3ltUe1&{W73h+9VM8hBFg<p_Za21MVc0+mYcF-rDk+pv<NK~qn2X1YFBrC@nilGZ#ya@YLDy?!=gag2dWF4~+KX~8YFVQ3c>&z&Jt|5%kc_p{|!qJ7M69sxxSJ80g#pmEwt5*kmLI%2W9!raA`JqHx>&d0Pjh-Qi=p;9-=}S`q)ilS$;C2QfB|K>Mm*BR~C6wpjH2b@|jMndwZF>S~tn_xKJmP@me36#U&QxV6Dg;6%uguF$<17W+x9-r$<}O`F<|V-4g@e*N${cM$LX{ecYKfyHBXkjuxLHLywe${!4VV{HB7RpF*Y1o|q2C9oMJJjEC-=`9S(EP#t9GcIN!8KnRV&9P4D$9BVJ<HNBX|a%mIcABM>RMBcb3tWazvL$6{Ec{IKB9qQOZYq?vOEDrf{#N$WAlze{n0wicM=$g1uEamZ4G7p*$uZl-LH0Or}f!iy}|Ny7TM7ZBTK!LB@ku@0@|U|1GJnh8_lqqa^{pXPqlH%OSkUOQdDS)qyXF(w%&a7`-N8sZpv!09$B}?=@FW<)@lfV2$An{PYDn%}Gegghm_|o)%OB%^NT*dP2V&zr_j#_~92(2K{12{w8Q09WjR6<Vkzoc@rdqjP{lY7t*c(z@8>q>FZX2#CUdAPYAAmJ9)KmJ!MNtkPU@enkF7?9EMoSdKq#!n(_{|W1g(Q(TYpx?<G1GxH=qTEi1O(fbtZxZ%LX?%PH#g-4b!{nedLE&mHPpInowvZ!YH8O<&Kj;@Wf#OrtF=tr!};-D|}XpXBQn=@hQwakLH!*~AikN`8(A6`z{?RE7X<t#wz}eQ5Y%fqvR2yg^q$Qo^|Q!h$LS6nOO5ubW&~#)T<2%91uwIVhkXPl5TvH8b=9hRQXi7#_JD38WV^j1R<7qWJb<3uW?6%iyoe;QH=mK3@mfEg5M&YolDyM?8&TydqLeTq?ur;u@L40;Y&k8Tw7q@IYRw6hkj`)E9mUl-G?KAE7|%S<R<SG9A>f038$ReiG=&rAE~`^bm<+$ptl6NQ>P=u&!FJ8Ubs$=!OS{)D=~|EoVRadx--2a=-Pc*aE&s+FV8uR|Hb5{xP<(u(ZhhDB6oZNqH$f$+!0oC)<DhUU(U00tLp$Y63)XDw{&`1kUU!=1^`_d@=gvB)kE1mLr?lkh6|ncmkIiTw%YB?TDHTHH{^Cgb<qEub8;atBPY#R!mB@%;PATi7E~B1HB{WNeNRe4Ny*jNol-l^i3jOD&JXKWtxoaeJH{VT!j2k-(yF1YDhoC(kQ;wUm&$juD;Ds1@5|k?lhY2B-bROypHQBWwCPHwy3#?X0X&B%q#<q_do|MtU-e&>!_<Y;=@S-aMoGkaAzCl!xeQ~m%+eGu&zMGjGkcqbd%hS-X;L0rZIYWiGRxf$xv6|zTT;3!yV`SlFpyD9`*C^dR8@SK>5I>vDbYbBkmd?p92P!%>Pvq2fQ~?_)*qWj|{o!q&c|?<i+9S>J;C{?_R0?riK~>)&pLtaX}=)s;@DCcEfNu6GK<6;wdnjqrvUAfF8#r)OY$0FZh<MQ2S^<@Xw%*mWeR@_ysTN{EXmIVoI37X0EgTiOieZw>dWB9dT^|=bhd6csT#{T;&JfG${!rf^C&s9|pn?>#{RK=~TiMiI9yGhWSKN2YFk28okod*vq41Q^yRiacRfde!&pG`yN7y@1gw-86n4})8(FFj3P$~wDurjhIQM`C6)5kGdFgLWEg@{sEk{=(T_y$oNNjLun@!7vj_JI6j%846AA>lXn9b;kHIax-wvb4k1#X9lNf{&qEsOURkwJpKk$|9L+Y-ILVx!Q)KXfN%s^s{_jPh4@rcJ_T-?h|2)3ciV=iZn7mhAHx^6=F9FTB&sHby?);6SxqARk2OJQrmGU1a|B5JfAq9*q?6|xx+-*@A{NrdoM%`9!W^X-6JOYIvAowza(gO$^e%E1?arKHx_Q|SCyq7n>M$R^iPFCzWROciGy9VGwu&p$;gVm1l7(Z2*h>jvoaXFt9P^;d~?N7SKw@VrKDW(emQaM-D~g_x)1h7kn;$vE*Rmom@9228&^S);iR!CSrp@N|XgsyoBKfKm+#!a>g5J4Jn~w7PYnJ0m8aQyvBw(s9XG>m)>@k)^$$EF>dd&=<JHbZgi4H^TqEqL(`A-j){aT0j!zvnW(vS>U3h+5$AGy4yS*x3*bwW$TE{Gj7j*dsW%!R9Wav7TevL<&Sq~SiN$e4aWHU9}f5(M9ysLVLU(ALnX`xPxc_ceQ_Ee%rnFn4}1{smB0-Grox8;cgpgVt5G`y8RD#=NY)3MR(avsi$FO4Y0#G^-~=98e|2B1nVEI}HgMZ`^%e5U(rz$l{!T5kUkX$aogx~^I#lJid#c^w<(x~fVyNuBea8q7`Z)3$EQwWG=W5b(W&mD+*~OEASjgEN^a>m9N#Xc&g!tSY<nW(}Nd}X@n}}(1$q8eW!c(BWBz|KTt9rkZ`jI<s&Q*`WV;J1%)8U{WC~7z2b}dOspO=Qd&R}W?C>2pJy$plr(8ekIcVkKfDOYo7G`*8BjUc=6okV#(SKC@g^#VqPJAuH|{%c_l_Xle5!|w<OSlHnlv#zbrbX;RTKjU7jG|2lU5CvB|vaHc0tfEP0bO<YDXn=3xwYX!OJ**T7_U%7C8n1h3g$k|DD?jZ;n1lowkr?3I`7k95b@p(5zox=Ow%zXl<J~TgfG<Y3a13l3R_UV*6@`m(%^6jL`1$~#_bWN9fmB(3!6?6so5r1)N}?{@P$4XFJ{|1I#*MSq(+$#q<M9LSP*sK35-C+k;8SxwfP~d^cbRSO)+QYkH4gH)bW~Q}pm#^vH-?H!XtS6U^is^q%da9)AZtDC%2f?e8dBp>H<zWQE%zWe$Fu9DMZ$J&wCVixQVTpH!UozkfcI(<Y9u1Jr<B<wi`fMFRikW81`W6*zU9cW3GbCgxrX@Ul3+}?Ipn+s^QigVA}Wkbj#V4ZHW<XG#U$I0DFL#jJ5pJ;0?c`?I2u$bi8|7Ts`HVf!Pg~U&5TIZPZkWhZqZ7w?6jxkui@b8<R}0kCL?9zlV5WOo}9V|X#$p<V)nNq$-?R-Fvj<3U?8JZ9~M_)#a$+ZCGGO>4A6~yWdQgN8;{5bieh)~;y8KiEr!bCpiuYdSRbu14Y%o*W1%m&Dsm>N)S*Vg5Xlpt;NuxO)lfxV+Zv}jD3VzZG;!`TNiKOTM=;Uh|A$HbuIPu9#pI-0O#~ziC<B{BH4XykGM7NkG{$dIZc}EkD(!gFkXfN6$6)#o$=$STB_BpdD*9M-v}`aPvOXTq@yiV}x5Naq@>+C|L8~954Pl%`lRgBM<c`c{0UipQI!vkN9;w3oJCkOIr)aKK8$c0$Fyg<~Dm(dJUj>uJPN<>MmFU=~eL=(&Cr0{*9>G9yte)@`^M@QREsArM3@sr={Rw<NI(Di?_#_$U=ZfGD$o@q2Zb8liN53I5-Ap)Q2)3|~Hg^&k$}1Eovk!|CNlXF8fjVi^*M_N`0+~$^Jhmy{!nMC^6UJrG=-r)eoy0WXE|#i>#paydK(svB7lPd;U16T>#iTVT!<Pm%;Bot!=uympk(O_IO;R%ERLBqFCIw2E4jr#Uwm_2#LDu$$C8P7$WFOg(8fBwtqDJ#<64_z!>`|@9EN{v+MDUVc@P>u@D!d?A!skMPu&IK&F#$!XPB7HQe5c8_bhQM0Fff}9Rb;N<YQ6gAk_EYT3PEqFUQ}rC>xXzJp0^}*=9KS%agx=ydHq`p!|<ftmGZArp0obFf|$<|sYIkRzf)xa3+txS$&M)J2>M)7#7!4Jk{!TSf10xifp1>~*h<4jfRbDJw!Gn+q(2U}fo)Dp4lqq!H13Bl5UYCk8w@4(C21BD1r!GE<)gk1ZNf;NdKQcCj<=v1-1r>xpcJRRCkCXf+(rl9iU%Eme%7I8@G(iY{ysnZY=y-a2KW!Az^*Z*rtMn5v9rde2=kx8(R~WS=nT4Io51<iC4q^wcHDwpC^fh1hVg2K;BG<Z&Ju0=79KysXs$S1>)|!oJ|^DEQaXHo0Y5#0mKH>By^`W)nTbc488F;o7Iz0_)s!b0yv@Ovl)-k?*`n!uNS6VET~9B8q@+vsa)qI-_W3R`u!Shx#b^}B^fbG^!Wf7rsa#%RLU*>v8FeC6JD0f5_jOPas(;7^$l~QUz<r&I8fsQ}O2%>9c+1qzPDIA~-?eR9jgyc1sD1pDQ(3NTN>d9Z@k#J(g^A#sxQz-mfAC1z3M;;Si=_&6i9d`ANbx3M9e)cea?x(gx}HoTCW$v*Tnw?6ZArNJ{j24F&GzBhU5(sn%gNQ;3iOwFLc;$B_+%EqhFKI7IIY2}Ch!t@(g2!Z0(OB%&+cW*k<fl-PsUeW{a{{4mLbeEKDMN-Erf@AWAg@rF>-uMDdv6NAdOr^|E|sepYXr7c-jjXFTFi)g_17e7C<A2j`epRPTo8(yP3P`W~)VfU2mx2N{}A~Efeic(s_tXq}SP}Gi$cUh^1Wx6##OYJpQ%LgPt~MAEjkJfxA{R%Jx2J3g8Y`I2C*pjwfFyJR3?6gX?iBJ`SZmpm+|wtSiem2GpT;r%i%WrRv^u)@t+0q7=M|QRlL|V#|2MwxHbGgukd4cO0t|hiiP*$u?{-2d1(E5EU;S7k&}%O$Bfo>WJwiCa#UynWS8M)tAJmi-51<8P>%91(t*gMFIGHmElG&LvYKBc~-JRa(O7*Z6{$Oa-s^&VPu`CeyUABL`er%vDJ)Ku!Sq5XpHCsnXM9j6cpDY8AO9U@<2}KYo|waX!Xzc#DBRa<QGS`D98bV^C#41RFx_4r@r%&J15`<)FlNg!YK4ro7|+BP>Cvjx<0k^?0=9M0GEWC!;uKFXfaZ*^<%L@Mu=%OEs(UHx%^UP*{30+omtXF{F)8AKslq=`~UP@M)T5VI24N>zcZ**GFu^-EpsiYsoC(`f(Q0#C^TW|dZg2H28t!2k9Y){K~tnu4#(3GwH86cw{@j+e~3WU!=jAHZj!6)i|!Meq@o{>ja-HjW=tr;!6a@9yBY}tj`?ljt@Q4yV52{fe_-r7ZspY|P+;p2t4b>*ZHaymeZZy+Dn~WRPQUMkid|Uz`yhajPzB@>7A{MqrAta^53CNih9qFD8UZuKF;Innj3@l!jM1OKh+|9?hjD`~^e=qeuNH&BXl4rMV>)UJRX-l;BWk$1kb1-TG0l02u%Q01_wC>mW$cDpWK$ZsEE;-K{L)UNIT?Z~r3Yqz<pmF}qa^GtTeINAjdd^W;k6Lgl!4ve#8+sRC!*LUhFN?*eq7+*RocfCz*;NAQmVp3V0N}oh>RN+7g|4lrg(=D(;?GkpdL1}uG+PKPX&+#6BqcF=LmA=Q3i8*kzrC1IEOF$B-M3E)&;U9r1ib7G1x6$SZes%`hFDGA43upTfEaE>At=mwxPZsD6~v1=ga6vZ3Ms0B4(ocFX)ELaAAU?8Ho?1a8(IV9)ZHkXjHBGB>5LH^1&6Lo0OpuDNyt2Z3y7aD!@tZ=%_4QFcox;a-S{hv@hOT(OFO0*(mF^2yxCa+_mn|)>#w&#t5o>r-Hb_UQRdN!oW%QG%N0^U1?W2dO^mZ;d3j_X9q<b!#|UDVimz*>j|SaCaE`^%h%n4B=w}!FN6tfEQC#%g8vu|L;$ON{mw2uW$L{Oui$K_J{ZJvG>oLN*H*|}?3p0AT`%30c3cISIhP8#fv^&t<Exi=7l)JLEe%0oQ6mI)4zGxs;kZf+nOd&VGXn4S5uGx-#8SN^uT@4n?ICBwKJ%!8#dRqjqA_+wA&16{kdXy2M4g@}pky1xCd7laFo+-!d&_TGZ`H@JV(VRl0O~N+75Kp*H%rCg)kPh)8WU}*dR1+nW4GysPLaZM=oI%50C`AH<BDKxop5g5fz0R$55bm9D)LEH5I8>RGMTQs6`hE${t1_-Pt>K*x0yc5Qp1H}#0p_<S^g`sIk6L`Sy9ABXYzyg3UshUDtBS!K~)||pgHQqvK>i@o;)1YgG(qDbhyy~Qk`FQoN5x-I2$ub(265Z?6glN5^4%L7~^_ku60~~tGB=@0BD<yrr^bh<8!UssyXqE3|ke*a2!q?!L3T)9p2GX#bi@ibm@tc3c4um;}G19o=2gTlw(8Gi0V)1k<<0r5<D}6CU3|{Y)+QYsvC-t;yMS?!5=AzK4RXi>>kA(zobP@5L)ZJ8mi@Uf6E=k@fC2YO~@}3)0nV;$SKi*t^Kg@`B8;#hFqkYSL?WXk4|bt9TsGhR{TH&L08R9+0)&J8|Q6}`zgXsw9=59RrEtw@K945^cx)xJ)tGI&4KuZQ_U)olz6aOEeb8B?p|F0%dV`v^}^M8pIr%<<{Kik={&CxTrW@*70ZgQrTJZe;u@NWk`O77`W=c~2y+8R*#m0R;rycqkTqr9b;Eklg>pc;v_)vun38?r*Lz8ri0(n!f;51|E@5vfebh(<E-#(sx>I{D@lHVerXQ&CtdVBDf5gT#HtH~yWI7#bORU4JXyGk2-+`fX)fifVBVR`TpeQ<odz{LA_m@o<K@E5?h=yYI_v_LE*e-A<^qW`WAc(o|VD%qP%NE%~`sbsdIpv~)GG3YLhMsIPI-)^#S%c3&8^fqRCVxiNc}{8H(k$Lv6Qd=GZPY0Rv0Jbq0Vu}WENgl>H&Nah9zoW&6V)6Lv@eQVjAfv*Xg7Raj@EiE+Xx|{4@_yeGU}ny2Dz42;)igUS#OIg&4>!DZNA~B3nVuTreB{jV>^bQBTl<@jrzo)_LNKQx56FARM!TcKsh>w@6CQa84-KJ9VIs;+abc8P-;e!E#j0%1z2$Mc2JOjm}fw+1?WhcS>G<+aE1TEz3rT;-7buRoYH7UK{%rQ?6!Qmys0?f8pl-txt)tg5cshHOv);j;;wsobNdBUnh8SX2fWZqsP8cIHinn#yjY1YXP;IvP?aOx5pKGR5<XF<>GfwbB8Vw#5bzsQMCI`tA|f@k`Xa7lNs}WIQoKq5JnMg?R}OwgkOT3SFj)Lo;4T&)IQ!;%p$<_cvdduM4v8AjHCSrHkXCd{6Lp+{w`iaFUWJ@eItj~BaF3V)Mso&1-`673godH>F?1<uO6y|?_W3Rt41ul&PAhqY^j%DA#PrpBI}?RT(+F`j`dLhzaP1(zP%|lu<jb3N$DuNoH`&?#8$}47g$pDG<ElJ<kn2$RB&jo60x^kBREB7joU~T|(r$|pLhO!QyxF@rew8A8M{rv+>4$19j5mYrsdNCCQ16oyQJ^9u?1SfI<dxNS_W)MV927Y(0Gn=_I<KE3)2Q&*KAQ+lcXg=<V_p@q{o;3L1A)F2;5|ASm<~rNro<H{tWBmw`fLhVpQAQ`Xuywz0Ri_THD)-<Z^*>vf7%bVi~#u98O8G~ol@lon;D(VzAfK6c4tMtZP8-{vlOX;XKy#MtTK352;E!2Zsdem3^<BThfE0k!6HG<%PSiI!NcBvkdLSM3lZA@Jyp8swx!H;M#daL4(49!(Q%Jcx+Cf(=awGET&<`~y1S|@1_NC*FU>CbU1_kYP)G8q+WU2-@U{^;9*%jzC;1G0A8nfU(Pb)OE}mJ-3CCaRE%<bo7GnFIFO7Gh+rLlz2vW5pwtGOSM5>rhVj(3x@tMVUmPnL~;!Xhc{NZ?6hmTA+|F_RZM;K19x%zTumRAS08lbDtm$)8SnzK)cq2g=rE(cIF;o5I3c}>+>Y2yaKP=OSud7uT09meL3Oh9;VDUBiyKuHpsL)zv2?SOp{1_0jO?|!65NaX*T;Yto2YTH$y6~#Feg<`BnC^=u^{D%Ow%);oKKz}(IHQn`S(_r{f3-aZk#78N3Q+|%ca2D3iP_pmzy&l8C!-zdk;SKck16U$K8P^uya9AoglHC7Zbhu5@x8g~iJ+kJm&PPaj?@6#FK>Wj>c4Aj4{G7}bhjM3~$Q`g=L=q`t?RJjZ<Q^bJBXK+(-bv+Q?pdIny%O_H6uR1%=rpbi{21+2pjRktXdq=?p7&6Rhyn~d0!(Fi!qOI|!w)Pv&l+(BF0cVtl^*a;Lj%^_WkOC{X4ldA$fbTX9?HC0s*k6L^l6|sSORErvsBEpt{Whz)@lNN3?QrY(7u?M5spmVs*!%3evjz3py>(P^YKXfV{pO8ZT@=OP;!jcbf}x*TYP~V#^}=;#$z;HFK_2wu05hS8g#j=4WxxMNUyC$PJ&ePoZ?y$=D|5sL%|OyUR=Ge&v91b%smgC@H}y(&|vUK;0Dr_2I?>Zi@=8d`A0S4cH@c?zHIF)Ez$VJICAY6yK!vbHBLFBfYjj#5RU(%PDdj|jL*VQXj)zPdV_J)6QQL}H1fCxWtB`vt`S|LxD5D&xh+jRqILLLo(Sr}y4h1a`4h<$NqrZ+t=7nO;nlHK{^6&trFLDqm{*~Tr#MlN1C45UZIM5k?s2_$hbT6Hzp*hHAI##bHCDp6Bt2Xb=n?EmgrED018^;U&4aiC|IX8MH1;KHU)9_1)vgt7Fi6>Q6m%tyPekBFSH(n8LhmPuG7nnsx3vJg)h7m{b?0WoINw_A!ID-w)om@o%ED9~5a-xY*fk)HuW07;ari3)gMz+7-Ip#ArKvT7Q4DH?z_H+)f55^x70SwTmjh|;2*7`9m!)`*n7RXPomUKzhAT_b^nFWrX%Zz=cn7_YJZ#$mp3#{dNF-EqPi%6F`LyTmuSrUxf}r@2ZaL*%l0h?`!|Qy-7`aTqYz13|0>IZgK6z0CAVuUv1XC!F46`DhEN%8zhk#`e_I7MMl=(|=R4JWKW-NGBNQ*Mv)0+e^;2PP_>s2))k`&=|aTVd`ucU!R)sM4K<H#2k-AIVQxM}`l+!9+1>h7k1AG7UNg;T&o37pPXTLGf3205vht5jyCZ+(MkDik*0KMmXash*HMnVKR$#|DBqwJBGVOzcNq(djjdx(`3pJ-deQ@{yF{`Y5#1phKU6A$h8+!}I>o`<kZxhq#d(HG_6Sk->(u<!C9h^9?6)<GE$<g2*7!EyM@C4jNuFvoQJJui6OXBST3r6xLUqb-)}FgB%p=WUFdY`ath>CRT`A!E{<NL%UloVmhPtM^=l^ny~?6;B=$KLy(`~iz>-<X4}Wm;C;b<1RuoQ5SjrI`wVT_VPRaM+Ob((b)3p#6(|-hT9RbOz?B=NMX`R9g1-bV>em*rD$7Qag_+<!x%$Zj3Y1EX8^emUP0#^r<Ht)4JCF>@t!AzH)zqbo+j`LQlsm+r%wFYB0@tq=AQ`Z!4)Rwe7hrSnS_nYAL7+ZW&)~~|698(12QN4&kSgXhRMYp&$_>wJ-9SALCLc@^o8oX(FMqz=1B$FKaLGic-!6!$9j7}9Ms<-E>2FygIu*DshR}|w0HqgEMHf?uIo_fd7i_&S5Ho(j07_#>6Zn*I^?8X}1^kl-$vCk)lzxysG}bICKn|EO8Y0u4j*L<5<}-*!4iw$H5-Q7pPtM3HZp75p2Y3z_DCww1L|TqID}xbYjg7m$vlr|xEf2QQ!rkD=oEu>vYp6O1+YgPUgR84YyV;epQz48f8Nyo7^W3Q>Jx%EzDDWZnW%x)KFi@7}Uc{kU0D}+HYv}W%-phs*q;GPEyK9E~oagD0o@a{sLPeDQ2s-f*sKQt*wW%J#6g4`=h^gKTqcQ>zNeVHD1qEUf0KvSKKn6YNAp?>DLCXxwJND>oGGi!T9nb5XT&*z?`vtMm%MR7|*HT(BPHcvHZAP}5-21N3?oS%8=tiW8*1OMR3f?L~zc9)EC3a&Rf6}8m(VE4*eQWaNK^JtNOPyj{dNI@7du#jYy={4!wF<x-8zx_lviCYY@HAv(v>!}e7YcXDVVU_SM<k5yCxk%<N-dXn-iYrI_bjxIo2yDnC`T`%rRaT0|DKO!fMyq^!rB4w<I*z!{mHt{ZT%o&qa1B4!BlKz`d_x9Mw61;^%G=|fp!E(;&-CwUUMH@ES9Y)xf+sVf$s>Ukdjr1WYMcy^%Oh}A@Q=it;m(wxXwk!$g!K|B*8$P-=|Kn>MKV+xi!nLlCGRg-{*L&pT-Kt*=Yav5@REVIP^P_Qve`rc&D!XYVDjR<_iS|oM02$QB}1hWaKF8a}Db+Ea%h8FMB_bJr+}w&}sjkh5HBS8CKy?>RzKOvPyvdO!xjv+AF_yPvX2?V6>07$j1X#I%um&nz|A0^Wh{3-kzb3_Q=qPf<<0QYb@=;#rkYCyRvN!<8KIq6&PYmeD<1w;?#~gv16{3qq!;|0V8D|=G0;=vKCsQIu4RA9g(pdv>Qy1TwzyPdDb|P7y2ofwU_>2f&O7)u;Qn{4Y@XlbIdKp=e~z_YNmC*)4*|$rk_nbwr_F8&9AEidUp5yjiLLjzy6ngp+V-sptoPWB{5hM5jFy*%Pu+4Kioky=uyDatc7YB%RitXe2=l+a59FGI}!kUMV32J+wqGgsyGCLE|(Gp=%M94a|x)7{#uTArYMpz5iW@J;X^FP7on#=qp`u*4hwE|p9vZmP1L<aUDqf^uZMh0)S)*-QsaFLYW(UZLyVRaNFL-eVE9TC0IN4cLGGhHJK^@n?3-u25|O?BIE?X#w42)O$9gof0mPRV#hq?WHbvn-oVJu&;I?o%Ku-7WP4;%#SkC`MMZGx|O`)$t`;it5lLH<rNLn&vqR2#<+hveYhES|@z+vv7+})BK8Z*jI-XrP3m&0VI)g6<Z;Y!3_H+1Pk1+O|HlA7~9h~PnRU(i{RnbS%&@ci{fnF*HBcc^?R)53HpY!*{p?VYR0)(sBu7e0=IGHJ<oz{huc{3=lJir8_}Lg>D{ikTB@aUvWRaONAH$T{X0+5a9bg*SAqtx@G?$;2Q4`iY1&uCYPGH1uP5?pfeSFMxsFp9uiwOIOVVMn9!OMF^Q@LF-tGl6O8zHzlMVT$<s)(1{@~ZKyEhQJ&eVEtXayk|Wo?N8n#59GiDP+qwDye-N0yZ8gS<Rbc5F<}<iY3j`psc=^e*yIX+3xHkwyz7bC5o12VTk9yc0KM-7b-wuZMn>8-pm%)p~Z0c18DJtR7uf`Mh$kPG&O=90NbT}C(->B&4zs}}lvd%=DG*kejK@G7(*pXNrY>RUkUiCX1sa4O7)%N2+o(PV$@l2459MEh_y8aJ>)?6AjVRq=PT=XEi90j2v*>||I?r}8xE(VVufFwDVkqD|*`9r$KYez<%rYt1me^@!(I{7>t!w(_oV0NNyh_>DCln!!LdTTiqxGQ35sxP#=xsT_w3zjUnd0e#xR);N`Y_0zU;d|xBgQBhr*%qa9q!9%=5n=Gt*ro*M1y=Kg(KmAR2Wb-HZhlCV0~)d-jDqz2L*zVjgBm*1c-=cCwB7ha_k*yx>@t%;xuj4P_wRn^EI%@@5z<W*D6WA&b*l8gBH4`7%L3kQJAJSKm?Jxvnzio~B+ln{fMO`Cutsq^m%0qTMq{|fx++w5@E`KNK=2Wq0aE8J;KSRqepZTfU5>3$*X-UAj7L_%q@L8<ymH}tXsO-Kr4J4<R4BxAwpko2+{?_Iqm5=D2&4}<Rec9~7+C<NVMBS8#_^NFO~lO5tn>!VVQTm_&o+Y~N8;rwAp>>^;$kQyPh;{C2)fz432zHjAhFGNmk6vxtTm;A1;n3C@rRg@kdjl+REAIW;qGMXP-0Ho7+w=$NE`}S%nBm%)DBJ5zIQ{DcVHy}?$LE(*jbGaXNpk`1Qk1>;R@V(%Xxh@F(m8Ps(hr5HTa(2wZ-*sM!_HZ(13z1(ZSvF0EX1JSO)<5{<G}R2VSHTqo(ls9Ka2s+)APspa3N)xsBc9^VjUI%SvkJPQX@wNGH3Wsuy~e@5tuif(&VpCaOZbME1M1Xs7mYU~cL_pu(iLrzyP40JgcXE)cP{0Z^n!nh`<k$}rs8LEQd0c=)G|8@A)~!H1>x%HFg&`Mudh2ZjIu00D!f0Hpw*09NjJG-@i^DQC_?jzQD4NR&mV2}wv#N<4b<0kR1Z$&I;8@?~L?7h2PCIb)RoF4JZ1G^h1?wK{rPV~j1<9@gGhJFV==xj0vz$!Z0<Zx+~GGX0Zd<jH^Nvsye@qcDY*6GwYH#O^?GtRK9Xe!Uz1waofo`tEzL*+Ub4z&aePH0#CEavuKg(Zg6<2nc(D`Os_2+d++4<{sa^6UF$V2veFoaC+eESQgKFk~mYCXJ<Q%TUn^KUk@PfezHLjPM>kZ{JT14DF$(E@awa0G<i9ivWPX5;HX4_u*6{-FmJrd)C%nye9^bo9e(o2>Pkt9+O|&EwoQ6KmI5W7RuT_Kizmw#;s}62V<Vgya9ToC$l^j%Kh8P}qNd&(F9^4XScxniRJEKS`6KtysJptZ;$D25MarVZ{>}!lV4x;BXD*~BVVb4E&*Ql6#F3|i&`-V2*VJ#OPG(<f=k-_HzMK}@D*Z%1*5|-Hkd5<C8I<%MXi!CcW=wOs+hE)@%L|$AWN>c?Tx52!FoWlLWN`VT)xP!mPbYzu4HoOSZpk2uSyXtksbvM`p_Hs@)`@HNzTk=Fr5IcL0vY|x^~VHHHODZ~qt;$(hDvH_M^!yqG3@!kn=L?{;(u!L0ur|4JE2efnXH!{NLnYR_c88yea<;M^UVI7A7!2(VY^Yvtfkc@-q3k+$2HS5{yoae;;PfaU@Qw6$l+AFO}DX7UMB+&td98P7s?%?7&lAyv$An5B?{_E6;g92Q&$oBZQF6%lL5dGGe8ys0O&DH2%rDUzYz95nO2|Aqqs4y7F!^!>y@CT*+LgHQL3CV<2@=<u=F%|J-`QTq^j!hT{?)2taLc(ITZl`vrqseAd|>ru~0A+3x-)F>U*Hu>X~Lt?hQ(aC2J@xN;MnAYY-dlsf(m3s87KXU4tE{&suJ1${{hxV^h{vO)>T2E&qk-cvk$DgfUY{+Z~u?d^@_5mnPF_mj>PzY5@#4hA0B<dhw0>-)}Z`nDxz_Q;M~Pn$`XUWHCb&1S{N53j&3sJ3Wc@LFOj}IF<CQ=P1bw%Ar)yAr$>-39jdIyvPBRii87DNF)`^N$@-q0e(iz06XFG@kv?D5&^Up&Oz}NeofXvO`k%wPXfTXx_*j7zd+A>GKoT;#5M>`MHx}yL(`sCB=oFH6+Xoculm>pk}q|CsEBcoJ&VkwBgqdt+9u(%q;Vx;;k%SVV_8nw`lTVF&l4Jet+m>n{+T`l#F+pZojsNb|EpB1o1$}Ki{8rCS$b!N{ovloVX4C|j9C35VTCL<-J8r4F!CYg8nd=oxY5t54w=vuURyC&w#*lI(T2-kzu)x~Sd-w!*;k}aV%P_4lxYzMCr`}uX?nIZ*}$fG6w?9V8EK>H1fsK<T<?fIdF5mx5>xp~izOES@Z-fj`)8RNk^x%=@#eERp1prfK^koWxv1UVkDTVPy|Xcy>b;L1Q1qv5?4%9BlT&$)QIc$tW?iXhbB0&cE<_};k#3lgz^}E$G6zPeuiP4<qqVdpr5am;TYaN1b0Gp?ay@z43=LCSR%2$3x@Od;GoPsB(ZiV=gD=Z=)^SJ7RYKr?HY+I7jtmbwAa6y&1ErX&Fo7HN^{g0*Qcsk}ieQ=}w^sZ_Yw(3(7>U~(5mg_Mn%m7cAn;&pt>rLE5CwHb{r2a0%R+tD2-C5#QN>S2F}vhE0nPmUe~(?+H8yIFgJ@BpsL74vP9&E&GxqC{Pxr9I^tOo6Jom4Z5D{p$7Q=W6A%Yyf6=nk+jtKJ`VgVE%VCmbkia);rEDIEhQ<b0=Q`(e?M~s}+{e6Sts6fp=p!WN!1<H#~`dK(JPGH_xY0TIU-dd5CQ<^#Hci4y@G)r%qKlw3g0~IN*nnMk1a4iM8fH;8=3nhV&e4HUMAT7T0DXpT&Fu$zhv;Keuvw#YBd0Wl=in=AE?SpAxpy)muT;!G-$jv3ppC!agwgcc4W#qESJZ6S}j?lIJ?YCsJrpcvadqHn<xb?YQT!<avNakr2K*11}JZ&|xDghF-$|`?}b05Q`T7%Ul8;|+`+?!8UjYBq>1p>x7j9A{qEo^H}rNl5BxKJ6$&WHOA+E3-GH>X^=eW*FQNt6#lkNJM#jlXWr=%VwrW*DD%DrLc`Sv3pY+&Xz09_6?@Z-8??{msvlJbZ#V+b!?dudaB5q2jmQ)D)#ckx<6QrbW<bVYfm7a$V}m)aO`Of|SS@l+;RoL8X&K92KO<r^MvGx;TEMQi!IkfkK~|TNC%85@wMz=_p8Hn0gD)-go(~3rcm(Hu9FqJz`bOc5z~+mLBdWM!w@KApE_GBGZtxCHqB<rKq)AM&@b}uV$8fHB&?^O5Vhd$b3p<sjnpD)avXxNI;0UlE-!N4Pez-t!S_;Qjn@KoMl!$vP;@UBN1hCQ^4^@pwzg2nH(rnC;SaLlg<4Q(`WfQPm+^Jhlz5poPq3>RP=HIMw)&;UjUNE{0;-UTIU~^oZzpr+Qf8QGlXnwej4GJ5N+&dn)xovN#mwk5S2+-{Gx~HHFX`v<==5z?)ip^c0y&qFT&g}tR$XP;!rS%fIx~2JEbk2e}H}UWxD(3@exf{WUWHM6sdHTk?uA_QNaId2Fy^Me{zvy9-ie0MEp$8>Ril5lzAmT>QMn-26Ts}p;lzzzN6dzx-A$9+i1x%PvrnJ0V<VP()xSjLg`sJeap2{)=V;0EURHMau-d47U-Z$h8S`t7Emxys6hyV53*Ks5CBQymQ6ql$!y2})tp*kL*PukLz)nc-%}_-ky?YnkwNw8ycqLTFpe~rzo-@_V>N3jIFP$W>|G0y#(9o#L7z_TUHCI8906e~L@UKBt>oM#UnezorUL!M={Z2dxkoXOr^tIK#Q@F+HQK{pr&8_QO17x|D09mky$JZ#71oMgdX*8n7#$MaT*<<WVF$zyJBx=*l#&}fiwh2~ae8y}ET{kw3>=nZpg)GzIAE~`w*`=dkjEP7r!b4rB#e_sp~75Y4uV!?NftL~G<Cyyse~~3Su$!gH!C;*qAgpSrS)!C(-FwsHbw0BA6o*X*@H~wDq5_zqKs6-sDfR)TGA>a@d&`I30aB+LYWGmu^u#~-G?HjdPq{lLcxiupjFRbuA5>)6<d9n7E00^)Iu(>P<i_xAK*vFt(o<SSKZ(3t;3&QI=l(#B~#2=3_uUR-h<OrUiXurFAsP%Kw$KS5aBdFTTH{yNVCuMFlAGDWj<iqTput=)9%emi2*MSpbLhB@T8MdxKTqb3CBtO#)5n$vN09IK%S(Pl+K6K9dNL|W)_U(EMZJQG`O55(un>S$j$2pt#iJjy^aG|Et(Gsuft$qL$QASa*twICXJciX24mfuS_Q;OF}})e#3)gIifPms~6f#+?1`cGQcyv`oW{~vyE`7dU^)Q!9j|c<MDs(oYN6+b!u|bid~}dHBAd2DI%3bw_+7_h<0>tsoW}iaKSkmf?nh!_U|PTO324q_&0V`66$`D=z;I?<)==rAAexkJGj04OZ7tMh}?khYsN+roB!NC8$idwDKp%-*v*ji7vkrI$<xurn69$s(WkaP-#rLD_IK<+i@QrvkOn7!UA`2*SRA3f0Yjki#4L&p!(p)?TOq+i)k%nx(Ma@qQLuA#)#}_Y<`CK$=&|3g(dHC)Lx!8&8wZtG-D$b!Q~9o=H>*pO4^tNESkMAab5#vUla!fy4>c&;5t-^2Bw{%M(oTAr-q5AGRXH9@tmvMvaAv=oW<WGfxT3z(PfVQ2n*I5VK5IqcUZy-BpQb+=J()!KUM3sQ5UtTm-F=ywJARo&&HlIhO+F5uPBZhe_J)%uFC~ro@WQ4k&(503Zu4$^0F?It>)t2l=0gtW+?cty0id_QeYb?JT_`z13i;@B*>&*Ucc#!U0)?W~5GlAN2lrw(t<yZnt7xS;jB#UUh~r#2y4_Niw7iaw+plE{vu18D($(2*KHL0f8oYh&S2_a~=#nXtAGSB0nQB+iLx;8YDts}6bLP2qth~+G(3s;iQDP_wP8vIm%%ru{))1WG^%q#`w9Z)w@k-K{DmSN`d<tUPO0Z@=u||7?3N<MD@hL)}GMdx<FJ1R!hs4+LW>vEx8VXaT;w2jhDHVpyl<)V<N>NrCi?G!w7q*39lr1MZZdDI(1qqr;w*`rCfpJ?Z_UMoUkogF}UCns~$`61Of?KLP+@kE0m;`f=5SGwLwD-fTG;3U!nFlAVJLZYeVvU@Wx}{a^xUZ`*8Z_&2q_9f*Tp#+Q&&0+2qWTA>&gv3r{!z4O@4}wwL|SUFmc#F(_Kg}8<Mk@YqJ!?@YkemmtRRg;X1+hv^Qv%#X-5jr74>=6m;bS-D+tQ2{vqm>5L<^5mo|O@Fca&K8i;jB43HlaR9HHO2d7gfVe!$_EhKLU7dUVubgv?D)XkCnrQXvqFa+>OpboH#0P+pk0`*gA6s_`MK3^V_C`(5{dvhfPy)E=z?7+Ge0t+hkE`mF|D-=1P6J8B-;%rM5kzn5GE>!Vl%MCzMr&4dw(=o>yJkW5wSISd|3q^Q9gF~AlvAx5W{O=$EU3sQ74K>Qe!&6M$?eoEPqURDS=)M<|Xb!0Wl0)F@oXFsYW2?7^GJyHr*6qiR?tQUOo*7vG*;8$><jDuM`Rc2bz%i>^|5FSfH6|gkn$chFV^W0DE!DtEHqtk9)%)-gI0y?muOS*RF>6^CH_(3MKrR3>4L6WTp$UBL1X{NoZ?-uZex^y!LJ!t}+3QV&0~U09v2=@&Hl{~O!xnoHZ6bNMHw8I_yZjFJ^+1~}SOST0KW-9-O!w?Q%DUb{#W$q~6*^szJq4-IUVvO!zKCU{3zuWghTx#IMo#mKSz7>LR$|%`i%_350NL`HO!IZadt%H&@5p(8$eQ^Vjciy6<wQVC7A4PqyB?~uo!FFELr<Z5t!{`YxA%(lJ}k43tu>a1!v~NmNfK+8i#mBHX!+8#jueJ;IeQ)7H2!yP06=7Lrkk7bO8)n|Hz{X_JDZ13j+u|-yzZUK*<JP=G}s7~6gA|^uXPI0?^wqUa$6-2X%L%<lOKHN1$uDQrNIl|V5YK$LAN*w4gfBWP^A#p4L0n$8?jmQ@quQU-X+^>4cx+?G^0ciW+q1ZfsajO(mPTKaJ4NlnNM|7Fr^xzVmdSK%0jxZ!QHxIHvPd!(nNh6Jc#W7H7Ar0Bk?*CEE*xO8}%C5-pyBy8;iD7BzLsWQJ{MdVXSo5_#W_P@$>w~uo6d=?NcICnOK>73`r|H30+|uien#WCg-kIml8huz8<o9ck4TwsnQa$5ENCo&J6*Bni=wy0P&0yL?KXAWBr}*O#xmj-#^fIl(XzM(!m%iQJ>?mHFGMw;dQz)9W)1#G!%-JqBOH7Vqs10`1mN_(4pF3?7p(Xq$fu^UlqZr?C62&m3cH~Spt%d5>ZlIXso0B`;0BLqwnV(mM6$_mnH2{BOXOS4asM*0(nG&qR8J?d~c=V`qtC$98AUI1C#s}>tWjI*}#6k37v&2s_1~L#EuljOHT@2`mvvn^+?O`VN150s6BbWHgX$=qjb6`eoXxQrumas05>D%8)u;pfPdb-PT}w#c1tOki}dlY+v*`w#X>x*PCa3ayzz}<eSA<s0UqaY!<gOqCY1=^M(bA&`E{z}#nKrqgzIv5ou%F6Pr4wHx~_o7_t*x?#IeG#c@nRbhg*`os84V+#?Oca-crA`K*Rk+_?Z~Y0n4CAeZ$J%C3)k)(AWd3NI_NhA?!92$kvcjX?pY6TXsmS92o(t#otZ?Ph#g!-CY#RU$I>^YmE3T1N#xrdvqd8z5!PVnbke@uMJ&M|7D<pH~$j0!R_hSV}W%y@7izQ$l3yvk1<Ox`XQQ)gMBR7uU*-Ltc0ODZ=iD0_lB$CNxT1C4ImZBii#kvi^;QdKBk^Z{?O*xd?Bt_2y3N-cq`UDvABu&pN5e4oJfVz=kon#x1PfJ2HozhQT3lhAy`<0>(88n-m-lS3Zl6NLd?M7N%<o-Dt(?NcfKIK0eHLg_6tbM-B;`v0l)xifRrmMa`o?@>vRRYL_4i#;5;tEAstr-Eg+Cg;&AuoG>*hz8wQ;yYW>m|Dw#gSh5|2qag%syEq;v(DVm3V%Zv3wxRPI9Q1OCx%>-E15;1W>R8bGavC<3o=oYRIkhDF6mPSJgY-u92%2AqbbN|si$QTS3-d6&SJpr^N*BzDL-Z}J6TKIwO1rUge$j1hs=~2s2Fby!r6UFV(u5L^YPjegMmdwJJ(|x${qz#U^7_xqK#xXS&{Q4Qv;|J$DD&_}QFu>;1SHGoskie*Gb-?r$anNkLzKbNENCr6qGi;Yq4R+%7Jw(gP|F}$h+C-H0zz^{oYG#T>9)m_3Xz3ffr@*#LOd2y{N_Vh`kR6{viV=PI(yV7TwH)Z1US)*_P+-@@n81vCD+oULwvw__0=<{DG2+gfiyHilVyCQ328;L4f?S9c<gUL65I8IH+h-->4PH~*>B)uB(kGP+)^*c;3%|LmA|a%jyn2$CM@n5Zpg$NG^mD6GsjOlyX~NuZz);-xY!UiYPf;bM{fw6TFMW=8j`VG-ftqV-Tn)i=|CG9uxlPzo0FX`ws0Vfjo(t6YvsujWxw8^FkC?^8TJJ@Cvu0Fa3CBv(jt(gKzB3{cm83L%f=t*hoSuVPeGH!4U21x?Y%JH1aN|9iP3HeBn`|Kig^^(msu<OyWfsITsNp=c#LLgZ!r<J@h7|k0T8Nq0JOZemgVH!U$I>F_I|;Nj(!@)Z4Ad7UdbDi%OX^DgTVrvxy;L~a3Bq_H?~_cEOpgW7mi1S%P~MhlFa`-nYVWaYRy%;S|5pYnM+iK)@Ew=J{;sw!0o-Z%rQ&Y_U)zq<Ar_51CVs(e1LvN~W3H*o8F|?t`hh}=iT1L_9JD@FxqRFz4HXOEKV^Rj#Z-=xGfXtv9Rf^nA$1G0>pZQ=&Y^&2_-+|4)wZb(_AJGoLEUGnaO0#rLOVfef}grSGyUm(-TZpd83$3LT1L4Ww_h%6q+?L8Qd&SW;mY6uq~w~m>t!zwRTA)V5ui0*-DgMwv&6s32PWJO#<#y83CLyT(;>|5-{T-JFphxGE+tMETUonj8R@SKLHD3z-wb&^2GGI%M-{Fbr0qZx`pi|o@%8fYYf1nm%<lH2xOa;KDyOpaRt{Ot41}5LNDqm+&UAl@fjdPtV{3X$Q>zak>jx-B`j~V)s;{2u^a8x&N!d=Ie_(#7f_`D>J=@k42esr0og!8kt5$=~#DwY-kZ+OrOu{+H|K?e*7OYHEva<EnXuxBDw{3X<?p$~T+Uz*XcphN03VqTPyF^@94>vsR3l00pUy8+^+U<T8i6nFiF-Vb0Bbj7dG8={L{V=MSpmj`_>u(2w{GY4JJl<=mnd&a{NGzeQJZTP5zUor*I@I5s#qt&J*pKn!9lDYl39ro2za3;!1*Dzj6oEo!Ne|yVsj3Qn5u$9uiBXa<m(Cb;M0Qo}*CQmRR8d4HTWn~^_ZD1c6T!+)vPMF3?e!~ku(-@3dh}#>yw5Cm?#RvU=03*~2O?9ya&fRES43p_VLl$ddKpy|G!#LU<Jto@&_c1WKwsw_JJS#<lK(F&q&3y9^cE^r_e9`|t|hG8$j0O5R5ZEIRpgALs2v|DF|5Ip_DiFrS~v^*9a%sOW*ER$25JcIxfAj_mRTtJWMzwl5i^)k$Xe+0H^~ggRqo0owJndwaG*zIe>OF~Vpc8S!aBE6TJxvP`?P<tZAlfQcN)U%ZuUoo8J2)@Og_q1{XhbQ@Hi%MxlrkhYy)*WF^n&+t(24upSpo2(w+iKDgetNIpW)9Cq+4W_f02_Qo4YTO&(fA<j#@BvBHJ6c@uSx@fMgD=3cdQcwf0|=!Zq+Bj~R>iTP5-TjJnkERLjppx4#y(|uyMMUt@365sc>_;1cOFekp<?1_ey&r6n1R2KYIiv&k?LtuE@K;r|5H|_llypM`q8>I`Dl}3cr)$BZANIJNXsP!I;<B&un@l6%dlUxK*7nrFnTAdsI<`k9}yvzIOop%u!g!?E^Atm&on=`U@vze^UO%pDdU(@{WH>@cfMO>Fz>e3slIzgV5TmPcRxD8BFa+Pw!qnq`R7c$DKF#qcS0R0VHB-Z3mHaMgQ=f%v<v?kDFS~h$XSS)sgy1ctpzSLNJ(@(`E7!nciK{-^%okPt@pZ|Pv6C<sgSOf>b*RgsYTZgQyMx6AS2~VK2;R|D8)={1UoS8M!813X484=-5{2uIhfd=co;ILu#3`M4|kO5QmdQFJU`L8JO5vxs$q1mtb%Kx{4sY+b=&Wh2M6x`a*LNjDT{DuMAI3Xt{0C$q*SunDl-Ca$Ch5QJ8OaY6y!&1tWl1#}#dfTSlnF0R46hc1&ECMG2^k<jLCnD=Bt!!%QL*Ll5<v3EsHB&Duc})&9LdF_ALwYcLyb;d~yZT7gP<)ajE$_ND|Gig@9NbB+7>P-E<OUD$FXiDGo5Y$r)2XK@nU>5Fp7Cfpt3@HyFl$PcRr^Mg8E11m`O0-D1ga?!tVf%1(dY6ok~C`NRh4CkOkF&dwRKGRCYPgu493p(qg*=ev%EW`qElYYa20LZ2ct%#8g<4Kf|SVdDr(h-M)KfEuquAAhz1(qbT%_1?ZSr{K8VWY)4b_6hjkB`xL#2e{@A6`5T^~QA)zVDL5W%HARX(K?>*~RyNRlMaWg5S94nbqY?fM$N;-Ma!SH|xl;u3pf)v9gRV^dmIsHqBR1<Awks@BJ+3+S)zjUKZ$!V`l<u$=QzyXHM$$)~7l*IveDAF>8e8-p_mFSI@*%_Zu;$wTKxu_&s%tOl1k$sGg^nQ_0jVDU}d#gj4#3!@rLYBU`iK$50y-Q?liLNLj8B+Z;ri;)lb*^boWXLXDk%?j9TH8aUGpRi02^pJDY>J^UFC-Yjgw-OhX-6OOna6K;U1plHMN57EUZ<ACQ~SYJYcU^a=uk+44VYwzPUd8M`#Q|T(*$2%P~N>Iy2XkUl_WFwxJEBzMM_oA@InlR=@-OMLK87r`Yh6yam`#hHSq<}LlqrU%`)0V#@WKgl@iOC5k-%11*@D<6|ILFF2Iucd<O#tJyrc8E_4D4N^&~PNG(dv_f*v}1Z3)OO*|fxuBcK)B$1-7TwzBiVFV*3a@S{y>a!8Kr|qH|t)fCRlj11!;#dN5Nqaxf%;y#n>GFb9j%eFVv9n`Al8z+AESV~=ECXYITYX6+^?Eig55*q-T|4%)kVAePkC>%_WtkznGzxL4rPv6~Uu3$JZW4u8o=z$+p6ViqHiPhe(cbx#YYJ&d_?jX}*v`)3^s}!1OOVj(<#3T@W^tkU7jMCp_`x>JJN0j<L(<H+HqmAX6-CCIdDTRnT{hLBmejsavDA?-#Oy(baV<z0h)Ru?OR|)7=iA@Jb7;uZEfb=D-cr=la^ZWjBaD%W7+lND)FDN0{PoONqqwz>BP~OGB1x7qU*(TnM6&RQ5q4Q3NyOOhRWysIn&LAt8rSRByd0$nCwPERtt*5p$02aSinXHjnvxtTO;F~H8G0p=%rA?anbq?qpO$@u9;E+7{vfMPifTkmv=Z?Rp=VBcE5t)vl&+xE!d9k@Q8KM^DCD!XT)(_!QcE7O#Wc2*g?q3w6Cnht)|08v(<-iGuVyjZ9ebx}C_Us8<$9u*ise$S=8WnYN|}hHNZcT?CdhMGjbzbR)J+S*#r%^=L92eh$sbkfL8Uv=%!e+NvE>xY^*AAkxZ2a?nP;kQi8MM>dUXn66%z8NedguY%2Wz<Rt|jv56Ej~Nqkr0bTTw-+tb_#A+oqQE@w8eLX@tx`Sy#iK8_7dZAkJ4NI~<MWaMZib+J4W!_)K&TNtGAkQq}yRZB7FM@043xHBg5kc7r)Ep%m=Dw1SFJO}FO5$UN`UzgWUQuR2c6UpDxh{iU}yeNs>Qxl`(!f=Y$rqLxr3#Q3yrlB#3#+Qm&%x=9yGrfvtWK2<!$&|ycQoTHRf<uY3bG58x;fKdWdZKxbZfY{6d)%4{Azz9-5!*;#SEkiDS=CW5U#W;nB$1}!d1O*rcE_M9Pv)MC&@yC=Oh}y%mEuy#wA$`NVj0CW!u1$t*rF-fi5)&VQKgk;Yo~%E_EcVTd5oX&u#S1qXj7!zk9DTwghDohrqxU5SC^<=*JqBHuUJMRs!lv3RraVe#fBe4$8zTK*QscVY>yO2)@St3xUnn3nf0t~Hany^_f=P#&xv{%9OuM{km&VpSl<*?hfr3vE~-Kssyfr6j!t(;^lzIE>$GI$Ijp9KG|EvT-YKh(hGJCL;)xGxjV|^=iio^uu6!o!Y!u@SoZ4rku38bwWR!0_G_0X=c=TB4@=T13D1GVSas0BOK_VnN+-@ocU3#$yX`jkVmyNhckt&98I(F9gWGUZOrp-jZx+(c&<x62IeS|Ptm4vaLC^!x_h;B};bL!Xn#rrGS-;~$#NQNpt5;LX9+KnSzjP@W|ka}V~UF$0*B~zJ8$072h<!y6|@R#94akcF$_MIbSqMTwZ*kDQ&OV?#Fe%&&+Z_<p^isF4LB4WfdsL=njAkV;|@SrpZ+#v*yb`#Mdi4}^8*?2gy)xP`ixDV0bArvm8Lgj#hLl2w?7Z`v84mdctOmIO6S_lyW35P!e%3uQq9DolbC>Un2Kn9iybifL90AT_Tco0FtApi>)U~t%ARbQYmiN=B$fAJt{L?{5Afun<hU<(yIAfokwf(Rx6;FH$gIcpHX1ZvEuWXK>KE(*XPCX8Wl_**I{;4?Xpd=g>d0uLxGTrhwNTmS%t1~)?R<Ks~u6FR7%073~47Dzw=@gRcPAtFSG5Md%X1R#SFlnW8IX5etxzytvxfJvY*fddR8q#yzZ3Ke020}di^fB*s<4hIVe(BMLa3PbZ~F&oRIt&rF%<V67n0T?bOL8u5(AQvj2v7T_~z+o3Cbl@<d0~uU!n4kcH3P3Om6hiPo0R$z53PunZM2H0i*1Pba-9Uj{@IWY7O3(#H>~NOC%mrDP1riP$@V2lAJ%I&>gE%s%K*17+Dm;(?p#up3SlB?qgH?b52n!6n1(2}82P$|FwLlrz!NkDA1|q0{D1_z1edzi1uz<q>0SSOW0uIms4HTe(1{!F<fgN^`pzt6H(7_=9@kW?{!7`_q5+fi11S|jm1svD_1{%l!1P;*Rz|aN?gVDe<U<_m+p%xA+0VNm?GT{U@&?goqOyGcl0tz@xT~eP%Nto<s*c!g9zGQ8Xn4=)GF*2%Gjk7l?&nwEBW|i?fL%)@(|JZb{%6PTL*KF5m?n->oGoF=x&ooU>bQwoN%EZ|rX}GCmB8yAkpm(M<4eDbw#8^f6kA?MMD5;Ph!|})RFi59Wg%T%8lvI4&cT<lPEmg!5GKwdG%JZrpBP!bda#g7!mNRxwJ~BEcF&E>kjIyLPBhi&PH4^7nr)&OtDvpYLRQHFa3AgKNTDZ>4HFQJr*7Ye7>AyP3FDH?&Vz`D#(OQn$)QqrLiB~O%VL}$RH9Qfg+oW!wt4=<(o?47w+K|j!AzG0H*V(I1<u$tb)O-Sw!l<Nft%|1s0uy8b5EchYBB61hhapnR@BwsTNL3FFMB~^P7#6}gils1wVJZY500zJS06^8u1M%7r6TDAV%xOz!)HFbx)4LQKJ=Uwn&QduHGQ!>}!WJ*%Hk_F;HIr`hSRC)C?qG2vaIVPWMMJj!GQvb54{j#i3)uZmA)e7Y2ycqvZKfjeJZ{oh=ZYAH>Hl`Z9?Hl+)I^e0iYCNz2F@5gU3%&4;ZOD5FKeJM{Bu{D!^+3H4?`HHZ&KQws+Rpu-<!(h1`30bL>5uA`;>K374slmV!ljZ><H9%gBSMnsLUp;t2^OFIpmJST@(UiD3^fDLp;QT2pm=d>6IwUV5VJQ_7);5-YF2NbZHqY2&6rfntHy%B4{B+?WRbSz{)d;z#+xcyhVRO1d`?19<_H~DMI$~z6zZo`uzsJLWj?Yfg)46V1WI17T_I5%_Pw9i(SHOHzkuNlw0Sc>@?Z-AKfrgaU^8oDL8_lPpZ_=t{U*8nd$GDq6PDMhG1$3Plx1f>6So^a*?sy<`rEXaFEgy6{I3`#c$*tM7}7jCifnA=@UVQ-jZ=MYWoBv)VjH9eYU{W(&YuUG*=_4Jc)z#7-KiyY62dBDDH@N>p{?XOz=!i-0mOFNQzT8E_~n0Hj)t<MovbMSdYdnO|;d<YNrP#5zG%a5q8y4k&@)jv8ej5pt5Vr=(|&-QrCNC&>qN5f}Cg0rOABe1%6);C1@=l8Y(#*;$othY=*Yc3RJzSE#5S7u^#_F-IHYdI)nyTT-<jCS}%H^q)f>Ai|N$)c4UVczv`Wge(ZB~fLa?};4K@kvTt<eOY{j{ElCV+4sEv?MDgJO#Y<3gf*>jhSH5~iUH2=t2wqCZ83&vzKQ0Z;9V4~qsgV(u0Rxe)Nmf0zhFA9??C^+8Y>GB?@V6(zcqe5SSfDa+6MsBq%_s94*q3uIfNaPy{=g*<Y5HgdZ01zWvuJ<rZt{`Ca;*^(<2`_Cn1UMP7yCzkUFxfAwx~UN)LfZwXK|Aj9ZX|l691D;s#6+9VaWN4WOOi<ib5ARK;jLnjh*N;m{F2XQ2j#?Qb?CTp+?~hob7VJ0)(gnK}zWyJT;aJ?})9_jQP_X9W^<`Eo*MEwtgfGwp^^ty)-jd#BPkE`WsOVB>JD^0qazxQXFvhI@UnK+lHAFwA{z5`j(mA@k$co!JLPEuK?~4Bj{4zR3y4O^gKX<)cTX`T?}CeeJU7;Q^>#A=jD~KdRJP92v?<v;_>h3j<7=AVq3Z|6wW5ih#o(PIoWmv4!@l$VzQMnrG*tWM?jJ>RqH6kC^&k7&NQvEN<nFBvjO15JlsY-)-pS_&57<)ETL?ihqd*DY(+%$q%DsMlvS?UFB5x2ZyS^OIo1|47c%DZTj#;7r2fX-IZ?SSk3$^{8yS!9)_g46-q=fzHoF57QRw3^)3@3w7ZX+>vzhx|6CJg3(KZS@0EV$8w@K$Et3@8?$^6$cQ(fNqhjLXWRt=iOwHp$(vsp*K+!F~>kB!)kuJN&^h3)^AK<q(nZ|9ZHx5btbaF)_MQtX3`+_5T)9~cNxG6EBkg$j(=|0W|6HbA`SS!~MzCi-|0vtOtQwsozlxvB%5*ea3H8;KZ1xWt`0H|dI8@axfLF6y$9yo?I02NZV-nhCDXJR7v{#Sq=)>R<eaex|B<M}o`PVR{E-?gMdn(63gM;Ib-dw38%1hD{9nJ047r_?f?2L)kJVP;`$E_$DJ{ooIAJs3cHxFfs|e##$-3M-uAU5#obi-l+R-a<#|44D!(EQX;)aBoG<#kHG8~*N68Q9{5-Kjosc;EQ#u@p!j{%U1=<kBoAbk)OFrX(rbPyDM?OU5`~4yIu3)e1?u;@s$(HANys6siKM9|t^42p)F-aS)8_-wjNHRF<|JbPj}n8C0$asB`yE(|y6~K93>1~)&HA0rdydU6S*;dM<pRW6J~&R=voP^XRVCQ*vpV9R>J{T}v}ri4kb-U|-`;S3P%r-TT<%bL(iU#WKFJt06`#bymg8L#(x~4{xkD?|3nmae3?88B?|h}rln-#0z#GG+`VT^s%`|4vqE@FO(KQK~s;XeCiQ4h%8wU+l5A&=*;a;Ean|Y?sEmP-o(^~F(IA4Lzn*`Ef#5sF$WT1Oy3fODKg6dW1(aQI;L;woPaldEE<gsxaxcu2jHZuvlZA4&m6i(5d5NM`6SFIQQ)r9`Q`+xVU70xvFeD9kxZ+q!EU4(Wp2l33N>rIjw<w>5``H00dSzydOD~n~k<rNHSE76>{!v4h!E@YU@7Ns|xL$62}6Z}3@B1yF@3i3YEFBF$NoPG*LT?A+%H0ya?YZC2P8_MRVLNt^GzJ!JnMd90&D1)SdE~#1XBjE|U#@<==PO@miu+?}|;GojTbi+5ZzCJvjP$x4N(3HHiDY!dSYKtOi$bXhjNpdOj#3Mdt!2})d3#K*P6V+vdhS^5-$-R+;MKxT&Guf5qWhws$=7Jaf?xs)V6WAQ&841ZTZSY6a<|<Nh@kHS|Qc5up)-lOqJ_r3f^iR)pu5d8qP)lU3a#08OGF?*%*KkT8RkRqaK#!6rGD(T32x`LV5vAZe))bKmT(!Bw&i2SJ87AoXSkgT$rU&^!RA%loy%q55Ehmr13{J24_H#@}JRCeXP~#VzVN~XL#VfFV^n~E2@7O<Cms7tvjsTSBCH%uxkEz34G|CWL1g0a&L;Y0W1{j{j0Q21MEn+U=Kb9E}Z4rJA4=}0}IJfI>>KFklPtS4sJ5cO}Li}aNC0$TgEqb~UorM5E@cvUf$goKCqAwtUlian!_#_}(!IX96Xqm57fj8=&`-B%!7ctY|g(gvi71-3!)(RECj9I-t>lClUe~iHY?O^J=e`n4|ycSR&f=&!OTYo?dccApTR!rmI*Br7so(%`<sHg;4oAi)lM5G9VE95>`%A=C}_dExz<g$?bds_Fp7goY9p=zFPDMchb))481N0Ik+8d@W1U%QU@0vhOn6r~Xy>xUH@iYD~pA;Kr~OtYjG&lL*EvOzBm4X{$eDAeLchm-6(P!g3uLuGq|@QwWzM5DD%rr2NUfRIgPi5@f;7|Bp`GQNvEhc5|3WD_Hq)gf$3cnxIbaA?Ku&XVv<K=>AM0NJn7&tZcV;m@)PE_1vmqC}3-MsOA>p^+s~N&lUDD?k{_ObQ|Y-pul-73~5c5?MLu2fRHm?A-oAz%vtbMfKeD(FCkLnkH{GngjYvNmKAm5c_f9DU9_HiRnthD^imUNslw~$|26h3`vytjP@txPh4}8wb~Z5HccVZ%kaPkp}!3)$#n(K;*1X#i&57l3&!gHn|*+mFEUSR1(jUNitD#Pb8NcfkK(5Oz9}nq^j@<b9f<5Cp&4Y>?V{SDH$d2}d5;;#yByOW|A3=Oo467vJv~%@58Lk?CD%0wy8VvXVidAxIqCJXv(_ekbK@i>XzI^M?;}<D;gwnufVp{Daiu!;<I5WIK#8OJ;LzFc+XfSk!HP|TJMuvnlT{e?($B*7f0GE>1xLio^Z|w?(I)Sic2wWvLS(@AkNH^F@NB-<!&xiIExoKuW-3yAwxS|QT!#@dAnbS_2()s;?x<NS+S~2$u37s5zx;C7z|nhrEdweLdw6u<djxFfIc=c*JqL~#8kS<kAk3De2G4p>Plc7g<4F?*9sEbq{RZ}bpT|L(X81jSA}#2lm9>65pQ`B3`sqA_?Dg*^fD+a8w9bDuK;ueEvfKGD`1A?TZ)rL&+-I({Q3jTFmnP~Iu#BXCLj<%7(%R?wa3@=>+s>9F*61r>8^%hQB-{Etu(Md7``TiCzV&^DEx`eZ>_1UKy5o+Btg_q=px+*OSXAS8f`Z~8<e~P%<Hm4WgWMXk;z=AM#dswN+IPy_Q;S<g;zd_^fN0yS^c#m-)aTIJJD<%D!<1pmCe~mlC|$1SXXCWMs%ZwD8{CflTC=x%8<u*!)XPK|5-oiLSJY~lGu6pFf0795xWB8D!-9FCJS5emQ+!jmW_0FaUiS=s$Qpmy?(rOoz^`RZ{wQLx0sA9z!}gcMUco?CpW#WMe9gFo`uNrH{GL6{m2DB3`gav~D+u2VcYaPw<-MybFgLt=saHP7r-meZ3x|XO_SQ>X<VutphgC`@@FM$SS*m1^MWFgR2Vw>a&C&b|{L00<n0GTYadR}-lVX~kh!USsQTRTk_|r17SxDh#wE_8MERMV{XaS0HF13x^ywinBBDDB61*uxxl7)b=ceqJ>H{Xm{y>z_byA)Z(!kf?`#w&zvswOYPRsE)}f!v7pmYkaTGF?+OanOLVdN}{JMS;<=T_{p*^dQ`23Zj9nD+Tf=0D%J7aDDoLzx{N!#+Z3%J9L=0V;&w<1|i{nzl+hp;iIQPepM!$@{!+af@M-q3`1zEKG1+sqALS}3|VgF4QlI1E!|F5XGG@0Ia;sv>HR=dfMQ^}6w;bZ`$Nf#8yy;_ta$R%n8gGN00b-)rVk&5ICf#u=L-(ivtJIbOzX3HB6x-v4$+xqc|2DtpV~e+78-tm@Gi<(K>?)53zVeLjQj`b_?BZb>{{94C^f4$Ar+P4s6}fykQ@>1F$ZL2S{&I6EhvLK6BzYkg?9*`O6I`uatK({gApddaI$Q7)c<O24C{Gd2+uirIAkVTjBeOW#jWlOW%R$GV3xYV2}uHgXf$+oPXSK$y)Sb}xRB86=wjqYHynA4QWLMWjT<sV5oW^^%cjXy2g*={eDsX$fq~{&Fq<)RyuJwTc3m>yH?x3Yl*b%FQ=G`L<7}UYn6EwDHa~(d8bu!b<NAl(<lr(%fHfMnkQ8c%Xbhv-lT?VAEiJuaKkosM1@rr2wpxnf1LMB505NkkR-2@KF5z|$f6JBhgm@Y)7ix{m^bGjGutyt1ojtBBP}9#CcpEZsWPHyqO;LRw1JHr>Ui_Num2M4>7t7v1@-^CTqFu1u+>a2iO62GbaJHe2NN2VFhK0E)3em>O30tPe{^WBrIPDIoB@d%Fz(HvY`gyZhSyhkJfSBi!Kvz#mR0m=iS>UPitze75v=ILl%EXeaka?$WESt}x(a59l(6!Nt70lteK`_lyicmNZ9@IGmLyi64ftcBm?n8$nGW&AB_hFYLoea)D+^+rvbZpOC8_Caj3k}S1swZ8GSMfqGdx|*tv3~s9lB7^`sH(9ZtT8>!BCo4b<qil3elk?R3bG9g#a|TYDCD)!52)OxLT&yj`Pvvro`u-E^fRy#5z!1oa|dWr<%&aBwooEnOD^SLWp)FBDdlQJ>*f;3XSEx&y3dxv>SsWvm@ve7>4Xm*N^jmZfuN4Jx#0WWKf0llw+_R3F;bwQ@4vbLgMtPWh!w|cLWi%}5ex7s-y-%g;6PRu;pej7G8={ipj#?XnkC=6)#^S3LrypuNhk+(M{y<mU5}Nu+~7c#O9;kksr|8j0k*tmv=s5`)2Z3;uRvBx7?}qRBGsQdanCtouP8;<0+9I7exDRyq0qri3N8vv2?#M(fC1KJrVrN0=#p=2t3t*HIB&?d;2<osB)}?<F~DtNq6Fo!GM}6fR{3RB-)<#PUM#N^f|uMO$)BRWCx6#y_$*Lb`fKms#fEX$3z+gf^hW#$$wWsj_LYL`8pHoQBi_m*i*JVN&?|FOj%p}*neWt*za)kEC4UgakE1=o&_Rl$8+!(l&va{pd=R|eY~^+0)lQcsgjkN;>T3WQ3na*E0~4m=pxc@SOK5)#WwpP1Vp{P`Mo*k`*?FMA!w-hylk*r-6(zW3i>JqB>9BwZ1LqEq5Us#^7$y41I%D7JD?zT3>=V8lW6W#u3aoW~n2M*2{QmF=A~5O9;k5!rBT)yo<pD4pCVl=rtKIbE1S)G%0*z?YFF)KyOgcmYO9+LkEN}CLupSpXf&D{;#1c@9S@dEy1aDVV;v&-i4L`(wt{DD()qY!%lks}=xJZH7URM}KLl(vkXd}0HX)s4D=~t*Ez>MMU{4t^-vd@{rBs`ixz+^>v^g=p07S26=Z~w$7@_slIl${HY6S7<b?ML6Pq#|f{V=qAj7=ZLN3z7SQprBe0^^`NKhJEa2Aw@pI(5hxj1nSX>P!1fpJ<!7lrAg_#F&t3Y;ia}yPFtdh)Yk?_SY;lLf^Xm=;ZkYr2TkVvS`r>;6(8JGpb`Jn-zO&V2}2m$m!Xdyv_}V=V*D<A^gd*xSo1}G%tVu%YqjLDR^22{(f#5-3f4n6Y}^IT*zc3Ru&yH(2hmsaj&`2fPovBtsXzOc(f>pq3H8x*vB^obi0dx;>=w1(K0?s?LzlgZ&0w^(%8$S@pq~l{wE17)vmG>%aHgqVtbE<sfX<{q1tqH8QqW&x=v8BAGk-#~@9-hAsf$|8Gf(yz@6W?!4~SO_J!woGCJ+jF!Ke?HBYjxbFvf#F*q6PldPHpBN(naJ!-+Por(nXRo^V9uH3WWd*3+1qVlQbQrcv8;0j{bmPOlt+`=_7bT%@nP&AXxhJ_0gQzFkiJTyIn?Fg;DAm|6f%<STk>-pjWLrlnLmHR&F10rF7MD`QMH-{@lk^@`W*tq0(3wD({!?&`e>gEuT06(b;xCN<UFD(bR{6cr$8La0gz^~n6=(TuQT08K@HPOLtZ#}N)Ns<o#ohrB3hP)eV|^%W?~%<c(&bmFx}>fq{uXr#BY|4Arygx@%{XlblB<emCq6hHbzQ@`c-mUHue`>tLVCA$&WN#fnv!x1R`xm6tm-WLc;Kf)L-hn_X$P>TRGT_8n_)++8YLhIBsb1m!5p0Z-<C(Tav*A%fvM$iEHFvv^Pr{tRQs+ul1-PbOEcgC4g-ihv5062pAkbd4RsaxHwZrr71bTOq?Xu>k7GzGUbH?1D$lu0btK!)K&FmB9s{2A6qbg~F2oH8SiTaD)8*M^Zdj48D}rGV1kTFxwFNe@V6!HWS5i6Ach&H<)1x4|DOl>nvyg1KMOn`49-6@Ps#dAPGf5^(?KBfvVIVQ<VOh$T`2cE_DYChbFf>oXceFa%jpE`B_2_l3cRKf_!(&as5iEG=cW%$stR9F6u%AzteRzDry1wcT?Sd=wU3=OV8%fgUx*3{8vcL-X)ZA^YOYpnBLzGa^h;D?Vx`l_t?obD}AU$e~uD7G%KK1Pv-TF$wf~A!6E+Z6n7J&@<o3U~Ymi(V@BXK8vl{8jF_>B9mDTI;lpdY}nS%mzETQ;Pxme{FH7rb58@f_X+UdImWdu)f-GbiN9HkQZ4psir$UXWDJorcQl)$DigiX0;RYa*~AN#-3PQT`dn3i_ARsSAMy57uKzT_=V!#J|G*J1;m61if~8TDRC$ijJcmOm`@FcNx&y!{46+!QI*TKYJ&j<2$<#Pl26@%VM+WLN!Ei*HQBV37RrzWIN_&o;U5=~EcO(^gdVlu`Ng_5C8(U)l0TNaLoIbE@L!$c{jXo$H{E}C;k5h+}OsgZ|2t~r=i=28A{~H5moWR-~%NQVn^~`#q;Bz}d1*9c^HH_w>fUL@jIJ)b>hKGa>9D$?rv9T^#Np~thL()YhyVX(&=NR3@FkqJnzuiqm?m^Puk`~Nl0_Af4ReY~OdU{-lZX&MVn(b7psZh9olm>GeAK7P<xfV^p&eH9GN|7QxI79=voQCGLWohU1A@)x&CaVGt#~ekI5N3@5lxd}?GH&ov|1{o>C$EhmF2M<lmB;HU^E&YszT$<5%>gxtfS(7<OavWgDsA$+NxsUHNdSF|S4{lz2nU|UYc1hCxI=L=N|PCUQf8oE1u*f00jHmp>+fvfGeT?fylHlWg1{-~hM8hE;YBB~InwvJCn&Ai^wbCxVppH4adAn~Ac6$ewC3PxrJ{K71{sosK0k{k^VI--Tvz@V)h1d@s@^Uz5G;m23J}n&3OalPz?g_j$rx$z#HSIoL5k2lz8*<*H!vCF4$ELwFe)d!mrOCFafo<HctYp#u66Y{D&LA7aWo*_6D)Kquu6zmyR8%dHK{f+5QD}4^t;$&T^d<iS}0^#UPa^x_!*$WSb?4ha<=#Y;vtBH+uaoe$-3ZR(NKtk52yNtp_!*Oh#;B`E@s4m0?Fm-5DxBc1YV%TE4hg(OmzXApV+FOdI@CQ#kY@IVgS*e^8>v|U8N^A97+Yot}<ZbU#g@s!OJ~Na^`@(K$vVGYi0roz8R<?1Jo{R7+Jh+cn7#ra95ddfOdym^g!PR-jk?f>Ky~DTMG(~utOG8<$ccvW)D%Q`8*M0h*YWeMdG=uIQLEg(Xp_8hiu+_BG4sA>@jr=dfzD{^`l^Ia?siujXrdMp_-QCBBU=fOBUcWbru31b}4M6&P{D~r#`ju1e%}OnY^u$?I6{IIoo7Y4P8kfAbF3MgpleypR77UX$T$*m32Nrhn-uHsOufEPQVlt{$Ew>1%Y;fRsPVSRS0?!+OYU$R~Gayvk?XdrQkIe+*PkT6JSLC;BA){PCqGVSU(h)-&D;#gJm}B#EzJt@LP+9rmJ)86L43!bhPk+M&=rk5h9lpzcT9oG4yoDY>k(60kVKQ%9kd18dhDPb^;m1-Qv2V^}zKg+>uD}36EB#?={DUE?t1b-BDsu45ANMo7YCmu?^`-e<XfF#5jNpoH~rOH_W^Ev-pAgoU_A((-FlIgA!Bg+-=)q-bpQKHR@NLubj(=4Q%HaQx0UsRzyS3kR7-=Q0QGvo<AccgA=0K#Zi=^OLOE}VJF-ttE|he89NVHO~x_U{erN%Ld)UdFyy|plI*8vydf;Oac)5oK8sskf}{{n&yOg~v(sFpq#&lDiz3NG<3K*+HZEi?hNstfj=fJX7BO#eO42U=OOnb%j>D(pDAkH1VP-3kpumBCK<E~4!jQhd7qLUn?V15(euV^^)z!iOXAo6AcH*t-DT@H~cL_927*K4$LKH@gK_1GT)dwiceO>2XR><Jg3rKhUsS5}2)g?A*&*2-8EZnbLAWTSRauEREfUqcFNfvr~Kr)vgZBkMUM|5QXT!TNe3`LtRSK$~_IzFU$P)TKGMN1QD)2d1_XeIS|9XLr1R3WoIH^n#mzDS&ym4r&+C@&m-+eT?H7#SBTzh*e<{vk<$E}5d<HIR8i8$P88%mw^mx0%D(k17-!{R?W+--k8ey+=+#`;jyIV`Ic47q&8<D5qo$(H-Ie<b3HEcnlK;cO~ts#=uV*trPb#vz#84ET9l`a>^W;*HlOgXkXe)K?32QktJc$s%%XV;1*f)NEcW94VYj7Ru_^?j@3agS`btvha&Xj!3I&eHQoT++=81Wp8l18`{;qdgr;(!;2sT3bE!~ffN6y6=&15j`@meM{-I-G7#w&-3WsUIIm`1{;#Tf=gy-N7Du+ggXe1=G#)(wU9A#X-M(Gfx!9O1K0YpRHPpqw)RT0i9r<)U;!h9vbxqge>`^Q^Ds6VuXK&8wlaRllKh5#w2VD7I-UWHwX{$>A%MPpMa#VA;&uG8Obi)?;)@8bSE3Jr^Gr3t6m7^M5F1%7z{k+L!6y>Pu00`w?&P3~2tW<ce@b9AeI;8V%I!Q{8g+&kNZta}2N?)J#9JAqJC62IyA#G3<sXoBKNZ!~rUlket@Hl!w_rLD(#^c&R6$LEL7&`ijP2JsoZwql4k!Zq;Z>2`w)^r*yR?eD9tyKX#$iA=U=Y=54mUVT0SJP4R|ndBY(^3dx72U>vbDWce`9^j_*yP_dsFWWs>2n|LmP8G(F?NQ*@oAF8cj-`SzU4nEa18&ty0X5!XLf<$04RUBb)2`b)0S^1n?()vF$o5Dkfc^hYOFS04l^%*$*Rr*o)quiYK>BV1@Jj_4)7kNo6mW?WI$5VzCyRC`WBDj+MUK-?c89Ek;OmDn5a;_7Gus3@`cXCsnm)BeEsuz{yK~{47~Y)7w4NpuMf^Ij9Q8L2Jj*DZ?u4>{5k)(3O<e2A-k0aR@C`8gzB(Lsn1X_qlqNY<CwlVj=aMvYPVe;9TcY-TlZ;E2^esY99zc(oPvI{w)$hi5K~$k;lBXq~b_4`#Na@I}QiE%vh7r_$WLu_zj2*X0;(_wNBDQ3o4n4m4`)2m|4Ig|9?up#fX9jfDb{?+_{AoqCt_v2@9Mko0Fbao=EpQ8-*m<@(EL4u*t)7J}VZvS$8+z|PKw)GHW;3{U9cTT0?}sAj^bY>M6#yr*uXO<ZTGmT@pjUH{y<&+Y?@{6_m5bP|yg&ZA9r>Y-D32IsRXWCN>rmVYA5q{>8Z2=-F~tERYke{*eCyqsFq?`nrwiagU64DK;DWJ!KX3t!%>73NToTwvCvdjeZbdR?IbwEi`#5`cw03!@P{p1pa)}J9JaZX#Fn2m6L>|mBrb2h@ZJ>$4kErgAP%KhOved>CN)mFjmW!L*=1{1d4pau_m9|*UkmW!$B%+M?B0_Y?68cI3|Az4qBj)lW=C<^EhB+kx;;-D)ehB6gg0zDfQMxSGsimq{zC`UVxn^lGjtR5ScpcH{W$iaj6JF!GHyA=VizSwdiAqMy>)<ZvI)lA`-mD5~@IZ2ZXL0cuOyi}Z0<M~}{q&*t41=3@^`+3xjhfuxj<zLR`2v!V102Bi1={fLzSo{6fRZ5!`BhMbh7cL@j|s*R%-FGERj@WdmSTWr=K`1U-79o`%VAydu%Ky=inG{(mK$XEm}40Ss^=kIdkWA~+FzZ{J5E!}ZiD!Udks^DhlZoj&1^4$CEA?VdPOiq24fI3&A|He;H{pZRC^S74?!<)F-)>>0rJT=s5+NgiUW^avL;|-9tnxuqCxAMkGSAv!~yN<kU69U<YitXErFmZ=X1Stf-sPn>1RrbAV~+DuGcG#OXkR~&33{kY%I)DxG#F?W|#<I=%7z;(wY8o1j4<k4)hcFG^jqo?#DdD6x&QWTY6n)r~!>L^Z*5fP_Lhk!tkRS9E!IYemvDdts83Wppvj3$NGb$)GqZPHp@V3?QbuKiF&C$68IIlYmOS1s^zAVpSqoN^p=RZ+B?yIJ2JBvUcJ5hzy)8^tvcQ2FbD*N(gQ+G*ns5p7i6r-ZCZMBCNrq~r~kq})V{}x<6&3r%gO|ZsFC`h&_7(C)&?(*k*H4PRz2mZdh_e0(Qg~zkxKLtV{+8y4)@NF*mJkCaH5kgT{y*Hf{iVU;)J2ycB!LE&k-Pz(tSr`=qf-l+R{kYqs!T7kHmVnofI<kW?|ArVC&CN(y9s>!=l9)%s8Ni%f3Q=zXMG^N{}j_Sc6@%l~2z!!g_X}+<ZP{{R%qaY_KHBKtE_Sl_P8YA2<9BZ&NH6c$&W*c!3Lek$qeTk?bLnHvhBo)sB6liV`}x1N#A0SIfCsw2tw)aMI;eR&YIACzZHH{#sw<P)!J^%czooh>^@)-RuyE>A5}|UM|4bHkS)H(C$a$8t)AkkJGh?n2ynmDSIvtZQRSXQLCMqv&Kn`Iy3!iq3iuG1zpX7G=S7LvwbZgf}r!6D(L@NeDoYZOw6kHalpuA3xH9C)Ulc#f+*n0jRn{?5+0Bx2~vKEh(rhHk{GqKO@S#GI=O-~0TR$4H;Ivn393rPfL<v9LTP-I6-rC|Vy4wE!MyYZfZf`ILNCltAfdd2Dq2W;yL;*v%1U?cuOajjxOgV?mmRcBjD17^>JikocQsYbsvu?Ge>+-sY&6PPR(kZ7^;FC;$^pPE?i>(*G9HIGQ^oX3>nOIL;wk^E0d4lfvqpHf(N0}3f<*w!@-A8w{SF#FtKSaK2!}zdG^@YA5?KPRMRKV!Fr;8|NP7_N7&RH<d2r7_NG6K|%GDClYYn{IS|+>@d=fX88LEg&wX*sNJ}pKaZ`}IpZO5;K{!Cv2Vb4Z<1R8?Hi93lsB8H1*{%)f!YjRA#8XI>68$~{2w^Ql%4QLbKY7Gn*d4^QyF3!3J#Q30ZS}hS5Pep}@MlBJUB{Rv7P^^HO)n(x7%zb8djot$SbiP`rEOY}jupM<eM}V{xAg_cI<0?h6@R_X_54wFZHrb(+mG({qG81ubxgbR>(^NL+{XPJ}F@M%l*UMDtyUDO{>yOLQ*b$?&th?1AO)lVDODbFbZ+Wuq*uoBu%VbB|yKMAjxh?X5>%}aUc{rXBN8TK~Q<kWaj#3Td>EI)jtdOv^nH2Wfl2V}pPg$YT6NB-Xy{QtIH7z(%p=4FO4l1&cqMc6$TK|CFknHR)hTuO{%kSAjUQNKI7PR^4T^HySqhrB(>!x>wCjid!qevUOYFT%|9m<p-j8QmmeXY9*;{Ap(YNsH@qO?cm&3zP`-fbI!>IWg<4#JV`g9$SvDpH-WUE1#B(jtk^FNwBHnP9&}k=2eIYTKSVAK<n27v+2)PHziAnorz)XxnTKK){6dXI;AxrvBN~?aR%ohY+xyR-6Jj;UtR(z_sYdtTrk-<hx(DPukik-T13&3MF1qVfas#6@Sj(rR=L3>wQU5?e>sz!hfv<258~E2h?}`vVUv)FHFqoIk0ke`n*;%CDs|f(+#K?b)q}=1Bm7S@y>KkzwXo&9|j2kB@vP2uwo^MJaNRORGaTCgHS2Znt>PSM|j)=P^C-I3~IpST%kE1Vt}?+DRK>vljh_4v;l`;Rn*#5z5|4tt(_~7b><CC(WFHrpZWvFYOsyzqsJ}cjFFt5o!0-S;rBhYG%7;fMm=WS5D+9IQY}4fz_qA|{BHX|_IPS}3F(r02dT^Ng_|`URkkc@1YJ`qE_h>si~|nJ-udBlQK`kBJbt8HLK_)oa$4%TGLSEI31J2X4(z9h7zsV}cBVkD@>BF<1;M`D0K-Gzi@7jrB`KNTgke>}^+aHJ!G?dj_vAb4KCgaJ>gYy-C`1wr`Y?}e#6Lk}wcQwnR{l03=9c$0nta|^Q5s;YiA{k1w_U;t45|ecG7;Ki!$U$IeOP*yw@tvEs?hY|N4V;^CJUXesJNP<C;=>&0h)nG7cIcfY97GY8fClj#(jTpmMp>sdqPo;x;{oYmIx`5q-0xSqqx;02!bFj2u=l80apQm0W?mC35uzIQ+oSI&EnhpC#5fp)n3<D)kR|#D%a#{8rORBscAI8CMOzI!y>+aKHXc%@pb&odw0leupri)ID>qgdmJT4%KaZ@eD8J{Klf|8I?N+ir)^8uI`JjuF`*bNyN_}h|0ufD1A{FF^!{IFL>G4XAKkZ_k--=kY)vY#b&K0gG}3ov^9i)@?e4^a`+xsKj}PZtOe3_SzF60uwc$?UJA55iGnozFANG6iBJ^fGqsRE^UUVPb4}gf65uEC`Ru0(j=#%b`LZrwP@_P@vTRK@Y(xfdtSjKnF-$%puGrA|=gHgK1&rRb$GwfhG9dz#G$Bqq&c3K^Hh$!$7(LjQvfMP=ODpaY}Me#KNO&g|cb^E~xAz1*cMpgG$vda^esQZVl_npJ%(S5;_6v}Q$V~juJgA-!H_b{0bX1CuYnljFI0k#GS<D30HylI<u;da5Wg{fA2ATY*q7y>rv0m9P2z<`Gfo|u3{QZ3jPC?Xu*!vH#UM`G-y8<WO@EcQL`@z+jDB(eYi!h;2>%!zdKdSTtMWSRSOQQ1;C{`}4xd`%)?p$MUq?bN+PaE8$3d*@IFy0Bzk_R9%$ML4cG6=b^T%J7%R<Eozb*mlwETjAPND}h=KG}md9Wn$}t^7))g{W-ZC*8BT>??niiPM#0aX86xDwsg_C1`ZJf{5cq9eD|jNobc&GI{j%oDn0&u3Z;Y5#g_eV!WrX>?X32NLio?|x$obX@8z4X-@#}-cj%lJXplJI&K*C(e>WX{f0B0&yFvHwa7vaHv>Fr|1fcxavA<<ILr48v%75M<0);>S+uiJ^(qW|D&e85EWpo%PjTFB5o=^1q=iT4IC>xDYI{5R^$e)fs>71kPDIQ295Wbw<JsSpm!6}i2p(v&*#o<7ti$tlYTPvwzfr)r9jQvMl@v{oEOfi!+L3JMhs9KmGO`@p-Q_<1Enhr__vlO|sOsx|mp>|Ps#)C5-UW>9Ftb;j~)6rH`J)WheS5<{utlFrMkx?_M%8^GB5*!o>h7b0R6$uH6O{D6IC9W4{kKQS5V^O>jRUQvl94ewLUW!7oip8OD7zOTFD~c-)ha0woFAig<)uT%#LP5Ipq-@1eF$ZM%cocb#!trV5Pk%%o##kVqi7SJJyS+MqRs;?RCae($92(GysqT4Al}V#QBesc$UGXUw?81QFx?X6|wT1$wfRF9a5U+o;8&;vAE0abQMI;*;j>Z86*o9zMmPjfB5$YAHI6q$4lg6BcKZ&3kA)7!5b^P`^JWaMj9=1`ncDh2V;Aj3gxOOu3n}oTQrGj%#3YLKcia3ZMkf3r{@KGf&K*u||s{nSmTy}zlcJ*~duB$=a$UbH2w#foPG8qgE-ra>4m8N5<kWV`&E48Ut?)XtV9gEuWfZjvt@w-2M>II>!+R!+}i_{hqFxHO7qE<<*%h)ZYsW0V1#mZQ0?KZc^!>s<O{h5O=8LpzMdNzFh<JdSR9LrI6GT~#TN@#dB7RYvOO6!FJO9O+6csBj1ye<0~MM4%W#6{L~uQ|$V_!iktly=NjC=|0=+n}@o>a-2EA-(pFQKEg0QIiHuL`4+ioQwP8%AI?|1H%)f>xZJKI!zO`{V+0_E;aJ1K`!sPem+(8IH_v8XA4DEEoM#7MusyrilPX_Dt58nd{J@a;R+3cs$nSN<!8IR4V#rN63>s`Js!8BzM6DN2q2ZBwqb*ydTQ;9>j%YBP%v*apMqIbEMk=9VIjsmk`!&N51I)RB1E99^c+RK=O7OZmWQjYS9oCVDViuSAwn}xaDfkhKHe?n!C36VKor%pc}5UasVa}On}{R9S2w$o=W_Xrd8A94Fb}iKIpd0v!l;C|dAb__^FRO`AP|oOB5^nz<`|Ubu@B^7$dt}ZWh5~r92T(<1T)MSXACePB0v}n5&*7I)H(y0vwtB#A0#q&=ZpA_(@KM~<7mZ-g5DOzM8bnvo@odAh&-U;ht$;_LJQ&S3$U;^E-&A48IG<bW4c8bNw-mT>A1Td7AX7ZFE6f<r;yD{DsqnThqOlaQ5W0b^xCPLY~MU2H%k1FWLp-?H-Q(dtfHc@Yyk}v{)c_WNGVYVBa;Z~0rMam`d-LD(Y>O3z0hpAsG~F40CQcCx0nRz=3K|&n%rIdS_7I=ZFh$ih%Dn(gl639kTW(ZFLJ`Bz3}l2csXtL87LRfGwW4h9)ertXcFJqLFN0GgcgmQ{l_*&5z={<BB1!b*M$0|1b};Alfim_+XEqyLt;M458nmsSlY}+nx`WTbD%3}iRjO`A1?>sz8t?wGn<wVhZA8YEm>3t8+v?_;fY6vTEO!l8BS`$^nOhA+29>3aoG`8Dd4Mlflu*idp19_?)hnAo(h4lCp`9h!!egJlGqrPgjgIiIwLj!0{~Zv<UnrIm>I%nxxFjnldhltWIAj7P9>kVkQ;_pSV`_~(iWH6K;|<?h)0+PAn#UpNjUE4v%(5ZA&aJBKk&hm`0_*{T4vV0x1o#ZN%WPDZgh*(lK#f;0fU|3Ozc*z4a}?d=yyG(<;6qs8=>gcAHoc{XuWGP`H~fje=+)5foC<4dTLT9Apl>8v8U)o<@sixOUb;j-A|4ls(BT~LP0rtPFmKwwvgH3Ll;#r!n2mhKc`x8TnTFgVgyi)T5@m!8P!o!TjBi#Ex-_w+R^JtTiEnui|E~c-aNLCyg!QmNHpl4n+A2KkKtV}gCv+uPeLGN%pJ&*N^=HjU$w*JsMJ_Sv~rKFpj6>s(*7Ux9#Z*chb;5GbSBbn;^kZ=0Xi>RLXoF62?5Ga%5|RGN?in6B4zBS!lNj>2jO9KFHq^g;3JmB@J3soNe+a#yUb{%?GA^}MU<%W<Q^A2YIt3kVE0wGaKl`AW|L?2IHt7ExM=$fWlJdrAMPpBk|s8TQ%p>HVo?OIRmEr4zH1vYijJfzol#4Cfy`N+FDT$?Y7Zyr8nwDPOdkY!q^Wbev`<|+7~VN5Xpvbp$TwF-L_ZV6rsDm9)JS^50Pcf*r78Huv}=LXXZxuP9qusQGzsiBXG-81t1NwxM@87ucsiwy9NUPDGlR}aN_Ot%bOrv@0m9x4o~L+soTl{225y5PU@45^Y)<@f#ZU2&jzqxZ50OE3>Ld;NY?o`e^wpE6fG}eTBc+Nwc}R=jfLZ+~T%hNIdWT?`UVcm45OmX2Rgt7vz#-B%Syo%cQI+UgR;xg&s=5q99+Vep^YJJlyGrYXop_|%Yo2T>jNKH&LYP*}@>NH!#P(=18udzzbS2MtbPUJ2a-^6jjwRrL*)$%e^z?lB{<f>>jX`m8kj2CN-Jqb9>x&lz#=yr;q#x37A$hs=W6fErecXmX2R8iuhHDW1+g%UIFELz<t#nX&64ksA>c-!aoiSvJO<w;oH-|1z5oPwYWGdsned}iZu2c&eDdAJS`;D{)VQ(A16|I83je%x&+JyC`$9zUA4Kv1G+2LsuQ+Ll$O@#{l7O9qSZcWjoves&>wD%6}l*QGk^c?D)OC$(WM9|lRdKy7~U`gB#!-LU=A~^FM*&FeT@_;5g6+V{-Z7A8mZSl&i;KTI@5QAc#`iYg7Al&d*%MFE6>}|0Zj*|oAID+LBYX~kPY%?P|HQBO85mJ0~#H*pQgaw);Yy<64H-jyiH9-3l%)V{;3H9mWi$FU%jVCQ8EK2Wa91u_ReR0M^c!c_ritD+hhHB&h#&81?q4ik6ryqDWt~&uSD7?;FIX>4}f@gl&{qw*(-O$3hvrlAiKm63@#OEjZb=g$o*4XvKsDw=Zd-SJws=>88zIL=0&RsNUiY0^Q8Fxo_IPBj=mla1RvaU{CxgboCUIP4+$PY-mY}<<Av^aR=N8PtoOa{)M%Zb?V1eL{{`t#A+>^37XXoZ-XI7Xt<9OvnCoz<UG;L+zNGa@6Tg#B9e56TQB5j)}B&|0p$=Lbe)f%}$gs{Okk6xjZEp^E?h5kz3kK0!YRA&w-|(M$ILV&q=bBzq&>hsQt=1h1x!^1Os9=eIJwPVZN`cy-dC8c@1$Epxgozh*1xwc*swx5fm>jL6eP;zzl$hd0s?LD*3%(35kV;ZTQM-XEJzwU?s<z#tPDl)d|0pRkI6_`<R*3#YBh#ZHW@0Y#sf$MRcXTeQ+Ii!<JIrHlM6q|TP;eYU^^i#>Q8dWUUckVtgSnfCp1W<C^-tZf3hS`X|dD}QEZt9#U9=#4p)Flz^V%Jlen=~1MR8BzBXCAHJ8Zz){v1+VG7-DsYNS>7xiD6p_dDKthuXMANED~D^fO624aIvr$p793=@%b&9p4EpC7_yEno91?><Y(e;JNa+IF{>~i-HMS`;(D$jDq96YB(~?z>V}ailn3Qb4S{XqofqGEVdj!r*Hc#DP<d8H13{-?ddBdRAZg`C@?Q&oKZ4sRrFu+?$RB7IzN~<LcIN2Kyw4D-8Xu%Bdy8hp-Nfn|O=^_S-mhIIy;U_B)<KhiuKiL!F<U!SCXwttT(?{<uXS$yXd;tRR#Qm8#&5TlW`!NSM@lA!rH;H=Gu-@;RK4O2{DFbGs1<apN%;iNUJ2o~|M9GR!4$QzY(F7I>3)>tq-ev{g;N@~bc3{xl8BttS6Ji?^!E?v&Qx^#bWOC=4Arb&Ov4#671l*@OGfWn-nI>=`<$T7nn@0^9V7d8Q?_L^`--6ED>r}!~V+n6KWjT`cGtyDbK=DwWOq^ux3D%|*a2-#x_NcQmO5POhcr3R_1~qeL!8V?kWPC=T)Stf-Ok0wdw1Z}&<GmBr6|^PDs1P&A)Z?ndiyexwmv4L6jtE61VQ>V<)?gU~B_@fXps3)V1SRh-3%<4I;i!)!3@dBIjRs+s{>1<4F~(Np#2@di;JAS)3!1^#Of_}ibKLWcB6$UlcICllu1787-kCe*bvOgo2QAp$$c_da>Nmp{*}mO=XcVhRs@B0nfja=TZ-vNkfl_md7^FTpd~C=`sB91nm*U6j+v<{GNHE1cQ77|l$zjCrMBwSM4LaQkNhuP(IZ8(dLWfmPnm(|F@&11bSWyBVB|RFNP3|}z+J|#oS$PsxHP<7D&`PAKmd*vq|H!-UVH-!q){V&cFB}B%a;;LnCWOn|%_B5G&Ehy6v_!PK3%S@UoFX5~Dg_$h?5@y)NGKxP#NM2+YSh2Zws^P5r!=<CcuBKvQC-FmWCuNt|G(V+3%O&q8seZ-$Om|$R+e=QrFbe_=Kq*pZ)ch@y-hzDf4PG;RXZq<9hh+h>77MP83I3DG4O^J^ZbVlV1X~aDsVPAgHp(7wr%463yS;*R+R;;T_(R*&KXo@GP;6Pgxw^3wSEQXsY}N`{f@L2`Bi@CqkV7+D649&>kf2+P6*lT<dS$ZD;kK%2H_=LlAKP6vR-2(e>a>=Q#}79b6#k59-;USJ3Q&xmr~{5)g;Ckga8;(gk8X0$b8j^;bi5Fm1)xfbdV?vg!V)-tZd%72y2?kc#_aV4UGK)$?}NhM(q3e%`N=dUjWW3mM;6hwdMvMN$XQ&qs=xG;@%HohESybum#Ee?Gu0!a#Z)2A@mQSk#jU_Wv8u0Ni$~lcPM5y?eQ&nsq&|Jux^_8;kUo&5yFlynVeWV@F=cQ6tkxT?KkLae$9kd8h5$2bw%(i{Vj&C3EOD>Rbqhn`v(1^Z~ycRy-B^b<wP-4W(cfUz9Iriu^sl8zVp-v#$Y~$R3n|U;j54y6Ii+bSO``4r~C3lF!@^|0v{oF24Mi{avyp@W!Qa~;;i##XwZ6mlbPg!4BM{(!_VxvP(Bh^)JT)YkF>6@b)+&B77?#1R9>j5Qa`pAv1nr!k6m+{0?jCu)Xc(YHWAZ4y=n+c6Nky}zxf~8>ovJoxMu-w`pmP_jjb=L_CzJcl$9ayc6rCJ?oD+8L!yM0Q&TMz*cDlW(DA8u4k>8!?o?<sO7`i+=B{(>VF*yJXz|Dw%vRb(j__fO6WP=k?14yuIePZ0m3sb5fkPNBYyO;dxPkh-z5=;P=>m<p;V($x7srEOENpI`LRPSZk;rlUgAE9h5!wS{>D;G9wY$0yy9gyk@!bjr<4O#$>iE+nlmzyRSe`g2R^s(^y#pL65a%45y@odJgPz&NhF{r%LA$#OqTXZ3N-FSr!RmtlH9%90Wsqqu6*RXq3*K2nXCNtrSN&5cln#V<h4YLrA+y#6+k%@tm?WsO6gyJ$6&74;&m0tOW0p+^7iD~fI(n&W*+X9ieCsctfkXvX-jth->BgrabDkpwzwA%EAQeC+4*LMww$*$nnUXtMSx?owAin(U=sb|GM}ldk?Y(8T3md44!2*c!N^I-+5R9)7g$EPF0@De@P6GA&c`!ZVCAd)0S84R0oU))`_c$L@KGOVY`8-fz;3&C2EGzdV7~ry7Jy+LQjiE{~ptDAmfyTHZNd&52TpFe)$I;)b!ck5Ud;?=<2ga5^10Jo1>(1@&?nt#fUNH*kK2c9<Qm%<RME>jlyB3|nC<M-{9d-@ig!&!bDgugV@TX!ZL9u@*LDt}5ZNw0e64WXTjj4fKN>FbMVD;a<Jj!>1jzcT}gJ5fX4xa!{7LBRMWQefalwlFafy*x$wighqQ2)x1|6oz7Ofk{e8~!Zo4`Pa92))n2f}|{BKHYYbg8o|>2_s7wz@`x|-Dc&*gKvyT4#fKo4k%wLVK{>f-qI;cbX0S_NlSXq=pjg?<W~d$pgSoNL4VskpV$@FuArFI3KZ7~rE`K{$6fPuFL!niqVQBrUM%#`{10-pMC{_3)^-&%ZB~9h<#wU-SaE2?9)>_0Dk*C=oZ<vCGEcb#g9c78NJ`Cyk8k86ByqF|gOaHLtAWI<6dD0|WhEuVI<f4+WPJs{Z*?4X5Doo$<VHAdCW;X#5}L7SW|KDUa7lqA(2gn@B&WEtL|z(+*I`9K>vXjbz4x0be7#IaU0m^~1KD2OISL0RC*#Ty@^f~R_4hfJJ19&2Zr}x{%g_Hw0f^KNQrIa%6w`TCu}@jz;1oF_&M}cgDr7GRQA5Zesr|=HGcGk-5)vl@b|QHxk58M01B(`4FBSeq*6=`>GP#Wxb)<Cwf=3++Wv$_^-{11xvVtH+#ZY~Y$1K|-xak`&f?wEvLgKVa+7t75f!|Cy$%H}@?(F`dGzwVqlJgbl@G=Y|Y}giaee+qi>Y0U%G}v0u^w{Pr1o^a@Zn{Ekb3fc0lYVp&O1QBf#=$}mg^FzKqZqZ*-H{D0{(7Q0aSRD3mOwX$RJ)}me16`XOc;@wG&y)RLy5}j8*YFOCs_NBGN{{I{;LZ-1jS4a;t%e73Y~E>1Rk4igb+Y{oG?M{#f^U>l-}N42%qn~8yTSB+^s4B8B$LusntYgW`KKUp)JCJf=?5bKEi(d_nvc1yQ+aSg3!rwYv1jZ9McQk>7Xv6sZ<#C_XIDd&qTA@+L3A%T8N}NgatH^cF*qDX#j7n3^0Y(-~X76*FANAh;0JM1lWDT3?1L@sJAN>13ChJ(N2~7`Cx^XS&xK!Z}iwdunCMUz}5?eKd);Jolf{B`CLxG>;&tvZpGFMzOZZMji{6dniP<N(fXPb*j79GzN`oiaOsU`{dO=mA1;2UyTp>zY=kW2=!CTE>6zesRT}3dRb&-iM9UwYgfY@07hAY-kGl~H>k;Tg9ji?v<5!{cX>b7g*NrSOVKW$1&T>wE>S(aifie=*V@4^YT42(<1IB<iqdrf1I+<Hx1{(W}7ywL_5#um7jaQ<$Gx(dI`+c9|x&<PZnmCV5BR%cke{|yP@kZG;e}Z7rh3dlPY-JdEpRg^u)~6OmqO+0wv8IUCB4Ko04k>QWRz`%mYTy-u(+ibAhWfHiU}uNgcv(V@5=(brOfvMxaIviGHCb~Id}Vzm0qMxPY(&QWamYoPZ#)G=D7+;Ud-ui_je9qG8E%<)_&|u852rH1J%wa{zVX()h*ntK{Y}5CKxP5$d~w97-k#q7nCi>kTZzi0l5T!rtXA&mn>-UEp|$s&Ic0Q7Ks16ynqgKEE&XzD=|PH2YvasCpzn=hn2vbw2+&@Z>|IWl(lAVlCF`;sGVA@}^LmVUa5?BH*3=Dc1^3DI1Z+$yC>){TLjW|I%`t?SRTe1D{w1h82(NJ3KTVQa$GgzQGh5bT!=Ij3i2!yiTO$WD$@7Vw<0GYw1%smQgUebhY6*=i^{mJ^rej#g-Ex>5@?H|tWvVdTra=SaFb>R%GGJkXawuQbek0c@<M|%7ZnWLzR1gwh(h=t8$8^YL8lS{pm!=OATLEvFv47WiG{L+HWq+!Ttv&k0odjH)L%e&g(k){jN~TmeHHwS~<1@!7?b181YNt}7X!4)^FRSe@v@Q{<ChIlBj6}OMjl^PtS#t#77dG_kt*FL`593WpAGca$6@X*YLAX1C#jyNfDuPg~U9lEfR5}HUi^1yF3m%qRJvN{64(Mz<A=QMG_3eq46KN{~C+kqq)i-y22M+eGMN=#n;1RB^^iXu6us-FWUfu(xVErA*VaWNd&1U_M97hG3M1B~{>#z*ugGOFU1wM;%n@_G~89OucSibILSQnB;Hs9GkN5IRgn=FJdP{!`59)hCBR(wQ8jL`8@?6EvD-%D`3vnv28XJg`Vb(jv&7lT}krmcEw){M<*S0L9)Q%6Zccko{`(&+LJ@MY-`Ak_fpQ22V<b=9b8y@K<^M`^|$)9wPpW$83{ZIi@TW|$waRur`vr6I2;qh6VDl%>7mtFYKqyn%@ZQGvr^WQ*cO99aOGUJ*RqV402UlLi2Y)wgQUHJt4fb@|G`Ofyi{48}tA%F7yFJcCiSWX8;VA9ou3(;VPy`!Y1N^?u(KFydOn$@VDNRp@-S=CFsxI8(|_n|JUgHDscQzMQ<AxSPSY*0l|C)|MHH8rQ*iL@^X-PO23mk8$e|-%aMtDric-ueYwe`tF2)DJAB)4g@qmk_~ZQDUb$lwih++t#ZDMqqv!=O#`?qZGEiyT2itoYc^O*1YF}kl+7Bjms}K;=LR}|mZgnh3C>?2^=r@)oEtSgaAygKw{%LIC9qqDprg)pxHNK6+ZN1Jt)tSdWqKg;`9Z=&ts}<}MLZGbvs0g=5@?eW@hsxw6U29#=EHP8yTi#@g?|Jmo|!b13zZvoN>HTQaM>@zBhlueMSijkp(UJi1H&ntqCdPJLC>GES4>`YF(!gXz=8>7mt=1Ad`}ugrs&KxECOosYN068s<Wffgv-de@LhUrjgXRN)PQ<Z+j$}Y09XThVD})|N}-U;>A~mz%DQ)zs=heF5{l!yCl}5mG~*=+1aJ`%N?72pHC!>}j|4X*GE6|G@E9EkH1G)&1h&f$4XsE1gg!(5d4B+55<QHg9F_uR>obf5#L-}7MKK~EmkU{MP%yHh*%{nq5;|ZC^t8N)*-+sq;46@Mzeg%9U_|r;bz16jM>KpQN(>%u`|z3Ip{qXOX7cAkj2wT!-Zo@irJ`RZXMs(u6(>`-^0eTgZ8)smerkt7KI>d{vm$JSHdYU}o;ijZ9GYR8%|nVa7_dk_idH0U$e3NT#%#CEQdpAIEkr-GxtLJ<FM)8$aLhB-BWRX_+z{2GGYm9MO+t5&mYG8}x<ld+DCU+K3X(h}oF)p~K!-p0>z`*r>^W}s=|OjC(KW#23P{IEsF@3;Euj>1lU+)i6Nqba3gNEOF~A29)z!&x+gNBV@J$p$EwXI@3NyQN0GuJ_3hs_JczW-59}vk|L`HMp*l=2PP)`{0Qj9rE+<yIEeRzjp&M$@q&dMLykYYJK??>w-6A&_20wU_?C{c@;m{v^ujfzwG@f3AQjI%R+rP?ENhzLi(8Dq3=G67<gbtivuglX|Mg#QAP5T>mJG_YG1=TCVTMSIF^WOVgh4wequC-;7H63Fr~35){l6Na@Ee$-CEu2~r;=~ci^@1;ep(aY^(pI;wLVAuOfV`RG`J>*_q#&ZF&0Y{6=ifOkAu9Xg}FGX~R;a>sCgb3THMV>U+(h$Wd`qaMW=WFYnD45b$RO2|VcnA;f+gBl|wUgIPmuzB&n6)fEH&B<j=}ow*y4!@I28~6cpkJ^wFgeqr?vw_uw3d)INZ8ZF734T#<VM$#`Wk(JeYHEvVuf8p5jO8?@P7kRnP~xMk?`QidO7IL2q@F7C;@BK^Ys<{)y|J{WsN&^-o7O)KJWP|=$S9x29i&=vaWu)lVJ0e$zkJx=f0UF+NT4Y%L0YcttMTB(fg>zNRNNImx*!XENxh<i*J6-+U|TBCD50hAOcka;wg{fORJquMC85($OBld2!RsvPJhZB?fV3$pVgj?8Mk$y!AG$4-74=OFn*gM2&JIDuFi0lxZ3bQhZ#{G6e8P<5+PK<(=>eO>;5M?)YivN+Q?br-Q8x@z9~(QRETak-$+4(tyKW=u8vvt^KSMF20UL(jc0)^i9CuVs+Y9ZQPT4USW%(^cHbrcrm!^F1cZT_=fCA`!4FiSLILMN0L%;SUlB6otD;E*O$-rDCqnCSeCt5rs5rQ0o#H!ScXA~-%rVw_4MNU#6Ryx0vs~pf6`-9KGLLG-TP%-UmEsN1#!d-?slGm*H8Ov+o4{&jaT_FTuR9Uw@pig2)37d_PgdD5%MGkZXxei!@f#4%+l+KKYQPhu5dz^6kUdelxr#r2><z+=9Wh8fcyVH3M?I|IqaX*hPpg4X*b-{bboL+$1^C(1?0ye0k=VJZg^&d7XmD;<JVy3{o5-JFll_DrAX<57&{66HWg9v{RvdUZpEz<^Iy-WhWe@Br-I%dJu(C8%F?ia;(N@^Doy4`**S7l@pAEA|w~$yk{pq&v=g4$J$zP4l%3D#Y^;h*zZWM~*Blx^mLy1#qu?HgJ4dg_`4!&Wan%aee#!2~=X=YxjdTCg}6G`H=bL{)^I3{C|H_Ljmu+T^pjUE)<>9gDUJJVUN<Hzxu1F{jnbQ0$|FkWQB&V1h{Vup2>t2k9q;ie^dU#6VS&n8cKCr4FTF~dMKXz}o({WHm-sJZC4@1Sv$YRwONFy{wsv`RL+bT4V^&1BQ{&dfH|T%GIZNU9vY%5`fkTbHdcz`{_($F^7%h!FrJlowXMfCwv|o6Th=_Z1C3i(Hr(5S5Kb(z;Qh%!Y?RC#kP&{0eh(d;6tzbIwV9iKVQuxuTWO{Q(AN0N$>je6RwK%Lj*{@~-Fa#2A*~FUX~5FtX7-{Q93x<ry7@`v+CKpnN++MhJgN_4tSf7CwNYG+;ki4l#*VBxYwqB^S}$bM1tz2xoc+KUI=DXA^>)n62c=HRZ~QTe)UidjCU-mYGSvgeCRH4{bzoO=U_aLJf89?I<Sf@;TD0|K9&@Wj+=^3p0;W2xekG<>7k0Mg4<BePZBcIh-sYFzJ!fej-2pwJM2RABUJot}P$HEX33&=~oD2Ac0Q|Rk@<PeuA-WSRC=7R&e7klH2nGji@PVj!@Vq=<enWnO>ne_Dsjv^C;O=+#YRF@f4g94uwF0h_mgwz|GDCZhSvCOB@&jBce?51B2{eW2U|a*gKV7hWS>A#!M~F6=x%aC(KcDuWbqvBTWc3Tu^Qok^$Ynjj(<V8zH6TCg=Zilae%j7)$=rMu`2hZ$#|)rS?^^06tF7O^j0M5}dhkAe&(^s_xu7JMgmmeX6oNq$M0Ii8%I?g_;+OzNEXUcyw*u2n#|hox*6Mx+fY&=X0#=iKtaUz|2tJ2%YoO!b_xB@U-UY5=rIgq9UngSafvDRfdDxZ7V>NB5w%R%5eHkY4lo1XS>PUlNnb-JbEzj)8~-J=taw0&Fb}PcCwCOavpbaw!;MGBomqAffY*P>LnSHrz)GBRINtjfTw&V71e7EnSfqRGB2kz5q8jYl=Ne*ijR-E+7b=haBhrU^He4OXH<`E)cs0Hh&4y=L=iOiz~5$O&~%IKyyb#3sN$$kDwPJGjY;h@)-QSF%!{x;G=_~N39Fd4x#ZPZvIZMK2-o*Dh0AGDxd})&9X}f8eWo*XF4V({?2bbsnu48};1G`VQdX%=kQuj(uK_i-q(BoPYB{#wR>$h0F`e#k_>*CC%Su{+=SDH&+Uyr>nso8slNErV*lU(<u|-vGQvzu*Q{YE{T#<hBCL@%#^c`(f1x<3;r>R6Rh?kI`ASS!<bFmV>Ia%Dl-92+)qV${hsfW~xhqO_blYA*_o`=FEqb)`bNQ!nb2%y~fngrS&AdEW*evou*G)tE8ek{wH+W-UzdRViXHX#cXlsbnDs*TC&$u<d66p&s6?&(8k0B@h98V@I%x&3>F*=8Re`mY>G!K~YsvxZ-Zsf}o=ucY%Lu7EmsR!Q4llSR?EYv}?HH4$+og}uCL^$Hb(XqOuWvMjTQpDvusIR+>?$xjGA$$%TM(~qVZMq>rmnMpbUN?d3nb{V<+>_3FkOxfP(K#b_Ei=uX|b>t+j@oLO!(~9F)pGAVP#u$$@`}Hkn1H-V>E0BEw4e@D?%_(Jz#jT5TaK5kh3WUYKxnD%BZWGHsgVH_;ERL+d5*Hgipgjj*YN%px=A0ArXsT+NRQ$Lk^FWRfy!XJ~?-Un=`sh=S*vVi`G@|5I1Pvi8y#wFlV+2TTiN;~-wN+GLxh6y?IWd4N3!mf)5kggX3ofxxQH3J#V}XkA5|f`}JqY$ojD&??$stkbSX7u=W|xXfMWGhjVAX*27-SkTGB9De_&?wt&oliv?+*&BU5TrIGbpgfS%6E0A}5Ke2Wjz>*^wfxLeGLG$0OJt06vZ(_E%=~R0w~nt;($E5wh#vURemN-0_0}ZClK9$AZ1El~$my8?GC!*3@?%L8eBKuDD<?^4Y5U)P*NU4LcLlXw`AYKOH0Cq%gFaU(=+NjD=qU5dj8`157Av1?IclU2QU%7o|2<E)bExar(du?_I?#)^f$aa^HlSStFLy>b>zzGiCp;LnAj&*s|!FU8>b|VIAW4fb9lXh2kK*t)k(M;I!thaKYPyD9Pr6b`ct)fy8ayQPGW<TCFl*Nh1iV%=>FjTD;FFTk5#Q#fq772?($^n|i+MUzXFsX%2!#4}vv)#)=1fX2{4XFH1-))0Hjmt$|q0<Y@gUet!@&*Y#pUV*-a;xKdtoI}{4Sq=KmW15q~E3}b-rUaH+t91;XQ;^Zpi86K>0&mWi~b(Ae}Xtu%cLM0F*Ci&R--oYue%FPKdh8j@jBL=6JmHmbi*bF0V?BYT`mKF?Y5Wkvbw+VfOVhc8(zCw&B<E7U%aj#eqdU2PjtT5i!V?b;L1>zWSlajA~2fdGsxDE)Am*_RO>+#*wjNnv-wM5rFhp^hm{HAFi5h~nG1N7oW3w~n$k@yWldKm(!G#7y%C6jR1dQlD!VoD3jo=kJ7XttZKCcUg*Vrj6C%et2(ak+o0!``Zfq{tsCWr2R3=q!clyQj+uB4Wju0H!aT?AKhBfQfqz8}D+}u9aP{7<h!_jrB%(pSg<2GF^(vsFBt<Um9rl%G9*Q0f>wD|Ju}&Qj?y0U6txdA)7%lfvZ%z+63y;qNTz(HKPVR5>!ddp{)5z<c2O`4ybC5&~+5z_93V*$aJ?6KOh0O&xZd{U8VWNKm;nK5MD}th}b?1wK;k^t5mvnmJ$Smy7Cf+moieD3Sm^7jw!JVLA}ZcL@OEGd?d{T(D|EkJR3h;n^;hpQPl+fSkE}gL=-fKcL>2PRNt#mHwcd0SssX0c579urOI{^XD|ML)R<FGqlB83J^ssCP;If(Nxjzu1m!;qtdc#k42%O?^boZm2Qw0Yk4gjs?!VA0biXWiiVG4N<GgtCS;jRvQ@<>5s{8hEoWids)>5|{Vmsha5LRJc>Y@BQ4{>Utq`D3RkcQoSN}Nh!bfNayUao&+<_dS?h$#6uhI<dsYh+mgI}StNpYVeK@JLB0P9tgR%tp|HQO|9mTcmG<d3F*_?tk2nSOt|w3{r-%?u#}Zc6Q*fkkefJun0I8%Qy1*|70k(&^X(^MkogF<3&x5WdU6Lo*Rs|V0(*R`7A-u_MWs=azf4aUMuJ%>)BBwsAx+B3Zgag`GCm58~wssFXA!Qq0$&eS7bNRy-B*4sq(|}mrG7ZdCmaSxg715WsMU#o0_IHiPb9+921x`|DwyjT&^?J;($xir!b2YK~e%>2AwNe7BOa|4lW#w)A6~sN5B>_EAvA^gw#yx`(7YAGypz+_^}CC#(M>f2;8Mg_`AkJb&%)mX>^UCR~CiuzSW$}eIHu&AAVmRcG#gyq1>0T)iGovr7r@Mf{cet#^?N4eYe$BbPao+9Xm7sKtOJ^*h2dQk@j7-CVhcfCS<-d%3G380@x_rG*xSjErznr&BFs2*pk+D0V6Qr9upSO4Mgy}Irz~4bpMYjFze9xT88Y+<W)uSG%AP35{v;sEU9XY=yB`)j@WjEzjZoCKB3y$haT4i@jP_NP>(?@t~>`oCPv|5OEOb7X9OS-oso5S4n<UPUAC#rhRMBp9e7ajz}ujmR<;+zA9rA(H>d!+fx$7-A)WWs9}Jf>p56*JM4(+<Z01U2eG@&6Yc@9!Y+!^61@jgi>t=KU{&y7M?#K>6jFPIjx8pozUYjmA)TzpOu~NC~+bmb>+iGXyS8!8Vbpb?JdNE8Kb`}uiyY^8nbiSfRgC31QrsfPFA+|+AQLEV(+d7f{YrQg+%3S4ec89VL^>rKB1;A!J-pseB&VgqaY+EiWhDVX62y<<dSS(anumU^8={bSoo#r?2w+sB8XCLF&Y)YHByc<SClg0~qAvhD~X#2B8uT|w%^D^s9dRH<H&zxLO=!QPSc_i#hf@j$rc+NU@#Xj)NS)q9z`k1f0NY$K9pzcnKB!^IK92LB9GlK3#n<ATIBl$rDk$UvF-hC56_PF85uZn)yKpxlx*$MFLRb?hAKSc)3`nox*yycnGO01c7OC6>QLEnpuzH<MP^U9R2x*24^tk~N^my49FBd@DR2c;w3g)aiZD_}Uqm$lJj@U$dUw(Ey=;2c<A@@@#O(kgv*X&ro5poar>E39ROX<baaY`sHjI^H|{c0X%dP=#mb>D@zBAFF5BKr6w|J!+rzfeu|^Z?#o=P-i6qf7LA(9`rNlgFc?C2HtL~NI~rW5(vHxo`7KvCPX?FBuW5O;>@~%d@xv@RI>}#v&cQBpq~t+d1(P?XLf`Y#?O<&Xq9&TQD^sEzVmt%T(Jv27N2w<T{|vV&SR9=Ap!@GumGf~)8KQ6fuEBIvlv;ts*_p<{hR2~hyp9PLDcMsih-ZFat&F3^;#pIZshz&-08gq=NI>pB1c;(YI1$p;9>Tt__H8xh%8eZTyQ?kwxIJk1|+amYPbV?O`{9oNX30jd+N2<3*gpI04340ysQ-tSt9uP7WJ#+GEA}n|6kA2G>SS34ipnpsXPQ&`lj2OyT1TOju+6I6S2E8nRiwGCx&z0SdPu*%!Uc*vDE_{g^`I_ZvJ?E0Mxp+oM83eV*=reSrI{;bSSN+FhYA%2`l?Y#~Y+ph;<YCg82#)D&5kl@R2D0#F8i%Ph1!KFV$aL|G~5ubd2w21nU9{6il9z+@g-<OH7mn?7_Y|GqR7?!FpZI#*IWwt@su;4LDf{TR=J-#pviM;gU*gsO>*qDy_7PdW1No2JTnq<tzj_fO}+U(@y1YLT~1}VOm;mOB^p(Ei;evLXIf8hy&{Io=MqIsYptiy03eqdz~?|dG%0@U3NLc29q5O6bu`j7uR!Ye#J*U*O|yygz*G>)6bO1m$z(wRMx2*BKzi+;`kGAf_A}~YiejO^HFCo?b0p6pU{6Iv^G^lp9P8%uEa?MXLX#5M^{`j-pt%Xt;Mu_yL|?udXSqg9f%k3&7jFj&qygF7y=nWn3t$<u~(G%x7jlvh24y=Z<mnm8q3;G2QD^_3knvB8)PQ`&{t0?Fkjv+1y%(0Ws`{T6D8E)w>2_z(Io7@@1YHKj97F0!fJR9cRs-j?XDg+mSlSb!Rda$WZ4!;K7bSTw>>-8wQroIhYP7=ZycA()>j$S9$uq=5NU(BI1yI~Y@}A5T?JJ~gA#Axj6TTJr7Os>513saD&1$~Mc}PgpCU_pj~kAuAd#Dz3yO9P7L$xnc)!+ZDs=wJ^2#dx5j!6!)rq+2g_$yCmC*Mcz#pQD2-DP-&!0kw(s^~oeRHN(Y=Bj0VS*yV3U)T)*r#AZ->6r=HWsh{C_MW|A-3g-;(ItR>Jzty{ORfeIuc3%6ogNT$}fs(BnIi1_+wiUVX!%8<qdj+s!8w*({oC>oKVZ?*#pbZ0#sN-^Jq}zJUsN0q_g@X$Y7IzQUm7wDp2Brx;QyeL-niA(5P2oU7a)S07hX79f=4Xi<|qTh-CqY|2?jnkq>4#3^+h!4v&a&<NGbg17D3)HU{+~y9UtUDD6~V-N#=Co9w2D4NLQ!kr$h_B-NDH^Zs15r@zp4PIR2R8Y!cF0CEhrDWcPWp-E+f&*eB3HkIy1o^C#3b;h-IS#ev2t%1`!G*bv$?zcO;R=tE_Mtms=jc;e1;*0z=w)S|`R53;eD&#=z6?ZCZE`t>J-f)Ek2I=o?I(_3+=s2g5$<S4KB2m@u2<zb=|4@XM24!9jKEaW0YYBT{80d9fqBebyJp^9JKrc~WNzfyQCTLwbrJn_Q+Dr=I7dK*g7IvW&*S5fGgLE%fjMWMhvZtl9j$e;~lx+tmAM0ub9$9g;9m-l8EJn(9Y$si71~TIy!d!r)vYY(?4wKHFbI_=wrTPotDW{@m4}xCIxpVAJM(|BF&I2530jgp&5;+i&n*)%Io=#(7Jjq@ZL2Ky^_{Ase_8<EI=vw2e#qt@PbLi1<o!q^plrm*%QgV~bG*ne}3Q!yd0Tclb0sq0Vu^SnL8cn6wW|O+KU7NL44h?6MXPBiXd>l(Xf8J$@Vd(d(ZOUZDr}S$1TqHr#S}7^A?&ZAdDPOjE)7nQtYC`wP^sN{%^)S{C#TzTzQ2ZsVUVO6hNZR?%+D&pt?rAzx@%>rtlD~|i^z}=BTZT#<D=D|~rdC(mlQMd!yLxdW_sR0(Y||OH{SIx<WAnC+W-@ht&Q7@$F-7^sZ7JsLVdcEU@yVX;rl`cw$HU!I<YAFWMn0+|8(&d`k3LzYt$Xr>xJ8M3cE#JQ+sH`GG_6|b=;&DCVh&<7x5;=J84JSBwLW)lj*^E!@_8n==;hHg=^-KRy*SdcE(Z!Q1L7pe_^=Q6oG@C|(J@)pF;ZhNmTFHJo#e5Ul+#spaVX@_ozSV(Q%CChY&uQTI5o-_LSYVBLDmS#_=NsE9AkN4oI6VK^=r$?$Z_j2ff&Ou`SrqTXY*lKS2FbRR1-E~zcfw5RG>Vk*+lQ!%(Bj-K_C)3vO<NcWKJB?G1d?VHIzu=@pK-vkGER#A=Q6N`-nUrQAwTN0)@G$zv#7|XO)1|Whjc?rI)U9C`=JmIgBc_u>oz=le&~;rDZjl^<Y(ZOU&&v>Cnd(tJSJp<D3OCot~Lx-k#n@hC5}noV#Rot$Y3`)wC>+dVhWTp7e_;D8kWijzdIbnPbJ3OH_6|e$u<inWJ=9yd47=hCytDScihf%qAqBnqa3$+Q~BF?2~EhxLR<$ZnLQxgn=;52uhf>%}^=8F;@C{fuysV-%~ooR5MqmOaMUvs6<Y(<!iEc_@v%y2D42<(FEiv(6*dt{OS-8s8mT^4jOz&Z@1C8te%?w`#%F*L=YZ43k?AV1RM}RaX#tiWVYmgDxXd8he8F=0y2OeI~@t*PyTA%Q2Fh<En`OYr^>HzIG-~zl^?r*N||)n4uYV8LFgmDs{Cb38RguHd%tG&ybj%E3V1_lx_oIVms18YDy@>w)=HszVfVz7DNi!`jBsm&X1ixpb0QDmsaIz92Msn2S*VU%)7EV}jY+8@n57vDkk?t~2MCwHT;_m@gbB8>QNZ{~&H;U)1fE({83#s;6QvY}MGWCVox=F1CqPCp4CxntiPc1aQWw?bK}2f7RaIS3(*O;`5fS0Yc&}{{8-unS(D6cFsHgg(n**gR<_QQC+Jp%t7*uFdtf+Jc%4C-$rf9-Mg{!alo1ly+F-Z~bf#SKL!XEW}se4x7P07<__1akO55z@tl6v}tp3r5xV#ctBC9Kg#(t#WbhqEnP90pp4QGAPXw`_NO*J!9r+{r0Z1v6JvB{(TKUq+Jfd3~03JSUB1gP3)gagQ<l@NMwI8@y~&!YbSAN-zUrC<0*@0AHep#%F|2R?y+LmCA_(GctP9Xw(eNYU)SmNH0!wqSf3WpYoUgOrwSk96ms(egcois8ra=wSu4svoHW49*~Fw;($0D5MvOI6F-zeM--YI3zo=A@u&*N7z;5#oI!v<0AK(}7yy*3Mi(7$2v^=AB2W~0JL&-=aCuKNUzXcu2U|b9Jm(y1=FT5xq{atT#sX%K(=(LR!AH8ue!Abb^s>0@O)xOk+Y>H_Vtjs|leyxZvK}vPkSt@YS>&&McxqxdJ}z{SD(p;uoacCa91z%?H898FydE$~J~Zg)JVxwLnw@D$9pQ=b?3l_gNP{vj1)rg#A1OabC=8ZDgt<(WsP-mx?c;NOGxkR;UE=&{dJekDf!!Qs92p92+!9v@93k!_V{j~mLcP&kaPgNI?|AHc>KGK3l%1eJ3lgvLmCNxgImV%n`}ZSvTosu`k~52$;g92K#w9&BVPA=u>zW-$JF5H7@y}5;c%KVaZ>5Cu*eVF$0XGE7yW{i@=KIQz^e4<hFRg?LzbpMAK0eF2YK+$0YjFH0ObD!rh*`+(%nzS@!x+A$ak||BSQicPYDpfSg2zN%FNQc6g_F?yhF_TZNDZ_@g>Wbt&hdl;<>0`C^VsD65fWrXM`ikcn7w7x7x&MQ5&2>v5vPEgz{b*-=CS@Qn*qS@edft#-%{e(tMx9ii8MMfu$VopgZ3=6dkB+h{Es(T#a4lbIBRlLQuP=INTcOizK?6GjPyUUq()-nHq;?W@o$bb{g(O@^qt`m6Xrh96M)PF%z=egVx7>Z)PqMK*r-^c;>3UB#;W_gPgLHg!S$MfO8LG1+uiNr%L~sO>gilp<upRtq&E@tD!OeTgM<QxHWNY^{P^=N&(8ZcZbXC{z`;sdYXiZ-)0`(#YG)XXuOjf~%1#YR9;QG+7b#x>$5$ABx{blbmDU`Q@aH{kkJ<|D_+y*6jkMsQPIq-4{8{$_B%2d&L~+R2>#b9;D5zg`!w=b;sn8K8;)A7wCk>hdO6mgMFt>xWJtSSR8Ah^4`1dtT;Re4kuT9{c>cE_Z35mF_5OFsZhr#QLe#k4Qz1UUo9m_f8?FOzotaBXK4azL#R6VYY*-ZlR(;BS{BBAMnvhMuM5a^<y2~rF@+=6fRo;;Zz;O>w&9~6LnG|3OAenhLVOx?XZf?^8#fAj2Ron|n{MmY&>nZ;v(Aw4_M_zTCDkCYw4$XT>BNP4TSt{9pS3obt#7HP@<ANre-S?GH%hRDsu39e2wr<nQsL;JyKC<r1^T9~bDqLp>e1$Ca(5Mm>kVMcVEi|Y5HBf$#`1eG64%5D(I8pi&{en`sVIB4*fKq$_RNR@*n7W71Kv5QK8kt&MP%&Jvn<kk3R&YNgsH?jCiCRLK^5QuF<K-r1fRPo%plMF911&CnM9;YAUD_qsY|KB<6M)H4sD$|?lR8C^`1Cwy6<L9y#{WFj=JXmVr=53~n#+YC`S(sTH?|h#|{}<QvCQR93kvp8UT74|t^XK--!NNe}<Rtbh0zUIA$J{Ug4_K%ArxQUE<;!AT0M%PSO;%7bw0BC|UU<Zdd<n!={_9x?5OzjC*S^RxuQC3L{K>k?D&Y8t)t_}}-*LE!sRK{np~fQXg#^f6<YA10|IK5<^!kmplM7JV%Xd<*c|ABb-GyKA1QQBz%UUgP0NW;rLCvt0x=n--FO~qd^wp@0hMcx1i?1w|vk;&%A3^)@(d`^ZjcW;lSqE26cuRl{YC3;?Lrpmt>F+0UvcF0yIkBS(*&=sey|4Uq2SC0IE0E;tZr>^j;TsFOQc8uVx4NbQ@I8lQD)#I&<X#Qv2V*B`E@9uh5H<3)4SJDL9tNrEmH$5aD{Cc~;GS>%O-4jjx(B2CwB(^t4ijru3}FqCR-sH#&R9Gy_X{JowuFm>rL83!nSVEgOZIE_h%isp)$Wg_y$N;&xJAV81-&45omuYo);td6ldDGKnDzaSHYhecP{2OY5o4<572MUaRueLivIj$UMQppe)_J_fkVmFsYk}kBO0u#$a%2mzvh;&C!qJcuCMA=b!29N)zsPB6bfCFGW_o5G^mp(mh&o%n0qv5Wn;{u&15FD-L};3dGIr2bK<FO9piytF9`so-va>Mx{YVck1C!aKy=>u!?XFfO&L2=jTdf|8g#;n1S}smhjmnEKc$^3jwc|x9yMUVPIO^idt4GxRHq81{RN+)G9N%WIO;|mBNtdxh{A3j)sR@t%cmw<cK~OvBOo6QR<E=_aji${Ewe5>~Bs%#UOwLT!=>8#Ou*#qBOgfT=7Xwi5E#GM`C5z2Zs!E;>(_DV$aMKBk{Va4CJ7lHzJ!uMvv!p-Hm_~jYDFY=S!TGFtvfzsj4nx#Q-#l=!UJ{G=c~<dZCJ*ooU#a3Xa-hUJ60N<tZ@Te{u6fHybf)B*eW>9dKh?vwoVi<UcjzQGkg8zX;li?GYI@riRs#aac+(_A0KnXVY@&Rd@N4(8VN1ldcw4oxiEGpj7g;+yBbCtC0!qfh?KE*W#riN!E+TAq`JnQ!V@-JhJduailQWw;x<>$MByECVaUCe`KaYUBfr?o7Rh?N!1RHuA&Ges*kMQsAXf~R3&z~I^vev;=`)bJ!mGo8fK)J?9eO#o^9qS@Q4@zr*gl=ec@2W5#bKpFzvekruHmM2D<nuT|iFAi0Lj5D^q#vno9T|}TH$#c&ifv$G{<DDQWPu^OUR(^N0pOFNrk|aL)V+vQP~XTRD3zT9L81IrYvdBV13n5+UzTD))XjH%W!-F6GcA^=@{+C$C$y)9Y*`Jh6!s?de8O50a<5OeY>4bXZ3ypAR&2>cH68BtXvDSVL}Bb3o9DEIa$z5j;3DqUvi!yC>4C+f0~7oB45pXcvLkYv1&6c|AF0<L^Im-vK;JQ2V;W&eI9(*2QOJQ_wB`_pHLuL8D<PLpj=W?qdVIIF)Pro*+1#IX>|3;~!4hfft~=D2W6e#+i7+JLCotqdzfQ5Oq@V8;$c{M7RCG;%@Cme*4O1}LX_AtxrL^{{O#VVd&=Y?_U1=5BV}=qoPIn{WjL#+VK;?j0YmDOCay9>B*al`<d$1J?8`^-caR*D?nDO6MjcPd2@>14JkWsioV4>Hm7lB6j(9qJ5lFC)7jI6?G6ThYSLjZmf%+6Ed=HWo4p{e+iWx|x+yPKK-Ni8f?7&^ajI!zoAFl-QtDhfA%EyaMd%??;IZ_#6qv#e@AmJelBHPRVjQmQglX9Xj4R-ncCa*0Ds#Wo;w$Z)oGya?J9{;^l2piypmy8xB{lBp%>pi1O;F+h8sDl<~KlwsOOgyYCmS>dRfHLB!Uau3msJ@6NMCJuzYm2k#;ufSiNEC=H91QMkG9&4?vWgS_Nc$u@g-yFk!e4;)zKf#ktYMIifzN*?(8DQQvfd{d-8YzWbw~G0-1K15y(6>8);3Yb!g<}g*`!D28%h8{MfE4IA^-vnioNN-m?6zQXSTW$1lU<p!#FG163+PZ5Bj+!Sc_TRaP~3yPy3R`vvPj-y4r&5}sKry}9VHQ#s4?%7ec47<H^w{cMX%2*kA-~lAegu^67#YOp3o3?s=GtyA2eN0R5<z9mp|SG;Ld68U_X8bVK;vAgn+D!KRj3{sd-iO2DWYBCb(#y0aL4SQW=;+>*JMIMUD_?;)KV9P@F)~2B8$W2NpBUg;C;ypl*hF`9~-kb$tV`fQrXOEL>gw4$;y9a$rP|J6=UO)|M|2d3WgKhI{Yu+dp#+Uy9;z4X^7TKolr|k<>No1y6Q3nYZzM4HXQ97UplUvAJ4!6Y;@aoPmSe@ZxlkkrSg4=@d~=x}|UD2|v6LW+W9}9D>8e4a<Id%<uqiL*h7L%nNn@p13jSQ8WCjDHgn@HT^gJiwdPgYzZB_gkad$CztV@fIHMUWf!tUN9BTBvnU8+cw3Ya*;2h=Ho83gO+Wz<(^J#yO2rqL$SLaE4b}zY>9CR*cg({mPWNimS;S_x(37b!3TMbkT&v-n%9xZxzxQ26SmvA{WpKzdGZ6Q~s`zU~{Fh}itb5|w5Dw+m=pO1eZbu}O$=wk&vZ0*YT+ZfJD07{nJO!8H9dnj)=;POh@0RYBp&@sA^(3lh%ycIRvqbjjkwQbJQXJ!P8VMB2njm?#WSbYS<cU$FXUl)Xd=GI>TGNZwFTOzduL0K!Se=6sH?xXjUIT&`Km14*^hXxLR(NY4(S=VM8qufP73P9V&bV9)wlz-KQ~VhqZFFa)jK60o<hEHUW#z7=@3M*s>2STcH=<#yhm>!rYs%vzY*cb=pIJ*;*@6;^jg!CU<Mf_W0F=FP(q*pEGn=mpqVDmTdVd0YL7io|&Hpj&Nt8&P;~EXe!;7(e&1PmgWT}Drji{K})%IPjsXW4HhnG5<<4)9g)M(Q}UJ5PK($w2lb4M}v9g6dUi^fu|Wlh0O9tejhJml9XIgZc$;A{@t%cWL;iSNZ#f@PG+Czd~l0&;R>EjmuWGHvoqk4K6Nm_m1<e4sb@dx4kNk*tndik5RPiwv4ixHF(Z2f}Bsmwiay$+v&bjKPBo#iSTR---1oEV?b$t+G|$K=l{MP5kG)_-H~F(OaB+;N@25PWdz+AgKgxTyFFU%p8Va_#*E7EhRX`xm<FsovkA5aBTT?o=+4x79h}=^dlFD8!FBCkRZ9UptLHA5&PL!rP)pojM#@MCAXB37vYp#AU>700i`sMSy3Uc;kG~I+;Zp28<^eg7w)a5txkiHlEwLj;12|Wk6le{6_^ldET85ApJTe6D`0?`J`%^ABN_p9Ha5p>xar_Z!NR4xKQ1NDy344QN@8G+n`61x=bU^2ytBI2a;jjGU}q5ihydkQ*4Zu{NH`-o8-nsn2PN1^LWD#l5gsS~u#eve-B3SgsM6fdpu9O+CqtkYl;P^s>pJuy$X`pCsuQIMo~~fUYFd+38<mO2LyOIj9^s3!_qnL=Tp))H>Klr2ue*=SAQ%U7q;2Rl@@yoZ&;q`s&oo|#vj=p6=TAS+t}}34Kg-U}LR!k)$1J!KbzCqSOUWv`kAk{3tFQ<$b%Ta?q(g?jA3?Z#kP~4?000IFx;r4|v+9OwWTsVOjljXF750p?CNBif`6S|mx`9mdLnsRUQSOqult}jHU1NBodg@t<ZJV50%?9`gFfv%Aa?nB|Np7MQ0VZF^ruFT=Fbd-9M&rwwvJQ|SG*e!JSxM<*K$G(bq@shasMjTf1n&T<=h`_aW0XSwSo~u7i}AgZ`Ojt&FBBCbNvP#&Fb}DcBzyXS25fe^EH;&Ru<<qTo8vKQ8X^ttj;x@FZYl_Vn{McL?WhMWp^2f`h*H(aUQx3%n<4U%XDJaJoPVK`!|nVC^qiL+$|W9~Ds5a5#e>RrVgAXUP4bf~l3dWt%ChVhNG^Y`Vg4gVaGt(fjF;yUv1`6)`^94b!ab-pJ5~L(e=IUXg5v`6WaMg_R5!g3ZH6&S`?BqqOtvsV8sX_ayh|OELDg9xbWgge2TWyk1J1W`UCl__(6?E8vb`WV&OM~Z5^Vje5x~$C@Emu+V=Ddi{sbV3K*scjx*LG0q%T0!Vn3(cE(>2LJ$z^v?cmpJI%@__+{Hh&#!JJkWu2;E=V&7pI%9sDsNFhQ3v?7gVn6RAepHu8Qrv0h=v*DD(qCd>>Tsdbk(FChB`2oaIDqv>8N07aot7>4=X(tCiAE+J!?$R3gHLh<Dc73IXbL3;3)^u%6A<<Ggmv1YEuCb<Nag$KDmuo01C~iWBW1}PGVO|JNSj3^G5Sc~%}Xh&9WK5<)eNfqIo21F^y8!o03NWefnt)+S{g+U;&oD~ZSqK4`L$}Y^_C|&<gclqGCJGm=vpxJ<@^}t@KwNMA&Jr}kT|f{ZF9K|EMKR4_%R)jZn+@**mH9AN^$8YXyIiPBuJnJzU6YGpdcDr6D^8@w6bT`_RZ?h-e{)xdch!QH@Shr*;q({VxKI1Gk6FT0amUHelb&PJY|G!-<TeP!zlK-;%;v^FjD&jRxtu{G{@(K{9Ep!51^GvL=o{*i`SB7^{6(mWb(yJGTuBr9Mw#M^o%H`-*EY}JXLIC2x1#R8xM1haU4A?;;~#6_C>oB8?(rDMmi=10YIVD{c8xC-mXoKkyY!G($_%3Wg7g!zyNO5TOcknJG;l`hMPg@eKMGU$XbeM6??1rRwZd5{eIgl;VO+~jhJuCQ)e9iPS(G#-Ppgcghs(_w-Z;zQ21hwlNv#swi@knI~_wMT7r|1P8kDm9<Yzm4e&LmJIM?%eTqK4iA)KqS?p})+o%WC{?CJc+4grC2XhF_n8_MgB}jTqCq)U%O%OB*rz6ojs4jG*FW7)TY>et?+6urCAkDa4KA?0XGtZ=Y1eG^xZfyrP2X_jBc0Qsr@JgdLn`*Ly)#mJP_Cp^@`8Q_H?Ms^L5fKHvJ*S!Yfh;T=1I3A07VNAc0pjLy-_V!$>8yh$DksW`iz|t%qT@Xav|KU2WC5!%uaFKYY<Lb&_9+a-A`%youY$dixBpE%98%giP-T{F=qbUTjCc6UJq<76%yUQaK<7wWF2FCDlE)Mn>%xJ~@#!d<^*cbm{m2Q(IR$HT@*&}v&`JRNsa>-1e$JB1C~X4F23lNVYUVX0+7Qaj$iXIK&gu<YJB6PP|83d{pkUQ<`CM}q>DDN)Vz{$VS9uZ2QL0Ez))U#6Bhhz3Wn@d8H@Ef^N?)rUs1uj?f|8it*T!C%bwO403*S7qB4kfrQzIbCL7@9t1wwo1rmz4xZ2zSLxcJN>524p3T;(n-2v1hAgEZ)0+u#I^Xjr?L;B^T#Xz$K?wvus~pSy-znRuAW!h}jTLj^nfA2P!6+V1U$3?1_-KRyz_3;>=#r_@-_>ho2kI7FL|b@(Iz+nV*joczzjO^@jL4*Ppo3?ISnczkTeEs)AX>eUGZk1&!-2A_#FBPS!>30%K<qb8dU#9t1!$2Bn6+PZYyQYbWX%(C342(65u$^c;lPn?wS`)C{bIttMA?u_=oBw4R`$yfzw#H`Z6UHOw2f6FejvwIqm?GY(d%B96SA$vg%TA@NE5a#g(KDrAz8Ac1HT13=pE>N0<4y~!tavl9O^8!n%kn|eIK!(AoY3#8k{1#*W{%%xMvZX6A3>(T2TJowK!+laYH4UQ-(vV0TLxB<LX4+Zao5(c&vTP`9IAjPbQ{?TVyY3N&wv3fr60m0Qv$^mPqZi{M18s7JVZMipck#O;xXgEJ&QWj8I^Qu7I6;v|KrJs{ql_FDwCD31P{G&vh_TKR`e{=^FokAnHLFRfOb3I$^U0Lsy>F?+nET{W7swiFzFg-#g?bo{Lm>v5#<MHXJ3puIsAtX_iTvgm%lZr5kOP|swls2eWI&a*sGuCDsUVXvzP{yehHK3`U`n%SqW7sLfkhu4m8Jfuc){GKw@E+mGr>NC8!v6VA%$l<#ssb=KAz)l_+OC=6LX!VN3Wey|2&)4e8!o@mW+#L^jgV8GdD<%jBqmk%pKrTU0rZKrAwz|Pr~hNuX+<5ff!!<neKd^mh0O=6CaG<5*^p_O*%_-TrIZa>Wf^7j`1Sn%!Ng#vjhwl9pC0(ax4+r3sw|A|NeUS>1en71Ho<<9b_U+&teZrhuRH9bQF;-2Zua=+t;Lw&3~?%VsLt6`p$$`8`S;P<P<}u6P>IaW9sjNdl^ho*^{r@<(J>atfLGW@VqBV)saF%w$^<iI-JRerv|Qd_{`fxN~|BHB)KhBMy`lXvJ$R{^||%}kmyYtH$s>5N2&M-Qb!D|qN;onJm*`ea{i!ivgNxSzOngb4|`xM*0h9oo`K6Bi2uORucH;y0~Cvg?9bOO>LE-f42akz(l$sj>#4NcGXYIB_PwHZcmJ|8#irMM5HlM<!oEamlEph*e?wVBj?Sbt&Z}#|KI>)ctd8cO=@7=DXHd%E!C}3pWr_Ax56rg2qugrrpQ#({HPho*%_5*rX)g>LR!qDaET}S`G$J+-HDJma6soM-4~vSsudDa_U&c{wL|We#&US3;BdlFxUl>@s0dI&Em}m}qlhB30n^U`i8cY;8^nGq~kuadEZZc+<T>=r$!L4gMtzWpoJ;tm|McXR)c5bE^b)y&?zVY3wKXx>GG*WV_UPRX`uYaNvf7Cda+x$Gyp~y^Uh;<Y!z8zKE*$4a!04I8id!pzi>>m&Mv8ZiWA3s<3P`XiHx#WsZO&lnT5302|Y!ysWbv6}d>z$@n?|M+>r@;(mxD4%X=o%DHU{N)YYrQ??$_P@kc)sz)Wvk}Y%2Y1}WT(GWl_LBV>Ul{ibj(InIL>(zu@#9#>iIyZN(hy}gzkih;<G48)Pvd-oXA;$H{U-zd3|KNfcw{g@W>mEFqaarEZ*~pEgfL_fd%fcmxAN=?4faqD(NFq|Ka_ABUF`Wt#y8uZP@ViF)rX8Nh-8^v|H8T#u)pF4_rK!z6utO56&X>^32B^BQ;5{)vf-Pdp#dkhzCOBa3nN*dwYn0e9(7xz~5O1e~B^~{#2QdlnCNU%P`jOY-5930+iNeKrCnWyXBmqQ0&~-Roz?2Iz${6TfHPa0hb+EC>^83WNR4f6@t8eM#ia{Q5egW;<UBYv6T?k33f)xG!FSSz6yfVzOr`sf*uML-B9O)U%PJF23)C8vdP0gfE1clH%icYPANzt7y3UVjL8UU(z;^tU@UW`_!)VszGM;QjQh}<3EJu^R*@l3uBVEv8SrpmWxvoA<FJVZ!WolkI=3Q`g^28ZJ=8+vI^2v~VG64N8I=X!Fc_U#5OkWVnZpFI0smNZ94R2s2PzslTVFwPukFo4AU2KfP+bx=UZkk8^&Ida>CD7KLyx>~dWFBS^LE1UZ1j<4N<uU5BWiF3?n(1_oF~n!2L{$RV$Km;<?(Tb$jz2Xdx7u<gHv$6(Nq%GzHt&6vv1TFQxoUn8)F8YLPOw!>l=N{zR|8Iq*ogx%H3PmMNA`#|L+3Fb4ffLbM*=*HQ=~=@;6SQfFrY#gvUn(Kl(LpujdCZYMPS9UE&1QMd>~<K-71%wa%U!ugnV8-AwMlA$+?!AhFzctGOp3?x-`*z~YQeXAplSp!YLHyV|g~%Pw`zzGykrK#w|_RHV9!%=Tn-kl2;6P8K*Z9tvHg;Yg(~I(!C6t4YiLQJyf91nZh0J<Z757Q`{r7oB)wNo3<)&@2TA0<F=Ob|KGC3Kz`2K2D|&AvEa1%5$@PG)_-NE+)PzCyqkyk)&ErZrDwC2R>)fNJXlSNXYaNkmX+kWAGGBIW+0IMgrjE9ir(V<vQm8fbA#o#PMHevyIwq$YSv-%9n5j*(&l0;0D8W0^T#eRrEln*I==YB2F2o4_*9x>`+yF+DW~ZIJ5OGu+C*<p@g;bT}{6)MCfYv8e}v<_Qirh%J=khh6|^owqN~Dq>#~jR!jParE)l1^t32+z$~#J__HN(Afv^&QRFj=uB5B<c;8Q6z#<yC<`a@uS*xWABaDkqs0PU*s<zx`^gq1lvSxC=aD>T1zDeq@@?xaiTXTE>oMYR$Q1ppS*C$t5t>xMI?JsCF*RTH0-UenD`={QiLmXO!s&&y0RG4BVByXg(*g*H-_;N{y#ozYE>CIGM&CE#BG8_a}uo!~k42NS0<_KoMf^OQ|)k@=2HjY_iCfl2jK}aUwZ6@7=@<#+SPSYg0k+{iUOZdMf_A6|o$#G}+jAw*d@z73<Q*X0~VKWVB5kJqWRFI3A5Y_*y;W<$n?6srVfsKfB?)4#{xw&C!K*ctIEMn1@M}1ND96MuN$%<C$5F$%#BS1)=7!yGX6@W8{jG4YG)H2+bYk6<zGue!ZthNG{Sjj)fGx*ftR<GKT!V6&g$5mrH+;j(R;ZHS-H5fiE{({^eZ3-bdf4XF^X`xVk^9c3%bf;RlU$lUdh3}(C4?d%5l>K3dstMAjY&ywY(%b(~%L1Tx@qn*O4p51VV{X2C+oliLgA!B4>+fG{n&d=hHW2I|*|5ClUb=GcW>dd%<`dyH%e#azrRb)3KEmV0C2ReY30FI(?=j9bX&YSD7VP`FFo!mWD$8jyrokH9k}g8AKP_w;%`n-4g-wDhhyd@~FM-yG3g6{3g23v9v7^p+kzVf$PZR~cP7g`w_=@>gnWSy6{py8JgYXmPPII#m`GFFD3{(eqNu45W6pI<0HzH$XY97c0P@w`Do|lJ&8|qQ`;)BHN;E!nYZ(fiuo4iuX+fMg%!;lC0*syBGw9dzFn?lRrYad3GKONw)8=CKZ{S#?qesY(;@<3M?gf0qf-eR~Bf$FBENzO{UtyuCA|GM_|MsrQ5T941g(kfs>TJtM5TLn7;yEUhQ(9zx><r$3#3u+PAzu1%@2pPfZrLUJLDWUk8(Kg1ZqR><2jR~X$Aav$qA@#>Kfdt4M$)tTEX+H?`W-NIR&Rm6rnL5I7GQLR?3r1(5Zcz*3B88cDgfs32{=>!^w}#+oW*<w`=)pXurwyP@+7233V~>j`!JQ7nmcfHmQ;KGr2YI>!1$Jp5EgM8B_DwWDiwMPDTQ+KmpPis;&8X66k57cohc1y@*g|`Hts~M#@qazLJTvKJyt*ypFB6ReF(9ns7+eZ<iRWE&d3YH=;NPewzXg_)m#ZHgi}BMIK0k5zSZXF-ooe9KXKNgPKR}~wmdr=?N<*k<$Ol(O_Fat?Fn5JVQ`)w1WG^-pJ-)vBY^--{0!u4Rv_Ih0zG^K`*ht_?{9=%0wmtw1K<;M$Y4a@hH!yXQ_gLABO(DxM%drPDh>%--JV7&5kkg6tbimc~0mpA8WIs28nS0Sdq%j+bpztRPMwQkIUwWxmVe4A<qkezYN!Up$z)%xR*Xsddx>Fr>hsCWwId+<!C-`<2H<M8q$}!=My%k5#`H^RH_FL}hOBl%wNE;fSb<MuUEg}^72LTxD<^OA`Rn&eK_B5KuHJ{Ukg{MdF7WLqN9~1#(1j+an4llJHYNu=6Joi+58`?Xn`61fhaqqoAf{2OnV!0ADw4|qrdRec+Y~CEY1A>&b`9roD4U0Zn89;A$!Txts`y|fg37Tb5LeQ=0lwpJ)xD?6(V&)ZuDZj_LUMkATUW;Gg3|<6nt&TW8>1>`Luy0#rF)cKsxvnvJTw~*M9_oVDMF9&#^B3y9#J&st%JZL>sWTaT(TZe2U^F=vWb`qNtcWvHq5B?Y=nYqFaBCzW215DYW_>NqXLYHB!a|9omH}fJb!PZxx;JMwg_-GWZCp<7Fy-KM7!lYIz5P>k(ub{)6DGs#)il8;HU6YqT#fFDgd^ZZ&9T4kQ%<#L(On`8z>)?Kp(An+S!WBLB)Y{p2+xq&N~csVbmua@!BH6ZF=2qTS572`LP~6aXUoKE%A`7U+(03E+jsS!C^|wrwC>BloXf<*E(Dx+C@w&oJj=_f7v0e>dvWMi|KQxp>PGs068{a<D|V4~PN1&oH5#hc<hCTUu;0q~WQ=%_#We@WTJZ7JcZRLm?Z-e2@s>;g9fng5hsNqC4sxg<KQEA0g;`JJ1jUQL8#E~j#`YLL--({COdT!w%5Cm)f<(#Z|3ka6n95O!P8wjx^tL9i{2lyew~eeki}}OHXzr)*;P6?rtcN<fp>fIx8()frR>@GTAI?&hdx8gs2-2_${L1K$#q|wFX=v7M#GC>J)J?<S8BNzj*ATBF9^G?AuklxHDeZ_F*(CId-)Vnpk#YARZsCF1j{5;Qm7D?JSg4b|@eH*%Uk7mZ<lep}!cn}+5}OX0UK|%=Tfy19Pq}`a!1t8Gx!t8u^TXpv-6nIJ41&984)Mti*hxl~k8&!isYRarqx>{k&2qgP=O@{b0?uA=7x9$IYUrYt{uc6VCAF9gwtQ@^zZm|s$wotD9;4=StZ0E?K>Qt9?@Kx6Z5wSO_0E3WM_zx7u%uAu#1`ix3dG5h*)32A<mAuj@8m9|dLNawe?Y5WeO_dt+W|}wx-=-WQp@XC^yx)-{hDGaSm%kaO3XUx{R%CY>D2PerE2xT;X*8mqZP4Jb?S_tn5@e_Psd<t;Q3+Modgz-1oTp_zLake(w1R!uPbAnel5QF>Pu$dJp>6U{7jUL=_ohl^1Lx8CEKRiuhlLtk9C;B5?S<ExUTp&Bb-jnV}<pNMHepUhpZ;@)3xs|kHA77D#2+6r7TsxsqVQ)DCP#sBAHNkq_H;_kwhz7&z5{{T;Ut^M=Az`>W>R`JwZ6OoVcu_IGcNLLM9Liis%l_1Ya#FFNI4$11Si4j|e6-?}K!Jh6Y#YmaC>nM_>*X_AH@yy?Z!t^R&*Cy7V05t2e^ixn^z`itN^v#nG2pX%aezW9O`xW@me*^nQ$bw~@Tj9A(Ow^sWdUbhvnPe(A@0Z%0t^@8Wh-M2jHA$_e|TW(-i4&3AB}q|{J9K<Q^oGqp{pSCF{R0`-0#{F%Y-XNU`pxId@&uBPa0*DQ!9#m3{FJNtYbmqw-1WeEoz;pH_vdpJ?SWjGB&>M|5guqj<0IOL$C6YRj2w?!vp$&u|}2R-<ceIz_xIC#V;QC38{O$}CG#Az-0Tj1Tz;N+_r`23L8SHC44aj2d^;*)^HE*FLr#F*!G(onUwN-$icd4WRGnU=X4o3fMyiDYUp4XMKgm$bN_(w?c#JdrAW=8BY50~eCJq-F=eXhS=htCR8CJab<XoVBtAtJ_GVZ$X<8AQ@=@;_I-u?iPp75QfAF!;kr(f{3-(w7MK*8VCU6o?kT-I7N`F78|xC7eM3k#z_A=;CGihDgWul+Q^KYQnvh+yzI25aLGmehf#f(^}|`zLXn*?SSJ4<gP#H{@(*2~vri<q?OXTsmEu!-`L#GCQd5GDVr7ciBZh;Eqwa=EwP!P-p+O4kkK`$e3tn4%+0N$Ko}^iU38XN}JbuPj1F+E9Z~0!!Ir|<95xJCbaO+bQA{<=Z!-6Z#2aWUBV_9hiH!6;DASm^P4yuiB4{SqZ1yw+|#ci>`EeFOL6y?9*J$KytmMoNZlqxd0{5!nI@2QrmkZN=nbfN1CL;Xe!Pp`E%0c&%!+tS)lZRr30bf+!N8g2#Z#)8b%)G>L@;>2c)jmVAF(1>Lla@24<_4h(KIA2yY7@vLWJ@Jze%en)%$xZ@d3Rd~wk@zlkR*RKZPa93G8m$17_;fOjtbXWB11>dx0`2F!@g8<;|MHJg<x32oDV6X<xa12hmLf(MXKT%|W1{4@BL-5K1R%g4{x!d%OUivD@li>|mPq;jnJ7Q<azmhVOBX@o5W&)Q{xN&7cIZv{2r4i7PSIoO)(mAW^x1d#2DQ|PSbI~H4zyiU)aEuHcc*H1QQ|>R63}Nf->jwg8$N=su;~7o^&%+;6pCMC=u-?Y2<sdR=N4ci;hqfP5a}e&j<W~3r%{5SLlev;s`>Ie_jye}o4iC+*#?ZEfLl*5(SryfNU@;jbKYV_5|d=2EdCCPjDb6qu*XQWLWQ}N*spACtJu4lC_FRQ(F#Ov#;(oLtpq}S@_ETO0yjSaJbeMSyTvr%T6HkYva`Q7OJE7~m4B#Pp(`O<CALB|N=|2CWi?cXWw*DKQc9VW+9H$L#xTYhBPIm50J{LK02|lp@BGyMEb^U`L7J%_O07-Cmt~2_*OMuI7F<a(%_z}pIzbyIV}??@=?cofIrM4M0foMj#5P?=$D>weDU-%>&#`jBnW-JF{!-iHS0*t)gdvq!NGR9&`mVa=c&-X?Au($DZg@P3$TpRWAvdj5Ptm97z>M|Ww`Taur8ww*i((Rr(<y$Y=}oN@)$H}}*U%1P7;M8XY~L3i8Fs@Z%8x(4_6S?pu-LXLEWEP454#K>yN=g?Z<`8;_0236zSvJXrcbK#NdETq(Uw2+(y=-o{c9_O3Yp13j38ykzG4<DFDhc+B2^B=o336?B`S$RQWT1J+OILYn~mR~hV$if<;({}u@HV7ts)Qy0QFjYKl0|(Br}Bpu5!|c?@%wN<UAYGbosnFqu#aHj?j?AAb0->b8z%;-tBrB9x$#UPJm13g`X+K@%eC3F5@E4RU>+?r6{#nT`ng{=K^$+Xvib{rlTKOU)LFWQ%oO=pI?^suD<n;>byy;?cGtU+ufS``c>o1a=HJvKI;bC7MP#d{{n5MwOZiNvyh9vFSR<tBYa1al3_4w?X+4NNw8*1?$0#Cr8&Ghvpi@ZDD*ze(+<_R9U~HFtN(|iy0!*r(t1aX>AtmtgJ>g_yWfxV5!#%c$m^q^$a%-C#^>wn1AHP`ZuCCsbUVH`X96PiS|i(0SE~=x);~Uv#jDTEF|M@+t(JR8>nXx)spPcgDnw`+^>`*v1+Y5t6cJG-yKtGW5HKt<3|g@m!0KYVH9<l}z?d|Y5t2!3sdSVV5gD@(hJ^=|SLqU$j>KBl<`%}qI4Fp<1O_T%Wl9X?MJv9x^xFKo!+XczaP?WO=hvaHA07}43=R_?9^<X7{Qp<{y;-&D+y1345-Up|vG~9!x{i}(f)%AV?*jtX44?xmP(LXp04ALjTbV?IrM47Os`H+)e~o_P*RMidk@%=o`_^he0dpV-KsX>66G{kk!B~nIC6XWH016chl;oAL70fgg0+JvC1Oo&B00;m805%$oeAW)YnuAcayE@-EgD(R}zf24K;J;H$9J4+rs2oCY#<W<J0u=2G7c{9^Zz6@zsMq*erH|i_vGLpvf9Z%;ZK|)5V_y<$BEp-jXz2~}05m0VBM*GNC`c%Xl0oz+f*!Tmf;4ycswvaUUmPsIZ-ll}SX7BO0d)W1r~)1l-of+&{f?%Z0v2yDC@&zGKCgs(V45-Dj|Oe-lJ<{beHV)v%aAmJlygG*3=Pr$R*``V2PD@ceUd=N)<w$68R=#qtt20^5#mApZ!j1o?o){HU9)a3gU;JegBMkAfZs*?Dh6a0K7mZJ(o~HtKC;EFCTg^pZH?)$N<CH>%Mx5ba2lploucGE_Y|0|))Cx0XSDI;Kg6LMdmmFboqC5l-`&ruPUF=f(sNv`uHY>nFkugS&2c2a;sq8{?OV9h@nPiNW8sW4HT6+t9R278iPxn=tCDOtMQ$STV>(b<`>OywI)n-K=C$;jqy%X%;+C-{D=>{ujOzO#Se4mF4A_u_$j!>9yyD!dM^lQrCl?LrmMLLagZ3bzZOtUEC4d*$(!1)i0d4@OBeQcLCe4|pikj;y4E0XYfS!T3S5j@|+XKM`oS+h*+6Jl*J*a$iHO{*hepmntuB1Gs0P7|sYm#htdKQ%SFX=+sRf)Zx-CJ2P8WY5mK@|7{PFN~P7(@{KA=TdoNMDLn0#IszA8F(muStCqRGA7)d`cELdYEgB3Ff_EGi~ETL7562T(X~276BGOLD$HM_poY2{5v=jrKvFNYob*JlP^!|>J@i&5A%<^Syc`}dngQe;L*&R8f+yX+XPyX0z<>TgcadUWD)5n*F(^0fx{HFktzg)&S3IF4GfaMdMe%-A3M;c==4kWLK<9%Qs|QHO{@SK#0~mg_txnOM)nqtV-$0<evowT1J3kf0O^`aA%0#t(Cpo%QgU=K*$s%AMMH3cNKZz77TUxc_jM1%Kz-s_o#ULE3G^blEgTL9w-8ipY*kGpwp=mT8?%a6Xc2Y45oNl2;-*>^=Bt)e=^pmdVTacsZ^;Q+eonql?K^6GuZE$)2%bF&GMc_?Cnj#)dV$y{Z59(MSd_vd8Sk{gG1{0<ne8nbYGlp7hD`5@kkXS`fp$h19n$X!N{nU!K-$-oXQd;lJt!n<NvQin$fI3djQN1RO5`Jrl{3}!@=u3Mr_=(Yb`tpfD6a@2be{`vqaB5C1J;FjaK_n>b9kj1c0O;af!tXdmxpEXunW})23Fz5*rf{b?fj;7b3W$kkp?L6&XS8lr@;&~;}ONWn00CJ>kMEvxZ$C5&L5ngvoo-7*0=C&O}kUQ(*#lT1k)r`RKwf^_uVQ=BseU!=C=d|B(|#{53+8T3z9s9hprkAb^&KpvVR&H9Io}@mtVp`f5bWE=_QL*qXQzw4S<FMOe3df2tPqt`vrIWDsgNRPLMIF=FJu?!A4^D_;aQFJHT^;RMR7<(q%e}c8fPtQpdD(0Ie`lCiKu4L+oU-`p|EMp`FbV+f>1b1GfKcx}5GUwlRMt#)A`)8q^?dhjkS}s$^iEy+PkeqF;unRDm}Ab#MfLCTM$S%wJ*=J?2F-^S5a+wknVvXn8D6g#Bw{*`#KT+RSL00S<^ItbuK=n%VCIb2AHFJ6sy@hjeS&IU>U(tUu0KrFv@}`ZS?8JZVJhoQxx9<vC5A-#SNXJrf{h39rg2{$*|bdBM?5^IfP@D1>E6TKCE`KDH_H5sa<PtyMW}idWzxs3#;Uk&Pw{Dg}#BmY?eMgL&leEcUK{wy`-t!(-+)#u!mFsIbduPrkNWf;Y~XrT6d__&<cEX!{a&7yhqGkA_~{AYRpC*&kzv-JqyCm{p9N`;+c+RR@c6hBttqMno<DnFz>ANw|Wqkm6lmqBwI_&}ip(oBVLtZ0+MM?>`BqPI^AHcCT}0kC-1M?x~aj5(WZ%i~XJgiN00ko2bZxut7pC2HrSCvMI6GRDV1aZlI4Ax-zea|KP^KETxmmJpSTDdi_63bvbrSZRNg3AZ$>IH+{H?1wxSu^35~VkS(!!cUDh|r#R{;c~WCPmqtA|HS(>F0M}qZo&}idLKMc}ONe3xZgj{s9?V%=@i|WS@gYn+>?yJhIvltYHVA_|IL((94=#9My2Z72iCx;U8L0>hiY`VyQNslM4tupK$Luqjnh3GnyJUinrYXT+U=N-YbNgb(0xAtbEi+~lY~Hb}jx@%DaUv=|+9YT2)C9u+(<`ptBQ+3zZzyNXv4SV8t-r7h2q#daVqAd1Kmn?SfKz29#V*!bEQVNVvfx?2RRcfgFR()Y;8VJ)*XNgyg@ja61X6AlqmTu0?7DCbs!zvZn)h2nV)wxr?EBYBjw(#KGb$r$8erdCfkqYpFAkDzFH0z^9_6wMN+gWaIg#@wr6~*)qk@f*cT_HI$P-9xn~MOHotRYq4dr(gyNb<j=&>A&zG0PDSXOE{uVH{V*yNd!N9$8>?AtB}FdJZiEZeueWy3z}vV{h<?0t`zVi<}05wwq<PxCO<2j<1;3}dZ#`$}m~)CKx$h0w3zb<-r{<=afC3Pbny@wU!Wi5GVEdCW%p<SbRl-wR-omPXeIcrD_b_TzIQ<|=Wf7xp(=BHncy1`CTZ6u$P+qyyMLtt+Y#A?@v_IM(4Pkq1siKfDv69jzb!Ol+hv?+2tQ&nrRME-;v@GGE%SC%13X+4Gn9ZcMb%UYXlNr`<!r<nJR&*_|h44Ogzl1U=-sgTx~UBgU~kKS!YM>sWg8oT2t!dW<-Z1o@;-d;-wsh;V;@4M|`C2k{u4#8o6U&@(6kqH=3~x+{9B>Ng_=#a|-Cp-68;37>+K=Nz>te-PXr;5B(HLZBs07{Lj|4!FrRGP=Cx;8Hv8Tst?X+pf0Y6h+zovw^*p%u{8*$b24{?+hW^JB;CBmLo|;6fq0f6GZjVn>A~D;Sen+9q)g$;S7KdQ<=!QUfV_JsdWaaA(TSP9qy)78(Km#)vOT?Uk8IrJr6-Veq85;qdmrknpNPl*%dV1=V`mG5UD|78*^qp#g?dZ3<w)<3O7N#j@*?oy^i-l2WSQ16V9%X(=ofa$V;f>0)Mu(&OhPO&SHBEC4pj0|F&RE)@>oiNj#@+z{&C0R7aG38F<r#BhdSN>yAN~KRb~ieb!(Mq1M6oN?*m8gnzc(x7sGM%N7-HHORZC2WrL{SGCh%7C4{Dg%Ui;1kB?x&1QH<FH>u6*6qZkwZAKEj6VP^pchA!6*P#b7d{@!Vz7FtoXSBz-JABPqste3H-1swwfuf{+WH>-d;1eJJg+JTsJJGkspapZY}1P~G5a1Ul(G;u3=1HTyB6vdj9Fn?gV>K6LQi}<rx0r@${MQ^j;Ye3p{(Ewo45*@mD**Zsf#repQrabzu2hdF3QFPIutoPH`HMrut|xZGKfDk=PcF?c6FyrzYkJeSMuQ1xD6D?B7jRm_%-%StIParhC$Um6D;BMaLIUl#rGy+R&^IgAB+;I8x3kd+)rKp06gWOh7`}TjTD-eyQGlJ`&<Am!3k91h1>w!kBvn6RZ2NuG4ED!j$?Uqr+(0A*mS*VH)-W=&@tlBB<*s)iSpo@4(nWW9oHkm!t2cE)#62m(9-~?K1j#!X7<q5_Vh%hcbq@oJ56fu#3_;CLVIAaS^HYh>0HPn+Lau^saGOHj_B=F_^(S1!J=3iJwmkx-8~y^weW?>w&$I^jGbaFJ*8In<(i51?<SyJLZA&`@W=3LC!)%)l_=R?*j!^7WP3JNY2D1z<NOory|xE@1?|-r+2uTo89q7qxPe3UCExXp%?bOFIk%G?3iX`B*dE9K5YN;+SMfW_g62sKzp~hg^H`}Ok;}hHJ(35-VSsnaj{oT6b9Rr8<V8z{o<KSJsaiCz>X4G$KP2Jq)SblEpvU5}HPyA;tc_xIKR%822p-)`1-2>MJ8wQrL>e$BvzQy*;<_1Y#z5T5htp?3S8GoQ_$K@%e0?^H8bT$QEYLq2-hMNlN?3f*)^yF!F0b+9BDaniPz1crKjYa791>|p;YoW0`xVtox-$<GQJv1VSUJeY!5&RuawlyTU-#pW;&TR>NcC_swEkc^%_K=ayFxjX5=#hvyG_wwb3eNx3N!2Xm`t!2m?4*yB$)HZ4+?!ZwcnmwQKb$5;KlNzpsa##V9m&T6(;l#g$mZ`#w!xn4l>?P!Znpy${eQHv3JpxCZ=s;2y1P(dXTYaIL%w%x#I;n&Da0#1oYPP?nd1YQ8hdHv=p0yhpOeDEB+c>9nW>mI1ps$wk$19`_nG{u)@++35~)o3r6OG?j*s?Kh637$x4um*o`2@zw{qKsR{VT+=jL9m|R^SbVh^Mm7)(EIl)fdlU4E;bO1^FE#GILML&5fNDJeid-{`5<6@9i?%_8<HeQov653M)5zI3^281N;j3vQTaAoWU<RJ^~+@fFC?)<?pfA2=4Q~{h69G8F&p<l#2inWI0ZS#m269O-OAAy74kLj-q;DwKAC5v+<xF`GBOGj|23f<_M-mZ9|mBwxY)5ZCe5@h&#JsM%2*SUir3Rt>$z!I4RENWzL6@yke6Lp*r(-Lp4i~ztAMM>vO-5kPbL9U<!f?14HHv%%I2Q(4~`7fKo)Dq`<`lJ;`ycVHqmJYg|42py=tkP^-nyZ<+&Fn7my%;p_9}Z;8G$eag%Q>>bPcDdrbSaa<Hgtx8&xPuzqNKrFz+nfE!co4C8vqj{^ndvsG3)#Wj<iFwo$`r*^KZN@8RjdUl=<c6b)fca<bHK-CdVjg5r1~m*ec3|_B6WrUMH>gi45}tO~9yFDXq_}`-bU?s2w(md@(J@GXDNai)9yGy2}2SOj0Z^nU6@-Q!>@pd=`UhlM5=&t19)E2D3LH@ULqdy3O%4%A*haxr9DL%i+VBVJE`-AqFUs74dht-+yjdoN)y3EIUr_Jn7~ISy_{$locLXWL<72%Ob2v&v1F#1LTaPhU<Ban2i;@m)AFTUftrYcGxsTMZzP9t#%Q{Mr7J*oc>(^d$MP)d>u}_ZE*F9b4#UdLQ?+Ch=TMtJ86}|%Bc^)$|20TGAp3;3s%Nt$TBj|U9^TzE@yyxW45Ix8R7rvOYm|3Cc!X~#PcCmja1d_G53Sb<AC5A!*1lFM<{Gm7@ncWUGEw{N-_#5@t#wh%}8)EiyDC{%tm~g#-Md*bCS4Sn0>)gJ3`I+p-_VeI#L4`m<KgeT>9}vLN!}xh^gprz@xc&vY{?vl!8W9*j+$aS{$t2j($6^s$df4Bg-Xq*ABVD(v}*xjA24<^!}UJ5~<QwR|A5tJrtocy%JSa=DLoeL_8St$%i=xF=vU)$iau8E*X?iVY7KvU`0~RgE!L?I^O*`a(rBT1BYLYSe2*+2^P2aQ-4mW$B<oI;BTN65uLfLE=2VQo?)7-JtNVDc?)4|dD&@JY`rfu=b1=IC*Km5`=rus;nrmH(I-(7jFh|iu?ZHO<E=ALG(UQ1-r{_je`k2p5D0kRTUzwPbrv)^m6pdfJwy}80vTVP`pal%YC)_4=g9bXo(6dwrh3FDO6jtS?H9;}8s0+D`PYJ;U0vl08Q4#hVM_{hd|A!IfqkM9k@&@u(bw;(hcw;?m|Xb%p=Dyj*vHRb6Y&d>)QFM77nSM)IbupS7{53G#uKIXL7UI$c3rIVzVTKd^_*rU)lEeUjS&J$BmA&k&V(z3&O$QM1&#IwFinlwa=L%}GXO|fm0!zyt}CNZBEu4iLR1lXg6zCo-h*rNN3Ln2+ci0g?~r^xI%$<BP!yeuvX@9>3r#8E_R))JJcgvd93AgXkoY2eQ-!u4?_jy9R8twqBV2-Zw1af5Z#LUN1R0<gmDwoES!*wUs3|~LGOcV-kb!}zv+|44y+~3GDH|IeKO2TVuuYc}r=OKYuZisqwvtBT56J=mrIIPF<qCi=h0}0nVn9$LIbzq@(tLe^OCRlk!5|?x0H3kru>pEEWQWe16*M5|8<ZCwGcMT#Q1Wisep3}!gYdfTrHm4*GfWscT&kMhXpzBTpEr$iXpH%&9vv@dEua}9DvepATfKay1}2hFX3Um!f-z~E4)4Yl$!n;e9lvAFo=j8(RZckOj0CPH$O66SJfy7fsbamYrN%fgLQc6G=zh}TS2%syaQ&i4cgn^w?Dq~ObNKDoQ4?&|*^gJ!@E85Ly_-MqRqpjJ4sPQuW;BTxO#(PpuiHbLUCq|q30`)(&U7I*^Mn5}2l81VoN1iN2oVlO`4oxEq+X7kEt1fhuE{3PR~?mse=Jq6X3Vz>N^Ci{TNHZjn)a$a9NzwSU(QoJhy#aLQ#*2O6jf3Ao{W?#Lj9xJE@pn>`xIT=Lk5)hMC8{_vp}%=CoY9NfYT2&nYrpeKlKse9_g#Jj)g4gmv34e$Z=6~_e#rm;ZlzpnAM6L#;E)gRG0+$$XwvZdb!r=dXi9MJa=P;qED`ksV;hD=tm!-$kG)-&#-8B1kW;-2XgnC*j9in_DCf1jdD<vX|b1kfony;h#}uls+#jtE6=XpFT;qYAmu`Tl-r=`441YYltjI$XVNv&Kxt_c&7Frz^L5zJT|cklFWN+-D-0!Phk4VS3k#%N0aBGFr9t(%7Dkh}(E)>{XDv$Ijv2arvrnYjzKkca7z9HJsQVMXTO`Bk9o=LuJzGM~O-_CSsve7s$$K4DSIJOh{9?t8@uP0e%oeNnZWd)>KL`wt78ab&f#z^xRH(CYu|G%Zdl|xR+f^XagphJ1j)BxC8DlNTx>+4EaEeHU?M~A#lmRu#Q)zv;Ab+Z1N8i%S%5x*Pg0Z(%4z65V1qH|zioJGNtMHiEJjwnAzH`&Oh)m(kWcc%>_9hL|q)wg`cL~mR;>>Pam0iq=ocnj*(BY^Vg*8#gcm>5!6d$_nuXz+}49jSHy_&i}?ejuA%bcZCYuLrqnw3&e>c*B$MlfB-lGT`_?yO;CPSjNa3>Um!I}JHT{@Wx}8~SyC9pYvAzM*{GEj;jK#vFG^&+&RO#Z%J~bK|ELuIF`T9*Pqca`~-W1V|B$HOwh#aSGga+iJ-#ytDV$9(0m+t(^;yG{Y?aBK?qzEO#6K-PeQ%fKxn;Q>zKKqMk+@FdJZoQ@xV@Hzj4laK<lVD-_S^653dh0FNW0D7@QGzK=1?Gsi^?!O3Lay0@$PZDuVH6n=a%NITA5vWy(2I>QJ@%wvo!B(tAXv?H&;jk;&C12m(mDtTg!yyw6da@mR%-<sEE_>|;hd9^jH)1;T&rX*(a-y%6vqFbdv@t<E>szP3*?Cv;LPuB?Y%ygpn)KeMM&lNaJu)r~~+kCNl5CpM#ZB97k9c)PmF}R(E@SJjdVAaMX2+D+2^9|O1gz>x>vbh!fCs$#wUZ2HClLK!$y(L^s3XL7GR`~${JnU`kj&e1YHhb{mJ@F?Y<8zpL=WkC)aCk)$r+U43)w8AW@BJ%}iuxP}f|l=96c66A3>S+?C}H{I1V>Ga7&J)ltGIpFm#+~#y3f14u=Ca~Um&$Rf^JdCpIU_iXNybx$;}-+X1M_JhRQO6gc9IE%>;3QRK^2kw9lmzun(9vzn%8!CTKm4T3W<@*VQiAqgvhFE3PzAdFXBZ&>t5Aoa}OLu*N-bhWg%6T_HC*60Xn9j|H%??%7UY$H^|CfTLvoO~#TW1CILl#4^|KtEi`eMQr@%;e02Tz_Qx<@1+L@5o(@n9;W8U=!z-di8ynf)^ON`(oiE&B2Lcj4gBP8-f;~rf38m~!{fPr<)ez2(cd&mMOUo~B3fR{zk1{(T5cfEb0B<vSc`}dq%it<;>B^)P2{2AkONF9q~(5dsw@j^M!D<&cvfu8O{Sd!`71Z4r$*86^ZJ$+qNk?lf$-GtU+FKbc^o<vU@DIYQi0g<sX=g?B}AYJFaW?|BW-s%izZ+2MJR?xSgM1|osaM^yAZV6)}c(osi=;xwx+F?B5Pc!RC%Jdi3zs2T;6BL%u+L_<2!g%GTy+#oO-P?J_Xm1%RL`(R>M?9j(LVKcdENhBr*x4ow^V?ctfagvRkQ$LajI&f=4+n3}8qdLFcS~bIlZc!Q@`G@oEmNi+;)Btu`WH25iz*zD8uXWg)hwJJb|g%olj8j)G_sj4qN!_6=JHv+$HBV9?qcir)OH?)om<1penzRuQMH?+0oh7Br!B=08Poj#k5z-^uiT|0jMj4eg`3cZkoGAdxG_@k%_=&QMC?_n8~!D?(-r+n;7iNh5T$F~FeRyt}j0Qn0DuO}abG$}xIG){6+g-O!d&s3FogI4n&5$xibKioBP38Q%dcrv`cA^S*^AzusOVUX0M`!v}Q_WJ>v)*w(m@Zi0>Avs>FNwno(^n1BK_fG%t5AGYBzrgdtB(#<U5fE9FD^qp?jmWK!~+W3_Glit#apywh~s2(B}Dj%iLvr4BAm0>U$ip$2;08iqr&6=6l4|MP3984PdV}^8yeeni*S!nKF1WRCg8p^7M6;O)cy%M4siFB#pHw@B0x^GoCh@7ZR^`Q>5DDu@AFKHicDft*$>LVDTL$4Z|KX5DWbzi3c7K5&T>l`ja&5IwdLIo8^#Asc-wY<Lu?L1?%&9gJ>d|>LyXQP@tx4l+U<thFXOVR31#zk9jpM$2L@FQ?er-aQ0AUc_z<g3y~el51(vm<i)!S~fRS{N)40E9)hz*wXgwC{E!9H8fWr)u|E%<G-GzuvOA=+g(ULh6*0_&u&J#UOp0L#y2wo6;2=ga~`Wm_k^TW#UWOrt1RWh5Af^fULT@Akh{T5PB=y<`!EsFV&^K<JDN5I-t{4FdF7VJoS*A=3c|sVA9pMb<K?J*?}`~7lj7R{l&HAwW5FYlE9GX-TNXSO9?jr(GT#Vi*QN-vz-&yeYC%1ob7vFA8{|I1R&jscj|l?zl`-GMk2=S2!jh*Wy&Oo7N@PS#c{04c8q3&RMw<a_aGeu*6huaW||faX1tBR9?BgnQ2G*=3T+~3TpeJ1;iWT~Rx{8wS^7ni8|9X^O-YgIYRGM!YTiN;10*dw`5X5M^vUB4k@Uj@vp0>yW!qd;(H*U>D2&~#C2vzW!&_2Gx0jahGEnzDdmXKut?QBjdtp}7g)jMxTIU}HG6YKKpVtPbI<X7rXtKA99akuIDDa$Zrsy2bA`wZOxjnqUfelf?Iq@F~x;&<PNw7QI(Ri)-d?!Q4PNE`@eoL`5YIx*X#utcV4FhoW5SmS!J=mzj9$zQuC>c<(fv7H@sVxgE44aZI-9lk@#mY`F&~tr@L-`3+DfhEzU*5nZ|ENzgQ(3kV?eys>{N#sd4aH9!$a1$JkSb^Co;o7@eUO(ttS9`zh4(vB!*5=o*hLh1FSE-Aucq7`-Y6@+P>M$)e)8C?Afm@SuD>)YCKr813H1_%Mr<+lBeD{D2q#7!FD(ERqSs{-!uLNKB67)K8m&*2ZuZ&8gFQBeQDq_dz2}xDj-gEcTg>dXs>~brT7mi%L9=>CG7ZZ-#=G>~^p>Ll=3e3;e!wC)M+)JgsaCOqXm=MH6aMA}1kJ{Yyw_)4Bd|2N3ncs@v_xPK!;tS&Q?(}P52hFY^sA_*6-o^Q+Fgg|0Q*`=sKb~?=$mSEMe6uCz?ay`u+YYozhB6pA;b{j<;5$<4&T-s5VO1J&uJznZ*i!il#e}qQc~SESd#FqWQ6z-4^>GG5Z2Icn**&1vLCA0hT(Ff4w?E70qVd_$)xQjpGq)gKN+lNTQ+2ki5goLYH4CZWRL`Q?Dnko66vUhvRBJc3o9T9j7B1$Uok6vz1`)Sz^qVghBVY#-Feb=wqiEyQsO5SpWyI-^u$6MQH6_kxCnx+g-kIndAE$QRlWDx8%V~Njqq#_s)(gG7g~F*Og_2$#dihl+0;rP7{8C5_SVZObwOiCP^sLhR{kW<9Zc`6ze1_TjJ+l7v|Dyk1l1pawgsqU>>PjP*2+jLKEQCqD)<R3XhgGTTmB#cEQRe@LQdn2-vXF8TuHgqi(RM34B(Hs8Gdb1(8gm1t3_8r0C>NnM0!PX?EsDNdV%stIA~qmwrCu%AnKIuoj{Ib#=Ph9qO$CY%|e2HUJ@h<+04Z8tlMwzl%(l13l;t&=r$TL$J7pSeu{(rDOGFT7-v1o!+H{!_M9z9U0CfOse%^G;D}FB=|fM_Z$?<eUD>Ak#b9v{!R3C_u%gqjBtRSK(R^XTpLm!}Rk0!py~Q?qT7-)K#kJOSeKKtlpuIqP_!YsP(9_0fwni<~9rlV%3I?zRj>A^LFv<K9Cq%gSU=oIKRrN{UxgI>-tlec*f8cD`_x4YM`Ext~<T=%-_kUgX)k5&FWNIQ`0eX~y8j3v&^Jvz|?LwE?Rp$z4Ny@N*)MNOFv-=6sB=JP6^WqJE1|Ch#q6g^nDm&dBG@2^@r=)m?r$4W*RpMia*r`riQc^VD2}~=3C#}?AdZb8X0gac#rChWb)Qh`mn31pI6D>YE1PS3FJZ=<;#K4Ao;RwTl-;Tdh2|W@Hv<;3`B7#l31Yf>}T*uX?Jq&(y*vJf{;aL|PN|o=UEQXk7s#Jd`$ZL8!qH>2T3DGRV?g%gVvBm4C)^wish*j)}VijiA=3De#<o2^7%@=+GP@ljBGDmAA6v5F6F+Y26ABy4376TxC1WEIBos|JA4(UFAXSE>>1RT|yMpN}L@3hL1+UIuUoZZ3Y4xwcqwlrzE7S~v>Pa|T*JxK3ywU>Q(?^7w1A>Ut=GuRMbkA#9)5p&~(7UEsIrpo0&Te}>AmLd&4Ul#eQ$%_Gg(Tv5+#`JH_L$;p#3^4C&-ILqz<ByaAZnGznVQYnqwEG)*Stt5%kSoWftOD-m$lW&<wrYaXWbZAK8@zs?{R9QjRr9+hhivk<i8R-a(TW{%d555;m~>x7^iN7&$6-fnlmHfZa4f;70p7{eZ|Um^Oo6N}DIPe{Q=Ca**ZPm6gwkem#F2)oV8mOH6c1g+skbm_=d!k4uO?5}oW710o48OVSS>8C^-~)dADdA-?9cosn$Y&=YkzS9mxGmM(p?&OUd_n)ghAwE;3PxluA6wUdOOKlxLo_H>y);xj*8#tG=iexnL17)8{{i^4iMoWKa_(PvmTX1J&qjpyLN#|8qONZlI*&T7V-IpEH-BtEz-2*3$x5C1VFD?!F928`N-CgNVSQLaVk3|-vy*u64@p+{Kh&}#5_5|)`&3;<#&iLtoY+ti5GU(=}hd<k1mTG2b*>{U%)`o<_`*%nnDc`l<i~V6RkaRl-KlEd*jPj%dBaMvvbT2KDt`)j|uN>=RC$QzQ;~-VkkdF!<ef79EXOf8MzUuy>X#vp}B;Sas70Y@2R&gC5am2)hjDJ8Y4<VVb6f@KFsuoB!rpp_KUw><J^Ivyb@RqDC=uJq<?@$pO`kJ_uf*kqixSdY9j!PdKAYSqRd;_UkUM+8x=-?S~cvhCU6x4Lw^soqWlJ<@<csTV%6uW$JOHLPBW{NP}&nm3sVKV!v5mbZCrF8F&{gXMO)lH8@k*o+z6+oONH;h5xy$G>I&4Fdt9t!*LiwyDy#1?&uE;Z4%As025eAcu5PU0fV@#VFWoo{>F6SvLJ*tJpcP}WWHBKn<)EY|MpK!o_s?*tf>&9eL}XVMU=RV=Nj?GLVw=VVRCrp&mhXZWhvA)~mnUs%8<h5h@c4ek^97__ja3SOTG&R3_7-o6=X$aW&Is^;gVITh4nc_pgVBycNk80SQPwk%2F@riv;)P0%Ydh5)WRIjNYnNQmc|ii*ZZsroAkOR9;stwB|2LqXSA{s$-txcS;_}O!QAGH0JvjCM6fmwLw;@byFD!;?V2F0+??I7&T&6nF8gD&Ny@bN4y3-4|8o;nlPPd2FmB!&K-zGOhz!!Dcg(21wh)xAK080p_X?%}BbBVniV}w+dIupE_Q|&5#UBXy7gW4P21bw39tp7%*80ULGa*?<_Hjbw)upPA?jk{?+g}-po_{j=THP^0q6!yo?n`DO2^9fTSV;T9rXr)Zsg!pAoq0FH89hVwk4%Y1I8lIMPz(A*gWM+`$az+BfS~-4WOU1`{a*?uL&myLTaWVsl;*!7YBCH)L(fPpH0_&yoon&G9o7ZSy=f>Hn3T6V(=F(?*iCZ>>|GH&(<KuYRM)(lfoXhxlNylMh`N}~E(*f>Y%pl`*()JOjQsWUQt=-FS1@RjQ;t1dMF4X6-7T=@{^$Oagm9VOJ8kaBYlBei^w1@pw1>wu-T4-L68RZAcWTy!Qwlm+WjK=+A<tnW5!xvw#OodLQP{Y0_*;&I3WB6~)rb0NqzlcT#ivE18?GH>FktEWQmVAdWB4sjZZxGjolLWo4TT6ep<YUee(1;0pTCDzQ5tC%JCd4gRRC5C&bg-QPT;4}DY%ll>UA2z{J0M}r8EZ15oYau5Bbly(g#c20UwAb-le+swrvOG16pxawXJlWtzdzc_<ujUSBwfHg%Uf9lcxMoHZ(H0WWrfrhV;&Hf=T*Y)?6$d)z>JHdTS5_pqi`<Ez*1<IE2(^+_!t2!jxerAR}x1TK13xOy_HW0O2onK;R)%RRh;>5#3Qh{x%~ieTs}un1_81#S`3Zotok@OY4~k(W{U#b<F++KurV&4yKnTKFHlfvSY+khczmR+H{W3XRc&<oSa7|qx_JsDST0dxw#HM84Xgx(BG6}B84({AIPHWq{`zVOrnTVxV#d~U_JLy$tgrw^bOxOTig>AeG;H*?7qNFzoWBMr6K1gsXfJ{6G~XEg+h!^HFv`hF&NtPvWWbwE%bAe`3G_jKS+9V;EskM`%g!vd(_Nx1SBPV0@_x*t-O*<yU8Qb?7R?De*KD^Rcbl~bX`qJhhDQqpK+VcWxR0>n8uko3+{RvFKbZF2+3Bs<A4i)$FT~-YPaove}Ll}h0z>axhhfFh!wvkWa-PsC*73V)Zilwd1Fqa;h?w_pR~LHCiMp%Hi{w+;Bxaw7SM2T<Ec#qr`3u|@=SW$R8C_R$_TF`B*r?ghh>Rv7l%CREsZISu1lTZ-^gk5K>4Y9&~Rl$1>91*i2&5t5kDp%IjcJ*6JuYps1B53kAYL1BW>v+lx5hx)jdR`HQGgS+yi^c_099+7>^IYKTtDdR0;5?vEsX1%N=*O;mtDV<Ll8xYyNP~jbxts=Yr)ZRO%>4&K;kI^y?&@-x9T_nT_zLNC)LI-q6srEbqeaZWoCyAOs!1B9ByLOxe9U%hIGQvdUcf2+GCC>TiobwSxcj&cIjRhwlWM;nJaoF$Pj<{e%7$iMW?8xz7Xx_=iqQO+!iKR$g9ZutzX2lg~j!k)Ec3GE5dY1GXlW<?j1nwh|*+#J2$$(7+?>T>CA;q(o_lY}2w|M!;64`aVNjr4kjY1PsV}-KD+-Zjw@(kxF=G5CEc<hfCY<WAvl*0e?&Z<*y>-@y|BTz#s}uYGByI0>gav4)dO>U|Wskmr1ZmuYZ{Nd?n?QjVL7LY`k@CHViKoC0opP2>(4GACOSA%Cgvpo)fjZ{k&CBFRg1OWgVH-fk3+2v+pBUcH0t^Rf_SN>i;WQIw6*JD^Y9Nc>x9*e;~SlgW_gW(Tc1(;Jp!m`@s-0D{$cC=<cf>1FSGFI;2Me#|kq%c`t1hSvcT03SI;COk^@hzLjC<&3M;H{~wUpQ2VscEf655#p{Z~EMu3@8bHkO6Pq$8?uAcmvsI5e@ZS1U8?|p+Gv`PcPH(CXge*s&F-V#PRlTe-@AX$_Bk$d+;C>D<smmBXoYD;?HSRqsjhU?56`y(B?AYvCNS~+&ii@C&+w9+}c~Kgs@(aDY1-{`_a!4@#ZXd?L=!e<zfnFg{YptWEOwd&OKJ;U<8JIsed}rH82`GZ9Eyq+Bq3nRW7-9<|ey?qGO>Pv(=w0F-#EZ4yew5;Tcc!EO;Kz~}_!?8GEWwv%JoloQaK8QXjaDF}ju{Gsz&vO_1YnIz>C-GSB)iRyAa<H!?MfR6_!Bp0&8vJVVi3kqj3*gQq`<Iz(Rw2?mGp*@Q6Qfz9R`z_H%AJyV~Pr^$s#h9EavYDpR6|v2Vl1TM~ryQ2XC@M5UDAdV>OYD6_q!tD_n+=%{Ec75MfM8fO=E-oy21%HBu@*SCxvy<+d^<sJY+5u;B={9OuJvzQQ2$qN;LQlxt$O*Qc{girIm>{fH0-61UVN_-CMFHfN8(U5WIrho2}jXOx(ih2*CAKZArjhhfhMmL_%a3uo}tG0Qc>cPV4hGf<L@kTV@IoJR1<F(&0@7CnK9x`*$~SZ{L9c*_2SW+A4`b?<O+V7e3pYUR_CSOE-#=b2-O*F5V*VxYGJ_7CE`NR9EHti_bxI)?8Q6HRfFYnS~u+E6jh|BU2GL*}F`jzAK}-O`9IsNxZUTrHQ?X!AI0v;PmLo9knI2X-?R`&4@&t4lzpv7{I1k~ka#TnAZsK81)wWzWmzgaY|m?n$KWNwN%;;*t;;-c;q)1)oejLIWZ>vrUWk*S}9tZ(b&h&9?X$pu0mYn#m3rRkMXl-*)NkbFBo8TPFSOFxX}@2g^43%f}IvEHN~3#P|9Yfr(})*b>pgFPSmw;oIsPMXZYOHKGR%9)G4!p*p0?FGwv9X20svx>Ta0)b<Vv+GZ3+E|o^msVq~DNmwNGJ7oBi{7LU=3kK;%url<L0m@L|4mcohoC81_pfK*#@IXRV%r90yvD?MJe|Lg;{4wV75ub)6hEImA-sF}t$rSm$*?&7rRRW~CF#+NL-~iqLZ*AU&Bbf=}{ZY2lXPCG0|2jqA#UP5gO(ltaY}#lkaNw?|tTZVM*c1kDnyquoPobhs%7~QmD43;zenKY}u4K|rc4fbQ$kMR%gkd=icd^pOqZ;yrl&Q<F=d$i8O)V?KZ2q#EB>nybLsJZ^P&7s`z5K=sw%Brq2cs$-9!&tp@jDI;BRRJkjb^hpSechDm(1g{SDmKJ?!N~oY9QDvKR6xF_pPLCtzs1ojW6vr?Lw14t8Gj?kH_Na@b|cXV=Hj*Gs^Dw;y&jmV>{rlq)B6E^d4AJ>}h+6UlSHGy02HwGj4B^#CTv6Dtm3-^JV^8_LNhdFUz^6cWcy4o5&DGjSq6im7A|ALT5uF(X0#Yta3E&L|#js2=WBSC|G35+iAjJ_IjC&YE(7)p{Y=R{E@EwysIZg`AJP%j7C3YZ^<T-yABVf+Q*aVmIQBct3Q;1Az?!bS!>DuW1{MKO6#-FUXqrCmYHPqJ&r8dfr-VipZ=rWFxcMXQEjsnZZ)(j`rX|H70|0l>}ypQW9D*^P>^y#uIAU>E&wzdx1Eb!-N)5?Z+gt-DUC$~{VV0COq(a8h$WSY$|Lo$up&l`uwG-zMLOM7L#WT{ytY{aBb2i%$vOef<YZ(%WxG4%#vnb|9gON=nTSf7;Vr#0I#WjB3RoViR5Z{q(gf0eoqP8mi+Su8D8L}fN!uz)(O{*DG`;F&cRic5+qNLMZEwrldnQW=y|<raD6umSx?FwS*PD}ql&nHH`MY3yL@D@!0`iqma-C|q>ZYXXSU}_@d-H5kYuY?FHmXT=1WG%d(fWF#CX5zk@y?JtKGjZ5AIUsr1fp`n_#X?%iy8!Q-!fQl?kmc<+yOyjthnQHbECewShpHoVnKvo?GiEqHSKiwj*unh(3_e~X&va%Z!I-kd%?Zu(dQN#@ZNkrXT(9WDrbnpshhNASD2@s665(L9e{@Q=8b-_cSoHpeYbZLw^!>3d9E!6w5;yE>Qq@2>J-aJ00|>HmnliIrtRuM2|Gab6!Ugu<K*or<ejfO6t}L;f(BU9E340kHPY?0lw8GxeyaButlBxzM*|ch#6m!Ha2Di4h5g9MIS{IF-#ql?GDv3V9$$2yM7r*TeOZou5!d0d;9GLcR(>%uS5D~tVv+c$^tqdFHUM)#05CL6B9I5f0f{&af*@1<G~ox*$`6FgqIPgt2<RxDfyh8(2m>Gj1A@UO1U(}lF1Q5W*|bRTO@b|F%*zH)NdmX?2AocxWqQm@3=gilf`)CZy;vxrn20TaDrVBHBr5;^<!Gr-=sa5!KiCBvKl@|r{-Ue8=#d^pb*o_6;q5*kHy==(7iKRQ2YoJiWHL6Ty+DGUMXH-SY@deQe_T?T8V*x2xDheaoW_RQl5p-7TJ5wPtcKpxxRptHxLaJD_kYl6^Xb2d1ag3bnX@@C4d=?kb_|tem6L#{TJ|o-Ush+f&#JRrzp651e8dOEetc!pKUy)M?f_;f`I{K}>H7L*G^?(>NZO@q;WPx_mTF3Nv2_0R5NR-(=n!u*?}SyAzc^5+!0~rD35+7$tH-m<HGPQ;2*V*(7LW-NXd+83UeA;Qyq-IXbQv^TX!B-Hd!qXFy=b*jCS+y?M48<Qof{iUd2<gVQhlL1ljT+rlrz3uk$erh%t=JI0wJx^h)sbkm5ufs4jThmYCL(9QZ&a(bLicI7%Ev~MMicz>LM`lmwanUdccJ56-MhcpCoO71KV{Qozrhb$qd0R=iIB=^_HD~AYRZ`4ycgr6JVQku{XM8_l1Z&=Z>N3R5OyKY%s5`Fd4>vIfQsWFtqVR9(dEyixuU#P_K|Q=Mj7G--Kdm$~t`Fh%cGU`x-|Vztf|Qd79;Ze&EFH_y7K$^4Q6_EGf@0*fm~aTRASRQygaZdnI;OtuMmfL_nz?B2D0j_ZrR+Uk0ny2E^+*eT04nj?9i#u?Mr=FwbU1cvEdUJK<Y`k#weL6i86sa^-XRK#@Ad`=?IL+T&F<(0Ct7WQ)I!!iFe(ar&x%5bNpIv5O}nZWe<NV<#K>1k&iy@<JhEto&2~hy9q@iwK5!xB$0SY$jtWzLOOj<=at)+@B;PrYOU^*|HEp=AbPqngl-HSe1SZ(R_LtA<^hMIA7|ETk5;-X8t$~p_2sl&;WA%N@9~^Z~zIZM*@sK|GAHNkE3;1l;BgUb#}fu6OWo}bJIgyl(Z}sOIIrg2_QzPWX5eVv!3HE`1(m|)gu-Qk2}09*R*V-!2+Q^op9m5J2PKAhW2!1<;u<l|7p+grSQ)#%4Ovnu=Nqdqlku4g$`w5_IrWL6F48@R#W~=NCe3Fw1x_cwXZ0dsC*JjgA?0jIji_a09y>*u$sGBGe3e*9Fhk^WKkRk4?e@*6oqu}RCG!dAFc)AOSJSqEzV%xv%s0D^%3a`^?-kvmvyf_Af#G7db~Y+@z{@sbY8=h2IJbLD!@2r--x+<A4WXEw**pxN6&2ey>Jc=zmED_l=2y>kZ0S2+UZJ(PPzt6N)0bf_1ot)VFUpv7kYZ^FY>_C#y+Nb_%l1^4a`$0qeBCq>36+-)zr}p#oLYnnpL=!7ryDJ9-yt7Bb#ouJw9Gp6tUFPch@-io9qs7nUN-52_^DTgfR-0<f@l^+vN`x;+984o#c;<tvm0JH$e^$|Ej1Syi$olc#&~bqOaZ;zoywD-!29lC?zi1G%|wl`kIlVc4=MDC(qKy=r7Qsl}}jS*qx^O^s0}-2ww4TGqy-Bc~O)f!z43+PZ7iTI{e!Ms)<;a*Xc>XlBhhU^PzU{P?<Y*hzl`MNu}tCe@m?t0vM|48=qi(f5M|~zmY4Oir4w8-iyu5pzzj=4K0!1JN_^y04Dl=P(6yfC4rBjGNdgDQf73EiXT@+3A_?tJD*?SmgZWMey`q<Gt-?Sm$_5<Xv8*!$Jj>>O`RB|tKtqmhzD4-rD(%O3E^?x`}bXZ_koFkSdY}xg%aVSR-#GAassLMYZ#w_p$(DUWbb5*0M-&`5w}P{E+ky?mtLR$rME#5;G{adeLUym5IB|3*hC%-9%346Ie6N6sWU`>6Z1%etrkq<xSG4YV7~kf<SQ_^051Mr69m#QWyS#J$d%Iq@}=Pz530O_+*p#OQ{1=BNRRnmKnSIrJph&C5h$^T2b>|bY&D1SO6|YMp01;_@C%|^;PXUDhNObQ1jyG5OmiuHHEmZhI3`R+%!K&}xZT9LOGZ3PE6Q^F2dhF{xyZ-$WWuVjD)WNFIhoA`4bq)X8udcRYp4r4tQv7N&g?<`Mz&im&e$yB>+49%@oM^@+ksUJ5Ec|aSdccu)FtvbWrJ$W=_L56==Un8d`={&T=XswgYK-rSe_+W>It0HLX5;E18u_}_@S)JdCMXrrxBqXXh2#${fRYFnPl(W5I|IF0n@2vP%ChoQ~FuY&DtPomlbIm+xVa$5Fq<Bx*erJM3?T9q@U0+;c`xFuhr_OAr*RN1~4{S0^^lrP)hna6Bv&)G|m+E2n);1!pfNrKIDV!I~R-{*0gYE=$C=@RL*0J$uCe2jr2a{Y~Wr=p}JP1zXVT49>#x`)s-XX5c>|d0Sh}2qyAo>IQG9P-6>A9S!|{aV+{Lr9x$j=4b<frYzW`^zJ(8<+^_P}6)dTkceO>HbQ{3BtP+e(^6!wPn%tul%#aZwil$0a+62dT^Zh;8-7Smob#j*9L`_$w5~#r5M))Hr5bLyHzMQ@%kS-FQOE(s0+&P4Zviff~_;pJHkWuw6nCZW@#F7UcCOAEeaLmJD5iNfyB7zjR5cu~30IT8TdL=6ay8S$bXx3V}0OUr&xEn9lv1|7fDC*#Yh8HND``;Bt>Lv^i2r=g%x$Xl(=w0<5=Ti;BOSOPX@`6vV52B#ny1_wZ{5q_}YrSb*)HDQNH?r@o#%ocnW6u%G{AXwie}|DldxrCw11iUnVV=8jn(b7h!%UzS7x<zv*AUDfIx5Nqm0_=-mowuMPhs>+&v)44p7S99l%L2!N_dp78cyg9!=cFMIp}x=zZ8IU%jT@4t=liBtvRDM=d6aiB}HUq!V5#(Kq(+9vw|Ugflk5`QI`2yv9{mT;zXcEz2m4f!2`jmBUxDRcnVqDV%G^XN&H)K_68nY3=Z6U7em2^ZSe5M^L~}_e*+Y?;)$P8LE+&Z0}F-f$5992X@2FIu?y|Q?}*QiYg_@}%g`x79`cMI|BE;3w*xe7Kcs60UEGZ+4~9%ILm`;Bo+%M|T@P00*`KxD2`OMCC^pJHisr|9=B{xiLShge)NUO!(jR@i21rGl<c)CP@0C*G2q_4ABpiO}$ts{CYLFDfq=mM{5d+6pK-3LkV5Tw%TuL6quhuRHZqr}8THA3i7NIC*g&d3xJlh+a^5)fuX-qfnm|+-oE0#gRLXlFPK5XGNv)qs_`G7?ua{GUt@C5BlCs)Bf5~f(?+<&-k`V#z~+-S>53$_cQC}`d?>3LS*pfc7Gn*Biv1g|H7;Y37SNCFF1lqX+j)1*WnTlLLPUPSl9*?zJ{FdGm<G2@$Pe}It#eV$%2!)x7@AtA|T(G$BaxP5RLm823VPpB(_wH&A>tFMJ2)A4&V29z2QKoP7@-)#OAbC~BC2;{<>!ip(7LfdT&lIuPAbl?kIe%2wc2pcvisz8Ov%5jsR-TC{pgkt_UtPljRL*`{gk^x%_$n)&FhhDhl@n`RB6}k4npuk(8QTlZQmDq9GP93p0RFMI+%}b521mJcW3m3?!3sW@<VxGM_$%z_9ZIgmFO{Waa4s_l{nIvdM(f11BEh)W(bNw@g-yFsuMb?}Lt-W@T6RXgU_sh5%mGs{uW_@M(eJu1WH34X_u4W_pzI2&iSiPqoVV^Ol%KeBSiWp01eu9JB5`Ci#A|H73wHs08zpQnh-T5J89aRcYnGW<Pdu`M};H)hNvY!B40C^fWL6SE}e6<T<Nb?F6LL;BNIMcFMWHJm?SwCy40$$(dph*+}eECW$_|P$E4`~lmfCV!@!XsxZgUZ6W=JfEm&<*;M)9l?77>JCXQ-Q&QlLswFdOV}<cY#URNN^6LZOA}M1Z!jHMQ=a0zeK=0<`5Yqc?3KH4Kjg2cfhNGd^;4VFc7HWI~sD;KTDT^-eCPbg(|adzN|x!zXwb+`Qx<D^A=CxH8>$>1!caB+U{1WwF`uLDpxPId0|t!1CO9y#BATf2jdg*(m+fjW3!XcS_wjEIA{eT5$E{?-^qEQ51>ppAK}KqO3O=*Q$6Ir98nDo)DECXn5vGC;n9InR)s@WzuTSR454YHiOTNJTkPr)q8DG;S#zO~dQn?taq(f16uqqjCEmue7S9O;3JhPq=Z{Ge339B}aU77LKtbk$2AGQz3g3aPDJFt`5^~%<CITiiN4HVt!~J@r8*<4WR}_Wf0E=n>a9H&0s{79=1b0_KqZJMYdYaJ^<0tsRSKCfmvCKwkbj&-K35(BQZjm#=H|y-UfFux;qVekmx<0hjHValARw|OI0+usfdx3y3qmTI9NZ>sqpTBOE-}>!O+;(XRoH*_<t~C?c<*!A9(~V;#1Nc0V#dMH2%jTH-$0B-xvF~BgUX2oy1jMYRFUBAzLJ0B&#PVNATA0j8J!;jQwxSep&qfBYP71&#`b>Jk)3D%0XwcIng}&<(7bI{|CkcdB{hLz$_;A@uSvNeE*#lgRo;te~Q6@9-bDp=G=~4vfD0bS43n@3&iZZ#%?rIOKtw`fF*;eG1@WCFigC!37;cP{|L%#j>i)J0VQ0>wSVdf0Rf?ehe+34HwpzGj523MZ1tl_Gef^q?Hv3*^X5dqkC^_=ecPL?WWxcpVG3uz-5Paxxj8`#|Y>zd&GJq{N1P0$4StxyhNf~E$kloiSBr3g)TTt-nI(*hek&dg77j<o{+F|Aa>jmJe|()EMHLiG29qx5aM%l&HZ=(4bACUptSkCK!6(jXZaSHUvXR!(Kx+wgw_7hoI=jjh57;%@6G5GASNM!}}q^lBLH#8L<2)L%}hqq@NxM5y|2UhD6Ohn%2%SO_WWcED6FkBL|EWR)6&h}pKT4R4mb^1P@mY8^nunBJJ3F6GoSd#=lakZd{Gpy(B8WZ@Y{RzvfMM?A$z_0XazMDfBrN1vN`LN64}pc!CSP!|!+Ow}}{BT2+YfkFcl{jMIPygDxNzU%E=Z*svbh(H0#kW;V`nAM-dtRs(R+d2(nOR=GeNi+gVy0>{{!KhhOrF%r*mxT*Z8h6N4z4C@#TL_{lYOv1tB{hG#`AvwJI)O<ItePFsWdSys%oyP2N5y`VFDLtAn|MDR?3yi}Q#p&462%f~Br<Ghw{?;xnlS4zPD@2M$h}P8{1k)bu+k=pxLpS}ofD*Lr{l^3GBe~_X+;a<%$`I*78vC2uKwLEeZyWS#l@AKFiVxWQMFq)#jtQrF=LLyHn@w&PiyUOVX+l(@!t9tXwj6pco`sSrZ}3$HipUy;Mp!1BtNl277`S+r882`u}0~U`fI_-*G|Y?*sqx?PI4z-5X?8PnxasKDilZ!6cyhK?(@sC;<h1B3A&aK+YPnEIMJmzf&5?@B9G#xQ(mLky=35-!xz`BGrL*uY$4NMBd!<>C<?A)2d<VeZ2+z#g9w^g)&kxj9}Cs5!dj_!r3>X=%)U9UzL3X57E7-^v-gu+CIWT!va5CtVlQE7k(L~d;PeI7XM}d<n89f+NYVUyZWsrn;qR)AS>iAI-Gx(+|Jk#)XhN+GGm;8EFe7#$Iu#oHG1$8T1wV44JUl`D^>sA?>0O-|GrV*blW<cLwrmd%RHuumj~c~GKs6jhyTFRT6J{-_&k0=V1gNlIsaHCitku%IKb$-LZy_!etv$e%nhR4#%tl0%e+ZzbpVhq(X%tbD%h(#xSn&Dr03P#s@H>D|Fg=pjpd-T-kg}r!L6n|CKj+i{1dgxjh+Cr@0Ez)amH+W%zPF#PJDq$|+b?+Mh-)NlaM%dWSn{rc!?_CbG=R1lE5fUAv{lxyg#Nq22+rcy!(B$sH<2$Ui*H6}wHq=ZFNFPxLt+;6mR$g{?iXHwOO~flv}Y=*)NT-skw=7T7efS3kTs``@+|ZiP5tSnRX>x6ekp%1io!Aaz`(-O23xQAzgGwa)6hg0WjcOLnG2l9JI}^w$b@4m&YAu|MM23foaLtJ;6<!iYz2*Q^Z$$=Q{xh@mD@Z;Ybucf!cN*nqfDA^NO^LSCO*lzBFAo<JBZ72b*N7Q(pMl$vGcG249hh;K2L(0!?sTb1udaqgTum)a9@Ei^*pT#w>usZL1>e~08kijNsr{w{~@yM8<-Qb&qtpE!Fy9gk;2>^Leu5MPk@rgOLTJ2jASs^E_i>Xp#>6U6S+kOUW+D!LY1+PzR|YO_|<I`%-lPT!2)T%p9|7-EIUMqL^yEJbZ{jMY&6d2BZ9m+_oLpf>lx>blMY0b8^bH~yL455Hi8p>WL0Ydc1N*~v`<0fI(QbOH8QRs1IEj(q*rxQ{UHKUx$l4TCRORH7Cx#ly#<3#YviS~A->H1345`})siC`qIpLL8r#t=-%SPcwz@K?Z{pn_J%&G^%@3ghim`LWQN|Fb4;}HF$f0=Gh(>O3-{+_OzP%4yz*Jif!zk~s3VLN<VeR1<m9uj>eQTKbN?}A*ew)zAjMk8Oa3cAQ+7k1wW_#|K_<n=Hk1k)L9BiH8WvJ|$-~?d>EGEqnf8OAbaI`JkTGuaK;D^vcZ5^6<J+V{taXSrk5SMKKlP3(!(_$x%N-0+e7vdi=v^qZ9gpVI6T0fDl9Gzo3#q6=9{p!deAe7*@=Y`=jT3THIs@b<uaLsF({(4rLbJD^y^`Yu4Kf7CiOcjjwVHbH4T3|d7v>ukG3gMykn`lk;@tYNs7rFCRM!<DhOkR{Vq8BjBLhML9RVH7lB4-dSXr_kf1{ME=Ybgy;KObBRN0HF-Tkn?)>E!|dD}l>qDR{>MXJq_XPW|?cH;_VlZC4V41jeDw4Dz~mAXC9Zn-B6(+ty>tpzh3rWpMT2Baw_(Eu7!0Ul>9l6G|atH`bw1mr*@;P(-r&?D>&P-w>@EEP&;g^M8)=ODREl{$SIrP0-Pn-S&N|2g3lxu(RMpa)?YD2mc4+QLhFO|HOh}V*@`>mjw>r5yi%3z5|&wx=cY9K1FJgnu$6uBin1?Qr|IoPH6L)Rk_2>sQ~4f+{cK6ug(_3OkSnW-p~rir_v@Sn_dI^@5|RB@q!bl(0J^zv`~5SD{Cu4N-b0<9HMqLi>2c?FWn9Q2gMdI_@BrXPlBm+we}iSnM-xRB3&o(E;KB8;f`k&F1-S-?Im~FOA897;O(?ff?x(f?B6xrsPgSf4|i+}C5Y1Y7&*{cUx_4f90Rh<l`^&(V?K82j(*r{z9&H`^w5N&3J2#A29jA=?1kuc_$|H&-C<3FIBshJDkj8U4Cy5R{a5%VU{(~g>~2B`ol<OO;IzY~3z^GDZM}^Tec5Tj22V0);2vFQC_1ojh3`h?OIl#h2Mje>`@4hglRy=}srGOkLGF;Sv)`T6yA1$WUJXi!c=ZCv=NL&vvq#BHwQDcA>vkq>_mQXCAMXw6sbIwQ#LepX*e5$Jto{?g8jU#Peh9unGMF)^)Eb66+{$>kThxvinvntak|kIoa>D?T@RGC<!`6R1Y+FI-IaDx3q{4E|ixju@>0}1FnU2DA@V1X&4XqDVsN(++I-b+;@T~UAVRy4Oc+jBE<EEh`59YD}d0Mmr<6)VFyef^f+bRYI9&uniWJLK@@OfI?@cOKfnY;$$=TQhMS=@MwMiB`W3NX=!=Rde)_M#{Q=r|x0^*OKRY0Y7$H=f5+DgqO?bsq`F)w{7rK@ueP7*R{9jddXPSc3xjGsQxt_IAFef6Uzl1VTe0-)?=qabUTBIowVB^|+hpk-I4^V<3Tay*;ge><&{l*`01^H14+hls<wj4DFpx$?SocH<lcrJe3ooHCyl01ptk(M(qT{Y}n$3mVsz%;=|J^5*5E6S5j9LK6JCi1Zq?X!_i-WD#F0KrL6(Bll&O+7W*HQJJakb=7m*Z_0p84mciP?4~N%jlRv}S^gDSs49i#Sjw^1<Dr{r(nxa0Urq<>G9v56S?5HWFp6c=JSdt-gSKFJ8eIEbj-50N|7-dJe+lM38xZK%)@c*2LG-?M6e5ND#ee7zQo6yCEvpdCBO52*7bEGiQm(m`B4%U2*b=_1N2umbqWuq?!+}cpUu*z=2L%T4r#L(~US?R===I)*6S7NPZa$Rwm{dpoBmatdsW0k?5C5PO41)}0E0^gIIJLt|!Lc5T{9YUY@PSXg4v}vF&d3nd&+XM%Ei8trDd*A41+S%H|;&$E1h!n;J=*d?@a3m8sJz<CwczOsh0G)gR-D~+$8x-cIssC*+Qn-(R-*hJ!3P!YJJ`X~YTXci9jT@YKyVERj=*ZY5tL;Bquj`}si?sl^D(%RXNTvtDf@En7x~b;!dm<5Rx-sYd>PkR8uven=CcMJ{WH(jizTHj0P;QDnrENNkClK%GUJ5|xa1!MI+2c%PA_JUZz)t54u!@hfs=J7R>|zvl9vX!U`YbV!dglMeN>*r-qA+hyAXjuLag<BCpJv=hQdQxMn<l21jREv<olr<{Z!ta1;Y76M_b<+gzN&_1KTq-=s%j7&aZqd!b?sV~K_nF@UNT6Ew}O~%1HooWhE7=hkqHq)95+|8+zUO~;PvGJSD;eIE2L6D7Za&e)hg4jL?R(hnZ#IxCkzc((byyx0c|=37I~DmOc#y>T-e(~<BgZj(<BYrJ#WHP;pD#ou(HcMHlXbwUh!A)O3xFBe6Hd>1^01ZvwTv?vRpKU3@4vV1hG!ft;y5(kqQ)K`lvbLB0G{Qq_I#ukHw%l$6;Vq`rNE?Lh^kTGGW0;7(ISHnG>I}1sE`DDA)St3(^(YKciDEG3Az&!EHTurVy(D?1J1&{X%eEaMD`+P0%3g;7g@+PG~CeHQ+WOp8Z`NaZE4+DIuc{yTk(*hDVeikGjH&B$vi55HI1YLGexr_phyh3Yr2n9$RGB4}FE+I~9SicJ9K@?%aTbwIVUGJ$CA2iK^`9>N$PfaW>*FXNXI_brMZT=?8`;HgE!p%^R#E&wzh1d=Qo|2OLl%gI5}%q@M~OjB;UW2>+0nCN9d2Y#h?6L67MM^EBcOrij!rM;HchxT62=qCp3mSq>3r{nvcF7l8vp2!!nM(-CBVM|O61%d%KJg2vb@LhVe48j`MWfI{npHei8>TdRK1ic?}!aB@lY4t?^bIKE|mVCSRYpfnsA{W$BHWwW?0L|b<9usG%JThT%`S^$=>$0ZiuvKz3qlJ^~;KOQuQ+V@r)RFDDsZ^O3<NnOuS)<{jDaxm5PCrbhpS4gNJ9}R8DvQQSC|3cS+GO_38MxCXX33sVUGM#!J=!qo#?=RB^z>42Zky^1^8<uofskI!j+f_g*7Z50g@P0He??Du*hKjt1vS~oa6j(e+%TD?!yyAXJ)2dFl=7~oR0`>-Jk*qdw;BsC^=+LodfG%YM1_v!6RmQg!eta<4D-FOnL-CAXnW-qlNn`<oG0iV;ImY-kboys}v9^;ltJ5?z>Kz~kzB3QQXJ?)sirF(yPv_h)gWEiN8X4v!WyQWq7jO%+cx{7}*b+Nm4qI6=fxxo!CkUQS2pECnFiFm$@3Ztx$)`<1>CfG7H*HH@m|2!-;Hd^+wQ`zbUem{)m$k$7{b;+{1{dZwe!Yy@GtN2*`FeS1W5S^Xs^yX9n8uFwS_y_9Z~@ov2h*=$eK#pQb?;;0nQy0z);pY|K#&1-AC|Qd$G~g`Ac5@i-|CpT^9(eGmcg7KgTYkt_q{oM(Psv{YaBsT(t$!iu&iaMtso{&!m2a;;13`Fx#o>*2yM&H9W7BMyN^Rz%awQzu#^_@{0yU;$B#9kf+SN7$3gVQT0cK~YYIjDv{++cC<Rf<7gFy%=kTaKDAWF}n&j)#C$8<s`iCEE|MR!%WTOPu73#Pq8ncp;=xfhP#j^96!tsKU+?A9@@4^^1wFAf#K(##tB&hpTA2T51b5s9i5h1qRchQ2Y^JNg*QO-vT7AdO&7JZ}$qF6|M&Bbnrx_+e!r!9qtE5U{0S#i=;z0OduF=+zg)jLx3<h?LZ!c=DH`BJsMGE%k_fKQUTxUjzk*<}mlC0)ia14z+4?lsV0#sQiC%$y~@4$i)W_5DPZMd_3sH)6K%#(}GGt8L3vrp3*}k?D(WWLZ!+mlA(zD|2|8fqhjtZrgtS84gtSrhU=)vS_(`>1)_sVw41<2|)a722+Dk_SPX}IAC+1!}U(EtdRfkPReT{R}S_o4Ec$z<@`h^<WZ&^%YU#(aai;?F{!%LJu|8JOu-5+zLPoyn-5?{ZEgfTkTfEsTkfHs=RR9nndE|Vncjn}6YEotY2CO-%Lkrz1h0Y)M*3ud(3y0eHrvQP%Cjc;mS2)(>VmTT6M}&Cd;|;m**6AYF)W2}!qjrQiytja3RpPd2kRbK!4@(eGD;UaKFo2P)}9#GmtyM3<)E)BDF+Szs)<TqxJ6|%y4zz^;cthH{RdK(W?KKdtgewUcnGFxIlz}XljlUrWIH>kV){K5Rl5bH-}+@~E|a~-__hnfWS(V{o}`R6BmRB?QE*-Hf@=}$PP|4|6BnL4n*})ZP{gGQKJVw@KHmZ)L;c*4<HB}4({FfnsM!9-qf+_>mH_@9UZqZEc6sN@82vm;WTNZyRpEanAP-bqqptMCN~&Wmz{0AI1vs%Xd%XEcsiW|7+!zA5&A3qr=V$uWArx7V?e3aY)cExGRys3;O#6-bJx7GViI}S0${Z%R8h>wl+7a>GsfSw`$T_7&_jZW6qly;K2RdJ64x;>S8o>krm`~UcZWaMt%PYBFMyzSJ?F1|G{!0Rv6v<W#5o1Zx$5#PMQq7_@&Pw3Fv>I0D(^}GH_J=L7f|#Hxu#oI-Q8Vt3w(W|&IIY@NuA+ZE6f%1|7PJw<IO=mBC8V7=siW>sP2Rl*%v@dOm|gFZOpKC&hCWN)ZcmL0xI-j?m_N{y34TeH__rZVox1}@a^^m6ZV$lsXJGq7E=%CvI(Cgp&<`ioR^sddcJPbf^@~Pn3Q%yKViAib)znjBq;OJ}6vSO^N=@jpl03!O-e(@gCVycF9dD2AlM}TgifYc-X6t9(i(iLQrG{c*r?phPj;+<Ia>j-Xg)9F=$>$ryOP*^z%9__KL7L#y5w*Pry^+?#SoML1o!bCYUD+}iTs1%OoILKYw{j<d@JWml3i0x%d9Z)Tk!>zZ{jZ5@BBBKQ{%>ikv^iZc^vjJk?TiF~NLe5SCe&$@Q2&6?^j>9p`LxxJ3XI=p3iFROOn9bv6_T@WT4hOSu8i?s^{7_GRbu{iq{1uH*EikXpsHIpOc=@IPNM8b0ABXj<$Tv_l%3!PRk<n-K6omYleK0uXy=ObIql<_V3m4d=;E})VJR_W=i1|XR{RceCNVJn8*>uuA;4Mo7POqzU~nQr<OwdBZB{#|S<v)NEK~x57VZ6jOdmL&%%6#oFy|$=&6Ye;&lm|c6%CxG4g5y+OTkfnSv!VDSZw*B&zL2B{qtFs8N6(T|6p*JOK{wUL03*sRA>TxyaTJSiC6UuP>9<KZEl8f-=9+aRS6SNB<}rgBlM@SMp*QzV_&4?+FfqQDU0bU6_v%}PzJdbNmqA(=BRf>xc5-Y{GJP#NXTDlOv`&{i*vS&bD)8j=1y9|&%RFmVE4($rk-9LP9*)I1zgzUi-g8%T@7lK^g#Ab1N6Zy8Za61@(ehZ<}@OhngSyQNCBlea$gmFwA4wJ{)|a$UvSYhRX=Pu2By4Em*FV5cOarSOb%wKkF7#95jn^YL-5|i0-cAX!|6$9v<?1+7OjMu`>oOVyD}3dGzduBv8?!9NZIgz@JEwZl^(0RAg%OPLr-2&v~~~60@i_yp6ayy#4SjXpN(O~|D<AetGwr~-X6jbkxD)xEp1xUZ?K6_<nxic3u;#TWIzyM7E0CFsU0Vwa<^~_(%P+wxEw6kR!#>YQHI)dr>Ev?%axw(asHnS;jy(vhtoDENvg{=&zEF20lP>Ip8Eh1Go(TJa#a|OqP$FbYB_%_r$U_)lw;!j()kk?IkJ2ZUeXpB7bsu6lmECMy`DyOMW0>SEP-v+qg+#FD9Y$Lu%-D;&f==~2SU=c3z*N)DPIp37ky}7#1Jonm0p&6^+=^wed6w1Sv>(jJ*%uFR1z5(8}(OJ;A19@xRb)C!-lSW6X0HDp6M<^Ac5Z{wAoevYpCb89h?GkZP@a(5#=2>WF8-n=2I~H1AzVwjXesB%>A-i(Fj@45}d<#BI6Obtj1zWm5Eu@e!sgIL^P5S!EE){!I-1uY9{vY_%J98K1*Zcs~%ul2}7|D;4K(tgZZNs&M>%G#j5(~*1%(Px?V}ATf+cw^P-9gSt1-2l*GK>D8}0SyJ(O-ToyRN7QQ?U2ccMU4iOlCnB4PuY$UE&xav-D^x8C##uCD%dIF=>$&KnDg7<#=_)=DnGZ&A1+FEy?tpbI^6)8BDrcJ;kL`OgjFuL>FVGrB@JEFS_U*Wano{wp)I64*>pTnZx{VJX175nrmMd6S{bG&$1eNW>7<7_c=O!P$&iZ0?X)oGp$ma$t#zJ05^zIINz2g`C0+Y(0z(bbJ7d5jJXLG80Wksg%<IffYF5UD)V_xMBo;>&NrfEeAutTySR=~A#$geIP|5%`Ye%MZOr4__LqK!MZ5U^t-IL+HICgzDVuaUw_nQ6u4`MPJNf(OaMjTeu=~#THyrbhAHgJJOjx+ivF~i5lD7ciBi)Wbq?V!|4G`HC2pB_d!<1)s-+G&L2ZD20Gd%)kzeap<QgM*Y;Y0q<aye%U3jfT_Bm1tHyM&gmS9eHQxQ<zlOfQ44D#`pf-2iY;hIVW43^m7_LB|Vi23*8Wo1Ft(c%$s|3urp;*i*dZEXUs4=hOkacE|u+NACG`1j^$LJ)hJyCoJ_J91EP^lQMUGdf*wuOdsPA7QPa~{I$Q3i`)li@Gs%1K@yLk^T=q<VUwlNHP+LK|ix1%kuQ1I88z8E-8;uy+Fj3EVmpx1~PFM?J*L)Q-F#Uq<@39`ai-ssSpx!w_HY{DT2xV!T$6JZ|ye&hRbChX~CtU^39zuI@tap=eU`3?U#HB;eJHP5A{ovUak9`tIDK0~vyo)B@&f5|NASG|lqlzb!T5!$#|}v{erB>}2q9-w3B7a|9}(0KxumykHH)($jvVC_HDh3}dGmz~d=O5mVDwDO1bSgv21D6$RFie#|`%y@~M9{fr6Xm^)Aa$$|mG>gSZi-{reVLvRzB;^~W!>Kck1`t(p0`vq{+dx8}il_-=MA6r64PhVTgf>v3kh~VEee=P4XK6JHXSXR!YFkCW#_Vy2lZ-;EE+x#fjs(nI4oIMU)FjAF7v>k5+MnGp@bjm^kkN7L9%DD}A6Ar9NrK+cSWI}e{bR@|wD(egv<s@^K(V-M&6-QBYg(VCZM?v5{s?w)uU@wdi1aN$S#_E;u_xz?-;ert!-53z9(`lp7gcBxA>aKM(kT+b{u<4Z})K7u+USNZo>yKb{$Xb^4$`92k)xAX-^&-2xc^XBz#OvR!CtBRJ|M{bplD>hL5p=3$vhQQ|vduXH^%FU}Eo*8e-9Tz&QW3vrZZQ0NlQigJn)~0q>U>TLH1#SwWt-7`J>Hy&H>YEQaf0y91v%vsX;Y3!sa#4<NEA~z+CTa>?||QwSpylEsuf&q{H)&R!kvWu_7qrP)DWH%lCcFJ7IekP1k~KQU2b4|sTxVY{@C1*bo+MwHP9jCmilp;VIg?Yk_c&nuk~JZI{A=Ha7jwn>E5-2_?~7(gta(yFbB8;L|$#oHd*D;x>iy19!p<c{FOuFlmz})li7Qn$|$<=zIh{=#A_D(A7@vcOz1T>zGjef#A^OgS7I|w?s3-Jl3Gu7Yrdc#G2lCM1Ni+ylUh}3rW1~_($tVeBwo9|s??9CV%NY%VbbspAXjnA(Hl(of*e7`C`p@;8Ajt^9DZL<xJ#c*!OZbhCLwMbWOk#m#sVQD0>|K~nMmZ`{^*X|%Q>0(_SY8ycejd7MrfmVJpae%2$-O!I);t=u*B0RPt<@Vcdy73Y*x>=k0_y_Yjup(@V#U2Sl}iSecs#atx{oPmkw8;N454XG_V4aj7nbiDxUx*sG-u)bwWJV=!&vrmQY7c^Z(tByHG9o`KwNX_J&ARk{+)q0Sh$}1vcDfW@kXy?is8s(rC&^0?ZGK*QY7xQu+1nluj;?!IxSDI_>%Qh|Cxv4M~2coOlNl-$cpfbe?dbegcXk0;q8Q?Xfu+(>?$nY;EhymVw$XW{N}w>!5yu0HVV{l}S^b<YH4qmxzf(r|`DW0W*4g2K%lvr^bXZ_R8V5q7A+d3k;fzTqjusRJg<k8f*$g`hds?iJs5HIG40YbQI$p2dl-#ND6Y}dCr^3U(lJ4Qq85nRVqOYBmxO-ChYW~2m|Cj!A+4!g+oF{#Q8w8<U#gve*0X)Bl>X^^{*7;eIh%f!k3|1lF-&Zm%RBdJPz|a>(nU%1-=Z3l)s^-K+w?oaASe3%TXB)1bLjtz6ut8cR4BXWy&lSimZ05R!3?1MQcOzy1OY;u17-f*oz!rW@T?)uD81|(&HJIi7QNm0BUz{ppwXizAbK#7a0-AH24SsGKx7aO@)Jj&nvrxf_s0Pt8Pqt0s~9S{3}~D`66uM`0%dY%GNB{xG5Xyb%L=)5OR@Gs;%wItvo@?f|){~_+h*f=eL609KHvdxPUAFjUed6^Vjp3NW!VZz%U-B+xajed|Pb=vb)2gG+8V{$-FxF;lpx@3s&%gp}t9?-9tq6$VGLOq9`D*0>vP4?IDWLx9k>OSzy?Cyr)H3+ovcVP+_X1k!!YeQQ^39Tok`eVS3bBvUpa_on$qnCFo@J)}0H<Ewd7E{lHzbZaVA0f~VDy52*5=sk&^%`@;aK_q&%XKSTdZumlb$kjs}KL52wJWM5+clrJ$3WFnF<V{Cp2jY3e$onJ!yG=hs?BC94ll%qHaki&i~@dz8Vt3;aw2LwM4krR9bZTOyM5U~S^pNtAqBsD@g@5>fCXXV?+@g1$Av?cc_d${!pVrey|C8Cg=b4Iu`Mh!P$6JWUO?wqK=0=2o6oAn&6pRY_awqPwvGq^^?lfF?G`heo4R;H^TFKcHAK52udw@_qBDMe-T`e;&!YLz)}iokS<fAqU@0{ct|GPexo{f-yx^i8|84}WTsQIOI>`M-Ko$T{hQ6M#W<Xt6Xd+=jmw&>O3JAO6^iUMkj4#L&4HqGoTCh^=(EuexoptTaJ4e}8$&Q7mT%7C!@NKP*GGQA4|RH{-=FuCC77cx_gQ+@<@E@eRMo;T&&)B_MQ|{GdEMBPu>3oN;_$i=`#KA;z7VsXIWoE<}Ax2*}6g@rf-$&x77_W4lMz!^AsKbT}nxoe;-JfM^b(C-)u5pUq<mWjrL!X?DS_nak;W0@qM0!pR<mNCVoN7#&9dahwkP|NsAWk%pP&!~amn5oO}w3B%874(y1wUsTp(BOY7qvdOAegW^1*G|dJFY?9%YJIN$d<lj3tG4>-F0#pTsiV&Xx$pOs)*h0*Mvz(gy&&XP9aQ?gXSLCW`uxCS;w4+nWQEt!P$gt^D?bWV7t4(dde89BCHcZi@WA+2)VO(@X`OMAn`DrE@<4YvI!}o421IjA4YJqvnrc`eGOoX5Ty^-eg-o0*{1+c4<NEdo@^`<Ce&xpZJgP^if_xmpy>ZPA@$-oSq6`SJUA*`x}_a(!mGM5k=7H6-1-%z_6V!ZJyEhCp|>ofl7DK6oA`?3l1s*4RN({8u=l1^{{0u<U`b{v71g`fLt;&pE`trBqlQaZ}<olA{&Z%;a9d^#z#r8}BcI8D<uZRKApm?%JUz-b`iUsG5cTQpKdEo1v;z`P$>wzJgn|KIlfe+qYZ35-s;x6n%$l+jN4q<r+BG|Hx8V{_XD2B=@lEP|BJB+HyPH?!qutwQF<Nx^%Z>{PmUOx)kUpH)qcOIJYyF|>rzJHD{O10Fwp#)h5o?;dGO6|@)6?l|S-mvu0jRt^Yu2#1Ogeq_lUi-H4ZO<K{5wog~zdlblWyQKjf_#48R)7f|1w6`0rzgr6%8U}1@F`ELhcp(GC_9_}c8z2N4ff4e!NEHVgsI4V}p$yd4ZC-Nz6snt!R%@CzXS=3pTE!{lo*h|ZWfh;#$0FO>sU;;ke7*FX?);KvbW8H&8pftdyb%n_))@@ptWJxn{w=O13J|D6FjSHem(ImG2m%4iWfPh%C7r+YvZ`jQ^cVAkWCfzMqpv}yO03i<@S-kFqi9v55P8h4C(33BK@^u%d-W6s5?K(pRdtkM2RWS#<O9^9f_8TusCK9t*r84ecT$yRcPNw6DlbJji`>01+f<WOL9Ga7LdgZ7NHtkhk@%Pdr%uI&%?45^DLU!J6$yl0;wjPgJ=y6857M60I^vzMnci;PiJ6f$9-EDmZEA)LjJr~TnVU#VJ{d9}cTzxg@x&v`vQ2W5%bc~LeUkS*$-NpcevE^m&EmeKh^}}&R^EW?f;z2mXJA-fdm|m!P3iW?K)G?+rY7aHu*R#W3Qm>&txLA#0pQix9*?JFWV&ddWMY=2lf)t+u{@;bWVg`9qNw<*MMd;!KF8>kebbyGJgGVks4C$y1;s%NEHZ>ptMS^wL9?;PNpPz~3ZZDBQ@|q=Cw!&>pLY@pRgtTpXQ3;xN=l~bghZ_;yHz-FXjDo-YL!M7ZX1xawboicdMO&(ub#2Jf-!khi$Y={-H_inA4=&hJ9NO08<~@kG;%p$XGg{IU|?v_K-sWBz)%fsChOy)LnG^)BaIEqg-7=7kJyY?NB`|)LZQj)9hL)TzkH|bOE2xe^m@J+lFUnrC?d)g<JH!@>c=6aqxI6Fs7NLX5=!U&vO+s8UXCq8;{ezq6sCwG<jKfMW>lX>W9i_yXl%fE&?r#3*qr00B?km2!?Gwr^v3BsU1w(*XV2zz=9f<jB00}-p3K?IO@_Tk&ObMD>1;-$ia>?KL4wxqa+V{5!*X<BG~~}IryOk?8W)YqHZ>awaJa9mvb%ek86;W}z|F2eZKF*HDktaS8;+P{LKzHugvektiiZUIcJqo*FrmyO#PXVK#dxMiZW<RG`PJ-~?B!9#Y;rfG0K-2E7H~l0Q{X@d(_@qpTvH?h1UV;Q6=q*E?gt>OgZYzQ@v%8KgAF?1f2)}Rw-S5_KLK6o7|?3Y$s_bmpn>;gu?QyGBbDDBBW34SMZ)vP=+nopekq+!8EJg_q2oo#*o+@9O0Nuyh98Xz_e9&O#X1Nl33f86LX=4XKI_C}@^PYsM}Y-(XE`PHNSXbm?AW|bInp^NCNGM)gw*MTEjLOnWrYG!(kWr2-7~%bpAQsqksTW_F93IfBi5=};Bypi<QlSEL<>eOyH}-efzz^<fVVpm+6v!F7Pz7Pgx1o@E>d;1LX3^>kyuy~v@G!B!o4-Y)e83Q1HqBJdg21mN|mdh5f{qrTB}APpu>j5J`M*Fo~<P4N^A#>5nByy<$YLuOgdooc#l~)u6UeIrL2ppZaq0!3Z(5m(1j@z5+)ubG9)rUG%`3?7gh-g&Iahix)1<X71l*p4i3%Int_0&BY}$z4;e9X#avWo28U5y4@!V=qLu`+&9+tA&N`3|NP-|BaO>uwK%kv8wwdZk6MU9sRd7R1lcEn0mWU8hvaSO-W$<oB=;=*xL!l~3RZfmmGJnqx{E`>DMi;Z3E9q_<=_t1I=5q6xE<JkVmYYlOx$b|-ZR23s?6c{$qKo<4>Ba>$%kIuF?s!pV;ga$rd2amutp9_zhC*cUVe#ARMyk+dJ=qH5dx*0kQbvO9rgYG8Rij7RAW1(Fr#TBmrJ<-~8dq-s2nYa^FaQ)563FD?csLl2rg0KSeiUJcPstF3ilPSrsT7q#L<2$w5@aBN5g;H8HUR*yVe3Q}ip|*8E=OjYu*yZ|l%*Mi628b;D<M;QG`=fMgXV$IzE}$6^%h23<^A0!VJf3ni9FK6&qo#;IuYfwB({k7kilGb4vty$<z$tixuHLP)@pKEFdBrGZ>+!LgvDn1m>a31`T@x;KBY}Op?fIS7Uj>}Xw4Y(g;N=1tq(sh$@GIem1_K{bxT9`u5wIGo}FdLq#89FQwj4(iVy|BVyMQesFx|Aj4CUw3y;$lHk<c0cABFMBr6nh7xtoGt$0Y$q<Dd5uQUi8zR{!GCm1sm_a!?qxMBac=WXWJIo2RwfI-DZ_wp9Bl;wem^n(()dNxA51uqy>GNNNZxPyCgVeiwi5lHemX5%@Ci@tV~&3)=8;+X=?1{J38O7EPV7jn%d4hR-{95O$+1V9VG>z+f@AROu(|NZ`}6FRT{KF9O!OZ`faLTpUL_M$+~7v(SsQ;Kw=vs4I`|5!Lq(4_kAOqj`rl~#^~QdWX29=E#che7zW5}vrL|K}8>CuTt&RTlZdPWb1=-Ah-Cg!nX)*V>IvtBg425Y8#BhSQa!jR69qyM*_!=ee1^DpedDWxBYx_yY~QbIz2u9A8@V8Kpwzi3ZdvpqJBb6VYzFmst|mOw3G-4bhTMrfv&AxKXIdO(t7mQX-+B7sz9=YQ62$(}w2<dc~FxVnrGgt$gSgBN;G3I3D=4XJT~MI$WhU^LJlRiCW%+w?a=&ef>x~rHkwUDJ`eui%y}I9;{BO>vIToCGfk>GN?3GYVZ6AXO`X%Q6T4_C`}p5Iml`5Hk|2?s46mm?VNeYL%I-Y-3A#m)J#*PgSOa3lHPL4q7@;HFvaoJV;EbvQUmu5v04WerbDhQU$dO^KCo@W%EWYk!9tx%uK4ZM%h9Fzl%-A>h!jvzFmpwG+oqI{YXEB`Sqt-CWz$a|a?ciGP~^!L{>tjl8IjAzxnBZ%z<M##nn0{U<do#Qc#w}8!>AR#`1oRXLvTd#C7_rVX7?Gz`!$2vQo~m+-9!p4ts0Kn604~(YbH<}%+*IJOCs&OIiC1EX-A%Am(sn5<Q}x#8o>BdwNZp9u?n*789~LcH2+_rP@YaiU71!L8L)u+sVvi2o>c!uHU&yn7E-p12_{l?6ln$>gDnW3pc*!z#&m4{Doo@s9f7LNwVrk#yh#7MegHa<$lA5tsjxl`u-UEd(X8|EMnLMs5Ur@*gc)P=k$;`74IdNs^rXG!Sfzs}Sc!ZW_In8=j2wrRmX^S3^n_^SRxS;NJOCw4Vj8t_;eOGRZN6xh^7zMc%l*DQiWqW+SKd^aIjm{V5Qw{B3W6O4b~20uRwaJ!%LT@9Ri7mp&2_)!k=zj!Sl?nH4WD2UF+?5=zBKNQjmPBT3&qBJi)EIj`VsWE-&I6`Z42oL38SiMo15=lGb&{-1po7{v#c*)Srbr;(ZchB$Tv?k7MdUfRBzJ16pv4jw4$e8OqXEE-mX*Iz|9dU?*W>-!F0Y^(`^`_Yo)<7EXW_9_pqVsyXo+~_{q(x`dLh*8oZcGPI4#X$0hbl!I88lv?)tF<|=bxvP{wmlswE;dim51&;9z*brY^)uz3J$7p{up2dIY+d;jGxj@@9rY(Ee|7w_$kn1GS;vT}L~;g^yFbcQZJ0Fq}@P@L~`k}=zP!0xP0I+<EO%PZ`4{Vn`>TqAUz;S_RW;-&nGcn=Q17ga*!eK^RLCY_lm>PV(BqEwW%e4-v=gi=haP<zF!XCSS_X$4DBv?f1F#pEHrAnB+W1_V6R)9RYHPZTso8Act<jNS+&NTzX8l#BvQd$R$|e?v~0dH}ROa62a6pF$gZDyt@j-wymS=AjI8%ET}rGnR)~ssfIea}fsBy<AYuNuo%d9l)56e*5FQ3Gi|&y7+NHI4?c}Dt!}M7wm*pYG6c)?$Swfs>)^ASRn+P>t?r8a*GuAguX0n7g!r-cN`0<28TN$0HwSLsDu!Y%R^=$xBg<7Kfw~Fxo4WdK{k6j;3YOLEOMf_nN0c(J|+@srLH{mTU8(EK&LuH(HqS{hOJ;Ar&zCaPu>?bF7o}a9c|J*Iby`?lYF$jw0_tPK0VaFX503EE|lW5s+;w64WJ6>HpAsEjF&rd2Tk7f(J#WM+<l<eICL-*u-g=W16XGB0MLQsT*0{ms9q@4oi}gz<yFJy;~n0{ix_Qd;SmP1e(z+S44<%IyN@gpG~UFnubovde}qSS7oeh@6-#C1g#;kGPh}{3X+64JnA3226}Rf4FioIT6519<YPG~5z!l8F{h#dkp%BzUW9lb!ewoX{qyv>?d~74Qpg#CZHq`qbKxZ}tlT#SMzopS5nShkW%ODCFqAY0HFnrvo1xeBEWtCtRX6Z=EQpwJGMpwK$N+~h$hM21<qifde0+ZH2QZs#$laab0@}qvYsKSk_Y0pAeZvb*8p+ybs#RK>z^hMN8%r@)_ELB#6eVu@6MF)Owd2sgJMs420bwv3aO>hD40&GKMMtE1Paj-SeORhk+lB2|?M%b2^MsFO9C51jr(8NY4FFxesF=?Yn-vySR1X2Gi8YcQTr)J)o09@9A?!T70z&2*Vc2;RRTIhYiz~E@A4pnZJu6`GSkG?iP1q`cLUt6tJh%_Nr&6XFmyM%9|isbJ`v+m@lKs0yY7oLfhfxls8glVXQhoJfsnrO+S&um}PG`f*qyPTXnGz6=`9~qB*Ac>OUbIMbG=wI#ort{>wg9z~!)r83kY}G+rm_R$!P5$#-+y_0^eq1F_EqN>b1kUY2B`vTreSulFfnyUiPTbtJ_QZg%g^XW)vdB$aJsPU#ilVFPM2!DWJe}&kzD5PoHZ{tZGl08M|Jg)l7Wf#@Z40&@u+TWUttYimj)<uPKUABF#5bgYbwMeiDEJlpPvBw?>mG|q0C#Y{%mPFTY?A1Wc$gG8M;K?}L!aNrEo<_G@^g`RQscPk@sZJvSfKD5ht^<>j>^7F{_#~U$7MhPC?UX%v`I{QwbCA62!)uPb!3}#7p$U0vsI4{=q=IGNk*he&(L*>RZ)8S4uY$)*hWMG%IgN_ERwx9(#DB5;(8$l(D+sDFvFVm-fbRseGm!zNGa2+BX{oqWG;1PTcphZR+N*^0ifPf3JnmG!`-OogiAqeY2Z+k6XdE&YlgD1@dH4X%Ze5mYe1l=9vd91C~oV_m%9S2UW>%j^;LbZ39A%7ev&eA{+CM@*~0Z}vb*?Oc}V7XvPY4L)ju^ii}fvE$bg43DgItmdM!l%90el7ObK~RfZDx7j9z{cMy*#?N$nN~*QQY@K>H%>vpd{-YO>whOtqT>upmqrIWP`}?BH?QQe)`N*-5aWXWeS!7Q|7<R%oKdA?~YzUPM`#rPfaeNyPQ6MMy|VCE=T_9Bke@8N5~dJkuiV8k<Djp>roV$8GP*%qXhhFI<R`7K&@+h_7~kfR!8?C=&B@u!+0j9smugOYc$#cygT&akIkSnNaF0PG62o%v4H|h#nNG>^2UES~75Sa0do)+rwklrBATtO|If&6I(+hXsPvs$4Afty8V!SH(rJMbQ;vLDiLbS`TEm)BxuC&X9FCriW{#(?XWMt;^Fai-H&(Io<pR~t4&#?PwXE<bYPYL3U`SQiPh3WJT$Z8&FRiGYz*(Y_HN*Sgy|kPYqM25tC-K4mJPU37~teMU_;Kc&V#zvth=8yGe>r5wNLM)GlH+n;$x?ARf014aSQ6I4M2M?VOkGFTHvQo+KZv|%QAtvK2yw3y&<5=LJv8&2McEev+BJs1x==hv_0ohMY-g|DvrT*&F5sbs;Egy{;0!Gab!&Q(#2?=d|LPM=7F)a@wWJ?(_Kq>sg<JBQ;@{Rm8zm_WIQCV?xgdHx`R;EC_CxyE=K$|)J0q8ur)_C?ww|`J78RHsn>sp5o*usT;?!sy~>g$IpK3DX~EQi;a8dR0DY(l8lISh^EHJWmGakxG4MI!>DAYnC|2}QzF11)<duA*{-p0ex>17N5Anewf8#mPq>{29xo=Sn1c7Z3f@3%NnG2tPJGKend#@y?re2=c*h+zb9>K6mOV|>^LkV77s*{$C)fyT98`coNmx08mdOe#MX@jw-D931aO6)&cEzu0DNXl_AgH{YwgfuIP<YSC?bVN*>Qou4y!rscaWby|O9)Q?Xh~C7cdV~YcOUmkj6>Fz7vsU1@y!0#B4=^#s(YG2h44MK(@xc#`XhMfA(NvfEDnF-Dl7o=D6+li9n2xnroGXWyDo{ZlPR<AgI)mEjVyucy<z2-n6m?!1+qc5i90rq^Fw?gPhkT=Qz-Cb2?dRE$vEp|{?xbVI46aZYqPipIJ$;qhbM%mqZ73+y2u&vbd?@UBej>20W1b8X0_W6$MY~PKWcew=^VKp`*7~w-zW!Ix(&|y9<p<gdDOg$zP}Y#WC8|1|rL#vgM*@C<4mhJ8DyV~cmh8Fu5}SW%STOlxqi5m?i(V))%Dh4IM(?iLxo8R61SGlK-vp8><1_9viVMbu>H$V-KLSx0D`j(tDx!NGti=4id`Q(uh%If!pe$MlI4R4MB^{8v47*XJq3&m-7N6tvegI5yz_3bj+1Cf}iCePM`!-qVHhVRv%F3b39QarHv6^4lHR-$9PA_tfh5t69Nr3<9`OQCJaEuP8VyCIN+Bi00X8#)bEaq?3BqrJpenUI9X@UP}!J@Z?vi6q4_7_;5z68tVFNZaGZUJk@`&(*5KgAq2^CJTjm}~{Wt`*m-JK&|1%8`N`sJXb6DHudizi{5lL3{c{fVsNr-b8FfmhpMuIYW#ex*x3n!B)+G5mT3u*A0NSMREz+MYnv3yadw?ocHu#7X7$)RF6qvWum)?#VqrW^6MESz-nG(z&7i~4IQ(Yu~Xe42N_J!Ik|%;(Pu#FXM_WWsY%sjoA6T~xxh-H{I)V&TQ0vdRzCu>qQqFHZWCqm{979t8!sWQBUYaOm>7r6Z|64jwVlN(Ue{6yQ}rq<8P5u1`&?h@9lew_pM-eOBci<C&MG3<hfAJ`ZsChu_y}X+dYxQ_*s_nvkZSv=$EU+BZ!!&2-nZto=%Uq$Hc0&hK?g)*^&>u?f!s9+9`ikTxeoE>jkf;kMnC(A31J?dqWVzYlL9q*(^COIQ-VlofPtp)xSXS=<>pI+xl#d@kb7?`Nj*^sCNjSIAdj+TFGaa`bMEQC0so9XEfodu8`uuPc@}4RJPZ%rg8Lg_$OLt&D~^1i#?k#z6@O{Z6X&Zn>3gQfzC!9DvM0A{0nlcJhHppO4WY*doh3$RC_-DXWv|q#J?YNuqm3)ZEEY~W#@(EepD0~Kxd#a64o6?E&Vc_DM`>fY#!E%grRwwfXXhf+l!y~*OvZ;V7J(jW<AeldMF)UFO@D%8H>w5@tVIlI(WO<N#hEX<hB+}nj)@dZXkJI3v$&@=ugJFx6BCHwCqO~r>#+AV1H3+Xvm|tNN}y~4&w^O&kPpVcnVMh?H*MNpx6E45k%Vv!&M?P>&WPwii(1%5Ps4yI38FQHo~r#Ve#uKtXRZ)Ma~5c$pFBQOK`4f)3w^BH-jj5IInE%dEWT=&l>6Iw;*wZ38lbPw9Hx<X4~&ZBR8>9Rr??o+L-1k5ORPMbz_7P?y;^(1xa_BmepO_ebM`sUA){{1!q(J*JZINICEC#`OC_zeWI?<F<JWSe?m~P{yH<Hjz>7oGymHv238$f5J4#|@(yMbUI?IRfFpoY~_cAt-Od`^>GoF-TU08qvdAXB3E-(ePm}!_M%T2|J6QrQAIa_rH_Bb$bYzoDS+fr6pIW6fBuwdS7cj?v8iVIRs-X#Lo%*f97UG#|`p(NJmdY`|i6LyBw<)$FAtVLmEl-q{8RQ(V{TMIiV6*&~E4j%7JMV^JJEE?$?*eFy1)`S%ia7xoV*$HReV~L?^Wt5%5pOx{-LRYM2=U~D3FSX3>tv6Urf1PW|QQgHYt7Lkp#he~Pfz{M&Pj+ruDXkGKe?<d6Ys~k$O`ub6mO!2rh(u8fmK6`5TxpECcm0geSZYJIrI}=@nk@LlG(U6>UQ!3zcH{RXa;7Y%if2i40+MP96$C5jG3Q<Ai*+gr45vxgd3!FBeh)+mOM=CZIbpAXe;fz$C0?O*$3}zF_D<IR@o`kzn?Kqq9Igbl>0@WkqO|A3)Nx^%cl>F`pN!iExP3nw@CO(S24fSvr8`K{Z$NSK;fa!5`naYn+zquXxEeX_+J0g}9#lopuZAeB<dTgyY&lk=B}2KgG_B%VqD;1)w378BJ~0NR&bO;<MIl&ik79uhi)9wopx7o1WcFDXfY}001g<4|_519IGxce71Pq|SjnK{-htq@KmB|EW{(7epV8yYt-1Di^Bk89FoB~5d**MW0rD&@ZTn{!QcYQ$hv8L%mf3+`W+=7L_NT#G$q9zSnj?GEB>4Y!(=R3n^-5bO%edYuQfk>->U|e-_)DoiMEQjR>Rq~rF{N=}mPv+Uoa&(##(dcT*A=19?l|}Ij{)Ri=kjzA&@(uv3gF`D+40o__W{H(k_BZo8j$4WuB4}sZvoJ$bDB(VIK&IJZnlRgkqYz&s)IBK6w_pD~x8Y#@&**lUPJbyuR)Iguu7syRI0aCsmFl<=z=Zs723=Z5D^Y550eZrxl1@EeCS{>fOW&cj4x%QTr0~Uqz<Ul(YL>J1Z4iJ0z2PwaP5t<4#t*&;3t&@!{BddcQVszH5X}u$edNENFhvEF`A`+;{Y8CHha?HbY!Fu<;Oj+KUcO~_JL|91F1|27I-e#dhsj;(<y~(`P24gKc$6!tDy?736=}3^jvD@QZusD0%vgESMr@qdwoM6H1+Pb?NK|mq6IwUAnbRQ$N`z0lC;V}{8w564Jm+E<vukHO3xpKCr$w9c#Izs9))dbSr!VD|qM0K&3$-TWr^esMQ4TIBn38^9qWdc`ozl57lCs!gVQ7$N*h^&LnP18vqcmdTfS#-1B|#)6Z|$kfMP~`rogo)xC1@k9eMOXn?|$`LT&E^X__P34KDlB+7@_2py?gVP5W+xe>QAht|A{j)^vP%{#H)W#3<P{n0>WDG26xP}E_zvE45@)elq|%I&`TcXE$pqsSd)6pWL?y*I&eS{!AcsF!LhtqX{s5k1*`bHtsFr8m{tG_e=;2VH+j`a0-<GDr-`$EoF0L|YZy;mK#{^hkI+1yc9s#4Tls|kP^bE7Z<d9?Ge%lz+Ge&EeEv@ffb9ni>^FfbWJm#pH;5k&^I)c8oYbyWmVGrwby;;{?yJf(HE^&cW6w%*9E7y$Nfh_je?h8y*J#fXh&o$xb#947`>8?fEuPB2T65YE=#ZBH$nxG`(Gsc3Tx{@|EK%j+X;wjmFy~B8;HsfE_0uVV-OUQx#3Lr}gnHv(Busj#2Vm6*xNry}dk9os!dAxIb1|(4xX`AV_<OZ(Jma4u>VIG_oQR@gp7FNS+c_8$HgtwDVmN&=Aj{Uzx8dzN#$FDdlk|pczcoD%q#JNoamKa=+nK>NZi8S|x~#<}w0=b~a6(!Sj&5pPxkXffZ-Cb;&ji+uU(~Cz;MxeRFH3>I{a2YJgquX2FC%~=2r*{F`Ep;VUW8D$(u*APYFDv&2mmA3(X~ku-WtZL1mgxYO&ouuCwO+uaeIuMfjRD7{|-(X5XFt255udy9bFMBk20U2X!520WJZx+D_ce1(Q@`GSXlP+nL=M+d3eeBfm3th%W>rjTWdEQC$LT`nwOI3GsSVY1rr<rocdN%-RZbR3CEq3-F~#d8{`JKuTKdiTadCimgI2(nhUE>49@zN8V(=Q1So_s4NLMUf$W&uDDeozEd6@ibdRtL({w^in%9CEVDc-{_iiZsZhX|z$-21_QYIgQw(2oo<j=2J3M@K0pJ9{E@mjI#Gy?*^WS`S_DuJlF)k75;jc=}dRE>i2bL;S$(Na`6+0U|7(D2uUI@iXh1ZF0_v{d1byC~-Jo)Fjg90d;mo~HZHiYRPI>vtI?4bP%bfh0n#okUG)h$hrQO;@#-jnU3@03S2KA?dpdy6~=i28Wq7a~<stQR%WL2cqmiC1*KMdtPaPwrqd<Q_TwCJ!Rm8qXPPd7%1k>0UUl<cNFtjDSR_uG(Y@(?3S$>W@P-##amk?S^$r%BiPdCkF!_-7RZr~X;*#~TPKb4g|O0`&N<)^jq{YflXEIXeFFn3A;KZod^MI6R07N>W+(n~wA0^LamYM!J=+QiLjjtcLhT$@CWvkN58%aPH*$)7gEX<WF5GN~2IGmmY&8u#;dMqrr$PbHF##lKjDSJ#OHd^&wC9afMMNHz#SjD{H1s))63ae&{`3f5#<D@Hkv|v`Cv2bLE{hucExq+-rvhZ-STf@ziGnO??zLj+aY47ggCwZ>k5eu}7_=Vp6JKuihK?-7ObDKgyWU@-sM7WL8qqdb+@!4$flG@~Dw4<m3#X%EK2@l%izYyzwd4hVEvUA&;TTf-mPXoyI~NtC2fC0Lm)~gie}3>D(*=Dc#@<CUr>^95s0mBjI|)PrYxn*UOYMcY9gq!6fF8k_`tM+Augt$|z7S|*{+9Mfxmz6(;=u!M+W7~<s7A{qsRZ?usYXQ2joIg9keE?k>dQp8AtZ?tQ%mdd$UwR&xHN2PnnBgdR}#@lOzA>e1*UmzaVoNARM^#`rE{?d)?k9s2muiHtzc!9H(mJz2y7d%^1QWaDD#TzJPZ6S#hpV4`G1i}ZjGCB0Nw@W>Ha20ZnJi|rXe^n&C6HN=;l#uSG9IcSnNyKd_g;K4tjRXXWKck9gh$x>qMBGF}tCgvjm)4Xa@vRIoh=K*2h63|GSx3ju({W<dAHC(i>bp3gz2mq*ojtj27wvn8GVF#EIgYsR^Y+l3eMc>Fj}e$#H<s4B$b#O@-xbr^&xMl}pk=gB1i8C}$7YRs>NT3_5vx3wU%AKeaXg(c+m;JHiQt5(p$kRDY^zA=@OpOBy5jIl%9D4nNTf`#3n5sZw8A69@|W=l3oB-KB9Vy9*+%&5dQ!vhd;L@aJIXMXCSYoLam1D3dws7APR^<uVHOo(4)&3d)K8^oT*R?MlsXgZc^+mtu-{|08;mNd_nvog`XqOa}9L`e*NO3PyL-Qe8^)TAcJKX#sKH#=+pLsmpF`<-Ldir#A(;H|h$I45Neo3qyqCoxkv)6dYZ0q@Lyq_J)7Xo6;j31|*E=LFrz-O4h9iEVS1Z(9rHNltz`3$->_vr;9HG-%<Hm$d7klvFVALNKDOpk=5LkN-y!fs=SK6P@{*=1+N=z^zHobPC{W~4(%3V9aaB=fziRY)0{^DK+j^9fz3fHNc7In_ej^9ZSj}#wK0Qcet|TXqcxeCNFIA8vyUg9%9+BGIF4j1?3)#y#m!4r6K7#{5<<o$wd6I=VM}Ybv4RYt{=6+uPIt=Bdy$>3R$Xrkh~4ba0jR$$Q)istB~#hJrt=L>W5HRok1fm#;oYZks$`+iq#Fej=b5D+`MGr-*8M=aliX3UA1WItTV4TN+8N_I_b_<{vPd&X^$PE!u3KA!+1guMLm4=5Z4#jbErP?bQkc>qz?@K+bWzB45>tyt#^Lu)B$T)2E?!wHTaojVp(?%;jCk_6gmO~q?rNGSE=72rWWas<<EfZM7rY?&+~g|@A;#+6IXt06GP4?)<f?&60D6&It}{*+-=~oYLXHn{zo71a_b@NH4I6d;lhS4q$=um+Qyd!ZBFbhWER$TUivbkyU_@r#e7|Te1*6&q%cK_S-q|V&QIDYcyG4L{=>DQOx%Lz|a>i__YRTA|yc`~FuH_p(`=DSZ`8P2vJ@a_-{a$0VyMvW6JOy%89cWXI##bjX!Ujp3bu$qmB+^EG9a_Lob9aJ4^Bvxu2YH(oKcp;pHfKY5x#>zoY-1e9#7vAtVW`Wruye?^>}qBH*bzOA-4y77aSXG%9Ql{te+K7i#*@dF8V7ww%|L2?(HvcXyK(wzGOeyi*7rTY%_Sgw#2aiBL9R~QH|k+bqqHd?g7tiWBtYQ6GJPg-@el8tMZ9y(_O`rA=%#es+@NpP2vM4I6DDCc;U9*IE`5*RURHZGe6<x)jY4h7;)b?2vEOmd5OYyA9pyYoF*zsjIJM%PY50Lh9U|h2P!SCEPe()v*VBDbJEOTCN%B%0W<PX_D`+R1;OrGT0X>#QQxz~(I232JzL^qqX2k!Jk>nWpd>8eZQj(tsxJ^CBpBW28C^6v`YRMjD!b>hIo5wK0rZ=c0)lU`nVmEcj0x1aZFAej_W6cDm=kpZGSd$MrnBy@H$e$>N(wm0J7LW>Mi!|hbrvIr<N2b6SO|0!aiPM#f6sDISM~V@=!J(#(C__4t=wE*YO{b#9L?ma@0HmK3yW9oj8J2ffQG?e^4N-v1JQG=wy;FG}jtz4(0@4uMlY(m|lNmlD8#{F|E!G~iz6YOMV>rCFuI()dLDgI%g#997W3L2%ocrteT<|cPPPehl)wul~E}L6}9Ey}8qVuj$YYa;h@$1_WuE&8ZUv^4v40V~sx|mqLk5kAiQ$!VrkLTudJe)Dkx@x|7jP#_PtvE2>G2kq4vZ<$*uy11nAZMbhwSEnD?{ZClIA;~8{KbKqZ185NJq^_49(6VCcd&HIsr<KovxIENZq0XFDWWuv;o|&x8|R`#jV1^jiTg4{Um@YFF0Z0Re0b657Lp;pq08@B;qI46`j%Ns0z%qbie(GU#VTPZVE&5dA!=ut++s%qo(SD_BNOhr=|-~nU_qAu)%Bdbxd@Wz&e2yr9}ScW(6lO0Xw6cHM5C`)5s>9CcT(f^UIR)zoAQF3-mo*QbTn16!6SNr@edjRlpoL&x8kJ`+X?^9N6H&zPbr)R>l<y>mbOBhyWvf3>*8<f+?^bxHsZ4mFjYdcr{(iHYUo)mGf_aXVUBIepnV9v1bS={6{TD#`I<!Ob%-GEu5kj2M$q`WwSUdxxdDhwdU*;O|LoA;cpp3`x_xRKV2Mr4?WmOxNSZ>soq<4nJ&edg`%nx`bUVMJ^f-77^*a$y@?_}t4nZ(5njj`eaItc!y}+5^k#er;Ury;K?v4CHWWFtUAIb4-<gvd=%QM#~w{t2@q*;qoh;<IX^Rxu7K+9>)FRxPyRr3%ocE&A-hBAPrNzB|0ZAfG&(y+&8qU}Wmy8fdu3Fn!}syksYrlhh*K9abnRI+c<JQKJesdg>!D7~=K;)0@K!gmo=1aOM%6F0W0=*g<wvA`mzk^>T5tMVApK0!Rk@IYEZ(OOTrFtZdnIua@lx5-4QBdiRT7JCs<1r6sf!hI$BHAIbXJp_1Kgr=WU(zE1RS<A+7xHvWv#Dl-Ymcz8h(A2k#D?JxJF~Jd~+fho!(UQ&wlUr}<3{zl4-(3Jtb8~tnSUl*IEuxsION?+Y1HJjW2;giPy-S!URy_!!$QA4jEwhV$Y0-%(bnI(2B4rXgkI+hmA?XLucJ3JILQ<zla#Xi%zZfx1St-FWn=xhjL~8xUZ*hcNC6FnCptJ$!+CaqEvhE6VH)TX!;4-`?jn`sOJ*wq@p$dnPVc~Q&P;fq2^g(p@&L#(N)G@!-wIec>H=G~cv?W$NJu2`om>p}=IY>}J9T5RlT5yO0wn16zut9c=6tQi5LQZD{S~NT0IR{vEAXFP7!1Km+X0?vY9Wd17PFGc}f5@I>jmcM5`ca*e-0+0tW-jJF`d(+TOY+HYVmzJP==0GwchsRkb^KK3W<lA;#sX-Qt8cm`L%2D!RUtGbX4R(ri{g=h%3j^cn2}`umxiOXeK&+QB*HJ|=3s5yb*fIgQ)>x1>RKl$+)>gGVzCgcSKLk>CzMN(GNRQ#ZIO|E+l{cXH+hp4;>0>OQ#rtSJaB8Dv@?B(XzgsV>5!>@?G=V{=0_Uok<3vF+c_X_0z`QuSPN<F&p|}prf(2o6~m*966D}XIiLs@lvPF5y;45bDoR<p7QCzc`S`o?tN;RXh*ATs*s}xEQ(fk^NiZ7OYQ1df5?gF>j3JgYxTAE(Y3D|b_~~^7oC?s5P$G_2o4`r0J-Vz#3m@%T>&SFC+k-~O%hG>|@DQ?`u>~YOEbtf-s?PribvSS17oXc^Wa???%t}rWX$L9cp2M*D;KF?*aOd2JcbV{tSlQwReCYNb&ildqi5yxFQoCxXqqIaYW<VIML}$attG{qw^mh{?^Ixz!bkWLhoF2V8D3UJo8s32hG}rqZ%R+hSX9E6e#V&}SuoworssuuEZ<UbfaFw&!jX$n)Wupaqr_$03Xi?H#$>!|dP}80VF!NjEr-h3UrO%r>Vp&W73T+|hLS2C_gZ4^<R|dM~UL!o<Iog3dpjb!x|KYJqXIsIKu{+P)2l5Rf2OHERYwdlFPPA$P$EkXx5u=bn?5=GZNl;(0!7suZPglQ)$;Rs9nf$9)089yhvspPr{_%viARLlJ+WQi`{zp}E2)VNJ>6r|y*2Ea~oyqzB1<Uq#L}f_m<}Ep7vnOm_KVoH1E~3vM^LWYyjR)dc_8d#lG)4VWpaCl&H^R(k8*Ki+<j&^CWVQJd%c0AI2a@wVi?*PuFJC0(Zj5t;y+f?SUx<&LKw#S~*pNn`JV+Y_utu_(6NSUVNUU?bHZ#l0$}V3-U}$EN>SsAV=ptgzyd;d4QOm+fz-gxbAx2m})7a^(qFW_`FdS1^zgN$>?q^`;@02LtkZi0nXNr)cm|8v^DBIySIXD6lZLpw%xTAy(I4TVpM`;<7myK~XXb>qgJYlTB$VY7?ac_a9!C(izp!9O_Zl<J8+{o^{w4|7grR7_y=n4gHRs;08KwMDuyJ4<WA#UgVr$s@*_VOT--)?cMy(V)Hq44EuJ)0AoKnrDTw&46(Y<X}?wWAxw!AlJ2sZmug_fL*j>e$+@@99{ZGiP6Yj*n<nrDDYwDwa^$f*F*?Vz7FkeX>2A8!1P{S;Tp44#{ni1q>HoG~U>V?$y#Ye4<%#mLGUU@D>r%h%)1^8YZ4nYP=(AHI%9m(F8goBe+;`SmdS{RMZ9upy2IqT1ftgGd0uF*NYlbuwLWMsBG&~YoM#I5N+hD<C63=T6x?ra=06RKUqqbI0*XDnKKy*;S1d&IS5l`*B1gsbrB77_N!JId(~CH1aPv3Cg}iVV?b<NWlbA<fNc$;!`SR`3jd-6y$CM~ZQKNgg0AglgbV2kpqq~^L(FX(+&f;bGQH+Bn%jPe<R)Z3p(l?M=2x@9c9v8n=dxXSh3>x-{b7q=LPBRiu{lz;w=C$54>5$WX*^0{=^O@^V$PGQ`jDh*tc<$TGflT`k&uPvLMc*-{Ht3WmaXVDl>GriXvJC$ZAV|YO$~kI@x1g;;M5Lu+)lmo)DQO{Q@`WEdUgD%r7!Y8QUFb``&&umePgyr)xHeS9x(TgA`A(cSW3+q@0AtLFJOc;0!29ixZ6Q=?}L$v&pgKMGU9o04w7(&JH?4ieFBP)7BO%4X-%|Bwx8AkBum2UTL^<G8h|Sx<8wNYqy10=mLj<%NZ$VH;t)VWI3Y05iOone9@=C+6<InEU1)ZY1=F#ZZAY0DJ!X%#Q1#ynPC~3WNii=B!Vrn}=3BOyb}7@!C0;wtUTs_bP44DQ1ohO23sfDb!-~m10>4ODk?J1|wD4Phb7Rd}(321qx}C|7$Er)!KXcuw)N|0-O>h(;)^3KaI6vmK&ch1Lt+JKs#LIMnKCXW<#rZ2Nqmx`4Xa>}qH$s090URY86CAa$iab<=d4__{Yx8jTZH#+Q7C;6Fn%VeORe4^&Tu@@bBZZF6hC7q<Y_IiXv*1)Kg!*VHb@9-g85MlG9K>mg%$;)8t3)0=CK2ALaqX5~$m32P+S?&4RmQDohg0NN<~gH$YpNQy){+Y++zGi)=z^Q&Ry`{Wdpv2o<3*&{eI~J1heB@y);}uU(r<!z9RjPyMQ)M)%1iIE$gj!%F$<WWL)ie#5J12c07)ud8QNrhYfjkVgK(Z!D=Z23Se2NF<@Hd-<Uz^fX;CUBD~qYB(}EZf-esGs!O#N55)Ul&716o>JXO@IsGFLIa$;I_Ts)nD-PKY@VwqAx^x%nS+6lHv;=R#Y3>}Xxo4;oTvKn%GmeWuQ>E(%OFO-J1rSz26L6GN&beuB<chb@mFJ-Uy1svtP&M0KWt=T>Kbx%%c@_^49;<RpjD!zyHQ&M;8Xo-coQZnDo8>(5+#a_eDU}EMBeEo^+&pEyk#gK$X20Nip^58M9dy!dp$fllyEl<x{<{TTJsaB?zyWozmn)0Xd*y>nLNkf{|*h-bBwk~KdqN#~1pO@m?NlzMSYeeN9+Bn8WrL}-%!{i?d3{XTuQ1h}4c-|`noaQ=KzP-YOO{*eEHWE`PAwd1klxb9mYZ<d`OK{@Z=-xL~!9%Sp0Frw<0V9ehPZLt<sQu2em`+~l_gc%ptI29DrY2~=oH7TIsVq~P5s3nf-BT?>qQ-9drCK+^Z1tQ9Z%kl=)QXB%4NUt;E>|3}C(|-pL<-vJ5&*@)vej9lGbY(sFh2XFaEl3qrOccsmZYEEAi<<TLks35+C<<KEtSE^;Qx>c@G&(7lgv^_Im!8Kdyx)R=vfUtAryS{KGPMf1V!TY9IdTao;F-Q<?~gt1D9TW2`{tnt>~gP{^w8j?(9~>QaSl~6QUBUXG>mD(I<=}EQYkrYJp}?HN>YIpUd}k2QSEA89mAXReUpA{)c=aKI{|wmX2c6KK!+WOM8MCW`xA5uQ4;)#A#ZAXGOa%QA$`t=iXdk{TF{&ddx0SYsE2o{mK4Q!1ZFZt<&sTJAify5*oHQNJGgbbb?aH)+mxri|1=SQtSi;KCV)V(pYtn*ipjN&m*z(=X6n(Dt^>Byvq6(yCf`F27%9NXo?R@E%R$9@p$ctJc%dSf(n7(mE?gK$;DqXKVs<ZGk9wUK{hOjAq6e+<5JZZWYow0>g5s#F{5aiph&TLn%Fx(Fk|usEo*YTKSnmaN?s<?8_^$!YGQRt!-)3SK&NS}dt~Cmb?os66`;<f*wGwCyBMYEG3xMx^+E&rTB#UX3StGTR}9@Pi=ps#!d`?dK3Yd7oCQth<BT*Hydaz%9PDq<JQnjch#7HQS1>ong|<=%j6aoc(zm{V!@?F)+w;R~85XEr&mNx(zy^&TQH&TFZ;5$%V*WE+@Ew#Ouy&$WrmuM(Jo1`aWw6mmDhgnU6_*jkw`&hZ8w0yKQ6hQ9rCCNmq}|5=GG`D(Yw36ll-I0@7it}SeNtfuJCf;?9}P#3QISXCI0~?Aq2O!!DMcnekR9FW+OZn8Lym{BH9)^}!b&4bmIpv;m^T*wey$sQet%LS^2xxezN+gO4SHtc03cX~=4D0G6&t-}02e3W{C-*HfB}RNU;t`L-j6k`YRRd){fQrM*^!7IhmYqxJ~cWI5-nA>1k0;ev!DNGnT)e$T*_#`qJ&A_N7D5|H>!`nlfP398q9|)S(KZ3tZjvHs&J(2J|vI`1?oeW6xey_B}~B2uP2mW@#N0l0~TTq*v@gKChRIUFqDqcP3j_{)!P7I4$R0fBIQjP(d;62UnkiYTWsNPCT_=qxfkrN5o~~T3PDQQmNi#!f~3EhZ)}ZS<qH`$mNOImSk?6;Lf=9H62SuCg5!tYQzZUFGNOkjIa&rwcd?TW3=h$NM{Ic{8-0gSYdTNzHjqg$zoVJzxL1*xw1i*pckIemUWoFTer<+?OY-by$d5@jZE)a}Jf6BPO*}XdPsHy1G5viZq7wa*4wO7s35Wy@N@eYs{x!qEn#F%8lIgjH!l@TxuH+g+7X6-5`zLnpz!nm&XMkjm<8sedVNZkO3w@&#6OWc3bfEGo#h97{fEV{|s0PlDRjj@cSNg%xa;2isWxO&E5HQb!-e70sh9dDg*^Ax9I8_miuN@fq(4>n?W|fMXBtB$tJlQsp-ms)(4Kl<GW3-Y2qqRKs>s<CE7Ne&xSo-?xVcmV5+jL1|w<ua~#ZH%n3lwbVf>rD4DVp3@aob`jze7A}7Pr9~nr?1ONMT;mdlm#C8`|x4Scws9#x5C?#ry>^uM|dVCq*1olzVzX=Xi=&e0pRZK28Gd+RaX4oO=Qje{U~H_v-7VQfmglc7+h|cuf1WYhqTz6S+cGxZ*f$)`v>lLs!jrWjuSm5&e7~uFffOv3e0#&1lWL5=!(zmg)_hD;u<^=3QtV1GAqc;LIZfRU^O4Y5eRK-Y#Y~k6inP!D`YUjmx?@qQ7CpeLkjNph4>d#8xKk2BHl`Ar#RW?gzuWPAS*MF=$iSNJ5p#RE@qSehvP*Jy4!bQKUenw51{Pxxnb+`vAh58BAwsSew9*n2ZTm%UaIY7gWC5P(+zXX8?+6q5L<#)KgjqZyS~v{`$a4jO>|oBjWiglWl+w^hb;_8{1!)P}mEXK4}S}`6L-%UCigpoVx0$+)ob|$5ez=hfl;l{z{WK1O5c=Y9G$nj*n{ZX2n-k9PzP7+{pbvK{RAjcQPgL_%m6Bxl6c#jwI5ogc_kH2fQ4T7(IzRu@?RO8#up^P01`4r&c7AN`OJN{+l;O7E{$lRSrxW>BY{0CTfb$5eRs8RJawkBC4O|Lb^f&*r{{oP7gKMxx>O(n(tJjaKTf;F7IS+Y_IfDAUT<r9egcVbN)20!!eHXi@U|AGEmasum~dAZXmmnwYsqX;7zuMVh|Ck24i@5HYQ~D+VTu{Wwx9nJ)1LkXG({Jn*|bmV|;Or(e7)<5Dt160Ea1Y%mDtpA!x8cV?=$Sqd|WI#bph@30;vllCa__kmbYp@WqgEBUL2{auj9v=ThtDuHMhI=A$`?=~5)CmzL=KI>#w(N#A%Xl^Vg|>rWW*XUBgc3%db#z4D8IhpKlQ-l870XdZfW*9t`h4>iRY;K!N<vgiT1@{qhV@X>nyCJF$;*XN?$*Fs4~UWzu^J?ONC;@)4$Ye!<xVK+dBp{1ICD_H+-i<&k5iQ;>Ni3hD3g8QjR!e#EI)=*TKeG&-PX*D7(3sm|wf)5fE{}f@gKOGDu57Zoo6!PJ7*l$CN#`1o@3t))vI6X+xxvhOz`ZsD|&}^pN%TpkBN@;V8z|O1ri!aGL8QvRA23uV!IdsY>&i0swI#*~iP2-Qm{O9d2jcesnS>RX6(4jpsE?P2Xucro}ACi*Ckq9%bA-k?!%ZB3HL??*|b>|Z(=rvTm>M^up6>H3IsE8=6XDEcjFP_53c>I{HZI}SXHW-GAM0%%1g+kLZ#vF+y`n|AxZVp+LfOnbGJFei^0!G@a2fZmNKd)MFnr8U~{1I%efO1M5Gqjl7bH<xQUJxCR8o542N+6Umt^jQdUE+TE*N*0;oWdLD7^@v3{Y!@`LGIW#AzA&93IG_U%^+0$U2k(qB5{8;##RJK^CoPpVO{vUjn9SIHXqN%0Ti(-qO82dvfJoWY{<gL15f?ddhKwMz49iz%|q;@t!=FXY;Y^m_aBXZg64OelC|o6{9%hi``OoNMR$mf|MnB{HG-zUO3h(YECKC?c?n}O=c!FWU_5-f%lg`IfH5ljD1-LA8TnIlE)uh8M@B!SRdY_A)Y#R4QWfusFmc#~StM#~s(tp4#u{OW{&W2PLy-7F8huB$i5Nw<8weg`VN`cOMpd#^JID#NP$e!DHEVncJkB_D!&HTR>H#wEs~SLRQa~$Rm_%unarpz+dmeEAG||q%Lvs*B6s5T2GBAe*Zpfw#A&$KNL&uC<&sbVX&916cA=m>Qmf_FZkte6QmNeo*uAG->9U27h=VKS)t#b3M*RzTZEMxWKZdSlH_<u<#GY4TtgMq_lk_Giyu$IUJBSy{uhEz2Iggi-(W^J#;NxvIXhI&lRn!cD&Y#VwoAfZ?b>pyVsb%EZXy~ns07dk=US6Qj=*pQ=mv#76)q!2P4mr=DAqa4#ccS$hulPX~gBGor`$M?5#uF^0Oq}Eq7gi}c!L`0JG1D&=);5m0sWZd6XV#`&!UU)Nf1uap!zGZMwH6pEhyW(wSQiS&qG1Os^WL@b7_WToad{cUCS@DnUN#5S71mMO?ZJ44O1%5;@MOvEhK<2{}d!2_0Bv+7L*4hKu6CX!a?D079DSKs2yE4WOmr<lb%pNsJ_Ma;mh3V1fIwrE=2(FkmG&^9#^F+EZqQRi6Vu0b@ehY)NKF_4Rst74FHv=6K1v<=iw^@?k#I|QcrnxDxHHuEUewu(Ho12MN8Axed(1nsdQd+v!g_TYu*XOj{D`2{GE#>6dt=(_}guq0igi+USBaYVdE_FytG!8T~$$=WX+X7<V3d;L=gwH}ih&pkc#d9+1vn=p=X%DTMSFZgDsZkriC#^hOK8Uxq_M`*;ah2a~Q53D+SVG2C8J#286aSaC^iaykIft_q2&j^uy!WujsAkyKSo);R^qsNvIRK4d4{>rw&U%bvF216}YF@b-Pxccc4VGCI@GFe+#8tANcraDPZ9^}&^8rj3{=ydP4go{JL)`nLpnKFv9b3n0ch)Ka6IXVg(rft(?ghKu#H3*vQUoLr5i#O85(bXLOj<AM*1dF^-2vaUzyRuR8L6?hxhpPRCO&gfK$*HZ`v{7M9!neADi?t>%@3A!VcXIF8x}Z>VA&aMB$y49vU`K;?l86~6d(CXVHeePeigfBM{oF9k&Vh#K5czpY3QAyhCU4^B8x8&UlfO$sq$y*j|+C)#UCu$pZl_5KE1{w$jn~(#+*_S7+7-GWD1o78yyg#D(+C`Rq+Zry|Ddcj3*lq9}BHTr~f$0JS&pH94L4S37{x2J!q193UzFDN^taP)zk1eTYX&8AJoo~(`<_e6%dGj>USXg1*ouw3GE{#7EQiV()#&=5JgA<<BS{i(StP%t9q&srwqTk+&RC2I_O)?x`OtyAUnxr`i|sCkZnNva4+%GDBfMXXKQ%yej~aZ?9bex;Ty%%p4Ju$n&mHxIBj&Vyc+DBwY??yZr$Ql*7e{i-R{dmr;X2gGLDblS$#49o6Xd@28jdA3u^@U#h4-6WA(0EvB+a+6yD-iiov{drxe0wPaeX-P0t^Vj3>K!{<gQ`m1ff<1HyW>&h4*-go16f*7@GXvXSH0uLeeC*GjRKSGOtnC&Be~txI^C*9q$S?&-d+p@qP&6EiDPK$4wV-q*!_sQ2sc#&P~SzBfwPDX_e==_)EqWf!$@Oy||UkECRq{}2<kq*ptGaPUNW!|?FHfvNo9;JM@92?wvyfR{{VgJ)H>;=u-w=*tbBc9r5Yk{e#DA%w5VQR|Qh_>s%3JqK^u{C1HPvY<sk=x$^Vuljj|7hZ3D7oIL^dh3o9fEO9+VX=J|9-TIHDU`Jf&vSO+wRe9Do`6pBf@dLqMk*X=%H^Zy8d)*}xvl*-CFjhW%iv`=M1X|(p(Dil5qrt%d>)A|g}C`j-Reol++OxyhxdUE9?3>J)e?KBbF4Ky*hY9&wBm`S%s}UcWn2kN2e#`VJpGUBhLaE;ecPjkjrf6ciMRgZr?dW7SEl%8r4g7Y!tM$PkI~V!Vka8)%FQGJ5|u1$we?Jd7raa)IrB#`{gBKj`^m4;6AX7l0s4hwKuaT}D4RGH-P}UUoLMZSW#V;)@?;oBo_(K4hS0aQuh%Gge&d7vH)Hx({5pi|2E(XoqTC%bYbhjv*%ZXl%qta%Ro$aULE0?yPdAW5B30gc@<T#iEDSPzg0ID~9uRgVKF6gksyiqsjp8h_p;3|S>0)XIP-HPY`|bva(v~S1pM-Q7Pv=bG)%NXtdVDV5-ZDQ~kQpfyTs~h(j5}MmM0Xy=So7W1sMnL2B+3!;r+5{pXORu`0(o)TT|6T6r?7^!zeg?jWg7NnZbZh8?;i<9<prDlqm!NtLk$|@<Q{?+1t*9S+~M+kaJc^9N@|{OEQ+jhcThq|KMQ#HDbz>U$=9EPy-}c|d?B}R;6ao$^09J>X?e&4K{jZw*uYLHR58Ac%~+twpHp*}v4+)jc#Op5YXBymr&}>K@^~y3aOLqt{yyjeI}3nQ_ygrXviOv;SVN@L!|CG^x|vWoh8QM}o8Gcz**6Kc38Sm3B2Xvg4zV|4%qUsOy&MJu3WL|+&YuVQyJ*anFtiR$GdpuEYzIqfbRhzrg-q;=6Pzfr6AaDbG5Z1fQYSeC1pX*=HJuTi&6?ogF(H%P)=#G2%^PB3$PZ;lPB)5?m8z?PyS+Z{awdJ<<Hb!s^lKQ6-}+!dq{PbDYkOMCp0Y0^CDEM&g=b1e59z1${8u7yJHFIyA9TPx+WGJKolU!y5mF78CPoFGY4-y&#s_%9;H;T!taFECz_rR~M2k7P&Da}P^lTXnR#i$+#$lCnM6KSiZaJ)RDjIE^@G-7rT<HgOZ)-4ctW`o0>rmWwwpxv;Mpw1tPIfXw(nMt}tNVHDS-43PPZK;C*|_w2%cU+;b;cnW&21ud8EYFTLByIAKwelCvlBh=>V?Rs*UKE+Ul-b&@!V95fcq9hroZo>S@4G9VBIVnO)K28a6_Z~T*0i2Svj%y^Pnn-WOQ$-S73bilp~5#AMVue8FcYSEu-kD`9(Tk={AH^yc%hU8N>(>=1SW2i8dUN=FCZ1%Ih`!LPd}MVvVHLD|<;C!&ioEJDlN8xp@?u2(XYffQ#5fxHZGOlcf%J&zz*pG-l~tbo3Pof77h8RI_`nlg!!kUaai0um&H%(FeV2gk48u0b0~RxvX{mb(Q+N+9qFJ{rbb(2^W|$Ch(BpDutM*I16V^B>yp5XbaN-ohy_is4Y47?}NO99<WzqK0t|{C(!m-9bN+E>{f0?`MSTw35oFniP=}&jqeJ&JwKU=D$WQW4E0Y~k?OE)@gTy(yMB7x=dcK(e#HxXA*1~{@uBtAhkKc5{mA|5)Yfr}TqfgEM4{y%k<-yKv&4Iq&mS!2O^~lU_wx|Evtr<Qsej>HRK|crRjqsiKNu0hBM5mO12nF9u%6{^EedOoy+Twd#q78=Nr{F*7w#{M@b<SuJt<L*ZG<cMtP>BO<?W_nGE;M=fiM8z7Xbg`#g(r+c$(c|TMeM&Uldg-GA&AeIKtZ_x(N?h^6>?pV1CTs7899}VV_o?Doh1c^E|+po$HZOAm5HI>}G1v>{vOSjxv6~_$LpBA3ey(08$r~D(x>T&H2l6MsTxk2#(NOJf^*YV7pPRhlHqBY-rtN$g7QopvY94o(i0l?&zcd|L|DLJ)|QoU8TZsR1~8ZhVv@VJ@A~rYJ+ZniL;@RVwKn8Rql%Z_~`0UIJOdPU!~)C`*dVsE$}mtmEgs1r`K}B#!S5bKxW?E+FE*X@uc_{PL#u}eW9me8H1|y(C4W%0L$wnQmf$;rZ_Vf#rq58x6uQJF>r~YVaRbtT2?ct6CNTv&=`uu69sLq4Q{cP+5RSV`;-1_VcmFtnGoK(n^aIXK3Ydod5^X#AB$*y2X?d}LfNvvmT?qYhIIht7aSrtRb;%rVy8qBYcbEHglov3{rQtJiNEkEV%)z2LH}tIb(D}=yAaz>&cg;`atJjvPxaEVBtQ_|Bx#^ZRPGrg2x;MN#ST=D2aki$qnRgg=>?%I|2B$vN#l;a-MYer4^iM#qc&f|uAwy&&D0l|eWG(gGnOKl-`&~X6>VT5qv@Gv0E^xsdJUFku&26?tDJ6tZD0stAzf(v4?mkOG+M&DCmxxThzn2jLgC>Yd>Mf#CxUP>H-#*;63_A;bLN6p!^eYGV=ht$y`0U;3ySSUHIm6fRB7YlO@uA2<Wv2}FRj=X;bp|QWavFW9q_q>%59msV;wrGQWWYbS6$e!P0=f&*n6JSw8-T`cSR}w6gkBY#?NM&=FvqH;<gId7`S@U2MRi}{SKiQT>2UOvk2BH7SWE?a(9r#I%p_-jz5E^C$5g)dwg|G0;hRw*$1I^FHpQmB;SNn-MTTnW>jHCy=xX#O+!*LS#S%`)X!kUd2SU|w^(5HycezX5I+tkqd4e9-61V@>OktDCqX^3e<<;%;n=5FP}_D8<{4z2hF3#lG&px^gQrCwK#a0Zw7?tF9p^?4<VA-#CTHpr!q&6+qbz;F#1=K*Ix%U6>@^l}bl!!mu+T^KjMbEgqVZxy7G4$qbIB^>2=dY{wH+;?%V=FmSzt7bZUN>4-pETkJ$ur1Nx0S2p7BVuMfJEviY^7=PS7EBem%T61Ei_T9h1I=zr@jf_vM^OFP`Prv{@|ovwp<TBnc1~qb4Cw0dO><pLwvoclKy+F-YjT8UGmBG2<-woOo~TJX3X(pYm~kn}}l;>;~OH1lvNs+S&o)$YAX*pugto#MYk2LK3mY5Fo=J?aKE9XbvYuY0Q2_o+3Nn9%piu&G44ng+#oscPi424W`xJy<1t`@Oxvdc&VA^=x1VgsQYQ|stA27M)_F(zx9!|lBwoX<zq^Du1sz2#%d1{Kz79ZTjrRujd3UH7(S@cRz5^iHbr-4{<U7Ab#*2ix`nl3UfPXx#uD@WZFdYBL82BvMsN5b&wpah{^9SEC<dh1Lh>w>^-+is3Ll&f;EO|5*2Ij`Ms|MoMvNC&iq;^kI5HqJ2VWOtAVVFepM=tgv75{~Uxr7eJqoTEFoi+0PA};qJ&s4~Mjv|4Wo5&Psg9s)GJ;D|e{PYE1*OIk!T8+L(%MW0n}r4=_k}B<!DYM)rz_4dCR*8l=)B6e06IV(*Vr{chzCVm!t|H{y<e_v_D~ZsiMzv0b(nH+1JXEjt+N;|GK-i$MBlMS9HnNl;2aLp=6~u76Ft7R5Wd{tX#Xzcr;jZV&634J4z@y0?R|M8rY3+0X0}lv22k&1rXWIJPpvu%HOh9oZ->+7QoxA9IxC6>Dx0Q+Gd0%bePy_LoD*6C+JBzQK>b1bQ`fJ6Zc@0Ac$F!%99)b^OUz%m(-m*8p&kvBw3(2q7627#0t7<pAP;Sz0$CgsrZ$e_W%9cERZhhkFRH$7VOI<VlDIeDTO}IT4dTL#(_diZmzBfJLok|&Qsq(cjhAMUBL+0q)y9m14pR}j_hCIZNg2lU=OnRq(ds-ULN5<5eZ0HwN_<Gm?D~lzdlB}CFJ5iOE|Eb4gk=E}lQD;TNarVX0Pc`zwTI4*&Xar3%TUG3#`_WqcraCp`*|(YgJaV-jer=fctzHEC#Iv7A4=I7g?+IffDS!}1E83J)C{D$%b`Y5cm#FcuQ6GKm&!R6^UZQKW_rf)^F5MMuJeMuE-k)CD;Kxmr11)kQn|6~+1IoiHg;^$<;rfZC%8v}#MhV6HS(JRF}JxxrjMna#z{nU$Zi!MN=|y+VEKpnS>8(y9e6|1&F(D8>FXNWB?};zwp{`PF?T+W2F9~-56N1&r$tRoFBdWfcr!!E7Wgr$_Zc0l!O&k170?qYvAO4CBnzs)4@)-DsqpE?mJUbuc)3pX#f;4ih?iMg#$&86Fzp)-Vpk4pXxO_AbkOckLBfg5;2)4Pp=XbZQ;~RZ6774v2o#jZ!K(cqVSVA^IIY&l|BJIBL`;f_{<Z&uBwt{hSoD7fLl#$HW&u#XUJCi6BxYWs{NFKUG#XUk4AV7V$W1n>`4GX}!KG=+$ck6geissHD$9_+;bIAiq0V#W*;7YI4Up{L(d429*ojZy#R;x8h|2UYbi&}9u`3#6I_Uyc?1Fsi9)3E!x4wRrHi+{W4fU8}S&85Mlr3L~NVn)BeehV!1G|ILXZ=o@XoVQ?R}bF-bI}7{LmhkgJo2#e<%b|Uk`~GwKFxZ|kfeoU!HPID%!=vGb18NtzKDIiZ8(Pe6L|1+4IVz0Wz-VKg09ne;pGw0pB(PrGac8~cWL_QMAyY?%gLRfJcR}v{BKkVY~iNnX3KHW6B&9WxpNp3`hcclBc=RfV6n9aUEu+EoQMm*0`Gi&r8Z`^y_8lNR^LFrMl@VHcVPlOgnm-GNOEfRhWmG%VIv*tNVg(fn_<$+Myt4TADw~p@NA46U1u80vk@PnWy?3WKX<vb2iPce*5WazjmAg^s|}SJpUf28DT24obaMug<7KHC57R3X#unfV?CSstrIRR44x&NyRDK!{>&oH8hX~}fq?{t_7bJdB#UPTpMXRI|e)KG}kh@hXB_2XyudI;@>yE<e->;HkMm}5wUZF)QGP+%6zQ>Y~qd{ekAn7h{p7p~?*jkK_Yy9OMv?Y(RFX1+r-2bJG<z=ku0oeH{AoO}u+OX|@XcW%P1V*NV(xL`vG{Ced>=S&U*&d6bg7)Y_CTdDmYhp@hMkS#FH&3W|+?1tQC(Twf<RYJuD>#1_waq&I@Zlxm0T)XoSW4O}b=CTN11nL_5CdW+WHbvI$=Q?*R-1<&yK?V{Y-TIoc*El?z4dMTX;5uMyUk-#*0>FeW6+Xh%N9|OYjZr{r!0}z5a|2s(Nd5EaKfJS4psw^!ruvONMzGD9x1fnuIaMgaw&ov5J)1m_Yx@5x2d{Z9|s422nC4hj26EMtR}c|;qp)Z`dic@o9t-NwfA<*)6sk&p(d4Fuzx5K)BmGfwE<?~ofqYva5YAeb0j($k%81?Fq4jtG$yWA0tcMu8`Aaloe>l=kf+CT=)_ne?k_f!KMm)L2AEZP{yxD>U^X-GaWB>sAz<#DUZOA9Yk-6c|KV#LH*^wvDJG?7LQ$e2l6FJTFa@k<h|#O~ibC4YaFVZ?8Xf)4d(iMxF#(SN*v%(BmZ3JF90p<1#@+l~aJVPt(^3!UyFD&6utwRZ7P7CAyekWp9ZKuizoH)8{8a>UM}|-*_jgBZ6M1Wj9y;!3YnlV#ji4-ld0vY5*^*P6>^5`(G>qWpOcYFjUMiQNk^e+OK4P>kcJUZ4L}O&Qxte~<L#A!V*jRk?1f&CqUL<L!&2)eOC_+Oge<ibjw0UYYkI2WHD7NVef|=9rzjQK3PaAl{GFm%&mub^_lW4lY^@Hlw;>RQ3nUkF76oWf{LJ9-{>uw;(5IHwLKTT@xMjB&wx4In{jG)+6v7B2xeX-7$JD!K{S<cO|J`(^Q79O8LahClO`<GZlCMeQ;eA_`7##=8{syeGm2e>XTjE4bp1CsN4Z>IXyV-itok;Yh`2Q{i|O04JI1&a)T6%cCq{|eqG%}t%ocRj>#tFHY(5Q9(lpKpBV!k63{g6ihHWUV#)zHUT<SF1BlV+^5$SKVNl6;~5iuEV&J4})nM$|?DdjE<(i6kd7W^DM5hmX~=We3gO(%O$Bt&W!1O2-2+jZvq_ydj^FC?S3Y@pu={!W3p;(UCpA|CuBazo%oQ$*%GtQ<1O5dN#n!s=L7UI0Apc~=>R8zi*9Rx*YDhnHwVNp)%fyFkcJDdxCt&)Hx{ztIq}``^+G@|T5V$r{{<asB$3x<#F#CSA_7uvRu(lw2`klLS9R!w<tsV60KG>RNIh+X{@KB(3V0ph5Suf!M0<qfz*6PKF($^j;i9<kl%xuRNuG&?#;qF~?kp2)r{)kZy+IZUq8l{6ba?ufaj1GGL!Kx48g-Qu1G^vq;2e=^cTSoC&DAQ~T+NE!l(-5!Ul`D;;=bWTIz97|%tEMBTkWfddnmMt(jZ4Iw)F=X8^b2Mmqc9dXUVJDXg9zh%UO_$%B;j!&HRBI91L8d-@>PcJsvB+2TeB?;yNgtQn0V^j>||uv?_Lh<Q^>iPc~}EV#(nmM?qg0ogA8@_uM+{Oe`hWJR0)jC-V`>D<0J;eNNQYG8e1xfH634m}dtUEP_12Lk?DDQ}dBa$Y<4F-apeNbX49P{R9wMf-Vxln66#pu3~1*j|nG=#RWj)gycWs7yDXzNQixQ^KOC?-_!<_exS#__X6WF(BzcUvM6qmfO;^6m5KgNZbhpU)?I_~FYdOqglBc%F)}S(Qj5<`y8!2UbH)tiJVz$-uXpU6jaUtIb22Pj;?GJ0LOpyx^M#wc53F}k*s8#J%+Uxs3WE6F8w)n5NnuCcYJsopO+mv6)n8!@Q~~|vC{#d!X7L{I9ij!Cib9K&n2Mm20fD-p5(Lm57D=*P@T*@&8FDB`UT?IzX`__GC34(@tG*BNPQ(r>L3_h{N+WD$Ub+)SghZ?q3^&lYY<P0_a;Tecl?%aES_4I}S-W^l{oPi*ID=Mk{MVx%3rLf9m`3(Ant-8ZJDuBU{lZTX2ssdLkWUwqa>mGYW)(o9vuqC=ZU0k|i-6aN|G6(?d_PBu&NUzb0bj>Dpa@+2S*i^T`xe)?h&oWzOv1q=Au+&=RuXf1$(58&Z=cGnJs7Ic1(*aT-=ONshSAVSCBjM&v6|~UAaQOj5}+}T+TUoB%h_^Y66sST^XshYhfp1xLZ8N5u*@o)VQYfXq=^d{=nbO|ktJ=e$?L&HG!HElvxozRkGM*UE)^9N`d$JQhU0`Z>bkwkDamnj{r?Djg?!MXBZuG1FNJHMi40oD7<=24M%40mJU69_fv{RDy#yB4kQC5oNA`P4x#)AQo4y)MujgRX6p@C4!->3+1iAy4HVIZ6q0j@?2DbM#Q=!A`M3J<gMIHPcloLj7Y`%bc?+>Zc*zk0-5lqdXD@HXEP#*SS5MtZ=WZ29A#g&XJPq@D0E%SIIxPBczx2BH2X>>1pkeK2HBAUTzlW58zUX0u8G}!Ei<sLKrs9VF29OjYaz$~nH*KW0nsZNH=8dLO+Xsg!TU*`tew};-OxHv^Qk}fp!J}$gDo2o8AHnP|pDqoJfh-@g%TvBWo%54o^Rjpmr_e+3p278P;--u_{?^jV-d~>jS)txZ`u@-XUWykuAZ3tC6@hcW1>KjCa8G(En7a#Cd7u6tL<U*_>IDBsxSsIB2?v)2fYg+t|b{BaEiclFkkRmJn39U!6C|1bqjIq-??RL4Uf?mR%`ebcIv~F6kH|!zWNcj3zkBPt_P&s!KE@BwQ8%>%2X6uqnJZ!gT@kJ#uVe4(YEQi%wMV4ejh_YUWMp_#5Fz?zSNz|61L*reGiP8Q{RXRP^zMg`uE)h38_b<B0;fz~>CsB&mN*ixst)nj2S+Jyml}2HPfpDgY$R-r{4>CXEDWXI`Hk`;UqrtZ$%i7`*0G;lcDF9{OE6YT9;mmMPA_ITjP!JJ}+CQ}m;1=YuNNRh<pmI9HT&=f1GW;7oJk)BT*dD;kRryrJ92}NPQ2E_eMwAUl<%Kh5Nc04<Z8B-q5bwqQ<IpT$T&#ARe3$|uCFCW^y;a8}&<ww7{@<xG<ZohK=%&KA&>whfJP4NxQEO6vq53;Y2I;BO+G=3y?P(?sf<wUI2)JV?v|cy{(W2I8p+aJf0)CxI1m|^G&nlBv(Jymv0R4L)o5>A&zN9NVO@ej`;UO1Q6hkQAjLdYH5=YyDM9CyeIOdjCpRE)?>MoZh$GQgNuE~zIN5bI7<2LZDg&eI4V{5S7uPlTjsuv;>C#)f_a=R_nAc=1c0a05-)YB>3mHytjNU}4|=FN~zM+tK9wJbUqVS?eWBJ-dvV}5xgojW39pTyvK@O6`HP^;9ziJO|JKwy}r9|&0hV!ufR1EV@VENS0H?Ig@!p-CHQU41)W?$IP^f<5%Cel>0h8iv8M&mG_Q+`u3DjIr2#vN%0<JkA+LF!5WCm$eucD~*1O(FBWh{8K%_3By_wq36fvbhCNREBB0${w(_-@UcaGSB7ojkjp_H*!n=f;+tQ8oL#@uzu8UK0(#tSay-}ejIr%lUI&&Y>6uA%0lQ3X8fae5CROu@a;fI#uw(`MNa;BpC5to_taitXCX8jz@p4rt=0bc<*KzI%-<b}*y6tvhF7y<_OxHBd-QFP-kr=qpYmn<3vw^5=lw468j)zmcDh%DA+E~{SSAef`y_k~yogmEd-xK`xPX!ml9&s@)T8TQv!?ID?2C1b`56#wI0JB&z1Hi$ZkYm(K`cAUEF#j~5YK1YEMf`}>R`-?@)lB9W<EP;;NE{8=!DM5)eLk6swB%|Y3^Q~R|16PQL~g0A|KQ`=-=@1JTPcO0xKYQym!C{N5|Tz-Xdb=hmUGva0N0o{V>2f$G$E;{X`DSuL6-BkJdl+wIFOIwzhfXLZm7r>pmry82>RNKsF}HCFD>0h@)i=i10-aE_7a-Q*3t1zrzjbl))FdfJ&AEpB{`iXc?T_^FR^#PRI**SE}G;R<U3}jW&Cmlff$B<KIOqLflae+xiBkHqkU1my5}Y05JzUn^8H&6Ix_@XICU0|C9~)YF#2P`0WAtGnHnusTOAV)F4|j8>%0g#V~Rl&BFBL_n-SbHoOBaR{>m#|<S$!XQsHB;8D8hoY$8Nmc%TdJC_J@OKBEX<dWj;;dGHW(+=5fBpbR2}?;@o~P04))!YT#jsIXN6DoFIFc&&pqXe+}n54C0o6${XF-~zDP&(@XKsJU_DCj9|*3?_LBRn@aO5e%hm+siH?^zhE1p)*~c$kxG~Nzj1c0ZcaQUvJZ9(qD}qhyZGqd}bzIupPsVN+L#7vDOXg0rHh1m+|h;RM&)dkFh$5c^Oim+pzb*q<l*eKv<1}agBbj$-k<2#yQdTC6Okg#hi9z?x|MMZFLuJBQJN@EJ8P|A9dSST{gf>q{~V^NuWVT=<Yg(lJF~B_ZodUXIKNn=40_!7yCDr=(ia`;FzcEBolFb@x|<ReQ}_Sz8dAMGM9O`P&z^c=q8+$B~cN9O92SFo-4d8<h@A}BKISM2v2lr#0l3d`ie81=yZ6Oeui<$F>lnW6qEk?EhGeg2tNev=vqde21B<Vos18Lf|Ry}13kRlH=rT>u#5w1*5U4H%c|v`!Ia<Onk+wY2J)2{*1+M17_)->@NOfZMm&h0e*cVhu?(EQsC~L5EQluV?7j5&v-a4V>dthcDsE$j&X_2D@VBXWyRKv{o3SzW@DNr2L?Xf*=N^Q8U-h)c%jrO4+=I~pgnd#pmCF*NSh9{tzv^q0o6$7lUHxg&Fg`rMdIWx3@ICV0y7rX&2uL-+i*I(5fDp(H;ez?HmG1%4=FKr)yrWDF4XJ3MY$gSP_%f8XPbAgN?05?yj(`=y*<WrYg*C3w%Q;DapNNT+z9MH*F>K}iL`rU@&S763!f;_mzRQ~1Z1uq~ic)A>6^y*ByBF63u0V9*7AtL`{4yie-;deA7%Qe<Z&wXTL(95i)Fw7|v3~O8(e&g59&hn<D6Z8@CG?imI~9>@s4Ef+@#JD5sK^81=)ka1Zbw2$Ag)6oW`+fplg|scCerA{6XuARU>aBJWjev-XoeFm|6idE8)SsV(PE+E=i-?Q_d`4fgVd$)tQ#DJIqW!2$UmlAhabUr0OPDrJN5GMvtjz`5VmDhCH+WE0iSO)x%y<Kj^xvrrGLRe_c-FYtr})&xhh}_4)}ImI2Znms^<@8TR?J6Q>EcRI-2?#=`EWpPywa}MPC)k78L2X4Fu4$>zD&`31{D01RSu11psApcPh_n0-NmhqD<S0g(Hc=j}##ZQEnVw?v&lA8L2}Ox@UlDO<CZEgp`ZU*BCFP1FPH?@T^78b;nb`B^;+o30o5&#G&HqVMsj(_gqs_9*dUvB2C2ST*CiOL1+Ox&CI!C=jT|VT-aHNA3z`O)qaHLE4IQo=VC?^grdG9gi$_rWK)?0DJCtI(oP7wMF4(pT7R5r$6LO}51aNHl3BJz@Yy#e9>an9+B$b!?d4m8FSw)XUhs!=#t&Q}GRlc>Q$H%Y2XPWkQ=-@$vJW1ZBPVr<>dm<~$C1-XJrH}i9QUqOwsVJv*HN+AAPDg{DgqmtY=P9NE%<tJX{^vwa<VA(=71Cq-`p4_YC6)=$3)QMcCu{VR)z}Cdxqt}FS^97+El^f5)Lu#73onpA%^G~IfO{(1YLf!3nOdK6$DAJyhpj?gZqhsjh7ABJ9WrW3_!wj$I?!ETs^Q?j0{zEB;%0-GUv-><_ciev;#_NrOx&~R-*D0Pag)sJkS*}CcswlZvVXrAs5;aM`)m<V0ki35Q?UBla#0d?l&|+XAU|(F-CF3n7=IxZ|lS%UHC^=jQIf%22Wq~rH4^+b_u)gjn`%)ZJr!@ozbbBFL<`9N2lrT2{1w{R0OBM6-8}}@y@7m{4rmMx@4Za4`wF?=4FVC{gqDCq_zXSxS!Mc>5mJCegPhugfH62^GwdaWfkvhPyqTlmvoWW5@OEHi4S^5?+2^Hv{sW0Qit)kpUtl5hUwOy!178W5<D1`R+zCFt0IB^Jn;)zIk~Ubjo@_@Goe}q4_Y-=34#zn_}QLe)^Efajpc{9H*A+WN+fQTXIK|ggOCckkQ&UdegiQ?#UbRIG+Eh0X2>73VowL(iiz2RoetcDQ8rr%T)P*ikc}JF{vfIKUs!l$v~P&v(r6M$>*_B54ip=nz#Q|sYT7gjV<KjpH@j>r(O6Ec3$_fBfX#=kUQklQD4x54PYHeIO>qhu{8I=(fZzHD2!>?UkC*p?;NVbPG8@>V;+OcJh8eWltkem^qJH2su_l?vU0q7p?7CnT$`tm0%X>ER<Ey6fD-}OtQF;=aVE+Y$*CW)(-)&S8`9t~$a~BIHs!qtB!6TpWU%a@2a8jobb0AhN4Fn364w1c$$(_Qb_$}x9>)KZO3{5$m=v}S-c^t;X%wUkPnAHhnz!{c6Ik1b9(N!bOii>8^D!HpWn4B#Ia6JhybtZ8mz)OoAK^Uyg;_=AM*jiZ|K?o?B^8glL`HUHAMrAn`A8<Ut@YAkVv;I)3<G@XtM)d8m=_&llEhkdDj@y{?`@STNF}IXE!JQx(DA?c$Bp02KoWI-0kGPirE6t<|{mLKkiX|;1gRc3x?}2=d__8Jd0HlrHa%PNoB@yxv;d|Y|XV#XVhXUDi!lqQ&m%2ioeelu$H(8L7@~!w}e|Ur>m&i>2A5e_S10OM1)}|tX`NIgy%C}q@*)=W2BUOrsryY;NzdGbn4X>WJPw~7Cy@90Alk7G_^BJm$ZUHe2`B%WMhuzQgL0>no3bHj`?G}A2Oiq^Cx!w#-AZZLm0_Z!5&Kd(T2+e5A`=x-b1Yt@b*y;s2MaAd7F$-wB=}_`Ix?ivE;ANvW0CqL!Iy3Zv(V`T0;1q=LJ;$)boNA6nMf8O;V-T(xCdHOB-^18*pL$R%Yls)2MQbx8B+rYaoR=!wYgZ<msthvyh%~)>`Tsnd4+!6Ogeu0}NO7iL`!x#U2~Y339xMu(#h%TruKOB6<bfimqS$UgfktUR#5YIXbE252qZMl^iBYD!__)eeq{37oCT@%|Jo%rwl<iZ%a3%Gy16owixq=jw3%=b*=~Dlo6>8-3au3C>On%{P&W0MYL17O0)Li}qAJ8F3eKVAL3Eobz7Mjx{NqLtbQd<xGRwPJNcE2_+X!kl;BQ`+|wHBy2%o4vD)EG6R^I?l3FA(fM5^*BibhO<<pUzSM48jF(-!^hC`-+Ye)fDxYpjTqxjP%+=N+*IW^M3;kTH~;oruMH`eE8ihf<)P+6+bSBUAa4Pb+k2(ZpIBD+{*>7MF)A46wDvnqH6_Cg4-Ao0?bz8^dPJerxGJ?yZ{j}PN%&02_r`+O!<P}=60o^+DD!b&@O0kG71{!_)AZoZ|~(Ij{aKq-?$Iep#1q+@ao0;vr7xOkVa{*hC?p*s5j|8yglw+IB^OC#{j93Wvx-8I!KARAcdTSA(t)LZDcNSepqjqpFke+aRA3+w|D74Xsn(GX+=roxK<?noUP;+;hY01)g@maVN_x{#4eb`@^kQ*wzh_)4ViVwk_6EDw+jnU`*8zMN;^b5J+#=T76~u&YV=C2!CcyIfTwzP5RtM$Dcg>Q$994M7Jp)3$?%>k_~S3IZt_N1gThFbBT%eC4K~^$%p1}zVJ%c0b1AH4aUYgM{Vx|}TvS~~2kPY8&yb?T#EXRe2$5|=#?x=D=I?oI1L!nCNi^I?`yGF7?XS*;jyA5Y9d&zhE+|PcG}}30H+tqiDaLH&TU~FHSVji&WPh~B=*b&vrjv&ofebt3INi_s#AZsix87xX7t9S!Jbc4w(|QhjjIylk`Wzk4eCr@~0j<V9r*Ek!J~<fbBohy(vU^_QC5!yDI%Ifh8P7!nwD$P043#RojphkewHp_!-v^wHhdgB3SG;!AW_*B&1atz?4p~Qwc%TnuUI3~J1~Iw-E4Y5nuW+)pxB6bLFmaFIr(nQ&P?g04zcWdD7Cb>OU1U1L!t;0Hfi1PF5VXAqh*Cw@dldjFIA+ahzGeBZ!r~bMYqO(n38fx%YHWztjU3LB+Que?oSD1^K&zuj0rA3zM;eKCVgayl(U)Dx22u(Gdzv%pj0Kd+wb+h4w^`<VVxMwFWT+R0W-b5#",501906),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",20421},{"Region",55303},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88430},{"Mix",23637},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13306},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local at={x=a.x,y=a.y,z=a.z,yaw=a.yaw}
flow:take(a)
street.seize(at,obj,pick)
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
local function try(a)for _=1,12 do L.step(1/60,a,false)end local rest=(L.stage-1)*90/L.q.stages local st=L.stage local br=L.broken for _=1,120 do L.step(1/60,a,true)if L.over or L.stage~=st or L.strain or L.broken~=br then break end end t+=.87 local f=(L.turn-rest)/(90/L.q.stages)for _=1,9 do if not L.over then L.step(1/60,a,false)end end t+=.15 return f,L.over~=nil or L.stage~=st end
local done=false for a=-75,75,25 do local f,ok=try(a)if ok then done=true break end if f>free then best,free=a,f end if free>.35 and f<free then break end end
if not done and not L.over then local step=12 while step>=2 and not L.over do local moved=false for _,d in ipairs({step,-step})do local a=math.clamp(best+d+(rnd:NextNumber()-.5)*2,-90,90)local f,ok=try(a)if ok then moved=true step=0 break end if f>free+.01 then best,free=a,f moved=true break end end if not moved then step/=2 end end end
end
if L.over=="open"then won+=1 sum+=t end picks+=L.broken worst=math.max(worst,t)end
report("LOCK83 level",level,"opened",won/2 .."%","seconds",string.format("%.0f",sum/math.max(1,won)),"picks broken",picks/200,"longest",math.floor(worst))assert(won>=120,"too hard")end
local P_ local function stand(skip)for i,p in ipairs(flow:bays())do if p~=skip then onFoot(Vector3.new(p.x+5,3.2,p.z))player:SetAttribute("Wanted",0)flow.fill=flow.time+9 frames(30)wait_(1.2)if p.car then local o=p.car.PrimaryPart:FindFirstChild("Hijack")return p,o end end if i>24 then break end end end
local p1,bay=stand()assert(p1 and bay,"no parked car to open")local obj=p1.car report("LOCK83 car",obj:GetAttribute("Kit"),"prompt",bay.Enabled,bay.ActionText,bay.ObjectText,"bays",#flow:bays())
assert(bay.Enabled,"prompt is off")
flow.onPick_=flow.onPick flow.onPick=function(p,o)P_=p flow.onPick_(p,o)end bay:InputHoldBegin()task.wait(.7)bay:InputHoldEnd()frames(4)
report("LOCK83 opened by the prompt",G.lock.game~=nil)
if not G.lock.game then flow:pickFor(obj)frames(3)end 
local g=G.lock.game assert(g,"no lock on the screen")report("LOCK83 level",g.L.q.name,"gui",pg:FindFirstChild("NYDLock")~=nil,"menu",street.menu)
for _,s in ipairs({{844,390},{1180,820},{390,844}})do VIEW=Vector2.new(s[1],s[2])g.place()local a,b=g.turnButton.AbsolutePosition,g.turnButton.AbsoluteSize local c_,d=g.lock.AbsolutePosition,g.lock.AbsoluteSize report("LOCK83 screen",s[1],s[2],string.format("button %.0f %.0f %.0f lock %.0f %.0f %.0f",a.X,a.Y,b.X,c_.X,c_.Y,d.X))end VIEW=Vector2.new(1180,820)
local cars0=index for _=1,400 do if not G.lock.game then break end g.want=g.L.goal if math.abs(g.L.pick-g.L.goal)<2 then g.force=true g.hold=true else g.force=false end G.lock.tick(1/30)end frames(6)wait_(1)
report("LOCK83 stolen",Motors[index].name,Motors[index].id,"on foot",street.on,"stars",player:GetAttribute("Wanted"),"hot",G.life and G.life.hot~=nil,"bay empty",P_ and P_.car==nil,"menu",street.menu)
assert(not G.lock.game and Motors[index].id and(player:GetAttribute("Wanted")or 0)==0,"not quiet")
local p2,o2=stand(p1)assert(p2 and o2,"no second car")flow:pickFor(p2.car)g=G.lock.game assert(g,"no second lock")for _=1,900 do if not G.lock.game then break end g.want=g.L.goal>0 and -88 or 88 g.force=math.abs(g.L.pick-g.want)<2 g.hold=g.force and true or nil G.lock.tick(1/30)end frames(12)wait_(1.2)
report("LOCK83 alarm: broken",g.L.broken,"stars",player:GetAttribute("Wanted"),"hoots",p2.hoot~=nil,"blinks",p2.blink~=nil)assert(g.L.over=="lost"and(player:GetAttribute("Wanted")or 0)>=1 and p2.hoot,"no alarm")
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
