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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpp38^0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCOg60othG9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtpU#g=>eKV5)5<eINiIq?I$WOPO>-tUThyWr{tcanC`nT<)*%wy$*NGx7>|pnlmo*sI01Gjs%s<V<FMJoK9xFP>j>1i*-ELkyXc9b<G7bTdr+^OshntQ`uN3Sc%X&bdI-It*XXqLB#p`=eO#`1<Tb`r@S^X+xn-UjB@t$wLNd+HoGgtw^y}p8ZL$}a+UQl`}#&|vX&f1@k3a+X<N|A;+YUwCA-n+u4h^`)0-4i#rn*i%splL&8sTYcwy3IJLGoU#VCgp_0_d$CYPyZu?6R^5K-}npq%s<7thQ$y2&slg0a<kw%)J0#)RK#XLGq0M#AzrHN}>%iro30C$$_~nH!FB<F-rx!_h-4JS@5r)h<h<Im%q+xxQG9JEs373bt5@B+1{q=J#Jfq5NWWiEYUg`6u$)r0Ug7&tJU0R=)Mt;JkZ{TU<}G*w4rn9~EdV&rZJPm&hE|F{iCL9L>vKWVssW_bjoZ78VK1$D}y*Lu3}vnFK}RLbK7l;=c`bsOy|{@p1cg@R%cO8k;uD<*jrqie1@wiVpv&bIr>*Y@7iOAF?%(kdTZj5GE||BBJZENI)JED+L${h>7r8G+sO&%FCKIQY%VZ{glPKOhiW1MB2QpsS*-`frO1ONnJ=r%ABW*2$B&cGFp>GWmJ)vkVZ`8<3w|5LDC+@fsAMs1(b<R9v5?L8Rz6!jab#$7*(TewqU40I@0Qx2#G#A%9s_ZgCNjSs^Y;;CnSXsLuireid!WkiDB&up;m>kj*gBL6);RJDkYf964(K$_{ZOstHMzohBOvZg``-N&{_;T*y&6q)-sT~HqizMBsJG$A?&S?5K?osm-VQ&Y0<I3=cDRaB@_>(Qb2*pL@yK+E5+L4)Sr@Ivs`!S-CXx~>weQ_tu9}4X74e+YqoU4x|>y|D+M=fsMZoCiD<RU{oUN<$}~4EY~kZ#w>!g4vz%n>*i}Gb^={m3o0^P09)3=}Ze#vsmxGDvZ<i-r_H&pSsHQTiGZ(JWejL}#b?U~KWpf-RUu-nLtkj2Frq)Q~=X{9-<K1=U8%~Df`x;laoa=gKd(6?-=)N~?<CU(3k+*DwN&3~uW7|<)=hw>z(<gDOr#oHy$Si$h0=t~*n1+;4TK+!OY<s3DiJ>rePNDfub2U6&$dzI>Wt<>9FrIiO#<7-&nkI@FT5Xax_ClSwSa@I|o(J9H6U9nQBqYzm;ROS53&torQh<Vp9}<ua4~9_e&*{TJV^cN3Ag#~@ITrg^pUHWEP&|}n;@PYgtSXLa(moyR)4>6nd^$S$>0p2ZgmJLX#KAc5!|)@SP}Z(vt?F}P#AE~-Rih6L_Ke9>&u%O!OmV8)?miwJR4E$Q1o<$rJrQ|~ka(~WNy3%SnYPxFZ>AXH-G=^>sfVe{nENW0wxr10jo--5_>!M1DABZ!`d*u@XZci!*m|7~+q*3v{w(&2i7ib@{O334XLnx99yBqwwwtwzXGLV`iilFzi!p(gg^gIW%A`aHLlvURlTlI8kgPlz6`~N&M}$$q0S_J^0Rj!ym%W>*5hRpE2%+({-BGQM5=iU;X1XnzYWz=~**{<*Pz|I|f^<SjJGXPPZrb@F6qqE!1rGeg=fsH*6P)k8)|j*TWBPiNdUV;`HeLtvF@XdU03VnTfe7hrspeF(_wLiU%AITi2o^jbQJ~n~x=Cq#!P`^Rl9u98xYcPo)nEuPz$*+6o>4`qojlVAh=A5We5fo?1qF!pVO1Y2A&n_D3aL<Z2vMzU#?G<#|EoQZ6{=Y*CX(y!Ue~$ISLNs5?$Nz#->0hXznx}tRZfr*92^UfWWJDVHj>kj!QdeIh16EU;AGHXK!(Rn`Pa4m_RhV1>*s#c)qVA~f6rB0|3AiXeABKKTm3EXsyBze+ufEi(rY#-x;lr8jfRbf3?B&ar|Yj>)jOG;<9v@_ecxw)uY2YvwW_VzJ?p;KUjEH+()ByXde!lBd^|uF*x(U*0B3{b7_T8UWQ>de3ebRo(ZFOf2FPG&s6e5rJrkREwe_{WHeAlv*Ur7m=KS$%w)dJb*M09lUgyZ&@5<=j@;QfYbMZIR8mrEPMK%~aDr=b~uiqmSr14MKH_Q-oTd_~AJ{W~{#-_tXhK7d314xcZ@suzb1867}hzuG8z+hx>GzzFhA+oYG{FG>^7Wi2Su*%{?ViKz;ixQfYR3{dYs)^L3Pf3-Zg%e2Hm{2Ait*R#O3Zumx*-8!=l7<Y@1q>J(K1dxn877nsDj-lXz!gSBCX>Z6@qq1x*z`=<-u4@MQZRV9(MrdD$gQ=u=&FyeY&lcSgSB1nO%5$=<T3L2OUuT#u$XXM5d(olA|}EDVjwn=I-4&Llg3hf?uPMTB8>O<3X#IBbX5$EScISf^H2aF9FfUGVu?r~hxz0K1Ze^eS=S>kh8?tiks-U;Wp;mRt^O%g1_7Y}F)|08`(C;*xX{v`@6NSx&j7y3g+|^V=zS4ID#)Dj>n`9DA%Sv=vdwe1pP_7Ke~07zNq(VSdk6gQZd>rsuCNDX(W;OOFe4QrvuF}yx!dOR4NUXV=}ykFDG4UuJH2lxS5@~fDZ4a2pwRbJpMWHJs>?eaw3xk6k?NG6uy{FVcIjO2To?-1tG~?Q1sqwG0^&dP6Ia3xPgwcut$2Hl#+ttJtNA;%sJU2*z0<Id_5mNfOSp#TYmeN0R7<@&mr)8*%{-##FJjr-3O4ZhBEvwrHDA3GM{&AMSKdLwN60G}Cc2-QjDgR+(NwHJ!20fww`w+MLIsoD+v+>hq^eZ)N&LymR5)FL@HJo2kKJ(skU0`|^(D2Ss?->9S<$)j(K|Ypvvo;xP@U80$#n>Vqw9M=#q<^c-Rh>Rt{D^Yz-t@j8CRf78XUYm5CRGpk^BjoZ#x4^QTiBgqyh6i2!v88y$sL7qIrkpQE~xm;0;30hzYml3Wm{;I#AFJ%hnNh)C_^WsNp2Fs_wy~#GSVq<VbS_0CV9J<4;^L5J(4@-vL#ck2Hd~5hRI{V|(9XY;LmUv+ZW@bg5oc_$r_#y4nEN2`1ydGZY)}3H`T7Nv->4kX$BUdrvHsY6LivV2<46##PGWv$6%^t2oP(_<(C&X@gENl$CiZKk)8GRCxDq=)>Gvsn!qC#-wSzL_EG(u5rcM`OR#yYpViT1ux`A{D!{mo0<~#Ml;F+^*AKS@9;vIYy#cg@B#zPcn&LHe6IYIi)_KLQ`XbnMm7T$c$3V&gEF<Yw5Msa(Y~4ss2dTrO^lCGGVjtr^;HBZ@YQ}X=;h=U5q!92;vt`+{TNM8jVlFh1Ep`FfmEI7Cf|X;2Pq**_>0s=ji(Mmy^g|?q(&8mi+EeZlR)K4mxf4$l~cQZDFHMmTnG~f^8l~*-ObFw8Pb?@LqZ>5g0dCRJP6tT%1JB<+3_<5;mGGh42Am0^BWT~@>Ti!t!29Yo$$eH^8uBNO|z!&l9q@Y8oo5~_r4!DSR*>UDm2Fb<Ek{CNH<#LCOKt$vTa$NmYb&j9SodXsE^>^K6=pjp`TVB!1Y*eUS7v2^=RU|YQT*O3F5>*1XwvQa#rqLBNkhTTU;~^qgbT<N3L;3y0)HinSQznx?^{`TISNicIdbxtnXhnuzRKWO`MhwyvL1uggbm-<iJJ>JN7SnZ6yiCh1+4ayDF>3iK0cyS^P6P?YVVCgQguTMSGF%f-{S(GCS0eMvqH1_BY8cXo)N!K}nfp;7y{Yv9^`v5@)PBb<*7L%3^k>GL|JVxL|>4HXA*5MSAmQ8S+ye4wdaG_H2lHZTKyWP<}yv|M^@3W~c<jKH8?LV2mdIO1=`+Ey%Z!7R-d5t9d6;lhp~-T2#?ZeAv44Y|JvlJlDaVP?aLGZcdf*g^FU@a8##;wcv#l%hVFt%5IY;pq^3j9_avO$W(+3K`cn!nS6GFCtXV$%qlmtNb-u&!Cp+ouE_orTv6Ks+E~yJKtZ(e5XUi83x{W2JxKX<u?E5x63T?SAd(k5FzU?ay~nlra*#+fR#}ul%Tw~VP3Uk)Fwd)Z6s|0j{sT+~@EGrP4*L*b$8j3{0;ho+7SKqvK*%6}?30gd2u2<NP@Dx^@L4H}Wr>WpTF*Sv8GaO2H6Z!zQx8hZ<N6d9q6MW;L3PtEHCqgO%S7N-bTwm)e5!|K3e|h;{+zT!<gH3b4JpOay3yJy7)l)mLVMgU5RNuSfB%|AU<&YCdfx3a$L?j2PTLwsp@!%&(&;NWv6`O9UfD1ORJN>g1V#MLXmQ$Z@QkjosM!A>1SPR%+>O<X^5(Gw5F{fO2_vzClx~9*O#n{=Y`GU;BBT@W9T9m-he;Xb*e0o`Wx#dQLfR#kS1-TiuZG}T{k&=hgr>5~9r%Z#R%J6?=Cn@Kxh(e~@S4bMm5I6{vgaeG{`!jWh!Pa$?AU2EW`5(aiNgL=Mu5V<G<xZVFq~fx`Aq7Mc@faI?(MC40Fxt&S(eH?w>E`x@HK8TSyuO{iMJ=5sIw_Iwu#H0T-f8Dq{o#YX_gK^$JLPSBEU6UHh1yFh9m8Emv>1yPqN|lNDQKO{$TL9#ff#PBS!<PC;)S!m;BcM(^Ks)%*CE}#1J6i|B+KUz#o?G=HX<89Z-4cU&htPl<q-(-EsYsLC!`lM{<9Z&bQF2T9_<bXXE8Mp@tZof+9Yf7rD`>PDig<sW1hd3du4^*50a9*bSF*F^>v~DnK_L8$%H+mbOQr{}TJLhTiI}EXOP*FYc1ttGo<&#a3#_Z6!$>gjsErz|qjoAJl_bY&1O|-i<~UY*!yz+vS1)FY?Ao-<d8TPM0ldl7NVihr%N@&hz}2wQCA6SF~z+*J~>6mlD8-{k^A>qOOu&M!#Ezcut2gX1+QitmzZEYH9^bP>EODtseN69rEAaVol5O&!}JAaip;carFv!kKqfxOPbra=%P|adz#iI=-4ak+5SkLNN=Nn-qC6`%t_FW2${3u2^wCMhYiFB!K!#ud@y1w>m6}JovYW*<jhP)%I?jrAEdjzz@W`DTapYq%aGgn#K=wF`5gRcpEN!Cmim90Eyj08ykaz@nrI21-QUf(tlm$XVh=iOKRlwv!o1l5tYPW(ViC%vl1m?tX&>s%JS$?5?TpX^jOhK5L1JCu>wI|Y;Mb*P^}WqrYgE^VQDOiax_f&t1-}#su7s((JiQ3%d8hpK4xn^GI=DemeU}BmwB6XX`CJ*c@9Qdz!Mn6d_m^084_-A%D?trN31+6L5@PY`djUp|e?njicnFNA%C+gNcdYfxF)9Vpjgt%B`o%LHQDXa8v?p;n9yP$8fiu6*m(B(NpNK!k4$^6n1++<`zXY11tdhQKEt&RF(!77^sF&Rr*c!D|aAA|fauf%gDqS>vBZuU*2DI?kb3NtuoI{BYSvv1a^xbO~4G+<Np$6FJQ#C9wpHw3qfD@830YakXfy|o4Sh4Q@^JvG5g(d`-#_6bmy%1NfV&^|t@u_r#3yimTg<90{<sHZ|p{iXN*|BAI@9)c=)4;viM;DZfnGsirb%6#uE1M2}2?z6H-QBqCSyCO~nwI3*_ubNzEM$`0Re+bK$9K7@b{h@c--l2Iyu3oOCA*hNR$;BN_W(q&bBSI3a^DLQ;iChmablQfH%__GjiSt`0tlkco7%`Q0Q~LS5<T+TVSvNhn)`nMVti8dshz{P*_#!K^{k%hZ?68YiB$O8y(RY9y{6U}(@(b(WS<m0d{d5@nM|NGsq#!@6|g5>nX!vA#a2JV1WabX6^$4&6C*yqk}b3IX#2stJ>V8~7<)v~Cj}_@(4a8kTMiBlr1*MC_*W&y1zNlfkV=4+XwO;7xPdsR!i*=gZbwkue(G`uw~t*JI(eukxn8?#z-(CX5dSqGuPH|IU_k9twXx(*yhq82RC(XwyX(|#P1-J5yElN@7^)zg5;T=2vtc{7m@EUpVFXysxbB!Mi*C(88sRdDt*InTKs1{rOCDU`K#~F`RWD@2fb;Wv>ZIV*zY05w0G`XAXsQwQG~!as4)GD%UHhj5YH8ldW&?uLa+r>>mJ>T#1NVpgUBFSX#wyU~W2CupISg=g8v?zOgj1%ZSL4^N*<?y%D4W;F&YvSkgAH<gRFI;=Vr+F@9BrP}%h(t_aCTLucxCe=CTAAzJF-dUZ*ItvTkrt#yD~U&2hvb@RRkLMHm*_@C%n>urKtcAa;3eiues94>8$GYgX_wf-BhThdtA8Oe~2L4!*pA*xEK+L$LUIt+)FhMh4K)JD2gPA1hY$rf&xrIYwGG3<5=TAr#{vR<y!GK2GFiEyjA*noP@gPhK-L?iI(mgfRp6yy)o6wA@qh`)fK?@{fSCLl|Ye7#qFk9M1T{Mefm%fM0~$U$>dfT)4#6?_6Pw!61KPp9$v+oA~$rau}=3EhNKsGk}H9)26gHZ1+^_=0#u01?|mjJww9yQIQq#ETvw7(3HmV;R=W?oboSa;f$6lHL|Bh&$?{lmCM0RP=ir~L4$N_6vde>3hn-^`+?B<#_G;F|F>y>W9E%Gv%HS9V6gS}5li4wF$UWAu#~j7fbRP4~ddw*1Yg5rBoe+4gdS$X$bxY1vNrsFIaU4P{(stI^+U%{>KJ!UCb}o!tTQ5}2+tnTy^ura-OvmqC=I~)tF3+dyMx%c?PRZkYN~75gt&;ks5IHpqx(MbtMfgx*$=J!iT_}60@#(bd@q6t5A!A-U+|I}<qtOcKewimER}3SZxrACk%thFRqGXGrTzJ?I1D-Y7Bs<OYKgPhWxY#g*g@ALo*X*&C5rS4ypVB3u#!#9<P~+GInrSP;&i;@5`r!i&)s;IMvQ`AZw7tBwcW<+^<xh<fJy8_(l_&kG&ewBG$WQ{1*ToLA(<<8?NpDlU6%9tLy|+lS&i6MG{cvCdi3e+9xAmwO>@-gq$Fuv#n&!CEeEB*mSwer32CwZOubVX*z_ngL;>o-1H0FysFl-u9`mXXqAw>59evLpuL<4vVw!li?{VEIl_;xTyA+#J<Ego|anYL;t4y`nLh^y!1!b7HQ{wG7mw#2RxKV;wytooI3Z6?%2mnsX4M%O>!0z_g89WMKZf09Zqb~14@o31N`#g+?%+tAj~MP)k81Aj#dEAcAMy#f&rIkZwY9j79eA<d=9E)qg_O+cWsqJFbT%$|q>l3LA`ixs(rY$YCe60G3A;8paq3^)bKW`mtpKw*H5fXPOHD5!5FS77tpt6Ai^j{{GPvLGvKh4g)05!Ec1#rNoKambH=_>(s`O_QBfE+)&q8L9AxT`Z+IeNh5T&BpvgxYWqsfl-WY8oWqS0H0nIhooYF!xfi0UI)Wf*XIpy05&8g%#`vzDum*KbmJw0#MWF<G_t9xVh7LNWMRKNOup^rOiNitDHA4sItIZQL4vaxd`QZzK{z0~*BkmZEovU}q`Vd6Iaz06-`Aot{fj^LU`D|jYtn4|SrwCLrRefVu9R4EGqQIgO^9%mKR!UXmTpce>c3GW!cE|JW^LKcfbGjVYwb$icXmae`lPul!dY;)?RjHX1}F6gX?P(^iw|Tetd3TkkZs7!n<bvOSxB$J^47;mT)7K26PfQ0mGr--tuUBA6}Ii2wdC`OSZC!2-@rFy(>INe%{UQIMcG@JZ*m0dJWCQT;K^d;0o?m6!EYdE4yS6Hr_M>>NA!>}g4Wx&^}>RFC@em>Za&Inw*cX;^oK%q#=*l!oG8}bDDJP4c^(F{+A35uVmoC^<4%6zJIUa8c6zz*s;<})$*CGZ>MdvrdSRfP(^CG@6>$IG;?m-8Up+t$+9ABHv@=BTDgTbmZ_>@K29&^0!M&f+A48_1%J2~pq1-(d73ChvIbtRyAWw_4@l0pXt@mMRgKh6k{37rkmK*b|;?3xPJx%4aPQYfzmFu$3Pe2v^<5_s#9RyeOTSqn^xgrMBcYu~dDk7VYF?`tp+<ga;i`0+MWbw#>{WCNBcM|xxk%KXg(n&FP$!yAY!GxcJ{|{E*>K;LYd0%b=soJ~BKI9Di8n_W6UO%wo)~gxEewTllPnPfzv}$(jXOqt9mf(R7ycb>tbt;wUnBwScyEvKQy2;s72e49s&CzNiXpvJ50hRfAI82S_1TZ%`#!(vNW3wcKY(Wi*x`Gc}1~-lkf<&n}64oBB;P<vRX!&H*Adf14OQg&RwQ48v&?`Cjq+M@V`fflsOwW5vQq&`MSFf+<(J$2jSr?!~XsJ7xg61HIwb}dnv3hP&J)k}!oG%LXrQWw4UxSymoAR-5Sw{$9JJK)mjZbg%-0HeZHrUHm2ra~sFPpK;tr0GPXV74Td!qRQ2qI8&mr&yFDM>WZLJC#UYe&JfB36WLyhQs|=t-Ve=0ut{!?JiiS88zeYX2B|?L~zOzRtwf4Cn#wIZP|rY-J3DehaFZmmMKs#L3i_{Xf7{1n}Vo;hn1yM+Gk<Tg*_V+aW5)#4KATUeaY0qFw{D-xq*^kmxWO-OsM<AM;5nnk@o_L;Qs&vv9-p;u-U)lL5dOu0jAs^_3KEf(Nn-wV=YTf2SZe=WG(Alfs(=nPV1JNCF#WzZ^is(Vy^0VaS)<j6P0dDDvX$n&mT)&2V!UW`#ME^2YjsRqV!;g6!&>V+)f@<z|{f;|E1nb`9&McBj8!e_VQ_q(j3|B9^qxQVw}OBlS}Deg7{av=K#uCsQ93BUqEhL#>3I@gY_HQz7DaSX=3Dl22LLY-9V9wUh%2f5AT8OirR&QQKAOQU%D4NV!z@ty)<~YvBAykXU<&;nIJXa?P-1BPUW!2sfjFZK(}h4Vv@b$%*cv2gOh3(}~g8bb;v5$(lx`SbT-NR=o&lRK=1i4&&v~-w&@Fs7?c0^XUUZ7J_9(Ei39=hq;8rfxduP@mv7Msw|wupP&U^kxh@5rg(4W(PLQwy^2C%JZ#9MB>F1rqWtBgtoi?v(BqPHWy7>6?r};!-pbX;&<vdS9;mvmWFp4FLpx5WeJn}>4*8ND{~Mi#AOMh&w8czvEvv!5Ph#etHQnx1Tc>OILUC2+2#EcBkyg{QMlO<K0y?q|E5mEiH?^p9^MV;<xopwu(%^rU!Dt4gROXQPH+e4vH#QTXBe-ft)5{E_gf^$>#NZ@&*U=YVnU-yGG0}CL#`@CI@~M@`=rB>W8?8<cR~0Me8J(E3)9>PwGoc!Cy4s!6Ih;)kuhJsS%Fd%M6-lLIFX+k^phj}3lF443)>*H$A87vLoP`$!Rwe>-o8ddr<<>JKn^CWXT{pNQD!kRs_t0xzEPgte<vFH8wjK-X@&exm`#_T-8-8;YZ!P5L&tK@NU>;BWm+?grH2fMTW+mu=a>HsuDK?><E00{wcrSb2xh(rMk7a5`prQd)5dO-N!64-`-w|p+ns0Dg#5%?2^EWlb+I<o|sSeq?^h15{FD5lwA&-WFaT8=lrJjsE%Tr!4LEOPS_+?=$+i3{*%!Ip0?(3Dz1!3-qgHg4wW~VP~CSd8Wkoq@$(DWY4?XpDC{A=R&+fQ^>UPXKrRw4kXkx8WzzAFsaB@rf@5eqLEXa!7a4FfDU=sH%^A+S(}3&lFtm9Zwc13buF692bNs_iz;nbX%DsUR{>DvyOchrLtnH6bxZ(lG-P6Dk{kH0{IIyicI&LrfWpjOKR>n|h6Hu3EDhJGc5ftH;7_prd1Q6_KXPJ%u?jg0Y%XrMAs7_psrAabrB}$6rc~H~J)8r*ewBCgNn#e$~OQ$^R-L0kAnhqbP=REyh2H>HClU7hu#|;Ois~hh_m+ZwS8kPl5qlsS9m!#_7n#+!?JOhQze^qkXi0kEDc*%K@t!i!rIM4jvTzw1agNwUrP<vdf&WF*yI>qDjG`(zVtgTj09gYQFHnfJQG$VFa`)q?O`qPHT3ayM+s4a!kz`Yo7v9A^BS((MlK7OoQ1JV`3Kk3ZhcFJ?1=wXx7F2R(+9+pL#R)0u#>FFqDcTcysl%Qm0G@K?S{S!b#=iYR^a29!f*sH1X+)=6fxemLedBR_>l~9e3QkE;N>%VDqOrf39^UpTh^aIv8OAjmje5K=z;zu!KYjkBhkK59Z7*uFY&CKcFv|Q`7(U=w<s1evaDXChs!^WXJ-29IzJ~4{MAcqq7$xCAnd=pPO%86)rVOc}GR~|AmtZIwwG;X4@KKo?2CrBVkka>?nbmLtWqD<YSfq#h{uLd=CFuopViFU;!vJGER*65R+qnWcR8i{xK#l-JMY&6mDS=Rf0k*)CHX?&^Hi<yh+w9Sz(APhrAd0-HmAPfjX+)Gu*?ib5Y}3@biGd03QqW7pP`ovnR%gVVgMGBCzVtN0!*4tuEUepIW7OZ1EIifZ8%b`v;w3w?edCP}Eh@u?K=O5&Ds->fnQ<w0{`XYrkx_rlpRdKy+H2JAKT*1cr;ZQc{zAZB_}du!A+<H4{0}u1h-D{-zWh)&;^|>+oSilO>}8sACnTbPdZyt}EC{BE{bioe1@@055@WJ}Fw$z@p6HRddH{ZFZiiEUFMB9xzW5HQvcSgtY&d2B9@L`?NQhMumiJyf}|WNG4%1!Om~3N9~oDww6HecpK3G{(w55!oOA{!0|(_AL5Pt#B3xq52`i4v#0R+j5ct!{jg52>uQ)E>1ATw*u;5xIrrYO*J_)eLl0|R!-wD;Gx^ERo1R9SFv{$0_3`<DDl2a^JAO&`stDk?{Q~PFKf@9~8I4(SX%+@rA6QZJV#&Czbunmb*y0ZrM3i4#{iJ6aQ*H`1HHpEpU+27RxLd_f-wB>^2=-oDs|Me_t|fUdGD1?b%-qVD{D)R`@|^2w>%5%+5JU!dJO&W%at>ihlo~DMY+OjGl=-%;EQ*l|kKKwJZyqAGee&H$o8TVy0E4<c+{&>^(J{u6VPIN?5=Pmjs+Vb?xXtXQ|Ims|Bt#H~$o$A6E6{~v4Jzx+E{|vo+{4AVBl8X*h7>VU&YW)2U4^S{kHP4&jv}Y3??RDuq7Oxn!?Qb+R|ks=S8AQd?K49DrvE4jcW;)07KY9E_+_wPyQT7o9_LK&VNbojCxk}mdL(e7TT7sJ*NDb_^+!<>fZZbTkn28l1>sNWsck9!8xG#nHI<lYY}Plv53$RQtDtWUhbW-FLa+pQ!#T};VXBUc^>#6*Z;Ev7k{0;nJ)n#Ha-4_$t4Xl$nTg-;6p7H+R+5VeXl#Bs?AV~JJzK#8+|&iF(kJ)l!;sP)36uq0*(O32@ldD$dvBpK5mTlVB%Dq_uwn4$c+xX2`EJVp;I`eiah0dnsS_lZ4?0+ouyw?ol64n5w@+V4GO6s9{>h^P5ewA<xh67{Q9OFirGSe$gdau&{Npi3y(gDwoyk=W%E&*>>DLg}1AW&v$o+2Xvy_EG*j(2%>#q%)!QINOG74z!k5p1C+S!+=y^}XkT$4sp#%>pIK1&PJ*0*U#U0EO3e>Y6`tBTJ>Mq}@_7n9n9vr${M?eqEI$xIcBQinE3FF*EZkU|a-*z762J0Ww5S)P@${j=E?h3AD!jWy^q#2ZCA8<aB*ujkcwywccArm<NGUVw^IP!dH~Z}`?RNx<hHq^7S&-o}6~fYjN6{i{#+L*?-?iIdwZL<x+WR5i>b?UpBaA2!QTP+sH=)z@XJuI|dWd}yRJE!u(GNIPsAO3+lzKsm^A`f+p*IQKd(-MOR23Zt;v+N|)gpX0`?!1Fab*R<pAC?=GyB<o0Eod2iGY^wU;hd3}y7^+f`u=b17EZ`ZvFV4E3-n4K1eg=aY0QOzA7@aTI{+}q|x>P1Pn3?p6LG?B|iQO%3RDL{L%Y7oUAdQpz)O{kun$d8>SDsJMy4YQnTffcGr!&R*dLJ|kb%j|h9IVK(LNI)ujLaoCjLSE0(wyg`HjQH(VfvQ7FB0l_bkPF9<_{p5hAySJR@t@9>s{8a&2<k&UDO*=yB;U7`%EEwe(MiaRTv6d@aQ!|S6cq7*D6uo7p%8+n?h-UBgw}eI;<?z08~oeTTn~!u>;oJXDD@;fIe0_&FJMN(s#X9P%Y0=m%EeVHp{HuwLJe}TTEOk(>+$bX@kTiOpmxbF3!CoGXNiksR`b#b@htlTZ!A`#&64NZJvXUpnr|`YU@G;05SG}vQ<xA2CcYfwi{O}+-{Sz766kzszn8Pg0sJ6uZZ8Hk#kWCor_A!(8@1-M%#F?1owis4q~xzZG6VIGgzK<Vx{&8{ln~Ci08v?PaVciB4v<uQ6QJ>yx--B_5A_PXhmlwu!0_>8^ov(rvPqZ)uzY9t0xyYEjUA^YLIkboG0=pIwlSqr6;~h`#VgIMm#;4zTG*O#ve)OZ2UT&>SfH-)R;s9?%iQbaAxRhFBp0?hfcqoaqDa0DQEBMd7DE$%sm7bG{$8VXIK}D8xgGyqam&jub5C>O!&n``AO=BhSAfBeoz)470CaX2eJf&SPl4VhO%Zvm_J&~Adv?$LhiXtHMSZWFJadia3>=*DBg?e*{#ij<m|0gArp%Yr8pJwb6NGYXll&g1+ko0<B>bB$!avt0y7NTOa{1pGrodb6A8sy7q{YL#c@YG!a&u!29SDZ7y{J@H@v_f`%D<Nm|94%xC-GaP3+>5!Laa_$oDJmd?4h~uHsy^^oby>jMAp>&Fy5MJZ9Ss_)})qs-I0OG5Vn70DZ842;0PTIYr6HpP_KQO>CigAg~ey=53-1a3UzxOi)66n)1vSvJ%?q5sZELBQYgW2(U{Aug22A9YSZRr;eUV*rMM*#qT<5Jl%^L@AR>iPvSKq80Oho8w=P8<uk@Ge-e-_1`|nXWtI~QgZqBD#sDG^SRqg&hB~+mbrNfa<dNLrI6*QYk@r9rnjNBj^~l=|N_#p3ovPcNgIw^ZCC=fV1qNQMfQHfNY^~it1Df*x!Z(fEKu3h*utF?*u~&5Solue~H9PEg@{Y@6tUV3;6p~B1A!eu!)>4#CJ0oj10AhtQSOcZ!csceNeY>`rY_&}C2~^s(a%G?w_+?Qz!MSM>Lx`&Sc!TGHb3VX(A?(WaSi@02xx3y+gvUbs)We`qf@3{yI{A%bK#E@PsJi6skexf5H}Uf++`wj#@KNehRwtmDKi-5287eIj9wY7gkKH0%$P=5Ttd_JkQH{)$^Hd4nji=)Y38P^k**VvaldjU=?7#Q5ZUPDFfw2R8fht0EZ9fA;*+RTF=bGfgqS~nOF^Q(;G=e#OrnrNpsEaYcJjcxGlGDTNVUHnw!kEEm|3rg1u?Q6tZ;cB_&sUIZcTV45ZUXHoUetuFO6=SsdgW`DkFw?G1s~*>jphS0TrvK!Gr@Pka6^lyE0Hi;2f`L4^28SQ`ykX4b5rkp$zv{b$ned&w*2z7`3TWgy>WqXnA^_zKz3r8P?d@TF^p&B6@4}B0ydq%@liYQnzplCGSjnPD`0T;Lfe3?X=|P{5_GavKbtGj4bG>skLyO|=KCP2p=D73LCFL5g6H6D>%1Q|eFvoVbb8f>leJ|i5x@6=;k#E#i(v|B^K__g*4(N*@7YIgo-`4=d4k9>0XCL4m#PfP#Zf9>RP4hFQ@sLeG1I<Vpb=)El31Oi0A+Q=CQYsZD-MaAbQ-sHET#17lY8iR44A+x+{oIH?xBbHZYC+$yas<?;h?P`cWF_3??s6l2kM`fDUaiHq}HPn;{Utj#3&ociHwW{R-_frk*}QophM005RbGBje5mmOOoTTeiwd4vG~Aa*;p@`s?%MzTdv@%OHrC_uyp=_Y_BdE)fe?KmX-sPKh%^xzlHn7OMqONW$o}{yYF?d0KX-X5Q3$|0a^j+Ctkes&`xIP<)f#}!ZXuN91D@4U4rOKXjwvohHzn7Gh#icHG;>AGPU2_{|DA(CEHTy{9v%a)be#mmNR|5oqjYho;1CNkBUd^0%?@-&7Mx=wXhKZ=-y(hrBZGTR>#l919B54VHn!LLPUaDimcdCVzA*zL~ocLYZq(Mj427axVobsV?dxI<4l_76xMYU3rOs@D-eca#>kX6&~Fm{=74h{7Z}(h{<RSy{!)im0ex1db4qBGLRMygt5s+2pP#spjlXV^S+gisGOSD^H5aFBa8(7Wl9}GPM{Z-zGUw$a+4J#;*z*QLoTAqNC{u~f<yv(G+kxs+z8cCIlP-xl?GXR1pQS&OcJ+`@EYpQmeikcN4~CUH%6X~e8nD8GMeN+8x%*4GkWS^XK)A@$qVnjKv9}xR3X4n09u++AWPr`MR0p_J*Z9kZ4ez}b03++AC>{X&QdJf*-^wBtphZjXn8l=1QS>BJuaq}V?d`nmD}ynHI3F%ps1z#_&1wp|<%y*r+Aw*l*>a2l6wEwih2pAUxLF`3oV(c*G(;={IN}l1Aw_ffNSsd!MWCQXA(pblIo>YFfQ8+QV|oT+3H$4>=xUTv8mN4bsAT;L4C`fmp$@23@w2a>9+8`J<ypRLy7wCm$RGKP`gIeh)4L$4lw$^S4Hs2r{niSEwfF~Y1)ODX8(UE>>OB48qCKL@EE%LiEG5`;_+xZ(mqDQzi!AQF5&iK%tZ%t~4MmY{5c^(*{~#h_d$}|A_fEy=Wu^1{X!)5SJU^XK5v&<pqiffTo*Bx?!bZ<vcr--}P!B<0D#;e7l$$8{ji@fsq`Y}1JL_OqC~OVoQwJ8xq`=B6viqa-C<lP2ig$PIhM(u=g?&9wIJ*E%^3Qa1oA@_~X1<E5)SvLq2})KHMnyEIMFOe9<Utki3ws(2O<XOsOD#<7;T$DMaX4bbTe=G!km-bx=WaQM#+k+TH>k|ICvL=KUj<?=@~%V@u78W&I{pWy1D!%S{kh2St7Y#^o2kfJfd%VxKnVeBe}7!VfT417&4X$jv|At--Nwx$$|?L2MRd%A#WpXx3}XL<r1!Lt^eCrPHViC`qXC%Q2^D4i6W@oNN&$V9_p2=gtmr7d<x}lO#+c+a7(2kjH^>-<>Qjm<`%rCMB2ogowmTQH-4pU#B;jJ3shk1Mtd|w2=|mf3Dg)xb=HZ!rHm7)nwdKKXVF|r|8E3K&=@Kep<p{fQl?m0`caN>a3M!C^hiBn)6QBzEpE7yFPq9zY_Y0~N55UFh0l7^8ZP4FsX0N5Vn>oiB+-B%=S_pQbL&S~4$nle&WSQtSA_*^u(d?aK_U5In3@EAzz6CalHrT&JoX1VBco$R}R^Rn(8JPFcPkr9>sO(`CrN-MK^(R1yxWxX*`ZVz8G|9|1K5f!nrJOO9fo6ngyVO}%TcHX}@OII{a!w=c+NO-h^K($~r|Ki+^d;<%Ld^+A029uG78rP0q_D0wnIMbgoDbeZrJGi@M{`gYgEz0tz%mTDHfTL7iO_uFE<qEipxVb&u3RbZAp&oGn8bbChpR6*gdcMU>48`bclxspMwRVhUY&wZwY0_3@FS668b$7db)={)w@a3L_nx))i9_Ce*5w-8k1X1?5n{bbDf>$ysV=4{79QkEb2#s@^Gq_zCDZW5RGi<htfem50eT6sE&@2JsK;_!U<hO#KWoC#?HrLM(ZcKxTQ)u(+|3>vYh`l66_=0hV2}N6h{fHVLFPhBK0ney16u%^C>C!3G)`Osj9vn_JAm>M)(ueF0Xz}+hXO1=uXk^d$>LC-AiNA0PfIkV{%wok)A-bsv_EFPJdU{oBG#pb27K$Rrh?wjD1VNJvC1;F_q~DzkdiF*y?*_VZH|eyDz1+|6e^C>58$$$18Bf43QR7AMg9Qu88XR496>2{tfv|#V5?c5?0AA#_R{kaF8gTyvo(c*o{e6Nj>?z;#OyX<UYJ}Ufhxd(0h+G-EJ=c`^Khm#_A~@%(~6g@b;;e*r%gSig7VTzAKYD@W;?2SBMWd8E7V^~P|m*22YAl2HWeLI|EK4e;$6t{m}|cLj9ZCNRMd0B7_=6hACS5rDVuJP9TpITX|M5}_6Sgx6~Ez)WWJy~F*L@R*-wi^B7UPg|KZY3sN2EfQ{ti1Q}&)z2wiBwXXgO9X|`g=LVhoT9D81tUBc;tPuPD=-R5`_v{)O%7K1>nBwa94(p&^j-Obvoy$ZqfSh2#lO@W>RYT3d%2$SjO0%57Vxm0tbikv#|KLZYC1^9wrnm5>D=km${00Ao=E54?TCWquf`THZ<{C2c&2PXT*_l3|41ObJ`>j7u-o47Pipj0$hiGjs97JNOpd4*OLb5xcf$kUtR=0-WvapMls6dkqoM{SN8p~wLu_`qZP9*2Dkv}p0`u*)-i!A09hKy|}(Vk`Z8+wE#0)txUEqGjWeI`zWH7+&Kw-xp;22_k^{wF^yg6mr;M1Ly3JG(3q6D=;%uXfAbt=O}KSJ~^BX?9l+qhx8ag5NnD$06-A{z}-0Xl)rigg%hHv%t<Q)3^0I1Oxztbu4IJhlCGMyYVK}6ySd6FQ%WhN+^#~(@!tRdhyYLlV*zCWbpaJl?`Z=NmxuzAE0%wmuFcQ6ukAZ`|8hQrBHWLX&~PRwEHd%ZjL>Dp{$BSXJF|1;fA6Oe678#cDG8d4ukTg=?}eHD>iJj|Bm#9<w4#y7vI_)PQ4G32-tF#p{LQ&n-DhPEolYT=JES7U!9+~~1!y>a!OAy$cg~^v_k7h=YKfpK6Bo`zRJJ5n+@HSGwl7<5Huz2ZeY3jiYg4x-g6if=2Gc}rVk$-3ZPTajscsX#ey4NoWOPRC(KUo1QX+4B-v9bN&*$e)c`M&v(DH*06T`%cOSvCwR(AfL4|cm-*k3{YFU8SR#O$)6&|HdP@VRsiA^dIb?(JHkE(hon8a>U57%@R%E)$o9rZSnhWLXB{f@N5RW<nwv(Msj|%NuO!;OcAV=2pL3KRa&F@AKh!Fs@SzV35HIz$zF-+a_UEqzfGv7bHjxG}2(irEliGvvz9krni0m84KO(k&FtV4~aCgP--I^5Z+g0?mJH(0Uy_(pp8L2>R}IsbQlXI0>h^HF@)Rt@47Ehl|7yjg>{#mPHC<y^>WF+-ka~9+|T|XC08vKEusXLZ76iF3I$RUKG&|#S^YD=qcadNcCP*qCc}|mr|!G0xt$7^81e5TtZ+4Pe(D_ibFMWsiV{5FREB-r3dFjaJcj)I*tI%-``C5=6X|$VKw%)L3MNXhh!SwZsxUpByR$n5ap}M%ix;+u9ib&veN}gP;cLEM_yOAJT%NgDVut<m-B;)L=J<%9b21nNMoCI8C3RUne>GjXU#vKf|CHhDb$00Q52j8~6BL<7B4XMvCv*&3a~*u1tM8Izp`#H{)dU$-P9a7;2ZL2)SmaA9?GIVux;s1XvU-S=$(g9YATkXn6Dz(#c?-L?>*wCC-B<2?zdkd70hNi_B}UbK%5w{!uRd>ZRe9ZUfCB%ZRty$O86GYILqU<yT+fW^)D@w!Yp1IR$fGccO^o1e@0}Fl_<Y315|c5+3r7QiW!m*MFOxtQq+oH~q=IwFyn_%{P8D>i+orr@;-wX4yKhTdlKZj0r%<E<h^XYj&@fM5g;c~Qqma;b3b#j~5a{E>d;;d8!CYRu*PmN9E~GflH}yHxQC6q_D2ygHbk9M59l{i*HWV8MiU=7E{0P^3t||2XjBDL$KgAQ+qN1U2`Y8~)PWHcCr5siSn)#`W1|mw3;Lk4IlPoYa)tFejry>@SU8049N%uC`m0=i7#)+G6_?-G)YR|x-xUdP>MIu6I+H-~rL!#2hBYYIDl(MLBDi}?~1Pw*`b=57slc6h!ivRWX4u#>Xq%xQU1%{!*4Zd`yE{aEGv0BYBOshGlX{FV{U`edCLZW3WEfK1c7+I^WHM-(otetS#WlyL?q-*AXGVFa(r~9&*peX7nUAc*Km(Eom!tM^%shKt!CRS@{jVh6oWtpl0tmZ^cAZtaML{AMHmPs;ca99locIb(Nb|wuDB!{jZ9ynD?08qmNiE75A!P0!NG@6H6EnS$XLump4Xf3N_q#<b}k5kCu6nZd)984D)X;PAWE>s_f(!})X{N(AQnLb)O;PhbXG|9h-#MJNs;G)VpECeJXA}8yl(H@vAlg7v4^k8x@olaH8#KduWaF9692c`fjOj?F0G|Gti;GcBBU?GW0Zh%&yX=Du*(Z@pPLxI)+LXnL|nJ_yYBa6D=0tz6QfWd-E0#+um2Eb$)hRQ6Jk4zuYhXn!>L99-L%?2aGTxd!WM4<-_2PFp+7ZgekBp8_N0wc3rG)OSO@?6q-Xt0r)%4!%F9v&Ve9+~K)Nh}XYL{WJfK%!Bn1JVfz@dyd2LaLBoZ3<h6j4b&ayuIHJoA<U;f8X{32&1uK;!I#Bd`caR!>K+L*mJ={A|=MdaExz<;TlGJTr&5%UEkkqkT9EjPOCY8X|+!)t!A|Z8Zg%5*>C{icRv6FUU)nWTXTE9K6t@sHl2^;`3u5DL17jyRCRml#|*=Kh~cbMu};S|gaZHs00WZ%C>RUJ;xegFRaz?_=0dp9GwG7Z{p01;ZAMO)EzMs7^m-co0_3d9==P>0%=UVxL#FLmiqe9@1tx?u=tq`uZ>XwTNAa_`44}(2?Nj9@XSWw;{~6m2ivBweq8$h)aoU{6kPuKXwW+Iq=NCG3=cDbMt_Fs$7_{Yx8S00k#t@Ps>*+x`^1D6Qch_WYSr#%Q_^mx2#Y1IRFsK+2ubB@eA-XZM(z%H}&0sT*_@daH2IN9)YAtL#=2s|sluXnwWGH$eRni=Zqf<3!*Ax(z+X8aHy071QYODGLWNlHb`BW;tbY5GFHCFO2a~-jeV7<lKe{7QawakTt0tSl`i=n}(u74<-n6JT{j@0@xZy+AWLJ_Oq@W8d)vP}<DvjvC&XI^<Qbdh`e!Ztx71f?-tl%T?iPsIm)7~8>gHDHDfe2m=rF@tURhM<orA{xOm08K-ev0PA?WpHzBhxiI<NswfVM@=@SI{-5vf^tD^MKv+AM+Prg>(?(tl=`jF=AzHM!~FziwIGH$4C>|zM~8INq}z2ynBsb?xN&+OH+w*G2sm2?oKY#%^^iZg{DrBGA@|OzWZ<S9+#0Y(yi!kSeGgMOUHVfJ+KT|gQyZNvV9%GI=S|z`dbxDjk11?9E6`<;hV!__6f}VW-Fo(9Nidapr-(Y>_sUi%bc+-l?mS{J>WW01G^1cNQf~&IFf=mzLaVOf5v$ptwXNgx%}e6q03_sdJAVetR=QZTE%RbiS)3l3q*3XZI++tk8)%do4PpdmfgVR&x83O1vhEQUblxI;9o3O?D<f$onN~fzQ}I#p)S`2B6{^7kpPjROrPIc`hB0VTnj-)ZEO%42V;^E;aZJQ49Q|3*1!@|RqzK?qNeJ+@PH{}rlI2cbu|l8P6W&u$qXAJ+{1jM8i3LOIQjlE}4c|nc_`$8v(hGT6l1sX0Yc4Kph!wCMOHJA(h*^*!5F-Jr#tO*s{`!{`CAhq!&?8foQop9s5zfXID@FSh|IR>W8)C{2;vw?;YU>P(a|0mM#6>g~#3+O0dq}mjFCBpvC{1=i)CRV{yDgjf2h}R!0|+UTZirVP-FQ*z&a*CPPO;P6n!$&M`l%|^z7*0bHUmp{pr3a?S}sFQ4h}HH_@9aMQ;w;LL&q5cO6d<3V~35Z9def>rBTyC6D}*tKC`K#$&O2M_XCL&DOrH*tLTv(y|Jx?s2W0)Ke`k}>swj#@~p3MLGrh+y7g@Do{jt<3aZM>Pu5+gh+0&c#T7Nb>$S=oM;ziOg}tRh*m}3E_rw%~+!Z?&SEfRiNj+7<zkDN)jp|}9n*imApNGs)noDw5?1vvgFI3rlvIfjmm6LSjc7@rrT}O)9aXJ2(ZY;p!?3}MkEHCdC4E|reaihtn1?lZ_*fk7it6Ae;yWa2~Wc1nbF;~ILTqx>xsvw57@?fISa&D3NN7rHe40((GOZUC_$)(l{8(uh60)U-M<i)?9K+wUZ?}^4xXg-Ap9l72!>8!!l-o_D-Vb+(4j#m$T`LrL-Z<YR$LgM`upt&%3giFW+@SYjwmSu4r7?5g%p6tmEG}9&sq-EcfAmd*2(nPO+?RCnq;+AST&M9u!tV6)>^o0!DhN;~J%WQSxY2@XfX(hM|Rl)2Ob}Lu_bD7dS+!kkTzGbgHU*Q9lErhEDFA=McxxAMH%NvJ3-)nJ%GhYP*pv<lPz9N5b#0{H2NYQ?r^O>kVQY(jOGI}a9w#O|mBEu2OuoqhO+G7H}RSQ3zsP5SA1p29oAFl0Fa+3bHv)wM&Hp9^aS9!1zUueM%tED^K^D>jwTUw6I>r<Y$itZO+cBpC(O|O}^!wUTBYC^Qfe3_P^1CXToSwp__4;(dVdsQiL?fev>0TkT%N4P^Dq<+i^l5xp7ZK{t3)E^7~Qjx<V0LSl4!B&plIAoq!ZnjMmCs_BK5lO#6b2~tY+LhcCAbX*wJ(h45Zfh$jK$_vzOf<K(g7xxv{uoFe!;urQV_A?0rn~*1q%nO(E;&33%e70sf0P}z049+x5J|k!%BLzuK-m7tL*M>cxk1<sRY&cBrO)8Ip$j&$#rEsZ$thZF$$4R1Z`AZc{^+3RszW4Fn5mUgEE=o|o6P1O$oo>r4Ic|7Q7ppj6c$%WK{~K7^N2S28NVrU1bkZ~_=Q}4T|K$QT*U#`$+YqjfiNZxgSY<&IQ+`le1(JeIx{j%j6i>mu3Ijw<}F;y8tA%MOKsZvF50ECks`#oq=eX6DDF=lGV0{RDk#w|oEINpQh=%$uA~|CA?`!-t`O}^Dm5zmp5`uV2_U&BF(VqI+PAykF@`uw2vfKagjGuF)e1=yF2GfiF3H`NMww*5g&L#C(4*Srh#zZKz6mJC%5zhiI1#2Eps4Fu7nJ%43#{j!+e?iMutOv*oC=L@Luq9xzLBmqBW9=zFZGyv%v5#H)YRXp2Hah+_P+52(@6Ty*Xs(m)&$5Wn@PJ&okK8g((ykwO%Z`Ko#;#?Qn<*#2^cXtw^>)jH~z)q)S9YQg$s_mZX=iuL!7Od#@o@TurPM2d~a&jt1#*%o#FRP&{q)M$o8;i)mPq83@E;$uyDYcw<~zs7JrCa^cw&No5OmW*v__~JBOt(1y8_BEMjU;STNr_LXFeI^<>0nV$l}Kt&<zRC+G}&dCzgQ|4>VbZ>=3S?v&ZuI4i?0$Ku65PMdxbJI&FszYnG`gfC`SI|l;}777rM*vKd%-_VDj8fUG4UqD%#lyTR!kOn-T*kV#<)ixb)?1SlIHprq6>U*#unW1X1Y^&;|E;l)dHTsi?Y&tP&{Z_<7VYIdSlM<r0F9@MDR5*exl$MK)&&#Xi!M(<w;@HU#K5tG3&vk5?3kiFvleNte85lG2SU*`f{o&5OhJR_I%G^`1n}w~Io}ht^b}G^XzuO*eUjGzE6q5B8Th#o1b=LWi-pUPu+CEsCvzvtqAnF7wL4hwji6ZJm3@xP<BkykRZ(>G%2;gqedyVcyT)bU%@2&=V%3phY2)`l^3wOa^cu;e6S8XGH4Z3$bcF`hHg!6;;?>4;}B<dRCRF%R|u3M)%ihc`1slPE%<h5(#G{AED_=Q>bGFD<$(n6cj-&PTG*%6VI=IAu!mG9i3$Yg-=aT^Nh5k1GT2`YqMxkw2xVXgv#a<)V0`(vFIB2$=t*+<Q%85}qJA0m6P@`D|XCf1p{vO;CS3V2L!LMDBHv>{%&8R%U5TD+a9bUfy`$FXW6l=fLIXC3F16ijUHn3k{ta3A<)Q9n&~CrgwvFNLO7ih1T%H{c`sev-vHYL2!TXhh~dIzcdgIyYu(BTktip20Oc=z9|bvC;<l2832R{@>C+h8ecjzd`)h6#cg?K~Am+udJw8dw#Z`4;~mZxf|Hayr|}-fj{9<M!qu4N8{hcpf2!Y2zNYNZ+$7Z1%!&k8{B4Mjaf&XGRtiJ$9&t_pC;X}Vbs|E0zD>~VxmZX%n2xVF)2vdaXXk*j?j7p#9)%MD4cV|u>}y901eJS^WPqgt7<v_LOCk7e;{hYh{^<}nh<t8m-F^<f1e{P5Sim-*1Hyg$f-M{MCz$p>g~IVkp!4DVFvh?-!?<50_M~ad6DsLq9TUSSPwXXwu;=%x<@i{Saljwi=*JOwSwX3pHPzO#f&+NPaq2V<CGDYu4QxUfy~5mK@wj>FxxHsSo;=x?Pz2RfGHAC|63Khj%Nroz#@Ir34E7oLT=_q<*Gv!P`s(dH{g&O+;R9(^6x^}_42xvhP1$rnj9kD@B7&kS*6>A#uSjeGoQU6t<SQuJCYv@>m85$IF7~)a4<KiGxZ_{hxp!<Y>^;u?W`GAT<V|($@WTR?~xkb`sje#j&zGijFXm2bEM)*bU?&@HP1Derjrwth?rB(Vvqw9wSS~lwgz_n>|8Yb&U~St8~dtgSh*o>8lcfq8@eQ1$U(lV#fMP98PEorhP7c*n3D;ggG_&9RlTx5@DoackXSB6%;qAMsapv`2pE#`irjGLUM|+oSRv`ZNWETuH@T?wKvZ4ptJT8Ne<~6i)Z4k_UbS&6vSG$3aW_}j#}H4RWLvPcKd&EKt(!y*;?*PXEV<@f#vR7d<cu>H9uek##)Oua_(*G2c25`f5je9=Ek000!uG*$Qh&m!QhE@;DNHEy-beuC-WuNf`v>^|eLAI-%NVmIfIVNsBpq6v7I$N|r3L9*lGV}a7g)?QCkZ+Na0&vSW@gt+EldO)HoRdLMx5$rlmVrmDD$-Da8`AWDLg{aY>+jhWfJu;=5o~mdm;0^JPc(05c^~pVOh}S#iza-B2p!~>%!AsLdf_DD{XPfPZV%7AH;M#6-IS1uDX|Cn?wO-1BwJe<NL|Ie=0?PUR{!|7ULDv&$XyL-Ds#jgF~~t1PZ}QLKBA%C5CJhnAX6ObAdKhTJEFpVL96`^OpejlQZ9O)QJpzW&0`L!pO!0=KDRor=xjFl9aE1V-#W>9m_kTf`naOBodq7gwni0=%>)4AdICSKO2nQS=&{Arw|XR)R2ZOe{L0WHtx|B6a-5}X%#Vl)nAvhxj0$&8Xd&x>ku7}?KF49Zw1~~!v#YsdU439&r0PLwR;0`q0t0D%9nEuLC0?*oTiOKJ%ig8xli-BK0z&F0B@IZTPc5olinI#%dq9pOnS;>Wl&J9ZMHtJ6cv`VF7<^O#Ze901qFd_@9uK(b$AfKn|v`Hd5|%NN^N+hdWfB9+ZW}^3wk+~y?oPf2S1LHQM-zfZr-x%t7#dU6ZKkZh=*2dSs2PN1i`&p&kT#5=~y~2%}S(kWAN=9jZwe^c?86m5Vn8lC4^&mF<wI`yr>OL>$jm$;#!2S2~A=FFKT)as|b79NMifnkg&)xCCO%6f#6Y*dNB{5oX1U(oS|3VQ|*7)lasmf$sKMwVC(GCE`|WV9r;jR1=!_MCb2=L=zd;k&St3bK7du}T#HS%ib#5a4`i6@Igjb1h7}aqKphBr=LpMfki~Mz{Eh%?f-jSUnyVG0vmwd(2jvD2wEvi>2*?hKIN4aZby=^vE}@GBJ`%eA0{P&~nJX@}usn4nI{6Y{)s5u0;%pYKuRoFfqj=!tm~MrPZJfnhuB&A3e5r;uhbD;O72OlHLY_Z;>j#R58JC=|U-;NBKp7((O0gvL7e~4O4S8#0HY~7>(gYo|v$2}{s20(#>_1faj#uL+GSn?jftVLDOBCRKxVT9pH<~g^-0gQ2nRQP%&-;n2W=~bb45wDzfXG~8@gN}6F0%gl>92-w!M+B&R1^Cj=fuATw>khEI<8YP=(;uwpQ+vCj6T>Zg_Ub^@CQx$U!kYu0EVjoLl*A%#jEie5J(rx;fi-DAT7M)eY(3UIPQ5W-!u#IrMv^dviba@JKj2de?<W#`74M3^EX4d)MR?4il*P?L)X&ASu^F;hFi-jEw+z=w4?n>XCSr;*PgQJ3BvPm&2`n+B8pXLb$}s<psyYz7+@_|3`DI+m{0{p>#HpAdn16=gv7vJ5?ty%RyD7m#g(~O!U~)qJLPI0-5q?;R#*E7?Ec27d}DT;QMlq?ZQJ=^81aNrkp$oRYBgkfmn1V3#k2zO!Xv*f1u8kXluw7-8_}vlw$5Xdpeim~u{s2j5@Qp~lMk*Y+#hb|;@S=1L0k4%ls-*;Vy#O->m@|iHj93RZC1yj05JiaSct&u8DUvNLM*2%U93$p0)F2#oUn*;5U3_mtMJ@JjXYpP*`W2YydgOC6MCOvtV1LgbMSx#T}9Rb=n~%erU1G$@Tpy;Hg##l+Nz!479fDu<W_~usw=%T#X{A!0-Osy>MGlfwotU9XjJuY3$Cn0`B{%%^rX#{4wppyCU<#Z$Oa$>SG8Nbl<-AjGb6bo0^tJx4AI!&y1RfvFB&uhEXHzTxl0KZD0VapaQ%WPnc|8T5pI$ef&IW6(s$rwqtas&S#gIBEF!$@y3*wE7!x9PZ!JBA_mVz|0H;nX+OHF=9A@7aD}?dt8-|_aiL?^!T$t$6>0sF3%=3~xi`o=*Dz_6I$3r<9g3Ni3S~Qv;SLs(<J-|Yqm<T+0E8gI5kxrQcZ7vP9=w;C^Ab@TgN8ILmWRr6zgeqbKRjxY5Ft2|wRxt<h3xcmb@rMU(fV~8o2VQ5VUt&&I39xK+2@g`&?N$^EME)KYOIBu8cQs~lx+ayK60>ApL|`6n3IxIF@EgcopG6;a`G!l!hImcS)X9cX=&O^k@yYpH6iPxVfu1E5P99(Da1tgqQa5{%lV#Bx3i;TY-D<qo9|=~q^gi~DtK(Z)<`=C}e>Z)1Jc;KDM4Rgm!}BtXYd4W{K1<ciH?6^9=NqOH?6HO};ye6%ACdf{sUzK1rrEK{F|TH0#_+<&?-nCmi>Q|vQW;BsRoiYfeHf!`n$x&Fk>A>ULR?8$7>OFbQTMe9XRzPQjOr&ab5KmvR>5v$di26!GHH)-2@(A<4AV;3k3YvE8WKpkiO(k^*$`jnr5O1;MTe-b_9|Z<(HxHe;#WwLweJ;K;~WHW-2m-+x=_)MM{C8kn1WXyK1?pK+*-p;6&vLYBji?cLAwID>Do2yO`=e^>Jiag>{63F6auC7Y%u^PTU8}McMc2bcw9!%9qx~@6Y6s(30D7ypn{ZAN|{n25_A_m%OnIMN&ra!QULvOQh;|?+duu?lmGqhv{ox0Fe&AhvfX|5lrpZEqxEj<b{ofH3A&Fb;8?6vXFCx#@7{uGAPRA!P$AUaYx-PHRI;1b?adF|nad)}F7E)XLdiT<K!#(2*#uN{XO!;&IrwMq^!qm-jRH62xiWG`rECrdGO6!2e^;cBU#aw#k#^fSSw{Oz-8OTK-PPKcHteddIhZT<`nXZw`a3Q2UBC}AIfOi*>Xqlcl`rB*#GiZ?Ny5R9pGJ{rARzHxaKczrs>T36N5yEDdQ73VREOG_wF`Yqwx}o={FE#*K~ycwG<rwxDF<GqPy6m%X>7M#xlZOd`F+kPqf_f$JyyzA#wuBMGC83AcXSQm7s3EnTKEJyNxjgi7jlxn3%8HgeZnq+IP9`81f#+z2y)aZr;r|NIW)Aardsv&f=>jaUFB5bI!Cy8Kj8e{^&RUk7pLPGh0)TQ>mWBC&{&r?^|6di6l!WlhVhA!$13{b!pG}9&q}@?*IeFRL9`|$jai*NBl#7ZE;Z~sKy42o)ozJE{$j~cg>7?boi70&x(%J`i@_sdX9Wg`7ZfN`9F%kNvnCI;@7}%`)m<8uj8y0xCzi3WQ*sGfS%RwGWkp_&!!{$mS%wjwU;52rG7hEE-CkCAN&rUhNX@V^<9Q>h`s0dh?f6K6w(wn-4rN`p^Ef6~WgT?DU*a&&JI$)(PB%U&0Wm!JY7z>tXv|@V46l_2oKYoOqp}{-4mHVE;qO$a&1~|$-=Sx`?1yR`gq^wOQ0d)LFR2i4j@aw*cI*#$LNC__OxZLB@Z3NX)YS4-zypo&b=GIT0uL}gD8a=-Z6|#^ccejq#Ih73+K^g$6FhCs@#*SfEhfvAU?H2!r<ns&NjT!TelJA{9W68edv9>k)*E7<4X_))7Zm_kRg{DSZbPYRPCz2$R2%IwVwWnIxdm!x(1sMZcIYAj0Hq0u`p-@|FbaBGFwaBK96H8{k4!Haz=>CSB*|ctI~H;)R_qXV)#W6zI?eV0Ne-hj)>;7C%Vw%p=!1tj{yYGOo#5O$GLODov{slFF}eKy3@?BC6pH|7e3H}tk0?-81{#>@ncc3|m_ekGAGeeGQuJ>~l_y^zlLFH&UGQK3o{|YZ4Y$9rrw7oKRaY6&zBbG1iHSmqlwuj1+61X?YNT`tLz;v19hve)Ww>poE%b*2Nv9HeS+mTFgxy^>8p!KNPTu}7OjtGXTI|<$iwTE=R=)vAti&^LQ>j_|fi~hqO?&VZ#-OTACv6y7=@Tflhpvt??y3KeMiCx8AabcBSi>?XBvMD%8%u=AU9kzKx)Zf0RYF9vlyDO~4WOgNo(Bm9Nr>MV3~a<576Pwj&Dj=zxCO|mSDrq65Y(tM>RwrM5EI9U4na>}mTDRYwy-?2ur=VmLkrMqrRby59m$7)svAh+4+1t`i7AWmuJ91tc@t$kN1~mJErH+P2d~o*X&X7eVdLOxdqyvK!!SI3T?*Nzs;_nAw&oz1l2xx3b?`TPFeL`Lq|@5m#@6+DR(gXV0Pi>6o_}%RGP5VCl9D+4OO1oIwX`vuU-Lr2Wf?>dR5MX`S&ck89b*7w1%UY487U^0!pjmQbt>>1z9k^tie7ZYvW^N7e&Tq*7@TiZM3RVT=rn*;F<MuUVYjW5(C;bT@Mf&O&D_ypYEY><QkDqnMHv>D+Otoo>se0aAl8DwhTBT6X=r5Ztp$yOvy`Y?Xjp-8_TUZJQ#6r{?ubx97-PQ@ogNd&`u@rU`}Ryi@tEKgWikrh^*v+X%gSZU^%SOOYyWj3>m%|Xa0$D=0$SNhJ^;f*f0}^WbZEr^2DVGi<oSh}xTf<@A%)(e@@>-rTLLqlrUawYg<}Zk+Gag?es`>;A3)@{QlNOjefo4gFcSynt1rxYIh7z7xc_F*f77eIZlkbR><j`!ZQKf~nS%DKFX)uPo3!bCSBMt-)!ramrU!NPCW_k!*RAw<yhGNT$6I~{q$2<pQX>nn6?UOzWSh-N+zB869snNz!Bn8qV0s#-U~mZkH<C>&!L=A+mxZ_)zgug>={_$7A*~c`yL@x^8K)Xg+;Z2lux_Nh?j<jWHo~*_g$kv|kfwQ-jJ2YSDg@)tz%Y}x<ZWpi=kzf#Cl{9610mPKqAtUeH$35&i;YER^i`Kbo>WB_g1orq);<e@IH<CvjvL}I0tQc_t)#NFIfC#&#Z)MhYYebe1wq$>YVbpZwS}Di_4}f1W)lOhGMUw-<doppBe8{+ERvF?LHR-BXTl3@NXlj-@5Ah83sEK{zJ^5WEiC?kK-<vv6bg?m<6#qbKH{H2Drq&ZxwiBP&6S-cU^^#$fCddM<bB+T{8M$aGDlAkk}ANj${yWDhSjm7T0#X`Ay2nmh||Ir8b0ptAOIus9mvF%=nrod@bR7`S~sMaB=n&p>Mc;?oiQnwqaZ!n1epicHuZweC3&!wHVlCv#}8!jd`RAzKZ95FhgWow1;1StV^#V>LfVkRLEsuQ#T`=0PM+7gK|B*UL!XR0weEqQe>HqB2j<E%i3XR&hPXmbp2;YwG)Wnj%zgd-n%wNQ(U%WYZO`58HH2lc>D)!maA7r#3le;5AFd#%Lxj%6sDl|^Y<yvIfh17`qNweQQ+K*ef__hX+8Ym=(E?LloBBfmTdYG+ROOzq<aB!1lKli!b>*bSZp&!QUI%;KUuleaaKB}tz!o$`*!f!#(h+h^sY##yT9{AYYGZ*e;;--s8|{Pz<P`{aJ6Ks1ZVIByFW}L8Hvj+|XQR;o%Sr^jH0-zo&}N~H7Ql<E>n(kgal-}GGSoyAlDudW0B-AXAW-oUHF^8c8~X+dY*8s<LnW;f@Zg(y81fB++FG{fw*x|HdZ6tlYn`!9SEYKLWc4j#MG&(wacj2$Df=9|MQrW`+5ni&gSHAV+c`lXo9lyPTH+$!E~DM~dss<5WLOr-Ix<qR<^XrSEEG);!4m%z>mIye)w^ZGk`#*#pU-I6oOFD`ghlSQSsAi~uRT<MSJ%R?$}A3_^TpAK23=XP`Wk5*;P#BZ^cZwxFi`?G+Zp4qD7Js9D%E6xmGwU`-J<L~>w6pKY_HJ=s=4iVk8izkK#D!q06^Tv)Plxy%j&&Ua70}w9(F~)*COQkTm?3Kd^HzvIzIefSq1@|?Hw3l9aW~xM6Jq?(;6EW4|Rr4Jv7>PywIL_SfE*Etv@HM9kh)=Sdg!BT1(>vMF2{YN+Jm34Z$HLIj~)RL_U~_F6f6acqU=NvfMul>H_c8nh*@gI0EAx4crihNbg4~o5`(8kOTuz5}Ccijz+dNi|+`TjWL2)Lect;1P~@OkO5$W<^uMTY)0#YH-YhFT2y0OVxc#!n2D%E3^T&eeat3vKFh?HM$zmB1!bnyduA3W^(jK~eZM3b+#OnbZCG9x3E!Fq0J`bfNI(t3pXe*mV3t3RvKj4!z_n6-52S27Wl9g6MF6HEJ_@k41K~<~nND(CIsiKWH~=A}U~Pt<^`<U{MLbHHGW!i2p5pupCp*U>FGPqpsqGfg_7L^b#;mM-1I@Z7$!o+T@q{@TCcY_88%^6|K{I0t6k83M%=Iq!c81gD#7tj-<YnJa3AYJDqJ%#G7(W;cXn_jp6CMwuc81~nLirlA!pH~rHo14svK_Naq{SZ{=GL<C!YgXh$oyQh73$`@>3PPsR&LpqrC3hbS=v=?uA)uUQ-vp`v@ZdB)O<Zt1kFnl!3E9YGtEwf=B|+~NWquL8A3uVn?RXcj<exe6f6$me_Qv_$MpE`xaDqB-CQ&xC4_OPgFAjclhO!apn)_|!$d1jI)m_HVi+5b#E}va5y>D)W0j>kz{&wX2T|fCtgVEhVgk{mNMcRWM~Owv9^^V=<*tQ=NE8l+1~-SZjJ7EQQr&)Q=%NZFKGk+5o*80kLp}@#hjiE`H#RJo8r%71w*jz5O<}-c_H?N~7?J|+xfV$n%P><wK={q@_V+2Vh!`UjvA~gt>AxYOH@{1Vc<B2Ax9wki!GES7{YQVe|Fxd(|0~4e1g1Pa?#EM!Kzg9ytHfcvtHD!6_}4uj9qHqAx4Yt<S`gy7{5%vCfnL~u=!JcvhlFJ%Ipc_VN%S_if%NpWtp4^}{#}0a@w@wWH6eXFcOm&^s*qsx&vg2~rf~2LVcp<!!p;V7;hLqLzOvNrc{tWP_q1OA3a%F_HLo|@_3BdY)9<#=!&lmOn?g0&tEGqR6`>8+i0+PxIaQju^22-n-W%@;hru+}W+kmPwLNJa$@iXhsF{^@hTfWoTry1a?N%n&VoBPlzJ}12(H<6N%NBEne&N}!+{Q~cmky{|MBo4@R!*0{9%x|ODD+UfoJT<_Pj74`j29syFOaxs5t`ilW&(nISCGpscM3~N%Emv#+N0e<*@~XBkq`aM`W>qFUg$;QV){cT$APQod=-NJi#y+dVGkqATzG3zT#jH2_(CmE$9+;vOkKh)L{SwC&koF9nPHdqm2>1bhQ1|!s)EbY0d!jS)3MJFnrTDV`bbXLDmujgWR{Zi2M^4jQTDe9mcUt(45P@4{S)TM;N`fqEG?rD;M8oZF<*qZJ49ON3ERlhEq{X}JQFq&EYtzVFHW-Zi5AGr#t)E2QTrzdx>4sC2>zg0MT`V{zf{Y)m(RD|a~eiCyr}1gpn)EQL7#f(c^b35Cvh;%x)gsJfO>5`qYb{5gNLLb$)B`R?^v4D%@3Sh&e?J&C<U$TKmdNWU>1$iKNEy||C&O^LdVlg_?tfzWE7q*pSiF%rS%K}?}Ar?fxgJDOl5)a0JWB8Afj*~iQDax1@c}IyF<l%iXTLTzy`iGrkTJ81M|@b+fR#kl=WFag2ZF`)44?7hr1YOsKxZ@7-?pvH|M8~QBn$J@{$xMkNa)fP{ChGZs0vK^})zMi*fmJ=Ddvqsv$&vq2W5ewmYAMoetq?0)}UJI4eARe)sB6*IA$wykFuL<|qh~9>PCN%D>$f3Uyk&%6SXO$+XDYkCPe#Mev#<42s)=X@19O$p|Mz=99=VE&2+=d@Abq*CFlM3Ct7>qt(Wbg``(w%qWyuyFAj#RVV}cwtl@l<M_BYdfHvP8apL1e;OLDvXqTl(dk>V_C`hH>7WLjXK}*h8jTgXWHLZKK<Sefi6_y}EzZ};R(IOG_$mxaW-V7AgVC+Ua07l1&P<dvL#5W&rikt%H_f`wu~l7ZB4H<j8Myo|lQsQBbO{)u#5lzjw|_oFCc3<vg<7k2E@<XYk?Tiza!(2%$&#U{$sJd-WI7rFNAXrk-ohDx4rGifa<_^iq%$VY0Ibz8Q;An{gmovpCum@(sCs95TbZJ_nOP~<LJ`iJ6?y*TBg$e;A8WAV)E$%_!)?X=@DKqCi}u4_UV7>6CPw+nSQqkswVk)_^qfz5C*gLDBt*)vx@;(xS03kbV?;Fi$ZM{;_Xu&blsnFxpTW0&F0rmOn_I@n<6c8me1qYTHY=AWh>V^)eI|V6VpV}Qz}Qq3_W{RVwln5%8NZ}MD64E$pW=jx<vkGDH<{EbQ@Uq#sJ)pKeoT^2t+-PU_C9cP77;*WO>8qO|CTqXAV|z{ZX6rGs4QO7PzwL7ONDl&g%bfo2M8Y(C#;#@VJ(NQwCeP}R@GvyRhjD{gyg>Vk2CGDq<NZ93bSz44)G+OJLIW!e?@OgdXN#l$2xkx%7wvhTOY~8tpprl=So50;-sAQ{hn{Cdmm$+&e$Hsce@J<mB4%|>+FPcTJ|<M4p=4+jyxNe-ShnAJ`XWG-ma#&Wzo(nzBI9H#ooBnrM@|q0!~LT|8nO%-n=1wMcaJ`Y<dqkPv^$tum`vp{&LxFrpp6B2<Ww?<_~b`wcXK4&MS4DC$O~vg0UUc*PjTGtKt`|58xOYz&xRfuF1_-(VjjSZuQLS#pJlM6Ut2wN}=~U|1tLKxkmSxH8vXvIV}|X#goLbgy`=N5LK%IjULx%TM&Ao2>tU5$sE${qGC$8bOa%#n=kS5YL2H0qNZWu{TLeH7mTHXO1*=Hfm)VueenEjWA2V*&&&gQN(4aVqYcIWf2{typiH*$Meb8AW{GrQ`T(L;%AbpFR18`){xxM*t?fgN=G;VrGNV|(lUcL&EJpKun*$U63gT=SYuchNUvk8OwECbx^3s(zEouoy$fqQ#l$x)%n9Z(33y*Xel8{mhlf5;(2AiMHYePJ_7XfBF141STfowFK-9Xgfc8yiJmT#-8%U%J$n?OGVq(FDhFVBHV)>sqb2%B!%JLRaS!y(p6Z$L&;RUfu5o`|(wtc>)hT4G#tnmQdZQ6V>%@dIv0atNTU;0pOTu*}>98q^IbR<AGQ7Y*cI5p0nFnrZ+H44|bQBw=J5wF3a>1it{g0J;E`iXeR%Nj-AMei~lp1*&==X@nxmAp0^E(o3763z&#|4bdheBMCzzW}3uPr6g_mSUkT!lcmPkAv6kQQsqLOevn8+GxCd&LK{H`0TK))=@1iCeuKP<6r@J7nI)}-C&Zq$kJDIhWFf~${8`=@I3DT4j!ocqeWPO(QH@2h+#D4hL7`7o!tFm$8a0JUO=L<cO%PH5ObD9!!41V)RaYyDg^oJ@s-bO|>c$Bq5BtMk<dGEW)3XCgbqQ6kD8ee0XOWk%<^=h;8`sB7$&jFlk}|5EG3P<v4rBXdbC(<mK__3Tm+3_Q*ybP%OAM8ed%PUkDjHVf!w4tlXH%_Od38c^P?=`475wYxXqCj|z%iRVVsaZZ13ZFgxS@Mo8>3T1BV!BKFzq#ttN`<*D3LI^;HjzNkfgEy+3TnPQ)FK2AJ6mIRP2|@OxiimnozhIo$oYH=qT8%8N|^HOEt@B_|NT>j6F<8ZSq}Ylj=<p8k5r`G^e^G55JO7M@3Y6OgSHxxFRknti3hjjb{u)>h{V*JOR69`@ed=po5ZA6^)yn!@f8Z<&$fuhO#?IBSP~_OX`sYtM#IyQTBftM)Yk;ijq4cWRf$wg3P$|5-8ZYSj1U1CN$*;X)KZ{<{sT~x@;OAi=_0VA!?Z8Mzxzb47Wp@f(nzpR6p`MjCNAm%o0RSNAw{_Q#mSTEcs0gF}Y2Oyll7$m6^~<%Hv`Aso6S_*Cs49z%rI4N2=NVk~NZJ&^al|HN%o$Or6k+E_XyI-6l%j6tNtOj_WPwtLXCBea1H#l<-&`x^#%+dqXRL79d_>G%k)2Q0mr`E~SRa6zheg_bhv81uo*nYZk$>rl-v))A3q<Kb)Bq83W#fz_TRGI(t1vL5TF?x~Z%#VP>|ZV$T=gI8L6$mF7Q}5t?hHM32lLekTO1fL6Ylg|IX&Ayh9q$xNos!=*;VDD%7_WwhKSM5savhj*xBs4K7OgMttYFbhg$BibsM)dAxW<AThPh;R%^<D86?B+0M_SV=#u$^m4f<~27lyNQVq1RU|N(~%Q}XcEf0s{q((y{qFbj(`o_@$Wj0SJeb$g8eu%Kntxtc)#%fN2}?ACOq(GswPKE6D;#;{m5VX<tYW_|EC%|FvEp@)b$d;|1vb+Tbx~Ur*Npc09%cBD}`HXj`q43D4mI_>%gR+>Tr-xk;`ll)*J3h`axwKbNtxZMgw)kY7|j!2R=>2^6<CP2EbU7HL8mg7zz?xoX+*2og_XkMEz__#PB<|QKCcx&7@7};c`&DHCC<}5L0F8l7fvqwY_FBGvniX=*JPwo^>0QKO8p-5C?PcZ+Mw=xOUm}=wvu~xy0e9{(pY7=)>ivo}p19lJ=|(6N`EUG-v|L%`JIuW0IBR7#J2ZJHVC<K;xFX?!<nS?yRs>)T*cnWgKL9PcuqaGm90`f&IVzuZD91N5)ss5_6mNEH>s-hzH<UC&GSB>ph9O^)>TOAY_>Z9mX=KW?MK7Y2M}E?*_J&`3$()!ghZmo&ybnJ|N0Lrv4)y`~ruDGJ=ut|B^S!iqA21(KKH&_e)sdcZrIp>uaZHRL2Py_;G+0jyH`cgCw=;D2xOk+7Y3=hG&RZ0i(uB1SS_RRpNbC#kvp`$uPB)oo#Mg!}@3vJT=IaFB>TxssHY%1n42zt4O7DfC^E+sub`^ZFgwBY0IBnPmdR*5tAKwLKXzc8K2a?riYGfS}tTD0`+fjizY@C1X>n_gGraH8n{T;I=W>cJik#s`}*rEHciuabq0sNNBuHB;g~yxWDKSr6y(&1Flw9))ZIQn(@i*l%@_x?p8tZ5`keNd252CTGMwvHG{;vN@fdOZhl3h02dN5a1_Zt**~%NGx=&9dpmZgq$iOIOV2znMfkBM=hvaR`8zUh20nctqZom0_rw%s2kdYUC5T_ibJ#OQ(ME`=o<&?{+`Nt$Hf^UA{<)VxJ7(>&qzW|TP?hWosU|MQ;_{UTPw$C8bA6D#}?-Wunml_$S-FS}0d-l`zhdR@yTkfaL((|`tf+V#mu#$E&hNmTqb_-{6B$Srsm|df`m2ObUDRV)0#R*p-UE6%|PhGj(^{tM=n);vzD1re6F&H}N!`1~;fwGOm$2+=CnYYNWP;tzV+)(%&OIWV3=eZ_v3Ie6)qO;n&6REMA6V;TtedS-*@vVa}{{RYD0e!o=SpQScIFd;ns04v|fiw@-SsDnSZo?0?$52Hi?-T~#NQXUGq-z9))Bt<pr|&qaH7sJ+F1r@haBB9&4&0VM_1go|`;EVBKVyYBVilLY;-D}Yo=bg)1mlPm0W-}htGYvR016qIi|Bc?U{@ULRZ*(|->G1wQR>6lc*jU{G4wzo4Ieq-KfEfnt#8z1q8S-ZG_PNIDy`o^v|jsOl0+N!hBUf-=AL;asP_(?Jv1U#vTmpy1lxr^s7;%h3h;BfmV!yex`pkm7o1O_Z;Qw~pH?(xPvHUk>jWVnX_lGWw)>W&*IDe=y2qbOIl6Yz%W)YA-kQWhDP{?GD6Qd!pGB&qz+33ixZWFZ(h(t6EA-R4VQtoafIWdhFR&pRAKxUtnykahQ<)XR`C+w93-ve>pOgkNz%a2NnWf144dv<b1xofd8Rde>vDM~o0VQ>5@E$-()F@N8i7{HJX2Dy^qUXI_NI#ox!trXDLQ`>91VBYW{2G*ut}otJs#h%O%7JUI(sK(%O!yyln1si^fY}+&veT_7kIQ1#@J&3AH~UBic3K^kXP_s{k;35V!1mxpzE!xnoYv8l^zuB{lY|)CmL0n=rGRT~d$V-O1;kx*-uY%r#C~43P78-iL`35RA`RRmyGvGt`P03QZ^=h;Z=wkjWK|oVD<%+%KuvG-t5%R(8(ioaH&194EC6&;#(w{zJjKNccHk8T8At?e7VS5ykMEKH!J?|GUPz1Q|NaO>j&~EI<vtiAVWqP!v1n$=S>q*E;Y4S^5_u|%RgouNcW#!Q5v_eLk#Y>o>$?Y(6wZPQo$Kky-l++t%`8UR*#jWi{AQP?kH$KjG5>9n=B?PT8sg{h)&i>y;n>4G^KXkZAo$d9dl7!FIp78N-3Y1cfA=HA_y~p9sZn&ubpG#u2+kmeMTxJGw1m$<$f~Ed(_@vP)_S^Wl3>`cv!n0iuMLY}wA==PwPf=Rb2#e|n7O_7)|1Y`1nK2P6ujpLIn|iMx)uqrIcxWpJj<B9;6C>8b~A|=_P}{qt;TZg|DFV)D4ty@b*&t>OQ&SnKS(wI0W*Pe^9Y*ZbVxq*TzPdBR?MD@t6UxuFVaX7UXCZsHO=_qHLKlu_mKqIVK9d;E)ZKgys{_E3#UQh-j}9c?Lia!1uJAm=fM?TVDPMSO&Ivye76O6ZY@zvx}Cb8JGGZJIwQm1&mBn^>~=E51gp$czh{yFupL1Pey`_HU<z}^VbqYyNS51ynkp@(>}7##o+G<JRgycG5H^=;mMU_TeXd3zbjsKA4J+~LRnmS0<T-;;Y4zkPdh6BI9ckWNIc$xx%CIDLG;-2Zf!{05iU9Gcdcsj7XZ8$J96%}^<91SI2G7#)C^t3PIr*lt+;+2>D+Gx!K{kFkpn!*oOC5)uW;fITV*~}bm0%k{4^O?vB|M$g+srr7Dwe7i{;JO$&J>tM99UKuREAU**^S`hg^6_gTWW)wt`Ro`6!~V7L3e`7&4j3|XP0g+Zg~IDtpdVd!&|>#l02_|mIOPLhygTSkbAl@g}lC+vGaokox>0nicv#QKi9c>xKzsD$3hvU=tL<3=uH6l<3#wS!>}%X0h*?B65!cw))>xD3y$Bow*de^MvpC%q0C&D(>UyjQf;UkDN2Nyhgrc;Eh<F=+lqMl@#I3Rzlm#yg9|$&_9M0MQJB4vW-nZ?!GeOVmIBz$KNc?!GaC{NNJjmgz*uWQ-*d8P2NY0?6F)3@SY+u{!kB8|0fckuYUJ<=PB1ZUm0BBJkW0nOci-b33CCjFw(fB2k~ZYPO+U7@9z1xc6R^T@16)N?k;se>CwfRN<d<tH29SgbGsF4Me<+6T^)D>N87lM<<wFFTRRa92+a)Od3Fo%lkfr@Tw0bHpi#H0g4fsi;X<N*ixy_L|fM&hk-sFy@XtCn26Vc}Mj+#1v0u@<PHJm9x&9E6JX?AxB^9KV60`OSF$Z^v+qG@YJ#F*kwt*ki-?g@p2L(vT0q8AFCPtz07xW4+QBla6ij}X1P%5l47lr-BLASOMO?y7l<6F`{Db%|gz*p-5Qx?C-e=;AGL%s`5zJupb|xKt?6)RP3(?gQ*(&BY4t(4>=Oa7H=g{(GL0iqKf%1LM8%M0dD&-ETRa;aZ=h-KHKGS03O_8xS>wPQLr0iWV3<!}dBkTu4~VCn7XO^Ut6R>YE3%l@@nK4Tzs$8KL1-z^BkpAbvA|%ONF%PQDWJDX7ojF8Lr(lP}0PBfarznOU}3O!aAiFCtQl*D+-a+E-^W39K1G%!TS$LT*@~Hz`@eccG)4czuglMW#48d_iSPl*Zg|fn9Y1a20zQO$_s(L+YIC8v>FsU@3I9C@oncd7Z-e3xK3QMVj*9dHzvzqKd5=Ymk?F8WKNyQtng)&K61BA<dhMS_Z`&Mm951_c+!s2Y-`C8(mkelV%+eM7#6QX@U&j$pMR`RZduKTT$p=0l7yl$m1*1{;u2nH!us-3AN55mPnu}T1J2mNeV)PwaOnAn65J}l`d;w4WMs$Oh3rH6H#NUrrpXMm^ZIm9t?<f<=>qNa^v$x`mqVQGy^$|l(d1GY2n*f>yoJaTmSq3)8rE=!t?i9F$(cyPWQpEx;{l8$Rc+xc^+DaucfoccsBh4uEsNLRGFscVfsphOHLI02}iP78BKm%blaRrKmGHgeM&OmQZP7*6xMYvUi9V%XOsw>NR+rEu=o#hJGxzi7S<DxK5pU8l_qu{zmDSDuHRU|U#jIIG)CZC(c#qp@tww!o3;3%a$iJWy|7aWa>vB}2)s)g+5j3Wt$4ysmadi-p?LIX*b^?58fP*#y<(E`5~2}%!%4<81b>#-qQW0u)D!v&$kzudyU6QC)aZrYw9{@KwO?P$l_w;h9#oZEw=U#`qc8KH#vho>$naCqmhDO>V1wa5Hw4ZqsH2jpZ2o_$%?A6^<I@Byv<ctF2CedjK8c#z+3cZYJ^i7@7X(URhBWC|m8o__{4Wd-RPFHp`*&?q#5a`Z9tC40@=7{X1*X3xIK(3y@eT>vhE1#<i2H+fLwF|R{}-6cjU{Oh{)XZN5l(Kl;ew+_Wr3;U?~G!+iCH=P`CWN!Isz;>+JPJ(KOvH1eg0GE^dEYK`Ul2%bC9Mo?GZtiilue7`J!r5bz%g#5^qmiu_aL8QnKTrKbp&bwMsX6i@~>>CAz^NkihgydWzN(F~1YSP<Ws?#gpBG&Q_>7^yLPK?%|tNTIk7c1+=*B*4l38m{c-9?AOkP4E;V_^26$n4AozsV=~64o<@)!M?Xt!+5FYM$gYkIlz}IJ@kzr+Iv*g-gIntv{4UE$2*T*#vJZ!;_`w`Vt^kOaq~^dZL-!6*f7Jf>AtgA2C4PJUWhjMf+ysMdW4u|TjOl6f!fxa@0)tp<NO1gEtmrsK_09fw-oPyq2dIjLvTdweX~4O&RnNQ2zI)}kW3Xp=8^li>ePn2V7~&x%lA#9wcG$gZ^|e_r0T|YPmi@F>70>$OkmZy568!1E2}Zoh5{N0yaIM4!&*aFg@5FB=Dmj2GQz?`0vdtVP{q5B8$LNNChkbFtLEbEck*G0(q0E55p4PWxvNX}zfe=#3C@}%0076J)A|e0_2EoGU5c4fetw$JEndh`;NVxj%^F=Kd%ri<1&A}(w*!31<WA!gV8+e2oz9S@*kjZY?mfkyu*F$NTB2rX^H{{;SsGtj`gBPprMKVwT0*MJK!p4l9_7Tm)r>^~MEIQ5NpbQ1wgY<`XB>Gy~H$cjyG&1R89;%B4L&O^bI`_0KM9@r#xDA9B!&nGHFfwz14xkK?D2!Pffp2Y2vmq4FADUKShLi4Ni1p?0S-w@^vTvJ6WcTLMmR$MD8IMuwVVIh!0{Q~G0;U4ay41s|SLajzoR=7)L}L_*h1Vp>0_LHhh)j3^1BWT%;4lGTPC8HdI*$`CN7rEi5DyHZNM103obh`w$as<@$>1U4;7u!N0T|!_8fd`8wN<0asXiTL8?ifB5P5j+uo3;MD_7@=GipsWiKxa&%pM~rYLbcUNRHGbJ*g1KlGrAN;t}I0uVg!tF14M~=}L3LJz<(3ASj-VoaU+GXx4fmARH{n)BRFgWuC=TwUpjW9S{x_98@N@R$D8@E+NVjtq}|&Jh+mFMpT<VB1GUo!5<FC##akI-QD^B|ED=~I+^Y?$7<JUh)_I9FCyZ2h=>5<0tN^XB#-M-bUki-Q#KP=G><AdHZUjLdqHim5gZXs_~9<V3u;6J4i69u9-@v!ksFy%Ap#L;FkOtL2@euP8XN<lSE?>q2}>Nn5RuRs(`Hbo>mb2`NQ7kFyCF|e<O;YDnc$MmQ%}|5+6NC57&tJrS83{;rRx?05ELS^wzU*bQv@kTRI(9t>*Ili2oO3~%TM4MH}J^d`2Y6^0n|9hgARN)XG!U+@l&MfWHiv40SK?a0S^ubQhp#Hi%={Ka=jIBJVaBK5nw<@gIW_nF~Jex*8>!YepKMdKm;Z@GTuW*7(&EB_5T_@Ez4nm0Aq!n9v$Mwkq&xu&A3k72f=JOvu@G#qnaI@ueDRHaQjXeA`lXFTX9#15FsKWM^NF>7p?fx2xB-gIy@5F%p4bH<{yX79+oP#8d`bR`h;`E)K;9Ou8-QDzy~c4PZgrtLz9v7{m&PTo_ckn-in{J<tIkLS`Spvfd@3;0TRH#!vseJga`w8Kx?fT_y7eg5Mcn03l9<^)in>tq!a)S0XX0S5?}y@h(p>`RH|Mh?ABI1(R!)P(ydjZH{Uy1D&g!oif)ypsAd~E&5?wq$*otXj;poVuQb(rZN`*JlHWSnD$!b{==zkaROw_Tk7~`6yq?{$G)+;(UNgm#PZ!@BUF&$F0rfK)-%D?&g2H9MP*Sl&&pJhUC~s#5@+66)4SKO~s0Q26z-T5-zcVrlpO0}_nWt%6GS>5aMxPe;^#`+^D4o%xY3cmvAK#^|S?$KVlFc3ftg={5ds<%d)1lL;kgI9*LSmL?2T#py&L!pqju&D`OB`TipI3q2<sgTVk`6d=&;@dE<MI-pI~b=$J?P?o)AE{=c2r=z9I_VH7ukOYWxxzhMVbAkI^B~X1!@zfP{|>GC@8H-;5(+}d_o>gIJtPib|^atFI4y^L*BcWa#co!s(klCVj5%N@nOo+)Y2%=YH{v&X*?bwcubb;?dMaS)j>>IxYTrRZMiwp_~z)+>Ya(rf6<qwSkg^c^pse%<$|@O!o$jY4+jVff33f2;dL%2?u3;zuCl9z5?>3SbJ6ka%hS=mHJVqN@<J-`JJlU#9ZUL@@~QZAs_ankVDkQBv{P}i;Xiy(p1#rNUt%`z(f#1HGv+)ULdnt@uLOyenc1z=;c1$X*so<vE5dA3Ay)MkOBzRR98B^XCqj)A|9Q}hpv~JMO^Z|4+!&TRvD_jiff5EpJ6ZKM4rkLYB76^n>D({A<$9xdh(;kdiq>$ZEk2VIv+_YO&|sv6!>~-KQ_r$FGpy1S*(I}S)Rw_5gRf(CEU2lA#FM&AEX%UGWmj?Iqz02<FbCrWckVP}$J#ipar$ABu3(#Mf`xZg7)X`vONc<2FfCZthG&eA;U!+Rj(S<1u27ZyF5r`oWjQ%BP_?<JRXk@|kT)@fOHFP%+u~+!Gb6RmI1CpiCTa#O<1!Y-%Vb)kCo&nHmuxI7aht^6kk~5v+Q`=`p8n2$(-Q3-E%>rn!S@murp<G6QD}&bO9-W+rfnIiWh5LFyqBv(sOqY=&M6=Jq!XR2bYxg2KB3}y4ptsgfzc_h*SftivJ*l(rx<yB**+RokM8;8VC3$7YN{{MOp^46ZYelXiAC-@W+Rsnr#$9~iVPSA0i@#P^V|$C`)Z!fMLbOl->sJyP3o^@YZTJ4jHFO1FuEwkuCVchF$W=y!0!L9N3$J-&+F_@gihfG<DboKV|*^o@9)=ezqwVmMA1Mjc~?Angr|eolPcum<k#i!d6rHH+$Jwyg|Bl2E7&_;U*DeX=Qa;7!wKNg0yz57bm~6G11wDlhhrzDv7e<$U7M)s>kZG=poE;)PAa=}jUO9VMMC-Hbt*>rx`M-RJf59aYMks;CYn(@njv?uk*HI`hoJz^Cgb)LXzyKMu;hE&7T>cvyLgV)PfJ+e?kyLGG;4(=Vcl=)TYYwhm9MWNUxQ^B%Le8`!g}pDt)HjX%UJznmTgZagA}pOs_E^uOv6bE;_%X8EzLRMvS{8WAIe)y@2pcoI3Fuen$ycy$@5-RUupaW#i3wqG<C|d$t7bE`9zYTA}g`ttm{_mx1H*~Djd;$362}ROH{rGmDVBZ4*VBSDN>uAu6zjxnprS$KZA)nW+_8w5gXU-<O_JTd!1%q=>Y-9l>NZAX|46Ly(&?MohmtP5--H_$=53EY*6wi-Sj3rW0mH29)!8hXr+juW^>nI9SvHkUM@UkmNo|`>}8Uti6N$tjdQh&H60?)u~v^}l`wjwd10*ZUF$BbH{$AUr>F3Qqkl<DsQYl9?*5-tt3MUpP6wkzk(9|Ng@wykJb%K)3=@Z@m&O`4-qVz({6F?OC+u-z>=R3GitL>3q%`bAVN~Y>DMk}s+Y=c}`zA6xCLz8PHqHF;coCI2ONt`n?MUm4IMY}qE3K98?2HSn(ZdKvOGXSTC|yk^5-BD1y?(7(GW_)epVGKOsFOSk^ODDGvd<`q^(4=#p3|13C01)%^6ItmucTFJjO%&Oe(e+Eug7?f@;rS#1R4G_3m#y1QXYLi_E2zHNI%c>Xz-88NHV%3CM6`Uzx>2oe_79j1wjVu9TqW9^g_!!V#Wm1bR7c00Fj8Zf#rEDENcIDgt({L>3j(Fs84FD5I2FKZ|usDiNj(46xfNQCzwEhiweUo+u*6Vi^ex_Xs4To$*hg-G0)c9@Vx2q-Psv~xwb2Uw?YqA_?}DCT@ng|kw^@Bm?V44dJdxa291wAuAjoUG>6mMq*PT^J$&tiRRRYwFkEG6t06WtG(1nEa5jq6DDt~EO0;-w0WoM{nA~hO8?39%Tbm3^11(LoR2o=m8X%7tGXlATFS>gRt9q+esLq%lf{7YNYFga3DiSTo$!5cE4RS_gLr0v|8j03C=z#+W15ql=p1NJJYB6dO$dgDcLNYSyCNo--=n1ZP;U~a!JE(_jTH_MZ2}Pk#B%MHyP9$_bkv@64dC#&e%c_3ci<z1{67qtq+EziVl4KYe#Ol^n>#nLS>#jQMrzVrPU7~h*o@H5<L}HgJKCFV<CQ2%(K~4o}lb%4^L|WIfl1esKvFbOiZ6+7Fxvi3w)GVvA8naqbHAZ1s6jh|Cn)8oEQCTh{LxGaGHRZ{tNE&lghu#AR6<ToM+*b)Ki6g~zG$+-htBL%KZtP-LciMm8pe;DC6Wgx<fyB+WZ8#8<PrE2+yCBd8pUc}XO4B-6VY!kIM{at<;Z%*OS82LJ7l0S7t;8z+<Mm3?eKj4{X~LJYtJ96q)k*1Or$_5v>2w`qqz+|{;A?4$GN$+rr6j>8-^Dq*k6N~7la7MAG<{Kep^M4|)IRgQh!AR%XWd~mVKLNEKMm!B0hke})HJMBvnGH7(?9?yB9cyJBB?x0ld#DT<iiV9$`J*mY?h=Usf;oV3;+NKfB+yM004*s<Wx6W-<k+sXtQpL)j@QX@|{F^pqWS5m;)9gJ(rztc1Mr-xYw|tjEY|E$$uK>!tD=nWes2%pFZh(Es)9Ii#=rfJAxS>w=s-PM*|2(yXQEC;lENWuNaH55SJlL8}gaJaI=H1WqK@z(_RU1U8MPI^Vx27O~P2DBQY|AVQ@?dbrKgBPK81(07dzx2f)6xStk;Kgz(t6?YaxD9MmAEKl5{z497oYBEm!n-%!Plik|h8)kz?F52V~)8bf)6BwDVC>u3d@V9{1S8lhzXREb3cn+a=8|H<?}<Mo|zsn)Tou*QxH)O+Ns+zdDA(`tPDwe#j3{$O13y}owZD%d(dy{#ZLIavN6xPzX4=fxLP8Vg-|&qauAbPyh$W?=x?7Fs5w34PQOkd#lx&tnML8qgA|`szZ=Y*@(<nNXZNR0Z?d^kNq)Ln#b*+20f0cx+(-f`wDpLJ)<Ot8}JY=`$=jmz&HJ1$i!V@7h=M$xME|K*(C!rPj$KcLC~=69Vqmyqr2BS)95>UONPbRAU>0x@bvxgs^*>wwT;bC5MM#be|;6j1ZDrBx4J9&ZF=C4I)^sI~1)>6L`N5CfQCZIcUZIfV5bn$$IYgoxiYeykIC2GTYLJqC&W%sD`t1#9<8M{;QAf_VPR`gO->1#&mpxOKAPIVy7Zi$5J+cdg*LKiS(o@IesOOAQ=oT*RM{wwa4LR6TRg$`j8$(e@uui6wlczcd8?78d&s9&KWfAP_ZcHEU_6^<K<V($q7V;{AWRw%-lvSm_HGSy!dA}9d@>~&}j63VhT`dD?RW#ilo59C>HWrsI`&C8%{(-m}?<jf#WXn1h$x@CK}?)aJU&6fqx7yFw)Fmf@FuRdK2J?QCXh8pVq6x9K4&Yf5Rvb^e-x)20;_lI(C_~4%(Dkl6keJMPE&si1Q#Wb(0Xn027Qr;;x-bI&EE5`ijTKnn+#>ubK>Ga;YbA=A<m5n{7Q9OkH*osOK4b>?<K_lv_CEQXX(Qo?f$$j4J86agTstb6Z7bxlvpyF=D`hEvjoWQeE6<s+(N`lMG45Ykszk$!}d`Bg99A(66z?nLAC}0xgrt+l}$rmQrVx3Vu(tV1nppeX>9HF;JuHuM}4}eqiBrTBD(UCu%zeFA$Nqb39$Bd%{$3V`L&1CwxtDGTX~wNR6^18V5azhJuP)g$Zs}#JnvK%v-29MjF#9p$F%24@kPsHF-j-07NecCP`0zXOmTs$6z#m&1#*NX)3dPWz>_MwuIKp8k#F0XgCo~40BG@?vKb*(g%;MWW*u70rta&hmo+37(+3|)2cHpMHUvolH9Il%2lrHx)UtRXq^bH*Z&SA-vk?Y2&z}73+t$$qUW`3M`ov_WWKit(%@K*`a8Nw6=PH|thj7yd0L0Vnod@}7^<yU2T)A^T4U|uI{<nCWm>PYX-EKq{>j7*02vdh4dE$=de-tIrBuO(FImY*on4Yw#6eBEB;4$$QG>#(7cBnUUE_Jx$6-YyyC%n7C*`>=5MHy&@kq&7est-G=J_WhxSrggWIF6@H=2M+LO&&;c!|8yDSHP7v<c7>6)9k%O}uk~<G3N6-j^t-p0!eaAISQ-cM=xGVP+b4xN{!jx0G0DNwcV)T}sJr(<6XMeME3>ZWEChWcXxd;STH~*)Ft>a5kNiDc9^yzjOO3l`gcj{gkxaaH^hGAWX`RrXGSG)SI|lk8wAXwQWIFMxci2ZZm~NQZ9C}FguWtMXU}2F8Wp14(SL7ip@cYI?>($VcsZfVj0~JgHVEyjT~rEL|B&Sy{A>C`C4uuuL?Qk3VnNt`8fD#mnk(JqupyHJ65cX4?OkCAb>^ZA)u(C0oH7)V`z}lHl83|#Aq{DX+-7Q4yp18qf4vRyfaGPR^uTG#{_>e7A+^&yoEMkhp-6DDd@fMjxS8(aWPTSxFc}U;EELk7lY)+_ik?xW`v9nK*+c?A){cqX58)G@A2(#af}4BROb}3OrskW?>>*3(F7|oyOX6U#caGc9AMuF*$3|ZEV?n=(&8&&4no<Hcx8t_T#J2!DNj)+G^Fo>2q`Vb4GVgX0Tx{ygqA^{*FW{DQg||CswIhsiW5yb3-)1@*DHlbHxt;AER>~#n_JS1;dRXvR)cmkqDBr=R5yh}uTA#-kmvcg^imcXA-A6l1iA~P>>1hEgFXlCG;cd~Ok}FB>~*Oy4)yV!A00~8%^l`XJ!v8%4#xMZ$R5$ezE#7MJ7A4_B{b1eiG(I1m*lD(#$3;6iVV<)IGL^yNS3da@VnT$lE`y~DNgdS5gkKR9CJvH_Or^>uO$+(UywnVf*B}bDj<f+OUTiDUZtjc?KIm&T?l7&!(=WfG9Wy6JVTjT73dkO>-oo?BJ#tVc;BIAsVb0;+dq5ROU(TP)FDl*@U7q<QCv<T_if+xofqO(CP5*FG4!H0T^Jb(3V^J7TyJOBKzR;2F4lD7X$XAK+8<e=%1|ArQ%{kMjhjfLih%8TP5Wq?JWF(ieJ#)c*XetspqDvq9NCoYZ1#DE7XvN&(z`d^TKx$K59Qu6z1Lus`<tn2wq5slG&bj-3w7*JDgON^eWk#g<}n<)S%ll3&jm#ycm;70-8&G)q3Hu$hT|ZO3WdYu#lb27MTS|h-TWC1f3MnvnF%P{Zx;MgqkwIemvbd(*<wS=<C0`xrMmH{%>0c_TP9?PYI+B`w4|o`<R%UD=)^Dq6+ecb>a>To5^7WI8J*$3r;(>LUX&SIlf?;yOA`;W0=79t_8&ym;d?rmx)tsNLsiOZ&P^gN07LONrM%|zVY36Hw&?^kmo}jPDd=%1j$RLzyza#karmw$w7Mfve4DI(xKm=+MuU@@Ow%A4j2K)q=yeGA_j#Ocv6!I!gFvtR{7?kl7#l3czBqvPOwmS>O|I%nWs^}-k2DjFIgY!|?(lBy!PlUUSgcwg!70wNkdZ&F{Ym3rp3=a_zb$$byNlY?Xc*}yb3PO*FULEOyDMZv&i`I`{wh|m0CT?m{}{eUS}yp$9``2-1<8+uI9)KLD6&u`9nKtPp$&}=CiK+7y-1Nlfhs@))_??Ujvisgt5(K|?^7Mdrk(1qwhQCHu7>-iPBc4$p{tH~LErSISL{|&Hq;HR>_W-<mUzT|y&^0IQ7M&?=pHV#pD6_w(EgN3!4WEfk*~|rR#j~D>XhymEYZRor(@FQl(AKPuppfuRdid|!Sj^c;rkq06kpU??83qQ`{noRUpg>{np#);vtFq<S+%XYy2t5Om;Mj85Dbm|d7k=OdY&khwcNM_uAdNJY~RQs;L}&TV{?qkA-K2Yu|(a3lV$~jSI7XCGqV@0Y-6fe^EP|U+kh1@7%wMKGzJd?gQoO7zc-*sR7dgANjH#E584sdH{U4Sp2IhS{48NkGdAK>VMrGby`{ehv$qIpvUkwXgHy!S%*i7X0+z2*3?e3()d^nAt;9g-T9{cxibD^-W08FAb85`FGQUM(Tf<S{HssH+VxO?G*-T!I_oo|INWxSVQ^>HZeUH}a{39#D-|;}e3uBN`Bo+SHPAndybW=B|B5@G@b-_yeiy68`P@IJzOzdRDk?ADv%gwf%w&;~mfBh}_RfX2PC~D6(eG&ILO{|<Nvw<jKUvSMv*xd%;hb^_C4M}79#iu*a=#agrq2`X~xCt2o*^uPU2t491s)FBh?BYu7$SlY|=ZKjv{#tbdry`c(X%L*Remui+nYU$s^eMzN9CTT_<iy8$!!RM{PtKeV+uzIA%(XH+rf;YBv#tQ~A98a4a!x+bB;?GoJ*Rw5IUX{AV#S@VhdpyZ-`KRY@&{OegsDhcX;l04?*)PO6O4i{C{o8ol#BR+tvD7+I+H6)7|ZUUr~T!!5bx0yZ;&($PZ}ncFlZy%KV@t}CE)PuSZ{s|R)mdz&4hP;#gIm^!TdQ{(?`V`u>}B3Ctx3PdC<2ps#v(XyRRc>ZDSh^1K!mF<k8f~`_Jbcfe?-=IQx7wC%wcfo~N&<mL<FyDmp6yK9<-HTiR^2<>u&loyxiO!AHg<pCF<L#6ZaS>A)%_u$bQst)&27lL~mg<}C24%#e)FX7o;ptqK7d@_0twxm#<5yKC8o;k>8tGeL5R+WR}|JDXQAAqci;)cT;Oma~uD*m53oxU7JwPEEfD*fp;)HHK&r2=R=wjXncrva6N=RKBrOybCCY$CuGe?UQmh$Ru!p%F5mqm(e``Qc>_-9oLtd*o#0q7^E%^#RqAd?eOIi58P28MZKW)-(K-C{Qq)*rV4n54si?07QpaAlK$y3G?51lE@ptk(2E3s&pweJ3tc%tTx4(4)lC`cJNVM3BS`mESdju2xSt`C8T=$_k>dRJSjXE{3y=QUUIVtnKoAmu9N!AQ9qE**kZTVTYQUFFtAcXGpzMRzo0H8Q-9Gg%q})v^w&Xo3^t!hPrC0yUtTT!T>W4!RECGX&Qgvp-@|eVa*-)(zK^*+?<DH#4bpilD(%iJyLQ3*RN@_e5(*m&2CuAnNrU-0<EP-|E?TR;v<jhVd<{5M_>L|?TqNUqC8_5aq;VAoJ&>PXh%||La!|Yc;aVT_*xqFO36dJ2~S$Z<HgG`%bGJQ0FaAZ6OL{OaTC(acpKA2@Uu6h$cI7j}_VK?dK!ZBcU6^_6o@~XQ;PF!(7q82ZbUgW_pvDnI@$UEvTW)5@^r{dpkp{~JauWu5$$A+exSdC31Ooaf!x_X_$`$YwdUG^<0#2Oe((fPKxgsZbXp0Pxg6{-Z8V)@C{2%vJ9bdt`U-&LNS2(rFrVq_3cu^6MYUipH?D~ZJ_zOz>FIQ7tU3LsH0A&f!0CB|SmI<_%@gg+4etx;B}iGi!^@k}OroxL3FKb~wJLz$IKwIkX4%5qVHOMo7+LbjrXX&y6HtHc!lV(~lC0@yh|uStW4(2$fz-o58v-CsmS<^}r~YP~c};AH&M2O+7@xr>oE%o(ORqJ<N>FrH;#uO}0vh43cKGQG$u<^}-hRLL@O0T~he)HZ2UAn?Dg62N*=%Sc0WqCirB$y66-g=t!7y5}wzHJ>V{5}27DkJb`atYK<sW2;B3X4NM5z-Sk@W)*e-)q{{Q7Mt=KMjg;5An{{+8dC)lv>$>MfOTjQE-3Br9h}Ox>6FTqAoq(V<0iEWn~B3?vW<~=K7&gEIaUsEMV3{#miDH(m3~VQ<0T=yUowoxM^C)tBXlY-fHVOQ+nrZLVKbDY?!*vxvjKab%?mbp%;jAGAnjMX;B&`*2pr8YtNu9Ph^`LYxO>3@7RiZ*qEq0{dIakV-<r{391J9ZIDnpA7+ZFds31h;=}@}j_br2AGrVodvIH6>aOH*fHwfSRC{-k0!)^<r!Y=y0;}0lJH-R*1CDQ!GX_v($bAkq#LI33lR@2mMSpU-cK`jxr0zkkWGaFplw7_;yaZsiIZo<L6Q1Igf56l2lTK%1YX%13M>Jg;nC*A%GOZz@?lvi|l_Y~+Y65>xdzk-mTe2jIV5hPpXzqJ+cH`)fE8XGBRB9)7&Hc0Pa*~K1_49j6~+YDAZ4O*khxcd8gZxnp-w@PB{4^dtppaO^FO_WT|4B{F}(o&)v$@lf7aeagsSeOf5{O4I_$pc@Xh!w&iN3V_p$s_3byoCezeq!N>Fn_H4!YU%jLTXe=vMe6q8xZgZ>O0<&4{y9OM8nqU@VXUVMI6e8*qXn<UrwNv*UTl3BV`JOH(~BQKH7*>?WC{1c+DAiC=L>}MsK4m0yi)QPm_TMulNP{7u~uHXqWF=e_Y6e2M4I5EZJH*v1d8X{;A*KW%W5B;)|@&4N;7d&vqbC#4#%^A0!L6BquWXBKby**RFxU1`g~`$t<Tcj!g$Oe5+3LFNoWDN-|fCmsc^LsY^_ksTT&|0dN)JIAYB^uXx;Byw~wu4RGqpS8;AVYR}_t{2wKp@POC_5!quxB=@pvlIo=j=KteOI#ub`U%gj3pn{&{j!x>h7(EO0$6}ZeKEKYW1As@>g(Z!}8(9Pakjf5%!{9M5EOCtkR#VlTssz?2O{cg5C-fjG4;`;ZeJpUvrich(*5;azy=Dp_09m^daUvRFuV_Da&O+E`{n#OX=1Br!f5`=#X{e1Fvvj_Zh9MrEk-7n&M?H|DqSrlW&IpCZ&jt$&^IGkfNP7u@E&c0plSf`Mt}pjcM@VoDkn&c*E-&Ecc(P9~nG2q>*m*`?Qo?4<`XM=&6mup*DH9e==c}-V<(#n0;Oh;Fr<lYZ07>J;Gail33MgB6l#6X?FTG3NK4>PlR1GT=MthP#=hscYIijkM)qVeOX7?xY!t^^0th%c$26B-~yaFON+uSE=%v!$qyTRK-D_a7Z`SKWw;((#RQ(eO_RCW<#q4V8!(aP?vDU9a!_u<{R3iM-8A@(Zv)fI0K?fsINao&({rmWm8<zQo|hVl5?8DNjPWr};@tbJ~ufdICl360@vOlE6yzzq$q0aX3vL@_u;V=-4`f==1kGdTKXi&OOE+nD29detMJBxXL*v3z{lUr=gF(Db-l9Ool~=Qe2)9rYmC9t<`yNf8_Di(UANt;zU4mNK`FTD)VOuX9;K#c<Ug_|a!>U}-!xYl$?;OwSpPu8?Z3J|#=D_N7cfwCXh=UwE*&@kOXWHKOD6t1hZwz1!nmKs%p~l95(SV{i5ef^Via(J>Y>-vf}!@pT$=c8TDgl&34u4C4%ZrE<4FgZQH-gdToRPFKn%O?2qk`E3l}$L)5k1ppqmTDI`P^MO8WnxY04Yd#cbkQP7;gEF-q3#P$Vu|4c2++MczHcd4H+T{+c{**Ha=@!Afml<_0ya7@K{JOWfH#+KR`Gx&rRoDAmZ6sSvd&W#6nvoXFU$%#OdjA-GyVo=h4$?+3_wwNNB=**AkQ`0%RNtN!3A9@g%gU`l+QO%%L^gD5%>8uO%0C8C-RA)vE#OdLj=#iGkEF9M^p?Qz=S69A5!~ud&Dt}`5UccCodXa%@&G1MUwG<AiBYk*_XPL~Xr&OdDnKc>;uI}HIiY8LtA;a-qP0kVK-^Z)kv+p9Nj~{NThFja3$H#563uGKwJHM-YtlFJM}IvCWKiRhF<`7qzeaDW6bw*X>zmXBJjEP>Y9dfyV#~Rbju5bY*~Zl%`K^0O#*~)HF4l2)xs`>DBSf97(*2?!e0&O_p>7Am^sXFEC~IUYsRx-3-`If8$$F{TaWjA7#aUSoB_F`t^ACDgC86J)F=eI$Cek6zmk@70hZPVZ5L-IXyZL`s8*z!oA1+>v2F4)EgozhXs13+{pdKEvMMEi-#4^M6dvU1`g*JG&uC_543Y0>rAji#_E%KU^eGl>gV^lD(sOc2Jq7k^c;^EB|d^+krRanUkd*RjbFG5ES#^xOe*{Su>*)XE@WIR{Q?TVXj#u$<NIie2UE9QO6h_S5A*%Z%R0SA=Fy|e@32rNe@W$qxBSsh5D4(AuvEv9&VeYy5&vl00!h9RVaKdiyt@us8PM>h!GMzv}b$F}0>0SOlu;?lwaEUYiuK?&14jY-<Vq^#$Lg<iboo?ZTXip;;6-Vq}*i76IT@~3@-t^~@k`cF_GAKhdo(|qKz0B*2v(0iEVYEFw>54#X2(UYL4?JIdD_-rx)Ln%SF3Z2(#YpvWk@-N5V3R43Ou}<;oV3LHpk)qSG%3vZ~d^Gfalrts{oXy#uJF_(?*UE7ZVtO`=+ju_x-tD>k!t6U&7B+2;B*j3!zh{DnY~HoCMW?5t{0a6jTupU4PkKIRzRyYQrs;eT`>5~d#GiG<78INGvA;Woqj9UvNW>mkN9aPZF3gc;4G*|*j1#-z;aXDp8D4I+{u|}Mj@FTV9hd&+X9$B@K(1;Ann2)fY4nsULMt**t~^gx&1rkXbIt>dfF{nqi}voaaZdF%{`YhV%!y*r8e?0Sy$4bL&C?JFG%tBz3&BJdpE=}`xI?Ui7>E2k{f0=aFFD?@&Fz*^?iPiu8WY{VGW(`Uk$ef0G^QQT#ofZ0rUbY|Q(d%UkvKx~2%8Ssl4J*PCG&$|k}``|iIzcs>*ZXpy4R<{X?&vdTD0HG1IrY)=+!d9fFEgbn)d>lqY%W$j(ML;cwqb{ntWTZ2E77@f8>5k?7K9dN*1g6G{}&qu;TtbHA-y{%{!NRSp4H???dszmhaBwt#Wq-_SF{SKPphRpI*@|K!V$X+U2br_<5^*Tgwk7oZHi?mjxhDI@Fr0iu$PfV;}=VPi<a?)6D85qXUxgi!-*#DmIGNP3{8-EDRN6OK}2FeOp6*?r47s4@<-g@nk0_XjtvSpE24CuZjRF5<e$|gr}x@6t$FBDL(vU_IZ*pk#bI<dosJwVE*rLmuLB?RJx@r3jp@Dd}Ej6o?Rk2Qn3WBJ>tJi&H~7>4InB&v^pW!P?7PI`pIOQ5gO9@!5;xcdx9r(-r1AiLyO4EfvvAt+Xa8`?%lEsPx`|HTG)4^K7S3;Wi9Qgb9$(8OHg6tUSSq%k-(h)obw+0MgWgXU7(ec4Z|KW*gd(Ems4-TwbibF#SiGWWVH>F$#!LCy*tQ=%EM<OcY&?piHqggC^;&v3_(&d3dB5QWz($^ynh9Hi%_%eh1h9AvmE%6h#t_)O7|o14q-FaG5@g!eS|eG`0la;inemMVY4XH5+=+XK&HH7u!*+jhT2=(0t{-t5hXw8SgJWJ;)IjFe7VKLP;nU6?D_yEJoqz8#*2hKCXt<v$|Og4%P~`!NxSCKKCM<D(Bt@S14D?1&r>sMO?NuG`k-{WXI^R;GZ7L+VRB^@`7Q6+R9_fGR?*7C1@t4)DBQ`{MO~THc^{puS82x25`?i{32PCml^`-T2S0h3n<MbmyH=^t1!q6-C=VAsD8si+B|U*K1Pcc#roI`12n%1|xrPfpfi|`~L%ci{anuw+cZYo)6tMJP3PV}FG0FI?=3s-uk$Plq3Mtf!-c$cz-f$yO3G+1CMG}?7H$}Ut2%iWK5$)_$hlg(9D8hQsN47aZ+Yd9f)hGHe=aH}}Pw&9f74{afs+%>Bl+Sb971gQZ57lDwc}z+&Q4UN3ih-G~yy^Qh7+Fv;d02y&m#&qjimmDFz17bF54EO)bWFlTgvmJa`jqju$Z;_sT2=r#zcG#$Q3kzdAbGDHMT{n#%uT1K##f0=ec!Q$W!RtIQMMzaJtR{?Wg|$Q4d9eKT#;oV_^9x0-coL<{8H>yrC00Iw(~~w;n$Ed*W7CD<Y<(IZCmSWzqrtdi(M=~yjt!IV<L{&poZ`jO((Z1?5+boW@XmN6XZTBxkU+rVAC>+sNaP$Pr-Rdz%D7O7fQcYop834uEuQ@o;`+FZp}m=jwnbi_aVnZ9hcpV6q#N)rEw{8Emm^X4&56PJ;F+E4BUvuY+UX!BU)sRE_m5Uc5+=@>w<9<%5RP;eEqqZJMgq$k*JQWb^FNs>^2AF6OY|O==)HX5R$LBK~HBK4}QR@<J(pNpqk-{B`!W9UvS~xD`>}LAhc?KEzu(_LnKkn{~B{9W%;eS2NZUjlbX)9pXax;&Wyw8(GxTmFmiRv*v%D(irXDBwUSG?jVx+LJ$sbSuHTN}p0@vOoW-9YXz53O;oX2^)D1u0Lh;P<h=UN|)XS$rK@AO*^;|uBHcZ{m#P^YYXZE=ho}J69{7uLaeV5D~bAv)4O;BeZ!*LRimqiA0ODOSWtUPA@oz`G?mEa*wxkffLWhmY;i_C1)+8+S(BuRXO0w;}Z$c0>{@g5wLt1HvTopx?H83O}VuQC1dtz|?J2yK4VL1M^T85^Y7Hx?0e=hUf$Yj;||)Cx^)&X=z}=eme~phH?ay(y$`XySr8@+`paJc!uQdY?qdtJV4*bgg@S+x!JLPt!(1Zh!kew*en08V-!^B61?pSQL2b&ebmIf=N6^KO4z`&W1@tSA@f05-e4-q-JG;%UGQZhlhAnsPI|T3+hwZ+Z(HKeAA}m4ZZ0W{+2HOZL&4xqEuF?O8`O9r7WTrUaMW~6>M4}AP2EqGoaQr7IHAY9fTyCg%l!4Z(<vZLQ3H<*DM`-*1QpPG3adVIRsA3EgRT%CX+@e$Ju>6l=UFmcGu<abhuu*A2_A!dBF(31ZQYOM;RMmA&QJt{)a((i}a*QDe4BB^J?^+%jrnRe{c7RM2;WffB_P94^#_}MpYDJn-}Y%*c<G&8H-rMkGF>0vo*U2J|`rz2C=NtJTtLolgJT1S&(G7xM)-+M|94v{`e}Qn{b@Tlp`})Dg~4$2RxI$^tz9eh-P&S6#`n(eL`-6w!jEc=P$h`^N-Fta)|I7CuTudgJaPx(1sHU8RI!7F6fV={sFR(qym4;4?{!Fj6(C_ww)og!Gs)-A7`??gy7T-NfR7T;<FZ)rX;DIOoxEOe}tRXTvvxKH-A#A)wbi|eq8j!zGgqE{^Z<@M4Ude5kw8D0fZ&{x{Tg<u^oP97mx&U46jNZPGrbEQpl*_i~J}8qXL|KIihLntAKp_qE_PNldwYI_z`fr^O5q*LIM*j)qax$2jHwgYB(quvt*}eC83x})YX;dJE7p9*|fpvwmwc7(_~a|100&BVKzmTH)aQ*=rUSmV=b^4J>NMDl_2obgGZx;uT%S0H+QN691f{C4$hWb>0pcKK+P>l1Atb-=r;sr=-?tOaS$p1?v>BVd)_gh<c%J_R(Ll2HP#x^x4@pF7S3)fl$LY_W<GUhPZ4A2DR;;U!P>>7<QC^<P^$Yxhy}Vh`MH<gm8mXeGjtJP4s0?R*?Jl)PkFf(=vu@u3yB1A)DA3?0SOW5!f)nKkT7XOpE7KTM6@Vso;iX_V!z<1`F;F8qVoDM{7>*h!X;wMRKk~A4==a$Rz|32$SDE6gOOvm?$(J3uWwycHVfSF(mOZ`VhzP`p__FnMDCC&v_zy!Cf@FYn5_Tl{5(BgSGH}=T$5uJ0{Oi>!bAq8Q%GFfZ<0Q@+z&t}<qo^F{y?E*+6g(UsTP-sPLd&oVvvbouQvAkRfGf9AKNZKbwZR)P462B`wLLwfw@R1b;s2zHbM-HL`O!%)m546JP5v4Yd^qo6zBH2$IR%^uPT{k?ZpRV#7MM9EynH8Coe>7)tY=9pRyBk?uwR0h33x6%w&>hJ2ghfM%Z{topF)(6@L~U<!9}*1CRV`Hc?cH$G!o&#6Y3$;ZBlUDDn6LhCwCGKso`GgYizl^)i-KFf|KzKgy?CM0g~nJ3K#o+A?aX^2{+E%d=qtE*31I5(TQvn-pr}-B8V(#+N)(ajqE-(pmA*)%HtGpC?n}HlPwj!ojb~;ROsn3v%nU{%XHb&h%pxP}87|*$~rG#1$vfMicNC_>hsV{*!@FUW}gFLI5L^XWjMudypConx;60bCt)?=E)PY`hk^kn+`$?pTNLIuc<+!yHqg<nNxs>=g0lOEo~Ejr>)7cFS&+?OhCeSQpJ!>Tyr$I!IkMKZ*(xgZ58%W0{~Ea5xUmKd?_=nu{42YV=7BKm&54aQ5A)gjRt$6n1kO%so?j800XFmP;U!VdY!=-hj(X_zm}p&=yZ|W!f;yh#C5e~M{%0>Cpt<@EV6exGMrb%g(v|RlMGG-EpP?w7ku&r?bP^*DuXP5?9SBO-i8r=Cd9~*igmk=fM-IFB{w-L9o*X5qtX|mr(DB->BZ1MYNJ4{HHIcIJjj9D@Jb79e$%E$br9PlsmyO5AsIG*U*xJj-HzQ>j@qPQ1v8R%V1d(|IMr}i;gF1y5g>4d*RU8naqPr<gO*uLv$q{}PBjaN70lGb+b6ZIXqK8rCs68+I6q@I-SMg}gs2Vx)UXw60T_OgT!m#T61iwH8f`?tNUz+0J+nQYOA|GAduGjNgKmdAG3{9?gj-n}JOj*GiypKc8bdhNc$5g)x-JX5!j4>^w6Q<OT@9G=I)o?E5;gogbvglXo9qM<|7E?7xzKQ=qbU0olw>?wMXm7J&2s1M`$~r<*w%z!T=ftXP;86y!1PS>ikEE^B8(r&SgKB7RLPJ%kCp^6VR_i<oySs3QbH@kz_1w`ALG?DBl~5-1z-*YK-iqcKs&GuE%HbOoC*xDfudICPJOwMESvOk;qV9s&cz~6vblir9FKH6^VoUx&^Uffp2;cPgjxZTGV4n9nBE`~^<+pHWXureELX!Vq>l-B!aAt27Jv9gB;u8R9^`+rUEF5t6Q{h*5&S|DZ(PUCT8x6Uo``fNziUN3a84IY&3oK_$rfp3d+Cb$@I?y9ZX!lu$J*|O4{Qu;B7!fJcp=<bI*nm2v(B98O&}46KC(|ia9ud(Ec>*d0a59ht3zD{o^5wHqw6pMOprg=_Gqv-rAjvf=)rv4<8aJ&@1U|ptwnxusd-={eLG*hzbD$QJHl8E(YlR`1)QvxEHYZggQxTUvw&2V2kL=xhw<E3{9R~90x+jir%x|juH$3URl}C%Sn8B4h;T<a579L<GNu#Xc1Uj-=|ygb1VeRway;}E44#k$fQd8k0tM2o64tP4zNh7R{qpwRJXu0%p$mGDZ8hOPQXGKq1l9HIpn*GyVt`MV!8~66IL<fJBZc2&Idc)fFd3XY69`XaN$6ZX{BG`|UpqaCGEKs?qUy9|3kZ^i+)8+s{AerHYF4y{B5t4o4F8)%VYJEA3aQg!5<)yxGJWdkIJeAk`XaX2c5~(&<U`%)<n%(qk54BwEz@5sWLV~Xvk?7v9<I~A^g|YC-8+D-9UcS)H_rP%d`aPuhyv=6!4jU}E`mJJ?3{?%FHI7>myLyQ`+uzZ_5Z6cF*{<_EjuG^hJX#|{A0kJvxHYK-{Yoj#l?5MJ3117k+B4?xo!4`Gj9!8?vWLbNQ}Aj9(TkVBOI4zK5jJ%6A`OW-Zds<;>6Jxuwgh5xWq}$BDj<cp#U|;;}{p#(oTv=nY2_Df8={dVd-;^iRIYj)cG`UDiUK5iZvpeLC{bOaPf*+tGPbx)UTV*nZ4eaA@J?8*@Gqwx9^rdCDXVOHkI0JR`q6qvHND#O+%$%@M9?Dv@@^J#XP6tqkjah;rKr7TayTI#czUv6<u_!IP~cdTLp2^jZdSP&G+GL^v-T?*|+IgEOttfdFfH~oNPHLxA};T^9CC-rwfCXD8_)xepx<J4=4r_`Jyo?n3!_g2-pi-p0D&hFPTgk79aMa5C~X#^(dO&O812O5Ra?6fYlVAh2X+qmw+_e(q+Qwym&a<cAptr#~Wt7)uF~Ud<b{&h*uQAFr9>-S9)0TVirYU!Ie+gWPU3bG)6T<V7(LVN<5pGeumF%@?2g?V|5<G41E~X)D^SZof3R4B-s5o5WNyVb{I-M_?Wv3xD2Ar0WAq}*RK08Qm%pmAQ>>|4i}P{@PP=52`gxGcY`oZB25&J0-2nl>Q9VJ^`F2Ou%m@1g!q7!z;(m+aq9FRL7dioq00wIf=j>QaS7+)42ScOUL%Nq25_n#7<5H7w{=q<yDIdFyVZKE5CEbZ*p8~ED+cW^O~w5?Y2bo@PK%|5qE#O*8E?EOR4Nl6RHA`BGvMfOsp$bf6zR-PU(RRVH84#fa^w4IRxiRNz4c@3UJ?+4`409rJU>V~aL;YExjJ~@+OQmdKyFeNGcj<;jwqiEr<Qw@X~9;KH@!EdDlxfWcE+3@Nj+?_uOUj_e!@tw6<~mrHkP=UO7u)k-B9glN6g1N_~!|?8p?|1Ya3&r8GD`$@@Nfpv8}5_%4r0C7jJtQ>AQF&7%gS)=^Kt124sgdno~%1cpdx!QaM-&s3R8n?FY%9y*gvZ&0qq+v@ymC=ALpHSU4oTD+C(K2YLf_pW9PjIT{R{D)5qzH>c;jf{Q~JmmNW#{!w<huSPNi1`B^NR{YPB-1ca`NPa0eyvu6_SE{A1Ae@5XLj}9#=LrG_BCSqB$*MaoKQy^*v6z&Zhi_(&p?_tKxaP7p6nc=YdE776k(9EMa+JE;nJsxtQ6!<!?4&#k%9x|OA?gR%Yd}pzLh{#~X1YmshWM`=o4pcYd&e7M(CQBHsg&a_NMF_)=kJa%g>6i2+2JQ5fb;3w!HBn<W<(`Gig}q}&__<GH{r61m2g*qJ7zEBHxt~k7s>5EA>aeuF)W^Lks#o&IYA{>LxA{8O=U>_LfFY2v6Y3tOa}J=5f>AzXQKB_!2q+}S)71mlv34FSIH(g8i>R^fp#>^%o@_W)*z6y%FOtM$K4K^C=LX<@h{C&iIoNqoNAaGz?h+Z5at-#jG%U(VHe5CAXUcIeo?xRY#@x5@$(!%omJ*mfpOV|_E{SSB~iqTM1=OdsBI#k)$ZIN0W4q-1>Ed)*zA16YyE1}CuBhYVl;t$N||eA-%=z>-VbkN+EE+CohrhKkyivJ7Bb*~sjm<OO*G5^`o!p_Mx#W!1S1*cE!%zx8wbNJYxw&~(#zdCKlAd?r-JokFSJ%tPpqqQ;o&D`t-W&oZJ<W_`bkn{4NRT{v2}BzVV%4{8*R9=ST>RX(0~ZGIy^uLZAApw`KvB$qSA<x-#1kxO+RdLj_4glXq+z@?pbdGQw~>+3!>gg_z<ktnV_T>vvEHr<qk(>v2F|#OUkaukxjHw83Io#(<;p!C>_?+bw)jZZrCL|ef~)8IMb7mSBmd&9owii&=Iu4=p&nwF>+-4SE>bT3>kMj&@p8JzCvVd1sa)}afY{gT}H_M-kc7Gwu#T#<D^X7>~%ZYU;pf`-MZ5)lnUB*&l_qgH^IiPufO&GU^pI_4$@Waz(IC$N<m6LeKs73pn@^nhDtCjV)vc)agydXiZSu12gpA;xeon4%Z`amLBjc)4#9%RX?O-<Q7#7-m;=OVz$0zWwNMQ<Y_@_nmI7oSDR_X*{h2dExDOZqjA!yRYerJtNS2_aR~u1Md6W%(>MU6TeH7Y4KYnf{AcrH|T#q=uX`)L9Cz|3`==d%HWCh_yJNsozT81CZvD2pXb*;l70B9AG?`IQ5<H)l-l-eghtozrdq|LNz<6A>DhF!<tpvvtxz#A<(|E=3rDShlL?lnD(@s?~;$70!zuKABJ?;9Fzv-T>Vq^$634qkMEJNAAq1+Q@$Z3=}+gC_oMNSax@e(|wJgSQz-f>Z#nX$uM^)~10`fJ;yH>*eyx@Cq(6@Bp&rP>5F$T9Qw2V&o#Ag8vi*lkgV-a7aFb@`Wadi6TKjkbnIVoD^Iz<#mLlySPZ7mO*5l!~bi@2ReS$RwyP~wjUK5VuKTaFpAj$|HCemv#AUz6vomwm7gGl#A{>{^`Ha*3nG7=;nxI_2{3OK)aA~U-Su9X2%)21i2(n;4lCKUZq>gUMh*?z$5(&>+%|S^c7vG_abq^k@0#GPd2@*Zdb7`O73eUTOV}5(<b=4%&Dp`U!Uk~nd#LJ^x!q%oeKU8y_W^b8WXtG2Ve(p$3klNvGw&SU+=$-0aCgfdO#>d1)^BaKCYXQA8Z46CKat#@_6tCE^W2=T0HohC;5G@zCI+#oA!xLA?Ax980O%6XI{CAzytghj1Bk||40l2Uzp0nGoQjz}OQ$TuWGc<FvCz6tLE~%Ind6UiP;w!*>UB6@qd?zg(E_xW(qf_`j`Ea{KNi}@o&XtLV!9&v2Dbt(+M4mpGp%<Hat(N<qVmT3ewaK^vx>j0p4mViv(h_OutWg<b$&*57e^wDB{MA}GiztQaObJ~yq)wFy*pDBO>7}c)Jic|#R2Fx9ZjWAjF7XC@-~x9dKr_C6pg*Z2HWn3n4$nC^h%p6&`R%S{QQ=Vk5k0DEBWP$E3DG~DiuYy|LiRjdyq7+XVx1Kd8Xy4{L?{BC)8emd4%&0c`J=3J&qOZx?^V+dR&@lccYiF!2*pWZkxZGZ_q0sdM1sFo7>KXFbGy~uou*+Sc3|MeJbP%%5&bP!b$?_8q*nC<e%EkRLbK?DUp&6{A3WVtjOdCH-#G2|L%bki25Q`4Y>^a=%{Audeao)xk*Qs)XN7&!p1CUGQro9s-_=<MA6|=E$jw?45&zGFQTW_l}_6;I6IG%WNcxFrCR^PRN}3UgpF`b10ms-Opnxu3W6IqPek`b`<by>{iDJ-$zUiX%L?z*bpPVs^mGR1HjRw7Cio467wRSA;9(RVTh8OmtJk?*i$<5dx0egbn&t9RTv39Ec{ROi2SUNxs-hT{lF`gU-bn~UX&o#C4H3MY%{P<&2+(nV<{+-Wcb1*eI4t5C*Kf3-xZ90>=h`saSBa3F+GMc6X5!K}%BTqFG<E#m5!`j9yBkH;4+ktD%{+KF0s&(q&8Rt3hLtk)j_fG;wTv>L5)2gHVvam{$e)^=RVFYbOx~G?DU(wYFi1#G=}%HWT!6;SkcPncpIN|{prU?9CtB#S?XF0Vg9rpIY$oI5P_KFDy(%!!{Y`kY`kU7><ES>|d=!0tB^ZS(51yCcwil&u34madd>Y7{NO;H3;YfoLeOuH81>>}vii{AeN||qf=>=V`s8J`0y32M*=L{-=snXvEK})k!@qdKSZx8wzemOeK`=)4jq!Mh+N)3DYR9&ZFTe5=b9jAXGHXexfx<;&ei^JDYW*LWwb*6u9N>w9+8V&~>$>lKRR=VM4a&rSSi=TDlB1-X-AT3FVG;mi@H(kkIX?l|;9K8gR)x|?)65>FiVn@LoEQ**FqK>CIAY93>l@Mm2SwkxZgCzp4)^h+hyWt#X^S2C>j#>@rnZO{K8BJ%$pe*MD_xhYeywh*7@xn|4v6sF7q$ak)1w(&})_?!UQ%!CXG+n__8Qt#IA1*ifT*!vqJzU*0UtS0d08<E{@p398A7ZCQwhk_o9y~)1X+6u6Cw=@aQ`tngx5@a%WR33}XD75D^1KJ~&u{cP(?<Sth??^Nj;XTmj$t7X>`}K2zc*hZs6=HJXOC#k9HHp|sOP@b?453!*LC5-hA#{#a&nM_4+6|o)(VrjG<RaR5pv1D*X!U=4^#T7$!T62a^EG)Jf@Dy%*6e(Q9&961nY}<Zl;nfg~)<@<2p*2>v*B`=hD1`y>d(`#^a*AXcU)VP@8+REY8SqDA;>GvF=u4nc1qbld~?=)U2sLwn`r&3`FyPSKc!TQxa~J-*0cz0GtU$(Ny$aOlpn1C}xeMTXp#oi-2O0_pJ8}H^3zC=R?9rRIxaCfFY`mR1x%u^x-BEl=lYm(giJs5-glR=2a<k@d1q*kPH|c4IL)f3`-3X8nWT*T5z$Ce3{mM5h~LZ3`hzWJp7!H{qI#eObY`c3KQ9}_KSoRR7_e%gFUv)<7+KZ&WVpL>QoY*S`Xku#u`!RXzJsCtltt^y~cJ#BSU!PHbIlM371bGAPn>pm#lVViA;Xxu2~E&9c<I@REec03;7UGZr2#)@clXmaDh9Oi+y+^|A!cBgSF67!}FUTS}-|U81X4Q<3o!<)n(G&7%sWI_`WPRPOxOi&{0NA_nM=Z#C7sjlpj!p{BD1y7H_v#0EA~Xz^zfqVY7H@I8_3OB@lX=EEkr7;jhTXCJlkf#e94QXe}T|_{m8LsxC>drW-4Yy9s?{GKsa`7(6-49t#U<!HkL#x4Gy!xVOVVslyI22&JSKsev*8S?KiEaBBCWb;unFQls&1U2d9q+Ze?8hVV|GyCN!C*^tkpv5rsN4t)q3qb0HA$#0MbdekCagwBYEksS^q_=evSimgqL;b#{10Th3I4B5!aR`Y*wNOn5G34j105)MPhPW%ie)N4gn>0bwZ(Jv>0^`Pa7CVEQtV*t%&b#l~MGTG_WhfnMAN8r>SJ!x6&TddBm++gdAc8h@?>nmHJJsgZQ8BWgGeT2p{euR+#T9m*uW%mUB#pK+5gk=kLwx7~{T2kL;NYGmlWP~b7^NA`EPlF`U=!%M-n_T@8%VK#~$FhC0^y%?igsGI+<9p%sNJy}jChv`w7cVuE1hw<^&9C<}NWU}4E6yyGQ>GdnD;2~e>11;|%5?lzqMa;Sy%i3NfnG+JYjPICFupAv4_t!%$t4pYhfR^!D8fmCTAdOJKnbvOFNReG0~rgocgK`{PkPg}MO2!yB86mc>R4?;MBSsg<8RxMPc*U%#oJQ2p^KT^Zq2^Yoe$3i{dN*Met@d-JQ?u-%mLKZrx%5o>d}2==T?Tc$Es+K0+X3%z4d#SHKk(M*jw-e&6-OT2$!&sh#1J*jF^Ym$De0n&agDvZ{-^gDYVAzMtJuDX{JEykx}fJO`Kyt05sJh;sZmsa-KP&xjnGNGLDWQ{Wtn1)Pl!D2VBEYB*8^l#L9Xol7peiZa*;=%3~@R?j@}EXs$E-UL}lOXw?gNdj=Ejb+$GoOU2x`Y2Y%P+4Htl%Trru5{k!O&G1POdXD^;wk0Y9y70Mrl%jSV)2SHXPSl4u0Y2F-K}UQwQ&}zU{~EnYi`2X|3U9i+jON3N{@FGKW5&bberBq6pA$p33giPs4`2A|kQG+!d)II+x+-0Gj<_~yr_U3oG%NKW|9E!2^qKWla9-vpR2u@S>mVsEuxPTh0rPJb;+&_x2V)ro2JMGn(M|hJj4g_`xw$E6mK=-cJ;v<^{Ri7WI2UvRv;w^XOnOL0c^mD8H$bYeWhg-U)hIViXb?FVEe`<z3q=Sm5te0O#6XP%Fky-sVaU6ra5xYQ9EL~XG3A$_hAIhQVh{>VB`NN?Z8J}|&7Qf&&qs&9x2CSG&c5y6eRIsRwVAc;=DgD>yY}5J)!%71=gb_Lw;49x#Z+DED!2D@ySnB_1La?=&CNdBTb<phx~8uyWBbO9x#rESccpGK*4De#cILEw^Yy$MGxkmSw^wp=xGj4(KbbT2U!6T(cQw>}ZHdafGJ~#lFP6bwU*1l<*E7*yiO+4Zkpri};h{k>7X*I^FQHS(T+Ed4Mjwyg*t>0dAWC_mdd*c-m<u`p6@wNVA{-GA3BtuKOy_#Lt(U)8^h;p*2#cV2LTb=~pxCldOeg^9F@|=^j6xszR*r~7qNxGFF1y@bZ>*j9RS!roK#*VoK?8&J|5oSs=3du!otr~mXWfv!uVd=|?GMP$NCyc9qFh*8m;h!opvezZ3qY}pbG(_*Vw8tqruuMTcxhV-Rj(T1hFnx<^0Wa7>?VLHh$Am!8K&6d7tR-YzG%G0ZV&crTy!C#LU*MQRm&EQybBABO9PF|MPKml1;jO8s}#rFn{i`r=TPdiadA40F70vwKmeZ&j9NU@fS`vnckUV1v2?xg-8W4$u<ta$-PYYRWt!fc>wZ_(?`&PSe+6FOY-6r@YX!!hSv$wPz*x7{2HLx0W{#h=4LfgN9V4U4>$uRTJ~|L3lMIf~G<l{8#^7_P3^*w{SzuCfv5I*mxEauajn9HYxme3GVX^q=sPfSuLy|cEmk3`25tge$mwy-nJ(*0Sk7DidcrvpGnZ;~X;iSqXr_9E*>hV;R;>*P%D#diV9AGa?gvY}d{6?9ABB_Kzi?U3NXl&F70kBv=r9F6+Ctctwk&w_x3hu!INg)a5DS(onX^+Q~VL=or<gg^s6X8X1a3peYJXN8Y%tIKBMwq9-#)qZI=OLanEXXVllqze43P+P@L_$@tH7#J+ERM_KNa@sghcJ-xFkyfIl*gc;$&6{&0tqCDO6X(bA&r1^BsLx#ltN3U)a;fv80jp{3K3b)4IvW`6X~(RIlwqXW8+bqfPra%VcUU$4bb6%Vm*&m)Fevqt$?*gBc6hyB`BFH^Uo(8#6XPMdHa7gSwV!`Ro2;BuRe6M_SLq!Y0Vkq({aia^ep+Cna6pYHE-jE4X>&;TehK~@P^0-&0l63&Bx<$9_<YED29I0v!5yJRP_ySig-5Sm2E3<r|$Ed->xBAyN#xswhZUZX1h6CRbRkh#@beyLSymF$XLfVS+hQ{ZcjT?wsEYR4cio9un%(D*_P4G%Ut)y8^qRiYlybKp!wWvHfZ@U53lNTK2uOoEKn?DQY=GAR2XxACp#eL>6;PHZ8aK+!{Iz|COVq!pU-IAUYWW!RsC>oYBD(R0KsrT#hF5)qO5>%HbPx`I!IKSE#yYx;bFo60i1{kh=)zYgTscSAmU*Ik)V<e69yE}fD#eG4-TG-F{06Qc_hXNXQCOS5*j)f!XO>kOcs&l8E_Egu2%tpEM7=~@+rW64w!F(0w1ssyba1ju&_XY1jWLHIv8LeA)$e2_!!_%!IM6s&u9Ztlwg6$N#`Y$EWmft$?#0*>$mmp<`@&OnUF~L)W*`&{WgnkvfOsYTI<&^;A|}FHXVEB*g2;{0tf|0;qZDulQpTYz+qqr5~@KWf{zI#@epM$An#>J9vP#Nh)M<Ifl4K?5hD5^cR&Z)QcT6FkT^iCiHiZcIzZYcmxX~O3&Vn;0I;ZdKrnC^IB0?3FrbA4!GJQY362E>WLaDWV1U3!C1p)`c;NGx7`=p$X=Ax(C&PEEe|<Wy_R3}<8LfUN=!-oQl-GXgB5S%-v3VEcs#^}_p~W?+S^r;9kQTl-3kpsl*Fz%>Oj*|zJVq2Gl$W9!Gl(7sN+D({7F4`vVbG4wLy)B*X@D#ciw81#8Y87LF$X9ifq;NqRA#zJ>jP316$=(1#p1v{cv47!4Gncb01$<q4bU5bb{jm55JM;w3O!MXW08=gpy24h{c)%#^C6-nwlbN4zZQ4#r7IXZ@<NXXqc)|6uPUX4d>t1SztrRLczj`dSep_qEO<Q=CuBT}gQGjS)Cc3TD<qQwAaGDrqm$35lo29lfi9qk4Gj#@>x?V}Y>13Tm=#bWqYY*07^#d>JU}QOAO(+sb?K`plu{7mp<pP@oS2k+HUlW&<OEMlOwgocl}LziuujD^WCPRdRZ?wsE{y8z4zqkr`${e5tA?1)6=b?(mRCZCniN0<mF6X-U@%6qEJzCKc`{!jB1nlO6h0p!9u`zwY!UyM8an<VJOn68seEQ#Pl{l{U6+jV>4`L+2(wV!eT3;HFt=X9B)#=UzjmnuG2o_JB;hIaD0I+AqS>|BS?#o2c6Cj6xgEdL4^bf_3Ly+#GP(#H4->*_dKgg%ico1qYD^l7<Gn?~abeLAVj}X37?QuTq=Z>aK}A8&$NTuGyk?}n1v^So2aGmKG$zOwtx%@U2PZf{>5uJ}?o!rXsF)~@%;*x6*e_;El0_0>N2Ojh(-ebI=opdCu9bdODTb@5YvU=#BxDvKOr47+AhPL#2@JKh+fB#bwq0GevukJmRA&0hT-mE*?e*5%wjIlM=UTgOR@R%JjBzqYM&0i3b=zLKS##!=>g&&zUz>HZ_r}`4)8=wt8FR_a*)!SOdMmfK{dK?pjkQ@>`mV#qt+8jl%&p^W%UC{herhjIZpYZ2|6M-IO~<ZV|2N$k|1!H}%-qbIu5a_Q^E<}u@0{w}(mfrwjC01?Jaai!*Dv?JYPa_0{+!F~^F5hsx-45hXR2eZ(N{SS*s0lBk`fzGF84Qf$<F;Ootx9O=2q9<>8ozJ|J9vyW2WvJbLQWexz*E~yKMH(n6<{*w`0}Sbj~@a{?4`3cI=+t(q(JCO;ulWou<2mkDl&rT{C~D<2o4`EMqg;I~eY>Nwn3?zyLXjbv8&OYj1wWc$2YrzuJz@x%)3`UT$B;y0=+dm0N4)%Z&G(m6vTdGjIQ7E&Z3*?dvCR>u$~7&f0VHRNc-_m(kJG$KZ6df)ex$Gz1yjgSIQexF|9j>1dRISWBm#p=`-0&x696e{(0&nEmgr`*-Ko+3q=R@lz92)nED21UK{P3A%MXL2V5J#WnM$PFM14YwGMS7jyq@jVWuY00TB)ga<AbiD@m%2%o|U<F!j|xi+_0VUAD}N`NFv!+}s}u~1x;NNQ#tQz)dS*WoTIGd+xSKynFLu-=j!kZeY(kc6gDZse;>?;<3<P)A2c)G3nmE&%8lWvC5&ucPxqL>-ct5vWv^>$Hpr001BW19BK39FT`ZLWwvIqde_CM59X)$j^hb2rU$;coO0u%pik+0R(1%WH3Pj0t@u<QUzmj<hLFJrD_|UfPha?ztf)O6AU3Fxaam8y~z#H8yYc_0A<xM<uyQfF)>S-41*0wA@DbmQ8I!8^*>?_co0HPxZdMPGdmQ?#Zn)w5_Jj#I$oxrgnF63Mq~Zflo>a-HcyWjUSWLY{+Iv|2yli1M+ia%1Hf{Tq+g6e(<?VQ|Jw+xAbU*V1kzNvl;0gNHik_=^wvUja{$5{jCX6==cd1D0h>t*vh2lKN-It^m;05je`2~{V~-{0n2NWoVJ|LqQ;!Xqy~LPHHr7PSlfjeED}XN2#25jaA6|HNs)Gi68sAiaQQceaA^=33f4b=cJP=%2!%a^1fRFycT_a~H3ONlcgZ?LfOJmJ)rWaR?x{wEC`8^j6C<m7uw|ct3d)uG1d}=gA6J$?A=|Vi!We*f1h0RpOSHJYiZePiKo)o6Y{{e9QAKjkq%(E;4KS->m?ws>x9RQ8CBklfI2d-R?L^mqviB`o|P5F;Lv>WPrbz_`CkNSV!^rvutd#oPvS1hgD^z4*=2b@LfGD&GgokdiloxsG%Jv#%!E?*L19K$P)4v+u0OACnifL<q@4yV69LMgEl{r|h|0hZF0mV=a=?Y}cu8;Iv!G@$NGi>m;o<hc<lM?bOIsKKO-tY@!pI{kPcjT}IzZ?^RCO>@cKbT<+{re|ngt@T_zEiMSgFVI*~fmFI)Qc|1hpKLpEzJ})ONkY|#DT@iTMDZYP8Q+0z&AUn2$zRdV>RU;I<}-G*c`E_CaMZHimPl|CG>s|YhM}5kd`naB8T*%}fMaGy6O+ycPIMp)))m|E%xJLKl7=S3D?1n%aUfu6Znmame9BH_Bxx*N)}nkXewYgdsm(VrES1#es&WD-f0>X#|9n=OPB9Gt5YA?X=N?&*L_i;b7o5~I+nNPbv`hq8K&af|bGrt?hTOae0M?z<GC<oMS^V`RqFa0fAD*u?<J#=gbrxCv&p!N@j{o9zu!c(Eb+FgN!47Y*_fW$^mJAfk&kK|xkykz#dKcV)KH+YulW?&Z2RMk5m^tzL>1W&bW&u;pg1(631S^3?2pI&kHO7lfCgZfAVS=xC0_O*9Z~9Y$uLG(s(r6->Jms50tKzG}7pBys<oi}<LK*rzxZ~zB6(}X3SDY|sZ)wcaPznJQTr>Fg#c>Nc!WWf33KMf!GX9M|=I75)GEeBSf}~1PLH{6zS{;oPo3c$_jkOfEPI%ZQ;WIpUj)y+PW+3zJ&&y`J-!h`IOm61cH*Q#8fL1j#4*8~tMfN_ZT<-~WN>()F$^~@NGI%O?7n<gNYRSyQ_MC>K#2QRh#y$JkQoiQ`x|+N{xV;ImPo9yr?xDV$R&?eIMjzJ?_<i<^e-kpORZxLY2t+impH(rQaOHLsj{0ct&D=!%l(c2!`$a|aeaXVd;1D2){KjQFU`E=+t1q6|1+lu|UA}k~Rum*b!Iz&!r3>+)*8LhAzxf?W=zsu9k_I<@qa|?D(e0@QnuX=gn3w;FJ%=nNhrJ2m-VAA!EO-%FDHSCSgBD&%t6))PEn3c0oqX`7e)DArMs)i9M}>77S!tdn@<YoAm0jqLyTRJGYu0*%oXCV_epc~n<Ohn)q+&H=)V-6xV)GS!|2<>^MO<XIf;PgE2$#ABDOd_lDYL|as9rQG$Td9oLV~QaA3lT#BX2+;Z0)X(c=>nnrR_*HYa6Lu&v<;Gu{p)CntC#2qk#A+3Z;;=l&B)xKG2fpDxu_G-6=@~mQi7}!5<!!QDM12eh{h5<b}J~{&MG<7H5s0|IuFmk;i#U#1qHmSQw0Nzw(U{nA47>5Y;$6o%+>T?^MES_mm5@)EeexSRsj~qN+nyC1C_~lYq&1L%5cIoed1Hm_?O<2{t^gMeFDt5lzUrr7@K6!B^bqm)X~mFyIsqIJ&~iX9}GUq9a%8Pj(Pz4_}Tlnatsxe5@9s890HxA9-}%&KW*0Vt0M4tdutpKrg7$^5IWtC|&0hWs_zyR)!7aB*y4VnW!ZAEi8x+BfW66nApNd1rYI9Z-w9ryF{OhS)<AH2xcXt-O?FUU_Ct3!e}B3EUubbb47g;O%r>uh&p(OpR(N8pY6P9>#?vj+h_QzX<Pnb)2v@3s>n$w=kH2NKr1lDNe{X-371t(ElEcrBf<e`MT!R!BfA|Ps4sUcVndoaG|&t>Z-dsB9(gGHA|%_5a=IX%WfgT^Up4SGhN*cu4M2dHduiO!8iWFdKLSUsRIHKc!bD>S<NIOXm9coxVr9Xlk}n#{1cF^?^5NVmtB&K-x^*x6KfK64nm3>;$V;i77iK4R&rdSN#zX-%?u~^3F?9c-E0svmPJXOly_v>or^4YvlxhpMhq4OhsfcS7|AcovK|_}8`65;8s$rpRv4qj+uR`|GnZ*SemxZGZF|~q_(ca;oJ)V37{l>Am<JrX5b8fRP4W&8aXQ@sy61Z|~RI|g9;xW*`+(ppmdL0OxEk90-u(yLE;*_TCh{G0^()&!`RNRY9%C7@Oxn?AK!P}(Gmo!5HKsQkfH~{D9e-Tl`2H4o7H^AuT5=PM2TnmwPhehm!GHyC)tXTu!Fx1kFmKr)_>dpTzfE0M+C^Rlea!cMQex;4Sq-eqLu(}b5jv#n(1Sl6$G&}2LKIx*m4M?Fk;etiwo9MQhllD^vb^t_RZv}27vuFF<jPghupZPhdN+!ewCZ_V0f(y_$jP#JK>PXuVA+EBsi!=;_aZltv=ox@IX${&)c8fpl)A#OHeQeZV_>7AD+BkKf68@Ut956#-(Ms-oga<Z*Hg_^98e&4@4nu_!YEjChBBOzic~s1~xISxYWa3MoSImbx!6Fb9%m(68@n<odfC^meM*Db&Wn3G^`qPOt@9^4tzm$ppMu1QN?Ohf9ok9jd@WEZP@E%1DxtWNi(lWJ|6Y>bvOC?^$Aff2=ES2vO>ULY=8^k~s(rhdh7teOhGk91!+w-O8KR7n_Z8<C>!ErjSLM3Ek6aB^Ry%jt!$>BM6-KL2LHN6EjQuSLi>p1mid_U!*dD_GbL}bzu!F37R|Aq+gI@#~-sXEqii6D;AIuf9!dpgu*=Tob3C}LIri<*iz=6k9m)?WsHlvHaOHqa`*sB1?H9$*03ha%ZLrOhz%5l$bBt)hLQ+kAh2kjO3t3Gc?7dPUg>Q`{d0aCrkFyNfS#AAaQ#C2lfe-2_M<yhmX5s>R?1+BloWQo%}PLUT2Tn|JO+aT<4{ZJ?Gus6fJaOoX<nnVOqqI7W1+KD1`$BdrlleVxcl8WW7ULoA((he!RXdkuC`mm{LQ<|piG^=ac{Q34Q&Hc%WoB&zbiPz1^6$OiNp%~<LeA>#KAfOJAUTWwFhGlGjj(5_QPs4L|>I>Gr-6>}Ja&MmUS<deMWAdp8VCGBmoaBNCj>s(%mF4KvbbgV{=G2^z84pRR&zo^R3a@PVfPj|x;q+}$P%W2cXa|Zs})*nP65Bm@whPe>{->)nhztI)^uY(zyI@4eZfz9nlVuNPkxDwmJeeDdc7Rqph=JWiypz$dXeIZyQIt9+ulgJumP%2jt$m)7;+p(r_G#NXK*l-wDNuE7$)kp9{CCfspDwQ3r>jx1>R~3u*DXAfVmSfPF`3$uxR*t%Mo}n)|pj47pbw1ixi33@kk%BWdGtgWWz>KUQL9JzBL4?eo50xHtD>~Sb)4aSmS={mh@h8|g;;Chlnj@-#EBagdRC&~mmSSFF)5D>GBFlbZEb9FFkVIymYlJ))52Kq^oUk;!izxov*PSsqLl%~HPt5HKNH-<s`fdj-3AZd`D2bGK#ROoZv7b`Xt_zl<tEsveQ^pP&GF0&3%SQ#nI$6V6SQ)-cC1M#nKr=_j<RrJtJdXqc9`ix1w%27Buf!?1<l&dp-bTj3p8m4&up88Jc-QllE)WH^E~{tL>vQAmJtJ;+BGGT&aDsAu)ThBL*>yv135Dz&gEnlGI%A~od9y8VQACh~#n1USjBBzRcmk1cV#Dq~C^X@#MgA@i9QXi~r)moc*rvxd{?QGplaq;odb$CG@*FB=rOM2O0ANGP-`}%b^3!M>WGLfeOn<SUE>-KgJwuA>I#1e#<`adM*Qy@CMJtVoD`cj-)TuXYEn7z*6b&#mG(=bXn3zDZT~=2(u`+0KuoXy9_?8N=bR?*_Q*MBW6UKK}Sf8@);bcs%)U7EH(N9Wj4_g>5YP%~ymNu>Gp#77JW}^n6Ry(>iKj86^ba4KOVr!nrrc?qGo{lyMCs@%t%+HpnPJZW7u|i3<N6*BvR04ZwM^hA(-7HIlBdVo*8j90X8m!cej?pWK?t+UXaY7z(n~4EI6^wZo>3628+<i<rHQ+PteZ+s?drov8k9lJiCcV+1v^vOE?rbJWgE6iD>izzONH3Omg3eaF1%}KiM`M0Ohe>|ea$eGhlt=Tp^)O!{CNT&C9Yz{JpqOR=5gQLSd*5N7khJ>L50Om_Xw2kRla^R`I$lWLK9Q(Zpw9G->#5TbxqM>4{vQh!Rb<ANesB5L`i}`D`HlIWnnoDxbAe{Fr-%u}x=fL+r(4yGr<+DL2p*Ur;?s3tY9i4V<O5H@KNLTxpeD3hK(lbm>fqJjg|kKVD?B3VlK^N#7xlvlgj$OJHpSz%Z@sGN@I18>5exDHgky+`vQCN{Ba&ZD+`E#cOJWt6wFjgQBKvV3)gZ3fhe(A$ofw9S?694<xDO519ALSO;NFX08;0uMYhJaGD_@;8f)`Bx=Om>rOsAD8c~~YVc3->)(S#h###2%KC`!q&ifHL~tMFS{5@{nK!uY8`%Td`*hIe;@HQ=SCKl}BW==)%mtDHt>z&eQgXY-nJ*xl9e?1kg;&@OOIf>+ebBG}Eio5!9P)TXRXzq`m+tazyzqt#~;Y-by7NcVRv18V#_>2#-}xd$hf!yx|0IeOw-p>-f%xOk-YH^53sXYZc+wrHMGh|_gZ?y4F(GqhWT00Hfr*_Zg*XI>v+)4jAdW+fYI{k)WE;VQk5#hDfP6sa>ds!+(uDXIq*a+A0FvG+uMh#<vDc4#o(j-%vQ8vl`|EXP8Vcbgpe3APhOYJ(ZX`>e4r5ZE7vB+I}i=ost+BQS|i)fe<v2G-0qE+7r}UC?a;e2dSN{*p5Zz>h3Iya>*MWf!15OA*)px44mK)ATB>lGNP1iwe|OAMe6EP;0<!k#R)QV#toFv|2}IT2LL5{aZr?{XES$tJorduX2to((<ffn<ltMI0kxM>B6b02r|L%UpXmep0VR;p6iCM@)5UkNR{MZ(=(H;t86&)v}3$y^a;)R#x?!+nMtsVY?(DrbpC9D$b8TLXwar-3=CNz;EgCn=~2<YE%FeDU;$}VYO)s^d+jb6C}(ZW<If0+Z!_h~`Zsfi(T^RFvSFGpkdAX+`mpW9>WX2nVsH<}1JN8ciagKCAzoaCLa0<753eV^%)$~q&EJlC;7Yz1-h{XBdOl-?*sXF5=VYNy@hWCcIPuP>rI7Ls5)^O%1)W8)j@s-sr5$)Nt-RIQjz+k*pf5|o-0M_k%1d`2mjKGXjAVhZ$o1*>+s0JdX4AVp1ZhNhI$$z60|l3P$3g}>+7)6AVRN_yjH*plnO5&fwgT4Ln-;?({=rQ?Gd<u};o@Wj)w4rTh5_XqISrBiY_4G6V~{u*bV%fz=h-WD-g*(L-)&EcJlE^TbN?S%upiO&NrNI3B`1_ft7$;z$`bo2_iXZAr`)@=1Q#TVllGYELB+9eIYyeP^`VIzVV#v*gP)B{E{=`O`ClQLmzY*j47jLL#_08Qa_KhHT94d?v}#@-d?XO)BCXNE?I9W=Y$a$o=3*tP<OV4Y`s+$U5<b#hF(?dqk`K!4SL?V2qiOEUN_L4!OZi*PxOv322}TiV^X*Cs8QW%Cem<axmBd4$c1DEuimqX{;PWpybbz5M8qTUr+XN+lG&<*Jf#c!bRo{N1f+q=rMttQlt~rX*BRiA9><?50A)F;jURkKT-&BVCig#Uske}*pH-7k!K#?9x@yMbmV|Q3L)~WakI~C7TZu{sIVWft0vdjqUJMx!SbvB&U&EKfy&6;+Jyt4fEn#P(zk}-(vCl29K85UDdX~4Nt3&v&7g8E6}S?P9-vfBzT9EHYo1W<Zp9rj3`v~J%)=>tA8ET?#*so*a`x)KEdkElxR@|90K%nS+FFqU|$Yg<I%A=Pam-^F_uKj@<XQx#W@{0qjCd-M9FG{Uw>001N!C9^CBr@;Hc&-WpQlBwBuh1a+F&_^#8#$f&!L5sHS!5~fDDP4a!4Z=H>wt;A&b_mEXUR%u9Y~Eo-f#!st4q~Q6J<^6m$&rnbD<N=$tXKepbD7<fL9O)DhzXph&IoN3M>*7gl{>D>SUkR2MTG6faFR?=Yez}-bn#H?0+Ls8M;am=J@QaYuC>k1KtYIsE65NAj{s!_!2_;+69A0($KW4)8^?Z5ZMx-^T*6&8kN#*M7Nu{uh)S3UXrfX!!iJ=Ug>`1qRrcV3@;aUa6mrDiD7}>hkWIozbmNw%uVNvi17Ex)?<3GaL-dgUdjt7E^(aF*k>dXu-K8!JWg1gZ9^sJs6PP=P=U}~GvUtoML!jrlzv6N`%lc2LM3oh_C#)JPN=z#CfvYcWZAAYP!-$hRdg;0^3n?!e;7xBtih5t;AI}XvXx&;$%imK2yq9e@KxIBX4>rq}kh?`<;j8&y*|378wx(uKhT?~LJ~ZKL)*qw`CgTsT)C1v00?73ZfJ)c@_z2UD<$zi!J~X{a`nChD%0$IS0YqXZs(y!0(%Aw;^K3S&V6dAe(;%P@Kd8mmm5Rv6IYQPMU9ijxa96RpuHFJr>w5r}xD^Q3sDT9-hMy5vQW@VBfSzcu5ipKq&&p7b1Pcy;SPt>Fniu;;aTV0_sXJ^684TW}1`PnL>uZ5@9P%w;uni;Mw5X+cC0uiEt&QY#js2L9ctGv(kKJUo(O(P^sa&<XF=T(JeO624>63d*^Q}zAwx@?|HcSE1FkpZ{2TQ%n&NN)kXC$2D_UY6oE@$N5!xI!yzPE}*vEPB~NoNzl#Y1cgmEyf`uaDsrcvL#BDyLI{IZN4m>i9>SJjmCkSU4t`0NHmwiPvPU(=lFevMwd8|Mz%`Z%Dr%Fo`oL$xW}>@+p2;Zjud(_-A5WkR$6bK*mfp-Jz=Yz-XMHX5R4{bUkzhE-bOXq&mKaCSQFl2qTB-ch0H8G@pitle;U6Ya(^Tn-U)rW7QszA{nw*(a!n2>cTYDvua#ndjroKEKFzP659)BuvMsE3>JZ2%f$mO&K-i)PSL8O;=<7MLlnO`Xwhgjz56o#A>0i#2{FblxK5(-wcEqQB&TqMC$^92GwjyTF|9|#ld%x^51E3qRquwbBT>|b%**Oy8By+0{sEXs@eoPHE}S5mWPC2mTMuNyp{MwOa*LBGP{j{413=^-iVnXvRVl#MGDzF(OE3Gws-MsRtal_sXrL;^Ie-uYKhNQowAmvM=&3*IQAqn(VK!*?cIV6f$km{pB=d8x85;Dy9v(qfgO0bXlUP*Gp$r}?0u@?#UQd`seg^KE3A`@I9TaO7zNF68OxNqu8g7t`1Cx(}5@&VGrO^qi>l#qyxsP{}dRH{Yvfzdq&y*{PhtWFy1$%2OCc0+|hndM<`e_xnn`^py;4*(_ee}hi?ir)U4_yfj$g;i~q{b&FIRFY^8d^ZDDo(yBS4#xB8^hGA3MvT2mXtlAcxn2*bQmd3qmND9@!0|eXU{ItRL&4EfK;RxkZV#jI&^jGuI1*-IYVkBN{U}-?B?P8OeiglFts#*1aYR;or_Mh3SSlcThwmG!uJLTEV5Lreu;TQZ&C%$b8>d+SRpXzF6BcC_ZKIonoaOa)jx41wHlf4&qbKmmVF+_U#D;uD!bL{a)HZu_<#T<jBBcSbVK0vmsl<NR^lYvdbv?nc`ymx00U6aO9LKJ@K6M>#lW!-HeC83bmfEdm{q>+3!gOP3POob@Qo5DeaW-KxvhFjqJV-}An0~sJd}V)!Al+-jx_MYns^)_sz9Lo6;U`)5b<Y#Xj@PiDX!|7N8Zm8k?BK2ud;HFwFVoB3Y?G8(PJhWyxWgMY5F@;+80r|I@&4=()5e!K)bD<2_Pfx;uo+PBKMigci|qwgLqcMh-UjquF)?O${!W-`g}kYIZ^<(b(I$J8!R9)XQ(uIs2IGI?~uAlIe|&Aa|@G9AEfo96Zf=HGb(h{JrKnEMX{y5n48X?kho_ZD&O|qHQK`_Di&JdN&MW%_X8`!X3U>~@&XLmhhL@2idA8SxF++RsX;oaL~USXRSOJg_b3ssyJJZo$72b+Trqx0`-BL6k-p=k!AY6X>)0Bs%DCi_JMXU%Rp<NSM5Q_UdvP<&28ff*UpP3v$!~vl4V0j=fb*0WDfE?z%J2>Kj=>FHZRb+w2f;m@K<O0;m=DZ(;A@^yScH=a=?tb6Ea#;6W`ufCc%~!_iA@Qfv?sJy<8C*KKqVC8)usXi6bvZp+R}HHuK;(r+OCQ_DNogHOFHOqU(l>XoxD_6sX`^tnPL<Y*BlGcIftwv7PLrd;x3+8{a>j7MtqA7DxDHsKN8mp?_g@6=;`UU1*l*CWG$o-Wb+*kqDGEt4i>w3|L1l!!r#Q0rffJ&pX9llhnMGBB`H(y+^Z|b_$a;)GWa1%yEHysbR3DhYovpk<R@>XiOh5oEN+uANaj-kAO6wa1^nKt@E}vVSWl8Pkhpqw->3!QB(ockW}Wu=>iy}?8Q^o`6}top8p%q4ZG+<E=S!Dj%RP`X4FjZ^4DqmhTZGknS<2OLe#4>u@v@zbCJ^bNCud3%_sT4RBd^@$ZBn&FK$akBRx?oZ@N8aUNQtqDGu3kHzF5PiSPGyStP?@c1fj$wPq;jcu}OGRDY1+lD+A*nfaGf|n(Z|-jQ3Kn-yZ6Mqx5`kP>ekYsdL1DFxfPQwS}!{#!_s<m)w=fX;){&U>zV(54xkXiYR)HC&2U<b^t~49Li7R*FqioOrkI$V87?AwpSS;s=ePM|MiEcxrn2QwpY15VVJq0PPfHj3$X`bnrPCX1TiGvFUyPND<5@S>{9y+D<7aW@jHJ5ITnNSvL4z{GQw+O$q?q8A{d@UrV~9^ky663s}0ySpNh)?s9L0UCQ0v86X+%Vd;b#_u^;}BVj9Z6LLCr!MXhazeUEIFliyAST~T)2ohxY&_#<Y?;i{1f)6dhTH#50`ro=&oafci@SM#r+0OUUEBjwT{=ciySmiQFYh^P{j-4ddsme9~WCVX7qx;oG+;9QFDH8XpI@*JL8xx_kP9860iT*yRn&JktV0uo^>C~W=unF0NP-s(#jED}QLGb*CT1OZYVS<4R{f!lDBb?t0z3Q_Ub-r|9qk1NNQw%moF==(ZQkTX8xfT||*p}3|%A-erz__VrIUY<g40^GlO$sidkM$%+H^1QPi+}&i`RCBC~nTRd)ws$P-Dz;DPBBIwZD!gf1ZT02G&~Z%wLI(KZ?!L5l<)`*j$bLL~{M>ALTVqzfpbVao7k%T&(qA?a?&f<UwDupM6M*CZvDZl;%Fp0?{nPzt^}mw!s0y}U-B-ms(sgSBf4v35>3U*5I5Ncn>1dk&UW}wT3*e*NsnBo7YHqSKFS)f{VTmxwF6?(*<UyRf1Bj-(BLc;{Lyc(Y>)jo#wpFSfo_N&`P;MjL=x86rMwnWd>Rw1JwxjgkupOZOBXJ{>fnjU{yEY$6^rsyo1XlWWMOKW1*`=9AoERdS!deJTb5?nk1*GnAy8&(Pz>1F6IU`q2>#ZBXtu(hhZ&{_aqdg(LT1m>9bp7`Z=0gO3f04ufRes(A;ecLhjMs+MO?n%VSdPo9>97xwpN2l}O2pZ@&@ChK19;!||JSHuI>*`=sXf@D1lgAJR>6>G$RhjlU)#;TNDUB&TFo5wS=N~m>ymJ6+;M`O(9k%H5dcj~o>JNu&9^oy%2)y<xMH$mG2GzBD(mwsP;*zk5y68z?Ahi5CW3v;^?^T=d`==_M31xN3jS$-426*in(DX#n^c<Y&T9K2{-pHYy>LLK@)9#ct%6o-*Iv*zi;zm%yqEs05ukv=u>!16XWk;Z_G~frSZwI*E>g}I$!^i7_F{Q@5Fc#(w>lFR?;WW8xDOMhdIZqWoShMga}x*;j~XtO`jqIWn)nM;Z5nl#QOc`6meWXPo&Wk5wfn@i-8Q2c5zM=HrwuWB356~w0awI_+5(pqidNelu*?3$eXa#uI-V1cK%H!-CRd2~swD3WCYTwSa5Z@tNL2pnAO=4qC`+USY+AqiO7PKIK3T`Z%lm1~*$(}L*<_{KwOI!s#}=AnbVX!8B0;2qiFD&-I9sw(-}F2{XBU|!_I-BmKccmS$su%l>;TlcdXK9#U8Kd7hA+=uB=ztuJziQ*{3BiU8=Ljbi35Wya#FNZm}GsxHidg=c5TLFJhVQ#RgDiFKOazAseb=FXQ!-RnHdhDUnD3azsSjjq<A~3t_uwS#)T-kYzIp_nCZMN%|_g)F>V}1lQAQt$|AEUNLGQrw|4Y4eE*BbFN=W7q#Pt_y7Ev~JBgXW;D-b%u@%fbvutDv?@s}bW>P`ZGmJRR>)}P?@k%ILB0rDt%#o~mVE7FU7HPddr6C>j^2sa(Dw%;VJ~@%K$$|>0jnprm68UAJpp|b0z%Q(vyE38odb%In;Oum>G;*YLy_n6q#VSPBn>@D)%|Xtb?KfWY^ppcd1eQ!%$XQ46j#ztq(9f~{CJ$3y?P}=RpKOZIm2A!b%HH8HK~oMtB1@EP;X~P7vZJmeJ%X-np=q@3VgcZ#SAXcdv~C-c5#35mJ{D8u1iYadrf7j2l}>NYGaU=Nu3Mhx@ivsAjPF6^*#L!duMvKCz0uRJIEit>zZL$K6MmoB#rA*BNo9^O_gagdgakchP^|mNqsfC%4^<n@)#tFZsoR$Q0Cf@vUkI+I7r=KRAf#2uk<h=ETsuOkO^zlI&ZpHy6OKt}!a1Qzk@30E*XE?RMBg8D+5+L3F%GU?jRi#PRpFzig3O98pW*#PY@SD0Xx%lXwEQ&byD9i1VUl?W2326Q_Etdmx^)5B7+`|H5OTlh53}HNlpkHNUgYP(v822Ks`L*8IsDnCBIV5V#7S5wz@uD;+m)FwN3HCxR5A9;d26~SpFN{HoWkI@4~G5{h7p*^ACs|nME<#jk`61K1@V3P7g}K7Hx@%ng&OSFK)nL4`8dELgO$Ra#4UDmIOfC)gay)7Qgr~URbe5voheQv2}>0i#iP*v8<c_~Bmhm_z~DsODWh?LzmHl&*Q>04hiD=)`|HWAbQ}qnmdmdK6MO<#*{)m(XKP{sICOU=7*}eBPx0SeBkF}GWO&-}vS{`e6l7Ggsm^!`dzQ$fx<WKo^DzpSt6bp1AwH%(@z#HPr@0L|TO=cm<Lnc`fM`J%w*AAU4AAh+YZYbzYeW+t9ZFG;gY95!9NSU{eNy$iT*j*S)hOXbF7N<LU3b`)wvpbQn(uwjYvlPt=O(^l?W_Kck!JEQMYd=HbV>{zb9BJTfehy&>1ev(27|zJBEyH5llcTMBLhA}Wo;_G1l~=mw=6+r-ZH(pf{qODA70`pA-bcez5^FY#GM<Veene(xV&g`BvKBS!OL}FobUs~^rarQ2}0$88t)AgP}R2+{peh?8DMXNZ0U&J)DbIQep{W>VQdj-8deAe*Xo<Y^uGZGKOE@qh}X%+CYrzpNVF?@gh3;`#__7I<!GS|A9P3<W>o0Sux;Z>vErbnxjF@DiO3LS;|KZ8db#BOnjIr8Eky{j!};%kx|YK>t8`k$Z7gWeYfouNp37kTKgJ6X;OPaQW(7I7045gWZKmUiZlYc@>lu``pMTCxh2$DYkorn=3B7(Q93(m<&@%CGMG6urI(g6v&;@E~n0gYtj5NrFwkz{uvW!oRS@5JY+~I60TbHBZcgALBgwT7g9a9Z4Mc|f_>xD5b4*f(cl?17u$87{DR^Pg8^BT><%$aZZb#|Y~L62(SPBdQ_okz;KWFQL^@CA2>1-K7AAQ&jyeyh0!UrfOxx@I7++1!7mgUt~FXC4TX@<uI~THv``s$i*J$`cJlzYC###8&G@H^N;V(d2~SY<W}bZrOIL(lIOP==gAlp;8!KGslku#I~WxA76JI#nul&wC6c0cE0fROMoe(@l=Xr^9={x!*rK9*d4+y5IaUgJa3-8@O)rLjJKa4ph?k+%Vu_c&>`ogC<;du4@j~EK&}K+cz41Wk?EAR{3%bhiD#bEnc`_xg9mC|>}|=Ff~xn-+>zW@yFBm;+r=Qt<ROaa=O2eE7iT*4`(h*D(iA=48GP$@m0aRBEj5bF>MrnG-Hb9{Hc1V^=6%(^i8jg&L+6^o>|A#5D3pAaH4KBEzu0HP-)wK#FS<l#{tnw1cSS3cyI66L8cO#FecfoV`zUVGI%)Bqyi9B3!^rYwNYl<P$P6JBeU9S}6UC2%5{Kn9&<{;AX6NB!OkG9at9gcRz%8QqzB{<w-`^f|n86h9bhln?Y<9zWZfRT`dO`$=a<<sM&fp)tHsXcq?XUsl0hdRM)ln(=K+93opbqqd6WMU#u0wc5S6aP1CE8FX?&z)ogI;NeGVzp|)Td6BvBb}h@;QFj=zkdlPZj1Ovsu=vVyCfH(1F8cN0g+8uLr>qm<n&{A!^twuGjl+e$9>&66>wT8O)>^Q&Xe?C95N#DC%O(G;xR)h5ja^8MTC%6Q~fq$U3Agzr+_K2o)Z{^Pc!;pn}8(m-hw=vo<tnplm=fpdmE-Y7LT9lEJ*wiuG3d_7O6_7uO&SveOo+z(xj<$VxI!td8sebID;PqV*LLXb?u09uwjk6P$fSn8FK<Xu|!Z(Oz?Od9n_74yeIDR%2A;$%n0z#SRJ0p)S|6V?uTdyc2iA+g`9HTIvr|pq7AG(Fzve;#uh+S5&Y~tjTK!)^S@>>eCbH_fqygQEY-woBwxc4BM8?-nE#+t$bdr)RdU&&+t;av9XN$HN_N_du7cqdg1e@Wd9c(2+OS}w)PZ3CpjE}kmhnshM=a2EOSEqf@C$3yD95BF!QO5#N#7to4gYhfX-%<_&1`6Jm3&y0$!@-LhQK0^m8I2&RAM5eB%XDiJNE^%M1``Sj6FI72qb9KO%XZD6-494$m3X8iy0ZQeU!N7_xRn+wWkqVXADe(Yd0lZb;Bz9dDYdErSu5_TK$l5kW!?2+?g(FLh4^Wf~4M9q@2$V#&Q@vJVcyDJlC04Vcf6Y3?Q}tz{){QvGw`K5s!O3I$+fkMBE8hBaO;@BE|dO5yd6qkFFY9Bq0dXR8uGDDVim<q8qhTf-R%4-*!x8PWHWoOm?^Ffq7<IfU!LP$bsdiF@8hCyc3BL;C<1Rp~4{$%dtAdR2YtcQVDXk7W$iF^E@t8Zjb@`Z-Hkg<)%ThQyU;18IGK`6w-2{G!;sJ^Aoti6BugzC@8KN28MIGysn5r0THW_?WOoGQMi9LMRcvU1J^PuNT3%ARZG%4wBsA#AV=_Dn-2N#1!_wiyk0*wf42b#A|sV$jM;r#ifSh^cIw%D=mCDY*I=nGB@5gu^rfZGP@|gXuvRF(1nT-BrX0#fg<HM{k^jdx2+%=TzQTwzVyfpsH(T#V4N*Bn^H5<Bq-3Tv?<2(p?~Tu;PHO21KK&E^6vzX6e`n;HV+wN!_efSW9Kmmcl1zR$%p#*NU(l5VMlx1bBw}|nAKBwEsaP58A!obR}_wfe+cQmo~YB&z{{$l!M_oDjtTS<X#`>XVrI$`BUh1$Ny3<|U)B#zez4V-?bV#sjLeX+J@FM;x}_Xv{!q4b3>1D%P0oXG>^qhM)&EKXY|&_`B(E9Y!|$7t7k9KtcUVlyv-Zr2SV=5*Kjj#Inm(p&WeP%{ur}mG98+LUgc=y;Eyc6`<=d2-_lgE@9b)RmMdAP*G05(^U;xr$xW2Q$wGWe65{m^mH51DXXaK5Uo9J8*DPn9G(3%ImBQ%zwxG~`)HWk22cs~h|fsO;;id2WWC@WRw9X;F)E-fpdPc@)(OzfN~rWi@wu2NPP&$E*D(3cvov`UiSE5!Gi6j2Dn^*=P3dcc`Bv*WlFhPWN#jC7v|=IITu!x=a9%OoAeDyO=2)@LizkeSGo{3(and2hE4lY~jL8kSvarZM2EFR*-;59gsgGx(P_N1-V+&Ejvo+#?{!C9`OpCjmf7R-N32PUsoE;4OgOH~a_A{y^-NX@HQlE{Hww{`od0k&mw2d6Opb9-i!mt|O#RQ#BaWhDZKw#SR4Ru8sAouJPo@Uf<@9UO+}}iDUsI@uK^jHGVZ|W^vML2SjUM4r(MkE|o=^m?@c$oNUzctHN`aRW3Pnk7ix)9Lb}h-g(O<iqf2&lxe#XVT@}%D0T0^mIxYHw&$d@QZHd9!dwD{O<qqu!XpV(TK>j+vtpg%TYdGxGWYimm6Dl=R``JI_YF~2<Z*yyrW-txDH`6wN-~{$psUl4fSD>wIT2O1Oppj>6NK0A#Ib~n>>$y{wiqSGqH&tO?d8ZJf@t`h+c3vT(6n_R0Cp~N5-!6uIpBs!L8xOH6AiRt94Vsy8iwP}2~5t?si*#zuyEY4ZtY4bE}`gCHitJ%i(5+%-w*VH_g`XiN@yjpW6hp9sm{ZFRj}UlSy#(~9d4L7nGCM=t+}2J$TPg96?|E}9T~$uN?dN~DQaw`#G{Vb;R1fb6fsH?%D}?IY0Uo30QBr$g3rq=()(jD)Q4LWQjsmd4dRi(evzd#fM3?#U<MvFPH0}mh?EoBGO)`iMYz=vNsZW#0voQ_J*-cuOOq$a`SjS=X}-Ei=MXSu7YYI^noYIytXE2-i(-uT!O7W8Cs8(plnEgLF+gvfi*lyJam3_bIB1VDOhUuxiEdGD+X#k^E@#gsPbsk`awNI=74{Xwp#)b9x)hXju=O%cH%KEB57XW=`m1zT9M+}#(!Cr9QEB187LmVq{7qvujC+1?ePqfG1C5>U<EZ6fNPK2AIoG;tF|44#pUDlDE@-rOlpIIHa-?-4UI)n&QA>*!@gW}Lv1!AX%z7fQHmM4W*Sy?+#;7tdrpnB>p7fd->|-Nc?$77GCXN4VCsxqBGOve;zHH(NDibVy5+q(4fn-g98YNCyknyOTs+r|=gEZSvrL;uxFH3n+3R+xIgeanQAvHou)Rzz)*4Bv^q+o+)869v*Ucw?TB5DJnWEQouq{P1SY`z`+nf!dVVSgXJqO}6?C8;A2U(h-RBgWun2G?&iQP?>%vhUiSSL&?0X{u=0oIBcywK0K?1gFSJ859)vKmibsHjSB{jB*;DS!t>cv*;$QH0;Fl=-c8HXce0%L#|gFHd7y6?8|@yDJ&NBiT`NM_L8VX0-K;Ac6#TFHLgE+5o9!dRrmp5PmEeD1kDe^f6JlDj<@mQoF)D05q=k%1_gs|C|IcGd&L19rXokeOf~DVuTpB@i7AtXSI*q8?PJ?3ef7j%2t4`OL<*Z*@}u}Hsx`(u&R(0@x!WlpIu_`g#N=e0HJZ}git`H+zxLUnP6dGkalNJ%^yC_tAv@PY>D_D$a**%M!AFg8e#%cxdRkyk@!b=5ew)(46}ET<B{ZIb2XKeq^)9G!n|CLT`jLXoR#T$e^d*y*0=`|<Ml|>}2=pbEC!&w?SM&u(>+74~A*j(2I+c8u8L~QYxV}NI@U}}oWsf=^;3oN7Ug3#6>SXRDQ+)n)5GYJu$ubutQq~Q0BeF54Sw15Hv(AH#q_<>xFkZ}Ela<W(mij|`3K;IsdEFAA?VBWO@jiTDe8T);cMHlox&z7kusaU`7DJiJ5KT~?K~ba8aeQ57fi~2d4;Oap_`IWScY82Z7M(B=MmSseY*Y=j2lT)(+1Ts7kjQ&9!B|`t(q#!i{}VQd#xd4h+70efx`?;NP!Jf(W*~C5B{zH)N6t{(Viq2&w8v7Vb$!G^N$`IAI)7=%_D!igvm~RzZb{?DK6WYxwj5&8BbRW~zqrPut8zy-Cpz^5tNuJ-02tP|XM=n>-fu*Fn-S=et3Ar=*jlv$5k;UOWabhNU?-L1wxsCN0eJ3Z+W+Gx#{fj-Xy+|OTM_302>1n1)DTc7S{aMiRv{Qjs#hQ{{mB8Acy+3B;tA{PUy)xv{vRTkSLY?e0~|+41P`-e`Ab6CM(^agF{6oHOWKZ5a6J#wFexo>DJS;woiQKaS*gCPp7DfPS)Y_XY%lPBrfZ#q7e{BRiqM_NyX|e4Lc;Bxe;G+z2a0)vZYZ(sI=%tM_4^|*8E@nl+9wybpX`FV2_?=KhNgHlkOfg-@{l|M@*ZJxu5n@_!7rHgy?0U+5Uc{I2f<Q?kR9uL=a$JWU|&iMoR~iT(Jq{^gV6qQzpR>-P^n`OsREM?CT-G>F4-&a1L?t$k|{p0+@T=@pfMEnH=QW->DSCz^Zyok!<idpmcClFY^D!fv_LI96r1d|@<$mbD!g~<KOWP~OQE-NmG~kG4(VNZ$nY^YpC(CKl*K}3fyo)53?ZiZ<;{{})bz8zi=k~{oS(F3b%lD&bJzyFXTPqul<)<`3I}Fa+@Yf?@X65Y93kZmpLre>v(RP^aESq8UI9vPB|rOxe>6Nw^H^+5u;o2sO97$zH-RrkS-BQakI_q>EUq-|j{xLop{vYj_ZsCoO@lA0S~|7PrhpUPuf8p1aD3<RvRbC!@U(G6Z~fGym<1(F>r|FkxhVILWP0OT#MVGEAmz}bU-6V&VKOEdD0z|vIEy9nOwo|=Id1=veZK7;*(4;RCq>Q(lG{9Aa0ftujSKa{w8B#6k)<Y=7F6A_uSUY4mGK1cr@8k-h3Cf(G!NACVnpp832~I<==|q%7{0)0?AoUEpcWKQ8dRJ&;j+!YC=-%3y@l+<1sd7XpKa54YAD^BYnizj4%b`QF6jIq?)5YV-7MZ0`3NJ(E@nV~oP0|D@uE=`U-&7@@L0fw?VrW9T+BE;5cJ10(9TXfH~<&KaZA*$46ch2Wm|(6&J@1Hsic7GVzDR;FcXvJB1G{x2e&Uq;SeorPUMUr@L{U#o^!jUOPrH<X7vbmzcyvFFpR`#4GHCQJpm?JjR`za4JS|!SX2rm^}&Ts&OIZr6ZwLQx5+amTdp2Q>qVus*j`vhJOMmZbr9f^8g>Fy18zLMr{ejtCJXR@b~#G25T_e(CB`fc9q{CH@`MN08UwZtPCCu~m{q0jWg&`^lR+&c%mOAAxOBocg#gY+`hYYgL2UmWO#U_O@n*7%HuQnOyd;e9U3R~mF$iw{x9c0`h4h{_Ku>pLxcCTPBTxUK;Qkwm?3#S=#kh+Cp7su8z7<IEpTNK`BJSDfZMdT3wB4?*AmreMqVn2BwpKlUDig{>KIX0bsY}?z{kptd+AIw5+p<hdbpRIfa}kyGrhpP@3?Xh6vOo{2jZSif?5A2?i`EU=5CfNOannzK*7ye9rJ@?r3Cub|FNnc_8(@v0$%)AbFvG}RWZpW|oMZzT#D)o>EaX4(qG{*A`LVZQoH&M|l9}Rkfe3}+vI<G33A(oUVuem{lqcK&s)3F^p|Hyd#qtm;hju(eT@S%09iQQQs58^nT%Ac~mjfE|3MS>$C-vKqwjmtx?RuG>ut>w)C0Hhlr)2l<U;E41C=!*Np(JoFiRzEOZJ=}=`?|UnZRwR*L8E`dVDG1G&jTu9HZpH85E>|7=5ngS#@TS`Ibc>&cgRvc(RPz~#?k7FAV57mDJ{9-_`JE<lw^4fD*=b5N6ZmL<KR(Tmed{qe9vr+_k6%dWjO302yTQ3y~^ZC#?fB?qc@sT;qWaGO>N`nA~m@4t^ote5_BXp8b<Fs-Pp-suvf(tuL=O$#%#YpAwZ%Kc+wQVlRFnf8u+MO5RIE@GYZ%VPM4T?Nm~lh8bDH#OK1m$L@~3PNsk?C9YUpI+hgm$`aPaWYA&vEC&R?xJ?nGgDD8UIyt5P!aEQH8`d47W)=d?A`Fm!Qmq@XWs-t80KH``WFH#hU2Z^c9FMwqyp?MAs+N<u{AnQ9^5vON}W&iGiL6y((Qb<0~aO4s<x`-LP)~yDRr&zD=_RDvBsq1lME(5DO^bkmF0(O45&>&evG<1`n<K5_AGT?Tnnr19n879jRl=<m_dn4y@!_Iz%OZFHek3bzB$mZWF*_ww4VEwQ`%4HfE+mAe*x%euiB<)OPTMbypDw=c~O?9&&Rn3iy`L+oMpVGdY$OJYH7g6FgzwZN&A07qYMT?-BS$XBbZ&1lA(#4POYl$;H<<m;ykuPn!tDMi?T1LhBs|h21nis^<K;>5a;&SxcM#)OKoaM$qak^@nUWK+#e4`yf>#m}L(7Dd{l}o9bW3)V>rdO9E3I$`a18HZ^l?HY=;w$4#vbi*dw0x2xPxG!x`tQS?uuX+0jnf&EDcQ0^njvc#8ooTDS`NwSQAd0c4R%44n$wG-s&5ow=rB~&GLIupG^|5*T)5rXWM>@k?9#ClBF77CVb*l93@^rXa|Fsi36g(Exnr_2GXow#Qx2cvI%lh{5L>60)*}8fHt+(%hSyt|y)x0QjI@rOm!K)0x#Aym8nc2yI6X5kvB?I^Ra~ZCH5HH)8hCbQ;Sr|3qs;8U(!i0j$MiCK?3<yjpNNAZX7qXL;(`NL#msxRiU8|ng=&=;@Lu9mKJNqW7|iHKYA~arcOc4OP9l7Xk+2`GDorNB9xM-Gfvk<MbX{7Z!8oaGr#UIPR9=FDCKT<9I0p2zdI44oh-T3)v$Eo&P(g;~4&tVZM?|pzs;-<97;q~}a*zxIp}^;dl=OtXD<UEhd;kB>7dZhj0WAR+`|7N)t%o9MP{SF-Zz5E}$VZi%>!B=Ii?M`KZ5JWoyoM645k<3eZH-*<2fus>y-HTrjk|=aJ;G2%aY|T==^vs}b2IZPw}Q>8+r&Ti!#qnAFdS7#7_AKov<g$cy2oz|T`c56NghTMbOoGj>k{*fEW++kF%4uT02TlQ7{E0uKqvrBKo3Ao!eCiKh1WypgFb~eeLc3rWPrH+6YSVKMZ=rRy;brs85!--koXk(xyXn@-!9Dfj*A`o84e8mK@=oGgfOBdU+gg(SLoi;+@Ff==GrNC5MQJ>kA}b~!H3}H2Wr8gvOdDHi0?Dr<Pu1`2yH{bGn^HEG05-{rkJ#sX@nVK4oYXbln~tJF`iwH@IXUwL+&_SuL3%1%>7Yi8@NyiRRS?A!W_XG8(Ikjp6NUzkA;~-w1%LVRic%kaH<Ohr=L(Rq;pHCXTN3*k)TM~%FrR9`8-%4xo8g!CPAoVgpoGk-Dg_D(W8`3qx@tCTcJV`yCV|9y+-~<;G`2m7CW4F(Pz##bKJpUwgsn&JcPzO62^w69%*xbVPfJNQJFJxy&B$dy4h{k53_Bsy37i7l(4L_oUICiG)9kwIYT|7tdWRvh{nbjLDr1Wv{ML*!>}+;?E1xD``Bo%k%ZzTA!rGq^a_HKKrzh!ps;Y}BC&&l+dl3fkTZ1>H84usBJ2GIEWq=QQ0BlZRA$2&xUBtcX}Cd|`fx&X88Ix_McEJu(-#n0Wb5@$b5s^Hd0F8ogt550i#Hq?!VxI24=%zEr6SCgedS`(;-w3nUmiBjGk}~6l$-`m5|yFykERbjGK|F>D#P)3;P{pB?8$>rk5SfVayV>UDTKg?(8Ae~{SOg_TL=!N9)i|~9w#`kCWf$6Im9L35tP||u5?C`_z$FF?qedsQYmLbhzf0xh+~4xNKBekj!hI}dyJS6VYGP7i!@0Hv9Km&<b<&Da>_!Tqi1*-ZUx^XeO!e2OHgf1W5G{D2X!;F+)xHNh2Mm@`810;h6yhoss|C83`wt01ebLvA{y@X;V7$1D6I)ojzU^ch7WNnOkq0)gBmP<5iebl#!Y)R4a$Q?f15C~aD&_kiZl_(TsXeVQ3U0@_%{}2E0-`A9T!(##6=={Qp^w$4bwd8rM;;<1qIu|Ek^Ps=r<P{oKn=!et37Ysd7vsCfItWs7%)utr3+Tf0z-WYztnEP=tp)$mkg1CS)SAlJeG|7*FfQWUVzALuK}cO*8`X!zE{klD13)5f>9eyJj`ScxIz84Qt+EDHtX~3mhF07J>I9+{N32FrnWdl@qb?_=*c8p9{@XB;mJwBOoeQD9>}y%f%cZ5AP<-&uMgGvrT9wZ4@Kdn|0F@hF#!yk!Z|E3|}G&H9YV^MFYv%hqva+4N);WGSkqI5Dc1pGk1*DM2I%X+2{Muw<D1VVJ7b8VFZQ<YeDw;r~ZVUbSRh-6sL?*Ti$M)?XVD(9pFp&oaqn?QO_KA5l#Kaj|HKvk+9xDD(nP@4<Chiu%Y)&*@V4}=yPT&;fkfXlbHSOBM#1mL6#$z?f+;Fggh4Z_~Ew@j~IsxX>EmwA4K}GElvT6J*b3?E)IVHLxu@3NF<2DaU!c~RXSwj4HC%<MbnrR3<rTlNFs;;07C!*DHtL!5D)~D9dx_*=3AHHYu&b%mm8DQw5xsHRpYd`<N!|kpIaC&1!&G(IMF4Tlh6e?`dAE#k%jEz+E@se3L4#Eo(MMVMbJnSI;r^zvT&N@LH=h6i`=cg{OEWP@o{a<^mFD0JQEo!+q>Gy5mnKG=7IPhI9L-4aC5BDAs3>@5By`vcYpe`^Y&OQ%7kg(GF2;m=bZC+e@N+{L8&5L&uyQr_PszhCWA-!Vo1uJu|!X5unZ1=MW6u5Mnc!HS#m4umVi5{shNjNCaMRn#<pzkjlI<Hj!`K22hAp60h%|eRcoF#4ul1KXV+XIOdKCY9WF;TzQbDRM(V>SXDo1imxTKZ?@&a;ZIQQpWoSo`tsqC_Wbd;HYb!NX;bQ#WNKT5?S&q%!hlzLu<Yp&v&KwK+rvwe_sE4a4Y=r?u-E7CoJS-FN{YrD<G@4RVr|R5^?Zn7FD6Z=^_5#k7$-uHRv~tPZ1n`w-E$wV`@BY=bTS1!|K*(@`nYP9c9k4E-${6~OMlI`_`)|}0-L5;M+|alEzG)Hs2SPx%AM1v2>ZqY$tfyRAY2LdsK2(`ReOC17;3rrA5uoeA&Fz@ZW0NC0+y94GM{0>^@_?SlELP=hmR?0^9-EXsS(7me#Z+D{tYpAbxvMl?Q7a%_lqRS^nYd*#(@hwDMZRS$hE_LSpi8ek1^?*!W?2uOusPASG_PdJO_yGuq4B5+8zO2WOL%rv=w97+uh5IIoG5%;RKSx#;WP9zHp+XQ$|exQ(Fx7L4&pJu)UI$zMYV?+qiMyT#F~o9T(moPMOm)adGVF&$eT9Pie4+R{B&|jZ*6|Zdh)w-$PU)Y%v&;53U5`hj@DzHsJJDRH|<F49Z<$X+udCYd((5+w(0BbI0~~)%SO||P$JfJ*(Qw$R3aoPaAC)ABtZhgIwrj(2~dD!RU-03%lvyrnm;H1amVUR&fG+WtyUAZhFuz%A-Q2CORJGrq%uH!rv^M(#6KOCS$iMY!AM`o;bHLmg|tk@&SJuXHJ3b&Oj`HkvL!KAQe?8~SGQL`bWqdMJN009mm$}J^k2aG?XfRcx6G+8_}(S;WF~vjQSicJOaOU-0Lo=f4y~W{Q7xDBxh#kxv$~Rm+pJL5^J~j%$rm!2siHMi47e=aMMqkJVl}wkMj>#q*QK?wjH9`RmyW$u**T+LB91%;VEGiNYg%^>004Qgh4Ln`JWp%R&5h09RZ>Y>C90YARocrqj6?GgG)=HD?e`DOZEXQ&a}s}sP(;nOO5>Bf&Y17Zd*$D6!VzvIIMGv19Yi9hy|^a6*hF69QxvX&6}=O^bF)eU7<wRlL*-dIiEpu2N${h2`nl2Q;qnGb%9u;Hmo9f1W}OCwtHgqXtb9n!AAYsF6>o*x!wf=H^Z-tPA#!b1oJ}pOv#)2mpGDfPE9c5l1^~XW<1K;5mizeHydN$K3cPhn>Oo~Q@#snrY(IG!$c$zM#_Vk959WH@NOGA`5{C+}?B^qgR58ZW?Np)Z9#1N;&FlubPe=(22;L7U@3z-RJ&`WAaW9y^9h*Jw+(!_1{~@<F^5A|g7RLk!_Al_f?5Z%Tw7pEFfp-L{f+Y5Xs8%TWLQU7Do}3|157q@YuCHx_&i^xS2Gw^SBRjx*;!-jdu&pU&_`h>Nkq<{3lET~c<31xP#63(Fvtg8F<rl%K`d3mwv3zQfmJ#)iKTq)<9PKVrTI%o7(|j<Cs1>lypYqczyVbgS0Cw_1(<iW@_s0l8_bRhKb93$n`lH9@ac%kDrU<EJ$s)&5?D;q_s}oUhPHgS>p_{%?jtOvHA3=CBfrqrQ9;MPmZd9g0!jZac`1!F{Z~b{vO8(`su5CSy*w3sfYYl!t=6Aeb=xy=$8@IT03uHdQnR>(DpZ)#IBL<yH3)JgXD0evj9s9D8rBS}NcU5EmhJ(S~#mdW-o^1Bq;M0w}m6tH*rwP9E*)VImMTfB|B6Uxw1IpjgqwU#zNbyadp_tS3`(qbJ|6P5IRPqBeBp?G)5J-|Kx^`(orYxtts{uOd^5>;OGcQzYXYvY_aM*%%WUYclCfBFh4E1y!exUGV{aJ#4Hnv>u%pO0=HI1fen5j%)m&%|%mgiIdUj<fqPn&~}{~ftl9{RzO{>@;AEciv;2+cB4ZfwiCzy4QopN4pj<1}ws8C&?i@$b5kS^dbGz{<7LluwaGx=A>HR^(vlX8%6DMUy;vo3$dx{jWL*&P%;X;#y(0A9NGgq=;{lBBy@@p;R=O!GPuZy6^*NeNgLuxC`jF20R;}Z1~u1mPTbQAV;Qj5lW_Hg+(pAWt9KF>cUn0NPP;d_P2t_^+~`?&@+r%f%THf85(cZkH2Pzha&Gs2g9%lb6ZEqF5aT3HWCGo|M;+)$2z=fYFhx4mn=&CJ2iaeN`Iyq{Qc!m+FB+wa1f;>ZyW$LTF<x)ty4cu%zSamU~8{bD_mC*H@Ck<LL)5;nPrq`s(|F&l8KJ~x(;#zRbqfzU`FBN>L4o0Dtg%e6>NCJ)gx;`q%N&SRT`0DCSES_D%w{EA7J8YmTfqEF%8`sI)5{O4C{cz>9SYk9U!f`rK~8VffTb?_m&E&d|fEr_0KN2vyeE_rg{hEXOmYu5EW-&`uQC?D*j7G>cKSbF8HBcLVplGm;Avs0*1iJEc!g@>}zy-Sv|yh!k`HfDU(c_@uOtJ2N2QD@-SdxmT$F^sB0-YOR1hyeBK_Xb}kfw##l`*SYe>nYX;SL?OF8Tq{?bfv(ZW0zJ;NnitYybp$o+2DR*?d*brXaj=O}tgSiiRd0EE88dYBtF@O0tXWpr&(x2p1O)~n>yK|ZJ#T|Y+uz*x%_%>!#0?WQc;h%1@LBJur!SmDB*pw}2?W+La=;SQ=N`x?mf~f;VwTMLI$QcW8TGzrpaFRFG>TBTw4q)r`#^wc)rmp}(-a8=i-IoFE03WRo84=dy-o4RY9x}y0;B&SR0OZH(F7Z+(7DvXpkz+jQ|4g0L!uE#HN$KL+#>{NTTLjBpYt)M%U7fG}qE0TUEi)a-*}}$HmmgaJE<o=d-_{csV`mH?+_F`B`<#ngZI&~y?x`#Cwji>=)bh`ya^jQet5)~T{ohUHFcFfTL8Sorumx&UYJMKAYi3+OMh7U0E^KrzY5&S{olkbGN)lWV_BUl2f$$xcE0+7oTl`eQ(`)?fG!iDb*vSj>t}WF_P$+rCrFUY{qafoc^l5Z8I>JAorK%X_`jP>S=}{c(3}=bRoH#xHU^hUll*xebQi^N6cEnUgO(Zj$hYNzp<;YxNoewM(SV{SybYy8QC4n;|y0Q`7=R-zr#>{hQoy(vOAwg_D7xN2eBA#3uQrstyFM|++>d|5@j>ebr>ig5LA4fjlMvpZ*t>saGFjYMGV_<6CY_AgLAv6HMyx$YTe5#0MQMy!-x#H8cmeX=5j;QRbYKCm%okq>11C21WwrT@hK<1{u<2jG=J%SVQ|CfW)RL*me-w)=MrU#@3{e`aKa#&4|Oy9+`IEXzWbI*aaktjH0Sa}3%F^YUKS}Z=^ZK7BgPzQ_YGaq1XoXiCMdghr2bTNZDM_9Ga+XKV)Lw|=e`DzrLWO{%m2q*x4zVC#QR+zcISK}c5hTrCAGoAB4C%V{RnFmj`-j@xQ4C-$|5C;Na7DQ8O*1#0=K!8jn&0?Cf2KxsPj4g|~%>CDls?{gRN#{=ZyLI|7)L3#Bxy0i{GDPZIUjt7NlF{{yUuGXgCz}9aLd~7F|Gv`u(i2_6J};6ertRQCLa1-;$J%r{3K<U|KXI`qk4L<s8F*Kn#pM0PXrTW8VgBtYDa{nQ(pOJjgzpSGn=4-q-<fX9GupJVm#}HGBa0Lv%ZS8}DX1x*Arjw}YdE2Q-=*DuE#)KnL6_@<+vE4hF&DIMFPtA1MRH8b)lHM*N;fuBYh$haWZGb;XtGhNJ56z;Z&gkFz?r;tO2v@(Rs-ipo+4FWq_H)U(<B3n^UY6CxEy33oVrwzT?K^rCLaSG0*DcE!bMQ5%Iu*}Xl>q%5o%)A_iqR1U9YTsOdScPjRbMYCSRNvh~02$5r>a;hkm_#R)@<jSCrf|e~^e@4Y~)bn|=7kDs+QFt87x*EyMS%8O5vm6w@%TdEEJ$8qeav+>e)ORMA%DFy|9mS&e7#=Mokn6Ifm<N$YoyF`MW8&AEI|3(UzGY0-d$;|h;57_<tVI-e|I^Yrp`&ROX|h-Q!}{D~RW5Cz!Q%A#h)Mp;{=xmB{QVsusb0y;rPUbt2HkU(;@=q>5%`@@ihA_3zFL6ug}MJFV79h&ay6kPcm7fqw<Baygt@y73nP%vi<@0x61zaev<Rb>hwVQb6HaxFKjPc_D$8~677l=ayK!=d4A?2reRwN?rUQDUw_t~}6ShDHv<DL_%U*sZ0e38`iHa(S>Ef@j+28#-SY#t*)#4P<SohxgRZIS{!YLPGz?74gx}6>SIWhqN^n8j}?wftXta!<aF;0>qQrY27EyQz;$gh~TMu63Sjw8M<{d{)35W`iDMEX-aS(<=E2N7$wj8dKmpuq`F|!-vF@0USHxd%TU_PNzFF3O39&{uEvg7(&n@xCG;8gygr*QXYVubWdlt*q^;Ml+CO$d3bC`cYhytAlTTMZ`btHQexi?EAl7<U`<DD56&uj8!b@jUzjB&$X1$a86z`Kk=PNpM1}CzG#MFKv6V8H%T}pw<tip4JTFlOquex<peG1YE{y&JSnq9}U{BPc&oRaD+ly6D-0MG>*7CT<wy1Hls*4QMyO1VnSH`xl7wyoA7NNY5sH*?%xsA6}qYp>qAZ}2&kI6E5xVnILw?+8HwzyQ>!c3zAVdet<*qAhG*(75;+NzVlOtO^6)TK-PA?sg}k0*VcJZOaW%d1)X3Q<YyUg|v|LK1-$w!x2Rg6T1qjcfKli34;4Z$tzqgw!>c-l4h$4tfi^$x?l?1kYd7^R7?JvED|Umgn{4gJk&|d-WNf^Os&*f1}TJ~+e&^C;Q)htgj?g7-1Gq)rfSxW0Tl<RKh`M+t!`6%Z7C4xy_SSc<qxQ;6FSZ+eU&Aobcm&R7P^D~_?i;tF)<t}>FM2*lu^vSnkF1zWQjtwo$Hx=DKnAlJqyzfsEyd7z2;5%u9Osat&gw%pg$nMZrHJlW<2u#g|b&iZ2|~49ju9i(Ygg8TDN!QoFRE;0CazgSiS?P;4o@C(Wfy|?3r@Y*7yJ00&)32N3}1;VNA>7q`c#IBSk{Fp4(XG@g7kB)7w0B$=`QOj=G;R<sBoZ%<u7(i`1dMj`yH+ty_bOXkRh_)Ye}l!s!kLexeUsUHT^qtN?1p3R)9AIg(B5a3VDP=#x#8cLo}N&8|rZqYI(U$j<Vd$SUFU5ifDLV-{7$R22N|LeWEGf0LynaTn$iD=~^R!XRY#w5%lz_<LNDv$Fc2R^bB|RaI=ff6P#mkf3_Oy8c|X((ei>urJ7@I!>eVe=?-^`5V=(xt*dR|MI6Gpz3h+E>;-$J#eZcm~bLPCK)yBQ}{l-qP7GuMvfb=;)mw11z&n6p*yi&k?%iUcLY>jkCD2owghI`dbtUYOTd3SA!v+IVzC1#yazxs%76e%D_)b+S38+gNsP16xi&Qf%%Y>;fknLn1bG7rJ6Sh2;E0Ud@HE2=Gh*D2oH1&^^T{DUQ38Tzq&|%ETskGDPPooU*_(Ds8JSH<MEeO5m|;eq7;u^cJ_9rZPQrvL(M98mf>jeuqd}2}#N)t3bygM#&=O2_K$%dLOr*eF_pC%8`f(1TP|yb^5fxf-v55x-R5+$qguq8cEkO(V8>1-h7)EDjsGo-HQYk^gyk-N&D0o9L(STw?Gg@rSjbaeiUMos-o0vS*f+QQA<mQ#Jn|Gt=YG98b$pmI1K{sU-Q(kPWo$PfQ_ZKc`^SVsAO;tOt35^5tz4(YAy#l{b!zOS@b=ecOt3Oo}7mv0N=)feJQnt&a?4w#hZ&Z7Gk+}yS^YC|)L1MTj^)WBXZRB&pGYAOCbL(DvU039oN9Det>*7k%0D29AeB@;%OsoB5h;LznigYvkUKl`2JtNS~^zgW@hT(}CdC_%4*f<Vdv*dT_uy-Z9|N3Qw`&JsDpg}1nnDcFT%pBLfb-?t+l_U!Pj@{TJM{csZ!`0WvQREFe|GEJpZ-ek$$8zyuZ1s*9GwVu_Ljneh22udXlt@%H7a9aCl!07WRMJIbs)e!(3n*IlX23w27Z=sEm=~>i&AO8Vssj#?D9r&34p?O#4F;7&IZuZd4s_Nt(ZEPdjzvVI5)xub(sVV7h2oe{D%8e=Vo6Nuf-Duw!%+^4j)-o|kV?18EMQhdqY^q>0*x{uEP;u0B_JgLaX1{#Okk=4XJTGmR^l{{r_(AE35f<wVgw#c2Qz}HFh=oUCZ3K?Jf2Qx1QX58#f8VhqN8);(M?A;BbWmdCSs|i5r-MEJ|0hnVircP>yiezrsv|q!eTC1st=}*nkdV4K}<PRJ8D(SU>#t3AyBvwTqq>H)n!2o6cf^{fB-==GGv55E0;NWsE{5o?l}c!!BSL2i6{>im@F`7#F;1uViHKmgaDwJU=jxdNRdiYEhZQYOPiO|jkZW@2kqWU3EMGT%Cqmw7vW2G%0xQ1Pp<nH<Gc6&&OI6XJ)BTtbkI2$*>$tq3FY-VZ(N3uop;i}zyR%lKANF`^uR>6W}u=41NCheE+|c8F`<wMkpdUhQU~UQoz#MM>5#0*gO`yawBm!oi16Qs_l7GQQL!L;8R3H*S2_nF1bC2OLBxZJiufE~PQrW;F;VfcL@UCsY_nIi5_vHb6cjMFZnG2Md0+N=@SwpoXqb?A5b>ZI3N+NUB?DUd09FZ=$w+<KSbUyzkNa}BfA{0d=pWnl|MR|%@gH-HQ6uD)4>~`uLuU5|CCeD-*WJ8&eSLeCJw!BXg~;4|8+W6irs0Dd!-W)Vc^^XA?aw#<rEm8xOSk@BpD$yeI{44Zk6U{4Tj#j_SwCAT;gkC>HuQavo8R?w-wj{2@}sjHc`w4>VcaO8Y~EhD|EsJE;nF#7+NzC-`baf>=2>?JyIOA-rGpqUX<k56rAkPH3%CE<W}iwWG*p;V2C=0!B#rYYlT<{w@A<d;*~@l-XlPB+%)Z}|-9NvE(wiT9+uf>`GCuEbcl5X&rMvrg%OY&~yr%+8KH2f(e_=QMxRGB+g|PFYt7L(55_R7GdgsHoky*zVW7H>|Q>U_FgDz(0`6rg#7(d7H|2b!8_?`pHQ^0h*`n_Hln@;6WNz=@d!*^En!Nx?%_;F$G5DicAx=YvZY~$;7Ik~b9k9HKmz@xn*a?g&BvX^nY)7KVOZiM}5cyyifbR7+k_grVyd!!`R@Adh5RJx~tnV5V{cbD16W)o{Oi?3A@^zoSbQ4W!bhg<NdhtA0)3}hp<BuVYSWP<2s9$*^jE^QO~%*j9+`}Bl5ES)2n4g{@STJh`l!FhykquWgztR3euW2A=2nZ<vRp@iJl<uC6;g9BS;>CwUV-j0$nlt~EVYaSCu)Bw>C4G-<$932`Yo{KNvz6bc=9xm)DY)rg8+a|8WDs$#$@Y!81bQv2$e0-0ul0&*LY}mie{lGFt$f3`VAEX-inR%oaqw?T$+i{nfblfU+Y+@a;OpM6x+h%&hm56|V*xz0WW%P&cevVk_3*lr%A#^MqjTn=BSP7=P#(vvU+?Ip$|Lc#B`Jthq5Hx|L5OXR`$YM~p{hN+l7<vb`b=69g#}jwtf+$f($LGM*je0d(drJD?aq_kx5|mw5L<EeC04h~9m>`@66%8T`3q$6bB@K|Jy5LM@Q7FUG(<Yjvk0l<u`7cZ+Ho2u5x=h$0Vq0cq2wIKYI(mcb{i=MhrQD^eZj(Vm0Zr*LBGGL@UxA3koZHC|5;8+VrjQAuz#?RDHqdleHH@^eDuuXgq&X`b8jy>cmLs4+%aB|pL6Lt`*o>K>8tTHr;-earMWeDz)ldcj+OV#_(tT@l+}#mJxg?PLs00Qvl^hZXfVKTGXIz(JmSQGXDTZ*Mk^Zn)uYkeKjy~z6iUet6ZB$x`io9CAtsn@$ZTK--1e7~3Pt@~7!QGZq2lg&>1dd>Y5wH%$oU=iFR)V$+=Q*W^>p~$(D5Sa33e@EBQj?Z(AY($G&7?>`;gA4>js*cy(Y%({CatNovBanCs_B}z^@6I3Q5$CPT-QcBlU%>9$Bpgkzl0fkQr~S-oJcv4!(r_ILY;D;iZu=gT8hPIkd1+1qx5096uuPicuuHep6bmC{>=*2`f%Aqh;Yu#oSAKBDm4yXZg28!5PY&=594bS#il4p)1_i!I#J#jgH@i(#bscYL{%2E21A-mBcd8jD4HA)qoT5pN)y7~cBKF{F?SvFatI|V@_Csm7b{RK17a;h%D_0#U@&DEFxFEwMJibs(!F^jyQP@2qqOpdO<YOSdo6i0Who6n!!$cH2JBqOM3AsLY8OJ~K~*JaYu1%?xj=AW$j|Kjt;$drin4f2OG7gmO-Kg>3#QU<)PhAcnMPT}wA*5HLesFbOYc`L?=!Dsz4AFeN4b*?|24*LZwFm7N8boxlpYmE*xHw2Gi3byRLYjC@ozyil*w-w`_j;qcH9rL!}4y#zmzZTcenVh((Qh^F~0ZEndR?$$Fe_iKZhUr`Tf0wPqtl-M?a#n_x%8!y0gdE?;c@{kiS<x*p4H2?2Z4}a~#=5A3uiv5ronmRMv3YRvXodZ>c<gaUZ&b{4+w|&c@0pzoUE)9o#|bj@REiX7A!#cL~KP8+!)Qy$of`rMBBtq2#w|;qqe@iF(w7J<(_=OQ|a>LxvI(5dWaNm)yVoyj}lu&}#;{IU-?nPQrDKx-1ooaeVx;BmDoCy-_+#_kM;D!tLLeEPMNXY}pb@Zf3bL_1lg69P^hBeWl08%+1fN?m=Nl=jr34-#@~C=-7Gv@pA=?M76u=+wrci!t1Lm!+p_b0xz2__O(@TflxIQQ<3l9I&N<n_G?u?H^~<WnRs2u1Qjq)Vcdj(T>rMYYscOj+mU%U#;cMW5p9EQCf!Ud-%ksb?83iMuw|ZLoT$pJDn&V+su^OzOcYNQrCVvm4W!9)nKVfhrAS(vY)p=}jfk;HVs4{jux5mcH5Ef~lY=IQQJki2%nb@#X4%~~H?!JYKC2Q4`ltqSF5=9HvdTD|WdN}@92^=;hjY77v8XkjrCX^$9RzFysBFbqb1Uj9I@eNXMW0=ZMRzqi-Na4iMsC3;a&tn{kTxb~X&can^noP$QOW1wQb{0LGvuSvXKGB!++a*801KKh+2i+CZhXtwr3Ok*XU!&sY+MZiJg(TB(5yKrlNLdvdHfu<%CWDeonwffeIGMpux%r3t=mU^A<Tq)Xgj!(-#wns5kiiBHxVlefKeKZf~J9iG!rC31A<)SASVC8PkjB*xv%oZ?vFC|<JhxZjD6PqI`gZlgcc)vPWqN$?tbmA4<LY;M6!uAkw&9=kBHLh&N=!05|!xq8X~$I*g@iw9eQ+0#Op(JP{Jc4VQ(oUF~)C60__@euc03}<1*3laeae)ur@A{T9`G#xLlJp22ArI0>P>nX&RP_j0hE+t3r^GG8>G@Mx)c9aluqB1)I$$zJvS-AKtzPhxgFF?%-a0upQ#Tef;Tu{^EB-L&Jkcv_Bc+Lqv!u9WtQJg+VU`vC9V13_Y+EWKD}%Dh?2c*ry^vrH!Sc6bpmFI6y!oL`14I7s}KzNhDFtP>ctxvd~$mK>MKMBLap=7>L+Xs!+o?z#z>G*AxUr>;OS1kcpxgVy30pQ1&q}cYY7$b~lR2cZ|qwfi**Ldqa#eLS}SBx|pG!k66<xc)WTirOM1wld;4=X&{0yBnfjb2~6UpC{vmkm8W4?YGF-8O;$;goK{7tc%CQX$}=f**FaS-SXhirup0Vuq-rZLFc|`v<VKA=hE{lTe_nAe?&(8;DGq}Y1P;ZS8ku0LMZqxDskHYocJ;7^?R#Xa-jS)jr;fX9*5p4~5GI#Tup339n8dbXk%KuC=i5rs|48)#LAp$?$GLcMax@u=!IY^}pi&@2MM6Yo<&vhzRaq!aRiQM$UzBsrE;qKxEw)<EgF489p?IpM<)J9bjjZRw18v8m16kB|bcE7CCKwnP5<86TZR2kLk@Y?K9Kz@x7$F-58EntBepheYjhQ#z?tqj@IwaLJbQp<{5#S|cCPL<-fPMr9BB!dTw00`SngIX+0OLRa93B%1L;`t09*1!}`D9`W(n(Gv)HpR5mLf`sW2`~O03ri2KoAHL1OVmkzcRm7;;hmVMNB6q-|5+|ro8~5Y_BN@-x9LFL2d2^TpFeK5kP&0i~?_r<}4RA8(191^C<hN8{Z#bW^evN7mtieE*R4A!evvs5C{Yk;8*NFYS(Zl&yK7K`}Dv{?;p*E4=Jexdu(SCxv<_Fsf*;JTY3|KrgHB(E;5UYvWx&Vbl#0<1dK~Q&M}-&Dqd4xVqc`dbA%F`iTueOh*L~qOl0f=d(6X#C%1sbis4p}X0S^Z2V%UmwXIKZmC`c_Y7M0r2L%c^bTn2{`H<5itT78WP8@;dI6J`8Qg;l%TsXq!3yyvqne6(d@eG!bq(>DjHsq*aX>XEQnemIcyw`<r++CLy3avKBANG)eg>WY%F|aJpmFq3WCYayDJYaW8qJv^AJgnEsdT%G5_$WkKxdJewnC~a5tV0F%T54HnI%KqxjPu(Z&Gbr08|*J2!y<K%`=b{BL%ybda?pE{Y=AWBD|<Ku9xw%x-DArHA(!k>w$*KOKtyqIMJHu4JRY{fDP*b{g7)OyR9~lla>c5d9f8gM%cIW6M5Q|akLcIQWP*Qu<9NkXGpo26;o`q^)=dDa!<G6>3KCimxD+ip=7P*FeO-1SV4CBz)Gy}^qL=c^4Fxc4&td>CQYDTX5w7Rb{e0bZrGueQW(p-Fom(_Upuk;7Tn(ragcLPvg%0%9usF@-1d;~MEBeZ~28HgB!DMNzAIddyFTFPr&)o{x)QXPUtAr%XZV$J8-9|EfXI@Zl#r`Lk94Og7RV6EE{JQjOJChv%M+MA>vM8OP2SU69^{V4KwED0hx6C4GNx63%JO(}vbDO(<d`PeeRtB{S_+5>QtdYP=Jx(&N^QJ27F-!8y>xhjvtqndRdeYve<%WPxPuO;SZ^4Ud%<^8YtclTLvNQ+(DYHOWA-gDQB%6UTAe&`auJE0z0$40%J}tT`OeKn*Ni|Vu@{W5MopV<d(1t`N*JMxv>by)?+jJgR1RfT;Ik4FzlPHhnn}Qke<tj0$ay19sX;J?>k3B61NSAq@kKXZsh8&@_TCn772r2iXK2~y3`7<i`ykpHVxT2(>%$;Ndok&WUIuL9sL0NM^R8*j|JQY12alN>ZpO)N3um|m~&K4_GLj~Zw7<2V-4nWFl>Znw#!uDby7dHQT<n2-}GT{#xE3`R3r7zxr8qJsK$H-tb^&JNV3?9|`j~780MDU9BWh>FqG8xgI(k#WL65MBo9yOHsK24=IVXrp-0B^H-N$BiVXuFODU#>hAu@v)iE5_90*VflQ8L};2?a|A*J&0(TT1k5;nT)fSB%OFI#sQQT8Y^!bDK)opdP-Nn6dL@A?4^9$>b*y7k1{$6#C{Gz1bG9v!ES`k>CR@rV)X8j%iDWIq&dEhhG$b?_IpCOOoMcvWcl_KVBA1MZ0ai2PX6*T1{Gg<(=G3o`6gs@_7t})JL5KGx_J{DYV*Y)<zC<^ea1UFi`ILZ%>xxry$zYrpp!H87vwdc`%$!6+M0lQz~yttUV@{%ts6$<U{d#VpBpeOaqo?wMG~3B9$i<+E5Lj0eBy{}WPW6EO?QQznn#rNJEV021s9PXjMeGeAnYA;jqs+H&8ijGGVF3JPNxp&ko!&_QyquXEkF=ye{OL%3#WuAjZlte?m_@2!#h#w5lYDp%W20rE+UN@gk2BC9qT24Cc-RFWo^l*1K)N0DYZhUTXa^-^1-Ht$7F|MLx6Xj?5xQoy3jlzFKYnyVkYpAH9Jc~PB{!3YLDY*RN40xW+l2LHc+aU#Yh?~jX<6(ziMW4)pk5eXhsQRQMO=|fCJBompFQU<w(6EN9_ZUZeYZU$loy+`s7;92Q_1bx8_$$&x8xaa2uz^4(7Z(5Bbv9Qj4!T3JD#;Mspj}E4-edY@+TX>d={6s|;gWjkA#kKPI~Q-xs+b2CVNV*p0DguFzCi>IIK()F<Tag%lf+Nki@a7)XBl6GV}R9;u;W+prrQ6D}0Sr&INl4RZ3l=ZiwA<_5Ef=c1ynnnkc+Zep#-xmSy^Lcr{}uGJhXFB_k3%{APJp?y&d(Gv0<w-n(>C6=og$)cg$BP}XXA@nAo;}cxp5_dsT6UCeLiGXS=uFE!ypq~wE#sDx})4Z8ywL}+gZ1DT#CE7_~4M9Qi%0P@gOJ82GO$PvXwwavAvu&Dbjb`=vx0WaQ4gV!Bv*#|Cg9Ux7q<Onx46Rk)KyrtuT<0I9iN2m_k2A%uloT^_XtjxOeVaGA^Jb+O3BSBCfdep9%A{DbE9|_NG*=NX>5o}Dq-x~7$IgQWaAX8V_-?m0T5r^?kThfxb6}|*m<)uM(%q&UEY{p@{>-mOPe(5OGv4(ib+C8bwwkbXzR3o~6veZ4cH1!3X@ua1nnCOUy{hV{I9m01kE&KU)m}}THQBskj$?FH%llyK&qlS<ouH4l0H<3$bv&cD=pd9Oz}yjt2%oQ0pQ(lra_Ku~m4<8i?8#}yfj`JB=iB6StK8Mn6G%9mt06JQCD6a8BduE7zCu!xR|;_CCW{A1<wG?iYy9|9$6;kxMKOJ>q$vB1?o$THm7oZAV<RlBqt}F*^>xu#lYA<_U{^`9xn>T6Hf2NUr!Fz0?l{=#7BqA*NA&ZUvt-Jg9%9DEmM=CLXr;NxZ~%Q!$TzspJESfYXd%t{VRwQ5c~YsA^@|6W{0Vz?XKV>`nhBj<xGfgY4aW&S3%}65@Nl~nv-5@Wx-4OeZAA6n^%|K$E5lxV&!X@t|HPc?>#p>_wP^Q3P_&BaMM>9rwDO?sfZ{%Qmc86aEv}hmJPTO?J=QGIn8YT8;%%v(PG37sCTqc8o3%zaLCy6q*Ek=ta<jE=WY7DWduU~Ad05IPYU8eygPOM17!ehm%6@1~gD%1$*dkmqT4BJM7Fg)q>X|pDb6ADmDs?B;O$x<JI$h2N66i=#=to?2Ho!Q~(HA@87Q*EzgW^uD_{C?}G`IA6()@_#F`0O}up@JAp!uta1c^p(79bDq;L?AH*wqp|<{@@`k+fr>)_K`M_LYJNH4V`^T^1`kdGcu$EVWu;X%Lpb52|<eJTx3w{p{1!#zOZ4XkR(Yz!GtNy6vIFG8gFx(;$#eZ-q4`<Q>gvDh_R=Avir;&KUDAR2c#WgyA}{qHS9!o<a4vRn+HdrwJWM7)=y*$u-2B<!N__B*`-b#$b7v+`)8TtQe{Ksmp_y-8-k)G*%ska%bqB&wSjaCnjK_+6(R03x}%m><Jd#kp$Ed7A;BXK^qVhge2UjO*3#w)Pa88v(#HUS(Vd>PhDL`lO}gbUj}S^-R6uB6K~;Yrf+#bo+t}N5KdSJ7Lec@f%8^f8HQAITZF`N-($o}HG;LcK)L0iU#eatY-Ca1%AzM|+xE`KwR29cy4O7kM&%EbK%)NTISSnG29)yh+~4d^Gq3D=>GEJZhl+-dfjp{vjdNHbn^n5?fy3!FLg`!NmuO+drH<UUv9z0!BK9u33|&cz&k5Y}y-+Rk=TH{w_>AwlAnw!SL|imqOofA6=q}qokBS92&ZkCcgcRKaL@_)hb#t`Ub{X{h`aN-e!#Ix&;7NQUpi>`G`n(CzqH=B{m8ra(HLR8rsI8Mw?hEG6Xk?(o7f_0{qT=-m)$B5ej5v_U^$TL%gfty<OL}Ih9$j6^b?$xj#*vn?uVhX(z$y%QcPGW`r=X(dthfQ#V#WHAxzBTU49sMzHDaNBj_RQ+b-Zm`otl~REFx-CIvQR#NUn}a@;#32%vHpO;TT1zf~GL!szkeStX@q%)ez}3MVH#5g~ZGwM?sz-4N&?J#2YnhP}Ob<vc5#AZlM1{5FS|-k~+U#_`&Xzj3GN{N;=(8LglZQU6yA|>}bXS1?TG?5F0|+c;K;#c6+OA;Ha~l8BETK{Kev7HZuk;8M0owSQ{eT^ry>r)NeqnIX2F>Nh4)rPKdA3D_yG?T%N#mVaOe$G$Hs1w3DHiqWeoiq+g{i%uyHxrNJG*`@`z<2J>$g-MYBvwq4KP9D>CAp_emTem<gtf$9{naGvH@wJB27z`68?T3<T2iT%*t9-uDhY<I9&%g5!zBfXS;F!H?~Ie#uHvpQgNKNS9Xk3T~bcPemVWEMsJ=7ro&bKE<kdV}GkjO8UL$APY&$@lW(d$N0^I*1V=p0oH*gc0oY%CMWTRS9tBk`reFJuX*vUJ`%4L5tPTXyzp@3FS7pG$m+NyGx@l`+<|~v#eX@dHiB_2|)fwd)1`|ZmHLc$TVZ?Y?dl#*o?|FpI$*aEvOP`{oXn(Jx7Pu)8&g%nqrucb$f18EBKK3s~N>Yll=6vK`R#0nQbc@!s@O<+_X^owUl8@9KD#~CNgkxhmP=~?|8;k#4W8}>0Z2sAKfyHYl6JKf47*2Ji>?-x8(+bO%El56zVRdveilcHl-P!Xp&U_<nvHX!SyY1wiMUOCehal<9OHbzGOsRDZ#_V)GX#{uGXLvQdRcFA&t@&N8HsvW;rGJWfFU6{3JW>dwW*BTT1kjPlN}OHiR#FANz`kW&>>43#U|EGUzx^dxBKbjA(N36hw}vR7MA81rCv!a2X>rFIh@W*A#-pJt*hu$}CdBi(lDnNB4BR_kXF9@jyOHGZ-OMvFn6F&6)(jqR1!dWpnT_iK9${<SrAv{ZP<52q7M?CvZowuYiF|27Pt)d@|-4gvSWYRY?M?TbwA1W>E}9&?i2zR*{siKgkJPVjMMVgNnsBZMiK|>)zAAHE>rs0FH5EjR60RfYxo{V+4Bs=FN=Ll?jH(hpiE^wA%%^QzQl^I{_e_mnO>kbjtHW6d5@c?ODcyskPjEfmydHa{r6kO=$H5I3Ur>uA8vcs@2B^<m?{_A9kSzP>|{WohU2F8a@UrCh#eMS}pR5)56IZJb{=<Hl=}VoPyGhsfyf)eP4y`ESJrK4~P(P8JgQY)=J(Q_IjE^VT)AQ>IPPqf+@5Zn{xZXDF2IHzqd^a9<%4#2L<z@GZ`@>-L{0XHD^7UN&(;0$V#??k&)S!9ZC@+Lc;=&7S}nGaugVWtI38V^BSy9sad=g*hrEqpOxr<v*HrVM+td0=0;|c0fLeq@!<u4r{&>6MUsO+08^crw<R8-=qNhz=7gkgGTp_QUPO9kLNjeai3LEUmiC6N+W3`I;dvwkZkv)fzJCeXMKN3we^4i2ni9y=HC1upl-SU@j*{5>0ji+o^eb%o^Xw-DzE({*Tr#|QmYyOn%BAK}Rl~eei`vIKYNN;v9j~`Gu&2L5RyIrz_afIK?h&&vsHP<hJW;-WxK%AyJhP|%9CXn#aej(CL>`M^L_^1nS?cpfbYh3Uu<jrUNu_XwrPA3J?sApizIEi(p%gBxfs}#c6U2#BU%34WuWOPr!Gz;3f7td4^wsm@qn__;#AVAYks_pajP-tvrv>TDvyFjoP>z4J-CPlh5{Y90cB&uX(g|%j9Uc3sK`i0lV&ZK`jIa6<C_vV6DpVOoyU}HE%6#eKJ29};IJOL;ZR!}B*)Qy)!gQ#TNpz;1hRLoxy@+M&#w?fEi-M|Yl-NcLluLkLspq9W`Ls_;7<!LX>AftL5eNsSqV9;&VWRm9AT@>b>Q~ndX9+rb+|R}NkO0WwQ<jbnhjzXHQ2KJ4L|O`}fDBsIZG{1t4|^V7yqk4UfI=v~BzQuVv+xaR+_&Ly@VOjPmd!%Bw)WhyA}RSQJ8hZ}2n+=0ZVhR5m}AZ)NX>Nq)^bJE?54Gz;aiKY3_r`ow=A&%RVh3(74<Qrh)kiB!Nz>}_fpVZ>BLoN!Z@>?t6@F2yeSeJB&jGznMmw^fft&;6{u8bXvk6z7@`vdrOCf&0K*aUr|>R0y1kH{%z%od)FolC6WTMk`M`?$hx+0Tl@LcD%`zj@zZ;98@DyZnJ7alQYCgIslI@_9v^Bv}c7iAz+R8lnivW}jbjmW;s>&%?Gf3V&#GLS7z7isozRXt?64WCJL{XOQTMs<r$Y?x+a%gN-G-6D<^FlM!PA$5xj*}=XuZbJc^@af0@k4{9_&m(><vB7^LV_5MPjTvm_!#>F^_p>V;bVwh^d%ABRvVE1?}A!RZBhJ1RZdk5ic`ZF?8_-3&YUtCD#OoHFZWGxIEGY@Ayn0<j420UXvCv2SNBYiI%UL<3QFXN=IG}QRWp?vmr@|q&%mkfFB8EO>C;cBY++;pr!O>ecbzvR&NnWQ>|1+eV-K)B6oTAJ($NW3MG|R>!1lm=#?<05NvtIrpCGrx+%u-K*%~~OECc39p5Tfnh|6%7aU+(A5E+Y5EG4pzTrzK&vkPOtbcI4~A}9KI+Tu}48iw^NSeMQ}B1Wx2_8Yz0*s{ir9uaCYs@b?fgGRu-<|QcA$ewC3FSE^|*_<wtB`GB9*oEnxaXzwK02P1E(OR+I67?C$xda4A^J^53!#iWW_c?rTVz=5`o<~Xld{Xf(qn_U+-OTvEf!K+Bm)3SJG+r%JhL>thze&$~-S6BPexOjBZOA{MvA5b=LLhm#4(?qVy%T_LXic|N(ygSZ6c#HO)^=w+;Os$xJ3`<VC_lBK@cGpII`(g62!l=V-(5mmjUczA;%l>QvZN0L2ve*P+p-DneA;&??>nz1zn0H_ecn5MlMPz$Z>Ii2pdlni53f1<x;5SX@T=`~dL%f}L_cU)s=otjviPS;)9A@JJFd=B09|FCD|BIGN25fUTGNFxCOE~8wpqCA(b2n^%TTeewkZFe#EXh3l>erJt9Zjk=Mg4=%YKaGT}8|f<BFYC(dxfDEigaIp}37KUB)?oU;h$_{>soc{jvma19bcdD}|q4b5l+T6ZTKe1zYn<e1^~I(oorjva4*f^P6m37|Ka2pr|v+78E&?AG@7JCXmyfA?gV(>O!H#U*Ch(tA<<4@+d<<b^w=14EWF~|6U*fJ*@d-xK1p0UE;RUuhu~qoa91J>!~KD2{h^tm=Pu|eVNeFx}3x@CUr+QtY2^H7u<#yzm1`8L9|T-i(0%6`{B*xRO#jY|I13EF2-Pzp5JrcNPQ#MO1zh#H5=FxSKb%;OSjnpxjo{^;kXr^n)h4UZmtD}kG~%gUHi0gCa()RV1$*Ywrqp6P+j_n5IRSM?H}wI0}ukK*16`>O@p>Ug_JWeRxI8=U+!EcmeJVw`Q0MaO|whBj0ZUbk`pL$pSAFJF5JiJ@?&`gPI~=AflT$yt2Kei*M$o9cuDHv^U-bJJ7`#osQm3InoM&*J-RUUbv~#*k;ohKD_kVN<zy==hx5e<m*FKRCm$uW<d=%jI7L|{rHN~qo6w51r}t(7^Ci4JYak&#lT5s5jqmnqe}Lxm0Vv*-6z@aMZG@!tcekwIm0@`5-uGn%w3M|-yQD?m0z_$=$>5h}kWbRZSdTfbK|wzKF{&60%&RH5CD@XrgVMY?inRwPVet|`2+Do#yjnkl8zx?)yu6qrny9nyL-+S9LcDC${GwD(vyr1X$=oZC3_tWEPgn8P-5MEoO-aAtvfV;dHHpT|-Iz`To#Q{NH-WiDAgkq*ltMp*`|S5jgmZOCjF&*z7<l%Bs;B8%8tjMQSJqg+9l-0kZV5-ZcM#I+8*gwqX;8_OmdgGz)WGiAkBO`Lc`E~`Vf}><TZCXVnpA#i%A%M+2-+}4*^8t|Fxj9}X+IPzs_~E?ZciZ1Vxev=W1{-`+`r&FoYrhSmOy|k<)%G?nX3>6yS%|_0|0BPFfuCXcunQG>3pAj*$aqQ(vMheSbL`4LB)mU*hvOM{&Q7^5b^S}i{KvrbbM<(@2+WT`&3x#Q>hqc)tXb2^x~*4X<VF2LtfHhzsIF)X23~*V5pd+T9N2{_FAh4ibcE`h3G1ZSh*@C$R7D=?e?J5C*qWN0N7d!Sm=vLDUiC(t}?BCRbO`1B$QRj%t0V}&{8}(ox@AvWhtO2#Z(eJQ?{R#ZSOzsK<DHC5^bcQlSwaqbslbX-TX^nbVF+zlwPFQS?uOmVBGWS)kc3l@fmH1frYM=h9e?V6z(;n;e^Sf#UUwmz(fcNk7ffp`(hA|!WZ#dPy^x{axmq1oD7J}_AV#VV(88}3O44Tm~a`VG}0J1qP4I2bgWoI4bcXIW1(mq8;3Tyu_2m`=x9|_;Nkk0BROZ_0>PT|-7fq3uxZL#d2=}8Ar1YR?7Md<&G@~Hd*gN{8uNfK^f-p<gzaJCd5({8;U~p>;>b}Z(Yp@c0H<=ez5(N6nG0XuQFbR5G2>g2@Lv><TtKw{P`iAfc{PMJPe8Y#W)hr)B&6qExHJ`jHt_?I2I0-37%~#Jo(yZ%Evqk4c0t(kPM98maZvN!Rz<1&ft)yT5J}&UXC(;&(tU`$($fr`Dc8@Z-9E{V;)i9EyT53}o@I$nGQZeg@{4-|2!LMsHA0)_B%g?Dt_apO@e{^UpHp%7;{J?87Nh#43@E0`+i~y$svV{&M_c-|<{D^N4;?lu0`zt%$f<O6w++>N15t2uSe9KunBoQChpZ;9UIJ7}^X9g?e=^6^YXfN_zQK6GNmkNTo<mL)SHfc*(#AUq9F7(mZsEfu0m5kOabgR<b=vh+TQ;?&7*=hfQ>7u#fLvt@UAL|pdUUun_UvT+D%I0h1DEocQ_!0)H((8-UG^75ALKrU<`KfVvG(#miq^$JtyDD94KqMUlwYXQ8KBC?I%WH2gEsE1e(h^p;O1UCWD(O&L%+j;|CMAa*DJ7}k2r?!<BagI6f1R)_miu+ScWu0=Zo#y0{3O!k|=4@|2%c<Ci*3cg0=~En6OJAN|N^mNL$a88x94WNmNZo#oG#pS5@XThTvs)vn9ey;l-N{i8P`L*uCn#DwEo6;y8p>L}+d%Mq(N#>(>}7bj$VaJ0A~t^nrilEI|pYNW0{^sm)nlF&lJ|{lDDIWig<A2=1kGdZ)owE>^3>*IpoXyQ*Z#ZgR7Z3i@m;TQE_MmZ*TuP&jaHN!Wtrl>fT}r*nXxM`Y@F+ZL1zNx}<zwIDTDu?8-`c~&Z29WH|I6h>1Qg-J>>xjNT{z7<(M7Q%~8uj8!gY`spHXle(|&`z2yHgj%6G%)$E+Q8`p71~5a$p$8ur_MI_yJ~2-u5W(C1M69TYbd=yoZl7zJVL_Pj5)gLtr`1H7?A9(TUFNj(tS+sbR3hvBN-;ZFJW;)HY==3$|<<^f>I}!HGHyUCy(9|j93MU3cA$_5t`w1`VD!G@WXglMS7JG$sy@TR|RdV1)nLpQX(k4T0pF9xCf2{|0*cwa^&P5ZJK_828wknUeHbS#UO&rx3kh&_;3PM7h2VqD!lu-cQDrd6xbV7Q|Bq&Jt9T1N}(A7k2a%qJwJR%=2I$#XC{m!$P1Jb-2$+S8Y8uU8$OPRmB=eO(d|2fSQ&PS7q+n3|LTbqf@EWXvwa@m{{rZsoq^b&NQM$`;MiJVZgY-VM(bP>m-~5XK8t%8MOu1({>Rnfbm9Jd&4eGKg1r3s9B5d#pT9gfkbZs!9|A(@P(kB>D?HSfd6-aHTpAF&*3ctj+$o1(lD(!-4qK85DJTfk!3;?-vapsp|Gw(5TF%D8lsOjGLN`y;dC;Zr=#{sL8aB)wn=1iOv5QFBQHdvx)K{?w&9u}do;{mP6~M2_5lT`p^iG6%@i-Ub@$ssEdO=y}Ldj0OyFxMuQMBM;il2MP9i@`x)E*o>+|_muMU!u6A^>NV$=XHHfxsg&=v;MCs{H(V^1^1oN&vVwIws$uh39mGz|&f|bj<pk(gsqf;bmU^XSX}f!WHt87zlR%CE0edb}y;{44t;wUm%0bl95#^9}E?L4B0lLqKIhE17`~ih|K5lUPO4B)uJM$kk)Hb+R#>jk1#LP<Nag;`CjKRR#dO6R?SizB`VuqD5*N_$@FUFVrU-fE5aNN5{X-waEw!{uv_M@ZH0YHB`%7TFE!tz-IyEeWhJxQgmlD07v<x$l$ZmX#h>s-e?Ga3?`fMr<TX)5yUY7R0MP2zf~lJiy?CwprmIQUhr&=r{-LSqsGX?{PfLfOrd^}x&nG8nks*igE5cVOJZTes;Em*+JNWxT3W{GmPR*iy-t$eAkw=}1Y(xkHRtT2)ZPM8ZE@;!jB%>Xuk~_wUV%^j+19UrQPL0r65IekaXY-n0;=<`MtM$uiT-h5dnAlxb;!+NoyEn8BpI+-H5W>EEN+*12P>kIU(131p7i5Tb%P{4v?I-Ox6)lXzUZFcql;p6uvsAOsXFJJHiZg6kFy0dvkUSrG#){KMv|`WEYe97x@6uf11asO-iIF%UPVWW%chsisb0*7rpvHN-sH3bQ*mMdiT(He(hWyO_$+9;d>Z&eUaU#Ael?Be-kQwKHz;w_XNDIS`B<Ew;`<x4?@rz!2&)uO$r`k{?eUh&7m|x09);zPm^nB8&$_}TRU3BK%x;BG6;#q7JKoW@<9oL|COh7~p8I2ooCVZ_%3^-6>&x9e%iPeWpvpbqjtaVt3xE>tkN*mxJ>$7iKlHuk=+S7ZHlD`2^cSq_D(O41{D(;up<SFX`!OCc6go)qRo&SDi=FSmpt7J8baCWB;&qA6xPC@jreRgehvxk9}ILnS4-C=>DY)RehXY7?=lW2}OKsV!Mdrk_?bb(k9Q^3<v?%*srRHXErEr)Za3Rl0Y3A*4y`#;M}w>wpvAv~dY$b`Um1T)QN#V31>37kEIEMv@5W_{5P8pPn7yX3}LuNCIyH!V>Gt)oL)S{EP||LlSFtv7QrSfq!7l)RSUdMiV0Lc6bJw<>)xg<QQEw0BcJe&Q@z4z$&ECdXH8o&Vo0#ncRsOc^B(W0}9WhcQPkYH@kEPoGlc33;hihrjkeLxj}UHRd|j$;O9u^8|#fF~*wDxE(<1N<5U^`*r9&*6jX>&T1N<2Ft9t80FX2eHpA=ipMX$2P%d#JxOV%4uoe@(qYfBmC9cW7@1*vJ`N`FVidm3FR!pzr^6K`W_;=qAdF`B7y&jqJZrBbJe3E$5cp8yO`V4*ZBM|2NL~>99*a9awhkOyN`;5`%6CXKQ5Ni7-SW!=ETb~zbY9vf;_SLEB5`_o7l<L#$d6P|*gDu%790?%(#?3iPnT>~rKJwwJRpyWl@#PFUgZ+YdodbvAkcgF4|8YVd2dSnHiAc}V2~OdPvUKtOjps+pjlh6BC_~^s-`@_ou3zaf{HiWxs%i*ZIw{1H$vhb$%-&)`-M38VRuU>-eyI(t<~q8*sB;&+Lw=Q?^4k~+Io#p9HYZJd{GsbkpmuYOy6wQ46QxVV8FyqG*AzD4**-Ny+2g55&r^2UU*2$9}g&^7$&ooJuaHdy<Y##afAQfo1jUi)CTFtyIa2+HUKB+7sVer($cOpMtbf=`b&$J)f>kB)W|+#-gx&enXsC%cXHcYxUFLXiY&Pu<rxH|c61}A!nRS}LyjJQzx-++GG63#kYVX-6DU&GxiqFAY45md46y%3AC8HSYOkYPaK{p%0|6Vem<0gHj?nHn#|PXzvDNLNry!fLcuN>rOF>2v)q(ZSjB%Zj)I}u6!H*~U3YU)(u5||%vviJ~9}a>v{&DtG$at2Vh@BG0rnP$y=yvX=8G>yMuIG4b70Wb<Ed3m$PnbFYb8k0JNOL%%Pu*lXwcsT|wA`H=->PDDT8!l#X-{t&M=S&p@jue|OL^p^R_*aD1CMOWjJbD8k1fe)3qWXTDyA}VU)5LRipp4-lmn5vF!V{%cx#2A9@1zL2;4tgaMO3K3qQaQuSrP{>*HfBUDfR%J_|3&!vuAVd@4W3hVpAGkO9F~_)LD6+P1jTW^_>T$t-^$LoQDX>C6MI=Y}?2<wSUNQA}ZLWBGlH1O%U#tM2?ywyls2_Dtz!1a?$;^9=FVVu=FdeK;djIEaC50X)AYy+&d5Qz}v+ZIRmX5t@QQKjKL;!Bp$Vo+bU4&E6s7{?){-2#sXgu^uQJN`;smaJ((ngn^*GbK?&=gk0_zs#8QR&>Jx`GGX_NP9m%>7;nK~Len>nb@vflyQ-eDBxEUX&Aj({G5548wn@$%V{vvs_YT9G{-V!6xmFYRfKQ(A0#3^hWD<Z4_%R_PL6J%42f7IQfS}IuQA56>wZvtF-7ZUMW3uxWmx{qQ&(P`MI?>d$Cv-fEAy99OB!YQ6^L{hsD_%NP0!JJf-e0)DZ%_cwz)Gz5*R3d5Ibn=E;xP?jZ(UD=!BtyPbzN?1d8JS=m^AYwFy~<;H{8axa%+i^OkPbNo#efa1ehLw(&Jn9r-U}6HL_TFO<fm$gB^{4Jk)v#I|$QHr$ybwX$Ft~_XRY>lBbC-DoX2Z&8eU@#a_Y6Q2dbnrgMM}af?TjOeg!M#nx%A{ga*_n#05&yjDxIc`A>>uxRJeqUnNYvKU5Y%%iHXPiulv3=hiaM_JOW%xK4ckjt`l17yw${jz?@AR~4>0gjkQI>m&d;DO47RhcSvfML7^VRJ#|{Rv*XT(G^NW7+LQ4Q}Ws5yGpyM31er_4x?GG6F(&jc>au93So@`KQ&eCjEiI`QQNjiHGB&2|ED=*XF>0)mVF12w<zX5MVASlrFFd2Z9B#;?eZai1h-KR>7#C@;n%{pe2`!#{suSf}2g2tCM)4d{z=@X<fK(-TfJ#<ZRvGT_5!8u*{5|f$b>#-Dn^qyTTmhb=o!Zo_kV%Kg=gCK$3+DJGc0K?M#}I^_Z@B@qhV_t#z_C!*fD4F1s{b{JF!ctBl{gno)=XcFq_kcI2bCKEltBOQ`GMV!fX&X*hx6zUyTh;HAA+!wvznV8)XS9TZ{B6Sm4S|D(2_eXb0k_{{Pfd^?tJi~}bue5%`nZQ6J5%iHIfO~_Uq+>08P&|3pHz3K#v#xI!?qb#0u*SEH^dB`?hjtlH@hm13hWS86Y_WF#(RLyG==WC78t;ak^csN=It^`~1eM59#Hg#QdmC79!VMXB3y<6w-YjmM=5AV$zK?!&3yY4xTBBB+ZaHKegBq0fiYz0im=nDa_x?5^fYX}x$?*^T?1m44BG##*);JV6UE4*OSFIccl-`w*26fC39x08((!TXfEw%2dq8_wsarR}i}s^<gj0~Jo;&FUxGap~%s*UL!hkZSSmJ0{Rs(4SnQJj!430sNVj9h2-A1(5~|*BJ_Gb-*s`XfJ1(sEL8GP!tgGXk!b2tQ2M4_2>*@ph*(cG8-*5P$7f?&zal$FTZp<!6CqERLdu&Pd*|h8L~+M+elP}rr~n@&C9M8CzhP7LhdQUL_KmKVP(M>It|!Y&BuV&-Vr9-qX4zN3EWueb?yWXXE&&}QxjF*l814^>bDcS0<Ir1M`&1&y=H9)u>9;!)SoDpMXjik_xu*6RbShl!+M93=!-jnHv4?7k$EZSndPM199i}qGhZQ{XE2U5Q12$xkn4BxGK`l%z$#Um7{;9)jFj<4nU?H_JWQ{23RYFEMq8)mQptMpYOR1O9yxap$yO@|lBX)<!O3ze{66k}+36T3$=)=`GP6-vIFw!a)VwQ(cotdbnv)r8@rn)l&*ZM)C3ZLMr`mT}|H`FvY%_T>t$-)8tFj$Naq1d4P$foB-;ly*H~uH&6~6VbTBG6*&y+`d3knmb5#wROjjxtmi6bi6QUT!THykvz0GOK>fanTGVyoI5HCk-*F@nSX?)4riBJ=S2&R@AMdx%imOGomWZKZx153v)+3?Ag_ph7pdB7?TlZ*dKUJrDL$ahX43N&IXi#rC5*X=UsAqxBHgs8j&;X#hBzz&AY~NXK*s={41nY1V49I94ysHb{|&!gFl@8+9+f*}I4zQQT}ADJm-{_FwVy!E{_vH0V-rRQCHq6>t)Fk*B*`u-o8x=A44<eTbIZ6zZIwiyvj1{n%l_K=bR=h|)aa4(2<5qw~zyU7CaH2^mEf5~iHW-lJ4ygTJRLn*ERQiU|*3ntxOASEf<<Hxo<6ec{Jo5KO%qWv;)|0>tsohq_aUhx-}D!lM_0D%+?_%l@MD@Ds-*6HZmd{b(pH8Yp9orYGytTL!3eFbh0?G=)RRSxj!|f3k26vJQKx#H~=2>$8il$VM9%yi;Jsg9`k{qy#Cu2^lsGG_?d$h{Ak!x_C00AkN{G=L`H`BDIl7maY#rI;5&kC{nsU72^VK3{hbSJh7T+GjHKGHy<?H6^?q;r6w4wvrQi0G3C=ZgX+)B)Ww2og<$m&5F4tsQ5>N|EB71n`M@qLVAC90yH01W9!+EO5)(|H>EP`{9C<qCF*(M#NW<PLW54mKJg?lvlm%h)ZbdJ#dMw>c^vEEHlsTBwR}0G;RV#u)Ma4h6ER_CyW{8!pF8d2mHq;yD^0<qk-SJCcvz)BiAsRL?4(=hBL92B^kSKiTVb%l~7GRVK@4<){<*~yayQ1)`Y_^5M2SGxX-R7}zRI0LQ(WnjV2ap-C(pv{oE}}DdaTx2xc%)(uQ6luwKk~iJMAD<luUVr?C|`32${@xdhCHBK8ZjD-m8W*=My1FjNcN#WH!9n^FIR3G$kfIn2x3t@^q8pqjp1#FaK|Q|Huq2CW|b;DyKe#s-;@S`DYbfdUfzJ;p8W^ANU6X%|4f=gF7tmNv9)|pUA+puAn-raAn>B;h1nt|@E?JhLX+(iL`qhB<Nof<gDcAdvE*|}Ego*rx7g~*7akq_QjRuXN9j&WRv=#U>1<AdEmc@n>Rt>dS>ZnDE>svp`Ed&PzpeiZT#S1XMp;BIVn{fAUci9$1fo`U1$7n;*7i4UO0h^ttl6dD`QRdMTeD8)t|N(!4JYa2*aVMq*vdmAOB-;l^+p|I$~+{rB=%MI0EiGI=|pUc#hnvI&@_VHDJs20ba7kqBx23_5fHvmYJR~r|8Hq?9ft|X#=symR^VxPBweVJ&jIgJz$MFrnDB$uILN#;qM|6d&PC5hRc{0O+NrlsK+)H&PP+lXy{H~%k2k#<n~)^?>+bE0VfZdUr{yh3h^1GwCm7MS?AvRCWe}J5s76+teEu9<&YMR`5p@~KF$AV7cRgs9HL^Qb#Vwt)IBW~2giX{n|GTdko!wH8XpS;lV`L!(=S!#!Y{^$Y;B#*gz}iQd%3O3=qpH@_qkIscy`{J$kis<IB;u`NvGGAW=EBE!iS}eL9-jyaqkz-VuicOflD{neuHbWBvtedRejMSYDhrRFlpq&&*)n}DOrp|7;%m-Y4bjVh<bbAl83{fWBdjv35ep;p;z?LL(XxjtK|rms=jX|Ruu)4QK#O)RBca|XaQL8&N06i5Gn5o4`3hP&GAiQBn^m-%OJ-9*^R*(d=2+G;p$Gf3E|6ZUt%B~*dDr92h;NZODKagJN4Yd_HyBw6I@itsFGG&+WWSlz&WriL6RO*snpacy^y5>^<tuF0R#vc^b6UWKX-Za&`?rr}mt*@jwliH5DnpD|by(RcHq(G>{tye6u%tqej@m@^y-ISWRc*v&t9~QnOBKr~$a8Gisdo%Q*lZ|u@ug+p_YhU|BCLh!QZ@Mc4F?A7w7J6?S>h~;o^z&?AzYuk?XwV&<DwS5IYM3P{OQXPLz1DO8I3Yu+TG2;MmY74BeGn$7-(DQ{NZ;=hSGe>cS<LP0LaJQ+?PNoejS4QTzB5fN}$-pdbG@Ujlpjk_CVAl=xOInWSr>4!XjP)LrDJkp6c8!a8ZteDvDPKiQ5)KM=D3^8Bq39SM`u-Men|aam)e<ykqR4+_$H?8ivfs0VZlZD<b9JwME%bhgVosA)j^r^Dm9Fks>RYf<6E*B)I0!N!?fMlwB&=z%Qz>#I_=-3vR6k9UQvT0ke6v6{xoFpX7JA)1!uiuoOKG-Ogy(3C*J=S8OUO+_FX$LP1iD2(1^8{!p-5a=yJxX_v7$6dRXk{2G;oz0|RA)EigAlHD(c2o%v_X7`F&@|NS*n{=z9I$pBjOcN8ujUFuM&+wJMlCUj91jBuSU<}bMih|!OVu=A$E#PLEA<V=Z`q|mKOZEGseYvSz=nrVArIUMogg1}F+CFeLZM90%z%;yknsG+=i58}cLw*W62@^1E)!cDQ0i1Vw`G%qE3s+^%Frr!UDAodZAsE3rm0<tnAIckJnz48k^pQ(_0igy3+l9Fpz9wcrD58<)eQJn;<VBgeR9J$pK%4}5m6e&m%bjlVIw_DgV%U^2vmg5GWB?=4mtpAc)v#=o1`&(eS*^lVT1jZgrzjn7Qa1-sEOe2@u#Y`i8V;Dt%+MW<#M}>;vU|TO0*~gf_K5&rYAG2L4~;6QT|~`XL*%{g9Xyq9BBlo0PA-T9m}VmaWB??621C1EKXGEg=OTKZn){!dS_;&;+sQK~=F`7pA@9V5*}9~jbdZZ`?!u{5zKtonxJmQk0gLnQRG?yF+7R#9%_4Z#HmDAM#C0$sffzUBIEZFIz}TG{TU0K>qL%R4kMpu`d&zLqC~;fJ{b4YuH2@dL{8x;+<Q%#@`9h{EhH9ivukvZ9Pjsa-Z^z{0QM$PJqneFUSBS;9_SQjXo&>p3wdJGr!hrzv9Bo@&Go$%ZHqj)GUL<n_E4e$lWl_1`8Jb7>wEpz{Wev%go^*F*oFoL=+R?9_d8SrImtoJm!JL}3EpN<tNGiu+`Yly)*fmkGnV`MCUa+*8a5Gs_Me8g3mlPD`Y&a8>R6#CwC>BzY8L{`}H9U?Jf`;*zmdh1cd}KOHPai>a7*XL`Zi>rw-Z$YC!CR+=khbfbaoz83eh`52#`k`*5xwpNcA-K2TM2CP7J$6Rmvo~Ol|!rZ(Mf=faQ~?JA_uw)VxT&#UF3iis|vC*Rzg0QrZ}YX=R)k|1?}0t3rmxVvz7*;n;9BI1bN1C9XJ6I5nv8OSsw{Ki-fFr{vbt_><h43bCtrwr+w)Ga*~kZp|@*UaajU?Qyf5`UGe+X5vvtz7b%2I(h8o;Wf@l6&+l0wmrepLm~&k?uW~r?Jw&EDdHz3>ouPF**U!g)-z12;{@sbBgO8-~cxR*p^YbTp+uI9Ln^s!lIQ}iKoHWgSjgOEZLp4Iseq)lT_Hb(bcaZsp2}~RgMaxj&#zbF-!G3~vbLg5}zcM<8Yl>iT*33XTb#3AS#UQ%n$cGZdhS>Ot8e@;nx<ma8-nQ@-6awZB@0WSKfGP1M^o-n@$R_7rF0G?!6B0KgDq)&1a!2n=0^HCH#+r&Zu-2B1GuAX3B8ksZEzGkl)9SHewGP!ptr#tEE{!dX)UyQ41<||yPjo@ETY%>cF4-Erj)zRr-;BCjY#G`pK@ln|ke7k4nNeL^cndVL{<Mmt$i*|ggw=cm<+dUy1dK$|>w;Hp5jWx@hyV$#dIaT_o+NY|(=TiUYN9ed7RPF(STvA+P%@xq-N0}7dioc~l7bQ=#$)eP*Z$$M+e`b8rD8!?E3O*d5JZeD+?lxV@KSudTJOHk9UDROM{46U7|5HfCQuPe0>Es)mZYaZO@K#aT$ge6hG(<ghs2w^j0~d3=mq_2NEY+M2^g0KI8vC1Rl<v48QV=R$>VDCqe2^(!G}PQe%U3N#V!OvLHI{N>RV+C<VIXXs0=O2rHzumZeV#vnA4ONd&(9j5p<B46EvKNgBf_#gymnA<Jq9gNb~v8URdIOfh2Snm{(g$>=BF{&n}tFUiTeMxDp;|007?FQC!EqD^8Frv9t95PIl>s@^){vkk<+USDis<Z-p#c;(RpKb-T<;S^#3|8;GQc5REM{i}jZ8z}V+{Hpm!bE)W5W0ceUkyW1;u95HYjLya{|JLosawG_XuoNK{(z(K~+^u#OM-3BrFFH8?A8!Z*IB7V3Vkg1=a46Xq08ELgUjQXAt|MlKoaBif20eV^<6VFFlX^Hw!No{7+r6@83hy{Q*5}1*POetDsTXoD-jbR=9^f43!!<%?65?OA)Ay1m3&C#jxsc@Szc~esGXhpPl3{=Z-D84?Ut(wv2GsFRrGl7Uk74ib5YoHkxdE3Hl#{F?3jeshR+`5jJ9QL2*$Ur5Onog<_iDJy`GO~^jR1;NMv)U!lR5I<bd)W4A%q!e%dims+8N_mw-ago)%Z{=)@`~Z$JA_ba!kc)n0tO~-!j~6TUp}CkfLZ$#5>SrU%5cnru0><z`RCq;6))*gnWO04zt2rmB}6<zIe=N)KOCB@|EcUO4$N}yR}TM(jc|?Aj9%PUf@vqbJ`E--A_zRfmAS0|fXR!3m!lU-9|tJ`T!M~`z4|UPnRR|>Q%9T(I#w}xG5-+h3&$XXqDg5048kPVU8u3iI}@Nb+Y9GvE&y`Px<tQ%ct%wqubUF`s>WVOSWFglyGl*bc;0T}{gs|d4VhL&Ig6lcu&CmRNDA7hZ_bM|)v!uU3+0ye1h%bZz)lg1GZ5vd!EmlMIxe|<%da|5@ULjZ=hcXj3&DwO0rF?G)F=j^gRJiF$EmW`I9e%ObP3w!xe4dAOWce@{GgKlRQ@0a`@#P$C^REVc~M2^J5u<|{*vN+lGjiX_K3E>3=8%zlaqa;FGRfj56<;VUqo7N*EP^aRkI$pN$YK$vxI2@Z*V*$W$|1GQ0dk3+!1;5D7me!8AwB%__*ME;xi5=SmV<|0%7Op<pVpRF(>vIzQpG-vT1)vNO-roe-Ml^Ko6k%izR!xdvB_oQ<e|A0#MsCZ~zI!kX{(8wp5`OTXI{3Q*=vyBEeJXPIs@RPA8P!wJRtdBR5YkR7*V7-mseH^^#KbEpoA{>&lbQWmINISXj}v($ep7mM<SoL5M)|a!-HcI=${fP1duluvWpUA@$FG3YE%14pPLsPZ8~;E0LS#{lWvU$j<XC$Vm_EEbNR&+E!QnPOVDtHWD~n(fvn!8WM!^Q_qZQu0G9yPB^Yp(dn7ZoGD|qNbPvT5VXmx&!~3fFTRgi4Ddoz_KYV#@xEdp`(({MJ&?lGz*qG_-zGz^Q~L1iq4OYb>ljk9IkCmjTa9Q-I6j0!8F>6hZfB~BtG32!RGGumo>p_xt!3k=lzR&){8OFk|FCCrdS3A=2hu})T!O{ge}9pKC}MV6@Ne`H-XaM>nlmFcN!WSr+<ae+aPTu_K_>rQdwHefZi<|z^5sGc)2qqFE+T2EuP3D~DCZrH(WwYKN(~zorr$YgfSg1Rme@1`UybHEx`9v3m4_yy2N6wjmPOK2KdP}VkgMrwz45*U@=YO3<dL=+F%En<VtQ!aY?~0_zz`!`*uIpm#jnItk;Zsj#f{G)>?vTnD*>zu{PBihqShROJRU@GSWw_@l~Ex~>O8Z0XoXlcl;EaiG|{E@00z5E6+-lChcs0)0fw}3f_sL?|6-n?y()R;^0UA>BqS)HF&s~uDL^-h>9TNfew}WQvJ9cWCq+{;CBhF(MrF9BD=HKdYP3|{5$!<iM*PrQwPFj*FXgX*n7a=2vtkn(Nzn!k#lau7A|s9HhV35|I6`HT4mk1~Zbgt-WQ{G*`{OqSbl~bnG=%c~<L(aGlhwxB0uG%m%cL^;Z^NVNDQ8J2IXo7^HV#Y$_)Ts4z$9S)--+)2i2RfUuzL6%kp5<}c8fc6ivI_CyWl;yXwg_`Fvhd`Jp+^gx;~zG-aHNFq;dDHx>5p~WaFs`zdo<bn6peR)oS3SRMQoT#tr>_SCP%v(14?1_*buyc}G|z%g1kR0IkMv0e*n&^q@@5s58fF)y-9M@#;&`QsziK_b)67KJ*btvkO7A#po@mND;Zo^hy>(QGo&yLGPOzZ&l((7T$-3ONf$#3Giy{eH(-WMH$TKC^?<7pbqYSTo73Gi^%S6y75;ClTgB@sT0)emv>N~6MMD{>neVSB*#p9`5y3*muY^ky@I8&JcDm_zY{x$K0n>2$y-j>vJVrkGy|-@5cRd*DXD@3E7RYR%p9n%lRe11GI0w;-#39akXO5`B#q)z(2A$f_;#}4_FTHq5ncFyPq}#cA?(&)9KZtV?E+2s82tN3*XIIg)Hw@Mp=@|{O26Cp;3FaBCcSQ$Px3^a#Xbgn8vA_zpl6j1e)=31H-3~lC0@qJrP?SoQG++eVllp#7lcUGwHy1yM*7#LS0^H`L`z`pRo5E%CQCNHGa0A7%I4U-Tub08LktJqBC8NHAMFs8g6&EGsEywyXm^>~G#GqM`>kTT$PM{Ru=$1M)c<%oI{_q+N2}UH*n+eZE<7mX8G<L6s319`7H6^@!8p{bJIJaC|0KfvNuzxIyH4`*|GeBrM<xwnYp}tsST!3q@#54<zZJn)xO3amjt)-Cj7XpaCZhv>hr@t3&HrL)bWEzX1RN`osL697)U!cCdkx|Wrx6Os>fEcd4e4E&r$DP5%*o!9EQ=2Dp$R8atl8~|DvhR*>}PL$A}@8{oG8`bLfQ6!uIU1aW2jB?Hpn10?>Zh}a0Olb?~bA<$%XZ>UJ8Q|b^rT_2$XfE_j^agWQmN(u>eFuXT-S`!5PuPNw<w?(gKFpGKTQSx8Uxm#?v^^;chT4weDr#NY#VTnfWUDe-Hx~MbKxsuY+r&_6%vRs3dJt@&Gi1Jqu7>>$HLDU=qggq&{AOH;N!vwb?0f{ZlD^BpaoGU-A3Cj!~*?EVVa6l_3V7YN3TN=eGlSXLsAq<q>Gk+aL<cU^uh)4r}CPs$9?0M8d`l(w9gwD<p|DvDB9lKvRMPA(z}MnEA?*6L7>thd1G72=b1e$Z1VE6)8-zqU{01+v_a4&{(rxr-WYv0F>@JdFA&d?c5NwxlYC*yjOD^RS95^$CsVcGry6Bb<)AGotg!)I5H=)UD&k4)ZC~K#$t6e`oQLQfDb0ULb#mQ_wb;=7-S-#C8G>5ImxrCqVI~bD-V!W)LJd#`P{(mKo6Cz5y@OtoUFclkkPa#202L5qJt=C@HS2Odxi`3wvHpfT~K!-BpED8awy29W*4B}A$*SuH82QS+-O_;oGtxAES_kR0P+Ov!4oc0ckkCoX~?WKV>3^7G!vz~a%f<Ehl@!}T%2ZU=e3rcl2m}3YJSD-A|{l>Mswpl=XZKL>SyCtdZ*XOh9^#(AhVIPW&z^wHT0_#f9C=Kvl*(#FYx&Q-89m*MrY}TC}BmTPDWyn0I&W3%}Vl%n|L5RB@~3tb`1e=nH%a}=qxSp-_JC&T^Md`-%BaX?k_7*-GWD-K@63$0x`1Orb9`!$aQzx1Lk4~3sBLm{}1vhnI?fDC;GyVO&}CAbu34qGYsFgZG($G&3R!AQ;%F8h7e$cVBX@o*+3t~<UX)8jL<hVU$qWjzJ`##t)xl@#kgU(9OXC`+@Kx*7^K_H8sXx^gg_9N5-=l^5zbWH$B)u3wfR0-!Ibk^$~@aMHSzKTZg_imE8};Zs^Mqho6u1F$>w05HFACs)HU>=N|_ADM<5CYKp?Zj=7V6zL^DcFg4Vj;i%+o519RsB9qCNL#kCew-{sltLZ&FRN!g)b#{S#sUe8PL8*Nl>78cZ1S~m+&n@QxR7?eXsPH_9pe{wr8^GWdijkcW|Z5t9w7<WdLScJ;3T{297XcF*aqZV?piTiSjGIKg>4Yj6XibWBoT|%1m7_w^yKhvr^^NehDsmUR?!NX7PArjAi;)@nZxFTJ0P@5Y8Zpo+E{SPYQE(Q%u!Wb{OF^Oah?!_mI+*hCSmR%SJg27ksr%D>ZwpEXcd#^GVVe_>L_IitBx>O7*o6z-v*4irrD#4vp@kGVx*=9z0HU=GQM7;lJ^-$&gXAHFAd>P;bN`w1>{G!>KH1n70eBsP&k5Mqz<(i3M9|@WI&==8I<e@cZ7!~)@VMdtl!wi-B9hU@1(HDWv7lDeLBBdpg8>)*`LDDg`;)g0&3ZG{*CgQMQB8;fCFeoLc+#@4AW>AM|X0CxJp`}-fXU2-Gzi))>f1pufo{ATrkA@B-xZ!*vg`}C7Aw-c2wSjKNZgEFEHFf9^)qNmhZhv#^X<;mGb-&P#=@fObbpY(lAgtUTu?1J1I~A(FGtUwL`GGxj_7r|)k{&GcC}OX4xa*G={vgG$6Dv{%-8W|l>HS2aac6;esgCibW60D<NlH-u047B9<Kha5(3DgxWGY%~fiSM?Wl@i_@rf4~x#ahwk@hmbxq}+K{AOp$rz$0j2Qv8gX{b^41~*InjDwq<mw`I!9++x3^3u}Oz9k}4u9?Ao<NKy)V91$G0O@>xi_h1~zMrD9@ADl`<<{&)bf<}62o%_9S~h72MKnj!q<zedJSb02bhdgIu1>PWgj>CnkB}!UFkt;N@ulDx<4`iG+eJD9X=+VgodkmRbQ#~r)dFvyEY5w(5w6JKX8AKnyoK&suOJt7f!P)u7n;FcPLYR*z@>B6p;x;KVTOO*D^8B1MlqY9kyJR}V-MGkJp~)2&xC-vyn}6x2Tj=*ay+C37LPp<bboZDgamEL-+EbBcN%u`(va)dX?=lf`|WV6yqzZjZ6~&D(Fa3t6yAfdR?q~YevoD7E(3l!r-aK4H${i-N78FCey5R=X*~mc#Z420=tm2Sy&!T)?vYJvsc2#AaHT9hDs93GlgOFxk_LHM%O=<79*;s%s9Ba<z+5;WzJ~j=E_6?!pbQXEJX&Z05mx}NZN<L5^0I$|HgaV$kri(nC)x^c_a>whgR>3&)9cY#Yy(p^iJp=f+xiM9DI-u{JglI2q#G)*e^+vrqRrPfA}TJI83$$IiWDnqOtjV3)c8T}Z5xn_Zfr^dexI|WpPXJZm)ObqF43aI2J+4)C8TPGKU4xA73jLjtlB#FP#6K?&UQ~^sywycH4odx&!1dK?sg|@GdCKP=hjmV_QrqIwdMcL21Qz0IQm=(-C;5V`Zh*=697oa9|tU~r8VE!aGWmE&!N&eOI*nw8_yBS28Z?vTzpkVDR~Y{Q!u!xF|rR5A-(AaR_M8)Cu)P;urTwbN)KTg2o?RG?OAc0ElVdT$+U}6-~QzWRpKKkpQYV@%L)XQLInHrl6*owaj9Oo6gJl1r%rKQzkfC&mq(O%peKw<hF}njlxK4YdeW2ANdFjPC?zSD7Z)My{Ts&OOj%@g@E(Z@Ul0mV7(&GNYI~R^mmrUWDL)nb>PJ>1{jf)LJJ`f2Sf+Wie29hif;cBzlmj3V7ZU)DgPPIx0v+5q;Nr$xT=DztIM+0&gZ)m}1-rjm#(fRCkhT&ELC^FM<01>2mo<Cs5VdRt#o){sid#&=d%3_>N=|%=_)%)cJ*Ej`Z&w7&1UP^XmAZ~_*!7ptgRqqV+Uc|Z$^s<AeE7t-6r$MD2RUX|gryr9voq_#=iNTc;%!&cyScDHfjonOJ4I=+3<ZG3^OQ;+kbG%2qlyC-Zb@j`{u>x8$skZ7lxB(%faePtr0Fm@ynjS-o4pYI)QAZW8X@3FD*yatHnc*FwL}tUeetij_c>uM2xze6eC?vuc;H>+w45SzHc6zYJP?t>WQxd6!CE6b{c*whHgEA~ZF7j%{%lZitl}0`_OY9@sn!SzaE`@WgHw!!{*Ivea4Qmat)9+$JnB%CoQjy)`fT4m9zbt2?c@y%f#&k)NDO^f-#9*-ho&5~oL-SYE#PYqs$P9R#LxFQ6jpCg>OEAu5*P5`MP?>1GdKqCRDCJuT$$VjHrxH<eiGUV$sz~rMa-Mz5wLgrV>EOOF+YynIcc^8Dc}Tr4$m+#>nnQsZP&h2#zgNuO|Ir|;N6rA7f{O?>q0I_kUFZ4D+H^okeDN*!;wL?cvKN#F6RCjWyJf_PdiVV?346PO`-xO%Y_w!GNO>le1{69S@}bIB0}&-hl%DTxW0yiAH<mF!7%Y4CRBvE!t4lZR^a)Heky0`uFEEhClxWiw7&GKv;+inlPi%|G4Zh>Pt4R@;C(6i^}qdcfVPCA?d3NvUz#;F%*F0Oh&{si^-obm25zo0f&p?#-s8aq;0^U&bn=;1aDS8`9_?z6#GH!kC5v3C&;fZrj0bsO@J`!QB;tSi#J@#xeVnvNwF~2a#KZ7p>!@ARVZ@^U$O{X1+W1<|$k&qV|95tAF6*y1HgJA3oja0Klhv1*{2NUFvZ@&$<D%mse)Y5<Qln;J9<Cb{Ql2KLLMKJMYCz&3o^I^itXBjyZoRGl!fW^)8yiLuhDe@<jH(64+NF$Um%nZg5_SQv9mwN)<`5#L(49-&jES%uwE_6xi0&)Ri{_lWPgFQFp9Ot#_cQ~9k=Ob1Fs8w981gbFw&fD!0J~Sl3!>uhFLu8A;16?SYeS(40O;&Y{sjHHM{Yu!$<PE8^8BMH9~Vz{Zh@AfS=T@qFR)e3O{i@;0R9~XufW3{#%MAn7Y#g<c5EX&++(jc1MVr|gkmrfDZ`jF8(?xN=}SeSXOWs&*nDd^m7sQE+~y>w9ZFfZ<4fy7ALK&^LlfO09<`Va!b*y%*>i?Ai+naogTM!=8l`2<-1VYzIx9yL8?mb}HSd60FtHzK4*q*gE>)jT#zhWtBgEb_$H=`kHUk`DPHv1z2(GR2ANc~hxQ~zDl*|O>l8+ExrVqh={mH`3%BUxsfMH>*O<L}(X7Dafdb<o;Xlf}C7ETG$8eSU!Qa0nmn<0)zgd^Y)N64bY;v%K~;+s&{W$AAt^yH7&D8do+52L^%)S=QuNV2sMKy;JLq63yg7YDNe*L6+E*?{K~EoaA&@nHK;p23eA0>ws=Knqb2Z;3J^F!2@64$%1!lH3C*=ug#qCcXl|DZNeIwWD=wVMH?`{X1F-T;>A%l{K4q&NXD~)rGUC{DQb0BKqDTsEji#5@O^3dOEMeR%5d7JHR|Kb^y|ckM7Oa-_$;|78K(!-QOX8=z;|#4Wc6CZA=IXn<?c(BW&9uht~>{MV%xM9P>O3%mc8lc%J7M7DgV7HvfG-mSrE*4)h13Jh{#KTWxYR<6hHFn86<D*wB5J<{tyJuZreJ{XFe-*Lx7<Ibp@7X|clb&u*3&eq?5Kv+zcBx*R&}+}3e_?qcBO)XXa0t7z%aFOD(V$6kDs3H4wo#r78%XmO>GVXOk8IJ%$(N!FOMoQc$a*wGU3c9_>vL>;bpv*8-Xh9hGXzg}z@PB?T`mboeGl-o%E7-xkp%GwNUOc@{%gG}2JH^Cj0pw^SFaT;*vDOBTV(}{P%;Y@xI7QiX@=?iwJE1e-}{_uO(_dwU_L$78{A)ajOuD<idvP`=lGUFkxnMmvzYcj6;&HT&XzAF9Ri)Sgnl(fjO`e!5pV|l<n>&s|RypA4NlWlPFaUyAWd8&k>1NNDX>R`ON266pMqJvgQ-|orK8Jo#s##Zvx=r6R1A>=WUI4t-RYu&>Cut$)nHP(V;<%kSMM?dRA`t_3UnoRyBeL)k|<|W4bU_FxMewLFMR%a}_i}NQ%=x$R$6q>;l!55%lc7NmQar!4n<~^%FZ!0YF|L6Nu_yP<-eUkdFSE!~23JFINYEz7=G;R||xOFa7C3~S@=pk|_Z?Pd+zj&(V<5(e_6GC96$Dgbd8&t9X)lHuKNG3ThA}bj{rA}4$i`+36^DtBHC?#?X&!@^o1*Y|FJiWG>U#9S+vK{VpMIY*>NsBEkg0Z>WSYMPf<uqE?^$Ixt?NUq2xs(hN|FDPA5@noAxo}XXm|oh1PG@&bLJAuc)24y(Pvv8ABLg43T<Nem`#`+lh|=%jB9UDt!o`!!J~F3NRqNv1Ga|+u?OnqiNCq@StPegYedK4LtJ^*D7a8#*qjhGYn(Zvx0v9$;48YBMMHr%qg{HF*>lJ74xbDb<d7;1>I}qdPeHw2f*=LMkX-XsM9oTb`egXtzMCSoX$rO<k!C|Nqp3j30Hkveut%1x;SOCUU&=?EY1Y9oPf-FguO`}DfodE3W!M#xU%eY-xm<cTHQG|1fgu*kTz_Cki7=wmYGmbfP^b59&Slzt9-_$>(6a^=3&^66+CgF4J5BQ5VRF)(rRS*O;n#ld>8d_o$1WfQ&I#4kUx0I#zu%_`+2(4zL5%*h2AoPL1qf6<4t|0ufBAOxtJP?=?#*hvC%%VFN0R%Ua3I?PJEc;b61F|k1&?RAZ(RlrUcZ+$5L)^+-HCCjulG+LSUxDy4z2$H@iIGlUs<`j?80H*Okvzcq(uiYET0&FNKeqOOR@5qiZApAEkU}eowSEAcOeY8e=2em#HC{?j2NK|G^^zALpH-Mf6U%atSJV)(NT_YgUZYr*AyY8YZ3Xx18-LGL+9eX`(fZ(b=%1Ezn<P4bI+cS&HOz|UGT0Q#4A%ksDVLL^CZG;QIZ8$X<7S7qaq){3-)FDlV-9K3_mRKHj@Qx#&9U`a!mzn5v~Jrz+A^3IoZ@#5-4+;5wayN#ZH`}BgGhR}iooY7yZ}E+kOImMIK&K5pB`(e5RZ9vaG_J;x_8`fE{<7BUR4LZS@tN`1QyExtSOSYcZUanN||_QPFzS9P@>vhb#?B@-%nbYzx`G;ZAS@gEQ)`_7pjIrIEoppplURE4GYMsgP+{X-KUOkTkNx4IT%^c3`-%zIb3r?s+IU5S<DbfhE^A|H!Fp>3cd&iMFk>jfTerxf^p1=;fEQUU)AQrTLg(V#kZ4($kN73RxRhLjr+-Zs;WtW^J7zxL5ShVTXArf_XB`_u(*2npd^TIVTDYRFftKSG=)7R<c|IqrV52GAE364i)LlgZ?t@p88;;Y=KhoabdLhK4@ZS~iy@E&N5jen1C_s%sD9+APS*(Y@RO<zV$B*V2{qXFTD21)LNtJd@o|dymPi!wuK@bQgdiu9hiGug3BNSTiQb1fLE&t!6N5fbi9}}J1j>2cO%O*zww7$DOa?S38IdBQ%v?n>^S3&e7x)%hCm0tp!uOpl8U9NV9Q*Ito|Os>y~nzlnl3?pPT98fA<>W=3>ln-l=97~u&yV9EUo}}ai%RdNXeMp%#?V9iD$&0TXBq-ba{j<h3Q<oz%m^y<uZ44=o28^qhE^Uofx;{BOd!O0y>OEINVAh5Y3~9-7JVH?92j?9-sB@UCT%<_kukdA&{Tb`ryhYk<b<(kULnaF`p{qA#i1uMk15h+=lQqyR$}vw;HjeVomCS^p$o7f*}q$Yr%qSgO(TC5f{i46e?xqANe1!$O-;t`z29*_LlNP%Z!}bNg?jK)7pJKPLL!;!ivF)wq@B&FOi^#+foUW{aL(3j+O}lRRjP~BMum~69Mt#qtdEyqc)FwIQne-A_VjXOCyTvbVzF>uqka`H>dK2fa9!PlzEbD=Roj4L&>c$<y0%hQ{N3K#0_`67CgTuTr}bjV&{q)hsocS;Yv6yBP9=m^qU0r&Pegy6g!x3=)SHgo3fZVpnv%=HdY4+g@QUIN(XhoG#<@4j$x+(Xpr!FYUPm<e+o<esFZvxwdF=N(2&vfQvrr1#iDXbK$s|SSlk&8h$HF4A~BX)%`O4)#-OhPXF(f`C-&%}dljn?by?SpRbXMXa|{BXR5H&!11`Lt*~RC$TIq+m;X}*qbEe!3PDH^jhfJX|1bW-mB~))oEKuQ8vYp}#p`@Ve5zm6AegV~%1H<5RBNLHs1k1vZ3N(+$BGN<2)z79Pef%+sN4v3zoB28yQD{}L>AgBOaa#zvwY>D*L>5|#wM5fL)l^LUQv&ZxGD$@3-7pgYL6sn_*T}EG{wHlY$GwiJ@h6D5Zgms(aS_Dhxv@cE^g%UZY7FfIBpXWrw3pHAMctqx8}91rKSt(Y4PkS!z}W4)4D$Xw>U3squ%mFZ1@4&?A&$0*4VeR1#R)iFM=FDS(EWpc2!R`Vwh8-1gHDVo=`0fu9`uQY<<OE1!1t{%l&UiW8xz_-7K(ZYDVpoJ{f%}RtpjfQ<?tc0`AYszh?MC$2vh^K3kEqk4CKF7XcP5Ssa8$m-?@1KxQ+0pqzf<YmruFZ@2m50U=gEy%z3`y`vC}j3qFa%qL1ukK`E)_*JG0SSThW=@s#BFZ6KB~uG)if8Y$g7&|M)bUxP!;R_QHCc}-&ev~5l%DO+-J(IuFtB{ly37XBK^yTAU~-90&8zuV@KMI@O0RIG>j-kyCL(8|0~%>H)^L>XGJy)gh(G3`YI<@f($nhQ~Bk?P$D{&ECV;Ew`d*DKB)9qKE`Ukh6=iK-}qfc=qfD``rxLr^3=;oSz;v>=?$Gjb^&+=FZ*{Wp%lWnJTV2+sN4U4;Ar@k6Jba>WVi9M3k+nnD^g7VhE1{RI-k1CgENXN=q5Tx_IW{AoHFe+Mlgw4}_+RA$`;hDuB*+eev>x1D@(m^}uLINsCXa|ce-fDkNM<`ytquwJHpP=7OisK3uy<Zyd|tjm(lx7_JtEsujFl-C8Za7sWD{O#~T%?bA1g`q;kQa*n_!@XdcE$0x*<adsA*CBut37cr@sp8Q^6ISH<w2?8E5QNcq<-~#lHcgPgR3O!v=hudCBABQCEr-aBgF%Vx)Jz8q(29u(uaqbaRl~L@pJnx6>{P`}LW+a0GHG6Ghs1RFx4c0chB>VgtVGPv0%rw94eM&gO43(EsVubc;~<#~<-Ih3f9JWoCzD#ypO0^3Qt}jQ+>*(hH0JXAHO8%DhoBqBPT_or-tMHppZ9CK;Bw3-p4J3{*!81)D>F*{;(I(_Vd4rBNvE@tczLt=ObOjXqV2p$Vvy>l%tQvgxq(JEb_OI-$RT_NScT3z-|XYIm(Xx+3CH@yLkU;OTx|jHTpv2~HGtb~B3+Og@z^Y@RhmK)E#zA=s)Euq*p0nk{!2*a|D!3N@D_7Xuz?Tn^9qL}QK}MLK21kiFJn!zWKuOG07`?W4uNbWc!lTaT=qJTFZ^@nZfX`hdEI*+;pcGDd_QrzxIjFCD#@v~Ye~7UXW{ise5II{a`#r$4}X=M@VvSm{F*19J6Usu1^Z2%D}mjUh$m_(nNOWn&#JZWvDbNGopUug*2i_SJRdsT4-&D{?RvGS!O?dup&WAd(N^^e*91Xbu3^dk^|xs>{TA!^-eLMC#Mfq+ucQ7U{q-xN*(Vw>qDLbnAS1DwTL*#INlo79sY}PCgZWaw{mNhD)r2tIaRD2Q9qB_-fnrrFQ#>lj_24?~H#k2bk2LbtoE?gOQ>Y`)`9kcM#8t^i+i)Lfdk{L{F7sjhqwc-LSn<M%WXGyPPHkLFs<ON7{bQHjQe64}tR<hmXYMiVK1QeZX!!IsFw%<-U7z|$&pSKL(7k&)i=DlM`fVwEBXj)ka1_d`qSCh>?JOXF>BfgKs*U3p@9uPv;T{YeqRR;4_2nJ6C?6mh1|h;Hbohvnc-3buI(n$zEiS#ks%l6O{@NECpV$yne&Met;5D;B{HtJQ`V{eA*)<nAjh&*;?{Y&$v_DEN@?(j^zy!DfN~*4He%A`W3SQXwGkpXwDxWtvg|>fdjfTdydW6@-hqyT|QL?df>X5|Pnl@9Q_ZSb*<&Z!9jYG5}IrD-XHGl%XwFk4&H65Y10{~m&Rgd?{=M#q43irwf@-2bs{Nr`!%*EEn`_-T(%LoSPbRCB+|1=sghTXS5X6f4gf#7Gbx0QzZpkaQ@N&|^bTyQ^4;gHUC`l*bH4haKGjWCT{99&Jr9RVa`_WM!4bzBj0-dQ<5zN4p8xnesEJroxFRO_*?3*Tj18i47OHwfx+qQOh}9hSS>=n{6)?|z(h01XH~eeJ@?qe`F@WNK`=;DTKtzc8yiop<N6=X^lK(4ffrzxDnbAA=WOi;p!Wa^Brnx}&N@T6asj+${u6(ga&^Ephbpw0NFL1zGp&6dMW#<k4lqoTd$IYQ94DpkuPf19j^b_ozkulo{HrZ2e(0b-Xv-ZH-fpt=H{$U7D(6>xBK%a@xKWZjmNxWn%Hp?WZ7ky+v1kfAX-4i`}Q)C}NS=H~2JIs{upp;l8HbY<p;3K+J1a%hFk+Mr+{t36j(_R@?PYfpr6Pd_*TFeoPsh;DCE_?H+SZyVYs?QaMJYy@B_i{xv7VVXr#*CruGa*&nx>PZ@OdcBrG>VWO6YUW(i8_t?UZ!<cB__^|}GCGGlb`IK?^e<N6b3tt7_Em@&O%^zp%N8m33kOzg(#8`Q?qs?Kpz(E=naf(g>W*;QE%K|o42AW<d%V2(2%AUq3jm(YbnRaHjC~$cQGu9$nJ8{^migK%MkWm^Uk?&>(>`O@s%mI;`fGt{ucXVnwij_&eecbt+XBpL8)50Z7R9y8qxM?F~@f>Y+zJ}5f5oVV&Ex>M%cUkc_SZ`@ivc2}-{z(`-#sZIOTs36h(7}~JaaZIM?SpZpxd<E+q3X2mIA@d;WWW(Tg<HZ>G`AcB3rWfEPm!|dU$lTsN#dx(4;Lv?%P|qf<0_8#-i^X#{6pJ5JXFk)L@7SlM$(cLSN3e)^cp=theGI(;6PisVN^!t6NC&f-{#;hA{=`|Jd#8+K1p^+O7pf?Igz2VVR||r@rG7i^RPjPODz;TktV~559B2+E3IZlMK8!A-$>8>d@_~EGn63>c?CIoq>oh+&?*7=lAVM}m5YV<dL^U>luVujk_3yZ58u$TAXYrB_TL)$F81<9rwP^HK2Y~Y<+3Rim6S~Pdv{q}uBq7cDaRtx0)%k1jP=RWcdW@+{?$N9BIP3#j)zS>q2sS6rQ|}deXpQNNXOf!_}p57XT*;LW`>>A5+4>(@?>~juMsR@)7zsb!bVqqYtWwI-#p-!{Q$$5lQTCOE+0XD$(s*N58ssO^uiIRhmb6*<M2SpA%FZjNWO*zJ2W{Ri1LS`zJt(N94f58?r!Q{@6^eXEDVFKgz4n%tiYbue?37r_5{=jaV>EF|2V>4cZovyY=dN;m~;qfn>y>`G;GB3-sqwxXjx1NWC+MUf^L)O4-kp=>w3*tcPX=hT=K(`o}fvG>%*fGP-+qh32o9o)Te7=c#WaYeMCSy8Bf<#tU4TuF(^T7ze~8E;Y$-YDbr020hR}jT*T0amA6f82D_WO?un37l9ENSu6c(z@ePteZOZ!9E*T2oM8#s%aY-EM>6WGSU*LEU%n>&^zy$Ai|C;usPfSVRCrzSx6RzbEr6BKzF(P;9Rs%)cw5IIQAT4%a9$lF?^KZKDXGxR&EEi-Uq*rS+%(s=b`wFX5a2YW#<$i<8M#{5FkRx&=M&1DPZZ$O{cFNQbLOnnH@TVT1<vBM!qF{di8bGt|CNypV>^CH{h6HP0oj$!a#p*_Q6st9L_qNg0J*dHs|Bji4FuoI*m(36k(N;!<eNk_6+95~X(Lxg@z8z_~9pNS{;X8^=R?LvcxQp<)&1U?2ke?gYL8??iJ29m?h0os!13`>$AN+$@H39t(Q%4w^2oj|so?7+o5~~J!oNwOjdlh`VSO7<mm{$xJFjD0FXrr|<#Fg?9vtfZg#mFFmHR{(HBjA@+|6`<8@~A>jq!nzVqoT>xqw|6<AEs7d0r{|V8JrUb1hp-go;3xA6<m!8WGyxj2P{c;XsED@e~p~wzYGupfkE+b@b$;ygk~*L@Dk8VdA4-jEMwTC5e2bBgaL^D83V^qk?e0020cY%VCh~C@^-(-EMU5!%GO0nQRe|YW6lSrBb4NpY7HB`gt8jW+2kh?8+oAw{6?{&>eUoRm$o}bHszR<bnxCco9?rU8o*IbJ2GT~c5P1X2+`RmCc6MS;NXM+x0=$()1bcyeDKN_;#NPm5n_05X`?ZEM&aYq38S%9?@hN>&Ywg0NKrG7Z=jQR+UUq5VJx6_BfpIo{J}G5rm6<?i||qwXAi<>&H`bn^6R5A*}l!}-lkBPBq0!M><x$yU;Vn3#05rH*3?YY!|)K>mC)rhRG5BA^oE7u|KEykfIvio*oXrjEpqoc7`C^<hWoDJ6SAZIxdyaFH{IEoR?Z@qPFh|v+Q>O-n}YUSLA|8w<*+7~c={>qG*fh;Qv#4eL=A0|lH&LoID<|dfi5#rBfX`&b3bd%?~X4CK1(@QQvO#o|Ea}AZ~ki7dT%*j`Uw5UM`DEq63FnEk+NBobV-&AiM!%9axof*E<hMhN06a9SfA4_SWnbOj>kKs90m{uA)C8206)c*GDvPz4haIW4(il==FaybAFz);b%kB++<}f-<xVg`bS)DCRW78n(n*-a)r41Hs9Y(CdCf9OoRY^a*4rPR;tMk#rz2oW5=cl6DL-8$c%pzn&-VgaUZQ24^}8D+loRspWCBow<J*w+0o@4(`9otfp>2>2jo%0y8n(2Y|A!nc$|?sUjB&-&a*3I+YUsv4z;^$L;9{}kVO$q1wgKvhoESkMi#BZl%mR>z2{sta!UKXa2rT~j_n+xj`ML?TPUCHK90AWUIH55LO;t0VYF#C}d(+O8-jX&2>%LJ40fY!1ivfZGWdX_)(a@kUT_wZFHwYg~O}!%#ZC>6G)SP^vS5op(>Z~vNtmb>6p*ymM%_foZWD$pcEQ#LYXdQlBL|1d$90c`fqc#|wZOBrj7<v#mWblBn*s0RLf9Mjzg(i*;27NF(WY|ED!yrC@m=HVmvM{}4fQV=4^T4o(55yukpT}}I98O~nxN3+5%?4=xq|@PJp$W55WsVJwj0px<Mh5iZHz3_W8Zu~GW$pYvkogL#mwRLp^juO)X>9F17>VoV_t>||9ZnzfXe9-0^e2kh*KU<24^XrR1984-vwqGl^kP*v&P|B;Z0bahHEWLyf`@>WY7AJc#dl;Z`8?Ela6Ff+`R&6sZD#z+ak9UGNfH!Lr|mZHT(~X|n82Yx$9Ht>N17mzwh&DL{EC06gsT`S$Uo6n#-s-bjF)hMg3+0ngb_e95($cjEMTkzg@@(X*!JKffer-lV={DjNOv(<zO$BkD1O_1Hf*b^yI_N{<x)~sV0OcSgNKiY&4%x=Yk{OJ0&UWOrpdC2^?*9u_T%ZWzY-KbQJrXOMRcW&?0+OnM@%MIRCp*hBSG=n-Gh-u-2jHJ2nQp!ymV}FCu+C+Hd-_D`sP=VMN~uMp(0*(k{Uc8B`YZY;vte*>M%n<oI}!W2TF_UkO)Z_3l0e?48VZ}7yz&UK#&F+3=ks2oJ*nPL3JsmH2F5a$Y(HbxpYq`6m}m_(*00U8r7I!ZNf2;v0?cKC1d&hjgM?LITY#gc-mLcY`%j6Mf+L|6%ahy0sGL+j9AVG^PddopR@Vjs0@t^X<>nrSq^434+)CrQ2b^$OoHN7Tcrd)M3h%*zk%MbQL7Pc-jc^Ap5*oemuE@V81K$lNfg7cj3nuFyuDQ>vqrQtl`2}cbItACusMIn*js3Hr;SuyBnwoU+;`L)iK^D-M1v8aa8|I2u3bvkv(=l<UxQ_{jV~FWa(@Q%cVxWg?zNsSVf1F_&8@xNzef5Fjma$0fRQ5(^NP+r$;)d0KN5M?N5cy0y_SzM<0ero<iKkav4fzSlsrCWZn-qG?I;`M#=5GbTCd7>7#xlQrF_sr;pnmA{v<SS5YCFFUCPI+NSIuqRGi%4m=|c7@>1F8s6r`wUpJ3739{(%!#XoLDU?~cObIX0MduGrO~-?Uht6)Kg(pMMn~-(45ppkNQu<E+?CyM>GXEHK?k;k7oR;Z0zQ>O}kF3e})<Ngk*^Dk>_j67<+3QJu-MzD2d$Hq#ZrAlb7Aa&x1PTa5Ah*+<A}{Q0`o@jTjvef6{uEL=`h&hLn;Wt=rL3^VlJy$F9#QFPMCQ5moXT`CO+v64h(zrSDHpc14HumY6YYR2{kBfXrf|)<rlzD?U89O&J3)_0mA*TjzIfpuOWRKxPoxX7@xo|4NfP(v&gRmj_SH`-M>G$z3TR(9U3h&EVp8uhOXj2{mPq!aidSCg_dD8zvaQu)BBJRn)PEMT{_v*N8+dR*03ApGOMybVv24(7lZ`E8P{DIZ2QC*hX)l@Rx4SfG(9XK{Oen0>K81K_`}b(Pu@Fr&53TTRH&|RAKb(Bcs7LS&#2IDh8aCK@=;pI8nYF4%sxe7PmZ*gWAqb$E{DzJ*Xgg9hOR~adi6-*$=z5-Ge>IZnTc?2aXqtrYajeAT$DYa;pIV}$L~zZMVR$9N<*l}34*HC`{Fc3CJZHSeTw@knbg(0L^Old{v78s`gKO8Ea_|GY$eP=W2+G*6*__?|++^jJ-o6jI<zlfkgzCB-Sw1WB$xHMnDNU(R<byM^*R5TV@<Dd4l?o*SJHIq+W=Qu05qtm}<${0#lmZ|~yU49uJm<1I2^lAv3OZ*mvc^cU#0oQLIgxZ{=lu|Ij`N(P-kTN29h*-!U2m^^kvV2&_9DZ`ni;pV-l*qfN6E4>V&fZ0k?tSizSFRoH=8{x7mMtD{UX5SsE)b14wI6o6nObPn*eh#02mx7lSyO}c{ohNFpm$^0ZJ4K&ji#+H6B(0Aq0s9#u!o{Fak0H03ZOZp;9@Eqt@v$)0E7lc%i4*Gk0LP4z-F0{LBFX)EVkx3McTpMwZxOzu`(B_YHp*$R`KHQ54>V)U)iiaLGGfFc*7;NItL+ARkh=7PjY5uzyZ0Bbah9swc1mW4)i})vtD$JwD#{C&iEzf=yfl1?eU>N?f=mN#L|2NJOuxCIizD*lQuc4;sg^g4(imOBvOI3=9IhW|X*T38Hasvtz|M+GTw|Ew%xfC-M*pBV04>T9Pm&#ip5oPVdl0a7Jq-^i|EYaYj+rbF?5hLn>txQ2x;3qK0!YX!UPVgLV4FQHp*)cvhd^ZIliXdxl4lS#YwF#_Z3y|9QA)Cm2$Ixbh4*LCV%X_Y~q*WT7bWZ{R>dE8OjM|CF~nDT!h>?OKNesE)(9+IPVxyd8bh{>fu$QC^-I5lsb%<j1&@mo;FlFz}5aQlx_zs4ueaIpG6&H{I%UV1^h_=_zG6t*_2JLslZXpnz!Ja1I(?Y;8w#6h!KlEUqwsY`}c5mud8IW0Tk;U(2KR+(kYRSG7uuSKF^IY%%-oj1t(aK+!t~9hmreldD({N>Sdv6SX_X%IZaSFn@|=nhNsXR1{XR6?KK~f_yzl2OI_kNh1f)e0lu@?+(F1((?B2u7uAIj#KJAo6b@zzELrCjvwt*&DTSat5OZ5_er#VAwjLM&TSV@H-?&@^17iU@BPc<7&ZXTa7dvQr!^Jc;)_%95H^8IZMl<2R4_G;3Dud>zm+LiAv9%eQyKD+@cm4><q%c-SUn4MZNIoJ1U{}XJr(3%d0kUYa>{3#woL!>4Eb@UXV^Qn!+m+ZNu@u(7xW7^a$SvBIvFIaXb?@>5)9fogSPso!(X(OxM01HWa}CbngO_aLTrc>(6rV7;F)9Hz;2-h?MH2hm#D$2z}0hQX2gybt_dD1_Hds%rm6qco?n12DP?q!)Z{SO)p{x6*((S&JsTRFp6v=L(e;vmL2}pu@&z*d1J^+AqVb@${jLOv{V5tCtB356(a-dmU{4ujz<)<$ilVMyzARL|Ixg39ORF|VazYWGPP=|Z-yw;_j0FwAs14g=-CYhuPv6djCDjqzSzXVgn`9zT&8^Yj1@<KJO?Y^^z`&VH1U|pOMp`$fnjGgDbW*)h67Qo7EKjSAL~w{m=zBe%3rZ2LGt(8xU|g5|{JsoK*g5h|MB(X^PFkVgt)>u-0&pmz3MaQA4B*)11?9(`Ow8Yh1_uwc(%FP-;V0HHgJJffp?h<n#VGCLf&JB&l1U0N>@R_Sh!0rW7;~hQSaBc%l=U|kPoG%|`?t~uF*1;Wny}E}#v2Am9+II_U90nhAn?QA?1`nq2^32J*`_q0E=%y=|B3CErP^RgzjUol_Z<rf>71P<mcZ0TN6V<h4Yb~?_yWN;H9|2?0z>mfYVZQOm3BNq(;cJQ-q+Z(L0mZ48*>_|dk7gCpLA@4kAi=6u4dlbfd6>fw}Bw)`l&LK-zWjjf)3$L5_TjDLf6>dvMm|7WbRN|U<hLV+40kO8*y}Js<#g?{?5ti{z27RGpFyF3iN5mI|?($LOuP(9#@Y%in=TiNA-AoKsHfeQoU>{4I1JB3AjBm{S7_faOs<Wwhydxovb@^i!0oe4Q-MxyWsf_h8pN8H~ZRx`L=VQ>z;uYGph^0<hJkka;B3eHQx?3U-EP9h6<-%Yt&RTPlanf#}VjvejGTztMoKWj_p*h+$OBCG>ou(ji;~=`-J^FvvZ_}>qhT>+qx$d>%G-MWP-kN!0yEXKxB^iwIfqr%vN9JQ<*f7_c$vH5=@{<U~^ET4Xh6R<iM;82fs6Q?G?R-c8Wl);2``{vWychc(3H)3wH-bZ8+<<YV3${Ln>U`p5spun$~lLO(nPf>FJ+|r4J{1<htjHIsjls2rq%-`?kt5m#S9=+YBG*hBr(Gyh)gwKsJ(^5K~qUTxOxq-L_MP{U~*zI<$d!@vx<}O_xP&+}6oYs@B1Nqjg5OA;!*wY@H(F?($TuKzBEnIW2(cWy2A*3oV=Bc#K9FyQG=33SZ1bZ#b5Em_oZW__?kjb=||URT?bLCb%LA?-Nr?@<mC;GPn~7frFfEB_uWuj5%%6Dp(!4@p*BHN*r75c`lEsGR5^u#?0kzSKAJ;!r%|;vGK=g=3vJ$itryrKa#)j{Yamouyc}wp-W(Zw`J+^Ir-Vf1>=&wUs7YFT|2>*rZU*D^aZDJ@m+LJeVJgd5_6|*?BQHw7is0x)Q^G6B-;}sc)dGz^~rYZR(GIBJoQ>xgJQgE3Vcox2v1uqjzghbHb4t%PvE@Js+VemBF&>bDhBS8v)ai;8wD&%c-dFW*p2i^e;X6d2-yv%`f34VQ_h4r>hwcJG+|TONd?#9%8x$quj@qfI@FWBH><h?b1Z%MGJVX#3flS2ZwiYW@FZ->upTK(@1%=-q2R8B^uPDPUiWiC5-1_R^xk0SWx;OL@tG)})CRXgzSrNxYs)R~%zed4ZJ7~4hJA_18pDaLLW2gT<<vT&69`2zmiP1n8f}7wU|Q+zDnlqa&xXojr)?1tM}Oc!1L4kMw45p9Qjg2^1mx}H=?An65lCbUS@r0R%Z7n1Ofx>vZY4`K6GHqZi1S0h5>lCo7+^r+TirQieK3GQv~3dKOt_;JB!}`Qjo=<6+>P_zL;*vkw#`>CWe<;Spba3p1epbz1HGoelgb)mE+k>9BL%i#*I@Ii=xt5tWCI)g9uI!JwHu}`9`}3Z3PfOplWgtK*IuN)X6XUKeqllP^Rw8l$u3-kH9z6<i;E-j#0gHe>8y`5&L{bA5VDvu&;+W+Tuz)$kVqsESSu3KVmC<B7-@a)FC(GYnmI!3UX%aRVhwnBnbr-)m?^da-_HR-P^QEdQiAGtPY1h!<Zm0I*<B$;?X+PAUkFe)PGpX0UrJaJ9>gGI%wth)o8w%zw&eRWbRN|uVtNb_Ed--1xjU?M6R{o@m31*B33J*cUua3#<bYd8qn-$~<dt@ddo8^jQ>jep8DlHTmdGs=;WosJMvqGT_VC^iUObPBdtSEc+_-`Wp)72>3td4R39Q((NCGge?Gx(Up#o#NwN``<ZsE^FGIrCJ{HO3T+F7<$WHr5#8$di-co!m7B<-4ht}8UJ9D~5Xv+^9;rZ~;olqk^%3nm=GVuRx&7>Oi)UEFreIBs5;Gc|XIznw9Rai$yf5Pu|=hGl>yEUX=!$%Sfv{~tTygymuEtlPf-4fMHm8QFjwz>sp{`YIFE6umw396be$sGK?IR(45B(VPeqoTPS2KPsDzNt#p!b7v80-E@WDqxPC^kNqK1{O0s$!B-IYmnBboH&4DBSS;o&Me!;NmuCm5RlE$x+NfI#ZodH0r>)hG)BIoP*Se)LF;eQ`+y(aSxOhrW$EmmZYw#P=ev_?TLL9-&1XOK7Sy+tY<TWPo8C5_>!C4xP8ML-vxil%f7>k}v10}>pgK7<GN1drUI5O;rgDE=uU33sHRNg8>7!^pCWQ5I73!p09aBK?-7=D-?{NA;poa4|r^ahN=r95eiQ;L3ZQ)F2kn26tuJ!NC@NZo86sDN@zPKqRhoRG-$ri>nbLwHN3rxpeyKHB~1L(D3hY91Rji2S<-5u&zL2I=djcd$*Xg<Jgo<q%r%QQMRniis{OenN0&6e?+KqWR#&h=5)U_!<Vp8qs`KHi~4ga3a49D#X$I!;AhS4iq^>{t!Z@*bO%vs1(N-1}>AlZ!o*Ht>YS&+AfuwNmKz)W1@0RXxJv#dOMVQJ=%eTc%?USt+Vui%X|it6-8_kVdl5H9+kyT|J73r`Vl<74*~T<4)Kj6fGSrOV878QY|gGz``S}fteBi@>jW^PYyt#mLXKwpp95D~^dalWfzneMcf;)Gi;o(P3VMg)1=CIk{rzEnl9`_qvW^nHx(B|O0vAZ}XK}>G@YX|V3AAi|Q0ZBnRs(hNQs*_Am&*J`4IurX1V`EVHH4`*IY7EW4-mg;?I`&J4<1k@K!DRBX`j7@EIBH$qmf!ek<G_bI3{!<`}g)c%Gn`oe`km#>2ngdHY=gm*q%1*K74!aw?1}Q<KjoAjmuJ^J=7HK<#<jRR%rdhS!+cy(Por<@xCnyGDnuH&HkI;3PmcGo$XQUq4Shdc+kNTy2B%awD>$h{Y1CN{FAsQ!@06}Jm=dB{GTS2<9gKSG9Zd2Y@zHugP<VJzw83HtqB?%C6#=K&AEcX3NG5quw6^{VLzg9r{i|LT7>-<$r{qgQuCfNcFyZIwAC@Fp>?jP;ffLnKv-beS4dUD2Hd^@pm`4rXfGV;CBmvj2rb1W)8`xQmcMP&wQl+6TLu5D;y^e|3-ZY<`+wucSDipFxqMT<{@CAF68V*Li%yH|D<XJ#Gy752OH!u=J`S-42fzFrp?b6d_Z*pctY&+<Y;fhs5f;`IJo5d0(S$Bv9@hX;&N+nc8Mw=yy|ZEgBeMh4cM*<{nVNG~TYMdmuf`T<onHs~*b~e!o)Yh`O*B?RsiiAlwhE-|zm1>f8%VXEK4WfPj-C$RT$|=M%4nE-9e^0VfD2NO4KH4h;)uA;<goma7KZqP^~CyyVEcOJ6lavO9pZ+9!G0MRcF|S^4^M?B;F3_oIw9OyXM8Q_s7muyoHW;M2nzB-hF8w)KL!`_1Z|4^$y77w?&l!`Doim>8Xh^nn9`8h@Bk!nUz+VSMA?N=w?K$kQ^4?Nu=dUl-b*EU&5R;%Qt_DLP|`Vbl9FY{iUw}WIAJ9IJa~}#5`W8tYZ0VDG^atC++glNEzxL6+X?((hmm@@hIjK^rYluC-`hy5+-x#81P!-uI7oJ*QQ<*Xr|9iOfd*F?r81pdluB?LDZ=CrhBs<V$xUXtsiWJ0E!VO$1>J-P?SM83d$=K?=(@h*BkN#kD}YTOb5%0}BJxH7MO*dhNy*qYicW^cY9%9QziHoCp-e_I$|0t6n@lbugGQ{$$qV|5euZ4TW;PPH9Ssyx&FGQELe3spr*nwpOkBi%Twt3&za@Fk6X__nBRR7&Vm&fcYIy>`#?2tzO1XJ<!LO64AZJov@fZ%2=yQ+Xj2RdM$XYQah~X+YMb`4y2r4wU3KQMX_J{w^g7`H<`~xRUVLGW-5V#&M&!KQTls@b$3u78$rW29JYJ-keL1o`%fhS+{3d}m`3Q`=p#B@}Q4{~V_SZ>;+%h?(0+S)4%-mbeFpCt=YQssS?ioS%D|3XhK{~A%4Zmn9Au?(OrE2AmO!bR_uEEKS0^As_&aL5TU-D(s@f@+pX#%TazdH{}LVNEO@RQo@gK)c9g0G4n6MU|!JFVs0b{9}q&-<?Jm^Ui=Rs2*3Vow|~;J#a9QS+#I5UGY$?<{{Nm!N9+2yXx56?^Y5@Z>fBVoCy|4Ls2C9G;V7bGI_G+*@M(n97Jtfk)FljH_C3T<5v%GtfpSUzbQAY?<3CQc{8W}gh<|OKnip578k+2oT1;s8g!RM)6po2#85`hYPkWrO65kTg;(O5LITxU(71y*lC0=_u#cAiv`O{N4QV4DU&`@dJJvZhs=R#{4i#UiRxx0_O(QbvLZ{J53@F^_&|!|?Q}`kBLkZK9F<)&v5zJS!ML?@vA~hI4XPA1e`IcEEU@mBUvC_pvfpId`eTWhfL~tc8wjTQ}+;{ZJs6<Am?m(6l$rYqfFB5i3tJyXe_@&euw=*f-J@tiie_+#XQEKl3xrsE*4)4#}=khNTu#SIG9|Qo?R7yMENdS#N(7urAfkRKuUP=e$lE-qzTj*8WzKC%*<nFKWXZxCIU|8GH)q-K|kr{0?+(Dl1NmZhj;iB@KM(`~Plo(FYTwW8dFL#HVhFH;KlN7p6jl|sN;f>&jJGc)~t5a%)_||8QCuLc7|Bk~eZe8%cLQoPHs3v5<A|qQiztbe%SEw+Mc(K95Q_m&CsuVi5!Zsux;`y8hm^dbt@^p6=EA3MA+JdKNiB8Bf9P6?GXbj17bC19T{Y#vORO-@~x_p-&-U=_)3fiKs_@$`fp~Da>E(KkbScsOzjB@c6mIKu$rq>>K44>dxFqWMIrjSiW8VD)x1I{7o+^r&P0@tMgOyJN=){Zz>-TszeA=)F7>9-l?=yc!&TE=6s-?G<BuYqA5Qcf|oFA|BzNbH4c`=XT0y0h#TiKJ+*B9j->35o#};0eO<o*qz+2LvKL#v0=jbu$uTiliHVb2#Wb2c@=%6ylHek)35_FBWlJwucq@U#9F^!b^BSm7GwhSR#!|X#8L(mBt2(BD<^d%jr~zE&d(Mvxg94=UCaw8y1#e_fM>Z2^TU<HfjbTZ;QMC_-ihp9>zlpMG(p83%mx0nU5D>UWOfZhJz^<Bko0ET!5mgJi52H<bVG%Lr|Z2gx74`w=m^ZB2zxV4n~o^c!8)mV{4=m8##n?po2|I@zxFp>DxTbff094d>uGbqM45p%mi%5Nc3>0VM6}KBVkNQSpVVpl%!y#yr00FrG~0ApUa)w^MLB_JZUdLg2eBOz+ILAgOTIzX1|u8(q=tlW=LQ@ao`^?=!5AanNq3C?Z^xKgRp{VGtxd>4*Bt_eX%(MS|ja;A=~qe&ag7_LDAj;XATcp0;~O=PyUqWqC&_)!e>^>6$jVqOQ`qz8MC-(eQ+4ug!b*rabFFGyw(z6Y_#FMe58fgT|We)Z*b|VC-wP%b^m!pE@D(@Qbu^Tdz`iF2<ohNvIU5u2>3yqcu1Y~L&&JV$ibou$4V(muhN-B+MVIzUg_R2=I_W*){k3tfTHJe62j+eq3SypY;XU%x5;&x_!1#DI3oJ8`eOO4XDLiAr=CeUmb6eS0<Hb7mhUM`lyGF9#@KxaAK?O&9AhSOB4P2gMEMgLdw}!@ujMnRaYDqbLM*}eDj30C*iUVI{C;g)PV_#<xk9Y~p|_9_mDxTzMA4hgAWpjz!frP%rjYKmV<SP(Ckk{kA9*BDtd7lyrZR2=tApN{I1oO88+{f|DT~U0&c13BXi7^Y%WZ(>ZB~A2{x@;AzXEn#sdhNvCeDVRnH0wNF15ZgLoC<<_z-PKzbT8|L!^@%j^_{0TW1VpY?xag0;aW_l-BlV?C0;O4<6aD(s@A+t?|s}Z@}PCV?erl!C@kIrrE>Of^+|&kqHhtrHzIjI<Y^(CXFzuYt_y7PPL8|p0hxNY52n=Mt#=tjZDZ*UOq%r$>&;%T<bKU0z--XAp-$7eL`zB<3~!%DB-Y>+Em$hERh0R*F$pg8x=83qK05hoWfR1oTH$Chpr;90~tgG&kjTbrB??r*RvwDC9YkFYN-SlYkGD52qVq`*|3fWORo+=v(_E^XXg5;^*v-UIJqy=@la=N&M;f*|1qpREDLsAIUd%vHy~;P?rZ5WHyoTNsT6NbwUr40XK0YC{jz!tQYwioG3&BVp$4+&38(0HMhc~PjsYZeIj9<-=(FgQ8F4P)`#}AUTWH*CWa0-SCetH)itM*eEX4v7uq!s1H%lZ@5v#2o2!@OjUh-is-jz1k`-BVuJI5ClF*gXK76jx45def;M6b<Sb6SdKY-PxcAspwbJg1Kc`KoGgw=-;XC#Z7<4;Y@s+@m_vMoO(lfcKm~LlHN%J>B)mPuqFIpbLjRmRB@cR*tKgf#+|ns_!<%xE;)>K8^{+ne{?<Va~=Eo)SkPK`*9)iw^sl0k3<8x!RtnBHjC8_$?b&(nkevI9t&9pRlU2WUD0|`LawEZi0eQ4D&+ZrX3&jylj!mfLF-2qJ2GBu}*wUS@&rXua?L%azE{jd~lfkSR>xBo}nm6t(IZ@XyFd`)wS%nvg6OyBQ>wJ0CI!$s1IY_9VNC|zS|bV7Kuh^aW33g01vP(073}@a(TORfg~mztB_ky>{(Okg(S9C*!%3>5CF`Z8=CCT4$K7?_ln*$@cY)-+zP*zj+2yAsyA0ztTbr7x$EZ175iNVsxcuMJidFVfkzV}`9{|>)E~NrVuVWWY!V{ng7D4$&CnPJYUgYh?gin}pes3x8c${}muRg;ET$U8v}THF>ra?QTIq(@YmpXW!znT&rEhH<F)Y9NMeJ$bhskjQ7fm}cD7L~9WPR(bF@qHR%mXMFQKARSrPbnZwfzqpWk&J|tt1m^!Wox0e8H0#X`<jCW&-aYrB%i9go*!auzKxRC!muOAQe2Z3n;kK+KOA8l$pi>O?}~4g2#|Xm>s(6or(5_t)fHO0iSz<u0h?n8`A+XMg&Jhq0n~V?M0dGs02Kcsj>LcPhx+&I)ILtQN}q=I16-e#%f;pXXtnfBqjbdU*MGOH}~vtiG?&n+t~%h_n+LLtv|)#oCJsbo)J+8`UFVC|2$DfadP776Aj}KfoxSMk`tqh`hf3Q`a*8Gr!V&zidL3N`W%=)+EicAGCS*2`W8_BruO(MpY8A-ffC;+gcYmn4HP>O^{j>PLx~S5(?(VIXLYr(#o<>69F^?tLIXn(7QAROW;A}=CG%Zi^G-QB4CD)~1RevbhBth`1$Kg94xdVL$QL<&N#NIl$rWED@PZktJ}#RaR^tY6()se$bnk3L-$IrbP}MNPOV}4|G7QN%ne2ZEzFOG`eNX}`*aWp@oBvk|EET6lpQ9}@&1j_O$r9uy)aBf3Ppva|O3%5u0(b_5cC4HO-DrN7Y%#qazit~RCWxuZoUbv*dXXo>_yw`-qRBebaWGSfIZSN>CX&D%p``Rp562H}sM?tTR_-)ShLE5jekc6~n7ao6c<h=n%#!o(kL|;kPu=J|*>D#?eMh?Lfg;dG^n?ERuCukNa@VjS&sXJsHNaJ91{nWuzJaV`5(?<SfrRSI)nmg@jCu+Yg>|kh9HB5fLoLBZgNX1wkVaKr#6MKRyL{pIIJ|+Ot!zYf6Kx-^CFr}9l=k4!)jghkY{dq|cT=i@RRz8=rs2)8S$CQFS4I7o$MML(JpC)W%LStLOdH3Mpf*2h2qBH)t)?T&p;C3=Xsw$Arxrk$31S(w7cP@3#KWKZpA$JQE~bB*fz*$)pRc|eh;=#i^Boi(6$(`&t#l0+^xMoOog++uZCJ^MWN4FF3b%1E&{SAtL{$1PC(*cA2~Qx3sq6S{yEPLGp3F|$*M}%RdJl7^bm)4`vWjp`Y1sTi=suoBP}0P4vGC~kVT#Bve=Da?<b>dGce)v_AUGwK2Q8zF{*##Otu04bDtpS#z9Xx7$+ot-4Ozj~XLg-$l_C*p2!Ll1y{5uxtHcI44$HK#Axu-Y*qw;{gvBoDE)-M6^M23-<X&Z!e8m<tPjV3`3%}ce?i{v{+r(+yLE03Nv!6fp#WdlZ2`}%G?@4-IAYVuk@RWtIZxP}%*5Gnu$Z(ST1UoDV(yzW|_!<2rFs@iV<0yw5!;Dzhp8#}bO4`bRS?T8b(ev3<+KcgaPai)2P_cffNQr7A$Rx%xkUUfkAS>g)rFTX6@T@R5KCE&B42hYMwHR@5c;(<W^G;2IaAi5!7eC1XytoZ(B_NZOx}|1aVF&6DU~$Tu0SbH%hAfe6oF{auOU{j?8UA&ZjOSmNgJVSj_CC?}E)LU=Mch?hxSk;IM_RkS!<wx80lz`S;B6n0u`r;(3{GwB$a2@sC&cbpIQ2&Zf<VMpOA=gQ7b>`}A|)ZqC-8AtueB`L^36ip{8eD01j)&WAnEy&Pw1u7^27s*^@d^%ArtWaFrMJ7ApT)?;QZnI23*Tv7c;K4TWR@Sn<tOj13zu(OSHJ#tXj0xO-PeVq-xf{DZi4v6?|2qOe|j|4r6=f6YI4&pgwi??i}Q_JH$K#tM)Pb2BD=_+isE8&{3VJFBYX`l#L#h0pBmeWyMJkhb}>nSg-xb`0cK)a*?S}S4#_+bP!Qkx8h)x0(OE>AUlfmd<zXSFV6Jj6cjI^b7!ghbbui6b0Z@N65fHgg)AylgN85C_h5$9)3gHR8(_rvF)J2&h1-?0i$km<7pc2EQIfG3(H|~_VDV@CQUdT!jjakfuptA$%gw`_t2exl=gMW#2~poo`S!f1ox^ol>cu1?sd#Q6f))K%VD}fxm&HBLA`J-y=fA%J7!H}m1x=IKel;051u-IE^Eh4ZxcFZOjhkzUI9YW8JT}cRsRmV&*+%zfx2AKG_b?wuA1BjkP|7PAZ(GOpSPm~6BZ=$G*ls!v`eW6Ey*snj27<20u0jb_*L#xFl)X0Hn9~|YZ~5`^BwtsKMskkFn*{pWZ&9G3MUmnD8P4Pz8#_%@jslSA7H0n+GPZ%TK|)vMGqCgFljWF3FXZXdM{xMI%Xhk>a1J8hPr!DtE-(nCRZE{L^MW0ms9Ql4<LGQab(QeJe<1Cs6bL*g6|7njKkmX~tnDb~X++Gj%$$aDJR%*%0iyp<tXi9f0g}0KeYSktCF3L>OkMnNhqwC(NlpWue=OxB@?y(~LyVzdHW3x^C4Y+benQ>Y(2e|cnAbj3pcOB56Mwk?c+zbF635QRl#}}+ea!%NIEw}(1ZxZz9{A^p!TSHuZ=nl~g9Oq`&k~l84~!|gwfFGvH-?T5E5q5muLEkxS@lMinYD>Kqijf3lrEd~1_RRH1r*WWxgxS5Hs}u5xQ(F7I>v$lSbX+EDwWNjNqny4v1+EowXMR@$mwVUD_k@pdLlj2Jw78OZfz6xp&~4dvno7y39ohg>M%fyU2V3J^O)%ARosV0GVH<5zm6FL^<g9-+Kd-Q2fNuyD=3O4nkI?3VPR<!9VN<2>>!_)w;jZ`iUgy#{fN^5|8Ukzm$HWz9#Z+@^KrN6$9}RFg0+L{356uX=TEV9uls?WfAqhgp8_Td7jc()OO=$OPS~t`?`Ri*3A{t4U|uDC%MwZ&r5t<<>Q*bddgv}<R>?Qt;*e&WOkKl5i&SgaEX#a4gL8NW`Ae@0UaD<_+RzbVsB?5ww2W<<h)g%iO2P3Ib<DsC>L5ukE5QO#0Pa!nUcbG;fdd5sdiMcd5Fd@aK?j7!g$ITKP7b#oy*zXy4W66*b|{(PEEIRwk^jthb}}4mGZprBe<eb^44uaG3x;ZE2XIZq{?M0mm#Wn{&vfj6=ck%Mz#ldj74}lH6fAWO5@w&u!?6F`+rKeKx_>sW5#mgwB-sq-TJN+cW$gzZn>fk&bq7`$z8<QI*ZFPvl>wyJAmlcM%UnX}uAzgF!WTKLLWvN$^q>I8M`xDKzcSJeL*>zVX^|`ECn|HJvdpKc-apI`R5KoR`cz99N_>dJDSOeEc8xMU<`(>Y0~rvz=fHx<2mS#3Dd;8X=0(MKg5qo25>-`qjQiU|QhHjOkv^$&x$^=;4+FSaO3I@J?;=6C9x6JoVs_T)n>SBF1S!JRGWlzCFh+*0CPSb3%><l-h-GCOE+7Q*a%?6MC(92a9uD<?DgtFgD-bbvYOIT{y)G#Qra7<@RefE)$u2J7ksgd+Doz)~LbS6WSD#E|CN)cdk8c=$NsQUG!+6uo5lyFo6!NY#HUfUkhS^ip7NK*laXTs<2ZxYV1268-!gKJ`^8P`#peS7m{1g2g@xq+}AxIUH{-}~7U;m4i91`>zN3|yhgTy1wcmyz7Unvu$O;sK+ek*OoteF3907H^ChM~9&;BvT^N&*%rdad8)RETVZ#p^G?O?p^vXT2Xy(Hrwu#^=q278LXI64Z-cN##T!|5dY9w}PtGs+^g`7hxUX5VG@H&u2BF2gpW#Ru$bBO)pUrh$UU2Jt!p1BNA&Ueyuc~DBs|s&46*Bfpg;n9OoEXdX?uoU4+#E&bThw=!j0YUczb`eP5(4Lqr)1!{>&D<-S<$yyFHf5i<QiK>DWE%KZl+L%|eZtGvDn5j1pPt4S6Sb^e+BQ$eids8w^%yvBHbh2aZUh0(=yK0%7{*rXVsjEwgFc0>62y7xV9o~$%8Lp}V3div4Z@e1|EWf<jZr6R*t%_dj4OkR{oQ9)|sEm_)U{U=aKaF_WQ6nqol%NF6v(Bs&551dlVO4_y9Z8*v}o{;AWJj1k?hf!D`lRY*C)iU+4P@v%V9AcHWpSQy3qymmOhC6i>7$Z%70P+2#CGi>AEQ)@SkOJ0VwH|d;V*=oL#$_&Ipmxo;c{TjCxFKoIdT1>Ool@4UpKd&O!SwW~t!Xft#(J9DLGj9D!epz*cWIj^sAa=-9HstGXEMHZdHwooa$OM?(cVa&uGiGXv-#G<^D@5pRd^l|IN((GQe#?9TmtYv=ACj7@zu}&bk~VSpP(Fi>pEl=I}~2o@Ca0?C-Z_mfJx+9VW5oYblRCK+NS{6$7wITS`%dbOf_h7&CF|$xqtOB@kf|}qJY{3^QUR|`Y0`HKc;m$5(wwx+Q985iSNAmrl!YXDtd6&-RzPz!%CcRj|}-*tw=9VQLUvB8|Uu!487-N_ToM2#4uG77_%ddGh<)#xA?3F-?-J9<GGAmNj)CIR;VXDS~-gp2EHqw(l$K!H?i=hEZ;&PueQa2*#{Bx2#F8?A9N29@S7oSwT%7gfgvjTFg(SXKl=oCt85Wn>7+U<vow{6I3mo38~t~T9nA)2Smrwn(wYo_9yI8;O*w^{p`Z9DUe(isNBr|Yr`{Cl@IzP(vf&g#dFB{`R^g#()lpxRSX=LjWl3?FGFY3LG&MPt0rc@rPdlM82m+vDbnJavA&~%n$RIW7w^@fVEDRw@m0HS9h+)IcOqMJ`84jX<n7nP={?YUF_NJWMg>b{aZEM@BO9c{G^ND~5=m^hJOPu!XK)G<{I^>cEm&|ZPEKh(pOYFl8y0C%Ts_vQD*9!wQ;-W*lD?o)%5T&T+WKydndYj`NL&%`suqiiiSWEr(6K7w7Zz^%BPDaW68^Z=AX6V81vp$5e#Jh7hUta307cW>dLPMflmH~@<-F%&03?aK1j9GYnkPTJP*ExjA*S&v{0=YUKoJ&JIc14gMxoe<spVA-t7UO#Cx<oWD^ICmXey0<s$yc#oiY?N3zzTrrz!W))=cyiPxASCEqOer=FRjX<25XSVqe!FRN$LltnFMc8hE!OU==QD6vYE>+n9C&D8}E*<haR3)NtPt`lt?U325(&z7RT7XOLMQ}%6_)0Si%MZH*KOwtAroWNF9+;jRTjkdCCq;Wu@j8ssH8b^u5I0lpWDf+9b-wE3|5N!AkHszFw>LGX3@P@+`1lX?){9Oa_+PVdhwi<|hv(j0*gxqI#qbPiTOEq~BLlzylJGUyttj04NmNT2@#DokD2;roo1z=;xrd2{Ui(?E<ROV~0?Z=6b6bOI8nQYYM3${Ol4CQjcHwJJpF)U}~9YGq`^MGQ*9XE}F{g(ob|h6&YqGFs%npNTt76-jr7={x2=650S91$DNl0#W_@oK6-5P#fHV13p#{%C`z_a+mE8Jfmm%h4@*>MkS`9e9Z@hennH1VMYLpK`PnS3L_X`sGaa^^YP`FpqJLGdqnFBvoty_u1Y|7Pjz~?UmqHNs7Zz=XrYY&F(pNr#I3A0C#1mi(F5UeJYm68>7|m(1UetCmykKg1{sq1$k;@wuCEWP2YApa@%Kd;%>wk`67h9RXO4=_pedwvxmm?$l>{K}53qx(99>Rm_LHmOl1qYn56~6y157DC>yR(UBaAdRq*tYn)FSw1|{Ns2TtwYnvvx;!y1h`%@k@4sT=p=}xu+d3bSVtV$W-v8^4Raghkfykv2_dR~Wvo$CZES?jZr;$fRk-8>a*LyvEmuWd<CVZW5Qhf?w&ZV$Kt(o_B46*!pby1|G7#4bH1WKToH-Q{^C2)zi_sN2`^c1WP>|?M_A_~-hhe9S_t{8#j%<d&<mh+nVoPxExa4f_JFI%tT!h6qh30#mw<g5XD<$@enp$B71%FnP9ss8W#De}<<0Z4Jg(>wCm5vAI2sw5fVy(=gS*NgsPdVOHeozy2kU@hgv97b-61f5=I%H!dZp1gM!?kzi9%`El!sO`WYk9&;tzdAohS(kzl@L&%oUp+1Ou*J5*22r`y`evs9O+R!phaZ&0jlO%9nvio$(X|dvq(behDY9EfJr?%u&us#$w}vAKhA2^uX>us4eIHGNyvB^(4<p`Go<*<ZJ2u<=_WsT_d7!{a!%~A;8yOAu}=kHb%k4EG=7Ewq$U>rn?t}41Q5n&v)*040YkE>UopPqL+oyix=hF>!DTQR$VdS%+F3*zURJL<s0}l`X_qLzve~e?C1Z;-J)JnyLrPd=`He-bCTd~N$oGp69lM9Jn~F;yfQuM{g~r-lK1BgwAWxwrHo>Qe)yn7d1A1UeF#HXYOI1gn1dejwu@tr~fi}?6H~viuz36A_I&tS}&osEA^@djF)rlQPR1Z4gUHyCZg~7D}vqDWSK|X)b6_eX1VcFZ}>0bs>x!~{cN6qi`hPG0aOG5#Kwq_e_G{S!PFw641z`!+ftymXf@FoWZ!%zdDQiW7q*IN?y`J=<P_AfOC?wO+MBPkyrAo`3AZ$?ojW27)O|4c@~>@75Sj}7pB`I@Z%Y>cf?eBfr&Q3nCps<PAyLSqsp*tZd$PyitRo(}@pn<6_qG$*R_%Tx>LrjHi><B`VQuzG23^Y>={dN+Gs_P_Ac+mwJTnVyy-e%z1l{Zeb|Xz>lEPw`ugIV|Oy(T=%Kg@RgJxY$qTeZ~2%&`f0I8MBZN23mKmi4euGgxanpCaq-ds=*8v2v=DA<^3i0GPCNiYW?V@Z5Qu-qF9s?&Uu;+5ryxXxtC0+BWWslGtggZzjb|<%b?_|bQbat-(i4ZpwNzV$5hx^i>DR^3KBZ;>18l5LDLvO39+B{fwwsy;Uk?J8+YIz^BEUKvFIN0O`N<53{t-0oS^f>s9&$y{{b)BDpJ<+2D|O6^0BGI5^6tPqJ&QAD*WA(BB5+3nC7>-#z^5t!H>*~LO-*av9O@yspkNsL0{m4ElK=f{N}(T`OsJ|af%aGOePtVm>Az<L#FJ$<hPYz><6=%7z>Ki=7$uabE`#;u3ZMCt!6)V6Ki0$Jk{}RAq#3KUL7753|_&tTR8DcGx<u?mz4C*WScrHiTS1{slBz;&W7f=<%%&*4JDq0^Qlr%hhS4Hk|9F<wB-}BDteKi&JI%JrN<nu>fVD=^QTl#r=8W|dR0U$Vv_)o>1RDV6nr3GN!(+CQO`6Qj8!nkEbGv}lx`a3GDxn$0?F_=v;Xb@!S^ZI4riy@hjhR4WBMZZ!-$|KKd4xJjxv%_7>7Wp@w9O3>Fz`khKVAxo$WmiRh>?L*UHAQro#65u4-<v(Hnp_=;`GxoixyQ!Sw0<I-PO8yiE&z4F{=M#{>~v3vxKXK<%`IXTXO^{D^Nm=`uNunk2ggk0qn3hyGu{o(;>I1j(Y}v++^S-80;b#&M|Kuk$SJMiJK_(6h!-KYo};6ngP=exCgsT#|f3+CICG!oz&gQ!m3A>ZS%8fp}xM4fDIxSS$R7{|0xzE(_e<LbuvZO5PO37XNVBKFenFHmKWJoXTq<b`S)1qPRV-@uI*R3{Fm36h#4wifG3yc!(~3Db4{2WBH6@&IDPN3@=VAbm8kZ`n!Fe*h^BWb^3%MF<&HPFPguT-NB)6hY?FfY9(E1D6FX?d0Q^dWt#yDj{qD5c0uyPzooA$ea+QSL=2h3f?4`q3<_*3A6ia*f|k{Fx8Wh3aEdncb=`ppBzEL{j)CF>PvoJf{ZoYYl6UwufFGG|XMSBo*I!M_wasB8da62uP>yzsMUx4t6FM|(Bdd;W5_!}LC7~maixvVfQ9Af++kWkP8MZl~Cm}8m_RGspLW(ZP%Jhk^U}*1Rg{-!zvJ?sFM}BJd`Sc~odD9(UcnDQi5=2d-6P+0S(6DL$&Q65H>zkdrbLTTVS%%<Ea3c43h)9P~*!{Z4DE`3s)pt&?IvBq>q&eDR<5trySzd33QqM~BfuwCpL%)g~)1zD(uMAKkr+WIkDZM5qu=-o`%ZSdIh8t2n$0QH1^te(e_m|wa41EAl+<$6EVhOgfwoQ--YKFpLP1_V3qq{880c}43+*k4H4W~!crYX-(um0wWf1rMctEtj#Ap`1;u|PTysW>@B5C8xG004l1jpIK+Ka}^p!T__X+W(NMf7o%g!;7!GTN961W@cul?7u`3+E8h#syYxc2pt3&1jYlETZ@+ulPxut^i6nJgS1wFxMFOV`4xnH@ynA9N5<(?9O)YM<yI0;wU&3k?<)EBxc9Fu6TJ(J$)Yd?H8fByorZ?K<uUqLQWIOhv2Cps!qU5sAL`RiXMOU<NniO%u~uG1MuQ8T#rk->=e@0usd~jP6Qg5ujb=3&55z&ERd>@E>QM20|Fz!HH`+I4Ws}6@%fnutBQhdp*2fnAH5n4C5Es>PJ5UIlhvfre9U|$%FbGjVB0}&kuX9yU;Zd+44y8CeJRkvCSX3m-Ku-mRdomdZ%1}_SD-4JMGL8(WK}19mak;ukrw&@Wieo}#NhDOxW8v-;Y*;I@6pNP@7-kB-Pj@l<wjl@uL=B9>CFQz2OtTo49`_9A9YhRmksu@yE=A1=RVoJafCC~7+OWU^;@Ew>KAj}4&r7>(mqBJkn_JR<yyA8(F{@iBk(jqB5*{WkLu2ybfkhxdKo!yhjY0*000C8qJfPruxpv~Vt1F4LfP>LNfY|2pHPJyV<zPrO5z-H491Fbi!h2;O7i`mJq_v8(4bOSQyG2!)bZx0(9&7W+gi4h}J=u`W7cIHAQmAfSo;p>J3Zz*?WfP94vx*m5XfRgie8_DQ)zQVa#!yAud(+?ChYR@uKS(qwEL^~p9}GX(eXxs*i;E<2y7A=dD&J0R(qF62M#ITO<=uoh{&&HGIdBYYaDbo-3nUgy*k~YxBqfXqk7jK~n2f69qeH|*uNy~if<weP7%&9JQgSpN%$#R|pgtH6#o>`0$dfRf1CcBcd@vS17!~SJfIu7|X#;{je24&zFvB1MBN4E`LPA7{1Ofwjufl`|5XQy>%y+p!a3Dh&&>+IWk+2s^3rMgqN6ZF_j0;Ev<l$jyDK}y|3-4C`^C7X2kPOTRM)O8gZvc=H85oP950xYw1Bl?f-a}vX({@)sz5GSIh3dZS`Bvic_0MxhT<fs^dU5F=pQhig|7u-x-t=epm5P~osouP_8UGHy(|ut+E_>eE<-hp(+!@!dVJ>#6F2Ac|=P&JFov4Yu4wau*W2QS^f4cuVW^?nkr!HRVn1|@ddARx)?=s^1Vj}+KU0%92r>;~_KV-y1_kKmjwat0FYgh7nu53rcg`ViUm-_wB>X@C3$$fgs`mgMXjqHhccj%{%$e4`2mU~l|hK&&&9>6pp5lJYzCa=Deu%sYYTlH2q@<9?I?s*nK(1Ht<9JnwJ!zL+~-PfY)-qPk!z!Blnp~2BW28Rz6OU5Js3Fs$J(aPzkLy&|ej|&Y%m~coax>Vz+1VWO51FD0d3$FMe3mX{(G??JvfrE<zmP$m4F3Q3KiKy=^7t8MYy=Xv#g$F4kDSa)ju%I9XA}IhU2DP5*Q9u}jIwH_T6LKM0JxldqBtkAUzm5VY(y}{e4{eW~7v_#LFD`stH}fo$`ekw!hvgWOtFL3Tz(T=;hyf7@5efuYA{7b>3`6rm7*x+9ge0k{;uGPhh>DlfjM9P^OvXOUO=pZy)q}+^u9oDqM#u5=6l@5I((Ue9KIUnnI-WCEU?+JT3<-n_V++EC3`641;xJe+hyX2sAPZBT;>^C0s$Y0{_hO%1C=`v>#G`MEV|0I$#d%2!N4?LBk`s;GqL$rXV6i$WwjyL9MMR?g+n=E%;Yg2@N|b(omdGi#3r)@6$yH3AP8)}wHyjUUkiv4+9;!@4v{l>HTY=%3Fp_|R&xwS86A7YhIkB<hKmO`QrF8Qx)kvaqTRLJY)z$TBS*FosmG?JU>6v^LPDTg#a~ngZPIgfhC%GCaYEeo?ay%_8n<gcRHrb$)5=la345v_26fHnGeU+@x0;y4imW=jQt)ia83{vjG2?{4e`A!{Wn=h=I4NKdKRYsD9M61ma>%^b36}N1(Sz!?(BL8S7lxSjE%>MY7Z%VJ|CmB)L5-~@gdg*o9cb)uuN6|zhUFDOf>0me#`<2U%>3R-t+9xW;_qVQ^YijgebTC-YpM1u@$1&ZNk$WA(Ft+sep8rE+SLcMVjz4ATz4DzOCLte~jFf2m=sg(FK^zpAiti>lFT+SmiAdM4=)SJ<w|6h1dIQP>2N%l(ih}_hOo%KN2@@npuuPyhpdi6PL_&iI4JZ&y5I`gnSt>YaK#>p$00F|}fhB-QLKJ`k2Ms0&@W6qDNaUbG#6krJ6eL6zC{cq55)80V97L6ffQW^HMIgZg2M;7bfG{C|5*fgvAW$LzD2O5sCPbo$g~Edd`m3~C`L{bVt6|hsd$q|d&bM8@aO-pKHyP)4*{)~Kx31f)6KOH0-be2od?MS((1$|k&+5B9OT6y(#@zhqD~S9YCM(Ii&hb3$#Z2XkAV5I2obr1H!ulNGKu@m9yC;sTzn5{wbBE1OWJn%G2t?^>vsyA?up7R|RwO0up!m@mIkCILB%PiAIj2>mixDa6i+roeK+Ee+@0K^B-s&|Ds26tAs3(@m>rMDv)4$_4<b*VyghYBQnf895<5C%#y~w2Sunh3foD(ryj7s4p$3nKfQ*BErS2YpY)1NtyeR8t?dZV!^;e!wd3kTA2soW*4@W_E{lT#_%eydiQsxj5FZ^yl4J|ZVZmI>;0DhwLR0cjWp4hs?79ti}9+Ff1<`=#L`gNoQ~e)h_xf|PZwWX1rI1{lC3k(M6E^MpCC*-ta$AfMea$T)|V@cOyWBz-m2c-CN`W1VwP;#M^N%2SUh6Q!VYYnf<81B*`bs#PJu3YTj4<nd#Tyv`W&JVXeIXXUK<-f^<2sXFF|%<#LD%QX;5evw>t&*(CVmLJUw%|*mnU(*|A%=t@nw&>hv$Y33fqSMhNp7>LbOB!{qgC{h&D`@BIzAb0n9;BGRB5y12IQbGK#VM@69J%3L8nYjFBE{3ybi&wayDM6j*2kZ@=h*HY=_zkC()y?9<S54|AyPoZ5=975U~l)_&*JAcG2{89zAK}-b@ew~^p8&IdbfWtqhk7MW7XqbwMr8w_^c7GGe@^@CB|ZABpHX5a>13DYZEsgv+;mAhLJZpdrNpoI3N&+Pp-la#x~<G5yl#frHhvlrBY#3dK8V6lAO=^(c7`}G5~QT*!j93ujgK&v>~s>^I<=nFa^_9;>7c@%DHDFwX+fN)E6&obsbeEPO2u|e{4J%4~~W@MJxGe`E)y3@jMur(t411@L-wr8{J=0msC(Ez1xrV8uN2u;*;&sUNk@4^C81Xp-ea*o%4<GHyV$7#8>$&oeo|Pp627EBqKSy&cTUfODnwN>A<L<kaXx`qzPvY4~)kMli36M^7AxTx=m*Hc=9YweG}#@4;QC~I2<%!A0u=2@9KwXJT6SX&mJ6!b5<%YMgF|Z^#A9cRZXe+3E4Y}kGwtadtT}b@4>u<=*jG4-k$C1%(cd^FqQHcC2OWV+9BU-BsxyoyTkUh6lbaSS+_9nS0<Tj5C-W|b9o;`&&k+wJhV(Z_Lsbi`e4{eoTO*kv~!N5HXdyK&GR%?M{aG*>*&fyb=$+Vh)OvLdXnVXfD}(f2*yArJREv}Lef>an-mv%;p#`%b>+9X?QE2ciT+qCw^C=<M_)|Ioy<L&y<}WWoajLx7{25QuU1=3n|$Bilyn9H^6Z`iBI!rfVs?Dh>lO3$H0+-7RJMl1&YZQ+{+l2sUdWubGWm*HlwTsWz;d*!d-}cdg4w7ZRlROwYNl>Fm73@cCbN}HUCfB5W}aWCn*4$>4fUYi=WPmS8n@ncuJo?gJ}J|*qtP5+K01+m`^bE3GdHVN?yo7e)is*iK6UQYwJXv}Z>Q@%o))t1DsQ__w8DNFX|MGc_xli|KhH9ajlKBYTw9`Xjf#j#B^tEVA!_h5O}CHGh|lQ#6z1JcyrCbe$4rCiwdS&(_Tuhpr#iT?5*YLM5sA-Fb?EJ9O%0h-m#(3@PYq1P7^J}`u}j<TCshaMQ2C=es1DdHa1MGN1|S9&T)+Cd)XN>E>#eQm882^^{8+ZP?B*$Bt<{Qj$zc~G6^p7!aqDP17uW%0fN7kM52>MTjc|%ceu~`CA`90iO_@-XqtlfNCnS>0K@LO#ZLqcpj3$%vQnaoXt#8$0SF5{rcOBJvR=)DAkXTf%Zecv16YF-NZA=@W4GShRP3mP%u#*oj8y64nG0Oh#rY`lzNEJt3|I*P(YEE!yFq{KcBwRe1+$B{#iE(}1J(v*W@pvhNx^PZmv&-=Ste|i_I-ZY^<|8D7QiSqW0%2TakTf4o2#5pHfS4n>SRS^#Do*L-&L`cna@x)h)uM-vkF2MabY6|Hc<GvYXLt)YEBg#Gj%T8sSUma_X;{0y-h-ha=W=z0PPxWUOAJ1Y8h2L#1wsLa$E$n$=!f>I6mgwxUJ{!XyEfXcNEc(CKdBQM;drcF56f7GYLskjq?0swj_3EKD(-tI8*Q%N=e{mF#*U^9$waeZ8xOQWWn`U(nME?`LV0a6{#P@J{Gu9`P9>i6m>%7Iq{liT(i<^A!DdKQG{$te*n;ktRGB0T3bBw-T#&rI-!R>L8NJhXB@7Z%)CGtkDeBN2C$)v{>d4o6YrVP^p{Tf9?(~!OiEFM8FX$@lZ^?|6w*2$6!jn8c`ucO9yUuy0s?)qP!@ZT#KcO~jGNZa;$}}rId%tBgzeY^X?401*@XLP8+I~Z`uLILnpB)-nN*-(jLMRz*m|>*Xjpg5XPKcAC%unR|uy_5EUi<pzr@|wbm-0S1*{8`M*N#(a2}&f_J9}62=H$-LLkaBseC15KPr1|!ktjlg2!(4)uMy>cjrD2AdB;Qdf&(R@cxx}O49H``+EB=bj<rvWc%InWhlgwN)OyXYL*weKUWcc{WRjK2o#l65E9<Ls=VO{<K1?p^W_QK~dv~a}VR!Tsq+oJ_ihR7<dI5}O9ZUEI0u(k7uxubuVFLjN8whAX9BRov%|$(9cD2NNRB8@zTi&G0W+nI*SY(pM0vAv7X;v`La8>vyY^nG^Pkt?`%X!(_x=Sm_yg;T&bfCu-Kk0G$$-5OzqE_abirF3U{P--Ab*kMW8@8qdp>cX_*=D^@T}<<bNqmkaU1Z0@#Wdt=sDVY+X!4v>d~TLzNJ8ax1&!c|q!N{}fFn8a0t;T8FuZjz;VNjxZ*27BUF+%ScL~M9g#ZW;B9R9WAV{##AcEz>01YTi3K)PAi3l*EfC_~Pk%UMjqTJG8jR~>BrP65ZrxktRfPhG)k@A+`=g{F^si-KCw`HO+>*K4JZMU0@jCYLC8_|)qC!2Aq*!RwMJGwtldQ&zUr&jekl47B3sFajywKXgN2naxs0MkGK7#5RB#PN7EAd)0Gtq<hk$<|8`<fA|(jzvTWF+&MKMrH&60097i09_eqG8=+Rx{(80x-J|seRC1<?^sx83(&pdx&DkrWh*k^7Aw<;>J3LnC5Y~dKY)hY?ZvfFKU46GG!q0V%tSoIXZGZdE~dDvT;9(t0#vB6?iWXy2=IYgzqXLKzAsly{#4O4t!5djW&zzXBo>xeA{6s$&58%7?1?aa0L$2jUD*_7W8kyz?SNc0Yvr?at&9zgZbPRe!tZhiF|!y}lAVMe*@G*2k|6#hTOVzRjX&qne5OgTVD!+Mf`f@wB&9-;U!;-XX+=PP`0%N?yg|B^QJqp~d@L|ioI*g;kdO1_BMqqAdyk~Q+iqrdfPjm69&ykud@SVz@m64@Z&~pfsuQdy>Z?0&y*L1elJs?X-+CR#9bZwZlrd3~xv8FcMV)77Y>FUW|Hs6@&7aI}*JH&juT-v!0M`F~bR)cVLk|cQWtg0c*yMXq#C}0_%+Pl*B(1s{^W!uy(@cpH^zg*KX8>bS|L|IsWpA<KsWQ6re$6|H!~ZJSjQP=|{kJl>U4>-*UFOUT*C0xps>u?5H%)<*P(jHl=I%Oo>6{#LjUff@MH@}KIHQr`f~69>9rGyBOxLqr__IJ_IfnkOWF@aIT!A2FeS5_pn{t&aiEe<j#B)JjLM*Fa!d4!y-Lsf#r`$>8Kv{8D2@YaY(kAg|r`nH_B}b*8N$H2ohu7#kSr}uRoGb0<$8njBv}!p#O#FV)l07$MGaqJxLnbwN*aDm*q!&`!jxmRYF-#<iIA1VMJ!E_jrc~CphM~)n!fAYtTG~S6I7}eL>4GmRaPd0nER2FOXeH$T5n!1Y#V!iyU)04&rC%K$yN*bfz!1`3Z0j~M923$z;H?V%a!})q3(-u>DUE~HtEtRh?z|3(Whl0O8)5thB(<`<So$%*rppTb$Krh6cw=rM!*E>|&l4q+h;XO0HbEO4)~p=Mif!xh>76+qVnMT;&WWsxS|{nrm$s#K)|`6H<CT>@<ky;mVf*~DMXJ?O*Y@y>lsR}y9j5@kPbq@Gm}+yQnZ*1N@~D<M>1nmABWZ>wn^Pyc=3PIzUmHB%V4XEbF783=6hJNrVxFbu+Nu~z0j2l+6gw_6*aon!skPIiIS&a9AFm0*6NgA+X#FExf$^g}I#)5oN$~wl2gRlZB>3qB7%3NOG^78RSnD>iaWR8~(wdM`9a$6Um<NlC>dzQ^#FEFrw1?`1B0}ZUuSSQWT|>HX=%U)(mHQt*k_E>`@?D~a=?sJeB_r?1aRkIf#&r!X_rbM~$JItVz*VQ*<Z9naKq2_KM}(-7GC4qJBZ3;yZ+Fn=HM<ZYbsvZ@RX2_i?iS*a6)d3k4I2d77Da$S%Kov1@Kf|JEvj8C#5HN0q-2(z`4)#?+q$(@p2n4Oryl$brBN<rQ*UyZj}~y$nc-oZe0&3P(*mw7;g&b>4eG(uN4-&_R8ocUr|1VHVA5E#IM5EySiwymG^Ak37WIVT;5`5ZHz3g3`Wkl>k#GT^;bYqVo*>q2fLssJ_F)xboHXVFKfvH%;BaJ~aV>sQS<Lp0ZxaYlon4vK|94biV(ZEdryQ$+h)Y?!i<~Y)eh{+Hqm)MTtNEvkN7)-11)1^tu{-jR^X&8+Dd>V#N1#Y-PWUr=6tptZ%plco5@W755FR0v@nQNJ9pM23vaWQ5x$hIlyjG3~tGt98tMlA)_H7Th^`45<t<qt86l0MV_2Xy-!)6t}dJ`kBr~qhkDZ?KmI9OF>hK=~*4!F{NZE{$#WppQSx2ow<;xmm$Q0tknouS~Xi<3)g(fNeNIt;JV`5!`bU4rJ@3uTn|Bz<b$@{qgz-Ne^(w!7nQrBcswhWat-0<5Uu^~LR%__>O+_hwxNJcj7;R$7a?wPv21P%KBt>7OeqH3fmyVe3M+Ak>(Y@aJ1*KBpEM=OVC-vWw?)R4C>hEPN=Zdhht5qZ!%{@j$ZQWjdL#6|1C0re%Wyl?2+SPo3n<O9hwH1IXii=@i9_U`r^Uv(xbh;73+%th5TQ`ZkwXiml{%Zv;QKV9#kx6VTl=glm$Lex{#fG#w8a^7Jw2SYcw40?CrUc7zYS7;Iq{UU9%et0I{zez6w>=OCR4rFXz$P@uC2?Sm%0=G~KR{5nY1f%agLMds-hHQ?ZzJpU=%vaXWe<jqP+e>gD+o=3Hhh|XxL2@jwR!IRu-h<ZR-Rt_$9f=Hw_h{U_MO12B|nh2!cmvDz|7P>mJ?*-UUi&gPc2Fqm<=s7=?6Pm?nLyv=|H|@Y?ul}9>*HG=)Qtl9+Ax*tWSSX_2BTnCu&SSI%3bG~<f!&okZUEFxBT%^AK_KqeDyNBBs22!MpxrTw+&`}BuMof@0%c0Qh6sG~?|E-0*9*lu0@IXf&BFA;ryAFJ;isD&w^4Ax75RkFzF*Dy3n9tsG{$MY!*~1aQkoL=g|llg=G|YD$^khk3=S$W*VTC=ksk~3$(RCJV@m2e7i79cYLg?8l&pB2%+ZjZ6%T(*!>u+vE%7YMRI>y12ASzTbt?4m>9HfK*1zPy*A1Q-XpK2H@Kpf}<xC6Q<Gi1Iy2sd00Fm*MUe-zvFx@nTEdc*)*c|9mGma!N43N+bKrQ3Mg2jNI7Y=~A&W`$h(<kqa8M-%Dd;5C3G(YBRG1M6VPv0nTHp#C-*Jr_gf-V`wh2M<eQ(MW8tITQgmttafnYG<xn?kK3>w0<`hq_sgfO!>1N69%^l(n<Q>`*`diiSh`1)y~!KM4yBbiNgFtvEkjOFx$k>u*s&TR#q%W5`Q|pJPE$k!3s7DIC&1)iayygk<!1xA7^{Hd#{weI!>IXCJ;<7gIgQW0#B@JG_%M@dW;5-kB)<h$sKgw@icS;2;A*-Cg64p6`?e)0US(;*W^^L8+>mfyW4JhhR{rlS=pCwV^plx%eJ9Va08Da+c~M<EI|PK7rBTgYbr=@p1w%H_m(;<4W{knQ`JWEWTGEB}gQ67{l080QM*Ih!{<j$)6)9R818-qN^~z$1g;=K0X%pWn?piTN{Xfh=RjfVVO9ZE>R$;vxs1)<r#AGK*~4H#7H1r`3n#7T&W5gp+_}rUJIOd-ipFw-zvZh-GN~ho&MC4Penw>bFdLi99s9gplAVM0_atz8x|q8kiVVfud&Mq<=nj|!+#D{H3i$764M~4sgPbit%xK2Ie)~&QOU-E@}Nsl4cdaRc-AcbKef>j2>DV~v_YgP2knTIr{lS%2h#srh}T{E*+-KyxerbiuLFr%0MtlxGCbKl3w%$6%@>OOGQ(p#7*_JEU_?}7t_dXzoC%kE+sB`AIm(MFShj~=sOp~|%5-TF_t_kMzH?ooG=%(8V7FOZlwkO~r?2pv{-lL%XJCt7CFW%@n4!35(%)G<8YGo1mvd>G`H;O!@_C`vGi5HMyMv$(9Bbl_mHzYO-qam%=UL=lElbEA*cXNlgua5s8rCU0QIzWzr>Bfrp?a^zt1P{ou~nI(uC|0T)*nWs(=sVB!-!%8ln`};2*4Q(wkS>7(3z`MMNN6mSqlAD{AfBP;_@4qSYKd6)$m)w(H@QW(qDkQyZDQ4y*Q-wg-lw&VpYf130_W$w*oJV$X;`X?GDlv9H)Z1svn$Ej(e6H#LrJwH_vv5D{crl&n3Jz*;>(glg<Szu$f3~Hp^z?SfO|mQ=@~ziOu#%|4)7P3@D_7`dh4Tz@K9}Vw5Abi2#-%fcidD7a9UY>&5UjUNdVKtUE{HY0vAlq@gis$Z;k2_zwbIih*O+;*h&IC!na!Q&2WVPW4rK;Edw4yB7}XaN&h511YBO%b#vbB5(p{B66gaThaQ?90WHCRO!XYbYd4M>W6HC?<i<<6tRGZI9_4E(Q|gr-?92Zb_h(8u4P_=%iM%BI2Q3f{Zr7KBjS=>zAj0w<-CHGwUP^!4BcJAosNfZsl@YB0;zn08GC{z>Ie%Nzz0mRX--oo9v;-+t30gpGx(?Z9?ZUIDp>b47l*bnR8z*in9g&^iythD@Q^Q*mex@nSd75OoN^qr&dnguGm)t7B=IzOy%1zFqfVDQt?S8u|5`lQ!wdFZrK`zFfi05~as{v;gZs=$?GRC}@gHmMX4_hv8s%=1*nR;gt4_#wsvl%7O*-n4rt!>~MR#R2)w&NjirZXuDnhn&)01>T;Wv7x5wB0Wij_?_a4L$mUp8+9jJY#DmFy7pwO^E80e(vm<w8)s%XzIp_9^v+6%BhrqE6cpUPHEb$F~a#oq5xWA_<`XCqb(IXw&@ac#F33fBFy@p430<ZcUgqfK%dGgZHfQO?!fTn#Y$5kPRKtAyi81{HAX7N=PFD9a83;e(WWAnrULKf_%jgmh41(6=`Z?GL<2vlf?ufo(Y#NwN3fJQ$DELd>R>{f{Lt#_^u*C@TSDjY!v(wrDt@t;bF3l?jGd%_qw|@2vUL1vDgl<a>rj*2@{I*if7@sCTc`WhA~*b%;5oAGIMqfayh~;O&^IaPqubQp{H99Jjac?C^uySB!bHSH3H%tA)B5-qOao>Ph0)Gck~njN(3ZB$_oZtedV7jvTb@ygKJ&&Pnpt;aQbh7DuYPb$EOSsbK84&no$IZ%j|n0uzj|4GP6rZppoqf{h0}F!hE>`nPE6eZSZy&_u!dqrh6a9#;*zgrN%Gpgq%G>b~Vh?&Nqm7IvdUc`_T<wzT0%c@IK<b4&rGqaiI)l<hm-2F(HA6Jcx%w7X~;LWlZ9FYsKVIL17?^Gd5e}1YK2_1{Tt;c_8T_4G1Zeqv&qcM$WEUIovGsBodK10cBSxYsMH}pwrW#6$IWLc`dr;s$IDQzg<@2WTZqENl7=0FaQQ~gTghCe*8}3zaWF<!!18nezJgaR$=(A$l|x(kXA<4M?T`E*i0sZ?2Am`Nn1z@HAZnI&3%UP%PkqZI{?w=z+BpHht$<$%<UF7h%gQmHOWF3(pcPRY%+8J(o#MxijdbRfZII)ik15UC>N)!q~1>j=K_i^xJ)#Gm>te+Z;+||0w(46dh=tYh@O0<71%*z(aaoHw5v)+gf3f)!j_L6KBTykFcu<HLK#*JC{i0_@t1AH--N25^yu2813+iN^u1Dlf6_1P78#V0+uJcO_Oo8)0)XYcWj}*0B68E?mIKsUm)DM(WA?_~Yxy!^p1&B~W_6ebkbpV}2oRA55*>g^%XzV`g-C5?u;xC|qcqb4O%z=~Qt2^WMa<*+AyZlT$+TY%Cqb$Od)SmzN4}vwS0qnvnxsWXf6m2A9AWtZAC()W0jQo<yn?;hEu;_|6m1zW*Q)jU<HDIj36-H<5U}|@d~;TLpzc=QF?UYN%lC9$n(x+cRyPduKoR}Tu_D%G>j?se8rk~W7ACKyS3Lc2xcQ=?8yimSmC4*{MQWoV<*Z7sh-s#gAQ)ljF`jBfy?7ZoVzq-%;EHT=i1YL??bs(lmGsnn1m+FZKt8GH#0H~%A$SkxU`<hjwJQ{S9#p;B=|!#FHZ|^-Jm*XslJf{^781;3zOKGX)ByJ9E)vT;L1e1s#0mNnfG2fIs%iejYv$-BR7%$eH;2ob)r|+&f(fVhxd}$^k|p7wAyCE9cBT$ehuHAoz#mUoHC}d>*gUgBkirH=`Ml5W4Ak>><EWIDl+1_yxsz|r4ZB}|<}xsMEpRLG`WmIS@%nU~qIqb!t<8W84y*YWrv8LO*C=R%NH8X4U_E|pHClpIp`H%*4-UVYb^4kGDxeIZmtdIaQtAsWrtT^7qf+CW<3?kD3$B>4jV%toTI&dL;qs36Np|%vWfNbS?6RI}fJW0~Xuoq~(F*|u_R8r80O9)~1=8e&1a^v4h_iZ1V6z4v_EA>0+IEsOwZ{^@1?^s|3}S?j<(#7oDIJ)Olz)?yt5qQ~gEzH}G}z$JciFN;(Vci>U8<Gv4lX80Z!IQaCwfdF%BJ+n=>=Kgab<e^eXZ%;H(|t=+p)OQN&*c<<rMBOwBy-jh4?9ShfFP_@y#=hH2FuHgbKPa;#$jOv7OKx%xGIew|vnG+G<!3rC>sqfV9SAcft@1EkVOaz+p&F3&SSfmIg%22~Lk^gje-CKh$<Lv!pBcN8T6DNvOBlM0T`E9m>Jy(%(H7bsc!dkv{6nnkx<}s<@Hh+ag2*2k+Ya84>~9e@lP!StdPNP|yYnOx&G`?y?$zND{=|i1n*q)}AblP~%L4&u>!}q|P_p*K9^`0?uk);jbQOGsiwfFZ#1Sx!|#AEzPE&H7R|XFxavJA$Gh-=9Ww6Jf{7JrqFWJ_0Ah{IROrG+=zI9_HJG}T^3s6C14wI5?kwt2EWQDFgWOni_F8zD;x2zc_FAkXv)6~3Cat>H;kcNv*%COs-de;_IDqNlpwEM^fm#>(##lAU5!`ys0sd^>4f{(L0rOi5vi#e{X__rW0-aMK^zpF4{zd<B#a+YZVZ<bGX_cHFYu?d1j){ASHta6r%<nYczUN&Egha8Q&?4#=5b`4`cstbeZaDU^I-pehW(_Fw(9#~{DlD|2rPBQEi}!n;kF@kK~Dq>`$9eTC){01c<Ct$Cu6y@w-Z$yb_djPX*pJb1w#Q-VQZY_fXc_M<WHCo7VBAl8;rvn56wZpumE5VxYme(DIEDK*I{nBP6z!zY88`Jt^lmF;59sa%B)(>y{J4Auq<V%<u_65j`N%DJz@iVH3Br!3S^L=Z^SZBwAGK@Hem8X&}W*?dYs3j1dyP|=pbf#!S*%mdT9}7FIwoTW;5>xa_-!tf<<>V0WHqD$3)yvt<|6Zk8}vt9l*%8tGXjtV{rF8R%jPMJ3B2I`0-?f8XFd~I=~VxE(uf;0YDv^l(QXKR7Xo4rq7S;DpBTt|G<2J9Tba#i9u2S(ng`)7&468J=6;qe830s0wnBUoGGOZxnR~KMG*ipRN4F1tzAGw;VjE$3IPz?Ou}Son9kq=RLBJ!M>lW0`Co$bT1dV};WlzRec5iZEKUwpCbPf;-N}&AJG|s`pM+Ensw+4)p%h#g6``A)9>o!NSCbp;_)ZlFLV#1uSIVDwcw+|o@~RfiL-)g-231t|MmMxV1U}~D1MvqEwIM`<RVfIU={FH!W!GLv-hn@?>OSphP!a$|=2Gk1XuK=0Mr|+5(VA<5z19&VryZlfL}zR_S`$Q=;s682?%JW)150@yZx5jIRV8-txzPhzKrrthZ{z@84XXnjiyzK9gxAVDrp50U?bE|(KC~f=Q+Uq#?wuU^Eg0VFx>E*DW75J<#X?x*(|+W@E5ie14XGMPz@STUJ`E{|{`0HAzT<36(S~KTx5$pM!E}3t5lO@0N#x^zoz{(pdEX=;aUNzE;=GzRPP-x|MZl(~Gyin4IRF<-?*sNEN+);`KY;#h0>RK|)9lL`v2Zwe7bD3~YMo;Pq)3##P3NDio5AzrkM7!LBS<`n5U_T(Sp;I#-P0S;46lhM6^@QZ3`Ce+c9S0U_^UUZnPvQQFl@0MAt}#Oz7UY|8E4(&9)#5D3=!4FGaG0|-7wAk<RH*|`<$b8e5_=+MF7Ts?agBbXJ;_^qy|%sGVal|{d}o!?kd{{lHKllqD3`KQT+K|QN|ZmNZGEY2UBj}?LRMfn863BH6~54)LYNBt)zz1E7uyBt4baLQ++&aFsmI#Bloc^R37)_*Nbx<O-LUMU_d5BMFX&}XMnW^+c@#~&+#1j*(YMG{<>g^k~1Qr{l%F>5O4!Yn?0xKdoEn3Doszfrfq^Ja?1C6^+o%(>b1HgiB+^;goJxAZ?m9<iq8H?6_7g6^kh1prmpeY!9M<*hpP{@vfwyvd66JG!iP~{i^glc^vj;05M2F;2#}=_p%^MY<KUcb8#$Viwi47tQ@|FwKoRS66r;><<6GDYg}dwR5gZ`*Qoc%PBe6SGJ_QN4WKVJYlQS8r0VZ^+rhsXOsGM;qvUO%xfX+c~ml2m;HDjoun5CfLLa7BXfMBW~3M>t@Hq4T+kHx%WWS;_c7sS@1CZ*VibDKd8z&K=D>$uL2ESx;LBZ5yj1Tj0<v5#fPQzIQmnq7nfVqzBJ^>pduBy8iS0U`V@i3UJm=uQsvwEa;xgw|Lb5Nmn77HNXM96Nogb&9ys?qfB1Z-)wy#F}7?V8KZv&+l39d!@hJIGzHw>0r-nph+&1vxmT~3)7c*pO~R3HB{jfA2i^)T&UT6PRXJ2eKRmV*PhmgSQS_iC?9e*&Kzs%LWXzg8>dhl{3vtXhh<^QZIS1T-`RIcl9YZ@fM_O200iau@u@nWs3D)uf9>s;?xAqz527#Vpa2NKh=C5yxz%-XMjcqoXNl)bFKo-hz&;o&L*h|A^y{Z%isO(d>rqVvQtQ5EL6$)t+w)qmha^TKAj^)kgMswm>PIj(ip27IObi=CP#C}&1GCgM$$ObO^>>+F@(Z3Al5&0Dew6`w8m%H>(x6l@F%N%|om}d<D&6S-g}*JMZtEF^A>=Lr@>0H|k0%O>xxbbSaNGvz4%_n^gi*&Ki8v^vc<3mJ)m3INr(tT&jF~Q0XxS`m*+pt?^M8%R1K2pj#r_ow8(fcweh2)f!(xmfo(%9FZ4FFY#DRi2T>>#i_sl&5u>zSz;b<|T5G7Hw{#V}-KgiS78XRWw6gO#@XnMVxSw+Rd(NUo-xH8}w>l!u#g+*bz`c!JAwtDDgZnDQ&h^u87>|wc?l$~5)-Hd6qL{BUmh0-fb?nYO@5Rmzx&?)=2UwzAv;l+Z5GF3?Kk*hc15qmtuLr5)e+ynGN*1QsK)9Kvsi6A7295QCX^g7@HeKhp07vxs*iTv*0xEV%aLu)x~?c|3o2>@mIgaC0Gs(Tx%;8l<v$@IZ(f<BZ?>w^Q|%z7<XN)!FRaW2(0->kL_lLS6cKL^IFeqF#-b1&KRiPX@w`B`y$G2{htqlkp=5cT(79l!0Mr@!8n^0`?ZEPLm*T{pIB=)pA8P>8^9$VO@Vh(%oBt{tKn0YfRrjIXyV?)fWx($Efo3G@})zWkn}lA~uN%pSQCvd0v)0ye)hH>3ogFw_I3-dw+I{r+i)Bv{BZ{sdZMGtf)P1qD6&qK~niWFUAjEHrl+k_!z|A9w4MVB4mVuPWwN6d@^1fKvRv4af@=(g$Vj`5hXXm)M)a5S@pt;^YJ-T9G^CI*U1wW)L^KHfRkM5n`TPg18TugJdbCdtsN27{>+<?ZNZM$&o<#57JO$>HpuA_ogRVET55+h6G&_xfQV0C59EN!?~MmV0wKF#oQ5Zqq+1(7ln;FKz|zNpM>YmKPdjYv;s^-X>a!+12y57HE29G!96sTU3nqG>B9<PA#TLQ!_CKo+mb4D5?IiTo5`<fSdXme4^OrqiOE3wOb>AXQ5#0I)I`fc*4p(gI}S_Qrp;GpHPNyUSd0^buvdM>=^hLqd84!vdQi3WY0u5_tJ|$n!<=slKZP7MMw#v)nGf7rsADucC=K|?rOFkpkA743K^G$&5{KTi(~L&N-9k+em>Y^Zd8~D%O+a2;ij~z^pvUr3tpb{_)ZYbu0b^7q#oYOlUiZavL;xvOYP`)@9A%JX)49mc>H5h`R*C)fm&;m9w>wU(TI+9|<~!kM4^b+TytQXiO6BYz+2!?!rr8s3TS$fcr->xOFtINvjE=`sSv!Ih%q&mEgjA~Z3n3By(8};C_qbX!3+m-XcGK!G28>hT_DPA*K;?vJBM}X4Jw8kEaUIo4eK)@F-CdYVNp@eeVbnZA7H;qXG~FaKUpDYme!D)aj}?K~FWezJyZV2`7?`UFg+FDBT>Y?zh!Jnl3cz!sB|o?j2b{Z){ufD#_`Oum=a6R=U@=Cm>~NkO>5I(a0}dq0f(3}6$k{=hdJS}#aQ_Dy)|ar`FTsFjhvg4%=zWax#JxEmBC2Nuca}u(61A`%CuQ&xj!LkVX?P58LFHgHF(k?2OIKx`7pQeSi^Z0{isZ@NR+GGAZ*+f^@eB<)_umG;o2r3_cfD3wMan{iRIfykRXpL`iY;bNNRa|dYU_MhQv6Osn6L}lQVCZ>$N<Z{66Os{6Y1SeVE{5;Wqg>W$+d~izzkuI{Wn@s^Z@@TCJlneF(n}^8f2=`Bh`xlA|OvJju;dXeOu?ham;h||F0Y#otJ@dK=evURqA~h@a5KrSuKaP;!(dzDfl|Q3Z<i!H|Z!~In-Zb{2pG8;B40&u%J=%?-dYs%8)!Yt0TW0aV+%px8bG;T)D@m2Bs02t%6)tP$c`O$J7!}nF<Hq$tn|BxKb)?yl<?#ygVxN8qp}7pw+C!OhE%A7<>gQjBWjxq1W$9w#B1>Crf|;c1!}O3DC)UP&9baMM(aA27?kL9<Dcs8`o^>o?Rd46G)uJRwXV4;m-%3$!iWd-k_MtoC%54>6=A0wB2t$zi7rEHnytBYz#_{7rk(kxz1_F_Bjv2xZt(BzM<dA^p{=8`a^0Ze2S4Kad;kuLN8&0$svIo4DIxKnoQowk;7pI|9H|Z58cp9V%c&L!;QzK&`ASlB!x^botjkUa7SqTc)?DMzGXd@pmlXvxT@Vl_r*2InR@Jd0VsIYGD$ML0&^9#gQn<Qu_>UIE`~MUKU*a3rh*(86Q~(MUY19kSoVR2a#qOxxDP#rj%qO^IE6<vd8)~-MeL%+)h7LhP>h@x?m2?Yes=eU0K)jul$%df5%|C)D+*ZguIds@Eq!NqSLiKuRAfeH6^qky7*y|GyPVzBzQ5pS0Yd7ak&c@0`IWn7?{%k4{zMU2AhEO?x(v&K(&@Y>kMaXxbxll=KybUuHvP_pNx=tUtgJZ!4yYhkU(cd0rJ!GFH#ln*xnNYDQ@NKRfBd5ByMRT9;y^m891@L_MJM4dxlLy`6Qxm1OlesTimNlgW=E?5-|D}Yg^cEX<y)CmJM)RsqTRQ;9Y%sZ&1@QAPzDbL-we?D5VJ*8(E5o$qG7%`C?3uY(6+>4PfJ!C8Xw{dy40M5Zun1faHVvps7t`t1SNq4fj@#V&y|#YT3scg6mY0}PO>IWZWxv3Z6>*%XEsNHUp=HWZ2n}5Y8ey3cCNKNO`C*A_Dx}=Zis4Q6p&iM>kc(!XYVR@Luxk<23hC@TCiN8atwLJ8-MDnx?5?fUgF06D8*r-gxn-A8sWGp?pPAzEsF;A%HTvp51q@xLBI~{=|Wg45tu}Ui~C2(3aP>O+YUFdZ-1ktMVbw7kCX=jQMXFuO46Jo8;A*c;Bag>+Crq&#sL`pqk$q}jpLaahboagGJX1)rx{c%s5NJ?av%Y$S9KiPZ3sh^&MBsiz_R$;Qtw(c-WSh}*4iqklYg%ZbDd4$Gou+iu@Id3%CiKws1ZG;`=F8*YtQ1-Fd{G^gOg6SzX=6D@($6J1`Tt8B?K)?@g_cAbB6}ORKYjRF{F`dT*1YTf7b{49yOEq9UoH2(&)6j-bw47^awK4T|ifbEQu>A1h1i#!zGPJRKen})b+_$`dO4)BTFW5oJ2@!cm6k_(U-o9TPe3m7#9NFMIb=ehrWHJtnh@q*x*LO{DKz~1g_i8V&~#xID9)fIRYx};%?80%W&KMKG4uCL`%w%1rHH+P_!S-CM3VdJ-Q=KL?*jL6Pm-(^Q^<$%W;XkbCSqtU2L9QNfiB;H6+$Oy8_Ghhf$3o=h}lUbBeD!JfjZINngI(>9R5nfrGkc2gicDbhGL`fk!8;QIk~E#jkh2Y#9VkL>bxK_|-7?Y5!u{(6`yfW~iX6C67|3+mlqStJkzxNsSHIeV|8&2*(>uFhQ1RuI9Y2g|O6VdS4-#K4%(%On7kvf7r#jJ0P)K<U2=rv{Y2r4YkVhr0F!kg`bB)X?%4yqnah13bYF)y6X(UknpP%R%Kzg%D3G_AhctF4XaRUfhcBx+yGgp=nA-!h7AukqyJ@x9F!({a4T>pP#G;X>c)$>4cpo{AgPL<Fdp;g?$pc1-Y?NgjfBGLm(3!$WYa>%!^4Oi&ZWgEil!7Zgi?fqJDMH5IFoQ;)2VZ>zaPXyZ_kt&vulz;7KQB%ipE0UDi)}aR@@D8CJLRx;D|^aIRZ`cK`<RUUJ--*3s?t-&c7-qIE&ijAGLV{c!vN764`;~vn%Dm!RAa|GX^}BPIiGBH3+ofUC&!qop(gEWPAWHr)_*pSsXLISvB_VK>=%l8uP{iBd&l(O|4dA6|ut(sD9u7hLx^S6fCpqD>zxid%XfhSARRzgr%eYC_FS7W7cJqZ>s5Tm8JXkQkuOuA8#@V-b6%11Q8W-``$i-XvS=v$6L)bVY?~HrrW@4?7+x|)t49qNE&cDwg8$cqZ#o*p1M>Jl^umVY)wxe&LVUFqfsPtM>=ZVz(}WQk+u}_$^yZuDb`d>YTGe*#xo2<sqO=#SZsPO8W2h;ocPg{%KSzYnes7Z@NTE2SeeW{e>bTIIeBRemXiD=x}!iai$Ac}{^!jA)jzkC2GODdFl1^dnAK)U>S~Cs8eO^YaHmk_G9rV*1_5Fa2Fbrq0VXkI3iMb58iB71dlQx8Bw-Cv5uLVhf0=y&T0&a3h}-D4A+(_!D)?EOM&xWrB2_G#eWd@J6ni-BJ4inT!5?yzhPSoXk|Dz+*?l?r0BAQft5v4ID=azEI;ev>>(*rNCR7*X2oSN=SXPiHM+q!^q|?XzA$qR)5ZcS>w-id;{M6%D4j5*iLYwuMni9AQN;*F<Q#hZZVFB8s|E$|Q=8I`#ED{__Skr^&FX%OS-M?&Y-K&FLI`aNYPG1n=2^ZXaqpHk;L{gs?sn|!QVgQ@p6!_3b`%85*ISVk}K!W8!`F+X11ibU_fE+SbpIY=0-#e{B3W3Mshmoqz^xpFzme&Sr;R<w=4|tpOiYk;Z$-S$u{7%SK5usw*9#Xo+c5>FEO;X7d=0V(NaK$(8Q#?6E=l!OaMh9sr>U98UL!s}u0UC0*+th=c4F=wJ-?sS$A=grSqbP?(<lc}01bH@@@+}|23PXsSb{h&JxHYul9$bix&cNOm^Nhtdd!#n73cOm*{|*pS@^!<6_te5l+t91@S2(@rI2+tzl#?&0tNn()5f+^eK@mL)X3pD+>#XjSbS#W%K+4+cqe{N&l&;!#maa01K&ik8n^uU6Nc*&?iLUIOi5T1z0Puc@BF51PPN9Gr&6sAp@ug8KmXhoovstZcpvb^rNn(>c2|)GWdl8xp;VJ~C&e&_qmJcdIlLILZ+>&;cbfM;3LoNixN2Rr$I$WkQjPZkiFVPYNJ(RH_-v5vMvc_ue-lV?U9o7I<rEzWcNU!GpxYu6C?tqqynJ!r<pH>pvAvqObsukiOB!l!#$VRb}!skJX?;1M-fh#(oT$11qmFvMXazEXxZ8TSz1XYt$j!i@y<dLM9^;_@YAxcP^bFlnQU#Ur+^IH!-$&x+{jm~XJBDWI;RRf+Jo<Ke9vIanv5U|11yayP^H|e^nKo%qe4ht|Pfq(Qh)#IWxP3f-|HHVhHBUXmNnEL|{M<7C#e!VEoqo<l18{5|%GhL^j;W5eWJ@<6p3Ec5;iz@rkLNP?X(hzgG_P>Kc#J3T2)X$bp4$OK+5ute~<PJyYl-A7W|895_nqkx}$VGUaExjPgSsUP9o7SSV9D3)RDbjq>LzTAFV&7h82m0dKiySDqN|f?S`FH$DN&7CU5|8Ja-FH#FiqO_anf?**^GZ#d0C_vb%bHwq2)l>5MBd+Z-%Va9NaL-#X2KGpbH{$;ODx>|3RGUB6<pxvayY$cT)L`Uk3rNPX6Lv;ffo`RT>hZ!W6@81%b-*GxUH!6C$@|Z17k35C5S4Rl+1tpEc$H>svfNR@dKYvzPl9?5F`D+x{alMK5fQonOO$~oOpd&X+##hHFB-!e1^#XxiZg&G8*T)3BiVd==;(+Pf?h+Y?IMy_dYR0SJIt@Nsy8s%)W#OdTdOy{XPJ8lw-Tq^y+?3jKY{iqhG6f<6yt$&i_<7cGWzHk#gc;BHKa6Zt&g*O~3PCEC3eka-q@7DS!Cjt&|*d<<l$>gRJ2E;O%@RZ}Zyfoj|EkvIWq$$V4Y$LyU5c0qs0gh8jAT@Lr=qUo1v8uiE-3XhYak+IrsE1kE^<CRq@suBjs|{y#8|E7+NVpGAB$MTq<m8^Lkfc<TEY@sW!=_Gv?i60XyE2Jri)#RtkfGk*+dJi=@d#F!0FGX#Q6#_iLMlHKEOZ1x;dYX*?m!P4|`XXBv=W~)C_-Ck;ffY8X1VrA<}t7@*?w&{OiQ}3N2H_L8cF2@g7o`9xeoPbL_Z?T~T2p?t|Wh+-_YOqso!SAb0r$BMa9hsED|EWKg`*Te`wBo~<LOFW>d&EL;0dJw{4F4d(2~)7IJCuf)!B%n)OV|kR-i~MHV1<FMQw_xba5-MJ+19DVHp>WME<Wl`#Sutxj(7^51PxwmBaGilJw@WfAV@LM1N$`2AS3C-$qI9jCB08!P@GQrWbR&cD+!y|_7i4D8m{dv9^4(MCEgAgOI{$6>67PZ5aUktnfHY&_1tPI1x@{(tM7=SW3!i1FU^-+2sA0bPj}Qf7E{3a7uhAGJvF7X!J-2OT;3tHP1T{sg@l`d)`+MsITXuJ@It|OnV@RKa%&Wy<*8*n+G|13Jhsczm3u-|eknrb!j}hKwHk&vyecCbZ(bn-Bb9WxZKz;`qGPbpl@^(VOw_@|N<ixCGATK~N2wT44Xe(>RW4FXL8c@uiKF^MFr>{$src9C{KcGR%U}IlVQ>kw+S*Vq{II$gnb(EHSa?QDo0=Yg$*lu=2S%INGno}Nmc9`>8CY}pSMK+)7aJ^*mi}-CXjR+Ago;0_Q@r)41HGh%3}h?90<udo?^3k&qN>R#)|md~6$7UHwE;-2uMG$aF$2$M2zeH2D7(zumitOVQ|s*MdB{jPDVjxpJt&YE$Cc+2wsuIoZhCG?%i+P++gE&v12DBl@N)9R5(?9RsIiC@`B(144-tpa?2#fQNEa^`T0O@h(vpUs6Kt}fQK!rGOFr&P-|I9W`R6E-19qH)Lfld-P!q}n#HjQ$J>x}`7~EPtAU#Yg6r?D`X|Q6M`#^+gh@ei6Cqt82FT@g9e~)m&|3-Mn;}v2NZL)Vg`c3s<df=s%ouFaLd@7$G)SqPis70<zh?*(Z!T);W97m<Iv05hN3o7Ctpfi}Asd)zx#l^Jc2)j0MehiLfgfV5dK^hGgU4idz+2VXZTpD#?n~-%RLMZLa!DI&=hR{hl#N5oXkE952{T(@j)2fHUKMRB;=NNiih~q7A_k%E>EKBfBu`wXI(S?K`3Tb1#pQVt!|6cT(hCYit60GrumIxuWF%gumnEO&@@!|Xr!B<ez>9d26b8Oc&EjNq4!qTu27u*p(VY}-T2K`2ep6Z9BZ>YSQZdK-x#nd4#FH+N_bOlF~Z)Nq|*sCKHFUz~iI|3-U;ajG;fV`l@yb`nFKGxZTX9?jtPS_kX6v5o7;!mI|Hqz>k&Kso7Y7QoeM3=bgU!wmOyYwFG#v>s!Z5wgG4YA<ele+)0hnlM2GD+uGYb#!e?FxeBi-tdb=A9pfaw@RH?TReaqWPg9bObjRt_yh|FdUK5!xa!IigFKintaFV3=$kIuf9(kM{cp;v9IeWnYIF+PAK)PkeWC`Izci7@)PuF-O)Z&RIml-!=T&G_NAn$>lq5;3+Kn`y=)KMfgMiRC?LdsY`|KC@9!W|%yj04d*C%MGq1X`J9Ga{IUTU=-_e8#tix1d@6l618sY5gzF8&dTC(#1n@Y9Hi3AZq&bZuJX8{dZ<pk=(INaRa4jX-R1|&4FraHDB(V^&z;(v<#uR#C>Nf(O|2a*x2aLGk)$R$B1){$Aa(Bb1bNmb;;tB11)Hp?p4m9m+b7DI5^Md-4B$zjkn5Ldu)r2*PlZ&R?jKo7Rc^FCs;0;?~hw;EbzS6dD!{Bmoybqt5NTDN5Z_@_st(oVMJ_BKVo>V(@=bf*<W6__nFLXaLe|M5R}&#t=0jEeqcWy5G-v&ixuZ1$#Fk<MSzS+O#4C55qldS)7nhUC<`cSv7AHIlaC9fvoom(xRKpuQ18wU1TVC>|Mdw~@XkiO77O2(~i=KnS_Gi4P~F+8?9sdV~1SnnfgSF+DQYG2GnMOniKS;8-(zby-JO7z|>C6KLLGlMjMNZOj89x(CB~e#=1-ADcP=si-LY(SIN3xGU$Yq46PH2uxAxs5GWxRQ_@vzoy%WT-TE=X-qA0ic+r^PTYm0Ja@aIF3SBsb$<<rLi^66);!<2LHkmIi0CVHwQ9hyB<U`fby{_w2^Kov^X-#cTW&+biXo<P&m`(b2eO);d~{)HXR0bYZ(x#~$M6o|w87jESf1K}Yx6s>n5^G^LSA#2Lt%r$Be=*&^D=RS33O&C(0UjnW^(Gp9$va@Jk?^|#_5~jDGE#p<PLt*?3TX)Fk0Y;veq_~k((mVDaUcg9OL)JjINR7F<il{(jcNWZF2!s)(4hHTHsD+IQnF!-!y@aFii-^ujJ?LzPBd<hx8vTjw9Wwz-#@kwZqxP70Qx>0~@2@U{s<(YI^Zr@wfk;Nsljo@)6-6ffNY<tfWsz#P_hFJP8tL)+VzKreiSznj?e_xn9HYX(26zX@)CfqT)loh_}l!k~*E+U2nV*6Tt``sadBSxuakIZ^;no^v`NvUA-?8J@(=Btz_?yh2`@T11qJS0o`#kld-P`X+AyvJ6)SuX|UC-5&B;<*3h=vkff6S@<d;d{RGajDzR843)0VET`jtTBQgKLn#pRNhG}vVox%~-S0JCJJy%a62--22fQQxemuYhz#a&TLCwGIMW?QZ87?|*R_lf=j3g%VNli0Fw{{kr{k6e?(<W5eET}ItVz+%zULmv9t$G~${hVF@M#V5f=Mk9g)IG5(kM74NN-!`{uD{|KkZ2vw|wpb-*HK{L2q%V3izf}oio^uo+RGCuH!Gak#fC8y_lG6YNXd-G5Ywhxo<$j?=caQBjlokIHodG5;E89wm7W;wYOG)ul_W5BNH$#F<P|EI-`EFX~g4tUVa=dvYW$tj(HAi{EP3y#k{_JL;f5RcJMKG;cjvYsL_*EMfs5gGZX<)zxqnBqGHwomIA=tM3lc>YDWa6v*z(|2E#V1u(fNHxOKk>@Vtwc|7A!JwH7|tr3NS*}5V5tULC+oV!^JUidKdISh?}$$5Q!`7Cby@1yx&h^0eG5i9&AQ^rqzdmFaT}zp0WzNbUxJfQyF06|_E1lrrW|YWjDp6IAody@BLR6PvHFrhM8~_?IJD^E%IGRzR53Z(Pbt@e7RP(qF$zDPF#r-|r3p7C$rihSDCaHU-}{fX>J$^6dj_B#;{fQc3YW|V59eFJ<3tk=y@+y}`fY|*wi1LFW>mV7feZ!q|AxB%fVlrbgdielPTc<2TtSApOl4hOAOh+q0Ml`Cf~oXuQ9M(S0Y|?ZyFgXMtPi50JGX{3e`2T?X7Z~7lv^M5FM1{6N-#4w3Un@XOMu5vHVC3?=Q9QBR>Ht|q$KV{{{3e6ljr^FJNnV-aZRKUh>Lj&B(`PtmbU#j1hwiYp^lXbC_R~S%K;N&Dqzp+9(D`!Lib{s^vD@wn0!w(g>dj*)xKQaPsxM<BY?opOZIbe+JN|6YE`S^h9%041`VxNx6H-Ulc6voDZ{{<lUmDAwnoVB46wcLhS}iu%t8GsA~wCR^q|Wl#wgkLG>tZ!dSO}ZQcXvE$0l}vTs_u?ays%$@R$p5#^8jNz*C}NVV;H}7cQ@yHE^vDy!xv?syQ&LZB0G4N)E(e5ekC6PAo@Dzl2_%t+`8!em3sR*Fc8mfb!OcrK;5!iGG%kdZ~cAzI(w9U;{h?bLN%`?e$<6hS@W{cBkZhH(o9wu(Sk6j=$C}fX2^Y%5!rpnGSg}f-Y&LuyDeyo;D+-OMo_$?x_dKROP!}k~UjAYefr`aRvf!thUNMB*oSxv(6U~*15Db-fbSGjPll2O)-Nrk%MzUj&HVuevYPOVZlH-Fv5uo^yNZQsAXi7YZ8pW!gi;U{W&ZJO()GO{^p8Jl0zGVG6=Myk|2U=IDSe-C!wwSUy&foCsQI_L@zT7H$5{3Au|+u>H)>-yV8b?$O1ctpiveK|5=ono}lAf+T!Z+Qy{fiH_Zv^`iC{7K=5LH06U;s6d*weZFaAVr9#EXVvL^4`T?WEFm-_<u*@Wie7m6~hBgYT9+jO!!2O|99U#TbU;%XcuNNt)73f3JQ6G32#RRMUspIYL<~4(e#%?8!f3oP9=vY(hwGFBsa{%ss4<CFCs*ig?YjF-ogyp;K2?6aDnA#52Y}F~M|7TR!rU=8E=S|)yz=vv?G~Hb?wu$Un19ASRev=t&M4`oKmJ}CoJA^Y3KRsAUjDgLb-R1#@2CAb~={$rSuG5^c1EL^Z{+MO#`Y3;*OmQAv0aJLWdOoi+LwL%$gE|Qz8yAQ4wxRh+Tmpe61|S2QzHF2AL&nNzLx;L7{g;t<7B5hq<!4vx$pRpsYAd2>;%3QY<ZBU<eYOvk-_OQtce{C@RG`?Lo8w_OHygCSkjS|JStYJyk3kI{5naN#f-C=S_^q7u;EU7n_YcmzID}b(^ySwB5Xb{taOokQ0Lw7on8tYjK8vkBH+>ipL2MoHxTs@%W31WlgPDFp35pQC7i%(fA`u-5rv4`7RQL9ZhOzcUQXB$-2h^o0%n!$3Itk}X1s)R@d1flRuG%n6hwuwr>B)?Lu6BWQ6n(E&ijo69!s5CkN&N}DPC`cAL#F&`^0K=mtFns7GcswIirkc2gxpN>#nPv@X^xNoO-3YjInJ9aXzc>lGr1SF8!zlINsRW!lh_XR;ERAk??m9*E*qwu*F<^ZEy)5IRjG`Nqhw*oG+Fa=F@-&6PK2WfFBBk@F;62JOpyO06;VTfUcQA>Y6(OSCOyeiX|t*^l{>LH*k(qblpt>~`WQjW9;qnWUQ|g+5}M9*^aII=50NoJ$e>l^<l_Gg98@0p3-!2G4~^p(Xz#(a$^(VOcm&`MsR>SB%MX}ZMPkq;sgXg$a6$0ag2Y0#gM|wp(aUkrripdz8l*pTng<aidXk>Wp|BRA?9(FSHVeT;A6V74TBl_4RqRALxE0ZyuaC9K^U^U(UH5~3+F9R!jlPZUHFK2h|4UH(n|v>=zUs8=LcYg*!(2Mbbs~+Ot|$mFoL~t5dM2w1*3J<Zz+BzcgRq*DFB<q_1F#j<OJOm2_x>sC5=6qWrzXcCpy3yg9j9jHKbmcZTUa%Q=M%>0ltNs+*)0sRe(7u(>4_7v1a$G!bD5}Ig|V9@U0#9~b_W~~gB3K_tuG&&Fc0?|oz_(LnquI=aeDvG*u)idye$leS=z+_KoEi__FUXT?-LLuvhGTHLYLMTFDy<yok?pEVnAa0F8jrA=_Q;K<=R)1$(pe{pIZ!54`Uyev1SwUn@#+ynWZFSD6t9SEMwZDL|VqS*$_`)8_lV0c|-P5FgfGQ)A6bY4)f|9RyOxJf<b{mfCDUr_w=95qR1~N`K&vS8l*Y&qfp+yYvGuSgiE%hdpz#9oi{GH98Gk20%5uf>a}Bk|Mlz7d)V$%3_)h)$srXMb85lXV~~OG@TL|Ye^o1%@fM*37NK}k1Z+3#EAWyK(+sdh^BWnTW@H0~Tyzrg@Qru?SzceyRdyc<@*|Z>z`Lfy(!_BNmiZXskHexc+zM}B9nXSG3R6BQm0u4VRV-eNo|Tp~;9fR{gfW85SND!<%7u#CWxCdE8Vg*g!DbCKb8A@d3Q-08%6K8Df)akAMZCl8Kb3AxW8gSoDl9ErOvM`eEjreQAbVW#cet!6Wd_bH5+m$8dHnvKT_VW<Q9XMP6=^+8?={4D*MPZ1B@(fC^NA<O4FGbphNZfZ3Ch`QWlk3W|5RAW8iABMlS`yJ9xWu@keZs~4<zwyK`Z{KgUT`R?lV(%bgvH1=QV)Dtkhx+gs51<=f$|M$o<iK2`NaHS--*`Ir;S0m&*7+m|jJI7Dmxo<r|kQQ+4<Zi(qpFP({?CY=Kk=u1k%>Sp5md%%H5Tg3wA`gdHX2tLjj@pGpmRMMgh^NF)x>Ji5iCXo*v)GEkIY&#@vn0=L)*YJ?SVvCBC1R55pL5B^XQGcwkbG>fu?N0M%m3Age!GKqOPktICzo{P;jqbzFLo9+0;PvM%OZQZ_OWRNTq<?iN-WQB=`7p)NFQ*n)CiqLgYP|ArWomY^k()>{azMe?AlOMWFf**p@+X)WvPB>r>Fg4Vf@<O)E9-O>;vC8cZsCGxu`|dA0yfwmsXfW7I2~F>L)#YR@81xX!)j=mA+%pG?F9ymy)7J2T`(I!}3eaDA11K>RlHMVyk@A>1@ku>$rS2Pa;x+(Npx;1yvIjtbTICYT1qJ(Wz;z|$XvO|2=r7Y5Ng>?iut#|c<R1|^2zOi2Od=x>RNUisP*K~_XTcLgPNX5oI~Fw)=<sdHd5yw&dj!$(ou2{F=~IrGVSqnbq|W}wn(F$o%@WvnM)143e2xj;i;|!{n9xbRJ>X0(B?~TZKr(@Og9zz^5bkmZ1l(2RZ{>&iFNZB~#b<qZ9H*IEbU#j2Y-o;yp3g5X=o(_3G3k<TJv9vnIXu&OkSt}P+hAr8iD<wj<+?q#a8B1kSh`*^Fkaq&fzNc#IspyhPkBdh2^AhX-l>2kpt8QHiT)=b)yB+3l7>@|>CqL}V|p?Jp$}TRnebOS(Ft%{eYDWkdLG2=)U#qZhW$D%6DEO-!d?-_*xn>7b*F}QjUjqzO@7ke=tgl2(Uq!<d-K9k6sLI?j6>I_{QE3<`wJkc1jOQ+^huOx34qFDN0{zeRT<}_&C6Ujn(1Uv+ktjVl`X*m!{R|MWZMd~d2eEm94iiMzXLb-r0rf=C__HHYeOxzH*oDUubt_{)q|%msI&5DoDkEYFF+n5s<huG3p&zaPMZg9gtNxC%*0aO?;jX8BEHc_Hw}shT}!$z{al%T#Ev{)PvcU+>7aD$UqQpe)CsmE7AZ*D>!Q%gFn2M93rKgz4MaCYLxh@!@Asxt{??KYz>%e>+{geZ4q#-3u7WBvMnmsh$e>GlXix9qc_4;+R`hHEmV_$Ow&Ro_X1g2i8k$Mbo+v`Cl8bc~&|Yb@&G0X@v7@|w7JW6h{VM8>=JpCO*Pq<;Lx<szB<73ft~_h4tizv$qS>&WV`t?5$jaj?j>vprAQby<+uW`PGHOKdi9V0NvpCKn41&2sQIR>f6XtVK=;2Z0P3D#R!6@|j!)vaQ8QBDO0$_eP)h01>#_ExjRY*el5X>qWJ0`~YOi^{We}nH*W#^<p$Y~3|2puX-wArW~qMXqVW_Z}P%xx>G-m3V2v(x@H3U9JeYV}rLvSMXpAFQQxn^W=kIjAOlLbH(Nao4@m(XobdIf1{Nj{6A>Ah~GLrln%s`KLd))t0sW<!7iw3fq!|FTDxlYf>%AU7057`*~J+!fy3YHwnWpVuolwpm5l*w-x)+y{6^sK0q|9vQ!*rNHBNcAz*3Kpf<t)KnmsLmZ<us?bx*GqCVXcFj2g()3`(=iUr9E)~Kp6Kf%K;K{Y+_*UK(hYVq6@QdC2c_Yk=ycYiarbot+tR&KmXBN!2`&|f8|r57|2%t9S^<Gn`{7wE_5Y*=fVX*KYuZA!Nl@r7xE^%A+aH;ynl)hPhK7J4-LK);y{_6N(c?e<92ku38G-ZcbtttG|+s5$D#dZpbw+@fe6L%h=Hf6;2^$;K$um(HqW(;+kr4t%8wn$4yU?S~C;331_XL>Es-N($|%o{Rwc%H~)Z{)nh5_Le-f)C&|+F$wV;UmB`0Gm?I=lH6bMm!$8Uww!TO90)#7mHOP_R{>CQLB(G)HULgldbkxiT@R-)FOMa?yBZf$5gPURuRDV?B7gmt-SXUwuS{9D$-h2LEBwT|+FEK}&a)eo7nRpx5#Ur9slxyx2S&87b3*Q``-S$EUOMxpiFOVB+OxmMk$gjJD99wcsNBs`Q)&Jb8p6izEJ^HLqc?ITs*|bE1CG0%obOux^x(F=G;{G3oUR0({+Eoxk$Mg-odOWg#Y(mKB8dHJ)jy#8e=|@FwG51SX;XF%zQ*f4Ps()C?~vSlY?r=@@=)PQ$#2vTT?|e)ohh+QVa!c_7bje!@4T&ezV9zhy_yiP=pJ?{L2301*eh_9TnD7@lOS->yafruNe%m-lp2sKP2w?qn8Ii#b+`DNz8T;v`S-X-A2ouU>Jp>_!ylGB2KXWefo~NWg-OG=ZUvLT!wpbEyif+v5KPgqm8ND^5#0+L{5MeUitx%+WHJ83G=_b&1E(MFX?A~hWT|RGZV`@KtVQJGOh*0)k<b3k$WRV(N!EPsB|_zwn)CLoP1AJQ3QoR{7oiZzMYAk}S8S^yy0qi(8M$7DjsPUQIx9}ef6lzYBdFxz;i}AL-S@>=fB+bvEN_WV{<3zv&d*UoLe4()`*SH#IO)a>ZMv=-<&n{|8mkhp4jRfkZ>?&}M;Ou!f~l8QLtSF4d?wMa`Pdr=>vZI_*==4zWdEf?ld(6mO=-5BLBpnhMlwIeo<o!t(I%W>&ra7t16^ZPM4@ZU^F;jh$s-D(^s0vM1$b-#k6xOkOf&FEMF_o3P*W4kE9itt0_+=^>&Edyo(Cl0OU@g!STMS5(eG_0$ol(AB;A>yx!bR>#t-k+1B6!=$`8w+Rzv}0**TuEChGq{^1+MpR6W1A&9h1lw2Fa@ngh$rsOD}g?mgUBs1`;5i=^g_aDKS84Px5(kelq@)=h@4pS%yfXsv?aPkAVM`(J_iWx8}O{LWTLy_tWKNS5g;aJXbCF)W@Tgd5@vj<Vs-426Y=WqCAw;fKZvZwtZ4J$ZLJ$Mi2PBnAJf_7FfJ_P|}>#*#CRt|B*0wVtHgADb}bZm&QN@kuw|CLjlW=V15|#`EWvX!SdKyox>K{nRUovyOk$9@}KfzP@O5DXW`d-3TOI4(0Oyhu!VKtl0!(WR<qnc&upT*Bkp=E<e>&1CA2Vp#OSeEnb&*-%#E5-4qH+>gjxYG&0F(Fib;6l9bgA7un(}R3FDzeFSHb-C;g#f_O6C4gHY*BT)As*0ZGDoSFiiBJ&jfV}h+^g2YDJ%Eai|;&ez%;%pG-#uL}2O)&S{I)|KHIAMjWP((H_*qx&!6({AN8PIwPi6}^CBTdIFlX!BRO~wXnGywIGR^x;@T6!%J*)bKL(E4D|sUxR126E5ThnmLz9g{d<$N1<%vIcl8od59v8ww265dlRLWZI|-eKU08&LVmBa6D+@LX`TBb~a{<0a%<5<1kVQ!i)S9s$6_l!FrTWWm2DMMir0j@XSo}_w1AhZRixlGj)aK1G?f<Sfept+?T6l;zlDBTU8(#<hfT2tJOww?-=NtMa@}|8v4k}M<QZ!|LeDF)VdnpgmhFR>$GXyr(+E@kxHQh%N3`vITT3=p2ze_9S@Kcax$lTI<KeqV!)_RSUxH*m1Gjxu2JGyulYX?krfZwZk;t{E?%!mU(c`=^^I_mKMjNX72>nT;*~^*+)stza*i%}JvL9?w$b6i(aGO#ht*Y#9Crh+zt&?pt`1iMXyAO-eKldqt{`9Htgh?M+Vl-6UsYlAfk$tzOH$cnUiLtILc`rMZwQ+I>zsb0L2bS0%Xom+#SSsQ%>NRgbP`DDbQ?f#QaKdWjUwDiVqw9(m|U5}Z?YUeC^g2rc_XlfEe-s9|A;r~#@BtH?Ds|A=&WTo3j>N~!+>EA1Ma4a4A`v9*csV;Pd5jQ)a{*`qAU-5mpB!R>_oD_55x7igxWG`uqbSHBT&`gV|5q5&}U~br-2CHR}x47f0Amig$M46U5_Ptm)$Jwq%aqfp@cW|A)@}QB14T4!U$aRiA)*6QOzdJPi=CEAuhwi9x{S*(~;D5+D=88HNN#470l(pwi)z-;f#Fq0)trb;zgiwGP8WwX~utmleQx5NEL4f)$yx_rTq=1GLL^->(C6a4lJ-D8GI6<H}5;2;2~v<1WDg_-DZ-S%wNWYZe+<Co~0zK<hD<0wKp1<Lrp0ShgaRv4-S8yaj^9<sby#Ts7bXLkQkqc@bHLJ$0juNv{*Pn&jhSu+K;1$GuSfv1)ox34B1`~24)+?F{ssOxgeeI&RuUWRVqwGb&Sl|Iib=oJaV43-m-p8va!4R=I0F?gc_^f<nhY3Z}+RpX{~4mFS2kj^K+XaoMr?bnYuU*Y-47@h7#hV80K4lAJTf`IAhJ=)72al^ZI7hc_jIsLAss}1Q%ymQadp^eXiD__2S?ATXZ^6P~j?Kgy!%HI~;R9n0Uloc8jET+cQO)<q(=9Hq7z^Fuv-ycSFlIr!<TG;&QALpdn&B;KV5K>vOr!iJtBiU4+5A05&&V&g+9B!oC?*>~OcV0tP}$i@57lPamPSE^^^MEt=M0pQ=zT2}mb!T~10Vk`$nvYh59d0sr38QLEpCdi{n)vK+mxD`;!-Aj1TPMq?z@fbvq$;@+J7M0W)Inj<&AU-(n+N@R;P0aYkDb_wqdF~^)bl7s9pN5jnWzre+xO-rKY?I?k*vpAhwI%@xd3WNAoKW78>hem^TJ@gWKJH|$3Z2XYf0ns?Fmc80d@<Y`YAZNbQmXmyHCT$q*Bv_jraAW?~z?(GGv!keNQhr5qEX~D)$LwJiLgm(7Z2y9?zG&9hj7^nm1Gp3q-UzAT+JjW#c>k|{6QenEttzbWxLloPTO%*9LUTrn4&HzWDe0)FD3q_1K5BbqAeu+PEl`=p?$CDNzql;}Er+|`;ZsKG83`Nc=-&a|AWO_3-9^s>8eYuW71gh6UhC2edI<_X9Y!S~a_4gKKO1Qp=4>!XHr@zXp_U!D*G0cI6CtlZQH2gpaYo9~j>DV%l`DAnE{Lc%!Z5+qmXsYt<#2Bh!`<yOmIt_+$3(qC0{hMfA8hn!3*DcAf^0%(&+V>C*O!)TJU(m(wrvLq4luoz3%a7F2goe|Zjz-84Ftp{I|6AVXwo-V)*ac==*&~_dCkQ9<LJM5{|YI|-<u!$goW$#0@SORUw%_k+Ddnf)7BL;y@!U?EiGVSUJ9s>#MxOu;d6PIi}J~UCFUi0|Fzw!`V@v`3}PD(HFlE<6{tb+o&sZMT@E_TT)-hZ%IZhWFhy}kpz7E5%670HA|rY_15w7)QLB1wf(U(tmrRlodP6L;s{pZSo35L#US?;6A3j$2#tmgz$4TOhn=m7E-IfHK7=HIKH8VsueA9=N)zCs*M{R|HqFc0j5|%33L9M#QIF)}O&Bu-_*`NaIrz$Z<GN|WOj_428E^&4xjroc{vw?P`MPPl7^5~?cMBEd<Y>?b-V*A8(Q-G!tsUU76w(5y#qK!-Y-O6r!kP#PuZYv8C0A3&FzVo4|?z(c|iR|QouOz12SmL8ZpK`_%Oa0=_k4hCCnWDucm;Xg@cA=k(j2w9>bN-Gnkg(O4($KvyekV9}`w{Wd39mmkL-t-H?2u!%MDm+fU*H%}9sE$J5~K@3$p7mHDW0^yEUw6CzxSblz6cx}%zO1xSZ`o6!p?+WwhoiB7S6p@AAtLbR|supxd=gp0tMQVzZ(#u1^j3f%jVsWk}MaEhm5_~XYmYhIX(zMty+@^1$g^%yf+!`7uTi$QnjO{nc?r*V7K)5VNi%k`Qi%;WiEIXcH>=t4!s51&P`YYdB!b`5lX9iHj)T#Vl&DSi1_SoH;l-ZfHA7$E-t-5c6rEz&k&+MB4AG$sPt+rne`GQGdVCs6{FrD7SU(|)w6)M1o2GT!QQv67)FpvK|~0d8Oa_&0H^gG7zvROUYZj9A)<!pHN<?V0zKVfP$-J45e;*A0>2~;)Zu#<or=VaV9t|5PnHPf2`Z8}{&q!u>D>kud#MA1T9CG4Vm#=-mS<f|Nx^E0ERW&uMHztVPT=RW>klYyN4h2ay}xW02mczjnHTNUbRq95T<9tn^#l`%x)V%Vx4o4O9b*IlBaU7P50w(3Kt}^=SI(|c3}q}Axp_H1-%%v`MG^mc?%^3+5OGt{gwqu^B$up?!3uVc2r`aZ%32I2@5uMhqDNkxch)*1$)zZ=Wu-U+F5FO|fY%cYi3@-Maj3rH5-O7T3c=R>D-hx+hIKasy(aa>T;oCPhw<iv&<H|{VsJ_8YRXY-9quHPSV}IHqaa<^YY3ztl$e*#Q0Nq#wf&=uygV$<IX`xw)lm?;8F8t`5vVTBE~b5&RVx&b3_4f1KOQY&^nVRZtU>#pUY?WhKR=}4V?8|ADGJgbTx1+KQ}3%h2N)V*VAX^`QRj2s_NJ%a{kPT>JoQ?p+vaC*c`M8!38HU&u(17F83?z@%`ONicJARj1A65JtRXSyWW?g~F%iyfXtNHgQf#LjjfFW0SIrG=`mhBe+L9w1-B516{F$HTb~XG`7RTd~)MpUOxdt@TaR7oqfaL`zm!}bw(&!U-z@|N|Hw3m(>JrCML_I5`4Lt;<#**d6GY0s}@YCXskklKq?<-~-tbcOq5m9as8L+F=GA?$ic_iLR_)tH{;o{hh``#{wGQnYvf0l%zKENVW4K3|kMc7P~&zi7GjbJ7ndeL<gJqS1qB+DmHhfPeMD<EOg#aFxoyTKE}G7tHH(TDbIChmm@T5ne=I=Qr&H3St{2Wjs*QUNG-E;*v6f<>IqbgYvov?YrKreT4z9VEdpQ!GTYI8a#c-h1)!AsyxK_rlm{63LjMy6<HG>=&U&o@JP2tz4z_6K^sDFd-P^fIezi<fj|ZHeIbQ8bq`+meILL6eV@nMi#kvW6xon8wO&A2k6}JR4~DP%*s6CS^H3_QJfc-X4%4g>YkyAWV4+?`Nq^>hK-BJj7<dfZzoZv0rYWxuYzsnPmDfM`jb=}LWUB45g90VD8A{9pD=LIG}<`e(Nd?ipu2X+4a@S(+!RkdKj23N38(X&Rd6LT(|Q(%07{1|9D`hpWI89{aU3QOg@TtC4})<?WeNrUos|}l(*(cccjR`OI$BL;^pc}qzyc{n(vSNK6Jr;R(A9p^R3fTzQMZ*#5M?=o-~(@28}?I`rM58ex8<C6J@9=%4*+#V(Pb(o|DX)TdMfHmeZAHLtu6Hu4FpR5@)Ec|{1IDM5+W1j08zM@NIi-k=|jOl=|gWFiY@E0{9i$bESubh6n5bRm)s!WU3>s%&W^~((Z5jDN4<{r8rHZ)&uwfBOeyg}bHWjQf{EN$iA~0!#%M{rLJwgmK3ir!GG<Y0b0dN`wx32Hj^$jZ*5+Ao%O1wjCS1l4vh|_reX<9u<_YVVF=2oA0C8_hR2v{)NG-xTVL6c*%o;OWxN}nDSmAk!om^t<oBdiMFm~rD>r$mD!TLJVOt&%Io2EW&#3X4E3cxr+yQD>ho1XX0V2<eiGUt3lp08_Sx1i6>bONy*2IpYbwojD7F&9)=f+W_*LB~}u0jbE+A+z8+rjhR9!R!#WF9HHW`cl|Qj<z82E`x}9MWDcQWT8O5>HoX?*VkV_3|TP#Mbz?>XC?Z$Pa^sUF?RI(OSdWbt;5GHF1$Z6^)2u`7hSb4FbtT!|A9W3US|qk#`(P)Nd*&e?`T?lWdP%*o|m?;J55>WnmRIMiX4l+wvfl;$DGt))aEk@q^t}HAe$)zn-+KNg~n|YRGz-`%@p@5sW)IVo)$^-{Er?*Y4A>De9(f*?NS6SfLm8w05x&VAWU-ZMuofv!Z0m&(meP+n&K)c!loSwQ|yz&>5asZJVeUGMgS+BNk{-n07?L^@FtU{+;1w$Wq5n@gLyD0Brqy4T-76y;ebd$Fsw&?oPSN}^xR|Lh2D;e?zh*dcc{JC$9K362WSQvyUfj|&X=gFx48iZNSfsVZ~%ia1{hS~!5%rqm7{2*3Z7~dt?Nz_D^|CAp7m4>$2FYATsobc%#r5xZiwK`3&RmkKB>CoYKRZ{QIUCHnJ4u-3>-2z8O^6FjgG%AeP7(4beT;2{IeN5ojqwP2OI~Ksy}C&0h$j)epc%-T-H;4c&bur7*cX^PM!yQ!t6K$Bwq6;nOm+UQA!3I4P<a6{l$fgi3=56nBOm-Opx)AE6BM@N!PxFiRssJ<cKQg%Zk@6{$p<T^=d?zx|*>s*Lt?1(u}-|E}6WBymUi?_PoN4%ji7=D1()yH)b@)zd8h?m57cDU95@(0NE+|U9ga{;j+iX`V7d?5&;Vwm##<G*}0ECKJ{YjsWP7099|$y^+Mf}bi93Z=Rv*F{*h=v@ak=e9llsjH6DJTQmE;moH2>>y>a~Kbj*YPdI&Q{IfgZYV}^XxUN<YlUK$JZyK}vRbGc6FKotX!&b^}ygDmxu&`7hPIp2>&Ap5=7NhLOP?ApsuU?N;1&2|_=?@|cSz}Zm2e;hewW79iRS}wq7APA%_bMw=pF@x*w3n6w{C`p8?o#)aiquhJ{d7%65q1)MJJ}cmo@BX)mbKH7P_qGD?z?MG%lCPKQc<NZdD>)h^0g>ae^2Sx<076eE?kAq|wjsYb&Y|_<fq6ll8wX0z`=zEmLWn%e^UD*7cXyF(d3tA#a)l+|OB^(F9dbHhWM{ENCZ!<$3=#Jns0lonD>&?Do`>djdAM4tX4JX26K%Tj9a^K%LYba}Hd&zF(!~}7ala;bYf$>@^@2-j2o51{v~0yPl5MPXYMamX!{T!Sh-0_fLGa}H$-FCitRn#nAE!z^i(`k87ZZn~Pr$L*jKpm?InveF6?WwpWII1|OCWQH__bdQ$9mD07GT6r`*^;tl$Fly;CGHll^u$Cuj1Q7&Df5}vQ1|?6f7FH3jUj0E;XawlA?&8l(23SAZMQ6rk{jX*{6TKz?L=d5K$)Qrap}1Yrufo6Y(q@z9^6p)XnZdYiC|5JBiZKAJ7>j4tNXhcShbbLo1&4UJ(S|=8mc-*C!4?If!yKotz)i8FV*`i4W|gF}^hoe8~N-{D$OZ0@VwTlVApb52z*BezFwJ;k6a}Vd_H2r-8Fv)5FJO({D^`mtO~RdnBYy3`S1gD;f!gTl6FuvcM!8hbJkTUoC-tcq)>kzPppgL*j!_Dm2CR_TlnHD#z)#9Xi`Fo#SFdl@?%_tD5ZXiO6+hzLwqai;|1{sVhW(kiEaSDgKSQPUIE!UBLGCjIIn_DQ`t`DJyTHH_^=^v;HL%5LLYQ;Dzsl;+Gqh&D6QcD+rdjo54b_6<8N~KgR}866ny;0&u`ZRv)p=uvF9nN*H5c?l}k$ctr52O5?ZQj7Lxg6u8L}nByhzfB`MA8XPF>1**f3cgJ_As$zn(+Ke)qR}3-QFXsyywy!J-HJ*4aho@<lVW>qb3z6#@K93xxfpShN!K!jk@j1Y!n7P@qE*zkBg_f&2(-=}dtxpnSdj7V4XB}Ceo*Hzl+|XM7Nm_0|Ov_u&jla}KBzaao9We?FMFb|`0DZv8$8426uC6}M7Jk}vb78Kb_7tN31*d5LB1pC$Ikb`Hu)r=h3ecJwN%p~-V$e!DI}r!QRqt96;sjSmzA92+%9os)r};2#0{Kr5%;IS{NJIIgFpElifjGzr{LH$NDP;BF|Kf|8OR$pkf+Cy`BAQBE6rA}Sfd!>z^NX6yW~NJs;cj#AZ+acYu7C=(;U2R2l&A^0s=+h{b1Fg`abA(o;h566wkk(5Eo|zL#|gm4Ke|Eerb|j}K(?GKA~h=Kp+;>x$qs4?uo$7vC%@^p0}WQbz5|OCrBt;%)L-QMzZ>vqiPx6qq+g35u*KI0eo!JEmW!^2n1!*xIX}0zbo*958Wp;&$%UeHU}QM4H{u|w7LtS?RJLwOplu+u&}S^96&W(6p{84Wj=k*`UX_|t>sunimtrs=oRYj_j3AjoUV{xlMFjQE(*dn<`G)94oJCW0njFL>g_Zscd-Ck`KS69Fg`}W`=4@7BTf)2}<wSPpBnU3zO6>f>-LZ6qriiLb99(!6KKxy%*_5%b%dZ05=gJ#G>$ETDZim9Pz&}K&F`sM*5b3I=&gU^Ez`9DQ*5N%SpS683w5?2vL@Li-V5!Q0aDZzlKM0)*VUh4XuEReR%ZoK6Ves-GqF8&_6QZ^#9ec&;c7Ce$Npj2pLbGVKdA;NQdRg*li#6JFKW)Cq=a2Okef1Rd9m4w3V_7)(r2>LkJ6bQ)viA&pVBGOMlJSkpZm0r>|9igvOdhYBlbmiqzE750avziGcf;K2EGcie?~<iq)jTziPO)@C!9XEfOd4>E#@h@Cj&x^C9mlEAabZ0n_PqMG7Qx$khL~tKTSTQoI^PTwbja%r*PuQ-5hh^Y_c>$;qL8iy;5Sa+mJ!cw%t!dQrM}&OEfo;Yli9{1f;eL9_0`hY=ALXgn$bSbU$kH+){Kspr^+Y+d`~hNgFtlNSc}=*#ZVE$A$25Xg1_|XB~!-Ly^BfvW%d*{^_1zeb-qUbj>o#WY(4jZRgCpedJh0vhi~&%IC`8%^>m;obPvkV7dIQ1>w6+NAxuK=*+i7i&VG4Fjq_MBiQTPxz8pp(-D_UmA)a^%iYuk+%hXEQ)H;RdeSND-A;#2gJV_XB2EabOzp>mcQ(F=_QAs`2gQy#CuO+S}G1awPkRJO8Ys+->Xc@DnA|xNor@(Syq&3K2QOr^j+nO~3qwV$cAc37hov&QMUvVbNoKP-ndFLK)bC@rzu)|U_W($w8AMl^fJ(b)O1Uf(YH##6oHEjS4M3e+XLVyS$O>anjysbs=$K==TTg<J<UW?~>rg$Pz?vT7&+1<S}rMIL_^{429076(Wc>`Gkgagr0>)4FYEn)!9;BRWeq%uYZ8*Qwcg#~YraMpy#V~8j)R4VP19)H>iBawEjkJ8P-y8{ObB*^!0S>LqLq3pMkcD2+!!uLq~CxjKY3T3TRLY9@bq)_sUB&_7;Z^}mkI`9%pFHkt8(;26g(;4+iJ=z>9NnG^5rgGu;j<88|{MMCc!i0$l3*SY`l3EGn{AP*fusZ+$@A+6X`@Svo#yk!i(;0C_+(tKPTxg8irtib;g})e#lyQ(2VjPFcmrubqyaxMrRvRJZ;@<1l;3G${9$=Q!wKp5fWa8vWEvQ08%uzRL%Flm>!?iN4uU6{Z4>tUSEWSmq8J*q9a?vC0=5K$VXm~iz#n#csuXGw#j((U$$FT*QLn|rf!yd(=SeQS&i!dIs<)I9&$K9P=q1%UthXu@IC}#H02s>iBItFu);PI_ZpwHk`f?b8L|MF?%p;v}eLE#swbl&7#;Of4)4|JpzAZTEV#j>Jr5)zfmF}d&F(w(RLo|8AdsojxSOuWkbT4JGq{q2${??&Q~dd8RU-{d0UE}6{;LK@Yl%WsVYuX||>LVH3Jzy$ac(3*9E^E7Z5&%>nwxe@`LaHZ?g-Splgq!0QeNv6Y!P?V{q4W1ga+PavASAXwLK*5o<ZH`~eg(~W{W35cuX(e?ceEcV^3o_jbA7MrkEJIar=n3#8-u>`>R5+MmIH*Ll<2byg3BEId*iasL1HsW3qHlf9mrJue6pK+2Q$$+ArD!LCMQ$f_<e{ylDg|&amudJFi3EPeaV+k87R{+<(G)MV)EsS*U{^Aknk7q{p!L9Y9E1ja0D*|NB7no2dk0t%N;pOb>6wUN%$ZDPx|l9jQ&6-|v~?$@1>tH%{3L0}^V5TY0dZMUG^E_v;$hL&|5B0y<x0Ph8Zd5>NG`wFlBI!p6QVS~NAbm2U&o1@2!ekv6iF)3^oKUdpHkAN4uXTz?g9-Se$}CSqYGKQ8fODm-i){)|6<x=YZ*Q&B*2$fV&WZg%RW2bqZ=VOm2~enPgC=Qo3FF(Wl;5qF(`(>4g~1SUC~bSv}pu~%ROBRryE07sX$Dsqz=Za#mq}#W11Wu2o4X06hW0o(8FJY2SIDvt9H$ruBK{+RP9tKrU%NDe>-l6!%R%80m^{`7{CM?QdQOGHZD(o83pA$4Lj?7WR(kvT9pNQT9=Axn%t2G7i3@oI~9%7eZOk(@0xpWRaNbf*R*RY{5*Ql?WiinqssCI-wwgM6$A))(-nGwgo^|&?>Q8Atv}2}+?ph#?xkDxyjM!<poZYk6aYX;M#f=+gI?Exf&w$ZRd{HM2!_&41E@7xSWuKiVe~t<o%O{CzhRuzIqmPZ?i|?z{({F?-QPzRqDTCzcFrC~`4I;A63R%QTVXo#{t@d=CH01XXy4n8|J2vVGDZh2b;sg??iyROYm2R4Iyontwz_v~<D=XsbZ-v{e93dLL)RpWb;o9m)6Mtr-)-y0!O<c7C~J&SQt*{K<E3<RN=NB)HFGf^D(`)Q7XZP50}%%3_HN*s@lq^XZ^yj@tQij!5{NWR_i;KOAOQs`$CWgGe}qkKjbKv$ZKcynq&qlK)(O4_#@*rI;7XnY14B&k2H5acfkxnr6vn8qAQu=S?<KUcI)yLF`sQ=TAC_E`q=2bR?>@%r(>@0+eDZ5`J|%rFqEh1kez0)x)7@4&-@;j+A6x<^+~m?Cd;WXavwn>bdVg#Pr|o$uIG>dMK;Si>QT`jC0EUIf0SYKoU>(xwPVLhwAFx*V)n}7YS}LPU1%`wt;X9wMBYn9Z|5_(??9$a(y{X66GD<n2Tg*yJnb}G-Z|H<`S_vaDB4MPmHcNbj@<H$BSEY<EC#_*??Be2C+w+1Sj1Ixv%MM5=+x}!L+jgw|P&ULzWu5aMzKqYh%IM^@lEDui7(6<5ZHvWN+UKJAB8#>^=~A$0D;<=k3EQWOW?*0nGuAU71V#w7w87_lyP!Z7p!_Q_r^`q}?Km0x$qz!m%c=I%dNf#lcb}hPPEFE%s-1f74?URrX=+;Md>di(MrCCkol&jPLf9;=(t5M>=Zzs#Yo|+T+BT(y#q*KX_?3D~_sGy-EsXNvGr;+z1xslAk&s{!)&$$o;BDW^wiUK$9oEOPpu>KdCh4iqnSE{_jEv)d!^z&gIORFn$^>d5bWkGtqdsjztxxmfGl^H@Q~Bra+<Hg%h=&mni3A#PSpB8*Ci2!Q&;*#^5q|ZthqZ`ED~wWpj87|UNZ&&bEFX*aszVr#F5;e1bd%$0V(YmXR!y~ao2to#nV8vP6EaLclSymLl|6~xCc{lAshgti#GxpPYF#~O9;SPEGij;^3zJ~ivMD-v5gej>Dft~nd)3qMU5zj9-YVkJTrda?hnpFqRn{{jBA#~{#%jiBejSRUC`Y6F9g-Yy514McNk$LK?f3{~qF>+z=|OTf^)d{5$Yh{v8QHqVu$&ZnXdE46I;#=V6>__O$VcR)i&y=?G1vG!$a+ySLOk7yZinmX!6KX!daEvKs8^aQLg+z0+@3nk_nW-;p1iI?6$VBIdM<Ig?pAD?#n^k=9u16^z-BzP%S27BP7{T49`ANKyDoJRGk4!nsFH{t+~X0^@o?xDUxZr1?ikzWO!}|uv~(bVHx{36XgQ7(U8K$~=F?I6Zg!M7I14z}xfLC>A;`s$5EEv^S_W_MN@0Vw55LXXZO{-*C{S+-I$D0zs5BYQZxo+tP*wwc;5;%FiJeGSBQ#lGb43{x+xpS>Ec6maaJaE$0PpT{Gxu}*&@JAF2#$za;m+#Q<VS`;@DjwAGz``G!vS%s&4ntYY8S%MXgFFy!(#IZu{2w{0wGnu_ot$oh_CdFjD9-ShJ(Tf*8!(9ooUUUS0jtOHZD>=_!qM?x5`{vwZ>9#C-fL=q_Jp=epU5o7Sl9@9~cnEO%NWAfl;|P0E~<jfCRyz!YphFdz3n~exFMTJv<*22?k|bpBtBr%j0({6BwEGVD{%$dy#9C+t{Qjla{#=2Cs{&kRZUSs;Y*X2TtrY&ri%Xk5A8=oUhtf6+dIww0{PBg3JRO15W)@^Xd@GouK;LU=T)Vss^8?LAY)N%w#ffqhZzXve(`Qv=}$H3&iq3^qmmaOk!~r2%FoOia}H|EO~y`!|<6F$|pj(97^HqU|h=e+awqi3X0bhkBSxm!(f)=`%;mSTC!-Ghp$FsqtQ(vt#gRP;hnq7(D}CpRTn*2!&bW(igs^B#sQL}GOe*x1%T-XGktRt|0x*jT_=!=*0hReQt_x5K8}L5Y2&XE9PX7Ul#6@!-nVZ5(hZ-sH%G&VGmf?~2lpa4RQLen0TNZHrdr|A6{<C}H1Q-Y_Rb{nTcdF#tqjgh{MO7E3_)JdIpsJY+zzU#uI_=>iX7s0+2hF!xHyV#LH6+;6%&s1=8Fr8r45LUhXO=*I~p1r8&$=)X#$|w)u1+*bSITHK3}W${C<6J$FF;FATMSKMUdk>j0kYndquITswl?mtNrNfJ}SJAH*ei7QD;|E-6Nep(LMjyf0{p!HfDJr^w`$i)Tfi{@kL*>el&dVUzeYswa(d^@$($MJhRcim#9S*Mbp%0?Niozae72GHL1yU-mTsO5{KIkAxXOBOm3VYIQQ`uTB2a%{IsyJkTTv=XTxzVTDlhR*#}{}?PN>`y*Gg*J=z(QiFAk*9m;UnoimMix@bAhQwgycuiFgc?M`BMElCwhJ$;SNr|6riW8<ki(yT*3IP!TvtMx&L#Q2feTEAD`n{47g6gN^`7DZJ>Fil51mm`eNd$t^+D9nT(_C%WM*omOE(;BpP_@FlpAni|bCVccQDP3O-XmA_cOS@Abt@m#Au7)LMeA!0ZnDgS|qCOWF&#0$8`m}XfFF^F=woE-)?)3Wg#?sQ`x%M&*-MjP5jl7~FqCmK!5)oBQK(SFMi%ao-*E9Vxj<p6yZzePv$24swEdoiZT5H-|)4K2KG(X}tW7I&iCJe<CPb|g{@y5o4g~MXG9hQydVX;`8U(jVkbypO{+#($8&l^i_=uMvuSL&d}gQ<wknt&y1+Iqf8!!(L=-WOEHUC(I^$3r0NiL^0eM{$GJVCl|5-0C_SeKp$Qs)ATobCFyy+Ii>s+SGV&J1%id+vf~nW3f2z;GoyDu0zl{(^x{+nj?6?={NmS5e|Ppn4w3fdVCIj<h<%oe$OFf=YrgwgRT^<*N^_AYmw6`bYgTA;-3$CZ{7dZJ#&^an%5zqN*dY6gWN#l+M$1g9?s=QAAayb54ZJDuhZv)GI}}PML+3DhNbDZ^-RZRg{0HQ%(9<5W~;>td0JNwb74&#j>C5K6RSUT2(!#iCpsBpWZzl0dpy-AIyh_WhZJI2A#N15#UKi%#??uGzS_fmCYb!Z9a6`9CX?$-=kF22b?aL0PPRp7lS0r}gbcbcPsuJ9qTxgQs2&!F7lhYEqd1da5lVN`^&35UP#zR-*tqmt_sW<dN$fq6*1NDrMIDq!2BfIkA&R9iG5w6lI8p)y&vRQD8PEN$5l2rtbH)L#o~ZPf={ehg9-}Y-ARv;7<l%TY9E}4#lRlJTNYhFX1<3JIJT66a49i$!5CTI00zd)?fB@!FodC_M!}wv6T1&vsry>fp?3M=BT|Pnm#wC$&%yp_J0XN9aw&VL@^Eq$L+9yS`0g)7Jvw8R&Z5u|fjq;)n9!ehhiUTex0o=BFsehC+C=GVbKXDUlgwcpWFSL5^NHaiX&EdzCcIXIg09AYRj(eE-OCsm761{T3kW76xOiYI6q?3CbnhtI8&K}9Q;>?sASq7y!fR{b1_sDi}Hiedqq8U=pcqgXqLDydI!l9Kiyt8HAC30KFB@#u4kV-9*SN8SmW10}}`@FxI&1c~{ai7gWl<Hq^djF1VZ})R&G*U5<(9EbKb^U??DkXc94|{1%#W`q&6%n5Xr+rV0<L{fV0y41MUhm<Uf6a2DApDdIO>n8yq2GAooQd=$X@Xr&?;9^=Rd!#A)}-8k0hn~DziI0l%A*bTz#M^BG#Lr+PpeU+WcTbV;of>JHUGS3K)7bJYQ3x&W*QHiw2uZo#Hun^6Cs6_H{~9R;e$YnPGHeuSL6^*NjP)6hy)6$E!aKawq>ffhnwoPi-?X?fGzD2<hSPu+(JLKY?BaiTNb<NMoS>;^HfnRjC-U^xPcaNkBjhknasIC>^!Ji9P^d?e<%~4g1V!LDg*xfljdb$G7<x2Fp3buj`>5O*By{8pvSU-Bl`k?u$GD+&o5_6aq=xxb%cc7hzlgNMDM&{kQ#!vA>@eoX}jk?0S?Y&O*?ERl~m2b(ccEffuGRv)*_BzVTzjcidv$i$IRW!Y?Uy|gT|2p3!TmrR%dmE9?RYxFVG*VP(hZUOMjK$#ybN^7F!;AmPX?a(CdbYMj2EUYDbNmCZ4I;KwfUE@-h)~Sf~wcVAjRg;bIh?O7|rM3QW_a9)5wdl27my+<jWO5D)t+7=T6JO@(dV$<+}8@S|8f!NgwxeM1WeE<xqwlst(5ab!ki#S)bKp_`;CPc(3zh#&KUcic*1AjY4{g6Wpiu|%6PO`dx=jq>+LKMFjsFL~Em3Dh}%i58SQG40cV8%Lp#FbbEUp2yfR2Ia7Oh4(^Xz9$QL36l3jYG5V^6$j9$`n-(*{>H(2Nay<;4XIPYKN%HI-`pNzD;3Y)AB6#^*t7$I)iHbGWBBcRh(;wuq9Tf4JJWFx*c&@=I}ip<M4l`djYL!wC;h)zoOqUQ0Ct0qOJw>+_ip_7p@JRChm_T(E681i?%)a?aL;+A1*-WgSLPeHM1%}P@HTV`qOb*LLW-$>DQtYpp_gK>=q<-?cK#Yfpqxvl)Rn@xC^*m|lIQ%!g1rdY(yfVoU8K_SZ$VIXFInRK>8%=m*%n3<@zC#V?lDJ*J+z^*jBkv3076(GAR@;FC7`gsMMuN>Y6Ogu1DsXNKHpKVeY(`vjU15UQFW8~o&)oqJo~G?0caT#a1~fKYUtfSZ7_9K4aIOm?pu^tlttBIDe}Rlg8P+TPbU?i(p3T~1g3tCGCx{YRYG%NeshR{C`nTW#Rh1Eh$@5?@H_k|h(t-cXu`&`g)lv@7xp^P9c_)fpHhuxxeA2W43|m}ak^bW0RipRYOO+^7}V*OBkes$Cs?)Anp(A`oc|%>%<cupL1;4X%FUS=Cyp2(%E8_dYr_?g+7us^7WzdU?_j}Q*76u543GrCLCrdfd@$cbq;C^8ciShCTLDURvW}B(J~peSZUO0Hl+}B2Vnd8_Ma>p0pA+UMT={R7oZj#P`8mB)Y8tO2nIYGVGLvw^j|4@qmFRag_ZXd=M28NkxoLLo!IM((Jk%kCzyd*-nQGC@<|aJ-EK{z{2RKmZ#D?uTIlm8Y?N!q~i(8}t@sCp=Ftl~Fu$?F)bL826+pl@}UHNrVu&G9bkD9i7Jph&zJ8%z#_F|c|n1y@l^-9OEWHh)2Wpa6A1NY*5`AJ9tqRR729^lOMU@lu&C!VPjNIbnA*QSr?1c`GGc>Uk6b4l^j5FUu!#dZPW&OnL(f9R$^ULAP&l2?#<wXT-McmOW)&Ne+RE-*eAE{SN~rQ<SG9o2C6#iF5-<xOE*eCc5$Y5zCZ<rL?Q#zA=0M@#7H4*`@tGdcbNf&+vaY`i;k9Fa8UaulL<0?cgwHs8IUS-YRNcu+`7I_$b{uT+5G{VPfgi>v6LS$k$xai3uH-GfTfT?-A9@Fu!3?oq*X-arPWEqb=z$6mm#4X-Zxe*#>1R=iU0biKkw2g0cxVJU<T&IIIF$^U|)LB48d)HuIs)}p|%te`e<R2snp&?ssN@Zw5L?%;<y*R^s`-34s}pn@+?M7lX9#Y~_4YcTF|`a_IT4FBl~QqJC}n%0K932K;G724x^4BEO2IS3M_x*%ie06bka9q+b#f;8op&*wiHLRBOzBFoQ!y;!VHee=A=J$~=%j>)m>Q=}&dyhu~WP72wDy{i4#4NuIT3qWFr9q`(=X-{mXhK%6U#iI+;nGv=TDC!3>ATPEi+m)`Igws0pR3xRFHU**#v-s8rRZI@0<+K<}lZoL*f5zn)7gdEQHm*j&a$3}PXOX^*sqO8?Q~h*%sDq9%8+gqWPVijRg-<c>=M<8qq8lwZ`Gw}jSzc9(P^Wtw&clJ>$a1~WpgCK5FPWa`ApP5(j5C0!Q=ON;(SI0cC+|0}os@&}#P)v-jd)r4sioF>#bS&?hq8I7XDxzufg+YnX@3Z!MzS+(%+G=L@EOZMIJx{8SK4K{0{xA}PLXjE!LVlMGvxWs?g#v%gR!)7h!cZ?OM)LR+~=j9o}sZtsLU5c&)buL!)6qD2s^ER4{?C*tA!%J4oxSV7k8L;7vG()!MmUp4ag^K0VAXI(#S;~2SxirdnfZwg|-T?-o{&>KGxYl$<f^Y7(9gRV&*cS9)M@vX)%ff_PMf21M?;_XUrrF-@af_S4^y@q@>JAw;VPUz6kY(DqWsG?vm;0wC75$e%$a|m0`}W&5tZx_9B)3>TI{MCZZWgDG&KH^Eq0cRT1nKthx_=lT_sMF_?-gg*}DpK0Pd3U>!7c$(kWH_g8f<RLVHcc-HlE&Y#+Wv<WY95O{v0Z;>EaU>FbubwKwZ+n%{XzInmLhfp>h9q;5U?h~qblXv{wBbU5HeIP6rqCF5a<?}FwO;Zf`(~UA<NcmTzqH+ia1HBO4Tw=}>cZM6a=Mz*mqaiS+m^R%V%-{8aqC@sJaSNg=Vpbj`ubBvm^)3w<RCY~Qk^^-xJ)=2L-Ipn<s#QQw^pR9NJNb+0Q~?YuF@0_rWx)sHDe*z>N2S=A5UPnrKyXNf?<LorKA@}|K9{s0J>jV&t8Pdg*1`&gBeB320Ru0u+!XB@3*2yly74fis2o+GziOvDoR=)t6lWz1@+GS|CuSJ2^jD&ou9z?#qWfW?gRD$@fGC0G$E(JEaT~cyH_O-cL}|UC3pl`zC<QyWakZs<6qJ6IFY0nXIPAX8E=PVf%*o_VTr9D1zh2vHv}3pW8R3}B4!x87R51N%%y01hjFMTAtq(x*C1{8NbIOQIPOt&|H+P^Yy8ua8?c7)L(oNLSWHf_-QRUtRT7Mpn9chy%6U-cryJ&92;3lfxx$44(Cx}u?^f5o;mJDtnk(4q3tW4!WL^(oFA5GRXxq;K|*m?HTmeIt7Hi$dPeuw}j#QI}l<Kq9*7fhokiWXKFWt^Hf&xZ)*vsVHBa7+(HI=xY>eD<Bp57$B2R57iS5KO2d^eJgi@obx41Sy;mbQr8Q{$Jli0~Ef>Q3S91!4n$}hUMeKk5L-BoUe9v;ce<ju(J`0Qz#iEn*uyik;{Qc!^WvtuQ)yA%U<Ali<jZ~2!p($FA)42OO7O#+3HIOkkUPq8WXuUHK?+t(Vc>-qGY%17sI*n$=dB&&*!w;cdBx6^W@>-dmGdWPY}VY{O1T=CO7{zXa4PEFs;f?NC>z?fnWN;7L$sr=G;(sVo~0Qa53t-elYE)FQ8Eu`vqN%M-24bI@S{hpHZxOI$(PI#S~K$D3mVE0xS%BdRSb$d&k>mH{UjTLqvr@pbCy|^8<ru;kMoY41|2Us0oA{F3|3N<o=;}E7Ue2St>lZE#88@PML*fc%2)bykId1R1B;vy0wE!bFb4hcawsXv$s7kxmh&siG9o;lJ)2l-@*<d>w>el%D2!2zQXyH0N=78z_NyG#;x3;5;}*(>9XLghVQrZX>eHqgCk94ksec5TQDBQD@M=n{qzwHh|n~~G_YBlL`IA2L*}rEj#gM(>c>|A9VN_^PcvjZin;wMnZ00k)fqy!o|-sE;Egh`1??p`ZK<4JQMfJ-57x`lB)ps)KB@6W-qujebNji7t<#zt4s;EzH#TE*2Jw+w_<R20;=6<tJdc~`3T@S_i($DvVLbNS5|3$-?zD;w&&I3-XN#aX_vW_w!1XnjVSMk%%wN_CB&IU>X=I`do`}Ov1}E8L!dm->6D?CcGtw!8X`OS*5y#ia^gGeIwSw%C<?8#Sxm{-TBFoNiKi5@fI9QRj3Ipp+5wk>2i#8y$SoQ1LJ&x0Ww=QPw@)xLb|3iv}9}dDU{n$*5%j$|s*4q5q0CE5<y)hyzcT|xjC-@l51uH1W3%CM(8c|mU?!K_@3dW!k_7;2~U@+kkwsUs!95qyL)#Bw2<IRL@q1M6ZZ-@s^J2)s0eu&X#1)e1sl>Lp+vRQrySJyj8b$^Jp-nAvj;B>J0vD0#kPLIJjJp()iWqSmj?7Z>;Vd}882U!vj-uxtH*sC5<5DRt4MI=d`FGXXY6MohK)iEbr>t$s1KgR6)A9IoV-u@UE*nfl{+TdpX)Q~IO%MroU|Ktu&>_#pWr(iCd^{39A2O8*t&wTw+t%C&VPq5TvxK1W{RL^j*Mw;6~%x*0qIU-6>rXrz+CnXYELGeSt!za0{(+Yb4Ro`0@0U^Lw-?-9hTEOUsX+@(bNKF~Pipp$IByX%&!52XS(0mE?+v-Vv!f>+x=&4+N!%1TmAoQB&=3!Q{c{;d}q6pPKoB`8vm*EC+$_k7S6_W}>XqpsQg%a4uGciiozY%&m0Al^yFxEc95VKyG`KK%Z!X6my4|vSJL;jyGP^T7ZOJvm$I!Me%EW0v+hsaz*KFF5z0SAO6s?9`uT@G8a_2k~v02r7NyV3~QcbU?o4*#v|>PKDItV4>*t${N(WuYV0B?;AAXfp{74mHXbVvbmYri)gtFT36gaclGQ0K}2XTnu}unEpQnw-Z6@IUidZ81noE8Nf0seVWn+UCrVMCTIczC+hmv6LH90Pk9Ag576|Q1s6D3?HV&N^g7Vp+1o--7^*`f-QqTH^yI5L@<tcS-WLP)pM0!Ja@z((LYn|HPr(n_$EV+*XEkowersF1VnuW8BLd8S<S6jq{if|1L@%05Y1)>EuUH@mW4-TT_^Thn=PAc>&teik-4@iI4#Kw-3j{@Rk*3YFIByas4R6za*FfcwSRs>SQ<J_8HVPALtd&0sMbqxGu^Z$8@G+qt0@G$!IX9>Uu;>x!*1M(IiagNBfB@3iic7xZIOws1q7EX2UP5g{2C@NJ)5Pk`eG99<i5qCM={f~O`;LQsmx1OcFZ4*KEpSNKUCqTH?yFpZ+%toxzyNnHB-WBLsaR%0V$Iu@Q5)ow^yIVE?kP*Rx|=#=bXm+U{quYViAbd^j-6(bMR5}INWs?CoqV#$%Qns}kQ@s~!<BPLQ6g0|KIzSPE*Oe!pC)cY*~CJSm>=nR19Y^N6HPgxDYyLUw#2k3cko!_Pkti;r4qbc6Smj|AZTRKH_JMrnL3Y1x&np)@U>;+%eNtXE|yw=s0trqqdu$-8L<<Y0Diz|MDeT1zb{boT--;R&8IwpFHSlkJB2^^Co8oi)=#aKdhRhgQB|y`lnle%^mAGX9GcTw?uuI{0WyTM7Nww0`*5Ab#QxblkfLi$?Hhdq>;Eg0)egr!RHZPUn!X$eR~4N$u7D@$E+9bA(l3#|cZYc|fN0XZr~QU|N2X@Z3GfGCwnhpj0KHu_0`LpuFb_XBV3Eih&XXWKlr6h2bL(SPE+GF2tAa=(Hf=hGKB8|WSSfQONm0Q<wf{0=+kq=6snZnn(wx(;SnwO9wJhT5khQEew*mT!_30X8oa38!O7&^*$Vt&QoFJ&bCx>%rX?HD8NMpo@zuFbIu-o18XW?7~Qk_aMPPt#GP(s|$HE!UP&`Yj$LuGwq7Ej|jQY@a?{R!Xhv_J|fg441I2C_r<go9Ex)ng|PVDW=e<FJeh_oYrr*gAI~$1=kr#Y=q(3-x)GNIE}ysISGF1yWNIGqCA1G3A&ZLxv^ef70Qzh66PHK^6-CEV134uS<`?y};+)a1wVA>3IWB0Y7g6{)A}f4rE8oP0#3h=yTDZ_ntEJEP*FdMxVVuG(NjECl#krc<x4KPc&;rsdAETTc`;ez`zo-11A6wtL`1k$L|*CvkwU;8&{d{h>G1&VDXY74XSEgtA|h@W5M|LW6?q6JmIf1Mm)@=V-47ZfOxIkQPYZooWGMwIk4!CXuZJ^Pgqnxi~z(Ja&e`J&HJHr)|%KbkoO#Epp^khoVvWw5?N7-Vtz%jpMaoJAUc^}@|i<IckeLK>h0c@d3VE>QhCy1-CG^-hZ=msJqhQ+AX|VOs6|@2^fZz*R*pMv!>5x1dksXq;*~5WN`^8ElL&8us7HgrSGJ7|ACb8D28VeHwciqT7u%vD>>?>E^o-FB&@NVrW=>N+Up6^DHps6r9-RIoyK+>0w#=~*RJ$&mZomCjlgjDG7TX6c?$h`(%Pf@WcjpwdQgIzs@O@OHjZ@7%otQpSynT@9RL!pc<-4ST8_IWAZ<AJT(5;jsK8oeIUAm0%D<o3Aq(fLJZUKQjc@FcG7~d&-W8eB9k1}aF9r3t*&>G`;!{G%`L<u0}$YUVhJeMQYoxVag26B!g7h5RAH=lbY+2ADn3Qx|dmJ~KN(n1#Q4j*kxz?xlybXVU@o`M#g!m-V)LvmO48sp0%LHcuMMnRZmo~=}S<PoMGy%Kfj8@;1Lz4>4aNP)}_FXv{j(vjbh$pV{Y3M7YAoF5?nH9kQRU&h+)_dTyuf8=zAg4pj>7*)Z(FvsLk>j<jtW|~Xoz>?<@e(wjhFUG!XmUjMia8GBA4^}`wdLIQ>;B7I>fwQj3&m(=rlQhHdhu$3{jmGVQ5UAiDi#EcLM{EQCSi&SNNiiGh$MOK2W&LnK3+~2$z@+#)l<^+HWuZ`^Wvk(=u{)I^i5}v-DA+~VE^Ck8d!P$x4RBuz?y3^HZ8PxZR0rs^j}t=v(6^kJtI-mfP}~dF_|HG+VBTidg3dqk(Aupo_4P!`fq7h>L13E3z$K+^5$F1gNirp=KgDf=?QGB#x!s&KV=hqbZ7#F6(vN8GR$UI$csaXTco!O+$%~RJ+SN&*i(bL`jtfk@zHtbpgh%EZ_NS94gY}0xq7lj{$S~+<)O4vw8YSi!U*PWJ6}~8bIQ?!j9i&&lR6zsFsRe08e8)!rN1?5;iM$k8)zloN2~hW0@M#&L(<+(f6JqRpXZ}$B<Um$G(Ria7f*||u^EzU<?sMloBCTNXXIV^W+GGg_Z7dR##TRtGKL-#7O8#DOv^o&#iiam!&J*>(WuX}9+6usUktUw}Q>$olbVngHMGUQjMtHP0aHgY9n8F(xVe(t3k^FnGnSCHIycHzjSultN96PSuy$@2oi23LH^p<|M9&l7v&b~AkFkSwXV`Xj{Btr76{fm^u-?U$7gfIGv)cbOhlFE|$&n&B5?p&ngkBeg-b=6ChFz=2yb)oh5x!=Iu_udJU;g@j#LnV4ttlF3dZ{H=kB_65cG(vQDOX6qn)#NEPG^|ZH6ZOKaR53@y;WNbw&6Z=Q{>&Uo)#pY{I-_7eLMam()~`<l#3I5N;$p^`p)#;PgH~mjw&79S{0FK?x7M_y3D%l*Z*}ar4=pt_6Gm+0mxhIoa+&bZzzmm_%;%Tf2F{_X;r&!V!O5yfIjn!%;7c0ojr5gp1SBuQXwu6G+KWa`L*Hr*s&_xuFMi-cWGbM0>Lg0Ek1ynSo_7eN!E)zv@%*t-Al3_J)9__C)XHK_YGxMTvy78;1=Kru)2#%Vzd(|Ru7uUju&1Ku0+1gUUx+&MFq#=+I#8dek+_=F9oy0B8xm$e+S%0Kt!D&`Fu|!H#W;f@iDf#lw7XdH+D^-2(3>7uTibx;+{q(Sr*R!k=7MePIFZq=e6a}ku$AFI-;#~hOzy-TAtC5$tD?<mXicAO$uIFTGuX^_9lpN;t>|b2V~1?q7m=YIxvWjV;A26`YE)4<v9{U-TV`myG1WV7q{j^y4n8EJ@+xw)5f-oNL9)poiplk<-|H7ZsDlSomCe6z7dyd;4`C-B3}W&T0qHh%SduUc7C|9G(}tvQD38-AqP5WOZHeaVFV#Ua$v5HU3>qYy1Uq{wgrmw3m3fxax$qa410W_weS)c$PMxUCwa->%dynvQ@={NvwB?NJ#=gJClcLtJ$;hH!4{(tM0m9_2b4z(gOmQtBrVB$q`=LCqAlAp=M71WYWDr@T!XgX@>+ZbLk6H7gW#Po{#7RSZ7l7C-XDePQ^_nUZ=O%PJk@JWEW|6ryb%1t!$OgzcoNh=w#P1CfGQ%o|M|-gsZb+r_>}=K!L#|1f4@QzWXVep*fE9KG(syXX<kowzv=_HW+D<QD+^ogVPSLvdqy>Bl{AT1AXTkZ<ZvNSJXErypOU>(Wh<=)0A<Xv#HyYbSA(xJW?RYK<lSAv0)>uykFov51DZU!3K;*5HE4d9@$1DY&FB_g0%r*MddU2t3A*Uo=nHe|W&}j`6_&Fh0BXJR>3U1C%8AxXUwiLxeU|3ft?BCSq!$Ol)0dhFcp(C>O_MI=;oMPXhs$hME%pVC@pmSk7PdYSQu9wyIzHdF^sQ)uL5!@R$bM^of5_dXOj5i_Qm9S}MXRDD)xJCJZNy5Y|T#BZp_(=lyN6W-#Ccm>Z5g+4I7NEOy)%Glb3cd)<N<8u)`}et+F=TOwqac^^c7(hN`iVd$39Rg3DMNz4&1=poS;~5g8(5AY!b+%)s(8Kr+Ba-ijGD7%PCbLe#N$DB8%EnM#Lz6Co7sjp3r=O`L-i&C1DN-R!ZeL)Bz*amCxYqvB$2XX(e{7Z9uzVG8;+oiRzplP(@(4MeV$VibQG^mBC6>(CVs%m?(wGhB2Wlv-$#m#rho8*(dtxzCp^rRsG3pVW*sZ;FR%870nE0lBlJH)IE&8;ERg=#iM;HQ^8qv0p}Jj%QJXaHvYbl>eOk0J)V|d%8}hNNSYT?dYLvQC%-sZ@N`SI0;JwUmuGm*w9r0`WLfR2H{NGv{Q3EF|q~es;w7ghcA-9h;{Zo|eExP5Vad4299(l0x?12KpCDB7Eqasl*4y4_!JByt7d^iU^G~SK*7S)22hJH*I{-t3V!+R5jNa99Ytk?-%E8!GnGC+K%4#*d3zkXPB=rz2QiuQ@EBX#P`V7VD=Cb9G+b?=y&GqB)Xp=@jUy%sX2%DRW5%w`NhZ$=K#e!UHSq`}xen*eorzVJ9!2Jf8HG7Rakc9-bIm{IQ>9GvV$iu_1%I0zfZ%)yWMWy$0WO4>Bg6zodj^lpPZ^h-+J7g@20p=IGsd(GC5N5d-)<BveNvmogS^Doe(TLJGj4v5F7#aTg!VzYS?ls>7#T1;Cp^pV19T?ENsVx4c2yH+wU)<8nAXfUgy44X7(fS+PH7K?tl>31P}p-SYO**e*3+(2s`x<8IqNs+<?ux2?3>{YS9Ba-2NfM!**+2JyQt0~P-62A=9&@Qw4%0NlEM?$uMB9vC-Wa0#m;{MDfO}bf?t2=94FvGk~ELMZ!hLa9EpF!@JXvPkRt94ASQ|Ar832;x+JGe7VFH^eF?#}ZUTEig;Ls_a(j;MrK>c0vk-C87oTkc*hTNTr0?@?Sb$<AaG#yks6{%kGH;TD;I4#(i|tQ8LJ3-bTlr9alCtX+1AT3|YEjL>zNBB0~bTOX0UYNg=;hm0jny)_yt;96tEADieicEUHHi`Gwuu8^ps&5ZLnMZ@eJeiP@E8ux&h&Gu5JlkoBut-X|FK+3cf8f?c+-y(A5kVH~)FYR|4lcYdQySHrWtumovY6J7Zhx3JOn|(cE9!u$()51StvSFCmq<rt#reD`n#T{RkvA)@HF-mO}<MPDdRbu4#q&t44QMR(5?rj;9-J#!MLDz8AB=tb4$sDnYfZOW`Z5jD}eg($5>r07R<*}h+4P09OSeYNGhX~#1(6X4;5rG1({td!)ilbrwooLiT??SI>cx9^(PzP248Wlpgn-GJc+rn1Rps;Zibt*6M+p<CVRwFG1``WVSgK_AnVG>%WA>F=%+6ls$<9;;I#nHJ@27e_&FXyPaL8|tLnZ19L7Pikl5QSk84>)yXgWU$~v?N-?@Z{t&+J^v&8NLx%<12BEo`5vfvqBxQoT#}t3EyQU#xFfx==bwnId!tclRi3}MrXw2%$z=ct8~qmI0N4DeAB0E=PNk@&m5lk)a#OKhdxg3Wy3SYWQX>T5D}96j(3JbLshf()=O9fiiOLSmJQ`KqD`;5J>@wIpgY;25TA%@bNS|@kp*V}ch&mEfqQR?qbNDJVglSQ7k3XFjQ~TvaP_Wi7^$*WX^V$T+;~=P9|u=H7lM;}Jt=|qu!O0Cj^j$0{Ye-fKina^YzN3zr3g}E%+t=Ng&f?~0Yp?Vq(7ifQ@1&`y=D}5Cm1y<E`*JNG`eR|cqu7toVd_EmnXtDw<l8t>;0*M>{sE*Q=-NL$jP+q4e)btGZfg^8~4ku=>UTx^evIcVjvPld0oU3t@qD0xD9kR{}>53BgMJBk5r)(u&~yiFf=jM2!>N}LE%IYc7HJ^WD^%lh2$tUFoJp-Z>DJvx1i!0N^LlddBEwP7|A2NeB39O0=-wRO3ID!P1n5Npg91T<opoCtzJlPE)C=W@KAq6yqVCKoG`={Ltgbz)UcWq+Zuv;w-{kANT7v(E<9x9X}bf0V9z~86i^!cdfO7Hxt?Qx%}CHxkn(G|nAMOUn<<uY1@dQ%9G8mdoi`=)B6iUsSaYx*h$MGsO0Va$Fn&|Y0gK_T4oX-eDtEb@;nDX;7ZQVjgYBmj#xT;Ev}S~X;65N{%2V-6EC(4rszIgZd*R%ma}nW4Q>a@>TqhtPmVZR#YoDzBVbRsV8hBpiyWa{v#Q1JuNMUagqkPLO3kufdN)yjrqV`paSvPi|XadYxv0l}npKoc9Eu!awGZ&T$=suVVqGSJO5b}Aj_*E#>^16HmC0K8SXmvXqWblU<h(O9HzYv_7dB70`w#p6x>SR(MJV$FJktFNpZa`&wDYlTF%;aSH`wpVr6XxJP>G+^&yacg+4U=F-+*RHtr^{EuN}koLK!ZfcQ(5AXk&`Mh82ykhvu-eo(9wSkUs*pY^EXn9D%jc#ChbYf?0AE%S#%iGWI|B1C7DKzdp|P(6$^q{j#(wI+0FCH{YK)@$^WvBex~(gC>cX~>Av}$M@#veO>|!C@4gR>8gGQE5IQaToCP-vEsaq1N_1)#skjt{VfI{ouMhNgrX3#8B45j=yQ#pF`)&;^z*@f(`^4T|<$I@R3!Bg&U!kiMF1zYgSBBIfRy_(@Wm<}+y$qUWQ_jsGzYMJ>?sSiQXEdx+>gZ%I`E?M?IF95eO_4+$il>H#as-J33@L$j-DbyM8bJI$qAeEJsrKrV)3sqisJbnw_J(u4x%@`v85^7Pg4d~%lM!TBvv`cTy9kor6Wm|{+2rrZ%API~JAavUC|%H^Bi4PL6k#O&#lj>du|_2xG;gNz3U9wqNpW!sFyj=0g+iT<I+f%|3-4lLFaK}?#dp$+cyl6qC@)M<i8o-|;7iKw;@F3teAwe&<zyhO4pD37$WhYBm&$Bj#`589m9{ccv0~?<hLy<36ogbDom9jNnx+kHglcMkgPDevm9vjGG@EC>aD=_0fUpJpXKjXgFpTbEvMm7h4rBGmA<SuiC=9PDWS%p?e#Abel@gkmv#t1n!SWES3)n1IUA%y$FHsMCUDX$m8VclCpqi$%VS)5E!|w$;AM#GLFuMt%VB;_E&BHWSziL?XFBg1SbyYs77$d;@V`I9c;6bsakic#K-r{C}M%*L79f1krRbf^9ADL!;!k9o+oHc$4F?UjulYS*4b;BOiHB~3n_2f(aguU=@DMhKf&n1y1DM4^XL%s`n1|0U;13$><yg55}Iu63*SeArlO<E4vIjF8tzfQp<VNPDEH8t<-=i#@h7d}xnEJR%n5vEqEfY(HaSbK^2$`&K_;8~Zvczi}$rlJ|Rv~tj2P(`+)N?ow)6yd7R(5LvHX4-9v4ozhMin>cP-veLW$=v?@6KidvP{2+cz@69ni9!>4x12syo$hVIW4DlCb?(t&jgorJ&!$A;$EZ`_0D7KPM#l{z4JE&lG=X!>5;$lXd`VQ1z|pBrJ14}gBHaZJ_l!?oVA^O8^@Q~XQ6h7V492gP=S_v!I%ru!NIvImD6r?lCyjV;JngXEJ@To!B_wzHE@e67TkA!ki04IikJhg9h(|y03A_DDhx9Ne5tnKxOPa5%fG+tsT3h|ZH{uiivWdvK1&Uf=P$Z>Q`;Qy}qqYvN>~&=#(sUgtDvgn$Ia{BV9rEp`W>7AJ;kSMAT(<Fc;k}s(34-X-l_n9+_amY$Y7H`FqQ+LPHceJ!+o2oinV|T*)0Uw}c?>+zLl~NPNW`oADgufGTyAlF@E@2EBKe*IR^ii{c+N=2tG$RQhOh@CZ)@9APNmxYs#voU^N1h$H%y&Hp+Ouw^%;JVB_b<~B;TYq=qVLJ2vF5WKkg5bvHB6JJb;8ik7PebF{t;ZLo$Uy&jS9~({H#m@xUoPf_(cXc@gBtT%x@{Q&n{sZ}^Y$W;a`lLcIz=#%X2c2nRtv&@Dt!IPa$(r5}_Z5ct)&M|ddgU;@8K!fD8LHBZbR66qWJ6O^FnmpZbBECp&07DaP9-v}`i&+Gc>L3dSr>-o-=2EMn%drThRo^Omk3CVfyF)?`%@PR7ne5O8Vxz4={`q>MF=eCb-`MAK^l?DJ)1&}6|ps<W6iUz@!XapY-#~+zJdZb~3WTHxPc11b&n;;g<I62T{FEx_dfdHyuFf??Pu5P{ZD#4p^$l2D-Kr~_!N30<@?*P?8-3iykl-@;5VI#JhcBxOJMeaFdR0YX(+RiLAi5w>jS1SzbY(gUc)lPxHH}0FW|Kr~v?t?y43W-()$)u?)cl(MMZ2l3mS~Co%*3XcGl|{gey@^h?v6_~_CtkX6GlCr9d$<Kc2YoM9qA}70XnxEk78ZWyB2d<KuQx{q00C?o*4Np{$VbRG)P*4qLq+|hUMg4Y%1h@0*i^WoWs)275aqc$yku9UW}d#gx1fIM|FJb$_<j_ofyT>Q&n&Qkz`BwhN&e9#OF4ES=cL*)#gN0<EEo^dYAQPw4H^UBTh|3D>H>Dp0+^ojFXYKnHM6rOo^_3}FOUoYHv+l!SDx`$hnJlLGvX(5Z>#zC_49vuQVB=w;Az#KVy+jK^EGxRToOg&)tC{H54zeKPU$7M0AP?+W_%NrS5E-`>VEAYNs*C(14gMkyWJIU=YvtOvCiurjc{OmePdsj!lcsS2WSJj9#bPHOOzF&;{b!_KYaXTo_f$pz=r6yfe`%CDfSd&z@vGm4&g#z!hddneiM-6<q9){tQ}|AhPe%lRCub2<`n(}Qqhh8(EJqO@ko+x<fRRPZy6g_f2wCO`ckyf)AQ366Xv}L4dLzVN3)`0!n>b|xR@&F6O{IeLw@jh2L$#pqw>J3zq=Al&0Mp+yRM!9quDnpwe-j&w`VMlb6xvp4-|3h5}e#h5J-APzR|>b0`{XL0u4w6G--sw5;!kKKvdT#kaoFqs1J<t#o$~t6SUF;pR{Zzg;3_oZ4J&@>8mC1-a)%f_9k_rN#`wn@HG<JIgjhKL1aFsRUcAOz0wnxIYfh{&Oge(XvmFC!K;3~<#oC3`MjP2biHwfBCTaZ*w4-~(tc=Q#ijC2gD(hY{xruQJ<z7tEmKz-DIfgn6E;4x4vleL-%w~GaC%EYY{*n(CBkip2F({e!|ox07r4n=wtR`oJ67A!OuJ^sU-^dfq_uXJI3R@?-bQ}D;BOd~6_*}olL5pW<nuhUQ!=1n>d+EZk=sLLxCE|Ydmvk^Ck!;p)dDHMD2v**Mu{%KlO`5AkVg$ZQ!t;b``B#g$RUXQ?t0J6o%{v1@G2M{L%!C~Uuh>Ogy9pezvW7`ezZeyG^z-o@=jVEtP#uFBY9^qR!rx$Oj@bq*ldFE0i!ESI|eS<8}hZm7^QbH|I_F#!3Y^>(THJfqz5u;Nb6Lx1#*aP!FL*$$6^Gf%cP=|oJ{LgxPz`ms;ODKbMt+XuT{QX0&<#z4CaA#wNbE{a}R2zG-+v?IO$4f%4eeD0~#kmD=rQ{NB<r;GsABcq%wQ2IEbhF9qPm@>4x|fj?&EvCmLO6Umd=NX+Q{AbUiY(HEc{5swq6GN(x!>_aY8CNZmNTvmnr->npqjksrUB63l<$L<(hzFt&6{Z7`?pP~nP}EmJjD&j@aD^4lHJB`M}56(byyzO%$RsTr4-#(Tvi&H4pe3Xa|#?35peH2)}%_2Z&0FGen!3|2sTSeX$60J>(&6Nz*c7(YWJcmipd!;QCNfCj_LI~t_v_CKbT8a)XGS#{Hx*TQ1Cv93j1KitjriwI%xMWlIt#7hM?DlCI2xW<@%+H(nOl=wkbl3XwsXiioTDO$&-Pa^INX-V)4reh$z0=TaABrots?&xo_b<>t^NQZ8Z+wzZXD)l_*K$LH31A}>kbFi%aDz)2FD$Q-t*oTrQ$8-C?5(}=69WEz(z&)p*kBooBw{Mv{FwTeyRp3+l%LDG)th*BKC&=l&aa`je22~6t!;sw7#~n5t|3xuF=618Hc!z(iL#3eYX>Y#jIQ-L54ua!n5_FHDDP^e1@v}Tt0@gBPmcuORFj~}>F2n-d7f18iovLQs(2cYpcUAK<b}+Mali+Yoy!mtqngsw<IOJW06q8Q4Kg(6q=?Utb<>~K&TzHOtN-j)<19$^1&Ld|+P0ZK3>LgmnPea}ma#st(5I^9Wy?$Vx2^Y$iN`i7dI*PI&4RcTeet9D^PsPQQ@KFX1cLf;~VN6>?M*<c{(n1Qn1nN7VoiUhjOF}%tfnb5kdMD2E_e8U?r>vw1fwfS!AfK$KI``6Pk6m@t=TR&=7=@4<&z8ES;3P}9SwCnmCIzO`5G0M%YT)<Mc{_QcNHR+QNW3S~f-qUni(NEg0-bY;P~&Vf#RVTMc&+=jum^a^qv$mztlmf+JF76o%y$h+0;R$&{1}JdCAregur(<&N+vX8%wg*XuBUat%IPo^<8k|N$RVhFmUedg{aZc8VuK<|RSW?|6cDi~Z?|~hd}XL}I^7fiQFjn~^0%YWIU2k4w0KA3%xf#nSx506Nde6SFNJ5z%R+J;(M&BHYpRpj7jiI?I;QA=OR@P5yR(oG&B^E`gWT9<g;Z#|vVk#s)}^x^^%y!2+y)^w_8R>RMRg0wH`2eaL}B&3k8e<o1sT`ihR-~V4Ph%S`RE9O>$R%6H=HF%CG6{s`H%u4A+PX<X2ttChfkMjdg=(7*MQl%1=~)6{Zk4jm{tk_x9=2lc!gF}aa@bIRWiWRl8p>!`Tw~;C|1O~>Uc$-qQt%R_qvWte0Ti4=@$2>T_k^>^XwI=V=Xm_Znl%a2PrA|E&#)XSFPp<*I5iua}!RhY^g&j;}XvD&}(*`!%P^~W^tvO5AT_wiJ16~+9r_5#hnRgVv4KoA1d`9Kgdx!CXbdR@ab9HQXC|6&ylX;2AXC{nxAe$Mxw$`Bq}Sg<m%gLviNIzD0<$OoA)h&)usL6`81}g#M}2x5+UFFvwm5z=R>Zk2RskIg*X1D{^e-H4ytL>fY~K~1%`~{B@jR+1oUHt>@bqEGFhB7(*CbWkoIyQ6^+RO_Al{l00nZubL|TW2rh^{LUSoum#pCJcLJR1&EmxQtI5*hjd&`fC>2t=WqkfS2M*+yRzdj(F#^CkWVA#w5!w#m1%(N5TEMX(bI%tD#=(*Mw=a!id?IjNMiEX1Vt${=XxZ~jkKip90G#fGmYD%;Iz6ddy|UggYFR#F$pO><Dsb?N{#0o(nslVOnSQhw-8bl?;0{myPvLSLH(q<;vVnOj4StW<N7qukFgp{SUSOV8K8S15bk-k+Mt@A;YxpB%2ls1Kq4j$zYLWacp_o5FI_It)RdV3GQY6&kKczc;4>tF04ziGck1(wcmLMy{GF&-^8%BWrZNdJUZu!BTZk6}67Pw~S%%9d@kZ@>?-D8dleSK?{zD1XRa*aEA)$}_;w@b&Gb}D&;U>4_O!6CQ{Ti3%$9RqX!HL2v0`EvHul$0!EYsDl{T*>v#YDNAb2MEpD=-beWrUG~w4pB+|vW<GYp+~#7!9-kAJi5AiBQ=)i&5-p51pKUnf@A~A*WTH&=Ox#}FMgEz@vVGLnUP||tNX=owKPOW@-vYG4X!i+Y-M}@Phd%)ablip+A1c(K@CyuEi@YoPR?TjU6&@FUGw#*VuDKPV~wB%;!Un{@EYdKVPx+-n))oP^(`56YY;e?V4b?r-FVgD8YAlvR_recbY9iM#o$iYYrq~0ITxQunfu`aNZZ9|h*sBTLG2Uz^SF9HnX=1EafWIg-&Pf>A@sg2v_EwXX*X^^vSe&~Q1BR<&l)9wERvlS8e~(%uRoW7ApA&M5k&<N<b0`(4WHN$q61B<+y-P)htPi2KB%~Y30_G)ZQk{v#;DWUz?91oU5IV-dOZ%jP+xO=C{*lQMGAZGL;GF)jWKISF0gj9@_qa>%MnV$&w>%9vGWynRLZ5AzANF%{%8x2z?I4t8@201w{mxugT1rF1c6Jv>!Ue$7XLrq{DW?XR6}TdUv7zeIi+ax+#4Z^hTKH;61hK@)RDvOSLRkpkkl8J#3K-~pD(L`WAqCcdF0kK<tGl@H1O^*tL)t-)NSDNPDmz&VnY&cItt;I@TLe&T&!4@N+dl)*gGD?z0fuzdLSK|Jc`x~cwig@8)Ui_xSE(j(%w^G3_~ehU_3|sMTJFCqg9CU1YIvgP8bNP4@X!=2933C8fV@_BIzPTXd}(8TTl1%WH#}zP~aTdKTGQYP`H|}7OfE5yl|tYK&*{cGl@Gye`8?{Yi*8Z6#xty9Nx0f09>JR{+y_Xl=|w;t;M~(`ze_$b>NqcW(N9MS`Zw7Vgy7*DvmYvlL4^NhooQVCnfD*Y2I~ryk@R#2^6;0_*%ArEqMu)DLdU*4S?B@KAINKY*YTaD7hq#f}eZ^G$h}{-YQ$~=DL5sB*Dm`qAh_3_;Y_cw7fw<OEOq0O#KqlU}2_gTL}jpsAIVgf?c7-Ki#ZwRNUm34b2ZDXAY*<LR6xy4Aaw3=2OVPW!Y_9KUly9(a~<0ZQw%@2|-S=5CG-Ji8?8}Q!SDDkQb<@J?qmJMnVh?Pbyj2>UU220jtsc&W;w2_;uc_ieNVo{>azQyAlIhYVSDq)ur77V$XMrqVBapC-6d8&(N9=#;jvh0^3bOIK7-z)X-Lk7z+MP_XbXR3Y^h28H*8SVZgBLF%aCfWU9I}*<Exy*+ekJHHk9ihwE52rmO#B;@I~aEpm}=#8(3z15?)+RMAvZt1UD>W`u5b<VSSQIg=7T#D^wLixYoEhS*5>EOOPN@Z)bTqz)S={j1QRavak`Zj5M<NJcm+x)jNll9~JJyo*4EIpm<J1g(g5mdXZ1E@tAz)iMv(^!ku2wgawr<|3(5jpC8D<e2i;LIcXrFd)`XTViMCyvvNnG!$gT;>^??p0{5Ke&}j{k{dj%8Sx2+_kXT0J>0j4h7rwn<&+f|;7cD|U>q?JS@a`Qa>HFo^HfHh(Wz*s$?A;opRCfO^c+?1-*lUGhb$s@2RCHJ+IGcG2zMAF4;EvwRwrn<J=V;sSgKRJhBdHa(as_fdr}u_(x{juxgkPJ0$xApM-hd>^OQugXm8vGN5=pZ%rxWX9`yDP3od-gIKLOxSv=}IM+PR+KIG?1yTU(fQVi{bSwv!uLmVP28)N)C*IUivlGH$b03DZoMh+v3rr~oWWDShWi_k+Ozf-HNUI2y{&HgPS_~V2##e8$n_<M;P&jvj0l#2EIG}y34k&ZGvW>}Y=#;f98Hl<y8z|dPb#g2#g<uGz;C%H)X738f_6AX*_ku!&ld9^P_;%>ZtjbyuX>|rPCJWU(E=tKGN)_>X^<Lhb^ik)Dpoam@T7Z_!@wP*OB_dVzXKo92VD#f3;GETJ4=QT;eozO@|X?daR&uy*8H{$I+-_DReP=%{EwAyg!*oGkW&skn#5IJ^g{auk@#{|xK%e-zoj<%c!6NRI3te_usa;t$fXHaKBtnn;zYN<=L5i6Bu@~U|*m1OU^PnqG6yRJ=R1STQMI0G|eYeB`C!M>h<$|xgfxDs-&xKed8afRfKJZZv3fS(6k58Q6kcA7Qg^60D6g@~n45ta4OBM{8Pt&CR0I26?`#`B<Hp8AO81C_*dHgizxEGJEYhW`CrG^=o19>h~-6gXHKb2WXdkUA5oI<!eadS)L_OGM8pVsKYAJX^4-mjs`QT=T<bQ@k0=0BZiAv`2@4C{=`@qZ~ko*>4U`P(2#rel0mujVlEOGy2Y=xe!7>R%><ZnG1M=^6UIKA{=Ib0rGD8on1G7cV0y3O@t#0!ju4Sy2k{58{Xlp(zW|^tL`owDHz2GLInBdVlvarkz<<Iz9pVlW_fG&vmEw~6zm&Aoh?=~w?TF_IzjaIZB0Dc94*H-pdC~lAi$kV?$QO==VXGDS+o+eRYaorp$Bjx5unn%8FyU`*DhquaUUtjDZip(ta+;94UW@+wfT)n$KgHY2-Sp0)VDD`KJEWU23eB`i2z}=U1pmll^SJ1>c^`W)1>uDAK)<`H?eA0ZC=0|ZWDR4tAPCf31L-f192}L2|?8LJp(DAzD~QWi)wsu*`1hw>U9uA0SjfDmhV!)+-@hcCFlJoVTE?<$Xx>+ES`4qQ;~W2Bec9`PuPYQH!-Gk4(SMQjVANsxKY<h7)CPzGwJWX`l79l2@^${0r!ATSjM=L0nIz4B!0!q?06VUqOdwGYHx(z1>=y0E~m4<63-m7#0S}vs7o4!H3@uQ;2Gfsy)`K>N)#)bJPG2sbA?zcA4g@~=jzUxEV#OUJE$u4*=YvX@IkLoqSb&_p{GUxLk7tG)}ZA2P*`R>fr%XpDIF&*%ON!XIV!<$5S;(_&yU%ml)rHL>ysO#-A+!W$1I2b(jmN3FAPa};KHSUM(9V3-k0RrdsO2O9vZ<>V~;Kc;Mzfuxm;j)Q?=H(!Ck9>(|*#_>;EUd?G*}`i?O?r>*^*5x?BiUx6<;jKJ7ahPc>~U7tdgU)9*WnanWJfU5rieqiQ51xa=_^=Ou&Rlf}G~D#`25I|f@6)||*trRFhiuKT(!SW{UW5oJfmYxnm127cM7+IwV44)8azzW6%*UAil=HDR~={F{%zlp<>98_G&9n=8d%o9In=0l%e&xpJ)q;<+h!JHFw+Aq>8ZgbPR6*k*q@n#h7kW|am1|K@i%H7W_iw4f1D;?x*{2+dnS@b1rqZ_B;H=eQ4ykuGI2WXFPGY(&4h6K)Qw94MHYz%0)e3tf2F1jRy&5kUZf(>QUab%Vuped=8T-9+XJ3#T!mgj)cM@#*wTFK4X`tSYR}fDN}$z(K~==ryN=PR$1#NNAr@e9A#pc$NJf5u<9zljRYK%U&7|Kz~w^nZ=3~GF7UJN9CAsT2?3}<8G}o*Lv=*@bZ1BkX_(0aRywrIsTCa;xNN>dv<uYfN0+fKuUxZ+Ns)X3|D2Nic_+EjtE=@3c1<xg0^E0xUAQzgRApPI7I&`U<ne16U%h$=X!=t`nbd+!8NK64o@=qA|062SSlS!5j$xG1hz|C<A4>=uce?O17@&<R!JDYql$@CGqLILd?MDF+uK%JZE+lA>d9k)<>w5XR7czYL8}I<+H#Cw-6y<yU)*lhCygQXn8u|WHpx0hAZ!d7(BUlvvx=~kERN-5{j}>c+_GTK3_&-{GkSHN*<Yd=P&BURXp>&869~cDV=2MCeeGh04=~QiCJC){gs(PY<*+6}tJsW+Gdi)l&D=h(DNV?wEm8xGMFJ22h8fr<acdYjA=>g}o_0lpxXm*<?w99P=Axf}xHWuQmGfM>;!^NEnnhTiqf-%qH2+{{3M_5?r>~w(mgzj^JYj;BBGY&9Z3bRwWo|P&41pj})L)iFg464f?S!yu3(XSaWP9KR9<unRyR0s9D6HZh>z4hxi8XK3gkbk~ZWNeOD}w!<703u*qI)Q5&Vn>wol_+6sPK&RoY-<En2$3m2b-DKFjT_BZ-Z_VeF_TgN2wFQRMI%RE`&UEc&E}R8ypQVvF0+_jlaoV)jcWi*wWq1xsGUZ-8jg<<O?<26iSlp(T*4R88i+eA|lQYIv3;gx^9Ym6aDdaN?9OOi_V8$<CmP)bWTu&K<ATk7c_s+23&rG65+u|`JoO6R*`jOryiQkxi+7!&t4gH4nPN-v1YFfPIgw1K5>qQ8Z?^ZPhpi=i1hxXoi7<J?UHqvY(6yw*BWd}#7WOeK#Q6Qk<DrOruc(@YXmv{X-ip?KR%6Mcp9);t{oi(FNx{%V=7hTv5$GLTuTtCh#Q!;vp3j|a2mfLlN?-Xdg@B2&u%$DH7wV3Ff4N_sX4r#Z7C{?t}5KXqyT9<`-j>=v^z#G`US7EJz{?>dVQ_MR!Uq?auu?SuaPi-<Okb((c}Eyjx@%bm)I@cCqA8|oWZ<9_fMXJ8g)()<&aJs3*W}_1GnC_mlso-F||x0MGa+DjRlV}Nj6H3^kk*h`@D8h)FqRhS8mVuY?hAqC!W_VmSKxChSDs7m4LtNlygFq>?Km=h*C|nq39YX)#4{DAO4XnhdsmLow}vtn-~%VBb{{vgyWBUSJqBJO{k`QYU5uS;P;h*9$b<Svbb#56&liar(p~3>S*+RL&bLa9>LfJb7#I;He11G92g~Q_u#C}d(8%QG*z0{YF^O+g%ecfx|bT!S`B;ll7`fp|HNyn7sgh)hzz@lty1}bn!Gk{#8tWHxbvo*qLcC)kp@^F-0%KT$93YBR=8UbBtUdjTUU)h(#vJ19OIlsXL6_hBu@{jET&})Rz*Exwv|s!)EZOR*F=NkJ%2IAJ#rqtF%S68j%nMX{yN#zZG1k;z;ppF^0?9#ZqsS4Ds6fU&SrwzAILy7Oec(hN!G+QrCxylHU!P45cTwsI3z<wu|+t`P-_$6M7gD+^@gdSC!bGy*<KdlAZll5)v{@Kco2Lrkdsqz_Ai#HK2-Z>lnQ?~0ko1+aD)Ik8AM_{03UfU6Y+#}^9d0YmdHL~GM^#tnr)#vH-w@g-=7lQA$>MRg#N^8tz!6W>iF01{Rs`@GKaN<31i8a1B2Ef>|d>)E;e`jOG76V^Hbiet<ZWAiQ!8zsceM4ge6&nhH!8hz8aK7HcOH=CT0PiI&rl!g_)R>F4p65PR3xt5AoVc&g$MJ15C0^9|mopWot*3GnSHwkqE9?GnAr#`qW|ZoFB8+QnbAIV`n8|nGZ$0P=}yQ{utho8(&FE9GLt?ESMn=ki$!bC%s-UrkS<KjbN!Zg{Dyw$A4m>A$AI`%LkGE16*=&qC5WKHQ_2+Ox){LFJEtb%90mecK|O|_bG!;+J9~qlwsS=$99@VCYT4CTkIRVaE?L1;yu{H4@=7JDht#52_mN#IWPE(L0+rnvHSE?khW(&7n9{RK<eIne_wrkP?Ylm(D8V#ySf@WB}kv740F^32`y@sZ`V9RCR&0`EiuH_eZpk4F(?2jF-(9jLSy)e$p?sU7Qq9U@{zKn8S?4uF-(PzXh&<HIt^%>tQybkq4#n?!E0DTci()c|KEHD13bUX?!v^Sje2mzeh&Nx@<u<YA}xN=z~2j_X1Eyuw5^$lZ0vj)=+YG*n5UvM4ivN3#z|*wiZ`NzWnxZ%q6_35V@ag3p*G+=>j2(|cR1>NZ<}i11>dN*{hu)3<pQzpL|r3gu$VA?ic0gM-@f=vWZZH?fhB7h;}R<OcG-YuZ3D^+CLlap*t5pPlE!HW2rsi|Kh4tCYC$b%Z4lEch%$_qz)92n0L4-61qMn+Yy*;|Lq8!t*Hlx4oyN?n5l$P4Pp%$p2@%QxTXwfA%2!J~N$*;_J+(ON8h&|9c{pjeAJ0L|zkdFvR(sd=ODV&5qY>qG+7;*jtc&4&rXD43*zxY6q50n#Vd-q|%(3y%yLfmAowhd17hCVU?=aNl!<cw4A5&L0=ITB#bn(`fxqaOdy;<$!5pXs93IBQVpb}O1e4#kQcX)Q-kA>q5UQzY4t7aF>I754A6=}dN7X0#kgt8%Nk<h2vRsZ#Asj53mQY>4y7{4P$`$vLm=wkF)uhDO21coN;V|%l;n{kN=DT`)jhow#!*C!0WxPH^bq(Sb`@B=x{F1R?sM*kJ;$lej)J<~{Mpnx@e`%tm!_=u^M-W)P8j+$ejWrv3zM^;<2)j(LdMCGaUmtl?ARW5a2so4+dqfV%aJ@H$PR`b!n>ziEUJUhq-S0d)$QxR8y<n4oF;YL9~wD2Gt;y*u7tUu8NKHev<^}0|308G5*e*h>g{q)WXY1Q))@w^-uUbHOj&S3(Yu@m`-tubT1PRrfCC1T#ARheZxsOv$nm~nHnPXHPRcEoojJZ1B3EXEQ_@|t4=Pn%>6mPl3|4hRHcq{fUidSJ{3qjGK_%qhHmRBpYpjlf8KBonBIGlNuGw~Y;5J%j_*F+xf0_~)VQ0up*dLZIAn3;ezlNAXuldFs)5>Axd|>8t$0B^@ePwkp?>Ux}I}ClMsH9dVq9)|+JTO)FS`z%1{0{*!miKm)(;Z+@R+ty=$=+D};&29lWBnJMj0xdTLzgq<->u=r87*5~>0tep~XP&sBBU*DbXNQk>-jq{AFu_k_-_;D=cCFjGxxKM!REK`~2p*pbre;_3BF0|k_LVn+CtF~=hGS?C;00eaG*u!T4d_#A0bFh5ra+s6N@cphZuY0lo{*A5e!IDFAACa2{IH822qWs4_;{IV>;kAF4{<gR`HBGu)QC<Pu&Y?dbgmjk-6NHCR1H2cH$Gr;dh;Oii%KAp}-{Mq5kE_(FCX!|yP(x*|VV8pyvZ!}C7NL6fGcqOT0g;91ZW^`S+)Z`>2Wb<dhe+aWxI<m-2p<<}RB;SiR3Jo~FRmdNxAZS>m?oDAn#q_P%Ug_8Zs8;i&$ahAEMK%t_dQ!|*J-NaJf|riH0*oHd!p+%+1N3iuy?|Y243e0Ld%m$QW=Y$NT@xL)_KYD?X%4M*uEt&XXwd(C`Sn?X%<TluK)hZT@GK{Mj??&(t<RKhaB6ae_Z~c7&15COPha+EdHXRMCmIHmz+=wSH0Z(B%7j)4npNo_=Boyhp40b-Bm?lV}BGodJJd#;+5PB#kt{Uce|>Y;^$fW^VJeZ(ieS42$rs7tu_)XmXy&j2jO@Y&5=KV_L);$Zy_A9H!@)zDW1PH-~>dUMREi6yN!nhRlz@6=UI`839z@vbh7N+1Xfk-nV&lauw7vIRej`h{^BHzl3=WB$@QVgdRp7eg#xALO!cvq!pXF%r>jf<`D0~_8U=zz&W;t%!!~H6%gAv4AcXiK8SK|zjxItWm^OI)WA?ZOdINacUu7mEwtdYLCy79RH;B+eOFD^VN6kRzg-)4F&uDS_Dqqc}ma2;-IrSyoC-JV&=02~jvg7b<NQnJo0wm*xQ@K3~%;wPQXz^A1@@v^mN>Z$)7!6@Vrm&qSl4!4Iro@Km2@Se7lq-JPoQ+rW{?bG@&ZMYVBpP&*mYDCj3Iw(-$PL=S3-nlL!|zed+{;s=ELqY)h5|5h|A1t9QO1h6egJ#8^_Y^_iC;OJ5R-o8y*E`~agU*VKc^u)Go~I=Bc5lws%EG&iurawcgZyjC8Jtt$Pyp{S$!QyfPV$DCIxCWC_=BWu?U?~TiiEgQZvbg4N?n<#g-?YAL4fmvDW3yzuPh`FJ5`=;5|>{HTE%nnbY0*sgszg%X~dm$)x-%5DTBR1TE75t<*!*M9gP$Ug`C{v0TLs03H@snLCS`o}fi3!bv{2*tk%@@~>3QT0VU0OCp4j4PJlg70mpkA<oLgK;Z6w_KGz-IjYx1#LPatfx@A$???}!#>5n(p6<OlBbcYoyp;Z5M|Z4x!4#q<_;`ZvYSG*m9*rTH^2JHIJsWC4X#QwY{C_XqGy#jl0O#f_4s=e!5s7Fh2kG4nmVx{JY758-cl*yDp%1HQw2-=NEqNvGK#a5J<uKuYoIoj23-O(;q43nyiAGj*+B6I`eu4_(zfOTGk5&c<rFIZLyFa^HHuSpoVd>g;O}d)ORij%tV;2zvoD^9gjmZ@x#4`C=WmSmIhEyQF7qUsl95yTj57&S;(-IuchaQaT8Oe1dJD0zx<dphuZ7&$A;H6m^1wr18H6!ZRIdVTzs-+|VS=aLs^PF1hpl;JDUukE966m9P40P4_DPDJ_CR0PReW2%2|L-7Q4lZStd|5HceKd{MZGb)gAeeF}A4ree+iO&xl_jP=CEFCB4!QuUI(cIfKVpQKm6Z6KzfkRwfYK6RiQ;q#gx|>c0a~3HR6T<cQ8o;cj%$h(H-zTGK<ARpvq+Oo(3m1b#Z7<)dd}6UK9+_1@5IR3c;BcmCBQ*jq8Y|lia5Wfw2~?-PV9>_0iD@ltA1paj@Gz@DJjDYIHgr#lFvJNkP?@XPHrE@a5lyP8Z2k$_C$t+FN#VaG#nJO=`dowp>*d!m`u&Gb)8A8-Ppx<6^aIkUC>KMfj}~DL@Bm)1aDJNbDd#Vi%lpviFN#p1<d*xyluWnsb)C7fmcq`YXM6^<H2N8E+-|>{t%uM+kRWJ?Gd4yLnSr5*bX9`sO1Mu4)E7-!#~A=i>q%hASNl(bm0t9jg_2NBI@&HtjX^H01YhVWrwze1`HMk@#eHxcDZ4C5LA+p=-T;FyKuVzNY2)H{@C-(09~-Qo`s1(m8x!V{8C~wr@t6a!y-JOlTgo&LLQ8>;edk1&OF;pwkY4vkElpX#2RoSIDEYFHaY3fNsW{qh`-0V!XVbx;<rQU!u)HAa{3}f3gGAgC#Rtg%Tm1yPPZ$7Ip<4^nYIZSf@Mr@0b>s8Y;R^k>s9L@ddc$+KTIR@*xgM7Z`~3&+Gj&lX*>8&ftZY{D{WQKEX602R)Au4uqeN_u^f)roZ3Drpw+XL#75#T?!vQHZP7If*=3y8-^tu!>1jPK%r9+5rXO!8IejeoU>j+YyXUoM9el>RXvB`ZJhrouU+x8P`|@V&Si3&87i{GXfq~rl)v&Vw@lDelGr{}7M15}Uenm;xXw%dD2^HaLVIhAp)N!%mYR@Cg;b1N7TI-ELSlJCwQ-+vIR<-PA7*QvRPtllzj{sb1ylv7G(*+xhhq73@jT!f+*cGWSng)yFm^u#_>XAERgU6EWC>F~c9j5_g39|sL)MAL&HWR<vpN>qMDTjkJ6k*{K_X^c&Z4Zw_jBJMBHx<%7s-kiJF-^i{A`s&MavbEW?m2wRu>PSDloA3Tk`Brwa`QgQ4A~Yve4sr(NfNM^T=|KegNpw?G`k%?QGk@Kq6wA_S`no`QJlMKqQt^doag}|?!J717M=1!XUIZCUuqyDAdgXvt#itNVor+nFj7LZ^9`egCW*;Ea~r2A7ak~`5HJu_&M;sZX(6UPJ-87Tr)c$}`!6vi{R4utH0`!z*LbuEeX)z?JlvDwNwhT=19^5e!?SJB4&d`302Igv)^lGoaR5~IVN{zhQjU%y9fGTY=XYRT__&vJ^YK1M*y+J<A(UxJN`73(bUo8XLBBX+-~k|FZ~*X>kh&z~{*fpj(-}VCoQ!Z}ZA$Xo&!j{2-XB)Uh`VEAeEc}0PONR(-r}>ImJ=V?`D*yE(eu#&D$2!m0nT{y(3&D`Lc)}hosdKbE%~99B6owvgo#b|h3}Dt;NV%N^cw=~6@+>xxU0Nsg)`i)04nOG9kHA<dpvFP7}0y1Ta9=8A@UR1f8wYqYIFf&u!`*x3Ap)!XKAzmJlXr2#Q3To-Ygl_48u)g{G3=B`O%)7N8BcG_<^7ZWqOOR61dZ8q)b&SQc~3_xSK-XxBozG`*;?Tc2;^S%CGc>$AApyFxk>-GKqSR9aqqU=p4^bY6}3ImFg)uR?-ASS@1me7#nAP0#BnV7A7~A%@N_E+s+~c(93cyM1aJDj<TcTWfLOLk|9$-5TMdXkuf=5*Ml5I)i*CHJPJWPruvSjc)O7+o&arzcR@5Vt#!7M3Hv!_o829&rVV43p%hEY3>ffcSI696XV)O31~#wE!?V23LxH-*iH>$W_(BC=gjf|2R(w1;vISZ71!OZM;?Q;O9o+bIpJSyNY!YvF1|P>n?gC-x)4EAQAETcH+5Ux!3grC;;h#?g8SLqyX9f-maJkFL(N<5)fg7oE4ve=Af~03vkv^*vqSHm7Q*}!GFl;uT;O?$C!zjYRc2VI#_l-K<Hos~KH&5~yxC>&Mab}k<H97-AtFfuATrDh$w`FoH9>{-yux64d*3(H5e1d!mO`rYo6IF7{Bid&o*D#Sa6Hv*PWcqI`Dc0;vYgm58xsmVIn5wdzYDc0!#zIKWi^qxd05J<GxYXA}q6%gwX7BO6RQZFKZsjQG&3<A86o?xeI_7U?1Yr46n?gw`PD8-PXI2T;EH8%21jvSpB2I0TH33^xL>}gH*)si?)-`0T<486zP#L-LHESB@J(tNe3IpE>B4on?<a86{N^_0>s`bKq^NTm2`SSyt1uR1(5StKado*jKB1AMz&0E$S;frAwN3kYVR>XJ=IM^)NoC!dBmC$s)^`>0Fvuo*%=oyAp=C9H_=%S41!l-aXVmpo~I`7cIXG0K%R#e{jYtX(Llc*^jZS}&r<pZq`wk|`BD~ZP&5;~q&NfApG0Fu|IuMB4L{%;-u9!4io(Ez+I^{j4qfQVwTg0igq{>zq5GMwU`u`3Cb54~jAs#$Qs?Xxf<z*RMz^f8Gw^M%tAbZ)cq{SVS$6e*h13V&07N2RVM;e%*;Fah`L3yu3JiP+Hg$uo!hM+E&}tG>15`P%%*$QA-gTe|;iWSwLoj4o>nfBWPbPHa%<QOIi4E3DOiL7+7iD{2xktQap#rtITAKJ5FCT+AYc(pTsj2qK5TxN(W23#MsF9C$Dr>$wf0ChvRoK$jfPPl9loSn22mnT`K*Iv6_3zh_$sUNUm)3zJ@+V>#_%5$?L|)Co=NMMOGH8N>2Rt{@`EU~o*o5f*aX%%13A$G~&$d4WrrV6b6x3Ga~0At6S02ZE1RA|)y??!a#7o^!rOgd#Ye%~pnN1DRbIVNeFO$5JABa*2Q5sHSpo+Q(OF%;9f_oPr;JgoR`yZAVKz?HvxEn0w&Xdp{K}^kvmK)k>Iw;58Uo#=@@I+e}*;x%mouaaF9WvEik}(i9|ZiRo`~eY)w7{OYgV-AWc;!I@x7ILn&raNFO{23#|z<Y))w_Y)5!8w2IeeNIO}B8ckdK805uNTeC$FOpBjn``$8j>qTO)d_xp(w6!`(|%D&h~`>;a(#pQM)IMr(dPR!F)n+Kx<Js^590}o-LX`aD}6x0X5PeFNu{xy{RC5t3na!VdMOXvIrO%>wjJ;vF6HM#(@HQ~*24r2DtcOGc)(=g90P2o+uM^<xHj$Ma+`ZXam!Tv$9Zzg;EWBsFhuQe(YP+o+oe*n-Y}k1Rwb=I@_;KHMq}DzNy7&8pqlS{oc|NbM1XRuN}7|Wil#70pXooGLEY9>-o+^oZvn*cWTb*&;2v&4@?=FKp%?>BA@=bTa^gG8npREPaeKt^<pfXtIMmb~2(w-Ljrsr7U2<pbi7?~$!zq?B6mbPYe?#A8;z$+EiWIw$qA!oCK%^p<YO~!>EBO)W+Hv*BBqj>pL8as0V=leuiw*#nvlf8<YbOv+oP2&NGz<S3p?{GGQZ9E`MVSiiXiPD`Z3!MF@WwHXL6&eVhP#zE1*yOHd?y!GEJl12e+A}%?=z^~LASj2@eeb+eS5wQ_U2fO0@VAFxA)rxy>P?ll40cg;y^=0>+j?2mCMy@y}`@G7&OIQn(yUQKSObpfh8c?C{apIw>RG`SD3lvE|$pT-xK}1NqWbpb04Atc}Djc80myGgS8RFk8WoL<Sp6sMGhL%hOu#Pyg}4aY8_mt3ko5q`r}rPHlQ7JJv&HGlEfg$l89jb=o3r*WdL37iFO=(tR7DeYyNf-ZK@ZP-qYT8Ta`MROXZWhp&6c~^L>0u?T&x$wVh^~Yvq-Egm6vLN=%O_Vsf8gAX=avWHrE55d@{wb>i5mlk?5Cs8i}k!e>md0NCQ!D+UWB##m73&BP^Ioy`9vhz5!M;@>rYuc5cQ84lnP&_B4H2?c~Xxjde+NaB~=?{N5x5ecWPl;>IXDhxs`sF6u#E7VO(ugXZLfh1@H422V0^V%dc?%=E}t6=_-YTd!F2Me>p2;5b}IZZ4+w=@=TwzRCOar5VH{%==H{XKA9u1|wWI2Qa+X3<i1<|MB#48@rfm#HF>YCP}rL8z@IXvol75rN>S3}%JmX`!);)<n!(ioS@27HJMAwZ-u@BxFy8?fkyw<{bVkBo4V<P$o+J!NGnBBw=24kk}@jdE6R&L6E4HS(&es4QaH8zSB^b6T`j&pz-wU#7EvLu4bo=!u~eDIW64nS3RVi0A5&SLDCb01wb?n_h3k84NhDUU<${0^(!_vSOq}NBEd;V+_fBKpg;^b7Cl(~FJJV)y<*mTGD&pI$OJ7Ci%49dsfKX8%!o;HZ3C9zq~Y%6mj|@L6OhuFEdueXH&OkVkKIR5<BcSD0kC(q|5hT%p=woIP)W`i6%>SL3E*e`w3D7wZyxoglbu8Xzvk_S8_1xRDhzagc?w$|(aql=Jbm2nHtu;&{Q*lQpuqBceZOq!pzs)DE3|7HrRkZW{o*<Ul_cn58+znlr8>_BBeE8zI~wK6{Y`%cxz>muJrfCQ%js_O%($hw%MFVQKACm;ck<OyW&K^(f_yt(dF)=KSLe19^YY=tI4<%}P0o%{P+y~Pe|-eHJuf=sxS#5#N3tO`a*g6Qj1v$e=j>@{^MsOAl1U8tO^#khlDG0k7huNVkCvVlAHIc*{5xLo)Vo5?oIM7kt5@tXZ^io;x>VQ(zOU_QR6%I8AVc&j<%Fa8;j)%Cv_<z}rVT-fJFyb^DY2WM^aTW0<rNq?0QMSK$l1LU;qf&rgpU9=%88ws4tAJ(YtLp3H+Es07Or<JM(oxDk+g5@a#=2cCDV_C<JwiMn+DGUZM#&tH9#5uf|+l-_9}j~V`5I4tF(T|Eae&+Z_CvXCik-6r^kLdgK5IwPz8Mm9?dw~a1*oYa-`dDz6xvLiMVhtzny>~iXUdfy7_cJtxI3RJu86uyMFnWFt9Qt#f)a4z#g&+Zl7R5IgFMEPVYSlM+#>0i@}UnhP$y!0dP?D+;mqMxQN?Ts;juR-1Me&Eashc3-2nUEOfPl;-nWy-U$2$lfn-4^cOu-K#y+eT7L`Z8R9*3YZvBYD|S?BW<`7(FZ|^?v!Rch^9pR`KL&W2j$lBr=Sv7be&@hEh>>y7c;wNdBi5?aE6;|b%Q(i<wc{1oGIuF-#L!8qeXqmWc?-X*=h~9beNGc>*YL8-w=VK#=S+GbAMzmE2WCa%YYxf<7CYyt1Hbrl5?OrY({Y{Z%B?{qL88!K>qB%i8%~^bhW}>S&<0^11UFg1$%3esAUMgZ0hDXyr3;)<5@H&WOG4Rse>6{~n?TcwJk!<Hr|_kX=8&rZ+C}?N<v-_vp_}Z6C<#Oj=q_;-hGY+yt8;)t>LeahqBdq!>kcz%p(&*+TG=QxPucM8YCs^?0j>*g{q`u}hC*oF1X(;qk$BP1#OzECm5E`ohH6@JV@~~=?&gVNMi2JNcG956GqC3#i$WGGSMjflv^7MAMln9*(cg*-<N0}s$JReOLj0o{V>dneA^okk(y`C2ToC{#4Erszjej#4hW|7W>TMu2feq~+I6cQ{9$DV<=bST1j`f}uqXS|&fQy{3HYyQBI|EYDm?l?i-lgEC@Th}u#+5Qtih&Uj-fxfEK={WA6+qCo521~Dg1`G?&H13(Vb?R%*nl*xiUu!#dkrbV_}p7f{PzPlsT$dMYcGex$PyF9vGdG>NQ?wi-Nq~5vy1>Ho|T#vhW+P6jV5}532ZP_Z{%JiU_~JY;VT}Ax5f~`m2_Q#f1qqTV|9EmSc3GN*bLQT0P{y;?+p@B@Bk*2u)YkZyi9ZGp5E#9hAnSIxbSoDasxDfB9$lwQs&0_e2*5I<Uh%&QDUEM--Pa1ndR9N>%DKur&m<PdMvPpG|DP%5Mni;FxMX<9?lOT?;Y@C^v>Hnp_qY}lRjIdKpcFl_H=an9S;yhmWFhjQGj)D^wr$myf7XIXy;J206~$Ap1zAhW=^vM^%k6b%94w2ptD2=H&YWu*YE@DH3Yu?>Flt13AZ%ya25Ci0fJ(|5#Uy1j$XgWiaXjPKj@(R<JWK%A?glRSDN8Jgjz*_LmLK`HZGU8r`-=A0PBK<CTL89ld}poKjb+GG8JHFu_a0b=YFN7Sb(I8@t{xpf4GUyakXtfdF4*QQ?p5KfH!5$Z-x`4)K(5HYxei<ss#>-<|i{+xHZ}ScN;<)V40D-hG?xD=*FYW$0ys>>*#RyW&=btc#LvWYsZo$vt|*>w`1MKH#|FORZDn8N(r<K2F`M3*YF=_SJi=fvUXo<%~Bh#AWnm?5C+$Lw*l{|2O_cD9Y`pEXCZF0<+(;~x%<JdU|$&W#TlCIBM8J>p5QXiBm9nEu=*W+o#G*N&+}#`%u;2lZtA#8ed)*jc%9#Ja2-C^-~a+t6$^PWbF%D``{rIMH}V{94<S$`@Tr~Fvz9Tn>hf_wxQ>}ORIb3K$Gz~fPx&21vnFO873(k<Xh+)P!FQB?+mm9xg=5-6?qPaP$m$|JHuIj^Fu)hSJXB_|k{2$@yvwcAK<`yO^)^=Xt1n9TsR7vp#O0w<l3ET8WCk%~v|~+G<J#K6n0$6DcV!S4;!@;()%6m{dy~rFwEt$zrj$Q*-ZDidr<r$X_mHe0KtM!k)kE^razyxD-`^C+naEDVW;8u$JVNIlZiYVx*=dehh*0yOHV80JX88fx=Hhiv9XZ?`eSOM6j);61{Ch$HYQgq9ba5qN;4tJAY;P8ou{y=WZ++Na>KnojN^fN|^I#p*h&bAZe_Cf@!0OF7@L|G-4PdCyL^^0FSUiB8)ZwcvPK|=J+|m|N4Nwj}f#NI`IC$w{#Mv#zL|4IV6!_^+qDP9>hUT9T^GVyQYgt5zd0QxrvQmeuTa-#!E1(_V%*hU;&LyJ<A)AY*Z^tk=4h<vm7`NMN9&3}Qf&~J|J>cSOJk-(L6KQ#aH)+^1Px1)R*^9$tt#;{N76+s>>;5}Y?&Z_bVlF%^Mz}I6K36kr>|U3rdPbR-@N<(I;|eu4(hAN^Lh(_ix2>yq>p*xHjm;B+b14R{9+&UT6R$s<eqZ%aSi@&#CpIMNa9%j^90s}{;VF2yO@#8@$#7d(aR?9RZ$Nup_yX<e=Kgd^_9uNMI$U)#ze3U2FE~7irt9%kFG5jzZ-e7n_Nsd(>jx5y>JUm3&{g0em_bSr5xIru?G6~rj?va=M_Vjb4vFEPY`Tn@M}$hFCL&RlU~>yKaI@+@nGle-Swv>V99<MI;`$^G_mCBGjrbEJSaVj+b1m+;TSrA7eNZeAFGE<txS`x3P@$T;RLH&#c#<S6O^!I=iYZ|ZV%y<qk4l04@yevw?VyF>;%-DrUz;y{L&E{<>w3h4{8AP?UI?wVNCLUM`j`o5zem=1q1iz+A$n(J54;hTvKA5i0OkdpbC{!gA-6RO_j)0%0EE`XKi3FNaCyTPC*WhGfW-(VzQ+I54>?#16>u9Kh{~$9HPbXdTk;&nXKg41<{EC?_nRZR|Jec$V793s{`LZA05O9ZjpG_}&djGeY^j2YRp(<D!q<oYJ|;FIH6TM56Ij7F9R>M>fnLck3$iQd*pj2W9Pt2-V$@bVqR3>Dgeb)0U}-br^dTiQReLa6S6*e@cn|n%K+KB!EtbY`9T%(O`MYpdwxWIu;SL5ah73;a6@8y$Y-JsO0&H;MX6?nke%G<4iLRa3f^OalW7&gYY%{5U7_v8`QROGnb$Q0RBOzM;Gh!^8Pv?CTAB~z@#9yp%gP&#4oDFrEVjv~Qw;4~^dYo)ky&G)BpPu|yXj>QQ;WsUUcV1PmLx6U=Z%fSJcu!%X>}2+jM8ajw90TOXE5+4Ai`EWRT7YaWvlh%Zm{kKPQm_>Q|5vF6On2$5Wrx_@`T9}F739G8*L8)-9U|W;vNI}^c2!tmjB<f*A$+s3hfyz@Z^`utbM+d<?-y_BdBfZiiy*L(a@B!#iu3{mG7_(~zHKf5o;xKc^;1vU9t+!6zLs@U=wh>+ue!2iqzCHBNK4ZqEuKBPwo3&KcKSGAR-H1>t?DSfYVA~SYko3x8ZpX8D)1dpQ=AX8IEP6uVJsSqppRPK_oaLI^Ew<@CPfQV|8KbEg3kI%rws*S{QiE_UC|dk6SM9iVDz>NA0YzkWLq5fBA=_)1EeW~F+$Ui7f*zG@cfs0Jv`nc6dO{REE3>xe$IawpR0e}z6DwKd4h;`R?(Vri>q~@A>Hi-w9UHZK2g?Ji;7_ky#-s(f|Nc0)A1eo)1oQm%2iy!0)voN^wgG_f6vA<&a)d?-MWv=^BDPmf<exsAGAd!m1U1KO$w@`|K@t2QOuM_EBe*hc~q0S*1~Z$T)Xbrli1;h7S~wHh<7Y(O$LeRb$Fd5Vbb4PwS!m8O{&``8-QLEx@FLvsebnrZVw-#;ApSHk}kZZ&@n7iP6%+%z0i|{kReBqiWKX5QB$gF-opYbL~y_H0-RM$plV^DC8<sqv_AxzJjniyf(u1ng&oY`jtkcsW?C`HchXKfVKR_W#f1y}lb#8uhbZgo?b?izJ18>EQZ@9<3LSvO(?TK#6P*ygJ9DIJzMvwDwtGI{ou)w0awmoM)igG$TsEZsj)#>pgIL82eT2?n3b$lD2`}{HxE)j-dMiD|DTh<yB|8CgDS94_ehR(;IemT`@72Uzrkz+3qqA7e*@lE+angR9tl5IrBY3B{)xnbq1>-x$wWwgLvOvtG(Z^-1V%5ZmH_0$FI_dmk|J0u*v+x-ErxtV3ZD!6cE{qy?r`n^@s?-v!@w&0p7ZG_l3$s9{30mVtor>Qtz*#S<t7y~_1Y7rj{t*!I!JJKwMHosjWfpdGdSXmAOe3T?HHQ?@F_^ihOFGCg7mZ4!Ife8(n35+Il2w)6qOJEMqg%)j#&_514QK);!2;F=N|7A|NrA8!KV8}-z-j(|PVjp}t%5lwp1Egk4aSW}YM^GiBBCAegYapNllG-P&^l7&_2a^8*J%*~J@*Cbf`-b2k*B0&L7~$O#(C+QD%*n_@um_Zba(bzfYSiQ<63bZk0U<?RDA8*;r%RS;tauJGlk<(BsK`~5d1O9$;kvuItwR5A9lyFnPO^%C#+%?Quk+Je)}cgtaOrE?j*|Ny={b09VW;|iv$IVhK+$=!n$)=6tvq+QAI)h2ZGiV_YwoMl&8qsYNCslogh2>iBvXH`xSDKFl}3y=o?Dc3~o@M3SmwgwG%{uQ3Ac*5p5O$TFQE4ISxb2RLf2gl;;cQvIh1Fq@}Sw^r5--0^Lh{s72N0FI7LPQMkd!RDy<?h4~LLZC{(}&CKKTOL;=O)|cVWZnapL>$o+UT{JekX2^uE)ZVP>aWt_^Qc-h5w-hQ6vmdQZg_52n+p4wTm7YV7Q<vL8wSpTx+!V~4Oq-$`tEcq!el{s}DgG!dWnv$LdP5ulhEP*FDf8=4h$e;7meTI}S<X_L^n~hCPU3JR!klI-9gAD@8F2?aMND;g?;=98@dwN94AzTS)QKACk*MaV)>@(pTobH9KCz*o4rmYpM;(fTMcHUQCZQ)3L6y~tY72JF5JHw#fnFES2?mw+M=<V=n$h6DfICW2`rH?pzQTB^z%A_n>`@GF`xvrKKEljd<mB2JC#@!?a=^nZt*#z9wQ!~OH;cj07X~p@6Aeo;6vrS+28XciulGc7o(w?5ChsrTohxWYN^irOS*gBcmZ1i;33t;@JtSVi;flg?#4wAoodc+&35i27ov>5!tWK!*tUi9UE23&ub-2wo(g(2(BDJ1%4?P*m&J!Z7hvXwQXkRG$oDs2yp_*q5)hRO6OUqE;l|`RjxGx#zo>%_M2GWUs<`}A(|Ip#kgNx~n->!KIgZ3^{-1!wrSvA-0)gFJND)fl6Oik1`^W5qC+#m&7-1+5s5v3Vv4^1mCr3~IC&J~MBZ-h#`%*6s<S1hUt6#MLti98J>oF9bQnj(a{rPdOR3x*HXl`2NLnhhgY$Ou~u>xi;75ON(`+yz~dgss>!*$nzLxx!%#Kjm6tTKr1OeqN20+r&00=9j2(2#Wo#q^PLbVay3Cede>-QSR6XY?1Zv4nCsBd8mb}WIOyuR<*xn+>%>IH=<v5Nee9Its12&bp$9<z0NPGfZ+&CXW&f}hnUZ#Nzf{sBOZbygO+_#$6GvO)df=>sffLn@Iof)z;(<U%+v@NLN&N>o9arfOf<6Q#x@z6SH}f8N&uiqyE1-psc~(o0U=!@6J?BZyuMNrFdhFjtQNp=4egP$tvMnI#<nq?OJ4~s{Yf1<#};zAO;qG0NS&|;C(PVjX6ha5AK{|8l9k6LIat6P+cNUN-gx7sZqc&K6#EBdzZV`&-yWPa702G+#F}pPMCXAD4G6%-HfYRBLDRO)Wpe|6Cfo&=?OYKaeQGfs7r`yMj8|1rb@7rKB_WIH&T}HQ1-&bn8{9CE0*3iv3dir*k0=px&6uc<!c-qM{}u2(L7#_8xYTTT)vqysj>fw7)e31~YuKAsWv;{t)2OTeT0oUqPT{L0bR8ABxeULns?&>k4IwBrpf97qvXc3SM>mIqtf3w){3&qib?4%GMWesZmyqbr7&~w`)CxO<)l=!5ne3e-?h^wX<w*$LeYWsB5EKR2F<Vz96RG_v{xX$q0dtnH5d1&EYh6(F|BLWvaP~JtAIjmTv#PYKom%GorU=na`N!YVI5t+X#QDL_8-}0Psk*!xM<mSajm9}}6hSn|G8>9aFnVf7PsJ{7DvB~BPSGK|iEnqLPg3mYh^c0r3_>ERwBa_M{IHMWCQ#zPM(C3SOzBehGFSH#qqgt)<yEwXhD%$)&sFCTC+yzSha|3lrw_i_Gc1Qa-Q&$>YxeomBsGh)Epq_tG0;CACv>IMY#Bh-j^L3%0Wd(X5T~qwl@k$BYUNS4qK9*uV2AOwaW4hv7-`Ib;8?%Qb_wtG-Hd^$2xF)<xYD74x7pX*_OPMJo3ZRf0-9Jpm_^jd-!`gT5x2J{<Tpeb8aH17oPmDrD_=!AY)byXW1$zl!%#Fv_@eUp9j$=1)hLW2;q~|Q%K+#!n&vF-Fz=-Ia>Nn}+r9L9g<|%;ft)@747YrJXmhOnVnTw52y!x%$KX$~M3?-AS&r4IB2vyP1yoVaH<eQpr~8-{g;wHOIC&HBujmpRmYJo}i^;1_e`=m1m=|xbD8i*kfT_A57??gphf1xhEE<My#%C+6n>H4anAQuWwD`{Nc`Bh@`Ta8sFc+bIqP@rJ=u2I6B2u#H$ba@&PvOFS5KDx<u%cC1cp&RRc18b7VRQZdJ6QPu(srPuH4Y#!pMf{ya@1ze%3IwU3#Vz}VB(<vh#cS0r8BJCvGGB)X8faBEPXjy17I-y6`m+23E+EElV@uC12AJSk$XI$fF;f$;dfzLB6HrT03`dRyhOO|)wt-}mlS_N(<!nRZna?b-<35~*gWMTV99DrQ#*$QdVD&J6W=3Tf{at}sLbePK<rOL0Tc?d2Ji9)UEpeUJFYZ6facd+W2+uK^>ZqB2|ROp<{Md)w{krb+Vc<jp}9C3k1Ry0u|qQ8X;9Psam9v)<yI~zUIa@i+rQyF)zjDo2(!}{4HUUc61lXmq;O}L>=<EY`A($axHCe{O4GGi=tDtJ7p0B#W;768YDlkd7tU6PPi|}L#xbglw4XThgpOJiY;ZgyfH8Dd>}j{b9n2c+{uzVW3oU5_C0ls7;z$2c!qET<ub=!MF?D*W2Bs%$0Bv7Q)X3JR@6ZE+daY49D~W1FFkzrREoWx)#|OoVnw&ggmL)~Tukk#L<|(*Tb)G)YKl!FYxU(JNJ)ZX*g2&kr=I}~WOaEokC$*!4HkrE-nHF;ftbN8B(s8c1xga||4bRbOb=M0r(NK4wlz{c~uS~asK1COn?--;Shkd5*uVuf%O=>;TD||Z3B?FY`3?)krJ!Y|}%LVj;Bp`)JO4TI6p>k<CEdqlkA2fnPL4RW%*t-runLQg<kQjlJgWw<5xF+>916HavWVt2MJpuzBU=r!+U*I!_bLeDYx=CKr1v?{EYRGvcy2_%h=ylPMo~yzk)dp9B{_XT-9_L^d9VV93^*2!eD;VVLwvSRv4Fk@!n9%^}o}v-j9~D+p%J&so3=ScGBz+mQWiIYzN)P|hRiY@f@~t4k^#r7I8ngvjoB&N%zx|uwEVyiDk{N<N9=SfF4TbuWLC@**D}Wc9FNq4t3(BzK5Hg&O_r}TUxC_q1hv6oCf==c+S`6tYyg<Z7c6S-?&;SP{2lD)<T*zqjoi?X}393pH%UrQNnb?MoFV^4uR<$80LZvot0^zG}6{-uyU6ex;I*yscWg4*h+<c6!Koo#1iwkE4zIKZoW-M*h<V)8{xf<;-Kg=1|p4cQ!@p*~O&*M_{v1vT?HIANyVALTHv)w{{yA4r_Hoaxj^M?oae%+Kz!C?u-+}g>~amyJK1BNVUiz_A@b8)jSrl%C*2qy8=F;%c=G7e81Ug0Y?&ykHaLO=GPeK-T52Y6N^Ib#*Y;2adEh|+SCW2zm21T-?7P=|II2y)c;2{pa6k6rF;$EGR;Ab5vIUo{_JYK2D{tnoTIr}w%)7?9pKq-O;p_ZC&4-J#nd`N6!rE+P^yPXFuB8~ZviWpd92GRuzLj+ezFgnyxo7unr_@dO{&!QI@yFlBGtfm>E>#hADrRCa|RG6j6hMpYryqvD6ouJ63*LRaMl8gu<O3=)^6k=lyZ1eADA4RK1f^dMw_iRo<b>UoWtkq@O@^dESVHN{f8M~v*&(!=A=PEn9z1R~@KhU8bZh0$KsTv!=0fXgJXkJDKE@Z^u3N$nqcvP;ChNc@WkVJI5JIanb-h(9Px_*w5e5gEnawMf>$L2?R2OOb-jLE=HD<D4tUI$7sm_>?Qs?wc7Hm($jmkq?c@9^sagY`|f%W^*wmO9Ev`>jSPP@;%_Max(2F!VXp?0+5z~aoZYhe#PF%#|In^rfEJfr3Yk(;rOb*;AUUGcV5#48SYzs<~Ky%V)K2~=7bh<C~{y^87_;Iwr;M7jBiCoc_B5UuO=ihKBMUL`%sVI14{0Y;`L;CJq>_yCQ-DvG+E{~+`?ohh(SvE(4r^=5J^6L!fnSns=A%F+?CCgtrk9U!3CP=o*lMTtWj%s>UVJ4@Ry{lJa6_bsp=<Z$E9u;Z6f#<&TO!$rGv(uAkp4(OXactQpw4-B|FeW_>nk>{eaP1mY<f1Z?iKwuzE!;Z2BS&kUXprN>|#E4Kb+DEVA-h<M~n=X>`f&bIM2Fd?oN;D*~dMN336T;gJEccpyqn-jAqEni#o_n3}ms+r9gQCzW_iwQj5X&v-|JkA5K4Z|B3mG7Ori|8>GHcv@AU1*edoBh0oy0nU*%FO$t7Y3C?XrNmsqBR_CN3&BHCd!6j;H*3rFN@Yd=R*c(22B?Ka5yk5bX*QK~Qi&*YL80(^xlGU!F;P;i>U0{t8OjWXBgcVp<j^dSP@%mkZ2z6o!-caNaw-!AZ`d`wV}t?$SDuw7CwVYWa^JK+ltJMp(*BZZm$(2^OvwDh!nmK7;FFZcb~4-^nyQW(?GBYu9Q~vK7m(!$V58{}1k74bg1WfwX*SCAQiPcu&psSxmvy`vTr|fjHd|tBfh(^PcpVkj-TBOgb{%+Y@)f@*xYYuc?x-_WIk-+a57Dz!{bceB&2M&gH5^nS?~zj3{!)I6+#QJdlG(My4sSRN^@4QHod>KkmCA57BV`I<i53(%`za|LNz|NxcFd@l7ZOQ~nn~G$^99~@b$tJXx{E~AIYmG{7D^T)p3$7K*1L-L+;0T>RDC>0;7+Kf12C{)57R}tIOB~)R8~-9aHLhF4(lc{2}ErjbDI+WM=MTwY|8bj)<(p9s}Ms<DN{-*GRmFycDKdu8D^L{GdKi`1K<O=15ATwG_e^XM2LA&){G>BUUj1u#x_Gt3X!X*MA&IjBb^z-Lc)j!%$QT(x$07Jqav!ZT-C$K*TZ^YlZ8&2w~IwYLsG@IZ`%d0rLM0iOXKaO@r)~LR&2vD4akfPtqzARR*g)IdN??E<_3lR&>0%1;$3ST&Bo=z@ur2&n8(<3q-t-LWr{p#8>Gn*X;X#;46JoyV<XB`D}CF@yeWhq|HggZn9J7K)Iqr4<Lc{|96e*6W!24c4;V==w(}3BA&m3$WvjYnlkBlm$CU6)%PC505g8yxCg#ZWpdr;@ibZw&ETU_vB@}wxFmkIy*knie+~CURWH*=0+izdC2>-R$jkn$VCZlU#eh-~Po@Hw%GsAR}#55vwL8=;ZlIuv^?0B7w-VZt#-Tgbu2Oa9V!zkl!WR)+WbM{z)_oajGQX_l~-`kZH6*Pq4v&(<ps87Ou&;7dx*|p(6=gu2eE-Ek^8_mK4w{an#kQ0q|e?4qd0=0`N)0(7_;n~Z>L*v2YH8t;PCBL}L4&`$agJ0S#fWQG|(9p@{Vor=G<KSGtWJV$~KrA@e*igN=G<agdgpLFYMcep9p*bfAjyW+I3K2*^Jm7GcJRq48OoBssXh0&(Oe-_7Ga_Ruhhp#8icUEPEBA53(GCRWmH-cAqt=RO5TU^$Y@G~`d&Q3|q2wpc=CS>2_r}<I@k(5*I(I+9Azeo}vhUnI&+L0=4RuG7--rDB^7#MVvT@s<noDS3Y&uPoXCes}`d@s{9Xr?0t<+XGhG6F-blLoK|66<HWpBKp{nv&uKDaOaEnIH?2z8s~y6=(?NR&{YWz_HI-m*V_>@59#d{1uoTlXU59a+ik)H}MU+s<9P=iqzrWn}mF&g=U!%<l~SbtUsZkL=Oi+vpr*$PUVqOb0^degEyfpOX*&?Q;%3ySt3fpGFzwcfWP*t-bynWOuAEK6GY}4=y{G3!P+lv6n-}*Oe=`#g-j^+hcCGzPb(}jJgoEJ5hfaVfXfX$g%S|nH;^}<K7K>=tLl_q37X3h?`&Z-fsPpV_OYHpB+;~s!+)0XW7xYWlIS@_|Lo9bzC@0GL|`YULZ;(CW*<1(uwKBbZR7wgu--yICJyqbqS2r5|5gQ9Oc72N@--wo*}B%*c53INJdOR8SX(!Y>UZ!)Ts#us6*vuE>`Sf@1i6womzti&Mn4@FtES`byO)xY=dVrc9LXl9TmH1Ct63uFffh~Rms9I5}bvF2^SO>L<-PpFw${;!5S<yK?4O16eJ{c!f*k?+_ff#D$!Ir%964`n+XueD%q55CZ(hUh_X69IwU|!RVaUE|J&`LT*n?;+HYs)m@#eH3Yh|AiAl-&b)PRvgLE#N0=dkNJ(uz^2IIcV9aV8~kRiV)*U8H<_>cm29cjcgdJW(1M|=_!Qzz#9AeoaSV~JX{@1hoUX=RI5B$2U*3{~xo%RX3#g!_Y2S`ElDfl*M%2U7wR&;T}x6kyVjhCn?s6b>MPBmm|jWYiL3Qh^hQa5yONzzH@;Uhi}`0XQ^LMgVc3paKXVLP9<tB^ryRgAvhW0A)bH0VD>v1;j&h>0l}<U_LMn@`=z!Vg%v%{09irf!A)O%Zz9?E+CMPiRHruA3#VvoC}DB^MRv+W%JosFr1Sinh%@~%m-9r`N&M*@MJD{kkjG*KP({}A2cGLj0Xe6!bGzXqPajY@w8=l$&cmZGZ$RCn=>3F>?}AwcqR;_CMgNj!3bPMg~U2gNEH>7<eG;_CXhssfas*dOY!>9=={_>u-ofca)9Km>L};edl+B`ZK?wj7ggPfFLTuGr%vO+qDZ47=d6?a)7J|(_S67{S^~Js{#8oO7q-?#q07kzblHd=6PLrmt^FD!Z07Zaz3`P+zHNQJ%>87%q<h=y{=6qLmegmx&N90xKGum9#tf`a{NB^Z5v%k@=U`DHBb6b`c>$Hk|4GT{N~<%oiq6*b;J~mK!F}8PVrv-KOR`zz#^P~19FR8ffNqA)ae4duqqjc%=+VFTpsK~f^>kP=JIDoolHgpFU~_Xk9mxyZE5;S;2M&^kyS~!|I?9#K_v5oANf2n>h)r+zVP6`Ey9;o;toq(11{#38(D(W4Yi<|uP^hF1kTg1%BqR*j6-v-Vfs5G2)atEsUENnqN;vmQYA2){n8$4huN$|!SDp6)MITuRKI?w3J42NcDqs4}t?tbY7SaHu3(11iL6Rg6lWwa&)@P88KFfL*gYQ*pbm(ne)C(h~QMhcKNk_!PHqv-hHJS}dquE3(a#2)4FEm1vprL_#4Ojz}s0PhY!2$#df9U_fqQZiL0zySSDjLQfu}IKR@_#WZa*}%|oQu4aPV3*ejpC+{u}U@IR<EM00YvTg?&ic#FlABn2f4juW`C`+dVhLj3E0{OYy4hKSrQ%GtoP!RBveE}NwBMflB~=`$96Q0h>S_;cxrY8-)2a}Ok<%(91Wu~<_uv^SCwiZA2PTvOZ|%CQoj+aD8@eXu~zfa4%Cc37sI&tV(s(zO|T0Tk#S*|fV8B!xcQ8zg=)og8#{;V9HnpkF$kNpelv|O+Puf@Uvn6pZrc`_vg^J^_a~RV*N*z&6tW!+&5!LG!nn>ogc|*8Z=Z-M+kB*t?({K7k@@3ZVD!#$?1V%*9fSw<mO~`%bQr%rcA0%qHboiI$XtnyDBO_|_B;~lRGpKm(3T3J{@XC7{~d0~;o`xWlwD92ku;-=IaMz*I?VH7AN|abM$`OEp3E|%sn3j26wh>u@mRRRolvVr%CywKVw5vRu?r(&FRi%2vQ#qXFWpW_mv#8J7?o@Hx?+?^W#nWk^P)cVyG4{MiB6Qyq;y^rl{GDpj`9zBFq}%A^PConQ@sgBW4UZBBENghYnDt(i8}c7U$dt$j1t$H4>jFG3WZ~WDpAfxG1k<`m=yi!oOqC`EQ>PB_4$05lxBTCpT;(gs;G<NbAoc(Us+fuj_z94ir2(gsLtb9kx9bQ6P;XAR#a_}m>Bxh21<t$s#0<E<3q2_iEc(1=rUQZkVew&wTV8WG&egf4LQf6Pm1zPl{&LCF%@x8(M$J%3TX@mPDNSK4Dpo3nXp+DH!Er-e&1rM=ZtE^D2(c4nTUPb2aT9&I2z7HUm1I$JD2}ljFK1nlk#6WM~^GjLwxY@E`PrmrF`r7?KV?9_ujq24nEk5&cGpj<+m%|9($j{omc$(*ATqo5;VPXD15;1dmBeD3`Z?0qcP8H9_7pshgs%_jMhXr8Prsf$l-esGF%yXPiCY55IDf#CrfYn9^1kgGgLTWkX&Ev2w(JnP}}8W$Q>Pgjp1%<OMZ_dw{IE#Yp!{AW~4E;>m;dzof=P(hE5_D>U9j4U9vYfkVs!wcH?(ZT|4L}p>@1dFWBa7zS|1)@yvYGss6+W1{FvVHb{~Mh6)D?$pR@u<suf@xejhD1DNMQ0u*P)OiVmd<jLqrzm~r_!JMqv$BGP|2?NEttpJ5xC@S1S#)`!{3ib-O1xJUCQsQ2sqHrN%6?Vd-9f)=wLm9?qBV)v*awK_XGbx0F+O!s-g=BtLS^CtQ$u6ddYCa+|K!i>%EXnTm_1Iz^)V;e)%ta_sE>2B@MW91PdLVHC1CaqFK7!N$DFfaN>jEB_79atTMS~kSw;vn$<JVY56IB~`WF%IT{!8cwGMEC;9w9Lnp=a49`|`%PaaThjxbCs?e4ZH~oJ@-c4=!N%*`Y(_;sS;T7wVi(@P6PBBBo?2s<LJX%8L6xGn*GpMCOd$hE7!B)EF`yGslvX5}TY<wVX(fuV`jAF2d$8#{Tm8bKVZ;9VQ$p^iDJY@Vm{|;_C-nXa4&^wV1Ha-Io6!!gl!x)p^r@%{0oDk6~|-cVgJ{_1C=H9^2?tx!^txK&l{BwBxTzu0RME!V4_cUH7y<>w{w|<1^7$`LFV%ML%uOqc20bD);er1p6^b$tOKJc9GS2_0Ce|Mt8f)f0-2A=k92WmlgT4V$o8>0@~QfR63NNsCwAB&+@o$2jT2DQlMFMr9k6jGRRiu1KSs|+}<+uu5Q(a20~*x4CBApS)XM@Mr^V{7Jc`v^0z+d5xLMXcuX3xN%_VSQZ_chF(SY`En<$VDFZ128i<iz6O*OMty*-W%4Ud)B<Z3o49peznd`F6)JsRp&=3wvV)*T1kUesnBMJy7Q(K!dSSOM^m5zr!fl(j+Np$@vn@^nUla2$-q)5Dk<w7w<!sEeER>!2+p)2Hfoy^LH&}!UEzQPD!+}+Lxu1bBo&v|Y<F=(h@fkHxt%7qFDEpiz)6P*Z+PDF%y)M<yUcK9jRgfT@T2~sX5O(r4n5Jbd4%*m<?UQ0u4u5HhiZJ3th_S-g5BuS1xDwpi2ULIB5XxO)PSF*D9s#t7Z?-+?h4~$e^eaeIX?>xbcpT<aun08!DZnNSys)|(f-?7N0P`>%)n7LWz_lW*;mQY6fk~r=>F4#$53Pn;dW~3H$Jk+Errt5^<wCse(TCV<$OdYXCFc^lTs*;XLNhd;$4!8AYBRPx(t_G_+$#OL^q!1_tNN@lEoLF2ahz0?Ix-1YAFE+kNB*r`~O2aVRg@LJ<1(8>+vZ!T=>V!6~o#_2@@MXJp5xU!s-`}yBp>)3+w|8~*mt8xpjQPRPK5yZm6;w{9Br#@UGAZ)yw%3$VSVWl_CcD_XI_mj!I24D|k)%#F1Z30t+O6UBD(2MN0t~1dPenvGA&YDjWy&a>*u>mY5`WQ{VlpQinGWdVf`iCaCBeaD848?VqRVBMH+tFXufNw>L&@w+HF7&Yq!8KO8#Vf5nrNEbvg6L&ObW$zhL|B#qp<SERLR@c6BFd^@lw+yqHsl777AlMmRVWa@40$wDR-MNVQa<LC?K|%NeR_1f9-7p5FKV_lm@als3h3vwHg5c005If02m%76bZ!fXgHcBS)A$z^uY*J%+Dm$SSg&TXpDjxXpAxhXaE3406_u(?`4fNXHbBK#3b6uBf5)8BeTCDGQ&fBK8XNsCZWV&+=J9y<oe=fYwBz<OkE0<({<twg(Qp%Sv9Fuh9<Apb_pv)izHrI_yF~TTK8mVa*u{S7<Ic9a%gfg!e5hft>rdARcyO(yjBFEsYuNCr+oLPdtBuAjBXXpO;Rek^_M!Oh(5COe}qBUK8-);^|ASz+8JTbm5(7qM;eJ>oqOiS#V$M<z4kYgh?t4#W`fv)>*oVQUdIs#h6&c9KMQCVr$~T(Of|keDJ>K!cEVNz)yd3DQb=QhP^d{xztl}cp(OjcdR^KjmxrVsc0%CCOj6xTN8;+TQ6k&4?rQ}lC5bv?9C{d5h@|9?_IX`gLF4+DnksiJz!inBq|m{j#6DO6q1u&K>nxW8qVOI>HB(F0lLv16s&%W;7soSXb{N}vb)hLMv-hx*2h6KcFuFomSy<qiv4i^9y#pgBs=nm%wGhoB1<Q5%@x|^m+fJilvz`0DV8tV646`Sjr8-9EI8rgS7=3$%<brmn2o5I{9&rgEKtb;W1;gRVaYid2GOBkoEJsD#c2LR;m^F%x@7_YDc<TgRk_p=t3cr;ZN((>+VMSrDlI%DPaM0!wM5zo?-=Ino>;WHT8FdbA1>6=F`Aph0Po^K1M)sHykmPloi6P76>BQoVE@F_i>(L{ooSIaZ0?d0WMm6K@IUCg${?>lKauzQRrfGW^5!{tcW)&$DfaVHZiLG;j5m7XN|5Y8bm+YZs#3V1Rk%H*@@1*B~SD-)FWm)4}8KT$NI93Z+2lU4I{5LUfLO6p?DvsV$xy<q!o8>%Sl9;YEMp`ePiOQa?sLQ^Kz<v+D_Sn5NFB4sSb?$nWt4P+XfAH`f-Y3=iIHkz2=o^ww8f(CLg*PG{4NTZD*4{rTq{WbSVd(I2)iw5kZS(!$6A;Dym28s;z>1)(cl@#1X3+iM36f(4W@QSmPN;41+0b$1Nc9z;lq-zLEysnYI;yfH@ec;RH0*Zt+FB#eHcs~!*(*W{W;mhgXyi}%!s7Kn1I>^#Pe{hbFl0%H(V)Da5=*^OF)3j(5`Qf%3+r%lLd{~S*){06!Qvof;y%G76RZUMm!w2}k}5dzi21a79y)a9MS?jK0_us;&|y$T?WZOtO`Z(aupN>G{Q5Hw<gdeh(x(Ds^ZT(yS|zo@2`<kuV7qM2%kh%To7%SUm$)~<LTT)yTQ+r9`z$>6cQY8agylp!f(m4V3TGqAfX0glXw*~MI(3M%IL@XwpNF462tRFm^-GUiu_Y<i*luwBV>kxT`*Y&~*gPP&)3_Q@3a@^7*S{9RCDc{oJWHx%56KFk-y}-U>C)5;=x!6QmZkc|0H8LMoe&52$47zyoi${#O1&Dp`DR&iolhFh_;@1ykOr_E{x*FQIjmbyQP_yt6(xQ}#e^$LdG8Jx0YXPKU5eSkXOC1iH(^AD&9+`_-M~732VGTA3_h&r9CQvxUTd3`LWTQlXh2uE!DRUylMd)hc5_<HOlTy(qM`<g26K6E!odH=hZKY#E<5*GfA+}5W+*P~H*(Dld7Lysg($U4p;Rt78jB%eN7QGPp&14kwCe~=l3fw0(spI0{H3M`+&E8X-8kA!YZJ0V{WX4!F{CI~X-FNq6E<7spPZzb+J*~dBg%Uf&K|`E?+ocM$hvS(54l$OYB>5+(RG#rLrUu!Xv(^^&5-?yKeP?@QG#X^hk%tFaM2s}vBaKCH+C(uDjn~<P{KL7lhxw*s^~XC;DCqijf!;Cj7fN(GwZ!na;<}6V(ARhP8Eg7W1G~GLJtubPAc{Pq{4P-OjwaMt|(n^Y_X&TNv<zDdW<_Z#Z{-A74T+Lr4#oXCA4EHSLk8x0Hpx4p$tLhR(mx>avIg$!B1K5O&tS13I2(b=$jl;c#eTpmcJhA>B*piU|PW@N0qD^;K)~k5q{#}5L_COf#r;xkw}{XbkwOADJKIA!9<W5pw1_u9gq{~*dbbVQ26v=#c)b=T$;sN$<<dY*lk(?p_wI6x5M>DDM`9;4QT%=fl3@wyU?il6jCc9i-${w6y`*ymHZg;&K_YL|F~yu-T{aOtW;^QYAIq#c&h{(U_%oz4*x^tAU3d;c+R-d^D#6SgI$BaH0jG<f`!PC2D=vVbqlS_=F@7E6WEwhX+~q9W0qW5g7Q@m05l(9PQ9Qr=2>`h1%y<PBqF`hvsHjV;R?~qQ)iL9;^puC0Us6w{_}CAtmip)QYB%JiKVNSe%}b>Uh+m*^H=R=(HCSCSFHi-Lb0#8!b1<yyfF-K^b`|isqnzT9J(}boI9FwgLjg}+L|@*nA2w<_GlWq(3#a68Ip3=_jys#4a%H!Bb7PFEj2<((U7#pi++5Y1FEEb5Gg@g;VKvct#nI2+>e1+)hhP~rTmu(I*jUt5D_Csn(aWs9pPU-krGSYGf^c^VT_Yhjcu+&2<A+l#wGW$6EJ!xEuEx82((@YL-w$tD;79)R7+fVv-}3~YxvNy6_hSG|L|1pl;RD%&iH%>=-#cjir{9+*mKXTJ3O`HxhG154-q7l1C?b2_}vfJq)%~4Vn1s3M5B-^#QOooC<nqWPU#YM<0qL~t5vs@OECR_YCDpky9`k_VVO73(<`OepRLfT2qWYTN6qolr|n1WV&WroxxZ5a2KF+&C&4LC+I+k$W^$GQ{tSuopDvc^C8KIv6!Z~0WSUWMad0}N&=FF{DZlk92{uFNalKAq2|{L;WH--;;8~cN#VnmWb2ycN(DlL-q44&YLy!P<p(Vq-AA?M}=8W9z@}!n1kfz~@mKB-T6oD3@jJ^c$lbPSOkI)9NWt(<UwR=!pwpFN!#Y-fwD^fvgL~Rrxu??k|@raF0296`Pek`u2ece1Z>&L$4L82wLSgdBGxoDsN$E@0MtAlSao(4+x$ua6WBz`NzQ+;vl1BV>a@cp3eLuvzDW7TA^@{0RWG^5GOON_B`A%eJi%mW~P|4O7}flCSsJ4rmHR}f0~gm*pza99yP4K<jw^2Q@ao`OhYQ_f|SzqR2=FlxS7Z#5_nZv^Y`pXe2oB56i?6%$_;%2;j}ThsY9)~k`dN>ja&%9Hw-)kPD@<vHy)x~@k1H>!GNeP~i%@vN312nQ%U){i8t^GZOa$6kuC8-XD}MTT6Ou6pW2>aBb-AbLHm#n`Uw)J4^?DIFYz;s{sH@0S)P2{2z0Z#T2mfe_8MO{Lx#nIDoMQ)TO_74oeB0zu8DNCQ+&I-uK?F~5a$=dhE}yc3j6HJr;rEI_w-w8o!2Wyig-uh0ScEh(2_q!CbFyovY!;P<Tou9=*a&jXbuHJSJBR6N73Q3H~Jxc2R@z}o_=Cf#fde!RqRFU?>YEejL?lOrfE4c-ph<OYq+M7RYT%THif4wWBC107OZNdQ@Rl#ypPCW55UKtzv^*;x`;7JC9q)s~Z*jDx7ry6T82@ak|MJCrvd9qyk`%km+XDbBddr!-68dFu))95Uk#igiZcbr{L29RMq|pgHFkO9FR@b6QQ9OA?nFYRT`L%#0_K+dctp_%~ME=eXu-wSm~<L{QZjp!6xcv@BOvMm~O&4N<P+O9|A!h;d=rIsmC}{5%z+diGMm!lwgLv_kmF!2MmT?G5E!AsA(<vWzw)&tSzT0c)5~&r=d7XgILcZbNzCP8;8K6&fKXyFXcH3ofO2nY{xVv83^Oo)c+W;PtnT1E6A>z=hz<KToV8!%q_0U9%BN49knX$QJh!Na&KT>}YH^ODvwWH}pJC1zCo(NDm%Tv~C8Ngk=!tn}bRjMC}xaY(B~BCMiJA$^*D4g0$7>7kq~sRk|2&O>;WJ6o--<8HxwPB$!lK$tNydVjLaJV*}#{WD9PwQ!ybE65D*DWZBM>A-fywfN&9f9y5$^8<(r9#CZNXn0eh5eCTuECN%mhs^GKJ1DFce;4AtPt!?>%vW=3>#q}}ds|}jqGgWcVtZTCcEaoQ&8Y(WBW7d@V)4$=#)X3n<-SRkCViFRa?-k(CTT~{*_><Q%Y2I;@&J>$&e7FI|1R>D3G2U=O#poHVS7-lVf&Ix`s7u-KlXF2ByTJ6+j}%O-+W{d4md((_QUcPd`7fBDmoCLPtFP<9=H|$peppqmj&22B0v@|W7y_@}gkd=UDbde5WUo%Yv^6g4%`)NGWzoIzquGu<+D6w`4(jY?QJL>6hKB>nM|e}@S4&8jeB#U1HoeysabtP2MeG)K6;4*#LPut`?nyExYoa(~KVq$ay8W6-Z;7(_L_qE9#NKq49m!Nf=4J78jCjM>mX~upX*=cUHGB}Jf?6#ucW(2?paIUCUt{{2uTj>{N2a!~t94k~2^?|j(@_Z2ejC}8$$w*8|3sy-zw_A=Iz>c6@WN`+T&Fj(xsO|6SiE=ZZf{yn{e$=Ufv!|Vbj?Gn0oXg6GRs>1!oge;b|*{G<Zv=0O_3MgOluS#`&<*DcY9DSVo;oQ5b&n41+p=fp#%%&Xne3a9|X&jEj;O9m20+Nz=O{4LjTKf772L^7L;JjT*Q*I&>wv#6!4{$fe4G?nn#ewzh^b)gr_3~j8wF1@~?qbOHOf$1eS0!sdrTMfrqF{BWBp|W*Dsz(Re{C-SRq4b?HjXI`R!xe#2eu<(qkqxdd5Yk%%PUTzG_=qE2jlBUu(O#_?NMXUdE%1?f3_AeK4~x6{Q$7PcPpkvNR`^v>v_HBnJ`(m(FW+Mkbju#o-1$~gg8PN;I*$pvjZynzsNDI%XZUI$5G`+zp3*kE#`m3W#t{nt$CD+*Xi&e2N>3bX*UG?1WhQq+)B7Yl3N_lSJ5Y#ZxS(O*6<INIYRoPY?`Mo&G=Z#<n_+R@OTZF_UM%zP*ns?$S4t=d0DaeEz^tQP?Q4CrAc#9QMZ>8#|2j9J1Q(FH)c*O(ojv~*Y**-SaELnXza0zBdlLEc!G^V`P=!bK5!$q)=k-4Wr7k&R|Sbl%B!U@Tx(5qib4v7G=G;UyfddXVF%mGA&L?tldTZtVYFs`GSw0B9&;QkHpdbe7QSDHl~wAOd<Qb+2m)A0B8Ipk2b(PzKSrP>*%j2Cri+`Oa3WTx)QFgWyExKk}wpko!>O37QO-x*U7u093$P$Y+Gn)nlary(wRi52S=BZjCYR=NvM$Y#PM3;?zxWgd6fHx6}!e7gtug#DQi9YR<sWS|bmQ)JrSS3k+qm;yk!g3)RW<`h$Zl9v{-71yH?S`(6%rXN+5C4qCLHc0vMAXiGmJWX_=rU21L7Bzw3+vSADhL!&=o&ECwu17sDc3%3+Gpz5Tn0Jle?H{d}C-@%hYSzwoo>m3$D=CejdUMauqhXic5M0KZC4euRhjDQmin3fmz0gC*-uW{y}BY)i<I}u_o^^;S@9rMJiOt72KxRjl&`kb)HTjYe5c>X6>U+EZ`8}}TGv7ST)ZdtO8Yv{+!UG&RMFFOrUDcX<&(Yv30(Af<jjVNy{X}xP|M7PGHs15aI$)o5k+o3W;;LwsND}V%WE6LuD2eG)LXgJ>t2jcB0I!fASRWv0{9x3%tQgSt$);%qaq4!jgDbJer>pVve(8i&XZ1VZ^Sk|$W;^0$Wd7&D%c0$JI7!eIdBE4is^$(;c)Zoxx3_s8>(eLJQYkqZD;nFfV9AGho*u(Nt1fYsPx0tV)JLLO|v2z4<#?2HX0b`?A8&JoJT^WYW4=(nvL^~2tJ5@*qy?;G8KZfRd-&erMTT}3`SWrbq%!W9Au$$W?BL=|8XbA72h|Q605{g$^5r8RHqT!pcH)f{JsJT>AC&aNAj6F9=ET{4$0!BtW)GU+2htph1j_VhTEf1;?uY4T6QnuLK-ylDjozWhzMCR#S+dHGNXDv9HYp0ShTXlj*4<LlJ=LY!T1+#{zOeAA9k<{*;R;d#3&vD65>$$5Tt)+4`3t~P2Fim6woegsJuhjxw*8HO`KYRh5IUA5=wugnxh@;1;SOEtZN9&Ju8`{DF{Dv1$A<36oCf}2(q4oKm2VA;{JEMa-b-%<y?g7n_pQcN;GWeKmt4gjWKJJRufQL)Lv3*kCU@hSRhwa7^FBz#mp^8Iu#Z*BHUD=R#=Q%P7tYgx5{gb~?@2Bea83;Dpn3MCZiI;{N%+f@|iM$yND)K6@OfBD+o<Be$0dvRv4vhqjt9Sm3xnhU>;xc}(8!1j0tH)_)MAk*iyc6sWQJD?TmITr_B6aGJoAs-buIE9Pv$`XP-rj|`d`9Y3`qQWZ6EEQZVXc}dnGn3r4)wXQk|F2iIF$$9QJ%p(prYakREAcSl`u^!_49j?y`<D`?l;b=e#y#Fn*)4pi%%oY;LFj_V&j&38|ZsUu93=<hFYr*_B5~l5mOs;Zh&4_fu`7Q$u6juhCetHhAf;HL0^StW-@lf6Nf*4ryD(j*O2i<^X2-&)2^%LvZWgn9^{{6qWTV+g5=~r0I@=VCXp%z$pXgtrA$9mjh~VPKm2b9*RUdLM;Te-g5xrc53g>v8qCGIXJ0^PsP0hog30oAC`aKy)h*y$aJVR%!S|Kyy=tdowGDYs($oPU4$Ig5*qj@?D#ccRP==V#3zSWfWkBcf97CX_xyvj!38rLViy`$dz9kIefM_)@fVi>D_|uY4b;i<^J1EWK@b#n-P5q`sIu0F+*EVT2dC|pI3!*oaLCeqn@`!{%R~dSwR8THu4~R;(VkI7aUob02K8EHy{179rFf!J>!nqUxgW|Xf+iaS40bv`MxMV`U$CPqjUf0}&HJ(iLZ#m9x172oTjd~4;u@wnTkvORVjp}aDJ$4COHO{l=0m5jaf&LQ}>fjySGGVr&$(<z$PcdB2yG4&6kU5$p{858faB<1u5T!a2qKY?~ppJAwxm1+TbR>~vvA(JtluNr>R*#pr$1d@gM*pe$eCfR^YWUlcMRRtRM})O%-I=;bnO(F^xyfq*R9~SZt7yib=K_dp3aSY^ma3<50(C5mw#r1s41}JbGKqc^DV^_xITegI%Li?+DqG7!`d}@kCG?5vZCuUKk0?a%*!UezxD_&tAc-d^RWwj$QZhG+cnVsh+!XM!GP1wiMbCL{1g~5K0W%4)gt6v9SjW_HO#~&p4OE*-cMU(Z+eGpW)Io~B%r<;EjO|5e3p7+<fX~&LSOP0qm9c^wl_kxv6Ud6zaPx(}<df%^p>kvrZmVtJ1zt*k5TE$(qzl#ywe);l%p?l=;qown-l_ov_+@|8d><Klvk~Lpy!CI}Qgwq&V$5;b2t(tTeJ5!UjS0Cgn)x2M-$;o$Y_Hz4Q1i$Ocb1<dK+*c;w0T=>?cn!Z!4s&cubJAFg<K#E$@daN5*dh+*@otm@xjm;AUuD<55EDd>Kw%4zXCupf%Sn!xykF_#Xv|8Dk>Se3Fjtj7Cb^gH)%JKgx)mV$AD<lA4dtGI?P;Sq}y+$Y8J>yW>UkyL+E#{Es%m~IB==-P>741oKu!G8NhWgkb+slF++>M8|X^jlDB?!**PGUG;7V^O`=HcE0L#yI9n9PU0CvRLCN@@3OCfC7>*k^dG}=L<Pj^fZ;uWNTQ`(fKEht*rVAW)ihEXqq9)-ZbsA=YN?oUjYHR<f5LJiL=nT^*P3Dy=ypE8KqI#uVGGR^`-he<CbhEQF@(KQn0^cyrpx|D^Fp}rEDo|de>i)wTV+l=G+lH)ysPf;uPOie+5z7q0Gs9RP?+(_>enBLbRag0G$p~TUu(n1K_}hfCVBj<qM~$xzd6xu<YWp-hXD41-2my7fz8fqrLg)QwkQIdTW%%XOUL&>~dQ?S8Kg1p<f($J~$PF5TCra9(B3j$})t3-?Okozu(xWL(uvPJP;yUQ_s5iQ2T(HR6A-f_=HG9Q}mw$mG$SbUY+$sa`rahZt0HzZ%SC#O+2}o$=LOY0hk}){Md63La2<cd4X%4=k=HIeZzmzQP>DdgeAMkj2Op&ZN{hX#VqylL#R-1H|<r6=120#I(IzwE6u{q5-n3!mAAfxP~kQ;D)#Pz-BmU<RwezsB*!s{)ynnmJt-`cJL=&Q-ukZgZDz9D7@(NU<-M5C3nOMnWc`1u57eK5?8`w(=<)pa<x?K_<|g!UK%RXJH<0}6?=h%F2pe&*3H1PwOwB3NzN@cz0zEGn--6r$yrF_Ja)GRutyQa5eAx$X>9K?3p|w=Y&=xb%F@`fRouvg(3p*UQ_|-zs{UM%V;OFl$o=dF9CO*&oaT+ONGgmYWf^`U3OZ&7xtREW$f-w_7!2W_178Fp)lATf@@=AdgLIxnm3)eabdf|C1luN(+g#cta9+(J7EKU$!f?T*x7-3P6P4M7xFjFs^+oGr9@+1v6-By@n={h1`p#?gfW=3ZU1Q2&V}<lNCYl8$0%WHC4w*`vlj%*zAMUdT}1$bthT6SU!E>*Ou0%awH+u9gqX|LBwHET|NMPiBtBR?iZcxa*7&)VVXt1<Lw2*YAH72Ne7!@Q7Mee1F<8q-OPweucFw5Bqlqn$ieFc$3%$<XaCe4yOZ-sjFBjrbUEXwF$w%lCmNxi<3apyP`I(<e__VQ?URx&@VHa|^T{unKuNC4!+eK9q%;>#x#dHb^s?RwrR;Sq1meh;9UF&OTKY<9wGD*c`k<`AT-ZoSEpQ_$f^-f6Ns^SHUIV+E!c)gvd)5Ee(nNJHKZ;6GZuW$Bm|N%KF=I2dtze+Yo<&sX&<Qd!)&*OIC@Vs&Xz5X~4k7OMT2s3~)_8HoO1}zyK%Lk2`XT{GKl36|HKPk-AAW-a(f}F`*9ZeYhp`);50E<{Dlot$M3bdkGw<{}6#guwh?N|rhbkY?h^S-(oYalZ#@&gE62#*e1AZ5gD+LMkxe?)3k&r*kaz57|9BO|K)`wV~DLXJR>qbXn)B$-4knSq1JH-7snE!)gk9!p|2ShFz)Jk$5(s#cWWkm$<@#ICo8mqJbL0nNF4k#5kp?v<}eF(Kq2@Pe}2I>oo++EUv{F}z@&rqV78x#wRj7)(zpAtKM?^6{m2u4f33rFPOrM7z|F=?iCXR`T^F^NF2ttVAXv`IcJBLH=pE<^<Y#EZ-C%0Vlj+2D{GwAER_lSC$6xG>VKCF2^YY9>=Owb_`<WKPi2RxkHrQ32F#D4PC9lWu0_r6xz>h-9&gJ2^3O8EGf35A@OYliRyfk+kogpUN9c;j|9K_Kw;kcWr7dL|CnC%=4;1NoLHMncPSZ-PD;_%wad$E;u3c@|_n1$Rqlqe4;>G(BXZ(%7Z#E_$3s5UN~2W^SosI2`DyJ=di~?678r!uE}ZsWpHL8F1`IBRo*B^r77Rz_iW|!R2GiEL#oamRX{qlCccSa2@<Z94-4s_tsyj1{+z5ZE^Q=EjRk+;$Gxy^Sm1Lbp(Qcg?=_}=J5DuT1!#sL<Lb($Q=P~`^yebG{~cW_w#9Uw(FB4Qe>3dh+_rd8dg}8J1CcRxW+IS`c0xzeU>7S_9P)cJ0;~ikj@5SmnG;tKm=K3X^{u#*U@{Kim5~AC*U@Lf%#1U{^#TJif%quiIAyqj$qy=r!7~YNa!kV3DPZAy6wXWE|1+U(c(DbXM9*eAA=HV3!7R&3VTX78z+hxW_Be@-6N6N$9Fq@+lkYm`v)VU2{no3&VENdydj~S}VO>;euj!yMm~Dctq$-9zGw$+0rl6nOGaK?f<^KucGYZ4Nol0H!vXx)ehm`-TkCuhmj<c+fh?p930Vc9uUWW<|5EkA0{mOIoi^qwbK5DJ_6FDV?H)lKbW)zSML!G$(t{BkCq!l*S$S6%?tN$}7(`0WpRG=n_Ny}tv?^0l5_p}iofM7fdEw6Qflhp_kY{fDG<O~}U01jA^{tG8MD7mpE<>%L6OiufnP#;0B0)Ejx4@vLLMrsDfFoOI)Ev$#1$Gj9T$vjWeNc0Oxu$65ENp?d|UsyvpzeFW<%}gYMP9=OqDP7D1wE1UJ5O7?XNEskzgLSVHU^C9oiCB<S$|S(c1Oz<PQAviC@w?L!l*AGUk)i|ja*^A3vxq_TJf!q=DTQcwJhk}Txl40rTFNU6WXm=h;h{EYo8bIoBAXNGk94sVm<LFtt`?~Ug3c`{r=9*Zt$pGw?$Mz2%6)TRJgJOA&nZs+$0v&{CQu3{svi*?DN{ETU6HtQQC9=7{E+^VzXJ~TnxHcPgs)z#7LIxa#+#gKXfo0#YLe;Kp6v*iMyrP3*6t{;N&ZdY-Kt-~6HVm{yAho&UG6@{8hO8%GouH`#H=oo+aUX_GPX|Tj8H8epNx$);xni}%yk|LzVFpa4mFC+mD~-u*W|h+w57&f;7paj6lGC&p4ZZ0q%t2Fq;UyD|KQSi*Dt%TkGhd#q6X9!Xq&PriD^e5s}uxQ7yu|bt%k8G<-fcZUK@16tHopcozKl3sUcEE(>H|qAOmm0-$>2@BBVDtscSnxsl-I2OrA{|1`#GeF!&3}EE|d%sS0!CgpAg1)Y(tyWkvtR1pi)<($J{9J$@NyeOK}JqCEzrdp*cFxkQ(ho&IagRB=3O5ed*QuHIRf(@(!bjMfSR+b1fp@-3^GavlS~4hhp_O{WlLiNo5H8|%|j4+2hz5tJr3oI@GTPh7cU_XnR1FIR;K@uzVr2$>+AfHX8GZ#w_H!*OH^fL%#Xfx4{41J^4w#qdjRb?f-sZ2dVK^?Fxk=5a2Ft2in<9=ubD3{Z!pMGT(sMOVDGBA3#yGKdP=LH&!|sTpOBgQ&$AcqkNvN%Dpn6o=j$EI2<yF7-#vdx_aF(3GcB2nKjs1k~~j!4I3?fc&d5Jc;-keFqAJ25HRBT+=gaIF@!(gisCCwowBULh(X)(UH^q5UGf=&S>RHqfck_)mBaTA0AcS!lJ));7Z%x8mp=qkPzy{XYwnMD&d)LNjY-`^PVLhc+YYo+P_4sD37BKx!8z#@2UV5o?i2+rRYEeWdH+%!^Z3UZ%Fb%{Y@0h9&f_<!93IodZ@f*&(O%CiyUCDOPQrz6iyWn(u%p#)R;HGsC9XcvF!ioIp7Xp0PP3ew@2p<mWmmY(Atv5F}}uKteA~f{sxw%Wt=(c4%LQ*xP#}Gtlc^0dabeMeUF*p$=qS!5Mnm_CECh^KKJqPYMi~c*tpn&78`{y`ig~fvSeDz$o|G0^Sp~SZL0QVLpD;c$i}JeCu(>I(}~(h+M(PvSUv*_ORr7T?@ZQ1R5qR7WE=mlIpnswF+pBH<ZWl}Y(xO-_j13zO~-(@i=`f`#W`1&=@~9~7Rg`j8M15K2L3QIi1<cbRh=qLXI7_wm#LL&WS%;@Fu}76(`B30h0ta|%|w%mSafNVJSZ6?GErQm5my>^EIN#<1&)S_u35nQn8H3%THT~*Ov#;jR@daE<}Wt0i7JBYM~6pmjZ#{n8U`1*yNBTQL}0h0`0~z_vpa}_mN(eedBZP-NXM>u0+r^LT!4};_3(J}!wt|qBo#!#N-6Wm)&zbWG?h!Knp}Ycpa@VECM>Xx*^+oz)&M0iPsq;%br_8C_Jnr~rmqA?LR3p(w1*CJ2z9}1UidoXzi(mO2Br?gIFW;QNwU-z#Z))YO^D#N#3|q}rc?q;4;b!Rs;Tm|wtODAk}=iTkXkaT!C{oe*|aO_fRhOG!~Qv2(Q$GTGJmLoW1(Q)AMqZUU$CfI2cUEM9OdwzJBP=eIt<<xC;P2~`uo_Eo5${g{g^#;I^X*rdXwW*^rks$Smv$sW2_~dM$f0q5T?}>|CfN4t@%`Rp{l;n+oh<j5?yKz>i)lTl567Yd{>>YOoJ<9C)zZ@fW>L2RP!KX%D@%<;-xF<+u{1lQih0n!s*uhLpx6*TTj%1;fI-Bh*TYrd`N@=^)U_LJ8=~Tg-#rohk66klX^Gv|4M;ie_iQt#(CCPdqi!LhsY+%!ycN-uSpMx+Co<t9g&=7)(+Mv?P-RJbtZiFm0Rk7HZWtE#I^}mQDqS$S2G|0Y_4o-{bE|e)hRkLLxLXkYD=kwWO9PB6LcieV9{79At!r>4EkMtJ~p*sv565Y39)-5(o1^P?FFO$VZ8BJq?n3kmc)Tg#wMwEK}<e62eESFrWFZUliWe}=}x0(h+7C~q12;3ov_#t#Jm|KZ1dj=0D8oX8C46e%7&k4qo@a@mejHrD(+>P5h>OJn_L^7wQ!`F^ilF#`LMw;VRvrZJ!@*Vi_4k<94#as;>tLBmhsnUx_VaaTdsN3i+5Z8KqAeiy;?8vm|`rA2-Ng8$t1ij9wpPXKZ!yDnJ|+cnkCZ^u2b~=u~P(@A(LsT9>3)+53~+Gg*u#=h#!lPOlX}zg}9nZFBOz2Z-z2)NgOcRwM1BV<V{+>Nj4UJ@aVD8`b%=?voedi{*R=znhl<sx+ZRHUzm!o*BA3vaWPi|df*FZA|W7C!U1SSm0B;-q;Cy9D^09`_^nd^IS2;~CQM=ld>g4QO*aoNG$^|B_2@QiAF9z?@EVz-`F4Pn4)avFp6qJ0RHyt1nixx3Z!K2tj3j%uh}GZ+!*l2fzm2pafEQ%+okG!&Mwd-&RRpua<r&KAtsfm}=z7qhXM3P`pwP7{qcmOzs0Zk);xiqy#sd5n>pXUtZ&kAE0C&R`uye}7K<#m`7a2mP`}Z*|{@sm8r}E3<+&7xBAZQlTS}S`AVsaaa=5n#gi7Sj1%Laz<?YENuI~=pt`bn4_uwyF5F-3)1dDYqSMqnI$nLf5{EJu-oTy0w@rF%*vXBg=C#+oK_O%Vh}0J-bKb6_H4;&BDUL-Fr~4dsuqPcn~xz=RQgsM|>R&a-Oi;jTA<#y%K0q~sbfGoujXhDOw%3#SS|r^pe)?pACajZJP;)7JZtQjlh0nj4COvz4!cdEd+o-1=^V9z4is40YJ_sH4TZfQT78G?E}maL6u8V#@bg#k*oaC4q)~x962SyoD0kkis49lkwqm2O$k_PGk_gNtLi7>E9-I1oVO=)A6$}2t7M?=Ez*KFtCY`-$IklzG3@28+l3j<SNBhW!xmdol3uP7ay0>RmUhJIdFk>bwLF?1)`(mD#kFd{XKlGNJ>ljeFcU5%+QcOhmOy_v8n3M3ck5YkQM0+XwVRds*GOfvisf^GbAZ0dx@)tTfJBT7V|H)8KIk9htf3pA#;v{2ubFK#J4dHtOc#8J}fW`IcvZ1gFv9pF?>7*gG1aL`y-Aoj(S>c(kUGrLi#_cGNzNtTs{ok{lQP?Q-PlhehcN{x>)@!HwjVxy*Vi!=W$Oon!(NH3ly>?bjc-24|=p!JgGrhl&XvF5zT*FjZISP<^n<|`a|)(8P~L<=)sUBCz4_+!kywjeU>_zDNzc*mMY{NLo~=XNDQLT6mQSN!MTOGY!-zLIw&|XNHN`o9pOmt1aD5EAbABMg)G)*LA8QFpD*H$u9NYQ;^-1f?>*VXQv2R2!+uEi7~m|Vbp5Kdw5J4Xg2PEOM*PP;4}d(WD_x|F>Z5eQ+H3*=nRLNsz7r3O!usgp(IM-LVV^fL0l;j`0VUSXgPbNskxI?C4I0iPD`fH%34f~=dOAhz-DD5yhOgpJrq5$c{7I)%$*l=?mmxsn6h9XySL^sTw1C(`GA44=k#2ez$`;>JPf0!@{9|$gKdH<{woLsH-KdoOP1May&ANQkEeO*zZA^Xy61Jhxov;P5wbU4Au|M<5L^{w9?tAb!abQ8m00@H`YJWlvTau;}!dFv|^0Wr?8cpCt1|IQIIc1Wg68n+>ILmVg$Rk@>Y^JymL~037mEvq7lGStko~@pLi02Ye`I;qwoi0;3Osw1J4=0n*l{jmkHL?8`uFCZ$e9$Tah1x4iPU<8{0M|$M^NhU0DG$)%@i*StFcqzTB>dizLFBPu;`J**S6cy&?|kZug<aDT42I(^sH#^G6wCDeb({Wy=1SbQ6ODUEY`>5JHTo((r(AyeN%&^JYDQ9AnfnQlf(qo%<v;)pA2R>J22ZO42#wDdg2biW_>`+MT_D$=4$u?koO>8FM(ZT(!ARpn{hyA!Lc#edGv<q!u${`IHE7p#V7BwaIVfTNs`yW{ZYa*7gYFXWi=4_y^b!%i@<}hw*Tnf5kAXNsXWPfIZWakb`c)J=&45&EA*${=YFF{dktRlceN^%+W7y%4isMx8g)zmT#w}!L1G#bmFQ#P4#DdOF!EhQ9Xpom9rP4HIWQgP^8~3D7VsCX9soK{pTmRQ=F(ncw#N08nm=7tl1n|WJPTHIf%x$=d#1<VL+&_+xhkld36QO30utgfygIgHjiN;!qOSRJ!{oB93z{sE!Ud0uxEUbeUC=gkh0mcOklloP1bDmnRiu;=dKi}(Al+&H|sMG~}D<iJw!Z#w6&gzs12G}va%Z<87=HnV_fR!cA9<}UrIY`QvSpuN#OS2>~c>-oqt%TINcUI~Dspl{(r5q{9DK6P4Z?4i~`N9sw^HADTe<oVaA%*HwnNi%D5tt_EpqvXe6~A;@@l9&dun39A+yzls@Vp9$=gUju!oEhMFxzd^JOKAbl`eHtj#`vwG{@1M)8BUhH@OOjfikF98SZq43^X$viEL<d80UI!tL=}h4TgGm6vsMct}grdW?vJ&SaB1JpR;V)4@Te1PZtn1W0E(YDW`J25*nimo~l_C>(V)~GnPY%C^@6fz$)~t!S-2MLb)}hz(5#4p1LZtiYb>9(;925#^v=!O!kk`23v!j4WymeI9|uT4ATRe$9Q?!<+M{wec?Lw<$u!X>NeL;=B7A|H@suiryr)wP+(zpeeK8ZX#3^IcLo5ki4hr4j)9g130I3~`txKQe__B+&{MX;2wU;$OD%IoA$6R|^F4)!WNKJE*<pH(Wh93E>d#Et-;t1GuIYCaR<oqO;jqB-a0B<qE@IrIvxFCi+*iE6=!_cPl{|P+6F-nGZM`ljal9B3Q?7k%;@ta=plPrgg&TdrdG@XDTU6Y#H&#0sl>t)>@Y*Y?$&rr(N2-3(h-;_Sdb-2=QW#*NO+{E0H%1;EHF*LD?4>zOzJZCrc0k?dB(Nrx0`97rSF7oWgZ^{tj&Lv#VOuzZz7+2|N!aPVQ4R>=;k}3)Nhh~z;5mCBi?qZ?=m8t@9i_IMQfr9a*x;dQ0nmt+ae3yV-dH?&;w|;i2lPN#8TevaEVsv;S*Gv0?fB!v2l{?=F1^oqGYsN;aKL?}eGjM4WfJ*_ej*3_Y6!uHBYOO(j^2bJkO~g?4g4v?Q+PC-Kqt<`swjp!&p=0N)d?9kg<p%kH_;dpK&?W=&NrC#$wvfB#DS{NX3%;Ad}qKeU<*rm)KN>M62qp2#J-%h(p2)^5W<m9Sup`ney@GI6}&H-Y9IKrf>WO&VcLy~4cXApf9@-lhanPv%6;W89?g@_=2VPnt~^B(<?<kN|Lg0l3hVaK7-uOA%?k8b_%c$nuGKNh4nxF1_^G~_LtrkhzqVQ}sG@btHhHFE`AlI#j<sy+nY!4pw|z4(pHX!8fGZ{QvpMFc2C`m0T(gKMo-|&`@asisi4fVMB-YXD80Vn*j@#u7H6gy*r1jygk)`D(Q<s3eo6#3uz+PUdLYy?s__0hQaIEeqDR*wRGNK(}fe*;@U8Sc0yH2kY&BWLpFV=P?Rlak1CYX>Afg?duCGe0QZ~N`MK%(uDAyqO!NtNjZcSFJzpReqjAn<Y(pZ<Q(JCzfX`g37xM9m(Fccn~rJyhRD6gf<*9=_6o^v9&ezCUn9J}ZLZ#`wgT-mhU7DQzre#CFc&m}vr{2*>BxLx4T6_<ggid`b=cG;`FT-hzmS*&be-fi^f>8=2x4#XR4npqHKlonxM<BJ%{?AW9phQ;E`sA84^)#=d8n{?gr;H8wK}4ugIisUE_&`D3=4#5rOeREn<E=<P_Sy_NNg_lokLEuDw=ws2a#CK~V96c>qZeqgW|$X0(=M{6_%&Jtng17HR;k5bBZsa@%%Q8tY=tlz_8+?mGGE(Cn=%_@r|cE_}>G)Y<=*?kW!)z!bJDyfSk--S_bpvy*t>KVojiuodcMxXJi8c|~D70tNn>+Yu;dIB@WR%W^T1^`q8Ri;rRYs&oVb^}f)!C1o;91Mkq3Co~<cC1aGV;9)pd<xm(b3(vqwh!6dZj~m<arM}9zp4OUf#}IV=+&x!mQ%QOaAb0I^eJ7!z_Z*BfIlo~3bwO#zdg7Zp=s4O2WRxZ7)IY=>MSi%Jct~q491FkBjR8UL->J<PjnVHsj`jCELL7FdZfCZSUliHBR{8DCy(r>^@7`w%LFXaaA)q*B;c<r!Au>aS61pGtz3S_8Sj-t66&M%N|RJ9h#q+g3NJtYQFK2VqB<ag#)Gv(HOQ_>g*z1%*}twRPImjD2&2j)MfRMd)&)b^NKYuG_WuyI%L-=ntaG_&j*$u<S$?AKW9z3;=B4Zfp;zepg5K>Fz9g&0c*YGPEXYG8w$!)L9m@A~R^{2J^`nk3_4(*XG_?S!e1mWbmG7@Fpz5tXu6*YiWO7C1hR>SSO!_<y5cO@|u#zGOkyJNT^aB~SO1_N@$Va$vYvQkgMazX4%FdkFrU6M$TbK1-H5D3fadxiPkk<e*Q?nh#-oi*y&9%^0pA4u2G>QydKw~`%A6bD3r<CZW9H3k^lBt1{$YrfsZ8CoTTu`ODUL41PBT{vm+`W*uTcF%S5B9Vg&QJS&Ic@L}m!SXRI6PH-=M+2{8KgpF*#;$93bOAepq(?Yh(6VQ<EJg6GdZ`KD4hc?VY1x<D0oT8EHC+rSWe|n6Z}Kv1x~HvG1W*}-UIi24sxVb{5VEhE)b03GH3VB6M2rRNX7(E6C}glXIGb+?gAL`H*84rrd)-AO@_ersaX&wVQ|=(N$Ig-#OTZ|jWeRQW>^w}^wf&0@o&Y?LAT`|u2uapgZ2DG40%~2hY(MtssvHid_miNE*ZO3e@R<rxgd?l^^Jkl^vaxbytJMt<X=J=+gQpT;2(xKf~UJ8*Q1{OJ^2t*Ak^ESSHDdmg?`B|oyYD5c?B%=mi}uQ=nDk=_od?KYkJ_9L-wY)*%@CxvUy@sCipg_<EQ{5Ac*t#hNqMrkAd^7ybkA1`#=H_Dq{!PEF#in#^=w)qvmtVSdc43B{6Rv!rTkQ5XJ1h5fA^xOb<kDae`DQ9!<pPFC2st>jX=(-Z2_~>RaP2N}bG5MQZ9%$jn;2u)vr-698G^>K*(Dp4bKUg}t)EHB}wo{tn9J>FAC=uIG^(fNjQ9g-fmF2Ld5%e5rtI;>%5pBn1R9PjmzgFgV+jnD{;II*sJ3Uf~jr7Lv2mpg?8OfdI2gW&6eu8Zar~E~(owsw!Xm7I%WeW#Ry=$P@LIPVXa_I%+k#8PAsm5r5mL(OiR)#q?1#VlsUX5=SYkDF-!BF7*fU<*M}pN))dtOBc?t+taQ#dEJ$h@Gz)aE4=g>fKfs_ILP>hxRT67e^L6S6G3n}HcErPcDn09GKwQve*aX<$yhH=bi8hJmi*hfLfW<iG}G=1QK%Gd?(I!z?Ct@yl4(&qso8f`YCN+MZ9bIi5y*`wW#c@EN$q)Pc>u=Q*bL{al-+8hRWj6OwnUG<euO~>?+<CkjW=AR5KF|R`I%|~L8JpOq(D}75R6n<Qakdo9V3A@NkD0akP^5PD^Zeh)~4}sBqZnS3zo0DUGK>oNp>NVNH&me;Yui9jk-x;Rr@621MmJRFYI>zZ1<bF=wvg159?zoiCqdqhx>+E7Jw&~nvp!EhnYvin`|ENicH0H#v^=RxLk5N#eQE=UZBk;__05?S^X#7^yU{Og)9BoGGGT?0AU5X7EO6c(A7c;zMVKO73Fb%`SFAS+f|O9qJ&X#hqy3J(ifepA7WAUETvaoS_ydAVOj||?RS3f^hPzYg}FnLH2{3FN(==rQM;YYBdns;7f+9C)!09n$bXdtsV!JjqBq<N$#*=63W%SLC+mHVUU;Klp^l^^7;y5$zA%>FM9IiB0I0O^UYkO(=Gz1$gCjY(SN+Hj97gG#oQbJRV}zmIaTBLO(W{a0PR|F!g)bUix8yGG$4%sB-)=|pQf(x=r<zi_*x>C!h*)vZdu1Xzsi*<yWAteN`uka9MVl4>q1Hb?0h~bR=I-Gl!`*r_tD7EG+ouZjAqtq*5{ra|(b%uP@H-y6$!2I}AQkqXhJfkAtg;xGRid^O6YoVZ%w*j6Pk?0N5O)UziHktSpW@&&&fyENrSRA=IUy%jioASIY-{DcE}@-f&|m3Lv6wES=2M24%a&a{Y3^2NRV4Pk`IP_^Xug<|#scqPQ2`$}9BYNs>|WrtCgAHlgui$_c}Z90Z>w4HFs8=H;6hczr>V*&dZ;1C!`KtWZ<7Oo(0>-c1u%`io=rHHJI}?|rKC0eT*1NGh180kL~lihf$tT%<3qepBO|?T2|r{VpcR{B_e4?rtF%R<Bq(bjfot(Y1o-qs6N-zZufn`XXDG&$rcOJLlZI)*;o$geTQ>rf4_b5{-86}d^>+-}fC9<p?G|68;X|3Spd?B#=&1MpWz-%^h!0AVLpY8Ctwzt-Sh65$I(j8aNX4z0T<^Y6P2vcA!5S2!b5#h9$?EbHk>JtcPK1*s-BpEaJ{m?be9yYvu?SJ!V&-~;Hz6R@_ohX!CR-N_1~LN_t4KBaup|{X6fE1)EUa<v)?vxM)l&^1$skKL_AjdLIH`{Snhb188HJiE06dd4MJi$Rt~s9FOlR#H-8{mnTa<ul1Xag~VojPg-y`-#K`l_o-(f2LnyJd2lx)QRRZ;6J+-oCq5o?iHPab683C=l?NFvqo7VOQ{k}TLB0Vw1YpOYFRz$(R@2&`XWJ~w8{p{@woRx_kEIuS=;5f0T`9Nk#F1MX#fAg)_088lFKYd{xOWq=%L*7YCKBz`Y^k*E%Q%hx#MCem^Ky+#y{NSi-70ZUy(q{B1~)r?sh6WN8auK0PxCWJ7o%9+BT57^r9@P?vD1`7YwAYeg=fX7K{8OA2K1k=&sR^@>oS@63H7Ll2xTy`16DT$Ihmya7lOO~}G-9eurN7Baz-4_LaGxI2T!~-3?y=en}085+$0sJ7-fS*kWqSw}WcXvnA|KSNqL~Qo-iU)o@amW*vSDX!N7W%+2eFlQ$>YhfVYaGUVk6CzNV!S9VW{@1dMVW*le=`V1R}Fw(=fa~Zy*x2jI<cmr76(!r{<qrsoeZ}Zc0c5Wt>jr$Xvt*bg=NO5RAO9e5M6W93*Y423QAL701NY$nafMP@u%V%oLYSg8Khx>g@POf&{aVJUxHPDilt>>WwVA4s%w2^x$lSb_QGc^1kVRBCBQ7Cb(K3#_%7faH>tK$A0R`gOPsmo#ANd9XtpiUQ;ioogL8orAIXX?86BA-zc6e{0}wf;9~q`WBFWE<NE|-+k~q7QD;FCb{S3AO?eTEUP`n)^Z6^?!Q%4@+2@ZxR%ZUI>7Ov?4+B_mRMt}9D9L*TH9TQ$)0&G1iDc0-DEonfK8WN85K%@iQSUOG<eQ$ly=mu*7#kbt!(<cRW122lggVm8k&fP8j1ZA6xkw>WpbqFOQqnk4neu+w7nZhJ`{1K|as>$1^rli*5!DzRxJX2j6p`GS}mCRe5)k>~Pcw7M`kE;-&*CmwbNrmrs15{zYZV-YtPQk^EaBA2tbS807OtdR&dhARdO%3Qmpix}E30$}D&g%G<wtGe^D=JC3Ad9l#o&X@^>()U(>aS~fy_(l!XymfS(FrhOMwWv+xgzIu4z2g=)OPnk=SM&9+$ne@ck4vgf-4xpmUE9i0k|pGPVB4v50GXqu>p(8sY_9^?k}E_ZW$@BVHG1F$+mOXn_?k~MW+daRV9gK3`I)&5{W(fj+M$`f+ZSKfg8Yl)-?iPdJRIC;c0~g7}T;)J|L=#OHT`!PC&Oyr#(_lVfF+OHe1DRL$kzn+`gPwHm)NZ=zB=;TH%u0ir(ThPwL1DIL@a~lA*AGb6HxQLn^+aaW3tr&Q=1lobmOn``1StiVOL$ONjmfP}oZONTsI2w{g^M2@Dn+hrwyjufjhpFIJr$4?i9nG909?B*n%o1;cw0{*^G5wC+J_*TrRnf=sWfQRf5&yj~qM!a?KhkfE-repdKm1R-1VxTg5Yr`>OZ3^1T~6W)isWPl%U2H+_(FYvS3nH&ZA#A8^#B`JH8SGJLI)>H5h+hC@cj*TCDPIrLX#zQ#ekL5Q&5WnK&(o14a6O*M(6o(;=cx+i3yX_SslIew??bY4d2rTy`Uta;{Y#}J_2__^&TOhX5E8gNAg%g?tK4s!*%Y7lzmfp7F*Skw~8mCDw1*uLDC<6}w$Ij+U*e=2_9rEbO*P86njCPt1dE(<yUp!A*v4yCaJ0vY*pWc(?_ClAe$&>@}Zm9eDn>1wev_*%t9I`2fEP`}oc|nLo#6ztmh|v`|Yp|Znq(4BU_h{c^L49AeJScy(0>^)9m|*&hUnZxj=Q}|X#Q(FMJ<Pbej@tKd2I=IiM1foibjN@yiVOC|tQf$h0h&pzydwGymfWa=Fr94IZ@!o5Xusj9>w+s4C0t5^Cf5AcFbGdn?$Vccuy}vZxBf%Ijxel7*r{hia^HpxA6P;r6bmMl4^FLsOU;#0T+9>s@TnlQs2l$u!gBlbD|kunNx-gQ!#0lkzQR{M3>nGL!UKpRkkrR@Zl=j<@kb;mEFVgUp7rbN$Nn0(1+ZLk8;iJ#{kAEm(?MVs0GUHgXMV|UKRqDkzgm|~z^#WcJvYF9UOXUWM;Pq4e#+r#WOomf=mWAr4^myQySf5Jms#J_87h@AigV4SkwXA%JrFp(Jo6&}E(E&0a>OPF4I)S|j!EPi94s{bCU_cCq}eer-;ZMTeuc&729`$XYEE+*qS-g;Fk27-k&MHQpK{M6)E<+Q9MG0RCHGpiK{k}i;_N_V_ZS^ws(eg*ig1^E*h7(i^s{wd#(VZL{!3iN>88m&MXlgKkNl8(x{$MZBZvP4^}+Gn(^j@(d}JsJD8|>mi_XX4`kZYXzPvrIe#NUIyzlyI2}AI}JZGg1%M0^WTo<0TBZ-dBZ|HvGh|{IU+?P>fCOzm!6T1l#<RgxV9*&dw`$?9YK$1Os17E>`U=-y3gh><8GH>zo)2}3jIkG#PAOamJen4NHGJKUYFKKSdq88Yc?*+41Yf!)5!LY_Ceob8ll=Dh~pvFo=`o2+Wl1lHMm)S@H^GIuoKtecmgN5>oh%aImCTr_hRx<H_;dPQo=I=&?zxSdfnPEcBTiI~g7wrV_v#SHdG7h={GXXkjI{X8y2Q7wynf~?KICM;`c`kVvCYak<<lE7IPIj1A?#|&1so<`VDFCc*WC;m3FfCn^5nR)60i97ttsUY2G*OOXX6llcWdb#NqV!<p|Jp89vUY2NrdBgcQR}s_C4?vQlmr}kr^|om{X53elIgfFj9^mw_z02>Z!S<Xh_>d5am79yi1pi;k&D^SZ^kl+CT5X43775;vn$hS=s<1o#O^V{f_4mB4)Ut3)alk4=%V=jD{#XlH$C^re&}P^(I8eGVn{=%USX<vu1eS2XY7=KAOKD<$-iy<M2aeaw+z=bb|T)z<L~c7q?q-gRi~I59fMOz(J^_B@1{8t7q%YC{x5M+WP<=iI7FnG`2&W@$me~E^FB&)WAwF{5&3S+He)n%8SHbG3FG3;PQz8)F=25wD!>Et{*h8iri=o1zJiR9g<GxjBJ!?65qPx9RLY1J3_`WlRI8+GAp67Ax4B-AsCnISTd*W<ZzL9^D*}1(nzm_qp;LYA$dzQ6bleQuk>%rxcV2qx%Pjm#(IaD(%&MT;<I1UM6yHE**Xo7d36qu!j+(h-nhx!-rZEENt?8%p<kj!!eY@9_y<YTs+RsuQVc=^wN&gd{P*T|A_IO`I(kGlw^Rg@UR|*HyFXP%hOe;DcQxQMnPl|FZ9myn0?<OCo!%6(fUvI2#k0MQ;RDwsh3(`W1(-l*c#aie(M&;uz`kYaklu|BUDPJ5+vw*Ego1!2Dcau-tzVn3GBJTcM&!q)q5r(tj74An`_Hf5O%i)UJvSnYIK}sE2EBy)#;t+G4=-(boUT6-?8T5KP^fMogmAa)A^MM8|q=0C7)WGnNO*m<shS+SOYh&#4j{_)BBv5^WEc0D&149Idsxi&yKHQ`{Xr7JUqm3Eo>BEwC{1fpp8i*~`KhOU3<y8QQ3e9ghp~OO@5r6+nmp_e;HB^1iB3Bn+*>L|2gJ6cBNv59>22;W)co8&<b>UbmFPR7EI3+ESSWz7i4MBOnw((?>>UA(nZRr$$!9dZ$tjn~weNs4o89UjD)whp1d_N$bfls=Kr`JaaxgJNH)_gY)(*{Qx(K2=E{GRj*jDCkc#EzROHZ0MH>~AL)N`R+<x;U(E74V1{vS_L*4>CVC00W}@Kk|vSytFQhvStlMU;>zEEdNdmi?7g@bT)m-0#TfqB3ES;NT5pVGFS1&#kSKy#(;6fkL&QmlId_X9E6FK!%(qZre(wcp9W3h#Ef*5x+x^dLMe!rOIcMO?IPr)CsHL6upl?Komm;JXjBUS-yQr--~{kg5|M=+t%4XF=nYKX*g;r7BW72<1vzOiAH_nw@G*$ar6W?Wfea0qg@lRD?JPmKzXq;gNk-NK;J2Do!|7A`A6r%3wt^SpiIJoL5|~iAuGXTSwGhLE07f9{U~L^Okpo&|7R?}8HMAS>W6-HbD<`J$9}s!M8J**VVV&UMld0gmbs#>*qD=b!0Pc-jM)Us^?;7}!;ZdAKO_#VS*k^uow?6bZP$RIT>7mS$0@Ue7#x9|iC8^BX8&M`bC-i^SJBK1^L83eh*;QRCgedwQ;q`EfRFTi!jp)qiwa4FW_ldZa5cep&QC~j_kh1Ek){~{?QN!6%(Ec5CP;X6-kdQZ;!8e=U3*KW55={i}iV#*W^MyX|YpWCmk%oM!)+e8mXonZ|+oyo_BU^xpT9H3<V?<cJ8f_b}qk>PKWXH^xmzEIij~wuB1suu?GEp>tvRyeG&3|lacEuz;--yTTxg9=pp1CbSJYO+c!hrJ?PlB=^&itOX`euj_3zS$g!l0$rEfl00Bi?qX?674V*4ir)v{%^c2^8I|{}ur1Mh=Ph8o%co<)%yp`f(NbWR`vk&H|c|wr%27;P&HLdWBO1Ml(np1XTC%$lWT2s)}96HG|giUW49O-s2TerlaQZl_ScIy-O{<sYRhq1%3&W98#~4VaQ1SpOyl#pfcF(ak0<o+tq6hO?tHhFp=>LMiQIkbmraDCWNnkQjzPoh$g(p`|Yw=pc{A~nHsDLc7l4=EQW-5)8-4TD(ExG0x#fs(w-3Ea>-K!S$H$DEd%ZT@u!L1gmqiqG0&vwTTrgKAT~mFSPGd<km)n8CoL(A!g{B~<>JU?btV~9%}}(YhOn(1r_m+!=eYZoAzDlM0t;atfhZ}Q1GSy!zSTZLsis6CQXKAq6HOZR-`s92K9rY6GStP(U1(etP=I_3CO0`Z=SY;I(U~caya7R4=4<Q(n9suj;JCNmFAHu9;R|b8kOm*u4@B?tw@mC`bKW0sfhxsn6tNDvEd@4gHXEiLcP+mB_R|JD;*5H?gxh2$UEO?cYym>vKH$IU#($;TM7<;D|M=3E(%*ymPQJoWVj0PBzFw4uOy>28*dDnGBQj$yV?ie&1Lo+l8_E10?6V|zq~Hklw;%|4+TWGGzNv}~f#%836)fB0uk>l3hD5h66KBI$170m0qIlc+uUb=fC<Kd~rIIFL{og2kzKap$o}@Hho#CNrheJ`{Iw2<syWpb$vj^!?z)H(a6|oTVQEJo%dS@@MB2nZXGk!vS_P+B<O%MJr1QHGh0HG&VX(rvM)Nhn69BNat?Nag=;RC2_SDNmos_)fzcFp_(R$uwpZS76ezv=!sZl!%f?0oA62QI}Tb??h&v+62o%Vvcv2PN+2)#5NU)U@#|aRe=ybU@xj7eu@*X>Jb40!c{ZM>j_jB3a>f47uRl8#95YS^n^9!+-^G{$VLZNku6K03A+k!$j`C|M=j=X9o#s^~>fL4ItzjhFX;wOFbg$J^&0)Y{h#t5Z2IESP+bo_llX^3N}6L9Bf+Cdp;9QYzu}~m96syx!T757zpIb_kISyW3gs#3WukTYvF0VE!YgyL~R*=Qg5Qy8{*4iXRHx~<e!#|7eo5vL#7+Nu(E)@WC@8Av4G}iYk`b9>cAP`tk+c*EUruQS*WOsAyPsyfqRQ{kUM-^NEA~rY+JMi1pcz?@pY4PvTAFt!{?oNXa+hnA4!k6PIJomz}~89m`RymEZhYr2nge6o4K<{Su|#g8|%gDR2^AV{BF<(`?`a3tp^(Z3D(o4m`lw6oXcf`HN9cN@F}9|5J-^<eukA<I&frjQV>@>>A~~`D!@vXq)mK#d+CSCORJa_nhp9tXs&l$r!~7;SsZ6_N~K@}YWSF<VOIu+z}p=0hauB5fr)I}uEmu*+x;j940TmjXqh$|0+4F9wdMaeMws3|_RvH%2ux$7CKc|%goc-e%U>Nr<mfb5u%O(KGBrLhrqnMY?d`+d2PIyEF>VM%8w!K=`dCC3vT3N0plpV|*yMSWPU7O8^{wyR*(^DzVMIC}ibw#luu(DO<)74%WOv}WCqGo_o^yuvRWai;bG=gg!0f4a%8uh1L_Dz;3sgdd#$;r!pj)A=kE1|B;3E~`4>PQ+<zmOpr)i-m(XKiL?v(124=LkPgENg^e1HKe*c25Mvjk(J-(`3cwBlpzE|#-fi-4G;`mdq7#K1EDZqr@nSWh~AqXP(7!Hr95?v52ENzi`*sgE*zBY#emA8;wcO9(dfS$kZw$l*|{a;z^&C)FuZ?#5k*S7eFrBEW7@*VS?Y>V7(M31hG>TCN^jGi$;K=1{AyH&{Re_q2Vor~9TW2zf%~&QO4LpgRynJ%~S~1I^aABGO|IH8vH)<img<^8C5C&+4pPWL4rDpvtSM8FCyjpU4ey+|b?cM|vEEW!PJK%snB26Ip_m9Q*|ETIp$kBh=jRDIt0I4yxr{`&FPP_WM9XF;ift3G32?4m-w@`fOzN0Roh9fJb3s&9zBf?|2Oe^O~Yb!T{%Z-nODvmjh}t!T30ceebNnKz`A5nScl?lEiTbM|R9fa6@8}hOJWQ+Imk&Vp05Awk4pr#3<Lh^dJHsG-x7Vn1#id*tC5K#L!cV)r2;PZkjF^VfL>fQUnATgVP$Iy?W76?#I6I_DT*_6h*Gftu-AYx^bM?3xMt3BwD@3s1qT3D<nZt%ML#P9(N`X4RX!eZB$^hl5>MtFjrECG|jISbCRZ$aX4TGg&YG12kf?Tjde+ZgpEdR6cy<X?p()H4>{(1zn&D<ElE_HKnOs<jCBVBL-*3r;<<to*P8SB&gIpB?83gH(s*?YRw-oZg)Yk6_Sr-f|4-*~%TUy~RfxqX=t<^T77M^pFc*vBs6dNTj}mY`%i$p)n#g{Gr}01zH5EAC5WP>1QUx%+lC=`(pU1vGU}t5rrYZROwfdvnCS2LvCsC^;V+QFOqYQE})Cl#|^^1$~gCualLMgAa_DdscntK7nXX$CpSSu7L{tT)^@$f*=Ay*B4GEVHdaLz~*FtjL6W-4We7gCid0s9ld&(z|L%ArL4(DY{1r9J?skO*z~s1pCKtg~9(6+Lh<4JlivJ!lXv^UJq#p`M=MP6NaqT&E;Q;qQOUn*^o-JVcN{wI*eu1boX2E8{(@XGW_$LS`O0--Zr0$@IW13%t;K=gJVM|A-(OTL;x3#AG>4nI44-qy%moHUjyOI3oa}_HMXXo4$z)H~e$W87QUl$|Y1zXA84=O2B2(DRzv$-l*C+$^3#{P0|_J#D!l)r7?=lB0?yK>(b_zCazfKX9!#O%}4W~@~|5a<@RsO;*-G5K+@;?Il!`Yj<IcPhJ76+^2Xk3=gnQ;vA(G3J|(&FK*rtm*i?;aoRoF7==iB2cNi7cm6nZ^_#I3EdVzLb@ao|QXHuVStYt&%9%N)#6V9Q71wwl;N-ZkkXJ&x!Ytx&jm&IU4Q;N>%YkDL?NK9ew<};Q4c`V~Za0-0mgv8v6r=y4#s$vcSoo+HAZKTH0Lzo&6dH!uNqH|%Lw_?eGP1fy?;EV0gm8|5k&#SdxK`*1`P?&Ot^KG*E_2yIt(>_-(tm~cR{E|&7!pTP}`%4Qsdz5tv4-IBb>4<3$`S^4;M^J*y5f90}XVJ$JKsx?D5K$0!TMph<_ay0EKKN-d!WEFk=~B_mE&7Kr55aU%LBhtgAprIq=0ts}D;Tj9i4hkne*#W3qmiBm$&eJWlkg~~&mLjfK5Xb#jLV48B7R1Gai+o7d_qWY*z^HW(O(1{dRBY!TExk%_$3T<om@gJTV`2ABYTmIP<*L4^8?LecRaYL3d&5H|Fq=OxgU^^_<?D23C_X5v#uwa-uVZP=-B;K|2>#7%Ws7bDnlaws4zM6%Y5i_5Q_2}B%(x+ktIeKLp9uqsFpZc5c(F@;~Eq#KNGBkdgy4u&KTOF(W7Dy?VV)F+$QCMmYPs2zTYkq*-*ESup<-12Yj~e*V*BWbgK~bARR(0jw`Kq4Y8P0Qz|0IDLHIh{M)zKmRAnd#?C90f-GG#ZP}*sIJzw@^S=Hp91@;Lso+3925Rz}YiOe&dZ!?C+CQ3xm`6q?036a(b`7rm!o^5Uv(==r;LUep(<s`G#acksYXz~7o;eSCmAc!Asw5~j{OZ95D0QtCt<4ZfzL9%#z|(j(q>n^rJ9@>IZau}uq`!;ia$#&d#ah7aaoQ1|w)eWI8W#U(aQ^pQh$40}b1D)8g1*MH*xO3SPoU2v2jxlb(n<<gnsU)#ah`ap7NgC#=WBZd9|1+2V*_J=$9vzU>PV@YSK)z50{+ueT$I_jNS?e&Jo`k>&KGGf#YK4E(x*R0O_!#Kv6T^sct{k~3gJ*4j00T-e_1`jGsJ&Qx#MWM5=1At$P+csl}tsT`m8VvoB;zMzx*C;Bp73WA2UO-r_37CW^L_|#^oaWODMIVX@nq^gno4uciG6e)9qxs6Rku|O9yKGmy$;io=V7eDIkI<lpL=rrD0elLT`5>o?w;L2~&((aOkLu4p_Nxk|fQpW0PW_Lj48;t&Ju{^h4=E`9hZgDWwnumQCU-Bgi89C=_CLP!Mus|Dz$zKoOWDz00g=gsz35er6FXHia3Kx{S_bf8YX+MZZ#2&7N8U!nsUL#pa_vFCGf`IhL%dC|$)CTnp3XBbjG^A_UI@5*L#&{Ud6Zvc$Db8-hh*OO=edQKTfnl(bz4sp$$K`$3G3&aC|4)9~i=$i$_0Ksq=pA;UIHY@)Ym_mH41;=|6H>7sIxhdVL<&wqfa`V6QYJgLC281>IqH6)80bDL{r6e%mb5dMyN6x0>nvr`)vP*OS?w5!ccWM;B{fo7cPH%RG1Mf%W-JQcHu)EnKvfybAe4tB&*@V8AUOXv_*Kc+Dx@%}U{`W*D+NMchj%XdR~nJ_<4J#cJ~>Y0vN!`7E8qov*{5Bs2&WceW^oKJsAeq)!dS@7M4GPh9?5Sb+@D{U+l!AaiN(y#>!npNJ1L%>WbwqY=NZSkMzSBg$&dD7be4SD?bG-0trsqfLg3s4Q7%g9#>4^OAM$ck4TLI~-nGM3x&zzjJ-EWBUzwrThwD=?xjTLVM})xi`y;s-w2K%2ZcWQGj+J>f!VD3T)+w@wv=gm}VrAFD!}Tfg5`lHi7vP{asXXj3c@bVb{I`>oAJiNVZ5#jM&?CG%e>eSrp{!BHLmY#FMK=EbPF3M+%Z7uJG!RecJ<UNpGTMf_%b=;Go)hu|FEU{|BO05tw&&;p9@II)%wpq@C%AU_4FV1c0DK{6yGv;YIq6)>JP{78Z2ZlyTl9V+-T3=alnTQFNP19ryb#b+hju92MtL7xngPv}QhsCw<XY$Xes&!oTzz)SO0)zc759Tf-sY4wK^EYGg2hDnDY_Ko-3Pn*lJ54e?JK#4&>D^svve1SW$`UvY;eCI#NwUDp9{wD{7Gejd2Z(;0Ayu9vtd>k@kb@54wg~>s+Cz#tt8B?3E$<u=;(U+D7e4Ze6EA}V@ytuLleWjPTwz5=xtY^kN(*EB`0R7{;BsL&8xV?H?+mmd#W<A(G^X5Jiz?{W!$_u_dK2J>Rk{4doQ_0k`b*2XIt%@IZxBR;V3#JiDm~hXDm!k>R3DPdD<)n9~E5gC05vH0+dZR37yzmFggx8G#2ZWF&5>P>Ej$JC>V`0S)HC8$=te4<k5Czp+7Y3r?tTvJtDqz+#*ZCoRdYC8{H{g`f(itJqPhKE22Mx;+By!<5(0GP3Dnz5tp=z9&O}CWf5{-AyM1c8@HiH>yNn^j++uGZi+u5!tDT%kp>nQ?GjwvCYeOFbEh$E?e<OxGACb5cJ!U%6UQA#hnZ~;Fx>`VE`%!Z{%lkFiL-%4rjOS5Fx`thd#nvA5*X1E9!?7>xysIw-F53NWsUik$t)wlb`;l1b#`0TMgM0_WIkG;iI+27xNPIt@G{cxE>O)N>oE@TI${8V{2+TKFq4?RN^;IV&mNB*^4;JTQN?2tm8`rO{M!QVyc!*dk?32qD6WIoUD0I@jKQ5-@xq2PV02P-!ckCVr2q}25N0Nx&GPEOr_y#CjT{r{u};k1JMKDaQOq>MC8V8Q&$Wha)%>P6r{AYR5yyJcm6lfV*(aPNf~V$JF6cNXtNs(Lw7b(EI}UrIuOWAhpL;#p=5XT{0XZp^hZ21Ao(r3qrHl{2!xb5jBnpQaLVpm8WFj*2^!<PBunB(KVvFW1E}8aCr(opM|{ooxxmq?Y+3VQz%L)GAE^ux1uztjKish#xlmRF0^vh6xyBw3hiVH7zQOAf0N?bHcgd5u8j!J?z38FctEAVQN}5*lUv<tf!o$x_=i1!oZ%;2qez#SUbleMNO}1K>S%|TV$k`P+Yz{Xr)G>O#@h}X%@Cdo1o)G$zx3@Z1QPO*Im(2iDr$&c-rpbs}AWT3|feVc)UD9EE67N7sO5t9oS9G0Vc6OA-Cn91xt_{+ola~kX2`k3Rl>U#1|5z@y221n$tWfhjAK8WMo7fSWL|@b7;!G_5}KJnx=!WG{}LzE>F=PUxb=C5(VKjhh@DOpINiiI~|C$#d<M0<h?!x{l}qAIc`oqE##sFt72`krXiX1cO{)X9I-GSgij_gGSI-*Vycu%D!zTwiq&gVWewTPz-pxbTIGyt?&(-y|Hcl~8mN_Ct;apAKK_3dA9g_B$_K{luUvm<VdQY~*T#FsbK@s??rQN9ipLOw8;26&huX`Dq<!FI?Wh5TeY-oz-r?>QC)6=z7^hv5NfDO9iYS@VvF<v0aLH{hwXDbaKa%kMNZ{u&=hpERY!!mjR=%-rOock)?s#qptT*!|$H}_|4Y^D#9WO{Zxfz-vwF{Z506Ydu?a`Uz6J}Ziht<U$qjtvdjY9W9wMM2WuA>axf5eE5>-NwZ8be61=h&XT#o#T~RoQxNYay(#5<K95(}A+3tw`Ni3m3f=DAaQTC7NP!#ssC8swNxV3U8I+msAX9*Zt|Ns)tIx+Er<+tC48ufNG}3;DiQje-^e|oPi1M#<{e{Yyr_{;#|iR*zpgP47Fel_<k9Bi%MJwS75b(Pon+vV|yz4xy=6X*K96(C=z88EsFmUFNx#0neQRx1#YC*D#}mIR#K{3Lv?zfkxq`v<}`6y6K=(auUKlfTj8OA)tdcbU_G%7HC3VsI(1nASaMvoOqq4a(1Q6XR_{;-XnzG+kZ0LYQCSW+8Ja;eS^Cl&oXsjwP9(45b`mB;?GN66kF0-ImY!olE{OXhsr?^WW}6EC<AYYZ-l6(Sg_GsNev454D?Wwy5d(V(sk<Y8=6<EUJl^C{fsDkZP86uxO1wpR&A_#l8Y?!eNL=IJ0xI<m`G7`*TMeKhRmVK=%d|=VDEx+DCCh`&pf;+IgJt;l4HGa^-ozv{>k2Xas>Y{=S{zmpvvvx#K|Yu%Iqy!on6e9>LGrsbtlIz7*|rGMHWxaMM%ta!4=PI*;-Q-Y{6K9r=-8SlT#ymSPx1}u;=-pfiE~4r_h|*ygV5c(@wUD`58m6BCO_lWEZs6Rkvsn08v{5+fqoZf9c7#}w#a`xB1)yl@0cl7fO705hLkN|EP!!*j?=g36HviF-sup&CKMD-d>AwD{!|(llm8jW@Znir65jaHp1n*N${nztX@;?elwyoj3}3G=*DcPv0`-hh1Lrle4om@bLkl;Z35ctZK@aYgcbRmduiFa~eVRjM*@O8zczJ`89?zB(Br=~U#s~F`ci};lc@)7;6>8Ot%yD@~(&H)mmgZx!bmczHW>8xzn@8bgqQQa;v52bJBmS(-rn0Vhm@8oh>u1^7lL9&!J){zo4y9axV!`XZVB(=Pf2|tAB@*N@sL?$Onm$9Aa(z)@{Lg#lDf0e#`;Hk>42eyvI}|k?q3gJ&@@}=tCg?7c$*Ss1Kw`BMQAw*a^*T5eShrt&$w<=zJ#lFFV$Fn)yz=gA8uZVJf@qO6=15c;&9$wSD%IDcs)L>`O@%rJD(foonK~xb{}o<App@YQKb(Xza#@gH7-Yhwj`pJ@up@%i5m;t(p~nIqVKG#&rb}mnY0wSH+Fj+C7!l>hyd_r~pX4t4+$%1DGav(tgLSwgyrlUx|A#1U7+q7^5f%GGu8)xiL}#SE@;R_vMghn+G9CTf5X9KfBNbX+KtRT#@l?H?XJmG4O0mfiu;3DFk62a`dn#Vb%br943z{rr%vZ(5w1wQg;hh_eYO5!cMr4UJ?hpJT)}K9~APT-@PNBL9GpU;w9fi;JK*Nm03Lnbzph?o;^&1!kWJ4uL6T;o_0$4=(^C*;I5px%(A_FT_zR8i{3B<uAhhug?0Qru=7$ZtevVkxYG{&3blkj+>d)RE~34q+*W-~Lv(aGbAkcU7L6eg9|sJY><LK@EVl3mN#YV&3g8FGwbH`_>6KQTWAgS{sem?#^#UF+2jkA!z|+>_&WD3M6V%S*-!KY?Ofb5>k+5~YZ}10{`Cm<sXn=7Iu?&}a{|h<V2U&QVrM4AsLsivDca4FygFfsxrKt$x_-9xc5rmcy#0R;R5eY$EJO-xNPN)oE(1+=Kd4*_6sSJE$~f)^9w%!qhs6?4TOh?g{#R4&q5AKuBm6s%Oy;YWOS7NK8=ehw(76!o#u_;?Etbvmt(AL8HwLa)5zZoR5u_6c^0%6)G!GU%U#ja>K>zfZQSP2KTZryVF1&L5VgekJ!!W=)amQiC_wJMk<qjm(0u8R;K5dxpV;v;FnQ~Fw+)<(madh9gXqzj1QItTSR>7;0TBb&$61bOo+i+@O)poHy55}6-oZqBRC2PIbr{ZSXdfdo_xgju)5KNkv!j;f^>H`V)9p8&>Vh8EB`9!^RHbRRCfaK`=L_^SQPXM8Li*v8d?yO5rQz_=DO~&(s|*G&19yG4n2{~CFucIkflbgfo1B}q=O}~+JrcGB*>cA_ZS%<;+%TustD9B->3$*9Q^YOx6RHWPD-(EECFsPRwTuxf^F$=Zw;d^T*6r`-26L7Uz&d6>=bn0DU?;-Kn-RXpoPZB4ml63)wPie?eugc`f^IFgbg;m;2@JI8SDX;QT1BlILh^g%|M%vN7PZP4K(k$EbW3JCb+B`-q2--{9%?B9lMy43?T?$GD48bvSYA5Spdr`PRL*ae|-4~7<a}@M_%RYU~`+JI0zi!@C8tGBrV!NV742>e|?cy&mM*><`~hr{9@6r4FQ>lt0D^xCubF{f<X0=D5{pG-Rw&YIm*t?Csfa)yj0<8eY@h{ABxMh!Cw?Ru5S$ne6h7P4|RiCr2>Kb6~dW2jG+=``mW6rL8iG$4iMyo#UClh;EzrN{>`xiKndiDDW_qy83TH>#etRXboHY&m}HExkA(02W?S@-9%JFBm1<6Lm}3zsq$Mp{-ij300{j-zU9)yFAc7Z4_%#?zz^b#xu$Khv@q`^9Baxtld_d0Nhw#t#y+mB{uk45&upp|BdXn4;&9n}WY#mcZCWWG^Wbcl4jbD-O^y(vt7pM&o;(wXMNrTU~h=^>JCr~?yaXiPi(Qk*%FGoosPK<JwZ&d2TWMdFopS#nD;``GsAjq;s#K@GLjJZlexNaT|jqy^;@j#DXT>knKPp3U+Cw~HIEL9-rf-BH78b}x~dUgqipkxAQh53?Rg&IbT<g?o^0?{9;m%7PxRMuHaLzi4l_!_ATropJhObpFKBmK^Tm$~?cz%M5SYSg>xk>PEa5_QT)Kh+dFEdV9?$;4Qp|2>x82Y<B|70ybsR%9pQmh4#0q3fg*(fW?23)+w8h>PkIX?EU_8@*7CE%{2(>fBlPLk>}}*I2w-9~tyb=+8emn*K^ot-~6s2eu=E=RZZR_&S-{EtL}bXod~33qi=ggoi00qv6zYkr9R>+U<L@7IBX^<k`?baV&Tc{eWb$YGMJ*(7l=-#*ErHY0lpd#giqYX~%>Ym(Bkom8c!$sUiy<Wx)?yw+ht(AnAgz%4$&pSmHR5BRqtG2Y4KQBZAp%7$|g;V1+>)@JK-*jde`gYXGdaf31l;crX{}lDHG<h?j9xg~gC{vwfT|tCFRy@!bj0#hoaQ-1$ds?c(CCyyOD*M__M{!N!V(Avj$sJL`xujoU*6)ltt_+51FT?u1V?lpE+~i*||&{>mN2qJ=AW-V@v2Nhk*n+Ks3mBD#D_nLAoc{TEmw?PgubBg}N<cAg8qu+4zz!hkh=q?>DJAPfMzH|{@wN0IuX7SXA_#frV7@T*_-C`$$68_3?Em)tdfzPKu_ipjJB?nXkG-$FgqR@oa8nYP8h5hw1`{T?<^16k+Ugsflvv97!zFYJWRe}MvLzf79&{ijY)JBxD`JzvK0a3-#j$+$o9L#tbed6t-sRu(J?mm0B$Ci}<XwE3*=|2a4KqH)prVwrJ_Yq;jsRJEF}j-3>PVoN`86*OmzE7pdMy_Hy79X;2=;}STC4O&Ynyt)*q6UGeo?aRUXhhwXJ{f$|5%8s}F-|&xZXwB%Yo{lOxdd|eZ!}B93YI>hMsjp_pmR>=0U_;Ik#vEuga%~;wVRavZ6=X1b$9nkISk+v?#mZ(N?r`O_lkLRj6Js3Qls{HABAiF7%FpZRHri6$T7y=y9{t?no8}stw)w(|*4m{MnJ4B6y2U3>@&7|u8Pw7?mDa`UBn`4IVEepgJ>MTuF)L{+62w$bHV$Ym@9`PZ23sKu`E;y^!F(NVGk;iz6!8tsAC$h+{;0wzG$1XKpyEU>W@44na9bcSimJ*dvzeZxhZY3CyB(kN7fdmz%c&6x5upM7rhzP{aMlYwr0B%0gQG|bClk8(t*m&d>ga2jsud7*A<dEB;z%z<<}XYdz(4S_j&550<=jmePGOgb;>A~<a6vR82E^3Vq6z))GJ-+4Y9$JG65#RRHtdVBlV&28(=0L=Jq3Aeuv^=nw%IQ3>fvRa)0lX}o!GM^A?msjq(;H*{LN}NM55>A&j2A36fVsg#A*PeYZ;1kS!YrcE9BIaVhTd2-(X1wJ{bW0u!XePPJx7SIXxGn^P2oX7<92;94vwQ85{XXhHFYBi!E|+l7$Exe(#X#-MxB6J;y?bJM+`;*&Qq6KJL)#i!M<uW<01N4ks}cb)VVGEB&kwN?Vog?m?lz7e#QQV1xW16mNzt5XoXkz~h0D`SKEc^W1dNh!%wyewZRi@*V1@pJf2+QEOV{TC2$$*hJaEsDe2ZTHkJ=q(A#TOl(QO`;3rAb{c>ZhHyH3XbWgt0De}6L%|f;JDq~m^y{dkfEtYs?4f;?>)j5)Gf;)W=aZhV$O?kn&IhOj-~~1VI?D|hM4K@KMgQ-Lw|{1#w_a#51`^K5w+QgPu58%~y=Z2j%?5oP@9gB8-7TZ+|LoUe`h~hyu<G&ei5-eB2pY+CS}$u{FHxo-No^7XiZ3dnoP*d`0@6hA#OhJhE(gkvd4K@+&WaTMx2$(5bKo~4Dh64(#Y7a`^G%7t)t|VZ&Ewm~Sn(Y*#OsAcZq?6`HHM|IbyB1i2%~$-B;(NDHOeMUe&KY3FQj7i93G6R9QOJE>_eNn8HpI<$x4evyW%+UA@GG%4MJ$|?qv}W@5@C3Uq37GWuV{xXi2TRca_NBMX;@jL{aaNxQ<;b(H#hdS*-5(iarvky|v}@#f2|$V;rWd<AR7DC$w-usYmOua)d4A6FwOb={XNp`o(Da=FC7*S#}GxUNEI|g5~amz;?Z0KCqN_!J0Sv&11sA?2ya*4?X@G%ys9!b;5`bqd;;v%H>-C=I|Di-)NY`mXP%Au*d+FKmBTb<rS6rF~L-pB78Y|s2yMSbp8`I)b?|_DZs(cxWGZRSGt8mSWL|MR~2?UK4u2Q=jds2*oRYSCl_!stF8j-^X9vbW?x1uZ}o`vh<%7U4(QfALW>s&$k2^--{G7#HV_kWLB^vs%BL^@12%z}vi{6m+<z-o42lptWES_Q*pj##xn#b$v%$HfA#<vd#X|-_R#=Wk<E+a0SD;-sLLX#c4SNOt+@i+Vx?sz^yb>_>;n&xsuYPZ@Wemda{nWnupYNig5e~UpcMH0MV^XK(h7dLi?OOeDmoIpMHaGn|I`=?Ow9__qiXh>>ZO{vvUlc_DT)n~l44q^oXAQ?dD%yGCi0HIz!dZ{B>GgQl&5x;>l09P@pK|As(SbWeWS5IVTb1M?L%ZN6h|Zi{WY{;YlwJZC=RKxsh;uAk=otXDiD}mR+y#b((YeR7YYELUMSJp>P8f&D0SX&(hWvw0Ev;`$EdK~?Mq>pL6RTxNO_uZ4=J6?wlx95~Xr}EX3CcK!1_&6a6Ie)Cd*nZt<J&bMU@ke12!TA_qZ%t&Q$rOJkyk}yvUPXdES^<4Adgb$o&yC*#71%Q_WD6r0x<wKyJb5I+?I@tHdi!)kIoDubydhijU3E|dsy3sw^92?XJdu1R2!JGw}-SvM2*)#6#d<e>sFw;+R_yzv9^{Fxq7gGJ{a!??oxS@64+QiW$i1VO8-E(T*GRYOZA2spE#LkCya%}@-(yo)|G0x2nZT-qNgsjR68tpAe#6F&gAz-e$>3gK-UX+XYz+dS6Q!(q}rTM#S<HUe%57nCMTvq?<x|4gNKK1x1x89PUtO&9yNpSq*O)SHY`myyVkbP&Ydl8lI$n}DgG79x>$1OoJo@0_*9tgYHz;As)l8KY-WwzxPva@4AMZym9CsyCsGS?b$`(yn8MZk>1JO!Xg0=3Q5--M-HyOj{jwb<O@iuT7L&5iNc89M0ZJ=dclB#c6SWn#tWSu|?a5=5kS`~P@g?)W)vUL^xq;lZxc4V0ISaV!E6cfqe?e6adjCl3AS^&!Bp6`68-mmP3-~-i^d=XFYf`({z*{0)quU1@Sw&P~Fz=K%M`G2<H2J<uu)dn(z~zCavKIlXWLO6#kRs!XGwwv1f&jAWBjD;|FJ#~pwHP|^+03LH^b#J(Svj0krv+$8z-)P==6AL(V>zt4aPKXVSPCOD+4>CmHGIFE5A5}v$TstqmGX|SV9~x|Y=7d+NG+bR#Gu{);fwxK>EAGp8~eHZ6d_gNNWry>nyS;5U0i{XpvCPjkbTcd6}2S)s@$q73v4sKjlQC;7opQkPhSx@T;@YQ<*GUg7T-d_PDezCQMk#26OA4rS)0*9<=$S+Zkbn<*f*o4(?7a|r7O0iElmLnSl>kE{!KKt!?W~PG|NHl5kf78xJr%z)si8F$|ob$Nhfg#Uj?`$=Bcw`XkCs^AUG#=;v0EwQ$C{W+&89-{GITu(V%0J+HWRv6rb9uB&s+G8AA#dDY!Uic}KKpV8Bjs1#xB}R}&|(tPh2qhKK4=5GTCkh%aS}n`z@?`&U#X&lC7IQ3q(K<7JGT141PR%U^zP4_1y2K`|o&%hsd?HtAHO7#u0Ak&sIgTFf&5n9sSLLq;jO$PO=c?LusP8Q9D~^chDD3hq-(<*KN4${NiSK#o%xqw=#(bnHkeQ4{CtT#oYYi{#|gmHU^_0yu7BLPRN>->wbEz%BVPv>z-P_29D$BOwgEs!Q}nn+%OoW}5tFtOgn2@cTH7nzI)y%s<fr;?2lk_i1JyUh|pJl$2>kh2ezYqRG)P$+u$RA5V-C@cQaTDn<Ht4OmGqi57B1f&ueE|A3{^j3Vry{ZM3{KEInBi47)XA=+{=``)t(li<%@h1h}ul8YfzG(Q78^+*Dm+j7^ZjF%E&RANzInM~aJ3*c}?7P%Hf+eN;pq6-H1JQHjkbAh|}dvvhWoQq2^6^VyQ<{8<EPlCx!?eKSBwSm9DN_60cW0QciFD`*q!^YbJyUr1eEQFiS^qc|SS7Phnmb%7vO-d&nY-R|1-o+79$EVtPhATu@g*uwwGGs^6C8VDO62IiBM-)vmCd?cdW(ic)GXrNyAfh7<8Da#|emvF+*(S&?Wc!H$vP`&3BEbdfJ$ADApPXh`UQGC{dsH-o{=&RW5O?WMMQK_J^rG1);~UDDa9HCtoCp>aI{#JtcEbdvO3JFVe|d+Ux!ZCoLm|1qSmc+Rd7@*xg^$)z5Ll#^WG|Ygs$W}CjpME@xiZ_I4Qr5KqXok}w)Yy77q1g6M?2HPb>^`{wsr|m>24z`g`=JjN^>ptj=VCBNRj#&txH&px;-OR5mB@Uh6w@7VHy9@kuaWYnK|lG&r$^g?L<=Q6~t(PYTN0uw=tIGu&Tmw(U<K2&yWmswae1j4+pq;EKpUc;2^&an*cg0<Yn~ycnyAErsl9X`C=itq!*brtF5w<MHk@Wsc}CA`{B9aC((oBg?ScR!fxFSze9l(Yz46QXHQ?QO+nN{Y&TP!zuGjOi8}&V*NYUbus&>77wV-zKquRVCl9Yi?bB39^#q$H&1y>6F5j$$z@SODQYvGpzyqMxt-7!t(>2EaqIByJheRgWs|?s&1i3YBhB;r9V|GJLp+VUGfqh?{^8^nYtE>`5CyDnGT-C#(?s>(vgjaF5m(CJ6ml9@9)703!pUaSRkzmR;+U8{!>RjD9m73D4!dgU-i~d_M!}HiM-#yrJN5OiG?r0kFQmE^&kmxk5(rU|YhI##c6&A1tCFX3nGfPX1g+%rW!FKPk4I_Iw8y203V#8}zgsx#)Tp4S))|ugSb8#ubV!TB$jJSfG*y{7}*IEH*_^L;>y;yV-K0JqGzKG2?*n1n<4@fjn)ae#r|Jdz@XN|2RY~|csuk5CpT&MA<|Bq}dO<Z4&mmgaIvQ-xzReor_{RJo&mG*l=4yD|{tH2wch(U>_Uu9DqmpYC~@|;Ki0^EkID{Pe%vQ`X`Jltg?#Ein-igq#pnAo}ujdB}JLy89i!gV)=Iv6qI1z6*b(jG9jLI5~oR`ivY?PT16t53&pS|-eT4)0|?L1x$vRNz=g_=%Zjah~C^A}9#<-J)2(JL0nKnO{}8Ol{GSO0lHp;~c>%V@8Z58A}7WmoYWRM4~SQXrW<5F<D*lba2S-JV<v_l8`>i(lK`8DlJ*uP{5a*nh1{DV>$T>ricAvm;;-t68m`s;klq!a$o8~s(@gi{9SX=UVe&oeyw!S6p1va$fjE(@K3iJV8w><cbK&d9YRyf?=<y;Uns@100J4kPz%wzJkx%N-xpY}=7%Uh(7CHjQUWAW!fCW%)@}}>d&?(1o`K9af@#Jj&{<VKn0{Nre&Nay7bl}5wa1xQW<I5X_T(ft{Ot@f`}nRJ8l?#F2ph1IhLagnfDb0!&(g}3OaRGLR$C3+gS}@jWdsC*VIFzJwfiRUWJdL8XaLl;j>&5kgQ<-Dtsm^z2`m+#tRQf}u#1kY)XMm2bdD*|BliOE+Cq;Y(qxKpf_FTxM;__q7g{_KiaN9xSJ(u#8Q}*3h~)BF5G0Tecd1#(!X@Hzy&b#XZ}mx2NTWWOT#*cU53Je_P<mjgv$T`vW}V_YOTPo5{k`O2VzI@s?DY=A>z=n0pUcFsG`;x{DOt3bjIp8cnX8A9VuRlXuL<2g7-drfkhtfQ#8UYU4&*!25ImVry7d$S@nGfTI}NDeBiZU5J?+%rEhvaX5zkR~_BbsP9#*!bVQoqm!LWeXWHczZY={G0D8D}!k}#n^hH5UY*3(ydo-OvrEVscu7YcsI^GpLUN67^&WlQ@kNQosls8-J@f5$SLAGvwhL%HQH>Dksa)$KC*Omz;2PW^U0z4^xD?$};<gy033uTy7)juL4BR%MdM=T>27U&W|=3a{K}^9aM=TT-u(v3BfUmblKAHi))cGQnJINzGb}sM-@Yc8$v9{b8D2EJQPALT{iV%({JfCHwJIjqHxAPN!8IfAo|`xC<ewmEinc4R(4i4xrycE=TcQ_yb>Letc&4<%hV3<^oaPDhctulL07l1~t1g?H}%_nOHPo>{_RZYVc){Tnt4c_e+dA@6iw?hS6W1axWK*_%_S~U|`<iVW<*y!UL1yOR$u}?8}cpl^I*&vj4{SHSPkF;tE2*+`((60=IK?NahFEG`wIgk5T~A)rg=H153B{>o59pCzEvo#&Xa*s6!D(vA8KtZA5nwf7?Pczm@=({G3AvD5h#8HkZj2Dht0{somPIn&7l|KXmy=#W3bzb0bA-z2ki;R^;RsN7q#~UChHJXbE>c0z#Gb%zj!niIAdlQij0o<q%^dY_If>AjuY2jb)~mihL({hBvbOfbi~4fRNfm3Y}>HE2*OZ3yQL4*yt=C0Tm<S@lJcQ$1RqDdoy(S0SPyz827Gd!TXU(WOPIZTgtIwCIEOlEprmX#n_z!&Qfd$u+4%vQNCpQ@OO;1S5|hSyAnNgaH+pN=%>Y$E(^N-hB~O`)P)eLUc6nJjl6mX2%9gLV!+ifA#A%&VM2o_9IvuQ9|lccc4c8EGVetL2PaWn?IJgtZMg;B^&?jQgJ14xXP~m{_yMp<^m%OA$M_Faj(r))xG$vBO7l71$}5Pb>bsya6k&d)YD-xj(rIpQ5o_$0A5w4Ns#>#IC_mMJo@)i}{UPd#7uRNEEX^XWY}PTrqS3h|DT+;T&U!|^B4?ue1~6ogSfOjgb*)0s;{a}(pb-*awZ(D5N4~jfnD5rer-;~#2Ts>yj#YQUMLX)Al2oRF(>54^CViqGG!oo++?5e1wVTm+*j@2g0f{{4NL*omc(rsG37D|@ozdd}>?G-Up8X^uni(x)q=A7s6|s++Ic=-t<M!xeJeV}e*#4#S0R~Nt%0A`^0?|s`e8vst`GFl5S0tx&>m^+Gv$zx`y+g~_hyZhA@F-Il_4LIt^g9IJJBh+uxC+>LS^-U?re*w`f0|DP(xU$sgs~9K0f55SJY`)DwpJ%HQ1bS)@*TUF3(*T0d&kLr!;OG@haqKUZ3v67Wp1+-%h@l&Lz+@{@CwtZKT9RfcCfBv+JSWy>v=FMp*SN5Xj<t@(LXHq0ZVpLP$2S<@hJK<P2AU2Yo#us1_9P1zzBVY>L#fy0k5YuI5M1)oOn^)gG}U}ziupaWmD4En$i}nfYj|$$P{>*dSPSWtChpyke*vLuv0&PSZ(O);p*hi`_f5nKlqv_;;IbV+dXEn6|IkgqFOwmHy2GuD-&1;o+}g$VBnUqIcDXeRXv3z!XzqW!Ub~3g+la8w7-T*$*%z&m{xkJtqsoK8m3FLl}<gHN+P<gqlI{SD?}rfskx?@6p-<dfV3rRC$IB4Bg3tRicuh<wscJ8J)5@QJ(V?;@N8AQE*WZ6$k`pK`10;~o)3)lwj~h+t7G;+)s!mZ(YLFR&;Y{|v^ZTHUMXBNtx$$tPA46VY8}|YUQ7k&NctehcX6$qS3_&GnpsM=e;7irxd=j-EEv@A0FVE?Q+c@CgAiHWaanXxv+ODO73UqTg<NkL{EbB7$l*6vr$YeVSc<Y~Dm}EqSovsmSe~dahwBy9H3+2)AEJXmy^M}vi!GJfR)CKwXE6vCo_2v@c+q5yv^mrlgrPWt(dOn_?6&s_EyJd)^!qq#;W<6M(q2L%ykBNdTKGWBP8n4tvOI`yj&ft2JXRsu&?7rYz^oYW#;H!<)uPp%fb2m@^D%0n?~={;hz2N6S>(sJxowWXZ}dvD=mT7KV-Pn0s<7b~)zonXT<`;hta+(?C&Qp6JyjQwG@s{KM-CTmcur(|V!ZZs(63bFgM$l3q#^&C`pk|fLGgTQ4I1VD*w1wj$&}?AhX5e}uRm)sZWK%UlOu^r3y|yIpF_ao<msm;>JL1;oo)xR4fRX`^*On`mY_@2U)Xg;!5tR-R?wG|8xJs81{ZWJERGbi?A!#vTS{ML(ZSmtraoSDNq*ZJYW;hFO%pG}P_srGof4>{mWF_6&}QT3ZoT!9-t0PA$w(WRS*$VoCG>=G3B%+>WBP;$3*ehLbv);4DMJBxy-S<WavY_!c>Cp&$S42<g=79$r97OTKi?Du2?+Vb79v}@lbcxu0g{$L_ptdFQwoJr{V)(5Upqx$>+wL({{N0e3qQFY*hhhQLhm#Hwu#;hZP@5}`(AtRIRigNm4f^!(g6qDMNGPFW7d47g<fRzhU`~UD}#^)9<}XL9{m!{3vjYYWs*{%or@NAOC{IRvT~P9^k0}*8=`ASdYeg3#+M0ttDe8B*MpZnDV6g{wdq+>Py)4IGWPWV=W(pA@S>DYRxlgK@&F{wDraSC2wPAf4+Mk+b%NqyNW+XbAP5zplz#liqeKjGeZf6KZzw}!_^7=?yN^dxsEhh4B&%H*emI~7!J+B$?cOa9Pj`jzlyMdDREz~elMcX9zETKc(R!r{Pw=4>`D}GtV%;o;jD$$o)q+4FV_x+G2t1@H&{FX_b1OBN1Es~5Dx_|blmzEWu}68lhZMYk$t@)@4wxaJ{fV{WLx>!#R9-+O7`w>UdW<*how!3Izd?Y@4-YcgZ9qIc-E=FHuDFDGHiCk_<y6~KLCJ!ota_0ur&T9lQ<R)+b%|XYCgHeEE%o76wL{FgO4Tetf#4J_dv`PJyqmPhDR7Msc{!GIxaLFBr<Pc;Qp*<Y+Di<I7w0L4vPdt0wuWEteoy1xvDv0`_pQNStEq72HPawH@g1x^5GT(0>(YoOGz~8`Wc+}}!CcfpG_v%|vnwukW3f;{QP$s0W%iSEM_4#U#OB>G2^1I<3NjNSRhkvfEGvY<oIZFD%9|zfzp0I`%`*ZUCxpCX)9)?joQ_gu8q1GEFMgOquu~Yj8jy+x<)tj`HV+{fIk;RquzuWr%Xx)p_-7>vk4eelPPe?<=DAC!k6mk0fN<(s5%<O7wZm3sedmzXY^FGewUcOcf|XxZ_bo&{r8I1j7q3xM83d2cM#>+~%}$n$4yW5Jkw3ISYLY5u<btwjp{98sGFI|;RN)X8DkRgzX<NpJ%)3dDo9`_^%>N847;46sp%#L=o(EYC`bPG<y-4_G(uP};Su8r*iL?rG0f?8giuv~qmPlj|_5QiT4m+T=g)w{?^iuxE;1lxL${;;N;5W&5Sw<^Lrh>)@Tknnlb_D{-IyjI<Aw#~7=ocR=89l`wR!0a_oMaAHCULQ!#u=>JYq%wG;E-_G5r#z{D_~_N7d@5xP*#04*b7}$R8dbsHv0O640<0b%Nsi+((<726|aFar;o_|Njy5gWG2_ot>U)^gpIr!j2uzxbSKr1TQULCtGV7d18{P-7`>^W8JO+5dA-DW46gG>c{NX%TQ`0byu0OScf^b0zJ$q%hI-w%WV+g#mf=BI?5ks7h#p~Fx!<CD3r-Z>A!4N=6au#w;YZdD+L@XpFajk=14Fo=H%Tm8^giU!zZwsA=0n;}Baj4z0><PDSP~+c{rNbloh=hgq+|jT1fm!cqBpVNEcn$_zR?7_0@|w(Ax+?rMr|<6A%+=dm;*TYa2vA^M^XP%`sP}ZvgBb^pBoz8TjRUuK>wrh{iW3alnMucGVB};VJTaMlBJcsGxB>UB9af1G=mvtLJYqe0_Oq#0a^CMPNWx#Ln4hj({UTOW-4x30P3lrU}*&EP=c+j<Ld6*ov-c&kw<iQ<Xiyjde@2hP+HC5K@pOEIip6f6seRExS#>cQW;xyLZC>@@=Gx#m1?zCJ#tkM{7Wsi*PFR|!)xz!6rB(3-F?|X!1w!Kb;Y^b)2Yvg{oUPQnSc8ohG}58|7oo~J+FGMD-=SxLU~qfBLsR&DF7xwi&)J<p+>5#Vt^1#DVs=KVC&58vZ?;DR}YP<2;R1Aql{3c@&E<;|6TR2d;hqBrCiEn<PX4jfrYw)i<=#BsHr(`Nsw4nn!;A^e0$r@&Bhdav;Mmmx5e<^b|m{V+`m2-uxG?eEw%K!7Z@Bhe3t;cZtSfLg{K&F(j8TC>1)g_H|Yu(TNq|&lZinfqcIsUa4O``RjcDe0v;P2c5D;EWAg&A|Gvo}1q~q~LcFB7HKU(|GCatTWh^RVMG1t>lua_k>W?==Mz?^4E)<9UCz~>=K_W7{!Lczh1{ekf)PWMN51rjeF+tV9V1bGccZ0J)gSo+RW2|hzRS_^)VZsG1KBz#$(W%hDgBq^JH5w9dK!aw9TP$f<V(9=;eYIHmul6U71-nnGSs*-}I<!(CiDZEx(1zkLN_iuwR?3MDLXznglM|NJX=S3aps1iqWnwy&thRp3)-4kbBp~bSNw<iv+GkoRZd->DiP;?L#nb~`>tFh~{ta2WbIvLmluai<^az}}Si@pjos+g5a$IbvZJh?@$-Km;NZY9i+BRn>r*Y+dl%HGeQD?W!bZcXc5A|`YvA4Z+#_vWr+NRWLa~59w9It`hdac#IeMsl0I!>p@PZ@zA&NQrs(oDx`a2oZY#;c$C|KJa6q!`AFm5QlH)!7gDIWCjXTCXO<v0*X&4tqy&Lp!B!aPIx>ur+FRP}XU-ld$yk``XV9`?B(CSze0D7x-Q&`}@@9-*1%2h3Z*?U0S*M$fI4k+4w71x8-cFnSJKzo=a=3G-ET^=R=&CP8i692oz>AQYFkP9Uf&=q-aVM?dvw(1c{boyxnyT(ug{-fJhX{PC(E~it>pP7K&i*GOx9mub3-#*B~8PgtP~~2iosRJ(t@lV@KOhEPNBzJjd01hl%>+16N{TtnBi(HRcRa@^X?hS!<nBP`2zJpJdnui?a%qC*A3(fvwsZ<(4f|tdmyv$p!m!y~jB<2rYffq#FlC;=M=%H%KXZZw8BN<_j>a#L0J-2Z0&!>BtVwaee9b`>lN*I^a6Y`(W1MN)GJnCtuVR>Ou++-USNYlaA4+9SVgmrVZ_T5Z0F1HnYx2t&*Yq<V*8pBk%z+5RBBMj_wkJP8XH%^sYaRTpz9O%!J9rJ4UYZ>P@%UYc;@dE(!`tye<u81B(rz9Azk!uhw_ya%(BZO4csNg8A0&0<t2PL~2#<r<j*jTF+|EpRE)Fim;S1rHp|n3a_p|#+WZL!;%cWoMB?UkboSg)N;ux`6QH*^Y+`|1n3tL^oKp?%`jT5n0Edpl|uUk1shJ-&3Uj*aLbsBJ65r>l4VlQ+??CDZ^2b+plR*XET8b3BFlt#L5%D|0te4qDu29?vdfz<le#5udF541CXvu$#e+{60@7@y{m)@p72iSdc4)@fjc=NkB$0Zv;Rp%2N~@F!5U5ehh{3LBx4l`NsLtJa#G2MxZpMJ7!E1rF11P&65C;;Y&NA<zTB-RyFc*_{tEhcBT)k;qd_Ul7Ki1tnj`^IW9e&%hiZo!7La92sJ2D9CSQj13b>IjHh7KkrCxp(YQ{T&%s!r-kbyAXgI{)zB>wd44OB{G`k%Eg3MqI$>fuXQB0>nTt81+9p^(m7Ya->X|#S0TK6}C<UW5Wg&t}A0NU;kZFa&?5UV?aF^ugiXUBP7_^q-|+Tg01T=5X#L$F<l3I&oUIR#Df{uVg<v(Qh6bvB;DIuC-+Z(UQ6e^o{oL{9qmM(hoU=e1X1g(FS@kezVPCYC}4Gq<ILW-UuR#xGQy7ps@sU4&(1lOT1&mN?r!aOUEdbheTS!CTRBUe-sf77#>_$1CC5?6wS%B;ao!*t0ob}4e6NKq%W93k9qr3%ZKhQgP4CHeJ9U5RDTAkz$#&XI7gL-lP&UuYv2!&<!OYCPo~iZHmvxeyNMN;)Y!#B2plr#qigLR$b26i$QIyiF)k*|gqWPJk=pRx3EFkJB>a0@@vwqMNH9ev|HoehM#Epg`k`hFMv^+p154h86aQ1zEs2UrZ7YX5UK*pmtJTxE%fT$g=H=Oz?Qc_Z?d=%VcXuODelSPfWj|8sFB0M}gI5v4BuUGTN!=WAiW-@U+Z`o8rD^bD&!&+AXmdqYA>E-i_ysKVvGOOh2CGxhtnPpB+<3JV@sV;f$u(@t#_-W6_Gx~V`^jgL{HBHkvmH`MitZ9@4#w60}mMk|YcZ3lHYG~sM^PXFvKC$XWH2riET}!nP*#W6c^RHtX<?pqVYok&^*kPhXX{}O*qPm3h(`kA>dEkxMtXGVWt&P;u$33~`;=OeP;_<P;I(q$fwa&NpxlDr;U?b>B)CEu8HK{PHgD1!~y<NO6y^l@Mhq{sPa9w>&-xCUbqi~e-+<zGg(UA~`VIaT$)ZMZAsh&_rtGxE5=l?&B1)jpV)YzIO2ebg>0SVU0jwG~j9Ud2=DTrkxK+YgS00Te*41fSNg;~g=SHhE-yi5+C_3=0yiq@_qt$P<w^m4N4%Q-Co&CINgr~ss3%c6&Mfs@jxz8;onk4AEe^d%$z;d;uPMm>puFhQs4O~|<`SsT`*xu6htg0gAD?_OZ8{KV0tbr~e1e1`k}<?-A!(54prnuNS_43R>yZ`Zb(l-xpbVIk8!rsD!XGQ8G;FfHgpX17MlgMF{^#dSy<S(lYDrFmS3%!+2IO|pP9Yv%8tlaTP1?Kp!%PGWWZgVUkZ{#&!%H#gEzS)4>UqK`fCA?%WbGiO;MSr9O|++(QMos33zIC~DS4Q}fne>9|G68YP*eOMorX(li5kMcM1v4eqtF~|uEYV8m_gtj$I<romQN(KN^;?YzvLhIM@GiaK;$BF7abn6v-U0^+toik%GImtyOqbE)&IYP@`nQ=i+UR-dld|R^HQZ8O@r&MW4Q8SqbGgpPrG5%cgM2F2p4mF4=OJda2dj?=KNZKPDpe6c989?CS@Sj3j9z-&EAOB{O@#8|>+c#ChK+8_sb`&!^zBkl$#OwJ&dOt;7j21sgZ4MM#T#dGMn}Tl9HgSjgQYmtO=jMkO#oAyhTB2y6iL~-OMTKM-gqej-Bug%okti!l*&wW0d(5=NN#Q68^|ncw#rT`P_<fPJ$wtH#K<k#TO|+8MfOG~}co2N}BC*{rqk01o78D4~Co-s~aYAP!8TW-b@2+IaicK*RAfpJ<rV3NN5^6;T{2(HB6qPmP#TGH^HWKFZUL_B1mUyeP!6<E&oR?>(r4C@_t2Ipv4`m*WreuN2k)zW(1Of|29vd0qc=Ul;Q?7=<HgGOE#R!ho*Eg+i<(rf%!t`n^(BsX;r!+dNZb?4b!n8e#-UMrsbBRB)8=O!%6Wyk5KLB=@U#M)IO)+?wV57@8JZosV=}g8?{<Y|x2Ns3n_z?6VoG|5{QT^qL%cLpSs4a)+@K2$Sh^8)%Ocr7Q1?Wfu=&vgKeQiLF>~h=--vGG+VT$#O3s)iTDR}R#E@Y?;z6cr|jdUo6e3zgtuHwUTLX67do+id>BH+l|3ab)p0MTVLP^&weatS36`U|N-esrXTTB^Y4n=HMX1Cr-p`iXKJ=@J<+bho;n>28zlVcOwz$O57j)(QUjbuTJ&Pl*>PuX@0`Ifyxjz^J7e<B$@pNQ+(;-JzpqWnhMnfri#CN)QlZ@5-Z5E=YRGT2?t{fDSUv!|sAgC4_JfE{T?)7nF6%q<6>rq^ymQzx+B^WaeF%sk_urGQeJvlc(Gcqi^kNDzfS9V+c5lMzkh4cul!Fo90LO(~G0?BrNZy!8Kq;?2z6^Q~F8$4!PA8kvl~Lvm^H6uy}2XCWj+B)-wV^#vqW-|Ki~jj_l0`1`e+MyukWNpZ{wsUC(v|G4S;fZQ1|mLMoCvCFd}n{FkExd@r@@0i_2L`r0R0=kN$+i)Ft?@{9vjE9PTC*kb2e;$;M$wJ5*IybGqXnFF}aM76V6(j=Es^#kFzL8NvQm|-_5jK`Q-VpFs#3{#6LLdppeI$Z|_lOv>ZYF`sHj(omEh@pkuNvj3Wj13`S*p2huuecIiAOzp*rN5xzV*2kYX{35MjQ5Tm%{=t{K;j3db=t-^hRF;vOXMk|B^s6oMR&yA>u#FB(S(2UgRp5RXJU)hSt;&RqzpzRY9Gt?;~!BFzw~2-W!EL$g9lL$(>y;<Me!^X3Ydf66ot({?>rpo<6cGya<qHqEDKCzx4AmxefXW_KuaSX|A9%TP?a!YqpgFWb!6cH&hI4PY%B&uH5MO4)A}w;=3yrt+p=REh&&vX&%v>xnU2Avk=X9R1j?XrKE(0cKC#P?E;z%h2rEJM+ftZZ)Q)ZNb$Az561S7I>XDp03wBPFGBvY!9x?&4eeOJpP_T8*cn-&lCBudwP4EIJ)4+t+hS2p0K<qCs)vCBND{e82=F$ggwy8eER)2#V)I*t|=GHDOx@kN5l7mmNnmRmU8BNnwkj?}<4ln#X0_JV}F2?|){e*DQf#U6!PGz&M=0|*^O`iolg*_$-#{S|B7qbY=<!s=uUj&j1Qf1r17l|YJ{o<w?L?d_~!NY)F4^^y5*TG4Pnk$Mpfg}%ecdaALbB`;6sICe_bo@Fo;)#Bhg2%o=fJd1fyd~xNEoF4Jg{2{Q*<<B;ULZO#%>LN`Y1K#={g{ES`TO1k52G*Ijid2_ifaIo5VdAN6*)3r?1Wln=}BUCjA7=PqW&H4;I>^cs3;ADkY_M4>Mr3HxNAow{|37}tLnP#dm_F>w;)-@LC5E8;nJMo|2=_G<%eKbAy&oW@D}M|F;4VunX&slVeb_(;o+M0X9njE*zJ52fv>JH-w173Z?JO<xOD+Q<T^u^EL|R10&b4xgl@Ks`Q5CNO00$`br+xQv~r%do}*LThec9YUoa=sW#nUFu?lS6G2`+`tVS_+bGpVln2e?3%J}v1H-eE$y1CYEdCiY=PX&@A8ogxJ-vs^6f|w91(yq{SQs6=#M_yZ^`NC2EhRI_T8Y&{Hh&}gN${8>zlWLo;|J&0WzQ4f($ioHe0-%vdFF9=6J<}(9)c2K1eAF+@Jf`B=AEf3#G_Nxj(?It3_6+d42HgR?i>P{uyu=Io`P+sCsB0}cSnN}b?r%tTJ`EgiO6mQVDuoEg*JK9`?3GXVl8kGO9<`FZ3JPE(hgd@6M-bBvvnh)dZEh5t)P!?f1et0}z{Wg+Y*l7`aC0u2*;LM4rQByBfmnF*U@2#vhH^s%hQ8Zx$MZ4n*=vYq`xND7JRF|N0-?6<2^D#S4-psLQ~^BaT*VmD5!99UV&9~RN@+;})bTQ6mlJ)7LK{~qHYYy*CxUF_`Ea*c77msenVWb|o)GcTQI`o!g-?>uPFvcd+!?AF4xt7pdca5l;?P;Y(+pv8I%vMAbTBY?ErLmYW-K6bGyU^;hC#WhCsX`5;CcN1T}Bp=)W&C|8tP#i00Y#(ClDrTU`Ow3`pQlPxwv1RLQ8evLml~A0LZro>u$*KATF-4`I=?pT2w7b4R6&UGl#lgXX10!wPg^RD(Hi52}LE{F_X7uT~#)?i;I?=AlA3q;(gbtdn~=IzULbo(r9m9AyDGSf+`tYdh?0Y6tzUFVCYC-`7{(3biJA~6#pgeiS4M_VgziY+T2C|g`BX~aE11ZsRqsNN@N0s00t|k^jZp5G$2QTIVDAk6=S@_Y3`iYfd$Xfsr=xvBktl0!B&Mfu0HKrcCD-6VvE$Of{+?OR<5F{WEYP~mcEOnS0p(V)M=_c-};-0Z+;1i9P(Zeby^pkWcN{gd-_s;*%M5&0=??S!kSQ1T6-r<soa{hemMkNOU0AgL%bks=C>*<U$voy^Y9s<MQq?!*7_5r#5S9$Nk`FQ@dDyW#ra`C)a1gc>m~4f)S4Cd*eGgSChKbb^_e=K0J7E0#}7BhHh?k(8S($=WJOnp&0N6z03b-fMM~&wX}0ohyx&!LTe3hEXy;PVEB$_jqj9g=<-;XTb*zSr-fww1TyxXSb_a>VJn~(Rsvgf6Mqe;N$kWf6iWTmE#G=atk=^rv0c1X*i&-_;ZGR-fT6U;)e1PdKG8!eT1m%c7F0Nj$2i$Z)WCm6MZZp?V5|R5#3Pv}KjyrSHG=-)4Ai+nnAX|+r7BIzBK~LS(wu0wT7RGpqT*$3OWjWyKp5eH#1E&k8X-TT+9cKvA>O3p>q!Ku{Sz#P6mJUG?UdBxV`W$(6OKSRUGo5PM8I<#t8n%(GTry7I7&C=tc%C@{x-IN>vJNk87VYX1CMZ_vm|*&cc8kN%>O!;eOANPMwv~<A*Rs{m-MBz4KqDuhlkph?Ylw{n+P+%zwGj*{#_T%^1fXiy47-hc*cChFf(SN!JuF;qh(FqeK&hkkLtUT%!LE5rU7~7-c){I>#*~%3?rxatLC;Af;?O^6W!>3T*4_J)Ls})Q1;uH9Ufqx#Usy?ajSAM)5Y!ab<s?WYoCAI`OE~z+mr~&;8wIer_#Q=&q7j=PR2n7S&zz2^@9Q1JH8{zv6Rvrje-I!}re`Km`qBA!@58GXVE)msP>xFf^1ZR;c+&DB(AS@45_PM%2~|=vr>#HH)NO2HU?>=kP(C32E{5Nl0^~=@jDC&+U(ILq?1wa$mqLH0Mf+Kb*RO11ZZkx-{!8L9p@#q-N%XoXTNdh~58d^79RC0d=Un`(GLaFs>iC?P7~G7s1$<)TVp@Qt<@fb3&2RAXi=ORe1@}8kg2%WxAaiJSU1747*mMUiiByl35<z3!gYmHBWYTj4vX+f1L@jZRsy>2-yX3Ng|MH}p$&>Mxh*>6}iWfeY%^Y0lKgi6iLU<gig%}b&8+%f&LOrGHRg4Eo^t+<gVIfSt04<t%7UNjaZYeykQ((DEFgIqx6VlN0z>Gav@iaQll$z*eQ(ezri|+YOEZKDP<@Sicxhm!%D@JdV<$Ax#LbtAPvxok}Mj5tLIdFkC;!HsOrMFz1Q=Ay6@2hgH4>yKLc7lY{5$l_kV>0wVlu0jQFjdFwSZEWEh~b1W=MaY<#;K3u#+aAr>T62^OfQ7K<it!I0bj_SXC(|`h1)@Bejm7GZFl_sL-xp(r;Hg;e$Qt`2D6q)6`4BdoCG42`#nJ<<=Stv#L~r7E|QuUc3v-U-lfjE-Zn5++d<g~MWQ;VSL@{L1%}*6V%kx_U7Ni(3u9fmsDuwmi9W)#{ax=Ll3O>3pX^{mr`L#p672ipX#41U0z*P}aHa_YA;d?B!+i=i^k}NKB_RC&(?!+Meherr+k{cX{?`_w*`kQPD3h3GlghTe7O5t13Y;7BHuA`sc)+1By^rWn_Co5ByKZ~v;EG2}I`)3e@j`##oYne%fL*A36%3(i{o;kTpZr3*H-Mq*2sskB@bWfY!J!s9n&eD`(WSGaGi~|z!7l@|zm85SF2Z0b<7m|z>$%vCqsXlN$7Pq2g6&CYiD&bQizn9PH!`0y<{D4o((QMIeZYD34Vo!OKS7eU$o_oVcxwKPC2@00J@UE@)BlxiglIot)*Ln^bF79%Z4o)|vYk$yt6-?o;fJvadZ+5-Bs9T9Q*moDRUsl~sH=~j>gb0XP06rnzUE-pT?Ddi)N>$2Y~=O!G%cNQc2wOt+AB&*V}#-<(m)B4kdV{7#?>_F4($U0h>ooDtSq4-CmDj?zB@U5lb4;tG<Mwol?S-LtlJ|3OqH7k9>zS5_ht8Tt%pT&*)@F8+|M>sM}iX_1cWFkP8m!A4LC+AAC7$e>*1k|22eHHhENh<wGu}3A}T6bq+(*(bxl1E&nyzhN?U@XL{9Fu@6ifLs;s2|A4qB^qRf90_KmOs^p5q$cf*s$`qARwRt87`!MN)R#0?d|Y;QtfvcDH>mt_s|_Bx2t0IML!WOevq1CB@JE*#zO=H8V%K#c=u_n8px`(7M&&S|I1Q2L4!=L@75V(Syt&p$NNJ%l%hf{533v`&*a$+^2pOulXzKa1qS#>|l(6K~B*KT=b`&&BeOdx$OJ2r!pEL{=(l4PcKq^NqG^#dKKaOazz=X&JGSh`Cji64j|*n}iAsv67iD0r18Wo2si(Xb@NEA1R+K;*Nj75;gypWj|Zt2;We$%u-e7sTl%oMGyiH)Wv{YOlB7e>|GJoy3N~DxgX$zA(amK(Jqgon{OYU-P9Zz7{Fuu?)IBQ;NuX@<IyG*n`)WjaR=uZhl>;gsS%n6(j@F_PxpI{ZB(NVwMoszG?@OwYZnWy?M3c}Jy?7Dzz0aIk-qHT1szy_`6q{PUqwG9RC>lw3n_~{mtpWR+G^Ki$hZeS_rs+Vti(EvIBwH7%rL-^FJm1k(sv9J&2?<E7o%U~{i($$#K-L3iL@9`=NRs)v?zt=tq10=oU-s#DHSsSj-v<Y+m!B9It$z3`I(!M7}*E(dHLT3DSusT`(1h_NhjL;9VTilX98?|b}-8c_qG>B%27BMKG<jiOcVcPy1p^bH3y*ZQlEa|xtWPPfDv#Wcug1Unqzs!!IUqri3ZB@HyRO>%f#f@>pCdNPjp}94#;)A+{^~}3VO7&+Reol0RgR!0@EXGF&o8%pCgaxL{h?JOAJLzvrBU@8rIPt4<UJb?dZbLT*t2%0<Y!^(A|#_`;_jWsB$qf(j4R0=7N=o8skw-C#|{B5nV$`NH<6lkfF5#k()Nys0M+2zjZOmRE}&>Q7J>{G!AuK#jhvk*aDC^r+kCOoD<ROTB%wB4fkgskpMrl?5Ms-wxkl&jmKZqh>UcvnE*6|^Gc<D*$9YnW=_9EI^^{fI+@*AG$`igtnA4B4U)O8OU`XBz4h%HMz>NLc5Q?Zk&;hN2R=>dEDbl6^H4e7tIB=9-Vz2r2L9g^$%nt$QL+nUey|a^(|8O!XExP3{5B8KIKU4m^z=rdyTNtoZ?U6l(LE#t6>ugLu?r6)_h@gspW3;>aycfq9V1$hu}RVjDh*A_TRF%`cL>rCIUXpS-2M+}^_8?9r9eWYkg7MXKS(a89tv`QZn|rI?bhF#FbB=gp6fiY3<AQ>)t_RTkx~&D{|G(pDVPbp)02Lhhvl_(xeRzELIaLfS#~Lw=EY$L0@V>0D7y<$6LK2`5e+!pyP!+8#KARRlqg%u5w{Y=)aw33^{1RfxP%E%QCLdMFSM2giOf|qwjD&#f4@TSwYDg)X6?LMz9=2#f_B<?{gvob-gCtU>S)MtS^GKTpfmDIhw7VAG&mx)7K;HA_`{KU3*u;JbifQ{7BPTgRE~0Kno7}FjV<p%<Fulkn#R4<QEL!<PH;VTBD2)_a^oaKY#tGKT%4bs;h6G-@gPM!nqKrAW#Z;2w=~rN+?4U>LgCia#Nlt^jYj@_wTVu&{DhqR3B)Nm+gTM`>fnaEN$1l*e-e|=Dl&?a^;>A7#^bXwbj!_DwuX`epD0%HuW^cw<M=igGVuWaoNnu1|9&C@HGH`iaO6ZLTtf?vM)g%-av}C#S0JI&$9pST&4~EQ;}p0za9>WdUl6$Ead11pmB%QwQz#%OO5ei@vsz~shq;<rbm45ys}rp_&}(Y-lpwu?KQFKd+q9dD^h|gxV4Ya(H+>OzVB8q)8m5aJ5uNoW8L-xGY(X3O(Le75B28%;RX|ShxKDy}Iyi`^5<Ww~2|xzr(0BMpqi%hu=WKiANw|ORbZPQ9r5fkAM7U6FQVZDu=9dbA7_bQ2DdlAK4WYMI)cICRVCJAQD%Vev&LUpoND+cR`s%Bwirb|X`W(<*Z>Nr3FcBTms+x?)%J>Ra?YBTW47auIrRNSr$jOawfz<JdNb6~1myr=phCoM?-bLs^A^G$=Of@$iKGrGLpmZ)C=Zs$w8Bl8*8GLz=g8|x*e0RvS^MaV5Z)vTfe6LX0N=h8&UQPt&#@wc2zis6$+WXbhtiI=Hul=eAludbZ!p@TjJ494%NO^9qWK(I?uHtrip(J2nkzVuk{`k6El%!l}IZlZruWF`Z7M^(xV}BjkexqALtA5yBDY0)e^ooHGv9RjuHUpdn+p1NDQ<IA8ogx$tvn7ELrowmHY36TKnMJr4?cE!?i03knusTCFk#qDB9|3*!pWE)^ZNIqAVqHtpe&AqaMKD!VMyo4^AtO<?S4K36ZCJUG$3Ym`!IRW9G5!6-9SL56qY;R;2YFf9N6tVgut<Y`(k=v1Jpyy8STAX^%z*GkVSo-7C(>z3)EFQ~O(qE&JI-5!1j57nv@VXXaRP9M1ra0f!q;#eFgay@>f(0FwZX%$z||@&n@lh}^3s?*frc>WaDsE-4p>xj_kHXyAsp`Sq<~QQ9jSqSrq>+$rxIEbD<Awt?_2$t3G^)-xe*OoM9o!lZg@}Ea-I|Me?b-Tb)XFG<oOW^VW;c={$8!L29R888)f`PHnX!-WcUD|9aboMdS=$#um0Lo)USU_KckKChCVmmW+~cA8B-*<@m*ICL+hL(hbMB$$-KJTM@%B=;rY6G6v=T^IHVF|Ge6=hCAvnZQ8g(_0N~Ib>=&)!W;gHew?^3l`W~r(PalsuaOEnc*q8NyaJu5p4k+@VOe24io26T4*{kO0&onhUDe7I~3kKsIx8z8fOj*-ury=l)1yk7aDpKEE*!a`###?ww1rZ5#Txpkv-o7G-2VV&2BJ@P|zd{j~0)I+~RZ8*))fAPF71LO-0i)}4705Mqt5gMfV}jMpi2{(_=hQmY@a#^nXPbt1Nwj1tK>&ufjfU4SIY-Xh|9HgkPTFzsykEnXmAOEbd8U*NmJ4m55;CvCOZdi7<d8<FvI}ztY#JC2n?`8l0PWij=?xb?etjPeP!tLyqZ{C&%c{FKH##>Sny-&|n!s$P0}M{E>sTP}#4}Bq2y!V2elBz=xCF>z1XYvmjJlt<stZE|&QBgXv&1o?qXpm{(LR5r+xcLN@zlGcWnl`$_C$}l05wvS+u0Dd*P>gh9bSbGOgCNwuX1&7;-H1_P<s`>km%5_#W9^DrKak|_9JW0CBe*^4GN0CFq$$Od;vB%KjC?zGPs*auplkvo}`RD;674&cdK~bm}gLs9Fvj@o~4cNo1PGS7xW<a%IvPG7dZsG&LOnxNTCfHt`<Q4bxrQ49?08DI(z41raNc?FhuY~z3kEz5mbAjp^nNb(mcM>!;0oziW`B%eOIOaf(3?muh;@h!*vh^EkSmuN#PlM5Mg}5Hb159t9Qx5-ypa(0LQezr8W;)n=(P75TGGs7|j79vBKo*WZbOm+|=O)&l5v{2Aw=bLQ8#v?=Ks8w4?gP2r+0}%GRqg1~a>$+NKtM{YNfw3nkoI=Z}(W269T%NS`0lE1ia(+<nz-ux9v1ai$e6I#Z87H4#ocPni;xu7coFKLw<gd<Kw_OA{XxXH|MUSdrI@p=qYiI&kfy$&3Dg?}E|mwZx!|2&~Z_xP;xf*+CyPH6b;R00ajwXcSuOVtNfZReQA}9%yAgI{<+C_{{I{7@1`X(ym!E-({yoW+iX%3nz=1z>ho7f%)$CT`GTLfBJ;M7Xaopu*&m`S&!6VhhfWFZ^XJ4i(EM$i(svIq>Q+iAGT?l14ssbkar_Vm6#vlwyxUTEeaA(R<;Dj(oUSy@Y45R!V2HrfZ039bd!L2p*7~j4JE*yTPd!g^(2)I?)KV7@gJ&;YeEgC`pw&gB0L}7NUKikd{D~-d<O|sL2xOBV=xdWMcYhGfhg9V7*L~~^aS)&I%S^pYms$T-)i)3KcjY@ZN(^iEAawT&KVBPI0Vu&6i|niLuJAL_U1$_)vO$z-4_VVFUFIw{Tep%q5qr9YRe2bt?ty_|NDGo=@nFwIELgofb1K0-j5M1>?0M-YOY$xk~6Du{p`{UXnCkGKWMZcG+Hl|v5F_n;E|9>?1{sf6Flvk|DE5Kckw57X5p9|)sGhrVL81aKd15j2x_n7vJ>IM!(Qy_#q>Q1hG{dKa?R^{Dl-R`$i;a2E!xrlWjRPiv>dcc#+iYwhcYr$7jPV~i23!*L|`-3vYbi}CMZ6vljLu-s~v07^Qjht7AAD06c$z>GiwxYBNw#!!_Q%`60!<DvwlcIs{W(+B--=`ArAeU7H~mYhhG6lKJH_e?>R>yxF_JBGW?&zYcEJ`af8q)8DU|`os<MJk76V>Qb#U<NR3xMQAKm@<BDcEEmt|n;s|o<n{fjo;={!Kg4q1*|LD*w=&re}#a0~0WlsB^&hgX}h^(^%rfM&Ck~fN~Rl{{(f?71Gj2*vm{d&4cJ>x!QUTr1JTzvE|@<lK8vt0r($(<dev!-3%ShEid_B=9xnMj_+yL-8ItPr5i4{07MTl#=J)(i-%m~3`E_m?nP@SWIToA~n!+Tfzv;O3-Twpiy~F>&H}uc)sUAR{DOfsT+I5OfvrVMZ?qyQUp_M4KMNgPfV!O*=|w=B9T>XRb#6(A=<bE9&FtJBN{4pMcd7HeJKvZ5-g1SBO!QN@IN)TVW3}1MPs!KS^HaR<vd;Ku`7=5*MOkX5iOK&@tW{flYQ^-6kkFBB*G9X$^PW=~(00sM_HCR!@D1uRHDMaLmrD>K4F+;68Oe+9;ug++r5WEX}(>@ks2gZ)>S!fcCuFFM%P^IU`h#LQS^DaDO3bNsQ;vPw4-m;8U%4W$$witMr&{wreK7l7WCXB;pt=h_bT-Ksf}sn2PsQ5rza$TmJ{e7#AKTuq)_?{}@s9R^@KaMKb{UhBgJAZlzD%RjaI=g^+TPw~d9$@7Qlrra;I*3n7RiqU<ymWBL04sDCyDeUOP9piIP0{qgrA1W+ljyUt9|oz586$2f;|MH~^uCL|}gJg&jctc4zdcUDzz$OuX*=n4+`ZapLWEO_}q?95m)jf%L~1OE5XeCr}ow`EW{z)Kf7shrIw+Q<fD3w-$>G!LNgzg_%2XG#IWZ0;ft5&3ZE?4R<NCjoh<Aj6?7%!`tLZF>x#yjcop`Nh`;?7IFNoX0I;HHFkMD$gSQOLi=INU|nlJM4wim8Rj=m-HvHgHa-(8_C7H1ynZr?U2i5V3$-5%Ut4Nv8O9m{UB?9G#_3#(bYKnnw*%U`~-Oj&RI7>JzvbKVaq6jm$C7(>IHM_(d@0oS*LAaSW{!6{y%SYRll?_Q&d*TW^jNTccrN)saFLgfN3)Pq`wUhw;I@<k9Ut>ok(&s%CJH8mq`6<xy<FyE7|Nr%sNESpFQilND|KQ8=LGJdH@4LA@4f>@r4sb!&Ml^n@FcCxMW0lCw}`Ar&jbHROO1sa?QRs>EUwLFDSZ<38tA?!g!sXg~v}O=rvfm(Btu$?Of)`7qi1}?*|z9J9?GL23nhg@Y?;d9&xAXSrGipirK-(Xw5BJdqS$W21jhTFW;#rzLP1Q5aYPf615)NGp=Y1CO(flvn5tFTzpnISmceuSBX^`Ju?ed$?@<&y&gjh;t(vqbeTq(-;Xt&Qk~letH+5|XH9{1KI@h9I_yjzxfMS#f*Xx#BN%NzGh$geW0GWjE-1ulnPV<`z!NjWexwlNZyF0j!I0p=<6~<o{(@38jR#v@LSM2Zp_;XqpQXJHpWF?ZMnRKt9y(3mfp=6{(LYJWWPjlzq>2oqz7Q8|IhrJQ+$a8dWQOh0WS%s#3bC|#2IyQDNQ5K)8bXj?Rq3i$z*mFZhydRH1oAQ9fjkB1K?@mZf&^PQ1%vlVQHz;cr5Fs_nDY_;6MohBJ)TJwY(S~}S7lBMY2WTY3Aca(g(@lR2+VTT8azJ=alPvvO~@Z59}4xex(4lQ`V+T}4Ah*m92<EkP<ZuK_RfmIrF|w}Eaa}V0aSEPTtOv68#s`OIqG#SqcylyJ&RVif>BEfGvnGBj_!Z5IpH;IoMVxzySh+zD|1Kb4ZLnKaD?o{A9w}ju};u%dkoK(4Aq@goFgZ@hU3#hdwuEeg)qsGE-ML<LYjHZqhyy<7!Hs~1|MS8){=RVTgg8%>FlDh#jE(<eHsjtfIfo3FGg7qE?|0%l@AjabE}z?p-F271nGytvlC^aLdbP6(B!uVBio`R_&B%)&GTiwJ<y~k`EA0Y^#hDRofpfM6me}TBBbOH6)Tz?oL|yyGxEkH7R`V7B_5}V;>o)lUf*D#H;!7f3v@??wwc|$SlnpxCh@bvYRv8`I9b6N8UM8kkK*3Jq#>;NnbBCsi(i3@;s~0&3C5zYRL`VP%_c5W5;c;e%h1EnEhOJR*cG#VO+wV@nGUcVukG`kmD-FD6f@4>LsZ830n!Z4_n~g1c|Rm-xurfN*oCB)sUI7e?QMZ>`}|wYUyz)x)FNi%9-Nfv@kt@PzHXzf&}X@2q@$P&G{DoFHC$m@-P<eo)X|uGU+XN=T}L)ra#D6X_rc7PubK}ARIaI9=P*ay5qx6@dMl(Ggx5_Z-J*rH1!zTjpFAY0`;=|L9$Pqt5mj`bjHcxnwS)<{pq)M?bfE^z|0uBNe^X)O!ehSUIihQE==7u9XV4KJhApYn0sY(?B`ZBW;%~<5<hOB9+I=#pcqA6(>F;(rg+NSH<FxMVlB=8swIGR^YV2-#yfz?L;Uw7hP*o{L{n<b_GNjPO)m9<jf%ll(gE}NG28SrJ%-q~GA{!0|gygcXFLp<p3~Gerv_7Ss`tnlQg^?X;sn7@cFSOfmVx~<Y`#GD}`C=y8QD?Snb+<RUULvn%29EHfACTSCpg^YU&dOW*m)Q(%rkvg4dh6mI@cRXpt4$V*u%W=(x@~!@$Cdd5>Vr&}-^qOxbv)=!YNlN|4T#dEL6D_#VCpvFVE;H#MY>uqX|i%TS#C^qq)Np|0O!hy>)0gxiYh@l-lQS|t&Rj;Lj8m+R4n_d=$D5%rpNY27lJa#v8<P__=(XV%xduC%3|c?0pZWW=G=t>oF--)T&d7>8H<2uB@JCt4G}Z^qoGm)sxn?wpN+wk=y!Vs+9peaMWR%_JL+F7iWHn`v_fV96cIC=&$nPT2^mBRMwW#OwYF8K_bx)c>Vrj#i^q-DGSPUH95>I70*7XlNxW3pf8@PxA%M0W1Hln*pf<qDA?_WWC03T9556hlBNZ0P+eR!b$qOx9T6`%#s9@rK6^bePgSoYqUKfXZhqZUUMeF?YDC`W2)~Y|ABwpum=>pq{B@dkpG{eNH+u79csZ16XsfOqKEpV02(MX#hUEGq{BnvACnMg_?8z-Ka5KwvQeCPY1biAi}mK$h%BoKL*z6mcyC4|YQ`16VS>Gwt0leF=`w@pv|;9@II<2BUMo$W2G#uw`|0BO2?C8X_=r$C7JRf9HNgLpta1SD+MM7YSVxC0O5h*TGRU1vfqP-hRajjWvL@Qx*(YTdgj0xP0WS#7NOD@>$P<dkqGvQ^xV%3`@HZt$0Z7_^B4-DdJxKn)o0!2{^}D+<_zjGhuLFwHP=mOSazxbaw|jAc^#h_WQCtktiZmh^fyM~W~nATA0)k|4D7G#x^pvukelQtnNh8k6&Fch0Am%@`ST5KyuzyBa@IK1#kWA%`cO>hBQP(6f)5&~M<j(ZC_H5?qvzIknRm0GpJv37#*@z80Lv{^#AcE!RwjNpIUmH}jx`KAtKzEW$7th}XV>&G{EJHcY|#qvE2Y{IVA%Z3u2Ni-C%9Kq<y`XMfjHtY4|(VnBI04Q&<wp{#%;#g98;UCyqB-q3C^`Pg)&;3ylzJee$o8E;}m#moT{T2zr3mH~6g-Xhv_n8Y`4#9st4Ph#LGb-R{fiqxWV7|UX0h0dPBh@=&zpbE%=7u%P{B^6JpmNv5(j|fMHr+Y<mPXdZq8NQV}dvFw;{f>ICAc+<bmY4w4qldL$rcOTvCW3|ODT|lLB<LmsG4MR>t}&0AbXtva6>pROp#J8nUv`xsp=?ti$gTFLdjJf5oE7SX|Fv1wC=<wMzoqN{Wb)j<q?BX-eKvwFE0F}4Bbf#jM3FS$_1@b*$kz=391Wq*?<R-<K1R}VJC={^eg2eDL^9|g7oDC~+UJWF?C5W`+;t&MUkDiLi}YV3T!+JA(KeA_a>lV$r1H_c-!J5Q){LX^y*$)NAAWs&r`41xQz5)oMTqJRD+YlG9$U>=oil6@J_w8?%4>7<HE^(f&L}|1+LLZ3Z&klVk&wSmeGAX-9lS?ppt_;tYA6{qKi3Qier%x3Z!8skWTuPKnZ}dP97Wy3;^w(rFX+4vXn?CQ)L~o&1Y#2J_~veS8Nq_f6cPcQ)m79XmYHu@rFbR(;O&)0dZ4>jB;t0)e;u><+$#_&Wg;VXs(4%S^8%0ej(3=_M8Ew7QyCb4muB%4YzQ}Deu0eu3G|kYin-rCk&0n(&BNfdaE?qg++j)sexMmZw?_@0&!W3M6i)Xw#BHZHUzv}y{A@p69MFR-E)~=ob2EbBzCM>|4&Hd&MF%7)q5AGjkq^Rkbr(LSgo<Qv3KG>p)|Y87a&i|?fi)3nr0;S&yIqx6#a|9r=Qf&x(02@MO@0{SHl#5jzB-C5Kx2Oq1<IlcWT*^u*7Ox5c&Y3qBA|;?we&*h+9kseTn^wz^~`Ey*3d<ERh%HG8`ncH{KI4V_rgFM{#ZV+md6)^Cgdm}EWYI*IB{KPI(A!e4#m%}?-hJ2<X?{qMY>+H<=39ru98(TAqNY%0)2uZh*t}P1wcAN0|)+@x{U<_g+goez%@#fcrs!&(X3r!BV@}{c%2mmAO6g`of!bV>vdeogf60u@iRi`zoA{{_}rRqWdb{8D3X2HNof@a5|_9<!{w8ke6=N2A@wsK)9o`!tkJMT(pGi~-bx~0k)~p2Bb5UXbN!gD;!kxzgQ!)Z8QWAz;$wAYZiUD7^etYnIT8UTbw?{*n{h_Uex74yo*xMA6ZLu7=sz_OI{F%fMEJ$}41|pU<A$Utc+VK-P;c=cByYCk!gztJC_aJFw$B5T6(U<I@&mK@t4*}W|NImv#6NsL>!9s9vOwZ-g5-OxWx*P#4)<ubC<1ptdvU*e=d0YEqE|fM;~X~sW&=vOzIE}_Keas&da>)_>nTL5i48ka8Hb&Qz`>W1IfISt5!d$X&&)+dsMC5BW7idCA(H&3(5-HDj?w6yM<bm(eFHpyyC>4_ntC^Q7463`FLQ{Hpx|Dx9U)e-4hUWAmdv&h<6!4vq}d1;ZJ-3W{}Dx=>x`Dev$llO3Pf1is>kxZw&xqdslFb&R&77xuNec{2lmH`^#0+ITeUx+!22S1KJtzEc$9O3c2-cNtpjtRJqiUtT&s_5TfUQ}9rN#2#>UfnhiC@slX9B$Q9Zy-lhp6&jGD{^PqKl-Te%Vgm~#VdB{tQ&sq~mEY4%9jUzy@Dbha@#T|sk1J}#y|Jcb&_;h~T9yPHJxYNmofI$Ob<{hKz&GUKsF3va%OUGjrxc@YWvkA!|`d`7!Z7A1AYDx%@z)jyW|WM?|Z8#$eWz-h?C&5>y_IO7#LBz8!cJNQt02!Pzt#yY=MMgxW=F%ql`1BFae(Lz@YIKxm@e?wW6mv|X9v;nXm_KY6VGI?xx(7H6n9}IJ?&cB?IUIHjqfyV^rc=LSa3~dL1a05QDw>ttQKq}btwUDAc#lfn)iS-+zWuf#Iku$Stj_gkFl*aIp1~Frn)@=7ixfCD~W`CZ=+uOhLe*usc0_WN`Q{DW2i1|ynm%vfiOTaQ;?rQtpke8Sf*e6d`Bq81M{Z2zax1QWC-knU^&uYVpRQGgUMyzVy6)hVxY`^D>M+j~@4m{0fGSI;=y;n4FF(YGz6~e1=b*b#gVITW*)!kqSlrSnGq=~%4BMn?Mfe_r}gyrk$ojI9>ppomu%=Tnl<?0)C%bS5_XhRZoM6N(Ef^fLPv5~zjMW##>wx^>__Z(Z=7n-L0EpU#qXDS8E9wCiZ>{4;adSL1qS_RaAwKB@6{9ek4{a(o8w|Hs(ieJ^&D6m-LtiH;8D>B4pg~>BVyNgE^xjL|>vm(OK7Hk@VUSHoSYXv)S>7ET}2~=Rfjra5-u}%D&3Nk?)nYuj^uuNAsl1+)Xj6VP(X`@H`8guqGz?z}qF}yC8>-I_fDRE#@>0~WHNav0JHsCcRet`ojvH)lfXadLT`#01<u-T|Ol+!=|o;W-J6}sOqy3T>9d}9C;IjhwPUBy*g1mUc@!s6`08Gs;D0hlGlV^zJhWSLb)M5=044b68{xV-<q0G0bFK!;<bH(;0)FnZEef;VH0TD7g++t^e-Uhe-e6$3VshScICB;tiG>)JLWL~{n!sq+5cWOH)X>D<U+FWi5tH?9a$ttH=g8xszaB!vgbo-YXm5pNk7R$WdjTRpo8SP3Z?>|<%x>YN=);=DRka(e+6-@(4TOfQ4a(LRdAjbhmCRpEjZy`F(2(ZJJ8U<fjN*!+f8)`tgl_yo(HyE}Y~^Y*@Jyq@)eUKw>(9VEA*j)_ZF)!+2?t|TtSmT(e7KaNwM!qW!bAqQXq+nC(xO!uV3eu=s&Y_D~c9IP|i5@_!NQ%1QHd3SK_@y}5}6BZTF`-faz)g*DSw`sUcFJn0+wZUcVuiJK+Ve_e~V<8xkNzn6n80<%FuS^sGmOG`ckZW@JIisO-*Q>x>CRzjGE?w9>tdE(#h6-{zIp!d63P3Lt;;;|g5H%g#UTBO5p<M^8{(#m@9J(F1;fPWhl2_iPVm&2<&PuY3#Yb7*Z;SY?NeV9%0g*!jG=?vBCW9I=hRl<8XkOj6oq{%)OSQ(m8TjL{7dS~O8yVcAd!c^k(Yt1C7v0;z0U*pWBG{huFkq5T(59uO)Eo*aYAW@eZ)$&F0``=O5tS@0j}{jtg0n;7Y7ANuX#dIvfkbdXVy#0#F3p{{yl^5@2iQxGRREDe`E!PImo40RW(KM+I)puThZs2N;k3CwPw@x{R{=SI=3&-eSj0JzBE^fc>fxa>SGKO=%}sn{UqyJu?~>G8v7F&<b=$P|i!t%+;L88hfwI>tacDbTeMLxchmxnbX#YF{N$^eXODRD}a)eZfzZKkHgRGP<=hiQKiYd(`z5OfXZ*Ta~--XMlp4*6$oTFTOb^AQp0?XQ4pv-t6FCK{!`zwlt3_8s&lh;(WP^MjdT1C@|b!~s5lSobmIz~KVF{Mrn0x7Ghep7lCadOt8&@;1_C1``CMzR1(fWxbnk4^yXAotUvd_JWetdC?WD8U{hTTUlWGmK)=mq?VRFR}|;n=3x{H_`7nkH|=y&<0{i4hFyikLXR3zWin^+@TYNm*s%5_%<3?lD(-n^^s&@A)H7itb~-|v}q_=hN5)D>%NajP+MF-J=*PU1Gk)>h4r4CRQ@G%+8~^dIq=t>{dF_aYu2;1n!B@<p?kN@gj%&oAGW4~PajCfyUgO2Gv#BieW&QJWO<fXIqtxLNoBE^SGocNSfa|&Ju@ywDe%;QbL6;t(VoFc7i%2|nL^XbOo&Bs*rs|M%;@h|oq)$<;>;W4?+mU&(&-)5uFC9Ps#|3YkhtlIJa@VlvMV>peu1FzND1>846tN&ATToUdqbz{%s6Fm-m*XbrkbLeKAVw=0y2yd>~?8zm|}~3K0!%^D);(F4gNmL|2gvrzPKOj<(Ds4FPz$j!q2N3dh|C4Y&sDFx+-k*O8m6)^9}a;waW=H?vS?olDDN;HMjEK4SF_!2JeklpIF;th&QV1@9|qIm%5~gGjWei`L0f>v58u={OX%1h-ZJ(k39dGnyjvD6z8m+6u7FcnkjD73qa;`mZ+4}y{{3bOvf*9`TQ&J#kw~u4nH9|i~Tk0etL^R&mW&!u;cy&OrSofXs-7D=c<u%%peAGWnxybmrxb=f|r0@rK@7TmT-CJWN>v*&)<^C$vjY}l-J5%kN40c9J0mFeuat)vI0aLG(djGCm~vX=f{@pBrKkpQcgBy=sBZkJAal6Ar_2e)9(_k$-9X?$+RwlAxaTWLF?1*v^UE77k&0od7Vy5-@PvwZ_GeMDaoytlv7|4K$MP#Xfm!Bt}N#nvm<58U)i!d&ZT#X4J=VOv9g6b9<$~g(hnUswejUIz+*9Ba2{WB?~K&u8>K?<<Pm-Q1R#pfO_L6-5A{(cA6;8z&9lHx(30Ami1DQdncY+~<>){uV<xo!Lq!TJO_&{^r7b+0KH*DDOs$@`kgEU*uTjMc50YSslvpMbAP(7uQ>YvbZ{!DQJmOQwM)+@V*}P~XB<s17HQGp*Ck-itzz2$0Bh0G%5Q>~G@Q7V1#0V6KU>zT!h7D#d(X*JED9B@WF?%wzLrA{(HqZsX9VGfao}z}umYMpJ?$(KH9&@C0m@M$nAWfq7Y@k?jKKxYiB`ho{U8ZJ0$}3gv$rMlyWnbw?T<=7WBoxnWJ@aWyhWD4jZ8uiV*u|oFCfo))O|pV7H~om;pCbiHf3n*19tv~UB%lgk85-ExgZ##5Okva0^r0W3q^JZUiTyPtCfb8Xbw{P`vr<uct7@@<DbDjI2w}xSEG7ysQiMV=qtG=bz|t+iS0ZCXLbdP}FHd>6z&LB0mNnK;cs|W&W6j_fB{)k~r0!84_9M?|^ibvGW&1GHlvx7ZOA;-Mp~Pd-Ktt><eKpcYZr@g8dcEi@e_$+y&A6<Mvtb~DB@@6Z=B>r=K`6SKXV?KQhRMfg9@aI0EY<@+P-gL@H@eyl;&nWdIQ;d~-Kl;FAIBS8szDQ;%ElhZz?{HU1gnb~>{|DBR9$XW*~B%#O0`dMuxoIPi<`lDyXYu)(5!J-_$ysfNX)gl5d8!OHT7JJs(w4NWi(d?D@=>dVFK22M03bj;}!Wou8Ivn_YL2#9r{*c5w?inI8Bbs({(pw@_wFUeL0vd?)U~=Z$WY0)o~cl7!|jAw)J5ERV3Cgmyqh$xN6#`fqI<`F*s)*0(1B?E%*vXqKoaQD_X`73tx!yiq96I(%@{UCHJc&lcP?_yS5kLT<QQXA^^_?pHl_rv4}~vb+=|`ZX}^;@=_VpYcgGeK6d9_LRuk+1a^tRK7s%^$v4Zls#%=KQ%P&ZMp;L)szWo%U`pD|rJ}BBZQR-E{Qw01QRc_-&OaGgt<^uDY?{#Nz=^699J=KdU&|-9Y&Jj`hRMmIaN}hyS4J~xvZB@tpYF%6pPbI<m_v(omBhV1Skz?n6Cdd$L`xh2n`%2;g;1Ka(RMH)ot37dqk9W5O|936wx<R>9C|f))WMx1<yB_N&tGr&4N~aAq;y4ct7ilAHXU!RuWW=q2AP9a53|Yllt+H>wVC&Z`so?a$S$XPYnKnY6p(oX2;EPD8|vK5ZT`iqmTN(r4Uk%QGT%oNBEAp}Ep5D;#Q9DQAzAmm#Yb*gOW@KkVfTGLvaS~nthIGx-h@5gyt@|<h(R+7ZEnT^dN4s>S7XeOx7ea_d>SRG-#KXcx-QR`TfNTQeMzww>e)q|sQi+hsa-<ptP7F)nrC~{jr?B|x#K<HwUtt|kU@yThM~xSCf)DZsX>f<gxNqnIUs?S_7d(eBSRC}d+7FEexD{Rbub@!h9e#(HWU3qV`VG9>GDeWX4yltM+mH2qQAB5qkDG|xZHYto9Ka(@12bOF4?U%{kFyO<$fg?*w%Ft8Q)%#eVX5(X~BL*qK1XzmfVvJd25qxX{^@Viq~h2zWaefbbDjfD4VON5D|6R_|(X=-Rqk<#JV}_@vobp-pqR}_HGHxQHpK$W$7CRQ$J}5c~7gMt%!Bq=XEJ@_ynCGHq2IBPRWEpCaDgUo;L&w@aa1!&@pB*w3yv-zfu+B(jdyQiN0aDj(@^Cyd*`aqapJPHNtv<m2!0alo~YHb)ar0?8+-m2FJ7C6WuzJttfyI;rhHl_LhE1E;zLAk(1RJ(sUU;+HU%YA-i^E0XNS(GV-j3+WJjPU1tKYIo|}k;t;=4Pr`-Zk^1ll=mS-!Drj91lLLL|ex&+gR|~=#y;eu>Mia;O)i>%2Q-b-EM6LwEt?bUEhFKkM!I2Jy-_~KiPK0~Y;<K$e@jmJM&F(iKyq)qCjOD<iNH&W(@TUKTM~11nbms8#DT+bz`_2Q3d5Y+o34joYr6*~pj2^C!OXECo83-E@%J_3pqfmu*PT!WcamN-!)!AqPO(IJWlrhOF4Z0s|?)k822m9?;kG!)9e=$Mz2Y%(UQsCH8sc2YNiFGDCtHz@2>2RG>Jx-gh$xVku$j~yzyQaa3uN&DAJDk54nI@Y6f|ehTouB_xYx(ZOsOKjIv!|zm?E8Bh(wG<v(foCTs8}p5k$b#R(NzaW-@%pXJ9zJ<ek<-XjG#`XBcnIY+6|iwm3))RE3ZTh1duIg)0IH~d!jcQ0_F~Jls2v_=Klmn2m&5HmJf+Zu@>nxP_wSL6I{;>DXcj(`}bh01if8V#!O4BT2a&=VWTcFTc)gLhFb7Ty7^!l!prDEV?T(cPCg7w4EE&@6N%Efoz}xn@=WWS2x-;H;h4aMO8r%!tQL5+;k!0n3UmWY6aTP*SU=%9Sg3>3Cm;}*tk9RxVNP{$iQq6pA`Fcx=y$Fa*)B_m*#~(YxR5o^jz$I}<w+{H4A!@R$V7LNz*>Vosjl>8NT}@4NE_2`bf+si`M|buCf}$z<+qPJNYCZ}fBo8r&_K{}#({Cb6v*d_OofT<-vQ3svP*1cX#|477I~oZn_znzzKQnFQY4E$Rn~LX_`CitLnO__B)Ep1oPDo~5P-Z1g=Q4_fUPgYgXTl44KFN4-m#~@DV!_ng;T_jUgVUiP;8AangkleX|6>7Fi5O(aj0tB^m%m>C~wKX5{b=*QOWVCjp0w~5fL7^lS8vwF@rXF7_fy7%$%e`mrXpa^g;!vI@fHfA*~#H4=AS%Z+i-i$0b`AVSgNQM&_}&*M)$z#WL;h{8Y#n`|e1-!ysU{CP|R901QaE41g6Umj<q#Tp|r%pHWOfER$Y#0A9gvJL0nR!ls#o_ee`wg~}SH#A?G5tGtj*hp1`yBL(7x%uqiMdWO7&a5lmHcM+t|IJi>_X1uzl>i_sbQ`1+n$^OU$P-v{Pm~mpG2>7v!fJyUPF@btZV0>1&E>p&y21>wf4Vge;2Uo|mbVJ0=-ls}qSO^NO1*uS4wHhNwH4KaD+E|}?D+Lboq)`hQ(tDPUo#st1#KKWrjQX}Z#VNUaGz|&O#zObVG3qUAn3En&fq!(i+M{_rR8%HiVe5P=6sEmS4TjqsEJD$D=^hwncB2^n@T|x49r6QMd@e44`u2YZCM6$I`Nby*Qc@AtJ9g<^l;!5Isf71WwIp*M9izA;HC=_}6(8tN5B+Vg;l+d4V6-;aFm2WlZ>h+i#f*4u?ogOKsXVZQLm5#1AqySHvzKj}yt&mIdvD>#<u~T+wWbMX87Doi`u=Ux@9acNA+$+L%>ivv&(*q+qw>jM@)z^yVCKBpSp8yVD5%{_!Nju9yuI%LgVRg!@(3q>Y(AfE{N=^B{KuUtg|!xRu+wN}tdwZKqHu<yxBh)o-Q@(vk5c-D4`L;qYOQ`8e28n*9imY?0`+Ooz+hH0B%7umN1j8lSg)0%j}ARam&0hz8*Ue3KY%E~)5LkIN{{M40OK`BKc74bR+241<!ONSq|rJxF&x(VlUrx4IaGN?s(a+SJ$lrmU<u6k-ZtO$GP5P|0d;B1$YF{M=|svgO1C6yAq>`*;^iV@2V`ly*zrRGT|5bux5Y@J@qP1voUE8{&>%?jNZ9AgpGhylT05Vs<+!5}1PyeQ4*hdqM4=tONh;20s0rZcc-9WZU3a@husHKQ*iMw32!c+cT;&$4f+UX~FHXU1w*Q~Se;W6U(FAO+6QYsYE_2P`=fa91n5>}2-m&}^C#?FIE&ucMO$Bea^R}N<uUBq-I$@%Ugq<@%5$<0H{GMB>duWY>rj0qXQl2VKb9uabr&}K_>S&=}({FLNop~IbCEBTbA~~LV1jyba`U!9&dBrouUPX+%5O~W;D8<X4RRis8Gf_FD4Z{SrTSjxY@W1k;*9sAcGWbl25n{);LTZu~JwjD&;YV7ws`BP^-^g<XVxIf|S3bN2_j;bA<73t5@>)a-!n=ZTF$?dik^xrC|0XyhH&{Tkd5C$={qoUu0odcR3aEsZ&N^m}CQc=*IG`y|poTeC@CiV#5a&gHk9kAS7KW0D|G|-bay-rPmI!uTd~?NMg}Lf8GUYUwA6)z8p?qlqx%-9T@8!r$&B_i4X>3Zo8v>oGa!|4U!O}=T5RKfC{O&{;PQ1?fb2@>yZH62`5MGa}&}vd^f%_SzXc0#mQd8{(##ie*Ymg|*Xb)R2&xR?~6S1-oH$+Ec)i%b58baieYNNj{5oLPQvjw9qo*!6KKN9aeMHvar8l~Nn$RgM@wb=L%$Bh)a_zg<Hu?gb(4i${EU=z_&l)Aof&cH+T^;I3)!G<C5uu!{WISCLjT9x9V5QB$0sb}7Ug5F$R(bz35w$bZudw(i@<e&+?-NP)@8~8H449lg65gTH2A@;7dA-t3tze9#hBnPC@lnL2x$d>pgOj=eWyS^Y&y5gB(K4cCwjhopG>O#!!uLb6&|D0@{PFD?u&9hE}z0&3;6nUzjNsTaiNwapY-xNlO^s<GPND9?C{73dQ;VXHF$u|uo;Ja&1SenW|>ue6aE?=5>VKS@OoYSY+T#dmD*rCJb)UQyIA4xuf%|!%?Pc3_lCB%3fVMTQ@@2@#K1r~zT74}DNsfLN%=*g~_#HH@7x%D#cgu)+q!h{&AdB{_5%~gJOP_Vs!%wEhpP%t*va0V3Fi?fiy0WszV$W#($zrxWd1}8AoZxTmYQ%o(CCdPY_o9aE427+~QX$&Ij(`Nt+ykqiyX~4VTP`SJGS)6BK!#l*zdSNo#t=Xx+MQ2hD9o(B<f6ye}bVAmRG$GE}`}10u%bJG?y3d8JFomc*3O_gN*p{u8^F8@9EawJ*-Zro%Uj*5}tO)1ILdUNLW*{*)+q7NW@>ewv+jTZ+U^Ld;8)R`eL!dpK@}CBh{nVkV<zv#cFgAVzGWs6e6S@6)7zk7IAWo*>xr->CmKZ{&cnhIoE>=v&sk#wqlC?-%tWx8n_W@%pC}Hqq@n~=KWDL-Ok_ph%e}Zj<;v$PgQ+whP10f&LZT6h&l}C_v60@#MR%cOc>x6-e-t(rFc`Qofm+6`TpIEswEDb0oCFRwl)-y|kg|i{aUa{t_Fph~9lsMhdoZeh}*$Z?JGm|745|`iJ#Sye1NPNi(2yDOYMME@h=oe!a?-9l1k&YGzz)G(h(>37%$#@#k3=9TqAlUxXLRAQR8Qw6GR9z&dUe7=L_5ijVav0@6)=>oC-=XPLd{xPMgN?N*I%nWPpXnzwoPC92p_p;UTTwU)a5syH-R{<b(ENtvOpVPz);`_sE+d{WNh}QXFLz!lnz6uR0a4XuaWP6!RI7u(B;pub#dk=M{z(yvxOv@Da&ByC&?*(?p)C|O`3hIDk>pf653XULqcuW@={*RSY@m`12X5c6n>h5-z@gDDpa&-zSVZiF1te8#P2`3|UtwwFU%LTC&aoddPZDG;*iKWHScmLAx<(r2w4(vF_@OtFL}`sfLa#TbEDD_#0*(Xp45nc`H(6Pl(8Axk#mGhnrClN6#1)0kpX$4iLc9sahgKhws2Ynl=D!h<5s`t|JYoLcOBF<&^A+J23hOC5cbkACK|&R_&_s#QD&st)yGT(2FbK&L0U#>1dT6BIpqGhqh%aoKAG9RnO4E89JP0IZ!b93QzzAK<@HoodgN?-v-=t^WGI7{SUz3m@OG|>Q26#Aee|Ix_-NB=*`0>&y!lhWwC_!5QY$fQFp$m*E0GP4EOnmJZ6)@1Yz>|Ug>VH!}e7gxtMtLxD;2ugYkz{_sAjcAoc;aHwnW>OG8TEjJ+_2>vGA^l8;#nYnR%>)&m?jgvb5Od@|CQ~&!Bku|5K1BVCA7P4%2ecvd+Nj6M%No44euHWJy$8UdcsuqRlj(FAX9R#gmu8K)flb>fRqa!+H6|{0-5r;#T=5BtuPtHO?lPI%w4N5ir=Cr5ek&dFPvFh@r=FjEZ0_fS6uZzWoMpZ6Hz~lg)M)yp45Z^hmI8jF2neMxm?Pw4qyUFb0svk=$X7^cPaQbuUGS)OLxBJ7I?@XPr|w4jiyW7>0>*4-5#bGc2YKBem64HiK`V^RVvW(4S6zY0t6U^KD;$0EY(<42dCB-Eo_w$OuDS#ni?B|$rG!TR-naUj6}5pb2WV)Rt8H7Vl|c75-VV@B6eV7s;03@WyG@W=a9?j%?m|c*vzWIkL`Ee)RtD5riMyKg+I`-GCAcC#Q}O_KSZ!Vi0bJ%P>W&nroAx*SnqKGxobh&cKoU9&Ys2_V%K3W7{Jhw&5q;U)i`B?@5r4Nl`%_WhelQ^35VG-iLl^f$7UW=4H$3Q1acs~wHz#&f#{+&Ymz6WM{}kY7)0@VfbH&oTB_=Y;-xV{se#<*0I*8kXxR;NxyiQW6Ai!gGXLoH@&b&9iZ)8EOEvr*&H-A$i$r+x_F88Bh1~(sf+dI6ak2b)KZGQ{n@~VF`@gnvo`QU>FxAJwk6xJTY&=iUp^{<jr7A6Sv*k`fAL{6wN0BSi$8Z|0Cg>{9pm4wiAe|q8%^EwcW_bfP<GZfqT&EP4!Bv?1iduBS#)bB&>SL!r9n}DF(WKkN>XBQWmb3Q`P#X~+v)Dv$@O$e1u}?h9mOeF0quG+O6Bqs*26tBtgpv*;!mv(Abp)2`#>I+FpPcjT-)wrS5v0YWL{x@0zTeP3T}TDt;N2dqIMGh_Oz^)eqpGu9cHZ|?-WjC711imd8jpeL6~XBSCM9XUr#@-2`rssmeN75E$}m)AqVM0;e2wQ@I=^VHKBEy%EF+k@Z!)H~rv;So2e~c47q<Q4X40ZxY#WyY#EUHfc57FL=OzI8K-vAO%B>N@vNc=;S51Jj%#E0EvIS<2M+&A+iwS4y(gVz^OuW^cgLA3QZ@?noq(k10n({@|XU$4L(yC5ihwUT63OVsKMMq5bnMu_e(nR{`W`I{~W;QPwOsw)2@Shk4q08_=hea__FAIt@rPhQIq@5b>^qz#T0%B<%fjJ152A_2?KBMmvE!Q;Eh2<FgD>Y_*Nb{ApRJ~>?bzM>vR@!PN;4T*B&F!b|&A3~unfdz8^MrcLh&!gAPyM;JdhizW)qtd{Q%!%xf>33R_sZZc{H2+_(r)^~HFtTgMtdNYr)r62V#`2=2dNV}-fG!$<XGQ?*)}97zw&aS6{K|beC6)O^kRpIZZga(c%#fKQUd`rOmlIq1@;~St=Yx&9;Cgt_)m+x+y4B0dSHAZ`a)FEI^2>W+3g)71EQF%?Tt0-z}eA1y*7oJ^yDlE)|}(%hKtz{fr}t^d33y{=E)+E{ncWC^2&_;(d?_2Pc^_GMGG&Ioup&=yqb0nRnz;G`S7h3qQrbgyAjWAH(gfpAgDU{VX5+d4NTru)>!q6;8=Bm0Uy^&9B>i(ys%YGCInL+BSwj|RJ>uKDd8`&1el~!MOq3Wk}0P+J|L|O;_NcU2(;mY@`S^(wh5d!pvCops<a9axcx{3%~;tBPz6U63aDfi$h9J1_j;J7Siy^gFp-rZEWqWsL(zq&98+a@9w3#v;#27wyn)8}<f57v1)6{RAp@5Ub4+w5Qi>{d(pwrFVW6uoDK=O~A>NA9wG%as6*_XrkQy4krZEp|S%n~cEiBFAa^6Q~Ph4dtJ5@uUP#|KpD(6*MH)SW2vX@=Ojp1qzZmt|CqmieQ7Oh07-0O&Xah8#px3509|4K7sH)|EqbV{?QQS(DV#OUgLH~94z`+5)<T8t`)IQB5oB&5sWoI{S=X>~%Ogvq4YI{V>lG|_)(<}eOay4cIi9~njpvtnrvFLiHH?v-|3`z%Mz%(wwXCI{-(IxJox-dPMERnL0k9k((zSyGvE+7ecF<ND*mP6Xn&=U$ax8v=;p9d|a7D<dOXKAW%fK4M5NjL2@i!(nNhx~jZPH7?jWj_Lo(fL?@?M2$9#_=Rbq=I?1oY=MtOR+Ss|lz?6;s3`%6Yn8sEw#vXOR)aq~a7!HBx~`!@=U6F-p*RVSp3|dDA|E+vq`Y=hcsC1%-swcHNzimkjZgc790`X(A8t3*C{R_>3z1ON@|%)@tg75+g$}Mg$0Q{EdX55VbVy1%c~P0(m0e!&6k<k-0;%BQS5Qp&l?(7aQoyVJi!0|oZDdiRupMKBhnjHhc0{nppl{>HGnqGX(+o227R9D=JaoJ=h;4tYV;dJ0VE$1Q7ru`J)|#l`kNShBTi>(G#lMyDZ$~%0qCbdwsWtqAU(?$CeSVzT($X(xS<tL@R24oP#h%J`!*U)8W_}vs_y9MUL0AVP&qAPJlRffcGSsJt@6v1>FT1rz*2EF}t68AMz96S3W65q7PRW)3+HF~<1Lq=9`DucUU=pmtT<xWv(GBV|?F{9d91=q2TJEP+>V$PVUeU^g<CaQ9AUD4ZlPry9Tk5Rb%2UuCA(p)TaW?T>SBb3Z;{tHXfc4)B-2PP1Oi;wIg~+GL)ykDa4~y?7&QR-5elB)JNRj|Y7aDh>CtBnR*t9q7V;|Nk;{21nO%W-h+t2z5{=Dc_Y7<OQxZN0~<*Mb~bYW67W|(sC!%%O?DFhd9UU*S*AjQZo8;r668mW{VG%%0T0f3=_M7o6m(Ao&C0X<YR9$dK&gFX3Z0sjoz+&<kjGRc%uN|9g6+~nR)7^tg)1Hl2m0k;9oE*m@c{ifRA&yTZmq}m@vj%f%Jy{MnHx<ekm(?&0`OE^@B0FIu#%l?pXNRR<oKnxc)*evg)rsYafy%iClaa|G;*s}7O83h<)4AP+eSWCQ5-*j(6MLN_06ZxR8XXUIel|LB`ttdxTG8wFBC=87auT2K3WKbzG8f&A07#g`eFrNzrs!~vPGq0&!8O_Y{GIuf<Fcy@Fw5ZY~f0Ww5%-s0U;0A&=nM^BQioV~la1!xbG6yNZ_AlZ~KjWYECUoCEYdx-x@_)=b5-V9@hANZ$pZs&BqKMf-wb4Kgr$HpUv$1UUC`8{N2E%#x&0nBYiZ2@&)FKoUP-cUc%_;-~P{xDy09%6yYZj0N)GQRHf39!DBk3vbG7JmHfef4q0WPz4Wl6x@0z399V~&?EL{XLH?xc~vchd-YD1j2pLV@^Tf$FC=QP?4$w25m+O}LJ8PwrG_0^3|C8qDHRfiz1CX6mc{EnCGgfh!yD(y)htM3;oa$)s4NXr>gK>e-(yhgtb!OaJ{t;MwpSa+xi+s%4g*u04M**}d(yR+sPTCesa^`*8A;%pL2Gl(pNXbDrEW&+Mf;^Wq7I+AQ_4<#)CW88__m9}Pc{1P2e0SF>!CTAr!u=4hrR^OUN9U}#oFX)r(@+@N_X8ps2N2C9HyMS~cgtzHw-CZ43T-HLUYOC8-?O7Yxu3vJ5^kDpBiTots^xHY63{N^<Cxm58Y%06ym%O7&P3Wvsl`D+D6-Q4ryU6yR7?*ss~-y8t-{L_4TIU>3&8))-Llv+wzHoAOK_@mUL$5-@UhRVor&B)-_wvxMw`i3eI{b(Pp{JV^mmt6t|-5Nfftft?*=5|fMz`aztoR4ypJe#yrSGb7Mx+ZY2Dg|a`7|JZez+gMdzHG7CP283XDA6<$5R_1MK#PmT@xu#!odPAc2a#+NDiT;HG_>8bFyuWH_U{VV&t&01{!D$Wt*()3lce?iw0cTQ>ZW&RnRwbpGC=^;!P~qWwO~q^z<S|=O0^3uCX2!E`692@f@=IaJ!iJzzZ)CzS2V^{ZtNQo<;sfXax00vf5eTM+Sqkt%qemz<J;BJtLO?xacy*`K}{1G*fo9oaWl2BP?%68&gNE|OeUP_b!0rq>(ah+lYyzZ-~+G{3zw(q)AR)a8U%ev5%uXfO(6oPPdN#s<Vju*1_L`9c0e5hEbGBzSq@5`%i26@X*4vH(uoBV&&%lqy66ybXo8W85a-RvtJwi!Q^+Qh4}(;A9fS~}Ok(dkwY{s&r<dBy+?w?4{hKPCGnd<)GA`@tKU;?g7^j0S{h!63AV9k7i^r8QYo}Qz`t%Gt89}$}*KoP8!IIdV<9Hg*cWkmj*`L;MCtu~vVMc9-e;Z3jx&E)1u%lQ$kNK0-mp3sPC@ApOygX(vrDJ~8$+ad?+L@t0-K<Zeyq=v-aw~h5jB0${*fW1<f9#?}1n=dvu&P-ooZhpKZ|!pN6P!I&nGuYKhiXiQI+mD>OiG*DV`?_1FR3zFgRrLNGq9bG>Y{Pb;3QABlRamu1^DJ3d;5-Sddt_Cy1=CjKzFpW9UXIi(>1p2U2jBTUb8S`FrL|=-i@JQ1GkwqWk#{V=`xOiga>3TkOxW)Wxzj*^lL#0^llRUw8TBuxlC6xjJ*`q_r}U9?K$BeUtFg};#~A;dQFEgC}U-hYNl1DLnj7G=!T013KtB<vjM%$ZG0NDPUg?E=K~oisE`j#)R9gm{4BS56EROlJ?T@|&SWgL!@J72>F-PKS%vs>ZKr7B64X>P;*4faO^sLKagU>SXK%$XeT+F;Z<dmmIkpw*+jLpkYmPR8&b_S7y=tU9Nvdmo7lJ(bn0GX};z#e^vH8FDn!lCTMRLn^8AZ=y<%E>!73&&lfK6Wp9LuBZ72ndfNjyH8aqH*WT&s@RLlhK*GdS<{b~m3iY}!q6{5omMy4g-0+lHwUPzFy_UQD)jfpXV@6p0LJIYI<>c;iioB0XulxjmrBt($zK_FU+!980CBiOzp^T57s_MK@+Q`POv1o0DYhmj(n(3?vfJN1um)3W=~0lmT8S#l<>^0AmmV0)q_7B8Vm_fr}{GR4M8DNltl6%KKE|Q^cN|+@|zMnhf}4f0~jtGo^4y>grDPCz5XDbSIUR*ExE|5N^{eOOu;8$#J~**qe8Npp0^9m}Vwfomo1jk}~~}WCXia`PqbiJc=B{MP_SVGmJ+DiqB>%Sz;b@bs%VBAc2#>6Idir4qa=<#c{l-hN^XBNJv~ZNHQ{XV8?}BAPXo&C6f`XM70flwm|{&PyiSZk&Yw+kxZt@NyxkpT@@&ESjGQ`u_3-y#j9BP6O4QGuy_)k=Rka67O8}!hG*H61z|86oRy&sS8Wpr!rv(f@2i3;^i;yb8Wtb{vZaU<Z9D^dJ#V+YWP+r*2Z1_=416{Q2`XMT;;;(Pc_AA+$;y15^u_S$XVu=bK8ia~<6Y-|N-r6R(F)sq?G4&j1rB>F&_})-KaoOLwE+yg`m>DoyyE14?x&ygr@1QS{w6APSl0|xdX*t0+#Vj5zs6B@07mkMJ9Rd2#KlMTr<ZDx**a@g<eOp?r{fa##%~CnEZU+DV!3bii#6g}T17a;F|y-7=YNy(_@@gpc(;ou^QR}^n=AH?b~)&ue8H3Z4Lr&H+C332S^%#nFoEqJLC(!21K_IQJQRrJ<k=W7cNxu&b3)iLiUE6JbYU$!tJ`6xpt>dAI1?u?v_SLFlj2RoY@{X6#q5ER037UJ4cq~9vp!+tm*mH&hMDWwUC+zf9%x<Tn9h_<R*j}cD3=oq2fD_CvN12dm`ZolXsGpMwOag$EIv}7rG00RHbcq%nXsseY``>|0Q9$GK`MQL*JsmwU)|N=7W#5^76K3J6$!ObJMu3T@5wjs*DNV)y3x5^-R#{jD__e3F`@sdOIHZ{-eL5l)#W(CyK(9K2mmz(Ex~5xbEslIjDcFCU%5ETe3TSf1N{v17Q7*yx1@>A@Z-OcqxIO07olKPPKMa@>PE+7Bjob)aS=_GrP|d$c+yn1gHmti5L>4wX+B#4^y8rGB;+sT-GqHW4<xH5X+Y~#pqjle!AcnT%pVLJ#5{?hjZ7;D)bHDp#Rkpr;aqMZ_R-I;=Fv5lBU;GK3IBAv_V_oPy)&|!vkt`ZRpT9MFcIUqNRlb-p{R|SpqG8*{ss$6PZNm3{r<CR$?hO=-sta%2ZkLT#2u#x3A_U>vvE?QsNB;gOA8L+c3Z&dDr<acKDAt*pgnsjQ|a^hyCB$sLX2MOm5<(#slD6F?~!b1KeW;2KFAa~2Lb=B-h!NYff?*CYcGPOVo$Gte#q+t_Qb;aEb7q)@$=!0xmE0-K)uwJh;-cgzb-ABy9HW6NV)FCHjU{GGTGfs8!7wX;Ra68LYS_ydtabXUWVG2azMFmO8`Gc5yg*y>*O<8J~657LtNj#!&=u4vF67J)J|$bANsDoMB?A4-SQ$+kZ!xcQip&ZmiqEH7?z{gf<NXg>SD$KNN)y3ds40L3Iz1x)&Q5tmgO2nPe>hITEUd`b#y*p-<XoMMWKNXrV8EU!*=eLqR~DF{Y2GyNcFo?(4cD`QSZJ^-wHEc@lF`CzSn>y4EP0*8AefXwAWmWf91DYFK27Nvtfeq9YQ3KhZc0JFfvG%E4cpyR3M~YQq4zc%;Fx^rM@8;attNL`QnK7^{@`Qr{@hT@0-|3b(3zjz33xbF{`{l$JTU+$o<FsPG`&&xyyUN%nfn8i3Wv`5(4ey?|f<qL6ZfMJ`6wMIPm3C)vMl;3@s$_w2f&f<9;@4M=^wDBc}17FeiTFIS)xK#?=h3XH$7EKi+4{;cp_qUgUW(Ks-I1+B>q3Y|1X!Fe0eVA7!9+!@yP+iT+h*HRScp1h$mjc#m{cL|}IUOQa`(Z&z)z6KcT9!)V0enS{v&FV%9ye1QQ_?Pdgi44f9Qww_oj!Jl5&ktjTlZ$I|wGvI1&#6x6=>N)<8B-~u>;+2)E*J7>?R7!w!>0Sz}$uEPT;;=kPLcHGeyboH~_32)mN^e<P^bSJ3i%?#ECQ5;ly%4389EIQxS(IgtIJ1*=4!>i8fJGN)N!Sa3=FqDLyi_-Iwwx~1JF!L1jHvq1g=fMBGKBN9uMd}$847})G&Z+Su8e{}m0h~M;s^L3S_PNl9(>~x(MQ_|Q!5VB9mmY#w>#BX3IFAnIT4Bz8p33>DtifMjgah;0yOXzdO;<C7L2}u!2ZUelffeRA6fl4*B4|Xl;9Sa<(@5VQ_MCO7de{to9m=-X?p$$`i~Gt7FVqRAPP(gcv1%3Rqk3sbf|#q7urr>=TlY})}kbwwkSWGztpmOtT_TP%G6)%&hgm-|8fFI5_tY!Yd2Hna0qwKX2`u%zr-x@Omi#YYPsHcgZ`YX;TT4FYqEpUa!$J`)E{6jM}tU^FRQ|cxDqjaOs#|05Pni3`8-%2R5JF<)wmpTZsMH=8nC$D-39+Hmt=f&L?~fvf-QR7<17GYmPU^;9_TUB<)`AooOq&#;JdQLngpOEJvdq)3^%E!&DpWfW#%vQCThByA96}${_Q?WuRsz7s%A^2mbvJ0o3=#Px#}krC|%CgS2gSuQxsuOD;6ZZ@tv-~;AB8L-g9XE2>qh*oYN<U2W~Jd2YRJ_gm)l^q`%0|;nhv0?T8b`GMOft^Q+r1XynphmOYe4aV#&_<!oj1lw<NQL&@F;46DqXPj`x!+RbzD`P=0sz_FSr3-sEr8#aV702ev0+G9<Ofjs$yBGNIljav#RP{|CjY)qqC%T6YKhCvGpM8p16sD(nxAWfyrG-4z^6n55j1K`Gqf{PZXHoCDzUy~hJ85D%QYWZ=4%H><+NBLu{<HiDrj2*geCQ8>B<N&PM%&{DZ)uwYyA7s2r>=_f%m3cgE@t$;TzAlrO5gm$L7DYt2f_pTavO_EzoO+Amo<FDt;u!?DTE75Ef5>A)>oD#prl9rRhm>%-wdJlYO6?LQBe54gmxVc$kvMUDB>ShFQeT>b(X(p0TiyuHCGX7c<6eoVKM=<fR}>p_rE0X0!e&9@Bt!@JmK5?bm57=#h#FV&EP7275?6ZUS$?H~&FMK3+DLp6S5oNhnIh#(w@9*}q~ZA<1q|CfF-@N-i!^xWYcytU=NY4nToj_;fXgX)mcWAM2Q<KdP1tyJJPZW$B<y*pfh_R4`xdUx`BfHy_XqWe&n)4JP66y_+7x`XpZ>N%C=~X*`v$v0;A=r(gj`NFP_CHkB8&9{kR$y30CFsQg+8@FgLH(xB%o2B)@v9CUwt*S(c-T>$mcDbq(gbrO6!efeD;&&a>-l7sjKgYC7#CBY#y|8v9fj)(a$E(Wf%Cki0a!~FL=L<+?Q~>9a3w>ebCh;(N<+BVd}H{kXZ^(H||DoBO#f9yP$g*ReZX#BbXQi2Pt`CW={%FB*B<Q8BPHA3k~NH6&J6si@oX+U`VVq?b$N+r!<V>H<&2eS(QQ$hAO!=0BiO;d3s~<ovJX=Q4GuoD>y3x#BKS;yYg&EY{KzfXn&od+T!eilnDk_E8W={lPm$&q=S*1#F%o&70vBBOaOC*Y}Wp0n3J;@KoOGJ;R*617&BQS_9F=5WnifcaJRe^%F?X=!*DaHB1!xuYr0>&ffzF)4$@4#Jnq*w-pt`ip;P+y2^V+*B8>-gI}coxG1A;};cIb86B)Ou{W6rJ90D0c=d!bEX`e8fKF?%Cw&DtDu>PmcxyNXXN;G4rChQhu(56}85O)iR?rc}!6XeogOzXdg;`o0@<3^GMFG>|Z!?N;mXA&|dzAGFuJ}9CNdft}y95ev__2dIDX%fUfCwO=F`>;isE1yV}R3W0ov)k24QmhS-KY)pUF-V9G6x#HO37!6%>f&Z+s!zsvtpjbdHbio|63SPzn@_1owwjL2Nl+z{n19*%drPUFM$g#osCEc%Y7yeS{(ZCIMbhllz2MLelVrW?YFB0zOC|VHVM(5>TFfkW6J<9x|4UFBXFt<v?CK_21OT`vb7@Z|95dkRcwi$~sRQsNq<=gKI~QfjeCwi2-zT34u4|`xoNStA@~4NYiy8B$_K9y2CXvwDCr2-ppVrP-{63D;g*L00F0+7Oki@*aQ6&CD?29=Z5|ku)0)6jUr~v=#fXYGf|8&RnA0Cba_O9au#D)iIgz;mbB9n_FjMREUxgRkQB)l_c7gihd&!Jk1)lUMhOlcs-Wy9vJUZH_qUHak+Y!0QhO$cqsmezP49v<sKcS8cfnTy{h!P^v;Xw2C!yb38g%ga<hDbkuUIJjKN6Ezc{9gww92epB(1Kk<;EX_dJ!WxlKiD2@e`4A^nKq@(m!60b(@%C3@v&M0mekOuNOXgOR{dn%?$_sWxjq7j<bIs(LYFA+CHbVDmmUEv$Oh&X}?Axb!BZvFt(QK2-`}AiKQy^Y6l07TFzQhgC<zT%z**idwSWnYJXR;fp`Qt=zqYp@P=FO^}e(Sa*<0+Q^s>2)|a^|Q@3~kVVQ+Vc#t{=~HQQ8GHvMm1T9$N7O!Ib3_X!c^~6|V)tvk?3Mdwp?%RxPfEv2N5q%Ry|ja6H!(L^hufpr?l1UF!9pLdS%K+Mcqm6gW{c1NHg+IZ@gkocOTq55A{zvCA;|zV#^`Sk;ofgsJm#WiLo#Dv%X$oyOun&2Cz`T-R2dAP#36?rk*X@;+y_in~?SQaM@jhva^oWH`6yqZaE9nMMoL19^QvdruZIjiN3q14|5g;O$RF^r6aK26{R%ohC~E98pO(=xSaGHhG5`VpV@i@S4?Wf+2w9@sueGVqscrjjRA(%lrCC<wxH({S4`YoR2O-$fd^}DRc~S<LhWK^g^OAiJBzcT^n++g#vNK708nntv%)Me$>`b=*S?#BD0i#s7qD-kf);?y}4SUdF4sb=g!m$J1V!ZW#|eoE;8>=p!QqR2~q@nIS>)c2Og#YNNV1WN|_|J^YuA+<}A-rtk^D=0vY)q0s8$+%5xMsaK!*8#zby?WS_LK(2Bz{X&reOP(nYu`b$hV8wG0`>6Am}kSzQD5l9*CD<!YE3PBH`s6CxQYF~)SztnEt{M2q8mTEVSSG5~4R=W+}YPV;9;SE_c^dXM*e|lf#&=jNZW67*tSmHyt(bDQ<UzSs`DILk$sb^C0){645!auWN-}N|5H>i!uT&ulO3wblCfZmQBuB0SYaJL0=-b~3;6iKdVK!&WzCk`J)wZ2DLPyIN<iSObc$CcFWB{RaF6^Ma5tByHtNSDU7#ga5e!vxjW*CNZ;8JG8v`P}a$e{AQ>ApKz7f>L`IG=HQ(*-en^t3U|>SkFLo6su4AIIET$op^0)San>40BkEC!fQmPFO)K9^3ZJVRWr_|R9X1AS;&;XbHM`aUp=ELgu&i(RTGw%;10FBX0Z-99I!9@Zpg_RE+2xxk%gz1%?X;%5cExier}m=y8(B1(UZyuO@+9XEphUyM6-#Rww!p`5THVxElg^_>jgsmb5w-CP?2~N0p<)ieT57URgS(OPBF=1%(Ch@Zc_{k)qbI_@U@wd*~`6uT8uI{xnK+W+RwxjJp(;C547ElbZ0Is!gog8{F2PvN2L0Lj&1;VpTMMED8xfItiaYcoJlR`P^Cs}d4L3@7R^~ppwlKt3<jGsC)tnIRnXX30CAS3rCHh+GmXY<`dIF?HMYQwHh0dnq;2Xaz%wIFt#as=Rnmxqt4?Y)%%L_AA-2BAtTy-!S7wq3X|*9I{ZVwt5GImojQNdyyDIE!kGY0;OZusj@z{g>@gN{i%YX&c?5=8)EZSTXh6B0pEg!^f!s@;f$g1*<HEVHh3RHJHE=8lwu$#y!4)Q494Wh|BoI1!tS_}p<_w#2wws(D<52W2^Px|`%9kKY6_+KzMNSB`7;>Kg6m-CDut{-&}KyxB09Y+A*H7|%u=F6dZhX>vn2dU4aunT;t9SNSm(GCDrqAW1*AZs6IrzJ-POUwZ<_@k_UlB+>KVf&M>^wqYGeRocelKpa?L~N{y)PrZ_n-(*g#k;ByoKbS%$<4m~JySQ943yUx*}p0)+t-{CR*^6Y3URw2@O6@Cuy#P_c~7j;lLq77>zyy;D5KT9=u2WnZpWBNS$SuQQr^c=l?@G5#-`e_rbv}y@JVq?h@vpAKes1en31H6n6kXXLw~$_M1~ZoYmqZ72T$Kdsk2q@v`RJ+eN0l%4q|ecKF7bJJgEnr+scrx(f_32B5EMafo5--Ia|j!6Q!)5<;+m8aJyrNfo_ZF=)}8|g{CwS8wi&b4X_oPXoT@nTHZib3d&iPUU}3)W*JfK!y}L!GEP9(VjCv<JoSP&&D9%l!X9D10#iU}G{9;nJ+5i?y%7abg~}L59Y5;~xCPa7>afpEn}n{dRC#}IP#A9DXO!$>9W({5V<ZZzajlY;b&#P9h0d=dircxqd-><J_=GZ$O)TOYLDU*jlF~Nj;X-*Ved7fjVIA?vz|{KrMH`}n(m^5e`}`o*I#3?v2S9>@+*Nxx+<I_0vYVW^f)2coAJXk?OLk7pleF}@S<DG2gr0)Se2Aat<wIE-nyH9;gu2rfZ~6IMNKd2VSu~7Y4})K7;J0Kty^Z|SWz?1XfQ{s~Y^<;{xJWux>K%1IB{1Jn#FTZ7tzWj69)VG~ly;>tUXqX_`Ov-SitZFXFk}&sj`1^s|Gxu7th83RhsDF>l~$4(qI5*`5_&vduDKHV(tZ%81~j974|tzpUzasr-oOT(GYyv_Uj!2^qcI!n9x)7<Bk0`dDtHy8e~Z6!c;62}MxbHhUS0N-s76Ameo*M2d@?X5$928oEsTY{&q7gXrva74CxlAkbA8WvOl!0&5HC+LP%5D<c~C@@c-7SudP`4pg>1#&6@CbFoXF^aZ0t^Y%3b56L-Pmx49otZ0N~Y;z$aO9wN|yZIjh;MuEiA)6$tsEU~H4&I51E>EMUM0#v;r<VyS7JSO;b>iYG8oGVM`Ht_A<8Aeaowh3e!COHgO|mv*=~p2AD>P(>no+xVbWSrN1R`ZCCf{qrV*^(I;uXib<Z#lq$n8MJp0JdJRqdIrtvFoPKQ8Nfb&PcgdlV~KnM7=?!wuh2{n!nzj<q92sn6*ErUvp;u!F9>dQern^}i0!GV`01h+^OVcQ#^ei@3@A<+%K!07GCLE2qI85>1PQ!FEz06r1jeL3p+);V`&%=2j9uL#-vK#taA3~BKf|W{r5A@*5g{2Vj%tDPLV^)!TH4zoT}5V?1w$}|4TdzIwd>tKfn8_3kpcNRtdM68RV?>C@#-j5hG%XfN`cdP#TIPT+y>gy1Ur2ae#ToEJBJSgFAuFr%ak}-7siyQ5rr39l;sOUdPQw4TpUnK*!OrAiZCD&Huh*$?sl?YKMPi#PNKn9F@yFnt5gqx=z+#Bm4^L^^s48R!XuF7LDjTmll#}r#N)k$3I)VKRD<*M%ds{QP##v6fmkl*6}^wY8Yh%Q0K%P%Y~?4^Ke3oSEew-K)!c+%|4<35LVS_xanhJYofZ9|0Ik%_Yt$G1c=&}75Q~m$3CoaA@oJ>u<B*OY5F7SFr0rWyV$)P2N1W0Ny!b0@$C1%aM?;ad7>Eh?0fZ4=7AUg=-HR$_Jn$Uad0f?0Ib<OHVN^Nm{qPWUH~wpk#4C<%%cPWakKn<(0<tlCnP5MhZ&zJbK8xvaxH`nvBvl$!sDu<KLBW>f&It{++-4>ps8SaJX(B@KK&g=*AfLyD$J`+l(_bB$m^y!EIol7wcO7<h%F3<S2W^5JD})(VmY89^Q@d&skJv<i_>DA^{oST-EYn9b@&#;J-*m42w|yhoi1zp6qiR>WB^gU4N&@>iOp`j6W+phTFEW5jlO^^Mn^i_8LN>1g|91v|H()_7RB|iaR-O9ksC_JVbL`KYpOtJQn_4fNZ~%-k`|8vFu?+v6NTLD~8V|@eag!Gld8A7nb^$GJ8$P`Vu4X0nPXYg?`*=cPD2-A~P^R%Ib52Ja;ow1F(C~eo#YCvL#keS{+X3_A|2&$g2z%%d6)XWGkMy$PG?f9K?a47}KC43Hc4#|1DF(rQVNy5%rlxR+VK;q<55>fTfLMsv%T*SV_&hZ&zTW_W05MX(Lje16mP-wg;shVyoyu|2<YnM4mk_heo9{}E*;g@IHaT=;=USN$b}+?Ba}0oq$z^64?L#I=8thyFCPn9Z{W2fQpv4P6WVb&_x&870Z;XBDuz3{i54j79-Swx5q9Z|}Z~#R?bAYD*!@4Ar$-4X!7#12kkqZ{#z_Arg`R+|e4vUnCh(481r?-d~N>Y{TWC2B%r#mv$p+Oku>>m_@C3Q=Lhm1%RYbiU)dcKuVhCZ~t-j-*(Ew|b*OLSP0{7@h9fWY7_c;-&N?N_y>nSG1L1KW05kX_gq-Q(L%(N6(tbIYidimMC9EQF+%+*@-rG<Dy&dMCyVFB-TM1`vnM<$=ojQddtAlX5Si0|@PIZhq~3F}pev>|G$e%;f;K@fn1+MoGhcBLS?kj*DixC(chm@sti&fDtd`2ReAumce+U?os`0L3Km`bzR+S*aU8qVDp){&q~tm$rl(h#Gs6LiAzhTqZWNuX&fxB(j#>4?QMYHh%slxNXrIM8ZG4}6Q#tl5#*I1&$x|MB#RLySd7wxShGjqlS4bbzr8m<1%x#X0Ew8y;OH&y?#I$v&M^2c54}X8*WBFm_Jr*)KXs>=Zl=gX^gtPHTM5NSY=VOV;ST$VFogu#F9yf)BX1aI`Ln`Hk@^#nh5RS;S|yXGQh1zRS5fOPDb=5U%SK;@=*^3<At8y7a+nb^yfUD1W=0Y;vql~VHl|F0NTSx>XT^&!YfpzT|EHq!XU0%`F0<0r^fMQV3MNRv$(h>R=_Q+OF^ZX>`%1TqF{4;0l}wpB79FAEz5d0ouBi~dV*BWiuN9rn$|l{?X@V*Xml&`Cw{pIU9<{3osXUS}EO%vZr?^?35b%v&*+c_aeKSH65OJI8XwyuRcv5<K?Qhg>G#*5L3;RH*ed&%u3ZAgYMm9`@NLsd9RUDWchL+{r%m20W*Hqk{q>9!;taH(>+y0b<ws>YK@v(m)%{xk%JA@qwb5AR4T|nqgrR5~|TrfTXG0<mZ9AR-S4zowoTL6+VSrvCphSa&K8Hy$E5<aHywjsB3tl`X@o2nwSpM6!xB^Q-7%U0u9H(>ZI!l36vGh7USxH14ITD;u?bvE3hs*2^{{S3cCA(*%rgORErr%=Z~q+J4r3<h-}NUG5D_56K7Di+75Rx%RYfQc?`_zWBW^x-gNE9ydMFr54`@sb~nV@JtYkD_UA*k_x8;W-0{OL(}jCdT^QpfL>P7VDp2q1<xd0hP;N*0w-62QKKU`=d90Q4z8e;tQ=X*u)=!FVd-<k~x3O6zsBd9rwI)R1CidZc5~lm1|f(J&iFa24i5spp+4@wQPtz*I(osZ^dS0tpTO{(gcBgBat9v;`Fd~N}_G06Hkp}S>S?V!^o}MhE6$d&wscNK1|Z9G@6*IM8n|jvmYW`SgSN-%yrD+&;ieNpzM*YV9WcHikjgWx}Lf?@{<-(&qVuatt1~NTyxH4Q+Uu)5F*1Ln`d=DcbT|D<J`Snpkrc9`u171D<>zfdLO(@)_pM5Wzf9bV|PgW6q{rRq!wGc5t-ZLIxyN%MYeHVOR$(^)i39!`#@P0Si+#^1T<Hr9b65hOUuvV*X#0k&#aVMmdbLt^Bf$8T+fsJEeYGD#Q~HzoQ+C5EV(1hak4JmN^t46?8tuUCvNfKxdUdBzqb9wl15re%O6Jx7u%~t%1R?fcws;#9F^0D#?nu6JYwlc^JxIMx$>^-$OH9XgA~7hf*w7I!#OsFQr%goPvQvJw8@zrd@WJ@4=wHC)3(q~Ei*YjoS5~_T4^`S$Y~9UIJ0>X^x%(o0&I`LKli=9Q4tK(1X?bsO*n$=+PqCM{X@4k?~_e#WEckx)b{;bH=E}t%Kt4QP}=4KPUYw>jzQ-vCGWrGJ3RDJBX>3#Sp({HT_^DsC0w}?_m4$WEZ_e_2S>oKyuwV${+7TU53wZf0Eca25v*d9=L(Tg(NA;%cAr|WuEX}q@}6rBtS6(|N8M`ZzTr%~Fb-3UUkWSsS&!Et+p$9b;1VR)I37X=t+Tuf_WXCyPn(198uq)GO&EmS-pa>}Go{`zf=hnPmC5f2H8bpkx4B9L5Y!Ewp0ZN?QsX#9V|({-X^YL3r6Jf9b0v84pGWW)y=3jgUfN>p>FZM{Q2h#B2r!E(w)}T7mH?gR8KvO??)2yZ$Qx6yt)7Js>t_;okQk)E5#?+7)ZvXyuc><=h(T^caMkTK{IjKG#gJ6xs%|;4^Pk>X_8HiN`At8Tawa8!vC36&FEhchFX?26=or$M#~L{97oE5%9K_~Z>hz+6td><q<0~8_JRmAtbvJKUx5k{-il_KV^J4Ia1^7|sQTihz3}|xhvEAO@2fxCaQOf#igQQmvW<Lso$IEMHOSE<H>Q~$1)L6>Gn!!oq9^S*THXI<!_ATt|LXs=tAPEi)Z#KTZ3q_N7C1DpGuQ=PPP=+S&CWmS)W5(T$$)wCAt&en&O+)TojCjm!^jOyi0p;=1Z5K9l9>wOzbVc(&R7tRUk$SHdAT?jZq>>gHStLx$3R#ENg=MVy&SwN<$YXr+__r37#szRo*K@VJrG1ca@OB%C=VGmsoYk{wxTFwFVWD+&656Rk!ui91Kw9&N@y1*Z#wV3u4*`CzpkS0<hTo}!?Blfx11%W9cZR?d^<v#XEqOUYq30bw{E`c(o}R%aA08K3pkh1+E-KR9&1tG4iJ&)P9(h|ulVA=ZZX?mcYSIQtl7~XE@P=$+B5{q)NGpV)Ht^p%dGP?=KMCNLG#Kfh)EGd(`^9P-Am3V$TxPf<%1cNl>C5hPc2QKn&a?kCXNqI5Fd~G~Mt~!Jw!fG7D0i$agMS5aKeWRWMnGy4ll448YRV`#rm>@zM^9_{fa<d91f1qVZk*?kA{8pHL8JdrIT{ULF7d5KV4HQM#ZVEXgvU@%OjW58=`ZX+lwT0v4faGL7B5l8Jo16&;C94{46(7oxjKlzwgdr2xPt?b0RvVYeibeyyPUD)84mrDaOLz$p<&0VqJaoqg5aCl;_F|)NhSon*rGA@mgL*;8K<7@O6$y{eITy8O~AwS7@9?dvY(le1WWkcq-8pgS4;_%TQ^`y{d3o&ulRvXJ@g<bRX)Q45M35h;yo`iLciJ$mJLnQkGXz%wei3CCpPFGPEfg8c_JXS_cDFaD5mjP<m1-pT$K1Ga>phQtKGD@QE;|=c0DU9`)kS;q^BK<kGoL<&Ac#Dr&8kh(@;p3aca1BL}?M4DbHe(^p6MWksuz~xe|Xy#-Y5*6&_YT-+g|<_Jkvx_CzDP=rHe(;$;_|{V&i+A+1LiGy_HRhlQl+7cS%OP+)R*Bs^RV00a3QSU>s-G+WH29Eg9nWB0eZ1&bd3hDNOL<t@x;g=^W#^_&>&VCU-1eD_v;CZOGo3xPl~YwyryzO-)ye9&PW_e$xJnw-@yi0x=E@T0-8m1Z;?ZaLdNo^b3*lw0b1)h^5RFqN_5r`!*<>2M~m;Y^Rga#at^<}?(JS4a7UU@F{}X85-PKdC-SPKT~_Dpu|RAy=+s45q6J9WP*J5_ssD_=`r|(+{-)nH&zE_4FUvjruFFQ;fK0Kt))9=8R_pbc_};K}=&Zk11naWUeC}sBxf!_v#6P6nxvwJZ*Ntb_~*Pi+Qg^%zxdD2eI4*o<&0Vu5B5ssLMnOn$DZ?K)+x`)4*plobd<+xpOLwGBfB|&t~D$7cidD9KT}D$#)EGhUr8#^$@O2c+yLeW&D}YXgpaxa0=L*I4hK^!mKvxW>NMJV67y-ya>U*`Gcsp3-J33cR22kG(#l1T%ZW}xX3UofIs{mOJXvBrRVOa2D%EW=cqW^8{HlP8zSM)zjU-&8G7VYSG{1OlC=Qr7n%j(f~clcAfIOzi&DM9S)9?$%T+a&7f;Me|FO~Lg*J%CTs+j>A5UrisA{>NT%jz!w$DU0sncfw;m_>;>b?gLAZO_?Ih}(2He0#zxoV69D&;^pfIW*QliX%vUig-x?Cv<(;d2x*<L^T8%qk}nkQ%vK@<_k*y*`=ealD?z*Cee`aJQwsAT4luv^2+q{SV_+<Fxi<s+T;X2!?=6rx<6LV4^9BdZ>6Teh_KFYGfHt!bf#9xceR+<iJK}bo?+YshHf9WtV880aj!2Zjh?6%d=eh%l~&NbZCTmW1n&wz>&V+n4*bT*dU%~jZSH_-1b4Vh)9<I8)N7Pfzs$bx@NPjVWp<<1+K}g>8Eac!lz~BrnPVvC9rY4qNN{YHgIw0p%G`P17&l5p~gAXZTm1Sv%@xev+qfgy6uvw!YX-~SeLFaPfpLNf@8j03dC+m(;&7nh!5%K1BW)xbomB!O4E=wa95`aR$xXnaUBX(7@(nT)hi_J?(twKyArWx1ObPBo-_Gxz3%UEu4Kyz>mBt}mE#G9nQb6_P2s$BKd{=I;X^-8*M;91AP&&FEd)EAx>YGxPxIY5m>cSv8ZlW_oEAOH1waM5eH#Y`sc-eAjCsB!M&`8NBizmr-`NQ@zN_tD=GTK>Q?Db9C4u_N#UbP*8z#Hx<lP=VN-c)o#gh&08Sv39(7S9`VJnxqplxeXoPpguFg(1-G#B8HHil^wvA0H)&Tg9Vu|VI5xEL-UF(RIx4nrAFNblqFgTY_=K}&~%(WSMeN;lOIx>1?!$!yo$i<(E?1_+pBy*^m--L9M^AMb)L^lpeP$?ZIs=NREuv+WWL{N&*4)<wv0N1~miAGIO{Qlv8!)jvhLRInD^O9j=`Xmi|DSq<w+@1qSQ#}|}Ovs0|d^&MbIFeTofwu#ztpQM*GH|RF@`02Iwn)+#Z!-G0QOhL8#oT`;*QS(FNVT<#c?2->vfzS&Fd3cPik~c`+AP+Er`(#^`Hw<G08*<<Y%T`GNUW=Orqgxu2PR#&c(DiD0F5e;^BD#_@?47<hT<2<Au2#mCslCICTL9Gf5Eo!3A%#q}M^0ClWf2k9XwDrfh9;U5SWChZNG|A5AaRsY3Yf480%Sp)t?}?fHF@HU7yO>CpTXIoGdZW43PaV<B!kc`pCs&XSffecDJ^-o5A_2^?6c!3jCS%z)A`+COO$#c;mdC<5fqLHpGn{cgJhoB;vT)g_74O=oJ8h%wKK-#Dt7T)z+@_2P^8JF*}GF{5k4S4Ndlj`MqZ?%BJ&?=i8j;e(KS1bb#{sde@9f!s$C}%N43Nn?btjyquUtI^J8B^USSEJ-W@IBYb6qQxhTVy>CeK^1P37Lt|X)A0^$F+)#~y{jNWn!9m{Yf)^@cMnF&D|G;E`bepG!Wh?<<dOv-qgxDi%vgjlF017bikm62Eh&r(!lMD|gy)z0>)k|?EGB@saalFI<R1#NBYo>X%#t8Zflb>A}?{*@Yd@Q=D2kYqe~z|njLI8|(#(*`{VWd=H>$E1#FtLouwBw|!EEaPEkDh-2`Q6tA>GPl-D{u;5{cPSz#*9q&c*GE141W$&m#k>-*HT!`99dq@E%&homv(yu(R+0-tW^qV)W#1>fN+ev&&9-n4X)b~7g}ehMA>xvsAXEp@s3I!Fuor4Ms0tPN{eYoQ7Tv6clhjb9OT?iyK)mE2rdBJu{IGyC;I&(50+;q~bhvHkC!56yRZ;_{6T3P1%<quX=uD}VYpa@fkaqIZGzajIVkf9^=f=*ag~AJeZ)Ol%Q_n~uCV<4v&`)2r$hWC(v1W`UU<gb6U~I%mXF4l~m`Wq;k+YbDiUVRlQt^K0?dG|a0MoVsx$U2Yg}60dZwJXNH2m55?@7A~lqWR(f`IQ2CprS=zKs=1j+0xgOhUXI86H>SSdpP4<J4^CjCa_JoW)Y7-gRZJYe=E>Jn3cxq8F<_+@=)irMTsWFjQ+`vagJ%7vjSqvLJt#+GY~Ou(Wd$y{9k%8E`#yNkwx(QjtKpS9%3Kx0Q)<tfAOK4&=SED~V1jYHyF)1O(nD8AN!Kq!AgZ(F^6ShDP2$E!&N%hMJ|&H0`tojU!m_M%SrDUOx&p!2p^)DnYtdtJOD;gtb#`Ds0r88sR*h;`VcAVY5PV-5`^WNHr4F4fb0!X41_F&>>Jjtx)acf<qk5HNiqV%CUPWNQvo;J>gFDV$5>14W>TKq>>i%N~;=4H6xcBAZz<!kJ?i@Yt6sWG1uGuCk@UKfMk>8<r%pQ>n<bKYqE2&LT0Fw2g1?X+>;jUou!^~M<;5w=9dy_^~|@;NWe%7Rta4>_E$CoXPcpp>tm9XrU0WsxGOy~S}vK~5LMAxUXte7jZ7DamoRF`nyqMk0Cj+C>W&R8loJY(+P8)4<)vZ;b+<JT-sHsuLQ5Wq!(^4r_0k2waI0W$+%OTxa7H~5_k7pYlnvMLW+rB29|`-An4LE+P4xqhQ5Z;^u2i6hjul)+bF4NawBhs$i)^z&RJEOhWW0Kleo06(dvLdhTqVUK2k!%rn|nlbU{GNH)O;^cM0bZuOCA<vK{4sjlDGfy_V?$lQNts`NpIsb33+1Un%BUdWq-}=6V{)odjjYt>Gtcs_<ks{`kq8q3s(v4>{@cSKZNLS_M{1n<A~-uP$3fHe?s4hvfMI?a-?2;vyW6kpcSyT05RI%a&2d$m7<%we=SbdtUFcq`PWBzOBTy8HmOlW5&x)xbs%j!0;eJww@ZUnZcoq!)yx>P1DwzVc*E^U#ZU9Z=4&{aG+w=pnx6XEIpfyFsXt@Wlp{1~r`8=%4U*~&MFAOYMw+7M8@M+6b3`N(RBT1azcz;Eq#&^rbX#C?8dw$=Z|<coIj*~=;Ph~aQbp*BT89E=2%Rhk+m$q+dsRhzhJCVT&_DoG0Xj_l&ilDCe69N_&?EnH>hCIdlohs4gwmy2)J0{qi4MCdJnw*?k<Ck`V+Hycg4D-mLEYY!U#_Wr4fIO_8t0K^{)&>q#jBnClw`0b#ceoXv9;5ck4DV9dCOlSpOR0JiOd>p>M|VlpFk>&Uy%}}BvBBl#wss}UHsr}M3|yY`$KKNXCIdYBx8y?Nt*!ISEt0_VHD*W7p*-JSy0;mr@EDzfF;GYQWCGENnEBy83@9;ofl~QiGDGc_k<f(7-j*1r@;DXb%ZAik#q)XWF=?9+ahpr0<;xy%^Fsl!g_fh4G_c(a2zyhAAwc((KIzxEaML!-Y|R@*^>|EL#rpj8<h+j70mi6NJ3jg!SHW4L_6tKXo4oOsrJue?zZE!GW&Y?Q{&Thw&gybSQLjeN>wWrSxFT^`_Zi6Ky*p0R!06L4<6mK(Feq><I#ir?$HKk-W7~Ne5Ap$TgAS|y}q0!lp611(RwN`Mnh9`6e)UR+wPjgShVDwvrx{YTk!sd9I8(<t#x6c!-gm@@1Us8QAESM>8xtd?*#|>cZc(I*T|=XqX!ZH?sRPa$xNtCUCkeje*l^8reu`1k2Au?skK66DYRBjt7+j*<0!|@=L81pkOAgvHU@wQ_gMAXnL-<?rG4Jp4O|Zo0g}%XkIn=q+COK6-*UC`EDDmE(*!VM?2K1epQ{cOYb*e;{e^3oH$iuFF@USFe_D<|pmf5Mir5Hc0Z4LY4<XHjP1xCMuy<0BO_2YSvDXku>oyrHoIq&hllc|~F#NwUR}PPZ)^6!k0EdkBf<sUX-lM1zvYkHxq^g{MiN^dX&6|O<^*8tQl7{3!KPszB=D`#(T@;i-@Bg}|j15`?ga*CiyF=1N#uHc(NK!RMD*B^Hed9+&dyF_!9?^g)>SDC<fIlbt75ux()P&{qxk;!OKMYR+N_x-~GXRsC1N=1rpbzu{02EcBkbG5jm;rSH3<4lbMGS>@6H#rkO-V^fZpogMydQw7iXw&wJ^?xbF#(Rn@-P+wCKjeC37`>DSwb!%0@zv}3zK0Hu{;dPg$xHBq>KpCBRgk1vfNgDIw%efD1@ni4Hbn#Y4EsM@j{K=8uJ!vZG19lU^Z(%A-2`J8x0ON14uaDXn06aGA7CgXQNP^l610aKFo7Y#@AjDuD1_}%u~gMJYS)lP^orIzuq&N+^(UJ$(h$w{wkF})MgY{$@Y?1O--6yO?@UNg^_r#H{z(TadPxAh4fnw8b&@`d?!RkF-1>G!fa~0@wc-T+VxCD4YkynTKyz-B}vbpoBI$eB(W-8d0i-IFTWrzNdT?2m>FHl=oXkojw=KM!%i~qY-s4p4Df_7tg4Tc18hTQeP)iNyyHaatEL#9GMbxNfgEx+QRHNkM^PeDQ<EA#?^@<D(nZ*YBA@Kk+HV;u+qQH+Y?msf_a2oUGM{?&dJQ7_VmMoRUFrQdspsmoYkT^PZC!CG<>>&S1072VW7zjNPIBp|v$+;Xud=#wDbXk(o}1;fAB*I>%b}fle|!HJZS*!wH2gcn>bx$%{K{*zA%THRH%vR<6BT6vb(TVEqaKq|ezvD;XL9?VJYPOi(61fhE%v(n(H%|h!0_dOW`nul(gsZuO&Ay3wf$@?5Yu9Zf$4*py8V0Y+3~Tk^Tqo@96&8eJvsZTVvOEcRVz(QUS4JhrQOAS&4i*zl3IF=D#q$jR?@^2M738{tMqkMa;USLX{6LLr$XN(*3y6U(rdRTyIiC=m$rXONRcz-QX|o&4TF)fVZ(+E%!m(?r4oUBe1Lp7NPxKl+4f<5bWob6(cpl9e0*RmkPi?Zt1sXMixd+xMNwKonhY~<VQ5dUno1^JwqhI?W^<ju&Zdiu$h*$eo4tINI=^zZP3khd7^pS#*iSJX&jxW~;c;^6s4#kq;Y;jUiej5P>1KaIRHLLxr>-W&SdAwn>@W}~9p>RQ+%S+P({Y?85j`5_p+RxPg{yfGWHFG19?i+gKFBc3OiCvAi?q<x;Z*uCoo9mB+Fbwb?Y`!=xY!7}roaETGh=Ri(LqMUVGU}XG)pf{v8UaVEWXX=2|+w*Oe}=3lMfQmBu%=_oFPL}o9EsvTVrM7zq@myV|TOXC0nO?U#DuxV)}f&470fz3S)-E`|jgw?NAA12;r9)4JKpgm{`b<I;!50<>Ic>xip>L#bj?krBDo)JCn>``pmw}cHazRGOwD=_YEmXKqsRfK8T2@z&Rr0#mMt4Mx(M^q*y_D3RGxLpcr8^2m~-Og0iB8ippbvWaL8z=JH5@Mm&r#8<po_Ml=vGU@p%FMuq1_Mk*{13o@9ikX$(A;{hqaXF&u83?#<%>1Y69!GVwt4(fq{JYBg^_0ltHw~3;nX`%KDB}<Jq9bB2c5ar)e!}Usdm9V{EY)>;YJ8`{rwQj7bhFnU|g^(qC=clrEAD%+Hed}OH+^jk!l)i|3jJUa(&EdxJHk1E$cd3arW)f@|6PfKq+~mZpCdMer+{+j`IPp>r{mmH00ZXivaVRJ(JTU8Nx6@%|FaQ!1GarMQ$n!|Znw_P$%#8KBhY72hLCILFMcdjrg;g^xwPCs#sXG_1xe*K~&9~jR+8;k>^Y4iKQaklIyAcLpldGF`7V@pLn2g}CF|7!P)4~YMS`Ic?cT`axj&H1VR$DqN5_BXJaR3kw4NAn(a6B55&$Ui_0FHY$BR_!qSt_48AH_sKpn-T?>)A3#v+UY`)z+r-!D@1@zPOi>Yat2&%;yNfom=;c)fdd}kpkOn6WqTrfn}hFCF`+jSqks0-0&!Ssiqv>3KNCHWXg_)n2-~jG+U2}I-&ULOn2Te?#}R};55P(7-1lo#)uI`97xIZ|118?$nkDGfd6ckoz@cgnPN?HYAqUsS?-XphPpQw>N<Ts*|xvxzqq0lb|N;gtsj09uG4f2%0qj^QY$v>%}*6a%;YMyM-7_p*;T((^|9sBR&i+uXE*TtTTTF9id^`t489^^w|}t=RYyxvo&7h!o5kTB!Y`sLlKNE5kH=V|+k&rKf$66{f-jJTl$D!TNRA@M(t^`grSvJ_a>8b8t-aQ%o_qwKL0DlD81IhkkT?>jItMN~gU<1mzwV+FH;KFX%)l6dEP6;DS+&>PKelsG*-P~~d`CHb=Jg7;g`2C!Nb4dkCjYXm%f&Kf0y{o~AX?G(f5CB>b4t}VrV^QTm9#(}F0x1ndh#o>KML%<&{T02><Uo(h2Y=pirp3*{<vwqX_7dzfV+{xkYH>Tv0<Pbb4fJ(eX`!$t&}$F3oe5pBJ~q@AtSRq{Bxl*VLoRZh#rhOTQ7L@0UWm4#g_8d4glcAzX;p+qq@Am&E-Y6b*_?fYK8Ed&HH{@?~NFO`;-OM`W7IS1|H{$I#rfJsIwC{`~r?$FmDV{`f=rj&mtm>LHE@WSiIREXUtaL@YB1?4uR?!tqDq<^6~Bo-n5Jxxy{(?k4}4UwWdLia@A4MW}`KmdcJYP>XnX7bGB1HJ4y5*VWsJjQKo=~*3|QVM`Lg=*4hpYmTuzcuQMG%N7>iW{DmKQ37a?V4RJGF=ioZiUZwN)EHwzama<~+`l_Z$EXc3Ot!h3Ua}fP+bP(Ahpzw9YR0khzXRo>^UD6>XCc$4@tSn0CR9&D)qtD^p%au9$WB|XhlPAP~ADMdug`}fKD@O=1kyECPbNGtAuM$0<)jq=>AR62%-0nnXGY}MFvPjQBP{fMv#mL1Y=T2l-c!P7g8gf#ufDxbpmRi*W^smP#v!Hf=sy%uXB8s*9NFh>mM~d!hO$frlus+nJP|BxPs3zhnoU~`+wjch;{ra;O*D%iZsCOk68*IIS55r!^*_6d=WB=$fhImjoLM*np6ufc-d@%2*&L1X5+Pi=+8dD)*fxSB6_bq)a?nb{+`{2Q8C@$h3V>Ut{(aKzQ{#P{VKh|SO19N8q7cBA=$laJi6>E5LP*CYSJ(938GM(E-F++kbU`UsU44MA|N6_j6XnwPYe$n2uj=U4Otp!bBT(c?F9HQ$~8C5s%dhloAODt;J|AoW$sRAJw4hxg0KXvoVcqJ^#A=_*9b<yg#wF`UgE0Fjo6-XUkP?-mX4(Y{K$g>;`l8g$W3_It;S)~RzkTE#Etq;VuzHKDrN#BU$jLE<{2o9RxT3@>>5QqNXc=HLn!176Rt;JJ`hvMem0IFQhm_;Xg177I&;Wv6X{%~+Ja5(n%n5mY#Ox>T0LSc7QZH3`R{ZYN4G=}A0fv|?07$*xD>v~<*@IPU<T}dzi;uhN1CNl2}l{0?+iL_s5$r=uz+GVIAFR_HR(uLk7Hs@Qmah#FpBfLpCb9BOp7uUM;WW{xvQDbQ*tF5(X0tp<L|LW#bB-so8nTl87`=Ob~>sowjX0;J6M@(=RZ6SMJY*|{6B_Yz5;rc!rmi5juR0u@mATc}t<zu-n8PV2$9CFN$<L<v66XR2abuEog8aw6v0^W-zf;qDnCsI|uINJ=jhB=T67)@z%;cIwSVrBG}k|E7x8>Zv^YJD+BYmc1SMq1~K2HToN#X3k(n3qAg!+f?a;CF`;gN`i{b4e-{&ah+bdu9qkZt~)5#X-Lvrw>+cYO!`Kek<%0Q%oS~b;vK%SPXR|Sf&NyYNTs)bm0v6f@Gip<McGbqYFY>ZWBXw2MSX38}?_EmyE{Z2D@OzO8xn2c?LAZUdA@AW^ESK3V98hWt6d1-+TU4Dqs5qkEc5vwfua(DcNd)C@baQH)41MT_S#;v|&w4%O>;n%ip5ND_2UxEsUCpD0l2I@X(s*ToJ*-Z_fXa`XpX)nfEnoJ-Ld-Itfxj6)X)3lcBPZqS34jf}3VMo*$^o28}x|y{0R%)AO4%LjL_;q3I<?#(5pO4=dQm9umf3Y3^Sod$%8)k|M@&ICGF*vXT3cPyskA{UNjXFYsipY1`*Yt`TxuUoM+!X6PieC3mii3Tkdg&9Vxa-^4O142s05zUSUS+0|g*Wp!rf_@~3pFkNeY*~;s`Et*#o5djoTDnib}UG^E{zOTF`(#SVZ+mtS%h~3zb+$HAZc&Z7k)8t?%l3c@^3<^xk95s=TfM*`^n$_!z5qZ;-%&ClEZ56D|gz_>esjio+%Iu<3*weQ8Oax0HK}w9odFXY!_2Cn2Y4v2zkR<<zxXTu7OtG?Fgp`J?Z1}kosEY)V8VdV1bD<2}XXYq978FRS4nH(wHdo1N2GdKgtDPP>`X^9<<+#~i<NdiY2x6%_+^b)C>$kWZ%3dE+6tdrj63*|Y3sscxP_6JNBM)hl%?Jph^m#u(C`w%kT1NcS6n(wT%KsB~UD|@aGx*f7(&N93k9=S{@wpZdG7N-sn+WjiX5EKn1kuP27En#ie<3~ArD!$gQ70T0`{~vK6mK7IXvQ$_|1iZx?S?tG^v#|N0Q(Dl9w%_kT<%O_{t8uqW*hQ}KqlN9l{0_!avetj*c7&vtEQ%uYmt$XRYsxq1k>8iUu)M}AkF<!>oId)nr$rwoi=eg=sP5>Bs6GivHiNbQ>cNx$=c_YlWqYx!UrpWfg?mf`12!ZBRkF0k}z?ME{HHvX0us8dsR4)Dj^~upc)a`@Je!hg+j|?4k2Lv26kMs&rs)_1j7~{T6TDVj;S8##3V$PDX6Sa6x5_c&Uy(6T^J6L$ocUuCL7k^0#;zHNCB$ce3_pBBZ>_5w7n8Fw4QH}%?X;GFn2NKm5N+pKvS2T?;%x<{0)7NM!<HX=m4R1zIGW1s8Fl^8~ZyaC&5(U-?pxGq$aOu3YE1m&_9q3r!QtJGP`Z)f2&84Z8DlD7tkVi6Qq}ZkAxIxGF0mpxd68%-Ro>W$l5ml3_!SZ1l#rt7_=<7E&i=6&c7sN>-S1ke+dhPq4e-V=Mc^UBk5yYm!n{5onUO;nB)wQZeIdWTO6p$%nvqb&$x&eJ305XJ+?u(2ro&0;`)Hw*{XSK@v7v40ZL8X?{*WJGmO6-?#rVUaud1p$<6xnQUvzLM5H~0>6G@df-qfr-5E0c4u+SC1yufY<an_a5-cC*|8-Xk;~l9<^75iH|1<_zKlrF%@kB;Y`@a&YsGl$Gy5DVZ!2UcImDlNM6Jrw-=bp>446mS}+18)GcuVyR8JO8H&Z1n-${|gB;oV^nzH1_I&8bXK0#krtc_Y9^!GU@(Afy3X`@+pB@CX@#i#qs7KEvp1aTM@rzdQfjV!uVkEFf4T0gC9JmaP(LnPU9MRT23YpE$Egvv<VQ$fqLM`lmm=a#lpXiBNh38Z2~HSR-}$5SyI-<;w3IEv-G=4u?xmKSQrm@QhiqQygwRN`9A$T%<^1)+y?Xb_8e{{I^0K_F4u5<y*G5FcYv|)+zL$UuM2&AwuU538kK{r_G_^0=jqF(DUk|&--h8$t(yqsc%$=4R_L&h_J{yWa9KaBPc(4WE^ip_^@_+tJS{DmOw%Bb^@dRwm=dnaktNR)XR!oK+w>de7|ixU0i<`h2D9*cO|LByp&Nu^KtR9@?8qNSDxQTN!tQ#zvN~V{TQRcRfzM5pu^Aknnj9RXQJXqU8Ebm3{Qds)Li332!5G3a$)M!YoZEo`6D&B{YYV>T(b*1#0VagfU-3VOc9r*8ipPg5yZV&Rn~IzbjS=nS?xyvOrXfyWC$=)`JY_<I{JIEoY`mU)LCL>p~<L7OF2#Kkbe8&v<oTP7I?Bh++WrJvNSyEn{C-{xk`AD{kAQCNb%%ni~;Cv?@4^YgU8@LQWUo-eoKogY8B#7J2J4ppHc#svvyl`o3f6NZm>gV8E$;s63n=B!+C@#LfA);OjoX0sC2}VZZuNNKJMc#drhcFY;m4J{2N|Cld8D^a)DjwW(5AACZsCdbXX;-YjdFwE~DWQBIkOMnI|WPjCG@P2YG3P?S}irUk^iHZ>hJs4IJqR+z8>-afFAcoVfAGG`!L1*25EVS;k`$vg@<>zv2-ZZS(MACJi0!2R4By77Pn))TxkqT`|T%o;=9KthMCj&N%KeI=|AWq)lz^*~Ik8yP~fASPX%>H^TU+k|`iIP&L<h0*-`b6_3m(x&?ha76=Lwp3ZdV53y<6o0)2Y$w)ZBllpvy0R&da3^@fUp#(L!W&K*rnFWG+9~K#tB?N<j-5P`0KhOqP)+OP-H}E%y3vz6L-0a|9DW;t9a2G0k=oL)1V&4!b0vUS(PAszd+j7&WnONSobvJ*bdddWjZVo8_AUkR(E|>b^cpBWYifF(<wgcUfFvvp$b&xlh2{4YW-%Ktwx5p<9dQP_Bm(g_<;#Coe4DRLwVU$$L{`6^>J#O%y>?yCDp1IL3XlSd42GzM~%2ZFe=CsChK{6L?ytihIS1Vch7OZsxx{or8$DEfqD(p2yJThD>=bmNmwH(3k=l!PgIr?^1cLUbnmY(e)i%RaM+i&XO{aL{H?#QQQ5nhBDSC7{B)yz+p1c-{80{*7GGegFXzjE~M-j@^heXCF`yY`2fnzJSkefM9%nZu+AjAteKKUB;|Av&vPlxS!o1J?;Ifg-=`dN)Ps`v@qZv>R;lVZ(9QG*5TkDsEm&@R;pjJzko@sHI1n)ow&@F_=rQ&$$!?{PHjuMk<Kah@E({u6s7)Jy9;*;cjM0&eeE+<2n*UaXp>$yN?kRVee!ynla3n%HKW~Eg^b<hZ-gCgso7X1~LJX5fExF)yZRz5mxI=Uw?2rGV$FxTi}1HZuKj`o8`gA1CqWZqyaU%XE+0H7~RX(!M@_(YDh6dA^GTdM?9LV#4`5EMjncufd9@UChqGu@@c>ajUAO45FEVGCK^r3HxUlOi{O8kir?QwIU^Wdacf(d%|VLRX*p6wUUq?7rd6VVsF?QiwNTVtLJC?m+yz2vVfeYW3Zf-o*L$#s;022PQpf|mo@+$LB0|pIX=nra5LFjk!Pv?zwlRX;A|rlrc<wmH06feJ>GIe8@>SR=XVUwe5zA}o<APXSWy|K4si}&8MeC!(?OGx(aJHAI{-rlDd28MQ{k)#%^2u6+aupl5#5bq4xJ!{jRS?`g8#3pM5|1og1^WoGqj|j>0Ei9k|0<^_d1+hCa^?q84%i;;54n8A_={@qAC~q`lKT@vW3qozt5-a)M=!&Ul<vA?F&g0!R=PRL?nF)0^?|eANwQA{SR3)A?wsqJV^|)vf&Sq<^n=5ctR=qvx4?xxG{-+nIhijv@3a-!EW40T+0+|MLlw6ZLuqU8o&2mXHI-Q%EVc(1SV?1?1u2bgFjowvRFm8-^0()bv&5IV^V-F11EM6r&QKuCu6oW@2$)*R769892jXl+&tY}qC9dnB@TklwdUecFsqUMOE+8;;HX|8d`;92T35OF!g!8uCb#N?QW2|5RCTHU*oopMfYrm^N4l+UXT}70jd}>;*a;Ox*Ob7<F!DQy{E@DGTXm8b)Ceu#kdgkWWx-xhD<Qs0r6$t){QvyB{pCN60A)^DrK27x}CxBzIN7Mw7*x{c~dcQ4&6L{UUvMdo-J^v?#DF?6kr=?{pw-(CzYCBmIqUJYuj$}1pjK&W}Z1FWQDLZKI`6y4?z&#`IEF5P{P@^eAoEd~>GbK?zE^%3l%64$#=}wUjWi4LQ7So7Vauw$uG;zpmZpXWwZ_^S^9hc!&w^GrY{z=OB-^-^Xm5ESX0f2RYW-1$zH|3j{_iQ`MJI$+Iz%qlY$K-8CJ^vi8K64jqtfaawMrORVyrr106nI2V<G1$by=8QsrkfjhmsNN#BtSlRm1ik2qF;lUVm2r26yu>^TEKzdfb`}5*$#LEB+#Y*(OQ7iklTs@68R&-F+<X<KilcOKEP!lX~GG{o>F7DOGkX9*Be$htSEWZZYEs`nAYLTHuh-hVHue&YYEw!u;SCdLXQSRaS|G`IywX;JdTPn@P+VRSO0MdyAT+yipw*mNMsAFZJ>R0#Xj#vr7`A3K_s3eixIk#LCBh^#PP}DsflWvbZv#OPG+nqj$}ap6JKMI;mDz*8mc#pqj;GyF<9`)IYVDO(qn9JMH{oP9e~xgz(9;MiiWJ3t2K5a_!B7?#ntixIMxff5KbvA<`=QmD4<bLI;g!tMK6RRRYunV9(}o~+Eyk%V0Dqw`{Yncg7}=`#FTzF|B4J0ItK^T#Nh(`s88DosYoU*PL;q%iq^?=*)AI>LOWM-3q1fC|B^G^6gICE$^u_l$Rws+lC;iHN4yFfXi`Q{44JZLL@}*RsZ)LleRCQNxU}6_u^~9RU%WlVC4CDRe%q0>v0IJQL`d#%57;mHpPMVGR90S6Y)92(2?ImbP@Qz?HP!+pgWT7c;#};W&_y2p1AcwU8nZq7Ep*`$E)#@NFp!Cx;s1P=FEx|BfgvF9ae)A@ym$c~(O-5FDvV)(?IrsmECMPElqt^LFTb{EP_Cf&wXxwgxO-uZ0yJQG6r4S<E|@7n@XM(HASvMb(I*|4D@_Ff(1umzZBh=Gq>qbLo#^N|OrK9F;`#OwbaWi3D9gosOJefNy2uR``YNr3x7OyLxN!_TG25LQ8D4P+lgu={2F<8=nJz1@>~~_P@5E#iVtO<ojZlf8X=Dmll{jMYlNX?AWs${bqv-nweC~pNRV`7o`skk~WTOlj+yUyKydpeQ(yD;bgnFHSs6;JXVh?-1o;M>wm?0qHBvlSI5YKQdxWWjd;lU6qSGv0~j9kyu;E-2<@}R^GidqplkKSHT4*-X>8cW<{%{jVx9DyOXYU^ufE^EZ#Ikt!1IjGO`K7gX{Ln#3XpEth9m68*5H*{S@hbn!<Fx9eEZwa28|DM~Mn<xAzUv<EUN`L0hcLt$EwE6jEpO#*&M!p^Bii6my4i(}NDfHE{f~2u&^Pz&t(VP@3`6AI|=@H3G5TKP@4eQwb&1{@iF6d?%_l1>z+|G150gFl@9HpkG&16t`nvd)o;m=F*`;_2v)cUK#O4};SMaGfCOZzqmFx4khB1gG1i}}<rlcLH~lrmeU_yk))sRJl64q$w(*&yI>t??7q=56Uf3S^M50jx)n${oN8VMtFU!1?%r<1~-bEWaiM=`3FxaE;+n#W3>Lc7*164Q1I{g1s{DVP)CyRo2Y_4>SX{Db%?|W#bKs0+A%IatH^sJwKqlsz4I{2~0E%f8MggxSxrvgMg(ok`^^@GRiM_7^(%HF;hJ#TPdbr9yy?0#-(vv<QJiUzHvJX6eQ`OTK<4B{5~Gt7;1}_#z`QLnYO#X*=Xow-k?;3_(J2w&eTtJSEgx7$f!HtV8J})EE+C1+7>i+1h!=R2CyGN&xyDd_KMhgNWJl+^vNZ!x;wD3&no6A;HP->H0&&WR%-*^lgdvs!>Yq**7|Og)@olEW~x=!T<sr#Sr{`;f2V@pJUs6doYrL+-jh1uh<sWfbNa1(R@6F%E{8mW8@f;?R(^s}5bKy>9o#*PP*K59-2Hd0UFxeBJ#Mx-7zwCcZd4Ddq(n^ZA3DvQ0#4X)ucDiy1J|4UcEE(wz?=4}MS>d(EVwGnxWZ_Epn3PHgaZ8AJQPzfqQse6s&vD9hh!^ROP?08XRbZ!+n8r$&i@!dTCIJ^sKdEyp(POBjhsYa1)z#5T4iVaA#B~jM8|4yR^4D`9t)T5s@$d~Cu<<VdYxMn<g6`P-kgxfNJ2DYFk!R^*mCs(I~(LO$6c87XrC&XERlHg>j>3j#i2{MppU`EySGON0d>A6OJOCK_Pf9Wxl2n!U3yHnF#J~nn|8T{y&ac6LRDpnf~0jqx~j&64*x?HVHd6JX;Y|mLM`j6P+rapA6E^NJ>9n|%;vGfNzbM2otaZtg6cms;P%i|3yfL(sb+h#CRiSasctXk8&K_i0DqYaVs%BdsxmetP7xO4PKtL&SRl!IwH&~TdIrH*3Dx#<YQ?5Is9+!vTCxg#kkufw8(e;T#_E*FXLjyG%F7+v6>rB=XHYzb{6^dv-n}J{#2k@u4hA11XPgT~;K*^P&&8}od>u32!qtad?-hX0mqdU{5lE=MU?-w8Cf4jkvTw*kE|7?gHpz@!K|3Y|-K(gG_dTW}q6kr{3I#d$`Kn|(M7|*Ta=-<j97bm*Ey6xHvV9%kl>N6u4S^a(azFz%*|&I1h177J>AC|%;%d}#(t!o?aq*3iLyh1#0OuuV+p5N0xrBfx@Gj09dcpI7$#%e7Clw0P8aZWT_vA#CssO`*3xD>O5y+Wz)c&yJ#Tlc}IHSf{@O2N$ppkjYO(-sY2Ll?F>X9Lswd70)iknc<fp70ZfFalMq{ks{lETT(WI;qyb;7{Shc667&*XAej<RBy5NLw^#Pf&Mywfb#OA!*hCWzGz%KQwW8!uzxE<ucVi)+hPvpE-OneP*1`qQncHqw9z=1;1QV{=Ewjjt8F)K@wkqEa-dhbYJJ`Y%=(lm`H(%9`c%R%dV<PL};qZ0$^%ed9rP^O}ytimZ0&HyKe!A<0k0!760MZDY*n$^nD2!~8q+nDs@A6(Z^#cYi~gw{SE*9Lw8LW59*^U+NcdWx${&jrj$qrig@C2&R?aDOyA$Q|52On9BqOoQj$hgiD(cf+GR~UPkf@G=enAR>S&%7dsbf21r?uB<K1H(>NTo*F}d=#v(_{7C1qOx+Bknjx?4W>9sLdT;Qz~r)W*Ic7d&JHz0AoDOVj<fz3vkx!=_1TfK4HVE{w5JLV0d?o&!Q7y#_likfzX&{xY)0tccSB|!tbSG(%^Tur1Mtf2WEd{5_WNOfk;#Vh-v;+dJR!<>X!_Ak5k5-Y&AeZS)?A}*n^Kygxpcx5+VHH8o9ZjVvr^?XQqB;T4BSpX{+)i;vemy<*$B^jM$fQFyN_-o^nppA@#Oai;cP+hG=4LrWKD7R-8_{#oWW*Dw8v@BW$&;k{mYyrUFL4)_wVFH3Xlr=+uJ4~v}d44<Gh;N4)*f=vrU$A0{yvZ2)hTd!{o7jflrPTuJA<kjrkA(vjn-CF{*1}u+5CIJ&;nwKnW*odgY6wrpQ!$FkXC@RN=y+gU;r{g({&a*J;K5MhvHw-`#$riJ#e<7E;7RRwA*R?@w7S8`M;7dQ9iq=i=4m$DHS<%>J%f4hc9}y)4Lf8Em53$T$<^e%aup%Krr4t|`)}mxM62OfpaCKr^(>*TssnDyKO3VzWD$n#xZEi#ATPqiUq%*jD@9kHNPJ{8ep)-Ls2h<$cM9~y!c>y<SmiERqr2vyudjEYBvLR|g)X@2oGX>lteI5DL*d6qWOd9rr8z8Au&*N9<5>MpcaI6$L|yw_VB6}XkeHuDXbs0Vs3CQcPv`}{JMfE&Gb@P7_qYNEMq%%=?X?MafXA#8%ap6$`%i$?nK+g7b!x~Oza{97Fv5v3fr&?$sA;Ra4NfqvzB(*{A8l5aHO?mOpIwF-EA>@~TJ}1+1)lbmseBm9(F7`qO2q0SYnq0NtWv+btj{@iQjcw3bFErSKdg*RB-IiSga-`1hW@iz`DeHn!mhmzFqL!!27(r5MDz~%5IWg40_%@QAMaWW<O{YKxevPfn6#QDOt&o4zN6RTs+1Al2#P<KL3oKf*-N^`WZt8P6nwWVvF@HLH5rPJw8m4%zFEf?Yn8jUOX>uo(vF4u^2z<K{Lk?=b-bAsoxbC5Qnj`ohlk;$ur#ln8aa>HTO<Sg14;<kvdG~v&IZ;jF&}iWqndNf*7^>XN*cGWf86fZ7c!2n<+?3yf>J>J0E=xD3pL{rSOYPaw(^Y{=BAHP%MD&qQ46`-CQ&nmRVK15UJ4hY20{f#i`D}*IOW!#0cv%7YKLZCYJBp-c8|lMmVl|?trfeeo@)IS6N{lJ=r;l>ZhwAGW_~e1a1m2hoxD5Okmss-pd-N4I#964m1+sCt_fz*in35}#Mc^$_KM*bOxJwP5UM($WM!rz^!|q*g*jv@=X(#uYGZmMPdbD~gN4c2VNz4ArFDHD6x%c}uG!;(RWMLF4(Q5j*MEL}uFzFL7Z|f?6@fn=7_bsfoaWF}{Lp3=b+qJxj94)*H77&(w;hd$x`O)t67fHJ+1&p;<Fcx^lA4l2*sT~07V|F|Aib&!vVqtRZuHxZg`)H=h~5Q@9<enEhUFSpsLaaP?OWmHP6qYRaP1FVR&0V$M3_dY^@4U01!GCp4E9Jw14dH)IQrD+ERqs58Py0N)IU#!qn{?_jFgQY7$;;;)!$+JB-b<CiYMJW&9a?EJ+g$lHgGeNJb+#pF862&0DX<^*S|CTZ-BpOY*(+{|4M@@QmOq#$BNkT>H{XtIBQVqqg$HAdd8QicLK>`9SWwdy*2ox0UXu#MH1$KrdAq-=xQ`s(kT%&CGT}>#{XuiaxbUyi|nOVT3O^ui#SCOA(wlpd!j~~eX3w=^t2z=9qOAvX3#kPN<}Q`gs-Z5o>6P&Whz}yz_4*E4PgqFM_Z!}6rAlEdl{a%`N9S(Tu_Vb`2)XN;+=2w9H!uVMn!-4&au#pgE3q6c1r10bN;m&=TuDOyXEJDU4IU86OYT#=*J@6?RzC0#K0;e8#6s<FC%ec_C=9)cf+Mt8Id0kkCc0KNYH!wiN<V_DRJ-R@I$iSa4@?g=j>GZy+ylyly3U7`q}orr6lZ^ZaOcnq6R$LtbMoSfM@E?=0&#Z(-N^7(s^+Ue<r4(=E##eBbQ|?A9xe?Y6e^Um&;c&Y9v+Ro{NmX`|9W_B)70MC^Elu;yr*oJjhBAzqLk!)u~jk@X91izDni0P6k8vU9q0As^>E+c)3npaoBh5j_l6w&`tAFFD}hn6PRf4@)|RbQQgbyhp2bTcX)ct?VF`(c<S;+YjEU*Ny=$(6tzJ7l@KyTzURYxioMTfbK5~U0189~#>oxio8rs&bbd??@Wl9Yl2pvCAHsW({%uVV@Gt=J$YgrGZY0GJQ}A~+#Dzuj?fxvHqF7P|a567dbTFT)CZW%-CBY(1<nUgg)pOf2>whD|Xg!_m)baR!$fQx$S1a!H$ITU5&o!l0>$*-1mZ0#<+&4>hYR~A980ZYPsYF*(<GEZ~83g&{D2sVh6~?|%Zp5m9lqZ}<QWmFi4mz#1ZzVLZA~ff-1KO`Bi?<pO7XG~1#_+EhBsD3Xq5RrKpF&OMYC-DAq8O8-BKc2~Voe8ZIe(0^y-5R&pmC-c9$+n*TGi8{XD9mW2I`czHdiOUsAg3^V!E`UFZyB@YXg{PAa(MO^2jo=z1<o6GTL!}?7*<LR4Pe^ldLBzN>@;T%h_mF8dyR-kZYuRvJe0nogjsKsky$4bUJlkaVU%y;q=lSaIfOxi7V%cW=A0~#lXvNfy5s=QHPb-OU?AHCLflx`*(V-Rl>&JBxHNo3SkNt<pLOVJ0l-p!1taJ6K#)|ZGAI%5K!WH1;`I?3%)6r21nY?umgR_PJE$?-IEl}UDdykC-``$z{#gNfnGZ)i*zIA-HOad`y39cLxXEbD&R=K%i?(7fqLApfDj^6X(D%!kU<+$q;FF6Maqbp&owSbCm(g($@Pbmqa+zYmA35E6cptdoc2vRP}qe4UZ<UYB>F&Hp;134JdFTtiUxej1d9cEESiQukn6;0?>4Gw0@T7!*3WdgH7#eOD2-;uQLx3`xbHl=RlX$>_S=b`R~!gPA^GNQQ1<SG=&Hy)g*~3@v#r9j7(NQr@QFZ&j8jZkov2;Mb^<UfUg0;BFS;@Q74Lvf<wn)YQXp+CF(qm|UE#@8nH%jPMs>!-c;Tp~uTFr_N(E_Fbj~<1?nL5PE<_|&{6a2l+VuVhE*U=^3Ne{exk5#l_y%v=^uxr+BETpG)CQhilYI0FHHmEbH^f{4=J&5OAd_<eSc^Y^dq`1u8GxX>1^|O^+veJD*>8_Tq)p|kx_J4z^(G-(?8~pAZj}@SIFt+so&cl(p#YAuPx8?<{G$}LpDcwaOf7^g1uA7#s=3i$Pu)>F796jz7kB>T-^x;YqOL=97KK}`-``)lfr11Ag0nt{ovtBC&Wj)P+Wl_~yPn6e&UY>r`B~dN{+b+Y*Pd5zlI!q$PR6W8MR5B2yFaU&%BJZ0QTpJ)Nz@6lxdi_?>qvAC;=vKTQ42uyAxqdo8gT+TUAjDQC`U;DTisp*ez`Yziqg**U-J5Ngva%nmILsM{hpp<WF>GMX*2^dLtRH7lHD5d>jx<z)rCH3_DJ^k=cBWJ^zT0$!XJE5%I?1Oybb`R#l{5nWo#eyC?{Y|bfi3kBN=qGMcY>^Ee~uXl7|`(l2o0kedI-sjkV{>-vGgn1^g(@cr^0sx?W8`QCw)~xsd;bFAJ10yZX-ehAFUqGVZ_ysWL>@NFL||vrki=-VIi((Or7C6}3cPt*XJwK8)^P>&HibRFR<se%}ZLz3$W=03xxXLJwl<vYZu7sxp?c*ri!RqLpfQbJ}i(F0k<Rf09}lmpPgF8AH1t=rFgVyEnAcj_#(ktIgl_VB4~ceelhc`cKc3WjWhEAf8tO$y{~~^X3XZ8*Rciuq(?7ZoXP}amLq$@tyO(<r1Q?oD$WlArf3qX(0F2rd-Q7So00zlt<ez)OXv1ZMiSbIC^?CPR<-{>k<75(P5l%fY#~HfcV$D06}(SYXjf%3;UJ7n`!@roi&yGdTAW5wzw~0&97Le1_@^vuA)`7$EzyKXslh^g=x$*TR%QVYd_G_A{Y)Jk{+lFa<-#)P>ZiSE9m;TM{aD2a+HmIWqRpdUe0`@u_?J(>Goi#lgTkt2t#|dPXUk0s1#fGYyfjG030|x9uG?70ck*(r14xIM4`q`h*5;d!Un;(7$}AD2vAWR#E3LRfstUOq)`FVKyibgrWP99z$9k|ER#RWth!#VmQ9(!%6)?h9;x^yBa94Wg0+hJnt+ww8wEgR%JfBD<J5up;opK|f8*IW_8<(<)vNxb-ZGnvO7qDmnrWE+s-9>)l6+V8T1@%jFV}ozf<ZfJ&-MS8V;nM}4Wj&QhE-6F*8|a`4V%`{*MhoHW+JX89c5YO6hBotJ=8Q@I%;;?T+D)>tAm{2Z(<(5rE*zcE9y7z%onv^1>I*eUmd$7a3boveB`b#wF!{<1unNkCAFTZnRoaz%-S}mhIb}%HJ*zjHQNkR`96hj@aGCu>&eE?jWp~4!A$dDX&At&Ha{iU4pvH>b-39%QxmYSf3H6(KsIuq^VLvNs=l#V5CVgYB{_Ggd3MxosEwdC%cM?&hK2R8h*?psb$p^`b$+Th1ZH-I-E-h2vV#z}pQk#7nb?5QBqRQc)L65saW=eo$2XJs6bU#8^hfLalI>3E5hf~-pt^CU&Cv#*#rfNW9E0hmgI55v;FpYgV(1%Ie{tY-9X4Esyjo4A%6hcmehh=^ak^;9RVLEMLAR_f)a1zPdu>3L&dyfuC~nD9Q+%zzI?;#T$~E=>aTOl?1eLKmg)AEA0-Q9^{+gXO0M5(vpLf0jYsZ>nAe6KE<Y=D6{wd^~cm(yWMFzT$Nk=BE3gY`9TBa2vt-JtN2`osVv&5tkXP3tNaW#cGueLSJcCiYnVMBhhAEfut$NIB1E_bZJ5r&0yuG0&@%PHMw403$g8jdFQ&<J2M-8ce1#}ABns04Nt@#P5x<*{Y1&n2Nj5qJc09$lToWkEOfHX<=qb3yCw1>Z^pfJjt<SRMCS=p|X+HE05p5nVn~=o5J7n!19s>WLG)!{~r)b)tbJ#m$S-Q3Z|c(%S8-73`p7m~J?`Olslls!rAs)3@z_D`#+1Ow;WPdfmg8mgKCg4@UPrqHV*nYLkf=I|u=AUIdp0sWaT)ESidUc@>Ry=sW|dh=S49P@W=qej~rn4`8VF#qF&T-}1I|@YgoeG9tq<0G(|S@@XE`W#P7ag>BgDuE}T(4m5%-k|W2jN$SNBFjtppl?qHffV(E!-2^v*$r4UunPwABnB*nzkG}F_JBjSzsDKpF8y+D>;Dh*nS3wFd)m3kb4M*7sNR-Kj!KksZ)u#Smb&I6Wg8C%stkKAj?GCQ`r;M?zL4J$K&|xO*VKA)(!~3XeM~crLH$UIa!D^T1k?n~zVbR%6gL<m7@PTpKfCDfy@ea`0I(eWX%_W)}#Kq+QcMxT7M#)LQf5tk8mSe2of<)jnjsgpmXSTcK4oy3VZg@y*!2O{{eVuJAbEE9>y7r66KJq;21Ds*oR9XgULj_#%UgD<ZD~1a5cQ6oV6z;jhWN%J37XA(l^|;5SWX+vDRo6do#5zO73Q?!>EFK`)_am&A6K*V0z)@2EO!5q1f>gIlY1X64K=o2>7-g8tHaK;q<IQOB6f#gN2D`(dX@tM2)U&SPKwdI`O#&u%WIoiKSZt3oW-N}7MJgOs-dq__+{Glc3-<SOC%~RvSQ(4Vr$%-tDVA-;YG-eS7&)*s(*gz|LHxlXpY@p0Tg9!EpAf>{_Y2i>e+921@!uGv=5WYQp|j5i))Cr$<GaAb*o_LR(<j*x1wl5Z_S^RrOqgnC4Ie~0Xl~<%Zow|og7s4`vqAG#;*Di^OL1g;g-Pv+Q=`~0&6S?RnSuyv?COh!gdQA8c5AV6k5OE>3(z|RD9M04TtFfu^37f*^WVE$!1EH=C#MhJ*5(niMb+ls{EeX|9#-cL=czeRJM7}%0t}zC1q?zAh?A6N&ToGj8nf3iRA9)jLSpX>XNmv&i6l0Ij|tY#w?gh{*Tyx~S&tn3(RB#vLLbA6Z?@9@T{H6Qr7+u|I(<SEFARj%Gt-_&O!#UWU}I*HM{B4TKB_MM<8G~jcP*mi89xM`%S-Bq%YPrR?IN<g3;P(>V)nfq=;uy=#vn7@;u6k8#`d{iiRsx1R|%Cc;DqURBaeGa9HxC31y?{?U5Yrij1!kyg!92^Ob9_>=LQIE^?2!C;^C1@GiY{kJ4o0)!7G77Il=wD#Q;osQEAXdBwwyRNp?B9BsP<QA|{+-B;jyq4?d*9WXM1;6^eJGKHkbu?42RQi!B%WwzTy2YjgU!ZDYO?SjB!WWRC}aY|=-E03xJT{2^xH8e{tf#Uxu%=hk<WZnt|99#!K0gudGQ+rz{QT<Y|vUu5{)69JNT$e*GxP_{I>MpG-SnrO9BG1SV7m+R~GEF0S!Yo4&3^9qTl`G<FXL#kCeV&>_VgN~6ouN$oXs}W=<7v$+PzOsAc=GE6p5f*^EFiUZGoP)q^*+N)(?DLALh>bvqT%Y~$Rge8x$yAYGdcK2mJD8S0Yg<UDTJ43WwN&!TkjW11CH#cHoGx(dvx1<r(zUL6?K<aD_5wOb3ae>?EQi-;@y~S^Mwl(smi^xuhMZ^LKFK;FD)KsZkre5Ly%jgj+e6QeRS4Td*UakM5zXHMLQODCHh0)&`HUJjiw#)yK=j-Xo%y_jEXjC*YIk4iDEhovAOO<L@vKu^=iugn^w)dE+{qpu&WJ7n+Id0t@~S79Qd`rQ%zcoenL}D{N~Y4@V1OulQcyLM^OP%FO5ohG``3jV@!;@i<jiQ>ufbeV$p-8TL)ea}9&3IXmw-1!V|sXB7n3>{(%&85zaBft*Bp2+A{iG|rI$hOOivtPnt+^UP~eZy%!M~)5~O`sz_^cVKdEqK)yLAL6P+W-;k+cF=E>b2V5Zt<pcH;79?$kyvw?)EvuFanrqL5(rT|k~(rI;3e4JV5rWQ&@1LpgGT0KzDbp3XX19Um0)wJDZzj8OeF;eLsu6?4Q$$ky4{X?Oy(wg7`hja<r3()0jK{=@~%}bfp98yo=5V+~pg8yMg-C$#vWKEli1lWm{+eDw>Vv%mKWyZHT&yHVGz6i+!v*0L!yXh(5p+x0=I(98YB3P{YgVuI*+e-_8@EwrxjX%)WIS}D)(G$|Oh8+@~?F@@BK-Z7Med7n7reUICF&lB&9O6LvmD|a((Fy>}=ISs}0~RsIae{3{5whzs7AgySjEZgPLKjgZ_fm&1KTF<$9i*~fvq5e7QOUaDm4ByJ8ye_>%#~Vzc1beXgFFK<^@qCdX9U03ffnf|*OTREiMtd4y}OCa>ckJ!5T%_j3IOy3AaoFo^5(Jv&~bHP&}<K#rI=ktPA%{26o4vk3EaCi485lbIqL*3f-z1uK?8F-c6;I2oE-TB5-?0A02!SV6?#rgcoQ%Nv|fk<<x?dY;TWJW7y?|;Uee6??nf?`V_h8><zmE6>5Say(ADtqAr;6)n5_z-0VDXgbn=peKPGahs7KOL=8y7U)Y*GDVl(%zGaTCEf91vflhjnWe`SlnB>AHutUP+zo~^Pnho2#53Tr6%RMmt=W@U4q2*C={u^#yW4G|D2x10zCXIb*{kHj8B6v2iLxpAYIZgE&z*mDjz?B|7vC6HL{U5bpjzB&KXFU$i7u$KN9{{t9p>a~soBYaQk`X^P}8b3w-V&#T)`^xt9SYTs3wCh~8AjCI}<bRJmry~sdng4K{XwIkj3?c4Z&C(*Ikgn!KEuo}Es<FhFBf32`!_!ks^!keo2vhCLwii5`26u+*4ye$THC^JTOGL7qsWx#^0?!flWyU@7_qScj&j^1J$HK)`N^+ja5p6tVGW$ALObF|p(bl+%;)$QgqNbBngbIG&@pzEXVx58re~x{8pg{Wd6=VzfKXHbx2EWv-?Yl}DDEDPL+6IaA8bO)_{FqF@r~11yG$|6piQ!8$*$e&FGX8>au#DZ*kdI^gj*}YD*!{gX5mIKJi5=6kRN;LNK!yF`cFOo)upD#7e?UiXf%#%Yy^5n?S)iBRzyrI5b=mPS@K$iS9~O+CFMt!H=45VG=9RhtP!q}TxAk-Ty!qQQIwoEXy&<y<e3B_DUu`%KahbZV`OPn8Box6F6L$Q71BV}W|NgP95>29aUqGCl8p92K2)yGdwD$I{U)-UEtIn`_!0m2*-!!-R4Yi?T;s(~25Pm~#SxmO+gFT4m7(z_%D0NpVJs|ddcoH0gF*lVSqd7<pIf=q)!85qVIFv>xGWmdbcIlf-3s4%Qax*tpJU27eRIWur7PgY9>I`~k>!HQDLnlx8I!DZAjfJeKZa7y<k5al7$4^J;7nxn8(mnR09QDZ2vELLtL>(LI$NT1eU^t~QvDDtA0&6EB*CgvlPtHc;Vo<ALS(>oWzgnjh<A#D_x>2&&>)FFI=?_%is8o1#?B_8WNQ?Omh5$5N_p*1+SygTo;^88Olr!ETUi~vd^Wqbac@8}cfB$eVtdk-`I**D5yE&goU4?Q!SArJF1g)yr9NeoAW?}4J<GHpt?pRW;WI9NNM^NrY3W>RJTmt}=J{Hi|yT<}k7-e*ah+PTJ^+Wm#H5z9`U=+9M0wB|Yv5VccFb3BfkH}iF>m~rk(6Y$W3KvJdOFDFae$OLr${0r;_fU8eesY|NWiT=&7on3a;7MYt6C-2Hr&EaL25cp*Muvb#y|kMAR)})F>>ee!X4yYfftUa>Fxz=yY&el|2zLlksrLgRdl_7zm@rb_v47#SMn8HinV9h7m}k;9(QfPDM16M5e}E|rAR7K#Ytf=^z!kg}7*hGD)P$mC4?Dij(%Bq8)4$E*2f+BomrcATwEzBVMQO);HcI74_M!{6!;~sNU413AnVL5b7BF{jdCWt=i}qwCg1#O#3=b;Xt0#-f+(PswvX2)|XuxXIQ89W-VW?33l%IVR0{b{1bB&Ty>q2|+fIUfrbudaOeMk(?Ct8^j{Ox-IGkxF?Ulf%ou%?`pcaOAYhRt{H2=^VNfH-H*)>9=aC~_S-+m2mV51K$_bG#c$BjchfA^iy|i~n#78Qafs<ZKHi?<R4Y?yChEuo1iSoV_LZvM)2qiX1=pIFD=y0`EsVzxvq_fijZ?$)nzq(&kttXsTYHKHMU9-3gL!Of&4E4&X6nzghFdIgr8-i-lGMSvV}X+*!0<cFyVDZ?Ozs*pJago(zIy8pS(rq6x6hYGS(QV%|dmThI{iD7Q=0PEJZb&}>AX5K4`D{<F!9JZ`>=cb#*_++G*qmB$2d4gnb37<6F+3nnx^41;D2H_FAEiL9_)yhJhhyc&*GMyNEx95(HXS<%fvo`)>5N(;s4Xq1MZ8R%gd+OadM?W&jNKeFN}^wpq=@a)k=_AwoZ!v@iK8fKDqnwY#JiH<lGT3Tg7GcRriD#0ZmG97RmWBLq*d4{X-!*|TI{=ad2%`l%|HBf_s9vJKce#~CqrBm3+fA?j*!F*lD37ib$?2|mwAf{*K@cP#bbWBO%EZu3T9pxW{@uA$A_OR+ip=@=w92D-!9+1Z3LckU&^+ymNIdm?BMo<J&Kl?V}A)@<vSa8S{ySu{N<iJ+AF8F~4ZxCwf3t!MH9~?wLMjRhuDicSC(T>|Kk=S|8j?xaFv}aGYhF&#!nd?tjl&P_j_Dbg0x>uL+s4>kuE1Py=6%GTb@L~>y6owvfvHN2jppSg$o;Zd66Qv0g*4uQ<#^eoHtNjVFG1-%?wOOq1FlL~BO@shg9BrGV#(P==xq~iNm<LKH$Oj3FxY##7z5f9XB`*>6N94B5Jt`_+C@CpHlk*^Os7B>yXe^6X!}oeEdx4%`o`l}|xDmb~jNhQyG5WFtO0(ER!sZ`H1<I*`sJx251punAGuXZTV^DeB8*!P^-{QU{M=C65%|~Jb+wr|2w}quFcFqQ^;0$mKsz8)fw<QmF0}Zzrh+nD<_}*1C2VvRI+%QO7&s>72PET3uXIRrZ1VamY3!kH*1-<Rm27#-R+mH?5#+Nac_{_+GiRv?3^3?HX7_JBgKRwl3G0?dy{tP1NT24K)jbBY+FLl=0<cp?4pt7&q2p`5~-vI_11jN|$IYR_g3F7>q6m>+dsRq`ta#<!~I#=Wy-CH0>;%9Ju)4Jzz*UY)!K<l~rlJ*9nCl7A=FmCs;%sKDktPK>X{OiqSp9d=OBSMM2Oz*!%eO>Hjx<58B|Iu0(ni9l(dUr&Ti@GihLk6(TTQ0OhS@*9zNk^&H^vj)hU;lRTpV})BW(Y#i!7-S`>HWps9K%NyqeRN><l&^xi=mz1Y-zZqh#n)kSS>;#G$Ap(oP+aaHPvp#7_k!(H_WX#VE4v8u)6kxT18j>!J&9(x`A<kzHxD@K-j0#4Mav&P&%2$QXIA;@AqKJ|BADqW6lo01l*%2pp`|wU-at=uywRkwii_SrNz3_yHp9>r28+!GZpwiiSuAVWEap$<#~_HoJ}Ga6mAWoUeVjbDA_)JT#^WdXEd0A;g-M}8tjkl_T|7hqy!^1_{g3VysZe#aNrd7?A3=paCFSIS!2zaW=ki26{gYdQPy9}^0=!EI(u^5?Au!AKA0Cy1_N5wFzRKY!v?sljFGK*ZI%rzgT|kLbZ}O;gmGe9T9R%sFYpI8MyiI3l$UJ*4#38La_c4BP>>eULu>TD|2FvKs3eC<#aI+hzRaW3FwZzI3?UiV!PWhZaD;6`O%(VXT6t+n;YNj%n6rr3GwlkSRX`$Hg6ejzM=P|e!bFGikthW^rEnAQddCZ6+q;qpD56yK&<}zMc$REca5VKIu}1R*O-MNmd_2nvqICuSrzF|7Rmw^%-*n|`4VPV6F5}`VrA_bJh?I(nG??Kc<@cg)tO(oXP#4J}#nY-!&v}!gic%ztLBwvwZADSeq6?hx5<{#h{abx5fy2t4z`@mK+<)9xi~XeUXaO2m`?);U-a*PpN2MxuRNkIwcjR3w<pN{5(FQ^yy`jP6;{6}XP)}&|he16_x9VnsxbF<AQK8Wjkx4oKtuckv7g`8hhY?>M?l`??L;487^7FKZ68$J}$Iv<OEqYMv4c!8+(j1xjh9|@$D8Qz#Q=@E7N>yzI0sK{j?p)_z9`OfTE!%;d04*X_8g76>V~>MV4C>-VMnOb6RucUA3%H8W7S&2^!oInKO3CVtA$%Wv+F(IFP!K($cKpy5kd1|5PW(aByZ@nn3IToyda)&)`LK4}pIS-!bO?m6Foh45^{KsFZi2I4ni;9uc75{{Eakp;MTQR3xLu-oUi)H)fw;o#{njphb>0t^?`2~e{Nz0@L28+h1Gnv6&HkkFkx>M4QJw;lj=x$%ab0r1^H4LkyZI*riU+cz#qur7hfmyLxyRa;sP%?QIJoi#Em3Fx>S&}F83Xn{IiHRD=x_>s2I}ggJ^-y&``@TRd)QV8HPFiA-i~nw_OSZaqh)AbU^;L`y(-*OF&8R;e6^s!cGa{Aw1L)Y@`1k`PiM$Zp!gHa`Yb@vry^sv{6Ce6`r}b2?1@q{KlQ{r?>Q>_c#B0lavc|>C{&YIb`qhrYjvws*q~wk>|dMI4kA|4^M-~U&lit9F^A3bO8Qc}B1Ux(A)?kc%8PyNz-Kr40wYYRr%`>}SC`X^fs?qTe*rlG9QGltJ!ZM2mVn3{IeFz0X$hL9xH;bnwRVZXi-^X_#a~L5i3#_ZOfUfR-pcXOT3yEe<U|j$D_sDxs#`S0?RLyNeQ?Vmd#mcpoZIm86Hn~W_<($NpeMK_KYAYAj7)?0Cv}ZZK7Y!>XBFV|$hG4BFWKCCss3xOIW~k`2Yk4R+@#@QWquW9uwfie_X!c#wo#x!?>8OpY^>f8oO@QVNty2X8xMQ4Ap7DCd){7?c8FU9jG(VC6zf+=*2?%o2QONk9P2i+MR{)v2BjYc2eYm=F0obgD<!?R<a~7LHLgO6V*zwYWH+C@DS1LxK!HzdT8&3rR3uj8+9OsG!98;sMk1@p)M%G!^%5v2^01ZliW&xjST1qKSHJAiAm(UGD#)>ejT>rNjN$ntEeF1u$(SC2S9@w3g;wzF2cb2Z-b%}vtv`W_-%YseWL!ljm$d8NfD#BN2mJJe!_Dw`cJMalR6DpZu1v9aJ#>Xa&Q!r7nu;EwpwR`+Qv61q&*4J6M+1tA3c|O{<>_0@><vUpZvPI>cDMv`7W&~ls`eMVSu<SsY|^#s9DuXh&Z~I=>Ls=!#gwh-DhxCJhbf{q;l84NYQIAt8;&A5prKK;2@kVO(0H{{?R@QEF$z%?p8D<L8J~qXm^TB`t_9NcC|#ioxG23AjKdIU0PUI-H17>8BnZenQV3iEe@o4u5l{ZPnpyhHALaEd;Cl20GMT_xnO;_>hg3AF!Dj8JaeW+k&J4mDwR9q%GZ=2qr?7ca-)h>#cJryP@m{vYZYL4_76(Ptp#$|$=IbdOm?Me|E4MS$)A+6TDz`_@3S+F+LqoK0n}H-v3R>JSJ&y-GHiy(ydl;4uV*CxOq1+K&VHRFMk-#iposFvN_{DYb+Kf(A9PEOmi3D$itc>)i<4ADLq5|WH)gJ(UMP>gW8Yc<k$2`&V!@U$VM9|QBl0%)8Q<Kk$hN?EqjBt_u?s!<E6;DlZk-ioD=edZW$#h1yiu(UfFCx>GTP!-96tIy!D}0C(fb%kqq$I&m<Dve&;Tcdr0pARD{`SWDmQD#wGRYWGxhMJp<iT<nKhV<fz?=?qNJ`bGt-^OBc)+K|sD`LEXzwk0rI{kzGrlIK0-PDy99}9anO=YnER?_~!VaorR%zVOa^Gr?HBL|0a$p)1Fv(3axK=)xi~C_<Gv#X!o0@bdiKKfZ8dVeS?@bg3sh7N?xaYe&^MA7M5W4ZHGPo$NSXe9CE-(_MpR$p8x%4)gYObN6JjK$DMCeOeb8u?mR-nq7$*wJ>r;r7Nfb<~kh7BKis*|5+v7ztKT#7}mSEnF#_MOlPbZ!1Y3;?2@9{I*t$5v;z;HwpnG}Fm{1*8TjXpG5$_Ch+G26t?l&7Kfs(VzX*b#F*RA{Y_xC>sxc5y!-pgFv1l0hUVV0i;hxDBVZF7gi0~Q9Y|DpCojE^;u#B4Lh6fk*)b+QdJLHOOmmW<C8-OhJjrX(yjPsi++f!V-0X9!1q3xph*>?U$eGDh@|#FKZh7oTPpBn>Oe?GR90DYdb{OaA|)Tsz6Ol3v=4T#G4h%FY9G)XA_dJt&&(8$cR0ED=hHCq-)49Df-)QC;sO`<5nwjPE8HZ%4G43<*5PX~oy9;CMgVMROMxI)ELeTW2);w>64C0q`l4HqW#)@}63~9Amak<oNTL6^rMe3`$5-veEKWu%;x?dlR~U8T_m_AagEaCnujT!S2b?px@i7uu_hQ^#=}x>ItI4SvSOm^=;!iiKkdI}j0CfRB>>2<ubVW}S%!Z-h{G$r<@Dj8D{FLC)=^$Lxmbd)O{A<i1G}e?fWZdNj8nbNTO^FT~?H^Z3?g@0Mt{rPnP;ra$Up{8y*d6z_`Fr+c_S+%ea7QrJ>>PHp%+`>BAIejxvcUer{ONBh_LdrSllMX(&kleAM3R;I@<L9VEelhOG9=+r^ES#$_r>_|GxlbBH~HFgRtrIXZ#+XjyywYE2+i%}?Cg7mDG|*}78*{VwR5z2(~<>pv7gU!pqV88)|c*YY^IQ)iBE!gBCrdNfFpaz>rQ6bL`q?gLxWQKdk)ip*yT?sDw}vcCcDI+Q*bSRD46=`oi6yNvy7M=@uz?2l6;K=C@Htfg2i9p2O{pA+Q!fD-@lMBqz-)X_bK-||K?{pEfNfxZR@`BU`fvIjg{g|J&ORw!W*kBk1kq~LU{6SN$ctEJ-$dfH@>fr-aEgJVikKfN9g4PM(KdTp&Xf(ksgqr9W=Pib)v=t?w=P1lhX9Y{d=2y$$}_u3Or*YBoa_e!26|>#qrT&8h0u*-`I)$%b!h;>bA6zX5svd>~LiX%9B+XzCPG6Pwgbn_)2cxGZIShadsgL!`}TqR-@M&EqF|)fF!23YrK_EaIY8pDycvFC{9iGtQ~kp`1x*RCk)xf49QZ0GggsWCIjGHV{VJAfy`3-N*uIc{kS`J{imbBKnds}qOzU1oB9$}3;0%S5fEtYP!J{GP(#R&)rq2sEmH_(5{xnLE}n8cE=I86asWTyRrJl<2;~f9jV08|;RT|F$d^H%3*48yHmoEU!a-L61Q<<%_*zIzQ`cj?VB<##@&lxVgHce@QTOp`(A?2LK=l$k?_Fe9*)eknMy4e`&4&p63|g|$IGv;MIOk0_3=%OiKRUN=Y3qch6(M?&Z=8DW2lQeBUe%)GA!a2&Ze_!|<U@TyL7phsf)FM;RLB0r<BR4WK?A9(hyzyo?y=lZSD3a?XqB74zxgzF(+V75@Eo|<PvqkJT&26Jh&3^!8v5rLAEcm!XP*U#`o`4AbvWXdl?t@J!nxJ9DMJgt`TjgN3<G#Ef)KFmiOEX=X!aD*Do*31tctd&R{M<&B69RBVd}_nwT!~SyiC-<=)p4fki*L$g*m7Rb5HVSobB->ZG#v$^(~I%Ai-07rD6YXwVe~!NsVWD$HNv>iF&+C-Ry@dL_B=zhx$h7TN+4aI6wh3aKy8N(2uwme&Np9CXP3U&vCaZ@8M>Fv@X9&#?D(vkK21u0ttlw5@qvgQsHZ68uHc4W&AIQhZ4@n1cL^!{01)ZX~@rq^YFYDG^gw->_Hkb!MC&JhXr*L*Sk$VvrCyMo#p=$<wN9Y-V*x_<1&>v(cA5dm3F;8*yv?~#h!ki={rA6*sJlMI`#Oln7_AS3hNwQ?3f#ai<@!#_M@by^IaGxk(L@wS(#3Zr_wZ$W|u}h6GMYt8&q5sslAtQ%3+wI{|+PN9>5Hd{Qa#kyOMNAd4AocW26qsmq=q7)C@JdpHN9HYNCesr0j`V05j)3X$VlB#o!cpo$~dh;-rkzUCK^5GteH^UK7D%oiJi5kP`#g0A6&`is>Ki$%XjqNfSz3b%a97gl=e~D*rd)cG0Il_)`TKARwZL9}8?`$drT9$5;)msz+TV5MZ?gSY?4V)|WNZ!g`wv=m8c$rlqhAXY3U&8XRtoW(XeZ#&A_tUDw4W$9iPtFkhd^4SG#`#25XribSwF2F%6&*xU|ux`Q(3kJ1YqjS{AcBRj>ej#%+JfA70OnSERc(>DW`e$1Rc*4NX7aRw*>!5)`C5kr&OqOW{THSC<*wTNcBszN;E`f%JYp?oxVzP5OKi{#kPAN*D89SsTpo^kvD@PVp9;;53;Vb!w-Y4Fh0#NYz5RF!)R1UwczWVfEPFS^Sk+lRr7hIh1ZnX4yD-%t1i0U=U6C!8&hi1fYJXB>Hb7RJ*E&(s>Nn!1f2EjUZU!>*7JB63KxMHH4h)}{Yu{+#$b(CLQ5G>k@9?k#peXNdglxd$#JO1C48-op8fescKL<0$Iccy<+e3AG(;15F3}VJJm@l0LG3NwAa|$Mquo;U{2p7rldp*Iv_W8KEbf@Cn-N^Ec5r8-U1t--&D)1q-`t?Z8XzLj)woGojt*@y$NTYFc(4LSQ>TDU472);}@PBHh38zy0e~zIbR!jAs8cq$7w^f9RjCs!@V3T_iQ|$Ez$bBD})<DTL*vE=k>1)W{tT*nMyzT-)kKSVY5dd~9tq=~0YR)J6|Bz5_FGQN{_#EC<YkXt2V*)uJ4sHeVyS09f`sfqZ?4Jt)yf1h{!4Hp9U>X5`5iqc`+C?1>q^(8+h77*dO)j5MxN<D{WZ;xF(#=8y;Wwo~z&Va&ZI+NYp>Q7zL?bG`()=?+53pJfSb_-+gQ36<;`JUBP2muC7-WhF2A+q8tiJc49Y#P5|{s8Qiu)*x_9tQ=gl1U*tJt~N7ux9GrnBoKk-yJa^7ZKbgk8MYdw4wPCd|3nMpoft;HB1(EUwZ0JIFksVv87K4i-uN>9_vTRrZI?br9o^rVZG=Ki&|~kn26g1b4qa{mw~z3LWUq%Dzyw%e%jp45@7+^oRC*J}OVjfOZaKGBEc;Pi6kno2XC=7K$*WUjtn=!PBTk@kb`9)ay&@nOokpbL5GAA%QiPv;cwVvKu$3nJ%BxcbrJg1ncS<RRe`|KCCg!jFdA)GeV(b06{;=p+IQ#6p6=CR*lYjI?sBgu3hvs?I$X=^HZBEqHgmgwqzGfqwxJ5VNk8(>Cw*D)k7KpH8Z7b475zg_&JjUk!*lOz4uEz>g6gtn}U7zMS@YLRVL993-5_HE&$`SdMR@8am&->HDCvBsuOS-rnJnp&|JBl2F*4Crxm_&rrv9^|<OC3j6m=$P3xCEV7YQrx->{xqRm-TN!m-3nH)zXto(1fFys(U&QSam0e0pNE9c_@iccqaEPiw-UYOo?!1^4djl*l#82B;l~f63{A&vMSIyh`c4(RyOBFxPDXq;P#>l!Ml}ZI3DwxY*2>;?)?YV>P-T03y&eLe>XTmiA9tV#_m;O6~^8oiAub)Yog`Bx$Pl-${L7Um0e8a*wW9Ef(-bl5NPAJQ=+@A?UP`IOnA{R?b&&mj_lgO;_!j%Bnqy&Y>m)*cQ4Z}>=w-kDsVig1(`;}RdfK849(N{JuL52?>Hz2-JE!^(*iZ7`QqaxP)7C>;*xBwIw++;EIz#v(-S$_i>OI%RN*c4{Z(hc=6$`K7~9WQX~UsuzjTs5{Dl6=&hS%_=ZW++c=|#&POb)x$ra%|;4qMr9rTXXZ%b1d2cJ2H5pmeWJT}X$G=Cm&*=bQsI=)^Fc=TP=6a7fv{*%~bx~QlG$5BAy<_7E?pM%^Bzm$KT`1|Z6hP9gS6VFRwmzZkyy%~|y-7%TWU-OjJ>I!R1PLK5n=Z@0}1vE8d8NC#sntSQqvoY#RIO^Alx#D+CrOlb5&MQmlE;sA}Ln+|nb=fvUtuOhrE^u`GICt8;OuVF!&44(+ZP57Z=}98+66azrf+rZ@z9?|My$Em2PuEZ*d9?$+S+<>goK`dN5J-JaIe6444oG}zBc~<;yhiy{&|oBcxYXjh%1pt9cmKx)EL4KtZpb0HMx%+yJIXCbI(hznLt5$G8y9#Mt!Qk`%%@wE%DJYhBhv}fMK#fNpro-q3uMaDq-ZjMRD?pJ-k`Up>yzOshDF$8;vW2ZJ%IsySV59~(ZYI+5J@*i&}Ws)&aVf_Wz&85(e8$v=v#`@3(mL4iqXjN%ZmDBWt!*Q_Pp)6u52`8p-#cIxRs|^w&n$un7R$0Sv};<Q$mB17)-P}NKJqgu`YiXC$e{7)jZx8dY2QZm&u6HR`K-r3?a*;3H(@(ct%8@(1RJsMvSsfu8krfN6Fx`{F7~_X(V<*Ct`&ncXMGp&XS5l6`@1A*@rsHXZm^ss(<W<(RL<1QZ=|W-_yvq;l+PI3|<VZ3c?5=H1HvUywD(<^5NtQOPrT3*m>ENih|#Qa~Ccg+aT8=ix4(|M>U<Sx5oiqZ8s3Y@bGCx=q$(`Q|(qOSoH)LF+`AWkZm(WJFj^w#n%z8eFKixF~(QAT8d)l778z#Ex_vLCpTT@p2w){(2<_;Z+pm!<Zb~<hF};!uoT&JLI({{NhX{*Jk0kGJxB$3UR_|pqtrZnXnhO>YzQ&=^vof?hRiZ#k}0K>l2D=_=NIhn?Ck8=!k;)$0fPZ(0k1?zl`W*rifQ2v%^oZSfyHQ3F#(NXXr2QeMpQ+W5D6fJMf5~0#6d#Zhrouzy>GU<<7J1*+t?0QbIJL+zyg~BU|>KGxYX}=Z2PX8I;-b4YjcbE?tI&k9c#MAcN_$V#uEZ1vwsnrHgE3PtxQ&SiLd;*kwYiuzH2`>cZ(Y?YpY}DZ(P?JdV5dS#n!xW*60->V#ApPm^?;&HbN;QyR3}fvNiX2jqzRjI``kscU`*Gu3<O3_3zg0XLYK-;V29%d@VZU^<ItNTXBEACbq_H&AZtaM>kH>!H1_q^8un`<-|mp9j9yFS`m{|+0lEqHAHsVjcxt%f8yh7swzA8&5izyoY>(oYgjNt2Z2ojo)1Xp^W3bOnT&3q-#O2GhyR<J%*(vFyfqy*cl+vXExTQJZr#;wE^XK6-qyciT<k0vHlSiGSl+3vslT)93DA0V*H)L!rEBflW@F1%cDmUO^yyf$Rb6sxtlX_}dBq(&=WfMR&1P0F5wW(+W~Yk(%{k3<naujEX`Lkx#{nRi$73I=mQshc-b)2MAvm7Tq+(j3s@SDw0M=M66BCr>QZ2ivIy9Pqs$x`?2?_RLH6>a8wZOn&uKoiGw6_Jvb?$ztalr%JrKzeI6}ne(Fmk%)#o`-x^S=?MjA>a^+=$vyqSC@}xM3l?z(WU!#{<$C5rUJ#Knep)goVA>vC-=&#q+3Y14L#TagIg{sR$qded4NWT&nE~HS-=%A(9E$fvVmkjTVV{RJlqq09=elZ)BR@N@0KWj11n@QZ<)uXL+&HX^A{vbXcfCM`9in4I!v70mQ+f8yp-0RSJyQtcltirVE&~(o?HyJx7(-3r(a^bND4wE|YFmolJ?-s!p^ta>7z&9;Fr@7A+Yn<{_p=S*V5L14*eG34sO>oh(liIRFTR0z?7=0D~m}&;wZn8m!BzIYE_G<5x5`IGsX-bQ1d9XvbwxU(Tm&-Z{UU_Ee4$tZZ#o1YM>oyb2K}TOC(!nrTC5)ivJL0Fy#$-e_-?b$$)!h!W~<UK9oz*f{v$l@!*JFnab-!HCMrNeD5A5=uy1LtH3e;14UirVv3ua*RSU#{j~Mu(*{P6&AMHigF^-o!n8?dBqAJN>p3}6A=?2o(={k$ij+e-sSmt^azC?kIzIBk@{U<m{fppqGiMzwlg95-?c)8h=$(z;`!KR{tP$;OK8QLx;%lCs~!7ixMEQiz_39n$v{yyP#_?v5KSYfq(1xdJN!n>T<6YnTiqKcdOH1V-pMYtc~!M_A6qNCxAO^5bE@s$Ju|me*VYji(Y0HqOIB^_h^?!XyY}B~Em1vrUtKDzxBNvpci+wJoEg&r*Ci!I=i1u1SHJyPU30Sg)vWvN+j8fUb3qRA-?gP%-`&*Il9S~ys2Q5fKyRBFSs^Dfim?VNY?(nN0WO(l`CLS7JrfS&V3@p+(2ziRsaCaMOkNhs3&ojWswf9mm60Gbl`Ip}L^3(6GM_iGk6fFk8qU6IuNAt}HKA11H+-92WzH8TTUB>$a<=5u&|ZfWM<lu+@djgpV!5DLEgP2Ay>X7VVbnm*Tdo_6^Ehn91;mn)q6HM9s1zFNLnJB@GOf&Fq$NUvKqMjp1NyKCLUeRc9~J{B1hHTV*J$boDxt}ECg6Nn70Jct0^=JaS)33SvT%VGU>S{t2gKf#6&q1+l~O><#A^)K>;fZY)7pODN1q3X#>IOpE1;F{v6MBv3<i7mnAaiE3DGDzvnS%?8K<$e?5C$veJt`lP{_%GS(q1nc_$~KlH1nVjTifybq;V$rdeEy$dV~*$u^vnCweCyKg+my7cSI^YQ>wmOw7e%xx5t0g9?e~kyM$vSowIoER$vCvrYmdkqAUxrS|tLW|h{659N!ZHfv-;vf-2{ilQhA1Ox{~#k>)pMf#XXq>xgN%cz8x`LQAr03Z<%B-2m;7#I!-i1KhSoJB#9D)IxwLW&d%&}7so9gIUTV;qsjD1!h20Kfo100aPZ8RfyLA`e3LfZpXS=Db`Rg3HLQ4(g8rea}ZIL$mDfL);)7NU8eXRrji1cHxb2p!yX2O{Omuu3HcNpk{$5)l%NXHrvj+3cSHtAwp-tKjQrO$*i<tp!N5<?@vxd^$>w@aD!fH!&pYTiwariqvT!RfFLMul+@`yUp2AeAA0YBIo$#+U!syI9VtlXj>KqmR1nh`m4vy7`qOQVS4F@*HLz08_mcVv_q^#zajs=8ZgZKmLP%7oD`~;(Vr7#-uAK!aSgGR#NDaUM!&l^{Kef018l*dF6oLJrTTcp%5wy=X49`ZHbB2sY=Dedq*e`~3OXI_%vJ+G=J<yKgRuaL@Z1dHYV)?ak$Q`1)Mj?FCsvP?}T8Dk9Ev~Je*o!y^>K4~+Pn_6P81!c6_JQR-vcmmFq9W<)Y9g!rv`Tuh#4AkhLuRQ>>Ps<{sOA5X(`WB;c4~}EdfQ&Xhy>J~)j~Hace0Y+p~QrwM!`xZK$i+pFe8C>FTB>v=s#HO8`GllRzMY)ggOSz!;?hq!Av4w3ym%%ig-pDrAAoan1^hbzU>7sd6iATs+Fv9u6nf$&4WVL5b46NT>oor6}Ay%-lxc{-@#ESI*qOu<Q?U$73Sm#_q!J?6t1<RO5M%+bN|8)o5hhzSRY)htI}J?CA3)g%4=bDCWe_4=o0>o)r0WdU!b27vGV;Cd6a1W0sv9l2*tU<x27?M*Ji}F5}xG6VE{)&{Rn+<`#F{%QV70V$v;agh9r}9pqhDDCq9mRF;6pawnSE~Zs$~k1!)yld%%veO0`hS(kuJ&z3#;HvgqXoFdsH<gcNTj9LPZ7m=%biv?2QZO<`VZlP9}?Ak2dp?+XaG36ODgHKtI0Vz}~T8Maz83Ug7^Kz3u0)CNJtPG@BAPm(7C+Y80cBmm&qtsHK>csH8Sroa+2z{-p~;M?r)G=B+?=X_Ga^bgNQ^ty{8jspBq3MvXokp+ST*>z3Jwu?`V7u3X?zzfPQ-9TWhK7!tbCfce9B4}DflKvf83q+%Y6yGa-z%R7hBrQjJuFq=T7}g@BgmO(h!@LSqMu{ZOtx6*nFvJUZ@pH6EaJVn;)t;IvZf&)AkQTK!n3AOQS$$ZS4}!-uiBr*08`w4>Ke)e^V=47bKto-i0(6)VF}}duz*c3HwSaWYkBYk&g4M0LO%dqToeV_03g0a@(-NfU2^2ix#-av5OJJ$(@4E<i%$#!30@^sPC}X-n_Q(}6>@a}fNZ?(p&;U{fe@zqos^mjLDwX_jJWhaW<P`ANDS+K$;L}?prcV*&m`Zu{gq6#PfNF0^+gFcJYBk(14+qWPbTIe9dMFYnBUuOpx0F)_=&`w~3;#Q-hP>EI&te1d+SgS0F0uRfIhNyJv$yfgI)l%HmZBJ}PO%1sFTMiN@EiA+%wL{%@r@JR^^6>N;JmmINkjR=sKmIj(A+)|N>pO8^vM?TG1`%pc-VslErkfcdL}W}{XVr$6^G<1rufn4n1sw;Fw#aG2JW^dz(?MuP0)RTsXAxYE#$wz3Y-vMm-&6PUWi|FiOp4VRxF5CZP2%mq@LKwKdl26YYbyH;~#EVib3visWj{T1J%-cE`l#$VgD^N-iDAm*f}EX!S0`LZ7YUaWTe!2@?y=XVTVdHBqbAb<fvQ>qJ@yZ_2v%@xj`!XkF5RmQ*5=uQ=GpdXuM5())}W+$b4l7(i!^lLt%MnU*hbhxhp4vdUk8FRivGiO2jZKOLC$<Lr4H+RXX?~PP`cfS=r*TmnTzcnhy^~Q<B*lZ|(+}6?fs4Rx%s>Cb2B39micy2tLBc^oSBi^D|C<!4Q&3RVfvC5tTJ3lyL4Ri5@K+j%J(yG1%##qiP{UdRlJ)rIFw@w;J7U^6azRaLDoWM-abY*mUVvGJ-LVsJ`@DORJ%+e)`su+Ub1cTwZIQ=qx3_&MY5sh_qtlfHsNW1aTP!`;OOR!#`rj%OKr>i0jntA+K0Tw7TSO;kUN^FCyD;`>ImmJ;CLMXy6*?MqsY8UNta^F`qoVc4jg^VG2d|{v$(nZIKS<z`2<VaU>}SLlGDXBy}46SJy~9UdJFqg*|@umWJ74Ho<U~vEj>1jc$9EAswK4_l@cZ&XwuR<WCOJ;Gt9tpbIJIT(uG<{>7|i4Q!Y`a2=(g#Ub$t(ww-+z(-zVn)+?UW?y1A#)NczvNU7X_ndjaU-S&yHGjV#5mceQX*NTSBmuP;lzb9bQmFA%Ax;d3yV00|Fs%zxk~nD)!oc0g^Cuq#HT1bSwZQ$81|PJV&UG4TF($Co+gyHZE$NozzQ_(dv3@op(vX|7Nra9K9Gi3BEnm=L+UngLtjrQYKc*Ux`pmDJL#^jsQQIZsTg(AeEocIEuTVd}z6G|0%bgnfWH%9~pb==%C+n5VGdCw|#yqeI8qGWp7xfD)=aP7PH*LXS@Jj)LQ*^8z1AS8_@K9qZAR_mwX!de4IkduAY1^3>B_(svbRt&jB)Ypn76?dlI0V}{-l)sxN;AWj!Z<iCnLvPUVhS601brJiJm{6!2(rtQByJEf(!##VHiX;>8t*Rn$YH3*@{v7@-%W<iETOjL=ANp2d^@9Pl)?e|mp<pl{b<HcnV8Yd9U9RMs(bft3oLMBL%CC7u%g~QY&&00zt<Jhx?C9%C25u$co@<mq`Jg-SBJlY<E8USWk6z~CjCuh9*BT}zM~L(OfTGBt#13)n^!M8mU1oDa>D<|gNHSfP!=x9j0+(jmQID&HUu1`QctpScouGoB7ervNXfTHc$o$LxlIULK4F7LGV>J~rtzh}Nbc`N&y<gDN9K-O3`u`!fQ*YCrBxk*w-aCfYSKp32-=Ph27celD*Lnvi=zd9qX@ijydY4op2&~)Fdwjp^f63=>I=-l9GW}+aT4<5srwf-+{bopiW2D(f5|KIF)7Dyixs8)L1;=Rxg5;mKdjps8!N_HGLPb1;O8L0;2Lij2Wu3Up-jxHwC-T~px8n-7N<(fXFJs(DUWsER$s`kM4@fX&1L1n%d+$ox5`GDbdeoANobquQOQb+-Za8x8I@Gv-6#uaoEG9dOu@J&kO?t10l%@MA^yKv#E)3m#2o&ytw1^&*GU?Z17bk<da}l0PEvw~zHC4w=2+({5d%M%_W+pq6Kfy6OlDD}WWyV_H5is>(BTjelHc4qy$Jb*L=WiMWZ`2t5Zx17xc5bI5)h<>NzM{S!oy+<@Aj2eFKmFQvr{p<*F~swhT6$(S2pN8Afq<N$e>%h+`!WtAt`1bh#`|ethXnPD2j{71nob6@KGTG=m`Haq=38Nh@N0b3`{)Tz_1?AZZGrI>`2q>QqHvo!7kj)OYx%11fmK!>Dd|P1WoWZrJ(aHvTEBq<t4t!c{uVtam3X6=)W!JjzMs5pd@%w+;u+~!jcSqHL;uNk64NleQU!eKs6V_;F6*W3CL?oJL?5me&aCrIN4~ZYC^Ho^9U!*HQ+ZI_Rm^TEpO(=VE%vHfP135f()~31_K2^uf@Hy97yt+C*$x)9KeX^_05o%%tS25y;bPF%duF_fb?-3A7$E|xpg`5C?vvHeN_qH#vl=*7|;igri{5`Xm(Amv<71rQK|JY5Et77>tDt(%2m2X+pAvlOklsvgr{YIY!_=TFC<f%fjH9dxb`gFY1kj`PNM83%r3+;fRF*qFqG8)Eq=g`?~Q!UWiR~RiYvWrRnE7OI*-U$oZ%=-lMt0j-(!F*T7vBb7VQtrrF5axWR_IgN+QrGIeHxgYfr*yHU%qKw~uj^gC9z59XSgnaXfP-jTx00FS<P|ngz>8t&G&Xu01XE>E%7`#uY1mGWSC@fVHhb_8dY~Y!)d#>1ie6jTbPmUFv~Z%5pfgqUQ?f7F+*M8vf*M2oR7>(eH3fuQkzkm@GvSj#nHv-fa$Ed*1R9je35E;y;B}$6W9#n4{#V;@BhEI4~JcbS>4=lAARnz1i$Ravk;n)URUMp2J*XGc~yA-uPn$n+G~?2?jVAKMX>^Azq0&;9Dnrt^y3+Ee%q`V#Vx?sn{OC)*=iYOz=b%#SaUU2ScI}STQM}Gy~KL-RA~V;2_-rj(@^5-hgoM@l!>Jz|Ca@x#L2)JItWjJx_@dLjzu_HV-6VnDCwywS2^ZS)T$n9-(ARXlesiEebXrek$Wcgts0LL|N11M7Sq<d#jBC68~PKY~PpsY8Y$IdR}e#-=m73$4%nu!U)31S0A#tzH>;drJ<dTqcKjwD<EEP?EdN5*$`5l3R8<aL{tPRmb64DKm!OdnWI;M4$<e}xgL6A5i4yQ;Yi8=e>$Y2rATx(P`C?uCN1LH>=`S}%U3t>o5~MTEOf7hWwnE4hTH{M>;#FI=v<Yo^U?RaEC9j^#7u%oP36K3n&`t(WaJ83O+Yp@l8Xy=%!2`(ogw2u6XBf{7f9xcwpSgZJ_MgJ8RF+X+&aSh_t9wjPd`|n6tH)yfrCv(9iR`Z-MUEt@YTt0k1Wjr>0|h9XU)RvdM&JetSi0-sC0Ii9JY%{1@0DTq-Q84xG2y%&{Io8r7)SaBW-q+og$r|-YbhlEG8^n&={_OD#m<860odAApYouwZ^u+<XgXoH~@E5bbt+n2X9^zutV$s^LiCKQ#+TF8Vys~6bf52vO_Zaz34Pz_F~^pEZ))XTY&(ZhCOR}Ko9OQ+4l<YAPo0dn}2)(%S2wNY6U9Kg2j=m9`70#Hhc}$<+I}-*F(c8gbmmMlYK)ev3y}t{)_UF^MRu8{uZiaQnX?((z-nfz^~OG{s6qCxC0GyWV3P=G%s$K0va3zyl_ADW@8k|=mpb5Gt~+W-O3JN|1w}x;B(J`UB+rG7{iWIE0UH#BHN)U1pR%4s;)J<uVnJISf9e)APJ_aJ1@AMSqRWWP}$(MHAslyd>MtFxm(;e5yy}BHhopB!E>SF$nEMms4wsZfI?oKT~|32Ntc$0!Oh!k8}#O)x#z_$LFTTVpn^EpF6|v+)M}Gh?yXGXfqXC@Vv8)0l8f}fP{#8N;2>)z#=u<A5*P#Nn)VS=%04aF>c)bemKdZX#DGD_ygG3AqpK15<8`a&To^m2fGa}TrJJ`6cn)72C)df3uBtdOT9#w;T5@i6l_I)|@v`|8OY6*hx~M){sZ9%W37~bbeb)zUn%#0{EL9Pb*^Vti(13sz$Prx;D+{zud4*fS9F&8iqdj3_jQ)z&<PJU@TBp^l(1J#gGv(kMb~dhJ(lHfDoGNW44@-$a1b`<~`z9n%la6u#azmq?Nl%4?F6dtT5@Jawh~}*m&6FssYDkGzzBWI0c^G5Ca>VXloQihe7xhXmQ>_;?m?1-^QCsgcAsA1qXTdBF>_Q)w*xTqw&+DY3SFO`eIQRU6Z_v1)u;nHoit#M&vhXl6pEE>iFKS;_jKcDpC|pS<I!iho32J4aTNpY@rmamyROPJz!nXUyy6a)hNK9(vRqX$(tjX&uN<_tCZ7t|j{ie2Se&nx2?fFny;xByu&EcQ}Hk4-n9I6CLau#snPM}tt8uSSD15ir~<UGPbVE>Eyb;nHea&2Dp^D#QTHGgFc-DBz;KHYuag`Wmv8vy#-WSJo<S-^Ne|DG?=1VWc|?Hq}%HeLY5yL$_DX{{ks`P_WONMi~d&Z5}Qb@6>y4ZSy1B)s5ObDB%_nZM{Ubo(Ao*S`A$?#E?j=Iguy*2sq(M?iRaJ`oRz8cJFa6+kTcG2pEWPC<j1Srs(2C>fS6Z9Pp-sReg5UBJ|2K#PMA+wfv@eQD`30WZe<kH`Q+pgPtIT8=RW7|GVC5=Xg}_`WJcDk-+-AU%{BD#52j4)ag?7q6JpBt@Za5Jc<F*;g@Fjl{RPd0Od=4KG5JtZStpLvy7qLd;1KW9fUAZPd<*nBHXqN8IU2NIR5W8K5gp3e)~I8Z|(HEZe)v^xbyamNfW0IS|pIvnMFBy(DZfAjQ)VDNA7H_P%HU1^m^4_*vLPM5jVfwAAqo>e~0%<Us6O#a<vjMWH7t?dAwKf4byBMwn<T!$vGgqvK*6Hz`97r-C<?<Ak~&_Q^@yJgo5lqfh96l6mxpPCw)phCv>po4i2XI!U7*bq)eciTo5CLILgdo&yk1v^)SILp>KnO{p+|e2>n_C~WBR5owZFl|L^=h7oY)CDC#_bc$94f=pkgf)K&X3KM5=>x+aDQSC{9`zo?WovOz@2TaUL0w}&f_zvv7&84>h&7+%}SL`@k`vczc_X=R9oNL$kee^DdHZFp`6Xk)B`%n4iB<VipS)*z4fQUrY%7`SsEH_MluHOVy@z0`t>La`O#)oaR`%a7;j^^1;5#t904+jy)_{&DaQR<;++yjgbg>55(U8^9-BIOt&0!v-sk_Wy(n6cU$5^*BY%43tlF!};M@Sw#iVUAw~`J!Q@P@%xkAc124!k&NzA)$1v@l<0XcYKN6BVw7a_f%4f{pctd!tH@}Ph|$Pe)<XV$cmljeE)hdyvB?KmmiQ>QBZB51%hJ_g^K1y*hkokDmJ>K8=yxoqwZETpelFpayw9sGIYC+HJuRyPhdwpN$1&jk(x>X-{HWyp!C}vE6DsYA?<k^S%qU|3rd+RIn)E=fGSrnZA{(N$~ekiD(p)X54zj_1Jv`!;F=-cYag`qVeHRyz1R;;Z<AWsL>eRhxXe>hx11~!e|sa=XBKJ-paY3tWfFp{Ne4`Qtg1r~U9pgw9Nj~<`z+n$uc<ib3~}obAy}8xfmie{<6a;W<laFSjj^s2lcgzgT;i;Y6KHZ-A^qbdIV3`Pz+z6LWAJ$71(ca{Qf%rXIcUrrdFO-HaJu5+(-a(XA5I?*8vc-)no{9kjrJdHuMSc9D$EwFPGv2%51<q1LU@LK%_j;1B0rL-sm+^_UVxsFic3(YKS%=x?Y>w}?M32Kfo9JOYhE~A$HB4YyroWSS3w-L1dNcp#sV5+ber>nWdE;{K)IfZ`S0PW_I;N{#X-mKX{*?}$--1M!ueiPd(ok{)HuJd@c*xM^ka_mg)YVwL-GOBC!ZxlZCH2QrgNkci1g-BeWJ0%IVpcro&r+_cd0C@Pr5-HMk{$P66$eL%m@W8zLjBgvI-C4N30~X;<}N>9ii%S67@UsrVd$87FZL(=n`?3NwG1RRyH;wS-?oUl%i8c_@@I_Tf{Z98J%n|OV?L<v*x!*K~=bwo{Tsw@^6z12yRu{KnMs>CN`uo^A;B(@-_auxJxiKgh8hda2aFutM}BVxhHk)P(}tz;W&qmF*fiykid;5#S)2>Y??z;0IhgAbwb|ONSu{`#``cZ-j7m)xgee0L8fBBayaKR^~pc}+)k=F(Y8$<J8n0#FVOfw7+X;Pd)!oqtFHgUg`EQlOx`uL&@O!1_=}*3`|u_!z%B&27hYaNQu1Iy+<^Pb8`Nsc@Q1t6a`VC>z2f~hu$~_vu<oEvGp}FH-9X2eXKM;J5&8Un9nxYQrcyCBQvrwai*TGV?98AmBVOk#S#s@J{Ap%-TN@V-PmW^)<zp-z!A&6VwtNG8?U$wn15-kV?nqQtZ-K!`R$W~N?QB9GH1*1lC~8A?+Fd8)7E21K2Se7ek@BUGhXm%#M~fMlZp@m-<Eo`1F{6M#ppDL03NVLP(H1<t&kO=_6yew?KIDjzTpZs2q)XB8uwJ1@H4%dnafL0r?QY*Yv4*cP8*FR-JDw-D(t-c5tX@z!G!E<uRipw9NcIFK>%4{1R`}4QAcRCiN2lA$S>2$hE)+w_RW7qygiv8<04`wCSq$>PxN?~fWbPxE5?lM{Yu@o+cw{2KlmT32V1va53+0GyUv-Iv7>L2=21k)?Bl9mtOgUS)c}W*tzfLEvlPSZV61-c&3H7YN%#q-Yk0?I86Eqe*NHwNx!x;-b__@vXq}JS9NHkO6ktF6Q(})YPBfH!w{2#+xttT3s*jo;+jv#F>M(mZgOU!IbNdza~aldX<MJePYU5*;>?ZxLZnGf|_ijdO>Xt|$DBU_fm^c6#Tv+TE+z_z$Ua^bfIrqxn>!CB7JXKLd<8g4`_1^(wzH1uU@i=HBv29!bn0F%jZ>cdScU1i}z!E8dD;@GmLG&I)djd;~WxRsF~8^4%eA|oG6->XacrQpann_S=W<EZ1B^wJXTrEK0vbo_&}LS)#CYZ+xFNK^CmF(vqjyttCi=*M!ZaS^67G=H|#kCA6Q<9Gi*c2bbh#;-@0S2);i`e5H8ioj|!wq%;r)zw``Oksw*)au54m&RGrwnNkGR57uZuaSD)cR)dWav+!-uf|ijnU!hn1EmEYQoVyNyn@Y^A!*o8cg9cs1VWnV1Y{5q(eoz(o#OBzN>1t7lI7w|+kASukEWO0+h2uSq?)3R4UOAew~?GYvjl=0#Q`sW^xM=%f`I6&0~87k9n9knswF@3i4|mayCJjlDH2<DkTh7xr;CO&hcmL2vpGu#A?fSS(4~CNQ$fXG8%me^#GMLx?r|LaL)yRZG5QF>+&SITS^dq3?1V<{du8$9608L(v;*a(KV*Bl3Hn+*loGMFR=w&s`3qTfi2--dVs5~35^$U6fl_CnIe@5RL~y0*WAy!amENZT9m_Xqj{4u9et~^55IVZP<){KI#hHTcq+IbVXQ#TzxG*I(srfpfy%7+MZ3Tqb0I<Vun!d!9T{%{O2eUp%OJr-%=NZ6GbXXtg(aE5yGy&TOz>#%!4A@F^_E7K{Y@~o)$%7FBf(4b`G@s{%8Q5-WtD`qz8&tsM_072DG?11Kdt~>fpoOIKaTplZ$%4}JeBR@!imUZ@p2Iqdx@dvk@X~jQs~l8YPZzOKSUVZ?6<7Q}s+bzEgp^NjClPVGR8J(+NXwR{XAHf1l0aV|l%Ssz2t>y*p$q^0PPuhJzDZ#ekQ*eL>7J&oVuJ6{ZP3}$f3jidTI?(r>nj8eX!L$ee?kUO6zJ$X7*Y*Q0#yl9k7ePbvG7u`(Pk=>&*V{~d2ERHFn1m9jGC8>6^ozrm7uv!1n5c~$A1E@kYnV+-sxEJyZfC)ir+JD5qQ$2{&(ek0X#da8@w#03Rj~E(gT%<F|Dza1Tr<Hf(09W^R>C9F?^C-nO=CCOl0ZqEf-zIWV<|NQWFr=h#-#l#&P;Mv(1_+cMzn*+hXNX$ewHU<!BwUPY5e-;Bsj*{|-$%LbZh7!0QO;6my%em_y<IK>mVuuE9-WKgXr~+Kl?%-eVkf-|wR$YNh}-Ox(7<hmV)7S6qSndwTd__Dgztx}|2$+*ooiqEK(-Oc?N<63>FK4?HIaMFigj%dz1s)*}>r$tBhCsZ))SXjp-hQbsUYKo}GoO{G4vl+V?-0zR$}Jq&r9=RBhZaM(egdN^a`by;%t#O8hm)wOb}$){smV*#w`^ZfWx+v9OMPRd<3fB#E=qARpVCx%^?IZSYjQ^tDBlKe1^+OwlOQ7uB<;5#o_;g%lIPYIi>W^I%99>YSgzd7Z8C`~Gfcpa8?`9WrLkIXZ?*nu^ig<E2Vxt`R=tU&pt*u!hZ#A9B<A~70`W8Hw5K4BEtom|z~ab}&+*G0buCMoZKID+*Las-<{W{3FPGxlKXv~wf-s*gTF!y@Iu`h+{sk`8&dz{vW<@6v$S^An$os8FrpGW~gqIv>1qLAGW+O1Fy(XVA^X&ojPf4-c>T#p5vhHBbht?o6^ER07wWyz*}@I1dE=OK}dZ@o*Aafo;e8d3XORIfX&e3DRVt(5|;DyBeMpW_&hlN3*JvRs{4?x%8^{U{$zFtpanYB?xzkN>1mNSeK}b`hoR79PV^61CPL{meTc){p>B~gmigd7VECUAs?eD*EFWtcLD)7GLato75fJC-W-PZ`Ii{653+6NzhVLkgufkdINyt*f(~05uO1>>E<p6gRThnj6%hChfT&+aWL9@schBW7kmkL>_fxfjFRx`gVWbdryM>>et^^F&L_|ft59?#{E<I=U_+V0J*o36X2s`{Bg}JyZJP9gA=ucv!0Q8Y#^anG!VtT206U4_w=v$JGDh3a^{aGiwcgQJZj+~_YBhCopGZgvqn&gGXVQT8n6s#qSbHHe5|9Cll_C<OcBs<n;2G)I(qb<MrD(l7%N<Me@RVx*-UzEv@sl-eq{}Y2DN&9u*$Lpy`ObU4^@ktBI#5Ni<3a3U(PgymG2w<;~{rg@(ums!0BnGKrZcXyDlgco4q3l{1szbmw3eu=#2yWPp;X#>z^OL+4AUdeYQfCAX#347{W+y#T{-#oyjYtmcJF^>SglBoJF8T2KWXsumiIY89Dr45n!}8*2{PxBqWs7z*yz~4-d=OEmB;m)yODvjy%2-^lD$DH`=-)p84{RSmv?r~zqU}iJx;=Z;=eAipVZ#Pi{X|)>Hx8Y)oO@Iyk;py#bupwW+!w8W`fz1?5RHBNO>nmuK$k-B(Wrt%6SpbPR9CI~y@nFPX{xArxi!dL(Z_M%`iuf;BRG4!HG)?VP~yT6=?^PszHWz7WdPXC-hiUCGm~CgWAdku*Y&A}IyX^*&M)Q)>xavBxB%~bmCB3c!tl`W)KW%HZ=1@UYB2ivX>id_sGfCip{B{N!G3R=tCIdY9^>OQLQEFm`+x~3EQBnP#}qBcF97f`7lh<vCb*AeC`d)dO!<u7jTazss7acO`<%#a*NN<Am6s&EHBd2G4(bPbb+sdpd~!KvR8&IO5`z*lG9lB5&blo;<#w_-RzgUw4`Hcs-K};Y;0d!MXIVvY4et*{Yb_9uWsALyDVnXxx>)%<uC&=ia6Qm(DiK^0+}QaG`EI3Q)|E!{J+zr3JF%i4y1cj!Fev`D@bz;r&KfVoTps`~_m~C0m>xdiwkp({QWLZpVwOHS3$tIX25h2&?uniCC@9(?zzm4j*83IfcO+74o1ari*+mI8hxi`MFemCaM*4Katreu!5h*;a{Rjv}J-uH(eSfqEHP5S7S|p7d^8D)dKbe*knVYg}Jh!coq_pBb=w?Do74)(-5l2hCv$|NNyXk%jilcBdnRL6+Fn4e43xiLUy)_1eB@G1?J|L=RP9gTt6C;DZwd{~E&{P|X?7~q~ZEQ=(j#uGsyy3^xcSAB&{}=y-H7|RS7NFLPs0xa~6LgHJZ~k2>AXBB+Yo^LRXDSD^&s0F26VNXP&bW783vEO2mrBvXT_qlSgH<^d<L^iO*#zi7O_MWq_sS4k{_@>2aU-julya?F%+7bdh3H+h@NPA{!)L}iC*sz3J74Rwe*97x%KiB0CErp*9{m+D-RV&cq-vkcyV<9`zD4qBK)ga3i1aIEpCis(dkEZ?Da8VG4Ra_|$!~|{M9Xwr5_38s;=55Nb$++k1iu{jqRj-je%_-BmaWh-1Xwgg&i?S&NX`T-I+}W2d1;!Fvg8Xjj<{?#0*i;1UrMt)YFFB*{+Qducm!`|QSCWb$BsWrcoOJ?ZaaFA^Mk7Z;rqP;sz6r*-9_C~phI4uX;G%ErYD+>9QZ1yp(d@Pt&strcwM-}!y7dF6Do3_&m#prt(sm~7fSdj6(rD0?FKjupJ+in+#IApa*f>BGRz%Hrc~6Rkp8V@^ZhiE??-&-FL;o(PZ}31A<DG|5ysGSeeJOTuhJpIy8%|h+}Ywy0b$;Tib;k_T+F=w#{EP@5XK;NS@AgVS+eO@xfNaNlE%-VRPu-er;qdkh@45K&aBW!2|4(DDLdeeL9eK5zRN9^(m?YU&N#NL7Ax}Cy~Md4lAwQUtA7~iTf+oMfzw2bz=&}}Hohpx9FmM5b%^Ev^{zd<;Iq6?%whS=yxZ>X?aUW()%`v<%TGoZCqZa>?W>8Oj^wb;W8Bwosfvm&+_$P{+Wp&^wu7T%9HVY$9kvaja{F7?!WnNfczHXW-TCRRDN9BXiPSx2#47dxO8?Pz8h|*ToVF47=VeN>94px&eK~Mm*iMB%c@{`ln^N%9cwQu{45ZH8HIC|pWs^6NK<Oc(%!7#eNb-RX&|$9J*Y9Xfb9t10E(8<NXAC4v%sTc7hCZ(`?x`V7;A-m!7|NI18;J={1lF)#%AH{~OtQuTpL0>Mg5c$3moN~rhII6-5Xu#cud61*`25AMfC?J>F0UfXbB{J_8ElZ}TYZCFCG~=o&GONv+>b&kY=w9v<IH}tc1>MCa;7XR=LcyP6}NC00>^FUnW#TjnKfbxT9J0<Cj{D+Llq!gZZga!oE<QcaU%7R2QPVuv!P;AH8F^43B=j>@oMaUD5+6Gi9ey!E>ZL2EKqA<6yq3H7q@MB{U*+YP#utLuhXU_wi#Nz8Y$mwFoTNEq>qh^Oz<V9_wJFFpz#afyenBekLNz^KyryN<$|>S8^f&WT6R^`^fRO7032EZ(oZ%XW0R*8ee7pb#sEGEQmJ2vUVB>^lq+K3C1F32$C(Kg5Z?delZ!vijbak^0LdWFR0s`4;}#~OOV~$FH$^)Ri2TUA;J-^{CEi~3qm=1$aW?IvJ0ID+B8IF;5m;&_Nf@w8LV8vfBm+BBMiM&iD2eCy{(#p8DfE!b$kaZ;2l8BU=@}9^f8D-Xr<pRK-mZfY^st()PAT~@MPZY5@nuzH#55zHhx#4Wd$7F7<MPI2KR>=dqgX5`<{y5f#?nb8YZQsUUSr>nzEcq2)B=TTe;0^(bvLKdeDNm+NsG#pkv>DV{1%@OeP6FY-vrW@@Gc*(sYub(JhZ-539qNPoq*78_hscKU2!<1Iq5O}KGQVs)0n4~X(H3HtX1eE1<Q=xeYJ!ILe$!o5`3T$MrLbrj8(v!EW}XGUYlukJC>$yvRA`w7>;_6AfL7s<DRrXbXpo@Ly1XL$r=pS#1$M|2M+;$x+a>q*$smPh{rnk)7TS0k2(JuKblj?aT}VGjv>lLs$}r3tOTYqkmB|<vz5exC1eMTwe+%I{j(FYoxzFPR2n`fpJlc03RCZ*Zs(a#BI?*CAy|h64yv19N0ut26~ctiO<>WD+jUe&GuS9;#+Q%BOGQ$R9fKoksF*~A#)Q=dPNwe{X#6QLTax{x*j-$(m?}}GKQL%34PyXZBsaO`Z)sUtb^gN24b{FhFRUS$v9HZ*k6M@Bcvl3hRs;$%tv5x`Os2REKmZG4291_7K%rsPUJZ_aX9Z5>l8rEf{s8%m-obeE<LgfDc6IOf)ZkkTtjO-}osr+2gt|YHrtpHRnVP8rQUj6$T?2e&q>Ce$bTORkhfQx_$UCa2lp=a`!8+Sd`QqCdq5Fo@d;CaalvcjyFu5>d2;*BGX>`kHWyJ`)JGa)wMa502EKqWVZVJ)0B7M#xQ5V^+5d9eYwK}OjsTyY&@u|q8ZRy_5jueUfHyK#xro67|eWc#n`bG``ONy~;64EXPDUedB*3z9RUU8-k86(TMzNqzs?-l$2g=6Ojp}*<SRd)xciw|1$X-8<~lMn5Kt|M*4@7|qeZ3g>$NL3XS{2X(pYw%4+S+}MCs1H&-U2=E{r$-A$92rWcg~r|*8Vu(wA&Z6LJp|Rp+H9nGxkzrqZG^7*n$RZccsH8{OMXd(QX88c7oJcil1})~Nh~4sB2SmdCwYeo=hyz~SYzmNwww$prS>NrA)PmsB*WMImV0`bI&`7Ab2Go_iI)zhq$p)<8LtbkQL3JL(O4cFrEw%KGLQ!!F&!Q1tgA168|qR%$m|d}bk~cXl@T==)Kd)=bPP}9bH5w{>y}o(U2wBL(y2O~>e_y@e2Z+DYpXKv=&Ii?^zFWciDVtsU$^rwR44?YwbbWN>GMVJO5e0``lQjlww(T=tgk`~sr`3L=lfSG<<}^yoD@F$Ae0q)Xo4;$eEZeww3sr&=?~hEbUv4|PBuob)nT0SQ3}yy!jiS5?7BoyV@>GZJDGe#X5z};yGDZOUZ~gYEnOxP3pb=;qOZ%MC@p2Qush$p6BHzLAH8Ot4^r>LgL+VtGN!J~Wmyzt>24Ll(Krhm7V7AbZb$SRZ=-%c8zBK@f`Dlwb&ax8PwR_t!v46I2jeHLH?PMfFhRF02&fwpfd?!MK+}8~nxf%~%^lnFj+Twi(W=xH;eT#XJuOYInqg`cuMdl6u`n>T0(g=rm#{ywzHrLRlYLkp8kUDW9*-0~9y#IkutoQO?b&ZND*olUr1bH6I`RGcRllIcfg}EdEUgR&HRUyHobhHZhXbg~y_p8y2$KddC<_&#iRQ8H1`7`Ca$pz*1}Jbfkf_6@m)}3%)~*oz^{R2!&Z6ltwUD2snGcVKjK{=8%j{|y-;M~LOcv0S115>%CX)q5yKZu^5TT<Gj3hwD_tYdQ1%dZG9pNmR3GGw_SOg%@1hWm-5yMEsu%#L6NF8>LXJ{Zv`;vj*{A;?jcN^?&xL8I8tD}mohG!vMC&CwB{2(5jveN5f()(!bRZv9W!S_F*bkn(CEyf6to4FjB%-tl7?P_pt7D>#T4vQ-&s43xB=tz)oCkgbC^p|Br1;{xRK^WeK(1M5NyPzNXYD7Pq;?fE%6DsX$?YhivF<YScxf$-Pb2}TI?S?oRM;44Kq$@gVh!y&yx8{30p=|1@!D6@^tuaA?FS-+QoDN0j!$E=v3qWqj!h-of?rCQD0flA;1nOjbKAr4Be=dA>RdhNTMdf-nUCFROpG|u%7v!mYuIrBB1G2c%M&vd)(|P~5N<Q4!tLww>P5b1FlCRH41+D6Gxy+ulw}kWyg5Y0}HvGa@7z~1CrCrN&i7-}&njqq#s%w2PRb_oL6{f;2&?SPP-Z{j@xGKIt5E%S!HN$Fi;f4MS?HA_#eEf_5xg0|m!KeDC_+akmbHNkcvyD^)LrEZsW{bt*!Bn1p5Mk<?AVO8oBORBA0#*7`X;0-wpbzGO2PXXh`t$`|EDd(!K=;jCLr(|;$K$ya2V&2<*p%PiZ2PL%y0B=gaD#Bls<BXXQ%@a&SGy*tG|=^cV&+CN4;5y2QG>xAkB2>vM$zSri;KT5>blNy>waL@eaGTx98Ht5&Now>s59aHxUVA<ZbcSq%jH<CYtS@}irB+C73H#wosPtu_un*Q7q<CO9jhb1>QL6j92e5Ny7_TD37r;^xEBNILiON*)$!m#2S~amC<@mDk8nDF#~@+mx*LfDLI5&VgpwXta;H~gEkZx8_TJDPtFOD<K!r#kkj2#&Ad8K3sW8SGyBh1bs;e<GU~nyu3xg2ps+h7mtPYDcEqWrdz?dUQuu;|5G4Ww}T%QZm(aKzhK@}=YOi&etyKNg+_xivtj#!|NvqZeYrI4xGlClm9XQ`1wE2C2@<*OWzFAkP3+N$%ehe2&|HR#hG701G2>bi;(dJ<M>a6uCdDhdsrV~mTV#i1^?)XfW(@$dJyLW7=Y&=eX-Z#k8vnVOl(n=wzm)tTG<XvXDERyP0+2BUz&a<O;PwftH;PASqU-+jX{Zb;<Hg7JXy*0gM-+cY@mw2n5P{@zH(etDOU%SG~csgRe9KjGbcuFiO&3=r7Ty*nMgJVO=U<5JyOXYAP~eSnFl4bBBdnwlL(yZkVkwsquNfHeI2E~5^ibK7$|IUmK&w=UWWDScVxtPo-s53t65>Ce539<lfh>BVw-nUD43qJgj?b%(c7PH#Px+^e+IPHtc1kSnP0FH(y_d_Q42Bvk4b9EmCE|2vpr6#6=|J$-C);Q{0I>huifKG<aIknd`Z?;qOe|2oc2Ydxo>nhVN<|1(PW>s5c1Mv#cudD3RlgVtqz`u?G1@DcWVy5k%Kd;D|#{ZGH0)x~Ybhl#V+;&4uikGh1;r4YTnrTs@Wu#d8%zWP*dHVbBT7d_KJ#IMq6d_%8zbn4Z?3OAYy4NZic4t@j&-Gy~}+j^ob6jy6VnMemp>8nU8?=X1?Jw`~Qobc^G{G1bO9VV1Ikq#6|fl)$PiIn*0!>1Jp=>Q>#&`~=O>RL8EK?MqYLp-F@p>735g%$8c-FvT-nAyDs3FJ~B6oiIF5P%Shn_(1&Vc5-xs9bz7a2ThPal|hf<hf`!bU`Rw#*s-^#S~Ky7C<h?<Q#>D<H8c+H1{${7z~f0uU2_a9d&v?9*|0uaG*enFI6W%`;#144u(TQ3n*YiL*c*$Bn^tRU|N6y9|;*Kzym2VO_LOgFRh(3%4nx_TBm(+Ml0icZl8SXXtWn3!Up4{53BWm`zHMA@#V#Y(kHdFM)~z0YBm`SXMJ#5JE6n+el1`$l?V|e7AA1|-bz`atTsyPAFH&s#^>_=lhwvqpIh6L1vq`yNo!^zX=g!E3{iZ^@6~Y47^Fw5H=nXDHrBg(J^A*zJAINC5WTiTG<!E->X5fw-315m&L7v}=Dw^)SrRJ3Fts%hz{EkiArc%k3}Y~VuKTGdhEMgGnBWI#R=WdKB#GNV2O`h`3Q&Mb`MOFtuju^pXQV9n7iYYLFUn|E=`hqGFk?UTEnbIl(uLuL_Jr;<6xNIt^$z269A<L7>&c_M=kVy$DUt0zlt4Qx$8T#ZwJ-U9irf0$$4|HZvE*7k&X>fBq;}FjC$?7D)E{(!Z+3(~>wERFl-5qFLw&CC0EM*SQ27d_T$6$tjP_!6&7ypKkdV@jb<(f0-z!h@XiG?O=ovMz`q9O4I2?y@n2QP0r@!Pq2lL?bJv<5h??;<P=`3T7WP~r_^(-!Sw2{NHSmg6}>Q&C$Y0Hy9;h#`a{>gf;<u8|~u{xCYVOPm+yMC3?Qg4p^;`R2cBO3PSr(xU9R=T8(fngmZwuQ^1`b*9pk@lXJ!Qp(xQeqNXEa8RDZ>`3{-;aUr;E(>K&Q^~X7|vue8A(Dx*J?*-HBEaMuc5MTgF8pUgTbw_ycih8E_!`AmvfQkx1_EjnwVk^j+DvFi*qh^k<z~i!)nGgUXP~4C;7^|M(AbI9j3#CCH2V*mK2PCv*^L|@Xq%|6DT|)1UKZtvGMgsmmn>ty$}!!BqAh~mVkgT=?4oWB!Hkm;$TkrsEl?_NaYJf_-KSr#`tx*4Tb2mF5#RtQfRBB(%n|tKkd)=X<u!yzySmpXMA%~f9Td9l=Us0l|HX;UCuh+)*1aPgw?|NQ@)3@LTTaC7cGnuezpIxQfZ&0)kd#Q;f(*PrIA|t8zy0`aYMLb%V^0({JRL=sEp)ZY0GRGbM8h3h0CtSWiEPGv+1rZaL^JD4iHg9BMiz~>v2O~L<7mQd?GeK9iT&$k#@cBW*F|l*w`eMkIh+p1J7zx88#NLx5~pq;!xJ>N5Ki#MLPUBnR*OJ@$M8D7#*U}pFUaPbaMLJ=-fd<vpQ5H50oV-YEg<}c_S26-HZ)OcUOvo1rmt|{XhZ<-2g%|!Mr_h%iHlbyct-3duYQj8$C@R*F{h12@OM3)_wVUTu33;T?&!d`uk|&8l$bC;E(}sNEEVtqkAiG`+_5_6TWoTPD$Uan{x~RiF&{$na@c|FR#|ALoSAq_KQ^mlhWAj?@=xw1-dU}iozT&{hD~mRU|gJ>&sL7Rgp|7Z+ccn`7y#z8Bqfo3``oXaq<?*_&#D4%~^j!7~zc4119hjMaqx;mOkz2J?UZnWmzWSEUQ?FWvVj_!;zRKu09j(*&-cX+4b;8n4)m(bMIaX^znf1r5NNofFL0Op@IVBMt~p@Y7B<rhA`%}=197skY<n#V+#z1Qg9_i61xcG!Wv^_bdUv;1rZA-xC!&8Jw3Vpcs8n`dk?>PiZr1uB+iD5F-*L<ArGSqDJJPoZ_soIq&X2C+5@}{0kC|iG+4PU8UX+Rparu)02~|=Nd)p}I2K8wIM0+HB!WrON)QFqP$d`<@f3tIlrhR6;s^`?fnYQU0GQ=u?@>!J4jSL;W(Un9<^oRgO|WE-%&F!v*DQsU#6o2bP4ZWAAC94krS9WXEJnw&3zT<*==j`|yMiUWYgDv*&afusVmT4^s1M$}&V^Qx9<a6=C;)MN?o>`XAo(~(Bj}reo5o42YWJ=KVliLwHeK9P!2e^6Lpn6&gwx5z<OB44AxeLM2h<c9LY^uo)C4o{l1t<R)Ig_Xq9dwlXwSP&<!F!HApj~YrGf!v>P~}-1o|6%g&fv#Dr=JuL~^+LaPojaQ`lCY7q0>Zstz@|f5U|Oa|USOt8={uii56UChhS*<zc%FN;|t$th`e_bmbV|L>Rt^iu4?V$)c^<?^z0N>Nzm?ZvLBl(o6O1RWKAjZW1{u8^CdqqT~{~n}I@0Cc*5snkgtw;vybqV$m20q|{=_;gaXVUZNTd0i*bJRrRtGFL1-#lf*4nCdmkuE>Ivq`8EMh)JNlqH9ZuKwk`y8{vEg-%RwF#V9UqK9RVwcyt_2koE$P7WER4zQfhYz<Yr_z6%2bib8W3_I$RMG$2TSeyssx^4D^CorRQxt=&>fyu?4Z`<L)M}BlGgQR;na%+`|sFH$p|KA{~XKpxOIN0_C&|he+D@fw^CG@;{H6(G9HvAuMzTKWj+@3A%Xue@g;ht73I?rf3$Zglox?Y>G@D!Z4(k%slq|k2h|L(!|V9#fd4HAfvhVTondH>XwC=>fH~mM#5Dr)?&;=p-a^p4H<G8VP)>^tlTPG^>iZ9J-t!S9QQe_UjOOLyPpU;+rC`RTaMM#+vzn)@wZKN^a_&u(R}nuDrMJYu0%w{eEzCI0m+H?k&0GQnK4TnO5>P6+Jk!jUJoLu<f_+agv1S|y?=+0v{%-J#c7itsaGQ{GT}a4J4()6P5>C4=i5BS*<|zd<czOIsx1JUkiYf)cb@lN$>eAyaSbUZ-*My{j<Cb-c#!IZ(E}gCAn@?<@6aYZmxcbB+KK`X>@BY7CW^XjrFH{WnajyN&A{cq1BQVMU`-sAsiskBzco`e6Y(IQ9dP>@k-?$mV?Y@-sIEO~qLvDWXGq0`3M$o0*R}2b1}mk5r~ArCNaZPxvni`}8_{?#T3Qxg&~P>49djw|`{Vw`Z+>frK`3w%3y;-<I|)XXn^|STD1oI^JuRKG<9*Mf*S+2{780I;#iWXE5`*g3I1qGm>}OODn&iyx_B%^i&MXD>Ne5)LfchZe=ZxgrA1ayu`_l&U2P0ZI2VwrVm{EJ`<qut<cOlrhbp@BhEh<cmZvNoN8fmeWc_uUs3eiuuLm6<{a}vHzSTRkX#(eB!ra}>g`V`T&^*G;UT$&R0$1g7PKVrUZFThBEwLs`wHq~&DPtcoQjZ;d5>5%M$2gH%uJtcD1eVYEiSw&@dAedbSL%gIIIuKioR=V!H8z)SrAZ4!cz~6=q{&FilRv0MgZ;tlRZ@@HwX3lV<?u+k?nX+D7Kjo#dBGOx#B0bCUM<Np*4r{W<g`$l-ryFfV4<gj5yPtL(yss~&;9l_fPUmqwt+FtH@c4dNUhrGq(bhA(gZ~;w`0iFB_^)^B8MKXcYl<8e>UUKiRIb*@QOxMJkqlCHVPH5<h8V6uE$~1T45;edy>D94!A%_PsR<<4mlZlc#-H<YwhcIv!O^v8YnfHeo<eXh1G$6IO(-Y>X#DT00fX;RI?%{-2+Jt18C03Yn8B5I3(zn$^gf(nVDL!aDBc{`9=K2hBlKDVA?QfRk!4M3jYu(Y(IzkoEY<hQfW^WxVQW)IU`Z2#QoQ_Y=?uC#%P^{c70Lc+)ddwuNwXRl-qAglL@vGI_c<`iGf&pr{1>3){ZH-p|4y&hp;(8dF1WAvi+gZP69Ca8M2ia}P10#7HbYGIS5U<5{7MLM6}WzEQa9ASWO#1_?)8k^q_nxT=X2w!&lRCI^}e(Dw^}l{_4zRn3tXWa^}k4=61WS60GUez)9J&{i=MY)M#j%2bIjt%p#mG0igZ+;$iaW`DRzK4`0AHpsc{Gpbq>i*hj24p=O3<84oK5J&<-vhK^MP9IlXSo)EZ$VaI>}pTO-RN(mCfw<rGf2H=-|LZP10)QN{Xn`EnCp*AA%miK4_OxdW~#3=Sa?+?4Bcs|q6v$bH0V&UK26y(#n<SV~QfC-Y7%>3-hC^NrBvDXLkmcKy~w*o%}x-D{?YN_55tZzqN)A?D*NVmV$C^cQ6%&Yuqr@`&zxDQ>6d8QszpCLZDX#XU^fvR*A`*CltI_YM-fuh)#ZN(o8r9|*OUrYCYugbKn-q3C1S`!G{{-Gi*o(>=wP;T1y<@NO}RR+pKD7FCS>JfL-VLrgl-bEV!IB*x<qpmgNFqnw>mF}aHOM)883jibA3;G+2KnS*=$9p4(<2=z@mo<&CR;u+1tJ=l$+k}Ao9zQQhi6Vhj@1Nso)##}@@t>ULox2fZWa{Yk|PoZBcH*^sF3}42SOAdQjW8B<I8Bl*__dlf@PBf5wLKZyQ;6Ur!e5k2t(u?Gt;z@w4V{ql^BCcGKy7anuVMLDBB}1Da12r8P`h^b|&`+8eIhLo1eN(|DZ>=yQEKzTylB?>?eD>`zw0!cKb~RV8o!W7;ewV;tsCG<ZQ#KhZ4YbPd#P9fyyy0Yvbsr~?;juCJgOYyY%02J@Fi&>1HlgG(Mk5SCO7Bw(kgIN@a+S8T;8)VdgIbvwkJ%gy3w_BmWq1qP%E|dzzWtR0Zu)aKxmqUL;EPwrLR^p-%|j4TYAIw|MP8=SSu*+Kh<>JWQx1Hx_}J2hbRt@qF6#Ly+s6-Gxo6AKoJflaH$Lccf&CyS=ZeT$?r>wjMb}s$1|gYn;Xfun$bC_h3mByL??tEh`1(Md>fB?q_JH*KJz}$#SHQAJSQ4d4P&l5W`Bd?0l)xjQz&4Qp<;9WqQ&QOO7LUSA!F=N|Teyy&1qjHI4;^~g9EK^&Kac=mq;iWilpHuPu3q)P7akJ0Bpd_1+kY@LT}-`#i0~bMb?=Bdm+Xyly^i-xD5#7OQ5B?!duM+gMr23_g|Kf<UmJnTlD@dYef1_aB?HX_tcJ&%zEjGjQQgfcy)(c-Ih&Mza;p9g<viqJjt3(H6*~e#Q_6St>*`=ZR0-pk@Zgt4YNj%nSiv?9aiC`D9@jSZOyVfhppu$?4)PFEYP{qNVP)dEPzzG6+7Q<c<lX#K#6nqIEzA5kf4&FTpM&%`K?Jmn={P7~#=0T68o}A_KcM7AQPmHnn>557+LH!9#}Fe}x3tU{j{0APIFjfqVeFYpjQG#A9PuEQ3-uX=EFX905Wv7^mUm0}A}8yAZ!zH{0t%gUtWQ^+JB7599wgpv6uf6-+$Xg7j9vS^5RzW|)l#&&#{*<FP?X(kzF5q9H=t5dGI??6eZDXB$1J_G9G>PI4na*9K@ch3!%MrAH>^2_?xgwfS?Miz^x<t<;0!9OoJ^aTtxMe35_;StZfUb9dv?jKUd}@SH7A|B>q}$nQ3aM=sdn9*`7$gM{f5c?a>VX>O>kov*SOsR@0DfQ=XCs|F#)W<4aqr9Nke2cOM87ak58!96QtP1Dpfy;K_8UPpOo$((F#JqFj~v++2Jk}dJ`dXfd;@Ect@O;BJWd6HE`N5fdC6xQaN}}uzdbB`lz@_lTSLOXDJ8{tfGo68mNVK*Fsr>n}8GyN>qX9iKlBMUH~YPdaGp$=-B!~ppoDaGGw=&)ikIsvY~QyLe)RG=i_TF*OYV1y<{a*655(N(Jd|9L*I)reS50T3vV_K8kx@Y+U5=mSx!d3$(c5hne|>*|2cl)h8czMh~e9g1iKP>o92ZAnS6#Vf@i670^<2m`x#_^Sup51VE6(d3MvY{SMqg8|NEFj_a5v*mk9rZTUL`~kaF#|FN@@(qvmh&?KREV+)$vPS``W;t38s!P}uZdcGUlPhd_0}^mUdtUO756*69~zMM;lj_SR_&W!P&koqZ|KGj3S73MHupv%s|Wx*K6n3Nl$SwGPu6w1k1kYGr6KTZ;Kk?#C{C^-o|B!X_t=czeo0KEFH`aJK-rSB<tni+rc>6mMz(x5ohE$DGMZSKl|+nXJs{izDn2-ft#gT~zaQ^KPCFP&h<cE?q&?*ywIIK%Jmp*oi@sUCvz(XbMX8#a_^}`n~JVe?-VIJAKSA{?_MAFwO_&*763qfdb%l=TqWX?(Cz?4rF@0^>4LWm8Jz6)@89gl)J@rR>jn;{YHvr`q=j1M;Wp3WTr`eU{jwUC_MBdj6=gcap;b03G2dkwz>?C@h43)YrRi5ywMNhaGitZ3)|j&gPD!}7tHIEo8hgU1x?lPXZC-rg&RBSkMuHptVgqkYvRJFgDgEk(Q<+(a6kiHGmW&0L-*IEZzFUQrn*K0HF)n))`O7fvL0oP)NX=LX<vh9(3Ty61CH>aP#{THg&;FbA~9{gCI-slbbD!7gGrcAvJ}n>61F;Nmw4)eT%lnO{nYFfxY0!_FqqAdA1sh2`}-y{wYG6Z>uFj88~Fa!oVoW`r!%c*U%=Wc4xUAoDYarz|5tw%H<T7K!K=HL1d+Bec{iJjZCS^dpeFxdlpRt~al<*=1PCC4TWT}RP$C8;5P$2ME1H9&&6In@E1>e%v7!s@;iLQiq|5ttupxbH9=qKB2%uS0RQ}+VVNV%Z%k=j79izHMF)MgxS_fo-s1WSv2uQp&N2mN4lqiPsa7X040z>n7#uB0X?YI~nJ+6q7b-M#C;=KIr8_tOmTk@y_erh=0VHERr+v?l$&Jl-7VI7W{>-S&vvw~<A3y-o6jb69VLM#XYG2lmN>VOB0>TzO&y4eb50KfOn+@eZ-VKncPL(?|nn^b7XZAIQ41n#$)*<usr3MiX|3X|f4suo9wCms0f>+qbM<ZZ0PEGn1+%k6F;Gn)ig!m5-$)I@;E@+<}o&8TD0oQ{eKqgpR?$AL^Gwll{QR3jvmR9?dlMo;`Yn9z|Xq|u^kCdy-EkC8?h&GBwcULj6cGpGgX5QZfaE&c5n<8n^t&y_fWcf*<@Z&C=F1?0pk@D2($Ja}Ac3)YB;TK0|1lVeW%#z~=V$7b$tn?+hw8!Kzecp~$qt~UaZX4+=5LVaNPnsi8@{+1!1d?UA4hZARS3qZYuo@mxhbl>o;Dub}&8FU>Yj0y^bjRW-+DK)F|HDujNDn11Zq=EW2LgeUUHLaIIcX~eVMsH(wo&M2a+u6c;$qPFD!Ev<cBF>;ntLTJsJMlLCun-=YLKI1%Tl!5du6=!)BJX7Q;hd<=JkM$WdMc;u;>}(33RoWEH?d<27X3KS4<V#n1n&n~R>$o@I-{JB?)2E9f<nUIdcOviJGTX4t5(AKCU>2MFmf$aZy6z*Xrd+tWgc%D>IV!1fXBV5$|OMRErYpD=>At)m9y}acoq9B{7hMB<@jrlFB0c3^fQoYDJ*Y5YsR5UuRV8D0eg%Dy}*)IY~93?rqFk~DQue<Bm=7a<YD`~c46UF-;rBQx7wD)?MC>Nb0`LmSI`8E@T2mO?+m;dB-k@O=KVf`5Olvo?<;7!cK}>Fs`d__g9;LU!Yc0WElM^tbh}twP|ktkE1*R{c;vON1uJcG<Qzs^0JkYywU0BIQ`_9$3oIA(k{<{7*3)-YW*9^ai2)20KT&0jjzT|gPbuh0PF(Z>*&n(E6og`hdF?cP{n7RFFuSJ5RMC2gvJoWFF^jOJPIar<G?6D3a-?b340cZkr-=hT4wEY=tb-UY8QEu**>E<pSi%y&TZ|C(+S6H5>;!<`rKjZm4||g-r_=hKferlND4C_?ika{+3AQ1zx^9{dj?1yJ>aAm`#SnQxREz>oECzhc4d+K`AtzXmUWTn1Se0fWh+I7xJs53w!;SOh7p0`*q&L!|d<V=YP~D)`{VP#@Fh1g?O*v;-a&}Q&p1GR@+w$rp5;tR;91eWJnEEr)<`H)5Cz0zBoy1sA@_H}2YJwsCYMYwwdF|=jJx`|{-WIWX5WpyZGJ;32BDNx8Fe8EHmKBAv)S=J`3WT~9P0yUVFk6lAHEGJ75sceG<u*c+6)~4dkYc+?V|g;c;}L-2M^doR%cqff&`Ps*Cn%1_o_x{_1W}h+<uVwzL+oO1RdkOtZZ1c4MESdMgK|mS6Qtt*s}NGq&<eV_aR%cl_T1XQgy^tbIOANVM(65Baco2+?l4GZB}@~FKQ*C*HKCYdsh4O3=x;!XxCOm9Jq|!n({VD5h6$}(K%Cy8f352jNE$)%PQRHKGQ_YPoS-{tHP<aQguZl@J@&+PIG!oy+jQw<HHG$G{$zTQ+YJP6rwMmvDkdLFTg<EGjrqYuE~*R;Dw_&jc6<;~uyF`71S!va5t}?uJ4dGm-;kDIL@A3bbN?H-tw>ZzUnc%c7g(_cTC)Y<LfX3;VO<o4`6oeZ;=Al2LUMrg8Ru@PsT`>wel@El>bw7~9A1FN-mah2T$q%$qLnwV^T-tIYKzt?=fl)MhZ`;}e~7RF+{`u#F@dw_E5Qz!Se+b}=zn68iWu_zq%yi+(Q=;Ck5nc0^>U4WsXJ8?N@e9SHZ9y?>wLae<O_tB#RXp?I;Jb`0lnm=Bip*5U;LU5%0|c|2u^61h}xuyU@i$<fugx{^e~cr!`3~+#_rm(ma%RnwHa8t<=j&vpccK=ePk}dDMU}aq~6&?+wEb^sxWv4$MCwL(lB!Y=mVgn3bb>iK)LGE@uoAt1TW(C_RM2&GqKdOWM$0GIIlLAuS}mFA^5eF|4dl!WSPf*go@E4WsySv$e8=b5^nFPKbOWb#g9-c6FmZ7-X<hmE%LRa@|YVd#pAIhAdLGSF))<mMhQC+OW5+ky-@JJu*CQ8rEtYQEHv0h6=+GBq7}obzJ1%SN>3@)?uXISBiIrhYqAY}B(8%PL-Z(T+wR;vzD9{Gh?0Rh8H3+|X`%v5e|JdvK7Y&X9o8W&=?#!5|NGJ1WCMx=%@c9<2gVD)Jit}n^#pV6_v}h2%5KMA<`6jLiafnjAS!Va1@cZ|fVcevqqOqqRnpcPU^hMh5NsKtSdKE$*FTF2W+n<<N^O0EzsB0y;o(YIzm#U}H)Q1K583%k<>fu3%`Qc>*v=|lrs0?y2`QE5i$vh@i6Dw;P6%*y9qUm~;So9IseLx6y;G%VGCxZzymafKp2}oFaGKi&cjCsHfD9}#)GgTTq6qBF*Sb&=&uVHE{qT1;qAz_qJ%A+`<q=N(eZqP<9r>1QkKodjWnY>}fEB`giXlEml-p<Vmxn<&Jph5aZ73`@1sx_l<-<BR0EV$_HUWPH4bDX2TSOeGWt=F|g4KGiG|FjsgL9=kqEK5FLgA_+1VEqN*sfl8jIz>VkUEh5R<;4D4oUEj3dFAc_HJ#g(tkdCt5fqEv_|6Yd;_)g()0;XP>QoL$y{KAV(D(s9niiMCRrEbppXZlz#Gv9F^v&GZ+mX}gW9c7S<iv82!wi81p_>pAiJSS5X_*gtRR&6X+3n#05|CLeRKazVYKP(2lfOCXCuTv0%f0`-U|my%C&m!Zys;_!{x%^iTpar`e@ubC)e3W^5mq^%y&v;le<7gi9IPBtnR#;0<z8}bE}o+#fByfBi{%*iq$t@Zpdl2zH9b>la6t@YFs9;FEDj;zHSNAHb)`yOK2vjREn48B<$yb+ULE|>AP{+BrAYqnIwo1rvKIuVF8iy;(ZO0{7IcO_9CJnyrj({f9F3>qz6MKkRW5e_}V2Y%&?W+khmDK@97KJa!*2v#av)`uuyIew@J*8xD*dNSz_X8XfDZhc9n4z-&}no54a0r*o0rXe^Dy$2aZ`vwGONKkOjb`GH-t&Vh)!;Xw8<{vS~AaWJYNc$ihUa(<A_BLIWRnVJ3Iy{BQB2hXUS-?{DxVk=f}b%2;aE#z`rJT1Z@qiu@5QyCJu?lN2Uj@>QSa22hUdl_I9*N}!6i$2ia)fF(YE3)`8VgFILo5e&W%@QsHbP=~<E22twG(;yxl!K*VTd#}zbp*n2%-J=Vmluv?_5FPnIPi&ihdE?0I*Eo~5MQ1!HlmU$iwI?yNmRgANSEnEu5ic}qHEyzdHr<(%ZnlswE+r-KTq~W~XNkf<(YET&-vVvY<gf)+KBbiPPTHS9(HSXq^#K{fu<*NA`?d6tvVy+YU&cdkOxr|>c=w;h=js`8#wl?J^}9miea(i}$dNo45dLc%T1X)kUADP997wR@;-@&o>pQFJ`a)s>qBHL4acEr-6O@s9#;qla!2`y2%~yT@QeEZwNgx}?YKt-}N*9LDuL50CQ9IkasE@30+l0N}Z2G|opq+a025I|}{sknHe^+3}r|+VFiy>+cRMd`le4;JNFZ3)h!ZB{!x__>*oG+M01wBy&(Xf^%CBDw$g1sw5G&OrORIlJuvcwf3WSXN_d}$8FyWh|h0SF~hM;o}0V|VHM8<BmvTWAo4gddI$dJbwfT<7EdC1Kw6RU%Zhe^x7elFV^B&F<*UX4{NcXrM}n))zE5x1kRoH0Xi(8;Y%tiyrdBFD`gO*aG=}+bYSUe>kJ0ywti3nHyE$_?1}0QK_IRs*@()KHF_!A=n<?k{(T5)(t4Q^0pAC$mFZlIb4y3|Eei+kgJinxBN5zl`RE}38NB9e6)>$^G*+L0*PY~0zPL|BHF5@_^5cl1VPIHhi{^7?FZ|}vRwz7Hyi3=@*STIjw)Z(<apP}%=4PFc70^eHMt8XH1@bK*24Y2vi7*;PbODapw5@-+qi`GSH^<D2M+HM5Xmzz#_8ne%#>>!X9$8Z&{n;zT^|RjTurh94)ofX@8#zu-QkFO|0V7qj1+T|wmrb66R8Zrwj0g73XbF&<JcTlzDZ21Q^fL)Lv%Av^|#o=A`)q!YXDLcQKvyQD)L#{Az>ONYGNxKi77tHJOJMJ8004T3|rUTNTx3-d2&*DKk7qV5depK<u!RGOODr!T0hGR(S!O}-RZSXx^txx_^`W08DbaJD7#cinppRb@6|Rx?wFbqd$TOb43MFBpPtw0gqVX5`a~$}Kb&<+ACL^7peVB>y<QwW0w=~JaLK}WRV6sd#oNQl^ZUB&HPP&$SD8L23)}U0)A_79G@uDc>@Y6@U3`kjU_3xk1b&5JD_(V07-t9IdD6@uy>!IcA%=tEmfQM*ORspfql)t*+z}MUn#E84C3*SEG8DKaYlCU*x8gP7r6qvnuI-@?+zG9DH_C>0CMAVEnq-o!0nl?!TsSb2bgY#PU~(7=uUDECHU5f#=r=UKE-%41cK04eLBPP?tP^Cjosscj1x2{Za)^M3NyiNYp$Culg_n}98N+iR3+!%U32{6X51ga+x<$|stw8B|+JA7)9hpFt?xO6{O4obzfdS4f22>AAw>3PFku(s5+qTMoJelEKPhp-n#c-QvWFyAil2DSb#a(<zpkQsn>yG3BoAcEY`IASTnZTX44qh~&>GOzQ>v&7Wum+IEzx1E+Yq;BKX1vi(D{6OyU<rHbz1Z<L=G1H{bRIQJB>BzI&OEj%cU2exajTTH10DAm1lT@7uvHU_FoFW3Rhk`c%ud4tw_q!wr|(J<&VB=IzJikC6b|g&*Q%+g)f%K0QXPyT1dj;w&y_mN2d^Zv4Oz(4nR7n^9Db24t;6ld?tTSt1wd(!d~b^cS{@V`mtow_%Kom#kA~DbMlI?;auue*mKM>Khnd=<;er_9e~S;G`GDy}+*I33|30g1zxCN6W*gK>sw?L@Y)*~gtZI&W{Y%V_d(neG<0ilnqs02`Uyv^S=-x@{83BMVK-|?G8`0!Eh~$ctiQsmQG4g~F-Z77XbiWXP!8?RopuNv17?sFc!w77VC*@MuV`ow^;V`TQKbEzm+{Q||Z)QQH2jZ<1{<ZW3UL1zMgA`AcpDs>48HOsQZF?)Q8!$c@I<?3_og+OY+))AWT!P?xbB<DMnccG>^3&L5vpr^gh>Z$rkgt=j2S-ejS479ENOei|uJ7Xh&g+!|IuT*SMMrK52$^Anp%~0cs9mL>DS^uAVkY^!9>&+nXGyHGG%EW%rt;4H7ajn8rm+*_=up$UfE*Y*<k)-++}f8A?3)PgE#}O)kUs%FoL4w6M>gKKhFWTkVvw>qvmLbHv{Z>}$D3VP&T$d5k3BRvN|d-L2>Q*CE!ro{A8opEB?7+>y1$uA3od6!3k}#Da#^qqtrh?$;Mu%O)k@W)w%G@{328y{VFqx1uA8<FfFhOQ&>b?YJXAoNfD!d@(3i9z^n<n{O09C#%yo!=6~ZJUf}Bl81$uE-vyIZL6Pl6S847dBnFq_~Z|MPX(Jq&vp1s*wu$%|l&N0kO>h2y0(;ML7s`3I&=fD<1fMfuPZd8;;AuNE$JGdd*xiL&Z)sJyfXwxv`{<SD%%MF-AHr$ye=|h91@YKVd;YjxkeIf)xmv6P2NZ9WIjdY|jC26i73<hhaw89To>!9;}5Qqj+OavBJ{+ytJOfLN*4?5uirEy|mwm05o6XPM!oG9vlHTu`U6{Xog_CnC)m$O1FsK>Ve3%$djy(=B!d(#yf`Qx;%pB})h4Z~^sv+mq}#=E!l@88hPfwc)jVm8os9cmr&-7Hjxy>MdT6|2$PH}UGOCwl=f&C|TtH9@G1Epc8K3KkUFyeEM@iCT2L00W_qSWoBI2|4cFWSt&toEeTo4wSQtAby;F2EEO60)qAxz)wdjxzbu&$j=$M4-gysh~SIDqvREd1U!`RfQ!$TcA>9tIp8jFKo}|GRMCe~HKuvLd)Gs<Q!Ok-Xs<W696jHc^<Xt2r;RoGI1o<(3x<d+3opJ^DC#FBGkmD<oxF{ONya#9l50ZrH9wY;uIo^2pC!xjKP=`(+Ac%QQfhL!D*lW*f&i?oLVhm=pCu)sXoWo#)guyFy%xp-wDFvp%u^~)<<R{6dcaO;v^X80v}Tt8#^A^ihXumDpaQ~F(RKl&)w=x#wRaFQH-~Fl$^3$bv3ulUP%z+GTL2Y4TzmMj3)oR}uxRm(r62`bnvb%{qal|zA!yHjr5n0fVPGgQRiS#Fkq%noRX0?jXKZ_;DUy`8+6fzT;3N=%dPND+Z+R3p7)$3sErvcD37*=zy_z>lubSrF`+&RMb+Qnu#9rcB(&!Rh;;O^F#1dQq%=jZvSEi)$E!I2#@&f=){YWgQK0Dmi{f)Q(bST@m!mnp@QlsvCEO|~bhu?-t*)@Ewz&PI+9t!JX0_YC2Q#ua%efbg725IYj>GHnmg(h%Wjz3tZ(rW3lA7B?~OLt2}CX&}jm6>WhnwUxCUo`1Wge>V3aG|?d-wY+_88|D@1$wNBBR#9&<_xU*4GOr*hBSw|GZyvnFL8(ppGC`~6D>BS+1ExMYCaB#GL}oCsntlo=swu-j8dg>83~7Kwy$uIT&ZNvTz7qof}EFKe^PeyV^EsaCW3nWLAQZA+y9l?K@G#bdc8#1Dl<(6=u`@hk>QNLi<3B!)7#g{L&jGu1625qWYPO^IAv|tCDj|GuiTs=1q0u7huY>tPJPF%IP5zop&q5mb4#$a*!X8Mc(BZi{o!_E_*=G+ZuF8r5m54v0z@02jN6<LpkC>AfLksJF1VgXOyMq0DZIXe$TxLAI;Ip;T&cAACdng}+7f0}Q;(Qn51uL7j9_u&gn~zkKk+PV5@2bJd&mO@t2H?KVd5S;sYY}L#7*44G|Osz|0O=Kh+Tg}w5oy5(4Jq*GG_9RyHI4_O2P~3Z{0z}u{7m!VJf@eVpCP;0;MRq#r2Ayy@1ns9}i6IjYDo`d6=65Y=i-qrV1IiimQ>HFh@R|7@ZvpWWp5O+GV*(o-O`_+2hu$Z4H^HD<j%M{PG@fHfXGvwc!vp^td+F_8$8?`1P?_VbtG&bR6iz11DrG#ldlbcbNE<C^As*CjLNSYj!%Q4*f6>#L%}I23tkopZh8e7)0JN2?oOqb?|4+o(&?KQc_s_fWx){iwzCl<cT1;BF+N4Q2F^3kwSWLjH4YaEqX6EvlkTO*(l1b+v`fP0M3P<%xO#1Ad@gj6*mM!s%SA5m-9D_DIuMSJ#0k5eCCmTIHQ}lXz=1sfajbDi7Lm?fPAU1eL>*BAd+ku#~{dP6=J6k#*C*%b;}JS=N(HSHc(RLzE)=WZ|P%;a?b>7^8w<+DX-jUq16AriS78N+D}?l;}ELL<$RJ@EA8<pQ_C<nHY7S;i)bQcDG{X-6qNTet4y%4=|5B?=+<3|lX(skuT)3;c-Zl>F!CiXS>Tvb0#VqK`jU(zmI@V2zg(sKQyK6b3dP@TC<~iTfikbaGaW4if!NhWj077e(zo!<t<_)14+~__l}hjrpX7|#W4W_xtUct5y)*V+M8)3Es751d<JDVc6Z@b}7H4`(_c3Z(W(W(7a*E4k@z*OYk>F0guw$fPr6pz%Im;>;&@S?=p_`_TZ7kL`(iAE~KL|BU`EsB&V@|VdD3g*24|Um#n`!;zId+asfZLn}oMd1yeK<YI%T>hE??URy$!z<8*;`UVa=81c6qt6d2Hi^=Ko-#)f;IAYd8eDEi2<5o0wxU~kK4i*5ff!QI7-B@TXaOWMw`SM!$TAhxAtecd4-@0dY|oOm;+}xJuT7ZwC=dCkYNNz=-orqyxwCN7?{&#8Cwk;ON2q@2I*gy&uk|7?56Fm=tGf~`{qq((~!6%HS%=RqHisv=PKRGGi4KHrf%-K%aW0jFBd>$?oq~YfPwB8KhC?rUh<>u5#7f;uYHuDEfAVha-1A^cW_KZOG#kFe}7RYE23FImb+*V0{8+%kFH4R=d@wf&tq_63#iQNVKxc5g>3cBtNFUfizNK@5u_+CN9kT7EggOBqMYF8)_t#`>SFdB$NOOr(fxq|h${+!!$VX-7z6ET;~sR}P2L|Uhj2U7mw42U!KRz$X#3HR#6T*BX|urxfUF0Z=8arzRuE<=EmH_t2s`2O29CD{=M5wy2yBz35dZ-?9@CA2**jiMNjgbSs%e;Lbaj@69b=JWIlyM?#TZ413}N!8>n#!ZdbWA*mDw!WKPH8l{>_5$Da~BIBBMLtsF~%q*>YS4Wd`cV&+UL0j*G+UCO4I=fi*l@QrZl!Togh@BbwGUaPL07VSyI+PIMQE?RaAdb#q9pdYl%C>ip{nR{EBw2=YmkOJ@y6#c$k}G4F(^AlEa)`~-&|?4uB}iv6%)n{7`Xv=XzWSSWxQfl0gV@PtW(A_2R?%q#)i?Qs0JIT85>zkQK<6bTibU%>{VCZ-|?KcthJm>yFF@Ipk)jQh?zDaDJwyc9l`1%Mz!&zaDAi2=B+fOqe^P^S3;GPW*GQEl55$rX@-K7*H?CaoAVqc6(H{-&9KRH%b8Yv1LgnN#9>z%^@{UQ?#X$xv3Z0RrYg4CDpH(W^MWWSAgsZats`P9Rktrn#=)$TtJAKhm(_2muQ=tm5;MuQ$N5lBWxrUmJH}=*^NtURGd_2awzC7F5wj8iFqgMOlDSImv`4ME)_}iSr^#7k{A;Y}eysDW~0an;oHAlOW+f&2Z)iKNMVi-Vd0Al&f@Ei<u&gG3oDAhUbwg!1#Mi!5LAYh`o6?ubvAl=dB{b+%Vw^4CfYOn7#-0V){VCv-1Aej~ohzg~8QD^uM8B`IG8*7;o$?rk);1nx4FvZ6N<Td^aYJ5EF3nKlNZdfah3ARG*TRW3U#?Z&f^e;`&aDl@CW<s`EsJr$*!lr9tR>$keD(XmO#)T_Z!P>NiqiHspU|GL^*uY=LNz@Xyc@?=br(cK=zhiCa@}sG7XR;(Q?<)3kJsh2brc2rJa725x@cns1Djg!qD01gnAMsZPAEh)fR)t#y<+R%D$(<4a52&65OQjV4-F1j+4lq;Z~2jPvk2l87kq#BiQbs~U&r|7t-f$P$_@?)+zx`Tt6vx!9*lhn^@vE_B*aP^3rm0akL+F;AeL#i=f0wr^$?<~W1O;eP>oRF#sf24y+x1?6zd*04NtSG1x-GhuB@S&e=1zKELZ_&G$1<)`Oz>au~lfe&P!(AE0u_ZWJa&6gLbZxqehd<L++-SH8#f5fYtcSejLIztY`hQ$o%Vf(_Kr39<u;r=DC`+#ru+O0HdJV-`HXz6tX7+@K5ncKM+d2`)~P1r|IX;{#8Eg1b9&ScUAYwEHP6Q9;Vc_STUR9lJz>0uRaYmH~edJ7iQgNO-v(wO5&i?|JZ7>*<$OaM#D1Y=lLs@rJL8$#_A%T{f-but*95b(iXF<w=|3SWg9Ahh6Ex#OE)?J3%g@Wf)a9B@S#Rf+VHVp>bXz)2*0MZImx_ER4+z5RrMaIi80xBVC9!jkUi0gGTIvxm;mds?)TrIXxcXFeu#iwIXvp;<T5JKeNx_T^cx<^Mw8d=nzjh0&R><SOC`5Nn_vMM_FyjxdAbR>;0<qm9_(Ner-R@i8wZGaAvXo(s&#`<s59m49aQW#?j*$Fse_TUwap<U7+iT$uj*i@V>$mH*Ayte1DO(g8%txVYHqB6!~25Xi+q0NlGo0-;z$Y7O?+nYqu1yfc$W(|gYp;*G^Sl;aV;Up2FXvBp$JX*Ur&I1v||1@C;_Zq?mja}qThr(bFBRnJv0u9zOVF|$)XBq_vVf7R~*YMWro-`fDDmG!#58eU^qbl{Wy*j?f;72)xx-?;(&vr;?;j9wGR!xM)tskH$ICbc*G2p#a#g+^S?Jpo|wn#iI;l@+PROFU+tap`*4jqzHUq5XK|rI|yiG8DTb5UgE;2;BxyVJP89DWgxT@S$jSrj-Yr4Q}jA3vpLy)jshcePQ;}D))z-P*OfaQZ3QaD#SALAfEVrNm^a$MifUKnQdC30EF%*f7R!#Adg}l&}$ZN66UXzEM`$*igUaqH1O=N6SI&cy=wQu)oZg}!-u%&a-f_P7&d?702Z{nc8)s=-i%1%s4>)XBLyO)AK;>^p0Skz$O1_fqMf@0e`DgrKn5PGY>36+M^jqplJ8Ea0N{(pI0Wp<L<1sW^_h$Or<r<nPABN2pU98&HC3n+0c-2H=o1Q(*=*e$emj%v%3eiLIXMR4RD`rmu86P;^K*$aXKAK}v`IcY<N<tZBZqYRGF0D`dnnvFL7M(y9QLXj5I48y1d`&OJ>ugV(J;Y5z}dM<Ou9X9U|&Cw3BBNKTWaw?IK*%L#%`0qXD?798G;U}^dMZ<wFh@*{j*mlL1TUkKH6jJPD21Vj@2ON@>e~<Xdj|vi=d@m>4CV;ru|u#*8*yVxLq{JJ>v@mbU3roBfaVK-#Uu>E4*7tV>K^rkcB(au{QX`Y1D7VgQiAGu)7<pGIa0?Ld8xXw|T<}^HEjC^`a^aH6T~3Zf+)UsGoBz7`V<TBXa#khOjz9Fr?`GXNPi<%?cR0BBQad=^3?cf*+5Kpt5``gS1eZ_gWKA+y!9e&#d&UDb0w7B9H8ySW%T)VJjxjRUoCWZJacktXluKrRn*y=u4!lu|FEbO&K0-UE)Y0A;*bvn;JdS?FTE|qz|+G1YO~J<u~T@abC&Fh@a`3P!`f4wSH(SmERCw5SfK<1Do&OvYu#lG<_qTQk7#6g=}`-m1?S5i(!GKIIu}TcjTJGce|<;LXJfQA;flh{GmsjS4hT$wLE^f=;up+Cw&$OL2fptO`nsgtsqhs`{U;<OQ;RPQ3XT)0c6NrszG)pIoAw}2`;iX+?*saGBoYah-+JDA$xg&0aKRkk09$*(0B$~8q)9{esh#NWsu5yu4+`jL4Kl@0NS0as>D7qr6Wd}Ez)2}2)hXyy`zDx7)t>CjCc@<4*(-{S23Vz)Pz5so|;O(&ySa~Y)b-_W<35+5uykjrSeqMsmV{wPQ+odS^U!0oB2^3#1xCN6pzZ^9UbZ2F&<^e)o4_2F>(nUuWp~`{Gtj5hFU{|c~n$(47D7M;Nu>&X?mHS4W__Za7yJ@Yw=#qWqn7ENKf(hI2lrWaiB+Vx9;0Aa>r@4WtUNS#41dD^S#WQ+bhSk@VuX-f`<d);5Vw8<e(eKa9)(^E;PyTB3%rPqvt}+@Fs=@<fdX~4VHCXNVD)<QJ>U547idX?wLi>Kdn|smvsd_&pTIf1Jsg-95(f=&=E(&`*AdAWp;h3ghttMG>Qn=gaV1o$n6x9^(o5ORxM6CEO5f}>_czcgN^3Am#sfs@D<(tKt;nbYU*hPQ02(zSH&Ia&Az2Y25~sWq?GX5l!2oETN~jJDb2+^M@hj>Mohb};mOzkIiCeN!~y&7R4Y<9Gv15HwQ8}O#P|E18De}cq>lL>Q@%ds{(6QW-@~M)uG=vP=gt+TXsG9gm$lC2>Kbbv)wG-z5d_$Et$^-jIbm%j3yCC5O+($XgvboyG(`Y4P7L9<2?{BvQ-UJV?46=CHlS188Q1E(Pl`(-+y0F#AISyM0)F?CU+R%x1Nw&;LTC*UbLhQ8@FWG;Dro27W_hou-&u6hE^BWTD$<I}NVKdrN}B;6b_P#i-_w0mu%ie*fh;KiI@M<l&`z*pSR79=^bJB4g3w+3)IPTh8D-<pjLPsJsQNsOec6s^7808$esjwK|I$CdefB~-v4i{c-ft+0Rlr5F?ZA{P1&=CX2diznZ(jZIY!bE!I+W5`S|z^BYOnaQS%0N}nsf6-$vPA&vPCdAC34u(#@$<&4|G-5ia87;WU;WQ9T{6{jw!@e?tcQ3z&)8p*lO<8;bMBqf16#5cpQ$nfzKgTd0aPNz%UqAR2og|mZxCS85Wr4jo<3C_NM=Ui~mcgNumeIL4piGK1^I=`HXDUSR3>0hXaQoOZAK?u%Z-x(wEt9D{vQ%NZRd+s9$Lhr?^dd<8|BujLt^ems;%sv+0i{4x3DT^(z{x1KFz<P=~KKQyAmQfY~59v^aiVpxYw^98;bN+wAHf`FQ2Kmgr5inQv=b#d=`6@TZlKO~qVuNL>O#2M6=hA79D%_(niyxjzQ&gWh{^szh%37V)op4FFC)?GwX;IszGDU;ICHXfBpD1>Vm-DdJpZO_B@DT0n{$cIy|Z1ntxJ370H#T1+dL;;(MPiy!HmHPJT{L>5rvH&pt27-OG1OTUl0oPG_OY+;Pa=rv-@e2Y(<7f%BlZ^CND;s6ns=@v0vk_EqD9$ZY~RcUf?b(O4m=%gV)GLK*SeUV6S$W$i4yBHVjI+(DtWh=B4-fM~*M3al=_Bsm&;YxCd*JE$@_m$TanqGX}Sud$gB5EHI>G>)46p6s(%f8x3#8p^d6|Tw}P9A=wU$MR$8}_9(8akGm19jzGTX~|FRO{$Zg-Y&i2ftBN0`(4d^opcJEh-~+YvS+55l$ux<%@!i)dfU3*~IM+Olr4_WT}U%ZOQ$bcoi5hCie?4C-Malg^WGO&4K~OdADvx0{@a(QZma%A@>EUB{+Z1`h&O>tRY2(Ov-Ho?5U89|M>*Vf0YD4JNQ*)O@97eJW~0xDK2gXxWSj<8`23bXl(ahtB6zs`6NatjAfvt?J}-6eg~w5j=kco2%t`|<NFM~<U8vL$*BPXssG-5RWT;@MezxAg<XSKkb77Z(komV#lK3ZW|cKD{Tga1B+(MuscH>yQPqw_VdgZczBp<=@$Xx$W?uPvAhI&w_q<&l;3alfTEXJsgbINXaMG|G*nF2iwc2Lk=Q5Jv79)U%%c<>>6|I~^jae?&eGSI!gP&bONEq^L%^*OC1W#i`$FQbR&2UW_J;=@}kalXHp{*YH>L*vp8VaO^@gzmjr#h?nFYuRsp*Y>=%hu^3@9RtI$|o_9N~jNW%%hZbO4mT2K5}tc^f(5SOW&I-d^@!$$D9XpSW3QJ{<vdv3SYE!U0ELqSDp4~=N=@1=h<?4tvJu@uE7wO#rjW;f8(mX1jy8^U0s?K-o`aeSJbV>3g*n<tSI4^g+W%(koD=MVB@X&=s(F_kP|Ly3e()r4wxVYordF8;0l?&!%QpePR`RjB_SKmqTbn{-{C+yui7<rR<pIXCL=@mNld8%&TIc(ph=F;&1<UP@wsaIUx{YyW1VdkI^pc9RuWMvQ@b7wll3?ShV3#VwydvOP)5$n07O>!ExwltTl;&=Kl4KY>zfNH-W4Dyc84tpf^!ymECW$lA|L#yas*MVzlevKj~Bpz8G0%sZ02^P6Ka_#i-4scMhJu$_;Y}s`#4K4H9Ql6lDrhSzooQ@%S0#Ty+WCc-x8kBSAZV|)iL4ZbdWH8R=HLGtyiz$;>bAzJ4mZkBBkgnl)iXgow`);_#|pT!T_DVWwl9#F_nhAGf68t^qKql>XETghYVA`^uBlteluFWLVfkD`N^GI<5zCzB#x}FAtx<*R4(d&(0s7mze2w+=AP;zoa<Tl$sD3AvwQ^2j~_+uFx2ULg{k+3tsN$D*?&Ls2?H0g$<+5JcuHZQsSgOs7Qnmvrd`4`!^pIs*bb#%$2vx{Hp}}fO9ip4snWnqvZ^caMkCrTQJ4q#dCfFF8ke2%aiQb4T*~H|v*n$yxrkQnT;zv`yIKtBhiO{U9KzEHZVuCOknZ#7pa<Py=S9H;CgMHP!YLAXlbrxIrh@3-#ZGN;P5G5N2TYp|+Gas~l$52jJHGW?IrJy3d8y!65&@iVPDC2C!9r6Oqj}Fa*Y2k3SAZ7F6bag~$_%O&V7847%0fCww*tjjTxAx@IzPWiH1|1i<Pkv9BaA4ipZJ(veA9*Tz0tjzVVgE7Hb@;BU~CXqEFSk!t|^vuFHQ5ZL`IWsgvjf!OWILA3ya4E>TFYI=^wecs&gTZMg1vE7TkSa65U(WYs6U;^Eui}2~z;c7Rr<f_?W53qL;L8{SE3d=#Zgk5d+UA+24P-s^cZTD~^~LZn)x*va&)I&#4VX2xOo%)q=zF6;jU{(m9PS78f-4C;`#=0vnRck~vp?f`^m@<R~=#|ND-%7s^~5sH8kwpYr@c$>n_$?-UYQ5rDveX8}j&{_}SWWYEQEel~EU0}IAcBwUup$`b4>xD(E!<cWA(aN4_kGw=l7*N>eO>44qxm+1<|f>#4iT>Que-{7_}Q|T%7n4~kTB8g8%IMIr0P>SJTzgts6A!04HakUu>5d^JK)Wr3vsj2Matwy}m5NfuaDNrv0Nk9Dy&~>(xGXxl7?Gz~w>nKd);=@no<?|6|LfGOj#C+sjMz8V_jkjgBBFAWGu1rw!)|E=cS6eB8pF=Zf$j}1&vJ{vWQ7~R5cV`c?9XJQm@Enc(KJ#mV1a`8BzRv0c+9&E^Oj=c9yMjm_9yRz<F_IYdl=S3(S{v9nuvQL<ImS)j?jxyDV-7|UTSpV%h@lCDjt#sE!G(dXEdn}|z}s|3h)5e|sDL?d0~78}C6Dw`orzTRI*vR-`%$dJ(Az8l2=(GDn5LRuaV-c*8v2bfD0q;xUOP0vKal9qrhTEyh=S*w{9YJ{|4D<6h1|_s;`@2TigYsEm7`6D-XpvtT0Ay_<U4^}p-fttISO#BYYGDA<{2!O=G<72ztfbi=}ZL`gky8{G}R-IIO!`m3Q%@b)P4ZN{{DqBTp!Q1p$uJtY7Lfq(k2eAw00Ry*{S$wJn)>9V^sw2c3@YvfE%LKjUc6<`2_mWG6c4voZHGW&hhDPj;~j_8`(!&lHeJ;hq*7aTwt$ON465acz+-9o2klL)-q&j9RMV)PcF;hM!vBL^ZkP@JoXvrO-zass2K7~o%-&zu3>N+_?tFnGsP3ny6=JIVOzkIE)3BmqkzplU#S@0FvOR?1!#&Zu>Oe4Boyu{NyMTsGpHMyXSEmZU%}ZnV9R~Wd`%+hEB5B!kG7Y<khEYtG3c4z_KuTuAo#qwjSzBN>8sa(sIYhIn-l$=Awz^n!14oMQ$c4+J8W1aSrQDtvQF-^)r)x(cB|}m(x#XtJ5Yho7$n;T4e_yRcu&mDL;Q0FS{Z|me~)bO93!I2#kMNlY@y3xKrVVip~yd{Qe+choI!a8M_!}@gXbA^M-A=I@C@`jJcBDZJ`a7Ryas3T49+qUj^xQeX&0k0X#q@!qa(5A&cqEyvGHcm6EF{*wahhKN}3NUfJ#2%#2TuI_zs}3U06Ra5_@|@9@U2EP8B|_?TFKOg!9$A9sMi_E*ffpxziuj#$nbL#C-M`)#4W5pG*=dAP{-kx51Rv4M5x_&-Svj&(;Ja4@L}BsGC;IJbYM~!6A%VvuQui_m0r?Ynmi%(yY83w=uW>ue;j)4{>)0_4)b2w}5$N3_GXAYn+G~6bDWHY8Cm-5f~|v*%<bWs65JZBUZ(Cg6f{LlF!5wD!eqJ6N^;~l_$nVh}8f$5ieM6<ITYZea?`zU8fbXQ^k0axs!+sXy8}O>xyRW&EpX*-|}hin`WRdQ&hp^rO21_1Y2LGbFW?z3y4$Ah^>^Bgm<$8%(UVea+%VZ7XE||mp-$u=!JF1mckd!-Zq#!K(-N0EMf2me#wviOCASl%cV@=VpyVUG(0+qSqtWKe9;)%na=r5rVgE6g|%6^9~X3JiQTcgt3ic9mpP^k&`_1)jq(abVZI~19iM*sdb~xsJQbbs#|tR_;F9FK)zKoOiF+$Py&p5m8N1;`@Fs{mr6~5Gi;1Jejp$Uz1O@GilPahIh)&E?p?BenPbBWU+%(`TqtT&JA`4wf6X}E=NRtuYainbK0N$OwGDOb;1%I11mUxJQzTe&5^e4>UqTofyp*C9F&{uzjN)SwZ3}-^I{<i=Cjt5<BJGMSUT@&Tuw{y-Y(#PO;3u@@rK><HGo>r-<4k~gJ@A`adQ1jqe?_JHP9#}!^8h`RN8=mQP*U+r(vBb4nUZ|B>M9gkN3<G2oTfQOK98;*dRO;Y7v1weXrkzs>7ihxEMI(WcW1{}+ecb9!EE|#oRCY46#u&hmg`ySxgPb0vo!t$^JfaNsp%5rSvEA5Oiu?#Ht!KVz@~P#~^M_B6FO)x&ti8sGj9BR3JnP&=4A4LP?KRHJQE6`uMTpA6N11NDqDDNCs>bZ}!1?KE@P)>=oVm*x-h#!~rb2F#4q`sv1{{nUGYBRe+9bk-cP;>K2BOy&+q<T{HQTJ^u`D=<?bjs{P89m><b5Zg=Be#R608UeqiRji=$9Z2H4}7(8Dq?n7f9aPW&Za_SAF4cSbb!gT1IQt`#t@{;)qaLHWwy7sYH}!C#sP!bbxF&)vN<Y0@=9mK}_}BCx`*^T81GTQ#Xsi2?31&{5N5ODjEl!RKY(N5*u7f+e)`E*?VSj-f~MJDvz>Z&Kr$53+%&%fiE#IF0s2{G_Rp1yzqCU2iE8<H?S38zWs5sh_1n<eg%IKcS%f<Zh8E1B!2V~{BY3)o=*3gBE0EE&l;khpx%}@&xOa06Z7X#pkI&0QgCJe*4db;iS%uSFx(9xODDLa%#P+1Wz!j+3te<Ro1+`QJgICo_eyCYWik<=jIeo#ypwn6t=d0i$;92il8N?6Q6>5pJf|VZt~r07f`i~<{vDRWKHZ&jD2A!T0NPgjp}XWLR8ML*3Q4Zd{655mZfkNN9pSfj;Bmm&xxH|i3I93FN<v{N@ge-5!xZW1U8n;mp3+F^v_XNnn{TiErVaOZ<faY14+OP;_iD94qkkDe_Ag8YZpl4j>l}RsXRLD=IQ|gtThbGNGdF<yq(MK8!%V6bDFx7vf+Ai(|LVdd4J3%0eiuq!19=}*WM=5XZ5@y-a^F{6#|q-VQgGITie?FjE^sls>X^r9)TJQGCw>-j!v{l%VJ8x!fTf_<k9%*>djWjIxvs-cW{n+Oe2|V9U2ozdI#YlpF4FPmq;L(&bUci`172*-d$-m|0m8Y<TR))L)VR?UL~j^$pcaWdjf5LSgiqt30V;;G5_Xqo^3Q=z<bWm2f<|%2EDUXxl)*USX6;3e0)w~U^AUczIuJ9;m*aQaEMN*c%1AdhrD9x8RfpWdBtwjX@hcL{36U&E;Z(||0kRqxUXI~7Gqg)Q1-f9WccPjfM6E9l3M24_s1{Uhsw&NlTQq(KYB5k&;4e9j^K3FKIoHj-n$|B$t$j*c_pqdri!GOz@j`7YVL1$)BL+)31w1fgU1|Q<<gu{4wK_O-n-{!c;n~K<+LMujxsa%7Hl`$)OaKV6pu#1DvF+o95r2|~#70XvU81~rEJ~W%b#&?qQm75cobK*)rB=!o*KSn02P3HEp+*K;1j6cZbqIvMVrBSf8HkALD2w%+*c*Q*SV+|Tkj^ih-p_!;c8(l9ZYAFnqA*H(gxpsQsCktx;-gC<{JZJW9-wL<tubJK2E&=o{xj`BXCc{wNkE)5<_&ZwIA1ImYCMCp(nvBEx^$Nj2zIivijXT>k857CmxP~-+cKQrmWJsuxAV*i`adBGg1b-UD@*HuHcDO$n9n6B`|`;QBHETiixeB-ASbUDQNY`1dNrkp<Q(!g9TnP?lG+55apS>Fe&`0Whiu*L_i?YLrj}&grRzSvKSe|L_Wcm_yJ)?_ciCYOY%fVcx0tAe4v%^Ekknoz(G1YF($v8ln@w-<v*ezVa6GJkC?lqac^B#5S5khy1T`o`b*kb5)UxibMF92h{EaAM_*usBMzjh*Cz5~iAJV&hyyJF)QDf5TCH_)bj_?nyAFf6NsL;pZinuJx;GZ3ldKG=5UWY9kY`n@#n`Yr=Bc5?tuc|&aWe|7&9<pVOEEW99RHAZI=P>Ea9n%WiuFc#Y0-dtfqxNEsC#iuhUx3V1ukTm_CM9UBUBrJqV!Is?#n6zRm`HRcjkeP%C{d>g5nA7R2XG#u#1~(TSKTiL^N4_ZYJI6QB_Rofg$5t`_@t)Ox(nn#gX$X$BE4^GQQ8PiD2XMua&HGuok8Ef#gj_0%O?P=81i`>MZh*RdV_-ORRxzyVL`z7^bgk?^J{P!^iY4AvIW6>3u_WVp)VP|T}7q0#FM;4uXjvC8ZpI>9dfbY%FJK#{<D#xN3rmM(2&p%t{*!DwG4{-5PO_UBOItcRMZFH(H)sDJ6Pg#+D=G*M(i^2(H9-efP<63JO`~sk6efFP0=iHZW=70Yc?-=$Jilj|BBYb<Vp!(*jSo=m_ocT-O3n+M*{THSUV`{Cj9l95~Zc#=$ICX-+z=>8tf6|yy!^6ar%|r{E=?ui)e!C>d4d=8V|1EB(Rmy`%sqA%o>UaG8)KKPI!GhSIelyN|({Dei^OBhSm<uXs470GGTmj2GX~MAIfkP3Gl{5nFVs?IX*wN$d|w%a(6M>91m%1r{DS!fmFg`RDcQUE(PGzHaw?v`+^_Yi+pu%$=M}<rU*(`EP}Jw{YC=jis05!XkQS5Kf0x9gbX`)KO9=w^s!~_OYfyemp^^~fPA5xj+0nE{wPwkgb4$NX;Ob<=&9tF^0F(eej@91H!(N(um0ynp{a@=C}i!UG}@(7M7A(hYv&Lo=Xxg830HQ0u^48P^`mmaiETl}!;n*B4{NkLSAdc=strvliS3@EZ*@$V`j~9gk`B3K2B)}sO;)w$sXTst>L-rCl$CnoG9lR2>Dp#CeWoeaCq{}9unBPk58JcNx`IU<mR<$)h&o{vXfJMcT7UtSELJ=L4|*wme1jvMv$BE$Cp1FV8?JGasE4%|!hi32uf1c_@SR`sV!)?i_(VHMZzYkk-xD>&Mv|d)LufWVD+t>y@dy~G2WpTHmxk6e_ksGf*~v`!lneEN%da|>f;REpx&T4icxZFtV?{zimN}hgj18Dg6(>WiOd*0dT6ft*L}_rGU&91<X!eO~7ZGH^H5&ZKEqZ6>B$EBojz2_~6=q>`ILti*_xb9{Qief7y6T04hI#SrVm4oxt+cNVKpbF_?`+P$5P9Yc(O$%ZBaI%{%G>o|4^?qAqOufV-ov4_`_K!q+OC2mgn8Z$Z45Nu=)Iov0eq?Wp#uM;jUNFX<($G+Q_vKG`?oqje5*n}eI;jB)(~zYEy5u&!~lOZiralY1pwU;FSK6tUVgAh<P}3i%i;soY!Xfk8IkZ+OvGTVO1g(Z0f=U4wke2<8_NIBLc7uP96jXZT%s$TeN~X3#TD#`IgfDHY}sa+i9!tGoj$j}c}RX*`D+t#7Lrpr()3FWa5i=s8!w?p6J|P_{su1NTo7fxP7tHegXECb)LH4XZ0KfekX!h1SYzMj;ZfDqY3|4MNDoJH5Btn@u>T&s-wbkotMs4k=z$m5pjU@u*&s1BA|10nyG<of-`??`!JP{TcV;+b>ymJ*309rOB#)DK#+6ZY==tjE!1~$xB%t$-1O^_PbHaoyuo+3t|Bo^}PMjjIZ?edyAZJfPp^(0n@0wDQk@EDwy_^KEFD?9R3KKX4zjqasIRi^hd6}2M)YtUkgA2sVL^XZ*fQ1N(fZ^`ih5sEOzH%gml09Qf0cpo#6x8kewSTLnCwtLW6nY@LD@9g-4-QJ5Sa5Kw{;~ZTNsNUPSQF!*jSyyl*s*kj1~rrIwqZthco8om^~(-W*z!&H+_7)|wI^joJ3OSm5}|+No)4uj!LFnF+vz&sds_Qz)EFsPEn$9FcRm^pT5=nRu>BxX+O-4Sg=!<g^Q7Khe5OZaarB4>q>I8!pjsQO(A2-MJvPCEbzic*-th+<oB?k<68?`QEyBX|<xyNFD<qbTvuA<6ANmPUbvxlDr8%i*lPzq3zC;hPDV$7wIQ35+Op>)mhs<@8M>69wpDQHzzXYb3n^f+6)jnYY7uHujQAaN#U6IkY#^-nX!231l`BwzvejO+KY@M#XHP5rqR+`5iU5he)_w&_zc?+G?Kd8V#Fb&G*l9{D@(c$rPp{zo+q$jK9@D82#Kov~mB4+M|LzV4JZ{VDdj$sOh*Q*OWX~H#W#XK;&Q1N?6M1bhcBrqW^#Ii2ZpzE1x^<r37K@)EWBs`Q6+JGH|vg_1@W`OL}kB!)@+>^DJ2$^9k52se3LQE4)?O5d?!z4_nFExUOFUce88F{U=DRvOca+%it)URm}c3&R=^>uzj%{Eeu|3l2BIm4Mhr6)tBobSw?16ZRI7oK2VR;{$MD*AtCeZ$}yZO|yhLOdjk@PRy8rEE)P3&?Aa8Jtl9i?f@aaWVWrmuK%FT`L-p{w-n|4oZn%lj4?db@#j5O|bWVYw}<<zE^E{If;at&H^^Ql4Jo$aw&0Wq1_%WTl(p!js<}Y`Y(=M_)L*(F{a3Lz&imz9Jc((mUY0d>kuc@ll=d`B&(_@e&%O{0d2{C!S&(_J!F%L*U&#6Gl58m<!JXTLL%XD%puBmS%5?~k--X_6+xbMujKSbp^`0R&lc`D<+kfDQv}e79zVrd?IJ^*yt<=GNX5e?BD9yvImp%g77_Xi{}p`IS=7ChD;J(5pk(hai+?FdjxDQUID6niV%n;wPut%>DK`%ogsj-PMRNvXf(=j=3!F<d?{}$Ao;cw$623psU^kQM^tH9yA}Ja|bBG{>cRVm`<XEJc@IgzJ3JJO>$5hoi-oB-R7Z$R{#H)_XsM&J2l)HN1ZPV_Z)Vow9-+g0zaGv{z$5DR6SVxbqnF(p=_0GCrQyzrb6Va4+UFiRqNa06WeaR9pE?>nfl=OWX+QrebFl+YitnxhWUhDd{p6sjgLT!@hlQOxTmM@lX+c=Z6%EK`T_OZbYskXOs`);^OBvJKs=T@6@B@7ZF<9vP8ACHx3I!M0}V5Y)7WHT4^%(S|hHm}0Q0HSQhn!U1BNpD}x;tVS#aLH1c5WCTba8Rim$gwFbQr{yDJxtb|pu)dX*y<Z17iDjZ@1P=AROXiChhxWfRpOVG4mDb1a#9yo9Te#*9kB3eUJWVO6pKovuO-fI)cVGs>Rx#cam5JM8(v98&`9|SMey|PW}8gh*vm@{sueD4)tY>`w%vmv)A57I(r*j7<Jp8&%-;q4jTDmzWa0S7armM4Fi|)GVHi`QQ;Qp{D!%<&O3+tw00hj*ovG#fT0t_-T9X|d1W?~x9M3D7fvqz%&_c1Kj>vdb!#@f7)cv4v4cPS!_URof3Uha-4aPKZR>J5)KFPL|d{~uf3IL-P!zGaa$y<>@-bWPeU^KspHa-lm{ZR<W?T&hH%5pPfJ4;Gv+j$}H3Tp<FQzOEo!3uWUv7}tU3qMO@0cE2>fUD2A=iEmxy2fG9son+|E6c(6>EuxV*HzKW<4)J~hm{x2P2P8#PP>(sGe!ydA81o2U0C0RX*~N<zaw@+$`k4J9xUfrlROjY3k%x$qjHWO#>pOVon~vIz(HA2g=Ha+r-#~IX~ARZoIuH~-Dla8uS)BgKZn=rq0^(vz_CHX-|SaMb#e4J8(;rR;LJ*aq>=PPl8kRQg6`45A9;BuAAT0!aPV-a?|=M2{So*Td^|GqSbq$pih!)BP0Vc>9*+mM?eAJ>e9=ws-i^INN-TvOuwbj(@q9p8mMNiw$k&{vO7x#Ok6KFN3p<#0m`q95it!}@w;-fS40X(4A|wIXIB;+FK_30MGqUA~FqBu~D04!T*BnNHxX;_*=j2}Z3q3++EE#T_(v9s9zvF>74Z;gn3i+AtuHhFHTn#~2BUZ~_f@$b3;WNy*BV4M2JDMWU0U0IIipc$LFjR53SHm)SFqnl4AYRod6LMibI1cj=Fd|u`LExS_Rf7fF_(@*`fV}Ktai?baQhNPY2Kyc!)-S<eIWvrAt0+N>rxAuompOToEQtngf2m6JK6XH*e5p14i8@E8Z3Ln-LC)o)Vba_cFmaZC71|$XFI=h4Tg)Hc*L50VEyO0c^7f!iJmIg$Z@Ie;eu+$x$%E(GuxK9q7NQR`MR!txnj4vsc=u!IV<;}c{qv#kUzCD+a7$^`gSp2wpiIpsopHM1V7>=rx*|sQN9@matw-M%D?ZLAYcsTw3w`3z%)&~i^o^#l)Gmn$lHp0_%yF$7%mn_<<h#`m5E2Yi(2DwF83W1v5QYj<ye|H@+7Nbv8AD3rw_J8y!uEX+*9{?s30^NIXtU2Zz82kdP;j{|x{1xSXCJ>(tIz&3g31(fn3TVk1=!Uk>x&*X`R8Z-TVUZumAMYorcP^r9mht<7^_VZYpE2F95klH&m#$Fu-Od?-k=5x*AoWGXIFC#w~snLVL00!gVQe1r?ftz8?OW8M|%sb*sfY%#gKkNiJX5r7bDRWv%hCs3FzJ!H3I{PsBq=+ao>EY-lIKVeM0<X{6r~cSJFblmV)ApeH`!veAmBpeBDURHC?JAd&+MWq9J_C#;R#Xf|sH0wK!(*;ZBP!eXw%SM-AlXKS=lDz7+`#R5Es7LZbsupm)fxDB4m5v#Xpt5ZT49>K{Du$Zx~f<7DrM_4QvpE?eo*8u+a{Cg@v}Hj8w1E{+x%f)u>!e%nv|Xw}WvyB|Zj(GAir1OX8Cgf2XC65YY-Oa?n_<h8NS9)c<zg|HRQwx9I=`R8|ZAtX*VY8hzYNe)Zg0udy(RE%4h3QDkwvSCj8lXL7Nm8UkqSjby@s?ok~JmOybEJS#BYi(16(ITh$jTJV+d<9Spf>@>l)l*P0xP@h^<;`Vob*zlc3958bOZ?=o$hwSbrcp#uoc-B`76~(-RqZh-qG&<HeM?~NrA}~?gFH-uf%z-uo7)JFmRt2tJMvX+@JGcTE<A5QQP0@hhO_4LttT^Va)QCCFEUyd)zfe4XCp)$Sn#6q5f5IcU*00IecTffTg$yvtO+Je7gVusthb^=Vo$KjubLioWP3>y5A3)!A9wmdk~?glawleC^ov%u6)l;Tv~m5-CxN$`gI(o_&-^NuSoRi6G{u(S7%8LeD|*rZx>AHYv`VDKKNyx9%vR3I2)q?c^>MJ`Ivs;_j0wX;n4j4KO_cdqvbhtWS-2xYB!IyMcwmD6(`P)GewMTb)i-y6N3np8t~=`;O8zDbV{!*Y(hT28>-(}a&P>s(VM>?MX_Q0&A&lM#pP+TX3Z!su2qDXV>-@D;u9)1KWd>jc;n_&XE-M%67fA!Gz)WFiF1+7-UjXrmQ&Q4wN6ysk>b)0Sl4rNmB^Z!e$(5#yHh{j|jA?nbCRAFYXMqcDHChUec)*UM@b0k)4i|qOz}oJ<>w}M!mGmAUN)0*?qZxUWDvO?%30sT`gX2bM(>tePpdBR6%X$y%d+oMOsH#nB94aOK;5xd+C!gz%fA<|wt8a1ls~gIrbc9`ONIEhcl0)k5|7foOteQoDX5xDYZWaVGEol}?*o#0SbkJI<&mEe{tTMH$wEY^Fvc25C%}Cw|jQBB>iB;HWh?d!85+liMN1M!t%3oY#8j&$Zf79)dNf@5hPwyT|N;zZh;%y5!XED07G4NK^y@FF|JP0H4RPgc6AuveA@JY7w-xRh3hivhEmEJ{^@PoDeh??+ztk=kQIxv-FBB1DI&=qFzjz4Qx&<2uI7p8(lwA<R!O2kGs5S=#eUUm;GGTS3_-n2JDm?7A~-}V}~@ekX|MveSHt3-H&7-Yhu9hwY~CbTx&Lre&mCA%qAo8?JMEVj?zo`7#!88V0ZI<hLYI&5nNoX!J4(C8UaV^(h22DE7Il3&Ua`UOU&D>`d*cpC{_WRCSVHPivH>r>B!4_jCrzzlp>S6L$by~;+j*<E$z*o^+VM7P_$KhIdr##;4`=@RAih3ElMfL7_BSUKIESua>Vv4=Ub`;^hTmG7)4-%fyZUQlgGzTgNz4>C~I<tx^#GgRVX58Z${pZ0bHNRa80_(v?qJxG_YPI*qg@@4Mq9VPhmal?hBP6pSGoFMazZ1Yu1U4_9Ba?#UK=ANx@=8Iz8yYigKwPitcSoj)c1R}{98oVbYXi+XVu08X}#2$Kfy|6(T#Q6{R^p9NgA46|sceK!)qNxIa#^1Vl5%OLlXxbl`uQM99yUGCmAwUeLT}N@XPxWb%z-ZEjxE6TNL?s)qpNEpTa&2Yl=9!3!oF(+A`lBAhJpY-hhW{LloBIzwM*9`u)9E>~<ZwI*3`XM|?GA8nzWx;7-vK#vbvb*PNCZ8634Vdf#3i?8m{ebrUbfoJ!#b_$%+VVP-~^GQU+uHH1s_SN|3>UOU?53xGz_U?WO-(A(F;D>e@qHI&H~c6=_&Y8$iCbp%~&x9;WD=v+vo!6J_J%lgyfMMFuKhr`G~x-$xEOBDdl$YzhlbT@%qG5+`l$te47^Txu2~g>KF;{7U<SWjIs~VChYgGWhTsFNyg?0Rx?0P<p*%(-{u7PM}$_8j+%+A&>^jTmFSBL=t>MtoEPd4OhEw1SPPF0u9uvw1jg+m)?!ev*JZiC+#6b`o@V=w#q<11^5=+PJt^7wP<siWxKJ8vrZpvjZ_=|B@@~Kn;&&ms^PW>MScZ{99~Na3&jU<VD(sAu+&2aV9p_3r1lG&0js=F4(_o~nD%si{IkvId`2<=0j7ldZz*Hiojpg8+M!mWT=4&Bb?=u`)c3i{;hH+XDaXcaSwt*XY1L2~v3IMrxO)ea7OrkkJ7mQfUc&n*fISsvtqj(}KmdobalT$d+MKev@#4r*n{c-$&jHyCe$1r5j8tkV5oQ#%YArUjcT=4r%hXUx3#Nb{X!*j`QvcMMQfT@8HLV&^ycc?zX3`eVhwlx5YAaLs<H-TjMX(*t!ukBRF0d!7&fM-CNqC$I|zw^S&z4lytFUXLSv|dc?P571i=zC?GD9Wn5>MzrI5R$(P)C95lOAdr@&!JYLksp}dw{tTi3PhV2##5|5#JUe6Misg-lM8_~rPW+<g9&mrW&eOViyVFmc6I6z)jo6IxWf^((=hYUJzW^9abXxajq63In#pA~rZ&r^4Dwyr3at0%0Tn|L<N1kxg9-Od0IX}UA-Q(?e?@r;wiou~)<HpEq>y)h;Sxm=jV`QW#+UJKb<9VGc(sccIsYXs1oDWMS-%7Hzn#)$krsh#UGuF3zW^kHRu4mP&DbfQuqhx(PF>;kvbMRq-9dvrQ0nA3`fDKsXl3H}@Z^Y<6)IAYfW<ADsRj!+GLO1QW3}f@TUPlgU+a$Wv`vce4GFjwF!JEvlD&tTKvn+O*c|o~Ab(+D)IF<nWO1Gm>4CTM=?CjV6cR;;R}48rI0C7<Vs+}!mBjK4@TaG`i9irpKr#|a@oK)6B#wWaiyY_ZWJ#ibPvSv;cJi>TY98GHfhxL8R>!3gTjJ6$p|+`M>Bl0NDMDkBI*u|%{Hms*@o?ZX{hIfP(Ct=*>%mw1|2dH~Nl5^~t)r~V!oF!&4B|R=`i)xO;O2qQS)90?H{d=9oWq*4`EM^03A1N}&Ly!GXP-AW#7#CtYU>gU#$Zc^Pkrx1W_X8EncR3``WOXE+A9TkQ>VlZ#*NOB!Kcc+qy6CMR3byL>Qf=k+yQ(Ak7p!85YugnwL!ej`Fo<=%IR&rRZZeN0+w6?4x}$n;kOLAcN<Zz?^I^)Zi~~~;2JZtRO@|ZZ%JWiP)d>`PB#g=fj~$GrgEZ?9a7M}>uwQ-E>#2y{3)u5Pg)bX|JG<XTG2xifs5(V7m$L9W|4y9tKT;R()u<DZX?X)r7g=^OWS&VO*hfWjK}7+erv{a<OVCqh(`)XDLYK_4-5M?`fK?PkBBiWd$0CSqAUV}O^%%-h}LBG!(9BD(Zdca5E%kAXC*_AUq;mV_J0E$1uloGBMw+|Y;$QTVTPfEHAxaN?78!JNI;yPl}s+*<)dtSuihdNk~e9Z+!G(gfigvBSo4a{t=lt5uBOWPVUg}U6hWn#meO)dR?ziD6~^d9yrA$JA)-}W^>Suk7w27A2p*2A9fSH^5t1nt5G^vEpBO3G)yp|XL<z>$OaDzP(IL~(r^R+tCd2{Q-4qLR%SK6q`RYhzSgV)sGy9XXJt^SGxBn{b<@u<7RtPi1$2HT7LAG~zMZB_*28BDMXgJZB6@H>I?k<RTgNr!Baa$G~JlU6mJ>_1enTb_Q;NWI;h|2Q|5^*Byynt(P7gd_@0LID^iZZW;Guw93#unluTU^C*OYiN`uuK{oK=r|f^N*I3XPJ&&qP5?#-ZvsIos+AmPZsv?FxJCSl_5136HDrRU8(`IwC8|}2MXB*fQfXxgRuv=QXT~Ld5zasb>Lj<mnl{F#&qTi|0>y2F5twVgYLAi<M5T|DuKz(&OM*0!De*Tq;WpcrK?!@J^m(hO!#t+C~+;ICGf-~IvFpdYU67bPEU_j0<E^AIUkl)B}&IhFwyl9VzR!%1XOF}lGiKVKyyOb0HD&rcebY)1TwFbL)#r}u9FQ!^N({H0&OdMU>UlURhbY~%$*Sn_>WoyHkM2Y!RgG_^gMzM(i}nqdq&}7&|B!;tjd-Y$>wLJ^qzeZAuRbHf&~p;UNPNXqoJ4d`9y<D`HNB<3r!J2(NCLcEhsUo9>8jo(L3hg>1?T+dT%rQXFc^ykG+x(_f1ifRe6dI>@Lc77&^hq2zjiOG|cuffd*53fOg4w_q#g4#i9FakT}(KIB%pO(Am8*E2M<`ds#_I3``aAfmX(ze;nYcoBpE@p_a#sMI~-~#Y{B)s9IbBGbK1nDcnbe#uC4&@x_Hdu29;eNh+XzDOO5a&4i)!L^08#4aQ{^Ao391mVFe2DM)NzGc@ZLKld5kihV>CM>55Je;KQsa!UkPtyV0nO<umlp={`#5_a)jOpA7DHSye);A%LcmXtS8#37MtFa!~cAB>Tqf54_2>ck{1;VSbJ^2ZI&<wU?rfe_kUSoX$_6KCXR<No~xB{t21HP$>~@W03is#0gCf+971^sN$i3+Ztpr)%gMkPu=nh|5KaJnCFGT~G6+LwEuLN|{HjhCoF3=S7xE_O#5!OdTs%?Q-U@=`1>QI5H&o-`!TfmE>DSs~{)0b=-tg#6slcqk$K5S6>Y!b3v+gD+?8ugas@HTbbd&%vz+QhR+O%%*mIYPMnN-h9Eb|WD!Iu)_BP2Ks;R+6wU{a$)qddb^bw-u5aHF;IGyQxPu4%s!ot{W3J#fP^hf6k&amJKwmKYVxZuj(ks^_Yl62rRx^mXUia#ul=+%dsXXhIs$Z)?O2bTCSh}nu^Yn*1&^?qC{A2md{)exia@7S%`@R+|vySIlR)kJ5>m9vmlFFJ5^DgUUK_?RIa9q|Aem{M5SFiud>L09^wL65B;c@$qPkAZ^NOD-w0u&wEJ=I+%-J!KGQ#ZDlH!NIcx68E<POrLANKW2tjEwk!2#Xn=zW?6G!;i!N)O7)7vE3(EVQ?5#HxQByg~;^DH+#?87ct3#^;zx=UyL0xv4>_b#*T`RtR^t@`V&I7#EQ;TxJ*8pm|C}n4T0vTn~;iOD6WP=0^S{teCI&1mBr<_0I`)F9K(0|d+3~BQn$c1#{*PN>iehd_q-$^ggVrI4V;@w%}~C7fln2Nwcu;VyDwBe)*KJapz}U?=xCQyz!~1^J!VF6;D;!8G%ns9Z+WdT=+7hT1P=ngfHRo*daWETgQmUv*?pF!dE=H{ALcL`Z0q7l<qc}b`%Gg$)WPEs#g~&owBF9++Y@}c;KD1T83Hh2DiY;y*VpCn=%VeUCuw~@-0>P&#~gd%L<4*aikm?%TEuQ8|9HkqfT@g}$~nlK^;xsw@8}vLvZ)P5tEa^+HX9H6`N>q>q0Uz!oU04erl*8&GkHqrZO|4X#@bhb@G?MtbAiS0Hw_jc_bRct)JWNgFz<pcO<(?b#ln*HQ|^5y)lYyY8-#XX+&5IOLVxA2mM65W;>$H+)~}WTr*8Z=j&Jqdm*na9@Ad>x)?OV@lCt44#!tu0k`=o&4EGjHxSxtS3rnBmPo1}q2V9pLI{KdGrp0~o$t(2W+QDn5MiydoyVJ$d5=TDJhX<|!{%7+lnK_o#fzaQ+%WObF`Jb(x^c?J9q8~QjX=?<-)%01}L}Fd#`}OU@!F1z?<pc*05S_nlLLI(c_34)xoc4JuZoromLlRyw2iQ}0(|oJnX$7vl16fGQBEDope5FNQ%x3^KnFbC@6S3~?w*IH(7ORi?;rrwECVqgN!DY5io8v;tsycm%1W-Slqw`)PkxdF-lT-Z$<TSPACgUJev5n?H>^qGAgP>W$7EvkZ;m-XhDF*f{38a%qaQCFp{pETs+<}0*?Ec>YAHUCIiP(#u%|t0hhP$^EY~Y~^jf#Wjhyq(T6pw3D49y(md4!?0N(bEx1OZ@bgz&XIGBALUtoFfFSU^LgE&j)Og<(~;qPoQD2w87qF1+bXciX#bVbo?ml9Y|1i>t$0#O16PMSLZQuka~NyqUhj&guln#g}sLyeKJQWdr-fmq?N7e@9p~-f<UNz0`r8h0wcCyTc&7ZJF1$^)AUPRK==91WoKx)eGfbgcuE^0virV^9?^Zof%0m&wc6gG2^x$!&*c&ZSkXs9P+EfaqYmrx_A&n0;fxwX-;1YWyR8j$wGC;1^>_;Rxp3a9ze^>2?PX6lqle&)0|>r*uC43;nYN~M-3&Ce$Gvch>VU(#?68a2so!As=f7b%R85aS_JGNkP~VtW|VO4_<&=r=+*wq7W0;tO<}g%Md$S-Rev{^)P_f4e?gpIgtMz@!X&pv9S2E43s6{$0utu_eVW7;auNL5Pw8_Uywd01=lD8uDC~24zjSxFtW)fBO0As!B%A2|i{R5<!(=N8)D`KO3M%nwHZ~F%9tRtI(>qvjOuN~RQ1@r^Z-y<Igw3x>%1JKP8ot#eRE5esh`;H{G0}Zy$e5~Up7Dj@L$g_(OQ>{Y>WmLzTSMGX(`Z%2VkRtW(}3Rw{{*w>>!u%I9;JoSgSCl$3uZ(r$*A~<N9ceX!l9L->oJigU05W>opB&4`!4M_Dc!)TRH&T!KYkIm%DK>tOy7WT*~1+nE~?Q9xY<Y%XD^MWaz3rZR-2Ka{Oi^c^y-S2^tgE^>PnkTXGU0^A=o)3SulHY>q?4YBy!JFuTN<c8VU5<Xm^1gy2^Y<F%NChk|XW7t1i}t0_Tj9u3SIe-77naez5lrAiO?lR_hY~*q6ERW!u#WobD&Ofd(J{oO8g3sbHXp_AEEe!%G0DY{?~{AosT&m;wwQ377@>-E^5MjAkS{Po^eHr9b|4%b)62Ei+3k1I*8W|A;MSf_XF8s|gzdn}xZo*rWas>N$hVNP<N4Rn)6aB(nXV`d)#2!D+X_6-Y$eYi7*Q;)ZHTq+O5&d3d5oCvowge%u@v@v6Fa>e|S64v!7UWp(TZ0k0_KKxu2mf@PGBsp3awpR4(*giS@)7|+sks2+zI{HWUB2q{P)`^Sm2j&ZMf_e4#yWj8vgz40%840oj_#MumIxc^|zttgWmq5yhBV0z3)CGtbd70(6m$Ebfg-Dxnf9PnmKMNbb^DedUa#<MB_gdLsOOzrt}H9G41na3hjCyyq-|D<3&q^<Nr&x>#3riZ!BYqk~^>(^e&Icec1KL7&p67~cZ<0G|A@R`*vowU9;F5}xN?baF61h6~6zjemnu#7Kx2+g`Qqr1tB?j#aVtkTKybBVnZL?bAT{u15zubi;LTDJ+9;ezWgS^Wrj4%(rfdky&U3ZBMKy1(Y*cX!Y73hK2hu>M`Bd|vb5{h2-Wcm|^aq5zT*J$c%m!aq7E04ir1Jvt&wtd@mhO+*xg&dP6)n)LXu$e3_6s@h&67Qa#*0^Lx=8kg8Y&_Kp~%k{)Of_=4`j!?^+BL--O;^8BWkcBN3agrCm%<h@hlA)Kr2R2or%5PP|5JMEdta+B2gF*>~PM}&gK9G5wV3k%op;zoKyU))dlB^nFhF^6ofu|q#zusijo$9C%n{&#{Y!Iu6YgfCV+yHQ?SO<b)VCbWe*1sZ;4#!94#h5p*5pam+b#N~4Q2{<{;?~LO+nG=S66=eF1PKa#N?d#hQtpc4R7pFxfFajp%8ge5pA783zDHoww2b6PvN$$c40q%p2WvX`HFGW=!S+-tabPd_Q|=n>^+%bsE|osXpMzu^3m9~E#Cl#QTlFXG^r?t%PpRXi=$e*I@RkF9vzH^4%81w;cchYnyD%f3Lv79>;hjcA+NiG>48ZgU^H;t%qpNw3i>V==SVKG!IvZEWh!kgEbTM~P)6Ud93;zvZ%tdj<wz_;XJxS#wwyR}XnQ9N>3yD)3%7^_iD^hR}%Qe#wj#)5J&~1z{&U7i!t3olV=6d;8MC$z?)V|HM;Et6Gn)JDVwjp}Jj7J-yj%24rB;fHStX<=Ily3VCG@#p_vrMhZ?g+zutAc9Uxc+3Zk~+qtBSnjq2$FM@JXX3OG39x>bDUmpa7X+prlg9lJgcwhr`@97c)1*-wh?WjeQBH<KmX<_g$%$roEOORD_uvQV5ZHRu^&y{HHiK6d@E|gFpI$eyd)^KLFqpy7(xz$r6YDsUvba6(5Vx5-cb<HT`sJcu##9C0$R+Q!Mtq64d{Tpyqgv@poZ-5{q_Ow@WgH)!R4ZX)Q1dTNYsVbi6j{n81b3bujmMPc!VtF*;<d_<+9PV`|J`Udgoqih2$Bt;m@#1L+=r=`@X<MASpyo^rVD=4E}-S5K~u|T{w4Vx2oUZjssS>rFoxl)MJ0<_5lfil_Fm)1oxY-&~i~kY9^xete+@CjI;!kDI76>LKb1jTpgAq;jb!t-!5w*B1$-f@PWgFV1<!#NG}XVjNBAW5gfD0^drs3!H@8~Q=tXzU|cHFC}P0B7y$M2@lK$)j_>Z26~~s-G`vYL8#~s41O0a1+rn}kzJfAnK*@y9BwX?T$BA3zk-rMAo9EA1&#$|UkPn0qI3O_g@N9NGi{lSGo{kNSo2jr23JX7CLnF>|%gN8^H9x*cP6fC}ylQ*}&kQ|J4_YJV1}RnoF$`C5%6sv#ZHPH(mK8rezck@H3j0Vg{^Yt<FmEoI5(4w|fi^J0%23#Jo~eq>RXVz(fL|!A?CPVM2EE@BCrmAD0^IvDGrO96n*ZAH7Npetm7Q&J>fF#@HZcuHE4jNr#+QQh5Wh<m4pA=ti9mJ;-Z1}+n;xp=^kS$U_(g!SS`!%)fdY0_%t&fo;WL~3b6|E!-QhcX(8W{+i55<kQG=}#Fd^@)on6Y1CP`Ph5v{Tg1As9Bhkh?BWt_IS!biY`GhH2Q&z797u14#pzaIy@mqRh$5rj-<#)2D+ztahtl1o@s7JQR?$pz|r1D}NE{MjdQ;2DZWGDnk+MTuczXH3!pY=%;~xRk7ZZd~7{$tGLN+#F!_C7Kjp+8~)?%Grpr4>{3dJ8j88AkKY1D01jY7$X8BevS(;K*)fz@-!wG9XGo@8gdcp#t5^4CyG!Pm2L@Fk945PVdSKm9|P7abP#1jC*APu5JvP=FfXN=u!9x@ga63+XOy;l;>AAz4F_gGItS`2T)C{ln9DPPxBD9uyY3&_1^nmzQtE}BVRqDn(e1(9k8PtoEf2ruYLFs;mgb;Onx5si-S_~@`kKGiXth?;#&Yv$44k8J^acn!wiL=cR7i+k+@-$C$NfBET<^Vf3|%cGqUwkg)rOn!Rn<a=6R3~`H5EqsjIdNH2`)0?_2&Vjv|EUEjAranE)#acQL_4CQvLVf<PS5nG%Jm6K@x?%vd}AzGCsKk#K9V>#tbP{KfD#<n@N+BJ3L+8HfjCMJ+a^=KJ+6bgfD;y4-M=GtamQL=vnV2tpKXiVh2J?88fYXs3)4~?DM#k5r9D=WEv^^k~gMN;a7OP1LrO4YJ5#%9T;m5oF&(4;l^FzO0r+;sbi~>?NQ_>og+-nktBBZw+8PuB-D9W>60&PQeBju)Ig&+0kcyswN{POKF$=@k-w_L{a@G6<vlgAQ<-mZXDjSMfi5l5=vy3?PfnLYL8qvVloJ2<@(Y39TF$rQ@ft5miEl?sRd6~lgwqGQ!;XiWz(BB|R-vD?OsjtQc2s|pfoz!p^{hzgw^RE=H6a*IE^q`f%8w(ZI^UO>okohzSeDFkDv_FUtx*)O>huf}pO!oVJ_-_vwMPa&pTAmT(%|0~*M~0le^db*HGC0oUWaQUFJ=60p}@-Sgc#a6PDHlZ{cj@b<@9s2P*8?JKg+1kAOz!P;L#3e`sa-wnndBKaK@VDk4g8So9!gu17bo(3bsvICQQFn@JsvfSV(s`4Q}1$sU^Lb)Go7sXZa+SWigONFu#C#Oa{oKq6>P()3ZdZ=Dz}UA7?841b!6|jbMTNH}$>R6XvO*u%(3nWyJzmoh|nwjr(bq<pp#DZlkk+9>&Cn&Rc%$MEO$!My}r#!O62J()?9{C4#)OgG{vH6qWikYd5gi0jPOV>F3fWC0MffA{CsWR>1j)u$~c^BH}w^p4+GuyZQf^F?uM0L~oCHcFU49m1x8eAI9hL+Bm-~Qy_~@=dDwXPtR&}V)%tX93joVUXe5DYUVf@QjKgadUCBR6mEg4t~cF!A@7Lq8fz?U@Le4pcX?dhqSnoRO8Tz?U@szNqJ+Zng*B|+AA+%|Bfzx&w{x;Q-zt%`_2AUaQQqNG9cnda>3A`5%OfGaU<l!eQJ4_laS8F971fBRk13XfTv+SKDaY7w^vLU^unXKLqYxjpAiE=F6=*yeSp;&^JwyDuJ!6u$*$52}66&R(=HXFDC9VqOu2B_c*XqbX9#!mBv(MCo^ZKI)fM+&b8?CpDQ?o0qk4upZyOt1+)!MNqJ8qOg-~thK>K&ls600*&Fx{zY6P~*i#!H4OmQa3H8!@FUZkzNKfqp&cL@lH;>WcG`c{!n?*j{5UZ*CfMnrlAZU4^K__W%H`gRotZT~$q@pfSu|{A&+-oD7zBmWg)-o}SMhjob=ruNUMG%tnLoLcWw6a-dX>mr<g7ZH6+R`jY%~&)+y2xr*UZDO?q*8aaa!tteCX#~AWhCX>DT9U!vS{PJ#*b5E9)7!h;zW|2SIB<1afY9Rs$@y=svv3GqQ5Be$wzYI!XXDGt3)*JVk98}PAaD0@!2o57OODr6{9wBp^_XGg(&k664>uWyWcK3QKWWkR{>vHa2?A*h#XCtGfN-D<&Pf5sG#*qboPIIUB?hzC2Ut5IHuG^)6({_{hw&t@1JYUEJZJAtE*PmHm67p>jPQBM<`HM+ReEFsXAoN4Q9=j^msL!qGf2@r)&2~1V5p>>$#=(3gaSQ&c1~)7Iyl{%>Eh>`hZCk-YaVo*y^M^IOkJ5Z7yx#~_<|1AC&`++Wiq6&6{lAejpivfQfLkkn%hwu8QNLne;+7}OftUJdo4wwY9+RWpt}c3UzK&3fETR1v>XDGSWbtnVtbmnlu&+r(VvQ7bSF#8<H4)I>y)F-+z_6+HKe6Y_=(zvs@t5~4-JV6lchF3EqfH1^ML!J@z^NGC#+jD1CX6zCf{$HoxXGZ<OdDVFGo@9M?lok(I|y38i-EuFiJyo`e{iIeFCGDN(K2!-p`PU_kgH^ezH$9H#^DaSYJTR<i;a75#ooTjY<oMNV(}P6Z*Dg}Vdzr3le7VR-s<7yZ$1uT#)4w%Y10p8B}vQlc0|_;T!d^J520qjZe(62<DLGf?Z9KCJWq4Xy<i_xJ?B`HC9{oc9j~anbHM%#h%7J+No7d9#>3S~h&wT5RWnDGS{#W-U4e->`8y#}Nv=Bau(Wn+a4EcnwIfuqtf5VE22ELFXDi&ZiZD_z7QA?9Fp^Av1dWA%udK*9<n$*!GfMv>5a-W88#syt4P)~`fd8xmePl-rINXOW5P>hd;DH9X3R4nW%TenUJpf0#>zsL&pQG<NL`!8)2+9*aG%YaVp)MkISyHn2FG)>qPx^yDw!%y14^AHo5WyfqE*HJ@rwCEE>}akFsSDXcS{HH;fQnvfQ<+2CUJHGA50p+gSU4MFoIu+U+?l7R<d=tolzQftqCZKJ3sggNG-2V5RU3hvFc|UYMydFzsBJCIP8_%w)E!IEfDTOneAB!mcwS;u*M^>J&k_blV8QYODQ<B<L`OX_6H+P^UYFhpk{PUhh~R+(_V+!D%eV@U0sJL-F>tv5_5*5_x;I=|M!cHRV0b!bsgx^MQ(zI--9|Wr!?SO^?3*fVmw22|Pli{L+Td8QD}M*JlJAz`Ajkc=OKRi(z=@6h+;BPBM8LYWvG~^7BUEz4`p?w^W_NAC@Qa)bzeyT4EaVqII={idV;o6eir7OtwP+-YzLXazQm`&{ANThTWH6ixn-O*vc!Xef_*(nXB7?$uOi;R8A_5`I;V*H%o91qR)URxv8<wR^E%-epu=W8lc{J3DqKyIAzhi<zQl^-TQgpuolQw1FM=iqhd1}hEpC9a#-447<(j8;6&+Bz3!cBWM38{JHBa>ojeFJ!)9m`FD3JO%-w-MyO<HLf<10yaCQj$<zAgSa@>q@CY?^hrYMuL-8<d`dYIZRX`an~>dqeFba;v{~mjiuj$dqE_;G*_?=i8{@=IWT3_sl>3~rgBv2EFEjL*4GxmZs&!y3JRK_6i|Wx-skOlmw(-aH-AsTg>JF}WNQNht6@sLZIf5V<p0>>h`WEgAO}uwp->-AVPdclfvv~rlZ)#DTS}Gu@oJz}!|;n}!Q1`8;roP!4}*i#Lu9~Tcoc&10LCh=0C^vH<$g%JDgg6YN!b^qg~RV^5|O;`w1Ky=zj92~mIuOkX-;jB#2v0+fCHxlT{4YXM%1kC8$T3uJ!q*M&LdDWoC5JbYv2o5a6Qt!{qu&4sWvE3Y+o#jg7O3ahh(awI(@($aa3p!Zk+&5>7CD|6bDLlV>X8gPT@$Sp`9p<*u)}ou2p%ff-;K}(=~~pg}u|aA5G>-p~=##!T}=yX2W=>1B0K@s7zGo%n7+tNYP$AwFwMROlTC12BwX%ANWUppso~vgyq~>|KXXnrMoC`;Tzc~C1=Frg-q>=;KJ#SZlKp2x7ko&r+_^Mv`~DwpLF--F{V&RH}H%yO@%3*!yXtAx50aWZ7b;t^cw1T8j3R~3dix1(K$Q~cNUN|jD>Of>>S0%q7Q_2RM^X+=mVRdv3GC6DmcHt;I{%-AE!6SVMrJecssAR4YR5iA83A2s;c8(EayOvH9^nHgKlUG+b^y=8xB|2V>UZ365Wl@N+Xw8i{U33s54N-<U|B`rwd>)N;U%;j+CqCfKc$CjgoK+^2{3drIEZ3+qvddljKM3{P-)8^d{Jp_<&Q61h|=aou9R!#Kqqeod=p{A1L*>lCtK-qPbAv%^HKtv}6NtO+}yzOu`E|^Vc4vL6<kvucC9?%79-_TSdLS*mCs&agUM6Pu{{ubdn0xqP$N*E09MwbnxldK6o^aDkZ}MB#SYiZe^K7z_FKq*wy5=6%(Qu_C!^^Cj>L|(DLP><!T*K12X0@2Emq^M&ANA3>#=$Yx8K~;SyFASh>fNd`^OOy~y??--6|9R0m=d?rE$;W|Hs_RsN}VaO+Yw9GlxSj6eYVVnr!*I?|+^!}sU@KNxT%ZrL?{vS6l%=P09+bivhIVwd}AD_O2C@yztOEx>4UvV^SRgULkzkDYRdh&Bc&c%HO=S}M-zfqvtdb3|qvZg7gmPQN!fp~8(QT>1HEK!86Acg(*dsGD4a;2OrgvXi30fVa;$7%V5T2SWk^X>f1QWse}YCv<jSO7gQz4UiJC*izucH4X=fo}8$1p*ZDK%C6pAW{s&KkEa0UHu|;+axC5o5qOzjln6#{*|raEX;Vi#q9)q_x<{#&yaYcEnaa8(n@lwyi2=~S=#^rW(y`By<S&(DiOIDx7}4N6f7u?z-PGLYrW84C>|8*Y_a;oOixBf7Fx;yWez9|mnrCM-Q1&T3KB6dwGs+eqcLhO^W*SLR(3;r4RzN(s9Jf4MYnqV=_bp0H0EXU_=&Xr#@^!8s6)wPKuc^ChJ!9vgOOy<V0%D#vw7ofsXccnhQ%I_0tcCFs?3I?f>wMs*_?V0uSei6TjiE&(pcT$L-MQ9weBgSP+q|p=jpRJp-Z2L}gIs*G<xhI2zgj5LcNQ%218@@$urO(l_~$(f$QrtH2xDhhhqilz`7dZ$Zj@yA=;dmqRkfAtoM87B%>0J7GDWgy2RDG=Dl|LP;bFg6#ejblCZxZrpckn5pq-@j9b;Tj4Rb}K0PI%hzg$!TiBP%;$nYAorc3D<Kt#pLhjSVk(!i@Nxj8(d-ao)-;zV`*;bPDmRHdRworA;@I!+m4$3il0ROd5w0|iO8Ac8?$3>bKWP|->0C1)Oxyv>qNR}K6|{%xlGo9@oJO4$H#{GI`!s{NDeDHr8irLJWT*RC7BJ;8FOK-b=75_SLH$}B=kJmJ$=PvPUc%TJ|LFFd+6JxC1xaiD~og7{GZqY04C96%AR%Ag@J8EaQx(D}pYRBw(32rOj%<yZn{#(RCFy&KCec8cu(!3K%DEEO*wfqlF#Nf1|vm-huBy3C`1HiHaYHUzo}!7o7oOJ>yuoU7{l^MBUvzqbH@HOHCoasBoGOK-hCD;qT1OqNdzV=(V^A7c94Op`3F?46P=C2dNni}3&d(*G*~<pT8r;{uun&VtKE>lTjHlCi)+s@23Qo;*k(0G1p^(ieV|@xc>WM%&*u5spD;Fs*&ra2@CTi)yX7jZxc9<!(U$q@BySrB$&{vi&7HtkaQ~biNJgY-^{BENnSm1JwSk*WuXvbaMBVloWQgTal(E86?u|+ByccKPP9E@cHFzsZ=jwQT1u8hL|D)M58ypqBwK~RlJ2+C@d5eWZ`u@iGbt=fGIPzV4eG)lf7;FM`e`$UCq*n8N}6L;-Ia7IDiZSprE$r?*!-%3FZoI`Nh@!q<?m&)<Y_#)ypDNtyl;DkN32scXivyx5Vd|cQ?KTnHw1cV?rPS1H`SbhLp{-qV|J=wzxZ=v2PPoN_ix`v4qj_9bcmrMpC{C5Y015`yFoUpObOe@Gf__vD-``ha1!nW+c);G_N04Jqss^m9eq)S`%?B8ZUHS+8m2tO5_Rq?20lYJ3}!n#j#+Cmtx&9KPV21;bs0PAG>^(`b-NyjVWX+TZP~$X;Z%*vy|aX*=QQXQ|qJrqnH=M@+OohC}=7iBnu=ADz^@AM4d^ePMrzT)^RExeCi`Y#OL@xM52c3c%RW`j98-559rsn5A(=viL-x#UNdP{zKb)?Z*usQFO;16xg&GcsP5yn(N|4(JTRY^ja`1;3)xdeAVI2+B7vrE{jiR;m9%kv)!xw14^4{Dz!5MSL=Bja8VC(Vbw0cdDLCjufglBeBz%|%!rQoSxX?R*yId@_S}Zor)737s(M2AIaTgef<>;o^q}CHsj1*<PuwGs(;(d3Q$LHq5r|tdno=&}b9z3H6(cUD4(Slgk2}V7uD8^9qpZgW}2KHpOfisy5PpudjnOd<BkF%oYshGpCr*an%7|&af&iTObhN$-_2&7UgpGVXQ3XN4~B}YV97M+k_&;X&mK|TnQ0}|hM@H5H;J0<=0-gi4;t0;@_9%L(Xt?(dHTMjIQmz)7@z0cTE(vRQ%3lE`}Bocc9X&L{rp8hqF38dtLk4`w<8+P}5DIbMICWJ<MBCjctZ?y&EC9$XlkuRl`KL1S#g!cFA_-(;!&WK!yTo=UMY8iV0LM62Sid24-z<wT~q%pq8BS;0&=&&J#A@D^OI3gj0zWTC41_Ft!1!@9#G*xQ%sdhen0~%%xGfNtV%hc1vb;?*O+nRcJS=H2ykhav6`*N(UYa1=brgychd3JcjDl7l32VHy?V|H;vwDK{P>xIIJFunC6o>hpVaXoLWqj(RBIwfEynjfmj7eOPzpgxKyQ?IS8Hh0Wb35?qcr-~1PRa8z9rj69wSi?DpIe_YuxMM{{)%Lws5yi4!`Qx3pqeFzVyjUF~cD8SD?3$sNpfw|@Qxt_SjCq20!a`BYsJDQ}u7+Zt>rgM32;Y_9a}0Wb93T*HW0#vb7zYRoDLI_y6vdv$@r{+HwbMK#9zKWl8mKEVz#Z!j0gqUxjljz&2lUpju*W&E17>qyvt#Yl&QeTKkaG)w21H<LJj+`q;68a&uF+k`Lb>F%Fh$YlmXW1$BEX!AW!vXLdh&-t0}n)nkXuSw1@dyG;y@BhJwd*hT9jTaBW6UcZ`uh93JPZGF%-vwV(QVK?-?GT@F+|Nm}+&k!u0^13Y$7&3U+|e)8`8Idh(Js^3tA6%<D;!YAfE&u&U(+qa|HrSpR0&v2={8A6If6x}~%+u3R{R_a(==rI2Vum)KO9ccY*s21$)PDkCu+bl~?sT{9Asv#_>`n<|*4DV7UojSH(1Rj%h8>v1ls*Ng2q3sRW_=Yh;~$5x*f<PrfOz-b}k7Wl#h;lYA`0Ak?{VA+o*MS>(^-Av$LIKW;f3_!vHg9jQ6fNDD>nDGBGzq1X#R->ZP(KPR~lD^KSZdm8JiBr*xmO0cau}p@-REMacBGb@NHy#O5Hl9Ne%j;;F>Ku!vy03vD?B_uoc#v1AY^v1MRjs=SSmVx7AI<>bi18TB@t77MbOPDyg75QrqfYH0kl^&Q3;Fh5;Qfd2^Z9%xOQcgRtZK$qA+C1+yI*tfs(!el+k~sG_a-=RB%g=b*@OgPorwHU!xfd*dkmPH|6cZ}eX8g+U*oxZ50QF0t@w<$qXX0U^2<HdZhKqljzTqAwaX-9-m0QWRYhBN;i`2_G%p^{D(6+`Uu>Icm$vWSif<XSnzU8*Zu)iot59W{0V>uc=^B)?(HB>s>Sfk#ZO$o$W0mXNDW{tp)#Y;gR@Fcm3fNdAx0=(TYj>_S`f#!CLf5mRm>zDU+etz3*u`kOkAk^S&3rZvfL7w=1x;|NR{I_mRaz0_5O>D3pV1l<Z8nbqL#08&B7uZO0t(XLy}!%(6qdA}`+V*a{{7Vj5&~=}Ju7cuJr#JeVl?rq2;2`#;m7wFkDPN(v6{erEpyYP4<&u~i|Plfs)Fe?<L8?Wm&!}}o2F%-R+^+~`g|lzo$7)Do=hfGzVx51zT($%;d{R-X}MoVDM+%UBwLf~YTJdidMJ=8<x!ZOGO1Ji1}du_3HI-&hSo|20hn59r@RR-8;VnR0Nbjc4TXtiGOS8H=kzE@5>Zzkr8ibL*IFGw8i|4jHyZ{K8i*zV=YjX&vLLfCnbb*U3c!j@p}{2Me<n|oE)E`OEGP?-2=9iXRzytO_N#@LZoNvuV;R11b-75-vg{4>z$~Z>*ry`-lm5W43O9?zU8S$VtHFQk#k!8kRG|$$SWHM%IH5X%SCl>bXG1GONGZpHzhPe&oN!9%?vwblKgM<`J<15Aup?dg$iFLc#j7PWzPF_Cub&f1BXQE#{28O9ea-lk_Ft1uB(fn9+Li<oB~d<TJ!>HXzb`9B2&EmbiF*R4R!3-G5Gz`8zV-CYmO%MXUK2=UTGszXXZ!3Y<s=f}lo$Q!*Uu=SvmH(r;sr@?&7J|5N@7~aaL?8=U`ryQ@W^8@pV+Tb>tRZQa6FM|j=!3?xOh{Cz799{c*jHB9z+ig;(<jRdABup93k5f-~oeURcX_09wLl~%7aLPH&Nx`fj>4jI*;dy&9&I5v2qt1pjZF~3+1ysUQ>Kr?q2lkp?jb@cEc?vs+d}WDnJ#}(eJ0GcHG*%>3k6Z3+U<ddd^`zYkHn%>E+bpgV$RIE7=lRd(7ntFIIt`g`3%>Yx|!rcg#nqt&SMhtVo0)K9?$sL}9GpIvPc;)k1lCJf8XB!!v)@jTaZ}NeN`mYZ6%kaZsxy;hWGL>zB%_j2!Sv@KQ-l@XBN|pY3>wc5=IA{aZ0Ul`q{pzPOR;^;5cER9a9%Y0U^Bl+=1@`L!SERu!!A!1(f(d*pu&<F4m%pw&ffp?!`lU5JK4bSZyyczHtue0X^93&v>oqx)>1R-6%1_NDp)69zJnfQ?KVy@?-qT4^gb4tOMx#F1A46a@eWisV313?h=2s=x!bF$)Z(W_Vb}YpR}7ZOfogsOqIw>l($>!V#ra$EN|pd(KfaD9a+#WWdA}fB-WCgXiJF#26;*E!Q!{L59C-9hIa<VV}*#XHzB0Qz(wI%yAitxZg?1;p$p_p0!$~QY{vk!JH#Fl#fTkpN)VRRj75NahPwo_>AGN-179@9A>xq*(XS7J)dz~)Z2yU-J}uvgqEDw&j}sBlV*HxEAH<_TGC@vOkXfwTpSk_^B7oafUI@{p$9Al%0P&A9s>di7Pp}g3sE|}Z`ru=f^^?4?_t@3iBche(DH3Zhi|37TjGR0|7VoWEMKJ1x1Xxhsf!L1Y1@dQ(CBlp#=pMUfiW=8#(oSESj}a#*=#nMOoU~#iIMW<5#1l*@m)FuAeE5u`CD&(TRz%{vjPKn<ba+X>0d&Z2w|i)%nKH>>UszyFr?s8q9_!|TDGXa`WmY-{@3XxII={W6BCw$PX@3Utb{nasQ~~WNTWai93GrW<nd@Ul%#PSDB=gMd{bg{t)jP&SyBPb9M2~m|LD-|db6`fDM=_-B5$hhM>r75Am2?=>)h^21sX9kW{csEnkX^+83|#xMQY>UU?<o<GHe<!U?ph0tHB&!GjjdK;VkAY4s~D1M8g}#{i{<w`#Xyimq9T_LgC2&rwSJ5>ZZjib7OVM%d)X7I!wac8*QWOiP<8ug$tlYicq7t^+Zbt%bM{%b5%m32N$}YRR`%6-*J@0drg$MMHBkazz6<|=Kxv4^It<`Y&togI(*~$Hu3A(z!m1KK?;sz-|jfG_aDH+L#p;O>eTFBS@DnIdDFvHvIUCfy;WEM+Zw5zKF4@4;uO)ld}2QKFzEBC@bR1Dj&hq>!<}|y<Z-5I*@SFUug=fGa!A@VmLyOpU)zhy*y$b=#cz)7Jcp_~o+i{?tqpEd-j_<)(SUSa7jlE*TZ|Hw!mz1vkW5sh^8$#dvt|duJwKQZP}GjduZ25~CUr15nRXHr-ZM7~7p!IocU8QA3P@$AU6#v25@V-}XfhN-oJ_}>3gjvg#jN(sIMTU11%uEkn`OFT7@+a%(H2N=GAz+d-q*r@$tHWROG-?qa30xzZlG1~wx?Fn$fb{YP8=0=NU`M4mWtf;@o7A}&Q-y?(Cw=gO4(Ik1qllF7d_eeKcqO<2ga$EIYNP5+8nQtfT3$bSyaRj3^&<Rp2+xk(Qui-Q_H`~nJrhgsvUNtxU1XK{Uk5=FgY}i-oPT{jB-+%&!hsi^yn@?5x)(55ENNk7vVf4;|@mS=y!RmpQ2$Y5P7GoCuQR?I=ovEAJAZ!0p8xuX$OW-7@i+^nI-}%V1wU5#Eq?Bgy#F!llZo^Kvs%ViRy6arKAc`#45U!U!!!RlbSRwe6v@4ARR=x;nl2u77n|dE&83Y>b2tsziQY#7NG|iXwV*lblC0bj`?F;@iBSw&q0hYGHfto_Zq>6!q1#-kYFh!BXM}|oTvtR1J@tHeT7D_*rHX*W6?&p9`;8_ATLb;rd7L#S<{T;G+?Ko`g3xPvx_<ue%9eE7WeK%PLn=~fZ-r;!|eRy0ORZ`%Zj~&d#W&D`Z7SHyn2#qX0C~6pn_^j?=ZyG|8fW-KSzcdNj_rD`)pb?0Q>&9o0Qmu?%ntf$3hb|YddAx4@)=bazl#Y^+I&~j^n|ymjWgMV>*0qa+)%SBSPiYn~QL0AzJ5^#d6l&`jn7D7%&0MI>Jl9z4Gt_pFxmFfG8Zx9tM}gHV~rc-En~1EDu7LogD&qX6Y+OTabwpITKvI3y2$JK}S1+B<<nE`YBNvgvariWSwjWb9Xv5MR#$AR8A2Zh@9Fqlsm;C0C$bU#BSTYRvg%7xZ>op0utqq5H>{?;B$+IQ-uH(GAQuXhqm{CQ~DrpMmiGXg2IvXW;sn<zT0MIdWk%}y{DKfY^A)I?fpf<TPm4q4O^&7?1Fq68Y)f~0l5FNYp~fQN#r~sT8Tg12#r9?<b-6DrFAi3E9skv-u^%PcqxOpGm`%x>1bWm=Ay06L@ldkPJr3Uj8%_3MNAZkOImq`Sj>HYT^H*{j%&7}MKUnLdtq8^(3##_k}mO-{NGPr4mQpz!f|aM(50SF_rXz$cYAh(<I=sGA#~O>0y_X|s*oBhLT^DlV?@^FHXA{vwj$|{^~j{Eb6RF64dM>UU9Bogso!l0hrFGz0znEkvWl|Z!A5L8n_$+9B@<9HntA0mOmb;BvuPNtFST;QVkT?7wM7@!h#2BOJeiEZZ?Tn5OkmpZ004M7_C{A^QdN*_Mo_WMynRzTKt`W5N=6tnS?q@QWCyWke79ZeGUNHJ5#|fE;v&U9r9>VeCX9bI`z~dEg$sZQE_E2L5ibE-k(hIIBDbyBlKTYM?@(8UA8|3U620M=rszx^-r%BVcQ{3#!6L*kMpDFmYC<M*%-OQ?dcy%Fam|6?lQg9XHOG<`ABjjpo6q_!;H!(<*hc*1Uf6&-kkmA7esE$fB8GHweJWe6$Z?h64@R&#HM3llBsi#C+~SFO*A4Q!m5lSD6G!3(R+_3#&_#+Vj9^>%zW3{~dpRX`8TY}b8V@B*#uDaE5yMj3($3TiX)JN%+d0n(e!u-Mt$FR4O?17k(SrZ@^U7<MgNp6+SElQ4f2svs2_jc>ybD_$sH}dMH3fd~YEf1XKF4tfARKlx46<~#ot$PLy~jdW?!b?1-_(dcq$_#*_N99iuHeuxwVA{cbw@Tabk%I7$Ud6vdI0zU6wEV@hiI%G2vZd{-r|W^cQsW42?2v&yEu<BghoUn`OpVtdxm$M;$9rX83FwUnoyig@QchG(#w7qI&QQH!lI@_7eE1hP`)FNa*1%nxkR*sRB4sY;-sS>1lOudJ3{vY433-Vf<I^}k|(KjKw7%0DCjF<oRz@Ss!9%Spsr-61rJy9M~Bd*>o)a{ZH%~l#-p)9nX}%`%ypV;x1N7385Fo^br96ZE1%6Oo;|!`Tu&RM9PDqQmXEV}fe(JKo2~*?f?AHLHyw?_A1yaIzGPvf@6mp+p0nC)dgu)LBKA}i>3LKoh(Sv*QcJ3uUC5Fi57@f|HoFoD8?nD-YD0$%^pyZT`Yb8KZ554CTr{%?qX9lpl_wNU-Z;I5-e{K3-GKe`=9h|thaLx0jz=oPDq2+KCSDTuOQ*Ehcdm`6-<1v^s&q?J)IY^8d5xU5l|y}>(;IycC<TefBHATX;IWqs>i)cX6XmtpIdo0pJ9-VlHQ6^OnjrKJ0ZWDk*=k^a<q0CE0=2)h!9?CrX)H0Rfp=`6<X~(`y&~i0Q%NPCtWjnhht%4WtX!8Q2Ny^(oTn6S$UHFDk)3UTW27O|YN3MjrdTQ;W5-VNeC*WmcP%;>LO0YzKpb?V7&}Qs0lJ$0<ajI4oJ|;#91n{mlKzlf%|itH*%kTWy$9nAA$BHi1Tmhr7@+|=YObS@>tLJ~QX((szJ|1&ZzmY75IALVjXaE27Au%A`6~-w-C&$}qHCA(3`a09MWfCUB<0##o3=0&!9`lRdo5dRNy^`p<&l{7;)7Q0l1_jC?G8Wi%gSTENhO~!aMLk>`ew7%aA*z!v&?5gebyM*0hdS>3pCIki+@~*%z{K)$VjjoDh8H=?o82QyG>a~7`6@X7IR&sBZ5Q#e*z44*u;c1imeK;Vo|^k^kfWYEoCH-SCQWXk)}*(`0XencX@iAznr#Jh6#U))Hwc&gU>rD6E`MgsR#xkRaDGO%Z=egUkPLk&_x48EX7IMP|)DLb?-C?vY!I;n!#%j9x;s%lz=g02b#{rS5(4<_=UDN=B0xYAiBrVNFSL!eRI;3G5iZ~n@ZsL1%XKEu)m$0l<l%*8)mINwO(SX7=|1aC2;MIYp-;Z3ATQ5NPR=}VFvt!3Iq9uHTvo>f<evhRnN{=1FW&YC*o;T6~p!Mj5$C+f%~MmP#0#Yt%@*XaD4ze3)&Md41n!X?MkPs;eaz~P=bEbOo0oq1d==pCMXm_eZM>;gvPSCbJA23f1d#bpU8`lqpr7}5+lk2M4mx>ULaC-DT6M(Lizsr>(6XwG<AAFtocITs?Xt%UUC^v45<_SfOoO2a>0=v<)FiRs1dc=hZlQ#dK95UjpxI|@<(BD#Nlm@YV{v`E^Od#R<V)X<GlXL4pS->6jr9JBXX&Tg*7VBFF9L?2C2@f%A<nToR>1rIuMdqx2XOtiwuK_yogo!GNEz2UU)h<SE_>h@QKtokU_C3+(+e(-WyI^MK=MstEqEsrrggN)V8xGW21zWyzBaBLoaa6A&DEH+r>|vdgsDA(nXivXmmG(AGcQ7<Wq2pD-DmyfaU_;urY%7;mNx!wm<4*_%H7`0j(%p<uRoXoBM`SGg|qrupcjQZ)pf==py)0Qz9XUJE8e}hU)#3TQXO`o{=1o7ySc75-nTETda*BCy~PwJW5K)-!pvz?xkT`!MYN#2#1uH9v2SL+=k$00KS_ArdE0h(T%L<)FsKVH>pq8=a_`^kiFH!0A10ug0Z|kGcMD0D?dx<mKncDLk-X<wZeGOQN%VoZ|(O(4loy662{u%<xdvUXP2KOc6s0I%9PcXV|QmTMZ%<PDtb4l(xKR$<)io+z-jov;;F0=2U*QqPSXag+v=A3fGW7x)@0dL&Zt_JA0eRe4io348YLBr92Jn?SK~lnXgU9kE2=D@3a{zxr-h|fF${F3+hCB|lGDGyN!tu`n+?I38|ZFwI821c$zx1DrYS*>IN*64#J6yc&1?@*+N>UY!;e;PX&%_EC$!snF+-OTV{Sf1F$bjNOlN>&LW@IRKWk8MNrCZvcPsl?E9DYR$)UYv1Qbtg?xdBZjPr*v=uR-m55p`_9^Kb*u$ujY^A_w4%sLLzV`AR)TvOFUCHZ;^#HPaCcK~D^QxE=?9V^1q8Oaq?pNB+70^FQlJDeN??Q=v{=(SIz8aIbeLK{s5NB;}r6Z6J3@`=wy3S<W&y4c<3UO|xE!N$j*_n3}-Ha^%XNWYPm_GXuEg|k0K$}^KtQR_xu^|uM|lHvjfDy7Ih_ObgfkLQzUL)RS$n@SQp+Q>ik7o1s4m5m-?*u{@;h?c2|^t6owH4_PnGECCEl$_30pdQ>5_R(3WZ-<ylH<W4}g8~Fd;bwG6`4I@m<)!)VE)A00nsc`3=_6=@b04;dg2V`FzICCA0})1@I{hUtExbCHN*u{xN=PSgzeBbpnF+2P8_rZ=?|29vcM;(DM3j<kHe6Q&WQgbNs{r!1s&+=xcJ#X$xZ&`))TnfPhGzwu@tteSK-00JmMO~_kH`$Lj*Q?9hxBm_GWGAbg!XB&I1$BC?RzBJX7XK0Q2HkUSy3`9W$C_3&O{w@^P^N1F~KR!kYM0%@{HDm=%i6VP40l%g**hvARuB9?vGi#256y3RzgyUv3ZTH;S~P?3w~s`6~j9w9auJP^f|VE%baBr_q1zVCZ*Rrq@`IWroY~^cG<=o(nNRrgF&cOb*Gg}U6v0k;bFq3;O{hmOo-pnJhwPFbz4wvkey<5<n&CNJ}bCY{4z!clZ!)0|L3@nujoeLq!&3PXxxZT5$y4cQWEeDV<(z9EFVOIzW_@6t(b!<EleLyk9Z#j;aDrQ&Q1VQ<LWEnFbL+p#x_JC*MJcht~QZ#VLN?b{yLY(5A1I!PFkk9Fa>~~vZ_{iM8Hm-A-kP{gq%=|iVl3PuLuw}1icFNU7VpC0^UVh6J(7rvw#~bILj%TLUO*I$!X_l%t)9Q!#-%?R=wR<&qeM6!C=wK^(7!)z%zN#D=4Sv-P&-HF4Vv;B|KPZ=@VI2ip1_MJ`v>!{m_=}A4Y@8IXK0eEZsJXOL9ii!zIk`QT<p)&sckJ78IgIXpQ0Mw;kBmz?x7+Y+cdD#4xD<xz->fbXM(o6sSYyX=MrqU5(;7w-JmNCDQv~IWm-LT9(m=lK~_c)#@m72iVNlNm}+t%)_nzU4zq5!1l^gf%FZ{iJZW;iIAhfgjutgIwR3UUvEZDqlRr#*PR&OCm=SR+sKBm!y>wmt1O74f-9S218V(hDszmw@W)r6K2W|2Q|%&T;%cv)2}%R}b`UgHG<2AZY<4rJ6)3SzqbnMFlZj0H{-b99=>)WNt)v6iG`iY2)*$c7IK>kL%BKH<#KqE)V;3#_e^}1Q<Uo2yj%DUzGd}}_R6WBn>sbhw16yUjw?37soVJXjd#S}y^+{M|Cae_*h^38<1z6{T?5=u)kRRTF?YG;_XTJ4YHF7SI<+!}Udu`sykzD{6n8Q?k-Ucc-2lKPI_uQ=mH|XbyhkYUY)WK_XzETlFBcWPIVk1{zH!*K(Zt>AANDS!(lHwmuYQv3FA!z)2?#M@hubCjLu!^iNDip8MAx1tRl^D;6u(6%6JgEW}y$f3KOzc>O^&DY}if9C5AJ8l9r`A+g8S>HtIdu=CC({p-J0<X8rNs!eNv$-;?wqp8{F}I0E<%u4*_E4JD*VN8q>)96rRz&jb~8A6f3I+eX(KvW-fAOKJ#i^wp?UYqjJ^b9Uv|Nfayefd*G6MzY*<ir72uAp%E(3}TVZJ12l8gLQzFhf9D<+RL&6JR@dn^&1SCisp0=o(6r-V#*RKR6m>yTVIbyviW!pK!;%WE#BO>XG9lz8|!B@r%r&(FCvs0wH`V@Y2x^w?x-WUT@@M5P6{8GP<@j?As+KAOyl!B^A$bAf%O9QvQfz0J4)$Zj8uo!i$tM^=@d`@zU_Xcrm7bnr7jkIvSbooYmW_1T=UA4RGA7$`A<#VBfW)iad%DMV)_p{i!r?*Y3P6kLTE*3?iDdg@*M;FAswMhwGbjWp}eE~LqB(Jm!q+z-yR7~iJa}`Tekn^CRlTmsj|AHfWVl@bfoR`?j{}XsJF?MktDc*Y&yazsrY2yMnyw<6WS3i6C46hL@4u@?(hf$*+{@%IT4XUHXFP%?$`X(9$nEBe~OC6j56zt3{SL*)>E#PIE6B)5S&k9)pN@_oJ`w*d1s9wsdKnAv32-S;zABOeEG`wc&gdNt=irptrED0(ytuoz+F?d0tKK}(t+S1b3v((E70}OI1OWetr7okK5rs00o<qY%XPHPOB)Gw52|BJvRzLxfvQ9X+1VgAGkV{|Rq9Y@-(r7uIErN7JAu}qI9GXkwOmEihix`mtxV)<9lg`i^t;(=s`lQXF$qh}l|g4m1HpY*V>9B)s^5|ko!Pt0g38N^=7ESm?$4^s`4e&FsL9Mz{7cEZsJPYf3N{td#9o{m2T?4$w5scDcKD!MZ(x;I-)EJc3Aa3YLmMs%)CXn(JO6IHu6iDd8+HpT7b2CF}svCD|?c$V`I({nZ17h^xlI7`mRFg{9XNoPb4z=$~Nn3~=);kZeola?e0CEk+D(^RFeSNL>cC273i3bzH97zjdb!HUfX^`1(z4$tqif=x{O_t^q(jLIkEC#D)QK?c-)fzH_{DGkg0Y@NyuaGU^dLd+ABITl8o3}2zF{E6yhjw)qN(Op?XIW!Uo+PY&X5^?<N5J3FKI{d#a(r|FdO4=E^gK5EB7pW8m7`p@csR#Dbkjq4~yFmqV7T#`1ms_$?&Lz~K1I3pc@jHwrvWUB7N@cVaLQ2|87L!VMT(ujQodI{9SmjBX?|q*HA;;^?PwkLz`PU}R_MT|6{`?A`xA8}glOV|QPC0EXq#;=P7blp0c_$&w4M5Q5O->tsMfa5$HYbcCn_f*q9W@xZ{QkVIc`J)Y;y+YASW(Ivb79Y`0BXwx=JNR(xVv#hwOfV|V}n(g>s!70y8lP55n>OOuaYZWb{7dXh0)frEj18(W7x=nkGS1GMHvGaNC$*6Sqjqd-8QeEb>i+fE`|YNx2yuZQDOkEwdNVnMpem1^D-VB(`39_H;V}$2%Nh(R_4PtzOerx`&f7S)-oOlmbC#c@1aV%+yp%vW)$ZLdZL)>+nEiJ6f9JiY1!yV#Z<eBIkZLVs$ewG5*5b<S=Rv{Znh(zns_!n%%3-5eL={lfjuG6WpHBcctXpcV!A1DNG)cobnlO|%!o|0Jt-GNDx2dFs_^{N*A}qG(J@mbGc3S8TqS&(ImrXcA23uY!dM)XVU==coMbz4zGTZ-RpU>+$nvs)l)99hy{S^}*#RP@s<?*A%m)*Z3jAEjmw?(Qcvvd}R0~#-M6F$`2?QHOEy#xoqPW!r4@hrMn8sQ)q#P)+MZcggkzJN-{h_NC;OFhal?S)N3Z02tizc6tvRkPwn!U+F3FJv6MqOAN14lUe{VQld{3td!_)yCV&A=Ed4WqFW*f5pGm|s-u78#693DBS1ZW6N%6BBY}52+d{B*b!!Ns>f4pT{lc5k^$QXp|t|N<rfWenqhS7&4bbr%g96@Sf~B#XSf#=a3SIk#fR<Goh}Vjw*>YT5!C=te6|Kq~C43?Xok1ylI6sK#$qk%KM+6`9!E5B)|yi8lZanoPf%?I-|IgU_*arH2FVfIl6N#8<xQ({5l-i7t*Eb*!8>{g5b#;K6O*-=07UJi#{Rm{k(WiNV78YR_)}n14;lu;VxC;a*kuKW^Tym^y?_=a&XBt*bvDl=O{t=)%hB_fdR-ov41=IaeHxPpb!}q46}wptL7kLpi(OKcfV1AE5&R4Q}Ibn@kwZ?BLE-fHX!NuS_}RU1@7M116!BFlc8dQe#+BxK)AGcoaN_Okv?zAg$1<SLz>1Gg3{>K1-{XEhBoNJp`e=FDLXHWstCiOw|c~E$Wb;^BbVg0LN~<A!>$a&Q!71uloavLKuWUSG3}o(Jl|<`Y83^N)~kcR!?JjN<#d?tfK-`FAQ2m{qh;XzhLGYZ7~XJ&8*p9>{I?nwSes=WXd#@sBvajszc57BoovTTQ1K4zdE%^MNyXH+L$SJP?rU1_0J*tW7t5WpBQpskYoLq1z;~scWB$9EpTF4epSs#Z^H0==15j6QK$pT%B2E437-j&Utc%Rf8FzY05Fbm+YS1Yrb0L$r?5I>120At&&5pe`)`DQ?+jf?WN+>!<C%(+UTXAAmd0%w-sp+IcSA9{@e{-ycbF8Xe!=F@RHq@@Bz$-J#M`*c#@2(WX^W9QI7di(HaMFy@-zq~w0S*AP4#r6d-{Y?s@FNNcCj=8XZw^f?i6tJFUrq)09<pl)g$8x!6u9_R02luSdq~&Px5+4g0`Ds=KNUy}wV9N5YdG;fCN+pG&<4ZAn1mh2a+Q2t<+|{cP5`L{Sk(gjutx9k@>ja~6GHU8(wKEGRMiFrx#375RFg`&R}lrNhPqn1I|?3nx_F~bY~Go0^XzBOem;wtXV^h<tU&vS0Lyz^4qoi<m}D+tio1%uPgv<<B05)2=hae}pXJS3Grd#UTEiUta3^8p36)*X2Vyk`n`p(!R{*?=PY(>ZtIXBMfk=T=rn3|l9uTO2T*ZvX(8#=be0II=sokI4k&b(7n_t((XmqQ<Uhy28PG$QlbDLb0w3-gYh9w-3P<2#LJJ%@(gPMX5%fBYE6(QYw+cX1m9JY9xbd3fi$1&EpF<rcVV4iusIuoIG8%s=Al;|hc7>NZNBcTu6v6_$nF!Pk!p@x<`=I-mRGNWB6G&m@QfCN3sVB#im0*q%^R&(!#8f(Xi^iHAuYZXR@Zn7=eEZK9ETtXkYqlN6ymN;HTY~}~)CKL6yFQ9-b2tfgUJ_}zL6Ql?`!FY<?G8Eku&|k3M$~?gKt*ja&r<@io?zO~<NYODfrweFZCBfnE@PVmSCfLRxcAYAi?l;<#Qbg~lyO@f?tF6eJrC6_$A$X0+#gYgl5HMxm9#zJ)UETZpcgYS!i!*qsv5D4J0A4}|S)g*JU(l|a>K=^Z=?R*`y<-s&Ppws?$qSZ_Js5+7PjHA)POs1C;~1W2pKvQ_q0jh}=Aqo!8tN&-x|q!>X6*kf5_$C6I20U5F3>}qHMO%mu%hs@#+>kghjY;|Z-<7B{zhdmZ<n@QKe2E7&qAx#j29ukH|lj>sk7rTVPVMoxlBAJ3ApB!TBF3nSpue9l^>2B$0bS5Y#>%L)Ay-zinY8<`xh9`Olb>1TIr?`2C3qz20h9(_<p)BKb6u%17tZiZ>7ooDxB~~!i4hVz9>fUC|PR9qWt_a=G{U0v&ukS8Pc>sabYq{3-Gr-kVI*W?ig-t)ied`Jz}R(L3F-j6498}iq-^glU?XjZ>xl6Pdl+A4Ckm!o=`dheJ=mj6WzBGw80FoRze+Tw{}}sCDfr&_~&dBLH$Z-mVTXf`k=_h5c*W>hXLs0$KylH1zY8RlRV>Kn?jJ4Aw)1L2XP$s;-U8WTnhRxz21CrH#=9j3wgJ^;5U4S{K%r-96K9XmijoX*91Ctrl}6g%Y-d`L<-`&i{WrbtIjk5c-(u@V`L&+1jaLnMU4|10Z?Kuy0lR)b0(0;q!`SYmR*p@w3v@BBPMX0{DZYeZZe+PBT~8c>*B)ZSc0LSdCo-$$?U6xNoq(jqU(G#_ntIfa4mua{>i`Q-@!QEqpf8TNbs7qf?Ch4VHLF%iC8D;v_l3o*&^`?(G|AaU37j|&$wC1VB7+}E3)a+k$UCJb>q{A$(!O=`&H#N3t!bC>h7z+H;tIR%P})(m+j9-hz8Ea{DHtz=xfsh6y>=rYhs?%FV5Pm{vtx&5hn5(N&ttLskO2a)t)b{&Inmc3;$k|Ssgyevs(dXhJ5)70gePb6RfJEYxLkYB-eP#gnlx^Bz#mVRyW(P9WD^<BmVL3ibHl4TVp$UhJ6q3X`$9W_zLOnIHX>ZXTD6jN`i_cB8=xjQR?$JK4a<HpdsWQ)&!yZaa0uH$5g8g-u{OSd2J4IE<J4})9Yfu_?{}#)zfzm2G()9{KTWnCrbU8jldGQ`bt%SrsG^A_ePmB);i92crL?8F%eT8)F0Q?L3(C!TrJMTHdT;DTz1bL0ZBwZhlCuHUd->smj;a{Fm}-(Kt6J}YdI~&D&tj&T7dIbvN1mZ((LGMOg5drf3J9PZC*erwX-ODT-AUxfLEqPEqMf2DARtDO#VAu9X-ie#he7Ol|LuoBEU<y62geYm*La#mU=ntrXUvFpZc6eAkERy4$}5?G~w#Qk~?(9uU?r`#~!!tex>j<=$d(57kH#Wv8jPjsj{l@s24qhdt<Lh(Y)ji_pQX^LdoWt#12%ID-2K$DtHMLQ~46QLj<NdI#bQ5EQ6AaaiGP*Ajl&eT!H^eG@+iPI>_)~#0?L?F{**6e6ds$DRG|Te?~=POM6Rjb@=%s(~{XaQ##^a8AhCykr+Kc<TlPsMbAHFD@%p8neI$(s$OI82Fa6T%3iPsDT-+PN68K2RneR_s5JfW!3by&PTo*T>?;w{tt|7hh6t98LQTX%ilag;B2efciFnGiU6$1-n<}}9?uis4<TVKL5O|{mnc4XE<hR{O70iC<*C+t>H=yaQ@mrf!$qnjz1I(mq^z(2x1S}yYze8iiqAh4^1A&5DODjL79s+h;q#u=A&ax1g_Wm5I-zAVa#7=6NzqBNqi&unpFm$6PcKrY6x9BHjksvEa2ktKh)ei2}9Yl~#pHQ5A065OgZ@_QT%%Dpcz0asdO2}_nv6qS+3d5*ZZ3E1kF7)-C%axCZBra5iVMi-C73y6v`r*6m$N4<5DQVqGnDGmEQwq8-icQZ;>{%kBCYU;=2Qm1*(##NgW|I(_@o2A%FuqMctBqnf{!<~FTm1L^sr;>?D*6TS{u(m@nuQy={0{1!JWFlHx74+tV@fK6jKN|CQcHOmu`e`Jtg|i#ucd3DYvk%d2zfCqc&c(9#r#2)#a#5qr<F#WT2Y^Zjy_E8+2Im`Mlsq1nX)!`9aaRr!~*u<MZVDK(j^gUIl5eVzG8t7$~xaH=%lH^KLpq-n`^Wc98$~==;j1FFfQg1JC-y$fRQ3URrP2;!{gioni`D0+l+E8W*{iE>hO?ob17QrX$DEj+&#g5jKd1f-F~B8IDce_LVqNt7a5XL>DPIGibD55D1~LC2IpqPMd_@swbz_ug4X&F8FX<6l2bb{s8eiJI^n5)!VQ5IE#0<0dYkU7m-YP>O4a6axvs5|8;DpxpVMq@F=t{CgF1jMO{W3*`3*{#bYA`9u7c7{eqtOJu%xX_$Y?_~RsOBi46>Ky-J$-_L;dMP%}u{Bs3Hy-FwD?4GNym0)!-8AaSw#h;VWUZMzY|8L;Id6QWWFD1m)+n2Ja*6Z2!f%$*`5mSoe=`9d3|b*!egh$K^g&#y+G-bG;;Hht-=2x^#8H=D7UPm$je>I6{8r$4?$V{I-HPweY#ShNtun#niN@7&B{Uy9lY=HP-AU2JmD=LE!*ocra+XIt;~20g-cQt;eHUrsTx6!ehE-ghYgTjOyAC;RffA1@(lQwx!DuLc?3)(^_#HkKn_y0{<<Rg&urQgVblTb4OzUU5$KH^EEfI`sNO9%JxJd;VNm$b;)09ys5X?8hooDV+J2^imucigVE#9Om(AmNAu2OK<jm00^AQ+*@AWUl(A|FulR=dPDzPDv_)`HYJ*Z6;-(f0XVASJ-y#Z~&;#1*@-U%zADMAh<A$Fxu4`dI4u9gIiYb}eSnTOWMJ5X4d{g))h)kz(#A^SKQQz_6JPZ~tHRUoS*<#)Z_J@%Y5tJ6ME8>^qs5FY^>))CRFr9g>@reu$mS8zb6>ZRCMTW7SymB&>`68)Qvg6QzAl?Eq_Iv9)04VmA5g=vW0a=TiWG97JL7U|aFOz$*H8Dh6h|{AU^bQLW(CC*6|2H8T%wP2disMUTWUSUHj+2dNs6#s?vR{a@_sL5HgAQU<+Pij&#pkO}aI4&VSyo~BKP0#qu2~2X90-2ZQHEu|-vYaD3?jQwB-g6}Qsx61>4z%JB=aOMHmn?CJ#lXo1dN3$1cDizm^<0$Yaa0DBu*40<TWC!1Mq1O@+(>9gv2*3%zde8#*rBP*_g-^h{Ira?yUQf34a0>7$6ZBOZM-tSYm;(#=lFQ)+_zp2coF6ybJ%gdLyQ;H0)d3LX=bL%m~uWh$MGJuzb}`Cou@8D`#tf4@FrvLlRPq)}E&STH-j)*Sd1kr;N}oRmUp;Ok|QgMlb39;y4$y1R&sjj9~%$BZE1;ebjkfoz(9T%$Jsy^=~&BroB}q%)1*|N_c7m2S0UYsHE5Vq`0kG!S*S3L_a#EoN>9aigBlTOGPl}RyP@|=SE(IZ+>m0FhF=J`j3v>o`&N;?l+7~(gz*V){v2yXk~-FV`_1`1o{bfY{L^03H`Jjm8!-d5L6335^UgkFf`O?%)rshUW7H=M=<XofuzgLtTNd1LSb^2tOm`Bj5IENwd-dGu(_jbGEv6m2@D5X>n;x~-jQoJ>FrPz(TD)RantBEc_xjG4@}tCoGq0Tj4BF@Oo2?k6rzWj(kIFFDFPy!khmD(yFjz0o&?|HQ~Gu=k2<+x4xQ|`skOGwx)8Hcqu{gFzVD{<#GGfROEBNa`zV`)f&BdX#(_QjoLfU-5nLJtRl*+K4*0`MTBuYl$|CwI=tnSMD32GmI$ssa%yv>wl$LgS+NVDXXC1TsZPPL9wmW%PrV-qy`z(9=Q)+hhFUS2n3z?+IdLGzxwNX-vZJH=>vdIeM6sLc||88tHTcXIfC4}*wa9v)-kp(D->%!D<NeIL_-Ba{RkjKDcmchLf-U|EUI|j!Miz*I|7QI>U5s!_P-&`5g(`rLd24eF!7=nHnjV1NT)^779^3)43sUP`$KTE^h@-fVy663YlVS`LtmCACjN@WJa)MOn7$5BOgFChla%FWeJ6o|<e%wBy^*vT80rF%=aF+l|$#@(>@x$mKaP2Du(pjvz=znszE9e>|-&qA8re;rgF8ZL@q&xFiQkeZv%hA>1!PAmIo92maJPUI5Qb|Sv)olrVSm%kTP9;vb6|B6nl3ni9ZJW!~b`7qbt<-t`vx&_v#%r}pb3i+GYM4vtLhnnIPDaPVv4wy&tZi}N;hU#U~FLhLAvI{q*+zrn!^2O*$K4;j~D=&~ILv>5jMs3;lx+RCJOi~#goyg;p3e-g3tJ$}qx%hrm_yJ+jL>Z|0%wBFi&$R5hObhL%Y`S?cvSpSLo^)db$#7bK7DNPUDbF$splNYhF+}2OOB%klD>uarm_Zchqo$FWiWl$Tln7}vPYFIL4&Gk~eY#w@R84~G0>l^~DCzO01e3lf9KhJ?VHlHzjBR5t+&##%>Z~Xl%v2izoDK7QwaNqB?TJYMAoc$N3=#6#LOe<YL=thRz2A!6j<$nRfaE!y@X!xgh<n(JyWwcDu3y#SyX`+IQ{CK{(@jU0T{x%sRy9&jfykfTUkfgFFf$Fo_sqUWBd*V+*ISWxyz9guypVCE*mm1Mko^HBSGr8OORHqXN5d)e?_l%qQ(&)lF`t<40#aGZp|wC#w-^G=IO^f<_<KC2jjNb5azN^Z+3IUU(rHOO{|j5vJ~iewA2_g0oewo1tR2qrNz!W-V?UF+1!9;Oac``QLFg@((&m}>!_Hf(jkviIO7U$dVtSUHSyQgGGco{95P9bDyS<p$&8oP0n*DvkG@dqA(t~98=DL-u5rO6Qs&?~`LiFyD_1%t8W{<J#Rppzm11%YLCalqP&%`x@@phSTt`B?zlzu=?8@kC0?m$=<ChCs0KY*>=BiiJF*~VHYS`O0r@&rQ`<voS~*$MI~#3KL-ps@5x!J;(`b(XeyjwTSPI&FNFi^)8Z!boKvSHho|^Ax$ZOi$g=X=X`{!>H!_1#IoUmWX0t6b!!j{N&~g@&yX0R<#q!;D}liCqi5}CA!Y=`Au5D^EID@l<pmqt+nv0<+JM3#S0RL^7TSS>QJP=Jp5V`)yiv8Pw$6_n_0iO1fsDcZf_T50;?6yMfKouk|TNrVp?BMxj*BD3*Dm~gaMQSnSC!|RVuJ+*X24xf-0L6xo1-9mSIo{QUE7`(Y&DBnWJokK!qVGmh%{+I<p6W6^={3S(e1X1&z$){TjWncz%*yd_RvW!Sh&Ba-6p^Wvy()cJdP6kC|bd@>bz|$w2=BDri%O8JDIEeHB*~sPa5n00qL44D3u5$##HEs6*XA&=VwibkJUM$QYO$%DLw7m=hqP<@=OAw>xPkBHr^v#0mOD#J6mX)o{6DkwVSJuH`_K41RciP^pkD(b1eST>)kGf!hfDqjX>x)C4`mj|v#eO1N^pq%CrSdq@dR?-7Gla0*swX$EMu%EF(K%AxF{7ym@Obg@HRT!`29t02t`@=r@T3cJ)v)B_G#>=?s6SOc+`gj3|810A$OIO;Fy><dRGju*Q21!@7E5WSg}(xGo6ZidATJV0d84f%)y5e>}ACsPYamy~QUZ*kxP76}IQM-ct4Iu44X0t4mpJlcONl?5KqML`*xd#`*pvrgJt;P~B1RyBfE15yvAhdQ~xF8?=qS(foOT!M3G->MFuiZO>3AMMSb$UtI$f#QDL9nRG@{yeIN0=J4YHl8BR#xzT51A`0dsuYHd0CJ}Bo&VZrnx(IUj}glekw23TqS3z*obIA2fW{hT$@A6kDm9&q1RU}*lg90t^78z(KE2klS*X)G3^F@A{D7J+qEQK@l=a!@od<T&wn+$YKf)Ic{EJb23B0yh)YhU^Um5|CmBB;Va}_<%1lT9tKT&`u>OzUGE!22&I5SS*YUJtN&AdBiLK};R0F|br*^Pz=(xC;nTzn~!9|MEdz4(Ec$Z47tTy)BO+|iRPjap@d;ee9j&6~;%!<17B^6+>(6OKO7`M6H?Y3@jyn|X&v{3&`S`~aQ}G$+buGKmJ*nY@&_5buCg8Dk>75?ZWXG>?6If}UL#qr0*t)zARjl~k;jS{UaO$Z%q<ry4a4kgqK|?VV$9G4oma7}TR$Lnpvov}*(tEtiIzdnXNHFl<f|ZVi!VNjp|^mM)8HONx9VzzKD{kfVGg6qmlZD8$5v&J^}6tZzP=Et7t5gW1}O&Z!;VAP-E$Aoi^pONF~RR9n+OcIP#7YfJ-FUPZ=ers$iEdYhHw!pdDm0okUa(wRyOqDwk5t59x>nMQ)bz2HW&!vv$xst#>r&4hcHH0==?{krVDrb3D`P~)!vvXnYm!nsl~YwHkHS>D-G{fsUu;4PM}i__GJS@4ib_dWp-E9a`H{A<zptpqc_2+aNSZyLimkGxRB7bIlWkVb0y%I2TE(I~My3N~-os=y~SmELSh$lF=hOq@x^uH*YaxI<7-$UE)!!2AY5G?2a{hC~wg@=B1p0{7z=bJLVN4O}sOz-o_`A<fM@_=&W^h?RlP<}AX`W*zN4pPCkaYKVOC!>uCySZ+>Ejd?-ybR8tzVHF7JLZ0)6%`0DA*Cr&OcNqt6jOnV7TINf9JG1Iut0s9Je7qA>`5VMvFoN1`8?h9B<lMu-*E6kE3k;DN*I=SC)O4Eq(QY07B^k(q+DBO1jjie$lJlFCH9a=7Si_+_s)W=L{DdiMY=LbFchlUDQ@WxVU{8M%_wpi<EH@-lmBA+~3^H~&5p9oggGr8dlL!%7WIvi%k_Znq3r(}@H{U%y7_Ti9!&8O__{H<!UjuC~r%p+Uyix*zKf)t;j!uOstA0Ef<Vlj(EJ2T+IC|(#W9V67OW|%F<#1#})c`91V0sE`IW<kEtoN?F-rPd-Pue>QJ6T15t@gr6Of?2+WCg)~!a0yZU}hDkYB&Kq@N0Ys0_o24kp9BImrSv=HlgW$VYBj7zmcExQd)R=4Sd5ZwfGaPe5fz{$re~iuHli&j`8B{<+}bN-7!GSuf#^7z_EW!D?Gdh!=k5mL`&6aPYt}*Xlm6(XOddKw8q4$Xw-sRUWFa&c?#Z47*{$UV~Ku@9HR0o`HL?bEX_6*CG!f0d}3yX)L?{e$7y#zcMJTt+8BMLI0*C_t4l^XkJ6)Gp_kytcM&<M!4UQ52Mwx0@@D&tG+-z4jTffu+q-v7lsyJCWh)>^dY7eWp&vTsTvCFXP&Ssz{W(_rptpPk5uCi`89K6~H6LB`CwOe4!*MYD`64K&wcn}2-#Kfa1F9z?;R4MBM<wCZ$+(N8`YgaVf&df5_o1S}&h!HZt{FE9ZAT|_@FUUkj|P<l_)u>oWnw$Jus!QqOiT^UargcyxF8@f|Ju-vxE+rGDZF2g0T!NUqLe>o@+XI*ig!k(Nb1b)1#dq_GDIgb<ndxW*U5c~@Hfzx?fC4WH`p;@#l;U`gS{(5Mid#&J?@0KwrTeGf~~}=_~&Jv+G=~SB;JnUo*kEgVXa~tf)MN>-{`$)HSkPOPEq6H2*SCQM=W?d-(I@9u5YQss8s}APOi5fi7OC)uG4B)lq6S%#^(SXJu@Q9gcRO;13yn)9?KC+6gl9bKG$VB9q*=$r!Ixi8}P~4T7kWc8m<lIH`6x-+FElONuR9B^5@9G2|A>uzoh*xghI$k`8$%A%l1>Ft=ODvgHFa7Q;yb&2M1{eL|{u=eV%<kj83F5+aQ>xV~uiun3AK%b6Np6U`!u6zL~TqrfmOOonAx!U;w525yPx>>?9<{@Tg#*9PwWwGVC52G?b%Ez9r2}m)rLvlUW#v`ZqwS&)WKr(#$Y#82k5k^NLQb8l=EJPCjuG$k=uzZcJNJ*~w|FtR_BTEKAc#z@nK;a{~oHK#FN^CW34tA9*@rQo;xMV$j?MU4Iq2R*|vc-b?yYH?W7R3@XrcDta`R<5ZIlhs<L|8Z3Dz$eTy-7PVa{R8vnUMa9?Ei*2w_oYc?EJ+kA!xZlF9U!Wlq-Vt*F;K@qc@h$CCOHvFaJ)`o|!;uT<{~<T7F|wo+B6Xgb=i<b;VK(v+KE%tv=eM?9y9JT8j!&1asL+$8GUOGG>AN^fk1&Hv(Ipj2j*H`sv9YfL(<u;`8Ujb7==O;)&|yJuu!EU_M3vdF9@w?OLFlx6ULX?|3`Vm~lb6ZB-LQ}=G}xnZkNF{_1|<yD=W&Ug$H`+S)01g!n6OHDN)2=f(Y4xGA#3r>{>^QN{c3mAZk497M&zmj$QAgB7|fs)*KfyKyZ=#$N+Gd<2cnIvJJJK}OzG+Ai`RssWY;=@3YscY-;OFC1=QODz9&GhUhy)c+*9?f!zDLaBAIt%;l$v=o0ne#GY2%peSb2da(+fN;zFA>frhi~{~=%3hX1-s(S2L&RmQZSzS@Q7yv<C}W9SOgwL?|--z0`hK=BwthaVi~&OEr*TVQGL!8asB`ABUf0jVe%PjFdte@O5y#RvV`3H`7NL4mjyc|zk%w`H&*1si|?KATg>mn?<J^1#aMsPr(pu<|emDoy}*FiNN_y7<}cjDw|?+L@cguU)OVwjXnC)V{RcAkghj<QJ+@-Ygg^nD)+kSL9f6=2wlRAbfsepoT9V>a%>chkQ?Hz-^DJmzAI+v$oaxWMcvIybp4kt@m@L8)?Zmd@%LoI9&;l7n6Y5%H4&f|M^#5gxW0bI}&?8r}=(Vx})ZYVj$iP3XpeJX2=xw<eXK^g;gmW2007?4yRUXXxYf-TSSH#OQF16z%;<!?40ww8*+^N-)<s#APnsczc^!#d@VMoepuuGJOr>n-(cCN#UItM;#qtb!Zh{A&R7r6W46qP_r}mN>m3Qje2st{>0OD?{QKJ9wYdlv7Vf#=(V|_2pA|=0m}Z8DrF_QPj{-kU{9}*`ETt(O|71Tj_3?p$Ko%dDyPqS&s1l!PCG&|y>oBM~PYq1{Em$ur)c@xHeK?z>l=c5&b-(x>y6rQ?iaqUZK;;km6eJ{_P7s_I)7{tyHqTe{O;7F9-wuYPKT;)#7+qmBO|%if@2~hLY))kU^{|pw!<`OCt@=rV^1!eUA<fUitWjujNczmU>--Mn^LM{?U+%KRK#7H|k@U}~7cTk9XAcrpcMP?G1qn;l^VFw8qby*`4a3FrKk1LJia$7p*dUXO;cvv`&44K&%(JYH_LIbTSJ$Zgk-5CvIWC<+vwJJrV*Hko2i^KnFsD99J7+l&Oi+OfW1IS@lc=8flmx+R%>yYjX$ifXAYg)D8yW%65!Fo`)L`*9gfq<wkLPT%o-~;BZu!<Fbmk*X<RnKd8jG;6!<Nti{~;JFLH*?kIO6QXlp#xJH6heFAL<1vg?}}C&Dek4^MmpnKER1)^(T_<^sUAgodm)Affh+I@jraAMO%Q<5fN0X%tLsd%UJ0opR$ywZ)X(0#(!6&DIGafRaedXiR-M;vlv!f%MclXJk~|uJ_w$h#^W|#X`)MBMN!P+QvYj8;Rz@guXR0HN3E2Tk0{;F?OS-S4H$JPRS)z(I-_{~(LBOI`i<0=MAHYWIZ?7fQ1){|NvMf-uHXZRc(S~N;&lHg5R>}}P6HM%tpr5|C}Nh?Z)?PNz~4}YhYOY^xp@0c0js%u^j<E>i7ex1f}cXA!@KTTvy@*xOCUgOt~{#R0m{FA9syOk;gn=@YkN{@<=*Xo+)95I3FT&K@90KRLIrrEhqKOlXMK;@Mw=yw&Bf1?h0POcf9cN1rZxx!wmBBbZ0$hPSCTSb0=<Uoo-I#`66Uz7<YSP7Hv}l#>jsm(ndqC`@`PMQ%HHU~*R^yOj=05y_KL#7ew(W@_0rhbp_LGRyiE6U(G8QXVEw}I$Nx5s{DRLlzmiWKVJ2x?3d+4SurxIU$_VVJn1C2vYVU?@foA7Oa9z*jlaIgG!d}NSw#GUJK{pm(D+u?jeh(6a=6m3iLJOR4t9tQZS8~4ScMA=YM4@**7{J{m4E8P?jHq*W;bDF)%)t@n4qE2p`BpQ=%c|yW71j|xZB76UXc_+aW8EHsc}D@0zbXjG%5@6%j2)NItOHwWoB?>hP%Cj(Q`INH9LdbitXi6r8OASm{lhc^z)AYGXep4oM<ceHrh<kojI3ow`nMsEQ|ph6$h-`LDwe!wuS^P5Q0x=S?$+4yL>@}Wm{xL_r1W5Z&V7<QZv*dz?13L(daauFDn!0(Z$WnCaFruJZ;PQ;;*J_ikx;v1sH`2G`-Swtg@bMxxdRC}db(+CPbd%LUVmwC>GnzMr?B-&@@^m7p0fr-NCr5noS9uC>o&)bex`YxSFJJKe_X*@Xlo91ncj<wpc)wg^%Luj<kePmZFpcTz+Z>^h9y?3ach}T)?st$5Upp^F^^D{Le#nBWrD~q*QNoeqD$yE!<GeEULr>aaGTa(+0JzN6#9<?c1Q-7Hp&CN1h7mB_~RpvhcXG<GIur`mKGm4g*9$_1pHx(kvwx5m%(QJ0ipvp;lyyEkM@s;P*<yOO!SniS(?<be#<xsy?jk88*#&sY`QQHhNx&a&Ej#4lglQ<F>wjnZG3iEw+iY_Y&@9u+A|{gx5FGYonT%j`eyo>@)Xnkb^!(7TNnV&_>;>zHoljGU{;g}Y$NYDf>_ZJm69<{5XP9Xs4bWrGzA9TEE|HG{9M{HF~sF`bwUV-c(XF6tJbWMANRWF?vYL{)VPz@z(k$kn&_z0{X#@Yc2UjOfG;>oQMDojDs#NldyAq1w%&Cq2I_Jhn1xQfHy=B`%DPC!-ib-s%r{CC28)XxisGt}C<`q~^=VcTPL30NC%aG9amW+^Eco>j!1v>O0Z1?%ZI3CrIuFzXjEQaE7cr8VCWMF;hhxWiOYpDDd1-%IyUe`^Ze%)gn<jn)$0a>8)gFeXG%qX;{k|ARj;-9@nS`cu&F)g3z7kdYJb(TCq-&DueF+@-v5SZ=A>MOwu_MyqhW}#%qC<qNoWJi{ZfMV8QYY9>=^!5O*98UXl3FY<eV%n-iyi_tK6qU^a2os|tB|nK)QH!G8YS!61ABe(tNSiY#4>k<Ec{ORzZ~w~qj`zw-%7&Q50PdE{!3?=IMbWUu4`)8^SZVI-Si8}r_$>}>%z*(%Qdv_<5v?56$K@L9<ce*Q0A?I@FFgQp-;~aRwST5N^$g6_|H-S8~y2<v?m=FL_!PgVYCx|^&=?ckTkI}n7R}!Bn~V+S#ds@m;6>Sl%Q$FfQ`cNpv3F){XG7Om%8;_X)&gT;(t`}no{wuHNceoV**=)C1@)p=qh$pS`Wre&{cyY(JhCBH#8*IPe;NFp)V6d`734F;Y=i{rg+dvu}lxF-~;h6gPxof7jg8UH*MEp_5=v6vCWkuIOZvT#@t*%is<rxYfX2aOMji0sft;W){3Ynj`;d`x#Nidz=OXk@?AOhxJsP9(CTc1F{zdguzoVw0<@b_!gn%PW856LAb^^&gZ6w$*iS0MqX0y}c%a=_N@c{Mw(uh3hyDqz(bW9`3zGT6iD*gR3d_j-Prx7AV^)st>4$kaAw^Qi_8m5>_igI4cX^ARq-`c9epSvnCs%)}ipA}qy`i3jL!@GYtQ-BNN~1i_l_e#MUU@b&N90NKMTE3;x~$s1(`Og&+q;a6=m%-nlAE*kz^)>-8zf7G`2-uh@CC}RH7LI8RomeGamtP&g~&VX1w*XgW=UqHT@RwB4g7TfsMrrGJ$`m9PjtKd$75hoZ411FDsGnzp$G{f5h*Gwzo8@^j3(q4byH$ug&eltcvxCg1qq16bc4j%=AXvd?xHuq8Bd>&Z;<qt^AZ#|4`mwP4u#9ug7;17=Q{4ANsDk#7dq22{J_kbd!9y^vWSi^+7J0^fl~pm7}^8_?jqB`_iwxu*|f07pK~(&$FoNhqj1AZRNrX>#2uv2-p_%keW8$J;ehCCoR8!S#coA<uEfy2%CdemrxCx2)kgY&cJEA3t<FHlq_EYY28B72dRS3yz;IBUVn>0BLSl{77BZ=WJK2Tb8-zCItZ8#-w73zAtnMAIFii((Pac?L@VkZiS5So<kk^R+OK%IJj@wY^eBu{`M;3$nMUS2HPKK@1V@G;7MP|5Kod~7p8zr{MjDn(7->Na#!PibPerVinsPSAx(l{@`Kt+X;F4dwyE%Qn1O|dgF>^+tkZw@nv(_ewo#Wb!dE4^_mf-W!jJ6!?u9x)>-$6=n&B}CMC>q+`=fNfWCJnYrT&+mk-B7gdir!K=e;J9F!)t%VTVp<Y1ggFT?I)3Er!gEiMbFfy~J3XWDhh2oN3Sim@@VRF?QPI33K-u96Lh+vuWS;OBCHbjIvPaXOjDR*~1QNj}AiM}r)@&|3!4yKNs_@>c|3-eX;P}qKiIH0NdpciwcDvR|Jt{?Sx&ICdV5(H(hewg2&QE#FW|J~LN<FEn?UDU&<Q~*20LusT0Cp*X1mD2wJ3!u^+NjZ*5J$Sug?s_T(ONAdR+7{E6x`ur8ji9T1)yHxQ&|<$i3D5Qt*n{T16btfBH=$pQ&dH!>8pKOAq6C-cXQITyP062ol639?ra78CCLaRrIeN<g7FmFJJEb$($5wCZ!^YmYZ1D)14Yjw{i19^J_k47&;*9_gq%7EZdD59=V;Gp8p^B#L~L54czADCr@5|RU|D@YB;}LBTr`|?sRq~3<*bMR3p(d57`mrlT-;*|1Y<N=A5EXC3`;ImFU%G&{zL;XSw1GTFjcq#QXtN>e;Z+r?Uoc#ny#%#UEVO1X{5FWh9Z?BEUq_!Y4O||2>D;i&|a41JB_9!21_V8^U&;{8LnG$oN&Nn?#4{Kevr>e+pzYZ?68TF;Kr2!9XgV8sXSVRp~21R83d8lP~@GZ&nyY^fFTL>=xqGrxpG|5$FH(Nb$V2hVK}TniutReRaq5#m;RiZ_jF#k5+8%&vdLh5@FzcmR!#k~J^T6y@-mbIh|fgokRFXX#KdadNk_*#BhDg-e1b3;7)}YMe@?ZQaF3>6g&&n%wYu-x=-1<ZMJ_O~Q%h@&19_++P1i#e&+t888o4zVJa%DKEcM1862l^Sp?WPxAA~~Iq>#k>WI2ls5jlJKXjuxyzU~dD#jrgXn+R%U??g5;0Qd1+sL;01Wlw-cKLEDqi^g{<#^nfp5ii!$V}kGs2*Ep*9r)|<=@FuM%S-g(b9zNvA+VXsbz=qk0hd|#ne|}<@KU)?5Cdo1JjQxc4k3*4l8wB@QGIz2$V6L(pk+0trQRWqT|>UZts<ob;S$F5nM#~Nbpct=b$kL#g~-9_Anl{lV_3}wqiGe#9wO=XEbT4`qjZ2;r$u`pOOw&gnU&Io=R#O`5OtMA)3LlsFVsd|m{UUjzBjkLFUO9kYw9tp4K6vhF%p6s)kQ{R-|u>9f~~*DaKpJPb<AsS=CA2M2!VQC&r0K(jhE}J7#s0;7NUKgc4+|)(e!j5NR>{>8pFUe@aSfv0_soIR90gS!>C{pD`YI{<|pYm(mXSX%8#!a+*Gk&XTL{XM-6-3$zO9G4K2qx<GyL&<xzxcbPmN>$lXvgvZ60SZjYO_*jAi#VPZzP9|w{>?#uG89ElsNyFKJsX>Gw!AEoc&+jRJ%wUQecmaNemG*Y5~_XF9ncH>p|_)k@}K)$R1THa)d4CNgMx*yt}Aa^uAp6&>m2+vhdC^1L}L~*fC*}P0q=zJ@W#`~Nr9`lM?Z4sKFOV+8vLJKHDf7F!()MD6iLRW?}n$O8~8i3j!Y1RA|EDNrbAXjL*d26YHTMnUuQc8vGZiG@sI8IAJe~7AB#bGsD+77S*4FIrg9cPTW<uY0yF4Xl;=-}>ju~54j6ffS*sC$%lmnfc#5{KjvO9+z4vRVbvj65fWY|lMBD@9{DK0rm-cW^{t=5jvNCUD>EkS#_0=2q{hENO`MYH~O~ZF(ctnPP^0V|;ys=d_!ro?u%?8Gu=yacNEO{b)$?KWR@bLar>Xw0gknAKg;S%#M#<<Y!p-?`7*H?|f+jPB^%>CoT6*nMZLy&dEpBOF+2i<1vMWYt=o|bZ4UQg(yr~pfQI*o11OP_Bd7kPYKZCp^TKT;PPNnQSqk30;83~l%ns1`}E5}=bP9Y4c(fpj3^K^{R_nxx<jH9RaguYT`+ew<@}<PDg2MF(W}AFMm0(+c?ww+g2!n6!3Y$UuceZkB5#v7XRZQW>xX82>nXKrzjvCy0Bm1yXPuz!v9oT}RLj|kfqe3L{oABy{zP!G9@!jBxXjIqBdE=NW;o%HjhHcr_orveXswB-MW1MRqKXX>U3u4CA#S~|DWN3yR#w1dSK4w+i|FP;9o@dmD1t97>4Y34tHNMIibqM{9^=lsrlDQj+md0hY~+g81r++)dRjAjz@K5l+R|gVd9v=2rh0QLQ>l6lZY4^oY6$LgCzX%fs41uDW93;HMLk5tw2Ub~w-ncKy=!3#Zs&Qo%VQH;U#vqtn@Pm>L@S^afQNBsC?MM2WXJtCeQVCz`)_FF&8a~K4`=e0?GQ445@*(INMjhI?Nb1`7XPNbDT*$)gf&=e`j<UbtSUuin<jAiq%cP!_n=GrbC>|MT3Ls9Raont6=DnouW?Y$+rvK9Vp=ezXf3<<NpEqV&{{Z^%CzitH2oJEty`CJufMkR4|~#!?NR_DHZKm`3bgK%Q3ygs8nt3WdQaENgZHw4Ipe-GxgL!LvI4Wt55y`iY6&9p?_`ENg5>&~i59`pas>Q>H)jm|Te9}$_u=Nbx&ha8FwVJ(8;*Dw?dVkb*?_y3(V6I*XVwsK55Gi;g6{@+aQryw&j>~eLxbnc=vpYuEh#|g3Q~0ps!%~IeBsthb;J#Cn#jTBl#BrtFkAJEm9uV?GZ&lv+o<E88tqlA9T>7Y6+PL+^ngGMI9LZqw!OpYt;2;TFR`)C+ek;YxS0XYdl3*NEO&xOEe`dEC5Zoj&LI7!K8?3=Uq_mj?UI{XWa!>yQ3aSCxt9xuIFIr=@ylQNyD<#Gqu64cFD;+t2oEJ=C(NCIy788Whg_C%Xgw<gqOlG}s{ySXRw<h+-7~+nz=rKKou|i|-u_@wlSyx0ERVfN)tVS0Bu7B-0~yq&GNKhG80L1fC#36~p~TU<2gB&(64(LW_P=zIE^EJ5N3sE=C*6iT?35a+fyYT<ipdn6b)-1XC}Sstp1=Aqvk*N~$u?47NzzU(;NH-ehz3Xs_==*+tSux?VXc6*JN=Lcs0JIajxUEBK6?_14!vPYI5gGDiXZ^=04(N2a)ujsknUi7@ePw%H`8086C?kdFBvR;X|hG_lvgDhy8E&`zFJYE3K7Wp5E#sJiontVtLq-PG*Bn4?-L0S!b{k(eqV9W(t*4}`D+?Y2sRi7L%i$JMb|hzyvZvM*M$*5>%z&KkWUNG7t`Q_AfPk(Wla1I1?K#twKM9uvv1auz$q9sDH$vJ`?u#nUBA;E5cW{qP+sG7E>X4GJEnyQqw0+7ekH3E8icK<c6F?LOnp_R8zK@aSewDY1~q@D4I<v%IBDzun;0;r<4YR{#?^I^c-tElmT$B&JR;~ex0bUP*aaqkp+f%?%4+NBNc3Jzl|8k+hvDt!tCv@YjuWy?ZJy&KK-bU=1{gp_!U$U^adfirsrTA^I!DA~$j+c=GCW)WiAMavqF`2w#I%TD{^OqOsRylkY>j3@YXkSFX{f?1G&gv1RtFZl1Y{k2V&o!y7ZAUH;5$u_E)w+%b+Sf&TlU2GXZhObY5lnbPcd`P*|*C$3Ek$s7UYz%RoiU$(}RKt{H~6KO%;cdiQYv+G~pEW2hs_Xr(NQrq77!X%>!qHO601B=x-5s1uc!p+Jl*rJs2VM=D$UBnuWLiJdw5nu|BM*fVFc3+WvV3(3=k^A!xmM3$v-Otl3!{DKIwj#IbrF=vga}$zL}jGs|Baa16(0j9-aTT9KW9!$wSB)d%+@-rea_Ko~N1;d4S`e6<jNURCznyC}2X8~d(6TU~5yA&6x-nEMvfKR>}^!$E#pdUy^{1>ZH-^wpyR)?2(kKRNY=y?BZHz664L-Rmbo>mgPu%U6-%&P2xtQSJ<P05DCZ&jwY8W#9KhOpnK>yBg^pS^K2;&Ji7o&Nu$?fH$E-99%M#EpsDRmD8Sw<(_Wpj&fMdT}22%!E_Z#3(HiL!_rU4GyogfJMPUdkvMduDx9EbMn<N@;PFg|DKRstDqSLO8`OHP5v$7l;qk7NLh-`{JHx>ydV_+KBxFt0@()d8*31%Qck_Oqak?mVFgV?~!<Bs_?{$?s_q=SRdgpU-o3Gh8#_^@o3q2%6JyAJZ`lHOKx}AOl*?8=b+&)^T0nshW6V8^%uRma-;)b1%WG+`4nEK0+ct+5VIsZt>f|MSw2TS;pAp5E>#B|6n3(yX)0#~5ty;}Dn#-u)E0R;FvzEDxGaZT&?^MiW!DgT1TSIV~%l19T|&-*e!aR4J!S>BZ>(h41BkN1}U<}ZEgb~EEh>)(h;gaMXtJ*BwcN<^74FuR-Aml;IQv0%8t!g;w6ik+@FjU<fm@rC-i#USC?6u>GV63>SHdwnd4VT})3y{X72g?0T0Q7^hz<dOg|P;$)%Ru3*J+8(a61A_%Rih#4a6w~<Ip+A6Om+0X6*{)e=Wj|>hf%hZv_q7JKmx>Pt$2b2R_M>t7{r(o5;#DGuIiSnP3hhXYQM0~Y1M9%nneaD&-3W~1l%R%Le4GiH>6~-U+YWr9%N^OR{R?qE@WDT!cu~7S$_jYU6tO7^h!ru9uPx(ijBxvpUe)bGv;dlaQ#9*d+2D&Bs5UOe;D*%m(4t#IZfAtg9KG~$K-ns3aJJLOzKo4N8xG^g41gS1cZ|JUJ~4SIw$8-l<GixkuMRkR&t!_*r>y3yUG#bL!K3g};SiM%sPQL%@PXR8#p%zR)_7o)bf0E-^=K>RPYW#^k>)0tVF_LGK8dJNI9%chL&y+JTE<+e3fm-zx@8abOR#<evlPBGsjwOCI$oXP#GQ^qa$l5@i|bnsbcWqM_`1Y%-~*8g4+R3&2yUTo4BBc(Vchz?$Sg~y&9W!w22a{jw}sV};EcMJKf5p~D{eWKNTkh^tr0WWa>U=c_Gn1ysXg_Z0$uZE@q2s+Vw>_3`=a+OK3q~Uzaf1YlpdYig<?5|avS}lBxcW=IRC55@*Uhsw*kzjJc)~1yy##HP9%I~!9TH!V;xYSXE%)Oh+>MU!&<x_T;0snz^U6yI5}lRED}-_M66v&t+U8Y_nTek^&Z5f_ZOzx85=<x%Gm`fRVduJFSW<i92u`{sgmle5Id6#@yD@1g-LS9jvH%N2!qAd6fgtR%GrX>o@Z^n_RGba4raZM#^H8M;yP3n>bkyLx$W^md);$-8Xak64Mk<#7i5M=1v^-kQA>byLjJ>Wsc(5&QIy6aUTrvagv_NqE)dS)?%82CK710OrP!^z#r3G^wFDHeM4^w&K-Quhdf%Eb^y+#F&J$EN?ZZMbr@Kx$e1q)<F9~+FR@Mt))1GK^&u$<b--R&xk-RXP>A{Jru)+_u&RM!%%W#889e6VJ3c#kSazUubdflH#7~)_8d75s=q88EW<m6)G?(L$wFKdvkduPy<SrrwT3mv$M4A8GwsF~Hr&wP}WwC3lS@S{!BsDEZ7_*p_@l&1ugRCiu}oF#&6P`W(;#Q<Zbbu{x+>8a+dsR_1pBuMdP=Iy(dSodF-(<K?;-@HaopBfPP-dMi7e`dTBK!di74bE2dIQXPvOaoY!Q!+mZ@^+C<Mfq8wEAc1CLNRjIb>q|<q}fBzhm&un@F|CpXy2n)LoAxMip_*(Cryk1u}ao8^%kk8c+Q7FQ{V!G#!i7T4f0Mz420@VrDob~xkS)2;L_CvInV=Iza4#5XN%_^gI@(Y0>B$R64)nO6$)x9tS(@BgGMW1C&t|XIhNM2=|wxlvhCv((gd|i`On2@qTC|4b+fV>rURxTOjR@%h4CF&VPt55JCsAqTjw>7%!XnBGT3h!Mnb?Y<Q~Q9SE-@Xl{-uB*eCK%nZT@TYr=}G?<yd$2hd9yk_p#1Z7wg80YHafptKjf^{<m&zSZl-Z<<QOH=q${`6fvt$@|)zeiKDs5MoE(s3y2v%8|^Fk;Vypd|Vh9<zmrH%I9rCv-FV1SN8bCRYz2cB;rS*i?v%nyVnHFT>8I(^?8*uH~lh3AnMovw}y_d024Kt;+k3z`0;>+UtRzxq05I@k<9Ci1_|InQ=dZmtP=4IpN$~p7bRddK%uzM)OLG>(KEZqcZVciR<UVxEr+&;Aa?%$@Qj_ym?Gnt5ejxdIGAV$et`MFdoy1|QC<36Kb$hlIJQq@V{_U{fW77?`<PI%b8q%U3rK2aj)mF43a$=#MJD<&ntXS<Ic#r<p#g;UKTZ^e`zGMuyVE>?nw~<B+_{mvpizK?S5;(aD&`DEf^8TX+W|cRG;#GOv;bA$(r42|QKGa31QJL}V>1__`}DRD>bTGzB}6Lc%`H_60mqWiHasp1G!+VEdNi%sILG#BZ#%F$b0ftKNNyHNv?=!JxDZ#vu*2QmhzS_>k1SswZbBr0D1KIRN=uxa^$9PoW~_R7oc@Tn>}#EQ5p}(3Z2%4@ePqOPT7r%6JCXKK1BB)L)!MJCy|LdR?8gQDk_?wnzGN+{Q?)a>qqgEKO|2+U$s+F1aa}JJE0b-mti9gtJoUviiy-)1eKxvucp&S6JpM$@rb2vn!qLcl;e#i?5DDhmVoQzqxg|`_8H6>=Hs`8&-fGOIdwMHb?^>s92Y*Ziy*A@{K#09~&b0Hd8Wy=n4DKAer}Zl6RpeU-p`=$5iAV`&R8_uG(XCq*4<Deu;w@Q9W(=~dhBv)k4z8<eNmBjFlfSvl5ta{dHKc*$P->j@G+oxu0BfCL8fFqU^s(-7?rCYe@KUgAD_N^W%Rsvr0xjnP^ylzm1CSm!(=vwMjq=6t+~%O-F4k-TLvIv<0pdJfDGyzM--k=^Q{^|lZM|xF^@g#+Dl20Zv0~#qOo@2%Qu>O@LpvpDIi>CqgR?<=gAit}O>!CL>MH{9wS^fObsHrOl_yrl@}l0-;-n<u%GXMhlrYOz&;Wua1-RY!i`WQzF*X8?y9#dOkWOlmi_LROJHULr5q7#NxavQ0MHPUi!y$P=VSLt3kD`pG5v|sGw;6o;dkry?CPo#^QS3?)o4Dg{&cYXk^?ku-P8`VLSytRx5FI6`ti}Xid<L!bqo5*hE=}fs@{<aKUlOPR8TFsx)?8@mv}ok>ER$)E=5pF2OX_Jjmy&B|xItbK%|7^YCEo#Vx`l1RHb)u_a@&Y)FHi==CvJ-Qy3Gq|k6W{gffTc5(x8o>$ba<K?mRbZ^d@2OptlJt{oF)5vY1<<c}hMvrZ&HkyL&DR$Tmjl+CC~ajM58eQVtDK_N;ff3%iJyg}G3*ucW|g91F`=3ltSo1s?5t3h;U|iH0BN9lwNF;1Y^t?uPQ+?Vur^ksbe9RAiTw2jAKPOID5=ilGZ_k+}a<Ra$;kgag2dd>yk9KXtmlGgZj}*2yRbLuLqLQNH?gl}LpG-OshOO6A=q+?t+Ch&^$OekzZpc`BbgrL85vrDLOK0wX%Tn)X&}EMO1K&S7w2g2Wk1H~WKE+xY+FZL@9t-B;s+`%K$Pf;4`-wJ1-M!Mdr)rLzmB3<wI<DCaA4J=1w60NYD)Xv}bzCL?nvVEw|O{Jk`XbJ-!58p*UQQj$V?jz`Q{MN%z(2Z#+A2`Ul3>BY5sMyk;LG2Ws>m<MP2r<&p9Bf~;Ev}aOzwDvD6#|ncm`-<Sp%Rn7GgKs}UaD`6|{((CS=t_A<m&e37FARlWd}WmKqCIzK43{L_Yf)s^jC^0*3Sz}34lBXlRF36nl$08e$qykm6h@Y&3;UwL6S3TN>%m2;xZITSfQdV2Mcw~S>bs#IgT!-5VDDL%u~`m1?wXFY6tX(-2~m3Fp@`9|BrF$2I2#B~du&;M%V2(Lx#X)U59X&Dkine9MF41oY=K3g3($<OG0`aW`}!@`Q-B|N5oPQb^TKa}Hqa3}*g~F&SG+et^2jI<iEyXvBmgDTB&xn{g-8r+XZ192{jrl*3fB{XlmwZfprvWz)yBj9YT1_|F0+~aOgmO<2pntyf(~Dz(`i;mgBCoQ&j%_`u_`G^@TpviI*Mf?ZfO%<=J{OL`c|BZ<L69m5W8t?JW`mOu6z#K5~r1EnYT+sEOD%S%JM_Ohj^UKxsgqaRUiG&(L~_WB2T#{z}#!yk-HCtJ#&z?eIkLN%aD|+ti2$uYFh%2PBXU21<E~})kgHxCVm42bjGvUj}SAHRe<5Ur4x;TyhmV2p+*#293|pUVc0q$-)b4srwodMduikAGDjy9ZlAVs-+VklV>l@yrO$sdG+zuOQ)<AJyD3ATkTl%MOOayeZAX2zFL8H)sPPdFq@Fc>+9b1s`W4VILETT1j$Ep&IztbEDwbTL=E}O*Jp|TO<ERm^mI&SO+DKiM)nnxB$E%kph+povE{H84eWmbH1o4PKiqB8RHe}XLGCxLp@f9gAqmz8Q-eE}Fuiqpt!<qxa_`oATUQA_!N*>V6o@8RQM#V2jYbO!YKx;Xina#Ov^a3Gpb%PrFfe;ESlhM_1Xpdl~8~uu{-Y~hird~10s#qD0l7WKKKz;GkS&x)318Jyn3cQ=fE3;@4aia2_+Hyu>EbpP1V1yI$)7?FM^sgZ<Lo6=v?|p&FZN~F$<^^z<#B=wd=`KQ(I8}8loKlua$35N+c{GC~{!L&R@Oy(|z&18$a9T%4{Z<(q9N?@}BrYr4NFT1QZ|h=1yoB|tC}zwOtWa)}r0DItRMccI58V1^{*Meb3!2+I)l)cd-mlX9lh&htj<)x>W(|y)SeZJr*Fo7`1N9s*pvwHOvBUx25``bin(D}qEG3MStB|}nY+Ieih2-v)if?MDg}^%Cl`1ZXG@A7_CP43yQ)%L7)hez9W@9wC-4^|EOv3v9@9;ux$r5T`@%#K4V9+uV!jC`jl1`ruE_qB1GuY#7nm>`5vPGI-XS^}2E#Ugocux=4U(dz-{+p7Lgfy>KxrGBI{IFJbMkt-iT#+R5VZtycB-$YVex629I~tpM^frB*)f$%^9aa~V$aiP=qIf?vxFMt5vUI}e8OCX3^}t;ZCSi<i54oh&&kl2=NOai{#BG(d%DvoC^?sWz5j6{2`g#etZ&~q`FC}43;FMOBQu|OMZG00kS+ol?gG2%mO4tn!0o=O9INr{;oE2RTq@w@(1EDUhceA}QUiZF^JhX$c92RPG<AQAf<N@N@fvcbkG_DmAK9AUhJ?|+Sh-Z0eqZo&5;3I5JUNxrLiU<y>hmI*BTY%VTV8<<U01{rxS0ygBxuaOXty0j9<w;z8n1HfYNbTSY=2E8Az*FdOm#8#`N@|n4(<LIYWX2I^UL7Q%_QyX(D`GW?bff<eK<jqs(`G+@2=z~Pb?50w`QUJkbj*Crvv4@6p2as2%Wn`VK!<TSPq(t2$qrZvc$!8@AA%Qp1!|Lq?^SoczUrhJ4}=#^+df5qD`$0aaVH}(K4I(ypwg)$2}(n3rCo6L8Z6WkyI=sgaolP*;rH7AzPe26sNCW&CTRhQkuR-i9Ib#!M+yQoH5+Loa13v=B$ntSGLOAIx9rtsrBh|0HJNUAbJjK9tzp%weRde*{(m^+cMzP}^oKG0Y!8Vr8-&?|<o0D@d@#=tTRiYcJgWq52-pj83XG|TQx`@p3B<>_K@pEWcC>1SP%i=@@uxu%JON+uLYt|3yQX>8{a@fK<JDTov7}{SG_p);S^DTuMHh-_4}sN|-%hBO0KIcRsR~-<%<bhzY|+QoYp^j^X|hX|p0gqFs$dt_z_hT<?&`H|fFOnFPb>uH?qG%gM8qhVJl#YLnoCX?qcl7P`X%ujyD+Nvn^29qaTBikA2f%dZBq`1_5jhk5pmZ_O1iwX>njYVfPhl9^3r1%42L#O)3X~>B9QBvLrv2I9@7itjqjk8*RwUPbzB!fUbqtsOs&2aX0dvpra#1vaG-@9UYm6-mP*F~Cj42uT1kWaUnB)^wI<7mhGA*VHqkM*42A~rCUA>;u-T(Zk>J<<gQM}fht@~V`m|cpUW6$~iT;S`T(y4_y}-;KX75ER+~nLV&1t-o;}Kxq=oYqtBw>}5%236#D7RqdY!FiqxO@30$8bnZiUf?nmvPCsGZ#pN5jSe&8l2DRJpnLy*80>S@Nhf<q#a5$ETu$B2MN49u2~?(_5Mv}o3FJ=kHpJ^JXT$rmACfYQS)6%;1Wa@SAt&3k@E7ENEB$Or`Nd(3y4mnaa_-3$=Az0$mV#H_1c}V9b6$gUtVgVLG;x?)i&m!TGx$ttnQ^Un<!&85q_tXtqDg1Xo<g^S~lTzrD3k2IJqPM(d`d8=e#^>ez%y)BcsJ~Bd$%H__QJksAEb}Z0VU)wqJmORjfUOu-H%sw~^?)bFPua<V&6mQfbLQA(tv9(<{65l=L^4U7eH)Kn9kPF8tMNZaI@vhe4Vkl2c6ncBHegdI83GKaC1xlqy%mm54FQWN4&a`<(&8k?#+r->QZ@`B*A;L0z0r9&d`FR$MLA{W#W9MNFGAWpFU})vdD6RH_;!YcLEu@iTphL#HyVRoCFgsT7Ku^_J()eGbSiUhxQ+I*k8$lFuvRA*J|y(rs4(396MrIZ?1#4@TzbQwj~-jhU+?1Aa-nIT|P{WXUmf>jQi=MZ?HP=a7az1sp9`Ol7Q(M|b>E#LS&B!N|N8{bdyI$7rV*XDOr)L6h8J*(`yF!lMpT(%dIinBUH%ao;K0wQ4Mwf?v}3=US!Nlj}QcvKSL;pve*)_i0}QFvST&|Iim1D2~+=o?`xx!=*)Wu9Bf8q^L%L&qv2j)d-*T?)+R4e1XfKs2y97bLWgIL?&AjBMf;N_7Ue!BGY+=0%iDMaU$)Bx;Ri?Z2DT8+Ch-%34#Zy+grHycU{7`3>HDN(>;=yX4>hWYM9uZvm1(*mwh3u+oVg(vrUq;24(otpawi{ZxcO=IWp4nNv}yj#&{L-gOEvqveTiXPskQ-QX$0J+OTAD9-HGM8(yQ_GEEd{eoUeP7(8{5_n6Q-at%TJ_7^;4!LJHW0!xTq=r3%lsGcMcRw@HV%$Q#^p_U$%fDh$nvw_6N73i&3-&j(!)=mM?Y&MFb4+Ql?-`VEHK%K5KGhmz{1=6g4RKqZiX;Gz&q?CxNfA1jXGe;^B?d0!Nalk^n-A=M2fjNRcmlSc+#n)otuhpOCY<l3^-~hJLuo0l-R=zE7_)QiV2iw3l!zBlprY_F*!ykxIz58A65&M!fi;)5f6Yk|(PlPsMBu^-d#dF77kOXdgg?UhFfxagOq^#UV$8N>rk3e_pP->W#BwK%<n|-zl<qHG+M^j*H4B^vuEsE@{yD7rNXK;2OfiOFRzSt(Pc6CW$JgpsFunR@zc0Dv+%^=z>sNI1^)8E45n?Rad4%cmXjkVvzpR$?`pWnex522vV-P@`ppm|5)D>E+`cY?*mp$wYxOyF*F^d(KO?K)fZI&aA`c);SxC6H9;l1Z*G^u#`&PWfvg0CzDC!l<66)>jyV_auqSE3DC-ZF5GQ6LicauJe5!RP^c}vH`Ms`Hga4`J#r}70``w+&13ww6l|wvHsYjZR_yqqdux0KXp5Ql}*jmLPva3pRF(__{O$Tq2>?TC|hCqx6fFRbkzEnQUMv)1gz_CZHW%FjajcJ6N$<3MvIGK*0Qq+7r%eC_^;VIJiBXqRSf%doosYaV(O&v8)&szfTLz8Msr$&n3}*%<iP`If(h0I9uK>dEys=MsWus3Rq=!I9a-iw)A-nuwzd!+=#9-A2<FIfEEU-Ed7bog5%70)diaE2rp41zz_|YQytO2{1T3=C5-r!?iJZxJ-bOQfq?^$edAS~6!>S;^{+c-28>90OIoXhA-^i@lMv9eo8B_r1Y4VsCgAIDxpnbHL`2?0(Ns-$7%qbu{T<2UfQ8=F5n(%BWJq)hLnfo|``hem&v}9cwUK&u2N;gdh&VZ^rg|lWhB*3szSpcJMne7TvD;C=#a;XV-nO+<>Rwp>F{Z%Kku)&NQ$PPf1w{%?oPXss>z-_1_rjyH38*?(r@WoYM(ot^#r;2Bo6Z;og5*j*Nu<;ebjb4P{hW7VB$c+rvp*+z}0vxnK?KD1-b#nV@H2n}c9b83KGnT;?E=Ex?qCaG|KzJ$WTnk|k4faS2NzT_+kGS0GpYMtPa!Q6Tjt-(AhY!x5D&SF71%W>?CwA_vfExgn6r>QM(6?=JlVU<8s`%;p)Y7y6L1qA4GHMR5A;j9nNV(RD#R@ecrq#4Z(t7CfOYLPJhKzPLO&9Jp8?=H$j9%|Q&vSXrOPk?POnUsnfJsTz?!audZdtNs!#@=~u+>4K2}>6uCZ5I64hg-8BhXwLQY1JWPsi6<ga_Z&4etC9NvekhBt$mKE~zhyO=uE{#(@TLnNFC&uLuv5NGa@!Ck!m+_oKHG_)mh(_(1-FvFkXSS0hD-twY)_t#G#``a$$Lo3gze)g(K;x)&*SLGkB<0D^=nAW1T~EIf@aDWN^EI$Ro(<gsc5Wr|6m3jY{S+{GEgpTLBJuN4Q>yIKe-d;qQ%gE45P3(sS?U<=iJJXA+CadkKKgCk?wdBw1x{;>Cr;2j0zhFWCPBDpLYdM*6YPNOv$k}9HyiGJk;53a)|>@8cfV8xBKuHE6a5Z82p-Cn_0D5NK%*d~VAd^&#I;NDgKM;dThJHwJHUWzXp&L=X*>4^*NK7OEh2Z(8s)5R6!`s&NBot-9tWMN#+kC`L3okvHQ(<k1+8u@>B*(g=lO|mW!FQMS0b&bPQ@q|v_YrFAL{HF{_Fl_OTMbdPAJ?Mt|j-k+&TFxiG-8#K}4W*cO^;V%9j7!3V2F*y}km##QaCzK<m!Tk*E#u6ZVswC9KqL995fM1%Bij&=166?O?&tthxFBcH5q6&wtkV&^RlhTEYNub;3q^=IM<&-gd1+_O;I~$glbj0XCiZhmxC#R&I%}i2tL#eq%FzKCgAJcsKc9hpa18%*v=d7Nk62F_?SM!tB`)7)Vk8-sG8`dHoJAfs;T8ISG|(AX<>fm&>m^g~`uLu+U4+5BpSEEH9tW!kb1u&WHBa)QTxkbIki2twog2uW=%QbJjh8GqDc;Z!)G0MyvGeds)eI4$#1JS}8a*TWPLI`;StXX#3&EOXM4TR0HqbSXDt4});vouSSCn&L%m^u2fg!`~g91vnQLIAzUkif>0<o9;mhnby3=6crHCRLaQ(b`-3~;kloOE5(VXINm7I;?G<~fEoWIBq5pF{6(58@y@^h8-P$l3%K^Da&qJ%JN!38EsOeTw+TS6;|zW49ul_$o!=lH(IKm^3hBMOi$!kZM^WOfAd5O*SWL;xsFW*c?oLP)C6dC8TmEtUM^g0|}%@oh|z!Dbc}#qk6f7f`Se>8VIWMt&US|0vlIjCJ829<Ovq-$wZ@OAva)r&cL+}-8cJCoC1K}h0vtEZ*jz<b<4CSzL8<80vV3WX+uU;sg=MRV5)e;6r>0}(N=LB-90Aaek1JpZ6%~^h*tRe2^3SYJ~9H)%u>hQ28p_Rp{*K*Vztud5IA@)1(D2?HwQaZG3;N`GDt?doF}T9aqjQpqlmczqN54(Wnuyy77!(kIdHlkPChQG(2bPv6lH7OO7Ag1ji@<>Y|@Dzh#1lQ+_L*W_aVq;TUS4Y+uf}+;IWEybOk38e4T!Cgu@NAq_Q~_nQ+2cB|-outX3UCm(<;`F5!$Tvx>cN9q;q3_tLP2g={(x1O(R!6a|U0t7|cP7m>JzMxyLQ7My;EAa~lfzzN2GTBtaG$bdZ!d#}~#pJTBekS?`wtr}~x&-{9?4-?THkiQ^pfU!&1ol377iOA)p16+5?o=dy|h#&L=r`&6#rT0PJG1Z7V+)!^%2h&D$m~}2Z2hH~=bcu~&U^wzM@DGsb9AO7jIm`aCkwDZ)kIBszK34x_*D+wb$(<l%=_C#fb3aI@sSvho(Fo}u&J-dq7mbtzWUABb36aqeKC{aQP6KTWL-kRWXI!1<M)xkw^WG8|mPl*^{}dRzX&Vw?Xza&()3I$sa%V^c3a(Amxx=8n5nW?i1}sav0Tw~zED+hwibg&#b&4x@3{zTPXekmugx1+=Ta2+8QHQmSw|lxCxj|@}n@wi6F#JN`w61E@We>Fnywv^{-b70^PvGYF(E&nl=I+U(ZTH<leM7R$BHUk7vp8cBK^_&9hXu<HRs@td1FA=WoTOPv<l>7f{QbD!%>nFo4Jc?&qtyh$CG2O{nbT!W#qsJrE(OT#G(AGey9UT4E1xOukm*gzUjVR~(BDs;g|<blFqyYWSd!$$#KLl}uxg@T9Dy3RIaZX_i8|QVpVW*XrcObO+jt(8hjNX$Y6#AYX#GhhjYu^`iUPP>|NGB!@Ckq%G*iM%#(zb9(ec1ZHl+&Hh$?L=<2)S_EjO+qkAQ-lqtBYCg8<$_^UOC~2r0!$ScZaoq}wi<8xH#Zi}y@uFFGH(q`=r(KOwZ+H-9h$do^`S<k1gzF;pX_uipGjluFD-H>a`BVrs&*2mfT%@*$Gv->d}=)wH}x&-PyzA>=Gv5HT31^7!dohax9Qm!S!WNhwenYm($vsruLOEk?}0yUNXG?@a5f)Ttdbx3n=2iD^|YIJPG~0syPtXD%}JL?|PF=Yhy8d++W6dC<H*G6n!8Js35$mW^qO;l(po7n;p=`38(pTFCZ!L}wubJqrLMWa=^<ZapS|>ou%tGKqBU1jasRn}BM-4-10;_eE-BILg?7iRmAK9%_LA_|`Lu=Se!H$__RoI2pbz-)u0$iUe=b_XtK6TLZ`5T4Y(J@KOlftAK6D$y^LL8l8@r5cmu{f*j|SEdb&V83XW-r-}=ay#ZpXwBtVfnCXCxIjl^5ulCW=1gDxJ3Mc0#1GAe}g!S9q85V;9dNhB@E+MTn_@mlH^6Ai9^EAETNHrdsdBL>uF^N8k+T+n>$sJd`UGIcZSWjC>DV!F`?RPTh-DR<VKS<mRYKNojEm9|au1-$Fh<nn<z;_1Zn2VC#0O0)LSQ&>eZ8(45XCp**POzSO@~rmP0=4>}s!)4zJ^zTaT8N~gknA1+Q0(M?pDKBB)k$yT_VrLViqmFbC5auz=8cF!cx@?-BL$!&Ii3N=<^BIae()avPVRS?giA=c|C(lP2rSe#T!0M!GL(a2tUI5KSmL-wz%#QDu}^@wIT=OX`Q>CV99j#0<zK`{9tco=j&HIg*N!V`?DV}(!@<Ldb*JzL^wa}rB0-aD8y;0Gm3_!JWG}jG%%Qj9iO(K+eOKovL|yg~up8{N@@cVDDn$eUNO2<Tth4w5dWuLIiCEryNSpKnL}ny})0H{nc9?tfv?oVmW)_7m(j_`kb+H+zPC4#X2@V~k#!KNjR0UB<!;T_T8A+B5v32<6fzI<Pw&4P`$EDI8KQ3e=&0RfUe=s|Nwni>UuJO?4t0nh&ioQ<+m4U^8CWoyGI5cMiy=nnSxFh&p1sd&(<t^ce*M&2BmFZU&-74A#gZ9vcq%&3$e73-^pA;m=2$6wHH++H@xOU_&T1h?d_Uq;1b}zpz6z731H@bo09fGvCv&b0~1;EbSDPdm0Lp5A*5ye|Q(e<gBl{j_t(DXh};50PI{RmtTPNiWH!(sNWAs7E!jXGW;qJ&>t`^qUo=Gu;Wc6;5_?RE_(&p)7cIFft@h}28f2!rt{7|J!RE?I9dgL)z$)QOfXT!W}`ixAg{OBA;P-V|<2p+}rL{47;2Jy<krDW3eqWr|qeL2n~!WL|hxY?WUCscUJwE<NU1tSnQU_%VT2wY|2;3r+XCUa&(Z8vx(fn2!%;_|=*N;aid(t_}1E&6LA~eZ>Q)mcGtGT)}_m(epRC0gJE7=BLoEg*6ybcR30{C645XphH*4L{UcX0}vn{uJ2bX0chDLW~+4@Wy9FnTFmS4R{HI>mcY?MblofGNLJXTqJytQ=kqD~8%KVE2BGdd{D-pI8emb#YlLoC@a2EN!n6p5%W~;SX)X>^c58d10FP+7gJqp}4Y7u^OVY}{X|ps5pZ9eK*GC?+?Ev@cpdBJ4T)QVea*L5@pZ70iO5%>7Jd%!@a+r`odzcRQN9~nfCZL*zO<@4o);f&5sG*P|vd4cZ<VW^d5eqDB7OKNRH3-|gHXh3JC3sazS59Wkc~!{7N*B3J0@yHh{qq{B+Q1}5IGw+W@bfEa;G^o}EYvvoi;DgeA~4=G`!Tk}76&zTQ@|S&cI(0^;HLx%=PRxNudC)csTZkKCeXJ&Kr|JA4Y*9hw*9I8OFikQ$a{c*V1n8tt4S8@M_JJoD2uwMAL{;H!#Da!@G+GD?exx}&qYWs)wRNXf9PjTcmE+SNR9x5wz16wz+rK;3X}5<={Rfp8q<T;Xw!}M!>+Xr0@)~5{@JTGa(u)fOeiQ{R-tng6H-GODrTBZRV;nrf1L?1M6I|ut)$S#xfU@KqWz1aMdHlZa4-rK(BhHHPjF0?<P=lK$9v)Z@_qzzVumlk0TD&!Y_V5PTyfvAl3jHr&0>`+7A;wlWXHf&)22nSev`tz1Rm<w60s`VMv|eK;6Azf$png&%7rV#nzT*80afGMMhzd34BS@Jt@+*3rMR0z(0Ga-R-k~M;7<hC5G_E`v8hb)S3xdlbM{*3LwtikI8}e)%YYdGWP^t#I0>L@%!!{n_e|e0&qLloy)h;qAQGG6z^ONUzT8W^tS_|nwnT3ixUP=lI|+tm5wz)VDGQyXxGuQR4hPz#-w0X9yN9`Bd5sIUK!Ast5T+TMp)%dz+7}2)i>g5GoCA(Hu^5#8*dAIZOEDl>%oqVA40k}rICmQ}h}RAj>bswnW#Eys6BIXkk<|x~4;QqHrp6t*NS(z52(k9YO5b6Lu}ftK+vw)rI5LNon90so6$;yFW9fjRt4Fckl`^dm5*Y}K*&H@Zp65=Q^yQ~};O~dn7sE#~;Zd<P_Y#L@1{D0P({TK!3akw&c)!U#<eM4pbDpP1dYCEt3l&lKBWTA*pb5mW)FyfaBWUOtze0Gktjh?15GlkU78Hm{00a|M0v+@qpA3iw1g#mE=-A`1`-Y*Mbv!RPOtp?g&@G4+UT~_gzn0R9abhm6YcsOd<k0tn27l5>MK>Z%v|eH!Q}E6R`h`jMFR>fr_><1)L>sK~+FLg*k3OOMh3OPK+l!fo-dojAMQqFSyedNN*f9BWRFBr_fu|uOqxZqou@JXQj>^o>J0pbAJ)s9WP$Is((*=BIyJw;H(p=T}KRLP(Em7=C`uBV+12nrR7uL>!A2%)YU!JV)-1Y|vxZ-FF38rEt)BlbYHKt1L)bEj<On4$Q5}%TKo|_BBHEr3N-lrjX75I)7g_IP9NWfXudQZW_aFT}ItwxT-#&$Lejr@RVPHqnF=|1%Yt8TL2lUu+1RSC$+^u>h7+G(s{oQ)Q5F99}Uh(o^<IfVei&T{JNuGVg8V!lvdKpB>x9c)z#Lq?9WKG!hfdUHOs{Gj*aEXQKf5<1=AvoL#r9${5)rTS}hQ>(=2&#d0>tL^ri?MX)4YZ%(`oqT-J3JtYnNv9jjK8j9>K<riNAdie1QIK^gNsOgkcvv6FCT2#i{k#ET0DnSkNz7gkDMIa*#M$4?ax}*vk{`m&!{A$teb$l{vE#`3(h(MmL#hGK=n^87*z>HjeDOHRvyk+!3y>aV1uK4d!H~IfI5*Z(eD(czryg8q(+wOGLi$mRXZd|uT)?@yr)PKFpI*AJ`|CgN7aC+9EPDIZTT+815lJIpy3UgW{lk0WlO9Drv06$k^ZWxW!s3|KjfgSkx+5X5*KECsG8?}#QQvbo400@C&JQiqc}_s3|F5;GGdUy~lV$;&hfmT<brE_J>x)hGc9?N%@R{J?(d6(F4_%`Xy@>O%x(>YuB(>(dqw=qAf&y6%kuX9o1JNU`46xG84{{%}vlK>r6uCUBmx#72lfxKaNxR}^Fsw&J8}L~wP~1t7Cxgkt=>&-ZZVPpT$wlDaWX~=ebn{Qd)rez>3;J53A8EldIpC>+q#Z*hicFNbTn0&M2*pYVT;vXt-7UGVkw*Cmdn6isnN4=O-95<}s6_0=2Aw_>@@Oj}skzmIcpmV;1f30;F|8B^%-`0QnPB;UhuSJ-I+zYcVKKF<y|aqk-rzZZjm2?@B`x_ye0=K1FA=?75fV3Xh3=)Rn7ObPN21*V&b{G@oD+VLeeBUv@IlwwA60%XIV=vKp9osKn)eP&<38qXsg6huj&wQnOh7qba5WS7>y!$LLTESlT3@@9Jo6WGQ^Mo{sTmFpotUSRMO8u`=b5eASnV4kEfVj01PFz~0bcjBk*i<jgMjtDt1*UK1vc4KpT^NxAixug3s0UMUjYIhy+Odjjc|y%xo?>DxP=YnN2n`r@j<_HSz~d13|=HnyIuvG!kHfZ+?=rQJsl9}2>U3Z!#hDzqoPCO>-0~Go=mh&Lj_EFv{~$sc?7rOO*TjAn0}|?%Ie@T=Kd~-7ag#kJ`=o=Gp4p=(EmaHO&>;0qIa{;iyk<Z7hx|Xm=4LTgB;Cf$8_-nx+I}85&@`H{*$gd8jVrgl+Vt%5-Y#0PTmj4?Lz|{<R)4VqO01S9@JK4t(L0^CnCM31qkgP^l_U^%95?@oRe;WNwE3#R{Bp6Yp;^1NHl0sZE-tC0aIWQ-2-r%-c;qhaBW_h5kZb>@MSU9fe#sSC_q;E$e+H#gqvsXPy?zOzk88{DjR<&V-Ql8U1ky}w-k!v?A`C2Wx((nX{v|<H8p@I1C@SQ;5OsL!d!OSP9H1){&>oz9#uO9i1WFNV1CMmtWkW2P#2x9U2NW1r3y_Fe2UC05PX4OhtzEg_(#U8A5D?Uiz91PkvTI0=1g{&)YEdDS1x=HE!FK@=HQTo3WYF-_C>P7Ws|u%#?uT0L;8|d)t}cRE{iA4Gn5a(IKCO2DGY{Yz3-wqK!9Hz*~SQJB;IF<anP3_&H{zuG$sqTKu4K3k!XQRC`Q5VlE_NLvZhq9L;Tq^{t#OdQWEN!O7XGI%*|{aLe0k;!|NaniKBoWSb;>I?9g=WVMl8Ej<h7efuv3iJCyO^@G+-}pkg;OTp@D-IM1wZg@pWSm5(f0OYixYwFv&rxOhb$AW#r?I_O)T-{9*OctEl1f6k6;phmhG-4~vg1Gq_)X!Lmj3RH5nZS2N?f0P|z`9}KW1RUz4>ty##y+CHUgsdn?k*N+sqIAYf4US3+XKK(6-lh(4O?@<)0=&xrW_q$SAZtt;5XeBn$smNLtWnWGKzzUVJ(`Y6!RtrYE#B9+10Iu<v}tDqw+ta}M+6c8Bm)Dc0Hy$*0JYYvsuwLj$|F;2_AZN{eAeTso)W{tgk@ZSu#5;2DibKwl|&dd0>P*dOZjBAS`Pr(<WsW}^S7KC32N6;N}pyL%`}(K50@>IR;n*3zhQUQhDv0z&JQXy=<b>&1Vb|ujSf<Ju)XbQA8@p_%~f#EUJ3Wi_3bmZ*}UcDjzlM{i^UqToD{yLQFlvdL5*7b6ck?}(ZmK;F$ejstNZ!4QlvB!qcJ359Ag|`s;4|lkk;rbfBqxs>gvet#>A#~8{Ca^-25=BePvr8Es6%_T()l@Myro>JxgNbKqH59qs+2!)uK_PHLy*gjp+Z~PE$eC(W;dboF)w00vLut%;p^~fk!GqqYr|)E{F$Wh@kv)9C8flOdU=IMfzjO10F@r`5Mk)6OZz6IKH74@&-Dn8wC0^J|8M;uVt0!dT;sUW#B|ijIv#etY}46rph=?%d)*Z5a#l*9$RwT*mEKoyfZ$}ZgSrtKYa<i6#YqmAZeR_?4{5Idjsr-ip^EBmi<&H-FQ`q$zCROEgB;5ic}VX))hpc(JjjNZ|NRcz(a|**1sWj6D<w{OeHO3U|}4iiekxB%H9ZN3TLGB-y5#zli5xMc+9kAd0PCB$Vr6p;{`>vC@rgXfX3SpJ5u-meogrBFFDyYQ@@~`(E&!uG)|{<c{VfiUVXhY`-4@1h`z<>`j4_9twb($Q+Z_^xc7q%PD64fkw73O&SH6dDxV6((Jm9`P%Q#YZJm1Ic@LXhK`!Tq#e|F&OfGteHY<@n4^Pkii@BH(L&OVhst1ORHy}M|+#}vPR;!WHXj-I8seB5ds2XkLDhk$_7RezYzffyao!qEpTw}sD_iv&Ch>W~+IO#bR0Rg@}L{#UNOoc;HdPI?c+srI(Oz?=v2PONF(&;enJ=efz?N{TG#zjPgB?>{TAeKG7`N|Lx85(W2O--@%?pp>C8*x4OCE~WNr{Vrlfp$N5c3zs00V)khBg6>sq8y>=wDl4L+W#bTqr<#r@1*mmwiqnny@7|Tc?7}T+G*KU9J)=wu0E8{gMd}tbZcu(=LPW#RM6~6e_G59T{sTLJY`^B1F-ZpD$p2#ry@FDgP37*!ln2pWz8%hfYZXc2w&lhWF4CHDTqEr0OG8!%O$J6fa4K^+C86Q8w7-+jDovELt$ExcvzR{I@%jB`LWAAtJI00B0_uY5zkC=B&i^}Z6Y|!Bd%N(nx?FarNU&aUj`A)Md&bWtyOvHpNS+Ox&+X?EUG5u@snHK=gw&nJ#$+*^~Vg=>R#xK)PWvGEQlguRVX%{Nv08q?2!5nZClJ?^xmoi7`l?z44;&(-Nju5aQQQ%cWuTs2^{FYid0ct)&B76v<SsXIx~GNIO|L_KmqWHDHh=Iu5s_wpfgE8chXK?E?E+Z(U`BAKYY~P-p*L2GRW{PgW`s<x&0nhD?mYQ7%oP(_w%RW-riZUOx5k94-)-K8oOsh{Klz#%_vDWV{N!n7uF2#)NUer*rsoop}?=DVhIk6SW~&RVvZJdEhz+SO-}TUzJ@|%%H;a9Y4ZVqZ&|*XeTomGPM!HAB#*w&+}QrIqi1z%#9ToI+~Z~iQSE^7y_aNAggnraxylf@X{<-vp(sxwKehwYT<}@NXIncf42MhH(1B9*0iu~~W(9$#q1GWci3CwvtEgXTjyG-8)EXraMr`En168I@&J&&)umA6Xu51w-T@HF^OCT=b#&IB$3)h)?a+s%kpvUyK2-rOLg_RHyXt5Z^cnOgKDe_hr4(M=Hl+h3iWce6`zAcCG=dXZefnIZ}sMli3KQM9ik+Zr9ZcrSvso8&5`wRaWQdy!Cah4;-8Rbnhjaio9X%uO}rrnbhln&fM6MCn4lTV_y;FRKuJk+iR*LtuE5+@MSpd|2ukFyQIM=Rp_c&MTzJHL?O^PYeO`+y4H^()Bi%sM}p(SwP=Kq1;}@F|xxkPDY^=`@LN*iN-6qU@3eJZ6~Ib9CPJckgF`nntT5#PYlyBKLEdy{aATBbo0jfZHJ4d2ZBlNE$V$ZeP~2<UZ3$8Anl@jxy>)$lgpJW1`q(g$9hXFi&~Iw`fRn@+<ZWb%jbvcJN)liT!Mep3Uhhun#r%ZPMaF_-H;Ac;l~~&p@<YYlbN$CY7=Pw;6Z_-92^ka1iCgx@Calm;>{>B3}f-)^<A>{x!m1FjO>XnVMonC=#vM*jx=#q_7*4AXA3BGQ}^}pCF|dJ0`UtCZLkrB95LsCMz+8Ru_+rRLawoHE0xS<_3X%3Bv3ylTPmt#wr%I*<1X(>$*}2Z6no~+yYY7Oe#){X$kNB#PmPDI)lHlD2^D?Te45oa!TFxGCW6%@@Qr~{K^zgj*>O8BbcW^Q0i;)G8mmL=pvvs56Q!6@ePSu#iM8}T%;g9#%L&m9tkjMmudNv$t3|-J_4n1&&x!=OgiC@_;T9#2?c$Y<9Zf3iSn8#58v^~UTH-y0GQbH^Z5cWHmL6~#@ag1HGvBL8f()~x49wYH`CsTWYo2x7+=hHnJ3OoT;Y{WI&da>m?){MG+aK^ZOLL+Ci)cS5iO><CnDl4QYlKoK|&=d9PG(0M&tn7Qfo^1<`J_eEBXe7Hj2VK(n@zPLs3}&YDRL1=FfczXdWKH5hBB<XW=O~MwB54K=r5q4@P@p6H^^A5WRC*m2S&MIDnR{^f?*8aiEF?3#-2;8<d`lG-qjBh-yft$RaOHcHc!)v;sX+Gt{Ir{oVsI3PK1$aeAx`9w4(NbOjlZNFtB%pD=G!bRnRofKNIajUOSD`H1ns;Iu>a6}<R<P8$Wf$6r*NyiGdMQm}m68o3uM#1iMj!Z>}p!Mm_nl63@xSRorJ9^8^sp1eD$@tRslJ*UHfM(j4gL7qbQQ0f7k3Tm{6zkj9dxmC8Pc`4)H9KA^H)fI{rvJ`Y9%orUKVv~|Z6~hi#9*$WlWFkRsz$`8}M~(AJH_u`MfZ*Y<B-Q%MXAQ#^YwQ96=`Hfm5c#QTF}j0QaTIFL6)G)g$1KSzsTWO6xSLAElAq<|iso4bhl_F>YqPZIrfNEZyxZD{{lbSW0SfLxMtK!2R{u^$mVxyGJC0h?svz+Qa#=dE9|?qKg|Dnrn1cMF_{`!*(yF20168ol^LOTkm{3}%4=X}Zd4naF3oKOqc#s5?M@M`C^$AtY-tDbJ-(EVr0oGM6n&k@s<@og;N(AKwCSAOAz}wvet~3NFr}-=(4MPW)z3D-UO$9yR0o#A^fGbVA7b`R4R~kSQ3`6Bf&sVtdsg`uWNdd>&x{|P-ia(GiY9+;Iy6F-)SSK?FBT*J<>^(HPi6)AS{<p=J*I2a9MaS_v;=rmpd=PCNYQV;suJx;Q6hAU)h4nTA^a2-SI&QKgB%Z8lxG*Y5@`S<W`FAoh%WJp{FkP>3@aTQnM);~?o&k4o&=J`@@UPPojXqaVlOwIzj|SRQ_w~p=X)>yURdj-{qjgL7R@s*eOx+L^ATCe;iV`7${LiBCSw|_L?iZmA>^uJWNWS_(1xUS8vX{(vd10~ruY-C%jLj8`dv31@c6*2iW>_WyHAB*0h@Ux3o^CA0G><4xz0B*geSuJCf5-haxVsb^X)prp<x3wC^CDDjtq{<^0gJ+SaA+$SDhWKac?5A$4iXK%71#y3>S)#%g9#f35cjK_J{ZQ`u;N|w#zkdNcN*&RQMK!6wbUi*#FUrnSeOH+$y396>&HyGhsu=gh@6%XBx0SwbLXv0J9KGGMUTf3E4tt-aO_v<3^<3=SQI%~GXQ70c7JwGpB*BxT_!glZ_~-Na57yZcbWX2O`%4kLXns0ewLTXW!e9E|B2-wIn7K{wYTed^5WB|Pu|WnQC(0oEnB!-A9%`3jYaMga`OR=b8a8Gw*g%5cl#g-U2)L2fE2Pz<+7`SZ?!X>ei0}kpl+n#WW2f;J7CrGV5_p1Y8dYylp$hs<>)p|SyJiRFSp;ZEzBypy+|&a-R7Rif9BNN*SXRe7%Tpc^ZuE6h2d1|f<98LpI2f249=D39zuDMv1w;$(^ScT2`)Bv;4+gAQ(Iee=Id{k)VJ(`4`NJGo+>v&TxPmsh9zM$ugIl+fl3~v`AIE8pz_RtWiNg8WQX|IsKu9NA89B&*@c&!A*B2anKggE2h-NAwAKPrqul8h;+QSx2)I={px6qUTH6A8IHq1(()eh$qo4T^zzWsw3Y;H!Cj_^wJC4x2NiA{2qX<iAOxpWhMl@?&Vb}sEf;zGwMynAyuXA<lwj(N~#yHZ1%aPty(r5Tkggz5CXDHP_Om$Y|$eNG%C1@9BLnpDN26;FwAGJKF!7r~@B8#TDud5|G0U-)eGi366ThBO$E4+Kz@Lc83@xJ`MqOPncyCOPK@BY|2v^Zen7a%jS-l>6jjs%3<F+qjGV|Z|YItdXUP2JM-hR~6L8{zg^B#zzq#*ze|jv+dLN0vI^RRhR3a0~1}rIA79L-Tz3zC=kJ<>$?fFKCRccCiCBc8g?CQTk)<bgxiKK*x0rY~uKqD#u^~h&xoVw<Q36pi{9mJatSt2M<(^H+gw(altze=v2q1bRF9}kR+gED^r@R##kQk6dSpHj&^2Z&IlEB>Wi@^hmZj2Lf}_BWO$F0)!XhCK>iuh?L{5kv$0PeA6S0!Q*Ca^llSB13r#7T#;l6}2^lqNR*+cw(_g%420`hT_Ar+=QW&`k!Qmxv5mx+65;R~!*78!_KpV)7U9=PpydaU>iE!%#lCE)l&E{mvnNF334(tUp^G$^JGSC&XrCVg$n2RM15B5TtiR@086l6lk@*C`zg=R=!0_l7AqfO8^)!wftt98B<Uy5I#0yX%#u@TSR3%JGdMDRw;FUNX02M%p8a-x1QYbO4~N=#m{2t7%4N!0RPv#T!n9L6jH9XSI{z@7fW$c7o90|eyEqGTz*(Q(<a6GI6(kQchw-wm;F+g6dLV40J&wNBK?&Y)pPHqpa!sRK1Zt*sS}R^g`ixye*yO25lSV?+i=x_SMt<fr>~lN{SWvbj&|nE9m2>$aw1&SlRL0qciUC4}B`SEpEF<m=cG+qB9<ro?8Nmmdc30v(XT(h!etu&HMazHV_wJ{w$|;z}4?H<;P=4b52daa3(4yi1m^HLJa!G?N4oCb}5u1s<E0(mTT2LCm&9nsc&E0V=N$)l+70A`1m!12yZ4lh6m_&_sQscwpEcYtHG<HSs!mS(YI%rt2C{^=@up+<1=FEzQt%$1%FE?y%A#jb9PoEDPtisaE1R)IMc*Y8dO$V|Y=SA#}xlC_wC^GdVYYoyE9EIlmwq#*UP;844|V=1x&HVs5k<bi>e20tD8apd?#S4P+|9SD<#S?Ec`~(T!!d01d`qSACNG*32O9Myu1VbQnFz(oiN>ijq1s5vM)m&YDE|juO@0lSEh6F^R{~;#HN%zIAjVz48!^=@i|cqd7{7oxZ1|xU>^{ucPSCHbza5$B8BFq4sx_;|<9-Y6xTj1aVIJ+dTHEH2=6>UUx7RyB~zoYF!F3=S2f+jFB!(xYDHK8bR#nQoQ6)=n`i8xkIm5_KKO1aw2%-fgaIqs7{r7aqyUI`Xt~d?+zx9*l(OgYvBBC04WNG2Qgf#Fc;Tfex1TYLoW=7$JePR&gG4t$&n2O6-w#GxipN$oNw|b!uQ$wg%^DttnmWSj}{s=89VCG$e+xRNRnIuQ0-B}Zi&-XF!Ch2vZUM6=0$zt9gJVDBd3`9a26WmgYXk#gE{_G^617Zf8~NV9%PC=P(=!wt%t!*Fjd(SQYukDkNw{diCHTn07vk*f5Cv*`KRtadE>8GteQ1)KFb6@;<3Ge$P&eXD<mY$JyF;ET~UZKpw8RUgsFLZ@@XtX>E;da+goIj!UR)u>5UY`%!W1{OuGtKMlGAgxXhc6ob)+a1(dX(ntKN_jj6~8;@Z-l(eo>7R0@WsXY++<#R60-od;W$?um6wq<`Xt{QJ}hN*}|y+tTp1XRhg%b`5Q1NwmcR4DLR2#(E?EYw(oJHDH?_4nej@Z29^;^modZ^o9ZF@!K!Z*W7)XR3sVSqXwv0{Sl~t-_$}Dz)Q$!jRfZrP$cO-9qbl?Wb(nu+G(6VL+lmM=}rrWzR&~omo}tk_>fKF^|a6&71HbK`0WXH^Kd0!{!{TH?fD4^tOqesgQ#8)$l22h@6qjF8<4o2K{uiy>9I5gTIEDhx7Gh>iZFJI?f0U92b};~GIR&;xA%$Oi4H%?zW@RgBJ!cnXUeH%sD=hWkt90kXqN_q!yRss&g3k-a3l}6n%dw*iy?ENI^(>(qbHL8CV|6nuHuUMp%g=!^L_P~J`W3wx~CpZfe8nVx@Y~6JQ2x&DPX~Nbt|J2F91Wdy!zK{q!d7;IO+SqyHO%jH0A*sZ6Ky^Oq>O_hl@$0B2)S~3vbymP$@>Rj~vbN8dF<Aj{>KxOMoW3nV9Cwac}DI!S{($b_%AKur`s{d5@+BpU3PJrE#!${4B`PNUUpuKL8=hD8H>q%53mrxlT`ZM@w+0WE?=7?yLBTRTc4Y-{sZokLwhKXu$WpVbG+q+Dk?GQ!oj06XCAnzR^PH8(oTO3N*AU9e<|gIORxRuLhcDQ!zE5y89=HZIs(#BLx8Ygg`@ZC-cDQ^-oUm^m%20a~?4m6Km}hkzOsRfF>LZyd4nmxmRc8Bf_CHT?V1AU3jktwRTLPTU=`T@3PTZLo&kqzD=famW=>mI0|z~4XUWsBlaxx7z}tGnrgpi5wXCz7lRZ@#<dVLv3bP$c+P53I!#K8ynYgh0HhI*DjDR9@#<(poi8a0`F~`Kt6x&#Nb)<-h;AL3CYe4KfXUWh0i?W9M}uP|aI3vXrCIHQiv7Q$I5|SF!G-6@8s569ezicOB{em^A^M9Qt>IHN0%m-)nH$dSiU?Ix=b1saMEnEAxW)Bi!m4VGLisw82^y*iK%27P3~RlO(lIh=v{QX1IAt9<+4VbBW&<kbbleTk<-%@WKmts$UDSQIN|zxuA|woi2Yw3vm<f+B>ZXpOGX|oLYysqMNBX6QMmna5oV0*N5(|UF022MS{eM<E)E;2-B487|x_^}nw|T$ntyH+(4c~r*2*_#W(_x#`zx(yPz%+pXJnfk-dZl)^YNTHz1l^;~zUA{74A7DNCrP+!u(bn?na*5Qjjz40FQ$YRVKxA2ihCbif^p#SW#!ydB!RGENBUS%*Jo8v@ib0R$=JG&vF+-kX4e26G<{4sJSt7kbm#&!3rX36M*l#0se&@W(5Y){at9e~5ju_-CsuU@If)6?Bp|;J&ojBtLH=vU@M`wYp^_h4-+?Y3178;`4?u$pk9ama#2C*fZ`hzu`Rq6mm&L;+uK#giKk`elIH7iLPVh_;db2P{8I&HG<xw)rakGAyRWU&iOqcw(13}cEQ+XbHxzvxkGddEhMAr!Ew*|h+vF4SizhTGnB=1-=fRA@*Kx!mqnIp<}kews&>#S=88JV^o1@ok@Di%Z~O%YBkAQ?1t#=sY3SJi&;kv}9A1#t?o@k741>}56`T$xGM6p>sTch&AHE}J-yUe6B2nI+3{a&w!kgRw+|$ShyExL8sip|t#DJ|0$i8MO{H6tT#0{ebgmK~S#1u|toYi3b&Z<1Z@&H5Ic^E!58Li4qlEOCGq9jnmDkh~<&1kR8XTV|;MHuz@FCp2k=0Hwz3L!TSPcv|uX(YcTJbdGb0|FN8i>`GW9}2F$o=E%fz+lRJ*9{D&#EBj1YQz*}SmG&SCQRy|?rou?>$@Bx~lv?sA~*$9U^y<n0X%8|wlBSJYgkLIdZBLPD8T#mQ}Rnke&2F!K~h6#5{Dd{2dbi-w&HDV+4UdkR4?I&pGh;sDin@(6Xx&U96JQPGE53d!+0f%GrCO`?r8wD?fx@u*+eI2f0Wmwb^L4Rc=;wDnOu?BZ$f*9!svkqeK^Et9DI)}&^@lkGz|4O#Ko5aV-9utsSy=0l`Wx-#!NH9?MQ3r1&sP$;!jlG|N^ij>zq7?mQr7xjr6%B658kRM&LcwuJXCpy%32F5%0^`e<DO<EU0sN&EA}`>Q_rc%045fPeTBwB75QlEA(b`RBVs&n^aG!q7^RL{nt#EX4KNHfu7gh%jc~-gxtsCD4c2eakrH4m1|AAC~gs6W0*EIn8f44|{=KpMb`oYP0%-%2)KrxLiA59Wl8<EYs`z5)|!+X=)aRIX$B6M0g)R;Jjic_EeM3^Qv?$g9L4?ZBm;(5A`vx$#5X)*wK;?M><&E%qoTncayVdzA0v&G0n$~DCAX~GLMmhKB8jVVvfTKW<UCSWh5h1lfy{R1C0j<l#c`!)0bhc%R{govm7h5^bq2`451car6hV4TkGuBO34euO@zfJNM4DP>AYrsN>KZBy>d0RLYKAw2>r0wn@6a+Ln;a`{ALeWjI6O?~Jad$t@$s<>wAWhJl4fkwz!gJ(z&hL1PmnPFESsTzt;a-`*5x8}e1s*!^`$rU3p36I?10sf^tJY$nsQ)fE$6eZJ=S;8|OO=q<zgc@c|sj_O{NHXJWjwfHa4uwE9C4%*6GcNjE9!8Qzt-Pu-M5Znt%i207e3Q%3Kn7!H`%x~P_F3K?Qqd`|X1Izr?SoOHQH?s|2|-HacontkGLi>Rf>rT@MKsU=r?Z(EX%{}s@Ih2ApXN=sIjnog#Py1*@W(EdhB$3d4GB$I4ob{o2kBU^eD7Jm+D%m5i<?Oq<ygs_Vzbn0RMN?V4u%Irpe*N!7Ni(1scISd&gox5q?%|eixlx%&4xFb`lTCPN=|!aDz6Fd0S+*1PKFLXQWgi?p-9UV@*QJ#RH8RpW@mgtiI44_=Ax2lF%Kz2NA@u~()&e1HJ&K>@2w7H5}(Yf3t9T&CZ-}~_b!pKCAy-BWJvYXm@Y!I)VZcTks-TqMJ9%YYi$pa&ZP2~CuD3su_=bayp(_h6IP43rX79AXCA-Zb(v|(7A^Jtd!1SmPwmI~YAxmi4IK(gumO_{(aD^QZ(oO*c$(nr3(C8<M7LORqLO6h9@prFtVpTq8D5CNF#UoUN@yY`OP@vhGOn3RrzXB2dZ?mfs#!*x$T(ZrxKd&nGot7bu3(ijs-pE!!v$C}pYLG6pr@)|#Dz}ipd_cmjMSp!d{0#!LqMhiry?Rwx}r)Ikwl8Ra)lk81QLvt$X%Z)s?SE`p0<l>w2BJNOp2q>i=zq1CGGt@GoM>Tq{|CZIihVd#m<feNxD%;Ld=q>^2#zW_P5oSL{hJ3<ML4K;or4mPYXHZ$MJ|+8d#PYvP+{7ms*OA(ELTFOX((2c;)G&^5Us3f@m`c-`C#xlxqrUNcfr}NZ8KK;q<ev{!5V1>*a8fWoB`q`4?}&mH5Fn%scgOs6*1sxHi#d2o*)fn|aklon1E7p_bIXPqEaI*@F(_T97gjQKRLOEG6Cf_BZhy8uE0@gy^5Q6!o-R_@3+tV`L%**D^D8NYNXAJ@eHlZmr`;%MhPPlBLX7`6CyREc{`FU6x1^F}8aZ&El!1_)Lt(_4+k0M=8Py9w1cf3gOCe2%NBDtth>wBu7dUlsRLDUP&bL%OYoH^}NZaWgnpj=|7P_$f}c~8W9t%MDm8vGpD>2;-M`{S5RtUE7Qg(nN~US*;=k&-ZH5rkJw@wTgt*c*qMnCf>i6t)aPjx*RfZ#nC*_eQ#6zw@`-Xi(M!d0DOYnw^$ev<L{cPfkXRGsIjlyq=qu``1>s`;$)uoFzu)AKD)pe!9cku67s}XjisgEokVIVVY4Xf7RkuVMohiLKg|G?<`O`l0@@r)(g*q#TMu7+9HIw+R#OY*c*tVy+5kh2faa_)9VudJOYxC_FUws@Kn%a=$4UmH7F$MFf`IOYf@<<F%(=Tjc)I(-W{ZuW*oF5U@TjS1{$U_nuqqWeLVX8=y4e=bPr$?lxT76w!KS|Z&lujgnPa_)JH1nb)a!*Z+jtj#nUYkaj2rZZ<ubGC%BpP2TW-+_<4$br`nvpR@MJ7`YyGr%)<OvQX&d$}cmW3Z46X}WOIl8IIl<skBCWL$`@<ePSeO;MW=VVoT`AS7pB8fB&&m)u4vO5M<c{2B8gq9&|WJ2nEs1%n<rqy;I63Zy25w6ED!xl}+PVDf}i7Kr$TRRmTv8VEy%VYeEhjq+@Mw=q#eylScCls<7G_77bzq&;2x;}Hne8n;nQFY=Osj^3%DK`8VI+in+zfMI{WP7AIvOc4K#*JMO&a7u`v)LiVxv#p?d`{HE;5a8lNc4I)tZ#~{Lny0S7geDRRh?;3N2j|a`nOGoby~9W99Gjq8s#Vv@08U?Loupr@x%wUMi+Y_MMPdSS3VPVHj43vn%ZZiu38bwWR!0_G_0X=c=TB4@=T13D1GVSas0BOK_VnN+-@ocU3#$yX`jkVmyNhckt&98I(F9gWGUZOrp-jZx+(c&<x62IeS|Ptm4vaLC^!x_h;B};bL!Xn#rrGS-;~$#NQNpt5;LX9+KnSzjP@W|ka}V~UF$0*B~zJ8$072h<!y6|@R#94akcF$_MIbSqMTwZ*kDQ&OV?#Fe%&&+Z_<p^isBtn63?JQ|IdOv1Bb$c(jah$5IovVM293+C?;kd(8j}wt@hoA$9;$f520`&6)J}g4n1%pTwnkWIN;#mI>7}YXdy%hBpm(>D1!|cZ~#7#pkSE60vT8;FalO!1P~_hfCmvI90IU_0S1Q+R`mr66O9Ei{^CK@h)@7J1IGvof-O|=fQZ%y3L=;QfKOU`=d3{l6R0ttk|Bd|xF`UFm@tOH;cuy+fY0PW@=1h+3p}8(aKQj7Z~*`m8r%rMkB>)vOc+6>0|+KKSRkPT;z0znLqv!WA;Ls(2tWoVC>J7Z&A{QX!3hFD0GB{v0tXmGNI?V+6e_|32OLD;009Iz91a!`puvR-6^7=~Vm6jZTOqMk$cq9D0x(=mf>05nKrU23V?E)}fx|9P=)hq@2Qs+eFhKzX6@XwCD1_jF0tiY96_6k>h!6`3tasr-yMY3^;DJ!En4k-c*x@XNnG3Qo3nUyi;B8?KiUJD`2XSOjfr2FtRd^r)!U!Y)U||CZ4^{yNAS^KO7C^!VAE@9#)B<H-2NMGe8;GC+q7ar3_o3(4!vYQm1S9|g2{=FlG|)f+8fc(_1{~O72MG!fq5vZ}1R&lB6EIlj6jNdZB!GYg0Cd2C4Pc;w3_#!jEe;HApfDH>JOjo+1`=xFFcVOM;UE)GPy>BpVZsCs7$~5C!_+19d6b07euk~#%j!$k28lTeG8-eKdeu04lk&WxtZ7ymzcch(srrvi=c<fXYkbXio#w8@7d_)y>Gw?2^hB3&B&1B79g>EdN+z<n^bLAvTGOCDMnjBMg#TDr4~CKo=`kFCEDwWpT2&}<l0-?x$9*^TNYPS7JRzfa5~w_{`Z1!S?JrlADq=Zf_v9m^V-j;Q&dMlDS~C(|nNuTies#L$uczXu$VYX5SekIVuBL_S%v?h^ByU}x5|RF^ll*cL`6`BMh!m~ms7=iXi<NlQf*2-bVOzr!ak}j_&{Zd&T2C#;FKtNXtq`q9g6r&6r}7$Ik-?~>uB~dP0RjVL0T31kN+O|gpodAMl;Hz(K?qe34Mg+M7#I}-ViZZi2*gteNB|6g0RVuinFoiKUId5vg2KviJYJ&3WFG6lIZZj7rPgdR^d@h^1AEn;TRsZ2Lg-i(1}c?tZqAH@kfaMVO7Q$?Bv{;(&6SdQF?AAujpS9xON~f(#q2Iwh!5xvf-GYAPM0x1k1O@o`6`B!^k0|OL-G7W4J}EfX)?-5z`00^GhVh_eOTKZM+nrmejbc%=)5f1G32f2TTOEv`P$o1M_*uYGkU2%*c?|`r&BTMn@b;;u@^f!{BAJ1Pj^k<BxLI(tR#o{N!)WG^n?Nl*m;P#cn|<sLFHB=D}xzzLAz$5P_~u=gVL4ASi$w-P({@fNfto|DONYdK<_F~D*`$TPxBYO03whm&-OTbr<EdP$@^JyhDg${;HwLKP7hQ}^@1Vx-&%m3`VW&p<`@5j*-l8MoKS9^jnZ^--#@xwWX2Jai5zeQ!H`r9I6E%Dk7O2qUqVaJ^$g8a&Ylj*rKMZq8s#Elcb3<vcfg_2iBS;3(G`#XJ4mXcM;j1&pxaM`#OW=KmLXXlAhp(woc6Y5BRH4m`qEq^s`8}i)FB%i_7*32=!v*4yrUL^;KKy`sL9FgVH!z6bUj1yCGAEIB2CW`4bmBC+;W1p+U(eAAWejZGEIaIb}AAjxymf6zALD>*)r%Ihij`}gfqYl;s8NXGUsD5zw<(YFQF_nrVm7@91C$}v6u`Y+h_&q&eHZphqzEu{}=s}U}YUvLMJY|iQrkEsxK8L?EI;8*!S&-P%}D=os5;%ggHR1EzIkd&9AbrbmmKp30p1s1a4YvH=0E8;S0q}uqJ{a!U<Qhc?N&?i?;|)O2-+Va_-=`&_O#Uyr}L+^jXFkD!c4j^+Yrui-%5u*XpqcQ=y^i-nCO2oR(c+fy%%={#3~@pPFCq-p;20e1{y82QFb&bFCHXlv8N_J%4oKrgJ$gSB)?j!h@xT6Vx+)JQU{lr9Qhxi(1&D2$9)$7Po6rgBjBZ@$=bSHi0prL(bPDBRo_36s+S$2HwDJta~SfjAG6S4nIUlF?0zOycNzs9&rPnD?}A>RZ55JiEO!mz1TW!O+U?<pjJcNvblz}MI&L1<wDEc%M){H*1r7J-;8Ql(EpsrDO8bGalqN?h6CQ^9?Wb+KM;hW`>pAnZ6pGZoOrl;1zIyP3Z3#WMR<TiIgr#ZuYcLjI|!B2Z~wqZY5RW<E^j~Tb=i6qTu&rWmA<1MoC?+JJ+IZG5F)Af=q^J>_-vQwFmF^TCwCcB%~P=&0gkOyvEYcC;E)S+CaaW1{-jOn2Cx%0zYV}xp{=NG0g{!X%(6iaI|>i7wh|EuZ9iS0tT@(wx%m;jXG!LNytdNCkTILwQU%jv^0#xqS;?(=913RWVLa|+*|LN|Qvz{x(aA}OMi~e4eXA*LNncSG&D<*-->7|Y$zD{I2F5nxrh8m!ERvEZhh1Zh>a3+GluvOSAJBxtZpCS5zcYo!;E)Q9Dtdo(&GvOjY-MaA{RC=@CHc(x&$PCIQ|9wXNgg)VZ^C#i%Ru}}ezK8}v@CGr%T<x^An~qbNiK&cr;^P_zw8sK*R@LMstc{eRvA>kAH-JRQg?>jM4DWP*o8JNg3AiS<yEkLC~kKURB)0T(V)Hb;}SE~9|At~W4Go=6{uoY<4q#_4v2%izglVOWfi-jov`E>mIc_~D`9#pWuCRht7SAP5mg_mm<)z>Na=<+D^Tl)G6_5Zv%cUS$-)mQ#K*gN3hn9OYLBNfNSH>K689dFLuAB11G8V&AI8D(z|ZZoc0)^ANK|LV#7j|QR;?f@IY{N7t|Dmin)zuWNO11bFf2@^XBhG<L|D~TItYO!wGP;wz{M??;J@_;o{%-hns4i7<PVqilZ*j8N)|?*J{0$CcVJ!Ag(t2vR^);=k90ck*_&Om1GR9f50LZu@SONyG1f0t*#+8X-Hd;#_)xyl=F_x7O5MzS8=>Z)2K@86u1w`g>)nujY%ywAd=i^2kauasLO;Cc4!Te;ctP+mcz_zeW0aOaK9>&(#|<0!-w#nXlT1O2wmKDw!z62}szO*z)aGMacw?+M%((>$H$L4rJC;5-n>xpc*7ER>oH9Fa5<-U&m+Zwcf$o`mfUi{xYS~^dRu_6eLEa|3@+E2}kE(It?9N6~!6a~1BLXXE;S{Ze0G9HYwFdAj&FBM5`zw(;xYO8c=W$r|@ReB5^|%9vq0#`jK1Q2W$3!l{<5#0mps-G^f6Hu~KQ#av0c@@&tGpXruw{%|&fabiC6ibrnDID?g!7gt{d*X#R75#Ay(ttv5tI}D4D7nr9IQh97>J+F&`_4dC00dch7j|C419(dp=RAd3K2RId#CU3B-0RvVS`Q~wn`&w3E!R7_2H3(I+=lhrsT0r!QG*fttgTf|JzMU3987|k2E&r9MJi`V7+k3r*1ej%>2Et%1tGV=5Q1~6W>Q(miTvIu6Y6M-A#n00-FP#QB00$gFl)!qaufkPQlPoQVN0~$9NPoFzD2wJ$mM9zQIr$werj=7d5$8=$cA-jmv}p(PA)RdX%Iflay#hP?Mb=Q3c;y6C_OFYLGiHXpcO_PJ)h)C4AH3d9WWuWu89M8v(!G&hmJSNc5T}evWj+!`*YY8n+i2MrEc~ybRl?Bm_V7j{SplIrWL-7=Y4U!arB_m?F&Wx`o(!A^Mj*)KB7V!|+(lEi3(>Mt~*UVi|nseEu`waI8v!Vz2%t8WC)O&Fe~MaQ$8=;lAmdnFV!it0x1|UIPF^azAey85YKG=>?uR1Ak2bo&ly6>|B2sgqcs3dDG6*74Ra`<247ocoL;pf#igia45EB8`JAEHt~o2H#U6OPNYu$yX1VtQvr1($fvNg6%54cYNXel#T*B}h9j%3Y&ck+q7pQ)Ne>$%A}<VRA=h)I9F=6aX9!;<--XDTr*-+gKmm3M|MT42Cn9NcLuw5k<*C<cP>&=m+jW#3oI?*}21bBbKdjU!noz{EDL#s4I*zn>?o&vXVS8z4^h$$KD6)-koHkWJ$x=Z>m8o-G68mS5@*!+8ZLrco*qh2J@n@ceB$v&};3txZ&oqW{CPu<Bhp<`U9mvYdp^n`Fj_^!@P+P=7vR_tThCf!+&ubNA=6Fv{i5#Vk##y9HMs86_U)@PzfTS!lDMtRiN##*1)(eD)Wp&42H1@m}-sVu<GgBfEiQ4p0mPdP(VMl6|tNKfFrr;|J`_bGfjA<xRDEx!h0w)_-YBTcM!^UL|QoP5`?N273mjpiN#jN-nl(?5cMh!x>hJA^31(oHD4@nn8#3c*P3jg2zfVf*&9@GjFv6OY2ZGq};`r?mbBd3n0tbW$3i9I?fvco70$gKDs)ehVM4O){$KaQ;&b3guJl_qVnB2an&RDRF5<eXGpu^@=%J7(V~md<k0t7X@$P5SnYlN7M1KO>!wRQ1CvX%P^<d0BDjI`+%U8p{JE4(o#hwBNVw5{|)*O@s6EIW8va$4I50h3!8g5wr`A7_aFAtV;skYs=&-Z`h*9UFhF@w65Wq=dOnX{*POp07}tj=7QR5g=E|ZLuKyV(JctHAmlPr%RgE*?oeH`<OMAG<&HE1@gOR9D<Jkz(Sh#}AWL$Zg7(xHI$mg43KWAdQ<7Sqg`=hldw<7=Llku3N79`Q!}~r@leEj=J@komcOzTYnhUw9#DCUEk`1!stET}aDv;+y3#c+0S8Cog<iGf+uat5b(z!5<xk6YOSQMl*QAEJPp8icpv|SLQKF?>CZMAMkEk~@;SHPOaO4v-c^?7J#u|D^;#rk~f`%1Q$5kN%$iHhZpJ2H;N+d4q>d*rQw9=}uZ7zZJnmw%5NhO-fJQ_Pa*0V719D@oP9Q^4PGU>OqQf0bh$VlCcp(oma04y`0*kEi}#h3z)+Qr;!$l8BpHH!-T_kn?1AJI-iLl-=8I*W)E8=EP34bWdDSt6=V>%RDJbN~^<oS5;oUtTnNzs3zSWRmiozGMn<#Gx$Q5z-3#Dj}U!Ef^mdL5sMly6A>dePa|#sPBN>R)&|Pj#=RlmO-z=K+fx}U_h8^(IdS9=C{4H}uOnUFQ~1OnLySuSiD|SeB-tDG$&8@4Ze@}4sk9`l5ZFXvrZASNfWTOU0`EBuW@wE$;-$b4TRg;x+YIh*1j9WkM$w6==&LRY<97-aT7sJe5l;Vb#jy-;TYL;!7^j@zWFunfi4QJ93#N!I^&mHoBV?@{3lrJSn>o`<qYHixQQz(`kvqhALfG!m(PhB8Z_H>wI)=UFsF|-c*GL-}GyrxF6aP-ZY@mu)PfzH6YwpauXaJN>K>Vp-egQ={|8*ujQaZ&(Gz)Dz9_D#D59gObrtnCeV>AFAhf1@wQzjoQ6mLbqGI=NZCNw8I(7=EQD?{?b!MC0lwMC_#!_J#+#HYgf*wy;z{4GLKaob(0$S=qmp`^l45;eY3d`~rItpWrXWfltX2+i(jF=0Zf3WxS~zZ}q;W?(g4@Fxa`sO?MCZLZXq+74zc^m74C1*ONvlIkC@Ji8Kz3=7gREwp497%1T=_0^k@l#L=4q_qP`-%;W*$5>@hjFd;q481#(0rld(qXoH3CP3qp8nAq7iQE-O7BF4&)og9@*XK3~&z~+h1TOlH`rAyitv(f{G=S2j%&fvmTLJ(CGjt}m2~ON+UgjrJ>d@<en5;y%2YHZR6Qxa1BxFEo%={*{q=~J=lc5axn0(m-!_Bc^QpU`9jiOmAaA&|{O2A;kD21TregK8X*@UE+Z!5@i|IFtjAP=$aRpl;n@G|}^AyfuP3U7yKjJfPFkDJW)UA?xy_W;O(`R6iG=A!t3abF6D;5`}{BWdxM6nu|<OGbL)lswvt)A~##6@0)<uNnigJxCVF>}S~Z2pLdiaB7!c3qFqlD8Tw1zitbqyTf+}sP1?78eJ^3%eb2b4Ds;1kKQn98)`<ZtG17juwX?n+BiAkY<i79Io1sDfPtFKX!OQt+>D`nr8kU!;%q*71u@S>w(F5sR41Q|{N?X$D+KQz(W3r)13rbUFnOo0!m>Yy3uP$v5D|-u73??WIGSeNMkq82k8ApZp@w_kL0GF#?$g!~MyuiX_c3~sRv70WJ9+&CWpL*0T+2^iga&w=w^dt-S4Tn>K1Ar-vC1>Av0i92v#Nn=))-bFkXOoN1_kWb@EN+alD8je{oM<=Ku6^jDUusrSx$7m;5dy}2a>2DHtE?4j6u}xVQA2im#EE`LMct&O4p>N1PmgSLIm8o8jBNg2~KDA3y!*HN;&YeXn>et!6_lc4;?DNmVIYXO})8f`-(8SwJ)>|L)9mAQjo^qQUFH;Z2%H0I0$N9G1C)K@wwF%_R;b|#+$*<pWo^*%q4(|P%0%WQ8TSp6c8?JVg63u3cA|QO5o}5co%X5^$afI0jCpX1@{Gr_@JRv#FIoD%Z6*kO&saxpREh^^wdjm-1z_PsjLOi!>24h$EYEI#W9?0{FrTU1L*(;h#N>Bh(yq~J-`^{n7-<1!$*5UEvAy-z|)KYZfimb`eNldIkK>-$f~T$N}#(~#!CdRxj_=1qaoe@T~`HKATc3J`r9HVD14+S${)?J_b&+(A<NI74(`zof9B{oRbE+q87j)J%;swfkC{<@r<i+5;^~)2M`rrC%S456$qK7A)?*7KX47pP`4I8F`EKLHs~k6$K*aiUOTSJs_9n=g2d*2%L8mnhmHVC;F5UU}22t_EuU0w6vh&=5hmBa`6EA$Bsza197Eh7Uq{G5Ypad=eqY9yMFyh~c108UyKDf9#tGoSfj5hB}Ca_jTFDjm_v3$d$*}x<kM=pg@3_T~XH3#u>n6%~jS=G(S35U{A0+Q1R9)65FF-d>km2iP-=S$-YUjG!iS2vPiiwaOl@H0sULrW-Zqdn4=ueX8ys5<|HO6zTDb|eLtL-~S<%dWtU0Vs@J?L}^<y@5AU87SwIqCs`;!$8)M*}gcsB&6;3$z*jN@<Nqhth-tIUMh%D1b<H^Xq^ksAhH1!q7Z*<l_5xFb~Zr_V}Qg3#ZmtQ^>aBM)Kf`T-+V05LW(d6!&$@w2-H(I<qjOsOwfZlNE0OM7)g<0>q2dJ=8n;%Uh)PP9hGyA0#GPLLc^m!2u=7XRua(B5)^KR!wLTk)r>~*F}yK0ipi%I7l97!Wd?+HX>@d>B;s>?%zJ~_EVOjER+|D&abf*ONA%FXy1)WwR`jb0@Yt~o2L)evhnmo~zeb-qDc&N?=uNW!O@<g`ezFCLhzu63yyf|C?_}82mjYY`t7G&Xq>u1upc=v@*!*$$Je@-%gwnL1D_?3`K*?3F2es6$d7+*)EME1veD?pjzQc(A%3V}+o_U9Dn!a_6c|Z|U4a^1nP^!>|Dj3mo8SP<N(JUT(!@jI;)gwQIE2UrYo_e$cOu>yTO+_W5H%Fv(v!Z5hocEH<*|?ESpEanus3pb`4tlBp=id67hP=Zj^AT#1zR?fqM_6|S4#Ck>YQ6}-pb@j*#CW+)fDoKYCj#zac8Wh1y)u?$bL<~r(!DV1-s;ZHhr9;@Y_HyhD0l;fd3gk+11VC?9YuvILBRn^;|^5=NUy59{3;_LEPx=8`I*&<TR1`yqsPpt9zg!H3raULT#M-ls?m;+kNQxnsApJsASin)Lx007LhvvS<YYQlhCoa|B=JX%X~;K=-E!UhV9(W>Ap$v?N|JcP_7F$O=C+!Gkj}`Y`bUSO<F03YLuC<8!v-Ww(AttpM&M3;3RlxMdn=`N-h6i2`Az}C)v}o&2Q-R=zH@c5a#gcS(=C_JQ++W=<=uQ6cBtfrw{zMfP3mA`tGibT8C{F7G<G3Nh+a`X&8=(oQG%3m9noQDBA7vZ9a|0S5*M%tPp3-a<JROF_#k1{*mf~MPq7}uKPhK6(&qWnS#a2$KqBa{{=I;n>$bs`6bMOV^@8ZvAm=!0Mt5Idl^Lx33j(gZ`G~NNts)wi8iD8+WYICOm`R~(zI_u1L^umsRc_or_Am#79vOz6I;Io}qrO_&y39{<6>Y7lOJVYjQD2@d2;c5m-hR9UL64?anOcv+pu47w^cp-t-J`xZ9jJDDQYR5U<%Etpmr9dp*L?d<B0{)bsGW=$%RqyAB_;%_URc|OY1=3;WP{9yB%U?dqUdn+iOd4#havo>L*bgr0ivo=BpV|Ae9ZYl(1smd!B4$f{o*kh;83B#cP^o6NMW+3PVUcSMXAd=(5`oz{0b4anJek$sP4!g1Usp2#wDCVUG4y_L)zH_`0Ohg)s46Iq-p+XLGrWZ)L-R@(c)utC*oF70a4|E(Ru!LDGSu2rQSwc6nOeuoXVLa-ULR_rebRCU=V(_;v)o9P(3X9&QXtg)2WPu7#(|l0J|Kzy<8!6?~s07329Vp9LHA7Ni-m=f8f(;*#?c<HAX(Da`;5>-i?g|ElsPbKojTP3Bt1eBr-Jys%gO50n3Q1g>_G;LSb1uVhTvJ`l{!FMZs59RB$w-f{jc<8%N-v@wW&$woY@AA2!p)Fqsf4h;aa22tUmGBmcHIMPB974@|2;lHzg+`T8=iE*NWEd|-m89~Rq93NP{9KYElYfsgD_NjMkH>CXjRN(J_o2?sJwF4eN;wR$+`^bg}taNMfA!?Bj4>E>CZ_GNnhR0E+k^85*w)}o5W$`GJ7i;s{aihd<AUtd2b6f-DS7xm@@B)F)In{LiO*3`>8pOn0;;>a?5q)W52c%miP4z3hV)^4ET<QUYZ+W<~K7?%85x%RFH_Q7mUo|_&cC?xa;ZkWgRH@sf1fg*jcr3@u;n-xGn0ipWrzyT0G8YCx%OzR<@R`@j?ZxES6*5`h)v`rhRkN4I8cx_*bNV(fZ06~8CBS?d0eW1e=0K7y@9*)tQO(-fzIsG0Ow1m3b!c){?WpHAPASa9>MKOFhM9i>vLizD`b2oJ_Z{<94G$2d`3!wzodBk(YYrT98YUdq@5{6IuYxuE}i>$WUJ1{KqVq+ulEU3Vav`7TPLVN&95=1s^C<}t5FStr%f=E*dr*6i|P+A&9DwYjyO_xAH9;DHegIj#>E^vDl;i3w|QvfUyTXQA41nMsM<f?{kKqLwNYzwcebianvKj62kkm3I8e~e6Upa-92q2er1Y#Im$Ck4uTQywxv!d4AUmmWRt6NRz6Q&1hyc5$#CXvx46h&sO8F#u8@L17*2kbbIk?b+Um9||*{S7wZ;E0uJSX6-7s?mTdFEV$lbuc|T=Av!s7m1(2w{@bWNkin|C-ssi{gp&b7Hw`csq5AN#*qANaR|xEM5qQYsn2K>veX0@QX_zf%a)7kk-Bf*Z)>KwsOUXAN8Lutrlht`vDs+U{!5(`K6rT{$%Pr*IWlOQ;1PBVYuZod_Kx)7W`6m%c%Wao$*zdDZHTF+pnwl{!Zp{U{s&~!=IMD|))um~H8w;BG51nCFQ)S!2?)y4%ncpw`_C`hL*c|%=&J`v!TG*gbxJC#AdZG%67Wi$B*^fa^9n)_4&jnfqw~!??0fw;L5$pti#r?!}-|T_AINZ+V?g`vhf5odch7MN%j)|8BfH8=@u@;ju2tBq%df-19hoQiFaDk&oNQ(-)-hcNoaN?zRq?=yFkQiFPu1-O|elG#3C0Rqm<9wy<JnZgtPSPqLC@@MH8uc~en`27vhsgD3cg%0Xky)I-A}uus3w?D$Yw`(k*_H3}02O7tQNc%#TIqONvxniyrIAD*)(#@a!QG~CicnizIzQNhc+Gz6F^}+lQBC!>6J6@EERCC~8E1bXOE4S*$A83qim{A%3r;2N(r@zgDpDUk9r&qsI0=OaET#ff_XEm`&rRsy`vVbs+HMyg`tq|f*sPu&yqBZv>ahp@uEg1{F&<=?+SZY=20U@$a0c>R7vefVzH?j}nQ)p6&RRgu{qvy##BDAK>WVnt0OFWb>;ef?GFM0dWCu8-NW63z<^hp<z3gAxqMD+g0O0rhnRV#gyIju+ru5h$*+L~_CMx=V1b#kz<6J8_mNH$ELgqte<-t@qnDIp-_*POJg`;i{{J)LT0^rsAQGWek)TwNd0^J?VJ$8`cyeO}fCc_J4)m_E^bX%%gY%w30R$mxvO`IONi-|Xg<BtvEc|6Nvj3TEHe|C3L0oU>w0JE<NTkJ}5N6CRNEvB^G534whT(N*8;^bx%IWH0*EkJDAET7?F`3GIH+o(#7g1~f<4v+K*27l#A%E0<0l1XPj2pzhK3T)vU{gALh6cd9Rf_s-)vBaf+<-vY+SSZ4n;lZ|t_tji`jT!2*K_|n=(@I0x_-Y8gpT@!ra{#*(PH|v)Mj5cgxhlm72k#HxaD*CyM2J0`Bt=UWW#G(arQbCNBG2waiH^FNSl%iNBAgkYZjEqM)vLOveJJhTr?-|>7x+-hta8iYJNry9kE*l5+#Ob$5_aQoFWc&MW3%?|qM(mDTYit6+kED|m%rv{9zexW0|w20?c(p<Jss9Q$`<eab`sJ6h{1RbZ<RG%K+OlacB^i(ZkC6h$j8RqW3h8AT7sbNJxabhfn+-s|FiMNn9~e&^5VVTXz@LhKiwP6=O&|ZTaV;)-Bf|cC&!z?G657#yz}F=6UN;L=z%{-x1D^@qu0c>!zXQ_cOza*p|j;)`*Rt!t1m;q6B)B^=AZFX9S1Tx&?wxdCW>`*L)^p!AsPUDk-YCEp&?fV9&z}0C_UP=cD~ZS{!#TN*6dU=U9nn0pg>ra)2pc8#D_+hTrj;e@>&e72JZ-rY+pkU@T<RbgvSh8DNlF>3u7&7H?Z>sMj|Ev0eyhgIlW)95H4nn2J004<lS|$mJcyM5M=sfwXZ&9<?v9J<a~z2R9<?m9c2xt>5~K1@&?h~>|A(~X3e6QwmXK<z+Z>K(Ywb%qZy^|PAIXMPSL)nJD#lb%U<~5L9+6@>sSdk1#XL!W;VV@tnIfvIcfF@y->1OmfE8xdCP1P6{BA9i{37sf`1;$-`(vcFdsE_C6}z?$eiSW*YS+0IeMZV9@Or?EmMfhtlKauf%3c}qGWxCT5$8dO@itTU(Xf<X56!)89u8Ge5o$j(q89N7a;8%1M9z)DR31VS___1p=T8)BsoG*JxjD|6V7aGetvwkWYu=BHcqu7koG;iA3wDcZwBC2g#OHKqyXd>Z4uf_(K$=@nx#eu+mk-2+<Ui<mUh|NQAxO>Jfd#?@)IwG;-hl-m|CmSQ4^=WH_9;5I<!o+>$6)~yXgpXq6Z!l4AM*NTVQ~0`WE=roct<;fgpW!lJYi}SESSBY_oe#gyXZT!s<s3cFb?$G7_vb%_ZPn@P-*O@`R&vAan<eBuza1@J+KTg$*T>7Ii#C)stJOT>RoThrIGNO(jCF?bUL|CkLV-5v|26B7`A}`zsNCS>d&en9Yx6e5JDyi;@I)U)ApT5a^Fyr6V&U7GJK@jOr7AN!7dk%hFPeG-e^n;{sL2H^ww6y0&mP*bqLH?tKIkNv+Ap!8*S=1N48@t%uWKh#fxO#T7ci7BBAtMpH}s0iqro2HWpyi^UOuXf@eR1TfLV7qCXo8V<cLIEHrDaP1gtlgwhtZ#cgU0V9;-6$~$!u_J|5V=Wk2Dg%Pg#Q|g6SLphl!+Nwcg+U({N^135Zpi)^ei=KWe<q$1tK8!>e#InLPE!GHWBOR!8Ty^?lZ0f?OvTL$GR4(;;Y5k-##lDI&ieV4tq%UlaTK%}OfN<??vH5-FD9=fo&vA-7l$6YWX*z|er!3i|AC)ZPeL4*0}D8VE#??lfR?n#0S5$@IEyRF2^P42TAx`if))>$N$gj8d1i@=H`~!VJ}9rsf@^Z=!I%i5>7`H8q{&`;6uGvkF!Y^I2Esm7rO#cJ0NcQ1DSh|M==?#DmjK=yp$J1Kcld|F|HwLq5C8h9)=d=cu#zREiuDpFYgg+1I+cOt+NWqT^Q97DB$j7Y^c{7Rs)cD|RHYU?7s^jgyh=aOdpK~jSetE4_xT0i%0acAo`wNpC=}cfm|(+!(>9i|CX;F5W(UZi^q<}j&Gh~PD<0^ss+YAB01`zCeW8EA?LHfPWqtnQEw`_bPi)OEW3PX3K!-4;eTu|Up{`?yf4g2H%YxONc|`fi1+(0;EKCr1Roi2Zee|F(iIi(Q5UEzd=CmDf#ZMvUNZ2RA+~%Udq1QQyW|?hXL#<W?UJXm_Ov=T<5nuKJl6(g(_b9(AC-nilI#@kDQ^VU?cICFiI{gwoVWD6N$+*6AKo4ANr4=`b4Bl*#8v>Vq1RxD+3e7n#)RKJC>|OrYrF;Mgfk1M9xjg!6s(VjN0)3q0T!f?BsTah+vnV|or~LiCL&1y@IgL?&fFPA@pLM$tMW+Y3;g(#`_`yjoD68F5#4YeLT->Jn3o*T?8I$;22ef=DH%6|0zGBUF8I_gjI|k8n$`l&kw`gF?_BDM?h<e5%A60xVI>o$3z$|8e>0=&;eQLQ;{ClKOM_sVc$>N6DegsaeA_-f5i8!7Pg2`ZNcUw_Xn0%r+Pytd>_pd1<E05VI6{Z=Z1S{0I;e4nsF}b#VUV?(srx|t~2CkHNkPr_}hnMJ+Hs@}<FO-$vd0&gmON97Lkl$a>I=Xm@G0B<Nwj(s5V-@`#ABQ_Cerz;6e4+Iy9eOjH!?hqFP}d>7x-{vb(<6tlv(Zu1Pk4*_S$4F&4-f6|tfHMNfIN$Ul_lF~JNB<J_^h2BBq2bH*8Q-)0TT`ZT3yIXOAAGUnJ_IOv|~;h)_=G?RpU1!4t#1AIL;an(^{3@4*mr<Y*nd<OXRYrig4OrA8gzb{%z;Sj66eMc(Z4tC29;oxWrYMz3qof={b%?JINZRk2;RKkBurmeYa-o`+|u&;I^oTo7b+ibEjmu295i`ho7Gj7vQ3Mi$-m<ho!Z+Qy;7J`7g@D9Xt8VoEkj@1ju={x5;q>{b)x{ou?yhsUWY^vT|izV)e{2ErU)liOu`xl>L0#;vBp>gD;99mdU(qrG9qc%Mo(qlexjH66hAu$m@d(W-Jt=RIWSQ1mkZ8721?l{cjq;_a?$Vy|~CaR=aG$vN6keKoigGn{o2Q5dcFNKqxlV@WgBlrwHUDTHDjG^+SUE*~k!3fkIj0p%MdInH5|;c5&L_s8H&;dL=RdAsw3qc(m5wxq)QTKSps|sto9F{Jai=8wY69rl$oU(||C}dL2qH8f*Yu`3IObcGUsy{Na_O^0`HL-tt<dCiwadV*(#Q3PsW~#~aY74|)?00#!E%wohqB+p$Dv8U<b_+`G1!TzVwG`DUPPV<vEMD6->`%-Rz9$p_|Zug>HH=(Vk9>1E<hPurkF{{eKggmtroFbR0W-8Pj}UAZ*sLxo$zvP-gYfL&#NWNs%E{Jy()tCSU<BmoZ_u~=d&nBPcVIrV2g80N5e=VWvD&~9teFnDhNzd($*dl2W29d`b0zx%~pW3GA5ES;BHrdpl5b2?EKOHS@Den5nL+w5HJ)Ytu<^P!6XP?B=QT}PyZlNpZhlm>>K1HLB(C;;yQx+{@90PJ-62%H8C%oWV;AvSD#d)L+g32655JR7hDE3MXM`QEJ_ZS4$!RA=5mimqGy@+osA)>*KMK59h7V&X+Sb6OlfO-Jr<Q0h?gIqJ38LIC7;lgjPU#jr(f|I_UIBHSb#r)5p4{1_v@7lGF9sIuEA{pp%g6TvhIL>H-$^A8vbipo^<<nfE-64FSt+!M@z$~wX8O2;|!H?SNkx+KR!xk~}E%72()1rf2_Je@;enz`s`B`N9OL={!S=|o^SDTaTU_vAb4K2Ls8;^;;~C`1wz`Y@wyq(4E^wUzvYHU2W9XM6L#G|@H}VHyoqWSzDi9y?hTLSzzE!U(pzwwKEgeH{TECp|y}Rjj2(1uT~Vx`9v^EU?aO9#h3dsBHoJW%w@O2BYJ!x>HtbN)9kd5fYh_Z;74a7X0p%{^bAZa99CW0f7OtA&nDaf@135l-@#@X7TO)lhPN)YOian>Y_0VluL3ojcdL6)HE7klM;=pVG-XypYE;X_&WaPz58P}SPyGToIOI$J&uwi<^GQ{zIVHfpZhgkALfwj)3&8+pZFKXA)y#5yN_}h|0ueY1A{F_^!{IFNEUYaAKkZ_k--=kY)LAxb&K0cG}3ovb4j%D?XJXv`+xsKj}PZtOe3_UzF60uwc$$QJA55iBbg1~ANG6iBJ^fGrN{W`UUVPb4}gf65uNI{RuAlV^hx(eAD74!@_P@vTRK@Ymq}Z4u#E4TzmA6QXLL`#2cvY2pPR;iX1Kw0I_TWVj~g6`c3K^Hh$!$7(LlmQ0mVe*)reB7lj3Utnl?<?>h^;XBC-HhjjHZ%WS1p;q3$2H-gge4NB0F!QYgD2jWPa=4^D^)-@{}+nB9I7Y05a;1=t!SjBf_KX`5!@X2Gz9saAv_Y=<$n!w|4V4-l0G1_nG_@WceF1=|8egu{CnK&Ng<jJ=dIX{^X%AM_l5?VLa)3jiQIRHDiqNH?z+)*VNdxkDF~E4Aa#@4Ug+A_6vw5IWgT-8%$l2wlE+9(g!56J1m?FZ-n=x*#3bo$4`NbY=Jp#Bo*7b8Ne4_N{Pjs+B;k2Acb{sWP$kLHT^nrT&~;j`jXN-+K{4rjzG`v>Cd8p0TBi&NXm|AmGozDC4^~-RFc)AJXYh+fnK9=Tj&hj4rn9e-q9aUu<W!Efm6kj?aDnzI-p=eEkka>$yYcv_ONz0e9~B5&paB==+PjbJz{Ke}_}DtfJMR(17w^$NrY>3?21vDgSwc2o(POZ+EkwN{5kpJ4d^xl+j_FG*bBHdp^<cp?7}=qii%r>EO>tBZofzq;rnCr+5&FK=^WYcRrCU3`H?jsZQr{v0Nq<b!&B@SYRL^3}gRNSNyEPEK|&6O;OzkAgUJTOA=|?z*KB(ux4Yj!F+*OTBg>Ckx@ITJHx@55U(}a4Yt9Z+SzDJsvyu()2qs26{kW*M$M=yOD;)BcqS4I9qb(`5)u*{NYxczxLTN9dY`n7MKMRJKp?I<ltfv))P!Obt25~^3f!?)6jz-NH|z#q9mY_rOBM=*!o|{avX!S|PgDuH1bJ@a2{m)5JERa}Dv!{_m7&7jUL8Oy0tW;W)`$ZR4QRzw_q?Wtp-dVT8nH=0?213RU>64T*7ZVzt~C@e1$=CWhIsv(-LMJ`O_?+*2@>ICJe*8zo+!X>1iNx1QW1bW^%_x}A1`c4V@|@CNKuWDNg#|metRFDB>S+9s`b+qS_MDz=i&Ov*l!Z%R+S3QIVo5MkqF`-f<S`GVL?ZgzyKZZ<gNnP!D877657?*1-Y&UbtC(fsoSPX^vGl|FnD(tUR0Wmr2?ULPEu-9uiUYtem)lU!x6oQ(&Kl34AtvFS;f&fM9ZZuCSa@|jYX}IT9>igNmJj+1&Woi*xGGw5Qtg*Qv0)qEg7z)tAaLs{o~j?63=?-N+x`yR0$2Qrt;XXO=-PQU}<155YVPWmA7R-n@Gr{eK^T_?lm`g4c{W$Y0{24%7kK8<4BY?M4!fCoXczP*hJdr7$s@YNR&h|-m$npuH3mf92lM+T|*Q_)oGfj?S~M_WT}!@?O}P(H596<M@d!NJ=-X<YB6hyI2q1VNs=HDtJuYQ^F_rHh$}P*s)i$pm!IwOHf;7{x$u1H9RzYq>Z@I@3xY?bsBP$M5L8gDeR1ueSPBZ}mF810i;78%syuAO80d15w$=yDgb5KMO!o2|MZM=94-A!utF2dfVD3qpC@>*HGf!}V5QjS6Ee66^?7~D8)w6j@QADXK&}BDL=K^2d>|Q_?%U=w1xh@h0Vs<%aT)`Itk;15Sw`sl`0P{cq93T*n10r!a9Of95=CKdtVMtZZOob#dB^-)q1|lIz3^N88kO3GB1_=NL%w@L}z4Xb|OTG`9uF*>LL}GTh;)6bjtL`Wl@f%Gm>$20mlZ#@0TYwP>50WH8JAESxgX{dLlXx=@2nQEnVS2dy6~+Y~T|bR^h;BLks;W!#-StgQ-b3B;;(U1uw_f@~4#^)~HL}S*%?2k^r=ErV<{?Q@<cB0{Su`IBzF?IVox<`1^icR8>NDC(fioCeBBTe*Lubgnkim`a72)+lx#f0;&t!wk_492p`Psd4ox?S4ckML~XiA0M9daO8#w!Soaj(N?q$yrx3Y%u(!ZV=cywztQE?Cdlt3rR6x6-3YymJQ?^luVcv^)DhZHywX^HGX~BK}^7^G`7V?j22mb^gB>gbas_`nX?w7x2Hdm5sE6jvD4#SJD#EZE!z+4#0jn{xM`W-98q6!c01{q7HWS#3Y3qj}e-H+k-ru$cE|rnCx@294qOwAFK@Et5KQH{IuORzhT|?X<}Xpfv-w<NPEM<FJq9{7-`9|IA&_bYyj4SMG4A*+zK!=gwJw|E8{a=Klx-joA{k1_irILBve=-@6MzxF4cp~XRZ;CFeN|^RCh^C+<~)#6}m#UC&hm9!ApF3b|G43e|m3A7wt*pE9EvCiqw*#-uFO)k-_=cy#^A@tG4L3KBc*dxAr?yoYo%-1G!bbs}=!S7>j=x{cMb9eWacvsgvLUSV!#1=&j}XW1mLJ48ZQkgC44U6~%#q0zDTF*1EW`LBqR?M=-)$Es>W_thisvHG*mcP_0;Uup$}msHv^${RBgRA=AgvtD3g3^kh@$-Fx1Q+mXEAM9)bYbU!!$xI6dos+U0$lTA;;CS}AOKuI}sHfdkAU~*J;EhAd5$5s$k@}IQ(AM}INbhAUoeJ-7ew3`U%7QJa2lSnACYfV~!^0RoI=Uy2XasH!>E2Z!#eBFcKFv<&LIxx?On;70m>(j|mA#RiftpdBlA-RYWSMJ>7at{noekIsR=oW6_E6;4xzIq%M?KAGOeTME*ip>xAbZMlCqroXACVdzvg6pb6oVDw<4KPJVauv*|B|af*2G5r-^fa}D^XeM4v^fkG1gUB2+*GsoT$&6o9JRE_>=UG$p<<(762xZl{=ig7dV&D@U|(S=^kUk-Kx(u7R4EL1fNqThcAC=?cx$XIea52<dC+)jrCN?{n2a+6=aeREWOF(M{?rR$+04$Pcz5iklw<=}#VFtkqj)hbez@YLcu42sVe&`H^gDI(27O$~H5~lvNu_`=ZwZ@HMNS?D#Bac={u4aVbHRv0FibDM<!=bOO{%KUQY_dIX%8c-t>&mo#v`j0AXU{+1|b{D`)T=@DIujwVZu&qq}yozY)Zy%fMGSvEoLvOJ6EDD+l-pM(j%?OTOI|&bgmq!CTd`591v_8k5OiN9=@a7)$~+g93HYY3V$~|DCJs~1%Zp;V<+MV4K5^4%@VBZtZpB-*XTeRKHqT7@_)PcA>B(1S86LAOrAtFmm$<m5QY+JPHaZ_&)B?han&TViPLEr^FH&NwRc@Dd8C9d)4PAt8iaV;xKp$WvNi^o-3jrkFDd3UQfbUFcCmC$o1nV8Lp6z7pteZ0jB_zX!_BHzYo)z#Xr}~Mzol=ecYY!*Oc8ZX59(=S@&xPPb{Gmq8!Et=?<m=bU(f+f_M@<t4%%4B2)D&SW(6NEaex?<_tei|yaXx2UoAHarQMriFZw43t|9~0RJ0+OjBqm}=+tb>x=cv1(h=W6WeE#JI&1^kqh$tPvTJ~vPt3k0@)PQl!w*4sbQVt{PFSVBX&fM)=zXz|hwu>fr4=`G*$wsK0I<yiQm^$|AWuK^B(7Zo;#RoMS~)J4UV>-Z?f%8$oyySq-04p|-+q>EbDHy$e7J0Jwl!A!y_A7G|2z28JJ2B79jSJ-w&xxiaf%g#=7YPVGaT!mqREP)6ERySs$2#pcrW22MdSx1T^?k`uv;8F(xdL%93}(j&*g+{c*@FR&i^?NZbq9C7+E2vL5?S=SjTz#xz75hRDbmO#f;3TDPg}<<>zXK5{OPHH?)@NuKlnPS?9i0nrh+Q2L;mqI;di<e*|$@<4@C1sfi<)I{MH(fDpJBEy=#8`|vgpMDS|RQJz<z%KKK;>qvg3z^gk9R0E0&*K(%I;%in(uPIKAm^CIEnVo#PSo|n=dy<g|B1j#zLc4Mf7(VLQ<>_O)rM=vAfE|P)1G{&b>pNBvh(BA_W#KfcT+FG+TA)aY`CfhvqeZL#vPI)fR=S93A<)^R-UnJouviDrqIdWgMu}GEoN2(9GZRDM!rB+el@ne!`SWKwi*}DJhTc><5@vTGPuU+IkGlXAG7R)QMM-vA@|MCKUa&E}*Bi}4U{;#V0|nL=$zsP4oKwD%#=zlPK`C%@L8lSfoh1&+=<>HLWkLTW2Bwx7ScSwG6<ZK08ya0ew!d@bAc%!B1vH=9Q}kn>UL0iA3l{h(1xm^GuT~)lZJ-8}^gci^lipJ>_&JfL023AQ)6y`iH3~<oOMBCozhgwF0v32H(Iw5hi_&Vz7Ead3Lv5#)Gg>esyuSa(np&0UK)RTrqF|f*ru-BI61lK}EKPPsoV;Ci89Mt{WIE@u<qr3=gD(((+?N{@r<qY|WZ!1(Ccde*_$CjJ7q<9))Bl)h8)d*uw2<Z#iusnvWRS(C(kS^5ih>z9Fq(j)Fk+iN@U2zwZCz$AU<Ve>@)0Ff1wd?55j@w-eCm>LU?$gDGelTGr?fDXLcsS_XVzp}mT6)Rq@B;`a+cE@;(OitGfP8~d?#=BNhMqxOL#I;&P3`xBYgmj`jgj5bOzd<0eD@&1@AO#={glt^5)=<Ik`m^p=M4Q#`OF;26kvm1+krgwM{yw4QCq~?`Nd+P+LQ06e5Bkaa=WCz)%!>`8LVzh_EVYgV%O!t;--NK_oE*MK=7CK=baxLAUlFB=wO5wQ@(?XamfmPyG2AW1J%MT<`(~$Bme>pbWm6RMYx)hn#2plULxiD-WJ#b<{Gh-MVA64hMi*(U1L&?C9aT{T8;!hT1JdU2#QH^&6ZOxC3zeR*4K3xkOG8RqBJ|kI$Ec$_;|TDL$-ztS<SIeJQRa>Qvp98%Fdy1->8KgicQZD@Bw~qx4un=(y@h!$)*5_K{8j8zms2<k8SB$Q|#YA93cDm8*BE=3rzJS|m*e>D(Z(r@Y$>w(-8$>WGYy_y$3t(FEmt!n-`)+@amqEDq|RnWNoZ4Oei&DPm$-MWFGVc7+5Gfg*}c?8m8Aje6PHHg}7BR%7evOPci>(q&TeIp|?w|I6iH$UJ7NVFyixe3&O{Vu7x$6r#e-`ybP5>`XJ%+u{e~FL%(UZV3erfH{!J%~_NwCt%Xm2Hvt_=6~1*3rOiz5$D3GlukxU+eY^vp-7vvN?X9!W%5Ji9H2Cl$rPkI*v-JJ<|{}~r8xHK#z<=cukwZ-?gOP@SyXe)cVH8ALd8bgmc$ub$v{Lf2rtql$#p`?x{s0UyWu37;t5Zp`$4Po7{w>p;i=5Nlq%2eCNah!gkwYzdIIi(>8nQQCM$2rk2W1c2YH2ow<nQdRrAh8U(;0JNx}>zW9%1NmWf!Nu|LLd#PX+L0XQ>bec7C=HCOORT0)ymys??EbU%byLXle079&@0pFowsQQaekpMMAqouff3b+#5y%9z>QteDxl$DHJ)N+(Umx@m`n-<}0U2s<9j<V1)9k6x9cn0s1jzd=#+cP6ybyUVq$?}Ab3Z}Im|7#pRiN-+5U-k^U3+drP6Zc=8=Igwn->;)^4Zx?~2XNMh2(L4=wW4KQthDhbi`YNKw3#`;X79|z_X;%56MgGQ#KpdeuK|lg&xsSM@H|#zD=d9-$n$RNO;Y_kXKF8O9`{#394j&bk)<~1?M_Py1I#MU4Uc|Qwl?~MD)DPH;ShURI$?eIeKnKbv1+y?3o5<UD_Zz~}&|xzDcmG3PdQI*M_fXYM4|#Apwe?}uzNn-Kv$6yxBkvg2K~r6Tny9nx)YKIUTt!A4I!daYn}RlPpITu?$-#QDxyBs38G<+|S{(8bfRuKTV}2OZL^gHnJP?V&e4c&NN<ID3#i7Mz&9BZnTn&9*UZ32YbU<US;0r?ei|Ro>78bghLN>4<k;rZTgbfIh5sCp~>EvfXwM)7nz6d2{_-;i8<4O!p>iFLzltlNBSX3NWCh@9tO#zOy5N8?VUZVo`L6KRC;aAp}K|5U)qPj68l5#A)V6otTL_kN3YLIEp3d*;G1-Ds)VIa|js{Vo0mR^Q;g>yzNA+zg(g@Vr>k|b!e6#G*1l^0xVVeBW`bQVd+F3R`}b#zi0!$beqdh4g3l~w{P6)ZO!z24Jsbe<!9zU+?^kP1d7&V2ywJgWJKOzC&BNl%q^$+`S&2Ofy8M)GN;;JsnCYa6J-V1eIwC4O~$FpSlx!h;Ed0CZy9PD1_9c`!X<B)Cw{S82>oSy@n!dt8lKAL;$HR350%5=w4AEH3w*7~ry8Hdosi$52l&aHCOWNn^|)B?78nxP~c_<B;F00$xrLyaQvf17oi~10K1D>(1=%{zwrX-ydTMK$I}^(mmyxAcerc{=aLn3?@S0v)ZB108FUg(XFCD5e;N^U=kFI!z9QSJdBMWUQL1;!qAvG1e^qQ#5h)`yO*bYHRw3B2VgAN$mh*dz{w()idY6KtbsDD=D2kEC4=JvVhQ!XviVO8NR<&&8oP!+g8d*yQ4FE^3|T<RhM1|_OMcL0tCg^32?cmG&r4ULO!!!h5$%D9-@yUXOC_)~*uh&m%d(Dg?lq}P4~!xN(G=;5Pylq3L}KU<HqTkM!rCgRlUkv%Iib8x66`i_p6-Rr?tv7ZD$a|ABAOpTjusVrDbrfFT&B&<&*QmWd>*TyMof1QXhA*Y&7M=AU`FVv{a?^T00s%DS^V*h9E3=Y`Zg$)3b0C$%1WV`<tr;GMXV9aB}~Rw_xo1os0-21|06d7;btg|z&5##iuyK5)Ba0}NCNe!(!sgZ9ZK-h$MFbO1awR{`oO(knW77H@YLZd_BoL4;+~@{kT|(o79lKW*Is`Et=vH&>Vpn1I1Tvuh6G?vO(H#=0-`IOSLJ<5CJs*R32}}qa!4KaLW@d<48pZhj5Fg_vn6TbM4%>;>+<5XS$OPd@%6T_BV>&Q!Y7m4P*H%i4kF0Zp-|GASNi>t@0XQbF)9YtC#T1<<y@P-&m#DQ?I&E$s$_Z6Ny_)l$Vnz7u)&?_A4+=xV=p=10v%Y6VT27RG1nWX%2tcnlaU7R1!*4H{2Y)^ThmRu$~Je>z42b7i#SP|`(YeBf+%#9jeWFHJIx&ngNwN*nxn;#faCvjbCYUcnuO)&&Ci7qT$7fAS7&IYtUkj{=&(ar|Ivfey_j8HsD}V&W+JA+%u~i0M~1+g=|%_(;Dd1qYO-?nH-d8Qjgm0A%)5~b6r6jYQXnDaagrJ&GBf*d&uq3uIFRsZqUj^-i2q)3!nCUokVe>>EN|_*Pnl!-P(B@0LNt|%QShGH%K1#RU)vq2)*%Wx)gh4D17i2=o}C78+sXh-Xjl6mv+-(%+Yd2K0GT+uPn@CSn;rG+O2tCQ-Y?pzVt+nZVKM8Gc<znf`v;bQu>{zBp~&+({BY}pERoOs1k5fdk97;)di90fsJsyyc_2;!D;Te@ErD%Cqwn*I-~g81y4J4^#^(3L@ANCNPc$1L3|TWF?Ou8&CSSEiduhp7MOUKbS0`Z<uE@ov(zplO2!(qFIswO;Y34Wri1`#8fG+DsYE0NX3~I8R6E<};*U|wyxb8_29&yEWu*d&Bqa2y^^wX^{KQ#7?7yy_mqn|K0jVeoVXYhfa`>;>O0lx=J%{zxpW4+nGt8d~g{I0TXIzcc+ztn|qwla8mpRg6W)~C=Ii7u1;u^=K=OJQ<d4w2lRtwaQJ)xZ?grx&V02;yZMVP_k)aamH13QPBGOfv9ekYCniHd%8B24#IF0fERmH)7-dID(6^HeLgA7M>Ssy?etdn!Ovn7;aHKzd-oShodsWafM`izVQ~Oh*m({{iffnKsL&8zBt6G-cRp&tWe9|<3wU<k#3GKRx5Pm%{&vA&~EQLb7hp}9f-uDB$}#-F<b7<))b1;S`2fE^7lrkwMM)v0?6hid;KO6Xc(g6z;)T=nANn+ydE9%Uk-W`$J4cJ1s5lXqv)7aDmbG<AplC4=GcTtN*1W!_9eia#49Mff3m5q<A8KA6fDbblg0w8q#y5;t+6GU<gx^(@tM%Z!$igblZ!|!x(SVofA*JgxTCX<V3n90@>)8kW-2q>CZK`w83iUN8L%*2IMi3QFOln<@q9zDZuGY~l`)A&r6bJq$Bx=E4V;9pt7ac0wjOVo`G4nlG{L-?WnWYqBe7?}wHJtTM@rHN`%n=|g?X%y(J?-AH_9%(^uFvAXX+%M@w269e<9HSL1ndGvmBLZ7xIWPCI~f0IKQNZeuavPoA_{aLWSd2+td@7H60{-Cv%2{bsQsZi!~lA07j*Tf#QO$6ou=sBCN-3kYNG+Z6BoCL0K!G=qi!MN#JCu16?PEMD9S)-ety!<&s<6+K@B|FBCrKG^m$gp;SnxDLJe;_|^`s-;ukhf)0`M#PZtrfc)ObYeeC*h~1Q_%PiwgW*%o1*|>Efb8FKx+aCxZxFpF!Sc%JM-0m+WJtpM?b;O7@pNfv<k(9dxr_Nh3N;&H$9)ZJTK?fLdF|=dVTe8M%;<*CRSDG9pS-XQTO_fI1|A3UGV*pYIIETfG)2>{Nn$ZeUPkgj8$T5-PFI-2bIej!qyfTCNowcG^n^78geH!)38b>kh6}}3KiNqV2Gl(%9PDU~m&C((R(DX{d*A13gT%U9VKo!1KcU?nor<j+o3{^BEV$I+zlvnn!@M1PNge5cn%=@^9!9RU~RNE{eL$mk$P5~9yI-It{g1tiLJ8KR#G{#}d?6h$QZ>k|GioeUrtBt!Evo&4YAY*M=Q`Ec;#wUuQEIBDxA#yQp9YV@vUc&oK>G*on%B$Z_Bupt$o9jR*^CQ_2=aqWW0JpuU!QLvT%y=F*Luwj;b)~If&09-KR#~%jYl-9<A4AzJ0gsZ40`i=ob7@&>b0s+J1yZ9nmf)&U(~lKPKwC>Efmi~&)d3xKT$QDfi>htGfY3TB-C8CKM4lfc&u1OEYEi`3-VnN@@}$s|Aeu^~vWO3xAb#(g59`^O9rlfK=_9CkCI_Ni@7%C^zzS-kZ@;+@f;P@6<0mbIR>V048%{Bg_Urv-TGEtkVpvu?Vj`#_tb;DQ<o-6ed(tB^MaN773?7-hDii#)syX^(T&4sU14{#~5eEejH84M2Zys6zfCWYm?;a$BRVZ9QdQk2kQTOVrsxL=)L2-QZ<br#I22@Fc1}<8J5~lpM6t39oBf*M9h82)C9-$7T20nor!FKUOqUDi4p=GE~-WuRCiJssnhjszn`V0pGbk3`+G>iy{j6l|V3`Uu7>I}{@30)}#inP2aGE~wO@D*g<Z!?t^9T7c;I)%Dipc+0=u?7!GKYXV2(Dl!_na*7yQtup)qzzeBVf4$yv%qF;#mVfgd?<Km102>)p1Q*>pLJKctq2>T*;5a<HXK9M=*%$6W;Eao_V|#G!itC)GS049W9-6a*)EB88>7G4T#Rb}u>f7l9P=>i12jt^H$=_Q8Hz(wlb}0D%jQsNx}!J*7<0=E1t6XhtZ4?^U@9N{<>#45>^V;M38lNS=o&Y11@z-2Hbc;b>K?^tkX@=X6Np}R%5nG6F@U&;DvYB*$XIX{2-ForE!%Jat|!Z)+RY$B1$PS?Tzt{pM?jL(K<>H!-f+%qP=AfxXpA{S_{a>gBV2@F!2N`UDwRLflVZs+?+Z4=5D)_u1cXTFQKAenG3`kF%`B<>`qXtvj<Yj0rD7U$XoP#=3}dt^nKELOm6N|X!n7$ik$wRg5~i&bG^84fb5VIW+i}XRGdfQ#2Pc5`$)$R8k}~FF5?~ovCJaL<Jk?2kU4y<P=~aLo@1f;d)5|SppI=i=V5#?&0%YqZ70MmujOPeq1KPGZ6VomPTq|X*z8ujdhQ9(56(X#omOL4`rQwTJ^r=0_&xeO|qIyf;QjO!(;vqP=Z&R6o)?HpVU9yQ8VAito*g#)m!Z+cn>TVNe8zdHqf_mZ7$Dm9@-N_qZXd$78LBdMAD|q9GiF&Rh@il4y_BD5u#R|KhB5dB(;P(ckGSg<LBH`eX?Q+nXkt?QKhyvEA=j$u@tBpV9${JJZw!KGK{N8g?(DPipA0(eoWnJBJr%&c9-(jPI=kA>(+NKkn%L0VbttMTB(fg>vNb`TXw~2A3ENytKi*J74+U|TBCD<=JI;DU7@T8C8ORF8jBa&DH=>gnUgaCw`r@!P*?fZn*&&OwDhS|E=;4`!I-5xgx?0lOc0;Qmmu4p(*&0~0=&5Wotl$LEq$s<(7(=`0-E8Y_wYU}roHu5Yn_KsP#Z%UIz{)i6FH<BQ7Yt_8$tBYCfyqg8VfQFYg7iDpePb9To=3eJT&zpjZvMvzkZgh^q(r`&+3`joz#oV?(P{lJcJ<nHQPWBaiAj5_IOB$q!jcCRQxf;Lg2^8vT!$s=xz5~`FF~KpDk=|>tZMGZN74}W#`n;*2)M+7mQrq6=dE}BGZ-5|nN*E0I_3?<2X@}j!RWpmoAYpmki9pG>W9l#sOTu|~m4#VvV5LG+1(S*EfOFnvkh>8EoFKCh{2u{-3Z>gs@NsZ&5Pt0V_36Qj6ASL?VFMq<IjDVF4Sc|sQfsE83{gmcpPgpB_5icQ%}q6gB&bKD%y!-3$X<Fv{={sux7GmB$oqkgQYS3i&<(QbZin-Uk;^*Sk*67Z;7aMnjD-X%S)qzgLk~wg^G1Y7m}+0!uC#YHe2>^dVuAG+xBZ+WlMZEmHD*@cimldv)eF-o6xAQ4d9Q-fPGw^6j;I^U2@*TF!$7qcDipMnvf`YX86DxJAp}2>B%z%n-;dy!bc56^E0%?AFHtahP+F(YZs+ez#c~~c<F%;CM%<hv&Vj&qk%YDRzFou&%Uq65E$C*LaMMb?=SoiJ=gDih$x&NY%<vEmT0OjI|4eeIX)ZDDJ4D>%!t#UKf%yTAR=v$C-AihD6WMf~HM1RRu1@<ol2wjg&AhdPt(L7YSi(@a%$``4i4g!KlqFWaQ3op?&Gs^r6RSo&i(Hf#1eJ|Lg1S+O%!bFJlhg|~ezm)~z46kz3C>Bqh^4HvxuQ+z{uYBXcq7+OIyivG<%6@SyutH#Vhl=17v%ag7;Jfue*Le5GDeZ%zD1>7klv0UBVt`rtv=#Gg$+Pa8rToELrj7biP45o$wV~uTsr|*gd2S;PnCqu*(5k8rdRTKn(~Iktz2_kdj6pVmieSt!jfv^hdQD-sxqY|(qKCGa1@hv`5frgNAHKXG8l`Wgc&I*1oI(Jc^F-9QIDw6FI)Pm9VkCk?0Qq%XWmbLRV9(@;}E0d+ER+bLd<@K*9u_@1o*@dE?1Pxr!p2$7l#`Z2yV8K+#U(fh;pOmh=qO1MBSXR=@t6Np6P`>k2;&h?a>Mqc{Ve`IT0w3IcwVs+{`9$<AH2h;zDgJB8ntGD9HXZX3BMdty{9oME<*Sn5jiyB{o7z!W`xF+Lj{a(S+{PLb+Yi5X6|Z5!P$i2-7Y%Isc!V6o>R-GWsPOA@y&(5wYW!+E>K}@Hr|su{uCYa8|;BXokfoU{>$`z+3D0!7A}k-FFa4Jh7hu*1Xu=CEbvUU$uclSjt-I^hSv4645A~_px$J#3Td(V}|-B>6~vDu99NG8#UE65tXCBg`_&MDCL$b8xC%5tN=}Fc|)icI@52w(JO~^+|6$v&A6K4q=$e%KeIGuUfgdrE3Q|w19e0y=b<eY?@M4*oyZ(lSfQj)y_g|+qO#e^KWaqoJmn#&ta@b-Na(#J^MX(lVP{Q8Nh#J=d~lqTEzz)sd1LGXPbK+3^LlK%?u(RxSZ_4M3PIBkf;?pgeYcqBEf>e2ilcv0r8M|xOe&tef5{_zUIhA}F=ixLSlzVGB`=&MtJnZ0oV2fLTu_tBLqObg{7{(p1f3zcaM%^uLk@{UGG=1_Il7}aS*5l>D()9w;~s2DnZ|^urEkCejnxD5I^7}vPX^_d74QwujbhBT+54?&%3`M<TLD3O(=0t=O;v872-0Gvzz6}h5B&y|3^la$_1dTvn&q%#(-Ac4ct^>b2KJ5}`C%4AW;f&=nArX1F!lUN_K=p=<>Y6v=7m<|GTOp!KvLT~DEG-#S1HgsHeuYi@uLA_qbdH4G*&Ka0tcjq%fno2+64ZVpxCYFMr{;QPgW(MQEc`aa341mEO`5eK6tpJ!1f0g#x?tJkALOTKW5Rlp6A7uh1#H1eIT6|g$9_rvr4M!BHBUjuB8jzsC!XFQt;;Cs)MNph~#oF$g+g}k#ynYgE62QZTvJjAOi#kBmX{|VPq~yA5Z@Ycj7|-+b*NbpJ*&9IEw2&4Tup%_bDW{wJw^L8h^*&j8>X|^??W&>kZ=(D6iu*8|aiBRDtYxXo&BE#hflmEMi=o_WSqMYJX!gO@0xo>NX{RlauU|!y^8gPh7m>fmb>FtYK3IXR@L&Pl3{w*~Sq{GH>jN;+cai{sXTdpiwvZogK$DQAmZhniWFUK-ZLtkM|=l$Bd)vq6<+$h=&k~Lty}C8HFTQB9edtPjHh$<v(=&9}B>LmuP6H?m-Zh0T6J4m^wru0#9Ly%r3P;cBM8@5UlL5U_+=8M+PP=v-Jm@v4I+TZ=Hbx@mS(Ys{sWNqY>afsE8y{@|F_(SU2*yl|7}PF+YOl0M*8^J^ihZ4hoM?<W*G{*;00)+u{-e!#jT9hHZNzx3$=#Txo^Zb;Ir2l_q4sBdped?G<j^LVH^kpSp16FtGC=8k{cfu(L7lor9sFd1G3tlCe1oJ`!M%I>4mDR-o+5-Bn4Gc@NrHX~7FCIZhgQVcb<5$y%=HS8gRoGwaB5Ch^`FKV{yoLq}zvm}1dScd2^o!b6Awfc=476_UpAu_Dbe_|zJj#)aJ<)G6EYZbay~4y3R3Kt*?@wV;y9B;9hT-}hsgjC+WzY%@RDNc){VzNmVy%Ix`@-?Aiwqd*cYu&kHVF(%*rlp#G13EEy^Sua~0wgw_yCcg$pE&ah=v1_rO#tl#o?62}_;81j_$u(%zJVcpEGt35X4^k}xB$6O*6emw14|p(cd%nRG&4$ABhh`A$o;QJzV-kdo?+q_HtK2vN#!v*xwTN-`va*t)1b)W|+frP})6#-D4dSj@HZVdTeQd$br?1dK%6P-MCXOf;#4p=rdMJ#SE)0m1LxI>OZddZv+o0c(an=C`<dv}Ic0GLeG$S~5VZG3G&mgQes6V&i5kiG0qX6CgwV++h*Cl=<kwwZ7oaP4b<H@AhwXT-qgQ(Jiv?r<g6;17?xk;bubF(xk(pm3ieO%5zRkXL-Ab~KLluUrH6YWxnes^j)K}M`d6V&uQ$$q)l(=c(*Vdq^=wQH@?D~6AdW@B+s-e<0&sZ7^m5^$vTpM(b5dpR|2Apz2(=e;(qq|}7wUN5A2Qp;vcOkgV2t~G(`v}h?<PR*_XeS)fsxsf$ro!rnRPXh{rBlI>3aQk@Z7i5jw$Pe(@?X&sQsjDQP7@R;oDTL3GpTn~cgOQg(6&E2bEgDR6t<G*-!W>AM@zy{X6|@UR>_UZ0<=4;{ons!kvO9G;Qntm$&(@?C(B>OId8XA9DJc;Jsqc-W;1(+PDm)E>W_A_^dX?!~)heh0tMb`<{~tAG)YB-TW@V2Ca`sfq>2zA}H332S&jPDtPbdSUmlZukU66yJ2{8I3f&uq%;1#-GI(C)?SsHsU?)@xjO^&W#7Mto`c=%iJ>v3yY<c1g(a40CN5H0o4{muiGLMTREhf$=V-F#}Nf*4(2bGDc3>X*6tZgxaMK6>%q!_yo&fq-+v^!rr!LBJl{6I$2EnmV%!v}UO1Zs<nu8)3SEM1%Vu&m~?!<q^x2A;b1XQ-_rda9D^dE`At-nTzG4eEvQedN4H3wp}9>r~7#EkYiZ_7eD40qb*ptqSw|)5JbHvZI#qev%S|kI>}si)aWYOu6Kec8*@IO7VnLIk*OEG8R`&hztQEhjdU!M9&V}>v;5^6r=tXCfaxtqy9KeviJeVKlbS@U{RplG7MXL=aZ4_T3}HL4l9X52B1PIt0D^Jnl9mfHX0AgD2jg^Hu5A*q#W*W-q9CG9CgFV*h&~N~k1PCG671u>0$Bv^P=)zjV`)0bY<5|>M(mYE0d(JLQ0BgqR{cl6uMBM1p`B1R!r1CaWFw_NK&2oQ;qviDeXOKg)GE3ro@d9Ane!kZCtBD-dxuEnE?bMf@GKQF(=*Bo$R~mMDcbZ<D_tyxQs>6Q11#8*>AHX&fNzh{SLy~L{%#IIG)B7rhXu@PG`p5t<7RSHQ9QDd!-ovUfFPDsHAMKh{eDMuyTYg_og)uW?NmdLvqU@(p=7AVAQo4y1E3S5^kGY#DVsC`tccFYuserpsyM;eRL)_tUcF8{sB(;L7)~qOi{TF+Sm+~EfK@8s7<ouf0`&*O<&34bg1rbd7Z;ng@>%~x-{RWO4FsDUp+LdBUdOr_oj}x%0z68x1CXSo3hwPVOqrj6%MC46`E9IJaDB7oYCTzP+4vO_R2CONJWKDx#L3Pcf^645`d`jhvuMzu5y;n=0o=s4PsnIBdqP_$!oQYbrc#-!3eIj!HurqpExQ1?jGxVX<N7)9d%?uZMZ@qe(yU>wV-kz83I|qTM?F0!(6Q631AqB|zkl{I_?k_*iNklpbT#SoLe2>;#JRRVo7J@{WTjqaZb<KT)9~z&>j~LVG@M6*4gPnQuLIAy#_m@Bow-ak&!JE9&ikb1ju~~|X^~(ERgj^Y7jA~oy}K#7S#GF4h#_)Fk0HBnSdcwz3i(y>4;#`08~B_6kKR^ha?Dd?tXW?t2bH(Hb25pwZ?`OAsulFTxaceBUs7Jj(p53T3z!jmQ|NM$l2yuU_UNE&q`UV;;CTfGr+98{Yz&T;e9CtBunrJ!)t7J^f~z1wU)`*O?>6Y+LEV~YS-)Bj(;!=cikgn&4(Gd{*%qYX8T0h+r>gJnGwh*7@NkccXI&76uIO8Hbsp4M&A?xEiv<Mz2Ku0f=h_4BwJlPhc7F)~*+%EUFyaZ6?nH<(I#j-9-QYeL3@6p?0`J-29#+s#x6`~=0NSNH!n)&UN$2QF`}?SH`YzP-A_~6Qg&hk|y5FxI7bE8{O6<-8r$$)dqp8#0IE2B^NfuuWEnd~xtwH}!YGy=&73?59yG7N)BwV?M!hd-!J!Us>{#)+oy%pyd(@2r2TPZnleQ^CSN7(3dA%2J~;~`vdCXKf!^KlG9VB5fOUwcid3+zbDeO!C$*w@SB)=U6_(X+a&@eEly{5*>4q2m}7Wx@Vm3(z!5cGMgwtRz<Xhp@DoZfl{x07i~?ptmMsV`cL1YAq+mVs~TN&E<fN0Ti*-10RLaD`vUzamoTv<=WC3%zuvr!dI{&@;K?D^oPQz>`f}H5F8yi@vK1WCNyvI6*5%1rKZ9kDE~x9q6|-554$gwSrh;Hv{iJB>t=-32?`R-pOf99p5;qSkOj<OkvfyMPu9VH-Ok31K}@a4TOb;IvQV}FcPNF?(PhFVRcWY&f233@w2XQj;!Xta7oL~10(pRYWWc7i%D4&D4D5zq8n&}Ij#ll%gyw~yM{<z|)TMidv!QAt$uxB;@W$*6W2E@%@hf(@afVGzHYK2dHmF}*aVqYLkA_@lBCihPAojR^ro1n2Dfv+u8*GT^n_G|KPaFsB{%WpALi=h*HG|npHxYh9XNa)JRMC7E21>ZnClQpP<NP08ahP~B^9{8Y>t);R8szHv@AL0K3;|1nCOw)=TNbbo$O>Ukqr$~UQ{ua=&zu!@Gl#2PLRQxp->P(Wu}Nf5uz=i9D*1=v^rV9Mz}?cb5U4MKM5Lc6Ar8OIjhTz?W&geaZMb5@+Wrfxg>&5b1mIqGb+EA|+hc--@&jhlwy604&e-2}+N7?%<1831u#UZPvQ)N)%Ha0!+WbMJN5sXsx{BZ>6;E~*y&Vlo5`wez6I18KK#m!3bbV<1KJh97Z?HOrs@mIcI86nKbZRXy$2C}iFv8#atW!{-^JC<dz3PwH_dr)C;`;u7%8^x;zV84DLluEcv$iJwj1U#))xG=nnOd-6R)L2JiXJOeW5ltOf(iYj-u>F#P5mg$pdW>}mdAqkaPFf|d=dH6`3ERTD1kQpJ*h6gDAvdaq+fEOwjzqbZqCZV=nbl1!LXd?l<a&0!9~voEYB980u6pggR1!O(Mv&x)E_AWnFN#$n7dbjk{8tH<U|lEm_B31UWN7PoNe2S!ehcnL=F`<CzHCA1t9o)TxLc-VsIF62xJ|0BgXCTw=xfM^-|fG(~IaDz{XJu4t@0>KMts}n<F+R<~ieEY}S<YTV7B5bJa?JRoglFq)!!5M(+d2H5g5iXanXZl?{HEV=CArT^%{P`A9q&*V1Lhof)<W<nPdgLKwN<j_g|L#T+vtO)3OrG~?`Dq^7yG|D&eLF**<<2ijh76k+o?92ofRD<nveo@djEHy)wmmKu3O)5;Tws;-W(47>Q3C$#n{^Iq^7jx<M0xDtl3V%Mdo>4S_Z@B#vQi26c;9yv6z>#9)tS?JS7sQ_Kvh|IIF3#PcVb-NAHy}DwoD^SRsgU&kqJO*+vJ2-i)s}Xo)?`Z3If;LzjDciA~<TV4?SRoE`9Z5yq><T!ZbQYY0Sb~=JR{>8skA5Xn#awCux?(gEIS`SX1CWiLPGey_$zBveYg7jOBk0?R_yvbSYFQ76^N*J4_*0M=S+b=}Qf6vWa+Az7R8@5fP#gvU69EqaGKP3`YzGFRrd4V!HmOIOwN+d7&=`{(!|XKS^VsQm<XwIYKXD_qU6CpoDYg2agQDlF{jYpo%Q@BaAEtS;+Bd;zLifouRubYVLRmW#Ybs1r@%WH>@;&8Hv@^PDx967J(sZ6=^jEb<{;-MC*YW*r85*^u{+IHmRa4vhhvL&sJ-L#*!t!HG(;2rN{n;Lf=4~1fZ8CL!&OUhr@kIH_Z6{_d!n%pk#wT;Od!i9P9S(O(5XdDuDTz=m+1P?M`o2b6_hb&a$%uP4#oMe~NlC@BtXlZ^Xj$Q24q`H=(RdmfE5gpTK6h@Gk&it8IFeV?;$+$T$cTGSmh{)%JOKe<M#M>Y`K}K4lrS0f@gZH-F;QbKj%rUR{p9hs{HL3yC~HIEhVFz;tCm_$R>Y>uvTRf3zmW=iJOz1UB;ynM1940Rf^lvc$=9zd_tGsV<>BkPK340hCYlbry3bFCQ&TvF-O92IL!t7Vrh%Td*kv6jdqgCdJOv6C%9MDdrK}?kY883H;h4N<A8!>UB&so1SqQ`lfl#UxEmW9$iWaq&^C}dPy8J*;^eDcon+Xy$Q4XQ{baXr&wZcx9{mW{Z<y=&E|K;|jn9z9bRcl4L=3E6aCOtFDye++z40pb)oU@*?);)g}YF3v=y<?5^y?2Wz$WYvz2MNhCONuFv=zlzZQFN0rSLvpBJJ)r=YlD}`gp8R}PB=BeN>H?uA7ZS7W$U<FaJ){VsSoDCI3qw|&NhRk0844<$P1oMYQ~=L4^PcpnKA(c1s;@_zCUVMboip)Dh9FbADJQ&E6?^zRL1HM5U|vrEC&rj-rKEo{#2Z%$Bl6YxPTx$corK13<x+NpyGVePKDXeG18B0f;$u{fEJJebZKJpP)5mLts45VeYam?Q+KN7(R{RcIG<B8{V2QRjIeju?t!pz!Kd?)qC9^8%byk(-I`S7b?7crz#B%>KSn$GOBlT9S16sWwKDa>Ziy#TmR|alaI1V~yJIwSBoP3`cx7gP&_L6Vh3dGoY~8lon3YO`S(>r%c%5~|A`f>g9G@`<NF-9Oj%@-)lztBA3`!tU3kvhVkW!*_!myAbK&Vd`G13zvB^So~Ma+<tM1W2gR7M0LsRdIMbumc;v}Z#?;-L|}wuNjA+CQM>h0d7b)EC_x=wvY~fIyLPaGYRJp`}=1=?<02{v;%6!i0sXXz^&GGNOd^BHY8obAyE)>KUW%Nr5#ePs6IEsobB4gQgVqbdH`+#x})_VT~VFXge{1o62UhEnghwS%;8})#QHJZW&$Eri@(4D-s1W7E~iRCpcdwdicD)%Q~KtcG)0i9cJ8P3`h934Boc+uzq{p2x>eGNg(V3;0(E;`IPWI1s!f{u~dklhDLANM%B<(t1*H}^rS>3O3e))CyyT^Q>kGChY#?nosY?=WcbN7LQn*=FaRJPkcb1~fH)jbV-U_0Ka@d76q=k17KkbVp$f<#2uVPkL4ZI6Kp>DX01|qb4F4<my{9QeZ*1{eBBs&N0%r2{K}ZplF1#HjYGeT3Ii8!#ZBxZourKd?j+F!F&u0$wprT1s4%PGwm36R{#@|nulzm}YTtU+xOo{wtc2KP}zllgu@n)hY5X!a5Fm(`lNgtjLupgePFi4#~a}nps(K`-$yQmsC2PLlu1;-v5bjTj#6-qP9w4@UAiZOOf;S;1~n1}_;+R+aHEC&i2xV^&tfJ#)n$+-6MT-A*IN|rKkem0qdu47=g%JW8c4lQn()B#_b`$)bLOWkB|G?!TXrO7)Ui=J8rg-Ky2OwfXiSH8M<JWCcN=;QMJkR4EEW(oYvVpkY?T&UPZ&rO+E(kJw>$I<@k{<AwZs<duJ!D@%ZpLlE`A=7{&fpT>?@j;uuvOoO^{OF}^HF+wffA_E7a<1Q_fqV1#{wWaxD<=+dxZU!@r<BpRZ?&e|4FQX?U%y%s@2AKBk<*JIG^5m>n&12gBOR$BKU4?^N||%m>i`@am?%9?vwwsGnbA=;vL9Lx7xjtiGptD7UufbKkR(8}Y@~UNaEp8Z3VWY9WwS3i>A-2dN=!73PVFqWhv}dZ3+)!dWCMTTO;)c}m=0&n9Hmq@;{f-iajlBsS`{Pxmo2Fc8gbh>fTZ}fV@<zOf5P+5Fq4FKALt7pvzs}vwkumF^i}G?Ls%QNJLEX=-}ABRYVQ+8@M&<Y8K@z@*DQ8txzO^$BS3Y9>kv6DemC|b1phm?p)(-i{m^DH2!rkYe9J?5-w6^CnF07%Nvn4tICq-!E|l7NfpN45FuAf@FOY{kAk@IhS3uP3gr}`Bf{sXQ7PS0%uiB%sp#^@VChn4^;iuDKo#}tp4Fu8P#M@IGGT{1X3M9(KSKazU_P8r_<k9)6(!tYc=718rfTzgqpi=xut2U95>_z{+23otpPcW_wyi+oOhr*;Lt{8;gO_Rgmh)O^3m(#u@Fd&ZQT(_+YS8>=4$DD&Q`#DvjD`P&VJJM~9hNzLyJSK;Be(VK$Drh1R!w!GOH=R$Oum(u$3=$j^pl+0Ohtu#xHCRUZ4G4i`4*K7BR^q{w$W2303vIFXWZ3wao#>4V$0qcX9fxHUFby+$tBqH74KIs@EgTkI<^R8D%}CPu@fHKo&H4uoPc*08{KKJyV5AiUkv|qDR#s}syKlkIlNv<W$YPk$sLn+tzG#%F!U7@pLrZy<)VU_@zcB;BtvJR5{3TF|vs_XrwB!Z-=yAKT5Zt5+r?j)`6&ZOo{*v=QZN5#;Fq4rKaXQRm+f-1<zKklywC*Isi%fY$pk>GDt9(UNW%z%XF@hKT+h;1%vp$tqSpCp&SL&|!heiJ!$RQ4vs-t;5=prW*ylWO_KE`ssGow!nsosR1I|Orw^BC<2nQnkXeIH;o*g83hot6<#`zyyZOuG*Fs4FBzkX-X+kpqBQ7EqJAs~8%0(zXE8@FJrG;wk@iOaf#eqn6dauqxCLenl+Ey1*4re6a|hb=XF6m}EN0Q)W<Oc55r)(IxWCqu{>AI^mK1#@NY)w|0Ve3fa7#0h>O@{5e$t1&?Iy79hX|TE!?ZjJcpqguIKO05(4lD$`S&w$_d*OJztXD36TDb9{70Xrs0`I2G1`MEBN=+(vF9T;EXdIT&H_2vO{Bgh~dns6z6=-52JS8r=mTBZe&`dE48!%0u`zEv}-Z!t1Q=T?hD{wwa1~oc`OA0Qv#pWYA04R~L66-nMuzGRlKNY97qrmnX_@0uwawvfplrs4D0+y8ptw%}@@%njh;~LzGesa`lE@>n>`!Tvm<PyAm#%4r-RH*eGmxaqK6}Lt~z*ZM#2W?@e)J$}b`=<nn^zwUfBpq4R!_PaZ_$c)0r?nV=5hpFm-x0fwn&{RycfPO@rZiaDFJi3o3dTW9Y;A-|1E-vY-@DBqIZVWusR+@&8Vgrk8b#2Y1d==9B<c#-Pp1A*WMG3m>B{@=jkAnI)Q29!2Ew}ND98|Y>AA+kIbMRh;hr#SrxT1Pd1^?=BN5p`jj>_-oX4@_(w?Qy<7O!?yiI<rg#tZa!>{0U*KIdi)Z8r1|U<`IC%*$!8vvVak?<MfR$FYHe@55v?*@oiL@aeO!S+MM_F30}rd_9tswnkGED%^RDJ89@!xnHm`ey0^B%1WlWn8MZI7CecYexIgJx-TLR&fl^t%Blk!e;0-{<)c8(Gl`M8XscLv0nC3DxKbcOL_OrIb*sYX?Z@U?w^iutC#y_%Rq!1{H1ZP|Q$pBxpbr>RJisA@Z^b(EO=b_hdm^=!_?n>F$$O9yPSOn}BzUh)Fx|Tt%(V41i_9X7)`&5)|IhSs+cOaeEa8(7Pg$rvKQ`2bSSWPz2)pnB*%>Z+E`JdlyVy$hMx*-wQ>}*xUCa#S-T*NKxj8vXq!<dW()zv(^>G)xq5Cka65<$CR$6E7xK9OfxNWj)tbT<M3BxS{5aULi}Esuakfr{vI6+5S<leXnHnzM5@KKt)B>})gvp5Z%J$XcJN_WhF`>g}a@pudd4*Ky%DcgPar6y(AHv3$?o#jEvv$Us3jP1OLOHm(oO>Un5MiR=PP<ozSeq#wmP6d93yw=#)jh=CL{&$WQ2NP!`9U1;FH0EkpXPv%7pr+X3EhrSVMX!iC!u0qkI)<_@-e{4ul(Pjt7sGD&Z%eq-rELvNl>ZM#6onTH2No!HC5*S;!ab#=7!<s#<*bu4SwDHV;Fxrv{)X?wss14T|XTlf&T)b&Pn}zNBLghGQX8gs+!-2)30~4u!g|C;}vRmXfl!vrk61>(QGc;EeQ0yRDWtv*rI9*)MHqC+FHFJnFH81_@$^e%OM^MUM6rfwe)PvNjU)>*c%v-c#!4m0Iw>#FDo2Hu%Mi_GGC$wdMevQ~Lzt58clvo@lbGx2H_@ua&eJYq7DM`t_NNF8Zrurb7Xfc10b+roeVN(e=_X|k)#Po}DN4Z~nCv)vvFTb7X7<Ois1qNHGuwmHpHF~hLjTt{>)u<Rw^j;o3&@c*CI4tzi>P4`s92$uZQc{O1yhend+t|18I>g1Egb#ThZYmt8lr^<q@=UnWdwWweCaJ}%jX3!Q#yRbXfVcCYu%-BgxKa$YHvhpN^HNCSMa!!8#ebx%YIiy#5=-@`>Z}8W&Z@9DV$Mv60o(?P4;i6W$Bs@gg%9l&2|vo--cF%%{bc^gL#Ps^Sk`Fo$1_DLlQUlXh+!O=SJRJL;zlJsP3|Ga+ymcl&&0vdn-HSB7aiP+lXXvAo(Q?&-z(P2YOZSqO^|)a{iXrz8zbtT^Alveb*{;JO0-a$x)0`)2t4Su6-6oJPU?)cK7f5S1^tBnf%!$vG&tsjwEu!jTaKnW2rz}(rH9f(<|K{y<$K?f(->p7yza^zIhNcPTbB$aIcl&l<{-hzhvJ^V)phLjSRwh#b5N5aMr~S|J1B`Tl*XJt*_TNKb7S+vUN8KvQd#UL83a?SBVcWOfhW{4N_974&ZX9RqTfl(FCXwO07p)9Cu01r1hvDGClP05Jn~@SiW;e+k*T!-Gy_QcoTysO)x=;5%^t5rDsuEgQzHZuLMa8xHV8H39%!CvDvS~zg3L42<wHXBS*Q)%Dk>gNSh#QejaSP8$bsKL&UmejR$GpOsM(>D8*Z_~T76~`d@1G**O=Dx0HQz%Lr6C~3;x;0e;)4p8sWoG9GJglH7W$(O-`onLJKG&!#l5o4Bdi8kfm8c<1c|-C;W7(Fte#x9D-rKk^A}SQP=~xO^)NFJzhxrkHn2pk9qi4Q?dLtt=DfFLXt{}VO!{6(FDV#K2^li0Pax7DZ9QCKr9!W&O$9j)@!a<piA{y#YPu983J*~7~N`mAs1g1T%cpNZm<-L1G1IG%3_|P#d%alooP4BR(fTsP~i-s31}5Kr!uDI*!R9m3Ck=xYz;2(Bn8Aouxd1`i2Jlm26YcS8{S2^McqT)#<PlK@_cuMkP*rinsaJ~70N`RD6ZgAzhktdFL?ag_PeD^WoYV7FHebrhnYSHF_MTYJ<=E;zX}~5Q<9L3#wIYX8n+oxEBVV5$=dQH$@h>FPn(@s&H5J{{-ko&BZqQOie;@RwjB+4*@GWegZ?m^Y#CGZ5z+hDaS?r5w8H$9C&q;?Qmq97dlH)g(nfby3R`-XLhhTDLKE#;8X&6}jdVB~_t`3JSCSzMbq(5K-Viw&+YttZQMS7ZE#u@H=25@PDF700?B;szUB<ga1-ax2n|hpqz19F+xS8?s=PMMSj&Em%GwEfPPm*fpVq_`1=Zy%psjF#O?Rq}KXcV#>&1{ePJZdy)AtQ4vlk+^=mVPlY_kG04jEg#^T5Cf=R$db)6dr6Tcyecg{a`{4TQQ~92F3S})d()i*k7zYhXNktic55m9%Rzwg&HrL3z9;2|MoyH`+EWYuG3E)HKA~G=Mot-W;hGjpnJ+^Pnc%d`^js6j?vhGi^ruHv+cx6AuKv5)~%OS-z3^!;l}%OlH@aC<mfFvf8Zri8&CPPBp|6FHm*4OguMsO-+U3%W|s<_Vnvp?*3?!Tb~w8Hikwdr&@BpdJI*7AC^b~l`LK_iqoATHiV6S8S(4dy2SyAf10_e1kr#1Ya%Oxg!$w7Epwpo)a>8wgofpHMt6(rY5MP+Jnzs0KMN01H7lJ=B1b#&{@dq#=owA?i0yoLxcjAZvmSd_MbK2DiK;UAI6?0RpSIRe+O8;@eDC-`gs$WuCJI>deyuPUr3x15%zm`*qk_5LvR+tEorEbl3A%ny;(xjmS${U}B2;q<jr%AD}54{ok(QD4=Xw%LRcr&yPUyvXuL)cXK`s86nR!elM2|y8vl!E13Crzt1zK<P`xy^YlgkQ(r=Z)xG;IJChXM%C0?hms`FbL#GyU;D?*+@L01$^2$)42O)tLy^rn0_ASWiXc>aGlkwSqd$WSx_kIc$pbX^)Gf;CAc<xya=&yvxax1g$#W*f^c`8C&IP>X!#Lz+5s^ts~bj%nO1fafrD1pHRaI{dEp4=6OJd;fSKkAK`RQGv`gZJ#Mw4>h~<rnq-Uw*>S$^oU4`+ysWwrop$%11y@^&kOujKs>l+?l6qK(U)t)nDMH@lrUU><xlF|@>W*rsLONOqf8A~QQ-hpt>wYyeUt=axT{Kcq?HF)LHA7_5NQ0l=S9H_Y(3_n$pbx%J)z-G70Vq=dCHje&h!yOZ-Vb-+Ok@=O;F$BSj=myo@(f7a-nrs^zxkw$HD`0nKGc!ISOp4Zl%oilNgPp$uJ=U^Au;j3*stqcl2vF}ACMVgmOMY@rl1s^~D$B+g$?xxK^Pdlb6Owm}v&I|+c1;=$Upxvxw}V<|r>>v=$6{tkU|hhRjJPr+)h+d*P0WT#owlXVWZq7YDLgBOcb8*;RK)~fEz}|P0I#fQgTXfHsR?V_<+j96RppV>)kA-+sI3HH1Ynv1O}D1{3-vDEcL6UT&_-|Iad9+(;RT3O>_?O<Wucfh4^NZO4xW%rCuZQrU7V&?WN5gxtW!no9EqlChXA*Urd!9gK(!HM_47W7M^=d>x1YAK=IXMQ?<E#r4wuq3s@z)iZ{i)!29Q~lA+@S?wrt8j-(#OoG@EqnT+yf%KF<-@_BH3BDU>H$*mm@pfWp|5@@b2tIMoqD((j*C(XrvJFB86*RA;NqVy!tN-RhO3_ECN(Eg@7h_4EFEVwSbUvFX63f2vCWtUbO4np1w3Oi{E_u5*R9kVXj0ugoV~PYlUnzm5f!>1>~%YqFuI^JBosR{{EmQj}~if%jfV<#HRe`8xgZ^Y?({I!pM$$;r1{^Q|3VG%w>xkYFp2FM>w#BRJ4HwI~W~!JftK`#Oc{pqcj23(f(%$!!|u!&n8Nda^*C@kQWnuzrO1OC+YrlQeApv-GI3qX2L^x;+fRNGlT5!-#s&oT?WNZ>1(RfQ}Fw^~Gl^x|TF+UAOs@$rsDUc$4&SOfxC<j9NH;v*pi;L@^sPh$#ehJWSEUakN+jKIO`d7ws@?G?A<C>X`Hc-zre|FBf#ET{Ac`wyaCa$OehcwDb=y1Gsh7fSAVY42#VlYX-UCWC#I~RVbp}&Q@`|O40@U{WgbQt7M$fFyGdkI(y-FvLv5&Bkg@<HgaRToo!VNWiHB`)Yx^zC6kxiNmQ_*c-#ua9~Sfm?KC^19C|yoe!3HlfTkPKrw7P9mzo8hO}<U`AnyO{=ofB(Z{vW202MP?fmM=Zhbd7Mx!fdzCS$r1y@dKgN11{R`~#Awj&2nI939e3+vTE^Ziw?tqC{AEBXf)F!0vHBAZX7ZIs-{5rLL)FJD6uqf3r8~<AHxO=4@ZmP|p$Z;ra8PiQnDBvRR;zsAR#y8WKR=6!#5%c^}U@2%vI&oJhDrT!xPHENRLW`-KS@j(JINNU_{=AgfQ|H5ZXmgn=rI1ljiA1h<H!&C=DRF-)FJ2xFW=dbz=2SY)1R;vVR%Ps@4zl9_#6g|UVm=qxrJsjcq@WcK%*K+h?^wkjWT$MjYL+0WV~+w^m0T(Gr?SN3XgPt!B6snK32d`1p88FQ^S?5R!sbilKz>4E^Xmfz>(DhXSov=xKS8oMfyP>!@ga)Oe`J{*a37qlW<8g#z3pqTU_>V2GM;tG`f#J&=($*jYvnqTJ4t`)_2`q~-*QLcnuSrv%d@gs%ho}~OQofkjP%;OMx5#(0(h(cDi21bttv)fZHXkZ3p7ZZX0PeUQ@glAh<m-%Kk+|l#Gc95e~vKdG<=)#au`PX(aBQk)PSE={W`!WDJ{W+zW=P=G+pW+GHeDcF5VcV9ahd*UMGH!xh&nXNEyQ2EYz2k7j_F{pC4{=w3Ab7(gTr&6str-bE>5irPVK-_~IuJ`Cw7rG<17z#EfZM5|QD2qaKSiiO1XboCY!K|E1hJ31A=X0xjb>-u|4Vvyx=KbaKx5dHF5#-5ya-=*i=7SIh-{WfArmg$?SwW<PiuupOQ64FbTM)lG8BeEp<0%!)xIa01&5=lvA&LyGxI`9st}S1p+J6&(lmNm6W$d&bAPvJRPxuAFa`}pzDm4`gFXyty;_H<hH9uBj<;||YBB#TgG)RzPGdC`Tn(g!l@adk9bNb6fwrwkDhc`myFQ!AD;`5K&;VB$MtQi2#cvhC7yWL{dG*%hKM5xSt<LiZ0Q2%g7bEvz_IyAAh59;QBi31ipEe~7rqHNEvl^7jP%v0KAIUlH=a$Tjz$cHsfy_(ImvhdW)Ke-BHGQCIr*#F|^K*Vjjb+{-!|z@V)_==Q!LWJwrO}Z`3sfm7F=}=43Njq#*F`>OxR%`kBQ*<MXP;spSg!z4UFx%nCo^_>&GhrcA=qb(@zO9Faw)b0cj40N<FR&7{}qW<Vm3h(dI_v@=9#7AGeuZznOroZB9+Wva)U%1VVvX7$U@R<b$j#4Oh4%r32U>>CP{Qo-Zh0c+4*=4-8UPaJ2+S)I;97h-i+v!L;8=akBbqV^F_ubaf(jw3a}|U{^nnDP?Fju*nd9%sq5Xbo!#=E;rdi`(v)f>i#?GGivJM9QB3U@9O(XS!;t!$f4Pc_CIOpZcP3P?nB(WcQw(8W^q#U}(qCNM%Y;w$L_Sx$Ex#SVplZmVu%0DVhggK(c$r1UIhj}{OzALixW_vR`MfTLd;yS-Mtn%MXXU)$Rl@edoydYV=0;ck4;}Flh(rvGNmY9!Jm=I<<-FB5$t95v->~^5$Mswnc{GJP&p`2y$G73=prgI%L4w6Y?#dSr^*|;Q28h@-X<MX<^@iJRZa_Sm$6isjy1&PnR8Q6XoS83>Gq2@is^uMCzM+hR!@wpq&a1RwpFFL#SVxJY>0si}Gh1aWaM<6|c17o^2Y*}QRc^KBG3-is&2=~jyB^R8$AzICR&;#@3)l4~4T}bK226MiPAX0C!z|&h^y>Qm7jv`?k!G-kv;Qri;%aBHbGy~9$SZ$kAB}LlNg5%5;nY4B4KoVF_I}e`q#)=zz|GTTmsrGeP3zi9>$h%oj|nT|mbS{0J)0?vJ*&t6XT5uWj2%tbjb7fW>**R^>`x%#k21`4B|jH-D00&o5*h`bZ$|;{?89^UzwrWFJyFaO`=gkCw8OC0$IjKgmffgyF1dW5i7=DJw!J8*T3i#U60QncOQ#9ayWUhe*TB0nLZSUwH-i!fu&9dW?9!g{ID*teo^Pi3bqRCIFxi%%*@-GuCCv}3dh}7$?`5Ns<M2=Fw-AxbdOq=W+Z-iOs_Q@$pFAbodQiih6FDCV-S>~5ULTnU0R9>fG=0N4jdlW-qxZh}{{fca!vdGu6CCHlIkaC?$2p>h4eyp4p+<=gEEhZ21`kgk6G7LJ4AbuMzg5S_$B6HF;N4jI2x#GWIEzqk!hG}?aVx!6!QySX%lXhJ9tf2fPsvl{?VT6oOW)Z6e`oY+e3Z#(Q&oPX<XBHy7T5jG-Zm&DP+A1@v7E8lZL0)D!?_Pk)$OZwh*DZ?#h62axYTB$C}k2RGk~$U043;SEu5+~m9Z((hMPKttyIB!wRk_K5$jjtRSuk%tsjR!@KCVU4Fq4o8nbB|;zsQtTYvorT#PQ|lrX<JrJNGEu*ex>Ot_0C7JQ2bPnjzd&d9U=C5zT%+(&vdK?z^udKu!*bx`cofrnRB_VHE<8aCGvLvl<rq7{ibh!E*(YOPwY1J0xsX4MM7SMm8qxY3!V(V4wxt|fq$n6yVnP_eQA6snQq`aC4}T52BRv1x=3fgw@j_!Ko#<oFCpXI#%4`pBv2DCo{QZ!b)2M~yTC2~F}osKJ$UPa1C6JZYLe0<gYuEk|4`Cyz5c-waA_1OkJMc?0Jg;R;>*#uuT^zOjFCwLBN!s3U06MU5S}zVT=FjaEcodX)j9)ZVgH#2m@^4=!+=uEfVdR<9jE1CFvMe`6#HI7Y-qc*0faqhBNbdj9*5rr~H@5kFX4DAgAOGJRXN))9*F%Bo1+yX6kt!LzG#6U!xA%>fePjyi=5ti;&#2XU$dG<c~!RvXTC-IA`^6eEY4vuMeX#@MQ;-ClwY5=$8$eF7(9LxG7j8)@|*bk87ZEoj+4$`i^V4W<S``tcxd+llv?zC>cBlE{d2K~ZWD1hhsk?ZQ2I6lS;oI-N|PozO?Z3Z75t(HuRM2_`zKoB)Kxiljl^s;`?O9R4{gBNa-zZjkB4f-Ij{*3F`5EO4ajnh^jURS=C;Dc4+?D_E$+W*qKHozv8A>x;#!D653K(pCqbfFM}W2|R3kZ=eTdUW3u^LmZ@F^wY%;W#{z8XBMeiLTjuRcoiWdl@hze>T06C_8eDpZIH|a$te~DHL2Rq6)IdpwOrs=SPJ-FQ*|Dhw$zQYMSG7T6_~>V{7SYb4n~C+H?ldC*OfGv-st;5iCct`Yo5c>>gZakFo$uG30=@w#A)kyM&pOqDQiYI7mg78;+sJIRlY|`($*Yj0Ov@U`;$B&==vaAR>>v_tM?1k&Gq%XbC!XzPyh6D5;_j>NT4p-Q4)q+35fz}E#}odnC@KCp=-CjEV|IISK~8DV&*}R01GNToVhcWz+4>}0MO0Iof&vzqTMl5#AFNhc?%n--KLVeBsL;w`=msY8$Bg?Erf?zlBa-ex{m7(pHVT)ieXF3I2~^mF3#4F)|7WvD$%zXlu><M9XuyWLa!a!9KMJw$vqIl-saMi23Krrku8h9Sjrvc*4P;Yl&ptRhY*>>{sBU=z_<}ox(7I(FuD`F!inJqM&-SfzGQPEvV0V{-)ay7@As#_Tg{rB5pF>9FRdDlVa6SD3!mHcslk}Hm|PNUw7Cn}_}oXmrWWb)?IyTix1o#lUnYQ&EQF6@KKRs3<JliuRL3AQrRgM79-Z%#F3Z4Q*audb<W@?yIIj5^tZe$lQb>3e54dct$&w}ds(>5+5zn%<mvptin@ynDnNfsYECNh$UW&nrM-CqEP_pL5N4R_#eNT19N(<$(=7kkS33JOHFj$KwuNkcIN@5Bf?1sX|;tXRdI$_h{3ZiCSJ}=@Egb;I=Eb9Z_6(-}yY?0*O7im#M&pJIgprtGBS8+|-UV^J<o(5sKn7_7Xu}%j{{TPr4cgdzAj3^ewkvHP^$ap<437}eO8J;`;gj?%TSmpz?>yRJOUf#TkFPpPV%R5tF<?e_D@;h^t#Iy#EtvZ!2gAZ0fstO%2v%9^k?)sb3$eh%GzaqF-yK#yF>9S(q9ziA6GHQ;g-B#6n#PhCYa^r+1EU8CzS!re3(22+t8$-d)xo!$<CUk`VqgF;Eo{?IllPxw2#FLDguJp+y>V;5z)1-|NQaJQf+06vp15g$7X|(<jO`unD=Xu)auG$ZBy^N*O)0yih(U%7pPVSrJV!_xf)NE=&V5E{ABV6#dhd*wtp!Es1X7uqzjTUBMdU615?yf*17JC%=8Qf49Dj57pH5F$rm6E3uP#9tZDPbW*k>!f!n}~4qT1}&tc)O?lS~HS;_MKD4d>Bd`g)OvGuX#n<0H@$*5l<$)4656F{P{%V7y|;UIHF5|UE;B~c`Uq)bC4@H<cA;2$!4J+>`VQ$g}zT5GF)mVr|xjVt3s=-A9#QUxxvlH)XKt;Xy8Cc2I8*!6-YadM$|UnIM|B~NgiLXe%9~ZYJsIg6YYDI)h^JU1K23J62VhtnGL7*0?=3PKP^2`{SA~#D>_y-CR51rYB~1R=ltVl)*@(X6$CkPDmq|ibHKT+M9I&MQsQ1#U>b8~BIx`x!AQzf;2&M;RXtkB{nqZCG4(qs3ow+(=z1`am=U&1sawMAJC2>c=m`dz#q3EGhH6cCLvQ8LGhpP|+WnTubP^VFqofTr&$_y=aoY%`(Src4&;s~cYD;TB3!MhdT$&GI!opLFccuF0f7gn@GCs%nWrr-a9<9^0_B{6<z72mN_30VTZ+GuaAV$PwyqM4kI<;gzn|o<dVTj)VyURiPwOs@K86k-it&u=(iNMfyQ>!9w>{-mRs4T$NbV>+>>AIA}0VnY~kSRarAzb>)xmxR7;78O5AB7GtD9JU?1t_!;zW5?FANF4x!(FlMf*<M<)<q!-S@SW}lZ$;9^b_YlGgHfFFitCyM1j!^vmoQ>FtRL|%n050a9oeO0-mk$eI{`3>uA<BPhK8OEiAAk(n<z&myI*So3VPcvsai-=eTh>3g?`_>AR4^>ZHLx#Z@0RQBIiLS3gM!K0$SgZs#$&*B*`lZPdJ&xKCZE#hZI6xQZo5#=TwGJ-{Pc^(5<UMaMkjRjjm3<pMI7NlYCD_@68R1TN-;GZa!`1Q=N+Sxp1g@$-!lX}8TM{s}8Zm_vhog2<9s{@%sXyi@f87TdEx*}X~_PP6C^?e$mA4_p1xe?#K1p-o{)XeSZsVzGubObx|0JDcyfQcPxu&}X>Do-9j0zI}DrT21{Jh#@A)1fav9;m)D4vyP)BspV4~Y1v*rL{8|+;_nenieic$R*&@218ZZK2EKNiyJV3l8T|iHc>_~H3!>EqI*Eq8n%_?bzw+CNs|PcF!PA)gLii1S)``}GH@cxi$_QgLilwe(C>S5k))dr$PX+#?@k|{-Xb*ns8;m^k#ck}I0@dnNjKMpZ4tm!Rk3~FM=L)auS7j;cm>Stg_f4a;-$QhLcP?%z1LdvzlR2Rrw!X0<Az|Ygx;eW6AncQSbxnj(yvY)C9h!KN6@#&E4i=sA+K51!Dc9V_jOg*hosm)q;x;YP-o*s*&02<&jPZ}cE7}DWIj=-{$YeD;^lpkL@g)V{U2vDX>66yb<(>WEk+&qZm`k=i-R}BXh0ZR9OCEm>L98fgFev_xg!iR#%t4JtCI!eo>yH9|GPk6#eqvrmMij`VWFWOF1hUc3xO7h!BKSV~kbgtVzuI18eX;|1b#G~`XN#1sf5nR&&h>A`Qc%H(|0gl)!u6|GxU75Rmo8P%!AXEvsHIj!bV|+{zXyVnojV;hpn)?F%i^+2tRK+Bg!)o)1EejB&ApDsI_Yb1@zs;eK63~Xq|h^i8}lS;O6v1QsY&*r2BKC&pggEy3O!^IhQW1>-;B6DHSctmx)wFCp!cpO?5CR#cUgjkyVU`unO<cPy{V4K9)Zo9EsMmd+!5d2GLg_zhMSe~xlZqU_J>&vE=>X#E^~r`mr!`wJs~vrU|A-H5EP+6nh8SNLJAb`h+I+-#TpTe;oRLB8)gYELM<r`mS$oOR;O7e;9`0pi{xp_lsqXuG^;mY&AISyy)xOiFDuTMF*p&rg=6PTn9#HRLa7{zdaZ-J_k7GW-}EYl27kDRbAENk`W7@$X?Af_R*)is-O9N4#e9s%iOt^NI^j?ae?TbDr7>zdMX#U_pQY6Mc}|H;xu1zG)aL#i!Ml{=vR%HQPhLwNckAr3ab6nDO2<rSbcB<~@cqLf2a@5S2uaC>vyTetLVn<2fKIhxXOp}oG9feGuYcX`(Y<UR;b|d*M}`vRU8IfFpkZwoT)jd6#$5*vl}>?A4{1P^y`(q}J&8hm#%a@KV|0Qz{~Rt2RZ>=oxFQWmPzRf7x!l+*i<}^FRD<7;`de^`i~B0=S@=vGX{u+g?`t)Zg52e1cG#^N+UdDDS=HtV_a(<!)3jiLMj~+*w3z}Vd%GVl1dHQo@v0fZ$QCfXf*&-ISXWD4=b&Ci066sgvZ25!g1odq*mhh98kgHb@ZXx>C6`$F7aeO1G3ZpZ<x{d{=a|A$E-D{J^RBNSXi*<U9$`>8`3KQ{(Wi(zbbaAHn<!1y;^`}6r*83E`jAMBz#GL1Ei*3+$9_i~ngmtE1`<Q#9xPYLQWRH3TKZBuce1smSt%FbVgzm6imis4&<WpiyXJ=XJytPtso-q&X*eVtgzSz5?~MeF<NX7u1PyKz2X`PS_jLu;rp|VjAhMDa`qtuvWWX&-V+{)VFZw;VVtrdKlxQRonRSd6UYO_Zk*W}AbeB0H*Il6gUkpzuLYn|ub5jp;Kc_a4{QeSwEzPPo1?nvP**A3zY0cu?bc>gBW94teQWrV)FdoEv-ao}0D~gD33hHA*HVAXwH{1LtF*jXRF2a#;)TdT^PBKpy4pxnU0F)D*ypF^^08K+2HIt57n%;P?6K0g<Z>S1O3@a%Wbgr%B+aAkjuGg-$LiuBI|JxnsERY2V*dKh&Z_$OyK9W|bq_QPazJKPoA60L7-nnHJX!=O-^>F_P$Cn<NJ+=f@PCQIeKiveNtRkiQP9E$iFcE7W;n%^P*Hkfb+y1_j=q?20k(C76k`9~c$NffI&`SWce`Z0o%|S;$uV(rb9~EPrW5sm~BqgMWLP#zheY2B(!1^>R5#VWdxJ1pp{DwZ%^aGZah-0=9u@$)C=un*#F@OdYm)x=k?0+#O0w{~_L3c6GRtaegCst^lw?g!l?S2&rF%yLV<r-0e?93S05fK6Wd;x|##Wdhrbui50O5Q+KpNg=gu>VM*b)Xu#>Q{(H$>}VttcL2a?Dm#hN-2|4TVyiZ7{(Z5#Dum0x&W;JmhN1$zxCJqw8(Q_0&RS1y)-)Gl_eq`kFNDsZf0rYqeIbaI6zx2VT4dQ+5*x&Ds*bY{enD`#6}$l$A>C16gpeEpQ{rn6P3%>U22<r>k|XSmr`k^d~%$(@2Q+q=cxb>5{Hymv*SY|Ths|t?rQ7kRP>+DBi-0$xC^cs=$<q51x4yLzmGZ->m()n@waPe1M};(U--4LE0YYn0Tb!ZuU(sbEo@lqYZVq;`r?1hKmyy6*ne+Z>X%2XSF4P(pL9^Cb<||p+t|r#`cPa+>zVYgsSGM&CIc`66bkza8O*$>fIX{B`HzmacBiN$21_w0VtU`g<Z@^{r}reJE`ORb-cQXz`ES*VzZ~$hW8wA6oTeBW4Dghfyo`r-r;_VzKH74MPoo{a`HswxL?CzX1#fQkvCido86Gb!p-n(5=!36cR~sJhHuM-5b*&lEbqz&{<>Jm8+AImz^7E2NxD))NUTJ>}xqcR3e@u_t`W}0A)Vs{%#kqQMIc!gDw|zTiy=uY#*#4>}UzV4r*&qL|uGZe4&~=cDzHz-c!J~{xk`f_MkE2(6XCy$YZ@FI!m#7erdgU<#p;i1ZPC9kG=@^w+-|>4kDST&sXtkKkxo&JbIEXfqnfv{>p5WEGsl>b<1;yzdvKgm8;+~&Vxl-|$UbknAPZJQRA2swPan=g?_W0zVx)rxQGSAss8!VQ42&*DcR>}>FszQRO(Qb$8QUIzGM-gMO3y--90mCB0fCYmAsBpe}BuKCb7<5J(A)zx?N{4w7ks%9VSa_hhOqalQ1jf2ovoJ8mK>>^<Fi-(AQD8JzwHaU2YxHd{?+tUymUqXIz8!k|;Q_(G;4tywL1Meo|BuDrdsVZ(@8jwsFw^uAi;qkjEm<{zs#dJ`0l`WJ(2*6YpO_K=w9=YyOrqh|YX)l_^_IDhje6qSw?W*vYmxV;RQuLyKml_g2tYU>7?a8ebHP}O7$uq?<bVp4i__$luoVqNI7A#^1V{!5000mG0039Ii>&VnX`vpqnT|2c+5yRSD63grXB%f|FbnmYOMtHai^n9Y^*IaW5H>WXg+mmecW2C?2+d{^zJmt6hI&;nK7ELd(e03vHn-=ex)VG0m9>dhUdjqpt(k{yDS^pk;iyHyhXR2agj*5x3Y_h|xumP6%wGQD)A;`*w0FXyC7wB;^}z`O97J#j>jL>ZDyh$L;|+!i2K@0OkrNBOGsf}(&*si;|E<#Zr<lYtR3L~bCs<OUf!Cg@$UuM2Wr_QrB-m!_;%y43>1N0)0v~1wS(pC}%twh!BSe1JjBCmuTA`<5r>aXJr{=y|0$G4hAR1GenyAHfZo$=k4M(u8F+Hx*hP6jo<}L*e8tLeuDBx#31GlPm)cqzP?fB`3Scz(Yb4Z*{m7yMs``N?cc=aAB5QmK`iopl3utmJ)ND8p1p@m)h7Mf-#FrxohcsQAFH~#01KD$W7^=N2w<h0wB6QL7K2S(NID&(U>oQ-T=OT0-+AN4}8j5V?XiTK12zJK<r47M^BhEpRqAg3H05Q&eb<lW;FLb@=DDK)Sd=TiH!C9WljC$Ob0?y|v<M$?f&Rv;$l%r}cl<qG`uP8mnD;B&fE+xzyYashX%q^g48>_d-;gj~(?mg9#7H_z48#}uG#LXtG2c3;i<dHf|+NbQ)|(bK(^d7&}EKmCb<cfbim1(pCu5LO5jz{u65NQnVA4M8XczMb(J?gl^=kAhF{$$GBpC5G{3-s?_j8y^xRT+qQKbvb1o;P(^cj+}T6t7b&ZgUdjKEslNPv}CdU5<u-+v7`QBlkqmo${}D6jRCei$a#N*tu$mtpg<`w)b)vN2ybQyqW)&316><9Ov@WRfg%(PiZ0Z!Ao;4NqMh+Bptlrxzhtjlg9|!^j<cPK72tt*TJ5^gI$dF&-oj;!Vs6tLBt3tymR<~|vxFGl=T$<;-mO&1iVh>Y&`<N;2~LnXGD2oylGt;n_W;Q1OWx2qtf-klACl6-(NJ)^pv4Az)kK2is-oVQwYWk{QTH2brn{;%i&U6TrSO$uu-$_lMuU_lCj|VQd?&T<!sop%NrT}7#xBTcr>=dTIO^7mp-+wzNT^^Zg+)*rLtDoPbDuH`y=<tdo0$#y?~3H0C$s5dgD|#8+Y=NYT|J<ouc=L>JE%PfPSldp`$Nd0eP4|EfWB&(MjER#)zsxrhmEDwLRUKpFj$oLFG6RZ3wTF63MvGw3ku+jLm$caN;NQj-c&=qvowx}P3*7>8W;>Lse`dgJ3`v|&F1ERW<(=NSKvL$1-R2-hBudnVn__MHu!Z$aW=T28$r#VqMx&~zHipIP;N~-Wxdl{QuD-U(lx4KqK1z|Dhe0qmu~Z`L%|>0I*<qPw#(Hf51}^;jmL2D7pmC*3k@Bv75B#@0n#6lzjEc0#SGK|QHc$`gaRBO_h)EQpltnun_}BIb`Jx{n8b7e1xv6gwR;p<DgWNUgP2s)9aQN)JBxOYH<P5o)NueUFA)bQ2{DH4_+`VP-{hf*TJcSof)NjF_t|ti-H$qA{)~qQ8<FhMAPwUpk06yT@XX#o+$7OQLkvg&ZO4;ma_$7$Dl_KKSj@S3(a4WBEvBr>yaT<Dr5Uh)4O9cv3`B$3NOKqcu)Z>|=}R-!S70V)Z)<~818gF<_A>(un1s>eR8^{Dt)ou|^cI~)bevOm<WZi}Uh|W5r1Uc}r!28yImOJZt@AHF6l=B@Itqob$@ADqd)AL_Up^3HYpb>DFHiAG`3QQ2L?vbsj6oXlAA0jsU1#u{D4WIJtv-uv-qr9}+s1Vxhz9j>8R1IWb}LY$w?=x)Y=Qrv&=jEp!fuHFs`O;|#S!A&77NxfcEA8X)!D9MTJBG}I8hxeIcI191mh!i`OhSvPf7w8e5DZYKoZ5Avw%iBzuWwWQ?oT>Z+ibjFtO6ptu=d{IeWzXptEaBnUydxz&G#N6sYtq$Zw)<9E1}R0vLGb5XruUy{!6HP`DX=$k0`~9u|Yk2LqB$s`uF16Tk8Qtl#C>FK$<RE0WNLJKn_RLU9Piiy+U>)N~fddb@KwDOl=AtmKlK?p)gU+0=-(IwV~44{{<Hsb^7$i!Ygr6}Hi_sxdKVZI92Ny^n`k_>-r|wsklVA*>Jvckz%fH56Q6V8%ad%@Vt`Q#1N$78E_23ZaGx{0?umQpfCPv^Ei|f%gTD27&3VzrePbd~-V>V<}e}zgnhdlS#|5iye`ShwLF%KiVX>;3*4)|I#a3y=QG8MsH}>7<BSZ=&rv~0>WY_(kWat!xjNrjDYiDv%`+gS}cHCX|e=aA5a5d=r6F+%fWYGRj<!4pM?ggq!6UsDxDw;;@CxS4X8f`z%<6SRLb^&N7?&#N{;GGfn`(%Vv@nWtU!Y(fG-Xb(q3ICs|RI|iarwR(h||-rj02Kn4?k~BOj|=Ey#0RwoPP!$xdRGfA^EQik6Sfu2-0RL*H-^S6JX0<k?Uu4mMK;;?X+%YxJ#-1DLG=K$fj+Z`pdyx@=HEE$_ZZ3@S!q!srGeE;Sy;_`P{?YQp&C-9CD)tNK8Htq}S(yrSqYUJIMeRbjZ?KC{+Yp7?)fp9g4kle6T1{@&6>S_0QI!25|lXgHq>(W)FWy`Z|$l6<e*uv=J+vGCnTQy;+mw60o>42f<(<A}~hiG^_L|L{&kbF?1hXJUjVRVfXwNcQGO*{(R4tN2~nuMfI!(!u)w_--kbVh^9&Lu}ha!OHL3r^t&ZWf4oQ#&|B|x|75s2t&rPHJt;E?&~i-^qi&kUK&RnSAk^ICqC&obI^Hzf7(c3pbGesPU5zbCFmIh&`&uXevu+JtLiu3SK+T1#K;I0M2THOwznI#OZ_1DKfr3LDuX~vnlOeFh#g>*YfgVn#KEN&pSgBIPPfI_qA-dwtjq>*luS}(zp!l{nD0CxyE}}{!;D9gViYkFus(?Dpf_vN_QD~WNIKmAX2qF+4x^cnbG^fh!Kob#a%qY}TeI#)TnJi1o@y2dSzHH8QtyW#f_|Xp<)ppFhMHAiu-Or`+~;k3tq_+%;TrRyKBbk|Ob!UUX1Z*GvkqsBF?AU4*>=y$<4eb`Xwgk}G0DTM<1l}QZJh_<L_3R#7@tDGn0!@UOvP*=QbstZ6u`;padSt6Zi#zSkE7}Ree0S*IGvrOV8E;a9IC8?u$41`G4=dxFlM#+vTH3W!F<5Er(tSBjmvkZWfnZ1n+s(giwTIwi<8apyHcjQwMmbODb@ar+8BMvS>#(B0V`;<Q7^1Cl*P#OQaO4D{RlPfLq}m>fN%V>bV26*y50I-i|<uT4Dr0M9N_7)nWo6!>oQa??#b-5K*7aAJTPpIK#tlMPB03DX^p~u)C#@go18+Rsd(0?Zg&()OB|tmDQ?=Wkawx+6BxQ!oAKH59`K7TxZF)OCToXM;kkt`tPGnq@mmEEPjjfZhR&|el!^8+*0m%LMp)XwzSsn?&4FL-obg?Dea+N`x@UvMiXLuGkFR=UB7~|=8R<h8aayBs?E~~vR{?lhj-5ztSvE@DYgyYVr1X9XS_sZkRUnXiV5i3hb(`B##4FI<Du(Y^UenYMcZI#K1KG`_+}m`_2ThnQ?KgYwyQY!OwWwoy#6eh{`D<9bh#`apzbQNE_!KgGVA}pDlX?f|kN38c+Bb3bVz|+s3~bhh)^(}}nVfee*L&*A$aD$ecDiNjlAB;rB}VU3g+r;Htxzp|ViMc)&R-^{SWBO})gE%~MSHmkxJxMK2I4=`X<y;|TINXng_~<c1JTaL+N^v3^kqJ=-WYqpu|WHkLw47*=EL_ne`VmnzI?lCvYi0hFJ~EK2T1*Oh-$}?8DudvgR8hsS=MX}8(bMpq8*d2NdEHQQqRRfvr5~YuJs>{FB7|GQ4-NoheuEn{X{LAt2!RZMIe%Rcj6|IHE6xKGEH@fZ?;z~#Seuhd4x<(yaH3p_TV=k5SIo3%xrO!TO2pT#26U#a%@TmoYmSs0t$s`2w#HDqGnJtlN|KBhw-k9CoLAANs+G6y^A!_UXionFh%uTmt{P)f|x`aM0g^-$Nr|;o^A!hbiPg^T2!O&aneK+;M_q2#aHritoVpSCiQw~2(2KPe>2J0Q(eIxO4B7)e!G*=wYlSB5yh1C0ZeAc7jeiLCCQ%ipa;5hH{ET|%@Cz-qUK^rR3xiLHn42nz3vl=Md1eP<m2^-YlV!jC()E<DrKfqEQNO!mL{fUW6+znTYZp`XAsU?&D?PdGR;T%N(5^ox&42Muc+3ae3>aC6`e|v$*Zh2xLSjCZ7@)O=#p5Pl{OnLy-~HjsS+@XtXoFb3F=9z0zQrQpO=+jEK)KFgZ|QU0G%eFjd=`<vg7;eGSKn!t|KJ+Ze%}p$|n=gU*N%g+HZKDK@|N&Q~_M*f9~nfgt&`E)~!dK1aZ9<m`Ny4*+jr*LKu)sTyB;Oso>h#jSLT=YG*9{x@vx`hDv)|85Ig(q~N#(blQEl<WV#<+((;-!I-Fdna&Z={pXm+x*$^c`&Pm^S0a1vUu)?om#VZIUDL}JFSOE_nZT>?o>Gz-?ym(Q%<no?klzAJ84nO3lYT{c?5tuiRnDM}duL+e4V4iHSmG$@EU23^7^TY<WI!;pampCM!qkgK&LCT7Mwm#Vv7VK*jv~<_T+KLxZiT@-;k#662A6*M%-uXYhWIB2oHwUeuw@U4&boDuB;vmdHx6BTO<{|lVKB8&L#e0-XclmnBcpJNug3<Pi4pEzK9JaPJ^+X7sBWh+B53)yWQz&&ekWvp^7Fb}doXg}&rQ`aXIsR-y@_lUW`diX-TbQ4seSgtcA<$n6)PoJGt*>XS`$x)?Ilc1JFukOzrr%xeM`sMx2;L?#SQaCQl*r%^<~dukJ@s<+Iiog{(j)#4LkmI;n2^tOx+Da*!Mr7oyh`!Y-VVU`F@}RN=6a?8SePESe65hfIQ2SleZJFc}Z4`NJ>265roA4c7j`kwJ9_36F<oZ)hnxk?_ndh#v0%2@Qu%-ZZW@hYSl(X!Z*a$bdl0VwB2f){$23)aL*iT9nLJ<;9^wbmP*=$FoWKRf^=(kLW#o4$sXsoA=J1sE#Uu4h>XFJJu}Z`Y3)od{s6UO?s-jO;k)Q3;0ykSh+*Eu?L(v+`P5vW+>f0{1A=ReZ6s)qPze5DJgdlEk8F9A92N5Fy_7h%NQh<@F9JQ74ed0Ilh&crBmq-6;|0@pkTt79AsZr4NR61l4Kzz}X}}km)NG+Tt)jotjdJsnhGN1T1;tq*b#1UNa<FzCedNH>fr*~aE0^3{yK<#ZTV>p+!$hS~#NUMHp-TO_8kFSh;S`+-B&z&+>N?sZ;&QMoA8%NC&Kfo&i$8?DWFSCgn$2^7)s4y-ynIgx@c!oz<3q1o4*xeIZlV?$Sl_CjT8^YdLw0c`yrHaE_m^b_FRF+0ylLX?*+&<aEQArj%amEMrM)0&&lH99drKYDCnZ)3w}4NNu0sV*q2uO>O<r)0-`YT-`B6smR`ccjJHp$BK+5~vlByprv!KZ-wM^G^t(ssAg!U5E-%dM|3*rhmE8`#YG~{tL)ia+_%8FG)KkQtD?v|-DUkflhbCnPuu%9o(mN=^MWi=1S_K7+o(TozKOTHEFZ(ImqqTu(1=7>G9<DZ`+VgaB_BLjsmLaK{qv{$k(eyISkPvq|d#e6R9T6mqu;;m5C0L?Y2t`jYkM#w6S)5A$Q-+m8z6q%E5J=%DHDQfh~ng5l~fJ0)A{B>UKx&~F+9+n6XITn!|GIrdO4wTIpxvUA$uHq=ZfT)tsNgX|N(&^lg-A+PV*rdd@kMNAdV|f4a>6mMR>38&vL1@T$Y4AFwD#<{e#kFlm0i^8ucC-zsLB6ZZDZ$NJd>M<H>R`$E$}R;f1`0ZhzZi{<B)E{WXYjbUVeSLe^y#=NthDnQ3EW_7z!85*JpfQEnbIp)u=rAV5!V?5N+mjpb(t;S*XvyTY6l1mYC$mIN!=Bjr3WlKbaS(ofRMgHyl@tyXv?Z1?*_*=RS)O~uiswEl-T%TQkTPr)bw_Z{0vLoBq)c*=c5{QWLazheZ^3Tvxe0w=+hgR@CCw{Eq}9#NnV=08wHX)p-yxBmze_vz9L@a_%V+qpd~>T^r9nD%HB>j^|qEdCbkh$<!+GsZSpI>ZSNZmXNzvSGdYf-CT=LrmA5}fHNa-kzk9{aUo4*6b^8O3a@F%6=QeIJ<4C*+Jiw6kDm1j2iEPbGu(=C8^9!-1AC!){hR+JmnHEg~h;S`RR>)E&X>??39|)7EpKOpn+EF9?V^j5h$C_P0Vt#46ouF*jtgYJ5;rZWe=B(o3H*k)cnyq7{U5bkLKBP1fsviw@Y4a1UPla|JWO%$6Fu!(~1wPQ5xsuBR#C~v`nW_IYt&eumNLN~elUOt$_@=ejEUr9v0}j5+k$PKUL{@tk<?~Oz!W`tI-~t|N&RQqelT?z)TyhUZFIbaPUC5PzAAP7Ib61kstzE2AWo!iGZe(IxTe4WLhsbLsqo(x5p7&y+m4a~~U+*q8M{xF=U0c5F%TPqhMSm1Spy~XDwtGsF-tgwgHEN(tw~2Z>Pe$`;*rdCAui|6c`_VauIA>7vMx6^$NG}0Lm71kNIdLtJNnp`+gQa1OPTkH4x(%~$Otle%C$%w%P6=rJC&a5r2B12+b}n{XLNZOC`~<2V+nJpw92M!4P~`JsMbi1>Y|f@FQuc0E%fj9XPmXpLfX)HV;WR3cvys@}B=v<1VIQF?P-23Nk`l*Y_Obev7G%n-UM_HoT!rm+(<Eg8wUg&XeYl)ImB^0%Qg`JMBDcD><0?h2OteZ3$VtVH<FHmSnv6WD^YXo$)4XU)LCg%x@}%4*3(^`;Jjr(n({`H7u2fYcW(5?WxNkVPp%~ekKV-gw0#FXqx$S8llQm|{Xc%72T%ay`Ns^_}(y66Qim4?QKF^}DZ6za^6!Of9$x$;4U6d1Zsu;tCUhkcTEF%`(CDaZ5Kj0p*T-@FeUU&B%Mwu};x}@i}UQFGoX@ywtQ>s4m8a7YHsSCN1)(tGAEXSI2N?IfZ?nSm*`WG76`?Lo!X}k940&$vEm%ovI2qO#7cDVc6`vKq$nfKIs7Hg{6Xag((%<!*Xx&95R<X{;8U)UYRHcCRn2@>E{MC28ycF*^8OnByW7efkUT5NsLs-`w`41|LppS;m~a}Tmo4wIN+1e)A2`d5wF6%`$qS0JG7S(*bBsH%mYSohyk?!CE`#>&<jVlyO4GO_&M8rB)57vE+jX6#?5Os3?lQUKsTzZg`7K*!JBIene367taLNcYr9nJ}L#fRzl7V`2yTV)bATVw2XKa7aDalGd=b&4%#&P<&tkjma#ONivffIDUlLvzTXd%kw8!J6pY;AFo9YTubzpSTQM-J7eAQF$Z|S?Cl*DCGKrD?-o4qk3+@*G4-BfgGlr6qA$LGy?A<OOVPsnR~{DiIS&Lb->VZ3-bxuRjz}mi&*B76O^YgYwyRa_e`B7n;c;}I2eh!ItX*6nwYxyKsL7vNg$D}|&+^I56+8yX_v2^EGU^Q_K&57aeTr0O3FV<5)5)<nnXcbdZE_Q|yo_21gm4$oF0`ZC<j%%dT2l`5wjykhi`kqkEH~I}51g-Y=c%qRfQ}(o?#<f-7_mZ(PN3zaRH2}xg!x9!lB5wuP4|E@#rHGR6T<#BK04uqP7c7L*!st1HQo?v&S3bZHjYuBDYGS#ah{4HvP-5RpM*mkn_C6=$v=L_J}sBOfml4gbCHyfi<s9x(pZb~S{;h`zBbj_tP`;+wI_HEPoHfxnh`<^jNXx00ut)xZYa>@VEzti8F6zPOAi~5TzUXTEB1Ah#qL0zE6M3-qv-f~eM=+JsYRbYc*y%R^%q7rjtYf^Fe3tffqs1ID0sUB5mpNrcy!XZv|F1+6Qln{(Bkn|s+w~9iguXt1s&PeR+;CNT}M!xxGhYPOQ00D)KNQ;33{_!o~X&p)MmEvoqbf5YQV&ttf-QX0@je_o>y?KCSRS8Jwqh>RL3SVFv+IfU&t{OeD-ouu~NLDC!!gGlydwHmPro;eOi6=nxS}@a64<G4Gs((b;-F{ZN%1$_oQ0B;>d1mKy1G|OcYV(r@A#81^Fj(my`zK16#*tG0H2QLGv0S+{~#+eZBb!jC0FXM5yoYhiV^pnqZu{l%g?5M4-s;<Z-{JC;pj+=A*e!#K-p_k&T0RC0b~2s3`RNI)!mGkQtHo-vCllmX1RMOxWq~?s!^=HWi{K-K{*SN0hzD@M{gNCn?V%&B8gv1U1<yk8H?$GOzm%wB^*7Cp+(5cy%uQ6045Uf<Dxst|SwWzjd~T`RKjQ2(ot<%?8w{KEc#d5DDmXP07MG5XSVZb}G%4MZ%^alSP*4mNx5%FsC)AWOeBco`^M9rGn4Us8DH8ik?+!`hW}r*qpdrtmb(VRxR+E>3X1BC8t`_$j#(+hqe}{(2Fmc!387&%b;Ne051agBDt4^C>Vh*n{Ek1{=@Ive3Q<J+O9t2K#MRxl<~6i;kL%dlu|DO;~jj}p!o|&;Jx`W{g;^U^~T+B)zl37QK%qXam4%Ag;$H&*KlCU*y>Yu*3V~6J(=IC=F+tDMrv`Ye}XE?7R9(W7aZ<j2NeDU&gqnHvpqy7)6;#ov;oUg0lqpSvp%@KT4{kf0|BgB0v33Uv^IOXErSD5d`GHw*RWadCi~YmYet_5To6(|dCKqUzLXp(Ggv&U+sG+hv7m~u`;5r~i)|)bX_vV!R=f~Y3kcX(*F`0YP$AF|Wi#BMHQ5p<^+>!itEs~yU4=q}Vi4<6<FqdtZVj$neOuA&Y~>tC9=Awn-1k?UA$iT1Fy~S&&pYKJAh##j(|sQ>Ko{ebvS-UEu9aw~WSo*GzFy%DNC|-1IpWmRVNMyFBhiVt)`|^4<cujZ5E(e7U`ydhlPzG>2ufLFrQY-EW}nJ)s`M+6rp3Svq4D*HkYf~-zLe6~CN9Rc4hSzu=u8G-*14u!ze&<nZYi+IEAqXXb6Y2BSx8=hAj^*bz@PYk4xS;Ue&?pWC*$C0o7F11OX?8{!!>JZ2q2u9C3VB?*z#G1`o5*FgJ21C-OPXkX4Q7#j=WK;?@@Fb5{cjQ7C|>BZUc14F&)beaik6fc)K=xJ0oLAAZS@`SMFV!h8R63st2<!zv)B?b`EzaUi*CR$<TpGgpdcPrC3=tygV!I3q%PGGaNlU52DR{HXdM)trIAe4BZ%tC}p3ihXpPQo0csbP;iUF04GT7`M)Je`7~85`k7{5Lc!+#7$-TaytWZ_`XDH*`axGMU{4%bxuYV`R?hF9%p$Dml9oIygsp=s@EcUaZ(bnUMf~!9v`Ygos&aRfDBr)3@kb*1<h`#zM87<)xHM`wE)a|oVi2{B_-AS{%Ss3w0?adBVgV@BUzcP=_&+r?$fd$Gz)v;38Kxc&_-qVO<%H-bIk&cVY@zROy|dg^FW%s_l<H>>&F}lbH1xb^-m!C|Sxy7Ysfoic0juGB4@9=9R!xoDyahB)-OaZU^fyi(x8AjSSa|bY?BVaAoq$2{h8mxoYI{UK*u2!Q-=LaSm^FmeUO0RXu&*JZPS1G!-!x-ar0*k9e34Eb3oTRk{o)6WcZL{FFTMyn{IuqcnEj&uocKL?6^9YZ^Vq|dQtB3jISbzkMu<Ooq?XhIVSVk`9B8~C!%)v{XqWqI$TWXQs_q|^Od>bQsuWZ9Qy`UX>5(-)sIi%QmPQvMND|muw=uT2u#PVLc{Kv?s{&TSC?5fVika!_f?duLKtf?|B<NbB&cCm-mAYa35<i{si3bnP=N!_A)wl@8r4gJhWNzb<%WO>H)l0=?AdP<22HN%*BNo+Mq_o#+<a=KNUr4~@O|8V<rG4zIR?kK06dF5_N`X$bnwaD{VJeXIJ4zwVxKP69V9Sn6klFyW7XTT??)K-5R)%#29~in=j~{`RMTn|w>jx6qQg9uMp3^Sl9Rib+R0!_vqTcl60EA#JN4mBynmh82SYk^M1Kv6$k;o$1<<f|ZTtGR(F<QH~O&XIe2=}tD6Ua5p1n;4vs0wxwEF{iPCxR3tYGy_}>$LTam^3p7ph7-^Za|1R4%=b>r{LJ1rfR<?##v3-uzm;A-o#ka7F7ExRk)(rIg*f6y4IKUjxmimD%-EVJXo?rEZ1+OSv_e55+Fr-fJ@=?Cz8yjqqvO1>&1wBTKI|?#fjSVFPSzwKzAB?$P+Cm^z;leTj&;Tx8{{1wFX%Fy|6XxFgXbc1tQ!jkd7e;RqQ1CT%S&-++JnPKX6|6efCe)oH-s!c~&)&_y3c9!uxk9H#Ik33q2B`c499tb2s;LAws`)b-luwU&?ksLNKhu*_a6$B{8DaaPba*N<4ba>I3w7K8^0$JidxYprp93ry04fRs0w|;#9FMJLw|c{ihkgEiD$X0x5=A5XNh8DFGc$^%4az%>1kDl7^4+!NYJG7&m@RVxY3@a2#9oH`PZ}LXVH#+IDA^NZHd4!j~@~SMcgv56M3UY$SvcJZk~Y4}r0xEZ)<nsubQ6*lc=TKDnbJ32GK`;0O`?*yeTG)O1gKs1!Tu0TX7Z=Ii~A%k5dQ;|p;D@SfxYJ4bOPWN@g2Fr00%RmDKVrUE!W4oh>h&XfULhV(stXR{$Y0*<tsR#R1)_qZyq&2wDkgxJ>;cl@#=Y3W?9@@ssr=Mcb(TheRhYMs4nZ>I{?mb+hkG1w&6CqhB274!N+@Aa<aDI+zbtpScfQj7+lB#W?W@)CewH)F};VfvlrAhMwog4}$|*Xk~}1=mL@<!v*%<iS=+8CmzIdBdDY!$EG2U&n&s#%<Lv7q;r9((HSm$qlZ52>qr5!4>}7A%`IO`IfZOj@*hBa#<5li;Q%uBKl8C3fR|C8cHw-SUHw=)DY<8skemn1g5~M8;S{>=qbr$*tP#hQbO?osp7~^RWPz!kobodz^PH}(dJk?R?p6JWFo(g?u~;`$gI9EuRy9zTpVsFJXX#;lM-n0&r5%CqRO-@Yv3+l@LXnacVrMFJ#Zn@a2G{<=z5f7E{v~zmGYE&A4kPEda<CG@Jb!0!3OCHj|Yr!a2-m32d*bUg2oQy>Tg{jQX2Le{w0yat|va9P8OSyj25A3ny)M~BXp^!SY3?R^!SL&a5LCsW1PG?V&8?Mp&79(H2P*ZRit@xN~Xk^#>!6?U)c0Vb%|H(EZ1k)0UupfISv%<aK%A^!m>Z;lp1mxB1qbY#wU2^9wB_S(fGSs<CvC_odG-e#Hv+fOvG=S^ELkbJsrt~h4Lxdg{ku7FCC_I<oS`B%wf?Q=Aev(^`l9?j^3&$snOV^UafGrF(e71J!9Z~SZzN9B}|gHEdK7AR_7nePv9UST37j)&jK_$F})+bgWIl-a%eWn8i7^R)9u|5Gu}#lCBy-3rLe*|fn3kKjzCgO5dD4Bit-zbDPwx3hz*{rY!<;2L`_yHq0x&tGN#JJ6}ZKdvR&vjh$D6`muC5DHq?EK>cvfqmokG`{9$9p>VVXS?pLgwuHkedwRP_?M=hOd4%E3a45XlPuGv`ofXJdAHQfln=tz7rh2Wac=qkp=lEraK$DpMBW~TCASD&F>1w&ROi4d+VU=WqEQ#pa)Je!6Nu5ew&THi%24wE}Yr=CRAHYhy_;gx>D^BqWu8mmP6w2+Td>8;+9&8^EW7#8S?2St;<9HPDm2IC#oB*k|Jtt??6`<zi$XxEDcuL0{$QOhixai(n!^o>K%7WY|Ao8+}mJPXGVBzv}?&J3_Jk^x5VT*?g)!q^g?!~=je_KRQ!8343u3*POLh-hho@Z;vBzWUC6;<yyYXu(rpt!bctCHS9GR85t@sXDlMV*tU!7$OuTfZiFS65B#hI(>FzJl`jn8b(51msQdZRq;+Cy6qKdMUg)cDk!LUO$MGH<2@2$N36vQP-cd$jBMhB2;QZt^6oN=NPk=z5<U3@`HH$@s6;g`;N6$pTapxkix80ZgF!{QuU087{M&rDkuxSw?H^6aM>tjhU{DG4iPqj1JP_rq<Ss#V)X0cu)A3)5IfjhMLRlT>?JvzwMpSGVKl(g-TLNgG|Jp{w|J+U&$o590TnJLx>Lj<|*<v>cJ780aK$@<~*nM?z-3(+)^IOG$yiw``Z>mBNyt5I8rq85=9C6-Xw<$IJ2z16ePWf|d6&=Wbm0RG;>v{WE2Ej7ta@zbOTL;0g)3Xb9;!+vYwC7v!dE{g0-l<^=r^MxC6}wDUgqV+&L};g!P_K8yM_?n5!(Vq2C(x2&P=D%=5Gpo*N}v88-OzUUyui|tr4(tE$MRb^xoJvuJo(8I8w!!(biR}mwL6a?7fueXDKZi-b|f{msgt4>baPELI<-#&Q=lX**Xz`SIdUIzv(i|Z^UT^?HspWyN+c|_2W(6{@r_Egw{065257lJ)wcCvwgLpL>p#q_yOJ!7bV}@uPG;tZvP@){1c0+-hQK@QWGm^fm3+8#c%Hamd29F-RGRERv<vg`a0t!MlI9+C3KNf=fV|UqXqiotOy_xv08w9RM&O~fsyD9sqOPNWJTfDxc8bVOP=kFHg%b2_oyV6l>+hML(kmci%9H&IKusuug9-8`Hpql&WXIW4_cbMnwyA<oXRe&`7&^C3Mh%diDSWF6dUJbzoSLhIhd-BNBIRbT4#=XSN@U|Pn#3=qQ1S{w!OGr4O3oU>qUjddY>p{VR2E<tfqmXhziMY*rR_6MQt}jx6EtD67N?lRYVIUCVm!3?vI6<7E!%UT`EPWO0i?5X;Eq5+)o4ei7V4kpI6O7^G}czUs=U%zdksgTSz{rld;OxHH2^pTcwJ4sR9!Q?K53iW%XnQ4n07LA*6n)QTGn731j*FDBT^Fnlw(0dayPv@#{kC!3Zr?pw<=M&jE#6rDCx^qPiiXT)ZmNcd550HR#05}iL|@`A~i+}Hc}yu#pUKP7SOQ0@l@jkKWar6c~5%#lwxBSN`%)i64O0zj%A%~?}sAlEp?U<U6*R&YD9l>LizQ21a^%?g{94M0|eA~@xL5MJ4>39p;|3jx^JxPEypQtoi=({XPKK`;2xQw-`7Ph_eD=BR@3rvjL1jg53L3=`U5<wS@Gc(ZpWu>cvH;zcv&>jG=DeeXfjV7j>2#hf9mKXCyp<K1a%_j7m4FD?-~5fr1gu7H;r_b6}S*_S4CoL2tmiLx``B-)$H!hvc&ciStZvp1hFi#I<_TDtsrc@A>cFY!*_$`Z`o73jd3hh{aJq@LR>LjsAnPvNQX{Kp&_*tue`it;ECW^Cc*=nf}N(FHJ7Y*hCu+8Mcr4y%o0;t9NQ!q5_Kc%x%Pg9NfA2^S+m72Q~g$^kflOfpb{%oCHco9yEk}?I_XuKVaPLPCjg>^#~?TPQTGEV|NXlH|F5g%@sFKnS{;QZ$zj;@fayI87>1Clz_yy@m({jOsE?R+KA&>QDio3yZA^3(J1j32wOf8WB>p8JzmnLr%Celto)e?HJ>K$C53Xw^saAm1;i$RV+4qwx<J%I9Dn<Fq^><dXR79)`3#8UER#5?sKc?S*Uvaak(L`1?;Qju8`^yKJb#UOs=-SoFwyO{q9nx~%jpZ;rdA$fGvOIu23f>B}N@TKNzJ+1_t$n9Q|3iz|(5|%4ERcAorR$0cEK`^H8pzG?6HQqs?gfms*;bEAdvER2idu48Gv_=EOmCjuf-F;?FD0D?r5;zAXX}5mk!RnkY(GVw4AdC<N%;#Uwd!71)dAMc0v|lSq1Y^L`a}-skSH$#I^1CY6wQWGC$%Y*-z_i=r|Lq2p;y%~CP9CwijVaQf$Dx8wPk{)tL{VBlYPegxe}diMaslEQsEp)Sq5dfc<d0kp!<96P?zzBMFzqp(c!sRCHJE=#J5383Iactoxy2LC1VM`<>qqJiwSqgzu#B|Ldu$<z#pcAhC)EsIFUZ>CquH|*$QH(G1g96gTOx_a~7G(m#TEZoQ`;QpovrqMi8xcl`%=LkrD;+Dd}iq5<usa;XI}&|CwV%cFAJ?u0M&t%?kgr&ws?M*L--BI0TVO_&An0lB_6uqq=r7BC@f^6zl57q|{3_g~lU1=BSZU(Ogw}Bp}ghh@pyq3xl7#+60^rOY;?m=5?;hX<x*|!lX~<GAU^X>Ov3;v`F*~9)TM?$0{@)L3bt6tCu-ZG@MalDm#*O@qZc<?tDj;5k#EJ#V>S$rDLUPhSgHWnrEOCG(u{+8SIRJRc;`Qm$CJPanwCRXU4+Fk?lWV6Ix-+8tLBQ>%fdDIM&LCkX;2V2){E&B3>)j%awuNPV659F_D^(da{Bk9qSm}DW)|gMTlKy$wfoO!v5#HCv7YzTO45+8+Rfkyr2qP<ngt9RwIDptj}&8P8U+&?K|<!RE{m}eV{G@Ib+G)PbK0|84x<iDm1+x4vIZqHa89wYPly|+mnDZ@)YMnEK*bTuMWXvVo(||eVI)t+FAd8272>4VQi-Ooq+CYv}o2lVAPB)+%$Wmr##p6^wBb%0EYq6$Q&l;$e$Y=v1AD|6DPh)uLw*s1L`ah4Stjvryf4KPBvmyZMzY8&;U<Rt`zD;x*URl@?iEWEv-u>I!a6LaG$M=Lg`Xz0zrDsha8guYEaw`I3RDF13(&}Fz(dwKtfiSFREXIYwf>(cY=BRG3N0RpN1rcPlm1D<d!nY6#2c`e>+Q60;IYz0pbAP0Nwzc$Kgn3^8P5>=`+k*`G1|F?_v<e+@_MmJ~nN%6gY6#Q&yT325bt0H_g_$<)={5CS^oQc@)gjLO-Ds3s*AfC%dv=|D$8+3Bz(4?qVel=cD@Z`B0`Vzn{yxr!=*!48!@$YLfK(6AVo;tU}Qk!SwPQE7)Son-4}+HlNK$K*#Yr4h<tYw;GLRvo=_p%uAO`*74b^PE%(0zoQei5bTv6oz3%oD=Ay6SVcqQOM6Yb(4^368x!yIv3xfE9`|o-1rB~j+5KMJ=lo=B2mF;ZY3z*N151iMZ7=a_0?~cFYMyc9CP_>OHlecD<~?8LuVqg;)%miWYkIdv&BTceVbu5_dtABsnj&~MBofWKP|s>dV^8F@<cT0paEyXQro5dd3}&yF$*4wEqaK<H^~WFSO3=G{Qk0+6w8d!jKV@&pCX&0&hf?k1Npwqsx46~+k%1v$W5ZfY_8t>e$5UFLefE;HB(%&VqwjHK$qp=r{q!F#hr#xrk7}HyaI2wJ(eLgqsDxfcVqdGe7&DiPgo2a{ay7s1b^)N#xb<A@>OQXCd(&esPiZU~=wB&6W#T*;MJ#Ux(EG*8MCFkJSy&MxMp&;g<szPLsv#6;bza*nff35tm1LbjXLd3&pR(N@a$}Gl+&mcN!7>q*G{akZXLzQJ!WFPQR;g&9VWcUf{W|yVJr?WOEx;hkN!uz)(O{*DG`;FYcR!o7+qNONZEwrle<n)^y|<raD6umSx?FwS*PD}ql&nHHX^?lp_J~sO1tsJwp`>(EQh6*O@{;}8q}H@~ZfsPO>Ijs2I-~XVL`@hi%Ho|NcYLaynsfq5<|!i(l@rDXSwLRYAb|Up!FqFFQO@NUEAF^#Ap;VGjD|Bg>YR&ptI;JEMEKP%AtO-JPIvDJSz->oso9j~fgb(VQp2?u+<PA9_A%hS`FzfZgJf0C4-Thp(w1Feo_b1*=a+N<8rGXP`o-QIb+Yu`UQXOzts~^QwwTbey7#J6Wl^Y8EF%FVjObjZB*~h#s|O|Q0M%2>+mVfvx2KSIzV=Yux;6_MU`em6Kp@sg*V9sR6%+dYf>nDb0%?RogjfiO4$gvnsIVY8I|n{0+&2$>xeSsSy2lsYCy}l@VPBSGU&L)X7JN&N*~%|Q=E@n7_o(!_n{PG%b3gzvG)N+l2gCu1I1GX$Q~e|%NRrA=M2n(!cu<JRFqpxNVa5;!Ktu)vgG~rgs6~v2D{2|_5e)FE#<yfzxauas>lyP10fQt_?YyCPcg|doL=z*ZtH+IoZI)XsdZ<gphCyXXI`E3h7k@l0%@ukgtyvE20^vU!t99SZRn2=iS5e*4S$6Pux8~-f9OnfJBf>$4B(Lrvn-X>)!Na1O<{r0CqvJo8S(zH!sTh=xnCU8Db7V<4wL;UBmRZZA_q5b7Zx7ceE&=>s4{hEyZz7}|;E;SaSJAMG@=zLcud~XT;c3#lgfEvZGusWsEQeH821x(;K(Qa6ne-1Q2F^Z!L7Du`l}x$5co{j>MHr%X^(^QOA-|=XEXOOI5POI**i1*no8^kILd@R@GAi(*IxNtk$jJQhRB}x^h#UdKQI-XV1PM5h)fsPCN-3o0j?G#Qn(eeCFegqTtMyT|ZYZM!%msumyCa7`8cLZp53@%2LSBi|Rxp%Po2^K;22b-OtXl(NZ)nUifh=8${}K+3xm{{Jd9y8=1*JK3enBjiZ1FZDyQSkIF!`5!rzAaK!uKAdbvwT#t+Ig;aT{IeH^OR$q?L0nN$k4Q&OcZev?T>9dh!XzBVE6au9EwrOP<HE$vSl#=`1swS0YRnV!td--cJ{uCy{47;ONmrIYzA4k<W8tQ~Y;Baf7nXUnSzprt^O4A@z3-+el)wJl_YQG5cNJj5qt(F?3lH;$g4}USb1tTvrlP%<g)H;;b6{5%#u)av36%f$83BP-y(JtWpgeuk92L^fTBq16IYZn(4y8n-wup)y~<8sV1Z4z6J~ggXI>HgNqp`X4C2Q)Lk!nJfndI>5=5(=htED5Y?1T-`)q^n(nV%JVr=iF}RU_K%g%&8q6)P93sY(pDJ+JAK6~SZ~KP}WOBs@Go~mwS@BW1OEBcVj$}jtnJb%XFGN7xfJJSTV89#G^v9shr-u>}3axAD6~DMegY@0&AJkzxiRB);BiHZYHaT(!kl-`mfD!xu`-qb~S_gp*NJ%yE&gX)O=eD&Wc(_=R7KBgfTJj(PMk<wN+!itGx!D9?3rTHz#DegkgY#sdBio>&K!~{$F39Z8K#0c(n2yA`GPS`!;u-c3{#l7~S@;G_JaTXpQEXJn8(F~mUKn}88i%y5DJ}>}ttIo;$icDdE9nxIe_}aseES|gB;QHEfT0_9b60NWj|l}l!Fq^{)nh`#!OS%Ui|(DgObPSh+Gu<TuICrWq0M{vIWu=^L`z+Bz(1U_?lmohw6RA|Z4Ylw_M>5k*Fdbnc>AdeNXXfJF!#MX5wG_xfug~qCmX+a;^2@MqW(Zk`B9a-oqJG6y2h+{tU*esL0^+-`@Ankx?1HzTgTGr8+etlV_FUtt(d%xED*}PXrOe;pl@H@J(?|f3(`QduMF*luR5y7R;#99(>HBjpRcS7EOmq3okspM`)00rX-ZQ<I6jKdqEN}GYGvQ<+C#P6vTLZF_`|bxs{LUx$iYuvt*K?LR3aQ#vmBL3g2$h)fwSh1tWA=N?2I@K{U*HLP)P4xx~wP3v-CDP3$$qI6IK-4ASs_-^HEs9D}HRo-I4<=O3-6iy^Wc}c2r*7x9xG%Z0qu3`y`emDw)f#aIa#hz`bL|g_x_PV)Vq9rB)0<0@W0QPf#*8;dQs)D45Mh|NOP-HEL!EdOpUhmdK|Te+ZK|?|nan9wFb79E4FBQY8seM0AVNA45f9v=W?lK4}7L<~oo{ua1?o-t9z^xHtLK$2LC?(}xaCKpUiO;*Jc&LvXZX(XfpYDB`@)@4IBjLxO;KEtaR-C&I;J8A-><xKR&jz@EkT4Uy?&yT};q)*5HIwwRurSD56Fx;{HgEP%4XPjz@NJm<X==wW%W=@krK+Zt>6aoTxGZHOKs=25n-W(?xEnzy}Rp8Un<2QZib!sT6a0Hgs>dJD{v<J0B-rGXL;>d%9ATarbnxQ9)m9u-W85K6K8D=NnyD7lA6oFO@FH5lbN+oSnBT@PpB7eu$j=ZQKDNd=6(kFOUPYmxP8s;*)HObCsJVWkPK!#dq0wTo?@r9#TGihxy#Qz6OK^#p!ZtSa*Y`J8TZL1e>D*N=KZ;2PBe$*Tqd8iDp8FC*Jo7bne(@LhJKm0V5FcssCO0)z$p2Ma-(p>PQfPI*|3+3*Sf8cn!Lmx~h#;+ozCqOChCD$BE^N<D#~un;4-WT0$Z13$EPIgg;onzTNYXARJ<rzkOBN-r7k8#F|v&af3UDbxzv=F5K8bAvTV%H>Cz#x_1E2n51DjZ#M`kkO?nlH?$C9B?_Z?X}eO)2a$RBLZB6mcsZY8CFRYoVkEUx*BI{A7Me7S@m+J5FeN!`_2U8_?ouOQu<{;I+gYqW9$dYiIFb1I9s(>(!AGd8ef9HkcY7~%VXuprHOsVaejr@5cJ+F)IfW$T6c`oY^Iv2#~8z2&I1;8s)4f{qZ-0@*0*p0l%yqnx{4(glUi-^lWvn-XRCC!Ngh&UsaE$Wg&8suMA3LjNt^E2?tZ@qJ4fXdzHZL)o2bXiR00*)+Zg`<1!|oZ442dJ1n45+d1=z(XgY_0Vo@u0<E3s18D!AC3zq)3u~=fE!vxdA2!eSm7SZaLBC$wO3xRsQKxZ`puD4bp0M)5eShp6ki&kzF0=tP|li%!KpQ0H)K)pZ}cmIRP$T7m*ksfmzlI!pwqTf~Tb3U~Yuv81EBrEv;`XIt$q#N8-#;?Olyds(oL_J3EF`#+7HI5e5x_>UQ%t(gjm3KfIo?$rrIS6)E3?JMBr<qDMnim2;aDf*Zb8V~nLn1}FGz@zkyqFjlm<nS{`e6qe_nHp@AoWC!U810TwQ)ix8V&_B&+x@F_@!i~TQ+AUY26MuZCx6rIcGK7Eh%1BCS32u4Vq%3GQSOH7ib$ihq9d3im&~46b=t+!yRwq03L?@8;Q1p$HvIo6Ly`XNL;=pq29nFiRoaw@8T}_B!h<(o_C6T{x^V-Rv7U!nyC@IFtE^!mLGNbp4V4G8GF`F{Ec|*xc(LJxh$O$<e~fc@wu45{&v6|&T(Dy(#73SdC-^xvm?Po{!EGHpL(#8=lrbg$g%#Bpz14ED4HL$Gk1k+GZHm;5OjOYNHO$r&ma{IBySV9ey<IQ1HT|FD&a7tC#ZlvQR7l@DlN1K2YeiT0Z|t)1FDwi;4JcRb2XeCph|!3B7VoSScC$T<>g?+Fr05}@;9#r-Rms4V<vCZ?MVg+a>Xch`XGka^m16b<f|5qh?f8PFehkXJGp23$kt*NX8+-G=^KlG+Mvx!T7X(`M4ovlke=b~gKDsjfaVV(E_e+O4ELDgLJ}@mQIdU~t*p}F*w$?lc@cFV&gPIM%IsT2jCtB}_5nZ+6!Y}LOqX?679k>=9#0Nk_14X0P?AcZKB2Az){dZ>yS@a5%<%W#0~FzizHk|Wm#2qr{-AJ}8!`~!#G5L`lpS7YZw#L3efe~N5x9JVLw-^lHW{j54bjPQll|EF<|(Mc{9)Kz2wqRcOOYg3www;{?5+;I{N(YQ?ri5>doobqnM9+6=msi<<Mf0&!gQ!2VYJO#8~F(UWtsz*WF$VOLl*g+J)GoN3JABMKzpa?hHD2p(&9}LG+guz4<Q06y$W*ubKS2DV`L#~*Xz}uG02H^DaZOdTm4G9?Ga{uW%+z8q%Jj~Xed{+5q@8|%qN-N(~q#vn4@w(v=~Luj5B}332e!oPzGHMys6oZs0%OEx_Ebfh#HP6h0-|(>MeV1dLVG}mg};g94>%N#!dLh8>Gjy3z16mY7;^WnY;+wvOiZc3|m=0VyXi1zD-z@C{XzFk1F`BF=%IN50is^KR>=#Wh?v2!nx-3@VMv=>Ih}_o(T*@O3z4v!K0H0!6VO}QEYdC@ir1b!l(^opeBOF944)|AI)DP;2(2}j88rSK7j_Au;V-6r9wUe6gV>wn&HEQTvwl^vs>?Y{U?RQSns^7!;>Ecj4H=i+BbTZ=knTwP;3N+c&%FKR{FjR#2~$`-WrtDD|4<Ws8<r+^ZH<X0$v)3X=G$}5;`kE4~;vmKn&tMpWr(_FZ2hL>E1`Uxm6u`={(hg<d-9x0fySa9|_ad@i{y?D9)<oxYgx%=Q?lFDCwr9`%|~LdXDJUS9Y&lDCAw#sVuH|Sj2Nl>wt<kK&-`U0t<oRi~p2jqEmV9Z*`m+ITEbM<Y~aOII{2^)HI$%aKS<zym=yEvg-&pKIgaJ5wuP&W#XEmou;$S1_teio?A8h>4S`oC}=K{z`&^K)ni-(KP0qGE-O5;!y0w*qB3>xQ|1;S9d@)f85c@&c+v;IPM_;T3)iw>)nT=gAu+&U)3tL6e`fR%@l8U$Kl1s>R%ztg{vvIc6@e4Q4&%UPzPtQoH#l^0tSf-eA>vC1IlF9ZbKfqaMjrcG7VYsUF=fCPEqyrzIgwJ3FVZbPSOkTMiqxYf&1nlt0oM#-0K25%XQE%w3vR-8E`mvqBPn#-lDL4|MV+7#+Hq@o{*lXdyl36;h_wee1U*xBE5ZyYQegzRZgx#ephL-ND@>6!)(ZZz)Q-?ZR$BpwA!S>^WADMpux}*}M9$d?(+=~H=@+scx)9c-7vsSNxs0s4s2IS|x8cODgL@3Fn890vizX%J%Hd)yU5+f0+$O;}UF}Ym?9GV%bFD5=gP@)A<AlS}Mn(o}py&2p4Er}hzsqkWBLybtbV;R*&0H@XdAj2$it_kb+30aiKgAi;O5KfV1py;G&V9hm55^XvMJ9A)?9s8zW9IIHg+++eCDQ+RwdsqJynr)eMpJD(D%swq|MyFQu3%_xDxAM|TQ3DsRx9q7HZ@+ahPxB#6c|_jazbX+4U%Jd>O=GTJ9T_6f~3P@MA?J_riy(`{Ea7*)fnUxwA$J*<&an27P>&KgYg)nU2<sKr}t-1qC5!GmXl?PZcKG7JOgA|Hy_8}Q<<<Zt%@Qn9L#g?S`%OULeU8N0CJUf_0Y_PO;f@XNo*7vG%#K68Zh?U$kKZ^Z>RAlUCn~7RI3aSMYq7j{~U&4bkM!-VZ%(RH#BjGra`Ie4X-SQHOYi@$Krii-vB|z4KH<B-Y|YcA(~<YD)?%o=8tZE6VjzlAW>sqvjbpTV3S=P1Kd-nSZVSlu0o6<PcNU*Y==`hD=j684{9Xd*pS)l8d5Z22C`hAiq^=zB;5Qgj83G86NSI+t}xm;L2|d1E2}EAORhC5TA)|<b%ad8Acs};|NYQ6Ec8-<T-njHR4Eu$JF-&{2Imwu%<;y-H1YWPi2W_{p#m<(S>J*cnlhJ{(L&8UMbp!bq5eV5FBiNf4J%|b0#vkgy!D(!6dQScH9I-i3CR`qj8w%L?BuP3Iq|9~b7e?CTGT+{?|YGYe%&ha90V#+aQVR7#;_RIyA)@0I#@39D2~F|QxO$OF)w^|arHVg>GxR+6fF$mI$#K^;95IyMI3Yz;93?D#DQfoa)bPosD7o;q@Dsf6iqSvD!5vgJb|)U0PU&oGq}tIsMyN{wQJBm%`4+qa$bUy99W;z+L^lzP8K0W=atrZO+`c9Rokxwo$S{fu9^N~AGbv-YHb*jl-7Y6u?x{j(BRL2y?YSoBQwg=iR-VgOB+b<?!=hkO^2SumzuDJ8+f3)T}0rxD^49$!-3kRtQb7uYe9jhz?D{j?EOl;jAxTcE${WixyS8(;ey+x16-+0n0jG02%`T(sGfdy@P$}ZM2*3Wt$Aaa<Q)uvJfDxegJlQPBe^r6Ba<eaC|mOMM*2A$1|V2{WkuW?{{d(k80+y*4)eXhY~8P>8EpT7JD;zSuw%mpH;ci$1_EbCkaq&K{a>+Oi=(YRhE4fzc_Y|~UwhhR<fw^!D_VR5JH_6R3GzaCPn-pypd)qxyt{Yu0?fHQrQ6;JNu`!Yw2XXILr}}iHe^@cS!OzxXCc9Bif>bgX5#0K=+~rfWmf!*h9_8H+QAkSANC4F!5@`((M${4v{dCxr}H$8hHNkF;ppkVDyo*?!%1uU4=>_IYy~}o0UO;je#8wDT$A1A0{zM_h1Pb``bL>Z9H{a%n>A5MCIwCGY$QfpnyS@&60|R~EXAO~{S;WP=lC}Xq8tW&GAM_Gf=wJ2K7<39y;85TDxBnaL<XTvH4Il0cmsJ(j7|@wWZ%G_7#}{si4eRQ8Hz}za|mIV=RX1PJYE8sd*n!_jCDc5m4+7L=s{#7e(_p-HYmD`D0+sr1t_m>-C*WdU<_(WTm4)`)3JvjLKMP*ho-SBAz`D1d_E${n;$=G?E0T^-Yn@z#JMrNV!xxS`ZXXp@yAqs6F@r3vXO=?Xgm+kg1kod6=c9r+Db}QcSQXqao<O{O)Ar_TF_~$^cEgG-R0NGh733RCu^-7d6gV-Nn;)zXdXbfem50N+Um-%d=n3R^qBU5Hh)1OP>ewpae+ddK6J!yC5Pf&;~Kf)eV@Pc`!*tM0rG4)wL^KoRM0Ee6;2h7kvK7j>#KoXS70Ne^V>v=#A{v6Lkux))MhCBYPR-{*Y_LL_~=qNwawOS-y7_%=}Zt4>@k@e+2sxHg&DSG%W#?{D!gr2s4Yn|H77QkUSTI&@A2yPWpbr~a@zRBnJ%RZ;UYdFbXUi(HrK-eMe8b(m!or7i&YDYPA+{>gKhPCP;$wR9EN_;(yjzV&Au^$I<IB&^{gb$NgK>+Ln2y!j%gDzRUECfUf#*Ufbqa=J#12)h3Dc=Yt7^1w_i+NfR|huLB&5YsaXL;FYGL?vLm6jW4<<An?Xv^q!psObNmyn5)4sAy>~6dCM?T!{YFBamkV@T30yKuLG=q8BjCq!sHzvdfpp{_yYdebnEW;~_^w*K8jP4#xK_()dyOrF93wU;fa`lcQULm@g)4jYwQ}s-zA=RO#`>|;Y+Usn|B_mtO}@&d7ewKP(qOseyq`0$Qc5bFKG?TH>}t^Yt)~ynKn=PA{(wI0gh;fJ@t+2H9NTc>t}aGvc;FAE<L%%YQGmF#cRG_Mm+58UGo_hQGvU`|WRqC9pxesSscb%TB+s}xb*4NB`<OqtXto%n<W)ND1uc{Ka&97QYc%G6<a})*95^8h4dtG!h05l~SQ~9*)k2lRA-1c$SQ5V(^KRJ1Dt>zbDv>*%1UuC2-D|w(mP(}fxvs&F(6DeAI_}jV^a}X5HTiZgE$A>cb~S|(us1;0|HSkW!MCG5P-9yVh-hpt?SalQC6c6Z49GQC%D8Kc`P8L5x?-;xC<&x6hb9!II5><jkSum$FG{cDMDf+=SZflvIJzaW*bvL{q?Z`<U*WNUfl;MpcOxP6f?_k1)AB7{U|w))>)|Z%%T6UWc=9}hLv-as;i-KqU>lV$)B<}p$fv>D-yMA~1-ST4wNmN`atDx|{f^{TWB@oBGblkttM^4d$4{#HJxV4*TYJuZwKGAxS3K1od~fPbC!?nl_gTmIJ=w`}wQ@!mJO~>9L-3u*@r^mQRt4OlS;oWlqISg6j0{khl+6-R6b6W=RlAJ>gZ}t1Yz14-Md>JF54OToq@30_o#Aye-4N5E-#&tOS|3s%PyZn_WlrnDf44UTyW7Oz7KAzvp2m|5&SeMk6lwp)!}1JrWEyFWt5^{{VhHh&1?5-4<Y{qR;<Ey6@*2d>S0aIAaZ?v{k?55pz<eIweo!#ii*5$m;()+M%q=zVYHm49Jh!gb+!B}IJ`$v>cMHFQB#@giqP9{S>j3L9%LN2xieXIc?R-s6IJ@fu<mf`a-S~Rrz%sXTxSRUxaW~N;casCjKmzGHK3o6T9d2y0JKfM|+->+NeFR&W;ya$2*#j|etT{k=CMQIkw%#!b0Ghp$+6jEvuq}mFJJD9-W78>;6TcsAQdb~7q_@QoYE)sJ(dVO5gtzwuZUMGK{TT9Q{2!A$)9fkcfK@^0((t~P!CJ@<hu3A3Kf~JcJ$W}U%2#~HJBD8u)~0z)sXn5n;pPFR3a)B*)O2f%^mz7KLXo-Kzf8xq&3g0di`Re{wISTC#}Uh1?gT!Vea=0)vV#OZ(}DaxHe1L|=wid!onkAcZOzS5nMr~`HxEHqY2IU9cR~#W^uk%$mWu)EHWbKPWjEHb2pCvm?)Sy4bfQRe_oMSGu~x&muDCk?JP|I-Oz`Pr&fw4FLynq)QE>->@8KK)bb}=!eJGI~LLMBYX@bJtG)9-acw_GEfCEKGbLY7UU!>18)!ITIx;A7)3f+SC<f8#_B-5NaI-C($IRtuuPHF+&Mfp-86#mm9{kHol++L90RA%T1#!F|Chm4$Ebc4H137q*hr{jZ!k#S4bhJTh`*S743YC(Ec+Np0yrVYV@WN8e#spax}A`xt<G3UkVN+5M$uS7}ab%$ZdZc638T}|XyZpxpfS~?TN7T&d93Q*<r7vzH&$JufsJe*<RQRfZ7u^eaRV-W+{#VCAXH45LvSz>_nZ2gUAE3_dad9oCci^7<2luIg%X56GH)^o<q9#hQ50D8C{C?o*4SfA!_BHH#lf96C(RYNm6C3y#GFo=%SP;8L8b`@|zBm{~dGf0ZJf|xD?@iS#lC%68{2GJpopDUTF3O(7t>(>LIK&1{=NTq--CQ_-YRi<8xL_&Zv(Ub^J7%i}(u}Lm6-gF9lc{H}nJRFI+y0?c$jpv=mBn{dtZ^BOD<ar~t@_`LCK=2^af3WdN&k&e=uH8Ik_3=ov3{qjTTvv?@caBU1VVI_08_@Sf5NN|VBy+?*J0by6jUYP@ij<t=y0Y^4oFO?18Fh6?q_Im30DgVNse`e}m>`M(*E;eA&K23Xq4%sv$}M@pZ9jIVBC9~z1-VN7LgpIfqzQFf&|v@IOQLj4Xq^~7;AkTr+OAh~Og4)sN#hv1WCB-?N7$oBy~(vRs%as$gd3;ecZ$>hXa!VU?RGo@@viUs3M21S+<m3E3l6mN1C9<wVzBlIslO#6?dO3yx$>RZh;Pjh7qWE%nYgAO6sIY`379``0F6Au(#7D8u-hCk-S!I}H3Vh-d^t!vh0jBqL-I6Hq#Uwwj8y|7(hapUfj3kU`TvaYs^D;ie|LRBQ<|j>5kC5_%y_$k3PK2kH1`7%WU5DYVs}YdEIERnF$baS9QO$~T;DH+GNK$%kBHAyuVTeN#HQ+`LiOH0ZKa@W#e87@qY$q&nHURk*fGl%UKetfyz-csa>rXig=}6>%>##FEWTL{xJ4z89H{RY02MvnTRkI>fuiT_|Aqu!&*0ohO$nJ`s`n?05LEddryw^C4RBfLMd#PT?qFK%xhw{ArMJahYAX4WdDi-cto`rcv;lz5@1{sCxzQF&ekNL8I<cE8pp^Frl(Jhtnud2Mg{oR2(W2~hpw|M6)7F9~jUKOfw535+r?q+FP6q*xgS7lqhYq})Zx<psV=@p+X`tYxC8R3;m5Y=QsGCbJ2xo2F<X7k_iWicyfPs_dmw}Bjb`2?ggTC10$(eg<8gTUnAbdZt5970ww})a^=T5Kb+@qLmo>jI0K9U7Cbd}C|3nx3<i1JgNH}mC~=t<mJ6DH~>+)l*{$R&AA0%y_pA^L*k%SG_^=XQH{!B#IESW+}_s>Xe_@-8ty(}!D^wZrxOXuH`8E^KX%dN~+p+!+vZO7hsogvSYF#G_M8100B22_QZoC)aNRrc1&4j?%^I-uJ>!-%cORWH>i~4*=A)Eo+jFf#(>2d$P+9>R#rqGteJe26KJ|22<&|_h#{hAsO(tF@mVIvp504{zXD<MU+qpTVz0vKYYk{n>Dc^L@Gabv_wtzJ`QCq591kQDXmrT8KO0}A8Wb_k|i6?cj=9NZhp?ze2RE#u}1sQ1fqyI${tA0G1DHDb+cA&;OlcE&eO+a8Ylexx3~Uebp#d>>bOsh#gdYU?_i~3|MGF+_zsZCm8?eZA_JRB0HhD#)SeWiqWe@8FkmKgQ~b4y5UbXA(L&YvDv0f<=cC1slvS8TAE_pym=(F^k~c(M&QfL9Ero|G!G(ejIO&>RXDHH`G=bUb9oX^Yy)aP1coxF>Qm7tjq$C-hPp-PSp?yQL%Qy&2x=dicPSL#GW1zvo!Q-D<rz$d!4nocnRu+k>R?!J4ZcDa>?g3Z-u5D6Nnf9NDBg7Y#&Zt8{2qiAj_R`_^19sK-E@UtG8I&SNriY@z_jP&P(oA9ZVWZ@8G-;sH2UCzyKwO8A!(wv~hkG-@;-7!&MJ<s;x;$8!8Tcne<oxs~<WWhE#22u8aae?Kf~i{74QKLw%FGIaeE<Ixv<I3+#@q-+AOa$+wmdgK&k<H><*Sy(GRcapN32iC4|QWTEnhU+5hMq_j`YbjFJ~g2Hb5==C}d5bY3VU6Q#Xh5Pf!6`$45j+2EMVHbeuqOS`MYYyI8ic0$|PwKZa9c*-l8`@F+!g?_sp!^mPJKUkbn@7m&WHcmkmL&nZy}B%lS&Nc<k7Qr`~0`!9uWnu+~)SqUO@U65p^<w2o%x1Cdy$*giv$LaT&p>_+r-+Cy?YngN%<6jU4irkV-r@3*nlxuz?OaZgvjcd`}op{b!M=U&#^YS;;qKK{vJ`d*sHtPZyp?)5j<HAT6t#7C`AlQDlN2B!9o;Up;UL_MVo%GJmSpPgz$W-O?RmFcL&K{`tM^|3QYNcag!on(x0R>o@A$jwf)KO?<+!!Hnn+-&WLeI3PL!>T<a_v|QpYh$5YC1F2oA%Z7d&)#wCt@bK)len4Wqfau+R^je8LwLzWI1sk_vVGUTOG>g0~M|^d!oE-8d?QF<R@%tM?xT7<kdhgvq94g<OC}U{}uz6tz^BB5MxW}<4Zsbp^B4QW})z-v<#~=_*&Ys*Txo7(P^V<cp*CWVj2fTx~#=ioW8ZKw8Fo-6f$+2A;20kPU`bWCCW}hD0kVn4<^2*yj;xEF)GKUWEdqtL;p(NK2Hq`+zstO#vkZm&yPVpv)jWFRNX{Il5&5+TOIL0Gq9nXgC#<49h-nk&<!WmE^+ouWAKac`gNl;MNn`~@tQ@G>gFj!Qc5Wc6vRz8WwP`{Nj1XQ%)~@Vl0V*nrZ<nxHD9r#L8a5!Q>(_jLq}_gr-m=WHnSkUj_tszqGZGA!j<ww$)6?SCAVxnWX)@!AQ|b@>C^TaVWZT;SlolRoZED(u1qj7P%}T2ocz{(Te-_Zw58<}_~OOa{MbLr(QT%sCf39?Es_d0t8Zyl+I+g;<?H=sk|q#%O<6!k+lQ$jXbRKZ^j;PBa-}s;3Jl-p9Ojs6n1Q9(6P^aVQOc5puMP7E)uY{tE0)aZwZbcn*YS7W5mdLEU}YrIJBi9)0{_`7mJ?dRQFcNeQ@N@u?)_BIENeN=bIuiuXQsyhf>oN#&_!m4!w6!S%`1=ViToX6Nn%L+H|8I(hoG}e7Hc_sW5yBT;|Z=)x2$%UsG#XvH>gCL7VXx9Oy4G+%wNGs+kYu+7CH+(QX63i>J<}CpSJx*RZYQB6`U1@cZ6mb(UZ(Fy&n1O=@|^IjVu@}fhEA~0<9}2K`Jz1db~qk*l18aLrUUiftZ^?-uGuH{8gnBa0qwHZan(DSfg9?$z)%RckO;RBqUo$l!}8g<{$;xHsPrlAT888BHMe|GDDh+yQI^qG-k{jT8mq=4{~6jm)bNfRcBx4Vo>~vv96w8q(Q{YVFfP1{uiA_d0mZYlvF{yP6NopMKoXva_bpzJ83mC4p$0{8X$#0Bj$D~F|4i~M1_0Rt;M2_rm6lAZqrz3pPq&SxaSh0lR<JYGT%ytXM%YU5xOvop3~`^ONY}`XUa7A$27DP|L?b<@plvxBQyX+d%-5}a~reYeypb^SC$@2tk6*DEqPB~<*7(tER(GxjUI7ng9sqVn`6y6<yuK8*{#CF&%Hg;25hd&1Y~K`s83WAp*E9`TnVU2q!TfL<t+TXu~Ubfgv!wpC`b#DCxYT&p{jJlK|+rT)tz3c*Ops7;ne&;WQ4~Sgbt_RP5`McT|8gHwF$mr89dPedS}3c!3$a#H_8ZQ>e+H{Sx#PMoG4d=^RK2SPF!^M5_l~w8#dDndMAOtFZ6nv>7qUZWpx7EDydx4Op&NlM__BFTRKZ+?~m7|&@SMYp<}<EvE2I5e#sE8P*-{`_x($yhUSSoby+=AKs|n(m@A148k6-`#jF0YMzn##_sC|deA8`SWd`Uj-YC`Yn%aEn{%hFtwaJ_TnQH>_%p-D-$FdC{54BIh^_hV_b&S0e@R{|pDbR>l(9&<CI2-c_7_CM=rG~_4^?!eHGn;zIlwfs@y4=c9?qpm{IQYO-j2D*1mS4TOv}Hq*7T6|;O@pOCt2JM6ePvf&_GAIFx$0gT-LQs%;U+>AQ(7V%9`Df^zhSy)bG@VcJ^$=bf-TN`00*HyF*!sjK7`yyZ)_x}uyDOhnDpB8l4cIVPW7aq)t{N_AlL2vg7N*W9w%Hp@^Wk4F<a#dXRb(bEKLW1NsmSWF?@9At%5yZ1Gq%z6|5Am1uMVNSiDdyZ+y-N{TQwykgu5TRaVd;GnwP4Va18Yee2n})fnp<>JPf;h$(S-HilGAEcy1ccRj(Bh#c(VAPPeqo}i~2Pt372Gz1}Idm_V-G{|vlgnlIA0oQ{MuO@eTIR-G%9mZ<OUq^j{{SkWc^c=xxq?u3Wy<7OwNCb*a6NB9Y3Y$3Z1re69T@M04LXH~kBQ0KI7AxI?y||kenX9nil6-IWfi|Mu#5YcDE~2Y}oBLZEsU~)4hZ;r)fT_M7lW7<)%-jls!u-j8V1-AtvGu9#fnx^DVpCnUces(RN`x=3Xv}p%J1JM^^pO&Zx^AKKt{!_0QT)X+CD02sD(`ZOt4JDi9jt`AfdFujXd9fQFludul>)SiYqAeTU5?NTe)-xO_&N>`Z3Yg*M;w5w1;PAAhkorTSPsFSvDj~lfwB(X=EF8N;2eK~*Z!P`;0?+k7{VC-!Z10>%`uG2OGesT4|Mjs;$S7iOgxDm&GLX@1w!@`&I55WAP~F{XM(oWgd9|d%rS)_tHu{9Nn3BV7EWt`RCgM&mm_;{LmK&OIrgc$I=J(=4cidm@CDqOFxz=7tQ~_*sGcFjl9L3qC|zK`yc26DYqIZ#8*E?z;LsNEEGF?`kyO(`o@#EpLRh$L8B0s>LE1lweklFv)OU_RO&2KaJM)FAAS^BIZ$)7_iI#!yG=Krmq(pl)>688{QJMe`@}(#+py|g<a+I3X4_!x2Ovc=-!k_F85LSty1n9eb-qZw_^Ab9jQQ5l2<^4|!^%TE=ymcfrkr5$<H{<s~$nr#HI9YHi%e43YyUp+9)#HDzb|lHlcMih?<H_C}ariQ(O|2Q7;>_A7T#KX8TMH&o?h6lZRDn6@?(v+meBcq^LR~lm0dInWHHl|E%^M~>$WzE98H~Ev;X<5buE{!-8mQu^)vw7U;o>M*-Xm1{6ac2^*1>C!4{How34Y1%!>%nD>7yGDM0L70dg*Y&xC!oBrv~DO>)L}}DUSN7FYcuhQ*-SAr-U45psvtS^=S>a*i$dL%ai9n#%^9tyY-~NjbYE{S}AEX@G_%QEtd^Fc$B&MaH_AFv*WXVRizE-MzR(0`^kpt%$tNjiD{UA_v-RFGjOaY>_l-!@AZ3grqG<63C4B8yA<S<OHZ3}h@^69F(J{QP-s~6Z9xNqRHiD(2v?`zJn^#{B<JZQDyOHw0>d5%&)KL|`jTZ_0}9=FS^{8uDGsK8{psGnyM0gnCE*ZqvievVSRoW^IT|H`Pe3n<Bl+wyVUhGa>As``NC?b|6KkmGKn~yzmAYEk&SNzwbgi1^JyyR~u$2SZEeV)j3<vFXS6oCDBzYqe(rXs*H_mQ_eD1a2teT<D5o?m8uE5PSNyNEAk{Wu{t?^5K#AtWs#^(J(Uujk89WglOd(x1CL^(#f%CEnMiZufpWje+<5M4#X9KErJ9D)9Dkv1VPjD}$xD_>8zOP?%=nNcc}{%aa!ZKJU{10f3n$KdrdkwCtR=nmPIbE5OruODK!+A2mEv69E}WgcNdz{EV|7=G--5~DtOas%evJyf2c*LuEwL<xUg!(*%l?j3u?1a2bhXZEhOECCaPbNC$1uN7^ffgxxDDLL4)$pbK=hV;&?6BMIHJCyZ+gE~i={|9`8gqpJEFQgMh8b(@IdOVYqFSM2*v*DH*Vgb!|9uQ-ZMyo~=Kz$BgpE&rm${)2;wpo>IjAaqTwP*iFcwt0&`1X_Mgdmt$5XAy4^CT&?63~YHqrxc;iE6TJ-vRisYFq!d43u@TRcsclxBX-W2o3|4Crx!;h}{wmM`kj!!o#Bj+-dw@Y<*|cC7=T1i`NGho$+;TVE9~qP96&=-jXh8?kNyE0a_v?dN>c`9MU3DMT~P3tQO}ZHO-AjI4Pz9f=)N;Wnu(QsDxi&B>1;+w39%23}E*J*G23iyb#hff&~sF9NCxsmSMe)sF6dsFQvHYee8^SwhUECvR?aK^5(k`*yDHB(UJ_Vydj8ne<MoUFs7ApW1&wMlD;_*q!KrM&{(+ca{l7Ww3`LWs9ssElrP5@n+?r_7f<G@N5amr$3DI+qTaluZ>M8$#V~FV3rvK;6zv{CB~1=9=6?6K8xh<z_%Hx63M`gPMZba18@qt=dw+YYW=wk-1Ecl*l`S_rqeJ3A@~&Qwuq;?TJ{yfXQLRN-b&-*yE%rr<%t2FvDng)0F$xpsvBKXRz5y~+z#)E*Agjgm*W;K-O0C08ER8YjdL2zhu-a&n+F=nGSu7$aJUBSu!!nBtTJVCgzDc6qLqx^MMMjgNXrQkG)zon9MvS9R?3R!$ur)v46G>UyPZSSGVd|ujKHL9TXb`HV*<n*)my=5taW8Y1S`Br{Fj>7F&4px!nFL(9;I63~Wu33^)J^9D%K0<CE@PqnVZhe=-37~E^}hrU#{mW8@+A^vh$vdYmr9WGB`O30DoL1P%r8MmAt>JSOHe)yxvJ_Fl4PgkD2@+u7|m)OUSm;6Dw80XwD%CX{Ewgw-;)j+O5pIFMwlW`M0V$0wS^w%cl-V_uPO@RP&dlWkv<^+Wz4ih$VYQd5_iU^WCJ#1I=fEqueTN`v`)F%XQ%l&Zkn+eY0=kCS0ma|Rb3Pr6ffOgUGRBrb|%474VqraDoaXY2{!MFCIwknf#yxMN8k0?-<3Pvhn^sFn860$L18DNv`aJFr<O)R@}I!}Et(?kWDicv1ERi)PrEuYY<vNIoUTbY^;V?vu6_<?&V>*)rEH4WN||D+TZd((d~{Rp%S(B&gdDi{4DS5c8#;N^@QAx1kzHIVjYZ)tvqEHbt!_N8`2`0x-aafb&|xwvW&eyhd^mXqA;1<`czHuSJh`s>(_39Q`vwJi9-GG&dzPLD+;T(H9-aXcVxZ{Ul4NEOF7N<-IE2RcJG(wx$iVn`Zp~@dVhIYpM+0h`_#8*@aB4ctz%%d+IzKLy<GLJ<=3r7fj%AMbeuY2Eh7I-q?HRV2VC<^Ye~tiEU0<YkYx*X4k}0LgxOZ-1P|mU>4vTswrvaM*#{td(9(+4u?jPY|jJ^2p)mv~UhCPn_yd^`Iy|9%dE8NFYqSRu&8viwU+Q9LFgB!C!f)1TSKX5pVix1ep%ODMZUtYbKwMyXoduPTrpsOOA78vJdDLYeVB7_i-V+r}Vcb{2i!DA`~N`1~tISDr82r<vYAY^AueSS@bso}q9GVH!qL8kck_o!*%tjQ3kjV44#)lrMx^TRBDm{s@`wrQ1^dW6sN7w_ksx=Z44vq64xC9_v-MGioK0{b_^5ms6FsIMj*v+_zRf#%=c<ic;>m}FLtGB$h}FOu7vyeb-oVHl?U)(R#Hh#Y7dNO;E-l|oiAnJV0nT{GC#huiEMG5mk09RL5a%$)L|Pwp+SN(E`KPaZE1{iB4<6J$(Oc7XxumhOts?N+X<IWO;KK2C}xK8zH+!?-Tn-LvBU{_H9$cD!2!4aC6x+8MsE!UG^5Jwkr0@$U{LM-!yhMrIg0uDd)KEN2Jwn4~ko_a1I<r=sAXRZ&vXlI*cf=iKFOD{~vrd9Ng$7=2x{40FoC_?fY45qTQ1a3ljj_Ng)eHb4k80wV;Xi6{;@57SEJg)&S!vuJgEDKt3@E5<M^Ms^Itund=SIWpXk>Z<sBJ{Ffw&rB)N;iraUbl>l7=vA-O82(hknP6Npz8=Y5GgcGzUo9n3fIu9AVWN!Ccr>j&5C~*6oKW;`8DFJU%@Cc@Te}Zx3UuKnAA3HP(8ey$nk)>vU=yP#c}&w2*u3w7F5VM6^%DkEq9ZM%Cd+2q>x_i15fM;_2~t&UpxI%Dybd!`c#CEf*>i~#Hdl9AOmZ){%=#`4B}EmJmP{*CFYrnz$zqnk$3#!^RBYgIo_syYD6OSX-s2KKsbtS_U4HNoY0I1=+zA}XDW{!?n}`F#$vPKjX4pKa+R?k3gtGF<u=%u>0vc=qxvndVTGXyqX-HkKIu|uJp|#J^UMQ=Utro%5s>6&oz`BqwGnO?lGLJbE4>QQ-wL(dGikFYR2`!c?Iy3sOtmfzh05>6@oSc|MSJ6j_n5tz&sZdZVkUnYAEX1iOsQqbC0bPo}5c)-(6tgITi)Q0sn*DSsF6~)hk%45=5T73$Lb5$+(aSQRd{0GRQvhTG<NK8ueVC!C(x`W$@3oXFB}I~2NNAS9!DAyMWkx3YG7c!xIp>@rtQQUJ7DvdQfgw4|>Ow-FRFYR1|8@J5kh{ajd)TpQ2}LHF12leQR3{i18Z=xwDiAL;Lma6R5%~z|86(R^N9Mxey7EIzgcd`8^=v|+xauF710sLFOLdhR_E%~BTKiC<)hZX2iv^*@RkY^E--TiIT~Sad5(Ub|^KMlkjn%40rm=Cr<C4o#KoQ+y(z0QhE+i!L;i1{sz~Lc8fsBjH7jn2eAUYT3f(?Q>F5jj4`ZkOlxx<%R9_2`PzT+FW!-<>=^A0=jnu*54VPTmFWOO)0uTs^HdT4M^j}MNG{unzpOV+WW*~rL3Iuh`3*PhMHth+k`s|X%PSC}#uP6*ktbMgF4RyLsx$AW~|aA21c66?ymT5{nCT`M7Ubwww~Np!d@p<-Cv;&rQ8mt}Hfts7E+;hzNyIFRrua3F-}5VizXR1pC}#|c)2$X0~<0SMDU{3tE>m>4yK4LaEWikE?=5_}0ifz);kBo$-a5m+bCz}c!+1QYB~_A^5$w|Pa8;QTT2<zp=VZkMs4gfBmQIM|Dc@S!E8rIFFlv0*?KpN;vn1<R&|w)dpyHP01oQh2U9A+3m<D8W%+A>FrQONVmTzndYivRo)*jF`40#`{T^@o_7RxVu6D*fREmk~yk7d;vb6CqmO78#r75?Su!M6U#i;<Wsmal(~QzjLfK7Q-0>fs!{@+s!2%aa~fryhV&ECjOWrsv(5Q16gG!qQK3Yy$~=*a=G25XD^RBngofhgi3>m)QEh%kXfBcG42cNnz#*Zo!$HJ}QqgNAw8O@TY=$($iCBDAKHdazkFjW5;X0l<RTtFM+0vpD2vc<+%}y&MRzOH>NN9{`aHuY-6cU{dkVthQz@sXv3!WYxAu6W^0-28lE;>ADK)93RA|q;WV43Pc3GYd=ir&S^bVlmYHsS$AZ)D`@%uXf{NTm(sojj5BTvb&S%MZg^<->a^B1EKU>)=TmtDF&7a?;aKXhzZOxG?tabKLJ$jKyN@cGQ-dDU>XbeKYS2Bzl8zw%nPwb5!@YI?Ft^c|EeURK?nTcBvrVX66gC3@y1VSlyrAsPOeKev#D>*K-*7?2{AC=RI3=KKLH$C`q)59=F)-wWTIJiL!^nuB2hD0`YO7rKYTO`c`iM2nYa^FaQ)5l86N2csLl1rg0KSeu-i0O&5yQxce?&WoyFZB4x_Z8-qH&6}VPHT)e&hN>hxT2TE3l6Ue(QjHao)zqf>`e7;H~krsa5SZwG*1jvf9MZ|&3?gnvS;n$a?{SJaIANs$jS=Ntec3MJW6&e2)&!+&nAw8<Ek_?Q2*4z_%fnx1A{>=2%jA37>1R+`b@Ha`yKe(q-;7_e94M}sABYObuED4ip@P#oI$d5#es9h|^>w6WgMIGSLvJ$p%0&T##Qg73uIT=7OA&9%X$NNW%M{Z5Q3+%m8gy_pRI=>?UXwtZg*a;xr`s*=Eo8djP=E+U~)i1hjWI+oQj~}GdDXCf?BjPPafu53qjsb!@045hyUOF^`B%fg+^gsqtH*T`gr+)g+JJL+zMIT-`ohtA`mU-oXXtjqS%Y!EZv=E@~I7F3pq0a3e>%Thc;Ob9vJa50$uY}b9#x%DVRp)$BUP+j+kv)Ev%3S$X#BoAIs;AGpEL~W&atlgXx3YM%)_gw<!p}VNM1~C{nS$0T3j!v}B0oqg{BtGuqN_z3K23OSbfeU$BW@f*dBU&ZWcW>MfQ6yE;j8#O&9hfE4i52hIqsSK=u>xwF_V^CEUm%drjQJ$L9N2@p1J0{Xy^D?%X94mGZWrnrhHm<)$k)lmB1ASTM<$sX~+xaVt=$t$(%X*G;__<;bJ34v!XZ?SReXfNKBZ(I<8sT8yP)n`K;2L`P~;-qL%Xktk9FJzM2D0>3%ps0>~*PMW?{lgT-9x>KAce3H+<G3?Pk_qIZ6rGfVeF6l6arAXBz-?(;O|8%*>Ea1|Mdc2+!`A!L=bE`@3sN?0k<v0LmSOm9?WQT~udSmY_{Zj3EisjK@<V621k&;(ajtyxZ7ePBSNG%=*V+^<F@*Z=Lw$<bwJ%AQUbQ54@$tGSxrUM$bXHMSagdLi6iRp6)3`7^&5?wpJke+9{NCY#Foxmg0+z`Pc`HSu3F<-E%GiffOW!}uh60rthVg&CrFAE3GxW<MFl?KOiTP={8YZlZ}T(HV}Kc2@70HOnF8%*uy3ODpX}a6A>BK1`myMss^l?ka7K8o&%v9TcI=WC{|;X_d;PH8rnlS~3%nj-3W_WGn$UUzU$quT=A;EcKDBtb}ZtBqma&6_J7zfvvTV4GlZHAU$$?l_{c|h*oiNt(WwJ*Wv#z4S;SVF72#4&DN)Jd3LKyH0vDR2<*BxL@SCnVPkB5<gr0(Q)9+YZ@X%a_0`}BV55E)Hopl8<Hv<d%XNUUIw9*s%4Li~5U{<COth_Fsh@vx(hFrNzm!-?>Q{7QRYUZDi3t_d!~gbofv6-T;G(1Dwg%9_z~bjf-E$l?{7K3f{eg!v>>M!ykt`NK@(BtM6T4x@OChgT^lg`Z5NMot>~J)yAHjN?T!n*xcSuKT6oneLxq0Pcekr^48Q>?dsec)LO%W|dEuI%<{4ddXrjU$Gy-DLzJf1evB%XR1m}#(ZxEr*A8$MFrgcx@Nj{0V~*f7vXMWta+GAnB~z+yKYrfz$34ORVY^GXCS-KE7WiRE!AdntHNyF)vBYR6ok3RB7?oxhQXxvpNHx}m45A3ZnWDh!(+uy##Vls!P*@X^y>coo-8s>}AH3A*^)?jVyJDKDSXQw_fqIb3AuGN?deHud%LzE@IUgPtRc*rlEBdaTV9evbVXgL(WTbjolqc{9OR6AH60CxFisgw9<%z!o-hCPt_krtgrLC~F5HA;Jx%80~HLicZg<yb`Cf6}UE&uOuN<jrhW{qhfOiZUCayfyO>jManmfI?EZoolZEWaY~vQ$}nx5b)SC2d^Pm|g?-@aO&l-<toBqzO<dS+{^y268BR_U8zVCcHe9L-*j~;RIJmaB1>KO;DYonY1}${%ukI$m4O-DbMi+!r^o$qon^<VUPCupww)t_FUNnm;XimopF)Fjz5IiOSrP7{amj!xpiE(x_$AT*B0wV%Y(iQ=ge#PVRW)$Ss_ZX&6C&IKsr3u4O#h%Ve5}mo^LlhfhN58?p2!gg!(XVt12M0R1sSba7qgD7|t7jmmma%kCQhJSxlE&D%uW%YUVxINa&uIH@{e%rZ8KQkhZQEaPp%jRzZl<Se09Ar+GcI>gd%0u1gC+uf^j8>Zb>H+FhXSlG*lh%V1JKtzfUm%DCeyhCC|wBS&RbPJ^;N?|I9G1tVMg1|^$3Hw-#ghvhEI@Q+egPBXuOpYUpp(k{s<5C4k?Rv4w1^(3JI|0K2;xk**Y=2FoWTT7jBK9Fndg?B-|_vw6w$!R4N#l`#(wXLw%!##;Z>r_#Br-NUN%Ed^|>yr;h%P8xZ-PJ!3{;6H^#bx24|OIsqwp!XRopqAYaTaDUvW1xe}aWpiK^X5qNcQaPCQN;A7FOBXS~8+KL`zpgpn1-{e3oeue-C3AFP<VUT(sI@mP!JdVc+|YI=%Hjd+u>&p>#zll|%wTp7EIEP(`^bTQg+zXDfpG)drfgv$W<~jfO!EQn8mJ-9BD@QzaWJc)m%u^2wxX9#jbfLWs^2SPaiscyLiJ>s?$VJ@>x6--R~IOLl1=?HVVDSYnwoLi1bkTsdiu361tu{=XlI<MX`$B&40}gY)vR)qbT#!54&tkAq=4xa;A`t@3$Y{Q+OxcU@-7ukAR_q-<krpa6sW`<5Q1j|$>3|)=E5`-+(Q8U2~B878D_TAz%)7`U;mw?%sKc{Og;jSePG>^rNk-EEuep*??0O-=MI_@r;?hGSApFfpn(ZYLun*G&ozF~bEUxXrqpt^($D|7ZMGq8Rc0qJ%W`ofOXGxzT}htM?Q5aZ)uV`9+S;6=`mHFsibTYo?}?=o-<Ok!@3c(`^VI-^8l7x5k*38u2JBkBttD81omkkjY8Xev;J^=_rUH)+X<!l+CDet_g8vCzEN0zfISKv_&V?tynSo7`ykQw81@Z~TSx*SqecU_9hD;7lDVKFbH#t5s?*s-4mvICgBI1*5(`277S~*$+3S1Ea3_4X3npXhr@r4jbcUwobNj8O56nJ*f=-}QG?K8=5nj##!+{hHA=k6esSG3#4kw9`?K+dA-_eKVE;`wn1hz&J<l{?ICO#rV?9(FN{gtZHp$>>N-`XAZlI_ws1Gt7$?<a5xg7m%VAVtTt9l|11BDHIw%;$Qx|h?M0o8yDXRK)qUN_vFF=0qQZ!SfjYaXTCK08ueN-o=U9Ty@pw(-6%-{$C++Otbl>*7g(d>&s5>#DIPkgxvu|cPb}7XzL0Sbsim;@qUzdQUo9RX!_ql<%mKBBfr7mJ#1OTrtwLa0&0GPX_yk$S^>Z<}m(q8;N}0Bs10Y41a5pe!gpu$#A)$8T&BgFwkHosw$`*tkPE2Seixac2rd1J5paQiCTsTpaXAtv2a2hS&WZmHR-YwRx+6!%3q>B=pMjzn`&N<t=k{Cr*{sO6)v`}IqM|_3+1FZg}fjW$y4r1kQxWXWMb?K=!3{P$@CvH~8*%_t2GLq%Ej7`xg5>d8Ldu~HMsU-uegFAvN*A9=)T>2!y-Q;RLHZgQYf>xTJ6hDHN#*H>iwDGF((}|>x6{M&y=j&(w<lra_{A}RWOWfcbYlnRmEIt(9=k<7p+l`B~J=T;h@ChbhkPcM&udo-EAF&#G-G^pAy;;&szm5McV(%uc52k&;d4W&bS&e-ji6DS~!AK*=k=o%r?K~<64eYLDW)2nwRx9zY`XZ>i0tGuTS7#K^XIeO^HhkYB2#FUEN$8(G2_Hi#ol$Mf6-_bk{Ox}#B6?u8JtTJ#%x?F-bhfe{`0X1H2IZ2qt2i?2`p-UUlPHx={)p`_dyIl$7>a0~oLP7C=7C|U@O=2X(_c%e)JnzaDJO}K`>Imv=N+<^x&y@+2jq3Mmz{L`E{5NRx=35+WZNMcXGJqn1Ylf@Qtw~D2(iTKT&7`ay~>&;IhRc-X@IE_=U1Wh0JNz25Iiwu`I>%?D#X{d7-$mlRP}Y@1QvaCE0$7D@=Cc;@9z7CZj`a^hkmfg-na@Osie}6%v%(TL13GQ;1D<Yc*Wg2AKMJ@y(h`35l@Y4Y{?}sATlh{61E=UVTTt?m8B(Nl_TT7CF}H83y?CY2A_SpguqxX%0=3yA<B<(NuwBqnequ_p%nvhLQO?MNEw5R%n-*`{@UwGknZ%hI{v_e2cS1K&=pu5Jxf6AN?C0%V9iLAuobE04P8t7!AQ(Cq}6(afh%gou|F}1GP`AoUmfTx@>!26Ik4T^HaP+JbZmZt^Dz8zKxLbGp3=7L&#5gcuPX2=@5-ZKTc^Nydb_$pTV3LsIY<rR7#iIKm<G{ocAh;R>)c%zEksboh_0kAMAa{5ZFe!W=as__TVJrFDU!_mY%|Pq{6rY6Lx+srqR*)V_HauClj~E2<Em+>Y|Fv6dGN2SrO{)MmH|8o5kh)kSe_<colZL4tg}b-juia`>T+_PM9_eSED5<9FVJxTC79)5r6>0UqZdl+vgM$8<*Qfij9G$)DoHK_HtD7U@qzq|e1ft6d4K`fk01qOrC?#Gq6M#$axs7ZcBmSi*wQ{3!bJ<+AE`XK%mKO6up0$G)crte?Rh%hJ-|H&1PO`@!GE}&xVLqB|C5zuvsc?NR`OJq1b>v>tG$K0*uINaypp$E_>UA#Ldd7_Y0eP_tLS(s=9={@#xYVdpbwm~NPoAI*yrw`0JLL7Ti`!gSh&80TVLa_H3g`oV8Mc#<FGN_I>6%aLNK+VEFOmyPGn&2ldS;Nwc>I$2zV*|f21I9Z|-}AUj}2J7w&F3XxKdwAg->uHxL^kZ~S6BsS@MI=&AKkSX=W!%v@yTg+x2sgt!FRqFcTpw}R;=<30VlML)tF1!7{bGTkl$Sb|-Z@`D*9v|;WvU5BHH#*EpFt5fxdGZ>8G1cieqS!Y1XPb?0GsUOs9nh;YTdDdzwzwH99RxU>|)*lSBWQhYp-KOT|0lB|V5|47UodkLQ-6{?{zn#&l*Vc%YtFD3~4ArYF<2;`n8FPJM=Ib)mv~&?<k2{L%?JNq>9^82*whNjFl~0S++v~(Cbdebf*@N0n_5AqT5|e3w!hJsuMHj19cZ=jl5O^Tl)seoE1iG!!{h0Uu5*;F+H#+!d9Q|-&E~L&pmg*+FCpBOcq9GAr#t}qnq63<{qh?l`mMaA<bC#Ct(Wh-(ks4Krx6p6NK^{fjAzk6#joH)xul$UevLKs?Rxm1xd8lN01QQ>>nfu#-$b@UE9*+J{`RM*ApntXJ$*`*s&OHOgz5@T%Vh^&mz_@0Gd2M@I8$oM>{ujqGj3KJI@m9*zoO35(DB_BgJBQQ7_iqmQC%zX^z5x_{ha;S;GoSv%f!7#5{Sp*OsSbF!I;aS)LuJCrWEJ>gb<=ZXa3!b#I%Fu+oF?ONqnekuT6B;W9in<ZocYMrD~bUXCi-JS^EvvQF$|^5wB)U>n2?9D3KV+z`sgAu0OTWY)>c=?4`l;*76f63JT?B!)Wk}-X}@;evep9n5(FzSEH@_kk7ze&(dxA&4+DlURBMVDD)mL~bT5U@xIGxn*&E}pdh}}i<gj9QUFZSbZkn71uj3qPZS+-#q;Ox~iHO9?zX5tc=DhE)li^irQMGsRR?Z9D9*7Sk3Tx#V0>gef_i8O8#>#$r@Dbk-&e@ORff;p1Lb|42#8Y0Mo0uM*GEHlxWdY)^7@si5=>`PKv@2Cl9bTM$2_L|9n2wClwWE>?tX|DxxU+mlhZ*W)b-~Bx?Ia@My5g_&bkP6^#>?%*!`MtET}>`WvfNlsoXC+HbF>BekeUVqhp$kq>z1<O%4u1DfCW=$yQ}d)D+r0QS=R$t^OcJ46MQ9pmXcUk2j=}=hwKcgd!~RMvX-L6Xl)w~;`Kw&axCn<RP<1+%s<|l-aHE*vS_3!uu-@I<N*gFV6K_oNw7NWa}&R-l@aeWKCUr{g=AwjIS*FJe=SMh-Xwz+;e)x~9yMRwQo`n;Cg}8-LRd{-?Ahd&l|zkS!BbRMyyp9_iwSh9%q~37YLO`FgJoscUmA^*cbcF5G#-tyw!}!FtI6_C&hjKo;AJ7Du5NrQcARk;Q$+}*8Kk6|PzA~r^t^bd3}l`2f#J03I#Yv1^40@UOGz;Kn3G@|_~%36DzOv#bL=&=WoptjPCSl_{f$S<fWzjZO+P*tZKYv9rl$*YyyG*ww`9CGK;HMGk-zg`05CScx^&|p{RR*x-<~K*qw6)h;ZC&{_SMKK)b<k)@{m;oePxKkOD^H~sFq`;EIgMh7v}G-wbNt`NJ}C=svcumDqC}v?J6|k?a@21e^HY~Rw+J)f$WFZ1q5{gC;My7UdB61>99Txn+gVyw*9ly>2Om0yK->Bne}w1FQjoSS$qBw<dO880jFlD_>i1v(NeTwg6pSd<YGObB&;X;P^-3_8Mlz@Pb5>)pQy@18e=n)e4VJ&{j-<hv&seul|Cy32Ng)Gs6<?K+Gq*MaoWT3Td1Vpb0_j+>Kp9YSm$UyOvKz_q(ijx`l2k(R-zm5cwRCS4ZscnyF(<b+%UYiFfU@|-0~Omle?!B^K=MvJ9c4)zR<M2_kc{li)r^8i;k{e6UjX;Bj3LGJ)huUo$}~aGM!4PxUBYn{H}zugK#uQp-`%hRRG5I|K|6lbyk8>V;4jxd@9hXRkX$|MAVWqwAM(}WS#`!RUVLYkfdh$b>9XVQUC|9wZFL?UoHJGm{1$++#frjG~twUNCAOn|5cyX_hwX4A%}d(C}^66J#aTk>SAW-bu;*l(UqdNEUC`=pS5c`%u76Fa?m2VGQGSh52<++rUCm`CGAb?H+V&z76w|w&YX2042ik=Pofl??zL^oA*(3zsFW}P?mrnVLN^f|auA7dW%v6(ZXbidK8xpEJmY!ojKu@b(<3foCr`rrac&LR%Ak9xTZ)tRz^UrBJP)P*O^h0GLDE$IeTnm5iGY+&`?ASmjzy*!)v%Ws!wWtFfQ(XtT>@s23ak^GAo<9iN_upbEbNT0XaI;dQt&I%B?0%LU$i>)W4@*Zt+L|!(_e(8Q}#%Pyd|(0_+I_7)zUfQjDS2D&BNvR-*W>$z9;vv7KafFh7A%uPhs%Xh7lzNWCmlI|6&V!hGYy%+L>S!F{=&{(2ihbz+})^btrJP+G;`ge4d%3wI917V4-S;JAPi>7pXvKLEFaStR8nh@Z!ptml;r2IDipSX8+FPgBEL>(BC@tbo!cQ#o$&$E6p&@)~?Uj6|1nVl12ELsOA`SK=TZQfiE7wU5t}qtjg-I#vEK$D$Mch{JjRGv`Xq(2{X5oRyBx#zdpt2xpzIwIl@uAy6?^{y=dZE0gU6R=CGO*Ap%AF65zf$3l_)GiOlgBJhl?OEM7?=h+OAZ$qApf*rsX5B@p<mpw+xQc_+y?&Nw%wm%27<-+&8)fyEvIBTLxgnX503P5>A5ZYI7|ts6o7kE5P4*sEltw9GR&EcH$f#?%@*lR-4kS_Zef)&6d>U89=y;Q4~y5dF8NF2S||m+H<I*JL|0xW+aJNp(kSaZl%uC<ao<$AhDEjVn-yI`Guliv~=Z>Dd?QR!I+TbnDBagka^Xj39*D0i7=pKoOc4GeLY=E9lz^p{NFtJ$xOm*t{0N2=nM#Bndwf#+rgj1~lc5KcXKz6LQ?<j@%9y_h@?u$E5M$M!c`Zqjr=ofJz=+pFBzK;A#RBkx45zh3#m$<*IyG_Rg6?Yhe1k<Q({^IS=Ky3P@Y4IUFZYPAck4S>|iwxEqHzj)0}Q@KkrYZBhK=-;~{szhoPf1h}ut2{c`hr1-7mF#xy-t4;*YXqNf|k5U{cbT}(S`YMs^nA<e*2-fU|GDLKb{tMH1LQI?IgBbw$73pc4hJF`5YN_PL+<;OhWRtdPAg`0pudf9bl{%jUU*_0DF|{=Vt`f2@bGj<Ythz~|3c1EN&wo@%L78al)G(u^isWR}vQ@U>FD`X{iBB8M?CH`{pFas#n9EkuH=`>Q4nAm_4;nKvV<D}BWt2K}gSu7z5OQY{HPsMJtb>|HwW%?hklJp^{)i0yuOEQ+<qJjGJdCI2y1QHvX*f@gTA64i7SVl88UiB(x^4SXI_uy)C4Ita)aDIgA#<mR9Di7M#Ca?hzL_YRA2fOF)>jQDvT$~%TZ9tEz?c>VwoLGG7E!?h2?NKdE4pHftA(;VHpuB21|0lw##NmhL4narD<e6^d~yw6AK^izeSil*iH4&+BUcqC^$zXX>|z)StvvU%3t7KIY?iNs7nMEVDZ<aB3FCF)@O_4-Cn7&9Lw1@sF%q^)13+&BNC27^gP_o%MGR;!XtWCvc~N!%5XfxkOD*inzU%xcIe3{#gXSiGFf~uufWciB4ZXJXmd{Q#Nb6WK>LfuwS<>&dV(4+fWPeqYfccNFZfY@TJ>w^S-0F2Yvh*?qJQ+W}KWU0Fjcj&N8@0F%y)Odb7VA_bkR2KvMpQEqs2?<%N1(N=2Y)Sqwzb1Cq_l%Z+L3!76(j(3u@k8`_xG0{Z;$EXyb?q2qUotCIh<y~lIl(ZK>^;qf5cLAA#SgV4NFkEzM1;g1ZjWBH?H}@(~kaO!bUmFN;5<l!3|dM*wY6?td>da6x4028sShkb)MHlVqH0!5B+XK0I*FAQCg2z38Xu{rC}4ZGl<~tN}`y6Tw3f@U^>l~K}FUz3A_5_Z!TQO`b02le}xrt8=;IBO<z6%(yc~Uo-@l2WnOokXNkUgqhJWB{x6cqt-3iU!@B@!*x$OoHY+UGG&xR8L-`6C*~E!0mDaAyi~aVx7tDssLC+!hY%d^e$Lk_xZ4)M^kKNE};|-==?Y}@Ol1*FZc^tImzndj;Tt`_R2FWIpQUdZ(sL)SFuE+5K#6qnCQxM1uE~1!WYC@?>k_#=G&Ky)PxeMSP1JP)=4c@Gy-H_(LQj|;5K@;i;ESNVASZ)M24+b3}dkd=RBo0y5{AWrkpK=W+6iO5jIxc^j*Fv^Qd6zUq5;;)Z;yL_6E9|qu!AvK7Wt~9)&;!3G;-;3yx9pyB(%Pz2ZI)$+le3@M&I_{pyDhI>a4M5S)-60BL(OFr)CUceVks!`{`7o3#WpbY#SQ9#?Uu6Mo8cq6wXlWBxJW6Xf@3m(=V?fEhf{F$U+u3_y7b~uj*{vS_j#@izW2HejICTlM1S_C@TErGBFq@upm$-2q^tOg=#=W{2d>mJv4TB2bAu^u1Z@y`L?G0J)E^wS<@myN{Spn05krAhd6<a*NpgB>nW7z)gC_a$qAPMgQWHegtc$FIr)-Hvd@racsV@}x2&CY3u%}O)|J`I4*2rOVq2;LhkCzNO5IZf+I0A?*2GwOb=m3&m{5%rSRcl}TWgQrc$R!UaH9Pv4Q;6g_20CLr`&0T9p0E*Bwj#Y>@F;E?W2HC?i<^wHXj1iF;T*PrO?z07$@k~Qcyc;$`FTRw+0g6yEFo#k;vca1Wmzwi{w|s926o$%;528!nw@E3?k~K15l)qS2~EpUFmyb##Fd|0)WbT=1nxu-RIDJ<fU+f#e@pjZymJqSS3!$p4^l}8eMIWk)?(IrYilSY7`QgMaG*u-JN_1?R1TOE9+S=ra-9TJ(a5;^y;F6{OL1ja)=4XJelt`T-wEzK9QTk^lpe08k?T?fERYOH{(nvtDRaTQ!RN-evJf&>?@p8nC5khv;YnW&v;{0Ld&_muWC1}M8F0z*0e1_Q%<pCNlG}`;HTQ!lUn0mI2;3AU!CgebjGU#)#lj5_g9jrj=iT>2bEz2BHn&XbQMu1ns1QXK?At9PjDzkO#mR+}G{hORjH+_e*5vJ(YI9q2;gbvsX2HK{VA8X?C*7kp#y&e(b7fH=z3PBc=4kw25~H;sX|pvGDNrJ9z*nHi-KRI5VAg&S_RfRrrp2BT4m^9UnW)?p93plb$FX`AyP_~mXG-Mw(6%JmoH};UJj`wi#K5S+%xaGO;rCv_c~bFI!<YKk`$U?7L~yY@4bt6uqTxweU6CN~dq~+OVA>J0u#q9TV4iQt!kAELQ&<bE^8u1hfh!Lg-%$Ktf!{2m>Y8nMd8MM85`1$5++-t!(mOigQ)~2H7&W@ep0i~u>{ZewA5u++IysA*ALFo<IOiXerJBy$JV;?VE8%gD@y>Mo!}S*;qDH6)n!-)TL@Da&u2nmuK|PY>QXFPKbc!fwPq@LE6*|Fs1VK|LV5)E^&S?MhROrlz){>C~NXvO#)aR!}?=5F=@bw%cbAZr63B@b@C3_?r9*3-KQUU}vjY1_UJ5kuns_88Y^dr2#X&|38873(8oEJki>tdi|7OU-m{7f;F3~M-V0clP)ry(O~I%TCkGBw7?*4oa}@!?#gcD-nHlo!Fb4Ow+W3#Xev|GdR!jj3C{Fv);9L;6X~<t{AaeR)?#aEy#KVglq)6EhJIQZu*<%VYouND*vLI@nBdGJG_D?38g@tO;p-dh7k^li)RbZEr(_Ky!^~>le`zd-eI_40z%*Jbu}jeH&A^8rSA-vbi;s!wwV?v3G@9OIVr^LEny4Jq|4TxEpd~QOdkj%f)hioI+l)B6=b|s+-T|;fw&5tNGAl#3!w67Il0_9|t)nBY4^gpEE`=a_;up*KfvZUjFD0=UfFMe*#dvo#Y&}XNX?IN99fXT@;-<l80GiDJ46yTl2%=i;|83j053qoJ|uw+9Gfi?ne=Q1>+{M1b52t;ku00NFwt|F6L7OO1eZ+QJLizuzf#QEL(;CyM!G__NQzfA|;T??HU^Jp6jmD5aHh7+vtNFmUsDguAkx+LXaePj=t^bHIP<-CRO>uuf!A)!|t90AzJ<dLK@%WYd~AH&6dZh)j7jTNz;%G9@PWVpHN;{G7o5jTdRc-VG#ZWjq0Q982~ny)8HFMn=eFAXmi^0ruGf*o91*UXVgYKVh31(&}?7%?2sDDlv|moJ!~+E5M^+BXx|z=Nkv7eA4=3rqO`U2#ybHm0bLoi|HmwkX7Pjo+>pATLZW^KggP7t&sp6UH4s?E>h0~Qp@URYFmHe0p_m>Pw|)CCLpI#Yhf#W*9!dQ+<bb#ky1he?9QK<4$J1S?az(g+BY32HuG(GBfCKSHE-ECkop~AM^vct~NnbZ9^e`Ev6{pf<nQh?|Rp&6lo0fB($8t*a<@I1edmh5tsJJB|=y}pKxf*vv;E4>F8un;Rw4kX#CqD|)Ig*G=b)*1BE~)6+j}+@Eq^O%D&!pZ!(!7>glwPxGArFe?=ywNIw9hG8C!*Ov(Z{StN3KPLDF-TaLw#q&!^w1xv59Gkt+j&gWzSMz=v$~--S3G)M6@zksP^KY>aTHsN%%_Q*AUEn>yeFLIwtKnB|Tjp$~tnxxr!r6!p;7QwVcNqNfXQZM(?@B<jRgtx*(&ZC|U9wVUp9EGQ(buD55vTC8arqlIuORlr5#$sJ|WIE(3vil^?*uGJ2FSFIGJYB3vuDK3Xn|epykA3B9przye_s<BL#Rg%O?xP~zO-_d-&mOCmhCZQl}NM_GNqF>5fT;}faVFhR%EZY5(TJ%OYKoa2*Xv9;S3=5NY0x{$$;Q5ws|pi&H$|IHQ-KO?@=I?$x|Nu>|-yLVO#e<P0hwO@2Z#(6^>b4y!!#nVg0+k#n*H?5h364V_DNF@V@EMOUwwF5ifj`b6Z)+a7?lGvg&4o@UN*YKdCJpw$@LT7sQxH+7mHlmcO>an=&$*~^!%CVo^dClohNN%#kT!&|Q7Q6aSpdqHz$(w(FZgWW;4yv<DWo}lIMQl5OaB^k5o5xTQ!0b~9O$Gznru-*pB&xF495PNxGN)IskhX7Vs)iKLi)A|)#CL5g)sCfELPT_}sjZ?3)(7DPLtE=QCJ!>orTtFP<UWlqkX_~`FJeh~lj$96IyO5IkgJLs7z)Eflw&T4y{4V&S0)LSZsenpnPiSQ*v`3n6Cm&#!6XJ8rT`;qP-JCDJ^>wNlOUT<DhG<{RjkU3?!mEQEuoT1m!$~%&(Xgt&&IlqLjpC>ay$z;JvcJAJ*IMyEwP`KE|UvqE>vPsk2}yi6D)3|$Uqk$`l(Q9WEH_+wXvO~*z;pDv+(myS?AP&*>=-6UXuPxJPjk3+gU&+!vcp(LJ&V6pAL>UeBpDOOssjTJX=)`!svoJTr?RzC0uAk0(Yw!5grpT5i1?f?jAzlM&S(z{6sf~9VBKoR8U&tF-l`bR`=Q9+^cHnQuKNg!qflnw(~!FUrtu94r)nPy@uz30^0Zejn87f^fN(vwc;0GpTHKTUDfkZa@M-LbhlMg*@<7$xsa>{sV~9O0q9inv67zb)UZrmFfjIu<)^s|5~f4VXBSz^?bQ>9bMXqGON#bNESLeh++HJW;5quAJob)`^ku^?m)W+$u5m4|+STxlM2D=ZjkVCdhAPxXaCU+^G78h0LC7vPjWVFVF2OHajpt{-Fx7_hG9W)tg)5V7fU_13k?EXLTc|Z80OWo5yneH)6B3~8yn%rNs|9C?I>O|93W8<fJ53Gjxw(1{*~a5qhhnj^`V>)bU}?OQg0=(k{P65a3}m8g=4+n*dkvKH*&>_xFS)ZhG6&WEqvg;f;3D}v2cccc)z%jY0XLmF_1+<<@W12}E@+_baoCVXEgoQwvMNBbB~-*==#j{Cyf!w=dSy^w#K34~(r{T0Jm`jCyu55J?N&>Mo5X3Z{vn1kr-`ZPtcz8(jlh9%SsyUxAl*-O=5LKVZAg(-L58Wj6EL+(x**#jfE?T%5y@jgrMRPn6kCvn)}ov&l9xwGnFVyu{5@e@U<#u)!ns;NlSkYk9E^3j^!l_&o!ww}9w{j{VQHB$R#A`wH;4loUm)(#|0kZSREXO@A8CV304`Ns`}vmh){6u7keXKBG-yuN!vuhGKL-E6V#}#pcSlhY2hTWqr$$13xqL2Osi3txyr;tsXU<!Fj*e(m`$EMRD*aK}9t>JgF<3s(zNp^Qec7JkF6KNo^(3Rn5>$#W@^0)z52AF9De;pyTL8SGU=O8fMCtKY3)7{B8gGcaHI&LgG{FeS2sTy;Eb?m>NMZ0e{I~th2)2$m&3=faTTw$k>orzg$+lRx1{%!v3yoYnh>f29mB+0~4mbSohgUjE5<#D93z8u=eW8mC2Vq3*`s!BHbRuA!{c7@zz4pFS4o;TMBo#>BcAmzyR?@~c^Kgo40Jt8fOo=E#1Hp@8CkB9_j#qUVJ|SIgbfa_g80NOZ<Hierrq?@Lb6Y=U+XNI(=;>zS^J;h)T4E)`FG!46P(Jvr&m`|9tm=%Z&5;|uWi_6V=plstGbx4j=P=~raUQp*?~*!MUG0ARB_p*WQ4Z~Z(xr0zU+LRkR-`vl$OiOds?2H-j=qSXCe=~1d1(cKQ^$a~`Fc;gxsZd*|Bi<}A6%%VFWNy;@Jz7#TuDSuW0o+eeK*w}81jx{J9|u^re=oal_j4qU^vnP${7N#$U)?yhe9F6tb6S}nt4Z#Ct-|miW4m{0*Xg1VjlEqWwc79pH}ZBOCr~|um&p{gF7H&aB|3X;ZQ?E`MKm~-cEL*LLni{6eO+_vyf)o*5p5dENRkRXiy*vOtDzvj<Oq?tuWfc(SI+wN36InF|Rmbh<x{E#kCmJQqIbyhjyB5wKn-TNt`ng{HI3jLRq4YD<+Fj{D!l#tbZZU$ZP&4v$gC&ZzzgHJ1ZHFwJDVzOzV!IK!G?n;gASc%^0@gjE5IF4{H|pa?7v@LDR|jiu^w+Ca>BJnS^Pe$wY59i7$il0BJVnbJRd7PR9o3hbaBLng>oczDV%x0l7e;xwc=`S>)8qMFj@D2glJ_eTQ;>{<Yj>78oinL_M^0yLjljN5uxs1>!VK=25xoS0axelL&K4k9IjI<Z&nu?QMUhifJp_F)jov@0`oDH5I^GYu(|5dsN#ebgs>E^qv)l4V|=QTOv}dK9gIk^P#r}E2xWZMQs8O4uCZ>9=F8(bxH3L@`+@>C<|_&!-fQA1`+TKFUhQH@b*SOnu(hDQ6x{RbxNi_c3({G;uY)hWK-Sop|BK_)!tNsv!D)iciFaYaDHuMiHBJFa?*J`&n#+;bW#(cPxh^X!vxMiFKVfy*RB+DdaDWHcE-0!LaEPptcoY+8MbG&wRE<gwK|T6)beAzmqbH&9v7w6E@%;Pj6<pfGHKn4LD}n>0qk;KPw|k(3w9sB?#Ux`dBA4?+Eq6`L0*P^E7f%ByOSK1Q8EwGbWgLki)WqBpv^1^`1(BV|3!QcQ=zI31=|PVSi~b-IUci)k!n3xdpyrt;M6leNxh|(SFsykHT^HWvDJCbo`!vev9%}{ZC!LPL~|40G%v-Xlbig~)`$!})boKsN~@>=GRk8L0gzKN1M$R$?dk^vNdp^Y->?%lP0J@JH+rE!6U*1m<ovPUS`C>J4xH9u?Dd=~q)_WB0Py}!ND~1^r|C+7oc_fvrjz6Js@8JV6=zzDuTfZCPV4L$Dl48kL{5fvt5oa6sIhT#R7(sT3(qOi8!HbSwYpby1Ic{kBE%7|by~Wmq@c|a(N@@(THT#KW0Hdf<1=6II|L$dWad1vB>C(H$tDIG$ljM|3xUvRsi_}?|096GkEu5hWtN)KL!8g1IE<@8|2FglO#P?@O|HN^sKi%ulxa1}Q>ymKIZq_HaP{R%aLgu2MHfl$Kc`{u&Vr2|l~a&6p<%JMw+s|1y<42hV))-Y7D#!DNqjmDx}aw?=&B4B?Ue_BVVwc#KV<vx>7PJ%coZXj;;%JK-4kt?5!%+NjhPt?4$um`DcUuOQo<BC_a?XMzwpD@V|GogiH_0hNOzrbqZb3V+$Qzo0Nw<+z`k`$*hwy70Zg4XaYwokon7mZ08xzmz)C4v6yYE-Us0N$A!6sr`EZx=|0qXTiY3HwNLb_z?LXV2K^|VUth$|GRJc=>rxxT-LG8fr?D3#Tdd0<?zaQQET)B0eAe%EWoCNKHC!16SIr`Y2`qGp^%rsOcbfR%RGY;m-rkebsWz9nO#~4jtNoFEViT*f>OdRVkj5s3;bmG=<kIV>MM-+chLDvEn9L=q0iBXO{W`-ZENi>kpnTnyYAXd;{G4wH6427B#_L9P4);b=C(|9r;2&B2#2qYQo!9EPnV=*6xG*J#)1-;EnXlsm+{QvXi`7{-PUf4o<d%k(a*#foeS?`kx*dX2`s}VNGTLM#_m?nk`MuFr6)=<>U^fk?chh6Wu46qtW{Q)ep;u%qVOYOlnV_+AzlSoFmG=>onN%S!Q<_v<-8ekrK#B0{#%X~*)4_KIj9o2NoPidliQ!%1&7F;P?s9hJ{>_#TO9E$FE+_9PqLym7zFc9@Ptx9`JmNybLS{n<QIoGX!{%=wtgv|p503mk&20a_&0Dx15rZ^wd#TUKh%!ROIb2F9&V*|p-l7W(v&Y>E{S#rvGkKxB#azxT2;v<LWr$*;VL`!OvU@_Hi_RD-_raNomq<+9xl%J?R(l%Y_hVh!0&%dBEgMzq{54l-<(N+lN6h{(p0SOYLK>c+|0iK7Rgb{vzbzv%tCo|hgWg&){?VJ&6!s4-QQ3l1R8_IZEJ^uja%o@#8QpOc1npPC<t4Wq(i_QL0!|hm!?Sh>hf-k01n9F$&S96yoNSe-kLuBk$zK|hd4ou?5vDcI6zlBpM4;BC$$B!?jNUVbJh#uO(Xb9}s4LeylLJ|I*qRS(1^d0UmW^NKIOt1mqv1Y2NRWfE`5-Q?%c$%#|tnxq$Z6?7bxpOnhACpYraOjjgy}B-DJh&H6#L)X=l&f)wN~9$nz<92bj$~n!%4;({UWS2b3uP#hznn*f(*?xO<U+$1`ko;BCo}Gy$t9fL08Eb2<qpckeomt-#MQk>JOEDUNXV<aF|`c<&n?$bOUqAFtS&pQ+g+noS5f~M4<-*7P|y2spu)&~5#&1Y#qJ4ksuDEU9yT(2qKmX=m9C~_Z(nduY->c`un4jS0b+)6T1k!3a-QmSE_)J-vFOV?eempI`F*);DxGdsCRz-L*KWl%2-!H;Q0sD~Xo9caEn<jbhXte|x53&W-5j2fLPJTfJ_y2fD0Q#Hl0Y088ALXVxfH})ys$94R<S{4-qSUm%bZ2_)39}T2MIKEw|Ej`*OQmHaC<?eR~7Fztr<+VCj`jiMfORfiHQu$<mp*i8OPze9SUm?4MDr#@rdh<yz+S%c1{T`*NaeMwl`mtP*NP^peEy7sYh#TZim*vSQ=RPFS!<|Jf(O!jfmaCLf^zL<k~lJude-QT-uu>8V%#!=VSW?4_c9cv}L+#;3Z-b#4w@*bTCEhlxA%lhc}gtCRo{)Z|H;Kx51yc1N-PCMRll@4j3Z0M_{DpKFWF{z^^O~^DR4cdpD79S@V2->E){-i%1udOwO1V4&BFa$_~T<c>^tm|FboTq@F`=L@r<D`VE6X|2&yxqvz!h3fs0sl$Id5EQ#OM(|o>scvpzOe%f+zq#{Uxmh`3H*V1xez%oIf+6QCXae<8vS@FXZN4)D1w<85m5FWUxyT$|$za*<LO^K7xkwl%9kPm9i#LFStBW;gVs;Q~}`_3<n^<NgPQY#{gO29$&`pp{*%2M?}M+4K(bav-JgJ6n_2rzgyRk$Bp0HUAeM!KE@*ws1nPM<W`+0eq^n(q{&aN$!TFYn}UY%lpJkfhAZj(jaxCjK<;01uAx)7}D68EALdSTsbo%gwIFS`F(z4CcAf4I(11!B{IE7!&Yu0(pj$nStlKL36h56w)Ed%<4toun^~1<b5w^NL3F*l3_|fGl0)J1f6ftX;5D<YS2HS@2}yfqY6mdB&=`xwtP3*znE=qWT+Dhj$U<tTz=iW*85qMeKf~rwu)r^q%56Zb(}6((uGfXsaOLY{Rw}9?D>yivm5Z<o4yFRt!lU7rPZSb;GwtatxzQMK(1f`eynQX6g@!HALy3`W?0W3Sph&Q{SVrGNJ<vz-wDp%^LuOD?|YTJYs5F5oB{eTT59)ih2HOWqFG~;D8AmEc+jaKxE6~foO9o>hLFPS8zT6%su8nQK+=g3&XKq~e-Y;K>EQM!P_v6!B@X$(elJ)%_Wb)T1cq4S^x)*@cG6+V$*5r=GbMH}7XllV()rdTJFm@O{IvJFykFKCjCD!m(5a$08)8E1UZKe}jjs~(r?!Ybu9T<B0-ygvhxV*y(a4y+o*IDakd%akM3}UOtat4i8H#TpI!RclI|o}quOan{z?>CZS!1@LA`+rLp%AXWc&b0fqhq!fU;^~mU>HIq(wi0)8k&|e=18p1f5P&)sb^6F0%1-s-@;-G7HO{@^rmQjOSRxI&GKFGN3etfI&N^x&K7QuM+1rY={p`ZlRlwrAoMLn0X-19L<I%Sj%Mma+8gl*s&=wJ1dl2e<JeY^@E(^6SX{8pz*cRp%B%~KxcN0+UIYkqlOCg4$Md_*c=`J_m(P3v3YJ%dg0#i28{jDho`vZIA)3*8^5G;f@gy7Lp<tvfC#_?fB`Y!?d^9G_=BJPn4jO2*VT_Xf?E6^x8Hf((4ifP-2Gie56>ekDfVStUgwdKap8y~*Dn9*bea)1BF)n^af)3be`I9#n$!KXuN3YeYInO(4bk=~h5bt{w;;`IUB=R;Le*H(ajWA6A9AW*TRB0j2zayJK47;1ZGMA??sy-m2uFk3*WCU7Z;uQ+=HNM~w=N-CXP=z)1015P~LYveopb=aoth5T0{1MlCUYc`|XouyQbr6UY<uP&@qy!*06rnE=6DI$|%`tM#SPD%|$yT~o*c0fM<rmY@F{im!)rbq(oR{()8pQYVv5Ro*ZS%a>vx>nhW8KExw192!M~P784#KMDqlOks7TRZEZG{KsiVOf8$*l<4Z~;eC7>*Pj#L`7FW@2i*^u?rI+wgIQg!@`(?!mnu0n-rL`+#zBkrQ?-FYq6T4c`!NO!X$S4ML`bGE*(?DHys3fig)Iq)J$KH1&<`ko#M~xBO0!YJw{cF>F~5qBu$V8>g*Edd^+lzTm$%vE`~wp6VI8!b&Ay-!c#?H6lyBU2$3&Y=rlaVyMHKWV+IgY5Ws%{-*S|-0_d?lf1oA3E;*{ZQY$3#r}w3MOqsEK<43z5u8B<l5UV**4u0I6<<eH6n&-mCVPobu8gsx%P6v0%pN(AtivkVjNhXbJ0|MlxVe%&w11d9&r;ImilU&a{usl1?S=)IzK%(Z8VD(4ZpIv&109ZZ-(cx{L$PPear1$rGJ;OJ9<)S?Y>E;swNT2qK*;4AS+q1-7uK0Xa=mW3Q!#XBTFQZ9PIiMA`2WeBsjIGC5r?cNOX?6s(i`Yee*@(yw*~a}R(SXGSkgj(HFefS7LNv~&rY@SQX#ZtxN<o!q()c(A4}yy@IeQQ+Vet4j$2}|#iDHAZ5$a}%BcIpUih!l(rs@#j69rOLMTiA6ud_<MjC@fW7#Hcydq=CXaMquJ#%tL9P}7RSa_KZtATR$SL`ROh%B@6sxcVl!c~%c;(@Y?Tk>9R)!_r>{K69J4grRM2h^)aAtFrT$gOQ?cQ<nZRws3yy3z6%tQYKdw@JfeqzFhH5f$P%CJbDMnY2*UtzYROyF<Teff>|h8L6eVxtm<NOmya=M47t9_YoA28%rBHBP{~o$iT9uC_kw={tZjW{a0pyHWGvllw@=_>+XsbI*N}psGW;yonP~=*~cXOEHOsq!l$jTD-E4zsG-k+6A|$R8jL3n4XXUv`)k2s_wjWk{JAd&Oi!=12r|q2UkL{)0uQ@>P390%V512l6pK6T4RyEM>`OqO4EbaOBBDVRbow7orn9of?7GUPkpUDH$3rVwdZCUG=Lkn1>pk7dve}QTZF<_-a<jI0f`Sn7!GCGt^MeY_Fz7#G%L~aDajcLRgi3%f8D|`=Q(v-%>8Obj0{h*oqZH>iE0BE)v+msPR8VeTrtjX{71>Od5BC~z8if#FyyqL9u^%X1WWkKNYx9jx$(}Yi6x8Q0OPw}!?|wBNoHddq&}rS`a@JMzlrH%F(I3O-KJ&(R@2nm*D8y!pX#j}{4U#oielc1g+x>bsQp9{rCJL`}E5%jse5@4Wu_s?UsPXgf2F5dMo-5j0`AfIZ)Ox@!wa)Obg+sygs@A#Q#<Gax*B=ecW!I|M%J+>U2moR8b#*5^@w5bW{rNk6U0JcMuiG^%l7u8n@6^``CF}C*jGlw~b)3II*ePInXMa>wmSSDhLZ8m7avvF!ZGIrA){<V`5rj`pr1#kj4<x7obqyXrYRPNxb{=3I*w5fyRlUbLgU7L%22Y?{@fj%yucaYG*W{?*lL)xIO9}A?Z_oU8k#Je(MF3E4WSm#sk#!4?Cde&3EoyrAjTFR+eCyiQatp7b4WYwf+QK{CY~k^&<_ey$Ld=3^iuf58YD*pEBd8t`{E*wi@lJBi2u2t@zC*;6FmEixQ$Jd-6warV7;VMPKNm<(I@0i*_;mm!ox$U5q*GdA^K_21mc&PdS0Jr;VJRojxgjvF1a<@A{oqNXfON|J2k%7NkA#3fc1?*_^y25X{?|2=a<fGU;L7gqs)RGzDOdD4jd<l|?*f4wtgc#aCWHt&3M6;^QN$CHc?|oURA4=@-M|Q0C^6vK2r0%UPUCJopoLx*%NZ{5x}o$8W7@OS6Uoq&wssn&V%9gyx&LN1Sj4ZWUEMeURUOOSL7<j`8n{kD9FKXW&bYpN^l(<2@ypT;Vo0#^)*F9F)WzC0Q%LZ&Gu8u^ujS{sxMVp81uaFKg+4SY{(DlJnt^r$!&?a5EuwU8rRI}RJ+n`rDSXMkolmXL<@=TLQy!U-cERPLRuVHA(k(fhq8M$y+Zua4iO8LdM*b8RfO-SjK&h4&r-#KOI{9>NNH;y=j-RJ+&*w($wm7qqU{qSL**7|AmA%&xQk>MprbRsk(ak$PpAQb#A6!`#+{U5^Q|?YEguE#L4-rE>E+>vWPi+M%ekkOY06d7VBp-WYF>MWbpb-Y`wHz2a=Pt%KV9g8c^ylp5ve~ejbdS-Ie+|I*c)Eo;`W;V~+F0;-R=*FrkYNF!1Ajo2f-JsMS*+10^&ml9f+|2rJ%(5cLQQXGS$2p8+l|pxH$>fSa<}u1Sg4k)gmxl@0jJ|KxM5Dzd<E4<38mJdS!QPw3)^W)4K750vyh3s;slQ(JA$J*A43m_l~z;c5O^M=s{<LKY}VNZk6$wxXt*<d2;UGvhWrpa@^hmESqXMkeXJ1Uj?mPEdsMqI3naPOsOSTaMN0ULy#{HCk+m<QL1JkR6pqYf^k97q=fA?n9rev_TT=&Qw3j>4uwL8shg&rqQxXxFqFor6vBH%ShI`FyW1X`l1Fq0KBihmf9mdG6BhQxEU=<-Oqccuxx?bSHJpsO^$2(}_M2>NF#XWo+^R{xpu?7O$UPsq$lGV$p+C{4A?DYB!2{e^qsy0nq&kannGtm6O4&yTFFl!Yfs%8<w(*zgM%vf8y1QGB=X_^Zw8#@8IUA;j1?{xvk_6O{EGY*@I+3mi?B-5??I|^E$<Q1Dm)wIHV18$IMo|7^wL+M29g%1jHBH4dQsqY%!WpYHJa0e*$yWP(1QLBjBZhn#3CmatU<*zVn2p}<n6Q`3FEut}3r2XbhHQ4nUsG)vFKm3Sf)~lx^wc*o-Ja-XifG;+Yf?ySci#VZ1njyavSqHm?Cx^%sxb!X``icR+TdcA)9KF^dOvLA27vZw7)*q162R#uAyAA^ZT6{raE>Qn<HS^crCco`S^DP%97nrqt;2|M6g}J9V|Hqt2{$<hf2ActHtkAxpwjA!?fV>AgVDCtLfHs~d7&5IoJl@IKP;O71x-+~939tkbzpuDk*A>JselpIes1qI^>WxKy>bPzBAi~LV{q(iR;SfZ`D_*d0T>Eu$Ml1S<o118zkqh`#g5wtX%#2AyS$U9P(oqh$<h>~8eHBAZkndM_;QrmAF>uVSf1xUUXOu=&Eh~WwvV1@w2zlWl6IZ<O-sH6w6})#|Av%--_J^6IX2YNhw=wFYyO%?yJyDG-gey?)i3ihpyZL1@pPW}^7y#J?kpA%^gs(dc&+dR!1CsJw6de>fQ%atU@Z<2?gohyc%>th^KW5X`xlAZ-pC+Zs6Njp)7~l<@>yfHJ8jc=<o0(;HBnUd)Y5aawOho{Gl$DWz@w(_kv>#HMpD4@m+s(Q}j!^mWn1Kd@y;8NF3{frG(7LW5Pbv$M^iyq)%3&#Kj)4OFBQIL+!H!DwWQ9pqsEpn*POUuGf#>|u8+7G{IC~~iEVxP#nFxpyg07zGvGq9nD$vJU2}hQzq&x#%W#00;f*L<;OxF7kUjpB)jjm_-O1@vA&|S=0M>q}X35;SoKF_WJ7?>v!gcCjqi!&opyuXRQjdna>1H%{^Oph~Svzp<N@DSgC#?VonD5x45+~P~K{jJpP5B*=aaN}j&#OgL|=t0)_X!i;D9__~VD%kv-ceJ=eS$_SSZ8BP!oB+x%9I7>SWW2s&Mv)S0F=bN1m*vm?d`g*gm3xW+_wPlR|1?=0C8XCbRNKk#kc5~VxQ2nJdI?MkFvuuLx>Etljm-#H`?Xu-K=mcT;|%v`1`}L*F(|jcje=a#ST5aeU17q9D6qwGny-P^(3&I@)QT4kqH{sBfkH4A@odkEGB6QD>6yL=OW6@_O}AxmsfrI*d1?b}7YSkAUFiECJ}QQ2wB@`1Hf2t76;HI8!t)$_9Dyix1mQ3@g;{AWW_e{f;ew`#j}xqJuUZGana%16iY>8f>>~?tY5c&Okj-$DPX`_!s$xaqcNK%2p?3mxz;Xwb(>!y>HTAel;i~kUU10;eAFr4P?RnO6id-6UUX=L{cc=KB{94oFKB_Ri*Q$VvfvKKkP(YaNH(c~Wt9}xH7Vmh94eeNU?hX=Jzd(hJ<If<@#N~1G9u2MIahgmmYY4;MLMtwbEL}L&cQ?j=MzvSe`(sh%Z*V0OG=GPtDhxK97+_JgB?VUD_o7P=al;Y7C=Onsji$xk5e$0K64a;q#|VF_13$9|h1Cw2o>tUpEHy-o2K=KoEL-&1h`Ds4ecjmaIAh#E5_M=|a<DEPY&~l_%EA*&QDXD02PVxpP-Edh$5VI;!TP99vYMSJE)iC4!)xDvM_E0NhFse9WT!E}8?9SwEHI8nHyZe80OF;mo_(}V2e%rdXFRlRkwM&I{iUGb6O^WqzaHkG0pi}}UZPClZy>sN{BmM3R<4fQOAEtdHtPeXPLjZK@p2OKWB^Bd+A&Yqd*|b7WQ2rj$XLh74r$6z=d{k&PT>S^2vNK>@3~?8z*IvaC}9N%TU$F892sW53!JW|oj~Y$pBEBqJP6eP1EYN3n1**!)T!C;n5Re(t8@HUwBBvGdq^q!`n@7;;=$C|iwi3&8u^_%+mK<twDhx@)06*c##NAREav)HnIG1XwI{8{QspV7CETwzr}SzT5$Gpkzbtb&84lyl<JgwmXxn3m_HsgZ#{OEbOk#D08@ff8z`PK8b;gqP{cSE7v`rATc#U8^6VHuQioL-{kSM05m`R=m#QG?YF@+D_4d{ytHELo;-$r(K_D0wVuoRO)Sb=0fJ`TQaNL7YfKwmDT5#u+R@O)WErG*k)QE>{RY2CI!7byrnt|NXZoKx3Lm5VwO^TY_OOg)XoURQ=1%b0NzOG^(hS%wrEl-+GyfgvvA0eSy%hC9*9_QT_=QUWL&d5o>{`GZ_3lO>GD3~2DeZL^1(h)LfameyfHgBy)2>Nuz{t3yD%1ESAds~%FN+k6hWG?PE)g^8xu_Q97V9F3KQ{HV7D`cJa>?_l%f)LFJ~#MlWSB4Qh5@h<04W-2H2XHsi{Ld}`oGOojkUlw4@XPrGCCD=jK*Cb+Hjr=SmkK?J9K>JNJWuOgE%d6{uKsRY!NIY!{EtxIGbQAMS>~zJ0x1I;XTr`P5RZGhXC;5>`=pe@%nmeH$?GtKo{RVlRw949rEC*Gc-@<}{0u}7dSEK%oYc+9ULpWccqnG`H8TO1Opj3H6@QwFsQjHI2K&g#Mw+_D%M&3vGydD{%`g3v+ZN}<6^+7KWTKai+U5WURfU~P9hRjD;A-*Kpj)_MGjS0)bp-wJ1+&#`uqEg(!(AFNb?l~XtJ<q24UUuCjlwRQNAMP`55C=z8-)P-pw9*x_&XYk$p*|GhGb+xD{SP`u84i-f3|%u23oZwLMd3A4=U>O95Rjj9s=9ubi!jqOWzW}!m2&GVm{X;-Jvy*+3r@DDKs1Dn6<_+AiV$$e7FpTs=8}SYh?iD<>5xW#|03oFcF&}e(oV}0K{niO6~`wh9ZRwNb8|AUN{%8BMN&^a%R~Aa2JI3bkf)GKKrTjN#nC{*$&N*`);F}M>D<eObO4QJD7Ekmqw+kXLns*e<Doi!f-N?eKSr{%_4mCiW<HfR{n*f9K984yR9`IExB>B=HDx@;Ap+Be;UIS8u!gt2)SrXqehCsz$`}66oC(2uRK$zKbCYOa=q0S6JQC^J|53#Y7svbbe*C|z4I$!EOq8hoA7uFgYsjMiI}KS}aWe~m#Pw3ZpCvJ~4CVh0Rz{<uV$Kj`^98_U-<l5+%pEK@g^sN7j>_#q;xfT9*f(6<$P?<i2+v+IhJ@W;|C*RwXu(b#6n{b&1a6dO5bxs0bdtdb!B#Ygwse69J0CtZ3!e@@+JC=Dn{wulhG0z5De*%eBNh}Q(l=eCp?NH3k=;S*vvH?Pv|<SMD?4|by6CyC*@!*;F7gP><%fbDY74a-KFxp2kl@0xtcv(B<Y~HdAnrP1h`&C#Hg=2r1Pj4kz3+~tz8;Cg8`o*<nDB_*e-@wGOvfSak2=Y80)MfMMc|$&Pmu$X{5N_GY#|-+W()A>i45<O+!Bllk3)m3krMr5U;(v<v%&*loQP|>0`E4z?zj1DYmzxJtet^8o@f?yZlnqHgMMCgk>u6t?b4s^4BJGgqkM`C(hL*nHxAAfX7mJn!?W@0=sGj8JR3Gbv=mMg`E#tL*8&@FVl9$$+E7Awu-d)i(VA0m8*#jKhMR{s*;|&U^N^D==WW5JffzU-?9RKRKYk71Qn}V>Sx2}_d<P&SCFRicydV~fDpIl3Ezpeq_i?pM)mlxd=y`mF8bwYj+zrBcem@$+eCKfSU4$05%h9Di@;xuaNr`>_A%q0FaBIXACB)Vu;PjR+PthECY*RwNaNPeT0#=VPo(Jyaqc}6`O~qjoeatAF^65!txzeJ{(MZ~~=;;%xpxIUyx*pBxLMEaq)oWr}sA?slBJ@0=0;4HQf44AOJ&=pUM6O8x?3^}h)8Qj>#DkNUNIgv2d%B+ad()P1XNZl}Y4c0W6BcK)8d+_s670&uM`W|CcoT-l`L))!RU0t1aeJFbMOklJ7{{QJl08as7JD@DfRVD)o)BpGGeB(+byQqE=_IU%5QO>(yidf0Z#;tA52ficx8)Mg6CjY{mFFc8qL$OUT+0Us`@IAxb;kVP1QsT^QPi0wf6FataR^LQ(Buzr%QrE(kx)CIV6%S+i#htpx#)vI@lGn`o`L#P<lL9S8j&H@WZ);pN1}XJ4S}!DDL14}^xX}LJjm$B64eP@5ser9NTdztV+8tFdL9wMsxh1C`nWgF6e$qy9AC0;Sl5)~a{n-Eja52}bt2}DXF|ZE8IX2{kXr?;$I(%rXo^C*#xNycGYuX6Za+-+xiJCHIbaAzdUQq)Ksn6Eq{7|PxZrS3%qOb{^!@DPLPKbuCS>2Id=?8;ER-VbU-KW_FjYj-j|>GyetAc1^zu3?+IbYs)}#+`7>z7weLm#gmm+60xob!g01?5Rn$=?hbmUxyF!fOq@+n7pv5UXD5D7;<5b<eHjyY}nYh&@v6P^yBsUo1AHh};FJP8fG{VitSWAoHVFJk#O(QwlhTxL$+=jddXo|f=t3}o%ZRHlvOCP{RG8w{!!#*fEeXO3gf87}U4krX%nn5!y*KU$~xSu?4baLpL6ZWXUD7&Y9bYZ-d+B59qcb36}{XE{}eS7-oeEc{{y6<YR7kH5sOn0}=B2DhsvOwD?&^o&_us(b6!Fm4Jui6A*IdA#aZOGrd56p6(8ys1$gU$TDQ9av<5t;kTzFRykVl`}<jzH1=OWx3=BL=3(Rf4*@>7rwk}2r8Sw$<5ZX?X?jJSgSMcf*3*xSapK}Dy{-ot|N9OAHvc!lvDDZjE<&$Dct1g&9k`baF=Q2_$mbhmP=}$<Qdb6BIsN7$8YG!+B3qeP4s6H3kl589g`Mo(~B(H8bjtItPmd}1%PDs?SqBe6{Lmp_w!MD4ZuL-QFefX;G$>E;Pne`2AcyhEH%E|CrIP6XKox9ktr6Ud`@&a47~uBFWSqn1g&yJ8evI!8^D+?c}2KT9V?3(eD{@VJgw@u!#}i~U2xhX3t~NOzxwRpq*cI6OD9u5wDfxf<Dk9r!WGKNxly{fuvSv^gDHO#Oylqk4eaD5){f?k7rQ}L2_lX9zI1f@ma$bmD?*;P^fv0!iGd9fc;Fm)YIi~!51PrUs#whmK9%?x@q9i(O~r9=0^<72_kluiO1awCV(y_RY$*-T7CS^gsL96guzN}IHTNuGt8H}y44^p+M^TwJ@$HyDHiLt)K=fyQY6#C`<$yu{JwRMz;dL>D`{%ff7yDPmCfAUF#b&bQhSroE1KCdQ3n`PsG$H)E<IdbOxy*7y3UiW}2m{2ko8sg|jZ15>4hrhQ!Nfef>4Iqx5Il^*tZaB0*@S+r+T*=Ax`giXX7m$~%JN#1cw)-*8h0yZ*5a7(DV8pd8h<6v62HMOy6l6P9XG=!C{eZAjOz#X@_R3Jo`fdE9Bzw}7fI1;VG^$BPjJ<*Qct%vczojS;z)SW`;PHp(xs<;u+jy%;LRCxF6X)2k+{BNr+>uSpqrDzpe6pSG}7YXUueGYxck`k37Wnt_`@8rp`&1`-uqM0tTHL?k@xw)*Yd{DxPa<`GY0A)yc~rVP@qe^2f9Nv0#0S3MGB@^&<e3Y{j_iaj0b*_EH{4m%P=GD@5pN*R`=YLa*(#ZxM!oj4@!Np14+yr;oZ=P$;_L&M7|{Mm4eBJZd_<4_ic8%`HHz#O;2ke|C_ao9aEDQ=Ec-Bs>go~^BC85^1^9Ar>6uAoxUU34vq`|KtsskYJ&(vAt{MB<>^CkUABj*x&P_rB2eApe-2mk#?O(CGw+drIM=ZbDFPR7)(QrOzPt4;1r8PzDB<8m1Ov?Y%1uo#6(yxZj*Gdq2cZ<YV+l0!x2d`^mkf<GMOXkL7LmLI(s|b+K?ucBJBuy3oJ+TDMS53cehpUb2o*<7k=2;REOVPnH#LEQG|>R8dc!V4WaQ@6di|V;riDT=+ibu{DXs$2r3gXcjF-s3V3w20yb`VgGf8g3?av0kk`D%V*!sP8qi{_>#)>XtH?%aO#$1fK9b63Dfc4cSN0FDL<2ZZ8-#O(X&zWob31GTm$C{=HGK3rs?CVhI4s*6$%Cymm-kUbAFJBV@^us0^K>Nqjf!iSfVZ_Z;1k_hPstVnPr}rJfOa?tSsu6thA`Y{Vm)<8s8Kx>+Fm7T>^Br%Q$6LWQ>ad}$IKD)odu4+&Dqa@R4C)ks0gHIem|dsAh(FBo66KE+YDAIkCXyUXVLNvlS1Y9I<dCc%g-waJ`po^t%OJR)945uZ7DbMf`b_+h_^-36@&mRb)6AigneY%I8?pd57u$u*`{-BIm5W6CB}iF=J!#)Jf;#N`#g!};AJtwpoa`pn!q>p;06wdzo@(0Gie;z1!4_slP@Kj^0erPb;Yk-iFh~(3+}ov=M#4+nE1c4rKK)$Y<>7&{YKIOLX5#sTR{B}IsyMrg*!h)q+gw#amvE<bvhJr^H$>RGXNXQ08ds~wMW6_%MY{>tFbv~~rc8OWb;%_jvfH!VqLR4K^)^<P#Oe_vOA<(%thcm*n~h4CckPfQYO92y@v6ndn0}_pm>%n1PuW(NBpaUVF1m<+#*NF9u)=E<p0}U|QI}D$NYh_sNtjngIGr}KPBi|5@E)-g!4Qx*PGr_7@$JL1wtNIYzk6mC@XR}Rbst{1V7MoifgKx)NrExmPu=s}DVLI@?k5IQ*BNVSaQl$!-_VPPdMV_R{$0zK&-Tp0j8p>j6HjHdt1~M5KVy<1^y83SNo&CIUfSC-n$Z@Qo}H8r6Bwj)%OvNw0v!}+wy2uta;mHN1FSPTwD2w7Exfv4ic8t31=e2@pNNvNf9mp(8W{2R6s3cp6<|B!bqpob3t~2C@v^h-kf^MHIc5@{y#4m%WwN>YWqt~ve-C7y+@O{(A<FK*V6H-Vh5IDMkmolWGOVXWWPd?rGKCV3?MkcvCj~@tmou`ntHJbYlEL(GFj(@m3>;-4r>Wp(YYp(976RwhdlHEO>dKqTZc8mq0<2j`s13gLmzCv+zjt1mtiD;?1heS~LXPE@MMEIW8GZy&9&|9~2lAwI-X`pmbUj~QH%SY%$_`uVp^29W4DI(r5ZiF<HwL9Ms?)+A+P5Kxgwz!}nvm90Z|6$|y`LuZL(eFgja$%R7*qV*nKGW6-QnjLkKGB2wqOk7+{{EeFG9R5r7^Zf&~MHrh(O;lH58aN2(*J96@2dInk`<LYlKwEvfc+i7WKPm*cNniIr@RU9B5rU;`ql!>36o8Eq2+g$E}pbt9{Ra-`>mXx@ltanKu`tWa`vFpK~?|nU~L{@|(jV6+DHMa_ML`!c^eE9q)qh{hrI7tJ)D4vNm1!{HN2M=>pVk;|g=HizLi+N$!m86G9OognRi0xrH&CLuK1sVaYijZse*A<)UweT}LbfKGOAK+VgLL@W(eMpz9A5TnrV&#rSAl>J*!ijmk2lmQFo%SbGI#v3>@CTP7iY2M^}DeBfbzZm6n}Gnc>kh&52%vl~^=%+Fb$2JRp$1z|HKo9e6c$;{T01$)qtUK{>VBDtL$@YR08$Be%%x;2?*3ZZ+lPGKJjGMP+B>T;p^8k$=ITwhwRF(<}m!dPh9M^AIoj86(Ct_TVYxLa^6JvqN)T%LfY$W~dcCUkD~wP2!VhQeMVc3Yy=pwt}<6chCK5J9$HiF7)p&t$f$Q{3yx))AiM#E;}17y^11dq-8p8M}3Sl2;+$@eo=jnakiPU+6niukaNsF7_5j%*sYoN>{JwFHtUcWQM@bf8|7HhLj4YZlz;Mr@li*f0zrOMQ4(!?!wbn=ff*RE6nwumpW-M#g=KsMlk2v25y^Ax>+ZoB~2G0lr6TXcxSMgO6SrL6QcTjJQ}7-cuH)Z(cyd%5#^r?;Gy_&Ag6jfWnd0e5-CV)irLnNClr*fv{4DLAX((%wTginTNz$?s4Y9_EnGeaAb^(rtXgS@n){`0BHo~W!6YW3s%bVSKtqPj{jygGJq$QB^sGytts{)8eiA|8VgLzZ{VQ|YGSHXg4@8uKl24RL7Hl!#=A4MxRT#T58h(6M<TCsI)aaU^++$8yV(x`d((T`SU@qTM3=r}PU>s4u*MeGAO5>a$>yqaa<zi0j!Q5d@cRSl^ZxfIkY8Fv23<rm8!<MZc6G_*^KH=D)i$iz!hr<23ntP4bj8|;Quz3~wtIhsRCi-piAaKl3b{dN~#`vOkJ9u%ROn;4X0h!CVTaOwca=qIoWl5`uKz{)Q4xR%@Sxmi2bRp~`gVUb4G~(peO#g~gp6K*=mwtzJ$+3LY>J_8>`b|g(oD+Tk?FhGXehiPcQkVcA47Cw$tFS%%EMm}4`0X(m)=br1#a1<zD*~4J4yLgD#5vDb)Y}}w4<III<fpA=18Ptse$M(cTE%i|hCl7oBE3R1h0UI&pR8+duVL>D{Zw%w=H?mGrw=A^#amNZmXLAP#h!M;3VEa~RJ`4T#Y>b=yNx-RtAq<j2Pp3EqIH)gX4oj}F!!sL1}sLS_o*eRPn!0_i|8>ku?4fS_e!)USdD-U1Bv(^BN9-B+z@9rpEP0~VBfqQ$BP@3tx&ZUZG_F_T!SxTd;Ub!9m(TyFJ1&Z8_w8qs5GW=pqC-@2!4G`q;wYPG7!V+_Y){{D^(x%IT2=sdAqytxh<^^mcf+LbpOHl$iTf=FaQYjFK-c}%_}%F-j05x3yiE{nz?<)khE%DSImONMmN@PK_1N{kkA4EPse7odJBRzH1%@j;TlW}iG{$rSja;ND#Gz(sxr50MUh@ymx-Dg7F;kqT(~77jZOwIM|1?!yE-CMg$GeH%yyXnm1Wo<VbeI;vlah+&%Am+#1RZqvv91YA>w9nP)=wtCLM=g4(0&%tZ6;<LbY)t{3?pKWx!7Qk$3_3+-M5<5lR}8Lzs2{f&=Su#CF>^%-+#eL0)hOvFpMN__NtPf546cl1ZAX3<uKP)N@MTZ;l1yV74iGQY6c#K-RW_Sjqll4lJs0YSsetfKpfhBy36@c-CTI6Q?ce+g6YqNgDkK9+Eh76M4DQ$&FfuI)v3d!=l!dfoMoBxv0MetUx+Y&E-P;TJ)HAy!2Z_Kr~T)YyWTsh^`*X)RXG|G)f{k&xz%KLVPqN#&!xK|FDyFb587hmKDnJG27Bd^}(!WiqN`ZE5vXHjA(+8@OJ<j<zt>~SQaeB2z8V$f^N5{z$2a3A7t%#v)1_GYp)?a&6W(>dSl3AI9^{j@Q$*5b8DCdQ&h<d{;1CQ@fITEn8<JHN2_}fhj5x8irpdm|9Bm84lNP5oa=!$a(6UBR}aH+Z>o~kzQgTBAvOW05W7%*uo0FmkOid_U(aP2E7B=BnUt|PAjHmKZVXyYBee7pF6b?Lc+Cryp(D>*$kOAlvBX1d7GWn64$0{iU2AYcP1G|mLR`%WRQ?7p%frgm$Rw(~N6GTh{E67!%ZkxERmf4yAYF6EGUzk<8bcFC)Rol$_)!P4W-fP_D?o{B2P3Hwccy)8u=12SeR2i!yendgnl0jY`_Cl&FC<4C$qyZc;mL4DD5AklQj!|D(`lj`%LsIWsW^+RzBLPhG;yrX=c7f&{3PLm$LdI@hf(*tgjMa0DQDYkp5OO6Ax4}6N>%NppLF^XU_~p`gU2ZqMQ%Uv&aQEs93{j`GT&?fWTyf1R-eKC+^1Fywgac!U+MgW!UfoVA*m+mi_-8kAtR?6ocA@Ll_BHFJY+0p%%nLrfZp5vV3(U-Ns<Ay!}wcevk=|C-FgSHe9jT61;$HO7`7P;Dgj)CcmYX>ys>pmK>W;1C`ch#tePb%+X#SWwqKd`T1!Sl<9A$ds7oCai3`iG*3H!*<Q`=qMa6G^1HnYaC*+$oS=mQs$O*LK7YARM`E2E#BsV#f&0ednGmCr4(hjUYXxsV;7G^VATmo!q^aRq{5tV=Ti=9t^!&F(d%}gR}L`~;iDcd?4%UJ7z9bXc#`LSykt*K!Qb2ph$LT4XQoHPef3IQefwf>od7diFgR(nx!@HCfj2KMOpi}t6X6k6?P>I}uA8gW{PCfNW{UFs*h&b26Iilu*bdNzLZRTJ8k%F<&YD2a{pf6<25qi|H|HfoIg`ThuV(t<5jCuG6=$R~tcytsl8ty6|N5T`C}2boC@aqqs&ot8@%Th5ha>k9K3mT*|2l1KZabi`wsktrcJtMefNN?A7lU|hFFSC%yM7tPYE<mY!L<?tu~)MP3+(@qArmQ0>i7_9Px$5WlLs<KW8!Q?3Cbqi4Wv@vu{Wl0wwa1WqfrCoq#{a<Uwf$JO^(ZR9lQ}~l>MWnWj+uWRAlg1h&f|I+XJ3*dP=-~<E2pzFGf6K>@$d&+OS}y|nF+AV}D6Ol54$`>S4EZYYWt#v1x{c8pW=wb`k$C{@dkurn_>iAh1=$mZjRM&>Un`$|mZN{3EYuL>8#KlKS_vDM2%-Pau#FA^2RK+(VWJE3?5Kds2V8ZsYZ{72)x{A8IgV9f_3I^erW-et|Ge&c36d_8$g2#^HKQUrDa0PhpFO&cH~iBF{%>9vWM916DEd|i&MLL*-V8BC_6<eCyj!8pS}w#OxY3s3p#xiJNmBx-)r)P4%GCY&EYNq;m7Q1gyuA8smkYsw=W5QW$3OzckW$=Tgb_;j95dORR&zA!-B(b9L0lAgig(VuuV7Dm>A@*kLmnt1S{p_td5<%-y;N_nT_b^0rG&9ZB*xv#`{%KKK=^FOpJH5t#hKjDuR(R5z<jOip<ie<Ze4D5NtYQ>T8dC_#R35Z5lWjQ`#UQBiF!=^s@M$?bG7pNk{hjv$ytpUX{pBe<$oqA+b7*ai_{YitfY|#Gh!qc7aL0H^6;=L)MWE=dzxMG{Sw&RR1FT{eGXpg;G+Q_b|gn^)0Kn<4@_Mjn%N{tU`w#1t%n<~NL*5O1)Fne_taQ}F+t#M52!ehEq=4#c$rb|=@&(QCK^2wfk4~FsIY}cC{lnp!c=ZQG<GPTs*dv26pWVuRC(Z|^pZmA^8+aJfAR}jqp`@P;$Cs{;YYT+Jpkbqf?QDS+^ybgv^gDJL2p2~$OW!jhxunIxHo1-*J?z9-Z7$JOmoHQfvXV$i;+iG0cJ5?^1k<b`;CyU_=02Rc0O4}h&(&M6=+jq6sYg~%flWF^^&&9{<Wmvxc}Usyz{fb<i-1HI}50hMoIk)hrH*}H>`cQ0NiVEq7w|9XQbN7RHR15FeTP)I(-uI)*P08Bwd#L5G^oQfIJl8l*eKR@6y57SaStwQIkk&tq{V`^^;%pehy@@6o@{;kcs7hq+k-l&A~(c+7dWz=%+*WArR}|8*D%k#@)C#sxI2}(2kyp8eaS>({r>2leOIto$6UAL~DbK+7t~Bg9ITg=3s!EAt+Sv>tbNt^F~>b!q_55U93S>C|W?6XVhE58nIe<rLZ<-eOMmxzcG-vqD2{~)9AOiMn)v&q6~WjqNfcZNxzSDzh{^YAPxyiB5@Jz(fqk}zMdQUSX-TR6d1|fPm*FxY<Gv<Xqo$7jG4vnUXvz~>j$c3e{_B5;TUTq$@8><gB^0Bx=-|pt!++hUCt;H%tuW;kb==hIER{!vP|XrY&xDZ!a>vlFk?^AW4I{ZJRs-*6A!T2%_q?l!h0eZvao0wzeNjLd;C>~F_oRF=H--L8%OK+G5C$g2bqp2-aCpho_1D%AK<eyzoW$+m_s$nouUFzj4sd$=AE-ioJ{Oi&X+4Z+#`q;3|NL!Wy8Rom?Sj?|MaD^NjtCO`PW|xm)e^VG{XjXQ$;5w3TSw6CY#e-VJT3BKq>@^4CmOAlzIefY?6RCa!f3>4ZH~1Ie87jR$ohjyM>QDX(V)Ff#bquUv|A3%oGMTGtRv808sW7f*KjoW;sn8761SM",501881),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",20421},{"Region",55303},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88392},{"Mix",23637},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13306},{"Boutique",42831},{"Arms",89965},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
