local PART={start=true,save=true,ride84=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayerByUserId=function(_,id)for _,p in ipairs(guestTestPlayers)do if p.UserId==id and p.Parent then return p end end return me end})
ServerGame=proxy(REAL,{GetService=function(_,n)if n=="DataStoreService"then return DS elseif n=="Players"then return PlayersServer end return REAL:GetService(n)end,BindToClose=function()end})
local MODS={}
do local E=REAL:GetService("EncodingService") local function b85(s,size) local abc="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz!#$%&()*+-;<=>?@^_`{|}~" local rev=buffer.create(256) for i=1,85 do buffer.writeu8(rev,abc:byte(i),i-1) end local r,src=buffer.readu8,buffer.fromstring(s) local n=#s//5 local out=buffer.create(n*4) for i=0,n-1 do local k=i*5 buffer.writeu32(out,i*4,bit32.byteswap((((r(rev,r(src,k))*85+r(rev,r(src,k+1)))*85+r(rev,r(src,k+2)))*85+r(rev,r(src,k+3)))*85+r(rev,r(src,k+4)))) end local cut=buffer.create(size) buffer.copy(cut,0,out,0,size) return cut end
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BptK?!0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8se6|6)pe!Ft;I24rFwEc>;~JnZ$nqeqIZ}TqZw{t!%@MsZzshh{BWp&)O&cxH+Blqi@Pr@AzHb!p&m-_1iO|a4Txn@1BGmgSk}$)DVBQPk0ptPe0rEYWI(2SYFGej5XV+HxAW%M>7*N1S2M!_|2nfjl^5N0J5i)`zlHr<0aO4drt)K03F$c|nP#D`r9!}FyC+$!OVvIn61}eOUpw><{?TnvA?c-;U!L;g5`oFhPmppCqjNrvUeA$R^$%J8_Upyx2!WWKZ!;yd>0_3{RlyDvQHuzd2fC0nbiP}{Ib(v}f6m3-W&pBhuY%<XbKDSXKDJsQq$+cp%=okGm-g6Y!#>RC<Q`|&+dV#8|s_HC*>Ah1U`_}m#I3sFG@yDB5PRoN*(7=<n{>zYf-uaDf?9Z}&_*Z_0t4&1rZ@4<6rJIPW#STIFFR-firK>jS><Wbz+yx2{T9}x=dZDb{hEoZ9ajiKdt+qO(w-S|+)bs429Lga~A*HIz0@JEfL4ny6q4wXB)itXrJkTq&)Mifr<9=5hOP^udn8J$xKM1&JfU`?ft)*NesYzF}_1=b?jRxBJmvTJ*eyujn$a!zew;|5Qg&TE+zzPco(~b0o4h<q5wYzztX5?Afyk2R~rZYKvx)za0Boc{UK%fl5$XhX>PJ`;V8F3#K4s3k`boY=Di4=e-Q!}=k0|`=Z(TLP8n(k;g5mJx15!KByX}#s+!qWM)KnQ=v+U@WmiMY(*Byp9h>va48PzckJK0cXS+b>vP!NEJJ5Xq25JfG@=uC~103RE<-0)UVaLcX!9hd~Heqch4IPMwZP^EB0)z=fw`lLC8R4b)grb4mftiOV4FaaTetWj2MKrcS!>MXE^6Ws=9#Mi#WTj&2>?y3ZW<GBW3*(Torgi5?5bjcgpt6dH~2eB3&nL`V_3URQ`g-Fl-ICw2^brPxDh{l7%Ejw=A(X87KxO?z7Tm=-nvKA~7aPq1Pin@0QY*9wJpg6@W(>#dF1Y|w>uXFQO-*V5YltXA7u2BTXv;KGZ)*w&|gz4qyZLJ22QXyFXRkidG0613sp*jm?`tA4)^PL_rcf_n2TJy|Tz97HsL<ZC_XwKh|;jHbegjTbMYMcsI<qRQ0NkWHa&h&wud1^zdj8NAWT81*kxLgGFd%H{0B-M<s#+M9dmY^hZIN`ED@JXd<kP5)!FO{RA7ngkX~s8ZPMB(L27rG1AW79{)N&@#<ArOTN_1U6%i8<|9TG_$%M=$;5SAjUwSGZw%>(Lq+_$w1nW%`)l3!Ovyo<?$VqiLgo>Y<r4Ylv6~65Q%`9h7K9IL`FF($YYhln7vFR9OaA4RpMj`FUON*l@+4}UCte~sMahLmsbijVW|UP2!H<;<t`MhPS@_)Mh0y}o29bB?McXjv965G&KfKoxq%^fEQm!VD|Q5d#ZYT9jok$`NrI=*3A}8jTrxI`Zz(%z2S{mkEGu0t-Ez^<rpvrWd$h4MRtCC^Hr*}#aigKFa>2-Xto+i2@b2Z#(&#d_a$pbI@gB27rMtLE^ur5cr8m~xwtNiAW8w)z2>3RVNvHtM<0>S*mG+KuQKzFBS^1TfI#)h8XWm+GZJE8N>#kpjl5=ywBoqpHk2JZZZ=amEQ$>=Yn#}xX>7Ca3(`{y{^cnkW3F=j&lFozMM#2dj_*QiQQ$7x{<7<OEIT{NvtuR+7fVWsJok~mgon7~n9h7g)9zC;s(y-Gc-ocH*JKZ_Q`fw7C`y3hV0DzGK121x~c#a~5X%zBD#c*+f1TLU}QFR>`Sb;)<6E9<g2dDvF3ci4g${zqON@NlbCmU+BL2*qRV0~k5G#aHBL0FNbk@B({6mKs1;NT&|`sa@h8IhM=zcYuJjC^?X$cIUZmt+$m3T9Dtk|tF0Di@6bEiL^X1PO~mmyc{hlr4^mM+Xlj1Z3oFqNM46f0x(&^~}4<{<TzU+DnTmofPAiS#3Gz{eQ1fWdzc7*8X=N>+jgU|KAV#;n7sP^QjgwY4{E|lE&mFCfL2#2fJUN{W~W{sd;N>6!*P9E1gwRTRnsGZ^RzYt@fpZ(SGSl6E{}HUOpd9&Pn^Pb#)laSuMTMVid!y8JmQA+S2%#l6&Hdd$5;R(wj|hEvt<w^$BZVOh+n7shqgq*2dNCd(D`XV0rDd)W(+8Vy>T9^-Etm*2?KLt4nNgpJu$S&D)jB$Abrs)7M;TsnO3QTFSRiw#;f3p*kMZ2_o_yAWlBW4BJ94bT{6N+-pvERau@vg~UD7jgyg5l|qo-(-?6bEQ4Ujg4Tm@%O*S?Pmeft4a%UGx2-`FbJ05$HTAgMaUHjLo?YQ+9uhm7eqk4s*JmcFct)DHZY>7k^}kRWUKi$Fr`QMVvaWv^f|1`415Ylgd7oIFt~F~K0TdL@QW;^uCwx|o%virG6B2mA_O;l@l$q7IvWOle@WP4_`V*QqqP#(2JL1#6;haC#NhB{dh8b2OVXiDzDH$w0*l;XJ+h&vWU+0`xbStjzKgIagtg75OOr0ZVztv(5WgP3q5c&13g;kAi?=uQ=?ww@r04U}A5>jOwrd%ooZUK{0sN{A!x+8+1AOM3v02mx75lQ3$c}OPk;s=!D%aO;A1hfb#2}CdmK?)*ckU?NT1PA~GAOHY|sICWfJ~h|4k_GVG8k?FLu5@xClWEOaotONVK-gsV92Yw`p+5<vV4K*+YSp#Qces!#SN6054(~f&7+?$ho}QYAD^@T*uWs@wriz{I+7MR;dego8=ErLoEKonG`+OobWjea&!er5c{}%L^H(aWJ=ewop@IX^Tcb!-)Yf9ib0Zmg^&_bev|MV9pRA^mO+#W-#GgL`hprUBe@*qXV5EWTSx}=WHi)Ax24kYRDR7UGruzS>p^0bq_QyO=vO*usW*;=uLdUU$;A5s=r$@|;d`o@Tk@P`wPKR;^cxLlyAhAHM9LFnx$r7!HF6Yixnxsi!Sc|bns(Lqt$Up^{#2@Pgt5QLCj*=K|;TnJKf8^Pakuyl+zqy`}7@H@!tg=&8de8zFh#yVfi9%6F(e0gqj5Gm=B7vt~WjKHTNJ@W!L1%SzY`DEvier;xv2v&Tc;TJ*HzDneGT|J<lW_ikwtB|=R?U>2MN`pI518xJv^go3Bw+dR32(~3Z8@k1`M7lQbDWwc6xGk-4R!H<vb9L3~c}5eV|8>=%^$W$sRV^{SOG?k<g5^s9@DSYUkVmAk02E#M*>Sae#QzZ+77%}qY+;r<vxHW0+bO)E46cLU|D7D6pTne)g;f%m8*9CEV30PArAfu*?I%Z*oR_d^mV<aHl`QQr3VHdpgf?i+o0~Va>uMm~tWP~F;Ubcbo0EU5uVnpNxsqPD`Q~!!2J(dcO8XT4VRgQ!Rtk$8hF(}%3RH*7F9A4Kw>wE4wJu*HP^FfR=&?>M?0o;qctO~87uo28%!T%IxsWwJjod}Y-La*D{STQKoEK7pE8xXm|3*d<Mw2I37AAa=N9`pg9-77hrux390zOS9z%Qi|lUWccMDx>C{ZHngf_LD~Y^Vw9Km*%TS4z8Mxcn7<4xy0Q(Rzz+5C5_F_;R#FPi8qx+9=4S`j7*?xsd~0GLes*wy7SVJos`HFa!<7y&8<XmcTk-%h_Xj6pA&G{D_F^8e-GAt8MawQ*todh<VRukUzx)3y2+J-X3lkbs_ZU3xXYf^FF*;JWeuY=ciWnwumqD!J`Pq9D}$&s*lXoFJ`Vna!hP1Ef3jAI=8aS(-gaXeEp5u;i}iv%UXioRBQ~%rwLo#D4EwP2#oZdBXiam0b6Myz(t^@dvq_^p%gnKoRwYNnt#x>;{fE~ai4eHx<sv9TdlqFO3i*_?qqBG!I8JBy7QQ}7eHUBf-&`8Am8#h?B~h8pf&Q8Uz8n0H-&}7F(rU>-K_=xo_naxxa@ny{UNgO>b!M3caqmQ3)V%(e7utBw@Gt#eE=x*W6LW@LyiND@aK5ulo0~q%xTpC<mM||xkS;0E5t!JN9$})u!$nKztcq1<mOY|DMt<Tires|Y<Gc<WL3Y>ljp5u^-y6UGmHcEX<;qF27EN5`1|pe-vk~-N&aRP&3PPtWf=Fjg8VnB*W>IH`>xs{v36p}bVnex#1s1*Xswi6+GDm{zX0o4G${wPHNCRiOfk_%3xT#K2ZPHhiEr~*oGM0qAi$^1dVGmHN0ESc(2w_j`mrt66MKR~!7`KwSHxD^Xc7s*IRJm=p95jL&tm&f$dq9jVhaTN?f+V|9Pj2tdmr1iiMBsBc*IbhFu&xVXsdd%Rdbk*=H@9Bp+G@5kOE-(w8gWY^MHJTE}jr3Mi0^DsNWZgey-k8+h6I3CwgE?xtIBk8+zf{B-+)t8ANlAvL+u62@V{~fh~2>3O@LAVS@i*Q;%LGmd+I9(kirTYGTB__h;~7C+)40vM7y|Ru=fT@J)Jiv)tnXPj<JZWzo9UrObE=Vit)ph;DWw7f3VgxC20)f3;!^p>y8}k6!PVKPpo#v>^%Ci5d?_EU$q?A+Vq@(AJdNd!WMXTkktcD0x$i)A9L{`~~h=PN{z$Y`&F3Y{t}5g$!B{vwq7T)^qR<lw`Hbmw_!F&|?n9DAC`jTN^AUgBXfyVh-A-B6im(-1SE6d}>yI?Rksoa*J~5f03V3RD2KlJVMBv<6WEbzrR+N24*(6A!`jMHBRUCP-~&y2tn0(=MPEu&E~mW**g|34tHQ0$U%=s=f4mWg)T^9>_Bh_I>Y<z`Jx^E!bYuYMWaO-0A>OVp!(R8@*R_;hjr_bX!nl9$hVGhowi3R0t@V%fS<{X7y`6c_UlEAJlafR3&9X#XmFv7T6ci|@z`uO@?Ij{U{y{<2cib)b`%LZ>;B|P${BwSdekRm+y)nYVd%jy!0t@|dXj`<7}iF`B;d+~hzcerBxD{eV*8ezWe27nho)owN&lP`Eg0;>bLWd0kThDYZhLSN*3-$Jw>P5`-~_WoJmdbTboFqa$39MkCS8XPxA&ELeUrNY%XZZ&Zqd_6#}2N;O~t)S2BN#L{*>cjPRt{u4rXjy+uL<35{Qj)kR5HOfmsr)ik@N=ddj{0c+`ob7^E>yc-&_HUz?IN578F+!@B*kz{&xZLgZ&pi%*JBGij7?-rE<%245{bztkR!ZL^a|5i5Zs=GWb5`Ia2dB7ePq#D#lyLhVTKxJpc;s^HSjEEk130IZ)9w^s?;@7PPz&Mo8q2zSE@Q~3&Hu9GUb;0CVKc`F04KS#$KmcP#fix?2l>_KrJq<y$``2)LHjex-c&MO3^ImT-;7fJA}4;1g4gR*y&BdW=Q7x|sSw2R<5iR~kFNEDrxN$^D3gH_Py-}sQO#87lD)&w6&%)xqdZKwUiTrrvrRlV@@t@~CZg;CWojO?HNtlf;Wmpx{gsgyWRET>PpC_nHdKx5l<)0Y}axO;hD`9gi-xEvm>&e6jseT!ohcaWWCRX3SrtjW%_ww429*2jQDNKvjO{pm54>njFP|2v~ZtnX%aK^JpWJXmqg>{wFB71V?x$13yK%5|S(A?6cA4MNlunkE~J0Qr5qW}p%gC-4Ux2+NYe*!qlV*4eT&wBHCP+Cb~_txAWu%R6Bvri1LW4_T5BX{s}W?oZ?OHHGB(WmrRwIg$P}qI*J}=!cxqXDUa=2mrf^IF|s|NyEMB6uAGyW=^VhbmH*`MFSjDKBCb!<8^3&Yn6WwJXMj_;W>ON`Urv*CB<Ev+F3bf=8T6CJ7oY!2%cvmGeE&CXc+*E;tOw&dj7m0BaL|Apu7Mi1Q=0-XKe6*KS%|Cjk?i<TIDNRnb*LFSa6hnWuK5PxK~L59Vn2Bnj|o<#EUMAm=}PFxQyaU#$o6n$T0vjH7I;v1(pV7^_e-_h>+>4-nrC@RnI-tOls8c%s52;E`S9gSzzf=+BT`JsPm&Zj0RLe`z$FI_MX=3G>oq*ouyGZHOuKZWdD%kwpT)ArCU7?t-r@f%qJcb@?JAd-28{m6N^8`p>FV~Q$Ts9h~sSg*4h+?fGMa$`14`$Utz?<F|`0{lWAzIPQU4251OWV*i7SO`gB!0QZsZS_lfAIZH9@E@25JzRw>ZdX}c~YsW7=nQ|ATpSl0FUjFuNqx+=gbr~e{B`}4S1VWn1X41m0JP|{P3me0u%GQ_P9@MPd=%<w+&3J;NJ#S%2;VFc)wNet_Rok#-bbl}IZ&g*9Mtv-_axao0{lm2}jDQK2xu}dbuI%Xug+e;iMwm{A<e=#A;yk#C36kRldQY#!6K(0Cy5;=J>SnLcD;PeCo=+yb`;WG(hqz4<lOl+Q!s!aG^*ST(q1OwX6Q<_(^Tzcg9b+QvvUY=JAiDlPtfa4LU7L|xugm~$XGw2_P*fx(?D#?3zjOZ`98DRk7fbE`Daw(vxsHf%t`;}`@1gSVb4~`1+o@{}uQ{}@4!~4-Rmt+N3cC~c2I-irkfbR4h!&DVWC_%@!h?}La3R~@!xub4@!?I}r0|lxHg-(NST=~2Rrie?r#9xVZu-y7+ssP^Q%|VB(BT6LEv8}^h%ZA!6>ZS}3r`8Fs2P9yG!1H|eXv_8+s7<RWhtBvLWwsg*F6E5DXql#WowDyf8YL&s)pGy5*1=#|DbY%1IBPw7FEqzl!dgs=L37e$1*%~jnB4_(WRIvqm~&q?1`e8{iKo*j6XBz&bfFSJJAC}8`P)UYo?QnQti^83P)uD>K;RlG1^kJ=!}`;Xc+*V+k;=~ib{5zp{0$m8JnSREDpj*;O7-HUbzB#1Vqi>Bw9n2#r7DSkz^UCgz5oKq=E2~&L)%Byh{$yN!DB+faYmdP8_kmR<WQ-LtJcQ5A#G^!ji>%qO43ve)6tyA<;Vyk`(1AQ%ozu4EhqsILovrwd+s6It!qg<L(L!sjdV4=mTlVbdk+adsM~il>Dc3dBOwN)mUMkjN#5^bNi-XpLyo4-6}hmn^5E&HaYZ+8Ap<Qf10r*OjH;HcSfu)B(mdT1XqKClm_<C(gg`-9ol}8qTySS2x!0Rsb=iDaBUIe%UQ2`5<Xf=RH+*NInn^m=s$9a?wez(~H+@&+P<_@cqVqEY%2OhG(4`UG;siAdCX|d3=20v_z&_N{47k))#zO<<4$UXi^9?!T;eUXb#7;2FsvMEo`iUiNW_-SelvC3NmPj<gXWpMaHuSpj4f=TMyf9ti0q}i`BgT}{Sh2Pbz+wQ?3Nw-HzdFEIQDuwLQEBEf3h-Ozh6v9tC0%-Zb^$(3={^(fZEEYDBO<z$THcnzCcoA55=uw>CI@Q*g3D6G7yya6<$9yKj|9@1lWjETr4xcVWTj5RIv0$KCZA>|ZlAh$z2x0ML*7VN67q+wLm5xz%C2q;>q3Up6oMfZj8#Zfa@W{kpvODLt~lL98_WGw=k3QsIow$-XVBU56HYEPybBluYPZ@Lv>4zwX0MSHk9PzoDbnV)wSDrHT}h)y=(sd+c9E(9jG^LEUZZ^jk}ltwf@o01l^9c(3Ug}S#|vspVi*9Vb+w_sVgK5~ky58Bj~)l`v<W_N=t}TfR?D5hiDboGZ3ijoCnFajMCWbYM&`%@;qw|R$T(Raav9T+bJhc7Opq8pdP!#(lsXNdu)G9VHV;w#x^uBPL!vW87NzHgYc}S)_b19pc~gSy?JW9ji-L$;hPmjVL%$g~r_J4%ZZy|j4NN_!pKc}d$(e!7R9I4ry1*N^IHd#2^;s6h@-c{Pvx&=35S#AW!v16pZ2!=74aYD3^e`j$+v9ZJ-Nl4a%mEBo|DTuT3l$f!_vpa2U;L_Yb`7wWz~J47w+@!FN&x>~8V~k$4ENM=5NAqKX|oD%g;2gFzYS>AUU228L~{;*8{Dy6COpVfN`v~lyLG4;4Q~P;X#Y$!@O&RT8KvC8=BIFJIzsp=>j?Mh))`+-3D!FW^vS7Wu&2UX5hSZd&I)Ci0%u<tk%4WcnjZqafa;e*HN^-9WGM!2+C$wJuS4vW*1=yMHU0in*7wsncQHW{WBfq1&mjMU4O9jDWvFs0Fz9KVN|<J2NwGiyP^4r;CpTowl2@_4Ae?)sYC&{{3pUNxNTU8t5KI&~q!ansb_m-9%0!L-HZ^pSg*YL)wul95U*5trDMy5y`ejg!33nwAhzM0xh*|i&M-6!P_glkeykbMclgbf*95;>}k(@0vPtA4N&=)|{{eV}POyU@IVe5Em<5mz`sWOWgr83)IKoEqT97QiE1i;7HH>49OORmIb`xfW?HVOPbFHM~Xe|4Rm-<k!?<lliQx%Sw??FynA-r74=3y*I*)b_ABE+;ESILVPXrA3hMs3$1>zGDtu*9+6p+1nYyiIlD13`u1e2_b6fzeS#}j7Y?`c?o8={Gz^Z5@#f4wFo|Ej=NF;H)}x2ga?9Au}qL&r&*=cr~@+B5NY@?P`ijeORhMZ3`=@@E@n-;Yxz}%{?k0-2$7H}rfok=N|Qk!DiS9r5iBncZHW^&tl}Qn-17-?VDiHcB4rML!{V|(b04%WI33&tb5I$nOaB@QV!`sWVf@ARX7*YxNNAWPYKn1|@dW3AAN%*~w}{^2hsQ6DIfZ$cAQ?urv|bMYqVN@5_biy6?R03$zo_HnxhjuK_+AdC!VqFDXny1OPFj#g&G4Dq1z9Wy*|VX?Wit9xxKk0r{s6(j;7C}hHHNWI5)=V=5(Vu9TqpH303lBz4yGHfmT=fXSd<dh9zjJCOCoQ7AcSnGQ<IiGf3s{(t!gZX0~I#+c6c$Gw^-)3l-YKVn~o4Ny;nw40)!oRZlRCJqLmhjkmu<Z@HwAuKK$vnK-KLDDr9|HIlSOOr65jH_1%_4<yQ#fqe#bK<$;;s`JgaYNC&uRQ$K?-@kC&TZocU?;Y<bMYKO`UHzwFAPhHdM@!*|%)2r~NXX3rN!S4=#3w<(fvBMWMg{ofV2F7ZlbB+ETgni9h(${K`2EuI(gp{yZ(Wun56M*ivJd756Fg$7l;8KKYJ7_5fm>shL*ze(_sY(-XHN*0IfXGM;ygKW&$PU~M7MSIb=%8=FfdYC3Vhr<FOU>aTfU#8*C-~PrR@vva6_$5rz*>Rm1X*mF{p{)fQ@4EGtt8(#O11EJH!+ms@>v5`h@s{FV-5&H(RCYr-`20AksQ-!Wef7qNA6Wz8wQanC?Jg%Jx>*=Jklkz3vx9|B0R+l$}HWrCXt@BmWLaQSmT0<*+BTw$!mDmaaAgdj<aNG&L7NR3TNqP<_ea!De6F$6h=jRC1L2K>%?Cbi|HKRI2QwU2Yr@w5CuBSGh%GQ*blj_eSI<7A~w1bZm(DPCQqqyh4nbWij4K9T6*eY>>Vr>76l!i{ZB|DRRo51KB@>8gF04@qQ0>}ZnUw&OR$D#kR+ato3>v8-%Kq>32%$=ma&m2vwC;J-TAs>cLQB|lFPGvm>*D!%d_`<z;#)C=lXI&)W=3sp`o_oDl%R13}!oB=L1UKqsYtsz(s4scWzsXkw0YU#0Y1-pZa5JCjC#g2<12{G4Y3X0}w}B?<CPd8Mz@K>GR~@QoCOA?@s;wc5w={i$d4&Mi>?w6TF4bBQ1j9^Q@yzB4F9dfD=V;#(kQmFk?nv!5G$+#kR4ME{uo^EFsuWyAw@AkI7hM9|1#gq(SpGMx_9>9XJvu1<(k9Z<q8+%~n+)zmhC-3Q?@^4gb&Ma)lAOzW9GIs=v(8@wI{}Bh`asaI_-asGnW)49+t1Hx2^feaK6yoI53+za;d)GW}MTu~u4A#l1Ur+1Uvw!DwO#O()3gl=)Z<BV{$*AA%YolUE`dfLF{Rj4(YBq%71dyx9lQ6B%H_@5??*{Yo-oA@i^yQ;4s!M?(vXw3I4?vmu^uTDXg<18+O{-!COx+!}TihUyp`N%&d`)8NX~%O@+0gjv~|d9@$|_ig{=Q(;%8A$1nFhd26zSzg%;l>J-$BR;zDnS$8$bfiJcV^l4tx+xWOOZ&T}Vj3@O;(d$%`^m1f(}dd)Ao3K}g$TZEbYNq%qBm+T%zUiBV>4f7KXNYh!Z*Glmne}O0__6wK*k-s5g&|xW`KgSEIkqwH)J^uNuw}Ib)bsoI?Y9_Olb*S*X%5u)KsJX0!`ie2vMg8vdb7}?<jn%zc$i;tN|SMZ!DS)lUJN{zT);GM~EX(f)bq-pFKU51FQ8qXJEowKs>7D#A3H40GyM*l{#8for4?ck%e*VlBYqdH4Et#f1@Nsdr*JT9$uQXOQk>Cpp%IkrFheSI4<HJH2eqnl}FqO#$5RkP%SUKvW9?<OW-Ri-DU!RN0kB>v5u$v`@&5YLyY*bGGd-YpaUm|f=wW`@t#TW-JxZq;3_8Y#!^zOp`^ph39`}I?Au5%n^w|uMY@(Vzu8n+38H1tBB6jp1`5N8$6$xCB>G9RvnvN1yc?H}jH8DokH{p&p8*)R4ONlNh8I3hlGoDU3C$}J(p0rzp~kob336wF!uo|dmDMP2uERcjjNv~BVw(utF9rTR<P@M55q*-=LxKl*J;rB^^3f;j>uEUlpCNkKqusG5l<EeHirK-OUW)&0vM|d%fkoyP(i6~R7(Fi)xM(y)sF=)lYMP%1a*Twi3kiRmux@wW%G=X~Zl#FKMKg;$f5}#ta07wuoQZAr47KlT!$cEwV7^vbP>++FB*p*f(jf6{11D@wmq>p8+HJo9NZciD5#lZ-wsJG>@@I`PaTol_SLo)1*fBWP#}{mlf{ipvg35b4$2HBMl3BL1XIaA?MSm6-%uF)8%$G0~c@i}4xKF^Bp4K$NSXT>R?y``DAJXFuN1G=0Bl3?~HZt_;{;T`LC)$;b`pWW__qo5T%c7hG(*3F#%+v!$y3nkE1*2Lg)M{H9$5mU5H?uD?kH4at98`i}(~7Nva<H+cApF}yxj`YmFrG|7Sf;u`FU;JPWK}%E_~8E?g$_7#-wXDP{AdI`N0;1FDR(f<oUOfhG_JH{B}8(DzFq>=vG0Y`S{l3SX3m%`J!(K^oEvr`ff6C6A=V4@(F$I|*lh&-ZMvNtj0N-UEu+|qD_ni`WVK{)3~*uz6c#;To=W)je-8y(;L~7YJD#K@X0u2gxEdD^GjOko;*Ue0H-OOVhYQ{}y(m<w+_S~IT{`T)%0xKN{w8|d%Xi69OpTIElKY%p!ay5F5()6U^nfkij|KP29-ppX(Q;mPIx2S$QfdJ<79$*9*Ai81eW*t0EYMb?jDJDU{?;OddbVB))TK*idRYNi0vMiO(Ug1VlIYB`k`MTw*2NltX(!e_A9pgc%6lbu+>wm>VA3U*O<skRSqfL1B~!)?4hQP~W-I`tG<0a|dM;a30lDY}bga^W{p5w74iYVPvuy_Si_&Zn-O>b+<z;j@x+@7*m%TnEck#Ie)c;U(<9lX@F&nusz`yBXPzzXwvf%MQY;tAgJ^lGq{Jf86G*4h4pABVnYJ)l;;Y(Bv*xT(R)JC{zmN74Ju8H1>BOK?(dOncG?IhA<G9r7hQp#Z6N!07u_rn>IUbpN9OgE)*5NMMWH4>|m9YFFHA6^)SQZwlKV!{ka2ZGHxgVB-%u<@N6I$w3el9Zef#|g=zG_qKU!B=Cm`2Hgqo?m)a2=bWj%HnB8k${_E2;}&_9`~dWN}??unDcqxtXB@;_7`0_z&>N^B{ck|N-rtWp&L92fZU;2iwW41$f;i!T!ND;i|4#aVo)copV*X`V8u<u=Nx4?uGH)BFyO3%3XaTYK*<k$Ee@MKJSZPk{s}m$nR=cwtpi#}&mV2KMpB>A3umB0Rt1QvE3~!Jo9dNfbzlNyas*_SF_#dt0hn?>YqFKVFP;t?@}c>LrBq0OCudgGbkC5WFe@DFW9m^2cvC)7E?X`nyu~;_E!sL1;~FVd9QqK$RGnhYvZsY$LKIY$v8%`>xGDkE_W&7&1w5bk=iaFj^s+xq*v6muCO(OphZ`p)%<3v@eCP0!AYde?H&vQA)tEU|V>29CSu4xPEM8Q2>3Mz;dj&FCO4`-TFg=ZG=*Rtm?})Wa;Sn~=0#82+u@8h$XH3ea+KRyI2`n`wL*-WmLNh#b90b}$Efw?2soDxDF)myMV8`03!T2OQi*cV<1L;?+wgz{J2z;R5w*i(Fd9$>^F>_9CgRv3RK4o0!za^xF{kPXxQ_xB;mVnnlRVN9o?Hl?|uLf&*b_3^nTuU861a?l$JHK-o{>Cx@YQ;*}ERq&?fGfw$#S|4GeVRHRrS5}}V~uun`V<Jk7!+(Pxcy~|;OW6`jFV-&9RM0V*eY|$kT%#n4<ESroWrw$V~XsibaROujj;vTr};<#0)In*;tlff894}Ks%&_cZhzSyQ|+h{*3o<ls9~UecgyaP176WSVx&VSVVI~k{`7>X6Q%r-_TelUtpH2Qk+iyqqln*WHYTSb6A1^v7p2lX4Mjnzh==LMgJoMSOUMi)U4IoP9*P)&UDKMyXKZ?MQY|Wdr6fshE{<upy=Fa3^Ke>Nw5IPxg)Gp55U?Xt&Qg@XzZ5PT%6++ko^B%B#)5~tyx}|-kw2XSQI;|^20xB``)2I)+PT8v5L3kYZp(8>4>En0GHgU921jh8+YKHbwng!4y(yy6v7$n4h}bhzUBo-GBP(H%1Fyr)wlt3$kCDemoo+HF<)R8-yurc%|8u{Tc3k<Kj=kQ^QV!h@R~b2MD2HP+<?C)5mIvWbnLlopDs;_4TH?j$F_S{;NbNlscj18Yv8AD30$<JxA}q;+{hh+D6^p(hf5dGd!ft^#-)wTkTp<8<@}@=e5dV=LcEt2`rdEskZi6ueurr&#Sk`4lcl%ZOpHkVGg%RO^3x^J7Rw|SKv`skD5C?$zg2EFKh-#R{U&uwdhJvrWkPVtADU!87p^WbRAVzdnD<*0zuS^{lHI%XPp;4%5^n^S|O-t{NI9{|K;49+T6IH$Y;xdnKV8{h=I+)xlWu9Pt6oVq=8||4i^#VRDhJ*-}%Qv=P?{;H{)|jq7OL5Z6mt<0h@01IntqV=mtgv0_8r*Pu6d~CR?9hpO7#H(GmhQ4OL=#2Epy#%@a5wA=1GofW94%Z-#N8b7bP)nW)~KAsXbX2KHCiRmQ2*df_d{Se2>Vi!IGl(9=p6l*kreI+UcuZIij*kLEbB2EL02ym9=wb{qKMOF$(s(qm<?kKqP7mOq0L0pWTLJ^Zn-^D(c>HXHdiS|qpsaVGD3RB)`vfAB(uETFO+thIEU6uuvzQ-mgg<b0Bv2{4ageFyJ6djlFp5`$wTvK<vk*0^S{`aKp~noEZyR}NP<-{SJe{G<D3~6;PuC-g=8De3>z{`yoBnaU5rJno))_Vk29u2l7hZ*J^>2c9Jaz_Co#sO2rdK!T5(?xHDH5Cl7U<q1^M0C;A{Y`UA~Z;y+-?DD+6k|=E|twghKVR)077(Gbj<ra5Nxu-el66IJby&07gOp`?FpTLp$Vz9A3zXH^V9ItxfX5ypJ+XX3Bmw5M0aOR!*Q9El)I*oG*<V;-|Wk{<3h<8;_1GuB3gAT16ojx3$87U2j7(xhDXR7PH){Ww}T6Jm?G*@xs~7=MSaxPF6|Vc!T{U#85kqdr1iI$|~w>g9^;gar<7Bm${9@lIK66-!J<d!scaa)-$O*$>^|EnqDXX`E<M=mgAgmUR_OW*~aUIvf+unkQMgw+R1(K@zOqA9&t<(qYfS+iGi#tbRQ9H{S?kw8T(kck_G!mlN3jBxvh8PEq;jE;z5)Ze2Zc~Bur=w1L?2}<}ud+ksNm4?g$2UH1HA#bwf3F<s48W;!ip!7#}OtvB)o0S7DJ7CQwOX1U-a>QO_wHH8$EAotF5C6|^m{lBC%fhT^FwkZp?0O{$aLL4!B-DY=Mf9y&6hCOxjWvfV};2X8G&c|`3wT_+aU#B1LaqH@e?C760l!U9=3lYo8GzOo3yx*>eLwjOP^^AcM~Y?~9RL`#MW%W<l#al6=|gdG0z14`Q0VQ+cCFL!?}ba~<w+`lkE>~JMhlI0k^7fv#O*OL4*%sb=CQIZ+4K88qjb`=&L*fEd@1XXwsVXW2AVeBx4%HfBD6w}7A=TtGUnCU`LHqMN9Btye?Tv}-x6eaD-eUNiLfI%n2whi-R;p3DqW&oF(lzFtt@3=8v=Kw9&xW~D-sZHwgj_R~AI(KC?cX?>pw=i?K9w%u7UTJB1E<kuPk}4|!n90)U<dIFX=npNNg!MFT0cDJNfbazp<%6-Uq#c{tIE)ycUhm6ZC$q2^Lu3@=ZhhRjNB_W7_0<%7;}O;Y(1|xZf94EwX7j({;3N!Za)pt1OrDg(v*#DbMnX!`KO)#{R&zXo*o`M6?ZOgN?lAS<+SF;CfOvTv<%(<z5U5C|>N(`ZtL7?^12b%rFIkK!A??TsPfZ5*HWwm*Y$Gkh-XcV^MQ=^dtT+nf#St-HH#^F`@TWwLuL>M!)a~SqOoMHf>K$Beh$YjIMWRL|je+*rCy>vOl+XeGp`nV-zNt_&6YwVPyL41xC|j#N))Xwm4=zqw8mxR6y}LiDZAX!^r)R=8XIP=0zRY=P5y&ih(O?-4p^b`GupqbZWY<AWI*um<ntBPuYv+cZPv659K=PwdMYV6T$$QZuHqc>Jmp|?;0Zud^LeLIn?Jc&5k2?B~hB3=fP6(2t;MWdw+3czNBh?Rn<n5eJ1s(%-C@o$u3(<q{rf{Vr!S*o0==2OxVu%EflKofF8&fBtLr1+G0mD~!SXKTOT(JdG5@BY0ig{7;`D-)z-;<0l(ycR#5jvPnOhgmUNkUdCE?A8BD&RFXB%|^#jY(4?P}%F~uqe12JM1$PGxR1A{XK5u8hAP~9wDYe2#iO-6y`IhGjJjCLwT?d$fZ(dYJy6=BT|&YnnhcuHC{B`M!yvLo65RsEx-_F6c+WKbzmfq`q)2>($kf)9lvRWGKLDlWg@}F(*!XS<Npo_z%P)e3;IR^&cOg9#7YLOVB$m^hZ0h)MRQ6tAdqY@)frLW_`#rJn~qO)tRgT^>2T{`d@sq58p9Hvd7o}!FwXFy>~_`>`sn_Ry?F-l(I_4lJaCkgcv$Ww@T2Uvuaq*XI6zN;<&ij`-k4h&Y9o>+%?<&hb=dJJm=u1j5d*E8;jT-+bf%UCX|!WBbZ24(Wn1P66{<}AZ4i!`^T-REZ0&<|Q9t@PqX!5pvTxBc?&jMbe0TM5rxhN4*%Ul+V}SylQqIUiRr6vbmswR_{Dr1DIiEVVKEo?Q$?}i%G-u!2JV22L*o=Jbx;jFBP(K2IX|4kEH}odZ;t$&O?{r{}?uSGG;CPUhiHmWZM6{Gen6(QR=<Y;x&u9}QAIdfyf!0CImmt_fSl-<kkzIN|P>L%Q(`>@@7srS$o_UK!s55Hx_^QCyywPGMsv~*7nDt>fZTt$8?>ued1Vkl)E2$Hbn`G#8q+&2!4hD6-Yy8?EYw**UMr?^QY%jX+nt|H!fo7V&bHw~iIKes}oII4$9vy7l8B}sT{!R#27hs8yjAtddP#N%a<c0B!IhOtNS)d2h1m>vk-tSjw({SZk*&@&sHVW`&Y7Ip_9bO@^r;G|`TJWh3jtWs+(*9EJHed}`tb8oHA(OEOn8_`uRZvbn_E>Hv9dY}Aj^7VyXfxH-RN1r#Yo^8H%riwF^h!1p#$GuhR&g*9@f$Y~7q-wU*(hz7w{_6EGn9WDqCv2Nn+AsD#tx8E!z|m6`pihK$?v*E119O{9LP$@n5~j(<(mtR5tv2CGB`fnb!?R6mnkDE^9*A&7KbiomCr}lu~PX$X1C%jNI5aAvT@k48e(UP=rGbdg~!@f<Nvxpjwy<7UTIrb;Q@I}Xmnh}j~FO?an+z??ip@^;L>ASz*N}H;Ma%QOTChKyeQ})npx7F;=EqEfkWXYC3OW~h;M|Nb-8>dTBOGE!=qRYo?Ym5C%tAH%tBMH(Z?}goA#Y%-6g4H&GT73#p2(UFZTS&JF$WTh)zUsDz8wwaDVfy6a&F%1w`Q^PaH6J)~-ih7ks8a1mNF!4HVf#yB`EyaWSk6d9c<fqnE;3e6}8iiQ<ow02yfGxDllwwnC+ubII)PHw;tdHs^NK#sjwz^g>Kk>zFoEDv>2n!8)84Y=gl>U8mgdB`#u(m?_q6-MNVN92p2T<^0&h3=`1m(a|(5@{V^A3es+TiB)om)&h1IAl6U)NrYkuV4#qYpFv~_z29qB9<^T&4u1)=S55eAomCDIAsjm=>=POJ;LuQY&xkg_!p!zg5Do5`U;NS#Upu4T%c$)T6}@p-$Qy5Ez@i#;2q&b`b!2?J`vV%tbPG9Y<?RO}Q!Te|QKqgNe~z?`I~+s9c=~qAcLu^Wp!_E%Z6qP2WvwJp${j1rrGe0Ch-K8vm1iVi2eMR^trPUYQ4>`?eZ7!iX0Y|-W`rgNI16ui2-X^S=WTE=jSI0VM-sut4$^vVMsv@n5pfokGbL70l*9jjnd>;>OwQ6v>W{Gq98P|Q2|@B<2OZlFJa`o2kvkjOV(kYu(Am|um{}OL5c-MpRY*{9AoegE14G^vYb~4Ds6h-|DO=!oe^6vm4i|LvQtP?29}z04XVy=-!GchH60geD_zZVr7%6<{SGsArkG1Abvp0iIzkEw|CTQ)g2jlQK1suVoX*zDD!olQ}a@8H4GjnI|klfI3tYj0D`~VbN8-U+;1ShCcQD@l>lTH;cLUO>sp*&8c>w{^2t<*kvRcN6TyJ&EDXhlp6Pn`K_ii?YVJd^}4K_{AZ!-piQxA|eOFF!jz2gob-^+FK>TM?T(5pYh*{&F|}Hjg2?Fm9jk@gGgmIqGR$W3m2E0MEX&KboR@aXT>5MW%ySXb-e3K&m*C0aw?o26PsSMr(h!nujpN-_ZS{9oqQ&fr%OX4R&Vm7fgn~O`!u8kH|e3rHog?pV=)F6l#n9=M97QWRIrUo)W1`Y5#SICy^1uFHuJ;ZKK<wY1+%E&qh<@BeI*r2^f`$-#*{eH=&dab}b|&SVH8nj2a#aQ{8r+#O&KbZn*8QlcG4|Qeho{kctn}Q|-K9vYSLdjX~21Q2jQ@pVoU8zQb)6b@Y&tud&`i7+un7N1VWU$iqjD@rvk?^v*?9+;W=o2FLPOoFxRlUwzRU0(me_=5Efp{xB56a*)nhogAiiKx_4dD`OxbFw|Rzdo<TU_13xJCfkF<JTILqqFp>B1)6c0@u4yd%w2|uIH66FE=l@7T!A0_LJ}c#o>C4~64p?++5lVyqx(-x!=yP~Hvg&U0zj2Mx5UfbIwCaAtYbQq+z^C<IMCGlyk8bgo9=pc`}G;n&$!`Ter4a&fmV$%zU`<rH+5&K+ip@Af@z8^my4A;KBs9(F&JUiy;hKlG_n=h>RyYIrQXt4$EO%dE}Txhl3`!mTd8|KZ>1#Rt&ObCHf3;9>+Gbe=ec{dPu*}3cmSbQ5>`i3@p4;7+E{TUbxd!jw~;-{mt8@(&c0!fbtp+)&!(}bCyKsVrV7Bgal{$aZ#<;vz{djt!Gk@uAKu+@BgxpgB|lkSgC5zRpL=Oj7)-EbNEydb{FPKj1)NiK$y@f{vE*mj%L2`tXBOZbN8^IJwRW!84JCjlc=9NVQm6|Y@C+Mq%B}Syq*nJKp@PJ`Z~I9jv>U*kWG+rxtnWH|6r5p#LEROBF-D2P@Y^h<O9&$yptwxnu`hSVw0n3ip$z}Z74keuM4K`Qoq^r_r7)ET_CyUDNu)D2)E-D9&xSgkJ%>@!fPNdW5ePyO@-CAMBNbR~*}`}>5KC`?a>&t7EWo_l3Bzwv1|VqoxgKvd7o6s_`LgLdCQ_f(;M?>4S-;S$>L6vViB99CvodAN0}V*B5~AFjF1l!LYdDmOy^;!OHfc{%xp{)oet`5`wE&_7W%QKY6BRv~@f*O2p29UyP#Pkxa}oyZ(VjY<e@^YeH~ifEgF){)^0@bR!k8_`UZ*FaE{ZIiHx0Z??4ur#7Gnmbw)$dob_GVTC(Jlt(qDxmu6N2N<rp8bjc!2L{WVtD?P9^6GP?c9@PUBY%{3(u&)rT|fM`DlLk8fa#Zxn|o`<>~Y^AcT%?5_0BPN8V!(I#@l~}9X^g<e4{YC|~ei+sz75T%qMI)pJIC?DNG|ME90lKLq9zyVtMjgz+6NdUHt2r@w>13Nar&_@1?_-t}WSDjgAJcH2IEDZ7(!IzDHG?uN@KVZ@Qc5XN+7N5BZqFHbo_Oj7wgJci>;W&mRcf!X`(N8mId6O&{};!UHH-1aG|Z#4su<e{N|&cH!kag)-FvZ@wrdx5yw;&r$Kw6WMK-Qqwmzmsg2JI}tP@Bg#4UgG%<Wbc>&+0-p5LkS-HQuUUfs66SX0?@Z=E9b_|~m^o~CJ-7YN5*<*Q-Im%dQm-q-#78@h@vwacahQE9fGVW)~`VqlH1CbP_s@m-8-QcP8^>;AX6j(t^OCV0`NuGzBvlliin)?By0Y%z?RS)JkARfM2;LQqX|7Z<MaHLJli6#{W_9IoehUqjNatt)HF6&z7<I<ZZrZa3TYy;o{AT&kMQHfzRfUFXwdD?BR862&Yl#5cRiXd2};zu?UO#of~r$XSUb>7V;m=Wc_^#I4Sz=@r!w_d*_%RL-mV>Q?iwrH|h=Hm<o$<6JMp>8`UYIu&TGSB^gKr-`52ur2e=CiB!eQ91Md9BNWF!x~ZPOq-LxOw5qqBd8G<8BNA*y0@_{m)rMpx@3PMJpAm8CtFA5W(udW>6DGP+0wmjpLv*;tn~xUrPf5Eq!A<y0Uo3b2?I0v$JCd+B={MpVRcn07}9LvY4LnWEo<7)ttM=_qb#095;CGB602oR6c7*&q-1ST$|5pa{GKc!L`GD|XiXNBQ6*AB8evGs1Z!#`!rr8Ph+q{4lL;j*7dB*Uoj$7(R-BDdHB#@2hU$YOEl!D$sKeP#rBIv%f!0zKPjWaRDU=#QoRm}A8bP6#UdIq(6$o~8bfmzbL1IB6flWzB9~I7}<E5+Ob6bKi1gSt$tVw7sOipq*6A4Dp{xZ=92qZ}(jQuKt;9DRdB=3qX>rsr=qT_*2r|MWE6VIe_z=5fRuM<=+g<fg<Z$;8k`J28scjvzB*gE<)ee4_G>vYX=t)!P(E7jjgCXhh2mPkcJ%bT)eR$jlj%3A3RoeO4nOtTDc6uEWFVAA{U$;wz)u|1xCPc3_@voLQ`FYdgliKhNqY6rWzNIB->GwW~D9GmMis&86qUuZIpdw;1;<E9o0)~?k_Be0qI@iiOF=GkR_akXDn_Ik6=vpLr=%~#7AP&`HyD6OkdJY>!`f4jAGaG%t^uitjD%WlbeHo)Av4Hsl&!qoBG4EtkzqL&H&cZyZlR(Ug;A{T7jTL0advBP(on`@)}ter398d_|UHrPU$uvm0J5YLle`H4ajlZeQ(XlY3S-U4yLBL^m#`4Rcp@Fa*$cRGC_U^rD04blopl4D_KeWvE|G4W6p$*cEPvZ^>H3Hx;5r-K6|`E+pf(*Xg;2Xf$N;y{l4V1A?$i{3icsy-$}NJgMhHR@>eXGq?@IzyfGr0ueQ`*<v{JIVa&N2dh4MC5@&!~;=CQZ9Xu%X~+i<7TLtS^m?eUg~nE@~c?u(q^-JI?w*jr|r6e5>4!KpIgWEDxV4wuIJj)-@Wqb&+4z3y25sZbL!Z)>;GPi4m2Syc1K2erHCp{5mDQmF(%NeAPNgck&p;ws6teEGAbwwqLnA3LImRZh%hinK*9tnP~ZVS_q#Whf|L>pCwRK`Z<H^x{j@;B2^yD~HpSY#{q8RTPoN@rVFjs$5&!mYMQ7{kLN1_$0stYriH`{rof56@J*Mm*?sHbkWmDFeHMft>1r|sFl)yp-DCi?o>?z0R+Q*Z(U7H0HG?+lbVAJ21b;25eXK!;ySc*4k-?rK|b1C3}uP_wwj3`U-<e5640vP+?fwDl96Caj`Re7j@FkET`Qk_@;M77khTf^s^Tkdg5p;*O2A~kRM64xXmA~LEzl&CyQ$S%tg0d>%<96%9J%{gzY>~~u~L~w9CAfoz0pV3H-0|r9@=`SS462@i&hXXde-*(&>JLcLybIf0JtiS)fkGc1Lm$`GVFPqnR^G)A>+|2u|<uki8?u+Cy32gqp0v8$%nhqO06!35Ppa1T=cDL60Ub}sMPTe{Gt2(84mw7kW%g@)j9b-1y+_i?z+uCt_JU$-SXc3FRCIRU&oQA}*F){=&fCI)w<ATW`0E5Ay0);An)%0dw-{<R=CAYeL-kNL5+P`+I>^<*PZqC`g=Jwg{?zi)w>1!<;E2m=&^Q<_M4%xu|Tx6;vtGW-Ji`Wm=PJ)i5hOlvkPPgjd1U<t5$u$dHWN2teO@Q>NlUM1IK|p3web~TZfD1;(M#F$g1VXC{%MS^rYmuMT09F<q2_>v1YZ8)-R3;vfDv89T&q$@8l@mzXkW3^Utg5DVN@wLiaj60r5{C^E02(kjc#sy@Y>-Sqz`#HSL1RD>B9SZ(Nrz+)1gmFKf5wjG>qLV`8!i3xm(3VsoWJYREv|2hc_8EU-qf;!Bae}XvoQ5^i%N-479j{E5@Co62tg>3T-mP=lg8R~?d;-#qRYGU)e``^QY^OE`k@21#4{nsS|VzaYzC3ftYlT}lxT#Y0rOA*ARLm(Lt=?YAgAHt1NIaPq53Wr89jzNi$s@`yMMl9Aoqi9cPztyh}HhyjBnlLDn<X?9fjd@le?Fi1k@tElf0K7Mv;b!Or-q8j~6$yJ8Qzu;iGWg{ObuX6?y9yM&f_yKdv4pJh2Y1yYYr2F*J4WZT8{cs^*|AHbe_VT0?^IF6k3~O6%#)sWg~%4pW(<R`{46Q-rp+99++b0Nd1_^f~qJ5heESUrB-xSVtb_FbmCM8eM*F-ymZ_Zs@xSUcK3RK^FYKH*mjF>KdrpB+&yu)7bGt!_fRM=XN(uEauo4){E3)R_S9HvZ4(8(VOls2da|Hg*->mTTK}XLiaU2HRCPBx`ioSNaak*N0M!5dK~(G65NFJKzI!2rToFA-=vO3`K@}uMJ@L&5{-g@^jOc>;(Ev5W0nDV<_*BlW)pnn3LoPkp)@)TvD9@f#0<PW;&35rsbP?y#4Q`rXlP&_)48A*gCNcqcGNt~bDmB~mo-Kl-4fuDvOPzkHkY+U--NeO=#ndnd~ir4%~~eZnSbMycoe(xiIY{NFjt52l^i;(d$lYqGKT7v=bl`M<A|;L`HLbEoj4Rz{eTy$Yl}NMWT_mj!w2i;E4=%22w~iOi{VR*!=!;&;(WxOuf1t4cwt8DY72*~_%U${)Yr2uTupF$<{3MIsvqk69hyz?06%x6crSy)9y*k>Rw_i*AZf6AP@5?fqn#{P?*wJ*F9_vXfNzf2WIp+#s2gd$O@JMD2HP9}?O8)M@M$kFsqs|B6}(<E`jj7|Rh&`}!=3`Sg(gI?1OFXI=J(*?4`@k}pbKfE$)^s%+fMJjp}$(uL1PZoNg$>iyN*cgm$vQ<V+5K_E(Es^W>Bm4sm{y^3TljZgF;_o0v`f+ghyGWa$>Aa7V-~=SYfV@!$K_q%<viQ4^m+!PwRwZx~9*aQk*tx)GKLwM|h~fioZqu*wzc_#;O>851eJGUy%lLDam;^n;3_Zv(R6oVQ`DgBX}Jk20!`Hx|Ih^9*b#>*D=98Soy9*u=FCq()cIhXosl{3%AS1Vz5TZOQ&Hhk4#>`wbYSbmklmMAN4$W>Q6_=%w5oJ40rV6`~M7VuS9Eeq-9t4IJGvAhlm+Ds7Zg0TSSYg9HEF&JBp`QCD(ACwCXvDfBK+3_pWFlVGp8c=h8_~7Lk?A9%_K;DN~L0Ciw(KBMTrXwGtU*9IR>9SXvvg4C_@L2=;qlSl+2Jy(Cf>E*!JjXvXhI54qV;zT>4qSS7(XlBlQ4spSfk7sONFk4Lb6HQ@K6ZJ~-t(bB5qlT&v=UhA|iSL~8zY>2v7cS4P&N}A(CR6CWDm+AI7+5Uu3s%W}7zl0Df3pIy2JC%e5uLW85#~)m_N}7K8DCEbG0;WP@EM&^X!cLg$)(W`lwYcC*x%8#JN@f#wpe=TF`=;O$!62YHg!wQX(GrEI1hF!5xC8Z?y-)2nP`8je<J;MjytE4=W{&p~URf^(g*9X0M2SMTs<uuGJ>Rxdd^b;x%UbI{%r=0`d#^OH53~-yqftvt1ASnD*bfXsn)o9zK5`w5Y5*`P7MO-+l_-{VGTv%w=FvR(5m>1K>F%0*P+A^{rLe3NglI@=fp&2-Nmz3yI=G_im@p{AHw>=N-W&Ai#2z9eOM-6*IhG!cE>OWB)R7Cc$CUy$WOEd>D_RDoHp<%5Xj4JHTL!tVR&z;}uwNRtSL&+Ogd+QWCf}E{N_{5#nwO@YYcPIk3Y|qU{GSY1MP~3fd7qOPz=%L@oY*JKyApQ%BP8wpdHit8y%NNVOvvBKQ!J+TiDxlNJxM^?O-<OEwWa#UZGAOFpeQIgub}#oT>`-055+MylUhaZ5G!SYkASaE-zpQojL3K2qdN9dgxyI{%FoaPjpg~xqGnb5>lCpo{<Z0)3c+xm8xnj_AowD{fC^=s_5gd2EV?F_J>Gq7@cvDsoi}N%r6xO+bdsG7IqQ=odjjIndn%YK&81nAz&xv=l#4LiY{693BMcYi_Q>8PQ9K)vgo7AFwfXyj*NYSDnm~?Pts($sMK2w0Vxg(j|ClR0uLB=Jj{HqkIm{m%`rzYfg-}p))?b>_#~<(MR^RdbmqEt%O$S4NMCUJPnko~NJDT|tIU!aU6o4W*Hlw&v5dTGQQpS)Lp9<Axki)%I9qk5NxfVu+*l7Sc51B(b5X!bk*Z&y%AvkLFKq&|0CNH3bucth_UQLvmJQh@vre{`jmk`#_rVk2$SU@(tH@tQri>xcuy6zHyAPjip0A89BAdaprNoIgJArF<58o~3t3$}||m;-3lci3x~_Dc+a(f-*}xuLF2KaU>V?L7C7>NB4@`&}8uB5EgnCtBC5jSEjgmf!e~tLoZZ_y^F#(y_kVL{;^gNS~1p-%V!{w7uW5?lHly1L@{_sBY&zr?KBs0KKtFFmwuq13)OQh^o#m%7X$zFmyH26dxEdm0d>6MjaPo6>UP15e01Z?8m`f_LHCkBAed_g?Nw?{9>e?-;EHwxj(WVt5)`Zr_SoLP8bdAubO#<Zz=EQTU3b0J+}uX)ej)i@_^mg#+GgA6|e}-Qc=-IxHK#EZJt#W$Sy?a?TzT=kU{q=^0iXDb>r9DW&f}>S!=;}jVSS#&0D^0nj&8s8dpHRWgcHh>A5d>y<?{oA)Q<R^DYwtD39H++I)|M?c}?_W1)oXk~S+=Pp(__m$jmrqy)yhP(-L3?~a4fos2`^2oK>{SGgXY^?YXkZbGHrYmsuT+P_@3K_%J+iytK}_@g-3vlHPL;@8<Y<QqZ<nYDB}vVc%YWP#dKQB_Hgp`L6_lr-pHN}cla3(OuhC%ABPSUUEptKub^4#*)&YXf?l?zwAldlsQY<5_ILOLS4!3@9I>m4+It*Nzn_FpFLbJ^-(UGBt+;0R}SBf~RKH{pUfB7my6lD34*HChKmTS;eyc;4wn!2oVUvFv~ts2gExN!-N{Uph?H}?QY+fjZOo{vyV<G7pm@AB9_81c2c%A_!$nSd%CORlCY#gfNLztb04G?j4iArxsyO$8inuHq?#~*xEBtr39<6(VoSb{BUz={<KCl3Fli-r=_R5Uq{m0oPvaah&#yY=Dz#*}Q3cqtoj2gfu*`6P*F`>Kwy01DYs>QgLBv>IW>ivval`Z<7TsAr)4w_PUvohLY`0kKLE<$fAZFcI514&I0^v^;lh$N16f&K&lrzB!H$uZGmnk;D3^O;G8Lj96k(u2$ed{Tq?Kn0Bq3eXx+hLU9R6ney;4eyTERTs88hFnYlW?<tAP;JBuD+_k)FO$qvgZZ@8UY%k%(@(b<K|O0GL-z+z|hA-yUIG@9_Mqr;E8<bKQEf7^k6)(<x0Q^o&b*m5veYHNA_;4O}e&oqFXD3DH&BFoDx5+PG%i;Y<`jhu))~+mvUo<GdpPLfe_(}Z|i9(tU;_Z%eDN&zJVkK%5=YEZwc?`_W;ensecvr3jzF)3)nOl>RH7lnVm5zlued`a<oxBC(Mlkr(7`~V;LuQeho_W0qC})0*WoP&*!T)U0E=HwAg?>se{w>No$`6IBjE=N6)sVktK7EFAX;G`6wH!1!A1<hj27Rri<-kPvE@OBzeLX0OOpQTx$svosOm<OS3=&$V=Xc$F-71Nl+1x`fcq>k(=PDQ-G#XfCek!bbU>|5AKOf@W-*io$XO!k!o=paQ`t<e6K0+#Gbq_kPsV|Al!GtTgq|~icyqxh$OI!$L>LlB>-oH5#?kf9%q024B52S`yoKDlWrCCQ=NqLT*eJisszy8g@Bf1XH=*{vLW6Kozc9&w(&$|UzOZ6tzzEIEFw^e!#-WRtVFz7B+RBu6w~*wX!VGNJ`zUVgBP!2&5j%T)X<*p-G!u4aH=bnLya`m777|7V#P#=?C2{<ip4S(v@zA^FCb8%r#0!vg6#HRX6Y<s&qA0prO7`1V#%^$!PzQt?Lxu7t{pnZ5o8?^WEnf_c4#?^W918x#If>taX2PD1s#K90hINDV;R}8Gm?8u#2&+njN^GMq4n75m@g?apR5mGx~-PUPHK>x$#wc429M(qut?xpV`$l1TsxvCBH5!D5)U~MsBahkxWI)$;f$T%6QAf$MY#;0E?}DeA@Gz8(^Ep7-QbT@M~c1;qo8xrg6+mvYipIAEZ8nNH#M?OyWMh=9R*S5FNWL7tWq>uknXd&jpT|k`ZKqvg~ePvs}gBODPnzy(J<h@(I&{LME`>hcE!eGX0R%pg!WR8?KVQtB=IO+0X6&5RCB6~-D;V(r+4A{T`zw=G_X>6p`k5Bz-o-kJqE-3aTfjK8wv;<WuWq?uWI#ha*>3R#rb^ffOBlJS3vIlp0)yD#46?%X~sGJqpV*VHZX8lN_IGtD8x=P!Z;>il&@(H+U!TIBV#J`*I@A4@KvA!;}c!$Cuok|qD~`WQKv)vVv6r8?-U2@KFg;i6r?wRcdj1z(A^J5*k_Ula|S~ja@7LygUE7KJ9=oJ=pz<Nt_w)n;EAyeS;HcRM$DjrH}ct8Tgh@Ed8JAjW8|nlfxsG*QV4t*E&V%IL^BCRr<rnHQ8@8-NR%06g6_AWZfW?dh!8cYIZX&fWX%yRRqA*a(F|#d4Rn%lTb2gFzmonxk-WOH3QVeWw@=)e3w!)6C`!nJe(_e(Uq8?kh|C6?+#pW?Jz^DEflyF$GONL)xmR40AU+E`nTG)_mX+Z%U6H!5V8q{J2L)m$0s=@*cABKrSw(!9mhp5y12(^u5@}VT{@Km=Pr_28)EyYf3`5~7JR+F8C}c`$PFoJG>a}!NE@V!eczEY9W?ZPw_oIS~3lQ)u5)ruOB5|Q*Je3S24#&lDOjo@%95Px87^UzX@dG^wMhOzf%&0?lsuhH5>0(2^xA9fW0aM3Z4u3jzmh(MWCV3dmVh_X$)>}5aS+Xjqa4SWNI(GYGvfFLV!*0T{EdIDF;iAE^5<35eA`#S}-!N-SH-nWA@&#*GcAv8=@N}!rT`_LK-PN8WMld<te=xxdgIc^J%XOi*;#zhKFmOck#0eqYEGh7<CULNWu%W{&oa55jp2y<$^w#W$2d$-3$$ve{Uc6dn$j)zWKZ<cejVc3gVXnzBr@>j4xM*^LmCeA==YSJHzC4_d<L8ej0rlv?aD)h`SLMS3?L~P!u-Z__G?8dx0D?Uz2bTjH^ElyLJp1nBB^y5splY*q5s6WhFTNgvg$K#-IuPlPystCa-X#?pz{^`|9`xc}IZp=x1WO>-kCICZioF-Xhr|ivZdP|7B0%|<l6aSXVm)vVKiTy@=wBR6MVw4Ip{?BIM^tp~l$+ShAwX;7cFRxhAh+HDq;;`1HL=L)Z7w&YtU#G@Ho46f&VYF6j(V=k`cJ^ycL>ye9_=U2^;_*Zu(=|pFWUexhm&F37}}eePu;zMNW9cUD7kpiK%g@&`?rhp$echK#nI^vyO}hDyFf#qT>S@Ez13ix0i&JV2B_LgWgi+Dc!=BxOT1>J=V+@Lk3IiC>rXm-lpWQ4@?(w;!pZO)Alw%526gH$(Glh7V1<d)Al>BbO9wD;fMIJ`i;~DWnSjYG9o&LO-Uq!lTIc8;^RbI$jcf@CLc5|gT;{Eb57a=ZU=oHNuI^WR9<&6Hc_6=Zj<=*t0%|pFh?tk0!@9QrTKcYqZa|FXP3GPszN^>6^QS-61i1=OO19LKOhHx%y0Ps2eyonCRR>ca=g*h7_fw&4hjw3PAmzjWvLNpT5??dR9M1#yOsBW*l4JJr5CRqAXoYU9a%+mK;2Go@;hbom0is5f#3h7ryGRl%(Bgzb^s=L6DiLc)n+j1(6?87=g>WLQjc%x3%P}@s=+#mg@a-|7MqX#N>+x^FzjN4_?6xu{g?=HbVaTKqScB0(l<|0wSA_iGK9n5QutNn?rE6zu02|_x<7k(SBp!5SY@&8N;Uy>l!;lPEK|0{BOcmowTAE(gl*9cCCbN&jWYsJAR49Ya7+#euimIrm9E%UI7izWVXTM1SCC=HUjt-4CJ77){dzM5UWv4ml;`E*H&S8*zqC#(|#;|o<C@O>LjP!J3oz0Qgj*I|oXg8*|;@8?7Lz!G09&;cx`lLt#*RWq|*ZpPv<7y2>9hxpBY)Nx4l_AMA0w9IV`#(m6Y*a)jy7f^Qf>nEYY)c65ADybN2qKu3>e_#s{*+y!M#f*V!a3sMuTzZG=q0)mwTenzf;D)<)9cE<rF*uq2D<n9jG@yphH>?>L=amx0!7XQ;ffltnF-0na~Y4Egra*ppv0s(xv?9^7jO-lnurt~OIOj<))orNRjh-;Vz@l``f;5D)mvaod<sFxQeatV%gj1gB^L}IpyolW&h{j-!VcB>)0u!Sva7MB3GdH&#AsGPuR<t{7c#fnd=?+45~4I*tY*ziB55C&3Rj>^HH#NcDZ^V~H5$#?V!kAL*Oj70d9>F~5_;8%%tl>5n%95fG-wCVG2)7)QgF+P|N9V%<T0@EOx4z6-Fk7MIQzd?n=cXuJ&S;gq%D4@pu-A&Eqa|=RJwUa0V)$)l;qN&Ud=a}|BlS_<o#^kYmXayfXQSo0&D6o!&o4tQ)3pK1iU(_h0Rg37`aPyS)>hpX{LM%7a1iqQKcQNf(KW<FXbsP`Lok-@gba0Z9iR&I;GH=P9k5WOqkW4N5%X}r57)#q%pu6wNm}buzK5APaR+I_v6G6Ub@SS1{%WjB~j$ovs^Z#u@d(SAgg?JES~RS*1YTZiJ9f;p9&clCRWc2oQ+sOqiY+UqLO=8$brCLr>90d9&|P13nVD}HOkCNk^{`{))G~0axixuxxVqHL4eteUUZLennNJ$ePr<bm8XM&!84x`3J#iY>K1Ap?(?0m1=QL<iC9I4Y;pRbzWW!G0aYfCRD{Y6X2zvX#yoRTUO!<LTV6zDSyA>$9``kTyr${<N=5_`znKG4{_U6(S=g*#-rs!v8+TF!2hwv{D9rrJ;|A!FIx9p3rLt2Z^t_QFRB3}NOyd$``Kn=tmuA2X=3s|`i#Onlv+4gM70m^^j#ac+1Mh$pWTM58&ML9v1~~!$>v9A}zLCnqq0dWQs?Ll^c1Qv#s7s;tBp{8{&~9!ERL&8TJ|d&Zy9JC+d3U?kvzcPIa-3DmVK*b`7>Lvu(&cvCjf|!krBuV3q(pw~wO_iia`t1ZqCQ7|_1-Dc;u?55nPR~z*q7yhK?Dd;9v}v6!$lYC4?^MvNM4HYr(02XQVvMX0-8=1eCA&zA<Wl>AYRUq=gQdGWjJ(X+Gq(W+DeZQLMF&zsf$G*X{&SQIozb-=99`(h#l!=PHPNh{wO*~AgIW7V9+Q0-@blZ7&@RKFRCyCA{LTgamADYJ9Hh;1%q-letEsax??bEStG}#>pqNww~8rz@`b^oa;p>zI0PeW9QiHb_$DXv=I{b^oPA(WDkXU5>rtl;D-HtPeKUoV9I)NSTe`(cLtvWROn>T)T0rnb0Rpi=J2Ex!X#85o*pgstoaP3(RupuP_2&AqgGD(iWWH(bJ%7M=UMBo@ar}RSGhXyf{(wxWA~2d};_W0?e-QK!wY^Q5PYcM<1I{=|=7=ALFlsJu8;Hc^1|jg^R&|L5D^8Id%kZCrBo_K7K>W=%kX@jpm|zEslCu!wMAe+lzN6pcS^|o}DJkeZ{DM0BQeR*ND1FJ08Sz0(j`YYjzRR57jGD3hp#Vs<(n4H<Y9*8w`W?StSq|6{tvq!H2dsQ~uPk;aXuH{jG?iz<!!2VG`&v-5{K4ZMGqE2)LxIgG#@vP=aXN$>b%zf=Vry_+z85VFMe}dsDcJor%7;E~c|~`H&c^@wGPvUf0yQE0(R}6M<F#p87~pQd__wA(jxmntWX%PBY*d1Iz>dWP69FqwSubJNHO)1{KI^X_A9{bJ6-4R+r?@rjV?)mJpaIhH52j>=WiHkA+zGPAmk&CQ`d$YwmB@rT+B|3sr|>nA^Ce1lo_Rc~36>o&VTocUzC!G|gLKl%9Fl(;;I)CKgzZY4!v;-~XqsSi`@bUh<CiupaQb8;xw5}DI$+*^8cA?CJ=f2Y8AEY25_}2On%wyhbR9zXxXS;KORx7rC;+HGO*!(R^W}BaTf|-~ZDPJWiTcooM3@ZB*jgWS8Ui94vv<MS_ZPO6e#flaB`d2~z=S3Tend2`B{3OAi}Hft2x|R$qFBtjYh4eaNOXR{A*eA(pPcnmtS_jF)Muh(1Ht}Uc!eRZ)tA2Wvg456d$FDgzC+zlvO#2MsTso&kul{D#_D7+R|wiXQU)Md3=WE@RNTqQ+=+fvErf0yP^*>sz?n1}Z3=^}nrm%NirU`r-4{b}|9*hM&<VM}tg;UpV`>=ktSYHdUaHVT9xw(|`{Nv25E5w^gmGp5fk=XNAQ1u;>t>RNEe1}>FuKkt1rP+~HG*zVg!GWa)xL+p7^|a#EY<&@{+sB3>8I-K3Q6k0R=(R?XSs>Xl%?qxA>qVZ$k1Z48E?8m_6umKCZ*@y^seq{0Pg){2D;U2PQ(Ez6zJ63IHms)QGzDVUk{|-=cynLQcAjQL%+Sjn`KQsWE2|u#rMQ|1#p$r4a{K`kWwL%08rta1D}AZ6{-1q575gZ{kEh_n!M%aBIg#~bINM+$CGBV`(0EbNVm!1W27;7TsAXE8;Etn3hu*AHD{IJW`9jq)H>0CH3*k&`U{hXa?OlaDa8}9WsihT=%f>yp|{3!opGt<1OE52?UEaHd3pk!a67hofr*5*8S3zx!=PgOG(i&b%AT_)9|DEhcMAma$k5{AMK_n?D9Ivi6%B+>*0DlUN2-~pym0a%|MaPTHt-10m$yO3@8&Wjt#qrq#HZyQ9+p<ztqqkC_?JV{QPGaQ(>n78%^TdhL-}#WFZ*ylF#UKFSMpYcvOb{SZh-B76<-$_;ksDziSq`ZHE+7@ap!{x+38RZ9NNI1`B~K)hw|58vrqbTL+lQ<OFq)B%@*$(TNf^=r`M5OI2+6}4a}k4k6LL+olFCV66RW(Lr@asmTYgrWD13k9<ZLT2jC__7s#peQUB_o`@8bsG5nC+N>W0`O$ynr3B{TzPJzv$3$uR$nY%|NbRTzxTRvo^T-!S8ZR!u3x{}32Qh?pEoP0=x@77%&jN9(LmciJtV{O(a(~YD#KU0lQ?;gcLJBlAldC59PT6%tJg<-0`;UOHB2}9C=$pQ1`TnHew!JFgs(`!YWUnzqT7ht@rQj+y6;0|~P<dakzIF*{+i2<hVPV)X1hXQ__w#xn77$IGEovJO7G0kFj!=o^xn6TWj<gL%+Sbu@M?6F~=r6a=h7w1vt+(5LE_k4wJic291oOl-eQUAuViZE8&h?hcj6uK0$t=t^QjJX~;Mp@u?3-vBwr)i_NLN)5w1H<fbN|jGN{_@xVP`S;;N~cHjPW0onU!_+y*?|))+P6}s3;Zx2d-35|?28IVa&y62nvb0%MtkI=#gqCN15!;SuZ%wDwK{TWNM4H5Q<vT`JB8(OaBxfNGKg>tRkNU?t`sEdW^i$l6^RG<dZzy1y;qi39E(TYMk<0Etkxb5di?nZUaS3$0i?v(43xiV>>8Zv9<kjBJL$GT(t7usaDOIUV>7(G75+N;pItVXZEi68RK{$&@Oj!c&Wd%flVTtn3n5Z6OC&??2_ho2Rp`{nFeP~bYj&wa;v~}yx-1G`$yE1Sj19d1xG>s&R;pKoQ-oV170xGsTr6RFeDiv8JJUiISgJsz>*A=`&7uQFut7etrzo-m=m;6uC;6&B%V_*Bgih_RJ0i{O^=w^Dq(biohjC_lUQ^+rmr3Zpmvah#Ethia9WJ*y*M~(|aGB3U)%*Z^ve<?y+H@Kp^#K?Y`ie>UxG0q5q)#y}O@0Mt$pK7Wgn1ZBK*Z`WLsBsFLxj7d%?@RG#3Q)g(^S7y!z2<SyNDwjNm(&nl(b!u#7*9ysi-1Ky&+>RllNy)H6$i-tlh;dIWL=$3#<*wG?Ya)=-o`}yZw9L{#zqSd9AqP;<JFaj@YZbHEK<mdVLKBM@W0T&@cukD8?wY(A>BR{Hjqb`H~S~ftEPTSIB%<<if3@I8o^*Lj*IYP1#BN$w_$%wj1k7n-8j+nN~RZ6v+W{Fa{BtiRsKm$*@0{3cO9;LM@*#BZSJ^3=2R-@J1#ugm|JdC@p0^)H!3=<>mJ?rFszbOU7f3Ra8sdXQ|<io?h63E&kNZe5>)ui*mff$8?@NFot2;gJW$`Fc`{<tmcF@AhsADB;}oH8y1)DJ9W(uWWYsm`^8AvdxvMJcUu1||H?(iC6ZYXF^<lmR$%Na?oB%)&7%txTHSjO6~mv*a|PEB7zU9BG`hdPHNO58X-cKkyoA?Q91*m`iX_=%UeBAmG_uTAP~|E&%fr-OCi@VPOV$u`haT2aMot}*)$;vf_cK^;c{g8+`;4oul_rmBhWP?T-?hhUp!T)Q0zTfgt+f%NkUoCkxB$+F`CbUkNKMA4>L1<J|A<Rr9V`8)B6Nn=k1IQds~t3j*CSPlemi}_)}EaF$O`w^#3ejS{dz$K^ZEOmI3LhV$sAsevDZiO7Hy)C*pkV*X6qT%3hT>%1z?{j9R!FPZ3hX#xv88Ci4I?Q_^(M586cY+|G)&OB8aOwH=r-;;<bTxNTQd4Mvf2FH%mg>)Ty$?87%!+C;%omXO5Jd9^$b*hV%&&495LyUE#(OG#0e=J9b)LIj)U6eX-w!!709?CLl`Os6}~V3ELjMivkp=#V{f21rxerCdY0_zGc8|Iv#0>Oxa`zs}GTnl(28aHJjj}%HfL&=SrMx1eUnV3wYibn8w5#A_=G6=$v<CCz1(OX*m!deU!Ygq^gTT0s$P&YzO*ji<Un#y^po)gY!*+oka9&l{h0)lg}yT2_+x0;Zz25-Kd9JBgQ(PmPJ#LJbjPE2>!IT`DE#9Y+bn1kJopZH3gG8y$|!tz4|o_=SrKXL-nZRS8jJNG1B@(MeN#0>W)LOy<sz~%6MJ8aJi*oj24;d`T(`E3-oJ-6C^_9Xuw%LqDvViK%GN4ldi_i&1%V8eY_Pqg8^-M1vj&{a(W;W_si1aS|woe>mjsMmb-V<nmG=A!~uJ&V#~^(k86C~LbQ1I7YVZYorw0pfR&2vxy{wvGmI+^G{ljXN297}ZAp?9)-A`cEE+F*EH&1XP-k4$xQJA19RFF$PQ(t|;!ksXqGi`vxyL|UamYw0O!+TjbVs)YUdmh_0}S1LPuZg5tt2hlSj1b4?nHBVSDkM;@lw}~3#TlwPB&{<NABqolL4{SH4SEli@AdA_8?&dc@?!^e|G-{z>t-wmMZmwZ2(Q?tHoF@^kD4wqgg!NcwIW`2}K;phK!u{qayvovIuB9iyga5xxlcxI0ruv9hh`Av<?fe1TPdZ#Y)83v?EchVPe*vk)(;MAaqeRNdLhgVn+^{G${zIYbq4bzt>lIdS)=olwoj>a_I$eXhJR;uu1+?E5iR$KcylHXQy*YXx27bWQQwFXzrJvxIBt~Y|bnIlPk1PauNNHQ@~ucAXS&SF47}|G3PeNbJC&uXoT2L26CLDCIO(mk~F(&<xjgjbSg*9=<$dbl`ZiS|D(<bj!U0<<aD6ZS5+VtOIr`$N|xtLEuk7HVP!^iZs^=S-&~Nq>ap}(L>y6ndX?6D(sg;mB}R{m^tTXzQCu>EBGnyZCeu#uFJZq?eoTu015Q!3E-Z9q4sht*((sr;(&=|}$Ih>pH-a|lUUn*j;R6{TKDDkCO%g3?YP978rO345jKXwD!a(IlUdeIlQW)g?KPC~~yglv0EOR;g2#b*J&H6Mvp9YE)R*Rf}Wo0qnO^^r+&T_|744VOa(_azMC{r>BONy#y1{S{5OY`y^Y#7CNT|s=8n@;7fd~tVgkq#&?`2zK|CN|e=fY&KS2O|j=OlHU1%CfbP2kc&)6}ua|%Mx_~baiDstjfq4q{2%i#&aQtbpa=9p|yo1?w=9OBSI{|at#Q@mD@o7VvqeG6k+_F7B)jp<@n3Wo}6e|nIL3+I^jC3Z@oru(2KGF>A;v)H&<{UgqW&_Ok3*m7DXYQD6x;ID$$(YamB?~aMnVpCVq8sDje28KZO~Y&~mfoJ_!ItkN5vtJA9rDOm*od3@mJCr#!qzUCbsew<DL-2)GsvO3~%A(lzr1k!WDrAV%=3oHju|u10J13oB-3eiP&gPJr~5?0ko3IzfwA&h*d-Rq^CKVpw-L+}fUfZ%SVLdxQkE-bFjC`=6!nI7K1-5g^;DmI_Xb&LTTwN_M|G9&W?_rEUOg@dTy50(E$3_fbZ48&i)cKKPdwb<XpGy<T$JV5SSX#B5LLvrjH<7+DyHGnj-&DbDz3+z)}20`@9HRa1Bd(YJj|quMEqvDj<Tb%0N6ka^nWBDyQfMQsKxEC)NAJBhL-6Y?e{VH=gJGyzxFdlx|18Ee=ock6HF;hTN825`N#WvX@|4cWm^XYzrR5AC&&g#E9|8QmLyS*=KI8zkZ3d?>wDQHB0b5#F#M?7ryZo>qbbNCp*AG(W=?^k<Z(izyOoPDTK~nR-qex;%6^adS3uc#gA78(m5y$puL<dv{3wWa$}m1Zt4CK#n4r`RB=#ag!DAgO$~4cRe>2c60j8Kh{0sedtAD^SVfFKPnO5?vL!31}>Z~+ki!=0lMpyGYBxyG!czJ9l7Z%O~3^1F7~wGYH(d?%1HYBE-D&Pb)}q6gjrFTIKc^^+<9=}z!yps_R@al;*rw#tv6I^Q&hR5=_N}g!poRQ+lG3sNgY0yE^&fLK(*JTR_?3oB7wJB@Zxsf%2{7txs&+^=^+-|JN=m!qssnaZf|$TdNjrI?IS&o8>MQ|ewnB&a+3u@@}5PvLn5nvwzq_yBV66Gg&0<4MSnq_)Qe<_1qIU8jLb`So*#;H6I1$PFV64%s$!3HAbT=g7xf1{REio`(j)Q|KSOx&O_#`7v~UhJn>g+Q-)E0HaAm&Z3hzgP*dubAZ!v#ilE_iX4<2RE&?$gbq}DqC)0r*-%C|6N51_pO76Wu1;I4~=q=1gk&HoJ~u{f9~0I}h6+7eCee_IiF8Z)|?c1+%v5G(J1%(}+XfWUX<bgcq_Q_ntJuBtcnQLnhVNU6m>;Q74R=Ge|xt`_)%pel0u3VgNmBn_lNftn;S>Y6sF$tfg6e@X$xe=6E!wL<lYa8EE{x%E8f0<)T@RaQu=C*B|C=6DRg>2Av4;mZXI$8rWxDciBn8cDD@&kT`<jG^1?HF>F`OH(a9J*fxRQC^VnVYXzdM@K(4G8m4+^ZG0P5;UiLfXzIqh$DaX5A>w*yq73QbK&Lqb)5!@ihehoXKPpf;9?i#?Q}E00}??EZ5tnQkNU;5y06+uKxsl{MoFA|bh1f~zj3(qJ1%{KtQ^ogi98g5%9eM9j0-J%b_Nj1SQ9)J<oAijF&DYkCRH!?g5lQ+x)V<ViETw~E%eJ0!X)E@=CT55-R!yAYq3mAkt-?N%<DPe{}yHgIhj5#=uh>Y+chz2<D>)IJ7cg_fMfWjZevSU9d8?OJJ3+D;z!D;HYE;}t3M*oUv&Gzkk|)xA27X}BVb!x&+exFiOb+X2q*7Vm#P|F!Pks;StJKhC(sC<J#8sYZtRkd)9WEj>F8en73Js;RU*Lg2M5OgP{9LMWlMDjHqV+0?j1$~{1yh9YyIYXTtgF)?o5x0uq<JT!4~#tIO`;{YI(4ai2x-HN^r73A$IM*a2&m&_Yo!R8#Amz^-!mWBSW1IA;7haw!!KdN>M;Jc|COLUs>c-0D2TWi5(-Z1raMw7YJ-Aa1lAn^AC<5C-pWIq&ZtIy*A|&OY?|7%#P}xOeZKv_D5W(^-_I6f<)Cq9hl)J+5|@Q=6L`bfwMfkd@n3)DJZ)=n^EdV_GP0pP(<%#;L>6tT={`}&m&fZ+)oXU7uVoi75_`pIJO+=MAS(qnkF!1jsO2JuVHL%>ki0Ze$>$b`iI~cKoDz+IsiZs0KnZi^pwAP289!%sO(C%5h@r!#thsaJfLKR=#s9QwQBBeKD)WfBvVQ$rQEJU%JJU-0Ehrk0bc=P0eAuX+P-u5FXuxj!u==-4QGPFA`>so2whg}?{y!tGdoxQ_kJ27(Y~selAy`>`d;<_UYOaho{v>QA`pi~D;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow<%mfQI82tbD_F=N!6!&sSZgmI$gcap6ovWlM6!{pm|>`?BR`gWt5@H><0@Hg#(vsBXSwFipfJrc$)sHht=z>Ner)ce-{mIwSVz8bS~$kvBf?fBl~4^Yf>?mG3WT`9X(?VPeIl+>bRYJAcmyyWK79ub}>y;%F*jcG*y9F2ykTT)Ku3{x)~_cCAo%1M~@vo@Pain4mD1iOWJ$nM_==ECX@DGOR)~A(4z|rE>k{4Z_ve&dsfUw|;iqpx@`S@nBr17Qi5b6@XPRh_+3_sz@Om7a<a)1{!HF;?g&B-&s2~chlQG|Md5|?`6I!L;rqXy?^ZsRW<qu__ziIZ4ByB4|^!2!&oR07&gt1A>7t~*L{hq?D32!th?-VN^@PQmrM5b-hB7ue)j(;xoW9s5hbu}L!o<BD3FryxpsZd>Yw=>oq>R{bM=QX8IJrqb>D5x?O3?Ph<_hpg{z74Q|H*9bFHCKl;8oUGVJ44AlB97G34jRuGR6|$FBRINT;I$3Ijn^Fj0a<lz<afh3V<sooli?{c!2PC5sofi5;OORee==dEslmU+4j<(78NwvBV7f=ew`Y@4fL6LFZ&J2#k`HTuSP)dj4v<a=%z{9{(xB*X!)i-yck!pe86XjYPz>Ury*4w&ptcJXhZ(=|V>%psEQnsGLHKdJYDw$gs$lR@xu3!gY6c-evU=DU&l%fk9*%P9|1-h4L15ZP(AeUAwQ``+j|900Sx$vrCMs`;_MvK3{#_;HvVv+W=WOy{8R8Tp|icu2}wMx;8&&>eLmXvTLVn$H${EiA{{)ZSS2F+W2_H#uAe;#0y6Qfo0nDH7}Du7o=cu-K2tZ$-ILQR!$XksoSQ!W8$S1X1i}oTax>+zo$^d!iT8T!O$>IUxie}CZmwhbqcpfpb+Te!+ZkfqQP8VyVsvvHZG(%&NuZr)KONa|0s+mHgwNHe+|MErZyBC28sw74g3h#d#)+;{)}tgYCpvj*rKALaQZ0_x=!}LT%{aV1e*D&j0Pe~kl@cQ-IFdbG}V|`yQd-+kzJyNgGu)`*p*=zO~#3vZ}^=0UTV+4p}4RK*hL~jXxejz3qzvP$0K|cu9UK<a4Hy0!~_jR`E}JTy_2CUh>HL9^$vyMtE4iR1O<kn!VSK3rY=fHWwBZ?t>&Pnl@<qsC9&2DiI%OjM5sz)WUaQ==!$=_cEV+sJ)shju9^SIu=hos?#pI^qNt;E<tENuI#+!NyL+K~J(6J|^dXT(7fNlU0)+P!nfuNQ&54{q)`~QVo*F7xCds71VKp4sp(hU7nKU?%9J+dV;8ZOEKn)Khsu`08OY_0fXr4x`mO>`#P?`V$TFc@XX-FEW;}mi@g&s^H2UAERO-hnaNcC|jO-!H8Po6xQ$)mLcP7kI|ll+@VObs6ZE~<>fLO>!Sa<Wbu?SaWMX?z?`4<-lG=~QJ*OdF>M2Z{51U<$y(q-BUgql}mj{z(T67Luss251(VM%GXfeJ*r76le_}6xnE$3A4j7vZxC#pa6mi7%Z41U}X|(08Ex)sLWFN$n+6;SRWtp!|F8HY%ns+g{Bli6nfBbP;xMFL80V8f`Q2{Ffz+Ug9HOC&n2yg1{E?>Sq<Z&qoZS_BNKTviRA%_C@N0_NHpqnJ~|*E9UveTNCon%O<@a>ktKhFxA)s&^WJvq@7soeFd7w1oC(Z?PpN}(IMs&&dqO-UQer#|$M|*_u3<C=yJYTlyS~5KASsy5J*Smc`?S((R!g7(V?CY<4j=sP2VlSpkEda4ZqL^TFBr|H^N~D%LAWR=%)*7LZZG|qVVM61wPLtX%II(r7z&Dn=6Yrfi07;{(T>M4gaZHs0OO(nC>V>!;xegFRaz?_OdW4Ma_T}Vc0P?eCuNZ36+>4p(ScYvU<{iTGMUCG4_|(Zp>_=>>++Xbfp6&SQACe;Df@~Y@f!9t6S5maD4lfN%?&p7C=WE*cwk=wTaiNT144x2N6BRU!U9FVfJ&OcumUD$Lrhyk3?n3$tZ8_%o+=oeAViQI{EAY|kWPR#W!W@8@u(#@iHR$$cfu$OUJJi*Sfo<n-q2tQY9RDd!lN=nsf1;L8HjPkA1Ek4WYAbnoxQ`<s{+h`WDr~pQkEO>!d5h824#q(fhf$0Z-xX;j1j@KIAEy!L5k<-ndIgNpU1~^LXD6CK!dmYE*C`0k~Cb~rubB8$@SXeWi)%~?tvAH08CKRctFtT$tWt;(+Y-cQV(mexzICj&5GZwIEZ1Q!J)b2&<Vvn>2#eDQd|!z>Ytvcnl6wP0@j2Bj!6zt>H&c6cH%Q*;JD*?G7y^tw=9Yg`FS^V*<(yjmyjI|8Ajmasjtfx2=K3*=YZ|h=^az{qY{>AU3(b~U_E<(D*H(RAvkMdL>N7xY(SBU_kgQabR!gJb{^pvb@Ak$HS-cwvS$ZrDmI$>XRF8X=ml7zk`XbCmdM{~uM_4Z7k@?p9%0bv*6zh7El%$>+9*q0otP6>8)$Tm1_6Mx5Iv{8n%(HqvM%!ydfg&pM|EU#3*${CnxG=Zry$o&wRNs8tZN^D$=xEa&$MyIBnCYwr3l6F(v5QM7zUNCded-_qtz?2L^SOtH3T$T5;9*KoX*r+*wRUYMd~Mc+<VqF8muc6Kfo4JM7)xg(No!qK$D0deQ?NV=^DK(m6vj|HNBTLN(DZS8IyKj!7YpsJO;=blmfH8zqlnuJOxjO^q#09h0jTMh9(TUP6_6veP`_3_J(31_lRh<-j+#{L_`TPa1kZuadaTb6zUYznd(40QIlPfwSm<4SJmu%$+9kq2!yPn8+t5|F01Rc^%517RI%2^Bmka=zEmdaEdXs@5s@`D+~VE)E>mhw&hQu_<<Io~Q;sBwL&FN!p~_cGj2(}s9urcM5)P@M2^Sr4pV{CVq(?cqyYR%x0~Vm9YDGtnTx{b*Y+4EBzgF#>_tUskiI#C(Fv#s|H|g1m#f|(pTIovpC+=K^gDRCWffbbxl1tHcPF%5p!o|qUvpl!-*KLX&<4Wo3?ZttS={+^@pW9KkFt^43wxIGB&O<^|n!)5t*fKvIUZiK6i3W$N8Z7C2eud#}n_MYoy_xEnPPI(L**PD8SXSf~JO3wpqeYWB6Vfn<a0%?P*Rw`m&))C`B<9(1WUhe9+)&i@RY7j5<@H&i<=i6WpQa<15kgHpe&oaVdr0jD8;Ce$0f3#)=aXe)UO3ErFTzH>G!%dbbzR*ySJt;yXv=8G@D|sJtE>IKeAM6eS4AH3Ac^gj^||mu%)aEjFpLaAE2B*vxD#lEtm(P)akD!}tz`xtMc!ZZFGs_v>~#d+1nym#xg>DisY5bvmW2#eWv#UeW@vSqH8TC5Ij6r1Wx<5feK#l&vyk0X*%ySjRm(Iy%jrFoEk}zmFPzn<alBVyI~ylH-=jDRGhbzbZ%o$pzQ#cJVyD|5@O1qgp(j0sbT)^mgSqP3w!$Yd_Q#=ZSQ40mEt|>Ss-Aozg6<ewEPm?W4|sb^x{U{ig>Kj22|9Y{>Ivb+7a+S~VQy{5y37Q3%`5ZuhRgHHMLh?I9JaTImh>!`!>YSCO^EX_U&%{vFG!M=S0JDA2fmCMzc~e77-f>+)dSwNcs?vAbYJF#nQ`Gdt)M{#;*15`^3HD&#QW2`ydlTt3eHZfD%<je!LU}F5n-l5Tkk;pY;0~h5B5m3z10{gTv{tLK$<z#7&U}M1sBxgSul`XGIu8m#xm!PO{eFe1RD5IE;+ah!?jCC{3#!{C?1h@A(Fk)<fn>=0DS*R65OF#HLtLnO9z#)rN85Q;nz6o#n#oI(xS-Nl0(9{&Xmyp?dTBUs&V8|m`~LvEE??kmVB}v$ig&rls^{6P%OMG7Z!PvYdWxq?TBsi6WpgnAbi`;_{EQWnR~L}TvbBz$<+8@P{N1<gY^FANN}LDX@mpzI<xmmj8OU<Nd+fH;TC2}4m4rFNx{1HvDyu>IsMZaS0eV=3iqoXGV0{RJE(IPZiR0#DNs`k_tFf?A=cP!*5q?1N7|izuWRS91jsL%O@{Vm?(XS#3=1X+Jq;IvV3m@xTA|T|DR32`OD(shStc1!pvD+7^hWJ6$B#a9I0DLZVD6MgMTE%`IO{sP4BkG1d+S8z_KcC+?{HNMTZQIhp+s03&R93!5d&QMmI`RUF_ojYZYo&(0{2rVY2Ww<hZy_O>otH|!~Es*%y(U;>^NZDY7)}f;_}i25}Bzbd9i}4GoncD7}w^vmy3_79jLY9C^+|8O~4$=ay(!LwHKq>%<@z@-V}<L^{Ce{fZ=qYA4YK`B!~T7um5R*&?^d#^3J@q;3v1Ze~X5%17{2{H)~<tA=a01>CS7Z?SgmUrHL4+rx47u9+AZf;F=I(rC8LROx?*QUl8=>Ij8S<%zvn(#J5`w9EZwmeVnmjmt-KtKdenZkDcZq(~S-WeMAzo<~heR4p1%;&`&(d<u{aFPp$LolU7hJPAUWI@JPUtQ+%FOUd5T>b}Yx#ARCk0@Af^}kW8cMwQRSl(;_zo`SAU(DVs_e1#<iHP#&`y_@w+1!;3jW25R#{78a|c#|Py*=;RjXPch-txV{&;JK-8Jyb9^rRA_?+iVUMOa&bR24E|JS-}b*GPG#mPPzknHoa=Fg<+Cf*fyQn(XkMEXAPUJy70c4>ZNtX7F2{<PmfGuBgP8{f6`$#JBms+;m5(CP!k!Xq=N2t*`ZvKkfEl1@(ASRc8o4X3nt?_O9rxFEvd^!>!}9CkzC7lAbQ8Ccv<CWe2X;{g>4tL+_nULNG&*Wk<rF3Pq4d!{Kniemp{l>}r9@d5%V~g@OVNv@?j^3oUtSySM!Fjqb0i}oRaQzhUb%Twf}-gFptA53G9f*OUyLh$y_`rH$j?`gK}pUftj$B*6{69Y4oOxmrfC#Bt3M=vvGq9x{RHEay0S=Q@+o-?=S?PTfrJ?^+6)r8Zrb-9suX_AF~_lLzLYiuEe9PZEh$V`?p90KfQt`SX7E1A?oJk&k|~9zMv5u!))wg|_}(pxP4CEVpHn0=_8UGiCFe|STOLj^2RsISb^!J!wPNM*wg%WubS$@}#cnn1<F;x0-;VynNe(<$hFI3I!5=?snope;Q{D~!EoW3yY~Y_AQ${WrM&amhYtS|2W)yThD@R|}R3*fr;#pP+3CE@)unbhTNymI)<WFOmFPB(Ce?hm2lVVaJ@8$%^X)#edb2J8KdFz3DaAJ+*EViga(7X_f%U2X<pg~}d#*R79zu-s}n`sbHGr~HlsoViO9?-#g0C?AR0gzlK<!RopKm^wvW+EL_O^|io{7C|AnlLAPOFpZi*W7~YiTubo17Q(zXsidEMq35yW}Qbe3RXRZ)FLQ2X02c>?or4;`C`W$;1h^~{yk;Hq}#G#>wzHRuOO}0)SvnKF(?pUcVcfQjT{F|pn%H9ssL~NbwGn^`9y`ql1mo~Iqy<9x+mfON-p#P3PkmeTbmyL4#OocF9kBC#BJE13*lSeznMt7-DYM?!_GT1?*$osmZN=;{BT(BbmT{MG-iN<NlTsi7cn`+_m*Ufl(=<g6<`803$;j&b2a;u(Q*5Q{#3i9TV`RLNv@@l>Q{;YM4)zku4OeXoS+b5j&v474{X%_85QR>E*DbgBBh7q3x(X+`Gp3nHfd9-I4o~i>u{MLe9IM|r3YtBvM`AMv`HtN%#$BP-I1;Ly6~|}=mtVwxR5lHi&E)s6>1?^AlFf(`kiaKSXs0RWxpa-Q~5>RMNJB#09%G#D@%7#k)B?Co24|4GdYyaeo=|jtrQ<a-tJ7;LZJO!e{7krEJcfn9(iWTb#fW#Fiw&)ZcBRPpZl4Z4+r8u--19!U6c<M2sE{E7h!<y<K1EWLsq5ACV-JJ(bS_%U64_0IFj$5{sZ98g;MTg{FJu#{O?Hm?si(Q8}pnk^w5%2M8}~JwV!Dg^yOI;H2j-MCNq_@7l<}^8~2+y$Je1ue@IiN`bz#;1z5i35q5(`cA}Phc|+A@pa<;G%=a!f5c(zdkztHy&6Kp3`fhXyG*J7%w)U!}--=iriYq>W>1OyC)6G|yZh}eHz2e(s9Won<NB}h9CyM=PPx<q>mb4{C#88vg`p;7%$?nTvbC>sx!%-4G+;Aw{05Nph^%j#A$WozY{tJcW+0;V6Ix`443l)bYW$0A4C;r_4wi8p)zu}=fn#-xAu0bkBMdFC}-We`P{N<%d6O|T9)2D=R3N(VoF5UCh;7^>jOz=DO>kuJ^G&=cXsBoWgZ>N|iS&o!eX^c+&b(vc?AdAP-fuukkg5TNB)Q*ro;B9}uVCafBj#~BaRHlcUG%!3G>;OagGSCpT`Az)Ov=P)ZaN8<3ZXVYsq{R%_3Nvmu;%_icTm%Ujb_AA7q%s*f7{hDZx=&8gu|L%pAd}sLWZzLY>~|A>9Y0LsDZLoGJVA+}`z^q7`O9+JSc`JWYgW=>FJsv-hlXQ>om$0kvuD{w)g%oKje3z`hy}@7N*D?ZLEK)gBZg&Xx|a@Ov$|>E1hQWE#)M%4NCA;){G&f`6Z0{=I$m!S-gpj8>)Ws>Ls^6i3r%7JFFHL4D#B7}B<^W4q{DJklGL!Rp?Fjfi<pOY&clCWh0#mRs5Wd^f|E)96mB+YJ#lt{76ZQ74nXK*S?sdd7dMcJai^_=vxI5f^jlRbuH`1%+LAt<1~T_Y<7avu!z_rbvJMtaJ_7hQj<H+=c}HTb>1EETCa@yyY&-`3K~~}+>mN@y0jaGDN(c-3TviC9OE|PZIzyLZwKUK<J1LeH3a3sdPwo$3bmRM*V76V>*PTHBs2y-xM7IuV8+7rY)?ribR8<3{!w_P)B<_jMp8h|-p`G``<b@pQH*oB`Lm7<^%NXAC_p~@{hLp9f3a8peMS_l>v$5qqN{eWx@e`GH$D#O%Z0Z)bf|!@SB?>ABlDL~7!;muK)a}0vne``}c$A2Yy{D1qhs#_Q00~>-l1?GxD6)bVQ>=#n<)e>X!eZjG=W<^uw^{%WW!LE#bp4v;%+xw?MvH9qVRfw>R9>2XR){?-Z{Vs=o`taM@%mK*`^m||wBB99S_?0EpW?1!Mv#uBH_hF5E4?7UEE|1NbuCJmzfiz^|JsfKJq$El@MRiBpsZAfShZgItWJ5A=hj7)76#71^nd&6(Xy=ummF*|@mM%qio6Nea`@Y{a$wD3^i`V#`%(iCD^x22wkA=LR96<p_RwH`VtAlo5W7?g!{ARMa7BVAW79Vvr0Cj*Hkqb~tm|R~+I{&{&M`X+aj$yj>)Cv`Cl7B_Xs}LSt$3Q=l1B21B7gv2-E;X%;TQ+|oeREqy0o%yYu2kFROMuAtp1*)h!SGG?t`0&)r8!(Tu#=9V8}kNrJshdSoMmd6&(ghvd6EG%xVZEARvGf3laLbrMTZDbnNMh1w9x;z}H8J6E;T<qR`%Hg`JydPYqk{2bFy+c26NeG<(W})nA0ji$7qmtAsj0KPR0jFTfV6WB-*_Qz;z2t!B8_0!-4XZ-KL~%I{U0Ai=H<$8pt9lM^Rz3ll4fRaN)50G5@NpS|ftcWQMexGd#MaG4ic7+}_M$!;;WIA1xNxnUJi3m0hH5M?Wu`vM5}BJCwubT(z<J#kPW^8Q)z=ok3N^f<J5YLm1G&V{Oty#xC<mCl*OA)182g2Ugg3r)_)m^XMy(8kkyujB(?aN3Av{dYRf@%Fv2LPD>`jNWPPOFg0;Xb<mvGsFJOJhY?Q$rMp`Xek(yzZoiT5U^qM$i(6N8NPlg)dL0j`b6l#=q%Y44=D-?+`sgs#3GGh4uLtuJ^FaAhc3?VH|_ildQ&yj^Sq+DSWFxQE(pF-;u#(^MBftV0=$mAzeEyUB_P@Ax;><|yrVCMjk-Qqh!~JZv0zNpbwMjTm9uPk>48aeQ_zAehrvZI0rddb<*@LM?em&W$&(vKb1qM!h|@}$ekh3za(Z@P^m<IK!*8kCNc!|e`YhkbipZw{tkiz5)ugMc?|lh3F63@yb4Rp)p4^1F9Y#E%-)#oZhlkTp)-Dh2yoCi}zF7^HIp4aKV9Sh%#fS9oy(ICECXO_(me0<W$FyHpCql;3$o%AstzY}5msY7Nk;h_1N2)uFSt{7Sz@8|7c|K995th}E4O^@G$-?-~b3PE|r`NMkoFlE`A%Q%`;IMwhYmAJDzQBfOiI6wnW2X%X1a9KflTb$4*NG9#YsLsH>Wz4l)dV!h)qwbqe#u(7iVPYOL5%NcyE|QAX!ol%uoF(<>H|xklolP+&<j;YValFlsw*hY0Oz{a9wv<_M8G8?`U-aIqzQ!(1iROe`1&9e>>7HD*s_z|LA<GWm5v&90#F0^P^;1K?}*MFezyedC+14(Srmd9((=Uc=L@bp_?iOSUDYKUqIwF&ZHe7l4YkXD+y|Zozi>0&_4m8<1#c5LfS24c0Jd6ICNOmyAOk~L7*qh_3f~cW%B!lWePV>}$?oo*GBIc}2}EF^!4d*a07C#$0QX}0fNHI5O55FQS4!tf%89+)%8~0>tU&a5fsVyGak$ff^D<G+1d~7%>O>(zDCTVP<W5w=oY(Eu-*RR}6=?HvjGaw_6)R_zppXNf<6-d6-tG5uJ{oN~_330fWwey`MsAqYN6qII>E~Zdz3H^wcveX#erX-Ilyi1pjGy9uS}nl4FYd4Y?$Q5#cN>0X&6)B+8i@It<f}vwjRpNO2?XQtm^p)zg@SUm1^6}YMa$M_3dN-&ijz{a*so*?N@5{@l0hVgt6?mPEVH}=G|D9NNdXs)3T6^8(Va~KRle6c>2!;|ug_~Grt?xsIT=R<wm*+@A$&r($!iIoEmG@+ZoROh@?*$(yyyv|bXDvQ=8C;u*2!7t`lE*VEa3N$7($)T4T3uC!YG6zT9gDy*eRxv9&073P4(Fnm2!OYsNQ`J40lEZ;FcPoEtaHFS8QCZQ<j9kw;`eWBETpGeK9r>8=4jAJMiF~VUtYSH+Hi=>Mq($N-A`Y6DgS3ce#kICdR|9A+O2dElDo}hFyebs%Bsk;HTPcS!=ppph8!`8k`!v_bygo<7$Cg@{yAK&!2`4<)5qfg!5b#e!u~Gi!pm-oK;+gZkMEljp6x&(h$W(!=|CYwpbK!M%7b|is49W+4NOqq*Fi}*t8^nksd(V^QxGgICL6uIo|@j>q5W<Vz1vXvp<#zJsKNpO64fSKY%89xx(0L56r~ZDW=B@l>;O~K%u6PKmOE6^9g35W)*dW?V5=Z{^b0*y84Q{>q;QVj^tCOz*NT&b?Dj)DFKINGW+gXMcVF$7<S8b<HP(DkfefgeXwl;R<{xmo-DQ1ZY#EK-4Zubp$Tmeach%ZbVWN#vfjQ^S6{r}7L+Oz_&~=jzL5!oLO3N!k4Q2~a{mTTiYX+FZFd2RX-u?tK+G^z%UT0NPT2z0s(K}Hj;{mjcs6*gj+;#`Gp*IDMKCANm|^B`w^t&-+)8HmPmO9-<wm2K&RE2>pcup)Jx}DSdIW#lQe0Utn_8T9vA`GJdzzZyqq{AXy-RhfAYbL6T@0BPm6%vvgj>s)*Ct4I^F-|@tiJ$~LuA`UAh=yjOX#l#8LAQutl4fw{Niq14d(n2kJ4VJO_*f3hP%YN#frf}WxW9$`hee$x#a3R!6n7nO-=ALaYt1$hi{fx=}ML;zod?s-&2^3Mv)agMwd%cu!e#hH>@VRcW+s@waCJg?0Tx5R0+?@Qu-z+HvmqHR2U}0C2>9Nyn?LWq$kU2ep|@qmf(~yJS~iZt5;{#Nm=uA6V#ATfX_LW>QD!^Zh2;*XaIJHEVmV;=;PHLnF;~rK9F!9u51{Hk-&KO{1D)?Ze-jryh^XP1kT>Fx=tw4PMc47$H8vRJ2RXFi1GA6FS0ROU+%bP`=OMA<|5lsII7nuYzVX$q!_z5><h@j@a{IiTTj}$Rk2HQb95;YRpjUQB8LiRc`@=BKce884JE!SfOxzt)C&oURjwAfVJux81w-rYduITS0`Pkhd7hnzUgYZnj|v`qh)MDVkb5xYqK-)DA%azev@Ysleb%XD_9?*fW-@*$xl>SOQiJYsHVEo{85TI+$WQI{mQUs4bb=E8EH)n=Ji@H+|Bk}3^sk#uh(!24cw6=q#Y|j*NJt=mV}=qP)(Nz}vmeQhKO?O*OmONpNd;efG-IV?Wg4TrVjUJxQo|8V4*CV&KeI*Isu7}v2gFZ6O61UrY(}iBWs>R(!-b~WpCE-^qS|cJG*AX#-W){Zg$uKw!CK9_czzUE8y&#GKU2`>0(E9~@t<jkt6K|ZZJ<ga4K#lnh{N<HuUn-%7Ig-Zn>bDe6;DB*)jxE~CQsTV*cC#Hp+&Yx*U)RP76ftI(|wVC5Zuvu^JYxvf}yw2<tcX|FRgArIz6{^oD$}}Fj@md3$^YRtppkRJ(Xd{_8mpepxp)5#oh1|$2cQZv8l7n430wRG7Ubc+~i!RU@_!v?}v&oIw?eXL?N+~xjrBvd<vHYG$a7V5+n<-6?UOzWSh-N+zB86AOIf#mEc;8u**W+jNh#_;&h*vBBoO(OR&ovxW%Vhh{qk#a@Vr3Zlt{KB`=3I!n5~<3Z?>;2Gi3x1%pHQzmaSj{23T#(w4j}ZR4CiCg$YAa(hTCMcXdl+<nHW#uIlJ8;j29t1gE;sfsQHd2!9HeO7u5X_{xrSS!k?La>55sFJOYbJ8#Z22Y}~l(Mwxg6Kd+RVI^b3~fZ~J+Ri{Vz5*6!4w`?#%=%Ke8eRNb%oXRZQb2axK%SM0p~eM0h%?miN}76a!pl~)szc`U_qgOCH7vZ0<?NB4iMhgYVve+Dmcw~(12#Q8ie*l=0O#<SbuU31b*{`aO;M|grk1;Mcbg7AC!@~5DDh3O_6-EMv_&1?$1ZDM`IvBcD#hVmCsIZ^A~tdM|ouz<MoGCNvxzSBt$k)IB@uDCZ0mEKBv=lW4h;(aH!_sPS;t`^Ir{L<mg;+9-`-xz9CnL6FwOgl_n{}k(r}0f0Ne@1pnm}+1itA7JzuV*f{@)vs|K@<H8Hy!4HfPq!fi%HcD*XSybO}xulc&fLaCnN~sHdlc&Dteee2%(5S$;uF?M>gN@%iI%QZWG)(8-lguq)Ti5GShb=Rj!s~g_22vW?yw$Mf3e^Z^#XWz&q+EksDbLc|^{vdO_0hDzhQJa!Qiir_fqDv@zZKLsVjBWvnJBRI(#;3{A{mX8Vt^omV95G)4`eMNc?I(t()GUI>b$*cwG53I1*A7=1n})IoLN+~#A|;0c~iS^K^xr^TvjO~tazd(8JgY0cv}mi_$NSMHVycz&f3mQr@yH#hirL2tV6^X`-`=25Y6t7+rpdk4r{=q?m<95nBlnaBr)rNF)i+fZ$6{k`BYdLKU9#e&2p{3N&^CIZAKSefzJ|;7W;d+rK-5AhA1fyCO-qCVLvIh!kvqJnVF9WhOZZ@Hr%C!--Fpl^w<}N4jN=Y;nr<u(}2Gk^j%LNM}`RxT<OjnhXuI3^;O{|OROwP16^%ye_MsSp}m|=0Sc6R(v@km1_01ofd&Em8sm8C$xF8Fv_dHAV&VZU`u#P+O;1%|{o_j`fivKPtSaIe2;52F0o}2f*i1Op%1BnZx44{hb+V(;jw68T;lNnUjA8l|Lhh5T34#T+w{spgu0Vvs1OpUF;QtUD;;jd^8v;yr&FI3_kOdDEi{i@t4I~~=Ub?YRz@x1&if(Shdm_GosZfoiDq9jZzzxCZVD}r}vM;@NWwsg%Vmyl0JraQ4Bg4o)J(@O9yJTHk3X;i850xd3-};NbObVSfHpE1u3*;llnB-Z!y)=quH=!xB;o}*z0Ct`bk^ttnlb5?gAFOReTd8OIXgbjEEFQ&hMi|lTN_ENd&#g4G1SoK=kjDkk4GS;r7^K8Y+^Z1|0)hqCs?zF#0Q#OOzij)mx{Z(b;`q|)beZd{jRJcs?e8hXt~E<Gj0}kq=V7h>&+T|D<F(896~0+^F~A!X0W?Jb24p}Au(bo>N_v@2a$GzBJpeiYVpznZq$#uCz~L#*uW+(+9P&bhc$3<05p54qFKx`q$~VxgYm&T1JQ7csgJI&E@~Dr6iKfWwDNpztW=w%%t09xQmwP+IX>($xuR!v$@27;@gdtHvpMQ)W3<k77h4cxJ2T?o2aDJhDjagyjLrB5e3_t5lJv(RFj@c#B;*Sn<Ygu^V6*XyOey-UHb@ScyJY!ocx9rMNEGO(N?W#6c(I)Dt!jn?kmyM?Fv7iNe)O<Zt1kFnl!3E9YGtEwf=B|+~NWqt!Atc1I36#0zI2)ct!Qv49w{;(VOppJLTkba1%|#<p?rm}hgmkE5OWHn@!U$l%32mZgfmEJ!lR$G~02`0Uk&=-}G)Wo*d=xmu)1T@X7$5{x_=P#@rGg+l9exP7`+W#mME%tiF&vVJ{!TzdpILH;xX5>mv);b~l>eeT{nvkF|ASsM|5t=n6PT#<gvleSBe6z7K#j(DsKL`6=JN8$euF0jy=aPO!>Nc@(dQ|^0rb)ip(n!;y)Gy#?~E&qbVRQ%2J&8QYsY85<y*pU9=K%RQe&ZSwdc>bk_xE<eTMmekr)SUu=@>`V|Q#Y1iLJ)z{<MV3ujrcMBRGPTf1J^KfPYN|J4Y%PldC69Z;ctMXB@2_6j}3RuOs_L<HApoo~|2EgIh8w@%|7Kd>TG-9+D7M_n(iQyIOpChQhvo#(e!BUcjfzMYv_Q(J;DV8MR0Wi;-F*>cXD{|%V7%h`D8$fbj6EwMcSh*A#CtpnoNjTtRtSm#lgQtTvHCFVgC3F)l|E^?G7+<{mO?i8dl_yxX`lDN@4v*&InQE+il#)m^c^Gt^#y;yOPUQ9QB67cfzp<WgIfA31$R~Re^3}?2#)C!y!6~1K2?Yeu5wy5jao=}_u;_t`iUQNdu&FXOu_+s>p+fOQTjvf@J-FO=N{&QqQp|{?J6S5_rVvL<7x%vSjv#)Td=Lp8|hiQOO<jBssa|HBq+*#IuQZR3-vhy)tEIgfntTTdt)Y!J0fpQlfuT&PPz{Q3Wsnn5^GG&_wq*^4R1(EjaSOyk8H>*5kVp11XJViOd*8P--35OMPeh3!yg}@Y&U|&3myES+nPqT!g32SX$=W{gWTQ{~yfk@J+;`L6Hmg=IFlkuGv=4{G(;SNr1hAr5}Hq9$RxbTnT9$cV&(ur#mheO5!H0QJLFjFW_C$3HNIvCRzD>V~|2sz)@X`Q2y4r$#k^K7Zs`WQB_&r{MRVt5(->X-_b9hi(4Kcqfe_M>voB4XAQwf{*2^gbNLnx#6n4}}&gGjd-(t&4^tCsVj2d1^bmYfm@zA(@h!vFabaktwEU=gjcB4zJ!JVu^-w9^9^-B*40znFvZ>;L%r9l=JIcQ+c7HB_REz$6JDjWf%w-%i)_|dJ2zPSqdf)V5vM2xuXv@#2KHO5f(z&z!P-`5lJP)?aYJ45m!(ZAo|qC&(ep<1L@By7~TXM-yZs<+Rsj8ppz`jrBy@%g4TYWI_vBZtR4-bc0IKugZ~YyS9z69MC9aIihGKpa&kkR&-Kxu=eor@JM%F>IUos>+QoCk$U=8^r`O#=syPSFCWi(nlE4$!(%;pxmjg3xGNiKj8Ya%)B|&B#GsY;i+P>(cJGIN%g;cW+gbx8PN~ov$apTWGV5f`r(V^DRynDm^%ejz<P6wp8@|+0@*qmUsnrzSoS<2Na;Wq3I2telb1iMugA(A2Bien2KJq39MV{docTXH&vE`fKVb<3B$P3TIvI{N0DSpjJ_pIM8Uid%yjrrwP77>g=L;o~+c{Hh<8Irl}i8xz~OEO8-ESlg;^r{{Ot$OyM>B$jN=3ev{8f#t#VHb!)>p1d~Ybg)Uv&C=g-y<Xq{vU9<D+iXP{TOL<|?CFS{(|uC8T8Jn*#<cz6B^TQZbO2-J6z_E%``nHK$7Y8j3RkMKFNKm22KP5c6ki`#(@X$ek>mMVIr&M+SXzuuD6p4-OO3?58k5EbQ0^<;e@BKXBmOZhe^G`Zrj>aSPL}{pi=z`^Ml|qBQruaQc(q$(I^L@JO<Eg^c&i#0D+sgprT-*zPd3eyViO1(lXlFLc5WLykn(4Yeo24W*5+IX%$J^F;B70SDcs1wg%?~Y)*`(0SpPlrSrzlKKH)_Bj`<$CY<`LRv$B{zJ2wM=%^D+?S%HY2oMrcX&39^q*q={YQv$T;%T;wAEhcR}+-sNKTuT|R>o|LV_uMzUE5DlEbpZ{%HXu)@Ufr;?xES|xWtU6W0W)0a6e2(ZO46aVplgOIw5=t&Y6lC$8mazIFOXy7k6B;UF=S?*-xp@e4Oh847#Omd%|b+`xELqYk*3{3F>7LP?C{u(j^Sq35f90%)!o&T;8=;!b_wK)*MR1NBW+tR6;!1ES%)-sNKa$thnP!y;HPwPbiA_hBc*U8ZwPrahsLvl_cXCmc}yXkmM&Z$6(8UHyRdvSB}1!*3|KkNtGi1l$A2`_$Q2jJ<*GVAXaVo1I<y4VxTqt_0D|UUN@neveyG}<O(ecMCH7KEHH%Hx=(21#J)ylbR-;Iv{pm8MG>$g66;``2MeTDSPE5Q%)r5ZAxK3lGx?qhNB1;D$<@TFyTd@T{n@8U1K2joPW}_Caga<kG2$YRqWa+++j-2Ig@YVfZ2i2J1I1nX3TbwJ<6f4$P;^!APVlga(sY${i>`FKwxHM9bg*HnBp$S$=@+p-RzMQ&FUG%AeRaK*LRyr|<ZKm8kKS!0C*}(U@p=<j!L#ETSR~7^V)N5A*vi{n{YqR<Mg6z2^(p|M8U5WlvTF3_!Wr`#_DJb=2wkec4sY1PJaq{@)_<FW^l$Q+yvZc(90J>#>3k;y89VB678?^%f=LEL^vH-FGmwADz9!MIYh%(5&OojB)X6OPY;$9<xXp@nVgrN~LP2#Cik~VxSp5LFzQez0P9YUi}CRHxf=?95KG$X$VDYOxE5Fo)&k`6IJ<u}NyNI_~On_1FYctY%1`#6pDMiz36#GmDjf#Z=r?AQc;*Ec#w5!F}}%gs^I5fu7VCEWf4rBPFu)I_GF(gYy|08I#*`N0jvT2)soiiM6k{;HvEnCiv}BoF(;U*wS#>eI6WN_7cA6D4I-J!8&;ydB2&$>uIO5`s>?R4>zs{IShJ7?v0+A@_JWvQ;#!#)lD3%+ID;wesqO<e)OmW-IvD&(SK0$$?`wdBo&4W(If!(QrfexHd+oh(^X1u3_4199aS8Nl_wUa=}wm#UV*!|FhRo0j9{j)<2%-v#HoGlbN)0o;9IxGdkaCp3qUSSu=>E8J236)9|0$DH(g1j@snA$R^dBB(zcyq%R|>NAB29!^4oez48!Gz;4<8ubwaHpyX6V<7VfuFU~~y<Ql4>><-e1(EQSpdSt<By{KrE{hx*reVdY^<jx40<czK$GYI3-OQ2xqVi9N6n9!6Xq_Ie*n0s``>9T2fERxcbhNxkV8`W;&Fx(Dp3Mx$YQvJy5Fxp9JvkD@oBl?h|sT>tEmi#7$nA|2sUN+o>%1r1a<?*om)NGx|YZF%WiXyC1c@}vIYfg}lyK#NYlne<$x#fHnT^_s7_$GrA9;-u_4sm=N;D%NJEkL}&Xk20hl)Ck#OQ~Tp#d;y>J<A?ifs1(Ynnkdz>1i{{bi9_|4`(Jt#(?)A@GJ?l&R&mE5F)*}ZYrxwn3*l9*z*NAj+19`rTNcggytG4(IfMR-w6RLpp|cCAuLTx2-S;DGLxzEaH$b7$~<pK87+4S5vq_Tr%7l|bx9t6C83UrsPvd}J}hxXTu@khYs4GR2!~XtgQz2~>4Sn03@{5xg%jecnAHK(0P}*tj)-_nNdui3F-ekP4SW%ya0EeY-(AIVpzwK4z4fN9qJpgkFUn0grYXZ*@Eu`8Fji2FMv?YY5=kQGeO*-NB98{q4ciiNbR8lTiQK@)v<p3^&$KLor8Ox+%rOOlb80Vy#CXQ{Yub;2H+$SRDw^QlC?clHLB1hlj?Y?4`!sPft^8c#a#cSnKWg~!bob4`NJdF}!GekP-V_abrp1hxJPI+HYB~PsfZGoE>;(Wa+g?{jKS~E!SZZpX(u6n;a=WLA()E$WifE1fzx`K*9Pd%_6>Ff~n!Q9n(9^ns?=ql+ho)WY5DI!&+iBWS!4D3da?8L<P7a!D1z5U%w=xO?(VNxWYo4<}qtnm$Ias=x$0)f(AOkUA)c=p_wze+Ky5IH9dCV^<O#59z0~CEN>5Lk0!Z$x-VCnG&Ac}EHUd0?hf{1N$D8oNC#7)2$x^)Iq#1}G=LiV1vU3AUBt0}v3?x{g}bWeOePnGu?sf9H6mO&!+&|X)h*ovZpu3wi6sHn~Bv@WkDMDDQ1!DdWv4}ORPLCvrMw~uD*M;!#$KM;YcH}*^~BLoQ)Yw5wH7}f*au4`SfWed+}6xsck0v8KYrFC_NBd^VV{hk!e4@dgPUJnFva*Qv|pG{zF7vSN>x5j3m0%Fe#f(|oM%Zvso&=q9_R|Gf5UK!~rBKqf!!h&<J650$rgC~8*Tv8?el_p`yPY8c7Dkgc2;rS7Rl==tdZHqqEir@k~md_`?Ig0iSDu63S+kDWULP~pN<1dq5gTTN8m&JKxq*g>Ne(EKiJbfsJ*Ll1^38TFx<R$nl#X8ADFOt2V(a~R5>~4WTQZSbq=1hlpj$L~GX?shZ(MF2W-qodhvMND&m1eM#cQeM{B&&XldpjbO;N8X_v0zKx7?3e@kM2^-D<(bjY5z}sT)_3Qjsj(Uh|MU1iGo=WDIB@Bi%{)~??CC)uJ7tvH`qSdEiq3tZi*#%<k(s)lbC}r$GM=OcI-rW?B+ByW!_);sbhTWh|I%>0_H%EsKu@yk0&n3qy+k7V3WYY<EWOB1OT=nOXX&$Qki=SbMCGK9*n@XZ6RZT{rId4af}+@Vnr|eXQgmzZf!r@4xHN5148E;J8Z|rg8qzEFYDBx=nT_JeSd<@#)?`7<7v>%OmR#R85gYdd6!@sjU|%Np#aM9&t{`U9-w$HC37MFfL|IqUC@8hRD{=Oha{olJQ_8BFl#ECZ%j0H`ySt-efNfBx_st>eI+^dw9e)-W?8aA%eKY#H}AJvi@gHpoGhjAdaMiGPRru+DNJS&0+hAF%#59$g}*itj*%Xn7Tct5Rk~KjUKSsGsI-G!r^t=@kdC3(*=u5!;F!`d!0?Y!m8-sm4jT1(w>TZu?)o{rNDXS=fPnze`^z92jXMnAc&0;U^UR9x`DNRtnfen638m#3#Gu$z=0NiLMjx~d121zq8S}-YdbN8unv&Z<cn{Dd0?PPrc8eCpEY7L25qb9(lAKMEaCMbiA%VCc0V$*K^bLwe=WlNV;uX!f{&!bf<aw<kK>p7crk1hSVVH)KA-bK&1EshCd|J;F#V>MUTTEN!J?WWtg!Gv7&<}gb*9tcy(|0sgV0jwpfj~rkE6AQdrFL4l++?~$0K`pbF5o8M;u%=B)Cq^3L}XV4vH-XVt&3C$qom81Zz)DDLZaysWM4awBc>4pftub2tHvj{I#_sU+T_p%uz-3}CaLi)Ai^aRbcE*(CP;ehEZPyP0PkV`iA6OKxsclDKb#~G3-3mt<$f6ZZ%g$rv1MirUQZJ1=tS_wk|CAd&Ltah-6evpGjJVa3AV=|zBW9dL7yzUboyT3>>V;F6JfDDjCe4~(KjLK%4qd)ntkRb#)-w0YA6E-A}!F_;KLpR=6)N5n=zT1;fs9d3Io=1>6((%{&$W-vOiaR9dtz}S?BT?hce=A*q?YFPfK6`w6GGo{vJDEsAx|BP1T|Ff;oEI9J65{jJMkkxZQkydxwK7fot1KYz619C&)lq#Pgm)iI>3~n6+RA8$i3)@bgW`i>IZJhl5E?*)d!i167p^;Kwf*Tk#Z0&8qRRXF8S7N+6ZxE-=8n%*Wacpc`4`IgHiiSA24AyfP3{o=1Z&&@CPYYnu3lU{>1BaYk|m2Z%WY<1!;1#I>C;v`d5cUL}J(?P*;0-D-#)C(hMaVDKz(O<4QHyt74d?#QF~zFm}Gbjp;K3nSfML>&_-+Wk(-1f9%wZHq(z#1EkhKGbs)H`TU68qG-elKF5@Rpo~%&9XpZSC&=7mEfG~h9#>SDHTo3230HNE#=|=mY4YVDoH7Vb{uTf8v0@tZQvDl#{%A92DV69Rag@}8c@;{!LLfQdI0t*3E`b=XGRTETp$&QO?Oh5!6DW#Y@6C8I(btK-5XQ=l?_B@N7gcopi1n-pNT`ZW=kl95i14RB(P1n2Z+5#5#F5b{o|X}6$@2+pUr2C%TUY!4s`1n)Sc85SvmgVZ9(?=yCZ|%wBBh5aPv)`K~WHw$O+stk{#Q*80vnUw}uEi!O*?RB}o~5K$3M(WB`<jfbn!o5(4#Y)6NGW=-PBjp>z#w`g9NK8>NoEr2z4UBKoCtL9Yami__xwl!nc@3l^A;S^(mTUt-vz&5i}<-W>oE81c6FLCs@bsN-NEioRh8uqd2nPG(&cY@vY$ZtDx7<3UG^E)z=~;%Iiv+2Pdk8pAA`Gz^P+jhO|onhb!w6BfNZE;jO)2K)7gKMr63ik@cBHdKT!PNL(Mz@krI8b;q@1t8*E-|}HEPT&=}w`ZkpLBm_m$-Ey0OD>3^w!MYxgS2r5AoTe9dSJrIP6+Vhj=Rd?vgSGtO(eSd1-}-nm~|2=%!Jxs(V;<IurI8~;XCL<hhG8|eF^fnpqF_1O`P>|?VX<U(Eh0eF6Ss#8-XY8q}~6Thnw>>fXVusyP1#G(PF<Z?4s>^2OM=^$`lErYQYo0eb}I0^6J78W(aTz3dW5GhvQUnplR=)h)|0cvzp}OXHR|zN9Zynx35JfyY~Dw%B=p(BOLpjM*uxQWfNVwmbB<yAnrW0?P^Dh7eGh_<Fd9H{mP{Nvs^IF++{6s&wz?`F=R;biB%BQv@nU*?nkVXl@gP<^GK19krXAweSz6nDwkpjF2+j%1l<zxd;d{7)wR+|JEtybT#<l1HY#;Hl7RPtie@?%sO@yJrck$-JYxEe#?9aiYOn@vs~V0)t%6@j8S#o$w9mQUFr1PAF8?Lun|u{hbg$pD>+)Gsxh}=HEcElr9i7Q$@hWC;zD7a4ugA)o+AC*JoLI+Xi;LmWua&XXH{-DKcPpbH*!r$eh4(nad=Y`Il-{_jmbq%);6My&bc~w=8>#A>Zve<Pz@%W=!d+B}fOWv}JAmMRs!d9)XZ;81i5i(|jzOR9BP4xxnsPu)abzU*Mrqa}W7&aufowBd9pqRnjCia(s!aN7leGPawYd91Hwa1;O#m{<mJxC>+W?_)mE{JsA0Mxb^mo99=7%LnD3m%yEM$;K!7`eBpd6JImQwyxz~&lz*>c&cH9>R3ZTA7^okAK}74~XYg|(4xxoaSfDU+@th%J9JjE{84WH#DikS`rPO>;lTtpTL@594Rra3xQsu$)(`eNxCG^FSZ!HRLIRA&VmO`ty)$d|e&;miA~Y64iLq2F$djo>;T2B#Gv(2LXxR%4?a+yIaLX4%0t#=tIi*l%2szqA&ypEMM0@GNXj=)N0ADfVzJW(NX7WwUC6V^%)(GSm^itb2Pn;*A2x^mh`o{*sN|vms607&xLm1D8d)gUvEF&hJ;EI9M{u_l1EW<N8fm+#}n>Ix>{1O#6woViWDf_*v)$P#LIh^EL*X=oDYN`0HnNf1%G%!mDE>2;&<pxd!iBRjz2Bi-IwOZm#^|$^Pxetv<2!i#xRIwil6#Jl94w2BQ~3|;tK@8C^Mvi!_IM3bt`B8KZ&rR^<i*7!luTIZ)C%Td4@g_nrdS6VDg^+P~K+)Wvd}I>2AvmGGgf${0G=~82!1sN)@>?Cb?UJEuZL;R;viv{}vqJv6#SyWV!tyLLNw@hV8a^=Gs3fF!qcm^AEp<;#iT?-11>>N0Q~CsscXDWIWwj8~Bs4oZ5#3WB|0oE?~$61;+~bpV0Xpsu@l;1#{;Cg^Kh>1o>(fS!M}~Xq%HK+~9`w3fc-$o`QlU8yWgNT-;YHHu|mDZ<iU-C~;ai?w5h7l_Zq-j)TEC18Ecwy1z6cSx}*I_loOYCa4m#j&_?sw`{fs?Vd_TCI?J^v$K$)=ZDLEkon0I`V(_d#@Ur`&jsKpKZGr-&*`VO%bfu?Pzzv_y8p!UJIrqpWOy<}wUU{^k<0!IQ}GV-C@BIEFG)WE<(l0)q<*hm?x9Kw2CB^R{OKt%*Zc?mSjG%<;4>i9b1S>hZvsZK!a@R^t4h(83>8<B-#b%0FdeO{w#j9;ZZibF?GCHc75nalW1PVb@iu6lIQhs*`e9fODMe2Wa+TosF6k|3fgcc9`&af0UyYmfIYQ2!w3gtc{3b}TCrcovGs87R@6Y7etnbDzB`V26hN_go*Vyik;~e|c)nVD;58N9EQeh4Yp%*7VfNdKP=F_5FOqL{CI|QO6H*!EAsqoOUu;>85as%*T_r*|_r`9AIk8FFIb|g&w+j&u&GxMxG%<ABUWxM_W@>u;O{s@nd!i0>3O8M@GZOVJW9)#WPOoS=kANL>lg+c&?27(X2`4UQq64c_!n99b_=Kc-kA*nTg_7)4sVj{ePu0oEXogX$P?VFHiQkt2RI}g=T*|P(%4|I;GdBUCu7oMP*lw{QOHL3$O3z8eTatpD*+i;vRI4nBL`Av5~RkyDg+Oh(|AFkUKqPGy^M#B&5L^kNK#JGFI4p?JnQL>9I)R-@Nl>&?#0^0UeEkpoKX4D2wn)kvbS;)eA5G<3}@CX;Ad}~d>|Hemj=g~g;C`BDTJfmbyO*zAZI25uQ_R`AU8Tq}ra$8H?|NqecD*@L6!~&@Tu)#yb!CPL?2SC6E93VmGV?4wUb!6wO?tnq$p?PCQGHbe``Dk8zR!b`)`Zsyj-}5|6GJzlHftI8v|L{-|SENw<)%v<Rq<407FW)XDrZ?i+xJvr~G0|q^(&DdC{HG8Q4j9<zPUW03ZPHlrPbsOD4G0Gc98@OrfBwtr6GRrvpU@z}11fP~MBma8VE_&dcQhIq`6&l=_b2C^bC%ZDINkHf^rt;kvrj`rR(#upNaJC`03a+}fDl3ApnfANBlnk)o5HEUvT^)va3D&!H-m4Okvbv5^?@>|41U4@93CJTJVYIdA~Yg_LIffb0j9NH2@etwK+^ku=dJfbWP-L;c7w;%K>`Mm33s}8gT+zg3$PH8;CEWw_#Nnc@IXO>#)bC3xUId^X9gfBh`{eTWyLtcwUN9tdeC<~s1N}{+qYzi`i}z+42_&~_6LF6u*QRrYtvdtX^N3?wE0{#$kzabU+{p3hJ$Mz3Ft&9mIn5z1sV?#e%OGE2>ul?A)ztBsRt+!?YN+!0SQQGTr>xaDujrGDI@2M(UGFq1qkkCn9-lZyF9QVseM~tf;I?-<B5Mg){ZHDs-@HYDbS|)LImPUpI`eOLWBtuEQQy|uT(}A<9W{kipXThp*yYKmvbX4jZVkaewFj9z5Pwjp19^Lt>S-3%dxqzmga0VGRjhWiKiLzq%Aq-40C$mf(}5y0T7r#1|B3dCP0WlfCuvbKTv@SL?A%J!oviS_l=_wr364j01v>x1R6j=q;WZuyzd`XpYto0Pvx|i{$EKgrFhC)t=lM~e{b}5MlNl1>%~6(U3&dFt<#I2(rK%d_d0z%|H}UxQOEZ0OFXYf{}w~)*1cYgqp$u}*6Wy7`VpO8vHbb--~VDuZ8ZO}|MZvFzSsGe;wXAtt*!J<uh-(In9iuyuhTt}^HPuSeN3gx>F+bsHTCA~#8SrRQJga7=lQiuQ}Jg;qjy>lKs8yYmK`lwlB2`t^AKuTl0u%n@l&J4F6I$YqCV;>q$Lh6noz4enua~xNwDE2>~VQ8$8mUh&6#_VlG@|KGN+*?PP$QXPveg{-M47w%pMo+!ZT62O8k+v>nP5`l_IY{9GalCCCQCQF^><AqQmTIT>HZ^=PXdjkcG5Hsl=v>e>`lo0%96N;jdN6(sIhk#-G)8(_ldUAjlYdC++6=<1<$!3coGy)fQ?aU8#+zeE&?Q%@uvgO`#x@py()}Xv?K)35Dz`tvMVZDr7pn{dAN$l%Nt*()D3KtaQ4@*lV=eY-F<ON0HtLDWu}^=iOcBLqU%aX6ZqnhaU@|3eub_`Kd72E@#&sHu@!@oFRtO9No>)8K1S$ox4-UM<<X_nb@HpS;aU)Ublt~spmSJhfq_V^;#Zyc`#MJJkMF4m!bA((c|*=hh;t7Z`;E1vBK+B5_c^gvR2QZ&eSfC=dvoEYYl^G+wEnF^)-<p)&#sJ+NznR$Q>A~2^&O%4F*y$3(G{h^iC(nPF3lN&LwkM($#TS$F&djp&l(=V2#pcLQxde4SRYV1~-)iQ!)20^+R!dAL{b7<>^*cDvm}%g{GM>kjc(GK?H(?Sb?Ih8sED!!h9h|w4aUFSfH**727IYgAheA7&DLQV$aIZ7)3!^tP>6`$m!1YIPr=ZXmy5NuplAv7^)1*P!lbaX^fW0V1TlOLt%N><aI{Gm7z5pn5_&@=k8=qM^LVH-sD=2un?z>91R5x!Ep$Yl67UEm5FFr(3*XRNR#I0#|U%vD6zy7HZCj^myn@3qp0L?seQ~+&Ylb}yojzUWb57v7-(XGMQ~-%zyU`b954Xlq%F3T`IBfiq7DpzcxVtsECUKyTbrYSt@z#$;*virkpV+hK>*2+Ap}wDG_$>pjJ=BEbdCO{MNxWd*wzH}Dg!B$ihJzc*YCRGS~2J3gzBCf^(Z!TS9)|%YwORsbR3J^rtSG&V=v~;oiSME(Em%>xO%<6VvlNMPSfr`*u$>TxP#i15#p{%hV5Nz8@WoA8?C8dZFXavhjzgP(4+xmj-pqO5^aqK^+t%tGo!Sb+1@B=I8n>iSB-7C2pH*%l6A<sIx;jB*eYz0y7V4wO~D~&INFR8S|00CCW=urX&=t=CgLM>?ScUy_^xb$)mp^`3buA#uQjSW6%94ZmP_Nt&p_R(yWytqv8}7*ZxvW|FqRBVMFf?td|3@;Nwo~s4R$&gl<9m=ypO->D_b251|^6?hOFuvqXdm*(=G^6@~o1^j}YR?ui|dR8Mcazv|`E=My`-N6bsJgah2ZbOfDIU$R`pE6<B!{Mrr6zr|nX=CPO2ld4dLwvR?_CL&E6~>5ZCcjrU2{#1!TT2bp0YL30KZ^|Kd4cP3;|pV%4TX!pml>2*Y)(HZZkv*rI^uJ%{D`}}3r<WW~+gV}obx!m;z8E&}7_c!KGbIyKz^S<gfm;0vrSZ?0GXljJ^Ud&0%%f#YXU6qi_L#+!H9U_nJ_WgSlAG!#-k-GP;(aETM`s%w+{8_5FMmbAbBGKq$t2R2zx!r%y((@VLr9cYyI8ot}zs4-V9)^iS%S%@c84YSmQ*zGLKjP{y*6Oj|hNBrVjS|Mh(nTL1+!sYhXG_@HBrxO(x=N#K*>Q)XMG{sEB?^4BpZxf$mGAF_b6y(z;^IEaE^^Ou@%f@FrILO!OfU@9Nxu4{O_wMTCC`|Fv<qvLAukq>+*BDDn9ZbR?u*WZ$84dYGEmF5WGJY4OwuS!mSha4lRJ`xYLZ4xl%yq8Z(7n`!|^;ps?ru3$RWG6M~ke<7L8FLs5Kb^3^`{QJg8`t{CUh3WPxTv8iE`V<c!HkF1lX@BO)~Uk|i<)Nl*}ApmKxaSuClu<i@+G0AuP9$b|?J@nQrP2%@0m%(NebWvN|CO?s5@L)hf;$X#hHWYS<&&KAr`qbrb5fQqTAG&2II!Y&v&0*7{awTvrc+I-p&{WTifYA#LW=s%i!*P7qRG!hAek-+NFDoH0(RAY~c+<=iI5bG>mwzMZwrfHg5r8ByhfH?~bHd&f#cnu8=P_rnWivleQ%-t8|QM9ITm7}T(ayT4L)e|REoC|8>sLiuX8#iql9{wz1<l)S<=PXlDQ>OkOAD_(-%(F1ivfgz~kw-aCCpP4(0mcYy=m?{F6VaRYc;MiHc}S_#f&S9Ge~<^cxcCcRv=z}6Xr6^!0j9elWr#y3Cz5nNfpYR_asnOm3G_*pne3fTr_-4lw`ZjZ6ag*3x30-mlcZzOan)b_R`)b@I^9!uI!lvDyDrbVK#ig(N&>6P^jbB!i}NItvz%w@$%CTQluWRzucpjti!))@1Se=w)I@bfwPfmQf}$p-H!-y*L)64Xv5O4FN#50z1~Wy{Rpb599yoYc!2x6WC7@t^6xLCkOp~4_Fkf_6_Iiq9^uR$^a4=(?nF0jzIM>DTxC%B)BRwt+<Z-#?kka;UoXky?o#5nwoaSUaQ&*`?n|}A^ti0)E$e&)w@)X@Yj;>kD9@F>OM=9}){-*oO$ojn}-9a0<))z+?_+@wSUe{ow)moOLhP}BUn~*e{)<{Vo6_tudd$hFTxi;NhBr)rwqlVhS=9sHw$a7hrPM`EeGdedTev!XsXOq$UW6d#h5u-Fq__Jh#FZAquN)Ag{MT~kiBM+D&sN@ukRjC>P3e!LUC?b+iWg?+GO_Q+M2Lwb5RSHrCwAd^OLsA)K7#IKm5C8!{KmY*es<i8eu_l3{9uDO0rjh&zVbr+r+QAoaA|bY$Xb?8T<V!5(GZVHL*I!2amcQeKAKRH##Sl9pXu4NY<x;UrK5g~!H9A{&P##!?@f)^V`vT@%9Bsu}iDV`t!Ua5iF)Y5NkS?^~${m5I(ZM-j)PkG9Bxso`Dkt?8j#3LrSrPvgL&Da`ETKhK7Z1z^uZGA_;%r1$<`Z5QZdsY~FrLas&z{GN7nW!ilYT8kDa5&aGTjo%@aVbR4sK8oFc5sx{yd+|^Xo;3tSv0pPUd76@SdCy@+sBh^6A*3g<3=sL$IeB+t8|umck>1u*bB;7EG}@AoIj`5^1JFU^z6I1#OdFRN#O6kwq7WR$gdg_xqrd?L^eWTbx>v8e>GM=akWl4U3gWgMvb4TVzmF>?MlZaCQp_j8vX@_0g`!#zz;>sG7u}j~`cq7F}QIRE)Lp%4P@^y;dj@tEra8MS+TvgrQ6E)v37YP+cZ5G^bu4$W`<g6k;}sS^L_xAj&q6(VqD^<EsZf5y$kV(Z+2A^N#7m1R~1(S->P6w?PT!PdHI$$*IlS+%0`H8u=qk0qEFDv%ZPSQoF@8g@{;*+6Y1h2C@QJ>LI!UM_eRC_8o^NP2z2EfFUv>>>+P%G|r?J#sD_!85`G(>9@r1CsV5fCf*IJ^onUZlTcKk2SE*VlI${BEn+FRbmP@Z5pQjs5vR(yG%_*6I}({g;$EFg7HysQ>8s?8H6$D-UNtVs<e;9!oJm<n+WOjRFkkH?Q!M6e+bbt)q%P?a>Q`Zecu2DXG7{-BEOY~b%eG3@(N57)VuS_<wWw}sq`J+Dsjlk@eAJ>Dz4f!5M1IRuHWC10!ojA7$=-9eK+scRv}w#e7@xI~BHp^``Q%|Hh)7m@`y+Tos!Qoo(b2~bh!m6B=-KZCS;ygpAX3R4Pd{~!7!_C+nY<dQuc%0Rdmadp0(UawpoefsP;su{f-P-;w*~5Xi<LEu$TVE&!A0Byp04vvp0yPRk|UqQW%)%xf<YeG(Igd7?WhlxG}r4to%w02sBc|gSz&yLEg?vlv+HIsJiQYB;Q0<K#^ntF2DTZE{B^__)hG^69cC#MumFVQHW1TU<@T;PVOav<d}zJ&bAbN3roaR9d^{a{4GZ1%#BDV)yQU?5dpr<9hvfjj*}JPqqn%;N&L+y!COfW5R*nx_$O3UI_5u^?U(2kact=3`K$)mDgc<-qTz`_dJz!!&%^^KSe`j5O<V+>t@MSa^DdWrd74ebD@C7$dbYnX5RAl7u+tqXae%u^rH*0c*>y(k}?&-1DSda2E^hd>xv_&2Q8?K?7E~ejS<wheiH!@XOgHz-)ow9vk@|pk<TFT)mdc?mCg=`<%&ij&!-mH~g<O6|=d&kN|Bqo`0Z<(`7Hu|WA#x;xj>=GnwGCjmh>WK&r<~DI=MQ)$0jPK-7BwK~-2%n=1ec_Pd={Igaq|$|$u%D6}G@Qz&3d9T9QCXCr2lo<p&o%C5LTy{%ss^cHx?85OOsdl^7G+luvdGoJ&_!#M+aV1?L685SS|^w_AkrHNOl-0xVY5?A<pl<46=B6CYVyCz`)hf*|G$l`Z^FZhq7sRie}|vzOwsK4-n}lfu+49Hq^DF3f<bf;LU|h6jG7(Y0cTRG@k-Nm8}0NeEvS4$NtIkM3X=fkR>EXtkF9nfa>pwF0TzUukhX>EVuvU?Zcfk}^Nz2^<8kX!()9#x`Er{EWMbeVLc%zA+dB=7kb|-iGR{rNC|KSbcdz$bbM&{UBiSsZ7ljbgOp%J4$StOZU`4O)<V8w=D&7|dyl*7zg9ASMXbhKV;VVoTP_`&u+3640xVu5h!}v*O(RV5-Nu5N-h30GoP*)d7mZ#77KNnRgav3tzlE_1ak|w<i7BH6Qlfvsc6UvYrfu+Kcn^DHLEoSOU3)>)9Bc@b9x35C`CQ^RD!3;bjQZh%#gPgntvIx@M89D25h6b%5Y)?6+#WY^zc32_q`t_TSE=tY~9p=A2DUnGH#&^`@GGSZaa@)x%u-m;lCefBaf;K`*azzMZK4-)w0}M=@tS^8h%GYBERy62iauvedDj94<7bL1M9G34Ix}cJY?(u+$*iMHaOm7a9u-QLGhe*l9_(GDV8-y|3PD~0<`G(v(v=i7?>v#sr_!9Jt((4&)eJ1+tWq8M?C96s?n(m*C&rS3G4i6A=7!cgpPf47o!uzxDVv1LzH#2~s7BiI8OSCY4Wdr~cdJwfUCN=mDIwIET#6t@_5Vt>a!LcDJr{j;H%nz7?MwNhcu4KD;+Bk!Eg?ug0#?Qt7BOg0@HahB*au#_!h#!p>4V}A-?pSdG<PY&{nMOUpTFN8tnsrU|csQFZpJzt&P<j4+Hhrb!PeZT(iphk}-cJKXCU_okQ5_O!#iT(2I^(w>4TUnbLB*jh5HN<v*wFl?fxoBIM2!iPjdXUDsVRv~o|i8>V)3O};9<`)W~5?df;4>e1|butO605KYb7c5KF;X|^b}}-1OdOuPa$pGuS9dm#`TOa{j?Jn2}#dPd}XfLYOtcL`UBF^L<U(dCY)-m4;Xc<J{{)V4$Hu_mGmmR=@XaKp^-FYpymn_8__mebv0>jY|#I{>~Zr(FCLbdd%MI-_>NPJM35)GMHVai>8Y#Ja7^vcHX+eP)Gs;+913`BUiG(FJW!*-L9faWmEG@vc2nM9sdr5Rl#`^pM0U8U>(xJ_#3gBp7V|h(dbq>goU_m9x>Zn#KoaLW%OoR5RQuJ&S$y)rz<MQp6Rnr$^k(?d&jda~R$hkmAkX)`#N7B^a=td!?FKM;5&z_PkFXaa1l6b7HVWO2EO4T0$S*R2Bu0pzd7+BriTUYS!h3@w9ZIU>Dm1-#*Bt}Ej8m_i6N|HT#wJu|u=Vrfz>bCcZ=7fb1VegG@xJRA^@{0AO0d{~ZC9a++L$@<&wjlkteH_MGe@FXTDPBI4-R8KT1X)!HG#L3n<YI}1M~(>>=(b7iBU{fbAwmL9>KxF(tlLlv+fhlWAuUlcSI<@g1p#mk^SM4f7ajaz^sL9-R)<Ix{@Tx%<H-qyy+cYJZwiW8Y$%IXv6U{KE~Lx&n4clfqO`OBcp*&A8m8UA`rzAImJ~^jd*JVV}wtjPjEXRf;6x`Gke2|H%7%8wkg284XucQ5yOL`;dmI^G^JO+H`p}tVt>_9BIu+irqqCTqyf)2io@hsPLPW5^<=t}j7turY=>oXjoi0e1frQupzC2eHZ^l@5j`5qffSpOKrVHJ1AAjJc)b?S6p?MEhu>LEetgavb9l_p%I8*m5xFk;Gql+!MA-@^uXO$C|2PtGs?ijx?kT(n|2p5VmEiDrO7P-Q$hcR8e>5jHj!`=44XcYd2>;x<q#ec%oni7HBM343>}X|{#JrDEw5Tmg30<mBQ{D{upBD-BDpFqz%btopdu15tTq+9g@dzb1QXIO;8g3zJ6s!2e2aTR(FLd<&ad$Bz)r#1VjIORrn^-XpevhGx3!fu1Id_gvF+bcj>wQjh48qeGb-Mjn0E03H%dpZ3EY)*RW9hyV#Pb)!o0|W!b3TZFuc|Z0Hu!}8O`gyCf<u4Ef&I%{eVm0r9nbEZ>bYo?NUVxAcGenpR)?@}NNE{0sLI&JlC(l;>BHL#-tH$D1z#|uPM0V^v5aKKG&c5+D~p%ShDXm8*0PZF(RJe?X`4^l-XdktBHKTyY*R`=?bos1Tn<*-j{KVGZGEC4F2x43d1Lyh>Z0sf!)+nY=>*t!S|2*n7@=5B-S%tA^42(<!3S?3fvk2Ac^}K?<3Y_su%7)3jgnqki4dn?sby4e20A(`8lM2{!4{fq%OP{rzfS1fm?M=jiJTA-95N7c*~PyiC6M#)#?l%A(1dcgJ|Px*R^UkHv{@CWd8@*A5K(kS4evHIs=K|mVQ|Y+xMzY?Mdkau^qt+S7?=aNbT`+aJD#(|owl4mi9lBCRFnqek$DZxn0g`|5%7P;2_cTg6!>aPz>=ft>C!5y`0vOl$@cli+%gFg6qK^F9%UNme>n+y)Rgw6?tYO~2LtiN8WA|!hR}XV#RFqhNVzTg9@vX9hDEs?z^VdAp`mU8wgou6x6|E-9L@KjL5>+<ITRp)bhFQxU8AjojTiacwn}e0{x+Xk=?KNXJ|I%#!~G;mGOsK-BT}5+B36bk^+HGg?DT*K5eUL)K!|68sU{t4V9BmSwtDn_lfTFv-&Pc8rPX8;s2fwCov6A=aXWcWcU~j@;3L&vb=E8zgH5nGmz5?f+UmC05R6He-z*XoqVC|U22w&N5i#o2Apn5IC8upwE#);*L4PQQ6_BORzMa6EqIsXPQtQ+PD{@Js%MPMqJZMH$8!?}umfG%#le3afNZIQkMN$X1|EOrYW~qQ;GbmuR<U0m&5#iO#xyd94DNH5P{iChJA#2W-qF9j4PQ1S^6dClg<FC5x4?IU%XttZia|4+<T@6<7Ir6eRk(XD9EUkr%q{#AsN`7o*oA(`s5haHfgq8TYTe!jCGx;}ZV|*j>O=yj1Bb!1bV@`~m!um%=sa?ohQUn?pETVI4aSm5!KE|_DBb%z7?94LBxr$UJm{`)_E#3#5ok6lxnTbIszELs8Y9aWP22x@QE4t1<fJ|!KdWtqewJ^tU$0SBi998ES{0V;vJgbpGsD18Lw)1?Ay=MLb_IVsLPxa4AjGCG3d?j*GL`wIKSYc98yJ>_O>#M{}e6hegZvi_MPA?0C7@=WlSKhhjTK!$!MYf0)SyVBD6HIfx6O!yy=v>9Z8%7!a*r6p5g&2)3vXyWR4qbQ?ZkeJ87BdyVcZ$d|x?qk7er{VDIS>|KZwX;N+cNT_OEijnm1PQ#vt>3tJ~MNui)vz(b1ck^^hf&xD}ESZ``EJMrrG!=H4u-BbFy9tK-Pmz7z;_=7)F?D2ax!^yos&4iEt0a3T6+m)F$wB_!3ULElElxwjfbNg_l{4VspUZ$<)ROJ>TI{P>GcTN|C(+T%(~eZl${=h^R;i9|j!b(c2T%_ywLc-5N}g)n>3OXl}*jh;<mEg4tf**1VWc9yYzp6QuRh9%61FK7>>|&4wJuOQK^XH?AyLI3YQ)t;7cWSv`VL&9`1Um<H1#T?e3L7siO35GsRclpIPl^>#8qOdoK~(ZC}Cycl?cP`|HQr9RvnD=i3GyO)=OCcr4&gb~TMWbv1WT@;g@85#oy%`eAVl~A)`^-GcmMu}KXfTix38F8hk1-3!ONtH0zCXD=%Lif{qFv>Ao^*avC0+7=2M-Wne()njt;rql*o{3BBQ%`R*iqGME&VYQS&;|n<L7=O6tgUYUMjO`T=qKgOQn?7VL6aTBE|wqy$8tiCnvwmcLF`gV)bpkHazlCiP3xBZnetMAui=W{L>;o3!J{`w?k379->)yVgGZc%HK^d(_|_U_9#HGISS}7c#&jHf9%0(gTOc@QM=Oqu{K3~3S|WmGQZtT3)RGatfS_WCn&Q2A@K!5@XrQ_dFJ9qQwcu=sqJak7-6>l6&0OMfG+iiQ5*V$=7L9P#GPLp|*KBZy>L-zGG&##6WCrHpH1Y8|0KbEO(NmuRb9sx~93yy^paV7iYNShNTY@9TpVSN&S-mABYLPm+TZ@VN>>^Sbab%;wgSs(_<lF^ckgu@usvQzo*n#Cgxo|pDuvu2abLKQH1W|ua;mm`h=GEIXWtxAPVqrQy04NkrGpu>!iobZv);b342m`Jt^^|`@;eM=hf1?D59uR?p$nc=Wb04dmR4*a0haGQKEv3Hd)r&0nuh16Ul}Q~pkY|C%v0W!7@axPp0N5l^UMR&_l(R*Zpm#@WP&6-<*oOAjf2F4afi^d)QzwZYikFndj%QJQEOd!TM1&-3^UlYlnKC5+sa*+iI*qVrw54#=Li}R=)Qx`jX@-!^$pxFKsQpTlfUP2_R4(<%xB-7eK`5f4w?F7>gbd!#W`(NoTJ6_Jy9D$s&Gop+TV688mwQ!5J-7xz_g0cCFQ{`o=}9j=1eP+nJwr@V!m?)0LjsYcHxtEEMvtbq+^_}O+_B7*D?r6lh{QF3r2WMcjRw!mC|g9!wcFAty$f$O=#g7$4y)FqWfue&*B#s(v8s>3eeYr2ZXxl4n4CtYx`Gx1kdR8u0wOl|+~cTSmEQddK~Z1VlGaSTM^UUc49!e+-{_~pgc}Rqfai}Ec4tWu(Y(Jc?mksOY=eNX2ec1Z@g`~iDm5LKjD+Qt1>Xh;mXYc-k1ui(cGfSKyca@^W%&#WU>ktY7)g`TY{gBi&>$Ha!;iid11%aew<7cG$HvaZ5v(|Yx=w<vI3A%_)%M96<`;tHIrs1dh)juNPk4)kKEg4#lCq$^4}xQZf$wH1!pl(DC9^t^jAeC`bNf**9XWYUE}K(qPVE(q%RB-s%2QUB(2^LbA_HL}Qt#_0Wr^3lqzMLA>1Hv84s3b8XvJHbVVrK&p(|L8?ikC0(s_JTJQ-z{_JW(xojbKijUmUp^t-CruZhXp{e&A*o^nDnkE7<Ryxrah#2=sVIdpq+x|tdbfJ4sCZzX(RZns?)$MJC1^6dv-7J#tPoi#8;^Rbh`sR1#pRcgH%umEfo;vtc3d?+o~G))3eCpgz)W1T+(8wAKA(C;OZx(42W%fPzs`pBD7XT@YD=0dCRj_X&hwv26w4bPM!>Z4Q(V5^5Zr4x_7r`M_l2U??n_wq0*6=UZ%IL=e>R3kko6m+*D6^&dYXbW#lx!IOmqs!@Vn1AqA{g(&Kwt&WiIl|Jb9zSngd|HC=PZMe8(x}yiwN1{XNpPuTA%~Gnn-i>~w&LkTiHBk#^#l?T&>v7UK0qmP%AGff2!!4%MGb!g-D<&gK5(0=zrD$!*D4Z%ww~damU4X<B)U~uYvl$I)@(MSkpAWpP#Za6Bxwv<%i!13NR^5KYEW#I)WeH)W>EbFitQJ3chV8Aw(rMXiGuz$)o9G{D%`~?4zGrilyTG;$Y`No)ZdShAvn}+@TZ=h!$mQIOofv`ld>D+pz9eSHC1kAV0bYox}o3(>pi!jccn4(dqPaE>G&hMLgPLC&HuzeIcid;!$<o6e`q9hXk6IE?xnG|F_>`o76)oNav#OR^WA4qO33Mx8alGD2`J2hC*m3cgQ1~PD9LhA&JZClw)yrF4<B11qY6(?5hbdjjaLkBAi*a{4s<M)6tm#GO4CIy<Pb>PA=P5GJ~SFeOHWpFMZ>t_@n(EL<Q^h=!kaPP2ajUx7o%anb-ltF@z7#+013j<(3OchG&k!ilKXI`1GL2%AFHp@?z%PtunJ`eQRfdsh^V#q<-Pk20&geRTfr_?j42>hcWy3cZ~(|_3<*#o3nXJwb(qh3xnTjr>#(wSAD+GUVWzjhP#}@rg32FhANMQHf~|I}637I%k7PQHT;|+u@5B0D2szqmja?6CNUP|eP*mX3ywX1z<iWmVmTkj4YkjlUCJv#?)s@2(bB9<tv3it5;BL)$Use$sr4FZuVjks8kb@oMSj@q!sN1S#(}S1+8%8vq-+sR^*V4lL&K}kFZ0q@1Bm;PFN<+TL7#qj*6cc;GD;Q8yo$*e(;UH3CWu{Y9>7=tcr?l1yoS=BpSLWTu2!gEx(Fglc+}nkKQ80JP8$RH|8z**$gUd_hP*%M;`fnzXDq2SI6<qpnpP{mf;<@G-cmheUOVue?hE_a5xk@crWyrR-FgXwb)2T@NF4VfM$2m7^jQ`Umn1hPdTRd+Ob)CeyHxNUKYA?2dmIPBJKGg8o;?D67QXGPLnvPClbLM!4n_Fr_-y0o!Jd$<$R<1~CF8LagPE0!!3;$bXLJyD;rCMZ<(dG!%0d4BplCV4AhU8b#B$*VihLJ&<(aodZW3TC=(|eic<+R_t2bQ6?=oe*#aV*l}G#3T@kP$@e4&p{@cx3!z(Rf>Djc7$C>&TsydW_Qi2w8aM;}k>c;DL*OYEgC5Q*SMma53X(Hwa}7TVOnsKiKk8`l~&-|9GMDxqHPB0Sre6Ak?p-<L7hxv@Y?cO>WPeb_zfQ>cL*J7PPuw4-pw!Pk9WzZS$&ah`N%f=V#2xDuxyDhpY}@O&rpFnu<n)c^}a>cd$RD6qbmFcn(fZu&ge_pG9o1hl&9Gh@V@81Y4$h7Fx>hBR+-B?DNo%OwmmtGMVknV9s!u$Z+LHS-Pd`2N3HkzRiSVzzRq*QDK6HJaWHGJp>5Y<|e9|Er%f3u4?eJ|3+qI3C7ZFFf$149mubfx$epL&`m7Np!Khi>!rSR?jc!b?zDvgt;ctRVs6}|iym6rc~ns&nowbmTw(6DXk+^FIk%4e^#ES3-qM;o4TFrQ?1;G&H&l<(wFP-+$Ok}LQnX-}NzBTOqdUl;@KA0dqk=8N7Z>ouAlWCa{6JC+3e<TFvT1AyW}g>&J*cVdCEFdN;h)q<M7OJ%KklpYjs`N;82@1uJ?k6C-0pG*#Uyigf=oo2$m9N+!UBUKr!~LSNNp=?P{QS`@T0;~^`Yexl=xD6L?euRhrwR1k3M1GpDh*NlIWpCK759gWUIG)Oa&`6oh!oAY9T=|j+HjbhM4$N&8W-uuB<B+L9n+eVW68x4TT$aGn)J@AKg?z7{pa=Wy=M0M54j(h_6#sndEaHoy4oOuJ6djI8Lc+?bl%-JvBb>X_%8D@YB1gs8DJR|Lsr*B0Z>t%BFIe92sJc11zS~t0ly8x0RIW9kki@yyB&*h(k|A-EF<=w7_!V5;@E2no<U=8UUM+j?^<Z_EohD$6@vOKKKZ32%|eW#k)xFN&<Ok_bCEALQO=|HPy?YJAYKYF6g5eNR;#kP?h%WJj_%0t<Tdj;1Y#Jlup&(n#aKtn(gy+>fD2Bd3hdJCE=7qRRQHuid!D@y#Wkxsbw6Nco(nCPP1dHa`yTPe}G54roDBHHgVJxJMtOL_)=tO3=%Etn|#q2cNS4}S~Ne~n;wNN6AD_Vb5V0tx~A5{fkrskuX0p^;{^}SD9LFfq(>Lvm^@si`ZSCqj7Q!wqg0mJ@P*f_q=_5VM%y!}q``{j#Fpf!myFe{*`MBH(1^sYDSyB$_zdF~i!{Mlxai0yN~vrw03T&#D&@h*Kk7EIgidm90cA(8LYti8j7P>UJ6csJLx4)5ZD(CgXRmsWjmoBySltJARY8%w?=6-#Jc(vh$kZaQ#=VhiUdgw1^xn|O@hiJAL?c?VaXH6?=$8q&xyuHbn=^7p1fEhjxrvAHy|rfW!MXkDAUk)y^}FTStuG)TJT?ob??YH-9KLc04WEHH_~odMk9sKpm5(Q;xmZWkz`Jm-l+KX>*M|RDERXa9qE<A=OVo@lmLKMxUnqDOR2v??{cLB=XB@;EUBEUF+`*R#$1FJ_Zhy$vrZ3rRWEdX(_EO5-e*4L7ZO-?u79WFGN*~GMxdDn%8t%9sif88$0z#tGo==m4EGkp>w)ODXLUnQzgMiJG-EW+LwMg#pH!(%@?Q!nF{uDC%)t&hPcOxEZmJZ1MQGzG1a_9O1v~b~)gGY}_7_sPlImAmWir7d1{A=d*C-HZdR<-GnGumZFJ^1HWCuR%kw9A%b2bK=M2J}~Njr$_dL-Q-~f+1O@W{hIH#Yf}NPfshm-JSZ<ElRBoygcx9R~P;G45{e!nqXu@3ItV%M~GD|7-K!QJc)WJQSEEeb@0z^GfS;rJZ=2Ay~ls14EX44s4%WZ*^{$lQPt^GeqPcs9530}Y}D3C8#U{$=mUjGT1v=@%?cY_RxlY78{+Y+SZ5J-=%=zD)>yOnCJIj(^yXFEETZ`1!tCkAQt_rPQ9;qUvWW6iPu9GL+f1TC4k{$tfqp77k^%o65|X0)Nr<d?6Q^0!KG6|#{Y88m=FKsbLBDTaP`K$RY+xTw@Ptt^r~AoKzHO^Ljl9EYl+`?Lv>YqG>Cij^1Qvm#G*Vo~rd^>RBQ^d3B|OGhSLH8t)5Lju@Xj4{+xOC2m%t+CM>b&wh++fPcAz0jaxp>0x*Y5c#y!I#+3;_zAw$`kxd);Xl6rzz=4hVTSb|A(8h&|{1i83)RHj9A&Qj<2AdI7+DJCm1^I^dVEAlPaJbit-kAV}7#ZnXr(xOK~JAx{L5$EACCzlKfQR@iG?q^CYLHO-(<4CsC(i9odTOcmOeH@JgG>~M}|C>(_4bd4f<|A)AGiU=Ba(pqa&i2Zwv70A9_)p?t1bkX4oVJ?o3!013E?RS19lG3jPOYkKgL?lJ@xT3`{VV4Kxlj|qEN0^%hfocCOIG%8dc$oy(s?kD1VU!}Dg&L!5Y9-UQ85r1wCFGk-~e)S=G#{#^6ZO#5SKxr5`kPt#B>5Z&Ywg0PVB0oOb!Xap$6gMsbJKPo-#_FVkYYDggKarRKtNSIl$-+z6%*6?@@H~GBkaFHbs>e*2*E=C8Nq}b+Pt(jdO$rfbkOtk3^`C$@i@|_fLY}9p`aqXVqK{Bp^74IyQM9>P5to8E|1Jz$mN$=tofNl{uA-yn8u`j~;F*JoE3>J{r1Npg2WY&o;E^jdX=WzkcTE2WL=J?hp!s@gSxAKA!K|^ySkg7Fg+oHJ95dQ_W>F3?o2h*hD;%=V_cwO>@n(Ymqa{%L(k)emwF`QKA#VUkFqXV#MvDGF(;?`zWG{a~?`~^b1Z|4aoBl)xYoH-*p@kPJ=Du3cehsd%5jh8EhFs&WH5Qh8)#8Ax_Nw9r~h-S?t3jHj_h%wV{Sv8d9c0a*vrpU_M=b>2`(Kki7Ux=NEHKqE6DBZcR>62)cH2u@h0NPN6#6u1GZ7;y7r4L^Kp6|A&W-XjgK+lnSI|I^Ntb1cEq&_1c*07i2h$e$;j8>V)!b$a|ms`~PRjfWu`##vml6+LSPm7il~ZH}Qmy{*dCOO?&~mQ1xyL8#6<I9$fjXWG_TuCPq>bh!|XlJ|)A9cHQLe_>{s?b17(93Yz;rzb%st?9^J#o^9hPxW+9w==k%Tm7h<i;XHES+0UW~A3qI%FJ_lobYCU6+}QC2fCFXJK$>Gv4s;yO(!&pHM`{)o`_VnLh$i@Hcgudtw9}|%=$Xe9kZ0#0sn|qfnNw)xO(L-E+fW^p4t8=I;#?FTq*MJGRirPcW=P_VHHa>#|KI_YYYiCq;PYl}{XzXvDrm@+Q`0n!*{OFKhAedIR$1dOJrsFZP5J|7?PPRwkpK*uJg*k<@7HBAG;qOzFjpysHeZmK<s6tvwRH4b*eiUD3cq{)E_H*pWC|eY@^MFROAX);IqLEtCD(3VhClqWWihOw+c?^6&|GvRW(pLbu?j0y1IByJII;#bUve`oTbck#W9q3L@G|=JkqpBLKm&W3c)`-bRxtK8iod9YSbYlx&0fhEn|EhJy-MpObYYPVz;HTqgj~HWS8<y6CprpDEQWNtFg!fKhcp2$P9!HzE#wMVDIl%{+`aJ=3B&mQ>~MPAJ}s(GB+AS#WlFmOkXI6qV>da5PdvEHqwW+Eqyxf#$we$Im0bbaRt@bXJjk#%SWJMRF!pIWJ-mb2;*nA!`v}6YLHHuq`aEIut~_ofyB6%wbVCbF<m6cc!is1zN?-;-8(ui&n3z$Q-8cAVxthHVzEjq0LaYO`8(xQ0c16R~7*8=!iR1hj-*l&?x*)_l^I?arh{eG$k>skDtwzX2+i1KX0t&rS0u-C=VJ;1#k=miHe42I3>cst<mNb6KQrQf^@%jTnTV%`+yYqq2!`QpI=n9K|0icc0bKK<M#_OM+1VE7Gf9eDYP(iX25f8BSlH!WsNI8+&*J~1Jv<j6%up2srH_$B{++foZW^tWEdPd>=&hy6t&7m*DBt+<c<h}A4imhugYZoo~bV52|BX%B87n(9&gmH&$X8;?ugNN+Lx-RA%h@O}bl>-Wb)vq#NAP}IyLJh1|vG@0T1zOq87+38hEPXB>Imvbhv~)Z|=e)9k(L=K4pm{c<@H52(nhM#Mt;auuxYHXZr3f*U42E2FMo3@9+6%oP`)nHO&6=1#y?ep_5xoMCv6q?hz73*6g1oUon^itA4SySHP5vJ>b6{It=$bik`ypGT%AcnqieW&hWZkBW3?2QrKRz%HyN?LwCdY;IS)###$zz?iqPKbKL?3ac0^#cA_6h&=JhN))GowV*3cTs=^ladm4D6Nvs-e=*Y$`1$f?`2t-nYt~?Z$%&3bjgjBP`~gboA|*YoAQDC*77Q7y@t`hX5F<UZTjwGNw15&x8%M$vp56N)97cUzxhlAO#doMVf9$eyPS(O*euqjInMmMTmBeXCA54&E1SGzFlwprOAu94i|>%=;Q}zD@;7WComGDz&pxaH(J)H*?b=$Pb<sY6`g6yqXiluAa|+VCRU|DwlA#fv`nM-6vh9qD1-T;+!DNxM~(=;3CRp7GQdPQxlBZ!IZ0>>dR}a(yXdOdUkMJZpo+vbVslB5lrla6;e4L0)O=Yt01CR1#xPxImd41hH7hhjCt8TnRI3`(5!C4|#|8`8g67DZMUY5!Gmz5@SU<j9p=p_au8=`2^#xw^r+K(eE87eapmm=CY$X#AyWIWnv-t3Y!(j^aP6p7Bz>tW+kYJ}hW^BbyDqeOMz8U|X>nHoVULx7X)mY|6x-<k_rZYHkIp<>X>!e#T<hDO&tKgP7EX!+<ri$zgoPiT|W(6LdF;wqycU#ZGaiE)z%S16)gcL-$Mjx?79H0YS2aO0q5ta)P;xbGttfLJaPKCEjO6MpBC|64yMF3F;`oiOAiQ=3(1+_&+gcyWHjXp!5-PGdPUf~5buZCUWW%v1_?2VD5zD*h>*hF!{-14UCjT>i>Qj5*1o-7!f->ld)G!hEG6tz$j;}w$AbGm!pOW^t($S>TR_rS&dCTy*kWC|9sPbaDMkBiy({)^es4{w<6?7-l@-5$YaCm1O<J&exLEJWqFkNR=OvLUl}Vay8l7<k(+<0FkR#Xyii#14b0EjI=N3-K@TwTJMcIjF;H#a{nFkg!*ZqJLX)PnA!LanB2wm<Cy_EhOtQO}#Cbk<L`^L%eABEock8k&%K9wfFG<c1J}#S4phwRym_o+(i|8P&OA9_@pIivhrR7RAYMUt=3Y&vu*3AdS>I!1tJx#R}0iwhfR%jF}vNVT-73lw0sp&B++FD*~t2jb?j2lAZ(jZDNrWcbrXY_yU@3r!Gg-eg_*TFU_qFOY(AfJ2-!%abskYzCNr@9#ITn>34B4YT6kMQ3E>F8ZrDE#(|;1B4YzKh0FHdXBDmB?9+zVqjx%h=#?`wBD}Lr`i~v(qyJ2?`?y4cLxWB2#TmuAeV0@@*ykgLC8C!(EzXdA_xU^V$HmS_srPGbTLZzYf9Va5(vjNl`ni?K(M|HaR1Y1VKS_6Y3R3!V~QWe5$5>Y<}<7JB|4D%hJ;C|qqz-m@HEP!@lW&T@k2)34DaL5#*oX$=U4J5Mx+f3f{eo8gN<eBLFKsuB9vo$`3EP4Bdk;GQO0P$=r>lT$jF*TR5dafOLe0Q+S6`pD+F?wlXdxNNYo(=7J4WVLNPl=QxAbzmBZCJW@9i%sCVD4!Fju;Mr1%5Oo=qa%#{DCRvjwFCVocyo#Gw=Umj2$P6WB}}A*ia>3@-mF@kZD;)R4`}dMvyO{A-gg(7}!)`Cbe!x&p!nhhZJuZL1sLp{AgcIGW-S$&003^&63=bp*gbr(nfQc0}T35OWkHT1)^sQBTLgO1_zc~*Fwp{?CvFO7~A4MQ~nO$B%UPo&K7a4{MxPb;0zO)a;lmfWo3z!ddJ>+@=Q^+q0vZ2kQ2+HrMvys576s>nuuiJugzw1J`An#qV`%lCL(E$H}1cSjg7A?XIL=$S#RlA5gmnpvf4$5U)2HA)3@d*-=c>R9)RTMWiF>rHK{ko&)$^<S6lAbK9G8IV4&uMf@=24(G8ESI|7ApCISV2t%#DvYKV)!mR4@^7oyzlh%qkw<+*T2h`2|>dV-vf77Uo~p7R8oJu1bOx=JR&k%36&i5y46OxDn>Gmn6z)uoJIVfNf`biP3o2gLZ7zi?8^{A5oRo*Ramp>d&43{6~caG(7abY!#>>uPl&x{z!XM$69g+zcHdb7;c2@Iv{S8(mE>;;ka~dlUR^G~l%h-*^Kf@Ld5{{99_)apN-oG`1mRfosvO*ez$7%(7MxX^is4bz~T33**x&@_rO5q9wc-Kmf-l1qfOxX<!$L=LVy3Q6e61ha!}7KaLH<N(O8A>m}*s<vN~cdFUbq(y+I84P8$xGH~K{XQIBnKYTe*UU>afqM8;a4~Ncm1EMgUy!LiJ1aeI}=75@j2z4D97vm-s4|Mpe7;L)Oh!T`UD-cyzYH=Rp9R(-O7ytKc1V$z;Do3}MguJYTGzwO0P7tq)Sy8{{bNxqUF*JsWNy@V55N6y_8LCJs+bX3Fs2J9?^~Ak`YuV;;?Ei=lFq^KBcM2@wI<%%f{Giq04M`=L8b`Ljk}c3r6Xx4$8e2=~&xDfJxRHyaGd0`mJA~%%|8y{5&vKk?Sjx4{E}N4@^fSY?O*!4`KtTI%Oo2_q$!gg4<iv0s+&U9eAPc<~?8vTQ3X&JoXSUjigbj^tL;=Ggc3+4eC+AfDa1xK0y8Kfo(4p3|WS_?=M4g@0kSmCsh38XMrLth*IUt$_v&`ry35{gK5-TWaDR1);h6mc*&p9(<{}lCqJd@|5XhhVFvI$BtwGk|pXW7uN&XSQ|5g5g^(9exqk)a<+3D+ZTZJN0F;Dlk^TpeHj9h$HOqNl#>ua<F7GxfA-w)k~S001>Z|NDuqXar-H6SL9DXXrfGKxr!N+)&pRjg0H?81#L+j(_8poc{|JmeMhp$Hz?X5WQ_SMN3|`r!fD_H#-NdZG*f@IU!c~?Za<$0?T`XFXd>;M;p$<sG5m?8<GZBlV7eJF2OeoB;g9;(X<UhvD<V`6d>*C9BE1Xdb~oU9AQ9K8_K^GR9cc(yBTQ}=*-Urf@i#r03LqLq4=rWdhRX@5bt0A!6`i!On?3&sV~<5(~=OU=kR+C`At}F6$zE23*L)cLlkY=38O$0z$Wyfx^)%r6{@iGrTB@H5RPL!qMrQ~PH1o$YaW-$gEy0K1<%axdjHH@p{Qrrz|X(KN`LKG)TD+HM8o#s8DKECjolmFKxRZE7hCL?O(=uE*+qfC){HY-^smjOV+%MrVVC6=>|mCpjEVh@_v*qtX)#7LGjd+Hz?&D=GAe!;ZY7%wIU4M&R1PmYh~7s!vC+Ot1R6=Tx3<kLSa2f^5s%(Kh1{R;3m~v~?l{&4by^{yP)W%qsG6vny&Zh*?!Ux!`n660SygzgOU?iyxKt*c&<ITGrEnGn%-+kX+hMv$W!YFz-O$tU^>?&MArFO|5zFAZ>aS78FSX7C^pDT#qI8#f?)=AS+sA|<qd$f&GD&9I0nHCh?B!Y3ItPat1iYe>>N<a_jILRoE-NN5U|FyX0#?FI{P~IejHO;YM|ev)u{3Vh#&qExr$X?`NG|EyNmAC>j*6^BXHOMKpb=A#OP@?ZQ+4HSU^M+_a38!HZ4VoAx*vv$B9)*`+O;_<y+8TKTRNUw5#L?S$17IhTU*#v5Y^7ZmwasD&%u>oT>nTDEQ(hto=`gy^GFIg<+Ds1BiFcN$8CD^DR5~o+Km>)Mj|wUxGn8&gh8hS5;?YBylyV{6JQwUU=2{G8Vzz2_D#qY-S)nQHBb_8#7SrPj0a@9KQoReb|OwX`57{Z=J~NpA!+oVP~e1%c#)t&zl`N|C^Ol-zlu=VBodZN>w~hxUKr?5ieHqf(I+!Q(HN;F@5Y6!SR~{nqA;l|V9GVjIcJe%&1MIaTDQVT<`s-sj&N-ZLXtE&N9s43LJhs=LH7junek4|O(6!!FxY!yD(|o1HX@(?=?u)7MrN@l_y>kp+e^@3NT)oSn<LEJ3$RUQq}9fMn)LS8g1T<GZN)VZ9I;OgUM)WqFjeAIWok<azs^FykS>eT+AOHNk35;pKNIT+q~reRAPv0tZ8=b!UBngFzmZlkk+>YM(J-~ogw!cwWU#`R%;jo^P*KD&<nZDhxa)v-XGPXkNGvFudDw0QB4mwpra64(7Ty%^>^RrC+%h~6ycKmbC%nYAKW&`Vp-+_{@t(&ilj9H&l#mX@pCn9f0@^l13W1S-rh_kGjz0HTa51>HyN@169*FL5O2@~+QuEk2{xr}JoIqxk%qtp30|n-MntcjN0Ps>EC@Aq+FqFPJz*rL1G;%qO@s5AIkp@=u#z+|59I|#*6Cq~&Ea8SJ4H~;ZsFfw4i)u*g42J{8QUC<eNaMDG_~3Q=JpeKN^c@#?hiQvG5l;411KafJzD_H)#)6nT&Om~!4iIh38b$RMkgp-(GL8`2OtadwxJL%#4ISK&!(lkB^wyh&=7!KL8dx`K9K}yBSrYirU^bX?&Lewbv7Zb$2?-?9t{9X_cntc$j=piQ$Zl3>r@U;9usOe0Mwq2$4Ye3tmIz2S=K;v<W^kNM&oV?hYB8i|BnCldG@7A-GMo>(>vJOUPN&7jGc!$sUg-XlXR(!m3H~OU@%?9)YKF-|Wecy$O1pf2ZrtSLLipGrcLC3QDI+kTeIYQ7mnR|lv7MTX^<bgQ;2FZ?uT!8*>h-(6<pp6FCgWqI7ZoY!5!k8vk7VA1^Z89P&&R0b9L}aNkz+#byYUzt1Y622a_`Ln4l1Fa#fc-D?~Kq)6WR~%HJ?s5Y;s?^Wwi<;qMRHc;REHam9fGIl?IjA?SSm---}FeDA<vIl5&!l_S|<7W-dTxg`coLK~xw8A$v217@Mj@qG0lBzVSGvC^{!m`dew<U~djjsquJrFPg|mFyPO<Ad7M`oN4VnrCE1FW0}pXvAe7bFx0G<zkt$*9p<OyQC{Q3vJ=jjAGcR%oOPzEXlQybvbILJ6tnu@En)eREkm&wc((P-6=3SI`w^x`lvo@*N)V|=s-*Pj=_4jF-m4e#l7M=KGgh$h<!dTK_zXnFWE@DYjUN(YS__O48ZzLkEmyMv_@YXVfgs}q7)dS{{QR5{?(bDXm<W5pY8IhE_lt`3J|;l3t=&mJ<2x+T!AxU|zAKSM9xwGlV+~R0uxQXV+LI2g-f4U3krX^)n_z~yiOnYv3CntkoK!n9L?@oqt}}yt9qhvgsSKkhi+u>}wd?q@#Gdj8@a3IK%07HE^#_=>J*;IGfs$80Ds+6bF!~gp#fK(R)#akyFkBLP@txg2PO#08q2G*7_gc|QvUM_mF`+yG1mtdil4S|&x0g1A`!s4$BlnBBctUZij1)^SaGL!8ouc8dPM9`5P0q!@KLZBv>{dYJr1q-LXWh+{lW{`VbAyKFCKPK*4{5yxd2+bB9TxNii&AG0ZqvQE^@B%KMi>IKN-8fBs>lFr)9Jc{X!nZK935#-<9s)vj6o8&G0TJ9RGmIxMR>Wgsh?LAJ)gK8<Pgtx1#02OZ{Q8|07Wh-fKhoKJ!pvG8)Qou>n*)lj9FL+aR2(~;?R{~+5f>|`02!N0K(!W9IP8VAs<ZCRIgd35DfbYTuxTjgUE`e?kO3t1vES7s6~g%WalCepWovT-vfU1Qe?63)H{>h&DK|6*9LmKo3}voX)4rWDOe|apnA`E86z-g(SgjA%_{ImGf|a$RO0pH{e=0a1yVYGi{6DFN@Pk@e+g3Y)E<kNR#b+q%{iA?sG+-aPqsJvr^h!&nCi(M9|!)1gbQmy>@WAccrlSAaFd{SYsKf{jbd27FmqB);cDYruTWpoY3{$RK^ewxh1$u|>aF;*7!XVIo0Cc*Ou)Bg<==%A-<)rDa;1EA#TmP#mFm+i0jLY3>-nszQu0_R*zax_^`#TK>xlBBtk7Qe#*Wo?Lq~Hp+Qn^qG>MjWp#XIXcOs0<O<J?>eCNYwLBCc)#}Uv~o~J}S06c)Y=JcY#rh1H5_HmP<KCOyIpuoWMtTX$5zNW+tTiGqcRr5|JqQ|Q&yd?JJLCum)?Dda;u^=pX<@YtkqZ}<Gblcu@faHV;(8x42mNU+AJOKJK5HXzLSviv)!Tlb|Lp6?KN&c&RTV_Gvp;Nly3X*8AbYx}49Eo7ihP9uO3*#}h47ml;dj!`2{JRzApS1Tyv^|{3kacteB&CAd+ca>wT<kTsRqO{Wv=WMAon|;kkj+PKDplq&X>s9DYBWb(g4-Dk>8k3(j{{%YE+Iz@Gz3=EdwwggQv1|)3c%Z2ZmRj&iiT&K%KMC`x+rUM(O!x3wJPcpqz4iFlbw|ZcE!}72<a`|uz`44()kBBZ#wV&K>r+b&G4CFTfpp3ufdw2AB&YEWRsAzCT5woB?1R<z`u??Cp=SXBJ7p4dws!oR0w;-+S$-1{Hw<SQbioYZhUwQ;0K)!+h6?u%CKe^yT+q0omx2x<Bn&3o_`2t_26=jpo-%}p;-}zBO-a1{eVx(7W8Ujg=S%qs4@(8z;3{R-!SiII=$H8aDl;TU<KC~SgZsc0-EeBDJ!rnOB?e)3vtdZF45Wg+n4_BQN{RiJECoFZc3UZ$Ff!cb4q_o=YC3X0eAwm0=)tjwh#xV-v;G~iv~mw#>*Q3;DRy2OT}dsC`C{u0Wi3tN;vW|E1eDnL<izwfMD`ZkVBmWz(g30FefYSxotB~x6PipMo`Fyzqh8Yt<Jvf-+gn;vbCAD?dH7GDZBRFE!E#?H|NY8nYS4>-o;d1>ngYRbGy1`hy>+dtj*0n+gqL8sk)}GD`We{jk)H{t#_qvGuGC-)pq8zee?Ca8Z-7y`L|bcbGR*gH$Ry(^<SMqUUxOrd~J!!ymEuCbuYHTU0>c(yw^j~U#YAl(TR|lh)_*tfIo)E;IU+`2E*|9jlJ72Pekc!uA;(R5~>C>I!HPsA(H_aw=|vW?Y3q<lhKcX<qy~aiZ3P!9|IIy8LAltm>w@?QyPV2zLg~;5(yKLV3%EPuQ%4t{Hh2nA|z1okRT$$`hTnQdvmXAyUxuaud`3L-H^SnW9t6x8ziXY!(;<hGOR6}pxI3b;|r<<P%Psd?`E_b<s+D>Kpq-i+Ll7qt4g>d8Rfxzn!$u!1`!oeUdA>|@y9cqZ}gnuc#Yj3?B~enLPUk`N+GJ2O)7aB85|i292t$);N6UfbG%k7j=4AE#@_DHk#UMCWts+n0H6+yW;|>VK@ex|+(WEm>3ZQa_pPBJ*moA-ZtL!uGEHyJb-yd?cebwEzXPvxwlUYdwF6_%tes<iV65Bf0`1)~Gsn*whn=^tkCKw*eQ4-YAs>hnipXPx!F(_mtik6{F*r$afO4X-s(B~4n-GEy(1TLZSnG0e$pC4|5+Xq~O`QLWgiitq%k@B)gCHOzh|mK9eKwoVDuoJ9I!09ClzAd#J0Js}&nGv#uvyGj58PzQBxcirS^X%*8I46$iYX?ufW0mipAT#BE9HvHq!tP<>T*%S!BHiwpwliq%bPTC70Jk`WCeG@!Gx<Bg(jLuK_!3FpU+2hL6vDFu_n?ZVMcj)Bzkx}^*}e9H=tB1X&!|R5K9u!LrjTquvs2BSyl-Zsl-A(U<=~_g0no9$4V#1J4Jz&iHiaTR33ywLy91FRZuWdSVkcnkf}t(W6?2T*_2QUFPT%bTPmT%vl`Y2$$E|$xtO>}kd6)l#v>e@k6MNejRXzbj}4T75)&Bfebk~bBn96KST|_JW3&t<W2#NT90W=au@GZ+-u_=ru5i1`I$P`2iEh@u+EzKOId6bGPML<DC4V#fxR0~uZT!IDRn=z8I2ah-6gi>!%dDXR^!d1twn#s^;Vk=^vQAa!@FvM;D_+_50(a^_&-vW0DOx*DLpN<AXAWn(Ia^hK*kH!mRvDw=;wciXW1Fm5Cs_BVohjouRt|@4l0?`KIrVH4b@MXU&G8Pgb={hxtv@t;ayT5kfY^su^*Nt0Ffbl49x`{C!otFs`#tFiIZxlLcy8O!Fm*beiOz*bvmNxJ#_g4<Yg1Ja=cZ-^1QQex4J^(W78d0Ntg{vB(o@31((EBQ784T}1q^g5Dkvs66%!Ji&Vq^w4ut|sN?b5F5TR00!4ndmyHUc?bb;hXN#~+jqZlGQI07*t;9xGK%PSy3%3aSA3T3>J3gugX{Uk8o1qM!FBX}H@m*C;SfCa|Gg-R5NU}4cf5dmW0Z^4^DBv7dXk)*%@N{Z((oH)Rj;t_o=^!3|%cXNyla4sy;J+-m)bieJQn=H4TvDW$<B6K(xb(@YobL^bcK>>vW!;pAIpveuX@6dsOVADjh%HwE1JcB6`5)*`6pa}?RlM#7OG=YdpB^4G+2n3ay&@n;+A$vjy+EUGf^}wQmS{E4xx;{eMD4Df^CTruep#Wr9Kqw$O5FNZwbRh83p@2}qtc%V?L}X=T2t<GoVp&-iAoxHoN{?X#)3MyMli|D7zdoH;du6+rl-Sz0`lX;R_E1z_`=yJl=~Bh!U5u-4IhBVOZ^(xA{|AT3HTB_}^Wfkda(z@1!IX8~0i?uXMKx{^K^Bxk+&pmb;Jpikes~^=ERKmoWQk-vk<#NRDV3>NK#NI4L?oj&n9Q_5A@$&a0|$t)Ja8A@G!oFkp%4fVQTXWyy;5jb!rK@@j7Fo;BaJ+kiOGrzmKNOgvk4(l6XV6!CPnybaTjO$0YgV#`1xqm=G5?2<;0NhLnGstem<X%FYFI%7zT|D-VcTuHlO9;(Vkoiw2|30vPl66BotLC<u_`jgxFc3OsJxRV`PK$Jf(|)4w6y{Glf;^P?wJqOKAlpqyiFJ@E};1K8wO>1vj3`hSE(6$_Z#Qz=4z$OhG|Gl#_L0LE^zW71NOpO|NH3wb{8es<S=p5`x*sd}OL2rgIg+WH!r-L8LGgaDk<HO)DF$nJy2LgL<FLmxvfrBnt;n2nomq6&IVtLog8^{{|#L(u(Cb>l&j2F1RbRQI2^ejz_{aLvi;9U>*Z=>oH)aw_fSjE_I;@+*Fe=JcS>H68cOUb}f3^LSFT>TXuC#cex$E(;rbIB@QDTWj4B+5muO|A&npjl|D!g49D_#Z<%OhM2w)2{Nl#suP!-h7FSSJ@DuVvLM*SM)K`;gQ0h2oKta}MrGoK*@WLaM{@8BmE@kb7imBqrj6Si6{bJ@cT_zHCRO(eXO*I;YzH6snRSZ{CSI1MVVc0krfbnFM0g+)cn#Q1DN+88L4coS3+3s9x_sz<B^OG@7=E$hq{k?A6D>rM-+){o0+45_%PWIkd`*+%0?ki(1xjB0#ds}bi*0#Uy_rI|=D@)&X*tj+Jte3fUoNXD)XU<RU<;m?ByYs)xXSwOvb?g78JL6www~U$l-I+IC-{xiKcZ}KJIn}qNdpd3#=Zv*^=5ng8U+#U?Ztc0evF84q%Zz=#Cv#1gWy|MGb*we|YG(pFH9Jqzf)mPa>&yL(U9xjOOXucvt+~~;clxSZ?tgXX+?c7m#+>;#W^VQL<}RDPGiI%^_tf_7Samg>bIz&1b1k(UyXUub*;;Q?)wc9?^IvnFrn`lYp6+d3Grz~<JR%Vjt*G6z;Xa#1TV2sc$V03%!Xmp_d-F5Kn~c5t-qm(=&fR}m^K$z#*1gTzs@z&TUuL}TyvwY-Y`d9x`zLGZzr1c=KY3esYxZ{5o|~uYc6K_EM^k^J^U)g0&_~b_WNa7OE(teW^l+SnSWBm#qio44@1w$+e{)CDnEmgr`*-Ko+3q`T@lzC3)nEA%1vm3)3c7VoL2ZpfWo4yZuZGGvm*aYC>U1T)wx-VRaxwSc*4Vq>UdozMh`<a=h#+&Zz^rvC;Zum&c<obLuFWl0m?dl&DL@m|(4kOxxnN`zX=-L5n9)dK-iOPm4d!X41(VE(gZ0*A!DKg+#bksjWk)^>=4p(kj}H&2SElJ{0Qe}0R0qEI;dvt@kBNl}m?EfTRqM145dZ`L0ssSY7$6*wM?^A-I1jTt?LI_fOHqi=gQEy76cXc6h=VkP5CQ`TW`IO6K>`8_wh$}=#<g;8puvE)rme(I|8pH-nIahBo&Iz)Wbea<&^RSf^IJ<lsQ}0@I1!|cP~wbO0hOK<Z}#Fir4<LV2*mVg<kh+*SLB$HorR)IVX+V!uM~t=0ghFdto);MOOdRf=m44}k7fjHO1(1RyN-PDF^H)FM!L5Y?f}e<f5i#}urU+@{SHoC8U+2fRwE}+3OSNK=KjBVW0G1q1ukqEb<G^`x^jZ`qTJmANaSf%_om2ic~oeYBFK_-(*1x?&3;ho6a*-W7yd7mor?;lIFkAUOBpc2|FM0rvpG=_a3HaIYj6BpM1UvS4s82h98_^V3b|3ACR)S2N{fFVpxxB?s~bxOxf1^8pFer~TeUjKUyXEZ*t4d<O~41K8j+DRiLvpxNj4%=^L*F^mhg<n@Pnhn=l=%MO8N$_U&3iY>CaIpC4vO<?``XW<8-0rm~sR9@6Oc*>UkIy06Uv-6+@}^oQBGg3o&bN7}18Ag4cvjcs!INHv;v|FCD(oC_%5?SHpAY0p?w|-c{FgLCDVq!&dYswSku{;mvwlvYJ`tOHV>)L~IZ4t0y5{IUa#+onj<n65%I&-_(*?pYEgOEza0Is1|T-_2A#2=}ieG8LBnR7i9IWvwFz~czE`hIB9m1qReu@x>kls^ajnA7HPU(+0g(a7=pCpQG+F?O6o+Wm<A&qEefpShfAy=MR)UI=|)YcB0qrgl?mbw{UZwcM1UZ9rl8y-JxK(V5dcwRP4%psfu)#4v>b%`nm!$1kcG&=k^pAhNiD6FUDWemNg~AJBbxJk<r~|!-*|M=;vVS3yY#c~w}Z=2yu1#bJsdjA4gD5sG(2RWJaS*4D2*)Pdo7|j>$}UQqQzVpfRC2g@8V;RXHUGxDNHpHeRbj~C<GcQc93wZmNlk{jPp$kCtoplc7C8gC46Yc<HX4ezbW!8elYxqi-yGFeRUq5LE!_6Hg~8%i4!^$LUwzLVAQev4xz|pG^G#W-N=zWtMk2^cy9Ufv-AODyoV}xLI=u{CdncCM>B<EN*Zs-f0A$BQhd6-!5#yjJh^i$^l2<Sj7{05E?y!k7ocvAyh7{z7NCcCsfwdu;adk`*L!4_lD=a5hF&K@VW)6+$x`mGmP|5j|75$MgkV4^-FtfX;B$FcD~Ax0l6_5pouT;>E*qz_AM<au{@qWqck~-Eb9{~1Vj&PExBgUJlB|_m<#DJ_dp2{Er>ErTV9M|Kgzt+rCILqj!OH8H=YbjLNw2<WS{1>{RqpbIRc9gPBMQDW=vp&?4~gT^(mBoEkyHbs6a5<8tQ#$9P2IPr7jYJrXU4qLOrRXHKpg(%2lr09QDWdlJf&1(IgEFB<+)Nz)A~NfNd+5;ENTpc5tWMU%Bb`ojn?dErIB4nhL$C&Y)?<?23y_QUha`=oCzZHbIz;Ln-rZajjJEM@J>pA4XNmn^pM3^#6^_~+H7h>xU_DFz(T{6GBXxL>mpr2+?TkWNss{B9S(-}8Q3qvR-S#N#lKiz8uwI`khYQE$wtxZr)W_~@`EXSwte0u-CUt$c(_xZ1(vbhXan^Ql(8(Qh&hM5C~IM8@fT-Zz5g*|{}FXYX8I7vW#SAbzn|>JmFD1%#er(@o?zDc%)Ls+a`egtIr<M<AIH#gQ~9eCR7pbzbXQ@LWW&Xme=!G+RzRZSO@fUXXQs899g$xMswod8*})-h?37vGNJ`rjPZC{~$Y)}k4<hwSRV+K$sfXW1K}eQ)E<RS5(L9sNFn(C{59bUfFPFP^QSya1P@oS!Y5VX!G}Ny1-ML9ym@UJGR!*Y!6TmAe&{p(_4~1SheodTVRH+DSRQ19lg>R!zOs>(hJAwh(NVlX0Rj(dCZ{;<S3KfZu<GI2w8Kz05*lHBKgMzYbk<XTcX**7^Hsv$^)gW8GVbk1SE0Wkrl;-a~Cg2j7^+``pn$VV2AZ?_Mogu=j*@_$qqz@;L4(ysceybtbx#DR?;BNy}NsmUAea#Zkh9F(g+Opbg#9cLnG~>^{kS-8Fxwtg!(Hcq!LKd;JZZOscWnqFNkNy2{Ey!3n2t}~q6_76mWher>px|(fFROi`%VnaMZDB@{A2n|v5#-ex&+D=)ujgkO#YUrm+S11SfH=i}n5RlSt7P5?toK>tgjzT>6XkWmo)lKW0x{ycxIe*9Pmscr9TlQ#S#4P0I+maU{Z-^1)v>q$WNG2VO-zjuYUVrqvyLZ>px<z9t^k_&3d?QMrGdsHeqPnZM&3n^jW9b^DPIHWp1GLlWK>6HvxPgyC~`w9GyaoA5FymUvfiBfCYilhrOXB>q{tb4*ON_Ze7S9u04$zr`2%(i`WMkcZGa?Ay#a=ATru!nbG<v6Mo6%oDC1j)z?!A#DNrq~)1Re7UA_7L!e8;2@sy@l@^s02<wx7hN;WwRKd>7?>!i3BM`*anrr9=;%vW4g+kh156An>SK7ekkp0uB3;13`L7VN-{m`~Z~uhrq&_~p+@^<*+wd}}JZDfnJ}(^U^+RRP<|5hALc{Xs9m9r_|mLNC^+Xm%@xGHUUsjJ~Hk;Ac}9!^i*R*RZJbEMWy?P7q><JFQUH2PV83ad5{-Ay-VO?g*t2(Fsa93u!dmnMcu_7npF9l1)JQd4>7#5(Eptfr%xW9bOkh6|Nxm&fIkE1<b6&7!o5U%}c1c?U#i4cSj&zpk1L_e+gtikRP~D*UeF6R5cSw)rhMIk46mOhNw2Ga#QdSMcs2$7>B5X+Z4MIaau^>Y>7BI+gZ+X!(?hdp-lhFG3vKvw~S!N=eNq_XuKx))50$&cyGz#bL{#}Qx6)NOYEeITQk*j>dCaD@_X}`Y9<TGXo=vw2~6%yb1)tG&J8F6)^Q0Xy3tw^vQPJvZNbi`TO%Dxt3n;c6@bq7W=8C@42CF?)-q70(Y&Z@*%v&(6>^3mVLwV6cH`BYJ^=ike<{%}e|I5mDRUOy4V-#~vUB{nKUm>15h8jQUoJQNiv}fvHDV_O;1U0h@ad|p#0wytO^2-DrDH-9lZVMW*P=L#yNNSUOS)7(Fd`+AZPpB$O)|6~D5?@!bMWJAMDw6dj*`ZF!Q5|=j>yAfim7{)UDW7^cF*|}c3%C{_&n7PL{S?k4i2@d_%2lAIuzgo+Kp!3^b6nlJu)JlMxU)KPy-b4$spB3NF&@OB|8cUO;9~OOcHa8aZaVWoZJC|N2gY<>%u8YrcKgZ211wai5Yo>T#7N%TRzKKmoC3(Idzg(8_7IK#1ph3D3-|6=EHNQ{b=bA>O>xf7aum72$-y2`4SIZR}imLUo^$sU_JnwOEYTYD&crw+c~{<_G~SbsM+PA?QzC1o)EhbtRXrD)#^!PZ8A)dD=ubrzPBx~rf{^3D2v9pXI4o@JusUiuvH~HD^-=q7Og7}jial|jrTdQ5J1ag?9BY0S`{xxT|3Xv6Btk)msWK??W@Frgx*Mzlaw1Mtx8@-R+K@lZP-lf{nJZD2mQnjcE%|$Z^$pUyn*-&Hh}Q-lSmDasv-gXEk0BpStCj@PtXQ7mxUr{zi%w+^!kvH%$U{)`4}&wyDoCGv_yzMeh=53p&BCVm3EjJ{E7{3N)Q-f#~wN1R>v0Qn|O~3&<n65BWX(w7Pae~x+p6nsAV(k^593HLW;>e&MEzDho%w@8Pm|r4>LIt-DRqQ1VR(;L%FsWV;3*9D}M99taaZ;Mrnh+Y4Pw40y*sK97q?81@*<sV>1$Q<18Ixs3VdnzkD-8tv=+^U~=qECAXkRMje9&<n+A><nKAFmUlYhqru|G{1(Q2+bukSXf!cVp+6KN_^Q9p=K;(p2!*aZjRYU=ajlBg4t4irZ>XMb!GbGC6<OJ6<^pTjko#J`EEkSxGy^h}&ydk$*HDX+Z{7F!q_sM??$Umu@aGl#0|Y{=PT~rn={a?-Wb1xq+9NPZ12h$?sjH1ljDy(j#}!Vl88p$~YGbJVODG!ZF%;ct7eK_-@ZDKmZ`l!XG$tpnR2}#e6fw5POblb%4s4L6))u|44$4KdkpYmc9bK9q@cRG*l7rgVG*8r0D&47WNBe{isObL|=R<6#KIhU@p`@1mr-xfYBIj#$rxY|n;7(XAYSk|Q<=1mevC&+P`d3Ws2KF*T98xlFse)J=y~CX;33s2moEmoB`5!mY_ZD9Mqg~!u)%Y?&D6J^-Fn2aX*GkUqujYOKF4Kz{ouDoaZ-It6715ZA&tbBTfSnhtAswMMZe`~GXhcTjK*x{<1t>;iAYz%pw&WdsXI508mLRg&G>sYbYQmEa&)x-^+eP&ftt+;lyhjA+6O-}(HB?moaW?Kn#J^(i!=3$L+<!VY!pOlD@|Hi*p^kO2$g`ica+pslHL{I8FlNbT)qzQ&h_;A>C-EnS><`87DySu`7Qhj1*#USNcynyg^#}wL^@#xfql-%C6s{J&zl}e*`?u~n9VSbiN92aQ2<RBXpskbYvXFFF67{ZR=@RJzbK-zpT=0JSMwMhO^-y#n)IgKFksZr98}~u8HHQTjh1~msYlGA7{WB{C%I~X-CwRg8y>k+@TjaE2BM(c!L?Fr20V7b#Y>+4_=%N(6v?4O}d-#6CThwF}Zx~-GL~&H<$ngG0xCK<Jq?ErtWxfw!Xq7v0iY%7){z0y(jdm9c&r%{D590ziC3wNTEEnBOc}L@UORAJr>$`h)#gS{Cu^IMES#frw4H^F~G9WU)4kL#uqV@o|a;Q$1o{J*B?KmAsfQuIdzoxAz>2VgQ%N$)w3MsoTxUSOHWZtxj&>*1gsZI$S*zILtc6yyd-i);|GCwby7PX}pohVdsvm%vZgB{9Vau#~fM10)@Q#DwO3xg?Sq-uj<-8f2Ir8$i>r35TA%iGM0KVSk;6cL#3zt74617YBJZnBIt$=_ff7y={dP=Aj<e;9Qx^@0sFa6-MuH@9?5X=9wp9eiY=#EYOVT6W>uvx>O(4T~FjHcfA7l_az5ySc#r_3>C32b2vM09lJ6T?Sd|N;}|0O$(~_=)Y-bqhH+2Wc3OH+?{izcUry+wnL&jie|vp*<Ey@6u~EW{*^^B)iR$<>ltqt29Ee4hwM+Ln`2|wx;_Ji_d0Gr<4ZCe9<S@S^lS)Yn335Ta`D7wTl0PRj~z@oo8jMzo8B@h3KJDgY*C>&01HU*smbd?<LcI$aX)LzA73RXZJQ~pta_O<ApL0mlnr-ufxHw%=>=^kQdSIM6@#xK6Nvt3PULx04wZtFB7~gkc##wHCntai)y@CXdQeSzFE`<3H9i17LrJW`at!I@s18>vCLWmh`+ZVK=^hD6IzUCyqS&K$d!6zQyqHJcvTcVEzgqCeQ*ifkYBQ<RWt&Str7xCR@CkDLEBZ4cOF@1%WeZ(kZouy3Krt?p?o|nPq&&n{WUFEcz&aD4GL4csl7bx-B6`7N`oSge%pAc3hdam!+Oi$=41=UO3iwc3`&_|Aj{)r@(;-zn&y!aQzV^~lq^tNK^u(y2C!&7@!hV#%lg5cC)=s!WcBVm|E354{)4s{}M7?+EMlRkePUy#Yn~ICRWgB^0>ldnW1T$8G2FFD%8FUDmj$?%`UWQ#oNy9~59{aARpS9bp)%tKBiFIK5;Jbl99n!`QTppqg|7wxpc&;c>B{67m5bA59hVapX3Z^jh9K9$cvz!!EG5d7%NYbSzE#=>8c;yjSO)y5JqHkBAkg>OIpyvbTR+4UsIWoZ8D;+Ph<;%Cgp~HMd&hS+g*&YZy(Wn%D7SNtmUFGx>tv^XHw3?Jx;(Ak*PT95$hDknFBH}EWdFB7W{hC^CHQrqXh<*xIyHWlh;Zl0?#M95B3}9i6u~Shb>{Or2YTJia!brI%-eg9w>qrt?72R+$1OFl+Z<Xy5ZkFXwHBChZ31WP*L@&Qfwy<b_N^a+hDzM6nS1Iu+&+Uj+$^osgS`?zDBTLdFY1kuFq*bwlLL2bGwwz*c=415|WHhG$tw&|G$Cv$dJPZ*MO<&?QS=%zDr%&7#7GFhQ{DhbS%wL=(LRm1DNQ&9zN+T>H?*Slil+0@JoRalV2EGqfOQtA&leNB`A2)hw7=!7@23m${4`^xb4*C7}R?xvyp&N)IYU+LcdfjsNWAm0*RBTT8I;7K-#3N}aO6oQSd<mU2$Yuf<pt0FK1!_pYVJz@@>O5$p80AoJtK6nWlf~nkRU~X~43dNq{X1-`C)_90zaS0eex#ws1ChW5x2kTadXyssxRQhb@d#N~u>If~Hz8EiZvB7Avw0%nBpz#C=ThC_!sw6Q!y=J(N~nYhi-wT0d2Hw{tej>hd}U7tC}Zh4fVXA_B+?DCAiGJxM2FpS0Tl~TIB=R<f-vkut~&Bx_B}rijWXmCZuoy$H`RsVn=u7S);rP)0(08%{L=e3#dE?jqp~D_D=t81z5kTnsIr(FWz{f4iBVD?r2FC;j=(4}kUIGnmp1feW%1@c%*>rNQ5Zv8!HEC_LGRYzEhm#2pkuZ%1uN6^eA_I`LheS01w+mEO2cw2rS}EE8EPL^>Y)icvHqY`pszn~RS#qvfkLi30IOa9S|UuSnFDIx_|T9i<=YN0m5B;+6hP1z`^_CbBF+|It!J~KDrz@^Bn`s(@DDA%p5-Z*;|P^(ba@dkfT>C$vU&@^?8D$w60Ja(s|Oa~$o7c1vPOJYfP9kB1nE7JeN00=Iwm-PVL6Al)mrOEr7L64CoN=CXfJqU5`+q1T}eBnBav@k13?&h?nU|pn<&M(ZVk#J>^91LlmXhsDzr&m)c)d)kOWa{M-~5LHmvGZp53|QG{?$hHha3)W>XXD2m{Un9iV^w^3!lkgqhHi^Jk|}IK3ZpW<3b)d~ZCGBzy-BEB&=U7wXt-DaBddMIWj8?&zbts;Gwm6Of(we3pthsh6+$!q71(P^ACLq%P4lO~-jwbnQCO9?j$F(2%|vpro9EgUvf<l&JUxx=FrvqeIv2f=I2y;U6<XafiBZ!)Q%{nhM2hQUK_x<*>wXpgIr_P0syT@F<7r-<++&G&K#0le;dn)Eu?EHzgedBh?-NMZ&6ASw-iA)x{yIXHQsRSOfnXEEK(QY1Rud*s58-xQf7S^Xh=#a)%h;or0~XP}0dcB8@MNTAFDX#Lf(f1$X0`gb1|@FDDs(jp}<bnPfNuf{i;37k=rJOwVKR`&mHfN2ChaDir#8iRQtE=qC?VfMeN$b|J+xXDEl^MDw)cgDie~kO>SOLJO2zolIdA>!le9kx!s{_@$0Y0kjsu*k&Jk**mL#LIbe3kj+Aq*Xrf~CT)2hnkQ?svmTIDoruGbQ#AS6phUHSFPjrqgYr!p!fBS!pz`(blv#~dZdxZ1RK0{Uh^Po8nBir5!iYIL+^r>WaUjfU*;>>_ovLLz^_SL<K}H44R}^#xt6R@TCq!M+peoNf=9AR1qA|%z_t|(}I-+Pq+KDQ756fwy6H_=qP4*I`AUEx-Q1^qENjj7MUkvEY*nfORl?XX)=d(a+0Bf)YD034!3pA_b^``JH5m3-rtXFlwA(T*3cE@7pNvCw+PH8TE!20fC6kIu-bcrUjhu{$~oL<CQ7NXao#x-1v5SOz{5>0Fq`~qdO$NBkNX+eTjX;{x-O|k1-u1zz1rIFuqRx=~tFBy)_lCt_G!r{ybl~*3qS?^<Y&!Crx4>#OjRFG;$!%rA~BG=S9Y@|G=V6H8DzOK6tku1)3W7p-9tx@bl9ZK-8sYY@`Kv*y6{p(vFIJn=rQMB_wmE8abpwmlJ9#LSSU;?XwR}RMi^?^C$Lm;uK`AQdl0P_Gsi7-;l62$wG&kE;e)0WPHCb3Kq@8Uv~pi03vI0iA2?}In-I9ODr&J#!>x&nVHLKS%3#*3lFUp{+(`C2reK6LJGDi^cbWCN(cJv{<FuA;%b=i|6Re}_`*E@``?tz<!(9_S9V+WL_IGNLYi5w<gO9l6{V+}T@5$Ks1<bsyxKC^RAXp+ct58K@#B1#p|LX%XFh0_4LCWP%5x!AmI^QkaxeK8ZrNFdO$0txuiWo$i}aZinb;2fdXSV{?ev+Qb_|ElWem+)-lVXKtd5(2C9C=NUgJpc5Zg{!An<T9g|2J=8y}`YI%gY*vg7^vTs~JA(|{o$x)%%nPYl5|kV*0XdhHU$H)qp&vNkJE=J-`zSEBBuRu^bYyJ%He%G-g;cT9+}>Vg7_<T6v*Y*2k0;sF4R6&Zh+ja_a;uaRWezhYL&@fu23cEFsWV-Gg%cE1b!d&2Ioi4VW^5PXL^wJFl={wDWxbiUcTqSt3G0J7VIz%&)~ci1bs;7R^?3C`U_iSAim<Tsy^}BbY`pSa%d3>P>IQ=j+UE;O%us*Vd#qH41Ul&%k%>#nLQ9-Olo1sIBQ^KMQ%L_;N5Gr6vLlvG$*h0XYDEN05oPo~+qUJ@FE?Kc;RsUchJ#zvEHwuqtCjz8Jd62T^x>2R8qY;O=;l4kGpCXi&UEkHia{F%lm|UO#F~qZ4~&l^8SNSYLQN8s_s&FSVU)$~J_gC0RKQnxwWkGsk1=E+rSsiM5+xF0$SToErhowHjclJu?@wpl%pVi)mrIbyk-jt}78JaFzGT1`+XJa-86f>Um<NS@BdFd>QLYB>w+85+<?U=bgJ2IWK&~|Kpv;*z^LAX`hN?*dvMiEpm1-Uy-UXTRmc=%SDO@Vmaw>6hZKo1dUoe)ns%LsoqKG~&pTpQ>LaUVg1>2em<F88cHQ$;a;8V=eQZL929l=pxe{PU*;pm}Z5uE|CeM^o)3x?2)0on#Rxr-r3BRV6N5g<N3VA0DfuKXNd0dp$s0T4+ul%KpA3sd?`x+9@Uy6MEBS3E*gO20=O^ixyw(+h9fUcQ|IX1Y+d-DcL7o;|uXkuRXsF#EY*q8-aWKI%;DSo;B1K3r*{QGWv`HU{sq9zmnPhF8pzA&8t%3|=cxUtO;ftAt}C46pCLO3MHkpGa*CVDC#OFlPjy^Pf<P{YXrUX*|aUMSwIErMC6;J!)T0u_*}b+OtD+?iW<UxE=C{UveNG@xzQYvFgn%IuMsQvt&e+0}<CY<RieZuh@(-Dnxx0jM)=6cbX|x;tY#ObU-CE+{Q>9*Vj`ABn1vi@nX&FW>6-9r>8FB4oaiA?g%GY2$yxlS&o22yb7AE-+$_+pW0i)YqBCC3H{U}?l3`EP@n7n(9Uq1VY04?TWKjO=+$)(_W4+De1Xr4iY4Dq4GQ31vJO{kvKFPz?-8-%A8VzRL0Kg#7YE>;g_lg8v7$kmoXOan^@`U`)~OmktE`RKqPD#QZdY@=j&41AQGeliY?Zq`8$*qI3<w#=PYL%myDMXDKc&TU=Hq7_%i9<8@&%<FX1*jep0xhOR}2#0ope+GN;{!T3=n%o0(rg+p4T6w|Ah8evX2_a_M3GjYNw*GR^X*~&N#hKT=>Ww5Kt+`bG%n0Db@n`nLE|ib}U>*Lgtnutt(O%CW(d6u8VNca(9dp(A`l!cz1Z>V&%QN<4w0hwL>yrwL_HKYc^6td9fT+3v0#y%Efjpy*6w|)qmujWK3WfGvK<-hZ_F010sPHuCK^ZaWIoJlRhR!xJFnDp?S_~t+9X{K5pC5Cc{|qU7a(Jq;GHCazM%R>Gd_M#6Q{{(-V@=1WD5W;0IpBzW0(n?B(2MEwDE9^4ECQIuD|e1-%Wo62}3AJItx%CykA}V(aYW?v_#WMAi4<{WVOP&OtabYY&(xQQM?@t8lbfzPK#eD6`!hgw()MYBi83O}WmHNRD`5_U<6fNtune0s#Q8<f+oJXv(!&L5}w!`4ov2>+Ci+)}cNdAT-D5eTqBC!}4#cb;#*t2#?M)$vOk!I}^EL2lz*VV*ngkH>oZi2&B?<>}887Wly5>xDW@#F0U_hs;1~_yT-k?Sqf0nVqW^uRzL%aAQb>hoeePPn)AiPv)B;yyM{SqM7u?w8V5V-LF%yaujou!Jgigs<p3rh^*o`Wb3#VW&fOx7JV!v!&~vAa_1Oi-S}1CG>ln^jcvg|zb$-HMROyq;blZ?-WSJM`od(p<f)uu(9p14Uvi;gt(OR{4FcbT8@o5)u>G<+_9B|UTnp`jO^gvz)%uF-7hb`tYAW@3cNeq5icb2FP7&ZO%*6XdSV6wiOuLpV2*?!lrcNI<uaJx35!^N@V#u0<+j31HQ()UEF$pWk$T$%Ot3s3`!#1h9j)-NSOw=U)o(wIDt>s<XOTbeG^;z+}n>Ta2Om`e`~t*7jlt@`E7dilijQ0*=)axhHvK42C>6k29$V={Q9kG7Stli_EE-JYv^lFZq*)F(!U6SiM2loxU2I4>z(QzmR$0RVL&f)v|dZ##H&R%B+k4r=t9qvSGXYg8D?Ys#`!80|$kx)57Gy@ik&@iIvaLW0AVUa6t*can)Au9E}|s}<~AW^FQs`cL6SGx<Q%V+;!B^`21UF-w#YT>(c2%pq?*c>V@&7S-<0AV?=Depo97zGWaWpKY;gQjLn)L5?p*i5#;)qSdfM+AmbjyfUIkJ%yidu>7=j8aaHrUQy0;v1$kFolb#56XwO7<xTBz^~!_7^%PCt+pS=RBhWpA^mEkR;0)92b~S(Y4>d(lO}6Hyve(%#K@Gx>;3S>C@S$v%>Qc`^Z-p*PXqqQ^@d5CX{XarqI@AU*i^{Fw-$?m}YK*Q0GjU9>KhI7q?C+I8lgAqw2{Y~wmdysl%caD>?RtY(KkkGD3h!3mQc$>j;;M*mXB?UF!`y>fA_cLjW9I1CM~=jeLNruu6jyb}k}&n{<O2)IV`D&A2rq#98c+yDd@F(cI&h2&rDR?_aa>;li6?qa@I)toDh1<n!Cafg-4cI#uxbk%X~wv^`Z$)fv6n4HO{LjNk9-E1iI{zlFdw?Bdk{0v(brI>1D8oAKcKIyXU+W}o#9p&vf09Hsqx_!(I2L`bF?@dptb1Eh1E$x0qXQG2y*vBOT~tp`HT~NX}U+b%CsxxUycmhRj6XMw)(VmbM2aj&u}Wk{~Zh+RT$Q+=%}U#*jZL57Z*D0I19fI!-Z)fa6)(vEhTBeUjz9HIVRPhsuU-sd(yHX$^n`4F6<WoRl(Hltcizm8RqOi(eo@lV~K*o$?s1JO0oc`>Vkt4eWo<VW&Iv$4IN))dK_Y5Pb(fLw=yUsoP{qxVw_+Y6heRHN`=;hCt$SQE-<bX89v=ma|Py>IvvAPq0hcq<f5Qb$)>2?D=b*zj_wT6SY3lvxUO;m0*CmRHq2Y&?VYOj=`5G5G>)=Q<lV6aoiO$fFC{?hHy@Rl4J;L!m`_cHJ&wI&uyJfj9W;`v?{Yb-VqT+U2f4tbs&y4&Q(6l30)_cTa|S+7%sQbV5^F+wXc}#kHz>096suRV=*o#pm_;(IA(9R(IALDcLQ!JeGTeDTu_rql8T40JYtsr@;C-Ze6A3EcmFZO<bmV6*t%)Ol)*W%i9XOH^^l2_k!(wnla2eI)xTG8h$qVXImGJe3>25tl7lhCQHFOmyEURyHmEGB3GeE%xHWHGRsUt`pdYmq^!)y>J%~ps>2jbhg@qKg)XUM?cQL>XQM095jk-93n7K6qdisW9Z<p@KJK4@Dc#FPM<VTbyZ^(DVeb2`##iRY7J<HzU@%yJ0@@3}^YT#6lMhge^Tx;Fims&ra*+E@VGpG44+&@O`^dQw<GfYAfEcN>;%HWS;px0&)2-H2W@bqq>~pZVwJmgE`?NDUdfT%HjXju0JcQ)@g8LMn@tovO3~!R3H7EEs|z#TrXPlRuF#Nr(=|EVNg-?`&<!SF30&b;cJns_0?cj#G!&Y2ng=E6<p=xPC%VCDGE)5C(*lpl`*nc_n8*!I?kze|DVcMk5YpELuVsjMv~?vT9`(xLrFIRRC}>blYOp1aDt#!4a)lk^yRtII@?m1>c!}a%fp73tp(;U@cX|RMhB+0I}c2>poFHYgsu$a~-kb9Cr2;rXFu2?p7BuD_suw#vX>s#cpNJ1_y|oh9WRpcTQ*P>x>NNY^c};;hIatK2CGBi)7;&4%5T*B9rWny(|zO&Ld#nJbv?hU`dTBJYk^dz175qc8$<~;K5a7E)>r(Nlk#L1byi492Sw$G;8xDQN@dQJqNE6%m-@^+`7QqCm|MT@6+CqER)<kTbgEx#xasdhwqcGhgU8_oceW9<F0ASsp<?mxJ3om);4V(g~IBtu7Q50*<TrVmcZwI)%=Mz%?4cJnjvj2BP|TRc#E{kf}S#+XG2*wQrH(=BD?txZ;T5?DwDg0xJL`B?g)KsYOuN#H`y%VC?{@)WK-Bi@MctLR@mpvzLIW^!-|RGqXZ@1<uni<O(LlCa5AP?Md{TH%{PD+QT(?%_};U(&vLj)iT8)Lz84Sg(#f|P7rinKii8qd?5s1$NUu$RD)%;c05ys72r_k4Kps~)rfPWR4{!pZxiIVyW<M*9ULG241}5&gYd}J;{F8}$_2*3Lxl=qu@$-8=v)gLq?ybL>Rji1cOoq`kTO)nQ0V^g+_39?Uj(|B#ot~ZSn+#MkANB}MJE|FCsfXFlW2z}M7TxM}DZnn)UP^4WXyVt;{;O67b98vuBd9}yrkDO;WUWGddJYoL4OC-paB(l72-1e84a)X31NJ(zuW4|!Buk=;cVaQdO5aVO%*WL=q!4#np%uo0A`+@3$zlzh-TYh(3yEkFLy9Vdu@T0^4-+$GALqk+;Upy-f;6dXsxCsT!)X~cC_=KBqdXk9-Lk0mRCAcSdo~r2rvmTH*YM^atn_L50fves01}$|0=PLVZRQF$tb;YV=Rl+GW5j)SBK%hAoEAEptupgPDU#=G$<@hXZn~APoRuOKGf>Z7Dn0M8Q9o7;;c}l2cv$a={Zx2=f1EHl^~4k|&eK6M5Cx`@FqXu*X&}m(1yg1!`c1c)T-S4Cm8oU?G?ftVd;~E3Y)*f3S0X<df~>Sk)n*6;S4>8Zfv+>U$c3G_)K=nBpCvp22ULs9@LmP{lB<IV2_(wy@~z@AgGOVLi?Nhmwl59pAZuH`VQfe<+p#$h>Z=Qh4c0M4soLzCAJb^gzY!4x*x-cSihC)Zs}PQc4%68rjv;;Sy*F%dx192>Bxr^0Y$xQdMQLr;M1*S0(P;Qal1_s~W|bzwSuhL4J*sn!g#tkSd6Ou)hu10knpxp`(@<9_r#!eq_8SEf)LZtAY=MbGY9Z3^B%SCK1n^p1!jpt6fN3NY+l71G4<$^m*iPF4&qe7hF@b`GZhB3L=yxE@v5sR5RYnnyy|hsT0QIxKvY)KhB9n=WGC2VB^{=C(l=vg6dluv7$w5OBTKr@qRmO@+o;LFT*|8bFp?PMDF20(sLXjRl1;;vvuVaI8-HykVSYNsMh>Mn(ng)Eei+St6WR2Li(JI!86HnxUB$Ms1?@SF;(+?~|R9bf7u<MbK<lN~<E_<N#$>#B+M~lp$Qx~#CkiJrh(%P3F^!ubXT(H7uf$SA7ZPpVRz%OncpK-m2X9~v1E`mji6HZ~zhxVmlSix|EHEQ!gMSOY*2?=b@L>><QhN=5SN6%CwT<vjvm<nnaBO%9h0esq%fMs+xl&(HPytD@rSU?Jxy58IA`zOe7C`6h%6%ba5Y;-V`+)hwXMiPW|7k5DR__9qJPD;WI{W?B0&p;TxSC?k<gk&a>?oqGk>h|JH^9<N>DbV{hwK31W$3K1wllJsVe+vZ_2>6yrC3k;<Bp-?B!^09~&n7dQi+z|SmgxcUv(95ZRn|_3fwkUF^fbkB@}mLXYB^fQUl6(6cy`}*YkcOfVI&Ur*n_&qWCLIn!|6LaT4ORtCNV;Qr#b;;%>sat0RsPfB!nTw0Qx+j8-chC#EsY-u_53>(tS%v6Yvj{Rx>G<rZeKo7@3?$=F+~6u9Iv(Cybqd94O`pjjGEo<3$u1JOoOk4B9~QT&4IvgCcQagvCeHCMh$FnUy(?&AL!rb{wATL&7}O=bhi<o}8H=puFWsx9<2%WeTZxMQ1;y9y{Q6uVJ#VZ&t<DYlSpkT=f~6%YvC86XXT@pr?o=m1ffT>>T}plHpVm3!_{h$jKaMw-0%2>K5vS#{RzlAlgq5>52)8mDUAO4~##})>M#TD|&9CAs)lo6>Dn~!fC1!BUJK}y8Tjl0=r|tO4T()@?*!hxdRuFoLl6yfHjgxdCnR_O`3h2e0&4q&DWMJDG=9xB3;as>_<)?an`E@yNe1Jhjfp7T^2f0n$TglWhaV~tDl5a!{WV0lRYR8WPnEq9+;hNPnwaJgd}e+JB3YB%{Ib336w^EoqBAs%kXi1_0%$YcF&awOvJr>K=5;i3@he1z-U)Yk3@2f4X~1n&OIgWwBuJzmAX#EfSnN}Vrzo%k~=uo=8`^0w7)GzK<p1o({H?#IT#T~zLAE9@Dg!u-3UO|8(xB*FpX{85I+#M7tX8-O&mu<beh7jOXZ*mSvp<CpBr3{d;P87FU4_=IhB)r!vy=aKJb}MFUb01Oq;~O1a?%}Lk!e;NUzGRH$B*D7_dVI14;&|TPSM{)B<9Lx3r#@mARwsusg)vELCI9t&I3q6g!;HPk13lxur5N+i=#?!P(w@_LktYON$hI3_SHIenKv?MX|}|GuSb*Pz3PK_M6X8eT_5Et3{D=99RZY7^Qe<HQb;PcPImGGbXp|7rZos1o={rt&QgAHct-MsdjxJprY4QInsKhG<v9Eybqjs>2wloLr9-cK7a*a)e)nIbW|KMHHCwAgf1jBwmeah=e9+_(4gh)kYp!S)x?pLr(0nkF$pL1C5k#j>x0slX_7%cJyRp?GNV5tcg2le0+H_JIEah{!L|YY{qZ-|$0qVYUxFh)>@ayPPL`rppCOUVMsr{5bP5OpMX!$1Si0ZQ9>LW=#*Ik3QuiGZ&jT#26TgWN#^WpuADGq?nbM>RB1q|VUq7}3fx(sky+v?rjM&HCq`ALl{F*e)*J|D+B==m!=7x<NAGfq=>(3zZuKE{jAb!X;eL}|WGE-WbiviNAE}cS1N~MP(kyCEDq5z>Z)z7krDK}Z7bB$ZpZ)U?%V$VC^67$ePUL^B&6Lt~JTTO|8&U3VW^kGtbHiC_O6pGfG#E+(qfP7i&7=}3fn>k#+sYPLD{9@m=IIq-;chmHuVsq|fCsu0$#u5IMLoz5++yfDyJW4cmda`Xa*kq+;JAtBJSpnHC&&r2`Q}$JCp4lQ^ZQo3N{2@#RjDsL_&<AX)>D)`A*ko)3gNX0dTnKah8Tr6x2&<tFZ*o$@V*k)|6^#Q6$vOiWABHT#t6%lo@HD7A1jYlvI$tSn(E*H9B=@^Xy1AmI2C_)$Sa_ApU~Qi%K0~yp?#$%L?|P(e_9Z`B&yrd{%;U@#*_{iW^1-n)-bo}+#v##+&1E^iVB*)T4eG>bhmhv$TOTOB>;m2C9x9P$Bcz{5WU4P%j`ItCYVy+p<`nr}IP=?-53cg%CR);XvVVY46s>oo;sRxVa??*e*b<s@txX>j#S|dVTQ*$5M@@k~?luv9DPKh&akRdu_a#CS?L@2OcWyxS3BvUa4uuaU`pF>@^E@`Ax#w#q@`5K@9@irAU)(@3X!puo5H@1oeK(ScIh}}>UYd0tjX`<~f`;)LIdc*xf8<nAT5-U_e3sQM1-&s@M2+s>4oI62dx+a2wvIqd5-04|1BI<q<}aclgERBg7(8yA%UfW~v}!VHfI9y{4-U+pt0OZc1kwbm4P!PrAm(v9aJ+2z`VB~A70smumfyzZRIK|aJgFZe+%v74@le3V!p5Kwn3l~T^1n@PJQ1E8M%<#Rp3k()Qt9hj<BpQ2fBTyB(s1CLk#daGMyWfjaYOZX6cvm)`qKp>|FEi=8h5L5?`~Mzseh|FXu}Q|uCk{*axuJLdAfFb&^fO5z#osb0GSzzk3yZaLZl8m00IS)qN}BjFg;NoUxgt<5ICi2M-|G1o42J)1*@YxgVLxp?60lrZUT}EfxHI*hxuY#tqKk#H_7?R1ob%hoW;yJ#zYReI515^Pz~S*36UEqCw`?Inp8m2R>#40X^@8Tvb^mi@jcop_yFHe^(lVFhYQR44EJG^8dGPwpdq~2Ig^nHU5?&ulemzO0<98Uo+G8C?QMz)#BNAdY&*XN#s&FIaqD8}TiWM`t)Qh}-6SS>7dNNC8py~f$@8$yrkOUgk!u{9NPrhu{@x=gMG!6n>MmGX9I|6?h0``c06zPu!4+fSpWCGtJ1pyL`)^WYCdlhJmMV0!B4C5`50@1IdmJ9^BIV-4mOF09Sz~7q-*EJIUn|V)>;B>P`!spOnH#lLzFIVErVp%Wv+6@sGTDnthnX|F{I{q-Ug!o(p)utssR$BA^=>whX<}|5CP`b7#-nFh!5M<QBBrTob_p=btJ#l>p*?sUPFnK1LgUPP*ru9iQ`bj?3xKd8^9cvqOwOr~5P^?7u49iBdiXRR6a!0}AK>i<w7o(-dy_u<RS5y#U!}P^HfDBt&$gvvYW{7(7qnHb@2D&Dljl13p4LDBB^a(*o@+LZq9jd2kE&M2s%Pzm6VAK73>j;lVdt`1`yUvub9jh;Dj&vX6i%y^#kpLpGSD+gbuA7wJ{k~N=r135N=`WuDUb`s<O<45fxN;r6Pjtacawc~yTxrFi@1|wWd!MM0&ei15H{n``(j#w5%V;t=SmAgd+bXB^GHfk0#T>AGf-jecn6va>Jc&Uy+`IbN=bAM@WC8kTsih>Q<_odir*a-2byqM`>**pgiUWD|8Qd?TV{t=4Mq*0Tf|!UZU*vtOVbN#7sTyMjd7dUc@Z398QJ9=a33e1nsvZ9bY&HuOA_7`P+`+y0$VX7#68I6V+>5a(|!pq6LEkm=vV{Tb%_2)0K*f7FFiHH|GG%81v*SL;#?FFJwA<F$|xeElN#cjaRhu~lpD{vyw;K}60f4w!0tIrZI<G(&7vjgVvuH3WWBOks0@0IO`!X*C=N){h54IEc{8z7@Pg{D$sz?`PTnT17rV5Sy-!B`2Rtiu5a5!Ucj6!eZalrQ;`uHn3;sarau>2NtYhYu7%w&>>O3z`!1r3?N!G!cb45P~1=8s%m@H8pw}-@`0OSf>TZp<50P{&7T&E-m-@SwDUt<nFR;6%*r2@|7g%PB|;+ta>!EMJa7}jw^zSjnW(_L3SJ|G)M>^~F?^A=f)HqUr2@BM&h>P2Q$1*-ig+WI!~3|C++aZ9Hw;y9~BSEjpo!Br0>R7C%hj}0l$mytGZzt-FpH}@fagDVrD4k{adu5o2u7*KzV0mCgm?&}q5qfKvT`@O9$DC-V4OyQ<1-Cm~^HNL!dsbYY1QcoSC3Ni#BDzKKW0Rj@C8Q{{3{(gNl*V|BoYScm;3;D0Oh_H8Ze(vlbCkWv*OeP>Mh=xMAtU^oEFkM@!TA?&J@5y$2-KoPTHtaG$k$wo3!yV65(M!dLP)F+><IZ^NQfED*Wdsd51kZQs^8Ge~M+wL8xn8p8Rir7#DZv9)o+TUoeJk)X_!ML%ASm-30{Q;O_Z)bsV~?TkMmLqR;b3fsFo62Wtp`LR&0oyX)emLJr$9NipE&C@E5DWs={f31mDIRd|8aQtdWca^vYi%I;0W-9Y?@gnylS3~@v$kQs3G`)8{(x1kl9nH#={-(B^nL~1i@4x0#Jo}1iW}p{88<8CmeDI<V&OY$v_R(yu`qW-Wa;s)W6Xi=UV%>+VoW>^{+y)x2Bx{GYIY!X_{P$kK}U45I<xJP6*wbX{80QgDW8VEopn1XpI4sXA&T6O47irrl8-)PajuYY*TM(uRerlLXnG9+(~?*QD&ugvFUc3wH;Zr0sxP_(PN8p4(%o+rV2KPRGir~M&zdlIOAb{p9;)KJtzu1jKp~07oe+C_&iyHR@U@x)aD$n%+|wjvsOAsPkv5Y0)DOYkq5TnVj$27HzW*%Vk?~2$;#bCi^q|iBxZN`NieY0??&h1K@t)13zVO8VwFE+zzr~(W-P*G#4SS*=BFp`jojmgo&FWV!()s*0(E#G3wRr3D-W%JvA}jHm}#_ZKiTwsv9XX+gfmrHHQ*AfAlPlB>CHw;HaDP-+mvv8I{0p49hmN2L_ntl`aWp+@MNJbS_;i&>?*H$?j+yHR6ahby_4~jk8Kiwe`(WQ<pBHVGEUC9CZ6!~upp*=IoHb<SN>n@DO!?qmTz6?Ttm}bBeaR)^mb&2yS4@-&)p6W9=+MT67C7LxPrMTRCbFUtUG(JG%&%_zDS>tM}c5C>G+%?8}kZC*xrYC|9}1^VW%_HP%<%x6glG!iqGgt6%NVFBN}`WVeEoPniJ+kodzm{=rGg}xyN-+6j)!{z;L~>2{R6u_oZ|vP>xsP!_agq8D4n0i4v5@<wrnGd}~Q%&L19tn-1T3b<U}-u&UGLtwllsXW&J7!|T}0UcK1EBdyT7YEYn_((w;u7_+KD7&;4>*h=!}pk1bNBh@bH3p+cb`vx=WC~r$(N&P6YXJ^$ObIQ;LmPH{z&K!BFUZjhIa;E!RMSZJ?LUmUTc#q~8JMS~`31`qmE1W^oyR&47lL-EU?b%E6yCD-{3Z{n?K-SJFoxN6YYkn)+aowO~Coh3Ta)I_mCPUs@y%Ad;WME#KA=#)<#MVpF7DA$ULr%rfW+n*X3T@W7n-)S&%6Fgg+<nflg98>kH<>57sbDfTwL7qYfr?)3<WC>xX7_UyxaLL13uXY8g_N&Gu~D|4BN#(}8)M$-HGnX(J2wt$7AnPpiTP&>kqq_Uuy_K)-42D8bu5O{U<2$NI{uPIv5B}QB^4r(kea!`WSHT-yI5RDDm1l#*Yl$X^fkmOFLGDDV90Ol>+YlyqUKsMGvQ~$P~L~^nJ^Lc%}<Aq0aUR7I<g297=SA&<k%zwF#rY_7IA0qiik+06$3M+0Y3pZ0W|>{Q51B#UHh8I6@T!{haN(&l9hGiF5zmAFqBc864qk+hY)F{=4R$oZUviFw}}U5V?WHZL;{AR3JIgNL4#Id%2)UJZJ~>WTqw!IXo4;Q7oTkF67!5K!tPKp4P+$%3jhHFT%!U)0W^UgKuyA6Swe-^L+67&g*JUXwxbV|0de~$*s*tthBud6yjAkx$;fDrMnmFL=;tCM3Vkas%=nIr9r_s#9Q;8PB!UQGL`%NdV>YhPy{EZ972D0VQ|utVi1g;sFc>AMPzdVbQww%jS3klci$#2&@g^66w2RO-6g<OOVS@i+kl`atF=;Q;2s6Z}b5J_drG(%%kMZnsEXW59!40|NaJ>q2)R_CD$~JJJ5UN}thDDeoSYtyg0}B+LEes#)HKFJ9q|9&$q7^~p%c7yWM*|coTNyeeG@lD5kX*Ef3MPV3$p|BD!n@D3gri3(oksb|4z@ytB6decB!qj7{Efg#Cxk3^IPId(oNwm1gTrhKP7`?ujdvuB4NX1L=KjLO#5bZcXXJV{yy0}S+pHgE+hBE>73$~^BrK~eXRCrVMvsL#Lp`Fbk%)4L#>N*x){M}!QwWN~urN;S`o&-S*l4bigyJM2XbGY85(FiIVwnFyVd2b0Vh2fZ+s7>k<V>AJ4UE#Z$a=ql1w8KvWe&VTWj36H%i7<Th8vWr4<|I25yOIAlns$EeFLFIwqE}<M`baSmlcje7>m2Rc*B7q9184%i?Bnf2y<m$xtO$g=|bn1hmG?LkaK}@v9Hbw+j=OH1~r^P{3b#rjC@qNxgN@bwHQk%)pijQ&TA;)0Wr$@Ob&;QD}@jk5n4Dqvi~8%a0|hq)I-qv(BlLPtcfA)R1R^;cLZg2pDUeFB>n@bnERMWuvE&K5TZgGB;uGLGZK>~m17gd*d8M$L>Mhz^CC?WLM*Ha895=WyqvO7=ja(;hFih+NFNs={t{GM(^&A+&_Ue{EjN@wPT@BpZa&Roj$y)!hw4FuCPUII6v1U3iin1LeK^YM5=v{rl%tR=7L?&boC;Iej=`V?%U{GxSEO;%o=t=DpwZtZ%q-j>H-aKf2xKlC-{mNRGUvs=u`pY?gt_Rrxbh+{648@lhKOjG=20*0P30*l*bZ(nk}pBOxzOO0qJH+nyPHjwV;V8R)-y$Ay0&Ny&vc%V$HL4ZT0>CGD$z<%IMs!M(@!WD(zzwnvtP4@NCd%wtwAxK){V(pt6&V3*&8;|7|0KooFPiuG7&^vObG3o)ez&Ejlwjnd55K7m<TO!bVOJL-ji?_Z|>lNFrnWdl@qb?_=*!qJ{Ov&NWyRVMj$FzD9>}y%f&n(5AP<-&uMgGvrT9wZ4@Kdn|0F@hF#!yk!Z|E3|}G&H9YV^MFYv%hqva+4N);WGSkqI5Dc1pGk1*DM2I%X+2{Muw<D1VVJ7b8VFZQ<YeDw;r~ZVUbSRh-6sL?*Ti$M)?XVD(J>X0Doaqn?QO_KA5l#Kaj|HKvk+9xDD(nP@4<Chiu%Y)&*@V4}=yPT&;fkfXlbHSOBM#1mL6#$z?f+;Vggh4Z_~Ew@j~IsxX>EmwA4K}GEl!*UP7;-&@{gtuJu-~N94f={c;NVz@a)NhP!EYLs5DG&?tUagmI*LOAc(?oB8zHdI&>pVQprn2(~uMnjUt1Pgd_q07y=N0!4QFgfFJ;<sQ`uB5rVYM!$BY0SZ6PQxv@4L@N|~0vya6-UD#(0++(p&CaftCs2aJ^RXdOEkV=i3l$y}`Z=4m#@8+O2wV}6*T?yQo>~mJ*KsY>~PbHf+4RoQm;;r5o>fEr<%@KR@6FqRX&9abZwu1W0eWT<UG<!$I(p;$)JBXt3Ul!mhGjQd%;<%>P;q0|h+^l8qr5{c<V+r?NHt820kO`ftSf1xApRa<Ag2cU(<zo}p&-_${)Oh~R$nDZ0xlkkHM?lVYGU3db%WG<*VX`2&YQnN%fVi8r+M37M1Y$m<IhaIJ>g?!uZq7~=un(~4V1d2rAyYLlA@8E%L^lD0_!&8Lw&uEjsV1z{qy`=3yg(o%q>>A)nN(Re9nqcCw&$LOx=vuu&#fe2N59~-s8tTm<msJ#Cr(}G3jPt)E7$M6tFX-5Cddw6P91~^h0<9sDj1P|**q?KdVw&8d9_zAw?-c1Bby~f-hLB;Df6h})#79FdY~BP%io%JaVtBKrmIf{BrBOA>Al90GiJgS!?^jhTyfgaO;hL6H$wj(3CeWqfzP~7G@$B|Z||m=f|@l&m2m`4y@fBR9hGvg+x9gy3oH|ZkLxabGUt4rZi+>DuSq-v0&s1(S@uD+?3tPsB&mY0K7nnnB_q71+L(*e&L}Cr<#xO{GIHcjsy4pSO6E9$G<I0KkJOfnP75-Bb+S2`jHJR_hQ;OeNGB@&2@On2#$p5&&fIr*j^VcS9N}#OXuBDOx~GMjbm*5A7r$&x78;e{mK1cb(*)Aaj<AGN-mw8F|FW786M#wo-NDV>lXK3oG?lY32!bYvguPok56o>hG-P=+5s|Q#Lf<Kz00<~Mx6CZ04*Y;``Zx$Zes<8Bn%G&cW73+BdpeWWkzbYx#L8<%7T;<#n+;tGYo4bL-!}Q>T7dpb2}eR~NJYDzIu`A_SnrLAXT=F##u}5fSrU4W%wVQ5QyW%gH=!>Jv&gKUGu)O;2dVICxk|D=^RgmZD}4i(b&AuZb=;9YsG9Hsm+dUA;oX>T?c(2ce&f#d(@Rz>kN|iK*ihFxwtoYV>QN|H6Uz?)aLzIL`rWWfvPEJ#GX<c%&BZuF)-~0P*3f>t(A3u!e3BP1A|zdbxq`(lll#hi!@O7b{WKp@SAxgY<kWEua#EmN;sZgTu|DOY8d#iV-8)wT9ssEa;UiQ)qfWvKdl#X)=AfDz@*YB|W~v;kc$*?Xms$L2fMk#>I7ply*t5es@BYZ2wLQH-$muV@D`0S~t!mv=AeoknME3`u$#pEQT%ZMD26o49@E}%>?-2LH%X+|jNm4hAUWmu>BX1n@jzDHndN5|*p8luT1M?FHt#T<;!LK=SU2(*i>D(??QQLTaq-|#VP-;R#+05}i73EN&e1z|Gxvla@>h1atvmky1+3X+AtPPvoPtog`uwcJ*J+CSi7C_tdrXKLRB!-~ca{Xcv3SFqF|Hox(<QW-Hp~mau%fS18-kag|om0s!?w+;>bJF>1O1=1B8&Cq^x`$-)ZAM|qjwx}Eg(R?>%CdH4U`fs@DIPWWb;g#7c*h2TcnyVi=kJwz)@7KLkB?#kY`e=GG|N=Lff;}(9tqx%mi7GxW$3n4>CW7ctp*MQ80(HvJ~;T91_9zd=UO`-@32~Dq*j8UeSvY)a}F_qZ0e(y-fd%$)_>p_7qyMb)DtgKbC{o5>_ve;WlGP#1lEPDCzk#CX3H(X53O*=m4*Hr{`O7@O10?Epq&8i`u+bR%{uYjskES8hYIyG@!!XnE!akRgSETe`*Aw3p((E~W_q$FQ5l~iVFbMNbABxFS854X(=9@bP1)DIelT#qj^>J|=D@`-UUkJpq1qq2I0|>;W9&ztQ6Pa`RI~CBNYTDavoI1N|E@;8wV1yk6`Ik?TB{SU#tXj#Kt}c$SX5Mfs@>|Rt0D;$MeC0e`Bx$Xx^s^416$KuRerMrEc<G8>?3mL_Wyxk1!Y>t@R_?~HWZ;B@`@|2u<<3!fRHJljx~jt?D-$Q`=swVK3}0_<?LU7i@)PW#`YVlW>?O)pFTy_dXu1uK1erQY}$RVMFV`qHdC{R{=I6h&U0*KQQB&@->fF^!y=|8ZBBnlgbHjt{Q)o&Q=2E#Y=Gzc!53gl2|U}N1A>1yYmCZZ2WgU07IcP^c}J}9)+7A?K?qmqSf{|se=CTb83c?4J=wTHST6^hPw%bH?Q2$DS5Yj}!B{s@B^@5DOHdTZjf~+j2Om50(g&})7aYKD!5fl)M})5|)GzFfU*-HUti|38T>i2Z*2Mr)s6xol`s$~Ur~yG4%-Jgg1lP5~&FXLP>w;w=aF19tRpoOoSfWz`x~|b9u@+z$n9Kh-I7AheG-u0yrt8>H^O0H;fQwcWEA2hZ(3(q(8*(k=1^`%%#x_u1sR3R?SmF$jr8a<>rR-Js2l&Rf^kxXs7-|-muC+qy#}}$@{e{2oiA!=fu0EOyQLd`}a&<<D-1=xlO;554g9f#q{u`EN=np%7BY)UHK!|fPOJJTN_cha3k?(CbVIvS=buPpNHzaM?*@&?3R2wkI+Qq2^P9<@k>jJ`ZIParGyJbT_SFA7yju}WcD&udwNNxAvdR1*tauQpU*)^nKqfQO->B4Dw3Q}}}dkEjp=-PxG8xo&LXju|yjqcQ>p??jU!{F6Zxm|K9T1JOaz~G_u)d7AQumIzhQX8{Cf&I9|4g50yTg4%iA@FI#jMCY%cAWrgadM{XNXRgjFVx9EwWTF?<W2>gT8E;oH7U0V>QP}34mkgH=jIjAP2Xao?yVJZbC)4ZfFf2XqVxjz-u$sh9w?=MFb3K}?>xmz2tI&e4><SJh==sA>4)M7t|63Kx*LTyGcC|9!rrcF^xE@wY=OT>mQ<*%WMccaP;Cal(^7zzrT1qidSdqVj8Uv1wo3QEbt{kia_ZuqdL?hK_ZLu=!2u~}Zkf1ewaF>}yTvk0BPBc6A^^1#i8dw8{nI-A!=ctzK&@rmn{vr>uPlpyviYin4$!dkQ<i%b-@!j-Y30R=pCUZH-p@wjVL}%vc}VXtf;)o3jYnYh&Y*BaG@igZ9T`e*v3TVAin0DISz&lblz`qD88xQ|QsB;vm6e&%pLh54_1ZmCRg4PE?jBBr2v60y!f!q>DaMTQZOtDAH{YOh4Ona=fy+m7Z)D~PwC2ko3@imTH;$QxGonHh0x5PU5Y|FI6zQ)4i(BGf8W{c4zN1f{Pm{fkerS0V4@DUd>=<-QH``SSdx%`xn)g#eV?GtdEGnPmWPb2;x%G?`io;v>OEnY5@g5zRPg;avkCW742A0`#wOh{v;TFJ>`2YOGX)ghCkqHFzvdaN6qkm(rkxg>OOjZg@6%Jx`__k+5ZNwFv8&{q`8{jgZ&<bmQH#R8N0n`z$@wq2#hFj*~em(HW0}HFbY(?0^E+A7PZzAaMl+2BS%uK&SG=--epL?G$lA4K&do&)zZr72Zy4G3zbGkbl%o6b2?H<`+x&3bU@B^<c=4g3SlcL{fmmOph&3e;Z7;GDW52E9DXC_{&J3KRle0K+;kdM=cq2{P($*?{igdx`2Ykoh1l+IjF-sQbf>9dgmMa1ru)UT~<ww~NP>|!E`&eaJX%ChwhR|G8`;|22m_(?QEb2Q?WW5c^r2pTS}X6xtQ2Xi)_Y|!jrSw`^%c{-?|+dSoC_njK^`wH4Jpc3|wcVw~YvdnvPvX!m!<yOf^xdtWlpDyj8%xY<(!E(96xZO(D=G=*EtMrodd!k5MwOmEGb6h!bGgU9%%EyzfJFF(@54O{ED*8TO1KCU_zY(e!=Dg+U{F+iE*o#D-MtW?L)8gDrY7j2S*}u510O6~$5WlRC!9$=9Rz|o87ppoY=o_@n`;R4<81#MA$x{<L%g2F(n$z}FTypLfC-r{VH?-L6W2Cj`9Z^;r+pakZJvR3(V#Wlmg4Hl^y<`k@^V`NR^6x3(n<W6nKsgT^>=pTqe~@dQ#UMVgmoZz>2RO_jj9GcsF!I$WmD~iDVMucLk?T(7xg=38Drs48bf&Xt^@O;>3>*!b)2FjfR@<Dj`@VCpbaKiJYZ5-m<{2VuAtpR?Foj~#67k3bwB-v}Ig)^c7I>GVv$w=*l1@SvrV`-LE2^~SEIL)O>p+tYn~^?ux+oFdP$cH5i#B=^J-a!R@UCHl`ZbxmnkuI77dHN?iSBYa`JC+>wom(td@tCmCSbb|m9y-y(%@JV^DA;W4GpQ=aEdFna8dp1;i;D4Rr6qJWu7t1H`Jyuo<I01&F@I1{->yYm!RYVgdEp8?(}ylSF{&NBBTwZLCnyF1fu!RTgHsWwJkQZlbt@fJC*fO&JwTileqGtpirbYi#mAV)!&)vm{NjNimR7;VH6u$v_r#}!SHOFA_>nDr<R<@s1c<iCS``DDNT^5bVGJT9%!OQq`>n~(sb?Q{eLfF32j0;2I{@}%WuSqinUFM5~Ni5l<=eSsOY&P%G#*JhQ6!KZhxm@opx;6-Pze+enb~;<wjacpsvB?56(Q86Ip?<o9>DcV8IN5W}-4@<H@%c(`WL9<~lGa*Pww96-0frTSw&IoA>)7@zSJnz*J@z=%R|f>f)2CE?&z99w+51t5S2nx7v)!*gC$Y1(4AQIaXKbnfB@*-q%_T^@Lr3AXX3{{u4lu{TU!zs-3$5g+6!<Fd>C)6?Nx-CSfgsR)k>Sk;>ocvfS?U=;gX!kY-K;WG*cZz~<#^p)kOg-e(D4VK}0Mnwfe<R6&@6U=2_rh0E`D$RGx1wq$|XY~o%QpWMbd%u#i9+P1PFgfF+(8|rg)?*gFU;Y#f*gDi$Lwvv%^9Wb_!+*UTQn;uo#^a!9jiil&K3IeKo>8mpe^n9=ILV3X_M0G-3v)WgU#<@;_TAjWI;QyZPmH8`%(@Hwe_9WXDpJz?)1$d@J5p9e0%)f#&Ays6!N&}Kate{@AuzVvbm%H#|NPn0g5nyT9@$Sm?aQ{b{(|SGuk*yP($-ycc!~qK1wRJ87cynaiU!lz|94mmL&r5F*8}eB9|9uB^WgRc$zx~K~cS(r=idpwaLb=j*lk=G6zVSuH1|A^rS9OV^+OKW#jtd<5x37)E*D(bOT|;7^P3+@Jhx)p>xHx}6#Se61^I!jkfK@^bm_cj$lB2{E_h;zAk5b+A>Z7yqn{|!duquT3jqp?@3g5VRO{>AuTy~h#;pY?-J$3z<O4pXVNUp5J62q_ao)&22A^z4CDM_l2`YPDMy;Y?<_XGCI4hhO?3e;!I#rnmdq4t+dI?joI{%8zYSN^D1HS<z5{6zhQ1(84;z?BtVIJg|Z!F3X8$OMB@X-xg_n5qR|+Y;{CiW{2$XEv5oLubnxX)%8_Xcv$|behv$g;|Q_tmTFl^H#J3-;H^!KOzS(=^FqBuEa5Qmm<z_UKE=h@L?5jIX@=^46BTOA6_7Zmn>k+lb-?xJdOdEK&3(b7V?hGCpaC8er*4%P44_k0)dxRLo|C1v(T0(xq(CwcHc0KI__KJ20{mf9GC7r4z<jl`sBf(zC;b`4-HguS{IZ+#{7gd)yWUDgCeSM7%m&%PBsWschLeaq8a3P1L{4YH#XpijN9-u!wfTGe7Atx>cI2KAwN+9f@h>YjPqPNC8kce&Pdstc1jtUO-V%i2@#lKMxGdOm;*}#Is@u}GNCG&NP&a9?pcXE^y3^vp`Z^;A}X}vViOMvsBlcJ2!W4?T7nkzH%3w1F^ta6P(KaXrE+9sUb6vX6uhCBXh1Qc87(&EM)3!0uN9@aO-vHhf+QQA<mQ#Jn|Gt=YG98b$pmI1K{sU-Q(kPWo$PfQ_ZKc`^SVsAO;tOt35^5tz3_-2y#l{b!zOS@b=ecOt3Oo}7mqd%=)feJQnt&a?4w#hZ&Z7Gk+}ySli=?pgT!!6%41%X+sNmH=Z}w%=hnUUx~|AEkIH>P*Tt2j0rVRD_{htSOsoB5h;LznhIBLgUKl`2JtNS~lpx`{8iprI<VDvFVdFS-&63}x!`_wb{_B?!?ptYqf(E6SV9vMUF>_q^)&bKOSCT0FJ9cA_9J$Hr4p(0vN0B$^{ObmYybZ#09m~asvDG_b%&aRx4ha}2+D8E&QzB8-TxbxmQ1)?QQArn#sTRsEETCxFn*jr9UR+euVqUc7HS10es17(lqBI9EIAE1|G#FG8<vbl;IM7+oL<1u+IhK%+3J8cLNz>IR7K&p+sZbjeiX}0r3$j!!4@WsHIw86-K`PxUvw+zUjY{Zj2{g)pummQ~m4K80hr{8_1g0u*Cg#;;B~IgbI;}F1kZ8apM&QA8Fd~==V-yc&;_2wb<LPunFwxvxTzD)jIyyHV-E?##f;li@A(l!KaTpQn<MC7|W?}TYE@^;^3k!?6V5vNqK5C*Y*99@<Q0=H?9bkGPP`D6WC?vhrWkCxR6Vj}J06{Y{WQ0E}mpOT;kRCAZIR$3HQdC5VC=V8xEHG!pnJ5Qh3}Vs;$b<l(m|zkI14xldQ!OSKj5aT)8|{$R4%)qy61HQwlxN?UFT$7Xl!<h1pIrAZ#&_@koqIC&dpM!Q=%8~hvg>BI6Uys#-na}QJMW}{fdSe9eKbP>>4AxC%|Jy92I|``Tu_?GVnQGhA_Xq019QSoYC*enNH*lb%SaJg@xfq3_|L<8!<CJwSP;F8@Ij6%or4epJV>x0;=x2ke2y<SG9N@tRD3Maim)r&>=ms<Ud#jq1&poR>;!n;m%Sc5XfO>LCL|t2Jg9~O4RvkFfL1<$RYGMlQeQR}pC{epzTEBK{rEEa$9Dbyysu;Y#~fqS2zlj$&d=+R*}Xx@(sv*JJ1JxA$jq>R9m0j~9lwj*56ajqHFAuRy#vh6w{bTLN;C}~+!!vTV9Wau%5HzY@h^S5cUiji_xgMp1J%KQR({;lo8LOe?a%tzN(rCbf3czOgWUYCpZjk3s+Av|rO0~`{tn|t31##4!u?-mT?m)XaocU$s*Q>INHu-g)}6tw*4sttAcjnu7tmCx0@C2Z?f<sfr_zyz3UkUJw$z5CasFhIiU{{T|8_rn*$xm5tx1~M_dBxt=hskr^J8zj$@sj#-O=NAl<w}|EsL<_^PUPY`D90r|ApQ3<3@fR6~fMou95}LNz{4!>zxnVMrIvfj8UI-PMykz4Z4_}=bu<|WBeS)|L2^Y;d>4&PXW{M>i2qKY&w-gB~3F+4&PbP2OCq2-zXV9F3cUG;YnV1>H3{*e7!CwSJvUtjsh4+Xzz&Jv*V-eW!&!cwS|=vVSgGPUFSSqN5kVi*ID%*DT(!aRTn*9k4pCxFcXun>FzT7*lc2LX7RO3f<6+aev~6*BEc<qRD#aQB<y1&wIoUHz+`^tW*%S~=`L*(`pn5b8vFEwIxL+cnGOW4Tw3w#_Q83CZll{x8>}7YF=M2L$eG1|k)ed#*5xnnLxTfbX6ezv_TG+?F_cLN<7*NojHm&kAsQaq!8tlKNIVx`zI_ky!985qQ`nezd$vtniB;yz&ET`UT<9`3g!uR#UnPfhU)ZpJoBM%fjF3a0A3sPn@H4YWFGl6T=eFZ6GwHZh>e$38Vwo6`-M7v3hAR;P0kOZm63XZg-TfS~(ig(XibCjEIvO!1@vst1ca8nFrMN8z=l|Cp9@9fZLm_AaNg?J`nvlhyZu>VCxiIt&Z0o9(D32$u$OTcNj*icPsT=ibw)T|t!Q<p@KSq>YRzw7hi~uTCG?*Wp1{Dn=hRiif8X!w`!I{dUP==+aO*Ba#OFVS*Uzkj6a!WOInXo~`w#>>9v>Lf}^ak1cRrz2`xl2{uCWC|mn$kr?qT7PLf)I&0x03+`WP*T9AoD|kMabZ6rn{<Pq>WW6#APGRS>e!pT-3B20S#J)<SGe@{F}mN%na2~7Zw&D)u1dIm1U}iGH@dkszeu!D+*RkG>ryD5+o81OjKuOfdDPR3_8LfrjkPf0kF0|=8Wr7%u>wcDn$?uB+?!h>lHAV+0iGRR2h*r)<&h3sK~3;+X{a0+lC*bML@ap@<csP6x?k&bztv8N8kuV7y;{0%sCs>XGgSUIL|3PTo(#SLLtqKR-h)2mzuPU0~r(gY$inl3Wo$3bS#LEisrSnHfc?zjU_&9S54Q%trt{PjM^}R=ejo9ndJI)J#K7Q|3_x*Nqx6TaU$hF4u`S-3w6qYD%Ln0Xekz-K{f`4jnaqZQutE5<2j*@d8#)n_%|z5>%(OeA;LK`b7r=ksnj@lxxLA^LGa0fJ&dnS6q}+XO_z#^=|p*B3|4tA7ngxq5>;8u8VqSNO^9kVp=feIjEc%UDh&vG+m!;;#N2hv%ORAg$meCMT&zH`45(#D85jo|45kbN#(JuzNF@tHx;JlRw-i%$lvdubi7RP(uO)A$ETsWxm}Y0jfSn7O2ohFD?Lw$LsOpHeW?e~_3j_y-{LIeZstk3ZD2s$?X=o;+0qKBX!BqN<TCj*F(<qCWc3W&tXc~5Q>HVtZedcwnS3bw*D0i~qzsA@do4dDzu9>56gfL2v3L|Xo%di<Tets%t%hmX|9~#Q!w~KvgXi7Wo2iakHH{xH)7x%kc{8s69zuXw#d+5ya_q}7;AGx2ykNo`pUcx8aF2|!DQQ7-`fKJ`n<Lh^iFh<DVD<5pfkvsOrf9yGqY@?4KL;nau=?*GuxNWPAYQ?uyp1-&cT|)kj`i#)Gv#~PD?<n6x2X|1q<MsEB*}M4GT|zO+7QHQd_R+lzWy__u+f<?Cw`t+>V-<;d)Pp_IXedjmD=R~W5)u&qpu3mczx}*j|8vl52DvFBVRTNyb&a|#6^n6v{IVnb|CYT`I!pI{h7iK--<K?V`+aQL5=w4nxiR(Ijr$z)mkxcU$H&ag&#X>iNM}5Gc=Y>6_zxXBuRngSfRU(nH+?(a^;LL%b!E6O@;09dyll4E*H*y=Le)%6MZSCMxV>fAuT}lrBwqkz;&mVsRKP%maRc&k{oCfQ9eZzVN9NrauSzZk`gJ$2USHo{We*X}S|J9PF7pKAL{)B8Daz?oO%MxaqIjw(-AXHNAWfdjq)DPEMbg@2V{)`@L~N3n+vpgq8KGiL#ZcVjpvhqrr)e8=gTj{WZkwA~Z7!cx2^2ve)j-ZgoEcG88HckBAJ&G0Lu2W1ZWk&RwWhOlD;21NfQ<l^tvG9LMV-#I)LGGI*J9CKjZQallev*w@QK`<&@`lt$ywS4v>|;UiGEb_dAL*(NY(`TsPvf{lQK6LQwqR>CQSDDy_Fl^GIptf($iV9Ngx|nLjaE}HYYS|PRgW3&}be%hplq#t7+#L;%DE-%ouFj2wUs+QC|o%ARgKdZsd25=W~RRqu(vWiUMGi2BV;9U?9!>h|qu_7deQ@fAAAuKXmS^ys`VEjQu$FY!_pnb-&L1syfnQWY0<863pGN-Sq(k5R*tYktWh;G%q2dw7PRne!oN|I=+U8?gn;XmQCW49eQ+$GW>|whv=Y$gp7o}rI5rJza<H@Ys|fde&CGDM2CmRZ;%hx#wAh<vnCjqYqG|GX*@z8SQR2o!%{ITI9G)rBV{(2kc~#CLF0m{TnaXuPkaaY5k9<q4-W64eci#m_+UH4gZuc?{rtu6hK7a*jc9)|#)pUyQ95Kmn+t<p3SyTHq#1f(Dae`@vs4@)5V22XM5T?Tq7(~*!8kx51SCYNG#AR$F-as*%}|U7tg_Hqs6hLm!y^KQNf?OOQmRnHIKUvy4A&F{MeG1SsE>)F7-FWS*--W|Fn4|r<#soU$#;y%ZGkmIaC<|HGD2o_L%Nuuo{L!1DtNqlC#A~FQj@X7KxrU?Fr<;W*9en%Daw>4M&)T3mReX7QIl1YB&StTDxT+wxbjTO+%-_u3l<h*6Rd{59I4t03`~XqCb>}}kD;*f<o>+kT-=j~0#h6YB?ugfGbJ*?R*QmRs#9t2W9;f-4coWKR=pxqdruvA*{sQbvLH+@pI|qNL@|kN#UclDCeF8&q<@jh1A=s!T#s|{;^b&D6oV;Kr$D6uh=zcK%*rLrkgKv#nyNx+e!nQ^nq6*elUr=Ho(FXhhT^H3mWQG!C$gRk540VN4rEc=QAcSX6ATOti5<rFwsE)r$oigq4q<c&7$6%48EntBepheYjhQ#z?tqj@IwaLJbP$P<5#S|cCPL<-fPMr9LL1igSGsR)j=L-3D3=6spQov)w00`SngIX+0OLRa93B%1L;`t09*1!}`DDThl1WZP)HpR7Qz0e9j5Wv@Fft$m1c4wy0HEP|mq(G2gD8sxpzCw7h(>d~;A3*(9Hi2m`kdrN`jOL>*m~ou*hs8+3gtw`F1W|sMm(7gSd0R<!fyt<vp4|8OS^P^f>$YtNl<HOcN`Q*z@gK~k;+9*&%+uc9CG4_mgA-aJVo7E0p`gOAYVE<<49uH0~$YLU6M4a;Ikoz3YLD8%;pR(=A6Bbz_HwQUFgHA9DmpinMs73AxXfpc&;37F$RKhPt*h6C5Z$SW8q=Zue^I3^JGS0%1Rdi8)9xh5oI+h+-tp-O;blkU9!#Z*-=xkgk<n~0lA9QLEIm;{2#J3b;)7fljH!3Nnfeq%zD66Xm$|W5QJQxL)j)=o{J&si7Tp<$<XoG3acO!Wtg-lcT>GO^^>c)4DIMM{I4H%j%w8E{BuNKCxZ$8@r`3bQ;pfdW(cSLu31w8=nfawS1C+rjp4Gs<d`XB=IHD41_Hhu@1@?HM-aWVU!GLJV7n{^00>n)ZZ@GkmjLG_ud4`#(PTy`AsM+vGO`EmQsU}C%^;-cSt~RMt%kvAE*AJS@T}-7k2UDJqX{Q#wYE@>$UXePfH#LfU`qi`cx@|15~jR!+9GKqZr=ee()MQkqm&$Ixert&{~N!4qKo^T9W6&F^P$x}o#lfw-eJ7-b2&|XSdbNiowVeu0e%YuA3YrBoj*PkEdYxlt+GDZ;z>qMK%^cA7T4*}GxnJBJoA*jjfcqw{}|0e+^0`NsdK9rcMlKuq6BGquRat-4wyijLzp4EBh1b=6fntVI2RC3GF(6a&mI6ImdEEVx+<m;jg(2X9kj8IQ<=^-SCmLoDy7$T0FXMb+*ysf<z)v?7GfOSZ<1Nco8)c5QuuPcC+(S<gC|;4?w!FfNE#BA@#Lcod_zNyY^}apQZa;|dr=k(Ty*`J2yWgva|}{}DJc6+vJodJ4W?!YcBG)R93Uzx=nQQ|2amXBEo4+njtCY-yTiN1deu+|_$FhnZa5c^+B7vK6|1m)F|dVcem!zKDU00jXJdu-oS)L+9p{yrUHST$H!P06t3aWaN2}lB1q6e#h+utaC8r$CEc)YV)_<wa-=`Z!-64KkU#Tn1#O9yh+iVpGouvwG*rDN<wWlI(#QfHZiR>|n^|i#dY^PUyM-$y16kFO7Z!fhUMcNLrO1#TBX-Z3KS=~mgrc((t@tQ7$W-s}{P`<-@Z|B-WK}P|bKj&Y<-xz*FaKq++TLpO!iG1&E5SrtDH0(VEa^4fjGA`16lH^;u0OJD?VzR4LbK=WmF-SbhTeQ4K=D*A4(No;X=Z;&}VzN4H-bN9F+Fsz9eWvUviX!nefrl&ZX&thmK~2u%FO=8B^`q-%i8TRp3YT!lULB4yTDOeI%p}j#{Wf6C#O{r(78AMmJbG71SAYlYeBuz-NPp(ynlgo*dXGrbKcwK~1s4HUKvtXEAgp#IjgUAso2zB6Wq@)lG#we}knx?~QXK<lEkJ(K{%&!177m06w4oel?t<VZJ8`7a5ekzX2C2umTtezK2%8Tz9_uACO@vv`hHQ~hH^1w6Dz(y1T69;-^2VkH%w&gTLjvzO`K-x^aG^XP57glDVy1jZYj#RQS~-jkHSr>71nip?rX;!{Hqg~;#Ymbg9UxDZvy>b&9O8MDv{AyKqn<NL0t1_fmw+?7a#5X;>*>NtH^~S^<kK-1`sBKt58|=HE6qQpi-!xuxQ(mDRdZgR@4M;iQj2pPg?t^t1{)jG3tms+Hqr1AHRuehRYo$c(%Be;Ux;qx_pRK|0fF~3?0&Fku23p0?FCOa`X%HoK$;wp$)omM8AyKp38Tm>k5te%TiVSWGZo6%(>eJ`203`1^VQvK=eAhHbAM4+%pxL~192-tx>t9s#xUo(ZfX)MUKpPgm_ah+97DaMSka=CTkZ)0mP#;JQKCi5uty?RDnbZsK*=XS+$MKnv*v*J>yw>ot5}zU386R}?~IjTxX*YqZ}m<W&}`%vervQzU>|}q<CTHvJ&%6AVu=nYceYvW$FpskX^n36`LLEJ?G61UF0<z@pMwQ`tD<?kO%$!EmnXSHRIc-s(nMcR^uJZ=S4xVRxwP6uxW3Jr+<CH69)xAysK6Zzl^QRW><WADCFxbfPx@?@cBtBU@3DFi032n35#H3Tjn*4=D<lmKi8)$ohbIH!@(6DW28$hcJAd-)(bJGi_gQv5i5~3Tx2>ivoiDOMu|)B#o!vG}avA}c!Dc8s0Ie!?DE?M4-mj_^MzyV`&8lpynBzFFit^sr`m0f`v}dCaTF~iG?>ef{Pjrw-6=22$62s@~+()V<gk1X0S*7J#KYMB_aqtf&&v`dVZe@41bi)%)=ZZ-T;R^KZX+W#iYG0u%>6PLfwaMWDQ29{I$WA}Hba7bOS3yi4D>ur1qx*~jawI5{-B<}r>*+P2a=l&r)g<T0FW6O*Y_FMvpiR(F`l)BkRCg41x>XHbtPp*A;4B$1r^n5)vE_?R23lz@vKl}ql=cmF@eZlu6k3qx{7$;SpIoVYO8e!5OZ0?A-6^z$S<ZxBDc+U^?uO&!pT#e<Q#al&z+C&G>|B;Gz&0v)?|O~xpq1e(zHd<Ylz(DQ^>tVI-&$z*awu9w>y=4|JX*P+?SLgTd=_5rN-esXWt@es02*tSsF>U)EO589U6;<CCX@B&ujN{!s~~edXnULm*=^Tbm$K($&Aqj<H6ASG6SZ+y%0W%rHAaaFMrAOx7J@FqA=n~ZGFoB785UTK-Rk)pq;pz@(kgXF)=h=tMV&5329kZGK=dOHIvapE&oLHLackjnlo@f4R{UbJyP6w)J>mRB^PWsIOxlsTHqiV%M1rFcn*|sLC%Ck#JM9Vy{?<-AzDU~fPz${5I{Qjlgt~_4o-T_Wtvq?Wik9lFv@{Hh9tZiIZ5|o~mVWv)VPlcy2-;)Le&DLO1l@L0Vi}5bggPLki?@OrlkyI8noWmh(omctmtc&!7gUCT9YMGXtZ0iCibqgAZk6!)+G#=rQbv=*E{P32XSv&LB1vL~kTF;uC3i6G7Zf8^dFuEeW_#xlo5rT2Q0@$o^O=jg^xOmtRC}-4dg1s|pZ(e*cO*Hr!$KvQJ-7x01(U@4Y|{kJi8>IkTP*d4PF7_%@+qswXwvj9=*xhGueG`0!^Be<&GxMh*7M3j;lK&&fC3zRBaplWSLTq_ToNI%)_c5osV1=&7bdqn;7e5(fsHK6T3O%;D$3wFxpt1xRrgX)f>HK^6UfqEJjaFm-E3N3p8K2mY38+AFI^sN=TOm*f*_mfzHzQAWGhLxJ#ampMl9Wn)Y43>xYUvRc9wQAQpC<>m#Hh8;xj?Dd@d+OejM^*9Us#@7leF#oCqz=9aH7t7P{Q_!UJRhkMpTV8X;Bp0C5eEq;6(ywO$7OXns$e-!RS<19%dj2x!%ZR6TD(G^xDWNaZUp=LoB%scP#al>37DGa4Bv@fDP6t*COnW;MGEA|nnY^8bREHz7{P+mfbPsz+Cs0-bwbwsEAT>@t~?4X_FWp4~}t{wb)XI!kW=?pU#Yz`P|o8wO^XX^mJ1qoaE0N*!<8R;Os@JO>fAk&cGc4MJDP9Qhs>cIFqcF*rsossJerwJOodXzEvkPxVD=OwnbxXdz+dkyDT-P6HG^BJM}6+F`Yuf~+smE->W35DZ0EMM#}PDEwgeNyd;JG-aD^D53Jw&F;!GCQ>wGgM#yQ4}c9JG`#TGM6113M%xow=7u9^MgC&(Fq;_(mkdKMT~rN`Hi6US^XoSt)*M^k+XOmgdrpYf=qVkmNLZfabaBWXqckD-2(*)-o}%|lqN87>EzD6L1*JhA(EG#k^8oWlmfgCz=eAwX-yDR*|G~>GTYfyE!$Fl4P;r*#ZnbGpRl&LRhe}_1xQQLo-eRCG<Sg%Cu$If=!$tZm`#AD_Jv@JIRAx9}b3YXRd5<4L6FU`1Vq{iD{pN+-?sD8aqI!emql}FuXyZVjpUU_0<$Jn&qdG{47T=luCzcUx^vbZFuyqOW$C4925<Lo6wqFu|zD$et&uDfeE(qlgxHK(jRU1sBFZ+>{?X#>~j(GfHb_qcKM|;(0#_Xxri^w!%>TH${XV{F&G@ouknk}dhXx-jA?09wzt*6Tuw=@kfBkTD5q*n4l<X1C_MNIPZXM<HNq&C}DHiXwrg}7>=^l2$$%!unVTM8#9BVEs{kGOf@nNAh2?MJr&P)$fBH}Fj1A&=pgai+LI5cd$EFU9>rs**iP-=s9N6Pu*hPyK?Z=2v}7sIA5!rb*GYf<4}PJmD=QpGer^m}?fBm8&7>4XLV3+>*Agff*<2sk5BozDy#%fuppj`!3Ae?v|2O@`;&Q(gxv0=f=Kj(rlm<_5xTGmk9cd)Se)fv?H1vI0cbsDV5R0B+5=?=15U8UrUx!)6+wcxDQGmyD|$Zc<NV=Ez><6_C8oDG9Jjl(hMzxTkM`tYO|g|WJvOPdf6R3gyJp(Be`=%Pcs<w4FbgF>jYkl_7gC7NuaClpHF6chTt(mzfwt5^%p0~xLH)8Ao}EW)>5;EaJG%$6XU314k{+M>FcyiJ^h{t(!+hGeQ@1~H3GeF26|e<ND+epIB#a3?zr9YU963eC8kEeox~ZK%p8E!U7D!q(+ST9QDi)+2xl3SOs(be1;*T_?fow*Frn1~pn}9gc1^-oQVky)P-Hg}9=!{-pj0OPyF*z)N_anDN8q8LwOZ0Ewxt_m@BlH9sFViKI0Z#JrY>?L);<%qb1n}H77!7LGBj)Vn3cfR;Po^S3fod`SNE{GRHiV**vRe2Y58BA`n_RN@R~i>6DSyq&e+q8OxtRd-8<_NDh0gL$l`1-YuoHlhKL9;7WgAv`AmwWz=-ymBu|2`7j*#5DO6xL2~cTeq63wR3s^o1_YpleN=gR6?(~Ro5dxlzM*tNm2+{+XT4pAecx2I0oW#rtiN48or(}8&>zN5;+JdVW01+(R8|Jm~Yn&?Qkx+2k7~c4fLdY(~a4Gx&I)!P<X{Odx#Y$6Rp$;BNV^asPf|jOV;rGw8I4bg5HR6=X@ZeiIio7T+HIJ#r=2a(ZUwG8kSvPdt-r87CXN9b62tDjY&P6;&%)+9YRvCDr-1^~GMXYdU&;0YzMax9w9C;aeEXC-Cjv4CI=Z)yZDt~$1VG_zs;R;Ko^DW%v9>0C-z^MZ(Tv$UX12-#(6REy%{1sr=B&~o6$6fwF?ZpSI=f_7q-`9w{mKh>J$mkgB{~A{d(wA==1MfmP_Gp{FA_656#{%k9U%{m#Z8@Dg_Eqax!pmal?SU9y^$>`FtYa#a8AXfHWpLDd>FPVNx78@N3}V^T1vF#c*e8W)keW$n#hezC{X9K~Wh;zXg0Z*42lFUpjTop)q+e;`rT+P}&r2AR9y!x{T`VIA3#O=Uh|)o#ISU|V3hCXi4jbAMbo#iThx5?@$o7*h9Vrg&z5k~4<@Sk03L20MTGefZ1egzd9$viPIw+k&2wz$}q0m|QhBWTuaX9#HPL*Z1P|maVoLf;Z`6``;n-B#Cg44H#bahxm&g7(~J%4L|g=%)wMsMU>i&myQ%f+xvssU9gJTn#bF{6k~>y*KceE9HE&|T@oRanBfv7HCQdah_wBsNG=QI0Z^SoyveK7T0CRcO|br5OmKH3(gkmuO&yBlaipjybulke$qcjHJ^g;jt6iGq?G`ih6{)?hTccBaqG#5d8lNi=proWMVtxWM673x+s+GvNGD5!BT31C=6|Np8SdclmI$q4%RA+VJ|WLUNI1Ju)cg(w3WWBQWO-_69S16mhGnwq{oqrJcH6QwstfKjKFz88)~Ppy6=fMBP;_GmzC=cjM$M?gQXHaG(ZmXX-EW8F^HMs)TsM|^#zx;Y;u9#5Jz+m7vEDGZTjcJT25_A{7h9&l@5wi;~4bIDQV1{G8xLE&r>h=O>sYlREHr`)mV%vbzx}4qbgVTd?EG4h+7Iu$`R@4=OwCUlG`YyKnS15sh%%Oz7?r<uTay%<Nl}5Y2-dRZ^+I!-XPi6_DI7XV0#GqycM9M3#w`)(!`+co%xK<#bc6KOE^A8ZU?((^Mtbz+97P&TWWZMg-$%laL4FI)Dpo^ETUUVJRP}2*{ZP16u+p3La>QJ^d{OOgOoHJ=~tNUiGMFf(?NEM^y<ZajGG=UYBSk0Q-cP0z}V!0DMiShDm@RfJ*e4iE|Li;GHb94)1GmDVYv_$&zu9BV!b8mGm_&81W41@D6WQghI;RI_}=_ZwYNTx68`y=;#&eeze&2e@kax(Ch}5R+r4mkwTu`p)f)eXp7*}rxeNTDLT%E}d_Z^IYR`m7^6)yiLuvF50H~og-BL-{lA>}fMr>GH&v?KIhXHq_)-51@Y6IcxQ*#s8zm*{jcHw`w32ilk+>(kf&9=#bJ`f;Wu}5r6C%7|eAE3N1y_%d_KL7Q3xA;vqXuTUV_zQu;kf=R8=j_k+;_ip7w$tU2;7ODHFk-3q4yeiEpDIlwCf}U6HcKIOm3dd_0+F4Jk|?>RPGwApiXH8+aMz=ucV#X^#=hF({#_C;D#B3yp9-$_hLO%AfB-JzF^*Lgu|JF}cUDEK|L*j_{V0#(R<m?D=UjaKO9cHWLmTwVvfei6_%W>%9=*0rIT=jYJvn!0%`5X6e$l0&S{KT$vdzG6vNK#NC#`^@&Lmq<<V=3-c6OOSjP?wXC%A|Ug*Ja}5B9PeZbO!z3;~@3SVUsLK&SX$fdc5O=8oZhV!3M)w@tiS2WfE1%RH^;o2({)Q8&PhoV534Qb+4@lE--79o?{gy{TVt8(!QthPwI=HxVpq@j48LH<MH4mft-vGl{xbgGr`*&v_&Daa=3$UeeTTU`t$iSLjdOrU&G*h$qK!T|YJNx3t|{6AT}CKZ3gUY2$2O7kt1ND^GP<18JdL`iLxai3s067%>J20x8$IrlzX~ZJP?IGcZ<Jyl}oeyDXN`+4%9@BD|YsqkL%&a;79FOpHEjiSOLk$?EfCxin6C{X>CF_06j_5y{t%3ifzOhT-#xUEDip7>lU<?<tB*b4ES7F!f75s0NY97xF7yB)~;wTU3IR#fX;SF()U#C6Ht-7120d$x2FyD=;_Fil`^|<^b~ryg6$eA+457yl9Q@_G)E-=KKLDZj}^|A<s5Kg8IAbtl*nr_;>I7YDIyRwMe_9rf<rkG|i;&Yb?ko>0+!0IZj4FKFKkv7>LO$6x0$xNs>X|)I5r{AE&T*iK7MOc6VN^pTP|i4N_i8j3ZjAv-hFf`xT*HHfnYes;Ak=VVz_Sl1GLb+L5Pg`0COcnYxCgU1(X~Le!c>V&-g2CxH&|pB0nA{3DRn=}F3<|H6IsdnSbQ5J`-eL)aJ~`$3YY{rY9&dEhK-cD^0(<8Ze`quhHHPV1RBn2<F1$&~iZ{_@m7QSE2aRhPWY6{sEj!t5>1FdE@he!<FOLp+O#7^D2fRV0{w(5bW^QWe!e$Pc+EkYcgWw3abZ{e12}aUM?AY#2)*T$XgxKEdoN)Pr5#V6_2&HC7lYm3X|S+T8TNPrm2{#5d^&RvY#`Q-4tALUX_*&yc^l>Ow-i{O}^E$1fev8qYgxntDE!*ZNedg;{mx)FZt;s!JLd$I_6M<k;_VDVrH^(jOQsCaYE?I-jxD%7JDPX+{CMq9RtlO9`+?euCZJDD{IlB@95e*a8lHDN+(r*U{ChHL7}uSc$MKyUZL0(Sw)b$?4o&iY!Z+1u3Qy?@U?ytZaJUad$e8|Ce|J0G&*FIi&M&q3i8mGe$SLra}24L7l}u#{|ZmS8;8$@>$PdLyRo+OKCqMo}h5A2@Mx+9xV<@X#%D~P{1@l(AgJ{aAUoQ#Dba?-<RVP$76gzWHynUC=){m-;uE~fpWrSkkXXKsEBrb{ob+Y8tO$GxR2FEGua@t!}*37GNO5_S^}r*6Aq%BtqBC{obSfj>%+{+2g+mNh<EAo$H~5XOi9M?rNo`vJ<*s7!qnqfQzsk*7tc68LXJ%-MiS4DGJ{@a_y#qV!$S?&9ZN2J`N*=HxQH2Nh=e~=JQ6$6{)Afc!RDzUtULkfia3+NLX!ZTx8c$>1DwPah%|&Z3u?&d*hn(ms&1*c#I%cS%R6cH0Q?6PbzIe#$`6voi9sZNi=LG-5Rm3WL`qK+Xr??ipLX*}c3e9w8}9x_BW9K*8j(3*f0bX{KOg{}%de3(&58O%z+4f8)WwgCrSzua){FDAH?r8_lN(TMm$xJ0D^xq!Qu1u+Qxn(dupaKPLZQ&x1wpRR(cMl^%{PF8n}=nYBZO%x06)lTV)YV0l@v3#RrDuwv0fXXEaDr~3(B&R?r<^XM7a_i*10xrq2%zj(9RY<APEqjwu+N-cv+`CU$wnPEZtz$cDgSOIR?m8w&1&URnS+5r!i(H>szUwsv5YE$DD%R#c~5Ch;|`=LG&Q^F|)%Ey3*Q<uW__?4l||FNIRIpL!xX#l?DV=KGrGQHygBZZ{;hm?F2{n+AWKib{hUp4t%U6Q@LJ`y?g{Ve4FKjx20H@dz_zC%|$<?2|8cdt^v3&)0RZpo&M*kV>j8aD4MiQ@WX^b0#Rb#8z9|!u-xz{;EZ{CIx60BIJ~$rrx64%yPGKyo`ol9F=#>>-IbjlMuf;fViy$0VOtUX+)SK_37o85V{GV_+qdt$Jm9|v{$<#L@?6E^l6O;^fxKc)AV79k$(gIgfaqP!N~!Zs6RS+fW)>TJO=|6OWy!9~F&!0@*+{lvW;s4l0hpn5;M%6JhUJw1aR=_r0ggvx-me+Ah>!|idtt9Oq2@l;!sYkR8l@}5MbJ-SG;mSe#3qw5=eqE%tmR`pyy(<A&L^F%g2aZUwxAgruK{2)A=nT-CSR*I_<n3fn}|@dqvSH_Yy<tSc?hWMn4k8*de+YxLN5^iw*>%?kn}ZUj&6Eu#=aB|lFgM@m9vt&pUHiyWAb+-!$kTeOitEjg;z;A2G^cY>TIxvPnPiH(MN(2iy;v~w^|`WGki|IA@dP_0PU(suM(m;1RLq9piQ-4FhwsV!ttvG#L9+a;5htOL3b`kCh5_p=@)3AShw;8-DF=5vdDZpE1884H&At|RsB@q-OqmpW8F@N{YEu)mNMNVQdFxH`XTVO30l_!!-s@E)lzI`!W=<fbScptfUVRRfd$;);|N%Zyt0Wd-x)-fflItFhyDIn|5zbN80(zv^YH%{AP%Yw#J)r_Ch-Qs)&f&D=a?e2&LwfVpO@y7xrb4trRV2=Ts2Nt?$6gu_#rCD%b(AJhIRY-%Yy^y=ST4&AcYPUG!D4JLw&i236;X70itWsJtCH!a|kwBG==N1mP|+)0ih0fNP&@s4Vd%nD}>eNY%E-vYhf0;`KHc;Q~Hixc{|ib!`!jC5&#veh`b%0cw(Wx4*SteOJ3sZ*<h*w{&9{VCP6^&M3^6cb1@PhullDSl!Y#otkk<}B!iGl3m$g(xre|}Dk)Bl;NYQMZ8uOfc|a2Zbyk_QT@)V(JOYE_syn61&)1VTHUpLdkb9$3@)a#Smm35g*1}C<*5`mWkbxTh=GDJ;yJH)ukk^P&u=^*;wu`lU0T{s0Y@6)@8H7Zvta|xosJO_GZ6g)Eh_)1fw&VcHED!M_!uzZi8!3f)y{6LUYz6!X`$9b)PbRYOb#{Y9wRP3doWxP$v+b3Vn$wg_ueL5`=Apa-&Cw%Kx`hyqKXn&&OZYXfu&=JfS&{!z^D)|uwXvR8GP_JjTP$=|KJJ#fIZ#>rC2vIMle_;tZ39GJ2Sqe@d0zkkt!`W}HTm3&*P3s-wsd_c4prn4nu3nn`O5ILbO>th8b#keIdKph@_b(xPDA03HlYKrNuIcavoBN-`Gw-_EZNtdQ=*J_)TwwQf-rc6Xqo>eol$T>D=kba?Ld>+G0qj+roJ#icR5>Xgtmfs!yEUR*ZU<dT#qfSUs^+zxUqtt9kLP!Ws$jiPwVh0wH^W;_RGI?`b#5XjO~O5RGVW#hA6k(DQj)NYR9E$;U{bh-Q>hc4vjlQ4Lf{xlE|cpVSxoBoVb9<^ATmNxHdv7_Uyc7s$20c%@s~Cr?He6kpt@VX5c?YZ^kBPv#bYdoV$w(Wt_pLQ&8c;Zbq}<=k{Ngz41^|b<u_s`aM!vaPET4IQs)e2E8F#nC(dNAH!bGsel@P^!j`5Mm2J(2u0GLbd{&~R5rHek@Y3#lQvakI92IlG4IxEv&kbKW9tACN#xPJwzUHSWz@!K3;{pFfAwNOfC|%09I_lneav*TThqx}hk<z4gP>fg0$j2_<EC9Q+&rXldM_vfILzvB<nBHiBvGN~e*c<0uwEfp0nI{~IQtsn->=MEv5{?=tVR;f?)2f|Lp8@>h#t1ju8nN=FwhcX*^xtcIAbVVQaAgIywYqSnj;73W_j6;Nuh-<5CdWYcp8*DI0J`@l%BKI;hb6Fl6N&h6&xHNXqD;U&eUcICbSQY5YQcQX8Ej$<F63|XHOu@7=6l&DcZpRF*vI&xiQvjg?af+OB})K=#ZAy0f^y0TVVgzo3RWQ>7gbii6yw+#t@s(?roW@%3i!7XKx1W-II?GafVg`E$O<HW39H%-*-zfJi{YaMihr(=CAKz%!!LiTpq5|rxS6)ztrmCul>moA+vRjbsg)l@nPIN3?XZbvGN(W0G7HE4`qjb9eR&7zdxd-ng-C|nUxu%{91fp29rqgc*OTZMNp<b31+Gf;dzuT?0u}H@^1klGhEN_0V3Xwx^MU86&BKEc!I=4Pay)xXze~DKu3pVt#yQt@&FJ57)t!9a}lNg1eg%Y3&P)HW#`A%fn!UlFfYF1&YUL7g1xC*R(SwsRHizem$ZqvT-QY<PE_6mF`OFtfyxV8Yx>GU0<=`R8L#*0lE137)H%2Z<ngeQg?z=U++uYvK|>G(dgK0KclI6VO{rf;@JJObQkCO5yzScSDw+m7>k3vxYadYClsCBZ^+L~3@n$<`k_x1+5~}kykT@ez5yol%7Y85gZqf<cObCB#{2UW|wE{}}^0DnfDw;}LuMvr3b6AHds{S$(z~hbQo6VBJwMW_ym^g?=^pNxbu*X{V$7nY4FF@rv8|nQ00YenSWxBHCVskmv``=tQ`0sHOG|5SAkbL)d%U44KumydQ`5i|_+G}G3&wZs|X|b|;Z+uUU<TKulcaM?@lNrlSZqJ2VIwob2CDBomL2znKH=<P7*3~`C=<)x{pY|b>1)e@KEPV}uBI-7m#tPE&j;qW7`)l-}GVxJtb94*zSR!m75Mv6n3;<aO+Z{*v$ju*H-9CB}ve^|c3L{G?$ReUTS?^3T4l|Ovh~zjJ@kCwWa#F&l?!aP}&XM!$AV|bN&W;MHXURFSUE<ihcHsf-&iyn)*w*0n5N|DGnJy8apQH2%a|QtS_Qwe}hok@0O-iR0oFt2uyL)3?Rjhi8oxBI_?M>s%LJ&9pT>yV6ADq<6Jf3A(k!_i=_fGM#F&XUv2yIQpD--vt`f6TLpOpzYc&TdxK1qa^tPs>DjTVBy{i6jJeb>661N^X>wDhn(zSr7S9StI~@Q6H2UdPC9@^fqozqWcA5bS`@<g=-5%PVc}2Ne&QzXuA)@^q1|c>wm@&_c_cIFBxXDQs>mKW>qL=6SgSi3iHr3fWN4lqSMp=PGahA<|kbNnpHxXM~CeG4L#a_gkXZC;~qvL@FdNVmdw&Q#$k`lmrt@jehL4q<`4#GGv^;n%Iia2&J9W12jXd5c30$&ti2Li0eDI|Byk5|BiW`qT~X<v6+_%zF+hbVR8ZV7Hku;ed8E(ANiB7>M2V?mipGrdY>0_Pgk)m?c6aIX9sleFuds~?f?{RHE|pGvI;NYwETJ|0XTpkJ7nY+nRNX?ub>YI+AJR><eRihTuIpNZz*TYbKc@yF>Lb;kq&MXO+|a+$MYEu(v5K<*lcIMZ+5;SrBfw+!~w&5g#-MC2S5z0#5#Xni*i*HrpY6o*AVvRdK#2mwH;O0&8D_12?_?|X8Iv>9wu_bZBy&CmYB)()%ej#=XE5A^!VYsz9oN3YjdrU#g*68ec?C!Xxzy|ZI-Zu5cqbQ>L$))@Tm2^n1EO^H__#yRK2bn6<Jf<D+(D31hU_B4&abz?PxunOg>bn?We)}XL-Ii#~S0%S}ok<=`ISxqMb+6(*<MBVi*}Pm#P{+ttmq>e3a2YWl3K$qka0pmVMO?P&h04N&TpUj@XF;d}tm?i8+db0F^&hGF7kvhItE?%?086lfHO4W_5=?*|ZZ7Tw0q%2w!=LHnx}6_ag`k2ndNB-&R#fe0Yw8Pg}!e@B^36F@gRk634|Ab^;0x%z;7FSo>BXfUI{2AXrc+6JQe!1PdPJqlKLjYYA+kf>GJaI{@fGt6kn6BHWDxZ+2Nu2l2v-tR%?NUN~jlJ~BSZ*}lQ4FzBPhA{aa4+R^W&aUWK8hdIk@y^Hald!zn-m`_YVG7A+(Zt>&VnLH)yk*@Kg{PIm(8)R)3qKBGXb}60udxvRvA204~Mh6A#gE36($VZQVgrgsyP#6KmLO)y5aRODoYs)tHrGKx69Rahzj3@az=s=q{W0__0M=d}4T-ibKndOW5b_l#N4xf<lskR5(d|%#IY^O7u5L-OB7i-v8Zw=)1qYX0JvSdn)l48=0-rDNsq1$vhTVU@wWQ%c_UEZcQ_%jkoH7`q?-!(=rKjxV2;b_IUGT74T8>0KNs(Y8KRPL}E)&>ss-8yytMkk$nu-?28mawwEi{Ee*4VvtUS&BdO5Yj+cD_~tlUtDq3tyY;jL$JttHw=kOpdMyo>wvsG*BKUD;U%7a!GmSO=9cH9U|D@{ootK<R!+Hldz}QnL4H0h%^$0wIv+qEylo3FRUhAuOOF=4PDU?B)Qd;nF@X+){-hS=(fo=J;LpD7n1sD3h%{Ke&QOq{0~T3F`%cS5GX};6QNV{s8&4o)r6_BpM`t1fO_ZRe*=X4Tj}R^x&fI=~`BK;kJpn3Et(=rT_y{+dkWB*YBT*fiHkYez9%F5s_;Ru$GEW&Ks>q>*l|^F6G*|~}P6oU7MbK;y1)}XwpvBs*b7ydzxk0s^nyB)WT#XY}+nv}IaQ)~xLfd+5HG4;Z<!5)I{z0)UYDJYi<hLrV`r7{7*E@_vSlo%UA?Ire8A~}YEGNb0$h_~d`3mWLgKeaRdOM+rT)&%_VY~za)>UbO9QN#Iq-eIv#AH8Ya(bm>u&Tl_+BzYhO5Tg3wE|x8<lLPk%UT{toT`uuC(E_)_i?w%P6snfwyQyw$$`2;W7(BY&AVcVXOVTT8JMv)uh<~|OuiMoM1-dORQnF=&$)DtZ6-mc74U?2Rc^y5Hk||qs>o>R8>{dcjeiJ9g|9uV?y4xmGu6@FNMYkNVt80s<E!OY;*CmMDgZqFhSQ@K0B7?85E{af@T#7pMsVAFjO4JtwcaC&$Thsa{Z|^v9wOBC(viGoTdAMMgYd*Lg9o`fsL;(#=%B6iTU<kP&x2W3T;|VMN<W*DVtc7>S~+@NX+5+WArwG88vsrw@K4W&(=q)ay?#3~O|;sV&DE2$4O`@+@SM{Bpzh^w_L3n;w3|&&ib?^BebxPZuo71m4Y~mwmHoa@1)M}y<mrGG?8Z2rIiz5FH=^Zk3L2;9vPaprKX#BX(EK<wnlw|mgZa*%>O8aSF3qNT0!GmVgz2ZU`6yM};P0u5X8&WnV!{KM=HFEOm1I`Fn;oU%rtlLW2&P_*!dKjBLE?D#L)|6BgZ_->;n530l{V_CWq(jY_=#f@2&by#engZOO_U=>^OJSzEeq;Am<5zSP2qHM7M~k>Jz3I&tixL>aVHe@_1U5;o{^6W;S|{Opa#FtDM83?LJXT8MJ)j?MB(@xSf?Bn2axB*cx=-7cuAJ*2g7lQps!!lyFN*qg=jQ{ObA@F+EX)wT-(ThFt)3%c|0}(FtB5rB!S1@rx^?qE|{r}1r;Cx4<oGKP-gEtLN~00XIRsL`B^~L9CBqdY`RmL`^igwm_CgFsS5FBI;KB4_VJOn>#J;hEunI~ax5uJu<&lFUTpDL;?Qv+gODt9fYTRjmKCbjx?GDYe=1!lUgFF=DcxMA13>GYJ8a0~0;wk8e};W4X0wAftcecHA+&&!>teH_P)5Qm3mD=Els%_Rh%Sn!!`^;HS*cpHh0za!SS>qI{d!c^vIvjy4%v@m47luF1rj-;|9o-Q_1bu(+A&cg!|2D--hM&Kp{bKtqohJ#QxM8X#!!clLHAGb_88#@e5->y$>Xl=BPTZqwO4npoKB#=jpH}OUO3((T>Bfk+s?+WO+4M)KgrD!s_+Eg1Twy<4FFSW74fvZdA~jS4|XC^fwRAvG^<?h|3GVN`ku=5>hyvb|4fGfil$d&i`c+_L}m&>wr>+Do7#!{n==pnEDOYv50YwlxOv~gR!?7Kbns_6+FTtaIxVo8c+I1;`3trr!b+)gF`UE-_W`(2VFcyJD8T-<{w^>v?nxrbDRPk@;c)W;3alp!w=ycIvuJ>}e|%G-MM7iEZiDHA3%G4fbTX%ogf=!jq>pnGT9m_59$HyC!1b*+dW<OZkj#?UR@pruK#(L8e;XDvP8dPch<c~4^c&G-ZOOBUHT_3G`a(JUg2nugrOkB?CLk*VV`i+2r{PArP(eNmyh{R?lm=qL4_4zS^KL}VqU0hM&5x?T4d`np+CBkI-&@`71~~Vkdz?4k<Z5gp((G@zw>5_8y8ykG_aPxmugIQYOxKEUuLGVzY+k8aSdo0LbEuq`juIm3DkO&y*rD9%pjrILu2&T|bk6Uv9nK1yh-*my?$6^{#5&4sMI(z(IbXD1V7tFMG@pC(0Cpc~Dl^<=4XRpEkK}`(?JeVy6$+#Il8Ck{#Ku$X7#BX2OSGZEctIi@7-gM~d+nKAkeBlDcMG5EoeeKjB9kaDL0Nblq$Id7$d>7IVG;!|8ej9)YLH%rBu6yW%SbS{RE&@@DA^yr-n1hjdnt)8YF*X*JOT*BY7zmlXy-Q)Y99rT2Q4~+ob#S>q(FzSHO-Mx8(&_mqFtk8CIvK7E5d7zWtRy(*#CBclv?c<bg$0)A7^%ai<&c$X;3`LrGLA@k%geUb_IADQhew4Tcmd0&j;2^-)5jSJ!MV*pJGnF!n3xrs@;Uk0xon|vTEEvd@Q>h+qAKb>6)N2vWV5f%F3ZL-CXl$u{;S&6`FR`PE_tyGAFGnAWmBKGqS%_aTx_U$M&3h!yp8k4S5$|S+0K1P(^{lS}|SP24Bx`biiDjJG+r3&LWsuXEqt?^{3k!3xPOFYSEh`*rm>wzZ@|v87j?awE5!gb`DO2QvU#=$%RWm+XChfOP6FUO{9!dUQ&pGeEiM6WJ2-95Zvc-=UG;2#irCl%baTraPzQ-q8^Y>J87!1L@yQ=@d_A1^3V4~=PrSZ0u)qGyg~@vq8K_7bAX<qvXQ#DhfFK__ALx&mPz10#vIChD|OW{WI_(`qvBZ>N&T)J%7%J)!=g6wS;IenW}J-_X~7b-0eIoUH9yYjz9OgWQo$yEu?kDIl}O!qYpu}1po0#ZO;uZgYWx049)~+U$~Xv1(PO;zjLsd=JX><*rlQU*YgOSC+{K8{dH~WF1)wG8*@r1LFcw3xv3bO=@mbiBIwFqxa3x-{d&dw<(KXC$TroFqKYoo#w<xNEOE#iuXrj2)gGK*LU->%{hGno|_zDE$laNI(sC)|{h76bv0(X)bc1XOT6y3qMzWm7kZz{Lw8?=<AlXD;8n8#s3A9y_0TA65IW?n9xF;e%53~9xc{1lyp@igpc?sz}}P<Q%&qoC`@TV>7|(K>b&iv-RQjKMlfu;1k$?u}yJSX>Hv$@QRsP!|MihB*&k*P|bNqLE^L8i-=#PnmvJTY{*dOX9p5l$qgWNVoPn6iDM3HbNQ15B==K1ik3X7rJX74eE4X1Ur8fu7qRPA$f`@*prqyfNG(OFNWyYfu-T>xXdhFa3toYwUvGMt0FoyXV!iQ@S~PYF|pCe2DKt;b~YsFMeqEH`6kje*mQESNQ~(;;*~`}!e=m4>y0W-EQT+l<J8>#$JA0l<=sxhGbx|`9S3<Q9?TXc_0oYasyP}?rOIuL?cye#7r$AScc&f|6LUj|V>ip;S*t<y@guB*7YStDkpCds0RdxoX>3oq2y0uyT|-XfzU?l<jitnOLHD@9rq&ExAo;Ht>JoG6@??cfQw*z-I>pMUolen}X5NlXjYvuB-H|FMN?j6*<=Wc@oi7vQQq`73>oo*|&~vnJb<K?COW8z|n0k@i5v=6z^p-^hd}rt$=~L^|_a|#e1fVBzh)N+)TOC&Ip3c-7xlA3IH!7*w(DKHXhwSG#(BE<qhqaf2VhLL9>qS*97iMcURh)cfACpc~&W5WeO%;HPonmV!G9!CmUWMy8LD2ASYxx0@wH&6i^Yj2jA0r6Y8K+=f=cfrF(71KF328;=7T4JBhN1wJH+=6q8}ZprunP^;zeqr&wIJF-zO@@|Q8`|n4?_ZMgm*_x7m3iFEe4WdZ7K(<SQW_6V`cEcG`?fiXfBLgo@x*KS6G@<oJSfM-4M_iA>1?8+<6KJ@DOtvlod<pSxU%?^9QM}WT=3Zo2wPxed0?8kdr_c52szrihB}Rn&LbM?TSyY{#dQpw2VTyl~(>_Mk}z$et!Q7s;m+y!JO|xc$I^T@8L34&h!1b?W|Tpx_&<X`zAr#_3ut34O}FS*E%C6n8Tms+}<9M+P%_^<K%C7>!fK;YkXb;8>$pS`>m5it%rl_r-R5hTwvnxC=x?4HxBx`3EmU9n?v8^{gv4<uPGXfvo;2b)U~mPDF#t5Cm)}{wj$#v5{w->)?M{8d%MDWP)IO0ykF+^0=C4F&@ysIL^k>Kvb2t(O-P)KsDo+1$QQjYX>emR7(*-Gz*>7Y&Un*kh$Ie6p)hAzrnSea)jCxZwt}?4TN>*cslpO)7esIQm*|3Iw*dJYUrJ{7IuDsze=~D8v1L%BoFZ6OATPsSGe&id@K$JK`{@)%k&9<~iL|=PRz!z@5l(u+@lF<TbzVe4Afr`}qP&tyLbr=Pov0&LW(keOrL_hs%0YitGC;PL!mo*XzZVmef<h!Vw(m617IFdVrQ^p^;U=sCSBKpYBpA7+(=OTLarxMJ6~50<Hk#oQYC|L#JU7`EQX!TsfN8&$8m2%o(MKd*&%Js>uh}k$RLxx~2g@^h74$g_74wq{V3-CtDvXZR<wY=qjUbmKU9bC@K$}3phiFMZ?c#yOh61i296&%ySY-?9Mo1>qr!DH+M)h2`QF&QRLrM!5Wk)j+9dwY>9!_M%3=nEw`B!CqHs)o1eSU~8+;TrglC^8g3zax}9Q)QYmpNvyf{rG(gohH~0eAbw!m*yjkmM@v%>S>HT?9b+gtuD9YlT=)$0M4)LROyWil&CTU8b6raxqmBf)f$HvEb&p-tu5G_H&-CHO4Iqp2bcG%3sc|$4VXA8#wK!#@hZ4S`YGu;-^;5qTu9k=(BcwXvzY#;Y$9#>A~Sfvjk0!UvUFH>gQAk3&DG?wVD!R@2&AhPQY0`!Yz~;8DD@tl1DxFaa>xeE<94B*>qcqd;wy0P)`DB<c(8`$_!SWq^e=HgDZUu&0u(@&!t4Ri#Oy!w`en+T3RX$QzmW(6uhm7@Q#6IM~C7oGFo0U@O-W~V7M8GZd4&9Qo077VUe(H%tp|kBvJ%aE93(2c>Q7jVUB!?LMiX`8<NPz3@#&H`arcP8_hahB2&rG4qujSfX2Lfo=wk0ewj@yN9k>YJu2Bz@kT5#OnirsC{1{W_aI>S#7%v8Vfy6(ln5BHPoV(iY^4kbFX&n{Ro;K@Jy>y&9+Wwb-nIK&GgU(45s(9jwdunl$*NCf*W$n~=l<pJ@7M@Bc+KeIwj`K#8tc=bSu+C16R!7d2>=+oD0(@1rSv%n3E-0M7}%?Gk;@$ChdOo4WYBRHgBSA;oxX4kGH6Un2fzqSYTd;co4hj-wY|M~uJ95d)~rkTOT=ST1#-A4!B=(dg~Z|%;M+xNO2%_^6Ys6`)N9DMG^$wyRfCTzLPS;2M*rqeoVAA4)}&CbtfyexG6Ob?ShRsCMh#}?P@{0o<y+{Ad4fMjBR-}E8TkoLObakSx1|O!fIG<K{{BvtHNg=|;jBxjU7p);4qakq9LfhN>7()o5!fI6FM^{P(a4J`g1)1|zxJ23=aW3dRuT4u1v|Z6!@ki7QN{cZi2K?)NekF@JhY*zIfrdDdRnI>&$a+H7$1_pc&-+x+-g~OWHK2_4ytPg(l1UdF4&*=7zaz%n6(f<xcGVMfJo@XNfm~#^YLJ8u0Jf2vfIud1fv|#w03`D$qw$`O;zW}^5HcE>huf}Kmu{n3vJc*E7V|1VvBGQ-4ahExL4lk#`USggx<S$48>#Q=I4cKi66BWtY%HUuoQhoF4lKl+46ahO5YJ`YTB-}6np&S%a<vLCE&c*(}P^6Ke<se^{gn^s<CQF|KE>7r*e^li+KMjMLX$8MALh}@W3dte|`lK>4A}j&0&)E>Z;EPsuHk`1Ys+>^@vYXf>3(unYkL&r!&wA+jS~>dS)|cWULmT9cLJNI+^tu)sFnb_b>|vUR=ta@#G-h*9~M(R=KAKQg|8|Rd@99Wau%a56m8V9^`F~Atsv>1B#;sVEj&DT83}_soU9Aajgxi8ddu6Hq&b0bhK=kD&^Zki9ao?`abL#O3$mf%7Nq%8kb;S`x7pf6GhBU1OAOZ0$U^@NONYaCJ9?lo||u}5e7d~7G%P|doQPSTt<=eNIqZ4VR|)P>>@TTb@rq*6Xm?)7@ZzrN6D~JVfrnl2AD~dVM$&i@YQIpqZ|0dTv2#3eh|@;v%E+GYDP8I?Q)y`uQxuoK(HwUh&-M&BgVuIM@$dRnQapytPC;Yg`Irbwdl%OD$+b=ySVW=gf+!acO`&T;Xd90%+Q)g(Bowk2@4h6tr!)8NwFuZzgD<aLm6(`h$gzx9>8PQR3ZGH?r_s+CdLpPC%C6@_;<_{v}YyBTvir1nuG)eG=}48GgatDF<rJ7_t)vRP?jO__hdAC=0xm%$|!~lyP||*LIP9O2cjK_-iSYYw^nR{{8IiA5O>!BKC3sOAt}NjP~7}cRb;9W->~z80_&+v(g#O)<yHiM#jmjinm>MDgAQC>h=x+W|J~go-|^bWKK`MzWtkL5&uth~o#ZSCC7;Jqn81Of0GFwrzA_0AKRkuIKk`2^AXXWE2h!h6SnYAAoWjpQX%`&l7Ht{}&Bl08zh~%CKzGLzk2gPqIcuDJ%dV7&CfayvTIc8R84H#vNwu1KDTQ=G(YQx{A68@&Gc@3982;sJWa1H4%kuGD8$kQ;TYwmpot`OkGYaN;tvd6TTs-@dw3QvHkN$-*!G~TX((Dq6whX;72`QpCm|h8D2r6JeqSyOo;I2yD$b$5tAqZJ=Fmb#Jd*6(3U@U_f4JBt$7VyDcj|&2-egWC-O*ifeVG>H%G<AXs{qhHOabm}oX<ha2pyZeuFS-Ldaxtx*Yp-BwEYIg#-S5QCq0ck2YjT#;t?a{sE7t(2FGPN=cS@?@!OHY^By$Jq4`dHGuLRrz+xJJH4CKu&FG-{H6tv<gG^m|rI6jwVXoxQK-&!tqemHjP4Gv(1db>aaz6AIE^Xqc}+I7x?R45xl-O|tYjrd4N!AUP0=94l}$FYY2pN2c%KWJH{W1jwm#hD+aPKlQ>a;Y{dOc=q7VzC(R<pm(Jb?wDIyOI7i>D7ryQX&#q``5KlzR8MB?>xq7ucEm&FV_UP%n*x%rl=}}&VM^3O2F0<0P5nm5wsho_6-JC({8KSZgWHG8f@mma*98W&b|N$<lU<L(6%7mgcA?Sc!uy33@RwjsKuFNM=}oe>J2h0!Y7H4zS1aP|E81N{1iX8<48+G=o)Q^Dpt*gO`JHj(nLjPEbiQ}w7-MXE+Y~sLCff%w!=C2O&h;R8WodjErG^TBr5a25cF!0P(FomMJa>=Yeo0UW+U`_%qdVS2UD`gB+L3keA84DDQb3cM2Yrkg!{QSKAV@?Z%&lrZ=r2_K+$xI#39t?ybaP2o3|Ygu<^kz;&(?8mE=M_T|b4y$h!aCBLXElEBiemVwyxoL@WS>(;0DYDR4$qaN=zvnzX>{wTvPB@h!bItg$wZbhsOgN{xH@8`)VDy61i+=O4u2MG-U@ZtCF1s68Xi6_uq;N-6;j!OsFz8#ryCI+%npJgJXY;Ef^(&@`C}Tz}?L{P@X1kFWT*uVa)NHWlrSkYtE~F}1u(c=_!+;PKtI=f?;r=WULfJh;H@;3Ew=f+}a>0VgS727@J%f(c2wODr|e2=FVxosiJ(mDGGO#R+I-lE9lxGX#sTCo)=7&WIFNUy+2AgXniEUC8@me&?xQcR&gDom%GieRggX2Ki3$A;=3iPPc?&55x1G%lO>uz&o|UU^+F0Vt<(v!LFOM70}!uS4L`NDf9i$i-8XnYE+nvS9i3#zz1k^K_f>FFg(e<g0hd1vRe#LNz_{L#N*z;OF<8X(?~QfA~{)5^dQo-=vFyiX;IS`H0Ya9{ZWAgdss&hz%0T$v6&23ZE+~zrNRi_?GRdz3p^N;S*)}zicUbD^Gn`Qk_V+EEbqw;(q8S?MAeY9Gh^#bR&^$dv~p;GnhuvzJXvaHX?xe4Ts*0en@Y#W%_Alf!bUS1J?AfaJL)InR(eja0f#3_oFLh}UGr_?CpT<_6u;yGgPR#g#}E1d0KGl@wHDGieJMf4iJT0pj{sKu|NTnxe>d@fJtY%_&XfrOY*~NmOXw^j_}|bpGhG-eSm&E6jNV^HQQe-mh(QdIvVt?RJefm@wa9gMY6IqC2n$fr!T%5PDVZjLA-DR%Ae$nTGZQSoqB9KNwT*&{KFxVy3{zKJ9)=KL1YyGBy4g@4Rpd^qG>p(UHD7TZUA~5ro~fh?2a0jVa0$vf7F<C~{xQhg&6?uk1e8D!ml7}|lM!GlZp4q$o~HRSxnRos49fiNF*Wht18Deoek<vBoYj!C@R`t1`ebte&l({=i0fi{P@zml#|Iz^8X%C``SL-0$7C~#O~Ti@-;2+&&I7!2ff#8)!Nqq}v+lCl>_P-ls7ToX!R+X_)4iUT;5XW++$=1ptF&$wpf(f5O>roPjF8~woBwQgVCIux_b1x+No?CtC}G+eQDPP<_jbuJ0isF3kI-6}#U|FvDJsqBpw-)&idhyVn06g$)MLo3iTq5-?#%15wWTJ%+y*Z{xrRt=`-#7*NVsxg$??Xs8Rd~rq5B_H;9ZO$7=|%?a6t{p7~6|a7QC;n%3HQTTxEW-7AFEJ;I@;G%7k7eT!gaMD&E&3{&=YrR5qC|LoMC145++2#o&nw)3eQp^1KNs*Ese55=r68{?8t0gUqu15-7R%1LlinqSH(%)w9AGoIOUztP3v_Bl}1^^dTRjZIp+!Nnup1mku*xx(^dn;&ogKAVpsUI$y*ciG52;O9ND5qJfNLYHbWv2o*ku*_a6Bfr-dLX#rMBx7>p)dCUwq)67Hz+^(fp5U*xMCVt;s(dQvo!kvn*KF<vu2AAPHCWT}oF+)@F1htuN#x4TGJOXv-HmUo72X22x_GI3cwz?Z>t?88L*g70`X5_3a7O|72&=m_c&*^UoK(K*5OnVAtWzG+lNfd>xB;55!S$~kgvJ?9egYK0xgw*{+qDvD*ye!1{k~C!gCrx^k%mLR#^YbB^L?$H_w>gy7;ysLe^|JWC1agk?MBQau@>_iBugveK0!UtdFEizdDkb7mGWa(aY83gr&rUq!++@f1K-;?q1!^}C(=>HxiAZQ~W-Rddz9$-(1SZu%I^W#l=k>C0rl{<jzTm3Xn!PC8Y5E%igFCQgQ!Ler=IEcmjcJlE;b92jR#)NbOj}I7UGL<h_=E*atO*j(OS*|0y_330z_u4nWy0A(UXbE0!~D3?;P;ayyH6Ry6-~KWL<C`o(B0@2w4*LQ+XBXgW+2EZywDf8;oNlSHC!#H!MN_*i*VGW%$8ClmF0V=#I++z!RG!c5O9}wuv+6mSGGdthg5~dV@Cw_A025SK`{9nFYD$`nVno3a{6_yBXDoO9cGm`@+4YY#Fj1f!4Sy8dvL53Bq7ufu<YC=!7t*J@SLHh=&<$3dxgjEKvy!YXMkgI(=;Laamr#ZSS~?0vS}3?Eo>dGl)p!%O?Y7vIrCl8Aa85A<oe#@Q7Z~H$C8SeF9yWdaDUc??kN<I0U}C83w<Ess>-!(*tbVs_N$<cflMY^#b@J0t3vYLgvi9;ZL5EKJsOW~pvoq3Q_{h<J^-r82-p`7vlWkANd@-rO3qfao!VwZCFEA(pe$UGVuczLv)Y;wKgey`24v8IO-R7kbGG%9r`H5h`zY0AT9nu!uYFQNvS!GK3h+^VT{oFjTX7GC7a-r+j)+XZr&e9_Fj)NjxeKXkccM0PL<8{LdamK$_>a1vJnw9fNJ~pb-zz~oOqM|3#z=1h1PT4)0ED%4^Nkpe*G2w0R61vMGubL%I#Sr+WUs)fugb6k(_v}~0Wvqn^Z_5zo9Mu_G8=TF*4RxJX1BETa7}}$qRX>A1CG08X@X*zwxIfUFq+k<(iD08Y3+VoRyL@VCD^u?L=*DNN>#=sys^GI9mO^I9kCKwJfh&~J7Lrtf{oaxJX=SQC%v3TrpFkgQIfj6SP(+&-xwC>%T`u`-;rpP2H^#*Aq4)mws+RK1i2Wd;#0wcKN>dD&woT?fK8l&WwJNRtJpv<sB^NWJOCn*Fac09xEZk**ujMpg+RQ;W517daZO`7*zW^huo+Zq?`z)+X+xn9KuQmxuJSPRvBuO6Y0ElLEY6IfxWy#gmt$Pz=ESGCA4M|`Wtwn(yCTAFfCJFbuIng=*}sG~L{bT$O`qkjY#<q?fKNO|A&M=1kYi>=7`l-$JG1V5-VMGk9(BdNn<o|^lV>o$Q=AkFQvm2ae<{i<$)Dyosup13mc*x>zJall3_>SDWu_DXf4(q5nl6yj`v(!<?1k)4w3u+F1p#*!`RA9}pcPuIB~m!+7ypWj&k1uuM}wu#hZimA1MecI<y4`w=_y6!iipJ~SwtQQ)*9LIM-0xkd5k|}yF<K^W_yAY6;-3MkKNovwMGvAb1dE(++r~FcL0rrTM@8p)pXY8QHP@BRK(BLXZ!Z?0Ggy}CvRXXG?!1uQs}$djpNrmPU@iL^oj(U|6YR>>dG5X-rfgruzG`2_n`U~y?_TV9y@uG#Ta(S>Wev->f|c0+5R8*Bhk)C7CEz*Y2GG}fQ8#1wV`8?`El&dU$Z5wfGgm0xP}Q@Uzy8qyY@jD6Aka_P&I!8Z=PkifLh8}7dpU#{HQuwAzEdHu_PI#&J3yrqUs5AQTNY?BHm6v`8;X9Pts><G8HhX7gmVMh^kEHGE^$fN*>q~5x^fh95pZT^)+mM5R;xq!^Dl4&=+P3vq@N5fu|@MQaOWnUA8EmpolTk`r==)CD5Upypg<$#mCCMa@KQ!_od|5$M(x}+7ceN7j5W#Y4+7HKf4DLdzA6(IAszUfVs*LhR7wl7Y7#r9O^yMhG$m6{ZWSex2v-WbP8oJDRQSm2^jnkzT|<y`)yN^i2vy${}{#fandwpUKsr`4}+7fqjp7y5exr=7Z&bm<7+*mUTdz8-`T~ztl!?C!1>K|?nnkrR%d4NZ!rDqs&;&riw=fN)YF1UjhcmfxQ<as`I;aLofPt_h{TO}y5aM)-WAZe^;7=~ui<g*dl*F+qC6iNxfTd(k^-7ueqA_7+6BCK0FNM<Nr<RIcP`a4Cc<*E2H=Auy00`Snse?xQQ^$A7WB#8(+m(sUf;_Dn+C&S!ONW3{!1VN$h}H0h>E|z*}3ZTKFm$6eT5<b9JDj}6Z9)1xe0M5Ll-E_bBv<=+y>dX1zL(?U4vx2K(cf<5w__#@OxCe0&jOvqsfq5H1tfmV;k~tkG<LqjHiSXia|}JEMwAag2}a{Jr#wXMQVn^=2zoXAXN+FwvwDyQD>cmHxTrJ06G)O&mH<u#_Tn$BpYVWnf9Q4+9Wv#{<dlW8gu4M50!IVIaX?f;tCT}gUN!~L>O@}>oJv7OgMKJwVB&g_FfmGr?0V@L5MjsXG}tHZI%DX7tqCheBh>JCg_rUgzz##1ow$g7OpF!I(Y<a3cWVDa=V(rcX8q^Gi*VrrB>K-N|0-~Yyi-*83%8MRE!Xg07V=ja50PDl<pVb?7A+geH-DDKSFI0j-Wq`f*b)3g-s#}YzqydyJYGPKpeUV%oMoBH6h;tl1sOookqrk{6BfdI_d}%+eHE`M8T{j%A~=>Bb;rZ^QlO3GoY<MRnwXH1b{$#n|;@g)$PKF9uW24XQjH#9ri0lHt{jnkd0RdXHEHScsoS&y+cqLXILb}*8l10ysoXr?B92gcw%e?r0*!*o3FpAeQYhL#?^EkhWMci7LYUuiIBB11t@GLm2Zu(ZJQikD@YP`mOQY`!!Q6iz`Eico@-ecSuojr`1x9veeiasKNuCtZD!wUv(?P^ns&<!_DIc!?jvaaNkHSMXg;OS(@uZA2T`8OR&4qnD;z)U<`TnCW>z;B-l(o0pnJ}39rNcd23}6jtm3_jmJa=5VWWM>MKzhU-iK~%n|OluQzq%hDj<q83R=)-jj1n}N$rOneF1NGc|Atd;fg04u3>CAGGWVTVM8v2f2*?LrmVx>CjBvvT{Joi8{qGyBoQ$Pj6IPr?j#zuu33%O0C)ZYtz(9r_!JCh5&>91Fu(`DIeN70g^?RZsCT^wT{k@RZmKD;&9;93JufT^vHO8G4{^GQsGh+|#+6ykzmaW>(r<cMm9mRZ(;94l8%?m;2NtrvhRv{bB%7SG&l4ag(%`2>m9TA4ZD!XU3?SFgsDY7nl++}pOe~#h{}r=WA5$^MNShdYKBgPf1rKFSBRm#+G(}CbT3XhS$P;P&XIw~%UP!KK_g@PkHP=zA%;@j?*vc}mb3|bQ#qzy4ucc()ZETZ5iH@s09289Zo3tKLDxzfPv)XxE!3}>t|4-!?FaULz+`F(sH3v{g041pz#HdQ+_CbVO=TcR&7Yc$N0_F5A9`f~zr)oak6~Z|r1XkMo$vRYF700h`g30$}k|QCqk`7dgRAsox9dj`sF6E9=BF8Aas$5TE+S<m`(pK~H6rLp8;c{2>M%^^5)x&}qn=6f}i&CkaM)SJffaAMeYKc0RnnB_p_gq+_jB_a$56V>2i<!{r?5;`3%my{JX;A*dd@OBb;Ifyi9`-;V2o)S5{yj(}w97=$dXm{f=19tFX*u_R$XZ8x*YF3DfejJsgAYpQ_!;Qxc31pGM*PTVotdciJIk)Xg@qFX;PPG(h1g<&(^=Yj#ThcPyVhW|P+-Lvi19Q(jW-ePQ%0~fr4jWGEV{@x0fIlGbAY5IiqMLFFtn-9=YS42Ng5Q^Kt?7kfMzP-7=zdZT#;`<D@g@JqeY#a0Ql;`rBL|UxLr9g3oPwPgu@hxgil0)TbEov#to}Jjv+_%3$}|`-M_%w&_ARs1rP13Ma^#J!gK6T_7`nXzT_vx5d>74=soBPS^^3JuJBg6P%&?}l=V6>VDVB2RYRjO_gf?o`how^rF4U?7=Bj~ogxFo2uzu8$Oe99(W{F9q8mwt0cirje#Ojyxk~|bN$6c<ye`$@;veD^x16qe6$!4S$^_}JKzdn^<#V}#kxpN#IPdrv<{VOSJivNsfMZQsLR`^5vi5+|s8s@ONqjJDLo123et<ZcE(k{ERgxPuUP?~~65wm`k|!XaQJ6>5#&VEXj1b94sBO#cqF9w7Q?Sx)1^4TFeb05!B@*b-`rvZtC6{xXB)X0|m5Brl%!=kR*c7%D*8%@2SCb?+;0#4sN@fD&W~aCD@r#tR&mQ4pHfh{<k&lfXuhItBvGoDM40BsR-L~ngX0R_9#qV6XEigXR&Kg+596wuw2z9sWtnVpu0e+PrMam9P#0>G79;;FzcJt~`q0{5KcjRwwi&;uoRfm7GY*4NV6qW(FQzVmjjR$~4S<z6RxDYQOquSkab?K<TpR|m>{c<#ICkbLKtbfBBs-{9aiV&=%YBWL(3plQWpWMscr;h)&=4U&42-(mKM<K*<TyrY2mG>c8%n(S1RuHpCD}}fTz6b_I1(7ks(tT#ZI2MWF!pxX|)#hU@f<&j{-pNa3smE(pE&tTU`N4Xys;Pm)V^a_y#&G1#I6BM!1Au+7xMKHG5+rW0hD?$GnTS#}F+CJ=2mY6)3dJZNpqh<~MrG26v^<j;H!1?=<dgqgkIJ|YN4a>5Imm)X!_WqR+TKajdE}^0X@vE(Bt;#BnnzR;>e=QRwG$wMHHL-pQHr>hNEGw01oVrsAtw@tXv&fk4rY`Sy$^GO!r5FW=6#|PiSWD$#Cg4&Ac}^tmeEkT41i8Df<>f+xr$`wZ*?vx;9F>&Kw8KM-(R|9#4kk<?7s)_tW;>|J=P7^bcykEn!KeCiH780$lxrbly6Rjbv+Rr;|k!*Gu^peO2+JF7Q`dWJ+uDYisQxbmPg1^kj}LWEc4+hm+7NJoB-h|`lnd_iE%lG;;}Cypuk{+%dHfF93DN`&6t>y&MXA!@oDa6T1NU_H(0+B0{1z#53Xbq32gxhxr3$J^6429B35c?WSh**Z4O^E95x!fsgWhMYqA~)Uub6_y#bL!3sz*mwY<=dxImw<P$?>($p6qqPWU(5FNx~&x0K&cX5`dP3gOq?(C+VX0wpODRSZ_5t;%M4i4;Wymr5A!&tfO?XPFSH@&N7{alojZB#0j$l~#otwRzmV(P!fqA)q&2ni5pCLt2}FL8<dPIh8L2IA;x_%$a1H1Hp@!N{)q{Q+ZjO`fl17Z@A&L;PGohqaS||D_2xFO#ZGYL&|AfDR~&A-*l*VMvCvI*nx#Zmvs%>l*q&ZImU@`W_5rr6f`P{bWm4D@o1%i3@43WgM`yltBREPB`ozvrQKtxEjOx31&w~53NRFB7L`*1LPI^v;?8)$Bq?1MiLn%Fb{&W}rhOGi3)*-*v1bn5k64AI%erQ)0*9lWW03#klX>phap85$F1^Io8a~Vo09tOJGv#J<A_}`4k_(j~*n6ffp?XVVfr_V+?i8mMN@}7WF&}7Z6;W+DpbS1YG7;%UuzU;&pn1I)kseCQel`{9<Nr}S+KnmPOxd}JM5~5PFV?Y=+tSEA$V>00WQU|!OEhm(O~u45CGfr^p+wZ)4Koq+Qwh>~Rs8zvf6|t9-0hewe}bB8tD9vX3qeSm8ygf<A5<fz#?VMW5_$=M_A+|Cs2fyb!#!R7$H*M4D{LngIJ=z}LC&AYoX(^hOb*;^fqN#Uh;wZsLgrvqaR7GLk;ouhb^o9rLg0p;ZNdi8pc7+@I?Kev1$`o6`Ltw%@_j29rRL1|MwGUX6{6lj2<JNH{-Ryx)&Z~h<?SJ|eT9D}<do?==&OOX3x=Qk5At6twu$?y?W>0Izg)UN+(x)llES0*tH0dqo2m12U=gN#<av(aI|GD1WS_)g(JOYcpp>NY>oG}utQkhxI7$lq#t>^6S1rIejim0q)m<kmUyno1*7TM@`A=d4v`tPXb6aY0(Z!h8DK-B77XI4FyT9St-91rWAKK=@F)WzlRHldbB|WP&p!K{lxdwO`h&%LPdwBq;W?G8|QuP4i8aYvEjO^VEet#rX@QwmU*Q>}LUFu86UrS#v2~`xK!Ty-Gm9#{$!!DAZ*lvSsT@X(H8M!hK?oYOm{u@)^vgYD=$mjgdE<*Nz_@L7+y5a}*k7qk)O(BWdg`06Q{z{ACfz(d*GvHP=*EP~^f0_=(-$9X(CQ@c)Dzi=k!xJ-<?VwCo-A-N{W}gG6i}*C~xr3)ECItJIxkZdQSeIcR!{3ZQ6z_A^eYjm9>tadg+wS)fOVK|G&Fg|yI3GU=_I8AzCI!3h!kQ4V)X&@Za9glo%Xtgs`JE%ZbqL->!XBD>x_I={gcZ3S+sK$D<X|*jIgOw|TN5NO6-agF`FbIM2&SojOCWONhe3&SYNkT~T0vK+R!SDUtK{}WY8h-WC-1|KL2>Z6Iily?A@LvnZEVnn{hU@wC=okr!485t2uo<joAeboDhpVE<|`RNc^?<RJj2}Gt4XaO%EuQ(DOrm(PMgX48gr-pT3G9tFX@7^m~aIYV0TYQPUp4vaXH2}9_{=fC7NG8(M*$maW$U*aCrTJgrjpxJb7LG8HDZ~(RQ9B!ANye1|kF8+(4%rdjUx*<PatUtpehmVfKmbC3IL@uEYK2p@mUUuC@Sp)Q4{P6TtJBNq3|kKm}e?VC}*lO=MUas>0AT*bTp5{z^#FKc*?4^rmwq*uV?#R|<z?C{+?%G)+QTudyImGO0Ht0HQ%shq`PeIKngUTy{8*C;W3}HZ>VMdD?p(?dN#XypK3vTuwZpI(w?UC1Wn@Sx7JwId@EpxO*t-hoVYOR;zCJxaQC2PHhkq*8Kj=xwzVCh^VNR!tbeus#tNPe~ff?;pbdG!Th92;>@=P*DVq2Xiu*|H8@I4yeflWZ7```Vdfy|r87*}zaBS@CT_8g*t?)_jA(2|^L54_(_eonn!QB>mh)%?0TMW?xdot!om9yipJM5lbeJzSw^w<9yqXdgJ1*dZzavdZ4^XUqWr}MByB=Jiod)MSh)HKY&ACJ2H#Iu)++B#DLtYgdX?yp9Zx7G`*EJsoI_maIjP)1Zk#JTO^3=v{QdN1{-Y<6cEycw@oVEFMd*+H^_a-{Er@*I{fq}Vp=)k6sw7IjJ3{BnB*^TWb)Ne)o8=2{^3`bF3DXP8o*;WAR-3~qwqiQ&wcy~{S4EN~5AzwyVt}o-byYfMnVK|{atA~dSQmc2?qSZrv+v0TRtE`3=L9KnU@re~N<yZXr0X}9n_`d*Vre_h)l^t^Nr&K5Vye?6wh~lHXMSkpa7@hz(L`jv}=KEUVFTo2Be<q9oqVjp8Q)uLGuF=rgR*&$y_z*YeBw99h&Yq7Md(&o0^&TSvx_t7dzdA%amNQt8q6Sd#xAs6by3Ql?bbw=Pl=|@!d3?gqDBKO7a*_`umIA|^Vs_=uz1GUuX%MZDL4b7f2#4)zFzOn^#x@;l(e?ag;AgnEm8|)UVg6)g1Bo(Sa6g;E`ObCPt&9>58v{#?C}~t2TusCs03<Ps`*FB+To-aat8#q0qo+f;VjB%T1Qwh?>#^Sp-$k<ofa;SM5j1h4L6Pt~%-t;*3OLciBaKiGodYNc*7?gejO><xc9E&U`+{rz#bwDS>x9+yJ}1kEj;#hoEdO2h-}Ve%H0>p8#s>H9a3MoAj&0qo>$zJF6r_n^#Wn2FQ@8Ft5jkYltutce8IZQhEU`9ixYTkDUqSb(T#vKXbKJ^n=Y_3kt1{CQ+QjfgaJQAN9@{XtN4jXKj!ifF(^Fb|W$y=@sEy3xb+p|<pnHpiyrg7n_Yu3F*_*|J+0FlHysN>|?b*AgS>N^yxPT1OjLuT5qo&63`U#OpHInUE-l26@=%9p++<7!+aDc&Y<f6Uzt#*rR(?#VdHEXk2Mp0|=hC}FZaxF~}BW&z@Kks1BX?Cb{tHU)=9s&z&w%-fFd=5opzQZ*vY&Y%J+3zXi+5ZFbeIdRI?zUtFiyAck+mArJ1P~9}pouZ_Y8fhr)q;aG+P^D02AI8w<}M3jyeu@msw{*4uAF)r2aUiG(=&Fa*`grk7iO<TG;<PGuPV>2c92negG83iOujF-6d=YUH|e!#74E34eKc2I{`PVBfu3c}T+;<emV9y5HMnV)5QaJ0>P%WnHzJ;0ep(2-{cmOkZvefeoy7LKzP<Qx@E8lM(zt5I*wA-Z0%cb;5AC<cm8OV0CRS==-En4=6p8^Dy!u-*q-eI3)*4BZ|E<unD7;%hEJ@;c;fD)TO3N`Rig#6yckD*tkC0HA%rqQA8*1^~LTn=%HY*45Yi8g_L+F^uM74rs7>Ozgco`7d=6Ek6a6*baB281lBr!;?W~SGXL`q=8&8a@I8rodJV}lS%EqUxjCc`N`kT)+Yt@4U`F9=4yk<LB;WR%G}DMNaBwQKZ9k5v+^RRZ~vFA29Q6N~VAC8Q51nGpk$WQ(g;-_RBiU7zCn4~u*ndznYGgc{sFP4`&kA}bZKlsxx)cU@fes2JHP$LgfTgm8ozo8cMiSk72ps)3RqWkx6*hn0Flr?19J;=*4;uRxQK?*+&CY*~e;@Q(yW8=TZ)9rmJxN%uNgBUr=c+eBZ&MpyjS;GZGh9^jh&0L_@mnP(c-kBqv^H6I!e$&_?@;T)&?kS;5CSVzc^Py9MSU&94Ebe#^g@<~x|g5WHFD(qi(FMY3I>a0l?!F*T3aPpj_z@FB>o-jD}1Z;#jB5?nI{9&)FL?L{(K{8KFI)pS$S@m%mHsX121W^;TET#}LNTVN##YyxBh(z^ufz8-_DKn7E@HE`s*~nzRMcSj1rpnTVM4QM5|4G+gUSs3uaS`}D8HZ~sz#I<23`+L|?%wWakiH4(is>fGc;#^;7opT)?rl?D!S1H6dky52q-4=7Xx<^1_|Ifeo3i|lONIh)Qn489OcF=Zx@AfI12~=sb3|hfFu^<Bzl8Rr7t>7rNt0;agadiRdI<MR7?Eqb)kYCNEkO3@o)(*!N2kog{F|2hS<+xX%Pq1{(yKKZ^UclLeZuN!Uq;MJx!<6&lk)5k<cN;M$P2(cScPW9&NB9cP}dJX{i*9`dEQNrD9F#g24J4P35_m5{s!KxA=x@stxs>In7A2_;%pt=rEQwJr!~mqze}bejCTTapc%qlw3Ja{XVIKIb_l6ET5A%=w<9gLBiw{Dd`B_MiW%}4cM%@9xsZPk@^iy_NtLQ<Cniy+@clbsu!!;P$N%J26VU%Kb%e2rAW<50sa4-D@in5y`Tpjtm*eAw18@X0yAma~0KMY({Tr<<C#;a}nhk^d!;Fj!tWmVg7&Tv3IzL7*vPZQ)>8#X`j*2|59;(Yj`7r1L7n2WTXK*5FAg-pEsn_(_*r+9tL1MA=IAAZfeTq6={71|g`DL&Z2>i#xq0~Q>11W0(fp>$J$}^+ujErHAUKGU6BMf`&&wo0Gie!J2F!U4}16zCfk+=I{X91IjM7C}(MV%4!jJY1lj&LNmk1}nv3CJp)vwNRJ(#VT4@VAT=RXcN;f;3$k*_6?w*8{z8mc7p^y534TI>;~>v}-rHBNEA;nCu$pfP+&4+{%<j{sf6d<AZlzh#URf=8NGOP8+4s7lrSZPMC_Vs%yHna{e4*M~a$xd;`6_(?(Su31b54H1gYk$V1$zGo@+_FOZkAdVBDG`Uzx76;mIT)%G#7=Qf4HBy)jSV|74$9O~DtJS;Y{x~67O55q=nS3)O;A!zy~%Nx6f|9>mG0Rj;TVj~WCw8-V>VA$RYTkgAt;mD5mZw+Xx-E^m8T3L(aI%#=idL!qo?F$-O1@)4ym&1cx;;pB!V@%NnP6@yYk!fg2N|@tk;2bn{1iH*pjr2s_o$IWr-yLT%_%`KSN%dP1{Yfn@s(Gtf>%GN%(IfPq7Rf85kSxPl=9Jx{q${#qc-)2C$OX_iv;pdPI?4>yLH(R|!E>TEsXX2x<uCv+klEa&0q`lV%t3Oaa!3M*bx@|}GdI2$`G9@&sVnbl=MFs7DtCejqHmcJsBj^gl}^GWu135%L*>d%%rurs;*>mYvF3jA6kp7^IF67gxj;g4NI7(s;fVqUdcGUb@`#po2H$Cr&`!u_lNo>-{AWYf3Fuxh$RB!}2~~q^V*Ey6)v&eY#DC;*QC4|SVAN}$mbc6_RZlnmf!gUK0*!>w>;OHI_nZ3TF<j9J+7d3=3>wYwbY|T}%y|n)Ie>@nJ~tX(%A)h!z`_<Chm(*@4n7uMvGyT*4Ev1`CM#$$fO)btM!-d|x?)c!T_Xfp*hccO{vAV+>)++04}(zSC}99)pC=7;Ja{C92TNzw2BfwD3W~58Krm~YHo(BZK&5bbCQY4@lA3}7WQ;Jg*6ZuPnX0}izq~yvtX6uhay|!I>$6^Ak=>hiru3GyDTxIHVW38e3XB1R0cinEy(1BAUfvOEPCn2pDfuXM))#$N^S!Xp9a+O>lSp~82tz-XL~n7l4nHoUtGR71LOt53jYel1vJ@$XUIc~;9t{>dRr>c2T}E7J^7vrTM+2k626`OUkfFgr?AR;9^iBaBo}mu}!yG;kbKra+%i(Z1jWOV=9~x*bK=UUZjE{vT%tn<xIy^QeD6owUDC0XI-9Q#9Xj^6N{5Ftz2&$KRWD)dSQcG!U?L8QY>*n{^x5*z)AM<D>1#R>virLq0l_m{Pv<CxmzG<_5&Mx#~RX5H}aQJNMM2|IVkIaF0fR$<#EY{*XGM0QE>Oef6OV<1r;@WC6<5!N8{SHimpny7Uw|VEnb!mVDj|4vc<6}S4^zhL3K|=t);$I5kDn<(OPxO^B38F#c8%UsNbS5TY0?>>Eg5seF8Vf;@VLdvwJqSSnV*q|k1&oJucY@_RYbl80x9w-cwyL@dHW*tjC1nL>HyAKv_+;2zc#K^NBqhN(+KILk^?dLt?9>T|41xyx3qkP{)rq!NL|59#{ztO3!^D9_g@<A@5EQT7Js4Tk3ux$aa4=%aOUD*>qIS!#qct<HZ+-<?L^(Jh%Hd@vX~FYRvV!6-{y{QJ7<0peb4a?yptQLD5FZl8!UF;b0$eZw1pq7n5M+S`0&J)-=TazTP+dwXO}@=9@)^uqF5MH#gIx%ebU&1oMmZ)}n|MrYbXXoj$yk2B<0G3*4n?{=p7szloBwz~(Y|&<g#(agz(RC09hURK{3pZt=WPBrYJ+1#T14PvmV;Rh1cKr@6u;RGgP?fTRw==Zi1JG9H_-bvYBi$GTk_b%liYsb@+`?(<J}o6iB9;nktCgtx3}s{W_4(1Dpj;>=bGEOVRQbDvA5vpP8+GZNEWCxx$meq5>>6u2?rZM;jCa4UAvU7XR9}zKL^WZ8(%U$<^B!k|JZoV-D^Ev!syM;n_GLke~$DY9FtkX0V78o<`tcLl9$!~e<bp(kA<Zk^F%l}9!yusF!Bw;$5Iiy2;HRQ@iBADrI~F<*&sL8RUOrOwHeEH8Xk@UrF_sr;pnmA{u(rI5YCFFT}sHSG?-kWRGjSam=|c7@>1#Os6r`wUpJ3739{%hW1X3t6w0hzri2&hqVor*rjx-ULuWVA!jmEB&4+cj5ppkNQu<E+?CyM>GXEHK?k;k7oR;Z0zQ>O}kF3e})<Ngk*^Dk>_j67<+3QJu-MzD2d$Hq#ZrAlb7U_cni3bNnAh*+<A}{Q0`o@jTjvef6{uEL=`h&hLn;Wt=rL3^VlJ)Aq9#QG4L*}{loXT`CO+v6KM51<vlnYzhg^P}aiGIM9ep@GGQ@G|_Q&Uo{u2G$^ouJ30%8omoz9``#OWRKxPb3Ml@zQ8KNfP(v&gRmj_SH`-M>G$z3TR(9NqBt`F{$^MC3DgeOC<YI#VfD$`yXvW+13g&5z+J(>OTuve|Xbsn=GJdvTR~OpboeFcrXInWa9`GNbvjt1D6Y$w3kfu+g%ncXlGq}CJ$C>pEf|W{d+Xt*oLMVh(h?b7c4H1Ax^$#)FnIvaYos>h7EQgy7}x&X07UxYD`j+B^sf@hyXN`ztC|8ZAYqRNmke_(L`PzUC(2Z$Np+0)3*)*>(Mj`-}6|A$&WpiFFv(IN0D&NlWBNG;__D8F$aA{U4F~nHl8=$W3DlaEjrkdyLro>@L0|ZmEqboryR^+7g=+A5kVRIHJh`$pPQ`Q(%bhzw_GfiZm6!?k>#@@pS(nWlG2n4MLswqd)?X<DIa9#TB%SZoH0AUG;HRF?g$>p05;0yfC4B4Ko9LAw{G#A%kCs(oM<ZOoV~~zBgGOc%%J5&(w&_*BjOx~lhk{&;<#h;$)@Y=l`k^K%*<Y77+EvpcGes9oNQ(;N|u!l8{bHZbbkl;orcZ4+3Z=lSY+?(CjpnEI_BzHy_SzM<0ero#K3D4laQzcczHgX0CO+^7#t{*NkkHPI84JZkPp=12^C7u1k^w^AXE_{1BnI37%31C02u)Q5C8`M(ojfZab^ozY1n9Au1*renI=e1UMCF(N+Zy=g#Zp}tdS>bFJ3pp6cuE!XzUuG#ErWUO|;F9D(7g3)3@BB4R}3~lO!bJ!c<H-2~+m$WCq&s4h_c{EePRs&~%Jh75zR-K~O!UQmR1x4=rly$p&95?L`ev(_am6=+A*#<NV5us>EK0I2AIBgO#+*{){!w!&5uKNCHqL&wxZymf35WLd}XSw4DAA0u;24o2CEfd8?C*C}!}S>nMQlWEj-Gd;EvDqqnmZ1w$ETL%+srlR@*dU1^dvfYbAQBWM~)nib#>^2MC+T)Z2dbx^>p8lVs>eQeYBVBRz<u~|^?X?Wor&R(Rmq@6E_e3nAOLJ-fu@VLM<S|#r@+#|Hs4eGkrza3YdmqM$psIRS<qjn4saMYl}b~c?)EVX}CtbafNZ_I<iMDohgLH;v;ir6$2VZKQQR<V-y`0fIGJqRTnmIw*(2axx_e)4v=<Dic6_Kv9(&kqhR>%Aa4%Nnes`Zm)t+C<H{^9)x7Nf79hC=ww=^=_@Q77q-AX?{x4wk_`!7VlUS0Di(Dsr99`PTqnwr{Xwjfl5taC*P$YXdDsM5T#d@DF9z+HmXgz$l<}dq;{x7tM+ku7Sh@N<hBZY+{<(($iJ?-rjq2iXWBri9>5y%Lq^Xq#?+Gd<@HP|@iTy+U&oQ_6Jp)TAhDuBA!(Rk(Bc`iqdwiW9<IEE>un@s*Jx0Sz|9k4!=$jLegFc`9Ph@ii56@>>P0+74O*2|&pR`3cC;Wv@K~XT%haKo@;~nU0)$B^qno5BhrzAZO9{_vL8$53(BO1zS4fL4JqgT_!=95b5au8F5V?!egVri^CD7ncQH@SLbnMIi{yY;Hfgpqab~Mf?>b#qzLx}aUzMh**H8fI>YWQ^e0ar9Yl1R;2)&K>9aog;E<UqLh?UYzj(UIHL_Bp$IK7yItD)U`nO_F?*0nZ8yw7fLi^~>j*b|Y7lBc1^#RTm}SKgyi)w78KdhKS_9*VDPGDKtDIU6F;vJ=}B4*R#YKj(i&yFMYm5OVrP%DMV=ij^3(*<u(*<clKRCy=y6t`1?TY<$;Lay09|*#F}O>)cL3Adk#b*5{xc@zxSmqlhg_Pmr_AWA1rO$KT>MLIFJp>Vo3+6`@jeM8QTZ3Gms%1FVU688}^YrM4?gz(TSZP@IzSk#NwR<ig7)+?+vJPCWPmIV$-Qsh5Yz8Mr+fT6SEvKYbV5ZnA+&oGAb4Zt#cJ$K-i{5D8`n+P$5VSxIibR4O`GOV_)0T8hb8?Ei;?K9ySGjA>-mxj%^T5@NJ!|S$i9hAIJJO5LsQnS4NUGN`SDSCnS>u1j&M+HMS?VHU`$r9cl{<p*^2=cp5Jv8eL8GRsl|bb2;61sHRuS(LGy%0$K7dVdk-bPk-IxDk_hnl?w##9=8vuO%zzFKTV|#LOcWxt1Irmp(`9tZ}U%mgLV7KLzts<g>AA$`I+Pw{NJILiJoe+2Q8S-_5*aCAkd<4bpg<B`FStT^xTp2p&;j5KZo5!;m&J~O*JD`U~>mKGIr<3hx5BiuY~m2M)k;T`Wj2a2+KHlYWc9w^xxTthI*9kfbO^PegZ)6%`8+P^sO1VUoc28a|D={Z<_#*O0n0Zy|~A<D+t!XNCMq~Mw_&{>?bF)E*$(<>e^Nm8d?PswSqJ7Pf0~Zyx@2x4;$Pal(cc!zvZwa#m%X3?R$<9M5s5<RWOy@?x!cLOiUb3Gy&JWm*@a+F+x0@j_)l~)VWl>FxaN}lWutRWcW>@xe2(D)K4*Gf8cT!`h-q9<?TlZiq+^A%ZuYWt)03&z0U1Eyi!da?EkMb<{Dxo6J(SX8poEWA_}0pxq_1brnL>nGbwash9jVxRqT>OPJ(<flXSze^)uSy*5Ks2hKK7K$0pLaxHrKSRd`QKJINMG=9jr$Bm^I_k}DzEIH1gFBdb7l<fiALC7Q~yjnQ*Sr-~HLS27KsyI<ONjtYY}sP^+8r^&%K$0$M~itb20!grqjsKTy%4s4e|NtqI+=jSAA8#jz=eLzW#U3TpScb__h!_pfR#lgG3J@o;Bdj;;^vNeu#l3gU0Rnt5MYL9GpBY5@c*yWN4*n{qvyyD?$B?UEZvndxHC=lLhOL3fgaM=KuPziw=LyJ=y1{4@nqNuXCsm^*P7y00(Ea87&t#523C;eSaI1^yEIduW+vJF2Ibks2q5z(Ygl_wQc%TYhtz`xds_Uq70cHb=i63n^uVIcG|l$AK=x7(Z>H#lV2vIZfgyw@xlslLKV2?=nMg@x|t<Vm=M(6M`lou>s~=i@U`eyI(PiafW!i5HfC-<kW0)7nxgf(-kjrPV{L8HEmwiRA=!q$LpQW})o?3|zL!CNQ*K(^aTba`+ARLHxEBBH(`DItaqXVmCPhk4s_7^>)eI=`9HHE;N@&2-(}CH{KD0MwsSbXg7|G%L7y@J3-qU!jw?QOil)qjsNP-q3lBkjHPW;_-4ZGk03vkH(3GqpyHmM_a*{FE43`XG?zWRn1MD9(G6sl#10fT1)`O$#O&O{+cFZ!g583RS4Foqp{odP@N+!)_112Px@g?*nMn|V5sY-}h`zu_dQp}RBkThfZa)Ew?XuW~!&&nJuIq8Jo+lRSWaG~IOw2yXXbfV5DJV?<H|D~`=@dhvFM;_ZbuGRCFpXKO_x_s+VXGM?g!Nj^KYgnK&&ag(;D;HQ4*2REfP(-fHvJM5+C8oJyMdO>#IBHWv{<0Q6$0Ij7ny_oI|(a-2SErKcq}B_M<JoDE&2WoT}O3^ydFb@3&AK(?hf1CMC?ZuWnBhIvYhA4TTd1?GT_M3sGkIuV`cl|UIXp8R42n{jM$1YNko+SejD<l5v2^jJ6vyM9<SqKiWjXq|EnN^R~GgGLRVQw)Dk-b(;3)p`vfG9$(V6nmLFlZTX;DUZql?Rx>GnrJFB#yP)$eVHYJZ1`9i9O{9NPD^@7lr1`_1+tonuyMNW$Xg_UTegehUC+~C;=>>`n0Mz@(X4(5gS2bg$92JL`HjHfs1V&x<8G%Qmfp^@w8tUy%LIsTssca|t*=aKdOXrSMvdC3Ok0Y;J&mqB$@Qv&UoAJJ3TRpq;kF0$(xMRRUUt(0)2yP~FQT2i+&m}8ho>v~rxC~B{fd+ZOz<u9P05PW68uPk}nyLtZ8!(z{8L5f9Lv@muUt>VOR)kcL{@cIR=K5d<UoTUG3zt)?|#6;8TS(~Lc4%3r7e~rEkzJ;{GWNVpVM=&+vdG}WKj5ImW8rJyv3aGu{{KPRcs%_C<nvIvpawyXPC1NA7T7&UW;|>juOn$^KijLYYV#OvZE=v%m1|*jlkzlBWM|Ce8LV^MXEM`}|_okunJ#@~v;jmCpKJenKu3yAEu&@qnL}3PrvXOYCXgJSOKp!S&MUqQSSTeOxW)A@o-m215!<!Lj?S1(nW~@y^4OtB$mRy6UQE!(0>1)P22(Hy^NJ5Vyb!bs2Z5I$IlC!K>5&|7#8R}vaxq$OZ<oBXL)G)9$HpOS1Ii<Zqw0sq-sEFo<7xP14pvYzThmf0Mx8`#sQ9KX^ZlR>nVAg3{r#|dZN~zo@qm_a@7L^-NGH5R9)rjtJgayau&Aw^1M)d&~_3$PGn^?HOBER+Z^SYS6NLw-7-SBBqOUNOf;RrkB(gN)9fW}tc724PScZ$`<x!z9zvmGYD6BF!cr2naDrA8mJjvS~ym2o%Bey$g(<)~mMkX|tDw9wxlCO0AY*_U;c(xHFgy%bA<#CsMCK89~SoR&b`R!9}E)$bZ;Cx>ib1H4qmZ=?az97?c;&aWz%9Le$04FUn$No$XYHT2+)Dm4S#4ateKy#$!shuv0EK@_(6(1i|R5;Cs0yj{*dVDoy07+7DHMzu*9dQJ4S*=ocWZND|Y!`cWZ@@cn7nQYjmC@#k)mp4LdA`YWg1Vx*9;&boYNU$NgOrP|>`CODbxh%|#S`SGRn8E{>Ec!Y;cu1Bn66|b@G3L+YYp<3qcgM5dUO@aPm1x$ZwzmN>+J_5e1skLYG4`@+qIEsqjXtU5)6<@J3RYOrUV_`TxE%JQwKpBN(^m)V^+=A8CM`AZ;i6;SVnoXvgA%P@Mfp|GLjVv3p1HzP4Q#+|4M5CW!+>Vt$Snz6C3|TYBAHy@Qn%E<Z3<)45C1BtXBFQ<=`Fx3v&?`S+`j$<uVg}&`qfPSeI@CGoZE3)VP6LUfE!{zV7){FF7QDVYv}Ifr+L+*4Xo#4;;}UQ(;<sDM|82*ro3?6_tYi{dHP-hq>gh;c2~n$dy1Wd0(Q<qS5Iv?{N~KbP3NM(K_s=lh;lv>=*pfk!+3#ue|@BZJ(L<N@};pr5a2)Y)BFdi7T>4mO}iu5E>14f{JxBaxm;%wgA?FF>S^6)3qmX6Lzy6~)==r8{IH&|+-C$|&o<(W3bsQWLNJyp!NXi6RDtDPep0^j&;U;e=bq`V<sDT?jw&eUyA2sb@sWqRl>NrwB7wkN(Ic5^2G#w%WS9Xf#!<r~g%(R12^*eUBJZcMowi<fVdNGF9jh-O<&)punIm~=Bd-awk(|Vj7#(OjXQfh*J|og7aakHfj8AqvP+#JAn-E%vXb^cch9)-<nrY?LS<)5(e>hmOA6LTeKbJA3O5A&!DitNe!R4aistE^4{b*FAoK>L2Rw&S*8Uq3WCupS-W@$<%m4M+*IHm*&v)lkNbYSDzpH4wH`ok2^#*{sLicoYcLBWx1u(Tz>TCch6jDRR|1A(G#(e%h|Y#Z^Dp)pc9<m@x;8;dE(Xhto>?<|wa1!TmC^yESXx1tt6?ys3m&uu3dhEy|p+9{xuOxD32A{iVPaT6EV6wYsjp6f(9A+{r@q>Naa3{~hn0S69ZkWQ?eb#_7D$rQDj6qk5R8VcySXE!MXz7Dch0uu_j3eHN^{AGfQ&LPG`H+22s&u0<*$`IGUABy9F^DCAt$P4CB=ne%B`#Sb94MEe1sA081N~@rt@3H`suYCn(-E;*l;w~{A<i>~Bv<EEbY+iGATDP|B6=-iK+yQ3E3jwJapZ%^cU&w!jPnG%VC#JPlfz4V55Yd$p7`Ske03{s;SbFmbnOV?tEKEu;3awU6%H44q<KlaOd$BnPPd}giuO`qSLK%SV+ke`yJovhFPJ@4j;@vmU=wjj-unnri(rT}+q|Oc;WMoz!989=8RA_tXR4Ur^H*VW72Kc*YjZ#o5-_J7v7E&3C$iGUqRz@Bn>k50mF%_<*_C%PLh*<+=v(~*+2Q{o)KtYNrH&BHk&Q@~NCI6;Kjcmh)iS*V6fnJ<}vc=H{@BU4XQL+#NjCPgq1{)jY%AI7IjNuCTrp|(_BZ!Bxf}<C^X!)-jptsu4jBb3%ArEG>&dE~s%y%(W@fA}qfbnDcl3DjY%Sd7jU|NS&hO1A3kC+?kMN5qNT1|K`Um`7nN7_TFCH#WJhgN28nN0=ErP~*wU)Bta*r@I+kchYju6|-z*gwtvO`p6>GCIXLvWg+9L?RlC!tPw5g}Fe!_Jo0(nkdUtA0)WH7m1dB%3Q{aMAOXc{_OZ%{xSjeaR~K66JT0Ow{!cHqY=>bD@YHlE9mf3I=E+YK39YtuOjzF7#B?{`HBd(uc-(2sT~9@m**bIQApnzq_3Y;Wz-Tbs>*pnzePb4`xLE9HX-um`fzE8wLdnALf6(vJoP+uGk$ng`tWCUN>HkAA=P-sEQ9w=ad^?2RoK@ACD{ULLIx&efie0;UE+O(4g<uC4<0Y|>@lp$uVX8=QSuNQ$9Vw6F$pM7|7Wr4tAed<Y<^~PLhb|nFH4HVkS=BJ5tN|0G-SxQTryM_d(uO%@G!lIExL&xfEqeF)U(=EaMBRb(Xs$hzDQvqlWmUe1#y)66H*h6ZJ5jym68#tkfJ=m)jmGwsrV*vatc6m9nfS)h;bH`k2#%*?uBHOC_@XK4#q$;@ig~a$p-8zVT?n{FQ(&*M9wi1+u_>Yl#;3L?EgiO6nLtnuf=2pb)W*01<|-;2Fc;Ufk?Sod3+w;Y@nDa=!V%GN_gj`sHGx>*rR>KcG<~`MHH7^dPT06Df(N2n@3QsML1Dx!$y%BMH^bBvAMHIPgS(?da5=Hg>FmskgV?1Q~>1-aVH4!6FkYm4G$N;no$cI<6%DjVhO0F@sM;8B#HIKrGvxH$9Zri$BsM0*%XTr_M<QkKszdr>e=g~-+!GUsAnF<>oM*_nAS>UAirSel4UP0AZj3NJ*f!C4uL%A=*m*0ZHHz0211khh`SHIW+y4h4@U`BgW6#vI=Iv@DSz@v1f~ouXh<q0$*|(y4=`t$R`u_5u=92v(EiRf?FA$iX!;s+hZ$h7ZM<)?))D|)TxZPMQoK)`{{u#SFnk12nsvDW`Mo^|4<wLAl$YHhN?!lh0f(qH(#bG-d!AzrenzeyeHr8=$SHd=wdL{2O{py^9PLQBl`CCw#I1Ki?|xrk78i!^M!-$@+dg{iE#bhp>IV$6^|F_HwJ`5ug<wQumm+n7K69yVnU4r4MinSIgb8|&mpd&%E%CN3P*OApKS>ZD!eMVYQu|dhcph=gHb!Z-GLwR`BCy?O?+x?$yCsz4$D$f#(WyO&Ec3N+>YY>D+i2a}e=d^+fe?G%5q-tDSc>KY8SIu*;{<_wEYy0XbpUPRd%Y#9I1+H#*lpC0U;vbCXCRz7yvk>Z&GU&pfQ}1ZUo&URM8n$gEP?eZkl`-+Pc04ne!_I8eLknSLM;KIx1fmX<v#kf=#6QRuic4uw;L{&k?zE?nL-dg1-jB7c{Ee35~f_!8n=N8K?@`fr(fBP4jWEE$S<JZRJC!K(n2%kw#9i{7@nFF0D(7*2-qH_dJgYb99=$>WccD;hP3i$T(F?Vz1nVlQ!P6WNe6K_)*aSk-8Rr78!>%wnAQTQ!|9*VpU+X(c;sXCdGQ&-z%>^}z(}srj&!Stio@>Ksf&;E?jDcEBsdhDwkSO$Wd{hG#NMQ?9yj1yx6ZJ<lY@xST<d>~Q@$&?8I~Kjd<dxG&Q+{j$7x~#Mv1sXMgTMYg7$I>E{c~?!k(citg??MGll-H2dB<5KO~vV4#9w&7p&GDN9%wS*WzHu1XKww3}l7UYX@RFT|~6?-);a^tHj-Fy2XEtD$Zl4Wt{~huRB2Vh%M3$&C;poJ!F}i+!x;IQ)iu=AzLaqSk?_J3wB>QzSp%kCTfD;*WvLu44fxLDcYE7&xAu}Xq+qkvL6jnCP@@I>vdm1eX@ThjPwac_@sDl10?iw5CgyHqv@I%Ff-tLfw~>H%DC4r(FY@b&LfJ7?0+3D#exwyR&1hYOC+tbs;#YPSfa%D@}Vy7N*mPSj2u8Z$1fEZH_%xN3giV@0tBRj*LMEwK2OasGvxIGIZj7;5*;b{RlRz*Gj+5rsdJ1UFmUSa@pGmPW&=TjXP-aoh?_cgx|@i)8hTTZ=7&8m8w}DclTI{m&)-JXcj3a*4n9)-;)J@IwWHIS<C`CzWk=`mEat{Vs?*$n|2@NcZBJAI?%h88#fJ6JM-gr~BhY!DFcq<6R!gG%zf9F3f|{ckE`&5`$D8DNd6=ThE6lc{&U(<hon}Z`2hk#4^pRzjej18wDx05JJKnGzK?q2#R>1ht%2f8%{X5Qb<4?OoO|Laqxk0v-oHg&R8Qa$4ZR@i|Vk*cum!KBF6S52BAVIO5-0l#c1b}0eTI)$T*HrFMhpkm+rwu^@fZXO%lS7n=dHu4uqPH@9mr9U(IFw3(a(zn3%~d)n4fG$#b@M94`O82pN9YBQ&pnmxq6r(M(e#XWhPI#(q4Imi3zKqzBGZ3oXk-mFp6!BWj<^Kq5tK&VlX;O#6lxK*s`fRlqhi`{2By(Fy5VzNBsgq1!C|Bvunhu+LT!F=@lgJ4d*RMSli(QSL;-VIKRb2JAYOjv4az(d>Gg7H4f=P3^xs385yym9=0uv}qr(kfuu4XnDE4!q!23mM9dvm+<NxcdUN_ST$)qHA1<&*W#!_6%aj=szW;&pWV2GY@Fr?Y$3ypfG*idCFU2r<ZX>CxtP&XE1&Jts6aikLN#tu9JQ8?^L0q>(~tUvmV*x&pStPnGbagGAc0tGnZkPH8;IxYf92|djh24(wwJ(IYTAkCxgc0tkiDYt3sm*%)9d!WC{$btiX<t4hGCt6bozPS1rQ9nc=UKNV`@TjFeU~!hdwKwkR3w?&7R%VhXCZ?!0)kn0<GX1f>1?YdIJ-+p)f7nN$mKr_b#hUd7>`p}SYi0PMWJB__QN{f+b+xc-c+~;_OZIZ1fgOYeCz^~&jo)U*eYe|u&yEfQ`64Tw$AGFK7zW@1E1;Rfr#>9=C4FJC`L$r?iZ2PgU|lAVdy~VmaRZoizT6(=I~dWoktGErHH`2w?*)wvL+D(prVdr3T4qll)N#USQf=AJ|4Qnm@~hEnwrNds9`r;}g6Bi6J9puG=qy0egWg<)V|}5-FQ-f!&2N+~)<ciq*oMReK~%$L=a}QaAntJ7r7W^&p`3{i%#1om8{2w%5^N_XDeXqWDFAz_eWnVl34)z%ASkZec>Tu7y8^(gc61wN_;~uq?r`l>mpjjOcmhz?k&YN3gtF1vkUhT3+1goWGvtw{glvBw@LOCZ7<-q+KtVBZ3$*WyA<E@o**p|qo*IifA6%C4P^QliPq5KYB7ElDMu8S_PN)ROe4%|iJkhX)Y;JWEt6hI30I?MF_LR}$PdxU##fB*FrsGLgBm69O>YZ=1?lbcjvikqU@gRbEpei7jd7^NDc3l@iAwCKbDl#fpy^^SnQk}$T1viBpQ~({+#xe>PT>2`+sakb!6FCl9?CqxvDZaCOf0Z8)YxQu?cQ_d;?A6k(bj=k?wV8P*N0<xSD9I*((8gKHvT?4isjy~1RC=vXGQC)WOkjj5K=IqSHS-LfOiSC>6;UjD&u*r4=X>3<y5ZVv`0|C+evm~}QscN{Ve9udMVRk@b4?%l#ME#&T^Y_`9D~avC8J=zKuwn1_AaaidfH}VLRQ73r-if)w1O=JTjE>gSORDWhnI+6N1?XG#75i<%e29erKwJAo``tDZYObvnPDQjelP-ZUPVd1VjaXMRS~#_VcUUj58uaa;%$5oij>?*nUC*9V5l<LL;14zU_CF~7YY!0%8=|^1m+VXxSVpx2Fd+yx<F$5S6eas+<J+qS6H6mZ$XZ2My%~m2JKI>wywaexw(2YZZ=iYi}Ajvj|u<Kh#%@piMkQwo7FM`4^`J9E3<9skK`AzExv~lQ{UJNbY>71BQ_sKA3uY7r+OkRg`E7#PZrY4c!WtUAos;>sr{_5qxb{3ma=Gcf!}GuU?iI;?442+UL#cw>~-a1*DsQBwE_n=P8fI>m;1-U+np_3@z3|e)rRb_=af&4kk~ia?W1)p7!4aoR9kDd+(qTnnmd-j`sF}$DS~E6Ll(S*N?O;sNl1ee__EfUFAIjf&1^>hG)&|rZVC=~dw%=vO!+h;i6%vHBg@cY0$qPFBDiIYe{S+e{}p~yXc_m%3|`$;0>2M4+{^JWN*fwQwdwFyCr+6OX?2MVku|W>ul%S)-&>VQ_v5l*>;k;vZY>U%r>?y_AfIvzF{fJBzGUCvZwb_ftkOC<SVh#XrnDnP#xrfe<3(7jI4RPhtJ5QPYi~M!yQ{B8Y+81;)EXw8%qi<(ocvAzJBV52W04*Vpux=xzn_*u`~~P->qH^l5D*<4un`dT5P`Q)EbwYD*%uvpaAZo`G);0lFrr6n4y&*#@3MYz$hcRanl}wtXL^jdf=f<J>=U`PO5UmdQpE>0Bn_~8Z?R$28|zD$aw*1y*mV=9J+E2kt`19WFo{ckJl8(5BDxj$_s8<OaSsPbLmI*P?QZ}Uhs>ctGZNcM4F;;Jm<618tSdVx4%Sg)=jsSYigJL+O&!;(Tg_><alKjabnfOr$rr%KlXRMp@}9+;tmEn`2TH~W%5^kFPml)lQDtzrPqS}<V89Blf=JcfHpvHNJsUzy?QW~3`G-6#ri-C*?PHY_iC&P$$b4uKYTaLUHK~NBJ58jSd?iu~A&o_*{Xkhb39WJ|?0obj0j32n<QX#%IHm0eJ6+2-2i@ie#P(Si*oxAsf=?CLf^8=1A>k)^boQ*e3jZ`XM0kuEz@7yPR>_DTH}H_wc7WY9BBoeozM&b9NT1@V=sz@AEl%@*<SAXB4fu9A40i@ob3fcu?LN|()8yg+q@2Ziv3=q&9MtTMQj31!pL*Rlu^W4=p=&&*^lxoi$wFn~uUrBiPAq`LXMRkqfL|=8Lv?p&(O_1vB)AyGe_%h9|2Kga+Wa_3?0PAOup#-tM;%>R9G-Gxki%iUn9UU&P@Fice!()o35_#l!@CXXvL*Tse!tG5gMW|}Q4Qg~I}h<TJyq2X768B!AQqCLtSgLS^^(Vud2**QA&y3JMjQ5i(Maiy^a%9$j1X#Tn;#Dq<S@?4_1v6xt(%PwbGe^tv+bDIL{Cx0erP1!9=^gW4BJ=_6B6=fyj`SVWVX_VcUec1M54E_w1bYacuDLAp2FJ>M_Wbuq_-W7)5d=|xur|D2L=zR{H*!7d+W#IFP?+Dqw|D<%;57!+PZiC0dhb3@6gWx69tO6N4}-XLs1uOR&wuH7t93Op&~GcO8Qn2N{j*y)eFj~4P8C^D(Zc}H{TumY>iV#FhxVFDKO3UoX&t8o+0_A*X3_&+n{Smgc#Z!Jt~r8S0+iO8?jPwX~m2g0Kl9i>DfM50LY&^-BSHqZ*b_MK)~?cf*15zQ*2PK&@kcwQ&{5R>Z33V-6%=qW|5o<rmzUb&voSA^qu{eW9OtoHTy0SA>u>JH2rHr)v`k_X0$(q+MJ<kb51@T)4oq>R1oKmjiU-#DNzP~T?1gV9r`fLe(6Im;IZ$2oU;fu<1X1Y^SM?$?X|3ZL1UA<v3{n3>4wESOW<`bEx)n>>9K@ZOTj*u5RGc+psDax4r^SZOfFr))A-06z4MohbSJ1hnqE3`<w1xF+<sY7XR0qpF@$Qyf23N{u7eUE*x{5D`m{YGm4})7f?wbahz&VFAo77G0Jjf%m2~r=@crNTN_I$9)j4Cf_K>ii?q;N8>Risez)-_r-YmRwWu3D~fU1Y;o~gLbI=%MIlh8qmfL~^Q%^l3Zu+?R(cYgl?cM`EqnT895lDr(sB;v{PgJ{5^cAbjA31|hP#+_a2l5ej|%7JN)kVF*^mu~`z3^>w5<CALBMPeax7LuhW7nuQJ3vlrpvR{&+ckQtAG;;*+6d;8Rl*YD`AG103klMU=u4~*@rsJ|-sBYkuJ2ZTLuGIWOCoAjXOAY=+A4a^WP(TQ%Lc(2DrpVVYsU-(tU*lNz<cJ~hSTv77g4PseYm2CgcgJs~TG18rhzl4?O2IG`{}Q;Jds0cj0!5?s+c_1N4QcT@25fK!=F6w~^Co+v_my$pSEwB^vs{8A&?`we3G=<}=EK<STHP~otPs}u9U@U)>j|sTc<^zYcGbkS+hh`@!dUVY8UjKx9`RYj&}+f*#QY5!ZGwRZ#g7|L;GDv_rB?yb$xK)Y;Ky~vMk91OX%)7uX#2(F892gSXg{xDEE8ju?A>5c5CQ5x@T=czZTBCv5eokCJjqMcrl8e37TV<EQI~|~JzHxnM-4RM=5=Ee><}<m)u@K8^NDSC!={}B7No}V?+=u}-23k_;>l_=GTi%TXy_lkC~s4*Gs!Dge<%v<l4^pM%Z5dX2nJ$oy!FIs-VXvD2zR-Si3~UaPH7Qt3|-8=e~43xpu{si+lQ}=`v!T4z}==jGa!ed(S&0=Sj|FDqy?v`@D{7IGrd6%CH=4)#}HkY&j@Mq10df%mPE|R#-wPgWEHRlR*I>c8WSkMGp=<%0=3t~xvTN7MTq1%>(dTk^mbXZsB{Cs3pS%ijVhOEn&fFNb;T=_5vGAI->q#uL1Y`Q|0wm?oqo{E=~e5iA$Ua?oxRZjx}Jkp&r!EV<uy3rS7Ep%m%u6PWr%5=*aKkxw0F)y=Q}_D(>){tIzh?jt^4U!?11XbZs*A2o@|>p5==a6g^h`{>6AQI;7{4Gj}ujRwG~L>8)+c!nrZ$$Cfw@d=#DTw6<%Em^Y^2z?2lU3hD_^BauUwx8_(aR65rf_+sPw`sUC3Gl;0&zhLvLB9-!oFg-I`^MYV1`HqN_S8@*?g*)#I!fMJ3fG>$_OU~9kTtawV<|9DGljszLGNa}4!w@|%(NOj!G6?~_Q()NP!Z<>uyS^h|XUTtdvvyT~$5QZTDTQ4pmfHnEHTEgnne?U~!!0?1IPxa}Ht#Tu}$yas8WNBC+;y9RnZ!C3<eVPT#u>5zJlQtRfJ7~~vA6^SJBR}yGU)9qFk4NWSPBJ;t{X<wA<lQNPNZDgpjXhJ-*ip|Y@vz>b!_sJ-GFCG)>2Ok%0O%W=PCH>^5F|i_>e$k>LJ$K03>!-BY_1MtSP;SwRSGFPxx<K>nJroH7~rCRSbf{L&jZYv;I5q3g?_`o+t&70m&z1a>y3a1AQR3~8<X~Upnc)!cu3(Qo*!^T`c8mbPV9plC}Bf$`2pyy|AnDI<D%p06<I^5`QoW30=-rKrp-~7A@o$wyeVlo;7T3%vv$D2H^y?RFry9rjiXzMp(_x)(uYtx0pz^NmlrPY#T9HuXfRbS%ZA0gZhmJGhL8n@YGz*_<bW#Zan4clb?;xKKrY{dbJrk@%@MSl?;0rFr*wmUW?YZeE|un;WGUZ}-&x9OF(~#xW9w*wkOMIFGeySY^{Pjz;XF|#3Pauf&{pN!g1MskXdg7ZM!gT3NsJnl=@m8<-CAffHgntsc$q}~#=G<Df$v$>awW;-q+-h(7MoX|6=DrsDgH{<u%G!NF4#b(4Qz_Emi7bM)MqjLIIks+cX!xtmeJgTs=tguzGu8QN(3~-nG!|z3hk#Q*faP{sE5aUSv`8WB3sO^%n9{xCj(CnnR)m{^UZ@9MxFnZWhSYxrx!3r(yu2}@R*Ee)Cuk{K-!dceN<Qwrx0R)A6~>OZ(iuY#mvhZU6faZ=^<q635qI~gpEOlB87Z2KU#ud)MGI`U2-DHbXtDjChq$PnIU1{79!$yt6H5+ZNSXbptXz>Qr<6?$6%JN|D{#+OcOTrxC(NhN)1&qhaS{iw_)kSh7RFf%#tnG29EHn6RT$Dq2uZd-xtTLBZ@1H#$Vh<7%iRf_nW0aBA<manT}Ilc-~zt=wH9r(U&q}A@g(#0x~*Q38tpfOCi|$3lYn0)ATO=dO(VVcq@!Q@e{BDE`t3LD~#eF4E*FyFO<3%0We=4)dgSF<HEj*R&L-~{$v0k<etFh8$SoL3$9FDMXnW^5cHJp%Sn-aRx8}_g&9Us58*-1px=YcgM&$IH(x`RmFY1;yK{!ja-?6lYWe?Z7TgBFJ@UR5uBoZyS%vtZNPJo{(d}qSsP4qyu+h0FJR=TEGnnVThjkl%rzsB2Wct;Q8^@@zZERG?o9pTtF0k+cA<m)AHdnZ=t(KY{_!QFtQPG$pP}`D8fxP$E(1#$0viIu+dSl*)oS2Hvd?<y=WOS|$6Pc1LDBuDndzKvG0o;M&iR^@S$G0Jnd-SH-Lo2v<AmownJCZUbEU1xlh1gWlwPv;Gl^FO%En8t`hCeHm4*)R&#F+k=!6gU5gsE;4#TyT{2xDvwg;yfcMpM}3ryPY<e#|63meClc*!9+L6)S>g9I_!1=i$ax!M1l5KUAI@!-Qf!x;(L0x?sR~Lp&K3kK-t?QCJ}UOmOP6bK!XPxlKBk#P-xYAiHPxDXONK4mpX6<k_KJStMO_!^z%Zu%;Fr*i)Z*$w~C7Aos2M$~dpacJ&0_B;?c#EY_)K5#s$G8_b)Ebb}M<`*Il>4;*_gaN6yTrBDK4X@x&SXy2I+q$bh*uYy28KOl^qS&wTn0|sL=TrqUWN91lzmrR=`!Q)_xkTkh3g1^{39MN7)u#I$N+ip~R71V>{Gh>T<dir(7LP~J9`m2OmO|P&grSBJLI+oE=n~EDGfO|QFV~yWkaEb!JC{K+fHh@ndtF_PP5A@QMp#B>qf~hW=1diptt97|yhBh$q8?ToX+5vCt3U}vn%`~9j^|q<a#fgz%xSlQHUH5(V%HW0rW;J0hK`(FB9RarwoU*sUFt!ZFxZslQND=RK6<ckVJVVI|ZD1QbE5^R{VRrU;k<2x^QLM{)0CJZL!;sOhlCAu(uJ;heMl4Y-25>)W*fa6yV<+n#Aij+ORTfc-Fmg(|{7gpB>@BzPo(%ADtDCI<Y^+)VeBjE{u?7K&s<IR?!t)a+0JRaGQ2-!c&QAyEn<6_JXig>*$4Cn)>2(?YO+e#r`dw<q`+H-1y_;|@`(LPOL6Ly0nw~ZkNu)(GS!!*`EWW}26hEsmucUl4-7z;*MNq3R7k|lotT5jdo{_8sV@CPFKx?Np*`gSi(4Sf=rZvx9wSdtJ;VX*+{?^2|v8y{)osT}+c5&S&(u-2Mou}y$Q5dWlddU<umWG2z485gRTGwYu8BD%XXJLH+X9gHH1vsP^r@|bxc$kLpp-v}3?*jt|mxdThCH%B9EX<h%9|vCdxN-bl&zK<!kLDNOMCVOl-1Zft1f4Hd{rYYH2T0LY+gQtcf3~mM9-9gx&Gj>nB_GOO;g1J_7|L+Lp5K7YM#@i$e=@8JV9i#Eg(cyq-oz)3<OP7(`eR_@j}QdRhYxiLC*|U4GA*9Ort&?eZtAXOv#kUTA8ga&Cn&yz-^d8v<1CVZ?lOq7uKlRISi}2rqmDg0Spd(tFFX_(zXco3Lf@B``5&kcSJL}$G*dH3pmO>|ZQ!nU(`Z6iuCei$XnHd|f0K&l2n|}XccRimn;l_R(Ti59cC1h@J?(G}Z3$3_zqWeT?5vH>tC`Uen-YjjX2i##z!cR;;v5sBYE7eosDdG9S@-3ow2dmJK~fBoNQTFm{dWh5zE6^KIa}7gtNUz^={30@N8~Xn8^!f=u#ybT@B~85sDfOtyB|eAOo`-n7UFRT>U5%A`!>>=3VY?dlDqvy`vE+KXS%mAC9gvgOb7VuD2*xRZB)@$A4rw(CW!M|h=l_TZl)zD1wu{Y{l4ws%j7KAq|g@p?~JM{_+<h1+@gpjNUfE!HtBt6k2o?J;|7JkZkDvWUR*Old*H45_A4DB5v9;cYj$8T%7hc``;l^h2mBRI9R+8Incm?AzsBHpi$6_cM=%lo8_9g#dw_BaX==M9y(xYy{<$st+-380QMci_nAf5OAgJy{(dW3vlme*%<e%m&ih?&P;yQUSgu1v?l-=G$^Veq1Y?O=*yS3}Y;p;rQcUu|#2B}!(3JF6J|00Aenm{QX!69r8vrPAD(_Ql=t%*nSR4z_tn<*Bi0AvL4f+WMW#aUUp&ec*xROe&C{N^za3UneL0;aDb#MO05!$VX!(HQ#fxC3(%O>;h9;^G5B<Vn>2RRUxbn)p?KUu$kpxIP{CFHNAeA+hN{RWm{CjN;+x=@_U<4pnT{>e{xooNF>AG04MEixV(oI`i2!Db0J?xjDS?5SNbh%S$97Ypuvy`n*{{Xzxyi+S^o+jf7G_eunMyOj2ZLOAH!$$Sx~sM@x_e9Yg(P*o0M`omRxdW+#&4j50etg^8QsfqOiFNC!~Zy}A?>U$c1e_mQ(|810qq+*&aTR&$r^u6V|&`$!W4?QKJYze2~fqg;Ylr6`e;d^)%({U)hcJy`S82+x_A8xlQ-BM-Cnm=}}@hTNC_d;m`0f9le(1hlc*Ccp`5w!dOcXNt|DyX?_{Z9fR^|M02|>bca$l!s3LPIJY7psdGKEcfa+eA|=H$~94h((vRDd$tSF7ZfO4OA38jLeM3srKkaaLun3z$uL7^R%aY-xd`51#bFd6Wxvbd`%`Am<__xM;9rPp+=>^jh0=v$08s({=YLpBcAIBI)<iKqV5RpX+VE*tQVD)+7x{Z(rCie0iOcf&#`a@H)E@(Sjd4Ia0IN7TsjsT4s`{#m0QPB#q5vQPNJf9F%p^kt(NIK{WDSkCwaw)z&CJZql>L`TLaTXT`Tzg-hY%VB5Cq5rtrj4z7+ZC<%&#Eqi(j5>Ix<eD>PXk9FSn9-s<piPeOJl1$Gv}Tndo6;OcsSHxUqq1={7d>EsxR1lA751jcseC5SHG3{7|2EI_r}+PWsBvina1AG#Xs!EY`>4J@0LOOw}uXnHU|LHyRJLVWU-d(-`7V@qPcb-qAPOH)Um$#N^AvUY;W~B4*ad7XLLG5~~mw)p0ve2-}C{17aK^3Bxc5RX`#_@Gh@&ov83ktPZ6*I!GV^U0hfs%Rr9>hI=v@2g+1buqzCR0kVz^C?cYWxLjeRQwJ?w)iEKmBoZp;v2b@28rF(z#p2~fhS|jT=`Lp9HUy!7sDV+qq+FMWX*R>s<F4VngV-1OK@#Co)SOVIVlWa!Ai^LG3@)IK-N)<GN#gpvw99q@$c$)nOZtyn+^!{NbqggD^L9nT!=!0!OddS2=)(u7LXx0S=ztF&pb8NQCa#xjCvLmCl1L0X82!VCZ7yFE{lijDhC~w~^<dWFz$-7jR|evOZCZ`AR&loBId6Eks0x#=Emh28Z6BFXsgkHC8?yPLCD&F8)ve1@r|MCGG>fQ=!tr!g@xqG+jMX_Fa+^eTbg`{5WYPBC^f%|>LV7?C63q$=7civ<Ll1Ty3<CoLBk4<=ay+@Z%C}RS^w+Ah*>EyZc{d@B|6Q<P5!?eD8zATc0|^EbI3NfiNhyQkqgk5~CZqBI;UQw8*Nvk`(IMg-3>X4qDLa}DX3n!fP#?^P+VDsY<VhLMfk+kzJ{b$23=4HCK%fqg!~sDbJVby-m|+l+kqlsPAt53}`jCOVdKD%#fHF8FV7|)*LIfHLfd-L|j)c8XazMg`Ibt+aXkb7hppOqrOSuu#S$Mbd9}p4?3DLlS$Y|b(>J<PoLL*}_1VSZAM*$)@ulLXw{j}ZHPcMHFZ=t#`d%l&peEsv>5!X8Gzg}GW$EWGH>%UspoHza1eWhY1Ub^?vX8b$+PWOfRxa@grm;d7Db7x$;hPl|Oy8Nz=oxikyb)qKrI#hmMjhXIv{ptSen9a@Cp1OFcV;-U-=i%yKyvvC1i;4J`cX{dB&YZeZJ^hdo58e9}8P_)F@vdFT@42!a4HtT%?_TQnKdWPQGA8%wCF{SkCpNMt-rb>}IwE5-`daQyT^u7gNPvMrB9c&aO<sK`VQC^)TlH2q@<9?I?s*tM5CaUABEYZ?!zL@1-PfY)-qP-v=!kIf*yw;jV}l2ZMPo961oV@qXyx?NAxOf~#{~!?OgbbKU8-?Z`XI@$0o6g!1y_8K1r7}Z8ccBTz`=z9OC_R27iHmrMAUbdi)DBHVnEP<g$F4kDSa)ru%I9YB543ffQ|_PjDj?Q>wIxS9s$j-t3Zmh?9SOk+hga2x#LU>3}4sHJj<khnVhv@Ifmrw>)0^3n0OFDAOaym!2nC7LSe!%G%tif^)5n4lA0<$5sr$ecsb1|EqK9X?8Dr2#t2nASp4E@Nlt5Y98YgTLr9cvchB-MPZQ<wocV;E<Z&`25H5@@2p6&piMxx#Z~;IBhyesynDP{7_Kj5i!pplC`{Y8QXtX9CeOnx(`<pDzOIkSUeO{EDXyg{P>^_5w)mgC?Aqy)a67Apq3?)fNdYn|E^!u|!PO)8RYW_~HV)As_I`q8hcrb$%maFzqWg?=j+OA%U49|p-1tvZz68=#nh_dCx#*Y8^s~eTl&9_t|iOy~5h^bV4b$wcvX*5~o{Y_SSCSQe<F#`VF#*nF#T~x(Mu11Pll%kOw&kM_@NlBtjHt3{8l294LDby524p2^CB`f4WY80U*qkUDYsOK;MDR&`7g`=T-r;f7C7gi02rESG3BgsOd)#iwG;!oL%TQ=IPum};6f3y=yG_fpZfBefgrC0Qmj3{i0n4?d<^t$Z3PX4{4XtI&6^2yV5G8~Eh%4NrNJ%=~#6E)-eTUX6BHTo_(8La0|KI7lxnC{BRy`EthTY7uX{~@xgb3&NMpR)8``A!d$5D*xRlxX|tJsHqJ9Tgah?<P5CB&9^8>sNGNSNYq!7g4<d<$;5XWdg-P0S+ca7K?-l5+qnAP#jQ@;2<KQL4*dB2`(5Q5{WDo95kRvhzNiHVe-H-KqMg=V8TIz2?RWFAR!Vts1UJG!2tyckp)WBAc6!0EEES(B{Cplp<oqQ@W8<X2@oJm44^~`uqX(WNB|R2#KD9}6tPfv&_I8cb}RpOM`ksQnrg2$nZ^0G%NK5a&izK?+%DVo%=y-Jo0TFh=G6P>or6zg8yNzj5c;$FZqE|0yS*_tKl%zHKZnUm@~(3{PkS*_xg}iu@By;rl;5)t))zqsdU93XJ#k$9y^J-UJ8YgpL-Hs>AWB!8)shK=-S9oOA}J{c#gEp=iQOC~>FoT^IjtgHj7U*m<XcS!T3&a0x4aScR<CV9y|9}`J+Vw)Z^GxA{vE#|C#3NtB+_Hav=;<AE|sBKjLeD-3xN*JIT15{j2EL)c-gU#ZSPduQp#0LME3M&&SRgPtiRrDY)UABHe5uImP_R>X@$oQT$`Lq+4ftt%2aKSsg`{^?j`dPIWe+KP_I*A*iggJaUp{HBYgl-yUPn<zZ$^EpdxmgpS^OaAZ1-EsZl@#f(J0ArPuL1Va{vz)66)?XLkT(oI^`^{oH4gzM5`4Z#>|!&bcRXEgFC2sYjHFQqZ}zOthkvTZ@+ulPxut^ih0Rg9IT$NIWZN&G(LzO-<D?J!FR8om>urNb-y1s(VJ4NwoZEW@s=X&ib0(Fk{YNqO(QkK0^lcXcQffCNagIdR)?|a~@2w!CgUDU-xY}>-HeU{1tgydB@3@C@D^1{pH9F@6wq4xDzR!uBH>lPTO74va~+_%st0;??_L1vys+6MJGo&MhTGvB9<s(z=XZsb3cop+eD4$llm@==GN8UaM3?HrR&`ef*BRl+gSB@SFO^-2|jCt>&($DT$!<$8A--rrCe|&=Gw%~$8bnsj$!0Y&fXFq5)KFi;*+begR#~4ON6l|W9i~$M5$C5l^#VSr6lKbe)M+iya0eW66}0kkk@msP}-2!;`y*2PMCt}Dv{y=vC6rJBek;;@zfVDY;_$~CQhm*-GktGG98=^Q;Jsd(emkb(&BkCGNtVx>CnM4={LH+q%NtTPI|W=>ow-*!o(-rqrGT)xW_|=kwTepK04<c;cqq`_lPelpQYo$>%r4}oRnxJXV*DMk!-1jdpsT)78Mc?-Hb%xyz!Co7-2GZKwo~I=1RB8>>f{^rKyj?eC6Td)DUMw1K7vNJn>2P?<xq}cwCr%pF21b=cM9N<j>1Y|9|dT)s&i_kiDw_k+<i4&r5ybJ(#x;J(-=%+p}Grxz_j<rcxfGWX-fkJLLO~M8`>cci5h`;w;rZ>lWty$|Q3Q0zkUdT;2!Kb27FZ4=vM<{Uz_BJ{firC+V3s?VRJNO$S?l^Sq7Kky{({I=b>v-S#joqEb$Ro+NoRV8vq*f-w+^4~Hb6kaSh<X2peGxcbp`UHL6;I~yfqqCeKkt<>4|(HB#4C-aYHFBumTCwdSF3}5nuSF0_iO}=k$N;(4pd3MhMk@TZ#F+0BM^@{m=8+OllDtkj>XU^JZ|4k4RFJw+znS4bp$}bUeU^&{=J^fyJ!E98Is$RD-HB&d8N=@_zli5n9E@s42GtaM6O^(5shI-KM^EQPq8AG?;b*}WT*FGuJ^zr4R6S+4K84%md&8n6AYf5ePjpnvbojY~yinP+(>AH`ng{-^E+wK#su%AZSYyHLjzRc*)vrJ=SFMe}v$;LG*A|{nIpsfzE0YB4p`v{HrjNVUS-W|mo`k{Kv8Zf=qT-MWG++FQd2RT*(WBxuO@%i=kv!;g3sY};T-RB0TVhq~glh~zg_mhf)bEy1L925s^7&r$#&jSxIxPJ9@sh2xS*IQfBGhSYUT2J*VAdEpC5JnS%Az3|3^<X4IE(G>r9<qV9HNq<*`6+Tki!5B9G-X0jj!su9q>xB52RTp$q`}%KGMY@vOVPSow7yk~U9Ilg-E~xF<ttAMiACk=R>t#5v2GXI#-st#z<?stq+aF(JNfXkaq;jTqwMc)>QaA<RB`0>FCCqvCdGy(!#AKs!o`!xT~gJP7}wX`g9$+&kC!qi4CfR!yBrfhiwft%;{g%UfC$N;6rsG8Kp7YrBn=2B1jGSR5g11UVvYo3ec1A<IHi+2pLEO0X*)kuiyk^YvYuAbc{Re~rEBV);Vs;(>;sT-93xA#6N^W`q77@;*LyG&<Xo<<&?(pWX_>)?QRD7TP#_#&c)Yr|kA7&cN)gxD<|VONv1_C4igYpN`I9=K5zfcj{jiLAs746~M><J^=Xic!s^Y$fveD-HeeUa`W9(?+kWe%n#_>QJR7Tcqm{}x~E|k|s<9{`i$S=BK=~Uu5kLl6fM|!LiBE1m=CN@K&qA{k!#TInGq{<{&P{@UZB7@}Z{f6o0%jli9D`AkBqB1}XNl}OHIH@gkS4Y0qTkF-WNQK4Sa;KlHPh4|-ctKZTe@kYpwB?_l6`thr(bu2*+;z?~Rh{OY8Sbr={t2~NlNr?&Q>Izz+50V{`86(u4<=`JPH=JfWj|(Z&!O4pf$6Hx4h=1(4#oi?lmKv;Wu#Y*<==Qth@+v*PvrZscm0xH`}*g{!XuZL@;o@%rwKr=9jC-7kzDWWUCo=5J3kL4u=DekGwD9%QZGcJ2n`|>t}VSrl>ar>ryb{=4_%B6l!)T3y}UG_j|po-AsRf^J~85XVrw5Bu1!3(Ui0J7xH_xH;o&fuWTkRv`Q6vb`s&>InC6%dlZ(39t%1Sb9_nq_9sL9;n4F*@AFsA{0ApFl63(Fj1r7x)912w6P{09)0vk|=TCz`bQO}rNE%6?engraIH|erj2|flFnY7^m#?yS770feS6+Q}ED*n%tUyJH;UbeRG(h4#=kZBSf=yAnQdYpdpZbg%*mAR&3c1JuvzKdj?YPZOSttmfjoE}@YS?^O9)BIr)pJPcES(T;Z;bI!{H3Y#TZ!~$%DLyw#GbEw%x`IY9MN)~<V9=4An85`vQW)Mkm~bbW@f#aGdDnV8`dvb?a4`S^gh=E81PBr=G>BliP(T9;lLHE%L?Q%CIG{pdLL?y)i72-ku*QT~;ZkWd_S1?!a9}{B(nxvB?{nyIucSoYmWjr!kFQ>~-EK5A-Z4UNL`T-1tj4Kg-#gpw=>9zEO{Z4%Jd)y~le}tKNU*}C+C6#vSR=19#yk(9VW^~ZilsFy00;;`kO0#_02mgNNyGtpG$2wWIjs-W;R)AE&*P&&ArOj~5MqWBf{e@vfB*sj00GAG^FB*~m9YcuHWY+K`1tQ2wmQR7?IgU1JvcTm3F1?-_0dLbq>~;EWQqg}QV*M`D3~}xQXq8oMG6T<Q~>mc1D}e+H%MoR>U5080{}C{Q^++9$34%))&R!6cS-Wyc2!}=3HbcyQ3hSZ!&6QW0R@iOEvqbpi(rPK{%2RN7YATymcB0Mv)AUh;0x}SGG<CLchxhmsJrZpO%XKw|Ck)O`-9mn^thPib;LChz_!Pa*yy)z?;)YS4{LG}KSK|N*e?i<M*0#CxvZ`Z*PRCPG*gNNy*#n63~el;8eSXL#9KpFx{S`eUvnpM_+16%Hb1tJ|3;&3*OoxMOL}I8i$-btOIZTsMxd7x6jX9PIC|$Uzmed!EJ#6^zQ;`xWHdS;TB&4zBq&Ob)%C0@oGg&Y8uwq4tmGSojzAFkZ?8mRlbviW(Z%`}Us?+C3<9P4^|kWpM}3Q_AkCfJr~it(DBvLCN?OZvcEbHB*_bNzV3abD`D%^M`JiGfn{$0OXdD-~k#+(O&&S$d6lM!!)8<1VjLxL~g)KC3MD0SV+%dd_FkaA`V$c`wsfS6v2h_^irWABDr67$@$VpplI8L*YB3tr{3Vghdn1xY=R9UIle<UjNV!@(-!-_gH(*3JL%dRY<C3ut+RohAnnfe5w2mE(Jzr^2ocHx_eb4uYsV=<LkQai7Oq^hN@*8&-TK}oGPZqI!TdecQh%bhrvH{QryQy6NNC46GTBx0c`tuoLCoHnb_nr+(;_;kQrf*56NNase>ajlbj^VNMRnl<g?!K23V0QrUGU<7=A1v=H5sjK+#i^m-7PAyUZi03fD4~Vt7XG~(LE_zf^I?cSQyMr-zmr<`1T}7cMxgQ(6(%k-<12^tH=oFv{1nJ$So@})lN?p-=>J)R9`9T9_*VHJ|qfxDd2A9_a?TNdm7}_QyTo~=6IjVcH$VsU3ncl@p2DI<#1nP7bJGBS`*?8_YK^ifKgIb#qFMy~j($fzX5_JzV_lcz=U}+Q83B{qLrdx>)#kz($;m}I8eJl4=ek5;zjg+WFp+p%~PGTcJhT{<sGcf5IWbT7|9~m1P{Q_5?a+K>oD*=~aWgZd6Ny<b3=Zy%%#IN09UyJQRgqTqv!W7&-M))QqJ1ba#?5j2iG+Fcjfpq<2YvHHpURqR<ScqGvaZbssnps_3zXpFJtsE0q%1Pb$I}2c6%4Xc;pdBq>zB9(dHt$G7;i2VUTLLX_fE$#Brw?4Cd#M0I>#5K<=?f;whG*PPr4Je@Sh9WfgrV>rK)?-%ZEdxlJ8HvF0JQKiZ67~~Yc^1>hiLn-DlkqObHN{BaPV+AvSnOLC#fu^`bM`FgeT6fVC%mjDloNmW&SD0OhUx1tUVs5J0d@b?DJ4cBly*7=@O*u4Jm@G82wl`^6+PKdK}br<EaxV5<4gT89fTE3^%io8k)qsD-VQ68cKW^okq7UfC1SDjd0ZWm@}_jM20Fa{l@xvZsfkL-z~c*?&hrI+J?kf6h^%}TF<aq30H4|kVh)en_P<O4{{IIf7!h?SKJYvx}ln^UMvmP3*3D*9hkVGu?}keA8cnpcjIw#hbKBW-%zLwuk-wG6KgI(Q?>;8%6lOXJ#UZXjQw4%)ydo4)LZGbXEg)ym~;)VQ1HIE@k{(zW$L~8E^~<?{=bz(MBRe$+(KOCrT?G53FU&oGTyo@EUYpn#s7Q@n7>m`Bee*Ovg|p1&RZx#fDPZ}R2@2g$aBN@Lp+k~y9{I|Y<0D?i1}<#5S2j7=~EsZ3KqcSKY*AjUpj=nB3KN{=Y@340OX!k_$sZUSC7smO16(=Z<O$(Fnf-JX`=6*j&Myc>Bss>wx#1un_l0Cj#DS5Xdo^5xkY%v7egrk;T3;aDA^M^^NYzZp#r1>P<qRE42t@U&}wMX1MceCW`GAd7-(mTT3nnmqO=ZPXXn3oTh=ntn^@Ra@rTompw+0hjC3xVDs6zWArRyi9H|G9Wo2JjDu^85LFC5nt;}|@xF)Yj`x1_Ao9(D0YhQpfYq9+Mlwi370zKqR<qlikDD>=TdMn6ncC6RwejBQQU&;me9nwfP32PhbJ><hX*da!VgaYv-{?)tE+=g3$G}?#Tyaj}Dt@59!$<G487uu91AN?b#J^}&$yH%#Q*D!$3sfhO&XTzXLM|RpiEn=8X@l@kIFDc#qaXbpHLzSHnqc*15h7c-QgU0^5cY3#95v9#lUwFI*Gu-{Hshoos!r-P7b6p)b68W(ZOvV)O8dEaYg&@;qQkxTrq;$pWG)F`FtaSKeT5k1OX^HDmrg|NyC&^6rQYT0co?bhmsvS!1eBA(<f!3IFgIg6&Ku&PLJ;wXVPxpxZ1Ya>8-hj2z0j6Z8cn0974I=|jf~Sxqt|K#agSgc+TRa$$cvS%m!8W}=WBSj!{kZpZwPn5D7P0X>CI-L<aN~~(oaFNBb_!gu@z5o!CE_<D;nd3cao;$4eu+(NA+t6q?A6vPM*UAui><8X2>YgDubM>+f#N)C7(w+DL{Y^6Z2`y?$qyIhfzFR2uJ_K*Yw4Gi_xoE0ROjb|J%^O5@T**aDY8sVI)#n2k3eQ?J0WWl?@K;qEKL?SjE|B9<D|ep#syf<@!XPwV*~HFCZ5WFbs`hRAMu3$^DS;L9U5fL>#lCR+w+YWF~3z{kQf=U_u{Imt@lp=!XdWR>2%UP7-68A%&t=dC**G%o`!XPk@35C*C#M>Fmtyf>0O%u%;#;sMQ|myvCJ^jGpt#t_L3V(PK;qLQh);|GYpv1lxEJa5vqEQ4YI2+y+?DR+&GT~9x7xrEWQmyxk$lbwy;bQP1iXa)IpM9N97DS@<6~hPJ>9G==sZ0dajs&Mkt?{E29-0&Hg2#mTwh%p|{$w3b=7<X;DQaKo@MJYn+w{5QMjwb0X?h(*f39jg7xG`m2pZPB~}O6YYOaTQzl+Td(N`)MS;umsa$a#+{%r@o32g=reTFsO~6QaGH-x!p~S01$TX^@NEz(ih6c*2IzRA=z$hLpvCL{jqF258OR5(iMK_fHmKBCI2n+vg#ubX#^x*2zO;{QI~=R4tg4rPF?VGW8P31UwVy}TIKZS{vmkp*BUkm$=*e`468Fgz4c|Eor!-!EDQnv-=1nmAtEZ1aO~s@I>D*)sEfODFG|EsAccOPj8V!`d+RN#?{hN?&`|^1a>Y0FFNGFCYFiLHr#9Gz!<Yp?SAm`akuc6TzJmm`m8-%{#`U}=II#GOaOYo-*l%XP5vtL#r4%k(huP%MUAwVBSozX-o-sPhhA*F!2Wh*!dfh}@KZOGlMRnby7=Qu^bF@H21jkw4LnOJdyjjxVBnirS9AVmxDi*7dKFyIThiSflMPpkxbIl^xhE3C#I@)<@qNVg5A0(n)AIHg>AmTeH*Pv+c&?RHk&=;)tI@HW{trSsy>1)5|3N^H89%?MDTsAk-azR45&yCXfi`Ruv4kPh(|tG+=$i#j4o{+1pAXoCO(`Ak<x2Z&J?$ZNUFEF4&M9QD6FmrqH9%B0D~m5iwe>f%!8j#)!P?roXC1~<<%*%YU$uP!mZ2mI~6<Vdm0ezuIYC3zpR=ou0L9C#oil&9QE)bC6<*jJ#rvlyA$b^%}e6es?Vf+MaF3ji_4tI!=ir*)3TR%|4@z$DRH=2dW+OEZIG_V-CX1<fB3m)YfONdl41OI2C3vQXJnxl5?DKK_<Fo*#cn<=fBP4?Lj@jd?`C6o9zROPVv`@LWA!uUVa!Aw11@VD>pv@^xRhIJ~7Ho-$5+b)ExW>_}OJ$2g_5w2$gsX9UdVl%te&ZU%wUiL@dYBy8i=3+*N|>J7Qms!!hf*HGOb{;=;#R!xi)n8+&082}4P+}C(&2cB}xnX%?7+tx0r5nz|ZoeJQn>V)Oy@k8p;{Gym?+MS)cc2|&4IqzYP;<g#5BV;dbI-sskexrK^@%mI(t=eP*r(#(9E2}}km^<TB$%c4c8>jSBz;A>o*N3XPoF|1sACE7r5LhQ9ayl{L_3?RkT&qxcnl~LjNq{Ih3Hj=e@SRu5S+o`WQ){5`u=;0BXhM&`x`@#kyw>w^+9Teld0&o$#L#Sqyi%IvH!7popc=6)ArsC?j=kQ~Oi6Op<ts*_WS<9DKU4Pr3mB=OEEWmzymANBH^~Q2_=IYcqp_!t267_4o1D;;snj+rGr2^uDV}b499hTTgM1<L4wVKIQ{Y1^wj;IN@fT9UxZ=DbdiyM{noy8|3)Tg5_<}7l&kh=0aQ92pj>PF}*S=Kf<=5QLaYydKP2r%5U<rTCj<`t3h;dNgHO*qcRt5LYl0xu+AcStbXlX&MNKi#)njRS7np8bZMjRtNj=4ZJL8P?tDb>_mtlyoN7lBGMqlyryxG9}{V8AiZetAN3XM%HKerECCFw{`vqaBVq*hR+j-bb_Xyug2f;TLvoPJAI-9_H!s4fZf+!)ARyM#YyEH(h+YGA8UGChsMxlp&f#qe|B`Bo&|s!FuRw3?WGvlO#Y|F^M?1CXiJaG_7%}uEwSX3u(YSlJrmmLKZSn=(lPke^;%1IhHvPiAcbJuq%|rXADis=||Dk0&f*}EmU(u+@9mUT?QgD%0w1VMK?bhc!#lv;TlW-K^Nn{B~$VKDnGVASy(x_F?<hbackZHs@m(nXv70v_!q(Jl}li2TgV7C23$%eT0`O&4OwbB0O{no5N#F*km@0V+ubyX{t6TozXA=iv~+2_7(xQlQV1*xq}M19w<`mJl6waz7gIK*{!evu0f`VC7@7v3ZRfYQBQ)^>rSg0D{MZ<T!h2;L*rC*-%^4Q3*OiQImaW=_EjJH75?o2pi_9qDcvhSf%?1<tgf`-5LRFA?er=Kg1ZQAs+fui9(x2)U11%$MwQXGNfnGxbpo6`gI)j@ca--wa2B<AAMRy%D+S0^pwSrr`_847kbvP6Ni#mKGz`CZe$R0uFYi}1oq)Ikeb2ZTeFw-MV^e!MN(qmd9-f^TL(^>ggX}`RaAYBW_Fp^Y9P(z>BAW!}~NsC0kn2VQ~V)+3-DmN+vP?1)01%I(yQ6N^}Y#ETz+Isy_fs<JYm8D(~wfTL0^RDtBcNV;3a84qZ@9Eq$-<@y9Z}{>+kJFoDoP0~_2?Bsxk@dGNBW_CvJ^gTZ^Qxg6qd2ji>C0+mV5KFAtcoI`(@d2k80w@)O=`rO@p^S6VFxjH)kWk`^7QcAF-U?=ke}olXc~$|zPCjuV@BK4cn?ymHF*uzQq}!DO!O|Pm%(y-PTVi)ni}mD&I1#(kZ|Pjl&Eq1=jvU{{8nU|<>UqWlYu84CY4s+<B{d)p;k)$2RFTC9ixl~t%8B4_w_qQ@0}&0&@e&8@pNboQaG^T3E_`hteQ)9-fr%-LZD$oQ+M9N*VQC=y8)zBN=oKy{@k@O?S`##f9CR-yB4&Sc;PiARfBw*pM6zmiKzX940=TK=S2MpTG!yUK?D{i*+zT(Vq&yJ%9K(X><(Ofo&NNV2P!rg;+<gD@zUsP6sE2i`RP@|p8rB~X-kxvd5%p8pjk_W;o;tn{`q(HE=bdFo9wcYY5-Kz2DCqOBhd?C3v9^Q1OP%4LkigBg)BR@Pl!Z%O5k6UKkVdJDztTzwEAPowUp-lKml?HAI~{Q*@@IF9Vz=JDNCoaXM;Dt8>q0sgLm12;etN#wYjWP(GDnA9Nz>c^_=MOM4U~jgR=rzp_>&j`TIDl4`IUSp4$@YP7B{DiY6-zzEHv0)xPUh=q`+kN8_7k`f25lHjNx~9f+=$0mF7XW1vJF5eu`6R?t?#hA0IxaS2E(9=ntJVrZoRA8`PYdRkdF@uV~$T247V-V<JJR(hfKtGOjz`7iQzc}{|@)gIo_R_ss(d@i&<%_!x-vp>DpzO2(#AWs!HNql>MIY9HSZ9YTdg8aAUH=lLJqlJPt(A_AwGw~>^2^LA-twyoF<jda4(ugZ+Y0SAbg@QyYX)hvY1kJ(Oo<#iZ18rv5r~jg0)(93n-l(NH3tE$=PY;VNs}sbIEXW+EbbiLP_SDo%ZaUw2BQ7VPL5|x9FVOx=OsA(sOOwD3IYW%oWo>FS$kQ+aqk!%sa#CFWLzJ`43rH=YKltTJEEj?`VGiw@RQGh7D0Bs9U-@96JbC5XZ3~FDW<HSu*7(XtJ<tD4Yq$>`gc6X80GpaoG>T9O!>r2;;-CY4I5jTG5&V#%U?Vw!0g$A84Lzk|NOrq)HP9_37V1^@%pNM$g5ha1g~gO;9yN{Ae~JRuCu~;W4)*_J*d+j2t3GegAN+s>VX51fFinygZmB@m)+EHR4~)kCIR8u8URw5`-EtSTHnn3XiYU9`;J7ThT){%mfNA7wk>z|<@>Y%|OqLPL3cuyXuNx1Wpq5$y&$7SPh;9%N`7hUD&iuxM_CM;1X;t2UsIwq7fPBi#PtLt`9z<By+|=?LSu2b4n`>iYBX~7R^B7I{4AZoh*>$uXg5Neke4)^1+RXZ%$B_d*(_?f>W_oe^`tN!v17{tmEmi$9%L7U7{I|inb^Qai&bopTH+I)*vi={*4As_H$hMEVBcNjf@;p{#T>z~%EgA6fWMCT`7Bf5W5-#ovR1!CU9-7M8&Q}yhTOCTnkL)f{Uj6=odw@3-)1ZlAMgvn-q26FJjGaH!3$*#j2k`+&*abNAJ{xjr);C2b0AyI%tJYt$fb3!2%7#<{ki$&EzJ!?0Q36z+8o)+37qfX9{__-ye01UZbGvfcZZj+v4pk^<(GlHM>Z5<Z<Yk`>11PH}IySFVrZB3uTVD^v2=UhE4Z0ANDqBKus+ddVuXT81O7rFGmi>vuF~NpPR3AY%8fFAe<Ky1$2b#a>MT7EMpwTIo7-X$4DoGxlKg`2@>}hZXfWnTb{@aLiS4K*WV9e25Ym#-n6eKr{Mx}|)SPohYs5Zxe2F5PWp}Gl6-Olb0Am3&1?BKhu1hNod-cjDj0lXT92RIfVsC5XBZHG*o-$&Y~ccK|^1EElRgq4M+fmc~j+<LyH51f_L!k>zTM&y%k<iH{$2dJr2HS9nWN^ubiDQMQ$VBxsq;M2PWW>j0q$Na%`L&1pbWZ>E5JIYSnjRs`jv?OsJ$%QyC$`Yr?BF0d_@uyRAx*q>*6Q=tC`zA^!n26t={#42?h(~Gmx*2ifyBQE8$x>>$V&kQxmc7j9UwVhZit$I!+Me8#cv2u7cV0~d($d|t7Qh}S6U-G<jz*|PcwTmsZT$GhG@NbDcxf;!b`w!wo@XZnp7I%8O?C?ces#Tws{Qq<HKVFbGm}0D3g3LoQO6ylGu)Bk?cYiB+QQiaY_il~`^RDT_|rXK<D0uP?E}$kV7=|48X6RTny%>dg+`>grs=_M_wHJrw=Z1g18o}j23G40tZnOWLxz`YFWOZlq<~2rvo^564kKE8EFV@LNci=ta~(#cAqRLZlWU*>>hDRwLIVt#bo@tm&e@a`F%}wLu!QK0aN~Y==13IW$kk?tQ}inf*Ck5RMz>}dp^%({{l0e5p1A54T9OPZ+EGHnO_=v5Xi-Jy|4Eff9jGR2MQ0@}6m&WV@fY^sa3+;|j&s0^)Y(zl7zjHvUfIlFmaGc-RYycHi;W2NO)UUB=jfix(d2w9yG^uXvb{nS6rYnDWpp>b`&p>nUDg|d1A~w93`Co^5=7;~O9&$SnDJE^W~kL>LJu?r+8rY9jIqeJ<Xyon4${0hciBZYhF)NnCp;ILFM!bqrixr(xudl~k%UWI%pN2ABGz5Ny&lyw#iq*btUUn3k7=#8y27zY@@R|;KKUVt*>%SimOXJ5bhv1C2@3Fub;j%KypMy>wqy;^^1CEE0LD;1JM?MmW8LsgV{s1FO8i}9H?==@_*B1$xZ>M~(&W8>3Xo&#X^dd6lO~bh!|8jace!y61+3}dZ`?qWTqa|J0b3WQ<9WY1LmV~a@Dds{GMyc0vuT);!Ez-tAnP16^ge`EP#RD!fZ5c0%+iI3?9xR}A!q!_%|*$_!j?=?lCPDH>y#8!`oRr?Ob`$ViqVfd>zu2GiaGxk+eNyy;XEY@)USiOAAk`x)t+-32+<jpuvWXv?wQW8?SerFF;>*XV?(*IpEfN%jZn5n1q-BJ>6$VnBSaz2Ye^keJ`zFqJC+OvkOfyi@UT%Nl<TpRYm8W706q-NQobbbWyVy~WpatlJ@H7&HK_es56~ZN6*ZH3S-EsZ{F!ml)N_<{r{)BITZCGnXKv%wEf<`Ta!LHe%{U{4DOvmDHl#St%%>7Y@s1k>qmUBxj-;usGTt1DsX6DE>9InCw6JAilmX2D(+M7W#~FqDlV)t_HsbL+!#5R#F>>!@Q1{q7uxk+qkD1eri_sWkPKOZ|$jgNDj0weOfNJD_-$hA;7Oqy~uoX@rPXkla%frno-xSV&3+)(C2GdwqqZz0=6t=~sQh3LZLoaJ0dyGR|?ZJaBmZnOnnF}msOe^AaWSO>7F{>7}xWd%(upe5T=REt>Ux$q8Snzdag)A*{5DAY^%tO5PX?gNJ;4PKQE5&O%-XA`ZQqs-pWEPI)10d)}LwkL}r;<<JcR!h%VI4LAK*=xi!-^BYX881~I1Md(8_L?%o!yZ1fntK5pG@R~BHD<NTC5b){Jqhh{+gj#6$5i_9#Ced#zen^z}@qge3C@!(S6-4t;HGI1DR2rQTKxCbiWKgS5Vg9k4pIj)*S3TdG%R$uo@aPoh%em?{~fdAJoY3EHGFdIvBuQ${38q+5P40BzzKl9)M}Ng6+~grbpFG&pb2xQVED*db0v8e;;nZ4n8aD!APM~zqJ1TS%}0I<mvJWO=C0COUWf2dUR!9Jv$LDxG_d3KpB#Q8cZK|y(huFkVd9znOmcfAWgtZalH-5GbnTp%3AU}G=8qw<Ag<>M{LE(d6{U%IOK{JXDiJh7NkCC#aW}@K0<=04+wL~QdoUqnHn*F8#wC0^N%qi0n-P`M2*Gl-y81jPV$w{)RTq;F4l1?z$iz8)d+|4NIqtIA6v!Th*$Z!^h_81M!j496zNYAcE^Ad|K+*>6H&CcHOQ$Z9MpXqk4@7a8mcQVi7@hEg)GEX^^6JR<LWnJMPFhACh+X|HGTWY`tn1-!XuF#ES+h4>>p*rh}fEF8xTf!ecQ%iNr!3f`lu$d;saKCLZIzcT{hi=7?5;bRz?js+0x&-x;u>$w(}XVRD@Au?5ISN`F>gpQ6N(Xr3D_j6k5>^*KdHt*<#ePI0&9S;Am8*BwT{Pf}toe#Oy2D6UfWfs$Pvna4h56DhT;XdNETm1B}tGG?MWJH^moA8_m{)R9Tt*HlA6@LrZxC!RmjRtUmtBAa}MFWOkeoik5fNhI^uaL%6=Ww82=VloXGRd)A`q&YkzaZPyC<+li#GVL}km2_27BWvwYv0J}UL6B1PI7ZQ5>hMnOR;c=l07Bq+#ZNjQU#$uen^o<i21eJ%OXo{#)E9)#(<aM+v^=0@%a(7`aGueIHf>DPNa=F0;&=(2Bd{M(wS>pP`Hx?3Nf4ReacH94{&t6y5iol~S6!V8qMujR!X93UYF8RSK4LDAn^j}0NV#%cdI7dFKfR-_8hKKuPcwgi?A8<fW919RpBWDoe6lkEh3U}Y2L4ic2z66&`c9#Ck6z{KQW$xkm5a>K3;8`TZi?#)RoD_nduvLP~Ov7S0AC<dKi~&9t->~B8^hGVBpxCeUyps3W4ZGwWilDowjGt&2_5LlR-TVzKy?VEbGO6Y*+_&z7ZSE;{^Jp=HAmuGsf>`JCq>xrYa3WG@OAZd+p&_hET$phhRYdQaPh)C+wDF-O_S@zt151Nt@!v>V(PQEeMH-qOCn};_G!%ZL=cE_WvOt~#3^51_`lg!So-xlG{&%=}bY33eq{Y>2R1^Eo;LEKK^I8sk#iM(ZZdmH{?m<T@Z_-e}<WRrF{5^O%g4wP_U}dBB+N&ol&h&X|=8i5L@pJX{+{QZ*`g|VWth<p}+kxDPLXqH~9;l^1WhxnXC96cTe5GXAKo-;PN<3POzha|wR8+I>GnE`jQ2R=#P|=KNhOOUKY)g+QPl^D-<rod1LVzVJ98pnPS0MSj5e8R~eK_S@NL;gRJ-a^9Tac^~+s_CK!W}+vCej>oYJ+7qb7l}}(<dXYp|js4e9??zm{66L*%<P-Ui5+{`#L9Y+s7G%;hoq1;)Z_z=`Fj7?uYdE;ge*V)CGIg9KBb`CWp5)7$E3XU78uiOC3it{!v@EJa$7bR<Y%Za^A-Ulaq$QNIx>YsAv+~!kwp_4dBieS|xkySL+vm;Hoy2?)&D+NnvcO0rKOeX_5qT1u`mVL8fR^XHy)lOBi;vkGDM9rpzobYM^FSUfxffSn~sI(N~!JA;9z$F{<U0;D{X2y-?GwrEDU2zevg&>Lc<D?m1wY9oXFqB*LJhX<wogIPgV7uV_~AeYp};EqzJuuDB)HsMts6O^zMqu;w4gc1f_gT>s?XDnf2RV>MOh@vV0a-s=vw{J9%gILgunZ5j5D(kZDYpyvkw4VsulMQ|h7Y{Je3vw{!8SnhH{0!TvAq%K8WLqosQj#$=Axgb}b6A~|??ENC_yU2<jdmu`x?2=8BMPcEVxJ|NdMouqJObK5O)+p7@W-V5OfAwEY3rS8*<pVS;C-dE^MH^aOWjw)NS(}FSC<7(IS257liP=&gpnoFsYdE86h=-G;v@H$n$rvkv1|LVlE-mJu8~&3MT<IYo>eBHwLC^p|K#X97dL?D(AFC1#3;4WyG}$gT{m*qgn-8w%yUm5bV+qF*HvgHTx*HQYJNH^j(`drueA8%BE<{CB3fNZgN(D8n*mqrYLn_XPgDiZP*0u;#D~7zp#@qU;4OT9w7gXckLur)gJU3Mo4PxB<GD{x(WziO1<sEG3q3*J<53FH5wFpZX0<WuZyL<%O9@fBqp5ey8?Q2xNNE6};BV`02ikBX_lAUt|88KNN2rj!wTR=;-ad5!@$fC$f<9J5m@FtRfqfa#aY~u<CWp`#;$|S?|3QvdijrgdN_}a9sT^4n=)Q?58|H7=%;#lQ$`R{dME@xBF%;=CO7J)Ng*^uBCjUwml21KUCx>M|$I|5x}hSO8|f1wFS9uVcyprJ0%g`hPqZr8^nXv`rPFZiYl!?vi(Ke&4M_r0Jm#f9O%=R>kAb)1%mS-c)tk6<F*W!F?FkhrKqvl>b&F3D*`g)aW~Kq$5XI1Y3xle7iL3FV=V=6?$sRp`46Dv&k_XTq+#*aryvy|$0UXcfo{8t&!5A9w*#;KI~d{p@^<g>S!;Bec_B4edEq84kQ}2O6qC<VSg0uo1xrD|<F<g7ah9qf69KWE20zgmNYRF+#v`<eej|(UUCm79?@Szv2Sx-tfJ(S%LBWv{hr2&-RAPoKpOb2BCwq*B6ZTc;QDwAh531gJUx;-Q9Xm$hec%SdxtG;?j+lEk(eslo^~G`DmEf*-tU;`Zlq#911#W$!)3E_9WNq>ONb{RAU6}0_oAQ)}cUiRFI{(t9f3ikh<!$$}1%M&lyDEd!9OlKQ83l?@0G9nC0*xO)9EWpjIgpX&MzUFnL6Mg;xiIRUZbVfObJgx(0$7f^Ro{s#9;PkZ!*N1Tyx_V--{x5{ena4eoY|u7E3P=I~%T`agDvfzm{Ui~_9$2GCNYqP&R7u&s+DKw11q^O&?wPQ57V{Sd9xNGPm6+brBgJk1lTJUrxZG<=z&{H&NEs$DnSp>gp3nY25bJe`^Rz05t3c_xuDdrt;08o<K{X}KHvc4DL%(k?g1fl=rT3|>U)tVf_GAN1+a(ko)%zbK)>q2X6W$Ft<S{DZhRI=mQgSdlHz6m})QIS8Mr_G7-LY7I$UG3pVxigyEVfI793y34pZGp9NCF;N`5RTC5JT{H!<1tZOyFpP?V7Kv)LwN=!JT}S@DVh!7nQM9V8&nwurh_`VCN?G~7R}=UH4x{j(X<Wa{ka^Oe=Tw&I=A}3HV&1+<#&{Dck$6#5<(|KNK77VVCr`gxqOhG$1g5*>7ubP~2@x&v1(3A8I%xs)kruJyzdU8ZK-9MsGSHfqdbk1Q#m}X%cE9VWvA_rm)0)A`<Q2t?Q?uPv;A-1(@QhCkL#w{$Q7krlF1`t+OAfxHDdqge5}Dc~Wsq*CTdbnYJ)bwJ-#B?`ADfc&FyGO`G6Om={QT$TfP#PCl?E-N0)9wxD5%%z>2<ZXt@f#0dAL(ZrV5cklLp-q1O}zKPu-K+FOcDrEo?w~@I1V~SGi3x*2oS)sf9~P*-M~9q+^Prib5YkDaXMAr?qJ=XZr`bV%aW7I=o4<hsC~3`bY@UCP!&}YkOT8QYOh1mXp1PHUng}Fv_*Uq9d(q>UguhLdMvHil1DF5zCKd|K{lsCc}qn`iSTvPni!jdpW0<LX$NQDSoBDVKz2svv{dV1NTA+{D)*3=3^1ygKGF6b(_a}@obF41VagH>LWY`jh?*zZ(EytbsS5J?nmbIl{q}&KAFc@#a-a@N?>sl`zUh^z*lM^GkqKYh;Mvm0fqx6SbCJ-i2Qf_JD&&SaJKq>(MNmUX%-R)JZ3wOpz3t^mItY~uG}OytfL&qo1(WFLwWJJ-}lOcgj}5>2Bt7!(ydS@=QUy`mAr5s#4ZSTd^5QPipyf&uWf1Mo@Aij`k)QJn!|$$C9>P2rUy|oSbLjp+h(4DTnk1=DThS{ydeY#ejV@1Z9fnt@Ic%yHbhD@Ff=<q?n0EE<Ge3oGZx41k#fN*oJb-1JJp!Y>xRz0XR*~PIkTc1;v~)S(|U^`V!jZp_HO#-B|7a95%s8*Ip<Scf4fs`u`u3%6pd3KC1#aRx@tzUbVW1*B|SjcG$k&g$784_`Zq3&Sm$&GfFyz_FOEugiiHJfCN*>8OAB9ddJ=NXL$$60MFz4<5=-)wE2xL<KPQqH!c_>QoiW>XFrU{%B?mwZyd~`fX}-_3hFp#dt4eDdb-2tijH$-_9`Gedekg-uz5gHZ<<IWi@kpJwX{`aWO5>XClP{S2<EU&U{Q=dBJzuhrpH>pOV>#W^%Ln41I40Un2(w}({pW#*GXi!*2A8%#eIj9Im`Qo*WZmjsX`?yOM5KlwIW~DU2xlZ+>X+ZagG@r0?#9wMeXAyX%)guFBumI(*mUkei5x~4X()KYVgi-bWsMH1#E}M%N*-YJo228Sf>-zi_#D90RsQ4DROh19HRXP_a5%Klj~Eg|Hkl7Rq~V03_j*x$2SsIcY*a{hBygPs4v%~n>bd7APax(cEGoUD4bKocVTPD<ZT=2MCcX^|P(Pz=^1!S^M2x~iFFRy3r)JEY{rel67&N19p%>xRW9hk)v%15*uUU%{dElONrm*rG0_C)&mcM;FJJ7plFLD~bS)!Sj7@FfR*V=bcT0EYk<GzdD6rn9{W!eD1p9wWxPRP@Xm!*8g;p`sD5`B5Mxf=wbz=^kd&1}3xCyv$OOEkaxAE>NHE4{$;<yQ8hA#}C19)qZz%$#w9B0D1TbNN$JZ%S2xErZ<Bp0-+%KTT#!+_%Axme^LoWwI;aXHkl=uoh_2V}yRrf4?gvG>inf>m|1LiQ0_3Wq2GE0OIuxq^T@;Gse}E^BJ>MTiTo(3N|yqd?bMYqI*y0Oonomvdu87-4MkXtYrCx2~JA13V0(#ptms{?DyfZE00Z1(@XeWHQr;Ay@prSo9p{EQ2&!1+V%6`L6nAv0oo4Ybg$<=sOtp)!vU~NsekwWsq)tj$V$C689#vo{>%#A7jNgdz0I-ecbta<$&jkPX*@c~8)ANQ4A#k$GSuk3g!7v1<zn-)an;tRAR6M0($@UXlxfEEH2Z@vCQXJw^Zz(>TtR^bW-j8R10mvv7X-(-##86VNP%2jwND#Cls=u#Z-L(zEIv@>nR#bG;}B+v0M=}H&G-d!jg?O|N_J1WIo@|j%>-a=2W!*UT|uK^Fl+jmn)UJ;1Ox>~3fHWIbD_Fgw+;1$rlNQ3+=p~~(l~xDdDfc>-~`-SdJ8u#p!_q~C<9n-Q-f=A-F{zxodV`5C^Cr${*O7a+*4Khp%EV~FO((sHzO9uWqC{XXL#2VO2~qJ-A66N474TpaKc8g_jbIQ6DbS?hH9WInageMO|nitHeSXEGy4G}6#;OHEW{If66|@c%>;g*_7sUB#*h+359AX#bBv@5CMy_0mh?V@LG5(vllk)^tR%5K+E4h76jisk>~MFwmYCPT2zWt5rcbg*MT{FvpE)61sl=`+Bhl{f=)T)EI!a$kT_?V9pFk7!B;5_dF-rl*e37b>_Vf%mn?-LHa6=EFwWyAVTu2h&GOUPd;}AtY!Bd0rgn}wTmRrI2Eaj-=(HRRO-Er0)joj0i0!tA}ad&&ruhlTk;gOrJG3O;2bW}+N+6EdUj5)@{S!r=@WMU^K#+g$emq-aYHcHcg>aTYmuF8>`3^FBQ3GCG$f+6imN+EqTr}^eIQvagww1YG5R;vw#z8}WEh&o+JJi>2Un(Fl+Ol}!qJ21?|o-?c=w)Cyr>9bnlUm1N5)6c+ywCRZetgf1*CR9zc=HpGYI#3feWR+SGD!?w0c$c>GcS0qJg4^^jXfe6vuSCN^eQi7_#O!$1LrBk1L%C;mToO+b7NicQgF;5iPor7v>*Yg&6N@{SgxUeOx|?xRC4>hXvA6PwI9aMSLY0&2u0tq^+!~8v$fM;leh3X14I3#-fqL<Gp;dB@GA)VToS-k87Ihk{C-dV3G*W8;l2<n+IY5RLsMsyFUNw`0qNZd&6OI>gc5th^0TD3mYLFs_rr8|(-Uk9nL*3YBJc-R^y#R1vxe~(3FdN~i7_UT%{N$<YQRdYxQ{!HCJI^1cw5=q5&{2{Jp_ckCAxJH(L;cu|QxcU<a<vTo%k7AN1yo?tT5}W@#UW(NA%Qk={Fskr6k=*dgAffDor2pPv0!<AIJ9-XW+6Kgfl%6ez=RG$4AG=jh>^-d6G>4gyBIlx>Z*mxPY%RT&l!HYIE%ON=?8%}Sr(zSU}Jz$qYKp^3U6cWCA}njy<QAW122nc5JtsEE)%b<i$H%(@5^8k-}!%NpMXS89|3ZlIlC;Sp;+`)FO8PCQI5D6w!4yH&}D=uR39XLXXMp%swPJ^b{%4QQEW|05jvVWQWk^THaJ4^vb^KGBPWL+z7rac$$L-Cn;;wNW0^f!mJn{yRLe2L5X{3WWCRwXBc1+uzEQMU?F*79Y>5m0mGW<Llip)jG7{1{+t3FL5kKBWsB{k!NPzkgM0zc?My+MQu6S7PYy9zZ@4Tl_PPiRz?aRV9+71PwFSufTUC8?Y<rJBHt^f~_wtFb7<fTy4kRUPnz56^mQmcY}zOIAGv_<fGLYQX-Yhp`uf;te$9Mq>7qpe7h#1@==UC@NyUS+1jVJIS*pC5qcoO|F#aX3M)fN1`)J!ugx_Jbxc)9GEf=i9u9z3HkPH6|6x=}@>;_zBYhzEcTLucrbcgn3<kQ-(aWWG4|e6-@Ohl10FH#^s)z1;k~QE7bdOxasvj@9niONb_u(5^6o&f}(MT|F!$Cq0ASgek@WxT}A*{Cl?N$)&#9sM~2-(fRE=WRpJw`b!XABJ{!6Gi{Hew%GymAp~3znhe5?fTp5nP258H)jl|}5dDtpB`)-@1uYMyv#}E{|+Qwhz*Il#Cj5^fSx|faKKRq6`cCxkG+jzuPr`e`bcRDHR{A?)?f?T_8@9nvJW|ew3%JZ)s8=oAT#jJX&$(x!-N`aEli&lzFC?@G6Nz!4ph?509z{UvV>aaD5I-uXJ99Av^m5C6hy{KA7Z^!_=O?Ed}B<&-_k{uJE3C=xse2~D<?f0GT9K>nu*bNzj@Bv%5^ro2B<q-wx#v0*QPao@KFy<A~K=TG0KEX9L#~cWC54z@Az7)!QY`zB+oki@AbbYkzhB#;qjpX1$WQtNpr7<0&s+WJ<HT6g2MNhVXQ+SbDlrkSWu`49y-0doL(Qf~V_H{uNSUZpL=K0<X+L;hUM88JYRV#)iM0asH(u#d1*r#)!Z~xiapcfJrh?qwACXF{bjBR%7qf1CvQVH03mPu+qhE#ki)#iq{cWQ@fQ-y&=kiX;;aLhqCh0PNlK_MfFmx&%spx#h^>S3s#siKHIwAWqJc1x{|vu{3Aa?3~*IQRv#Syl$XY=Ph5THD?uH^r4hM#qG3j5QE5?w2H#;R=LGg9mOVnhOM{-XDss?V^HXj-$8C;HC-C2-BQ^j7ok!2fi~2@VWo~>NpOq3cBleJQ>bD3!#x59NZXn1*0OYTGI>nilhDcOnScgn}-MoaV1nh-Y11QA|8be>wl2ITH9nfm^6zIXpVqv$nqA4PYci#Dl=R)iEch*BYs^*l62`1?Rw*<m`#Q7;AT0cDI5K2e=7+=od2xm>FRye>9N05S2}wyE|h8f#E8=I9MH}8MvQ$GLvxA8@#)XZO3Pji65;+eriM0%4V*FQmzwB{qfg)ns}k!(JRtqVrmKZuz>#tftck7G$zhtD3Q0WDYt;19w5_pc1VQ@*6a286mNIQ_<+vcKrIYKvpV?OH0Rs~>-hJY~fb4k{3rlQ~?q3|8$<v3)ZN7^q#+*@dBnU6`=^=)?_A&6edZD`nw-igM0HZ0{0MDmOWdbVR6T{8T+KPZ{2e!OH$~O6$S;dx1veQU!c9XinnCB)12tcM(sxFwZW8fhp-h3KTAm0!*p|jn)%yJP*{Nu?lhfKx4mNUS;WYxY>LS~xaASm>H3N=1VYt0az4Ax?IV7}{SE@<v%VvjfRq+}fKV{-IIxa^EO(VrIvI_qM@DF{S}<<M|+ZCn(fg>uG^lm`azH+p%Jag%g@8Io<8KZ~k=3pl=_4-_as6nqjZ;fd$VsuQmqxm5xH7jkpu4eZPpClX0O3}}C#MX|20c)lcTM;&!o=pWIAJ~d}4%r49Mts8>ft5aa4!=o$yOlk_gAtZyu8Y00n{Uu!TX=h#aYS(-6G=sYp!&7NElJH(*TO?i2L{?w&MRd3~8y^-0t_)dqjw)`B#rttBaCHDoTdn{tkOP=OR(j#)YqC`iOpD_0?RKph--PCx0pN!?0I{p0B_zYc`4qS~$;3k~qMW9Fo1qn~2;pfNl@4T>A&vb%clRF_?tc;?h-8~Hw*S>uAPJZGahDg)fPyB#bQ34IUeC6SXQDrV?b~ZOsM=BM56tNvtxNL<c<+U+zbcS(>vP|VUa74F(9Dg8&INP{0~yL@t~*$Krk8Hz82Ff!q;cfG!0i6=kY9NaKROlHL<$1InWsRrt<B!>+Yf*=W*t2ytmKlVCv|U`HLXd74S3xnYXKj+*BX-)Ib#sh>iJO!Tf8^4sjK_6>;&*)P<38%_R}UNNY16!1NBl^5^ktm&}wyqT-=@v-9M5tAhtOvw+v)!h3wA&+x6WrD{jvk)UR4ZoBI+A+Q%_Q$!|~7NwcjLmStwubgFl3^ZVnnwl+AY;|>H5jerscr{@J85(SHOt|PgzR^_aKYkdyZU&Vu)0<+R|>ZepPtOkov5c+ju2wI9I5autMyR7?XJ93r;vPBLiFG*Mub!10$w|xAU3KsO;+iyVV;1OsrXHjUc5q4p$ebk$9e%^H9-4p`bOAvefHG73=Kn8xEWBib5m}fcdl3xl-E!_O5fns$Iw1RXuJxHo5@9sjhA*r(lTA(~<Ai!d^S?(b@wl13$KhdzHqb+o9Gu{~$w6?z83{J5eoKbQV+75~|G$jiL2FrmF&avB<&yztdW2YRKU`!O6TZQaTCn@LyHRAEv6~U4m-Pq(Htc!325oo~&QyAThqV~T`0yUoKh;WNuwix_zW^}B~(8kmQ6|1vLz!{M=_8B5EQzDk*S7I7^9baN|yUQPl)B-u06J+im>X0hci$wsvKs8K&1nq5BN0;IXDI<#^JcpkL8V<v>0!65pNtFEUnU+}5D6TRpTz`UljZSss)Gvbt+UdU*DM?cxuS7>t@G@!>tmdVT_q&@n2Dy#h>W=@h(V?!jCaTv)s|w5a81Sx8xv>{ei*rX@SQ_4$5@=u9QD>nVQceNyf2My0fuy_i+$7bCI8Do>A=4#un+TpAh~q!-8?<I4?iQ<Aj<|rU5zZj}WDJr}5;ptnHV^O+2wN?t^8o!YgN92A@JDj;M^<CnCzvOcgY#qy#Dz!yVZRO>=h4d@q$)(lxHt>8(&dNJC3-YBfeZlpvPG;Pl7Z0%7V5I-Uq*Eqm%z>})n2XVmjD=5%ZY3jH!Er2UyEGXpM7B9{S#h0u?qvG@{7%B7g=Z#IdXr2$VX-lS!G<ZwE<5a0UE>9gA49%hFUq!@Wr9<_cdc)oK0B*x8>Icl;uNib?K3v04p)z(8VVGo)%l?ZTh4Tb#fi>by3GS#<=p|2lG}!sY!_V7;Ee#LJ{2praUI)RI3(?2C_aq6bJ%=0o2J<{7>C4#)N~f0!RsSJTo<2SK2VCL)Zqc^vjGqS4n|$@V{5HkCFp9;(Xm2Nqx*DCn4rv)u;YxcGz9QJz0hI4ELL`CpYEmLw+{-lJs$Fr{fQKrXv!B<|~0yzrcce_h4-Hg&lZ_mA>&rwnI&QF*NAi2DmoV5U}$aKpwbdW`T?=mGN+tED|y;Yu+xVSf8U4;e6qp0{mo<XNVpX<itoNX{c2XP@$e?2!+E%J*8UOBv2?7huj>9nTcLXQ1|HLgVkBUBax<B?8IIqDOggL(?0J+2Jv7HV-JH?eUgi})9|dk<UG{lSv|CkW3askQ-TKyEyW{;JKQxm{lEM;Y88M&holDVY{3PAv=$UC)sEo@jD%i}gA*gx5qyxI(47*zagdPoUL5na2+B|EH*V7%7yU3*dug2#uRY1Gted?^DZW021`(HzC3oFh{?nTJ{xkYcbg#Kpj{Yz8;@|3fX~k-TT^F`K=HbmH6|O^O?9^33+Tg_N{ePM4DOfvETmX6XR1czS&bUb6lMVk?R3U}O<c<5MY|9fVSoZirT#x{nPe2nmY0Hy#f(jQvYK#C*q@z>PboG|BfX4bore#DRUd!g_^dH$}^x`T+H#?cUgyPs87?Q{<X#Nq_`5;2q+|PIV1k_7Jg9OLb{$0KaSLpaz7~ZkW#{e`q1b=K?T(LiAAWCH2ReD12tS?nqyn8y6x+6q|#PnVEo8Qt(93m37uf`@TR&tKF80JC7KCH23llC{82vjpGO~z1Q6UJ30v|)*q^K7#r(td6<q_!;pxevkQiDsUTL=PM`6>=Es?(+{v3WRvBUkZQ82ULzisifhvb}8ztnc0uR%1uVXLGC16b|dZoIGF9cSE4%_sqqOE>@Iq!9pC)ds$aOnmJqQ9*&$zsRKU)u6;e+iLs7mrwL0jlTAGcw$W5qP{7o^ned3b>kyJ7*g6%iI#D+9w8Zh6Y>%ha;-~ljTeZ^a7`>2{9H7Wtvb!(O;x^rOU!Vn9thhpgV1N!2479LVYRzC5yP|x3sF{D!5hP+E@NSNWtJnr7XKslPYon6<OR^x&TFlg3*nOpDfU5Qx%pGz#bDx|<K&=KXBomizaYy6Lcy~47^#bU3qo1tU*5X3iCe<GJPnP#|#VorqpQcw6V(It`&5EWu?_YoY0>8S|e>*`f0QC7l9-u(J%v)My#ezC;)WR{%G_RB&1;VXrOj7=b|&g8Q1J|ycxD@IfE`w%FGUtMN{Iv5g$?LO0O$HeO3A70ZWu{<5ofe<IwN_jE*lq-K|UU=1}WlPd7qntcRG_f-22s^F7poI(CD*tw8Mj(gJ&JZkL52|SGN-dCuAY!Ql7*juCGcza;l@N-Ci$+mWK5iYF_fx4MuW<A;>Jn*pnisUV43{{$Q)W*Io*9E4M__}^a?M;NR$RuZ5K&u48_xlwEXx&lGGb8z<oVN0a<?mAk2Nt2N<_+|&vP+@W|Rfv@@Ct-Gb!8?+7_;Npbe6R6kFaEk!(2eaMQwtd@Alk%MrRF3fgd@NzMuq{hL2(!1EJHbaF(O*!dwigFEv9W(j8OP^X4EQQnkgHeboxDcZSRnxyR%ZrlAH-!evE5e?^h4bb#@=DKWCC4-j44m#*4g<Ix8uf;%#XE+)@xBV{+NC*0!UII#tL()?uHPRUiH$J0B?o@e$4xR^K3iKOjPuKw5Q7b5+99(Q45BRTy9IRNOg8p4Q;}pWp4E2DgDE=Lh2jQ+B%_MT<f$BZ(4qmk#T`qd^apqBiyw##+<Oi{q{>dnuSx%NLpZzlco_*%{Ck+3yfEdjGcurkEaT5eKUIf1tF2^weyl5cU4kmP}Hw`$mr6ewIKz+S7MS)o%$N+#4-t!JbzN_@zZx8d{hgo(bl~+U@esfoJKaR>bG=~HgpNlUrH$*>U(k|b6OBxO$cJg_tEYae(A!87XXuvJy0(-o0PPal>s9rc5UjFj}W8v*K0sZ1%<&EGf6du~Xvp}Ap8ojAmtj<8{#>_;GhEa#@(KW7zc`^g94_c_1UR65YC|xW+)ahy}7R1cavsoMy_d0VXO!tez9*JY9SSl-%(^?Y-5goLq=FQ;fIx~pqO;yG_^8ic~Uw#*igRW2c`zU$44IrryMDCjONt9@50Tp6{ln!5#7-67oWnO5SX|=44A$I$<mLsa+duYl%wuWtXn<z&vi7T|P$*1u|9j?ICEFWI25tW+_1^Haej&^eNoaqY=tSF5W@;&GahJ+GU+K><qI?{vb(V#8hr|Mf~x0Fj8B@A={M)c9m-PD6#AK#Zh$E%;5BZk-0FEjddkZ15$0QNj}!dga(6beSUC`e><Tx^G5(%mKlhmRHzK|#aEu<6vO@6HF+WT_b!Isgh6_*$%MtICY0(19#uAV>+?@cU*4izlDUJiB(e`uv&LtSRqfws`S}iDurC^zzWE4t!*7^fIwcHzY!P0xA(_aa?n8uNW`PZr%WMCCSY{zA^NW#4M!T)oQKPI%qEx5sK~5az;WQSv_0{0GY3Cq_(rT%^7N_s&)&X=*&0?i?ce0AOLnK55j0WaSazSZ_V1%$w+dgreBXgkTZrXl>jg%;^&c36(=$qt4DoVg|xws#m1Adrf!@Mo5}|Jw;+~Fc0ig4DYo#d(7Dn?tBv9z%E9f>Z{zmKoVTLNTeW{RJH20{Ff1FTSC8|OwN^IvgF#BSDivp+gCf8~Xaq?d@7y~r9g8cM!P(IvavkqsA{UL+v|eXRpZ0^xJZW1;euhk>&`XlEr8kLuO|p>Ol><Cu1!o0B{_O$*_f%OR0Q9i~YRQIx7T;I%YuZ%ZC;Adtq>6i_K^0RK9=W?Z4WbbS=ThHZZb{rXP0xlp_x0(PI1{CPPva7uQSC`k@I+M&_n8uQ3GV61xGcMbN{cWfNKsXfs0zq2x%-v*rOSVxw07fF8ev3uhMrXNJ-r}_U>xeW7*BKbxIlkBC&F5?OG*SDrJ;yiu_&%4Sa(rsdntqo`JDntWuuox0_ZnAV^mlY+g`9n9r?N*GBHy?*IIZifZC(}s8`w#!Yzu%F~Dn){)JjykV%Yw{phTAN(n)S-J7q}NweAXp#9JW4k2#*jVS-=Na4Ue`H~Sp)3P~!i$7wmioG!mt$VdXGE72z$Cm~*_Kc+8R+9J&k+SrW(^fMUivz*rDW#6-@~es{?rQn#hz)>>N)LY}P1nOC%*(W-_f+GoRFqVG<|4`9jL={IWw$&xqsvn0ZSvErxrU$EE89Jqmj!mC`eMm-SSBCaCv|AS$lQ(gl}gCn>waN*<(tl2xQ%5)r}ymddnEga{bN9dAs5))Eaj5sPjy4sc%LPSvukxmE~C0J75Zav*OU0}%bx<=w3mi0p2F#pz?1(nC>&|$kkUaq@m%0ki*E<9U$4Rn%D-m=#SqEBh?I8EPQcfAr1L-;C;b)7%~R*pH!BYpu9W<C`_L8Vbki~t%M{n#<aapX6Md<-70-C^(p0P&0gvusClO9-zks&_N2YaL`W_x~?ZfC)5Kd~C|D@D#RbdlP&BGLSFTJ|Ojp>_#Pr2V?8Tu#&$f-6(b1)px%43Kxb`W?Op;4GIY}c(|2_W5oNyH0o08Yyk4Yb5+W)&H}u;H*#aaW`pxQcA!KNK?T>oIWlWt?WGWlNU|ipcS8x?8qhe4IJrk5G2@ufL4_5U<bU=iU@5$LDa~hT62HK2yPK_i_+yk=zkWgYb$@8`0$v{$(WB3+0hw!cb?$pWH!W-X>zz9@a^fXV(4xT<{Qs!Nc-m_?|xAZWsF%lz`@xg?@861(8(V)1f^oRfRmV@vO#`1T6B#iOyR}ZTXG{m_cA@&}*od*ead@`ZW!C<6tR{5N-CFmyis9srY2<Vq{b9wliq3>7OJS@37|(A4Igxvr3WIb<;H0SWX~ydGP!afBab>h0v*0!?W-oS3RzmqbX4hJQ5t?D06G}=y3}=FiC*jM&`QEUr6@>`FJI~bS*jzmtFVX?gPW$!*ha?2{OA0F07fLsd|9X%A#UeZPkiUL7dNtGow+34x|H8TAk|id)qwQ#(_04s!?-L`5o2V)8n4ReT61r1z=8U-VW!7S=%6{4PUv$?k%V(R^bzmB2TSViux-5FE5!DR$ZY_=VJP7MyV_DPX)-bUj+`NEv1dcScH(G&LJTi&YS^Oh}e}!LqYt|ka%Zwd}xw)6C+mtC_*CP-_!yDWVwktnR*mCU+$`jZd%AmMo<3=Lza1Ed5G`C`8LjS(8~wIU%Wh@6-28?tjBAFhu^&3OmZCfUm9TBOqn$ok6OyO8Cw{EB<-$T8pyD_&4r~@F%4X$I2(5sjmGsBe~abki`0M>f-?B8uW9k3l-)PvxBQurtK^-|w^1X@MuRyxWU)zo?QohcuGIK0d{qGW`Rq{|WK)zU8QtJrdiH?2i*}uwVCK{YI>q}{Jd;VHEEA-t2S!W~&lYJFG33kOn;Q{aif)2=ZW}V>>SX1j?)pbGUZi*K`$3oFex_~fDH2oAr7e6qrZ9_;BP3}YuyG-&?XAZD=xpibPh>Y&e4zC~xKVyiZz$xRX$~QcH997-&noe)htx0dI6J@Rkwp|3ibO<Q6J+mQ6#AKU;*J7RJh=7H!L=6ZJA1(>3C&{V17M2CEeJ3AOL(?89|dbs&XprhrlC~4t;4M|&7aw+55mwXn9r1+(+5z+yRk+CxwtQH$)p}_FSe@7Gf3|qf2>x?#jRqXCkZjCL1@qiPCgPXv*oYbzESIHc+1mK4L2uD<8BQ$bVSMv9oSWz!sk#sS}-1yJ$1Z$Qb^65wdqiNIuipXyGn5`pjGliWHUPx&ywWXJ4B>=T)cI5Ei-(*25WsHR@AJ(H~eV>9FY<U8(Xd<@-%)bc*<9FvE$hMc-uz*2S?{`yL~KWF*4i@yxi_0<bEQq1nJ;>uE%Q5u3dk=VOkx9nzq-1It!{|@KcW7=9FmKWOM9+%nc2sCCd=X__13}-}bJUqAy2))_Xg|M4SIT(itR>p3`k!z3I_Vkhx?yi^swm_oBMOh+mj;{JLw5SL8X}jh+nT^ZhN}^dGDHzTV%9zTR0&BrgnD%7y{R9tP0wi3|u!W{hZUzMtCzM)LPAO-)7)e3yeFcH_m+;eLwCu5FtJ3mRf40#z?RR@X2LP3#OdEfCT0%GDU)PuBKYRDruvj;*M^!aHj_sa1mnUwFeOB8rs-W~dU;H9|R`E-537t=Y`<l_!_;#}fkU4MtE#I+BW4+v&YoPiDQwG@~`J9T2^6nx)^oEY#7wLKZa6Y?e<u&4?dx<E_X8L-T@39lsN>v|*-HCh>3eIuu0Ifq_({QcEJ#XMOAwEJ*o}(CE9Xn~9{R3#q@*&SzP}TS}8<Tla~r_P)j?OH<0j;Z<|Ag2NwT9BlEJXW6!W)YMu8B*r`9bUflzBMJ>YT^7!xGXXg=gNNC}d9jQhuclNOglz9w0TT>bqMbEbCYg>ykh|V3B^5D(2S%;a`FQC+e3+gtZ)xNv*=PklgQu5GFm0%w@~E<%w<}bov{q;45qWShv$)L=Z8HMdOkErfP%$$rr=-DA4AZT@4r#q{p0U>OvT6*9J$<t(c_g9F#9mLwf{R-$skS*fU0iF>dgR~xD>|K|s6y;OLN9oQ9gaHROuT2lyG2rM+mIsFa@x&N8iw)#7*qAjyP^G?Q<Q~#aXHropdoS|^aK=`_M_b7L|69|U4;GJ4x1ZVUiLu|b>A9Q>~^186#-34i+Ju-eMW(cFZy%$7EOb&Pf|!PS)}{BF6X5bNdOSeweFG2!1~_OsFi3!dHwc9l9}G3E6+aZ<JjVdW)tjrK+{ssLfo7kLw5xBnkF~DTllDV9N8jG09EK6yM&<)F-K3W>wpE!6SB@)S`fuwvn8>0?kFMevmnbYZN7hn%Ta!--=G0=lSYF;J@V3eI|idtZT#Hq03A54mc80da-eDvKxe+wm6M!mCQ%UXBw(A3a5I1Fz?(GYv!keNQhr5qjOJoO$L!${!f<O{82`mtKhdJE8EY!<2BH)XM;1~;+JjUGc>hoSCS!BtTJcfgky)K)yXIYBNTZAt{k<g-Dd~FAIV7nVJ`Y7@AZw3;A6l6P1!z0Merc}(cMgZX%P6Dt2ND+V{OoJTNJ`rv-JqTaTv$)LqUE}FzAjy1FX<rZ6;u+uYchxYXVcLD$p&L(<5!V}wYcK;t~s%0BK-OjRd{g9?nwECw7js1xq=1m!m9K}v=Pi$O4+d*j;ezg%GN$(Xn>o0vnVSPoOeF>z~)C=#QhmC$tLu9Zndg(Ole8s@nIKW+vG@az|x1gpiygjy4>>MCfQ|ZphryDaW*4C5Bjuz-I5)RW}bqVw@$DhM-PktS4fHcz4)O|E?kW-K&{dI(mW-Fy>ur!?NBjOb2Y49=wKG+AwYd#JUa`FKbIf4D0dH7X<w4nt!*YnPT5w1Ky1@dBS%?RR~rn>)3bKg--^r39L{3<SzT;~QC)WgTD*xDTL-%k8NH?`Vr8_ATFu=iNVX%qXA-TUH^i*20)$92aBS-E-S;VeC|!Y@J;cj87>Rw{1Qn(0E+p7I^6p{Z%#Z|dsXn9=hZfMsXdE;UJJM~EQ>roxl$8{gQ~qmdK8(LQ4J-<ps$@Tsbv&;gpg*{{B*>Kj^VOS~4WgD7`Sdxuqmvd!agX3-Q1aTub`y_H$)*xHlAMazt|z8ZHZIxOO85A%U|f7;D~r<r>~HvIH-$3qI?lmXb^;)eOys^{fX|9PMTX~q`KRWWPC-91rN<=rUzFhTQHz0$5Al!Y_7*y5xYZ)5S9y^vPA~!XGVy{*u0Pg7R=9EekVYX9-;So|AS39~_`#_X1TKOK`xgjISZPlwl$g<E@WlZ=RWjBEdwJ2GdjJ>8&NpAO2~*xJn0|``i2MXx2vui!2~nB?4cab$uY=Km{1_C2=iTO#8ut!H#Gb`xsZ3ir4iL^-y-6AceT#Rz$1d8`*9wEN>XfCz0r;~<w_5v1JP@0E8Vd_}w)$P{*3kc8dnNRXng{@+jROxWoeFx!CJ|)CsF!P@c=w+ACz0U+iRvU=K5@Y&XqPZjL^|LH$2`#jr?2LJ)aScpHiO=%$gejgBD^N3*FTt&pj=l+NPjaDBLk^YB0}B^C7B8!?G$o>;V@Ek>C=!Ba&EX$Lj(%T&;uN9p@6tJ(V~a9`L${C9YQ+gsi@Kj4^LeDWKB_qP$7x?x9ioH$}Lebn<^NL1?g3s#=HJg@?OMzDPXNgTVOL^DFaaViTFgj&;ZePWGnYy{B<HuhTOp2JX!9q3wKB2f~*X=O~^IrHbIhRTdr*E6T=}$ag?%wQfV*>Q0TID!gCEo)Xy@&%?tSpk6zIqi+B(-4bMD5mHWgdqpmk2v0!xr30N@%TyWL`)<8FTMXVo-9`G`-v&b78H^mv274INBN1;d*{5!$W7QhxHr}~QjosxuJF<bb5j!<KwEKf4XnoR-Ztslfd88;CGY#?9c)1^iiIY(RAa3>DL-g8MB)xM#{A^86(;tVu%q|tI#;(sl!%&-P$DAj?&MMKVL%;i3gz`90uAm}4Zt&o6t(0Sqh_`V3B-!o9L4){A;^WeSuoR$h7>+u1nn~?rEkcqL`yssh@2zmsYRTFc{u{Ak@HbLDI-(aHvsMkV+EiJ*Z7-2a|whkLUYU@M5m93gxaDLILil+%AN+wvX#0ZmH8aK=MJ#ItM9JEi^j%Yk4rV_qtKD053QAA9WoLlBid3;At2{Xso5c^r~aTg&kKr9D5geHY^2s#0l$2c{PMuJ46FWU!ODoM!@P#djF+K(c7x-cx%PLLXV_HJAsN?+zmCwD^1-iSXDv2W1+fm4sbxWUeV)KbfFvB$>KdFSFo-5_r`$FA;syD*dqZaKcTq)YUH9YJeoZ)X*S%|x|nl2{T4BkDLwsGG(#z&~&-pZqv%VtJkc36lUz@eUjfo^Z=N1a^kEfz92!ItGYRi;_xlU`N|dLm)@%prBpTD~coOCDUk<Sl;<eqd5jb7PClDmL-_q0UHbk#X_{ifq?Z?_g-)aVHtjd7X}fJNX7uw!(ImTei3HiS%%$I%T-E0@g_4s7=l3s(7%R7uDGFY)78|y!B~5F8P<!5T2hy4WI3xh_8i8!VPIx>fX<Cw1ry&7rCcJu*_Wdlm3jHpEGEeZ>B*)@Hoh7DZ;S%Kz_^GuY$6r^cAq2-N<YrRBd}fliIEbeKhaJ@NMgY+0$Ov2$Tz(aM^7%AOve=$EyYv6x@#@R0E|BR8_S7rusSMO?bqK~TYVxl?Ws7DK<QAzGTN0+rW+4D4w&R&T_7a!kf(=KNT9%znIi!KOcl0_j^s?#MtfRDFV9si3)o0$`Y}X-sVwn`uJ1S5N<?)(>b4{VQ6?J%9pEj~hn-YedMXAUv7Ga`2i`&G2@h8kF6@Bw57MGeOGT|O5o^8qiX7q5KtsvjDuEl{A9-~p0U@Fs#tF}e)KBRV3>18oJ`}ElGG)DE{|eSf#mH?SZVxBJ_YDHt;{$GTcI<o{9rIkB-fO0>0gPM3y;H^zH;JE`6FAnV#)PA3EQSvdMoZomS`b5pH7xVS(~Mde1|;!jU<vx51e$*88axXL_At_A!iCTvTR~C2^Kh_g^|8)pAq?y;A?`tlY9rb!t>r)`EO|2XENf;D_eyFU`<`;Kk4ubov)@bv2KqeJEmblR?5`uq>9WH6Y3lC@5uw(l01THjzqH7319<Zo%(&d}dHQZp^y?bz*7Vt$P9VL*86CXZ#)&dG=GF?&ki^1UbR6m>AQdDXG81CQGzvCcn61M0g)%^BjTAo0`4&{`a*dd83U@w7?h(j0J$FYBJNpZ`XBH$qNL@U67DXSYGLm!fPEU__=^_DstN*zFhWA%d-&&gIny>cV(17XqALxV8>rKJSqu;xcU@{T*j-cIFrZpbx32vc%l$HhI)MYrv@hH{TF7tRu%t>%s^WT?%_nO)Of=;(=S`<fKI4dy0`{@h2nPO8Nd4rkpOVpfa|LF0tZFM4Jjn-Fgmrc-eY(a%3sDU$se3ElFD&+NbhQ-`T)MM47=dGl;G;O4hV=V-$r`3)sh;!5w8^*QP!<cDu9r<{nbvHbBV0ed5_&hyxV219sx|l}--)J-&=&?7m)K|ZOg#)$Z_$cN(-$x!ShTCK5C|(eU_T-Ttu#a-Sjp15cAcwKOY9a(dY2;Kdr4Eww4w`!d+NEy7j0Z&|VdPu{>Ruf^KQKw+v;n}th+9&{!H9;6O@Y4nH$#ZD_>K01{tdybd(C-0Ut@Kgev3fMJi#s5-Q7D=dP~}rm^utIQXsel!vmiK;RBQ9qDR`z-~J4t@Nk@qt)q`$=`^eu{V<D;V+%HiRz}Q+y@*AzFlTrdVLW2XLm6C;yF0l;w+svn2$;uE%<P{LcEogb48{QB@vVi>PjLFcZshB~eEN9kmEnv;9-&I-O-=-^?wgx{esrV(1-4i$EBf~EP`MbB`|d5>dCKoOc~iS1k(hXu_qD_l0sGq}QQnP&A@z(e-@nP_!Cf+&5rizNPnX}C2VVEmn1gmmE5Hi)E6|!X#Ca6BiRa<6a9l}&hFs~obT_^C2<d}9Ns_s+9+Y&!(_&Uz7qjr{?_CEXB5T_mznH&JMcsC+l}S6Tq)vp7|D<&}rd#13%m>6K)QCfez?XRU!}l>_0Fhu&acIYJcuf<0XVS2tFz}`Uqi;js`kXJ9W_cnOqau!YG{}u;2f`k=A^l)zYaOa00Pf{74Zk9hz|T02#C=bqIn^YZVuY3&qb(2YN+wgYWN8z$5^x>oKtUTg8se=4z~Rlk39JYu9OHuYKsYewOeQl;OcSdkBHAI^x)9THaJ3wMlC<Ob>7k%#xGW<YQf@5KkZ9|FDJep^(kCPZjGH8q%P+QMSzz9TD9!Itd@<J7aUv&z;NJ^Hk_t4Pp-u9ql=P`{u;8@2fP#l#b?Dycz8WV2th^NwLH@<G#nvW#j6mSa`vCC{xn-Z7@6nA8oJzX)o2RL{!OhoM_cEw@#1s@eU<Lu`%e|nT=4sOh3zvJk5l%OTtWtrPR7n|(Rg0Nd<YJl@8V3tcgcL!QM^M9`g4aN6+N*ZWny#j5c2w<DA|?jPlz%gBhQmNi3jq`Z2@ZhaXyw0`5C6Tv)Ya{)5XjH>p9nvpj1gEPb$<A4->Z*#Ab6G2&FAv1eJCMyDlLzP@zMFz;gc28_%2qU`$GZ3Df{P(lm>}CMA#?-{rdJfTdGiNV+9DLdbN<wr?Ae-5ju)dE;{Q>c7jLqKkam{^~)LEQGbt)p`||p--M9Xo<iniECEm19BtReT^qi)8e#-0U_Ejs_ym0!6wo)anDtR3HO|LFJ`mnxd^}{062jBXSle5Z6-EoI2pBRrWE4&~=OaR=lCnUh^D)fFLo7$903W^6f7*{fr?jps$Ljvoy+a^0;#NZU4qje){!yis&c@IjAjctcsL?g2!Y<Z@MAirO39Zuzg%wJlRlcvZe*9WpI{oPWk;<n&-T(O~pa?2b&Piv-IvswD(Iu49<*Z$~@}7(lJ8Y2h8<G4NA9BeeWeO(s2pArw3Ge@~?o?7&_=onr?f6f9eJo>i&{B6K9_X&IHM_Rh`lXX|!fC5}w>Cb?eM0xvkieHb20L_3vRHR)#yH)45C7e^ZWtUL!jH1X807<Bxhvp=QaU-Mqx89&nV1Zf``$xb01X&0@JN7eH*n2(BbKc<<K6_;j0TYcJQSw;IGra@00UHvD{1`x2%FlvfJyzgl};;>zTiYzC-@c^_XPukD|rhE2@&E7P~mNaKH!WL#u!162nmn(653du!WU(I^SR>;ORh<ZU@FtQkFol+&p`{H{92t)NuP75)R=%9AQ=2~x0TMfaMtGrR{;n&xwOch{~q?NUn7Lx9~;7HdtM68C#5$C@S4vk|0N)R1cXKc14J5N9n$Ge?b9k7uvYlhXOmG{Dx=Ft0^~{f&Zp~0U#`c$)=3?^bTw9Q>an$qQcma=v(i##whzr4I^mpF!bf~a7^$qy4<Dg?(7X9nDdWpYYuFl_n0VIqoZtteJ23Y$0}{%%KiSH*9cw?73h_}{=lq8+<Fl?ZIytROaDxT}8Xdc~#9}P%bJ2W}MBATqMI_ov2c>Dk_GzLM5}3k@^~~ph(E%-0@cG^%L}&!czYlY|d_Zc)$=FYR5c*wCwWro&!RovF{1kI)lI~OO)N_9*#s*VAO-<{ZZzGJ}sI07`GpaRO2%Du<T5p#AyfI{I?VB#8Y1@<%63<6g<5%h}-D84+wJ^$up8)5R5-g$Z=iz}xSRqzH!P~x-Z7XciI;@XnL5KY^P0~}JGyB{=7#YX^hLgQ}amsVDl@Mwnbnqeiqdu)dtxxmfvxisXQ~Bra+<HfMhldW12MB#Qtp3t@^LT3`6apds;8!1eSaXQ9(h8%LALG*s8`AgCqodZb8KFx=1kT`ZDr8a_V}gw~)(rxJD@Zsi<na<7k%UU6ozmk^JK-bJj`dNxF?eUdzyJ{W8ZPUbHae93R?@DPx<~jPY5#<<!d9WIbxO#x(v}oTe$j)K{QOP%JU|9sVrc{lr*t~wv~oJ5KB-5WL#2m_{?}A4{N53^hmPO6@=OSUfUxjgq%5hGP|k0DXb!9M|NowkM6>VPLT}9DurXZ`=fiDulf{L`sBQW(+(!6|!AO|}X(7gOsC@Y%R^chwx3k&^DHr!%Hw7Pg0V@H_a=P|rW0_2xJgEg$sE9f0Moszoceqxj_0>w9`$2`Dkj1yiHKVf|tii(JW^QPe^-Ko`hj$spYNlv@9g3nT$D;ckk|ekZrkie(QG;?bK0=x35g0*Ykep4u48s^Q8R%L@wyrTOCxsXqN9UN%YIJmk-0mB)5jkn%RX1?VH9ilrUX+XwPq(6*;d*MY2<L>}s*4)xm8OaiVvrBFr%v<zChxr`ud7f+L6L!;OPsE|6`N);_MW!Kf}$m`8BgspQB$kaM4_C<yPeLiOI^gw-FFnK9wG+UaL8yZ^ouV-En#<z?Q<sm*L7Ml2!J;hpKfS5juTy^&MxNDQTc9mlq@(4IM=xgGH5%HD*+NA^I>g*D|n?)!P<u3=Ikoy1|TBTU-ttUEk9aRnhNJPiq9-43ju84G%^*5ok&+BG+AGBMHLj=`qB3+^b$T;xUnUIcXzp&`?+Q47B7PXhC^N8&g#?TM|L#u42Umj5~}kD!{Jn$3spzeZiA!IV01*oV)N;+G+Vj?9aX>gr=psOuk?zFelpeugTe-v0jD#aY0aKjBa6H)E>b@D6SFh7%3NBt#y)T-^cZWTk!Xp2RrP2V)3k#d6cENu4jN8DQMnfZMMgp(IasJL3tPe-r4Fs%=Tbrs&j#gzLD|;l#pUAi_?-#_MP@aa{khd%<l5vmHfhSFWo|^l>*5wj4q#PPRYT1KC-$1>C+3>Rr{_)1SM95cpRsG&KZET+=7CKCr~avVb%*6TQ2kvn2pu$4gHO{ST-O0+G8uT$uxfbOYwrSDjGNoVVR;(*P6ulyvA6{Xo7<R*HB>Szd4ATz@R=6MCqlU#O5y8JT*~#^Bovg0h}RK~1q}hiV3y?jvLGY1B+)bvUya4aqB}xb=MKrjJ9n3%^KT8RE^4rbt#&atBck2Apdx|fs7z}tRR}QMV5V<w;y(prz3arWpfzp5Gg;867(On7wQ1w84;Jo~D3ptP_ujW||I!Vgwl_w@hBJ<~F$VV@EL7Nlg2540sHQs7PNg-oH1Q-Y_Rb{nTcdF#tqjgh{MO7A3_)JdIpr)I+zhIzt`1r&a){fztnp+8TpUHWAlrDikgBRacX4_0%OWV}Y1mosBdbhE)T%7d)4D8}rpX;?@PG(7fSroQ>Aqhn_;<~{x2mdk$7|X(6@DH)=w?)v;!$O}f^To&-3kE|c+(@j0A!*7m-ifsyVf6O9&SyNQTNiVdfqD~bx=E4=m-EnNkwMC0fSz5AtC~kz>P3;!~;X=rU+_{5)u?8Q55~oZD)Nk!fzNSbx!-ctvg57fRErYR`>T0gy;|ds-3fkQT`(VzJxN;=T?}01Q!h#jYvaxI~Eof7gfc$X%JBCT2L2Ex|7NppRZMWe!spq<JY}7kQcLrBFJ$bMhZCVy`orERTN{*SNqY|ZB%$4Z{E6FqRy_Sx<@*HqI>?Y|1^IdZOrmM=&`N2sZS@@<B6VV-DvpUzb-#NYn`(-<L5bid1j-3FHwuCh^DE}+NZ4b;`E4WYEqNyyj#5mBn!74LXvdLncO(x1Lrm#LQ4;9oSzaB5>f?!?Dy2!U|flouEcxxLD+6P71Kd2z2|@=J=ztMiFAh)9jb8HoimMix@bAhQ`xW>uiFgc?M`BMElCwhJ$;SNr|6riW8<m&(X2N#IP!TvtMx&5#Q2ZcTEAD`n{47g5%*DDRzy`fFikr=mm`eNd$t^+D9nT(_C%WM*jYeprzvRdut9GWING1&O!(+qQo6njK*3dTFYW$-wBEbbyBe05@nsk7V$O+)iTX@TJfoiW=+o9^jnL4S+cNcJxzp>{8%s-#=i19ObnnhHH}VAwB8r0-R2-rO5D?}4u4npX9BT`V-auG1jA`0T+5#l0YOQH=P3yj^)BK3rjFAG(nlKbo46ztL#1|J377UB!W>_|shQ(rWenFQF)m>2(b9-R0KW{9#p*MXtT&aT+4W=A6%K?_GY3unW4bv#fc~4LkcRi;y81HbbC(_1@9mNXTf~7mxaI5QB^tEV*tEypL%|&vdaNc>oHZ|Vcj!PWV_BlJ)SS-#nFzEHH>kxF#G?vh{<^(vMkruq^mvV6UyTJ@SI@RNI=p*M<hw^(4Av+i3?i_TbXuW>)A6<)_R-qH4qY(dm(0l9tukM+%l+nD70#(w;HXdXJ8rKf}8`N+vKl<>44|=$*hkBhpAC%F{=`Q+7Pbw@;zpZCFHY+5ZHfEOn+%a1%R>#x2Vweak!*STIeq!~9?qHVL=|m@EjO;t>c8{m}L<eV${g6T|E5wb$wixul)VMn7&sSr(j|1~&NE!2)Os+GXzefz$t!ueE*%qBm3PE2HGU&oQCA-{)h7WP0YFHdz4qg+D;!J);DBVfdZ}g}^X;56@;?i&3D`SNuvG+(?@4_AxWl$OwFrsRQB31-q`st8yB*+8Lb6XV^&;70uM^8F)#w;I+_o_n}jxOS!QFN2zX=3ZS8CFfTb(^ZmgqfJxViPh<Ka)vo%#}Tf-loD$D5;yG?!=)eifUakXc(q@cr$4#1`B&&*Rm-(cn=n$dnx%HMSIoL@Li2B?%vAb(M$xfov7q@`90f!9-}Y-ARdy5<l%TU9L*Cw5<i4th?7bX#mDhVL?#7w49r+#lmSBnAV2~Lf&dg^5|^%oYz0|4%9BjpVNEO;38XV@3^6C#R?Y@CVR3Ap8`Tc_IAF?B)Yas9n0lU-=D(Skdc3iFonTA9?6H?+W4yIx-hgwX5;rCa6+#Xy(o@dk*Nf;L?<1&nW198Qb?6(LgQ_6F3ey3Pd*1G_nbDzQ-OyB5M<o4%o3cz6P87S)nu~Lo&x)Ws4K{vHp^LxyuYyn}x4qxPG1MyEiNek)S4(h_;XXgRMv%uwPLko4JH2JknN{1~D48SW1ORbTL;XRm3s4@_um^i`e8FU#<L|7-kCMINuq5@>YnBi62>Fpi(yB#SDl^mG;$*Tw^t6Fy?m$Ay$LAE#D65aURuR*y#f2zD*fxcXYteo(r1oLAf!jKRzI|zBupL8m(F1I3%PQdhUbw|;v*mxPh$HdrW*R*Qna{V@VkzyB3ds#LxINAo$;-L(B?0F_Ep}jc_p5fA*h|&6O-PyP^H0c^uZf9xlmS|F2za~?1+F`ww1AdngZp?V0D&gyJnpv86hYS72HLSEcF!x2ASN|upc>UcfI}k4!})eB`UHBNc~3jG<W#z77Lxl`h>ZS(HntYS1Pd?JBvjPfxE>>PFUzllNE%d#6rObYjF_FhEqg4WI(cdPI<$gDgE>8Ye%sLuv{`J$>alDzny=UWw2d<0tFxWZFN%03u#~*u#^PlL^{|iz+DO!kuY-IF^GNsc5fq7N(uaP*M<u-W6o{@{7#$DNE2s{ORObrkUbfW{Gw|c-qF|7|Kv6?mJuU%($;lzF0MSvF$^~&K<5-si;Bu>6^90i|$N8EsLjvQhuwcZ->1@y@Mn}Ot$42SN4<GFgur85el?3Wwzh@M@OswzevY?}~C5-s;qduDL7)vtNUO8d`g;FQmqXgmo<Pfj{!nXr7l#<>?7k?uFJ%su-xQ5S^WM4+b{;u0;3{S;VpiChNR3Ggyw{pmyXg$C^0@|yDU{MjNWoJT<8umsLTxy6)6VaCzP$1%p0$Be`9H%{_8^&F><H}4R(ODXQzoG)M@|JG3LPX_`r+E-IDX+)zuLWk2l`HX$J4pm>BKS8v2T|z7Gof2wd?`e|2+&IRTLsr8W<GQcInb7pnQ?`mTr?Hv5P)~(#`&-a=h9WhmL$?{S+pP^@Qqn0D)d$_zN`;TlabMHVeauAUrp<19Mm_8nga0wHV|IMg*<fo-y%<Gvq}T=-vit#v6101+&*-;X>$*V;nB3g>`DV?kBww%;{lBDC_oMzWYhrFKnI*U+d(lbB3D6_=t_ZV(GmGHUcqs{Ui04yz|mC(5CYfhM;Y0c-SnloUgA9D0u+rY!}UfxLS!X`z4bE}6hsyvGhs^N<3l+A>pJNVRP3ta?sBh|ncP}~7uKcCi|9VFAWuLwd!3|^Q3jfH>j@X3qaaun-5QSCDGh+naMpaN<1n185X$W=$_y^1i*kVOfY>k}NH@hl#TFe@$E>hmceVUx`T{~BaD-;AGCG()7Avy}kFLwxavvPip)4}qgT^w{)D<C~e98`9E<6?Erz&mH$;-pw!Mp#>lhY4Q&^}4K6H?>;s0id5viu2QyeL5fUy0mD6OFsQC;6a5X3ny%8uTs&=SO^ifH>@oyD4SOXf0f<UwP%aVO#_(IyTzXC#QWlX=|455$;AB6#?-DgQ;DIA$u6THD~<y>-ZW0-W9@<;!n~D!i{OZw-BUBN`ZS2wF$+f6&Dz4ulIb6bfZCglu08Vo8^n+;s+}QI9g)8<VRo@00G<zb|^rd$T+yJIBn7}ZA(05z`K5aWy{QewpD_NG`3@idy*RSSyXPi@#?t3eO_7M)fRvj!xOm3qittgTzb4LTvCiYh8^$_98}A@bBd&CmN$>B^QHNYq`q%1_&m<@gM)Y{nU;y$R|432W;!kfBmoHZZ6J3j8Pd?0`>aeWbgS8CZ9d#Tvr1nD1fj6JbYz3S{kds^A4e(S1Xoep%*vc))=q+1b`Q_QCNfk&!rOb`KP4KF^Hy0(TjOB!lD$i}Hom%;^AphjvXYW|hw5})^iv1s=zS2n4JRP@E<Yv|)#uaDqlVyy@{794k^r^Nj+zc^0F3|@!;4xXq5~JGQ`urb^)B=rU?+HT-elV`DX>5oun#hw(;p^E0r+nYkQ?*{g|sl-T%fbfs$QOg#-^=++YX||ax=)^9$?<Ck>uUo&XM8V)Ti+8-cZ#DD`O#bU@{hqt8as^H^T3U`F?V2>WcJW7%vjkF_l7gu~+RFJB$<WNez&gD+6uFo%T4JselnBR7Tc?m6AkggmnE-4=9@3WKX4glE_;}E|tg_sKwco9TmUiK^l-lHH%KjYSJ+r36IKhyp6Ucn%q}qSaubS;w;jBqqe=pJXLp<p7)?<*a}|ofKy4Vb&XOuD<%rbspy6f^kmIM$q7`|Vv_EDj<a`QD7joGB<LNN&Id}FAEYg@C$bD!($)LrZ=FcTnc)3qv|k0TJhA>SLn~fbKbI()S4=3Qf`c~U>Qy3WL70d&>DmK8RFP!E#^86L&3s@PWPvU~qoH<5sz5&ta8hL05WzGk5jl_j;s>md4rm+Z(7xv%N(nz$xc5tSypzS&xGG&ho|h;Ahm$Qb>F>0{81gsWmj$Js9onZl2kyb>C%!AEgkM1`vcpg~F(d<&rIAo)2aQlg+f4>D6m8~yZw+t#;?lF#fuk8O5zgoDVl1+^J;CSOX{~}T`;2Ba!F*pb=O+onYhUNp72D|QQv`g{4}}da6rnayr6naIC-Vn&)69~yGPk%?6qwU$bE_6^g*sS|Fl%^rO<W<jlnX!2OdOnNJ_PXvE3c!hI~B`;NfPCpN-S-4$X);zUWXidWX&YY`Bgd5E@c2tO}q;^D^Qv!g0wBvexnDF4#qHqMh3Okd{ACV?*orBVa~6~fR5g4>?rq%pzX4Y?N*~?FHsTTj!T50AZSy07!Mn09kBHbc))-8SMyHgpauhRA(|r29P{ql>$NBD-)#mF7*mus-Dl_T)`_BH_nNo|5msWB56KHm42g;21D26pW6`7!>N-7M`=E5o6y)uzP%Zl8RGS_2i^)H63@mYeO2%nH5eO>jE@wqUjF6C^5kw%_kkBT1E?ytft!-jkNYA-dsJ$D3L!nuLE-DuIBw#@P)oHPWu{aGEgd6{di%M|?@~Sq!m%U`a_5dqMuwOF9Inh^%<$oo*y5fQ9$Fd(i9Sk*T50A1bdA(|3?QWyB?`HE4CtB1Cwt$1eh(^+cyH{JfMseuZMN!*F!tv^Bbvf}@2b(6D*yV|h|9WL$w|300pKT6JtfaT_6ASsD)cg*+GlB*yYLfu~>i=XH@S<Kks0pUT%j}TU_ywr$>fm4{NqOQ3?RX_Wc9h#2i1Ozdex%hNBbbT#-Xdl|8F?ZkI)?=|R6>;MLa)_`J!De@F`<M2$V4h%Pn3f_|7e7siM9=H{^s4MS_~6Y43Oib>Y(vF5KI4_jmzCn;Fv~}sn%Gbh~v~X2nG@A6J8a4!{vM^mh?vM`D{fpB(CFrQw35df$~rV+JMlW0N6HT36fAFiZWPV{6F?X10sCuqQG5upC{4{4A<I+;dRAu`CV=PC8(*pna)NXry#NDHf47lkSo&KULSvtUJ>&dEqg@rmT|+2p9lPkrd053Y&lvi^W6OWAT>Rudt0*ia!^%JqihH@5!`MG3&wWSK)Tyehp4$*8R`^q^C!bY`L?YUUVcQY{LK+sOfLTq7z4Q0X4>0Z{t>u_0{*28+f?dW&HACaiN&|qgiF<R$$agnY8a@ClY*`vM{J=)esVUy&&c|pZjGL_X9~Fq4ArGwO$!5&8CIF@p8U3v&6kZ1e^Vi9Nd;-!EPz2;*sV`51A*Sw^8^CD3pB+aIr>mctJ*S2F0u&sac`lor^f~id-{gGSn#?8N5hb(+X+x90~Nc4z@${7_m%-pZJEZst|PRMvWjuex8*~(TksHv`WE_wMEHIgz;`xCd$HlA_%?Sg!qg#|yNpP-nEfC=4alsR;P{%7r?sii6vi9D!HDT7R~^LrM7#z~L?PQ|+Y#l8Q*=0`BLa|=w#OBCn}P|-CmAY^V%Pk5%-#rR^}g!<r6w2<1V@>(gZ9sw23+Wumaa>^)OyjLgwa9%XI{MBr`Uz^bLd>`>$J@qL{$yFPzy2{2JIMG_@gLtVNrw>d=8uF9NONj$-|~RVQltX=*g4=?sSWUXY-f@2a<7|M(egY-1-W+VYK1MtTgKsB+xThWCZUFW&}=j25&erF|26oL_WAXGl-tS@ST(Xh&-&h@ecEJ>pmtQ%O&>2rd|5(WzO#1k=b=Fb8rn?MV#N8m%PM)9Yw)+rb;wxcP|f4-qsJ_b!4C_Qxa+2B5}5RakH7=gVo?3Su^{!?CB3Ikzzzk+_B@AbtZJm7d%jo%mEH`r&<>|?!HLxEZB{<Y`owdiowbg?6dL2Z6vX}xWy}{l^3&ZL8t@e3tSIgICj@P_<{M&0G@jol;<~IGTo#HyVQG91@*|<tG7$2q&ryDv8%ZmM2`f#)dQ@9(Y~v`-|<$1@P=($2Kg6+hbktn+M6d);D-8n5!s{8<-XebgxB?Uo_xZ~on2Y&j}fL3$aKl08&N!~`Y)ieEx3P9;m8#u@e!5x|ESgzQV@Q{sguhlt5|2MMdP^O-y)J!nYJDv6ey$}SD$f8%QM3KNP}=8Hl>shk%(|td67+9O3wqHLE0*0;R#)aZix#Zq3=<QfH+{1w_R^FEqAh5wL-gUzj{=DZIqtOF&Qe;yuphEntVyPay3X!T4C9LjMhD>#L4+30i`uj=5bU}<>?qAMJE)CIs-+^UDyw@VGGP+Ozd|IafTF#2}`gq(Zn1=_(p)x0YpZ)DO%f(uZ^HE^OCaQjyuU{E#Q%Ihu;6Rv8k2=Q;``%!l6SSar?@okCC~e`Cwk6t{qSr(W!~%x||qk_2j!$gRyfb7E>dO-{oE$8x03uZ9f~l-i{QrwMNe<CJQL9OFQIUq0L@sB-Gq2#1`%cP5oL$-`^Cc#O*zS2XIH)X~(eCg&_WsFFR3MUx~6sw;?YDk>NX|GEVcI(RCjaZSp1{FZq$mp7Y_Vph_bKdjO=@teJpSx7U`WZXM`;LWxG1M0UcI9~@ge^i{=r-mmlJG&0?bosNsSds)79C7BxbTaW-@I!~Q43-pP+31>|`Y#&_ndBsk5>}3I_S_oT!dDYD>8MIlX1KhMsfk3fu#Ec!fB=J{wgs(31ib9Jm4>bc-d-N{fw!{!5>4F*=v=};x-+bOC|KLFEw^#>g&DNCr4~s%4SfDL`mlRF5$YqD8a0tW%%PvgAeL08d8)3CYz`S?+sulTWBj-${F^NmE{x||-r=MI~2u(s}2DP!_UDM>!YG(jzb(6W#cN0Z+)%I-&UR{yqo4TN1PJ_oG9b-rra=MMV{tD16{uKjs#G%-!^rlMVG!!G#63>5-qe)Sojdx;MlJ9PQA;5s6`1J1cVvy)<-6HhFj9dJgi${trS5?`$#V)o{21=5P9u1n@JBk`u(V&pt)aRa{koxq#8$u=)O0W5OW*krwU}<?u22HOqSSu1MQ9lP+B!5I3V@{Q{1e3r#9H3q`fW9g73>9p8AOaUqFu~WnEZ^ph;WMMu4n)=aP)YV-dB};K+63rgNFyANPKF-MlHuw;rmT<hB)brX4p|#zh(y^6FR{Xqt)vCW{6JNyI7N{TGoRvV6~GBRZH4aKnjDZ3?pn+mJJ0uaUJ*Mi^U%QzGzD!G3f51cOj=Hyhn$sWooZUsBJ6fLMN>(cr2T*pp`}wpy5cbAS3uPiMNj(^?!-)!co4u$f}9@-tN@^#(SX5UCnt9J-}EE#-29XC^Uwx&Uvl8bh`NByB@77>>pCsxtv*&H9IP6LDW#Yh3xu?4M28Gl&_7RO&^<a=TJiToN^5bAw<T*aZf+C!ifJA;wwvP%?v&qB;!$qV)=Zb6DGoU3aAx=78=A(RXMu%nZe`mE`?Kg!im9koZ9-*4@YxCZ9X3XEP>wHQ#*Sq{VT>nBor)Nb+xrvR--$pnSk&9H18i~U>&XcV&DAp}LinNq@!-XB0%ES8k^t)<`Z%Tx3mPxgX(*IZTxlLj>FK4cq93rDdNJd&&qR|$W0?$(jR>rX57!b9qdK#&;Qqvx^J5o78Tb0dcd1AWVx&23PX+j#1NbwwouZLFt3W+-wV2PvwD>(`=v@L%q|`n;dFb}t?UYo!N#TqeC7q~?87Z3g2X3K*Za{TAm>t{!zzB2CARm`@pzD72J^@@swGl4=j#`V!#5KSycVJM2S)T=x+s;LY9F<jn?HUn1_Z^#Lr(?$R=8_aEN~!yu{1$>Gb+CFVBigViFryFEpv*<XO`O}0k=P2Z!vNj$7+~o+XmG0GLI<!#;m-Ff_x}WfN`dHQ4#`6fRr6jpLfguF=Vp_vEuV7l`rW$_^AG6wpnI0**lJs=zF4cZayd0B87pdc=#&riioF>k*7Gcx8O21I<rHT&DM61KgRfskMu3{Q2n0u*3N=L%bvEvzM*RYk$>|yW-Dy<ToF=;h*IzD0);8FpSPxDkBHMEKI9tcD`KUJWppLk=X_G7IM@ieqQSMtFGtI2P{kwkZfn{-T+V@Q;C5lO$Kb`kLa-ktQ!LD}KXYaec0|VW6mjsj+YvYXoNj{2}*k9@s;}f1GgQ*v~@NxkQoHHEwo??Jg`$i#ERUXB1WD4SY`#?Uf+j`5}7O|6w$#cT}D4LuTWnlX57pi<7MXt6`*d?D^IoY6i`PEszQZ4;A7KuleEP{`cg3z1MkA>Hz8BQlH{S(LK(nGfF_NoxgVpE!RW(6tC!kVoh$bAIoyDx5CYNHR-p>97Ik0~gzMayBnS9zy=<hy8onG57dCr$_QukI<n_+atA+bia<PPCDe6-rmqSA9+e`&!${k=`UIy_)I%kOMEmC9Hs2!Z*gYcb0zi>fj>|8z0=DAD};e>`2^H9Vurb$WKiA$Ul6B>C@f~X0%3ZKsxB#JyuS@5Q9_-{v3cwfIvNOXoTfeHOo41un^lCKZB*=pDE*Uh|6+`Ld#{twd<X{gNvTyylP5}99~wp#upSE(l9M#D+yOcoNX@P&8rLGRv4d%{6*?J!F$*zQe?fipi!4~0p@%AjtAE8h#a(A$c;COr~_^|T0{9{gn^%{wgpH1Llm<uDLxg|%>CJhBGOhyBctb0?W?X<fTal0Xxh6>(Cp=Tbm6hk;O<q*chN?WKq@`8lLRW5+<W5*loB(U<FF4-#0=Iy)CG~SQDTJ&&!Z-srfZZniG0t_k0}eI@-XL@o^;Tv3{wOQ?521~M~WVse<_7M&?fa&U~T$(;SFQ+bEUbAM#^XED{3Bq$R1EB6m?Dx6hv|wkAXwNz;u4zPP=S=p3fr+iXZ-rfr@ZVcI3g4`%(~b58myr0RN!30tQFBIzm&Vlb{}G8YCn&`+vC@DIv%|JQcl7XBR@ZiqLw|^o;fh&V<p4DTvN2ObZQ0Qg077fgCR%f(1>*7Hp-!(WSdPUPr3uIsaUr-tY&l0}g)Wq(yU?(Iv$~J?G~7q>o<MzjR1UzBTGb*xy&7n&&++OD(BoW?Z++??vj?I0y5nW-m>bdTWeR{jDbR{X*UqP$x{A--OdIDjB$9nP<-Gc7nlMK%45Ok=$KM5^uGyZfdE5VXecN^c!xNi{eBqZ#wSMOdZ?$dvXL+nEDUtOvw5$xJ($V|349r#fHxi?u?HL)nk8VsVY<MORczAAK)fkrfEm(Tx+iTG_f0hXrZiOF@BX_I+wZ1b;H90=F?VGUSBFYa1Px*|5LdGC-*MpaQ(~hFIl5E&M*A?{+uR83!M`(u1o2LY_2u?_<kO}_=F21P(cf*lPS?I%qUrVPD2<5%YDnm!^ftpm|uWeRF}<D3pG2qnb9StGW^n&+jr3RZrx*^3z8zbIaC|>USge#p7?luA^6WbuFL=<8T;%<Dq39Ju{D6|LYVNOodGQ0!dR;_%$d57#>pCz7EQ-Sxl2f1rbJn!8=?oJfI8J%)8B~XBd!C`Tww5zqj?}8AN#@WTzP_@&unux6Df74R1idIg?F=%W7AAqT9zVadTowjC*C!PmLF}1-jMCO6M4El%asZ4dn^PqASuZy^y8jjYDUTrrW(hN^k@Ym=|fWdyjDjWYb~HUk_9V8F{4i{d&N%(Z9Rd4vWSp(xgR)T1$O4aFq4m9O2<=&jYLE+4s@KOwvoc9@+eN>tp!cDaH&&&Nh@ecb`g&@7%bteoZnCoF7l34tUsp_&0i>6fOi~q1r`QB<)Jdyez=$QBGSgmtGh@6{WHN02Y=R+^qWa0^TJ*|Kqo{32)w(FCp;4|IZ#0CE)0D3-*sML$wwU!)$I6`QMO3>Mi};1y7MNFS<Z__!pU(GC#CpZ0Ah(aJ9wqzb=sJm+uZF$#vuY&N~Uyx0nPIvgdr#Lb3>9Prf-nS3_Cb%wwIn^L%GUx<C)|P+<(I?wvyp_PCWrXS4c8Q*I_r)jr>4hFU*eekS={cW34}Fxz_Dn3pl>;%g?g`1?Rlo@jvwq+1%@wn#(;CZ9F|BHQy^wGPV_6mqvkgJ)0Ag7AB+Ca!#dD4wnN>3mZ4<veRUBxEWhwEFG+YS<c!3G#b%*8C+|jQ-V`jIj885ClVBzI9aPPahIxM0_~?DuQNkimc_!so>vF)Zz$)3w#gKMFwA;LhimqBwl9`X(K(q_HanP15je0EMuX!{I^SF_F4XnAZ{0KMf5@H)B@ed#?34=SHXUKon@HR2%HzmsD^F#pqBO*$j)^}o8SO#w00PmE`0!}PyZ>||-l9+C#D6I|TO<T(ZcoUgcm$vl;CEui^1~rWf*j-75jQLH0}YumaI=Hg8Pelz$vJbolnrFuL{0=j{h@lh66m$|DrNI4s>@n(Drp?XRSmKSz8?1?25LDDX3GvPi2Ruws>c)<yWSKEligH<qU!ftISB6aij*z*w7=T+;K2%*Bf(z4h7QV1e^FWT44=~8v6h>3kWN?d!r}Ik-Xu6V(pMXW-$x`hy8hsA!^OFpPq^%rZ8aCkn*e)ZUvBMz?je?rMCg(PYm9F$$B^o=v$WJH=R9U2!g<RbR+|Ujm3uC12Wq)vXncmZteB3AU_qK#RhRinYccpd;gGTxz`HK#TvFS&Mw{RNLPjaT`O9}7g-{Nmc!_}4oPDt<TW)LC+@=vS!05tF<KO_ncw}w9(>@9WmoyKhLq#TLoTziRaH`Dln8H={F!l(OEvQOQPIMZuFdq%*P3Xs#ND{Yh%}OGsS_$YolPeQFRS`av^_s|{Yp`K#DtcM$fTXL_?#j*GAX(d3^53UsF=GNJ(b7aq0BfO_S2~FlEp29i@y(n7)31NkkNIBX7b{Sp&-biDj=|YEC1FUOV|M{r{0EQEK~s~H%E&1xJ^;b|t2rF8zn4s^foGczhyq3*oTgsfhsL1PFO?OP7%D3OwN6O(lQ#T6R{k)BThb^!Zu|mAx$W>S@*w&cV$KQ#Q!FtbLAj4A@+)d<vOaxS5eror6NUITjJucfVnaxnC<{)7l@U+#YT!#)9>Qvoo7XQyJjB+t=cPcliuBOh()V4`?kHlR0OrTROpqGH@XjNWtN&ohsviEsr4+74lRw$MGIXOZGbqa*avDm4Y=t7qRz$_bL61`K4U`6RvoBYd*0^G3xK7%wrhBZDL^~FPR(7Iv96+k$OfCoKJvW=?MADo2Og>-Wy8-zAwg9iOnSP>_X?l}Xa%t+92R2=?QL|faUn^P_*JkH#F4^wR<P7ROFU@+k)>TRw`TU2&`y^`^IPw)ZvG~1%)upvBGop5Gy19%VH3P+qK;iomDUV+%@c?hWB*kxymU>fbO8+Zz`V5``LC`aTDC5eId)wxpe4M&rb{M`%W=h?OAf2Y%lqsYMz3pZ%of(rdjSUjFkMeJyT&YD!DQQ^y#n7ZB(AIuxvwFM7S4{4}Hu#XWkge{XTFf(0x&~UH<e2mgqwF{zIJQ~+^^&{el*^7`cD&1Sz+%v!=z4!gzL=S(BQ;8c{rSEvZ?-#bau}2cVslbJlmZTjHw(B<jnL-V-{%@IR%LrBox&0u9!B7@;?KnVGaLlvjV3MoejQ~LaH}IhcyDtwPxOUGkm#NG7SP|eG_XM++N4qbgj+pzFkArL3d#pImY~k^m;CQ+P|QlWrMR!F@3|#39aove)Je!o@1VVmaGr}Fg{wFg->4e661NvRn$as;?Z1uQKY-Teo_nB=m&F5un6zQY1vVgw%Es_^a`}mx0N4rNh}QT&!ba2~&E{!UN35QR3s1t}S%~$Qo=*;VV6GQC*(<n@u7B2fGC62do*y!O>}!~X7ck$*OWnyLC;c+t$Hnw+;zFY)C!=f*Or7jdfg=R7aKCd-^pK@0l%4hRwN$I&azkfEj7_}h&3jKKECnb!_R!%I@e`NV|7iY=Gun-|u6C5rHz*mEIIp;d+jGR7mqjC|R4ecA!Wu@})(V2>;WmPv72C&BF?6K8a&#x9ux&?htRUHf2}pnI<D<(vM7Qnm;i_=kYCb+j&c2SuT}42=l7>!>`7~WL$H3Q&=3U=LUB`v281#z9Mux{hO890n6pf2Ax(&W*>LlYor;z;<p*tlb69Jt}?@<8a2QY`iZuN%!@>x1=&;nOWBwGv+L(%9iKZ(BlbGPLNJd-{~1f7vo+}=XFP!m{4<xdo!M%8k{;kcmS3L870IiX^P)u;jniaifoo-vwf-8HvZ2o8lcY-5gbdg~m?wqBm}lM58R%U6bSudJ?%>9>L*fEa~-3^=S_bdyVy)dJwiFHzqdt171$N}V9r^iT!3N{UHsP_5e#$QC4+0zDV+sq{2iV@>b~p^6kxEz7+n2tlqN=$|kW6hycD|1Xv`<cBnmb*f(QZzH!-$*<^j2=TjKI00)w&x48N?t{`VKe>e8r7{3xd?95S7LD3nGMDJOe{`%MvEZPfnSwI3925H3FxcK9@Sie#{Y7qq?%-FY>hnH0w>G)RVFWDb`6QqdAmE=w^7z`<XMa%0)p!g%Pr=>&j}D)|H({vOw=_}gWjzG-WI3XVh6XV`dx~)p^M^Hw<qWZ&*P+aJO1oR+@PZQ<KNWQEhAOyl{trdo=aI#K0Z{Yn<TKb}OAw;5TD1^M8E;k<DRuq@kbZ7}qj0uc(}ds?RDFOPy$PfwVaNp!l{F~d#GVWkCnL{gMAf~_G5@5|J8E<cu9|fyxg@!p)R9gdf3=nrs#lIP5}>ER#4SdSMbZHLA*~p@u_#G5N*SdYffT^sC@G4nwO78hC#Tu*16#9PGiZ0=q9}jmMv;EMWdP?I1U1KQC13uV>)!p%?qKWxcU|jDd(Gw<15^2ZmpW1{WuBcVDBxe{H^jH2R8{G=^Zp#va+d5Pp*56kDo3gB>DtGfulfK*XxxlRAF!yv7M}aPgJ<Xi8$`&*{x$Zoy!GXy<j-76a3Q0CcqveJeN{&+sXvx~l($MW4JLXS#IjQktQi{^=uBLtAMsXZt#jAWGQVW&pq_CEk`I}sCH^Qzvl<EvZkP;tZSQ)2hbd_Q<ROXn5ZBGxb4Lm6!vdu0Y)M7c()F_97nbMR*u)QBBcq(?)g9L2CehtlC2QxCfd%sU!KZx#yR<m{JvXE@Mim|I9d@!0BgrqCK&%QI5rWV(lhUh)BSV!C#))#q=TQswEB!fDa+b31B96W6<^*2v6u5b_LiPwRd{c=xV7uX!g4^P>jviD{<6hl~9#Y+#)@qZZ`;adk!Mt?J2W@qH;UyAfrwoS8ZlsFm_$i$u5%-y<r`t#iY9pf+4T_bs9V;~3Y`(Z3zM>3a1OF>(hP5$_jAC+6KvIu6^@thftbax@Tq$Joq;G%e7^lVDF~~z(k&D4v3XUnDUQD{PFiB0&4}4J7d%yuGXlKppC)0*IscnV_79Ae~wP@iF6Y7MGgS^KUY0S=52hRUN@Wa)Wi>;~!<bCtUw5xF2$<`>rWxwl+`v#4+s|a`77X-4hSNvZ$P5p^8g1tDONE2l5<Va51mC)(VdeCT2i%RP`zwBowA*v;X%kIJ}37JxqV3kI9T@nny*vE+RAkbaskne^*P*brG6ACw3n_}leEft8J`y~B@B~<-0zvJ{_fKBPiqVl2;Hy>hrt&Iw;nKiMaCE6f22GPM7IC)BZ7BAcUX6ka~R9jF9xkW{JY4DWbzCKF_0-!1Y+)NJ8@BpHBw6o<nef2bR+kq!0N=~8ZJA}<UXRRy>k@UV0o~qJxZ!L~JGtukBfx~Jg`kFDD(#MZ!dV-@RK0}W?H(VTkJj2ce=l3qbiFx~yYEXhBQk|;jh>I6J6`c1ZP>y6`#2$KtRv4qGb4{6!U+|u0;o17EvgD)u`mA2Cn7F7kqTrM7a9c-GqrG}b{$Q8X<{(|PMRO(hMK&JSO3ceeKd168_nC$eB&Hs3Dmp`uucd$<;&IjLej*&;6XtS-$aw^ccqAxVqZR*;1p!mR#;)vjWg>&R&IeV-h=e%{^~y5yeX>gN&G5`@2{xAr;#~*tMTLaS=&~4+h;rx=K_%J+kTTKQ3)8`-NEEj#dg>Wf{Pldxo_#@vIp_fk`en%C)yF*o`UFI7!Cv<#nN&f6?-i@CYpCioYEsc&b|?nkLEiUf0F~F$qkajf9bWT7WAu%fPQ1`?Ml?P{XL#LYF%1fwETjf}RS>GGI{vr*K_NRVl_AQi5a<or?<@vYtm&YTFes^p{}?MZewt`-Djz|Y{DQFvI%+N|zPDUeFc>BH58b?*O+}%26{o_fSf$%)**-EXm!hE0h#s^bVn2Ky*2a!3DOTa5g(JTbv~@eS%%8+57W;EP!RXD@RYRpL)t+zGoK7^-nTch@egz;06(2am!`p(7i}PNR$Jgg4qi>G%bQQ9jJYeb1Ncx>z->6*T77jZ98rr>$NQtIgR{KLk!Bhnr#hT<%M(ChHh!aiuOWN^ou*X4WnD|e`Avum%PFfR0=^H0HXc9;{raF+8YPjl%-U8QcGq3vDX8D^9R}5qzQ{%`0oacc+MN>ECnt@VK#3*URzSB+vsgaUGr-m<*L?7T8zgG3-1bb_p!*iaHi@(egNXzWLV+nxYfxf*uex<Z%t6+unYkaq@&0rh0F~jp?c!vIR5F9B2M>(D-WV@=B9o$gW1uZAYrszYakm}KQ7bW78CaUH~<Bf2Ynu}QImxNY2N}(jPiN9gz6Et36!>%q&K|U50!FwqS0aoOllaEcs<SkR(tA~PT-reO$E48Tn`>(==mr94V8Rjd@Rt<bFO;9t4&T#9>#aog?m%zegw{@s!Ln<!a(%xEm8oR0FROB1O_-}7Hs6-9)p9PP3&SN-`r})m!Mm)J|WMB9(1l%!lCtrE~e>*&IhJuY><f}&KL8xE+@;byZVtYn&?P0kNQ#rpEHUTqtv{&qmH;QQXIBBML1_NS)EKc#wSc-bW`)m5Of+0mdG8_=f?tb2t`#AqiL5+37d#VJFaP=FDx)3652tQ0&=yI4k0$Cz0B)$WTJU-^rk-3ROO@bSmuMGhF3mLYDrr{mU7j=kIgT5u*fu28s#|v1PAxn2)5dwDU5E6)AR9Gh>CuBuQ0sz3x0I3X`@^(~mNBK6{oTw`OEu+u&Bs~pJq<}H+27Aa?uYPWW6La2!nvRQ&ls<7XSzP_Q@;vb4kQKX!<^JBC$8*L`@};2m1UJpTqtwl}CpjsvaTrbACmKOdS5;v5HgiSJnE<9IHjT6Y0T5{H2q^Ec%Sqr8DFmXxS%K1Xww%7&5{+?(XqnL}iG@-Tn*l;eR@-$rPpfadgm(klS=n2c6Ls@*DgUoeIG)45J{xf5a}WIhj7t8X_#+{REK&cL_C-O=Hf`<e*Ou4glh5Vk>DT^^is>dTdkzQf&d~Z3wH9|x?xeznK&F6ZQ18JZedscRN?`f8exDGqTXwJ`u6;t`W~9ekj}V7^i){7aK53A;A4_+~6}-T{Z)w9zl+**Xjj8sUco*htm?w1rUZwz>*yeWYIq#*z0{OTMSIZ5kWRcG!%$~ArjjE`YC`4`#HN!&)4pZOVDm`JSEJrGkj-XjHcWvRj0Dqde(&av?x@<~(L<7hYQHM|X_QPGMncnmlu;RX8Ow|3_O3J0}(h)``TnEY(?)s@1A~en-U8OKmTrgCYH75MdpjJ#bd{G)?lUxcJ`T_S*$W9EbYHyTZgAGdKI{$v5_aE~-SVfBnyGpYqPw-TyWew~Ty6t`|R|FGL+T>APOrgwGpl}WJi{yp0tj~rHBd4o;xEJJqn>ykFJQWRNb15RK#?mBonn0eKj)Tv{ms2!=D@eXQKv(|acV@aLKadKy!s26|?h49~Dd{yASx5%Yis1uw&AmD#4byiC$p5X2y|p`;7ygDmYDkWY<nI|yn2?Kcz$^&j+Eoir-<98i%M<*+a9q-5Sxl}ZmfAw64FbimmQ7Q&$ju1YOS!6(sM|^Kj4q}XB<W=n=jt;qvK%kEN@C+GXl*%ynA%aRw9*7s9*=_5^LIU?7UdsylSZs4bOiv~O`qrdht(TD;YUCN_F)dhYL@~6gnjHBp(*A+pDQ|gvLpWL&M;q*6<%Y}L~c#K8}Libzy#JvCtZtIt0}1(gEE6nPlHm`CFmEjSEG_NK|axtR*>qjE{f9p<$2QT^%uEfFn-0DuAMku!4Em!AClIlEt-&0e2?wr7`M9giqLhCZ)O9U^CG{nWc^i$?o%xDt@F{W5-iSmJ0@xceh2$pPI!loPLs8ae~54IqB}T_3)`-sdZ3)gW96)Oecn%$#d|vW$`cJIK1w7Z4A(U7sFwVbWX6-*t*PqHGuIBOXIqKA)~O@wpRyaonV)>ny-(APAk8Jxasd?p!5TBpw+x_PQG#^Q0>D!o^?>sf3JHe*1cWSwX7pnhGNvWLfrv5dL!?41puFRNjVgpyJJJ43S6ig#??;iR-md21iS%{3#$pD+n^ZXBp1C)H5#iN^&^;y%GgwF?E%=2vffgqILBdS%Se(=%;@1NrN<nFyfs*$NHYtx(8l+^LGN^wukU_K0v@ANzlX5;RVB<DW^z+q?kps6D(l#857QnzeE=~VfH1qa+lq3=8DhwNRV|!W=nr`b@he&~Fi#4`V2r=l{<XejVW(m^Y4=Et0uu0m>(}02+#;<G%Q2L*wUe=E^dqk4FFI(%`C3H;BIVn{&jt5h8<;G&p-=A-NfJ6?gk7Q!igEER<g=w?C?@$tn7n1#Bd}c4neguc?B+cl5p<!l-O&gr;)sg+D0~3+o_Tk{{qW-gBC2r1tYz+LSipbFmL>Z|=N~C;1@iqBCTBm^grfdiD0PI)>NF%Bf-9>AhKpN+L7--5mXhKQG(<oRaG_h0`!sK+aYFW1-U4+9>6Svgau)z2dFz~SL4<VmV@>)$OL^vxi(WaXkNY|@f)J)KW9eOY%6|&Nv=_fO&lX<_<{CzR6R-^me2Hh;^KN9|syGzUTw3EG$-V)pa1)V>(w1n1#T@*Ce4B(r@sgne`^IFecALeRe9Wjd=cw4pcaw_Vj%G(44pJKA^ccd>~JW3TB7$g@j7ElwnF;##5i4>5qDABPWPbDucx#uZ;O*&uS4f@`1y&Q!Y$t2IYf5p&R%g0x@Xh{%7N=1Ak!7$tFT0?`EUmZ}hNo88r!_$<N8Q$|~r|fEH4YStPsLL9Z_4?50n)ryyM#0HN*QzHGKv<m&l~zSR3<*Ex$Gjxy2DJ$AI6&ReNms=*H#Y+|uLFZ2Ut?ByYhdX*iEc76Yl8qiBbMX&*1`(a{<1ic>4CA2`Zk2n_Wj0k)|m5&tG+EfGSNbSeq-Qr)XEOZwC}=<rQh|ejHe_)M$-}!Uq6OC(jPI@zfEd8*EE;*4n&;Bm<*xIel`$+A}qT6g9N@F;u29<ihH;fU;71t?4YyIa-L}dX)!7u!%^IZ6t6}8H_w5FHbhxaRz@TNtfw4DqHk2<5O9FHMMxW9&77W>9QbkII60bnvtkNy6E0Fb8VlmfXRK-#cxHCg3wHuAcj5#y(_o%HnJ0T8zBOu5FJZ|+y1&Hr_^Tgp*YfZw(ho`XXhqt@(wE?9p8D~`B}?C4_RtCgFjQLgPQXW7QJ`=)H67w;h^y=t*Bj{^3=CP9nLyPDP}GgkuOn#dquHsYGC+ki{y<j_7D6(`f%SiqmJ2~jpQSz6)V2BXLRvDyP?uUl%w5au3k~&IQuSlb{W%!u2O{12w?{8<Y?*T`MZ9wkqCs?|Ia(n11-<+>x&V-J+%ZF^&)nfIO}E;iKo^2ZHIyl>;6B7U4yS$$hyoZn6O(59>{G;8vIxEvlQPSt>)@-E{6oSFjeL`}Ax$?GUqm>xv-}+q^)yS5G~K~My`b23t^4jfmOWZSY#anHu0sUDoRpoPY{zOZ*TmaAQg8dMRi5%qXEcNE54eQV(AwnZq@Eg-ngbe?W$HhZC2I-AdHQLqMP>wb3fc?Wj4dcR=mzRpnxXA5)q~m>m2NNA&`BT{f`R92e4i#Q{QP1FT0GQ$$RMFPSe;=0yh}fEN2zP{)v-s}FFkd>-zpR7P931wf9&+h`DizQUk{K6t)tNuy_SIPEOfkt^%lhI0dEQ|MDti$6-^DT3T~P5#A-b4?55o%gVj+1W!ikBh{0$va8}|VBZq*!gP;f^mbA$VvLHeo<J#P@7}o%u()8flz>qqf+Asf6a#`S=UGfq7yuSSyDd8lTv~n!b*nO+7M;9-Gmx7OXrK++vN_eHcuOj}spQ+7-@Zq`UzQ}_Fprx_oQ?)b_$OTN5A)cnssk(AC_}me!J+oz}*j=P+I?vJ=dRBig@SnhT!_2et|M(&n=oYyTfpHbOr9RFHLIXYT2_0(w6W}<Jmim&jU!09aw^EE!OkR?qib%K&vs$4MB7mYcw?>!P$iPK6@E&N3Ux5i#GCwQPWO7w(VAW0eAteb|ozRkF#cmp}qzJ<I6NDJ<xS16ZGH;VYXdNX6BQRi7w6JOw03#%e_6f!kbdm~2{s^zAFGw0om>7N2_3U!0fl&3qtYze&ac&C3rc#upF7kwaKH9DHFn(U7raBA_7+V6glpY90{_{o7hnSNPw*wu-c4cZ-U4%GgII+dLjg_oN0J&v}D=Re9EA#~Z9X0Ez*6g}veH;~kmgJTqXzxa(Q$JS=77W1{!3rgP)69Mb*E)JTw12qL-*yX4Puw2anrprU$wjuJye;r8y^f2@q=HrtfpJJV-+G#@59KcA86^k*CfAq^$tAKU*Oqg>UgEFxd~&b?Oqc~e?#sY2D;@w!hOP>4MYc6~O_k(U<Mx5tz3@X{C*t{6L=~SAKmGD#{$Xm?K{<FtwzMnniTwmUqjV--HXP%$227-awhVb&a>#=ajwcI!(1S}6N!UBpyi()xLqN3vquPWUV)Z<w>@`%~;fz1xJ{p~D?bQ*0GR_ijy@AnZbAui#=Ma!gh<sMN)HO5qB)W+6Ud^<uX9z4ZE##ovCW{alh$#e*$eFf=Io-&3c~1v8D9E4ONYltJhAzc`;pWJoaq5zkN!4UjtlPz3!KiO8%2}SbV^SC;MZ|0e@^4Vc#XTEeUJwmcI^J20f=;zg(aC14ckRea(!rp?B@PiBbOtG&`gaU+vFZ~hSXYeS_g|2HHlEHWPYYG%NgJ49^o+2j&QUC*$Xco>0j&L9{$$)k`ni(bsIG}qDKm0A1~0UiUNE!ENAg@Tcg<%Q8BlLD-K>+W6v-B-Q0k0!A+)qniDr}9!DyjrLH<K%X5vVFn_GemJ^L4do{h(m@pCxTLsg%{h4qj+>SNcsvc3W?^uY*-x(0g~y)aL1NLLb`SiLm5ivE1E>j)>uR(f|(hj=MDF0x@NOa0c`qq10mv)J6|9oFK(0-#t72CcpYU}jY=l_cJN8Zf=Klkv@-E-`f>+CoMQF18AQg+G-|QY7m_lq3beN2CLVe*uaS+I2%SzSV}PFDBJXziO*nJm70cvRk<iG}}^Dv80vOkNfZ-A~D899Ke;UV)~t0^38%meLy-U9iL<)gC?Lo;>)Tsgjgz$meNLMsTF3u;OUEa|1Bf9xrFP*9C^?j?uALv#@*b>g{kdIQp4&<I^tHUSP{k=l7ba>N-nuxQ#TU@-4h9y!|kcD3Zu@$k}#zj8J@Ny(Hxo*wu_8p*V#t4`0cVK#PY-NX~Lq>3s>ZR<+M76uc|S3JuxCXQHh9*V0?7bHR8|I=fwv26PPMg+I0#wIH5w`JyQx)(MG;OlR%f=_kV=^gW!F{GDACN6(2p?o5a=E4FdYVh*ZTuyWL5>z+x|kCerh!bMqQH+Grk3!5p2sLnrC$ElScPU7Hrt@U#e2r0%b5YydV>2GX+#m+j)d!yhN_?83q%m@8lG8LZu{3uR{19JXIpM)E;pE`jxW)!39S1hqFX_ylJG?htT9c)O$F&ui9Xf7MP~g-8vH)Y1pKfSo}&Cp=1wZmlkTo`)ZTybqwHR6*1CodZf&-jB)=+ECdA*ux}wY;j_wj&mvWzG;w(1e+LYO)!laB7XW^E<Yz91||FOc*UkgNcH8&>3BGY@SL8W(A@`hhnfhWOa(bQrGYSK5B2~B)h9RZNJ$D*LBS|H_jjTI6(OjyM7vV&SO8zA-vf_@aN-6z$ly-LO1%l|^s*`F9JN{501mL#HJ%9CDqClzi@d+Dx?*A5f~TJNg&;T=w%OVoQ>UViyOi__{cG!f)M2-gpuQ=)vkJE6YO|ZEDTqtoP>4yJBXVd2;z1DublkbgU8msq+)cp9i+1|wiwG4W?E#X=C!jQMCtL-P>rwJU954A@Vz8L!H}A7}c6+*efIju@_#d8PVKv!(_f2<?rgi`09&5CYA^-{<mf2EC)ofV+*>T?nA?bwj1JKpSR;;RLG>nw|+BDwmHlU;4M-Wi$K+u;2M-aw(lN}&qU%R`!Bq<IA?ILAJDtAz20X4+B3-n^aoZP6qrE>dEf(q;E#9bTRFdj(mr%^xghc>Csp4+SzBsF%lkc`pRsM71hy#XlERtzu#jvnAC6f3SGIVQ5s0;9>^e#T6bH_CeoPCU(*F@wEH^`Shu+sFu$17m{>1Lk#o?VtJDiS*c~S7$Ox5(!2tz<ZN!yeN3y0i6|J5!2%HKMGxyMMOF#U!bE|S@e5-aZs7+Bhh*V<O2mbMVLbcSG_j{B=#%k_8BGfRw0~m4@?x8#S}0jUx{$?Nm~i4;cl+K8+39QrQ=)buTJcdQacSqBcmrEyyx;kd%>PUgbUsHKcIJGvR_D^*I!M4U{nB)3Te9(bJt@-rhx*ZmMTQEYn!zsGzll=xL(d{ZJscL*^jrB<RCXhpi|Z4>{cs}k7^rvJQdop1$gS2r{_65%ry>gcQHLdtk6cHLvhJ?JMVh<&Ew&1*Wy<{pgs&XQT>Z-sNi4Y{`dTKVG5|#i;QaYTy;OVuPSH5Z+k*YiUH<dD~Hi*2uu4Tc!`f?%YW?n?<oWAu-jSDK6nl7Ys|e#R(O8XaO+otK$IW_kH<Iu6Sl$MCmiFb#xnPpMH3;f%B(E7OTg_N5=OOQC@N@Bl%QKiz><s$2)y|->RZ2W^Y~-p#->ZrO<q`h8L-f4ZUToGE1}gqFj#d{*;?+FSPb<<>sug=lxI)mv~{V$ypG_L&2Gk-1s}~Zxx5RgFZ<%4rdOmZ!&bTIL)Fa9?{G8<k@SFoqmv0%C=!xZAeuR37$434Ld2}v_Q~Bw;`pitQ<33k<c+Ytg#@W;X6QLy`<R7ziMJDhnrl0^jJ^zC&iyx&>e9f&Nyo8yL-mG1x(^-iS|d$g3=pf3)Ufh64=g)q_;8K`(3JqF6-+L-T4VB9iDA}p)uQh-3wPD;ITS;oaBOL)N4gfF7@jJ@fapmAW&*Y+!7<g?y(URA!?ZLq)=m4{!j~PO4Mr^sCi4<49I{{H9(AEJ&eMLPVuQ2afGcx=aX>}&%43F==*+-pN3N6vRZ*k0EjvQ=H+FxYx#<Tfhah>H!L=TM5{pkb)Tk_=a#I9(6(PedLl=twnAi{RGFlqVWJu>3Bt*}Amy8TB8fJ4aKUn(&TCo0DE5Rhb9NXb(jx)@hG<-Uy5}Q>y4kpuOcBj%G9sB0mu2HWTCUWKJ)<Db3GYK%^y-w=adOgArS<p1EtpYAu=3!~~bMp$eH`0&L8Y9_#Jpx^h)H;+laem&g@QA7(K6rvFmTma+QNy%n(nBUOU<lNeV|C$;KfUm0wDxnHgz#PKjo~7Z(i8sg1gfjZ$mWEyMZvizvQN_xTbIpaSZhQBjI|$(b!~Kk5+OVv7EVEosQnRf%80_qdxS{yg37Rh^GN8q;|l&Q!}KPKxU?QL_91|DxXRPTg%5LVB+&Nj-Y`J^qLjj2)M#}i>1lLjxfWO!>2h=+V3M<n9mVG<AKv6CFwt>yCMkevmms!TTPayy+pPFQYrF|!ap{Nr8{_VHNs+!hBze9{RU@j;f5dL~%LF5JSWs|c_<1=PG&^WgT$Z(w_+almeIEoAq;-~CI?mSGf}iYqKRi1Js@R~hv`=LzTT94fagJ#XMsoQe){@0Up0Cr+AYCnb$YMD7qwW}NkS0&G1!{8bMMXK1(M|p01yW!-f*gd}qzTMFHAgs}2D_GJM?Z`+#bhcog%(%ikd=Y2Gmmsd3YfL;F4#u6Bw+AqSE*`RQPZ(!Drlf8oQnyV?0Jn;gLpaZ5*4tos(f?K6j`%JhyX^KC)+Z5?w8rdX{FTFe@%5hRj{PrqFLZqkU%l+Uqko(%oI@NHtsvckxET}UGk=kBtx|UK*JNNH9Qw%vdB3*(NPP?vIMrHS*Of_`i57E*5LI)JUpqmY&3iP-Tv{9H`|MtgEBeR=av|16X!ktFRF7g)U5>1t9MYW#=T(V*ubi_*7qsp0znEbQlSy`F(%#)?M^Dhb6Y+=L$Yn`F%I78`rXt~bRgs(#~7ffKjvL0J1&ZvYEG(+yJbY)SN2c2m>qoyWV^zcojwGHEjX$panJ9m$SCVL&MtVCh07w=3U=hcF<Cn&XD#V#mfF!^(!4D4isD1$pfZiU<&D->?Ae?LsoheE*KV&ETUka7ohG*8&Ii<?wH6|k$~~8y<+9>V${&PY!usI6`zIUM2v=G`zk?uw14p$Hm4%aDo;jsw&LQ&5p!(DG^dMs~U2d@D=n<2kd}>G6m_WTI8ust`^BDK+c=+bFz;}2|)fV;d$eMD~`bP$)IqINCH>V&s-`1+iV|#FVFDQL>5ER8R!U&9bNlIVp#nj*2pxMGaB%b+)#7h)Ogs~01HeXJwOJOupn0n%5=OnysK>-G(cGg=hTka|c!N~(TRRw?lhA?x6YIQ~t@Mn$SrJoQ-1j@<a6yt$|ga<P5CzzNwiy(6eUI~-$4Bgc{XVvu(ikSOuhv<yc+c6@rHP#}P@Mlv_zkZ#c>>HOks3lMsQ^uTNh%8~KY8!5`S+-{l9aT(Bc{7(n>-I?Q02I@HYdR;E<ncAy!C*LQP&U{sNfdaL1svDGtAQ!h#I)~XO^J~+21E4_T~=~Z_b#b0lI8hf$^b1>I!ZZXY`*h8vT)6y0u=po3lr6;{+ORJ#k7V$G1f-ZKAfG3bx6x3pWzv~lk1Aa@yVY81T!Q74ZT!6(7OyqcUe!`>Y2{52#e~+`@{-JZ1}M?2azTvxMZFat@y(W_?~Pr(JZgZer?lJxV`WKG<dOqPw73={-ZDGQEfM+c+WJ7zzA&a3)k;RbF2vl{^OQ?3{q|(KrAjlh+M<S6`&u3e3Mqg?!>DBiE+y5OLi_8r0#*2>L=qJQ7$zg+Y5F@!PQXeK>dVdcp(WAT3a=|r3I2J85#^}i9uv89Om&xw!nl$837qHXw#Eytej`X3l^|R*V83RkWbIYFcG{5cO(D>YCs#C*HC2-z2^b-T*FE#spixA&ss7}z>|X6(M?>WX%7|HXNE68-pDQ`(&9G--hYA03?m+Zc7}<_^lpogmqX$MOHn7|;5d8jDk+jprAFAWw9^R`asfqGD~Z^4+y<OWo;DYFf}>95UayAC+c7Ecz!T<gTp&i>+ub1}iwSwxt~9UnX%e5MT3>D`X)d(<E}=qi7aRVpBzS%31e|8$J}ZS-(t(4n;Kl3Nhc9id04SSAI%3*1Q3eqaxL0r75^<Dkg{A;R)!9?)XwJm9G!-LZ$Z@rL#h#ADl&gm=1%z@y?&Wqxxz-ZTk;AFozADa2G{1ag9*6DrwR2SV@1MWW^52pDlvLyG)rj(-cFy@f%wlLX4?)ST=6+Y%kkRidSUMeL<`})uyI4FFp{=Fm)K*Y>mzXHPaSW-KSE?&>;7TnobV_S0zEbT{ThqbE^8^g&Mfy`BLL{p2`I6!cz3ACNI2MjGyrav{>X=O;;|%H{MJfO$vEan^5yFF$MM715SN$DmsVY0`11wvyC4M_abjOftXkhe7&7;p@fT8C50le9oX0l;I3clHi4{sL6u?f>JuH0l|#vu3Wr-9tD3u`$+mw#AxWl0f$y=Vn86puw7d?>T(VG-k1`iH7}E@Fd)40rK=3Rop(V+vT;5Ybb|NyfTGQ1R<Lj3$1hkCIYTdooWSt+uFtS6p-XGuz{bb&6=cr-D+j?AvEz5j3G<G=@PqHh;220X@+K`0DpB-abVF(JJp&ZU86*uF*TAWns^U{JdZpNm7<3&0(TJLyCNi*Q}U7&kAqfa52uLCC@@1sr4WPW!J3RKv$TN0^_?PN!f6^9b*aWd(Cm4hm_cZB?=Xu0c4&qqA|;j9t5(%Xqo>Db1v!QRQa!LBQVmQ%mwPh%^=mjZDV9M6ro0SEG0TQrtMI6Q$jCF2n2n^2>!%5Sf46I?+bJi<@ZQwR;&C1#ZH$iqm^s5u0-Xb@Cqs+&Nyd*_MTMnO`B7%0a)o`{sH!wfmXk7u4<oS)4KUg?WfvEzE7L%%v9=6Ndcn3shu%3u=ojEdgu9J)s7->fFGER=k89*#g4l*!+8SLSoV4a^Jr3teP4usSyK4VS!RbwwA3)j|3Hd@Qt0z-B<0Sur9;^ond|CN03x)~vC}3MJbJo0C{@3-WthR6A^fgzL-#`ey&qeX3;RNHpUj&BaG`|5MBR*g0N*BQg_rj3{cRcD{0q8V1qRf<ox{}xF4A2JCTKe2UAHei9`2gi5rud|YQT-6BVuDsFYY@WYwnsq1~s(j8b%qcumrWrv9Q#$Un^5`G6YzNuA(uh=5AU6=$$q(%_4~d!wrpfb?&%OZN)K!T7eL2esT>_ot-)LVVY19YaB*)EN>!GxphU-@W|fZP<PQXs7~G@Tdh*h^PHCQnqiAe-s4-p$;ystdOaj&H1s-81uf4l<7X^xB%wBnk<3eg+X1s)kL^#voM1)z(+VX-qElFUIP?3vcRA=%jTA~ulC-2zeB{{b`iJoc1qE}dy|kfHWa)~E5=&pHEja-~xawJ0OtvX%30N$T;sI3J_(2}^-H0j*8~dYxp~q0w^SqL;-<%t$Znvwdk@)$gf4+$9NQAn7q}Qb@@@gY`#dcUb=Ab;!LLd19!E@?#^)2*E?4>5GgT(<L8mt-6vq#@Rxw4VNf>ij*(@CMHVlwa!lul!IYJqhXljLW@0p?ts{Hna|vHBp0LCIp*gUa<ivW3;|WuSQ80aNYn|8!bcm6TOH|M{k}Ss4Z5BEJkPoKf0m(Pid)UOMFYA$i!ZKSIad0H!S@UOao8t=<6C>+?60sVY0Gh?7dJzgRwMp(lt$rlV#=@v^ASrf0S|eXOr$yOpxX5(hQ)@)IJi&(5FMIqb5$@JqP)V_K3s;T+c<r9gA&pID2aeYtm;KPOSwQb3%r!FbrtKuNS}m=T=~QH}<sHk6@ZErIn`^L~OvH@2&kFTM&XNlT{jU<KZ@E$Idr+y#1wvf;NVX71%FS(XaR;FbW4N^BrmcFS1m*9pKL7amg^TidVACalBpN~q1;*U+cl-_Oe+&;GH7)Ij7}=BgRnj3U0>&s~xZH3@-NI<y2>Lv~*W63b6R*2LvoJ&w@3Z7hN|stw|0nOIIbMWf+D;+^F=<A)eF248h~lkIj+lnJO@A3DubbWMNEeB^XBf7y?i*%DBTRe>V=zJrP7`lDsKL|5v%H7j|Kj8J;lZ!ELn2G9aqq*|R_PgWpNE^rLijYq2s()<fo)-4~h`X2}bl!DV=+DX%)G{h5S`XX>m?me%~{trZS5g~{VGf)VRR??)0^A$8j(n<HO!V|`_Gw=6*w$a^;UN9+C8a|$&w_3FH3y&QnD|n$zw>OHy5Es7rDD(bScZGnxeSk9|j{}mEN`+Asg`9f3K{5=!zv2Qiz-j*-KfuE%8lh5`ggadY8+L;38D*I81gBR@)Y7=jHS{F0RqQG&vYRu7S|C9M?ANJc<<Y-9LTM9(PrT25DjT{3{8-}HBa&UsYt<NlGv<njVJ<xo1mJcBlk-e|hOTJ0@1;P{@<R5WaheTmi9r$2Cg4HKk<tU*dPbp+Was=BD>=oJTl)(`?YA`RL+MNLVa-rGI%nCB<SAtbK-PE1VxE_=4jyXSi!1HKPyz+5-v3=SAmepsqGi?4+%|MPf&Vk)%f<`rk}t<eS_Ms)b{n<F#|WmJoq4Ywx9>wfFjYkaWSbz@(G)?cPTp9=k9g3?l3pz4uQz+-P&k62kz<`i_`{5!!>SWQyJqP`l)b{!aZMSQ8%1-X1tpuSNRw(ojiT*{n-G>g=Qf}|)-v~>03vIPhuK+5z(;$AW|*s#a(-R3l8{xL5G7}VeP#zh{is4ZN^l8dE5k%ErB(S!J`Z{LBrYSJT%U^RHSz*8EN3V7MD&C=MZqCYjzF@f7_qxS>E=N`IcB8m@(A~dxTE-_P&Ak^1$cQYG%d!Sh}PyLfH7r1*BMEY*#yP&THmd)`&d7t+U6TI)i_5r`099GEU?sTT!3t_a0CR}KS5^V)jxLDbVL{(R|6V9c7RYPV(mfK0r9nK_$S`L#htfT+iCc80lZ_BxBDYp#BIJFYw~D-9Slo3Vxg^rX@-S?uDPt1O>UTK1eNL{y7o>~7G5s!C3iH?J@zzcKo>+CWMSH*3fpcNzZ|id^DhQc^3Wg9DXS+$p%2DsAWb7;XMk-lBg=>9*I&dZu?E}`9Kx-<J%#j-q(-X;Lho@tQV?s4FWV+{VTReFC_fQ=MR#=3$!Xq&Wy$X1l<f+Pn)9W@ENuc7!!o9$keYDX+MBso2h}<T-tfG`1VfQ|3~rWzXIBJ{Hs1hM+70egASMoVrF%3sOA)|@3Q){HC<=saEJ+NTQ>%v!(CSJe(8$TfU1W9DaJO^_C3wfRDPUV$?yv8K`JOhD>Bn12k{(MQxsj&HE?<4Cex5NW_SlgJA6abVV0i&dU*4=AE2vLR1Y3DjARu?X8dX_<NYWJcsPQgoqCVHPVYwXajme1riqg1RY@I_ybzCgH+ToFKIH(p*33_7;t}Jt?DI>0$RSUZrCDaLtQ#7{1CqI`OnV2$(e8C1&Kus>)#*Rc&WJO|zs)0pu><1hTt{j~Mv13UF4%gC%Ub6tQq>(^F;<1IpHj~QRQ%+c$DQ5zdim=f6+a2oKdJAVEMouvQn@WFTT!kY4+}p8)4#e02Im~rd_pskGAo0+M9%F$IA_`>!K6oED4cV4xKF~NHNpjkYfB%WmK@E8y8cG{L(Xk0v2MU&=Q4u9Ip}o6mKEzp4LDd5SQD1(E7A5ADYwBV~57dAPKpt2P&jYxC>W>tAHB!Q9Ct#zcOlrsnV;iRn*BTT-5HOZh&P2d6<iaAK9wH@@PigfY`!5M4gOh`^1j22}8TDureZ?-8J=_h^lX%@Pz&g+b#tQ&G-ST_D6%@z{Jab<M&N}itg%)8J!yKjJ5-v~!_dBqL{ic_6!cq@>%;nW?fS_w&D0werIy%!vre7S5#RCB0aDa%E5ZsvQ`$sb$GcbG*os8UJZTjNePtIHP-kB6FgMY_FE`HpGuA*49y+y{HmO~fVd6)RGLHeV47v+MbRLxg-=<rG~Az{~KoRG8&t;?b1BX?g1(TUB(3(uB?An+{n&J6)Z6@)7%*i>E@!>ML40FCCQ<zEU9TQDvAnDJYUTMYsJ6#VV%Ka<t9Xmp7+oL|chhthuWEFV*VoD89jW#21>aV3yyh9ajKKW8n<KC}ntac`3xe&8lTu-@V;SvP8yl*wwPEva({?&i?<jenrFDKiVaomH8PqAI;rY!%8;xNMf1OyKUZZ4Y{IZSNThmR^2&skk7gRhj^b3;4z!4&tewOj5Fn1<=M1g1cQV>Z|~ay6o#h_>g$GQbuI_7l4Y?+h#HX0SAuyj7dSe#YqWN9mAr+UI^mE)-iYow0qpe6X<Gq6Jx@8t)GodvCr{i6VtJRwBc69Iau2BpoMRC%jbyov<5phuz@Xlc;4td)u|j$rnuwr1{E|Tgm(eZ#uv<y7^E^^tZatl4P8eVA<a)mcP!w+Z6fE+U{QpmyYLWvN;Hq@`Sg>f?e&q-h`f<O_`XDt*q$CS=i@=);chv(Z}n6dxN%jgfbsu9pe0u2yH`6Q+Cl`XX7|lk!)9Ak<bEFaPe!;I7ZsD}u35*+(nniD=1(32enCt#-s18kMrXk5YHYQYK??)oZOI)A2C@twtd%5+$!t<|pP-LI(^r4I=_+~4==Yg18W&{E##gc}PX8tGh(So+c?e<=(-`7pOeKg<b-G9yTY|%TiFG0pK!G7oE;uMQsEXQ&ZGL=T;`~9S`zDG?u%Czl<=n<o9SfQX2UuQiQ^*R%SubD!Gpmr&EJdbe0!E?Yl@l^&O^hrm5)acxZAt&7bqQol<H#IXzKlfonkJ9)3X#bbrEKrBBHUp~;UtNsxw((NYT<O=TH;Mu{v5|<A&DW>gUyrL3dol54-q>}&6j3!_&zpkUaU7N3o#x`9Bd^v=RAP?8Z>!ry{Q!NFtrpz^aOB~g{t&Euqf=hFgLEqM~<1Vn-jgNY>Z;eisOwB1nsjjU7Dg3)r<9(kAvFn>!#JX!d<*xA^F+56y>J^#;1SI$zb>BU*-`&G7@=;rsa)OJGkMQ;3$?8j%6wO(=FYXdRlk}CN7kF^pYW`CTKxh`e8(qt7>G^M=WbB3-u7BrA-9-ALn2#QhKKqB<%j+k=uoe590G+LWfT;1ok^BGD90BPq(|u2)ek2i&j**v{;mpr3LYA>He>2oqMG)x@;|c0+VZK-k_C7A$Fs_K*jePfYyJkdQ?QdF?t}G5|sD&t@j^9kv)a7S)pqzB(H!0#3hd|stlz)@S-#CxeeZkys!O%E{g^~NhoPzHlleleE*%c@;dSU9$pC+$@<pUPWlFh<@~`SJal1PCk^XGm~<L8hEXl~G$Lc@;+Re&EQGt6g|x#H1JAB~fn!w1V3Xt$Mj+#%C8P5Pbimy{WpH2|!fps7=Y)^QOmKYKR)!@5nLgB9R%R_mQ}pcQHaV=(btUz*k2uhn!>usn6hr<9i;|7@b}ZGjcfdX|!@x!HekxkgmsR3aE83MskzgE>7FE>VW&ml#+bhJyRWY;1s+W?b=@XSDz@f$U>1uuClTYIAc3uSu&SsQwMryLb&Ed}mRgGGm2^_T3PsE1243x`M@;bta5UQI^C{8n`8&Z`>zHGRA#K}kT_>f(d;RoP7q`qj{=qC!PUFio=-@va(_ULQc7&`@wi`1|t569GRl7vNhEQiY#5nymLZyQ5vXzUI>L6LYNka4;{<+186-m;f-2mZsQyf`#C2x`mvx&dc^p1KJS=qzXlm(6-$dm<!UDeSmmb6YBIv6eqLPtH4>VIn#VjUDc~y~BC?5sLSl%*$0UFw24!0Hwodc=Y&aqzd}sAg2LN{+wbEFS$P@<>aYWQ>N4B_z&k(Fb8g2Og_Ay5W^>n6^yuhxaG@}ZHYuj25>-}%1@||mojUPG->bo5yyn*ih5|QrZ$mjyS5wizo)w#f^8FFtXU4HL`x_L3WS7)zPl3bDwq`tb|Do~9u7gI^nb`Iy>M1?V5BR;)kBgPn0N<Wz`tQ!de;|SR$P_~0eajvA)k2n+^NtlJYa<8MKVY^=CF!DDm1$>1?O$6D~j;O(K`mQ!?ATqEA2s2Innc-MN|=6e31VNIMLB(J@3J0c@@n6VHjffLmRAUW6>L^_lUQz*acmA!^gfs*Y{Oai>=n;$Jw5Xy=$|<%di+TMUztI<(oc3KNR&Pe6`V&G)uQP*DQC(U2-%=<o@o7VA|xnBeIhiQDKbveFlAYLIQ)|2&s&2+XCq=0`_7JF4Ky!aZ+!z=xA;S7oHmvApr2>mNad^D5!BeNJkU0AjmU_VCw0!7sZJ!u-ubbIQSSlo{ZG|#T0F7DrWC#7rd`ZRhml`)m_i<W=Q!y?4@=mKWDa1>&%6DCHL&O#@<S-pT#!02S>!MThD6^;EMA?kuo|_4t0{#X1iUL`X%uh!&m^^smqR;=NSVR6iB>FiPkOiKm5@khhDtA=C3hua2JUK0uuUXLGiDEFh`d!F&3#2CHIMdpD_YNpykN(EGZy^5S+ToB&}t4)52SM>GWv+*;Eji#HwGLJdD$w$z_e63lemn`SsZ0Tww&ON_I%0;`2ru3rDw?k=k^gy_@USX!&s`u1olH$_SSxKXw)^lFJ;;vxcEIbK<9{m|is=;GD;5Yb6X@t(5{3q$rcD01Pe8?P9u)c^kwoVr4|y)RUSszTQPQQ(?c}*P6KpJPQiPt{0Rdk_*VVUy?~UP#t8oN%<MKeqRvSsdcZ+%eJu^XQA&gsLNHd9|4p+{T}$VT2rg(>Y}i}Eox3D_x`Fuv^gE{LaqC2u;^I#qzA)N;9%#9P@)KoSMMDN!~9t10wslTEGc?jhDTwrx9F+$fB7N@Totq4Kar?oMk?zf1qAUG@G!`HnVEbEMj9XnC!KY_S{{@IUY?W|w+N7^-t70sd@?@%#vAM05+J)<@3+z;hfYv!5l?bv)C@s*UjV=Pr`_`rn^W^Pecd4l_`Ph?+<-S~2|%D5pcC(XL<dEW@U;JatYPE%XOCg+10~AK$G5Dd122zpjzSx?Q9@x3?MLrCwU2g-4IVM(RcZ<w%*EP5d1#TB%r|}9=34tS_KYj61*N-1W6z#OBR6bc@F{T;vy<<l9_#Pw3-X1$@|esbz2&x@!lQQ$<7m!5C31G`Kz+sG{S|F@d(h~ROK!By56h-v<QhibFhM{d&Z+jn?g?d6q=Y#1HZ8r3)NbW%{=mn<A4K{bKIRGkQg69Hpw|iIcHSEtuAY2edhn!J=#oX=d=C<1iUjo00=MXuLkV-0h0D6^zAd^tpEh7ZE_EeiWrb^gvW^LEKUZLY2apa}IKwtiG2$@>2nGdfl<8ePI_EI=^`1=)ukWCyui)LW*rHpOM8e!QE54KoAP-hf^;)D@2Nyg`gYB~B)&SrA1!L%T4T<>C5DqwL@Y4E=S(7_7-q_VRBgf22PLDk@gYk;L;S|CVCZgmF;c;ZO%bjkw`YNo!jgdNDek%n-lrzjo>gES_T0eIQSFVKoU4J|*!N<x#Co>wPz<y(u!9GE(96FW;PUHAEj+Fnhk5`OW-bU|Z0kEa@bi2z13=g@XR0q7a4|C~ttn8ijdG8pbEC7O+$4QT=uL<lAW`;4;bKVq80ZrY~Wxp*@euy_J)h;~6R=8`(%!)7&LKNgaW<x4B=T6uP1_mK=7wLgu8<!9;`NV;FSR%ua_Q<bAzgWvsCma}#{G*2DsO?f<gX+>pq=A|~{bh#p|DJwgp6h=;Iet3YuG`4^-@3-lPMY)rKI9>m2bdI%pE@X)QS4l^5d7xPNtW@E!N!Nvy;>u|M2$iZ(}yV1Y-n!kT>hH@1{;JqHSo_0&frH42Eq9PMo`zQdoOT8CM14Dt`=nn!PuXyYy!<G>P**?PT^-5&B3n%K!~<T&H4;BL$|mXqGA9O$U@?+jf(j$SKk7KWJo+FT#aN@OX``l^ed&i8?q5=lD6^kIzh4O03R5l_U(Zn4}}1{2|9a<WW4A{#q8J)mANNkt=Y7pz?|Nfn1d5#6TSY)_JBd*XJFlmjY3ul_itSo^=ybtm}1OJEYaU3jGFTjscZk}k^G}9jZu4)Vfx$4P=lXWxncmEDD1b`G5*bV7{1cL_qTJ<1QfDy;D!okvp_MIKVQxy8tQwtn}!q10WNX|+9(|m{R5;5VVWkbdAygK!dC}jhE>X6DaKzw_}`v>17R5_)CWQP5JMaN1b_D*H>d2h!w%L^YlF(PDi^#E>)x9T(`fH?n%@r;xN4%}+d6DqAxrEjjy*9C;ymU}b<?hV?<y)d&#g46>hWyHJDRv(QzK)lJ|g$nKrae$_uSV=92-MKTT*)o{;RTWIqNNe)soVK#AZ+n56mBBa&M4}Ld;rJdG}>l<Yh6(XM#ul-mq0g1XzBuU2Z_fL#WcPKuY{LQ{KGAAiDf=YP8vBJI#bUv}C#W#Fou1`Lv7bSdV?ycx1wg0)#*UD9kQ@qldFe=3@ui7_IgjoKUQ`$qB$)q|giAUVB;(`K=xxIF-ih=2L*PaP*b#Ze}zd2b|?lMhHP+jGm6GU^5roDUU1Ge99V#Za~^Jn46i2!fW_J?F9mH|8y6a(@611(8Q5dFdqb;3W>Xtt;XDXe`yhS%%gHZdwFn=>LBv*4jEfX;6LE8%7J$_Oz)~$E-hrc93cGF1qTLZItC~I3l9E}#||<GK&Y|RM}|kg(xO{{$cpjsm;FEL#OExuZ9k^uPEkj*c`Jc8Wz=tmV;`!m+&i0D_U<ACE-V_|%xL=7B+BnLifVvWAjc!3HDwfy{W2eaX;&9VhZD*Mu-DxY#7!+f#+}UC!YD7ox(ls)2GFYJ=Mh;VkPHkQFPU9)IgYHWHbcoeK&>@0Z@3{nxvgysuBqJyJb9j|#By_hRsf!<-)1A?8ad&9gMUr?d}OFI1h@|Yh!^YTs%iNPkDh@0JNo6vLoz;3`k*mal_{vyJumh89-HvmbYb;%kz6|gjG(G4<VF6;vRm9Y`KjDga<)CiK$VG8gRf`RjC$2&#{oGYX5J#a0=Kh!VN##KC5lZ=)aj`BHyCuWw8yRQvHrGS#e5jYwBg^w1Ww3cPKq@{DYc=nFMN{xVBjP#+?u(Ri<Us|Wi9oVt>#55mj0;$jRwTRp^zlCI2x7=Vs^G+O%?9C*ujW-cFbr6^A+O4?e4|(63|y7m7ie0WjtCbKjge+flMx$Q_^mm42=LmM(Mjk@`vS!sJZst6t|hkF3@H)gi44+`yTF~*9W(xIi}p9=CEuK44=&E4B2Lt@kAXt;ye1v%0LE-d>HsUp#W#W+B<Y{tuSyX<rJ(pi<hxFiwAFgxJLU1PzM#ZJf3;{LDPto>%oT>gD|S=&9c>DLWTnvDl*X%G!*|25Gi#~R<?4ZAX~Sz)v^XC&rP6sMgj*<dI(~6gCW;d_`HSY4U+Ipq_si)Cye-{?af*pQCi*>g;7?yaFt}glr{LYvy?f!2ede4)F5P+^yBT=0m%vENIZ<Vy`p1n`c$xR0J)i5q>P6GYd(=i=<y~k8)XU?0Xn0xysXu)+sopam1b9eTgts?9`nwHy~GGjN5XS8f+*^1d#b1J{0%?fTpd%WHZNMi2__VeHD%(uit7TxJ8f*9o(W4aK=q(}XPbEa;bHex#bP*owooEXq7L6ylg?q_#+$+g4>!PIlAH`jdghYw@J<Y9Q_wHao<RPOPGtJ0uT+Osw?!)y?cv3b2MJt{2kjyhb)z;o4%Y^|XCn4Mf{qTM^Z;80tOYa35fO2Ac;49nW62n8wRW`Wv2vIP9%R#nbbmy!E@2`PNC{T7Py=08^&k_1b3Yc5)0m?p;YDuWM8ch;qOdXh1gS2^XE|5I9Ye>XqM{GlQp6AlE2c8gDFW5Q>)k+hL22ztLb`S`23(aDb`aaP7<*Je*&iY%#i9;cSS;?QS{v_tA$@2#A75839z=O%L8d}Ttwqw<<weG1hLRguV-C#@j|ovND|`M8S23_q;YrL3m7PN$s~3K)4p^)gT7N-k0sgtx-vn0xwg?^4iIRvBGUIDV#_&J^t1JPxDcMw3y`xO??bwp%QogIEAh@c5?7pj}5Bt9j1psGDCGodcIs%9R#?c*XNI1=2(P3){Jgz#mohLj#toJd=h}3|5=$N1j-(tMt69#%Ezb=qnd1H?}*>b=KeiRd4<&r;>JtCq4k2|?;M3)aWXcO9l-K&f##@%ti!(nwRPPYg&rf^&=0;jlF+Gio*cal#IxR@X?w2Ab6HR`E{;iv0>la<z9Ebd*$D@}A=TnhS%R~XY?3}ey>$6+|T8BIcNk*-T`>^XX<eZh#ac6^$AcJ^6n?sWcQ@{Ku`5qLH}myCf_Am48FdFz*nST)ix6d%##w~TFFL5JTE2sZPoVh8~>bl<XN1}E|gQ*>wQKadHBbmo2Vj<<7`T3bLJTH9(NIfL3NzG1LhqUh3Ah*MB8{5Rc$gDj&Ob2s8uBo}24L4Tx+jGT;oCy$-QUA3#qg)vN4Y@OhngFQ@o+k6yD9Rba6U_J42##{8fF}KE|5}34HHG=vEy#TF;!qZycmJ5iNosty&R5b0+!q%j(E4wNF*cktTh3pZ5gc>K(0=-B928^x^QNgDjUko(Br=Z_;bwjU}JFnZqJP$z)MyVhbbqAIesn0C#F4F5|g{=`(^jZNL?KOU79V0B?ql~GpZ%k>Zqw@-Ig`lSae?KB!5eqfPVD^Mzbl=LKm+<W5JsfxN&sD1dA(X4=vgrp?PY8Ns{g*!j@{dm_mZ@Y^1M;AFm_LlqxXaxM7G#-wf_O?+(a@4RSNKCKy2Bt)+X~8kYAsTW%9M$|MMsoHD}5xU<2v%UNK>xBRYp-YgAglv5Q?9_)5!z}z8igQxF4A3amv+fG5d)hJQ0<YXP?S6DSMC4&4B=P&6Iauw5V?9fs;DO3&;Jrc15!%QH@kw#jtc9?<TN>4LQ-v{W?d2LO%f+d>@sYG=ZOLz<-5x3tB5q_1jibdpJ13dD_JyU3fCEV+g98khVRsLg!0D;TS<aF4pzzrmTCthjopd;6(odoU<T-s)eMbxH?@BJ_Kj-IQcj36gI9}qs$r{mv?Jq+@h8uQaSDSWH_XBN(jn#S|(BtBx?cKwLybB0A?noYCsSxc)7(F)6{$#okID0=E&uI0TM=QH+@hfT?@hSo`}u$GZ<^0Y>;|k9#%z<co!#n3Y`ff+>&|{ztGQdc~Cv~b@Z@P3{PoG0RqNQ(es=1XZ;O;LOeIRR};!iZevA6oW;(!QT+3nFf6*T-{u@UBwc{)R1i(}WOTvMiLqrWiB-lN^KkTWkyaCHV)%k&Oovd?yV%g{PorCST>evwj1<hwY1f6Jg1giCP<AP5O=`T7v4e|<8_pst&}rh<c=b-@_gmtu7w5VfbwtJ1y{ZcZs(r|_X}1XD2h91OZBB242?x_?Do&jsMHC7%SE7=;a!hX^g%pkSx=&xbPZA)Tfvtiz(QiVx&@=|`mMa?3@aCIEs0+vhAqY|labW!XvP<-m^*cKe>=m_==K5^rp4&wecXm>v2ooK#OJH5Xh;xwH4f;TrOF3$~akJ~FUQo|bfx4)na%JTCk;0|W^}#qtuqMRzR0ZC^#E9}eTg!L=r=VLnoX4Z(R|ge$`gQ<21DQB=yC|h_AP`d#Mj``ZvXV5Jgwm)b80f>cGMXnmv5=donT7QFETq_eS<MHXq>7(J8Fg<n5uJw#rf4yzKpjnk_$6#Qm&FwAwkB1mssHfEnqpuvFnY;Tl&q#0(XzeB4tq*v^VEKYNhD0ghlvndJBxz?6zD*hXrtZ;BIA@mA$Ej6iU7S^Pq7>a7NV*JQ3Ta~;auW@orbg&Cy723cD+aUQYvau#r&nKk7^|Lu7FR-F^e(pAp+aic)gk7rTkJvXjkcFc*U(242F#Rl0J*ZGOZahrc%9W*V!FSU?dfHawvyF6TxiL+SIW(o9|n-g0|9Ax#856KIpShMNen`c+>2P(v4LtVLK(8JG)H39ZOJxTUovF6;KXAm>QDDb=cLDLUBte!uqLa*&ceL;L>oBIua30lP+CI^ZSf=_)Za7H($GmytDCJvO6c~MU2$xGjSwJCo1c-mZ<0itK^<UC_YdHN`r~6xr0Tm1&{{mIf)wiYelUFl;A>ziv}RZg3dXi60#%8yQ3l@IB9W5*(jaHi%jV-ek<g+ydxYe&cvOM?0}Cjl`R^-wuO@xg0WfP_+qQgM@}DHR6CBvpy^9R4CS7NnG6qO5G8~A*lg+~9h?>kn7E#DSjo;6^t8RVKh0z!Ix>e>-`Ip^TDcCf>&k7#z;lFZQZj7^Py-fnO)>0%Sn(`Xp7t!seg2C^t*P2|-)%$zVjCm1p16meVU)!aI;NN4Bi>?PDAueMa)+U+%^0djWGGXXp?)dC{^)R*Gf2q5G46kERI&*W)(2-TQhpgLum{zqXQW*z6qe;KQ~&cnlA>xp(yPtlMpgERzf3K&&+@sGO>~14T-^HQd03?xz#bYaFU4cLP0m*=EN@POFf;dI_`2Gv3Dp1Wi-|mqFq~Tu^qSD+eFfywj0+4O)zzj(otzDWS&~R!4C^MPI}npP3V{py&<0uOX0nBr6BVVy7#^&(WQm$9rStQOs@$fDMDbK2*28Y>cVk3FYcyj{iqB_0WJh1eMm$K#xI6iX8q6vdt`O{OG6I11x9BZ7A-a*!vP+0#$h_6ER3$PbMXK@qk`frEWW+aLN_3`tOL_#2$~iJ9IFhN%BXxX{Ggd@oUPwXfwIsC}))O3k`>LQo#Z;Cd2#-`<DXT;y58Kp_!}B1ya6<{OFflKK7nd@}EdijlYh>%hIJ4?2g}#pUUt?myf7g(F<lLMi0$^+#(3xbN#oS-j-E(L|u~$xt6A4ny`|Am_)fc7M96z~SG*8gnaY?ufaz{fC`rI2&ztqhn?J_lBklpvf3+woTlZH&~1)iuyt)7s&LBq&1-h>B@IZ)8lwYkh{3eSWD!DSAv7)PJtE*&>}i^j#PN+@;lDvgp>pttlyhp~ZoMf65DTu8rRCoqMlcI?Mi(!XX5)JH?rN3DAW%$}f6Iz2r#hhgj2P@kjmtbOf58i*QRrd1KL#4#!8ax;Zh$nqfZRf2t`jokc)vlHB5(X0$}C?KJ4C2*g-<Ka=`!T~i<kD`1ETpxKZxLzKkzm<_hbmv0~I!<bZOR#zpH)odrsuTBR3`ao_a(AD7_&o$geC(KQRmsF}e|)2CXj|A8OIVQnPwcg>JpF&MZ0gMZX2e4|ope?iaJ6%YdB4>o+PVAqo3deJRW8oIpS@xD-cF_L)y|ECk-X7_2AL5DvoCX|)FmEJ?&%3@R8wv#wsDG%vTuG$7kh$hUq(z7_KJ)Wu|e0i@dSn~6gLmj`2R&SCAg-^-6@k=Sd4lw&X=^p6dG>OJbt2eE_yQW{q+!mdUX2onmyQZeCH}(fZ3X?KMk&#fo+*_Fe(OmuQ*v#49b>)vKE59ED9I{{N~~W17z>ixf&~vIu)IS(_nU(ds|CV0Ba<Tc>>=%F59bmGjTJ99EvcR)-a9^4Y#ed-d0Z=nk&Y#@Caz?^TBq1og{6er;50eH6d$2%FtNM)8Y(_wSD+nu){|82ewtZ<{c(%#t3hffBVtOn61Af772BKk6lK3$)IUyXb$rRy=6z3zhS$NtiMpqCL72J0A#qd-zPqZwJ#+k1c@NWQ+bR{A4|kozhQynyD%c<^FX#0cK(R1Fmd`Cvtq=mJPUtpHmoY>v4^k|#(RtT|LLYCQ6%u<0gEEi6bXusPV^@1Lj)@^c$HOR04pwr!nny|5oPL3D5Z7WDVwJfv?~WD^U7SLuqRr6)Q*PMMdzn<wu=1Bu615qCI+!``wI(M)5!x_7R18$zic<xr?G>D4Irq7G=lR1>5&;YKvxb?_N?pb)=cd*y-u^p@*gq#Ky-<Ko_B2gi`E=*G^>^`=V|~@O@D|gmPo?Ro4xT&FMqIQ3?}5q6JH+?=v48$h$J$h8Wo~sza*0gSF#$ncKebmdNrMj*TTIzSO4n22D6jrQV%Sdap~G}u%X8j!U!&O$Un%40WHWWJq%3yBz#~7Bd9@No|=2CeQy7hR0qfWG4{C3177`HWp|IK#%I2%sy0@HXQIE>As;7;1M886MYT#qtX^6*9UnJuXkcz7LGdD3g0wxOuB@KnF0?ljzUa27U`dvweT5Ns0AiO68_{<xD;)Q9YQmi^Lko2U+&ov>s5$Ec;YxwG`gXKv)qNtjHoYGUYHd4?vy61OreLGzu@8&^$-^G2A3ZA8;1DwghbFX)1|`_=cE^v_(7U2REq;Eo9WfX85_zVdvVo<2?ZEM2npPoA2%U9P>FhwP0>F=fVzi8(Wf9&WE;Wgq!WNbkEnY73u-G}t^3i$HoPUyqmUCxHI6a<~aR@SsGYln_plG_YNuP^@4w@UTQe?&&3K;B+P&mZ7wdR7j^>m&sr*B)Y8KSY>fno|P@?Y7*3i=gYSgvEVY8*<;t$!Z>23IX3g(PDNVblJUFv?LJsvkMDiDFTp7vjE>fILQTB|;QKO;cmB2uw^qPzsI#{cUw%w?6>Ed9Ja7q#~SV3;sdun(!w`taJ`T_AikREWqOdph!>90-vIvLvIVyx#%VR&=~=$h735-Rd{+#uZxy=-WCptHMoNQ&(WLv9|&XQ>@hsuzJan<!G30Ua}*0|81PJ6jRp|^4(ieVfU%k~zOQIxoelX@#|x<qX60Tchv7d0N)(Agz7;L*of*1)qm&@a6Cmp9w+IvT1(!}tG9EO_Blm5cpiosRomm|{wcy1-agiZ;q4`*GvJ9u_+o)t=ZCCR!)^Jl!f}VbkW{y-*UZCSrqPq+*h%*P|*gT&-uHrP#oHnmug5b!+GA3+KvTj2cE7td^XWbwuQnofGLe;8nrK^j^U8F@h9mhLE*$T1x*nXz1z#o7t%LQfzP`iZyvoLM-=S!AJL5)5-KMZQuKGc(``22G7qf*LJHjU?G!PCQiFzQ@FU$anO#fHp8n^3Zw|KU;GscuU7aG6kySU<8PH?qdWL_-#Vam5(JP~EIW?kNR1aU>xxgIZWLIR_;U-}4om=g1rwq2Jr24!VJIL4{T$S+xoyI0v6oWNG=^G1c}!0^o4XFK5IIlxfsBmegI^2QGJ3*QSF65JbbnsoFDMF2ZA-G;n=RzP+mF6D0FS;<JM2e$x~*c<5GGelUR7{UXuE%70zFv7!zPC+>+rW_+`&^TK+J<+YTXLX8_*JXzxkxTK3KjN>~H=$3u2SWHX@-L4QTOhu1*cU6exQT;?_cRbCzP^Qckjkit)gP2P;Qhmh-0acjWH%@a;dO|YWi|N02b$N{n<wNl=N)H5`HN~ZLf7sBi?BTKaPEC+{1R8P+2H4la7Do50j<GVLL6^NyHwRk$;MyNsv)Uu{WFIDZlF%O!+%5)?VX(p*kTz7-)3c`TL@<cGTM=0Ui^(Y{EH4E^L%au_syWxGa<V=<=9H_y-DmIAxEvJYI(%rPIl^ru*+9t1n(donLW13-GjW_i_oaX>#Nle=2>Y-~z920f#BJNL`Gvi)flnU}rqO(0(i`CthL_KL&CLS%9_gk#WVl!Lng0{zip?IX&5&C7rsm<GT3s~g4ZFDxFun!dDuC2n5*3w1mKk-@*Teh42avXTN^nn>jWmFOokTIOrOB|Zu?d5kAbu{Ts}==`08iq^5N<lo7Jlh89q!vq*SW%r%PY_%{p`@GVvSh4p?-{;hQI8y@~~&$g;l>RJFC0>Y7><=JhS*sEjc&j1c}hgE$PO(D3u1bEfIkxOdrWZ?8ha&WoTL^sm-pi!0N<mVXqW%VBsNAC|&VIHr`H!W>J(Y7|&PHG|?rC_>>RfW;}rhqzb6~Jd5z63!KP{#e?!Wv0?-(X@bx;@-=f5Y<K4qnpBEIi}DTqUB)F8KK+3+ulo;fm0>PK{ht(eK^Ur@8|HcX!@@*`P2+<6c_?xll6Hn7RjSM#JlX?CSP55(%Ii+gelzu4M^xtbZ$<4_yHpVtRSvu&kj`T}lG+Ppc9v_`OY5;rk%N-rT24z?kfBVHTRC*kTRHdR5sJC@lkLB&J%aJSkoYo%15q-DurgsL!SX|Anv-u>FXvACw=6UqCT$WK!V+>og$WrpEbK*q3r!U0*v{v!^;&h*((X_h#L=w<xPWO#08%X+I)K3;s*S?>24JHct5Ptt$!)G-X!$-vgNwjj#kLY-GkxW~lhLE5?vc-=kzL1cO*Z8hjayBNN{BiFmE+PWX9GP;cqWtiM)Pf_>xLsQc@Jlm?E=HJ$lcSJFKHl4Y=(fvpj^-ezIp)Fozf16W+a&*EEPh5i-n@WIS$R)ZLb>@i-SnQM5xRb9AMyGV-N68@MKn^&N~C)Sg0i$`dQN%YeypIgIh6nolGHPMia%=A>CUE8@NzxD$KCCoYJrhHYt-|l`--2fE;;Dz>?!qkj%2N$xp{V*06O*GoIQ%uSieTp+J&!h>6jiE_M0*L!tu4X;&QkDdLPeJN&SNP%lE1_k_*&+?4;OBmFf034+5Y->yb5jUkU}%f^-=USk2monP-Xu#5^F{A1{z-8%xzAQ8O;eWYz@`+Eryn0|qQQ>hQ>*o7}YJ4Lu)&UWCnceyG=dwgLO_>WmrGd8`5@^=Bw1A?H^GMAnfjUQYST_CZ`CnUeEU^_3OEL}hP&uHlr9=i71%)kH-z57>B+-d6x*Y`dE56LcWAX#=P6Hl!Oup>w1lz;^c;Br=}$hHl+PTVig(LDydc$PzJ;DH%-otr5%*_E?Rd*l*%a^x475^t8sepv!#j&6k|yNVOE-a6z9VI=rsUnAuSe}+7J4vh)okgVX?WS+Z_>*B*Is~VMaZ*aD$pzqKu1m((f7`4fX^p-AeaS+36va|+Uy<S(1QtAMQJT_Vm!ZM&8*pE|#e6C4~&#e$=)an(2SN|WqD{femetQRd{eBkb8AfZExQagci^V!6ZVT+ttiGO0D8GK*`DvO3vX1~8`(=GwFOJg!7V(=2&z~w~s{?892q02zM+)96y6hp!x7s;k<{TXgL?bo-e_vjbGu)OGnfRp8(Cy$u=V#Cu<sv}Y`(LlTm9@4+l<{g);z07fGobe3@$!eGt6>FQ**$3O7)zR+pE~;dI}?qSc&q)}1@8f+6%&20tO7Odjc%RXlN|nd_{h~2IbZQH(9lf4p1PC6%*G^uAm?2t9TJlXL<Kyai`n9T;3LuP$--LtB=jO!OeGHsG_WsMfbiK?=QpKm7muSx_DD~g{1}-;Wi;xWwD96dz<~pU6b%7ULil(pR7XA1N^%UjPC_Yriap<l6BVgk&~dHkY{&H9#Re<wH_Ww<+S`E0b-+1}UCA$sW%HWWMNRf%aku$bQ$3Lz)CVrMZ)fzk(4{0+#Fq;4#_vtkdt}hQup+C+dv9Xl)35kZLuGTh8~F;t5_iX6l)CnH0nBjUfI$aQ9a?}DE;3<=#KTfQ4seEL2Ih8xJ>b1QpQ;9a>!*0NVt|X=kiZ;q0$&HTT0A%qTr=eke*!takyTYpm#(&W8BJV<7~L=D9SvJWj)ZcscrD!XvCA+)hgMRh>zXeIK?ZO|A5?-?a?i>+SWY4NW}CPRLF=YQuIiw%Bl)zhhX`?7Ta-KNz4}xYA(qMw@bb^J<;G#!ZgOszWPQZDXWi1Fq$HsTke$Lq>oCj5Fc5RJTjjG~oetPsm|)Z{Cgyel7wrrLGV4c48!SJ@q}w6|s2PnU6<|$DXcfy&#x^;)<5mQTB&#7_^*Eqo@;}w6`LO5+<RN=t9Zw@5O^#0w7WHBRaU~1<)Y+A*kd+_)2UyIQ36`aY6XE=bo>Z}`;4C`=3#*#VCPy-xxtA*3ZZp|m8yy9)$jifq8;|*DC@<vd4yL)sTL^9JX+z!$$1cFN3ptVzaZ^V-PM~}I*bRa{T+)I8t;)GFwoy5OZq>Ge@8D1<79$ii`D^|v(4*q(b4k&NQtH9m!53BkH3Pyd@l>RF<JaN^wy^Yp_bCx~%S9kY7-B3uoXPDiKYS~nMujhKa&eaqTgEH)YHbiT3qZmTC|kFA(KcWyTrd{0xie(1p{5gTj!n}od=(3`hznm{$xzZt^4T$hB>I(J2B7qUdhK+8u5r0p^rF%-sIEeugBY7(j|Mq0P7uaO;XP>KIAgW2Z5i*lb0W7<!V_SkOzdQ#pJPXbE{JMJICyv!j{3V~;3=bKmv0|%XNpV0{<N>EZ-*RBKmtdo6`yPn3%V-K`AjJ$>b?!G)}<a3ueOhr`3)3B;@xd8P|ajO7(o){N2P-~ENZ>S-2FrGw^-~6Cn^^r%0q|U!mTX|jlD9ec7D9pCwR{QBF}Quyx!oRq^x#yltz2<XRH_b1hGb^uO2b{5!M$yp0fuz6}_3Y6TPS|dyn6*!yRu#hB_|0_X=|S-y{7|d%W&NGSGm0<gHS2-=sX^!`vBOdNkZO&T?nfJm2$Fv2-Ocj>&dPqqNa@u0ZM|-EmO&F%>!qrVwI}t#7{w-bPPnqTSA-))mrSGdR#8k2CCVeRf;S*6;gXWO)kd90BRZ>EkT%%tjKz<6G)84%l@8@kWdVks}ZjThHSy2W{@HhKU&MTV&aSol3JjTHcmfBj9_><U|6|z4S`U=5C<EmP6{kW(|Jn^CA1k)xGUxcbUC^O+97$oSmuY-|?Z+m8~~qu!^x>WbPNBb#@zM!_i|pvhF}{!7`Geufle)>wDvIs7*p|YqpopZg*iy<Gc+qYwp$+wA?@<9nUNzb3E}vd5e{*uS`4H)VkpqU-GRkWSAVc@#rwxlxCk^HdyY~P+LNss1kqbK~#pf7q97$n5ygdOOGPL4#PEiejsML2+5humta}LNG{0lU(5mww!&-#>hBr)Ljr9-a3pgDxp5{xKA~)(<*6Fi&B<+H=^d7@VO{W;rv?9+S14m_SBCFoCTK1RZ3nhhT{s-{&H0Fb7qiZa`|jn}^}hg>Eg22BFtR3BZ<KUItLWbO!Kt*}fRX0ua0;hMNdrlR8RP@c%u*cc$`p6Ysj6q@iVA9KU0IYNGyX1%dsxUj@@uI~KCEcsQM1>ol7McPCl-2FBHe6Wv+_Apwz6FxfLR-{T{c}|4E)vGA=r~}Ol}0KQ$ajO;7+Kf12C{)57R}tIOB~)R8~-9aHLhF4(lc{3B+hEd%qI?M=MTwY|8bj)<(p9s}Ms<DN{-*GRmFycDKdu8D^L{GdKi=1KtC*1C%u*$)H!=sD-i35R*dWDk>3nTGU8qhOm$@q5(7J)OW7BRNSbDsw`LaF!J@VUf5)zljiMW5z&xTvF+P-!E34OE6UP%ducr5%9<71a7+U-BSWjhVT)BG6Qdpu4xYI|VLv)U<5awBjicGPTsYpe&>8a>n~qfN&9Y392W^8iIU;S!uz-QJZftBsnQEnP8<{tS@Z;aO&l_{u8k;%@_j_D@{gR_+%yZSv@((bQUTo(cOhXvw=gU@g%O?55P90OiGcBhmtwm&j7@3$O(}RXogDDo(@w14orIt|Wal^>14q=lW;d6s4pOf8OGH<_q*&_VcUN_!$@0*OSefd3f4tbWXoy-i=NlYU`7o@5oC%KNq&5qZ}=>4E`(cQnZe9)n;JB%{!MppR}I%kg+cwai`E;Yi}@V#AGQ9(lpKD+$qjrt_q_uRjGkX;-8bMCxh<)Q+!vC%9%a2pr$2|3Yd_t(QVB~ZJVGObA(8J@j9e9(CCcumcFTFEaivqSlu#Nd}U3m|Yn88mcqxtJ3p$~ZU|Fqx5v3=j(rHa1i*E)AZTFrg#CLeVxpQE1Kyf@4lhhC&1q5Dz#UCJ#ua1e4%InweH+VrN9gR1U@7u@#+i4!VyUj&>k0w*+_~8?{zMg9r^4Ve4dg+$(-$2_-*iHjnLJyEn$xi&x@e)w%l-4(U3=k$vax`OEBkXAN~nlHZ5?`||kz-Li4po|;Q&Uu-%}lV>6c7W!X&&mBA0&#lx}H-=#6BXrsPbN^d=<YjNXq5ao}F+R92{ViN>{s?uO<+|^Z4@i_ypJjCS^!vHD?2jKiOMf5VliU5)y$E?nR&qP_jxOr9bJy-U_#S*2+5Nrq`o0YFJ41h6$^6eFdvy0UItLlDgR&&kfslFMe|zue<imgaoP*EqF5~m3QAYXQZ(Vz9uRjOb9V?6vo!R4q%g*IOC)r)><&g1p<;rcbWyjz4nA`1(tLqTLs0(4c6ZMA?c5lCj96O(r$<g~g?%lA5P6WaldLAx>xcSBP-fsPpV_OYHpB+;~s!+)0XW7xYWlIS@_|Lo9bzC@0GL|`YULZ;(CW*<1(uwKBbZR7wgu--yICJyqwYUUEYKccpM2_-d9;Gs7&k$8>Y>Ko9BqJuE4EG=<w#8&V>eK`S)S+_oR~d)1VU`#x!oUI()KR4%u??Qh*h!MHbyV!4ooF2q!@xK~R3!_;NN^SwCR|X66rj^!q~rX8HCSkZ1_~M|NJ!{};R1xYYfTJQqN#M0C1rs&6CjXPvMJe2N=XM0Wp#LTNPv{8Q2xyRx7$Ivjy<-t-_Fi4W7@J6G6l#Ilk#<+FG_=SE}H_m%#J;m@-YVEzRMj|ad40!zbMzq%Q5(n0(Ko~#58&h->ye|5+oB-C+74ZnUf@AiCVPpq84>&Ws6lLk+FyjRqc(-JXnW>`-4+j4ahQqQBcSSQvwvw05*vfVA4<mM4<X1L*W1tNCIFkLPjkiCKWh=2#13L51e3w<n>O66M#b_Wdslh3Mzo`5fbw8DA8Cf9gK)311JLm4j?hWEgu}srGu%cfbqaI$R|P@i4lb3^By2f2VT3CE;FLpxPU-DCYFy2K0ru3oC}DB^TAQUviWQ*7|zKM%?GCg^8uAuJTenFJedm~<YYSBzlSA+<D=6?G$Nmj2Lr^yM6(g1xj-=Sv}Jh7kHzCN7hJlVGaMxBEI2+q69!U~lmzNv1g@e&VjU=?iV8|{%|j#;NFqo;bkgCaczI}ae(D|A?R6|UK=M{~l=JI746uVX)d7i%s_w*>IqLRPr}@C5NTVa?tdslG*9$lH)BuHA0=UcmRZ7kmw$??V%gF|G*@zw!m&3uW{Tg9}&Ah&_7rye!x2?~Yxu1-ebZ=YTpZ7$@lKQOIS!OrI$2zgXn1S_)-+LN4VwK+L94ty?q%veVFQ5|nKPeeqX?12+(b<|GI56x*aNl;n*ct}*l5AGFv3T4L2c!)=pqrs{T;Bfv=&cVwdi3u-sA{orJsp<J4swB?Bsdo(*xVdXNAg0hSU)&O8t(c|6X+;cI^U1amLx%-c_TKx-G_Z?Anq=}?Xv27ml$XO@<QL|udlgX#6zKyIzZCsT#}G5U{@$X69q0}8&j*d&UJNPF)88PE2*83ZeSj_A-rzf?p}4?3lx21A^5EOz3vQEN~nD4JGZ(wH&{pmkS-((QU^(rI83^&{#c(uI{GZ@Sq#2csnMagbx|*jm`35UbtWAV58FuNQPpTRD2-+lvB*VH1-;M+O@f97?loWyRH7O*Lj?;EDEy)S1B(g^3JM4n{ZP>`_J~D-hLZn_QIV6}JK<d9rF2^V#%&ZgeT-GA0k?V;Wep%|w|6%ueu62BqCd#(B{TbLmDT&x8%w~}Hdy2L>PJ};9o($<;*%s)L_tZgtAmoP%tXg_G>wRiN$GfMb}$W|(Zptm5FzFjGlV@|RjP%2WN=@W`W3~cej`><jD6-~t>&d2s2P2(i!atbkKY8lKoJ=ih6zYZnv0vyh+3#tOt-OfxXw}f#vg;QIqNsm=%USg-2OF((do8rktw_GYjl5d*?aA%4^AQ5(a`+Zt|5%;+(W3*zxMWtn6k}B`shv{a}=3B?gd8g9LG*bq|-rspx$zbq@51q*T*iiFUqDULmHVYu@QwkGQyrmBAu#pQWe@#A=G~x#`M3#4LMvsa3*CJR7E7s=weRI=rGTRee^R!8cp*vc{0n4ram)9Q9RQr#$(|McS5ZiDbv!g80Cyn?81oHODk@$ES1dpOSe<fWgY%4M&;VQt{CM}89ABCyeJR-ZV}~5q7&saDV^6uWlamDqx^#&45w1(Jg0@?RBwXOSS}lj$nReBnkAD`q7FX&*X$__qr|o5LrwRPLgAR8N|duvj5RefCPhCwCmy6K%c9J3wa@2cQkwPod>Y#{s-iB6&k4$De`R5vIJ#?DD_#?0p*oLaMJ5SHPjqrgSy8n?Vq)l18z>!4s7l3A4-dUIC%PG7pvz>rLK;c8*Cz6a(%kH{G~^tMJ}JsGRqD*n#8kvVMK9e4719_CoQkrd8G^Dn6E=(DW<{;U?^{guoKcM!g;AX>6R}VG(1@vqqv2fim9ZDPbNSE3D0!hjDgUK&^te(z#0MYm^7o5T%D0Z+ZZpMm@7*ix;DfE`3>?B&e!JrBvG*z5dBwkf4Z$leLDMUT!Uqh$w{i5saMYqQ8uQHNQO*o;m}P!sv?jvIphO~v??K3LW#m1Xkpe*A0E3?_z2$ps3uDYs;ebJMeX%2a(f>gZXuEt2xub)xG2Cr!$?tLG_ASGI%{9-C&PZcyS4kc0)Od<CbP};puVc9ElD)ZsMEbh28^4R{+Ce`Ft>c|~!8UL6-BzHFXXc|$^(RI!s6dLaL6R&mR5(yb7DyQ?7qQ6Bb#P-Dz&sBUpg1#TV&ah^Pew=jwfxNq=48b_R%Gx@7%0|l1t{!7QQ;OcRxH+0uvfS(I67>U6891ng$og@uoEBJfoSJ3lwoW(GDb`)N0MhYlR`MCO=}TaNalByrBA(?>|%<j#v>vFMCjzglI&hzk1f_g-MhQQT!a$k;?y))1Ugit2NDM`5E($?BS;O9GT_ayF5rP_0TKXNG`N9t`>}yPevM@`QMGYLMq)MTzl44ugDC**5fWoAR_tQ$q9iVzT7w48Z4WMBQ0IPj=uo-1fZ@S~I_DF-A2@`FDVd6@tQmr`;{MOf=0y{cIb*k>6ID1hhD^uIvE-!0CMQ)bCz9hUnwgD@usMvezkL3jx5Igd2}cUO6Ab|TZu7PH`oY$j|9(&{ChT*!<^PAUT|Po}-t=EHjdJB<*jwbC81{VqHSe~^Hab-<xK9I+Do7RW_^XmD5W<D<0*iImJ?+o>a7<-<|0@4gp0wzv4SMutC|Bh^-i}~DCMo%(N5?L*I<MYYs@&*qSNSiKa&Vt}gX(CDmlgT4V$o8>0@~QfR63NNsCwAB&+@o$2jT2DQlMFMr9i`DGRRiugYAo0Zf_ZSSGQ_I1EDb;hVftQtj{tcBR1I}i@y6-`CA|Kh+JqGK1>?1N%_VSQZ_chF(SY`En<$VDFZ128i<iz6O*OMty*-W%4Ud)B<Z3o49peznd`F6)JsRp&=3wvV)*T1kUesnBMJy7Q(K!dSSOM^m5zr!fl(j+Np$@vn@^nUla2$-q)5Dk<w7w<!sEeER>!2+p)2Hfoy^LH&}!UEzQPD!+}+Lxu1bBo&v|Y<F=(h@fkHxt%7qFDEpiz)6P*Z+PDF%y^e=s<9k$xxr(6@p6p18AxtKJWgv3J-5d$$Nt1fsg4Y9elJy*72T8`Uq+eDEhIrgYra#A{~mq%4M8uo47m8`72Di)j9J4Pb$14b&ZKIOsxcb?$JPh+G+Ogk<nw^{KURYfZL?^xtgDBt{Y%-k&Vdqn>^ODLm#NgQ_{F4#$53Pn;dW~3H$Jk+Errt5^<wCse(TCV<$OdYXCFc^lTs*;XLNhd;$4!8AY<Be5v7z<ntR(F!+YGg<uPzsRX0020#xKI!c0t9tgASPaHe33|ud0Lc)VYmweQ!xu7uUchM%M#TIZCpFi`{&@xcI_f`w;jK~V>3hPem8FK>gq4Mc3K(pgQ0!i!a*yjoJ>h#%*13;<lAkpDWfpT%rM!--qlghr^BH*oQ@=Qsv#ho*4J(guU9dr-WFg$-FPY@x(QiiqbO5G>BJ`HmXi33#uSq|*~oN29v2)$t||!*Cd*LZ{1RO*yS&lMZvOgvoi&uq&Qv3}(?bf8?Y&W>Po{~c$t^qX%*~`wY-flWLNy92Z%mcEZ9OqT-X1SCO(F_clx3kX)?=wG?e|>0wUoO}n6S0tYZMUM%cO*Am%sM50f-JWGfKbBkcgSaLXS8aMrF*hD5yl(=(Q370001!KmZsXCKL(8@n|@jC0U&62lS!H6U@&f)KDoRQ1KWAGtd}j2+#ls3<iP#0H;RG0Qi__8A*$st@Fg(;%S8^-TnH_I1#g8x|t$dz^I&pvsXL<VVD?Sv_vxP${-Rdk0<%w6Qt252u?m`P&t|TDup8^fP|VH^dsE_07{ZQlRiNl)~ZNyuoD3;&m`8gbkaC4+g7qYo5xmKQk<wj(xHc96-`RcdZO3e74+191y#ApqFk}~stSD!V(fzr2-RSGwb1gxAqtT}1T#0Xo_^rYuUefNt#LeKv%A>7qzipmQM!lqJYW`$g3}ek%EAIyjvegBE>0M^p7bRb)IwBG6)e%|rzXDBCXX5odIsw7g5`>dF>FqCmUaxD<6X$qHu?%GBzHWbB0Zc?SY#!P00j*v7z~pq&l#=!%BZf*urO+E!$Bz>Fv~MGzIzKf`mhu9OeSns5Uy9Il$H-&gcXHBC1w0Dzz&;B*-{y%zE71j#|QkXWmF&93cM{w<e3C%o~Ivv8s*qtKyuVE6+;G-r#lNhqKF08uIrCM=+vYx1^5G3?9}{kf;_5K60SXb<)(u<nBDndB;c+Jx~xc6G0hcpB{t^-BSg^v2e>+9ElGwFh!X;}<`hH$#*^L_ychmlf8)k?Genoh#%;J<ouW4m*Wbjr3E}W2Rvai#RT;%=&X)7Mq*A-mnY3P9<}3SEQCKz=f%SXxb+KEcc@uQ;?YY6Tv?8)z|KY)RoTXHY?UW#gMQKPnGuFt?Tij4}G$3U|tbILD_!c9ahN0_Ys@~`bw%~h#PXHG87uY5dfFeP4y|Kh<tCj8tFGzwFLf5YFt|75SYeR=dj#OfN(ykmLw;8uQ6{*T1!9O(k398$n+8QIzavb*;tyhE_Of_ZG=}0~0+v4>`1E(Pe9wix%VaSyb_rWSYB>}*tqNRkaX!}~K3+up=C(WYR89L~>1`F}(#CdQn6H<v?U`dJIk}6Q-5oc-j8anjtMS`472+$LQp+ljH+NTCgx;&ZMu-ycY`Sr;)&R-|P)Jj^A&EaE<x=QMrQo6ij(0AE{_~Rwkn_6LEmpC?I*J$k1SvFm(ecB%T$37T#C37OcK?S5i#lszC5b@$|At!=Dr<!sg_}R4Ic=*SS@Y7*mzx=tC=?SsMA`917jAMOz|0^9p<beWq%GYjI?A7yk{e>p9qAmbVz|t@Fv0?zHkVt*vuZ7HjN00*R4P{>pDZoeR2r6>pd}LPWFg+&y)T;r@H_LWk`y@0Ik!P2OG?CrpFBYuG!CT~tQey42DDo?SGqfnOc$b|D2$G;FSbQNqi=<MvNdurZ?^Sdw)7EcF>#9gO@gYYK0XhJ5tri6nHK$)AiC*D8lI0_@biiL4&1o?+p&9;)q&28A%*BKX17jf{QV_Jn?A+G=*~1jOsJOCUwKq3zbJB<vqLh+C3+8b&3Wg*VQO7D{@C>jm*bz(;Vmnf0`prz4m#&AdaplR~xZ4fyCd5Pi1^gUi2vGdelsa?~R$S)8Bc_?+hD&cF`g;{N9|a8FVKriqF65p*a<%i-eDr70bvOlAN`o~}mUVfX8vlyZVH@;Og78I$fRy~9(W?Svi9bm<YAqsGI-z=@flJgls|E7uGjIY#0T1goo_Ex|Zt(svt#?z&lnx>)-x+izEDAl3O;QO8T|^2*tknNk%XVWiVS%ioMd^5Bge6T#l6@=cV+;{HuAcp@fH!+8{kY$Nq}``nA(6ZT90!;Ij1Dr#3#=iUQ>^X|eu{c;>KNkFAy6Dd-*YIyGoo2#>06<YQVA8PwsFCeBo)WLYo^2msA<G?BnSuUip(iT!$s}`660Af;sGB})I`n6fXX+CeSqXbp~D8Qp`hjm`@;rRW}Ss?5~p{q2IFg;K=ZD#uD0<F@i6K3Os0L#0%)R0Q}<o--v(FIh@D><YWK5LtD=<1f%;Bq{`H4*JS;S2R*sfmg+Ag%K?5Bd1_cyRKLiMLIW|O;OwDmK|ACe^hG-vuCH~HT9J9_4^o}irrV9<vcE;r?6R7|ryXjwOHS|NF8KDw6z%l-wmpe=6gQMBh%|TM(aKz2ZZL1Rk1(&j#r?<kqV)gH3!7LU8{&Tmb4F7ZNFzXTQYej48zehl5K5urqN^6I9U+f5S)xua8+I@`)4=srBjbXfT0acV^!UG3OiY}eM7_-YeEpc1#=AD`FnT|i2X%srJ^hTRr&J;m4D#YSLXJQ9LCs0d`Yq)5u58sQMc+gtAWVyMNR2<?88`)Y4R6<<BtclfPtmIM-p$S%U^&*M9!Xv>tP|?%kUo^-@Yu^JOCFwOFli-VOI`Rbb?_yCV&1D&2RJAUhJ|_a)xQ=%AaOPL=JJk`CxO`@R8{`M(19>heS8xs(!rJ5F<+slGbO-sKFt&=b4Z2u-Pjz>=v?IRPr;CTaRLBw1GN}A6TyE0G`DEW4K6}$BglzDBiZRjvAs(k#47(*InNF71b)_hne?UDIiS{mo5|*%?4fLpmQrc%rQ0kZqdED2RdIIzKv$>d+2o3zls)K<()4}Gd<*BO`7hon$FCf1_BKp$>Y<fkMniqv~|J+|Q3Ip7NtQ0PdGz5@epiN`rQ3ANor?3X`s%2T5mz#YSvm#W>+RmIMs!=HMQ&wn7d(V?dadoj|xVw*GSZ*N0HM_zID#cJ!Ezz?7ezyIAE7Z_0f%<Re;7%4g0$g&_9#sAwl&j(lwP5jy<nu}{Xbq@EEKY2*lpSqi<B$=giLGCYtKhy~9QzHmuj8Ow6k8;?Gty$W&-G`x?YLgUH;P9qt9>GvMi7aM6=GD@P5U6q4{4fz(E5-FGOqDza#*?1{iv|l<Rvo3*t`JDT>az0)xUp}Qj)+W1%-JMPr(%nr7OdGV*)sih|jkgtc!W0pe9dAq_OX$8KrKmI1-ea@6=m8l!rrzb;wBcibzqK5nt`Zml|bkwu`lNzKr#6WDlij-bm$2eN4%kiO~L>cD-F!qkS89y|O+uDR0_V%M^rDoFD505;j?fpwcHWMca+=a-gC^E?-yu^&wSOJ`oVTn$}`uS9a>6>d=+$M4?#w_w)P7i%B~7nZ)mMopm5Uvwh6ea|q{$5Tvhct(%2BDo`M(KNM-;+LR7+3+c^oBV8PJvKZe9$hC%3pb!gabUYd@El*jv*V*g3gTJNwHH<6+I@dS%f~Q`;H8>bPobv5Jjb2V>x;t&o@OIRoy%E<2|0{V<zviU7lfl1B4D$mGCZlDA6JWXo^^$9@jGbH@%9*IQAh-O4h}og?9oeBnl9hx)76xTxnvH3Ylnq44@i8e&0?%Sk#u98f3C!qoHQKDYHwCsj+}}@mBc$N`^L<(L^)dw*xBHA{6+Dj}gNjFX+JoYp(SsmHzS<P53N3gs`o*ol5phm-Dd$q-Qkh!v{L9QB$)DjTcng7J1$#!ixf*Q{domGJd&ZPLrI(iVm7$RnPi7;OuUk_BA~0e$ShoH^@>{=Kg~+76P_XckA)r>spc!_*oVC59ysHGGjH~?oh~z<7@ku~fX@lN!ZYs2lms+`b(A+t3)UKE!#5eaJb2j)>inDikpb`t%UC(n?r{%uk>p%dSQ4?4Q|NL|KFf#Zlp-W~PA;7M@m=^Ej-hh}c>9`$D?q(G0lj4TX$N7*YO&0gSC`Iet0j3fS;<|a)l)=5A0zrUJBHg40=&^YKKShviwf+|0iKB`R#;tiywK2u9<n}@F9A^>?AXXxYdzbh_2mRQ<_JBM=nD|r-Br}g~-YD6zbA#aS<{cDU6`#k35gzPvRh1amUy?K5cNQNyw`>YVQAAmMcJu&R;TC+sx1zNzKTvV0wz(QUhCDS_SA2FA<1;I5`hdm!1TjO!b$`rST7UXBJXIR`=ek?4Q<hjlLiN1><avvlLLjU1S|H6IH^EHN(~aLZz=a@$`Z&fLoluTG^?G%#3>Mg*%q3jP5kE;3gggyQr+!qy#QiA{;y&IC)hs0-UCp1PiFoNsj8ho8vI*Us`J^vZ<qFZQxl2H2mp?<`(oI+m=T9~Jxu6H@yh~l<vea279Nn|KSE@GKZbw^(`ierG%`Ca`zB)J@L_Q)kWqw73wBRIPcH10zT>&>X28W1!v8(IJ%3tWntg@a!W3o<kXY6CF-A@L-X42=QEJPykrbDqeovkBz<&f#JW;!<R@pbj`8&9sCa(^Bltf`=l#XX&a_+yj+>*mLpaOU$UYw06XSa!86ENzvhxOM6%M8yP-tYHJ-l&#-UY2SbGY>7@0AtAW1z-q4RjcoLBbr}}*Zaua)O{e}zeSQpAst8@{(7FKZ&ezOx1ITbAO~MjuDJpW{W=>P&(3@$B!oWUkA~E(JlpZmRGYkUKY3zq=Oe~a?gE<u+fKmy;?#Vt+J6L(m_6>MYOTW--8E%V&js=StjE#%ft1a}S@9YD7;4%<kF}m3!h@{}Nq&eYbr0|i7c})>=pnb`CPm$OXPEG2Ls%W4QRcXW&_TLPHYXnO#Xrx=dj>9NjiG&Wm^~%R^takY}p5vV$3tJ=^=9>pka8uHW4Id;!1B7wx*0nKZlwd-7iyw$k=i%1mm`K3Zqi+(2VNTf@U9eUv%1^5JJvn;mBStN-KN!F2BFjk_Z##)Z8;>`TWiCzS6TfyLDSjf*4v2v}NLqk*nbUvGB%>k>D*-9J6rcbfKuZJZGAE@EIeT%iX1_=F=M}@Tz7^Hwv%%2{r_BjPsCJa=q5nqf+}0@#J=wZ9*JVaSsjf~RC2iF_U=%m)k;z|#62OHXbS>W6{>9o#&UGiwx79%gN|?rkkJXX@VWgO|T_@cjgD#zlM+8k}b&L8RX@wS`Ig>QhpzgTdi+henMHG*+Z5E+04-wLH+!)aSCLtb<UmGV!ial<C3mJo)f^ckSq^k3{e0x|ZhLk;jlRE45_S7l1CmkXmO67)Yi3L26+i91eQ=!aqh@n!t3&oLREw`S{=eZVW1V>|{6JP|iUC_Oui4&v@m!>)P*#U@zGMUeWajNX50WtZzF(3GZsNceN-Osa1w5&0RKgDUEU|Uz_)66ys5?x#gy3m2e9jKIn!E23tgYK6m(H9tmbw%^wiWb;W^qN}-TPQw9hn5WUy&}LI@6Nbxow>AVY1)$xPk^mIAc#3b7oybKp-FaW5Xn{}7DlOm!ZO>Lf&^q~r!L@9WU}p~y8sPFBHqA*Fuubjm1}`7SJyl6hRkz~CV7Q^rymm7ZiqTgD>giKm}R6R81OCEun#=)hhN*7gO>Pp8`OzFcc4gFm3Pb?k7a_P35{EJvb0Er#eXm=tke>4<2yke2vlc8ru#8X`Z>KU)41x+n^PC9KlV%DTU2gm<R*Xc2T$&75nDyfz9ku46lS6i4pf{vcCHUp43BpRilL!&NnZdm#Q!WwP}v4~4yYI}qYVdn11h4d>*rI2hEkDidXtm_{7u81D(2GThsX@FY!B>qJO|90QK>x<8v$7vSPJ@RDY!>b^R#v-4tAtWgOR)!*%9ss(q=XC{BO|@U_1LAe;k@`9fAUBRvZQ_hDGdoK`9cbQn*_z(2NhU{KYtP1Xbg?_DBG=(T|PPvBIrv8S4jo{8y@70s>2wl0p2%9^@-S1GeuSF!HS_cvvD=kx61hdO+B1gOU*eFfujt_b+18W}9@yTC)hy6jUPcO{g66Q)jeXxU3U`+vCQTo1B|dITH)Q5szt>iSvh(uO#Q|SH+emU&wC)j=wTnOx^>K!{pBR9+w30>8|Zv(%7>GoSZA9l5aNZ+(&0ihO`v|NbrM>hQCarV{M((&h}QR0^pw;%TLSdt07!V6==p{KGCfwvIG%1boI5X1+L=!<8^+x13Hs70DQy~3(x2v;Hg-`0~kmD_kkYT&H@CD7m!euFZo!$7va#F-_HYy`jk7PGedQ-_K@31bL3&uCF2@=%&}F4b`u|WV>RHzrSRB1sm)+Sc)%HmV{Mm=WJ;(mqWOtc(1@<=$-5&dnS|*vX}kUje5m(P^?e3nux(6}V{3X#L-poCqTz%59!)EG)mkR_<M%auTY1!X(g<>W^iJ=wF}BekE~CozI>?Du_jsbO$d&e*S9bg%W@ba1C1Ed(NL3wjvR<pC=narzR(9mj(YtUdpOMOz{%F(`#0&U;SPdu2q6l7$Lv3xWM95<~j^&AW6fxMdsHn&qmBCePC4AFLx%^(FE-6)?D~PjdS@v?2^Z;Mu?bC=p`0_Ng*}mnz3)Ef`ZKO)Qp%z*PJDGQX#Ms6;H$c`^2v*F%XBP}h!w=4+Aq(4!;KxEWGigiXiH08$)Qum(dt^ML`PP%+sn=Dr+0r)&5AxqJ(R}x&XmV~Jr&wK}=}Q&EV*$(grAR+iqo0yIO8l<~*O1k<qp~b<Pq^%=hu2uI218;QvoEK!xb7CcAZ7VJly`WbYISg~eo2c)``ZQkit^N78vzANnsxw)!;ZQiqjO_Xr8wvx%8mJSfwC1@3g{k2IvPuwbD43I;7R~&v3~zzwuIpfh@R&)5D&|Y30?AWXKbh3q0(%<uP2SD)o%*b@zSwK+w{`p<t`3$5Z#~@T7LDHiAb1mm8eIiLUbv+fvEfyH}LTKvRO&xV+>#5ha7pOBeUi!+@$~+6zi)#X4Ak0gxSD!k_qviP08|dUYje{_{l`@<v0==U^c5p*UNE?O-o3NM5Us2WO{?f*eMCC@h3kISQt$>2_zX(my_t$9p)&Fku6Cq9>W#gy^<aRh0r81i5jMYYeWuItQwM{Jl?9w49PPJSmAduBrD1J3swQqTw2gFsCapNc8Q@h+DP@sm%dfeUJH>d%Gnt_BAivLn5hfR?3QiHgS-l$#uhqKMKk4j7W~Afpm*4@s(KoCRL8>VR#{Z6Lg?{AlSraS;e4mesf~DDK8Oab5|u2ZFS4cdTA!%Djk_HE$W8PvjUN|_TS4y#lJx|&q5*#<g}Ee(sDZ9exT$5_zpUKU`2qw}uNom`QeFsSN8+$z)Y+5)%F-GTG_~wnHZ;tnjWei;gTG*&_`;2iJG4b}R6RgA?wM{|FDX0&MaXQH)G(gtirjFshrYuv&zqsr<w?L+?!Zg2)Zih$|G#UOs+ZW(U|lFk6q4ogFoC{R0aWnIX4GsSnY`IZ#`C<j&21@ggUsKsb=eR@<B)yFX%O8Lauv-iJkZ|=ib2?3542FuV{Lbqo@9ao{pFC4TWs9mw_L$8P*FFV+9@^s++C9Ig_k5VAj*k`4w0eD&^92v9zrkOl-_`xcM)Rcq?iy|1O)D6{qNR*r3W9Cgx3VQlQjt*A<Uh$n@GZM8t!B8%;~SA1XvwTu2IwNxl)=pY9vFb>EGM*yIK}V#x(S}RD3AGMb648i<%5`9b8DkG~t+`MfeSLkr(7Gp}Hgo1WlTCF?dH&q}od4Q>o7uk>f7f$XuXgnx{eu>J<$~#udGLwRG}?6~)_Rgu>Jf<t2|Wxw+{Yo1Nm$N(iax_{g8eS^%k6DWYiYH7Z=yXdRuI^a-bVoeHQUq)?Qklw%YANyQrobe(P%j7Pq~e<Sb}rim2XYaB)<9rp@!UaIai_>nH5nSa}mpA}X9&GRINeLI4lA&6)*)VJ9|-uMKL#P;Q?b1oUhnObdY7$xi`-A~n=re)N?)<JsLlW1<Ak^Jn$PkSMtmg+l;<wZ1m{}Zx;FkgnJd|GP6K8GHuDCLLP*dxeLWe7>9Ay}j24wa>~p<nz?k$;n`kxc)Z;smXVmrq=ezNmnsE8|{^tYBg^vfAG(F1-AZI+eU)9>}e7k8s+QGYMcaA^TKO-<v>(Ru;5_P|sKfpY#jK)`U<COD#>qSJdoVHo9)fvYwu$p~(ZDmB*B1y{64+Duz@@?Zw)p`?NmsG-p5*Agwdx3XGrAY=g;&24@+yRSFpz0VOW(J@>9>f#YZE4G>;$sSPa>7ys5a4NhNO&xX7GZR-uWos5n^g*P3ou3!ROO7ZU#B<rJI95-oOBDehE+_vv@iU`nSY*f)?gAEsw&tkVQaOjz~Ur02p%Zn(r4fg%D{jhKx0YF&P@%K(v^zxc(0D|+hk^S62fS3eWI;6h9jNv*4Icv+EH9TtyqpihP(%-i0Wpc0y@4-Y=6|(rqhq9;e1q57se<gP!l$-_fxEq{?1zEz2z}-D5kj)_AuQ8`S>27U|3V`=bYKX@Ic1Awi1X3tZHbx1FDjkU|?xG-&GpB5qc7Mo8w+g^yzrp8+d`+=^J2Sc&`Hg<iG`$7|y@y;qnyL#99~Ee?VH8diHV{_?iEr#|@T;qiyzdjdeX+*}ssF`!;MbkBl(GDYg<l(8n+m;#)W#tP=7Us+MYVhY`Vyy)cDlP#*;QC}2xc^EzsKX3ht-;F#4`^@i^Wpt(i37gV*Ab~mR?6O4M|Lufuien3gn5>erR92J3=OprHtX3Oky9<(U{ccn|7RU%<-(|S17)*I+0=0M{<>t7I57u|MU4TnHD66%L8zSaZ;KEPeT%<OZOV@gs&KQtO9Xl%#LkFEG>PdwAu!qZ+)!RU?ohXoE8=n6-c^*U?f3GaIc%)&F87%g}rKiZ)r;vl%GVUvU>L9beOwz@tV1r+g7ll_?|^H{OE*~GFAhNg(!<cqG%~7I0^A>JDke9C3C#E16RKqK7^jvWPMWsXK?ePsM??lV-LT<0@48*Zqx_^W5n1Mo)wV0IxR2&GDPFjfgGmPIuyPvOJXJG)?+IlP_(M#29(r|X5;3JiYmlI7z195D1HSA^y(48hmnwd899H|9~^3b2G@sICzT}_n{_ag7?}ZiK1gvja6H6e9G3rpW5fLx5(6?W8Q4m)7Sh|VrDjEkcY5+FU<@lQ<RGpTh*y*doLoL|@V-K2*$E8_Y=fYiMs67CK>P;dcxfoUnH!FqMut@&5}z`s-#e;`CW6s@4#^QI@Ur?wPfVKW-05om<CsKfZ|g-ZCe|b$v<N^82@FvP0HX8q+iap0GaDUJb$N9b^GK1Mgma9f*7~?MubRm$n%acsGMOXDv{l=^*v|&)0*YK<q)D3@eW^)vhefj3;!duNAVJ!R>$8QlefsUaO(gA~)lWs=Quv|+F@dCZ6kVHI>k*bR8)I@+Sdx)*W)3yd<8JD#M|0SZwgpZtlKGAbe)7n^sGlg;7RY#CDf6HogQtY7&lV2b;X5yxe^!c(#W^f4NJu*>$u(JlH9&e##O1?3q|007sGIUV{En@Bp1K<Hcdat*Q8ma)*F--tSRvt5NnrII$V-K0$)9BlQtOSB)b!vF>~SwlG79|MRkVZ*C%neEUyY+mtpI^x#a&&g=~TDyAiAZ<?yHe5J=kJC&lm#1<KGMx=iI({B7N%jrGZE>bz(wDMn^(NaxfPwHzW0X4*@obYmP<i|4eBv2-Jl`OZD5`Nt_uRz(XSgX6xwDL}bP>#P{lf7(sj#HcoT7fvO0VxhZ(|^kO>2+u+Bu^FY8rL)yV1wopeb+l(d#@%|W$M$r*=k|Q_<i&nCST}&hfp>esI92>meb?#@i*zokLmj{DMwrBV5$jp@;snoW%RAw;S1VuTk81`li$^&V^i_d3P`S%q5nayXE#K7ItUih+=A9Y`pe~2F~huOX}#g9mrkmUjxnMYpdg+>jF?*4wqv+>2_z)ml<7WoqeO$xtZJN0dplM5p_(FS2LSd*a@z1PU3G{e@sx+&AV-ZE4m)f1EOYHB}gU;^)XBXR%&JQOXfb%7?6FGx_kWy0be8@>P%Fs%U$2RbOjw<YEC;ATu-e%-*2;I0C`&^{Lo@XQDG2FEgji~=sKSJ20tcQ47jRMJ@V3-Afcwu2-yLrh;7CY-}cCB0_05JB4#{>+rF=K<>c6H*MJTv-hnpk>2#v=hKIPF9Oph*Y{Hz{&(fU)oV2h86bP(;5`r5(xh2K#jV{t$5XlLnMw!>G(M34Rz#5(d^HqiO~AxZ3qcaJQ{sMtz!%8{M$gvB+}K<#SaklNLyTKse%MeYy~F_qcpAlq!_w~tOJ%<>fm@j?m~AbP9~I3t}9ru9VV*hD1lIRY$%WTis&K(jbRB(`fq**ZFMw3?*uaDzG!K`dPm1QVgb{vYjV_GwlY794H<B&uDz|bsk{UK4Hz9(!`L&L(-3yEe71N^!;B8(4Xp4PeG(ItF50wS^;sFuomL$KFBW<F9R|_oXZ|SP`A{{Et`(HjQg3d0#eJ_BJB`y;FM5F@U-{uI%S(953LS>meq>-JCk&MUu4`Xk#0UE`Z4eS)PaAEUo=q`B*MV%IFR;!FK#|e)80nNd>ubTUK~Az-IJRHGRNRrNqcvKJos<teSeb)Ja%vnQmB}R$?toM^9+`de?9(tom;ivmPcXAoP}In(a8w@R<#uDwIFVk4TregRe1(^WcI53bWxVRU>f0n*4j`fHFOFj+8WgkBUSp(+o3oZk3jN~Z&N_bj^Ap4_t%%(|L4lRuvecC0F#vYxm^RjQgQ%1^sV%vYKHWYMaE}<EG`Zmvl;Lz@E_dvF@G^P1S0E9P8dpKc0MaK;Lv!Zl`3E~3d!_(1jp-@ZWoP^wU!kQ4zvQl4$H!*tueMR|yK>4rc0qB=QHA3KkSY-oYDrq$%tXFu#cywNN&QNKFqc25u*f}_QD7W&T6`izp^?;+H-1wboV~$<`x*99N7Q9a%=m`Jd747_z_Ufn`DX~I;rWgEzZ%Vxh?>ziDO^BEgLWdCo^gg_^-~d2Y9QN28<;S~3So(koDNW=!kM+Dm8XS1Ridx%I^j3)uCf$n{bdDL?fKSRRbfDXGZ_E$UxA>6?R-ntnGp<emheG%Ruhq5rY>lK8FiM6v~fzvtB6&;daVXjkrGSF0OJ7%Mcw%_Q16=nLQxp-l;r(`@nlz^@gtYjAgs_ALne%ulK6KKWnnx;6mtt!ATGC26H+dtpn%g;qaEx3ayZ3rj@cUuvu6mjogwXYe2qq|%M`6tp2NqMZFAJXSQ|{ZLu6j^`*T1kwo%CYMp}jeVTV~D#B#>+VC6*r?)w~VjD3f0L~Oy(jYuqj1w?i-P_yMieq$Ot0mkJ*RVq=|jk|5#DD^Hytr9{E+#C0HwjBpMG0no3wTS|%$$FH^rtklK<Dd2pxmNcv$V*4wrsggg5n%mZ?zgupFyLq6)ME*ya{%mL!)4D!Qlr3zY#F!VKg0}RK~q;zr|Pb=xYobp)JlArr;MVQXc)zGv(4f@w;7-_(OyU_QrdYBN^X@*bPs93m4-b=hq1MABI>Vjl6ik%XCH(OoGdO`G60^{XRekXMuTkRXmB0sN$IU)))k6=l9Xikm|f4|+U>C44zh9vCLm~H2HQg3MyC+zSehr0(#kOxKnF}cb8mj$0R0b1)le`gEj+SG;Ddvv;!@p|t2uxa0m^y8f-_{ce;$?^zy;=IshOZN#~2Suc-Mm|N^nSsb}1ZtFl-K?waLwkw?lp!G>jXe>VOz0D3~vKOMOw3>I0n#{fbT8VGm;>C9rzH#$DrMm2daV=h>CKrW#ABHK7_@MX|W6%%XzlkuWvv-;pc2ASY*W5XF%i3h4bI-a+#VwxxB@{^aL;6#wya;P2ES{cZ8v{~gqSk3FeJcK4Xa?4eWhy*AyO9A9>C8XUwjhFw3tkKr`<eEJVTa;NyE1hVYPry>niMTOih#o01+sUfKO|C*Du5?`pi>fSXCejhuTrrIP}+?|S=XBtx`i1dq=dNy%~>@Rm2;^PUYTk|jNJf(6y(FBIyXLcc`>VP96@sg>JK!C01RhSfVadIE(l}%3?*37S~28jE0q{A5JY1i62)P8-4Y)~FH(Nx}EdccY~x@zf&B$!zvSXqftGb+|O@Y!8%sRJtUjO7{I>sUn_M~pDdjX=M-+C&q^RKQKA;*`?~debX+sReW81aD{PT%y6y%w9rH?HvN>cd2}AAH-sh5xX8@Hzd-Rbk&VQ#tLFQ_pwMJ6`kxO#U{!oRQy6r`>cjox#OlS3|aG{LiXvu(KE#@M2jf3^RH1@YzTfc4HCEcYxRMie#wl=f~$(cPjpb!7g9@WISUDtnWjt?Yn)K74c~S+(o8xiIj%(5u9(oA``FK#O55FKO*@npQX6qy-CxUioHSiSZ}%<N-15k~b&DVorQcrN%Y;lJEQ$zD`uoWwrEM)J)9#`~RgFyONf}d=X~o}D^a}AQ!h0%ZTI@Ryd7A?dMNpwGEhge)IVTgk*P%kTfREf+ne@JuiOWp`qg_jcb${NV<r@@i(dkDI3G6Sxp{w96su?CpX=)}sYWte7vBknfey^{c3SU6Z3DFyfuX!TqI8$iGibZ@BQc{289U4}ytgtJr68bs#X$<DC$_f)(ZCRRD9~!zQx*Pt{=j>w8=z6>cq=0%5c1x-Jw_e*F8yWi3b_DH<_3XRG06T0}KI<knnBC|c2Evge4QfCb8QD(-_@qHn1Nb(A8TopKX!VvI?KE^VXw$PL(D|XzVVh9`4+5mb^cD13AF~z#E{hc&JC<)%-gODR;f@J9g=?TTKiEp%LZ<u!I4%AfNn~58ZgFlknp+Tz2y(6OUV`rGjYNRF*pML?W5u$8;rR4B$vY><jJ0e6=85kZ5_3!ebFIAVY}q4V6~Igf+cxu2=XS2P*`(Dyjgd1*brHu}7rDj<fhj^R`r$b<ag=x*67f*{J7Kf@G3x8g=N~X1grDsu5}xy*T4uOwe$?0z2@Zj}2F%zi1ktMz^>^Xa0?<L!gs`=BOh@D2j!JGAKcq0KSvZt48nCGH{i4dpFh`L_+%h;1!i|kOY=e3<;V+;y^$d+@N>&c(kCNE%#VSiz)UZ*bA&|ZCx)W^SARCg#xqjk5u!@5N`pxeG9P(2|sYnL563c+6AW5e9?TeSl9Vc|yEm>O#N$6>EV%g*{*WFj%hhK8_Z>yA>us5iZ&4pV7FSMm&c#)i5V6DGVfu{oDEx9WF7#M%gO)Ii)DR3o3KWsP}Qpy)ZZXaf<2CPD~x)Ll1J7cFc#F~n&H!#^fXbU#d7tD@`D(aSfRsgS&l`0p~ZLwo5OuocyaXaC0b5s1yDZ^_)U9b;}s{xd?e;fc2wss8vr@^o%Zp;2V%@?npwl?jQ;1D5IEmRp>OJ%+f1E2mNYV@fDO$Lui^Kjo*e>vKO?ib&DKb7-vF&)h!bMqw%+19!wle7mr+A5wTltlv3ny{y!S!t`Cli<?~6`qd&=)X4!#ioU}4B7YEE+(|!U&v<9#V30b;8<|!L}X@)1|PJ<IEMg-iXLQ~+xg3mQEoLyA(lZb)C1XJQT2Z0&ndj}t9EIph{YGw3&LhW61Ot`j4z7NM6v$w35GGXdR!SpN@ov1fraF~&eHBlC1fNx^viTffqY&D@}>}V5n@~y)CIP`2@v<`B2j)Pa`L40QN#iwi{$%sr|^L~!6y=3mX<(Hf}$cV%(uBUVn=FXeHBA~ty=f#DmslCKX|?03ZTS3#gPK2eolL7Qmlat3_(-4x;Wq7>DvoIu0`OO*P~b(`{A87bOSsc_(X1w$zlAYF&nv=+9tZuDfu!HH}f#-@us^VqiNzn^c9$GLrHgFL%`Pd7|+Fc<~I`wKtEW`!E54<1swrC3@R4<llW{&4y6#1PCd<24Hh-ZmJ=a($VcVMbdGxLiv=()&jFBUuyXE9kv|Yw6rO0s?MfuG=fHb*JzpWdB%ty&l>h|09OVcJz|nm8OF}W?d8ydM>$h+O*YWWIsmKep2Q4|7NfLm&J|gBBa)c8eLW}8dyvc@Dh!;tCeFKB2VxctPuY#^t0-V3|;V%L!zay9$j(1RHUMc97x%by)`U9GK=y@lK_KvgtLN;pDs`yB`eDjm=Mj5dgk>U*LPe2vakUxh90(kgPA0q5~S{*<H5q%*?T-wN|+|QgPxqiB{q%bG$9-%Q=2iSwz8gM#*Dis!r&QIByFRF&^RFBrcuIWO*or5f)g!5P9KfTbQ7`-KQ<G`=r)LEiWMEKbMdN@BO+Gpe#$PwDNy^fh?k?=LJqTOi<Nc9VGc-K*d7>^{H7}-~%l4l#kCJw0_=k{KzF9x;TLN*)7KNqZcOBT>BbXLuV)2Bm&fJe7VU+A+O+E2FLn?8wtt539wVKd$OMzcjL5n&N?)8xfeNa+~B4-Y(PuSPI;!zGfk==fj=iiCXht@oX9Gy{Sy#&E{Dg&|cm@=#nVwx;OO|N0w@ET#Bn4svB-9lSu1)|DAB%3+8?T*;qvsdZJ{*mU^)KBuCT?zCB@F2GwEaXuHm5utEaCqXd4KJZ;8_eCln*OnJo7CZYc+Uag0DOY9-fT24rt7393n60)FeCt1JrT+<^16j&*q~N6ZX5)0+O84?HJ8-m!(x3WU(PKmk7{bad`)o#R8lWTVT<B5!(q+X5skvcEFdm~9Bx1pH70y&&-XFIB8!hu}H?H#l{7qGQ)Xf;RD6i2ScXOVw-@)A^6cYwYQ?Jr+`yDc#nL9ybL)>BHdhULRME)m2?E#Q?49mJaRuA^4=K(~%@V<$?U&(UUe?Z@-uoqA_V^we3>{pq&FiWGE1lC)O(52&O$Cro_yW|X=fnDf9gDvG+LXB=nu|Uj4J#{Cu>M3_wOzY)VjVt>`T=prb4c-Dw8zh~GaJ=5W2&M;G#(3Fn*R;v5ePM;|%ipKbRW`1l%ujKIPrSsan|}z+P{P6>q~nk8{P@ce@eB}Pb0ad?+yF@z5-upBspl{{{vL*(z)soH7dGUzw6@IY!0%X-=aUrP`qZ$GvO{}~O`uU0OXZpR^pS33<vWBF4joGENn=5Ja>ESBE@|_sXQd(|tmV|dwuv#ARUVj96Kjy|$mN(+fJ7S7-jfj7BCz)rLDOtCJ~x_zle}6bh*2@h*0=&^RHm^QK(yCUlOsnC9H}0w5vR7d_4J$fqVUT?3#V8WZ%m##sxuJ|*iSR5e*-Up?|`Jw$xYZQMenLNuNLGN2mSZi9ci!@VcR`}UYHMdlCsm=QNDNL;rOSHq&&K6>^X}ei_FJI280di9i^t6QY*x6kU+C(1!zQ;ahc?zSXiJuu`Tue1iBbl8Tn#btlnd`8Hw55_Iwn?2l`h!7u8G89)tMGByg{R-^1&3T%x?uPlN@BO@!cf+!!6j;rn3-I!po|!Y5^Tj*li2=)`utD%w!T8R$l(I-!kCZP{YNO%p?cfK`sz`E9cz`KXmd97q(}tgScEcgE~8J@%Bh|7wXyVi>fLRm<5~ntI<mLIiy(s}lz0!~M{=0vVQ5?E?>AaO#UNOw+T%A+KfhU%^V{U5JG8gI}4&qjmC$93g3%yQg}%5CSs$VEa1W!MZyd%`AnWT>(ATA&pe4%bJN26B7XtW~vc$0L+~0uc=lK6`9?#yQ-;}9w|(a<0_jXQxqHYw%-iKw~6j5cBM4VHrxEvBiGB<2rc4@%hD@3L`W%(BDA2CG&?dJGe>T|OOH9@Cd5%~f`@x+*wXThsmmUDGw=ltSe`1qn<q_(eymz&j@A8a%00Mnjc6w<&;nAvYyK&KT<dkLA@p{~#A?fqmG8cu2_>XL;HY%01OlbU`+hqgxM+L)#!4pHu`*r3-B4)j^Hr%81m1P6Pj3%;r*e8|fUdnpls`%0Un#ROiRxPsMUH8)hfi6MZkg0{|Hls6XH8I2UY{7_{x$R>rHREA3C~&JGYvr#4f`DXAh4$uuWc*br)1!#Z&M8#76en6nc=l9Xalmvl4-31)$_Y}hUxLak?NW1R8K%AqO{SaD$!{8K@d-79QT~kpT9k`x+!VFS<vqzRYCZ6f6Sgq9IDqrbuzXZyIsZ>xH9bGMd|zpN{8WnOPm(okH!mU#pRZp`xrt8veBP4(Hc$Fvjo@y4Vb~^!Ns!Og}Hi3XrIO;+3&F!cgbIW7=k|dri#VXyJOc@TBxp$9Jhz2?ds#-CH1e9?`o7a6lSxbT8D8N#iYnLqmOv1MwHn72{f*~>HVaJ{?$*hk6Lcw1AtOaWg7KmO__hiZom&Dh@7|rp8@GGQKi+-YR>g@?15R#PvPQyPLPdu`*1>!t5lI3S3jEj3=7~Dh#pde7Tf-_+(=vpb1YXwXzB7AKg+8CIM9NoTA;0y?ZFv^rpwAX(4#+f7_A?sbZn7wgGfV-JXVY}Vh4*GfuCA@L}%LsmhEMxv3YqbNvi+Ek^^omayZ2@^1e&0r^pbw9PuKpPI;fE4|^RFoYZ=~vQgKya+x!L$X6~dp}*WK9qw*HB;<8asQhftM3<w{>VP6B9xOmtg9M>eSPQX8`MQnb#OoDB0ILd8u;o8$HK59-(?%&TAC9Q$xL~HwJeLdS2&wRL>nDmnws2l$)|C6m-$LJCkU4PSSu)ZX&p1Kkf;UuRlKQsTc`Bc-iMD+jZL|o{L?3-e112MtR}QD3eSal3RK0n~l{=q723G2y_$;#Gq~AjW;`ioFD@g?*wy&p(K%7y#$@gSH{xY^(6W0waw%lpxBXc5R4afuBy4)M9sc5{l3cB8*!Um{Jt?d|l3y}nvE23@r1k?qz6&b964~G_BWR()Clx_enpy)MXse#><+*(y_@_znYP{F`n4jBX|Y3nqt&yc@c0J)ML?6Cq)PZRZW8t@gDAXLV2O{$tEE_h~Ss6zO08*Fb2a@<XD&NC44O4a?rPZOdO#kiU%9ULxU<K4o^HIo>HGx;34PNfkP{GN&ne5}A@0C`y+1NZkFil<d<S$A6Q5o|_8XA{&DshX-N;|%aAC&QMQSC<ob0g3pVnWXtbuENqL&*A!X7Q`8_*~{Ie7~(QwdFD>v8PQrZ91>uFYAxdU6BFp5Zn+!Rs{R<kG6_Xo+G-=a5LcyY1W`7XK|4N|WXDx6dRu0~CXJ&Kl!0{hf&z@ZbnhAR3ql{;G-wZg9EPaDli`x<*C!C4Xo&eX)C*{OzqOEjzr>yrWTzL-1s0N-{&N{<Yz6#+2jl29df=N&RzuwEA9p^2Dlw@n_%_mWRNxT-$oqT4+sZDF{q(FLhjUK*JP@HD(r7BfA#_WAW_*r_@yPk$G8W(pwMgijM?3ezHAH!NZ@A8XZQld&7MCE4ibozXU=ar?VqL+Kt=Ej+pL+IqL#ZM&6p>nc6tY<hU1VU)X97wVT)htuf+4$byfEFeaQ&*!w|Yl%&2-$YkKXhABEWWKs=}o;@B^(08^2T_n)vi4l%xhhz!Pnt0cOrv5|jI$Hk_7x)u@0^M~meQX;45}bVPtz)!4piNI94k&r#~ej4G9{;l-UG;hgveAbJG9Qs{jIyN>#eZou;#L&V=~6q=hsF9Chr8R1diBZ*x~ZdwP`D3>;YOmd}rF(pdVl(Dfj?Dm3ho2>TDNni}BpcRmw2%x0UE*+$QL$9Qqy1$6w=|mtnjt!<kubrlPV9U*snBQco|7NWJlXJV<aAE)LUm-2<0L`SkLQ&`m2f6nqD0Vjhr;=%1o}*c?YHEbpS(^{al@VA*l(KOi%4GIFG<*Q+Y%IoiR+ZhF(Ni+iPF$k5cRymIgC8AI6pc44QphLbj``VY1%l{-7o>1jVi2rUc&R<|xgDc{4oN_1hL94R6Dv)UE!U?0aio&-T@7)_yM6B~8!>ial1LdyTj5%iuU_D!5LGoK;S29BloxedYRvo%kvds@zz6y<VPY4-(87ISmN#&Zr3@sU(s}u#VT*m+rx!Ch3N=3b4aIdnbyD-4gYv32qr=aMzm5K%w9=ccSt;D_$36iVbODDF=$dQFGe)l#E`9IBdnp0C{mYLh44<!Z^Awehim8+f>m+^eTrCz$RL}CgQasy$=NxuPgA)kPAJuSF8(X+LI9W@;r>g{0@CLRU${xbBTYdBNx|WH3j|u&EN|4xsJ|)`py%0mlgKz-*Y-JMsv?|sNBwz1H_~ZfC)cbn2^-ao6^<;p8dET2UV$rNlxH9{8<UQ)&uizTe@U$0^U7Cf>NtBxhx`G}fig!gmJtDrRk&j63P#<QZZ1y`kN;7aH&D*6Z#l;3|4=QoRq2MtSk&y~8KszJ<3()&o8>`-|{D-vu*9JHOI#+kk6dA<Uo4dHFp<4SCfi4RIlc2;<SQs1o)fe95ku~{xTA9+qerX7Jdzb|l1Gh?`mcsFYz!Wo&`+g80={UskgCKz-kQXfuD#p3T16wkW6($&R0!oRO@5Hu5-v1J=)6Dv-4iy&HGL(G25Zl=DiYMW2l~*0?;G23S00NrNCTXn0I~*18&yDa}?KB$;cC86~og3jHUe7M6Rpo5;D{jVUj0{?+y0>bowuvq^r10=MvGE%`ED%bbm0K{T(bZ!Kd%1ISNoYzs)2Ax9<Ghf`7L-U^aWD{ig+`1L^J&&dhc02DvI9i+CYhh8x`mZSoSFnx4S>KkeTWr4ebHp2k@TW4FYA_y0i|iQolm4;TI(<zpR|OH2;~DUj7L{ZVrBgSLtdc3g8z1d7ist~r>rZ9ei(G<y;~VA%@W#x5)2lO+dzv(KQ=U3j!KLkH4{>QYa`cBUMMDU0T0a##q7T-M2yLHc|#<KbQl}qOjLIz;h&ENq8PB}Uhas7s5W9|Jwllf5NCnY+Fz6169prV0<|hakNz#m^9%*ywm1ukqPt;SvTyZNsz@@}RgJxls+&$O9zeT+?J2oXlT3hn5>Amw=)G(1vzzYOW21vd_>GHlFpXRFL{Y3rvx|Q$%P1%X3i)eH)nYScxr>sGc%>j}e1+X@WGrSaf_KY<5ImK<#fc=eI)2FBkX47l3KGCWPDyoAZ-lJU%#FbAmB@!N6BoJ_q1ru$oJRk11h#N!e~Z@*$NR{=`UY`X>mY+_X15OL@<9XSgk~H8kxJqz;)_6a!&lVIA-5+THyAb|3JBZ$PzzY~OGKKaX`p5-D49r8nCr@I6PpMS2CA4T2>P6`4S#AVh-8pcPz_NohX}H$q~=Z8#7i&<9gbBR_yLdK-Cz+ilibTLyEr8`CF=5JLTHvHcBFQoXULQE)v)^rsn44E2RtH876CWigkQUf(@Fp;kREsj6M}HJbwb|V?erf!A?XqCJ-y;Fzg`^hgx{6LhSd!HWtbiVAwj&Sd(s()@!xY#Jn(uiDz_WtN^nsl;p1-wf|gbTK(90MsA`xe#uXE-sj0=e)COQz`+g_O?S<tJxf7PWzYs0C?09mSZ8nuyN)6B0oc_X>%DIBtwJ*TJT*&-6x88VD`3_FGzD5Ssu#l}Fp8%Pwpw<`dD!_x98CYko;Vl4Le_3Am!-;U=U8}C?gE3uTcF<Z_JkI(q>>Mwt+vyIF)~O_}+&(c`IJ>xQpzEpbh0grB^NEkp%FBq3v?41EHl+a*IYy0#!Ge+G$!#wV&-g=}-AS1o8-;X+O2O^%;2Kb}9U^Tz5WizZzM=^NL%jGC0r@Ok-~g$4ksHtGdQ&r+$rm1zy1=~H`t2#!*_Yd1f+SlZf(k@!z_|VGG_jnvue%O}KPb}6q=S9FW;aR&DGV&w#pOKj($6IizSxUWLs7RviA<q6d*SDdeHj%?Fx!v*g?XO0fAlf97R{qgcGXDORe<fl3kGlAR#!{{Ct<h|l!S<dTtSz>>Yk*V5f?z|_JTzS$>a1<qK4B%-=t5);a(zBjrd_Q<TW*YhgXbRbMl?to~+ePc(u)Au1pk3Bmh}K8}}Xqp`cre`cYiE2Em^nAGhb1mA6htBN0uqxzmE2vbom^X{t5}528JKbLYmvM{$fNawBkO=(Ah}?B&8OVC@)K#g4!>1{DjsI1gP)O4haTl!C+vIVV=X8A+1PySyt4-!B%KH(N|kEMF@WJeWw^o8p*M&LlX}kSg2&_JdtJ0M=`exm;x{Xn>+tK=J`nU9NjtQgMQ`T_V~;Y8tjDkHOjA>^7D~uOs($)v^I{+CbAo%4>z+@>X;gr+L03i{&^!gpx>w1)0lgbuPd73XOBHpK5JY$a3!&ci_L?<WL+#5W7Uo4S+(f&PN(GF@lbx?v}u^*!T@jc%B6QX?bS#?05<B(39cdjU_2IW*0KN>*HS`sidqAQhQTeE)-;Xu^Kg4D4^7<nGx<9&x{PUoB^~N7lRYoy2Le&az535g~<RDy_-=`<ePy)y%`=)k9pCbO=sE_<Yz*Lzg|gML|(Z@>a(5&Pi%wsV!CVm;ApzTTALigp+6S30jl^NCpo=DYE8_SQu{azc*kQa=-B;Zi0ElBem10TI7eW-CmH(+SPpDKajcn;ByEAlmA-gg`zTzLCGag%T3bE|v9<@g6<0A{D$saMdht_r!cUp005}J>U%GZN=;_eOP`-klm1gV&b%;bCkNM(R)2bpw?c5=28M7sy#J6{4Wlf+Q%I}71pueVZHcv%5Oy!VDG2~;`5swT)J|f;*T!Kikz;S~C>P%V#6nc-wPYWs#qXlyLBeQk<zt04_7zJkHT|M6sL_v%^+qq$etK+DD4_A^-&Po*6Qs8zBz9L<)SIde!od$qSD&>lZZLoZ!D+tp8cYWr|Qb#)*o;fZ!SW&d4Owd&6x8{RbM1_~e@=iti@44B3B-jzbY6LrnDI{;<v*ABc$b{;_Wbwh*N^EJn3Yv_$REbXogcp@W07T+%e=M$<WM387#cUvvvG1i&uZNNmZY?~Hs7=Q{?r<}$rWS)r3d6EO$*pvMef<ew14X|q3(#YcS>bOzWqmplFaaPxlyv52<n6DI#GGFZvl-mt5T*;X;LnRJQq~Lye~W7!9_0e?p>=)0yy-zQ1=H2KQH7a%Zk^$Qai=(XTzv3NfDH!%*DlX8C%~OR0k0gfB~F8IBp3w~xu)2OrXLBy#*9?<6wHTHtgxeD@iYX>5jvgINQS6RoOE0;h+s&zaF3_GXTx%jJ4ueU^&RZJ3i=`&Qd!J9jO@Oxh?tU(Dd#uOy@v)W(zAZZ=Vjc*7smfFtJrMD-qWo09OxOd-qQebHXD%fpZh+z&aK)kg33n=6%A1NT6LnsIJUl#8^`zE<H@f$stEU?U#)ov9x%_@4Q6@4T&nHDJ$NLkqxHV!ZwTUi%Q5q^g&<20y<Wy{Q1T>;qgcgpDzE({lNm^oBfo(rIMAbloS<RSCR)bk{QUZrlrZu54hM|VqnjT}^(%vLbLO9#y|UOdn=%(+7FP{&x_5Z0QN^!QmxFR<DJ3YbYN+o9N+`(+@YyrFBrw-&O#w)g6JikDe-V*oT!zU$Aj@{B|1Wx-1j(x2i1v4Wnk1urs5w>&UiP9L1Afk%39%qUH&&T|Pnu5u0PR70VPMn$(>5+0V`)B0KF1B_4;E>0)SqvMnIN%z<{KPy?h5Au07g?lV%$fX?;4z;Lcb%(SDg^8fZfQIasY@|ha;Eisj(B(gH`^QcBz+zTMe4pn%PjT*Ta@#pUhJdFpfOk3ZeJ27>i1#^Fd++S4qb!NQk^SiJAr4et?YY{IHt1-)2UdYd_PyWssSe;O-=xh&v{)45Tp`w!sj)016A*F>Lw3t5R5}YrLQfr1-DH4RfB=b1JOPkSjogD0Pqd4K^VQW9A7}qOK+bD;XkK(835$-BhMt2m!D%+~3%q_%o067abym01%Bz%M@-GPKjN|T5}wm{*!pSdMMcclZzrAGA#BG%SrRx!6x&XBs%~5SkKK)^)iF{!nF0q0v9vDku7s=7%xr}S3D(#MQl_-33UI*8%weSRY!j1h9C>Zflj80xt5|)mnwUmv0O0x;7BK~MtZ^1R(9X!B0W-(>-l}el4E&oX5hsRWXR*RE6L@%@MB^*CAp<fGeG3ahdv&u>=a;54fjhu(ot+K9V(K)Ttx#f6QW?_z7Q0(-O~Q6*_x!~;4E=kAMo0m8J)LGoUYy^_Da|*L9dieK`J~9v37*7fa01<3VLpjlz~Z>g<R~sa0eTE;Q)qbeEtyA*xJYQMn~L95q712IEl;&=i_^ri9Z4Fja=_h9LbZ4;L+`ZQD|klVjN|03BA*(<kUrPYBV>flv`Hn9S55&M1j_(8ie3~@`*o*o|J5%yZzR0X#pTI`fON=dv?oS-myoyc15Y=vVUoiPNc0BxB?qG#2i8NwnvmxnuBr%x6TgjOpV5&zEUcEKBE?P;9LGpFnrGDPnw`1mAB9lCA%!+09GkFsEQ`bT-Mvb5S>!xDf`@ep_K2;r_o8>n3+ENuz}+jwqKEg$!Bti^yEjsi~t}xuKBQ&85VzMeDj~D+;?~E+JOL#f%E{_4d2|5A+s1w2>w}A03P5u#?>6t<!P<#Wxh|0vu2QC1wY@K1cmH1<1?GG)-i{*6)*Y=AH_nlE~-HHCGRxH?9_KwPgmy5{DANW{^%lpynY)pdI%A;=2v(XTQkyFmCMPGc+&J6{T_+XF<9rvumm1r*qs<C0eoir;$VHNxJSevM^m{!$OL5rG9YUHAfK@1xz<^fBx~pb=K(-tIq7Ivyp*;CXH$wSjv~Z3I4q+~0u^7EiItcxwxm~E*ysv6@Lvz726C7f^9HKfni(T*^WdAhtE8`=YN>xEt5YjllFD=?%C1{2J&jcdzyiCIj#Nm`3IQri`R?$omlI{}FcEp^=o`dHLT|S6MhsmpjX=GcdE^A!%Ip@(<YOec)Q_U@0$di6w<dfz+Xs2!$PI7`mN1GBOo82`jTBMEFa7m_mVraXwIlfn5^VoqclA;al9<E%50+=7r&wK}&Vf)D9&L^*CE2aQBsu}h<@Ct-JAtZj-2XU@Wi2?fMi?AfI*_NgC|$09*t{{MX$Ek`#}0h#JQdfubwYHC>d=Yh%^Q7cv=N#>J>`N=0c5)KDK8<?k`%1=fG8iJ69H`X7EBR*AQ{h!bF40dAQ8PrDE07#Rb(xABh+j3!tsme`{W;ruYnYf;Mea1$bNO9);nwSC`oJ#G-OV6(6=Tds>qwL;G63Q2G6qQi4?+nMIf=4@r42S^{9k`NJ73;N|R4z@Zv?Bwo7LH<VRqlS^CeMF(SOjMtf46Qo)H&vT^d|rDcfrTMM{b0uDuj{3V(f*-j2e6C0a8yF!zmx5RUYZpWKBD{hMn9<5N8YQQ-%C_(=ZXMS&6#UCP69!jheVbD@*3k5}ufww&5bl5V7wd55E;T8672_W690u2BSO%4fqjj!hy<tC*9(Qy@)bW1V?N5U~9wQXX+!0o$Rx=K-FpEpQD1=MEL?D-Y5ql)dwHC5|)n1S67@9_&DrlZFBN+HS$y-OY7)S97AVf+r0+^JK@AmmBjPfG#eP#J9YII*Yb+ts=nO*#t#n8|o<FNy7PI*i<F6UJ8+smSy@juW2q`>k0Fz8iR_OpUP$#)2BwJceAn85ayJE9gJT3SP*0l9v!ca>;iJS#G4+HU;ej^{4UO1iCHimS@)VTu{(lGdV(e*oDk5$muh!*DFbl$QpCx@<G~VJt-M>&0w@u!@#f{x6xt!b7lM$I$cW%2@7!_ft2)~1F;?Fz7uakDMy`%Q~~f%k0$K^;5=^eK$M+E64V9DT|l}D;DCG-le?Vj=jaX6=%Oi)-wPrw{~Fr__~+p*I6QzF(t@jH^o1epQG+}6gX9tZX-w?KIZqkcpsIE?^1ZHWzXuy^W+R`myM?5FU}&R>7;X10CLGyTH{ER9Tfh$iztZ2R;=hhIq3aX<9|ZIjllXXeCxV7idQP4=q(&faD4XdSP#81_Bb8(B>)T1R2IlS{jVgW*+*z_MlDCI_Cl0VY**9^*Ua1eGy#8c67nYRbL-hv_js7_><J!PO0~*T?A^x{BSFOc#C?y;@pB*Q;40BX%^vehcO5#wwqVu@1!-LdUO<~j!c41h6aX`9YXr<)P9<ls<6cL4+yV(mxc@!aT1|gwpec$m)O&R_d0f))~5Z6;sf|_ou@{mbUyg~DM3t7C71OZxPm!@@7Pb2L+y=F$(*;hEaTl*#I4|U%hXK9}*cD{RqgPdYQeD9m&S@q|%#<N0-gU0jb+2Wo})U@`OI6^z&e?Z=F&m!K?X?`8ZK_&F=0i7cWo2;@&hCBoK=9|Dv>_5DzVZe?!e*zSuR9wpWL&sd(aOU^lB|bR%w1bayF0)y70|@)Zp;i^WrCyA>4+Fy!ur5j(C~0Vm76hr}-Nejq1!F08rZz2?KA%ey8yLr1Wg91h+=g#|7-G57d+))e+*&it!eNrjHCD#n8f+$PqMD2&sW;K<^{a@n(`#5Ed8eiGi{TadK<Ngx4lN+%vxGNHSwLsXwLnH)9k|1s*z1?|?d#Hc_KoV|rkYS35#OR5G%CJTm13$Q+t$+}fq!kle8tI?timt@<a3;O1~i?S4@r+)hjXg<aPOgM#w4`a9_}J72<YQyTS;e)vN+668(WLzsXDSq{LXmEeLbvmEeaaG6S${in@i09Im;!#HN9cN@F@~<2vkS~Bg4vYDLAq@QV>uSOTzRA72r<xrR9NpXK9AzrHhyqoDDi2T-`g~Y0aWq*%&8tN{Pq;wR~LEuuTRyz}r0YhlA6@z_@JN^5Rl<wsVxp4D}dSXyZZ}(jY~!wdEgnjBxIMOdyhK2n=K7Ols`GBn^>;$X_i_<R~|#U_x&AGIiXTp!P4K_BDvP0VTeJG2j!31`5NJ7_vBBWK*efrfjCZFyi?nMFMd<>&pwgGbRzXhY@!$kVqWjvk_wm%0C5?MDIWwD8D<>E$4xCtHKU8^F&np4B1oP%8oxKMEtoHi@$_{=GlN$L04Q{ABTa2pr|UsJj_s8N?<3<r?Ep(@?9$wxGNPWANu3E1`ir)@qrsE*e5C|L<z=Kzs&INZPjCfyVz&976D0k^`AhMiGgJ=-eytdvEFnnHfa#B2pyNgzdNQ#nxNY-zhq_D^ZuNlK;Tk@lo)KN75BJgk;A9f=-643K5eJS){UDEuZ)%NvVh-9U0)Fg)cSNN62`MGZMjAZXV#Vx^w_KJZuo!_?lJr1i1$TT2!VvkEocE&zU}}*_2B)DKQ#NIi%181sN7Tx8xaF*;q&Lyeb!pJh*gPSz$&k5&4QG`3?etpaY7doaMI&HoMET#F}HyPuFMitA@LK7*NRUAkWh2Lr&!3tPtYw7z+weFG290#ikUAvO+cSlbl5T$)MpQ?j}b`50eTcRo3u?5dB;0IsB2115;8c~dB2TX6B$s@1%vw_;CrDN2J(w0&<8|glqA+29Alvz!40yIG-XS{T&ut$iN(cFvLykPBt-e%r3MjLKtXc>!{WBa#H{UWAZAHptm?Eue)Dv>n6iIuks>Yt8I;xl=GAMC%6{A%->)?Arzlcg?%{M;(Rt&<K0stQqiJ;?BWHxnt<Vm|k{y-+n7A`(Wytl_j!}Wd%EAruf@Mq{qG`UZn3R}K`QemV6apAHIN;gZYphHQBrFiMDym2`aA!ImkjZi5i}fT}iB+Q71VUf}VyqnqA9|Dy7tacgaIJyQWiBrUTo&ev`o@c6u%?jmFZA2zw&y0Q_$N9lS%z+no0u?0g-#w<v-kiUZe=VYNA+5qjGBP!S)PZ0?nL$tK8+W0rm5k06H9(_9xC|wvTRG(V0vu(1NJGC)tiFrFVr7DHsQkNE{U#^^fO3rj53IWp+?kGuRkunA7qja7P@|&buZmnbM6JZKO0X|##o_4@iC|dMZ*J?kz6$i%{Z^;AWI`@z`&w7<h7L5UL;gP1n^G;FjKoWnnU^eQ0&cA7kr>=ArXY}(SsMStl(<(W%s~o8lY_5c+g<G%#v>@fO<VcIt?{oxb9#ag}?teGzm-tcvg@=;7u~11U!)!*6^N<l1QsOf@B^$-$DnM$zZ6K1#am5|7Hlh|BxU)tb<Y_#BLE&-W~;%r3AhwHi~>mF$sWdfj8)6n+{S6H!Qg3eoLwH$~`KlBa3Vv$oMkpDndptJF4WIoPSZdlXOJpH{zFN(-@9o5jvE!y|nwK4OcAq8N#glHqks#IXe!Ba{IMq_$2UVATIfS0%zGeM||Fzd8v++yv5$J^H$dfur7A9tCEbPB4cnp!c>jlv6XdLG=7dDe~fC@mHbA^{m!Zlda+#>AA9(+GpElmmUp6ckux$^BIgjn0fJXRP%SE9XJ)bQYuKCTmd79+Q;h%V>v|+wNI>Bq=d<_z`M=|4b_xvRgzsF3q~nwpiee4{ooXU);7I+^W0)Fzh5jWoVtHYGzGB(eQP$m$;GFQ!ovh}u&#O6jL7$-Jz+ZEQ@a?ntb@)^U(>_-(*7cg?1fNZ+hRR1i`%8&_dz9`H-WtqE>5^%We0*XyC)k6`2@g5fXEFE^07wKso>CAmv>e$M;v{Jke(>931Qd|blTz`SPxJ~QXoBfVL9!cffB@KYn1lILw_pTNbVFPy{}edQjYdMAF+;1wj)rG&S9^2}kJ!vjWI7|}qxiY`#Z7~Ud_uzDFenGaNq=#n=vjO5j29=z?w4=@c5;MBww#f?mF$B)LNTq<48A;%?|4wADyUg+{>PG~^L;>u;0NaB5)=mmpLJEsdM689qm%BZ?)S)yH^LRZsVvv|2aU;@VDq7ogHU*QkPIafj4W|4hElc@ky_&PgHSB2A!<-sl1y+3nW@ePJ7Z`Iqg#qS@jFS;-zK#NEd^aGzRO)CvSGT9AP02B2lEjg*qOr_IIIxagAjyPGFJlkHAI<HeN{v_t>l1lad>dCvs&3-$8O+I3SWKA#8w;QdAK>&Hx}=s$--FeiITDjDU-$>av?8mR9A0Tp`!=Yw2pZ+Z2|xk#Q@jNbs3ITo0@&D@0H%RF2=B^ZDg;7jn!5Nzv)4E__(Rt3RTrf(ITBknBbw<>SwAQ0m==$%LShEJ|Y=UJc}nV26*dfbpRba@05$NM~?0S_%GJl_Ni`P2-aXTz{}^Cd=#jpCezhL!gPM~J?qzCI&Q6gcsVFw<u1sofcct>He8b8S+y8w?mS=b7~}}(IEoF30Y2}IovP!oYW^G&RQd>@UgA1w-}Xp(TOIEcjci{e(-hao`~GkJv7*K_<;zyCDDmJ{P%4DG>R<}=3jS#i2-XlUY>JMf<4Pdi<sw29ZC5fE!Sz|8Fi-|Dg!~Hi5Jt{;gb|t<bJNPKB5kX0t9N2AVnYh0M>ItUrjnGft~xs#5qG+LrWH|@z-d{au77s&9KtJ++OC>h5XH&#Sf#`atB|hlP7M!MDLvteVb2a7+0p?)7LF55>+9X5kW`%BKv3Ff#*}{Oo+uwGKOkjyf<WF$d}SoEcpk+Y%<cqzZtQ;qr5S>NsYqj)wMS^KFym)7VvJ1;Z>gTqx#$m^U1*>mp{iyQ%YzUk6F>ons?Qq_-SiwrR!bDCVhrx||MOADvpf;Xv*3ZtNw`s(+Uq!RO{NWPB2}gGV-6Il#>tX)7UJJT*w8>&!xS9}J#NLP>zhf)Bx3r2m&rgvEZP+C<hR^TF0!p_lr1RRMfE|2n>c^vf84to3Vb$rR>U|M1;xrWB$FF@%xmSxR91u`G>>`IyA}1bEld}%Q#!@GtBD&UW^#UkMx5zs*wBR+=>#rjs%H^za&)r^kI$POY(huDI-77Tp<_)grff*!`bk*yI>^Y8w5CCpe?xdS`TRh4AQ&T6o6fR^L4S#iHnvj+TR{!U_F+jlf&Y?Cjh(G$!6PxseC(Eh2;t()j8=h@9Ar@gyg@cwy;*{QoK$<mzH(j@K-)7GJ+DSer&%0v`t~{}vXk|F5Q+<q#(>MPsubZ==WUUJ7g79^39d5DGxHodId2VhzeKcYW<mxSeJ@)9L<ZIIR(8Y&ey|Oj964k%8KPeCD$r1nBPMQK6^Mkm!aX0WEYGd^zavR{L&~8D3t6bASP^7J+I;xUno-HgOhV<XYN;#pSty|e4Wdz09r5fPIs?tCsB#sSfxkD_g667u3ejF7xY3mS&G=C3Qh*NGoH24&LwP|;{v_rD%KJO9k`G`eaWWv^0$>0(puYpDkSqil1JMUCm4o<EfsJn^c*OH6_~H!GmdX}+wqyhB$K>UYp=hm<O$0&57m{D^Uvp7)oOan>7W$Y;0TAH-=d0e+P>UfIulQ5w59P=_`=mybf*>BI_Zwq3ms}rk48edDgMfCXU_TK9cX;*@)U)!c{*bF7-+KK?4oG2$Rv)~DF^%zZD$wI|NEoYUPD)FC4k}H=+-7l1E!|C?8XQF5%sfCz3Q|x}g)+e8n?3MretG+vrS&U4Gw_k#|IPx?U*9FQk=em5)!W*h#KScfZTpNj<#z(}1z=Eq+3lHma$Of0sZu|wr=BA^HMnmT{1D})8Sw-jB;7sn{_6*efwZ8tR`Vn56)ovBlCJh)Z#c@Su>FCaupCE-0H*2U1WzoH__6EO_kd9GV~wTGOYJ4PH$;K+_Jx6O$g7bggbMuiEY^O=^&%#WWezwCw4`!MbdZ;o&Oy_41kqeL4m9uWj4IOjbEpDmX1^^ZsYK%rG?Bu-W65CuSkl;q_Qv+6@^(gCN=oJJ@;X3(gJa5inBPT|qv1%ZbMiDI7lTkWBw;MK93`cPU95p;8uqq)Y!<{)*U5I1j&FxM_p({?>vSF}5KYj_vl(1y3IK9dnB`d&=0p3Xm?J`i7kAQqQy6IR41!|MIlS->ijqC=RN32CG!EtP>6uuQqJ}(4gg0CP(~DF&Ad29G1gBfZC*aw=VKFapzChp+kL01-Iv2TJD+AuuY7nmtfKhJa)fC0@cSXO@syljuHi5?5RL{3KQiN=e*j1><`vHo**PI-_|1kZp68nEa4MO9@>HFY(H*gSXSe{kl_tZ|HRqS=);YobsBd3N{0M`{|SK*!wX6R<F0+O;t@S}>(Y>u)`zs$<o_wr@K&+31QCbhd6RJ;!cJ)4ye#3Yi{!~VQZDK<Wh$&^>)uvR&W04iu2$d@2>!<wfq4tz8M#=UFh;2^ik5~fP6;S=J&5z3&@vIKpbndbqR>0%&$rShq;)3(?1p9^V;$e)<Cs3U@RDma_4b;ChOy%ANhD{sV9jr4^xYthEqCOKGBIZV|vY7|HVf2|QnI$M10%!(wnL8t-MXC`lv@oGb{`8KVUik&tMB&x<(R7-8boEjyMy`hlF7d>=+MKdKLHxeIky9?ktWS1~*h9}}P@)5#J#MNDpd^L7pCou<@#8!ozG6F3WL2lbNMeRX0&Mhi#XFL3mND$>Ahn25R6M8u;1W_VD8gYy_HB8Q-Q7qeY(WuiV5W?an2lBf-wUm9))x^0d6sG|!=|v)E&4&AQFj6!2Cv(V04k|!c4(-<b^ZIGq#S!d@W|M^t%%oqncJktg?RXG!m^jHm1B{C)uu7`_HcfL@$)+j{IWq%$l77sUGc&lShll+ie^7g%R@k*31<Cq2{Z+8A0sVzA7&pJN!J>tg!)~#S;~DD}pn!9y2~cP`1`^yFN^?Kd@+T7LV|tuNEhy~r-9h>ex4%1~jwu727nw|kkQ63}=}X6USJT4}Z*#3>P3PZ`i0@|uGmjZt$E9GaKAg7T8&hLq;1SoyVME}6ny(lq+AV0tGh*4)AZ5U&)AX1xWON1K87$Sn&TNUyv;-Vh7Uy2=Y}q&J?t>;Xnc`cfGUfiA6dS$Ull5r~ae_T0eD)E82UJ&POR}xyVeOUU0rEdM%9d<Jj%F<s>aE6s&k0Y=6-y`?lzz3EjCLz`s|={5Vwqi0<yljKRDx<3s&rlPL_1fiks1XjU1s|e*zV_yPjC~?C2!0|ioO%aItJq%f1&J9%WA+I($K4@<Qln7w*|cT_Rk;eQxWbm`*vWnS=qxS%Ib7cJY2j48OLUyzcDYwVRNf=ehy9|rPLbg=_!qra8$Ee6W5w{>-+$Vu*BUK-deEM?+=6X#QINDJDQ|4%<90BB~;6Eunrko@IJ+=FVFzpUqK7<F&l$amc=JSC(0&Exb(1YSv8cCE2}`8l!UnZ16bfA)Nm^cj4a3t;_^to|Btl!s6zkvMik0-QvGG(Opn{)BD?+-@8EsnfVE`>-Z4G%xY7?NZ+KJ(apckv5od5E-dtWYhj69-ifxA@*Vb!6CCy1bpowsg0TiVCnCJYm`RQK@-7xTQd9Y8bjV<J$41d32`s&M@bcbe{LK9!txYSyUg{2|BogOvFk(`qA-PIQZc6k}(L%4>w{jZ{Jqatl{vEXQ=-AVldvt&vhC@F{x)LvtPt+2=iiGlPa-GF{Cd^(o6ZAf|Vt-$||E_w&vxNYaba2t~3r)kYDIzx-O<L|w(gi{m<%yrfk2ByJC7c+dI81Hwl8D0aWr7ZH4{nSH%<Om(d!R}K@VdTi^AbD*PjQ{uqVBY6R884hgc!I;v$o7%~<wr~HF=a@1xb>qm%ox%aV=`uVygs<<;?flee2khfuk3Yr3ZTbYxVTJ!Uo8xJYG8S5(oKCGFHEWg9V&<(%-`9|8$k4UuvI}K@`)LJ&|$nCUqqir7wpvUhs|gl=XWGEo{HbnAep6;C~CHyy0tny0$!dUES!`@oQfynpW4)!>WZ7W5@)b?_MH_eAdx|!D>11S%LVXwyk4CXk4SUP)es1g@FRm>@0p?LH$;oqR}selyknjsHlDZtnBgj&*p%7fv(piF9bziSR;zD<wvsYgG0+4SRyq-dv^rU@s}+KE46H9X(wuQm+~i)?nKO}>-;J3D__tAz*OCU8&Ow*CK0;M!`!ZIoSJQo{P@k-_#>y2^SFU<mVIT;EGJJGEC!r#j_3{gVOt#cf{dEL8ake@h%c?GP+~^UqR^^<!bS9Vr-IP+^RWQ@C)7+T0Bx<vh41S+`$I@^HWyC&M@14R6mB8ln&>aq=WlCFl_Wls{V)EepkF>pfJ}8%wW3mlOr~fAeYeMwkPRrAh$cP)itEYHI@*W#0z9IpWUji5uODFNC;%mv+69sTU6K7<;y14ilk-I<KxzP=_o@DC?g^<R5hVR_^!vj)K!3WF<W;$Ua>ZYQ%@ORzN<gKxCpz=Jok_31?2L^y_t_sqG2*SJo7IFR?3N4so?!&3PaD||6Qe+r`NWSEum|dJfK4dVah*D!VP|ydB@Xetl{N7*>cbnZ4ASbg!%(QR}>v28g0gyB*mC7(@Z)B>NhNFDRx>0Pkc?*b)GbXT`ZbYizoWFv>-dhSlw7lf5hiaEcB)>Rv;&D5WNTlQKCI7<Xy#m(EYgZlML1OPinWPo&TYSu1aA37E?ctd+&+zMYl#_Bs^_-4kKL>lGz|bHtAofYBAF8^iN^gsCSPiKag6m06ga_U?9S=!$o*KJ*(Cbt#r8&-?D$S+!8;`FuwM-&UsP49H0*|7D$ge~{5}JkT2K9p`Z>0r^k*f_i9+p;cSk^+ExkGX`#cwP%I^W<7usdt=A<B}%#ysCbZ3Xs4S0N_nq47HBcgWM=9rooq8>kWl(&p0fy*Z4&RSTa8ma@*se3BrOdH33)=>?lhGeF^enG6w@)q+sdvyjr!Pr;s{<g!?cKuQgcJ~7$0tW}m2F&3V2^Tml@8a^&_X8n@r)~0oo90`v7CAY96#5_rS_)xG-5Jpvw^9vG`g?jQ0wL@zBSXh3P(6>*!^t|sRnNWy&2_h8a7qVv0(>X2BBtsmz&L*l(L#6e?eXB*hvL=0^iAoj%zE4Z08cWM$1WpHiVzp^-@JPxvOW#vCKrA`&kZ%#_zP?cwY-RoPE?k?PLY$YPel5W*p}<InuL_pZeNX74+WmwxEOOI*jy9Tp%Go}p-zkJuyMYqSFhEmL$<72GtW{}KE<*KmLiANjEC(A5KEgpfon){HtVLC1iFK6E8!rH@A8%1_4>!=>bI}C|LrNAoHEcsehvd^O&FOwI%A-RN;AMm(RkCBGz6J@)HqN2P1ipzG5U}eEpi^G`-N7cAqh6mm!m|sE-I08>5rY{U!y5-9xt@|8S*~eBFNDS-x!z<l533^HHJtQS^bmn+Pg7J}8oS||7@8^DohKGPkMO0!RsOGvXMdnvJ_diw<Z=BPIPeADt-0d{l1gm^>#rbZj$yzp%G|p)q7|8_Njb1?Gb}#6bd3AxO5@);8vtdOCs;fUzt9-;sV&ZMb*D2SrKeBEAZLgS?e8h{Ls}RJ7fs%DiuW85k&#wuAq!W`T???caDvd<F#$DRsEgM%7y_%snyJ0yr}q;?fb2vXQRag?gF)Ai?FqWLq>$OsK43>wkMac16k2>B9@#pkL?(q@Rms{N?aIU=J!$`=#>;*iK;nOq#FmDd&xldBFHfj;i}6^FX`{amOD|umLY#}Uqi^KYhs(wc8lTH)n&PYWE}(qbqK3(o>6p3Fgud?i8rtL4qUM1PyZ8bA6Xh&F=l?GSQg^UGSQA>H*J&WpVD$184k@b%@D=8lwu)Dh7>Q44zlails9tzO=0&NsrF5#~7WLgoU9cTSE@onhBpT~?8@$ZLHU#E!Qc`2!SdZ*7#FXe!9{K^R*k}Pa$xbHh3N>DA>Baf0iCy93Fl%L27q`Aq=A5*yognXboZ`{`myBHWu%y`&h1}`3YRt-ar>is1+7Ahc<{Omp>KiqsRHr}ZU~393d0IPbNH%PVSe|-n>f%da=C`C2>Z89-#O?{=7%V)z0U2(m7VV5MkF(vbH(QH)mXSy428yu&ELee>$!ZgeF+=CopfG0ChD#&<{ScX~?xx))yyiE57pX^$ke7@s^!EjSI=j_TCzhlOgf-kn3D=6_jtk)u1{YxS^BV<bX2YUTOo9&#K7=F%`^v0i%-R4Zm;u|Y^Wel>%cjSjs3TCu*(fYS(4p<aKCC)fw?^yEdPnXg{c`6S;kS$BxAK>Zs$a6beGHbBcbDJ{SlNp>&NOZhaa2b=W6j<t!nqTEqQ>Gt^+VffE<8AQ^oz#d+<DT^d#6xt9yD@M4@~Lu4Ex;CAp9?$L|V<dkf*R{;q80^e3GF7p-TemfJ!&tXdpf#!8h&`ut$+yMav=W-jX@%Q5f7`^|nj}YKh?9&|BR#!(dzixy2;bMt9>vnD@dS3f%0isZ818H;B~TrzSFs=(4O6x?0w+z_PAfke7_b=VO6_+b_i(t^a9!Ry*4{vZOC_yfzb8(f+u<iYwQx-aPxu_QWHWgsL5}cUkuL=d=-W-6wKx@X+xYeKE%*7-Gxm)f{`9u2Y^AnPN*hTp7?AH@mf2W3uShcIR}hs4jtDv7>7#g;%!)DTbNBT<RVy`=D%v*OxGhzV3J%{|)2VklBpHs)^Z>qx4VwiatM*qO|wPmHLW@{PqeW;v15VFm#}iCD-COmaO|StR#cVJKDoZ#>(J|B39Ue`0tey{%j{UpBUpHr~Ij^QQ<sNHGf`Dx6zjB)?!%6_vqagKbos-TI36RjMQ$Y$gG$l=&Vm1@qdbbWwVwZth5ear;5lrJlo?n>-qkaidjngND$L{vT@Y7d7o91He`jOkfbw342IL;%K1ZgsJU<G3`OZR?M1btkN{~R2{tlvArtFL!y^GUqj;)()@Dj&dI)^@UD)x%fWeAEiJqFF5GEQ>Xd1{mg|oeILy898`Z+3E7+^vaPh}l1K^(1y^;&IFKWQTJ6G!S*W&U^4Q2c|O&FChozvk|M;RyC6SG*|YF&CsLVu6^E57r_-avZVYuv+XBCIJy1dyM_V9Slr_Z(7lVd24Xfgsmp?se0*R<->SzzKG1Vjbc)e#G`Iuh_fKvO5ZHBA%8b71PzctI4x{;UaWJB2Ju!TIyg^&FJEU|l+Fl;fQBVFFlGQ`LrStpJERgqKw4#zIv??Km(~T4ZeB9=KVpO?EiO}P<~zzkJPQ$y_WBN>ci%QFdI}3(jOMC-ofcmi&2R@)&$^_!Oz;sN;#soPuKURix%y$MXxhF6^_~O;!c`;^g@Vb?gpyxu;ioJ%mU%pk3_CCQn@3F-scun(Lx?HZs_($z`WXX2j|#s<E?7<6z!uLAh6VpnC<c8CO@GjP7^{+im}j;R*=qn=7(yBeZh?p`FrQU4Pyn1aW~ZR!KXz4vKy}6(d$>%>jr4~Q3v^>JdP!eV^akO(^D0!@g5=MD4zdCN(J@XzqW`<X_MKVetrT0#07<g)A-itZ<yvpWRfHe3#XxNdI=hd}*3Ibq$M<WDz8zgZSreS%NtOMDAdNgTEnvY}AJ25Hr?#E}6<oz4mmq41fH1c4ta>!rWr1a%jUmA<UlCguEb9$m&Vqgx3z}`>_&hyyzAG|}i`VcE%J}vfzWCM;g1KTbx9WSu?_o)7p(Shuve&6F$!Kfu4#txvvpC(w7qVDp4iAb|4vL8YM$o1Lj6|gIWTi!7ayd@=5M&{!MoP7J_r3+h^yMN!*RK^g8R+hRT2hbRyDoCs2)6n<Q51bi9I~rROb3!M2@8H-Q672J(%b&r(&3A|F@Wh>!yrx%32nHz_R-3$90X4J$VUZ4O3s5PJtLa3Idh<BncXI^7mf)z!A|?2>%87aGAtFlXwAF)`k0t_b_nDBUp>BEb6s>FoiL;aFp#{AVsc&pUU+NzZ&Y1k|42F;vACGZzi_p%REvsUnP5}~$$UBbs2wVMVE#)RGw<hs6kx*7yud-cSNe`C7ISkxR%3!YRxkscI9i%t*rzFkCzqToS6>0W^JY*-qb~!NH}r_|h^0gw0d!S7!bSrKV(4bNZ{wUIHjpObKt`f<(5J8-1~w6xTYsipT>MrF4e}7nX%@dv;gz^!xn#fS*{->yCG)D1c_YI>R#1+{dsZF%C9p4B(hm}U5PKPa%2H!zU7_~8{3l>+$*-@auYPZ@*(Abm`&oeZ`FByuBpe!CcNBDB)96n7^bj^G+BH^#mt)`sK#uhDJom_<+)iuMDSX1s=RvP9KT!}tb#;Kd5jshS&UPG=RK4@~h#1qdhsizC2-f4Kn=0pKV)k;PpAy1jqQiHHRF`{&S}KV`hD69s_&Rf4FsN@>Ddhw%!F5clAs%J6pc=Vq6VUAX=`0vF3g{lAOC&TgMfl8bJK^ccfhla`3@HtrPFhJz6#kLhyp2^jiigY4HCe)~jmMufQq5F?pcQNnB?#jj4iIplC9p{0+T;J+*}7{Iz$|c3M96r&MKwNUeGT;_;#L*%X6x(txp>xfLJp<S!3YYVJR612+q(xX5y$}8bC~TUa9c?-+7!@^YCJQI)b&EHmE@o(+zV~nyv^-j(Z)X5QjO?kZw_f95%thO#16k3Pp#l}#i%PjVhvhCd39g`a<J14idf|#C3La8&RSN`ksg6CTE}W<Nwp0#Ky)%^hl+*N<Z0*wY>d@%4hRl%BBn01taerIz%_9oIFst}EveCoMaLHq&g4&v?mA!_O0_eziies0JgCd)Ojb>S9x)P9M2H94Z9>Lp&XOuw5AYE@5!a$J8m1Gpc3#iV-+C7J{~0M{TK->4RjlVZcMVCdcT&CdYKUs%hoO#;Hi-ru_xTsS1VPksIwQfu6W4>Bmda?Upl}#NyBR45SB9~OC~h>5uG(-ta^w!UCfOC31-#{F*d0dvx#+{zEsMD3@@*xs>?>h&o$@#{WYp#`AkW0N8uG1epCDKB?)@i9*h204%69JHP*9aa?@yBc2n%c%i3Qkj!=yF88Xiv&naTFyS|a;3;Fjq2ulE5mE0ro0>7Clmaa#qlO}@7hzK^OoaCsoA>`h?B3~R>~r08^UhB%S7Ab=Tugd%?ILk9lS7Q+XAHiLA7KJNp$?uV1$v|tVC%r<X+Ue8t>EeBK=etS#YrEozeg+3sDt@g{|ffYR`zRizi)!*?_EE>=lTbwvEn#HpuF@QIK`l7{G`f<l`0YC3oMaZ^rWH#<1d3)M&B>saW=y1E3jlbu-qLy^VEw{GHg18y~L|;?ai_meVr*B(LE^|$vve+I4xNlKor!S&QS={6d6^(Ks*_qLBi*K)Hx6BVp?32;b>5DG^(v?<HmR11-EZKy9|2{OfGg<y6oCTrw2%*j)+z7`wYRRrb#lDm3(SbOMuY%Um0PJjxT9+#cn4ObC_l+!@DIe0+ZW&WVDNlH6bY3$_?YEx!#b@nQAgYjrEP@4#1YDfi$Rj#5C}F3#g7{g;qKVU3Hi*LR%0tB|h$~)l!Iv^*)3oKW{T0=a=LI~xQU?&(<0VJ&0bwPP<t0A@4py`df%hW<8?#AMHt9~I4o)bn0U;*|jm<M~%;&tFQ>iJsD2SIq?ZO+SX*M$xeI^A5Mfwzra#bUpva_ZOfWxT>g85k$9a~b$?}>9emo0hwA}Kj_uKi2s0FF{UA!4h|x2rN_;B15p<42QHJvbB$qpbkF%7Im{kd%#*ex3Yutp+J@_$QKH&50i@OrGcj<j=^1?vwaHJf<_F#gu8h!mNkj+2mH3#J74OkmrOk+kJIBm?HOg4lIG0M3)@-0Ehbk|A5$PMmOxF{W~%@O~RXOi49NEA=<i_E$g$cPw<z$LOelJlJFs+XqiEq`t<=N+w#}P#|scKRC22?GMO}b3t+V3i`;>G+dW^*&;<nUg^6t)vq0RKGGef-oQsxVi$sS>{27sng9OvpcDQ%f+KRt$O?2SFaaTclPc9)Y!Deky9jFKv4&ibWC{7;KD3Rz;$GT{C=#)1a1m+3v>WcwXH=@pewrEXP19Uw92RwbU^PJ4%iX@^E)M<$}8J}_yOo|m$fSEyJNiSk;3n@PWKmH5=3-2K~EzbRfBos{`J#iEXmG0_U@J`rf%poQ;ttFMBprv85SBQgSTE$&6g*&_1qEilSu5(x%JKQG=cQuDse6jJ5v?aw+)bPBIEAQ4;p`l|gjxzE+O*aLGZ=pfUE?7rXId>SXuXlJ`NAmHtl`xwJ$z%jgFwp|PA9IwA;Soa#1_xDwVT$6Bk}JQ$yMGmkdWEA&h>QO&R`p)Ft5fuUVy+YFiW<S_<cN*G2g`(}<Kg2M(}{{_dLlbY-LuQ>LYtJb$$|idqI#gZRK}R1kX)5?{D#gJ!UH`4eQj}R)P)OfNfwaQ`8cR=G6~2Ta(J0Audb;z!yO-1GA}NZ%leAE%}%T=PC)~Qdx-8QX%{^Ae>0?Td@vo8OW3RH_jedb_*P8z{cQCmwn-2*f-TLI^w*e1GjZR5wR%yl72v~&>Ou+&1U9lQdd}gMs5wm?te&{(XIxDHTkXw&ISe}Kmb)^x3q0`Dy03`!uDS*TFrv3^aR@Tey~-fv+$^^aW|&!vKBhF(6<WdeGp+GuQctk6)zB(ycao@=-dH^Xb>COeobYaVd(>HmbLn8pG<B2ByK@Pzixj5F)NS4iQs+{(Q%RKm6!t~Lxu|A@8P=K&%R9kVJIb)f0C>}oS_+j8FNyBzmR4WZXP92$SB(v8;9~ZSJF^zWSV;tJ2zK^f=P=4Q%wd7dJvqE;WjPKL;<Aau_0As7G&e&VEQ5y@!-Y%OiLL$*UrjD>wjh&Kn+ZkVVhMD3?u*#GfxVZp{Xh!@MOptI_{VY{o_%i}VOHm6dSx}$wET_7{=ey5X#@vz)clwM$fCMX)b~U1?LR=tsAvcZIhe!-!UYcTbPOeK?JAzC>D2L9a_Ic}XJ2i|(?WkwA*+huJP$Wjgcx0Td7~XVfDv0-qETrhHFWYoz(4MEAykBBJOVo|XSIhFZwP>dn4`XgpHBuH*mu=2WJ}Un&*g*7C%TOraRpA62*5JaF3$5jR_q1Ar(0F`cgI0)d-B&Xm)kQM;wd`xe1IcZ%b3|#C1a@!_d-kyU?R&40V-%2(M@(Mo(K+UIuDp`3YP=p$@z>im7dZf#SDHz%58|;IETv#;!rzJ7()rTWQmxxO%R?4y^#B2F606P3(E6L7flOP%+3$i2u+#zb4oV-8kcUm9Rb#D7+;4O?4iRnwZu+$Klmjn9u*;wfgi;YEzL87o%!A3<!TQU<ujc-EGDITB9;F}i)BgXLA1AM(*HS-X(N|rObR-;;fL053+xxJSbcGF08(R|$z&$nI?%=%{f7UYNoHT~s-;wl5|7XzI%%<)0}Nut#5-nM>G}i^naW_R#fPwu?Au2`>`CTf@VFM<ES_RilMGFPk^`AMRT-H|*n1Pg{+-y;@rlm@Ck*T8$nM3AKcm%60UCK5aJns&i;^Z=j0b7*oEUkLZtBodiO|=fh+JW-zRf^C_(7{bpFMz#bZ}11dKN2*%eAxF{iWfbv_u+ROXiBO`Fp_Bwu91LqB;vcd1=-QzSH;nwf6T`50ledDA8WeFjXIVdj-8rgk{m2M@T7Ni;<WOrJuQc7%3b4_VJp5?ZYXXqk%*}pA>tPYj7;VGmYSJ-lv<Fkd_K7XWvY~ks!%n?`Yvu&oe?n<VQSzy|V^sL3r2=CXKqOzX-+xV&9{|rl~`00fr*|Y32zN^f45<q`{s#(X&0;A7Qyg+;e{Ln>^1PfN@JMzz17mlY^8f5kYD7ocLFf*$k1J2Odgs?t)@&jZ)n&lXt4WaNyLN+|$oDPWp}wl}ZR=gZXTMMwnTVmS9!xk$lz=JFA9_il^`{e>R6O{QV{MGI^ZGUY3cg#A)+uyEYTd#YpO=#fWM@VG-D9RN)`P?94(Oqc8LXDsa}x7pzPlZ`DY3eAPRx)9FVcyn?$B@>)sfS2bd%?P6p7)^gE|Z@^CjBa7lQbzd>WZHPJ$&8<=d-^Vh*BB!8!A*TJqi5i`ZCfKg6<XH{oF(e0c(KxAzIgOHr&}SI@iZu6nfyK8m9s?Hh86I+*sKaGUD!_u}7dAuw2mqR~!<qeRe5LU(o)k@R0)`#jF_m_EMvqEAIM4tt?DF^kAYDlWJyFJVV}Jk9muoV~Cg81ungec@Fq#%0#i>TLEP}T+%jQ>QaA|EGI=E=6DzSH&NTD+Diz`*uey9nMmRLmB`=|u+2dgzw<m?@fm_kerY_aREiqJ*)%t5QT>$^p$QkeELVPis4G$#ROZVwJI^J9BO{|r>NxQe@GYO2WlgJ)`z<p<pE?r_hkO|P&_J6I)<3UH=`weLpf{0OKsBAj~K8+&81YTS!MJs=R|F(q*)3Ke`kvKK}dGLury6oX*Hhnks_Gn{#M67VR!AtZYiq$B7{)<=HFDj&28*4>r+A+1ZzpM?G*rV?Dx2#BcDc251ZP^IGArDw{kb-?U+xi6kXEfqqv+bR{Bi#m~&754p=<z+q&Ghg{$5IDG;#?>9Mqm|Ju$X(B8^`!ms)q)1<Xvaqkn*?FVmIKGXOXWtCg^XJvomw~_#9O&SG+)1KQ3eraQ!;HJo+{{PMrR_{MU42Ze}JI@TVxH%Q1lcQJ#iG6%Ma5P|8tuqw=|fz*sT2qi>~L=B-oqcl=T)Wi(LBp8?Y-MF{Ias{auBr$0@ksL8DN>^6lfKgnV(+pg^v%rU<z=Wu0z~9jo#rP=)T8R9S;*;<Vj~M7%`NXc>{wJXW0%`aI6KjW^x|tjlqpfh}5?$iAi*u74+d(tQDPi2vj_<S>8oi^*Qg=+@98o#L^i1}QyP3QLDOGq%T1etLj;eBel<{Ifs)93mdNn`64s;QWju^kt4JEgTtc^l{gjtM7pCHTnRs;c(>yPwK95Tz=b9N}puW4@VtFKv#gfsCO7$pid8UIj)esbt!p>P5|EU^%GjBi>=9t%$B?<t(?;_<_OUNCf#u=-|!>g(#L>U5jTV(Y=PTk#q#S1;UwLl9Xx>P)Spcy|8}sgQ`+%#bR2pxlTbPlggmUYrQ{#7`hX@IZdM?6Wb70`P5b$E-oa9*P?HDiA^?D$A#{^2OCtDb&5mq;NshFrE<nC_&(I+Y-90Pmx2DWTtpL%DDU_EzO_i`Q@zsg}`$^An8kngcg0Ak2^-y)X=UwWgwin*b6XL1>%I(@_5fr(PqM+J1p(z)iqa_n=3Z73Cz3$<bzd3euQM#V?B?1yXWcmfi<-#VKCfdD*0OZdH9at+#*Vg*b-y(*k!JAGqI!hwEHPnUpdTU1WmeE`XK$VPg0{EB=nqip#GXUJis2Cd&m7$X>@3YMV?`K(Wg=bX7v&v9ch0N|qxia#e<NV7=Zd(vR*u!TJpeCsD9vu%g68ae)M0-o)@Veo8eT7=sbvo$`wbsE72E+`UMbZIrd`@hwcr{dms##Jp{=*Q5)e|Cw(Ze7D1$gzJJC%dUKnTg|e#&BrI#-~Aw&JpBEy=YnQ-~yz!5<!zdpbn&$5H}^P4!7D-pVtp^v#nDcDPnC9S5Px@*y5X)C<uWw%StD_5%DMB}ao`;%Vm$2oY^-<jjSYK^TNH{A~}e#jf3-&@t?nl^c%~D4y5T+3ii~2=8UmNemIhBvTT@L?(r}%|S!fsVOTY4|=qN_#hYKm7?kiYAvc@3&_53mmh;I>RsS`jc@=ZltpX#Hnfev0FK5$iw@Y!?gzgErwUaFqnaTOAq7LA5HjD^cftvpHB>b&dHG0;XB0t656_*CPpoLO4w_1Vd;$OgbsF;ARG;@3B`BW94??3X5Br(*A(gUp;>aN65%%XvHj83){$yZM<^rVuyQ>lKU_JfkME!^NuhUg-QcrV(+cP)<mlS|y7XXz*DwInx_jOJ@z|bn(SF*4^pn_#XCICFF)K-cdyrE+1rbd^^Z*fCy0!QCW>oN?zYqZfRfjX*b2oDTxYP{~o+J4dtP$w!YZv!I`YK%;so^UZ?n4IC8K6POM`V;qs=ge(oC;+eHX(C;YuhhRIe>oE21R$btm>>I~htu+tI7MFqDBt};5J&ECV_re@(vsXBw*O+1LhXe=41xJ;w+O5~p1QIA-%-)-u&#&qQ6Qhtbu9zipf_W6c=YUjucHT`fv=;A=@0V-b$J>6HEt8dQCSM_WlS&DK6h$lL9*~sMw!P<v%2{R2c3We2+Z=iW}rB#M6tO;cc^&<4+F|4y5f3ofktIC{H(VbZLsTAeblGjIzJlEdeFzW(e}~zzN_)X`084prW|T*W^*!AKrxyEtmq~|2*p}qy~)IpPl&0&^a97j1p!&CYAv&pIh6JPz=&^enGy#`&PLiV0h@x;bgVM0miPFjf!@i7Mw1VKM_63r6+>eiHzJmp#hfOsfs;&C2*M(Gw@Lxw0~Gn$>TAVXS%8deB%IQM_bj7P_1+CUOccyg5k+%@H@E}EVoNQgV3L$%=8CZocz_3OyukM@bsGnkAfWoG<KmNuAg$b<pw5h4%U0Kn+wq;Wq>+0>fWr^VnQUqRDV~;el9Voq!k{~XN^a&<+EZDnf}~dsN16>+UyIF9PUY&l!1kiTnWoyB<W@#T%!p9}S%8c1M##PK?AZxpT1OTDGmtGj81h^agli2@v1hxNF$}w#h{C6yDpobIAOL><t35<X!`@_ru+A-7W4}-{_RL$SS$m2`SgSfw9KP(*fThriG&Mdgfd<{VD1c~d^}oqiT>E6PT!ARAzX#Clrp}$ne2j4MU2W2B7?dhx#v)akmCr0IABFcn_)C;QCidy6O=+9w1DjchzGKthJLcydB`O=si#v^vn2}(<85<x_7wzh0Sb9PKIT*R0x$d(3;eM+uhWPLRJL&OB$vB^GmD*LiEA>KlWr9IuiPA1_i`7_PQ7m`#!Zhz3qMEG|Cl^kMhEA|@uytPwJ*Sj%Jb95C1Xc!_<k?vH*E!gsWxL>XTP1QmZG25m#Y9}dEEcF~)`!SSwxKGVc|!$cx-f0awkGo~2y(M}3yb-m&I*Rjcrw&#pf2V?af7~*{T?q9K6l!1Ut)wsjP{pSel7*^=&a)Sk-@@4+QYm5!`NXJv}57wF@s!+|5SZKHuVB5q!$RT<|K=k(XPu>cu2zP?$}wcKrY#U15wmvi0Vj$6S68RsF;V<0hEe^8R2RYmmJhMgQa{8|0JR%5`HFfSlo97tYPw~r}FlgRSSr{){6>P)F=#>zTS{g@5|lt)<~i!54uz5MR2D2hyY)SLgzD??D{!Z+?+E74RgEJF}9O`s@K?3_sUn3xp4<@YvW>U69l~|wky+m3I7<p&a3e3fMI@a<S6m(V$$wdE{b~zlQIo;b>Bj|4r^M&gP7P?h=C#3!no`{LHDL!QFMo?l^7@lzP%71N4INd>P^@OVQ>H)!3AAPv8<x^p+ldzChUw4X}d<0BnyR%NhDy&M)FbW;{bWKgqld{F(n8*MI=rKW5H?gYo@u-nt<+Ihxm;sTMOOK$14hyb1qGq!uf#o8?j~mn7g<)NtTk^OdZ#PYv(K(%boPg2831^&ztAwyqb=FD9TIodFVUR7RR5v1oWSJ?EYx)P&(_Jp~UG$5u$i;e8IGLc?%v2DI=sz=^i@14N&vP^JV}7oVo%EtyCdR;E+abFw7x_8D^LRIQVcIvkym6|5N(rT9LBkVO5_S8r@styXQdvqw)Qv)c}+V2Sgb*9u_gxuR_Vv%HA3Iy%Q112T7X23^O5yUl{`K0RRFhSQ>#klwd3KxVk%c=c~Ir@`!GaoC{!G?>aFbN~<|MC_>UNXVeImB9$@%7c^j5Dr2io2o#A~ekrD;QmxjiN3JS@f2qaxdNWsVc<r5zq7wppcVBuC@csT*U2(4Vbn5eAe|I-n=HGsYVH*F~?SEQpPtU8K>k5TXu27y8+X(T1-ckyH3D6=|vrwp!DytYE1XIc;5*OGyv%74nf9%ymqbh>8E!!v~RH-~bf&PEjb?+ZHu#`)gjQjx@FR)NoaB;IE4mCCBEeR5fN>kYCoo{d3x!IUvZ`ObJ;<gz6+m2*^hWpp&0``n}sil^F_X2~XhVK%9*NwfEq3{%gPP(HiE`5!;<tAMLV++F!Z89+kWHcrN22O<>x@viRNZ@0G!;Wo0d~99-_TM)dq@W=L1c;Xuw`TN{P=*H?vW!J#tSEu7nX*ZSSRLZckkKt*p$o;K|H-C|YLJM`Zg6Z&i~)v00d=5+>qBQZQcO@aFj%1C!`<L4&|q$G+!!kxa8(2hR+w->iw`Q$aC9m(@SujPagBxq9MGUy;ucF9mRLGKR9`Jt{;U0oW5Mo|Y8D7jrw*+YNFrHa2(+O%j8fhRs+DqLgOFsp#pHx#by}IIEGR0dQkj@eC9AF9vUSUZ0}06bdeSZ8tM-{zirdy<L}E6FdNFnT)!#98?B1;w=ktDlwx2;bSb0MevN|ViJLI_7P}@2U%#(SEPm#7$6SQs4P)_5@`zSxR+M~{Hn>F3qSmQ%|+-mG?FP-tb5stPgb=sVT7eB{qV7FdtwQnEN`KgZ6>G4xWAc!*!tD!X0aT=UPeW>y3XZ}C<!x|}u@nWT7>QQy}1AdOnB(&D6$#85~Ouxh4QQXi@=^LDTe>-fAS{;;in(ZVkJ^jA+bHl#0EH6dn3w*DX{e5cl?>9>1LiIFtCD^5vn~yx&m79&ff^}QY_L|vep6<D{)=D!rgMB{4ndyXqOo%{XCL>kCtkU68Mn#IIMA5!((@l_QImX*v*C36k6AOq$k?aHnt)wWQC}E)p<}UMEi}{MVVs{PFkwr**;CrC`p44->oicW`{lvmIVa;<~&3BlnPd;!Z2FA)RZ(C!|5G5}sIg_>4IR$0Q{_#nMZLm12P<hgwo*H{$t9C}YWy=)nq}6?L!TwzDaZU|FOW!i-#zB#IFVesbQi|T2!Qz_v0t_p0@}1>7Fe5%4>A^X!FWr8>wa-HbT!(od%vxN@fqnhti@HKxNa4Y|K*4*`G5WMaq0q&&p?wd++7jDl);XtDGL)ZuX`XBZLO=`zBQ?pRJIkKfiS$CHIyfZKs2>I~V3z5)jaxGnw=4klR00-ztp*s*ML|J{*QKFsV6h>TqYQ=e)p{Dbz*|c(R<d?E7R<MH7myXXBvPw-KgGPP(t1{N{%oZfP=uw7DP;^qQFwLzF~)p}8J1+|<qQ++g#_d{rIt%p$tR(C`)zOn^ot1k!=CeI7%f&zJO7eOp`Tw+u;GN=oCn(kw~V>CV-+haStj+&&AEO17F?wUn$|we@(I5wvP^gv#K<lraPYjP^2ZA)yS(`_sax`vS6;<r5(zC<JotnmAk9|V{~VT8@f`$jhh~i3_@-$|5~(*Ej*yV6v`U%iK#f{P40b)c?ak^$b?(k1*0k1Aax(@r4PFbZ9YERrfH;sCb(VP#)k@750&_8Gw~E@A!_}L%#rFfQ_G8`M<CxD`+Tpi7t4ISTDU`~i+arUpj&;$oTnCPTVCY~{azf~QI`zGLsp_PzR3{~=r}Gd0z3%r)xx|477b&>tV8jJ{9~cUIBR~uUgHivpQ=c-aAxFxTS-da-Q(@~wFg9#Z;kq*R^7Y>(C09onI|kH)@w)7nH$sAqP1=^mB-py{0-@Y26w`UY_bfy4N<5fhEmklrER`1$O47Zpb#njo=e2as>*?6H-_cIwc__Nm#*SKRo%KbR*4r0e{1FALZgHI1`_{GorH||1kfl54tdc?5bfTk2;LODu76;Sa+V8r)Ew1|xPrtTumfq_0KG%XYW)8A0IgUE69RziY^X_m2VC!n|y%x4Ct2O?1v@ff*nO0dey(io4)cvWa44zIV+i5dhOmU(>**q`D&eaeFGc)&krq)Ye)=6?Afz?8?RY+ojvL(wZ%I(U`$&7|ZQA)2?D-mpo=4Xnce?<ASfT*XavraY4`ax6F^oai0^hQGwHyVmaN)QRs@&J`Q;7+T-+4uROYHVm;1jNSynUCIR4Tuj7hyfk7!}W$!A4N(^N|ld-dkl>iQE#%SF&83%E3=4?4-bw_-pK3Kyzy{ohrgLj9M4-emC#C*DDi<|t*Zb_W{;Wl^7%#HRWCW2Rr2%_dE4I1GAE~TAd87qmppgaT$kaeJs;2L<N4ET8Sm6IP2*SwAl$H~Q4$!FNUK}2+@RbMMi8i>jVsK1Zh`v5su$7p(@AtK)k0(kq%zIFj%k#?*G{gDN(o_yi4vu?N*Rjk63$Pj>G|Y=H)6A1F+R37QcEBA<eH23)(yx<hz-`!>$j_QzO~O~+M@s)K~JJCc=E1Eg<%~$LAL4b;&thLY=S=2jeLje>SOwzQ0N<lqnzjd%TS1pgg6WX`Sqvnj@3`~ggRQ~wJ$yY|8Y!W(CMNQp5FDRkt;;2J2PQ2@s5$Jyn53Ep0=#y_=+V5v;d<(02~~UNaW#oFcgf2fgb1whPH7Y*$m?$pYh1DVxVfFEgfz>_}#g*vJy@^)DXCdT3rb!^iVeW%G^%O&1_VxCk2vl#_*U;_6pXSVYHMg10Z6i$EcE9Gs>`tQwnD-7I>vT35FzKSKYu>$7850WU?iHq<<5vCY}(|L0BxPXlK?C_^N@ABe008f{cG0j{)H)$|PkXEdAQF(LLl+6D(Z;J$Z4C!w?`Q55q{0|I(g>GvzXR3~j#n;k@Ug%WmFq@y_jQl?@cN*L)ar;WM4Vsz?NMi<vc`26oD5s3`TT31A5+EdmpeWgkxrws=c%OhL8}IkXfXH}hjH<ud4PFRD`@{HIavH!>T1w^~>7ur~>b<Pzc-L+B-yuR>@sINE072-;=SO*HiZ^4N(qNk6>kWkWgJlIQ|WbMo^%WRm6hGxK&yL|oh>O%{~gabaI=?$Yu?${v`xhdSk(WZ--O@w06-dpWKGhFn@$K$c(!5N&3|m*4{|5}#x>svd|Af`C|j68l8QR~IG8lQ~Rg7E2gbpdL|x7eyEiWf<E{Zx15nhew;O=y*dCE{UJn)L{hZ$a&b%<c&F-Bc!Z!U7qcd`X9Zo&U6>R%9<JLCOxX|51@6(50<#RF2cm%GzB-9P6(k*kTYpw3%IYo<}`kPSD;)OQ>(F@?tHG;(zvWbNi(LJ7T)F2r@$>V{ri{RwiEJZmbXcFa1iYB6jXLa?FkPhsBxKU>W0JBoz3UTWG(vCh6QbWMN@qm6DA@gRc)HZgfzn|+d3iQ=~LXt(LggIxrIpH0a_y<@T>N{sZDCRU0S_-HU$?^O#l7L>?&M6iP_S_g`7Oe*OVcoc?S8+@7K@qYS%eu?pt=BLXm$bf%_sqta4B{h%SSaE?2Vg{?t#{uU86!%a24ZN)*_0F{U?hK<gX?K0$^_St1WZm$Ezf^=7gIn>!T6EON2pWET*JpvLig?j}sBCIfrXV9q&c`C8a<lvGCrLGxRLaUjJa0|f90G*huCC57a9S8hhhaM!z7ned#M{z63FZD%-*3=KT27GDApC<Dte-<9tFvzq(<d=p*%-pcU!X{o`$%^v+z>V!Hhcfk7M$>veYaBaqAat)L(HVvL`vW@g4KS%D7EW-$gyE#Az{NbNc<`D!>fpZqQ0jAk4#J-p&!#1%P;w1gBJ%Z^u$K_eSOjpB2eDmuJN5q_7)6LSq{~FN^q`cW9xK1v5YW{n9Dzxd7CoyW%FKXohpJLZ@0V5=J_~^3k!F!vr%6`|&O8}H7n~xMpWF3Npa_V>#FunSGcc8LiA2880HQm^!J~O5Kr``WSU9AcDMqX3UAYpBH&S?8QSo<bIDh!5(UJv`r5m1b^3a1)>-Ad6MX<?2C>kpct5yyuuK?8phifVxn6M9+SAFhk=4y-7jdN^3!t8tj}u=)ZW385A-8y};|4BC+>-zt|(9TX~p;(FJabAnKV{_+74=DRzyA6BVOannpzHR7;H7BEmC*&u#&VuWRTGhNn$NTlhQ{vOJBP~k?I^WCzAxu3=!O6f9RoTqXaqjt8(OI5eI*Yqh67J53q7*n6&QA@K+8`feb%7V1@?<QKb)eVUH%04Ked2{^Fa}`$F;G^Rsd9GRKz)9AOnc*Y5*zgB~%*cfKP|?^v)iolGqvg0_BonfKN?|H$PPM^%<6Zo1xnH%k$8ujS4mnXM)hVYwOtxiX`d5n3)Q;@rh5HvTBo2M0gVz~PLxZsm7V9I9_TL`9RXsshATf-Eb+Cuq9b)3Nzu+5`&rMK@<xQ6PLVKir!|kjFWKk^P`gDG;tHW-o7vjx|!Ck-m$^Zj*hmh5Qzbd&-;pnSaBAn57R)RnQ4wGJq|DT43ECM4rD)_1^fp-Pb{B7Zz#D)D1b1oW`T6=H(Ffp)yDl(w!@YSMUvLYyeWUFu|-sy9?mx3UrD(fFcE}ek!WOAigpWqO!N7?X_0@ju?EZg{R2!Uj@@;pbS#2A+R9D!5CU>NxjO{(XQ`7Q3gbCTN}Ap)w-B#eZqq65Cz&G|H&Q2e7QPOJ?BnbHJEzorg0+65^{N->1@3?{yZ6-E_z5kh{Kuqd&rOzplY#ZNb}l2x8v{|guvk`tS`6ujM62HGOA4i`&9kxok^q-qB=rkE%oY?Rpoz3B*B#hF&*7DaFT%YA?QqTSh+uw#p6x@e&3pTU>hyFB!}-E^s#ZY;F<FF!98c10BZF1OifVV<HqM|cLKR|>)kkVUzA=K}^}rDsE$#ux^H8vDA$%o=Y6jT6O9*z4syLflfiQP!pKgg-_-WeRz3s*?#d4Emo7+HWjOTv^)5!gzf&$Zb8c1^4|MrH<h-9E+&ALj!b)Q&v|d;Z)t;UQmxRfy)gLFc+lIfZii*OxUsZ1V#2>8d)ZvqMl>)JheOLICZ+UdG~Ux23?)GPXNg!>3;HV&iqT3bY2J-f7dXd>wiOd-_fTxHs>MM^Qkc2il>MDEyW;4)ua$Klndf~nUA(c)u~A$GY~{1ZeqfWqgc~W8>duLl;!%dt4WjFP{?nKxs6c-=<1ISVZ>fE>M944`dy*of+W|@qqhub8b%&u817z!y_ZAsbl*ud+f<Y`BXD%{5mekDPS!pO8zLTgQ;qPP8rc|b!Kjz7GV`Qpqe_9Gs5_~O9i03U5+bKYajs<iHwf~zI>cFyS>`ii%x<zhL3NGK<-2?zszfk}DcYJ41zAHgtO;cV(#_c<C<>jCW;gS)xDVo_F<neq7fCQjvza*%zf75U3~|jBw=;!>Q$2Uv<mF@p!nF~+tl<J|!{Jj66~arbhNFu8;;#ni>cUPM6?Uqt40TK#0f@Tou#)`_kF+?+CM$t9oK|c}ZfFxRGA-1OJ7J$0tF0=iTk!#OIZ&45sQWs))?pzd|2AvC3Hi+mE)2e&=Fy;O>l-6(s8_$)RUIXS5ad$9LNr|os<`fu1z14>!)+)Kvj6I7DEx=rLy+S#pAmrxZR2A}FswqbhFIILK@GIoS|S44ha>!&k`65x=z#D7(JG9jTpaU@Q^t(1Efze|1j4A{Bhrm8+**~R#QB-Ztg-Hun(ZA_6)O)~t$??gWgi^5hQAwKuW$!Z)bK=nTFIix_59*xdGRsGHLVL)BGqKRMEw<(_7NUjAvb^H%VzjQt+CUh^h`LlrtbyoPet_Fmb`{FIjzd2&!VAyPURz~B{%R@4E@Q*Mz;ddNxEqHp&7(>6#C0UyvaF5uSXz^GHs^k^Gi|sOje2pFu~mG2{6K=KZZKaq6X9i@Z$f@WM{gtBY1)N1DBCt4k-a(8QYH0@t6njwzOqSBhPNuD^0)gM#f1hnsd`R1uP0PR=(wBc+E}L+kH>6=H*d3x^V@VO<%`kgRGya7b~#XiTyPSVzbbr-Ok*l3XE%LM}XvGEt9Pk`yiAp*Ud~mhH|tp#=1LA2sC!VECY|UZ$oOP9_42Hf{~BS;Bf>s$+EOJup3)00;>^K0$qJ02w_mADtInbW(+Ihg;XtCR0H7fGsFu8zq&L*nk2v$IqO7Nx3k)@$~1GcLMYH!B94f{KsRy80hAgosnE9#6RMGBkb;jFWh+GTB_B!0B&RSq>1`uYmxi}bzVK<Ew{n-OqgZ{JqWnEt5TC;D!btru17x`%FFi_HJ9xim<R%$8RE`eJ;YS$&0UTG_HeIdMu2E`a&%Ovy1|sMZ*!6c$RS{QS62bOdbYIK?@kj9!D8Wl0LJta*i0zHBCRLIN1_wv<PZ{DHc!T;68Y-?JhW-iHk<YG3JnxTD02TC9D5?G1h=%}DG5y2asb(D^K~=rGxb9mCe1M;42@ihiC>4ITQ9!zmN>GALd2D{l9#nD$?bB7i-_l_HgA@CW;R_%BlkUw)I|U_*1d0C;e|T^VfB&Sb_Q1@4(1TtswO!@{eMg`sBHiAbQ0Qv$6#Em=b`y#P%!R=R&xe4zLo8h*Jo!;cNAf2r-1>PvKUPK72W5Vc9{lOR!r!5SLyZ<$?=&f!*)#<Ipl|FV)~Z+cJV;!}gZ(r8cTR;#YPRICPaMAj^MfJ!xiB_y<nhT~xcLeC7~OMP{YnLV8Hdl9C7JM(Lf|=RnNRiZmLSI>bR^O|`;<~?d(X{7(j)963M7}iRPpVuE>$cLl!=I86danA-OdM)*M!Lpv=ak)h1uqcpx%uPp-acp%UVbf^w_QwoJd+zP%oMI(ur7ss8*cNl#$ture{%!&5WcX|LO&%b%Ob!Bs@QQJqltB=ZZ&HnEBLl|7of#`T^?hcVdzCH`m-A;iC%2M2%z4I9cwLP;Tw*%FRa<{2!&tf^)D9nwsY+>S}rpadzXxJoTL#!*yljcd`>FUq!6np$)vyXep9@v0bWu!(%6nA$i9s<Mkmdeppkt$Iuw{P{KYEQs2%)?voQDn4I*GE$<Q$qEc_@pn1pO#zyi8C57xXU`?4dpxdYqOe_R08=_>gKwOeqQ4)Vjs#J)1o5jT*rylaCOR<XXU~De+ed~k%H=B>Ujn_z;h4p$p?Hu1w?AoU(sJQd~@~%kmYN$#`pOmbPPjlpYgK=1c1MqVZyXcew7bt-QU4XVyf66@s$PWI95oknw>U7-~xIug-l-oGr|3dbu`r6FEAB~$O$Hf1+g~Z4dpBJSrX}0TX+t+b)0u&LQW7Qi*;U?A{Qn=o)h$!z1{*ma{kEnUqNFO;y`Ka-N$Ka)|?_+>n(0o<0p{0G|g<n~If%FVu5am^l=%>CsVzuCVdPI74ZiaDGXOTXq2QaYx29jb$`i8iOIpi{=voCyfVQfc{@)$_lnUccaw`++Y_j-RJi{~0V-TA(zv2Z`nLXxkU-p7MN#OQ~ZOkrg|e-J%OewriQ4AGXnn}@qsTk9aYN|-OgrgzR#&!R?}oYU63m(vv%ROzlm`>Woh+AES~G4E6<6R@hF5tFT(uTq`nT#!!7urXFgDA_LJxQ)&?5KnB>V|)4-ozT0eRC6e<D4~pz5k*OB5{-h8vk$XiYTP>*Z3Jj{TBFwI<C2dI?Xt*wBYab}owGD9$^YDN+=_gQHv&v9o}L(nA2a6qe!1)tBb8MiZa0DE>#&2H>jeZ*7%2`kM1>JA8Do6->-x{eLyPTMbvYbDEWj=#EFMs_N@f1piDRx(@HqRoNF-v~(vQ+X4BWIwE0R>PECs%i)G$Jq`S$X=dIPm?bwlt52#qy*QRr4ijaqD6j|z#D3OQayVQJQ|7j!-V8AW{^yqExSP?)aoRCg1{#mHR;-9OkpkZhpj547z<p>f|g*5dihPAkZZ4TB$VnH_)p&xrMhBXrMD=Rm~cp^kQM6LPuk?p|;XF8%X*BdmluCVuidUg^U$1=YAb|M7>|{u}}5!rNxuTO9!=?Ttd+<gPJY%lr)iR&u#aOI|VTs^VWYbgM{e0HdRXlrKfzB8gS7t7U1#g#e+HyLH?h*IuI9-;&|8r6a;a!^=bl)j^&3^~gvm=s?{($c683N{I0lF&f-(p2~6uy#%BR%a3|gGun~c|J%)-?;8VDzprq=5C%T5)I4ak$w5;MD^B&WA>)c51&A79Eg)Be-G9}72iY2H^j?wF!afbAFnT39$n~M<Zrmt1i4Q=yWKG*jjMm}k_#?jxE;l0jQun5f{63`24lcKjj|Wk^wiV6g@XZg?obU<MX`W9stz_bRh@3I!kfQiXKvG}F2>W6pi+nd~PlVV2E1$3zp5qZ^DZm^`{qsH+69-OHNLotO0uYecL-Ku3cX2zzSn|ZoXK;-20+f4sxxx0oV{EgfKQmV$?ek769?LHS-CyG{%c*&*$5rLmC>L#5E)ZsQ|HOAum7{wdSMt`*G2!{n1T;V!FbuqgChKalyz^PgFmJY+O7?~t_2V)T(d}Ise5Na!Reysbxto_{=e&Z;7h6S0&qdB>t7ZA=^R|qSV#SjqwsaySW0c9OqC&>gvhazq{Zsxb_ZzP2YBWdks}r@WBW!oGWl%nu<WMD}0L;-GtJG%UN<=54xn>ty(_xFwyK|(ANGtH5wLFm{z@Tr9mjJP~v1Bstq_?QmQ1~>Cb^ON9+vf}ks58-it3=|7=tX2om}Z7+W*>Efh3V`U5BM<o5^7)KFJJv5Lu+P=jwZa4ho?0nZ@fn!n1eolC5k33jbfSun|D^$<hB}wh02=FDUtr?ZB`Iml~;HDMu_~&C%6GmphPIEn-YJhNOV>4y_0Tn2sd*5mrC+MboMXV)sr9WDBSIJ3ylWh*2_ESH4oD`@UMC3yH8=#S10w~flz|v9zX;YQ4>Pbg{_Ue9dZ8<fcC3grMPa7Cwi4pKFb6ZVb+w(x?}`61o2`x-szp(VF_rhD`_>NfGMPQ6mu-~m;6HgE3SW~^v~;4Tz@~#9L$P6xAwy_NEkPg{?x9#nX1Bp9-+LpU|Xmxwd*%Ntl+YHmc<KGD0tM4*?WJ@l7$`J7bNkZ9Wzu$SpI*a266blN0*L?<50c?aDXW_Ze590YwnBH$BACz-kt!;!tw>^P>PNw;=!6h6{{#h?br70W9#T;wjE)Ulmtiln;o!RKYl}{W3HH6ofI+yYI|hV=uG*g8)9nIFhr1APQwHW{Dr{3rM}o1-(kiCiylC0D+hZ>O{HjV&`Szv=rFreW44#vZ4G>^%AJQ<-E3#x;oOFZ8?=c1K~4qEa0s=-xI@u{Ga5ZtnV378Rhmcu_R9uZSQu?LQHVD|9Ns{aP}a%EkHM4Qm^ku#JD_4~f8AVe1U|j}XG+q#vcIAieG5;h@mOsPt$8y^z=!3?RusqW-1t$qLGrCMGO-B!1}V|MwffzEFb^x_Wsjc8>s)d)gIWb1E|mD|A`{Yx<9&=Q8p-;3{OR0_x$mpF8W9-t9P9&RDt{76e|Vu2rQ%`9jkj}4!kl#$6$@ZzzeNK+dQGkEl!#uUCnXq=&ux(2d?t7oU?%p-qJH2GAhZB?jnPG}SSPJj2doM<wu_DQgoz#xIiJ!Lq%b)}k=2CWQydrfJs*Q49-u*jFCh6eShuoe&(xR3zqnK1_42N9MmEma^>Y!(q$*`+%`a^LQOOj#+wsZS8~)f@d-SaVfboMWs6ISNRhHXAM2duA+&7)}rK(FL&_1AN!d-Ce!dtWmfYnYsw~TqP!TJLD0e4&b2|ffM7$5VbWGhRH2wCvlDBfgbwaGozG+YEbJ5v6X?oLgy2M1P#HPqno@%Z)?_5}6V#tTP0$jl(uu!7q(xc~Q<k#9_^9^Y{&$R<UHc@+hR+(0)_5f#4{`LwIs->jC|Xj}RfABahave`}z5e7=Ml0bQGg$h)8hK<H;oP^Q>1KJN8q<6-(>Y^O(0&sFlQ+c&d6|<24HEhszm{=eEQLy@vs8Uj`#h_P~bx1m^R%-L^X$UQ&W;i;j-QMX);jmp2D#B#?E^E<z?aB-U_fp*r<c9b&;|-|;W==T|D`Fs^PdM1^-ndm2m%l@{B<>3ilq+|lMFq4vUKnx|We;;iTcM3G7rH;GjEp}?d1KKiKZT8?s330yQuzd4w)4o6P*Pl^NI!doVA~$eoPzBo?L%gGzOd5PG37+ori7LA$*5YAgu@Pg{vayh!7}ZO8#c~)kj+F4nP0dz91WPuFt4>ZxU#P7>hi#W7?!C_AUkrzHa#haaM9q};eiq0z;bu2XfXR6l)<F@Ge{mqo}aEJ9ZshbS|XYq<c`0up+yskws7W1Xiz{<SIf)qJ;<{YH2?v&D>BE>GRDcX;Dm%7R$rQXHH<Z^;M5N7=9lg7&RQbFXL#XZh4<;5dks*s!#(NJ|1b2-X!*hsb9dX!Ya5X<Wd`}a>n~y$+*$7jq9t+?TisI;v;2El)Hx3Va`^TRY1X19^4Lj<M#X8Pnv@{`;J3pLMn<@w>-`(8`)q-Jk45`aq(D8BzLpl`%L;~Y#Ka#nD0<__!;BJcGjwbjS4`;-YMS+BRHs}PTrT2nqvPFVN=K*L)5t55k5J1a5R!9Y<K$gIURnVQ?fvWMyt0P!zFLP^U+7$w=xOkO$&m&H(v|dAO0iz5uO(k+<|EvIIjOti_qy4tQ*mfx`szmFYD3U-?ww<J)})2l62m)u8YUG20E5;>*lW0%qvGA|RIy^5)(@T`mK_TM7gEJM(~bt};2X4sK&zk`y#1)2N+aIvA|+Fsy{*Gc5No-1`*tIQ!*xDRUQ={3Sa&8<Ho$YzbKDE?rkgX?uL(TX6*!{?ew5fN7Z7)nn`T%dImV|yB_|bX0unTW%9&?N9iv@!4MR)L`yT4C#H*v@fEJ!MTEFw{h_)N!lACyJL4HyBJY6p0*2^e^G7hM(7dJ-L&fUjXYN<w<a{cbGr!ACTyA@;dKvW(67^jG;1#D$28}GxB6K4ipgJLYxeCDVZ*zj|f3n+G+!08VQ0$3iK#$!*|zgqO}x~KSgR8+}nZ4(Gu=J>SfX`k;xOduT1F}l6CEtqYlqb-4t*4^J)t`*D6DUS8B31{g&uE`t$prQ5<5D8?Bml%cU`X#qIQmIJY=u3lC^nP(^M9K=@MEd)07~(uei!}?gqcODvwV?JN&x;X@5h8oOp6*#mB5PLzf~f!spn=nQL0g+lS*0`hA!Jy}0s0@tBy%!JO6}McY{^x?p+ke#D2+i&e}lD`4dmL9TP7hwiUn9jb4FXnqkUT)Lhu?%ZYZFqw+3fbVr@>&<Tfz(`=O<9bq5Dt1$tORs8Oz^!|9(X^q*RXBh*taM5R#>q%xn1s3rZO&gdzT&xlzyJWvMz>sUxNkAXON`PI(ra|nuO^srLBV;D*H>PI;VM7Y^mQh+BikqJ2Dqy;fm)?kn>Sf^@7!$g{8Cc_Re=RN-JdE+<pxPsikl;*O3YT>QqUcZ!U5!3>awQw+7yCn<#_fS4PtP2LTy#|=(e$eZ2KU_0Nt!%g0bOgz*^I<jS5)bT@;^nhBr_m_MOj+`75*ZS+1vh{4%~hiScS5oyVoWd|ohX9erqVHdfflnf$aLxz^G*rPNgK+CJ#5Wfl=cKFBzX5aX+R)`jU<J1rr<oq3jziHU)6;=YnZOKZGFoGDk6}&tYf+rCy-#K7(g{9K(TvZz%XxNRXxnJ__YnXs@`0B*`ImOGj%Lw%Z9z63fzFlGzYk_hQm5+++Yh#?sp+-2_@yovdn>OugBmD8$_{}3Ej%jYGSir$Znzgf;Z7r(9@}6H3<1)Y+(Q2;fEqK+lT+mP8(ad-?=*`|JD_9NGeq68i8C#twkV~&UQvOl0>APW;hZcs0n7{u{wDd2eAPQ$9;l-nXCyb(+!z;y1te$Y9*PS5HCyYOyOe;+WUa1T`4SAwEp6sSFnRkBW9D)!ZnyFATx$^1mGH1+*@bJn5ZsTf1oE2BsIsvNvq{+`9ol64YB+GpVaCp+a&Ut7jG4=aQB4CX&~J-%A}E8+S=Lfuu2ZuTA!&8E9sg8<c=*(ZZs0TcTk&qAhW|CkHh5)a<rsQKXABb^6xqPulx#bkrqWpz%CiO_{g371S&zX7Y|cjE)`kh_4f>|Is6>08J3o#4_K`Q0p;ts`ZfMek&YD`dG_BG_1;Y^LhFX$u`Gk@z8}+2f$p`P_d~4S%<kyM6UI1vsV7vMx$?hOCO5?>80K@<t<5`g70s$gr;&#Y`=7r1#H5qiH982`O4>Fz!$!7|jKocn5#@IdCXX!#Fo2%M>2k{jFuL2hTE*9D+8=uYZQ-8M#@6G9_-=csxRFb!<Lb4$StWYnEM1Y6EeS!|XhAKw93>|UU}5HrD0boKJ?4SPcDj(}YI8gr(wy~%J{mvduOY)W*2nuuhxlQ;29&cE!&uljk~0GN5CEZ@w9urUDGq`9GvCgX14_z4-$FxUY(NPFuwPiZKvO4LV#hc;3r@J3HFGn@aYWUP!Pbl8o@3paO)UetS}n=pqHaz+r@%CM;=}+11Q*narUQhns2iXKQ*NFTH2FgBLEAbC=h3e8TCf;mD@#SPqrS)k>r`S0UtC@tw&MLcSw8)HGnsMD;JhA}%r<$_R&oOH1tNOjASu%{d{!jD9@BSEJxMGI>fK2wNXBWS#Dj^R(<=d#UO2hN2ObEhr}@?M)3d@<AJu9HaUo|ph@`fV%iaBoej>=cS6~z{lqh#TLSZx$ZV=FcdJsPO23pvx>b@mkrpaabWOuTIChasJ`<|{@$9pJ3W@<;POR5@NI%`2D@Qzht2fAw#Yd^pt>eo)$r;Jyai)VsmZB!iX9$CY;#@$8Mb9<^1!d+YBz;O1)w(%;)nc&4gkhg-W@$I_qxgP~O5Pe5Hw4ve7r32(IIxTrSW5yyMF+-+*b$gE)dO-@J_?gyb18YAP+~Zz~p`!8_v1gG!-Hz_`q&kyT!(ROJN?GapvRfh+7$pMwlU$JbHEN?VkT1gtyYzHe2MJ&*2CdRi6nfl8^GRV?mn0Av+r(VTPhf)J$RbldKxCTkTu!OG4D4m0lbhF!=CT%NMZF1?u*PWpgWJ?o{n}twSX$;85MyTH7McoQeJbgjnx^`b3dm5-Zy+uE-@EIz+{ZTyVnc&J`1fCoK*y!Sq>DdgE+=))_8Q3}iPeUW&)ZGd`w<Yzy<PdAI=uHTZgb<HCv~!IRmRlslw^OhseRhR$4qHd)joUEe@Gnpg$9?gi|Gp&*7%{bAooe4<Ob<3v<XG;n9HC%&g``9W&nmS9lb8HVY2X`*4iCLk66d_90L3%oY}EFBbx<Ubg|5i4F}$qZ@tqz@$J*DsO>n^%W9o3YAi~Fn8y4?X1lNWaB;72Y?zA;Uunj4OJ)YPW3jhYdn${V4P7l?yKhEWdB!zVROfhH+_TH7bJVa-%L8;eg`M5B?o49ra1%0Z4x(9WW-N1?Rx*V9f`j-WgQ**ZCWRTmkAyJkX2`<y4GB9aU2JtoGo(qf*|ya+)QKqDVe@8xvUJtq({_<lUtrQWxtV5i;A4eVGS5>nDNDTw5u$PtHHjIVHX6nuDu(>KWtq;7w+Y0kDp11bH8^&aJdh9&HZ(zcUzcvR48Crdp(bEDCvk2A3Z5x&A2e!+rcSW=Q%sgnbYBd)l?uzCjh2rfb^^AVwWqqo*Jh<)zkkeWddFPPlK>Z*P`i>CHio%YVb7B-D=uHV=NI{t)<;17tf4{EnEw21#RIjqEagTR3NfvHYx?$LkkI~%Z#i;R-9QOyeH=!m`3<hlgmr=TT%!cHt2R5>70PJE)|mt?0SJDVY&>|-TcKmj)b-2D!qD7zA%#Cr917thWdvtXW_|>XSz@R)w%%@zLdS=6Y#gE%zFDcaD`&~ZE(;`)Ld_v#ZDqez*aS!yh8(iqW^IPp#PV`v(%C^oi&shI`*;geuOeB%d!#I~EpJJiCm-flUtKd;+?C!2#88Gga9L%dD4aK#qs-i0B34lyenj80<bl})ylB$(2A73zjRPa5S8chZh+ok~Si%rdPq68z^ToSuFR#$GXbv5IdE96c{dt$gD_N+@k?l~sAl#Ae?QYh}qB~8)Bzk2S<?QD0kaaqvciB}n1Mk;N0K$ULtbz5;@aubfN~F0dma*yd%=3+rw8@kyS^DJGK4iOl%Zdw-XHD%s+XQXs2^3&Ct&PYzD_ZcD02gU2x+cq@JS;Xn<vUUf)4VZYYI3E%8pMkcDDy%#1l?{8+4hDs&V@iaUs9{l#@66uh2w1@=&8Y@(V<5=%E<1R4E4aba%}Kr+T6Qq1V!7Jby~|Pk|)?OT5<?>(LIa@&sRRr3J_eh?@sO!0VzR<9cZM~Zcw*w=aPsAt-Z$;eSLzHcr8|X`}U~ADW#~J^`t(eL;4ae;5By|LFg7AOhwATl;pm`=$j=o70wZd7B>w(3WPz2<Y5Amy6v-{qYP+KN{`x}@pSS_1|?(+jZVag7v}xLnNC3!-_@J`bawev+CpBCnVU6MwA$rOa923wwmqn-C{=#}L+~h4%yzY*m|yaMJYS?Phzo!<iXfLkH~7bmyURdw+Sl#h(LfJ13DG4|DWD(6v?DpEeYy!}q22|#TqlaC8y3IMlpU`?Q8IOAPF|O#$qm@^HZ#<Pq5A*rb`R=Rx}{&dzQ6oBc;^ziEzYQm-++~CuslB5GYB^eK*()vw{B0?AJD{P0)3q<MlnW@-AQo>OPiD^l9hg;G_X8QH5*{vPNZp9+o2BHEujUBDdeeIfDC}FccL{m01~4aD2GR>O+oAE1b88nNDC>XKk1n{O?P^{Yv~OU4<vIP0G?2sKo~gll$)!O8hXU<j=kK4VLB%kp^_=M!!u4HcAbY^YM+<c_U%Itc~!T(JTcqW6xt}h)7d7q!3--^nvOG^77qpI8)Tt(6pEb;H|Ja0HQo&R3sTO)d0=nFy7#$fymX4uE#gHpaJk%a3Y#sAQ>=41TAr7Z^bcWQw-(T*Vz5Z!43t!R<;T4NW(l2_`v7d(c}V5Z`R!_tC0(HfLJLmH4_P30ACLk#e|lcX(jOmk3uWzD?&vvREJdGTuE=@_k?}X?G>v2@SLf?WpqcT2Z|9~2!*bA7ObnwhYenCl`-4bay3Y#TBrL4_oc@%A87Cx65^yc-Uhw^}betUL7HMdlh-~u~yU8U*rGN=0{%ni-b#-j8CpTl%UCoGoyfP*U$8bd8?Cqf$$K|4Vid3y#6P~n7YJiY#t41ighCo33SQy`|0&tP`O9*~&L?>7M<}#s~;AWSyji_*<kZC3s(mK3u1Umj?w%SpvC`=@!#+2-$vadKNRnCFcL;9D6JZKa4btleC0d-{TNe=*O7DBUyWG*F|5^4DSoPW~XF}=k|hZVc@@kn5-?5v55mLzC4$6c6*GA?oiQ;_aG%{pl6tTxeNmBiIgx#@g=pYxHVXSCuP1VpR4RE;0^Xp>{M%W*ud?%}r$*c_va9(T8$H8|u+aIw(lLI+6zNu!)Qcpj>KNpY$EPIkGyty4zXyWFDKQ&HOYst|6V!f>GVm&=1K@C8>ArW77+G0G9N%!b|@*C85qYq3dF3Tq{8Skx>&{#%SouU9sOT)aBUK1CKQ$%%!v!ZuY+8=32)Un)f|qYUU|(cjI$**GnR?RYPs`b)D65h(mE4JoMebxB1(&^I5rz;*H6GMG0NrCeT(8Noz{q%bpV#ZOYOK=yZosPVy@0QpiQEvSkl^9%^tB666F?B|lSVK<IB`daEDHLf}cb@n1p>WafYArGHg9t21cM>o`zkxBp@4+O(KX1caLN|MD&wo7`W8wzSia(zJeN-esWs3m9C(qHrh``ugcPyZLPLElV=#{Fze0Q6|)zFq|@`yY`;VDXl`uiVnqQ$b(<1|*it{S^8}8s$ifeonch(DrSm#`S)<E4#=0n6uyrons!SXD2Os@Gp|S?ARUGPd)yYXyWC61rUCT77i*!ke^KlK`<>P^c}PP@3@v?{rBfcJ$;D5|GpeP(^y30U>y?Gwu&=Y5iV}C#xM@J)!~C?@hFws<1Ua6E^vualsx0r8Az#}Srip1)8#dJfkF2UFaxXRB?=Rs&+{uR=J2z~cz##G^h=yB4`!O8f=C+f9=w_t<{Bv259<IofuUaL7tjLU_~fg2qa`^kV~HY(^BIdpH3*rxU{-}w7C>+B2BgEvxRs#XzWBGP0MhN_jfx>MlbkAqEYBn$_k#Ex-f-z6eF3iwm`ABKir{U@P5WQqkpR_z@4hjB3Mc|I4CPaqftJvbT41~#`hduYI_O@FgtxxPLB2vbv<=u=wcsm{S1iv_s|%arlL@2Z6UJOmFz{m04w_?6-n*=fB)ML|JyR@#fE`T$Qz)S*3^eqk$}1gaXGQcp8*E`s5)HL+ZbAdCcB<$f?bUr}Tv<ZRX>;8VuDMM>zz`ydqTN2S=NKwwpJhC>AbMsBM$&ev9!o@;3oIBELMU{Z;8R=9&`03RGGdmGS$1?zyyYB6CsaAboBHPEQVbWf%=XJu71Ati6x~*RISyUi<1*bEOA3w>+SfTMl?B#sw~AsrIhmw?PbN&01tBH}2qZ<H@eqvj%YubHeHsck`!gnO76?QNVd#PNC>i4^GOB53?TL+<jSls7O&I*|bM8jum-O3u+)Eu@(van6n9%-1x5RNSG~dc6#memd`?P}B$_gZN-{o+a)_tz+Qx&YA^{BIb7J3{LI);>)opDPgI#K1hX6F!efV8>3XRAPtal2900)>v#ktES$b%xkcALnus@p`?MsC`oHR~z80J4yR<yNdJU0IIskddrFa;{pM|%E6z+50}gmjt3})B&Aw@p4jl-rg)HXHt1U8Ev(3VGU2r6GMiSKvs6Dm<}j-*N16XwODM08>zZ?L<sq3c;(5R2lQC{^pNa=~r?j|<^(=Xy-j(yPt3YL>*tm!P3jeu`5al^e$d^gp_DJX%%I8s_q%65z>@rXxmb3ycdPZOjCfu*omQ>%w+lJ7hwF}TL1?*w3^8cb+=qDb#pcaqVcX;A(^Ms<HQdBtgY^PLYY2p?1AxNSHU;FQfH@fxi60T!q9)wtyy(?9kSoCNYrSUt8H`TtbxzU+1OYpbgc5F*~{MBIhvlh;qiLz5W`ccHMaWto3l~r)}uK<ks{lE`&wYj@<c}&2g{ilGkEJeAyn4`0MlnB9G&2Pu&yJBiRAD29~vs>@xW?(ES1xfE|3n-8<`^6Si16tU^I52vv_MC%J{Bdi6D7}k7Z_^T@H_y(L|64?7CkrR&dk&z{#X)n!Pz(P*1ZUlsY>CRmz^0_z9i8(y=jIo+Jp8xei6x2KrSPcLA@Tep0#+JMqu<AEoVrsd`ufQA$6}jYKAo{zPC5`#8X_}ygh7;@Tnv%K3JGS%HY&_+5Z&jvskf@&!f-jCAisPo$$EWTE7t-a7|K#1Do-pf&uM!OJhHO;S)10n?XYv}pj-HJX|8w&FvUP1{Kxn3T`qcWO4mb%&H<>qk-q=isz5;^^@#lIxTrQ+V|84!I?Q!hpB^_LklB34BD;5uhIusi&62FeP8%wx2mZphzhpr7bWQ!SX|-zOwgt{~ZL^;<O%uXuIW;CH0HUG0!JIdDP3FpW<&zx<ldkys)Ci_@l(S>JgOXywa8_p371fz>Re?vvLZKPAe{n!w1s8SoqQ>+sC~K^IOieiPAg9NQ+dIc<#6QV3r1yzoad3sZFrOi@e!;^O5}d5s5WR^=8ut7ZSu(dilA}D&uH|6G<i6CEPJ={PNRrUetw1=50Kb9B_BSu(A+0H{{b*2S$J%5LeTZD)SRdt5FU87Uih))F-*nPo5uA~Om|kGU*+7lS_darT|AF~!a!9{XN7Q-)bTK=Izh0y(qS>_q{y9?1CrQ6u9cd3+fpTbBeiq8t+vg0p0vw<<gsW)f8Z{tk8GG@Ee*t{@Hi0^7+J1-~O>MVHZ+N^+c`%6WCNpd$zPIH7k7yd^poy^vkWh^BmV>LW^G*S(xn=#gwd01W3-3XanS#((6Erhcicr+7sG}rTp28AUWAYlPs<VKOMKV#Sjp0b#u>~iFDul(Eh4bxLcjvXw2tp<Zyjn6$S%s>@RaX%_@~DM5ID1F4<-jLxGhdd?tNft{wDZAj0)YOBq7pT(HU64zS>Ebe^oezLc2<61$#z(rWkP&6bV1iPK0;_`&{F|?(UTkgEFNc!{(EVq@_QSJ9BSq96-&#8EBzg@{|ev#z}3V<ERuQxgjrvncSy|8;evT#ZKngbcH-?Zq%U`&#Tdu`%MbK2t0@CVDG8%Qh0^LC-eS-~5RE4GG?@KC!of*DkcIYD06MN?<j>u)zV$3BaB6!;`@|=WK1mN+&%ATFbgyn~dTo*u1F{qA#Kop_+Rx}IHD<}-Hw7sVvpci;JTWe|Lo#E$j(GTY2BCzQHeqnLRg_B(SAK*}utC8<j=n!GtZ6NH&~RPG=%lAwR$a#WRntp`Hc+aYF9ZOYB6?Vyq1OBMTp$1d>uwwhxssHaGgIJqw~%4}OnTtpm%f%y)Y+&v$V0AVz;y6F06-=uW7sC=ifRlzD!jTJLK+<)JA&psA-cHt2DPCXKBBy;;F?IEE?`<_uuNIPx1_SzS|b?RigjiI$QBqo@Sq6yl}V!=@~$nAQ~?&up<2W44Ey4s4ICU*w;$XJ3qx(d(#7=J$`f3tPY~`(7Tnc2V}O7Y;Nzyf;t=(HP*rd`oKUqgA;7W<cPfjDr`2p(aDUyoo-s`B%fHy*SO~i4>DEn=8#U)`T^PX<4))ry6pb69RFS9B_2_`UV~9G1Qn3e47U!Pywp*a*m0ulStQB^z<~>dtzI5VoPmxnTYj}vyD-^1D8Y_lmhI<&H{==!o(9Z4*cH6`8htKgG9n3S<Y+=izb4bys|LTI}P8qUd=uGr2FyYe^qH^9Cd1Sj>yfFvBV4_#vab-VZTU7EdJ=ga5Z|H^l-{}XbrrLzl72aJ#&Y#z92^nZFk~05+>?8h4C@+5t9M@^TjF_!wYMJ9_HKR`@x@+UKssxJMqQg3*WgB${hQ?*R`3=RRWt}r}3eOZdm!S`qnURG7#NzVmhW5mx9Z1p~CYjYtA@<pq3drSNE?c_sRj;QpSw|!gmNfEj(bgp1=&C6BcogtRGthR1YaI-6Dvx6~lMVgHl(^j|E($X?WaCf0Z=}6nIpaNP%Ot34P4p1v%zJ&P4-8pL6qkFW$ne^-@e%Oc%N`gy!6^2AWFh^NW!mO@9_ET!vF);Ewyi}Nt!9pmav5WX4;l)8Oww3h)uj#{&f{Rr?SIN2m=^EJkI+hgt=QSHBv-`-O(y$+X=Sg1c5fdSEU|eua5>i0Pj8>mk&A5)WZcly7%1&fWP8qfNv`tmN$HT*qi}Ziv!5wfp(OUUZ@FlCLqlH8%{VS}#Jn}Y4p~bvMz9oV<TuQ`V^S=~I}6N9P!sI=d#099IH2WcKUeAYWX}!A>;f(Fqw?+2V3-PA@;wt!WhP_#0rY$@eE~qu8~j9nZyXqtYkdh@`$X3ZJ$m08+HFd61RW+*z4l7ToE!Ihk=tb!u~040zPwOXjP6?Tuo`_4AWB?HGmhEz8kqX(g~4FW%2=0f#aTubRl2S!eF&-Eez7`=f`k!(rZ>;x*((b^#G*q}l%}Z~yf&SL_{xb{C!R`uJA?~@scF;&Ed+zC%&dfr<BlXGi<{qyoT(mMH~QvDiyq})XaTLC>a8oeb#?{W*CKpBy1F@Z&=XR{*Ow>2K<+C3*G{Y6(Hn3M=vjDpa_tYi0Pi*Q&!Yowsg&&d?qEp?^;ZyxXRZ9=MF|*uzpdf7Q4`iTP!$rO@*Wpd^a{?F444>9eh%@Pfib^1oh;Lg!*Ez&PT}-a?GT(=OpHEORmO!2)!#k7j4$3I!dCcJ5X*M(?MC!Hx^l9*ce$C1#w?#QdOtzq-6+DIxK(D<`do%}C};4$B5gyJz#EtR7CdkB11`=NI_gM%nbHb>QO3aer;btV>rRS}KeT}Ag26DAJ-+s<p%G6<iO%K0GfNido8^HHjB#%hMA``}beIhpsBOWhZtC~G&sL@_Utu83E0W^-gK7toMA&KBj>DJEL6A!O8recRZuaKI2MrvvY{F^_l681?YW~CKU1lx>#sh3jM`Y!E4~0+n@WzfbCI^LafWz=mLk%W}{OqM5sPbUBkUiGf8)P;BH@yXc9jtno7Nee@m%qM*QS1;1NGYWcYlCvMcu<5_2t}VAL}-<7<8A2zYdQl`NiVjzCP(2@lBG{F*=Dtp>W|#+%%{Owyv2~?Hu2?*DHc5GC>sbgnYDSIsW8ziBT5M$YZjlBg@D<nXR11t-X<x4Q0Z|hreF;5_3FpZc~lesF%dN&^WmT-7OAq$eJTXss$d)N#SCwvG8q|x#a>}%iij=d54tVVy8KZ4<D(hpB%Jw*`9OI>fx$mENe|Z|_9U6H#^R12MBqy*QXND6PFhdZ=+%<5)Z0c5=RyexEt#y1nKpSRMHiM41*?H{r0`ws1a?6M`ZJ3a(zm&G$;L$-78HO;F{Ty?he1Kmp(Px)p8Wbjqp5gPG+>Wrf_UOWo!>R?7mwn}5-?yYyJObJ<aYeuE+_?voyQ@w=>#wRS{E0HKOLVhB2}$Y1KdEW3s2wQE{qx1iaclXCgQwHv$%`#rBGAhxeZTi6bZa?)n)FjdgeHgtv?&AGzmJR3zh?<0j!T4;mv?%2oxAw+>P656&K+n5wPF_%}mLMi8mv8Tb-j`CNc}}pwMDZuXNj2IbLRPBVLW^vlul6n@!IoB#ftA(CvHf^Ulv0W9R2#5~tjCX$6#6x>ni?rLxHv?8d#EqNYGFwlKUUh@|Ad@=h@v!Pn;8<4}r80LhK)Ee7yIFi~o#H-XTc^8wd{At0bPIkohGEI{Lgn3J)>z>{#Rf=W1dX7ycXIzoJ`M2>00zsh97e>3+8EyDSw>O9o~DE0aI0RGmb=pOTh8M?`ubcTW%ZL+LOPX_fq<dWt1s{i7$vSHvK=8iFKn9<ruX?mz8CDf(x?SG8g%XuE%8njqr6cY!8$eMblSi-6jYiapr9#h|Y7iuyav2i-2OyE?FkDqJSY<gwVHZ@>(N>`slJSEetDeJIe!SbK$g9^_vDP1_3-kG`i=KJRIw~bvdB!5sOK|px{<zH6((*PeJM(N#}5dun|@1;}b0(v6?RQo-5PY0hA0-!JB(hZf_fJ(Rn$UU4jA|-Zeqz#Txj0*@Gva3F~kCJPT1(4ShQcP$CCwqtiFPAq)bur@W9eRvF0iGt*UZ07eh!}l8Gnt}GL*|18YQDe!8Xxl&)rer)ik!K7wz1`7-1YOr{Op}+?mu<0T7EUS8~DaT{=*?c4y%S2-gD8KbKx@^q9UV@c^}@XrY}@4VtwohsRb>1O<b1t57Tmq*sp%cdrtV=n*IEwsC{_cysn2Rk+z7lG-f!Exzl6;0Pwl&4wYHc9`7z}-mdw=NB`CrwJ`q1r?hOf+pzT91K1fuGieg}72kk|dFi0jdyjnHkk7#@SGIZHce0N9wKZvg_UTpe!aO?Nt_BE&dgF7!ukKw!8|&E5`?VeHH`R{F)xkzM+lG!dBn7pyK!1l>!N$jQoiKmjlbyF+#@d7C-4zp`q(e}ySvAU!jAH;KUqXM*&Vmclbufic`FYAg=CUZgtp=DIlz8Q&Pc8XCi28>nBjfdS$i&4K=iW?U2E&{x7s2<}{boB{cx9bCZmWGI+r8n96@09J)&oR8Qh7-fJJ>;XZI;(g`s{<<tB(lQs$i~ez<Lgqo>g4ynQ9Gp7A4f@yQmy@o0}@(G!zN0PhW~YtGG(-*`3+2(nrE7kvLy*Njvr(H*P!{e<RRJUl-;-ZYCT#fdowwMsrc19zq>85B+kl*(^FZWTycoTkZ0~5;D_wGze;Wsu}EVkC%~NR659U;|tmh{%LsUFgGX)UoyPsBB<A~=>8Hm6cB1VY5J588xYDFJ<bd^%`({Bhpz#sAp1sri<I}_&QaAca)Ae^6y#wnPgo-xe+>|yC!uTpAL@}ebL1~3mmEQ8oo^Ue6_rZ+Y~qo;Cajt<WMj3um#f&*>NR2PIAk;q#--L2aDqRF6cZ0qtAqlRryimIgky)%|H&Z58*Q}T38$GEsjD{T9Ukf3Z101XbXKUSu$!2t;rw(vbEwbDwf7~q_YB|4mnSCrZb{E5S+?yaISqy6fAef5MK>v7nJ>O_0-I0cqxGQG{X9X&F~t-=siiupIkChC&7@olafQ^7-D3%kzYGC3-qS*Rcm%@4j^)$LlB&W|^pC=9wy}uIR@3&u^Xn7aI^)O-^I&OzgXNaQaZf4q1|h~9Uzs?C%qqc7YmE&F8Rfy)ErtvxD>_!Ys)#tRRadBVrOR87k3tg2MMV}1pzCYm+!?e`@`f>oK9q>b@rGLS#-P;WE(-x(w2m&V@<x=J)#gr$F8k|shURiAtdBKC9JYd}4Xxq33L{FfYkEWex!r#XAIj##gOsiOy<C~fLk><@_mK@dwjSYuuVag28@DZxzZQWI-#p+&@>SeRb>3+@T>@=-2kF<Q!p&Cg^LX6c_&#}gIzxfT1ibRK>MB=p85pD%^h%?j|L#%5aJDaS9yITJHMYhwU{n{>oL6ddWk`kT4ULSe7s}Yk=AeLiq`y%Q>4Ow^5T{p-1p??*u>lv#XJtoF(k|>ZkW&s}SJG}2=1@2U2k2I@LAq=4T7i_PFuO^H#}~>N@XU1)*#ZP|c>5MrmM0ejw%j<elT_s%#i>f^X>pQjoXwHxmE8S+3}2GAr@RJUGM_m3<7|4Fhm3n2EFfN%xqkjq>yYfbkbJj6Awnm)K>I@2%<b|7n6X`6c4oVT7hqp6=HIwU(m4SR&~dvLzx2jth6JR@*XuCUfdFguOjxVwA(@;rYF&&S;zcE+9vn&?VTN!?$31v~q>pt{&L8{}a81+yv4Ez=U9vF_$T-?Owo!;Vu{}ag?4q0A{BG+|uL)6TZ$(6<W++8De`^@~6o!pppiB2^+$<0F4#Na-vlgTZj8zaAMAcAaUhT)4Ojmk4%omMnjkDfmi0w4-z!nQ!>0(p#>Qqv51~tWM&Bot7B2VC)HOQf$Cf7eYXBgD17;4rNx3B<b3t`e8Uo*%y$M|geUBbuX%x?C>XE+OZzQcb2BRS)O#J5Lvpzh_9$S-4?Aaj*$J+BMQU0L`XNtHFls*y9)(J|M{km>5puGob?J()6mJq|tSg3<3_!xdQq{-9z!nI9b8^if{=sZwJpB9w~#A9CAqx)<06^PH==v6mkxTr7r8lh!ooEUQJ2>-4`-@;f<Ey~9m=Dd@t@HTzn1@Tfi+Y{BXt_wvm*)A)XI$#&F!(Kylfna8~kut30sGijV!eDe*z@nbALKv?c@oH2{gQI65<<5HrR5Jeq|rknc)xycENOQme&2l;3`3~EG6;aVgw!y;olg8W%q!k|@&$mC2#sh&e?S+6q1Pd$39)42Iu(%4RNhd~O12MRA$oivJx21XW~CyDaHTM4EDRD%H;#-nwNe;;e#lhe31GF0-B>Kd}(B)#^dbO<&Gz93&dGP8T0MqLhPWFk03?wRV2(j7iBguzlN9_^SsV55yAHiMEti9aOAW{lWw444miIxB&Da0tnX1Sh_{tMsB!wDWo19J3oiEQzD)(?3>#u2OC|$Ks5kHGw%D-%epl*ZFS|K4!kRp`?5p!8DJQduXwSVBkygLQkH}2nJ{xX>t#kn_Lw&d)(i4*=PoD4gQ5-Fal~&j{RDkTqZIT{2!cuaJ=2r41bn@!1BD(Gn24Lyq>a(F!aH#?@24Q6<TvBYGbmtB$}twIFFa%1lLDXI=J6!Yz*CvmK?^JNOmd_k??^Y0RT7Xe!`n1ucQ;Q_o&AmM|^yOrFh+U*ud#L6Ay*7>zG!{Xta&C{qItGjUNKx&(KL}=j8E1N1e20Pg9lG{Lx0QY<Y8G0P@^D<~jWT<U?IB-{(0;|0|zMgd*C&<~59mJvOiO4D`%=Il(x&{|mUfQ_ORLmy@n^W{-QKP#IcH>tkVp1dw%z6ITk8P|ihGXwSmeS?2lQW5v_U2v%K$*MX#-5&Ouv9|<-y!MT!7VGWvSG<xFC4<bvME?*7;sqzaqT&h!=Y9X^hbz<hk#t52)l`G!;2NzdHf|quW!Rk&Z;X><-G^Zrcnq~+A6(QoI8iEzI7P!!1N)>VRK_sdXVSK|uTK~tsj244?+9ab;r+<+nZq^;mq;1qK@(3$P)ztsKJW%wenG|jw?)fegS0urg*Ou`!YhP>$=~9F_O^J<R;J7WSS>EiB9h>02-@NcRm2IkJsa8iWocnkPaII8Jcd*3=Ryb74Si%_sGQCwi14QFckL?*;P`)={7tXt-ac!J6cl<7ODV+!cdG;)gv4#aUJ(A@nMH)l=YKuMkXJ$a<JT;MfuOw%5mGWUEvI73%k~0g<R*4YNRENzVK$$C@%VyR9MiFOM*rIZs|6HG~xGTECCamP(3));^c6l12$d&MVX}NZ>uc?$!^|FQbB?aJ}MvUy{Yb@!6$zKH$Sbl5{ZcS0D*EXknL}2!~RFD~MF7=Bxr@S!3o%yr5Ttt*8M-E%f<~9Q7xwac)BU}lNtgBzqzidu}f?b*Jy8g&53@|~gRoS`sqyHZ^hx<mRaQTI%a5|xy#(Vm(x#veX1?#;Q+iQI^1$(3#KvR*uw3Q8((rjBVCCs)Jjz+&fFo2#2>snL#Efn*|dr?^R5LKYg)`dQ%?+jGd10LQ@c@y`BcWZ3CJHCpX0eQwdUS~ZdnbW7xsZFEv6C4^(n_e?$vVh`{sO=`iF%1NITXbd(AHY1ip~Y$v6_I;%moc_U7js5v0K}e?763g5W}YuA2L>Ltu2boOI56cBa}{RWIhMadY1r;2y@4gR<{2Z4I~XeV)R_M{kPuS`WXngf-@<_Tt!I??oScX-xQ8t^XFmvd4IWp~cx$2_nIdtXx_sj?8KgubtW>SVYjLj9j|UHEYJpON&G^!u(S!Z~$;*WRrT9;&MqXbKOSIr7d}5yXh`zt)Jgz`Nx|8yEeX3eR#mWZ<E?zD|trEv5p`8cU3|vvltioxSCZPPEwpw_|X)sI<X+xz&z7>WusH2I~otqPyTU|=v%*$r!^bCn7+3+GCT@dkzvZ}>3-!#z>pEmS>p`Mqbcz&dj?6AeytAI4OpcJj3gouY25(lF0Ulpp7xi9aAQMOugV$wSQu-OBi!(qx=4$zLGlfU=CQxRz>YsvO#Q(O}RwtZ%W2$${aKb~Tc$KT52M&Wt0EX21{4TL1S=3?Fic3Ca0Z|5!Xg!$0IfUvpiQW1TS9>s`~As45sO|j$}{;m+G@fKg9VCj}3RPIJ=3(#}JMS~kF?3}g`!sHiRosOhu@LbOx;zz3*9cT~TUb1qtYWVg5hxx>zm<Wd`et~Y9<+X@;Bnt!zTLbhBsfUOqNto^2?3@qw@R%g1*Je9|ERzly{peb6INHV?h|Y(M$nAqKvl2qT@mo=7tS?Wwoq*nD($GX>SL!W%@Oj;0Dx>IbH<nPiMFF}-^<t)w*97*#t_}UBjde@%zgc9&W)NK{EEFh8v#6_nMfE~K2h5IRlix@hX@%{YASQHVT$%K3C;}NO-Sb2xq9{EEE%h5<Ws-&X643CNE*wy4T)`Gh0&rz`WD_G`u()Zsu14=6*5chK{+YKjUV8Oc20q48TUFJNCX}-9PK<U9<|w~ZU+zVyE|z=}SQqlU2c3O&&8uRxEEE{$f`>7uYIh5(8D(e!oE#A?KP<%^V;qS4elkKz`31AAAv)=a!$lv|lGHitF$Z#t<+jSWyi;O=DX><<HEQCf3_^7f-P-?O9>3YQ>1qfh?EVs3kZuUmjL5w#N4S-);~)+HK?&X0QVM+nAT+Gyc<Dw)aW2$>z>3uvUIl<;6yG|FT?DYqc$U>163Y}@9g<C#7zNDBtXmWbMbklw?3gh-vu75M=?;%Na1{*rRbOL#<}sUC|5+?o`6Gy=t{ZT3tnl-q7ZDhXEIW9B4bYqGrcq|k`zSk7!LNBW%zHBIe7RomV1B5EbLBRg!no6i_UwZ_N|NlfZo+ICnYn_iCB-T!XqgX#GO6DPD-`N3j!HtBZBb>O3olxxR03gAv1ivb&j{Ant<rS^<y1oxRZkad+U^(|ES&1q#J?q0d9osh1IwLV$EwadmiS1D+^O{DKJCJXwg!hge<w{Xm(^fuC_XO!Kp(3}$%trkEsn8>U<IJ#>8ZCC_v1}FaSgB%#{~&{LGA4nw(E|l$=kf^umcP@Yskduc$GE2y6`)WPP@GrTeAaGL6v}#*)}DDlg7@+d2Bd>a8q8S$p6-xu-pcsD>~~V+DZ@RJO~U<Ww~Gm`+quA^=HCT4WQKK{5hWvQ`22G%xG@pYyz~@uUn>gy_oF)i&L>`uXSO!zZ;091-z4p^NE4W&R-ZF5Di~)2!)G<<x_l;_nk5n;i<^hxbqa}>v*XG2j%F|RcDg`q4Q9N>5gV;%ETpxXO=2dh@X{<slUQ$7EMs9*g>nn8A1l&0Je&!THUn=jPVq}CC#*jJ>Z5v(4rywqsBkHRRyu+--xb&7Btf`W0jAtj=T=vIn`*yLl$Fv2USJ?zus*Kaj8w!*J$Ce?59dVcP$Q9V_MQ9stl>msm>;<4u)i~nU(YG{ew?38%?yxPb@Vw(fiK@)DaoW2JZ$Ui<7ZsPtpIbg|Duqm;dXqyfdqR`6~?sVvhl{w^n~Qc=n_*fx1dV>Z1X2fi6=BP03ILiN3#BV{SZH(Y;1v1RV{T<T!$NmXrN1d|JYaf1*E&ec?DfZVGe;#%yqJfPmc+mu?)(@FEMycbaFhO70*r@LJr^aN7Vz%NmJ{CSyEvVknqYO(;y<n4Uhbg7a1b7p|mSzY%u6fe#rTHHD<<8}Lf5e2lfg4rBnrG8OU|MF`Q^X;|1Ab0Wp>qWWWNs5Y-}Cbn`5!6&wx(CL)WjZv(rhD8k6UTXvha638l7H$f<v&`}*hdEG|f-K8FK4X5?qHC1PWy#WCmJ-J%<%%nB2(8&t@M5JhB+b=CfqN&iCk#-D{<!Pa%s?ca=V54Qyq()Gp+85vAw2$qHB2JpR1vF4@v7t=jU|!xeCWtn(wj~ao6G0bbXQ1aW)<B`R6XePAYx0WTGL^X9GaUjwvBCn^{v9w$`L`|u_V1|e6ejuHy_gq*kAvOu7KnT(^Rz9wlaREHDyP@2YzeI*lEe{20oBqh{u=hZ>D;C=Q<p6x9<=l%M_J)Z~VIkXGe*KZEly+%b1G~I@jrjYiNjki&%Vll+>o8WRVd2E2vm`Jsks?@Icb48d{)3s}RXo?^py~*%4gTG@p?^#D&O#o=*oiVy(?Ym)A!K{*6FPu5McMeR1DvRZuB%tb$>{UsvL?FXTV34XT+#Fo!TVN}}qDmrpt+u}>|*oJeY<*%4JL=FJheq|?#IPMa}=HlK!_&9K4t^B4|Hafp?bkq1PzTk!LGjBf-S6fLeARR)(!mPH?$JesCroof@?M@FNtK-e22g$C>Ll`2Eul~r<$UzUNS28vMMiq>D0`225g8MKYdxuUa}RIIFQ_tF^95?!mV`CxR4%&kc4{j_QPqTz`QU?P4uP3SP`RhTX)+tMKJ$NR`CZ7W0GRn?!k!im+y>Cwu{EIZ3-<#$ztta*7bPwZ3}{(+SVs=lqV*AeyFv5XDjKH%WKM~TMWYZX{@a%WFo5@SQuaCK%FA^j?RJ!;HEj1)&4(n)FJ=rWKlAIAaBI+d(2!DzNAKjzIT8agyfSPeC<>phJi8Elc+zch9)IdAy(%4v0td6XLM+%|@+2l%aqVOR|Hv;TOqeYOz)g*E8alBT$H#+Y$8<UfYt1Q5UNY&-b18i2CcaexVL843XN>AV{A5e{;JkL=~0hH2xps%l}F@&8UjT;MN_D2%9f)F8%0gE1{){@&zK3#`gx2cD}Z4be*>uo4`3Q0e>2SO%wOwX75bx0D;J$u+V&kNp9~EGIRW=0<^&_&%l7C4O=Wuc-)wwRAd1F=%3-QuY18q!-87N11*xYS}8GM5Gj~d{X%#^IQB3WW!g_iyo31qNc!yQY4jN&TUPXxb`m?579tNf%tIghdJhYDFcX%r+}tJ%YM%Nb7v7k!AZ%8Mm0wB?U0d=`QC<)=N!*{(+u#0SH<QLPWD|Ho|u8$YLJWS!+~VPh3^L9wMG@Je=6aT<3_f);wvRO+vS4SUK=kce}`Hy$#1(qY=ZQ)v@Muf$~A|bNyQWivOmw@Fexy>e8?G(n?eU8rF$@17K9V~Y_<MP`&TMLF-=DhSUUwMKaRu<oQ0s+fyN8nSU4fwDaP=>Kz6Qm;8~U`Ke-`;PueOh)aumRz42#CpZPU4=Z!dC%SCdlPO_w<xpPg}%GMIa$~~8%2+V)BnVdz}LIo5P3a0@ar~g9iO0s}|{8&@aVO3bD?H5V@f+9<1h-NfAPq{{=jq_dN61Dy$^kVItB!TY41>}ZtqQzpdCVImR=DM;XOrQKrMVx?c$3Q5UJ&hiwO?eE&&4y7drduo~->af$ftjQo9?A#ExuE(+JvB;}AYm*3XMvbCq`8luC`d9<qbgBG3>;PWTTvY>+s{-9;0YE=9ngEU=AzRhCR_6wlwrOYU_lg+KGZy+U!JmoP{kpcJ^3UM-x|5VW#Jj(2Q?0B=*GbtnqAaAE9T5lFBmVb&ZVo~z;7korRcTdp_q|t2vBvgP&dDvVKoY9%uQm5+<G$|E^>WDodC(Iw*5B)4Er_4=>@d00h+0-95^tEI2`~IMlhtB5ruFiB+CZ$MEDklphv$&a(=F7JLbt>d)fTdv&$q?N-0HtDN~a5cEUhi6&%C?y#cZT{jAmf$?%O9`UpGZB6TddXvw>54afzgae@jCssbutVS}ymPHI{%B-2}u1sd1Y(17icl+UyTz!+l>2JOeX;eC3#Hvu9YDgX|t(ARTvR+q_Dra~#nNt8?mDHVyLV#8~bc_<mwhfKxVR3Jq~t_)0dc|g^N$!_Mglq;i|SzhK&MgfZTWF8How1}&eEHE=IG&Hz*o=qmxiFcy!Ehd~q{Fcl;17Q32@TG5gwVs3STeX&Qb&~&Mj*&=73iCsW+`pvtd4eEj3)7|oD;xtJ*`1ALGnEj1gBS|u-8X-EG9|uju%|s99G=VuE1OjW7(5mT4FWa;9;{6~6Hl8+nEu_?_wkrRk*B!JC@L2MT;NO%aGgD~c4ZmiUV$BZmGQ;P*P*D&ayL>)-@8?GJZ!)QHjx}?U;@)eEt;@DE@=|iPKt0H=bqfD&Jo*OB^7MqF>y4@31;e>{w>>d;eaa}@6s^k0HO<W;bcCnJ~Y#Z&GhWgmcyL<v8DfBMW~J6$Yr+NnwD95y7v6NWcRk)T3x=Un@l%2S8=jR=8pA4%G&MHIY;iO+|t=f0~Em7>mS)(M&Rw<e4R}Lo1~Rznz}hzd6s!8Q8*|xi;^@H911ryilTWKpwK)N4y0(1!n4zBI$Fe%bhZnzE_11)drK#tn{J<NN#U{DP{2h&DUDk{y1{QwGoMEw9yHm<ZEX2NZbw<5Ex`O00-<j1dGRhoHq+N3LE3LFK~n!TRqw?^S7q~T6eOjUQe~sd*MqB+9y6Yz|18O3akW_ZwQa;5C4E1XhiWv9R{mYa%F9l|LAQpglT-AY*W9iW4&2L>%c+uM#Ir><Y6u5STGs@JiVIeKz^n{EnPn6hY)9GMTejHjBJPR>Y-pN>=gB8C;KZfkSn)z%pFD{T!XujmiUd}N3T>wrc04s<|E7SgqRIvGXX;~Zb%j(tvc6TPpL9fB^zJGSs%;<>7Cacd&AZVGri2Ns7A&MpyKq9X6#Sm~9-p>CYWx~KXJ+BQ7TTQULi`YoF_jy;#Ur_LV!7Nx9`FAUH)d+fWY>)`r^u;{Z&ybiL_@fVYoj|1DRQ{LuIby4o9RR)0m&pXam}qJkw`ex!>}mib!p$Zv0!R0_!2Cn!bLSzO<%Li#*TfzsrL7?a#n^^`yt3N{a~O61(&r^X=y4dQc?#39G;g`$@3t?!ygGg9&|WwMqbSf4~sfBnN-X{;dSsqd@_l>>(chFHjiFvGjnT^XYb!k>72RT?v!y^SO3{MY`{1jbm^}azl4Hx*AJ8{W7bZyO!Vj(c5;Jm*N@?1VWX1RoV$1$&UZ|*q3o(P+{iaMbC^-v;orv6Nv{7PB<v)X>M?&2_2o^>g#-p@5EF0B%VYMDbj+_Bxz-|+c4p|Rn^mK{o}Er|D|?kpYJA<;GizvT>|#R%@8ztpsZAt|-ZPDF?b7WhID48hADE1c)EJ98mKaOsq($v9HJj6yOqr}XSX1*c*iOgvpe=yGNtSFUd#Ne-<{o?dj%#|$*I0UhI{^UQ(av^s%=t~%*s^!MkA!)x!i>RqCWd-91qKV;X4aJ1g9WF{I0q6G$66ffNzDX+f0M{>1sl-2HMDAod#rPru4Wi}C#vs_l~LMr!au&a&Ps%H(WB@!{ZT*}D^r^3l*!OZfepHGNfi)70v8O0vUuL+Hmb&~lev1P{+YdWXI|{!P@APbw*1bPA>)Q!zS6LIBpd(%d9_N3&#A+oYa2llk33B^A+|JgYF0c7$|*<h&R&RL`WQ2`-W*9@=Ga20Z_{OEuNm40I`^_R_o|R`q`KC3A&1JxyrIYyAA0wW&HuI6{H?qmB)43b5cD!uIz%!ZVqGCsu+0|(r=pa-;#b->NX92KZv9-FYt=FPCjsT)3(kAJ-CWYJY4^nOtE4IGW;=Ck8>Tiq7d%mUG1*!Ik~<8XG-OB12p~WVZ@l?TA}_Mt+!+t#)<wQhdoFZNj-^hLL+3v`Ej3*oq8qc5d~3ShO-VBLO9l%h3=$($sZtTCBf>^d2lzlA9;|yJn1cuiIIv8%0Te|f95m6UI!V{hxpI_~_Xxrxh&?yCMd?r^V&IbfC`#7Mbiy5}t1Ho$M06pi8)-y&ouSucj2+yfSB^wZ;v%l&y~o}>!}BDROT#oX$?D9~F^wow4M;w)Ta}+pXyp*(7_zcOW@}wDOvZ(W&t@xGVjgpKo=3t!!jW)^35n#;wPIWx$4hFM8iu8z;j#g-T);q#3%fiM&jS<%?RhjJkM!v{O`izVr<@T9QOV1}P#{J_j0a;uWkFDt<sd`_lMAdA)h(U2K>_nn02mMvk0b(-Os1$w$h;4eduyO<_VRkh!qGU|a>Gdcai@$1hOYgn_|!}-Bw4Q<M6Rz`yN9_<XxbUlJyTn32eH_*{bIGamaQUGam?BA-|)Xl@cz>)8NA2ECG)2<aC9uT4dpHEpXl)9ifEo>I@&!cix$S00<3d^1tT}kgabGzIA<l1C@mWSd~1dd$AuG4hhmkzLV7~W2yi*s2}W;4E65c3D719%&<Wzr#Gv+a<5C*HxbPCzR1F%jaGc-n@vr=&rot{TcKh;jYj@iGc+fd3lYLF9rq87b!~Xs8Ds0CW_Yvt1r!aIRji_^eq>@IdrP9b51l>@IeTFY8%@Hs>BLMl^qu9z_AU?CR-&ZnqxI%wFoj%dJ-XYvKsz$Q1dI((cJpz(OP8oTks~<rBg(=pV{3djOI_b3o@Fzy|+abrhc{kY39{|X5&=Q-#e2yx{=>e-XqKal%J4edN8i`ENd!U+hMv`U<;74F{-}PWPUMO19oMu1TD~OKIyvhYc;4+6Q6S1rRu@kA956U%|d$-O)A$`^Y=$2L2U6CCL?xsrudc&-mgMm(Afo}G`4l*Y2c@K<6s88bt$c@P=2#)SciN*$H%;CY@0%J#`-*voQGa}J^ZutDueQl2=i0-@9de6ckGE#r<(1?k64=_k3_#SHIDo{XOic~7W$>op(#9rS&4nbLPk+?ik+~NVZqa$<2_#gqkLQ87Dl=3RKA*ZFpL#WvDd%A)iUmAbo?2EgDz4NJTJAXJnen3Y=uao>yG{xR`RdQV<1lqrFXrp3eQa=ZQ<JR}&PQimw^-tD*f<a(UT4DZ>#UK2{!tNaD(RShUfyTL&)Sxh3YKHMKZh5>OT=I4cg#a12?!`2XfP*YH-6)Tg`}W}ul7e0_9b`oPpvb%oiEDX4VcpgRe#Rua9|6xZG#P(lQsYD1-@hMP*AlS=IOX|BVk#+m1^N=>7@rniNXF!S3c-ltL=Uq!4fHZBS-&NJ_$>nejDb>*ON#T5NWCL~)&IeOpq;HzHG!UZIJyv|9UOKTe85C7B@T;-2KuH-GEQMT(@Q~OpD(OY?}b(6R<hEd0Uq(@zW#89!7W!$7)jsj*Aiy%0wL8=;2*8@$H-qvm)DcBwV}4;!}t%u5y%G(x`liZ^5Y8B_5(!_5-5o;Q?kXled-d(84O8v7h~0!L>+n9mmb5sac}|7yreLtTa_hxA28Oc(ApK(A0md|F^{8zan0;|4~ca{z;RLoJy3)|2zd$H8dji5VFWh`C@=!v2&*a?5=n3ii)nI>B&luhEL(sYlDn}gJZLPMJXD^GmedmZ&3N?_m6hNb|3o(YxdlXw{2v3&Acs>EPWHyl&r1$QH0vyrRILqQ!OBu-e%Eb=WWV`mzOvO0^+7uwXhAR)c_DcEy$v{FwOu7~jSM{#0JxEwT9g=jF#d+-Mx2M9(-xM-6FZXNPmk*;7an8UF!swCaJ@D;LScyO8RSQV^w;+N<dx1iX7<Aa%ICUT9-Fn}m-Q$FSOt@i)Nkq!9CX>W=w6RX4|KP<BZRsJfe%R&^vi(uEt*oW)0c<aZ*2bc+1acqzw@oY;uL3v>_wqL;x&WKsT(-COefeoQ6^_bR(-nQnbv`fm;UVP!y{#Yg0m!TTM~lv2!Qmn!=_xk^45wrs;@W+-nc3BFE^G!i#xBA;_4;$1ZN;YaQUU>tK#*BFvIU>H^7tBB_l}z&LW8}SP4K2mf38bfIEURLNoXeIR`ms$z|h>;Ge<e?k#OInO`rycRc7fLqc)6!2S=?j}RX%uC^XP#EdZKNsYX#&_feZB?0AMI7gtKPuV`K#mYWyv3?vuA+%?#IZ?5~#6L64oM#K|<tC7fOa0%h-KZ)DB<MLi8GETOv6dpmSC)usyVzKQ^qp^#ZaC*nup6UgPP@V7KyX4n2NA5H703umA)6M&)_m(ZKQ7FD#wV|;*!D%pxDn($nRhZHy6Zx@3%JxfRXSiaHDTL>?R(tfECAk^Mp!XS(c|m8rvSp-iGh(|rLx5)1yCLyXQmHUY^fHVv%q<h%>PSu)FC%3=TwOh+&JT2&z}rb&z4V}b<tBeUXG6Ws?AZL449v-Y78r`Q3PyOESJXQ3z3CnLxU8&=TOpP`9-SK0ay$pZqO=+L#5peKQ<GI;wPU&GJR^vu_KJVGflT&S{G)}Ft6b@0MR@EEHBRJY=!YWL)n))$$l0LE6Zp@cS;C6=Tmb3ZMG#qP^Z14dKuR@BZ;vdTs}aybWPxbSF(mW(swC6TMAGXjk&QNOt*~Co;7|1LZ}d;2{I{FLN&<{NU3vLCfXEQiMk!_xJ=Ws(GsUqHx`{WnUs~GRoH7Q9yg1MgS-ANeT;$Lc=nO8)Ysi1c8w_wzz4(}8-W~vI>%NZBTUAdv5WA;W11F!N!K_GPWk81p-wkaNGZwPyZO<Mf5hO_nkWYOgKe;#k$0;d6OhgyIvP5}wxc-MRy7~W`0B=y`%F=xD|nVfa`)*jY-XTDh@g>NZ03~WXVg_xIkxFR0+_D9J6XZOD?#ATD~pNQD9IEt9)YBAy34~0WebKmC1j=;jrJK)x|bANa?|q@mYDL)qb7GsQA23|@C9V@`g=R4$T`zpKO5A8J-J5#tv1h6_ij=ufqAPiDo%XlafeD5TmH}B;(sC?SdhTAOCQ)?n+cAGOAtN(Jd0}8FjjZPso)&A&?2&bGHvmhwPF_`0@@TS$)6?I*zy{-PaA}VRQK2Qz=#q~%^P3w^nNjx>M2Jrv*z6WsfkCWAcS<dt|f?5p95(aC0~6oXmiG2sczPbHwhpT(h9<jm3H=T8gfa3-zhrm2L_(wj5lSp*HdM}(U^LiFsGgHF^v`Ek2zSl*{m<gZ1qc(5=)?qBSc#Z-GzBk_wl>bqHoMOcOzCddD`@A9rab9fKVWD4D4Nr1jU{dR!9PGG>Vju?i0@65UDN<Ul#|66Ht(yvf96-2uZ^V$`3av!publO$^l>Yk=GA6ydoZmK~rf872b7=#BzYKtS9&PqojQ{m8~1-?Q~rs@0A}A(%mMVRdKr&ea42%#r@%6hn+LcRavcwZl6oQ)HCxkA$$C6#)t&nH-*+AHnlviLxJ2NSlFW_q^iDOQ8*E{XPtnx+*fopDgTj=#mQTAJ(k2JcjKze%1j@p<5gLBniCQRQ@Bnorjdm7-RXm^t6z!iF|y%eY@hM9A=qH=hCUdQQB^s@?>ZtTh~I`IR8@sGRl}r#kVmmBI2!SwCQ3v)SpyDnYAl`E>{OIPx#wIVNfTJeIp4*D<$skVV!K@nIe-(afP!PpN^=Jd2oX|$8LasCuKGFbrNJgCxCnR>|l*@egtF+d?A{O7w^(YI@YGdpWBHq&gO^$1=^et2wmx4!)=-wt9{ydq(Mj4jwe}HD&uu&>scyxw(5iDoR~^HG5=Xsddu|^@J8cgvbuW+PrDf7UN^hx`U284>Rxbg2lZ~f<LbF-m7)@S@Q_69th!=gt{bu&qG~2639pDIIjT&W`~wu+lgG9v4~z-$oIKAF<j4Vd^3)qoo|217?CI++uJ03{2>rD`24i+kz3I<73WSm9pW3J8NG5%2XP=f{DnB7+#Q5C2IWcXHY+7i6|L>i-swaQ^irC#=kA+d9YApIL&KaNnw*UhG#lPvw=|7wtN|-OU4u~tfpb<v(OhuiGBh$R~Jhxv#AV_F4S{DRbta-2c`z!V-uDURQ_hq8+^<FK`t}fN{g~Sf|q)uqGjaT}<HGJ3pK@Emrlr!eMeZhN>Y;w$14>(nX+PorDOHmZf%iw(FN>4D6V)DS$`VO@LNbV*I;6o^%#9mKM!f6GQaD`DEr3|a25j8{T^W$xioH)BZt$tXh7G0X}Bq#ZNw(JEXVkB4fbY|zuE7gwPN^KX$->m6AtD1;z!x#^rBAu?vkA>+?UGI~g4ornG(i7}ieKqd}gSM*@&cq%D?Z^658hPf$#?v1sYAi{CT=eH8t7&j;OH|E$IkGy;(c#V<pU%)W^*7~b&ZztGFjA&nmQmYcX?J)Ea$i%HkAT#DaG)b0eV(r12cWBUjB2%4weVVt2%0=2%!V_xrXad8KitjJ<jQ_t|L|j*u+R3Cy`+Nuni+!6@3YB4(cx&IZU1bvmkU-Jljp5ZVHc}HSyPxgU#@&bPfW#+0k>!@oOgB;o=emV#w}up+koH7DOHF~XDcvXRqf1^Wq(M{$8m;p`FtD+-l5cRfeN{?Z{+sL2BuNUWF=sc1tYu-$%sB)beAx!PCP(Gsh{J+=>}a+D$fS*aKnqrpmd72x=c<44m`gzO+gGZwby_lEL(0~m4f|5ZCa5b84<^^IMZA*@6D+DL1_7Ov?Q;UsJB2Tx#-x2u--@@uJ8l`bw#WGO1!GItzOC$Tsfs#&ggaZ2p-l`WS!ewC9JOyk^Ov9ZegU#f$Yaj@!FHE1=Q<)3)tecfbV)lfcn5cYpBngKTus?xpqc<4vyE$v+^{yV@ooI{Gb8GKa+YtiVCh6!`Xh~OOWg$ofR9vVVQuA00T<;PsmLZQ_kkIqK#<FAtxov1TqGq<Ny{USKP}{Six*3NSp0lL}7fk$MmA@Y2c;p%Rp-T^slxzf7kW`Lt{uWo^cUb&;O;fDzC0ef**~{+L$IEa!fL<)CjZYvzyYBgwA{VqPJEi#w#9}<@(41W6EsoJmFS-3{4_4sVKcs8?K~G?SpSEUfxWZv?wx1@nn*;HYAomioAc1GN1fvhBM!RjK?LY+dyWPp1D!r4v+UZZmvG)T5%B;qhSPD|JS1A?~IGF_$2~(ct_iZMI+5;;ssB17dn4Fz|xu^V^*PssF7!UJ8H=%8=Y0cO-#IIXjm0KLS$~sG6Z-;&^^>MX!npw?vZ8yPpNG2G*iw*f4{neu-bjt>K}vg&Sxf!SAy%+?q0<@1H(~zW3VBr&0ZFQ1b5&Ny`gSwelySqr5kiSx_t)Xxl@}|25l;Et?Y^uSEZiKO<MNEivR$P`?x4m)4pC%9-$*77>mV;Clz31fY4Wh@W^pi1r^E<4aID&4xu+Kp<nIk>xx#JnY*6s`_ILwf|ILvQs1V$6VYqH6FY!^U14`-!m@UU#LXd5<jykX93<@q_4u$Qsf5xKN`D1;4|4vtoRlhXS!Dy%mzprMTcX@UxuY=To;l8DxWt58&e91ROFL6;>|$CFGh5-B)8cIbIoh5%36r+cPtfv==(ft!Ej>!>4Q^^ttCB++*$AQW+*oajH(W(Zf}+*_oa9BZK)a7kW)Z6~_DfV@S?J6H#M|kovdLp?@wY+<dENqclmc^em}F4q8pa`H-ft-oFA1v&G%!{*nAzM-hf}_~t1}l3Yc^maRdtYo<lSVLgy5n;!q756o4FHy#;Co`0&Gm}etGz-q;(C)uf_kfL0`LQM9U|Sk)Dn-61|>IB7l#H$TfZdKx^(KE(@1~;2nK^R}OMH{}e8)OH3qd0zN!;heUV4fV-^cFFUCn)fT)EpiPf*@sx(5KXKwGpY(;cKL47Z9*;e6o`|@miL1G1B$E_oyv2JGAf7=b;)$Dm`#VTC6*B18_-y|>yW0LfW84ul#2liUfWYk}VQ}05t>0Z*t!)A0jMq0^$Su>WNpLL@jNDRV{-*MVDhg>Ie=Ga-s)RAs<}}49#ik|20w7LjT(yJW;GstXV8j%&tPfS?6?v*DK#w996(2m*8zoA;-k~Kq5z$T3{Vp*@#nodbqMW`51^3EuDA6CJKrwJ2ra+Z!e7VU3>qI$%YI!5nv*LCS#=whJGuDWgd5`8;LKuh>))d%<n^J^1QTm*LJZq3&OHVqoh439w#lxeD95N!H!(u}d{Xg~kn&xH=G-Gd`y};VgY8qIvlbHTAD{syOJwavfk#o+vo!#<dJT=>M(MCQWYb#RWG#9^F6^M1^DL@_5p|C~Q1Xk8D4LyYD)OJK6oNKJ!k6IU}DFZ3XB1SBTtZ*tdtsy-O6fsLXzg{)01IsL!(4AlMAUfVSw1Yp8ANpE{|53a>6O=Wlg@;3+3J$?p%6V1L8*hd~G#PTqLZ=c@S+>()Nh47SdRlV>kwMQD4$U^Sq(AP_+Rpsj^0vFMsYZwRXgInaY`+BKZ*dUoHn<MlsJnszGsvCI_{e2MN;($Q11Nn;K)yp6FAEx5BW*7s0-ta(&6RGvHg+M&ka$rv-OYUw%i<_?>}U1=-vc~BnmgRX?1Al-riTqtG9og89-c4PZHd^>e(Y1TWJX!QFu-kI*VRIAcw^J^H<yxMj2kWEV>YWgVi@p75F4Yb{7QoUTjb7BeJlwXUz&+qbv4svHOiy<MXP@THo-_WuGtUoW1KHQGuK_ah^cx$8B~gTBFK!Fv_`lAF<julwvrRq!xcnHqA^tTReJI&uvTKO{6HYbnUxNZ;&2owxfLhbHGkw+pbtRA0GEzbG08^Pb12)ItTD4jwz$%$86yV@Mj+Xr3k+q(zz!I}qfoAsnwmNglM{tujso=}ls}V>T7plF$rN+0tdp}EfyP6^^wyF62*rob^CaSC)Ccj)idajKFKZa_KW{S6iqT6>Yf_t1EL2^{K=4!cG=hVxXEv*c0b&3%;QRb0#m~iW5U~zm`5V@aYD+q(%ef8Vg+UpYR>X;r#B&#6o!v%(+cqWo*sNOiswiqPOqEe=EVuBgfO1_z`OzgO^J<ZQ(xGh;sQI5LVHWo%u#RdHS}M<UzD-BR@M<9WVv)nZf#U*yGw$*!ytt}%6p~P(t(JicDUJ}KC5s)}Rg{l;9s)BB#Lf9~yp&%DHd3IEF@XGVE+l0~KNfXQzbBAN=*-Q1DWzw<#x?5xxox?#KJ1Lc`bk}8ED1g=xjc*}r0F9PV;)ofR20$JhE`rUcb5w>>T*CKV&C;lh$Vo?RM=~;lGVu|IWAb4>J$Mt$INNZyvpP|@dvs#S0X4;6jt?2dCzJSj;q>}v+kEL6P2Yae7L|Ys2aSRu8tK>h~yzwMnr1yt(JD&D;;4v`W&uU;44oe`MV2JY4D*fs`e*9`G@jwS1cE`96JYHY+eY4-7rMdQc<7sH<*9n0Q$jQ>syAfip1s_`1Ev6g80J{B0YUeA#B(wa)6XxKM<Cp+Ho{|(@_LtEv~hkeGt)u`%z^!rh8HGj0X;<Opj|`m7@VFdKjhWb}@P&gC3WSk%gi*YFQ@2`KSPF&P_HxF5`1E&e8m3X|Na`URVcaHOVYSK`o&cl%VsHAUgVh&6Qb_4}|NYP?~xZT-?;-1AN4|AZ^zKih);MO{~Trb<R=&AY>xDdR^si*iAM;1{E0!i(1Uwz4IwN$-CF=#`Ehm2Ya}kZG0wM1J4C4P~YrV_ON}=BRNg};}>}M-jX6jwIqSr*`nDv1KCDL>stk&uVh1gB>gIXP9i&@8vj>;pElrt+CI69o+l>tQ$W4*M>_yF9!V>r=8&>3oQVK9?d&T=@^2aEH<6qNBx~9rljI&*Oox6<ImiOa-Zopkh*izu<3j;2rh4#%uo^c?O^~7yrOe%pHlo7AwP^UL&H^FSLolcmRdvAp_+JuD^p8Cv;t`hQ$%D9TSSs=Wt$K0_HAkxux*ha8%+HXp<1mdV1twKERKS}a!c4_9jX<omSN(YlLw|ldExH>5(F5X6zvBS;ac)ZuOi_ft{+*iQ6yPPx3SG9dWH;ach*<^MXpL~_80=cP4%h*xG>uXRcqjKX%eReW_MgF52ry+GUhK<EE5j`>oXl>?B~|;{$=^u4B(f=v>R)=b6eAOUWE3$23ONLj1=j$YSsyl+NSfEB52mWnP>oqId<XWeX!u8NI$bQXC-&-76Let)F?Pw3GDsFA5a{Qkw6-zGb^`jxb?|-Ny7#yz68l==M-qiEMySCbQB5zJvjAUiRap`p@JJrKUx0uB>>PY(2Oai@UvB2`#bfg}hZaB;@YC$^W~WG?K&H8eT1x$@?_(C|@Jo`_yepb|G_Jk}#<YqS0y%qtIL^`tGB#aZDS(laTMx=b=%eOlES1K*sUN|H5b3pC?P(ixDRgf<X}ByQ0rWM~q~iSgDM{%V2aKpf%Fr1!Z2>J0;vP+-3|dD7xP5h3V-vtJ2?{~%zKf*KnJ>^@)FovYr>B-?MlJ1G-*Dhjr5_<T>}_g(R*pH4Bh3Ir^|yY_OVl67A|<b3J;M^KV2&jWv|^NO#2Ukt&wuTt(g2_FDGk<uGnd3T3^;swBQO}%B9XyKJ@`tLn&$4ExAAPp!y9(p0l<koblw(GaCA+4uG<~F6K)UBkSQeQ3UAQGkJQFEl0T~>-PS_1GUY$q(^adU%HpHkdd96kBuR4qor*p@qF2bkH$=`yx?%;W_4<I_7)n}lW?y@(%$-sUMn^H`_Yg1m3}OzE<)_l=b&cu#++d{u>$ES{>TW>-!gIAzr>e|-nTlDchLCQsBbC?{Y6+Rrg$@_@<$hxysnLgg<%f9LO&0BBK7e!S{ebwwR|agfTRBuk&*r3r6d%d3le==cQ(YZU2;hreaUv1edvT!&DBY%Nw23B3TvJS^`R$?)x3SED{ATyz+`_*$$9YPKY(QZeKTFGGU&Wd9a7%FKo~6Ea$$irdCAisIm@;STy4t4Xf~(_`5=;GqYyP5y(SooOfQ)L9uWPrGs{Zc{&voS!cmhWy9SX&3c`#Ksg9RKMebp;Tj7SqR4?kJbv;-<7*_LcOft8J!hf_7=_ETMjCr-%svkXxj0RjWnMabxU6oV&+h@VuGNXCa2LTBSESXOZy?PuQz1y3i8VS$vEV1=4Gl2*V${~h88C#i7Hx8eDPiP+KGTM0`r4NQqN{uvzj4jzt>tuPGeg9-k}iH3g!*hzU;kEYYeX0I?yg<Tb(#Np{$n;1-Sqiiq~6j&e0g@V6^XG`2BL2m^@4B&!#?vH@@i*6wcBVUMy0eOD}<|6HTYCHVlmfi(G_5a*HR1UxCY)VQ?D+ylzAWdsfsK8*s0K7${%n~d7gyIR_IJV7rTmvxj3&o)Mx<n%7#4~Trg+x2g#67jOP{CP<-5?FOseL)7n_a9R^meWnOEhV^iiUu@e}4Frx>nhcvHY0Bl>>(BK-Q7bVypKjSDN7gO&hpI`2iQfFKKqsT0tDfYIEMnrmT>v-~|bgG-q`v=`tN9$IW^>l4Hu%BX>mg8mC~X`p;f->OKwYvN0Y5vN9w{p^XoKf@NFkOqzRh{p{PZ(6V7H0I=xFDsIk``+#{UQ1J8TXtYh#4&o1_1N>*SFudHbXRJt#LuEhT`9Gl|zst$~Gmq_tcL0A3K1G=y-s}i5wAppO&RDw5Zp~j!$GG5nvtCV#*S6hQqE$;z6^x^%WA{QX*>5GIF$`!Kcgg7wxb)eNM>vr`eIh}e`n_`r`GEXa9=_|(`O#mzzm6TC)Wkx=ryT*wXcEOPU*^T?L)G~(qpk5$dnF$hBF_Tfue6v+bJF38IO8b^`r^a7Jygi>O7y+!RZ|0DgTg8NCh`RtG2X^%E!S-->677XQ4K>5)cF7HJafY*3d?9jGs&9^L`kI!V+NeFw4Vvrs_^JT`yKsb%nItDTxa|VB%GKL^^cz;FW+ZCiz5)J1j0<7{*vL2LD?_&=fe^_KUQ>7sfS4K=*O{OweM7msl)xZ@*ZstvV~E3Q5G_Ejy@AUjAI0@EQM|P|Kr6HSy)6Jabb~bs0{&upe(-$d-^-5sLlCyeem666GB29FU)^Na1tMkjf5l<yX3|BIkVWlxFJj8h28T`?y`0Lx8U%dakhIjHHd9HeF(}_-WL3p;t|Y7Z&-`kOT~<G@A}D6s}s;!2dSb&E&np368Y6UuV_0#oL?jv@rL9j*0Yjsy<Fqx5&M!BQT}lsI(Re7YaXv1i|RJ3C%qkqPf#fdY&nv+^5qk=^QSE3JPCVBzrSFKzg`*`Bj+ynsSuo6NzDw2evC&0#NL%ov6M@(B_U$HgF(KgG~;H4V_UeCDpJQTnBdkpky=q1KS@LkNy`EaDkDvQSdKB)oB_7ybMMQoz%kEQ$4nuqyyyH2fGv;n5^u482RilD7H$<MC9}`aPS{Ul8qN{Wb`X?Ltt7kQs00U4Zx*guJ9(4%24R;rugkDilMM|IL{~LaBFY^(@uUdh);;MQn<m?v95EcTd05T_($w}+)mArjs>HVa1PjG~RCthefe5aaCpEvroFgrevcpXah*^gMz-FZSj5Fe6$e(}me{b!_z6sz(*VcO8G9xKh3*IQqb1~aV?#JUaD6$MVEOd4|37N%^5dJWANNXu#{G-U>m`UZ(!vO($Fl41y^n=yG|9fQ%k|`KIbcUZc>OFG>ID+Qn2<z|A$TPS&l{C;o`IHIp0(C9tz(YljJ5LjHBz;3i>>_V1n#ARhTR9RFY)u+#CAk!e6<(0dHo~q||3!rvYSsVilNaEP5Xk_(aD$Khx4L5qcx6x9#``x1l4}|6Mco@BrH$F;V{00(U-L_PR^|+!wkM28R4N7Q*k_x2i8q?Zx()u#NBEKXpYR1zo12{H5gJoQyfL~RX*~X0+t#Y<&kh_kLJpks3r{K)UQ@>8Auw8YUQj}Jjez?%O4q9h#RUDK?uk|jG}2d_K=er!UjYL}VmIlO#f|(T;BfVE<%d{Gf~pSkVq3fgM(~vmWN+YK9dm?B+g}cL^5jmxcw9Mer5`79vS_?PHzt^<w&?p5I5CD`a8*YfuO%KEJ}4Ebd+FnExzFdin+hzG9(q~)D0?z9Ij{ul>a=Qmdqq=Jx$Fj{!$cPf`W8PN+6N;jq<n6Im|T`4iuW!uPG2KDSf6bg3+BR=nTFjxm)JP`aMBEG#S(#ty@B=(RBT#d5&W!!G*seq<j&_sR;%fsqadff;c}{;WZN2XlAJ_y2T!2p3rOu$`uxWS%qTSf6}Yq#%@o}ik+*lX($ydyBDxZPBY&&BCKfJ7J|8_t#P);(r)#AVoOM`ZkHWi)to@fmggFVsRWw7LW_60B=@%>`*ic}wJA!*a4d6i#51pv|D?nRgq!>|@cO&-`cUd10JxjKWpAXH9$^tZ=w49$52@A6?t<d+-Oi;KRZ~}qOoZq4G`O>}!<Zy`jGfWwQ)SM|oP`sn*@Jr~IEql>$jV`vm(78lUpiw!THbT;~sX!J#wSK63hco$xGd&C@u1@5f(|x!D9qkv4DY#9V@oxp*($X?Hy}TCNptc7DU1G@?kf$oFyqUyAmeI4~PZ|NBFJS|OKLDTg*nfOCYAa%=Jh&&u6CpUwHJA-P%r0VwI5TDLM8>LF&5l%1Q;tsCt0WPm@&Pg9p}7#Y`bd{L=6#Nsdq)L%db!KqrW9f#Cp^HS3W!yp`l`oMrGQw}4<58(J)ZlwJH*o(IKzbFcP;GteU7KJ<MZb@3*xUa+dQ$uUY2WQj@FWv86Xp?iJ<MmGzE?gu$4Mkg@pv!BUAV)ToeA|BJBMYgHBx&V1{0}5HLcrg)&nq7)5NcN@i668^`Y^5`z}3l<h$!a(z&nj^b$NcXl>hC!iu$vgAN!Xp&Q%^dcrm)-Z{`&|pwwDxcE9j3>HS74(8>u~s)PGt~&KJTU|Z$W|*3S`Z#HdDgl&p3u0wYPmmUg-)#7o{8#Er=GM3(5(MeU<3<zj;A*yIguUQ9N>n{)p!jk+<{O4_AGdr<c8QhGh2#5N^*Y>DWgb-ztw?f1~r+b1<3c|N3PPx;>iqyO?wM|FKN1gFA3^}WP>y0MJ1l*-xIG2rnPMXJq!|qAnZ7u_?p2~ou+Ap3B?m}L`2rUk?I!;3oGlvShjh9PEq=blgBJf+jPUoFwiihSdGQIDzwIm*QxiH^IvSxp)pK{eeY=iAAJusRk5)!lReK`I4uvlt%kS|kwpJ@$f6(iPNR4EHLJbm)uh5ZF)6eCpZe_yasKBnUJ75_$3`R1_|m&NAGny7e7wZ-`x)n$RqVq{nT>a&H?fB=4d5=~DvZ5{$-5Q{^KjywD(vRtu7OZP8dqW)Lw?9QK5(`CO;0z#wL=XN$6d=SSkEGC;u0uqV*rn~HCiF_ynF{E;Va3mCHOk@OZw9qSE~MQRCHScuNOj3GB}2lX!g4FwIAo%_oLHh7(bNjy3Wg-pQS*uSSFaWOt89My@u}&NO-8ro4<>yu4D-E(vchkxOwn+f;%f^rPPF2GCTbq@q<T%PAsXD?)7}Bn+*L@y#&&hT*H(l4$1I#xagvxcbfRuN9@WAPaB*Na5&V^56G^>DzCag+tyVKi(M!H9=xv77tl%@focTZ*Ca~XF5>vOEZ_J~ESHxva+U(tq3}+6`Y6<_6~VK4&;ck&x`1uP(`_9pG|Ky;GSwXNqROMO0l81|xeu>=tlP1qKCVF;zWdp+x=3DfKumh8UUv!DpHTQJWD#msl*kJ6$0Jhk`tnQ^^*YgesMdP>B@H#6HutVq#s>GQJB<MeehLex*(+AIKIE_@fD-9Xo%!y#Dd_<jx0@R${Ip=x$$l!L;lUn5{2<zWM9m9Wl&V6Luf;zmGx93c7SP)YlQPEhX$c7f$lC#6o)Z=or_gxk3%TK5X0fC|ttC!^VJZM1u9LcC6#I1^!kd#C<CpQA`5NpExWHzY8z^JS?5*@7FCNtm;<D$yQ6Y!-$RVkYS<Zwp*L24!(FAh>-?mte*MA)fp35^bNiNoQxfrxa8t?pPlcmadrnO1yYEJps@HM`v+7ya*3q-yA$@IQ}O%e=V*XC(^WPbk;9~<hz$V>k=biW_Bgc1uRSo)1!D8muQXA<sZkcd}F;iDt4RfCr%ln~~vc8;7JVtb!+bPZ*gj%2+wE<10FzyM{jB!!u9WR5C|cnQ%JX)`@dU9+cIXK&LW^@u8C(`)9%XN+fBJAclb5toD4{I18THLP!x_sGTT6&8s(Sd{nK`?FRkdpeLIT*hE@aU=cKYBhNiV{R2f$F^LFeY@OgW@1Shn)A}dyKY*ES`bzKCMBUJVRV(=Pztq_rWg}oZ$rd@#~T&@$9)lNyk&ciCQ5l<scCVF<Tcp0fL>c_lLpUa@7e%CdHziGzext3!}7%ZRGJ^W&uIJt`~sVHw4oS62{j!8W72fAjqy6`8nFi%s`^k}P__fuQ{Ja!a)5`LHZ{t$e^Vq-juWZ9qaNZ>CU_#(0P{Lw8Tr8$%KYw6mbu^QFH?=<pfC=}&Em6iJidQsHC8y5TUFup(mYPui+2Y!MZ{OLAXo)a1QE%`kQQp0DRdZF|9}@`72SDaom5ciLB-H<AVoQZPc0hQe9D14;DzKh0s540M29v6mrazXJymh`bFMAR9kL|)Pl|=xaaSfRiDGP@CT@|`o$tnJH>T#OWxQJVc{WsQ0*0j2Lcg{RrS<I>`6}BN_XuQy*f8#gtVUA$!C8?Y(KJuWoh=HeupoLP1@((>_xk1-jIs?Vp@bF?SlM{HT|~2-&}YX#Kjj@&p3r0ha?$afXiAvXRv`EjtMgeYf&lj-p2P62LP^IwD7bVnE?_TLySJZ0<;qYVO6ik_Qd9&g(lCI^R*LdO5x<Af&uw6iuT14;;@_E4M!qn$4gX{?Wrq@*MKK*6UOsgpu6Fr}qUsip?FD-Cm9DJUP^lpYB?z=v7?!ts5(nKhQEyXmalAdH5oDn6CATgBKF^!h<c)TL8mbVgb}xhMBQAJT&Z%{He+)LqGM_Cj?X<sI3&g{wQnf7D{CsL`c{<A5PhSgKg;ZmREIuMl2~-2!uRmrmITDz{AdjsOFgq7e<{FZwt#&MDlqWH5u4=dd`5Dvuc7s|ELztvRof64L(visJ2tccCVNdo^l(mOldCVnt|FMI^Iv|O2d3jnclV+Ehlbh@xtX>Q6<kb-tQH%M`f|c^11Dp&(mzf0dxNPqwV1U%21g=E=y{iES1W`WXF$qvpV2Mk(B8)RSlB4`0HLE}`spg>uk`{<pA!@jqjc5HpbpUQU%ML7-BT&e-FJJ5hqmpNTw-FKEXvH$ZPa2Blq>D`D(goJ=YISbVFcGPGMt%M6xz}}b7uR6mTxJ9x2}^33T{PIj>BVCp1`@I>b!bCZ3a+CGs~r%UabMI$8uG1v?ZY66&)(9%q_3VmxZ6X5g=dkUcT_f<Pa?_~6i^s#HWDaeD~XCE56e<eOmJw`xBn>n+k9&j@Q8QPtMTB3MB2FeHL%XImu9XBizn(H_IQ&7Xm<ZGK@?nlPnO$?t0If-TD#kyJi>d{(*$WQr<qijM4$f09z3C!+pSTK5ORdJlPU<af<7ORv;12&7i}a`^m4;)r&E!gnly{P{84tKt}^IMDHP4buW#U5$lK0!tBA(!LTD_v$8<q8GoCvECp6vPurpHeBA?jM8V-|&$=-&PrhXH_xP!soA7ffV5ZVv$x?WXTW6Va)fva{YPwtro+RlvJ<`ZEmT+!r_xkGC}P<qOzZLqivWRMFvXK<Hz)}2!hdZ&osA}nATvVs{vn=GPc4L4waRTTEOL)p-v82~T<swBRzbG$P3TDK|?iUM=211nFI-M3D}$fZ7<@iN-W4!b2h1^_?f-Ah#m7+3|c>Enw=Z?BPG&Qd#|^h+Wi=aFjuqLO;!)u#OPWF96pZS*L{wZAKk3WRfciB2b9p3e{%nXTH?K^$cqfsC7<BFSwMQP5sRE3A;S2!@Fe8jADU0kr==;~Z}w(Hhig+9$aY6H6ouOHps*y3i9P3#2`FDs8zFz?s+@<#VO$OG;#vAVkDXXSt0DqAO<b9vX(lgBd{(Cg>0SkHBuBbzcMouQWxZUA#7?02jjaK!yiIvC{8R@`hOA_J(%x@ns=D3a_SeJpQP|sIBj7JiWuLv}*qFM#ZpEv8<nhaA+G;MIKE9Y)44VOMoQH6#rAm-93i?GrJB~t}FEpTfT1~QpJpo65h-rwWybnq1rAu)2S2BlTlJGspNx+=tDFl`<3Uu2imaBT!QrypK8!)tl>bTr!OcHqm4(hXpuS<--D?<H55hPwo9gQ7uWc=tS)=$jJ$Y5w8rN-#k$~|VJ!SJuXj|xJR&hOU0E}r^7I2}o7nKeZ%oj>VjI!@g&=0>|2eJpYI@2VP584QO$i{a(|UxBS*zlZrJ$~yQ2PcnJ)vAPCkdFpL#l+^Y=r}aZ)ntCN3gd35^&$hxwuXbp^<fajcy1}Q2$s&q9rz!mo$jMPMcoCv90QazUw<s2IC2&!xzrWya6qxYX=M%A=WPZpr(WP--s0M7O)^kAROtnlfp_~W507R+QivSjlGIUQMRd<`~<>GAJrEiVBr6~xsv#(Z0$B3l5t3LFOdbhAZ-dyINrexpl^o$QEBjx*Is*wS_iV{KH@niOLXEcp$ewF=OQIEdU4RkZmhty25S1gbf<zY0-mT&Ln5njqVYeHZw(uf!DCdoRO|xQ*43pAynJSFOtW;AwUYmI*CS1R*0AtPl+)}!v-25-XAf6sFX$`N(%*%GUb0BOz);nk@mo7j0Yt%u(euFu=bpw*+LMN&9Fassz7uf_vj+@sRAIb8R6ytcW^o{uKZZRqLMWl^prp3Zbtf;v{Nm`*+R#X{e#Rd=^oVd6Skz)HP9clg6`{|uvE8s*du}GZtcUKN{<yG$fO^f*)tuS>mPL9{>l)+ktF{!ZP666`*c34UlbR0ve?5Q#02EcBz`d%9&!BgJK|}%&VjL<p5!IF<a!V;?a+mB$$@>AQswiT3H33ZlGXc15&kfm?6Q2!ALj&?)DS$&YnM@iqDpsoyBRh;gg*X`>5DYvsrzb>bIn0cP2AKgQn#O2&NK7uK3CG@{Fq@G#uXqoCZNJ#b8lvUt6XL&2RH(fZ`h-b2w{Yk6l3(YT3jhAceDr;M^kMRnxJHzf#B!2^`C_Vn{A7_<k2Tte&)IA6ZH2ef4;n&1RGLnRjADuHl!RwWnX#463F+#kB8Hg%ta_5TlBC|gUK`qkBv!rUt_lTdr5Cg#381ys?vg7P+l6IO!{w1-+2%_(85p_#0FMX5s_G~=fI8SVdv_!0cYBn&Vv6DAlGp#^6(vFfwIxa1v#CYV5vj?M9PHJlOIy5cU>S*9qLb53875O_rM5^2w9uzX`!H7%R|td9Qg_Z@#8YW4G;`r(k2*WK-nehd_B`htz3fFtTjI*e;{n13Hk1*zY}3;y`O1EyR|=H(vG}7>!kL8Vbtrv)C{k0^4%~LNm9=k4CNF~oqcw|I{Nn;kuOE{P2@719S-5GQsOSZ<(F#w-yyepS+}@J^<<pYhdoO1tPOzPGh__hhYK_~P{CZgSK7h$sD!7tCk|W9DV!D){j1^*9>@u)?@K5E|b9x&-lx<sSd>#%UmL#4U>#Aal&DqSX^7z%&T?i#rMeY2dD3T<WI-`nhw&;~KEd^2Bs>-RdQ&VaXpP6Npl<q#Eb|l79chpiRb33~$Qu~!oKP9B7NsdUaWEP7H4jedeSVn-5C?8P=2S*1-g9LV~4s}2*j*SV!FdCYU4h{~B)xi-$!eR`Ffg&{&%Ck@ekWdz8Bmjm-Me(R?5Wtl3P?ihI2FkODU~u3;x`-fkXHrEgrcqh+>jd(hR9wVWZ7dt3_g;zLRb$FLb=kE*od0dR#5e66qU6HUeA@U}@)pCE*rOE1u2br{4^a*!O*wHjr3GV&$TqB_dBY?$%rdNl`J1L;jwpd)5-=tWap7Vf>{zU0p#-L+L?2uhWh5h0YZXbMX`}hz!#B?av8C76%F2Aaj-nzX)bg!cE4O94OjB%d+0ZNowMv+k6{gtZoQkYHJ@a@VmM|n2JXi?_322h0RNe&vIi<hWn4K}!kKL`cJvL<KZND>ZoW{q`99b-TkCowhd6_JN9Iu&g&v6cu0Emcow_xy$VMB7^9dT53Lv}^ghQIO+tKzqDyPQxAS8K~zYpH*}-?`>x@k?i(_u9b<6R>&2bY)IhuQA!-?q#bwk3qz?mVE~z7)F3B7z6^C7%@q)0>#H;KqLeN$WnPGKp`JOmW+?*Swb)nFjy*2hK1)sLM*Hg3oe%X5UF(dBLPx?&w>aH7)Xrev(W&;f&(5K8q@;=zg$<SYN;2Kor$8NNg<~dI(tU?2G`FDQLUY0w7ijBBTTOs)64(oqc+avu)~;Qs7Y^E2-!Cqzn`1ThnJ9Qt|Ol|$kFm<PKVwUac>dz`a8`s4Nw2=Q&puV=In|fvv^#TkEq|{tBJ8m?y@q54NkkV12?mUb-)s9UED;)huyqnZal0D24F(s-xkX@JdcEow^@0*%NTe2KtVe%CKqctkvh&b3M*cmC&O|rQZrxim>a=h!h6b12H$e}w)aeTv!RvJiLX(OFaVh^X0%zjw~j(GqC>{CA{<T&BP?q<$Y9J-MYU;{qADoQ@V}LT+grs{j%%z$R%^a15_BXZaR3kwjY`DPXgnGe&svB*kBDl;*S2KQ;;UI%rCzICKt4x4l2%WhW?F%!?T~ik?SJx5!KaZ^oJD>zE-Ws`#gx^Ph~gOo$G2Hrv4ihL6lqVP)p>f14MJCVSv^r7CGPMov3OZIa|JIbxd8R0HhJtId4v+7tl-*dSSvt&e7b-Y{(<o>#tuny6st?nlr!-h|M%{046(!m&W{bA5oo9<7T8vs%m=DG`$+t%K5x3KPM^`B0C}u*bscFz&f@A*_6CzIiaM~PGf3E~!vA89165N?wh=wiqiTVL&FYgXuh3Iokz-Xr&5NWuWg%N&-Q5NMgjVb%aMt2=v7D-LjvnqX1)wChJ<})yee5oxVI;{~?{X-$tOs1Ggox~u8-zxN`tT<qX|hw(aS09|)l$dzvVl!Z-o?u8uaN-U0e=)t_5X22|1+02WOrRR4ZMOvnDM?Gt@rv-0&r@|Z+(lg>NVAQU-w~BFdS@tM89CPi_Dt=$|GF6@U0~X$f5RiM(}Truq*GTiw#ivui_R6&j?chIW3acr65`h^N}Nsz5WS~x2)AMa+D-^PrF$Cv!^(zx4^I9*fd9W`2sMBp5Yg^gd7E8gXr$OtWG-y^y1Gc(ZUC59K;i+n|G8sZJ)341D}0-({kPzYY7hOm|MprzHL&Seb|zA#k-E$G%5A@71pboMFc$PE)8`kv&dw)QqjPblI_e^U1cvhLx}_P*E=h#3p!=h`l#d60{0@x%nKRd(Y)%(GENr3A%ep6QFG5bCz!~YX}c1J#rten&)5_+A_0(HTN<uCkzooXW$av}g&c}l`Cp8Xc&v9TiVJV>;zdYK$rPA0bmiYwi66agtTqea^i#FNyBQf#yUQa&#qI#=uG*du4*Kf@R0<_>YD+W`5b8-WP2Aw#Ke=%=YiqdRY*&t52|s|Xwcx`xuj8m$w0D~=F9RD7CL_ck7MkGAlz@F>o(bp6#L)a*=8KxCa4e8VCye+O)5TrVZ)AIVM1}emEZ8P^1mZW+W%j=Uo!*dNk~Ang3&@s5o;Px)qv>LeC+Q0IU0jc3Ye6QsZKPr#=pqYJg2?br4d4ijp1+Cv9no~{Wo48qHn%Yi23{GPo}0s_&M6s+1Ahm{JKlY`)`}6(_Nm$u#2eOX)OvNZ`D;zs|B$`E`ufxAcbN)EwGXKR`BhAdc!Ap-C3H9~wrrnDar0zc2u(<HK94Fjh=CBp$=e={*pAsoDlhd7G|rG2Y=>YC_SQocU4i`ck0<d4xGbHADjouh6mRyXU*)EbEPD1Y@L0R+-{^4}h{MjQ2<-Uwr@Gw1c0V%;C7-A|kHftjWA#C4%$ld?Y7NiC7$rKbYn`lNAG2+{WH6G5+d!f-G6NR7Gk!$Zw8Jckt~H>WW3&WKJZf5TgwMor@@;t>KS1<3Y&^jHoiO>u!S0k;!CB^yk9P8wwKiEGjREsc+FUbCd;LDM;}5)fXx5mqwx*b_zFWo*yOgdi+?0|{sRjEIBAYUB-^bIk{?ds0pokpQ%uagwFy~P&R_VuyW9P?N-Pi36;{yb8?d2z}S$P+4;{_OkMYtD-5+uGjC%WE-QIkvBrnG`BH+*5SGKT2ZP!<6W=jr__PB96s{f~^pY1IKV_}uJ1)@d_*ybKey^Ov?@`kk>T05+}6wWw4a$&MrMGE&fdm=_1Y8vWZi4af3Hizj1|wXmB_F%hq)#=lIAF&tKBnHt2&N!?h6Lh<m0OoIl5^MeSFb%eClO-$^r^h!~#?9W_Z42?A(EM^uf_43s=Yl*&k84GK!wIxOt!mVo7D#NP!KIv0Q680zVo{r}z`12W+X)7fKSc1TB>*5jS#SJ&6Er^>ol;`WmZqdmTSBi;VM$Hf@cQ`XJi8ax<;xG$ioPX!)leywj+t<l@f`-MKEJz7oSsFP{26`cDk5Cze_?z(=e9)E+E$q0b1yf@O_04fZ{=cu#+O^<uYHIjHWN^y9|L1Te_dAu-+uuVeh=80IIj)0b?XBl90Hjhf3T_o<JPdlS)AWa`8QJl+hFsg`nqea@m)z~g3(A9{np6NXjuV4am~M%#zQ?HZVOL=rXH{*-;HQ($FjGf}*_78GFF07AYy&886_-5An(Qy*#2PYRq!VAIwkA((5tFeYrc2C)uT-BMPX~hG|3j%anO&xqnS~=?q-PS+oQ1(PBiyFPh*LS)THjflZSpe9$zLx^E!Z`!C`uRRYY;5f#Cu{u<`J&TC&gFAfmO+z#*+M_;x3xmxLe9P1S!$1nA~%3p-vYf2^5BA=3M=ykml@qEMXAQ4mUKb78qr_L)3c#lROQ9oS{GkiE*>Ncl&dL5j2i?xL?2G*57esuRWM4_A{v@6YkJWCltzrD;f<VhD6e9o52%A5x{<|piHg$mce3aHi5xe<9=>jpSIu$4DMPOu7)3@4?8gJ{G1aAc>qL<4Fq_xdfmG6fM}-%gT_$vrbAB;Q?#;q^a+MVN8LC)8Sc!^n^ETeNJds9Zkccsdk+Wz?=SRMXZssl?kr_K9#x2D8}f;O`}LRtuoPEW={SncO|f!twJ%B(6Efmm<rLJ0ZLY2UwcEV~cs8z^_4v*+a+`30)IFh2UwYDMLKmS@++UsU05zm?0rxfLq{qPXHesb~;<zIqbao4>kk!u9PMaJz7sML8*{Ib|xeCidmAe`c+(sHUyhkoX;StIM9zu-&%y!)9Gbrp%VyG=Jko^UK&lC?ju^6Ie3Tajd0X4<mPrZbME)3^LB>V9{Cihiv!GN?DgaTC8^ml#)MzAvsXlnq*X(!)c5|n6IWbWZ~A{A^316Ez~r-ySiav${lH32a<ishZ2H!%Ytpw^07w4HNu2}%W?qk3&G^;AWh6xJl5Uv_M3-?pvDq_?5EIUYq~!f0Y^L5oyukY3b1dN9ap=;;>mPh`uhSHphr5Zi-ifGI~ly?|yi!!2t!O5lcIBD-;~%>8Sk5C9;Smm|W63XJ5)w`S`CM$yg0rj6On0{873K(+1A4LSYxkM?9L;&%&n-*e+lgqz2j^e5IDa7(V5nisH2P6yDPbbi7%-i*NbQ|H<~xsc1}JAYzZ|4FLG{=pCnABr?ydu?HtE`3LX_`XBIOC@hA|5N7vZMX<liu0$WyX51Q_n7iB#+m;j2ADN}RIm(cH(dQ+DjVv*#a{OV4k0jVk3}Ep0kp-8M3UcgX^i1zV+h^)tr2h8QMiHgK1?8$%Qrd1slV{P5BkDMQd~1}j8OckFtjxSb`)$>4_e41uqR5VzzML$ZrlzTVtv4QO#VXcYq<{bAAq|%ta-Xcia<rMiA)30(`a1PubJ)bl<OS%Zx5W=_@pOdlJThsnL3NJUQ;WodWul|2MuN@Ff2NCi5HtNCBc>ZIa;iH$X<twk$whlr$8`f>89}8^_9F*h+F_!Vn!xLFIs14S!eD-_VHQ<3#(hEurLF*UPcxm(l6T_w2+_khjN)vPnc_>RX~;Hw5{;!QJ>AO?HRK`z@*fdiS{XUIEb+1d&q?BJ;EpsIn_A&WcZ)EePKg*ncqQV>g~i*eXBqcBIS;P@63Z0D*{2&t;r=r<4MnXbb8Sp$I}{#yqIC33TQ%I{98`;7~X>C=U<d=Y3<ilGb$Woy0{5(zA!GjbKY!`kk*-s{3t?#qnAmwbAZw{PAI`IDXoiSdF1I!sLCIpL*_@io_kICAx4Z^L;10-J#<1`4q+JLH6q7&vk0@6rRnfbH_DocU_U_vZ*Mr%Px;#;NuX}zWclRls^^ptnnKf}BAcKhv;OPz9~AuWn4gse{-3|%0~95FnvZSE45e&(g)6ab`6R_p&Da1$w!O#t6=&YT9l0p3cl;KZeAKYzm);S4FZ?OLT%PJ~Yg)?Mc?rU5IfHcL_e{uHPq)4i3KGIeLAG{1W1Z9yL*HnPVqm6^AneViB5}2|F~4tE3<jsn4Xg!zq3a90P|Y+^;o`6;sIKFO56X#tA+($cM2?=E6Y1>Ko;&i=c-t8F!FN4`KAxoBHW?VXBd`&NSI27(`Um0$TQ{<158cY#i8wyvArRS>vBH046Ewo(;U(KgIvP7Rw<uOG3vAd4W%Um*Mi>lvcs{JPXXljBcws!>!ilF%cisbW`fcmW)mwfs!(qAyFg{Pn6vGNsA!|JLBMEcG)%S^R7?MXHf`VSBE$)n~Y;v+^5L98T;Kxs<9$+{7fIFEQhp~&4s|6_x5{q*gm8f@b1e$zpu*u#X8q9Kl@_<P#3HN&od%0bZ4RPdVyy}%|3gfxspW!71nSd1gLP3#n>>)J_k-gsLo8DwHU8-$|{sF27qy6aSMRX6B6cKW{kc-3PcguH>0g!A5)Q{9da1dmRguqO>aB#16(vT}33&|{S218!m>Z>-dN-fQx-7yf#wo;;}Pi?c8Z2x1Pa?k0xhIR>uw!nxfI#=F->ZxhYzdT<~=H!icCXHzsS9IUvyM$2pC1&x6^O919`=$sl!=+o&Gw6CPC;07QzZX77hs)~JfPE>N&-Oh7YnS{=4(#FBuweW;LTXt!ubPazqV+LU;-7)cOohG?G8VR?4@k%HIsSF;`>FfBs4y(M`$J5Qx#|vm39i_zoKw_to+A1}RBVy(Ija{bG2KMo*Ql33KR?NOR|V|v2*^rlJ2d&Q#&O~M<-6{S8`cueX0K~6FU^Q+_d+{vH?FoW=8A`N4GIG4eh%!A3Z67Nr<w9~k9eGX%H<-2m{}sY8jQYi4LnmEZYS00V+s`~rZ0>`9ZpQdw{Nf8q6d#qBUpCW(8tpND?p+ioXsWb@&qx$W}QjY9}I6+eEszns-IN0{t8T}Ja_<rzGvLjEWd8-x`Cvj>F+vtYYe!DQcNF6K4IvF9K9icgmGn?O2;7J^*f1a@%7Vi8c@R?M*{`~7jCqVM#FhiB8T7~{AZHlZ&Xq43?uuvDJir0oT3#IM}i+OyCBG<l?bpsCqq69D5`ZK#g>LE*xy>*KmV-~j~(_tkEbzs;k{qR;K7=lYwyOQ<7Mv$w2j80S30|x$;!RfhJ3xn)A+8@=`=l^YnWwN`3L#sU)bf}kbV9an^)xH0<L<zWy6QnR6RJ+n%Zy|mN@5q?Ip)w7$znooOh9*eCK&bvW`AqMR;0*vC}pcQY3>4g5Vyj&iU?wNA^{0@mMcNugeWUK~1}2H4r76v8^_m`F$vN-i+GIgLoqRMS;^lTzi)y_ufEbY#*jJ13a(xqOfC^yUs=|j{yWR+}y4^aVF|ma25}ess;o681YVA&h^eIL<g-=|KQlhF`wloxkU{ZaA84n>U=4O)~kT4_8yys2tjo=^#s$h;@ZhjM%e42KPi-&kE~A1_NEDJ(HIkel$$rGD+XYysr?p3*>i_x$tD85Co_RprjNOuS|IFV#m-gOnVR*M0^1!zM9Cta!$;yUT-ONUEsfKBb?n^Cy5|~Q_|(ujLo&Xz8_|Lj+yINXO}AYApq#nJ5FZ2Hs2fK)u_w%~vaZs5@QUcFicf+Rif?e`prnQ29tQY>$qoly#Hmz)@~WohNjryn_JQA%%3PszXt=>LX!*gX@P6j5AZ<vhiU;40DTybii_2msf(#-oL+w6i{k9@bAa>INe?;=@xi#q}9sCvdF0CRmPbkOb+qvUJ^Y`32SgYYoXCTZ_#P@wtcxZ3+Be=Cc_l%IY@Q|3GLZ%2f+dnjWOLAC}#ep=agocd=Yavqft+k!bXxe8b*K%&FLmZ09?KlYXZQ8=A12I&HS8`y}&oc7;T=~3WC6p9bp0Ea_nXDnUJbY8<J<E0Z4u5qgIAFed`wTmo{iUJ#Get3eO9*fP%B)?VOo91Az`JsqlJ%x(=8T?m>85FXX7y||2~au)_F2-5Xo*1#a5g8!vGGVQEp)2EfMn)=!5yCmNOkxB5qbfVfI|iYq$nlmGDAAEkJahZaG+)&RfuiKK84}J9d+^1_<9pNKZ-(IZL{b~(9=p^#DYBno)sgf<q9Fw1}n|sD=8|;)Mud~Os7MT?c<>t6uzL{>pUMvWEX<aBJlD%ibQ)sB(2)DzS`-%ZX1&>icDf-(;~=~jJ>LvM2t^?o_b8g3GG(6b~25NX{3rPl&~Km4M&?Tui^O^M;^+g#$f4w*1x{^>5MVIMO$XJ9d1?|!-5#Ek%o{ySF`H&^`|EPjH}52?oJCqJ*6Br<^i!aDtIP{A85K!tryyBDx)yK<3I0g7P^yP8FfXfX3~|CUHhCpF~t~|(;^Xs&b$MeVv_(q_hH-w3b{;6R}z1hqUP8j4PgUCskKUIp*x@PZw{Z$mFBfl*!#j#l2pf)cDhJ*5&f7<A_a+2j3LvM84>siQ>rZCv2RX*0WY>46=UUYH`?2&nBlh`>f5QLt=B3^3QRH)PMdzo%^bv%D!B3-U^{|1e5$dbYUpgbWe+xygF)ZpOcgBVN$8RQ{}KO=u*NK&ZWau=B+LY*6)o|EGYGd&COm7VjE1Sfl#~kudgjGz{SnM%C#}Nj13dX<FT&#YS)hM$ZkM%ii)MBO*;or0&cb~<lu&@4H6G>3^02NU$qV?A9{|V_SoHP@k@J;&RRH9=s%SCF;k4-Eg;lp59a+_nP{DW_d;&}zHWhJmv9%>J!Lknah6<ZhYu)V?{*x4rL1Ab7lLf;o=4z73hF3mG6|a+a<t6_kcJ8;G{6kCtCRZ^k@l7NdPpc9oEdGuHG&V0X#Wre!|A44oz*f~@YF6}gc?C_%P{AEgazQJ?KO>DVjQ&)M){)99e@}c!_Vw+c5<DAn<}m3~r~$GJGs1O4m^Kdvq`A^DwqfLirZftX1t=*^+^(o~lk?K;Mf?DEr^&g*Ws*4;H;;oh<SMt0;LOc&89Wz!=-p}bd7ceWnm-g<FyV7k7fGaa2K|w;jOaj0uNXEtN@^@YP~v^hf7(bCf3d5MHKGy}`P>eBcM*+0zZAe?5LTnI107`#VpV5=IIt98wyZ4g7`%K4)1*2lMcnBlse?UY<Q4?-ldJw6yWvb3XH|f1rqz7`@t@d5Os65NQjD<FgmP2=4v(KBI|EC4SN}eBxY)D)h_F&^h3Zm)BZv6?Vgv-=cPWuqb7wI5)H0HCsZ-P+Th`SC??b6GEHV1UIHcKVSF39%64nA*IvNUk35}nuZ<ID4z*0CQO%s62zJ=4z?=+8m6He?bT@NU0cw{g_z3DASbEno|+1>(As`p^BINM)V1fA@x15qhZa!X|6sRg}}oKX!5$GHXl09jSGt+YZEn%o~EwqY8ciRRzH)`+BES(r@C7f`mepd=>0EtHm&2bM=Hx65obu$Jgz<)Wv+&h`XmIznl2xIRAzUl9|-+@;Ya7#FCWes7d!os0<NDuTH@d9iqPA>GviObG_4Q#SB3k4TFKh#GA~V@ITfu4M!8ltZsG)e7U28X(&n^C+QX$;a-M9jjY?Jq64kBmE3JgZsaA6(6NQ(o8<4F`9wisc>7>48sDoI@W9Z0c>?fv-Hz>prnV}oszGW1A}&w8LE>{pfsni<Pt^nJTxD2Z(Qm^$*c0ig@Oc~aqADgSA=LA<Ag0<``VXZy>M}p{lSdZax+n;Sd*glk^eOx@SId(gHc6AM@?aNz}BY$jW&ZKWyJ#FTov-DFm(K}c~7u}0#;cEwNNldk7HSNls13o@>GSE?vr?Cu7&kGo97~DFd!hxD*F&T`E}hw^$=DbNQu6J-ntOQ8=U;3ptX*v;;QqkDq*5La+k=})7BZBNP&d8>tan%wFb1l&I!SxZ6bmpx)Ctg&D92YBNdtB&Om=F)3PQ@|8884_|Rf;e+l2|(b)Ke_Bd>z&T_J3ZE^|s3#^{I<RH`qn3PwpKW<pYm)ND-#x(O(mD6acA`t&og{^7g-<Sw{&`K6S(fJ8eudD2GaaKrNRU#`SZ<YDxZ4M{M^zF^7sZNOef8-wAn?<dc9Pp>|cxNb3+XPb)`_DHJy!VfsGgJTTvR_q|Y)BK3EM|Bf?-5~%Cdk#YFcYP#h+2hAyL!1r%@>Z05WH*226$l8ASn!57`XNuE|G0?C_3!7hnS6V$Eq_hiy`YA0T><uB#-RUl7O=%yh|sP3njJ@I`pa)w<1ooOTcv*$TfBbL0>)$P&EKozy%w(Z1Ngvr<2`>yf~6=3}746I1w!@{GzX-mIHesOk`6gRMm@f?ek>SM~I1nWRP?ZpF*O{R0R=maHMUVf>W^pL!@#w+Kr4qHz}q`MupjML(|0>h*Wa=IXr+|g5=i9kgKY#z4vA%XG;&c!d#_8@`0Cz?G2ps(SUXaLrQnqYK>S;!90<^QkCCukA)wRWdwL8RW^rIjWLQmG+Cl?c70ugG9VytM-z(4-=P?d3gXD%W-X)&LFs-?%Ix90kZj9!ATT<-KS?2*)<0O}Gm+F0EVx|fJ4b-<nK{i-=F&L?lCYn6>@c!Bz2ADRzrl+XV)aB4K~w$7m{FjMDpcMoZS<)9dxx}4wv@<Nr(3TIq`ebkURCXb&8#wpf4!@v4<+Of4wQo$Me)?bzxagB7XhfQBwvnq!wa{;kMti#YrmlxN)IE~*kt%=WQB^U&PX^yVpl4<RSw|G%h;-sLuq8kl`{0;_Qh`#qS`yqzIr&gFh7Pg^DXp|av>so_8W=}tDs4HJrJrHB2278--<vgmTl~n`9m>g6iWevqo{ajkLk{L1bM(qI{$#Sx{3W7I$C*QZo(Tt$}K0-@>giE;X%b*bR5reI9m7uM*y)W<aw5)vC0I;wp8FEXC)EKVWN_$Z0&Xf2KJjiBx3PsHkO$a!ahII8|pZQ45$`CxFNDXrKD&AfZ)$56CvSNf6HM_LHdu9_`EZ0r#-1Fgi8_jYd-hq>4*&}#mu>5WuLjIWY+2YCyU9h$_~V3#j&C91nQ5-N>3I;I1wOTzne9*KO%M6<2CayBvPz`TyICNA?09w6N1cKo>ff=rcQT2Lq3rp_V}#fB_o~9fn5!dSSwLukFUb9-e*vKA@yBL80^q$;!=gd0vMg%JO3f6cah@+Bhfo(>SWJ5<WN=nns+GE@(xoebVg`>pkmox27Ueg{z(#RKhXU*omlQXM2fBFF?FDf{S^VhT1cQ?5oCZQj5IcG_CYI1GQD|x1j~nU%~TMj9NV8O=&gTkNu9)Q9>A6WHetou9MmuJJjiv_Ja7McV(R&d7FCP+yMbMNhlu*-JjeWdeRjNap_dsx4iU*PK#`385|M?CVa);xQxTfk6c7Jy{YIixd^NcP8i<YZo-5QFqvHnqr<^cEjbQI2*&WM4<;CbDW~czXlIZdT%Y#QVce-brx)IbRP{FlZtVpVlh25nA!OH+7uY41g=L`NHdBN<3U6FrlO`JN;+@BmGHL2&QBeIabeQFUjg04UAXpE(e>Dn{j&}H2Uk;FKrt;w|pMBya)1f9iqPku3U8VBKid^W;RCcIqsu{O;PFw}NpXL5N9{|aYL6V;N`#a6R!{g19*!JHrxc>cPHyf)9+;4G#83Xib(QQrev<DTvQ&a{}N3SWiM-qg`|@bsxnJ%phzf$FY|D?(O_tot-nr%FxjvQX!^NImxVn)hn0{$W*ZB4d^SCp-Z1HI&I_Wj(`PrSbOZU@E2J3<G@3MASROLwIV}z=-~Ee|T4Bpg^!i&fPlk$DGwnINkEN2J4NjR#ryfgHb%Y4A@JY%U)_NCUcLjq+oaH#3Q9zno=m8v~g7juxa0Iy2`DwoAbm`Nz4+r^2xidyuuThExZ{XMSq8*q{`m?0uSM&AOilJp6NWYx8V%^M`B^RWf2}S?0HzPf74_-zBVs+whnZ#umjw>^>H()FQ6GzYr;EW5p*8)`;XoDSoaw>z`B;Ww13&Cjo2x-#(eM#6*b)5LM3XavC0Iu<E8K+YIYQbbiQ<;hN|2eCxDvGJ%gq>EtOHefZ3;VsKsMaduz!y^~b4yiNPBv3Q~qZI-x&Dlij^A3NEh8su}ReHB?<?BG3z9UpZ7P{-tuIRcFEEoY)UiEuNu~Hmn%N&*)NV#>CYDmPKnSQg2N7(J+SvcD}!mSS><Da&LxEcCZ~d%kj)o!!*R0gB47hxn`T&oCpKa&GA_|==$Z?%M!Y}bOAP-eGzEjLjdSm$Eg{d#gA%cxqy-fZUpjqNe&nSHt1*+(iPr^l<@tdW_&N?8RJC4wXvQQVs1r5uv7SZfE-o-G#h|7@P>o!yi|+6CHh_X)+2V5pf-f#DrJ^3S$<>7y!%1jhta-njFnA9C^Dymob}qXh<a*C`a^u&CjcXff1CjD=qZvCE*W<OGOAQkCr7D@bpD(z5A<-z9@_78`=aR?Op2$dciG!cE<8ed?yA*hWDZZgn8U3hu}EJ->DM%dB}R%rm2CI+mB122aZ+mkqGM(3c>91)%s2y<`ah87)Sl5P>R({DSlhysX>aR4Ngqf33Xwz}&}u}ZnET4fvY!i4<BeXoZvF_CN>VwMZKOeJjf$LBTB`{T1G(%=W)ro2nY$8lqj&wV?oi)6vQJ}H6dz$dEFApr1BRrTFQ3ACnuA(5DukmvJeok-LfNzQ#4kfAwqG1%g}rLA8UH{!OU&ZyoXshK&U)RaxCdB-tucPA4y00k-JIV9z<j=md?LC&Achx>iDKmq4ZK`rU;7?~gD#=UUPFPm?PbI#X8Ema*KMpCN^<$J3#5h6yg{$_#Tv_drmVY%&JQ@7hZoo#>~0sEGbmcUQTn}~RY2uCc1lv&bt94D>T4*_2DKGT7JQ~UZ5{y*KdlO@!5WAgB_72@eva(wf^uty`<OSOv}W*%3%Ts*MvY5VzrDzKx34N)1->yXjW^RFrU70ciG%E8<G0?5TdkDpFjr>Q<SQfJ{lWyszH6&z?)4lj3*OkNSN6U$bP)6Wjyla}dmYid4q&1qmnTqpGKZIkP*I>?3E-(B#+!Xh87?s~t%o*vD$CYT5h{oIu_-b|$0NmSAA6n6+O^(rkPGDxUV?|AxEnzcoL|fa5afqBi4r5=hj5@At=$q01E2*E6Yjjj>!#6)n2Z*MC0r;q@4U*^$J_zhr;|BAX@eQO2hjrIFgb)D$)S)yTa2x6BmGheAZ((%yW<54tVw3pk5t^LJp>jiZ8oK=bzKpIM^FekcM9cC^(BZ%<#dKCDiJ-=@hp<CJkFOg=VG3R302>4ChILAYtW*RXvJyt7oC>Vx5|X8Nbuy|0s7Y@?OPi_3$|~zsr=UraGPudh6dZ{k3!A=YPWOnqVy(5xWk{uJ~X?qP5Lp;&?XHjg7{3)e}I8#Y9+&5%C6|uZTyrSwty7-!j8WFm=bD>DSFH-=!T5IfCAG$>V)0I_IAMdWo*|*c7nm)GC7=#W?3sy)EiOY$5~=rO5rf|1g=5q$y$I}c4p)N(`ETGqC5UR1b2)g0Q*Z{#l6tQQxTmf*AR)o^b%fv0&Rcj{2zAcUV7<UH-kNC_w4izt7N#nsbxFl62cNult*BWcE;U+!I(Y60S(+=w&P^*cuS(|igu6QE!Y)$2PfUm#{#0{TYO=O=gATsUDf0eC;7xupo>raL9fRsi`Y$Uw-srs_DRm{hYqNQLAB3U?wh&5ziLBBd4;9ixj+U@8X`S3MR}wwNolTku{_zNqc@kvFX0YC6q5+E({dESGDP-GDpA<9Cxg>o|D^pyyF#ZqC#8=dw4Mfz%>?@e!6TZUK#=^(_U;-tYJv<fC@W`PzO}vcXlMmy3@A9@&gAWU#f~paJo*<3l{E1Xkb3gXREDw_nL~Gm+=a2{V4n>tyn_aXf&u2WaYu$z%p7&9cb&5ia47E2_t`JHBL2mDDV@v6t3|OuGg(58sG$bLlcq9<+CyUMe0eRz;ib<GD4{(HilyjEtzpCz34XcoE>;`{xTv(L$v<o~{yNmlq@{AcL0sq?G`G!$iIE|SQHshPSd*K{^tx)2+1M*rnEzqrj~=ig!mCPUVx`&7d-RAF6K&)`46BWFJ<Nt}uY@wf)C*@tk%ms&Bp^sM1qCWANSN+5Jan=E9b#Q>Lec9P5Y~Aodua|N)`3OUxgy}zV$cDAX15$HK!*((@Pn?*rBkvPIOwcm@f>yW43vG>I~3Jx31q|y(`fsz?MZ<{;`sP+k&WLA(PeDR_<q`BMrW_M>aWX_|NN=03WOg0n=PM8Mjrw!TmcsNur(l)a{x?%8*o3sH_-tTp&`>OTUq-y*M7@>dn6)lDqq#b_gC7tmA%CsvVGL8l7aw-k^upr0Hgq;02Hc~ZMEh`e@*qPb}TqvVK454pYo68n3NyMdx;LCaND)?_xG1>pdf*O;IPlEt}K(B7k}uv``?;&Kd)(>?_3=6v$l8qMLF26J+t=6u36x7vSv9dhST5Q{bAiyHbqyE(hm<(q)w3CCHT)-OQLrW503DaVgRIPxv*YLB2GZ3OPB`^<zUhOShv@VU$n;c?_EnCbFwmD<Z((&0vG#DJ;w-3=sHuWW`vlduB9KvMEv@J3P^>aZ<<|_{SEr)upb?K4~Os%UzF0jFTc+NNHI}?8QWLA$_Zc-ua#$XCIgSgXuHeBWs#?3a+b!2rk00l7m1N$Yxs)#bLDS@A?Ol<lxAEid6r$TsGlh?boAZGKf@Om%9?e3=X+VJu!1tK=!P=Hk#nXm)bA?$CLf){KT1-2%2K>YVyzZNHm+*mvJa#C*XrTX9+lw~f?z59yi|7pki@DQJ&3E!c9t|L%XrFSpQg<ScdFi;)|)IJSOEJ$Nv(|2pw#@Fq27zUPIEiDdqX>YbvLD5ZT_wY9?zCF5WbmG|M`8kEpHys$M>B+a+jUcyt@L>Mx(S1E!(z&n=iNFjI#{mJLiAQB}8j^MXFUpB*>mp&)ge)Md@!D;|$B(5gi$5+77@2AC8kZfz07NU7}whJd86A;5rQweeADy0fOwv=0qR!411QryKxV)I&&@gHRCv6jdg#*oL{j{4HMopT&-wZ{qfq`G8%K4=K?iuoUI-nqqSi8=@1Mzr2t5>zfc$CY)5}NP>ZuWYbXQx9AV#)TbrUBWn-7SP%ppi%bR;hZd$rOnkt2I4F$r`U+vWF)Rd`r1D9)bm)>njv6$$tkIbk9d-rSrb1(oLI6NK?isS)tKugkit`Af}hL4Dmgvg@i5P2Lh!~qEqQ5>a+Gz0-jFi_H_02u)=Sh#3Dm*l}1xwDOQ%I#AG4B4Qhx{ZMR-~7S~L(D)7mV}|NYQs~WaFFH2Egx>2W;IQ_<aZ3J3j8q#V&8{CyeW<sp^GudM?!6@8eJ#dhAI*mZ<&~q(>O>VX1p)eOeeo<_Nfcjs{!lrrhbWdz{DNBRh5?$3Q%XsI1ilKkRdi~>=zbDoF&&rVkQCyvii~_k5eIJi3&;Bu%9W+Xj8a{enUdE!I#kaC@5GQB}14P&kZQFIBL0$&eq|}tEqjdk1_Z(V^cloZ3ZIAWcfI2!>o-mxxyNxA<+3bsmdK2D-r3OlGe+<=tI^0wFYE4D-XUI<XG9+Zw<PNfDIaUG_1y&^RlJf>r{a$q8J>QaMtJ9nq}aEYGqa*0lKx=h3+lk9onmEcqxQ99b=G`y}%Wd#l3V^p|m)0**N6<P31JK@GEV{uF3=2z(y(A^!9&(F0c9J(vvZIiI65i_L|~eMf{kbU|ChC_5aoHC%0O03!ftoZ2x45J!J9!;=`h{0Ih$M)c`Yiv^x(O)nQbiJ4YO0f>d*nb>9acEh<1VRG{n}*QU_-EUz$>pOnq6Hd4sHc&C)QYP0I06HLapK(?sXf#izwi_$3)4eAovmbO)Hpl4W(a27wc_@k@jtkd1Mk-#Hod{j*Lu%-2)4U?C$SWz8}ihGCKMrhSEt~l+WGB91_f&vi(58%rCkYCkRKGC6we^T?sp{=24i(s&fyf26I<0*5!e?WZeZU%)$n;FbN>|=a5mm_o_^l&5#C-s%Nq3^t+qg5Q;Z?*`JtiL8WjoLqXFNrHxz<p<ZjhA;5r%3~)n2P1WCz^!FOLjlB*N@{8S!=L@EXp+`Ma+2(=R2qlSdyyGzG*Q<3Sx&*kTfR!rj2z&Wh~!YkbTC2D#`7WhF8^hi0bb$=4Gw;Jqp7P+G5ASB+W6tWVhW0K79WC`O+LvW1awRc%)m4PGcGvsU*URBGu|Q2FTYPK;y;Xfkm2!*oV-sF#p#<qb`k?lQ;fVyvQ%dh`|MdK!rLA9w<z2cj<Sia}c?yBGmxE2g>?p-uRo2c$nAj7b!*Z+QA1o!>&|1j&B1^a9w?grr|QK3MyYJVQW%&4vCS(+z4{`7j)OdLVii6JNH#(`4sVWW>*&Chsp|g0I{o(FpRdiQHcV4qx@Lt3@`-Qs4q;c2a?(9WoY~QVQOtqfmg?6&;TxE{3r&rkD_7t#aR>28vh9?7iBgzOYCiWqB(J9kM1Tx9N8DO_9~x0WN2~RDYOgx_qC4ICU;R?M)o>LM%ijMZXIZUT8hjLm`6wea7fJmU>lz$5cei?>*r4(0r1-mahXB!RDp4c%&9{>B#7va<_qiTciotPV`Az?1?Bv-_MCN)k4}U2U9lCWIgZ0;AsuM9W4EKLhiI|&b2M$#v=yXjCXTT<HXdmF?F*@aPfX|f=depbZ8Vk(eIal{j%2oRv$`WwYybuL2?AxxKwew`z#i#A-KzQjwPnCV2~d+$Js%+e306^ib5b!!B4&WABRT%m9MtD~aBvYr<Lm>C5K!b!$`a$3od#G{cBoOF%O98Gd%;=KAOA!fF6VQEb=6OjYZ~>q{%WshM#n**gbdh{g^#bT<o_TTS*3-TO|?#h5XFTd&k~5&!UD5{?HOrq7EQDMP;+mg0K|mDhfxtJ<b{6)zM7Q$hC6~DaO@%i>xI-B6axF7A9(Xl0?43MZEgl{+Q&9<zezK-uk$9%mf&o$h)P*^3!zN=WfWBbIirr^in&yrrk>PC=`leH;_Vwi$KvC0rink&XId8Eh2az7@`UdM2g-@Yey@Vej5^q$Use8+I+J@l`dffzh9U?E$>{w1P|XfV*JL<aL=^y#NIiu(Lqe*C-iz8V0M*iZTM(xDPFwvsM8J>yT-)^rB)z0(9jH~Lj-C-Kd=0~)3{sQfSU1)&glkXT7%oXB0;L~-`u81+_gwn=;~SAs*iWP-4bC6fWKf7`bVsvRxXoy_QfR21VqWfA{7eiTxP9Wn62U*DttSv`C`1CO^rD&fsT3lib;dAQT9u~2ubRP(Pfwh6G;<z4?usCwcOA~gp;RM;-4!q-V`Vo~Ofg_l38~k=SbR?!AX`%+3D@X%1ojTISkQzq3_S#fq0nxsDHyVv!Es62$Wtm3Tq9N_I%Rd$ln6_ZBcN*rpVZ*SkppFA!BL{RpfIw`r`hv^UC%v-D!D~4iu_eaH6+!s_nw=w?qR&+7czV};Z$i6#3LJPp$?hWW>jqeOJn!VA3LnYpp5;a-yb|WXqUXWD&G4rHl=T0I6&~UKP!rtA@)3rF?%6ocd~~sAkiiucW98gyy_%V^uQaFexFfwR**txsq!owOyQVM)lm8Tc@kxMJbbfuJx1bwK~g*s^~~IkY>=u%K2Bor)o4JncAt84R*0x<H*ZTjdUPrM-LWp1W#@j)#rHy17o$oJGtV{kgb33Q_-%TY74lq5-k^;a9lyFz2pPhYVL;ZBujaIi9zhLfL~k`&Rkuh2Ygd92&Y_BprVY)6q_I-8hN=)70(fbur*Vryb8b49w1^Nv;HUYiK!{r69o)uGAcc?y4!JKI@w*w0F++L?AdR9H``sSQ{{+|7;{<<*q$40>0Sb7nPM#{#R+hcPMmm=eA(mc`JtKzQac@o}bGIod2%R{DO)}|`;2W{=Mx;3dFk#XWUdoe5;t8VNwj$s`$c#UTI2kf*GG@%H)&Ozk%N@Y_W=i{JK<jIj2E`lq1nAN(h*Z4w5L_{!@o9m-=R>BSGtn?<j%bmmcAz58&2ZUhqyY>n?l3+PIpW12ZEQWEwxMJM>dBOhjoR)-7s#VJY)3-+EVY9oMEhQ4gD3eThT=sAQ*}Jwv1*8<AfY-+EdXDxp!6UgIyChY$ouup?{TU{p2^jv66z>f5I_@h!h$+^9W`8O@I?*f_W-m)N2A;dg8;g>Ee8Fj(aEl~`IM?ff&v6+DlwszoftzOPa*YAfIUm&DCW^XS#X!kw45u_vOuLd$^%f}cA^&CiAf}4+<>ll=y-ezRZZ&#Xe1**KH9dk83U1%yB~w7{8!E$Qxn!q?zfFK@uo|~Zi~!X+i8+0gE}2B*2q_u9G>tA98$(bX#e7D+a2MF{EtNrX}v%qjsM-3JmY`r3Ra5xlh9WlM_myEw9>~<!e^E>yeEm(yhj>kvx5kqtkZFlP6GE5fRl4fbaTL@>iBVG&mq!p=j|NJ_?VIpkXF=>2%PA5z=8>ku-aWpow%kS0k|W~4+z&5;@<#>+w-(0o%$nwrgZ)jUmG3IMm>k}{~>-Q`$|%?K>-cbw3-x196<8eBOy#514ZTn4q45v+=9lPI}vo@2(`TO^^jt(Thy!>AG1<7YG#Og0*S_+Yfu2ybZvKIwMjDQ@Z|sr3b5#<l&6VHmM7|1Cs5!lVfV$t2T?y<r8JC?6?$0Ehs!d}R~}EtBTX*WMf^kL-%HxEDl5+Q11)qqui~Sig?Ud62`zSEW!R^?847-tWIh!m@;N1(HN~ZJyv!<pK+P`|;}l7u*Y0Nt!^eD+1nR<_bdUl%9H<mVJ6@<jqv0$_grOf%jr#Zs_K>du!gudn6Yk;WGxUyKEDT4We?b3$pfeg{Fa#`}Nj)dlW@E!f>G^ULOqPJMCwXAzix=Y_b`j%T48g+r^E@tNLqE>NXD!k^8fxc~{MSD*^q%uQBLc42plxS<At!}Lz!A=PaLDY3oOk^Nn1m0oF>A*t>fnvVG9#0X-`%uNV;&G65;F8<ThH&7L_!H(7p6O@z}HP|;c;JZ-Iqm8+TeIkJ@(GAw6^1SrK4s3aIvsuGzt%4JQ7G2Sc#QBSNxV#tn^|NA{-4WlMVhJUmu%um6(IO?T+N~A?y)fKKFvTG%Ofri22YsW6+dYd#SCre1=^#w5II22@*z;1o1nE#%~<Ejj7gzU0Y~UYW<qOL0=JDWJ@(ZcI3SE7{Z`HF!)X}8}mVo5q?|EdSnrSv91L$KaAo@j`g1Gipxd574gh8(?fwp)-T45w5HwNXR*}NpXX>HDBDO-!O^#*#{dx7Dvk$I&@bJ}^f{SoZX2i&br@1D5=F%M*+@Z&Zz`rAdJ?|KM5*IWfy_om6>Ot^-Z@p>OFg;-X^{zzRl#;}Rx!_l_Ir<V(K-OKWFHfufg7Yf`tDpv8H6hhU@-gf1igP(7RbWTHy)bd3iymd@Nd;XJQB-G4oj_pd=O?(jG+B90#P0_^2=@n0o;sIJP-7-(&4zU8J*>Y2q#0<aO72qG6Uf(H=JU|BFk@8oNNzBQf9>%(lK9^0$@5|M+zIq(>&tRne}ub>UXuvc<`^~pM3>JL&dm_^Nz7~BI9uM>{7+v&tJA?b%mWUN+TrMMThl%&?GaFzvO?<qyo|g>EOCPd!({}TMSOI|M#GyfsJ1mq!ufr)~c>aQP`fQNS=NeHb3?}=$oIUOB}_3?3LR9Kvh^&Hk!{~Y&ja?>xSttQYBvZPzm*>MkEWxHRs+^nva1<di!OB2kJFU9emsK;)>baM*OCK<4AZKliIF!Wcn_ZtDtt;&i?pmjSEb^a>)r1p}-QYtK_hC;z}rQNZgtzES;iN1Uv~dKJ6GO73C>_rhJrll(cRWM=ta`t{hzhNN}KC(@nOb2)uNRAL~>P1cIN~z0;F<#(L~SCJE#r0cBS+GC$-N>{Y#Ypg8GOtZ^Q2JA13#z8zb+YZ7Edj!r<PzBkN^7vJu^{xBkR&BQ^HQTIma4z3dG)oU*nH&kj@6$R|mJVaOLQv7Hy*+x-L8Dcn+Lt6nalu^>$m$gNETu$$6=8u;QEp_?t1}lV<GMPb<V6t1zGO-%t7rTJcl8D@CYL_cj4&oJvV4~g&uST}xS;9uDdkI4tFm-CGA7tnK&H|{)V&_jSb|S(vi&JFK6+<5C;?+cGU>7<S<4WU(75fpCMw%(7ftVHE7)bSS-EV2Y8L7b1?*4)5%V4!ULvQ~m(`-iCoWg~g#T}j*i^&e6gA)5X8c^?<Y)Ok*GUD!t!@^ywJT&8iW~j!wgaDHjf+M8QjBw$z#fpMYu^xI%{0I<}`Sk{)Da<C}HDF!w)%2kwJ7ITFZyla5`J6V88)uZOXCp)qSoim@*nqx|srtgfIb~2(!I4C2XlnZv2nsuR&r8C?k?j2ISf~;F5X+n%^esinLXv9bybc7I7Ryx{vf2x1xhotW=2IUKO4zL)(B-E>s1E0=A2~qaXXhy4vEgR-1dV$Oy&Wg;=fIwJEWSNM2rAcum%WdF3dA)w*5nGQKhnqgFv6O<ygR>N6O)4BJQXUnD+E8+!(?`IjEhpJMl2fF=qIK&VY989BkfU+a&h^8xSx#6<bj|TC{+wRC~P|+I#{rMUDZ%e;Vq{G$<ST!bbRnrfh!mOMn%gDKsMz5OO+G(!#ot`=Bq)fHE3`A0M09Ai-z1;WN*m#qRTL73k;>T;14B2Zf%cpngSPK-iLUOU44Rnq?`?%B#7q4_*(;R`}&gabv>4*@x5?hD!nW&T8K9l2LRH-Wb7zX)!xEhHovn$wLZha>nbE6+HGY7=Y#hx1S&A0M8Vew+9uKLaSk2O(>V7`1WG9^%aIf`W+3N+#=;Xc=Yl?|YP-OplGu=!MaZ+XOhV6qzl<XCGu~{JpAr-^iH$IYvP#6GW21>PDQJ#5xSdzs#15Lj!*jGwPht`u;z)Ou!HXmUaM0xBD+|biRC{+eD;rfnY(+@J#PX(`#5`Bz!@6UTSt4~Xn9+44?Q4ARE8XlD;>mUF=(U#{H5e@fGPWGPctb1ly#8%-eP@@7BozUTUn*g6x@AY~dpc<$<g&CHa7||PfWzxRq1YbqgpPsob0A8t;M9Rp9$n8NZ2r<6=)MWrInt&tfXpaC9KbDRj%mZiVL2Ly7U$Fvch`SX<*R7oQJWzTQ-~hMxuTUdQAHR`VdV6=o7!RLG^E!OX(;2y5aoS^|8aOjstoFEKRA@TzZ<s!XgDr9_6YxQzoFQOK1~PFY>N90@%;u&f@V?MbZFR5N;f>(0NNM{b&k$k(}#~f%s5LGx?p5>s^pd+P5A|8PKLA(k~KekL{<TrAE776i{{LQMxm1}x?zUefIj=BnT!5T@wX19UKrZihF1zQ9+x>}r7F{K2VkZY?~f}22j~DPONsm34iv|?N~<?*YSwmr6~lTeK5kUra->GlAex>KWM=d+p)v;i`y*`2d;`n`VqJ&{ABd0;PhEJ^#%D_J1J=A#J8+5a+aFxkOgHkJ#8hJH2F<G?_r^k%Fo4TzNKvi!#+a<d8O|llj_7e2*vY`Le?wFf#KWwJGt6L_$JsmwPcIBoY-EL-+Y!Ub+q2}L^4aC)bu=sX4d*>U2vKC(73h5d53>a4?W8=B(5{@wT=5Yp1>8m9zV!0-!jSA;wG2qQHe?(H>#T8>R8??rcoFx|C$u4?;s++DLkqIJ0?nt+*(NDv6}vngjBBk%SK7-sL8Zjd+hs&D!bBnf<)Z#2n{GmcO*?=hS@^Pj)vCXKQ(>M`R{#--WyLY$qMTnDTzJVM7C`@(Xv764xAKB}&SspcxUVJl2H)U9m4N$PJX?J$wMxgPDuRZ_z0PifTI-2R%7#r_2ayhh!Gvi0Z#l2t(1s8X@RaVLI|t(aKBzfDdrL$H@%*F4l>0Bq6gZh9UNT%4y{m!rPQbDrA(@==C_9d!Z}4ZgQ5(c=@zP4kW#+-o*;f#S?P)t1^-acEZPgyeYJ^Tv(Qg{@cM=Y`3)%_LpgQy$D6M{0T#vUd1_dgpuam?He$fTw#0o_RQ5$FfURPy<dh-C+4*dMg0Td6SXbO%W!2;1}H_V+sZ+f?L@6Qxa2Q!9j2bu3VEc|mTNuLe@?Fy6gVW2)UoQo?syX|J?u@z}qKB)>8vG2CR;=@kcE=<nY{i?&*St<Yixwi7^Ob+erWwRvsDq&m#)iPoS9)2qB|D^Japdibo7YYa;{M8{83Y$rvXKAwU>Ypr0JY<g|%XjQEz6sgoe$o)!ulFml4-XESpdw0GXO_M*47ARY#!Nm(#1H7Lp(4CZ0s3e4`;D2khrFUK1ML|n)nUcJvQgjOLmKKEID;#stM7hDa}f&2NDInQxn}k5HWXHa4m{v^N{#G<x;<egOo69<x?{|#|Hp=?$Va8ho(wTlmbcq^FC1!*H_~XEt>c<Sp~7LZZ4g=utv)^&8-}T$?YPMc0I8Ssv})LJ`eN#y=)(ORCTZ#gVyUi2i1@XYxCzt_t_(oF;7Gpu9;%PWdTR8tk%@coYr}~WeII?bJC-|WiG|E#lAB88NYE(6P3^4!wM%YaL}WuQiBSqFdfXQ>*$Xfvs~nPs^$75j<Gqmm!ezy(Jk^w<%dsl!Up0p;;|rJ>x4#IUXk~}SSSs>BCwfU@Bzr&{GR^$wt2NrnmsBc0tN5lzMvME)vblsx53ae>j1p1_2*JH_GlVCQVOEqWh0z6LCuC3H1{g(_-!!@7PxOX!-Hn3H&UDXc@UTD&l2dQkJEb*gPaGm(R&xD95&!9bEz%Y`3YY5S&~77JlptC#c>Q=GZ0qW9j92krIn;ZS^RY{>9rH->d_%V&i}}QK$@8QF>ULT~yjR)=M_M;-FJfH@E}6?<B+#15V!K3`oPfH>gX*j%sA1ra<+L(>`_eBhF^INcLym3PII@<87@mo=9{X!1BlHN>?djAg5xHj~2yo&AF6x~bLlZbfoP_J2aH?auJiOM=Q6l2xfT=q@Tpf=uk>IGgse?;jZYtJYSG)k86DpWEE7pTO8ht%TMViP0x^1w0G+-kth;eEzdb@?v-oTK2?no6T4$qIyo`TV1W`8U;3x?}<0^OR<0R#KM7-(Kd-Rvu}-~gLMGzbkr1EPu&E(uz(0XX@QaquJunA^}yL@>+j9;j9j=TiggxDc`7Dfbr-#+JunY9Qf;58MX@QotxJ>H@MUEej}T$b&=6mJ~k)hX*7gGLLt%Um}02__K)9sbh`P`fQ2%dRFBw{l6K&ebyWAi^_&noBo?;P0_fnj26cb!s)g2FP{q;ZvR=>2yx#+-ejhWtQUDJgYNF75dST%7wYKtK8)h~DjcMUvKW=yFVo`k+x4nuABQK#wuVC@+HM<#l%EvHdzg;KgEcotj7dBcMW18*4~wB(iBMra%T`KY>Zi`MsN48W0A4FxHmX7Df}TTo_d-^NIclO2Pt78Mr~2xt02Hileoq-E)%LiR^W>ww)HOs9bA6JVNXl=M&qBj9Z5Z2dfpqb>Tceuq&3KWqf&9M-U_ra7q1)#A|HxjXlXoo%U2%!9k=+?S&KCeu(tyOCIIEH2p}zSEpgEyct~r1GihW^D8YY?eM^vN{9RTEc9kCBIMEGJ(4^xukw9>5(cFH_p%^3UQ3NW<yWqG|0%mz1Kvo$K5z1a@MQI>pC#y=JeAdfJ|Xfmxi<M4fNwLy(c#<i?9jY612un8B257)>2z_OY0ZJSNr>Lk_E9tkvJ!X0pv*+Ht3cN+IJ%fa&7?6wcxR;moOn;eVKpzVZ^i;}Bs{3MrBqrL1J{*~ty-N<QQ?K}r_FA4{$yEBPoD-Dgb08T*UaBqOmBgz!{6aQ`K>t-%}5zCcaB*>T&E(CfHZitbG)PYFm8S9P}>wNgSWk`y2@@@cc(5ap?IRr1%(`n9+4LRQll>+^>w`w{JX{5rI@s6PP;8#wqxTp~96bUL<IwD{CBvk4C4m^QX!&5A?rt*254zM0Y4A`-=*96%}C?>7azJMf|{B3-q32_<xi^$yWj$5Q4Iv;Cx0tGnM4+vgYY{V4SmhDR#2qxeVLuz141yqQ{6`_(&+w#5QNy*>dM6@v${a^uVjQn*^?oiE9OBb?mpfd$8i3=3}9?kg@ZfgP<46<Q<H*jAbp%F1C;butNfFKQQn|jUFSs`V@;(^W7QX%9j3RayM!Q*K)5G_g<?{o`pP2WOM0h%7Fk!D#M#rFRwm3=`!!&Nt#&1dvz)CPR+3KLEsep&TnD6t<ST3#a_pp(e~B_jckFGj)@x{5cFIXRzOMp&rx>w}{$e4HQ!+Xmc6*I>!ED|)?Pt%rh&mRDHmOOP61Q-U|_55i-&JVnl|S>xcNF?d0@-|gW*b(W3Z0MJ3YVc`lDp3su&>S9d`-nb|~=3{soyFh{0zGpB%;*R4D_X+-*-C?(o*<x<-vvLY`3;184Iq6NYw^)PjVlRZQS+*I-|5>RKFJ!dYWD&&}LwXuIuYY;zF~%J~Q5dFony>xOik{@B<C){b`=2yin2b)&Xy4mSiLhL<5M=_jEoZ%(wmu*?Kt!tp6-eUueChs!ph9Yz_$+cLE-ZJ12-(Xw@r2C^yA*mH8ZIB<yGuneFQMqDbnNwL*am-a2iNh3nyF2H&%zy@NyTLQp1ypStZp2@N&!};FBXUA6|wo%Hc%>m@<M4yukf|Zr`#j>H+m*R%wgbUTlbQ)OIEwLQHmS&kV1Y5@2m1T`eyZmL*?1RT2Bw<kRQ{*eP1hk@31+F*z{}^po<2=%a91yuu9q_frLDF(DE>sMyUtfLR`$jlhb>r?>+Kml{{+-`p_eEMgV|l^vh4C<H_@EJaW)Hv(x*eKN~qpytFwHE?sLO-r<${&NE-wY<*6h4XSLDf0<ZpCPt1qlZR#)F73`^wQ1Z~be}tYNEx=fwslE@TfNxlaQ%7p&Z%k7+&qNi;o0Psu~-m8EGEHrNPDnp3l3LmvG9y3BO`#t1jR$p+?(C`xn5CFj2jWB!_LdirGBbCz9hC&4YVa$ijp&O5jOkSN#B%{7UJ3iIS9QQqfGS0*eZ&A$Is#_-SaMla*(WUF|gjXg1FE{G|*?UMum|vo5ib21vIf~dh*r+e0u7l28A|$^dLV&nK*a=C6er)Lk4j(U<9<6s(SCn;3@-a4(N+oAf*iu#hlS1Tfs@HXzZfENzWA)WBbp4YcK6ip4)l77wX0-lk@h$xH@qy+a6*T8N{swvrBjgEGR%L3S5xBgh9=|iFo{i0ZNDr<|}dtPkgt>;*vszUMPjK|Ha4MO}k7U!t;1#_skdHhbpI51+Tdw+R$Il_+Vo7c(y=5d#5lp;t5B}u~J>tSGrl9pE5MzSMN`G!)%oYUa%UL+%dyYfL2bCWNmPq^rs?e)XKR{Sws#<OLrYKu2v^#&Ev2RG0w2S5>f)HN<k_x$=o5Kg!T3^J#7P$R9z!6`TO8^JsV;F2c2CvmOToQ`Q^hF=ZHWJmYTDZib^~O8i$&W$XXge$U6W6G~mRcgM1Dm7Ra4xn>Y+%e7xCLc>^~G(z^OpOziYRdZeC3F-SaogeaSeNd$c}>XxrwDH~s+bugEXj4)^jnK=L&g2z0#;&}Lhy7qFORgs#QDoEPkVKr|e-raUTGg<bOPAF^>BjM!1Zdtw!!!Ui=qW8w5*wY0**y_~;+k5)?%^ir@<U6}hg?QWz%}d)bHF}*cT;#|w;y$xp1=576`_3P`NVAQmrX3c8<mkajsTRSu6~j>6hLb0aRO(eDMOr`*J=T$4fy2B{{-W}vfhoG9JbztgcchriRisoyYEEY^6jLc-)U$PcGWEoyA2ZZKX$~mQVsH_7xw8qSctOi)FhgSFg|^4T-patE%n&hUbm9kWS|W7PqV-41WhTBqxIzc78u^fJRvi*l>Hdv~T_pOef>eP72*~{KEJJCeH{}~cF?LC-9H`3>1z5%avr}NwTKWvNv|e+;dVnkBT}N!jDE68&hy%P)HiKs+F<g=={kRa}UKd$&%*$pHkDAkj@W>yAnP|6TKJQ|So-2u+j-m{Mqkh0&P=Z!3k~MtnV%E9+z89k;9Cu}M65Pd)nIB`Cei~KIDkbbX@a4k7kfqV+3r$Qmk#qYoqR~}ki2J&99JeQYi{_gz3vbVtsQ6i`ue83(VK~b(@ekS`5H?qw7m^}ro%bNSwx=34T-3U%uAwvsZkHZ1#^;2LRy5x3Q^5>zceJJnmv9pdJ>e%mv;j_!$QgX(Zv(!Sagg}zl&4QQv&SgO)XjdxA=@O7x?+<MBO!4Yj99v%ORvGKXXEc$N#}yan73Cu+aLi^C2~deo=DqX`T_|IWSsQzEXI#Lxu|Dr+tuSG?e-=NGzsm8hz@xPefV2~f^wD^*FpLFB_?@L>NQyS_ca}v5panU9z1F<fr&8Q;D?;>9l(|ySWsOl1Quc6X&^DM0PUI&&wJNKcUj^41P)h#VT)ph{}Xfa!2+y76<{MW*#|LXG{ZAPx<mfshyLoSj1oD}Me+rIJk~-Gp#at&ZdfnslE-ode++4t?n61k%NAY2POl!v?RFuP{;%1i)_gViip}t&!XgNOBakPeX{`2n&u9{w`L{R-V7ljV*VmL1J|)JY!=2K^8MB^f2F-lIzTfkdc4p{BolJg8$=RDSw7nXnOM|NRzY3;`GC2WzTTeLcYhq1NU%U1Nq{x1nxD#NdI0(O3mtouRxybnoQF23IKohMJG&4RGMU+vjX+yH+FA`iOUb*A~Kpo&&&F7d960)Qv(2)>v!I*5^UKiHGfh1`5Df=7rP1@4bu(pUg7-~KKJJ3|{oD}vm-S%D0`ep_Uqq-F^WpaP-#LIZ`*xM`6Z1yS9(UMmO1Je|JH;ebsfYEQUGD}^sUUB&L*z11*c;_G3VEWSOU2)2`iYVjbarNv#Mb3&9vVK(e%1bnOo*dl!<P`)N3sk+K#XV?1uEF1{sRz4!ryyy#MR`itefr7k&nw;yTdgI&vJEJpsiz(%v{KsP)f1pv#b7Ca{#=Avl)69fHhdk+_n#@SURXQi>(8A?;!R?`(L4_tk=I5~n=f{yNT-aFpjotUwD3&=pxknY-@oQu2QuK8cY)fTLb7}@VY0c0x|#~WgzV^2p{4T))F+P<QQV_M5UY}oMBghCn<CjwOZFb9<oyZhY3xyy!o1i49`*K+ZAS`CYuizD8i9pFueO$=N*&|LXBEEdaDx6TwN+^lYtWufYzTO+N@0ojYD60oR?m^<{5?qmhL01Z2Phm~@)jcUJ(IU~a|f3prr@|Tk&C0K!NC&eCDHD|s?aI||0~cHgx8W($(ut)xPHF@;dY@y@NUNn96JXN1`tdF*Y^ii>NTIZJ(3}wdZ)i=i5z8USNy6FqKwtzN7ddjXg11&|M3uSV$FGyl_N}ww1s4egIxI2jISx*DNU<w_eowN58j+fd&0edjum9V;yI9fa?R_0zD?-W-HR23-L6^%IxGmy2Gi&{ijGN4LuogDPo)J_xfG>)M@>AaLxRR=VhorQG$Y~(jX-*<n0YHRi@%CQ7{5@KTuLYn;pg`Wep$zLGlA4l%+k-+Lhn$Grv<1Vb(Vy(&v2@Y^Tc8t9(?GI$<^784Mh;OMGS#ypc{`zQA^7mhj&8;UBcUhJQ~vsZT>v$v%@Ifg5_SXa`au>6E#TRr<2$%yYQ|A*HEbE=1%P$<AvOvf2lxM`1}0!j5UhyQ{zi5R!qg~-VQ`g$J=C*!S>WJ*A-DoPUqJH4LVN$wIS6uWi;ae)y|@95n|K};;6@pbtP&MpEmatb)Jl`o2Rk|EFMrFk7b*OT3>U_y3*D0^SqP&TzARUH-oeTH=rSGl1IDVOSOy=gu8&oou@$I_Do)3)~;Y0$xBzf-G5>7np!?0Ad%>wGT@`eI3W4d#*P$1^BU!Gp^-^8l~4=8DpiDwK=^|bFr^Z7xPgWM8g*Jk-eK@^<mCCp4GH4$mLTY}hCs3<$)`&z<y$qwj`k=lZP5T$r}VY$9MB?5Q=6^{6C<OFYBqEYW1r+#0fvypgb(rS9|+j+K@Lg4MGGZkoMpP_qEALH`+A*{oFVt&E<1{H`h=xd%(uUt#u!CTzpP#*E5boeJ-Rm$>tf&;6QNX7iyzpxvP~AWu-UEGnaV>oJcW)0NlfhOy_5|Sh{g2XHjw3j$<O~jHx`~ishRu$Zxvs^AIm;XK;U9Ia@!H%8@+8HKW)lhzOLv2IZFD^QlD&7o5lkd*a|DSB<Bp{aqv_ODWc2e&CAhI4&2vMR{uN;<GGo1@v6bSd5<Hb%t!rOG2m{%349=6{{R&Povy*l%C`wzYSx9i`cB1FkcFjhoF}>vXhXkBS(ve*G+pS#Yfo`FvfaQ&w8*FEt|)<fFSS3d;OYbz6(TNf!_PL1M!4n;QD7IJ_RXu;0lh?GUCe~fEnIAr9go#*PUgDIoxefZsUr#VPd$PbZ1|bH`8DjvT%HXqKSv;sRJ?*qgs0MA?Ap(&O)l{R>SVM2n-^NHs=f#q&xgXY14r&^3pTnV1y0#&;r`VV{DvOZ*<-<M9G+mg{7YFCn!@t97*HI};8&u74RT^aGfK=-tm5gN>E4GCb%wW%(*m_z7gobG_KL)C(46Uwf&3@r@f{t&GvO8>hZ1x!Yb2>M7oWm2?r4~%F2zD!%7DzK`Rn0}C}r97ZZOpE%LGS>d6i+UsK6C$Zvonfs2D$>6cy!C^A>**zXHHK_bR|YL*`d#)S)f#5C5qdw3LC%HQc-$J<LO^f(A~xDJdz5<kLz{0SVxBcpa>lqh?P5kpW}@&C0-B4ty9<6;)y+fRL2X6|zJ)J|w*m$Z)*3B4_{V{^2Sg|FQPC=*R#AnF3f?JP$mkv-dUi=a#+MsJz);@4Ua2`}Q}nHGI<{I4~R$C=l88u4U`?zRwUh_whW}aU%!DL-kJfZT)Q9=_coIuk-1*cHO*jQ?K!6dNo)_jL2vv0VWR;oedEYiR$KFH*BrjzwP;B>%TjHt3E#CZ^yi^?aZm{o1f_!O~TNkncm-OGi&S3dFsp)ukmT)RmH|MnRyHcADj-%M~Ds-kV)?T;<s*`cet3_*R0yw-99p3W3KCt=jVx;x&O|~*S@!S8_ljp1v6|A$Rxn&fNVOxyqSo&_v-8ajp%>wiix|rtH_!Y|60F#c4NA)+W*>}ugH=+eOViOW>0U!WYB<Wxv)T+>tda--i&P4GEcmliauDmHm)#NrJ4es-O2gb9>4K7MZSid`>Dvy<M^A%nUCAr=5piHMd{z~WzNG)<lXF&&}KvA{mgT3|B3jByXlK*j3o}o0U<1p%K}lUlsYhWU8n#@goe|ZSWGKa)jnbdSj+`8F+ssrDzz}G4ooJ1S-E6pMpc<CV1ZyQKf10L85z5ke=tF^w$P`&%ok!@=-`wkW@bipe^nfNi;Y=v;cc1MuMs8>6T7IE@3N!hM8(4426mPOA38ud9FPqO5gJhgq6Vyq9kYFF<T(;?E~?rHahXPoqY*m_f)pOd(@e}trCeQJu4^X|(qzJQpsMR4jTp)DsF0Of0KgcHE|O`wm}uLtJ$P7U4KtCYZgkmxPHe;%qXRq4J<0N*Xb6FY2_6oP+~8OdPo)5f44WvuVX|OJ3>&kmm}@eZT_O`{#G1Wusg)_Usz4Lo#41phNI)so<)ZS!<3i;^wOn_I$rOsI0P!hRBqE*xLLk;?0tfJTRCqof05Vbn@LZmYt3*hJDx?hC4!j<gNQ#S5rdk357Ta`gOGFz)G+V>J1{M*CcY~WxwAVGhkC~TI7ie7D;A2rzU`oQs_X7naCnzA1yBta=`Fy)$Dqz^o=5~4zN<sQX0e52n!ADY_A?75-QshJd3Z+inm)YB51rQ}Coq@@S2@uZa0+VB*h3_ikbUc`Zx{gO@B85oooi9u*Kscd7((U*sX7X`Y)`G=|cFnkg^P#%y7_0{=A}HPR@dOPre#_mu7K~98z>q;vl7XUZpg=%iF^zCix=d|vZP;ErF@0Ot|D5j-_4^x@v%4)`<ELY5#(hj)%}h@9Yn<E7y(c{FGa2#Uf46CV)4tQYPJG<VmVL*mN%eDk-=bn`c-gq>`IwvC&>8j3x$n%&-@AtnJeN!@mx#><$KzrwHTJ4--nYhbl8bxEhxq#kVo8zrot$l1)46@~d2!zvZ>l$Mtp9OQJ%8uk+3>Yh6%(@r#QvHwTg&#|&J!LMq?Bufl)|b@1ed9VnV6=})K+!rT$A;IEYnh>Ew7qqb^XaE6jkNzu8eA0-%Nv?naUIw8!l=j>mQ{Fg)lzdSWHx~6%|Y+lfsxY&CxP@8mGCg++dnZW1*~gQbZo8ctj|QqJg3?AE8i*kcnNGMPehQ6rqt37Ei~5Ktx9e)k!gcI#0@#j*TY1JS8v}js#bw0l}&dMh7FqoAqIu5G#Zo^DtmtFc%z;bxl}VBkE!$k%yVMD$aPeFfv3L&gOb`^6~)Dz_>0H6c5AevP5jUE*X}0w_KYAHX)e2Uh5k1;g+UZOf8?Tld5xp*X0QTF&1T6kt;wTk<x2pY^zsdXKQl+_o0Q+%R39LwD>X_(G|K*T<ewxj0<ChI#HoCTPu^ba=}(E5%uBZ!?`{cUNBHTu2l=sLPUnma%+>oC^SM@iTm<rEfp&<5*?};MP=B?<de~qD2k#e3M2#vMYUWcI*jx&kw_sWjZNLeoRGPx;V2p#8unm>1QKz~<fdiFR*j1?-Wt~oHzo&(O^anzgj6e4a2BD%kIblKxB0Om5&!@K0YL)8PyiSj4hg98crcnpL68da1EeB~7mJT1)F>T~LNsF>p@tx1U;qGM1Q-Ab0CS2tc41(~1PfA<8v!iP<@g+Lp3R}k{=LEf-&~<kW0+<0rTwoebxxnrc^~(&W9{ncpSXTkfkp$Wr7EdsU<IYVDgCq|Bn?`l7}KhpVf_;9?!Dy4<lY;D=nh>5S7psHLDWl9Z7E%HKhA!&JOQgmgjVY!ZBTk%+NaL#X)zN!?8|q+Ez;|?Aap#ZJ(wV{dRPd}whN8b2o9HR&&Y+y!IE~<a0Ie}m5*IpBxQ#1F5RBD6Rh$UzN|>vE~G~=&6OGYyuf=Q)6RwC7jbHN>=%-}5w2!PgNv2_t2S3%(Gc!=cl?cp&@^F=%dV{yif)Yyf&RoaJDHv=lrTy#0I4Woo!M2-9JYM4GTe!l*>{4MoLv?;uFgd6)-s+j!$hytM;`J&_V??>D9fcc5@O30p-3p*)!*O%L^|DPPil=N{F{Ua+hS#YRrm|uQB(w<(g0B)jr1y^OFECv=MqsDmXh)YFV+`7FF7*)!VgUhO43U2;V0R<n=HoM#X<qR78p!mMHvdkVewmf6$?E7rT-fcM4%WT{+Qi{;v(I2Rp%mor*EYXOO+<3GhZ@fS_Kr?Xyl;dtu{Yh(JCK9rTZ-cCtS1cnEYmzup?Ypc$A7BN0vsZWFNvvn7adk8#aoJ+;_FO<QrEKNNG5Ve_Lf`96+(>*BUNiyq*ahI)p*CQmDM_cHje|Eegmzcn7$4^9QB?z~hVc$QIV35799<DR983IA)xPBRF7wx+K%@MvW=CMdV|8z^MUFH~TnGuUv3{RiyAK<ExzP34`l-_HW7|PLz5wB3Fi5z6Bur!Kx7dLou#W%zmx^jhk|12FD@=;s*_~mVXWQMl+*y5D~;pYJW8mqb`U!9axv|#1LQ^G+<e9JY%ot(;WoY%FR6+h$l=glp%!$eFk-lQEN>o{$V?uFFF0qCNgE(!aJ7)n3``JIDX5J661~IT)+km$$2$w%f=1v7b1iY;m$UbLJEt@-JH}C0U0Rb@5;O+lwljNX|Zl?(*o|7>{rPgbX1v)L}>U+%Wiq+8`jOL<D6OXEDdv5-PaBRa|w+XmGx@mNlU+=BFQE4W)-<P#n1s*HUcM7(v!Xy<I)_si|ioMA-i1=#gK<_Yb;-569=V!v6nWTD4#puzB-Pv*A%@fvIg{o7Y+zHvnyFU*nE9;4UuAmQ)1WgUUlv=`OzI{7hL9Xdc`688aUq>_m)OmAPQ)+6$)zgR{EZay<g1R2KG1hs&Di^rLZd&P0bBX9|*I#6OR89MZ#o|x}%a%v9XI9v6i!aR^Snq4u_cKfzO9?O3}cyhZqVsa2OD|o?pl=Ke{<$)RC_|L@}Dukb)Y;%(RyYte-v!--1Ed<n-pvE~A@j7a<J9lm^-wVFz2-=x$rjKJ*Pju4<1k`UTUVoSr!xjPZ!-OV4nG4gH_g&n<Wm^ij-p%$)_-Dfo4k@yT~myrT`aQTWYNktvezAx|FuiPT>97zttpZEyT_dj&+*k&g+x?P7m8*a)_!6;bb7DnFHzime+u^EK@gg6KdJ<@415@t6f=U<bI5WU*n(APo=7@VfKoUPv){hPla8*7onF4S8%mZ+gD==p#{1O*%#j*=90M5*xJKuAyd+CXfMX4$Kkr2VFazsr+9u4GhXCfJ;O2Ts3+@cbko)h%JsquD9qk)EuHcvGgBz1{lt(K-7d+u8M47J)4N9pnSgC1p<QqQWy#h9FL_i9Ds^I)%}82Bm)xcNdi(uTV-o>sHpSRDRL~tpj}jh%19My2oWf9<ouJk)*6~!z!&sBWy~ML@6SSz-m+-5!09f3h6B1ALz0b{;4U^hQIJLs&-OpM_>DW){onGSZ-Uoz=d277_&fp(Mjgkr7m_T{Dk*2TlegQMg4*j=dt1xy1d7{v40k(4@aW#mSV8To7kQ@hT<F4_@QgOcA__ea{2Q1H&2p4FGEj}i<lwsj<U`S+nhEr$%;n*&_Ce6uOY$zwV&r;#r$t-RS!xg4+73%$AQsx)M7~CVmJ|x2*_BAmo+CXz8<UNp5u658*p`VqaTr~0uxiBU<ZyoC&aMF8#pny<RfZ7$9%#(^^~ZIg8p|ge44#=>nOUZU&H;^T8Ihqz&Pd5!M^Jao73E{1eGJhYb&>MRJCHr|iyqjF4a9d3>@ajS^q_a#`$DfW0qY`2B4{#^Sr)HT7BK)Xc`%X#<Hz=WsLC<8JAa$3A!zIiF_Jdc5KO%ZqTrs_(p;l9lV+{KrRcx+gPFC3Xcmq~3rE5VvUi0ST!LuguMg?F(+D?%BAYPQsFDbEei@?+-M8%4;Q8%wg86Q))p&R|k}?#qXAYg0r>93cM4FK`00FQ^$Eqv~?({Dsr8IGWg!KJ`ePeMYd4c)~8?N`hz%@Q&G|VVt7m3K>FoV`4gg-=`0oMP9<2FO*@R?aCukklRynr(z7=@IXc-}%z*`tO6Xj^pIV{3X7I;hQD$Qi|6j<H}-Wr|{oyg;1N${&2IA1HR+@ZguKx;3qHg@Pm5T5+mdbK2RQRX=)Yu+)IWV9oG#QJ0ce7U9}j$W6h07`o~x26Q5%=~>3AsP3*FQCX?d8yV?r6fKq3{kx17MMKiZEa7#wB!R+UNO|)_+|Trl`@Q$D(c)$1AuUabtNsV(M!#CW_eA8`d1)ckGC#GIF2NdCw4${EJOJb)M{Dz5P3>CZ?s+F$UJNNV?w|nIY(b`;Hik-?%g6S_vI>;!;V3Vz#=pEGDX69tEw<&3Qw+upTwRtY#BRyka1f1qfk?m-4ZRfIUPAkvpsa0f7(;p1AA*P84Nsx{Y6l>}E#6srT-4&73EF=q1yWdR))D?|PH{+{CyMF-`a_L6(8I^^=bG9DFPy^IoM?Fc2h?21^GQp0tw<}+_A`t12_nJLP(j<>&8l=g<(Ax&m#)bsniEmD))ri`<Iv5WoRZ_TOV=~luNo#gK4Dj~f1p}PK&-Wj0@*8sE98as368g>_3~@Jw&=+VEHl#>K}3L4!}AAccwo*^T$5h_nJE_-eo+T>11^cM20G>p8Eg;WT$}n%-nfLiSj^#`Txhc+Y{enzI;&<W58eW^IL8s0HFJ;LnXH|v=IvoB!N?4`idi9^cw%Fa`F#r<fE<&N0qweFLKabOiqeP!Fj$un*l3BPH;c{w_(#2bmtlEbj)#RGp+KH4oQqky1#uE0I`-x{w!vopDMfOhqQMY+f+B{NQk+zTWz%4)6$*H4+e~NF-8HaWsrNUCLP%#!Gso1TRZzqXHEWktTfEI$V&S+<{~u$4Gk2;_6CSK4LJ5pm>BS;+o(L+w-=yq@@oq|Yc#jKXI{VpTsf*t|mwrO=+A8{&gK36v!w&Lvn@7I9hzs$&WgY1?v%Y24_VKGTT_!=UZlom1Y#^|!nOOjhO`bBM31U|o>qNiaQjZxg8_;_q3`XLYBu;6OI96E>k#9N7|4yFHJ|u8>NiOwWxE*G*#iMrHF<<8ll+=w`aqX#C{-c!76s6=Gm59U3!9{KT<v1Pz+7si14of{%Q<Cy!^E}aU<9X@+idoiPkd0==xgl5i9x_OQu}3f|0*X;rM*$x17z09g+4n@_Q*7gd%Qr(8lPpLpQ^aZmrA)*GhM4Q?&A{ziw`*f5kRW~m&cDSpk|Z2>d`^N!Aaeu%U|Wjcg)<!8u(?Cown-^4*f<I643R5EJ(A)UV6$13F!-8EAkM+~7lrMH&-k%Jz!-H3ZXlG>g7_P8g?LzzZkX>_Hnu$e&D+Qv=~i0r&P&f6#~{Me9YV-NMU!x@r;QXJ6HjMDbv@drT~JOm8%)RClch>Rq0I^IKGn1B?Jzr{Q96aM4CA#xD<&HKGljD_K~>~NQJE_kRcUEy?NI-36w*TEt8$<g_csj*dG*ad#QUWbgMMl$sRm<VV6$vR<HSJ|<*3p>kNG~v1*)y&5sT1O<^h?5n<iU0{jS6u3_R<g?&9WqG%SF+mdccK!tXtw2w8!sqVjXYtHA++GxBx>){l4TvNDaz#-L5KRv~(*gu+gjAjJ0J!%eh+*i7YffR~8?S}&5H<CZh-Xw6djk{d4qutAYx<?|Q?92^s{MaQ-{7~iRSaAlbTs%R7BeeCrk{w2-T1D?E8P1%9gL2kL6xf_G+%7KUUg8*w?xqMr{l;F$+Lj<^N_yOJ#0fKAwfTnea?L^qs;IvUNZ+N&juOaUb1+Y}VK>;-$4Q?jpXG<(}@W2I?S5ZF_a!3fhwj^<DWq_jdF_|7DhS6}vs4WOhpPZ523e>O-g=gIf%U`eq*=N6B&LZlWf@two=5b+;jKZy5d%ngHY3+g4@c2Am&+ID3*#SA=W*};SpTYC5HJ><)gOLPFQc$ztfd256_Gu}T1sNB?fwf^Q=Gtv;5IY}uY2WHIwna>k!beAh_+Q(WHY>gYlQ988yfwk(ERsv~tDY<+C`x=kLt2gknU&KXlyrI41gxRJj=5%`CG?MIJ+&XN1sx?)G=R>vF>1E1S{IIc8E)rb`mwkslE&=X<c*r!GH{#$jhQhLM<E-I!b5Z#xp@$``!rpB^~!+e0)ph?(wm0$U<p8i@V|uKJ^YY9DErt4+BrQK;zDFk@?A6;ukoQWJ}*Gps@v;OC)eD^O?W|8W<ItATsS2e>4`wu^AyU1sM#3ndqGQB46=*Mj|qqSv|zL!Z=PmHk(U$${rq@TfM-8qoRV{{6Zi5^?Vkh`BgC(=JQo0Y;Ot<#=vum4g%i7Fq!I}fXYai$x>dOs-_w7f6S(i6HFv>2x^Sw%5Pgr3IDi)M9k$2rm8hfgzU2cg0Ek@T!Ya~1$E`_T8<yNw_)xNF?@Geb|7-&E&4Uc<C^xGsXo3+;96Z2o>MH3vGLy!sMwk8Y`F@K5+$AuaE==uel)Z)?T`xEN!ji&3dvTq*Ot~P^n@xLINk9$$s$F^RSmD*QndQS0JI9ecT2da`E5^rKIZlFxt7%PPQ^*G)bJ_X`%qOs4dC0;!PoMZa+cv#fUHC+>Fd%*grHdz94QP)TpK~t@qnCN+A#i(0Qxk6lHIPvMMM9=p%IQed0oa|}xVfEXViNFW-b7YK=v(hycT6QUsqqPG52A`g9#B!(rW+;`SYP|zyT#2<I~b!+J(u-hhYm2GczWBoboj^TCEQ;Jgv}t8Ug<omN1@+nusS;R0%(EFB__Ze3@``Rj_=O{1d%i?Elux!m-_hd*|#lz#No0p0H-Eby<IH;n*%ikd<oA`uH;vWQb{g+bWy$?SV)&^ot+B*&8v+KGDuCAN^%Cy0leeTOLh;c5(6b7W&O=v;tZ2D31k2FupsuK-+i{~-)@iPi!46CULN*;grx>K(iBydh4wJ`YQewqBK8G~Mn%C#mP;#FvaLsvxXm~)Su&~OD2uTW+$7aBy^LT+<NuXqPN1x=_EeRFfg#OyYp~?0{9T+?2`}Ch#xtgiXBJ5yFWSS+iFXGUSegt`r3dlZdO5>cEJ8W`_Wq~e<=VK6Fw1_dI+?NJ>0rmC$vm5)rA4EJInnQ(gyOSLpI`KD?7|^^rQVmdLZf8@NytEYFPN^|nA`G#|0Cy>?ty!PM79ya*zwdjosshB=3DPm2Wa3<otZWZH6pkw>_JPZUZsw{hp846+&1ie`za1RS<<dYxJI>04o+-Fn+@Y?2{~ECWgKJ-X*T^YV#WxK^lU{ZpJ!X~{{Wv9SyCqQkLf-%FN703#BMZ=xEZYmJINUY;8Wui@q~irg*ZnN*CvV}Ayaw=;xegp$bQG<gg%?##Y8|`lte!l<C76OgCJpfDXn*f&>=Gi!Hni;e)^ba74=HT5z!Wx1AabG<)qI2sBz52D*#9@AF&(u&Z?_d@XEW+%@xfK0CXdSV39&9dmXA2Odm-Y;7^FC3KMQ%oBuywKWUfP%$gLnbI4*NHR~~nxXVt_cYyx@3j0SS2=WiQP<6zXO2bZL?)wAXSfk^Kg6RRxVGO>~dMF8=J9ma^hx|#N^4ItXGD67=(*YtEIx>boUYqRh4dYydR1w=GCmE%kjW9j3c+5pCK3@ueB2L9m11*aA7XX4bnDi=S<r0z;P5veJMiuqK=Khd;WTr#W(DV<SMr|{Jh25V(Ld>^&NC5yH7<D)_!QGE;9;6S9!0Vv4w?&1!VD;rkr%I0gQQAe)6LxnC2~Z*TP2rBKh8*2A#_Aa^0T(zw;nK;b%qWQxcinURTvr+f%nDon_fC6qo~+?GvV~GOmk;#VwG+&}vF%QGoHAJu2+sioKi}$O|9Dhr+w-51%lJU(_Q~1k>`wF_isngi+I$)y{Vf^v?+w*{(~?2~ss(U}Xo#7xp@gR_-hpo)BUOJ4tXGmS2cP%&tS5%#&*U6*A^?0~Jyv>MNi6Qm9gHOBsC1kv-ME)Bu;nK@67&3vqeXc182_Us>r+NaB4bK3)a{ah=FT(W1j$s`zG$X71BwWmdtp)bL(aWqC5~2eDBD(*fL7ul$=iRlxJsgk*faxSzAB8V#)YLoA0Zs`6}k+KVkhK$o7(>jgmx8;b8<n`PKV*sG{>5AKBgvKIXI6|62mtG)>x+%bswM2?B#<3qR|WFV~FP=o#ecZ?6G0g$6xg7{(ch#Q^{yhxzeFOw;1_oTJy*De4Ya}e&ryDJyxT&2-`6QJ@UL-+pj?Z1MAno$-vRDAmkSGj5A^Ir^5AMsyv>;h#dBoUGC9iQx(lJmM$mMNZZ=fz6L*6bDeP?KNIbqBLt0@#<Rjg0W`)w<5Lduc0C^LP1Re_n{3`Ha>;JuG_<i$iJ?Pgya~fUWGw!&jbz4nk)<*F(^OiJ&G4?DM`}$(z=9cwIuaT=-sJajS3Dg5w~=#}-ZlW5YxJhXqy>OP0IcSRWlNHCYop%-zeAZvb16Dy-%E4y=1m1xX-w}j-|%Y)3ti$bX4ToR)^lJAhS#;3G8$NhGcYLI+y_^I2;A0jk(x;Vrnxl{GP>PrAGHM%6NF`+0Twjg)rc3Tnl|xJId{X#^DghAKk)z30A;T@psU>(jH?oXy#)2M==*`w6NQ}&#mBr5=uMz~7_VLUB!P&SqP7oDNE2zH&VraVP?ar59kB1>sdd`|fA$+Tdl=S?7)|ba{`CJQ5Eiix)1oBB>pB-AN5&+fq2q?L2%?`|*ARmaW5>n43Y{rPAH3T4m7%#{@*=!m+zriZ79<5y1J3mdy{r6w?ODU%bLnzK600C39BudfI!EID8Wca2zU;P9d<lm2yLad?yP8i$!OWl^I&H!LV>B6zS9P3zS88y5vr0#rskFu}mYxLJ!pMVBI)b;0*!}Vb*o+NL>k_6s4c!R1tbqmA;jBu#I@{UpJe=_BilhZYQj~Ii(iR^D&IWr)bxJ9|P*?)SJCQb77_Dxc=4@rQDtV*mXuw|bL<X4GLBcEuMV~MNdlVdGD}0_RFgYTI|CdY8@VWl}FD4NgjmBEbx$QYw<F#-SK<7>C+Pe&Pu>x{G#8)2_8|^J{colykK?RI`VQsaL!!;}gDW#Cy(|3E@5Nli%<ke!PLzc5zO9K_T@xaZ=1Iu|H2sCgun9N<<Q8FXQ`!#l?36yO5Pj3L2A2zx=!xSDdrBt0>;4(3B&g7`FU&u}h6jNavXr9%jE2q;7x?yIDG0<vYmnfS>ur<XB+z^Li;faZDQ&o*FYd6zE7k=LQrKx#&n}{w1{E_OXYnsO$yE8ARgs%qklC>0ryzL~{RRVbUvX6~w6EZv7S&}g2+uG<H$qmIq$seQEdtdT`JmkZi7J_oYF<MThX~dR=Wqn0^lu7WL8Q25PLk0YHl`@tjD1egjl1?pJk!DDu<v`DAazTA{z0u-`!+>JznLV+mXvcBOf~#2=T%A&g+#*}1p@zmnN*>Rt6*nImWGpNC%UdLcp?jsZ#S{qgD_hr(J#`s%U3%G4h$*{>Br5-aeG!?w={iw+Bhn=tekd@WMqa4C%=LFgHBdr8j;G%Ysc6b0e0*>Ex1E$S+Vua?b%f6HO)KwP7Y$f!Xqa3twR&}W!~m+{QmeW-cg%5CAv;VUq$;7-J~ooIoe2<#&yP4V^nQ3^Gv}FhtU+n6hxhN$9k1}1wMbtVbwZ7kOal2UI$0b-BHC6^pxZdSU1}@sTwJawW6n=Sg>QQHz0IoU7D`j>x}kKM>zBz1LoFe`Q3COrio%^|)C@#VJU|uD(2qPMuCD&CPof~rvKt4XpBJ&^^EqKvXfOK2=#t37(fTZL1&Op>3`xpob}G1TZIg7;N71QZ=<eeHFr=2<pfOS%Oh5PZ%=Qa#$WD<Mzq=Pta{)duUpr7o`a`yt2%zuGhcY5iwF*-~IR7b@AyeTJe9SFs&;{J5l~yXB104zK(9!Es@fq|#P9$5@K+@u#az@=Fvma^?nUQ#2LpiEHb8!}+eJEEL<=Lv%J}wYRQc7O{AnPIsE*rl}Wdp7C^j9`J<^p^fc#^LB#6qN}%R7<6;E;Tv!PjyHT)zPqv$JTxZ1Vv`%uQp%01Ao^E(X^|<nNC8ybxxPxhX|Qr+48Xh|9Os@L^7{%=Ox{pl^!vjGZHgch4nlQKRQ=kB8`1t*<_ZUdYx;t70#hzP`tDrQ4FbON=t5%9tZvu}ZH(v0<_3`P807r_lb;lI$chi&)R3%0?0boe5DcJx^*D9j=51E%TS^90GDTg@ONae-ivXxb4_0v#_o}gfHt8Aw$Qs&Z@*_g)Aei)d!PJ2w;eUD*9qe3fFXTmGkzJE<8>M?>8Iua~0(nC~7!|W%1E-pD>+@rIN9h3KW*hjPJx}AyZTS7r^I8p4_=SBFod=)tJ=$j~Xt*#doPW$edmP7y;`R0Aotq)qIb%rYdz=Ym;<=R;GltAis-&wz)M1on$Dp7xAo#CR%(EqK7-}uB=QS1;K_m*%!XOr!O`^tzqS^AxynDHdmkQjhlX<vQYMOl;znjOM(F4eP;7kcX+7PGl4sizB#CwDcm<0D4`2AMbc2uK}cVlQES^fm=fSG7FIaS#Ep&Cfh!4MDAjsfB5*5DPdafQ^(ug$)y&q-P~P1YDg(JRD_$NlT3GmKa{f?{Bu<PGn@nOY41zDZbfBd=S}X(Y<~Uh$mze;*psrE1RMe=PxjraJJ^PqpbclKmX4C*q?etThvxvMRU#?E9+<9<htFxL7y0|?#GH7}akACVbJzkQa^7#7i1@=$jCHLsWu$MAF4bYtWUyqwiKb4_-R&*x>Oei9W=W;0gYXy3h_~**$O^kV;W&!8^rigplB&h)Lik&RSf^5va<eY(-X>8~$-2M!Cr(NHxf{>R{g;z?8#+;yxq&HT`-HauU+$ac2auE-ZFLJiT7qt*5pUb~73DQ3_2|(;JJLkJ+n1d}<z&$cutM>^~OYaYk3GRUa?KsJ@EcbbGmu<HvS$r{~5?W)F{gW)6KBUgdY#n%%ri&2g69^cmbF5CME3fUBkwg6Jw47R99<t<AiE1LDWob^c2Quc%$_`Cei7OZcpSt?<zav;Bdj^#**k(l0(Jrr$X}C4akbADZ;H@*P2%S=~*DI%(RY`BQQYTd7Y{!Y<KhX7DoX9+a$Grf!#GQ!%!OIvHDE)@G-@AnfAstti#Y}j^sePkyG#lgI_mBaXZ<JpDQhj@CI@cJk{lgl^2PqWtH#WoqLC77To%BUh*|2SoCmk$X_DXs)ZjR<~g=`EAK+XRhGV3*3hu!5tkLJn1)TdxmUpUO2MI-?7v~ly37Lsf8&W#)cwvWm1D4kn2#pM4GCV58?_Nh*4<>Gd{C2p#w--`_>b4fn0KTeZ;I832Ud>9vJ-qKK%GgjoF0y}SBMP5mb<fihEckdMAYUCcMCC|%~sfKl?ME@+70s7PK;$_3rSKiPd+VQ<MFi)af-4^FVUI#z;@`<9amQ;ZM5>9?V7tIhtrg#sJz0V<GAdc^1V#^(mPug5|4r!n$#56}eG^%-R1bfvO)!)0rS=e$Wx%D8H_n2RHW|OH=X9vlUI02_9;LODke9fbVM;L9Ko$}TtqJv7Rx&{0u&baYRJL$RVZ(L>ABss|CS>3qpJj=GC<h$1=T9W34UdF`oj0t3>i-@<eTFNPj+^RDK;#m}Bfm&200zcL)GkyLqZlO^HSm<BC4gEp(Df(d3UOYV(L6+q8o!Sj>+|Hd7<|f1{*KB+pi+WlT!?)@HS?@8qpCKP1e9rbqgg@H}+4t!0!ZUdQr4$T+Mtu@Z+}A%-de7>gYiJ^;$)fU*TMs~?exz@%J5$gl;<U$g<26MXOH7WFu6hOI7k4<S%#bzh4QMzAG>vgKCJ_8wu8nKxc9X$9{bH}M@Ort<1q#YFhhAjm7!Ov_TFT@!F;nrXhPB@!1s5_2)p^icwrL)hyPuf0P}d(N$tVgNVax(dPQk<n3y>v_F?U=f46vijO%(ZO2IoaGHF1+sDI-e%<Y`DC6(8-QBZ1@|I(gmfA(B?@%T$;ba3w*9uBhT6LXKk=6_ts#WZ8$z=gS)8^XR#!E|FgxG$EwbXR_3C>Q<!*_1f(I>|?LE7ySW<T1(Ai!}V@sg$?$8UCu<QD`#d&UoZG6FBTjKH-1-HzN3PeF4d{|VsqxW#aQb%-7nG(8oKtidJ!Gw=f=;|UL2rwh)j{#n6jTRyejIZ1lQ(lA(oz#)v(`YD>el|C&bY7*eG8TU=n6+JMAfJ0EwSy%dr)zaZ&Ok2c{b{&nFr(79~oXu9dBE7O6hXegroKJ>_no?l0~K_wwp&{*tbgb{m2GPfAm>&u#nOpK2?}po4QCD|+FkemS;v0pg}^XN!l~y8-`%%cC%mOyd^9GViu-Mgy03E0L?)riOQfj}Fpj0U~Oxgj|NZwLI!D_*5B-jDGP`VP#9mH_zPNLC@c*>4tdf)PKVbSzazlS{P_Z6p`i|oYKafD#af30iODLubztcv!_lW-cxNYpkSmxI0+{776TpX#cqo0@;C7^Z($A9UA{42nkV!Jh%?z!Q7?u##V+4Q6E_CBl*^%Ci{bdTx2Aqa3;$ljo?y+`<%IS6q0+Z~x5yMq`syO{Yssxt3ZeHg&O2@tw)E16{663_Ln}riGax~skQu2g?ax#sxwdu4@4VtNA_z&yRE?9N<@WWuZG>j+7C}2}XFPAH*EnA&_snLlT({k*s*%<``3ojEBrSO+Tqe~5+K;cj4g)yNrA&#1(<5Lse}Gk>Nw)mpG2ERu>NSQpH5tp>kFb5v&T$Tq5uOAd2i&(D<i2nfG(0r_fatVqfVoundhQSsR9Y%5u<4w7qi6BTiPET3X=@$JC$Q^D-Hrog{vj6cBYIk}u5G0UE1G<Z(nK?`6!^@Ck=B){8<maJLas<R#m_8U5-ddoPDFsCZO)uB!~WoQ{lx=D_X#_(vaN|LA8U-BBbSn`d&wU%pXFfL=Qb421P}5+bk#UiI@`?WH{K`F1YHJrG>iMmN1Qf*VWsGbr!=((r7MpZTuG%%M$xk>cqafXrOd%wq7)W<j8O3*=KFsvMTTp@SS+}utXNcLHx`@|dxH2`TkJtzhr=R8YTw2^79)`NxEV&}EQ4eaDb4u)=l8zg1v4dwq6*KmDBSjtBX`mWC71lfC_T(wXab@2v@b0_Ba%2i$><%Brt(-|IO(dR>GxMOnWA7IWBtHwRkyW){`M!-7Sh7aBQRX$cITlVkD2s=2r#b98?rtGZu)=QjUbVyu`ME&&s$v30<Pvm3}E2J;XO5HG8@CL3P#J*<3#hTeCwXOZA8_T%a%7Gg#u|%t%neXBqci{po<dDFYtiV&UGw(Uu>m#pY<SIXFLXKcb_SA@yWXZ!C5XM@Rl#x!BO9bOQ5mp!Dq&rLdhBk-qA&kK^V*lPZ%iv8d5yqMQ~><*sdy<_#B+S0xD<__^+xrFIzYJbd>ezi<L0GD)WW#&Eoeaw9oPtHi&rS#(hL<wV5)2<dMJD$<t{T6t`0t0-4*+Q&xnm#kD38rAW*7%>udT7)TA6@V=N&Q8~86W@1lD^|B5g&9i7z#fWq=nABVrZBXJ>DNrei$^wj6d8ajz^fM>8)<SLLQY};h-6H-;2cMy&_-wn<rs0Ma628Kyi8h{siq1rkQ9ZNZ0OsGbBTc9x2<7~XP+n94Ul~AJ!~%0^Sp>dm5O6J&3Qzh4fF)dXEpAEGgO7U|u9U{dw8_%|)(O%RNkk>Kos7)Qa^SsCYsnG(hiZf(0P0$oEjk>T04M~=iPe-v+KhIbQiSnnj~rXtc5b4UktYFOHPutRLFGp&qaRG*loEs<(fN88vi`H$(h8pt)20pX*&xUfRv~Rq=z*0L&+*OzGj&*aAXmu5eWGdVS@S7Q5?lVdcC})bLPkH-5iaPP4w<S{xzk2b<kWbbszhQIP5$o79>v~SKJ{_2xw26{_&+-=8ZD+APN|pa-jeVc#9yy5@6Y8alyCZiQndfYJ-m9DXDKWa6i$eY0;Q1+VDA6wgAn+>azUSfy=?|Bx2`FbVldo(eFzDXXA7i2Mt$!`wkJ)rJ7hQ6cL5*J%r4b<(Uk!nt<%D*{3DegGq8OH42v33D>QYkqp`j8R&W|?nK!YBq1aw*Y9;O1SluL7v*j>L^&TDmc`M94>3`@_G|Yw*lgRuX4C%cqdbmC*0Y<uBG!3?sgW!_4y#L$k8A6Y_e~ksrxpLvAze+^V+eJ;~U~5&9u3~_K_v$}Oc0ovHXUA}QEU!MZC$gHu1KRvBU%$?h-v5i~61{GXjx!4U*i<e?VS@hE8K)zWD&$UN!sR9~(>v_;)k%|Oyfk3T2cK9)%#Iy@IMf(1?>vp&+1F0a_6z6yNlRPD`booWX)tqYQWnHE=z@PA0q!-Oob!X}%elJvk5z8oeQkfNMj*KF7_5?-I02(UL27=&S{$eqqDeClk%g9x8opjtKAE7(eSt6AQ5nc2%mi(~T32k7;0Ao#0F=_LWwaHs&h1YC|Bh7~&sWRGHL0mynkS7E+>|bzP|7k3(*T5XuKT9I%MP3=p5e<iQ)J-tXxc6H-*QYvCThJk{x*OsRFm;+^Z*sx=r6WK_#gH7<7z%A3)7rOl7;nT8X(jGWx<WB62FB`N80|T@`U79t~l^Z{pIfr8z}4wdL=ef`p++m6aB)6C0D&gH+3?9vB<}fjK*i{^;Gh^2^|qMRs^acF*QZtOoq4(fP-fqt_K0wp&)?|0Cj>mqz_aclCk!iApWs8J*gI<t@mhMxr(Y<zL_}+>RsuTy}5#0vQeX=m>9+wi!k#7E(1*iMFVuwAn9LNKiUQuLR;UX;?wJ^&9fvGbnWX&uo3nWM&qQoQvWKc4mDcVA5JW@m1DxL{#(;X%h#OD$+a}EQuahrWTq{jox!lak!l|2%Zi4e0$X;RQ${N%yi&qxA&s-TZ#kW~#`+V-3A2i&e)tk<7`Kc+C#s^-5w^!l&3?3Ssyw^jxN%NyrK{6QT1}~G&jx$ZS~><N1EFPPu~gzKpgL8j<17Z_U<S+>J^NdO)7;rGy7o6vCf6^kfoaJ^QY||_Le~*Sk+zi$H8#A%o%XN)g{}3J)q1r(Ez80$X$cidw_NQRy&tzf9v(iDvb`e(QH(}Uj@C-O(kCx<7j!Wk%LAM=j|9dM@l>OcJ%1fLmaH|-ZmB@d7o}KTP|n5lQ-qq3;pLMGEb6y6x9TAom1Wf1eyijL*)(sXFzFOhzvU^n{7wVGG^o!K+s8~8ThhL*@><biYNfTPl-H}3k=7gU#M8q65?l7=U#r%?wBBm18F8Gm-YG|qDXX22|H^AGw$f>3ocO6_qpbBlFs1TdIV}p3MA8md4tp4BYRwttoV#O^NItTecvyVNkwD6rDY{E{7>R=waz|vs->asH*Gj7^+i3Fyg_ojt+c+mW#i=>0r?+`kHO;OtQxZHJSYf+H8X7KZNS_fi?t8=%B$!AL@aQ<dwBG5h8|k#uH}V5r9cvYB21yD$rmQLjQ|@>G1QjOWcxMK$L>~2a>Xmd_VJfSp)tw%sKgw!yYjNvcOmivvHY{4D0at*VWSzc&d7idD5VlcmU{s(6fk2LeK-Dd%FYf=>tv}W#`VaJ~dzwKRefb`*eAD9ap&w`0YV(<FefCmI^Co{RFky1WI5TIa3Ym(YAZQ!dMiS0n?vcyq%Af11Xutwl<B&AuFMt8{{jF1JA78(dgy_HTQhObf9<ePvJ7R0IaUrs~Ffrj3%No{MLqba=4DiPT9xi*J<Z;nx8A>n}Ah<M|kOWj3e|l7Fia>nGlaOewDIpNqk;(`k5Khq1l8}dtY)lo(ypaJtZzNDsZ9)@o0wdJkF4}|~BlM7TxPDX!Qlu$`R5yI{&N&-l4}U}|hWv4i2?}lD*$8^FO19x3K?DPiJi1)EKO{lkJwu|A-H1flMJSYE7CdC(u~(60ScQ^79j9DWqEN>{m@EQOLNA9zm+UeiIU?J#`G2G8&#fi(LLH;Uu|`_^g*K>JQ5X!yy2PbRRQaZ8z6F;dEj*>UAi7dou0R+`Q)SZx2xziYu0k4$szMt|LtRgVkszjr5+Y|F)lUSG>6exFq&j(8@VDU7g3Y0gkMu(i_Jj*U)PE(U$)S)15QX2EP7uxHL=xT>iv^^iKoTAS>FG^?OjMK*jR%@U6c14xM9GpUq=5hei9d)!o<$f-1aF=R-+S{3>R|AIKzZ`aD@s`9%hs0O*dNuE%kFnc+nw8-wo-n<&5bC0_`^ptYi|Oji84q;HyN^dpma+}Ihjm@K%fRiOOkS5Sp0j_%dnDF-ncUS&MJ@Q(KLr;?>%{>%+9=#qeBLeE3lDUvd4m9MANj1Uh&GPN$yIs%(ds`cf7B6by^gfvMQ@jWmEO~W8va+@A!#zLJcC3Ujt`>iioH*A|fi0dlM6d7x9u#3*|$GIyWzO+$R74*iewEUdT>LD{HMmtd|kbD$g)?Wa@At(dGF?bm=$@b@k=f^GoAVS?g}lAXgVK4LaPTda5)k4NGM&J|SJMZU_=&P&aB!Y*ZIs=xLl*7|dEkK`}8gQ55pFZB6C3alM9Aq7bw|Bt@pMp}caK#syj~wI;4qTDaDDKe6AZYowUUVg|LyFOS-AQOGY)o=eqJraYqvJ#|tz$f5}c6a@zncIGv$Jkx7zL5rE>d;Cn{z$Y9y1qbf2hq8E2c0);TO{`z}Cc8)L;z?L9oWP^ecmx$oz8+TS_3w3R9kpzIxm}suL7TE<9x`89OQ*t41Y$s_xzq{yd#A#dn26E9V4RGYiux*jJ98)W{34DnIHp%AJ<A&N4E;9lVR$#>xtxK}AG|Y1(lM#xS`{iK%$03#Yow2@lwRq~@O?gB(x(=s71tOYBza0bC;duNi^@t`s-lpV5=vZQSXfZ)naqT;%-R(06r^0e7@@^k5VF0I^_2Q+S8}D~Hq2Zs=ueWQ*eiT&Jr(U2hK7@{&n7fo7k5n$e3Y#z-}^E`?&#arGrXzoSCE+=wF)>qpX_OmXVla?vWB^~{E*1|<ZO8WuZeffz#blt$Bi(D%jk>@J(bS5^EuDsA$i2bWm%RT!)c8IBC8B$SvFPP8I?YA7nwt%cESrWj;0C&qs{mP|H-3>j1-gM{(#fjT7n37sVjUk-?%qo>1Z(yekKcyrPjY3=Gip?%(JW#XQbmIt6*8G)O8}+%UO3aC@3Z-T+SD!2@fGHn=)v5#}y^HyTkD;(v^&U1|Q^&OO|C>mW?D-ZpK_ioF_le>j~qY!Sz)2hJoa*BQ2eZmv)pTrrfy^5EwvANI-bt5MhE#NU+F)wB${{sdroTzuUDaRK4SDi`A-#HYh}aCoHd4a-7c0UsmpMxgCFttWfO+eSAKaKPR;rmsX0XP9-^|!C?V|=NA_g#8D7y)@rkr4BScyVpXGb@?pK&bk1!T4d-0F7E3Lha}E*q<D7ZHWTFAWf#NSS#R7Pl^28v~cQR*AUyQ*;i;7b<tB3c+`Z&UD<-;+6%IgxsTe<@t-to9Ed~<@AxoU5JRh+7ZNz(MR2|(iDaz_M*)-;{z4!s<rCWa6dnwaPpX_dnRP+SA-zy~Do0Sj2bs?^4LUt0b3EuE^Sa{lX!uT#=0+1rs~TcO615%?)LnxO_dOizsEc1p;pRF+cH%Sqn@HTLt+C2<n}BdN4<LL2|jhKcQMim!#g;r}NR-xxRE%Iag+zE@Ie*>9kfYGH}LmEe1)TQW|E8LiX#_QrT)*NU;^I@~BRAgH(u2g*~d34J{|8ZFW*wQBP8p-#(kdad=h`b$b|h?dtmad1m9t|=u9^msf_12tLW5}<`M0GHE(Yk^4gm{<mMsi&kxO<TOL%w;V<&)~pS{FR}j{r7lU%n_U;uPbGkT%x*)L<|8lNWXp^A>y?4S}$KNZnzdJDiVk@{@Yohg;HjXQVAS+lRukH-W<l3F+3TQTz5yK>Wa!_>wJnVLWKNqqL<v~u8|6n>=EUdIWl7K;GG%xgJ%rstyeG}fhAJfbM57BS#?(;8p@k?EX&BYJo2<;$xt0$;Q<~A7N6=;O0xF8os&*W9Rw=yk4ddh{jue5`6I@90n3PCSVLnJ+<<#>?9zB79^O=F!a*CvrH5ruKcuIL2S*rlo<t##DCem;@`C_KNCcpw!jVU=(Nr|KqcyL2OD>N(yg9b3FB;7hL5?7~h8+?IrnS~o%s|3G0)qiSNq5LW{(v63w#g@qKi~TyaYkE5Bwq}V?tDk?_$lRCdAMw4gySO)_ejvt9%g2s_zROe=2(L^i67vR;jz%Thd0z{S$5QD+LqP7aLoDlA!f-rp`6yjYU2dk$B^PXE$i#8_Re`(Jj_e|tBmj=mGq+T^L2g1&C|Pq;XqW>k`DB7?Z;PdIVo?&7Jf(^X^&(C6d$Qq6lna1MkB(tq=iSqR_h<uiCq&b`eu9UFNwv4iRn1d7q68U5QZ+vrg3TfpP0&zPHpCzTZ^qpoc?cVmGZ?a<FzP<1nRO_F($={Wxa33|A`wso&FE<3_^$o$<X`!A%AQyq?@G=9|^>``atMtw4}@H5Lu=`rAx2)qlIxjo%TYkapQffb~+5~l@Q}V(7zR8yiZAyR9f=Fd1r@Xfx(ebEu0SlPWT=&-!^|tmP*!qP9)XAvaCpHpuB_R=aiIAi&i@y|HE4=!Pr4Exsn<m>SWS7D}_#Iv?vhO0b=BmLyjq1IzEAdLgx<Ik!4e^s8Dk52>MMqXXv^c#)#v{6UPLhT?;Oij!MR^>AJ4#$`p%@1{o&x*A{^=S{`MN3dG!_dg|$+0!Pjjj|%5wVd;RJoEcn(Au@Q@DDf?5Nh^my926??AOc6<U0DE^(LKN(&8N-_C?JC~@c;%K#>6qO7id5zf^)zC5f1WrJlu$W#n@U}DYjKw*WySm#g)b=ajcJ_MRDeUuuXcg{KwJGzmmS4Ray&Mm)5`kQ(pMAH%^POopRon7Ajb1I1~sF8Y)bXR(xFRo%Lc`v3z<f#x;Jd7gKwq#MmDdrj_<u>t-Yk-j)Xw(+>i)r7?ZUcm}>o^U>fI$A1%bCuWG&U6ZSxuW7%jNB;102gFFOduBNHbJxnb2Of{7dzvzX1f>@v&c(__dC_<BjYgK-D?G5EsD${bsSyAO06+t?KmZsV5sBpSa5xxBqAbsZKQw~KQwk6z#84q1Oc52uGL%6I8RG~H0D)j62mouwV3qYGl(S0fx<UDEEp;(q(#B1zPLT9;pG^$opr4fkZy$$taB(hp86v%riI*R&?(O!@g7Y)ek`V*y2SeiTo7U-w%Xwe`!#8{E&nYn7?V>0W+(FihuW{WqBxyTw3oJdn8b93senxsFbVVi@@BDBH%CBy`zRKchcI9U)a1F<*4Ruy@T&mN&s&S;yT9w`<bR@1R0PH2efj<V}eJ47f^>*iAFx4|OuQ@XIvv?3Mm)5;a1#P?^E80Z)p}>O?0N{4%W1_TzIeJ)Bf+BTJy4Nz$mvk0Q_zkC(Gkwb@QAQ|Ke;L8P(bxSnJBQCx_@brzK|d6ZmVIBb?pF79z+$eaFcoEEcahEw|M1*hfi<Cx$dtE~J47_-@}8aRCh9bioN#H*b~CbQ*n*IaJkhW>oYzt`tiaqZ{BRXZO8oE#HE@w^VLk&%goVTSa|LRcJ^u#n`SDwIX1TCF#~m)@NzEJ-b<vrtK2si+j-I)kB9uYo7yY*7<!fo?ry>pV{Qpl)ZLBnHF(>~O**z9R;&VUr(PM_=74Lw;7OHk+ony|qgQx!vGQglEW^RkT-d{fxZErtV8jJBd=!?A0)HvY47X{$#s_w;o?Y0FT&hpkH&qzc(NTOK|nK6@W_qA59EnXsYMFN$%)Oq-H-~UibF2sNRJkYKt1DkC@-j2c+EG{U*yjdWgJ{&mXAbQ7R(@_ho<PRGx9*h2PWU&ACKiWo2MbfnEc?zUevE*H|HEjw<s*CX;hqa^=*XlHlg0ryhwDpA=<^X0ab==eTV94{)p!BIlK(r&kG|G_qS~yxMe8dX?J_F4tkz$@->8@Zo`#EXFI93!cA7Ccl=1jPu1{!z8WdLjlLWB@MjXbN%@4|I9Fh{pGvbs_wE?p4f|6BgOaxiWD4N@8TU>gj!4s|H?Y-c?(Y|r3>!rnD^Obvd&wIj2L<@6kK(h*?QCS|GGG;+SACli|7mM_cYS#GU+*{cxSMWraZh5ic}^#+<;-RUkR)x!#G0^h^uC&Hl^zvC7H*-BJjVC)*2xvCEwehpo{ucC`}G?CtTX>P?Uo88>Nd2cns+3GA#2;OW+_Mdf^e(lb*{D=MnfgA~txxad-ojIYHs7LM@?IVit*{)ePX!<?V^O+4Sun(S+fk-)a!giBpb*GWjlV3t{v5<8R%I=uMs8(RGe7Dsi+cY-SYw)N`APY$wx`DYSSTr?kvTv3R)R||FT)6jmbBbs!Uh5nMtpl<{3LYGo0Tb}dEs^704pbG5oddIu7#Lu?#o$vqFl;SxH?T%|cEU35hmZYnXGWBq9I+5A;eeA_P1|lkgS-6qgCF27+)F%mh8_UDW<Zetc%#lISfQP>!-WwxrG(cym!YDP#POZHJk4BVI0Vy7l64R!>*j}Mt7zut@%QCF_1|A$_e%0RjrQ{x@0WrTTed4PzVDc~=e0Z_kham%@Xq6DTFh{>xW=H<z@y|(d`{X$|2dc1`{uh!2t-T{U~#Z1u4St+Sm-PmlIHID&L>xWsPE`oX1g=?SAURk2+)K?XpRqe7MElO+Uj#@Hcw(qiKQGm8ULjA3T1yc$^Y|-7GrGcoka*nLK;lb-E&Rf)^Kou@c-g25WYiLMgFUu(Enp8W3pb|iG`HfC)4}6?wQ+IjX16CURRmfq%QGzDJ}+R87{mtSgO-CVYD)76zG{S6u6&mh7v}Oj7UyI^#iVe7#p1!z!kzV`0mT&)7X)a2bB8ctFU`H*N6fP<mp)oj*?zECZsd#>lk_Vuj_GAE*maTHtQN|uUpslB`<JT=LQ!~+)s9C4+=z;LXU_YU>6wwF$c#vXmHQ4dtH1So-DNRUdB<PU1mQ^E<Yi<tiL5dhEu%=cdRhz^5D2Ed0jGA-K<OGhmIZ_pATATG$IfNw;jcx;Dj>>ISj81*o1(<@rBir5S$>H_#Q?Jex@aNSvtS1Bi8oLkuHqjKycDdz)|K+^ETZv%zh5$7Zx9g+vh_#6J!E$&7VCV&MJ=2?;&d4L(dc?A}wvZ^Gy{FmdXsEalr1CSAn$n?19ALM*+2&tl4b4g+F2OXaf|hD)82U{oCNXOgXt}+_$iEr|Yq(^~JCqv+(Y@S0AVnXdm>H*ahR3GpPB!H_<+z)eT;)zl+USnFQBjEovC#Ny!p<4$P$b#lev?14pB5rAf>KwdH3LmU0%MRjFA%wQSF-sWE11ar>Oip`y)4S^F-WQ}5;!pYsJt*PH)#O0i!`n7;d@c%pWn-iT%)gk_{R;l5R|lA%jSHko&$<<PnkT)pO%D2NRz?tCrUp~_^sr4?*OtFd62aNi(6_`an31c_rCnTvVtC@q#PB@4&K(2nPWL3{x@IQS{EpsK@7YCQrXp@5_4k54q9=~iEcARq4_IV!hdI~P1X7#=#AS_$-5n?6Ncv^1N2I&sSQ-BKt80DcR@3&5L{(teQug7PMuMHW;cC%J~u7lSnA>UE4M4yM<bP3W)#r3u<G8`O4tYWqqA-93I(IF;jX)Ch!cvM5zgMAJa~AxxgVW)A>t_2%`y(8v<K#v})lDE7tOU?A2KD`$p<kgXmt))4^~&v5SK5S(3H{o_%5&{xoT5VV2;{B)FC7ofGrf3S8vgy&Upw%;|w(2^}^z|#p1Sn&A=(-qh)C(a=ut(1e5$u6K8yTHG<=<COy7S@ewe;Qkn9)~yi;A8)T&>AfOh!=yEqagoHL;-MkYxy>^KsVOY&c@CsDHD0@Y~i{)OZBAdI`}ZostX<+Tk*x`BQ{`IPcFOH-8JA5Z3%Avr4K(a=}Eq(b?r}9#m>-c;T8wsqZH{+L8Ho3^D}M4K>CIypa6OwyO0WJR5~4&+U|u~{IpHp1*kfunBCVDhmeU7t}zCd9&U{H)2~nwz>~xPi287GXv&MaQL0}A0yI_^6m>!6V3WsXWT|CQ*VBTyuqAv4-aJdp(^>bq;Uq9mQDWq(unBQkS09q@7q0~h&IFNWS17b^a7UB}M8Qouc|x&3!mPGvrtqeB)uISiAA+|}ZpYA%_CQz728`(v4I_L#MdYeQ#B*-CXeDE}*jx|Fb$=rmi3E6R_HZv<d0f&bnld!=PLAXGZ+5Y^<hhF7nKfEvkL%#Jxpi|}nH#qf-R*|1V}wPN{7}<?be&I1mT$tt=RSxB=~S+%+_CRD5a{BVSb7u5rH(2MEbbL_A8wz4=|RaPK?^{tGqSHl@x%$7RX93vSG%n^8{C0`8vf?4&%Zsu8SYF>vAwATI7f(&*L#dM7T+}|F13jRbs0V-S5zP?l_fq&|1;iNZJ>`m6@Fh~!0?9moU{xtzB@Ly!pr!viO+&g77v7@bQW|E&RO)1gczI-r_<{P%Ck(#BtSZn=tK51z9vr6t7X!)1sk&O&N5iV>MIyX9tRprlXYy$W}Vs1F_PK^Pj`${9`xut_6pB^#~8Mf>~Aj<toQ~$CWC^td-li7p@T<e3vraR3043l&52E@Ul_HS69}ed_W`S*fbx^V(-64(s~H>EAOKEXSI3xN5%QFBM-2Eg@TElO+k;0kB0c&qKet)1qxU7L;%joR9Nra`w{PV^tV|wA2Do)wTV+DmGv;n0@(Itz(1tO1-Ve0*OGzL2Os`favT|{AtH@QzWvXaAuK!cm!N;8q0GW@6lzk<J*oE9^05Q}Xgzfdz4LD$n(WKfSB5VOxVGXrmK+njOGsZM0bFpL$f(N4pwl9b?1s1<J7wue~HZbO(sct8fGQK%{x_V*e?bUEh%wsHx92b(L3H>J@D>VDW3c=iC#i@BZ7_yKbrAzkhqJmH2WA0^l<<Y?v<}{ZI(uv_qK=ncr${o!Ww9QJ;Z2YYQ6CA(D1*rDAJwVX~1M&K-a_s?K=jf*z9DG~dIQa)xmR)G7=>ZaHTajIMI0xY^r;S`-+LxllX<Cm#CwLv2E;&7>%iWoDNb0&-7(G*%SzN;3LhWjCPS9cNi6xrC`uJbREl8G9-;s1qgaj4$!6xt2%f4{<GYIAA#}yX8YeKAx@|hE;k;n3^%k5)nAqNU#wI2Q>e+%K1`HMralpY}7C%&^yIZCzn1=~z+s%;emo&%vmEP8&XMDW$SOtpw=A8D=LMA1a6E{jSdC@k)Uw4n9WKqI<NTwzID&C)8f)(_j{#}lY&c9SnHQycYcKQh8bP?Yt}2?TA?(HETawL=?x9lJC;meo7VEdIA@bnB83GGY@HaU%%dN8gIKb+^Af9B{}$CY3m`oaFPdM`y>XSQf~Zy<hkqu|hI73`VWgM$23N6Qof`FWbE_b+?6Q&k40g#focALHsKRQR`F3vs*bfxh2F*opWmmx9vi|8e;6GV)zE1KfAdSY*c|xusp4_Zsr5a7p3(nca-Zf{0s~9U-~{oO*`{hpu-Mv(}dG#Uak>#S1v<OYGzj-Fw*Mw4Ix$k69E&-)l|Kt1XLECOR(`DJSKE%nutNeRlvpJ6JAuv5yDYczyTo)Weeko`D|7d%05JEaqCD1)vsV>LGiKe4x@xFw918iPI#ToHW~Wh$b>z<+N|dR;}B~sON^EF@I@FT4kX=P`5<QPXREY*Iof&C?l%v<O>T+!sY#og2z{$Bwwjz#UW$+?Z`RXcT?$7!tXz*HQ%6DJKn2NoWP!4ryhe`5A$lK^_#8ICV}Zha_h@y5J;5<EEhWVm|ALviO{#MN*=X5F1hm2_kd`9lU2E@rP0r(uc^Dnb)yG~DasgU21>h|H;)5ovWoMgF{CC}6V$dBu?}B&jP(QqvjH+pNP#o%E1kecsqrK$uIdFl<iZCd%(-U)};lTCuYT#jMrzCNiHhY^cGVj`Bzw^DrbPdg-eK4!$<>|9RvootOo6txmmxay}#!s>#+Bt7jl27Q6u&{!<35GeIpOH5znv(XJ%N^dv;OSy7vmDb74G)~RRkiUbN)Zf~q<f@Pi+jesSB@Fi^x3L}IsDCL@38Yaqhh1`*HNX(M#1JVj<Qd5Y=+w-7k*5Zm69tlA<{Q|Eh)hae_ND(Mf;k*XkhLxb)x`j>YeBn3G8?$pj7J+;QFvO65M?GNcBrBr`YHToR_?TK_m-r%XHynrTj596kJo_+Ku%_C_np2;5NcuDF`}FOUx*g872w5{pI102&NoJ*3JBhcHX}G{1=?0{sGgzKHkqmg)--q$*6&^q~K?ta?=W!NCCnR_W?XwxQa@lNS8;tGiR+J@B|nLVqd@_r_%ARc^At4FF?lDr4$1;wMdJaOTnIow4+#y?G5duwApHqIim~3Ove0Opr@jhh6iS|d(u0|ip&8;CL3MB1ffpr(HsQjTlS3U(ygTf2xKE@;_lyw<^^KNgmTkCB417Yg>-Gps({Y&ProjI@d@3|n<)?M96J?bT^IOUS<dJi{6?LsQ@}T;minKJ=Uwp(08IW3VI^@Kf^C>e@Pl%rE{C?`y=og07SdFiTJb~9rSJV{3DRgvYHjfm=_`|xPv_@`kpe82r{kS*^^Nu$15=ZJWeRwXZz&sARebVRXACoS?q=GN(wtTf07aHG6vx~XvZ*)P1z2WWRqex)fq+bUIt4X7kT*#{BL983yk{seGkCyBdpJ6Hpbn0yg<O=NN0S4e2U-1VZJngk&xfT+6_T*@sjh!^T^0KMOa(y-?Jv|_>ibGnVDbMfN3E4jsd5p3txJ$sU<GmkhTZlZ%pe$%$02xC@oB2Js`w1?ly*|}F~dXZ5jJPb6LkB!@+cbJg^4O#0>yG{(&YQSx#{}}uBGQ_p*zW1wqcF(@T0pLF!HR7(Cz>H1WJDil!A1G)$$FT0i`!`(4{j-*;b*TEc10V`e$Y>qzq)axayP+vG9Z#)4%~zgr>O|RtdJgCrlpAsYPN^-b{pvI<Bvn|3cxMSRYtus8gLD)N&&hxI99R&d(ri;kc!29<?RJw*l-X7;2B@O;5f(a@)1LeBby>H^k-zOeeB-C3y+Dkz4-I85(pV*PN-s6i@cN^5{6(fv!fyxVd7b>zOaC)B)jLecXX$7vGH2WwD<2&CGgeaL!LNj<alMk06NK@y1-aV@n<9G~#L`Qfw8eBx@kG)AB+S_sFK*`*19yN`@n)XGK3$bR3qfH!N@;zy+F=!B~D(3d3gjEahIpNQ@cbFh*XtM1-Pl#MS6!AA{{tb&wH5C>~0SQH@D(zZ6=VqEl0BmDL35o+hFwsdeGvvNP&#;U%hCbwlXnO#I#kr}FW~Iz(YT=C>3QxbQ=VE-c0J;D^QHO0Bc8zOGCf<6VZq-Q6PK58_tnn31r?sTUIRraVD4kLl2nA=7*VwT!&3N0}!W5MOw2GUZxQ<2ghK$hNIs_&P}cPHsR)MiT%u8S{jcI5FLftltf2%$&#YS%y{gGQ7`PlDUu>PS9-fn_Zc=&GbafT|-WQ>oUGO6em++XQzw!C#K9#J}g8k22V%{nPrXSZRH)>y_*;^45T)f)ut%kP&^66US}CN%guU^4mc@wM)8Xn7T_q)TbX;E&OEGhm%FRY%KNZupcuF^)KGIj6l)TKwtTRduGXD>8W`Bhar;te8Au0+edVQCeF|K(Q-%EjCOs!ZUBuUrZKYpzz%b2N7_PL_m97LY!EFDK|3_NtZf@jiX_JOp*QytVD(*E{vl3NS7HOxw+&&?dAZ>v^$x4nv{x7z-A*+S2N(6NP1ja;%E5U)skPf9K_23|Yqlz_%T0~t$s`hymc5OzvWBP&yxiu6gMQSU{`XV};K=Cy1+3_J|6*0qf9HDp2f1UtrPvqV>p8dk9-i;g7^0f2m#d7G&HJGBFar5a4-^$8olK+7J$Nx9rKOoJ!&^P(U+88v+@l_sm!x)%C0IyAQ&C(WS?EcXhSc8$4w7!hvyq(N4F;@)`AWs`M#UaeWM`oV4<^*X`1hs3gTIJ_ept>oX(!+O)Pud;A`}Zm(z-tRZ-z`xQM3#Dc9GyL@Om~pn^a+;CwnxBo%}Z|I@2-j{TD}BAIC&&sj<7OL=9P*mY*cz2g8+(e+dE9wYf9FN@U%uYU?~#bf^N_Z@;=o!wmDw3y>YWQJmvAlu*G&jXng@3Kng@}N7XGC(56V(w(;@*(ZFxCHP<hV)g)+ivl%G*W(VEHw_pGB!xs0hI+|~FN5`@Gr!xV^ftGj-#2-&S!FUPM64%lm>1J4R?ZpSXuESA<a4*`+9ccpt2wXz*Fw7DzxAGMixu+X#V+3DXAPa95%q+mbS=4*xK_enbI5Od88|p89?y}D1dt#grGt96hh=?l*L2$K8bE9L7dA(&HcQ@elYWkIeun|Luqd@e}7_F;tbrS)I?fAX)ITC9kuY=W41vA-1G&UO8|Jx1j0!u@DpJ%;dM%<-O(rBU->e?VKAom4nrc<}mXzNxz^7biIrsP~&cDJA{8hH3(&#WwQ+6d(1?7mIZ0_}E0BG=OSvjQWg8>5Vwy!dpEo7T^i6AXnEY9)?;*2Np6$I481@$win`<9Dg^BcM-(lPVW3c3?B7pSth$~3|<RyqPg0w!(L9wQ`KzR<wvPLMQX$d#XO#9_c9=Et_eZ-*>j@^#=xxd>zfG|dvy@UHE+V+bue>aukHd7YM)XH*b{?6`8VldW?VVFAZQ7byvN!eY=Yo=K!#Q1T5Yr3Nf5mm7iXS8&Xr+o1*x2o^jTB4OaJH(&Lw9*unalt9y68|tHeTEQW&4A;^OBoM3#YMsImEa0$3Y`<UvKKPEIU9qq|M6fztdYjENEv62|V+&xB<~%N^NKs@t%KV@|>g5-|nvOVG;Q2D$&Ej5#Btwf`ibvKziZL>%J@PVScyCmi-Y0e~YI+@53ON8x*0zknVxszo!jps}VAti)#>)wikJN#}Mw7*-<1e@8_MLu28jknS+*inAo;zONHa~;~H!B-@+$cPqVZ0}vmANsYuA<^IEF_jf2&cWAD&rkqAA!;V)^<+WL`?BZYp8!cpK1y=$00%k3IfFO)AbBh>2syl8v}u-S>?IcpHNJMrXY(2;<?(Wa~cf*e8N+%sRk5X`aWVr7&PJ2Ux!4a8FTba5M#@pJo*|wQ&TWo!@PY9OLi+ASm0pqB`F0(o%j6oM;9R?O)py9`xh0(ku`EFs`T070{7#-y(^QEg=N8%yeOAXk<^yz7I?C%Wt4NL5GC5DP-<wFXa<prN1EcAG@60St<8ro@$;?7cEk9b2~=zY2U<(|$(Rd@7W%xNA&5T*J>fbyMDwpDCPD9}#hqeHJ%8o1qZ);80<(bj9u&~K3?!^QuJR(-LoUBoF%;VznY|td0ghmB1m6ac?4Oh<z@*|AuC4BI+|d=!Dlt?`b&It)wHf0Nqv2%b$gZaPTRtjcR<9CckcYIVGPnSYXR-~Fb_NeU47$>c4Cxr8rvyu(!dgSwC8$THuF;6;nSmNmzXjPriK|jh3^s#kLpgYMFu2|jShUG#DY8RTk2x;%#ESGw#&S}rS7dssZj}LK;#dr$6<Ojevu5!&XUUWnz5Hw^m~XxA)3Hm4TX11(m+(7-(_=tVsT~Y(2`U2_D)+lnoI?k|D_eo3Ei2l&J_hhtpZx)xe5n;Fv=c{<ec?B{(XPaJOSzzpb)T)GFhZ$?HFrc`sRGO;+dKa!t~lUi-p5Y34u;1&d`*h9Lzh#|5lFbZ_wgi+{_**Ni2@+e>~=T>kIpH0GA+2rFvot0%MQ^GmYRvGOb)|2LFA`#HCTvN-6^7d-)p7N2^3PA(Fo|3#=c^a_e1eG4UQJPMGpPz9CZC1Pn^W~6jW&GAzA_g@6Z_pGyT*(G8~Xs-Ix<~@Vl}erZUqu8TNDAFbS?9HkV`#2W_q0b;~1Rh`1VHVPFjZu<*`yc3MLltUr?pX2234lL-2dloI3>4mrcXXiNr8lcTT85n)J<@#7ZxN^t-od%S!NE||JnH-;DW@0y8uUi0RM+l>`Ag%hHYV*jwhvjLg!!!9l5Q!HFTl{I$ZTnOVkf-X!6=-{hQM#f$g7@O7J&B_oO#J~-$7Z1C$)O35YdC^V-THtCM3(dfB^7%BqFzsmn8Egs`!xdsWSSzK59e6%pl8i}ekmjtfyk{3jf`L^bW!G~())e<QoPd8`i=ngYV?rleE~RCLK%C!sdz>KJ15xmMIabA;Mtebf`%gj}GKUS73VleO>bu=xwiQGy`VJdBpLMw3AxhHAq`3|cccUVddFkb(hY3npCl*WhwO;hf-j?S@W(E3(MYMXYgX!hV$_mFhM%VsB1YjtyV3YQbG2|BpO`o3Hl04hY^?LxruP?GS1$&`wpC5pN5hKS~x`3fJ%%?=xzU*yX2S#N9|CveIjiEIOuA$rdUhuvC1dyyXuJdUPFe<6e6Ff;?G<<vqTwZl3v;bMn7+PuR+}np+Rt_{}Zl3`y_~7*$Iza@C5yW`i%Wm5`v^*Qe&MC2US>Ia@D?mnPF=peqR5T@t{*3Fx|85|I+UXKf>%Hq#R{&#~#rH0Pd<){9`geF$7~wPe@T#{p=cEZBf}xv2A3Xc<Td>v}Rq9CbIX{z(<(Tvn^x`82ymR*I&04oiF8Ec}kz^Ys%cGS(J_po!_hH-|&$#4bg-k3SFs&&kF2%y@<_rTaU;EsR#-v&NlS3}}P{U3wQHbUdn`wX+4VI!sJNJVwH?}ofd$XLYAopr35QI(e`DX9EIOu`)eKj^VIQ3pd@=q#_hidP~FF5Y1?INsQ@4s6FDVN1ki=t9Xu7D!Sl?L1fn9vxHpVsG`YNEDvjTuTd-EB5}m(g}6Blj1mPsBRgx%W@ca3x$Ec>i02U@ylxSBFZCcfV~zRVPqA$%+d9_D@<$hgS#xr&kK-^X5%xzF)m0<2lHR2m_g0caIl^u|KqSX5y2xNJChp<9x&!8KjMBtVqb>>1ly1g0O_n=FNrFe1{;ac>>%|@d5Nk3@apCeF!T~dNXa3lGxzH90jvy8G&jozs2rUro+B8^<%x*<2?kqxoy;(7jrO@@7*@Oe^IxcX%VSc%4LmX^J4mfIL?7@ywBAB4&_gUP$K#Uk&aIdh>^Wv%P}wsd;`mO)^!p=HPF{dM=|%3Ks!;lk3mxCb4TE;`;`L}b@mblEPDQ8Bf?M|f?}&5B%opn-V-2^HDl`Q6h$}<{-oUVch#5`9vO8vO;(Bwr(0&Jbogp6ulTk+QJQ;K6@E=Ej-6;%qOm#d;TrvdtmXJA5b&{aPUxA|t9Scf03;Gjh$V`9wy5d-ZTNTi^cR5ce=Y<jPyBZB26WZ#5!fXs8SeKy5tVU?tGIL8An38uzX9x!q2~+j3vv#mp_+yve>!9@_xTp)cK1XAI{qW}ywPrbod37e^!$mwKUUANyK6*s&x7WWb{g%2Tnw65HjX=V5qSeo-&VQA-fY`3vE!C@WHO&Os|8&(y_$+6(IDpQL_ImKBPk+cCBP~5!1iIbQv}9tavuf$_=`@VMF<^}$U|`yI4foJ|I0$Pedr{%aflenkL&-;N%Z;03|g@QSCl!pFDv6(eMxyEMoQdH+x$YBHXI54I?X5bjlms2M*Pbx=jdmD3>~r=&e1Xg+Gm44Hh!F)XgQ3Bbw}8w@U{n*Y@Kp)hewcFGW0J@P%()#En#`sO78V)<v~Y3WdAcc5-o03D|F}p<?|}}qd(~r|3cZ%VWR?Q00on1<=Z7>prqbQPw2h;FE)||nM83TG_ajm2uhI4s{)XmYotNR+A)=-Z}$D0)Z+rov`$_^Nxx`u`U;CWcJv+G{N9J?@LnqK7+HJI0bweaQ`4{q{NOQ^0ViNG5x5Qm5^QJ3&-i-?jAmIDBf;#(7J<*U2o>jTu8<<s_j1#g1`f=P68h=VK8YWSzBPyNL*jsbdwiv^ffD%;E+xgybu4D;Mnv6<iO`xET$`m-QG!YFv?CjcCbXgjHadl#>=tN=dIJ2p*)R&9bvbaDhO9>^7U)z0BslJR4uI7qI%{0}UdDFh^&24@zfC$_Q8QqA!RzmI&H|VZwo<uuLs6&JnC{~z!?^m*8-5w*abls;?L<Jb3BJ49Aw+z|Z3z1;F~Af>Lct-gPyklLMXOT?(8!VkbHoNe;xcIBr8qt6jLBhpJ;-JAf%K&?iuYgpP72$hbfS0G66x|)b!Hg;10BIz(`KDKFEuh%QQB8ChQHc}4d^sD@Gx2-npkjDAPVJb@OAC5R<?&exAzTIDQ-Tn0pKlf&@cQS$vC%$3vf}{OKs8wpAMq>gs`(JI>NnldfoNPxL3-7CEm^2PHv+r=YXJ^1GsPWV~1k^wrwa8TxFcV&!_YoQgSveu^Jk}t8=1zFZPW<7*dpE|M#?wWL`3uU}Ab^-yKOoK|JKm9w5d^&{8TqBcRYZ<<Rc_b26s1aSBREZw<fb4*?_nx6QPxY})&vqrinD>rOnHtM@I+5UD`5W2Gf-mtD-R;v}nNn%iBx>vFs~LhFk8#s!xcr})k{7cJgTZ4C1-=WipzsN3P!Eb)UxrqjSL83nPHn=Em>VOFLqmD01Az%uJw$>dECb-BSyW~V8a+Dy1+`DKXuk*x$cLr6Q`&R4bInhSzmYF4|bT(i+QyqRbmfV&&ff1XH!Zq*W4(ji}TR7|PA6YJaL&e}8=*gbpPlgNRIX4;10<V~YUu8@{{`))sXeqnB&<#pd_>vlL&<v}Ruj;>S4>tMz(MBpV9g=JWfHn5Q(UCLBvP}U^5VzxN9dha|bd{vfU#Yv}jOt7QLF5+%+SwEIov}AuKng3E%2XQT@dO!R?rW}zLdYbzkmdO#a(yt>FzK8mYu}&$=pNlkPj<NeG-uR}$gw#nhcJ^Cu9qc9qzNc}KO2)i^#r9Vh)&hM4=^Sv`k^eg2(qHo{<I>f|G6NtyG_rMV;(<!p;fzpl*Jg%Gc7_Uo1?V}E#n6=DMS&%IuMYqnjmTFay81Bf16%NOVVjCzO(#PrWw@Unn(KHY!-952%yftT8x^I1(JbYxCR!21a}r}8jZB@-HwAM^!(yEU&q1$L5!_J_7xYq;|6nQWjMwh@@s`*bYD}hsIXOY@DNRY2w1T>}Ime&eu+!bsaa`Ztw#m}-thnfDQ~z^Z?%~@b{_1(!dHxakrdI9Eib7J6M^)otIN)6WLt`w!btHb8n1~A(MUsYKmQ?4s!WQID22xZG;HhR|nkG96hF5m$Z@@VE7Hm|7%fRloHceF#98O>Su;k@<R0<}#RiRtux{b=OwJh&8%XK3c(j|jg{1DC##O(ttO-M$>WBGi>U~oVy1Oe?N95|edWOX3Sje#5leX+0bjaN+XgQxsq4ooytVURgONQ5-jIi=`9l;`)4BU}NdiXdjf0_ys|H4H|s{UQfHT4@{m!~${hKH=m@@<#ykYTuOx?oGi}1ehV5QSo*XqN>vdh;HU4L>Xav82>lM2KYHKdLKFR%R$dA?Ktws-aXJv&Z*??%kN45y<>+QLpbxOrReC@660Zs5_}RZzep;V0-q{Rm-zS;T6gJ)dDtv)YksmG>i}IoVPbe}sYwQ5lwo=$7SlL+xr2)M9zmMe?!A@DidIKl211>xCPpyL`H9-yv9f+Y;TJGr6iQ=7c8(QKgvk%Osjox14%0W%=Vvsbn3Egk>E72(2QMu^lkoWvR0(@)x35~4#=CTOqPe>+zTBN7T(#s)fcJm4!av{=C!0Iy3T%Ulv{JYZ8o(>OqI72^c#Bw!_D9PAk<9r9nyEezFb`TyaV$O8tT(bD+*HFBtBJFYvxNpWL7sNo4iSm<ahX@;PB-XEx8rD(^-g{h8fEQQjG~L2HWj=u`C!Nk$s;I{8u|oz5nyx%(eHb^lLS1`id$$8*|1IW!G0b<Q^*~uEz*Y^fLbZc?<s(5RY&yr-&7ZwZ3>W($p<1wE1JHTMANv&bMP=IG#_~%i~v0@ht@oFkaSLbwwK=wy6O9(JhB#TL$VPJKt8e>g*?VOt#bc2V{vPRX<Hu(3<fLXFltTEEoxHtt>;s6@*p+h1UauBL%W1>hWMnvYx}*a|J%(NFP$zJ%FjxPgvp0br*hpeepXhbhm8~80aefq67noKXP00v;VM_nF=nj}fdKXVuR>x*(rlLyMztKJ^ug;4T~HW5oiT>a#uSFTKBsSqitCp{fGSU|7X9xd_B$47p2Y;^msgi|1x-Q~in5Ea3i|*Y0NJD~yc@f4VX&xo;r%_!<mEa0Q8p9l&A%-GK^&bCCoOM+9K?)EmM@lbH4QjU?H6KjYM>fGMf`>_fr`U{Nm6xXALq*ckhbqWwefaxgK_(udNZ0^xutjuG<Oy5o?q3ewJhzwP6-Qzg9*j~E$_UfQ}j+WB*9|M`ut>{G@5-K5Kv-6f2yh_j|YjhEtACvw1VG`;VZ9)Z$cm@hN-(^cj<`b0p;FjUWEbbW=FicE?`1Tbh!mzMBfL4^h<wW#Vkxmmewpj<O9%v>OL1*{4rRu`gR}$tHPwqRNlsUw=DRkp?7Q2>%ZVO{(?O5PqXx4j-s|v3soFXiC*e)TGSTps|Rz$r*jay!fp2eqDtG2>s0a_#9*NYys;P(i>p>(C>)N*;1oC~itu$$OZ&j3PJ6eK%iL_aWj6r)hHxW6w)3Tqi~yd^e_k7O3x0_kK#bd#Yj<M<UO$;1#Jae_(BnCL0p2Of-9%K|94#*6_jX#Z7i-SrZS&kvflgK4BloVB|FfDcKA`FMghCVnLr$h8AavCXdCqW7G$8@qmLPq8)w8;k(Pc{~OJKch)o7{sPNVd58db_MLo~@dL}6mw^M~%B9^&lVB-WBk#?7t-s-x!NvAr?TRVso<4$$gl`VN91eUds*5IYi<4>G8}ZsK1YeC#mP-LgxG6jJ@G)KlXVi5XD$$5&0kj=UmZ290&oF?RKKK0x0q##63~FB2B;JeL38Pd0Y&@t|%|U!K$szECf=h$GAadmYe1)>fnT9T3rK$VTL}kCOiLvSH7HX~rOg-d`EZUQ-+<gh9*;m@+95NRvKROHfA)VKCB{D|%>pS4t<^4NtVxbgU>ctV5DS68FBkElmXLaeZkjWkw2=DHnvHiK&&r3<r2@u{vr$v7Nej-p+eM#Sqf)|GZH!9+YQ}d8IAl0wQYlQaB_|Nc_zvKLbb%W$);(yN&;Wk7azGkFItFINikFtad-*z9J!P;Wu^s{3%D=?j?8y47dzco;P)jhF^^*2`}x4h$v;E9KgT?ghM-gc!!uLfBD$h%C1z%o*`p0O2V+k|3?2nD3Oj~uZq<ZaK(*1E1)p9=U?Kc{<}UkCYb3yy<e*a5Id~o+M8nNMc+AOD5&vN4*vLhw+z!q2Y`4JO7DMU@rv|?Ht>3@LR$EzZlq9p50^xP1L9s?c`83}0UhURx`__#sI>`aJV>R^7&(yrZJnpxiOmXeMCegHe#Cvk!fC{&YnM@Ah;bNE?bCK{Jd!Q;O?@|+#BVqVt5IixVTNZ)pkmjoy{Rg{qZq<62p9U%J}j!qAW*7&8!--zgJRx8qAOM%C<~)3?R5#V9x>By0~hy)XcIXQMtnjqb5l)ijC;>}_OvUusxK}Tx#3d6_X^m%yr*P%^3-yU|E6WVW?hH0Uq2sE8mJHr1OdWaXr%5JAA9Q4O1Xs6Wb@8QA2KwCG^wb_1E}?-jz<Z+NFES9lL0NfQe)F6Km8*yILkAi?WZ#2Dq+=3!SDMYSb=8uEoq}iA#l$L|AQj*{W@b3nC99Z3atOf0oGX<@F=11TpuOuW&s$4=|^i1?3c@6aGz=V!QQ1n+yo4^D<A1EHtl3Tjs*Ops2WxYjtYaA-p;!z$BcBE*GE#E@k;bH<wSoy@|%Tn)a6tvp)PZ{s=_Y9$ZJQ{h3kRBLn;RIwR!MSa+p~E9m0c{x2P1hw6f0D^U6ZBjxN5bdZ222YmLw0GX)Of#=Iob&c~(u))<H?n)HQ{G53X|w@PYo{dSM}jBZLkl4N)o)=>vTwOKd0KsRIJ)Ita*uWxA~KapV7hWyoevME{J63E@Sz}N(%I053(?0MWo)+<BPM`B6&;AhrKxW{5Fn0v*{gIj`oxW5xOBsU-~Z&Jy}S(3_uK;$RZT(%^|?Il>1|Kb86*ujHWR;alKT#&_XCMPH{Nl?yZ8vUJ0RC5;mUKH{K4mw^_#xnsufmj*V#SSEf<rA1P=%!;CUJ9+G74oil&>!s`^#e%ZiaeB}-<o!NhXN3%dMgPF2S~k+Ts0a)m$%@Y5qdT52Od|JNk3=ntAY-C5;rF#u|t?>5y;mKYyi*ctOmqCFyFeSTILH{f=xD+!dPb+lYcVs!h8)K#_u!>3iO3!!-t@dC!;ubKnhc0i%ti}LK57q@)uy)F!6RRnKR3<;p!uam3pUBbFN)sWqfMGTT4bGEW}2fqbpV~0V{mk<!>oe2t|Ns0i`PQ<u|s7WrtmSkk`w)1D9SvWs%%YuSEpw#Qof+OUm7FA%5Lpl<?q!7(PTG?g^Ql#{w?V?S4+AIo|^#!-2q#qjds=nx-bit4Es4RLh4Cg>x{taiK}l0|E$HnuR6?r`rMMX!S%fbZVTR=j?$5p?6lu_BSv5<;K=4SN09SCf}7@A%aE8%^i-cIF#RG`otwOVVaN@JfL2#YKb^5j3=awUZBQ~q{0YLj>_AE_Mvc}v}ADB*^MbN_U>f>J1}^q?qp#kQAStMb*5i<z8wlz8izPDEVT7K5vw4LZ|<f*^h276LnDY%6`{Yg0HP%xH&SQg=i1W}arwU}VXDX8lO=FzobtCm^?U%EQ9(@DeH_?P>xe`m_F>*p43rMJ0b@*Bgs^@CBs?1Nm^S3nkSWBz5;j@f!9%(8qp1IN9F3P;sZQ@rLhs8P`5l!Si%m8X{Rr2f>|+OKq{JLz>Fza`*l12Eo4Db<0rlt+_i5geAYryNm&GMxCTq9t3=>5+Fv{K<s_yQqjAl1GYZRTL9$F^1qu5l<s!csatIUs?i$bJd(4{2{NDp;s?JlJX2cSB11e9KF)5^^9I$Qfjw-))f35HHwImZd%Ea#knmX8@9@l5dKa`u90cGTdrVWAe+7jO%YHO`d-(~ET)-xiDdZJ{+%E{#`7H;GzqrFf8(_?_NyyfKhSFQ5SAI^uV-hDh&F3M`<pKZ19+mZ?Q6`yPxZ71Y(?8DZo{r=N@?HjHACf8ieb8)jP9JzNMR%z<=_%dd|7ahx{SfLmZFxcfWaslD(zX+-DseE0C1$j2KBIcf-gkbx{lDVQT0_sQiX$%p;~&{zwQm@{vg2B5iJ<4UWD)lg*Xpbmx0A%+n|dofjKsntHQ@6D($#rv-6gv64a>8n6e`fcj0J_8Lcj98cFtfZWkfSRZHuVQeM0(t^MSdctz39nag|0scHX9?s(+r#G#mPVzTsXP2iI0V|Gu;CW$#6l{b=T01m*AF0~#?UUM>!BJD0#ZevKi{){##r?DerPM=)YIQs(@PYqB*oqsmX2p;`{T^demoXZK*mtNwqjpGVpY0at2~)mVAfBBBRbJ%bL{ZLpH2-h%=XnvJ5}gxn2vCbJv$PY@I2BcKC1OKcwJI5%8wwl`1p^B`eYIy23_vwOlVz+g_vObf&{`XM?uV+@w<EGhJ)t89EFdEAjbgU0dRya>>wdO<f;zv!8K%6!5n6#H*!iC&5IN(q2W5tm96=#47OSl*NR$5>N>%dZlx`wafjp$fFv^T=<L_oS%&(NiS-xzv`NXda6vVrN0?!>4ZQ6@39xnRl%CK~AL<>UZ`yk&7ib8RN5cbBRD|a?KV~=eYA1wh!W=-9H#|u(6@qdGDL4v-Cs1Eybjl*M&Qk;`<!T+D(v9UP&W?(d1(wSOn1`h{;+qxI1MOK<ob?_8l6U01iXj-^bd*mf9k`*X{7M6H4Dd8pu)0IDY9+@q^&w1^3K8W=2cJs`XoUR^W_yk#Ub#=ix_{r4gW!(LQO4#EO@5Ft|3VZ%jDZN*`|ZVUKQN!cvSKwfM(pjdJYd6&r9|J;^A!)lwJkoH&hg|&6K>d1&5=@jauk_hU2zcMT;tthrNJn70rGk$0zCi}+8^wYH`GwE#DGq2KZH5JZPliwQP+ZGD;+dWh*#g)VF7V5yam>8nM%bi*N++{$kVMk4l=hDF(kQr6$#fxWt+t7NgqQf{0Dy!+#DqJpMx-pX^$7Q%R)rswV(kCuJmLuD)mmRbP!%^EJPi@uP4bOl66}(1{=6SLAcqK8+yt%sr=?)mv=sL=3k{zLSju{Xo8;$--Ph)mTI_R6A=E$J%x7*&u*Z4${~U}Aw^zZBw^Gh!)I%Z&1P(U<s^-3_A|Lcw{oc>ErO+_A+BXCb<w~zq!k;Ht)1nFiuPMFS2d`5E3pJL*q_<Yk4?3?0PkgP!B*UkngRbCow&r~B{T3ke)Voxc_+xsVC`h3TBVS<T*P8UT2SU9XG5b@VDS<J!Sn~IyXzungrmLTbByc)#m{e0<U+4`@@Q#$kJNSo-*Y+eGi<i>4<8X_{0bt&;wdu77{Jhs9m7P{Jcjj+U-9EXm6I4OY369du`73owm&za{d^-+@1!-W+Z^sy)(l!M_}+W-pgc*a2Y~i4MGrJH?E8ex6dq}~YKnmGa1K5gsM`s!BEdG$VmJhXf~0_B8(eyPSOO`>xtE*fA0gt6)@!qTh=lTYv=dAhrBYxp2LdXllbr?bUi8}5Xn3}P)ur%4pydEfsE-4HTR1w@sJ-cXMn{CX6N?kDHNd~XIP8s_Mf`(P?GtqNH02W|+wR29w+T6j=$2<9(b%zy(*SKe|5RuJ*TWv+PrhHUV>-ja4+7B^_8mRuYb*+q&f@r++>Nh2oeeJ{8sw*cf8gar>d7mF<P9-bpJ7te2Z-F+H`I%Uj|e=GwP$&nLxvu}(nbz*y@z0T8-;YPg!OzC`Sp>BHMBaKC{p>58s_{7WW<&K=xZK|iN|GhiRUy_;X|`%0K~>IeW`YH6{q5hcHxAtRWvNQ2mon9yYwd&qxhPN;K<HXk^>_n2X3u0)sv^T<lxTyGvWK93r6qFJaOep$k_z&tS1IdKJ8d-XME-E$~tM3!&mkh?o{ko)MZ^=R_gr89g4{*?rp@lUiQ=}<#VSm^o0ccTrm8n#@GcOMUE%TYT^Q3aTSWN8hd$8_MC0yDn;tzKdcaU?|Yqh;;6(IAeSPT@^Ff8YRdSYd2db#3GgQ?ZS~rN-nw)cHnE~DJvQMzjV-tf{5tldA19f^ahnt!12-;;!HG!rslW|{Og$M?MIl^^cF7d5#nlW^rCL-Dk-(6%Pf55tb4{rT;;jNv!RR>5>H&>dZWg*Mq!j|(beok2Gp_>FnnEcKoL-vBKf;s9f(NIFXbi3dI(WIEr?cY}ad<wk64Rm^<eiS!6V3?WJwPXuP~b2vieQjQeBqBBlMpCuhYx!?I}P#oV4EqZ1!XHmkOFD4!71YjYUqHVG;c8s8?=mm2sSk;3VDvUBcEl({eh!=M69Hei=R^(dM1{XJjbAeRl$LYoIP84KWklF`JRl%8ysr2AUaKLQ`MIu1xoykonvdT`-3Z);;~~Hc5r2&I_p|Mlqnzw)4AJ7)CUp}{(xEFV-;2sJ#=%dDqd$-NpwF(b@F?lCzz{JF@=;=(i5TuHF;S1m_})U65?wP1N#BOTRa6g^o@AEofVLE3^2(AO&5lXZ<f+~26`f}2IuC?tD*PalZ3{=`a_E5exKJuSa6P~7(~s1*`hN;&}*la7X0@&g_=*JqJq|z%1$Yuu|%w+nyNr$?{C_mTri&}Swr*@Fq*94vT}ya^yh4vVX{9l{P}?AmKTKd%p9(E2^mC6`Uh5}tYNfag`PAZ9QdKq&}Cj5S8@<(^yRG57(Xc=&nId75nQLzC=`zu)j>X{oN$LU3#V@i6A;YuQ*ak2aj)}uO>Qt8q2y_y*lyNmm2EEwLE#&NKdnu6fIdFM=}@+xhpTi@zO3^#07b{kI4_1loP3mn2nLkWsy;&>8F#;2`SK<(9#nYEzW}r=PJA`}?M{Z)u<QgC%l-S<fAvXmFjfbmKe!0ZlgMqHQTdpIuJ|tG!$J+JL7QMtDx?eyS^i)`pliyXGRzC)NUE7w{C5UIB$vww^Dq<N#a|RZh$*}>jLKXkW%<XZi58|>`B*{MFM)hrl?Zg<!YOD&3cqIdg2Lm#GROv8QI-fZyYgg%2!0M+xE}(YOn(kspZFZ~8=nJ8<{}Uqgu;vWJ_i>jF+n=;o^^wCkPQKaay$py^@%2&6527=@bkoeHcPF!C5+K*BYf#nEEd=S2qX1<$*8fNPjP*8aQA;7)<K()fX<eGa~l8V=3%2L1{lv25)NZgL=RbT|LkuojIMj<J_)ZUAo6H;1qoGLR{32nr<d9-nH;DbWN0`?=&5PvvF0ZSTfiy`uC~^OlyJ|hF~wnDU}e9!t>*#!_aZ@B1NvoXdsx2VqcPw{+U#xN$6&>V#er<z{fd1#8zOBNHa33d?<Dd>(O;2Bung^&2xg*s_&kt25j!y=M~AUNvjVFo7z%iT_ZM6oo<n0DgK0nP9F9kJ+R}{$G<MHVdwI?IdiQLX2R^d<;xh356kQrm%kZTxq1>05?vWu+25XByK26HH@-FVSGd<b%6$f(!Bc}FXgXymqb`4i(OU9kguni8RTW=e{E7Al9O65lyz>~8m&V4{31i(=j8wP}g<{#5GK2(gNA9e9U)`D)klC970;35!0WY?d&<S+y7zAJ4BoTzqUq27O0jW4Q1<u{1TJMUh$(WwsSp$D3Lq@+$=c?uOd3Emp{DndsI$B^FdyaW6EQAlyomAIqy$9$=?MM)BO@c~?c6A*MOTpnO~cibR<`RH<zNy#4F@7`J#OL}z7STs#S*uxRlW(gwfw5l;M3x}NR)Osx;{#*(Nd;5_{yzT<vp2Nk%%DTj=C&8p>y)zWZ-TGPsfOH$wvfF<ea5r{FPfA|OERj=~&9S<P)+@x}Qw04i>2PvRw&IV^Mi6zi8|nDi_}JqT3A%+Q>u2C?CR=Ycdpsj@+vVN!RR*^6Q1~@VUbOA+u#qo^k{6fr&9bGda%v#d^;mZrlLsmzRX1I1SDD%~W@vyE&T^}O8q6gJiitMnqlvat92K<s^if9K74<?rig`$JDe_}*2R)O`oX<!|&wqJxISC1>SlSI)$;>eQUd_&W*IWNL-v(Lvf7Rn>M+kzfdMM-8_}|Ffvegk}pTs0i1%oD67iBO>eGwNh8$#+5ZrkhnA5z)WfLcTxM{?{iNYy@?o{!@7o#^i*eOfqJdFYg*!g)Vcz*86p=VZSVK<;!*@C1~E8aTejks-y=O2Iga(RTyMs)Rskd5Opa;Xl^UY^(4NO<Fad+vCqzy4MfVH}<rAGs*M~Dk#Ij3R4z4r5?YcY-a>;SqHfwGm!|8<&W`5UUShbN=!3!4ZxRySx$72I`5tT*mHBZk+~F#XKF8HOS@erg)Ve$fm{}{a1z*)ogQVFXR@#hJL1cMCf4)$<iywK>JZ;#m1I%uN}J_C$Nn1fkwZzKQ1qbvFE6|nKK$^P2A<9<zBfD9OEfuX{qlty;$#f^04)q}T#<hfjpc2Tf5h{fl@e?X650AeCl5-nVVND`J7oi$WDKsA#IqdD`#GryHP0o8Pyu6<@PRwMp^DlG^;YmQcY)&i<N}4y*ub&?;PwQQQ20rGfm57-?*1Q^I(fP~$6Cfy5+F;t{X?IrAgayfemjEkFWYa#nR9jtCz@?JepGar+BZB*+RuJkzGO+Smg24a-*GeR>Gm}Z=Y2|GE~5i8q(So?(HI?QPE?EzyMLtSfA$#CVWIx=THsd+gXKIv9<E~>7yr12@j+})_;gbxUNRHE<8@^K$IO_o*Z|O*YGR8m$zPWQ_z-EkONQ|)AKCz@0NZdRhc%Ea{_nPkofRSfso)R{6{#h}W1z?q-5W~KNPR(+_pcqf0=ftmN0-~8P`;qo52tpZy{_6}5nU(FvQrQ`{;_l!R4<W7){|O@JaYMS8veHR`yVIXq4Kx~sgH3C!Sw_ly5C?niro-^PlrJoR6TLO7SwI&W~U5L1d71vpoY;?^6v!2$OorI$fS*942G6V&p{rsu>vD&fxK9d_%Xk|f?+Ot^5}0w^RLNxl<04!rQLX{szEXbmAx1><BTM*6Czp0fRD7+12!6ffjQ%RcD1r>N^OBeKSebKtXW?uC^E*+A=uQKQ3b#mh^50D9KqZ1+_7V`r)*5Jgx7V<H9vn(wT-OX_=${CW)g6DzXf}_&_abqBBn+O{kujA8o?Ank;{*e`Ks34y$X0!#qSMvwkL!Nyh#eZdX>BLS-8XX0?EXQd}zsaS_<j3+cXx`qo8bYu@i4<udhRxV8L#vF_+)cl{Os0j(9WKDfwepwtZwkmya|p-J?nZFILV7*bSK~6nDqxnci4r%M0Q})@g}_-(?v<hgj+h$8qqEpcX4{5b1-JNIu2nkXAD5wLht@aAHdu+#7%&mjI`XdiKnGh<{?aGz&~84Pu@2*k`5X+KfHmtju@4s-rGr$GViJnDKGJ@=>VoWhA;##OKP7DisMoN(;6nx{MWiN6EgEif;(oFt=;HVO8)D3FoVVYjbNufg#8W@gzExc^c?8m10<axkQ;@tbFZ4#c##h(9-lW(t`SgIi=py;roc2rbbROPYS^y{NZaucpqgQgp}mn;5Qw?Ai$NLdfu8*Nduld>mh+&B<Wlr1T)*gt2%#=h{F@n01`P=Kg#EQuSu8B?l)5kCK1&s#G5Kx3{s%($|CUfclJgsG5jW@dmAJL=o86@_`m5LfQ<ZxeZDS(_=LYyo`UxW<<C}Q2{GxGKrL<ycJo7yu&;8ws3&Jjk~LC!DbOq<*?8uR6%XssOWD&O%qO>;DKHD=PSujp>J27*?ufkbjM_YG=+G6{PEjxWNUK`DPX$?~w0*N7AXkFH;C39`5uXnj1qLAn$e5-xZKStR`|(D76G0uDJhu%LpFUzS%_@lH%rgh9coD3~P-;r_ekMfL<3&w=>zR>9JH#xobN8;?;;cTjut}WgEM82tHUftL0#Dw>a-J||#pma@ugJED^u_?pTE&w#WxHJiV?Hb^J?21T2nh?-ehaSosthJI^`YNAEh&7D!}GuF9`85}$>N-kH7v3KK<0CJ|A8>wdlBJ-dD!s>GG8GC58R@Pi+wOk7aY(%z$+i<(;eRNFR<mEKu!p4HuQHT*ee}GkAtT$DF@UiU?$1thWIT0ac~yU3usSe$B@#&|79mQ(WnG#H8wzhb0OH^`$kw&$qK#fRu!~#ll5K$U+$h59T75d`>FL}$2)>-i+(O#yT4_`fTFEjvVIU@op^Oj<N0Jb1cpo6z?w^HypfBoq<0N<74k=V>5`(9+$Du;UefH??8E6LWmlT9aqojztKXdeM-!zcK)_5g7L)VF5`+$6#1x6hfJ;(v^MXcqDwV$mNL3eGp?whJG7LXyz)BT7e+bdLkZff+*Ik~}c2FplJ6IbJP%CWW4vI#>mj#J-RUB=SZ<s16c!)}EkSx}6o*O%n`OEm{#SZ0DPnzLlCy};BEOaj4p`X7Y<}o~#k7uZ3^-$hUv-Hm0^2Gs38&ri03i&cM&FE5@P^uEv^-~AMxONNmc4fb5d4qpHfcQ@6u&wumf=*)E%1Mv7QZ44B&TF;Iu3D9`R`8SUXYIyOb%-kq9SA&pvUDpX+vf8&p}a-57S)Nf#ilFK750YxK%`i@>0$3_7NB)V45K6W0OyHVxeDLOIboK}FLsq#0F<~{JU@XAdeLi^hAls5Eru2+&_dF!%eV>FxwaSF-+Q*%+_4dS({5_j`3;f;(n$$uWhAO2kn&<Z%vKt7+CT#lu64UwWW$(o4bj6lck!`&TpyRMoH!r$g|ba5Mx!cBo%p3)U>N-#qse^!x45v*9P7FBWb?7&^g;J&sI6EuemX^o3XTg^n3^S+U(wo1bFCSp5B`+DcP2w3p)Bo*2V;In$ZQTaIqRmsPNiicDkMNu&r><E2fi+J@=a_7>Ou|N0Fy3Pbmh+~F@T4^#?T9}gJU-IkF4;jYOtiJWd&GHIGmz$b%%V1TB|^9>b8@Q>GjQxr>%VG7Rqs2RCO@GD~?LdQdmA1op43}Os$7+odfZ*vJ5U8QeVJ^zr-GH!DL+fR*X-%`zQ3e67SxXtSvZ<d#K{f`xMP?L3?OYY#;v2(pG5#3Un?+H>=h+!dTp#>gP@Q@{$Lm6rNTRN(1n5p?v(c+fxYLgf0Z5#bW_b2I2=XghKCZibg+GTH-7}Cpj0>34p^<VV4nOW5^$v(q#MUqsABL2+N)DDPhLzQ{CVb9)f_^?r6rw#m6f%XY5BF{Aa&i*?p|Hvzu@M<0JFx1N;2t{ftP)Eo2kUvpZy1gTfq6QiG^FU0P^;(3oJxPMpmFI(>HW^eK}6;^}jzjd4%3jEXaN(#nWBY`Y~UWStnJ6tuY^2VQj3l2Tk5%&bQ4*B`zDPZXhI%xY;<j0b^2K&Z!8dCFkbMD_HZV7U|@EiJ8}5E~p3OnEcP+yP4{0Gn4}&I|ipo;KpnNIGylj)jQ}L3noU!asqaGja;;p6#+Fz0PJAC}!=ssdv`Ka`ta40HvHI1S2bI-zI8BkZ?@LP6NcqQ&(V3Lp1T)s)_l)+`yr@?Uilo^tuD<cy(D{JH6YE0A2L5!R99dR6-8u8E=)}4q%{SeH$3eJ_5wfjyyh3wZB1gk;3;9)`iA%)v(bDw?T^7&mtw=V`O!xIg++g#B@iiVH|dYC2zof-g$kzcjJl^{vuxGv^d88UhMUxKWOEdd4_iOASAqjZLc3eapgd+vc#A<3m1E^xdRV)J1;<*^QyBX$93o_I@P?1uu6zT_99#t+zd+m?R3^!c4GPELjobVN3F3|rZ!|1K1?9bhpfUn3}!VJptg~w%kvF4It89T^dnu!aPs6<ZJ}Ico>jL}P+s-IEAhLBXCs<)$d&w{S?`oIXepO0M1-V1ObNz)Rkh}xXa%5WFz*<qfowh#&<sWVc7`gE)Z<19wmom^m&J|1Bdxa~Nio;LAGHu5-8&x`I~QW8@+1fT`r??zUhtrcuR(QQ&j^9QV#2L^m|+sFJR;?skmm30t!Lyky^RS=P*~A}AB}Y^i~l?^Xr@1c7a-HyK;sRKtVgpfV4Olt>tX8Uv|j8U`Y;v!dA=GpQt*CQ%s5=0nU$s|CVk7d)y`?Lrdu%a+fdoOSUI^3!}$8daA84=L=h2B(^G7N&8*S_i{1KzCIKk^aA+m=Hz7MdZKTWZ`>6I-$xZ+7#|J)T@f4wi=k|&eF2GIsO5t4%$Rg-fuqaQWqjt>T1QF#00nwevKE%GrEy#^APSrm_;6-9Qb{w#*U@kF~Gm^Vb+);;ZF|sjXkna^pl@sg$!uS8LB!&!f#Y|-i_h_it?}5vya_vYZz|g&q+1DzU^^N>oc6Ro{ojPhMogq7b&N`3>%Qf7*)Cf&myS^CWOm@_qK?CrYVGHP|9?;^>_7x!BCf#>YNW{a59qv!%J*Z)RnF#%b!x6;SLDY|7^#EehT`AxXuzv@9luglKoyc*CFtbz7@w9YQsbB&bsQT;dfadRF7AYV!)u&U{Ab6qflz6ih5MC5eTB%IG4?P<Q8QTr^Ic)R9+bl40ajdnOOhSW6bpg7jW9ZO2+n2G!L5soY9H<<GM&s?ylk$c%&!$Z^{X3pW#0q7AsodNj9=$RSr}cWaZ)Of?QX$SA%HvNS2NF813*nE6EgX;)yhik-W%MLZ(YH^#BSo^uvj(%z>Oz4dCtPo1YwOjy*dqyAQNk-dut#vI5KURFqIH7}6Ajc$st^>Qe@(i{I!e7R0raa`2|plZ7}rnwt78`}8<Mx+$eFT_3S))la=!_e*mJcd!SJ@X8XxtjM3~TQ-}9>$TrwOM*So%zV?n8#jxvoXlGBkWk9)hK7|OI$2K7@TOZbK~b|BOhW%qFnz_Cw7HRgwxD%6VuZIbBRp0DY$c3{NkYZ`jDDYEcLMoXIVZ1$<Y%q{V$<G>?OZ(bx7eIq3;l=aik-ZpJsvo?1h$f{I!w>5xj8VqLRNiU5?y}u4Z#p4MLYZzSP4<u1mmLb3&U+D+sA-Qm7B$Lb(9Y8J{SiDgNH94=)G!B%v9)EUy{R+Bk;q4j_d~$Q)F0wd_8D|J|GYZt*P&QDFX!rRRM*~H^VEi|LV|Q#>mY<w<2TZwH0n&BhF1&s4VItEYp0_^|!2xnwIDCU)oh#ohj$Nn$C_!=g2O+4^LFy$o3+1-$tQn!RokF}T6egU<QwiJaAzb#x3AX@C{N%X_NezSmSAT2pzpJr-Ja+d}z2Md@Pp-f0IWr*MQ;HtRP(Ss@C<S?5q3(v5_KR!E%uM4y*;7keSfQ%~nIIY5gD`>Bt)>KE+4-7THpBxMqqVc_1px(wYds`C-D3Q}GME@KNbN|TJI}uAz{BG?jgvd?SaxJRProyd8eX%3UMyS#p`XKl+zhK3Z-UO>4`Ixu5M_q0-p?c%huH|aM+9KZUMxu&Wvqi5E_QDIuMLFv0^P#z_?gG>$3&_CkaXIhyi?<Q;A3<CR)y;?-t=0`wD(8_q~rn%W@U1i4g|<D-aZ-)_ER%dE_mTkzMNC6>PaH%VBNoRaYmF!<(*$Lj7K-fQ)>fv8I;!G+2BBt0>iXeA7m6n@GjesAat(~Z5-^ihR~DDA1~mxC`i~2@dq36c2qEl)Nnng>!c*I>etL{!egnOSD1^gf<e;EH89E;@2>%%POx(3t*(N?Qbwq7vEzmtS@(^5jg$@SEghwK(I3x9xC#hRm+X=a6WaT)>dHXgWq0QwJK6i$mA=UEh~ZJZwDz&d*u3g!7X7v+8zPO8)D*lV8ukHJm^kHS11SAi76}e06P>m%5cwWF`=%xyeB{9^xFsx?#Kz4g({_8w^nJicUJqU#o_N3J!)f-Dc0H^zmqrrQYov}F&S*)6*pzK^lAB25omBE~D_q?huFTVr(g*YIZM}9O4tK*S^}QR`j)g;~G;92fZB2x}&^M#xgUlpKmYRh?RLf=g9p4X5qY5$&ipL2HOB}YjP^)`mPpn-#4G<}-D0kGEMnBK`++YBbTA@Y|OcpaE?uXDBwL+O+vKWFL6Q<f5{8!(wxf%4a6^DCLg{EFFMAhHFDAEgEb)cHeF3J~MNOdA%sa-1n+RG+az)i|O5{vEXlJ!N8tAhFYT19a5St7f_0bjth<Br{!gWFZvCj5!kGKn0tEQ`=82s>d<42smCXz<)VgFIokbOB`7){MnR8&L*tF3?e4KSTGTgN~#94Lo&-?dD>j8AAyI{lo+6Wo2N^YHG=GMM({yn?zA)ZalR7zZM@70&q62e{y4}1G7tHu42|ffz6%{U;?D-H#p8{)J^<d{E;!f9}wmFUQ41{zSz9FXEHD(`v;Ad(iBUHW~Kw7GJlkyFY^sl-a~S*d=t$(JUOpA?+DQbVv?Ka%3(Q{f|Y#JI388i1nVA^j%cGk&<S#@e7yrzWV1bXk|9=TH<<a?E<sF!b5%BcEkD`>?0q-FiU<0nnrI+^V9%Tfhv)5%MCr;vV}qMEZTD=bTuKOa6X^Z!-C9dqlev9<Jn70n!%ku>&(%+W5|T0EMJjEFu*i)$Q?^vi#B&p#4rXi~y0#<>_9jFxj1FFV0fo;wgRwRzy~Y8pmNx;;*r{n;0j#I=w9qAFR+_Y%W^rOVnEDECYZqoryx8jU){7yIqL=--faVS6f3y_rLse64iH&>46PId&qo=C46XuCd%CGcLfi0obW80BCh1&1I@4QL(Py{_dR3S9h(2tr7`eXwJiy|;}>3)7c>t|&UJM$Dwp%zsrm|gBg!wbAGLcg*b+nC^uH&NZj^w^dMAM>?r#y18_&|&pET8R!MbV(P4R&f_}KJ$W%8&R!I>t_X-HA#<Z_v9sbQ1iV*j##PSBJnhcvD_5!1PP3MZE-OKz|c$e-QkHmZU4b(ZWp#bP*NbGj-}d8jJByYjsR#317QnjcxfV;`<Q7~4QQNRAyES60PfCG_K#q!c0UkXW3O+dO{L{Qr(5s+4rTji8Hk2JN=*3x9G!Tw(trW4Cuo;-QrB>b0A+B!G0s4@CI%CsT(iKh|9vmZYPt*_jx|6NL&&ocHAf?IO)>s7F|5Ui^v*wUtnbbE<ose@F0CLun>Rb+6O7%Zz65`fj`^Jz11HeSElA5dBBbSQdN8~4R;8y@z<Yc-ZdtBiFZyco19saD*6~^Cjh3-Ga_xX_Ge%^gDk?HF1e_?DeAw5k;ZunL?36=&={>sSo@sb_VYwsxkY*hYD|-tbrsH+-)pc9W#BaM-F_x$LledL=TPkzNqp~>uGyDpet(g@z*dNG7vvQct)FJdHyg2U<#o{*nd^I7kiW;uckN3f#_5|Iy*Lh<q{L08C!`OJaA7TL&l9Ldd$~2Us0hG<?dl<fdU5Cp<hG+O-z2zq*(Ive*UmK1uh6gpq<X{&7#t9}5R~c1ByrjBqrrLNhk=_cd3Q2QYKE8UcjSZyq2(1Z+EHVy!;dyokr)_<NC3+fkf~LLh&pL7#ESbXFh#)_DKwH2Ok#`Zq!W*;8?rB@)=1wnf+8goA5H9f7W)0QdjoEkaZ>@mUVIIL`Ghx_9tpuv#a?9IQEU-&iUaD$Ht=Q6F``u`U(Qufm!FI00sc6*!wN}q`h5-Da=k79QQ7v0{i+~pqYHc1;WBaV71(Xg$(4S0?GH+A5HX3;oiDd9^E2{?J;{W)qwaWf)t+HX>owjKuagmpb?It8?>}nHSszfFbjnbz;gN_F(s{eogch6>Ju+#)L%-ZKua*PBm)v{rO+HenvL>2yVJB>cl;G#<zv6jv(ncw|%&CR*#Z6r`i09Olsj@<9gyO4Dd0|io!<-PByvrlE49WKRsaH+t7HjmCW>>c6VZh9f)Uy*X|sdO#BP%K;|*I9L2708E0&?tQ%GMQnLJ!K#>;A!8@^0Zx^<%`dI8{KNQ0#Qr<`e_Ba22$;>cIgzuF2HR3vy1l}OJ719CWzGQ7~}j7&A}$j&m0bXs3#P~97$C4oDr=xhjjCVW+K6sDPt@x<GP&8cLmI>MavRoFfI~WM*+B*@EI#Qu#~Ie>u}W%f*+>$%l4B5_}V;Pcs*VULiAPVvA<oW?iSCPT9M%B5JUgY#~AVZHO4^800p*FTmwtSr+<Tf6JRWeRwv}Z@`S4#w_P$K`v8FiA^|l32Tlv+Z4<riM(``P@urVSQ6`1t*I5?frbr_p&^VDnV00Xpzf(|*CqZNosT)=qx@rsMbu&*v{E*B$4F9JLcUEnmCXef^%?#gb3p%;H0!F>31gMg`_PJeW2Luu<&f-ceK|PqTdGh-2AoA-3AmCwh$p7Kc5Tw6uQ>(D3E|E$^q87UMo+jA2K=ema;89#WEeqhK66|9_)r;jA>|{JzV7M?xOwF&U-z{4%S7*}m%}^@EWP{P@1FX6)IW%StG2q@;?e5+U^27Wl%Tb-@q^E~*^t54t(?tIWQB}vzf+sgwLFeO)Sk(c7(lr0+Ev*hRY}d?qsmrF_|EWzhwiJ58WnT1JcBDPcPghUw`c>GwT~mBDX<9}vY<q{r5^glWta~Ga8+k)<;T+`{@?>G%XbzS!b0D_8c$<E!nsKa+qXc9aBEiY!4(aEfCq*hjP}v1Qd0(rj3bGUJr5eBfn{#F6QeQaN6}_Mh;9xm8x3orybV%E6U=#hn)NkmKFICcELd3xJg^f1&sfA6HBm+%5j8UQTPEk}C=={Sg!JD<6@dpJkbghtOAk8I*)QbVz_R;s0xgNb>BWL8Vn>hph`_X|W9`8fS<BS7v$@7%&^D-(&${G~L5Ez~jTG`le<A|f}?und}Oa>a5{ScsKz5wkcsA-ZBW@)eO#d2p@UG8%H@i(BjbyVy=)N9thH#Xf{n2@+Oxp4Wr^rNTV&|N9|B8bcQx24(hy0QnUCtr-u@#g@rq3`gDiKc_Y{RUuVHDf6JJK49!qd892bW%oc!HNRr=o*m=N<9)Fr$XsmP+`khFNzutvPMC%hfNHaiMGI)1Mp0rIW?-r84JM{TUpNsBqn?}*5qQ~>5bq~2$I&iF45)PR9&`?;OtRukeVz0C&VCfEMV{ukNNK8$c~VzOJ6-IKz-Sx^xJJwK<B#N>)rE;vu%vX-;gXXMAA@OVXz9mYjp6h%I2{hwf+a$z7MrGM@H*d^q!iPlS#WJ(u)y|NSsI?!mGlDw}2_c1eG`p99%06uhBbm#=uHx$3u|H7Ao&&iKUIYttgnL&B0-<XVkguR6KxFCF(VhGcM!T4kUn6z759_K>f~7VQV63OEp{P$G9bpHUl^7*VNQ)>Xd|Nj#ex59~Q|$hKPv>@mae$H8xv{Km?4s9@TasMSD`UQ52!blsUDfKUXc#2*r2xjM#p&Yd6HLD5cz71UGniwT+bq03WNo`qc~<B=!9W56;H({vTn$-hLYJ=AC*+AhGpf5;#@hUJuk3r;i*~Lyi#s=Zw{IZ-bX^Ln|gcACHGR`|mO9CPvryg{+I{;(-0~+CT;#J(-pm#_eMv%gZnTd5osFj5K)YE=P{y3YJ1elb2riZ2bg08-|gUK`hJXJ0d~fKkAAP-H0gU5G0b0f4pjE#atytbuESu1tim%E>NB&=3+z~UzffC<}Z-3e4En9xAJM(`kAu_+0u!c%sjRuzh^^pQ*MB8M*CY%haflk^Od%!3AQD7fKjGod-YD-x)KcpRXDAVpq~lQ4=XUCbv_VTRD=;t)R{bBWEv62j4?-~U>!?!!2--S-q<Z>1@~6=Rvv-^mGM{)UEKp+M_m1ZkPa6%)r?4%;f?-K?&8<t5J}w`hM@Fo=*SEr(ZCr$*^Js=7mYgqSLbiUD%A_i+fZQQlMQMk^tI}#o(U(irS^)J*34NoK&Ms;#B6>G=tfiZK<@^(dZdTzD012Or7zP=u|c*7*s~-9A}OADC2sC-W~Y3?yp%*G1M=kqlzo@kq6*;9x37_~=J;}ofP}dmH!A9{p|qFsDWSMYEhKt~ph;09K9P%)f+36+ZtqO|Ar}jhwb@^8wV}LcrYwuYh_%=kFPbZeC#V+tSUL1Q)^!yK7#nM4cZ!lt-bw)8@JcW<e#LZ`^sUjbUNF|UhhqH-bm+-1PaCq>o9s}eHzqHQhzT3p2j1;4@q<zWAyN=iCpAsGfPhPSG62nk*b0K!M6JB0)r%b@4ORL^PSp%MYObc1Wh**k5X&X~CR}W;a$>{35+-w`oRs!Uha2kqYtPhl3p~W6_D#F{srgZSW+dKv>Jx=lV?(|?nN}yM1#HUIc7!bjSY4ylBq#OYM^(yqI!aQq%tOr6k4-o{$bk&i!s%ouv?l`=9lYm5NiJ0R);qA<!S*`kFpO?l*YL2Q`6l?GYgZDAsI4yWSn;o{g|xw$ho4yrV(rjFwoz!_RHR5M!Vh{2$sHWpka0In^yOU(Oae#EL)R)zt<bv6deHUh#XUXI!%}G3K%!}aJSggeHaX-^%*V^H%4B+G9~hq*h}gdLT`*pU#~7lk`lstOekU6|q$I(6sf|zL#}0xzMJNliL5Twbu@88zC!hR5jtQmiMj9cvPn`}LV+jRCJQ*`mP7cAWk(Dum&F}a&@Si>hgswAXXOKopB+#_Z^!{#ywC7QTxuTmfaL$B4M_tf98B<e^e?Yk$1s%({f`U_r##xaBvG@<Ym!p14ew8CeqH)JxD^#B;o30ske2w3Fj(*;mbco|%ts1m|{BaQRt%3)?jvZbw11NyKf5Gm!`MRKCX#^fmmantM`wHn0B)ra<{Wj&OhnNAy#Q|YBv_7r3s8v1^GK2TuF3Jd81Ln`af?^a^Q5cL#@3U0kz6X_T_g?J<mw!ZdsVWjk_ey2s)UcIq!RY%qXmz8Lz>3;_Q3O^S^xo)gx)NZo_TxFd^^%i!8>~qoY)EZkmIXX2@37hG&X<QDO-BKaW6SX08S-X&@df{GK@2vYvq0Tht9Yq<nnwMWX$5J3k`GlUYJ5OzT)G8vLYs9Bh}pttBo77|5iCJsK!(K{;vZ`A;P(qfJ{VzC)T|8BqFFzS6d~|v3+oK{+0n*cNCLlFFszXG0EfMnP1B@-4UrK{=TTaHq1JmsEd_(fy|z5Gl>8O@1Y(6aqQ&p|s07F=&}-Q%&9PZ?@LN!5+8UOT8ECUYI6TCDz2?$Uw!&2r%(7>yPQR#NWd&nRS!{%=>}^@9<tU3KGpOw4f?g6#bEoVGazAZpUh_{W>mN*1w%b5fh%$~&7_`O0cu+*Tm4=$l1Z1n9+@TG|cZzT<nEjt$Hz3SH<hmXHkQC!;GelL=4ufz3{Gd|u5vB8c!U!3PzH6YPx?*A!12`n-h$0aww=94?W})?5=dZlD6#8UtEvhb0l|Joc6gjz>#537oDCI1th0jr0D%>X9^&FU{H4_)DxE+ELV#9yUz0EEbOGUNKYFtDZr%?|dIp;H5Yx6l;*qT5;82&p?1qdyq?o6}OHF$};q(kmOfv1+d2tAI4Qtz@Ch~2qbsWeS^i%TD<uDapRNFH1#3dKfeq;lp?AM5ufGp2Se%cZ*zQ77olNHpnGWQB|(>ssExmAWrk1I^p9^)lswx}qoRqkrsFFUfIW2&gX5di35OBV*!13cVb94tp&~bdC3?Ly8@KJH-<ZyxqB-*LleNS%MQf2HuSs#a)E2h<`XatA<t7flv}j)N7n>Fy%K+`}dv6S!^M9%fK9hZ~t0z0{6XZAlN$yBICB=MNEJqrtYyG31tFhEfqap0DHpDA{Jj=CvmW*B0@p|bA-!cFI5I?0fcAY=nd3O=y3G<pkOfcPq6o+$Asb5GBWLauO>%bxW#DWc+Qw3T5a3{s+#8&MGn}YUsn)IgmT1yi(nze{wy<gvK<ha)L4%_&$|CW`_jlpz37_&Z1@ZGQgVF?YjzV7A3@MOF&Z{K$Nc7#0k29h@U7OUyA;jyeAjyzJbj15G*2LAQ66{!Y7wjyB&B)Q0KMaYN!H~pHFB^Q)k;nmgaD<?k6o=#095_mMhdvnj{yb&Qt%_cg+Ny#B~&@H1Qjm_|9CH?VC(8ZHj^18v#&x;NJC1&yHC3F`W8V-XSQ0!QUln^VJyDY4Pvr;tf8e~_ASK&0+$aZEl{?p0!UxK*%9?4Gz!ak1BWBnYd$M8MP1~h89N@N&()u4>Pm1>|K*1aW_W<LzZSZL-3%@p@DS^=$1?O+R_-YKWJM(e)kTSJTu-DnEg~W0bFl{3==esdmev`1!T%S<*qNSc{Ro&3`S6sCU0gOSaQ&yOUeL~#S?FGK0urhEt0<JzH<IkIFZKtLRbbBr0sD=n-@P2X%V4=mK4f|@%JfDDCD-1TCdzz)1d%@AP7ktNNvZ+UDvwhPV}zsH1^R}jlarrD9ZFRNhn>%8Fu71UAVAF{=$x_IfF+Tb*PCMj9I0R+5FCDaFrje<rz;Y&`g%-|0rIk{XbEf|EUjcMJNg+ugxkGUJONcW>^x4S3$EC2=?h|*b<(1E1EXo|1L2!4=h~;bMVK^rq8C8~aP){9NKA}&^K2Ob>s}d1G;(ps%VAUAWR8QN)(3YkaN!v*)$cMq=rn!t9~S-p6)bQzS@3+f5#QWp9hrz;ArcvUCg7-cg~2lH!O--S#=5LHHxv}>f_vMZrFRdoyjIdOsJPkN<t^b%@f;K#B}sY96m!jtpZ6b$vLic11iYCQTWBY;Ceyl>|6^{ODL4COLHaH^QSxOWrKFfrKv0uZ_Qiw1Gcsuoh`0^J%Dm*net<{gB^e_4PTWz8$)hSwNRb!Hi6tO*aEC%P1{n&Z9GB0yz-Ai&ypcgg9qv<U9E8wKl50-a|3DljTQ9_1tnOaxY`)wiHWBn&TpRwO7c)rfGx_|4RMRA=764B3c<dOj#NrqA$KEX8_w?2V)F29HQ~PeN2T}CL1R)CA4QWJ%g($p_JJBVWxrOE9Zg$^I`KV{~YJM&_3&EJq6z{3I{H&TeI!fHYEtq@{bQQ_hoopy4X^Txda7Vdn)-ZwNm*NrtkqRnVGh40%0iPKu9@0A?eX>Su$DH~b{oBb-X13=iQMvnKoA;z}UJf6h2jy@76(?Z*s+~<l4`aNreh3n)a-*=$lCtn2)W)oD$m?$>xQ^u7WdGZoa7)^dx;Y83m9#kbV7k~7;H9upP}TmxiVSgi__b0*4u))ceX%p5o*a}@TA1=jac|m`B6?)gAY_EqQ4+B`(>0JVw%OeX3bMFBD`b_Rhlio5G}GqTiimS`qf+cvregu7o(j+HOWy*}*&i<GTy`2H9hdF8c}*XU<nQ^3a+Ckz5`caHZEJl+&=OR6A}8+|Ir*+b>13Vi`y7i`%kk5dFt&fR6&vQ~SWb~<p}C~VubI2^OxB%%wTwa-=GOR+IY0a;2<DkF&|p(=ykvo>NiN~2b=OD*ch2w~^Sb=rox!wNG>Pd97#mpX$_8LYRFmln%j|_1<ot}~80#rYn^=S8O(+r=8HQ;w_v?wrh#N{Hg(Q`#LUuZtAo{z|@08`sv%-ebN`hstkTE^mj;-M<l0ospVH`zki3R`uxDQ>BSJlutYJ&!OAi)5w+dC8qiy&@}w~$!9a1|>|HP+JhyP8=^SSofxOaW~KJ#!M=kCyPINFl(tzu*WnX?(@IC)9w6O5XVnr|*norb~qF+g3i5_aCy{%%#lX6s*YwI@o-c$<Gm7v0Jx4L5$$F8<8o@5eLOLLVCz$)ehU#|6PG?q~B>^l;F>Lp#xydeiaKIp>SDCP6-U^!-CuR^=<tof<7Q>$)aN6`F`z%a(hC5Cr?Iz`fk5q9eRd|46)4cKKw-ZH%nc2VY)lLqysIdDDRH2dzsIVx>|v*XfYI;txkgTL?t~uKgWl;AV8B<gsg!reZQ;4{6iDChRfQ&W(Mc*xTM1+GeYs_on9f=k$(!~t6jz4yv+Up3ZT(RggsI-g%SgJc=>ZK)`FN&dQNOlQ7t;>31(*&8CyGhB|A&PTEAaNER-YdLaF?(@)!=$n6h4fXeyHqV$c$x<5y3BBv~57=QyNQKx^KMia5MO!qI(zONc+9vW2+pON|OeNQaLzeJv{O><`mc<>iWRC$N~P&=&l!(q6QUx$=j0S-}A!?uW){<a2!id3iJaLjRUkcQgEchoXc!K@7G|2Kf-%KH8v<Ozrl|NQm<pY;qdjOWmq>%JD-V4Z-^r|Cm10nOBrM(04S>YwQPCDjo&Lbn{`$N}u-o26|XuTaX{25ETRS-q(I=ilaW0JqmaN%Id~-1R$hqgWE)krq`_$oFvD==t^>N4#HT|#Q+3)$`SIZnTZp7A%7Pyvzg_?K>L?;b<k9pYwSWp-J$E@O+a^r45q>YI9N-B@={j}1J5hD8gukL@|n(s%%NmrD>Md^_jq6bjEM^uMm<BRi~#@%pU`jiK3KXYy_NwK9cTVO|8#jgL59hsKQb1hqNXFJHltwJ&QyxXC2x%}0EMg+9$#PfYm(vJ%co8sV>K*`{ImU+!u?5e;&BYjf#PqD%-C8b6Y3Pg$mFCo5k+_1gAfp?8Z;|s(Xn0qKKwPz*e2~n;fY{Td?k!Obdt;Q`BEre@xs}yaqTKv<V19jKWFzXBnKnqWOMeF;@C7gn6$4FyU|IWex)1WbZc`-w{C{QwMxD*QZ4#DQkA33DIlKXC4v$D#$q?{&-c>Y={GM@$P|XH?RS1I*&X_Xx5#kHcvN-m$^1*RY4LKKUpWluMuH@zWj{Uv5TYey_qF3UbE^%3j%t6&J0vO{?~rc->qTmBU}IkRgef%uLQCZ3*c_mbGwg&fOpngR*8zjG%lL;x=rS*mzZHS`PeSLw_zFY+P{+!k1f)iu$Mra0E(Z&q|FYPSJH@xvE~Tl>zHVDGdhG|h?gcArUHI#DrDvFd;A$4ruCRP|$#p+3P7NI()$9FR0z3`LtnB21A5d)tE2ODXc%+#eqK}F!$;9g!?1xAgCTu{-3VrN`;%1&!m#;*k^7YoZ6+QhT%mEz|VV1*<5W{FJ4j0o#`~nI|#DZxNJjB++*mkeprrsw)P-Ak~c1@3$3c#dUz2qpI@fj`!ul3B7jh!xd&1CI!gD<XrT2LsJkFp3IbTyz(auzxM$j8cg5Z9_+>T_oZ7i-hQwMS_P^qqV=yZ`;XMe!6;gWL>xnvp#0=cu?CXRkUZAe;-*0BH`M22YLyo{G#h^#9I74yTo=y6Pw{H!iR!=hcu9ESS+@X-elRw8-!E2}|SOJQlAfg!B|VMS*5Q1Fw<2y|zL$w<BOoNT#l@f&JUMz*?*}9NXHscHzX|vnIS;x{E11H7QEhB*-=p7TENE{|oM!TH#m*XEC~feKJL(k9dlo?2B*zHuB@r6nJfj0A)A@j3Xz!r1ykM#dmKt)0@cBEhs%b%mkjq$F#re55hv2(~ecJVM?XmXxEu;4{OFMm#7WT57E9|b9hyGmSfjBgz4L08DLxcuGdi1L5_H1cyyjX4?<#GQP*!$L!<FqqyH9l1ctqeteKQ}B=6N%;RC79wsDJ!!C&PA%=yrSV5u8p6~}^!6bQrH)j=rfRINs5&q(N4iktf~*y;(&8C}gWaxYp$zVDdvSS)6LW?v^qDl37NT0t5yi9IHwa!9MFpO@#EI%R0%Ky;mipDy4<9$G11|E)bD=eb62ICf|{$yB7Ll0V_#S`P%e>k^$|EMdV*8)V1pP;dCgS`w8NjHPWT)~$`@$gTgH1zkSoC%@naV9>w>?0RHW-gVOBOxf&j@-KhA^w_O_Ua#NVp8(BRMEu3tEcgV^I}7K;vxvMMAqw57<P6&fmB@!C!+uA*3=?vCAg@|-4}tVJmOeD!N63eo1&e_ecwXxEcU3ID?!2$B68jok0Ik(NJcrdmm!rn*HAsk=p6~X#H_fRwUV{9O54wYdnAQ|IG7vCrqaAFS^l3^rhAt_+Tg}8hzQ{`Gv@N`{DN?Hdkc%Ag_I>Yb;r?GrOt5sSprgV3!+@q0K!^C<SE4%%sQbO1j4df+d+t8s=Awy4OwBj8r>~bHoIZ19ugP8;`)$9n^g48)FHuP?_T4xAc?D%kG$fYW1L+$0CmUg*)7`&f=9`+@?$eKGAUSYgeE~79Lu1E39#dN#0N&+i!^okDQA;Fwt4q00y(v`lF3g`>qO~qN%m}CNiYnTMwy*xl7X$^lA-Q33PgM=ne^^r4^98F-0BB5PT)vsnR6V@V%eSxb^huY35HB2JHN8u*j#1P)9?YG4*^c0@HCLxjC*(9SG$mW90)rhp!qR^W?6caNKq4bzsSF@iQCiT~2#T+wyt0Z;+Uc^f>+&50%0CIIiTp>4Rb(T{gT&oDdqO!U2<1Ob#^SBkA7&Z}N=)_6s?|ZYL7`%m{uR3zXW=2-Cde(;old+OJ9Lxzi3dw@V)otg#r2qJxIJFHuJ<eG2=Y;OiF)r7#RfRm$x?9^Kn`&!WUHGsR_pAwS^^yiLH9hLrzdM>nx6QVsUg1VkeulDEzrd1Ng4pF!Kk6%QaN=r`#2akPu-ixAqnMRU~-#8t#tXBx`H)rp8n(I4p|<W3Z81w21<2>BV<AF&zjIt$$H`kg4ZObkl+b~{ymX-GFYL&w^7`W0G^IPwk`o_kgBBY3V5&0${8Ab7!7EK(HL6_r8%WM#`fXBfi;ms8n6i`4V1d|Lix>t`fzO#JS&v@snv|AsWRXevH*P?xte&Z@C(X>6J@1%t-0P+peVm!YNIS+BO!0s+O3V_?@|cO8XaBJpvAS3MK5he3FnKqNkuoN8Z3{X=?%d88xI)+ioz^=&Cy>0#s|zwuxXB;I&X4G4O`tfbIu=a(fq>P4r)D!(%}2Jz`_POhTMqdDJ+}piJVwh!tx88(gc^*XVn5MaT_SiB;8fhF6MaNOQ@>t<ndEUmjkZ<D0G&6pudb)?3LZ%Z&LU!JVO>S#o~6x1US%7eopS03KU6*4(_?>vok*1p;mM{2g-3}o}k)oynrFhqf!4hUZ8K|rOuEXKWhD0&T}Q&bf<@S#Pl~FB++>N6XM242<GQg5^1ZPvxisl*ElCyyYWSRX5MjgAsovrhL<5uGO`eyU4Ug5t@PpE*3lMu#Mygco~E48#F)~RCzB7iHF1yg<v<)LH<g+BnYfiP*^x=c;;0VstQzTrSsrXHU<abmu3#l4j&(AOE4J0_tb15ClAvnns8B2^NBbw8GDs_&GL<8gbx?>|PJ_D>-dGXbS|-M0m~mxt-P_Oy&5OgmBJGNqx6RIySrGcCB5F}Me7-`th-%A5^9sJ-7FICYKCf(nY@ZSXP&Y@5m0CwMQI~jK4ov}1g)Ssq1GbzpTE!KS6EZ<-vZ|IuL%h7Q*$=k&2inSSa(;8_d2qEv+<Np3yT>~H&In=!R-uv!1m0p1#=yYye%|0JLkS?7QOJ-Ej(^f&J)n2aQ5>R&`>v7+red&5+PBf3u1cbo;^9ApOgg&aDp7;1_eZ1g`Mt@~?@jki#b{t@eB~PF(yPamnEx!?sI4Ww%DMEQhoP7{IKV@@r3!A1wy>!&oIx8<r#^7ZEQ|z~;Sp1w3>|;2xlw*%QvjfR%3;kentC0ep2bh2mcA`*qmV{zWlgoq_-c)N|0^3Ds5r%@f3;Jn2weZrk~0}3gQM^>uYqx8EU5UyBP24X?oyzieM~hS=MO~9L;rvRHbax%5Nu%{HT3va#CzNmKDhwTQa#xC$L)k1JKFGD+)Fe$2?UD?B{EY*KF<l^6o(jMt!f69ywnlvPFQY|-F5B(K*0pSk%L0VCR|dDo*7hkc&3kb-UK_#{)vY}L(U_fLSXv`)kJI@kIOcKzT`Dk#&Fm^64m6+{%QM06CbH?OXa;@+XMcZ*nb*(aD+Zo_Z%QH(s3`Ig?-UAa+ZLc<r|Q>vggBb4Vd5V03ypN<Ny~dF4)t&+05DY*xClwV;k=VpXe0QQj0DDj`}n$$g5&i9O8^z5f(<Q|FT<2d&zdBWoIh7TOmW`g{6iEG*j_T$H46r_|LrZ9L-o^bQGcFG1OwXXw_l>Yn{A>?L(dX2T6GUGrZ?Rafg}ab7~O`Cup4!{sqs6@89@8Hh1l3ok&<1?67)E@(f!LihyMPnnJ-&trute(T#^4ohBm-d1y6qK0`Q-Jc-mu%5mh-mLA=tc*85-n>83s#dEu3`8I%5TLiOcL>PSDbRIG1=T@vj$z8oy;)3er^#LUcM%vUIY?XY;DsvG%bx#Q^Q@oSD+X%ms#bjAWc5yX5>$4Zz5?@H=S`e_IWM>5dne0>-@DixdSzXhpr?<NVDTr5$odoJ<g<ep{a$((POhEo{q9q0PJ8Bj<0gYSjU(Nhjup}dFP7fINkn~z_M3=*U250t*q)H7I{%QD7zVO$6l`|0QGY=&s6v&M;AB!_InGpbb>8Z;Qq`H?0$8lJP*|KXl0b$4hK&cW^N((0i^6Wgr?~*;p8_>e8^PF;N1>!5V?0QoMUI2SUZ|qXRWts<7hAqETmLFE-aQSrtE2$wR=P(kU6NgOa>dSVD$GA^7Dood=;=E7))MpaT4U}qy@1FfEcDGx?rHw7_mC3P<hAD`kK>@@mznx1e0EQdGf*TNCif1#KP$q6e=m+}|DY0ZPO_ZiKR(LI|k3`a^$ycBQ!L76|a>9#~h*2v<jL6;UAqBI@T0(GWWVl{ygIb|0mxGhpwU>rT(9EAf4dUa%mBKx++4b|zS}6UTQ_bkkXCr;2@ExN7!yfh4b-c3A0tOpFTJClX?5xU6<6-LG?AGdC-NPM)!Dnf+*W5lhT;}V?dnetOo*H)CZ7ALgqA0Kx3&&l5j*D!SYuHBK$OkX<c9VKt!e?jI(*Lv&^UI!~kt1_C<`0gUQOY1g_FXBDmbheSMbPkf?HF{zkv9$AArMc}$`49grC#xvxA&{5zYw^P)+(e{vOKS%4GrTyK9;o+#tp>j!i#8J;b1JUa0RxcR(C@Hb+V!<6&&uQ2K>WyqN?amz2E|lV{4*9;^8us^ATD7iHqz*y)9bV1(H?V&^3frMB5%Wga}l^7T}P2{0{_B6XHv<kgt?rFv8?&tXFa-<~k|OKd|+RRvx=QLRGg=SJ&={OaF=nTKgV|#7hx@OD608<pAnRh(@o8KDKYR-ZiAi0Cy6k8X7?2^$iFy_qqnEI@pF{D{95p>r@kKAHb9VP^>_ETSA~$w^VT-jw*eFrxOZOD)41minMz`6V2g?Q%k@!R)?7-s83pRP>bAsk^Rzp;I!_@YIP1_rh_9~sJ<ktz~&o(h+`gg1d%qX)iE=EbK!zvskG>*_(%roz~n_8tgC9USWGz?cA7m<y__`*id<qZ{!_9&p@*^<Ku}go1~T|6a$yqLO_+j_wK64)*kik!H#Geb@6S-Dm;e(|O`&MG`6O+o8j#%v?M`qPTAS1XE!f)_VWjaXnRY$Aa+=O*;gF&L^WSquEF;-j@93icpb_i|j1OFHsCI$ignv8<Ibts;29GJdf`Gy~1!xhuksP4aUf4G03-ZsB+&7ORG%~8}-`-$~W7%)L|67+B*04hS>q<@acocaQyW($NMW-^j5NtsQhjs^8MKwbutiic}6q0a(;&{Rs{nZyQwyi@C784FWM=A!Xf0zJ775d{Sr=z=Smw$uTCTwYoZmTf-;1bOOCo(CC9}jfN80L|93C$yu$Blp<jP+*!{f5`QDIeGJ(FBqGR%EFXn2z}v3H)GiFyLZyEe2>0ikwF#vXom7YJmmp=c1teyJ0Zrr=hzyZqDz!Ay+7?0ZzLR47wf=IAf5tQxh=U0bCq@-u+AdTZy#y+zSkvk`sI%i-2YiiL|X4LKS@JELNCc?cE^)??L23Fs$fD*`J&ng}c_97kUAmMevV?dlUqM*P^>pS57kOZ4y$4YdPlXHJGhFU<d~f*0Nm1CZ@Nx)$wo4=c2?Ye$kgP=RWm&Gw&&zA$e2rl+C2fFs^~7iPXzpM);bk(gmP~8nA#%gjeND53{N=X4CXL!jK_v%nF+ld@6P#;jS&|*z>c(w11YX#U`2)W|Bv!VJ`(w`727`Yp<}&R)=kY!q$AUcE~?rr72W2`$8<%o@g~9>0{pQhIBu8UyK&HRXKpVNak56REZf$0oV*=7Z5hWA0RXxkcworgnAXGDAzTMnI9AGDaDb~STv!(DYVhJm!ckXp@8%o-tfLPPKink;Zx%296%+4ib(r=jb~eYi9Xve{K}F(a;z{+7&B)>9<(`~VXB@?TNRU{CrV-@#%7r-u2kv);tl<?nYgo#6H6?kc2bXc{YhPQKv`cnu8gMw)!juk_uvBgDMG{6je^R#=B;=D9^=F9?x@G#HfRppou%qd*N>XzpWz>FilF%syQ?f-cK=ib{ob3^>fbFnuYB@cC5wZn#jI<mmk2dql>C%wEO3@dCHTD@f10c{z5s>-ffoRaWcuY=y~`NH^i__5IiWri2Ql)f*3J6CF0H8rJMA6wulqei7czyyL(D)=BFgDRO>tJ4S6V~aug2Ju7-!z8dOt0`gOke+tfA(~aRcUf+`exhIS2*Mb?8ID&Ii}9ho_z%x;zBwLk5W_M>WQmu;M?rOR{(`1cgEqr8W|pQE#vT_j|gj+4F^>l@Sj&fP`5vbvJZMcv*UE*`<ANm#d;}WvA?X(BWv#iPuhAh#<DLUGxSJpBk_X%?&Ks<Zn`n9vSo#upuPEujP4bJEq{2m?ZETq~fI1inShFqpIsh@h}h?)ZDXNK`HkTF~buF%&poN6~6AuzH>~jbDjcNV2jq%lwUwc&X_uqiYdt)I)V^lM8lMPINeX^$J&!@M}eX8=49g-LXr8&C0jVCFl~%q$!l0r`|*YWE#6^q)hq=gb#w-B;rUa?1k<qmGkY?Vt(MO#ZaywrclwPorO92z{a++6!56pjmXgCF%!n{lnBlwivdWnC8bp<DnDD#;<nP(6rFKLoK(bHDQ1keLw5$hFbOI7d;1Sky4m(wysgYnB8M$O?hs)jt)g<l>$T(%>2)*o6xoq);U93M4beQQ`3cBJ|rps$@Ru88ZurEAq2V+PHvh6cu>n2MS_~xU(p~cHhTI4C-;SXD3sd3#ww+^9Q!mYiqeV^DL-#^}tHG5mjy)~Zv@jUq~LKkdFM70tcD-Cj>fi`_hSho8P5dqO~gBVd8x-<X*SOB>Y+3#8qG8gbsK*{%y-AcgX2w-ui6Cao|Rz~jd7y}G>PN&JG5vPW&#6g1yB)iqRXaIhS2BCC9@JYXoFBTIOm43MB%ik0%MYm_~s}|-icbklKPad|xr?{va9s%+kK|Di%%&;|V;DHER*oY&Ff{ff-<ZIv)*fxT54vp5EGr>$yJVPc)pAP??LF58(Z}~iKITHM5M_;H-SdZ?Ka`z}wv(BHtj65`ovx$2lZqn9uvMo_LDrnNaNkGw?u-8LREoc4zc=GVmUXH8@m`{2hG`2nm&G_kDA?ompQX$1Rt1;4-r<Z=rQDqNzb0GF|^UPiE49JCPId<H{=tMA<z6{=N2tP2D@$a4PHdc``=l|I7Sastob|7vo>6P*P@HC<0vWrC2!pYs5BHr=9sSxv2X5Zn$TrvcT51}wZ;7W+N4VY^Krh-xt7@+|njLqd|Wt&x@3j7ax8$#(f#iV@xOTvrHhdS+tv4c8ycX#iUeA!8;>9Z-s7-RIvhXeHj`vUX=7ly>e^U}>29~a(?36rooty9#B$$XW?LZ+aQa#mm#KtyPVfGt7<A>!K&K0fHM5zcS#{cEGMs!6@S8n%_WYBVfr31OY1F#ZKa0zLX;{TvF3$CflE|G6d02Yun25q$2UySmaIKl(VFN(HvROP?@S3%;oI1IT`K5b_OYt(BLMc=@I~NZ;{<>y+nD_^9-LmHlD|X8pG@OWBt~hmtK8>Xye5*Jt`mzMsg`?a6RBUoC_b=&XgVI^U-hQ`zUIa31lNA7%6DZ-Qbkm&--MDCeHZ&ry%Z(_LBh;m(1OVOjPptQHEj6jN1;nkz>_iqB9s3emLGUT~z#B}zDlA_1k2D3saR`Ra!uud#P{uLyMqMq;F4vDt7UM56<w-22*zBpH(TtsPDHyasCM^Wo6f3^f==S|1)1K$u_<hVam!ff*=(06~KU*n${cOZaGvPQng7*YdfB@BNHUrMrY=qz+w-^GQc1l+c|{$sg&*_XiX#XaM1SD&v&x^Qpr)<I|tcP3q!D*ze+Wkh+)spg;JN{=X?9?fAYYl}}Rn?#0*CUyRb<Ih2z=mr*1NSJaKAkXcx2lm9l^jJjY|$~NmPr)nrnXq}2_ofdV)Y?vJsEMN$d$U_v#$U;#{KXqgB0M?+%=3~S~9(<B#?b@+;hDDQM4j37OHmyRnnGBl>%~|#N)aIsK1eXMK_c1Q@7B}JDV&RZ%IAQds5B6;DSbB6#BjSKbC<{{3T1in0tAkpqsu@j%nI~j{0t^BJW&pthe&7KUK#Y)I&G0jH{|X#vJa7O)D5GR3(=<&yO&YaD58(*dHBcSqy7e<5ZB%#ZvLP+?{%G3y9-RP%2^*?_0qRB+qFkd|DNuQ0pPbP>Y?Q_f%8oOuEC3{`0T~v%K`AAA&WSg!bx(4?d4VY9WA<*ygqr|!bxT1m9Qp<Ea4W}qc;mVg`{e*vLV9WnAAINFr_8$m#sU*&=WBRL9ej=P0+09>3$fBs&BtIZoXvt$IaK3VNL7cj2`v>-YeZ!-)1@+iATBZx5S8PZ03FX663feAW$JY?NUGZ)IKpNPgV3<nC=^bGo4R3eNw-vJy~5F7t!z9*M75HriX{)G$w2`}5zyEDgYQ8DRYKcuaVRdz`GP3-q2uZo<6~4S-#S9pT2y{LI1p`I_$Y2DD|QK5PoV{6VF4+;eA~^~a-&Z`6_yOm@o5VSe!V{>zrKQSx~_I9QIwFv__FrmPkXyytk5;5&J{}aAO=;LMb!+}Y<#l$-0{^UqU+~^{VP;OQ_<8<h4*3!<OA0Mp3Kw3bnb_}mh^4H7k#76QHc2ixkgC*vlm!{W_F-JGi}FT3T`Ppe`v5{P<Gud`e&c=-Gor~O7&tR{4?2_Vz)Sue&w}`d9!^lvAB;fTwq|rg^&jGhnqSe>_{z!wPN<4bWyQ>Xr}dc<5SdIU8}@%P7c9$i=lfA->+HIs|8`xkeD86Bcpu_Zpr@=7VOw<p01MMnq4}q34t~emUCsP?PPed2<ET^bTy-@XPvb0S?px9EKtXS#p|4RdUq`RP99U(r?#0sSdoF9nH=oYvA_|pX8mG*Od|He%lr>ED%&ZO)@2aQ;_0Y`R+ZogXHTb%qYdW?XJcWW+9uy7=8M{*i!>9Pi-^cWWI<(1;(#_)f&$5iVAft)eLRWR7%~h5f~X8F3++aTF_eBdr)y=DKkmwl{qggg&B8`G<J=^7KiOiLpw!R(m@7xUGOyNbRdj~OC41=D<>$qKEma04M72$#kJMII*o(3jP6z#}9Ri{&Sdjz>mT&<A1aYxg`8E=pX|j+kGG2BQ{>i3~o1f2wi~>byoa-G|MkBywu~cfUSl~2Ew6DxQ2YIf`g>jKsewXyD$m;0kC3>)8$cJ=6yzdwF*RJ^Pr}a*~qff7%3ZBrDXt$tqPcGFCp^g>wUdHo}`xJKw_ACTvG8>*+FJ$V)O0>>`EKfyU7xq*Ea6+D>Y5e#eoK55V*-s&a&WTAPv0-D7*)oE?$b-$vCL18`o67gFIr~wGyMs^Jkl7TIPr~@}XNw(i@ExQQ3=*aMr!%(4ZV*Z!&qYY*N2ecOWX5(UX?PTKps{1i_xRv^_rCob9-A}*c`d;jzNhl%Qwel{5$f8EF1okt?)DJ2i9sSZAuWM4M&Qeq?$L;x5`zyR^!P1Cu-V_O-?wx$MhI+xP>Q+BhOZm28JYd`P53Y3y7_Z(zSkayu=<(LUAwOsW3E9O7y=zOTYcE|qLINc$mJ`6dH@bdb=v)@FPFZ74fBSXqm2U#PadfyuF}R%*i!1<rRt{cbF-tK-1MTXy(C3N?`o;$Xu%;$w|F_lyYOE&cfBSlrYJkCg@37BEt8G}>E(ko4%*zYm!>^5RdV1feg*|L2^-9U+9se(rCX_L`9)n7bGeq%sa}(ystF|t5+~}lD97a=D&kWc0|gQHySS*VeXkWXsq9z&c<1dGL2*@HjiA_QP55=qXewsSz@9!$6Sh#y6}%Oe$}}xCH3U3%Hxql@h-$G=_-^Fd#h=HA;q&2LZtg@#Sb(t8S@(U_#%jl2n+N7yW00+Zx(=i$0nV^~72xrzv=Vr!X#u_UDeRPeQQ`%}=BBY<wWt<5@iadh00lTea<s}<AmA=>@ZkFVvZy%Zt?)F3Dz)PP?pUa-l{Ks*XA=xO5*pXeNl_dxQz+Lb;;1FZl&74NGNgzUwKi!r8s_OQQ^&%@Ji+;~eN{;Wkm^+_TnS*I!KoqEPy`75Y@T50Y>-C#SW*#biy&3SyBVr#NZpfB#mG?ooAC=(H?H8iyLL{CVv2<+ct2v;Yc&|h^N5lv^Kue&<RDTZZOUNc<s!JXtZN1nJL{@NxugrKCl$&;U0#7Gw0TFi4o3A*#aN3=Vl|=zL8dvwR+skUQ3Mg3)Bw32yg`ca;Nc;VXlM^C^`SU{AIz&9iF*tP4@|IDa)|Cf4mvY@)A{yKHTt~Xb$N5&Wx|?`fpUCn$`O<U%CoPVg9q%!!r^c-8Hx&r^WJ3Y6x~nZ?;Sb=+{D1w{AG*Z(nI?$Y9xR|3+UKyz9qx*oO=_8`C%PZ(Z;|8H{mdvCeueQ%W0|Ltv0K^_g|&Q@MDY>v5Ja{>T(TMHPpKduwM-I;TWb&ybFK9Vt7am*py&PscTu*LKfA6feAjdUF_Stf%o6JEXy*f0<oypRdr*l46b(nyPM_Sm6Y*CTNPJDTdU}_5NsZ1rz#@nYQ=`D31y?M`0XJDrbF%3q_H`gUln-MD!l1ul<%qS$8fQjI(1LA+iorNYodx&wM#*Yd8-R6sxGXhFs^DZ3luRPPgR#!8Q-3@8Oz%CE?--Ul2&!`L|avVMW^(eMwPJ!P*GL{FU!IBj+R_~s+QSnt9AL*Tol*1aW9FXve0W^R@Nt@aTbH%Rx!G}+ONy9=Hq&G*IgYejr6$oT^lu;$L<Adw`r&=qh>M=gwIC2ydMf4)oR;gQb81FaBoQa8<s_ZIGnb?0R;kM!2x5zVZs=+_jedyBcW{WvAIw9_f{Vw5pX6QD{o*u5ooYpHt#D5+!c1Zf9)?G7<WpqqDx&;obTX#cRKZhsuI-bb>m};?v{cSdXuDOmo}0jNy@V5Ql;9EfF%;igdcsj)mOZ&;kx!tD=4quYtBz3VFWD;u7$JfYV}AE)k&K$`$STu_YG94dN9<tm)gmN2^^5ReX@zp!kPH=25!ohHRDW3R3<~!sAH7cL=*uvrA?Y6ySdgH@!3QYG{@mA*f?|`Xb&t8nFfiZN-|M_d_BQHg6}g)iy}*d2OA5Mh6se0qp24Z(pvjf!$X&?O3<hbTez}VqE=aU>+-lf)CVe~MBbo3E)<2WO2w}_o8_qG{$+c0{gSCNHlu=t3QP?-`e4WY*iJs@=ImJDZ`YK%=puyfE_omOr)0K6=nq2Nbp2+-L%vZ6eY7L<_4{;BKS~0x$E;-dsi^?~0005AKmZ&Z97zP?XfzguX&wpU2VVT~U>K8;2k*{9ATGhaeR7V5naA__nbc$5%!~A5o6>`Gm26J8gYIL(SYRplrd($lOEa&@w88Ub<Agk+dYd<$Dh#F@{Ci^jL^mZZ-`n>YSHZTWqZ791LpOro<wE^UY7lu-d<|6I%yVZ<&n!{mq!B|aHDWd--6%B)EoFx&<#{1}df4CpS}CHv85(F+p#f<uiNf5?yZ|SDkYYaXjNF6HiC~|C#Vcg2g*Y>c6e@ATI9h_=C8!(lfKJ|F6$4L!&`l5ScQ0AZUhGUq{UGoEi3dcAvtsvd=)lyGDcBz`v71id1iPtiY&L*HThmxVa5~?xlz~06=IkBnfAK@nQ(iP<5G9$K2oVcfw-hgL>|Kn3qL0O_&pwcIaQ8b3>Lo+O+z^oV-YjBas#ZO$(eDr)I1Fd}Pk}`%t`=umfqGItAQUN>W3Ata0%Dg~X?X5g1U;yZim4ci)Yenca6k#eMre0^MnBFI^K4T8C|&d?e+s3ODdGDbeuP8wJ<*>0pPk4SG>~RTM=`ej1%;cd(5pIGjP6Vn;gN9{IK>ue5YT^nE5(+bycS95+msX25tH%4#P@yOWSKg<a3<P}JeYTS(q>}SUmBypp_qL^KGy@^BedL}MIFeB-TZgp3J-HCuiSpfk9Rtt6X~X&YA=Hh6N_T4awV>qb<9sOV>0p>pd3epd?$k@3f@(1+){>Ekzh!EWDK#IQCqg!gPoV=4f<&>PNr!ghTdc-MWAA#p$hB%*N~>7P3hMeAx9Toczb<`w&D{D60nBovY%oG|FX?+hK|A5R*C@y+wa%aMg)%0E|w>r89A33^69+|em$pR4}EeYolQM>sA4SrRMj%rq2-1I@69HVgbE`RUnv(TIy1+tPozxKOM4hzh@-NJ<GDu{+~3NkPB*UC_cG%>03ol@Fw2t68<fL?aa9+O{ZD=@yk5P%rtR!^tEqkZ^@0x!j5VuU%)a89{YHT47YP5ZQ?!TT6TQOp`GY?F4L)21zKik#IDlZtQAC`g_dqbJUQOUSpzNIf2b(~rf@jeK6T~B26OdScKZ>YrKO#<)<EF<a+Mdi*K6@;xz^bm`CWB1>%$MZfo4=swDhrA*^wqFOTg%Mj>RJo-yfVgl1yyUdIoq11o3Fyx(EP@lA(4^+&>Q&Xl1*-*%4P`)27!fMIN7hdZ7`fBU-cpa)mQ!ZjWKB*YGziDw9yAD1H)$SMRY0j1=9{F<ejpH0B05z#?#dJT!J<c=KA5od}<9DY-x%7&)1>$7n!C;zjutRl@PYkt(~Mm!Th8EhwSbNI>+CQ{?LX~%KMg$ezJ`T4LdzFi+{g%pg`1vFp?|uPrs&Y&Fy3v<`?fy8SAlUI8Ix}(8jvvr>nMs(&=hSTcxNY#rH9mqi{S)nid-}-CvE0QW5{b?lX${xuK!$k@N34Dw&l21sDaX;-hl9@isx*F|#7KGMhNrk244uELXxP7jPVBypq0RKuN7b@ecQ49x3KHRm1<W92A5Q3XWURtt?d)gxZ~BT`u@O_KyUR<4MNkUGXK2Ga#%B-cqB7agfr6?3aPTP<=t(D(MwI9FTTM7?a_H51!ZGY^~v+n|522z0(ljAArZYsP?~l3+1~%Eo1&Tqc}is+u#a!OK+%`R{<*?%8+fANY?KR@;U+WoUAUi-k$^L>ydtRqjrQ&F`5YXBcD4Id9`f3r#7BDbb$u&X;789QHTF1WOmU5^;KJ~Un<)%z>r6|n!ej|=U-O|VkyVUn?x9@CKQ#@3?sTn>9m+J+$j*7v7Pe;H1A1C;yBP$$Wg))&bfnt9`^vJN{`s^>;bn0zzMJQE1Hz_Y@<3)^M9_st^Yf%L;g8=DrV^BCc~F?&0VVd<yU*?E9f5vxY6e;@RqeTaRGX?ovw^+vU;<vXA$;ZQU@t`G!COwhApnKeS*~;?!Vt0?7Afnm=ft(-4a$KLcu~oC2xS~z{pH6hh>r|)iUF{wFH9Tci!SYAidDY3-#8xO(=;;HA_zF;dE;-^h*kELA{VrYq9at(dTAjnK;qm;kM1Ayy2^o5&6*?w_CtS?pGgd%FB0kWyM1yVj=~!M{)+U2u>S+>eU7$kRjre+U<_FD_SvI@PF`bvnMJe9^13hLrRrKRtgWCFox3($k(}k5RryxEBh3<7wZp!Wumzxmrbl&3B?2Yy4#KhSOni3rv+edz0hayPMJY3+IiaCk`72vRmyP4=ROweQj7W0u;}s~uYe_cJ1gjiDMXkm1s8<~Ou_cAt>w%br9p#G(gs7^ji8cJKI_X+MP?hNj}b&EeET-#$52@=p|%bFFIr4Q^-!~vUoVkg+qRX>x~`n93M*<73^HaamI9Yi=Fs{ACAD7+SxcXwGs=~I68+d9$WrB~6|+Kx!r0qSp;~p=0Yy_3%oq?F&W=k8G~E_U%4O}+Yo^9}xdO0E#0@3S0Vk0*CAW$RSuCF9`j-oFj9-X9B=T#031~1mj@B=w85blqkk)h3n?iKeE;)B?*1Mb45NT*gtE_esvf;qV8F@LAMY&$GgK4i2)b8x6;q2LePP^q^Oj?aB!CPy^;H~Rh423d5J{$6Q#`7@|XLu$|1P>j8kF5I~H_^BzT0iH0DH2!`;?D@G9@|!d`~q=W;UH|BT1Tf;R4bPa_x&Y76(mW#HR^>l(Med@WAHy@w9AV@v_Mu!q>f;)gqcI-NZ8&vb7qrvpK_C4Va8J08DJ54n~pl6%Qks;C>r(9Fnx%cFP{XsXrz}XJXEVl(`$fjIAT3#BPdFV6-{(Vw(*wG@{+gt&}7~Ib^W3UcO1%8d~v+}!Sej}j&)ciKhhUF2N#5J2ag5$h?pV-uEgySv>E)RQ}@oC>bFT$0!5&ZhR+;-MDQU(>(YswqPx^kD*mBcg(`~+W_#O3NF`PCEVu%=R8;5{RzZRXMbdSo#k|&_JWp-GrK0T;8N8sSAuBUT@ak7Q(!d86jBu<@PRiAu3&Tq$k<&nEYT+;{J=rXES9dEN*;fNbyRLg1*(CUCFaMx}!6pJXCfWVwLKw!Z*R*sm0<<}FY?;?YZ&hVJA$F>$ms)ygV*Huu=*lK(vhxhIzONgH`v9x<wcMpURxcg<M_Dhz##V?+0ivaoBcG{w2p}sHJG1od%vWEWQ9W?DU`-)8`skR90dfB>)``>P%2Oa7cJgvc{tCfLHLbzI0KVx3s_K+u9C@|qV(>TJIFAizeF@~s$!sS4LG$MbT?$Q$*E{0Gfj-3!9-(R}YeoTfF`o+``ANl+nq;f^!aB~_z*&e_KI0--EA8BNTn`e&Pq5$qO^GuA(%VEzIyjKHVR7=wYwno^mUsp8uZi(10(@}wV03r`2Gh1SbC&s#qUG&huozLpwGN36XM@x5B#q9YkLThy$^z%g2r46pZRt6gicaV2oS<6ehBaD!rsJ#|R8e^W4)bC6)jftqyz<IlNcm0@LrwA62`IM@Acx2sVvy$roMTw!6<he;m<bs3OqlV2L2+-gPXlkT)m5U>lXDlB3<1vQ5^XK(Q8X5__qLcv;+1W2ez)#vW4`d?p3M;om_flP8)`H;GWLTx)1v|YLH1tHBR~WugFVSBuCa|t_q^tfQR{dJl~KpI6@w(Jy~Z7S`JVNTZelo-VY??{QI?4)G?>vfDFFCZ+QxvrUD=!so_<R4>^OnTCJm3NP5P=g>eEWt1o((?C2(#8&Ku)BQc=Ua?pq#0ik8+p!?#TD-8wN$z#Bs_Sk>l+LTF~F^3=Ib(UupR`zHoYpL9A-fjWl9fM7v`qaSwJRWf$xpLD(NsWuuJAYUT)CPzWNLB#*Qk0LnI(KL#uX(hSd${eW2B<o2BEF99Ya3<6dnrht^df);&R|{NHdYE?z)Y@q1AjSvz#ys1>$*=;l%b3f=`Bvu9gzZ_=3(Yh^Y0&MfM9*5>iGPWzaf!_`O!z|C93PHBN;RS76pE+?iG@})M}`10@ogdrIN#gWtyFq|j;Vo|5IngT^1Sp329j2MV2GeZvdggU43Z;HNGgtR(3S=mYWgW~AXe|JTGi>?A-hLi?0(%Y`!_o)<`nI8fqACAN4rV%nx7|kSh&OMIW=@CVyF>_s#q)2$sX?VgvvYXu86eG09O?n)b<~<QE-ef@OP2{ma?pD9B+5hpWQtF<F@IAO`asANrjf_U6wWvjcPe-ERMB2&@w-z3UFBMYGvF}MkWzr)sq~q6b*f!N7oo=wgpKjH-!TQ882|P#A1YD_v<QU=MlU)5&_Ak5u+V=?ZoBIWUC0s*^LnztW!Ql;xy|5^@E7GrHP$r99AhT8OTWSSEJd<Nu<NHIp@3)1C-2p+2!^!Hs|!~`4vX|l%AMTrdaJ{xvr$VnVGJ!)?^Uzi*64xd%wd}j&B>z@T+96I4D%en~8n8)xE*36URQQ>3vA-bM6+$6qHv{Jh1nV0pA^Ydp^-^gx-!i=+0yS410#)?1-po@T?+2yifv9an=}QxcLN9c;EX89~7XV7GmkMqRMEhX6OG~M|EF_xBw8gQ_1Ye>$+I-c@T2acgkOjQ6wPm>#Y;#6*eB3EJdPVQ849)-=uJ3rL3eE)^a8bc{6Paz3htTd#ZAu8A~C~09$s-3$#@M!}1WR#O;1yS$2??UWg#pA-@d_l_z4mb4^Q-?sKL+b2?&?hdQ6J%EjknPC11R{=x;H_C~gNNE<}d@SDeIkx-hGqEPr*(dsZQ?H7_d=1%y?#Y*LJZGj9Z*#q?&>8p^$yNx7*)oURdPiks~)1l}59Y5zuQgw+72@fodSVOn(8u^xJw5be|VZFa{Dhsa%Cn*>!Y85kXO(4WNoDad|56pNx7r@5<G=o`%-*03ew1LME7Alw~u}b{SK_?9E{7!j*#|xqvwx&)8m~?e)s^pfzn+jytmied2<{~lFRL>$uVJMLI=fT&)%(QJ5!ur9%0BLxAIr5;*N3idP0Z5)Q_IzCOaVCEZ;X^EK2HquOvhM@jlNH#Yvhi>5aeVxjcpz?_wNWrMtyBz&MY=K656>ZJ8qIfaGO%)B&9kv)*O2EgSKcr`C`D3*GC@1Ulg+@vtVz$Ac?<K@PdTVJOllyAO<_DWt63@OI}okPv)u=w?_?Wy_t5JsZJXNwqsk(01Z@%?b)H9ldAMsYRP1C`wR+;DLJ1g8bG6~X*uB1Pxw211xs5LcuSETQFKM*hl`tsCS7tC03@?J_Vu3<LLcMgT^dXnggz#t}U!GuhAgWGN_3xkUSs3aNpeht><n|AB<n3-_u*GdhI?+Z|<%&5#LxvS9rHEdY;Yv{k*L<kiwNEfYyYodX^q43x=7?tYb1TkGJ@R%nbnTXNE+eLA^wMpz2;c@T;>!Yp`NO#H0$C#wu=wx?XY;qvCe#YtSlv_$mDLJ6(Fer6yaSDLVJyvaDLkfnbS$8HTQ2=l_h6s-s<5&KuO*qt90kOe$glCxHi@Wm<8Feqv}vM)i1k|4<>a!1u-Z#<wZ=;RShX)H)4qM0-xx~(5B%FJOu`@JjHr3*tH8PTUoIyXgkztEyqa}m8B7&hg%?6qP0xP25{zw8EX)fPRhhMmA1?!>YWp%m(3)|!r;#OGKbQ&=-%q?FpE6xRG(82S2ZzW}l@+V9L|$u#(+XO{yj{-FoXfuhN?f>Y9@6x=v!k_AvEJRHe-KKN!D+Q>MTPuKn4xyg9~8P*9TX_A(X@h%#S_`6C)-!(<snqPZ$Db+L*IBl0!#ROV76#)?5H_ns2OKNn&pfqHEgySD8z7kaRj*0xR$a4IBn$gW1e7$*Af|G4C$w4QQ&jD;;lV`sYG3z4D(Q{`s5+MJRrzjp0T`%s^ZXX^A{<|q?{>Uc+{rN5cCqJ>z`>lifolDTjCs5gjl~C*alhYL_Or73p!8&Q)#B`yM$7sO5INI61NHDd8Z%L)R|AS&kR=!|EMzsn|}~bwxf5FE$e#1yd)|2vOBK7yuQa;Pgu*UdM?8m`^2+<<n7<7;BFr1Z=e$^(!G51=~zB2fF4f83^alm*3)CBhp${(mKzRVU<Sf(A;7snXM^q~4yx9yN+MsQs0WH~3>z}Eont{}c?&~MYY>67Wk|%)7OB{VWh?7Y+EXyfg_ApNo(S2o{GCyEDl>`?(#P$C+-SZbd)jIQl7@>Cr-HE~42o6^J%yaeuYsfYm~+5qO@DTBVl6sBOD4AV;kh%#Q!3>&%K?L_OntCZQ;piG`q7}87+(@GO?-MW^|l|&+1nb_Xh4#o>5rk?tHQp^mEagqp;j=uKvz@p_iznFx=U(qZFXeO9+YD6satO^<z7^V{~dO2na`g`@*)lh#3~j!rd!BG7c6yAZusicLWB1Y$jB~`hFT2Cr8ge+gL5u>8w&d7Q3pk0?KUgYD25HhDgP9O5AHaO`~XP;98a7*DWsRmFWlYoon)tAtYo=|P+V$QVKCFGklX`m2hrs-{Un~3;*V7aGBdx36pu$<aH%vcdOET<hxsRsBjzy-+$9WdRhV>hm}B9{X=sTzHI^;)^F;ck5IXVGC^4z+Uqq{Uny=yzA<NxSG;zn6m_r>vNhvH&ck-}Cn}zxp+B+x&rK9Mp%U^lCmMJ%u_-hGRy{1+QonI!>*i}$rhzu>JcqS))N>=uT-(95+WZ6a~Oezcgjx;h%L&1j`uLPs^5+2Dq6^wvYCbkih2|!`O-;-eU;j-(SN}px&Q749KDNk9nI;99}H!Z4E+}R?2hG$fp6N~Jl(>x*;+bES#`|NJ4NK|P}*V1zGLJ<AJGM88AHHJnuc?k_)xPcYLG|Bgs*B9YNOk#Z=YzSJvuTK<|$lVmLinaE2>FZ+I%>zR_L%>kiIZgAY{016@&I}`L{DJlkDoz~**Yb;HOVOP)+$(+Z)sm8N-<gs3Fm?lh)y#v{Mugb4M*|C%dVdFSmhkuy)L&b}0##<hELml`29YG-B0#4LuVT%wSiv=uA#uHrp&Dn2f1A_~zO=G)p^ZLKPYdXgMSj%H&Hu&3z7@0I>WD|xJ9hlG(^7DchsNPWDq0v#4Xeg>-A8Q+1X(`#q;12V4N)`d`gT(H7iYo}FG`2-p{6yPFhWh6AX9R)IrT#^ZzTg|r;#jp866VK7>NjCsH8N5AUd9*;o>4#|K{8v0uL?5Mv*0y5)UFs1b+RoZ&eTIS23JnE#qL=#&htE2BIvd`NV-(JITc~Xa{9lPi0b8?r;R;FeCw3z3ser*UO}eD~y9JIlCz#qpYGm6WI1^>Njiww-MCaoA7JS-17XVfLqEN<}KV{>g`DwXF4Lx`edKYIm{r{W*lQP=>YrJ*I-Bj1MSi|<1+tFnTqJnL(>G#=D-K~=6(iFV7Jeey$!ab;ICDsVNB#!lo%vg$|K`*3~{f|#@~0|j#-#M31o%3#s(S=b9{*bKFdyWOL>A=RdnNGDer~YRDRE?$6^WJU)>>zW3ZWXj^!Q}NNtUo(tnIm(f=*|m6oj|O{9n#;^0(ZF!h2&X^DR0w6p!_eE3(I{C0x4i{Cc$hiqriWyx7H9ODo_39_AM7d3U`Eva1?BfvZ?jZAX82^Sl9_@OHfc25^ty&8Uq7)Pqn0u{zOH`Yd5ly#-{@l1?Qq?Y2!2o5fJ4a)a~_e|H832K3?X&mG}L{TSbn0G|r)00aef*xl?;(QvXBr9u}gh{F?BbX5a1QX(GqoS?MEDQ-;Np7UO3F6Yhzqa##TUbKz>FJTwg<Yv*v(r)06lw;FE1*o7fFO){u;88x3n3p!L3#CqR|e~*qdxU1O3crOQ)eU-Nk7@V{Pjx%7&HnMtaickIF7B|)y*{K%%6Fhiqt@u9)18v3C1@KgvxmDNkx^JX@rldf?XPJ!)xnYKeiR+@b>10l0?8Fqn+EZk=hD*TW@qVXs_8nxTY&E1f8-xM}m*{_G{G%eT$3{?lOKILP#y4bc-P8-l!&^;y8Wq`&3;C#uIW*gR;tYK=KU2(;*^-+MK7L`NW*INPpqztf!N)AoxiOZ-L-rh~v)m)$~;;NuV)RN!WZW;Yfwk%!MZXodaL03VBUYYH>b&caThbxHE1Lx(Ke7f?Ah8Eu9=eyVcBi0_>~87(~WAL<1i${+@3^1V2P8!wTGxf1=TcU$Xxa*ET@ylzOhJOhMI1DI1sUtfLTRAjCuE@c-K7Rn6Vd3ZAIe(J?croS*@Y2(UY;<ECATsi|+-nHeq*^KpA}zmn>5!!XFr$uqK(i}`wvj#|y0IJqC2)B{xfjc5){G1+xO?Ir^(kglZKC?h+g7*1mjO3+(Xnlu+dFhIr~W7W>s{$}gnKv6(>8(za2#=auU@vg}ahve6yFN-M!GVvB(UHpd5t+gVjDA4uWf{YBfWM^*U8@c#Tvm0a2Bc6LGta%ys9?yYJ)+>BF6d0lbxXCoAv-SsApu-#%8fsUIEwdZW;r_{Ra3*<sPN0VQ^3xy*zT*^^ZKg|6sGxs{KAezf#9Evfi=gvoeHJTbq>BHMu;o{TDI-{(s)b~F1Tzo^K!+tKK2UB)Vq!+LrZF!s5<o^8&w%Gxz;k9F2(N_#{lWsry4tKtcHJ%JN3<R~yl{yfj%6jR(B~)2nPx{ySRv5af}YfvhfEuv5_gUv?8v;*QKpJw7`Lqo^0jjFBC{5y*nD^NIKW3aAz_q&SrMg?^1^^8p9Zs|^u1i^a*p_fRscvA0U}Xoih`D!oHCBm$70wF!RzW<b2+$aHaMV#ZH|Xp>pW)ZMxY^O?`B<U-H6lm$rU<F8&U@N-gJ0fk~yjjo(-nqZzKJ!ZDI(IHJY&b3#mS4U;j;Lw9yRXRE-Y<`Yj%kKDJd`DSe|wOXkFh#&@<s1i*4QAX&2oIiH;D9?bMxBx=L3bpYHM<Z?JO$ci^8=aeeXujpH97HP*yh708a-l0D6fQ^cx{1I7c_d0>H3XDh#_u0el!D!oXahud8q1K$Y4|8qEK50SznQr)%zY+5UgYDDepmzkc<}*(Noe|>api@0n$yI&ORSUZIytEV2_LQSipd8HQ9$@(onFs#x#ghI$qpSu(7Af&T?(x8dj3rOTz#CP%3rpX?sPtrNT}NLzy<W)j$AIcik#CN@y-N=3@2|}Ga@m(`jfF@<9r`FMVD-odBtvjQ)fKTk9T~#_<F%DSFF6$W-!6{4W)STrUmU=RLhgW=6fnx*ybWJY|AG@3%^%pXkk@<?!jkj`%vc~l1Le(w_r~a!`dtZ8>*C(&MpgwWU*Yxxw9%Fem)VKH1WQ^*wOIaA`mK8l!qmgq501YuelFGn7<wPrMDQOABM7O3Wh{WD)3=|OMIy2qLLmCIc&iN%kb6=;Qp?0qQcAx3{wL@O+<IH#Mg#b6X+;IT(j%2H<JO6Tehljh))Kq~vjP}5vKOr~PfpsU8jhG9xu}A}br4CNrr9_By&_+^n$wzxduql`<*n)%+pv)sKx!A)yz(2v8(|O)!Hr3|;@C5O{@%lqMB`_pbn0yo-2W)MkN%?N%OQ{j9EUFx0Lj(S-+cUy5G;mJCM|>UfAkwR%=CXR$Er#7@Z|eY-sKZR_%*R({C#1)H)?Eg*bLU}hm!u&ILJ#w9?gO%zG`g|JZIr_?@inJz8~%Np{**0JH+gxC4iW9<_Lq6LTjyCg7&lKqJ||y*U*c;3~1clHqpX^<!r{!nyxIDVG*{t51!zcMy=hUDA3I8U3WTXk`H}jmX^wX1dQ6&+)#D>;7ve};yzOp+;yI(q7UH$^rw8%<PrEJKo-oc-hK8?{q0?N=_oj?ivr*-sK_O(tc;xSja%F?Brn@h!4H#+kcCf^Nnag@s2Wf;#*6G}B8+1*4-$l~P3*=a!3}y27=3xoG?{$fV#IPOV%NORlawwZ*4?BIky0XkP>MS<ZYg=Cg^`43Y&iHT34G;c<@w^&u0y3}4l6SYmRq{?feDaO>%BP!D!@Xsb0&%JV5fk34UiBSP`!{6g#F`55wQMp7aO{~uXN5Rb(9^;M{gLU%x&?4{bnsa$E%2a80f(A<q@A%N&GX!Tp*;BGrpZz&Oi|IuKFYlrWW$wQ+#WE-NeZmE3=R}IwZ|@a4uL5)!&W5j@OVqaKnwA$6)tn*e{&G8k0?3Iwo>>r(%ZHo1~=gYPe99;69k=0Wrky?iA4{CYlQ1M8MSNF2i}<U_3gj<VHL^3TAkk$9<~MJMw~8)VNFzW5iumZ3dC-S^Z5iOvseCcc{c4hdl!jp>-G)peQe&=YRny5?LU1TNRZRsmCS`mEq;lG>u3U^~~!(CJBiGl(@!cR>^6<QkP(q1H9ck*2ygWsr84WuFvik1m*XTO7WByphM?qWGZ>oUDyu>6&E4LN+8JeCJf?*tOb|EN`||pX4X3AAT;}>JKeaJ9%|v=Jk+GEl?8&32f;yi{yYx2?#;j?r$<>|aR)iLJ_E;^a8xLLg$*=LX?X`~inVyC#{hc-a*Dbtx-Ml@+^Y2qmrIxWDp%c&ZWto-Yqg~h6k9k1%fR4on|TBWUOWIz+uBC}y`!Y9q<QZl-Yj)oTXDINp6X84zs|2TT#0TZ2|tQ&+bR893-Genhudjk;2QTm4e|}rvER3w)uegsDA&lpPm*;M=7{Tq+Z$Fm^!D8SNaPy+rn~|@<Q>kS=;ob1i(Z0wY`rrl_-K+w*v300g4@W^+4T3_I}YhTou`+#Iz`*nm^duV0AVGay?hq1PYb+r8Vx+6y1n7T5x_tuayW`}8g<mrd;aLDT_Q!4Zf431g@%s7=QgAXZ}hxQs1sB!lFk`Il>@MZ$2FSNiMYRS?Jy}U62Opb(v!r@CoW~wl6S>No|QbM>(k99?Xk$tOm%G$&B6_`z=g9a!x#q{qrrFOJDr55>)6Z!B~c*(wGi2*S%ytEiWI+*0a=f#15zu%(VgMEHCMs%5c$|Fx!96ioT(KB!^i>Q>!Wp1XZ~|pKKN!Xr*zpKr?qy<Bst2_IDIN!k6VB`k>MpPrnE}>|NY$5i|0m=nkTtD6iXC92wM~)u@I&zdLnsY+9(d>g81x)p`m)R=<}Kv{?18P78G|$;ZoC$2^`-i!v+sYHFYn4$CH|xfJ6NZMsf~7CqNQz&X(zORpcWce+#+%^rK2fDA+BuVbVYtp6G=DCGhOyP~R;50HgE4sCDe;*qMI5JV4-c;}M;Oo`JKIS=wWh4CnXhZCWCvM%Q`QB)+XhWi_&|afI=xGJIJOuEPX?l!zeN*F%{2OFEf%@`!SEh8Y_mgEvM2VaWBl$)5l63#9riM3Gy;*jN4nA;UZt^x)qKdIr}167Z1W3fM38Ijhs$BPauk<uki1=WIw+jM+#BMcxf)G+_q12G{vfQ%XDRrB4qctgV7j0{@P6b`^UG0K>EyyqnXZc5!i+)8X01e{e5v1hyHlIQ9qAPB3{m>w6=Da_}B7s+6rXaBC6@0@4z1q_tI^qYv+!q*_ys4V;X{q&vc|Q%fqRP&C%@OO9XE=niZR%(BpX!woZt2sQ0Z#DNVfqz+BRK(J4GJ^|_aIH9iCXYauc^4Lu!(4(i#FRkl4UYKIq=wJC^d}<XCC0H>ApF@?mBZiasfRbAaaZw{o0awH=S5dvf8b<<I1pNujUhoX1@~(C!uWMYQkke^7MUIE2dqO*~y72I6nJ5V&!@c{0C1+9!^|9#7#esnTgiPIM9(Hc5MB_gqdQEbKX%9*3-w(b8v7u92Hm_JWe&1jxrj+F*guv@dF^Gnmx;+wiLui>|h^10298Q*03#y77%6Ij_0sQ4}VBTvAL?j4ianq%f%qusS2X>85QhA=|3CH&;X1FM;JkhBMiF#+KXzq%O+zusb;vpT4lwehBBoOx>nDkP+B|iCk7c8Ic(OtFZ0NG!LS->#EO16J|)0?~lhXJSoZPYH61eR1Hx(i?(K!=?TZuzvNYMh9&wOx^SO$k_0Ti8EELX_SA2DpsrUo<I_9)mjX>WKvB1cZk70rFs6J-zv^$3<Is_uD<Ua#_uQy0H4f+!m>W`VA?vK~55L@`NNgg&O4%Xh~HvoWo6`At5I*v%abA=ostvY@cv=hoD3Zr+kR_FL^qUK&Fz+mVFnh3!ZSm3+q;SVuIq+yapM(AE#L*TPZ9I{lQs*2rCm_wbelkH?>0uH5!eTP*t9KE8?40UZeud1jTEsrwYTv&8IMhz7aG$nin=IZsJc)h&l*&#j`xO-UME{srq+yil>MECi5r2S?@+M`ldDbj{`|M{`0N^cn`rH-wcH;w>{j^YjYhvMoI`H&|pnYJY0)H`}x>unUd=qpN){wpB1^y;2GMj0B(c%=oesK;&fk>c%VNr1jm<!J7aL)CFTn%d@)x<A+1jdv058bm>^owqOmL*__k%HHhzMkjW0CtjVC5IjK!{FR3t;JCucugGb07<ha6M@b?RnC1IUQ4;+}M+D5^5M1pL#u?H=-S-%GHWm=lK0&1>=6J2$p>OJPDaiu@;FvWS3galcY7Cc@pLfJW`SaA(}mq~ag{D!h70{W?zUf4ZT}opyqb?Ji2zSzRXIotT?({L4ct!-cb+{5`PhtfCQ(W*eA(14;TME*NW3CFyd4=-3k8g}b@PeYkzI<>^1fRX+#;Ly@rI*TYI;+{h8LdAz(Eji;g&8j+JtLUr-D;6zCA-rX)l_i07WQXuv<lI2lhyz8C=1g9>`?gt{hN2?BLC{Z@AqJcTf67gl_3oq+70Eqs7cu?5nV`6hKsw0|?6OHT$O15}G^!}B^J6x42i!If*yleK>IXGkIz<zGx=jI@O@A2}lrHs%s=H*sXoAX<DHP8%my5LzR6ml(wRYUU@k6!6({+zQG3gG%f2@Qmq`m;JWvgwSEMtW<ucIkhO%%DY$Jbi<gz^ipo^rgkG3W?ey96v#mQ6I2v9gu;(t<_jim?XUqZ0j{cG+=*Ou-U76I<+&55M$5XBf!A3fTW@W2=6G02CQyP9|7m>QD}Hwru5$f@i?u7^dTHJauo;&Nj5zSl(oEyIUJ13G~@+16>o9_Z}-;76m6j^XL^Ykj7s3_C1zubswzXocB8H^|2dB5>u6xnGr+6?A|8S*6?>Z1wLn+AVy(i^vK=dji%dQ(onIMN=6pg6E0Bl)n=Ja4`0o)iuc?*SN8hGiy(O=G8oCM?eWL+(EQnc|z$#S$kq1HFwBMj;)TGLXen#9<tn7uQxzuX#7Vpv)OZSf0EDuIQDgRSN+NT$O%xWy(z~)&tlg;)pLk~bs+NbCOS#k|95r7xDnY9)X&d^TKmWu#r9$#jrV!1*Wz%=yyMmno0zY2=*Gwk>iClbAb6(n7r(bh(ZL)fhP&W_!(zl4>hxO^(6idahT=x1!x(`-$Z@bSoj$9$!q=$SJZwWkl*?^qwrNaFjtxQbXH9Sbh@SR;v`&HZRu?!IF8^D~I&2ZHFIE!SS|dF5;3OLg!Y|NRo(^9axg&?gGqSA`A!4m?oUU#S0Xcod;q+y*r%>w;js)5aGPQ;}BVJ59b15QI!0r!RtP1;kKvIvnxgqZHKrhavDVN+e%SXf2;Q(Sex^tcfO`PPA+-U7@}Q3?=Ffe62yJ`4eYC#p<3a0r%F@<rXLk-ZU}Y#ccbYtw#H*P;$2h2}}>WRxa*`l7E@n`|ft6V#t$;f+;q4SebkSdDfn>j8z7QPo6vIR@+EX+H?%!+z^)_C;7wALh+{X@HbmbZO&vpi>!oDF9<*&fW%251ytmAn(hPRRTcMlB1xMr-KjqFXn=a2r9Pl@dMUv4+~AvvM6y9*Y<yC7L?h8pY8yBDa!=Nlj;$^9<%~qktkm!EORJ69L||sOG9&U@@48Ev_f=~>18z?vGrR5qPu7agNJ6M)#yf{l6U=mrASuvD^HMwO{|2pMD`}>dvb~`=*VHt>D$Yh;)M3|2Fd41?eN$m*&+IK;$fnNZk=PW4mtCEHlU!?T$`wFudoJg%ziz5a!;X5y7Iij=g%|KSB0RFc$$HCV!6%p2kN38;Z5ED~U^2P=xRQq>CiP!5(%XU~`#f{6=mIPry>h4bI(5f_QKvraY-8!D`4sPW2Awr|$)$k)ntG{CKaH-y?h{6F=|h8x<4(`ezAcK1HX@iXP=dFBUCb+&oe?Iu9o+G}3J4(g`-g9U^EXNZm=`)A<eeW_`=_Zr+fLU}tZam2r>&;~lgQ{!2yYP*Q29O-j%)LY8SN6fX&#syHO*-oY?@qM?!jk)*Q$-F*5Od*0|4WgEw{n<Z~V-{>%${wYus|Sl)zzGR+b6aPghCm{t;+=T~P^j&OO#0eZ%1_`4uakmjv#znQxLD^%=Y`+aF1h=Aa?UEgm>3!pTXPKjk<EDN?xuu{WbMuE5A4049bqv~dDO>;!$&XJ%aIaGIuK_5k@nB`|#e^GnzcmRJDIu*Kin;_NXY^=lV5t3bCL*xrKzysWqT{}=fIfB(4XJ;V53Ct+5fiDhQFO<O80*iNj03x6I*%dOg`2;pYSpL32E$+SAq6J8PelKC260Gum%jpUR`2cqjimNUjyQZeEMy0QDH($ic)Mo{4?_Fn>}8uzR6D3$I|a>Ej$ty`9|{{(#cgwPwAm|#oa079u)Kw&x^dN>E8RZgTL_O5U_el=G4T_PLhM~8hEkoV&El#NLjaM6Skvw;K~Qn0#~$^uMzOz@l?7VOBToef;`VAcBGZQ{V82*KTT2exn;DUzwyZ3YJN&LTTllY(=*uS{KJ{e$Vi+;lzyqAo)^(wY?A!XUvvac(?08=f{6Jmb{%fuiWnyLC<F(#*z$z(UPs1MpgDlxAAQ#KzRk{&h$ZtP-1bsi3#&QYM27u%hKLIcvHZdS8}1Wx@JHVi2L@7UT{7%zrTVw@mntd$bNu((c*>e$H$v+}A)J7+7S7B|f}T)(DB3<cgM71-`zOZ?&Z9Gp)@xv@mhMwloEd4{s3s@J`l>tI;HqeWTr9`fQ8HcZbBj5eqQ<G}oN0F#M2|m!byU1`B9XHsCqhMO9W!kZNX(=bv`uwER2s)~QH!nze#xnj-s(BAlwlHV}mH6ZJW=VUabS6%o+TIxGUIs8H#>t=n_crZsXr!{q{>n=*suLCuQIE^c4hrGdqP28f36DFvBXG>+<8>v}}X^}{ZGid`-gqG!N;tkCUVI|^b7olGu1+1|(6>)=%j=rlJ^YN+V2psHgF*N@#J&`aPW<(y>n2pFoIi&B6@nj<h=j4U--xTVp)h*EGK`g+03UJ?qcIPsjqt6kV}j5;h`#yS_S@C*$Cz~S>tF%Xjvq{Jv?`mMvroUq(_WD(DJYa#`3Tp>NwVb+@bj4j*_Gmp60s5*tPw7-SC1<Y=}N1(1t<;;H78%4neD2(<(?M|WjPG$5DFGXz-{hp%1x)0h$9CX0-oew3?#%e7zb<yH(-+V0|YchtTg5<Thdf6IC`rM+Av#x}!nVTqk)`%QquNxWuvV(E#?F{a+;g0!?DlbY4Ylhw}o*`t#K-Rff@i87YK^8U&s>RFMEC$L)bf`v7OS~2*4h&?(zsZdmwN{w2c^d%&wxe}k2mi{Jhok0+-ggg1aM4JTC8Y{RsdFQ}trv4g^bd8=ecfS5^8Cn-cqf6rIjx9$fy*+G0GKXwEg;ptgP`WScJS^ZYbXhx>&1t5)55LO$~l>%T)g#PdWVij^h+h_LcLnUI;^O&$U&mCCk<j2g{UeZ%jh{C`uIzdNwPz)G_YBG3Ga|QtWY=_wE*v#!Jts40K?wx-6x(k^lx@7yjh;_?RwVrf{T4seznB)?kr@kwv&<I)b6sfHh+mCk4PkcJp6{PMBZ^^fb1_niV&H&n;s!L2yt^`965s)x!wUQA@|i%!aw3ROsg&=a*95pGrAq(!I|E@xS8I>4Q|kuSvzjR?2lZ!j6Iq_y$np`r*D~xXmQ_0$!JH$0RJ#nfDLf0gt{F+7#TRWR9)z2g%~57%3x_cU^=LU#_jA&S4O+N`m<V<MjmHhk@TX7>M#wB?(?3M$1-_T{jOhpYlAX48K&b^n+rykynLRmMdjy53V-s5gWK=tGL1Vp^D*?o))!gZEI(rwX;W3!Sauuuo?84@^O8~*T)e&W-pK_QnipS{YB>-a$qwv{Y>kT+06U|fF+;Bz8~aHTC}UI`2%1!<9Ap5AIP`wU07>q7i!Kv_X$EB`+}d_FQ2GVFdDw-lwH%i7-pD#|jS+{9F7%SXdOF<+pO0BxKQ4C|6IXLIFrLgk{W)U|1=xTL@@a!*)+1iRwoytMm9<&g_x6@n!t1_@uqKjGGTe=7*b?-i_Tza*yinH){Wp;lgZPm#NI=R=kjiwSsbHK@SD<CU1hf>zeZU7q1hXL5eageuWlo2T5AaT>u4e}&M3YszRu5Wzx4@jj2jPC0lY#9fi_|KuWH)c1l6)p#Y%a>FrJxk>1SQPPCf5qVZ7{)`;wTm^Ai=c6!X&{!!uaRnwcYO%I`KXVVp*r7`Tb$T2eaeH*4y_x?VrR4VYanec(eFm>`S+!6U%zIUV9vb5I|4}im<XjSk_bzaI+>FK3KQ(Nu-`VrS=I{hcg`K@fk<M?GG)?q($qej#z>JP^6~>?HNWY#$9PzF_KYb6S0K2oD*)amlX`)A-p(DML){9Td%n^H`P-9N!-O*LLZ^8O*V0hY$pVjtO>ed(<u7{Vl5G~BPqV;MNsxV@kGcsb|apJn`J$rH@(zC$JQ~ery!mLZI`d~c!HlHJK^9o^Cf>N!}oaE+BeF~RAE3~zheiR@97*PgIop3$~)%45r?cN@MHmwFSCIkR*U2F(oLo-E4@}oMA1@FORlVq`HgJkrmSdRu7iuGbab#!D*g2W?R0bYBB66#7lEu7sgFb0+Ubf8Fwb4LD&15r+isgVQ;!@#Yu|2BngdBIOcFZ48>PDx#~?Ko27#%LjaSq{T+@F0jYvJ2ln)sf@~Q3#q(S|guB~h<&{Sph@ecwMv_fMA#kS=$Wpy{Jo!B^GB%B5$0(6Vtfeo&y;ym39Ud7Fe=huU%!^$*}c$XBR#zpgIZb_UD-}c_69}zqwbZ;F7PZz)iD<<2EIB+1DQe4@Igy7)G%e?k7HIp$2O6iB(SB$$zs&6=UZE}G)C7?kJnnHb>E&yPiKqreKxqk9qD#WrtiE0EK4q6`YJcLbEz~2luUgbFiN#jIV4Ul*WNzPO7P0O-bXgx4S(DQnG1&B#!vZf~^MM?ZYOGl=vbn6_XE6q1=OMJl3ijbXEaw6rpS+0{79YHsqZG|R8$Rx~CV})HWmdsc&BMt+X#Q2tzOqVAh!%-`&tdo-GA>#sf+&C};;q>A;WT*cw_oYRLLCFUr!X$Uu|45n5LzBx4n#j2y?O0mY_2=2+tI~|;?d?pBhY(~w#pk>HjG^(@RP6Ru$rQVpT=)nKvmgOerbv>Gl8e1RtlX%+7U<LQs38h(5111XJOrjv!)PWsi+eL4Nc(rY>|Y8cI;dBa<$y`TlHRC6q$R%;jd)Pgm`K%C0d9YPxwz4C+sQaY!&{@7G%(6q3+_tsM=v~p3RE=Q$%zw5Jqe6l*4IT&vY0RnlAH;DQdZrdS84%rdPr?7pH|ivGQ2x>D6OwSu2Ck~G%|XRVWL6TQ-+GkOFC`r;&X=st;(y^^FqQ|*YTAVLh;xG!uH4O)+JO9#JTl;RMxD!X2ri`DT0Kn%Z<bQKu;7<%Z?7l17RtweE(N5ky*=1(2j;P9+6Cmf7rTtX;%aDOY!#p(lkQ`)`;Rl!jLr>s*Mu5IfB}ykjzi$eiv8OU9c-!1#6d>VS?eXbqlHf)E-+lP>lgDqK7yRRXWw3!bt6vkZac!-$di86ncYQ$<6zMkDgm2_5}1MaIGNdfu?6iCjp|<Ko$yooo2cP9YSO5IU|i&X%d?2%8)AbM&yz8bA8s&937ATZxfhyHyxRjMkQW-xO^1MVKmF=%i;go);a^l2=Hp~c2wii5Bun@&(J|3O34RjVcYucMd6c?*JG?*s8~9MM9G6}kv&0FuIrA(##}@>@I}}Dis9VuCUL9_!Z;)uIX1KVRh4SS|J3?%y8LN|v`3u$>B7vgF<~m7Lx;Rq;LJg}gGR*JbYY@`3KOTA2ZOtvx-ZuvK=!e+>}*(?L~aVYakmQlD<@>;Rx%~`K$F(Vc`tG_>@*V2tU*DmLHz8Gfbyv`_$$e=AlZd+54sFFT)u5=zMZxaoqbP$w<G-&<7a+CHPa;klbzltY~GF5(DYMxBlA?|Q)I=h_Y{2Ox2K#DU$#c~K`g`B4`e+HEtwevQ@g`Xfc#dd9PWenFp5|SlK;U5*0yp`L23{s_>RI*w4y_(AyB1PMD7CT4&!<UEmgj2jS+C}y@#p5<?>^Gvs59G2IyYP2Hc{Yu7y60G$ILS*sJ>oF3^f-WnaW!@rX+G^rU;#G{D8ET|hM1Q7F3MVdoL;&6sM{Ed;(bGH8C6C8vb{(O#ck=nRNF`4VEi)aNlFu)c~N<r*Ud#cUH;O91Z#3(mn6)K(6)h9}GBo6h@zYrXaznD#Qoy|Tg0d8Mr)HDB(Xs&<oS-t1Y20U6PjUh`7G_~6m9OnJJ-X|uc#VWvev1TlT&)~!wrKW|>QDbrLUH*R$>`H_!f(ZuC}?-Qv{KtEN!OcO*-%GZv2MNfPm2OGX5OIqlXO7oWM{5<6G%pRZh>g+84q5Vi`9*5yr1Fxeu-_uQjkTvtnul9r@(EL;&F}dtrhP_kfUV9P*>JRYa7qU?Dh;$%}71w}087-k4N9>=|Kg_CoB5WKg#S(A>4oXJG9t${Ia0n+cxKmJsy$<LZ^o(e=5Jvj5$t*t#9e83ZQERh`r$G;NDh@K`KOm*Zi%~(BVmE@y052*k-cEe+D*jL=nwWWb<>0u(H?$DIJ#-ehF;<|{um5tk5}<T8`4f3rq}gV!yvMSu+uiX5oV7o9zX{QI|9W8=`LESwP6YRx^-e|o;gJ7q#&tV@DDWn3{sax6I#X0fnP>)gTL{~X0{&IIP(qgad-H<E{pcqmn{$e%7&m4aC}n0@Fn6x#rDtkYsTXNjyg6?MeA4>)G82qV>s<V9M@->3hDTv{y@46ESlO(rej^U#=x|ycpwXr8tfz1@+k19-E?t!hu`-26sjgGzT@32nIzZr6=%hJaVy4)zXVdrp$qbFTH}QiE3^Gh#iqwQCMhTr0IAE(71BIgzR5}!UI{;6O5%ZxhgitcF%!*-D=fcyix*`<1SMRQtb3o^TqEl#zD;J-WpzUMKNK9lu5oxeBJE9uSbN6=>QZ4Z<n;WGCSNJNLew#+D1xyNyW&gmrH7<|4fM|N*nW6Gu{EB;$7|btzH9upa$L1Ra#8Cbcphh=-IPiK)HZ}&&JA97%etXs2kqMIp8HRT0GNV+r<<I`N75UY44te>MsOBvsX{EF}qPwyH9<U}EF0dD}p&nZu=l)I`&nt#qJLFnjF%)t|G^pixssEbGDi@+I;3T+-3Cbq$&a#7^bsOSW82vq@l6RuLKt9wB3PGWb1N<g31NCZAwIVcR;1AAMdvb_86d}I<QpAfYOr0{Y^WKc&r`TvbSI$W|J8v6N_4Ni2*n%Md@OfgftrSVxy0Pkc3AQBk;0uza`?}$)27nN!XrY~AiEcvBv<;5$<;|JZ0-)06n)R9A0c;D2wS6><5D*#7w(?-DKLKSyJ!LeBC`7vo9mEhixNOir5Ku>(xFZ{Hjqpk_U>husNIB8Lo`MZCV44Zi((J@4j&HbRbZY3&jTQ<2GezKIA;bD=?#x~Bi2w|3eXIdu_b-0)YFg>ET%+>Y!MeGtaoyu8mAptUg~Pi*g~T8#MEP>#eh1t%OPQl}IBBT<zCgHSV+PzI{8VOjn<vl?Z-!TP?q-pt(OyQF0@h3VhhnXzP)SxmdIwpxRG-9^1!f8NQz919_Na}`j>uEUZ4CwSl7;DEjbLy}MbDYchD!zl%7dmYWQ(dh`Wh?XS~xXYT2Yx7@Lb<h53ih%ka`^O__>Hx14BJGH;PXWAOnP`?-*F21cZV4GO=BMI$gO%w8u)EmVy3Ss8kJt7SrIQULI!?pYd>iAU(bTzT7;L<xaJ=mYPT6`=@J7OXJ&Suil}d@~V8mNM4RZOzZS>>j{3Y^23{3u!D=$Qb^3NcuiZ(={KMZ4PtE*a4D!cT>5uBaYx%8CpC)YSt~J6Bd+`Xw~b@JAHQv`JRQOUvdDpb_@fMv6bhC@q_z)E8<>6i$KFWOMfC}g?*=5$Pc+`M=BzvvqJtt?m93#Pu2=C$UTg1KEAP3nK}y6*%<djR<V7JPB6h^b=xqPSHT`QNcQTpbGM&6?Q$IQ<L-U@AA#<q)!Yu<eOLIx3DX`EhJ`}_Z45W>yN2ZV{5I?*yExeGuPW)4BfHC}#f!o5WB7Q2;lH?zr3SyS+!SH)=VJ<lp^?s}$iui{ZSxry;i}-qle`_Q-S~SENi^dyvWgxbZ4XIMq25HAAb0m3T{w7Fmu&TTkF=0@v2@UHsMd!VEAKDe=+>y6F0PHp@P_<mjYIzBAdVq}bY_<Jj5I3$_T~wkMBrh&~zbl<Uga!c&IG(I#Ck(L!pnMp4A->$8J52-*Bad#q>b+b9WK8(rvSxcZ0DFwf$nXqbNaT|~1NM*qo__HJ`Ah473yOV5p&P>|o9o|3Ltm!6+HU%hMjbKSi>P7~l!%=XPDmu&un^Q>A9M_+{TW<&ph}D0#zC*V&}x8Eeyq`JZe>a%E!cytrZDNYSz@J`u<}ZyrIl&Bah67dU6Xv_Qoo>=wawiu#=e-_M-z+Ly0doB(48^>9^Ed<DKAg){=kZpoV1!-1ym~KMvp@E$zYIR4V%0sC^y9%H(J*DWNX&D0?$IdE{7n5R0`c4@TeQo@H>_YYQ-&U2BQD899t3cw^rpa2ay!-R70e0rFmwv%T1fYMced4MVixXa-J5-oRd8nND5{VR!%G+O*6q>s^gJv{JetuYE-Y`kwEJ@LlBUhcIWPOlL?Z61Tz5Y51#WzH-UO+dtA(deZoseWd9(Z;GX=wHTU?y0{0=`QueNtAurZRBttI)X>3Q^{|6&J-iglK2>V)DuB_%0u*7x=VZA{R;AgMB<48Ze_BS`<^UEEN@;OLhR`2+<JQLZ~+>1-2{NW>2HDks=Y&nJHqxzeU4t(U=;FSCId1@5`Lby?eNH9eEYLlThHZG2w6H%_IO-Ie-Nw%PH<rssyL7NY!HJpVO_1pN4SyY@<@4T$GmTfT7gQ5g5F#kCx-eX609L3|J0ULfYhf<e~cLko(c8*o+{&Dc{H=a%Ma3&A6Plu<gS54E{vFDOMI)6v1_x^FQrqrJI@i?l-BK7YBSR@dO<B?hJa+=T{d9o$Cab11yEfow)8OTP$(cM2qwkp%pe1D$)G9$)<(tA_aoF(3qF8^?E%feCgoW3T_3>zi9&#j%-bbhQv3|t<8e{@r(X`9<9;Tz$yJILwrUJBjR%Pyoi=)OsFMzb|K6haC(aW#6*HJ2XWuVjJQ_Hg7?%zV!Pqkxd&2H$R3D<l}#+v7b8;FheX2DgX%pb@W75K(g)k{a;Z{o)ESZJmo57x_Lo=$2dPJSrnTUbzxAd)DgY;m!z{n_oC_s<bRI*(`kB0MOh+o~jqY=^{BK)Gzuvk?W?@INW0b3l?4WDCiVXuki|mJ7{jO&(;qdY4EwybpBX`a*it`F(#*z!yxoB2#JrzwKcjy4EredEE%GZGnM|VG`_kq$8GSD><eMIxb^$cF@wK0WBF|p#RLdwLRJ!O+Jf2diD5^Mr-%@w24_H3Y!Dsj7gy-IeI{F+=zwVc(E*4#)M_yUoN>rU1Cj)5TGsC35N~<96;2+goBg>eyZr0YHz6hd@P+?DHCv)4BONKOOVpVFk%Rz<F(ERNBKO1DG?Kk*wn~uy2|EDLgRF6RN>1-4hFkI-E`Rf++Tcs@wDMorr3WOHt2ItAx_TyB(xcKy<sAHX&l8)4?otsIlg0Z(KsOmVnkL~)KTp6-hUmB%Vu%^?Db!h~K?><Xl_0@3g%9m`tgz*AR54F65(>QKOhqBicBj{64dK%=ork{HM?_evB0ek(Itl9tVEGzC@<e_WQLSm!=i-8m5T1msJpe)<gWM{mVmAi0Dx0Pd56O^+hMS->$&`Ed>9{%Ntyc!EVv$_u*ztK2#gX#`)pXRoos+7+O_O7VT7n9hpD+?BWLxFl_GL3c9gPze?hcDI#5*GV@MfQCW2vZ+MEVX@$LHgrL+|Nv3O>`?1##bQqi~Sq8d5XCb<)Yqw1)N2fM7i(a(YBw1B2u_rz(08B|xiVFpX(fx|Bd(0x7WuKQsQNz(p*SD3{MoFnBr)M@Ho}(SDd4zD=dxz9(i9`ILCnm$o?x1hJtY-F!%9Wv8-Jd%(#2?MY}FU$m;e&-IEAW9mg8)QS|1v9Kz)`!F<UYz6&C6Gj0Qfx_6tbK<j%Zi<GQOTw@t>L*91-9UrgSVem{8Ho6CExT$kIG_+7X+N;v&Ko1KHU955LmkU5QF>d1c@(t&MR;}yR!OYHnI^avf%D|D>QFD}MQ?t=s%vr64NSRD_5LdY)X}A?`&!W!^y=-(HTBy#h|j1bku98S#XOFa>qPz5$&xlW%a<c`li|r4K>M&*Wqi`{Sr^4OKNAxhfa%$L+ih`+{f=cpM+<t>${TQ>yd&U(Uu4ZV;2MW(HFI46S0=diO3GMm-rMBpD29WRV8Xy8ive=pw=)vI0ga;%Wljq=rwsIXOR);aB)w(vjM&y9W)o}QnTWnOf{2#TPuhJ(^pJxCM-Z}gG<w$_T|O)bpMe2D3qYnJ=x0h_je&uhJu&zPPi8E9Ux~#*lFT-6H>q=m|HEV5hRc6C$hp8$mr{=0vK^e%fd52stg7cc&o0H}-R@QH>2TcG$PG~eEutHOysr96*OHt+5$OhHxYby=WseKUZ(G3z6C4>3FyU4tN^Sg*H<GS3O?Rxit(i)mtLbK{UhKr(4RJMFFdG0%19_mj4Nl*cS(NFmFGq0ii6wPG)~1~2o3q#GmfP9nQ<ar@*zJJ;=nM6eR2s4&J=SYgthu?{V&=J2{gBO;^`I}9c`eI;6;z|d2H$FK;AaEa0u+6<l!;Vvn+#Ul2gg2uo}4^b|E4syi5Ip;ObQ7-`glPLHvfrqE;=c{y0W_prX7dDUyf>b$$_AC7gT5xgH~fr=t#L)bgd=XDKd+E%J4HR_aOaIN^Eb^C^kDhk0J^B_3V*=cx1J%fVeum$s%{rjm942&fyRn4vj1|#%K;IuwQou9Sg@^4>;IBVocr^VQM|3W(fD0&MYe4h0Ym;Xdjn~kqyv;-(D+?ARPGA{ZtRxZQj|tO_+@x7Xgb+2!5FJu3vgrZ`8^TLkF8?4r}~~#b-LdpD->VDmJNP#some^VSjY>)GOl=5mE;@e{YxgHu%%cF9+$xCN;@=HrYCg+(7U3cZEelsoD`fDt%Ko(iKzw^K(yNrpdPK-rj~O#ARSxI)XTE)?~r&65}B(~KCNsT61>UmHT+Z!I=9DeurNYEBm?RCn~B=6eAmZD}0GGL$n!MRcnqF-Rj@Ap%R3SvN_Okd@;DS#>$y&)wYY;t&=>Pp{4@K%3*CQIxZr1#B(M+&s{$WTDZ%nW{JLZK`H+JgZKt8)4GCAK-G1egELpW2%WWIc9m?jh)}Z!)z}&cUN7Yk)gYuma5ZpMoo<MO|WiUC*i!XI{doahHsIMxaSD=*9lM{h^ebrR54ie2mjG(;hyD2(4P^PiPtKda}kBW<;4>XT#RQnkc?^2<_l+{0IkpZqgFfWc_cMn8~7M%tn*Pm3dT54ccBz2{J*sWz*Gm5s7trzjP256^h5r7G#@dc0A^EAdvpmEV~w<M-u~<bUJQeQ)s%beuwwbIU^KSnj7Kx5A_t`b@ujO&6Y}c0jLT@*Zsn{&%Uh2<j{Kedl}e5pn?g}b6G<R`EiPQaPv$^ZkeVWU3b9zFdvh<0B>6>5C2Io7^4vpVfA}>ydzF4J|5NveiC2zX3i`3gh?MPCTw<mX_QT3jup3%MO(6|UD!Aa1Q96`d4Ue(~{@v0*WFiABE*o+YMoAzpGU4sKD}}t1GzI55gb8P2ev1~3y}318M$v3JMs16I@k3f=?R0+x#cbaAu1`vyM<zZp;XrX0TR;{Hkyn^{dylR!`T-x1B8g=OJ0nvEF2NQiVi`}tK@?82`ZMW!KN`P6h4Vyc%?di4VtC~5Ru?+r5AvPr>>FuQF0-iCSGT@t^o-f9qjZ$<L&zd!N8%#H*!U+Ff$0t%_!*Z&2$@pSHE`7t2_-)}rQ@z=2d}cfN5<7+*amN}O+*<?T5wcAu_Q&HqCPilJkUy)y7)FeZ})>3lqu<Vq5K#4nvha1R>g{Ym|jD`J(u|L4lWF1(DErp8iu&BCNyYaV4SZ9hH%1eJT>VjDl?6(uGUQI82)`|(e#I!uHlr^dye$+KQXjAp&hekgl|rBA!?WFXz;IT+&sFm&CX=Mg_~$p;((o|rufPY?v5eKE|g0}J|n~CSU@R#AvkwY3D1zjvCI&yPeA7I8XS?+5=|PB+G7UWG&vEbs7Six!b_N%o4UD3nlJ}M8T9!AY+po@DQe?45_+B?Xk?YJNOmKp4zxc5ld&Uz$O+6Z&(-MUUXMAx{@z!`rVg^7OR$iK_>xMMW`nNWY`|XIP~+>)=%tze`E2LsajCXt)h9{Y%*ccuHxK|f42S!F<H_V;>%^XgWqVf8h5i+9U=+StzlH8JAhXRgBadA4ELkqKE27j-oOaS-khTyYiUOF|((F%U=*4lb5TkV>&PMUiRJ+ebAgusyxe7SQ*82Q-7Im6NEsR6JZg@vSIC4|tdd>*!&DoQREvPzUX1)Y&D$(`&lcAETfP4Y^v454m1Qh%dEo8aC<fkb&T%v#I5YP(7qe5@fg@T4bvlR2gD?0K6w1ZRk9!!YIF3wfK?(lST**aqSFyps32)acdjyy|b^8NqIr0i{fn-<%^l-hw{AySqrN_(eiE+n8)==|NbIgFF=fK3BGC-D0GJo=aQ)_=wIM3348Cnre;m)1@zj$8U1J3v_Cq$aLfT;9#z4Cs_LhkwM&%8aNpvCQidm}3i9OUcRFkj-e~8T;b51x+>b{Pp)A$KayD{KxgPcG6mk022pWz!BOdy_X$<GX(#*ZPQp(KPranD(rF2(VslaQ4mXzUgLCCmD7xR6>!xU2QcfJ07m|6^H?91IWFF>xG?TKLVcQkJF+JDCMJ0$b3bmtIF1kUWd@^!XwH+Kq(QJZDJC4Y{Dzydgz_JhLh2j{?B=swaj{}cX{-4=yJxrbJ_X99glPmDIk5|}ahj%yG&#%@n?P5t743&JPud@PR>bup+JB#m`r7wTKv}>VMwP%h*y)6*)!*amHATqc_!56t;;>clk%`_-ZI&}~`;1fJE1?<0Q%2P{s<(iSs)^kSkp_POkr>@Gi3J^;g1iF<8?tl0ivPFJN^96SepF{YQ;pH0cbZagZe>i*>i7}j9zrS)FjpsL0K?c=>|b1Q7BlVS?Zzrq`EoA*H%N?apaTx6RgQ3eB3}~nX|nX?0z3#_@(nJWT*B4%BBqPViA0fo20&7qszT7z1qNIz?9f#T5nU<9+Yp(91_op0xE8>^o~(X|{>+@ABpg*SGSa3+tPZ(^>`-*E8rGE3wHvJ1EhOIuC$QQjstg)L2}-56P{OO~Kv>AX*-j(5?DD{7>xxL;bbt|Tkvk)<E&yW?dO~*(#UI$1Xua%T(`*KdKI>7Boz9JZHo;)2+dy9uppq@b;L-;6I#G}8q)XZZQ4UV7f3j7CXcXFXiXw<zpe-eT!+*Sv<%Hhi%&qlrlBRdO>i*?PF4qml)l$W^0tD)8T-Oy$xyvF>pS!#zL*F{;unVA80mfRYILSA-!BxPagRCo=&@LWIS`Yqc%oQu@A!PleW!h*=KJyVa3&`8({-&*fhvfTxw%^s{Xf8Ql4AVKYw*6og+3$3K*l{&LhV2QyB8!DbF2h}~vV~w!d)AcyMuTjMuo$P0noT({0jGmYGWcErHqX$td7KJm<enz4-<K50CWMt(Gs0x6e38gAo2_GKni*9oia(QCf&lDSw<56=IvG`<?_2<Fj4IKs#$s=P7TMx*yEPQ7tL22F3L#-(M9-@-60hIuZRK!-VG&yMxX$7vw&6%L%|PboR+p+%laG{T*x(*K+v+7EQv)2R##V(t?7-CqB49V@9_d^Xg~rwjT^WKZm5*@|d}a@t-sWxHxv5f8eP3%A?``$D;G^=gbo(z8<jF|J2><w;S6P)Jh<$m^mZJxZ1lyK5oM;(|?Xj597JPnOOKO*(DS{#=r>JrHz{BMLpzVw6DQ;SDcnf_5ew@W4wc?~1=Wv2!VtFAXH=`PLw1omwpAfb@IDbPiFjDrDsPymCt~)qeHb$Z@O^Fw|HyRtub}L%BKb!1vw35x0a3neMz3>bD&BPCr#A)_a-gr|7+m1v>)?S>zG>sKYYr!ZM<WSns`WxPrZ(d+Q3kP>zBdA+v*RWkjTWunIoR!oH2|60LL<`MPV+KM*zLCZqPZx*<pHBFjLLFKLbOa;g#zL)Si`|Mt7zo$K^9;-Yx_M9uc9TuHaWfJc=ZFAj>3|mbdMmp$Ml6R+^U~D|=;Aut6%Ea$D<X~`-ACFL{b4uOqPsMxb^jZ!2!RhoRgd1?+?rNY{!w@P<A3`DnlvaqUSmGxg4Q^lu_fGan$PyVJE4<o@ks&cu&lwR^P$p%$}!8RpL!O-u|BtveaWNo>gzuf;SD4AJ=H%+Or!ijN3<QK>)7dex}_;G>l_yly$Fsyd?A!nFJb*(bA;~~vZ$;n*I8&n<o-%sJz}Cjw1pf~&wwb-`d^6pfFjI016DtOP9-o!fV_g<%8yA6-J_Tu<h#y5-W^do+<r0pxg72J(vGDtI$Wkk8wZQh0?IqMj4zvX8Ea>0>L1ytz?{qr`0>4a5@vp>-5PKS<_;UsheF#~?+%_Dix&z^IxW@lX*bzsT7*b$Q5I%Ku3L%SC~o&kNl*#sxHi2}avaq6zoM-zc2rf~*-nHZeJTYO{XcPGhmRcm5BGeAM(?FKJqXUt%owFZ;Q~!M0?X{hA3uTEf=KHJWtlxYK5!2}BSf)(jQfjc@%K5}(hRW{azJV>n~zJ<3-t4|z;daTw(HHHx4otiyafX`eM!=eQv8MEFANAhE*M$VGu)V6-@#OGR7O?m7(-UK&Gawz=-bz-L*vS?#<M5NO}YtcjKCutae-NbfZC{qXq;0%vZkRPo+243=_F73iZAj&#x(F@7cId~LP8mQ&HR`~*cX03F8pSqP?XcsS7n^MdoN1UH9XKTM2#NnFE@)8My->d&CyIjqsNIoI#AM??C8jrkB4AUP-BNFm9CU_MQbGpS@HdQ5gS)O&IftzvN_;rWJbY*PK=SH%;?25l49|`_F}*XLbsfa>bEiXawI;j@D%3!l89hzs@*n`*qf1@iQov7eaU0qE)-527Dt&PIo{I8$y(3V>Fy3}awfl6J|3d&;Ily*^5KO`<hj5@3n~CMl+djp)<Po}DVm<+QZ>h@qyv9B+laJS5i7$@b=Gh)%^5r~W?-084~X)LF_{H_1%BDtc9y>zK)6oanJucvRBbulwovY6@|za=q>srC-8|z};Y{G*NT2J+jSV%i`oS>QDr&*VaqM@bo%C;#MGibpV9zz+7?8ALakoGzf<BtAL1NEK_*^mwadi<?fUC)Adl)qBQ>V9enh`iBmpm8Z0OIb+fOe$T(P0tCEcyeMc6Yk<()~&vIN8)5_|D^nyrfYMW?UE@z(%hJ6Ixc7WweTWS?Y4eOocA?V}0-2aeLF89j>^9YJth;GJZ5@t2zN{60~^6xf9C2B)5=dCbU4C#0?f^O|N?xz!{dJNNA`ZN;%LDAX5zAJ(;anNQ=<=%T(wB5b&tPTHnXs$Ujq3<3Y+t<wL#w?CL8PU`xu1RFdYVR*N%j=%PBB&t9lKaPpNu?d?JZ>TfX`UXp9-^H`h(k~Kb)P%uDLc4<E&BO|9$p8I$FzIl)+^au<))Vws5j1>pu?+hbzSY--A1-8ilGt(}3a9GLcp2LV2eDekkoCb>L3+A-D1i0;S*0q39zWvCFgWbp?b&uaRcoR_dXK>=ey}n!6(~rHDUmwiY6miMEz1{fGF4qzeQ87F{8ALI8zy6j1BiPJW+F+S^OTtu>+U)IRwjbj3f1B9F(wBy-v(0WovqeK6a#@M!AFcCwz=IuCfcj{|9!nSpSG|?A9Lx}tCI#&f`Mc)YEJbbR5SovT4kyJjArj0WLBB5s(&?LVr$exT?v5V+OhXIo(Zj(Dm>py()H*XF+T)F}GMu|_l=`DkHG>Sey3c@qN2<q20tkylH9Tlm^wLkFR98)3GUny<1e5T$3Ot|rrLJ0BY54+WcW0Z1CR(8^o^~Y`8>P1Lw$M<Qy3Bl3z)AB}zHtOibj5u}=L*JC@F(zkVSjm@lIj}3@NlIhKm(b=Pu~;drB5O?gacjIt84H`sL}MIey<Z5z*Hg0MZMm>!1YrWr4ttaaSQ<{o~MANC|wse1C&MoUp40VG%Oij4307h2;?;!b#^1W1&5I#Z902ECcqWc7>J{;ljb1C!(ix<0^cz!r#iY3*{D-Iqc9|*a$#H;;*uyt19XZ)d|ZzL#YmlnF3F+of}~jgbHfy&ew*GB*QgTcrL<MC-zHcY!8?D<w=g#N`%OXtI91Es7O-a*yh4Q?@*6<ug%S=QtkdWcXh?Q)VDx`D9bmN5+pEkCPyx38Mv*1Ilj8|CzHKP>74B~=p#m@%g2;r*dRh*jM6jp(0Yh*4@2`tB547($!T|JSll9fQd;eT&?<1@8kSh%*dER-nFl$}fIl{X!klK*S93jWr{Cl9qk8?lWChIUXt2H{H0AqyQSug;ytcUW1ik95w%gph?ngYYOu-L#w3kNsn{Z53yZRj+)zD34_#d~Om!>N!5w|lki>!A-p2{7l0foL(4*<JlDgp<e}6fx2rr5rulX(DmZ#0r0@c^r6mVD<t4H(Klte9dz%BKyV=O!QG|R>W_$o2%-da18?auJ`Z+{1PQpic5XS6uK8I!LA#4EDa}o$?@}aRM|x$?6@BNu!Aa-gFsQ`aW<im$=^#;6w;JyD)@W_$TovaY~Fa#b32?kZ=#gU!1?$qz|rN+&;*eE@*0m9l*~@Wh7G(mjgd;N&N|7GB675($1rM&QIj0(XIN3J%DzV^+&y|Oy)^XEdSgF0Amp`&4#1E)s&hqHSiIPpEobp^AbA~wLVYyT1B>Gzl@$m<P;vY;VH5^2&_`FyUtH5WY_p*d`%kBDoq-mEOlVL*s&>)QT}T_DD&aJ%8l{a6B8#cSet>y2t+db%mbm5lNb&om#Xhg==rPEq1zX9A$bN>_ae!%F?-}v_yy7;PVm@G;1rfy|*CBm0$xz=h{;E3rxmZbyF>p~U`C59F&JHp4I$I)!6r89q;Vu+E!%7D;31w%jy9uHw@#tv{`gY8u13bjngMeHrMOavk0s)v9dgaBgNK=?qpoWs|_dmV3R?)jX2U^L^Uu(I#b%wPl4dDu+R8uL##>4agiW$z)N;Lw_SWdt*f$H=eF1)+@y6?+aC{0sco0xjk_<jqDCr1vT?OmWw%rv?FL_8}wR3v}0U^+-ADMieS|6{@x4-jv;?xZj~*|MYC&@?ufjRwwOMj8xws3FJz%vj+Q?M8r@2sopC432y3l%+q&Aam4XXD5TbQTMtt^kX9fCFY%~Ri9y>Gc_lLNnTI{=>I^#?on#ec<!Lm@P1bqOKuehWY!1z2_wA?CcDg)uq@0fv0*E;rBGK4%NO=yUL6C%$Ubr}1(?x_(In|Y6vBM@Uv4U5)<G!)IO-)YvW!{CB;7z(|J0j8TY1_!AGqW?nGKSDbfg?kNkR2%c-uhD*alA!Yq%D)Ht?Xwj`2*tq2mfR*yA9*M!e#@|F{f*Q-VV7@!$;7S2-hY&}HQ#+mbA3=dA$86FdC4>Vi&4EcofP^Vvso7ZZ(Q(yP}5AmOF&61w_?8?NR>GFLDoL%!dEGxWo8_Aj&>-T9Lr#EBp*G5C-RSRP}g`*YwFP4Qm$m+!a5|6}ClSmsV_oD9DGazw>Y+Tf?!kpb|eL>f%lC2hyL<j>G1CYupI<#XUXMFTJPu;{bsXV~4ctpOl%qOESJ%cOMQG4_T)MOe1PgP-Kf{9jDUI(J70eVgH1;k|qT)eqzAiXwSRKG$W)7EQyE_{7I*56jJM;mSq>YM2P6fS*WEj-RxfLX1wRI8$AeX7I#kcjP1I(H<qo)<#|o&Y;1K;ef7FuvT-!Nhnv>KdE$+GM(NDanvMW?2?Uzw+{i0>~ZL2Bc}v_!bJBzh^w^(O$^wvfpE#vXh%WS1;{7o?c7-mzkZ!hH-Fy!z@H{CXX0R^9o0>=Hg2E_VJX;+?qgJ<<}>K@cT+WgP&-LXTLt5BOwT@EvKm1HL(=U=Sw8XeO$d5v1^|A>y9Ex|HmU7znCQ5VQ$tPW)&kE^9F(J>F}1GOaH@{>9|-sD<`aTb5Q&Dov@k*vb1o}+)9*M{Ti%Gr9w6ahYaAES#r9F~7^wg^8Clo#4+pF}CJb=dEHvcWO>kraWdilRb*G+PXCniS;yyA35YOQKQ(UfH9l2q5(Z4pd5BlqW>lT`49ysVNzl*KaV$m2Nkh@2igOQ83L~{aQB3~`_oB7rQ!-P+a&kfhcOiBcI@Y>*>4H2~re>PDz<T@NVUg43fmNQxRbFzol+N?8yoDoR8K)U!xYUNd2jvTlfBH#`)U~N+8)M7LXT;c(1BuX#Qehl*`B?nJ^`<T>Ezx*08DhDGsR>;QkET#umXbd59Zh2UR(VsBA=}Jk&Vtvb+{n65nquICXQL6*KEfrmvvYIT3H%ifBCP^^|^wM@dhYH<!(6U=bP>o$Nni>C<?9lArF0^v_pg54U93ZYcy}zT{r;0+cvJ}eQ#zEN;Q-hFt^r?X`v^|ytpJ2otg)S|H#(iO)_YyWml)XxJm2EOIPdf(aJ2Q|<W^GoLz{#%<WkymyvBP7moQ4aQSuKW_?NcNX0ealg-+4i7+0D&>LbgBndYDD0f{Dsa20|wjBmqE$7Z<`aC*S4Wb2N8LbAH(>n1n^=qw;6wD9xD(Jqa~hM;c&>aOX}8`bKG(C47cRgs;X|zDwDwVF0f$d_yQV?6savdAz+xO+X%@2eY^~hK5HfB|Q@BAIaf+XbcuQIV23uf{txIBrj-_4u15i^9o36f;Um=vqZy)Xj}Qp$8Z`o|18dbXY{44sF~$NYKGir8&3hhw0^~JcFYgKoI@^7qtjbR*Y;;sCu|ydg?I%4CFSa-sy%ob{7zn0<ceto3oHoM$;MF|(a6Z9BBa_*c&W*c!bn%4Bb<uZ%;$i?c6K6kQLoHv>d$~aQ7-Fe<scVwNwFm$s7ghm(doMaGBLKiT4#T`ux%GZ+F@i(j0wH@e5j#DjMNlCB5VcLy4BSNN9~1s%FP<jz)G9W$$OWwH@rm$5kLz;v^_AZ+~>tO`{;h*XGs+3)Hex<`S@6pM}ZxC5o=FiT-i>DCH^ny*&iadXS$-WwMeOlS1Le6;SrW*Z)yqn5jK-7K$4?0C`%Yb_TxEm6e24#yq&%bIqfnCu%X6}+n=k1v=iS_Cg|{I9d-nij0FR^F(3W>rE!#@I}M3~IyIjs(y1}Iz*WYHg>CFM!aiC6hOyl3>q6uPocQj$qC(0l$&XSr^c^-=BOJn5`3TvR{f*3YMPeDJ1yXCXS+LVJjCzW+T3@tLOZasJ_Cp*n36!Shyh4dA*X-vwQZO74`{N97>RlAWI5x?~V`NfWWTQW7D82?gMzyTn0HN}ME$Tgi1I4nbW38={V+_o#dN!Ov)bY-T@C^2%jclP1&MkkWr2-kv8)0T6N{Ml#TN*G+;!HG33_h_BsE*{_u^|KUhecSYTkp|RcujI5RYoE@={&VKVI_+&@1dS(X?ocXar|;oaap>T*wHvHC4!A1qsy*%+C{z28eXCX9%=C^zxZ8hec|-`w@9>WX6wK|e6^rCagZG!gJBCSXn;|7^5=H2pfzdmXnQ!t5!#<oYEcfQJ_C0b2n0SH{`qob<-5VoeGt}{3>NsL`U0HgE;6C8O{N|sMHQTvTFp2e9#A_KBaTeV6a&=4S2P-`swj;H2m1mi={;Mroy?IKv@xDSoP@hF+Dlj^*?`pRtmj41FEXM}*u6KakP|L63xc1;*=|(ydaq`U;4uK#uWn7E#yD13kZOF*8BB&a&#o8XWJmIaMq}@r{yk>p8LsYi0Yu3_{b9QLvFgj)>`%OP(tS-8`!oyR2qnF^4iMI-k|g9t53HGS$4<<|XNMfbq-{qunZ`=UmW%Fm**JuxUQ^<ZBzNL8)@m~e%G{lh0#0@``-CupTQ8g*5Tp&-JYQEJK>@47UqtAgX#b7@`tYxFwFZJgS7`NR^B3o(cA0Q?&#l-!511W?3=oY#<11YkJDZZK?I-%t*^_C*!JK+B4DP9seA#8e26NidbW$q-HyR2UBwu)NZZ7`|OlsBR;giJTcyFJzF9f9bOyulsq2guY1%^5_T5T0$iJDAEnsr)?R`K{6jEzdA4M#RdD%%f)kX+Ma+32OH0QSF%tI?<It-vgDzN2~r47Vmyn;&$lY|w8%*l$Zg@_yJERe6Bn=IO|@!`^-oIh<kPB=wy~r_4cKz|{?JpZFg-L18T*piBC1{tF{smuNM+$U;CUdyUjPC{cUx3p53!)h@mg{WG|`sZA?rC4Wjxpip{MNp5!1Bv`woH7cJ+g8@mcu9l=o{EGsj41xze$&|)Jxx0~4GH2Tj9{<GCQj<(VxpEDA^N;2&j{{erav-?HlMudW?PiCu^prK%%W4!z@0P(uqt+Yl<*60X&KoU>mu$Y&(Uu`)7AvVc-u=YHZE17qw@E_E<E6_YXMlZ;5gIE9tEWzCu7p6#3pDM;8K(_`VFFm~*6;MMl0$i;=V6;g>q>c4`7J0yB|+7Ns2_J?j?-5mL{F;&zX*RzIJO$Hm<)gXnlaZXKKvjn;BMTjjFu;oZ`-0q@-G0$WRhOg(&Xr#mZyst03M@>S0_eUohVr0L3_HB?Yi!VFZ`~;=>rbbws8X2jm=C%MK@`UMP+~x?aoE%+Tf!b-!iAFdW&;#gS%1A<X>5AdZxA{%^Nl!4(MEuTT2LJ7)0MK1rN&qA*l&n*bWbp{42(u)04!te)WwyC2I7Z_e+Y5E93ctZU=D*4CJ|NHw{-O4P}D%waM2Xx~x@~{Q0Hm;+8mAL%(8u7)iEs)t1R#O=5Z}raj2Z9<sID-?C^JS_zB28(I24H=2@xfZlltJppi~aqDyRwJ}eTQnVL4DEnp{RuYtZNzQ%LW&6K%ZDOvV-GZte4sVME4RFGUEQ%BrqMG~n5CBCP5Mi*d|7a9+8X15hXi@=$GU;fYOmn*l(7zVBP%u$Y^3DB|>ry)UV`x*mcJqfB{gLi}(=_D&oXw|RSvLb~vFW=!wPJ8L>{k&Ut5oDaX!_$R<x1|i{oPu9^zK7<dL{YT2xr*vwWNj|?=pK=QI7)ho8wOqHCJe0trZQx4*ml<gURjQ2!bXSzp-37yN&YAyEbm0zt-@BERib;`2U$0!F0|izDU+JE_r;EFy{G0SX34hI!Gnr0q0_}ikSm%UedB5+<w|>&uqS=6~gj@3U-P<&w3dAR}7(-J6F&<`Dt_Tla-%ai@Tujz_X>^TRDd(!z4-hQu&?T2ZAy|NI~dbZFQK-t%LQ*yylR$obk;uev1XAP$2f?xyg*Y08QeY0YsISQu$=<klO{>dqx%L`myY2@t|nu^N)_J4z+M!_9oEmWtwabZ89)HvvthkiY_=mlC2>6t7dB$M661>0wK~Ai1WcY3x0S>vuVevh#48K`d362au(s6+(-GR4n+{}d#aKA^2?A48?+toH%3zP@oksF3SkAux3LPb`)iRsjy2%N?Zo$iKofhMcad^hhF%~2V>GcU>*{2#3(4vt4(yLsD_Y#q;BKAWlBQtW^6U7u4{<rqqq9h(t628HBTTR?&z|PeVN=Yx)fCSi6{6qoUzazS*w>x9isr(4<+8;}1CAZy@Bjk#7Wg(kwb0G%C@aLap<7_o4CZs>`#`NL9DsFjI9A~ABPi<~fKMz)6p3-tuhRCgC$nT1=;(P;ADpU+MsfUs4*0^qU$?PA=4a&Q+n|gI?|`V2Gg4(W>gK~9!9r}AC}vaY7300jNVE(!iHCxKv(!F)Xen0FMuvlj3&FCOc<(UDLT~9MdH^yk%C}CNFo;@X|2E|U?ZS@k!`?Qi(=6@#YvHJGXH&U8Mg_y#K99TJ|F9Q$NwX8t5kn1D0=iEb_*y*%MU%1a0VZ5VCor>d+6V@9JROOEtei<}ocYp5BMK5T!_lgY#+~t>UKRsfkox46oO*;MR#~Q3w<`u2%NT%L7&=hPzX|XQu)2Ep6F-9Ar8R)R%@xhN9z#(8baeWmlxtWtQ;Bdz+t<!QQs}F6Jf6LeMq3p;h7UK(g=S0MtvHfH^qNf7>B*MLjc=k?-HTC+ld)(IbuK^Iz<UdGszgVhe(L`h4#-Iz<tbC2ffmTqic*I@n3|Bh`?L7_4>~O6t`FBat_(A#4nn!q5H*)%#ur*`;|{$zM5taX$t!A&x~^|;UQt4`zh!NaQpa2Ek9`B5bL%Q-=&R<DqoXw-dhW!@z3T78n{I8OM>erWK~O_myQH;7ocYS9MAxF}bXRYA0svMh9R#<Q=sRuhWN;F^g{L;<R#RXES`&T$uBrNdLL(aatl@WyT*q;zw1C=t>U~Ay8lBTSy|3L>tcCV1rIUhTz|L4rr((~3wrbl@?bplS2w`Fv@ERwWJ_@#0uxmYltel)69h&x@vY7tHo6G~3))@CI(uf>zcvLGDXS-}yJ*DV^#=L;AtHl7COrcGaCq-i~dm+6l9i(r6gz{dPF~^yJZCHh^1wxAq*dt<S^;Zp!Q)+P+5w7gg)M!r_8i>XHgZwj`M`>)UN9+B69RmA=o64VW9{`UWbj7^aSCtPr`dKh6sm#;(c^cG)6a^=plSr_EYnQyZh}&Tkq#%_&#Af)Amw3t8$bM31f=kZ5Xe-7MZ^gQKKLvOffSPvJoqCGXVV_=POJ2Ap6>4)Bh#bOC-YGM!bK`uM4oP8F@1>vu)HNf2zXDS!<{&-fOiN(Yg?J0fzw<;&^xS@+amb4J|IFaJQbio#z(3qePg}&^--4#NEbf2Ji?{!!|K0!Kw%s$s=$Ln?kI+x!2WE6P<-k><`3oLhO?9s+gPVSk874wB*#7~i8%WY-_+O^O7nAA#x1J{}4rFXNKM-|DzGtF1&7%Kag>T4gTS{&Ab&N~jKamsAR>50{5=J1fPlYWHd}G&ZDrtWSt$pzz(g(LE=+<M5`S6$(kN~_Z-45V^U_Z@z_bdXb2g7f+^Srl+DTu)Ps?G_819UdHIX;@t!ullh0(bgkOk}slEI`o>qrhva?VMX$Wy6y89uH11F!Uu_+la1g{{$z|`DNB35}7gjO`y<Duf=XK(c4U=s)35p!5!y^>yLcX4AgOH8RUoP9VZ?j1p8s|8=|Eam?US#i4UNgXSX0P1x6{&3Zc5z3Is=Jj|4xx5rcY)EaGG*cFKM$rTnL+)#D03nq0d4pKF=mZFT?1i<>Q|SXRqr201Pz6x|@@pba$#-%_69UyV;fPMF3O<@&ZeY$@%HwlxMVnJclRVpVrp1+t0#UK(Nf#j&Td>4{N=>J3Q{&h{}a_<m;Pld81o)^U=W%2cC7L1oFCNF5CzQk9(e3LUP};(}5osXgp{9HF@6B(g|A?0BQ90q?N<Z$b6AG4@6me$9QuBzrOw3ANMi?xSNUA(6t2v?$@4`%p$PDF9+nZ(v3NRz2rAyVVm9RkK%hILE7h##Ih?$odD53eZ}oHd<|gEx!*uhF`Tux`hQa2y`*zfpQzbMI9NT=1iks<?@bH{v;OkL)H<lOoWHPlI~u}KjR>8F^tTqIG^s?voIlbr*+#<pYGjL<2McJLay&G41=EI3~8#6Lh17SYK9K&cmw7zTZ3PyCS=p$$ZE<|v}V5{*)fmky#B7wyai{h2ox|;eVp4zX0P?}&^(9Zjx(gN0;dX)fyy|Ng@?|K<y7o5S84<=Om&`*C8nJRv=;Go6`1VPf^1ES$V3xeyXwAZDCMb{0I;8%U@aNdkKD)U+m$N6wNuDW))yFB_&Ta`H0S9J2WeL2&bv|@TB_8o28FABX-{k7z8D{jYCYpII)lIv?P}D^%DiDwgVDDPmi9s!+F7?#!3M_|;<*b~zw~R5=j9BDLW2cr?AWNUBBp`{BmKf+i{Bf-W2neHtXq0pwbNiKkAp=zP;wn(sMoa#{S9R)ShWoT99`)(P9$BVG|KUNe}=f}*+mjLHdh=1DQ8kJImZ6-fyl5)&m{-SA8+7oXN^t2!nX~%=WRoh5rMal+gl0jK)oT22E5)o@}tp@mLIvp)I3Yxd?Nz_8@9#yi)Z9p5)o*0^y@S`M4qn;9z$;R=S<lrt@}$go**23=bTgyY!B1?LE<eHy6rBJ6WLbzp*0QM&dJWf0?NZ)s#l2yDj>L)=H=kjY)l4n1*nmTDp~%&K*TU(Ts}%bbqW3X>G=;@<xYT2`WGvS_w{yvB9T50k&9{)`9oks={+fXQTAv8#n48oP|s^flt)$@^1#G9EGumWpZw!8c-BfD>eb+xy}|RIP`Q4$CO(5_bEXoh>UqvCwUVvyKB&;om(6$qrl^Z&vY|e^t;J)bKb1=&9!Z-MP$ww)e*FRl*N2=%(mmn^BCwAw&Runt7cy->I-&qU)-cJpzL#Tb|LUB!arJ(3KP5jwwas#S*iOChQTY~*(btAlAb<pE*#Yu7a}8}{!c82p#?qD>MHEhg2xA5jiMJ;rkFCJlhJyA#>)O)`c{=nu*?7&kq7nx4n0m%??$$+7&eE?&0ZZjHiB*DJmWSi)BpAF!RRUhOD_XAuV>U=50E5bkON6HQfFfU=2n62#Cb^m3kBr^jhx&+*;~1ifX7<^xtS5tr9`*p3L3*%jvWTJX71!z=u~tW)XE*VY?=XzN?>38ZSu**I>nD65H=sGFeZ??(7+epK0c0P^-V7Uhi+Bfrfh8{^i3*uzJV+3BD@{n2SV6E8E7=XrHXRb{3|mzNLZ-}R$Zae{4Ud<~ya<g_ZqKhv&LabY?@%4Ct76GS_tHk^pRh~l6*DZS<e+XNKOu}DIzB3pBw^5nxX1CNZ6JaV50TD`SaZ*!hJBLHu;FD6l`~{U9nFEa8i+7ya3Lf&Nk(qoF*!XtmcO6a`&th3QhPJpc7-Mi@xR!X1hq{fO3IO8qA?EfCb$$-Regi*exsnI;&TO$6I{?4@nylD;XQ3YtS$xrEi&k!3sJcHTm1GyA-WoAKt@h!3(77R1yl$qt{!7>xsDduA!cVv?#U$`(HVB-Kw~MV4=d`pv5drao3<PUk}ET=iG9f;HkEw4Aba_=KwuEZX%XqP^K4%5hI5)b9b>^1?KugbcDg$|L=72KT2yh_M?zJ)eH!X83JbWtK4~u0@&JjeG)LYGF2yIer~N+SWNqW$8rsaLV)-dA?;(ytfoNOFf&l)dhR2o2{okw!=uLf?765MkJ5j~+;Fe;M&bW*uaWaGWd3~7k?|QykGz&qp<J9O0&&nHS^oYsQVz3(_u7f^Y1dxY>Tkp%h@|>s3>s7^-U>$l!J?1lL%dAkHS)nC{Lx<o)i=o7XsTnRN2)xkz^b?dbywLowSrG;)>o{kPw>HR&*DBE|=e7#^;FV0MaqhPJ3pQTWM1b-_{b}t4zsNsCncC|Q(u6O!l;JE*+M9ruNSYD6mv629uQqM70CY5Rq<>1~txHc%o=puEG?B_N6QB49T~jcPDSG3~t>w(~8+s1`b5ymMqYE2H^%}FWa?4xg9;i8|Dw}g8zL3J!FseIG5$uwO(nveadWj~jPRXrr(N3UlglH0}-&X*FCnwhNp<TIAiH?H;Tj~UNdwW?-ylkW)x)|(p`=g-&AN=eJqUfNxOB`&x>nvu|nyoA8jb(%b*Dz=r1WXukD?L}P)5|<F1v|ad8QSt<HkGn;L@|#alcq9MR*z<4{KalICjL9dUkqD|%Zn>?fMw#+ZHk{ZdV)%B;|g2e-%_>^>8r>`e-3G+Lc<?rr(f-H5;p90?N-L^n^t^vf1K4@;3JA_$_>Dh`$n?1DxHoT93Z%m$<BeKn^IMtTmL6??Z1>iNuWoZutIWGa`MosBPP3OH7IkOe-Fy>%y6bckP$1g1mNi>vgoHAcPkab)I)A=xl?Fpl8b|&00UdhbWgFENTU(VN&6xhLA4!6Z6n@UIm4;s9NS|~76g-P6#-%$@8tT187ne}tkgzS#ARvhO=)Zryf#qq)VLjrV{=RV-GOvo4ugq$;g$_f0=SY_MKG^|yr6-bbTiT*;EC)R-HviWWSJ)80Hy{Ws03LtB3A2Lhtq~>BJrmtPOv5kDJsi}MpB;-t`#fjHEu;|p~vIIq5EeSvG1U%lARZPERd?3WMh7cHDqKV56EvNjWZ{(LVLu(l_mD3EDG;eOvH3K%c=tHt@z0@BBO46qVh|Csjwc(yBt5`qCWHsZ37%GExULC__~8Vy73el;?vI*1e=#kYd}cOakd^ll_B1Di5S?ixPg1WBBr*BecJ+Vv&LYX9o9;Wmue5wu!!Qh_~6haG@JP3=U0%gz*S*OHLfN7-2*+h9H4<}e}*9v17&lx@aOerGDe*ZN1bxSTF`Yjv!y|Pv<D!ifNmg0m@WDkSUu)1*EY85YjM21+@bp9+G=)ExuV6eUMKd_Q%}WHDb-9$<)~gjT9{+&1TID7kBgS&f(I!&v8MG7k~EeIb0VEF__YVirxPLwnrK>x$V3y_d`Z%^q8VZIB;Cvh3gpf(iG8gWiEb5dtEc-B&8rKb>i&`YXeQyJQMgo2acok^y{l%ajYXKi+O$#Gl(``E!7>Q|YK|6YV0|c*3WQkAi-@{?XAMR(Mt@eDjND-wdZ?i>Q@Bs47A>Xfj5zpKex<>u)c7G~RfEBo$3TS)+k4t6+93g)0wY0k27aMUmT<_2y-UBIJ1ceL4e>lr_{rlK+C+^qF%c!PpB(qF;>BP}d4}%Gl_4bExlA{iTz|=QK*w}C0l2DiieYU=Mr-e}E78=98ydgV*P#H>6h3AvuvcnFYFac|%Ci^)-GDEqZ>*X-w4NI1Q}7P2A@lTyOi`l6gE<BVR0pOKpVS{^ApqTgE130I=62R#yjir!o?9j%3a6Q`9*H8VA0)i#NYc`!(Hvx_6%1Hpn{7<pW&oXCX-ky$2&u|HQwx%n6vImO4UMxYZHI(?H*~d9Htk0YsnDNBM~o`YGf`s7jp!bk6}kL_<75)z`ARjVea0Te6d4@VK;I&AM_@It<XFxYUAFCgBgMUb*r~{5Ojra;CY`jspfJ3%H_k?c6g-;aVEeyjZHIil!?O2O4NcM0IWl38;E(Eoe*xG%qE$XW>s8DTTM#``PD~j-Y1$8ng^9nhA1+^RHGly?2i?>I#M?Ucu-H^JCbyKY@VQYR29TKpOcyj96CGp`^=fRBtF*xi5a0K!t{^Uzx3l}}_4b7oE;m_i^f_t=^}3}w%OytX14*xS3P=Gs-#-EuyRzrq`ouE^+xFI-+Ss5vMyHAmK4B#-4FHU6=*E4mX`51|EhxFTeOFBKhZia2FeZjZG#%zA0;q3BroE^<rXBwtAQd6D%&IcM(+tuKH2F0K1zrlq%}@5ABSU1+d3W3X`ORpPfDfFYLv1dMJK)#{P2Nj@B~hkcg*MOQ6B(!dV$vm2s`x1A{z{|1d?)2Z1aX-lvTeGX<`I+H5K_<+(s4M&w9RYic0TZ02#sGnr!#%TV{&9upJz3)|4r#Q;bT;6G|(^Vn|BZ3BfmM{kY5@NQw`rtp*e>>c}F|FS5ivp-c2%nkXpFvIEV5_8zK-eN#z37Ai0>-@gXe{tJ^M_4mrDaQ%Ui|5a<$w|HVg=G7^B9sSP<!hK3tXVv)aKjVzxF2mluUnWJ?Q*dmVeumevV{5HVRb6rqbTOpmRF!I2<L1G2U=4o?{Z3T`#|9#LeeOBB81T%B*GeqQj=>*?qna7$c`bRO#{Z|Wr0qULwTy1Adj(R3v&<Kq_JrWA|Q<^i~WAW^Oz0}DvXC?AuVSxqhrD)_6!AoXaQt4+HijwtS{2aO!IU+@AHJCtlZO_jEES&ug+;s0A+lcnw<p(}q2*CErIhZ4$vY|t+x;-mlKbJf@)onHvK)-ID@jD8aTU5w`lS~~OL67WWhU7!xb@`+vMnya8Ai~Ytp2Xt^;6`g_{#tG%+j5PQK_{Te1yFX>R<jv+9%sOq%OX*-AU{OZ0Sbsj7(D=Oh}zug-$|2Ri%S*+^Mqvf4EE)D*0lH|8GoWHe0YdZfa>QDf!U(b64mZaJEe^L-k}deLHPfF>3@}j0f7O30j>}r2AC77Ks~IzU<{xOgRc0bsO84S#%4K}p7rV$LT2dB@$uVr-h6!||J#-E!G8VVdw0JGdF6@=qM0I=NiPg{UAa*jOt#8Ggm5O+S*)&)bylYnS5)?GxfT{}u~_!v@mb61zT1cX-cff+Zi9$}4kB2dfdPVOky<ob(85qukOoLymjsd&fCY*LNtz%$(6V4r(*hcl`BCX}89|r=S=0vw0m!^e$YPYF(&`U|nhzU`iq_b}{GhB!B6<oU&ENvn$)vJOMAIaKu6v6qWq^-uki{YdHOjQXa5k6;QJ6wul%?Jtb<E!D(8;LTs?{ct!oZl7O7t=9g$~N5f}opqA>*@QP7FtzFb$3{XVp-Ku%!_@ifOFnlyxgmpxpDM4#uT86|;}t`wibq{%@wtpm$yeeet?H_|{$2aI&3qdEiWqHc`l;r|AIbSa6ZFgHFt}i35cSTb<6-p=5M%W%+ut<KnF}%bFxa6o^BGdu=)2ZtE>?#lKw?bDAHkCl8g+oSA3SM57(E<0D}Jfl3-QpppX*Oeh3XBOs&+VIfTmooF(1QV#)SBs4Sg*?oSn@~R~@#`v+aVrBXJeWyzS=Zv6x|3DSa2NMty>bs$W<=h$XlU&3K6q`vt8<dq<<O3o+QMy=$Wyo5=y}}NA!R7p<GmnTtRZvi!eK5MGSkawgqt%L(zQytxB6MXm1T!%bUXzl!`L9pM2*D7o^<b=!Cn$sfL4l3H8X6mSZAz<B3CduaVS{4IkPIA7i!!lgl-g=D+fmBmv9Jt_den6-idv@L6Q%%*hdKm<dWMmBJS-R%4~3;LEEZ*tEN4|Eonn+nrb8C<hz2)c!s^%Hx{O>Rmo;C>%`B307g@+Wn#es38V#CfksV7BQ_AhS_{|xZ!2P~#>;X3TRjXFq3~{}+Y-_@LTJedJ{L*hZLDcEwCR5Cj+=rKR9CWUs9LuBXaqzYfqyoiujn2=<XC>-aRrReU)$`Bg9M04p1c-kbAsYt@ZF89>I9yzT2^sDXzBs5gJIcsd9W}=HQDT`OtHb65!vQIe$aC8^Ye5rYomF8F47QkSQ1qBBh@~9mP?f2|GFB#|744#8f_n4YrOi;{Nvp7bA+M+J5$fCc&+(_dJ>L+qF5lKa8_2Oj&`Z?3GeRj;GZCY<oE8#VArbWfgp&{xCBWiY2>{{M@BR6?_eOYE;VJcJ$-FeRk-)|DP?rF85$R0PzK!p(Ld1;@c8vf2K(<Rj_87st!W7l9`XAy+wCnGWC|dm}YB7Yh`k=X^J0z`j9v5sc*j7v*7k*rv&E{%e6T#DSJY@*Rg;kf+3uDXMFciB!roJf)1jGETUzN0G^N@|I&|y_4!dNFmdD!%<$U_NGo<vCdKQqhN%nC-<qz`fsguy5UgTc6q%SYG+@94scO_Cv{MXMYrOun(*u$6E?92*%X&)YuNCJ#E;AdF!!TGX+z;g?9=UYu9VRi%MwG*M=?m6<rQJ>_uKVS@q`P9=2z$n1K*d1ZW&-D_T#yYIRkZhODmx6SMp{`Py(!RQ`;YgnLKf8Ea?zvuj2Kis$cyZ_|(K6c5k<?sK#{OBJ0L4WVv^GlcO_9;saxmg1OFE)(v<Kyk+cYmq-B7cOAU;aAo_kH)s&m~LuF*?VF@E?3~`K{}f%q``zd+S<~pnq#gcHHjA?EIc3^ZSNRLip`aLig(;KNzKR_@dm`8+W^x;kJd(TlQ=C*f|;BxhEY<XSh+yxUMc)VA=5DuSyyIQTlrsxq0>R*dG<bmh0X>O6l-TG?f1?p?ml8!DTMpgDt`J+t|=!)P=metCHpWt~=M<)ZoPTbmV_Oc5$Nj!yKQiEa1+~L39K1c8Z9QSV%AmiU-YvW<nBK6%tIsq;ql1kB-(ba3_iMeegg@2Lt3Bj%Gd{nuiWPfT8{e)QglHtOPh&QUgE$!%zSm91;qo@n9$riDhA;>U(ncQ_Wv`?9)N1a(CmDi%fd?$o&k;HvjMa5V~JjSb#eZA-hf7E(?LOK9a0}e8em=F&>bXMv~*-v8Yu9)wI{rHH-0g-$x@|d&5>RlhvKQ8AA*aWfL1H4ZX>%t17*Ov};medHZ?wQQbm{-KX&=YOPRkLrfH33zRabCVx$uALYdh9FPUtSKixM8|RB`EtSL93y$<oDP9Cv;-{`lVbbQR{)Ib?*|y&r=MxXtA3JYLt+@m%?`i@t3~nG{T1BSY352HY{em<C6~%*~ojMFHu96~!Q<6Jz$<<bx%Zs!zKjO7*G6Q*HN);Zq)%I;ZS3s}TAkP&VW!q`e$BKIaZ2?#T3u?4d>Z*mXu3w#dx4WxWWzAQ`eJFqx@TwFgnGwK~bZ4La?$9%S4A!lv?3GduPY&Fx1`rebb{JKvq3Cz{85*`jymrB3m0*6&f$#R4l9{iG1r+*Hz7G0vEOJL_`<GbEt*Sggne$K1+fAmh&TTuLBo$3OdkFUtDEX}O&be&S*OgcCrAP<t3HMoo$EGMtOTWj@FV$q}ceVqnFkEYcGf+NQzjx51>sv!9Ab+lo(ZA@0ww?&)HlRZ@@-sDs=wP#`jmr1W5)Id$M|rZ?=@j=`-1O7fv9Tt3KhhUQ0PXCTqlABTs^C72)A=rnP9Vut5&w+pVdH>+C`V1IFCLm#p=i`Rf4}*$kHtz@g|Ws$jMOOpRkbwJ8dg<W1jS?jDI{0mL=bZ~=pDs;pb}P$8s+Ct{{AVY(MBxqH4;>uQRv#Xu8$Iu4^-%vQ*dfdB8!tW69~%Lz{nUJ-ST%;o`rPg5@?mHn*YY$YKEA7;$^YxP;Y#aTK6IO#qTZa6AZ-F{Pm&Amis4YQ`@6JnD&AQ&ei_wz;vyjRkH2TR?hqzr#HjSb9I11qS81KGOvjM38}igYbno9$>b#YH2`dK6-D_xK}PFXl0tkS*GI`lYFnBM#+G-7o;7ObEGZC@RnV8Wq1oDn9=U^Fpu-Yr!4&AuB5q(y93f8OaMpWGEqeKu&BAnhFT7>KqG?K3-nc`0U;4<}n^@PE4KyDj090e?C;^9;jZ_d}W_OrvjGeBEw5qe{z6SyfUWx@FCXtk+PIo6KV~dV31q9k0M5`xR&kOor3Mpk-Es_k#L>!Axh?45!9C(dM3<D^z#s#3PBkjYgC%yH~Ia7)bmMiY~;pcWp);Y?DAuB66$dhMx$XtJdD3|3(1zXYGAlS=5zR_n#v8+~3vo6&@niooCPbI&>41%m8pgS%>Gt)hi)T4ge)Hloiu5>PZkFtc8+RrVci<@W)ogmthDH?#S8Hb2<6y3~vVc~&f(dzE4I03sSw6#i~RnT?Jvp8sV0HP3UA125wiVB=0Qw5xINM&QOEzV+e;i^LxdMj&>c1etobyR|?qOyD4f8_<+CIJP`ts+$u-xpvDiWZ3+av6z*oN5CV1w_clO+^9>@gZJ|N90x|$WEUnuT6F&G2WwB@P`koU3K9qQ_?qQEdz!XEl|1-K`0QWO|grxxA!m8Jje#1v`iK3NB0yxj2rvhhDcx0L82p+$F)V49WXoUFK<$B1Di0zlc#*G6B}3H$Hy_jeUDZcC@BH3mAqdXeIJ47yxoDH(`H_qZdouhTQcUEc!6V*MX7<aqI=oSYF5Q+7Y5uR0|lM$Amf2kgt3TmAg~v!qj580J#!6y`2^uuA51f`Au7Jan$N;;W#{fkOVlF@OmTC`4L_c+Ry!XD+7yK|@fiUYy^Ye0ifA!!iu<!D9+o&Q@~y@1pM~5w%$vwpAz@{pW(rm=49R6^v27p9&^>Wdt?dIed%sfzL<DM7cb6_N6Tq(}u}~%aT6MzSVTkfRB;dQVfIkO!Dnk&8Q-#_PvTQJeKT&jPeUAQuYJ4UX^0mLpjV42{R`q9h!#HZZtFbnp5&ZibFxK>PA_=w?JZSgEX<p>lsEy_>fd3Y16B65v-39CsKy4o)_y+;NUjz%|1ha63EpGY68+`itNxq~q6DGHLX8f{#!|^;AiXv7XUI`2#->U-Vo;8SXZAY$C)QV-fJZ7AHIr)YK6mIj|ddE$tPC|YEv5a#$dvkZik<1-b0P{f@`0T4K{=yLeI!<&7k^3YkwHC`%9gC<ss&yKMJ(O%Rwl|Ek!DX?_`qV8}p%lBRbJ>z5I|<!=`afd89;=FU_MuPGhUz#7UCq~`=Lpl~i;Mo~<{MJtEtC^x)@U%S6QaYCZb~h6vjF98u9u&IJfR5Yw%eWYU6?TOG}BF{O;e`4w6Fw}{Y!A;h21P4C}q%wb-QD!k-!WPK~n1zj7D`EalDlcDKRx(l<A4tO_$do;0jd?P%*dftuX5_SV!^-2kQ4hmy_%(cU&rsZA2?3cl+Bn6~XyAUOIK3AHt8XkKk`FieaXFeXB0g6e?QA{aW-aGiy_B-iQ)PvifGReM-*gW1#MMb+)ER$I8%B3Hi21aitxvgw&GmLsnzZ;}bn{!g9<RBRr+kfGdu9sjGcYaa`ui@MnB%H}oYi!K+R@5ual9;mqc~4be558PW?1uw(kMe*ws{@Wz>DY@KIaCdI(jYNM&!2qa`lleuBS7_?zFE6C?DOtLq{ywpOiV(>j$-_(^4F8}^*na%4=bRHfCb_tjJNaE<(C~pe3mpn_su+wi*7B@}{WYT*#R^vfQB&!sfp$OG=Il7Dd35FKsG=o7h|F9ygF3R#F0`ZyGMZKaBB9MttaZgF@H<61p5mh?^9i7?&=eF?V{i7ut9Qg*AD^Q{0O{u@h7-m6*pj*vF#xy&XTE>S7x=PrhE#SpghVti33|k?bf&n4GTZkOh0DDSVouJ!MJWg{m>zT|T@S@Paq=BKC1f@5k;4elOtG<dC?}2RtqaJosqRj!O8q@Psj+e@QZ&`-r{6%2fPd9rPeoX#DuqY0>n&QcFa?X~wAT{ZUA5n68mq5d|>PE;@^qxv}0LLXY8s%rQ5_WFMTGU=BQ>Xttj611|9_xFW&IoBn78T%K0*gRcMd6P_oTpPgmm3VX#b~K<k_P26{s9R45tig^|A+DbX0gI;29T&Ck7*Q07mLvx7)OXg-K;RmNVB(v9E{MR%7tU9%)kC6csM6BBkHoW=a6Pegd4c%BsMpj8T-8tKQ*MxyvfFqhQsHmX8q`Kfv__!cU4fM0}T5{#*nG-K;aM8xu$@KElTzeg7Oy%eu^q6;Q8C@q#>ckt`7r4(eehf3L(}Dr=Mr9`w14HwsxUbOR;cWvEzU8il~1YD>)MfuCb@r;q;dFZW06OIlmO>e83O}Ic3dyGkiM0byE+9@jtKjIUi&BIa45cx2*6@!;l`}LU`l{99H25F1G~PoK*KM6<4AsQ?d1VVkVMeYjMFh(>XvDI4T8}+Ah#e5vZ5bTF3W|vm9X8Imma9#6|aQ=aF;haQAF{BUtnQQOv}oS<loDniLK%3!1ej53{0>(FZNg(DHu41=N}$t8U>6@LI3Hd2~+k&p%nqW&nEPP>I$aK&e{~J+dKGB1hG+ZW?z}h4G(F@)6W2WV9=_vFMj8j|dQkN^~JeOZc*zkrE-WJlch8%EmTjPOdKkX$4?B%DS3lfx-U$wsgYQC%3wbQ~<;?Jwj{{bGvvjH`v0A(&OkGCF{?`&yr&eIeh{fg^~Q;xB5IM!mG&GxRU-O?L}T1%yyaT>mourUcowy1lL<*5sZdP-GV+9AqO==;V-@;SP@`>Fw9j$jer=}FmAwvpGIa_+jBRR{mb8YTIuRe4SGI33o=d0NU$K7a+HO`ZQ?W?YeWL2KDGK#<pYk$VkaOGfeN6zpJf`(E={Sb@c7ulT6=|-{oXVK2K_V{rI4U|0#rBa&yDDFJ0#sb)#W?6m+Ma7DM#Qvwd)Oh>v!b6_Z0e&?<p>u{{=mhrGqSWYm(C5$d8jAElPa~v7!=VXg}rJ)>I;VlsAm4zFjW!0dZ_Kc+J`z)RV!Bp+Z+0=x$01X{B)472ua2s8}C`l@m~JrQnJ?U_vstQt?2m>MFT3(teU5DD$m|i=#?weT~uwpb0cQ)8Af`FK*xFF0y#7^`)$@57?Q5jV4HFlJ8|G)lkrzX4aonc-@0@mvLWS-cFgq>0?pl7={FI7`vla>lIFifR_>cB_}mp4R*+qHYtY6jjCoaogpD7`m|&0bi2GukZk2q_DyD9+?fWv_y6w{$kzxmuAYn1=*z5fsgsT?w+xwE?k<Kk`9WGzOr%n+$-=+X<gre+DhG5rfu^Qi5D5NBj#7>t-3lZ<UkA97MvvjrfldZ9X|LlpDly4U6nu0rAL~AQU)7eurq)%5P=mL_8DO;Slk*1eSCJnj1}o0(wx$)ZDwDpC4|Tk;m{(`h8ASfN5{lsa2%6sSNeXllAcD|@bN8s#g&Jh?dNv)WyX7@C5hYk4ka<IfvESoq%{A$Rhl^RuTs*zN41sVhZ0fcCOw?lzbIJ@C7yiVpwg^xSL`f1e%TxHk*fB?Khu@QsTGXpaJZ}i|f^s9|-u><Xz2okZyw|Z^Uf>~B2bik>@hR5Awp3|ETKV9``a(jYW{mRm=7tX9=AzIyB7Bx?1*k-NBHYndC^nj%Q#HbfGgzv8f(b&-P=&EAOW<GAH_JiC6a?Y{tmDmBp0c>0!~?QaS{P=P@bfnN0MYA%(xuT6;GS^4-vLa2Ez(Xm5Qud#nB>qK&{h!0H;NMtc#?bPn{j;kz23hiGvaV>0DyzoCs1VIhBW|i+<aA6ikUGh_TN3DK+RaaEXehDk(y;*n&u23V<QO=u6hR#@&v*%SsS7OCSWZyMFA6zG~^;Y%@8ssSv1*`!yr`5|7@27nlsH+EtGEq%ruMv#V25TY4#f;zO)`o8V&5l{fQX5Q&JGr>ct4s7buTsV(sM2?gxq(aB8>z85p$~^{+07Fyc(%Y^sRP?FB%^f=9GQR<y~;Q^d%{K5}c#c&0>dlt+7n7DFe=*`5u6W7*XY?v`RC)acIr;HfdbR_euE(TW1<?&fN&=iiA7xf8n*F1P}8&n7lecpIunc)~J!70A}hxa}Yqmc)T)$FgTmf`+ZNu+PGEgLAX8<filK#_MC{Z@C$MQ(_R$yP?qA&t>xtE99%N_`&}l+vmmgD&a5<)D!}wC*$crrnlp`lC`bPL#E5tlFAQ?d4U?(YiU4vXg5q*L!TqnNQd!AwWIPzJ-au$Zb67o`9IY@e_Q3}TJzLE2YJGir*Q`y1h<Y&{OnbwXW+Fom(8WRDY(V8U~x7x(vk)Iuz{?saK1~du@uolT0AK2-!&(E4_|nsVwdk_+>pQJD>7GdrQ?s0`lKbAiYY?(S}~8}qw$fjTPNB1ts@&1`|-2rrmC_$01tO7lbDS03Z=<D0y%aNsF#I!tP+W+=dKgvY}QYUe0yA3VJ<hw3|eC7D**z2P7tZLs77?5D5i?NR<=LvH&z2F{U*T}_@h1?t1h~+w81+KJ<e4}mu=Lp_=q6tr{$O@g;25PZxg6iwaY)SB(#*Vov#W@ayB;2dgX>20$p5bY=xi35(goi`D(oZwXx)f8dF+LY%L){vw0iKYl!3nof&Itg5cb4z+agz;r=dtCmKM%gqJ@UNR?s{G&q<WSkA0zbHJ4@9p9J`LNe;vsYUz}at`#8%L227TTV;?d4Q$rHndNlUWk26Wc+peucN_~k><pa1VqD+zs(u#TLxyNq|L>Bc{8LM5y6?EA?e+$<%W}tPZ~J{DrBCA8^$n})pc4heYTAC+x7gxmGOcShZ#K;xyp1z<WGPgkt|+;VDu=-X8x=Nw?WkL7l@Riyo_6v0>-aHq;XRpsDp<00pUmcfjJf^vFsOk@fX4ki?Tp>&X9sK2}cl~0bLO@L+tcALh$=^*{U-FEFXWXV(1dW{KgT1Q$CrQ%edpDsnd*f-okHNqGT14kxsDEitlC$McK|E2XF8uOlM?Ib7E;<H;07ZE<zSCm;eNnhsgV*^*C{7X|MFk_GFhZPV;6YR$nkhg-+Uc=J*40PgN9F9>FM{Vdb4{AQ=x2hp|}H4h|?ic+a#lz=>6w|Nkig<U=Q~Qu;`Krm37KJwsZz=+~HODA+xVuW;p(x`wwmuR*JdD`Iyz+$$lyev6U!Y<efE#36#DW2YY?4)EHvSY$BHk;cicKryp_kGZBZs3*K>TUYLJ5+Kq=KhP6EKnB8nsw&ks!?_r(YS$8cb69IMAscEo{0gKETUv75I8;}9vG`nWy~SL)5<e%<4YRt72>__~Ik5myH$4DkF?IH%d$y*5jA91OVm0Y3q&Yu5`e%3B{G+v%v6L2kSD%+o4n!Akx?3Ik9zce&JwF1*E61G3*STN6BvF{X@C}gl6-TsZ!VqkO&w2CI8JlIV&FFB8)CQ_YBxV#?O2sghP5k8&3XuEig_k>YV5~J4>@=CDK?I*rx29FZpoZG<F$n-llL2eM7u#)A1(d!VFs%dlV;18cA4$bo3j68eJ|I)v!K2LJt$jC&d@E<bmoKVWboX8sTC#&#$W2OMW(uZtGdzR-QdV6oVAIG3C-d1KxjXbwP^BrJyc?VC(Z|la9~uhDft_L*(~?#GgSi%&<W2w+Jct9wa8Fp3ue;O2?JZ?zwDi_Wraz*X;iKHLq@oy1xBvHouWTtOXZt=S_28GpDb*{zwe3I7*4?2PRr|?X^21tgwXq9?UY)-TXndEMUz-}JNmGy2pp@-3#u=LFRY?Job4o%E!ozv&QNj;dQTY?j^58puK29l*9$8}=SpiBM8?YS};5GfSiAKyjVgW>iR~i<yJK^=gv~MI+(?-h%y=#&j-rsLBd+ghk7EVzZKvSN)w0gXp1waO+O|+IZ`*nB|ocrq_MWwA3en4y<LI2NDZj_!nnp#&lLZo@pSV9MF^$Qw%!t(lr%7gr0CkqSO6)I*jwLBt}5vo9=hXt6TqmKen-Wkx~DH4Y23({YI2q$b?A0a|=(QR<yvFHd7yK2567}4U%GvDG}haF2pK{WDy`CdcBIJYVdq^5ewLuUJ~2p0y;ffvNKpp~;S{25{StA>zx<7J2erDa8>!(=$gT+ReL*Wa35Z)aV0@Wj~_bwhC}!HqqTLsKjjb^lrg8<lz&D$Ui*OcmiW6OvQV4bmBDaEE$t@XFmv`lSMfcL*i$(gJj}Fbs~7q&>7LUz_x7oxn*f0w|-^1c7A0I{mq2y~6D{Y|MZ}0l6|^M!d=X-LBQerw9al>E*0BckPY~PzJo!X_gZE_RgnHfDZG2hG1~WDhDAF-8?pouZQ3HO$jZ+tO0s{A>na2<5V|s0f{KN0%3X{-cMFta}pq?Y$K&Yv9%Ke*=+4Eg1CA)s#DXWdLZP%W`MEld0SDcByaJmpiUUNhPKAeu#ZC#R0j|%SMH$iF@efHw(2fl3%!9fh|%ov0@2hcH(MV#>RlM1Z3&M<7}LfQl0nXlq!_$ugFb1B?1d<CeYiBm|G=={&rwKL)Gqb(p>zT+nG*|(kep)Za$07o(GR26MS$Jua{25)5c_iv&*O=fIty-g40Tp@os?#v5?uu~FAwunYApZpj*kNzpkIq{$-LAd-SI&_$k6n`7!l0MRPT8;Pc2okX*LXUac~V}bQ5233P&sMx3okYq6%yCki^E)f~LdL+*)1MBZq>np3i@E6l>fm9zxHp2f_7Hg=}j~%c(oE&>+IPm6HFEvXHLj!}qXgv%R)ah6iJ4T<!u$l@<btJ?0#4dK&mpv333}46UgU;_IvO*#=Xyr6g`lvWkPAT117(SFt?~==5m8F)*hmjWUhEbVC++$OtwZ1Zmafztj-iGe}K${1}*Oto#-c7ML((FX0a(eGRuwet3&hVe$tB3Lr!tjzoONWmR>ozhf#&SN`Wyl-3cGl)W>)Q#K~_<~+L0uo6*Fz0kSp9|XY5X+CKTUS+lKHek1VVU+P=rKIgJRgs8C8ZFwg#sydPf+RjaZeMO~4>`$@l#wtnd{YVQh=ea@jZ|=?OnE|AXY?`Wg#%QrKyR<S8U{^j9}3vm<;KKCqc1wR2y-@6TO4&-`skl@+aksYgGmuuDQ<|qZP$~cr#)yP6)r>c*NTD$S&_gkZ;LbZQK+yxL|=r93j(kr7>-$cWTh!WZdE?hl5Jx+IBgvFHNBDO-iquBE*cFIJk@v>X^+2Z1;~r2%KQH6U7~;CMdejw7i{6}%4Od2AS3V=6er`?B6;dJ%nRoeQ)RZh*3Rm;U5%`!m(tlr@zpx?2>Zmt+f3Nu3|-w5e7U;(zq6Re%*$$S%HSZ)`Z6>DCng~2qrzgHBSI0*$Baw;j;ESG?vXF?K~l3KPWi5gr?Z%boHw|w`3AR6;uDrd^Yl7K)sgL0w=Jx(Ze#w_gvp14`(h0?Mr*zgO-_zvnfkJ=gLvWg?Wxl+c=9l_cwry`dQXVncJudQAW5K8=Dmg6p74)gP^xSX`*ZQ*U4h%wETVuX)(|NWc|@rq4|LoUDd8Qi{d~lJOA8>BUB2(6R^;|J{-B{P1i#_j`9ur&(-p#R3oAE$lfrLTjo3KQi0KuBRNZrv%x&$x;FIYtwU@mBgN6qjzk<6B+unKJu_nxHRCxxz8Q&Q0&8Bt6O!-|x2C=0ovbE6eM+BqzN#7VN0&ndI9qO5>5+odi#n7mdiB{t5L+#NXZGmJ}<y=d`J(rY+iW-z&iXZMv$t*3;^6k%Q<Y77M3D3MfZq)Z1=JFKf0JSh_5r3%y(#N1_DM-2B1F8D%T)?RUv{%A=!4{!axW^LV)(uyl7*OtS1JZn6d7Lnn6qE=>%yfq!8^6IM8w65+7Pa_EO@+LU{`mF>iC@c>H&v`^N+4<7of22aNdS76NmD97&DZ*1I{3^e!l4FY*8wq)4ejEgP*FrLiB}U@sOS}Vgmo#H2+m+b_%}&<{7#0Bb%}mPWI*F{_i#a3P?c_5Snjgo^(iN|HMH|<cd{gVhq07U<oJ>uYf$VOfzZgdF9TEqZ&ofKuYIT-_1%#dk#XqugaL;T6%_QTFP;~W4413TACpMP;d3^qdoQ293oqAMCRajIoTHALu{K!0J=qWCkNQdkPy4&*>UYizz6x=4cbhw^Zh(C_Hx!IRpbjtIjJLoFRpcRBG-omvqwrrqQ%~e^i=v?*Urz*YkLwTCA{O25rgFFCr>jZydMPj0IDks|h?@o}&18@Y@RClKdci+M6+wL39w^d$fmR=!&Cx^hRy{?%Dyni$7f9|b<@ZEx1!!hypn#D!A5*Nm^drv?i*%72A!8}6wGEGVL$+^16B_)RZp#=hO`$42$jnO%1qk5+D`Ee}uBuBVO&epESmSy6Y{$XYRCOq3-l_$?pjK5yyPGRA^E}-U85e~9o3C!LIgG9QZzXP8;_Tez>@?xk%&9NcI;8NKd#~Lr?F26ln91>|GJTo;D0$HII$}wXr1ek1=#E5wfkue>q{OZ4occm)l%0U2Ols`mHBO3kFWFqjysS|;w@g#2C70|?;BzRu#ddOYl_ezrmV35XP*q@nm~ncUMUlXt<Ie`xl&>&EQU*#HM3TG>C5(J_y!R2d=p6R{ao;5AgzhNun2!bE8y5U2MLAR|3S~grFGUW5BvIp6XD^jZBJ+&!xVtoE1C9vUp*EK-u!T?^E8m8v51$|f3L$60`_%|10pBUqDaax49}vpurBAotK^Dls0@dY!8!eBoAGICa3u7NF#~3|R200%v;1_BiM2rr<3EI1di!!26x{(s&KOonA!jy|b@FZmy=VD)qVPkY=8vtP!@dwf^?n7!jlCv5S(`+@`xB@jwKknukK?CLlI#Lb<DS%?CK&WZo!D#4%yq(l&<AM$>>CI|FW0mARjp!b9dT)=yRmdQv9NYUhA>c>OmzG|ryk*0~I(=2Yi=bENOzGcj1b|RaP!{4R-h?jE`YIuEvb6q9SOHWoF%#q{+pdZq?kur0VB7wb{;{}-6;?61=rYT47_C~q*O>-y5{kwXeeveq!}^>9a+JFjP9A}g-ityt10~>*P;rTK=Ks+nJ^25ua*Jzc0LGs^Z4s(!P-^|6r(W~G3?XZ33Jm-gngbiMS$=6df3}q3Jhma%T$^>D9LhVvs|wr6VS*o#V1G=fMlV?$=rrMnFbdJKk7ZY33^tF(tPVPoNm(;Hyz)ON=29OErXCujb_ZBEV9LVM<ieVoAwDa%0%G(n`R+1)Vyb^WpivIksD8|>DhOL6#hG{B-zm7~+Bq~{RLiNTutV`@d94|Lw=FDX#+jT7Ef+x8Qa+OuDJf0z>S99Go#&y{*ZJNpq&Q+W&>*-N?*8qsx<i~$Y~|DL-a_wCfryfL0}Bg+FzCO@&laNQl&u`oz6UZknc7o?tTm{8@}_S|4hwCI@^=lN_$$9`detFni=RfM_DxGWUy$@HFUj6~7Tu%jpC{d(76v%+4K;&wV~>^kU&`V|xfqU=Mg0t#C@DcuId{vnc~^kQFNc(v4{f$_-z6^#NI#uGT0tdM$oDP&fBwsoAUGUD=+=}-74vuRcWPf&iRCr(F91|hDWsjK|AGhkJITV$@wB@-5Xi(YGk0V;m}Jk-fmr_zsTM4uvu2_5V6xpqWrj3)vS@?Rq?rKb>$(G6M$^-<RQhhmbXs87YmgyMfh}LYrxAUoJ)Y|{R}(ucG!BeRmfrr@-Dk`QQ9l5C!}>T1*8|3{Q1I_KE|{^RKo~%<IOGT8Y*RB9kiZuMqIXu&zGz8BLMF8!&Y6LXm6rn`X9V>%wxe*F7?jCp6khXPrfZ{h2xwFdEM~y>d3~`giNWB7VlZ^OUp+USk<w9sg`-ic_AK(v=K>6t$VMim#c87qgv;7QA$X-4XXSs|#3Gk2QRiE}MF1Du?+)TjFJ=;N3~<yV!V@C)S(Udlf23CPeS<%YY#Us=XaqG&=sIaN=?5E5$ZTe3#f+YjG(<H^Xm4i|=qjHdqA4{G1d=)Y(Ri1q{!m8x-{OuTk^<LrL#Sgi-J&n}5r|VxK}eu<QcQKpTqiwF?7bOm(uSSE`2H3Zk09=nKe8wfPf~_jR5XTk(SRt7X7CuKJaWb44ZCrnHx||FztcZ&?o!*Zhq=%CafAb5%^B6u!)H3MSj#8&GyFRX+v)r>*EpLj|2gQA^O!deqgA^~um5OaJ@oVmS}=^wZ}`nilvl9=dlQY|0a)ow5Ob6pp)%Pmp6-Ltk$%|-8bBh<8aHzvL=Nog&Q|@rC^=9<Gfm#XLW>bQLxIdEXJu|VTl`NY)1PE~RXRSAAsr+X03*b)wo|xS?XCSxgh+8qqp?gSI?L}>v7mem7duI;1sdeFYkh){#Izp-q@Z0ta+O9DdRNL%j<@=sGlwCG*o!2t#2;e7gHV<~xFUyp4_p(613wCRK&;liNqPVoH5uaL0W}E+7){HccOztHt7s${q#iY6HXTXkq><4SbS}JIb^pXp8$F0K9O7AtuIj0tVV<o_RR#z^T#~_iiOQT>tRE@MWHIfJ51Nn!(7^Z7Bsy><tHfZ`pZlNi+(DH3ZL5LxGY=mqRwczhs~SLz^GdYv?m<(RqFk3VY=pf+vW=%)Np}Vf1jYRAKC(n1yVkmc$mO8|0?1OVa-2Fu*2=JPiog^-3>OCq6+MG8lo%?`p#^N-QB@7p_<WdlD?0qtjz#llWaQ6CVu4b;K+c>il#IdIM)Ct`S+}P!ttf`e6@l!>Z}8CX2CP(1l|6T8kluTDAvW^0jD9-44J>3U%!ji5!I^^@SeVDjLC;J00Ismi@B&;MMn(ZdW3}VllatQjHh{-lmj*RofJ#z3YmCo{M~&8R`C0v12qpd?{Ed|#h*HmM?O0P&dgbPzA*211d=R4P%ZUc*YTXzZgJR#EE6v>xESi_p(inm@!8FU#4kVxmed6)zy`i@&Qd}JVcu?|rBp?)iJlZ(l*ig~n*n*nZtlqR@!J#paP08{u3I+G~D^3B?D~e0lH!e6d2Ak1CdQ=_t-uV?Z2^OO58H8j*(#(A2|Epplh`;^}>D^4IZ2bxwz7PYGCr+fET*fETaJN{n=-n~8GZ(VFfsq;9WOBdoQetDs3OCxS3VK*_*#bYd2I=$_m<OuaY^(HUCA1{ILDu+noYOEsiE!pfJ(tRNVG=_>KTSdxq*_a4N(@mm#f@}Yz{y|T(g{ih69%)~<iyyr{ouS_cxp(S5;J{jCEqy6HNM1PV6$mpdLN<~Zjyzsri$K70eV^hpUxrc8?}9T*JYm#v%}_{Tp9q%U6JZO{Oh_d32Xkru!c1(0krD5PhrojO*bA7pw(=08*%=BAofX<@pR6pS-xxoc|=K|gG&FKNAjmWWTE=*7r`@dk{T8W87yTbI4r3AJ;#20|5M9y1t6i~i0@;62Sp;}(y(ok(d#6NAc1F?;`odiC<QCffK+f%oi9R&low=+QT%Ni<fbh?ss#Sbxde70BRo6Vu_b9-RPOs(BKZ(wYI;hSwX8c>Xz!-h^u?6ilB(r!QL;2Sf0}HC%|%6gHTQ3F?+0hJ4u45l*~TXiwa<$tNR{6dLX&W5<5{?B>E|~^$w@v`fNk&{4y{L)i!yB>FSxnKryf!qEPCGgV;efYlijWcWWai3&5}c9lT}NSa|EQmQ}F23CyB7%u}=9_8He6k0~)|Mt||kFcxTS0Q&_|D!+`pR!?5F9Bh5|V4NpRFYfn$buN9fmM?|<!A7l69wwmja<j*TOrK`$w9_*nWo?I_y_`&L3lLyQ6M9Ft%%<yBxPMY6QehE_7^B{V`M8u&9x^;^wVxo4w$(5ZPQ#4LfD_>4S2Q*?OSn0#g=_SKh-Ko>SnJfqW`~%iHSRxhr>50U~QpQ2xNFZ2b2f_o*SJFOnLFTJXX%)*XfZ~hsrGEvHT<#*0QsyD?lYW|i1gMJo=Yncvg%j}$H`CW3WwFaqaQHpDi9Sx|k*}OJ&_FgYYK`A*E~$a+Uq8nEyvLO2GkiBmcdzk}h|DM4C7fv+)$J>*UtK;97vQtu$O;+ES_ed^Ajuy7J_CFb&G>2$fmpF&hsyb+?gFCSieV@UVC==?+o^?Xx7mCPfo$3zYKOBmFV>%0C^Qq?M!-zZ$9F}T_6)smygCn<G^(eer3wW?MKj@em3B{(Y|WBho9WSL0xuuXh*yFGX})zyu0RVJn)>#lE^VgH21p!;RuM-haCWcUk{lH+?bu`~roD*|XWW$oj`ev;l$j{M0s<m~^S%P8u~h-lsBW{r7lRvw<5Fy-|53Le2>I7WTPATmezlCk4l{_%^zX<#zTtL_W3HnfcN_N(Yt=JR(^LtMM538oR}ez~QwmvOc$X4-ZY3vU9BA_cSIyZ3*TFy|^r$+Bx&`v2#{l)h`SuGr56A_E2<8OH>3j_sqP7;91S8h76<gEO{R`}^kxeUx|C#WBg=>dU<n`O#Sp?yvUEi`Cuk^GH&i--r>escUtv+zq?sm_*wAcPQtxa{2k&d=!iStUEv&?xrpfmB@?ZJugf+C0PKo)94=oV}a!q{m3jtnxFNT?^|QGLFe6#)&skRpN3M#vI@u3yNLpu;evoo06Pp|{|D0A^QUuXX}U6gY<-VT7tq4rA-%ahl#xpcYsZDDJa8uMwYXOu(h9ZO6Hpo$id8{5k^ABsV8p&UajQ06>!xhOID&0B5(qIk`p>IN<;)P@KR2Fxc)8vlVJzI0H5b_!McyDr<<HMP{q~HqW%<<?y?=D#nwP-8R1~``H$r>L*WqJ#tqw7K;+DCol0jo*9f@3aO~x3LCNl?iw~rMI0&-e&W%Jgn0K>OtgC<#j+*v52ayU>D%IFZVmpzlR3TTnnB9<D59)`lvo=N4iWnz#(8j>hEuaPu=e#4@|0|cVj~r4E;mfovP*aZ#@w0ViEqP{R{!GlClBo6tMgjCK4wFiS0^Iq#s2ADI%7cPm({*b5F!0@_y@ZZ@oB8N8d8^n-f!0|fZ*Mx`yC|`rnSW`fJDy}`eqDo#I$wD`QRiwArm~Ny#ZfCA*a7`hAUQ4aOF9+rPi#L&c|p2?>7px1tG6!(R!km{4$AN@GER?hpsi+LL%#~YQ-BZL}Iub7tz?ydDPOf2yf?4LgW%_jRaUvu%ffj4H@YiS5XjHQ(1=yEW|q)mv7vOer4^{o%oCV<Vm|4yg9b(KK__B7Z9%2wsI1jqJq)E*GZ?qTNddEJ*_f#@CTYg<R;(RTj!8-SG7Gj0MTIUtJ}jUT`a14^js=+Tt0;Q+q{}0TM%4mRTMb;L8xG+*^pk?-+)_K@1Mgu>?F1Yf@fCdD?-TliK}PI`B9JJ$oGlhQxQFbL}i!ED5v$Lj&JxHf>haaeI6Ck<4WRnaFJz=3d1Wa1d@Rv05aLw##AtMvLX$TMHe!O*Gf$_wkHc?ptQF>`hYOApSnk<snJS3v}pmUKbbsA;w%CQvR&LlXsWL{#`RLhm?0ByUcfnOSS9shSG9}<I8r(eRg80wm)8fm-@2<5#H0|tEoUi?%-*<FEc`u<WtK1f#g`FOz}9R~oYbb7Q%EdRw&my?DAv<(dGe6vBXd=F+UM+d>O@dW0ZSf_W5xh*s^B*ZjFqody&}yES?YOEWa%+se*{(>(A#WHSk$vSaKxZ{XOAkW*SAr=mu}J}QGAtO-NzKpA-j41qVyOGa~XQo5q>GV@AeSHT3Rrxk?&#)rjQRxSB>Rr&0jPAO6pEmN`Pgn%3jlRW7+5QC@hf3+*<HS#6u&M&zBKT*RGB3AP_A&fbicOgjR4|Kua^p*hxC@+%k>$eeTV+=}|LI(n`oyO!QAVnt8~3&VC}PPRoOy0tp~saYph2x<G2d7Z?>|c;Z|)ix=fQqtVHjy_wkMz?PX|R3e_M42bVmPbTXEI&d(Q$Hw1*1k9Suz--u6nt3H}6M(8>(k-p^mgX>G$mI5f)c~x0EE$GQC$Eu%3F_d~?parb4J?4ofXtq|^bJuQpeM*#J@WqN>NXUE;yxUPrlw&sT*M|r2B^H)*I9j7jA_S0RC;+f5A!r>XZoG5U7h3RDJlwy05%i~n;|I4VV655P(?I2d}?mzPHbM15Lt}yZ5!-tw_3|C59I5sC<DKX07jZFMO`NBD3XBu5D{avv)C(=a@UgmW7nkLzN-0vzClVw0oD||4xbVRx!Jh;N1%n|418`ZQLAL(wf6l31l#k}CIcQi#&1u2^~KJ0Pd2ws-zne2w3T@Vzxe8EKjf|tubOnuYPbY_+IY;QztPU4`|-yR%YP?2Tbx(JNTaU21NjTT>{S<R>AldS0;x3d^h+(e>w<f;YNyq$d{wgy97y+?ga|-9|0E_?!>UeZhO&-8{47^97vFm#od}Geq^>2WU4-YDqxXP{qy3);C-~H|;Iim@vU5@w;@WMtN+<{<U4KS(JFF09*YGK?!`PHN%j*gp(soRTjBdIi_sW2z{<kyHMA*mW&^F)7+BjZ-r*dX3qxpm*RtlIQCVP%*%N(=v$m%W}mp8zKz+bmmSqfR&YvpnfA2|}=G=zitup~*N&>coXcU_QC*zoMN+i!YcM-92K{U960SlAA$8`9u5Z7i)SdUW*oa%guxt`J#3t)zl-VH83P2w(=2O3!K)GeJ9)E<Lf<N6chQ8!Uhx=wq$dN_xxRe?W%?sMnYWyQOW7KPa6frG&%8w-eEn#JrWh1HS{jA<gb`V4pBYB3Ue=&o{iBG(`Je?3GT`U^XZaglaE4B1_<RNO0XqHJ98UcFrJWNB_8k={0bty1v%iqIhG#9CG(&cK}!akEDa5w|p4Op-+5^31b@DmS|gQA^wfwS_l1N$%IuT3Yf$n5Dv*wit2E>f=@TUSP?gn=<6ai-`K|F^_M5Z1XPM7XIDvW#3>nas|c4EfgtbB&lO-MY`<Xqi#^P1s<O^75THeZ8q`qTu0ZKX>$AN9M?4-+A=~)^@<hy09!<7ME)_M<RScm0Th~TL7q$mkDUdZz-F%T0VWmO3;fC4$rj0KEZnD_hgUM`$cZ}b>J#%L_g%wgi=JHM3>WIx~r&~G+<`7P%IE%0YH)HWS&V~c7^b`;oAa!d7wPpb7!0_kBiggl}iU}<rI%(t|5cDNu@w<w#Q=wU&6OaKeU@V79DZL4RSY7MSE0K9U5ee4^%Fhx`gM!z#Qd70SC5otwSIGi_uqZgDso*C@gv3ML=n0}-E0Sv;L$)9rc;VUu)oKp%VgcX6Cyl-eNLY%Q*tG~-kae(?w8JB;vH^iR66L6gwE5vEgZ@#4kH&qG3&)>^>9(1j@u4O)zDPxf(1k6O6S(D>F{{KMM%p(~ZM;X{TJxn;s0S9(M2)Q>xmkmGiLn@6ld%=)Bg1ZF!G@<rpcUs2k`U1BW_G-BJiw?2DQFt2D8Wb$ivm^*vr5BJFkNi_Qsu0glg;mU%gvR_15MvFZVk|lm4r@iNSK`4r!1CO911ar-K>Z^+jC1^MR|h8a7kSM$1ubq(7AFbpRkKQ<;hk$I34Tebwfbdq!<e6W|-eXY=b{H0YI)~_sZ*8W&2ij(Pe-&ePe)Is4Cq2Z&?Spp>?;*iC9<uC8xoL3U?i7<<jLq*N_8@e{fM2+0m@Ejhh4tK~$N7wls)r3@+kLUcG%Ea6NbwvW)}9j$N%za%slG=ZKLDuDE6`3)D8zew@c<2VlwS3yq?b=i`9yX#aHlAJHRy)|FR=0MT`5j4dCOz^jYQCjZknJ@U|URM~Ys9?CX^<4`_595&?9)XT3$9L-F(d5ncn647pzo>)qP`!ot-R^Blesx&lz+0_Y7g%v!jnz%-s7?*QM)_$-e>Io}`%<Cu}nEo$-^b}l3Gsf=OFS7)^3biX$eGYs<WzXTWr)?V=2;@<4s!95`15dtFSzk#w!N)Pho}~>t0l~a@>$;?e3>b^dURYNHJNgu!V%pwKz=nJd)nY&=V?7l9tog8b63am{oAM>L)Nd-I3oxIJfqIJ)jm#4?ywc*%FHBaP!dDX?4#$h#E&!J2T<wYv#<IC=agM=p?-=ukkJY{$9ax)~ix+&dnfj1Y_bcb#fQvD(LUn=R&vF>v3NK#Z^7*-nC=zhdl|miu4VJtxVYeLcO>kW(d`Q^iFb}PG6Jh$qP9OjD4{vmI`$DEe+{t2EnakORBJ(iZJ8{v|V4R%Z1-~-j8{oTDjGdpiFJeC60x)(-6tD)iMa`fU0lb!r+F~pNNsAFT!H%<hN7h<7Elveq0Vx>FWpNyLz89hm1n~wAT>kab7=<q&tyV-c_2_chq;{QGeZf$4UG<$Ej5j>pu?Z%2?Zmlhir$&QGcoA8a$p`S>i%m$T7m<Miv%;K>m^Nw<K65NApbrGL&9BXuA8m6P;6@yb}FwNS;h5eAogX5p&FlynmOo14^9$jVPPA_>R_dw<nITg5WC0$4z%z9n&X@q8*oWM3ONuc115;dfI^n)yj>9~E0JOC+y8$<n*ojij{*18qp5HqytuCnFhF?J$xKmpDlQ*sQ5iyrG&*~^tCcZiL6PlDTES}2<)d#>0!)IauY{z5t1l}eL^H_H=i`f|(Icm6!YHi?$3Pxi5W~C>90>gC(f^~ykC`v(Z4YuT%en2!Gm?hMlTLU9Md-r<1I*^ap?^CWRk6?#Ce8^pLjP(NZ#WV{7&>+#!_COjB(8O@!kW&20>Umr7%S1=5pe@ef?+h(3>P9k4u{zAP*=)*00+>hwhmK@*LqXAAtvxsu?srsurLzINO;W?2#Pd#MmXcpwm}tPGr@yKAYcI3{|Bki!9NF)>C~d?ls*vU5Q>f`%!K+ag>u=+Aae;hHw}w$1r354E6#K;S|e9vD9>~S7p6gTsWBP}6%H~G91s8v!t*SYlVRgwd8a)g6IMjxW)gx&>=-J=Pe~jT7MbCBm<|AdK(`1Q;0HGaXauJVsT<x=LRqCXE-zTI2!2~x)DccZ;SMnZK4dNMLDwT8^FB=2t~60gHxn!kdZvdnN_QeOQq~D05}%AMuf#eE6{bjyUSs=a?fp2x8oUHW5~37Rf*x{vq~f5s6A2Y(@kAuf(GL}ZOe8_f^vJwFWfzl6%&deUG4k@h(-$?iBS?rn4IOFx3J#IYcr{Q)@Sqjk{MfqioBS_ZS-TK2i+J^WSP@<heR$!-$ns|tJ}w6tyfY9Z5D^B(l#|8;<(afA^Df^kZYX56=f()VhGV8TJ{BH|5R{GoY={vv*z9kO7UhWAgItJOwn<|;&(xBRNGQ}_2rWmML<po}HdE#FA0&G@gL>|1;3D?0fxwWR5YseRV2Vu;#|aeAw+H26aWDL<IFV4z&31J|&y{)&`5_Jy+p>8O8Y)KS5fu?dW`<aQFU$$iixenWCoD7-X<_0V?%_+EjveN7LP{TPRNlrkCWrB#hzZ1yReY?TGZWuxu5if>GCvbg9KvNE=wLJ)oY-B${)?%I#7LB3GU*2r3iN~+R|aAVsx6%a(a^FhwS+Ma!j+o*zBm>dxzDDorkF%@NUzfV!*U`R_)|Q*fEW^+E%E~t&l*Qy%Z}AOIx`xYhzu3|W2Ti*olDT?3#f6w!ye1XN7_DS+6I$+rnijPetILR9X|=4tf45X_b?8E2Jhh!3ls5}`dC-Oupt(j5fz593TF6ogc6I($!fQifp|`6`hi$+2!?5xh{_9%HNh+lMRjJGgK)IY=-476Jfbpu#dt}AX2E>qYeEefu~2AXy_at;(@?E%tkXX{Bnz72&^Op2iatSv5P_2{GY1`wn8;_C;?SeBMa(S3PK_5$OJnNJRHVx4p*~@SI8#D}rC1Y?XehBDS|scZV-Ruo5pSVI)-%_lwAQEMR1%j7euSTk5Gn031&JIa27-OiypHGziitDspmvceIF)qUjhG$Z!%QQ|n$c84hzIVoFwlwsx(G9_<4|}#ZrrUqxh9-2b1fqxQ&1y}8JR?kP}2!*pc0^f$3(c}e`I_~r1aX3j6@R{@+)Rqh-caYq@2jK`rj%?Wb0I6!bwEZKcm{9FbPTvi4fhyXDV(43$n?fIguE%*E{{9{TvPh;y^ILm^gf|wdofs77b%Q9U2q-($rZ^0x68>LugSYK&JPw4iXuW?CA`J5e<uUL9W8u0$+(vLA$uXO>q7Q)O7O*o;6<QHhV?`BP_|d{wNP6MX_s4{8b95OPK8V6A`pEmat=nVF_!(Cx(a-aT-Q@_xZz{F@k3XLZFbw$oVX?Q<5oIXDqdl{V2Sq=n^*>A{vP>@$!siDhBHQ+@D})(?|GBpH^sNVe($O@Udk`3HK}!8FOC#73n7-THp*&Blyg=jUoDh(5qzYheMCUV@nLHonn!&X_3g=%2fqQgnL#Ns3{06!E8nAM94rz;Zf!CPULk=xPn@ac~QkP^2aNI5sFVkJCreJ>BGJV9@Qbo#()P7il9YQHBcYLDelYpLr5JXeF)NnW_faWZ!;7+EXs&bHkq8Es-#<RT53UNs<^9otnqCgiV5!v7o|*`LsGs(LlVvq%3kn~BcG6E{2cf&6j3gbpRh-JhUX3k&3`{O+(9JzY~ebHKQ+Zd+J!ZXSE$5{tqj}&^TY`NP!J}CkzphXt^u?M6v0Q7A(;owqf(eS3YEe@3~3l1LqGyR03ZMWz}Qd^-~2V8AGN(9t!3JTu9X;R(17hd+`zXBS2c`PzWJWsgcl+j@ZKFm$CV~zfG5l^_POblxtaYJ4GI?C1BM^wq{hS0$e<*64jC~T06L@A#Tf-}x%RrPv$ITH#fF4lngtDH?7L2QsS$sxxTp=V)ROI-kc`+%;s3>2f1VE+K~g-uOA$%|Qzn#HoJtLRy5b3MV^;eI;Qh2vC}(rxryya%2eNv<99m`CkyWC>UqT$B!<6DNS88T$Pa6yAf+6IqC>M76f;`yDzS>bpLpp9#nG>!SD-@+zmz$U9l450P#STc?BYc=+qB6&gghNXw>77a5z39}B1&AN0$Oe$hfE6r#;yf(uG;bUDwl-Sz-EzXyTo4?hD%zQLM$%0jF_eVvaOH8U!pV{Z;LaL4vn)=WDAiw<W+E%E*9{KgMmJP>6jqadoqioon1ea932JGAatEETft-;odm!iLSjdSnp*^Hg<qgjac*`VU@LoF*bf{6F1<u9>#e9bE|L~vt=8A)w1dJRUrJOOhiUFGxw%DODJhG>?Oqp$8zHDFb0m}vR5n=u@rTBp2V>$Km7yThIX!-WB^kf+}xLNC6^i_Zl*n@2oH|)Wu04P6eCpw(q$gsy<S`qy`My3Jl8~Ig#r5onA3je=v+cg?d+U1j*2@dg3gCD(-(>AmW8At6^HesC#lxP9v<d=y&e{!Q4Kn#G|BW(0WCN^zCCrEFk{A3TG3@s_ICa<n7kf?6kGLquY%vP}0!cdu?!`W<Qg~)H}+`4|`S?iMLVJuyS6@+BHnM||OCln^rq24%Ps6p2|D8x?ZKF&wr9hV>P<7|??0Oy}~aX&;D{^czr`Dt6BVJ1#{l;QEJLTG|-H(Whdh3+7t72>Z|jl;IaG|!H_&X{=jvDKsO&@3xNKY5#fL8hZH457k(HacwuKKSL4f#d?j#+Rf3M8&}jLw6q9iJ%}+S}D@mcTKpIyTj8&L<Z+-K*i@E0?q0Qc2yuuN+&;IYefh(oVF<Mbtu~0p?1(O-CU;o4jSFs!Rm+MWp`K=MDhQ30muh^5X1`NO9iH<w4%Mwgk9Lji2>^*!_OwaO)_j40IqBK#+cl1S1Y0rfCyPqYU&1+J99y(6RUQU+)&w>gZRZs+Is0<fVm!WL`1xO*2&rMlHkBO78F*z1hrHDR>a{~!1}rcsOM94KDRLZr|2&Yid(qhR1g6Suxp!Iv_mdl4{<tW_E7X}19uo;`qKjOPmN=M6HXBXez1-^cM#U)veKGxL3CLx%iqC^Z;*t8J-^BC+D7FCN~%8hxsns(|HPVdHn;44l4PO)GZMhy(r5U88vDqy$hKvuaaWnOc4NO<GJ)1~d@f1C{}N)P@y9(&Xu>HeN=YX{!ZF<_l@E>R4FGN?UT7yXi1kS4wjKh?SYwcX6!<)f*SG-|(b3og17Ga9S9!(Tg1zdivLoBTL#G1ZlX#J;DlcVV@rrqNIxMUeyQl(A1pueRD8ucQd2_30y1UBu+P@o_n71z~ux>48#e0nQ{&?~gn55K0OvR!N-U}=t418snoH~D2F?e$F_E3TdO&TrAPrVb9t+rqg2B_&Z`h8*krw6*gce5y>05;3sq&$RPkSks;(tf&UV?P7fKcz)*TiadSscjkqFoAak)#|A*cE1z3F`Cef+FxAo1cnXI-IeEPXwdns7zigiP=&0Kclu;zIJROueQ#yND4gDN6XgDd07dr4HiAuR#5b321TD4fCrCOBKuQFKzYg@(8Xna1(yUVFv95&_ofifl){qI*t0t@i2hI!VAt$8C)^3clDgIOLF(h-1CX;mdz3S>HVE-;4Vsyh8niRaZK;WPqd${O;cK+Gu0)OIL5iqs|q<=eF9v#?{*%$tzrC_7;;=g{(y|=CzEitQB(;-eFAoQ1xdMLry*KB~ylo@aK8-86Zf}@&)UdQqd4G{YS`7FX@XkpZlegCC{a285T2_W~f=<ThsetW_KW*unWs);3|n27!d6a+dT9LCL0wNJ+E1O$<$<-GD`_XTQ#3MlA;+JTHC^{UGd+=nso9g>0ex+wggd2fraevA-%Kn@5_zRFm25vp;55j8HqJuIgu!vZC-FB(_%#HP7Q1sm_t9qo2gaPOr}v59CCq}4U6-<jLFm)srZSK0JIP1RK)FMqi8Q*Jnq?rVYPok)!Tp@}r?7hXTE8h&JbP?Pe1AplQ2L;q&I+)<5$QR!>0doa21l&e>&AlXcq5B_u@4ec$h>iz9K++uz8R(|jXTEQ{`a!=D!Rjx)gdGhcBM99UehD$xsoF8m{xEX-rM-Jkwo@>Y-{9!bAPxS)wsB};Yroy$7Sr_!GK9U5r-i(>-o#-dG8vQrp61l`UmkCU)0->sYpz)6)P20agcgwx`qdiw=@HEbds*-ro^zd#ZL0c6>Fm#4X{OD>l?DDLBdbJO1JAouXv^GVUAE;A};Yz>FUfph;F`Aw4znM^r3#SiAi-}>NFQ7&0u4)!;x|E<i)HsBxyafo1tmc+ROm-fU)TJv{H;mFjbk(H329v#1u5f7PqRq?Q!A7}{{-~S}X%-;B`XRdP!`7)I{kRO<OgzL0bsinpV0YTiTQN`L5A4hm&luN~1q<hMNW{VU(+N<7--aTV%P^j(q3>5x<``&3&R^e$1?3xO0rx&1S-9iOyK&|qgy^z}j{o<PRCMIqbL`-Q4anKe<(S8V!X<&Pl;LZR_bg$Qm8B8O{0&zrqA9!-)(wJvZ?)k0yN6=<p{m#RjaP}I9+fHXns)AW<^{|YeX%2`9`>XJ5!MT9jv8^qSH_BoA&CfsIjQ#aVr-29)m04Sfi0nYF!Z(&F9bBqM^b?|fqT&blqYKz(fTiIE*)4iEe_t)h!-|!;Q3Ut3drR4XyHFa!D<_C;&l%la=&x_9IX5(pIXs>I-(Tu>$~@E@S84G&fKsvM{A1^pu~i3#$IBfYKDZ?<FZ2lxP3sbfzg~j4!}P}CqJ8>y8j%}A@3L}A%YtfJt`+X=J^w)?6IAeD!hY<m>cvwbpVb~dGZdBNv1-A)!?gbK733OcVH&?7j?3qoXUg$^x1Q6bUA>RlqxXRQohy+Y1`Onk1aplsSB&`Y=e|-+;Cna(Sstu-!J0*NRSX)TJZ(c5CJE^nD9vyZVc3)-`e|@aV7`rxdJ1?W;@~sr1O^D$Wj$9I1(bkh9aTuPv8*u!9!_ymY!GObm_u}jO~_~)1lj3RI+>X$Ey{&#L1^9t=5UJ<<jieF}y-5@VH1?6LS4#+b(3q2(*9nBvY4;?A4NPi{`k481<?&MU>DX?c|bP&5IXBoYN)dAEIKbDID%-MU!w@BXD3UkW^h>hRXcn#|b&z_#A_oYH_#W+#O+w`+VV*W`)MwPSlzWmx{_7`y(`C0Z5k&lh#ol<b24%>3Q;t-?W6!;Q!*}OKK9Bq@!V`2k>|YgCn06h~GkJd~j^?)N0Oxf+;L@!=Osy;8jaU2kE<`9hBm325N$c<?54l7@o3dkU@2tR&<|MkWV=qWJO8z0kv2%h}P=kNBG}XoA8Q!f4f3JFs45;$IuKOIvxb@IT7nZ7!i4iEC&e;_jufqb$=4I0XSAepWRo6NPSPSCO^bnWjI9TaUpW`fBokXw_gH+5U`MDU@Z;a%~lu0uXM8CKsZpo`X|@1>MB{kZD0$l4D%)}egqY8hS@~00pkOJl^~q3bT5bzUT_RMfe3{ePAN;K?aUa2KWKv^a6E{pMU@sd?HnAD7o4HQYchl?Y;pmJkk}e?LO>t@qwyoG)$}$~V8Z!&BCD(HzJ{~q6Ynaoz(1**n+a<4{R>PzK!H4Gpi5o251yB9$N;s1YAjaN2ylElrbsrRZ7>TTNHXx=LLJxY7+@2;5K+;jNvLAFXDfG!MA&>LgfWt-G|wVY-BmVv7@^y-7~f$Eb*Ck2HaR+k>1s<q!d+|HU@;XE)*3nJ3}D1fq39xJ(u1yHC<n9<P`HajLoS4=igoH!GhzhO)JtcwUN&yuQQdbIet|=&<QkA<D;|G<YzmO|hxo@EYq6k*!0Uip1GS5R*iqFA5j$M<e}X_Gz-Hpl1d<q5@;0m`Y#opLr#LgOGh5eOv1?dCkbw1Snn0Is)CChX7a!7XhxR-hu<CG~_*-2RemhYe;%u9J0-Os+87;V>i01ko-t;ah0^0aJ!Uh211UrVxi=`Qs5AKrK^uiXyy6?3ij*C0ib(_2EZr9-+#>PV+Y;}@e@k(fh1aQ(mIS2!T7zAqtHG?R>DAMBo{}Q-TdR*WY8fnql&Hbx}fs>%&!M79nP~zY&u#k3jPa{QY2{mXBp0Bj2hy6<DM58!YVQadfOU5s6jvRU)BJ|Id0AYyEu{bv6X=u)?Gd2WqvR&`8i>^EXTNwvo<^2V3IwM5-FwlBwDd`uqpkg1~J;hLj6yhRV0tn(2{a<4q!H$c}yaW|pfVDb}i`I-!DdZ*@&N7yU+GiN!!Y#rrw2Qw<hYTbcdpdekErx_}P@SnjD*b=}$-EFMes2=7k9ND_^JI)g+hH9i0p5d2k@Q$C?hYi(pe=o$fstnz5gIT>2^Ru+x>k}1;4Crs5qM@<_2qs((V~9OKUm;o*P!W;j;)}99`^=3xY+9j3Z!J*o&bOix)z1C61xu$I01x^GkCE!qZJtdIPo)!9CcqV#DXb}5;7lDvKY~%fE+ffd>$ukC69rK=ael1LT1ICX&Z2et`&~0q#S?0UrK=g29#zIw|4)RU*sQk+>NAQE9KT##-cd_xhTy~eF0<a0@bKVeWch>t+_J)R;-<9j~rTvA2RZ>S(SIz(Tu6X`I<xBy-Ki?Z=uE|n{cI8604a4{1JVA=AJ=FCx#RjVD+5*YQpA$7-<0%Nt>L=68Wc&WZPYoSq3qAkq#b7c!|H1q*-8fuVgY64#F1uQEA5EYx<3sRz)CnL#{idmY9v1IjsCxPZqscM*tcr?m-dF#f6y>xgE$#t>-H<l&w%!?WaE$(8__rrZ7Ll<ipg=5?3YJ5w7lkB^diN1ey@8l}&B%5@o(kw9+{sPB0SV0}dAIW*u*27PD|{oNlnfDJkp8r&&3;_ol5CQ}4^*v4m3m^eN$|8-)fPGnZWn%)(y%zwAi^G`3`IOvIkloy_-bfz1!!dxZBd*hVypVzdND&}^hae*xcKumLDrs&{*WUl~x>;x*i>0;&Neh0b+LTRpk*p2YH6ggdoYX|Ro2+Y?Ud-sAY+oj^uX>+vVPsqyeI$4ls=5zpAprc8c?Zxne<MgzYdFVHbk-5H-F+)R{-0MW3zHLnE~(MCic_y@Wbx<ZfYmbJS8ZC!VxVwksQi<Zbq_r_mc(+v2vP}W_D-1l|jC=~}94=SgLqO`BZO~;0!Ar$-n?rZJPs9l9=X?}xkSTJWyVBe?E$h5?qpC}o=Rtp^w0!1=5(=Rr^)f{TUY)bZyhdVtqF1*tX*_Nyw;QPNbg2!XFQbb-wCp8||vZ$CBAeK!45*GlkJ@H;L5N?*ov2_Yqa>I7A1&@R!Bvn5dJB6`vArED+IhQBq!g*@xC_^kvyA(Pt3nJR2bS`+E#mzUF_K=4l#9ueT(YE3s|BM3Bmq{Cxt)qQj58w6!WbcD;2fXnq)#3k|f^{e;P3TkxUSD-@kwDU{A$nhST0-rAlRQE_iO7Ol4y322P9Y~h_}%+pi9n#H6K%;ej;1R$6@Mg2YBEj~)j{n%*fLT`b8_1o6ew0I|CO}Tq1rcJ*nA$l;dEQT7p*OP?g?*(_0&GhUo*U?WiVeekamvc^lv~43B~e)6m->SVD*lZIf6nxi>P73UnVwY{$aoYl@=x~N*&4?{7mlmi$W<3yWWZlO_{SfOnd3Bzjm**Ck4`o?5XYEDlTF~<(qaZHd1NQj$>?wJR%Ckq)}p8ua4K8^V$l0yvTk7n?}w!^~*2?i0<ZtssZ`ETh4veRuy;PQKTTJmca~~0JUHSx-w^j3eBzVJaS3?wyG6rM!BHu{&MYkcD%6qD)DIt4qWPwm76*685<C?n~|pw#MGm^51?pL+5ZEVA~%Y&6aYJ(+9Dx$Wx2H-$0{b3V~xrNcm<&bj<r-UXClJLUBpyH2JGud_)icoGGcxGDDRi9CG@IXIRDBL^!LCyY)U<1M33jVT*6eV^_M{IX5uVurD0|k2>-lbBQvpSa@IA)vcVU~HuHU`ORbm)lu$JXrzEm#@ctLvy5tT1aq~|Xx3U2JLFWa`!h8DxW}h#E5ACW-uuqAsA;x<mJigE}a>m9;UxZtB7q;7*cThP8m*0&s+QaTD<P!{`wuK}$Y#LTNl7$`k_*~@0*g=-|_UA~eSOPF*En}bG5%HXv<OZP~Qw(DOy5ouG`%?B;$q`9dPqC)Na$8G}1udR)9==XFH*;ecVNeiB>urdQ{0XC`c^~VZk&_j9xLDE$Ls08$iq*C^7|2zfd{g3#?8dk_cIA=@02`ObG9%L%264?0_P)$}n#k37Qs%G_dcW~<V~(A$;KMoR{d{4!*{c0h;Uf6w0SDRpTbh4n#JY3O6_F|<&*wM}Tj@1sBJe@VK3Pe-`a7ad;-==&pYTSL`^0_^j_hvPMwF@2?lWUEPukoCAa8`qb~*_47pY`)8gFw>IINmxwJ}qS+5rYE-N5=6C#IEp-=r3W<=Uqkp-H*?9|^6%_vKNmQZ;KfuEMD;2a2Cbq*uizdJYFn7Q-r+b)WR`MJ`mwn>rfQSfRRsKnfeyJRKt|wk2q~)aFrgP=y~2n(qVsi?QM-=sMz3GXaiWq<|Obru_OL$xnlqBaDZN+*)Zl95(a2k@MFFC|M=xLo0PuT3uiJZuQAi7MW6akRpy%F!SwYA$6So+Lk*5)^BbSDP7yu?YbCH#%-7W{rBX2hd8;-?McNJy|hXW*KF?@O0g<daj+0J_%j?L_Okar`*T?KQN^izs(FxHF__V7wN;%xMK0FU(Qoo6JOR2S+4rv-n|j4sVdDZC!dou6<mEnDzy+zY`$KWZCK(^V3x3Cl+8dPXN7g~Pk^29uAi#u!%N@>`(?y-Vu;gy;sm*Jxk+}S=D8vW5BZwWNE<j*xI5@~tcQUdxJrCk|m>CX=12cp3wVOZgx7@H>unOT5ljmTjC1`E~?Yx)k999F$Xib4phWYn0g{prbC|Y@a=%WxxA>3?t;2U9>uT~vZK%4b7WEOxCGeh<9eDl|u!x$LRCC$Da({N(KaNBjDj3jZ}YN}e^C1QO#fKC$DMt=oxBKs1;p$kaSu1aa3TpL;D08}bS;H3-bN8_A3I4&_Npu)ck#?q++_SXmF8<CL|LVP-LN~@)bxF5Is<(%5wUt9SlPW4QnHvny>UFQM*S~0o<U0Y3VBFHKh68;5uWT*{6k!G3cQ5NYTI5Rf10A|41V%Z55Cn>pxuZyRn_@B<v^w}R;C=c(N@$7G>^waqiK^re7LEE+eg2QKN+`(yt!_h8N)R+83Hb4s;^3Kw@o?<FFZON9_#1V##a5!tR@ytbqn_9M&Z3CTH3z2sTPsNQsHY$i&)yqac$g~!CtZ_5dTQEFf<X!Z|A)$@3c{B^SC9VYbZWu0w>Ew%+a~Z)6ZR1K~qX&<&+xySG2(_W11jc^nFd1$FsxB!ryA3Wgbnd5&xNtrcac9&jZdekYZ5C9@^HX)hZ|1-)-M~LB(kLV#yxyxdLDDJg=Z*?^P6cUECF8N01=ryE%grny@F8fa44dr<mG$uoV_P5Z+(f7c%P2l|QnrZxtAGth8hj^MN>#~{HiSXW`6yfm0a|qI5-QNpC>`_Vm=F9gB*B+0@WOux9g};dozBmdWH;HPNmP&NO7Q?+HNf%$9|0x-Edd-B3)>_N5)3#=7bs!aPZAARi7K4(RLa$>pj}MLR2`RCLssP-TIWj0sZ`-aV;YR85L%ImnetgAiS=v~q@i#$4+^7!P=Z0h!|0XJU@l0YTl@-hLF2?wm=DSSX)d;A+s?){17;Hx4Lm$5JUl!+Hqg*C2|5XmL0oS%;bHau^Zj%HVM0BOY-m(0WHczSYr|h-Rop^nFos35lwn9}9@CA;KHq+7v)OnkRG2R>UG05Kk2AO3bC+jtu0`CvS5EwU&OKNB#l03LG9&UX_FlKS{En;6z4&Y+?yv23=I_L{dA)XF_CjV}{m6^^*(=$d9rwE#Ir)A2zZDZ-Gu5wiJu{!?Uy7=Dt=oIw>%PnPe)|yZ^Kjj92O25eLX-D?)qxeox%Y4Lv-2`-ce~QI@Fi#;DT#LJ+eN=y&-`5d^K%?|boTT^T-exbea&`zX_s0v)2fZwT6$zbAd|`1#`bx2EH1lBxr@fSEpNdbD3FjQJ@{0xuwHQTf<u|W0E#pQp(+)_;99Nz_}?ez+<1Ne8)6qpBwP46ivg7c`hQ#~eQX{Ybr<$}=RO`9ADiFv_RTy+inUf$4mA%e*1emlq8-&<8#PiE9Z6XPxUhIgdx@A7?rUfK?b~oxp9RkdCB*n9nvqZYaI}k}s24vBB3VK<RfM=1W|$5{1cRharV@3CGHFFBlZi4D5oR`t*h{sV$sZXX&(T>?ch~75u4cAYJOG|n&Zn$9O_@san9CdEFodv39JUFLiF=beowV6(C`yP#2kNLxC!xZMx<s&Y=n`El^ycF0Cb!;O44a4#AHjLxJcN{o5!K@~Yqwr@neDx)DN$?@JCzOy1tB^hDxIqW>CB*rK$!p+DQ!kOax*I}kq%1gkZfjph6#qDXSSw_GGwrh4&y)`l!P2Rg)ELKxk5;icvDJH2x8`CGIsJO$5u0EavjP=_t9~JI+6D}S)e~oj&3)#8IN*5$&P&8)@;p+35uuq*kp<#4PWY7N8I(0(YDxjlkd*eBaVz;=OX5vs&F|RZ+`3gF1M?)v|F8N#u{urE2?K}z$iFen*tOE3Q#nlknwCJk%%Il^eO?jBHmS$Zn-BO1{_^BDbtgZL6)&JlhvhE<i$p0u)f&ucy)JvFaN~zt_BB4s_+y>9TKWN$qdA9WFxYR=mXPIQSqvWK$0}G`r*<<324mdn~D++$;Jgo`lUmX4#bCU9x59b1<1|@kxsNBMUvV$!&E_4C5jA05dx(ks&e5VMa#bUpBAoq!f+B3e|MYN*4r<yGtRW{b8XcI11JpODz|s)KH@*;N?wn-PM2fn=VDiG?eoih{_gEVN^}^DIn#PIFH`!a@9(8@a~6>m*MSHH2@vf%n=|!wCGL}oe2O&_`91kYk}eM}?77#eF3%5*7j<EtdoDJZusA>SQ2%l{axXm9b@%R#+`oG9{w_MW#F0cy<#x5YT{(YO+Xx7*tLoBx5aD^4)Bo=Nc=b;>z%Yx9Wpdw9jbtbbsW#UGi&&^+bSyVlKmZeR02mmL3M5jAJj+rP3}f{H^x+4W8k`76B0@x-q9KZeSOVk}0uYD*5C{;q0ita8pSJzr154!h=h@*P);M!Xa_&nA&kKsXB(te_RP7`}qiCfgYVD}E5Ea*9?XfZ#3kd}c^+=&}0x#re1{vE_L$&>+dFyXcwhfDq-172*^9$Ds_hw+;1g>3_vtSdWV?sJ^*Kmt9;}Q~hoge)7XQdJQ+<C2Z1=^Lacb!P*OvfIq=t%}tjRdmWQBV)nIMJS?Vmn(3Ud4#PQ$!`bt78nTK`AGhrxz^oM*cZie73yBo2yZZS!T+DgL!-KLrWctM~?}vdz@epJ9gB7MOX7jOHlI!&aEf(4d@R~^;hx)OVS{~F&X!$-KEk_@?snhF~Aw=E1WgmbIJZ^$qzP=BS^Zhzxl@}m7l;|YIFO;ye@Rc!G#Sgl0P`aEWlu5rkCvWlOa<e5E=J5z9x7~8fLRc*GS!dpT}yn_D=W5{7L+8S^7=jW0Xd?Hkb?xXIyGp)(Qk?%Ph%=a;lOJ<w#dErFH}cGO1aX$pXObevdW+j-VWZ#Ui|kh(j+Q0uk(n$Hj{3W@@o~c2ilwOZqnFs)rfCLt4p|lkl<T5lC6OD9vC2NiJ`;5-^`x4FYWl5`}_l{E+h3grusCrWCS<BA}fHA+3QF(?~*;7he^TN+hb5Wl0G@3TOuB2}Bt3EC~POFnvy}?vDdRO@zV9KCF0*?xS|r&Q`CsQNbyZV$~O8=_!x^>-kkzsJ;lBefRJ(BWkMUQA-iGc~R;z)D6N{&UTF!as9Bj;>34Hgex`KN(U~9&=zd=>yQj8or1Id+9rfg)q6R=8s+^254m1bcQ@2OOWcc0(WSM{+u-#diP02VX+`K2#bB%+8IKgaPWEhIRd$G>2%%zl1}(r%EuqC?@QbqmZXfT#N=}@>&*T!_Eke3oQER2L*jkU+i=6hrNshlY#P#%yuSB+WRk5<NG0T}eWE>^rdxE!p&eG+<v7W(Kb`n_=A(m;@%L%m~YBFSeObw|8(niSFwk$?C@6bh5s`!9RRw>DqwnSfeCb+<%G7-|AuMYI?RNBo6um{0l1hfDFEJR5nJUa?ayWU^}Gt<O}4PZr#^)za<;E0?F>&X)mW^B+w?_?Tb0%c2F1%^)u+NqVh{wnfJ6ctK#KPDfUZS{*6H1|9L_yJtT@do~4M^*~Qr%tO{6SXwEs;$!*0!L;102;S#92aZYA6MIjM&#`$yDQzQGLKGC>pfSb!|FwCCHd3^nS2Cx{-x1HafezN!^jaajAQya9g<`e`C>Z-7)=MjTG+~~Za(;uOqn}rW9BJ+Dvt97-e2BTaNR94`zz;_)YA%Q*$MC6W05I;xDIU!^F)J-w%Mh6MHga2Ob2X9DK^rq;Sn88^|rCLUAQRvLH)AvPE<ld8%TBQ7$jX;Q7c-lDQPySg558f9Hsh}O?h8sctB+Qz&a?j=WG6DO%6`MNw9bebO4M8vkw{aa;R?USO6<q)bYfFOeRnLQ3d(qX|U_pmf?fs53%L9%%MVIP+_YfK_vdoh`-2sDbg?~66i{C(kwK^Lo4rr6sC>cF}6cHp#26DI2D7+*qHEOJ*$_VkeQ(ZEzXE?cFDmiP{PS$gy>3K09a|^ej1FfSuRXMKYwfipakU%IA!Emc2otcSU4-WQh8Ju5fRx@L>CGyk@!j%Wu=2wjC{V18-v7CY;Je+t%DiC`GqxO*S&{OMG`})Q$wie=`!HsyF~;sqJjA7)mXmKXfzP~y0fpk*0yE!@w?L6?PY-Wzo)NF$4SdC7O?c9T3PS%MlRK#GPF08q1?<C=kC5vZj>7FEz#v98e*k3<)*Ba>>YC;iHS2L!n@GaE<3?14m`r)4b4UQw&yB@Ws((>@{uOkZTe`@*~Eng2#(Y&$J#!nuMs}?J~KLSESsm8pvWcx3<>;$#f}|vYIe19Oi-9H^0`)|tVi$+F+gl_grLU*-0s(XK>*`6kSAP2V^GgP9NCFa%$vZvDTI!aN}aYAb)%Sp@rRPV^k~Biw3{_yj8ZPQNf1m7QAa}9g{+X<paD-|kNmPdbjm5$WaIauJt+vDkvfsdvaF@()@Y^o{%vr}kb4zlfe>uxgo36@7bi?cs&}XC?85(#8eDs6l+s?==P1VuRRKC5>vc^qApf)Ym&{KY*eu@?P|_Fj@R!hJRl(@u0@=Mh<~JdRVPR7v+ZQrCOR}ao^~;p04v>dzEi|vW2Gw^_?)KZOYh~?HZ+ySA3cH2)<5lSgY3}AT?8IM;S|?@uaRN(9k78Fpo?RYSr0{p1js_P%L<s)L6MnFqUP_bwYp9YMgay(#)N5g=$9*Fok4UuL|0pGQ1@)M0q-4CiJytucM!eC<i(LHik_D$Ct>yDuCnH#xQP)lyA>iJ}P1&qkG2jB+B&6uh#&QX`u1goXdXE*W)X+3PRI(0Y-raSvd_hl&H$N>7NWIZJ4fVp1#*QeR8@U7CPYy!zL`}v1gzM2ZeDvBFd~lPaU9^^Rs%P)5yqmN#D`Cn3C-b{F3V?E6#%;&5<PwU^Na;l-2#w~f$99r2q*{$|4NlK;%^m^U!&!+#6r=?+z*saulwQ>NxWdm*knr6y#USuw6<*_Q)~5pp%qc6bb$eye+z%cWQs%xqq=klG*ApLhKqVBUP}`ueYTPK0T?&pqY;bGU|1EcUq=U5*hLY@OMhXZ(N!k{gv=A)kl4j8Z4y%OLbw=rzd{S-mcPCgqNuo)ldJZ2RqJr&Qt_#GI1}3@!%3nEPzMG2@o!9+8ih<dWPuD^}-&5UoFmg_ESe-EjK;=!<Wc(gl-tWM$UAYZN>JXwp^-4hGAIzkZ0Y>8S5q*YoObo2T4wkI-WyH}gXmY`wV<S~~qyAQ1@X0G+EDxgIy6tLk)l)Sr!2^q+K?U5B7*)FtabM|8$X`xc*N9XW!SJ?W0jeM?nIs{ura7L#)acmv=g(%<TBj48yA=VSS9X9MmDKudRQ)MKwbmVnnW~&jtVFv`isPb@Sf#vxIXV@=3ZTiQLt#QZhfx8gYo9JgABeo7{X`=G%48rEu@fgXI-Q{etf%$AmTIcD{!JfeCszQf%S{}#hX&)&W}Zhp2Xwzc^KzRSyhR#&n0vWS(Vto(R&c7N=VYJl)S!XaF7S`dKB8W;Z8u^6ZuGLI=w1i`Lf%-=D?kJGc6)4>UM%Zm8P~?>#hv#Qv_Yd)5Ax%isGHbhq$S2KQi!^V<C;Z755-GPvKmr&`s}n2Erf%{P2TX(=%@{>vMhd=&<Cv%o}|Ca-G>XZdl9+%nEPSHd|;B+E}^(us?0X?hsm{BzkZIFw`tB|iGi!#vJV-1gbUb3uT}qg=VB{e$mhBNV`Hy|F0QBKPkFU`NQe;Wx_uE=UW4Nl{aP!HAxP^7*{-8@iV(pw)A~2L8wBLNPRm2F7kY?9-HfzUtQtS&QFeBlZ=K~G8T2XG()5UD(zpDms$TYIXo2np{d$m)wj-iZ<Gj`O;{h>K6a3w^IC;>5LLaDjrZzBP*CK&*_h3_Ft&af=W16nX7(}dHA^$t;3Xou+kF>E%PLG-Un1X&WO0yIJXtdmsf5%k>eEgP*_?U?JuI1dALK?fpV4$Z<#$y}R<X}XJZ4#Jm!opjOKsU%&<&UQdXOW+S;sruwH<5T7<%bm<0srie_BQ&Bv`)?gNxjdJtrO||4er+qn)92%ND;!eVmg&d_3$#+^M_D8*{nqs7l>10-dh|*2L*oJhMUprCtdmvmHYCwCm+6^*WHr<`9zPEGFUuh@Ze`k2Hq|gD?!$@|1V^kMj_pe1GTxVu}8N|FP^)*{!%k?jE2rm#MYHH-tFd2M9MSOXgAk^KGFz4MKCN16V<3=?-{KDIJ35wSl64Y0^!bG5m1~gQRI@s)%I3g3%aB4085M5x`~9h?xp;dd~m7otvx^}NR-+W7eBX__`cfy*%V24jBCw0)&k0-ka<pjivqhUu?q|A2zb;v@jFpR{);UeH|Qy%4d42rcO;AG7J%+_86BSn+|_&yh2Vdb3NKiG%|l#`gZi|rNihH;;BD2_rmsu?CWiLV4ZND*2gQktN-M>lm*5xe*g`-N-xFCHnl&n!rVwV{qRASAw6Az^BiUYO7&h6sfpT;ce=(SYt5@8!T<0dgRv2ga!abX^8Z35MzX}DmA)z;i=Ftx{4_Y{EF4~~=dFEumT{?((Pd7`H1g478XKf{kn#_}U%=%B@9v<=g!RS#Fio08GyX6?G5ki6Nz-|HNL7T{Hw8^<6FbgDZY>HaRN*QLCJlkxhqLvb_)IqyuPOYS!i<#hhVz$6_MUsEq=qUnby1UhZ%hDF!g+$4pDCjQ6`8E=mn18=t2krD?#8AHrGFfNo`IK$ZCtG*?1GPR7?1LZSjJBm$!P)QrM($W$`@^|zxFxEy*fnkHV^m&DijvX~qK6=lyyrTCH<EY_y_`Ek^CAkSkm06aG1=V<fZBnct`Ds{$$8m%f!U`myI#m<!u>|+DON{L>&<X?8=MG+puFKa+!S?ob6F<RR+DOb9IE4Sl<}1QuyR4tZN}z^F?X24>?Xejp-AV|z5Dc;%5C9R)9RAfJeI$;gXeGBA@mew=hwm60DxJg|6hu?v7h`6(wW+&q!&U}eQ@E0(rcfv3j&tF;tf(b+J@EHWSU~&nzOo1yLkmeT=MBa{K^M4ok7$H)-Wp+*ABzbyoP*`=tZX5*B>P3dW4q`FpEsZt5%SclhZ9EIejAcxq1t(bG9Jx%fa4pNujgUfhQ7F769tsqqO1r53|Amim<l@3rCE#-k%OuVlAC)lS41VYd~=vwFUO&eQ0xeW#5cAy|8}{LU{h0+)`fiCvqi|J`CFk@)G2F83795Z=jzN<_5?OK*atzlYrpYlx$>U@?)nRj`>UqKg`gGY~I0+6avrv=7H--?<>rhtz|Ldj8o|gf1b4l_cJ#>Mu)}9fgP{FEbL-9@3E>85-dn4XVW7aS3}1lje&#V$|glsS;zgRa(ti>8Yaqv1f6gsxLQK(FoKw_o2E7sl!d^n1sW|Xw*)O*X>i%oYWmse)6S-_xVYge&mMbQF=}z!Hb}d1#m+0DSl})XRzdw31WRCX{$mYwEKi3c94<;5d~Bh_dpjT54Cq!*0P_M7rrmr4NS*Z6p369-{q*0ShRuN9f4tF)1U0uq$`fD5(??7~nUblT?%*5QqjDva-Zi%oP_NqF3~Iut2rH}tU-cHRxHE$j1nJrW@-;ujW<^o`Tv?VETNm1FB+5fxf~Isa$L=Hz;vL#SXfF)ke*c(1j~h|e*)4`i`7h4-P)O`hlO(AWbcCj<z*+9LW%X6ERZWa-7qAReYk$u8?cmYKyeo#loW7)~i>7=jHUusy%+sif#nN;lYMPl$gmKw@nbz15py|YbJY8AP9Ka+e%u@~l;JD917>0lZSoaWd#Y4P@O__29L>VmE<^8l=R`@=(FH2+G=OS;^M%^5Diit%4kv`A#`GT>zh-}GX?WD+iMTDa~TOsVaMuGC}1%`2kW$4-As}vuKLCBOA@Z8^G0Zf8<1_B*lj+co@l|s%kw+`SkX)@5i4KT<!sAMXT8&8!am3g*H0zQ`o{vHY~f9tuLso9!-Ikt3r@YU~VHjL->y93VKF9jB4&D!b5-a%YMIh%I&0Hl2)xJ5<{Q+TS_4Y&Vn0omz!$fbd&zsav8)`^T2cxw+H5)+3A@sJO}Ut{7KYE~;^cnL|F9>VY^;Eh@t4WHWtX}x`GL<!ekgPp4FM36W)5yptDz$b}(7Po&zS6|KMDn$T7k^RZwEr?tbB#HU@CNsQVF!Y6zhSuT(I#s6-_XLZHGi<RH#olTg%1(I1;Qt?gQX$k~@t%c8xM@(n=f0UfywJBR9fxjXJRxIQEg!S2-j7{KwSBl{u2qH_OWL=Y%xcM7;D#RTmJYoyPZDRz1I2<{30Fg&aoYXIEn21NXY_Nb%eZvx?wD4Ql2KlkDcJaLlWS`5{IDOw93Ssl!uD^-<(=)B#cA^U>VyF)`lE0*t=yMzpg9Ksu!$U@0+;-29<8YRIjQ*&ewg~E1D?+L5lArU^;9o|N%6`;My|V**seccRA`lXcox@ck*97<;n=*{Y??GoE69CuGBTLzrT_vreDX%H#+o<}85Ow+{(k@{WkwiKs0lhBiJo)j^C6DJ?`b#iRC+EnNu`R^IpQ>Hob$u94PqRY9Eqze_XeB&nt2f4V=TV<Ra7H8dYn9zS&FFj6=&$kfxzz&bGZh5V3uCvnrZK;rgsq!?W;iV6QlnruPD++I}}{CwNTW@v-cK+7U)wjfKz#W3->CwSMM6D#P$lBsP=zOos#wHs7=LuP~n!;pXmF8q|%{fS>;WZIi{wpxJE!+6;&x;6BlrPd9IbHvJfk^UE&7V1T?o{j1{y{iEAk*1+rN-_hF4v0DCGTnx$<O`a~u-?Q>e|vB4(uhg@42LGb2>Z$-dlvj5gPV6jp>@j6svSfhAcw*<2cfW|9k5zz5TP9up!o2}tLml9L{XdnM8A+5M_Aht86>=4E_?51g#-il24$+BxJRvl|xN7?=S@nB1*-P37jZ<-L84w<gm1rc*L*!2ds8Mj2p0<|^1fs8=_ZRvr-&pU3W12&F512ddiAPEwfOVTU?g#@Rcjw0by;uW(1mP7Ll2A`$<`u>Fes;#-OV_VJl8SxRgfljlVXiP5Ro}r&zR&bUffHhd$BM>>b(=%-e4=o~v&npAL4K<~#IYt7=?Rvkv<;w<fIIx#geOXmsw3F~-Skn0Bp(&CaFz;XU)-v}<g!6-%$(mTl$T@{lff`U`5)>Tc0H{`J%#(CJ1VT!{y!g!nB||%nMM}hbv~fAI{=n?Q{?Q%`4+P=vvKv8aFGlrPV?AoOgBPg52YOh_Ym`aQ{ItL%-E|S{ik7ep!`~J(#61@>A+X2haAx9gTh8`R-Bk0bX=7f*%+BHHPb~qk7~C+?rIk9Z`%`*XDdIwlqBqh!LYuKQFPkOMSa7KYND}jLoV>G`v!yZYKSo$1{l(O3|BW`V#=7{rDcG$h$w7j}a<0fS1R8zg=?x5nFZePZRwnNt2wT6+a~CJn%X$cozyqZD8o#JkHgejdpu^ga5TS^2G)q`toTfw!K2eQjLHITF8&WVDqX+oAf0%FTMY&n}+%WaEPluOtZ5~?ZjU+RVKcj1vk7ISl%(bec&?dA-^%n*Zrfz|GkAAR+t2l6M!%4VCh@n5^re5h5RzfJBGOgMhK5hrYfxrFrsYon_gxp4tZ;#9rPnXP&cOLDgii@zZae|ZbReN4AZh^srv#V(t_k84_(`f1ZA$tS{7q=|kn!Mw5WSg`Sv>%N`a?|Ii<Gt00Duxc6ehSKE1ZK%P7(4@jqCuY~y63eE3!RBwLfSL~R1YG^uxNaPe)c;;YAeb?%T5OvQ5fV6;o?E1(Usv9A4q*T6`*P;4QPrmQ5HgkdZ|J^RR4XEQhQLO=_8%9&xXz?ffK`Rr*4;?GtBCHz45_ljpII(RI4so_y(*7Cp5X6OT-Rrnm*TkqDfwGQ!%OVa9NyrodqQ@WMT}l*sKBGA$@wUTMA&*rB>k^9rek@CRv=hMoLot(PHz69!2$hz;`TyGEU5+63nosj@~$*+}LjGEPu*$ZJ#A2(E>e>2ZGbI2KTo7&Q8cr%lYPqJ*Eem=cQ_#*9Zn@-YZ^(t;B?21b6H=c$ZV3bzT8@d<lPktbZKL&09_yssR*R^7LQ2{m5L4>EgV<4F8>kx>)lV5|VuihPSx%SfD1-AQ3@Up1?opQY--#ba@?}b(VKw=qZutbc#n|^0W9ANG`sd1vYTbW?h6`0VWdMzTO_Lc|cXDHSwUrE-AYVcF;qJDA5E!j0QgRky%j0t|Jw{)W5pn+G<F({J(IKR29IMAcVbb(-8<B4BE28LW99?UNS+@z(I@^l?Jy-Gbu&{1!h9{oh$WHDe$|?fukMN0e~~CYwm?h?2<LJWXnB~bbg3<z@yXy7L$1<rKYQD1)7=XQW5d<Wq(i8-jBt2KKhQHodK%T`LB>1JV8thwiS#~srikHCl-W&g(l93DLUTmxIl4q|L&aD6)Pz^x03AWlM%!gJt<~3Axp(iIzj26g)-@&8^};{j<G3s(!T)&w1|&ob1KBZ8LQamts2N24>L-nO}p|eGTe*}l~j`0ejeHql+jcy|2{_-{N1DFnw8ZEzx5!$M6N;2oX<?nLsYTpqlbs~s1AG;OG$r;m<qnH*pCJk?#H!A<cKB8)RPSa6l%o86D7Nlg^NqF-5am=CnZcve1_*=w@vQ#GN8gBbafa$9_h&e`*qM+%vOPV#)tSHwgS*v5q~gx5}khiV+&N}CjWmFn1Oq#Un|k$oPZ~acF^P4zw%YaC&2+atx=(mBQ3}O<4;SPbSjBJsaC1{B5O6hY(*)gi_tgn4RbQfNsY^>AhU#TZZZ-X=0TV~cKE}qsd$oa^;ZYKV?TfSW(b$7>Vt_3*S=ANV^(@Knapw^EPrWf0S_|&?~@PF49=^unm?FN!Y9jc;07>&b|-6EbWZsiULo@>i4`U*MvzOjg?bGr+>T0{U!{SZYycgjZ~(2GfgBAXXjCHyBC=rw<TjXO;+!2#<>vyijUpi5B!G^*$bk00YsU*kElgYRrozO<lWL4mG3)P&?gRrBRGv;U(BHZ8IcW*&RITb1u{o5r4p_gU_p=VwFaiIo1JI03|7)KyidKGEQpSP*!neMN-N327v1q)++)re(%(2A*wS-CPam$*c>GGJQU!*)uT8?~spN~<;N@~t4KTzzRw%ojaTDW<>pxd%RK#TEGbGYM<kG4GS2VytZ>j!+FYm0(|kPWS`$9TiR4w;d4W-vhz0R1b8-oI09UNh_yBtG~mM`b2|OVW!i)D}30E@?+<W*~1S$6Pj%ZXGh|5)eGD$R6&XT-Btv{iE3J=%_XD%)QlogU1VT*)YrzEe)KxqJv>(3&`xgNw=&z22$@9gEuJ?W{|3CQoNXf*J>MNmVA6aaYHVI%ZbH^M;E{@s3GqtVyD5zh_J!(LxQjlBH8&c>=!62V_ekri5tR;5zd}G>(smbi2f~!XJ_5Ph2aiZ+q;qXnoi#YG+<pye0~%yW+BPORWmu*?5zXzB4=G`w)=^nNj6tvh-DEb0A~^4>`F&Gp`Yf+?*$H?;$gbHC)T*xFMCp?`%Z+Uk7H45o)8(eC^stz$9)JCv1QPvht;5kvC5f1HXf6Ik_b5wTKLwJl*GA(GU6*3jz?nny&3U22uG@c5ypmHkOFduvwp%hh(qthvI`gilr{o-nnWBvAWO7u01N<Z000=;T>x;#4y}f7-%m9~kQ!dU5%VGb*nZB~{y*!otcDU#Sx02DyL<EH=BCQATEGAbG(5-wvjLz1oqdL3PDND`1iw~I5faHJfpE^}T2H7+xFd;mvD|ZY;2r~-?|BwR0)fFa1tVd4(v^dXlYdA8aZaE6B%>#r=8MD_h-vIGj9=bw+vXl;kkm8?d4XD`!b1Cg@;y9Qq=yC?E&Wap4-c0^bFHg>s$0G(rFiw#m#iyK+qTxQ>}8kcOv>PN!6Xb)wBOgV)-bFejA;!98~n>hO%95Rl325_Xl-$kjeM0x%f`DmuJJZ4i8vdpzd@uu)+Zo(2L=bo{s0ItK!~)S+#!t>C6jdladG3bLCu|#1k_Ae8T~h+rSZ}T-3kB+Ft0QCgX;6*3qE|ZF0^++29AZw#8R1jv^W5mo%Qd91+4(CaLh=)n=Y2@+H9W)Da6j_xxW@Z);hm4)=XOuH*n1UGhPuPde*n}XDoO|3J!=dUW;fJf-D7?fd$vV00ktVG4ui&PoaT?rOi<L3(yP{#T6(-jcYUxjYh+O@O)cZlV>Yh5$8-C6BEtMY$Y@bhO@rn6{(Jtq%o|A*gU{kPcYUGY;+9|A`lKBph2RoF5oZLF(eGYP#Xw{EO*Df&QZmpTwDatZDvdjLz3fRIC!8T;=VCQ6iz>K<sx-C%mF$$@I}l1hf=mTebTkII2CRXDcxzit|~1S2O-6Hea@VXQwo{hBl+!D<1?9v&t$kdEkxewKJVr=P6V|Ih2c__M?|nUeufh9&#<Y+V#y=P(#CX|T>8QnX7}0K1}{FJ%h{HuCU9%*X@0v}Gi%>yc`R(PB-Zm&VczL4FqCFW#9@DrqL)zMav_m8w#zr)>=2(&f>`+2q3=>@jZ~_S882i@ati4rW$+R!@8L4B0xJ|XP70;RmBQ?KP+s;TiNq)=YiqK-k|Al!@!w=w_LgO3?9)0Pi~1+E=uma`|7N4Tyzde_osivye}Nav#mb~7|K4*rs6h#q-V$0rw>1RC;VJE2b5F?J{J6NHs)im#TTF|;klVJ&%X3YvG?jz%89%VgL2keOyQW`50!xt4%@3LqV1x!=1cZcHq=6lTur<}=Z=h7DFkwOjiK_;cW*J6fYNbv?gGhrWvaD$6cI!njpu$CDf_Fz~12(<UnDPQQ$pva8F3U29yrJjZq-k5l7lu`~{>5Bv6g4$)t2EUEw}u*80UM$>r1UNmNtOkl(Y$3`|5?lFx-M$sfbQXe6I%~<+vQwDkg1c&q_L2;NSxBQxGh#36l2>mumW3q$7Z3ict59fSv;G?qxm{F9NiAh=}x>sNptbsnC8gdd7dfXtnM=j$OA<(KJQFSI1{h&6AV4LKDZLWTNSx`tsKLQ%$-%m)xQ+UigQw=GHxTdo7ta>1(|k~|JYV4IXBg4Vh1I3L{@shD}DaF5LP)g6#L<+Im+e2-8AY*zFR3^!#AC6%Q@VmW~bAFGSS{VVZ~Uf{GHgcS3YghB<(4cwjk1?7_t#Ig&`<sGk2xhnLHzQ2SlRt-pMO;&vUB8wL0qa<YeTwLJNadVhBaZMk#IIDbc5)8R>7J#v}`K$XR0qDXcJ(&tp5C#9BLjD;uJc%O{})-3uq5RYEP|KBrNw97(^DN0J6>eWv3cLCUmUgB!Mmd4yx1(kDlQ6&Td8ii+(k8_JfDd{0BSA=Mb_wr2cnx|hky_QvkeeeG<vc85F_kB5Po&ttTn9vb0m7gqRBbGI#_8h!1L*6eE-%v;y>8x#T5q%DoGMo~u1f)^GvUUYD9trGbOLFPe*T*!?q1$9Dl);asq2`H$*g6RCFs;XFNosqb%?#{s2J_19Y$F}R!*2cQn{f27{`^%vmN=6VgSog&eEIc%&3mMdG2kNzvoo=gi8uIS%+YcZ-IGPHn-gQ<i8R2v7+1rYiRvnsgF&z$jh46a^;laXJXrf>-!J<lcOr5OJgshxAr*+WqKvaMXkpL73fPnxU&LQpHXjo^+oVU)#pf@*4hz#+8C}}2BBbBhi`p4$2vvLr#S874NdCbA;T%b4^VSQLj`_@U_r+wCp&z%DisiL!~Gm7M_UMsD3!A&{YXg13zUBtsBJw7Yzd<@A7nXFjdDrq+S?{JRp5b0{$w_T;u(#TJpV_iz?UhXm*%qzdUWrYctI~(uXuZtbKi&)2BD83OJj(q!eI*1V$E`my7wQ08y>WU~RAP<(*bE@k1ZX=Z#u-R#?H}fcqrtHS-@|7?g;?zOYw5+?XD|=d@#nF@v3Pi*bA#IefLQ+x%CEMwv(4kANQpa0{(^XZ~`4eP!NcEYEf^FJ8*LF5rnCGZexY@Z9&;YYA03akF5(nh*a6B4?Fq#Pd#6ibX&CSJ%<dmp9g+vqxQ9_tOpa2A5AP5iuZqgWOnD;*bl!d4R)f>=~={W~d{a2wwE@;WkR8$-ZiTwo$F{KsNht-3MY};QKrmr7TA&LXj>*f92nV>%{y|W$4;XBiBu}Mg`>d*ZjYg@i)p65jojoo)hWy{{@ZPaF)q^_d%F2fv8@#my6<M`<Ml^V{|znctU-=D145)`&C6mJ9^Q-Yd{&Q$d6rq;6gRKhPYn=ix?AK9W$$tOC|aloJKEOY-SXkb)B7aFt<iqf@Bn2Nd3gp@4m`lNdIcqy$WGB2G@itP7?!<gPF=wQ469FmLVz#w$|6On_^H4?Pc+@pYlugM}(>2&behwCgI#R#0%q%wJKKKf>r#K=)3UY7{!Od44eJxNHD-^~d_X|`R%G<hv@Uq{P1(xV_sY{YWp1G;6F_|jHr@2uv=(A9n|q{xPKQ)mGDQuVIUrZV4ogn_mybn6jPSv&RmbVe#aUk6UcV%Y=BO~v-24Qh<2$)-U_uwyFnh<H!QvT&H~I=UH$DI|3)!D2&DJU|^C!|>En-M@BTPA+4}H>enZS0!t|JGgF8IXtgAZpc~{Zd#u6&U@$~^;`=XW6yCB_}uA3NJKy{0wjt@mZnaD@lgud;rFYVIcT$yRD^Jz{FF$`X^GrFhJ17<GsHdPvvezz$gvnyZf5Qdpq^o{C-6d)W{rdBdUYXM!)aoCiiU6G5>#SG3(-*Upfyr_z5^QyR3y3aChF!Mi)7uz)}AOz)VOO`W>SJ{J@;5PR!U-<HyL@YNZg61z#KlinKqK@kH&4u{BIZ)TD6gD4I5z0^-$^1pw+_e34vFfwP0?;b@=$2(t(M(dsr}f4Wa*B!`Mt1#t6Ok$1D&bA&A&_M=tl42u(AAGKu-3i}yLiF*Wbs)fKl(gCi5bUNpX2RO(To3Z*-aI%g)C_smj1dIXJ_FR1B840{6ngoD*pTZ(~PeSkoKmWac&?ONZsYF@zajbQQ^<gA(~?KtzPU80Bn0?g4W&5x=QM%;IiP=KF|<l1rzr4?tkY`JRRG0em)y%_AB!d5`#Yqr5Q8#9X3s?l+s_&%KgCcyaLgZb#J&S9=9?J}nLty=dhq@g#+3G!*&IRqe20*8FSxU(qB1ZY~noSDU@ccQ7q1-Q#r8|=9URB@kumNHooQi?%fdpp2kUOq9sxwE)&+&P=YEegQ|X{p%bx-NUtbz3dY+<zHjP(lNeL&ip2)xb~9aI$61809wJzEZhfGS;QfZ%Sb<i=aKDn#QfdGm85NasV1~1|2oxMwNNyq=vp!fI<|!Xe8T17Seg|5x@uM%sF44c*S}Q@=t$^tJ4K}$>a+B)F<{{6ntBr3YglEW@?`5sKch31?G!jK+vG|N+<w@8qYYCV)Hc+IE9czh%M^9Hk_&!zy?UVs_<M8kOQHI9!gPXPF}>X5Wp}%rYLwz20c7d2o3+Hg=Q$<Q3?xVkijh1F7C6N8!4%WJ0xE}&o)Xj)by1(X@nNa(U?PU{oGSsrxthE+cJ{7dNJ};gCHNE{V0Q6VAVmuR7>v>nb0n)`<>GG^3!c~xIOJg9*p1bE|x;ELNuAjj}I0W6O1aV1aVWy1{AT+%2TU4njV<Kz2h}}M5@wgdcw?vAlgi+4dOm>4+b+WWqzVPg83Ol`S%g+bikcKLB*prte#|U7uixCQSm*H4P5<Hme_XCyX;WaZ+LNz0@!Z)t4P;rl=k}9112&srRplb{PA;q*c-SVCBwllV5!-Y{5IF&R9xn}5CEoqqYNeAL>i7_Z0Ve!N(;!yC;T8!uv3DgG-mOUyFzu=9{^uNI8J!;QrS^V+=%zVhJWeRDZZv1^fx_ZjZzDJw@8>K!6?_KG5AkJo|hTr+STMC;qpUUWC*E_F)u^rrF!YI(Y-G+K&>(?bxkkY6<^LZ_6SWk@DPmiLP~HaW1d9BIl`mPm>y;qy)tzt(;6(rc$MF&*jMuFd*47jL`Mne2XA;jfy+v)+M}q5E3-@{xgU5onM66bI(4%Yp^RigF}Ov^9Oes}%R+OLx^v7s$31t<qolSNC$!%!f3*s%-|2;wsL3(Y>OnFR5vE7FKFFzJTaS?>%;??3(3K8t9_dP+0$K+@JxKV>bH7+hT93r)lD%-~Z!Yc*pUHaZI-f?d>OTUTYWyS+`or2{(_8K_wCHmgdUWjw1wZ7!z1yXpjy-#Fg8=TRw@Wu|G3%ze>#~_zK?l~Nx-m_3zs`3qY!HK&kd4%}tD4x-5IV#yY@b{a&k-u*s4&b^_ZAyCEWHt=|GDw0bS4#~#M5i)1qtkRvdgI(*T<~KD6w>qQ`*n%FLpk2Z>IlbX(j)SsN}TA-(<Cbr3TxPk##$+-G0tIib)H>%x)PF@SB)?s(ucS(>N|#EH#>*f;V|=oP*(kLfvF~c6W!24=Kh3=6ijW=nQrei1kMvga!G67M<u#e%Rz`8&AvyfVMk#d7$TVI)vWqzD_z~22mXE283gV`)wO^IDGa5Im>($m^=3B8m+mAAbda5POKCQNTXui%G7ZY`1#|B<FU6<$S-PWUS^zpyHaIG5F$400s69WA7?Gd`3b8=O<c%Z&fpaPnEhcAE2xwL!1AZVf<#g*|C@B`D-Tg>sI>AkVR?5!MWP5d@mFD^M!bC?d%CGyUM)smC{mKI@M*7Icb1x&QzENMkl?144WJ&lu?Mqz%Z=iAp%^grIln->gAjPWPW$yKUK)NE(dFp`1I+eF0>_*q1puvMUB8>QAs|jpztj~G5S0^2EQIlk(ryyoSuKzhtZ=#1Qha7`6@&^RK&FbvY?lra=ZMa$60ps`79u={L`Yr;sDuJuqERDgkXq@jPJ=hDb^4-_f-*c#6<;smhn%WpErKLizM^JT)74EG$Q#<XAwwb=$Y<{pogQyM70xWQgvu={eH<ou0dn*qWF(|c5@K?q_o^>kk;LbOM2L(~>=VkbLBDHyyZX{#qWhRVt)gzmq|Io9%lvV#+au#cz+r6nJ|!ezSbTv&-OM@>UJTGRERiDvaPn2%AVg%6JthK1K7tmI3-Y7~nmVTTT!8%_#|xOa(dcH`p^^t<t(%$~tH&;>ULc_}ylDBYB~-RV(?%1d$el7Gr!e`rXIkIb!#2i0i)1Wk%Fscc%uIQyI2&;50F6y9ETv%g*kG4T3*LbqHrFnw3@6k60so8b7AyG5!5g0iplt9g2XLq}mydu{Ns5A+e4eZyp$Cz-+}QEu8~r>c5{6{svm+~Rjs6@2yQ>=qcPr_!MQ9=`v5}+Hfx99AX;M}35qzYm9K`!VBNzG^5~!qHcG#*kHW|(NBBBLNa3OM$y|Lye&nEe<na;8&kdTc29&LU^M{p`xG8}8nsejiL(Z<D-2IM%1;p{B;$$#9>3@L;Q?32Ze)S~jO%_FMNFl}mETbo?tPu1`E;ob5vAu1jLPMZWoJz!f_Ur<jQr)mP)_IG>tlaCSt<mjO(7LBcO3;~{=0!Fu{eORSs@3DeM2}DD0$h>T7K=?i2aO_`{T(j_WO-KL7K|2^+He0dnyH-;-Eo!*sSf>T4Q<bNuj(WH0?rs;<0$LG_Z*T$<$CoSu<!V}_Iaf!eR4=hqH(Ul$59NkWmP`LX)?vh<4BJ&>rDbFO^^Vh@7%S2^M3D>D`238ZyIgYyR1sxG!}fGx0|%ZxF-AK@sFQ5Oc;NlAh{kC?tYvaDBL%c^+0_Vi@>{i%gnjhVX-KeYbzwe(xU*?pbF3To=`-Dm17x<X0nfB8tBEKY#p^spTLoh!@@xH)ts;{AkwQ>{KvetfZRs{@DD3<VmTuC+ETOI?iAXGZuN$zu2ljkj`S9~|K)Xs__`%T0Nm=_%r@%g`q=H0P2J9O}m)#+`zQzw$A?+5YeVZag2F+A4y}-@0n)s%}Z4_MrF;5n<8ABkTBv^$K`en{F#3sTfrOcAt;V1|=w{9;XW2CYKa$p2uH0S9BF&kaS8$ex&l7`~@i{NHj*EnpjrdTO=j4PQQrZrQ#o@vCtKc2qNsEsBDB!;0p9=?(}9_m;`>T+cc-F6N(G9uTMaZKtCI4b@(-amS>UE`itybw&$q6m@=)1lwl0^r+<LAu85;2xVNxEYl5lVO_=XOKku&9;ithPV^#_V>OmZd5EirTku4>Z}vDbH?(uoB#J!h!JAqU1j5Uz`E$F(x$9ymt-y7RUv{+<RTi$SQ)uvWNN-Zx6Nv{(2QzCpZ-8@@VISbp7V{vgL(f)i#~PxQyT{kh%L<Q8rT`gP)rBa$mM1hG!Vl#(Il=fw5~4L(Epu}A{h>g+-)F@y4~d%(joWGt2*SCHv&h&FLpCS5<xROqO$->Scvu(cZZJ#{x>~`exCS;aklJBR4Xna9{jxnFJTNGmhT6$R0o#mt08fnTao5mCTB`oM<kWy=aj&q#9H*pXNFXk>+f42S<H)hhLp;B4*vBi{96$ritw(&l94a)n+PpW*<*B-Y8K`b5zQE%|95N<{(;Ohvr>Xp-n683VNN-ZzZm8Gfv#?JB+B|UplUbeq`_SLbv^k|aSXK5&i?5w^>{yL=<wV&>E;$KYGEn!;yU6AInT%mOvc2qmN|W<pAPzL3bQ~oX@&U6x$=pv>1)L+lbow{0m{V=A-SR_^1LHScHxZ3W&?A#mIMYqscx}TMLYl{zTMaDS~u&eIiDflc(5WEnZAY-9s;(flcEAqcc4sRxn6=g3aOmkY;)Q{wt6|4o=YL!tbz)m$YcAK51P%uaxqbL7NQW3-SuqubD5tV!)ccT3Mg`5v<iyAk%~QJyi5Zxa|I6m^hO~*a<dG;B?sS(2pXF6^`%%w4UksqGM#Nbdddv?Q;((&^o)hAI9KE!JMYM&*dj0R{~_izl@Pqs$Z!5j`)+>LdAftMewrG!XE`isc-vlJ;=yt2qT}{$(5NWQvbf?E*Mmld&r(P=DM9}O!|?OSK$~%AtoBRtb%mFV-T;k{QTpB`3nD{q*{$g83?b@)B89eaX?G_SUSPCVh;<26Kjvjnb|HMh0NfN!p|zT~qDF$T7USkzM^&)Mz>+Ei+r$~x#a8u>KSJJ`Vh=ib>4-{pbR}#+LD5fA&UK<wlSCh_ViDs9JcJ`>*dwJG`&n)$dJ+$5YA6a1JPs?P@9jJL{DFkFF=wzOFv=@Fc#=AIOJ$%fR~VM_aD9tkEy4S?H)^T*jp|dzoCutKz#~9-ygX~UTVv0MAfOEPT<&z84b{@Zo?b%zrnRnUN;L<2$<F5?$JO4_f&mw$(@r3(#JQBqdBf^)#37{n=iTjHf&2WxzoU$D-YD?<Rat)_i67aBP+16P8mo6KfGV2cag-uf)!yVQ91nE3mf`^>H2b7|*XjYFlaxe`tk7a|oL-0Pl0x>nt_n55w1%KJ+u<6xqWE}jcXI~&L?tn_N;|!#pv?13$>1|GGbSaGv}TVa!|K-{ql@6fz%@qTn!CvB`FvuG*hB(1v#DVxK{xK3;!*5;L5<2cv9=Cah)EFodF=-#K~oqK9j@cNB&cMO#Z$==1VLX#mY_AxzZAJ=ba?m-F#mu)mO-ONc#DmzS8Hb~kyVrvveYY~=ux;LcBnx2w|znC-F&>N?kUM?^v_umHDb=6hou-Y_UM#y+*F%8+{@gRid~L^HgSlHvMgxGKo<?^x(BQX-FO*LjB|^`=8}+6{V;;pA1Pdejda^keMTtAvtVU@Ar#f^g)7ld87)tScde<$3rrj4mOxeA5IpCDFgm)~_h5DE?ho7ZQe^4LEjn)EcSeZn6T@O~<fo&W>ER)Yqg2V)A9c=5YVIl7?$TN{mo@gc+t~yVcd)AaTb*f-1ABnS%x_W^k4Bl;1Bw&!-^Y5GG0KT!+sd%k+FAS8(Ref+@KR`9Ul|b23o>iZ5wc{(0i!cM{7URLU2_~9y3Gvew)FLJhZWp$LkE-9b7u;Jxdse}K@pWD)39uJ7j_jN|4S754Uw*0{y+7Wjzael?!toZBk^Ll61<zW4aR^s>!?8+1w6g4J{QSDbj`|xv6ly0;(^b)uAlX{cicmdl}R&OMbKKCDP*0xh?KW}_ZHY4_&YYL`4wGHc)!M~_rC;OGv{ZYOM$pX!N}WDV*@jN$sl*p9RX1=C6d@<M?c<XXx7Jf{gpy!R2G+9-K2@0%VJY67tJQtlyJpJg~fWO>9o5ZO_@Z!24yfpd)vw8g+m!I#>vUrp0d4dVxM@v3E(BxI0>57g>H5-SXJf4|F@oGNFK?Ec*b#HljK__az;I$Xce8LO5oPzq4+8vk1%Qny!)!C`W&GehQK-9`eK1@*MLxxHk>~TCSW;u{~lpHz!I@K5>sBm@mvDXOGFjsh^*o8o}dvjkm%8kq?~PvH(r8Nt2z>%-E~H|>L{{|^p@`oePvN$7S1!yA~duxH$6t`oL*~RC0p`7A4(Dr1l+5@s-*7;lm^K`-&vr)vl9J?WinW)a$GTEekn=cnto@`4XP_pT0tN{3@YxHpE48YzHHTrmDVBR+4e25G2Xb8j)kJDPHk#nK?qv!gWoan<ImWA4zRr=$Yd5^_1M}f?;!X^3d+a`XS5FQ3{*Q5;kubKA6BismKs_%WBZS(9N7ymp_T%=F$VJF^|4?~B%&sHMT>`?&7(om=XGk6OurcSae~+eoW@5w8DhaTsMvoW6xX8c`)zNIp4A}UK6%F>EiP*pwci)I79_2s%&-wAk^&g1K>ddN&(Y1!DRX8nK>&?#W<-amg5J{Esgc+81t4c*(maO8rmhY_ThS&3j5b^3cp=yraA-z4imwq$*y95t5=3SM<c^kwGQEx$>f&m@*(k$BaJW}uv)`1@5oqP*;|vj-O_KlwGJ(ugVDy_}iNO2KO^oP%b6nhCRLO6y1A1FB!0@%-e6IUVU=cOB7ld?#*mV3yYQV{Z#NW|d4?!IQ&V^t9CYcRz5=Uu&Z7N*Z-zH-8{0FAqsnxhKu689Ul@|kpeg8#9LK)QjZeiVy<qoz0uq)#xPO&$hJCeeHNaGa1&-5GyNml||c*UaEp3-(Dspg?n5P+eCDDDtA{jCUK&o2&AU75G7#n0NIV~b3(<Br&h2f0wmX;}iHpU6>yE1lNW3FzS$9AWmLp+9x{4!Pi{dk~tnMp4?$L#BkD_WOEUOs0h0k%W~WQu=m|JQW<6&~g|u5mH2wS&blKKDz7tIguk3arFrJvd?|hL8*o0Q0+hg*q?+@0H+nA9okZ^;c^t%yNPR@=Zc?GUU5r#h0RNTduPE`*-t<zc(oI#w(%WB4>*1eCYUPz*nog#<-fyD>55O&3G9rb!7Tl?nI@o1T=U@ZFn&0aj%U3=x(On?Sm0*Tn4dphIOf#G?(cC5v);BUm=dEDM73c@Mu8fbvxVMG))ogVyr??1os@Sa{Yp^odo^h)w-y9oTCJ{!+n!;(KjA-g3p4HN%NT#G>?Mzye*J(57}*C6;3yZQloT81<l#6;=U$yB^}9Z9%j&*MBRl^BN7{Zj?=&{>9PgiioM^<M8mN>-!brl5x{z@;TbXwjceCWBRC$`TSC8fx?&I+mNdk^R;0z17%uINiO`<ne20G}b(T*&Vm=tl$_h_=c``m-h0lugAU8x`+bbLAk%A4~d`6R;QS@I~uJzK|nl&|S@m=$lerix>Z{2S?rW_n#AP7Vig9e|)m`XEu=n1P{9d_)d&F9D&&=0-~c4BHMb$Sv5df=1csw+&~>g?Fjd$$p~AgTlad7-I+6RvLK$cZG_E+d|8G0>zWfA7o`Dpw}w!0^Uqd3%9!3IL4cR_kW{m_{YzC$`-!)iCu$vX;BRMg6zQzAN+XG&Xa)5_8mQ+KPdE-%)f|&;Vhqzup)Rfr=0AECk9K9nPh@;3Q3FfY?g(Lci(}Ulbo^AH;zm`b0$fbvaBU_#owC2@??n<Jt7e9|Hx)}YGU%@8;oc}{0u9E!7R%_I8}-g#e;fA??1ApaZScDI(@%(hDr;@WsS`y;T65rJ3KI&CU1$w0ZXbDS~_silcO0{RA<pskHwO9US<<vN(Vu_OM47Dn;={(jG0B+a$kJu6^cK2J45R$5LdC=#_X1>=eLOk_n5~`Z}kGmi`y~q3eppaBBav{MW+fIj8N+lV*%8eW(=>)oiH~Zh1C0ijXLWi#>O{aI+#>etmUP<zi_Mj5Dw^f^^R!`KlYp)7GVEE*eV?zAZ_;?4t@RQvT+JRhkr#hSNqrt1~pruTu@L2YgwG5rQO!e0u5%a#ktX56THwPTe8AbZHPyVrH7?pXR+(4wGcY8_(z0ETe6y3gv4Na1n5FWu$A;#k|;tbeumw~v_kSUW65CxqXUp5^C4CJK|6u^%N?55J}AR}koB6eG<tgG{3JrzNQPVZCf!)jD+`TX-4Ucy1>W_Jd-3Yu8_(`7@kw+0yP{@2C`|v*fl`eLVUwLbu09Fw4UB^f<}00cn&HjGQ)*LS5d$gR0Y#A|(R}Mf{Ce#js3pE>TFGn8?9YyKqMZ-dg$HPR#n5Yokv6#C!)eNc*`?FejT_V7&XU=U0~KfNQhUvk(iXj%6tFXQ$S*Fn>%r>>#e#F~q_=e1N~L=GQ>RPdmDzge7d(HG&cgFiv$EJO8qwgNLAdKh#oF$n=yHQMT6?jH#*eSpKKu6Wi@@sAM611f?E|g43pW{CiEA2JW@tFz18?;EZ&;53H_p+Cv?Dsp$}Cx4O>h@%dc^ANhhoQFL5355j{`2MpS!x1NDIAr9o<XGNn_3=g57T|7*$*k{G~a4%&Qr(kKp}7O(`!068M_y68u(TcDZnhVd<+cSrv6;PcZo`_PnAnc(#NW{8En=JB&ODe80J7U7|{EENu_vSr+^npNEhp1RyXVm%oW1ng}82<h#&3Li125Sa@>uDye$-Kc?tCE8H1Rb$U{30A#xM1ew6{Z_2h(iJgai-ruVQ&WNBk4%d;O(3W(zIxqLDFzSs*cTEskTl<ijk&Q5<wGfQ93@la-(Hq2ZJ?vn5g#`U6zF9!{%%uVxa5}G>eExqg+e@3A!&*2Bw0n&380e^2NuBfbgL(=ti<YSA2Ev+Qz_mOsjZlYdosng>n$u7_AXZ|~nt1-3nGRY8i(vsxjFixD2Q_y!K@J&U*l$2$UA^auDPxT^P%yvewpm#`rA$t}EqIlP7a5#~Ib<d@@I8d5Qov8!4mFJ_jvENI;}By9WYj+e_K<95igI-n@3Hef(Kjm<_iS{JD;xnaYUa(N{XDsjTwR(;#uAb(LbvE1?AfM|Qui)6FrKlER=OG@ZZ4A;n-r3G%K=cH(us&tWR(oyWSP)7rd`Jl8{b7>`xpNjenYH<SiYXi<yfTe0$02v<pRzO&!XC1aW`z8T6@S^f4l*T)eZZOB#;dTCWzL|a*VJJ_L_r4H?{57%m{dN4{0MffH6-eL2Dm#x~E}l*5f0PkS|0bne+LrAH1jG!@fFH&@4ZviL|`)Y`Pb-G+xk3(pN|8@qOBl9xf%j!obYt%l|}B`Fo23%~(udimDjcvZ6Ks?>Jrxp>0dAIM{p%eGPk(@!|NazOKg{?7nWsc%v=F3j7<9g7*)}t8@n*VN-C2e|vnAJj!oxH{l4^w^dKyQMc6w&%(4wT|+pCc;Gt+bo0M`q}XQq6_(nK<EI2@#Fuv&;TAJE=G}k8CCg#!8w(Xlb6jI8a}nS+n0$t7q7sFMEFq^uk{4AmmewG4{+XAEBoLiyncMIcZa;h~Qp1GYrc1VE14IJ=vzz&}@}ta(%E%&rH%2+@c%^NWq4j_i)B;NLOs8E&Jf3y+e;|K(@!ofBd4uWtxdfZt2E{y#%_6J_*Dy$njd8$B8s;$@4VAu_eVvcu{ye#)P?Hm*%t#a%%90^zsvx55XB>I43(<ccWwZaF#a})z61V3U7zcHCDre%Pw;<QE!sIQ$j7vzaPMpHP9OTfihPnKZmu++?YY&bMVvRpU5`$Jk#4$l6mTYf2AgKoOtm!PlD{+574+rW?`m##e8ea69GS<qk)rYSa$;?Fvs30w#naG$%E2bQuH-4sMWolGfO^fpI3sd+gi`qNuRq$rSov<h|Y7w>QRRulY>r;NZ2HZttu#jE-mu3ztOVgX`+<OF2Km3NySLbB77fB?6lsPl3el98cj=eJ!g9?Pkg`7A+H4^=o?H`7<J2JW_-o#s*W&+3dCXs?ZAb=EvVD$1x*}XV3pbX)~)FR)h(w46CAk2~v7n}#+ZxB~XsgSr6S-l}ZI2X}u)R0|#Wj+6LPoHQHMeVBmrrO!AEx{&hprMdAG5;|gklwM-5DxdH?O(*PK2`}alL>D<1u#Xhy>iUI2pz+*$Yw@wxyaQ19|+Pj1r@dJg4Yv;&%%EFN@E}+|7ZLbCRMEN_pYRX+O7ofCL_Y*Zk)|NK1^fP(kY1y9U&zd?s7PfurQooLXMj*oRN3n$U)~2u+w+m<W5KwFU^15^<h4yvGDvngQuh6S5c%H)ZlkR7nUIZ6U_Y-&X%8L5E;@MmARxe4rMU2A<aHIj@R**r}MNjj1gNUjumOjP)j@0zab;Bd}xBCRgKe--ebW@7xxHlow_*+qDu*{6i7ALjTsOnVP|z|eDlxAlQC^(xG!~_m3a#$WF!-}paoMP;iCZfQ7j%*i{G%I(JIaG4f>!YVl8fck%Pbh0if^sO@`uR2&!pNVcNMA!=2ZJ<KJ|Cr@6N0-y*Cr^6cnmOP~bJdS8l(T-1J8{kvL!Bny5NCx!5^BHm^7u%$(_3GWZt@}y+StV&-A@zgth<yuCv2&xQnfH9kw;c#*EtSPJ5*c37}fMAQ9yrsC{sO6G2_gq_3nw2&J7)D6r$JlD<CUiVo%Ga3Rz2iVxy=MKmS_wmr20weP;HOEUao_%6DplcTvcp1z=uXW7ha<7ZMn_f^MfgU%o0il$>TaHT{=>az1X<r?7RoBki%dF4hWGN2<s~k9>LU#!4tEczzv6|i!TpxdZ*Kgg<Q<OAU*88=GLh#4zd+pz|A$G9Lv2|jCAXMLVGw&-S{{%?nDKnS$ERa5GbV-jW}!wWy8!9ejkk?;lFAYjmDe1JkmAki84&d8c-Z2Z6@a2gCsZTmbH!;?QuE$LYl{@}1j6jL{2f(-#qboRO3be)`KrNE;I%W_VMhEh+5dJ>ff1Mhl<n)jhFf%Tu8(XtDy_GKbpAgD^`oyECW?6J1sdZJyj{RQ7EAtzWHbsvwb1A(+NYbslod?YE@bp3<zKAu@SlWzqt9)k_xIz@!<Gjs5?t~Df-IHoH?;<X@Fw}AE6rez0oJ{axLfMMa}zsG)h&1|As`DOZRyBn=l#K+)67Hgr;*?i)h78p{+!a!o}>{5w$Z`X;1-~dmlDwi(27J1mJeI{VsN$S4EI5wV!)#k<QQI7*iUYy=POHf6;~H1Ce7rMpaONt*j?kgCAX+nRy%xn!R{KpX5BE%G3&x|A7oqZ%!X>tvy}qbacEOT@v$u}WOfx~Y^@!p5rtqz2=QIIOd9%m6F6BYmtSUF<LH)qV@ab&O${n%cL}?Gr-bNem1tZhPa%>;2Sv4(AoTjs66U9DaC)eP2sHK!edzijsaigg^K>o9sA^kbRRU~K^>6pN)uq9B&^Xa95T=PX0RCN~%`H>z^&DdN(Ymf1W^!-U{xoLY@vNl7HNac)>5O3uw!2dj<(Bc#Wj<}T<8=0+mkGkg8Vh-bGCnDHkjQoU1HCHED{<G3CV8zs2yCsA(ADn-pVRnNDqXD<M>La9P<$T+vFz>8fAa5*`$^Dph}+AohVO#Imblr-N^6W^dZ?KQNd;@b5K3l*;GM!*56TlkMGDG9nD1b=<_^Vx;n$H4NIswhk~U014oaV;;pyrnV?#KAuWaGGOimlu{M%L5OM`>I5I8L14Bs2haT&@kMS_b~TcpG`zy}*Vk=Sbhc#fDEa@w-zE2D<4cc@X_K);j{n%_6a{Z?NEx_8L(xHL(ygT^gSk_aH=(aj2lo5@*;E<07tx$ps@_;SD`k{Wzp_N0sQ6!R5KZg5jd`lZMV<io>YN(_F1bViTi(a(2ElM!+1OC?iNe-toQ*y<moy;v2CW7EMpiD&wesyL~WHUOdC*%wDws64|+$;aI8L+D{NO_+@JdR^4eY`5xe7>@960Ko{~Yl&xlry{+=)hMnBu7Y0j$oKN<?-F9${X~@j!#KPXP<+~AA14!{_v(2o)W{?+27w%`&&7M4qjXr*lR<J#QHRb*LEz4K$--PTExdY2{`$VdXm`yq*+-$gPWtN~)CO_tvq~YhUpn3t6b9&2x!Hn}$k1naY6S9iE;}h-Aa6o!$Ef>ri}5V#VPUUD>A>n^PN#V_TdzTsLX5I_XjHO0Y+DFw_-&MXY}1nmCVPA44a-B$uFOxt%dZ~WXXq!QqMvLkr5JUz><<&FXbet$n4~_V4|Gr=rK~X#arWtHgMEg)#5}aBnIG^7JWa6>{7<#lH-{QSunMPDB)>MEi>E>0NSXSX-hs1xRsZOQY3#wfP18ZrLxUgs6^~w-Z=x1~XldEe^$z}m7E1zk3|s<1&^4w$;laSZ{NGBSuWh?uXKjPCXDL;0Rj0fUD~3vXR%wX5ySM2TGG}I!iHU{LGn61`T=5t@E4n>k@(m?^PF=e}yN>7)s8<gR14-W`9X;eF%a=<023P7o!TZ84RBd`D(Q;pa6ZXndRbi20!wwOzvmSSvqpC7nj}r%}3VRs@{wUKYhDVbU?yh(b=31ZbQ)^|zWo#`Bn}*m@#YN3=3A0Nzqi?TtWa(suw}I&cEKZ;a8yRFA$LmIlRG5|}pBM3><~u~(O38|E-aqt(0M+s3!5Hb7tLvvbE+iK>2~2qk@zS^OsedsXipX`R{@bCCjy9pp5wWJwjG=~rwtd8FHVqS~^vwQvG6>FaJXJii)lbyRM0?IRJ8~$s4wXt`)Vm)urEuW3vGt^z8gBpyqPIp)PBDl-g7>>Io@jB=-Kje_RO@MqN4H<2I69^%V+m=kue5eWSFPawS={*+9;R@^6bb8oK}&r@dco7N{nq>@<vtm6;jt<hUaX+d6Gh2uqvT4ma9biAW60wCxo!~8Q;*f<EM|p2t6Wtmsl7k;`8v5w`6`&t`Q8xzjoQtubSh%YZziNK=?K}RGK)nl1GdffOqpp`8#O=>pDFud`MhfEVFWfwU=~jePB5}))(}QK&G&^=kE8<X-xU|L{Tsr=;a-Uv0KL}LN<TgQ^jHxI2&C+EtCj1SR0^z{v^%iIJ2gXqa|eEt`gYStHXrRS!;#AY<??W8!*Vr<%%7i6diBh^-O1KL>u(OAE=}PKnlK+9ufwXZD5<OxI)O5Fmda7WwDOYVR+4u^(nER+r$ee3P{Y%JB4TUyI!O~ZT&;<;zx*F<_feY>fRx{-1!s)3h7>EuT5p}HpEA`XsTrn+$-&s}e6Q8V6P-#k%z@r5^>d7<i}xMeRFe-rC{6$7Q01Ne5g%jMpQnFm633L&(KhK0d~+`#$<9dk;b*Yb9GtyUtcg%{Ja*EnP8<VXA<K&*?q+ABoGzoUQ6{}sbaMZmT5n_yN_4IG6J70S$0mp*I%<i@%po&>)Uq#8kAJN$Z{@*tU`Ix0&*fYJtQtY|OIg-JA!%hyTSR68wIy-pGV`|eTf-OMjc<9S%L*-gogwyK2xsyY8H^Xb_gv^p($w=Q*k(SJf}#;tDlB3S=3~r1?daIOw7B#&uaq~G13q2p_*A*1NFnVplu9(FQ<&u!I`zep>3zP@+!1D>IZ8ml8zPG6QL@<#UqDZCxaO-UPM6TJG)mROQHVsSSr!mM|7iyN&>EtF#6V}4mYVI6E=1Q)I&h?gLFo&*pS~&jQ=b<!$(?5`@KYsBN%3E8BM4*QgpF#kIAZ3^gJxP1kf;GNDhgX^!=S*#z=~K}u)X`=BGIa_#laq1tY06IDZ>e`cm^^uP^B~Gy+`&x+!_^FTqS)<(n8Hj_pS6E3Z&=M4O}`WedGqpZU5e;0E2A{n)|_k4~kG7-E^q0O}R68J3Ni2syd!3)srn83ZI&L1h?!mVAcAI{v{3fFix#}Bb6x1eh3r53^*~Ga<+J}$$|A9RKbhgJh+je;T;hoBgX5{LUW-Zc)}U~wwQ2PCRI^0Bo;vDH>IW!6kH{@b>j1zcbo@D=TnI&mYM^Zsoi?>vjNKD?m4|Al?~TDnv`@%@tu+O)XZ8Z&Pna`y}b#>_yMk*(d4Cch!*A4$DOsjeOf;45IfA7vn&k$P?Rzh`~rJT;+i%SwtPH(#6Ll88OkfT2m$foMaF}6?U_LXXsj|ffFX#uAC*A6k;J&6sKIszDsMDXY}Uh@*isU^qUF#0?`sSD#Etn8=TI!(1m2O^zhxU4Iq=7lm5AkkUVXYz(`8`3E6-oHr2e1Xe%;}#4!bc07#6=5NfJYLT7kCD&D%XgUC9FG8_XFnX*>J=K=w0coNqur%IDyta-EVc2g#unR@UxTmx?fhH^zzD@!z~G-2RCxuuz2;rzBB|oR^QX`4JsDz(Gk94`8Rr5+#!;{Ad6|a%b@YS>xr(!f|NDV=&4NZ6sYO>BIxHWO;!mB&jMkbVOd-!%w2h=t5~dS+NMb?Svh-W^t~A_PzV=E*x7HRg8{hwF;r5LRXZIX%rJ|aw`uWzI_(??ekD6v(J;HQ>3cPgJA8h2r7UZfxmG6G8r_#O@$0yPvo$zzYH0t!jo$_P`h##`p{eZ2l@BLxFz9%!Y{yL_2LcZQKke?Nw+!hWW@sicPm(7bgb)~jhQN;Wm(#8VfvTD7_mJTBm_O#shsK^%w%x|i46N+{EGDz3nxd9eUcPut>G)`khc4%Q;%>~bCo;K2s)={S<PK>S34{qVhQ33x+_F|nKI5X4sbVoH(Bm`Pxb5cc;2oMf*l~xS=14UFT*5-8idG4Fw>dcUF^K$NJKDZhO;SE26Wh<Fy;0x85Uo6wTm?|8J^_Su&V#e!DZ#dqB7n<{BZRB6DU>@lo(sIm@7|*-I6O>Dl<j5r>a6glA9#Mu+pM1Gk=Gy6stA)Vy3YINe-SP>+_m!{zxKYW+Ohu%%S%(4#o|=2W;Xb3(<VPHXkHuxp1;8MevNOQVe;|bJc7Z!6d8%+CFwUwS7w%Q?^|}ASAWp5w(gC-hSTDMxyOU&me6whUG{OBJzYEks}s?w7<iTb@)7XB4gp7!rGFN^Z6A^?*Q!4KgL=N8_!Akl}Y}y5$%t}U60ucQg&Z+fhpw$$8n~Xd|Z$I@$<l>F35`YH5`2Yj_2oNh1WPp6YU6XnO4=N2>3;wRVX~r>aKo>O+li=EOvZ*zW`wMN|v^0!cL&uU_Tl`+BYyr{Ve~{#Lh!^g)3g;CT=2jGHdHw)sm<r+_O3gH3{@jl!BW)YfX?iKWg|2g{R`53N<S*7iff1Nl)~yi6XXLh@{N1Tf-QDCCrHIe6P?YS^Hst8cFr;*&mq*X8Y{CRx0o>G#s8|M#WdFQr7foy>jGW(Lov^4_}DI-;)Qkv5?66gpxs*AkkqNIyPXg3}_R7V12(Ls*UNM@eo+UMB-Kk$x5s^*KyNFU~zVc_>{Q(EB|S_ssbF%5q}=AJ%_Tj9d>5mmWKO~L1#driKWFjOJW>$hA4x-jRCac(uw4WsNiN>jw=*?T1u7@)z41C!VeI(uuLT>ma1J~p%AjiB?;KF6pcTC*OkupVT7;)%+b?_i!!l<I!@B4=b@b(ewV<frC9M5nQ-gz6?r(plIIARIswEsxa~G3Px=60(UrbLrtF<e(bKs1am<u%EncdpV(hfG;{q~k*$veBV9iQsxiCEb6l~IB=rIj#-a4GMW1ueO9#f36%os=KtJLfxNe>(3J%&@_M_5SU?Xr&0kFLQCZ_BO!=65tf%_XzJ7(@&9qib6mYs@u^5EV5{ha4BbS4D}O;*<{zdml8rhzq>@dbkd6cQ+oz<yl9~9*RU9lmdTw+69#d_dk+*VlW0mnrh{z1^|zJMOD%Jp54Nf($klw=j@<{qaY2yCw(u5UJB9`YqUc2*eOVp2*q0U?xi7D_uR-N0J4Jd@*!)*o3kKO!7e)qVkkrUjo_M>3eeY4XQ=;z%s(NqRG?#}u|0g=?neRv-wT&d+$g0!#Qr*12nWyhatTY;zJ-v7ydZCphtk1mG9AF-J9tj=QrUCHSjVznf$6B9fF|Xoj6sJ`niz8Z8vwe&k0?NlHg8e(p;0R^t6EGoc1ak{BUq-adAevl*FzMZ5=ID#H=64^`;~}`KMUv1L<{fb=WFgQc^&)FSU5C1$~Jnzro;dpU;=r;SP+Tsf=Juc2KV^pse`;71!kOz3Ct?s0hUROZ{Z!|!4e_1ldz2Ru?~sF$(Mc{xe*6$G-2fKzND;JY|}oSa%l&WU_QE8;YMa%CH$q^5%&%r@}w1d)jj4+TU2y}k{n)B^&^i9B^Nxr;24M+ORhPeY5fzGRfnLVpBwD*lg3Y588e2YP$Wr56_Q-eGC-gDfMettq0!}(d)~la4q}nWNGKT}3eDg+lQKx0nCFS8wA2x^PQFA09t<i-ACY5#!Igw7UI;;2pOL{lV5qk8!tVdqq00(Ka0^fMC8`<NG;!f?7eP51cbOnWmCJ{VQSa@13ZR@mM=5>*GQ|x9ou-c~rDlq`Pkf6RbGcGXVyqZaa8Tqd`fZo3ISByV`ansqmfFp2!YPj+rmi9i=Olo@%ZQ*h$3<L6?MxfH2G@}&sN{_y`-%m~QKgs%D>+B|R&U`$)@0#<D;c?zm9fwjx((FrM%RGoPHSM~je~jeu2F0}f@fy4U<`q6Yk$2*lrKRHlDACC_d#K`=NEJ@T;H2JPmG$~8bcoGgQ)Bb$<t2mep*+GjN0JSaR0OMIR4uM$ig}sft#QXSXMjRyMK%kH=Pbb2`yH`Fu2;PpRUtYR_qSqP3`(V)geUlk++eN!m0_REU!ZgGFe3V3Avbo{82bx$`8}-^Ptf2Opc)Ivr(c(_lM@1=*I^u8s^iey1$X?{-GRDn*e+-9DQEX+&i8A4f26rz>Lz@VP3qge|cen8af6v54fhx1<TXd-QLn+^zFSO*p#KurS;zNZaY+&x<cn*I8zB}meMmvz77rU4UXiPNTQ|8orG3Pk;|I9sSnu*T{;V0635o*e~!W3{D6wX>bgOHYwU-?i<hWJm^xOtbbt<W?zuG&lwn;M#`Ty{VIw_f`mG=z8rva1z^}@sLA_?1l{L6Q!}vM8)+uohy2RNPHnORyR{OI{3l9~UploBU3W|J2t+9=*Y_sx9{*r8qcZ`u}{K`9Z#TJhtkk{q(Y;?T`LCsZzp$bP2H3}N>J0HPL3bj!)K)%V+us0@Y?~x}iD^xOBO%cG9wL|itAS<t7L=`I$7xifT9#ENZg&0o-MpV2O{0nBdc;dbSYd0T+$p{S)68-b7gA@~2aq&m_Jq`t$4OGi)9;Xm|dbPtqzz7^ovZ~B<^JFpJycJLEnMgtd!KsQ(-*~Bx3l^Q5)|5!z^S4)%sBCf`<^n3-8wJn~e9;kL%~rApVbXcmkQ7_(#{FPcH4f<YI0YAjN4GnQ<R3^L%@c}k7>tMBIw|O<=BNphtzMui{3XyGdtRZhe|nc%$7j;TYFgI3;c>3TvI-xiAD-jO_EgS<w&NLS<E<ZYKFVdcSSchl&f!@tqpq)IeY;cW7p*g8Ou$^ka1)-Z$2ASq1sM#(`EnRnHSdw@`x?*Bo6RY7CYeJy-o~E>UG6l;M0{c+wl}G4drr#xlaEI$@p36pQf-W2Ujx^85X+CdxI^qi;Ujvd!=k3TJ%Qvc|9bSfRtreVeE$3|OIzyD04%a?_q9NQ6q=_88X6Po<_OdeD4}iisB#h?W|I)?+j#sM1#YH;zIJknVfo-fM6FoU^;dzY)Z<V)kgCQ>yf3GE>@i+6p!aQ=R7Wc7niD-nq#fbS8GX>TGhDs{fq0iCE0(LPLelXwkal{}g<w!GT?$I&3lvem%Xw>eJAmOT=;-k-d(`#;AkSV=I}%i!CT<R*F3Y$Mn$FN7`|7S|542Tfy8;3BFU(pbt)h&CBVwG49;@I%L{ZM)Cx`;Qx8}RR)-fxQl*cgfgE%Z5^h7Qfx4XsfeFem7#}!EHN+owWHN}lILiLZLEYS?e$KZS_<g;&f?E2s<3S(SBWJSllJP<ufr}RNLP$Y^Nv$(ZFjlVW8&&X0R1aUyp-Z)la1%W^XNrRKXc`%9?&07o<9cX$kICq0(edL-b0AsS>m8okEwj+#SSx`e7epxdBt+sdDZm_`^Ut=o=pxN@l=WlmqgKFI<pA2{C*#8ME<KhF~N>X5O?JQ``orlJFOuIWz-ob;JQ6*w9my_YO#aY@?U)zYWw(wE}u?~iZvSGwI;a(xWj9Z6uoy>rpgS3oaPrvd?d{>4krORbk;2rlczs$XYNLmtmdjZQRHt>v;xbdi_X+c-o7}gluZn7<FC|b)D*9al>bR108^?J&~2A%H9#+=xN;=e$G0%;fgjCvFn+J(_t8l-0z0171_L5kD)wnoWqYYDMNLTGE<2}I=mAl_6Xxg?^<s*!sjqS93=bwQ_<NQojo%pmrxKp$3O%sU*<`~NLW5e=kFx$5H}WW$u&ptE0@XWTYDB-#3HLd)Zv0H#{#qKUs>Rw19#B(`~_I3@xeg$1$M4$83^_nvfwOsv><*Z}?bS~0{FR?VVAG$^yj1$gQI8gYGXBMRG3+vfr2e_JGa3IqXau|iQx>0wa*QQhlXRo@(C56bHYr=8~!BGx6T7`R3hO33_6A6)J8k#xdDh6C6Xk9!Bohgu<Z)4KhkB`^e6ygWXXPYg1dL_z%BBwS`}?*<f6ObTOfx)A~DYN!i#gD)_l_KEXMLX{Llj|jG1r&X(wC}3psO&Bhf0v-`H2Xzv4If)(q?0)cIF51tChjO^x&7Go!(UGxv#cokHpN}dd1hb(#xMDpIl;wKm>zY{4;$+EZ))neN%=YnWWx=%0O^mGQiB<MJFg{@_lbATK=+>}9Cb5Qh``Ibd?%n7?n~TfZ4+)+dsAJY=RRPUP@@DA+I`i7;EfZ)fqGb-v=qQgv-Wc=DP%!b7W&Qqh6YBo%-+rDAxOl|dGhK(HqDwmE5n#uW*i7REf2f4hExQyfClDvXDO@{#j{=b(s<1Qe-jG00;L6X4SZtR76eLT%1D~K4b%$QT%P_DK_d!8&@K90i`88bSj;&gQC)p=utiJ#$qy#w-OpweV0mI54J^;vq<UOW`&WVc}%EU#-Yu1}EKggB%>&DZ(=D}}ihSeUQ76y&<P*%ePV=!7}nh7ea;pts~`N}i+{}ULRMu<p|(&$1wcFHTkyl<ZP%wg-QIGMg&Q<^s?Wn-EvlfJ<#!Vr+6NcjT1uG8@ZzB$<8b1J6wzKrMD=a+R8C<h}41=%SHTjX*y#)*^Ia80=Z3vH=5A&z)fzk$evp{@eFLWD@D1rNC2(y4SP`h>P3pO3WTLUom9`SB1B7)8sa@wya<Pf!A~m@}|K*<ISmxl%N5ZdOfXn{Z-8WC0W)2VWQ{mbs~WP-B>ArK${)>WqAGjUyO!JfDrP(*kU!?kM-s+srRr4Q%;U5}5$4mW*N_xs-#9&5#dY8$rOj_k2|he>Lq>uKuVvMqQB-76b0<6!Zrd3k1m@m#phDw>bIv3hJ=-;8}~EB<tyx&2xCsSl^N!&d~dsF=F14{1#&DvX*u~mf@QNm6=ZljZ*t%Gy7SBz<<Z1bJBQOm<SeXMmVr0$5s`>g>-(oi0oG``!J$ZX|HWz8eGLL``?wv0`<QQlc5wuX!#6hv&b7I*31aX!)No`KyO0b+hoJs?&-HZ4i6WkBr;lJ?{>|uz(w(mb|w<~g{lCZTNA~SUJ0{H)}V$8wuO9ou4#+Ql3KCuW!ie5KSEh8N}2$#`;x<RXcKq}V!-bF=e(_9nGr9<^gIxPdCoIp!U>19oix;o2}NTgtQtcSA4J$!6?ap2>lSxvjth=e3{GBy6L>)}te`$EUP`6{sxPvhSnc#i*HO(Tc!Sf}!C`Rk?s%b*(@48jRTJXAu`=}<5}~L!CEpneG{UX5ii9y}U}M8S?$iQkuo>#My1QA!nV?7L^N$3wBKTwt_-HE311mPiNm&r!1O!Q0z=5CaND4(&130iDq)euR1)|*mKSZ1f9syX&&E3)butASP&GsjHUC_pJTKI6pm>-A>jtmRhfVyVbqTW!l6$IXjM^3P3PEo<k0s))1TLcp9o()`CT?;&zD7qgb0g^CuuWsriQug|$pgDbyxJ|-2GNcjbtBEH$nV4FYRoi(JvFLvG&jLn}cB(LTRZw|YIi_M~2pFjD`XYidX}@S<o9M?L98++PL_qBTfA3n3u^Akjr86u<*Ao3j4+70}U3>lND%tF6O1#m9Y@~@D;T;^RjHF;m>E}4b_m8{L#pv$|`ZulmdxtANz?=sx&k?;2(z0RWv*+Q7UT*}%=$b+9#F^oyqHeaZL_1q}q4l<D%AEyEo;WD$H_kLLzhi?iV8>QlFN$0du{@KlFe$>ouQPF6U5F9%C1h%>Y`loBqM8n6CbKdC<R!UKQW%v@1s&<ek|=#EKqr}pu<<WtYyy5hB2_sjb0e104mMW+p*ucs2yW)P1%{)7cWQH#fXY{%J`y8d-nAgVo}ty(ssH*oOglFVhWn2eyLf$zh78I9%d&mM=Me;dz9e8jC=W5gS|rAGB4$i<`?!)URfIj^z8|jmf*{5;CxR=vi>ADo<lMk}TRL07$}g2k(Fx0hjUO1Ia6dCeCBR12XLb~EyPPF@wa%OEt-y{2TVX`)dZ!ZFQ(iiscgmCfZ;94JyMbANBN$O@e|8l3X}MJS;`-QdIb?fubF&wdPJ&=Bv;~WMa3$&VCHd2g^|g!b8Z1KC(XP9%a8L}8;sK5hd&=@suZXc1`C$i<bzT+Dohe$qMtx`G#ISNC5o8@RBBDe=4JD=|<D5}=h!_}ck{1$WGmROb8vrxalHFu@k=<vZD(7c0s+XciV6W|9=0~>h8VKLr%Rbl2hKm9BY&MhTq*wZ^^hyLyEsW8ZS`456`NgP)Uu0ja9e_0hy@fx(f#6*|2l^8%2DDfL8gP^rLBNzz8z_pB&SUo!oWIZn{uTF5s{kNye2;e-de&~k2*cj04f!m`pZVfT&}?|Jw6ZrXnPhBh(}XIDqG$_(Qvp-~Y5`FJ-J^xg4;t(d_URq$hO)2iAg*(zEmXHY-6DGQ)Ff=T-vb**mTliXE@6RvtceLWsV2CVSPuo8Y70~h=)V11f<2Ry1}ID?$w|qj^-W+dmuj*loeY_jgO3H}yJ}0^bWi@0cr_~)3Z>n>7=?u9K)4g5{NEccFe#KeP2NPk?&M+<&-5(lC5fRt&ojYYi3{|K#W+@hpV>*Mqg<~gPA9ktKXwy$5*L%$nHfE;m6aF_JX}9MHm5<`v&!h`&d%1}Z}WE`3>sb4nI~}Do2_Sv+ZVap2K^%AT&rAqA<fCTghFg5aywVtf=to9ZdALv${g~=M367|dVQ<@VvB@Opg3g+eG;BiB)Zd|E*DmXR5W%IcAiv~LOPdR7D<bx<y4|7ITa@oLv1^k$R|;8N>zw!RKMgtY3fg!K3iq3K0AtJ0Z_|WN{j&7L{F|6^xhn!T4TWiTC-Lh8h%$z?9ef)@vr`<9k;EO7US~q9m}O2&YUZHaQEKp)bup5YHR15czU%TW1DS<?ds(?TW!l&u%UO?<H5B(`kjE)z1i05pG8rMN=$%LXa=4>Wp(;etJ9}Wd9*bO9XPT>ld?9FHCZA3nIob@i{SACEj;a8?Vxb0!v2j<X+coz<fy?j5|N{)Gu(hRklek&nI757Vuxm<b!>XzNW)5du~Vs~F_;VqlA^nLY9Ma>>&?m8S!rDu`S}1cqT*|R|N7)U+_+c~dUS@CIwKrp-`R`}3KWM1LIySir^1dNwfG@X`xrc<`Q3!r&gSF$P9M7HoF4gX_;JFWcDT0I+-Omw#C89gn{Sk(2lkLX3*lp9M;Ly5<iL>>mk0hdw85#}_+V^chv*5b83^OLX&lW*!;c(0+rkWcKXdm;5P4x#GvaZhL;U>SM9_441*BET9<YW75&>=hzykM*E&g}6?REOKzhGt#hE%A=AZH+<{ZK4JFS~N?e#uUPnFd6LQ3ZUlLjvk-peXB^msC+nwMs{lYDJV!pja)%U8wY$Bo&0o#9$yS)3CmjftA$@%E<tklCKd|kDW55H>;{jB;=F<1V}lpLf_0uro^YM^y?Y?nPV}=aARi;+I4XIDS^e$mR1226aflaygIr2|5ZMo&BpZW>-2pcL$z3$ZhC%0(Y;<Q65>`MmL>6)eF#9%p<Akgz(k#XHTUjf4fN{^9{KZU4X49y{jL1_D!0S4amVA`#UtC%n&T8Fr%u|>pPjv2h5BFTa~>?EaN*(g{<?!+pOfzR>8qk;<LWd-ErzWgOoShw+jZ@e!eD&nr6c@z!_N))Q@hKxU@jT2e?i9x?`}rC7}-m^=lQTz$^nIEt>Zdb4q9LtU(VydF;NRXNw%&G<W-fQX;e}ku&~HpvGNQl#%<y&Gb^()yprT|A-P2N30koVbSjlYIfMF@AeLpa_-X=Mt3D2-%H7=vP%}r7w1147wJxoeC!(b;r2Cm;$65efuB~HE-5uK}=kB50(#j&&%0+AD;>@Mc%P&Y|mF3G{Q^X|{Qa^)O9m+0qHY(>FL$-FOLSkx*MUu{`Q2shb+EyM|uywiAP?SPnlrm$H)!WuHmqef#Q~|}3ms0YZ<&#KSO%w}eQprKz&oR@$R-qKRskT$Y*Gm>7jf^HvQ7gBs)tf7ez9=QD<&|6gL6|#}Qofi<p-Rz;v~pWis#85*WGNBqMfM_tZ8OKV244%@wsyH(Eb<kTEaZzzhAkFMX5|<|A(!r)VPN)~(eFDGgS~idZy2ZSm_n((*?l>F-*@`ptUs0$m&sPLm+C%02b-g)lzJC$00MI$02CA$4#~tqp-?1+C=AJa1mVaPmn4ZRF)J#jhzKzN2_P~+001BW0001#`>{Ggc0!<;7o6c-e9H~+a+Rkapf(&JHd<*TCW#P*+bd1}JH&ZCgHUz0B;<kC&`6y)l!k&RB=I#UAj{e!Is=Mp&$atjr!fLfdP`1GO_O6@o`D%i>HnxbZ9s0=&mxMoZfV!-b42vMsIl8cIk1gf4otlcIOE<s6sk@{nnYRC1C1V7e4wR5`Z`{5O{F<kCwAwF0}TRx57H7-g>m3oe&rC<Vb1_ErE$SC4HIKjFR;+~@HU}zw{d=B4}P6YMfo8K7%&jt0mA@ejENyyRJa%0!sXiMJq=DhM-bglc!sIjiJy6JxyKAloO{g(nP+0RkM_jR3RtBRc?+wAZM^+waaamgrL-sUj#X{d4^eIUPyjTEIZ11azU|VBOTH8clK$L4>rU6=i=dWQ4KAvowOYBN%yagknx(6A-TPp>u>}|JHp*VreB#Y6k$13+Fk`~O1uFBnN=(Bs&bAW%Kj67vzW@_Hob{bg(OUPy3#j_`Of-kXxmAb^LEZ0V4el7EnF0{L+vT@SGI}{-0sQmGoPTw*Vj=Uh$9r*!2E4UF_Fh{jlmi5dkON~fiG*KR4`asgqsVug^Trz@bY};3C5$BaxE>M76y}j@X(6O%qh$x=vAkbFl2!%}tMtYS{(ZJ<>WO%l*k+qh`G^`QM&d)~97odTl?=m;N4~zw#KHPlND|MzzxY<&Y%8#7Lmda#2*7D;bMK#2tTP`Zj(3LacBVUe7c<y2Yd{<Trh8%#8{5TL(g6COn=Th`xtQ*peIy3X7b5A7Fk=2hiIN-ap8qVjD5e^@=9=+EU0hOyiY-lvVbA`kx=~3Nybbg!E2V;vt=^#~Pu>FoC35uoo;Hl?OByLkT<;lHU0irPin7Zz*n)I19(g&6M&;TDn*I)T{WCzRK85K)|CO-kEm2kQ=@bk%KwF4Aa5eq4ZIv(9fb(#q_aZ@ZB`8jy#Fg6u9R5ByS3S*f?x;WG#1ae>qG)JJg>szIS7EoyC?Q9aXjJXNq+%30lN1so*lfVzFhQ_D&wtv23Y*BzgS8FA<wU#ycUc4LuNsH$M{M+QSlBtCs;2FPOc}mqVFjP>mpKLU10o|9vIQShf(YT3XQ<~uP;6;sD@$>i<VN<4XBU!dPnl!Ow;aSIAVHU8+4at%PZ>_z_YC@1i%d)`1Id=D+jzQ%zy(alN7M*|edF}$m;l9OjTQg9I4<cRfPo3dLhgm-KuCttQJOx<qq*U<!Nh{T6mpK-7x>~ffJ^*;fYC`A(57Y-RDoX=N#)l24@E$liTQpa!y}Uq5G78_7o397ysE*I<?5i$dHa@-ZxR8&^<^ZCGTC>GUtAdGnA2=_%$3+u+Wg9&f_ue#tVLIK8j@LEEIc2g4dQsFh))SVALKEA7AJ5c^>d&*_9m=UhodmVZ2ON7d+ASxufPA}F73=TdS`)H=seS9@?*P=ef(DvB>Vn=t}KGPu~^ma#+)2j&&uS5H;*}$8;&k#6U}WpF$>}NO!qou>4MbV?w*a}V6={g#}htG`^fq|0C6s|n19?#I}+UKzBfbdXmsu%vNAPfxewFXCCJ=uDlLl-r?|@WM19{hj06CFPuS?Y3_;G3SJ}L5YEAQS_s4ww2QqL8Pc{r<F*X-X!C!VMqHdAqEOSHwTIuRcZ7rv4w6T>c5Q?Zm7oz><ILGyf+WU%&>#A*RC-<MF3pwBX1!{%N4)wVnCE!kCQ=7d94NSR4dakMK7)bXeR7R7ap`J=!8BdKA@Q~L)&K~Hw%MV|T#qHP=Dc!n}aIR0|_T~703~VmRWQmMhr&mBFD*xt|kchLZZkIyS>z|sMT~N?nYA6;x%Jft6XAY(O7DOFsN~-MJlI+3QTAGA<CI9^zs>D3DFV4k|5-KfYKiVkFyGRQ!VQSbAHqD}*usoluYMKovD_l9c{U2(w{{N=+<}>G|gA{G2&at)g0vpU1$uvC}E;2UH+{SSXQRa6lCzto;Dur<fe9(UaB3_W@UjADfw-=U74P&%|gbTK)-;$Qn{<`Gbv9{AB$`e49vcM70VpCGk*3Mbzz1sZcF6%@ou(nSk=5Ew5FG}$yOmuwP%97q!Ra{O)`^5y*+)UE`CRqO0iGTRNYF!yOZX~KYi7r14+Sva&Cs-N5%T*c;l8qI(=cy(|*7`f+6IU>2E<5oFt8^|xGfS*}6N-VKyNc`C*F4go#1InSnA`Zd2PVr_CoN}zKf#D_4#k+tT)wM{O3o~*d{i<@EZU94m_@voWPV3R!rPa`ZQS{hQsjY%STQ<X?6VtOHR}zox?}J!A2d^h{yGca`l_?KGuYZp0g9p<OJLpwmLx9xV_042aSph!$w1CEJSG0Mu{vwid$-DbxG_-za&Xsoo6wVDg;>h2X#3(**Y3O_X4y)ua1>V}=OoByYI^1Y;v8EQ4ZO!Mb8#*}a%5&mW2(L9UYrJtC<lUesXx-P4b-Ci2EAvSE|^)ug$R?w4&1Q#7h}_lx*B>>(&DM@G++@B9u3$?PI(3(OSKxoLbV|-43MHpD{}WM0-Ui%-&4VX*6v_X(?orSZ!7k+pFZX(Do8M*^N3-Xq(54P&m?q^GI2mhkMeY`fba>k&QMzlTn-J3jrQA;_`;+KAsSTE*1R2m?v&Z4pQo$I0nps6T3|`yv|9_y;HF6bY^s9pHG0<2k`Y8uZbt1MDp{N~i`Fr!xU;vxa9B;UO*oV`=lj*-o)@bCIo5z07xd&jIFyCl%F(c3g<jEV(Ho?7#1p|0EPpF(hsYSAa<)T6A$kCQPk|>Ouy@BF(hzsx^6R|H3iduU?6XZ^6jJ?B9w0`BEjV8Cg;Au+AybMiSMKFx*1AGDjpx?@AiS=Tfiv^6WubF3&)RqLviBWSSD0G&?I|}CskE(^Yp2N>R#XkF&BRw{DWdmB&=KW`0OHN{9J}GR7~+k-(kHv;j_Yd)Z{r0ct9Lz6|3j<<Dv9ikqlp_k=`k5bAgsbyvRNVd)`ex&cKR-$l8x`$ve8EUYqQ5_FP&eqh>_%zB8rX;G8{A>%1?pWUx5ywG<_&&_vQHkdK>K)v;@t`PJr<UY*vGmQXMhk*zcDIfXw1E7~H+aD)!>2I5G>PMDRgbF^ZY~Zd1L%wY^~s37jLWe1k>N@&d6tQDsyI?%NP*uF->87jS%t$!4aC**T&guD6a;bCZZ``d*{rd(tdAf-PrW>*~BP^86x?2SV-%9oR_N9UQ+W#0lMMN;BUHQhicwHRK=aFn8Vp#KyO|dO%j1h+Ecb+1LsxRa`NxzFH{&=5l}n#Blp}^#pr}2Ear&C)k8K(8I<?h}?4Vxe59WxXOUO;>W9`K8K8Fj;DuJWHe3yXZ!Vw+3z6Fq>EEbMV@DKAmCO5T0)^+|1r<k50*cOXAlP!QIXy!2`t$UiL*ibCEP&1kmF4e{E^9nNRMv_wsPUeFhHO?b5|4iFg+IRoRHG9jiAR!;(&O;Xs-kcP(zs~aKZ~t5Po6LGbq`kMQQ+*w9Mm)EN~0nhkbF7l!Xvn;$pMEYCC>6eJOXZ<d7Qax!<B-wP8Q_P{Xrc9;-yv6#cgu6}N&>!hDQB#zi9f-D+3&p)&(0ui*l>FB5YACW5qAv?F)HIyTCPl)5DpfNrzWNC*JD5%J4ZABZQ^Fsw^2t|B;QfTt2p1_FOw1m1xxgduFJqi|`JWzXMG5O<YcP_LeNll1Jinwi;%A%A`Nek5T)qdcVS6U$FxW4uI8{kWny?|s;6UYvvAg5D(OA#NLGuo!wD{tC=F$?F(m-I9^v&JKbVYoe)cR3t<iJ=#KmNemFOi!LFNy2?4lKsy>?NnOkvbcm0sG{QN)o=Mz#k+f*M2DoAOJbu3BgH}Y_ytX4h-F=VgB<<^l2+Mr|<M#GGehG;KuL;{T1ZAcqVHRSW`o;OHcCt3~1#Y<pR0kJr0V^?y5*L{_dwE*lRs+Gs0xMlwQV;TY()T>;qf^-&fom)T*+1(GN(}asHi)8_GuN_(9UWlJ(~<6^=Bv_ET|iUlAj#;pD=fdM8^^9GeduyPg5{X2Dq$xh^#C$<QL>dqTQq{Z**P^)(WANsf+wFks^5MAuGdQtBI6N-4#e-9km^Zwr%33NRIB><XUw1TS>pqkcQmtdxx?@sLvU|haQFzsrqaz%5g^eoD&kB7;+|cUBZ#*1Lje>-T91a26nMnNQze}`xt^3~vCg@k=8y@f<<Vx6R8fZ?t{O%XXvN6`t2eh_Lbh~{%k=h3&%5*;+&RERKP<>UzMVGdB_T<EyKlRKA5nB!aI7=WM)!o%`K{TmwP_&g!&AoaN^xxicg4LxhAhedz)HwiOqvxPsu$^h3#@veU3i`oQLTAxlh)HBH&C9h?{d{X@L~W350m{ofO5*Up%g@4epVnJYeB`_U~dF3Z41qBstHa_Z@~!H9PM6(L`Mfu>ffFI&8SNq8e0pOGqvZ55#imW+Az!4rW^}6%sQ8lNLNH?we@Z90q;N=kC73oRB&HyFFs=GNs`Ea%@#|>Ua>!}K?kQVg+~}rYUg|M|CzJGvQ#Qi>RF7&^jFzI0Hzp!3om{3&TuIRQi3naUX+!5B$zNxvJ2~;f%SJy4udt>c3`V_QD(B*PYYvJ>Frt#>mV-5m89jAh)4qH*BcjYs7H%Zm~l|4I%pS3@k520MKIE9&d*>^I87IH3L0oV4&Yvj<5ssmf(R}qRxfZ;&+k>?N3Nksz_FK4e`!2O^_HuBJ^NIw$tWqQQHEjcD(-3w96iVp>K=JBy;xe)h#OanyDx^RPqs>CCzVN86g0?|9F3uLL&%DL4Bm*aLf@|hx^r0+Pa1sG>-pGMX%zz_hHy20&wT*N8AS&<#&HbDVhyY^ZUB>eB_&VL%01sNn+rT$o1eBOSwey^K`bPEXZ>5iN)SwJ$>C6R{nk$X8l!=4Q{~-zt0|lnX&7~7C)`numMbe^6h3Zi{vUAR3RO1HW^5A_9Rd}sym|>46q=iO*zk~<%#l{R4xlmoBSL?8s5!l(iP*jS<$t?VdT>B)D{CLl+H=+;*lR@Nkeer;lK_~A5@qY-crtnQ6i@;Qm<lHt>S}B;{R8mFeYW*@CGpY}JA?y*b)QdAK+7UtEH064GqL`nN5my9KKwV7fbV+!ESqR1koAbdj5^(iqR+nW4yNVO3OITDARlE)hJh9U=#~b-4ywBtD5VJ2^kSgDt3}wzdF93fnOeqqLkEqj&jEpxmW&njglyYCJ1wbZfV`gIr6<Y^0YYjGV}LoyB>O(z3SjY;4CL_kDqbbxj&??cUxsZ7Ppy5g+}SL&1T&p=nCT1GJn0?wzf&d75Tun`Lk6vjuAZb&sw#rMHx^>t<;1*qs`J>@juK$CDynK<4gd%km|HSVJrZQcUViRbpF?~pyIqQ*8mYKtRF{bmMKgDsQAwy{;M}j!dqD(c_$={XB@&U;a719>v&*v6;)AvyRn1I$aj0n7edmVDM97smCiM0CjqQnR_p^bl6Y(tqNER9CJ{xE*m}wqx6ATnbjL^p^QXrMX7Z{}`;2s|ld?e+kBQ#EMC5FQ|XgM%zog-xlDqC%C`BL6g5H8h6d2-{h0Uvf2E^>kwjPfQgollAj$OW$yCiEq_3dvleoK5&pzu2v7Wq~ckYF%KGwe5hf0xLF>Cc?^A=R&cL>ulpU74GHBl0}DW{J4}T=>B&ifa$pqU!=8%>mS^0ZID^#AD(_kM0l}3Db{73)XhDBaKGEH@&Vwuix61-MN;b^l`Fv1<|kTNDoy2{3ylag#(YDITX&HAXuSHgJBaAhG#V{5V<x-dRT`~f8=F~R;BOd%(qIx4Wu7hskoOV7!uN!S#R)L+k1Nteazx1Sym!J?k>$_SYE@B|O{SwP=j$3-kc}}d0WTq>Dy*=nD|EnSJNNnYy>8F~wa_J}OC!QwZxBtK7quuzo+}0x>6f}3z-_aRrd^A?yLQIJ$rUucl^i`-Fe?pc2cwAOtKi~Ip_5+hfovCW-Ukms=9a<4-@#|6N3gr&@u#BIu<}ZY!}|dysRB-n01>F-$#JPa+$}y}xNbrCXDd=_(S^Fl&jk}TGn;+NSP_b~F5tXaWV(3@_hz-R*bn@F1|9UYhjtV-T=H%rMD*x4O-;>1ud=-NbW||o)GvnBVTW1*|27jmmF=0Qe3&=`BES}R7kon$_Nk8vJ+A`^PA+h<*u#QYBL`XWhujd^LoqNB1jDXNN&W`pm<Q-f=XxH#)B7xKBTL7-jZ=fk?rIkS!!ImBZOfJmgM_XM4DB#hh3!yYXxK3W`u$%(<Nsa7L{R#wW#dR{6Ksi!1!&wE5>RQ)l!W7<F?|ha)ft{<CL7D!p^-jp(?)gw9Q#hA2|F*xiu^a6$NQAP<`1~wqIggTCj+kr0rAz@LN+&g)qL%-UF=8yIwC5m%$yUX0x~^3NT5l;@1R^5zQZN>PTe+W93>z)&o-hDhGR_6v&rTzX#beE@8DwCGJJ&~vYeP%0|lu)kWT~i9K;gwKS^j_ucY;9$Si1(S8{w<5;_izr=UfNJB>t)t{J75NR9Rn1=XsifG4BA+RXUo?dph>rUJ#{IJQM~KtsS!U0NTjykK=I3)h7PCjy<j6m8t;fWVPVRaft@p)n%>V4P7<B!}djDL2$TazESs<JI0s<GABoDJXm(3UeGvhbRG3H5RDlJ4tgmFh2WZ;b1Z$X1pM`SHEiRI%8-D0>1ljqSnpbPAs|Fp9+SxJ-!XiYt3;73zuCimT@FxP|c4qBj5j6m8m(S%79wr26D>n%Sl@ci&2k7FWs|H=uJ|R<+e6<6sN4mM=Hxpu$N-340L2r^dVH68QY^yxq`44m3YxZFb5{pc6@uLbODE`gean5BDM!fosQ>t<2E4UiMhgXgb?}OksJtZevn!B(LYNY(s2>d-FCM*H>oCyXW&unmJ8XZ;0F{4?1U(cM_@wKn+b$BS{!NE+S%y77K~vPAU%?7S=5HE7+!Y4WJcR~MAqNJ3e?#-Wh6BNFrbf|*h^MH5WNRqOoXi+`dWG;vg^wyHPPZy^|11>Ha_K$uRW-N>mHo>@QSTXbVV@E=%Fxuv6N<M8PTafQo-!49HV?8Rdo=^2ra@;eGPdeC-r3A8Sl~4-B|dStOcpdK&8-T3RA3@91u;p>)z}(hEM&Is}*8=zS2%;de}55jVoB;huGlV^JaErN*$#YGprMBU&9++V3Cn*3onVI#B&dMS3TrsePoN836B!7i=^kdZx|YGyJ}@BTutr&Sz9x-o4Nb$GTk+fStP=WwBjghVW);2#)F(r*|Hd-f)m<>8+2X`qQQvDJOZiq`dX#UIsGq$Zvu}VE3m=pnivtmGe$Go6kTrBz;iU?7&gf;qF^UF;bRR=j+EvmSU>u00a;&D4x=k*M`9StGGTZRKic=qn-BRm20-pOd%#nV;V0upP%~sV>}3B8kZyvIA~V>*{3Y*sXNCY|bJ<7xPNI#`XBBP8JKN^+u%;}Uu}mnK$;6Fjg@|#>xZIl5GC7a1F<Sv67nTTTHTIh&rtuhm8}L<Eap&wt5mTK;rC+l;^$NXZ#GQbmMDKK)en0_{#MCv+<?u^ieTjj#(((POPzYh0@am_*b=4%+EL0_HLn#-XRFVA?QRukc^<Op#X8oZ!;Ois9)$G9{g$;~{0^B5LWq7TCP0NE@zs-(Kiq-SGV&5um?Y47!j|cAZ?-L&6Q%#Q`XD8<@+8EGUwaJ8e04*vpB3$11V|IWtwlU*Gq_LNZBV8~;2isR{5})pl=y;$Zb45BL?H!~Q7E&g#LJjajr&t99f)+##F+gWW^;2c2fNrf5LkyOq#cQ{pT^g=*156JjdSxw4u|^qZs5w@%YnNt51%CN#V4GjFO@z?q%(`p$tAP_wC%4Xpz>+t1oYhK|rS<63YP~^DBO2<QI`UuVI|BRFm-O{aY|0Ye^7%K6&;i9oR6Uwxp}bK6O=}H)zMfBG+nH0Uwl)i`f*EYVa)*M@&1Qx;`ePsjEJp|J41@(nQ(ik~0WVpI=4lp=Ys1C}xo8!q%Lq{h>9#qBl@g7jm|~|Xs+3^&AipYIoo_KgacZ#?NMi>CEUFH@imT%drH(aO%!JLr1`zxr?)gtv0I-xaQaa~~clZ*8mb0dfcF5g>htp(hM~``bL@;fnC#jX|b?NLG^@BsdFC{_3Ab>B}iKc+MZ_$_&b$Ae_k<e@c@1#xo57?`&?+%4K&nFFCq3Qvz;DTWW+(}tJ8t~-xI{vJ79Q&g-!QP6HZGgg?G~9CpLctg0)H5~6N@DZgxjQKUafB`MlA6I>dRy4kw6JzOT*Co5QzfBGM4^Q*Nf#@Kq9a#h*__EbJ_lllJ<P->P01m^;egp#k?{myIG56NaM^;Bm`hGracOzZkY+KLsvRmhHWc`sm(?!D>~6fx5&HS>Dh5!D(~G{`T%bgAyCY)}S6V)`tdmV@daI8xdW;7~dy#u>iV&V6r}Hb)-g7h%58BWqOiP4ApwwTA1H$tuQa)S=U=0Dfi-6PL0MxfaES44$Gg-`8gBd@elNoPLHA9v(vg+}hCAL<ON<M+~tuiaPpp9ka^`NI_2-C2!82WC9)4$K4%kGzi^3tfxx+%SVu>$=Q5EuuU+g|BVmNBKDihU&1r<D;vQ?d9Vm{Y+bIB04v0OUC{+a`K|Z5KG@Us`ZSq8+`xt5bQA6uU#E`YJ4t8s;?)c|%Wusp)Zmay@4&1%LHE#8^GR&#fL`rK=|dwS24xE&+_hrjfjf#x_3;R7Sc>1|eL~Gd}R(UkW!<Z<qiUY+M?Yy)tEpY&x5Q^2a`@*;$vk181KjZv<G$+MK`liaJ?IbCka%F<y`8xGbg0isB5wI9cX4>xPS>CYw;ak8%jm{Iot&qz75Zn+KrhqQpcvb!c&}b2(b?`ZLj>tL9ROT**GiUY5M?7;Dan{rYjQCLPqjz<1+K;d%WvM-4?E3Wk4QFXb@iJ0$OF3>EP_bXGwEm)jiTVw4Sf!fVO%Qxw~KL45d6288L}>q1K881w%AKny*Ee16|1e~L;O@<aw(a9+gU(u$D6GwH~$*o;u@hYX4+5f%=^=)~pwL2z!M1Ow72h|y`n9G6Y`VJX*Kf0-zduz3sMCE(^;#uiZ&Wd)cGAe_m#^<a=B1?KCD5LkEE$3x9Ul0p;#AYcI?!VkUKOq+;?cDQuRsv8lG4mv#jwsSo-7i~^WWRSB16k0ax&c61LRBx*JhVVWeOfdAc2J!omBClHQNix(7?!acsg4#Zlw+|`=eNgykuHL57CGL66oqtR^H$kgIvzJX-xqCPYB;)a+zbl8*rFN0SW2xgZ{tVVS7s7m-#q49C*%zB~C}C5)YaxD!bWUYyl9ET&F(R%@=Qqtc=H6etPJ0k!vvU>{nl(&^MApFx5*uSv{y*EaxaipIqJxT@x<Bq|OKoSyh1!{z1>94?g}irRBJc6#My`L0m8sg=F7z}tZ+{GJT=C$(pe&A}@}E?w7apC>VwAd#uGS?$-<tN$Vw8NrrSTi`qWNp)d-X&m-#beT{drDv0PdwVO_RU#lwrNN2D57d#c>t_8pB=$64P1+n@M}{)-~_P4B;g{9H*#lN-X2mO&#^6r5(!pw+m-b$bM?|3F@cuxbfM0GsB@5Dt9v)lfa?m=DA5atOqt}@jC>`7|jW)8j)RFQ+C(~5Z9JG2-{pE&c_yjk&@8t@(jJpsMpK~Q1^f^3eiI}?(uQ&O$1HV)r>xTA!2MaR(p`1*5Ux)a%7D(%d*%ho0e}*Av@l~0w;n~rOFR->#!BEA<zP(l;%qNwwU(>cI{#b1h`<U^_+I|Q!Wi1qaK>V1ixJ_pRDQo&K1|u{s@V%Yvx@Byc|P_(tuhFU<&cMeYk7;hADcV1AkOYo8p+nA(P=6>hYDwQ(JGREg%cA(4?GG36BhDzjsx}V5Ja~`YLLa?o=%(uV;Iz1+kcSQu^LYHly*$C&g-2uHm3PtO;jaLhc3>|525<6B+kwl}-K&&#mDUv_Di!w{Gpz!vjIor;vi50ooxj>&rZAXZT9<fdhx}3$p71KaWL~aX%wFM%4R`X?ImN1EH9jUlo5>w%DA>R96;}xEkZGNKN_IQxB#=;OF40%<(_UL7f)75V>e+o*PhJ-<4X_t2)&rmr{~acM_QlYanxRnJu+O+AOJ9r|z4y`v@>S;0o*)wy(?nkS+}<l^MkCwfKjbYsLW7%imL1K>F5h5%5Y_O89DT>33vQXTn2&*ziK4VI||mS0bl!J9qhRW>el27EsjUx{HigRPd-slZPkNv$21tX42iuFrBKC&@I57JiZ)h0vmT5+rrE|zE^zGA(LS}+=o`;Fo9<h(AFMNIF#C!E-dq@=x1{;7b1!=>${lDIbWP1|0+ox=Rh3D`%TqyGk#>3I#<X0<xo*w)!9H!%X)1$Aq)zYu<kQnrnn#=V|WtoqWiOTyM)EN5=$ATKaJtjY&S8;5@$d^Z~eKO3!<72;;RYL%;??S>fS~5bn;E4qN$du^(R*_h)?!#S2?FZ_|Q#YY4Wtab?GcsG^I*NC_iWovPaNMl4bDI;{JD3Z7M_sCtuAkWe#Ab36U|+)pgdXzPhC7zXSAPiheROEOxdh`_5n41BtXx*gn%L`juD#xNz;9^`8lymtnH5J;o(S*lUxSWb>4V2<}X315zfgz!KV0s4eV<!9y(C*#N&a!YlJ3Xs-bn=?l<iL);p4*1r4tQDhsAw$1bQnCN)T>Ie}0eGFV(pj`OzR^B;R-}b0}xa;VuRBGHvviD59Buit{1oj8il!D9f^11-RtX*daY7%W;;f_4b2Z@czNfmpna-`}w1SUP+&>jJtCD!?!$A7Z{qrF_gEg%RrPU$0fW159VE|BH(f0$AtwjMQUEzq^aWHq-yHxULVgs<|_%rC9VNAqppg~Z!2$lh0ep)C{0V%A@BBrY0Q2$iH#u7fQtDg&4c#Z5&)fmXnwjt_;~@D<VkdzfUu%Qq5Z&JW<|b!5F$IwI)(`^i=v=4+kS{NCnuJld1UeP?dwj=7N-g_^(`R>c#xDe2~hI%)S)KFkj^;SC^RWtmxY1k;t+f7k>qMz{@@+56X9SiAqyW!N`7Nm}EM_$Z{RORDsBlEtWMK?#WIB|`nl!H*k!_*=Wx&*YgZ5kj>8pBH<vl{!>2+@p^D@B<~(5f3Bo&M#P&YezsgOF$<doEY<JS5hV^aU914a&@=U?TBvtxt1U85stCfxO-?uB*CiPtLPiktI*)#+Oc#BMM(mPEq4*PjjYvb*!sKB?TI{dGfg->*HAm_=cLfJ3Ci-%Znz1Y?PLp=R<3-|T-IXGmFWYFUs`00A~Nfg)T!2r<PvtE)-my1lWO>p=mF#N_eNrv<HWf`#5Gc<d1k&J=N{*{75CprU_+S1sUx55;jY)ipC|<sGUYu;9EC^_&n(jjG%*`)G@G=Nu`82=En!;<_Os)xS=AJZ5aEQ>m=V~6t}ibA`9(rph7w=|>?w8hGrw&p7hy)hAy$Z8w6NzL?46E26ksKRNozhKm!MpGv@1Jp6>t+aOkj;Je-p(ejoRVb@K#tmF6m5-L{;-S;7A8W08b{#$Cxe5S*p#*(GRgL8A7CNdwUjOwWA_}x7-tKd5h;<<HOgTIDR`KFHy?~EDyog5(7%5CUmJazrj{;I`Oi~71fbEziM`}XD40w97MD2%lL>bZH!F70*^gYA?fN{%JUvdIVntIqrUwPRc1z!n_D)agHw0=4vfzaO6D}Q-{_xx&uWO-^JI&iebgRklQYEfW=-eY1XUp7FJS$RZD-?xFadXg@!(t}@~E3?gqJC$+A4TI_*@iy%dc)<OVD=iDn-|ze^Z97Dc50^Wgc?dCmIlm&Qi8dcnds9<9)!ShF?NxNbCuF>G_*PqyfZk<S}^WUv)u>+Di7uuNwgVC$jbdN<IVadRv`W=T_v^7MitET^m{mI6|&y93O_rc^!xBN#vAtXSDAQ%$r8za`xZb8Jv;WF29m@zOIr&4W$H=4w*(|2{Jiu2?=(aXL3su2X+Nh@fnheNkfVDz{#O=tn72CVBua$5cd(sVvphJFI^pvOt62wzCj2&HQv=Ns$0F|{}H$qca(v&Qr{}JfiGm8J}9$yI!DgEOhZisV#z~g3IzfTz&eXk&>k8|I(^h<@Mz73(GHlWN8(^)B}}hLIfJy+Mf`PSjib;>xJS5xUP|E+xONOUQ6f08&TQd)eF3)s?LdTqF_;ec{Z3-@^{BdxJ<+UOK)g3nzp$FIWaGFJ`#}2BnkF0eCu%P-OQ|5kgp<SF%+yDV3>e0Dg)fIhn2)r@;j&@@89ZXt!WuCv>+@$|z=RDkX<UwsP^Z&mH^Pzh3w4&`7hnznz>Xl4Qxh{Lfq|GI=@#84DH~O)u(r`mvuBJDC+>FL?>WCp-Zo!JSbxz_cPJ2W6rUA|0vKgRC1Nwu|FqK2zj&V8E%*bm^12=;z->B<xq~>fasW@)!t6rV7iV&Gu&wSx-{zu!et>n%fq^V&Hf=wdBEs=d+IDye)!EUtc_fG;NV2*AT1Qp=k95^bfNOT$6Q}m=hC?m8X0mF*9De#6IcFI>I0jBTq=t7q%B|Y+c8#J~h4hbByJq=`)~E2eaPr&UL(U-{-U7)v3|ztU09*fHF*BKeGGmV}f84LFw7Sh6JKoS#k^0Bw?mo?v^-Db`m~)jKW1Id-N*DzBgj`@BYiO+_>j~_(F}FmYKp51fQ{8{1w2yvh&9~c_M@efp0jx#s-qKorSem#j_OvAVSh-gdd9ma60@AvL;UV9yR-Ilm!=7Z+zKolpg_M;1DB(7t?vS=gP!jh>IF^#qf@0eyO2|CE=Hp|7*5z{*PiT#duECJyoMGN5bKxLTsDP<T&ksTQxE3~(;L*hgi!^H<n09jL_RYROsvUA1N*jaADglO)kbWW=&|dCU%!PrNx^3FoPSonL!uEOpqH1v*3LsXD2?9RG%=u`GEU?l;S=5w^p(D<+>Ky7hEE*Ly*(9;&AmxXKum|8B;xl1Si7(OM_KBQI3$pH5wb3`s4Hfai(xc`;T!Sa(_^37iRLhRuOUo;-8Y@=Zeyaev^1W4LfZQndgE`j-Ld-c-ni$*<KkTU{g)K8}=uk16d5~79awu(=u(6Z8+4WVAU{*-E)%J}BH$q0LW;!`vL3b$J1y3hw9+K-o0&{UcVtIv%?`4RW*~^LcOoNGbOPr<gw-xfj4Ju@ItAnF|7EWb{)TmYrce>h$hNO)E?kv=o=tls{h*uf=h7xsG?xDr+b4@9%KD53`eHxmKL|$u$pXKp6V4TE|OU=3&A?0tZ<xfKMr$B&j$6<dVc=qPogJo*hez^d>W{C2SpdVwA#ou;JJ5N3KKBLS(x0=N^l$Gg2A%0O-(ku7hpp_O3Ykw8Xq4-TOy~SNW%t(NUQ3c!X@EwE6J9CVQAto}7S#NPw-!#(&1Y`m}*@)!o*;xS&lleqKFwLA?cFFT76_vQ_5gzw5`T+e^6+ZgMH{TQ3Ra`P+MZ7ifW{^ulx4e_<bazNEW1ApmB!Ag6Epp=%1+xG7r79KT^3Bq(9rut?kjFBet*5S(@#eA#<dTut2!hl1oE2~oo4KZiLmD%%^o~$A&DH=u=wUV)lNBhFS`03Dc!Y6PuixCd{N(EUgCit9P{@H##$G0vlfwA|usA$uz{9e4uc#^F)Mh&<Y(c|FWc&`51#wAJ`h*wBScBil(-c#D2m4o7>iLWUo8@}}1WQJ}){q{?!L5<#()k3BXZR<uX#)FmJ5(RdK=F-km-3)lPhXvqF7L4DabYo(&pZ*~F-RE@)Uk$_g`tBIGsrNL%6Oo}?vr$C_Nb=X--q@;322p~mS-Z{6>Ap}qnhW=ELZxjY<pX1xPgmZP8QiVSg--p8NK&OuJE8^HCMNrcPHMk+RR<Tj+0k}f>Vj&Hx(pF)LGQyo=ax)ekSVGSci=dYB+I|gTa#B`sNZA!P`Yob&19CW0b^{T@n#E&#+K#H$%fK37>d=ZbgbKf73gzYdQH1i0zd8SX4gp5d;4VjU`1xt8@{cuO-!4*F;kllBakMWj<0h<_JL@j9!?CFc+@V8wz;H0mWeRc!c5R7A!|>U~)+TAYL&5Hvkp}io4>S-W!DzKex9e5*BKwA?&aF{?&eOq;iHsv9tO3;4X0e3{Mu^B83kN0S1~)YCPMWgs=rRUIdQu2$gDExh3%(rnrJ8w&hZG@03<&My+jIf+CkwNlwW`?F<v7t8tQ#4KvwhHj3}*ql&f$e$1((Rmv$`4Vl^VWVY4ftK{Qji1$ymqKQyV63`A@sFWafGn}-jl*l1#R@%c+IUWWsNI8PmuD<q~$@yq^(b~wC1D8Mg{^j+IwxyC8&!lO-XvlIVVsmkKkSGK*pO;&6C`g;oxF6EsU$k{Pi?Z?x88l);hno?qsJ<(lKy~gMDnbL`{gBuPCQYE6`H-R=N0RV0R(Wi{@F(t>#^;ARyToUwAfe$@1)oJ4Csc#_KF%<DP%>k5`!B5owWXVm0hZc1cNaV@TbqiqNvCJ6+(3_zd-21MZ>V0%r3kn&4i{6{WDm8(LLQ!Z`QO1^P8oU1=j{|8@)BR-88LEPAL^(pkV(ehytelGXhEzJ)pi$~#i3D9g1M|fD$vzys)VhqclT<wl@dc1>AQmKi$14|wIw6Mg7#xdUQ6%zL}a<hsen54GvxtFr)RAKM3G@wpQy33sG&CrSuJH|-mQ&4A!mb2<hG}YB)7#{=#@hA(FJD$v-yxbadrT-h}A16T1G^dCMUzV{@wd_b3?8K9#fy>fi^WG$$0nsz_8E91*K}iw=Q4R(Ts*u_x|{@*Df)D>)fO>CQ!5Dr>cUeh+B5DF5Fr|yatJHIEM^qZufjv$I8o^YOY#)(MjCt`V(VCQLAjsz2M9aia}v);3u8#Z6=QBJPDO=f;L$B!}v;4D<U@^Tz<7y$J9Xp;aOe_+(cTvoxM%Mfn&b;SQVHXJ^OwBH7a{S9~9UTQcHOjzsJ|5B&0f&l<013Pb%X<5n-<_CIJ>fGc~387I*361qQSrVY9kUN^}rY3~i-sft#`hFPWA4K3-&%;vmby0;qur;y5lDj#C<v2Db;_FPlMa#SRq8H5D3a_m|qNE|);K=Q8J;ch?RaA12s`s*hko7vq#h&Su8ACZK&L<BYFr9XfXdgaG-jIH!&dYs#2CGCvV%oqPZ%Ycr(>a*fj)Y|(MVWRDoVK}FWB(&r(oS=_AJzO6!=!cD*oYvbpK^J9`pZ7-!Mo8TH(0dRR?%c2~gnRg9W{d|&}I!%F1BSj8X^Kk35hwG^upsDOW9^y};Plq#f(T}BJZ)+S9+h(?j3X{4_Ve|}X%4r2RzLM(0ZMmEww2b&V{4KcadIns>taKNi$V1gyeG~%2g#_pGxF9npk_kGHG3~<6kHhWt=4iKRJ9jcjSZL|o&Xv6aPk&C*4?|9dnd1}88tw{S-}%ymvS*WwB9Bl?&B|(s;@PANOC${&F<J@N(`|8VJY!F0C-9aG;249bhNkd03&aYWUR#==a6F1^oUpLx^Oh;))2R~B&%b?{61V>YdD2kj25p3fc3rpNSFxqgiQ_1Du>``EQ@kg>2!E#pDxMjI0U0a#ovq<NFI9GtzPul_i-1=}=apuZJ-(1ikA!&gs0}S5qHj$f^m2i12<k&HHDV}JM;s(5NNBY4cv(CSD#*HI5&Hkmz$BMA(^&Xa)Mn2_(qY8Lc&mCygW9K9DaRtMzZfgavMS}x(OSFu*MesKUBEO*c>~_5=BBosBbbvU4%>i9*1_B_Ah1a#vlayDW<%pd-8_MyvE#(->k?~<r8nKBAN~^BJ7JK@kmOUR3IXCD++M7xpL{gQDmENvT^%C-TV!U3B<3FfH}$wHQvahRzUEGo7R*fc_j?W+{1{>odePqOkiIpM#%yPa<BHwMk2pLir;R<mQpVkeVS(?-t_ktJ7jH>>AxzSWHHWebGAWd?4e`sp7&7HQ#8Ib7YAsnaS*-HPa@UMN6PvXno<U<%Q4Nkwh^R~}Z{6<L-Ya#K)>g<7CdNV#6-V_Ez*RAKIw{cQp+R&g8i0gV>#6f1aV85H7D3yt2%j+Ep?jdP{J4ON7F;z1^Mx$>BLM#&%d>jBMI2AQZw;8*9tntLIF}&3Wa;@pHpABwFti$D#kZq~B&F5^Q7ZjH(p>3Csbt&lt1p;tvtEi)lV+%t@E75-%O&W=7S9^MNn<DX*N|4maRm;HB4QnWQI;K9E@)yUkdT&g?^yDjwlE&cHMp!&0^~1Ko1OyTj#;;-txZE4##`twQ3*W2lRD*7Dw0>zX#}Jfz#K6Vt!uZf8oMosc4e;_$4QvM-vew>m+T_AkYYcY2$KG@wdqY9;Lh%Uq)99j6;4rt3oTV~WruY?MR0#YQ*9tEKKsgp^%3<@PT-K*MK!Wh1yMAB(_Kk*Z@;9^8toB_%5th-Gg!exMD919m0lX!1gMZ6rB@j1Ct_wZqSzFLmBm6mEoh3n#Rc1Ra{6u^K*5FBF+((nri-s>#278!?)6GUZVj;Bs)LyEVe)s0BU;n!02hX6R9z?a=bH6&Ydbw_eDCyj-%$TFpA*N!FORGm!T!I`zJd{TWX9Ckx0Ds>A1I$TOU$@(uR<&A>YP2jM#}bp)MA*9vjG#dloS)K2aEsxnded8tO9rI6>045z9Uq8Fi&tlJp~tW9m|gKjZ=fR1d{Uc&SRP$ywQ3IrY^-R3ubr`Tq=SVo_Z;6jW)uoFc8L0EkSCy9E=;ulNi_;1deZS+_(N)v#+Ftz_<0aN(3Wm$Ka){m}|cJu!o-?lWg>Yv3AxJ4mAWeHiYk|0i@LHCnT!roulN(1_`oRWS$XZFmmhG`KRd|+T*55(p*=x6`IfVcNA`e6mq^$kpNs1Ht_GLv4k=>J0ZMhSJ-^T0Aghaa6Z~f^IV-#1C|j|TGQ%{hCoS1dTffEs&3x;Rq3jqKP@N!eIxO+ExX}Mlgc%;Ht+RXL{)Jk^g3OQ&tA26i3%0VmM=wTuuRvhYy4gj!_EuW^<BHEt9nOUDL5cXNe!OPEJT0H>i{0uj4LgJ>1is5k_{2}P(3O(_NAZ2Po)&oX6FPSTLT$+-oM}_IZ-jgV*a>a6@(RT%Ra{s#srpTu9uWdH|mGiZy^|5wf}y|!ApM8Bw6j~Sh1H}B|WHtBwZY_z9uDKM$Acy64U}jj;%uthEvkN`>j*}6}KtsTMeL?<V0_jPs6V1KXN1#)&#9MQW-#c9@-(Nim?G0XYEgYE$_jU!a6E8&O#Z;YH@jKO>IHrHi<%JbLMZt0d3>?<q)o|Y+z+!-K7ps(hOFLe2DxWc#%1B_e=b3Jxww$jE((R9}z<jjw;{iMT0uSV=P?GHvCse9H5Sa=b<ln?|OPjROe8lex?f!NCU8jF-Zin1AwpijaWL!+EH4wV@$RXLMaXrt0ocMz(@NXDu^X;gp2J+^PM;v4<K5hk?3cK%bO=e`3@LUsr-QV-tPXelsFMP)4h(}@p|W|jzf7pah@em{P~0WQX{YePq#h{e1bIgc;u_S0`?6vX<ArzV(3srsa7_|q`r-km+t4^)05malxan4oT~49R$;b?eAlF2_*JxfIVvMu{RkxASZ|q>^wzkpPFUf(F`*=Y_sn8w-_ZFXHepuYmf`=XVRgTuoD+Bq^19a#RYQ0SCZ-6||GMqh!J(g<Oe6Lc^)`=i)Bta#UI|s?WG?LR98|9IU7o;MF>Cs}PzwmB`$s~m+e$1pSL!GVo(qjKsU#m!IGs$D*A)(n7n`X<S46C0x94as_j}`A8vuB?ux%+Q2<d>7237}}T7SR8D(teF-cRLR3Y|c6lt*{!mtr6c6@O30x*m`wYHH9;Xd^jg-YbMn@|n6~cr971q{Q}=^mfu>nzKI}sa3$gVU_6V;RFuRBX%+;5P;Qirl5m=Q*7=o%5vB{r|80yp4kQk=uD&<PVsyINnT@ZKEN<GqeSomx1i^0eCM_a>`6fSq#1`u#f1jd9o>`ixC5mu;XsB|F#pp|FBZKGSW1myCUu6HR`Nhl91<$uZY*pxUd!h>jDe8=vIX%B$X1gKF?zM7gg|hh8}^6;?XfKpbS8#jYfHJ?5)p}S!S2`1sr1!Z?A_$j8b(vn5dq#n@JjkWq!?`_e~bCAK`a7l9qvRhAai;j8CBbs7$x85-Jl@sgSo*dVszORz@Z}E(1@hGSgsiI2SNdg7H=;DwBs&s1hFsH@FrCzoLNm=yhUWp(%5tELWD>ZT{Ve*c{BN$+>w?<9WMl%svKkzLj?R`@}=umix?eJi8cKf%PtaUM2adO@e&c?768<s*mkCtyKgoSXPEK>f||UfCi;x&zm&8@GDZ-Jc$^oFu74;|reP36)Qz--seRJd1YvAojn)k1-msnvos@fZx?Av-s;J`yY(NpLP8T)SRb4!rkHq<IH;4Xpp1Nq8z7vE<*+_-8+qMJ%vAFMnOT9V*Mfhp^ryNkbn6Sw0gqLBTSEuekP5GKFI_i;`gV5Tks2e-sICF)wa&&H~2xI71r&lbTLZYv6(Rqzd$Tv_js7X?Sd_7=%A{%7^Y>$yJfifwa4pFZH>9hIi_;k6^5pM^W8!VkgYAq(f2fotDeLKa*lPyNriO2*_=}Ty$+U%>*g!U0uEk?tE9mSfnb+}cAajnH-PO8&v3d$wbqd^!86PSv8Y10@iXU8NvOXL6eN|ad84mipu|1VWJtTohZ5rnb2RKu{1{qnzPP5!6n>y@7$enqLIiKPqfZ2pK0<yshwn*p<Pofz-f#*?o~x9v{~TD3<1z*Vo=LyI>b81kXVS<&uDH?+>f;Nz~wOD{VlchmWJ0EpsCy@^<~tcvFXUJzlz#}QrxrlClb6Z+UEp}+(;qx0-|3D)UMS?Jls2qRGV3B4u`Z_sLM#(|uj!gL%~>MS!Q;cpuG6xNjtcudaqvrz~n6pq<I1-`jNKZC|m!o;6jOTf0Hg}GQ0OAJIBj>m5jbxJ9aSGEeQ^^V_oUU1sSv-Rf+S^?9@e7k^qT8_1O+nE#V@!=#rr$9WZ5GJ&|iRrp?M?(?QLkn7#JHL~b>bZ3Ni?GKBQc5>CNx5Kw<@LaNb*JH9z}d%qir!Yd5MGI+Z6_ifAD6*6K8i{b%qq4H!_Zb?&ez-K)MwXbf$wVo#{y^UqXp^`){Yga+=Od%@0kAugT}FwhW_rpJIAlZwc%<X+44~mdn#72H4(^r7Ck9Y#u5i#0g$)oGa`L2>y^@^1!z)VG{j9N;^R8*;VOWXa>ilGD)<*x<dH|x^GVG~fTG-beS^eA=Mi7l-)#ROl-Ga($&__4E~XecCG(WuU5`Vr*{JMVj&3^Ki7WMo4yb2^J7jhQ2F(3NjXifZ#pR@}Je<TbM8BT--xybICU^Rfr*u|}>}r#W|DZfJ9cmKu`>Sm6Inuf67r7$`Hsg&Z8s8ttIU#i!FjxFL3Yj`jATP&<g1mI{%nymq=f|TM;z=9C9J?Jt4J^OV@9s{-c9Fq;T+RDbYfG{Nvqu(*Ex?AkCJ0K&029;JSz5@a>J22HFJ`tlnsm!FwTBI0skk5eUwp(>fl|Z!Isj(}lw~kvPGDSvoen|>qGeJ)xKMCx8aWdKc9=nTOM&Ux*E_plE$VKoV91^anEBdC1Or>{&KkGH-weZ5!niCJI#wlys6>ANnBSe$7IaDVZ<Yz~Gn)n=3h;p0${+B4z)Zk^THy67r}!9T%V!OeLX*hvmZX3kJX;@jTj7E8DeV_^-sE0YFx~ld1)ANR`F*hw)}?o#CiaD(2s`-xr6hkQ@ljo8gvUE4u6aAemPNg8lCj8EfR&{fg4}-JJ6ED!3v#KH(QE48=pxHBu}rLJ);UfQ7E}cxaQ}hhX447_u(yC4N#xG>A#26qzyU><rdDtO8EvBbN?-7=V%<3u%B}#D17J2@!&5Utn#uVd8^+#Nx{xfG+u5Apj|oE{Ij@d<uCGfa=yK;kZ)zY;Q!ae6b&%c0si@xfwma3Pc7ie<O~Ib&JvKxD8~1rr@>v?x^OT2l|G656?N+hv2SJl1jNz%GbVnMb-78Y_N!JPbn8!bab`v&Yxm%(D5utET`&VmrlrmHEg~Hq(Pr{WKEKD$0Ak;F`-_-f9ZxAnc%^57F7VPOG-L`C4?5cNELI-7$GGZ`HBq!u0fz5ye86*~T>};Rt0^XdEal8bWmiLRSaQ;p6jZI0V;FfX2AgUtPTfywwG2Olp`u+QZ8cQF*)++QU6|Of41#}vp%?rxrWG2=I-?bpd8bEUsuuK#=YpL<U+MzIyAWw3bfVE*(hhy7i@zE2aoCrX?I&zpq-#Il*eCdmmhEk*|nIDC+GL^OP4$#)R6?kMfV1<bhAYiOD|6)XpDhhMoWQ2^BY+aE0Wv_g&B>9SQ42spX#KEc|P@L)nL{ilPDm{N_bU3mNgzq<McWA_TDPwz2T$^7+vs2GW%7p#unK(hU#1r-w4jNRgR`(X>NH?*wI1mM12^I*`MDll4T`9QgQYL5%g$ZdqW3WP1n-?=oEuJhC{*}rI{po_is4duYRI{AT$0t;A{?ObfV?fR?Cz0OXE<=#!DZh1rF{c37RzB8@O~@cT$($bX8kAm)0=>1ne+V5$>i_T8Vy0YQhxjtGNK>)bHXE0Anno7)KV6d6hHAFM5hUc)%?}~Xj1VFO)#YrxZ4b9PI~euqhWg^)8H|Nv)9P|<U4jwDlJvn+QsFGnn|Vy`J&IIt_RKZE9r!J|E|&bh+AvBK7ed1ShD)ce5t(?$44Bt>jsOy<f4^tFdD@JnAL@@XuJzlFJ_q<E`0ZDz9nmYnH65L+EmPl|Rdh|rpC$~+Vp+)VTzo382y8u9pY4(v9*`L@k77`Fg;~|63dyvNg2EU=y_yzX{vfL<gZ)`BS*t_&PO%3YB>pK-xl~nz;7!_-(4(yDukV}Sf-^qGC6Q0stKW42NZ%Df2tX)4+WuN@1O@NZ=T|xtm1AqNCucp!O1<-k16cE2IYBWMaPShvxD{T}WgYx#Gc45pCL%Dg>FK<OO8;!{pChqv)GCpP=1`ht>UZ+6JajSaaQpBbvbb+HALr>+pNeHL(2VHfD?%%refH#&(!1EQ`bU4Zb%j%)xM_z4fFP|cD0*{)v$Ca>A1V|B-1q~BTXkuB*Jte|^J@JTcuO?H`TK*1)kwPIadb!da1^tk4tSj1M@V;^g)ImUBR%+8Zhw5bo}Nt@Q^QUuN(<6(<tqd6EME9SCcEzkds&s4k!ywv&%=h}HyI<kd`i6%57p5r_c@W$>+#mXHNARrJUHtdz+<}(X9IFZh!Ak{2K41CljYWdk^tKNCsQAD_2g+em%Y(`yffW@w6vD@MEfD|b35!38a?{0fpE7bz%o+_Xs)Z;rq~_@<n4Pwi~?n<`OP$8uyr;F3%y8D`sa3l1E&WECioa+@+Y~=bdR=*ejsRP@T2!<qp0$FA&sVv7@%O8mO0LH%U}Si3J)U0XsINDU>~>|lcfp@&slq$1D$oE+c5_A{3>qF2Cbn*xOF*vQrw7hd<ye0pvc2~8)Oi+qz2vQbTh`zjKlJAu*~UQ`b&HVj$UKgjkrSBu_HFG7%O3sB7~COWYq1TZp4lJEwQf8=gV!s?j9Ap6_)cJyGy+Z95YT)uXFu9r>X5GpTxq?;^`=8bW!yA@61;BJ4w^{eNI4HM@w=5S1V~6v?Pp1nGdBSN>af1Tm(R^2nndH;|$2^Q-Otu?Nz%cW=zjWO|FFK_MAw2)Jw>L|Fwz7Nwp<f6|26BBw0&@z@GpSAPzuky*#Cia?MIcTS#Kn3LTA5d>z=JYbSAd=~*x|Y8&Y=B?4bJ<sV68I(<k=_J2WX5WeqRe1W=!88EI1NP}52f<gYdww~|<9UumjVUxpEmv*6}L!SOzPDSY94?a>125OBq8bm_tDjnbXxe@4SK@+X`BW)IZ)8yny9H7}jWmhsl7tuN%PQ{C!uxx9tZW0Iy+6^yfZ9}Xnyw{))4sCJl(bo_O67A*`nmtLbPm5)kmL@y(R@*^QH$bi41%<;RN8lT9hNFTy{nGt--@GrNZK6DKFmE_C3XINmB96ntuQH`Zc0Vj083c!m4f>|25?5VYhl>IO)gM@d%Q00BC2Fhz&2J2wxG0Xhf-eSc;w*z?#j?aswe_^!5P?W4XiCp&t;ic08W!ilw(}+xLCG|hkPbK4784Y95TJ^MbvLxJjc8>NB-APkBwtz76#oAoGavxiKN3@!x<pUqwpKsDD^7fKv&Wd;s*(dZ?3QNpSVHI`F*#snt;1t>Ji1k}{kc=QgRAkVKE~oDNH^FEcmS}A+`i&mhE{@}Be^GYW*9O+r5Yup2ogQMEa(NG@&(j34^#~6Jc-T{Y>6J-1b~Tt@9GE;oY8h_U(g`b+<rw?_?hnt$5`*ODh+;&_MDpQX%SFk#%dzrOpHVQC?KU(6JFkL;8~a<wvl(IhPbx$%ci$vfITb=rTTIh6`a7vA!4RAB)Qx_iUh?O02@pSkLJ`4%EOjX8YrtDMxgxp=%R!bckv{>*$UG;cbc>|R#E`$pXr5s7(G7;6dD$#l5d;p8Ot5eoSXOU?gI?J(UT;3df)GYFuk)UuTiZOZ>A1U^WjT`%Tx^LblB$d=O7S=95pbuxl`H^)b+G)sPr4$hGqIF3>sxCf(g+0=r>#tkBd5(?%ysiJ1B=uWRB-Hfh@ezPQ`vK8!lIQBlah>Q$bZ?yC!BLZJa&1z>!aEed2xuQibeI)-bNtz(1hS+^MsZXr|@NdmHk}h8Utk;gf0(N}Li*Xc*~nOtlCY;@z>VJkdUd);%aILS#E@>pU@2=MPX{I$PW~l=-qdF2ff1Z|R4srrl^KT%f65Zs41Pa*_6mOGN;H6e1LY0xE?_7(@VZ+Z_CVS5+#kkE5^HvyF<Jv8uMlfIVj45VW|cZC(w9_vsL_j?<4#8=y>8xsQ1QlRL>IQ)UxN(h<1JLRA&0iV}1IWC3mgC7{?p0(SDg3Dk$qd!J=v$vRB_B+do;!VEJ|Fhq={HraGbEs;2yu+nCVd+uRR6m<?EFk}Pc@O#7U0kjU&WE)G`Sei*f8<_WdZ)_rrMf321v0S2M!4QFEps0gIZ7sGqqE-o24;~nJA7Pm#wONQz$O1_~LliSTQdLDVNV6=<o{n~0rkyEgQ3Uck=bgn0P35&_oxkRCR|{bTPtkNP!X#U{_DL#dgav0*I<6Gy)usLhDbpr|<g4#YB!e2uX2`)YL8&{W-1J80b|gXfC@DmAcHA#Y?NXEx=b7P8B>9l?A}54oABhCquQH%ry@$#m5WF{WKjjer+|{RM_p~$UGbOAKi&mL8T#Rpj!-whYp&=FY?tCPo>+u_5=U%>byz%5_YEwlW8xD(ZC=`s!$c<(Q#+%7Dw0RtVxK*)UWi^U2TIp&uNg|U(j(i}2k-i+C)aPu~u#&uwVVcP&#t0KHm<q@nh)8A9?ArP1{r{%@{$Ik~9g-`#zt9R5>(DOwll=NWxUQvb%F~8n0_c@8m*8A$5zB(SxtTrui&Mw@eH^^+V~5TiBjW!4-KgnZ+(8~tP(!<P-Wx*;7ij$JxV-J`4*%{8`-#}=UiY|Jm<<i%1<UTZNSpb~jxW?i1c-WYf)#9kv9%^icG~R>xa4cc<vnNDPUmWBx%#`W3ts7}O`#F;Ipu;EylOAtJETaVyZ3YamOF0=wuEisSJM--{u7mE(02X7EKLxw3)dlhMxbauG%=!Oi?Y8h%u&PFSg+nGPK=DGH|z6?z56BP*6V32)=#pIX{Mu`ZDVFMQ5NYE|0IBSlZ46=1W}RpwC-I8Fh!{+`XFbUjumciDo#}y6_Sq9`V)u4`J`^^rXOk;9g;I`tlZQd@^BvLw4f3eN@$eigB2=J&cl!k6BzCp3SG5lc5T@s-&3J$5Il5*?xcYP-C=`=zuE_;TO%W#Zlo<eiAFPSRB?&VKUKMYG61xg$z(Dg&o}xYk3u>4APNM8(r_8=WEN^N@yANVdi0)mU7{^|omWD8A|!$oT`Er`P@br8U?@5yeH$Jz5ZLH&2FfQp92RD7G$D&d#=d7r(WHcMcJFfkw|w=L@87Afmg9A0zfO0s*P-Ke+OKsv8%EP_s|EF2v84|nM1W{V`4FwIgHRD5+J*u!);)7;xc!HgV+vOu`=0OJ&Z_9d$^}F5b`7EHXw!g%4QymX)80LHIw!KHkcFDwJhf=u+kQ()Og{h}hp3;J>4G9&^h+)%m=mJ5C;y%~#ftX@#gj5FMl3*GwCeVqSJg>j-Jh-ur|?pL`y(%Lm#t~DA`mS?+X)$VJJr==0R}3x_nN@!!asd|tQxd#ZH7|=kiT;f<bBB91-rE$d~P2;32f&Ov?`$My3~F3Sa84z-+Dsn_U0pQ+HJdnumRd+cx*!J1|fJ?6qleuyZi24$dFUh3C*7ZA3mk(ch2E+3-_T2jJA#`9XuScfC2_|wDMZwsI(3NwmohHxCF?s5*sp&i)RwSl9y7O%qS#{omaW{Q5G$|RA1NCeqGna!6D>+y}UtL6&j7EVrj(05RS#i%|*ZG&hOZ*Q;s93_a#pI*dXb&l^txwM@iFvG{LaWB1nk~%moBJ@Tk48WY3+0?-f>5+|c-Z#r&9?FiAu3(<P3&OOlmTU6<sF*Tmx~kWQI(&6$|Qozy<PM8U8N2h^G3NCsaxGK&KO%pzi{st^_};znA;H}R-7=!ws3j6}L3E60ii*;?+_v@BEfR7mO}iAc_Y^q8Vb^mz6uPez!E4;IVzlrWtHAFOx+$!yL`o5v1Cgm~0Mj3rtMmZ+%(>fmKO77a`1Vp$?ZMy{%R(y}5Hfrw}*GBl8h0iZRZVOdt^fgZ?$D9tRiIo8%5sKu@LK|q;xDDKLU=!w<$4X6r$4|3p}+^EFax8Xz(B!e&j5EPLIr15A#8W6~75J`R%VMkDjk;IAu$ADoJ7sFtNh72Q!Kma2$Fc@q?07-#EkGjJ{FA5z(Fr){%BFFFQv<6#Y4g~r@`tng8j(^VrfN=CftN2xw#HaIW#dOaO)}X!LuH^k9q39?ZpySX|%)b@-{%*sTr5=F7EJ@<Az8Zr5SR{dPcaSw?OM2fJgi2eRXjH-b=7~6lgq?#GVU|rlE64+C{uyHYFh$sJWUInce!ts>$6}oxgx$H#JS@#e4S`}-_3mX1V6;+-w&lUjE9e(rlf8=@z&b;-u4fKN+9=LVG*-Y3P>yMU#)l>5k8M@w73!F)M-0pCMGtVWBr;~drv|qUN$r0G1Lm|B&aPee3Mnpn4m6Ht67m_S_n}@r2z;bXd%XUCQxs`fC<N$>N9e~m=$LI4n1F~3qK}P4+|r^#plJoGih;-S6S;hDfS~=zf+<%a&Q!6*a`M~1uXP~~@Nai9#OpAu9ZsiN9!~Ee7FR&YV5coR&I#J^h(vBc$D_uwPnH6NUYbZir-=Y*hkUi8=_)(+#&)t<`;I-3hbk%h*iIo!o`wo^ILl_hu3|4Z<I$4Te;PBZ2vGQD8zZw0{JTx)!p}By&k6uat1F@!Z_(R^e2Vk4aJfK6)3x3`oa8P1$k2GGUfQy&b@(p#FiYv9S*2rsj8Xz=y^nX4qdG<|&RXFIq9czfiTK*k>9t8YXlpzG?FL}pXf+3@4P!AXK8?rv+L?ke_J0S1&e|#YlU<8+P1+IrPlT1;m6Jw!sR3~m?*%vED0*2We>S!IzemT7FlPKYIQXI7`m}o7kxiNyb2oc553De1Y&lI#@2VaC8ZA7h%ZB0cdbWrahi*8iFx7g1VEL*<k~$I4R##?HQ0`Lvu6*ki=(Z->X?e~E0c}wVOSQy3=yOAHY7$~l`?u&1BUgu|da1edN~?msg=gXXb2~D2n%jaj;$oQdw%wu8_5FP83XVA!aIaqXrNKZ@9e0siM#aNSw7C!jiyA~2S|eF(AAq&hAN&*Q2dKzwBDBF^9xZ4%5+;bHsK`i-sd<nMns&G0H3JD(r-i7D&oR{tSXe0p4x-{hO)yZH%w!!KsxIEp>J#&mL9{_QsbM-Oc685YLX?DKN?$_U2i%;4SIb#E$xe`?7gsW(P?dETMh6=#oVJ>6-GN1C#9s`&>yG<C_%n2cElHxjW%yU6BCRr-W4SVU!h0NXr~`%+(BAD1{1Z~YDFH06_y@2_-dbMd%#D{CTj3}>|A_D(BG5y#+fyv}E>k?cI@1I30F@racF+op-#LP1m#w1$e~fY&#RtV~B!^@!UCAn`JsQ<9(GQ2x^}(Sr4~2SikZwUyFLYJuFua3)uRulL!!%9}gkUf?%^j724xPL4vqZeH+p|rt<^!TK4V;j9Y4tuhNf9lEk!W1tP6?${%u2^<>v2lT=eOJw4s@;4bHrmRb^`~v^@&jFCwksEBz5VUIwUw8dFs|APdi%=0>j=4<b67oybu7SPMF5x#X^0iyMEB>M2n=A`+#IN9s~HHm4_>%Y^y#VU3qh+*lPcwq`8|GGSZb1FTft2f9{qZ{-te^;4BuBk>ro<J^RO~zM`UQX&V|DOKt+N1$%199oZ5CDrX`?IONimtMu8sBq!~PEZ4jcOAJ?mngSFkn7AIu;+kBko&1cqPjD>%DID?%P{i_Ji4{Egtoaoyf+rsBLy=y~U%cKpZiY!IVq6grazsCfJ4_hHN%3k7HSRmoaORhm{K6UZei<o$Y>yL|c+Pa@f<~Ddn6dRQS8PigXQOLDU>PBs2_(-{LL1RpMg`e=Xd{W)Kx?dvTz*-s%|Y=IXoPlHtn<h0n(aGIO+8NC&kIUhb*1524K=u!0y2*;04I+cF*=S$Q3qL2?r;8Zxp&T-YWe~NEP|je&bMcn!eD?6Dx--O4s6pvggbHPm?3h<Vm_DM$><cCXiW?>N=ys`n;w~^u&dW4VHuz()gG3Ts+o6uIdgIJY0yKSH2eIxOf0l7iL<oDa~Up(|M5E%J_%GXK$giPwNR4EaR=g9t$0D`1U$^vaWDP*7&0u6T8<F)M?XHKI=``B7Ac#2aqX^x`Z4hc-XRMk8?L|M<$0%3iGT5)QNq8xu}5k*ARpVpW^AE~->`h4p#A=`;?sunN?W6tv(CK)13b$tWL<krAur!Q^xFCS1#*L0&T1frve`_1O^}$(Bv|9(7vmP$4%EAV#8n?_qVQ5i!i4tDHKmXndvcBgnmqq(WISy1++}YyP+E+pqW~jTKEhw?3B_vI%4aM~XGw=*CmLGMF0k0jvTuafi(~Bhnx62qOdzOh%invxhBn0K6Wo{oq$C>`z~?h1iun1M-l={*k^h(IbNsMyL8Ma5L#fp-j_G`@`yA4HMg_4^N|r@S5Dxy3WyKU;aOf&goIiWqr^Wf}FyN8FHh)M}3;whDqu6=#r)aJCjGv1a6(L-SQ8geW0@~%ej?($F8h*QkUsk^efZfIv>s9~YdHvNV^ZMJRT0l&V6nu-sb>-5`>+ez<;`-<C`Xe2@{<QSX<<BOjeEDNd{74tZWRc{fWsEGD`dHdYK*>4NaLxRk9U=<CeB3k3YGQh&wM@Ch@h5Ixy4*F%$@BB~*8!Ez=C5lb<+a58>5OCzL+R+RD6KGK={RS*qZC&{xpAj>_0K0f2Y7}4lxsWI-~kUvFaJtj{J5$A)thPGY(NA~1);l!!6SB1s}G0<aOHYSK<Xw|u6mfQ03YNBNsB`&Dv91Vs<l2zDoCqwMG%2DcYMhHvowAaN4H;ZXs@2dTJFrhN@#NCXU_B1_%$K!wl<rFqQo{E(SNfRaM272x{5f6s&?h>NUx=E2mIpR??&EiY;2|>mP)P77z|aU6p(;@_2D5Q94nGC6*{~PJLVvI6<ww#M~*#E*K8AKVd)3XU{Ck<XCyace^K9&BT5%nhzo*ZWKMZH_2=}z1sz(2z6NQwx{3L@#5vRU<jY}u!37hqv7D^zDog0)5}{>xe@5;B^)N^eZ4N@XfT$+r^2w_qWwg;cJSIW(05>9*#0zeOCasm8#pooHY@r60#L2&D(R-;bh^p_};Q3&q{$Q3W0Mls$G^<I55E8TpJTxAfY8`TfdVdwDKt{ndM9&>xL_UV^#Wcsqo!SA<L(6Jq=<@~DX|M(6{G2p&x!}|g#AEyhYz@HonByifmH+Efj57Zx^z%U%bSwZ@;}3AguA~@-#hTNp92&(X0RRDVesQe`Z+iP>*~1IABcbD-LiW=XKi+S|OYdZ*U*b#*m>!$KefT8i#8JAHn6M5aGCSH<5UZ7x|3aj7lY&eYCuC6cO;8p35#RyI(rQ8<1b#Ghbtoeg&AO@Ju_Ke&79rD@{|zN$NawWU!;K%vD#}%1o0*QgP*a%h@pJnxkVKo!wmtwBDG}WSTSrTjNcn0SCTkW|p_nA2NBZZh|4MV*%HO|j0Xm?cb^!u@C)*Bn8dby5gaLsD+9ih>kHnu$glldZ>t`&B@aTtsWC$IGtr+Tkwgd(%9@!JRCT_WB9s2{m(KF>}<8&0`+QjWYlIm^!hhy~sQ>{b#Hrfg?NwqT7jPKN+3<)@u0j^qEThA_<RM8kggGq|(t)nGW7*+Qt1gc3Y!rIQZ^tU|3M6rYm>km6olU*;g&hzIYc{N_yJstCXezv;rC1hH7|A_?_)<p8wadB&M?F>`2^trkFr+5q$0>=-EG$I)z>|V_;zI#MEq(Vk5^?RP4_fflnw6iP>pnNLs;mBH*YRD8Z!Zf!?+Ra4GE)I>%S=<^`HB3WAMn7jGY3jA8q+<9aLZb47Gm#lkoL873CnRPfUu*1l3M1kA^GV#8nk&6aj=m!6FXJjpFAxAb<V=tE@;9_aYxe<>!1SyeDR$5c(DE7zSq|Q7?w>yfiiB&B!1KHY{4!72|BVHT6eLZl{!T?JFu0@zO+O8Qu|fqxZCCDJEb<;Oz~zOTp#k2stF$bV_QLC7%Q2}_AJK71<zZME^J@GGUEyV)*t8QBTf)nN`dBojNQ7G;5%D~{g^N1q#1mxLE8ZwN$}w_sK&$=3`<rO($VKhclDi*oD-+$dAsP_Tv8t&qbzh6;I|ZgB$kVBI5(@gY6sXSs$uM+yW^SY!MoZwBLa{IzE00Ccv_Ia#H{;f#-c|QRdP{ruj!jaqQP72n7!_~(a;VS(Ds?dF5vJNU5*v&+Cnhr%r&fsplzstpJI*9~-9g>#4l^}?6LC?TQe*@Vt&9Nv!*~;(v*gkO?{9t#b6W^9q4GYxohm+vssS;;l~u}Oq(In?j`Yp+X?8S$PEV0LBh?9y;71c-WDr{ytw#IDOLJ|q9MNh<#?cY_jK``q5Nrt5`hJIo1wkYK5b|~`L_Le<oT&;+`OQZ~u2EdH+@l>eX#5Hj>#D=y0Oh&5z0!!=p!+Z4tZ$^)lbT~>A{t5!T|J^>Ywhf-IFGmTN0x7LKMF-UPxxJy_Ws(`@cx76X1cXF%G=H&$6qL@iCK%~JsVvRrl*x2fO7*d7fvD#>6JNtFxytEdAE7&f75TmOJFR9hW>FzKC@_Of6n8=FGR&rdx##z;1*D;S0hfa#^1kw%Ny@&6RX=~vkgj?kM==R)}u9GTJQuiWJmiD%C_;ROi3|iR~Xcfe5k~xXQ1mGT1uZ-3vE0=wy1PgqeRNwPU2y*bN?vt{ZHc}R^vFu3b&oYhW%ybh}Bf35>GUr072qOQoQOWx&4e_W{fK)9H@>MJkF?-%|zaWxPdb5Z==vln)2Xn)D;H2bBO;0-hAD44XvPL!d1NJk-3{TBM5@I!p`=;C<7DWre}_MY<P#2HL#X}UzG<}d0_&Gl@Y=Mx)Aw4Jm-wiXcg~%TVhTc44x=Fh39(kC<9SL2*Mz4ifU{{XL<4GDg_;YkGH9AE=~YM-OoBjNbgrQ`X>w7X@ufU3`=_Q$;k03rdU#Vd*Y-Sx)x9eD$=|#5@+tL-;dK2EJY^wLD=y4PDmE}9dOgKD2hYKi*oQGuby9;pEh0VQ4N#3xF$FmIQ3*93di8$C*3cQ{N(Uw@ljG_MLPyr1EI9_b|@Gff95wQDo=&?fJHip)AV2|grMXtoRm{arNXJmx-q~rs$!$wJBup5Q6ibTJT)}c4B2oP5k*xDkP57>q=&BKsH7eW(Cw-&6?h2VUPuWluKEWPf9f`$(giha2R%>5)oGA5h@yc<QyUB|`pjdfooEH!RPLy3(Lf|R6~x4}E{VxHcvi|16HExn_T>kVW_+r#XrR+k)C9|bj2CA$c~OiuR?^{B^#7EsSx0s#?M}BN4?Sk`y08ljj7GPce4HXd>%M0Xt&6TEY5w+o-B{ze#TA!=j}w%vvVJ|R-vF`1<@V5&@OK^E`?npk3M+ue4W~uMVxIM>8BUUbb7=+phPnVp3p72CdiPbm3daP6aGKHgk)0Z6e$Hv^tsUMp-YBNd&<(%b0NFsNe&}rB2uyG7KshoLeiw-EB0Hf;&nq$}4|x-?)E`add$KfXCq)p={{1{fu)a{v(h5=Z&RYyAv#<9qQf(H@oV_MmS$U7&G_g|V%wnOR>D<rxrxBov4Cy)NW6AvgimZiRb%`nqP?~eb+FUADJ%|8r#PYDriDUqbJNxnacB3unA)2Xp-5L84&Y9TiELrH5*u%UqdUVD@`uuIn7&J^qEuKb<dMus<)HvsYTOd(fNU@qc8^rpE$14gS_6@)nb+xLA*^iBE>a({%HX!AOAS~X<fFKO^?n$)_HElmgX~ZCUneKckib`Wgdl6F#BW7LxrHj-!f8PCk$jX(`#>q_`@$H^{3sZk&k)OJu#<FHyu_iT(PIl6T2192aR{(syhC+@n&deS<x_b!URc8StfqZcDM*%1i3T+7tsy@_uS>^&<PQ;Gxjt+E~xZy^ck3J4W%xZ2#>_hae)|M#ssO4o2;2xZ>rj=U1_BFnm;b?DZqN(N<sO*x(3kT~@PW_3$5swP?7d*C69PcuFWhP8Q&q%F(6lzVo?WYbWJEvr_k99V92r`5y;zJPYdiyi$9Pc`$^%UPq@=yk~r0b6*w=6(G!^-P*PASF|7W0?s2Wq%%i3gFvZ$Lm*i**YJu@7P2L2hc$Il&mHO-OM)DS6$d%Kn91fU5j%Vc&`Z1^Ln!reKZh;o`#R?H{5YmleUxO&QHlG&-yt+HlY0E)8hpP#Y7y4h2N;-3Q?OPZ=82XDDFpdvzYtzIJ#dZN0ndL43G$c0I(9zY!M47Z%&`@CDKE4PxN!B+B8Aq5Q-f;|{e-d+1Km0JOpn(NI&_@?Sy;18!$U0bVrXV?@+9%&*4ed?m<-aM97455@0{Hh8gnK!>Q|Kp<uaGy{NhIrz(vVP!fG4|L&(M79{ho#j9$S&G^7h1;dv=L!~;v@nkjLQXsl^(f>TaASmryrv-r%2+1f&TcMia1Sv`8+W%a{VI=``=twbrNVr-+%7ZszElJ(BrX43AE024P=~80WzJ{GN?#u=p6LMTq<0sVh}kCp20>*%`PW6uFj<0{*l|7cz(X^X6x_(RoE5CB0Hgn3#QdJ6#pd?KfL5lHp9EzNP(j5x(#ZSlYyVep5}X2S84#=GcyQzNE-<}$zXK%zc}3e*B3R+P3P<RRj`82;Oh|f1Oo=*5c_<enUtS8zZHW-Q@tK&?`-YX;t=?EU!sA?uiB3dsgeYGi-Ehnsx909oc4h&vTrUavO%cu?F!IK^%4qtj*bL#?d?B19Qu8GuQW$en$RaDuMcqLA0T{Cr<_t6Uy$pQKhiAVDA@j4chL=n(DsBhA8ebWph@S{mkBIZjKlj4d1(EV8W8*-$wH==d2)-1C+t;2VjpuwB4XrW7PU25~YAuF~fOC5Rx4l?XFT2Cl$K=i$v{C~Bm#Xh%chM7aO#_Sm&dGn}SD^trq!v6eT&vgSFyz9K(u$ZjKyO|By^U3|mSQFxjWMYIg?x!Fz#p&9BfK=iufk9QDG5kj9*N7Fm;6ck^i8&%kX%e^9lK+cryzkA{2NsOTX3v5TbckOM%J?+B)RS1N^SsPWIwU)z(<7Co}R)3fH)CO&<ecP{QB<t+4e_B!?1qp1S+C&(z#y~==SvUMn#|?tGB;?Izl!Ep^hRIRXGJT>Si3k6)kEV5cMRb%jZ_VAC#2)2{4<y@qN8hr8~ez+F6UK=cHWGa#+p1c+>|B>LZYDtK#O#h%3KN(|PErjP!2d&j14l$YLC<iPyLWl&11hOjvh8r$I81ACq!2=HC;CMHRP3>K125CT^Kp211Tl#ax7z6PLq9Dm*>r;r~J|hFQkp!X`qCI7-pgx_ns{!mEy-e^91OE}F8CNBXg~I6Djc1JJJ9cx<Tz+rV}I2URT5$1@M6l8=JsUT?k+8}h%PaPCEBGRsPf>P4ftrbQi}(5Zx;Uvx-lM-VlMO({qdO@!>V`)|0S{~LjdayD_uY!!oC1Q5Au^tb42)^dlBc8Ld5E|HOlwD-it@9zy-5<Ww$Z<iPu-1Gy^CKFq2%933<QeV=Z15<AU9w*y8-<!(7YUAfN4~DW<Y{49ZrX+h9!HhW4V}%N3iEts%VBa3iK)Hsq_oM+~HCTl|=!jr-Ly6jW{I;L_rb}GQB{v&_K+08)mq2vhB<ylo2@alGlp||r^!AwWUEs}`NJBByZ*3Mo&_04r{s_0c5|w)~HIY;+SYmrj{14W$05}Hk7L<GX>PrR#0~F{94Y|ocGr2vI{bt1z*mus?kgDDHTu^8MX%$PQPSOzNd(lYFIjxvsVCP{5k_8%%*_@-}WpAdEOmOGol6?rvS?QH{6Os18r#EA(Vr=nDC@~spY4-;fO=J-*DrzRK$kvuI<{>I*IY7qTj>kW)+b?tlj48^J;_84Wl@2kva92t$INY{XT*&i^IJCIezp!`tn3*U~m4!+SN(1(<s~_BcRYXijhO3c#rW`$vd6$cRIX1~g<pykxsw{8uS+d?-ASW<6-B1;<VFdTjjD`g0A-N3s<9oAH{6%e@DJbbeWI+ywwF$NyYufhLM(Q_Dn$qMnMNo9w1Of=)T(tMxPnms*Wur!i5uLw@R!vv-P)4mQj5RHKl7Tn7rtKrVOq<6|k_^Oe`O`9@3d=`l4hlS{p4{<sidcu1E5CppG_3jQh}0x2iIXC4bqp^U9n=+orFZedvd*(~JP&NMoV{~8djvQvJTQayYq^KwUVd{-fu#AbZCC#=gX>Q9o@QC80`t|t7$gWf8)Tp<2N$S#?g-6TpAa=Fj%k?Bi%b?7U2723a*k)*XCpAm&yzszmg@Q(&J+|)|7{tOfhdw*L#S<@hpcPuUez0suD3cP&g4;4f7K1Et;S%-QqE})6@8heVc1Y{Z%$g2OBpABN4Rn1VJ4_&8(*c2gE!!j&X|NBLAzCd!_aZgo`Jz`T%SoS{9$9=F?Cs6gJscPlpQU#LVSqipOo3xu<huRrP<l9(xQ3|z&PVEc7Pn<B4^X#bp|)<noD3pHNNi?B<=E*?ud&okA<W?Cz?7|UihmQZQ680t8yTXQl#4kPkPRL5#Osd$)d))ex(|_s*a#=$F5Q(ls>YQOdxtlHyepY1&nVyJ1vBkut(T9lqfGGL{pp_p*$D<N(wBP%xMB=<lGR7dv4UNb}Hh*8>BA|hDO?#R)Al2q^kEr$fHH+Mvd&=qgq4+oU@hMU65+fOy*TD)vQQWi4(%}u?>zYZiJHq+nG<+3xSp@w6C>rW;0AF4GCJT$38e>W7tsIGfL~=S(2dk!^xLS<}8p$Wf9_gQ2sD?#KfHFx6&zP(S=LNLFDWMXp#byKIuo1<1$Buf-|0}B>)zflT8y!UUEXDzuFf9Cx`C!*4B7dF8ojrW<!Gaq%{$9;>n#-=tND-wOB)hM8QG1HNw4M9zY77<&Y|yCPy(sRjclEnm#TedwCc7xt_CBm`MaObzS2~j+x^;CVVRq7j`WYlB<c|>+e2LB8|=4TJB$oUTymH0~&en#lj1sNhkMXQPYd$;8ks?5dF(tU8=PF^eNt5+$DDDPg%B2k|AB%Egy4n0oGXVNdt5K1~k&3cWmoN*ah7Tpad`Rb;T&ChkuXx!r|^Kmtqk0sz5&G=tFc8rG4+&Md;PQWFYULz}MxvM<Wl_moo-f!{uw61fak|yoY{=a|2Eypv9An5H#s%AVl;Vp_W4@Nfu!~@WqO;f?*I|6RW!&r5u^Gj)L9Ddt}TKJJiH)6<!mK_|3dOCER4PTw=IoI&mZB<i_T#o3BzXQ9Fk0l#^s7BQZ4wtA9~0Wxeh2Esrrg`KfeR?in5PP{i*Lw=0l^9|s}iz}+Akf(A>RO?gg`JjwR(Vf!CJE&`q={s(v2N&FnS=u8d?h$MMh(b`Uu$(p`8H<If+FWxFzK*Dj1P#<8DDj}X;0t*omR8Bx^53VwFhLehse^7NLVG4~fL|Azd3q_?F*@IF%0!QPh{l#Qm+@+Thksg|qvCUL{2~}oOavQUB%bduEVok6hO%i|;->?uw24M4dUSAT?>=*LP1_UsI;wlolR3IpvdWn{e&SFyV75ORzCG<`H{#*0K{eZ0w4}PyY7OwHa$jox0SL$!tzxSQnDe;0>TZdi37BP|x=H4V?-+{|TMzg{+<6!!7hkjEe8@dF}=SO(x4&d5kzPc$#FJ2qkzad%>J;RfUXn&P;py9wp7$GzJ0_u~$RV9$L?4w378-w2ePfUkAr-MBttlxlcf)OaV85fl9`wrdD<8E-qIxOENj}M4+Z_Xed#q0C$L|=i}R}in>wWXgR?uSi;;eTYTA%pzuJqofk*b-P$?qUx{qf1>`9u*=7ZB-=qM=G(zU6K$RJbY2gq}9x19)G`OxGFe68}h9VI6MtLY|92u=c=+@$i1KPs=8uvWWNL^HrNwD`$klEf1%`JG4W~JtH8SxVl9ZA@t*;`(720HSukivk>JdT{cI@$8bv<JOS)JL?}{Mgy&Vt~|FOcoVv!Hk{%`hOavvy8K6LPnX@U#T{%L)yr|e|MPJY^Lx2zJ?g*%31E%djp)v&jBh}Nxggd3=VaATmxb`z{L43kAu2!ykBofre(?U^D)CFtheHafe<>IWiA@{pyhw`wCf4MCV!*cp+iVbg`OUyI4I{!A^=V-2%;NFmiFQNoX{P{Vl8xN&(he!Ny*a|?}%y8Ooi2ZwT2g$WSh6j8_uFw7rpJ|d*ZqJaE6k(!Jw*hH2!r4RrS-Lq3bXx?!vP<Ua^a33ZE`C}-$2*%P+-E00rs*$8#kYZ5R_UqM8`w@qK!x0bVFI3Y4$`Y5)lgz=!RHE0rRArPY9?tO2m=n<xMr&`SRcgG~?ej#_-r};hXXnH82`MFzB=OeC1A!((s=2#U!_B|9eyb}zPC{|;cKsV%YNeJ=f4TSLluYfZZ|zk?+S^l390ZpEnj>{q*?@QfL&zjMIU5X#-WITWCUKHCww{$tmQ=6Li2!|nG=(QOL?l@pKU<?<`FMx~7{yTJo84Her$jKj;3JtTg`-cgEqO};7TV=}JEGKJ1~w@eaEKXPd@2omxR4`MFWDOA{NaVbjP;sC;%q;8gA^>Q1d`}#^Z~U6v0f`H{hW8J$#y;uHd-|~rR4b1B<VN8_`_f5>x$OK{6I}QS1!svNp$m^>qewfn@)dA9hxviV5p&fp2%>;esei)AJsizfqff!BY|dxMi!*?X&RN8O6#YIap>79cH`D}7-ptEcTkPz);*LEW47CD5pNi6oT~?+#iJ50o3nzg9P}Hv37qO$OT7#&g(8gzGz*_&H#5#F>lz^mV3}UP$6EWY58EOmmt!6n+JT(K%Uge(hkjQAnVL(^dR*oxo?Z5gx-DT|M@$nFl+ks8O{Pi=bfU9~n0en^YCdz{S-~<$DKi~yh2(npv*WE1*4lHxTy@O25IarRvFHdq3ZPcq#$1@C8md3ol{C+_$q<T&3EW=|atkqAyvhc8#Ya0Hd;e8Y`+dYFyN+c5KC#(;=Jr=Yyn<huz@Zl{Vm~r2_Jg38)Jb^{3QkXunu~g<v6fO+MpFy`p~Zw;-JT3`;*!BUq-j-6-CQQ~Bi4nw&pWEl%uffO2FyX~pTjaHo7tNHR9n@ObM&B?O`2#Bq{*F{D=^>}e9Zl~6|2chDFju+x&Sn^$>bIxX+6*|m@>D_bbV=gjk!2B^T9%M?s}T&U`a(Za*wCLd;|qYw-fjso1WBWifn<YyMzuiUuW(nLFDY^rrZA91K{o;g-p=cL5s3AS0vIYl_sYpMZwmS*pBTar_O+0(FL@vGJPg0X0Th2lN`YA75ZBSYObM>8==2TqW)zlt_@q^%*tG}9Z|1dUZUqq62A0a{~oz2e9?)@V3=b`BYk7h+fs&Lk_?im+;w%UQ+IBnh0SWu3q3R#*~~Pm!I(qnz^xaho2$vXjOd~=*<vph^=9edSaxS2Av)IMz?h=sDV_WoiTH9Sihq8_1KDx7oC+~zkP3PdDRygW`A!Zg6tt~GQwiuG(Xl|UH^BR?446C=lO6sRmggWE0AoMfSDLcs%G^yZ1cf`8<SkS+(dGp45ZSi9ET#S&sZJXO=vv3tfu+=&1Qa+JKy|eKg`2iJ`^DV+%eC5a(88n*Z18ZqCSn;CnY*Do;9w28OyT~hyCz8WnADe;i`*8v@9+M|$+zSJ!Z%+K&)Dx(1glEshavb~a$||0_}*1DcdJ3&)@xGRfXYobi(obU6Tr56%SM}t^dinMPi4@3-QCHdzWm~CQhNCA)F=sm*l>IPYPWy;G2GW32%I;{?#hVM3*Rcc<zF1y*P})OLgtco%OEC1(B1TpA|(v*xEg@4%X7Jwh4W4FTjDknY4pU7Mx1xevadMfMCXim=?55>oC1&9UNNDsQwRxBE#V*0j$}*8i{Zl7xFqZNp#*4KRfLLS76LklpRN(MW*WT1-Ew9*3BY#mRv^o}I5zpps6A}>(ZupXe&XzbpoVhs^UI&{E0$~Kb!Z<t5<#NnI(yFbKMC6IwIMoHoR>L2W9an3I;nUMz+{m!ULSjK2`dmIL%~$$9^60H{4@>eBT|1{Z*&0lt}2>bOK|-<S!dI)8W@gYv<(A3pC)P8A0DM1LqS>)`@QGW-fO%b>V_frBbQ_o>U=r6`BX7&9#+j8Kwey?xP_XlXk2Y3J5_v{Wc3rl()&H$dh(miY&dJ!v!S!bg{u+aQTUmrZfX{3WD&z%?x*tEoQ@9rN(qaFncH1gxlO7MwsT5x8fd^6#WcMr8sG<%M7Bt6AFh=d=Wajh0%NO~cHC}QlCBm#{TNZ%sOb7(l}D8c#MUs>(~;t<*G*8Qskd&HJj7*Kjs`vU&l+KI42m{?XfWE<3zX<!kqpy%t4|uW@4_Q)3P$1TR++%QB$^?CC;V6XA9mTyaI{;h_&YjtEFBoHBvi4$vEmq3Hj8^XA<8h#IQ$p1b!fCEaq2}F_)I{p`^uy(V;HupFc<K_MiaYtQ~Hs-kJ-r=9FvbDi`&(}^b1#ovEVQpyDqSVKjZBAgZ*tTS!v1^m&>oI_cT4C$r+r3mlTCEKt-|v1>KY7@?x{s9Ii2&)+v6qoBhO7TLX?Q+MS<G7B(rEqONUae<Vrb$6iSC$j#J~pQATwM(Ysmvl{AHi+<UVV7SPBjj=NNv4`7$hCUGacRb&>L>rp8*_yIhhwiQ(2I^hABae~;%nlPbbe0YHI8p7AE*y!ScFoyI=MOg+AJi-XAK8b;Y6XO{OT8MKt<Sg6#pZa&P82N$$R;Z6q-a2?G!>-XqEa6X!YwTFq0fH27SCQo13p`Pu*)08kKs)E+R8h=_tRUOS}<DW&f2m$yp}xtCgFrPl`TR!^FRQnd!iT**`f!4%fWt$q2U~|a`Naa9Y+sIaj$KaTDZf|rBrN65Fv6^fMA29MlLhz1YeI<9xKc#IawAqB`)lTCS()dnhs%`mKF5Qd`+6S%W&%FX=Z8d-z$+pZLng=Zhe{g3Mdqukl>k?2&3MYBXdIUelz|QvBg>!325my-F$w3A|>>)D|#n|wG9O%25CC!n^Xb__{+%Em=T6OT7eAA<zg*xAV=+BH#PmvE{{!Ao-*4fZZMCbB4+($>xwbMC?R*@nusGv=qR2%8DI!SW$GyfMTA?9Onm5v^e37Wr$E~`Y$13~T&XR46zTWhxWoK;9I1pIrTvz^g5D^1Hj3ui*z3?3aWX&ob&;;8dryEQtxyhL<*qiad%`=rjbp=!5RGJB{Xq70b~<KWE##OX^`seWS7<QzkDQ-4a3QB(sIDP>Q5l{Svf?f4g*qFAXQXBFj|3VV!);Dupm#Dq-;t)*kYs@Vi$-BK{-QguTOS0=vyDhCFjlj|(q^o+1URY19mrVZ?5;Qk%69CFeiu;GsyCrYBY^s6JJzg?#j~AD@5k-oxmgjExIt{NZfE3OZt8{9mH%(Vqbw@4A-}TZXaSjhObCj54u&|kmF1b5zIl=?m@~O{7w06qH_CqyZtKrj_-3@$iN@VA3n;wZwuUVg2R(rbQ@(1=ViF?}UFSX7>|ivO*070_z+wsgVlyvZQ^RbTyV*oS_kPZeUKr*n1T&z;`Uecgh}e%e_Y%gzcP>fA%0luB;Gc#at@;J(RIn)7InC50JprUH)r?*1?YlC?`oGtnjd8u>^y!rf9I=o}V#D!Y1AEF+5e+-4nlFEMKWG}cV0qLfDWSD)O(+*-GhK4)l!yz&k<tzUDwgtbcOP?S(2{{A$4kq4#6AOY&WI>|6%7?md&mUwO7P9<RCC~hEO9sBA(}zPO`1au>kO3qAsux%DhfdLB>J6cwxMz*0nQN%aszohiDyh-*6xk??L0cM0BTQwA$=<gggQZo0Ip8E^I;i4OdSW@YW}epVN*--nkQ1E^vA7~^GmNgjWN?H{zi!|qA0>r$K{SXr<}k3<45ZyfJhrbL%;U|UW(AlEa;O$_wSJ}10T2v0MOkroodE7^T2e5n!eW>e3q^JJRy)hYuMb#e%~dv*&iPL3(A6%M!s;1(6CRKxkS19|IoS7@v;|zZOtkYFz-DlsLX+%CcEaSxVB0!f=$O;0<123sd(Dw&{8<BGrfTX#7U^|?%xHu5mbgaNB#(?>lzwJ`WEn;>kD#=SLulNHGrX}*29!2sF5#lBYE?#qq8<f4B}|C1$pDZw&!F@(6@RKm!e{Ie~<<I-E_Y<J~~NWeaK6NFo2effoU_Cf!Rfa!g(nnzRocrYVMn(L8g7{bnJreLZ%RM<`NtB1nM3<${J!$hL{o|&62m6KlhRmUkPCnUsZybLPVn8z0E&6!3PAwcH9?ZK_$+#K)=QZJV9YUQpch&e+;_XA_LuRQp9e>G6YexLTSYa9giA*qSjYK72Eg3+(LOt=Kw1r&&(kP=-L=J;)5im34Lk^m3rF&zV%>dP<-aX%C1zpSU*|{H9M~L$=H=1Z<x(#s=*Un<^WE;RJ`(GYRIAA1XI-DC8=0Iv;QO^VF@g4)M2(2iNj@gyD6NzZ@?Om30l_}`J+;1-06<TWf_egWfXaZr0XLQDzXtq3oT?vDZtAWF@Qhc#KulmCaI1FkC0#PCEFD}a4Wr%kV<TjtbF5qL2D=$<kZ?L9uNPrO|b{Uw8G$mD9zojaR=SO(WNf};S~@+(AvzsO~IkD0jy+cB)AbHS{VM*oDNov*c_F5*#f-7c(303f0N|mW$*<r=Ju>fm5DrBU^Ae#z$j?E$X^Ec^r@E+d;e=MjmN^jL9vBr!Xr8hN0=6np9xl7uZMi+vFPb{%suYoIQbe3oG_$j%NVCd<(3kaRK1@>5ddg^??@Nq;Bjj(w*q+pz%`!5-d~Vo&sYr&()yA}S*=Lz=k&}k5_b-;YqVo+*ct^9$NqsyERusqp=;|lZSbl?_C{E@)~Yjr5FKZ?b`<B)vO<G=TCwnV94I|QUtfi`8;hcP+K4!6a>}<w4G((>f?pJ3AV0$zFZdG`SjXEi2ZO?BILG?$LVb?LSeR$M(>`9mO0eO_o8rzdb^Px-5KEDF89gbyw{Jnz6H})Mdl#a)4XH!F(a;x^=myBc$;+MUPTFYxJQsc$H}pEJPB|)rNOE+AHxaX4h25H&i&Bgw!bcn73erps)SThc@6t;YYbcVZmjU@Z<l5aU8Kh@W^0&S>L=ns{O+1W-(Y88=Im&Qu#Pu0?JaL1ANC1e4eNMlLqWE%<&~QvV;Ii9LA}6xQDL7>P(K0NHcE9$(jtn&_J1@=Ws8}|hMZeEc8;>nAeN#Ni=*sx<WDG0?vmHi93u?G~buI`P>P#`Zlojl8&U!eRuUpY4H~Fat5-b?FPB>2Qfg_ltgckhtOQ)(%q<H?jgUd^85d^)%04*E|f_eo22L~i|wh1q2RrnPPqQ-ZcFZrm4h{mRu-^h_{Y8#^yvWVn0jI8#V0+5A|HPT3ri3QVzJHPB=Zy?B&+s&MT&t!lqtQG7?L^liap5Mu?C|uNAHo$`sU!!TU2r#r!V>}EEK$3)f>5YkfKG8i&>0Bzi^6)pLkIiBg9tuHhL{y$g2ZgBog(sk;a6-eq)}Re8PWTz_t@{(Ws!0#?7o2G-%Z{kKeLYOrZf-`_ZR4Onl81s~Q_2Vu{1ovKn;Uey0j!x2Wj7VWu!hlYQ*4L>q-IcPc%UWQDieN3e`cS<1;iyO|Bs^0`F#`7srHS7v-ypNSjvNJ%>2$O2Zkp|?<Wpe#vQZOiRV17SZW|wun*?^cw3~6RmC9J0Srs=Qv<8j5n9R!NL>bz57(WAr9o8^di2=+qWBPqhM5Y7H$5g4T{nM)pk{%^>o8W#FzMLG6aJd)iQERmfhh~tFh9_d1&Mb8lp;IloW{!P8L>kOWlkL;!}V@a2T%r#fyPBJyK|N^6H2+Phv~<DQXK^4AT#9z`V|SZ!IwK2&`pLAG-&vBB(gNdJPY`Zfm>?BT2c~CW>axAw;&yrtSoIR`3KWwjs7~(VhO77DZ^;x7`UVrdt|~k<!bzmfSDl*9Rs^&*GtTI2RT9F?4ZJmPhd~d#e8(N-WTTc)E#rEQ`E>^*|T}YiexPN<+Aa9y6BvnJnLI0&~gU2T)l!kY$o>O{~HvCm33A^5nq4Kdw)l{e+QtAG-;NLKCtENR|_-VqK`d{laz6U!MKNMuE%k)pPXQJr>2-9BYm%VL_?$nP_45KKCV?~t9+Z`y*bT7bd3&~eK<9sV3{x+mBOU3s`>1sy-p*>k5k%OD%(=*a47)Az!gnEd>wNC&ugF&I+8<Vem=1|MB~6BZ2sVF)7{xF9tNV~(>_Z$lhOB}@kq;u0}(U%=>rb?n!OisBs^T!iYwO37|F}YdVxf{8=xatNk;sM$$7)E5K(gZE$W!W9NwtiKc)-n1JfZ9(7F-co^N-`7rxW@!!}+{a@j*25HT3eP0qRVF)eIVFe>?Xe8l-$Yo)c$Rv9O%^Ff+;{$CrU2gR_2#>OmUEN{ahj#AN$+ZeK5TPpZElN8P)`T^5)Fjt0lxrau9FrS`qQLj7mA|3;5Iu3HhB7%P#o8d^*>lWm))(u$uk!p-Y7O7DM>AgVX2|gWis3~F~WVF_Uv<5KjSAAuksPrXP1nbs`;xzGn0@BkINi-*O&iqWFKu_QZQ9n8*jUpS^rf8FNE|XFs=y1&`J_O_TkK(xIJ;KinAB`yF0FrDI^MM382mvXl7yTL1+QTD4S=h+)8g_3mPQvjHNIUy3<|<re{G+fXkQ#RoeZaJj9UQoc`s0Q2Dpl-B1EL+{8lkpg4V$(aCNwLz&!57`R8uv*Y77eN@pnK!rjg*R^wW)GS74(@12tsC+rCQ5Xy)*Cjtk8gJm(ia$C@nNR&AS2%iDf@uS_{Cb-~>YMg9hMs$ERd1YAOkYUTrJ!l=1w1it;*A1d^ghoSD~58bUN)*rq>j@RSLQN35C62kE*+);@Hc-nc5MaytSURhGXtWi>fmX8qB8#Jja#r2asOGG350xdW`p$)|T&G)BqAH`Ad3bf6bB{}y+p+1IhWOVB{3?*w$-Cn$AjGow%pJbV~<sK9=l)oF2bI(z6A#9bTi=F^YYNaBaT1`JbL6#QOpR=Nqv*{;l>92k-j?N%I!7#RAiTs=R!@i_({QcnisJ11McTzH>_XH^&xnW0-S3$8+C4~9Jx6Cgb)Ldz@;nlry`fv-7b!~Y*@}G^2hslQpO>hs=lDHEC@$ii1Et(>ki{m-(>2{vS^SC!4)}Hlyj)`zFQqI${<OvxdX?#A5KN=znz#ft@NUTkqrAP6{xbtu;zU%sglz=*w3@gXy9r2u}gFw`Wj;L#bc>8Ir<!xK-ncfgRsq`b?RksWaE9}}SBG$ZDhu`wS4q(%E4O~b=ut|Wo0_c>Ij7x)01ggmeB9A01P~2~h;T}zTcOsPH>b)vQJWxAKLsLbAA5fmTt@GONoppwG!Ca&HJRuoEZnva<4mJZb?qna&kyQ)_DLbS7#;OX8ZbH~a+n%N0vg9Ygs$8hd<X?IYPF08rZU*ffM&^*W;C;{iZ^pJYNQ85u8VNMa+k=flCNx-_TwpR-?nujw@WFP-K^F|pW85~65x@+%OB~>o(Yi6$Ebuv_AFKTH2_ivr;az~dvvN(+=kK*T^#qso9?`jE*x48jL}X|AP<@dtXiO-J&KGckr~r{7T9#YvoTx-OEVx#gS|_^so1PIB*mx=Alt|Mwh3^Ukxq?r_T|F2DUAk71ZlPm|%fZfG>*%M^_<6u@&^KC=aePjkQfKbKBUy=~Z5&}SmRW$DX`qiY#4coj5x=G#R$0Fcuct~XW6Wfr{3B9}me0|5l|@~vlTBa2Lo$=ovsBFrU=7%Xdk1Cgi<s+PZUg1{s;VObzjRbH73KHV(=KkRpZb`EV~i2LhQ3AbpbFvW-{T~SY5Zz?hi#(o)vwYVeg;N!mIhZxr6?g&k|@$HEz#yUwm`|JhaK^mPOl?i37QBgLMov(HymTa0}4=dGDep}!xQ2J$#A7}i-U0vZB=Cp+097Z5*Nr=M$_K^Z`xQwWx0zf4<kPFa1_xB6Gcpr;s*pMx&TKtx4E7mLU0OQjJXOSIJ$r<f>F4eKDI};g1jlt;G_BG`ExPTFC+bOoWquw<3t{;hv0G%1QGIjpK+=Gpz^ffIR}o28DDR>p>i`F-Q>D#dKYTbKF96cL5Ho;ShJ~vy4<)jN<TEG>Of^!jNy!OaOD6oOt_t$W)#(EN2=TkdR5H3J|&_~p<FM9y&_(EH!dIw#;|&g+>e5n4FMqap2}K+2EKB3LVqh}V?NIj&rR^lfu<ULXsOw{{WxvCigW?dI&w=2Opy$-H6(6umr#}2XVhDu|Kh<b%f(iF({BqC;XqB0<C{&ugUF#H2_tx9BWugE>jc+C|CZ#nVW=pM1E23AOz^`F9)ft@Dbjqu0dQJT?`&kJ?(yJ%y(V?aQ6KzFSBYiF(49C_guUYsSO69Q-bq3py1<X?i*@{VSn~8|X3h4KcpBxg6%^Wt1XEO+6144J5ka3HxtpJm{v$yFUxpbp#?P7Si|e6DtSg*5^lo@O1F7&y-X`y2FdP!cjX_XOI5^wfuD}$c>ZKq^nCu!gw1cC<he4GLCVz~C$P$a1s~J`Uzvh>az;(P!4kDbHLh?pcE9k~X1$i|;D<-jh2;u|<J?OR+N;=CUlP0_tlq<T>fEv+=0Q8@yo}dly<evADtYQ@{<NeOlH-L>#^P~k33tABhxF$V^1sIe|YYS<Aklf()0Sw15YAzrn@UVP(o!xY0X>1c>4qF??yRiiO&wfOwnoW&)A7Yb3T%OJ|qg&GEE|f^r#*=P8xlQRZLib$sZ9-)tT48xJ-FHPGL-BiKjF(z~ix$tPQ8$139A?=D0vNn0UrG^9_U*<Xq26L-5pTfd4GwuOH*7?zLKx!c##AZkeL$zSUfL%-Ea01getfBrB%Uorm0q94&`UucKV)ZnckN-?PlHIe;AO+s$8ma39l<uV$ROArDjxj=;AGkrZqF!XrpqkspWSohNC)<B^P^$YBS(<~9bAz;(v@HI<v^%3LpHBiZ$11ghcRt4G`W^1*c~_NCipn_Vyly8`hgKb8Mp!08p=<3p%@<3Y*4Ll(V6v5FGx3*B7bahKeSX7;RT`xDh?-0JP~D3Ys5}NYP3~`wDJX;^FuIws8S+<`Vj-(y9Lb|r)s%-`#H`9kXfV`Zn=>h61xzK{IFr(6spLJrj|W-G7Mp{_f@I_j&BnX1cpyv{#6B^gF!2wJq%9iC)jjJFWmp8qFGO_IbwL!y9TWzD#6@}2y(=8W?;}L$>Vfn+B4SdUEpXN2_VY5OUX#9;D$cu(a8GuR{=n#LIzX=R?xcdT}%_R0@1+G*+Qb1@8Q!xE*ZxIwm|P;{g^`jS?A7^<KAx#3<~)_?PGb62XHMLA>0IIySRGvR-$AVh}dv$;8LjI!l{RJ=BrWd$w6RzAiOlFH?mbtE+{KeBn`Y)Al8wUj^OJ#XmsKet*=J7iKB)v7M|)MO~513hVjx86DAGE*I}l@;8$D4!Jei&i&iitlnxScf6%xa7%7{I`tAe^g=mX<?!~nNi;&xHE5z`I8nuQkAnW(DO+8FZ!gS1`Q~j5OY!n1!IB1}>IR2hhST&1@&?`c2yrG7GiN%qKAgBOCGtrT{RP<GWsOxx3XrQE~=z*=)KU*M@T6xQm97VL5!Rm#7@B?PI7-hu=OKYPxJd{icTyk=Y+y$FeL&T+9vTD-Lp<kzQdtzT<@zM)w12Y>zKq}10e}Bww5^flN>>sksB<Io4=5|RCadE6LN}uT=%w}~5#}s2-Dh@q?vUQM)mCZ)(V@0%Y&c3RnJ&`3QanQY`FFqqDLg;J>X3HOwq+lWdb!<0tT3=FtWSi_jf)qd^`se%t<Y~T(keT-yD<DoJE~r+~Y6zreGm{ehU~r`-vTi&yDZnpP_pIrNr|E<m*s$E&bkf$*p?{zwl}Pc+5w@ApuDV4&=m;YRIdp_K0gIhu$4VTukI#`{$DcHI4^Me18KcM&0p>D{cye(yv;x%)4#5&V0<Q2_kBzG>!RD&L#dKY&ypp|b**RU!7MO#X@%u+7U9>hqe9p<yuSmnm+17Pl)W5L{w&{8aTu!zpO;@|VXxwkmmcp~;{^KahqouLX|F-@VXGg6lP~D2Dd>rp&7Oz<37NVIGP$bdOIjdgd=f=X~_WY%Ie{!98A%?obo<G$Fs7l+L`+s*05L%6f)WXSPw>9jDa-`yBVN*4FHDEZI2tvGcgCYK_ZcsynIej*7svfS%y`WZDF1zfCfT?tjiH-7PxikjBP8ygt%z5rQTtQD^RPl&$t1nsl<n;L26R5u%w=p^@7t{1fxwX=KM^uk;qQkV_iX~+T$lj9^UtO-EDl|*z>cQ1RGdZ?tnI)pHL^Nq&^4(QogukIn>?ZrZ&6`AQ#>qg9&(={~2u#|+Z#AQa9^85`jH$DsX-k9%a=uexh=gy=GnV}98$oLxAd$GsQ!nZI#@$Hria3Ile6+{dq#S{TVp1ni)a=*n=v>n$%kh7~Zxt%mihM~{h)MqRGPq_7V3o5D*N7}oBZ<d`wyrZ)(S*5^R(>ifC2nb;%}>-v-YOj}#rsaM%9}iyHV3Y3!7P$%nJ5u7JoX9#d0YTwwfbLQ`i31{iYUIFRVFT%rV<`7<zY}-gvT8BHy2_@#~KPxB4U{*dA95%*_4z(`wRp%V=<bxT2b8t+*4gJ`}ZA%&k_uSr9;+pB%{#?^7_rmhf2uXu-`K(PE{x01k8OOg`H7`S5$ZmHtxR{o9EX}MS3)u8KssFDK;@;+|yDVI)Kdd!O>sj6wg+qGf90wcX7RiGvg+4Eq5y7%E};+;EHMnu2vUt^$8KIW?AbWX~0I4x;GIRM7nTa{?xnLQ63(Tfe!4++_!L92B^x*+H6X3d#0>!wemEA6KsH=Mzu4?3{LDfiYh080VJ#jMM--C>4MqsE9`FlIRG&W(u}#GTY4{L8S#BXXSGdWgS|aa@S}E1%V9`km)jzcURbBfn<1Su5CMsyCxdXH>Zi#5Bdd5b@9(Q=b6*wkq*VkJJ_N2D0>To!yLxjr8I}ckL{O)hFC$8H8@X`nmKjr+!$zrSb%@iLGbd1p*Z5pB*>5)3SS0fs19a>2FHmsgwB7Sx$jjt#fP*b^eEOH$oNWUTUcRz%+cwh&P!<?5_8&^~y)<my_0a^qVm`TGvevNC&*?SSM~0~v<f%a0EEBHQP_<R<VblC~ZxPtz*ZeXWz~CTXkO07$ox?h0{KJ60Kpdtm_6@rLM!UDY04rRc64_o;N8KhTMjJ7SR5K1qOU{fU&Er|944UTM)TCMZ@Il$8S@%O!d<NG8oHE^IamB~?`k}}fwRM3=%fPe&z?n(ssW#0zz$EM}&~K`U(Nhi1BU5@1D&jo0f&<xrQSHaN5rS*4ZNi}G!laOFCk@6S8i~VP9>z=)=*Ws-i;Xugh)bYq(UZXcM-oIh?y%y9^LQP9C80J4JUbNaoxsqK!$O>JK+)SkomBno9nVw}x{YCIrH{Ao17~zy=s#B(E+&T9hr^iYO-Eu%b>a`9Amt=YfDY>hDffO5$?CB|5tX8$B^YfbIfx=Ajl>7VGc$~q)3#v1t6Msl35q(34jczxFTqHe+Lj|4<Un83kSf8{24>D8cl?`mH*;N2Lk_?{>7NKS1NWc)P^{`FAMGumqpC@8+)>~P&HVTNPk0s(8hHytgs5~!>8Aqr^$Wm#|5=+<v#(n4R-@Bf`1Q2X#ywNAT(sA$O+RWKqn^4DOOix$gl<LMRNxq?E5or(L*2u12kI9fBo<!~_u&$)8SwN)=l4806b3Z3kt?YC{P*u$!eI-5Zp-x12*9n!H*8rA1W_$J_P`1I@-R%U#Faiw0&mDmty$-Bh^P&_k%3Igjku#sfe^|%y6klFVe6a!3S8F!Owhs!Yf>*;Y!O}F;7!n_88=W4wv>Yb#{IgT9(LTsUem+tgx7R9`S#<v*3fZUQQ};n1x0vOupmIIqn$Q)WAD6HPxQt50A+1)c`S)j4px3ZPy)vuUl=Z;r3C{pmhGDavAGry$;|PiUu0#b7~<OUbB8uQGKS1v+z*{(br=ussrMaL(C~QtTCLr6+?U3O?f*;<C4uT}G@}>oL@(SIZ`hI0YF55_NtUA8(2N_RJ3{;uASE)Qe*0=I1W&w{k9rO{>~%ZA^(21lya-2J28`6MIs$OLzXsWoy?suvf!Wg`DT;NdrGw@3LNj>Z)NDIxM8PC>0c5yJ^^u<GH?5!9OF@;R%=^Z$$8M|#LrsP^-AN4$t7lIJcd?DgTUC)Tgyq{0V}+TuCXYT4#3J2WP{D26hk-YIpenog{^1W|e<RO-_C3PYoWvuzD5S0fA?Tr!!yyrc&n3UpfOJo0EeK31nmb%Hx(o?!L4wPFo7p~jp3khy%xeter93ZwY#tn*v>0SHEJ61E*CKJOIx)1FJuLsC@U_}9a4A0;F1XvKEw%MBy6(fO1sa8;Z@0KuHGTusX*hB#{`msoksUq>cCD-4Yy5!j)_bHhf1Rr^(P3?N@T-aR3aG!8`5<WPi7@TlV?qh-4}j0#iS+WArxSVTvMs13-nNJ0Kxcp?l6W+B957JL4r6ROa_OG)v)3F*MpC%CkBz<xyei=z^SJhIL2mJ7bh(;@CjM?2FG>g*2he|{{8unC;MuSgo&b#yI`e@Ngw|S07wp&9c?h3RksVLpGO-e01{rq|LI)GR6^xBxf9?Xi(tT*d<?jyAhXMjVP~qP-hOmZ`o&7q=GT%6;%WGa1i8C%}C4z+FA)vV7C7|0I?JTg}2gOGi-y5w?D=`R^I;UfrJJ|_zHOI}vIKnb=l)y|Px5gaqptTaVS3CQxdsByqJtQhxBJym2D3NO1Mhh4JR%^kyJhPe@Kc28@jTcFpxK_qB+ON-<E|?KQd!=XM6s=}HgpShbCj2YyYl#Mzb@1Wbj3uRcNRH`cZ}K!?Q~V)Y!}p>s)tpuA2|Qv2$1PjN(!{Hlh3_1n73q>~>@dFwd4q+|UIZ4=+oU+FU3j8{>*h-q4FGR`1snX!GGNy{U_tRT3_~Rho;lf*SWeHUd%Y)-SWkf$vHN8N(qm}__-0};neOk1Od`W~R}%<-4E5&I>W%C8nMvV%>aWK6LO;$I`x0#u*!A5r-uifgwD<9JLt}Bi;YUT2kYXe+%rVct^m%H#0@(QQga~a>sU1VUZmqiP1cGeX;6h6<w6*Wy;1o%K-w&_jD_B09ti?u%VYLZL8jj1W;Cw^R>fZZ(gpj`He|qsu=ZP^8R)yS`hIL#9Yau_3cc+C?;T&ezA_NO$$yeO3cMPXaSg`Y&a^;57ZufSG9$dAWQQDB~`VSBwpq^yB$M05VF8KzuPrSxvR6=k*vLkj|?kIk3Ka9PJwuAID9n0>2eOkE*MJ({gQ>;<;7TnN7ddLYW?jQsO24brRWv79V7o3%Cw-}g7zC<d@e6~jiP+1Uue}7bERS_{>Vg#`unFa8id8dS*C&Hw1^31MAoh|Kg$f>IpD!vMvUy%cYF2f{L8LHAD)FnTKD=*+o^9k(b6?1PtIna14aX{($_0CK?Q#<(_uUQw#l2vLwJ?|PE3206=GYAAO7y=JK=VL%mEMMG(!r(Nr-zFA?n+x%qPU1x~*?Us*z?1b8PvL3b24~)l)7gc(PF~6C&(D6<HI4oLEog<a`9CMF<t5m$EKi#7u$%td4#+3G1Ncj_`V0Ul8e@j($e;Em3QwH=go5j)?9&$~w~XJZpT$c7;yJW}{PcXdp)k=6h7U2%H$|H9!%an;AHq6DVZDk*;aorYLu}9fQP~u0o1hA=wt~E9TG`gPvQ|p%#zj>ORJ&m@#q6J-l>|m1fph!I{D|?<DSZ@kY80aSnmlg=C{x8jbm$Jn#z5Dqsxy|#L9rzg6#0pW$tMt3riAL=(jSK*Er=^|rH<n!kR*7e`%n={FrErau(gZD5{z#ZG}o<2fT&E;HsT4Q7_4Ayk_);Hzu92rv<VQ0Bfih|_P{`+tCPyr2O+_mh$NguZ^T(y&)FO3CJ13afL3}c0Ta)a&r{H4_iPs0DwUKgN6B!Wu3$Wt(?d02`u?{90Sy~9N1WM_+9LH?<drN)m~%Xc6)AIAkaH!ctD*!VX25Xd*E4Y97+Z;Th`P+RZoIIs$W{QldkrtQR1jR00yN23<(yp*E8HbY*I1vFQRj^YNe;d?B{2c_#4rOcn0SnLJvhg>GRs0{bZ3_+a2fm{@Xn*2^7=<_S&%GY{~>*+e7~Qp`!K31X*>e)u7COps<w<=eg(RVo4}3{IFO1&p4x3qNtRLB&t-AC<q{NQz=RsL73<_KfutY&op?F&Ku6wy8+k^;#n6nfz8vsdXVl+C2o(M7@xXry8^iWPnwtng;=EKIs^KrX;s22Eh8IN6fg{w@|C80fyE4$7=CvULOaBEnUWGsbA#@@AKB@#s<B`4DQ7?<aBU~BNMOZq~)rW%X`%9s^g&d$j#HK3gx8k+2iDAN2y%(J3Db#HnAJ}jd>XoJg!%@Cj*SIxY7ZL%sFPj4iT=N4AcmZlaxC}E8vvXj+umb;o`psRTD3E~*fy2c8usy%Ck@dfCo7{iv){dJ<DP>Z!9a~=$2mk;O90<Muy8yQUw_1uFyXdU@UF-r~R?On9xQZbTS)Y8VnEmUx3eqdA)qWu)B5c#^Zn04!ghr)IC7Us}*w)HZiBt-e*se|vsC(PKb$9PtUDW%SVb65RS||ZpEP}Gn3Jn#hGF1o(l?j70tG9h}Ot6t;X-IT^6AWKk9i;uK-Oua&taq)wsXU0Od4)OCkfeY#i+H%;OQ{9<Fzuqn;*cuiAEwPRepGPA;79WZ<32%AsX2RIJGchPFF6Ekdrd$O#x_06F&wx4|NoXZ$H4FBnEDMBY_5YIXVw$!iQE+DY3-dLb(@fynVwW52f0-|sn9qT@?Zr81_qpy7ct2v!;RN!rB?Pau9Z$B(53aZ(+{Sf)0_LHB1v5PrbY_bv&|Rm+aSqrZt%<Xt22f_OXJWuAElpr`1|oK?&LW2vh@Nyu}wg}pGP+KYNN_WO@9hb4WJj6qk=<K`);)wrBI~Ofr(-D5CWCA($K9KA+kO!Y9l<nV7_4A8s0$liGg8h4RgvaE@aKA%#Ema=;E8rY?AzKdy6Z@w$|*pW?TF7)xKISZVPrv{nql@RH%f&*Ftz%Yvr}qao?LiTPsUcwO%jwrhT<$zhKk;G^<Ci*4<g3>huFE&1bEJt+;9K%<|l-{iFnIb|0GkCVaU4ytcnHX}+Y`6Ps$A&S5*b>Uj#=${F*Hf`Y@~ya<bqBp*hjah?flZca|-$z+=i$Lz}x0;&{}ak$<Uj=xm|-4$g2?0Or`CfkDS(Thdep8KB#O}Q>cF!EyC^hUD<;<|?6ex$qZTDVyEEmDFq_U7T<B7@}rt4$!G6wbO65iVfu*(SHq38jqk$qscb0t=1Qd|3>l%O3)+4s_z{J08gM{Tv+K88N!MkyJYxGYyEDY9?|`5rPNuWV6%Q@<0I7GvI;zQK(geFIpI-96%=q5vBD_pb!=z)V^0<=G=hZHd$fWzxAs**K6FS%k{IrgmpY*IF7w3wb#yT+sw`jkw~oMI#){q3X?z(6d03<h0=gHmIO(dhKV0pDg)L5I^YFRI>fjeURM(iTyu&S*rb7Aee}~vW_khLC;oO(MK+G7SBnnYsO?PF#TM9G2XYheN3=oA<ZLonhQkJXBtR<#kl)+!90InD8b5fXD1Xh=4(T;+HiY3zuMJb}76p0<9JH5J)biBmh9zd{w~etRzYi)Yf?VxY6#257XsKzs(BLP{)Nkbtlgo!U^bebc6q4YjUki+YIA%;cgFRR)EDyi{c33Q8RRv2|Uxxs)ueXr`CS2U!)@c>uM95V#<qg9wQ<_j&{I}7po19ai$K8Pzo>?e^eZ#7RY1rxy;jISM6Ol!h*<M1^=(KuWaR9RRRAA_SggR(~NhFQPDbJxoKhO8AOdhy9I4OR_n&8m@D|d(p6OM(>MY~)r{9ms2oI~EYQ-p|0QqQg9p1eCyq9@Lw;^@4_3F3F<YIM^uRD!GLL8fe_0Z@I=GdvbZ#1nktl1cSNW30qin18-n0JBDKcfH8H2*iNHn{Qpg0>BALp3K8_L=6u7&oLFbXDkG&U+JO-Ko$J2;exQ%J#XYjC2-#P1oYI+tLF_b!`(oVzdiefa;M)t#&m)r;<R$vce|bA<JC?jP#_xzM?=ci$Wlyp_4SwIGugm(0&Z|llOVkA(QGfsA$ig|f-`A2e)Lts8YVipO|ax9xgFCaLzg7pp!Dl^5THuJwg?Hdtos*dk?h_`v`@SN(+&}%xW0NpVwA!5cr0&CS|mK2q^4^}W{RU^Y;~nA(9KXO%9^iXp{7j=kdKMvZWPmmi)))S=1ID=bqTS@A~#<DXyD+&(J&+iHd4`J<gqewW6peCsUYe#J3RfnX!qKDl{$xoq#Nf{>C5t{f3|V^g(1U3RLIN~6PfdTN+V)1p?o2X9->Y&??vTnZv9MHf(#pb@|Xd&57!EzSGgFqGOS{d4GFHZP;5bFk@`q5-1Fdb_dk=!=MEwzOn4C(K|(-2RZ3*i>*3f){y@)o+ZF`X4oPT{#d(dd_E$tOc%&A-E}5wFm?AlNN3ZmoDh`F&JIHja_CM1i{iWE%b6rPJpR275w+zOfFWl}oJ_sl&+p^?6KZZ^NmDQdO1l<!C3s6v9x@5gNV=gUB_3R9ruo1N}lKFYzG_@NVsry1@-3IQYCJ><0QE@CSK0{_*`ebo4Mp>ZP#NxUB+0MW6&g2U^yXNdr_1MqTsT~U$_E7MhuRp>M!LXoyiGV0q_*9$$ooX8wACB*Pe!NrKC`8)YwkaF(3BKha9Z{5EH%KFdaDVz8PoBQLnQ{hX!@76u-4KdQ>j%3T$g_2F`F)0|g~8)6tdir1Q}Ur=9)YFNxTBYu;}&VPE$`G9A<(rx-6?kkp@e>S!I)|TPA@4mi2$>@Kk%!_jY<brc`#S--1G`^L}Gc-11;@=ex_=6Hgu_f>-Jc;ah~9<K|5A)09)54ld1Ki4xRi_vtM(>Ux!v}&^)<Vm)>@xzZ&oracQTnB@C&RI;STOd!5U=tvChw%UgBFi!rVMuOmipS;<}S-0T(XwvK+=A{r-_W`dP~aXzKMzW^h2tExWi|94biX1$76mLzt1naPW${)(;h<JG}%Ii8rI`I_b&72)gNF;D>F(X6j;j30f4<Pe@Rb3o6Ou<!S}Q5L%&`@v#;;}m%jCucu4Z&9ZNfo&!PIc{Qu6n}s7*owgSdkDi2Jv7Xa1`2`5#&7~lUt$Tb3B1!3mR4Mw2WS5?R`1`eft011Kf|hwqqts_6I#L%?~h_6We0jqc?K%pVV%tIR8dZ07(*IU2<Vlc21g|jZP@O`Uue_;o2C=3WkHzm0E`kTD@=RTWYXxYGPJz7P2UeBV(39o?I;X(ARK)ClT0MU(M##-pzq_)AWC#-9JdMN1O?Nvc!IOS@J<eD`2Sf<yft1So>~|m8zWETd0i;YI>QX>8}F)^sR%2~p&0$3HBtl02cb7fW}ATRV3$V=k=A11E3~E&dk`~~zRLHU;Sgkt2(C5u$Ux7shf&DEgrw`}ks(w}PaWLtH^Z0|g->`_eGHYUKCI2qe=k~&`59?N06`%Mq;9zq1rml7q0=j6nFsAikuT6R=kiGl0+iB{^eQIN`g=mbfG?4r_>=FwBUF||gXY^0K(!NU37Y9ylt$d7m}=me_Zig&W9Re$1GiW~!dR?uI$}(2X`R5s`YCCgfA!MB8rbKBQc1K}?Wlm`U&@=|AL=e4<$pe*6b#^>1FtbPmW4lrp18erdV7-<RHbFAWU?Z%umw*nR}>!$aB=u9&hkp0QQ^N*7z*m2`k*;g7<8aRs_->AR@TR?W{GbPXAyIqO=7z1pgFYTT<zs15iAf|SdH%j+*1J$se)jM7Y4X%p9omFc|nHS;D-!wyIN$x?2)Y)=~@BWjs2c2o*gLwRho-ic`JiH|K1^84jNc*3qT0x;8jvYC>Z|~4<iVgQhlyIgdNS3I_AfWyh30(9i=K(EV^Y0*?=OSH16pU({SfXl#IE-%1mn!K8f(j^7&IwXwJOMQk(UzEP6r^_o>-ACl5w+%hlOXrl|k&7f-z(EXwMlCK~3GH(62DbgR>=B;&Fy9Ok6Nx{P&;s(Inox37(N!kc?jf&kwt4jbRj{OhA@#p*@Z>I`dT(wP>|1Y^WpU+Ve33^WmnnDKI=bZtK45S4>e&!oR7A~^W-SX;f$&_ducF_7_Ui_wFbzwI=c-u~O?AY70oYXCM>|4;%8QnPybkF7wBHKH-*slGr!2;+@5|4c_er#J->BF|Sninf8ZiRJVu5>3S<z&KVC%5$`{m9*m`(I{nU$u@P-Mw!%Nl@K6F73$Sr1Kgwu_ipKC0M74!@-mi+4ZIGMLlDm;%j4Z}@|%S!Y=PJ{r;6f0gnDy*|C0HWFI~#77Tj+gZ}2XJPs`rHS^!4P3PEhYv@}9zgDw}FX4Hl*+Dt1E)bDhMk3d<0*;ors-eb8rK0g6Z1REVlVER;gB-JG#G73Utc+X27lD4|wnePV@UW_^k2$Q@1YW7YKvcW@wGNO~>uVx>?)Qzgv7PjL|wC^R=E8)yTu0u!+0LMfZsE!P2{_~)wnzQ-cNINF1t5pDnHNL*TQ8GaF$(u!?tAhz;F9;fRXUB%!{F_|~0pO<8;#;R%3nFYFgoD-3Y4JNEUBa-l-1H=Bdxk+{Qv_+Y-@)^FqjU`Ion{7)9QD*AN#iF+i$S%o-{$rv$u0aP_08k}K%Hd%t9z0lu{yL|Uyiw1Yw04)jDD&572ajM;O=o4fX6^qo)KZ#dseU34#s%FPaB`oQkGYDJim}p-_7T1>RG%ckpQBJB$~|m%l1f91;eiSn?}-133Rn<MBYujIP_^RA^%~H7?zp8IMp}wDup){F>!O4FMec)Vz$GOh}6j80!nzT-T(%8xyO6hyFD6!X-H3&8?zeC)<I*Lxu^#luQPC<1EsrA&zZ2C7TfiqZdh!0Nq9)6jwh#iRe?1_5PCuap%kW!r0e=8rY~rNbQah>DX6uq1<zsxyA2oFweRG)7PeWclr+c`9`8&Ec@_)Tj*47hqeumKEAEegiE1<ro^aL~OAHkuD(DQpkui>i$YQn59h;T^0+rX^xWO7#xVaV|6?}0E+QUO_*6Fbz^P3XbbCFma(o$iTRTL|^=KWtH!5;yg*~qhe`=zL8i<9+fq_KX_;n#r*(0FT0Tq)9OGW0|~|Idqhex`KUjqk`v9ZyUZ%|n_6A=(NSREJj*<{bz#>y&u{SJ<vI*<CWN)_bi>g6*#2;$g8iWeA-T`%VD|s9}j=lNh;r92a}8A1w$D=bJWt#9YEFP5PJymy~^n)=iO<*|z~v(VYu_q=O-evGLaF)+ha@6DL>8BXgoNbPnseP+DMCBkioVpCBQ#XdATI5aeod{l&+l6*AcpHMz2zA9AgkCfg(}*!^f`j1{Rf#8oy$NFuh!<-p*DGez7fE<Xbq7*ZEt(_+y~*G{~<es<pV|1=^144??BkPsz@6T$Dwfar4ey;EiQ<5<e;`4=R_(~t$6h=dB=#EFJV(N<S*{g;ems;-tF9)0MzHm$ct`g;y6g3=~xa(H5FI@Og<#GrrXqPA|h0qCXAP>6%dhKF#eb#i6DgvdDiDf<_dZsZDg`LXu1&M_80_@5Ioc30;R_g(`ii{0goS+3kqQDKlf0FDm(Y6Xj-hQby=bOhbM%)dHIDP}NGXPYt{QGif`de(AUw2Ntnx9N}AU&FyYqDj=h+k5`vnf=sJKQNthQGu)&1|K#5EQ$|NDU|ltaRq=!{@)9_wEkA21jGU*+jSK>f`4kV#fn;XE6HuWB#|!;0seeyXwDaY8~mZLJtQXi4P|w_>OnlQoS5Dp2c|S+DW`=3p{AcyeeT~UjH1Gl`4Dz!(xPyXW|DNkOzR37{0`9-P;Xi6&N|lDt_xzmRjdZc>E!C+#Xf1vnlqXPd<~WKOY5iE6?ZKhTtj!x^nGv{vnD<<7F(~i^e%v`GLouoMgv^v1PL4#bvxutBEs|Cck<)D83azUcsz@4)M1tY5Ll2Ndodb$lHHFSYZMp;?j`L~sCLZgpVtXqJ^5QS%0&eii7ihvlwS$HDV@!oDUv~!UXxijG&73-e1rH1mLWR=w7d$|1h}{6u<fa26}^ndoskrMXta?8e?^z%j~>RdU!C%q>(c_LAmJK3;RpUHd%J<RgewLNy#9b&`qeliU?8JO#QgsE3P8d4<T9*fWWbCmuA*mA7&J9oJ<#`<LCNLyYGHrVjEM<1lS>h=s>2%05v+tZ8Jyf7sY#8wTA(&Q51s>BKgJlq0+}<M;>)%IX<eb^+g9u>04E|4d~w_P1#}{u`VsE)ac7d?zrj!FT^v=NK4)2jKHUxp)vji1pXaL-A+}{_i=Phpl3@T;#xOT%;Q^k1qY299T!d;2j?3x`^VxE~t$~DE$L=e`aE-8J2HrY<eIVq#ca7jVf**gxC+C)`6$%>H_u;9yyA?<@0{Qq7P~NN)ELx)3%*hr!auWS2-l;64IOb`|3I8-^lQDw{^z^H|zq~Z<G(a`Za1NGNoCEvGfD7WFc@F^y$!y2WjW4be0WJg^rtik6D9rdXLcIjotD#U@%rk^7_3(p4oQKYgL#(Gd!>n%Yd>6T04_W5m*+6fIy<1vMpvZtbHqMl5PCGLQiEU6^#r|tCTVp^Jqb$Vn;D}b^ijGJt-rl~jhzZgtpQ*VDnQ$XwH{Y3p*T2edK)42Vz8C<Cz^Mij<_mhEwKIgOw--5zt3{3IX8=Z`M%Oq=c-b&ECom>J+H~<pVuNQ>j@#78P1{j$i90v}b1I4ydNS|ubUG4O=@jz>AsOeA2ZCZER)+$UN6X)?#D!%aywqC*d#)vJ!fmYTqC=U#w$^v{VOrTqHGe4!eHlOQj*yNczyc2d$E%K8<aQh@g}y_Vyg?B2wihFTrWGVQzTTt&z$qcbo4}dQQZwLb`T`0`=B3h(C1#>3iV_fy#hTeIlTQ=nT$t%ih@;a$FhlpEJ^|t8u%DqvZJgYm8!ME_3Tmq!8>Hy@HK@R1v-6eg(>ZP`CaPw@I-4Y1QC)7Rq;jcH#1{prPF?yaR0U<St)uuG1`9YRPnNCn82&mjbuLwq&derF4A%K)fyHB4Ca`8KxB>$5&?MRm$l-&uF8SyMLw}UoR{{mSlBm~-(#LdAlht4vqaQijEoqO1KuYaX07KkV#8Za(h`DYqmqI$llk+OaSqaLytMMk&hd^4VZh={K-c!b(a8G&N5X{Zo4c@>U;|HxfNjw4y-)f5HXSJU`+pC62Ts&iZTSEy7aLD=rTcQo)EF!$a6Wn7+s-KE2jTUhPOj}N0H^5<t^F{FTg6b8&^cu7Oo^uU42bE>kyv|K?INEB$!i%G)!FskaA`FGp(1!M5t!N;&+{YX*E_+0$*vm^3^>yJadsM8Rh!$1??0~&zB;@KIfKEn0LT2C$f{O+uI75PTQ>jILzCDRRKn#7a!-}$RJbz+>m-RJhYQ5uw9SD0{Im@uydkgsf*?9qfJ(jSX{D?-DjJJRuA`?-zzs^Yj_m8J8p0;Y8!cRPLt1ES6^JNa`M1A4@rZDC*3OA>=CgL{Rf(XJ}kf0*5J_~q`*5zqP{cyB}faE#{e`Rlhz#?x?r5d^j#Wmt)z+sh67re){+j}|iOYE2q8Lvbcdg*D*GQRyxSb};dfk={e_djB3mJs(1vtg;kBpmc}GD)>b<*+Ah(zN$})(bMPQWZgT=z&X?J<5VUZWh!HQ;itm8{0UCL#lbXs*e(8PC*Mx6rSBHeG^EBVMjCf-)8{6?ao{S6LPvpD=-~83t}SjTYWu_U>%R|vaS(~eyQ+TaciW^xaKa{fXNLKt~}qXGX}b%Tj<h0NC$U7iRKEXAh%_6PPumh5_q>`nxpP=u4(#COsm1GD{6xkTV|`36ItwcL_bjoFa>pw|7@AuZO897iu{S9>KU}8p|cR0mfG6_sZK9VPIPhJX>mR8$nnd{a$J$@k5oyNj$R*qGSbohQ0y&K3NS^p%rGeGV<zkxT}g70P$5lX>LsxN{W73MyG>d9tgx!TMV3o`i-yJo798h3w|az$pZ7<S_7+UR34Y~j{!=B|UEkcfUE>8lmsPy}wUBMFy-OmIgB&1}d=Brz%3LWpn5l-ZTn}6X`jzjM&co6;A-jtaX>F>hX<&qp9L2-D^MWk=yE<LF*ia_#uUm9LZah~ly37Vjqesr?`gKQ&?Jad38{+U92ZLZQ`bTt`NrtD3EJzwhOa|(CI%e+hkc+md-D4@yxHw9qBoYw!DI*4-PhFb7Hs4DGQg~A|v_@TAWQ+vSJ>Onb5_*pnN{{H0rqt6`!5)Njsg%UVJ$PpX3?i@|M{k6(mC=RKItm)vIYCsh@=qM~3(4vAW!_Y2KIH_@E3e4^TTLQTdly-K&ZvYZzBkt!^@TcnmLzzcYefGoLogLKIc%p;lv5G#+l`{LYo}oiqW~hsv#@VQia~-EKVKtV0r46yovcF@`RoCtSVs%zc_R73NhTvtP+E|}6EsT5R=k%zp3TkwR+qD|Ite2Cr*eB)0!W*^cBUZr4S&90li>^H=j~)?gQKpWDa16>Pk_mnWi6ThyJRFZu(1#)u2(o~_UDB;S%Y_nE{5Ua3QcUHVBnTTx)s#B-ov^eFXuuDD(+CMK-nS@P*XWr@7%-Z{bEt*AV0A{h)&(wU`?{#+RiGIfNLX^S6M1T&dLRr5&`A}iOG|RTqhhwXJoALz0)q`y^xZ}c3&%UKH}UG-^p_%9G9Tbl*$Sg;xvznoRbW=U(SyoOM2pW;B%3sm5vOncN^Z*%k|7E|0KPJ14Y)0#d4i&vTy;7OgVB~?r8#x_dPftXrfoNnZA~~OJrlS{0o!M`Xsf<R4i<{*u0@=)KXGf+;T8zF27N2&C8?^Dv@UEYKYnd%6E$nm!R9;xP0qW;^dPKQPn2&TApsEZgXGYV(N#2na;mShV<;_Nu|Hy2>%_df`;m(V0EBnaBY5e5+gVE5e1lu)U|v>;Mb`L;8nB}?44hd>^!(Na=a$>foK0W;+LBijfhphQH{xPG6s}@OzSx@*_IkC+lJlen|E&U5g2tbbIOsc<vj{iy6AX{{H5-iK2Kb*%2G6;jJOk?I!j_gW}PM!luLli5r438Gr3I1Z+d|-qSB_;70hjZmAXLk$sFGh;m@URoSN>MEs*6EJTNSO<p#O+jablhKB1}B2$LAJbk`oVTerUK`}IAf`i0s;iyM?XV(D?t8#AhEDqH12KII&P$E6tWjN}@wZxC@H;lE6&MH(h*Ni+B)M59UwaTTROCF(q`pMp0z4}R7im+YerO=HoiNS`sP@bhjZi%S36wTj2c2VB&1rKCP({@@1n94lu6d!R&AD=tG?CBS>SgNVj4HEjB=lJq_;?8MRZB@5g@c)n=^KDj~LzZ#zhK$G=Epra9U<^kaoDquls0IR=><TI|PkWfS6c>*;rz>?-7CFsS~QI`mQc*v(CDo;ln{S&O~CXI6N)6H2!VZXXT1|!@9m-kE*z_6r7S%BQAL^J|W+K^wcb=Ic@q<`O6J(<ZDwN<9aPC<kCngp%?vfi)shvjtE_WnpP3pfnd^AT&YSH#bp;aq$smRQd!YGayL;|5$Uo7+@g2uv*@39nEChXq2kmr#t};~=lK9eQpob(u-CyU=1Eqalx~NH&SD;LQp=+$PB)Xa;zk_{7eB?lTvn;jAI!Z9+zp8pDK~TUDFo5iErJl>RW|s{rW72dcDXOrQ3g(RDm3>S@2jqSID+$-4PAbNHT7HHg6}^%&}$^RwY*Om&DripbZ8&iLVqLws54l4#Kmji!;5_#hYVCkLaM;L5$s0vZr#Z(A(e@t(4T9k==SGY=8xxup1L8t@>hyABoMMnv2gA2o`9@+Vvm<ZTtC1G<l*>+3amRe+*Yfx;;>McDu34kIiee|;+Uu1rJF7T<^la?M$1SfZ2jWP_vsk@R63!szQXf?K5);<mc~2C?dYOJxA5>@+xFwE02ALYohfH?=K!xIVQh*wRL9HV4=yY1>-nla(4;D+f7IP1pc}d#d4Q_`f4PV1ffn1C%G#0t-yAkbcNF1T^EI%I~pDo5ceHoF|1mSH`|8By>cBr(JiQ8Z<1iYep@2)d0Pw;ItR;f3c$}*=rw8Ag*^3bd;WkM^PURktDG}H!uY6;S3WnIjtis7yb(r7V_yTPRj{#5Z=g3MMAcv7a^x>3D5N=?XQzYIXQ7`EoXX8(T#K1<)x*){<@r<e|f#AGH((!i%HR{)-(w<?uJ4pGPG*gGijpzM|b+0R0WDjA<@-+AB+>JsN6@g>r=L+n*`5<ACM&ED2>uPh|;nMMLWuOsi>&KDY_@>SlXh6RlDJ}MIn)c3f&)T7;$dW@Ud1TEx~0i$-S7f6a%6#R73)3qJR)I87u>P0nZBcl)nmm#XzWzPCT#(@b3(zHC!nGKbvIDal^^tpq>EOUkaA9S<}%R;od7fM^8%J(Y$*vC8e?CBNmekZ^{icJ)*JR4A-nVO_6|mk|-;?Oq5X^;VpqsoW2GyWf>_YY#gg@1JP?0OaV<OqMuNvVv<jo|J$ia3=P6MDhxFwfJEdDTRE57ToOLB-+PM@!^yG`$86Y?_n4(lbj}|S<dv?bUxJ7*e2xb`h8RytrkE*v>4F$TWobwjgBs~1-|Ry;21bI@OrSmSnd*ai?yIjmfRoL<x8!aq+q_|vASbcE;^|e9b-`@zruC4RL8&4P6r*qeVYNZo$FLxFtg%=ue{!UAzb#5lctQg*I>?sKwkK@`oypX*^0S93MDnVt^Xu&S7iwZ=i-wbPkz-0oPPfEdX#V0M?o*%4BPPSiYCcBWOj7q4DgaZNGr47SHX!hsT&L(pCe*de4nb&QAJmG90bz|arR>#}jO!<v&n;QNwyy=(_H_8gDF^?>u93vrn;(p%2G?5F8Z~DBNkLo4`W|{Jxx8WOKpbu6DLRns@HQF4;sPz#nNquBGpN9tZE4`~gP)~~yDN5keX3uj04h#Rvg!Y79pPX*H&Tv<WjBIVGz#niAu8-1S|Hj&4rN6_l%LcF6s50>D^B+mHppQ&qJ^yR?fcK!zlU`NhmcAQ#6Qb+4V<1(ncJGy?TDD}!G-L{#cqm@SVG2~_fCTq4n8@i5=8P;@HIM!*s|K3Nuu6^U^J|7;XSsF++l3^*S?z{J!d3C!Ey+rfP{hmk`QZykJv$CgIjzqDI?z}^vo(wkUbX{;mXBu&OX55I_B!35qTz*@Cn9~f-C86kmz05{!0zI=V_%Hm{Xc97>f{`742+*dDQ@BgC6gM$o%hVZl2En#EpNlF_W~Z*H9NAq0PO&`CptXZKeKiSbKT=3A|#=Rh_;#$F9nvQ&b`E?)<+#=A#yT9yZGyP*e$qlIm>2u<za$n22}hrx8WC(l1T;;d0pf%8=w^NM(TRM1`aWlmld<pepRaa}+Om&4eEKL&HJWv~6V-<8NM4^vFdlN8pkshuOVG(x_S>bow6|h_T8bSx1^iKpSEu)Td;|gV!%?X~TNSlm8?qggG(5S+Nt8ogAPo>>cun^!}l|UR>2Bk}o^2(fonc+M$CMRy$AQD9s9OZeoH(#mC1AF2wTHC03Sl5qSgokJln-GIOUSJYNabUQ{{&0$>Pe&%*N=LmT*)T!X<gJMh1}a%g;T`6SOlZb`Em`$VGR-Z*dAJM<2JgZZEYeA+(yDoEAmAx#vUkdjT&PKP~5;%w!$O)L{Dd$x!e%Ec>Wa=#P+bWc9l(=cs>MhZW{X<qb03<kca5Nfc-uf9k?fw8X9oO4b4c`WnSas+TsyH)wYR9?JToS6>g^bn669G8d(dVG`e;N!{tN=o5ScD3Y%P$*3pbYLvWf2}a?Hi+SGQJ|rew-$$)y<=$+E#dn&7_5hp6a%%i{O&3mq`;jfKy(K*e)i62$R3*5jm?lWB%<f?!;%@nOdB6~YIhXlFPEL$xLgHpuq{;vUtqE2&aHAsZ50Q1F~p}v#e2D$%e+!UYY%Eq#}xdZcl#WmX^pvxdm&;DqOwgq6q=>MX`pQ#dMWqFNa2Zt^QgH_wmmEEF3gI%F%tK&ZEcyvh;bHJ@QSn+J<-70#or)2Ftw)feRO9iH80TwH9$squv}Q=k62hNf(sbL^-~MffZ*NQk&-Y|5;=5U>J?VfG1nT1v5WsUd4#)6vP$dv&pkQZ$-kf3rDF{p^j!-#QF5gVWMMf7BeUxZ8bxi0yFB|flNft7_RbAXmX0JHM7H*pZOm6`W3797g-pny$Egk!B?!(9L(u0IP*P`wmEjoDRY<piw@MVly;dGJ`ZK)>9*p67$jpU^eL@eFiT|r%!Ep}T+0ROPIY;$NT3-w42Z8c3=;k4*?=5Re<|D-*b54X(m`M%;TAB|r6TPiefVFCOYi6V;E*Y2*N)%<0TBI5-lhL0jkOQE&@U<cL)hAg(Yva(d^U@T+w@Qb&J$j#}5$a=&PRk8cj%jQx-`IVU9p#L`9=QHf5=q#YC52T&yHI<;<c^|ohG^)g=KS!nEojq}yoba~tU#OZJm%Q}BPrLg_hAFTj+a(Z2CuupmF}XrT8u@^5cDaMX!V`*Q?Lv%*y>wG$9A}YB#^Z{B*(6YS}rQaCAsr<PZww)3E_jl+)m6Q8g+Y<6)_?uSaqR23t6x%7JKg~|Dh2eGMzlM)&p;oM~+;~D>V@*|9<oOEe^Gm%yP+^oxW2oO#7P*_5h6Wr%8KVFQHl#6V5R{lCe^(|H5dZV((+wnioNDBMPjYDK0(MNviv%%desYLCQBVhRCZv7)Cpb=4Iqz)!_bcA)LUPPPTvN-$$`})oo}c4FgSvz41$E1`U9ZvN7MI7Pg{WbC|DFhI>hmgV)H>?XLq}Kzy^9U)2_J@a19&3@DOxdyL#oIq&whWNH?W@BnIlS}OK7st2OtPoIN06)SF5t|V)p&#WkwHf5t-naDjZ-GS~Ag|kj^74+2<rLsPy25?mU#tvKFaKiB~*QzRU!AQ$lVg1encm82~D(bVgwMrIx9k9x`RBU|{#pe@PF+5T%{$DA2|0SQ6{V7?f6&<z~V5TPoypl`Obrsg`^yo}9@sE3+)`pclJvKs2eB|}NJb7Y@<G@&o$qL@oc(5QMXy=knrNI$!aroGhz76RVo|lMfAt|YexTb{F36-v+a1m$k=*%R|ncgbF3_F``k_hp~hV}6b`zd%Zh8E?xgSCylkcNc4c&Rnyd`47Z$OQo+JL3#L*Hai%EXrPgC4e$zJN?)cYh^$Dx_2yKJm4n)Le`C!@qxowNg6Qo>Pd$lD4EwugQ{S!V{PT1urc!kU$4UWFCo6@YY2iyf*n-2N01SFdL-Bz`L7rJqtwATIt@f1D9#LXDys2SFKkl}F~Z2{8ETgeF}Kug>jD`hY9&s9mii2zPLSIg2^-!#=1mnw?_p`lXJrehCDBU}w@G3bgUD#!L;kHV3E9HTp{lWiNL3*v_^JMOC>}=47CWJe&bqZg^8UlHU+FGoPa+eG&_mUs5pJO|Kg=pMv|xw1_4!~O=G{~muqyZeIR(Z|3nItBfz;xOQ~RiyhH1fB_NubIvDh|b*dIqXFfz$8t~laMq_tVX3Fu`Yu!UaQ_%i7k6PcSa`h4l%D~bR;vx!DCg=aTBnE+^rovj4j3Sgt9c0VEfAK~pEQ)vLqEVb*|m_N5KB%uoZ=Fk&;)<>P5ItF`Cn_olF*UH?}5$kgi??~cd^a}<7e8M1fpbUAVjoE9`=NnZjXCGluWDFgBX%}&Qbli_I%r0yesGQ1AUC<c*-?J0Mmcf$n=7E$*naTTy3_*VU(Y{@cf}`pFieTA2Kct39wMt4ykX)dhR$#oM{c@;iU%GSe5U~t?{Q!5hy-Tfa9YL%EWt?(GFZ)}j$u{pCULF)oZ3iM@F_qsE<p&Qoa*w8_=z8SZ36zgFl(5qnJ5Mw!OEBOhedZh)1yY+vl|seX8FG-Y;2R2fhNG=In6w<MoqQnKX!3-YT~MBuLMA*QkX>A~`7TC$pQg8_3$n2!hA(JIo@{I{h-X4B@Lp+?AZ9`=6L>U04~1#@!6_l@SQ!<-{qc7rtVA-AztSHYl*w;rji%at!yb*!u2Z6h`Cc8)%YXgl5JxkslVc32N1$+bn@nu-s&NoCQ-VwmK8OlA2vKRT;sJuii;Iu149?(qX5mQ1lNQ*SS%Xp8*KyjxhO|cq<bsgq2DAks*nXXSExu+4+zVUiyghWUG(<t~($sOD9{S||2+If^<jwGRr)h%Vp5sAHV4;YbGJUP*!D&}dD&tR$q!s~(Ss{p+CO~^&o-r^G8kJHuE)`Jy%3Avv+;x2FTdOyZ@$w9I_kxdM+b0Wq%Z}D`qiO8XpDP$BoW~9<Tj=C5Vy3X<Tf2|^R_9nvaLDl!)CTKUC*#sGS{?RKt94@m({tTM=bMdpQL4Oo0RnjYNKiLoLxwNbG__+IGKT0aOc#zKDs5dpACn@Cj2Ntz<eU`^WyvXU^&&ssqEmt%7T+`6nRcE^k7zaL@~orQ%^nrBe2?a=nU~rSJQXKF^^p^BEGdgyX|`{e1_qpPB^lkA#wdw-Q(0hkgES6go^U8oB3)8I&%>T!2Yw!oFs0(j67o}JA%=<+?E9Q-Z%ghHV2VbStCt(V9KjfR5GAyFpbcVmw>LS7EzbH{+zz8zs!VB=l7%2Ar&9>bY3?jN;|Y>}7nd?IR=@GWTAOQ|{4rHHCf3}-DI5*Wz{ByQZY)cThBkuDZYpR~jD?J=iWS|xzmWFwNCAC^hiGN4&<Z|)0r<l*<B35ePwflEtnVm}t$Y^CW2`rjP|23--Ob!w%=L|g6Tjru)pY^l!8!j#+`T_W-q9y2ahG&}#54{B5=?(8Yr}NY7zQjXZk@Pha^)+W4q@<m!UE`tvws3}ACiD@+Xjd^QI=Z>7yD~Q02WvGf_TFD&|Q>QZHlRF0C+;-`1%k(YsBhG<4RPVFlLJ4Gvlpz-~f5v$%Z{fZiv#Zv$5E{5T`1%>iR<?hlf~_@vPDuq|~F#&%;jP=^N1zS@VaO;gVL;VYHVgJ)P37#A1K?Vo0x-9j(0YyG@ztF-ZxFiFmAvu|dR!nr4-+m7<w{UC}Fs{5uqoCVLyKt<%ljgcRc?JzPN$fT5YYM)#7KG1?OHEaoB*b9`a>yG)ApYI9HjGZ#_4)TbfW;WPEWZBAoIjIn2$xMOrkiC5rW@74_O-=7qB$2;}OpeE)V7UZ3*z|zL(AUPDPJ@kUO!|{c@iBa--U`$Sl9P35cWy&*uFP0$&@ldyOu5i)Cn$@9obY_-C=MX06l{SUtG%j>QuL)?f<pEs;602={G+w>U5!r^7_xT9@<_Fb9KzcF_ZeabU2SJTMAvl;2oI0)TLSRm1hOAUBxCnh9yf6GsI51HsJw!{TbipBVgbR$E_ffbv3SLwx8kE6AS2jVgWgX<}>mpwbSj0*MG5~-%nXn2prTfaEasw8_KR_JF?>%8}M9qDbp&AAT`Wpx?<=TrE3R`fAgpVhnrldlvSBPn1;9UWq!|U>kLrz5+{ODpo3Z-@XKv#lEwGU9+aRHiHvErX#IBEJ3x45Z6LD+sbc+dzAJ`JqU%o63!k_>oOLSaxF1}=w4YoG$4)LWtd(wtuiXQL!Lj)O@`C4faW!sd;B<Hm;5hk<E~9xB`E4L79|eFN|03Z2_lT<w$HPM0cxZ4R|#^m2l^`z%~t^ZjBJJ~@TU<vsk34J#i70E2m1%+~_kPP~#G?m$t$<}KBDoy=5%1r^A4aqN<;)vo-9*-V;c-7jM`7$d?1X96`RpJ(`z8D@TQ8#n7Nx_!(q+m60L3vrHL_nT#io*o9+VM<Wv0RCqPdflK!puP~NLH~jRam^1$=SWpaSby=dlr(O9F~hl$yYl!P_1gWp)Vldp@8|#fXuim7ERr>($8hc?F-^0i>z^H^S{Y#WgC2ryaSZTcWH;O#NlTCJ%_lL<Jpj@PAsvv<0rQ>Unn29}y7DWG*+MK-e@mGxQs_kFpDi3(l$%l-a$sg?Fm@9_2iXNIo>lfNM&iRpa*E8~YdH45^$p`5?$+8j>SK%(M?SgUe;>DXS^?|6RMj7Q*S8kad+RZ1T5ph3k2Hl~oNCUT(=+&{)ySRGR3~|dQY8Q3G%gCN%!1Cm(r%m%vD0hrD#&^qP8a-a4!Tm(KE>aR!JhAzj}R1#*AQ`~DWrLz*(aTHsr44d7wQ6_mM|rnuhPS&h2L>L8@wPwV+k5b5s-PiI}Ys(|6+Z!;MTctZ=9Mb{ep(Fg&!*<aj&R5HRpz%qxx8Iiw_nPJt5Rkta9K_w5p|JsV{VYuxWhwiIL170;ymkE5~FFxptK!d-Clpu1GD^m@(B<k0b_Bek?{v;Z^k1br{<tD+z=R)`p#j_cn$!r&Wk@p|>w4f1Tp7Qq#_2;9l7y&U~Y9yDT6ng}X&|;@ejL=ChZH$l+@&j9{SFquYfRv^Mb|K<Q{DMD&<Byag;ksbnN$K;(`Nk_(<khu)Lqvmt~%fFqjxo6O?Hf8i$+n&GYhhga{6C0^({-#8$`sB)NfGD0#fOwty12xfHP>$EF;Gg_&=dLQ1N(NFyEg4E{5EZ*#kJhZQ@NtklTjWSCGt9*3hIN6_6-<dJSEQD(16iIc1Wbyv*+YTJ0p1<sgh)yz?f*y1hWUiIPGMJ$Lp_2RBtHlRCsW>&=NVSqtcnnWLHJmz&=naqtx?6meIL`*5;}+pCSeA>sh#&QdJ9^F5GRV>zif-y9-!#5e{N5d{>5Fz2dD~K6!GHEc_z;*+cK$Vf^sp?r<#;Pv5{Ywok&a(1#kVy+ow<x~s#yN~vXElpm)HIi(kLbXM)w)*HAZqR!c(%RefJfUsO3NC9V^MJuf?iUI*<dTmxP-f&_Y!7V8xcYo{J+_0tM(S1Lxs!(TE!mXBNv3(YZe8HB*yv?sA$d8?5OMi4_^Ic9wXmLu@r^9SY4e6i#L{1*Qy#J9?OuMehR|Xn{AVk1)1lO3lqT3a}1pO>w!hOiESN^?@N6rHM)Zl3tZpayhoA7jjBBrmW?JxuFn28=5Q1ZOSrETq9Q_6I%G|RnGkMRnC6ZmgSRG<F6q1oVB8ypSy>^UN}z?v?lu2zTD}2khuR*Ll}{w7l^)Cm&lDMt_mnVh39RJ;?8?}sMWE>E3y<JOFo68x?%wxvt}LQX5v2=zBFqm1jlpFnT6z8QYq7W_-+U*dRI?QRi}1d_Enb|op7j(Et7lc!%|}+S`br(kF2GDb1lnO_E0M7(nyyuFguqm^E<)qRM9ACA+R;_`P{JGW#i-Ot4NXCB(EyrT2HGFUKjp%Ap__Jv9LbfDT+P~$?R5dqFI4>BkU`V^vLAAsfe-Fl>fPHPlXvhy$2w+S<#~|@JIPB4D3ls7`F~1EpP*V>_I8YS3HS@rh(t>KJB#<zW;=im0og|^1+Nn<o)_N1~TM(?^;z!Fg#~p2t<vLfeaWC8x|M_Ef_y%=r(aI!3SV6IO?A?h8m$?Rsqi$3tadFi^N=c$d6@<PZb{pmnmcz2R)4HU+#Zk)0VFqA&vynF+Yc_7}(sn<x-bYb^&InXFLObsURDHT8tKWUch{*MC0F3h9$j8^(BrMQt9kduS+znM(<88i@(QC=kGd+yWvfJvliGeSQWVn8O;{Xiw&1WHyysVJh|0PAG~zNfz7t$47-XyHJUF4#c9vi20YCeZ);)xOwvgoSs1VA?Wr4*RO-i1CS2WNy9cbrRTX~^KodUh|FyJ$-PqnyiIJdd{_T#irH?AJb9yzx?+b^}&o37Mf}c%kk@+V}9yhBGcK5j1>EKms8o@sAr?H_&e?ligmmw7sT8b;+{ci(&Y$LpGtAlnC(HU()M>0L5Fi#GTiw1~clwt_d*(>IsLD?a=2o<>EF!>BBCKU0-HY?$95T+qYtE<pH(cLKvG3x#$fVU<A3xq2ZGdy70SE~U496?~R133G@g-jeb1!C=~q?%Y~yXZf;4rNd>6Z;04IX#?U;RJ+CI%Cjc%szD{SxIuNR}Xt=*q^F@0UcS<O`!|Ia_<?L&oH>*S-B8M4NP?>J$baKD$rarRtNy*ic@+@Zj`G%Exjxp#5gz3Y#a+#DJwGC-erCME}ShMSD29~w{Dn;eX>B9hAW!zgHPDgAt2G2R-mIWGcfb*E+W#QmFoSdw+tTWJf=EqMsGBnnbHmr413Ffb%l5%J7urm=s{hc@X{xxZ^zO0>h!(t)}>7Q6>Z!3bD^MfR^57|PXW6?H`ZM4aC*7(a0k6xee_!R(RQK#8V3Zd19o!+p9(0tT>;|2aZKoJ1&mzim^*J6p!BNYbNZ)m<8zF*m|GGJzZ>UTZpU>AEZ$BuGiW?qX>RR&di@bT)jLKb+W7>jtXjH&UGCF{*~^iW(ibK#1Y9|7cM6j|rIKUQ!d%u81MsgPlF#^1bq~EREHp}eGSn}-EJWH&TgFFaq!w!MKjU!L_sk75hZsMF5vNu{Z)nt4o?#FdQI>bvSU=9X1&PVo%bowDH;N*95^@0m",509107),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",20421},{"Region",55303},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88441},{"Mix",23637},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49468},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",108891},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",42831},{"Arms",91789},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
makarov={title="ПМ",damage=28,rate=.17,mag=8,reserve=56,reload=1.6,spread=.013,range=230,speed=1130,zero=90,kick=.020,price=900},
m1911={title="Colt M1911",damage=46,rate=.2,mag=7,reserve=49,reload=1.7,spread=.012,range=260,speed=900,zero=90,kick=.030,price=2200},
snub={title="Colt Python .357",damage=82,rate=.42,mag=6,reserve=24,reload=2.45,spread=.010,range=340,speed=1580,zero=90,kick=.052,price=4200},
taser={title="Taser X26",taser=true,damage=0,rate=1.6,mag=1,reserve=20,reload=1.9,spread=.002,range=38,kick=.01,price=1200},
smg={title="H&K MP5",damage=22,rate=.062,mag=30,reserve=120,reload=2.1,spread=.013,auto=true,range=430,speed=1440,zero=120,kick=.007,price=4500,black=true},
thompson={title="Thompson M1A1",damage=27,rate=.07,mag=30,reserve=120,reload=2.6,spread=.016,auto=true,range=380,speed=1010,zero=120,kick=.012,price=7900,black=true},
shotgun={title="Remington 870",damage=13,rate=.85,mag=7,reserve=35,reload=.55,shells=true,pellets=9,spread=.055,range=165,speed=1450,kick=.05,price=4800},
saiga={title="Сайга-12",damage=12,rate=.28,mag=5,reserve=40,reload=2.5,pellets=9,spread=.06,range=155,speed=1450,kick=.045,price=8000},
rifle={title="M4A1",damage=33,rate=.066,mag=30,reserve=120,reload=2.3,spread=.0048,auto=true,range=1500,speed=3240,zero=360,kick=.010,price=11500,black=true},
ak={title="АК-74",damage=37,rate=.078,mag=30,reserve=120,reload=2.6,spread=.0066,auto=true,range=1400,speed=3240,zero=360,kick=.0135,price=12500,black=true},
tigr={title="СВД",damage=78,rate=.42,mag=10,reserve=40,reload=2.8,spread=.0016,range=2600,speed=2990,zero=900,kick=.034,price=16000,hip=.035},
polar={title="AWM",damage=165,rate=1.25,mag=5,reserve=25,reload=2.6,spread=.0008,range=3400,speed=3290,zero=1500,kick=.048,price=24000,hip=.045},
belt={title="ПКМ",damage=44,rate=.076,mag=100,reserve=200,reload=6.9,spread=.0095,auto=true,range=1900,speed=2970,zero=360,kick=.017,price=26000,black=true},
grenade={title="Граната Ф-1",damage=125,rate=.9,mag=1,reserve=3,reload=1.05,spread=.02,range=150,kick=.006,price=800,arc=68,radius=15,drop=71,black=true},
six={title="Milkor MGL",damage=115,rate=.5,mag=6,reserve=12,reload=5.8,spread=.012,range=700,kick=.044,price=39000,arc=230,radius=13,drop=36,zero=100,black=true},
rocket={title="РПГ-7",damage=260,rate=1,mag=1,reserve=3,reload=4.2,spread=.007,range=1700,kick=.075,price=31000,arc=430,radius=20,drop=12,zero=150,black=true},
ar15={title="AR-15",damage=33,rate=.13,mag=20,reserve=80,reload=2.2,spread=.0048,range=1500,speed=3240,zero=360,kick=.012,price=7500},
uzi={title="Micro Uzi",damage=18,rate=.052,mag=32,reserve=128,reload=1.8,spread=.02,auto=true,range=320,speed=1250,zero=90,kick=.009,price=3200,black=true},
obrez={title="Обрез",damage=14,rate=.3,mag=2,reserve=30,reload=1.9,pellets=11,spread=.095,range=95,speed=1350,kick=.075,price=2400,black=true},
molotov={title="Коктейль Молотова",damage=30,rate=.9,mag=1,reserve=4,reload=1,spread=.02,range=140,kick=.006,price=350,arc=60,radius=9.5,drop=71,fire=8,black=true},
baton={title="Дубинка",asset="gun_baton",melee=true,damage=40,rate=.55,range=7.5,price=300},
chainsaw={title="Бензопила",asset="gun_chainsaw",melee=true,damage=20,rate=.12,auto=true,range=7,price=4000},
}
local ORDER={"pistol","makarov","m1911","snub","taser","uzi","smg","thompson","shotgun","saiga","obrez","ar15","rifle","ak","tigr","polar","belt","molotov","grenade","six","rocket","baton","chainsaw"}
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
A.limits={molotov=12,grenade=12,rocket=8,six=24,belt=400}
A.cost={molotov=60,obrez=8,grenade=110,rocket=430,six=185,tigr=18,polar=20,snub=8,shotgun=6,saiga=7,belt=3}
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
if type(f)~="table"then f={on=k=="tigr"and{opt="pso"}or k=="ar15"and{fur="fsan"}or{},own=k=="tigr"and{pso=true}or k=="ar15"and{fsan=true}or{}}all[k]=f end
if type(f.on)~="table"then f.on={}end if type(f.own)~="table"then f.own={}end
return f
end
function A.tune(pr,k)
local w=table.clone(WEAPONS[k])
if w.melee then return w end
Guns.tune(w,k,Guns.clean(k,A.fitOf(pr,k).on))
w.heat=({uzi=.032,ar15=.03,ak=.047,belt=.032,saiga=.1,smg=.041,thompson=.042,rifle=.046})[k]or .05 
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
if not pr.readOnly and not owner then
pr.life=type(pr.life)=="table"and pr.life or{}
if pr.life.help==nil then local n=0 for _ in pairs(pr.owned)do n+=1 end pr.life.help=n<=2 and pr.cash<20000 and Atelier.FIRST or 0 end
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
Atelier.HELP={taxi=true,parcel=true,race=true,fence=true,robbery=true,jump=true,radar=true,drift=true,fishing=true,cash_truck=true}
Atelier.FIRST=15000
function Economy.get(p)return profile[p]and profile[p].cash or 0 end
function Economy.add(p,amount,reason)
local pr=profile[p]
if not pr or type(amount)~="number"or amount~=amount or pr.auctionTxn and amount<0 then return false end
local left=amount>0 and Atelier.HELP[reason]and type(pr.life)=="table"and tonumber(pr.life.help)or 0
if left>0 then
local more=math.min(math.floor(amount),left)pr.life.help=left-more amount+=more
if p.Parent then FIRE(Atelier.foot,p,"note","НОВИЧОК: ОПЛАТА ВДВОЕ, +$"..more..(pr.life.help>0 and "  •  ОСТАЛОСЬ $"..pr.life.help or "  •  ДАЛЬШЕ САМИ"))end
end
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
local footRemote=Instance.new("RemoteEvent")footRemote.Name="Foot"footRemote.Parent=store Atelier.foot=footRemote
local armsRemote=Instance.new("RemoteEvent")armsRemote.Name="ArmsNet"armsRemote.Parent=store
local shotEvent=Instance.new("BindableEvent")shotEvent.Name="NYD_Shot"shotEvent.Parent=SS
local function toCar(p)
Atelier.showcaseParking[p]=nil Atelier.showcaseIndex[p]=nil
p:SetAttribute("OnFoot",false)
local root,h=rootOf(p)
if h then pcall(function()h:UnequipTools()end)end
if root then root.Anchored=true root.CFrame=CFrame.new(0,-121,0)end
end
function Atelier.seize(p) 
local pr,gone=profile[p],{}
if not pr then return gone end
for _,k in ipairs(ORDER)do if WEAPONS[k].black and not WEAPONS[k].pass and(pr.owned[k]or pr.found and pr.found[k])then
gone[#gone+1]=WEAPONS[k].title pr.owned[k]=nil pr.ammo[k]=nil if pr.found then pr.found[k]=nil end
end end
if#gone>0 then pr.rev=(pr.rev or 0)+1 dirty[p]=true publish(p)end
return gone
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
FIRE(footRemote,p,"busted",kind,fine,who,Atelier.seize(p))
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
t:SetAttribute("Long",not({makarov=1,taser=1,pistol=1,m1911=1,snub=1,uzi=1,molotov=1,grenade=1})[k])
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
h.Died:Connect(function()
if not p:GetAttribute("OnFoot")then return end
local t=character:FindFirstChildWhichIsA("Tool")local k=t and t:GetAttribute("Kind")local r=character:FindFirstChild("HumanoidRootPart")
if r and k and k~="pistol"and WEAPONS[k]and not WEAPONS[k].melee and not WEAPONS[k].pass and Atelier.guards and not p:GetAttribute("Ride")then pcall(Atelier.guards.drop,k,r.Position)end
bust(p,"wasted")
end)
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
if Atelier.ride then p=Atelier.ride.driver(p)or p end 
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
if not p:GetAttribute("OnFoot")or not root or not car or p:GetAttribute("NoCar")or p:GetAttribute("Ride")then return end
if(root.Position-car).Magnitude>22 then return end
toCar(p)
elseif op=="seen"then Wanted.seen(p)
elseif op=="repair"and not p:GetAttribute("OnFoot")then p:SetAttribute("CarHealth",100)
elseif op=="hijack"and typeof(arg)=="Vector3"then
if type(car0)=="number"and Atelier.motors and Atelier.motors[car0]and Atelier.motors[car0].auctionOnly then return end
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or not p:GetAttribute("OnFoot")or p:GetAttribute("Ride")or not root or not((root.Position-arg).Magnitude<=20)then return end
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
task.spawn(function()Atelier.ride=require(store:WaitForChild("Ride")).server({store=store,players=Players,rootOf=rootOf,carAt=carAt,carBearing=carBearing,Motors=require(store:WaitForChild("Motors")),stars=stars,setStars=setStars,
index=function(p)return Atelier.showcaseIndex[p]end,
spot=function(p,at,yaw,seat)
local ray=RaycastParams.new()ray.FilterDescendantsInstances={p.Character}ray.RespectCanCollide=true
local function probe(pos)
local ground=workspace:Raycast(pos+Vector3.new(0,3,0),Vector3.new(0,-8,0),ray)
if ground and ground.Normal.Y>.7 and math.abs(ground.Position.Y-at.Y)<2.5 then return ground.Position.Y end
end
local frame=CFrame.new(at)*CFrame.Angles(0,-yaw,0)
for _,x in ipairs(seat==2 and{-6.8,6.8,-9.5}or{6.8,-6.8,9.5})do local pos=frame*Vector3.new(x,0,seat and seat>1 and 2.5 or 0)local y=probe(pos)if y then return CFrame.new(pos.X,y+3.45,pos.Z)*frame.Rotation end end
end})end)
Atelier.air,Atelier.calm,Atelier.serial,Atelier.shots={},setmetatable({},{__mode="k"}),0,setmetatable({},{__mode="k"})
function Atelier.blow(v,by,kind) 
if(Atelier.calm[v]or 0)>os.clock()or not carAt[v]then return false end
Atelier.calm[v]=os.clock()+16
v:SetAttribute("CarHealth",0)v:SetAttribute("NYDOwnDriving",nil)
FIREALL(armsRemote,"carboom",v.UserId,carAt[v],carBearing[v]or 0)
if Atelier.ride then 
for _,q in pairs(table.clone(Atelier.ride.with[v]or{}))do Atelier.ride.leave(q,"blown")local _,h=rootOf(q)if h then R.damagePlayer(q,h,65)end end
end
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
function Atelier.blaze(p,pos,w,params)
task.spawn(function()
for i=1,w.fire*2 do
if not p.Parent then return end
local seen={}
for _,b in ipairs(workspace:GetPartBoundsInRadius(pos,w.radius))do
local m=b:FindFirstAncestorOfClass("Model")local h=m and m:FindFirstChildOfClass("Humanoid")local r=h and m:FindFirstChild("HumanoidRootPart")
if r and h.Health>0 and not seen[m]and math.abs(r.Position.Y-pos.Y)<7 then
seen[m]=true
local who=Players:GetPlayerFromCharacter(m)local d=Vector3.new(r.Position.X-pos.X,0,r.Position.Z-pos.Z)
local block=workspace:Raycast(pos+Vector3.new(0,2,0),r.Position-pos-Vector3.new(0,2,0),params)
if d.Magnitude<=w.radius*.85 and(who==p or not block or block.Instance:IsDescendantOf(m))then
if who==p then R.damagePlayer(p,h,5,pos)
elseif not who then
m:SetAttribute("LastHit",d.Magnitude>.1 and d.Unit*.4 or Vector3.new(0,0,.4))
h:TakeDamage(i==1 and w.damage or 11)if i==1 or h.Health<=0 then FIRE(armsRemote,p,"mark",h.Health<=0 and 3 or 1)end
if h.Health<=0 then Wanted.fallen(p,m)end
end
end
end
end
for _,v in ipairs(Players:GetPlayers())do if not parked(v)and(carAt[v]-pos).Magnitude<w.radius+2 then Atelier.hurtCar(v,3.2,p)end end
task.wait(.5)
end
end)
end
function Atelier.detonate(f,pos)
if f.done then return end
if f.force then f.done=true Force.detonate(f,pos)return end
f.done=true Atelier.air[f.id]=nil
local p,w=f.p,f.w
if not p.Parent then return end
FIREALL(armsRemote,"blast",p.UserId,pos,w.radius,f.id,f.k)
if w.fire then Atelier.blaze(p,pos,w,f.params)return end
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
local f={id=Atelier.serial,p=p,k=k,w=w,origin=origin,v=dir*w.arc+Vector3.new(0,(k=="grenade"or k=="molotov")and 20 or w.drop*(w.zero or 0)/w.arc/2,0),params=params,t0=os.clock()}
Atelier.air[f.id]=f
FIREALL(armsRemote,"fly",p.UserId,f.id,k,origin,f.v,w.drop)
Wanted.add(p,k=="molotov"and .7 or 1,"rocket")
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
for k,w in pairs(WEAPONS)do if not w.melee and not w.pass then require(store:WaitForChild("Guards")).TITLE[k]=w.title end end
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
if op=="copcar"then 
Atelier.copcar=Atelier.copcar or setmetatable({},{__mode="k"})
if os.clock()-(Atelier.copcar[p]or -9)>.7 then Atelier.copcar[p]=os.clock()Wanted.add(p,1,"police_car")end
return
end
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
local host=Atelier.ride and Atelier.ride.driver(p)or nil 
local reach=10 if host then reach=26+math.min(150,(root.AssemblyLinearVelocity.Magnitude)*.6)end
if not((origin-root.Position).Magnitude<=reach and direction.Magnitude>=.5 and direction.Magnitude<2)then return end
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
local eye=host and origin or root.Position+Vector3.new(0,1.45,0)
local occluded=not host and workspace:Raycast(eye,origin-eye,params)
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
spec.spread=Atelier.shoot.cone(spec.spread,spec.pellets,ads==true,host and 7 or Vector3.new(vel.X,0,vel.Z).Magnitude,p:GetAttribute("Crouch")==true,bloom,spec.hip,spec.sharp,spec.rest,spec.hipk)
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
local dark=A.heist and A.heist.at if dark and(r.Position-dark).Magnitude<=26 then return "black",h end 
end
local function pack(pr,k,w,full)
local r=A.rounds(pr,k,w)
local n=math.min(math.max(0,w.limit-r.stock),full and w.limit or w.pack)
return n,n*w.cost
end
local function owns(pr,k)return k=="pistol"or pr.owned[k]==true end
local function sells(mode,k)return(mode=="black")==(WEAPONS[k].black==true)and not WEAPONS[k].pass end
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
for _,a in ipairs(mode=="black"and{}or aid)do
table.insert(out.items,{id=a.id,title=a.title,price=a.price,group="Снаряжение",supply=true,armor=a.armor})
end
for _,k in ipairs(ORDER)do
if not sells(mode,k)then continue end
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
for _,a in ipairs(mode=="black"and{}or aid)do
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
if(op=="pack"or op=="fill")and WEAPONS[k]and not WEAPONS[k].melee and owns(pr,k)and sells(mode,k)then
local w=A.tune(pr,k)local n,cost=pack(pr,k,w,op=="fill")
if n<1 then return "full"end
if not Economy.spend(p,cost,id)then return "cash"end
local r=A.rounds(pr,k,w)r.stock+=n
local t=toolFor(p,k)if t then A.sync(t,r)end
return true
end
local kind,slot,part=id:match("^fit_(%w+)_(%w+)_(%w+)$")
if kind then 
if not WEAPONS[kind]or WEAPONS[kind].melee or not sells(mode,kind)then return "error"end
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
elseif WEAPONS[id]and sells(mode,id)then
if not owns(pr,id)and not buy(p,pr,id)then return "cash"end
giveWeapon(p,id)return true
end
return "error"
end
end
require(store:WaitForChild("Airport")).server(R)
Atelier.copter=require(store:WaitForChild("Copter")).server({R=R,store=store,profile=profile,dirty=dirty,Economy=Economy,saveWallet=saveWallet,rootOf=rootOf,stars=stars,bust=bust,
down=function(p,id)if Atelier.estate then Atelier.estate.fromRoof(p,id)end end})

HOOK({copter=Atelier.copter,liberty=Atelier.liberty,convoy=Atelier.convoy,heist=Atelier.heist,guards=Atelier.guards,pick=Atelier.pick,force=Force,giveWeapon=giveWeapon,profile=profile,WEAPONS=WEAPONS,loadWallet=loadWallet,saveWallet=saveWallet,dirty=dirty,job=game.JobId,career=Atelier.career,auction=Atelier.auction,economy=Economy,boutique=Boutique,estate=Atelier.estate,atelier=Atelier})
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
local PlayersMock=proxy(Players,{LocalPlayer=me,GetPlayers=function()if PART and PART.ride84 then return allTestPlayers()end return guestTestPlayers end,GetPlayerByUserId=function(_,id)
if not PART or PART.showcase64 or PART.ride84 then for _,p in ipairs(guestTestPlayers)do if p.UserId==id and p.Parent then return p end end end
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
versionTag.Text="NYD R85"versionTag.Parent=hud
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
if street.ride then G.ride.leave()
elseif street.on then footRemote:FireServer("enter")
elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then footRemote:FireServer("exit")end
end
exitButton.Activated:Connect(footAction)
street.dropButton=polish(chip("ВЫСАДИТЬ",-180,0,150,46,Color3.fromRGB(24,30,40)))street.dropButton.AnchorPoint=Vector2.new(1,0)
street.dropButton.Activated:Connect(function()if G.ride then G.ride.drop()end end)
input.InputBegan:Connect(function(io,processed)
if processed or not ready or street.menu or player:GetAttribute("InStore")or player:GetAttribute("InApartment")then return end
if io.KeyCode==Enum.KeyCode.H or io.KeyCode==Enum.KeyCode.DPadDown then footAction()end
end)
if footRemote then
footRemote.OnClientEvent:Connect(function(op,kind,fine,turn,gone)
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
local text=kind=="blown"and G.blownText(turn)or(kind=="wasted"and "ВЫ ПОГИБЛИ"or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..tostring(fine or 0)
local lost=type(gone)=="table"and#gone>0 and "ЗАПРЕЩЁННОЕ ОРУЖИЕ ИЗЪЯТО: "..(#gone>3 and#gone.." ШТ."or table.concat(gone,", "))or nil
if lost then task.delay(4.4,function()ui:message(lost,5,now)end)end
if G.estate then G.estate.veil(true,lost and text.."\n"..lost or text)task.delay(9,function()G.estate.veil(false)end)
else G.homeCar()spawn()launch(false)end
ui:message(text,4,now)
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
street.block=function()return chase.block end
do local ok,res=pcall(function()return module("Ride").client({G=G,player=player,street=street,flow=flow,store=root,parent=scene,character=character,Motors=Motors,arms=arms,chase=chase,Chase=module("Chase"),sound=sound,
car=function()return v,rig end,index=function()return index end,
say=function(a,b)arms.say(a,b,3.6)if not street.on then ui:message(a,3.6,now)end end,
ask=function(uid,name,done)G.askRide(uid,name,done)end,
fade=function()if G.estate then G.estate.veil(true)task.delay(.35,function()G.estate.veil(false)end)end end,
landed=function()task.spawn(function()task.wait(.3)footRemote:FireServer("landed")end)end})
end)if ok then G.ride=res else warn("[NYD] ride: "..tostring(res))end end
function G.askRide(uid,name,done)
local gui=player:WaitForChild("PlayerGui")local old=gui:FindFirstChild("NYDRideAsk")if old then old:Destroy()end
local s=Instance.new("ScreenGui")s.Name="NYDRideAsk"s.ResetOnSpawn=false s.DisplayOrder=57 s.IgnoreGuiInset=true s.Parent=gui
local vp=camera.ViewportSize local k=math.clamp(math.min(vp.X/900,vp.Y/520),.62,1.2)if vp.X<vp.Y then k=math.clamp(vp.X/460,.62,1.2)end
local function round(o,r)local c=Instance.new("UICorner")c.CornerRadius=UDim.new(0,r*k)c.Parent=o end
local f=Instance.new("Frame")f.AnchorPoint=Vector2.new(.5,0)f.Position=UDim2.new(.5,0,0,(vp.X<vp.Y and 210 or 108)*k)f.Size=UDim2.fromOffset(420*k,122*k)f.BackgroundColor3=Color3.fromRGB(12,17,24)f.BackgroundTransparency=.06 f.BorderSizePixel=0 f.Parent=s round(f,16)
local function text(y,h,msg,size,color,font)local t=Instance.new("TextLabel")t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(16*k,y*k)t.Size=UDim2.fromOffset(388*k,h*k)t.Font=font t.TextSize=size*k t.TextColor3=color t.Text=msg t.TextXAlignment=Enum.TextXAlignment.Center t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=f end
text(10,24,name.." хочет сесть к вам",19,Color3.fromRGB(244,248,252),Enum.Font.GothamBlack)text(35,18,"Он сможет стрелять из окна",14,Color3.fromRGB(157,176,194),Enum.Font.GothamMedium)
local function button(x,w,msg,bg,fg,yes)local b=Instance.new("TextButton")b.Position=UDim2.fromOffset(x*k,64*k)b.Size=UDim2.fromOffset(w*k,46*k)b.BackgroundColor3=bg b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=17*k b.TextColor3=fg b.Text=msg b.Name=yes and "Yes"or "No"b.Selectable=false b.Parent=f round(b,12)
b.Activated:Connect(function()if s.Parent then s:Destroy()done(yes)end end)end
button(12,240,"ПУСТИТЬ",Color3.fromRGB(255,176,58),Color3.fromRGB(20,24,31),true)button(260,148,"НЕТ",Color3.fromRGB(43,54,69),Color3.fromRGB(244,248,252),false)
task.delay(26,function()if s.Parent then s:Destroy()end end)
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
if shopRemote then Guns.bench({black=function()if G.life and G.life.black then G.life.black()end end,G=G,player=player,run=run,input=input,street=street,shop=shopRemote,Shoot=module("Arms"),camera=function()return camera end,view=function()return camera.ViewportSize end,chime=function()if not mix.muted then mix:chime()end end})end 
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
if(data.mode=="arms"or data.mode=="black")and G.bench then G.bench.open(data)return end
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
exitButton.Visible=outside and(street.ride~=nil or(hrpRun.Position-Vector3.new(v.x,v.y,v.z)).Magnitude<=16)
for _,a in ipairs(street.ride and{}or flow.cars)do
if a.obj and not(a.hidden and flow.time<a.hidden)and(a.x-hrpRun.Position.X)^2+(a.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,a.x,a.z,a.yaw,a.velocity,a.y)end
end
for _,cop in ipairs(street.cops)do
if not cop.dead and(cop.v.x-hrpRun.Position.X)^2+(cop.v.z-hrpRun.Position.Z)^2<14^2 then runOver(hrpRun,cop.v.x,cop.v.z,cop.v.yaw,cop.v.speed,cop.v.y)end
end
end
end
street.dropButton.Visible=not onFoot and not garage and not visiting and G.ride~=nil and G.ride.mates()>0 and math.abs(v.speed)<4
if street.dropButton.Visible then street.dropButton.Position=UDim2.new(exitButton.Position.X.Scale,exitButton.Position.X.Offset-exitButton.Size.X.Offset-8,0,exitButton.Position.Y.Offset)street.dropButton.Size=exitButton.Size street.dropButton.TextSize=exitButton.TextSize end
exitButton.Text=onFoot and not street.ride and(touch and "В МАШИНУ"or "В МАШИНУ   H")or(touch and "ВЫЙТИ"or "ВЫЙТИ   H")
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
if outside and not street.ride then if now>(street.doorAt or 0)then street.doorAt=now+.2 street.copDoors(tx,tz)if G.ride then local _,r=character()G.ride.doors(r and r.Position)end end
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
if G.ride and not G.rideDone then G.safe("ride",G.ride.tick,math.min(delta,.1))end G.rideDone=false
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
local s_,v_ if street.ride then s_,v_=G.ride.engine(math.min(delta,.1),v)end
pcall(mix.tick,mix,s_ or spec,v_ or v,delta,cameraMode==3 and not s_,s_==nil)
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
run:BindToRenderStep("NYDRide",Enum.RenderPriority.Camera.Value-1,function(dt)if G.ride and street.ride then G.rideDone=true G.safe("ride",G.ride.tick,math.min(dt,.1))end end)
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
local function grad(g)if not g then return nil end local k={}for _,p in ipairs(g.Transparency.Keypoints)do k[#k+1]={math.floor(p.Time*1000)/1000,p.Value}end local q,any={},false for _,p in ipairs(g.Color.Keypoints)do q[#q+1]={math.floor(p.Time*1000)/1000,hx(p.Value)}any=any or hx(p.Value)~="ffffff"end return{g.Rotation,k,any and q or nil}end
local function node(c,dy)local n={}local p,s=c.Position,c.Size local cr,st,sc=c:FindFirstChildOfClass("UICorner"),c:FindFirstChildOfClass("UIStroke"),c:FindFirstChildOfClass("UIScale")
n.p={p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset-(dy or 0)}n.s={s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset}n.a={c.AnchorPoint.X,c.AnchorPoint.Y}n.r=c.Rotation n.b=hx(c.BackgroundColor3)n.t=c.BackgroundTransparency n.z=c.ZIndex n.k=sc and sc.Scale or 1
if cr then n.c={cr.CornerRadius.Scale,cr.CornerRadius.Offset}end if st then if not(st.ApplyStrokeMode==Enum.ApplyStrokeMode.Contextual and(c:IsA("TextLabel")or c:IsA("TextButton")))then n.e={hx(st.Color),st.Thickness,st.Transparency,grad(st:FindFirstChildOfClass("UIGradient"))}end end n.g=grad(c:FindFirstChildOfClass("UIGradient"))if c.ClipsDescendants then n.q=1 end
if c:IsA("ImageLabel")and c.ImageTransparency<.98 then local ro,rs_=c.ImageRectOffset,c.ImageRectSize n.m={(c.Image:gsub("%D","")),ro.X,ro.Y,rs_.X,rs_.Y,hx(c.ImageColor3),c.ImageTransparency}end
if c:IsA("ViewportFrame")then n.v=1 n.t=1 local z,y=0,0 for _,q in ipairs(c:GetChildren())do if q:IsA("BasePart")then z=math.max(z,q.Size.Magnitude)end end end
if(c:IsA("TextLabel")or c:IsA("TextButton"))and c.Text~=""then n.x={c.Text,c.TextScaled and 0 or c.TextSize,hx(c.TextColor3),c.TextTransparency,c.TextXAlignment.Name,c.TextYAlignment.Name}end
local ch_={}for _,q in ipairs(c:GetChildren())do if q:IsA("GuiObject")and q.Visible then ch_[#ch_+1]=node(q,c:IsA("ScrollingFrame")and c.CanvasPosition.Y or 0)end end if#ch_>0 then n.h=ch_ end return n end
local function shot(name,only_)for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled and(not only_ or g.Name=="NYDPhone")then local l={}for _,q in ipairs(g:GetChildren())do if q:IsA("GuiObject")and q.Visible then l[#l+1]=node(q)end end if#l>0 then local js=HS:JSONEncode({o=g.DisplayOrder,l=l,i=g.IgnoreGuiInset and 0 or 58})pics[#pics+1]="LOG GUI|"..name.."|"..g.Name.."|"..js end end end report("picture",name)task.wait(.1)end
return shot,pics end
guard("save",function()
local d=dataStore("NYD_Wallet_1")local k="u"..me.UserId
wait_(1)report("save on arrival",d["GetAsync"](d,k)~=nil and(d:GetAsync(k).fresh and "new player"or "written"),"lock",d:GetAsync(k).lock~=nil)
local pr=H.profile[me]pr.cash=777777 pr.owned.braunhof=true H.dirty[me]=true H.saveWallet(me)
report("saved cash",d:GetAsync(k).cash,"locked",d:GetAsync(k).lock~=nil)
local other={cash=5000,owned={"kanzo"},life={},lock={id="another",t=os.time()}}d:SetAsync(k,other)
H.dirty[me]=true pr.cash=999 H.saveWallet(me)report("no writing over another server's save",d:GetAsync(k).cash==5000,"wallet is temporary",me:GetAttribute("WalletTemporary"))
local done=false H.profile[me]=nil task.spawn(function()H.loadWallet(me)done=true end)
task.wait(2)report("waits while the other server holds it",not done)
d:SetAsync(k,{cash=6400,owned={"kanzo","miravo"},life={home="studio"}})local t=os.clock()while not done and os.clock()-t<20 do task.wait(.2)end
report("then loads its last word",done,H.profile[me]and H.profile[me].cash,H.profile[me]and H.profile[me].owned.miravo,"temporary",me:GetAttribute("WalletTemporary"))
H.saveWallet(me,true)report("lock given back on leaving",d:GetAsync(k).lock==nil,"cash",d:GetAsync(k).cash)
d:SetAsync(k,{cash=6400,owned={},lock={id="dead",t=os.time()-400}})done=false H.profile[me]=nil t=os.clock()H.loadWallet(me)report("a crashed server's lock is ignored after",string.format("%.1f s",os.clock()-t))
d:SetAsync(k,{cash=1000,owned={"kanzo","ak","prism","tube","mod_ak_scope","mod_saiga_heavy"},gear={akoptic="mod_ak_scope"},life={guns={ak={on={muz="pbs",opt="nonsense"},own={pbs=true}}}}})H.profile[me]=nil H.loadWallet(me)do local q=H.profile[me]report("old weapons and parts paid back: cash",q.cash,"expected",1000+3200+12500+800+2400,"ak kept",q.owned.ak,"prism",q.owned.prism,"part kept",q.life.guns.ak.own.pbs)H.dirty[me]=true H.saveWallet(me)H.profile[me]=nil H.loadWallet(me)report("second visit: cash",H.profile[me].cash)end
d:SetAsync(k,"rubbish")H.profile[me]=nil H.loadWallet(me)report("a broken save is not written over",d:GetAsync(k)=="rubbish","temporary",me:GetAttribute("WalletTemporary"))H.dirty[me]=true H.saveWallet(me,true)report("still",d:GetAsync(k)=="rubbish")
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
guard("ride84",function() 
local Ri=module("Ride")local V=Vector3.new local rnd=Random.new(5)
local worst,turn,size=0,0,0 for _=1,60 do local items={}local f=CFrame.new(-10040+rnd:NextNumber(-900,900),rnd:NextNumber(0,60),rnd:NextNumber(-900,4000))*CFrame.fromOrientation(rnd:NextNumber(-.2,.2),rnd:NextNumber(-3,3),rnd:NextNumber(-.2,.2))
for i=1,26 do items[i]={id=i,kit=rnd:NextInteger(1,58),color=rnd:NextInteger(0,16777215),cf=f*CFrame.new(rnd:NextNumber(-230,230),rnd:NextNumber(-6,6),rnd:NextNumber(-230,230))*CFrame.fromOrientation(0,rnd:NextNumber(-3,3),0),flags=rnd:NextInteger(0,255),tyres=rnd:NextInteger(0,15)}end
local b=Ri.pack(70000,123456.789,f,190,items)size=buffer.len(b)local s=Ri.unpack(b)assert(s and#s.items==26 and s.time==123456.789 and s.serial==70000%65536)worst=math.max(worst,(s.frame.Position-f.Position).Magnitude)for i,q in ipairs(s.items)do local w=items[i]assert(q.id==w.id and q.kit==w.kit and q.color==w.color and q.flags==w.flags and q.tyres==w.tyres)worst=math.max(worst,(q.cf.Position-w.cf.Position).Magnitude)turn=math.max(turn,math.acos(math.clamp(q.cf.LookVector:Dot(w.cf.LookVector),-1,1)))end end
report("RIDE84 packet",size,"bytes, off by",string.format("%.3f studs, %.2f degrees",worst,math.deg(turn)))assert(size<=880 and worst<.05 and turn<.06)assert(Ri.unpack(buffer.create(5))==nil)
do local clock,track=Ri.clock(),Ri.track()local sent={}local t=0 while t<20 do sent[#sent+1]={at=t+.06+rnd:NextNumber(0,.05)+(rnd:NextNumber()<.04 and .1 or 0),t=t}t+=1/12 if rnd:NextNumber()<.05 then t+=1/12 end end table.sort(sent,function(a,b)return a.at<b.at end)
local function place_(t)return CFrame.new(math.sin(t*.4)*300,0,-150*t)*CFrame.Angles(0,math.sin(t*.4)*.6,0)end local i,last,big,behind=1,nil,0,0 for k=1,1100 do local now=1000+k/60 while sent[i]and 1000+sent[i].at<=now do clock.heard(sent[i].t+50,1000+sent[i].at)track.add(sent[i].t+50,place_(sent[i].t))i+=1 end local c_=clock.now(now)if c_ and k>90 then local p=track.at(c_-Ri.DELAY).Position if last then local step=(p-last).Magnitude big=math.max(big,math.abs(step-193/60*1))end last=p behind=math.max(behind,(p-place_(now-1000).Position).Magnitude)end end
report("RIDE84 uneven steps at most",string.format("%.2f studs, behind the real car %.0f studs",big,behind))assert(big<2.6,"it stumbles")end
local S=H.atelier.ride local K=G.ride assert(S and K,"module missing")local Players=REAL:GetService("Players")local bag2=Instance.new("Folder")bag2.Name="RideMate"bag2.Parent=workspace
local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="RideMateR15"gch.Parent=workspace
local mate=proxy(bag2,{UserId=7654324,Name="Mate",DisplayName="Напарник",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end,IsFriendsWith=function()return false end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}
H.profile[mate]={cash=5000,owned={studio=true},life={},gear={},ammo={},rev=0}
local function got(name,op)local n=0 for _,a in ipairs(guestTestOutbox[mate])do if a.remote==name and a[1]==op then n+=1 end end return n end
local X=R.origin-640+13
local carAt={x=X,y=0,z=1500,yaw=math.pi}for i,m in ipairs(Motors)do if m.name=="SOVEREIGN"then carAt.i=i end end
mate:SetAttribute("OnFoot",false)mate:SetAttribute("NoCar",false)mate:SetAttribute("Wanted",2)for _,k in ipairs({"InApartment","InParking","Studio","InStore"})do mate:SetAttribute(k,false)end
local function drive_()for _,f in ipairs(handlers.Drivers)do f(mate,carAt.x,carAt.y,carAt.z,carAt.yaw,0,carAt.i,0x203040,0)end remote("Drivers").OnClientEvent:Fire(mate.UserId,carAt.x,carAt.y,carAt.z,carAt.yaw,0,carAt.i,0x203040,0)end
player:SetAttribute("RideSeat",nil)onFoot(V(X+7,3.2,1500))hold_("ak")for _=1,12 do drive_()frames(2)task.wait(.11)end
local a=flow.remote[mate.UserId]assert(a and a.obj,"his car is not here")street.doorAt=0 frames(3)local pr=a.obj.PrimaryPart:FindFirstChild("RideAlong")report("RIDE84 prompt",pr and pr.Enabled,pr and pr.ObjectText)assert(pr and pr.Enabled,"no prompt")
S.sit(me,mate)assert(S.driver(me)==mate and player:GetAttribute("Ride")==mate.UserId,"not seated")frames(3)task.wait(.2)frames(3)assert(street.ride and street.ride.uid==mate.UserId,"the device does not know")assert(flow.closed,"my own street still drives")
local kits={}for i,n in ipairs(K.kits)do kits[n]=i end local serial=0 local z0=1500 local t0=os.clock()local wreck=false
local function packet()serial+=1 local t=os.clock()-t0 local z=z0+60*t carAt.z=z local f=CFrame.new(X,.03,z)*CFrame.Angles(0,-math.pi,0)
local list={{id=5,kit=kits.taxi_t3,color=0xF2B30C,cf=f*CFrame.new(9,0,-26),flags=0,tyres=0},{id=6,kit=kits.corolla_t3,color=0x335577,cf=f*CFrame.new(-9,0,22),flags=32,tyres=0},{id=9,kit=kits.police97_t3,color=0xFFFFFF,cf=f*CFrame.new(3,0,34),flags=wreck and 7 or 4+16+128,tyres=0}}
K.heard(Ri.pack(serial,t+500,f,60,list),os.clock())end
for _=1,40 do packet()drive_()for _=1,3 do frames(1,1/30)end task.wait(.03)end
local n=0 for _,o in pairs(K.bodies)do if o.obj then n+=1 end end local ghost_=K.bodies[9]report("RIDE84 bodies",n,"kits",K.bodies[5]and K.bodies[5].obj:GetAttribute("Kit"),ghost_ and ghost_.obj and ghost_.obj.Name)assert(n==3 and ghost_.obj.Name=="PoliceCar","his street is not shown")
local hrp=player.Character.HumanoidRootPart local rel=a.obj:GetPivot():PointToObjectSpace(hrp.Position)local mine_,o1,o2=0,Ri.place(Motors[carAt.i],G.trafficSkins[a.obj].meta,1)report("RIDE84 I sit at",string.format("%.1f %.1f %.1f",rel.X,rel.Y,rel.Z),"window",tostring(o2),"armed",AR.held()~=nil)assert((rel-o2).Magnitude<1.2,"not at the window")
local up=0 for _,c_ in ipairs(flow.cars)do if c_.obj then up+=1 end end assert(up==0,"two streets at once")
local cf=ghost_.obj:GetPivot()local from=hrp.Position+V(0,1.3,0)local rp=RaycastParams.new()rp.FilterDescendantsInstances={player.Character,a.obj}local at_=cf*V(0,2.2,-7)local h_=workspace:Raycast(from,(at_-from)*1.4,rp)report("RIDE84 ray meets",h_ and h_.Instance:GetFullName():sub(-40))guestTestOutbox[mate]={}
for _=1,3 do street.confirm(from,h_ and h_.Position or at_,true,false,true,rp,"ak",true,1)end task.wait(.2)report("RIDE84 hits told",got("RideNet","hit"),"blasts",got("RideNet","blast"))assert(got("RideNet","hit")==3,"he does not hear of it")
G.wave(cf.Position+V(4,1,0),20,30,true,0)task.wait(.2)assert(got("RideNet","blast")==1,"the blast is not told")
player:SetAttribute("Wanted",0)local s0=mate:GetAttribute("Wanted")H.atelier.crime.sum[mate]=0 for _=1,3 do for _,f in ipairs(handlers.ArmsNet)do f(me,"copcar")end task.wait(.8)end report("RIDE84 stars me",player:GetAttribute("Wanted"),"driver",s0,"->",mate:GetAttribute("Wanted"),"sum",H.atelier.crime.sum[mate])assert((player:GetAttribute("Wanted")or 0)==0 and H.atelier.crime.sum[mate]>=40,"the driver is not blamed")
wreck=true for _=1,14 do packet()drive_()frames(3,1/30)task.wait(.03)end report("RIDE84 the patrol car burns",ghost_.burnt)assert(ghost_.burnt,"it does not burn here")
local shot,pics=shooter()VIEW=Vector2.new(844,390)frames(3)G.placeExit()frames(3)shot("phone_ride")VIEW=Vector2.new(1180,820)frames(2)G.placeExit()frames(2)shot("land_ride")report("RIDE84 engine",(select(1,G.ride.engine(.03,v))or{}).name,string.format("%.2f",select(2,G.ride.engine(.03,v)).rpm))
report("RIDE84 button",exitButton.Visible,exitButton.Text)assert(exitButton.Visible and exitButton.Text:find("ВЫЙТИ"))
footAction()task.wait(.3)frames(4)report("RIDE84 out",player:GetAttribute("Ride"),street.ride,"at",tostring(player.Character.HumanoidRootPart.Position),"car z",math.floor(carAt.z))assert(not street.ride and not S.driver(me)and not flow.closed and next(K.bodies)==nil,"still inside")assert((player.Character.HumanoidRootPart.Position-V(carAt.x,3,carAt.z)).Magnitude<16,"left behind")
guestTestOutbox[mate]={}player:SetAttribute("OnFoot",false)player:SetAttribute("Wanted",0)index=carAt.i spawn()place({x=X,y=0,z=1300,yaw=math.pi})v.speed=0 frames(6)wait_(1.2)
mate:SetAttribute("Wanted",3)mate:SetAttribute("OnFoot",true)gch.HumanoidRootPart.Anchored=false gch:PivotTo(CFrame.new(X+7,3.2,v.z))task.wait(.2)for _,f in ipairs(handlers.RideNet)do f(mate,"ask",me.UserId)end task.wait(.3)frames(3)local box_=pg:FindFirstChild("NYDRideAsk")report("RIDE84 question",box_~=nil)assert(box_,"nobody asks me")VIEW=Vector2.new(844,390)ui:layout(844,390)frames(3)G.placeExit()frames(2)shot("phone_ask")VIEW=Vector2.new(1180,820)ui:layout(1180,820)frames(2)
for _,f in ipairs(handlers.RideNet)do f(me,"answer",mate.UserId,true)end task.wait(.3)frames(3)box_:Destroy()assert(S.driver(mate)==me,"he does not sit")report("RIDE84 stars: mine",player:GetAttribute("Wanted"),"his",mate:GetAttribute("Wanted"))assert(player:GetAttribute("Wanted")==3 and mate:GetAttribute("Wanted")==0)
local cop for q=1,1500 do v.speed=60 v.yaw=math.pi v.travel=math.pi v.x=X v.failed=false flow.protect=flow.time+3 if v.z>3900 then v.z=1300 end frames(1,1/30,10)for _,k in ipairs(street.cops)do if(k.v.x-v.x)^2+(k.v.z-v.z)^2<200^2 and not k.dead then cop=k end end if cop then break end end assert(cop,"no police")
local b=K.packet local s=b and Ri.unpack(b)report("RIDE84 I tell him of",s and#s.items,"bodies in",b and buffer.len(b),"bytes, streams",got("RideStream",b))assert(s and#s.items>0)
local rel2=rig.body.PrimaryPart.CFrame:PointToObjectSpace(gch.HumanoidRootPart.Position)report("RIDE84 he sits at",string.format("%.1f %.1f %.1f",rel2.X,rel2.Y,rel2.Z))assert(rel2.Magnitude<8,"he hangs behind the car")v.speed=0 frames(3)report("RIDE84 can send him out",street.dropButton.Visible)assert(street.dropButton.Visible)
local id local s2 for _=1,40 do v.speed=0 frames(2,1/30,10)task.wait(.03)s2=Ri.unpack(K.packet)for _,q in ipairs(s2.items)do if(q.cf.Position-cop.model:GetPivot().Position).Magnitude<6 and Ri.has(q.flags,4)then id=q.id end end if id then break end end assert(id,"the patrol car is not in the packet")
local hits=0 for _=1,60 do K.struck(id,V(0,2,-7.5),V(0,0,1),2,mate.UserId)hits+=1 if cop.dead then break end end report("RIDE84 his bullets",hits,"the patrol car is done",cop.dead)assert(cop.dead,"it cannot be destroyed")task.wait(.3)report("RIDE84 he hears of it",got("RideNet","done"))assert(got("RideNet","done")>=1)
player:SetAttribute("OnFoot",true)S.tick()task.wait(.2)assert(not S.driver(mate)and got("RideNet","out")==1,"he stays in an empty car")_G.DUMP=table.concat(pics,"\n")
mate:SetAttribute("OnFoot",true)table.remove(guestTestPlayers)player:SetAttribute("Wanted",0)chase.clear()report("RIDE84 PASS")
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
