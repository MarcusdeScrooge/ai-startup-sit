local PART={start=true,ride84=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bp!*RV0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vF`;0qUI`A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$-2vAD+W}8mq&2M!c|8bXK73F|H)|xn4Hn%A!v|C9uJ|SKOUq$SyWGvPtU|fjr0t})tYW!4u^3ZqCA<HL9rhzVd>tZ&cXV`gbf6ZIJ1Sh(T86LYY^C{>pto^66ofx_vE?}J^SG&7;~SRQiWxVi8g6PYhtWz`P4D#@$vi^3L8#f;55-Vns63<-<8U|_D5A8}>4-=X+`LDkCabofs4exEhgU@+ogxl1=c)j*%XA;gPb#8er|^C4^N~QGM#h0RXV&D;KjxhMB-_3SjwP))ba;ju&JYsVZ5DGWcak+YoZ+xV8#K(s?7mIpVs3|M+M9B<dtpI7qeF)cn+~TzbU5AIGQrN{zUN^+9odP%ya9pZiNPATWqyt7y(3KXdy&DM_K_%V(kJ-mf&tKyfJBO|wMxjt!=uUogvx{Rpx;RXi5OOU?=&~$SAYo&QFL;%Yj5A?nocT@HJJ=Y>C7{2LMdKpd$%@a(N#sw;maecou|84Z7##Cu9Q+~Yg(mXU9vvl#+afwcN<?^u~Eu~f7B)wJHeW76eR;kv#g`IOJ$!KcA!SXWn5+3Y{i&$DaJIH!xGI^sx(ZdX(%p&74?Ay)PJE6NHx4G5-CnVz(Qprf)xT4d+k2aYmU+FUiK~DmU3FHT&%ZX<d5O$=}=pCJ!Zn(MYL-9^n_*0N$7Rq>eXAd)aRVMLbu69nYeXPoTu~hOBkq27w9`uqI7c#wYow0GJSw*e}FC%==xHZ`BR&g|M8fXC6vs=%gYZ_2Zj4|vi{Vj(l2W?eb>5ZwXpp5D{dKmqstDh@iR9nm+o{r6U;(O&tck40PBDlzwgxW2(uH3In-W{CsitSK1|#~UI$=3ZZ5B_*ZJtUM{}NHBxYTu%|`ZMAyT)RNFVvq`Dn71m6}NZk=xXuPnQ<#!ucSzsZH|(b!Cg!TCZe#xGJJWv~3epeje9Qz2!nGeS><CY>J7>jSQLmvEKBJu_Vi|E4$CB)A*6x7{O5)hE?co2=Fii>d+b<n8hv(pCjwHUI-1xf&4%axWP$f>5*mz#^x(K3|{DoJ|xD!{IEy46J-)OZkk8-kS;FeR@@_<S+ud(KQW_%z6~9+f&2&#paJq8Fg7QpG~WxwIcNDo(1TL~G{2eU?y=qkNfC{^Zow7n7VNj;TBh|QZQHQd(Y0-q>)Tn^Md2L7nSbMkUJ1q5>&Uty5o_!K>G(5~Mu^z@Wpwd1`Uss=?3%>%uuB<b@n$i}JUX>FU|fTU_Yl1jw7!psS$2P%Iyy?FQmOOPk5hA)8;g%#>^psKWiCp|5A=C7qoNO~6Tkn-(HbY&NaBGM)Hqh-kCs|Z>T<|4)lllsAz|2F&eTgk!UIdC6GlMGOioK9#{WdmpriE>Pvz;^8Z+sA8cNI}iex&a7CAoY)TYv723*u9X*S~l8z&B?QVxxetnx!@P@N~?4V<RlpF|$C>tcv~Qd?VoCdv~pLcYxo<SC}zN6PSCN9e^U&RYK(@g55^=$V80A1OUYrs{KuUWmSDh*Enp_?LrcQ0zh<1`JNy?K;KEX?)%D-n&q&SrS?)$HEefluHkWRvgpufgf57Elvu1W?{6nPF?94Brp=8;R$*lho+bd4QEhcgNBDp111(op`kD;xNu@aZB$J$#-%sSWVpgWyLh|i*@DePn{{Qvf)}c$P+GJ2*87<^=Q%fxlGWBInKK`pZd7ZHv$=A+s(Netp2x#^JlQ-k*gYPP2ZNYR)1*w(G{p?kdUFjwMKWhF>}QZgyAzG1Q`e@h$EKByl9@EsT+S3PEJt=QzmLpf2xB95Fu&>po*SQGhWtj0%I?;1jw0AuiBjyk<KAe~3c@DVujaSKnuJ<URnyWF2Jq}`pEL}%uBZx1l;G$9FoA-q<UH$+b|BIT%7`7@Gx{SJb$*0`;rSyfi25Tb5<?B3C4OW6?y7vx_)0JXd<yo+B6BuJR!B&u`IXp9NkF%R0+^Ff1t^g9u1Kh0i32GlEp+FJbmf)PYO`4GWY|=KF9zxk$H(l!!t6laBPURxaDoDjfWhd!t^^>F!i1lI;(-(t3Mf)QK_W#7k?yc5m}|2CQM_@r_U5?Dvfpt1ud{n!(-`C5Xis<bjWF-20<b7~x~njbMj%8P^1jl&3ZQBPs=gIfSJbPpD$8@0Aq#4Kq=lKk(TEW-UIb;0kx5@mjnK@bFT%={y8f2xQI!9Wn4qFyzv$*zS+PL}BA}3LKzS9Hq^k-KE_ck53Ra$<oPpZ5*v#y(CqZx9K4_j*%i>_~$c#rqS~cv}Q>;0@l(^tRY1<N`p6t2)o;4_;0ry|X`!2LA-W~;xm4aiPT&q^RT_$*&WL`$-MvGeXm0C@5`$d<}!?WND?NZI0Esa@{-3R1@40EQoJD_^IY`}pDC@!F=4=AX-eA7Xv_=QgG<O4H=st_!oKm-&YP##1=A@M_178TG{8ImHUR47-~G)$prlgfCu=w<b`mT}n9j$5eYG|a3L(nJ9TvoH`OB9aP4GNDwm>we_K3(|-V1+>U0$wD}W5OT&C0|o{FfFKM20GL^zt&tDsycTU!QJ>qaeaZ?bOPXRpEQP*t2bh^GOKBEP{9)D;`bW6Ep%$P!FF!K?yd!ACe`}o@D6AS-TF9qu3XI{-msTQ}><+jB@h8gh!AT2ZeoRYZ9uG9p6_({Ldt&IE-ULz0KId@IYfGdvzE&bkNQ48{Kyu@f`L&jRqPi{l6uZzEw|GqSFNak>?m$_bP!f0Xc6xr-_h&`+1ULlh2<TR$I7{W4^DDFfI|~Pu3^3sbOM#J8X$070@1_{Am{(w;)_=*{#!T2^?V=%4{w9efd*z*Y7w((`OvRzWZ6pgF^AAR#>#_+b9RLoq&A{tA(Tx~GH_gDNVMR#yuFJXOuq<z|)9bH+9dB?=DPBv?h-ZStoC2~Phr7c+?Llt1^K&g`qAo`~k8bNM4lZY{3RK?08Y6wv+H_>vH`oy(BPPdx9!3k4iIPZ1)mmlC6TuSZ5C2=rm|{<l0h-H={9t_8RA63-B0nIm*U8k@f%UP-O<1hu4zlrb6O*J`IxG_)fqDto@?<*wlUBkWWUP?_-=H`x0H}e=Wx_@9$5V!}dx;F8ZHdt=`2=i|Yp61Grc&2bP<sa|;VG=D0F+RXXS#AH{$<uAfoLm7;5n(&%yvxC-k@dTRd3=9oEv2k<A*GMUK%)%({mXv2cv55z&Fw#5tHg;RT?=*;1HprzbJ4ltTwp!p&mtk)y-~)IwwjuS=Wb5?7t!cvBJ{;uymD3dXF;f$V9P%wP+Ba0y>a-h~lqt4h@uH5eyvN5Wyi3mSxHmsH)6n@Ek~rhTBXN!NPRs3LlKB*bPL4(F_3}Z;YJhOX-H{=ujh^DpG{L^Fwa)Nxd!;uRAPLnMhhROPWw}6jrlkkTg}jDn*DVF=@uAj1N=E1cxc1gTXc3CV>t&5j2lhhtw$Nr$!BYXOjBY(LTm`Q8*(^eHR~(gi5Y+N+c(hjfhFzFZjTrpU>GSLIF%Pb%RL==qfXCxr+ie4h?ytve=}07voCEyt~P2Q#3siG}<sWx{(p7o{U<Cf?J1pir0=7&yS={aU+&~L@zyZBCvdKo;2dbQR!KoU5Y8mrgVzeHhJpJ^(xlMG0?`3rncJ%Q@rZH*xz_gwF#r@Dh14)kC}a{%G7GH9{5Hbq(*|<j!<+)ESHarzHr<bSz~U{_ok-<{k)s6_Swd$=<gyTsp+8wQP;YvHND4qn2b2S#ZSWa4WK0~^J}<&kZ-uOS~g*<1?Aps-zQ{IRl58segdA3mFbL6q>RNR!RvNd4<ww2UE)KmEgB^RXg)5)wWxmKPm50}w%l%!^5pSe@t%gtvRls;bOP^mzNi}DQSiC5nC4AM<uBQC2ed_#sF#3gaB5j0sBR@uHM5QjOtH)Wd*+I%xF-n>AmA3$NCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr50Krieg4f8eDyMj*?-p68(;ti9>c&AxuRI5HaTj{DDnGKoSIJQ1Mj(N&X7nz_OtGRH}fCSeTP^pjazzkdn<@i${gi#c9sa*YYUnEezw20&P~oF-(E^3h?tmFl)!SfO1bz$zvohW<|IZ-0_#GJLbnUjIfnf4Y}d?PLE!FKmq4hv%svbSLR1*Ck+-_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4pY2ps*v&uIUz)eg=00AS+e|j5)%+wmhU@NlA9BxV4H>j+((|VFs980vfE2@DkU*DV2Bw&c0M(y7qS)Lku_WU~#kW}YxWj8DY9OV>fM5dsS(<2bgG-c$9GDc%8XalLoR|XX1v<<PTm-Tw2E3AA**wjh}jhcm+tX$(2Yy~6bxJ8<}8pFP_6a)d1^}}p!6<g7b`g7KJYAxH4sL;7-8MQ4MC{H%WZ=-@8$^q&$38s#d9~BrK-QqgMn#K@WcmL;V?E%IsoAtbdslwwmW~8m4fWQu!Fo1ds$b3(uji#D#U30?A$w|;$Rnu5h-=G*E7l=WqWx>eCXwyFZq#TJY_y|Y~R+#Y%Z3$1GMN$A^kTfysgp@L<Atqt7L8pH+NR)l@!&~oJy5H=^#A-n8MdH~n)C!v;Nr+%vMoSa(weL|1kF9n{C2}T1u}yiD=Mj%frGd<Lc^nI-e%%_@Sd%RmZE<Q15<mkT6oTJ<zJ;?eV1U}`O+S1Tae-{zFeI5Jb%mbxkMN`R8@DRoCOO%6EEc>#raH?*5q(k((fZ{z)eghb3MM>#NQVIsNx*Zse=1X7x5jiB?u8BsR*NSG)&fsid02vIdE?R<=LZEhap9OhS393Th7*^860^psob`nNtf08I?g)vA(d}RZkv6<?DPhBfST|wTuzVOx^b{|<RciGMnZ!(kiOD`m1IwBdLIhD71+~j!_8E}68Yj_3B)j({h3_wsAR}`@q95uI%`qkhcR;o0gOwvNy+N|p(JeTM04n~@yiWWl9F#3_2q1c7%Vyow&8n}EnWbi?+g6?I27<_mpm&KsiXPzWnq>9bJAs%Ki<~{OoyFE>z=3yZ1X%N^<{T7{aG9R)UDx*kd@87Jn7>puAOyJmW~RRe2usPMLkQJdUy-$mlZEkVfgSjfFWsUAU+)i8Q~qf4p2wCL%!85NC?{oYs90cQ_RIds4{%30A}3h*xJ&M}M_aO~^(=q4_m)74O0d`KgJQp&P}j%XogrF$2J7zf$-W4gG5RA6lKhB#xF=n7$nQC7DCWl<48qIY0H!XML%}}}@+>QNMFOKo_VRvbBXT1862PClzHb33{`Vf=o8!Qvqu4M;-DZ}BBl2WhtT&!I8_OvhZBi#Tb1z7NHDp)ZAloh)17C*QeqS#HY>Inj6U&cswn!4d=@^6!4}){9Uh55saCE90a3qf){hy^e@dGOXPhyvg!rT`hR8zl^zfl~J6LdON=HCNeI8x13031Q8x`#}p8H-IUY14GDhIN8WKZTs4eC_$=zj!DMkE+>ZGI4nQGdC6O$!6I&i60xn9F?I4EX!JcyA<mc`QSa1cC7-q*0O<3c`;KIP|p{e*J0AwuAJx~xkl`#KSkGtgc*Y*0#EfG!_UvrUWzgU{k0w4Kx;NNJvSo6v^rK(SS~X^)L(nE#{bf99TFTKn<u@uucLB6uj%DgMlo8cGfXjVuPhbA08MH87W!=Zg~kyJ-JbWTC84_4Rugf`U?;`nqk3i64f_Mr7n5OwkWlT?QAi|&#FbY2imPlQOVKagLbl9yFQJCHTnzA@dulnftEqxqL*&Kfg{iVj>|&l_{{T@vE*cBG+tG-+UZ=#LxaW#$I&k2+0}n%H!v2yL;h|?UM>GrNIzfbTm4tHLV<dKVLoBJ+uG>;79GukrG@MZ+xG{P*A1un00|1Hgn&+oAZU`=Mrj(Fgo5|>}p^=zSSFC5o?pY5)DeE%^Qn|X{&DSKrb=0OVP&~b(I!l+*XwOjg{Z2w5+<R|OFCe4i;rM4(U@Ru)mvR|f4F`MaG`eZ03N1mr)Dc~GC@Cp>j>uOgscnBy7sj8bwhkS6xPl=Qb2OB8Hg_b~xBbY0#11?&AZ2YH^Zx|LOza625PS*e_!aTDNB_i%pj>;;-F4im>us=XrK?ESzra2pZW0pJu7X~weU3jbSq&x6OAFKVx`AP@-j*MD#Us6Z?v{=86@%^dGtU0h@<LCkyhQLe@yS*WFX$wM3jeZ>`#BR&T`*$qVh|%$hkn$9j?V~PS|np_$oC7TU4w<SN4Qe(j|+|-eO#iaH0Vn;$F7p2oY-q@qA5#6C3B~I25l!R2=0Ai(+M&)bvD0qeegDvaL}48N^EjKsIxcf9m;r*Ejewygj$O;L~BwCD$TW8U;QYzUa_VCc;IshWU)QSCa#ckd&pwxyi)27I3d?38W<T`Qp|kE(H<0zDOVKKJ?5v{rfMqiGPfqL;}~<>Z=cTXdxiI<cY=xcVVQ)3(}*peY=c5@@}OAP4Kok11D()Bd+a~(a%6vh*Q^Asp-{K8#O{FArYfbXX7g+L#1)vh12aYD2qi+ZxF>9P5ZXcf2zU`J!^)x2+YQ^+1fjjf(>7Umilo2<uRsxv<pg%3y-5s`)Knb*SHXAIXhq8<qQIxoPaLDuL}5XApj>V3N+Ho(`Xl|6scY^DByGbmEl3;fR1#55V#N#Yf=yPZ?4NTsG3bnHo)-lK0<cr?lw_$Pp7&T&C@<1J#}C>NtbaI~4Y+emYuMsELr83|r2O=3>G2DOPW;G4U|oeuZ}$DyU7Q2nxpH?#DiNBW`f;Xjmgn<!m7tK#sV98H|Ig7&ds&<%;637{^b*WJ66tiWMJ!M4V3$&7%JDsI4h9~7jO5p8JY)urI<$X_$Ol1%my;psDA^CfC=_tW2!#CacyHqVlfn2Ptg40@ncU_+Ks3b9Va8tjDOsD(rWlO4nTj<SW<hN*b9M!MG=C<OQcRGWnN0thTXaT;U%?|R5b>~zjAhebC=3G~oEZ?%2`@kNvP8|OV5ibkLLBEl$;U0To`nVr*}JzA9<m$DKy`uzjk+nDeLI|44O_KGZL6k^m=YRkr|DQ$#v#d@@=mXLuY8}-^(Zzb8?(H*S?as1Y_|&GomT=DN)FGUY5x$Z@H~<yB`Sb?`YFCXylU7W{y0q=&wbIFT&izkIxi$5r)yAO`=6`KxHI1zVxgN+i^)Crk9Gl^qQRMOZHV24<JL2!L5@_1up%0TTdL~DBjf^3$4E^>C2i_#5I*T^I?~24qyBTq_Py4lmv{w@$_&C^Ws#9{rHI~~WT5uSVL*8cQ)7=3F*VV`K+m5IE42;<y{LuzRi>B<g6NG`qR}j#-qK-C$#*}n;acPM(C>sX?5k{qqr<3lmBH2b?Wu%|O~mIuBv18w!NO0Ff{c_y@|PM4{^RS3A>IC|?3)G~Brq|_PIZu8)1eS0o0WOzkx*gKr;bY<u@8KFpH)f96YQ;wr)F)8sr}M&+*OQ!El%G?ZB|q&x+zc1I(W~m99$;lh?)hV#^<FjsFbv|wn3vdhiT;ba5(-{_%`aW!qHZg)^8T!O7!`JmouFTBVTFhaqX6TRg2YmIvw+IQ^1Z2n|xBJPI1#Rpw974r>Oe;jYx683&7shtRiQpiB(>qP0Vx<%+F_|$!SWM4LvTCd33UiNb3ayJp%z$`%md*9u>6=83MQ+74MgnWKL(T{xT|yP;-7yP<359IVESLOky;5@Cwo4XE*jNlw$*PCM`&NG~6^-*@AR=SpcFgKC=A<iKpJd=@}_XUD;E|h$Uj4<Ys|kJ@f_n1l;~#w7AfScB2+tsGtnCFHcgb$qdAH`tNz}G}}v}EjYE7vREq>h9WtqDGt0>roO0MSAxrDQFXx{J>i!eyPG&j1+F`KyORCw|4aTGb@P)2yl^Vmw8-CzfXL~Qji5J)Qn-m{hhpMeFc?2M9NSjIr&H1tn6;2~rXe&(cy)Uux8_n?q08*$7ZJK2Xk|S|8~quM9t-}E9fzjxt$|gF4F~f6>otxmHMOln@Hg7a$rS#B%obX5TkF1;nV7W9$bkQIlMLJ}^pxr}kT9(qrG=bLYMk-d)#BYWy#7cUtrI^&+Iu|zq;%&jdl~Jno5Z-jBZx<Rrv0fV0bgtvTtmm#{hxpWyt(SeT9J_g2uitXg{U%45cv`<5j&sWNXXG%{{A7#aNTu3{h@$>k0;5xYG+uW!dR~fSe;Z=?H-UnTGpIlWI)a?!*-#w!D9u!gd#*60BPg0nfYuWy0Op`$uJ{o>w=6iUj=+Hh>d?Bwzb&Oac)(-1r|$DZlYOyD|y%SY7LUTe`GT9_VcB#$}Jas*Ts!{=yn;g5}YG!EXG2gn$ScuH0MHx-z0$)$>5ZCtbw2F2W8`rn?5FSZO(*aWr|+YEV_2!lnAaMqomTPgj7eWeW}52Faa+obGFcRH2;l9ZmH15DNWrrXZl!$kUJz5@r>sC2bk2hFfsMzIO&H}UBjHM2OvXtg^gr|j0$Zrb08sa;3Sq|Np4nm748&D%@>r?vgssf8<(^nK&Ci&n#UlHT)G7wjHe`RfCa8NFBfVAii<S~lYcpbIaAeYSU~(4=Ix9HPN%BxmcagijV+X8Y4V0h*ZCL~*D#1Q(mp7U<7Q>xjeJcL$mLGBz(o0;nqx`*&W7D&Z=evI`2gE(7#PoAK=7QucRwPsW<idurQXHjjhHO0@jRI>bh|~QD{-cBQ77*z&C;}FCdFRlS4jAPUP4dKdldn%XZ<A`CUd9UMv*<1KU*9`Pc0R$tQ1v<*pvrQLtkC*Wqi+7^ySWXl0!4<mm&1>celq|OGA3M6heTfQnS`V!s!O#1tUbP56{CmlUW;|ipw432ufuSbg<6Z#~!5EXD5=?BV-uG+AoQeTH0QF%(nrg*ndvsaEQK!+L~`A`p1O>^ef>Phz#lZztGXbB)SS<*S&aJ*CY-I4^F;b1twOW`$(0D<?e-ac!_S<aNA=WUtP^p5dp{IDTsFnbIq8F8!B;=y<E5^W2ahh#&4oR?f|U9;gZn<(T^T7C}a4Z{pHF*`SZ|rtLYRRu>pk8tBW7hery?N+e`sDwak7f#zJkH7{vZcSH8C^WtD-98839c237H`lY~8(AB4$9#`7xD^&YLaJ)ndeE4`8;K7MV<g$r9qQr;dB1>&eE?9mxhr`N`?X-0}C2vTKf)Pa*lA*|VhLW5?$$HF{FcQU&&NuHa-d<8Tsd#KGlT%v+IQ#_x&<kd$pdfM~c6-P9!CX;2~!sim|RS3ZrW_vK{bop35bEFG86y0gi4u*Xl=EN@XftYbU6T72pwRDA$zx(qo!9z}+rKXZ%iGJZkN&s5<#cztg+Rq^c2$)7?>-&*>WKqNT;s|Jtyl#itW3AJeDH1p1QM9lYK)~r0nxsDij-#6IBO6Dz(Nu12BAKi`3s;AT8j5S`-v^tJG0xbH#PA#peNU}tWorXAU?sguDiK>{9$0P^^o@mh=Ugmbwo+-sqabwbS=Ix_)JtTQ+7ke%3!dK=pd%%f@aA;qpe~ODx=@-43g+lst~)_+-RSlutWy=0gIQ!SJ=jI2(KjlACE<beSx)_2EeM;JWlytN)7Ot>a}z7g!UiG6ZHc@^bt4Eze6dwsj}GDx7X=Yt40GxT%0l!(zT5kB`hU|CsT+eE1-(Z&*HeHUv3Kh%TT1BzuK>H44!hDYls8($V<7C*IV(cKfOvj^7bq7_$6(-v4}v%ey0VqUX_*>B-N90$cVQb55!vyi9QGtsJYt8*06p#l@Zn?GdI&B?Vk`p2x>#merA4gyg)|D~b+>STDN7D!W)Z_b#05k<ov7J}z1Y%(W>huSi9VNXSqy${pj$Zz<F)-B$|vvu>T0*gGZVvr4ALLT3}v~y)fOlwd5o-CtW@rQ_CA8WZf;z2A!M~^8U0wi1AznNos|6oa=?A|`}NVQ&$5BF8MM>qn{d>Of(XTzDHQX1DX+;G23~J511&4Ac8v~%GG6WeeT^1<skR~@@b}Ay3{Qjoiz=%j$S1F5H`u3+7a7T|!;S5Hr^q3q!X7#M@!#X9{$q8uE)-3xi8jcZJM=2?kY|q#iesCr4D*_KvCNGHSw=Ulp8;8Ua7~5empQ%YM{HsSo3vxDNW(#-HcoZ)Gn!nDnFQ0?Vc4xxKM0W3+1EvpSUSsE&mnaU>>T*6=!IP#P~E*G9x+JaEPse*AH@ornFc*2>KgIcoK>|FUd;&>MxS5}PXd4%nelA&0JiS^&>?}jzgt^-aF`7ekU--wS2=<E<hoaV3RJ9Ba2%jg{1SQIp*)I|fha8yWE&bG;Vq86A>jnYSUCc=^><Xh$7u<NCCuLmMsizuygPh`BNUZDT|aaBvdGJnC&VAGC^^fykgjTZ;dl+e+pp9)L-6XAm0fy9QDp$COgb9`XoOPAak=|~J#*Yx6h3PSE}~;tRcj2FfakRcF!wAf6h8T*i<|Zu%p-DTsc#3Rs+A+2@Q)b^&hO|(PLGR_U2o1_XOWlp#;97DpXY>)DwFk*r_~GP>>)y>abOvW0I-Zkg@>;lX!_TFFm-zv?2`b_(u)_vs6e)}iz+5z?lX`eApxP0rh_HTqL?zd%<1OzZqw@WGz=ZG|8aLqILyLir@_1Lw#ht?oW#c`hI$6~{(LDh1nXHdN{5*q2`-TqwYGUDz2kmJ{;l-1<Sh{l?p3l(xm(LrtW^k7r#og~#%lkPO8Vy3laaW;FZBJ^pmT~mj;|ZRsHv0b9pMWOe{g_r^H(nC5VC*8F>#ns#4UbHeETKgMiMheYT{Nxzj!NF#jz0yr6Fe^uWLhd_T}oXN{+2mo^%1~%xpKm0kKC1#@37ADO%cazOHZ{?k;Ds`VxwOoIjpmH`|-opM+SJKc8t68@%S)=oYI&ND;|21i*cP!0}57s`-`!5>d?>IEXlOgDHXz549vs4pLkd8?gqd0)+F<-ZE@qRw5vXn+yh;e`H=TCih4>(Zs+<pH6T;;V4>}LOMa)c|t%s%h|iPu8umnN?+YM5R8Q9*HjRuz>gY}UBI^RHxH0c#V02Bdj(-+#_U(;@vosL|Dxv4Z93yVr$;?6Q$IOMSl`?{Kk*`6>1Fstjp(qx6wY<^!fG)&?@P1K^cl=~#*94EOQz3c8o7clr!+O-E8R4chJG1yQc>vvHum)htY8%?H*3ISQz1(ZhbahswAhQ74@tR~f}zMJa`2hcH|U8yIYfo$gZxdTVt6+4V?Tp_KLm0{zR4}qT#<j?ZMqHvyfkk!Sc#`cD<RA}3QV5n1%e7i5SWtedqQ~r>T!Vp?qjOd(AGuNjzW0sonyAooYx=NOL6eY0vG6n1x`bPW5v`0`$6SXdNPH;K8Mtxj#}Z=XG+RXCj&_#1zHXkjm(J8wIQQ)y$qnCP>A$Qv_a=DA$?IOZ;Z+VAhSEl5f-htya%0u{{;}4a*f<Q#Yk7yWU_7>y!<T@y%P>fh2!OX<{&25FNgHwjjDqJT2XaIYDrlv2|&9`zE|vh!UTkVV1xW!rx9$;0O6`$pfl}kq*Q9lo^EGQ*^?CH>#34&*Fga*m3%PZ-O5_%#fCFb!^=^pMrl4A0*0yGw(uzO=ZJmkYd+<6ma4t>v~|OtuP5{?ODZ6RUvWcK*?$P!L;>L1G%kyJHDVbsn{Syxw@wY(r(3hn!4n7A07C#Iopf}w#a{hS)D%x68jDdDu5-1WMsnSR2{Sgc_L6AM`{}x~?`Cx9(0uzgwGi15K^*>2dsUcohjR58Y5uOQ8==Y_B>a7{13^_*OlRTx1(}mkqadxqzoU9H$4@$azV4OgS4I3?bpx{Zovx}Dw5V&l>xLJV5IA6nYb=G3NYl>cOg(>$0;7_ULe00R4ovIH1Cvt!7f!nH7Fex5jk`5fo}jE^G;SG0P*R;B>SCS?s(hL<na@DAD~bTLIfA7HOd?}3(XIMEHEOQI)s$*+bi7<nBFS2iH@ZxesnbxWUb>4^pxsCv{$}e*I7yn4sx@M45c_fthL~vvPB~}ZfN+ZQL`XxyW_EryIf<LN#w9s3;HTTBE;$ZG2z()*2)I@p5dY8`I7m(Z<(!{@qGkdXsAD(ue{YyIhDf0DR(G!sNGYu;^1(;8aG)V=L<*m}vun%q_1bq`9C%ORXnJ74ggS|y<1D@bxX-K!s$(x}1###DhHuc{pvTb+BoJx_i>w4ezIy$ngRK9%6_iJ9`)C7czEa?Jsdh*U@KcKOqmEYq5B7FHc!%_NkO%U7j&_ic3i${2dgQMTWmTPPUQ`rf@+g5X<E`b22|+34S~ob4kGi+y^e>)F{zO-uI9JJbf=>tAf)O9LGHv+;JIH<d6n|})@r0K)Ea1I<(=4V&s|iis8NT~<Cv*JZH7S5&h)D<#5s{&#d|Al?LKumATnKBJzN;Urj+32}p6EX(C<*tS#~I9kjy)U)P{rh&F^ZjY5A#{U5{QjOaQhUuf5sQtxp1VkOypZZ8NQ{lY&rBgC>g4Li;3nZxEc3Ch#Ia)N%I;d4;^UlHi$pjI98CmjN7(}DGj~Kk}g>Z$}ZW|U|$w2c1w%a%Bz|sS@<cS@hr%9!C#9Dt4hp%+t!Mr+Wmp4_K%bn=ppB6K_@IOolDPzt4eVgnTxM}z&)_XKdcY1b3Y+FN7Ip4gUIE4*NhB9O2*!$*x0abhr2lj+eaG_Ws7y+Up~Is59xeAl3VAcSHxP;dngStK}yVOek9!b)YNqBfD2$?lq!UalYOX5@^ecuaz@UjOpVddB=hYhnX*+_C!QH0PhQ#f%--?_wF=x}$7kg{Yp?EWX>FCj1%}L5!N#$fHeiY{H>~>9<mo&O*}sjq(i(}>DRA(-=&0U9g^y^MfiBDLFlOvs{K28pue&V_1cCbPXD9mqial{?D^S^g8Z1v&hWBI|Xb03J#M%8Q7iLeex$W1!w4b}nL60(ba9#UjR)OADPLlG}4EO(8{0WGCLY)0X4T8cf_I5%Fahwdx#uI)rPrR<_b9#^&mJ2M{0MYG*IUhz!ql{3R&?O6`#4*_0K<aQp<1$Ip&^$AD7fzuR-<N|Up27=Sh<i$jC+*paJ=O-@{n$CXEOvjyI0KM`BV-s{j9NA)7>=8RL2^4knwDqqS7%2<Vl4f##H(|7EY$-_Yu_@|NdsURrU}xIGT+2~GVv$i+@J*=-L48$tRN{rHAnXoh;Mc^br}5REPsoMA6<5mm<i+)g3g1RD!V768vrfnv<8#mLNnhxrn>53-oY+i^)ZNQRMb?LX^7C0USFmlDWjpUgdcsPVIKa<iIBo|+{B|ACR@f<P{}|lp={{}^o9aj5pgw4z!HshD2k%6q9{_tOd^s!V7AV*GiJN0@&L7yZyJawL@9O&KM8xnCSIj6Clu%|s7;1WO<`2{IJU|XB1NiX?5h<J+!RGoNE96iGXq2eHUna4lYV|xss!>MO%n84GcTWXuhLqmfWjcb0X2BgjFJU{)HIPPtsUz;YwlT1bDWGiJuA~uVM#gL`d#<Aooet`Y=`aeDxeMD;`yS4o-h1(kcXo%h2PNRG5L=0>{KZb`>={Bqwge7tW+B1>?7sbGt4;*gyWG)RekfvGp((Q6`rb{&K=kGLv)kD!5QK4!J(1q2N{vt^yXVOd5{vD5g;7wzX5_{!$UkoSkzgq4<PHr2)#fz&9H9R>agXqJiN5u(<dQMkJ!OM@xR|9pDaNnDC5vrs@OHYco<2Y-ZAl&AU4b0QbkoLl}Z$(<Qa839yWBAVaArV=lV2xT+glCjVd_;k+Q|FEtg$i_lzbG*5e{F^eFQqi54l8t<KqoDy>5sB1oNvPmUcSLnKw|F}@31{!8;xPmpUui$t9zDa`m%z3{S5%ZRHP7UD`35y1-3tkz*IV>}LWwk5p5nCuh)3@D(EM_Vd=>i*~^r9VIH5<`qg52lyy`QM)Nvmk6+ju&EgkXbM6^vvB+rcTFeXDQ}|3R9#=pT{leCVyo%UoBJm*YD5$bidvlc}v@#Q~gP1rV86jlSx%Xs)jf1a#5<5U6kvXG&LA&Yq=ivVb6Y#`HQ7t(56{mej&+8_upTZKR=Iu@Un==wVjeg4Bjx5uchf`%yQwS?oh~2uce9E4-%v_Q*N?BjyW+TQCmvANTgZ$%DsKWsK@hBcMeNpIhOGYv7lOSKK)jw<vEtM#L))=iJ+T}<Cb50>vACrs_qV-yugcNizXOmRN#458CfQKNcOwlb!>lkIrClM_c_Q%GUNLB`I#QmL857QNp`9-v*M_<l%XnQX*o<G?vd0X{?Jr1Ns!Z5o!?&@+Dc82(RY3)=ertf+K*&@e*Yv#+r=0C-E9gtKQxkfn3hAb%qnB_*aBp1sQOSx427Kkft(;}N!KZUYzcB&lIW8<y-m?i&_#}*R~7OQhf{`~Q0K>S9Iw;HJ&DaGM2cRnJ4rv9K&MlT(LSQ-l*1MX`Xln(VrlXl5g;5OZ!3#4@?GgEEHT>*JKNkI^D}`65taYXBzty@)eqj;!1&PVB(%gW3CrRT`M#?JyFA1RyHX}kqQvjX!>}WkVHG*VOBAzMDYc_?0gU#&%lOJ4^{ps!RCeU8$VaS5WbIS*grWVvFG}AjeW&#4(|-~k8yt_$HW@FYucthvp`kOL$}}=I+(y%F8|^8KmNkzu*#Pm_a1bzniA+i){e&iMKe2f>k{!{1L}VgUX&M#u-GGpR$<QLu!37psh1O&l8V*p$Xg5O!7Fln)E~E8}3_8rs;5Hao=)fd7Z<Ap_2MdN4Akblxk)eUfZe|6|hT&d#khhG6OF=^;W2g)k2_ulIz;K%xa(LmX>}fJAFsVX_;|S-&D5gv{l>DGZW{NP>8I4~GOSC}}363U9WR~Pvj!dGxO`(X&qG*z3M?8HZ$z*`}c|J4zSfywbhRP5GGEJcfw6?Xs&|}fex94y~cxY0bck`xcEo)h}c{<CU)*Pp^EqC{JT9<RaTHCtJ<1)?DG~H>Q$937&x4T}>c*`4ixvOcMWg5;lt=l@h>8tUEucu+$aTsTr+b-4|zF6yShqIhzoz61u>aEkf>|KYm$9bIgvc_fnCn&~rL`3%VmbsgGo8~V5o3qZIcC(DN&3n!W4-H4&Fxh`>KrmINFV3*v2odpH!aDVcJ`%%@doI8U_(mtjI{$)Ui>`#Ek$8>-RG+5e!vroejQz>?Ra=EJ?Pq<YdVL5<^@D`kCeXdMSaHD$%TLI_f(qQ}2NXE)78clnvFsxLrQp0#?C7$i5mpKR<f_|x|80gRk~HEVw{@PU(bhLD6jN@}X`J4;Zo@WnFF*L##B0txjM!Z>*Sp=#*k+cyp3{s7CPJjdO`uLGJTys2va`2mv+O_9<WC>3e$fx6k}iw1Ajs;X$#$gZ386QN9)6~OtPZcaZrtU9RnDGIMf5r$di)rsZP-@N?ke;saKk&~B&2EnuBW(t*G-*zs9!s*c9Z2<k|9nwl1y9YOUVgWY{z9Osi*5tbcijb|5B;EI`%$Mbf{y$G)uL+l9@^VN$FKh{eR_j0{YoCzn*j0O`fcs->PcO^`*H^WF}LyfAOlI%(KJ1a}D$J6BjB|?+I3QMbpZRoS|v5=9Gq^6{0qw-%OLTd-c_)6*aP)aryOmR_a|PQ!f5s1#q>s!UXN+&B^i0+>GB`$tanu9&Bg(3hKn^!E==#b($8?0($-4^b+*%tfxtiMwkzkL~;+lH)G66M)&Nd#z->e!JcG=OK&6|3{NFvbCZ}`&R`mLl<yDiLq;^XjK+kfm|<z=m)RYLW$aq#ib;Yr6$Osya8b7lS8|54!wzSSi=foItO7#k8hg!E=fkvi*z1L%M%c!0_(j!vb?~0L*@_3l<Mdwq7mx3c2YqY5O;yOjcJ>Geh)U?}PPO+_60|o7+W#Oaz=(g31xW+8Yv2xR_=GEdv5E3CLn?-KxpMPX$r-C;m{Qjj*BCpUnCGVxBt$zgDmm{??fC9=Sw_vw56o0UqH4#ocQ@+2Sca99jCuYe>TU+cWYMSk1qwaY$I?EZs`=<y1y#AI%kimlPgi~vhEe$RBd%bS<5PK29vtuU3OUhn{F4*oI99bvW&i$k6e{QaRqa{bP}g`dO3Og2qoYWEfR*T-TBZ)#&j0@H4nAno*&PjTuyPl%`?u|2yh?AJr&;VS{>fV>C)=LjiIJz}N3tUR#EAH!6yNw(#D_j5dJ%|n5#_@&7KyAX0$qRd**t40ktPzQZ3+ANSRxS){e^+QLp-S=7pk%`P9)|f%2$pGVU^@045N}@Zz1^;SzV3tA|vN4DI8I}^DL$28iH~+tS^i#>#R}K7g8}wBodulmNh=Jv$}VfI%dzt>uy=rSw_8_ImO_E6(O+5ZkMwLU1kB+X<Ej-1q%)C<u=UeiU~$A-|`iIha^il6_>OC3&TP-y3JBHHfl)L`DRwghitU`Iz&n^>~x(h&V1uQBB*IvEn!@I<!nF1h9%@rTOw<2CPSmqZJN&Hn>&oL=1F2X3dgV92r2o7hlmidU33tvvRE~E>p1YmZJ|bGiP<a;foxdgX6^>ns$th2azG#x1Sq8728ks8M8uWLGg}Ek@ykDZmVB2`31}(#E+qD>oIuOTo~KpywfIABOX9kGxj{dHUb0Dqo?=$MgwhF_UyNn;NhVq%eVJ-IBrNy5o);M&7iiGHMW{;wgpCjhsu~S30+X>oRLHJ3^mfn})eQ5@dR|xEuXLIwSy|MQmvx6IFYU2ZQc+&*Jz*{VTd1vpwM`|iJV@-+79xlzJX_}S<$8Vb(2zrU*=>?^_Cj1;zbLbgkeLh&tkA+bN7IiQEB&&t#obru$>KruTIb#NC9P=`h88SK>-lz58e%ZL>2hJ`wP}~@%kl^N=!j)rW)^jEH+(s(a^n-bQB+pF8DA_FC4irgOkWBV)IFc=V0b|9e;q3%(=JbFarw5s(t2@&2QI8^#Q~+SWQ$>3apgqY>s8w<XFELA<71_zEmt(lRVb~Xc3CB_xx*!w<(6C*5e{22b}^x4=l3OCUi3p6mBxBeJp5^QEp;#kDjigM6)PwpPspn=E_%QPEuNMx4y+AIm&0nQR9QT>R748{u$Fs^r1}5_YXz^b0{4C2;P)3;MG}>9&aSh~VvZ>%E?etW=j-{}duhCiWD~Z;Gi-6mRX|ljg8!Z*Ata@aPFQk29ZKmFicUMqtM1QJn#NDcWc+~DOWOe3IV*?)L2{Jh+a6BRBYymD8)cV#+me^6^8ZVj{P?lxSO0Cw#Lw^itPi;v>QoUEHpR$({D<@t8!N`Y_*R$yddexT_*X1;zonj!*^TeD*k3G;k^SYewrn@o`8zNIWPo^Zd}L$<c(lN@ECc7f46|Bv+S5AAE~=MloHsPi1KEW5z;wJgqCx}`w9qtA;6e*qwqCeg0xC$K0WTiVVFgQq1@7Il1usOf;e(86U;%>y9*!{3@Ir{wu>s)#;cPxK*KgwE1EX;c2u#LGY3v>(Z1o$}s+$+q&K6I|6mB9vCEBIu+wyi-mgPuCy*gDS3{8{9o^^YQiPJ+V;jSwgg*u%m6%$pwKk*HVrNpI#E$xM*VkC9{Uy_LOd8m*+%W)Jg^7A9%IUHSE@sjd$6q{x(e`3Ofr&7XJr<ZS43=jJcbx85Qs%%Gn5C=Ii?x4@CQdj9Tq+nfWV1W#Fpc&v`Sr=F(SXZPH0;9Yf1BJC^Hh8mDZ~_S!WY~DCZ(us_g9cS^;wdz(?pD!jcU4Rb&0=cus1D`S5mDSv{<$cex2W_r8^UA+06+i&gD?OjKu9DKiG*UgD(ZVAgbR|1&_txjEC^#XhZJJSAR+?;A}|mJ2mq!4m%SOVxC>GuDgZl<jz9?kC?#kBEFP)w{~gO4Br*I`m9o@E3O*M#%H}aCihqq#TH!r`H%683nU$C2O90L!s*zG%^Zz|=HO$U#V5ruWD>P|F`b=Uf0CsD2oS-3U9RTtgnGAOhKs$je)pF5h5^oh?515P+4{*v(x$MOkY*$2_sDakfzi^cR-oIe{a;G`@A&QSZFI7Q!7KgS@Xo(5VjYNp-HYMj1r|l07(2<(>$YyY{0GFRSPi&9U{ooKIpE25;4y=De_&6PebT4>jouXZPTJ+Yn%%KN3>Fa;64obje2R;<ut&?~v4f6J};v#^{{_q3^V<<LJxkO)yrYHbsxJ;HNn8v9E=G1f7R&zjs=V#f5HF;yAWogxa+oJieP5MplM-{&Hg!me<TC~UjkNX`89=V?+ysZ8<`hOD>nFfp=6cvhd<HlMYx58Ji6!=6LLB2taSo@+y`VC4~%HQ@+5KM|MKptJdkXbH%6~q8eLyxsZi0NFrLWT$bo@^odZRvaWU5ZJKJgETJHjJt$*;mi4omYd4V5UVevuar|ixDR{)>jGMP;Tc>y<R#TUvyi&R&s5XMJE1>a6c%9)=}!+giQkWwG~P!Y|E;04+&wi<l6{gLhq3%imjcw-8~agIyvb=#Y+(7hL8btbCf#hckXoViQ*Dp_Ecx*Hb2&7X{buQ0mC{r3CqeqOeThn#NZlyB}o12M_H~Lm+e&hfR==euWmvnVn?xV3WA0a_+SUb9fP%N3#=+}G|>4t+aL+9CV#ES*GzXG3;D`slAL~2T5^FsjLHg-Z}!(f<?dVdsll7oZk4T-7X)OmrHOUHuqnp<rbTr*-zr&<6L#Fn88SvOmmt!Lf8(SKOk)C`-k_}yNy0f<F-t=>m(c)*b8!q4>a&d>T<99qLb=y;I{tjl83W@+T`Ezwg%l$oA=GU-vN|bbzIK;h7+)2Jc>d4LhXM#>3%1DU^Rw%KI)Hq5@4$7^ckqHa@(N2Xt{!H*axjcjClm0$KC*Va$KW$`#|e`g*%O(oW!?{dgic~rFg@6yHBBoJJXw~54_-!mWAgnpMjB<vEr`?NGbhsGR5IBd@iYK?A|NpwF&@s}gAY70y>OdYkMzR~YYIlNjQ4?LA`D}w6oAa92Zk96SUHmpT?sB7mx9^{%3mAQ^TyEc99KP7_U!qNE2<QejGTy=3&Jo-GOX_tlqE*44hmc8N?^nWA-QmdYjB|I7Xhl^Q$~P~*_f%Bc*t2$C2**8veeUUyewXCK2-`lUionS@<|f6qnXK2kE&{4v-&g9v59l0Z3KSrodQ&fN{q?{%cpdvhA~F03e2Lc+O(!hTRuy^lePeSr79)^^eH$(-2T-uJ$LLKf>uAHod>TIzeQeG1s8usg(gV*MgM^(>csHF8y}%LH<Db9%UQg7H6o#B#Pq0d%PVduTW*S>hirEGBG2I#nSxzU!*;X+qnpczEO%Q9x8HRq!u}6~vh<vdy1la4wP0R$v?uT0iU(ChlSyDi{~B1Cb6xy}nU4o0N2>vqlDtgNy(Wl?FJ3lYTga81N1}Tn<cHV1a;jkF#-*ZEmtrahdlXOCLMQI|WAL%cfeGAX58`OaFQp9E@!#`v)8Z|*Fs5&i5*LYbBvQ}74hE-`3XNPEa{RCJlSl8;tgYd!WP*HP8~NQp5IBXIxc5R30gzC$2D<hF_^7vF`xYIM6tz`12w&XKP05wZKPk}060jd)gjCKDslp@d!If=UQW<0F{qDaF(3j~e^rwmN2N8P>X`9IA1SVcnM)713L<(noeC${9Yh@;O$I{tL7)!oRoLUwx!6ro}>}%_GVI`Ic(u{Pqd7SrJ<=v2^25Fiq!cL?STuK2y!16vAGD><jwPL}LBr-rV=4W-B*6PSmA-I@{<Hsh%<|E^HxWsiqVx2{$QZW(((-em}L4U$6g*{2Ja?(9R>ETk;8}S`KK)sh^7-!h&916tXl|KsyEKX9a?y0k}dSb+UDgX%(UcGC7fiRHjR|Q}h-&CCgxebKEXczF%VF3om+8V_ihb|pM#>G{HF2n7f0oOKtA`?%{{D=t0<l<@B;ny7J5sUmmPDE)Z-N>QTN0XzP^#?j7nj^o<7BESbc+sO(B$~qYp^?K|d^T~zm-?I2pTr5$9<X*-f*gXi*|=$udtzphhM`oe1B%+6>EHwubp6R9I7=CqUkh9L0tL0UIaG85f8-~x$H|A$^+neB+k=G5Pz~o<CO}k#GN3S_XCJC(ksvLdWakV9F&){^tfN@o1)If#3l^lDo2uG4>H_S;Y;1Gx8Zq3WSSB)^|2wu~69D|E@EEE644<X3@$HJe>A{k!>wm9lnPrBcEYL4#b7<TF!7f@W08UDZWpJ_CKh5t=+P$m$WGI}#VB3N}_nqoQ#H<r8JKq$)X>TEr;iy1Js346=AIRZ5&*3%8B{%4o)p>U_xI-(2=OUXW988Q}YYN^>u2sqvrDgd3L43pKlk1(xXP1u_kNXDusmfQrRym3rKk~l6lE`zs{nz9=-RvEdEP5T9(QyLbwlW%44yRj@xA8PUo@PDFt^U|2YU0|NHaj1ayHgvDw8+j{%0O72eh6Vy#MX!+*(8igG0dmxW{4H4gXP-OMn5axi|H~nvZ?Sc3NnW0_bj)>k#ZxME$QOg*2O`Ua!i=aMYMz~CNoa;K^a%(LQ<`qE-%@}NkgxFvo0RM`?S)<CA7GHe@g}2(y5uSj>1vZX(0}X8}LH-im)(9LkFJh($VdA5pl+d%CX)PJF3X$+YIww7HrVZc4LJ_z!Md)M%Jf%t*_VmG_i*`aY#pS;}A0WWeI>kR(g<P$2AY72{~5fVUnX`aoQjX*o*8jdGI+7OmJ?<oD1j&&!e#`F<FF&TrXv1c;W=cii74KLL9&%SbvxVTg_4gO`VHG1B+*;Kt*VH+&EvXD<Nkd{}{9`S_Q0oLi{G8;7wF$RN9|5i&;}9Kvrkn7&)V7iIRsPSTi`-Is4{H5Y^*=`aOe~>FKl(Hcl#ROa%I1dKD<7drXh54@bK!#FHU{F6~HE)A84wRez{c<eh*vpTBVf*Jgg1Vq_4*H*EzGxer=G6hQD_9~JsWcVJe`F*;x|Y^-Mb|K+>cIO1y>1al6mF8*h3TCykfI!)dXFa#!dq(G$6c=^$p-ub^yV<<(z6;~V@;wK`9s&ZN*rXk)C&S#Lksc`4tBEZcjks$9NWZDoQk31pF9*0+z`T;~THDOK>CUr;&l0}%IyX|)(1QpN9po>+az`+tF6H&vTXbF`JwG$$PuftFQq@#Tci>PfW3>R%VI5ybea_{>961m*5GeP035bBf}eCKs0D9{|ECznVYIpEMB8fr~3HHn>Q;~nZlk;z~VOOMlKlXlpFDTFZs{=r$J6VhA+*8D-wL{V75&PC(EEKF~JLf8=KNEb7BkN2$SfKr31ktmha+!)oa6iDM`U!w^X4FLd*DZju;bZ`db0Q&Zwy%*?IQ2k3jiR^EC7ag)|m!*5w0`uhattrEb83;HGvRt3ktlZC=v1t~w&6k@9zbY+PL;_9i*g#8xnMwh*;L(werm?BFV<IptyXw$3|7SDPM1*c(?l@hh3B`f51PDGF;Sw%NWD>8oMEMFt5lk$8;4(UMV?tNHK!In0$+FZ`pO7|Qt$_ED=|Y~h&BS&X6>>5;(9IBIZk&TxB+cDiZ_(i<Bo!pZDZVpm&L5f6IHVRw?bEbf(HsJdB&ZF*!GeO`z|`9SM&%xBAyxAi_jsrKGQc8k7GZv_RnA5rPiI+&sj;blKHkoW4AAFa`ZZ6i!HJiiR7<6*iD_EBuzr*pX6*Py$n@;QzQW}L0Aa(U4SiIzgZo*{y-?Zs^TWFQc`@}`(;;0Rvd&9%8m!!Bg2-`{9PL0Jr~yHkp&%Y2fk9Y>=o!jmTx1pxAO40}HWNsjU~9Jyc@rc}f!*Gho1a=RCrN);(V?dZTw+=HeogKX561)y=s2erv<vloDUSiyd<9mVgSv9Hr18^k82`1Ddgr?PIAbbVW%YDQz=z1ZH&?tG5`eWKd*~!OKtaDqa4YLYocdwNgOE>YiJ5k0q(i4CF~&+yz<LbC@}iZlaEh2n#Dty<rA6JV0usYOH#K$rwpx3y(a_ndZSB7>2Bx$icjyxkfRH{{0aWyq7(rI$6Cei0A7A4<O=Xly%;j#=t^bZD#j0Xb29y`+zJ?@(ATN;5r;x@UXmbHA5tHU;f8})HE9?c+V!_+0Iy1&1w70zm9O%SuI!!G|LnhR|rP;s6a)J4~O%61A4{4)Ro&O-V45evKGTcCdMyzs1yn&@236WuAxu=!lH<Bz<lGfHuF^!iIbvFjMI71SLcm$oU0|840V6U}40Di&G1|UILMvhB%F_dMekEH2;u%f<c>zsXno?dwot~EzjQf3pY4IJk!5JuM>DK(darD{C%O69k`c*4rdh=JM5xzNqgea`U=)*Tn|CLfOb#fU$pSH4`)tk#X;ZNFETC7%EcrtT%8AD4puVE_P${srO*%>h!28KVG#FjR}9=%y0#s@3;;;jVwzVGxme)u$-Ugjuo}U^yNWz>GlwIlrBkD<OSh@adNNjy;)0bbwG0Ip1g$-;PYa4G_XSCYT)r)-Y{!;fE<gG+MCY<;sX4`VLe>ID-b;E>na2)PG5yU=4~Np{lP0h3B&ii9|A@=CxYeRM5W@P_+F7C$=nKR(&2vYjM&l&Cz=O`WY?IOjcYv+67XW0Y081uD@Z>=Lptfkb3k7PoUxFn0YEAbR^1K+C=M)>FBl5J4YU+vxqV(S-sj5JLd93ghj1Q8th1=yv%i8vke_9Y5yhTG^_6*U&|!&AI#3XkW}PXIKog%!mL7oV!0pNxy~dBc<1X`#PjV;%=imPTR6vjk2$C0mqYqGCGU16C>&g~)0^$xgBaKHM3-Pjor3j|CG$;bev#Dx4!k`0O2UyU(vrmt{W%HwlLWD^b_fe-;**f|?%r^?$toiwe>aK#QC{4tNr4x?MD{)Pjg-HYm30-lA<WC5@#mK9^(Dcapl2j!8_xZMrkHfwS`ym{2$9FU)V>`aBdzGD?nV@dQHHJC0&>E{31?1P0+l5P76=P7ISCqB-r>2zGNiR3oOl}FD>2-WC_w7#oOLVIIcZqTXngOKh=+<;m6snkiev(aCwV4Oc|5`2U#v{{K*KU{!_1mq|7DSjH+n^kI@k8D#52%X5<w6+D}d<?a;{>(Ni3y*Y2^Sktq#!qfZgY48gdd>)CIWTk}Fms5?fD{m88vYIIoWOig_Dd(I4vmSnmj7fCLdU>OgClMva=^L;wiKK2Diu-aL+4q7JdE$lbk~1!6eR267bQl0#Rc$xVNazRxf%XIIq#vBgpg_p`w3ws-I0?iXR-I*yx;F^6$(5&Tc*w|iSt_;cSEe){lt_;Q)8`4m{q2irbA6~U`AGl|<y<$G_9fxiU5^In@n&RcUjTW){cY`=lH-p}1n^1tNB+yg|JeAW{j#Pw#=?KLinkr&BC4-Z5<!h?x&l6ZNkUeA`?QBAt=4sRGR7<l*lyuw5jG2zE?_2VoeN@7i%NhXYaP7}PA#Lo$2gI5s;EfLw-fbHhljSQ$<zcySb@afQS$RgmzV2?;#OrY_k_3M#zW{`xgrNxL-&$O!Dc}O_LZ##53JGMb7knXT+t^8J#oSPPoyDyIz4sLMt9a+x?1yF<L8(E9nZ%u@tzs8%UvLkqEdYX8n_h%5#_R2URnDy`#F9fwJrx};^M_<hN$G|mqB#FYiO*EMBg8sRYL6F@um1C*Y%mc6(#B&<DZMSTJ|3rW%gO{vZKy=p0elxKgsm~I?%i6S)S)t48i22~;Oo_mUBnnDTFxtplbxL^-j33P%DdAg<TdYQ(PMR>V->Uwid+?xqqn_83oHF_tN5S7{u^~PX9TQFkL#ufjIYH=xz6CwiC(vsDKKJ@xsZa)C7m|WKnV%b(1(eaqca7}=xQysh?J2Jjbnpk_3`1p9<>=UaqoD|cR^HEPBk<3FR`0>f<e}tAodN`FHetH$198QDe^#}Wlq@r6M<1i&%1WBlJ9W^tlx&{vPK9HU+=6!J#e^HhwoV2zxdZN{w!HF2X)mYDcyWpKGG%lBTByPRdE6NtcE5@X0-D0aH*)Ntk!oBBx@Vc4NB3^(sy|i5d!)qvu%!T5g*cO)h)7a$CoUG09mE^)oD8x{7yW>6HPp^h&vlEY$B*XERWsoBcR(5kVhdt&I<6AZDMdQ0#;uy=nN0`)3?=%y9VLHMZ0Wqthy<7!Azbtga8uK6BddFCt6+>Mf88+$86k6ftSnl0H+%3@b8RhwEy%=KPHSBoD+k0UXF(9kKQPuYLbtT3Q%Dq3nrVmxSsZ!6;`2~w>q&4SE~gfds9octMB}Sv8L{!sgK5qKo+bm`Q>T7VUYK(o^G{N%!<vE}%h_{ry#_+85>Q*tVoHK!S2b`(9cm&X11nq^yIe|Uayjn!Q?AxsQ7fbfAj?Z+T-RR}ZH#T}1Q!BY=r-sPLkf7zmHsL=&|*dd2Vu$RymHT4^?t#N(%s-@5?b14rdmm_W;vBAYFzVQA{oym$~b^v9<EeM5w;+4pzg3;a@p-Bv>to_7f1;9H%W63R8?UR=1M}7F|dM+=Fl30e{85PN|vbWJ8V8>xx-ou1Hqss`WG`~;Lz+=Jr!thFZqk_J58dnBbr_M-~KyK7i!kzAI1-Dut`3@=$`nZJy`$}Ta_w@ZUNe+bjM_Bt6L+$K(3C<$5K-smc%6H6|6UF#FqNjXvF@#NqwPj6;ivV#_wl0u@%25mgcQ{q?bsiEO30Vaw;XvtHZob8UmE#JCYtjN+_*Ozi`>$(N5MF;&*yf1vYQ4l{k`^UVVsZUgozP7Sg*UhSN^#m8OpvRP$7l7+Td6=P{Z}6hYAZ)s88n1LW=eI3pOlH-Av>e3QNCEdjGf%R{z;QoKODK5SOU141Kt@;cLjXS!s5%_I)WW{&vwP?2_W)h7?hVF}j9rV!+l1D}@zR5|_}IAsP~sLqs26p`m*CdwF#^Bf7h`g9fra@)IjzMfNj=B_-d94V)gTC2BTx#IRxBsqt7+0c$d-i@wn=ind)Lp|O}Y6?&Z%6tK<dY?R#94h(jJF>b$j4OPYm3`^AgIrm3UFt!cEIdvrSsL{6wq(&v!<K%z3Gg7($O7$(Az}m#pj*I-rD;10<r;QZ_<T<hV3CohRmIssFw{icDQM|M*sNK@XVu6CE#c#Ud||UCaFBmBQ-+0{xh+5pv3LGCXGFFKXNmao&&XdCE&A=5+M>{zYHe8CLzAusqaN<X3rsghE8;r8%ju;K*Oh};Medhp{D0}f1=3ju@fmNBKIM~d9diiI=`VD>|0v>mFzx*0eSSCIBh}d-G$mb+u%YL9IMYH1UmaLmISmr1Ng38iIv>|KLiG!pp>SO%B&s$gRv!+RCsI!X@>PTp2Eqmi5Q<p4qz*{Av=Dvd5J;1n6NZ15c&Y<@%qbw1TigevbrE=9PX%dMaozHqX<D_-9_1*y(#vLxbLz6Ao)|{=kaugK#LXyyAw#yexiCx{M^4H-c{4X<1RW_|M{DT_&#k3=L(|+qjs_Ax+&a)CjS`v3I`A0J9zru`;Aez-lX$=n&*!ztPaX6Py#e&d;EBpR&au5AuEt!0ZVM!#NG{9ay;#eAIbfV+I96p&*wuLDn!Jv_Cga`t$vz(0OTY)^8=p*0pFsgC4XWex_$e~?=c|jihv136SwqfkFniKRIeu8$Goq#<6!yT6w)+)3<Dn5gRxt~@{P8*|ZyoWV08c-f%t}H$Yvk)Lk`_?U!T+p7d}SLIMo=pVC<9w>Rc$nmLkRX&NOR>CD}AAdd-yjJIVKxI)5+yfleS2sj*c-O{i!1jEUsO2FC0<B#}{$Di(sF=jO_uSWkRAfQ{|SWOE7Jn{6!i&yY%y)v!1S+J9cN#s}n#85t3(5#~yEcbNybCHIomvu@~)S{FjJz3{g706U^+7K2+9l??*-(0aG&o;T}`{cCTf9ING$#Gmb=A(+nClYM>~gn0{S4j+tf-W-q*R=zSc$o85PBjueSeB@*%>Z0HIwd$e4E(VJ423+>06bpU4qXAmfY5-W8hJsc;o9kC{TSa%K}mtuB?l<3Y>NhV{FYo&DxYUdpvW`-IhJb>u15+AoNJHej_mnm*lCJ<r8*I(xp6^Z}i%$(`loaTE6!D+5P8cG*rC?I|rpR`Xa&lgs${c7<KiyZtbcjf;)jcKM8uYj0<3%XwhQ555j7&-Q{G}7Gtd#%K?Msp#qZ`H_uy!KdF{-ku)8H`7-?sPku{j;fuB;7z0aV;s_N-A0tYsCVbma=ViWf}koMe580X;2$$&~yb2Gg{h_f&X@?8WnD9$ou+Qp`)B9@16Fh)Y;NDJTnLCi%_Xz#3T-ZQvu^b)9c55I**6#1}w@XPN_Uy9O@XCV-fd~(T~WfMtG>7JrdK-#F+I+k(TI?j6qak_^`K;ZwbdmLRUv9<C@XjxZ-$8cJtFQ;v#?l7KFndppdH>9P7U0O3TlwWC4LjnTy9zMoj?1ESH3@9MdTCMiXC`kJTThsD_z@ctGI*nx6u)Q=N)l1B*>@!KqZmi%xW9w{qd2q}!Id!nS(2!IXN29GBUbzZy0p(e2UUVVhHajW8PtmtZ1Y^s(PA3Ts16K)b@Mbd+YI_X!&if-=lkS==%!gCS0b8H+ff2|3w@4-(m@T+stIk_@>+&xiVip*jITc>U1Q?H@Mt#MtFK?d|Z$9RoTVWK2#w7^u(a60XGB7K%XOALKf{79V%1)8`L3#aCh+*k|YJeQKJFG;c?wpe2Y58&q=g3>`(kF_CfDrR|02Ua(Nd5=Ke$^mtYy6zZL|!5=uVKw)*!I%+Dwf;nFuf!!!LSO+L{bo+#kOgfbeGHaSS<plfqKzj7Uev!(Jb46}P`<8y~{cG0p?VGmTWs~$#1sE5o3x{ihAO)p4k|S_vodk>(o(BOV=v%hY+;oNl+O$kv0G?I>bg(@*=s<eWU(+NRrXaQ{2bSwvb^3bZ&NaR%DYD(g#K8HP=NgFEFIbA|Et-bEFR7h-tz+UNJ03wN`h!}uerioxzRz!3mEbk#bDlA(nF22X=yL@tL2Fg^7%?8hBfm}jmcP-H+mNBl(R-ychVMu_oW1xAIFAR}WuBc!v~)OG8_1dlu|N~s<eJobBouJek|<V4c}CLV>Jm&eN`&oTT*vgER`FQb8$fK&vp*#-#{eUR8Z$l9C1|)}C%e@C1t<A6v!NzYcTOvx^#qO<x~rCx;8BIZz?){lpM|iqtx8k6OZtzJTKoW8@-IDn&UeNz`a6y=3FK`zDtxo(P18p~*SG9m1+g-Jn7;XR3)P*-=_}Q9wpDo+xD1zSw-c43Vz8h+A0@u#1eD(W8SU$yYp{e8A{6j5q=E9jle*VT&79j4Kgs4@XunVa^C5O6?-ZOzwiPGPjtBC=Hc1bnyXd->V+qq1sN8H%fdnz|5oL}YoJ*DVc6r-AKMM^m+va~7ie--QGcuMoLZFODsrt}+h`n0{wflEQDgf%mPxHvh-}O|S&h<d1lA@HF<uOM&hROy6Di0O8dRaUoZbQAzl&A`L#(Q_#!cSbJm`>9r<xyyTjT>y}aWnBBBT`F`rqDK|SUR{+#YAR=pO?azHFIADofWHhw$_UJB>k;1LEfROkK}%vwz<_h*FoT<LtB<zp61P?0Kn%{3^31an2<9zIjveVwpg)1#ri9pq#mqOzshL*=M6M!J1qnnp#~mc45N}I)L$fVkWOIh)kx;!bQ7v(w0Ea8ox2?x6{ecjrPCl+4W>HWj}A2sMk#+uj?IF-|KFd#F#ruR6pye{ejNNzaN2-a1T?FE!q$E@+hrX^<e&r6N-)eoFhT8PcpP({;enmLm^Bw6>3<xcXJ{PZmI%wxxz>gN2LbNhUA9RDGxSIUo{pzt5XXMI{%#waIofb1kqvU;+3&U%2^3<{WcD8C!fS$_bU9iKm6X4FS^J&NAl()O@MWfvAgQQ#1i-bW_kx5>-eQTp<w`mEC@uhu>dmtX3WtWbv=_b!7W>Tp1_qyHVXLg0Yo#*=Td&3GB+odTGxo%L1I6e*mU!=p;i@*5$;)+i+ET{vK@3DFHbVr%u*g7rdWS7SIpbkaX(^TD$Jy-Hb#5&WIa8$>#1++c%_9Gwf#q*wmx=;?6q;Ezpp=+GFoD%NakZgH9~R&f#0l`DD5QxwwW_FxMPTFRhvI8kK3sf^^i9Ov3U-Am0tA#1WKWTEV#HfHtuhx!B7~*PN`wrYE(W`d25?C5*RWtQ|61OC`mFQF8%i|gpDGPXWhj3T&+P8dIy?1hhr;I%t|7!+Zu<Wl#T-jfgt{O|7O_&<aG$%YUU)z(1Cv-i7(*b)3I2Y-stk4hYsY4KoQK}9mv*rPGz)b5)#pxn4pYB|UL3&HP)|)q1J8^fh8FjYH^$T<Z8t)g&bg(&5t`?Fgii{+kdl$JHox{i$X?V0lB+yRz&Y0ScvVe8nbsWd)OxG|EWsypWc;giDUghuqk^`}fZn<ohKvm8djWoNFwT-|bBq$p5F5ga<G$KAT+CHv#pR9-?ta6ECURQ2)V{qN7H5K@{+_n9O^=*0{$;@}6E=Q|<pEu&jP%H;Ty3!%d}20C@Cycd4mg>k-4l~?#CYQ5Q|QjNl2M5pC7_Qt=4W)p$IntTvwANIm?vv`=2tMj$3XsGDrFS=oOa1+*L!2bc5V!VhA_ZtLD0a#!e_YJY|;n25CfL%-)fz{(E$ufkgayZS>MimtI3L5nhCI_+|qb8L0<^+;%RP^)M?-F{B^l<5db!Pz)i2jnLvLT;g1=W%B+wYJdlqPu6;>GF)KTTlo340blPa?TD`qAosd8*8gN+W(&q4u!h_K?CF)cc46r(<_B?z6->LU3gjDrE6y;NJn1p#s2#$480phUn%fM5gIdI^dfjMTa<USxA0+BQ~q(wm{vizM$wNE<@DPO^!vKVJ-MOEaY33W8L4XxwmA7~|TK(1nQ!TndkMbUqUz}BxwE^*6v=rH$wJ~L6;N06A#97=8(O{VnFxDvpb{*PZ{y?Oxw?Pu*^{FyG~Agw+0$3mSBLwreGYmM;a-QYeQ*dgih@%vjVvb*U*wk0mDmO(z;y`=K+;Q-s?i@s$5#<_z^PH-&xi_uPBBAU5YJ+skpg-g`2EM{DM0T^o~VKx~GHfSyD^Sc2n%C$6CfUG_r0e*4q?}qCf>O#=O9#%($7*m|O3oW@zG*=%Lc_A_9HzedJ2JS*m^WAI-@{@>YRAQ~7J#2;Bp2h+=LnQ6UD_bU}08*FIKn-l%e)~@NytA;Cc}g$z!=i$u>-BsGmZxDb|2d(=OWJTvY;`aZOfa-IS<7Ww3dzc0D+}!cpYKRfL3Y`M7y4Zx^pL<~wOC-9t?@f5RDUFR5g|iZ>i7J89%mn|1DHtm5U9pVqJ^#wi2#CBDMrH|>j_Oxga{jGC;yFfI#%<apJru;-8fTO_>%gUbRe_kI>oGBqIp}zB97P?fa8DsN)py$d#K~jk1heM(Nx9D;<@}*!+3s+2);i-7rKJ5Y@NLrDr9E5XmG%imjv)7x-39Bb$t3J*6H1iMK2QpS=mw6d&n5fi6jvUZq=Gzt9~NRd8w^~Ig1QgpE~j98%#VO4gz{LYj83U{1uy0O<fa$M)<$T*F?;iX$12y<s7UEoKayUSvk@zj6l^wfnt@VR^!xX=Vl)I2#OiVe9-aPRbcC~DGKB<$0}03t)~Dvic<o&KE`H|rI@5V)Ul$EQZ^9Ce0{eklSgFrEeqU*2|r|v^In3kaD5PJd@Dl-UgrYh5#rBUl!Q)Xe`oB*^y-Z>#1D=RuOW%+7y1ZPb>ly&w4!itQNen5*g%|J@jlnr-@x&{aM0NuZDWJ6H+|R=vU1omz@pv`gLB7YtchxB8l@Mph+&;U=O<nAsCHARSEh=jVc2jqHex24uOUcUO)X}GG4MRWtN{S~j6`EBY}!wZiWfgW)R~QG%Hjxc@zl(A>04t5yw^(G*XYtN6F>!^3mIy#)lz+>^7^k`bot1C!pJNp2zCGnO0Ku3-+Xjcqp&pR7q|{>aSNV9#H!{wyK~bv)j#Ikh-dXC`;Gy(zZ}kicTY&!|IK<>_?~l4V8tneW$D7pS4K-$DNGWa2+^*sr(H*C$ZPXj(~21gO)-?bHrG)GSMBj@w+5Wq2>>vm&OCtV>ElMo@;xoG0VvvKGN7Fb3e~SNKJNSx_YGVxV^^+9h;mh-JA}g+-sgV`5Kw|O=y^Cqb2@7Q(~3v&qyr*DyfFDF=)Lgr1aP?MEzH{E5{1{paD?U+m-U(H6xauP_Me;nCXPHLHv83=ULaKRzh%SkYco>we?lGTo=^h*1%P$&w}JSe$~m1@$!MY6PF*Pu4a9Y~9BG>Du)ifZ*J=Kh50w0}5z=P|qrEd7F2~0TTA>kVXWmr*tN)0LJ@@=@v&Rik{1JNHIFW^8(O@|(+7~rv2#M_DnUMvtY?+e|69AtW`X1yb<X}-Vr8aA3gJiG%_Db}^lM5QgawIo`H(b{G3Ls5iz8ZuA+;led9Tl-CsN8YcXIGcQ+bpQET0E>~bs>^-2lZV8plB}Um5q{@&yw;x`S4#z!@i=n#m%lVfCRH|0v6c@$s%^3m=fYXJN4$YAdZz#2crh5C{anA+SR0dv`}XYd?jc%azG~NSit(ri!CnMl$y6@DM9rO*1Yf)O5xH#_Qo{>>k|>W0!DO*Nq*h848*t^uNnPG3~1rahbJ()VRlcm43<^H7_|-%%+qC5)H)}HI8Z{{+Q<dFmJN!SF?tIT0?4+k?W$!UmMLAXXk}cH+-}L%c=?nkYc;(fj(;C38RT_w#gNfTbOwo~Vuh~E&=4~-Gy#{N;yfO6{-Aw|o40s;)n+|+U5f+h*q?RChla-`)tEV(_?Q8D>qQu=yy1^OgU1{A30$;TM`syG+%+JMOyWo)+!EeaZg+<KpuvF&rEimX*ysW~>cT_hI9`<;2Jq17uvV{=0(`X%fgP`Qp>EeWfAfZ#(BLJD&tjlt_P!V_G*;|dK&0qfCsuSwgE9>FqbSm_KQzyz!F<3iEQrS>lAHa^^?8i-T4q^lyyEP7ntOh!f;PeJf_+!8g&x2X2gKl;er*k+ZVg7*eNPIKb|RxFKQ$_6))eUn!Ge0nbuA%%B=r_sHh}EhqWcqE2-POnK?GmtRP!&kd;~g*H{`~W<debf)Sv|VR2>p_!VSa<?$9w#$!1oB-AswM_|z$iK#N|%DY-cW@<^+*3EOoN-1U<s0cQ}6kg7lFy{}rbrb6fu$SQX62sJ2<<odFaVGsfUX-we$VdYI5?x(^;cIDEL{|3g=V8CQjd~8qv_29X{Qz=gXXgNCc@3b**vcMDuuk&86g$O?_q!)-BfTur1-n=Gdpu8_}&iwbq?hO!)ZZNV2YWg%m>2mQsmE9Lk)#)bS=hp!9Qc@n2f(eu_mTot4`6d_U{|nNV*&fg#7dSl9HGl&{a8}p)@Rg&*pbsMwnEwv%!chq$xI|Ma{b-%h$9z(yHBd@Zj7I}sSQ2)Xj6L%UesgfFpYjF1nTD4DYRpP<Dne>gWCmi7w$Z|=fAWC9uLQIam+kvgL}&mKm*ZO7+=!u^YeNavkXZPI9(iINt2~i8VmdJdW|Z5(Y7FM*Wvss>0(0MQffl0eO-l`>0w0-pd%p!Npi+wPV1I4Lvq)*|4~APY8k{lE6zJ{>*NmVj4c)@(s4la*WAsmKf~kVoMv$BM@Ocdby6t&lNOrh5pWM<Q=WbtHgKgp!rx$L)IXDY*hU<65%sSI>sg->7kFH$?Ax<%Reg+JEKW{zq<d)})*=m*XGrwE`0MQVRQiI1o-G0Xc*WJ%P0mkDo%qZYT*f&_f8q;u8y5k+WfV3+)F;Yn0HV``Ai`ll#rPj}{UKJur#209dpXGQujD}7ui1MP53)j{;GO)c7+Z3VBG}PL6`eA`vSy76|`H8No*n8aktD$21^kXi7xyR2RsNB`#(vXNpq+(R=!BG~`t@VP~#ZFY8*)Jn1*-(P>e?7z3#!5WF*(>S5P@Yif6`ZbcQknupRMwCbp7s9BQuKF_S@z7rRdk&J=f~42!mLY!>g7g`d=&6P`B1@TEFTS^abO{oQGVYVmY3bof?IbF@y15a1#)B^b@ZMDh95r}vOov8oEiwYnmgDyS?z-YRvHA0<53$iltUWdLaf+{cq_p^+TN{peg2(I!p@d__T?m$Yda|-3Tf&6gTwvbjK&h&i#%uGRvkf|VFbAZl62=Rc8~hKV@iMG`8ZF0%(z6>0W2xw7-tr9c|5#cwnn+KJ*oCw<@no%xrf5em3uuS+p94YO-f|CJb@7TT6+QTy;N)?o9Ww9;2>3Ki3eq|>F`s(YxDu@)x{*vvRmHj;w&p8RZktrz)Ue`WY5W+>s8jr5rc&kFkm_l<I#~}@y6k`j~}HO6+{+B(N^!)SMJ+1BSt2|$abK|dM3vN<73>Xl8B7V6mw$P-rudoxkXfyyzWc2T}Te!1USO=Z3xdd$YIjkSxTKvH2M^xqm(_sFDENebo%QD7#h)LI0x=1la@86rKz%jVSyGG6Ej^LLb-?_P$3bcujYb{V2MNC+_m|<zSMWn8AVsdTWSCn4?zWnINJ}nO;1p1KVd3ab?X|9B<4VTECPwK!AKtY)kJqehSmhx@undjzm%Ypv$(=uXPBHL$X>Gm1Us;YR%&fskbp_MOv)pI+AqUPJ&|%T!VJ{&Oh9c2!ddl)+KyMN(8z7xjkal~^`)E&;o7@H_1(b~2wM#4kQ-e+ob0IO<=22RiU0*m_Oi~*P~NeMX3FkbIQ^-5R`A>EJ&;Clq=aJ*L|yc0a^u`b>2XZeM&46CVbWX7eFI26NrWHvybuU6=qm_id=|}D<bbJtJRrpBQ5m{TdX%6Ftps3O`9m>Rk}*qtp-1#En%bG&P;QnrSMPp0ugxOJrg)%D*IVG8SnaX@YJ3eu9_QsE`Ru%QmE8{RmT0RSO5qCV<DmAmCFj^={Lvcc)V_4f10r&j3?Yc$f~<hMF=ODKV~C4vXBwe&FmX(TXOqki!4rNEdJ}z)*e}{o7T|#_Px}LzfCAYz7R-D(djQmV$3?Tpt?PSbemheCuizB#T@-37R-;Tn^1?<V!pEtMBD2Nz%9sati<hmA(rQ3WGDiU=%rd3qDqy)d0XpM?#zJsGWh!~ezB0_N=>x9Y@|aiCRanYyuEi+U>q>6##mJP9w#8f;o!pt3RrCqvVt<apAi@$inmOz=<)2jx!<3>>+w4ut8)%~~17;dcEeFfoc^bj1OWoHGvck*AHFf*nPR)45qYJ@UdIJ~Cy2tExVHhV0!$_R|=378tHRXc7xJu-XHH|a`_!_E^%Kxdwb(fD=KRod-Q-Y`&;0X~<YC`Tsy$-nJ30houcqR}$_=uvwZ*mm|T-@KZIf4}ckMIhrYhfmE5uPF_G}!zh2M>Q{Gz2=4X#Q`+V57r;qq}b(<GayT)`^C{9%VuigKwj<S3_pq#b$1`_!tNh1J)-Xg;z>qqr;ucKDZY;iE%D=uJs8?HCD2PamO6dXNrXj)>sxdE*C?ty2H+FlZbXm&sBJn4-KNS0Rr|Tm0iQ+Q^UaLlW)HAxeE?l5_EIIsLek~c_NUnsR59vIV~%3EzgjzG~3r94Lk?M{|DFI0FucMNNmmPs+q7Z%XKuyVs(%%)JB(BjOsK4nCTG5Gjy=?f)9Ji*oPcy=j^2rxgp!Sufc)@MOJO+fds|<13rYG*ZZL03VQE8f;KpMA8YauA~6`0dx#ipkoZqWFk>*?)ynHnNuZOc4k&zl8FHSfh#+5vrC43fT9D)32MFgiOC8dN_WA$7-LcH9UbRwn)StB>I=3-0fh30E7y)8l1usqQl(q4~JJPas2F}%a0ZJb2h*2bsYb-iW3>DWIN2|2%KSZ>4s|>P87kY`}WpJ8m8=6&Sd@O9`O{bY8xyv#@y7_ebBo-}*1H0iXznyx6QtvbuD*`m^a88pzVn9L#<I;y<V?4EW%3YoZRCuB#Z0~88>R~4f9XE)Pyp*W*6Ohy=!dZ#AQt({wD1fm$T!%YNK%|$`<i1yuB}u-bm_TH!I8c_^FE;xbeK-_?*H%wD^ru>SxfR|qJRNcVxSS~ZTMmoPZ;j$J&Layt3<F@|&j@{}?ppR#n~!5>^_tqbeLNoI&(eeb{5-3d**y!r)q}G;NnE)VG7B^@OI6JFt9&WP4N1K;y|V3B0>pILIE)BQ9p0xxDWe+|f8Cioe7Tc~2Ypu$j3NJEDIq3K(2^$oV$0NNVGn2eT>M%QoFU3uk$qzgea+5qgaX8y=E`YG*GxsGZ0puX%5qKmaMrJg)}Z7sIUDJn`8&-PHDImjwq_%j=kyS3x!nIYf1-JUBzJ-bMwuE}QN}Sb=Id)>e=AiF21%3r?<+5$=~;)3OX8982!9>f{_{dW{CP|Dyw79BLACN87fjUcMu8Mf`3=Sdi2&I)j>!-zFL74516uVmu8<RE*L7r(a?G@}p2ASX-G9m9m<(yBA0UnV^cEFGUD6_5>Q>EnT;QrUzd{^hovsl!0dWD&`TdOCIh0$%9%m?h3;P>9fWGUMQQrALtDrC0oqvl%<ize*M8u+vf-T=%j-s1(;|rU>Z<?(lwxR44?t(u}ZQUhsD8K{O5>U`ujnxL8GXzt-41E-bI>>1pk`Im$I>}XtB&V3<N&#^%NiTLKFT#b7Vh+E-w$C<nYIFM`tkh_H!)UZau{FXjj}}&hSrEY|-yA&tz;nv3gHr-XpaPh7cGP6;SBps=PYpZD+0Kq08D69A9W|+?yIvy_Ei+omAYI#=K!z?oFY<+_odNE`@n@fAiX?wN&yL4=YnJO}7fQ*!fQ;Kfj_w`A0FkarW52ZVLyq_V#{y{c7ZLzZORV5agPUc2P13EYdQR-W<km6#DTv?>hqFYmH$zU6M3J}&fOMTmd61Dt<s+XgN$sfB9L}*2EUgrdoT#zBB|lCQtSOhYm%GES(QJMqz9u$j2ERp0gq_fJm{Z79yILin0l+;+4mfa~><XpN_R668K@(!d*$`(eKBB@9iRY0dEP`5prrZwNMWlU@dvT7^GIKFuQ5bYvKpZ&rA;L@<jXwiVnPBH<VNL`4egA&(P8dWWmCdEZwMNd}Q`kG6@D09BCfSUGfzKtVUqI$MgWV2t`jex_SuMKT3|l0y<?7^mG`&@Q5Jy?u^@PS*OyA!)Meuo5li?gLmX;<greP$Qlw>6B;3+}P6L5=^@P|4UDrJT9b!(zcE2xYVoj+Q`P}c?Dj55N*lgRuPvkD{=9^y3|dzFVrS6IeX_lU8cLD+}Ik}+9WBWflrZ>EEeho4q^{6JaE=etvs=EF}5VIDk~aCyHJvya(~<Q>{atJt)Cq8;sHS0M9<6#%5jab$Ub!<*_Q^;oyP0+Bpuv)qX7lf<4)^3X+&KKaq0;u8|PZ`NofN^NsLOZ$rZ%CkGERt8^Bp{GVJU8!kG7N&CfU2)!gWa$?)D7+EE@3!5!Xw8t`RWgA`%_jQ=>F=;vl4L!Ra%2r=m#)48*iHr*9XuG8vp8uVd{xD{8`j&e7ym^1W$6bv`K-Iuk+>XubD<ik6kBa5)?pG<8M3DZBtrC!Waw9@Qx&E;&^^TfOE<IdlMf`?j^x+Ya%`~|2B2Hm+}Yiw5P&@y51s9ijqGaO-7vl{6Jpu}HK~G)JG&wvFXP!O!)<IsHhgj+E`gxhYfG6;1L{rolwb)^VYW26e~L>3XPTi7IL|t@Oii7^UKD{?oLvU?V%M`*eMg1Vdw1(<#sQl;E>5y8I!<hF97a9zssS2hFjKo@qM;@1>uff}=>(&nRy=pRWG>%>>sXPgOH1=9C2_nC>Z1?s0YsplcM=)xbub^e&ygkLQbMl)U_w$r&7UkeqUmikm%9~oJE8;L&nPpLR(aW!Zr(VY<4(+O^}iV{kQ@x_=Y5>>#%qfi+;6xq*k`CbFV|9wF})Pl)EuHhIn+!vV1s^?+1IR!A-Gp$`qN5M>#b{QjU;AbB4e@>UzIERjJ<);qetGt4CaJilC4&!WgS#@2htzvM7sA?u6=}<O9NV=gyN?T8!E=OLIatCEvE$j$gfKOW@R0jr13|rOKvJh|3CxuB8sIgU?`GUcnAWCxW)!2gmOWBF%x|W$at=1yu+^%14`ukNQ~7E{zBp1-FP3k{4%k6vetU1<x&?h)|p{M3^}C8^YGG(uV)pF^Kl30th)tR8hpl~l9o)0Vk`whBLqR85hRvaCpzJ{&EbQIz6N(}X)rK6c?~%8b;FWkV`eM}Nh@4H=y<Wp{18GUV=|U+bdFje9E4GTOre<QILQZLY4gq!XC`YT@XjDI(|vCI1VfX`Vpy}xHOboUMFH?Q0Qc`lVLl<ZrsHW@C`F%I+JJ<pDR33L#y(~Y!InS2S!xNf;-wV|$ATPCLdpbS*bD5Y3I==<yF6|B3V3dcI5u{OWmphhzoL>pR&0+2o*aIf5p&x|C2G*S;RKTF0L$cePS43Yb812`P{!#bS<5pQnMcUv2K-@~SA@+;yN3v5FIjO><mJ(7X-H<9ub@Z;d?jy_RKY@_iw<fb4ryqpkt!L?idXwo<Krq7?)&niW^`_)8sg68Qt$K0{S|esT-}7lLi~NP<}Tzp9v=j?Cm4|wQ!Gll)OPe;o4t++jG9iv8QfXkL!}O!v{gW$ihQZw->-UJFP@No*W$blRrx}3?97EzE>6VC1qAS@{!?~IYLnKOx`MXoqiRA%dscGK%WI8xBQ#Fj=0-Ga7;+scX^IMT(+g4<%EQP>It;UPe|{y|L9^D<#qKTIeI(3?sWBQ+z{H#}fcA5oE(pBfLNMX~U^1B7Lm!ZP$@2OVXyi=j|9}buMm1IYEtOi2iMq(fWEeeZuBRbODp_jm7_SUFc4A)URd#70Z?hG=pd8<w?t41qH1S9^Zw2amt-!FWP?{9eC&8PZ%LiDDND$cU%5``*)>m{IOfJ{k5k0NIi5X?uNHA2!s=6>?<lF`{{_em_zyH+D=N{Ey0-0fJwPHz!mRg==!;~g(5KWzxjULe}SO^TRwU%HqlXfL@nmpQX^+b?|gMIHGKxd!GY<$=NH_OG(-BgNK;0?UieDOv@^buDMRd}UqG>B8-<+-VsU#nv#h|8$88EXTOGARB$4OfSX@+BKu>=tm%;zlXnzYk1^FwC%*$?2`GB#UoPCJ8f}(So?w3Dtg+Vhke;l3ga76#A%LTa)l8HnAna^IaBBnpI~fIgC*52unXVR!Mm=9b-c|<16qNzeM$L<=G^JF*BTo9^{8qwlyYi@;vl$kA5MBP5Qk;m)Xc$@m9?-p5P8&c@I49@K8F=g$+Q>Ya0Ng<q`<Y!j?2Mk8MT`XPle8;>n;p$}>dj@*p?EkC6ff5IdE?=8ci`*s#kk>?#ofSYsC4;iyow!)!`@Rv|ei#IC0sY%U0-2}GT~TrMs{$nUi}tT^7PxR_#6ZxAh(ZI*p_tZdnFB0jZ3sgmQXv`@mY-Tzyy@2APb<2?O~efWoeN*S>LytLW3r3A?(S<bFxG53RUM&bTKG1TP{kUSu6rcvizZomd1IjU{JxODWw7hyk+`5coh8HlgTE7cWC!kWqs-_2iT)In(@H204i;;=timHyK!3x4ZO8mFXPU4NAn><5D%7U4cMF#^nYp~_MopZrOV#H2lpHaPjGD5pd&dsV_td1Rpw3phX@lZb%nd%3E|!4xP_jc}ztARQKxYsY%Hvf?K0oH?ukZ|PV!rN51B`cUjycsem-oCrZ50L&OeGiop50m-(`kpytnM6^I_LH<2eNxGUDCCt#?X-uDy^o$x@&iza*6>N#pWW;Xzn10<1H`8(<#ZIWX$ZgQ^085a*iq{5k|5w#~(wln~<%zhtk=Ij`zIf{9HBC$(xl6Q0g|Jv?(rMqyF0S^Fi~o|qnWMR+`LG=@5JGdwo4?lGcdM{d+(9}FRTvLJLQyeT1qn}4F7wVvK__x3ut5$e2-PIT>@47R8(o?YjJSRp0HeVdFJ|_{-^<1N0Gt`q2xOFtF0GeZhwO1h#NN^U1^Y^5jW9bRW#$LOG24oa*2FS3?s+$#-}@==FwJ`?t>IAFV1T}aY=V@;bOnlFoU;b>?RUV<n-i<0Gt8-I_!C78R1daO>wYUCo=8#huDEGNU6MiWT>oc5(WM$)*E{06K5ItBwa=I3)FJnXDE5{5f}F(1>jxr>;)vnsXN+DfolA+F9O0pcE_e%7lEQ%ud#N^cQg^h%6~ys`9jR@EGHo-3+vghQ=Ay$0si`o@Jj4x@6x<j>-yEmyH`&9qVgx1%`0_Yqxm{Zj=GDG~wr?@3dQ>+N{YfzRK#&Lp_jh!jmkgVxKw84=cWG%mRKO8R%Nm!X;K^hw#MGR5XEr%lih`}{rfw!eSN}Y#N;m^nRajP0s@f@3DC|{4Fs=JQp9QU7$!fApv>5Z4=t}Y>^g*TVJAW(YmxthguvjTxio#P<tz7~_M;XEzV$-Q`9FcxCteNt=F_KeYL1sj1d=;v_CHZW^k17BHXpBi)SiUm(Bc^%v*Ms_?IIe6t1*;TV@giY;1O^z;W|63$XVHHip7&D2I)Y}`<!fHL+6NF%qGH>2R9Ad|MYKp=z%1^-DIBo8l2R^2Fy+g8j@-trm^Sz^K{t+XZ+u7E)jOL|7~O9}94rC_awammq;CWRg=(!=iCHsfLU5VO)(>Q7RpV9<D(T*ldpV7JIIdeeEC@Hn(QPAPp?$~4Fc6{R_OA!h5AACmq3OSwA1<I<(5URvcn!SDU_AE#o<iAZ6stJOtVFbwAc_wTz!07R>#U|mg`IJ5fc)GW!FK1^7Cbd>i$*Y4L%)`*L+SPpb36muVvhQD&>=~;DlxHWws{L|#Tl#nr1a;k%nLg40X!itFnXfL_Gs<d8Zkd$7N4t;NiRqwxk?b9BtGww*eqPEk+2RW0Jt`+=iX3_lT<AKi?hX~;rB(qPk^DtHQB7Yk9ga#Y9wa4u*ToeY~hyTaw3Pew#5ZP0K#;-?KVzH|E7DI>EoNXv_Xq(#pV-B*GwU&p&3``C&qSY(?%h(%SCBq^5bV!=F)@sMHycCTEcW0s8Bc8j*gGXbL&8{wmA>9is?;jSxeb=FH-?bHYQ>qkNQl}@;bh4l%Y7qiU_B192gwY_^F@goUKGE!$X%>^lZ{|SrKN2N;_v>-=REdQu0je?y`;4ci|W_04f3rb>Rs*^9nWM^)J~mSb(qva|ZUe3c~@{TShp@!``i`A7sr&N#hjl91RDteKF1Q8SPCoB#Gb_#^+inczsHC{<i$0Rm_897hg)~(i*&5S-gMS{|K))OSD`CsncJ44}3P-I%m|NT;s3=R-bXDi!@aP+YSX2dSDr**;m&M59~aUYb`7k@Mz7TXD`GD>|}==lXfsNjX3!lo83$T&*n8+_GR`-rIZ}{($NEEH&v#-nQw#l#>Zd71scFM=>h)}3d4$sq{=c?RYmnj^#!KtS;YpyP!Xcxg`Z5)RQMhjzMiv`4wXmjJy0<LYKyA6_FN_Y;jWEfd=*St`zg28!#wre8xS&FIi&u9VX!EKxNjab@_R)fqstg~%Ga}O1CQn}l9@IGikkY=kMLUkey*1fv9U#N5Yn)<5WDagM~y5b>GesLHw1gcHZ+_$*|PbdHtDuR2KY`Zz$?l%G`alcg&LvCRN0|nEEORJn8eO=T;P3ed+)alLURwSw(9W)*r?AVe}9>7_u#^Pu4X+NDp&(>jKdq9RfLyusuVI19LCf51V`ub@HCSSaf#JKpzKzKG=9_Rex~uz<z0roOT4}azqpeCL^3)K_@L$dI(`Xz1AwO9CK2_gFW#)tGAAk2^r-YuGs5MWgBiGea4b-|C%`Va?Z!XJkH+rX!owe?NaNCO*wb2Ru~wNUzLBE>Jk!OE%9%YWERCbFg2BL|q9u|1W3$oca9-Gu5W{~+GA?}mYsT2HcP2B9FFOuq<eskFctR>}BdDl5wxOc|7&ob56E}eFtU#o2040iUfy)_WiWuf~kpJ@SHqj9|{*&xJ)Cd1}8h!d(xf_R6<=;xpF<TT>m<%*d<om77?r<t6D#p9mU{rNjHp?~d9nvp8v*sFOdSnoPZlroW#TTH+g@?eh(0r0x3l|vd4s{Z5;+@^%EW0<{q_(Uc3skrPTA@fELf{ss4KU2$#JHQGRCA^n_k@LtxL&Z<sU{gs-O3M47%kA+)ciqxFc3u?@u(T72U%L#n=7_=QX?5j6EVgHVT2ds0p$Vn0Vj9mwR>p|cUUPcX%0?jCE7G*5ox!$^m;h@q<yt~JH1)68K<|5uYCwJ4`duPa9N<BB>@5!11l;iC?_l~Gc8$bU5do2aI#Gz&AvKLu67jf9c>j?`J3ck{`MY}KCz#boAMROS)`~tSL(cCY1;1`66?w_$Fm7}FEwyP@AD6g_j&Ne-z(zBj|n+kzntm&U@Rgkbi%*ZDxGc?%VP1p?rJG<t)^je1|)~~a99H2B$2UneXC^2jzY;hV2)v!Zy#-Qt|039)<@AFlv}G+p5?S=DHg>CNb!AGLUqmcU1RCLZT#^w{Y_&X1@{kmw@Pd~3Yn9Biu7|Lc5#khuG;F@kRy`^i5f?$w(#ai@0Xy30cU;hKGDoGXYp=zedq<}o~M1<r)V!M!_XG{XlCM8aa{kr%KUDZNC+?Dl&fyyM}EIru71<jwT)N*mn`5Mh}Bouy{mnt%2k=eH)oHb5GdmM*`B<9f9|^e(3-Q;$0tz<$4fb8p~gn!`CL2!%7GS?>tD?glp@uHpw~Dl<e$As-wg_dLZMJOCet=~XuclPN8oZ8N_i!k6OCtrIOk+JsZ;`3pZme?3RKZfN2OGb1M(5bYf*X1tAOQgqj=twaBN1Un;7E<+S+QhcDh}swdVhySJI?bz7OMn=kkJ*s%6qG)|W|xeWTHwU^;m|l}c%w7<&&RFk-;gi53I9g;c_5IM(ehr#Rse52#UMV`u3YY+)l47^QZC)@Z~6K@bK_Ab}@BCG_+Ril8iV^V$GvdE4YcFVm<=sBYuP?NoJiM}?`}+p3hxrLvfHpY6WbeZM^qmTXZ81gg-2LO~nPbLm7G>y)ZMDosz7wOTkzobtRyfL!@z$;qmxrsuWVM~de^Coyb1H3s1ErgMJl)+?s3agv+wEfOqjD_-rTTZw<pPK}M&gu6#m=P{OBbyG)kFA1?h=oDlB?OyEL_QP|0K=N7R`_}Wk-f9i;!GTDQ=>f<HJTYLf9zRRx{N9cE&kSR=@ff4YL!OOSn`~|cEeBS1#wj*q{JGnQGr_^62Q0~PO`xB^_EiZ`w-I~PC@5bO|2@_%W|?j6dia4+d8Lo__Qvt@=c@JfZjx-h!A^XQKSsA*YrN8s|7+D*EFREz81aFXz*~!EoFG#CGp^v3P345!c5eya-Y*oiDz`M*s*41wSSH0ulF=k;&GdWg0n;R>DZ@xEC_dqBt4dxhbujHr`O~yf$W|hay`mhoB~XZfq7b(O3re;PjR?bL1AiZ9+U0Bqf3v3PL7DAMh?K&IQDNAlgnUVe-M9B=v&*?`X3~y?m;qlCVubng9ksuc%toKjxtVNJ2-RgYUF;x@HlD1rwd$LI&1h4T0DF{0jap^WB?L{L9JH<cI+3HXm6C}ad@r02-sIy8SGyoud#ARoIyZjPv8mAadCqz&l!3BO#7TwRZ~SElWSyoHrANwk&KF^RaDN$r?}P7&PO&JTQc-BWto?$2%qy5q*WAQT-!t<b*$NOL!cG-)Y9NB%jVidm`CSt=8i8DDzNY5Zng>%<^S${x-JbOM=kRpV+JV>+b2^=-r$F23>`HrgE$roEIl9fStDpAPuM=<B(pjbd#c)9^1v7%N>vjlvF*{5~lu(*c&lkChKq|DwJe_aAyvc4pnw#x?>*Ug&rk(Fj@w#mpk0XDXBkcj^$iFGdROZV`{*%pq0Dchh&|^CbI7zTlrwa&=6(f+4_<?;cJFp-zf&(nk5#lNUiOdc>un7V1z_4E!$b_y?Xl8=k0iGr`1R}745<(_bAWA!#n`GWFDhe2|;Q3o+!KVdodFHxVVq8>G+(jh@X2R?Yrz>vMohr}?24XlM2RAnk-(JXU#8KH9P&*URq%2?ngP>&Z3@ecT&&Pq^=ef-f!=JIG9QPClE$Vz3F(}~;m~vnS#=w^oEN7pUn>JpaQFMx}xYiP$KQ;dOpH-|%id!z%zq}>J<ImWsK&%-PqvhNwY56b2pKI0ZRrB@DYR~!Wwe?bq@7!YjEH#OgFU}ch)^i*K$xwE+oKlIa)<0*RPitB)wpn7$YFbvMUzjAvR=#I7Nit`Ww5OTcyw&O4c3oRLYrLMdb-}2$v}%8RUEhg+-cJmSrWsdkv2=Q|r}I_2Guxa|R?}+LJE_LnTUF-C)$ABfi2;L?*5AEy%Guu+oYKdTI^FJVxlmr)y3+C~5M&<EP3unZluclj9(0jAhGo+L&C6tPJ5h-QY!yKTA%T=P(zYp%vY5dbyPbhVB6)?@=ca9fyX)LkwTb#^QGP*hf8OVHB#3K7++>ly)!ETHk>**qiiVT|J)RhAG3NQ58IPTg2j*$D2U;iV{6`iKeUF|f)1lmSnQY|uZjf7;nej53Q~)jHH_WBV`;G<CkOX_ino6Zx=K8{rGc+V&;bOl=RtU9CE{!Xce0F;85}qp6T)B>$wo-XIo5UoPz?cydWzjm`s_OsNS~DtNjpcu<b-o)WgU#t_J4LkmV@}@FCd#s8p#hU?sN{A!x+8+1AOM3v02mx75lQ3$c|@kr+6SaVOi>4r1f&QlNklLSA?1uQ$RIEv0t5g71^@tyXI(4j>br!(MzYs>DC%FMoEk>0;Nf5*N-u~)oNfqgvv3hkdA=iTh-uu0@HA<J%cxB~u_{NrSumk?WjdiC*);7wU9x!(aMRbleY$1#Hnhbx4%_5G1Ox_R_43`cmJ*fs@@S2bA77SD*+A#-W!IJxTER*mSYD63QuAFf$l(<lb*wHvGDugu;anj?igd!p1XA?z|BbmO63#Vu^ucI~F2YZzUX9DMfXJ;M6w{##M<irczOJf&sksCmO|554v0;e>l>iD;*6yoT*D2oo1DUuorIqe*-|@x3Uf}jL)I3(PA`Z18!KcN;z-iMMPz;1fkM3?i{$|jlc9VbShEm@PYMu)w3m^U)rNtZvo+d0(FieMmt`FQbvAnEHgy)SmOc(NH<Pc<1?jF3zI-t1LM%K|$#ZsKQdb^#2<d5kj+kkYbj$RjKGiNeD>Vl{ys~NF-%#rT2ow|P(cUMVCfZl9Tv3&S=w*w3vPOX&rZM*ogp&R~jqT`Q8ojGn6G}S<&c~=l>I|}LBy6A^1DXj&$>?m%?rFmp1>cN)_#VBFJ=mmmcW>?Y4W0x21m7EXwIF6SNqYcvlxg0(Qk-b>$M*|x;F0!%9*V4mGP8)cKFbA2EZvJ9?`kOQUQmtp6Kqx?R0xnM=ImAm_2vNe?9DMvDOxW3pehzgHXr<Xw+PNr%i_IEha(QS_BT9hV1Tp=Gfd5-Txf8(><VA+~I9Eu=4ldP_nlGny6wV@v{zy-+t)7e=BIsWi5VTOC_@}A}_E+iX;ao5_Wai=6b8yhd5x>X?J(quOTr?l}e?*4`!XKT3h(*pUvQ-@BDsE_l{owb1Crj+-Fll6APl9q|RWBVNrww5FQn7n`BG9DfBy5P~EM7V#OFxQ2UT*E6jahT&=1uJi`={%6sRHKvK?iYD^wS1M)?X_I$?G;_S=MeKn6O`I9{|Ct%V)LfWcgv}b<Ad%x?Fy#ieFt`zlhB0?w;P4S@hdqHCvSO`l0Qp@bqqJ(?78T3Fh)H>puP5Wg)&1Km~~(I4?*KpmeT)mlFPs$Rq?SXQo77*dkBbOL{z1jRQ>c{X{2ty37HeM1dy97;2;5*H!)Z%z?qLz#^K^1rz~;-BPWTW?<0tMF<(JBiobp7TsPTV8`X}WbuZ~a$b7rN2T>42fcD52e~9zA36S0U4;7Y#VBA15{kVVjJ%k@AYhBUwel$bXrio<MAf-Rsd5L~K<Kv30dAwg{p=v86%!WVKg4uBe2~h5-k&X0^m&aLIaA>UlPQ)@9R<uP(!`68Vjt%;(jLviQ9#6&x*Nw;HLbOrVJ9iecAcB12J!L3Z`1{@-K5?m*?LpqGUSsc%5|e4-TD9<b34a7hf}n*Iv_wK>MHy0Z?L5y_AJxLVQ#J2u+_&6k-_6I@9IrSxALB5w2Ny20>!_H*Y@R#)<V5#vDscQeWeFu3O}O!&EnbFj}1X<>M1A7`-g4{1Bqiw0PeU^75WW(sD<&Q?^O{Ra^u5!t9$MWuPF=GLBn*s0@E*Rb2WSb$WKH|G)NDQ6UFeKdH$3UPElsCYJhO_*{xi1^>t&yK%1j!wglKDk=yKPs%aAQsgZe4t)sOC1&4%p!Dq7iF8j$#D}y~$)X8-7fvT{8lpvlTeN$Mctlc(&KdU2gS)F}{4Y*5+zxLn%-1JnOO>y5aJI1b}7-l^dR4rlRI|6m}aZ7E?O4pfSb%Q2_3~jzwam@TD)X^%V4ayaeOeKojKoBPq5l;w^uvsB8aQ`S0@($|pexE+J+B#y-acEe!@&Jq2c>Gi;Avg!%!Td8IWcXQZ9|{?*Oj}LCKtF8I6urlIKF^NF+IOB!9NP?HNGHv2HPN$GJ;|ymOo`^EFBIjmfqP4#+xBeHsc$$St$>>$B#FUIaQW8n96dv-XVm&u>KXJrFeTi}OvwzlK)Lda>pKRso#U3ttKNhHRCC}8jo|Cu3t7bAd%-8=?@^iSX>n<J@b`2b%HPFgaByevRy~J=&PY2L`rA$iy|`KKah)eS+QTO?T<cC|Jhe27$(VI<ybvv<S!dkALgBxPJG$p<2MG^xBg-GHD<4@&)XPMJhf|*yO``B1C_HHEwPxa|5b@SeJ0-M#AjTp8{2{LaclxK-9|tzaSOQLAYU4o$ZHQUF;ScLMdk1>4-Q|M=0Upry4#t!KXmG6!P7ym^f@dWgWor>TQxwh^3A}G=_RIUa^mMt!m-KGr43R4yPX4?jW9)dr=J^M{JWC*h`x{Jt1=}?m^F^p7pa?Zy-*v5rr1TOe*hK6Fiav!qU_-E>+@mhMxQUh*J~1|f<Up0-KkZSV$gfc|fs3xuq6~;*$_}(X;?i?>LL%C-^+~k9BZ=d!O<bofAjN<MC{Eyn$y5vhE-rfJBI+M4HL*-E)EF*ssYksyx&Lu%Hi68Lx^KEB8BqfS22y*#1f6AnVkG6@e~7&N12Ar%i@Y%OWf+U+rh~r7+p<ezqhb;WWkE#!k`GlX5f#6E{X45`Gyg!3W;{p#+=40u=Hog3i)oUyOcyt9aN^dJ)}H4x!xiB8u`ws(hSnIi&^d@+DW))4-3vFty1l-<%=i{{)jGZA&!D3y*JGw~KU9U*U6_8#c`!fs4{Zmdw5@O2b!-ZhZFEpCZRNm>MpnNMY7|P!z4CZmpQ8lQ=sY}bd-z|wrZfuC=KI5S|Cps|0G^WcvkOH4Po(Q;)Hd&h76idCmb+hkj$qsD5u{9&NEesu?pygD9I+xn&V68Uo*lhDClJC4AE+wy^H;`+b{)XZPmJ5Q1YMP`MQ_X&SAX!hVfN{K1@`@OI$v;=@Nx>uK<v-R^o3CF$^bNmDkKI$^bMk8xZ7NST~s3$dI0qThG87zm7j}(d6mbJ_k}^ZCdyG?Rb7j0NH5wP@Jn+!9Uam|rzI1-UH0&A;3jz6*OjZ(UCS^52NGzoIONMwFChaAtf5**em>ECnvsU6Dj-Jo;ePgRN?Xg0S!OCX(Gqv=nJmgbEV0qpgo3q&LlUOAoNl)4m>6A-Qj2yB=|$hdf=0c&(_GYzA?eECX9z7dp=jk}AR=@j*Xn<`nAi0igAl*MC`I*!%r4@^925`6o0BY77xEVBq{xBI`@M4e=U5+mL_velJ;c&vlL8>WbhQ_{M8*k>1ed_F)RZ?~W14lgGY#!G!-+rBIX<iMCGH|8%uDVgy6{8bBZQF>y`cNcczazTF@71;kgZPWZhfdH)H(f-Jo-$=$czDIhY<56*mc^vS6u`1v)If|ddTKGfs(}#<C(|;lOy+I0XB;S00dPLT;O?sD$W^zu`L8Vw((h6X6AtV7yGt<G6Wx)==KxXZQQ<Ylu<yf_WXu?jM{VegK`X<3<ydOYS@6)W2prUHENV5?9>WYn1l(|v}P$<)1ACNAeSZuz9gWAN<x4XB`8`bg1F#C<T6kesf?jcAlD6o)KHH;HIZJb>R=Xb$U~*R8p*y^STYcvno{GaGsO@&JP9m)^1}kD%u!MmdylW+;u~<It@Bi|Fq-sZrS@`#>ST_}_~UMgk@izDw!M;j5M=DcK<ML~pUD^W5bA2T2hD#7|IqPoDX3l^hKMQeJ9tmF?q8W+kT}HkX7qe+{1=gUUQJ3M+6O8L3+Xq=uiOS<KyKz|l7d|o3u#oHeEG!OX}c?t(py_+Q$rTCXx6Sv@f7z%SptM&1eEocpDE-`Apj^yJx~ylfc&dmtg&h<M*u)yT5xF;fR-)9k#(f{hxj+{Ii7j<cr}Jdw4w|e_b>sxW%2@hQ*B~^m~?=$I9G6cesjF*!_;Oz33&hQjud@Mw%A3I@!irqeeG2YG*}>Om;aiOMF>VU7>+JXpmY?DxtMFugltZ<n01?j%AMGf3$*UU`Vg5UG*XL<o+LKKNS&v9vFn^#qQd}2=PAvrK`y=S!#a`sDVNW?K|<d%oZxT-s+lFC2ts`IM?Yi=qJ0}(EamkcygGW$&V@67X3!An)F=fBD%bgP#lE(Y2~R5c&zYn8zMC`d25Noq!S;X51|k^}yIz4#st0ny63|A$1~OG^2_4bJmb9(<@NK6;&ntR-xXS7>1)%VtPzapx9X^0#z{jhk^Lum&?=@MP9T%**yrk$bbcEt0G`5MjYnfoK0^Od0$P_!lmH+~*CwRb>9v9i|3F&Ax9g!vfKFqf9VP>2&m@E_Yu2go%ce~u^bG2AJuWc|0sF2$8{ARCH1Ae~utXO+$v3E`#vOe}12WBe54SJI_4|9CW{=%_PG%4$}c_Ich@~=<=5(6I(ZGLOfKF{){2Y<94vX;6j{%~@QnJVtg-Q|9|W74!I3B>v{lAYbQh_VM}ixGNFux8bbq)tr{DZj0kHW*U#)C|7Q!4UfTK%kvz$pD^^Ny)#st^+uQzlhTKf!YM|<4jPsCz^#1-N>o4^RMkSk+5BalBM!j>f;nbJeyr-<jAm{)>|ng;1Qd!wJ%YSf`AgLbuUBeR@bd~?!<rqOLSDdM&C5s$q8pnJli8QX+og3y&=ZGig$dZNq+fWtwkBAA*V8+s<u4Eitls@NLBMMK^|H!juQLosHk$Rn5EvP`%gO&s9U%wD5KL%E`eRbVuS*r-D_vrx##Se>Z*K`rmeW|hHQh8WCCI1B+1TFot-~EspQ7jc4ti^UEVIjmwf~;qS*6;;8sL)TqXpP3-z1}CO#!B$bB#{!2{~f25i|WM@<Cs1zJKGGXrV#*-rss#xhbzBUx57^<abvvp>Fa&<SV*&JmeJNBF?JJoGDbO>{ik-1WME0^oIv1IFIc7-HRxz+ynA6=tIDzq*1~QKg5{NonRX3icc1h6>NDrhEo~bb^H0hCW8n;L`Rzdjh(WTHBW5CK<K^EtC$$O^$0q;Hy$X^A~ilgEy-45lLDjv(4JPbU-j$R@g~e|AG-{@(G9c_ThAwOTG=Xm)uxlA%BKD^h8De)Rniee10%XAQ)-ERE5Mme2c9N^t99LO36)>@m*he0Q-QPLc?lz7aMg|*?dBIyWlW@8%JwJ3jzM3_7=(Z7)EgJAZ=;e@y8(9HO6}c{e^<FW!U{43>A;^&_Dk^y}PId?_kp_sM8oqaB6#B6l#ma5RN7Fu%S|8L(~2-TV0~0_%Xoi6TIZmrN(P^EvEptp!UMG9mLpA8ZJUG?d$T5(8vOs2l#c*8(ANOJfaEbctGf@Hyb^=Rbv>H`VAmpc{#8g9%3P8=jdTG(qI%VN@#|0G|7GKjNL(L3k}%RSrprj!l48o_aLHT{3ZtvJF<b;=%ia8m`?8h98ryjaf^wyvBY;(!AfSmq7KZ`my(!@aPjD7=dCqOO4aQPXVn()2SC}Z<`%t+yUe@Z8Yj4$2MdGZ1Yp5>_&Hu4s5pszQ5W0Ph5icXq?qm){^~BjF35Ei!CU{5R@tBH-OC;#{Adh~&?!P2k?yTX@BhAy!0Dk1-Z%X=ltwT}*(pf?8RpFbo-1hd!^<lJ-V=8zzjxEg<fSI;BnmGG1VpSk_ad60&Uma!FsC{m!yRfFdny?Zpj$PbROo><Z2HfJkKS9TEfp;OsoxA#iJAQQZT?>Eq0^VsF!oyO;8#&<qX25<{dNh>4TsM`p8?f-kTdKHsEGZdL&<pf102kzi?g%r+#dn-;Yf3shG{wSMcFflb3|C|?)pN&!s-}*G&dOn?k|Jjx;)#!V7uuOVewxd5?fr&j4av}iNWm4UzkSaax$eU3}<5?fw@CMMCS^j3$|yW{TkgpXjm0jYjkvwIr5q#zmW%$%Nm*EM3-Iq0%STLFosDa%26)6jHfrw53N^F!D$I^vt211!Pkiw=w+c1Iy}BEo$*+z6PwRBETgyA&@*{y#ymK#>MsG+Enp_!j#;JJ!4`yasNs5Q`gW<TKaFE|r_ymTSvlf#N0O9=PQKg4G0FB(v1vM17?#uAt}@D)0qa#uDtna^p_cwv<mu0bRBW4<;AWFAs*VxK<M2Ue^HJv5Jd=pB2DJ=%sR*&v01G-zW=cg}oI?$9hCc$eMD()cQd5es-aDtGTExDVr$y*F4G@kN37I|GMx?Ye8Q7r!;`StB=4A#BaVkkA+~Xbn9cliverQId*D+A&Y_>)2<KO|8fO$X*JK;)`RVY65(sU4P!E=pO@95H8z&sJ7-(+zp_W{~QH`(uZw}>G9zYv$5Ic>WcU>1*QR=rL%b1)3(9W`J*-YEZ+e^AHB^Hkn|@P(YOWnpO>knYAO*fn4nNxM7B1BzY_zh?tMj0E?mNT7;@`vD<_z>^S!@4NOcX;Y5;Aa>dbxTDhH0zrvHc2YG_UIJT0kTWG5J%Z|<3~9NsN(AQ>LJ8vLhG|%2J)03ZI;e2jTlv*VUZNUXM&#|DCjBa85x9ubDAE;~xkWxAi$b?YrabS%flmT7^Jze}7O1vspwh?F-q|@ID66m*O76BKDxX52CuBXAFE4Ta=R@RJO*()@Z}<zWh-YFGJo6R5>MkmfPg_;ygfWs{cnX+SrxEKKn_h*P-Vtxj9lz`QU+9y$^&O(1BUD!~HE~vh&$Z>3$hJjfNw2D5Rtz<3;Ioy>oJJ*8x&T6(rc}k0;G5yKHh@VHw01{J`Ny14#>ifXlQxx(co`Y@-(TjxGceSjqzcx7lVOosViMi{O-tRz5HJ$?@^3aFMxaFr>!2o1@%{IRw9jm-mv`L(jRFw~npnK~lhgUr!r8*FY`)P&x$<om@om3zE&=Nhi*kbpABL@>h!cU!E}y57h)vJt3gux!rl_zZr4UmDD~T|99x+f6>O<8D4=R*I#Ma4$S#s7IN9$<XV-ZWY!%{3}r}!6ful4L{eJhL2S(<jv^UR<X&d6we6<lOfyg`K&s--99fbIBoB3nVb=p57?>m<GcObyD2J{=}AVw5m8f;mN7zgUY!G;{&axH!n3uq^@{>$%E`f(u-=7}Vwe4jmO1fDR`CF^oW}NQ8DptD$NP$~O(uJtRSF?3D>;v#c$_U>=XRd7mUEy=RI*PXW=7`z+;q?P8J5$4kYW1%zr63~G2^0RW?oo95SJ(q+`~HS2`zjNMN}<AlAPYB<f!5cs+8^AbJ>`FG>YIlB>U?pY}+KX3R13g>Y?^&)DyfJxQ#?CpP&^$!&WV2a#g$)?$j%M2Q=E-9%y@!t?Acgyd$3w|Im2^Zs~!uAqO^%OeOtOx_oR}FP$sa4wo4imlU`?H=1*U;YO`hZ8qy^s{1<r66Fgt|V>MYI|^B4f~B-k@kX?dJ)PidslAaG;q4StD$_9pY8eF$#vLm88PyC`q52^_K%`TB>4g@i%2@-aa$exWYz83Le2O1$*E}Cw9$}I7_1612o86xQ9GA7nr?%CFy}=3oI<-pOmHgdNW40qYNmd-9!?aPCePF@p6m_i<-E936)jGvqT~Ar<fBPF?AxhS%9M;*;f*n$YHMAmoeFLtICKG?!$+45gy<F;FjHMC}-wj1BUOgaA&cC4`*1uDRn^H!gZ9h>O(?~YH=eHi~e@}%`wscg`_#zmC%Ui<3F?6vTNpX>Q0<<9G-w#rrA6w+uG(4MZ30{vK{Ut(vZqR6l+dpQX+S|_}v0AdqF0lw8j0);HHM;0>)q_t`+?Y1HOPiut~bH%V>&dy_shgX+8eHu`%^>HNJ|AS9#HSaf0es-jvRGkGn2S7==-QF9(MUu+&bd<WNe5nTqN<C5WUCdIwzB0WBP*D^X+%3?e?nSf?MF;uy;jB|qyop7JOb3J&{`9?S>BDl}le*8B2?lq36sD(8%E6`UqI-rFA@p+tP4-Os0F-e$D|IGf3l(zvuXnK$(#WA(Qc&-7OA7WM4~2R?`ftXHCsy+=w<(r-#dM^-Og%+BvXJOrGB1joXaSekv;nsY=PcivouKT?lS-UM`r9p#NhB@Z{g9!?jXM!PA7Sm(^h*;IjoD?Yx4K7ecEcNg%u)5|)7t5x8Vwqi>|jgyljhMy$kvsHsKqomo2U2SH5!HV=AKtv*iTmf<oTM7e+!3`rwbe3adXpAs;MlKy1M=whrmPbnp1Q)aoRavhETRTb8zK!E~jHg~^0k_~vjk`$!Zf61A3xq?I96u+AfIamX{Xz$(ABfhA1wK&Rl;fEJIa2jMkq3kxKBf`-@F@>0VmCfQ1;pHl-P3FO%1(<4??EqPhyzErYwrDkX_Jss6JR`;n(0bhHXq_r7=AMq?aSUpLNnI{HAu}?p*}7Wc(k85QbFd}%sig0XDd#)mFB$WP(P}`Ugz1cxCuru-w18A$DCPG<9`PFQ1)u06IM~yFgAb1v|kh?Y?8Jsbe1Ap$S9pf6B9CY7U-pZsz#<%aXQxS3${kVfK&`J$NLS(1!3-GW|x{H#bu76udNG!Qn1;MpOG3KK{76lVQ?uuOFe;t+Zti+wvfypV8{DJ!c5d7pf{_gb_!Dc-{-|A+Vv3%(efAiI5@6K%U(^={i_-9)Pq90c~;O5#a2jLTN7f8Rri#(&zDE(+xkuO7efF{#p+TTKzh%Ihu+=600F)}!AMMLq_k8k-rPCPKZXDR{C^0i0m<yx@}ChQ)&s-wNAvsA99^@!#Ro47a80hL(w|A*8-RH6d7`(K;;>4bGwOD86)?HJ*+bBwL}qFD`v9%Q0EiIt8v%8DD$`xmWBK>iQ*22$D%1LrS}=GSTCFpMT@RR(sf+u+9t-UCDMV<wfeC>M9nJ@SnTJN%*XOg@H?RcgkKg(t5%5h)4HUgSUd=h<N6x8C$Mbx81+N&oP9=(MVso`|AI*3Ozy=cpVGJ$>rw@l?L5$Lghc8gEoX1aR-`$g_4G_p;gt*s*po*0mG9xw@h=us$9}u*@H3(swt(OA+(xsZBPB|JNhWBO_bs>B>vg&9L0G42>MfXx^@mliqOn}<BQ;CU-8A3+{aLKFbs}N|Gz}1Gx1d~O(06hPGj~A22=8#P<WQ*=ZpvC{$D%sf2XUWB!WZ;`!RbuxpCo3r%)`_0tZ4$DbZE_my|CVZsNV6I~37Q6nTK#LYkufDWXThVxVZA8dH2&d8ldHUuq)iEuw|1394+cuVp*(PYjvkVzL^Ye9(>}Xwq&E#R<|aNg=bd%bw(l##16*8%GYbtP0*)IC3D&^Gw=Vr>IKx!#m4JZF24atahTN#<X;c4L)vx*R*kQm~b52xzoMGXJu@^Is)<OWNRT-?ORd>tD3XXuYQk0|-a|?`3-L3NCKkSJ6=4VyZU!^OUC!A_jT!vy!&cmT{Px>JlO%pwkk3~m4b`dp}Xy=jZGeD2SU3(h#a+!|F;8lRg4aE|nAD!e0rcKZdPM$9^h;;NpDO-PgOD@5JO9@wGx^Q2qSHgqAiHr1KJCMN7cYbXRHW$1)K~b>-Jz^Jh-U6}#UgYox^lzzf%JP9pP~5WtW99bgqx2W`a*sEV1xu2m@(Rl(3A53dih|=8mDn$y_8SURIn+>=%ukb6h18hOkiqf_2p06*l?A@3hrsQUP?o)7JYI_i8>X`S6>7V3#X3<9wq!I|5|erzqB<)!R2VoN@nAqdrXvYX@Lb7!s4;o1KNAMhC%ltO>`jghrV^T$kqCQG^Ab)X%m5v#j2)^I9%}J09Lcj*)yRlxP!iJp_^6x#9WoYF)12UV5h{DWVzK!WqbMN5FK_rIE8GkSMQc(~((nLhJt0sN^DMr^I5Yz&<1nFT)a_s@N;dzc3J1<nb9T(7nuJg0)l|7UHI#nGYAbNBh!6_-;Cnbi(O{NlI8Mw-^CFm5*r%n<jJGWKs8fs!1DQ4DFh`slr~;M%iVdNMd|O5?&p_au?W?HMTwrJRByhks;$7NBP`#)4W<^7r{~QyJC{{zN33U}oB@H2?8|^N68Jcp1C)mGmt;=50QIy>(Kf|s)4>Y{66Z*0tZSZ*xBKPn)hi3x=7g<l~UK{vBQ%l)D^M?Qc{)_<48>Hd$a}dfD*l;b~;<7%b+EL|f1N)rO!bZ0}FY_q{!$*3~$cB#1Fy&hOgAyVnO2bDohI3|g4wf!E>2#4mNk7V<Ojto?0S@*+NX&T@OTW8_s4TxV*n9bO+?ava^;L1_p_KAs64mI(Q^C{=b*nMZ01~Bv;<$mGi`VmPh_A#<t9OsXNrDxG13R+LEcq*VqHxYZXOzn;=_|5VEHrO75oVLq5YufSN>K&}Wp|MS0Eu|!D+MiVPgeNpZ8@K6Vbo_dzkO=pQ^ZcYmEf&`wg`XL&!!0tiz?JS5&I|A%f#Y0)?^qy?gO~)Ht>k?80E3my*EL?9;omoDGfOAW%@`tOgk&@(Xpy`w#uRZfoCR$73EB3xvlk4li|TQRB|YeOI0|~!K!@l*(oXLvS~eg4Lb{<Ke0tH5D~%S4wPcFV6gg2)~@AeD=4rYNaaiD-e(!)Id+h6X`m#lcSuiSoZ~P%Ua2xR?*R~8#~YbFFKk8zabG#r2ESl(iZvjA<AIi?6+C4gpGFZ>w5<X3KDzK^4NW&}?{&{0Yh3(%TlppS(x<YRXCU{4Abt{!aKi^9s;Y|6B_%^ti*VDA-1MOO{U@cVBW@MV16+zY@<h=NZY@UA1&cW>hgp+b!^{$l677LVXrc`y>cx+hrj}r!Q29;w+t{wPqtWZ5U5t0l_w+<+iZ6j{{k*K<D9>cO0u=zz*aE~b^zYE*|5u&kAW_YQtbqB8%$$Dq;g;RdE{qC>4-^OTOhg4B(?l15+t#R0V%7=Mm068CK;7?#o9TwmpL1zSMRe7)Vw_M8!Al93gJ7Z@4i!xkeAf6F?L)_$QDL-Ic7TY}Z-G#T852Jw2hgMg&j>tag=!M717YbXrJ&-QZLBFMMoU-c6xlsJ#dd{1CN8h)U3?T*s~O+aOg351`kEIWvVe&nQ;OUI&$)eDzmnQUTgRbvJ>w}TV-fAh@yik3GA!v6xs-vSFl&PWY;j_)$Kc9g6o8~Kk5CRNbzZ`{bQ4{X$WNOxm%n-ahzREJn@xZKHzRKFX{R((P=rMKu|~8OHy)NO5;zbi6ZOHm4%`($qSq5ZFL0s$TzZfV$4xu2zfh!-I8tZBX}|?LLt5<0T%PY<)8izm4JJrr!C?;PZDh`$P=}Wu@$7cUuGK+4nD$Y+$wt}l2Cgkp+pBB>spGwd`D0DPX1)?vivy(=^tPen+>PwaA*dpmt6HFN%d2>bqDc)0imlo$B{g=p{jM=XR=h@bj(OGzf1PGfP@t^egBWke89NEpT^T6`*GzdTDyF^`<(2hQs$}@j<j><ugPMx>tJY1jzwSDWNi8TyFQ0a9nkljSHxZkQggQZvg5*|WFY3y{Qav%)AI3+7VLy*!P0ZGMgi6Q(G{L=RtUcHzycs>{Opnf_ha8#@VwsgvzpSSYQD1l%)Gn}O;0NS~g<y&f7zH(!p^cxvDvXY}!^lEJ+WKw)=_=z|R;Hou<^<!jLOm9F&Pf3*E?}a}F>7p^s1Wpw6sg31v$8{Rq%vaM)fL1k*1$YG2?;b!P7|8qtB=TBULz#ml+_|%2G+GD7FV+UMC!&_%~1ZY{Y*E5Q7_`@Z%VjS`CG|oJ(*xZK4r3Qx5Z6QL?~?t@vmV=1NgXy7Wi<EDQ{Ae5YFzgDtT@pU63&asyvQTJ8lG6F8Ploql0F?zeM9KOr>^&wB_@1yzGXkIN=o|5Ucjie!_Hgk1k1&oAAnx1sE_<N+_hJgNIVqbO^xoFH!dH&Y<~DSP*q8DjMu{S5OA~PN|vzVZ1gxV)rJJ{^P>Vcej9`n(@~LqI4gsRgYx5m9&%@TW0stn5Fypv~}3^-rE883bjWS+?Wf#F++vgZR%Asb{CJ?ikDYonq(^&R2e>%2>?H{^mzThNjCMN%oE(swvB-jVjdEKe;N7Evf0efYc$?7pTP2V+vz%rn-UU>Vgp;-A7A(!m{gxk!S&wI8jyUfb#eesHD?YN25(Q2@xSexdY2YDT`?Q6@+&}QRQ)}I*77RpkJN7Iv++i0fW;jOUXf?sMRkHXIL>1q7Y362W3Xse1lJ+W)I*eK3G0hV^k7G9tXa}qiFjb>i%=R|@d;)T`Bnd31O;~w-tBc+^}+VS2aFlr7Dm9`ojDlUhi$UvsS`mGtqcn@OBhK91=eehT*I?a!m;v>3PbewZFj*y2`E`0o@Cc?u=VcTx6DNJSVCd7$H<wf&4Pq)yMRSMQgv#jynSlkzccGRnu8a$FBv(kwJ~LyBYBP+LuYJ>$&(>4t0CZuFktMYf@Iw)y@#O6GTmgzuo+KxLb51e3BjuTlICSxi&GV<z$V<*3IC`$bvm^=0VU**>wqV3F57>JhVrv3`ck%~m#qw56_)IcehcQlNySc3Ro+4a(M%B`0=&E?N+uB0vF899JJ6fY9Dw-nj4?^Fu<cqArmnnX!F~rSu7KJw`}&`<pL!m4Jz9}(i5ucBdQ2*~j~&}f1c~XEA$S)4B<}QoC7R~Q7t@pwM&FhW-Ird8%F0*^%^l>N%ysDAVKDAuHN64+NxRu>$<$(CHzGECaB#P{Eunr949FWH{n)N`*b^1du+>&W{pk4WHas^4v)Av&q&k8J7SAN-mW%{~D*N%3l8&Gb&>7%iB+jTeOlCuRM2nf;AyByvkq8Cr!~bpMes!a>Wa)Fs^za{@bBrwQ9IPO5OF5Q8rK#Tm!m*b;@`p`r`$1jBk37z*0iqOHx8NCf%WV(NQ9TT4WemT33Kra0_z|2GWU|28yd;v#xhgO1La~gT%Rbwo$rSuysX%(@hwr2cP!wZqVZNj;h0rF{Pf}kJSHb@qk0zjW4_f2ze_&4ihXe+|Wy&m1b@8h~bcRLn#D&o4ZX>$)Y7-V8<TlnoYjA;z54<O=>u!aJ+;pBs3JFxe89@3Mal{eN=ZU4s4mBWTRG@6$BE?EpM|ys7FT(=bIFcm)bpC7!tV$wQ5^^L*%g}mg$DpX3-0A|=`0_y4;H|NW*dAxh-u&J551!*{Wtu;aiuoYnvUL7u;z5*VIG8|3V953VOF~p#JSajUeJEjwLV({zUhOhwQZ}E@>Kr2{JV(vw&RC&ALx^X^v_KQtD9)RqG!*)D*bj+JWiU9e;9DLX7NU5j{pQ&X##*qL+gN^sCF4skBUI3@pd2CWv1~~?LdyRpzpczrWvVyioM|EcO$%n2M-egfiZgA;?&gS0aYVx47dsGNVIf7bp{Xv{*1>IO82&cc2Jr}P(ud@B8o*saSz;eenNjkQ$Lr1wm{hnqI7`UIjVooz`xSRCVC;_nm@?feY}E2sHX{c93^O)XLc6o_PN<VuDIp=d_TM~~a(Y+|aX6|nB*YX|Fch3Z{MzAe{~dqqEZT402CdKZ>v%pi-cUpy@hU9hs$G&VO3?)MrNu<U)cg(q*C5$TxqSGqC@>(Jy`(#Dbp4<agyNqp^#{jYZ%FMuS6(`OQM1~^n^+CeD0FovWwKpCL{rYdM>Jof_MLwnCaG+9^SwXC=HC?%b|K=utAewF4oGk&ub{q=lli>~12SlZNMSTjEHHN(*F#tre6~LT*nj<+iPMCKAB64WV&)C<XsrQ8U5B;i>>vtlW*>*BF~E)BMwHyC3dJ+_8Z%A56ZkXtMB5>I9^A^xYcd61N0xafKUPBpyNa`*91LvVI_iEmR)<vwAhBZWj^?s&q#uMPCtw#dPyky8$)kxncYurR5c=T@s*(#|%e*6jtA5~5e$+$&gP;V(3>s4?{2sY7OZ;kZNK2qSWdeBXs&bDA;TShTl*ruth7zTF&Dd}aGq*gkK)8o~@l8W~?caH)``Wj5d9SgMeLR5yi*V;Kppa(Ok@4~G7ib{U6mpViw@8dkT-=aFnYwPEn$k8Ra4Zbt(c9_l*hFC5<xd2!(T$J>@R>wevQ#*l2ENnil~KCeIjR4e=%r$|ls<#A@luua^@4&K(bnUekw&cJEY|Xntu+jvS$BKhTqvs$NCaj(p6cBG4LqNH#JN+>+E`&zg@5p}?{UkS%B9yaJcbbHUE~adq{uH1x|#EL>d3?s?II{WYcFp@4?tgVW)akq>8FpXV4xs{Ff=$E=Da4BT{gW@0~NUJw%Fc%iO32WhU_dvvuAgGgjCYSES{Qz1$yyKygXOqf!&>Fv~|MibcJRg{Hh;B&jZa%dAkZv0N*PO^FeS5N(At`bXw|zlgTNL61bjo;LvW59PV$#$U7#MK^<EIfS;-XSEy2@p0Y0|9ZO!S<e<_>g)qr^(L0#bT##A~Fa0faZI{Il&svdy;T1DKNO9(3&G0UHBA}dk{^kI<I>SFCb=7Bgb0GR+|63@_LlkkV6Tv4(ws8gWck`%41>@TDl>SjToq|u78vEY=27K6e@}sSHFO&nDFEY8|3JYw@Wzrzw3#bsxnn|;!3R-*bHtzu@{S67P(@Bj7ZkI^FR}+{S`9kGDx1GA>@aWvTP-^tD_%nzyMnb#d|LM?YH|`PMwwg#9lr|3z(JeBHTq$a$>NgrvG~u@lp8092(jZGa+>X&r@yp?xaub)LVBI!SI3+|L?x^*l*vjqwNwugg)P~9aIw?43^i?L|8&W}L`bfzOO6FPd6B0Cn06X6Xb7Z|@5j%X!MfJTJ`2y_)6u>JsW!e&O8glY@81G{|lHs!`;@gcT-QcvE6enIsH~lP{lOJ#6S?+2$-wVeZ><sC&mB?XkAD&h`*ty{&hG84(5QdIAD9AePxaDQ=sOO<`6P4n%Qy>+WN<QR=f$C*=NhjQ7^U_K`hdca(Z(1CL;!|!=U4akzQyZf{Fy#-!^zNCPWOSNJEyzLUv)gwmti_Yy%o@|d#V<j)QukA_&n#du7<6y4N14y9{R}eR0P*zIO=UGY@ZHZ>^O!q(#&)vuLU_$T!MH%Q#AhHUDXk-HrttiuoQ=#(*06V=Ua3Lzy-yT-)B4l>Rif;3doy)!+EuBZ4z+;~uFbfbjFp;{9-W&n@u_?p!~^iO4Z`qU>Xd8Csx3q8Ncq#JbPt0^ZK)M})odR2m=qr=Tdpbi#6&5dHLHM*oPZ*O(8jhYdg~Y?MSQBK?T6=Z+-28t=-#K{b)UyS<!3cl3SfiuIzY`hC|{ED_<t{kD|u1=aV*7I_OdYZ=9$$p2XePCudJ;rb7KX-1KxRrA`{dCcsxfzTz*siXr5JcXrL4^0M=foG1CpQPC|f_OX%yk9!Fdl@v!U?aOEA*Jc2X}_Cm+t1iH==SZ}?en5RCAMW}ziqV66h=?GG0LT5G?aVZS;z;1m(;7K)RhVlam)|;Vv!;?caSwUn?BLs|a3quGbGfM^QU2M^wVPmPli5!S|z#C+)h6(r`%ZLUD{H_;UU57u@F?`v*j@7N7YIN`U_pAeuRXvd6g^4C6rCTy>>sbnDvbv#wHhp)?T%%ejP46F--fS8~60-87LU~}$t~FPofKTU1y4lQmqP92b<2)(jnt(wST%}1E?3lgHcz({acYN>j@Q(?%>kQsr-w9iG9rmt?gvTgS5Z(0iu2ha{=vhb^jJ29vjIFDxyIy0)***WS8fHCFw$ox9Q!+9E!Tr}NVQ0|qdi3ak7sElKXCK!#Dm+Acp#X7y4yO#P^u((%u<wV<J<b|sE!zhTOE4yEO-BPTeA8g9deej`iu!vBQvElf%QbSFZFxmV{l^QuWCOg60othG9YXMqNFB_;v#~Aw_y)g{-tV(@CX`P^1CX8N8$q=p9#guPG*W-y{s9jl)C{UW0h39llv0ZPX@wA@RXfbU^TbmxtpU#g=>eKV5)5<eINiIq?I$WOPO>-tUThyWr{tcanC`nT<)*%wy$*NGx7>|pnlmo*sI01Gjs%s<V<FMJoK9xFP>j>1i*-ELkyXc9b<G7bTdr+^OshntQ`uN3Sc%X&bdI-It*XXqLB#p`=eO#`1<Tb`r@S^X+xn-UjB@t$wLNd+HoGgtw^y}p8ZL$}a+UQl`}#&|vX&f1@k3a+X<N|A;+YUwCA-n+u4h^`)0-4i#rn*i%splL&8sTYcwy3IJLGoU#VCgp_0_d$CYPyZu?6R^5K-}npq%s<7thQ$y2&slg0a<kw%)J0#)RK#XLGq0M#AzrHN}>%iro30C$$_~nH!FB<F-rx!_h-4JS@5r)h<h<Im%q+xxQG9JEs373bt5@B+1{q=J#Jfq5NWWiEYUg`6u$)r0Ug7&tJU0R=)Mt;JkZ{TU<}G*w4rn9~EdV&rZJPm&hE|F{iCL9L>vKWVssW_bjoZ78VK1$D}y*Lu3}vnFK}RLbK7l;=c`bsOy|{@p1cg@R%cO8k;uD<*jrqie1@wiVpv&bIr>*Y@7iOAF?%(kdTZj5GE||BBJZENI)JED+L${h>7r8G+sO&%FCKIQY%VZ{glPKOhiW1MB2QpsS*-`frO1ONnJ=r%ABW*2$B&cGFp>GWmJ)vkVZ`8<3w|5LDC+@fsAMs1(b<R9v5?L8Rz6!jab#$7*(TewqU40I@0Qx2#G#A%9s_ZgCNjSs^Y;;CnSXsLuireid!WkiDB&up;m>kj*gBL6);RJDkYf964(K$_{ZOstHMzohBOvZg``-N&{_;T*y&6q)-sT~HqizMBsJG$A?&S?5K?osm-VQ&Y0<I3=cDRaB@_>(Qb2*pL@yK+E5+L4)Sr@Ivs`!S-CXx~>weQ_tu9}4X74e+YqoU4x|>y|D+M=fsMZoCiD<RU{oUN<$}~4EY~kZ#w>!g4vz%n>*i}Gb^={m3o0^P09)3=}Ze#vsmxGDvZ<i-r_H&pSsHQTiGZ(JWejL}#b?U~KWpf-RUu-nLtkj2Frq)Q~=X{9-<K1=U8%~Df`x;laoa=gKd(6?-=)N~?<CU(3k+*DwN&3~uW7|<)=hw>z(<gDOr#oHy$Si$h0=t~*n1+;4TK+!OY<s3DiJ>rePNDfub2U6&$dzI>Wt<>9FrIiO#<7-&nkI@FT5Xax_ClSwSa@I|o(J9H6U9nQBqYzm;ROS53&torQh<Vp9}<ua4~9_e&*{TJV^cN3Ag#~@ITrg^pUHWEP&|}n;@PYgtSXLa(moyR)4>6nd^$S$>0p2ZgmJLX#KAc5!|)@SP}Z(vt?F}P#AE~-Rih6L_Ke9>&u%O!OmV8)?miwJR4E$Q1o<$rJrQ|~ka(~WNy3%SnYPxFZ>AXH-G=^>sfVe{nENW0wxr10jo--5_>!M1DABZ!`d*u@XZci!*m|7~+q*3v{w(&2i7ib@{O334XLnx99yBqwwwtwzXGLV`iilFzi!p(gg^gIW%A`aHLlvURlTlI8kgPlz6`~N&M}$$q0S_J^0Rj!ym%W>*5hRpE2%+({-BGQM5=iU;X1XnzYWz=~**{<*Pz|I|f^<SjJGXPPZrb@F6qqE!1rGeg=fsH*6P)k8)|j*TWBPiNdUV;`HeLtvF@XdU03VnTfe7hrspeF(_wLiU%AITi2o^jbQJ~n~x=Cq#!P`^Rl9u98xYcPo)nEuPz$*+6o>4`qojlVAh=A5We5fo?1qF!pVO1Y2A&n_D3aL<Z2vMzU#?G<#|EoQZ6{=Y*CX(y!Ue~$ISLNs5?$Nz#->0hXznx}tRZfr*92^UfWWJDVHj>kj!QdeIh16EU;AGHXK!(Rn`Pa4m_RhV1>*s#c)qVA~f6rB0|3AiXeABKKTm3EXsyBze+ufEi(rY#-x;lr8jfRbf3?B&ar|Yj>)jOG;<9v@_ecxw)uY2YvwW_VzJ?p;KUjEH+()ByXde!lBd^|uF*x(U*0B3{b7_T8UWQ>de3ebRo(ZFOf2FPG&s6e5rJrkREwe_{WHeAlv*Ur7m=KS$%w)dJb*M09lUgyZ&@5<=j@;QfYbMZIR8mrEPMK%~aDr=b~uiqmSr14MKH_Q-oTd_~AJ{W~{#-_tXhK7d314xcZ@suzb1867}hzuG8z+hx>GzzFhA+oYG{FG>^7Wi2Su*%{?ViKz;ixQfYR3{dYs)^L3Pf3-Zg%e2Hm{2Ait*R#O3Zumx*-8!=l7<Y@1q>J(K1dxn877nsDj-lXz!gSBCX>Z6@qq1x*z`=<-u4@MQZRV9(MrdD$gQ=u=&FyeY&lcSgSB1nO%5$=<T3L2OUuT#u$XXM5d(olA|}EDVjwn=I-4&Llg3hf?uPMTB8>O<3X#IBbX5$EScISf^H2aF9FfUGVu?r~hxz0K1Ze^eS=S>kh8?tiks-U;Wp;mRt^O%g1_7Y}F)|08`(C;*xX{v`@6NSx&j7y3g+|^V=zS4ID#)Dj>n`9DA%Sv=vdwe1pP_7Ke~07zNq(VSdk6gQZd>rsuCNDX(W;OOFe4QrvuF}yx!dOR4NUXV=}ykFDG4UuJH2lxS5@~fDZ4a2pwRbJpMWHJs>?eaw3xk6k?NG6uy{FVcIjO2To?-1tG~?Q1sqwG0^&dP6Ia3xPgwcut$2Hl#+ttJtNA;%sJU2*z0<Id_5mNfOSp#TYmeN0R7<@&mr)8*%{-##FJjr-3O4ZhBEvwrHDA3GM{&AMSKdLwN60G}Cc2-QjDgR+(NwHJ!20fww`w+MLIsoD+v+>hq^eZ)N&LymR5)FL@HJo2kKJ(skU0`|^(D2Ss?->9S<$)j(K|Ypvvo;xP@U80$#n>Vqw9M=#q<^c-Rh>Rt{D^Yz-t@j8CRf78XUYm5CRGpk^BjoZ#x4^QTiBgqyh6i2!v88y$sL7qIrkpQE~xm;0;30hzYml3Wm{;I#AFJ%hnNh)C_^WsNp2Fs_wy~#GSVq<VbS_0CV9J<4;^L5J(4@-vL#ck2Hd~5hRI{V|(9XY;LmUv+ZW@bg5oc_$r_#y4nEN2`1ydGZY)}3H`T7Nv->4kX$BUdrvHsY6LivV2<46##PGWv$6%^t2oP(_<(C&X@gENl$CiZKk)8GRCxDq=)>Gvsn!qC#-wSzL_EG(u5rcM`OR#yYpViT1ux`A{D!{mo0<~#Ml;F+^*AKS@9;vIYy#cg@B#zPcn&LHe6IYIi)_KLQ`XbnMm7T$c$3V&gEF<Yw5Msa(Y~4ss2dTrO^lCGGVjtr^;HBZ@YQ}X=;h=U5q!92;vt`+{TNM8jVlFh1Ep`FfmEI7Cf|X;2Pq**_>0s=ji(Mmy^g|?q(&8mi+EeZlR)K4mxf4$l~cQZDFHMmTnG~f^8l~*-ObFw8Pb?@LqZ>5g0dCRJP6tT%1JB<+3_<5;mGGh42Am0^BWT~@>Ti!t!29Yo$$eH^8uBNO|z!&l9q@Y8oo5~_r4!DSR*>UDm2Fb<Ek{CNH<#LCOKt$vTa$NmYb&j9SodXsE^>^K6=pjp`TVB!1Y*eUS7v2^=RU|YQT*O3F5>*1XwvQa#rqLBNkhTTU;~^qgbT<N3L;3y0)HinSQznx?^{`TISNicIdbxtnXhnuzRKWO`MhwyvL1uggbm-<iJJ>JN7SnZ6yiCh1+4ayDF>3iK0cyS^P6P?YVVCgQguTMSGF%f-{S(GCS0eMvqH1_BY8cXo)N!K}nfp;7y{Yv9^`v5@)PBb<*7L%3^k>GL|JVxL|>4HXA*5MSAmQ8S+ye4wdaG_H2lHZTKyWP<}yv|M^@3W~c<jKH8?LV2mdIO1=`+Ey%Z!7R-d5t9d6;lhp~-T2#?ZeAv44Y|JvlJlDaVP?aLGZcdf*g^FU@a8##;wcv#l%hVFt%5IY;pq^3j9_avO$W(+3K`cn!nS6GFCtXV$%qlmtNb-u&!Cp+ouE_orTv6Ks+E~yJKtZ(e5XUi83x{W2JxKX<u?E5x63T?SAd(k5FzU?ay~nlra*#+fR#}ul%Tw~VP3Uk)Fwd)Z6s|0j{sT+~@EGrP4*L*b$8j3{0;ho+7SKqvK*%6}?30gd2u2<NP@Dx^@L4H}Wr>WpTF*Sv8GaO2H6Z!zQx8hZ<N6d9q6MW;L3PtEHCqgO%S7N-bTwm)e5!|K3e|h;{+zT!<gH3b4JpOay3yJy7)l)mLVMgU5RNuSfB%|AU<&YCdfx3a$L?j2PTLwsp@!%&(&;NWv6`O9UfD1ORJN>g1V#MLXmQ$Z@QkjosM!A>1SPR%+>O<X^5(Gw5F{fO2_vzClx~9*O#n{=Y`GU;BBT@W9T9m-he;Xb*e0o`Wx#dQLfR#kS1-TiuZG}T{k&=hgr>5~9r%Z#R%J6?=Cn@Kxh(e~@S4bMm5I6{vgaeG{`!jWh!Pa$?AU2EW`5(aiNgL=Mu5V<G<xZVFq~fx`Aq7Mc@faI?(MC40Fxt&S(eH?w>E`x@HK8TSyuO{iMJ=5sIw_Iwu#H0T-f8Dq{o#YX_gK^$JLPSBEU6UHh1yFh9m8Emv>1yPqN|lNDQKO{$TL9#ff#PBS!<PC;)S!m;BcM(^Ks)%*CE}#1J6i|B+KUz#o?G=HX<89Z-4cU&htPl<q-(-EsYsLC!`lM{<9Z&bQF2T9_<bXXE8Mp@tZof+9Yf7rD`>PDig<sW1hd3du4^*50a9*bSF*F^>v~DnK_L8$%H+mbOQr{}TJLhTiI}EXOP*FYc1ttGo<&#a3#_Z6!$>gjsErz|qjoAJl_bY&1O|-i<~UY*!yz+vS1)FY?Ao-<d8TPM0ldl7NVihr%N@&hz}2wQCA6SF~z+*J~>6mlD8-{k^A>qOOu&M!#Ezcut2gX1+QitmzZEYH9^bP>EODtseN69rEAaVol5O&!}JAaip;carFv!kKqfxOPbra=%P|adz#iI=-4ak+5SkLNN=Nn-qC6`%t_FW2${3u2^wCMhYiFB!K!#ud@y1w>m6}JovYW*<jhP)%I?jrAEdjzz@W`DTapYq%aGgn#K=wF`5gRcpEN!Cmim90Eyj08ykaz@nrI21-QUf(tlm$XVh=iOKRlwv!o1l5tYPW(ViC%vl1m?tX&>s%JS$?5?TpX^jOhK5L1JCu>wI|Y;Mb*P^}WqrYgE^VQDOiax_f&t1-}#su7s((JiQ3%d8hpK4xn^GI=DemeU}BmwB6XX`CJ*c@9Qdz!Mn6d_m^084_-A%D?trN31+6L5@PY`djUp|e?njicnFNA%C+gNcdYfxF)9Vpjgt%B`o%LHQDXa8v?p;n9yP$8fiu6*m(B(NpNK!k4$^6n1++<`zXY11tdhQKEt&RF(!77^sF&Rr*c!D|aAA|fauf%gDqS>vBZuU*2DI?kb3NtuoI{BYSvv1a^xbO~4G+<Np$6FJQ#C9wpHw3qfD@830YakXfy|o4Sh4Q@^JvG5g(d`-#_6bmy%1NfV&^|t@u_r#3yimTg<90{<sHZ|p{iXN*|BAI@9)c=)4;viM;DZfnGsirb%6#uE1M2}2?z6H-QBqCSyCO~nwI3*_ubNzEM$`0Re+bK$9K7@b{h@c--l2Iyu3oOCA*hNR$;BN_W(q&bBSI3a^DLQ;iChmablQfH%__GjiSt`0tlkco7%`Q0Q~LS5<T+TVSvNhn)`nMVti8dshz{P*_#!K^{k%hZ?68YiB$O8y(RY9y{6U}(@(b(WS<m0d{d5@nM|NGsq#!@6|g5>nX!vA#a2JV1WabX6^$4&6C*yqk}b3IX#2stJ>V8~7<)v~Cj}_@(4a8kTMiBlr1*MC_*W&y1zNlfkV=4+XwO;7xPdsR!i*=gZbwkue(G`uw~t*JI(eukxn8?#z-(CX5dSqGuPH|IU_k9twXx(*yhq82RC(XwyX(|#P1-J5yElN@7^)zg5;T=2vtc{7m@EUpVFXysxbB!Mi*C(88sRdDt*InTKs1{rOCDU`K#~F`RWD@2fb;Wv>ZIV*zY05w0G`XAXsQwQG~!as4)GD%UHhj5YH8ldW&?uLa+r>>mJ>T#1NVpgUBFSX#wyU~W2CupISg=g8v?zOgj1%ZSL4^N*<?y%D4W;F&YvSkgAH<gRFI;=Vr+F@9BrP}%h(t_aCTLucxCe=CTAAzJF-dUZ*ItvTkrt#yD~U&2hvb@RRkLMHm*_@C%n>urKtcAa;3eiues94>8$GYgX_wf-BhThdtA8Oe~2L4!*pA*xEK+L$LUIt+)FhMh4K)JD2gPA1hY$rf&xrIYwGG3<5=TAr#{vR<y!GK2GFiEyjA*noP@gPhK-L?iI(mgfRp6yy)o6wA@qh`)fK?@{fSCLl|Ye7#qFk9M1T{Mefm%fM0~$U$>dfT)4#6?_6Pw!61KPp9$v+oA~$rau}=3EhNKsGk}H9)26gHZ1+^_=0#u01?|mjJww9yQIQq#ETvw7(3HmV;R=W?oboSa;f$6lHL|Bh&$?{lmCM0RP=ir~L4$N_6vde>3hn-^`+?B<#_G;F|F>y>W9E%Gv%HS9V6gS}5li4wF$UWAu#~j7fbRP4~ddw*1Yg5rBoe+4gdS$X$bxY1vNrsFIaU4P{(stI^+U%{>KJ!UCb}o!tTQ5}2+tnTy^ura-OvmqC=I~)tF3+dyMx%c?PRZkYN~75gt&;ks5IHpqx(MbtMfgx*$=J!iT_}60@#(bd@q6t5A!A-U+|I}<qtOcKewimER}3SZxrACk%thFRqGXGrTzJ?I1D-Y7Bs<OYKgPhWxY#g*g@ALo*X*&C5rS4ypVB3u#!#9<P~+GInrSP;&i;@5`r!i&)s;IMvQ`AZw7tBwcW<+^<xh<fJy8_(l_&kG&ewBG$WQ{1*ToLA(<<8?NpDlU6%9tLy|+lS&i6MG{cvCdi3e+9xAmwO>@-gq$Fuv#n&!CEeEB*mSwer32CwZOubVX*z_ngL;>o-1H0FysFl-u9`mXXqAw>59evLpuL<4vVw!li?{VEIl_;xTyA+#J<Ego|anYL;t4y`nLh^y!1!b7HQ{wG7mw#2RxKV;wytooI3Z6?%2mnsX4M%O>!0z_g89WMKZf09Zqb~14@o31N`#g+?%+tAj~MP)k81Aj#dEAcAMy#f&rIkZwY9j79eA<d=9E)qg_O+cWsqJFbT%$|q>l3LA`ixs(rY$YCe60G3A;8paq3^)bKW`mtpKw*H5fXPOHD5!5FS77tpt6Ai^j{{GPvLGvKh4g)05!Ec1#rNoKambH=_>(s`O_QBfE+)&q8L9AxT`Z+IeNh5T&BpvgxYWqsfl-WY8oWqS0H0nIhooYF!xfi0UI)Wf*XIpy05&8g%#`vzDum*KbmJw0#MWF<G_t9xVh7LNWMRKNOup^rOiNitDHA4sItIZQL4vaxd`QZzK{z0~*BkmZEovU}q`Vd6Iaz06-`Aot{fj^LU`D|jYtn4|SrwCLrRefVu9R4EGqQIgO^9%mKR!UXmTpce>c3GW!cE|JW^LKcfbGjVYwb$icXmae`lPul!dY;)?RjHX1}F6gX?P(^iw|Tetd3TkkZs7!n<bvOSxB$J^47;mT)7K26PfQ0mGr--tuUBA6}Ii2wdC`OSZC!2-@rFy(>INe%{UQIMcG@JZ*m0dJWCQT;K^d;0o?m6!EYdE4yS6Hr_M>>NA!>}g4Wx&^}>RFC@em>Za&Inw*cX;^oK%q#=*l!oG8}bDDJP4c^(F{+A35uVmoC^<4%6zJIUa8c6zz*s;<})$*CGZ>MdvrdSRfP(^CG@6>$IG;?m-8Up+t$+9ABHv@=BTDgTbmZ_>@K29&^0!M&f+A48_1%J2~pq1-(d73ChvIbtRyAWw_4@l0pXt@mMRgKh6k{37rkmK*b|;?3xPJx%4aPQYfzmFu$3Pe2v^<5_s#9RyeOTSqn^xgrMBcYu~dDk7VYF?`tp+<ga;i`0+MWbw#>{WCNBcM|xxk%KXg(n&FP$!yAY!GxcJ{|{E*>K;LYd0%b=soJ~BKI9Di8n_W6UO%wo)~gxEewTllPnPfzv}$(jXOqt9mf(R7ycb>tbt;wUnBwScyEvKQy2;s72e49s&CzNiXpvJ50hRfAI82S_1TZ%`#!(vNW3wcKY(Wi*x`Gc}1~-lkf<&n}64oBB;P<vRX!&H*Adf14OQg&RwQ48v&?`Cjq+M@V`fflsOwW5vQq&`MSFf+<(J$2jSr?!~XsJ7xg61HIwb}dnv3hP&J)k}!oG%LXrQWw4UxSymoAR-5Sw{$9JJK)mjZbg%-0HeZHrUHm2ra~sFPpK;tr0GPXV74Td!qRQ2qI8&mr&yFDM>WZLJC#UYe&JfB36WLyhQs|=t-Ve=0ut{!?JiiS88zeYX2B|?L~zOzRtwf4Cn#wIZP|rY-J3DehaFZmmMKs#L3i_{Xf7{1n}Vo;hn1yM+Gk<Tg*_V+aW5)#4KATUeaY0qFw{D-xq*^kmxWO-OsM<AM;5nnk@o_L;Qs&vv9-p;u-U)lL5dOu0jAs^_3KEf(Nn-wV=YTf2SZe=WG(Alfs(=nPV1JNCF#WzZ^is(Vy^0VaS)<j6P0dDDvX$n&mT)&2V!UW`#ME^2YjsRqV!;g6!&>V+)f@<z|{f;|E1nb`9&McBj8!e_VQ_q(j3|B9^qxQVw}OBlS}Deg7{av=K#uCsQ93BUqEhL#>3I@gY_HQz7DaSX=3Dl22LLY-9V9wUh%2f5AT8OirR&QQKAOQU%D4NV!z@ty)<~YvBAykXU<&;nIJXa?P-1BPUW!2sfjFZK(}h4Vv@b$%*cv2gOh3(}~g8bb;v5$(lx`SbT-NR=o&lRK=1i4&&v~-w&@Fs7?c0^XUUZ7J_9(Ei39=hq;8rfxduP@mv7Msw|wupP&U^kxh@5rg(4W(PLQwy^2C%JZ#9MB>F1rqWtBgtoi?v(BqPHWy7>6?r};!-pbX;&<vdS9;mvmWFp4FLpx5WeJn}>4*8ND{~Mi#AOMh&w8czvEvv!5Ph#etHQnx1Tc>OILUC2+2#EcBkyg{QMlO<K0y?q|E5mEiH?^p9^MV;<xopwu(%^rU!Dt4gROXQPH+e4vH#QTXBe-ft)5{E_gf^$>#NZ@&*U=YVnU-yGG0}CL#`@CI@~M@`=rB>W8?8<cR~0Me8J(E3)9>PwGoc!Cy4s!6Ih;)kuhJsS%Fd%M6-lLIFX+k^phj}3lF443)>*H$A87vLoP`$!Rwe>-o8ddr<<>JKn^CWXT{pNQD!kRs_t0xzEPgte<vFH8wjK-X@&exm`#_T-8-8;YZ!P5L&tK@NU>;BWm+?grH2fMTW+mu=a>HsuDK?><E00{wcrSb2xh(rMk7a5`prQd)5dO-N!64-`-w|p+ns0Dg#5%?2^EWlb+I<o|sSeq?^h15{FD5lwA&-WFaT8=lrJjsE%Tr!4LEOPS_+?=$+i3{*%!Ip0?(3Dz1!3-qgHg4wW~VP~CSd8Wkoq@$(DWY4?XpDC{A=R&+fQ^>UPXKrRw4kXkx8WzzAFsaB@rf@5eqLEXa!7a4FfDU=sH%^A+S(}3&lFtm9Zwc13buF692bNs_iz;nbX%DsUR{>DvyOchrLtnH6bxZ(lG-P6Dk{kH0{IIyicI&LrfWpjOKR>n|h6Hu3EDhJGc5ftH;7_prd1Q6_KXPJ%u?jg0Y%XrMAs7_psrAabrB}$6rc~H~J)8r*ewBCgNn#e$~OQ$^R-L0kAnhqbP=REyh2H>HClU7hu#|;Ois~hh_m+ZwS8kPl5qlsS9m!#_7n#+!?JOhQze^qkXi0kEDc*%K@t!i!rIM4jvTzw1agNwUrP<vdf&WF*yI>qDjG`(zVtgTj09gYQFHnfJQG$VFa`)q?O`qPHT3ayM+s4a!kz`Yo7v9A^BS((MlK7OoQ1JV`3Kk3ZhcFJ?1=wXx7F2R(+9+pL#R)0u#>FFqDcTcysl%Qm0G@K?S{S!b#=iYR^a29!f*sH1X+)=6fxemLedBR_>l~9e3QkE;N>%VDqOrf39^UpTh^aIv8OAjmje5K=z;zu!KYjkBhkK59Z7*uFY&CKcFv|Q`7(U=w<s1evaDXChs!^WXJ-29IzJ~4{MAcqq7$xCAnd=pPO%86)rVOc}GR~|AmtZIwwG;X4@KKo?2CrBVkka>?nbmLtWqD<YSfq#h{uLd=CFuopViFU;!vJGER*65R+qnWcR8i{xK#l-JMY&6mDS=Rf0k*)CHX?&^Hi<yh+w9Sz(APhrAd0-HmAPfjX+)Gu*?ib5Y}3@biGd03QqW7pP`ovnR%gVVgMGBCzVtN0!*4tuEUepIW7OZ1EIifZ8%b`v;w3w?edCP}Eh@u?K=O5&Ds->fnQ<w0{`XYrkx_rlpRdKy+H2JAKT*1cr;ZQc{zAZB_}du!A+<H4{0}u1h-D{-zWh)&;^|>+oSilO>}8sACnTbPdZyt}EC{BE{bioe1@@055@WJ}Fw$z@p6HRddH{ZFZiiEUFMB9xzW5HQvcSgtY&d2B9@L`?NQhMumiJyf}|WNG4%1!Om~3N9~oDww6HecpK3G{(w55!oOA{!0|(_AL5Pt#B3xq52`i4v#0R+j5ct!{jg52>uQ)E>1ATw*u;5xIrrYO*J_)eLl0|R!-wD;Gx^ERo1R9SFv{$0_3`<DDl2a^JAO&`stDk?{Q~PFKf@9~8I4(SX%+@rA6QZJV#&Czbunmb*y0ZrM3i4#{iJ6aQ*H`1HHpEpU+27RxLd_f-wB>^2=-oDs|Me_t|fUdGD1?b%-qVD{D)R`@|^2w>%5%+5JU!dJO&W%at>ihlo~DMY+OjGl=-%;EQ*l|kKKwJZyqAGee&H$o8TVy0E4<c+{&>^(J{u6VPIN?5=Pmjs+Vb?xXtXQ|Ims|Bt#H~$o$A6E6{~v4Jzx+E{|vo+{4AVBl8X*h7>VU&YW)2U4^S{kHP4&jv}Y3??RDuq7Oxn!?Qb+R|ks=S8AQd?K49DrvE4jcW;)07KY9E_+_wPyQT7o9_LK&VNbojCxk}mdL(e7TT7sJ*NDb_^+!<>fZZbTkn28l1>sNWsck9!8xG#nHI<lYY}Plv53$RQtDtWUhbW-FLa+pQ!#T};VXBUc^>#6*Z;Ev7k{0;nJ)n#Ha-4_$t4Xl$nTg-;6p7H+R+5VeXl#Bs?AV~JJzK#8+|&iF(kJ)l!;sP)36uq0*(O32@ldD$dvBpK5mTlVB%Dq_uwn4$c+xX2`EJVp;I`eiah0dnsS_lZ4?0+ouyw?ol64n5w@+V4GO6s9{>h^P5ewA<xh67{Q9OFirGSe$gdau&{Npi3y(gDwoyk=W%E&*>>DLg}1AW&v$o+2Xvy_EG*j(2%>#q%)!QINOG74z!k5p1C+S!+=y^}XkT$4sp#%>pIK1&PJ*0*U#U0EO3e>Y6`tBTJ>Mq}@_7n9n9vr${M?eqEI$xIcBQinE3FF*EZkU|a-*z762J0Ww5S)P@${j=E?h3AD!jWy^q#2ZCA8<aB*ujkcwywccArm<NGUVw^IP!dH~Z}`?RNx<hHq^7S&-o}6~fYjN6{i{#+L*?-?iIdwZL<x+WR5i>b?UpBaA2!QTP+sH=)z@XJuI|dWd}yRJE!u(GNIPsAO3+lzKsm^A`f+p*IQKd(-MOR23Zt;v+N|)gpX0`?!1Fab*R<pAC?=GyB<o0Eod2iGY^wU;hd3}y7^+f`u=b17EZ`ZvFV4E3-n4K1eg=aY0QOzA7@aTI{+}q|x>P1Pn3?p6LG?B|iQO%3RDL{L%Y7oUAdQpz)O{kun$d8>SDsJMy4YQnTffcGr!&R*dLJ|kb%j|h9IVK(LNI)ujLaoCjLSE0(wyg`HjQH(VfvQ7FB0l_bkPF9<_{p5hAySJR@t@9>s{8a&2<k&UDO*=yB;U7`%EEwe(MiaRTv6d@aQ!|S6cq7*D6uo7p%8+n?h-UBgw}eI;<?z08~oeTTn~!u>;oJXDD@;fIe0_&FJMN(s#X9P%Y0=m%EeVHp{HuwLJe}TTEOk(>+$bX@kTiOpmxbF3!CoGXNiksR`b#b@htlTZ!A`#&64NZJvXUpnr|`YU@G;05SG}vQ<xA2CcYfwi{O}+-{Sz766kzszn8Pg0sJ6uZZ8Hk#kWCor_A!(8@1-M%#F?1owis4q~xzZG6VIGgzK<Vx{&8{ln~Ci08v?PaVciB4v<uQ6QJ>yx--B_5A_PXhmlwu!0_>8^ov(rvPqZ)uzY9t0xyYEjUA^YLIkboG0=pIwlSqr6;~h`#VgIMm#;4zTG*O#ve)OZ2UT&>SfH-)R;s9?%iQbaAxRhFBp0?hfcqoaqDa0DQEBMd7DE$%sm7bG{$8VXIK}D8xgGyqam&jub5C>O!&n``AO=BhSAfBeoz)470CaX2eJf&SPl4VhO%Zvm_J&~Adv?$LhiXtHMSZWFJadia3>=*DBg?e*{#ij<m|0gArp%Yr8pJwb6NGYXll&g1+ko0<B>bB$!avt0y7NTOa{1pGrodb6A8sy7q{YL#c@YG!a&u!29SDZ7y{J@H@v_f`%D<Nm|94%xC-GaP3+>5!Laa_$oDJmd?4h~uHsy^^oby>jMAp>&Fy5MJZ9Ss_)})qs-I0OG5Vn70DZ842;0PTIYr6HpP_KQO>CigAg~ey=53-1a3UzxOi)66n)1vSvJ%?q5sZELBQYgW2(U{Aug22A9YSZRr;eUV*rMM*#qT<5Jl%^L@AR>iPvSKq80Oho8w=P8<uk@Ge-e-_1`|nXWtI~QgZqBD#sDG^SRqg&hB~+mbrNfa<dNLrI6*QYk@r9rnjNBj^~l=|N_#p3ovPcNgIw^ZCC=fV1qNQMfQHfNY^~it1Df*x!Z(fEKu3h*utF?*u~&5Solue~H9PEg@{Y@6tUV3;6p~B1A!eu!)>4#CJ0oj10AhtQSOcZ!csceNeY>`rY_&}C2~^s(a%G?w_+?Qz!MSM>Lx`&Sc!TGHb3VX(A?(WaSi@02xx3y+gvUbs)We`qf@3{yI{A%bK#E@PsJi6skexf5H}Uf++`wj#@KNehRwtmDKi-5287eIj9wY7gkKH0%$P=5Ttd_JkQH{)$^Hd4nji=)Y38P^k**VvaldjU=?7#Q5ZUPDFfw2R8fht0EZ9fA;*+RTF=bGfgqS~nOF^Q(;G=e#OrnrNpsEaYcJjcxGlGDTNVUHnw!kEEm|3rg1u?Q6tZ;cB_&sUIZcTV45ZUXHoUetuFO6=SsdgW`DkFw?G1s~*>jphS0TrvK!Gr@Pka6^lyE0Hi;2f`L4^28SQ`ykX4b5rkp$zv{b$ned&w*2z7`3TWgy>WqXnA^_zKz3r8P?d@TF^p&B6@4}B0ydq%@liYQnzplCGSjnPD`0T;Lfe3?X=|P{5_GavKbtGj4bG>skLyO|=KCP2p=D73LCFL5g6H6D>%1Q|eFvoVbb8f>leJ|i5x@6=;k#E#i(v|B^K__g*4(N*@7YIgo-`4=d4k9>0XCL4m#PfP#Zf9>RP4hFQ@sLeG1I<Vpb=)El31Oi0A+Q=CQYsZD-MaAbQ-sHET#17lY8iR44A+x+{oIH?xBbHZYC+$yas<?;h?P`cWF_3??s6l2kM`fDUaiHq}HPn;{Utj#3&ociHwW{R-_frk*}QophM005RbGBje5mmOOoTTeiwd4vG~Aa*;p@`s?%MzTdv@%OHrC_uyp=_Y_BdE)fe?KmX-sPKh%^xzlHn7OMqONW$o}{yYF?d0KX-X5Q3$|0a^j+Ctkes&`xIP<)f#}!ZXuN91D@4U4rOKXjwvohHzn7Gh#icHG;>AGPU2_{|DA(CEHTy{9v%a)be#mmNR|5oqjYho;1CNkBUd^0%?@-&7Mx=wXhKZ=-y(hrBZGTR>#l919B54VHn!LLPUaDimcdCVzA*zL~ocLYZq(Mj427axVobsV?dxI<4l_76xMYU3rOs@D-eca#>kX6&~Fm{=74h{7Z}(h{<RSy{!)im0ex1db4qBGLRMygt5s+2pP#spjlXV^S+gisGOSD^H5aFBa8(7Wl9}GPM{Z-zGUw$a+4J#;*z*QLoTAqNC{u~f<yv(G+kxs+z8cCIlP-xl?GXR1pQS&OcJ+`@EYpQmeikcN4~CUH%6X~e8nD8GMeN+8x%*4GkWS^XK)A@$qVnjKv9}xR3X4n09u++AWPr`MR0p_J*Z9kZ4ez}b03++AC>{X&QdJf*-^wBtphZjXn8l=1QS>BJuaq}V?d`nmD}ynHI3F%ps1z#_&1wp|<%y*r+Aw*l*>a2l6wEwih2pAUxLF`3oV(c*G(;={IN}l1Aw_ffNSsd!MWCQXA(pblIo>YFfQ8+QV|oT+3H$4>=xUTv8mN4bsAT;L4C`fmp$@23@w2a>9+8`J<ypRLy7wCm$RGKP`gIeh)4L$4lw$^S4Hs2r{niSEwfF~Y1)ODX8(UE>>OB48qCKL@EE%LiEG5`;_+xZ(mqDQzi!AQF5&iK%tZ%t~4MmY{5c^(*{~#h_d$}|A_fEy=Wu^1{X!)5SJU^XK5v&<pqiffTo*Bx?!bZ<vcr--}P!B<0D#;e7l$$8{ji@fsq`Y}1JL_OqC~OVoQwJ8xq`=B6viqa-C<lP2ig$PIhM(u=g?&9wIJ*E%^3Qa1oA@_~X1<E5)SvLq2})KHMnyEIMFOe9<Utki3ws(2O<XOsOD#<7;T$DMaX4bbTe=G!km-bx=WaQM#+k+TH>k|ICvL=KUj<?=@~%V@u78W&I{pWy1D!%S{kh2St7Y#^o2kfJfd%VxKnVeBe}7!VfT417&4X$jv|At--Nwx$$|?L2MRd%A#WpXx3}XL<r1!Lt^eCrPHViC`qXC%Q2^D4i6W@oNN&$V9_p2=gtmr7d<x}lO#+c+a7(2kjH^>-<>Qjm<`%rCMB2ogowmTQH-4pU#B;jJ3shk1Mtd|w2=|mf3Dg)xb=HZ!rHm7)nwdKKXVF|r|8E3K&=@Kep<p{fQl?m0`caN>a3M!C^hiBn)6QBzEpE7yFPq9zY_Y0~N55UFh0l7^8ZP4FsX0N5Vn>oiB+-B%=S_pQbL&S~4$nle&WSQtSA_*^u(d?aK_U5In3@EAzz6CalHrT&JoX1VBco$R}R^Rn(8JPFcPkr9>sO(`CrN-MK^(R1yxWxX*`ZVz8G|9|1K5f!nrJOO9fo6ngyVO}%TcHX}@OII{a!w=c+NO-h^K($~r|Ki+^d;<%Ld^+A029uG78rP0q_D0wnIMbgoDbeZrJGi@M{`gYgEz0tz%mTDHfTL7iO_uFE<qEipxVb&u3RbZAp&oGn8bbChpR6*gdcMU>48`bclxspMwRVhUY&wZwY0_3@FS668b$7db)={)w@a3L_nx))i9_Ce*5w-8k1X1?5n{bbDf>$ysV=4{79QkEb2#s@^Gq_zCDZW5RGi<htfem50eT6sE&@2JsK;_!U<hO#KWoC#?HrLM(ZcKxTQ)u(+|3>vYh`l66_=0hV2}N6h{fHVLFPhBK0ney16u%^C>C!3G)`Osj9vn_JAm>M)(ueF0Xz}+hXO1=uXk^d$>LC-AiNA0PfIkV{%wok)A-bsv_EFPJdU{oBG#pb27K$Rrh?wjD1VNJvC1;F_q~DzkdiF*y?*_VZH|eyDz1+|6e^C>58$$$18Bf43QR7AMg9Qu88XR496>2{tfv|#V5?c5?0AA#_R{kaF8gTyvo(c*o{e6Nj>?z;#OyX<UYJ}Ufhxd(0h+G-EJ=c`^Khm#_A~@%(~6g@b;;e*r%gSig7VTzAKYD@W;?2SBMWd8E7V^~P|m*22YAl2HWeLI|EK4e;$6t{m}|cLj9ZCNRMd0B7_=6hACS5rDVuJP9TpITX|M5}_6Sgx6~Ez)WWJy~F*L@R*-wi^B7UPg|KZY3sN2EfQ{ti1Q}&)z2wiBwXXgO9X|`g=LVhoT9D81tUBc;tPuPD=-R5`_v{)O%7K1>nBwa94(p&^j-Obvoy$ZqfSh2#lO@W>RYT3d%2$SjO0%57Vxm0tbikv#|KLZYC1^9wrnm5>D=km${00Ao=E54?TCWquf`THZ<{C2c&2PXT*_l3|41ObJ`>j7u-o47Pipj0$hiGjs97JNOpd4*OLb5xcf$kUtR=0-WvapMls6dkqoM{SN8p~wLu_`qZP9*2Dkv}p0`u*)-i!A09hKy|}(Vk`Z8+wE#0)txUEqGjWeI`zWH7+&Kw-xp;22_k^{wF^yg6mr;M1Ly3JG(3q6D=;%uXfAbt=O}KSJ~^BX?9l+qhx8ag5NnD$06-A{z}-0Xl)rigg%hHv%t<Q)3^0I1Oxztbu4IJhlCGMyYVK}6ySd6FQ%WhN+^#~(@!tRdhyYLlV*zCWbpaJl?`Z=NmxuzAE0%wmuFcQ6ukAZ`|8hQrBHWLX&~PRwEHd%ZjL>Dp{$BSXJF|1;fA6Oe678#cDG8d4ukTg=?}eHD>iJj|Bm#9<w4#y7vI_)PQ4G32-tF#p{LQ&n-DhPEolYT=JES7U!9+~~1!y>a!OAy$cg~^v_k7h=YKfpK6Bo`zRJJ5n+@HSGwl7<5Huz2ZeY3jiYg4x-g6if=2Gc}rVk$-3ZPTajscsX#ey4NoWOPRC(KUo1QX+4B-v9bN&*$e)c`M&v(DH*06T`%cOSvCwR(AfL4|cm-*k3{YFU8SR#O$)6&|HdP@VRsiA^dIb?(JHkE(hon8a>U57%@R%E)$o9rZSnhWLXB{f@N5RW<nwv(Msj|%NuO!;OcAV=2pL3KRa&F@AKh!Fs@SzV35HIz$zF-+a_UEqzfGv7bHjxG}2(irEliGvvz9krni0m84KO(k&FtV4~aCgP--I^5Z+g0?mJH(0Uy_(pp8L2>R}IsbQlXI0>h^HF@)Rt@47Ehl|7yjg>{#mPHC<y^>WF+-ka~9+|T|XC08vKEusXLZ76iF3I$RUKG&|#S^YD=qcadNcCP*qCc}|mr|!G0xt$7^81e5TtZ+4Pe(D_ibFMWsiV{5FREB-r3dFjaJcj)I*tI%-``C5=6X|$VKw%)L3MNXhh!SwZsxUpByR$n5ap}M%ix;+u9ib&veN}gP;cLEM_yOAJT%NgDVut<m-B;)L=J<%9b21nNMoCI8C3RUne>GjXU#vKf|CHhDb$00Q52j8~6BL<7B4XMvCv*&3a~*u1tM8Izp`#H{)dU$-P9a7;2ZL2)SmaA9?GIVux;s1XvU-S=$(g9YATkXn6Dz(#c?-L?>*wCC-B<2?zdkd70hNi_B}UbK%5w{!uRd>ZRe9ZUfCB%ZRty$O86GYILqU<yT+fW^)D@w!Yp1IR$fGccO^o1e@0}Fl_<Y315|c5+3r7QiW!m*MFOxtQq+oH~q=IwFyn_%{P8D>i+orr@;-wX4yKhTdlKZj0r%<E<h^XYj&@fM5g;c~Qqma;b3b#j~5a{E>d;;d8!CYRu*PmN9E~GflH}yHxQC6q_D2ygHbk9M59l{i*HWV8MiU=7E{0P^3t||2XjBDL$KgAQ+qN1U2`Y8~)PWHcCr5siSn)#`W1|mw3;Lk4IlPoYa)tFejry>@SU8049N%uC`m0=i7#)+G6_?-G)YR|x-xUdP>MIu6I+H-~rL!#2hBYYIDl(MLBDi}?~1Pw*`b=57slc6h!ivRWX4u#>Xq%xQU1%{!*4Zd`yE{aEGv0BYBOshGlX{FV{U`edCLZW3WEfK1c7+I^WHM-(otetS#WlyL?q-*AXGVFa(r~9&*peX7nUAc*Km(Eom!tM^%shKt!CRS@{jVh6oWtpl0tmZ^cAZtaML{AMHmPs;ca99locIb(Nb|wuDB!{jZ9ynD?08qmNiE75A!P0!NG@6H6EnS$XLump4Xf3N_q#<b}k5kCu6nZd)984D)X;PAWE>s_f(!})X{N(AQnLb)O;PhbXG|9h-#MJNs;G)VpECeJXA}8yl(H@vAlg7v4^k8x@olaH8#KduWaF9692c`fjOj?F0G|Gti;GcBBU?GW0Zh%&yX=Du*(Z@pPLxI)+LXnL|nJ_yYBa6D=0tz6QfWd-E0#+um2Eb$)hRQ6Jk4zuYhXn!>L99-L%?2aGTxd!WM4<-_2PFp+7ZgekBp8_N0wc3rG)OSO@?6q-Xt0r)%4!%F9v&Ve9+~K)Nh}XYL{WJfK%!Bn1JVfz@dyd2LaLBoZ3<h6j4b&ayuIHJoA<U;f8X{32&1uK;!I#Bd`caR!>K+L*mJ={A|=MdaExz<;TlGJTr&5%UEkkqkT9EjPOCY8X|+!)t!A|Z8Zg%5*>C{icRv6FUU)nWTXTE9K6t@sHl2^;`3u5DL17jyRCRml#|*=Kh~cbMu};S|gaZHs00WZ%C>RUJ;xegFRaz?_=0dp9GwG7Z{p01;ZAMO)EzMs7^m-co0_3d9==P>0%=UVxL#FLmiqe9@1tx?u=tq`uZ>XwTNAa_`44}(2?Nj9@XSWw;{~6m2ivBweq8$h)aoU{6kPuKXwW+Iq=NCG3=cDbMt_Fs$7_{Yx8S00k#t@Ps>*+x`^1D6Qch_WYSr#%Q_^mx2#Y1IRFsK+2ubB@eA-XZM(z%H}&0sT*_@daH2IN9)YAtL#=2s|sluXnwWGH$eRni=Zqf<3!*Ax(z+X8aHy071QYODGLWNlHb`BW;tbY5GFHCFO2a~-jeV7<lKe{7QawakTt0tSl`i=n}(u74<-n6JT{j@0@xZy+AWLJ_Oq@W8d)vP}<DvjvC&XI^<Qbdh`e!Ztx71f?-tl%T?iPsIm)7~8>gHDHDfe2m=rF@tURhM<orA{xOm08K-ev0PA?WpHzBhxiI<NswfVM@=@SI{-5vf^tD^MKv+AM+Prg>(?(tl=`jF=AzHM!~FziwIGH$4C>|zM~8INq}z2ynBsb?xN&+OH+w*G2sm2?oKY#%^^iZg{DrBGA@|OzWZ<S9+#0Y(yi!kSeGgMOUHVfJ+KT|gQyZNvV9%GI=S|z`dbxDjk11?9E6`<;hV!__6f}VW-Fo(9Nidapr-(Y>_sUi%bc+-l?mS{J>WW01G^1cNQf~&IFf=mzLaVOf5v$ptwXNgx%}e6q03_sdJAVetR=QZTE%RbiS)3l3q*3XZI++tk8)%do4PpdmfgVR&x83O1vhEQUblxI;9o3O?D<f$onN~fzQ}I#p)S`2B6{^7kpPjROrPIc`hB0VTnj-)ZEO%42V;^E;aZJQ49Q|3*1!@|RqzK?qNeJ+@PH{}rlI2cbu|l8P6W&u$qXAJ+{1jM8i3LOIQjlE}4c|nc_`$8v(hGT6l1sX0Yc4Kph!wCMOHJA(h*^*!5F-Jr#tO*s{`!{`CAhq!&?8foQop9s5zfXID@FSh|IR>W8)C{2;vw?;YU>P(a|0mM#6>g~#3+O0dq}mjFCBpvC{1=i)CRV{yDgjf2h}R!0|+UTZirVP-FQ*z&a*CPPO;P6n!$&M`l%|^z7*0bHUmp{pr3a?S}sFQ4h}HH_@9aMQ;w;LL&q5cO6d<3V~35Z9def>rBTyC6D}*tKC`K#$&O2M_XCL&DOrH*tLTv(y|Jx?s2W0)Ke`k}>swj#@~p3MLGrh+y7g@Do{jt<3aZM>Pu5+gh+0&c#T7Nb>$S=oM;ziOg}tRh*m}3E_rw%~+!Z?&SEfRiNj+7<zkDN)jp|}9n*imApNGs)noDw5?1vvgFI3rlvIfjmm6LSjc7@rrT}O)9aXJ2(ZY;p!?3}MkEHCdC4E|reaihtn1?lZ_*fk7it6Ae;yWa2~Wc1nbF;~ILTqx>xsvw57@?fISa&D3NN7rHe40((GOZUC_$)(l{8(uh60)U-M<i)?9K+wUZ?}^4xXg-Ap9l72!>8!!l-o_D-Vb+(4j#m$T`LrL-Z<YR$LgM`upt&%3giFW+@SYjwmSu4r7?5g%p6tmEG}9&sq-EcfAmd*2(nPO+?RCnq;+AST&M9u!tV6)>^o0!DhN;~J%WQSxY2@XfX(hM|Rl)2Ob}Lu_bD7dS+!kkTzGbgHU*Q9lErhEDFA=McxxAMH%NvJ3-)nJ%GhYP*pv<lPz9N5b#0{H2NYQ?r^O>kVQY(jOGI}a9w#O|mBEu2OuoqhO+G7H}RSQ3zsP5SA1p29oAFl0Fa+3bHv)wM&Hp9^aS9!1zUueM%tED^K^D>jwTUw6I>r<Y$itZO+cBpC(O|O}^!wUTBYC^Qfe3_P^1CXToSwp__4;(dVdsQiL?fev>0TkT%N4P^Dq<+i^l5xp7ZK{t3)E^7~Qjx<V0LSl4!B&plIAoq!ZnjMmCs_BK5lO#6b2~tY+LhcCAbX*wJ(h45Zfh$jK$_vzOf<K(g7xxv{uoFe!;urQV_A?0rn~*1q%nO(E;&33%e70sf0P}z049+x5J|k!%BLzuK-m7tL*M>cxk1<sRY&cBrO)8Ip$j&$#rEsZ$thZF$$4R1Z`AZc{^+3RszW4Fn5mUgEE=o|o6P1O$oo>r4Ic|7Q7ppj6c$%WK{~K7^N2S28NVrU1bkZ~_=Q}4T|K$QT*U#`$+YqjfiNZxgSY<&IQ+`le1(JeIx{j%j6i>mu3Ijw<}F;y8tA%MOKsZvF50ECks`#oq=eX6DDF=lGV0{RDk#w|oEINpQh=%$uA~|CA?`!-t`O}^Dm5zmp5`uV2_U&BF(VqI+PAykF@`uw2vfKagjGuF)e1=yF2GfiF3H`NMww*5g&L#C(4*Srh#zZKz6mJC%5zhiI1#2Eps4Fu7nJ%43#{j!+e?iMutOv*oC=L@Luq9xzLBmqBW9=zFZGyv%v5#H)YRXp2Hah+_P+52(@6Ty*Xs(m)&$5Wn@PJ&okK8g((ykwO%Z`Ko#;#?Qn<*#2^cXtw^>)jH~z)q)S9YQg$s_mZX=iuL!7Od#@o@TurPM2d~a&jt1#*%o#FRP&{q)M$o8;i)mPq83@E;$uyDYcw<~zs7JrCa^cw&No5OmW*v__~JBOt(1y8_BEMjU;STNr_LXFeI^<>0nV$l}Kt&<zRC+G}&dCzgQ|4>VbZ>=3S?v&ZuI4i?0$Ku65PMdxbJI&FszYnG`gfC`SI|l;}777rM*vKd%-_VDj8fUG4UqD%#lyTR!kOn-T*kV#<)ixb)?1SlIHprq6>U*#unW1X1Y^&;|E;l)dHTsi?Y&tP&{Z_<7VYIdSlM<r0F9@MDR5*exl$MK)&&#Xi!M(<w;@HU#K5tG3&vk5?3kiFvleNte85lG2SU*`f{o&5OhJR_I%G^`1n}w~Io}ht^b}G^XzuO*eUjGzE6q5B8Th#o1b=LWi-pUPu+CEsCvzvtqAnF7wL4hwji6ZJm3@xP<BkykRZ(>G%2;gqedyVcyT)bU%@2&=V%3phY2)`l^3wOa^cu;e6S8XGH4Z3$bcF`hHg!6;;?>4;}B<dRCRF%R|u3M)%ihc`1slPE%<h5(#G{AED_=Q>bGFD<$(n6cj-&PTG*%6VI=IAu!mG9i3$Yg-=aT^Nh5k1GT2`YqMxkw2xVXgv#a<)V0`(vFIB2$=t*+<Q%85}qJA0m6P@`D|XCf1p{vO;CS3V2L!LMDBHv>{%&8R%U5TD+a9bUfy`$FXW6l=fLIXC3F16ijUHn3k{ta3A<)Q9n&~CrgwvFNLO7ih1T%H{c`sev-vHYL2!TXhh~dIzcdgIyYu(BTktip20Oc=z9|bvC;<l2832R{@>C+h8ecjzd`)h6#cg?K~Am+udJw8dw#Z`4;~mZxf|Hayr|}-fj{9<M!qu4N8{hcpf2!Y2zNYNZ+$7Z1%!&k8{B4Mjaf&XGRtiJ$9&t_pC;X}Vbs|E0zD>~VxmZX%n2xVF)2vdaXXk*j?j7p#9)%MD4cV|u>}y901eJS^WPqgt7<v_LOCk7e;{hYh{^<}nh<t8m-F^<f1e{P5Sim-*1Hyg$f-M{MCz$p>g~IVkp!4DVFvh?-!?<50_M~ad6DsLq9TUSSPwXXwu;=%x<@i{Saljwi=*JOwSwX3pHPzO#f&+NPaq2V<CGDYu4QxUfy~5mK@wj>FxxHsSo;=x?Pz2RfGHAC|63Khj%Nroz#@Ir34E7oLT=_q<*Gv!P`s(dH{g&O+;R9(^6x^}_42xvhP1$rnj9kD@B7&kS*6>A#uSjeGoQU6t<SQuJCYv@>m85$IF7~)a4<KiGxZ_{hxp!<Y>^;u?W`GAT<V|($@WTR?~xkb`sje#j&zGijFXm2bEM)*bU?&@HP1Derjrwth?rB(Vvqw9wSS~lwgz_n>|8Yb&U~St8~dtgSh*o>8lcfq8@eQ1$U(lV#fMP98PEorhP7c*n3D;ggG_&9RlTx5@DoackXSB6%;qAMsapv`2pE#`irjGLUM|+oSRv`ZNWETuH@T?wKvZ4ptJT8Ne<~6i)Z4k_UbS&6vSG$3aW_}j#}H4RWLvPcKd&EKt(!y*;?*PXEV<@f#vR7d<cu>H9uek##)Oua_(*G2c25`f5je9=Ek000!uG*$Qh&m!QhE@;DNHEy-beuC-WuNf`v>^|eLAI-%NVmIfIVNsBpq6v7I$N|r3L9*lGV}a7g)?QCkZ+Na0&vSW@gt+EldO)HoRdLMx5$rlmVrmDD$-Da8`AWDLg{aY>+jhWfJu;=5o~mdm;0^JPc(05c^~pVOh}S#iza-B2p!~>%!AsLdf_DD{XPfPZV%7AH;M#6-IS1uDX|Cn?wO-1BwJe<NL|Ie=0?PUR{!|7ULDv&$XyL-Ds#jgF~~t1PZ}QLKBA%C5CJhnAX6ObAdKhTJEFpVL96`^OpejlQZ9O)QJpzW&0`L!pO!0=KDRor=xjFl9aE1V-#W>9m_kTf`naOBodq7gwni0=%>)4AdICSKO2nQS=&{Arw|XR)R2ZOe{L0WHtx|B6a-5}X%#Vl)nAvhxj0$&8Xd&x>ku7}?KF49Zw1~~!v#YsdU439&r0PLwR;0`q0t0D%9nEuLC0?*oTiOKJ%ig8xli-BK0z&F0B@IZTPc5olinI#%dq9pOnS;>Wl&J9ZMHtJ6cv`VF7<^O#Ze901qFd_@9uK(b$AfKn|v`Hd5|%NN^N+hdWfB9+ZW}^3wk+~y?oPf2S1LHQM-zfZr-x%t7#dU6ZKkZh=*2dSs2PN1i`&p&kT#5=~y~2%}S(kWAN=9jZwe^c?86m5Vn8lC4^&mF<wI`yr>OL>$jm$;#!2S2~A=FFKT)as|b79NMifnkg&)xCCO%6f#6Y*dNB{5oX1U(oS|3VQ|*7)lasmf$sKMwVC(GCE`|WV9r;jR1=!_MCb2=L=zd;k&St3bK7du}T#HS%ib#5a4`i6@Igjb1h7}aqKphBr=LpMfki~Mz{Eh%?f-jSUnyVG0vmwd(2jvD2wEvi>2*?hKIN4aZby=^vE}@GBJ`%eA0{P&~nJX@}usn4nI{6Y{)s5u0;%pYKuRoFfqj=!tm~MrPZJfnhuB&A3e5r;uhbD;O72OlHLY_Z;>j#R58JC=|U-;NBKp7((O0gvL7e~4O4S8#0HY~7>(gYo|v$2}{s20(#>_1faj#uL+GSn?jftVLDOBCRKxVT9pH<~g^-0gQ2nRQP%&-;n2W=~bb45wDzfXG~8@gN}6F0%gl>92-w!M+B&R1^Cj=fuATw>khEI<8YP=(;uwpQ+vCj6T>Zg_Ub^@CQx$U!kYu0EVjoLl*A%#jEie5J(rx;fi-DAT7M)eY(3UIPQ5W-!u#IrMv^dviba@JKj2de?<W#`74M3^EX4d)MR?4il*P?L)X&ASu^F;hFi-jEw+z=w4?n>XCSr;*PgQJ3BvPm&2`n+B8pXLb$}s<psyYz7+@_|3`DI+m{0{p>#HpAdn16=gv7vJ5?ty%RyD7m#g(~O!U~)qJLPI0-5q?;R#*E7?Ec27d}DT;QMlq?ZQJ=^81aNrkp$oRYBgkfmn1V3#k2zO!Xv*f1u8kXluw7-8_}vlw$5Xdpeim~u{s2j5@Qp~lMk*Y+#hb|;@S=1L0k4%ls-*;Vy#O->m@|iHj93RZC1yj05JiaSct&u8DUvNLM*2%U93$p0)F2#oUn*;5U3_mtMJ@JjXYpP*`W2YydgOC6MCOvtV1LgbMSx#T}9Rb=n~%erU1G$@Tpy;Hg##l+Nz!479fDu<W_~usw=%T#X{A!0-Osy>MGlfwotU9XjJuY3$Cn0`B{%%^rX#{4wppyCU<#Z$Oa$>SG8Nbl<-AjGb6bo0^tJx4AI!&y1RfvFB&uhEXHzTxl0KZD0VapaQ%WPnc|8T5pI$ef&IW6(s$rwqtas&S#gIBEF!$@y3*wE7!x9PZ!JBA_mVz|0H;nX+OHF=9A@7aD}?dt8-|_aiL?^!T$t$6>0sF3%=3~xi`o=*Dz_6I$3r<9g3Ni3S~Qv;SLs(<J-|Yqm<T+0E8gI5kxrQcZ7vP9=w;C^Ab@TgN8ILmWRr6zgeqbKRjxY5Ft2|wRxt<h3xcmb@rMU(fV~8o2VQ5VUt&&I39xK+2@g`&?N$^EME)KYOIBu8cQs~lx+ayK60>ApL|`6n3IxIF@EgcopG6;a`G!l!hImcS)X9cX=&O^k@yYpH6iPxVfu1E5P99(Da1tgqQa5{%lV#Bx3i;TY-D<qo9|=~q^gi~DtK(Z)<`=C}e>Z)1Jc;KDM4Rgm!}BtXYd4W{K1<ciH?6^9=NqOH?6HO};ye6%ACdf{sUzK1rrEK{F|TH0#_+<&?-nCmi>Q|vQW;BsRoiYfeHf!`n$x&Fk>A>ULR?8$7>OFbQTMe9XRzPQjOr&ab5KmvR>5v$di26!GHH)-2@(A<4AV;3k3YvE8WKpkiO(k^*$`jnr5O1;MTe-b_9|Z<(HxHe;#WwLweJ;K;~WHW-2m-+x=_)MM{C8kn1WXyK1?pK+*-p;6&vLYBji?cLAwID>Do2yO`=e^>Jiag>{63F6auC7Y%u^PTU8}McMc2bcw9!%9qx~@6Y6s(30D7ypn{ZAN|{n25_A_m%OnIMN&ra!QULvOQh;|?+duu?lmGqhv{ox0Fe&AhvfX|5lrpZEqxEj<b{ofH3A&Fb;8?6vXFCx#@7{uGAPRA!P$AUaYx-PHRI;1b?adF|nad)}F7E)XLdiT<K!#(2*#uN{XO!;&IrwMq^!qm-jRH62xiWG`rECrdGO6!2e^;cBU#aw#k#^fSSw{Oz-8OTK-PPKcHteddIhZT<`nXZw`a3Q2UBC}AIfOi*>Xqlcl`rB*#GiZ?Ny5R9pGJ{rARzHxaKczrs>T36N5yEDdQ73VREOG_wF`Yqwx}o={FE#*K~ycwG<rwxDF<GqPy6m%X>7M#xlZOd`F+kPqf_f$JyyzA#wuBMGC83AcXSQm7s3EnTKEJyNxjgi7jlxn3%8HgeZnq+IP9`81f#+z2y)aZr;r|NIW)Aardsv&f=>jaUFB5bI!Cy8Kj8e{^&RUk7pLPGh0)TQ>mWBC&{&r?^|6di6l!WlhVhA!$13{b!pG}9&q}@?*IeFRL9`|$jai*NBl#7ZE;Z~sKy42o)ozJE{$j~cg>7?boi70&x(%J`i@_sdX9Wg`7ZfN`9F%kNvnCI;@7}%`)m<8uj8y0xCzi3WQ*sGfS%RwGWkp_&!!{$mS%wjwU;52rG7hEE-CkCAN&rUhNX@V^<9Q>h`s0dh?f6K6w(wn-4rN`p^Ef6~WgT?DU*a&&JI$)(PB%U&0Wm!JY7z>tXv|@V46l_2oKYoOqp}{-4mHVE;qO$a&1~|$-=Sx`?1yR`gq^wOQ0d)LFR2i4j@aw*cI*#$LNC__OxZLB@Z3NX)YS4-zypo&b=GIT0uL}gD8a=-Z6|#^ccejq#Ih73+K^g$6FhCs@#*SfEhfvAU?H2!r<ns&NjT!TelJA{9W68edv9>k)*E7<4X_))7Zm_kRg{DSZbPYRPCz2$R2%IwVwWnIxdm!x(1sMZcIYAj0Hq0u`p-@|FbaBGFwaBK96H8{k4!Haz=>CSB*|ctI~H;)R_qXV)#W6zI?eV0Ne-hj)>;7C%Vw%p=!1tj{yYGOo#5O$GLODov{slFF}eKy3@?BC6pH|7e3H}tk0?-81{#>@ncc3|m_ekGAGeeGQuJ>~l_y^zlLFH&UGQK3o{|YZ4Y$9rrw7oKRaY6&zBbG1iHSmqlwuj1+61X?YNT`tLz;v19hve)Ww>poE%b*2Nv9HeS+mTFgxy^>8p!KNPTu}7OjtGXTI|<$iwTE=R=)vAti&^LQ>j_|fi~hqO?&VZ#-OTACv6y7=@Tflhpvt??y3KeMiCx8AabcBSi>?XBvMD%8%u=AU9kzKx)Zf0RYF9vlyDO~4WOgNo(Bm9Nr>MV3~a<576Pwj&Dj=zxCO|mSDrq65Y(tM>RwrM5EI9U4na>}mTDRYwy-?2ur=VmLkrMqrRby59m$7)svAh+4+1t`i7AWmuJ91tc@t$kN1~mJErH+P2d~o*X&X7eVdLOxdqyvK!!SI3T?*Nzs;_nAw&oz1l2xx3b?`TPFeL`Lq|@5m#@6+DR(gXV0Pi>6o_}%RGP5VCl9D+4OO1oIwX`vuU-Lr2Wf?>dR5MX`S&ck89b*7w1%UY487U^0!pjmQbt>>1z9k^tie7ZYvW^N7e&Tq*7@TiZM3RVT=rn*;F<MuUVYjW5(C;bT@Mf&O&D_ypYEY><QkDqnMHv>D+Otoo>se0aAl8DwhTBT6X=r5Ztp$yOvy`Y?Xjp-8_TUZJQ#6r{?ubx97-PQ@ogNd&`u@rU`}Ryi@tEKgWikrh^*v+X%gSZU^%SOOYyWj3>m%|Xa0$D=0$SNhJ^;f*f0}^WbZEr^2DVGi<oSh}xTf<@A%)(e@@>-rTLLqlrUawYg<}Zk+Gag?es`>;A3)@{QlNOjefo4gFcSynt1rxYIh7z7xc_F*f77eIZlkbR><j`!ZQKf~nS%DKFX)uPo3!bCSBMt-)!ramrU!NPCW_k!*RAw<yhGNT$6I~{q$2<pQX>nn6?UOzWSh-N+zB869snNz!Bn8qV0s#-U~mZkH<C>&!L=A+mxZ_)zgug>={_$7A*~c`yL@x^8K)Xg+;Z2lux_Nh?j<jWHo~*_g$kv|kfwQ-jJ2YSDg@)tz%Y}x<ZWpi=kzf#Cl{9610mPKqAtUeH$35&i;YER^i`Kbo>WB_g1orq);<e@IH<CvjvL}I0tQc_t)#NFIfC#&#Z)MhYYebe1wq$>YVbpZwS}Di_4}f1W)lOhGMUw-<doppBe8{+ERvF?LHR-BXTl3@NXlj-@5Ah83sEK{zJ^5WEiC?kK-<vv6bg?m<6#qbKH{H2Drq&ZxwiBP&6S-cU^^#$fCddM<bB+T{8M$aGDlAkk}ANj${yWDhSjm7T0#X`Ay2nmh||Ir8b0ptAOIus9mvF%=nrod@bR7`S~sMaB=n&p>Mc;?oiQnwqaZ!n1epicHuZweC3&!wHVlCv#}8!jd`RAzKZ95FhgWow1;1StV^#V>LfVkRLEsuQ#T`=0PM+7gK|B*UL!XR0weEqQe>HqB2j<E%i3XR&hPXmbp2;YwG)Wnj%zgd-n%wNQ(U%WYZO`58HH2lc>D)!maA7r#3le;5AFd#%Lxj%6sDl|^Y<yvIfh17`qNweQQ+K*ef__hX+8Ym=(E?LloBBfmTdYG+ROOzq<aB!1lKli!b>*bSZp&!QUI%;KUuleaaKB}tz!o$`*!f!#(h+h^sY##yT9{AYYGZ*e;;--s8|{Pz<P`{aJ6Ks1ZVIByFW}L8Hvj+|XQR;o%Sr^jH0-zo&}N~H7Ql<E>n(kgal-}GGSoyAlDudW0B-AXAW-oUHF^8c8~X+dY*8s<LnW;f@Zg(y81fB++FG{fw*x|HdZ6tlYn`!9SEYKLWc4j#MG&(wacj2$Df=9|MQrW`+5ni&gSHAV+c`lXo9lyPTH+$!E~DM~dss<5WLOr-Ix<qR<^XrSEEG);!4m%z>mIye)w^ZGk`#*#pU-I6oOFD`ghlSQSsAi~uRT<MSJ%R?$}A3_^TpAK23=XP`Wk5*;P#BZ^cZwxFi`?G+Zp4qD7Js9D%E6xmGwU`-J<L~>w6pKY_HJ=s=4iVk8izkK#D!q06^Tv)Plxy%j&&Ua70}w9(F~)*COQkTm?3Kd^HzvIzIefSq1@|?Hw3l9aW~xM6Jq?(;6EW4|Rr4Jv7>PywIL_SfE*Etv@HM9kh)=Sdg!BT1(>vMF2{YN+Jm34Z$HLIj~)RL_U~_F6f6acqU=NvfMul>H_c8nh*@gI0EAx4crihNbg4~o5`(8kOTuz5}Ccijz+dNi|+`TjWL2)Lect;1P~@OkO5$W<^uMTY)0#YH-YhFT2y0OVxc#!n2D%E3^T&eeat3vKFh?HM$zmB1!bnyduA3W^(jK~eZM3b+#OnbZCG9x3E!Fq0J`bfNI(t3pXe*mV3t3RvKj4!z_n6-52S27Wl9g6MF6HEJ_@k41K~<~nND(CIsiKWH~=A}U~Pt<^`<U{MLbHHGW!i2p5pupCp*U>FGPqpsqGfg_7L^b#;mM-1I@Z7$!o+T@q{@TCcY_88%^6|K{I0t6k83M%=Iq!c81gD#7tj-<YnJa3AYJDqJ%#G7(W;cXn_jp6CMwuc81~nLirlA!pH~rHo14svK_Naq{SZ{=GL<C!YgXh$oyQh73$`@>3PPsR&LpqrC3hbS=v=?uA)uUQ-vp`v@ZdB)O<Zt1kFnl!3E9YGtEwf=B|+~NWquL8A3uVn?RXcj<exe6f6$me_Qv_$MpE`xaDqB-CQ&xC4_OPgFAjclhO!apn)_|!$d1jI)m_HVi+5b#E}va5y>D)W0j>kz{&wX2T|fCtgVEhVgk{mNMcRWM~Owv9^^V=<*tQ=NE8l+1~-SZjJ7EQQr&)Q=%NZFKGk+5o*80kLp}@#hjiE`H#RJo8r%71w*jz5O<}-c_H?N~7?J|+xfV$n%P><wK={q@_V+2Vh!`UjvA~gt>AxYOH@{1Vc<B2Ax9wki!GES7{YQVe|Fxd(|0~4e1g1Pa?#EM!Kzg9ytHfcvtHD!6_}4uj9qHqAx4Yt<S`gy7{5%vCfnL~u=!JcvhlFJ%Ipc_VN%S_if%NpWtp4^}{#}0a@w@wWH6eXFcOm&^s*qsx&vg2~rf~2LVcp<!!p;V7;hLqLzOvNrc{tWP_q1OA3a%F_HLo|@_3BdY)9<#=!&lmOn?g0&tEGqR6`>8+i0+PxIaQju^22-n-W%@;hru+}W+kmPwLNJa$@iXhsF{^@hTfWoTry1a?N%n&VoBPlzJ}12(H<6N%NBEne&N}!+{Q~cmky{|MBo4@R!*0{9%x|ODD+UfoJT<_Pj74`j29syFOaxs5t`ilW&(nISCGpscM3~N%Emv#+N0e<*@~XBkq`aM`W>qFUg$;QV){cT$APQod=-NJi#y+dVGkqATzG3zT#jH2_(CmE$9+;vOkKh)L{SwC&koF9nPHdqm2>1bhQ1|!s)EbY0d!jS)3MJFnrTDV`bbXLDmujgWR{Zi2M^4jQTDe9mcUt(45P@4{S)TM;N`fqEG?rD;M8oZF<*qZJ49ON3ERlhEq{X}JQFq&EYtzVFHW-Zi5AGr#t)E2QTrzdx>4sC2>zg0MT`V{zf{Y)m(RD|a~eiCyr}1gpn)EQL7#f(c^b35Cvh;%x)gsJfO>5`qYb{5gNLLb$)B`R?^v4D%@3Sh&e?J&C<U$TKmdNWU>1$iKNEy||C&O^LdVlg_?tfzWE7q*pSiF%rS%K}?}Ar?fxgJDOl5)a0JWB8Afj*~iQDax1@c}IyF<l%iXTLTzy`iGrkTJ81M|@b+fR#kl=WFag2ZF`)44?7hr1YOsKxZ@7-?pvH|M8~QBn$J@{$xMkNa)fP{ChGZs0vK^})zMi*fmJ=Ddvqsv$&vq2W5ewmYAMoetq?0)}UJI4eARe)sB6*IA$wykFuL<|qh~9>PCN%D>$f3Uyk&%6SXO$+XDYkCPe#Mev#<42s)=X@19O$p|Mz=99=VE&2+=d@Abq*CFlM3Ct7>qt(Wbg``(w%qWyuyFAj#RVV}cwtl@l<M_BYdfHvP8apL1e;OLDvXqTl(dk>V_C`hH>7WLjXK}*h8jTgXWHLZKK<Sefi6_y}EzZ};R(IOG_$mxaW-V7AgVC+Ua07l1&P<dvL#5W&rikt%H_f`wu~l7ZB4H<j8Myo|lQsQBbO{)u#5lzjw|_oFCc3<vg<7k2E@<XYk?Tiza!(2%$&#U{$sJd-WI7rFNAXrk-ohDx4rGifa<_^iq%$VY0Ibz8Q;An{gmovpCum@(sCs95TbZJ_nOP~<LJ`iJ6?y*TBg$e;A8WAV)E$%_!)?X=@DKqCi}u4_UV7>6CPw+nSQqkswVk)_^qfz5C*gLDBt*)vx@;(xS03kbV?;Fi$ZM{;_Xu&blsnFxpTW0&F0rmOn_I@n<6c8me1qYTHY=AWh>V^)eI|V6VpV}Qz}Qq3_W{RVwln5%8NZ}MD64E$pW=jx<vkGDH<{EbQ@Uq#sJ)pKeoT^2t+-PU_C9cP77;*WO>8qO|CTqXAV|z{ZX6rGs4QO7PzwL7ONDl&g%bfo2M8Y(C#;#@VJ(NQwCeP}R@GvyRhjD{gyg>Vk2CGDq<NZ93bSz44)G+OJLIW!e?@OgdXN#l$2xkx%7wvhTOY~8tpprl=So50;-sAQ{hn{Cdmm$+&e$Hsce@J<mB4%|>+FPcTJ|<M4p=4+jyxNe-ShnAJ`XWG-ma#&Wzo(nzBI9H#ooBnrM@|q0!~LT|8nO%-n=1wMcaJ`Y<dqkPv^$tum`vp{&LxFrpp6B2<Ww?<_~b`wcXK4&MS4DC$O~vg0UUc*PjTGtKt`|58xOYz&xRfuF1_-(VjjSZuQLS#pJlM6Ut2wN}=~U|1tLKxkmSxH8vXvIV}|X#goLbgy`=N5LK%IjULx%TM&Ao2>tU5$sE${qGC$8bOa%#n=kS5YL2H0qNZWu{TLeH7mTHXO1*=Hfm)VueenEjWA2V*&&&gQN(4aVqYcIWf2{typiH*$Meb8AW{GrQ`T(L;%AbpFR18`){xxM*t?fgN=G;VrGNV|(lUcL&EJpKun*$U63gT=SYuchNUvk8OwECbx^3s(zEouoy$fqQ#l$x)%n9Z(33y*Xel8{mhlf5;(2AiMHYePJ_7XfBF141STfowFK-9Xgfc8yiJmT#-8%U%J$n?OGVq(FDhFVBHV)>sqb2%B!%JLRaS!y(p6Z$L&;RUfu5o`|(wtc>)hT4G#tnmQdZQ6V>%@dIv0atNTU;0pOTu*}>98q^IbR<AGQ7Y*cI5p0nFnrZ+H44|bQBw=J5wF3a>1it{g0J;E`iXeR%Nj-AMei~lp1*&==X@nxmAp0^E(o3763z&#|4bdheBMCzzW}3uPr6g_mSUkT!lcmPkAv6kQQsqLOevn8+GxCd&LK{H`0TK))=@1iCeuKP<6r@J7nI)}-C&Zq$kJDIhWFf~${8`=@I3DT4j!ocqeWPO(QH@2h+#D4hL7`7o!tFm$8a0JUO=L<cO%PH5ObD9!!41V)RaYyDg^oJ@s-bO|>c$Bq5BtMk<dGEW)3XCgbqQ6kD8ee0XOWk%<^=h;8`sB7$&jFlk}|5EG3P<v4rBXdbC(<mK__3Tm+3_Q*ybP%OAM8ed%PUkDjHVf!w4tlXH%_Od38c^P?=`475wYxXqCj|z%iRVVsaZZ13ZFgxS@Mo8>3T1BV!BKFzq#ttN`<*D3LI^;HjzNkfgEy+3TnPQ)FK2AJ6mIRP2|@OxiimnozhIo$oYH=qT8%8N|^HOEt@B_|NT>j6F<8ZSq}Ylj=<p8k5r`G^e^G55JO7M@3Y6OgSHxxFRknti3hjjb{u)>h{V*JOR69`@ed=po5ZA6^)yn!@f8Z<&$fuhO#?IBSP~_OX`sYtM#IyQTBftM)Yk;ijq4cWRf$wg3P$|5-8ZYSj1U1CN$*;X)KZ{<{sT~x@;OAi=_0VA!?Z8Mzxzb47Wp@f(nzpR6p`MjCNAm%o0RSNAw{_Q#mSTEcs0gF}Y2Oyll7$m6^~<%Hv`Aso6S_*Cs49z%rI4N2=NVk~NZJ&^al|HN%o$Or6k+E_XyI-6l%j6tNtOj_WPwtLXCBea1H#l<-&`x^#%+dqXRL79d_>G%k)2Q0mr`E~SRa6zheg_bhv81uo*nYZk$>rl-v))A3q<Kb)Bq83W#fz_TRGI(t1vL5TF?x~Z%#VP>|ZV$T=gI8L6$mF7Q}5t?hHM32lLekTO1fL6Ylg|IX&Ayh9q$xNos!=*;VDD%7_WwhKSM5savhj*xBs4K7OgMttYFbhg$BibsM)dAxW<AThPh;R%^<D86?B+0M_SV=#u$^m4f<~27lyNQVq1RU|N(~%Q}XcEf0s{q((y{qFbj(`o_@$Wj0SJeb$g8eu%Kntxtc)#%fN2}?ACOq(GswPKE6D;#;{m5VX<tYW_|EC%|FvEp@)b$d;|1vb+Tbx~Ur*Npc09%cBD}`HXj`q43D4mI_>%gR+>Tr-xk;`ll)*J3h`axwKbNtxZMgw)kY7|j!2R=>2^6<CP2EbU7HL8mg7zz?xoX+*2og_XkMEz__#PB<|QKCcx&7@7};c`&DHCC<}5L0F8l7fvqwY_FBGvniX=*JPwo^>0QKO8p-5C?PcZ+Mw=xOUm}=wvu~xy0e9{(pY7=)>ivo}p19lJ=|(6N`EUG-v|L%`JIuW0IBR7#J2ZJHVC<K;xFX?!<nS?yRs>)T*cnWgKL9PcuqaGm90`f&IVzuZD91N5)ss5_6mNEH>s-hzH<UC&GSB>ph9O^)>TOAY_>Z9mX=KW?MK7Y2M}E?*_J&`3$()!ghZmo&ybnJ|N0Lrv4)y`~ruDGJ=ut|B^S!iqA21(KKH&_e)sdcZrIp>uaZHRL2Py_;G+0jyH`cgCw=;D2xOk+7Y3=hG&RZ0i(uB1SS_RRpNbC#kvp`$uPB)oo#Mg!}@3vJT=IaFB>TxssHY%1n42zt4O7DfC^E+sub`^ZFgwBY0IBnPmdR*5tAKwLKXzc8K2a?riYGfS}tTD0`+fjizY@C1X>n_gGraH8n{T;I=W>cJik#s`}*rEHciuabq0sNNBuHB;g~yxWDKSr6y(&1Flw9))ZIQn(@i*l%@_x?p8tZ5`keNd252CTGMwvHG{;vN@fdOZhl3h02dN5a1_Zt**~%NGx=&9dpmZgq$iOIOV2znMfkBM=hvaR`8zUh20nctqZom0_rw%s2kdYUC5T_ibJ#OQ(ME`=o<&?{+`Nt$Hf^UA{<)VxJ7(>&qzW|TP?hWosU|MQ;_{UTPw$C8bA6D#}?-Wunml_$S-FS}0d-l`zhdR@yTkfaL((|`tf+V#mu#$E&hNmTqb_-{6B$Srsm|df`m2ObUDRV)0#R*p-UE6%|PhGj(^{tM=n);vzD1re6F&H}N!`1~;fwGOm$2+=CnYYNWP;tzV+)(%&OIWV3=eZ_v3Ie6)qO;n&6REMA6V;TtedS-*@vVa}{{RYD0e!o=SpQScIFd;ns04v|fiw@-SsDnSZo?0?$52Hi?-T~#NQXUGq-z9))Bt<pr|&qaH7sJ+F1r@haBB9&4&0VM_1go|`;EVBKVyYBVilLY;-D}Yo=bg)1mlPm0W-}htGYvR016qIi|Bc?U{@ULRZ*(|->G1wQR>6lc*jU{G4wzo4Ieq-KfEfnt#8z1q8S-ZG_PNIDy`o^v|jsOl0+N!hBUf-=AL;asP_(?Jv1U#vTmpy1lxr^s7;%h3h;BfmV!yex`pkm7o1O_Z;Qw~pH?(xPvHUk>jWVnX_lGWw)>W&*IDe=y2qbOIl6Yz%W)YA-kQWhDP{?GD6Qd!pGB&qz+33ixZWFZ(h(t6EA-R4VQtoafIWdhFR&pRAKxUtnykahQ<)XR`C+w93-ve>pOgkNz%a2NnWf144dv<b1xofd8Rde>vDM~o0VQ>5@E$-()F@N8i7{HJX2Dy^qUXI_NI#ox!trXDLQ`>91VBYW{2G*ut}otJs#h%O%7JUI(sK(%O!yyln1si^fY}+&veT_7kIQ1#@J&3AH~UBic3K^kXP_s{k;35V!1mxpzE!xnoYv8l^zuB{lY|)CmL0n=rGRT~d$V-O1;kx*-uY%r#C~43P78-iL`35RA`RRmyGvGt`P03QZ^=h;Z=wkjWK|oVD<%+%KuvG-t5%R(8(ioaH&194EC6&;#(w{zJjKNccHk8T8At?e7VS5ykMEKH!J?|GUPz1Q|NaO>j&~EI<vtiAVWqP!v1n$=S>q*E;Y4S^5_u|%RgouNcW#!Q5v_eLk#Y>o>$?Y(6wZPQo$Kky-l++t%`8UR*#jWi{AQP?kH$KjG5>9n=B?PT8sg{h)&i>y;n>4G^KXkZAo$d9dl7!FIp78N-3Y1cfA=HA_y~p9sZn&ubpG#u2+kmeMTxJGw1m$<$f~Ed(_@vP)_S^Wl3>`cv!n0iuMLY}wA==PwPf=Rb2#e|n7O_7)|1Y`1nK2P6ujpLIn|iMx)uqrIcxWpJj<B9;6C>8b~A|=_P}{qt;TZg|DFV)D4ty@b*&t>OQ&SnKS(wI0W*Pe^9Y*ZbVxq*TzPdBR?MD@t6UxuFVaX7UXCZsHO=_qHLKlu_mKqIVK9d;E)ZKgys{_E3#UQh-j}9c?Lia!1uJAm=fM?TVDPMSO&Ivye76O6ZY@zvx}Cb8JGGZJIwQm1&mBn^>~=E51gp$czh{yFupL1Pey`_HU<z}^VbqYyNS51ynkp@(>}7##o+G<JRgycG5H^=;mMU_TeXd3zbjsKA4J+~LRnmS0<T-;;Y4zkPdh6BI9ckWNIc$xx%CIDLG;-2Zf!{05iU9Gcdcsj7XZ8$J96%}^<91SI2G7#)C^t3PIr*lt+;+2>D+Gx!K{kFkpn!*oOC5)uW;fITV*~}bm0%k{4^O?vB|M$g+srr7Dwe7i{;JO$&J>tM99UKuREAU**^S`hg^6_gTWW)wt`Ro`6!~V7L3e`7&4j3|XP0g+Zg~IDtpdVd!&|>#l02_|mIOPLhygTSkbAl@g}lC+vGaokox>0nicv#QKi9c>xKzsD$3hvU=tL<3=uH6l<3#wS!>}%X0h*?B65!cw))>xD3y$Bow*de^MvpC%q0C&D(>UyjQf;UkDN2Nyhgrc;Eh<F=+lqMl@#I3Rzlm#yg9|$&_9M0MQJB4vW-nZ?!GeOVmIBz$KNc?!GaC{NNJjmgz*uWQ-*d8P2NY0?6F)3@SY+u{!kB8|0fckuYUJ<=PB1ZUm0BBJkW0nOci-b33CCjFw(fB2k~ZYPO+U7@9z1xc6R^T@16)N?k;se>CwfRN<d<tH29SgbGsF4Me<+6T^)D>N87lM<<wFFTRRa92+a)Od3Fo%lkfr@Tw0bHpi#H0g4fsi;X<N*ixy_L|fM&hk-sFy@XtCn26Vc}Mj+#1v0u@<PHJm9x&9E6JX?AxB^9KV60`OSF$Z^v+qG@YJ#F*kwt*ki-?g@p2L(vT0q8AFCPtz07xW4+QBla6ij}X1P%5l47lr-BLASOMO?y7l<6F`{Db%|gz*p-5Qx?C-e=;AGL%s`5zJupb|xKt?6)RP3(?gQ*(&BY4t(4>=Oa7H=g{(GL0iqKf%1LM8%M0dD&-ETRa;aZ=h-KHKGS03O_8xS>wPQLr0iWV3<!}dBkTu4~VCn7XO^Ut6R>YE3%l@@nK4Tzs$8KL1-z^BkpAbvA|%ONF%PQDWJDX7ojF8Lr(lP}0PBfarznOU}3O!aAiFCtQl*D+-a+E-^W39K1G%!TS$LT*@~Hz`@eccG)4czuglMW#48d_iSPl*Zg|fn9Y1a20zQO$_s(L+YIC8v>FsU@3I9C@oncd7Z-e3xK3QMVj*9dHzvzqKd5=Ymk?F8WKNyQtng)&K61BA<dhMS_Z`&Mm951_c+!s2Y-`C8(mkelV%+eM7#6QX@U&j$pMR`RZduKTT$p=0l7yl$m1*1{;u2nH!us-3AN55mPnu}T1J2mNeV)PwaOnAn65J}l`d;w4WMs$Oh3rH6H#NUrrpXMm^ZIm9t?<f<=>qNa^v$x`mqVQGy^$|l(d1GY2n*f>yoJaTmSq3)8rE=!t?i9F$(cyPWQpEx;{l8$Rc+xc^+DaucfoccsBh4uEsNLRGFscVfsphOHLI02}iP78BKm%blaRrKmGHgeM&OmQZP7*6xMYvUi9V%XOsw>NR+rEu=o#hJGxzi7S<DxK5pU8l_qu{zmDSDuHRU|U#jIIG)CZC(c#qp@tww!o3;3%a$iJWy|7aWa>vB}2)s)g+5j3Wt$4ysmadi-p?LIX*b^?58fP*#y<(E`5~2}%!%4<81b>#-qQW0u)D!v&$kzudyU6QC)aZrYw9{@KwO?P$l_w;h9#oZEw=U#`qc8KH#vho>$naCqmhDO>V1wa5Hw4ZqsH2jpZ2o_$%?A6^<I@Byv<ctF2CedjK8c#z+3cZYJ^i7@7X(URhBWC|m8o__{4Wd-RPFHp`*&?q#5a`Z9tC40@=7{X1*X3xIK(3y@eT>vhE1#<i2H+fLwF|R{}-6cjU{Oh{)XZN5l(Kl;ew+_Wr3;U?~G!+iCH=P`CWN!Isz;>+JPJ(KOvH1eg0GE^dEYK`Ul2%bC9Mo?GZtiilue7`J!r5bz%g#5^qmiu_aL8QnKTrKbp&bwMsX6i@~>>CAz^NkihgydWzN(F~1YSP<Ws?#gpBG&Q_>7^yLPK?%|tNTIk7c1+=*B*4l38m{c-9?AOkP4E;V_^26$n4AozsV=~64o<@)!M?Xt!+5FYM$gYkIlz}IJ@kzr+Iv*g-gIntv{4UE$2*T*#vJZ!;_`w`Vt^kOaq~^dZL-!6*f7Jf>AtgA2C4PJUWhjMf+ysMdW4u|TjOl6f!fxa@0)tp<NO1gEtmrsK_09fw-oPyq2dIjLvTdweX~4O&RnNQ2zI)}kW3Xp=8^li>ePn2V7~&x%lA#9wcG$gZ^|e_r0T|YPmi@F>70>$OkmZy568!1E2}Zoh5{N0yaIM4!&*aFg@5FB=Dmj2GQz?`0vdtVP{q5B8$LNNChkbFtLEbEck*G0(q0E55p4PWxvNX}zfe=#3C@}%0076J)A|e0_2EoGU5c4fetw$JEndh`;NVxj%^F=Kd%ri<1&A}(w*!31<WA!gV8+e2oz9S@*kjZY?mfkyu*F$NTB2rX^H{{;SsGtj`gBPprMKVwT0*MJK!p4l9_7Tm)r>^~MEIQ5NpbQ1wgY<`XB>Gy~H$cjyG&1R89;%B4L&O^bI`_0KM9@r#xDA9B!&nGHFfwz14xkK?D2!Pffp2Y2vmq4FADUKShLi4Ni1p?0S-w@^vTvJ6WcTLMmR$MD8IMuwVVIh!0{Q~G0;U4ay41s|SLajzoR=7)L}L_*h1Vp>0_LHhh)j3^1BWT%;4lGTPC8HdI*$`CN7rEi5DyHZNM103obh`w$as<@$>1U4;7u!N0T|!_8fd`8wN<0asXiTL8?ifB5P5j+uo3;MD_7@=GipsWiKxa&%pM~rYLbcUNRHGbJ*g1KlGrAN;t}I0uVg!tF14M~=}L3LJz<(3ASj-VoaU+GXx4fmARH{n)BRFgWuC=TwUpjW9S{x_98@N@R$D8@E+NVjtq}|&Jh+mFMpT<VB1GUo!5<FC##akI-QD^B|ED=~I+^Y?$7<JUh)_I9FCyZ2h=>5<0tN^XB#-M-bUki-Q#KP=G><AdHZUjLdqHim5gZXs_~9<V3u;6J4i69u9-@v!ksFy%Ap#L;FkOtL2@euP8XN<lSE?>q2}>Nn5RuRs(`Hbo>mb2`NQ7kFyCF|e<O;YDnc$MmQ%}|5+6NC57&tJrS83{;rRx?05ELS^wzU*bQv@kTRI(9t>*Ili2oO3~%TM4MH}J^d`2Y6^0n|9hgARN)XG!U+@l&MfWHiv40SK?a0S^ubQhp#Hi%={Ka=jIBJVaBK5nw<@gIW_nF~Jex*8>!YepKMdKm;Z@GTuW*7(&EB_5T_@Ez4nm0Aq!n9v$Mwkq&xu&A3k72f=JOvu@G#qnaI@ueDRHaQjXeA`lXFTX9#15FsKWM^NF>7p?fx2xB-gIy@5F%p4bH<{yX79+oP#8d`bR`h;`E)K;9Ou8-QDzy~c4PZgrtLz9v7{m&PTo_ckn-in{J<tIkLS`Spvfd@3;0TRH#!vseJga`w8Kx?fT_y7eg5Mcn03l9<^)in>tq!a)S0XX0S5?}y@h(p>`RH|Mh?ABI1(R!)P(ydjZH{Uy1D&g!oif)ypsAd~E&5?wq$*otXj;poVuQb(rZN`*JlHWSnD$!b{==zkaROw_Tk7~`6yq?{$G)+;(UNgm#PZ!@BUF&$F0rfK)-%D?&g2H9MP*Sl&&pJhUC~s#5@+66)4SKO~s0Q26z-T5-zcVrlpO0}_nWt%6GS>5aMxPe;^#`+^D4o%xY3cmvAK#^|S?$KVlFc3ftg={5ds<%d)1lL;kgI9*LSmL?2T#py&L!pqju&D`OB`TipI3q2<sgTVk`6d=&;@dE<MI-pI~b=$J?P?o)AE{=c2r=z9I_VH7ukOYWxxzhMVbAkI^B~X1!@zfP{|>GC@8H-;5(+}d_o>gIJtPib|^atFI4y^L*BcWa#co!s(klCVj5%N@nOo+)Y2%=YH{v&X*?bwcubb;?dMaS)j>>IxYTrRZMiwp_~z)+>Ya(rf6<qwSkg^c^pse%<$|@O!o$jY4+jVff33f2;dL%2?u3;zuCl9z5?>3SbJ6ka%hS=mHJVqN@<J-`JJlU#9ZUL@@~QZAs_ankVDkQBv{P}i;Xiy(p1#rNUt%`z(f#1HGv+)ULdnt@uLOyenc1z=;c1$X*so<vE5dA3Ay)MkOBzRR98B^XCqj)A|9Q}hpv~JMO^Z|4+!&TRvD_jiff5EpJ6ZKM4rkLYB76^n>D({A<$9xdh(;kdiq>$ZEk2VIv+_YO&|sv6!>~-KQ_r$FGpy1S*(I}S)Rw_5gRf(CEU2lA#FM&AEX%UGWmj?Iqz02<FbCrWckVP}$J#ipar$ABu3(#Mf`xZg7)X`vONc<2FfCZthG&eA;U!+Rj(S<1u27ZyF5r`oWjQ%BP_?<JRXk@|kT)@fOHFP%+u~+!Gb6RmI1CpiCTa#O<1!Y-%Vb)kCo&nHmuxI7aht^6kk~5v+Q`=`p8n2$(-Q3-E%>rn!S@murp<G6QD}&bO9-W+rfnIiWh5LFyqBv(sOqY=&M6=Jq!XR2bYxg2KB3}y4ptsgfzc_h*SftivJ*l(rx<yB**+RokM8;8VC3$7YN{{MOp^46ZYelXiAC-@W+Rsnr#$9~iVPSA0i@#P^V|$C`)Z!fMLbOl->sJyP3o^@YZTJ4jHFO1FuEwkuCVchF$W=y!0!L9N3$J-&+F_@gihfG<DboKV|*^o@9)=ezqwVmMA1Mjc~?Angr|eolPcum<k#i!d6rHH+$Jwyg|Bl2E7&_;U*DeX=Qa;7!wKNg0yz57bm~6G11wDlhhrzDv7e<$U7M)s>kZG=poE;)PAa=}jUO9VMMC-Hbt*>rx`M-RJf59aYMks;CYn(@njv?uk*HI`hoJz^Cgb)LXzyKMu;hE&7T>cvyLgV)PfJ+e?kyLGG;4(=Vcl=)TYYwhm9MWNUxQ^B%Le8`!g}pDt)HjX%UJznmTgZagA}pOs_E^uOv6bE;_%X8EzLRMvS{8WAIe)y@2pcoI3Fuen$ycy$@5-RUupaW#i3wqG<C|d$t7bE`9zYTA}g`ttm{_mx1H*~Djd;$362}ROH{rGmDVBZ4*VBSDN>uAu6zjxnprS$KZA)nW+_8w5gXU-<O_JTd!1%q=>Y-9l>NZAX|46Ly(&?MohmtP5--H_$=53EY*6wi-Sj3rW0mH29)!8hXr+juW^>nI9SvHkUM@UkmNo|`>}8Uti6N$tjdQh&H60?)u~v^}l`wjwd10*ZUF$BbH{$AUr>F3Qqkl<DsQYl9?*5-tt3MUpP6wkzk(9|Ng@wykJb%K)3=@Z@m&O`4-qVz({6F?OC+u-z>=R3GitL>3q%`bAVN~Y>DMk}s+Y=c}`zA6xCLz8PHqHF;coCI2ONt`n?MUm4IMY}qE3K98?2HSn(ZdKvOGXSTC|yk^5-BD1y?(7(GW_)epVGKOsFOSk^ODDGvd<`q^(4=#p3|13C01)%^6ItmucTFJjO%&Oe(e+Eug7?f@;rS#1R4G_3m#y1QXYLi_E2zHNI%c>Xz-88NHV%3CM6`Uzx>2oe_79j1wjVu9TqW9^g_!!V#Wm1bR7c00Fj8Zf#rEDENcIDgt({L>3j(Fs84FD5I2FKZ|usDiNj(46xfNQCzwEhiweUo+u*6Vi^ex_Xs4To$*hg-G0)c9@Vx2q-Psv~xwb2Uw?YqA_?}DCT@ng|kw^@Bm?V44dJdxa291wAuAjoUG>6mMq*PT^J$&tiRRRYwFkEG6t06WtG(1nEa5jq6DDt~EO0;-w0WoM{nA~hO8?39%Tbm3^11(LoR2o=m8X%7tGXlATFS>gRt9q+esLq%lf{7YNYFga3DiSTo$!5cE4RS_gLr0v|8j03C=z#+W15ql=p1NJJYB6dO$dgDcLNYSyCNo--=n1ZP;U~a!JE(_jTH_MZ2}Pk#B%MHyP9$_bkv@64dC#&e%c_3ci<z1{67qtq+EziVl4KYe#Ol^n>#nLS>#jQMrzVrPU7~h*o@H5<L}HgJKCFV<CQ2%(K~4o}lb%4^L|WIfl1esKvFbOiZ6+7Fxvi3w)GVvA8naqbHAZ1s6jh|Cn)8oEQCTh{LxGaGHRZ{tNE&lghu#AR6<ToM+*b)Ki6g~zG$+-htBL%KZtP-LciMm8pe;DC6Wgx<fyB+WZ8#8<PrE2+yCBd8pUc}XO4B-6VY!kIM{at<;Z%*OS82LJ7l0S7t;8z+<Mm3?eKj4{X~LJYtJ96q)k*1Or$_5v>2w`qqz+|{;A?4$GN$+rr6j>8-^Dq*k6N~7la7MAG<{Kep^M4|)IRgQh!AR%XWd~mVKLNEKMm!B0hke})HJMBvnGH7(?9?yB9cyJBB?x0ld#DT<iiV9$`J*mY?h=Usf;oV3;+NKfB+yM004*s<Wx6W-<k+sXtQpL)j@QX@|{F^pqWS5m;)9gJ(rztc1Mr-xYw|tjEY|E$$uK>!tD=nWes2%pFZh(Es)9Ii#=rfJAxS>w=s-PM*|2(yXQEC;lENWuNaH55SJlL8}gaJaI=H1WqK@z(_RU1U8MPI^Vx27O~P2DBQY|AVQ@?dbrKgBPK81(07dzx2f)6xStk;Kgz(t6?YaxD9MmAEKl5{z497oYBEm!n-%!Plik|h8)kz?F52V~)8bf)6BwDVC>u3d@V9{1S8lhzXREb3cn+a=8|H<?}<Mo|zsn)Tou*QxH)O+Ns+zdDA(`tPDwe#j3{$O13y}owZD%d(dy{#ZLIavN6xPzX4=fxLP8Vg-|&qauAbPyh$W?=x?7Fs5w34PQOkd#lx&tnML8qgA|`szZ=Y*@(<nNXZNR0Z?d^kNq)Ln#b*+20f0cx+(-f`wDpLJ)<Ot8}JY=`$=jmz&HJ1$i!V@7h=M$xME|K*(C!rPj$KcLC~=69Vqmyqr2BS)95>UONPbRAU>0x@bvxgs^*>wwT;bC5MM#be|;6j1ZDrBx4J9&ZF=C4I)^sI~1)>6L`N5CfQCZIcUZIfV5bn$$IYgoxiYeykIC2GTYLJqC&W%sD`t1#9<8M{;QAf_VPR`gO->1#&mpxOKAPIVy7Zi$5J+cdg*LKiS(o@IesOOAQ=oT*RM{wwa4LR6TRg$`j8$(e@uui6wlczcd8?78d&s9&KWfAP_ZcHEU_6^<K<V($q7V;{AWRw%-lvSm_HGSy!dA}9d@>~&}j63VhT`dD?RW#ilo59C>HWrsI`&C8%{(-m}?<jf#WXn1h$x@CK}?)aJU&6fqx7yFw)Fmf@FuRdK2J?QCXh8pVq6x9K4&Yf5Rvb^e-x)20;_lI(C_~4%(Dkl6keJMPE&si1Q#Wb(0Xn027Qr;;x-bI&EE5`ijTKnn+#>ubK>Ga;YbA=A<m5n{7Q9OkH*osOK4b>?<K_lv_CEQXX(Qo?f$$j4J86agTstb6Z7bxlvpyF=D`hEvjoWQeE6<s+(N`lMG45Ykszk$!}d`Bg99A(66z?nLAC}0xgrt+l}$rmQrVx3Vu(tV1nppeX>9HF;JuHuM}4}eqiBrTBD(UCu%zeFA$Nqb39$Bd%{$3V`L&1CwxtDGTX~wNR6^18V5azhJuP)g$Zs}#JnvK%v-29MjF#9p$F%24@kPsHF-j-07NecCP`0zXOmTs$6z#m&1#*NX)3dPWz>_MwuIKp8k#F0XgCo~40BG@?vKb*(g%;MWW*u70rta&hmo+37(+3|)2cHpMHUvolH9Il%2lrHx)UtRXq^bH*Z&SA-vk?Y2&z}73+t$$qUW`3M`ov_WWKit(%@K*`a8Nw6=PH|thj7yd0L0Vnod@}7^<yU2T)A^T4U|uI{<nCWm>PYX-EKq{>j7*02vdh4dE$=de-tIrBuO(FImY*on4Yw#6eBEB;4$$QG>#(7cBnUUE_Jx$6-YyyC%n7C*`>=5MHy&@kq&7est-G=J_WhxSrggWIF6@H=2M+LO&&;c!|8yDSHP7v<c7>6)9k%O}uk~<G3N6-j^t-p0!eaAISQ-cM=xGVP+b4xN{!jx0G0DNwcV)T}sJr(<6XMeME3>ZWEChWcXxd;STH~*)Ft>a5kNiDc9^yzjOO3l`gcj{gkxaaH^hGAWX`RrXGSG)SI|lk8wAXwQWIFMxci2ZZm~NQZ9C}FguWtMXU}2F8Wp14(SL7ip@cYI?>($VcsZfVj0~JgHVEyjT~rEL|B&Sy{A>C`C4uuuL?Qk3VnNt`8fD#mnk(JqupyHJ65cX4?OkCAb>^ZA)u(C0oH7)V`z}lHl83|#Aq{DX+-7Q4yp18qf4vRyfaGPR^uTG#{_>e7A+^&yoEMkhp-6DDd@fMjxS8(aWPTSxFc}U;EELk7lY)+_ik?xW`v9nK*+c?A){cqX58)G@A2(#af}4BROb}3OrskW?>>*3(F7|oyOX6U#caGc9AMuF*$3|ZEV?n=(&8&&4no<Hcx8t_T#J2!DNj)+G^Fo>2q`Vb4GVgX0Tx{ygqA^{*FW{DQg||CswIhsiW5yb3-)1@*DHlbHxt;AER>~#n_JS1;dRXvR)cmkqDBr=R5yh}uTA#-kmvcg^imcXA-A6l1iA~P>>1hEgFXlCG;cd~Ok}FB>~*Oy4)yV!A00~8%^l`XJ!v8%4#xMZ$R5$ezE#7MJ7A4_B{b1eiG(I1m*lD(#$3;6iVV<)IGL^yNS3da@VnT$lE`y~DNgdS5gkKR9CJvH_Or^>uO$+(UywnVf*B}bDj<f+OUTiDUZtjc?KIm&T?l7&!(=WfG9Wy6JVTjT73dkO>-oo?BJ#tVc;BIAsVb0;+dq5ROU(TP)FDl*@U7q<QCv<T_if+xofqO(CP5*FG4!H0T^Jb(3V^J7TyJOBKzR;2F4lD7X$XAK+8<e=%1|ArQ%{kMjhjfLih%8TP5Wq?JWF(ieJ#)c*XetspqDvq9NCoYZ1#DE7XvN&(z`d^TKx$K59Qu6z1Lus`<tn2wq5slG&bj-3w7*JDgON^eWk#g<}n<)S%ll3&jm#ycm;70-8&G)q3Hu$hT|ZO3WdYu#lb27MTS|h-TWC1f3MnvnF%P{Zx;MgqkwIemvbd(*<wS=<C0`xrMmH{%>0c_TP9?PYI+B`w4|o`<R%UD=)^Dq6+ecb>a>To5^7WI8J*$3r;(>LUX&SIlf?;yOA`;W0=79t_8&ym;d?rmx)tsNLsiOZ&P^gN07LONrM%|zVY36Hw&?^kmo}jPDd=%1j$RLzyza#karmw$w7Mfve4DI(xKm=+MuU@@Ow%A4j2K)q=yeGA_j#Ocv6!I!gFvtR{7?kl7#l3czBqvPOwmS>O|I%nWs^}-k2DjFIgY!|?(lBy!PlUUSgcwg!70wNkdZ&F{Ym3rp3=a_zb$$byNlY?Xc*}yb3PO*FULEOyDMZv&i`I`{wh|m0CT?m{}{eUS}yp$9``2-1<8+uI9)KLD6&u`9nKtPp$&}=CiK+7y-1Nlfhs@))_??Ujvisgt5(K|?^7Mdrk(1qwhQCHu7>-iPBc4$p{tH~LErSISL{|&Hq;HR>_W-<mUzT|y&^0IQ7M&?=pHV#pD6_w(EgN3!4WEfk*~|rR#j~D>XhymEYZRor(@FQl(AKPuppfuRdid|!Sj^c;rkq06kpU??83qQ`{noRUpg>{np#);vtFq<S+%XYy2t5Om;Mj85Dbm|d7k=OdY&khwcNM_uAdNJY~RQs;L}&TV{?qkA-K2Yu|(a3lV$~jSI7XCGqV@0Y-6fe^EP|U+kh1@7%wMKGzJd?gQoO7zc-*sR7dgANjH#E584sdH{U4Sp2IhS{48NkGdAK>VMrGby`{ehv$qIpvUkwXgHy!S%*i7X0+z2*3?e3()d^nAt;9g-T9{cxibD^-W08FAb85`FGQUM(Tf<S{HssH+VxO?G*-T!I_oo|INWxSVQ^>HZeUH}a{39#D-|;}e3uBN`Bo+SHPAndybW=B|B5@G@b-_yeiy68`P@IJzOzdRDk?ADv%gwf%w&;~mfBh}_RfX2PC~D6(eG&ILO{|<Nvw<jKUvSMv*xd%;hb^_C4M}79#iu*a=#agrq2`X~xCt2o*^uPU2t491s)FBh?BYu7$SlY|=ZKjv{#tbdry`c(X%L*Remui+nYU$s^eMzN9CTT_<iy8$!!RM{PtKeV+uzIA%(XH+rf;YBv#tQ~A98a4a!x+bB;?GoJ*Rw5IUX{AV#S@VhdpyZ-`KRY@&{OegsDhcX;l04?*)PO6O4i{C{o8ol#BR+tvD7+I+H6)7|ZUUr~T!!5bx0yZ;&($PZ}ncFlZy%KV@t}CE)PuSZ{s|R)mdz&4hP;#gIm^!TdQ{(?`V`u>}B3Ctx3PdC<2ps#v(XyRRc>ZDSh^1K!mF<k8f~`_Jbcfe?-=IQx7wC%wcfo~N&<mL<FyDmp6yK9<-HTiR^2<>u&loyxiO!AHg<pCF<L#6ZaS>A)%_u$bQst)&27lL~mg<}C24%#e)FX7o;ptqK7d@_0twxm#<5yKC8o;k>8tGeL5R+WR}|JDXQAAqci;)cT;Oma~uD*m53oxU7JwPEEfD*fp;)HHK&r2=R=wjXncrva6N=RKBrOybCCY$CuGe?UQmh$Ru!p%F5mqm(e``Qc>_-9oLtd*o#0q7^E%^#RqAd?eOIi58P28MZKW)-(K-C{Qq)*rV4n54si?07QpaAlK$y3G?51lE@ptk(2E3s&pweJ3tc%tTx4(4)lC`cJNVM3BS`mESdju2xSt`C8T=$_k>dRJSjXE{3y=QUUIVtnKoAmu9N!AQ9qE**kZTVTYQUFFtAcXGpzMRzo0H8Q-9Gg%q})v^w&Xo3^t!hPrC0yUtTT!T>W4!RECGX&Qgvp-@|eVa*-)(zK^*+?<DH#4bpilD(%iJyLQ3*RN@_e5(*m&2CuAnNrU-0<EP-|E?TR;v<jhVd<{5M_>L|?TqNUqC8_5aq;VAoJ&>PXh%||La!|Yc;aVT_*xqFO36dJ2~S$Z<HgG`%bGJQ0FaAZ6OL{OaTC(acpKA2@Uu6h$cI7j}_VK?dK!ZBcU6^_6o@~XQ;PF!(7q82ZbUgW_pvDnI@$UEvTW)5@^r{dpkp{~JauWu5$$A+exSdC31Ooaf!x_X_$`$YwdUG^<0#2Oe((fPKxgsZbXp0Pxg6{-Z8V)@C{2%vJ9bdt`U-&LNS2(rFrVq_3cu^6MYUipH?D~ZJ_zOz>FIQ7tU3LsH0A&f!0CB|SmI<_%@gg+4etx;B}iGi!^@k}OroxL3FKb~wJLz$IKwIkX4%5qVHOMo7+LbjrXX&y6HtHc!lV(~lC0@yh|uStW4(2$fz-o58v-CsmS<^}r~YP~c};AH&M2O+7@xr>oE%o(ORqJ<N>FrH;#uO}0vh43cKGQG$u<^}-hRLL@O0T~he)HZ2UAn?Dg62N*=%Sc0WqCirB$y66-g=t!7y5}wzHJ>V{5}27DkJb`atYK<sW2;B3X4NM5z-Sk@W)*e-)q{{Q7Mt=KMjg;5An{{+8dC)lv>$>MfOTjQE-3Br9h}Ox>6FTqAoq(V<0iEWn~B3?vW<~=K7&gEIaUsEMV3{#miDH(m3~VQ<0T=yUowoxM^C)tBXlY-fHVOQ+nrZLVKbDY?!*vxvjKab%?mbp%;jAGAnjMX;B&`*2pr8YtNu9Ph^`LYxO>3@7RiZ*qEq0{dIakV-<r{391J9ZIDnpA7+ZFds31h;=}@}j_br2AGrVodvIH6>aOH*fHwfSRC{-k0!)^<r!Y=y0;}0lJH-R*1CDQ!GX_v($bAkq#LI33lR@2mMSpU-cK`jxr0zkkWGaFplw7_;yaZsiIZo<L6Q1Igf56l2lTK%1YX%13M>Jg;nC*A%GOZz@?lvi|l_Y~+Y65>xdzk-mTe2jIV5hPpXzqJ+cH`)fE8XGBRB9)7&Hc0Pa*~K1_49j6~+YDAZ4O*khxcd8gZxnp-w@PB{4^dtppaO^FO_WT|4B{F}(o&)v$@lf7aeagsSeOf5{O4I_$pc@Xh!w&iN3V_p$s_3byoCezeq!N>Fn_H4!YU%jLTXe=vMe6q8xZgZ>O0<&4{y9OM8nqU@VXUVMI6e8*qXn<UrwNv*UTl3BV`JOH(~BQKH7*>?WC{1c+DAiC=L>}MsK4m0yi)QPm_TMulNP{7u~uHXqWF=e_Y6e2M4I5EZJH*v1d8X{;A*KW%W5B;)|@&4N;7d&vqbC#4#%^A0!L6BquWXBKby**RFxU1`g~`$t<Tcj!g$Oe5+3LFNoWDN-|fCmsc^LsY^_ksTT&|0dN)JIAYB^uXx;Byw~wu4RGqpS8;AVYR}_t{2wKp@POC_5!quxB=@pvlIo=j=KteOI#ub`U%gj3pn{&{j!x>h7(EO0$6}ZeKEKYW1As@>g(Z!}8(9Pakjf5%!{9M5EOCtkR#VlTssz?2O{cg5C-fjG4;`;ZeJpUvrich(*5;azy=Dp_09m^daUvRFuV_Da&O+E`{n#OX=1Br!f5`=#X{e1Fvvj_Zh9MrEk-7n&M?H|DqSrlW&IpCZ&jt$&^IGkfNP7u@E&c0plSf`Mt}pjcM@VoDkn&c*E-&Ecc(P9~nG2q>*m*`?Qo?4<`XM=&6mup*DH9e==c}-V<(#n0;Oh;Fr<lYZ07>J;Gail33MgB6l#6X?FTG3NK4>PlR1GT=MthP#=hscYIijkM)qVeOX7?xY!t^^0th%c$26B-~yaFON+uSE=%v!$qyTRK-D_a7Z`SKWw;((#RQ(eO_RCW<#q4V8!(aP?vDU9a!_u<{R3iM-8A@(Zv)fI0K?fsINao&({rmWm8<zQo|hVl5?8DNjPWr};@tbJ~ufdICl360@vOlE6yzzq$q0aX3vL@_u;V=-4`f==1kGdTKXi&OOE+nD29detMJBxXL*v3z{lUr=gF(Db-l9Ool~=Qe2)9rYmC9t<`yNf8_Di(UANt;zU4mNK`FTD)VOuX9;K#c<Ug_|a!>U}-!xYl$?;OwSpPu8?Z3J|#=D_N7cfwCXh=UwE*&@kOXWHKOD6t1hZwz1!nmKs%p~l95(SV{i5ef^Via(J>Y>-vf}!@pT$=c8TDgl&34u4C4%ZrE<4FgZQH-gdToRPFKn%O?2qk`E3l}$L)5k1ppqmTDI`P^MO8WnxY04Yd#cbkQP7;gEF-q3#P$Vu|4c2++MczHcd4H+T{+c{**Ha=@!Afml<_0ya7@K{JOWfH#+KR`Gx&rRoDAmZ6sSvd&W#6nvoXFU$%#OdjA-GyVo=h4$?+3_wwNNB=**AkQ`0%RNtN!3A9@g%gU`l+QO%%L^gD5%>8uO%0C8C-RA)vE#OdLj=#iGkEF9M^p?Qz=S69A5!~ud&Dt}`5UccCodXa%@&G1MUwG<AiBYk*_XPL~Xr&OdDnKc>;uI}HIiY8LtA;a-qP0kVK-^Z)kv+p9Nj~{NThFja3$H#563uGKwJHM-YtlFJM}IvCWKiRhF<`7qzeaDW6bw*X>zmXBJjEP>Y9dfyV#~Rbju5bY*~Zl%`K^0O#*~)HF4l2)xs`>DBSf97(*2?!e0&O_p>7Am^sXFEC~IUYsRx-3-`If8$$F{TaWjA7#aUSoB_F`t^ACDgC86J)F=eI$Cek6zmk@70hZPVZ5L-IXyZL`s8*z!oA1+>v2F4)EgozhXs13+{pdKEvMMEi-#4^M6dvU1`g*JG&uC_543Y0>rAji#_E%KU^eGl>gV^lD(sOc2Jq7k^c;^EB|d^+krRanUkd*RjbFG5ES#^xOe*{Su>*)XE@WIR{Q?TVXj#u$<NIie2UE9QO6h_S5A*%Z%R0SA=Fy|e@32rNe@W$qxBSsh5D4(AuvEv9&VeYy5&vl00!h9RVaKdiyt@us8PM>h!GMzv}b$F}0>0SOlu;?lwaEUYiuK?&14jY-<Vq^#$Lg<iboo?ZTXip;;6-Vq}*i76IT@~3@-t^~@k`cF_GAKhdo(|qKz0B*2v(0iEVYEFw>54#X2(UYL4?JIdD_-rx)Ln%SF3Z2(#YpvWk@-N5V3R43Ou}<;oV3LHpk)qSG%3vZ~d^Gfalrts{oXy#uJF_(?*UE7ZVtO`=+ju_x-tD>k!t6U&7B+2;B*j3!zh{DnY~HoCMW?5t{0a6jTupU4PkKIRzRyYQrs;eT`>5~d#GiG<78INGvA;Woqj9UvNW>mkN9aPZF3gc;4G*|*j1#-z;aXDp8D4I+{u|}Mj@FTV9hd&+X9$B@K(1;Ann2)fY4nsULMt**t~^gx&1rkXbIt>dfF{nqi}voaaZdF%{`YhV%!y*r8e?0Sy$4bL&C?JFG%tBz3&BJdpE=}`xI?Ui7>E2k{f0=aFFD?@&Fz*^?iPiu8WY{VGW(`Uk$ef0G^QQT#ofZ0rUbY|Q(d%UkvKx~2%8Ssl4J*PCG&$|k}``|iIzcs>*ZXpy4R<{X?&vdTD0HG1IrY)=+!d9fFEgbn)d>lqY%W$j(ML;cwqb{ntWTZ2E77@f8>5k?7K9dN*1g6G{}&qu;TtbHA-y{%{!NRSp4H???dszmhaBwt#Wq-_SF{SKPphRpI*@|K!V$X+U2br_<5^*Tgwk7oZHi?mjxhDI@Fr0iu$PfV;}=VPi<a?)6D85qXUxgi!-*#DmIGNP3{8-EDRN6OK}2FeOp6*?r47s4@<-g@nk0_XjtvSpE24CuZjRF5<e$|gr}x@6t$FBDL(vU_IZ*pk#bI<dosJwVE*rLmuLB?RJx@r3jp@Dd}Ej6o?Rk2Qn3WBJ>tJi&H~7>4InB&v^pW!P?7PI`pIOQ5gO9@!5;xcdx9r(-r1AiLyO4EfvvAt+Xa8`?%lEsPx`|HTG)4^K7S3;Wi9Qgb9$(8OHg6tUSSq%k-(h)obw+0MgWgXU7(ec4Z|KW*gd(Ems4-TwbibF#SiGWWVH>F$#!LCy*tQ=%EM<OcY&?piHqggC^;&v3_(&d3dB5QWz($^ynh9Hi%_%eh1h9AvmE%6h#t_)O7|o14q-FaG5@g!eS|eG`0la;inemMVY4XH5+=+XK&HH7u!*+jhT2=(0t{-t5hXw8SgJWJ;)IjFe7VKLP;nU6?D_yEJoqz8#*2hKCXt<v$|Og4%P~`!NxSCKKCM<D(Bt@S14D?1&r>sMO?NuG`k-{WXI^R;GZ7L+VRB^@`7Q6+R9_fGR?*7C1@t4)DBQ`{MO~THc^{puS82x25`?i{32PCml^`-T2S0h3n<MbmyH=^t1!q6-C=VAsD8si+B|U*K1Pcc#roI`12n%1|xrPfpfi|`~L%ci{anuw+cZYo)6tMJP3PV}FG0FI?=3s-uk$Plq3Mtf!-c$cz-f$yO3G+1CMG}?7H$}Ut2%iWK5$)_$hlg(9D8hQsN47aZ+Yd9f)hGHe=aH}}Pw&9f74{afs+%>Bl+Sb971gQZ57lDwc}z+&Q4UN3ih-G~yy^Qh7+Fv;d02y&m#&qjimmDFz17bF54EO)bWFlTgvmJa`jqju$Z;_sT2=r#zcG#$Q3kzdAbGDHMT{n#%uT1K##f0=ec!Q$W!RtIQMMzaJtR{?Wg|$Q4d9eKT#;oV_^9x0-coL<{8H>yrC00Iw(~~w;n$Ed*W7CD<Y<(IZCmSWzqrtdi(M=~yjt!IV<L{&poZ`jO((Z1?5+boW@XmN6XZTBxkU+rVAC>+sNaP$Pr-Rdz%D7O7fQcYop834uEuQ@o;`+FZp}m=jwnbi_aVnZ9hcpV6q#N)rEw{8Emm^X4&56PJ;F+E4BUvuY+UX!BU)sRE_m5Uc5+=@>w<9<%5RP;eEqqZJMgq$k*JQWb^FNs>^2AF6OY|O==)HX5R$LBK~HBK4}QR@<J(pNpqk-{B`!W9UvS~xD`>}LAhc?KEzu(_LnKkn{~B{9W%;eS2NZUjlbX)9pXax;&Wyw8(GxTmFmiRv*v%D(irXDBwUSG?jVx+LJ$sbSuHTN}p0@vOoW-9YXz53O;oX2^)D1u0Lh;P<h=UN|)XS$rK@AO*^;|uBHcZ{m#P^YYXZE=ho}J69{7uLaeV5D~bAv)4O;BeZ!*LRimqiA0ODOSWtUPA@oz`G?mEa*wxkffLWhmY;i_C1)+8+S(BuRXO0w;}Z$c0>{@g5wLt1HvTopx?H83O}VuQC1dtz|?J2yK4VL1M^T85^Y7Hx?0e=hUf$Yj;||)Cx^)&X=z}=eme~phH?ay(y$`XySr8@+`paJc!uQdY?qdtJV4*bgg@S+x!JLPt!(1Zh!kew*en08V-!^B61?pSQL2b&ebmIf=N6^KO4z`&W1@tSA@f05-e4-q-JG;%UGQZhlhAnsPI|T3+hwZ+Z(HKeAA}m4ZZ0W{+2HOZL&4xqEuF?O8`O9r7WTrUaMW~6>M4}AP2EqGoaQr7IHAY9fTyCg%l!4Z(<vZLQ3H<*DM`-*1QpPG3adVIRsA3EgRT%CX+@e$Ju>6l=UFmcGu<abhuu*A2_A!dBF(31ZQYOM;RMmA&QJt{)a((i}a*QDe4BB^J?^+%jrnRe{c7RM2;WffB_P94^#_}MpYDJn-}Y%*c<G&8H-rMkGF>0vo*U2J|`rz2C=NtJTtLolgJT1S&(G7xM)-+M|94v{`e}Qn{b@Tlp`})Dg~4$2RxI$^tz9eh-P&S6#`n(eL`-6w!jEc=P$h`^N-Fta)|I7CuTudgJaPx(1sHU8RI!7F6fV={sFR(qym4;4?{!Fj6(C_ww)og!Gs)-A7`??gy7T-NfR7T;<FZ)rX;DIOoxEOe}tRXTvvxKH-A#A)wbi|eq8j!zGgqE{^Z<@M4Ude5kw8D0fZ&{x{Tg<u^oP97mx&U46jNZPGrbEQpl*_i~J}8qXL|KIihLntAKp_qE_PNldwYI_z`fr^O5q*LIM*j)qax$2jHwgYB(quvt*}eC83x})YX;dJE7p9*|fpvwmwc7(_~a|100&BVKzmTH)aQ*=rUSmV=b^4J>NMDl_2obgGZx;uT%S0H+QN691f{C4$hWb>0pcKK+P>l1Atb-=r;sr=-?tOaS$p1?v>BVd)_gh<c%J_R(Ll2HP#x^x4@pF7S3)fl$LY_W<GUhPZ4A2DR;;U!P>>7<QC^<P^$Yxhy}Vh`MH<gm8mXeGjtJP4s0?R*?Jl)PkFf(=vu@u3yB1A)DA3?0SOW5!f)nKkT7XOpE7KTM6@Vso;iX_V!z<1`F;F8qVoDM{7>*h!X;wMRKk~A4==a$Rz|32$SDE6gOOvm?$(J3uWwycHVfSF(mOZ`VhzP`p__FnMDCC&v_zy!Cf@FYn5_Tl{5(BgSGH}=T$5uJ0{Oi>!bAq8Q%GFfZ<0Q@+z&t}<qo^F{y?E*+6g(UsTP-sPLd&oVvvbouQvAkRfGf9AKNZKbwZR)P462B`wLLwfw@R1b;s2zHbM-HL`O!%)m546JP5v4Yd^qo6zBH2$IR%^uPT{k?ZpRV#7MM9EynH8Coe>7)tY=9pRyBk?uwR0h33x6%w&>hJ2ghfM%Z{topF)(6@L~U<!9}*1CRV`Hc?cH$G!o&#6Y3$;ZBlUDDn6LhCwCGKso`GgYizl^)i-KFf|KzKgy?CM0g~nJ3K#o+A?aX^2{+E%d=qtE*31I5(TQvn-pr}-B8V(#+N)(ajqE-(pmA*)%HtGpC?n}HlPwj!ojb~;ROsn3v%nU{%XHb&h%pxP}87|*$~rG#1$vfMicNC_>hsV{*!@FUW}gFLI5L^XWjMudypConx;60bCt)?=E)PY`hk^kn+`$?pTNLIuc<+!yHqg<nNxs>=g0lOEo~Ejr>)7cFS&+?OhCeSQpJ!>Tyr$I!IkMKZ*(xgZ58%W0{~Ea5xUmKd?_=nu{42YV=7BKm&54aQ5A)gjRt$6n1kO%so?j800XFmP;U!VdY!=-hj(X_zm}p&=yZ|W!f;yh#C5e~M{%0>Cpt<@EV6exGMrb%g(v|RlMGG-EpP?w7ku&r?bP^*DuXP5?9SBO-i8r=Cd9~*igmk=fM-IFB{w-L9o*X5qtX|mr(DB->BZ1MYNJ4{HHIcIJjj9D@Jb79e$%E$br9PlsmyO5AsIG*U*xJj-HzQ>j@qPQ1v8R%V1d(|IMr}i;gF1y5g>4d*RU8naqPr<gO*uLv$q{}PBjaN70lGb+b6ZIXqK8rCs68+I6q@I-SMg}gs2Vx)UXw60T_OgT!m#T61iwH8f`?tNUz+0J+nQYOA|GAduGjNgKmdAG3{9?gj-n}JOj*GiypKc8bdhNc$5g)x-JX5!j4>^w6Q<OT@9G=I)o?E5;gogbvglXo9qM<|7E?7xzKQ=qbU0olw>?wMXm7J&2s1M`$~r<*w%z!T=ftXP;86y!1PS>ikEE^B8(r&SgKB7RLPJ%kCp^6VR_i<oySs3QbH@kz_1w`ALG?DBl~5-1z-*YK-iqcKs&GuE%HbOoC*xDfudICPJOwMESvOk;qV9s&cz~6vblir9FKH6^VoUx&^Uffp2;cPgjxZTGV4n9nBE`~^<+pHWXureELX!Vq>l-B!aAt27Jv9gB;u8R9^`+rUEF5t6Q{h*5&S|DZ(PUCT8x6Uo``fNziUN3a84IY&3oK_$rfp3d+Cb$@I?y9ZX!lu$J*|O4{Qu;B7!fJcp=<bI*nm2v(B98O&}46KC(|ia9ud(Ec>*d0a59ht3zD{o^5wHqw6pMOprg=_Gqv-rAjvf=)rv4<8aJ&@1U|ptwnxusd-={eLG*hzbD$QJHl8E(YlR`1)QvxEHYZggQxTUvw&2V2kL=xhw<E3{9R~90x+jir%x|juH$3URl}C%Sn8B4h;T<a579L<GNu#Xc1Uj-=|ygb1VeRway;}E44#k$fQd8k0tM2o64tP4zNh7R{qpwRJXu0%p$mGDZ8hOPQXGKq1l9HIpn*GyVt`MV!8~66IL<fJBZc2&Idc)fFd3XY69`XaN$6ZX{BG`|UpqaCGEKs?qUy9|3kZ^i+)8+s{AerHYF4y{B5t4o4F8)%VYJEA3aQg!5<)yxGJWdkIJeAk`XaX2c5~(&<U`%)<n%(qk54BwEz@5sWLV~Xvk?7v9<I~A^g|YC-8+D-9UcS)H_rP%d`aPuhyv=6!4jU}E`mJJ?3{?%FHI7>myLyQ`+uzZ_5Z6cF*{<_EjuG^hJX#|{A0kJvxHYK-{Yoj#l?5MJ3117k+B4?xo!4`Gj9!8?vWLbNQ}Aj9(TkVBOI4zK5jJ%6A`OW-Zds<;>6Jxuwgh5xWq}$BDj<cp#U|;;}{p#(oTv=nY2_Df8={dVd-;^iRIYj)cG`UDiUK5iZvpeLC{bOaPf*+tGPbx)UTV*nZ4eaA@J?8*@Gqwx9^rdCDXVOHkI0JR`q6qvHND#O+%$%@M9?Dv@@^J#XP6tqkjah;rKr7TayTI#czUv6<u_!IP~cdTLp2^jZdSP&G+GL^v-T?*|+IgEOttfdFfH~oNPHLxA};T^9CC-rwfCXD8_)xepx<J4=4r_`Jyo?n3!_g2-pi-p0D&hFPTgk79aMa5C~X#^(dO&O812O5Ra?6fYlVAh2X+qmw+_e(q+Qwym&a<cAptr#~Wt7)uF~Ud<b{&h*uQAFr9>-S9)0TVirYU!Ie+gWPU3bG)6T<V7(LVN<5pGeumF%@?2g?V|5<G41E~X)D^SZof3R4B-s5o5WNyVb{I-M_?Wv3xD2Ar0WAq}*RK08Qm%pmAQ>>|4i}P{@PP=52`gxGcY`oZB25&J0-2nl>Q9VJ^`F2Ou%m@1g!q7!z;(m+aq9FRL7dioq00wIf=j>QaS7+)42ScOUL%Nq25_n#7<5H7w{=q<yDIdFyVZKE5CEbZ*p8~ED+cW^O~w5?Y2bo@PK%|5qE#O*8E?EOR4Nl6RHA`BGvMfOsp$bf6zR-PU(RRVH84#fa^w4IRxiRNz4c@3UJ?+4`409rJU>V~aL;YExjJ~@+OQmdKyFeNGcj<;jwqiEr<Qw@X~9;KH@!EdDlxfWcE+3@Nj+?_uOUj_e!@tw6<~mrHkP=UO7u)k-B9glN6g1N_~!|?8p?|1Ya3&r8GD`$@@Nfpv8}5_%4r0C7jJtQ>AQF&7%gS)=^Kt124sgdno~%1cpdx!QaM-&s3R8n?FY%9y*gvZ&0qq+v@ymC=ALpHSU4oTD+C(K2YLf_pW9PjIT{R{D)5qzH>c;jf{Q~JmmNW#{!w<huSPNi1`B^NR{YPB-1ca`NPa0eyvu6_SE{A1Ae@5XLj}9#=LrG_BCSqB$*MaoKQy^*v6z&Zhi_(&p?_tKxaP7p6nc=YdE776k(9EMa+JE;nJsxtQ6!<!?4&#k%9x|OA?gR%Yd}pzLh{#~X1YmshWM`=o4pcYd&e7M(CQBHsg&a_NMF_)=kJa%g>6i2+2JQ5fb;3w!HBn<W<(`Gig}q}&__<GH{r61m2g*qJ7zEBHxt~k7s>5EA>aeuF)W^Lks#o&IYA{>LxA{8O=U>_LfFY2v6Y3tOa}J=5f>AzXQKB_!2q+}S)71mlv34FSIH(g8i>R^fp#>^%o@_W)*z6y%FOtM$K4K^C=LX<@h{C&iIoNqoNAaGz?h+Z5at-#jG%U(VHe5CAXUcIeo?xRY#@x5@$(!%omJ*mfpOV|_E{SSB~iqTM1=OdsBI#k)$ZIN0W4q-1>Ed)*zA16YyE1}CuBhYVl;t$N||eA-%=z>-VbkN+EE+CohrhKkyivJ7Bb*~sjm<OO*G5^`o!p_Mx#W!1S1*cE!%zx8wbNJYxw&~(#zdCKlAd?r-JokFSJ%tPpqqQ;o&D`t-W&oZJ<W_`bkn{4NRT{v2}BzVV%4{8*R9=ST>RX(0~ZGIy^uLZAApw`KvB$qSA<x-#1kxO+RdLj_4glXq+z@?pbdGQw~>+3!>gg_z<ktnV_T>vvEHr<qk(>v2F|#OUkaukxjHw83Io#(<;p!C>_?+bw)jZZrCL|ef~)8IMb7mSBmd&9owii&=Iu4=p&nwF>+-4SE>bT3>kMj&@p8JzCvVd1sa)}afY{gT}H_M-kc7Gwu#T#<D^X7>~%ZYU;pf`-MZ5)lnUB*&l_qgH^IiPufO&GU^pI_4$@Waz(IC$N<m6LeKs73pn@^nhDtCjV)vc)agydXiZSu12gpA;xeon4%Z`amLBjc)4#9%RX?O-<Q7#7-m;=OVz$0zWwNMQ<Y_@_nmI7oSDR_X*{h2dExDOZqjA!yRYerJtNS2_aR~u1Md6W%(>MU6TeH7Y4KYnf{AcrH|T#q=uX`)L9Cz|3`==d%HWCh_yJNsozT81CZvD2pXb*;l70B9AG?`IQ5<H)l-l-eghtozrdq|LNz<6A>DhF!<tpvvtxz#A<(|E=3rDShlL?lnD(@s?~;$70!zuKABJ?;9Fzv-T>Vq^$634qkMEJNAAq1+Q@$Z3=}+gC_oMNSax@e(|wJgSQz-f>Z#nX$uM^)~10`fJ;yH>*eyx@Cq(6@Bp&rP>5F$T9Qw2V&o#Ag8vi*lkgV-a7aFb@`Wadi6TKjkbnIVoD^Iz<#mLlySPZ7mO*5l!~bi@2ReS$RwyP~wjUK5VuKTaFpAj$|HCemv#AUz6vomwm7gGl#A{>{^`Ha*3nG7=;nxI_2{3OK)aA~U-Su9X2%)21i2(n;4lCKUZq>gUMh*?z$5(&>+%|S^c7vG_abq^k@0#GPd2@*Zdb7`O73eUTOV}5(<b=4%&Dp`U!Uk~nd#LJ^x!q%oeKU8y_W^b8WXtG2Ve(p$3klNvGw&SU+=$-0aCgfdO#>d1)^BaKCYXQA8Z46CKat#@_6tCE^W2=T0HohC;5G@zCI+#oA!xLA?Ax980O%6XI{CAzytghj1Bk||40l2Uzp0nGoQjz}OQ$TuWGc<FvCz6tLE~%Ind6UiP;w!*>UB6@qd?zg(E_xW(qf_`j`Ea{KNi}@o&XtLV!9&v2Dbt(+M4mpGp%<Hat(N<qVmT3ewaK^vx>j0p4mViv(h_OutWg<b$&*57e^wDB{MA}GiztQaObJ~yq)wFy*pDBO>7}c)Jic|#R2Fx9ZjWAjF7XC@-~x9dKr_C6pg*Z2HWn3n4$nC^h%p6&`R%S{QQ=Vk5k0DEBWP$E3DG~DiuYy|LiRjdyq7+XVx1Kd8Xy4{L?{BC)8emd4%&0c`J=3J&qOZx?^V+dR&@lccYiF!2*pWZkxZGZ_q0sdM1sFo7>KXFbGy~uou*+Sc3|MeJbP%%5&bP!b$?_8q*nC<e%EkRLbK?DUp&6{A3WVtjOdCH-#G2|L%bki25Q`4Y>^a=%{Audeao)xk*Qs)XN7&!p1CUGQro9s-_=<MA6|=E$jw?45&zGFQTW_l}_6;I6IG%WNcxFrCR^PRN}3UgpF`b10ms-Opnxu3W6IqPek`b`<by>{iDJ-$zUiX%L?z*bpPVs^mGR1HjRw7Cio467wRSA;9(RVTh8OmtJk?*i$<5dx0egbn&t9RTv39Ec{ROi2SUNxs-hT{lF`gU-bn~UX&o#C4H3MY%{P<&2+(nV<{+-Wcb1*eI4t5C*Kf3-xZ90>=h`saSBa3F+GMc6X5!K}%BTqFG<E#m5!`j9yBkH;4+ktD%{+KF0s&(q&8Rt3hLtk)j_fG;wTv>L5)2gHVvam{$e)^=RVFYbOx~G?DU(wYFi1#G=}%HWT!6;SkcPncpIN|{prU?9CtB#S?XF0Vg9rpIY$oI5P_KFDy(%!!{Y`kY`kU7><ES>|d=!0tB^ZS(51yCcwil&u34madd>Y7{NO;H3;YfoLeOuH81>>}vii{AeN||qf=>=V`s8J`0y32M*=L{-=snXvEK})k!@qdKSZx8wzemOeK`=)4jq!Mh+N)3DYR9&ZFTe5=b9jAXGHXexfx<;&ei^JDYW*LWwb*6u9N>w9+8V&~>$>lKRR=VM4a&rSSi=TDlB1-X-AT3FVG;mi@H(kkIX?l|;9K8gR)x|?)65>FiVn@LoEQ**FqK>CIAY93>l@Mm2SwkxZgCzp4)^h+hyWt#X^S2C>j#>@rnZO{K8BJ%$pe*MD_xhYeywh*7@xn|4v6sF7q$ak)1w(&})_?!UQ%!CXG+n__8Qt#IA1*ifT*!vqJzU*0UtS0d08<E{@p398A7ZCQwhk_o9y~)1X+6u6Cw=@aQ`tngx5@a%WR33}XD75D^1KJ~&u{cP(?<Sth??^Nj;XTmj$t7X>`}K2zc*hZs6=HJXOC#k9HHp|sOP@b?453!*LC5-hA#{#a&nM_4+6|o)(VrjG<RaR5pv1D*X!U=4^#T7$!T62a^EG)Jf@Dy%*6e(Q9&961nY}<Zl;nfg~)<@<2p*2>v*B`=hD1`y>d(`#^a*AXcU)VP@8+REY8SqDA;>GvF=u4nc1qbld~?=)U2sLwn`r&3`FyPSKc!TQxa~J-*0cz0GtU$(Ny$aOlpn1C}xeMTXp#oi-2O0_pJ8}H^3zC=R?9rRIxaCfFY`mR1x%u^x-BEl=lYm(giJs5-glR=2a<k@d1q*kPH|c4IL)f3`-3X8nWT*T5z$Ce3{mM5h~LZ3`hzWJp7!H{qI#eObY`c3KQ9}_KSoRR7_e%gFUv)<7+KZ&WVpL>QoY*S`Xku#u`!RXzJsCtltt^y~cJ#BSU!PHbIlM371bGAPn>pm#lVViA;Xxu2~E&9c<I@REec03;7UGZr2#)@clXmaDh9Oi+y+^|A!cBgSF67!}FUTS}-|U81X4Q<3o!<)n(G&7%sWI_`WPRPOxOi&{0NA_nM=Z#C7sjlpj!p{BD1y7H_v#0EA~Xz^zfqVY7H@I8_3OB@lX=EEkr7;jhTXCJlkf#e94QXe}T|_{m8LsxC>drW-4Yy9s?{GKsa`7(6-49t#U<!HkL#x4Gy!xVOVVslyI22&JSKsev*8S?KiEaBBCWb;unFQls&1U2d9q+Ze?8hVV|GyCN!C*^tkpv5rsN4t)q3qb0HA$#0MbdekCagwBYEksS^q_=evSimgqL;b#{10Th3I4B5!aR`Y*wNOn5G34j105)MPhPW%ie)N4gn>0bwZ(Jv>0^`Pa7CVEQtV*t%&b#l~MGTG_WhfnMAN8r>SJ!x6&TddBm++gdAc8h@?>nmHJJsgZQ8BWgGeT2p{euR+#T9m*uW%mUB#pK+5gk=kLwx7~{T2kL;NYGmlWP~b7^NA`EPlF`U=!%M-n_T@8%VK#~$FhC0^y%?igsGI+<9p%sNJy}jChv`w7cVuE1hw<^&9C<}NWU}4E6yyGQ>GdnD;2~e>11;|%5?lzqMa;Sy%i3NfnG+JYjPICFupAv4_t!%$t4pYhfR^!D8fmCTAdOJKnbvOFNReG0~rgocgK`{PkPg}MO2!yB86mc>R4?;MBSsg<8RxMPc*U%#oJQ2p^KT^Zq2^Yoe$3i{dN*Met@d-JQ?u-%mLKZrx%5o>d}2==T?Tc$Es+K0+X3%z4d#SHKk(M*jw-e&6-OT2$!&sh#1J*jF^Ym$De0n&agDvZ{-^gDYVAzMtJuDX{JEykx}fJO`Kyt05sJh;sZmsa-KP&xjnGNGLDWQ{Wtn1)Pl!D2VBEYB*8^l#L9Xol7peiZa*;=%3~@R?j@}EXs$E-UL}lOXw?gNdj=Ejb+$GoOU2x`Y2Y%P+4Htl%Trru5{k!O&G1POdXD^;wk0Y9y70Mrl%jSV)2SHXPSl4u0Y2F-K}UQwQ&}zU{~EnYi`2X|3U9i+jON3N{@FGKW5&bberBq6pA$p33giPs4`2A|kQG+!d)II+x+-0Gj<_~yr_U3oG%NKW|9E!2^qKWla9-vpR2u@S>mVsEuxPTh0rPJb;+&_x2V)ro2JMGn(M|hJj4g_`xw$E6mK=-cJ;v<^{Ri7WI2UvRv;w^XOnOL0c^mD8H$bYeWhg-U)hIViXb?FVEe`<z3q=Sm5te0O#6XP%Fky-sVaU6ra5xYQ9EL~XG3A$_hAIhQVh{>VB`NN?Z8J}|&7Qf&&qs&9x2CSG&c5y6eRIsRwVAc;=DgD>yY}5J)!%71=gb_Lw;49x#Z+DED!2D@ySnB_1La?=&CNdBTb<phx~8uyWBbO9x#rESccpGK*4De#cILEw^Yy$MGxkmSw^wp=xGj4(KbbT2U!6T(cQw>}ZHdafGJ~#lFP6bwU*1l<*E7*yiO+4Zkpri};h{k>7X*I^FQHS(T+Ed4Mjwyg*t>0dAWC_mdd*c-m<u`p6@wNVA{-GA3BtuKOy_#Lt(U)8^h;p*2#cV2LTb=~pxCldOeg^9F@|=^j6xszR*r~7qNxGFF1y@bZ>*j9RS!roK#*VoK?8&J|5oSs=3du!otr~mXWfv!uVd=|?GMP$NCyc9qFh*8m;h!opvezZ3qY}pbG(_*Vw8tqruuMTcxhV-Rj(T1hFnx<^0Wa7>?VLHh$Am!8K&6d7tR-YzG%G0ZV&crTy!C#LU*MQRm&EQybBABO9PF|MPKml1;jO8s}#rFn{i`r=TPdiadA40F70vwKmeZ&j9NU@fS`vnckUV1v2?xg-8W4$u<ta$-PYYRWt!fc>wZ_(?`&PSe+6FOY-6r@YX!!hSv$wPz*x7{2HLx0W{#h=4LfgN9V4U4>$uRTJ~|L3lMIf~G<l{8#^7_P3^*w{SzuCfv5I*mxEauajn9HYxme3GVX^q=sPfSuLy|cEmk3`25tge$mwy-nJ(*0Sk7DidcrvpGnZ;~X;iSqXr_9E*>hV;R;>*P%D#diV9AGa?gvY}d{6?9ABB_Kzi?U3NXl&F70kBv=r9F6+Ctctwk&w_x3hu!INg)a5DS(onX^+Q~VL=or<gg^s6X8X1a3peYJXN8Y%tIKBMwq9-#)qZI=OLanEXXVllqze43P+P@L_$@tH7#J+ERM_KNa@sghcJ-xFkyfIl*gc;$&6{&0tqCDO6X(bA&r1^BsLx#ltN3U)a;fv80jp{3K3b)4IvW`6X~(RIlwqXW8+bqfPra%VcUU$4bb6%Vm*&m)Fevqt$?*gBc6hyB`BFH^Uo(8#6XPMdHa7gSwV!`Ro2;BuRe6M_SLq!Y0Vkq({aia^ep+Cna6pYHE-jE4X>&;TehK~@P^0-&0l63&Bx<$9_<YED29I0v!5yJRP_ySig-5Sm2E3<r|$Ed->xBAyN#xswhZUZX1h6CRbRkh#@beyLSymF$XLfVS+hQ{ZcjT?wsEYR4cio9un%(D*_P4G%Ut)y8^qRiYlybKp!wWvHfZ@U53lNTK2uOoEKn?DQY=GAR2XxACp#eL>6;PHZ8aK+!{Iz|COVq!pU-IAUYWW!RsC>oYBD(R0KsrT#hF5)qO5>%HbPx`I!IKSE#yYx;bFo60i1{kh=)zYgTscSAmU*Ik)V<e69yE}fD#eG4-TG-F{06Qc_hXNXQCOS5*j)f!XO>kOcs&l8E_Egu2%tpEM7=~@+rW64w!F(0w1ssyba1ju&_XY1jWLHIv8LeA)$e2_!!_%!IM6s&u9Ztlwg6$N#`Y$EWmft$?#0*>$mmp<`@&OnUF~L)W*`&{WgnkvfOsYTI<&^;A|}FHXVEB*g2;{0tf|0;qZDulQpTYz+qqr5~@KWf{zI#@epM$An#>J9vP#Nh)M<Ifl4K?5hD5^cR&Z)QcT6FkT^iCiHiZcIzZYcmxX~O3&Vn;0I;ZdKrnC^IB0?3FrbA4!GJQY362E>WLaDWV1U3!C1p)`c;NGx7`=p$X=Ax(C&PEEe|<Wy_R3}<8LfUN=!-oQl-GXgB5S%-v3VEcs#^}_p~W?+S^r;9kQTl-3kpsl*Fz%>Oj*|zJVq2Gl$W9!Gl(7sN+D({7F4`vVbG4wLy)B*X@D#ciw81#8Y87LF$X9ifq;NqRA#zJ>jP316$=(1#p1v{cv47!4Gncb01$<q4bU5bb{jm55JM;w3O!MXW08=gpy24h{c)%#^C6-nwlbN4zZQ4#r7IXZ@<NXXqc)|6uPUX4d>t1SztrRLczj`dSep_qEO<Q=CuBT}gQGjS)Cc3TD<qQwAaGDrqm$35lo29lfi9qk4Gj#@>x?V}Y>13Tm=#bWqYY*07^#d>JU}QOAO(+sb?K`plu{7mp<pP@oS2k+HUlW&<OEMlOwgocl}LziuujD^WCPRdRZ?wsE{y8z4zqkr`${e5tA?1)6=b?(mRCZCniN0<mF6X-U@%6qEJzCKc`{!jB1nlO6h0p!9u`zwY!UyM8an<VJOn68seEQ#Pl{l{U6+jV>4`L+2(wV!eT3;HFt=X9B)#=UzjmnuG2o_JB;hIaD0I+AqS>|BS?#o2c6Cj6xgEdL4^bf_3Ly+#GP(#H4->*_dKgg%ico1qYD^l7<Gn?~abeLAVj}X37?QuTq=Z>aK}A8&$NTuGyk?}n1v^So2aGmKG$zOwtx%@U2PZf{>5uJ}?o!rXsF)~@%;*x6*e_;El0_0>N2Ojh(-ebI=opdCu9bdODTb@5YvU=#BxDvKOr47+AhPL#2@JKh+fB#bwq0GevukJmRA&0hT-mE*?e*5%wjIlM=UTgOR@R%JjBzqYM&0i3b=zLKS##!=>g&&zUz>HZ_r}`4)8=wt8FR_a*)!SOdMmfK{dK?pjkQ@>`mV#qt+8jl%&p^W%UC{herhjIZpYZ2|6M-IO~<ZV|2N$k|1!H}%-qbIu5a_Q^E<}u@0{w}(mfrwjC01?Jaai!*Dv?JYPa_0{+!F~^F5hsx-45hXR2eZ(N{SS*s0lBk`fzGF84Qf$<F;Ootx9O=2q9<>8ozJ|J9vyW2WvJbLQWexz*E~yKMH(n6<{*w`0}Sbj~@a{?4`3cI=+t(q(JCO;ulWou<2mkDl&rT{C~D<2o4`EMqg;I~eY>Nwn3?zyLXjbv8&OYj1wWc$2YrzuJz@x%)3`UT$B;y0=+dm0N4)%Z&G(m6vTdGjIQ7E&Z3*?dvCR>u$~7&f0VHRNc-_m(kJG$KZ6df)ex$Gz1yjgSIQexF|9j>1dRISWBm#p=`-0&x696e{(0&nEmgr`*-Ko+3q=R@lz92)nED21UK{P3A%MXL2V5J#WnM$PFM14YwGMS7jyq@jVWuY00TB)ga<AbiD@m%2%o|U<F!j|xi+_0VUAD}N`NFv!+}s}u~1x;NNQ#tQz)dS*WoTIGd+xSKynFLu-=j!kZeY(kc6gDZse;>?;<3<P)A2c)G3nmE&%8lWvC5&ucPxqL>-ct5vWv^>$Hpr001BW19BK39FT`ZLWwvIqde_CM59X)$j^hb2rU$;coO0u%pik+0R(1%WH3Pj0t@u<QUzmj<hLFJrD_|UfPha?ztf)O6AU3Fxaam8y~z#H8yYc_0A<xM<uyQfF)>S-41*0wA@DbmQ8I!8^*>?_co0HPxZdMPGdmQ?#Zn)w5_Jj#I$oxrgnF63Mq~Zflo>a-HcyWjUSWLY{+Iv|2yli1M+ia%1Hf{Tq+g6e(<?VQ|Jw+xAbU*V1kzNvl;0gNHik_=^wvUja{$5{jCX6==cd1D0h>t*vh2lKN-It^m;05je`2~{V~-{0n2NWoVJ|LqQ;!Xqy~LPHHr7PSlfjeED}XN2#25jaA6|HNs)Gi68sAiaQQceaA^=33f4b=cJP=%2!%a^1fRFycT_a~H3ONlcgZ?LfOJmJ)rWaR?x{wEC`8^j6C<m7uw|ct3d)uG1d}=gA6J$?A=|Vi!We*f1h0RpOSHJYiZePiKo)o6Y{{e9QAKjkq%(E;4KS->m?ws>x9RQ8CBklfI2d-R?L^mqviB`o|P5F;Lv>WPrbz_`CkNSV!^rvutd#oPvS1hgD^z4*=2b@LfGD&GgokdiloxsG%Jv#%!E?*L19K$P)4v+u0OACnifL<q@4yV69LMgEl{r|h|0hZF0mV=a=?Y}cu8;Iv!G@$NGi>m;o<hc<lM?bOIsKKO-tY@!pI{kPcjT}IzZ?^RCO>@cKbT<+{re|ngt@T_zEiMSgFVI*~fmFI)Qc|1hpKLpEzJ})ONkY|#DT@iTMDZYP8Q+0z&AUn2$zRdV>RU;I<}-G*c`E_CaMZHimPl|CG>s|YhM}5kd`naB8T*%}fMaGy6O+ycPIMp)))m|E%xJLKl7=S3D?1n%aUfu6Znmame9BH_Bxx*N)}nkXewYgdsm(VrES1#es&WD-f0>X#|9n=OPB9Gt5YA?X=N?&*L_i;b7o5~I+nNPbv`hq8K&af|bGrt?hTOae0M?z<GC<oMS^V`RqFa0fAD*u?<J#=gbrxCv&p!N@j{o9zu!c(Eb+FgN!47Y*_fW$^mJAfk&kK|xkykz#dKcV)KH+YulW?&Z2RMk5m^tzL>1W&bW&u;pg1(631S^3?2pI&kHO7lfCgZfAVS=xC0_O*9Z~9Y$uLG(s(r6->Jms50tKzG}7pBys<oi}<LK*rzxZ~zB6(}X3SDY|sZ)wcaPznJQTr>Fg#c>Nc!WWf33KMf!GX9M|=I75)GEeBSf}~1PLH{6zS{;oPo3c$_jkOfEPI%ZQ;WIpUj)y+PW+3zJ&&y`J-!h`IOm61cH*Q#8fL1j#4*8~tMfN_ZT<-~WN>()F$^~@NGI%O?7n<gNYRSyQ_MC>K#2QRh#y$JkQoiQ`x|+N{xV;ImPo9yr?xDV$R&?eIMjzJ?_<i<^e-kpORZxLY2t+impH(rQaOHLsj{0ct&D=!%l(c2!`$a|aeaXVd;1D2){KjQFU`E=+t1q6|1+lu|UA}k~Rum*b!Iz&!r3>+)*8LhAzxf?W=zsu9k_I<@qa|?D(e0@QnuX=gn3w;FJ%=nNhrJ2m-VAA!EO-%FDHSCSgBD&%t6))PEn3c0oqX`7e)DArMs)i9M}>77S!tdn@<YoAm0jqLyTRJGYu0*%oXCV_epc~n<Ohn)q+&H=)V-6xV)GS!|2<>^MO<XIf;PgE2$#ABDOd_lDYL|as9rQG$Td9oLV~QaA3lT#BX2+;Z0)X(c=>nnrR_*HYa6Lu&v<;Gu{p)CntC#2qk#A+3Z;;=l&B)xKG2fpDxu_G-6=@~mQi7}!5<!!QDM12eh{h5<b}J~{&MG<7H5s0|IuFmk;i#U#1qHmSQw0Nzw(U{nA47>5Y;$6o%+>T?^MES_mm5@)EeexSRsj~qN+nyC1C_~lYq&1L%5cIoed1Hm_?O<2{t^gMeFDt5lzUrr7@K6!B^bqm)X~mFyIsqIJ&~iX9}GUq9a%8Pj(Pz4_}Tlnatsxe5@9s890HxA9-}%&KW*0Vt0M4tdutpKrg7$^5IWtC|&0hWs_zyR)!7aB*y4VnW!ZAEi8x+BfW66nApNd1rYI9Z-w9ryF{OhS)<AH2xcXt-O?FUU_Ct3!e}B3EUubbb47g;O%r>uh&p(OpR(N8pY6P9>#?vj+h_QzX<Pnb)2v@3s>n$w=kH2NKr1lDNe{X-371t(ElEcrBf<e`MT!R!BfA|Ps4sUcVndoaG|&t>Z-dsB9(gGHA|%_5a=IX%WfgT^Up4SGhN*cu4M2dHduiO!8iWFdKLSUsRIHKc!bD>S<NIOXm9coxVr9Xlk}n#{1cF^?^5NVmtB&K-x^*x6KfK64nm3>;$V;i77iK4R&rdSN#zX-%?u~^3F?9c-E0svmPJXOly_v>or^4YvlxhpMhq4OhsfcS7|AcovK|_}8`65;8s$rpRv4qj+uR`|GnZ*SemxZGZF|~q_(ca;oJ)V37{l>Am<JrX5b8fRP4W&8aXQ@sy61Z|~RI|g9;xW*`+(ppmdL0OxEk90-u(yLE;*_TCh{G0^()&!`RNRY9%C7@Oxn?AK!P}(Gmo!5HKsQkfH~{D9e-Tl`2H4o7H^AuT5=PM2TnmwPhehm!GHyC)tXTu!Fx1kFmKr)_>dpTzfE0M+C^Rlea!cMQex;4Sq-eqLu(}b5jv#n(1Sl6$G&}2LKIx*m4M?Fk;etiwo9MQhllD^vb^t_RZv}27vuFF<jPghupZPhdN+!ewCZ_V0f(y_$jP#JK>PXuVA+EBsi!=;_aZltv=ox@IX${&)c8fpl)A#OHeQeZV_>7AD+BkKf68@Ut956#-(Ms-oga<Z*Hg_^98e&4@4nu_!YEjChBBOzic~s1~xISxYWa3MoSImbx!6Fb9%m(68@n<odfC^meM*Db&Wn3G^`qPOt@9^4tzm$ppMu1QN?Ohf9ok9jd@WEZP@E%1DxtWNi(lWJ|6Y>bvOC?^$Aff2=ES2vO>ULY=8^k~s(rhdh7teOhGk91!+w-O8KR7n_Z8<C>!ErjSLM3Ek6aB^Ry%jt!$>BM6-KL2LHN6EjQuSLi>p1mid_U!*dD_GbL}bzu!F37R|Aq+gI@#~-sXEqii6D;AIuf9!dpgu*=Tob3C}LIri<*iz=6k9m)?WsHlvHaOHqa`*sB1?H9$*03ha%ZLrOhz%5l$bBt)hLQ+kAh2kjO3t3Gc?7dPUg>Q`{d0aCrkFyNfS#AAaQ#C2lfe-2_M<yhmX5s>R?1+BloWQo%}PLUT2Tn|JO+aT<4{ZJ?Gus6fJaOoX<nnVOqqI7W1+KD1`$BdrlleVxcl8WW7ULoA((he!RXdkuC`mm{LQ<|piG^=ac{Q34Q&Hc%WoB&zbiPz1^6$OiNp%~<LeA>#KAfOJAUTWwFhGlGjj(5_QPs4L|>I>Gr-6>}Ja&MmUS<deMWAdp8VCGBmoaBNCj>s(%mF4KvbbgV{=G2^z84pRR&zo^R3a@PVfPj|x;q+}$P%W2cXa|Zs})*nP65Bm@whPe>{->)nhztI)^uY(zyI@4eZfz9nlVuNPkxDwmJeeDdc7Rqph=JWiypz$dXeIZyQIt9+ulgJumP%2jt$m)7;+p(r_G#NXK*l-wDNuE7$)kp9{CCfspDwQ3r>jx1>R~3u*DXAfVmSfPF`3$uxR*t%Mo}n)|pj47pbw1ixi33@kk%BWdGtgWWz>KUQL9JzBL4?eo50xHtD>~Sb)4aSmS={mh@h8|g;;Chlnj@-#EBagdRC&~mmSSFF)5D>GBFlbZEb9FFkVIymYlJ))52Kq^oUk;!izxov*PSsqLl%~HPt5HKNH-<s`fdj-3AZd`D2bGK#ROoZv7b`Xt_zl<tEsveQ^pP&GF0&3%SQ#nI$6V6SQ)-cC1M#nKr=_j<RrJtJdXqc9`ix1w%27Buf!?1<l&dp-bTj3p8m4&up88Jc-QllE)WH^E~{tL>vQAmJtJ;+BGGT&aDsAu)ThBL*>yv135Dz&gEnlGI%A~od9y8VQACh~#n1USjBBzRcmk1cV#Dq~C^X@#MgA@i9QXi~r)moc*rvxd{?QGplaq;odb$CG@*FB=rOM2O0ANGP-`}%b^3!M>WGLfeOn<SUE>-KgJwuA>I#1e#<`adM*Qy@CMJtVoD`cj-)TuXYEn7z*6b&#mG(=bXn3zDZT~=2(u`+0KuoXy9_?8N=bR?*_Q*MBW6UKK}Sf8@);bcs%)U7EH(N9Wj4_g>5YP%~ymNu>Gp#77JW}^n6Ry(>iKj86^ba4KOVr!nrrc?qGo{lyMCs@%t%+HpnPJZW7u|i3<N6*BvR04ZwM^hA(-7HIlBdVo*8j90X8m!cej?pWK?t+UXaY7z(n~4EI6^wZo>3628+<i<rHQ+PteZ+s?drov8k9lJiCcV+1v^vOE?rbJWgE6iD>izzONH3Omg3eaF1%}KiM`M0Ohe>|ea$eGhlt=Tp^)O!{CNT&C9Yz{JpqOR=5gQLSd*5N7khJ>L50Om_Xw2kRla^R`I$lWLK9Q(Zpw9G->#5TbxqM>4{vQh!Rb<ANesB5L`i}`D`HlIWnnoDxbAe{Fr-%u}x=fL+r(4yGr<+DL2p*Ur;?s3tY9i4V<O5H@KNLTxpeD3hK(lbm>fqJjg|kKVD?B3VlK^N#7xlvlgj$OJHpSz%Z@sGN@I18>5exDHgky+`vQCN{Ba&ZD+`E#cOJWt6wFjgQBKvV3)gZ3fhe(A$ofw9S?694<xDO519ALSO;NFX08;0uMYhJaGD_@;8f)`Bx=Om>rOsAD8c~~YVc3->)(S#h###2%KC`!q&ifHL~tMFS{5@{nK!uY8`%Td`*hIe;@HQ=SCKl}BW==)%mtDHt>z&eQgXY-nJ*xl9e?1kg;&@OOIf>+ebBG}Eio5!9P)TXRXzq`m+tazyzqt#~;Y-by7NcVRv18V#_>2#-}xd$hf!yx|0IeOw-p>-f%xOk-YH^53sXYZc+wrHMGh|_gZ?y4F(GqhWT00Hfr*_Zg*XI>v+)4jAdW+fYI{k)WE;VQk5#hDfP6sa>ds!+(uDXIq*a+A0FvG+uMh#<vDc4#o(j-%vQ8vl`|EXP8Vcbgpe3APhOYJ(ZX`>e4r5ZE7vB+I}i=ost+BQS|i)fe<v2G-0qE+7r}UC?a;e2dSN{*p5Zz>h3Iya>*MWf!15OA*)px44mK)ATB>lGNP1iwe|OAMe6EP;0<!k#R)QV#toFv|2}IT2LL5{aZr?{XES$tJorduX2to((<ffn<ltMI0kxM>B6b02r|L%UpXmep0VR;p6iCM@)5UkNR{MZ(=(H;t86&)v}3$y^a;)R#x?!+nMtsVY?(DrbpC9D$b8TLXwar-3=CNz;EgCn=~2<YE%FeDU;$}VYO)s^d+jb6C}(ZW<If0+Z!_h~`Zsfi(T^RFvSFGpkdAX+`mpW9>WX2nVsH<}1JN8ciagKCAzoaCLa0<753eV^%)$~q&EJlC;7Yz1-h{XBdOl-?*sXF5=VYNy@hWCcIPuP>rI7Ls5)^O%1)W8)j@s-sr5$)Nt-RIQjz+k*pf5|o-0M_k%1d`2mjKGXjAVhZ$o1*>+s0JdX4AVp1ZhNhI$$z60|l3P$3g}>+7)6AVRN_yjH*plnO5&fwgT4Ln-;?({=rQ?Gd<u};o@Wj)w4rTh5_XqISrBiY_4G6V~{u*bV%fz=h-WD-g*(L-)&EcJlE^TbN?S%upiO&NrNI3B`1_ft7$;z$`bo2_iXZAr`)@=1Q#TVllGYELB+9eIYyeP^`VIzVV#v*gP)B{E{=`O`ClQLmzY*j47jLL#_08Qa_KhHT94d?v}#@-d?XO)BCXNE?I9W=Y$a$o=3*tP<OV4Y`s+$U5<b#hF(?dqk`K!4SL?V2qiOEUN_L4!OZi*PxOv322}TiV^X*Cs8QW%Cem<axmBd4$c1DEuimqX{;PWpybbz5M8qTUr+XN+lG&<*Jf#c!bRo{N1f+q=rMttQlt~rX*BRiA9><?50A)F;jURkKT-&BVCig#Uske}*pH-7k!K#?9x@yMbmV|Q3L)~WakI~C7TZu{sIVWft0vdjqUJMx!SbvB&U&EKfy&6;+Jyt4fEn#P(zk}-(vCl29K85UDdX~4Nt3&v&7g8E6}S?P9-vfBzT9EHYo1W<Zp9rj3`v~J%)=>tA8ET?#*so*a`x)KEdkElxR@|90K%nS+FFqU|$Yg<I%A=Pam-^F_uKj@<XQx#W@{0qjCd-M9FG{Uw>001N!C9^CBr@;Hc&-WpQlBwBuh1a+F&_^#8#$f&!L5sHS!5~fDDP4a!4Z=H>wt;A&b_mEXUR%u9Y~Eo-f#!st4q~Q6J<^6m$&rnbD<N=$tXKepbD7<fL9O)DhzXph&IoN3M>*7gl{>D>SUkR2MTG6faFR?=Yez}-bn#H?0+Ls8M;am=J@QaYuC>k1KtYIsE65NAj{s!_!2_;+69A0($KW4)8^?Z5ZMx-^T*6&8kN#*M7Nu{uh)S3UXrfX!!iJ=Ug>`1qRrcV3@;aUa6mrDiD7}>hkWIozbmNw%uVNvi17Ex)?<3GaL-dgUdjt7E^(aF*k>dXu-K8!JWg1gZ9^sJs6PP=P=U}~GvUtoML!jrlzv6N`%lc2LM3oh_C#)JPN=z#CfvYcWZAAYP!-$hRdg;0^3n?!e;7xBtih5t;AI}XvXx&;$%imK2yq9e@KxIBX4>rq}kh?`<;j8&y*|378wx(uKhT?~LJ~ZKL)*qw`CgTsT)C1v00?73ZfJ)c@_z2UD<$zi!J~X{a`nChD%0$IS0YqXZs(y!0(%Aw;^K3S&V6dAe(;%P@Kd8mmm5Rv6IYQPMU9ijxa96RpuHFJr>w5r}xD^Q3sDT9-hMy5vQW@VBfSzcu5ipKq&&p7b1Pcy;SPt>Fniu;;aTV0_sXJ^684TW}1`PnL>uZ5@9P%w;uni;Mw5X+cC0uiEt&QY#js2L9ctGv(kKJUo(O(P^sa&<XF=T(JeO624>63d*^Q}zAwx@?|HcSE1FkpZ{2TQ%n&NN)kXC$2D_UY6oE@$N5!xI!yzPE}*vEPB~NoNzl#Y1cgmEyf`uaDsrcvL#BDyLI{IZN4m>i9>SJjmCkSU4t`0NHmwiPvPU(=lFevMwd8|Mz%`Z%Dr%Fo`oL$xW}>@+p2;Zjud(_-A5WkR$6bK*mfp-Jz=Yz-XMHX5R4{bUkzhE-bOXq&mKaCSQFl2qTB-ch0H8G@pitle;U6Ya(^Tn-U)rW7QszA{nw*(a!n2>cTYDvua#ndjroKEKFzP659)BuvMsE3>JZ2%f$mO&K-i)PSL8O;=<7MLlnO`Xwhgjz56o#A>0i#2{FblxK5(-wcEqQB&TqMC$^92GwjyTF|9|#ld%x^51E3qRquwbBT>|b%**Oy8By+0{sEXs@eoPHE}S5mWPC2mTMuNyp{MwOa*LBGP{j{413=^-iVnXvRVl#MGDzF(OE3Gws-MsRtal_sXrL;^Ie-uYKhNQowAmvM=&3*IQAqn(VK!*?cIV6f$km{pB=d8x85;Dy9v(qfgO0bXlUP*Gp$r}?0u@?#UQd`seg^KE3A`@I9TaO7zNF68OxNqu8g7t`1Cx(}5@&VGrO^qi>l#qyxsP{}dRH{Yvfzdq&y*{PhtWFy1$%2OCc0+|hndM<`e_xnn`^py;4*(_ee}hi?ir)U4_yfj$g;i~q{b&FIRFY^8d^ZDDo(yBS4#xB8^hGA3MvT2mXtlAcxn2*bQmd3qmND9@!0|eXU{ItRL&4EfK;RxkZV#jI&^jGuI1*-IYVkBN{U}-?B?P8OeiglFts#*1aYR;or_Mh3SSlcThwmG!uJLTEV5Lreu;TQZ&C%$b8>d+SRpXzF6BcC_ZKIonoaOa)jx41wHlf4&qbKmmVF+_U#D;uD!bL{a)HZu_<#T<jBBcSbVK0vmsl<NR^lYvdbv?nc`ymx00U6aO9LKJ@K6M>#lW!-HeC83bmfEdm{q>+3!gOP3POob@Qo5DeaW-KxvhFjqJV-}An0~sJd}V)!Al+-jx_MYns^)_sz9Lo6;U`)5b<Y#Xj@PiDX!|7N8Zm8k?BK2ud;HFwFVoB3Y?G8(PJhWyxWgMY5F@;+80r|I@&4=()5e!K)bD<2_Pfx;uo+PBKMigci|qwgLqcMh-UjquF)?O${!W-`g}kYIZ^<(b(I$J8!R9)XQ(uIs2IGI?~uAlIe|&Aa|@G9AEfo96Zf=HGb(h{JrKnEMX{y5n48X?kho_ZD&O|qHQK`_Di&JdN&MW%_X8`!X3U>~@&XLmhhL@2idA8SxF++RsX;oaL~USXRSOJg_b3ssyJJZo$72b+Trqx0`-BL6k-p=k!AY6X>)0Bs%DCi_JMXU%Rp<NSM5Q_UdvP<&28ff*UpP3v$!~vl4V0j=fb*0WDfE?z%J2>Kj=>FHZRb+w2f;m@K<O0;m=DZ(;A@^yScH=a=?tb6Ea#;6W`ufCc%~!_iA@Qfv?sJy<8C*KKqVC8)usXi6bvZp+R}HHuK;(r+OCQ_DNogHOFHOqU(l>XoxD_6sX`^tnPL<Y*BlGcIftwv7PLrd;x3+8{a>j7MtqA7DxDHsKN8mp?_g@6=;`UU1*l*CWG$o-Wb+*kqDGEt4i>w3|L1l!!r#Q0rffJ&pX9llhnMGBB`H(y+^Z|b_$a;)GWa1%yEHysbR3DhYovpk<R@>XiOh5oEN+uANaj-kAO6wa1^nKt@E}vVSWl8Pkhpqw->3!QB(ockW}Wu=>iy}?8Q^o`6}top8p%q4ZG+<E=S!Dj%RP`X4FjZ^4DqmhTZGknS<2OLe#4>u@v@zbCJ^bNCud3%_sT4RBd^@$ZBn&FK$akBRx?oZ@N8aUNQtqDGu3kHzF5PiSPGyStP?@c1fj$wPq;jcu}OGRDY1+lD+A*nfaGf|n(Z|-jQ3Kn-yZ6Mqx5`kP>ekYsdL1DFxfPQwS}!{#!_s<m)w=fX;){&U>zV(54xkXiYR)HC&2U<b^t~49Li7R*FqioOrkI$V87?AwpSS;s=ePM|MiEcxrn2QwpY15VVJq0PPfHj3$X`bnrPCX1TiGvFUyPND<5@S>{9y+D<7aW@jHJ5ITnNSvL4z{GQw+O$q?q8A{d@UrV~9^ky663s}0ySpNh)?s9L0UCQ0v86X+%Vd;b#_u^;}BVj9Z6LLCr!MXhazeUEIFliyAST~T)2ohxY&_#<Y?;i{1f)6dhTH#50`ro=&oafci@SM#r+0OUUEBjwT{=ciySmiQFYh^P{j-4ddsme9~WCVX7qx;oG+;9QFDH8XpI@*JL8xx_kP9860iT*yRn&JktV0uo^>C~W=unF0NP-s(#jED}QLGb*CT1OZYVS<4R{f!lDBb?t0z3Q_Ub-r|9qk1NNQw%moF==(ZQkTX8xfT||*p}3|%A-erz__VrIUY<g40^GlO$sidkM$%+H^1QPi+}&i`RCBC~nTRd)ws$P-Dz;DPBBIwZD!gf1ZT02G&~Z%wLI(KZ?!L5l<)`*j$bLL~{M>ALTVqzfpbVao7k%T&(qA?a?&f<UwDupM6M*CZvDZl;%Fp0?{nPzt^}mw!s0y}U-B-ms(sgSBf4v35>3U*5I5Ncn>1dk&UW}wT3*e*NsnBo7YHqSKFS)f{VTmxwF6?(*<UyRf1Bj-(BLc;{Lyc(Y>)jo#wpFSfo_N&`P;MjL=x86rMwnWd>Rw1JwxjgkupOZOBXJ{>fnjU{yEY$6^rsyo1XlWWMOKW1*`=9AoERdS!deJTb5?nk1*GnAy8&(Pz>1F6IU`q2>#ZBXtu(hhZ&{_aqdg(LT1m>9bp7`Z=0gO3f04ufRes(A;ecLhjMs+MO?n%VSdPo9>97xwpN2l}O2pZ@&@ChK19;!||JSHuI>*`=sXf@D1lgAJR>6>G$RhjlU)#;TNDUB&TFo5wS=N~m>ymJ6+;M`O(9k%H5dcj~o>JNu&9^oy%2)y<xMH$mG2GzBD(mwsP;*zk5y68z?Ahi5CW3v;^?^T=d`==_M31xN3jS$-426*in(DX#n^c<Y&T9K2{-pHYy>LLK@)9#ct%6o-*Iv*zi;zm%yqEs05ukv=u>!16XWk;Z_G~frSZwI*E>g}I$!^i7_F{Q@5Fc#(w>lFR?;WW8xDOMhdIZqWoShMga}x*;j~XtO`jqIWn)nM;Z5nl#QOc`6meWXPo&Wk5wfn@i-8Q2c5zM=HrwuWB356~w0awI_+5(pqidNelu*?3$eXa#uI-V1cK%H!-CRd2~swD3WCYTwSa5Z@tNL2pnAO=4qC`+USY+AqiO7PKIK3T`Z%lm1~*$(}L*<_{KwOI!s#}=AnbVX!8B0;2qiFD&-I9sw(-}F2{XBU|!_I-BmKccmS$su%l>;TlcdXK9#U8Kd7hA+=uB=ztuJziQ*{3BiU8=Ljbi35Wya#FNZm}GsxHidg=c5TLFJhVQ#RgDiFKOazAseb=FXQ!-RnHdhDUnD3azsSjjq<A~3t_uwS#)T-kYzIp_nCZMN%|_g)F>V}1lQAQt$|AEUNLGQrw|4Y4eE*BbFN=W7q#Pt_y7Ev~JBgXW;D-b%u@%fbvutDv?@s}bW>P`ZGmJRR>)}P?@k%ILB0rDt%#o~mVE7FU7HPddr6C>j^2sa(Dw%;VJ~@%K$$|>0jnprm68UAJpp|b0z%Q(vyE38odb%In;Oum>G;*YLy_n6q#VSPBn>@D)%|Xtb?KfWY^ppcd1eQ!%$XQ46j#ztq(9f~{CJ$3y?P}=RpKOZIm2A!b%HH8HK~oMtB1@EP;X~P7vZJmeJ%X-np=q@3VgcZ#SAXcdv~C-c5#35mJ{D8u1iYadrf7j2l}>NYGaU=Nu3Mhx@ivsAjPF6^*#L!duMvKCz0uRJIEit>zZL$K6MmoB#rA*BNo9^O_gagdgakchP^|mNqsfC%4^<n@)#tFZsoR$Q0Cf@vUkI+I7r=KRAf#2uk<h=ETsuOkO^zlI&ZpHy6OKt}!a1Qzk@30E*XE?RMBg8D+5+L3F%GU?jRi#PRpFzig3O98pW*#PY@SD0Xx%lXwEQ&byD9i1VUl?W2326Q_Etdmx^)5B7+`|H5OTlh53}HNlpkHNUgYP(v822Ks`L*8IsDnCBIV5V#7S5wz@uD;+m)FwN3HCxR5A9;d26~SpFN{HoWkI@4~G5{h7p*^ACs|nME<#jk`61K1@V3P7g}K7Hx@%ng&OSFK)nL4`8dELgO$Ra#4UDmIOfC)gay)7Qgr~URbe5voheQv2}>0i#iP*v8<c_~Bmhm_z~DsODWh?LzmHl&*Q>04hiD=)`|HWAbQ}qnmdmdK6MO<#*{)m(XKP{sICOU=7*}eBPx0SeBkF}GWO&-}vS{`e6l7Ggsm^!`dzQ$fx<WKo^DzpSt6bp1AwH%(@z#HPr@0L|TO=cm<Lnc`fM`J%w*AAU4AAh+YZYbzYeW+t9ZFG;gY95!9NSU{eNy$iT*j*S)hOXbF7N<LU3b`)wvpbQn(uwjYvlPt=O(^l?W_Kck!JEQMYd=HbV>{zb9BJTfehy&>1ev(27|zJBEyH5llcTMBLhA}Wo;_G1l~=mw=6+r-ZH(pf{qODA70`pA-bcez5^FY#GM<Veene(xV&g`BvKBS!OL}FobUs~^rarQ2}0$88t)AgP}R2+{peh?8DMXNZ0U&J)DbIQep{W>VQdj-8deAe*Xo<Y^uGZGKOE@qh}X%+CYrzpNVF?@gh3;`#__7I<!GS|A9P3<W>o0Sux;Z>vErbnxjF@DiO3LS;|KZ8db#BOnjIr8Eky{j!};%kx|YK>t8`k$Z7gWeYfouNp37kTKgJ6X;OPaQW(7I7045gWZKmUiZlYc@>lu``pMTCxh2$DYkorn=3B7(Q93(m<&@%CGMG6urI(g6v&;@E~n0gYtj5NrFwkz{uvW!oRS@5JY+~I60TbHBZcgALBgwT7g9a9Z4Mc|f_>xD5b4*f(cl?17u$87{DR^Pg8^BT><%$aZZb#|Y~L62(SPBdQ_okz;KWFQL^@CA2>1-K7AAQ&jyeyh0!UrfOxx@I7++1!7mgUt~FXC4TX@<uI~THv``s$i*J$`cJlzYC###8&G@H^N;V(d2~SY<W}bZrOIL(lIOP==gAlp;8!KGslku#I~WxA76JI#nul&wC6c0cE0fROMoe(@l=Xr^9={x!*rK9*d4+y5IaUgJa3-8@O)rLjJKa4ph?k+%Vu_c&>`ogC<;du4@j~EK&}K+cz41Wk?EAR{3%bhiD#bEnc`_xg9mC|>}|=Ff~xn-+>zW@yFBm;+r=Qt<ROaa=O2eE7iT*4`(h*D(iA=48GP$@m0aRBEj5bF>MrnG-Hb9{Hc1V^=6%(^i8jg&L+6^o>|A#5D3pAaH4KBEzu0HP-)wK#FS<l#{tnw1cSS3cyI66L8cO#FecfoV`zUVGI%)Bqyi9B3!^rYwNYl<P$P6JBeU9S}6UC2%5{Kn9&<{;AX6NB!OkG9at9gcRz%8QqzB{<w-`^f|n86h9bhln?Y<9zWZfRT`dO`$=a<<sM&fp)tHsXcq?XUsl0hdRM)ln(=K+93opbqqd6WMU#u0wc5S6aP1CE8FX?&z)ogI;NeGVzp|)Td6BvBb}h@;QFj=zkdlPZj1Ovsu=vVyCfH(1F8cN0g+8uLr>qm<n&{A!^twuGjl+e$9>&66>wT8O)>^Q&Xe?C95N#DC%O(G;xR)h5ja^8MTC%6Q~fq$U3Agzr+_K2o)Z{^Pc!;pn}8(m-hw=vo<tnplm=fpdmE-Y7LT9lEJ*wiuG3d_7O6_7uO&SveOo+z(xj<$VxI!td8sebID;PqV*LLXb?u09uwjk6P$fSn8FK<Xu|!Z(Oz?Od9n_74yeIDR%2A;$%n0z#SRJ0p)S|6V?uTdyc2iA+g`9HTIvr|pq7AG(Fzve;#uh+S5&Y~tjTK!)^S@>>eCbH_fqygQEY-woBwxc4BM8?-nE#+t$bdr)RdU&&+t;av9XN$HN_N_du7cqdg1e@Wd9c(2+OS}w)PZ3CpjE}kmhnshM=a2EOSEqf@C$3yD95BF!QO5#N#7to4gYhfX-%<_&1`6Jm3&y0$!@-LhQK0^m8I2&RAM5eB%XDiJNE^%M1``Sj6FI72qb9KO%XZD6-494$m3X8iy0ZQeU!N7_xRn+wWkqVXADe(Yd0lZb;Bz9dDYdErSu5_TK$l5kW!?2+?g(FLh4^Wf~4M9q@2$V#&Q@vJVcyDJlC04Vcf6Y3?Q}tz{){QvGw`K5s!O3I$+fkMBE8hBaO;@BE|dO5yd6qkFFY9Bq0dXR8uGDDVim<q8qhTf-R%4-*!x8PWHWoOm?^Ffq7<IfU!LP$bsdiF@8hCyc3BL;C<1Rp~4{$%dtAdR2YtcQVDXk7W$iF^E@t8Zjb@`Z-Hkg<)%ThQyU;18IGK`6w-2{G!;sJ^Aoti6BugzC@8KN28MIGysn5r0THW_?WOoGQMi9LMRcvU1J^PuNT3%ARZG%4wBsA#AV=_Dn-2N#1!_wiyk0*wf42b#A|sV$jM;r#ifSh^cIw%D=mCDY*I=nGB@5gu^rfZGP@|gXuvRF(1nT-BrX0#fg<HM{k^jdx2+%=TzQTwzVyfpsH(T#V4N*Bn^H5<Bq-3Tv?<2(p?~Tu;PHO21KK&E^6vzX6e`n;HV+wN!_efSW9Kmmcl1zR$%p#*NU(l5VMlx1bBw}|nAKBwEsaP58A!obR}_wfe+cQmo~YB&z{{$l!M_oDjtTS<X#`>XVrI$`BUh1$Ny3<|U)B#zez4V-?bV#sjLeX+J@FM;x}_Xv{!q4b3>1D%P0oXG>^qhM)&EKXY|&_`B(E9Y!|$7t7k9KtcUVlyv-Zr2SV=5*Kjj#Inm(p&WeP%{ur}mG98+LUgc=y;Eyc6`<=d2-_lgE@9b)RmMdAP*G05(^U;xr$xW2Q$wGWe65{m^mH51DXXaK5Uo9J8*DPn9G(3%ImBQ%zwxG~`)HWk22cs~h|fsO;;id2WWC@WRw9X;F)E-fpdPc@)(OzfN~rWi@wu2NPP&$E*D(3cvov`UiSE5!Gi6j2Dn^*=P3dcc`Bv*WlFhPWN#jC7v|=IITu!x=a9%OoAeDyO=2)@LizkeSGo{3(and2hE4lY~jL8kSvarZM2EFR*-;59gsgGx(P_N1-V+&Ejvo+#?{!C9`OpCjmf7R-N32PUsoE;4OgOH~a_A{y^-NX@HQlE{Hww{`od0k&mw2d6Opb9-i!mt|O#RQ#BaWhDZKw#SR4Ru8sAouJPo@Uf<@9UO+}}iDUsI@uK^jHGVZ|W^vML2SjUM4r(MkE|o=^m?@c$oNUzctHN`aRW3Pnk7ix)9Lb}h-g(O<iqf2&lxe#XVT@}%D0T0^mIxYHw&$d@QZHd9!dwD{O<qqu!XpV(TK>j+vtpg%TYdGxGWYimm6Dl=R``JI_YF~2<Z*yyrW-txDH`6wN-~{$psUl4fSD>wIT2O1Oppj>6NK0A#Ib~n>>$y{wiqSGqH&tO?d8ZJf@t`h+c3vT(6n_R0Cp~N5-!6uIpBs!L8xOH6AiRt94Vsy8iwP}2~5t?si*#zuyEY4ZtY4bE}`gCHitJ%i(5+%-w*VH_g`XiN@yjpW6hp9sm{ZFRj}UlSy#(~9d4L7nGCM=t+}2J$TPg96?|E}9T~$uN?dN~DQaw`#G{Vb;R1fb6fsH?%D}?IY0Uo30QBr$g3rq=()(jD)Q4LWQjsmd4dRi(evzd#fM3?#U<MvFPH0}mh?EoBGO)`iMYz=vNsZW#0voQ_J*-cuOOq$a`SjS=X}-Ei=MXSu7YYI^noYIytXE2-i(-uT!O7W8Cs8(plnEgLF+gvfi*lyJam3_bIB1VDOhUuxiEdGD+X#k^E@#gsPbsk`awNI=74{Xwp#)b9x)hXju=O%cH%KEB57XW=`m1zT9M+}#(!Cr9QEB187LmVq{7qvujC+1?ePqfG1C5>U<EZ6fNPK2AIoG;tF|44#pUDlDE@-rOlpIIHa-?-4UI)n&QA>*!@gW}Lv1!AX%z7fQHmM4W*Sy?+#;7tdrpnB>p7fd->|-Nc?$77GCXN4VCsxqBGOve;zHH(NDibVy5+q(4fn-g98YNCyknyOTs+r|=gEZSvrL;uxFH3n+3R+xIgeanQAvHou)Rzz)*4Bv^q+o+)869v*Ucw?TB5DJnWEQouq{P1SY`z`+nf!dVVSgXJqO}6?C8;A2U(h-RBgWun2G?&iQP?>%vhUiSSL&?0X{u=0oIBcywK0K?1gFSJ859)vKmibsHjSB{jB*;DS!t>cv*;$QH0;Fl=-c8HXce0%L#|gFHd7y6?8|@yDJ&NBiT`NM_L8VX0-K;Ac6#TFHLgE+5o9!dRrmp5PmEeD1kDe^f6JlDj<@mQoF)D05q=k%1_gs|C|IcGd&L19rXokeOf~DVuTpB@i7AtXSI*q8?PJ?3ef7j%2t4`OL<*Z*@}u}Hsx`(u&R(0@x!WlpIu_`g#N=e0HJZ}git`H+zxLUnP6dGkalNJ%^yC_tAv@PY>D_D$a**%M!AFg8e#%cxdRkyk@!b=5ew)(46}ET<B{ZIb2XKeq^)9G!n|CLT`jLXoR#T$e^d*y*0=`|<Ml|>}2=pbEC!&w?SM&u(>+74~A*j(2I+c8u8L~QYxV}NI@U}}oWsf=^;3oN7Ug3#6>SXRDQ+)n)5GYJu$ubutQq~Q0BeF54Sw15Hv(AH#q_<>xFkZ}Ela<W(mij|`3K;IsdEFAA?VBWO@jiTDe8T);cMHlox&z7kusaU`7DJiJ5KT~?K~ba8aeQ57fi~2d4;Oap_`IWScY82Z7M(B=MmSseY*Y=j2lT)(+1Ts7kjQ&9!B|`t(q#!i{}VQd#xd4h+70efx`?;NP!Jf(W*~C5B{zH)N6t{(Viq2&w8v7Vb$!G^N$`IAI)7=%_D!igvm~RzZb{?DK6WYxwj5&8BbRW~zqrPut8zy-Cpz^5tNuJ-02tP|XM=n>-fu*Fn-S=et3Ar=*jlv$5k;UOWabhNU?-L1wxsCN0eJ3Z+W+Gx#{fj-Xy+|OTM_302>1n1)DTc7S{aMiRv{Qjs#hQ{{mB8Acy+3B;tA{PUy)xv{vRTkSLY?e0~|+41P`-e`Ab6CM(^agF{6oHOWKZ5a6J#wFexo>DJS;woiQKaS*gCPp7DfPS)Y_XY%lPBrfZ#q7e{BRiqM_NyX|e4Lc;Bxe;G+z2a0)vZYZ(sI=%tM_4^|*8E@nl+9wybpX`FV2_?=KhNgHlkOfg-@{l|M@*ZJxu5n@_!7rHgy?0U+5Uc{I2f<Q?kR9uL=a$JWU|&iMoR~iT(Jq{^gV6qQzpR>-P^n`OsREM?CT-G>F4-&a1L?t$k|{p0+@T=@pfMEnH=QW->DSCz^Zyok!<idpmcClFY^D!fv_LI96r1d|@<$mbD!g~<KOWP~OQE-NmG~kG4(VNZ$nY^YpC(CKl*K}3fyo)53?ZiZ<;{{})bz8zi=k~{oS(F3b%lD&bJzyFXTPqul<)<`3I}Fa+@Yf?@X65Y93kZmpLre>v(RP^aESq8UI9vPB|rOxe>6Nw^H^+5u;o2sO97$zH-RrkS-BQakI_q>EUq-|j{xLop{vYj_ZsCoO@lA0S~|7PrhpUPuf8p1aD3<RvRbC!@U(G6Z~fGym<1(F>r|FkxhVILWP0OT#MVGEAmz}bU-6V&VKOEdD0z|vIEy9nOwo|=Id1=veZK7;*(4;RCq>Q(lG{9Aa0ftujSKa{w8B#6k)<Y=7F6A_uSUY4mGK1cr@8k-h3Cf(G!NACVnpp832~I<==|q%7{0)0?AoUEpcWKQ8dRJ&;j+!YC=-%3y@l+<1sd7XpKa54YAD^BYnizj4%b`QF6jIq?)5YV-7MZ0`3NJ(E@nV~oP0|D@uE=`U-&7@@L0fw?VrW9T+BE;5cJ10(9TXfH~<&KaZA*$46ch2Wm|(6&J@1Hsic7GVzDR;FcXvJB1G{x2e&Uq;SeorPUMUr@L{U#o^!jUOPrH<X7vbmzcyvFFpR`#4GHCQJpm?JjR`za4JS|!SX2rm^}&Ts&OIZr6ZwLQx5+amTdp2Q>qVus*j`vhJOMmZbr9f^8g>Fy18zLMr{ejtCJXR@b~#G25T_e(CB`fc9q{CH@`MN08UwZtPCCu~m{q0jWg&`^lR+&c%mOAAxOBocg#gY+`hYYgL2UmWO#U_O@n*7%HuQnOyd;e9U3R~mF$iw{x9c0`h4h{_Ku>pLxcCTPBTxUK;Qkwm?3#S=#kh+Cp7su8z7<IEpTNK`BJSDfZMdT3wB4?*AmreMqVn2BwpKlUDig{>KIX0bsY}?z{kptd+AIw5+p<hdbpRIfa}kyGrhpP@3?Xh6vOo{2jZSif?5A2?i`EU=5CfNOannzK*7ye9rJ@?r3Cub|FNnc_8(@v0$%)AbFvG}RWZpW|oMZzT#D)o>EaX4(qG{*A`LVZQoH&M|l9}Rkfe3}+vI<G33A(oUVuem{lqcK&s)3F^p|Hyd#qtm;hju(eT@S%09iQQQs58^nT%Ac~mjfE|3MS>$C-vKqwjmtx?RuG>ut>w)C0Hhlr)2l<U;E41C=!*Np(JoFiRzEOZJ=}=`?|UnZRwR*L8E`dVDG1G&jTu9HZpH85E>|7=5ngS#@TS`Ibc>&cgRvc(RPz~#?k7FAV57mDJ{9-_`JE<lw^4fD*=b5N6ZmL<KR(Tmed{qe9vr+_k6%dWjO302yTQ3y~^ZC#?fB?qc@sT;qWaGO>N`nA~m@4t^ote5_BXp8b<Fs-Pp-suvf(tuL=O$#%#YpAwZ%Kc+wQVlRFnf8u+MO5RIE@GYZ%VPM4T?Nm~lh8bDH#OK1m$L@~3PNsk?C9YUpI+hgm$`aPaWYA&vEC&R?xJ?nGgDD8UIyt5P!aEQH8`d47W)=d?A`Fm!Qmq@XWs-t80KH``WFH#hU2Z^c9FMwqyp?MAs+N<u{AnQ9^5vON}W&iGiL6y((Qb<0~aO4s<x`-LP)~yDRr&zD=_RDvBsq1lME(5DO^bkmF0(O45&>&evG<1`n<K5_AGT?Tnnr19n879jRl=<m_dn4y@!_Iz%OZFHek3bzB$mZWF*_ww4VEwQ`%4HfE+mAe*x%euiB<)OPTMbypDw=c~O?9&&Rn3iy`L+oMpVGdY$OJYH7g6FgzwZN&A07qYMT?-BS$XBbZ&1lA(#4POYl$;H<<m;ykuPn!tDMi?T1LhBs|h21nis^<K;>5a;&SxcM#)OKoaM$qak^@nUWK+#e4`yf>#m}L(7Dd{l}o9bW3)V>rdO9E3I$`a18HZ^l?HY=;w$4#vbi*dw0x2xPxG!x`tQS?uuX+0jnf&EDcQ0^njvc#8ooTDS`NwSQAd0c4R%44n$wG-s&5ow=rB~&GLIupG^|5*T)5rXWM>@k?9#ClBF77CVb*l93@^rXa|Fsi36g(Exnr_2GXow#Qx2cvI%lh{5L>60)*}8fHt+(%hSyt|y)x0QjI@rOm!K)0x#Aym8nc2yI6X5kvB?I^Ra~ZCH5HH)8hCbQ;Sr|3qs;8U(!i0j$MiCK?3<yjpNNAZX7qXL;(`NL#msxRiU8|ng=&=;@Lu9mKJNqW7|iHKYA~arcOc4OP9l7Xk+2`GDorNB9xM-Gfvk<MbX{7Z!8oaGr#UIPR9=FDCKT<9I0p2zdI44oh-T3)v$Eo&P(g;~4&tVZM?|pzs;-<97;q~}a*zxIp}^;dl=OtXD<UEhd;kB>7dZhj0WAR+`|7N)t%o9MP{SF-Zz5E}$VZi%>!B=Ii?M`KZ5JWoyoM645k<3eZH-*<2fus>y-HTrjk|=aJ;G2%aY|T==^vs}b2IZPw}Q>8+r&Ti!#qnAFdS7#7_AKov<g$cy2oz|T`c56NghTMbOoGj>k{*fEW++kF%4uT02TlQ7{E0uKqvrBKo3Ao!eCiKh1WypgFb~eeLc3rWPrH+6YSVKMZ=rRy;brs85!--koXk(xyXn@-!9Dfj*A`o84e8mK@=oGgfOBdU+gg(SLoi;+@Ff==GrNC5MQJ>kA}b~!H3}H2Wr8gvOdDHi0?Dr<Pu1`2yH{bGn^HEG05-{rkJ#sX@nVK4oYXbln~tJF`iwH@IXUwL+&_SuL3%1%>7Yi8@NyiRRS?A!W_XG8(Ikjp6NUzkA;~-w1%LVRic%kaH<Ohr=L(Rq;pHCXTN3*k)TM~%FrR9`8-%4xo8g!CPAoVgpoGk-Dg_D(W8`3qx@tCTcJV`yCV|9y+-~<;G`2m7CW4F(Pz##bKJpUwgsn&JcPzO62^w69%*xbVPfJNQJFJxy&B$dy4h{k53_Bsy37i7l(4L_oUICiG)9kwIYT|7tdWRvh{nbjLDr1Wv{ML*!>}+;?E1xD``Bo%k%ZzTA!rGq^a_HKKrzh!ps;Y}BC&&l+dl3fkTZ1>H84usBJ2GIEWq=QQ0BlZRA$2&xUBtcX}Cd|`fx&X88Ix_McEJu(-#n0Wb5@$b5s^Hd0F8ogt550i#Hq?!VxI24=%zEr6SCgedS`(;-w3nUmiBjGk}~6l$-`m5|yFykERbjGK|F>D#P)3;P{pB?8$>rk5SfVayV>UDTKg?(8Ae~{SOg_TL=!N9)i|~9w#`kCWf$6Im9L35tP||u5?C`_z$FF?qedsQYmLbhzf0xh+~4xNKBekj!hI}dyJS6VYGP7i!@0Hv9Km&<b<&Da>_!Tqi1*-ZUx^XeO!e2OHgf1W5G{D2X!;F+)xHNh2Mm@`810;h6yhoss|C83`wt01ebLvA{y@X;V7$1D6I)ojzU^ch7WNnOkq0)gBmP<5iebl#!Y)R4a$Q?f15C~aD&_kiZl_(TsXeVQ3U0@_%{}2E0-`A9T!(##6=={Qp^w$4bwd8rM;;<1qIu|Ek^Ps=r<P{oKn=!et37Ysd7vsCfItWs7%)utr3+Tf0z-WYztnEP=tp)$mkg1CS)SAlJeG|7*FfQWUVzALuK}cO*8`X!zE{klD13)5f>9eyJj`ScxIz84Qt+EDHtX~3mhF07J>I9+{N32FrnWdl@qb?_=*c8p9{@XB;mJwBOoeQD9>}y%f%cZ5AP<-&uMgGvrT9wZ4@Kdn|0F@hF#!yk!Z|E3|}G&H9YV^MFYv%hqva+4N);WGSkqI5Dc1pGk1*DM2I%X+2{Muw<D1VVJ7b8VFZQ<YeDw;r~ZVUbSRh-6sL?*Ti$M)?XVD(9pFp&oaqn?QO_KA5l#Kaj|HKvk+9xDD(nP@4<Chiu%Y)&*@V4}=yPT&;fkfXlbHSOBM#1mL6#$z?f+;Fggh4Z_~Ew@j~IsxX>EmwA4K}GElvT6J*b3?E)IVHLxu@3NF<2DaU!c~RXSwj4HC%<MbnrR3<rTlNFs;;07C!*DHtL!5D)~D9dx_*=3AHHYu&b%mm8DQw5xsHRpYd`<N!|kpIaC&1!&G(IMF4Tlh6e?`dAE#k%jEz+E@se3L4#Eo(MMVMbJnSI;r^zvT&N@LH=h6i`=cg{OEWP@o{a<^mFD0JQEo!+q>Gy5mnKG=7IPhI9L-4aC5BDAs3>@5By`vcYpe`^Y&OQ%7kg(GF2;m=bZC+e@N+{L8&5L&uyQr_PszhCWA-!Vo1uJu|!X5unZ1=MW6u5Mnc!HS#m4umVi5{shNjNCaMRn#<pzkjlI<Hj!`K22hAp60h%|eRcoF#4ul1KXV+XIOdKCY9WF;TzQbDRM(V>SXDo1imxTKZ?@&a;ZIQQpWoSo`tsqC_Wbd;HYb!NX;bQ#WNKT5?S&q%!hlzLu<Yp&v&KwK+rvwe_sE4a4Y=r?u-E7CoJS-FN{YrD<G@4RVr|R5^?Zn7FD6Z=^_5#k7$-uHRv~tPZ1n`w-E$wV`@BY=bTS1!|K*(@`nYP9c9k4E-${6~OMlI`_`)|}0-L5;M+|alEzG)Hs2SPx%AM1v2>ZqY$tfyRAY2LdsK2(`ReOC17;3rrA5uoeA&Fz@ZW0NC0+y94GM{0>^@_?SlELP=hmR?0^9-EXsS(7me#Z+D{tYpAbxvMl?Q7a%_lqRS^nYd*#(@hwDMZRS$hE_LSpi8ek1^?*!W?2uOusPASG_PdJO_yGuq4B5+8zO2WOL%rv=w97+uh5IIoG5%;RKSx#;WP9zHp+XQ$|exQ(Fx7L4&pJu)UI$zMYV?+qiMyT#F~o9T(moPMOm)adGVF&$eT9Pie4+R{B&|jZ*6|Zdh)w-$PU)Y%v&;53U5`hj@DzHsJJDRH|<F49Z<$X+udCYd((5+w(0BbI0~~)%SO||P$JfJ*(Qw$R3aoPaAC)ABtZhgIwrj(2~dD!RU-03%lvyrnm;H1amVUR&fG+WtyUAZhFuz%A-Q2CORJGrq%uH!rv^M(#6KOCS$iMY!AM`o;bHLmg|tk@&SJuXHJ3b&Oj`HkvL!KAQe?8~SGQL`bWqdMJN009mm$}J^k2aG?XfRcx6G+8_}(S;WF~vjQSicJOaOU-0Lo=f4y~W{Q7xDBxh#kxv$~Rm+pJL5^J~j%$rm!2siHMi47e=aMMqkJVl}wkMj>#q*QK?wjH9`RmyW$u**T+LB91%;VEGiNYg%^>004Qgh4Ln`JWp%R&5h09RZ>Y>C90YARocrqj6?GgG)=HD?e`DOZEXQ&a}s}sP(;nOO5>Bf&Y17Zd*$D6!VzvIIMGv19Yi9hy|^a6*hF69QxvX&6}=O^bF)eU7<wRlL*-dIiEpu2N${h2`nl2Q;qnGb%9u;Hmo9f1W}OCwtHgqXtb9n!AAYsF6>o*x!wf=H^Z-tPA#!b1oJ}pOv#)2mpGDfPE9c5l1^~XW<1K;5mizeHydN$K3cPhn>Oo~Q@#snrY(IG!$c$zM#_Vk959WH@NOGA`5{C+}?B^qgR58ZW?Np)Z9#1N;&FlubPe=(22;L7U@3z-RJ&`WAaW9y^9h*Jw+(!_1{~@<F^5A|g7RLk!_Al_f?5Z%Tw7pEFfp-L{f+Y5Xs8%TWLQU7Do}3|157q@YuCHx_&i^xS2Gw^SBRjx*;!-jdu&pU&_`h>Nkq<{3lET~c<31xP#63(Fvtg8F<rl%K`d3mwv3zQfmJ#)iKTq)<9PKVrTI%o7(|j<Cs1>lypYqczyVbgS0Cw_1(<iW@_s0l8_bRhKb93$n`lH9@ac%kDrU<EJ$s)&5?D;q_s}oUhPHgS>p_{%?jtOvHA3=CBfrqrQ9;MPmZd9g0!jZac`1!F{Z~b{vO8(`su5CSy*w3sfYYl!t=6Aeb=xy=$8@IT03uHdQnR>(DpZ)#IBL<yH3)JgXD0evj9s9D8rBS}NcU5EmhJ(S~#mdW-o^1Bq;M0w}m6tH*rwP9E*)VImMTfB|B6Uxw1IpjgqwU#zNbyadp_tS3`(qbJ|6P5IRPqBeBp?G)5J-|Kx^`(orYxtts{uOd^5>;OGcQzYXYvY_aM*%%WUYclCfBFh4E1y!exUGV{aJ#4Hnv>u%pO0=HI1fen5j%)m&%|%mgiIdUj<fqPn&~}{~ftl9{RzO{>@;AEciv;2+cB4ZfwiCzy4QopN4pj<1}ws8C&?i@$b5kS^dbGz{<7LluwaGx=A>HR^(vlX8%6DMUy;vo3$dx{jWL*&P%;X;#y(0A9NGgq=;{lBBy@@p;R=O!GPuZy6^*NeNgLuxC`jF20R;}Z1~u1mPTbQAV;Qj5lW_Hg+(pAWt9KF>cUn0NPP;d_P2t_^+~`?&@+r%f%THf85(cZkH2Pzha&Gs2g9%lb6ZEqF5aT3HWCGo|M;+)$2z=fYFhx4mn=&CJ2iaeN`Iyq{Qc!m+FB+wa1f;>ZyW$LTF<x)ty4cu%zSamU~8{bD_mC*H@Ck<LL)5;nPrq`s(|F&l8KJ~x(;#zRbqfzU`FBN>L4o0Dtg%e6>NCJ)gx;`q%N&SRT`0DCSES_D%w{EA7J8YmTfqEF%8`sI)5{O4C{cz>9SYk9U!f`rK~8VffTb?_m&E&d|fEr_0KN2vyeE_rg{hEXOmYu5EW-&`uQC?D*j7G>cKSbF8HBcLVplGm;Avs0*1iJEc!g@>}zy-Sv|yh!k`HfDU(c_@uOtJ2N2QD@-SdxmT$F^sB0-YOR1hyeBK_Xb}kfw##l`*SYe>nYX;SL?OF8Tq{?bfv(ZW0zJ;NnitYybp$o+2DR*?d*brXaj=O}tgSiiRd0EE88dYBtF@O0tXWpr&(x2p1O)~n>yK|ZJ#T|Y+uz*x%_%>!#0?WQc;h%1@LBJur!SmDB*pw}2?W+La=;SQ=N`x?mf~f;VwTMLI$QcW8TGzrpaFRFG>TBTw4q)r`#^wc)rmp}(-a8=i-IoFE03WRo84=dy-o4RY9x}y0;B&SR0OZH(F7Z+(7DvXpkz+jQ|4g0L!uE#HN$KL+#>{NTTLjBpYt)M%U7fG}qE0TUEi)a-*}}$HmmgaJE<o=d-_{csV`mH?+_F`B`<#ngZI&~y?x`#Cwji>=)bh`ya^jQet5)~T{ohUHFcFfTL8Sorumx&UYJMKAYi3+OMh7U0E^KrzY5&S{olkbGN)lWV_BUl2f$$xcE0+7oTl`eQ(`)?fG!iDb*vSj>t}WF_P$+rCrFUY{qafoc^l5Z8I>JAorK%X_`jP>S=}{c(3}=bRoH#xHU^hUll*xebQi^N6cEnUgO(Zj$hYNzp<;YxNoewM(SV{SybYy8QC4n;|y0Q`7=R-zr#>{hQoy(vOAwg_D7xN2eBA#3uQrstyFM|++>d|5@j>ebr>ig5LA4fjlMvpZ*t>saGFjYMGV_<6CY_AgLAv6HMyx$YTe5#0MQMy!-x#H8cmeX=5j;QRbYKCm%okq>11C21WwrT@hK<1{u<2jG=J%SVQ|CfW)RL*me-w)=MrU#@3{e`aKa#&4|Oy9+`IEXzWbI*aaktjH0Sa}3%F^YUKS}Z=^ZK7BgPzQ_YGaq1XoXiCMdghr2bTNZDM_9Ga+XKV)Lw|=e`DzrLWO{%m2q*x4zVC#QR+zcISK}c5hTrCAGoAB4C%V{RnFmj`-j@xQ4C-$|5C;Na7DQ8O*1#0=K!8jn&0?Cf2KxsPj4g|~%>CDls?{gRN#{=ZyLI|7)L3#Bxy0i{GDPZIUjt7NlF{{yUuGXgCz}9aLd~7F|Gv`u(i2_6J};6ertRQCLa1-;$J%r{3K<U|KXI`qk4L<s8F*Kn#pM0PXrTW8VgBtYDa{nQ(pOJjgzpSGn=4-q-<fX9GupJVm#}HGBa0Lv%ZS8}DX1x*Arjw}YdE2Q-=*DuE#)KnL6_@<+vE4hF&DIMFPtA1MRH8b)lHM*N;fuBYh$haWZGb;XtGhNJ56z;Z&gkFz?r;tO2v@(Rs-ipo+4FWq_H)U(<B3n^UY6CxEy33oVrwzT?K^rCLaSG0*DcE!bMQ5%Iu*}Xl>q%5o%)A_iqR1U9YTsOdScPjRbMYCSRNvh~02$5r>a;hkm_#R)@<jSCrf|e~^e@4Y~)bn|=7kDs+QFt87x*EyMS%8O5vm6w@%TdEEJ$8qeav+>e)ORMA%DFy|9mS&e7#=Mokn6Ifm<N$YoyF`MW8&AEI|3(UzGY0-d$;|h;57_<tVI-e|I^Yrp`&ROX|h-Q!}{D~RW5Cz!Q%A#h)Mp;{=xmB{QVsusb0y;rPUbt2HkU(;@=q>5%`@@ihA_3zFL6ug}MJFV79h&ay6kPcm7fqw<Baygt@y73nP%vi<@0x61zaev<Rb>hwVQb6HaxFKjPc_D$8~677l=ayK!=d4A?2reRwN?rUQDUw_t~}6ShDHv<DL_%U*sZ0e38`iHa(S>Ef@j+28#-SY#t*)#4P<SohxgRZIS{!YLPGz?74gx}6>SIWhqN^n8j}?wftXta!<aF;0>qQrY27EyQz;$gh~TMu63Sjw8M<{d{)35W`iDMEX-aS(<=E2N7$wj8dKmpuq`F|!-vF@0USHxd%TU_PNzFF3O39&{uEvg7(&n@xCG;8gygr*QXYVubWdlt*q^;Ml+CO$d3bC`cYhytAlTTMZ`btHQexi?EAl7<U`<DD56&uj8!b@jUzjB&$X1$a86z`Kk=PNpM1}CzG#MFKv6V8H%T}pw<tip4JTFlOquex<peG1YE{y&JSnq9}U{BPc&oRaD+ly6D-0MG>*7CT<wy1Hls*4QMyO1VnSH`xl7wyoA7NNY5sH*?%xsA6}qYp>qAZ}2&kI6E5xVnILw?+8HwzyQ>!c3zAVdet<*qAhG*(75;+NzVlOtO^6)TK-PA?sg}k0*VcJZOaW%d1)X3Q<YyUg|v|LK1-$w!x2Rg6T1qjcfKli34;4Z$tzqgw!>c-l4h$4tfi^$x?l?1kYd7^R7?JvED|Umgn{4gJk&|d-WNf^Os&*f1}TJ~+e&^C;Q)htgj?g7-1Gq)rfSxW0Tl<RKh`M+t!`6%Z7C4xy_SSc<qxQ;6FSZ+eU&Aobcm&R7P^D~_?i;tF)<t}>FM2*lu^vSnkF1zWQjtwo$Hx=DKnAlJqyzfsEyd7z2;5%u9Osat&gw%pg$nMZrHJlW<2u#g|b&iZ2|~49ju9i(Ygg8TDN!QoFRE;0CazgSiS?P;4o@C(Wfy|?3r@Y*7yJ00&)32N3}1;VNA>7q`c#IBSk{Fp4(XG@g7kB)7w0B$=`QOj=G;R<sBoZ%<u7(i`1dMj`yH+ty_bOXkRh_)Ye}l!s!kLexeUsUHT^qtN?1p3R)9AIg(B5a3VDP=#x#8cLo}N&8|rZqYI(U$j<Vd$SUFU5ifDLV-{7$R22N|LeWEGf0LynaTn$iD=~^R!XRY#w5%lz_<LNDv$Fc2R^bB|RaI=ff6P#mkf3_Oy8c|X((ei>urJ7@I!>eVe=?-^`5V=(xt*dR|MI6Gpz3h+E>;-$J#eZcm~bLPCK)yBQ}{l-qP7GuMvfb=;)mw11z&n6p*yi&k?%iUcLY>jkCD2owghI`dbtUYOTd3SA!v+IVzC1#yazxs%76e%D_)b+S38+gNsP16xi&Qf%%Y>;fknLn1bG7rJ6Sh2;E0Ud@HE2=Gh*D2oH1&^^T{DUQ38Tzq&|%ETskGDPPooU*_(Ds8JSH<MEeO5m|;eq7;u^cJ_9rZPQrvL(M98mf>jeuqd}2}#N)t3bygM#&=O2_K$%dLOr*eF_pC%8`f(1TP|yb^5fxf-v55x-R5+$qguq8cEkO(V8>1-h7)EDjsGo-HQYk^gyk-N&D0o9L(STw?Gg@rSjbaeiUMos-o0vS*f+QQA<mQ#Jn|Gt=YG98b$pmI1K{sU-Q(kPWo$PfQ_ZKc`^SVsAO;tOt35^5tz4(YAy#l{b!zOS@b=ecOt3Oo}7mv0N=)feJQnt&a?4w#hZ&Z7Gk+}yS^YC|)L1MTj^)WBXZRB&pGYAOCbL(DvU039oN9Det>*7k%0D29AeB@;%OsoB5h;LznigYvkUKl`2JtNS~^zgW@hT(}CdC_%4*f<Vdv*dT_uy-Z9|N3Qw`&JsDpg}1nnDcFT%pBLfb-?t+l_U!Pj@{TJM{csZ!`0WvQREFe|GEJpZ-ek$$8zyuZ1s*9GwVu_Ljneh22udXlt@%H7a9aCl!07WRMJIbs)e!(3n*IlX23w27Z=sEm=~>i&AO8Vssj#?D9r&34p?O#4F;7&IZuZd4s_Nt(ZEPdjzvVI5)xub(sVV7h2oe{D%8e=Vo6Nuf-Duw!%+^4j)-o|kV?18EMQhdqY^q>0*x{uEP;u0B_JgLaX1{#Okk=4XJTGmR^l{{r_(AE35f<wVgw#c2Qz}HFh=oUCZ3K?Jf2Qx1QX58#f8VhqN8);(M?A;BbWmdCSs|i5r-MEJ|0hnVircP>yiezrsv|q!eTC1st=}*nkdV4K}<PRJ8D(SU>#t3AyBvwTqq>H)n!2o6cf^{fB-==GGv55E0;NWsE{5o?l}c!!BSL2i6{>im@F`7#F;1uViHKmgaDwJU=jxdNRdiYEhZQYOPiO|jkZW@2kqWU3EMGT%Cqmw7vW2G%0xQ1Pp<nH<Gc6&&OI6XJ)BTtbkI2$*>$tq3FY-VZ(N3uop;i}zyR%lKANF`^uR>6W}u=41NCheE+|c8F`<wMkpdUhQU~UQoz#MM>5#0*gO`yawBm!oi16Qs_l7GQQL!L;8R3H*S2_nF1bC2OLBxZJiufE~PQrW;F;VfcL@UCsY_nIi5_vHb6cjMFZnG2Md0+N=@SwpoXqb?A5b>ZI3N+NUB?DUd09FZ=$w+<KSbUyzkNa}BfA{0d=pWnl|MR|%@gH-HQ6uD)4>~`uLuU5|CCeD-*WJ8&eSLeCJw!BXg~;4|8+W6irs0Dd!-W)Vc^^XA?aw#<rEm8xOSk@BpD$yeI{44Zk6U{4Tj#j_SwCAT;gkC>HuQavo8R?w-wj{2@}sjHc`w4>VcaO8Y~EhD|EsJE;nF#7+NzC-`baf>=2>?JyIOA-rGpqUX<k56rAkPH3%CE<W}iwWG*p;V2C=0!B#rYYlT<{w@A<d;*~@l-XlPB+%)Z}|-9NvE(wiT9+uf>`GCuEbcl5X&rMvrg%OY&~yr%+8KH2f(e_=QMxRGB+g|PFYt7L(55_R7GdgsHoky*zVW7H>|Q>U_FgDz(0`6rg#7(d7H|2b!8_?`pHQ^0h*`n_Hln@;6WNz=@d!*^En!Nx?%_;F$G5DicAx=YvZY~$;7Ik~b9k9HKmz@xn*a?g&BvX^nY)7KVOZiM}5cyyifbR7+k_grVyd!!`R@Adh5RJx~tnV5V{cbD16W)o{Oi?3A@^zoSbQ4W!bhg<NdhtA0)3}hp<BuVYSWP<2s9$*^jE^QO~%*j9+`}Bl5ES)2n4g{@STJh`l!FhykquWgztR3euW2A=2nZ<vRp@iJl<uC6;g9BS;>CwUV-j0$nlt~EVYaSCu)Bw>C4G-<$932`Yo{KNvz6bc=9xm)DY)rg8+a|8WDs$#$@Y!81bQv2$e0-0ul0&*LY}mie{lGFt$f3`VAEX-inR%oaqw?T$+i{nfblfU+Y+@a;OpM6x+h%&hm56|V*xz0WW%P&cevVk_3*lr%A#^MqjTn=BSP7=P#(vvU+?Ip$|Lc#B`Jthq5Hx|L5OXR`$YM~p{hN+l7<vb`b=69g#}jwtf+$f($LGM*je0d(drJD?aq_kx5|mw5L<EeC04h~9m>`@66%8T`3q$6bB@K|Jy5LM@Q7FUG(<Yjvk0l<u`7cZ+Ho2u5x=h$0Vq0cq2wIKYI(mcb{i=MhrQD^eZj(Vm0Zr*LBGGL@UxA3koZHC|5;8+VrjQAuz#?RDHqdleHH@^eDuuXgq&X`b8jy>cmLs4+%aB|pL6Lt`*o>K>8tTHr;-earMWeDz)ldcj+OV#_(tT@l+}#mJxg?PLs00Qvl^hZXfVKTGXIz(JmSQGXDTZ*Mk^Zn)uYkeKjy~z6iUet6ZB$x`io9CAtsn@$ZTK--1e7~3Pt@~7!QGZq2lg&>1dd>Y5wH%$oU=iFR)V$+=Q*W^>p~$(D5Sa33e@EBQj?Z(AY($G&7?>`;gA4>js*cy(Y%({CatNovBanCs_B}z^@6I3Q5$CPT-QcBlU%>9$Bpgkzl0fkQr~S-oJcv4!(r_ILY;D;iZu=gT8hPIkd1+1qx5096uuPicuuHep6bmC{>=*2`f%Aqh;Yu#oSAKBDm4yXZg28!5PY&=594bS#il4p)1_i!I#J#jgH@i(#bscYL{%2E21A-mBcd8jD4HA)qoT5pN)y7~cBKF{F?SvFatI|V@_Csm7b{RK17a;h%D_0#U@&DEFxFEwMJibs(!F^jyQP@2qqOpdO<YOSdo6i0Who6n!!$cH2JBqOM3AsLY8OJ~K~*JaYu1%?xj=AW$j|Kjt;$drin4f2OG7gmO-Kg>3#QU<)PhAcnMPT}wA*5HLesFbOYc`L?=!Dsz4AFeN4b*?|24*LZwFm7N8boxlpYmE*xHw2Gi3byRLYjC@ozyil*w-w`_j;qcH9rL!}4y#zmzZTcenVh((Qh^F~0ZEndR?$$Fe_iKZhUr`Tf0wPqtl-M?a#n_x%8!y0gdE?;c@{kiS<x*p4H2?2Z4}a~#=5A3uiv5ronmRMv3YRvXodZ>c<gaUZ&b{4+w|&c@0pzoUE)9o#|bj@REiX7A!#cL~KP8+!)Qy$of`rMBBtq2#w|;qqe@iF(w7J<(_=OQ|a>LxvI(5dWaNm)yVoyj}lu&}#;{IU-?nPQrDKx-1ooaeVx;BmDoCy-_+#_kM;D!tLLeEPMNXY}pb@Zf3bL_1lg69P^hBeWl08%+1fN?m=Nl=jr34-#@~C=-7Gv@pA=?M76u=+wrci!t1Lm!+p_b0xz2__O(@TflxIQQ<3l9I&N<n_G?u?H^~<WnRs2u1Qjq)Vcdj(T>rMYYscOj+mU%U#;cMW5p9EQCf!Ud-%ksb?83iMuw|ZLoT$pJDn&V+su^OzOcYNQrCVvm4W!9)nKVfhrAS(vY)p=}jfk;HVs4{jux5mcH5Ef~lY=IQQJki2%nb@#X4%~~H?!JYKC2Q4`ltqSF5=9HvdTD|WdN}@92^=;hjY77v8XkjrCX^$9RzFysBFbqb1Uj9I@eNXMW0=ZMRzqi-Na4iMsC3;a&tn{kTxb~X&can^noP$QOW1wQb{0LGvuSvXKGB!++a*801KKh+2i+CZhXtwr3Ok*XU!&sY+MZiJg(TB(5yKrlNLdvdHfu<%CWDeonwffeIGMpux%r3t=mU^A<Tq)Xgj!(-#wns5kiiBHxVlefKeKZf~J9iG!rC31A<)SASVC8PkjB*xv%oZ?vFC|<JhxZjD6PqI`gZlgcc)vPWqN$?tbmA4<LY;M6!uAkw&9=kBHLh&N=!05|!xq8X~$I*g@iw9eQ+0#Op(JP{Jc4VQ(oUF~)C60__@euc03}<1*3laeae)ur@A{T9`G#xLlJp22ArI0>P>nX&RP_j0hE+t3r^GG8>G@Mx)c9aluqB1)I$$zJvS-AKtzPhxgFF?%-a0upQ#Tef;Tu{^EB-L&Jkcv_Bc+Lqv!u9WtQJg+VU`vC9V13_Y+EWKD}%Dh?2c*ry^vrH!Sc6bpmFI6y!oL`14I7s}KzNhDFtP>ctxvd~$mK>MKMBLap=7>L+Xs!+o?z#z>G*AxUr>;OS1kcpxgVy30pQ1&q}cYY7$b~lR2cZ|qwfi**Ldqa#eLS}SBx|pG!k66<xc)WTirOM1wld;4=X&{0yBnfjb2~6UpC{vmkm8W4?YGF-8O;$;goK{7tc%CQX$}=f**FaS-SXhirup0Vuq-rZLFc|`v<VKA=hE{lTe_nAe?&(8;DGq}Y1P;ZS8ku0LMZqxDskHYocJ;7^?R#Xa-jS)jr;fX9*5p4~5GI#Tup339n8dbXk%KuC=i5rs|48)#LAp$?$GLcMax@u=!IY^}pi&@2MM6Yo<&vhzRaq!aRiQM$UzBsrE;qKxEw)<EgF489p?IpM<)J9bjjZRw18v8m16kB|bcE7CCKwnP5<86TZR2kLk@Y?K9Kz@x7$F-58EntBepheYjhQ#z?tqj@IwaLJbQp<{5#S|cCPL<-fPMr9BB!dTw00`SngIX+0OLRa93B%1L;`t09*1!}`D9`W(n(Gv)HpR5mLf`sW2`~O03ri2KoAHL1OVmkzcRm7;;hmVMNB6q-|5+|ro8~5Y_BN@-x9LFL2d2^TpFeK5kP&0i~?_r<}4RA8(191^C<hN8{Z#bW^evN7mtieE*R4A!evvs5C{Yk;8*NFYS(Zl&yK7K`}Dv{?;p*E4=Jexdu(SCxv<_Fsf*;JTY3|KrgHB(E;5UYvWx&Vbl#0<1dK~Q&M}-&Dqd4xVqc`dbA%F`iTueOh*L~qOl0f=d(6X#C%1sbis4p}X0S^Z2V%UmwXIKZmC`c_Y7M0r2L%c^bTn2{`H<5itT78WP8@;dI6J`8Qg;l%TsXq!3yyvqne6(d@eG!bq(>DjHsq*aX>XEQnemIcyw`<r++CLy3avKBANG)eg>WY%F|aJpmFq3WCYayDJYaW8qJv^AJgnEsdT%G5_$WkKxdJewnC~a5tV0F%T54HnI%KqxjPu(Z&Gbr08|*J2!y<K%`=b{BL%ybda?pE{Y=AWBD|<Ku9xw%x-DArHA(!k>w$*KOKtyqIMJHu4JRY{fDP*b{g7)OyR9~lla>c5d9f8gM%cIW6M5Q|akLcIQWP*Qu<9NkXGpo26;o`q^)=dDa!<G6>3KCimxD+ip=7P*FeO-1SV4CBz)Gy}^qL=c^4Fxc4&td>CQYDTX5w7Rb{e0bZrGueQW(p-Fom(_Upuk;7Tn(ragcLPvg%0%9usF@-1d;~MEBeZ~28HgB!DMNzAIddyFTFPr&)o{x)QXPUtAr%XZV$J8-9|EfXI@Zl#r`Lk94Og7RV6EE{JQjOJChv%M+MA>vM8OP2SU69^{V4KwED0hx6C4GNx63%JO(}vbDO(<d`PeeRtB{S_+5>QtdYP=Jx(&N^QJ27F-!8y>xhjvtqndRdeYve<%WPxPuO;SZ^4Ud%<^8YtclTLvNQ+(DYHOWA-gDQB%6UTAe&`auJE0z0$40%J}tT`OeKn*Ni|Vu@{W5MopV<d(1t`N*JMxv>by)?+jJgR1RfT;Ik4FzlPHhnn}Qke<tj0$ay19sX;J?>k3B61NSAq@kKXZsh8&@_TCn772r2iXK2~y3`7<i`ykpHVxT2(>%$;Ndok&WUIuL9sL0NM^R8*j|JQY12alN>ZpO)N3um|m~&K4_GLj~Zw7<2V-4nWFl>Znw#!uDby7dHQT<n2-}GT{#xE3`R3r7zxr8qJsK$H-tb^&JNV3?9|`j~780MDU9BWh>FqG8xgI(k#WL65MBo9yOHsK24=IVXrp-0B^H-N$BiVXuFODU#>hAu@v)iE5_90*VflQ8L};2?a|A*J&0(TT1k5;nT)fSB%OFI#sQQT8Y^!bDK)opdP-Nn6dL@A?4^9$>b*y7k1{$6#C{Gz1bG9v!ES`k>CR@rV)X8j%iDWIq&dEhhG$b?_IpCOOoMcvWcl_KVBA1MZ0ai2PX6*T1{Gg<(=G3o`6gs@_7t})JL5KGx_J{DYV*Y)<zC<^ea1UFi`ILZ%>xxry$zYrpp!H87vwdc`%$!6+M0lQz~yttUV@{%ts6$<U{d#VpBpeOaqo?wMG~3B9$i<+E5Lj0eBy{}WPW6EO?QQznn#rNJEV021s9PXjMeGeAnYA;jqs+H&8ijGGVF3JPNxp&ko!&_QyquXEkF=ye{OL%3#WuAjZlte?m_@2!#h#w5lYDp%W20rE+UN@gk2BC9qT24Cc-RFWo^l*1K)N0DYZhUTXa^-^1-Ht$7F|MLx6Xj?5xQoy3jlzFKYnyVkYpAH9Jc~PB{!3YLDY*RN40xW+l2LHc+aU#Yh?~jX<6(ziMW4)pk5eXhsQRQMO=|fCJBompFQU<w(6EN9_ZUZeYZU$loy+`s7;92Q_1bx8_$$&x8xaa2uz^4(7Z(5Bbv9Qj4!T3JD#;Mspj}E4-edY@+TX>d={6s|;gWjkA#kKPI~Q-xs+b2CVNV*p0DguFzCi>IIK()F<Tag%lf+Nki@a7)XBl6GV}R9;u;W+prrQ6D}0Sr&INl4RZ3l=ZiwA<_5Ef=c1ynnnkc+Zep#-xmSy^Lcr{}uGJhXFB_k3%{APJp?y&d(Gv0<w-n(>C6=og$)cg$BP}XXA@nAo;}cxp5_dsT6UCeLiGXS=uFE!ypq~wE#sDx})4Z8ywL}+gZ1DT#CE7_~4M9Qi%0P@gOJ82GO$PvXwwavAvu&Dbjb`=vx0WaQ4gV!Bv*#|Cg9Ux7q<Onx46Rk)KyrtuT<0I9iN2m_k2A%uloT^_XtjxOeVaGA^Jb+O3BSBCfdep9%A{DbE9|_NG*=NX>5o}Dq-x~7$IgQWaAX8V_-?m0T5r^?kThfxb6}|*m<)uM(%q&UEY{p@{>-mOPe(5OGv4(ib+C8bwwkbXzR3o~6veZ4cH1!3X@ua1nnCOUy{hV{I9m01kE&KU)m}}THQBskj$?FH%llyK&qlS<ouH4l0H<3$bv&cD=pd9Oz}yjt2%oQ0pQ(lra_Ku~m4<8i?8#}yfj`JB=iB6StK8Mn6G%9mt06JQCD6a8BduE7zCu!xR|;_CCW{A1<wG?iYy9|9$6;kxMKOJ>q$vB1?o$THm7oZAV<RlBqt}F*^>xu#lYA<_U{^`9xn>T6Hf2NUr!Fz0?l{=#7BqA*NA&ZUvt-Jg9%9DEmM=CLXr;NxZ~%Q!$TzspJESfYXd%t{VRwQ5c~YsA^@|6W{0Vz?XKV>`nhBj<xGfgY4aW&S3%}65@Nl~nv-5@Wx-4OeZAA6n^%|K$E5lxV&!X@t|HPc?>#p>_wP^Q3P_&BaMM>9rwDO?sfZ{%Qmc86aEv}hmJPTO?J=QGIn8YT8;%%v(PG37sCTqc8o3%zaLCy6q*Ek=ta<jE=WY7DWduU~Ad05IPYU8eygPOM17!ehm%6@1~gD%1$*dkmqT4BJM7Fg)q>X|pDb6ADmDs?B;O$x<JI$h2N66i=#=to?2Ho!Q~(HA@87Q*EzgW^uD_{C?}G`IA6()@_#F`0O}up@JAp!uta1c^p(79bDq;L?AH*wqp|<{@@`k+fr>)_K`M_LYJNH4V`^T^1`kdGcu$EVWu;X%Lpb52|<eJTx3w{p{1!#zOZ4XkR(Yz!GtNy6vIFG8gFx(;$#eZ-q4`<Q>gvDh_R=Avir;&KUDAR2c#WgyA}{qHS9!o<a4vRn+HdrwJWM7)=y*$u-2B<!N__B*`-b#$b7v+`)8TtQe{Ksmp_y-8-k)G*%ska%bqB&wSjaCnjK_+6(R03x}%m><Jd#kp$Ed7A;BXK^qVhge2UjO*3#w)Pa88v(#HUS(Vd>PhDL`lO}gbUj}S^-R6uB6K~;Yrf+#bo+t}N5KdSJ7Lec@f%8^f8HQAITZF`N-($o}HG;LcK)L0iU#eatY-Ca1%AzM|+xE`KwR29cy4O7kM&%EbK%)NTISSnG29)yh+~4d^Gq3D=>GEJZhl+-dfjp{vjdNHbn^n5?fy3!FLg`!NmuO+drH<UUv9z0!BK9u33|&cz&k5Y}y-+Rk=TH{w_>AwlAnw!SL|imqOofA6=q}qokBS92&ZkCcgcRKaL@_)hb#t`Ub{X{h`aN-e!#Ix&;7NQUpi>`G`n(CzqH=B{m8ra(HLR8rsI8Mw?hEG6Xk?(o7f_0{qT=-m)$B5ej5v_U^$TL%gfty<OL}Ih9$j6^b?$xj#*vn?uVhX(z$y%QcPGW`r=X(dthfQ#V#WHAxzBTU49sMzHDaNBj_RQ+b-Zm`otl~REFx-CIvQR#NUn}a@;#32%vHpO;TT1zf~GL!szkeStX@q%)ez}3MVH#5g~ZGwM?sz-4N&?J#2YnhP}Ob<vc5#AZlM1{5FS|-k~+U#_`&Xzj3GN{N;=(8LglZQU6yA|>}bXS1?TG?5F0|+c;K;#c6+OA;Ha~l8BETK{Kev7HZuk;8M0owSQ{eT^ry>r)NeqnIX2F>Nh4)rPKdA3D_yG?T%N#mVaOe$G$Hs1w3DHiqWeoiq+g{i%uyHxrNJG*`@`z<2J>$g-MYBvwq4KP9D>CAp_emTem<gtf$9{naGvH@wJB27z`68?T3<T2iT%*t9-uDhY<I9&%g5!zBfXS;F!H?~Ie#uHvpQgNKNS9Xk3T~bcPemVWEMsJ=7ro&bKE<kdV}GkjO8UL$APY&$@lW(d$N0^I*1V=p0oH*gc0oY%CMWTRS9tBk`reFJuX*vUJ`%4L5tPTXyzp@3FS7pG$m+NyGx@l`+<|~v#eX@dHiB_2|)fwd)1`|ZmHLc$TVZ?Y?dl#*o?|FpI$*aEvOP`{oXn(Jx7Pu)8&g%nqrucb$f18EBKK3s~N>Yll=6vK`R#0nQbc@!s@O<+_X^owUl8@9KD#~CNgkxhmP=~?|8;k#4W8}>0Z2sAKfyHYl6JKf47*2Ji>?-x8(+bO%El56zVRdveilcHl-P!Xp&U_<nvHX!SyY1wiMUOCehal<9OHbzGOsRDZ#_V)GX#{uGXLvQdRcFA&t@&N8HsvW;rGJWfFU6{3JW>dwW*BTT1kjPlN}OHiR#FANz`kW&>>43#U|EGUzx^dxBKbjA(N36hw}vR7MA81rCv!a2X>rFIh@W*A#-pJt*hu$}CdBi(lDnNB4BR_kXF9@jyOHGZ-OMvFn6F&6)(jqR1!dWpnT_iK9${<SrAv{ZP<52q7M?CvZowuYiF|27Pt)d@|-4gvSWYRY?M?TbwA1W>E}9&?i2zR*{siKgkJPVjMMVgNnsBZMiK|>)zAAHE>rs0FH5EjR60RfYxo{V+4Bs=FN=Ll?jH(hpiE^wA%%^QzQl^I{_e_mnO>kbjtHW6d5@c?ODcyskPjEfmydHa{r6kO=$H5I3Ur>uA8vcs@2B^<m?{_A9kSzP>|{WohU2F8a@UrCh#eMS}pR5)56IZJb{=<Hl=}VoPyGhsfyf)eP4y`ESJrK4~P(P8JgQY)=J(Q_IjE^VT)AQ>IPPqf+@5Zn{xZXDF2IHzqd^a9<%4#2L<z@GZ`@>-L{0XHD^7UN&(;0$V#??k&)S!9ZC@+Lc;=&7S}nGaugVWtI38V^BSy9sad=g*hrEqpOxr<v*HrVM+td0=0;|c0fLeq@!<u4r{&>6MUsO+08^crw<R8-=qNhz=7gkgGTp_QUPO9kLNjeai3LEUmiC6N+W3`I;dvwkZkv)fzJCeXMKN3we^4i2ni9y=HC1upl-SU@j*{5>0ji+o^eb%o^Xw-DzE({*Tr#|QmYyOn%BAK}Rl~eei`vIKYNN;v9j~`Gu&2L5RyIrz_afIK?h&&vsHP<hJW;-WxK%AyJhP|%9CXn#aej(CL>`M^L_^1nS?cpfbYh3Uu<jrUNu_XwrPA3J?sApizIEi(p%gBxfs}#c6U2#BU%34WuWOPr!Gz;3f7td4^wsm@qn__;#AVAYks_pajP-tvrv>TDvyFjoP>z4J-CPlh5{Y90cB&uX(g|%j9Uc3sK`i0lV&ZK`jIa6<C_vV6DpVOoyU}HE%6#eKJ29};IJOL;ZR!}B*)Qy)!gQ#TNpz;1hRLoxy@+M&#w?fEi-M|Yl-NcLluLkLspq9W`Ls_;7<!LX>AftL5eNsSqV9;&VWRm9AT@>b>Q~ndX9+rb+|R}NkO0WwQ<jbnhjzXHQ2KJ4L|O`}fDBsIZG{1t4|^V7yqk4UfI=v~BzQuVv+xaR+_&Ly@VOjPmd!%Bw)WhyA}RSQJ8hZ}2n+=0ZVhR5m}AZ)NX>Nq)^bJE?54Gz;aiKY3_r`ow=A&%RVh3(74<Qrh)kiB!Nz>}_fpVZ>BLoN!Z@>?t6@F2yeSeJB&jGznMmw^fft&;6{u8bXvk6z7@`vdrOCf&0K*aUr|>R0y1kH{%z%od)FolC6WTMk`M`?$hx+0Tl@LcD%`zj@zZ;98@DyZnJ7alQYCgIslI@_9v^Bv}c7iAz+R8lnivW}jbjmW;s>&%?Gf3V&#GLS7z7isozRXt?64WCJL{XOQTMs<r$Y?x+a%gN-G-6D<^FlM!PA$5xj*}=XuZbJc^@af0@k4{9_&m(><vB7^LV_5MPjTvm_!#>F^_p>V;bVwh^d%ABRvVE1?}A!RZBhJ1RZdk5ic`ZF?8_-3&YUtCD#OoHFZWGxIEGY@Ayn0<j420UXvCv2SNBYiI%UL<3QFXN=IG}QRWp?vmr@|q&%mkfFB8EO>C;cBY++;pr!O>ecbzvR&NnWQ>|1+eV-K)B6oTAJ($NW3MG|R>!1lm=#?<05NvtIrpCGrx+%u-K*%~~OECc39p5Tfnh|6%7aU+(A5E+Y5EG4pzTrzK&vkPOtbcI4~A}9KI+Tu}48iw^NSeMQ}B1Wx2_8Yz0*s{ir9uaCYs@b?fgGRu-<|QcA$ewC3FSE^|*_<wtB`GB9*oEnxaXzwK02P1E(OR+I67?C$xda4A^J^53!#iWW_c?rTVz=5`o<~Xld{Xf(qn_U+-OTvEf!K+Bm)3SJG+r%JhL>thze&$~-S6BPexOjBZOA{MvA5b=LLhm#4(?qVy%T_LXic|N(ygSZ6c#HO)^=w+;Os$xJ3`<VC_lBK@cGpII`(g62!l=V-(5mmjUczA;%l>QvZN0L2ve*P+p-DneA;&??>nz1zn0H_ecn5MlMPz$Z>Ii2pdlni53f1<x;5SX@T=`~dL%f}L_cU)s=otjviPS;)9A@JJFd=B09|FCD|BIGN25fUTGNFxCOE~8wpqCA(b2n^%TTeewkZFe#EXh3l>erJt9Zjk=Mg4=%YKaGT}8|f<BFYC(dxfDEigaIp}37KUB)?oU;h$_{>soc{jvma19bcdD}|q4b5l+T6ZTKe1zYn<e1^~I(oorjva4*f^P6m37|Ka2pr|v+78E&?AG@7JCXmyfA?gV(>O!H#U*Ch(tA<<4@+d<<b^w=14EWF~|6U*fJ*@d-xK1p0UE;RUuhu~qoa91J>!~KD2{h^tm=Pu|eVNeFx}3x@CUr+QtY2^H7u<#yzm1`8L9|T-i(0%6`{B*xRO#jY|I13EF2-Pzp5JrcNPQ#MO1zh#H5=FxSKb%;OSjnpxjo{^;kXr^n)h4UZmtD}kG~%gUHi0gCa()RV1$*Ywrqp6P+j_n5IRSM?H}wI0}ukK*16`>O@p>Ug_JWeRxI8=U+!EcmeJVw`Q0MaO|whBj0ZUbk`pL$pSAFJF5JiJ@?&`gPI~=AflT$yt2Kei*M$o9cuDHv^U-bJJ7`#osQm3InoM&*J-RUUbv~#*k;ohKD_kVN<zy==hx5e<m*FKRCm$uW<d=%jI7L|{rHN~qo6w51r}t(7^Ci4JYak&#lT5s5jqmnqe}Lxm0Vv*-6z@aMZG@!tcekwIm0@`5-uGn%w3M|-yQD?m0z_$=$>5h}kWbRZSdTfbK|wzKF{&60%&RH5CD@XrgVMY?inRwPVet|`2+Do#yjnkl8zx?)yu6qrny9nyL-+S9LcDC${GwD(vyr1X$=oZC3_tWEPgn8P-5MEoO-aAtvfV;dHHpT|-Iz`To#Q{NH-WiDAgkq*ltMp*`|S5jgmZOCjF&*z7<l%Bs;B8%8tjMQSJqg+9l-0kZV5-ZcM#I+8*gwqX;8_OmdgGz)WGiAkBO`Lc`E~`Vf}><TZCXVnpA#i%A%M+2-+}4*^8t|Fxj9}X+IPzs_~E?ZciZ1Vxev=W1{-`+`r&FoYrhSmOy|k<)%G?nX3>6yS%|_0|0BPFfuCXcunQG>3pAj*$aqQ(vMheSbL`4LB)mU*hvOM{&Q7^5b^S}i{KvrbbM<(@2+WT`&3x#Q>hqc)tXb2^x~*4X<VF2LtfHhzsIF)X23~*V5pd+T9N2{_FAh4ibcE`h3G1ZSh*@C$R7D=?e?J5C*qWN0N7d!Sm=vLDUiC(t}?BCRbO`1B$QRj%t0V}&{8}(ox@AvWhtO2#Z(eJQ?{R#ZSOzsK<DHC5^bcQlSwaqbslbX-TX^nbVF+zlwPFQS?uOmVBGWS)kc3l@fmH1frYM=h9e?V6z(;n;e^Sf#UUwmz(fcNk7ffp`(hA|!WZ#dPy^x{axmq1oD7J}_AV#VV(88}3O44Tm~a`VG}0J1qP4I2bgWoI4bcXIW1(mq8;3Tyu_2m`=x9|_;Nkk0BROZ_0>PT|-7fq3uxZL#d2=}8Ar1YR?7Md<&G@~Hd*gN{8uNfK^f-p<gzaJCd5({8;U~p>;>b}Z(Yp@c0H<=ez5(N6nG0XuQFbR5G2>g2@Lv><TtKw{P`iAfc{PMJPe8Y#W)hr)B&6qExHJ`jHt_?I2I0-37%~#Jo(yZ%Evqk4c0t(kPM98maZvN!Rz<1&ft)yT5J}&UXC(;&(tU`$($fr`Dc8@Z-9E{V;)i9EyT53}o@I$nGQZeg@{4-|2!LMsHA0)_B%g?Dt_apO@e{^UpHp%7;{J?87Nh#43@E0`+i~y$svV{&M_c-|<{D^N4;?lu0`zt%$f<O6w++>N15t2uSe9KunBoQChpZ;9UIJ7}^X9g?e=^6^YXfN_zQK6GNmkNTo<mL)SHfc*(#AUq9F7(mZsEfu0m5kOabgR<b=vh+TQ;?&7*=hfQ>7u#fLvt@UAL|pdUUun_UvT+D%I0h1DEocQ_!0)H((8-UG^75ALKrU<`KfVvG(#miq^$JtyDD94KqMUlwYXQ8KBC?I%WH2gEsE1e(h^p;O1UCWD(O&L%+j;|CMAa*DJ7}k2r?!<BagI6f1R)_miu+ScWu0=Zo#y0{3O!k|=4@|2%c<Ci*3cg0=~En6OJAN|N^mNL$a88x94WNmNZo#oG#pS5@XThTvs)vn9ey;l-N{i8P`L*uCn#DwEo6;y8p>L}+d%Mq(N#>(>}7bj$VaJ0A~t^nrilEI|pYNW0{^sm)nlF&lJ|{lDDIWig<A2=1kGdZ)owE>^3>*IpoXyQ*Z#ZgR7Z3i@m;TQE_MmZ*TuP&jaHN!Wtrl>fT}r*nXxM`Y@F+ZL1zNx}<zwIDTDu?8-`c~&Z29WH|I6h>1Qg-J>>xjNT{z7<(M7Q%~8uj8!gY`spHXle(|&`z2yHgj%6G%)$E+Q8`p71~5a$p$8ur_MI_yJ~2-u5W(C1M69TYbd=yoZl7zJVL_Pj5)gLtr`1H7?A9(TUFNj(tS+sbR3hvBN-;ZFJW;)HY==3$|<<^f>I}!HGHyUCy(9|j93MU3cA$_5t`w1`VD!G@WXglMS7JG$sy@TR|RdV1)nLpQX(k4T0pF9xCf2{|0*cwa^&P5ZJK_828wknUeHbS#UO&rx3kh&_;3PM7h2VqD!lu-cQDrd6xbV7Q|Bq&Jt9T1N}(A7k2a%qJwJR%=2I$#XC{m!$P1Jb-2$+S8Y8uU8$OPRmB=eO(d|2fSQ&PS7q+n3|LTbqf@EWXvwa@m{{rZsoq^b&NQM$`;MiJVZgY-VM(bP>m-~5XK8t%8MOu1({>Rnfbm9Jd&4eGKg1r3s9B5d#pT9gfkbZs!9|A(@P(kB>D?HSfd6-aHTpAF&*3ctj+$o1(lD(!-4qK85DJTfk!3;?-vapsp|Gw(5TF%D8lsOjGLN`y;dC;Zr=#{sL8aB)wn=1iOv5QFBQHdvx)K{?w&9u}do;{mP6~M2_5lT`p^iG6%@i-Ub@$ssEdO=y}Ldj0OyFxMuQMBM;il2MP9i@`x)E*o>+|_muMU!u6A^>NV$=XHHfxsg&=v;MCs{H(V^1^1oN&vVwIws$uh39mGz|&f|bj<pk(gsqf;bmU^XSX}f!WHt87zlR%CE0edb}y;{44t;wUm%0bl95#^9}E?L4B0lLqKIhE17`~ih|K5lUPO4B)uJM$kk)Hb+R#>jk1#LP<Nag;`CjKRR#dO6R?SizB`VuqD5*N_$@FUFVrU-fE5aNN5{X-waEw!{uv_M@ZH0YHB`%7TFE!tz-IyEeWhJxQgmlD07v<x$l$ZmX#h>s-e?Ga3?`fMr<TX)5yUY7R0MP2zf~lJiy?CwprmIQUhr&=r{-LSqsGX?{PfLfOrd^}x&nG8nks*igE5cVOJZTes;Em*+JNWxT3W{GmPR*iy-t$eAkw=}1Y(xkHRtT2)ZPM8ZE@;!jB%>Xuk~_wUV%^j+19UrQPL0r65IekaXY-n0;=<`MtM$uiT-h5dnAlxb;!+NoyEn8BpI+-H5W>EEN+*12P>kIU(131p7i5Tb%P{4v?I-Ox6)lXzUZFcql;p6uvsAOsXFJJHiZg6kFy0dvkUSrG#){KMv|`WEYe97x@6uf11asO-iIF%UPVWW%chsisb0*7rpvHN-sH3bQ*mMdiT(He(hWyO_$+9;d>Z&eUaU#Ael?Be-kQwKHz;w_XNDIS`B<Ew;`<x4?@rz!2&)uO$r`k{?eUh&7m|x09);zPm^nB8&$_}TRU3BK%x;BG6;#q7JKoW@<9oL|COh7~p8I2ooCVZ_%3^-6>&x9e%iPeWpvpbqjtaVt3xE>tkN*mxJ>$7iKlHuk=+S7ZHlD`2^cSq_D(O41{D(;up<SFX`!OCc6go)qRo&SDi=FSmpt7J8baCWB;&qA6xPC@jreRgehvxk9}ILnS4-C=>DY)RehXY7?=lW2}OKsV!Mdrk_?bb(k9Q^3<v?%*srRHXErEr)Za3Rl0Y3A*4y`#;M}w>wpvAv~dY$b`Um1T)QN#V31>37kEIEMv@5W_{5P8pPn7yX3}LuNCIyH!V>Gt)oL)S{EP||LlSFtv7QrSfq!7l)RSUdMiV0Lc6bJw<>)xg<QQEw0BcJe&Q@z4z$&ECdXH8o&Vo0#ncRsOc^B(W0}9WhcQPkYH@kEPoGlc33;hihrjkeLxj}UHRd|j$;O9u^8|#fF~*wDxE(<1N<5U^`*r9&*6jX>&T1N<2Ft9t80FX2eHpA=ipMX$2P%d#JxOV%4uoe@(qYfBmC9cW7@1*vJ`N`FVidm3FR!pzr^6K`W_;=qAdF`B7y&jqJZrBbJe3E$5cp8yO`V4*ZBM|2NL~>99*a9awhkOyN`;5`%6CXKQ5Ni7-SW!=ETb~zbY9vf;_SLEB5`_o7l<L#$d6P|*gDu%790?%(#?3iPnT>~rKJwwJRpyWl@#PFUgZ+YdodbvAkcgF4|8YVd2dSnHiAc}V2~OdPvUKtOjps+pjlh6BC_~^s-`@_ou3zaf{HiWxs%i*ZIw{1H$vhb$%-&)`-M38VRuU>-eyI(t<~q8*sB;&+Lw=Q?^4k~+Io#p9HYZJd{GsbkpmuYOy6wQ46QxVV8FyqG*AzD4**-Ny+2g55&r^2UU*2$9}g&^7$&ooJuaHdy<Y##afAQfo1jUi)CTFtyIa2+HUKB+7sVer($cOpMtbf=`b&$J)f>kB)W|+#-gx&enXsC%cXHcYxUFLXiY&Pu<rxH|c61}A!nRS}LyjJQzx-++GG63#kYVX-6DU&GxiqFAY45md46y%3AC8HSYOkYPaK{p%0|6Vem<0gHj?nHn#|PXzvDNLNry!fLcuN>rOF>2v)q(ZSjB%Zj)I}u6!H*~U3YU)(u5||%vviJ~9}a>v{&DtG$at2Vh@BG0rnP$y=yvX=8G>yMuIG4b70Wb<Ed3m$PnbFYb8k0JNOL%%Pu*lXwcsT|wA`H=->PDDT8!l#X-{t&M=S&p@jue|OL^p^R_*aD1CMOWjJbD8k1fe)3qWXTDyA}VU)5LRipp4-lmn5vF!V{%cx#2A9@1zL2;4tgaMO3K3qQaQuSrP{>*HfBUDfR%J_|3&!vuAVd@4W3hVpAGkO9F~_)LD6+P1jTW^_>T$t-^$LoQDX>C6MI=Y}?2<wSUNQA}ZLWBGlH1O%U#tM2?ywyls2_Dtz!1a?$;^9=FVVu=FdeK;djIEaC50X)AYy+&d5Qz}v+ZIRmX5t@QQKjKL;!Bp$Vo+bU4&E6s7{?){-2#sXgu^uQJN`;smaJ((ngn^*GbK?&=gk0_zs#8QR&>Jx`GGX_NP9m%>7;nK~Len>nb@vflyQ-eDBxEUX&Aj({G5548wn@$%V{vvs_YT9G{-V!6xmFYRfKQ(A0#3^hWD<Z4_%R_PL6J%42f7IQfS}IuQA56>wZvtF-7ZUMW3uxWmx{qQ&(P`MI?>d$Cv-fEAy99OB!YQ6^L{hsD_%NP0!JJf-e0)DZ%_cwz)Gz5*R3d5Ibn=E;xP?jZ(UD=!BtyPbzN?1d8JS=m^AYwFy~<;H{8axa%+i^OkPbNo#efa1ehLw(&Jn9r-U}6HL_TFO<fm$gB^{4Jk)v#I|$QHr$ybwX$Ft~_XRY>lBbC-DoX2Z&8eU@#a_Y6Q2dbnrgMM}af?TjOeg!M#nx%A{ga*_n#05&yjDxIc`A>>uxRJeqUnNYvKU5Y%%iHXPiulv3=hiaM_JOW%xK4ckjt`l17yw${jz?@AR~4>0gjkQI>m&d;DO47RhcSvfML7^VRJ#|{Rv*XT(G^NW7+LQ4Q}Ws5yGpyM31er_4x?GG6F(&jc>au93So@`KQ&eCjEiI`QQNjiHGB&2|ED=*XF>0)mVF12w<zX5MVASlrFFd2Z9B#;?eZai1h-KR>7#C@;n%{pe2`!#{suSf}2g2tCM)4d{z=@X<fK(-TfJ#<ZRvGT_5!8u*{5|f$b>#-Dn^qyTTmhb=o!Zo_kV%Kg=gCK$3+DJGc0K?M#}I^_Z@B@qhV_t#z_C!*fD4F1s{b{JF!ctBl{gno)=XcFq_kcI2bCKEltBOQ`GMV!fX&X*hx6zUyTh;HAA+!wvznV8)XS9TZ{B6Sm4S|D(2_eXb0k_{{Pfd^?tJi~}bue5%`nZQ6J5%iHIfO~_Uq+>08P&|3pHz3K#v#xI!?qb#0u*SEH^dB`?hjtlH@hm13hWS86Y_WF#(RLyG==WC78t;ak^csN=It^`~1eM59#Hg#QdmC79!VMXB3y<6w-YjmM=5AV$zK?!&3yY4xTBBB+ZaHKegBq0fiYz0im=nDa_x?5^fYX}x$?*^T?1m44BG##*);JV6UE4*OSFIccl-`w*26fC39x08((!TXfEw%2dq8_wsarR}i}s^<gj0~Jo;&FUxGap~%s*UL!hkZSSmJ0{Rs(4SnQJj!430sNVj9h2-A1(5~|*BJ_Gb-*s`XfJ1(sEL8GP!tgGXk!b2tQ2M4_2>*@ph*(cG8-*5P$7f?&zal$FTZp<!6CqERLdu&Pd*|h8L~+M+elP}rr~n@&C9M8CzhP7LhdQUL_KmKVP(M>It|!Y&BuV&-Vr9-qX4zN3EWueb?yWXXE&&}QxjF*l814^>bDcS0<Ir1M`&1&y=H9)u>9;!)SoDpMXjik_xu*6RbShl!+M93=!-jnHv4?7k$EZSndPM199i}qGhZQ{XE2U5Q12$xkn4BxGK`l%z$#Um7{;9)jFj<4nU?H_JWQ{23RYFEMq8)mQptMpYOR1O9yxap$yO@|lBX)<!O3ze{66k}+36T3$=)=`GP6-vIFw!a)VwQ(cotdbnv)r8@rn)l&*ZM)C3ZLMr`mT}|H`FvY%_T>t$-)8tFj$Naq1d4P$foB-;ly*H~uH&6~6VbTBG6*&y+`d3knmb5#wROjjxtmi6bi6QUT!THykvz0GOK>fanTGVyoI5HCk-*F@nSX?)4riBJ=S2&R@AMdx%imOGomWZKZx153v)+3?Ag_ph7pdB7?TlZ*dKUJrDL$ahX43N&IXi#rC5*X=UsAqxBHgs8j&;X#hBzz&AY~NXK*s={41nY1V49I94ysHb{|&!gFl@8+9+f*}I4zQQT}ADJm-{_FwVy!E{_vH0V-rRQCHq6>t)Fk*B*`u-o8x=A44<eTbIZ6zZIwiyvj1{n%l_K=bR=h|)aa4(2<5qw~zyU7CaH2^mEf5~iHW-lJ4ygTJRLn*ERQiU|*3ntxOASEf<<Hxo<6ec{Jo5KO%qWv;)|0>tsohq_aUhx-}D!lM_0D%+?_%l@MD@Ds-*6HZmd{b(pH8Yp9orYGytTL!3eFbh0?G=)RRSxj!|f3k26vJQKx#H~=2>$8il$VM9%yi;Jsg9`k{qy#Cu2^lsGG_?d$h{Ak!x_C00AkN{G=L`H`BDIl7maY#rI;5&kC{nsU72^VK3{hbSJh7T+GjHKGHy<?H6^?q;r6w4wvrQi0G3C=ZgX+)B)Ww2og<$m&5F4tsQ5>N|EB71n`M@qLVAC90yH01W9!+EO5)(|H>EP`{9C<qCF*(M#NW<PLW54mKJg?lvlm%h)ZbdJ#dMw>c^vEEHlsTBwR}0G;RV#u)Ma4h6ER_CyW{8!pF8d2mHq;yD^0<qk-SJCcvz)BiAsRL?4(=hBL92B^kSKiTVb%l~7GRVK@4<){<*~yayQ1)`Y_^5M2SGxX-R7}zRI0LQ(WnjV2ap-C(pv{oE}}DdaTx2xc%)(uQ6luwKk~iJMAD<luUVr?C|`32${@xdhCHBK8ZjD-m8W*=My1FjNcN#WH!9n^FIR3G$kfIn2x3t@^q8pqjp1#FaK|Q|Huq2CW|b;DyKe#s-;@S`DYbfdUfzJ;p8W^ANU6X%|4f=gF7tmNv9)|pUA+puAn-raAn>B;h1nt|@E?JhLX+(iL`qhB<Nof<gDcAdvE*|}Ego*rx7g~*7akq_QjRuXN9j&WRv=#U>1<AdEmc@n>Rt>dS>ZnDE>svp`Ed&PzpeiZT#S1XMp;BIVn{fAUci9$1fo`U1$7n;*7i4UO0h^ttl6dD`QRdMTeD8)t|N(!4JYa2*aVMq*vdmAOB-;l^+p|I$~+{rB=%MI0EiGI=|pUc#hnvI&@_VHDJs20ba7kqBx23_5fHvmYJR~r|8Hq?9ft|X#=symR^VxPBweVJ&jIgJz$MFrnDB$uILN#;qM|6d&PC5hRc{0O+NrlsK+)H&PP+lXy{H~%k2k#<n~)^?>+bE0VfZdUr{yh3h^1GwCm7MS?AvRCWe}J5s76+teEu9<&YMR`5p@~KF$AV7cRgs9HL^Qb#Vwt)IBW~2giX{n|GTdko!wH8XpS;lV`L!(=S!#!Y{^$Y;B#*gz}iQd%3O3=qpH@_qkIscy`{J$kis<IB;u`NvGGAW=EBE!iS}eL9-jyaqkz-VuicOflD{neuHbWBvtedRejMSYDhrRFlpq&&*)n}DOrp|7;%m-Y4bjVh<bbAl83{fWBdjv35ep;p;z?LL(XxjtK|rms=jX|Ruu)4QK#O)RBca|XaQL8&N06i5Gn5o4`3hP&GAiQBn^m-%OJ-9*^R*(d=2+G;p$Gf3E|6ZUt%B~*dDr92h;NZODKagJN4Yd_HyBw6I@itsFGG&+WWSlz&WriL6RO*snpacy^y5>^<tuF0R#vc^b6UWKX-Za&`?rr}mt*@jwliH5DnpD|by(RcHq(G>{tye6u%tqej@m@^y-ISWRc*v&t9~QnOBKr~$a8Gisdo%Q*lZ|u@ug+p_YhU|BCLh!QZ@Mc4F?A7w7J6?S>h~;o^z&?AzYuk?XwV&<DwS5IYM3P{OQXPLz1DO8I3Yu+TG2;MmY74BeGn$7-(DQ{NZ;=hSGe>cS<LP0LaJQ+?PNoejS4QTzB5fN}$-pdbG@Ujlpjk_CVAl=xOInWSr>4!XjP)LrDJkp6c8!a8ZteDvDPKiQ5)KM=D3^8Bq39SM`u-Men|aam)e<ykqR4+_$H?8ivfs0VZlZD<b9JwME%bhgVosA)j^r^Dm9Fks>RYf<6E*B)I0!N!?fMlwB&=z%Qz>#I_=-3vR6k9UQvT0ke6v6{xoFpX7JA)1!uiuoOKG-Ogy(3C*J=S8OUO+_FX$LP1iD2(1^8{!p-5a=yJxX_v7$6dRXk{2G;oz0|RA)EigAlHD(c2o%v_X7`F&@|NS*n{=z9I$pBjOcN8ujUFuM&+wJMlCUj91jBuSU<}bMih|!OVu=A$E#PLEA<V=Z`q|mKOZEGseYvSz=nrVArIUMogg1}F+CFeLZM90%z%;yknsG+=i58}cLw*W62@^1E)!cDQ0i1Vw`G%qE3s+^%Frr!UDAodZAsE3rm0<tnAIckJnz48k^pQ(_0igy3+l9Fpz9wcrD58<)eQJn;<VBgeR9J$pK%4}5m6e&m%bjlVIw_DgV%U^2vmg5GWB?=4mtpAc)v#=o1`&(eS*^lVT1jZgrzjn7Qa1-sEOe2@u#Y`i8V;Dt%+MW<#M}>;vU|TO0*~gf_K5&rYAG2L4~;6QT|~`XL*%{g9Xyq9BBlo0PA-T9m}VmaWB??621C1EKXGEg=OTKZn){!dS_;&;+sQK~=F`7pA@9V5*}9~jbdZZ`?!u{5zKtonxJmQk0gLnQRG?yF+7R#9%_4Z#HmDAM#C0$sffzUBIEZFIz}TG{TU0K>qL%R4kMpu`d&zLqC~;fJ{b4YuH2@dL{8x;+<Q%#@`9h{EhH9ivukvZ9Pjsa-Z^z{0QM$PJqneFUSBS;9_SQjXo&>p3wdJGr!hrzv9Bo@&Go$%ZHqj)GUL<n_E4e$lWl_1`8Jb7>wEpz{Wev%go^*F*oFoL=+R?9_d8SrImtoJm!JL}3EpN<tNGiu+`Yly)*fmkGnV`MCUa+*8a5Gs_Me8g3mlPD`Y&a8>R6#CwC>BzY8L{`}H9U?Jf`;*zmdh1cd}KOHPai>a7*XL`Zi>rw-Z$YC!CR+=khbfbaoz83eh`52#`k`*5xwpNcA-K2TM2CP7J$6Rmvo~Ol|!rZ(Mf=faQ~?JA_uw)VxT&#UF3iis|vC*Rzg0QrZ}YX=R)k|1?}0t3rmxVvz7*;n;9BI1bN1C9XJ6I5nv8OSsw{Ki-fFr{vbt_><h43bCtrwr+w)Ga*~kZp|@*UaajU?Qyf5`UGe+X5vvtz7b%2I(h8o;Wf@l6&+l0wmrepLm~&k?uW~r?Jw&EDdHz3>ouPF**U!g)-z12;{@sbBgO8-~cxR*p^YbTp+uI9Ln^s!lIQ}iKoHWgSjgOEZLp4Iseq)lT_Hb(bcaZsp2}~RgMaxj&#zbF-!G3~vbLg5}zcM<8Yl>iT*33XTb#3AS#UQ%n$cGZdhS>Ot8e@;nx<ma8-nQ@-6awZB@0WSKfGP1M^o-n@$R_7rF0G?!6B0KgDq)&1a!2n=0^HCH#+r&Zu-2B1GuAX3B8ksZEzGkl)9SHewGP!ptr#tEE{!dX)UyQ41<||yPjo@ETY%>cF4-Erj)zRr-;BCjY#G`pK@ln|ke7k4nNeL^cndVL{<Mmt$i*|ggw=cm<+dUy1dK$|>w;Hp5jWx@hyV$#dIaT_o+NY|(=TiUYN9ed7RPF(STvA+P%@xq-N0}7dioc~l7bQ=#$)eP*Z$$M+e`b8rD8!?E3O*d5JZeD+?lxV@KSudTJOHk9UDROM{46U7|5HfCQuPe0>Es)mZYaZO@K#aT$ge6hG(<ghs2w^j0~d3=mq_2NEY+M2^g0KI8vC1Rl<v48QV=R$>VDCqe2^(!G}PQe%U3N#V!OvLHI{N>RV+C<VIXXs0=O2rHzumZeV#vnA4ONd&(9j5p<B46EvKNgBf_#gymnA<Jq9gNb~v8URdIOfh2Snm{(g$>=BF{&n}tFUiTeMxDp;|007?FQC!EqD^8Frv9t95PIl>s@^){vkk<+USDis<Z-p#c;(RpKb-T<;S^#3|8;GQc5REM{i}jZ8z}V+{Hpm!bE)W5W0ceUkyW1;u95HYjLya{|JLosawG_XuoNK{(z(K~+^u#OM-3BrFFH8?A8!Z*IB7V3Vkg1=a46Xq08ELgUjQXAt|MlKoaBif20eV^<6VFFlX^Hw!No{7+r6@83hy{Q*5}1*POetDsTXoD-jbR=9^f43!!<%?65?OA)Ay1m3&C#jxsc@Szc~esGXhpPl3{=Z-D84?Ut(wv2GsFRrGl7Uk74ib5YoHkxdE3Hl#{F?3jeshR+`5jJ9QL2*$Ur5Onog<_iDJy`GO~^jR1;NMv)U!lR5I<bd)W4A%q!e%dims+8N_mw-ago)%Z{=)@`~Z$JA_ba!kc)n0tO~-!j~6TUp}CkfLZ$#5>SrU%5cnru0><z`RCq;6))*gnWO04zt2rmB}6<zIe=N)KOCB@|EcUO4$N}yR}TM(jc|?Aj9%PUf@vqbJ`E--A_zRfmAS0|fXR!3m!lU-9|tJ`T!M~`z4|UPnRR|>Q%9T(I#w}xG5-+h3&$XXqDg5048kPVU8u3iI}@Nb+Y9GvE&y`Px<tQ%ct%wqubUF`s>WVOSWFglyGl*bc;0T}{gs|d4VhL&Ig6lcu&CmRNDA7hZ_bM|)v!uU3+0ye1h%bZz)lg1GZ5vd!EmlMIxe|<%da|5@ULjZ=hcXj3&DwO0rF?G)F=j^gRJiF$EmW`I9e%ObP3w!xe4dAOWce@{GgKlRQ@0a`@#P$C^REVc~M2^J5u<|{*vN+lGjiX_K3E>3=8%zlaqa;FGRfj56<;VUqo7N*EP^aRkI$pN$YK$vxI2@Z*V*$W$|1GQ0dk3+!1;5D7me!8AwB%__*ME;xi5=SmV<|0%7Op<pVpRF(>vIzQpG-vT1)vNO-roe-Ml^Ko6k%izR!xdvB_oQ<e|A0#MsCZ~zI!kX{(8wp5`OTXI{3Q*=vyBEeJXPIs@RPA8P!wJRtdBR5YkR7*V7-mseH^^#KbEpoA{>&lbQWmINISXj}v($ep7mM<SoL5M)|a!-HcI=${fP1duluvWpUA@$FG3YE%14pPLsPZ8~;E0LS#{lWvU$j<XC$Vm_EEbNR&+E!QnPOVDtHWD~n(fvn!8WM!^Q_qZQu0G9yPB^Yp(dn7ZoGD|qNbPvT5VXmx&!~3fFTRgi4Ddoz_KYV#@xEdp`(({MJ&?lGz*qG_-zGz^Q~L1iq4OYb>ljk9IkCmjTa9Q-I6j0!8F>6hZfB~BtG32!RGGumo>p_xt!3k=lzR&){8OFk|FCCrdS3A=2hu})T!O{ge}9pKC}MV6@Ne`H-XaM>nlmFcN!WSr+<ae+aPTu_K_>rQdwHefZi<|z^5sGc)2qqFE+T2EuP3D~DCZrH(WwYKN(~zorr$YgfSg1Rme@1`UybHEx`9v3m4_yy2N6wjmPOK2KdP}VkgMrwz45*U@=YO3<dL=+F%En<VtQ!aY?~0_zz`!`*uIpm#jnItk;Zsj#f{G)>?vTnD*>zu{PBihqShROJRU@GSWw_@l~Ex~>O8Z0XoXlcl;EaiG|{E@00z5E6+-lChcs0)0fw}3f_sL?|6-n?y()R;^0UA>BqS)HF&s~uDL^-h>9TNfew}WQvJ9cWCq+{;CBhF(MrF9BD=HKdYP3|{5$!<iM*PrQwPFj*FXgX*n7a=2vtkn(Nzn!k#lau7A|s9HhV35|I6`HT4mk1~Zbgt-WQ{G*`{OqSbl~bnG=%c~<L(aGlhwxB0uG%m%cL^;Z^NVNDQ8J2IXo7^HV#Y$_)Ts4z$9S)--+)2i2RfUuzL6%kp5<}c8fc6ivI_CyWl;yXwg_`Fvhd`Jp+^gx;~zG-aHNFq;dDHx>5p~WaFs`zdo<bn6peR)oS3SRMQoT#tr>_SCP%v(14?1_*buyc}G|z%g1kR0IkMv0e*n&^q@@5s58fF)y-9M@#;&`QsziK_b)67KJ*btvkO7A#po@mND;Zo^hy>(QGo&yLGPOzZ&l((7T$-3ONf$#3Giy{eH(-WMH$TKC^?<7pbqYSTo73Gi^%S6y75;ClTgB@sT0)emv>N~6MMD{>neVSB*#p9`5y3*muY^ky@I8&JcDm_zY{x$K0n>2$y-j>vJVrkGy|-@5cRd*DXD@3E7RYR%p9n%lRe11GI0w;-#39akXO5`B#q)z(2A$f_;#}4_FTHq5ncFyPq}#cA?(&)9KZtV?E+2s82tN3*XIIg)Hw@Mp=@|{O26Cp;3FaBCcSQ$Px3^a#Xbgn8vA_zpl6j1e)=31H-3~lC0@qJrP?SoQG++eVllp#7lcUGwHy1yM*7#LS0^H`L`z`pRo5E%CQCNHGa0A7%I4U-Tub08LktJqBC8NHAMFs8g6&EGsEywyXm^>~G#GqM`>kTT$PM{Ru=$1M)c<%oI{_q+N2}UH*n+eZE<7mX8G<L6s319`7H6^@!8p{bJIJaC|0KfvNuzxIyH4`*|GeBrM<xwnYp}tsST!3q@#54<zZJn)xO3amjt)-Cj7XpaCZhv>hr@t3&HrL)bWEzX1RN`osL697)U!cCdkx|Wrx6Os>fEcd4e4E&r$DP5%*o!9EQ=2Dp$R8atl8~|DvhR*>}PL$A}@8{oG8`bLfQ6!uIU1aW2jB?Hpn10?>Zh}a0Olb?~bA<$%XZ>UJ8Q|b^rT_2$XfE_j^agWQmN(u>eFuXT-S`!5PuPNw<w?(gKFpGKTQSx8Uxm#?v^^;chT4weDr#NY#VTnfWUDe-Hx~MbKxsuY+r&_6%vRs3dJt@&Gi1Jqu7>>$HLDU=qggq&{AOH;N!vwb?0f{ZlD^BpaoGU-A3Cj!~*?EVVa6l_3V7YN3TN=eGlSXLsAq<q>Gk+aL<cU^uh)4r}CPs$9?0M8d`l(w9gwD<p|DvDB9lKvRMPA(z}MnEA?*6L7>thd1G72=b1e$Z1VE6)8-zqU{01+v_a4&{(rxr-WYv0F>@JdFA&d?c5NwxlYC*yjOD^RS95^$CsVcGry6Bb<)AGotg!)I5H=)UD&k4)ZC~K#$t6e`oQLQfDb0ULb#mQ_wb;=7-S-#C8G>5ImxrCqVI~bD-V!W)LJd#`P{(mKo6Cz5y@OtoUFclkkPa#202L5qJt=C@HS2Odxi`3wvHpfT~K!-BpED8awy29W*4B}A$*SuH82QS+-O_;oGtxAES_kR0P+Ov!4oc0ckkCoX~?WKV>3^7G!vz~a%f<Ehl@!}T%2ZU=e3rcl2m}3YJSD-A|{l>Mswpl=XZKL>SyCtdZ*XOh9^#(AhVIPW&z^wHT0_#f9C=Kvl*(#FYx&Q-89m*MrY}TC}BmTPDWyn0I&W3%}Vl%n|L5RB@~3tb`1e=nH%a}=qxSp-_JC&T^Md`-%BaX?k_7*-GWD-K@63$0x`1Orb9`!$aQzx1Lk4~3sBLm{}1vhnI?fDC;GyVO&}CAbu34qGYsFgZG($G&3R!AQ;%F8h7e$cVBX@o*+3t~<UX)8jL<hVU$qWjzJ`##t)xl@#kgU(9OXC`+@Kx*7^K_H8sXx^gg_9N5-=l^5zbWH$B)u3wfR0-!Ibk^$~@aMHSzKTZg_imE8};Zs^Mqho6u1F$>w05HFACs)HU>=N|_ADM<5CYKp?Zj=7V6zL^DcFg4Vj;i%+o519RsB9qCNL#kCew-{sltLZ&FRN!g)b#{S#sUe8PL8*Nl>78cZ1S~m+&n@QxR7?eXsPH_9pe{wr8^GWdijkcW|Z5t9w7<WdLScJ;3T{297XcF*aqZV?piTiSjGIKg>4Yj6XibWBoT|%1m7_w^yKhvr^^NehDsmUR?!NX7PArjAi;)@nZxFTJ0P@5Y8Zpo+E{SPYQE(Q%u!Wb{OF^Oah?!_mI+*hCSmR%SJg27ksr%D>ZwpEXcd#^GVVe_>L_IitBx>O7*o6z-v*4irrD#4vp@kGVx*=9z0HU=GQM7;lJ^-$&gXAHFAd>P;bN`w1>{G!>KH1n70eBsP&k5Mqz<(i3M9|@WI&==8I<e@cZ7!~)@VMdtl!wi-B9hU@1(HDWv7lDeLBBdpg8>)*`LDDg`;)g0&3ZG{*CgQMQB8;fCFeoLc+#@4AW>AM|X0CxJp`}-fXU2-Gzi))>f1pufo{ATrkA@B-xZ!*vg`}C7Aw-c2wSjKNZgEFEHFf9^)qNmhZhv#^X<;mGb-&P#=@fObbpY(lAgtUTu?1J1I~A(FGtUwL`GGxj_7r|)k{&GcC}OX4xa*G={vgG$6Dv{%-8W|l>HS2aac6;esgCibW60D<NlH-u047B9<Kha5(3DgxWGY%~fiSM?Wl@i_@rf4~x#ahwk@hmbxq}+K{AOp$rz$0j2Qv8gX{b^41~*InjDwq<mw`I!9++x3^3u}Oz9k}4u9?Ao<NKy)V91$G0O@>xi_h1~zMrD9@ADl`<<{&)bf<}62o%_9S~h72MKnj!q<zedJSb02bhdgIu1>PWgj>CnkB}!UFkt;N@ulDx<4`iG+eJD9X=+VgodkmRbQ#~r)dFvyEY5w(5w6JKX8AKnyoK&suOJt7f!P)u7n;FcPLYR*z@>B6p;x;KVTOO*D^8B1MlqY9kyJR}V-MGkJp~)2&xC-vyn}6x2Tj=*ay+C37LPp<bboZDgamEL-+EbBcN%u`(va)dX?=lf`|WV6yqzZjZ6~&D(Fa3t6yAfdR?q~YevoD7E(3l!r-aK4H${i-N78FCey5R=X*~mc#Z420=tm2Sy&!T)?vYJvsc2#AaHT9hDs93GlgOFxk_LHM%O=<79*;s%s9Ba<z+5;WzJ~j=E_6?!pbQXEJX&Z05mx}NZN<L5^0I$|HgaV$kri(nC)x^c_a>whgR>3&)9cY#Yy(p^iJp=f+xiM9DI-u{JglI2q#G)*e^+vrqRrPfA}TJI83$$IiWDnqOtjV3)c8T}Z5xn_Zfr^dexI|WpPXJZm)ObqF43aI2J+4)C8TPGKU4xA73jLjtlB#FP#6K?&UQ~^sywycH4odx&!1dK?sg|@GdCKP=hjmV_QrqIwdMcL21Qz0IQm=(-C;5V`Zh*=697oa9|tU~r8VE!aGWmE&!N&eOI*nw8_yBS28Z?vTzpkVDR~Y{Q!u!xF|rR5A-(AaR_M8)Cu)P;urTwbN)KTg2o?RG?OAc0ElVdT$+U}6-~QzWRpKKkpQYV@%L)XQLInHrl6*owaj9Oo6gJl1r%rKQzkfC&mq(O%peKw<hF}njlxK4YdeW2ANdFjPC?zSD7Z)My{Ts&OOj%@g@E(Z@Ul0mV7(&GNYI~R^mmrUWDL)nb>PJ>1{jf)LJJ`f2Sf+Wie29hif;cBzlmj3V7ZU)DgPPIx0v+5q;Nr$xT=DztIM+0&gZ)m}1-rjm#(fRCkhT&ELC^FM<01>2mo<Cs5VdRt#o){sid#&=d%3_>N=|%=_)%)cJ*Ej`Z&w7&1UP^XmAZ~_*!7ptgRqqV+Uc|Z$^s<AeE7t-6r$MD2RUX|gryr9voq_#=iNTc;%!&cyScDHfjonOJ4I=+3<ZG3^OQ;+kbG%2qlyC-Zb@j`{u>x8$skZ7lxB(%faePtr0Fm@ynjS-o4pYI)QAZW8X@3FD*yatHnc*FwL}tUeetij_c>uM2xze6eC?vuc;H>+w45SzHc6zYJP?t>WQxd6!CE6b{c*whHgEA~ZF7j%{%lZitl}0`_OY9@sn!SzaE`@WgHw!!{*Ivea4Qmat)9+$JnB%CoQjy)`fT4m9zbt2?c@y%f#&k)NDO^f-#9*-ho&5~oL-SYE#PYqs$P9R#LxFQ6jpCg>OEAu5*P5`MP?>1GdKqCRDCJuT$$VjHrxH<eiGUV$sz~rMa-Mz5wLgrV>EOOF+YynIcc^8Dc}Tr4$m+#>nnQsZP&h2#zgNuO|Ir|;N6rA7f{O?>q0I_kUFZ4D+H^okeDN*!;wL?cvKN#F6RCjWyJf_PdiVV?346PO`-xO%Y_w!GNO>le1{69S@}bIB0}&-hl%DTxW0yiAH<mF!7%Y4CRBvE!t4lZR^a)Heky0`uFEEhClxWiw7&GKv;+inlPi%|G4Zh>Pt4R@;C(6i^}qdcfVPCA?d3NvUz#;F%*F0Oh&{si^-obm25zo0f&p?#-s8aq;0^U&bn=;1aDS8`9_?z6#GH!kC5v3C&;fZrj0bsO@J`!QB;tSi#J@#xeVnvNwF~2a#KZ7p>!@ARVZ@^U$O{X1+W1<|$k&qV|95tAF6*y1HgJA3oja0Klhv1*{2NUFvZ@&$<D%mse)Y5<Qln;J9<Cb{Ql2KLLMKJMYCz&3o^I^itXBjyZoRGl!fW^)8yiLuhDe@<jH(64+NF$Um%nZg5_SQv9mwN)<`5#L(49-&jES%uwE_6xi0&)Ri{_lWPgFQFp9Ot#_cQ~9k=Ob1Fs8w981gbFw&fD!0J~Sl3!>uhFLu8A;16?SYeS(40O;&Y{sjHHM{Yu!$<PE8^8BMH9~Vz{Zh@AfS=T@qFR)e3O{i@;0R9~XufW3{#%MAn7Y#g<c5EX&++(jc1MVr|gkmrfDZ`jF8(?xN=}SeSXOWs&*nDd^m7sQE+~y>w9ZFfZ<4fy7ALK&^LlfO09<`Va!b*y%*>i?Ai+naogTM!=8l`2<-1VYzIx9yL8?mb}HSd60FtHzK4*q*gE>)jT#zhWtBgEb_$H=`kHUk`DPHv1z2(GR2ANc~hxQ~zDl*|O>l8+ExrVqh={mH`3%BUxsfMH>*O<L}(X7Dafdb<o;Xlf}C7ETG$8eSU!Qa0nmn<0)zgd^Y)N64bY;v%K~;+s&{W$AAt^yH7&D8do+52L^%)S=QuNV2sMKy;JLq63yg7YDNe*L6+E*?{K~EoaA&@nHK;p23eA0>ws=Knqb2Z;3J^F!2@64$%1!lH3C*=ug#qCcXl|DZNeIwWD=wVMH?`{X1F-T;>A%l{K4q&NXD~)rGUC{DQb0BKqDTsEji#5@O^3dOEMeR%5d7JHR|Kb^y|ckM7Oa-_$;|78K(!-QOX8=z;|#4Wc6CZA=IXn<?c(BW&9uht~>{MV%xM9P>O3%mc8lc%J7M7DgV7HvfG-mSrE*4)h13Jh{#KTWxYR<6hHFn86<D*wB5J<{tyJuZreJ{XFe-*Lx7<Ibp@7X|clb&u*3&eq?5Kv+zcBx*R&}+}3e_?qcBO)XXa0t7z%aFOD(V$6kDs3H4wo#r78%XmO>GVXOk8IJ%$(N!FOMoQc$a*wGU3c9_>vL>;bpv*8-Xh9hGXzg}z@PB?T`mboeGl-o%E7-xkp%GwNUOc@{%gG}2JH^Cj0pw^SFaT;*vDOBTV(}{P%;Y@xI7QiX@=?iwJE1e-}{_uO(_dwU_L$78{A)ajOuD<idvP`=lGUFkxnMmvzYcj6;&HT&XzAF9Ri)Sgnl(fjO`e!5pV|l<n>&s|RypA4NlWlPFaUyAWd8&k>1NNDX>R`ON266pMqJvgQ-|orK8Jo#s##Zvx=r6R1A>=WUI4t-RYu&>Cut$)nHP(V;<%kSMM?dRA`t_3UnoRyBeL)k|<|W4bU_FxMewLFMR%a}_i}NQ%=x$R$6q>;l!55%lc7NmQar!4n<~^%FZ!0YF|L6Nu_yP<-eUkdFSE!~23JFINYEz7=G;R||xOFa7C3~S@=pk|_Z?Pd+zj&(V<5(e_6GC96$Dgbd8&t9X)lHuKNG3ThA}bj{rA}4$i`+36^DtBHC?#?X&!@^o1*Y|FJiWG>U#9S+vK{VpMIY*>NsBEkg0Z>WSYMPf<uqE?^$Ixt?NUq2xs(hN|FDPA5@noAxo}XXm|oh1PG@&bLJAuc)24y(Pvv8ABLg43T<Nem`#`+lh|=%jB9UDt!o`!!J~F3NRqNv1Ga|+u?OnqiNCq@StPegYedK4LtJ^*D7a8#*qjhGYn(Zvx0v9$;48YBMMHr%qg{HF*>lJ74xbDb<d7;1>I}qdPeHw2f*=LMkX-XsM9oTb`egXtzMCSoX$rO<k!C|Nqp3j30Hkveut%1x;SOCUU&=?EY1Y9oPf-FguO`}DfodE3W!M#xU%eY-xm<cTHQG|1fgu*kTz_Cki7=wmYGmbfP^b59&Slzt9-_$>(6a^=3&^66+CgF4J5BQ5VRF)(rRS*O;n#ld>8d_o$1WfQ&I#4kUx0I#zu%_`+2(4zL5%*h2AoPL1qf6<4t|0ufBAOxtJP?=?#*hvC%%VFN0R%Ua3I?PJEc;b61F|k1&?RAZ(RlrUcZ+$5L)^+-HCCjulG+LSUxDy4z2$H@iIGlUs<`j?80H*Okvzcq(uiYET0&FNKeqOOR@5qiZApAEkU}eowSEAcOeY8e=2em#HC{?j2NK|G^^zALpH-Mf6U%atSJV)(NT_YgUZYr*AyY8YZ3Xx18-LGL+9eX`(fZ(b=%1Ezn<P4bI+cS&HOz|UGT0Q#4A%ksDVLL^CZG;QIZ8$X<7S7qaq){3-)FDlV-9K3_mRKHj@Qx#&9U`a!mzn5v~Jrz+A^3IoZ@#5-4+;5wayN#ZH`}BgGhR}iooY7yZ}E+kOImMIK&K5pB`(e5RZ9vaG_J;x_8`fE{<7BUR4LZS@tN`1QyExtSOSYcZUanN||_QPFzS9P@>vhb#?B@-%nbYzx`G;ZAS@gEQ)`_7pjIrIEoppplURE4GYMsgP+{X-KUOkTkNx4IT%^c3`-%zIb3r?s+IU5S<DbfhE^A|H!Fp>3cd&iMFk>jfTerxf^p1=;fEQUU)AQrTLg(V#kZ4($kN73RxRhLjr+-Zs;WtW^J7zxL5ShVTXArf_XB`_u(*2npd^TIVTDYRFftKSG=)7R<c|IqrV52GAE364i)LlgZ?t@p88;;Y=KhoabdLhK4@ZS~iy@E&N5jen1C_s%sD9+APS*(Y@RO<zV$B*V2{qXFTD21)LNtJd@o|dymPi!wuK@bQgdiu9hiGug3BNSTiQb1fLE&t!6N5fbi9}}J1j>2cO%O*zww7$DOa?S38IdBQ%v?n>^S3&e7x)%hCm0tp!uOpl8U9NV9Q*Ito|Os>y~nzlnl3?pPT98fA<>W=3>ln-l=97~u&yV9EUo}}ai%RdNXeMp%#?V9iD$&0TXBq-ba{j<h3Q<oz%m^y<uZ44=o28^qhE^Uofx;{BOd!O0y>OEINVAh5Y3~9-7JVH?92j?9-sB@UCT%<_kukdA&{Tb`ryhYk<b<(kULnaF`p{qA#i1uMk15h+=lQqyR$}vw;HjeVomCS^p$o7f*}q$Yr%qSgO(TC5f{i46e?xqANe1!$O-;t`z29*_LlNP%Z!}bNg?jK)7pJKPLL!;!ivF)wq@B&FOi^#+foUW{aL(3j+O}lRRjP~BMum~69Mt#qtdEyqc)FwIQne-A_VjXOCyTvbVzF>uqka`H>dK2fa9!PlzEbD=Roj4L&>c$<y0%hQ{N3K#0_`67CgTuTr}bjV&{q)hsocS;Yv6yBP9=m^qU0r&Pegy6g!x3=)SHgo3fZVpnv%=HdY4+g@QUIN(XhoG#<@4j$x+(Xpr!FYUPm<e+o<esFZvxwdF=N(2&vfQvrr1#iDXbK$s|SSlk&8h$HF4A~BX)%`O4)#-OhPXF(f`C-&%}dljn?by?SpRbXMXa|{BXR5H&!11`Lt*~RC$TIq+m;X}*qbEe!3PDH^jhfJX|1bW-mB~))oEKuQ8vYp}#p`@Ve5zm6AegV~%1H<5RBNLHs1k1vZ3N(+$BGN<2)z79Pef%+sN4v3zoB28yQD{}L>AgBOaa#zvwY>D*L>5|#wM5fL)l^LUQv&ZxGD$@3-7pgYL6sn_*T}EG{wHlY$GwiJ@h6D5Zgms(aS_Dhxv@cE^g%UZY7FfIBpXWrw3pHAMctqx8}91rKSt(Y4PkS!z}W4)4D$Xw>U3squ%mFZ1@4&?A&$0*4VeR1#R)iFM=FDS(EWpc2!R`Vwh8-1gHDVo=`0fu9`uQY<<OE1!1t{%l&UiW8xz_-7K(ZYDVpoJ{f%}RtpjfQ<?tc0`AYszh?MC$2vh^K3kEqk4CKF7XcP5Ssa8$m-?@1KxQ+0pqzf<YmruFZ@2m50U=gEy%z3`y`vC}j3qFa%qL1ukK`E)_*JG0SSThW=@s#BFZ6KB~uG)if8Y$g7&|M)bUxP!;R_QHCc}-&ev~5l%DO+-J(IuFtB{ly37XBK^yTAU~-90&8zuV@KMI@O0RIG>j-kyCL(8|0~%>H)^L>XGJy)gh(G3`YI<@f($nhQ~Bk?P$D{&ECV;Ew`d*DKB)9qKE`Ukh6=iK-}qfc=qfD``rxLr^3=;oSz;v>=?$Gjb^&+=FZ*{Wp%lWnJTV2+sN4U4;Ar@k6Jba>WVi9M3k+nnD^g7VhE1{RI-k1CgENXN=q5Tx_IW{AoHFe+Mlgw4}_+RA$`;hDuB*+eev>x1D@(m^}uLINsCXa|ce-fDkNM<`ytquwJHpP=7OisK3uy<Zyd|tjm(lx7_JtEsujFl-C8Za7sWD{O#~T%?bA1g`q;kQa*n_!@XdcE$0x*<adsA*CBut37cr@sp8Q^6ISH<w2?8E5QNcq<-~#lHcgPgR3O!v=hudCBABQCEr-aBgF%Vx)Jz8q(29u(uaqbaRl~L@pJnx6>{P`}LW+a0GHG6Ghs1RFx4c0chB>VgtVGPv0%rw94eM&gO43(EsVubc;~<#~<-Ih3f9JWoCzD#ypO0^3Qt}jQ+>*(hH0JXAHO8%DhoBqBPT_or-tMHppZ9CK;Bw3-p4J3{*!81)D>F*{;(I(_Vd4rBNvE@tczLt=ObOjXqV2p$Vvy>l%tQvgxq(JEb_OI-$RT_NScT3z-|XYIm(Xx+3CH@yLkU;OTx|jHTpv2~HGtb~B3+Og@z^Y@RhmK)E#zA=s)Euq*p0nk{!2*a|D!3N@D_7Xuz?Tn^9qL}QK}MLK21kiFJn!zWKuOG07`?W4uNbWc!lTaT=qJTFZ^@nZfX`hdEI*+;pcGDd_QrzxIjFCD#@v~Ye~7UXW{ise5II{a`#r$4}X=M@VvSm{F*19J6Usu1^Z2%D}mjUh$m_(nNOWn&#JZWvDbNGopUug*2i_SJRdsT4-&D{?RvGS!O?dup&WAd(N^^e*91Xbu3^dk^|xs>{TA!^-eLMC#Mfq+ucQ7U{q-xN*(Vw>qDLbnAS1DwTL*#INlo79sY}PCgZWaw{mNhD)r2tIaRD2Q9qB_-fnrrFQ#>lj_24?~H#k2bk2LbtoE?gOQ>Y`)`9kcM#8t^i+i)Lfdk{L{F7sjhqwc-LSn<M%WXGyPPHkLFs<ON7{bQHjQe64}tR<hmXYMiVK1QeZX!!IsFw%<-U7z|$&pSKL(7k&)i=DlM`fVwEBXj)ka1_d`qSCh>?JOXF>BfgKs*U3p@9uPv;T{YeqRR;4_2nJ6C?6mh1|h;Hbohvnc-3buI(n$zEiS#ks%l6O{@NECpV$yne&Met;5D;B{HtJQ`V{eA*)<nAjh&*;?{Y&$v_DEN@?(j^zy!DfN~*4He%A`W3SQXwGkpXwDxWtvg|>fdjfTdydW6@-hqyT|QL?df>X5|Pnl@9Q_ZSb*<&Z!9jYG5}IrD-XHGl%XwFk4&H65Y10{~m&Rgd?{=M#q43irwf@-2bs{Nr`!%*EEn`_-T(%LoSPbRCB+|1=sghTXS5X6f4gf#7Gbx0QzZpkaQ@N&|^bTyQ^4;gHUC`l*bH4haKGjWCT{99&Jr9RVa`_WM!4bzBj0-dQ<5zN4p8xnesEJroxFRO_*?3*Tj18i47OHwfx+qQOh}9hSS>=n{6)?|z(h01XH~eeJ@?qe`F@WNK`=;DTKtzc8yiop<N6=X^lK(4ffrzxDnbAA=WOi;p!Wa^Brnx}&N@T6asj+${u6(ga&^Ephbpw0NFL1zGp&6dMW#<k4lqoTd$IYQ94DpkuPf19j^b_ozkulo{HrZ2e(0b-Xv-ZH-fpt=H{$U7D(6>xBK%a@xKWZjmNxWn%Hp?WZ7ky+v1kfAX-4i`}Q)C}NS=H~2JIs{upp;l8HbY<p;3K+J1a%hFk+Mr+{t36j(_R@?PYfpr6Pd_*TFeoPsh;DCE_?H+SZyVYs?QaMJYy@B_i{xv7VVXr#*CruGa*&nx>PZ@OdcBrG>VWO6YUW(i8_t?UZ!<cB__^|}GCGGlb`IK?^e<N6b3tt7_Em@&O%^zp%N8m33kOzg(#8`Q?qs?Kpz(E=naf(g>W*;QE%K|o42AW<d%V2(2%AUq3jm(YbnRaHjC~$cQGu9$nJ8{^migK%MkWm^Uk?&>(>`O@s%mI;`fGt{ucXVnwij_&eecbt+XBpL8)50Z7R9y8qxM?F~@f>Y+zJ}5f5oVV&Ex>M%cUkc_SZ`@ivc2}-{z(`-#sZIOTs36h(7}~JaaZIM?SpZpxd<E+q3X2mIA@d;WWW(Tg<HZ>G`AcB3rWfEPm!|dU$lTsN#dx(4;Lv?%P|qf<0_8#-i^X#{6pJ5JXFk)L@7SlM$(cLSN3e)^cp=theGI(;6PisVN^!t6NC&f-{#;hA{=`|Jd#8+K1p^+O7pf?Igz2VVR||r@rG7i^RPjPODz;TktV~559B2+E3IZlMK8!A-$>8>d@_~EGn63>c?CIoq>oh+&?*7=lAVM}m5YV<dL^U>luVujk_3yZ58u$TAXYrB_TL)$F81<9rwP^HK2Y~Y<+3Rim6S~Pdv{q}uBq7cDaRtx0)%k1jP=RWcdW@+{?$N9BIP3#j)zS>q2sS6rQ|}deXpQNNXOf!_}p57XT*;LW`>>A5+4>(@?>~juMsR@)7zsb!bVqqYtWwI-#p-!{Q$$5lQTCOE+0XD$(s*N58ssO^uiIRhmb6*<M2SpA%FZjNWO*zJ2W{Ri1LS`zJt(N94f58?r!Q{@6^eXEDVFKgz4n%tiYbue?37r_5{=jaV>EF|2V>4cZovyY=dN;m~;qfn>y>`G;GB3-sqwxXjx1NWC+MUf^L)O4-kp=>w3*tcPX=hT=K(`o}fvG>%*fGP-+qh32o9o)Te7=c#WaYeMCSy8Bf<#tU4TuF(^T7ze~8E;Y$-YDbr020hR}jT*T0amA6f82D_WO?un37l9ENSu6c(z@ePteZOZ!9E*T2oM8#s%aY-EM>6WGSU*LEU%n>&^zy$Ai|C;usPfSVRCrzSx6RzbEr6BKzF(P;9Rs%)cw5IIQAT4%a9$lF?^KZKDXGxR&EEi-Uq*rS+%(s=b`wFX5a2YW#<$i<8M#{5FkRx&=M&1DPZZ$O{cFNQbLOnnH@TVT1<vBM!qF{di8bGt|CNypV>^CH{h6HP0oj$!a#p*_Q6st9L_qNg0J*dHs|Bji4FuoI*m(36k(N;!<eNk_6+95~X(Lxg@z8z_~9pNS{;X8^=R?LvcxQp<)&1U?2ke?gYL8??iJ29m?h0os!13`>$AN+$@H39t(Q%4w^2oj|so?7+o5~~J!oNwOjdlh`VSO7<mm{$xJFjD0FXrr|<#Fg?9vtfZg#mFFmHR{(HBjA@+|6`<8@~A>jq!nzVqoT>xqw|6<AEs7d0r{|V8JrUb1hp-go;3xA6<m!8WGyxj2P{c;XsED@e~p~wzYGupfkE+b@b$;ygk~*L@Dk8VdA4-jEMwTC5e2bBgaL^D83V^qk?e0020cY%VCh~C@^-(-EMU5!%GO0nQRe|YW6lSrBb4NpY7HB`gt8jW+2kh?8+oAw{6?{&>eUoRm$o}bHszR<bnxCco9?rU8o*IbJ2GT~c5P1X2+`RmCc6MS;NXM+x0=$()1bcyeDKN_;#NPm5n_05X`?ZEM&aYq38S%9?@hN>&Ywg0NKrG7Z=jQR+UUq5VJx6_BfpIo{J}G5rm6<?i||qwXAi<>&H`bn^6R5A*}l!}-lkBPBq0!M><x$yU;Vn3#05rH*3?YY!|)K>mC)rhRG5BA^oE7u|KEykfIvio*oXrjEpqoc7`C^<hWoDJ6SAZIxdyaFH{IEoR?Z@qPFh|v+Q>O-n}YUSLA|8w<*+7~c={>qG*fh;Qv#4eL=A0|lH&LoID<|dfi5#rBfX`&b3bd%?~X4CK1(@QQvO#o|Ea}AZ~ki7dT%*j`Uw5UM`DEq63FnEk+NBobV-&AiM!%9axof*E<hMhN06a9SfA4_SWnbOj>kKs90m{uA)C8206)c*GDvPz4haIW4(il==FaybAFz);b%kB++<}f-<xVg`bS)DCRW78n(n*-a)r41Hs9Y(CdCf9OoRY^a*4rPR;tMk#rz2oW5=cl6DL-8$c%pzn&-VgaUZQ24^}8D+loRspWCBow<J*w+0o@4(`9otfp>2>2jo%0y8n(2Y|A!nc$|?sUjB&-&a*3I+YUsv4z;^$L;9{}kVO$q1wgKvhoESkMi#BZl%mR>z2{sta!UKXa2rT~j_n+xj`ML?TPUCHK90AWUIH55LO;t0VYF#C}d(+O8-jX&2>%LJ40fY!1ivfZGWdX_)(a@kUT_wZFHwYg~O}!%#ZC>6G)SP^vS5op(>Z~vNtmb>6p*ymM%_foZWD$pcEQ#LYXdQlBL|1d$90c`fqc#|wZOBrj7<v#mWblBn*s0RLf9Mjzg(i*;27NF(WY|ED!yrC@m=HVmvM{}4fQV=4^T4o(55yukpT}}I98O~nxN3+5%?4=xq|@PJp$W55WsVJwj0px<Mh5iZHz3_W8Zu~GW$pYvkogL#mwRLp^juO)X>9F17>VoV_t>||9ZnzfXe9-0^e2kh*KU<24^XrR1984-vwqGl^kP*v&P|B;Z0bahHEWLyf`@>WY7AJc#dl;Z`8?Ela6Ff+`R&6sZD#z+ak9UGNfH!Lr|mZHT(~X|n82Yx$9Ht>N17mzwh&DL{EC06gsT`S$Uo6n#-s-bjF)hMg3+0ngb_e95($cjEMTkzg@@(X*!JKffer-lV={DjNOv(<zO$BkD1O_1Hf*b^yI_N{<x)~sV0OcSgNKiY&4%x=Yk{OJ0&UWOrpdC2^?*9u_T%ZWzY-KbQJrXOMRcW&?0+OnM@%MIRCp*hBSG=n-Gh-u-2jHJ2nQp!ymV}FCu+C+Hd-_D`sP=VMN~uMp(0*(k{Uc8B`YZY;vte*>M%n<oI}!W2TF_UkO)Z_3l0e?48VZ}7yz&UK#&F+3=ks2oJ*nPL3JsmH2F5a$Y(HbxpYq`6m}m_(*00U8r7I!ZNf2;v0?cKC1d&hjgM?LITY#gc-mLcY`%j6Mf+L|6%ahy0sGL+j9AVG^PddopR@Vjs0@t^X<>nrSq^434+)CrQ2b^$OoHN7Tcrd)M3h%*zk%MbQL7Pc-jc^Ap5*oemuE@V81K$lNfg7cj3nuFyuDQ>vqrQtl`2}cbItACusMIn*js3Hr;SuyBnwoU+;`L)iK^D-M1v8aa8|I2u3bvkv(=l<UxQ_{jV~FWa(@Q%cVxWg?zNsSVf1F_&8@xNzef5Fjma$0fRQ5(^NP+r$;)d0KN5M?N5cy0y_SzM<0ero<iKkav4fzSlsrCWZn-qG?I;`M#=5GbTCd7>7#xlQrF_sr;pnmA{v<SS5YCFFUCPI+NSIuqRGi%4m=|c7@>1F8s6r`wUpJ3739{(%!#XoLDU?~cObIX0MduGrO~-?Uht6)Kg(pMMn~-(45ppkNQu<E+?CyM>GXEHK?k;k7oR;Z0zQ>O}kF3e})<Ngk*^Dk>_j67<+3QJu-MzD2d$Hq#ZrAlb7Aa&x1PTa5Ah*+<A}{Q0`o@jTjvef6{uEL=`h&hLn;Wt=rL3^VlJy$F9#QFPMCQ5moXT`CO+v64h(zrSDHpc14HumY6YYR2{kBfXrf|)<rlzD?U89O&J3)_0mA*TjzIfpuOWRKxPoxX7@xo|4NfP(v&gRmj_SH`-M>G$z3TR(9U3h&EVp8uhOXj2{mPq!aidSCg_dD8zvaQu)BBJRn)PEMT{_v*N8+dR*03ApGOMybVv24(7lZ`E8P{DIZ2QC*hX)l@Rx4SfG(9XK{Oen0>K81K_`}b(Pu@Fr&53TTRH&|RAKb(Bcs7LS&#2IDh8aCK@=;pI8nYF4%sxe7PmZ*gWAqb$E{DzJ*Xgg9hOR~adi6-*$=z5-Ge>IZnTc?2aXqtrYajeAT$DYa;pIV}$L~zZMVR$9N<*l}34*HC`{Fc3CJZHSeTw@knbg(0L^Old{v78s`gKO8Ea_|GY$eP=W2+G*6*__?|++^jJ-o6jI<zlfkgzCB-Sw1WB$xHMnDNU(R<byM^*R5TV@<Dd4l?o*SJHIq+W=Qu05qtm}<${0#lmZ|~yU49uJm<1I2^lAv3OZ*mvc^cU#0oQLIgxZ{=lu|Ij`N(P-kTN29h*-!U2m^^kvV2&_9DZ`ni;pV-l*qfN6E4>V&fZ0k?tSizSFRoH=8{x7mMtD{UX5SsE)b14wI6o6nObPn*eh#02mx7lSyO}c{ohNFpm$^0ZJ4K&ji#+H6B(0Aq0s9#u!o{Fak0H03ZOZp;9@Eqt@v$)0E7lc%i4*Gk0LP4z-F0{LBFX)EVkx3McTpMwZxOzu`(B_YHp*$R`KHQ54>V)U)iiaLGGfFc*7;NItL+ARkh=7PjY5uzyZ0Bbah9swc1mW4)i})vtD$JwD#{C&iEzf=yfl1?eU>N?f=mN#L|2NJOuxCIizD*lQuc4;sg^g4(imOBvOI3=9IhW|X*T38Hasvtz|M+GTw|Ew%xfC-M*pBV04>T9Pm&#ip5oPVdl0a7Jq-^i|EYaYj+rbF?5hLn>txQ2x;3qK0!YX!UPVgLV4FQHp*)cvhd^ZIliXdxl4lS#YwF#_Z3y|9QA)Cm2$Ixbh4*LCV%X_Y~q*WT7bWZ{R>dE8OjM|CF~nDT!h>?OKNesE)(9+IPVxyd8bh{>fu$QC^-I5lsb%<j1&@mo;FlFz}5aQlx_zs4ueaIpG6&H{I%UV1^h_=_zG6t*_2JLslZXpnz!Ja1I(?Y;8w#6h!KlEUqwsY`}c5mud8IW0Tk;U(2KR+(kYRSG7uuSKF^IY%%-oj1t(aK+!t~9hmreldD({N>Sdv6SX_X%IZaSFn@|=nhNsXR1{XR6?KK~f_yzl2OI_kNh1f)e0lu@?+(F1((?B2u7uAIj#KJAo6b@zzELrCjvwt*&DTSat5OZ5_er#VAwjLM&TSV@H-?&@^17iU@BPc<7&ZXTa7dvQr!^Jc;)_%95H^8IZMl<2R4_G;3Dud>zm+LiAv9%eQyKD+@cm4><q%c-SUn4MZNIoJ1U{}XJr(3%d0kUYa>{3#woL!>4Eb@UXV^Qn!+m+ZNu@u(7xW7^a$SvBIvFIaXb?@>5)9fogSPso!(X(OxM01HWa}CbngO_aLTrc>(6rV7;F)9Hz;2-h?MH2hm#D$2z}0hQX2gybt_dD1_Hds%rm6qco?n12DP?q!)Z{SO)p{x6*((S&JsTRFp6v=L(e;vmL2}pu@&z*d1J^+AqVb@${jLOv{V5tCtB356(a-dmU{4ujz<)<$ilVMyzARL|Ixg39ORF|VazYWGPP=|Z-yw;_j0FwAs14g=-CYhuPv6djCDjqzSzXVgn`9zT&8^Yj1@<KJO?Y^^z`&VH1U|pOMp`$fnjGgDbW*)h67Qo7EKjSAL~w{m=zBe%3rZ2LGt(8xU|g5|{JsoK*g5h|MB(X^PFkVgt)>u-0&pmz3MaQA4B*)11?9(`Ow8Yh1_uwc(%FP-;V0HHgJJffp?h<n#VGCLf&JB&l1U0N>@R_Sh!0rW7;~hQSaBc%l=U|kPoG%|`?t~uF*1;Wny}E}#v2Am9+II_U90nhAn?QA?1`nq2^32J*`_q0E=%y=|B3CErP^RgzjUol_Z<rf>71P<mcZ0TN6V<h4Yb~?_yWN;H9|2?0z>mfYVZQOm3BNq(;cJQ-q+Z(L0mZ48*>_|dk7gCpLA@4kAi=6u4dlbfd6>fw}Bw)`l&LK-zWjjf)3$L5_TjDLf6>dvMm|7WbRN|U<hLV+40kO8*y}Js<#g?{?5ti{z27RGpFyF3iN5mI|?($LOuP(9#@Y%in=TiNA-AoKsHfeQoU>{4I1JB3AjBm{S7_faOs<Wwhydxovb@^i!0oe4Q-MxyWsf_h8pN8H~ZRx`L=VQ>z;uYGph^0<hJkka;B3eHQx?3U-EP9h6<-%Yt&RTPlanf#}VjvejGTztMoKWj_p*h+$OBCG>ou(ji;~=`-J^FvvZ_}>qhT>+qx$d>%G-MWP-kN!0yEXKxB^iwIfqr%vN9JQ<*f7_c$vH5=@{<U~^ET4Xh6R<iM;82fs6Q?G?R-c8Wl);2``{vWychc(3H)3wH-bZ8+<<YV3${Ln>U`p5spun$~lLO(nPf>FJ+|r4J{1<htjHIsjls2rq%-`?kt5m#S9=+YBG*hBr(Gyh)gwKsJ(^5K~qUTxOxq-L_MP{U~*zI<$d!@vx<}O_xP&+}6oYs@B1Nqjg5OA;!*wY@H(F?($TuKzBEnIW2(cWy2A*3oV=Bc#K9FyQG=33SZ1bZ#b5Em_oZW__?kjb=||URT?bLCb%LA?-Nr?@<mC;GPn~7frFfEB_uWuj5%%6Dp(!4@p*BHN*r75c`lEsGR5^u#?0kzSKAJ;!r%|;vGK=g=3vJ$itryrKa#)j{Yamouyc}wp-W(Zw`J+^Ir-Vf1>=&wUs7YFT|2>*rZU*D^aZDJ@m+LJeVJgd5_6|*?BQHw7is0x)Q^G6B-;}sc)dGz^~rYZR(GIBJoQ>xgJQgE3Vcox2v1uqjzghbHb4t%PvE@Js+VemBF&>bDhBS8v)ai;8wD&%c-dFW*p2i^e;X6d2-yv%`f34VQ_h4r>hwcJG+|TONd?#9%8x$quj@qfI@FWBH><h?b1Z%MGJVX#3flS2ZwiYW@FZ->upTK(@1%=-q2R8B^uPDPUiWiC5-1_R^xk0SWx;OL@tG)})CRXgzSrNxYs)R~%zed4ZJ7~4hJA_18pDaLLW2gT<<vT&69`2zmiP1n8f}7wU|Q+zDnlqa&xXojr)?1tM}Oc!1L4kMw45p9Qjg2^1mx}H=?An65lCbUS@r0R%Z7n1Ofx>vZY4`K6GHqZi1S0h5>lCo7+^r+TirQieK3GQv~3dKOt_;JB!}`Qjo=<6+>P_zL;*vkw#`>CWe<;Spba3p1epbz1HGoelgb)mE+k>9BL%i#*I@Ii=xt5tWCI)g9uI!JwHu}`9`}3Z3PfOplWgtK*IuN)X6XUKeqllP^Rw8l$u3-kH9z6<i;E-j#0gHe>8y`5&L{bA5VDvu&;+W+Tuz)$kVqsESSu3KVmC<B7-@a)FC(GYnmI!3UX%aRVhwnBnbr-)m?^da-_HR-P^QEdQiAGtPY1h!<Zm0I*<B$;?X+PAUkFe)PGpX0UrJaJ9>gGI%wth)o8w%zw&eRWbRN|uVtNb_Ed--1xjU?M6R{o@m31*B33J*cUua3#<bYd8qn-$~<dt@ddo8^jQ>jep8DlHTmdGs=;WosJMvqGT_VC^iUObPBdtSEc+_-`Wp)72>3td4R39Q((NCGge?Gx(Up#o#NwN``<ZsE^FGIrCJ{HO3T+F7<$WHr5#8$di-co!m7B<-4ht}8UJ9D~5Xv+^9;rZ~;olqk^%3nm=GVuRx&7>Oi)UEFreIBs5;Gc|XIznw9Rai$yf5Pu|=hGl>yEUX=!$%Sfv{~tTygymuEtlPf-4fMHm8QFjwz>sp{`YIFE6umw396be$sGK?IR(45B(VPeqoTPS2KPsDzNt#p!b7v80-E@WDqxPC^kNqK1{O0s$!B-IYmnBboH&4DBSS;o&Me!;NmuCm5RlE$x+NfI#ZodH0r>)hG)BIoP*Se)LF;eQ`+y(aSxOhrW$EmmZYw#P=ev_?TLL9-&1XOK7Sy+tY<TWPo8C5_>!C4xP8ML-vxil%f7>k}v10}>pgK7<GN1drUI5O;rgDE=uU33sHRNg8>7!^pCWQ5I73!p09aBK?-7=D-?{NA;poa4|r^ahN=r95eiQ;L3ZQ)F2kn26tuJ!NC@NZo86sDN@zPKqRhoRG-$ri>nbLwHN3rxpeyKHB~1L(D3hY91Rji2S<-5u&zL2I=djcd$*Xg<Jgo<q%r%QQMRniis{OenN0&6e?+KqWR#&h=5)U_!<Vp8qs`KHi~4ga3a49D#X$I!;AhS4iq^>{t!Z@*bO%vs1(N-1}>AlZ!o*Ht>YS&+AfuwNmKz)W1@0RXxJv#dOMVQJ=%eTc%?USt+Vui%X|it6-8_kVdl5H9+kyT|J73r`Vl<74*~T<4)Kj6fGSrOV878QY|gGz``S}fteBi@>jW^PYyt#mLXKwpp95D~^dalWfzneMcf;)Gi;o(P3VMg)1=CIk{rzEnl9`_qvW^nHx(B|O0vAZ}XK}>G@YX|V3AAi|Q0ZBnRs(hNQs*_Am&*J`4IurX1V`EVHH4`*IY7EW4-mg;?I`&J4<1k@K!DRBX`j7@EIBH$qmf!ek<G_bI3{!<`}g)c%Gn`oe`km#>2ngdHY=gm*q%1*K74!aw?1}Q<KjoAjmuJ^J=7HK<#<jRR%rdhS!+cy(Por<@xCnyGDnuH&HkI;3PmcGo$XQUq4Shdc+kNTy2B%awD>$h{Y1CN{FAsQ!@06}Jm=dB{GTS2<9gKSG9Zd2Y@zHugP<VJzw83HtqB?%C6#=K&AEcX3NG5quw6^{VLzg9r{i|LT7>-<$r{qgQuCfNcFyZIwAC@Fp>?jP;ffLnKv-beS4dUD2Hd^@pm`4rXfGV;CBmvj2rb1W)8`xQmcMP&wQl+6TLu5D;y^e|3-ZY<`+wucSDipFxqMT<{@CAF68V*Li%yH|D<XJ#Gy752OH!u=J`S-42fzFrp?b6d_Z*pctY&+<Y;fhs5f;`IJo5d0(S$Bv9@hX;&N+nc8Mw=yy|ZEgBeMh4cM*<{nVNG~TYMdmuf`T<onHs~*b~e!o)Yh`O*B?RsiiAlwhE-|zm1>f8%VXEK4WfPj-C$RT$|=M%4nE-9e^0VfD2NO4KH4h;)uA;<goma7KZqP^~CyyVEcOJ6lavO9pZ+9!G0MRcF|S^4^M?B;F3_oIw9OyXM8Q_s7muyoHW;M2nzB-hF8w)KL!`_1Z|4^$y77w?&l!`Doim>8Xh^nn9`8h@Bk!nUz+VSMA?N=w?K$kQ^4?Nu=dUl-b*EU&5R;%Qt_DLP|`Vbl9FY{iUw}WIAJ9IJa~}#5`W8tYZ0VDG^atC++glNEzxL6+X?((hmm@@hIjK^rYluC-`hy5+-x#81P!-uI7oJ*QQ<*Xr|9iOfd*F?r81pdluB?LDZ=CrhBs<V$xUXtsiWJ0E!VO$1>J-P?SM83d$=K?=(@h*BkN#kD}YTOb5%0}BJxH7MO*dhNy*qYicW^cY9%9QziHoCp-e_I$|0t6n@lbugGQ{$$qV|5euZ4TW;PPH9Ssyx&FGQELe3spr*nwpOkBi%Twt3&za@Fk6X__nBRR7&Vm&fcYIy>`#?2tzO1XJ<!LO64AZJov@fZ%2=yQ+Xj2RdM$XYQah~X+YMb`4y2r4wU3KQMX_J{w^g7`H<`~xRUVLGW-5V#&M&!KQTls@b$3u78$rW29JYJ-keL1o`%fhS+{3d}m`3Q`=p#B@}Q4{~V_SZ>;+%h?(0+S)4%-mbeFpCt=YQssS?ioS%D|3XhK{~A%4Zmn9Au?(OrE2AmO!bR_uEEKS0^As_&aL5TU-D(s@f@+pX#%TazdH{}LVNEO@RQo@gK)c9g0G4n6MU|!JFVs0b{9}q&-<?Jm^Ui=Rs2*3Vow|~;J#a9QS+#I5UGY$?<{{Nm!N9+2yXx56?^Y5@Z>fBVoCy|4Ls2C9G;V7bGI_G+*@M(n97Jtfk)FljH_C3T<5v%GtfpSUzbQAY?<3CQc{8W}gh<|OKnip578k+2oT1;s8g!RM)6po2#85`hYPkWrO65kTg;(O5LITxU(71y*lC0=_u#cAiv`O{N4QV4DU&`@dJJvZhs=R#{4i#UiRxx0_O(QbvLZ{J53@F^_&|!|?Q}`kBLkZK9F<)&v5zJS!ML?@vA~hI4XPA1e`IcEEU@mBUvC_pvfpId`eTWhfL~tc8wjTQ}+;{ZJs6<Am?m(6l$rYqfFB5i3tJyXe_@&euw=*f-J@tiie_+#XQEKl3xrsE*4)4#}=khNTu#SIG9|Qo?R7yMENdS#N(7urAfkRKuUP=e$lE-qzTj*8WzKC%*<nFKWXZxCIU|8GH)q-K|kr{0?+(Dl1NmZhj;iB@KM(`~Plo(FYTwW8dFL#HVhFH;KlN7p6jl|sN;f>&jJGc)~t5a%)_||8QCuLc7|Bk~eZe8%cLQoPHs3v5<A|qQiztbe%SEw+Mc(K95Q_m&CsuVi5!Zsux;`y8hm^dbt@^p6=EA3MA+JdKNiB8Bf9P6?GXbj17bC19T{Y#vORO-@~x_p-&-U=_)3fiKs_@$`fp~Da>E(KkbScsOzjB@c6mIKu$rq>>K44>dxFqWMIrjSiW8VD)x1I{7o+^r&P0@tMgOyJN=){Zz>-TszeA=)F7>9-l?=yc!&TE=6s-?G<BuYqA5Qcf|oFA|BzNbH4c`=XT0y0h#TiKJ+*B9j->35o#};0eO<o*qz+2LvKL#v0=jbu$uTiliHVb2#Wb2c@=%6ylHek)35_FBWlJwucq@U#9F^!b^BSm7GwhSR#!|X#8L(mBt2(BD<^d%jr~zE&d(Mvxg94=UCaw8y1#e_fM>Z2^TU<HfjbTZ;QMC_-ihp9>zlpMG(p83%mx0nU5D>UWOfZhJz^<Bko0ET!5mgJi52H<bVG%Lr|Z2gx74`w=m^ZB2zxV4n~o^c!8)mV{4=m8##n?po2|I@zxFp>DxTbff094d>uGbqM45p%mi%5Nc3>0VM6}KBVkNQSpVVpl%!y#yr00FrG~0ApUa)w^MLB_JZUdLg2eBOz+ILAgOTIzX1|u8(q=tlW=LQ@ao`^?=!5AanNq3C?Z^xKgRp{VGtxd>4*Bt_eX%(MS|ja;A=~qe&ag7_LDAj;XATcp0;~O=PyUqWqC&_)!e>^>6$jVqOQ`qz8MC-(eQ+4ug!b*rabFFGyw(z6Y_#FMe58fgT|We)Z*b|VC-wP%b^m!pE@D(@Qbu^Tdz`iF2<ohNvIU5u2>3yqcu1Y~L&&JV$ibou$4V(muhN-B+MVIzUg_R2=I_W*){k3tfTHJe62j+eq3SypY;XU%x5;&x_!1#DI3oJ8`eOO4XDLiAr=CeUmb6eS0<Hb7mhUM`lyGF9#@KxaAK?O&9AhSOB4P2gMEMgLdw}!@ujMnRaYDqbLM*}eDj30C*iUVI{C;g)PV_#<xk9Y~p|_9_mDxTzMA4hgAWpjz!frP%rjYKmV<SP(Ckk{kA9*BDtd7lyrZR2=tApN{I1oO88+{f|DT~U0&c13BXi7^Y%WZ(>ZB~A2{x@;AzXEn#sdhNvCeDVRnH0wNF15ZgLoC<<_z-PKzbT8|L!^@%j^_{0TW1VpY?xag0;aW_l-BlV?C0;O4<6aD(s@A+t?|s}Z@}PCV?erl!C@kIrrE>Of^+|&kqHhtrHzIjI<Y^(CXFzuYt_y7PPL8|p0hxNY52n=Mt#=tjZDZ*UOq%r$>&;%T<bKU0z--XAp-$7eL`zB<3~!%DB-Y>+Em$hERh0R*F$pg8x=83qK05hoWfR1oTH$Chpr;90~tgG&kjTbrB??r*RvwDC9YkFYN-SlYkGD52qVq`*|3fWORo+=v(_E^XXg5;^*v-UIJqy=@la=N&M;f*|1qpREDLsAIUd%vHy~;P?rZ5WHyoTNsT6NbwUr40XK0YC{jz!tQYwioG3&BVp$4+&38(0HMhc~PjsYZeIj9<-=(FgQ8F4P)`#}AUTWH*CWa0-SCetH)itM*eEX4v7uq!s1H%lZ@5v#2o2!@OjUh-is-jz1k`-BVuJI5ClF*gXK76jx45def;M6b<Sb6SdKY-PxcAspwbJg1Kc`KoGgw=-;XC#Z7<4;Y@s+@m_vMoO(lfcKm~LlHN%J>B)mPuqFIpbLjRmRB@cR*tKgf#+|ns_!<%xE;)>K8^{+ne{?<Va~=Eo)SkPK`*9)iw^sl0k3<8x!RtnBHjC8_$?b&(nkevI9t&9pRlU2WUD0|`LawEZi0eQ4D&+ZrX3&jylj!mfLF-2qJ2GBu}*wUS@&rXua?L%azE{jd~lfkSR>xBo}nm6t(IZ@XyFd`)wS%nvg6OyBQ>wJ0CI!$s1IY_9VNC|zS|bV7Kuh^aW33g01vP(073}@a(TORfg~mztB_ky>{(Okg(S9C*!%3>5CF`Z8=CCT4$K7?_ln*$@cY)-+zP*zj+2yAsyA0ztTbr7x$EZ175iNVsxcuMJidFVfkzV}`9{|>)E~NrVuVWWY!V{ng7D4$&CnPJYUgYh?gin}pes3x8c${}muRg;ET$U8v}THF>ra?QTIq(@YmpXW!znT&rEhH<F)Y9NMeJ$bhskjQ7fm}cD7L~9WPR(bF@qHR%mXMFQKARSrPbnZwfzqpWk&J|tt1m^!Wox0e8H0#X`<jCW&-aYrB%i9go*!auzKxRC!muOAQe2Z3n;kK+KOA8l$pi>O?}~4g2#|Xm>s(6or(5_t)fHO0iSz<u0h?n8`A+XMg&Jhq0n~V?M0dGs02Kcsj>LcPhx+&I)ILtQN}q=I16-e#%f;pXXtnfBqjbdU*MGOH}~vtiG?&n+t~%h_n+LLtv|)#oCJsbo)J+8`UFVC|2$DfadP776Aj}KfoxSMk`tqh`hf3Q`a*8Gr!V&zidL3N`W%=)+EicAGCS*2`W8_BruO(MpY8A-ffC;+gcYmn4HP>O^{j>PLx~S5(?(VIXLYr(#o<>69F^?tLIXn(7QAROW;A}=CG%Zi^G-QB4CD)~1RevbhBth`1$Kg94xdVL$QL<&N#NIl$rWED@PZktJ}#RaR^tY6()se$bnk3L-$IrbP}MNPOV}4|G7QN%ne2ZEzFOG`eNX}`*aWp@oBvk|EET6lpQ9}@&1j_O$r9uy)aBf3Ppva|O3%5u0(b_5cC4HO-DrN7Y%#qazit~RCWxuZoUbv*dXXo>_yw`-qRBebaWGSfIZSN>CX&D%p``Rp562H}sM?tTR_-)ShLE5jekc6~n7ao6c<h=n%#!o(kL|;kPu=J|*>D#?eMh?Lfg;dG^n?ERuCukNa@VjS&sXJsHNaJ91{nWuzJaV`5(?<SfrRSI)nmg@jCu+Yg>|kh9HB5fLoLBZgNX1wkVaKr#6MKRyL{pIIJ|+Ot!zYf6Kx-^CFr}9l=k4!)jghkY{dq|cT=i@RRz8=rs2)8S$CQFS4I7o$MML(JpC)W%LStLOdH3Mpf*2h2qBH)t)?T&p;C3=Xsw$Arxrk$31S(w7cP@3#KWKZpA$JQE~bB*fz*$)pRc|eh;=#i^Boi(6$(`&t#l0+^xMoOog++uZCJ^MWN4FF3b%1E&{SAtL{$1PC(*cA2~Qx3sq6S{yEPLGp3F|$*M}%RdJl7^bm)4`vWjp`Y1sTi=suoBP}0P4vGC~kVT#Bve=Da?<b>dGce)v_AUGwK2Q8zF{*##Otu04bDtpS#z9Xx7$+ot-4Ozj~XLg-$l_C*p2!Ll1y{5uxtHcI44$HK#Axu-Y*qw;{gvBoDE)-M6^M23-<X&Z!e8m<tPjV3`3%}ce?i{v{+r(+yLE03Nv!6fp#WdlZ2`}%G?@4-IAYVuk@RWtIZxP}%*5Gnu$Z(ST1UoDV(yzW|_!<2rFs@iV<0yw5!;Dzhp8#}bO4`bRS?T8b(ev3<+KcgaPai)2P_cffNQr7A$Rx%xkUUfkAS>g)rFTX6@T@R5KCE&B42hYMwHR@5c;(<W^G;2IaAi5!7eC1XytoZ(B_NZOx}|1aVF&6DU~$Tu0SbH%hAfe6oF{auOU{j?8UA&ZjOSmNgJVSj_CC?}E)LU=Mch?hxSk;IM_RkS!<wx80lz`S;B6n0u`r;(3{GwB$a2@sC&cbpIQ2&Zf<VMpOA=gQ7b>`}A|)ZqC-8AtueB`L^36ip{8eD01j)&WAnEy&Pw1u7^27s*^@d^%ArtWaFrMJ7ApT)?;QZnI23*Tv7c;K4TWR@Sn<tOj13zu(OSHJ#tXj0xO-PeVq-xf{DZi4v6?|2qOe|j|4r6=f6YI4&pgwi??i}Q_JH$K#tM)Pb2BD=_+isE8&{3VJFBYX`l#L#h0pBmeWyMJkhb}>nSg-xb`0cK)a*?S}S4#_+bP!Qkx8h)x0(OE>AUlfmd<zXSFV6Jj6cjI^b7!ghbbui6b0Z@N65fHgg)AylgN85C_h5$9)3gHR8(_rvF)J2&h1-?0i$km<7pc2EQIfG3(H|~_VDV@CQUdT!jjakfuptA$%gw`_t2exl=gMW#2~poo`S!f1ox^ol>cu1?sd#Q6f))K%VD}fxm&HBLA`J-y=fA%J7!H}m1x=IKel;051u-IE^Eh4ZxcFZOjhkzUI9YW8JT}cRsRmV&*+%zfx2AKG_b?wuA1BjkP|7PAZ(GOpSPm~6BZ=$G*ls!v`eW6Ey*snj27<20u0jb_*L#xFl)X0Hn9~|YZ~5`^BwtsKMskkFn*{pWZ&9G3MUmnD8P4Pz8#_%@jslSA7H0n+GPZ%TK|)vMGqCgFljWF3FXZXdM{xMI%Xhk>a1J8hPr!DtE-(nCRZE{L^MW0ms9Ql4<LGQab(QeJe<1Cs6bL*g6|7njKkmX~tnDb~X++Gj%$$aDJR%*%0iyp<tXi9f0g}0KeYSktCF3L>OkMnNhqwC(NlpWue=OxB@?y(~LyVzdHW3x^C4Y+benQ>Y(2e|cnAbj3pcOB56Mwk?c+zbF635QRl#}}+ea!%NIEw}(1ZxZz9{A^p!TSHuZ=nl~g9Oq`&k~l84~!|gwfFGvH-?T5E5q5muLEkxS@lMinYD>Kqijf3lrEd~1_RRH1r*WWxgxS5Hs}u5xQ(F7I>v$lSbX+EDwWNjNqny4v1+EowXMR@$mwVUD_k@pdLlj2Jw78OZfz6xp&~4dvno7y39ohg>M%fyU2V3J^O)%ARosV0GVH<5zm6FL^<g9-+Kd-Q2fNuyD=3O4nkI?3VPR<!9VN<2>>!_)w;jZ`iUgy#{fN^5|8Ukzm$HWz9#Z+@^KrN6$9}RFg0+L{356uX=TEV9uls?WfAqhgp8_Td7jc()OO=$OPS~t`?`Ri*3A{t4U|uDC%MwZ&r5t<<>Q*bddgv}<R>?Qt;*e&WOkKl5i&SgaEX#a4gL8NW`Ae@0UaD<_+RzbVsB?5ww2W<<h)g%iO2P3Ib<DsC>L5ukE5QO#0Pa!nUcbG;fdd5sdiMcd5Fd@aK?j7!g$ITKP7b#oy*zXy4W66*b|{(PEEIRwk^jthb}}4mGZprBe<eb^44uaG3x;ZE2XIZq{?M0mm#Wn{&vfj6=ck%Mz#ldj74}lH6fAWO5@w&u!?6F`+rKeKx_>sW5#mgwB-sq-TJN+cW$gzZn>fk&bq7`$z8<QI*ZFPvl>wyJAmlcM%UnX}uAzgF!WTKLLWvN$^q>I8M`xDKzcSJeL*>zVX^|`ECn|HJvdpKc-apI`R5KoR`cz99N_>dJDSOeEc8xMU<`(>Y0~rvz=fHx<2mS#3Dd;8X=0(MKg5qo25>-`qjQiU|QhHjOkv^$&x$^=;4+FSaO3I@J?;=6C9x6JoVs_T)n>SBF1S!JRGWlzCFh+*0CPSb3%><l-h-GCOE+7Q*a%?6MC(92a9uD<?DgtFgD-bbvYOIT{y)G#Qra7<@RefE)$u2J7ksgd+Doz)~LbS6WSD#E|CN)cdk8c=$NsQUG!+6uo5lyFo6!NY#HUfUkhS^ip7NK*laXTs<2ZxYV1268-!gKJ`^8P`#peS7m{1g2g@xq+}AxIUH{-}~7U;m4i91`>zN3|yhgTy1wcmyz7Unvu$O;sK+ek*OoteF3907H^ChM~9&;BvT^N&*%rdad8)RETVZ#p^G?O?p^vXT2Xy(Hrwu#^=q278LXI64Z-cN##T!|5dY9w}PtGs+^g`7hxUX5VG@H&u2BF2gpW#Ru$bBO)pUrh$UU2Jt!p1BNA&Ueyuc~DBs|s&46*Bfpg;n9OoEXdX?uoU4+#E&bThw=!j0YUczb`eP5(4Lqr)1!{>&D<-S<$yyFHf5i<QiK>DWE%KZl+L%|eZtGvDn5j1pPt4S6Sb^e+BQ$eids8w^%yvBHbh2aZUh0(=yK0%7{*rXVsjEwgFc0>62y7xV9o~$%8Lp}V3div4Z@e1|EWf<jZr6R*t%_dj4OkR{oQ9)|sEm_)U{U=aKaF_WQ6nqol%NF6v(Bs&551dlVO4_y9Z8*v}o{;AWJj1k?hf!D`lRY*C)iU+4P@v%V9AcHWpSQy3qymmOhC6i>7$Z%70P+2#CGi>AEQ)@SkOJ0VwH|d;V*=oL#$_&Ipmxo;c{TjCxFKoIdT1>Ool@4UpKd&O!SwW~t!Xft#(J9DLGj9D!epz*cWIj^sAa=-9HstGXEMHZdHwooa$OM?(cVa&uGiGXv-#G<^D@5pRd^l|IN((GQe#?9TmtYv=ACj7@zu}&bk~VSpP(Fi>pEl=I}~2o@Ca0?C-Z_mfJx+9VW5oYblRCK+NS{6$7wITS`%dbOf_h7&CF|$xqtOB@kf|}qJY{3^QUR|`Y0`HKc;m$5(wwx+Q985iSNAmrl!YXDtd6&-RzPz!%CcRj|}-*tw=9VQLUvB8|Uu!487-N_ToM2#4uG77_%ddGh<)#xA?3F-?-J9<GGAmNj)CIR;VXDS~-gp2EHqw(l$K!H?i=hEZ;&PueQa2*#{Bx2#F8?A9N29@S7oSwT%7gfgvjTFg(SXKl=oCt85Wn>7+U<vow{6I3mo38~t~T9nA)2Smrwn(wYo_9yI8;O*w^{p`Z9DUe(isNBr|Yr`{Cl@IzP(vf&g#dFB{`R^g#()lpxRSX=LjWl3?FGFY3LG&MPt0rc@rPdlM82m+vDbnJavA&~%n$RIW7w^@fVEDRw@m0HS9h+)IcOqMJ`84jX<n7nP={?YUF_NJWMg>b{aZEM@BO9c{G^ND~5=m^hJOPu!XK)G<{I^>cEm&|ZPEKh(pOYFl8y0C%Ts_vQD*9!wQ;-W*lD?o)%5T&T+WKydndYj`NL&%`suqiiiSWEr(6K7w7Zz^%BPDaW68^Z=AX6V81vp$5e#Jh7hUta307cW>dLPMflmH~@<-F%&03?aK1j9GYnkPTJP*ExjA*S&v{0=YUKoJ&JIc14gMxoe<spVA-t7UO#Cx<oWD^ICmXey0<s$yc#oiY?N3zzTrrz!W))=cyiPxASCEqOer=FRjX<25XSVqe!FRN$LltnFMc8hE!OU==QD6vYE>+n9C&D8}E*<haR3)NtPt`lt?U325(&z7RT7XOLMQ}%6_)0Si%MZH*KOwtAroWNF9+;jRTjkdCCq;Wu@j8ssH8b^u5I0lpWDf+9b-wE3|5N!AkHszFw>LGX3@P@+`1lX?){9Oa_+PVdhwi<|hv(j0*gxqI#qbPiTOEq~BLlzylJGUyttj04NmNT2@#DokD2;roo1z=;xrd2{Ui(?E<ROV~0?Z=6b6bOI8nQYYM3${Ol4CQjcHwJJpF)U}~9YGq`^MGQ*9XE}F{g(ob|h6&YqGFs%npNTt76-jr7={x2=650S91$DNl0#W_@oK6-5P#fHV13p#{%C`z_a+mE8Jfmm%h4@*>MkS`9e9Z@hennH1VMYLpK`PnS3L_X`sGaa^^YP`FpqJLGdqnFBvoty_u1Y|7Pjz~?UmqHNs7Zz=XrYY&F(pNr#I3A0C#1mi(F5UeJYm68>7|m(1UetCmykKg1{sq1$k;@wuCEWP2YApa@%Kd;%>wk`67h9RXO4=_pedwvxmm?$l>{K}53qx(99>Rm_LHmOl1qYn56~6y157DC>yR(UBaAdRq*tYn)FSw1|{Ns2TtwYnvvx;!y1h`%@k@4sT=p=}xu+d3bSVtV$W-v8^4Raghkfykv2_dR~Wvo$CZES?jZr;$fRk-8>a*LyvEmuWd<CVZW5Qhf?w&ZV$Kt(o_B46*!pby1|G7#4bH1WKToH-Q{^C2)zi_sN2`^c1WP>|?M_A_~-hhe9S_t{8#j%<d&<mh+nVoPxExa4f_JFI%tT!h6qh30#mw<g5XD<$@enp$B71%FnP9ss8W#De}<<0Z4Jg(>wCm5vAI2sw5fVy(=gS*NgsPdVOHeozy2kU@hgv97b-61f5=I%H!dZp1gM!?kzi9%`El!sO`WYk9&;tzdAohS(kzl@L&%oUp+1Ou*J5*22r`y`evs9O+R!phaZ&0jlO%9nvio$(X|dvq(behDY9EfJr?%u&us#$w}vAKhA2^uX>us4eIHGNyvB^(4<p`Go<*<ZJ2u<=_WsT_d7!{a!%~A;8yOAu}=kHb%k4EG=7Ewq$U>rn?t}41Q5n&v)*040YkE>UopPqL+oyix=hF>!DTQR$VdS%+F3*zURJL<s0}l`X_qLzve~e?C1Z;-J)JnyLrPd=`He-bCTd~N$oGp69lM9Jn~F;yfQuM{g~r-lK1BgwAWxwrHo>Qe)yn7d1A1UeF#HXYOI1gn1dejwu@tr~fi}?6H~viuz36A_I&tS}&osEA^@djF)rlQPR1Z4gUHyCZg~7D}vqDWSK|X)b6_eX1VcFZ}>0bs>x!~{cN6qi`hPG0aOG5#Kwq_e_G{S!PFw641z`!+ftymXf@FoWZ!%zdDQiW7q*IN?y`J=<P_AfOC?wO+MBPkyrAo`3AZ$?ojW27)O|4c@~>@75Sj}7pB`I@Z%Y>cf?eBfr&Q3nCps<PAyLSqsp*tZd$PyitRo(}@pn<6_qG$*R_%Tx>LrjHi><B`VQuzG23^Y>={dN+Gs_P_Ac+mwJTnVyy-e%z1l{Zeb|Xz>lEPw`ugIV|Oy(T=%Kg@RgJxY$qTeZ~2%&`f0I8MBZN23mKmi4euGgxanpCaq-ds=*8v2v=DA<^3i0GPCNiYW?V@Z5Qu-qF9s?&Uu;+5ryxXxtC0+BWWslGtggZzjb|<%b?_|bQbat-(i4ZpwNzV$5hx^i>DR^3KBZ;>18l5LDLvO39+B{fwwsy;Uk?J8+YIz^BEUKvFIN0O`N<53{t-0oS^f>s9&$y{{b)BDpJ<+2D|O6^0BGI5^6tPqJ&QAD*WA(BB5+3nC7>-#z^5t!H>*~LO-*av9O@yspkNsL0{m4ElK=f{N}(T`OsJ|af%aGOePtVm>Az<L#FJ$<hPYz><6=%7z>Ki=7$uabE`#;u3ZMCt!6)V6Ki0$Jk{}RAq#3KUL7753|_&tTR8DcGx<u?mz4C*WScrHiTS1{slBz;&W7f=<%%&*4JDq0^Qlr%hhS4Hk|9F<wB-}BDteKi&JI%JrN<nu>fVD=^QTl#r=8W|dR0U$Vv_)o>1RDV6nr3GN!(+CQO`6Qj8!nkEbGv}lx`a3GDxn$0?F_=v;Xb@!S^ZI4riy@hjhR4WBMZZ!-$|KKd4xJjxv%_7>7Wp@w9O3>Fz`khKVAxo$WmiRh>?L*UHAQro#65u4-<v(Hnp_=;`GxoixyQ!Sw0<I-PO8yiE&z4F{=M#{>~v3vxKXK<%`IXTXO^{D^Nm=`uNunk2ggk0qn3hyGu{o(;>I1j(Y}v++^S-80;b#&M|Kuk$SJMiJK_(6h!-KYo};6ngP=exCgsT#|f3+CICG!oz&gQ!m3A>ZS%8fp}xM4fDIxSS$R7{|0xzE(_e<LbuvZO5PO37XNVBKFenFHmKWJoXTq<b`S)1qPRV-@uI*R3{Fm36h#4wifG3yc!(~3Db4{2WBH6@&IDPN3@=VAbm8kZ`n!Fe*h^BWb^3%MF<&HPFPguT-NB)6hY?FfY9(E1D6FX?d0Q^dWt#yDj{qD5c0uyPzooA$ea+QSL=2h3f?4`q3<_*3A6ia*f|k{Fx8Wh3aEdncb=`ppBzEL{j)CF>PvoJf{ZoYYl6UwufFGG|XMSBo*I!M_wasB8da62uP>yzsMUx4t6FM|(Bdd;W5_!}LC7~maixvVfQ9Af++kWkP8MZl~Cm}8m_RGspLW(ZP%Jhk^U}*1Rg{-!zvJ?sFM}BJd`Sc~odD9(UcnDQi5=2d-6P+0S(6DL$&Q65H>zkdrbLTTVS%%<Ea3c43h)9P~*!{Z4DE`3s)pt&?IvBq>q&eDR<5trySzd33QqM~BfuwCpL%)g~)1zD(uMAKkr+WIkDZM5qu=-o`%ZSdIh8t2n$0QH1^te(e_m|wa41EAl+<$6EVhOgfwoQ--YKFpLP1_V3qq{880c}43+*k4H4W~!crYX-(um0wWf1rMctEtj#Ap`1;u|PTysW>@B5C8xG004l1jpIK+Ka}^p!T__X+W(NMf7o%g!;7!GTN961W@cul?7u`3+E8h#syYxc2pt3&1jYlETZ@+ulPxut^i6nJgS1wFxMFOV`4xnH@ynA9N5<(?9O)YM<yI0;wU&3k?<)EBxc9Fu6TJ(J$)Yd?H8fByorZ?K<uUqLQWIOhv2Cps!qU5sAL`RiXMOU<NniO%u~uG1MuQ8T#rk->=e@0usd~jP6Qg5ujb=3&55z&ERd>@E>QM20|Fz!HH`+I4Ws}6@%fnutBQhdp*2fnAH5n4C5Es>PJ5UIlhvfre9U|$%FbGjVB0}&kuX9yU;Zd+44y8CeJRkvCSX3m-Ku-mRdomdZ%1}_SD-4JMGL8(WK}19mak;ukrw&@Wieo}#NhDOxW8v-;Y*;I@6pNP@7-kB-Pj@l<wjl@uL=B9>CFQz2OtTo49`_9A9YhRmksu@yE=A1=RVoJafCC~7+OWU^;@Ew>KAj}4&r7>(mqBJkn_JR<yyA8(F{@iBk(jqB5*{WkLu2ybfkhxdKo!yhjY0*000C8qJfPruxpv~Vt1F4LfP>LNfY|2pHPJyV<zPrO5z-H491Fbi!h2;O7i`mJq_v8(4bOSQyG2!)bZx0(9&7W+gi4h}J=u`W7cIHAQmAfSo;p>J3Zz*?WfP94vx*m5XfRgie8_DQ)zQVa#!yAud(+?ChYR@uKS(qwEL^~p9}GX(eXxs*i;E<2y7A=dD&J0R(qF62M#ITO<=uoh{&&HGIdBYYaDbo-3nUgy*k~YxBqfXqk7jK~n2f69qeH|*uNy~if<weP7%&9JQgSpN%$#R|pgtH6#o>`0$dfRf1CcBcd@vS17!~SJfIu7|X#;{je24&zFvB1MBN4E`LPA7{1Ofwjufl`|5XQy>%y+p!a3Dh&&>+IWk+2s^3rMgqN6ZF_j0;Ev<l$jyDK}y|3-4C`^C7X2kPOTRM)O8gZvc=H85oP950xYw1Bl?f-a}vX({@)sz5GSIh3dZS`Bvic_0MxhT<fs^dU5F=pQhig|7u-x-t=epm5P~osouP_8UGHy(|ut+E_>eE<-hp(+!@!dVJ>#6F2Ac|=P&JFov4Yu4wau*W2QS^f4cuVW^?nkr!HRVn1|@ddARx)?=s^1Vj}+KU0%92r>;~_KV-y1_kKmjwat0FYgh7nu53rcg`ViUm-_wB>X@C3$$fgs`mgMXjqHhccj%{%$e4`2mU~l|hK&&&9>6pp5lJYzCa=Deu%sYYTlH2q@<9?I?s*nK(1Ht<9JnwJ!zL+~-PfY)-qPk!z!Blnp~2BW28Rz6OU5Js3Fs$J(aPzkLy&|ej|&Y%m~coax>Vz+1VWO51FD0d3$FMe3mX{(G??JvfrE<zmP$m4F3Q3KiKy=^7t8MYy=Xv#g$F4kDSa)ju%I9XA}IhU2DP5*Q9u}jIwH_T6LKM0JxldqBtkAUzm5VY(y}{e4{eW~7v_#LFD`stH}fo$`ekw!hvgWOtFL3Tz(T=;hyf7@5efuYA{7b>3`6rm7*x+9ge0k{;uGPhh>DlfjM9P^OvXOUO=pZy)q}+^u9oDqM#u5=6l@5I((Ue9KIUnnI-WCEU?+JT3<-n_V++EC3`641;xJe+hyX2sAPZBT;>^C0s$Y0{_hO%1C=`v>#G`MEV|0I$#d%2!N4?LBk`s;GqL$rXV6i$WwjyL9MMR?g+n=E%;Yg2@N|b(omdGi#3r)@6$yH3AP8)}wHyjUUkiv4+9;!@4v{l>HTY=%3Fp_|R&xwS86A7YhIkB<hKmO`QrF8Qx)kvaqTRLJY)z$TBS*FosmG?JU>6v^LPDTg#a~ngZPIgfhC%GCaYEeo?ay%_8n<gcRHrb$)5=la345v_26fHnGeU+@x0;y4imW=jQt)ia83{vjG2?{4e`A!{Wn=h=I4NKdKRYsD9M61ma>%^b36}N1(Sz!?(BL8S7lxSjE%>MY7Z%VJ|CmB)L5-~@gdg*o9cb)uuN6|zhUFDOf>0me#`<2U%>3R-t+9xW;_qVQ^YijgebTC-YpM1u@$1&ZNk$WA(Ft+sep8rE+SLcMVjz4ATz4DzOCLte~jFf2m=sg(FK^zpAiti>lFT+SmiAdM4=)SJ<w|6h1dIQP>2N%l(ih}_hOo%KN2@@npuuPyhpdi6PL_&iI4JZ&y5I`gnSt>YaK#>p$00F|}fhB-QLKJ`k2Ms0&@W6qDNaUbG#6krJ6eL6zC{cq55)80V97L6ffQW^HMIgZg2M;7bfG{C|5*fgvAW$LzD2O5sCPbo$g~Edd`m3~C`L{bVt6|hsd$q|d&bM8@aO-pKHyP)4*{)~Kx31f)6KOH0-be2od?MS((1$|k&+5B9OT6y(#@zhqD~S9YCM(Ii&hb3$#Z2XkAV5I2obr1H!ulNGKu@m9yC;sTzn5{wbBE1OWJn%G2t?^>vsyA?up7R|RwO0up!m@mIkCILB%PiAIj2>mixDa6i+roeK+Ee+@0K^B-s&|Ds26tAs3(@m>rMDv)4$_4<b*VyghYBQnf895<5C%#y~w2Sunh3foD(ryj7s4p$3nKfQ*BErS2YpY)1NtyeR8t?dZV!^;e!wd3kTA2soW*4@W_E{lT#_%eydiQsxj5FZ^yl4J|ZVZmI>;0DhwLR0cjWp4hs?79ti}9+Ff1<`=#L`gNoQ~e)h_xf|PZwWX1rI1{lC3k(M6E^MpCC*-ta$AfMea$T)|V@cOyWBz-m2c-CN`W1VwP;#M^N%2SUh6Q!VYYnf<81B*`bs#PJu3YTj4<nd#Tyv`W&JVXeIXXUK<-f^<2sXFF|%<#LD%QX;5evw>t&*(CVmLJUw%|*mnU(*|A%=t@nw&>hv$Y33fqSMhNp7>LbOB!{qgC{h&D`@BIzAb0n9;BGRB5y12IQbGK#VM@69J%3L8nYjFBE{3ybi&wayDM6j*2kZ@=h*HY=_zkC()y?9<S54|AyPoZ5=975U~l)_&*JAcG2{89zAK}-b@ew~^p8&IdbfWtqhk7MW7XqbwMr8w_^c7GGe@^@CB|ZABpHX5a>13DYZEsgv+;mAhLJZpdrNpoI3N&+Pp-la#x~<G5yl#frHhvlrBY#3dK8V6lAO=^(c7`}G5~QT*!j93ujgK&v>~s>^I<=nFa^_9;>7c@%DHDFwX+fN)E6&obsbeEPO2u|e{4J%4~~W@MJxGe`E)y3@jMur(t411@L-wr8{J=0msC(Ez1xrV8uN2u;*;&sUNk@4^C81Xp-ea*o%4<GHyV$7#8>$&oeo|Pp627EBqKSy&cTUfODnwN>A<L<kaXx`qzPvY4~)kMli36M^7AxTx=m*Hc=9YweG}#@4;QC~I2<%!A0u=2@9KwXJT6SX&mJ6!b5<%YMgF|Z^#A9cRZXe+3E4Y}kGwtadtT}b@4>u<=*jG4-k$C1%(cd^FqQHcC2OWV+9BU-BsxyoyTkUh6lbaSS+_9nS0<Tj5C-W|b9o;`&&k+wJhV(Z_Lsbi`e4{eoTO*kv~!N5HXdyK&GR%?M{aG*>*&fyb=$+Vh)OvLdXnVXfD}(f2*yArJREv}Lef>an-mv%;p#`%b>+9X?QE2ciT+qCw^C=<M_)|Ioy<L&y<}WWoajLx7{25QuU1=3n|$Bilyn9H^6Z`iBI!rfVs?Dh>lO3$H0+-7RJMl1&YZQ+{+l2sUdWubGWm*HlwTsWz;d*!d-}cdg4w7ZRlROwYNl>Fm73@cCbN}HUCfB5W}aWCn*4$>4fUYi=WPmS8n@ncuJo?gJ}J|*qtP5+K01+m`^bE3GdHVN?yo7e)is*iK6UQYwJXv}Z>Q@%o))t1DsQ__w8DNFX|MGc_xli|KhH9ajlKBYTw9`Xjf#j#B^tEVA!_h5O}CHGh|lQ#6z1JcyrCbe$4rCiwdS&(_Tuhpr#iT?5*YLM5sA-Fb?EJ9O%0h-m#(3@PYq1P7^J}`u}j<TCshaMQ2C=es1DdHa1MGN1|S9&T)+Cd)XN>E>#eQm882^^{8+ZP?B*$Bt<{Qj$zc~G6^p7!aqDP17uW%0fN7kM52>MTjc|%ceu~`CA`90iO_@-XqtlfNCnS>0K@LO#ZLqcpj3$%vQnaoXt#8$0SF5{rcOBJvR=)DAkXTf%Zecv16YF-NZA=@W4GShRP3mP%u#*oj8y64nG0Oh#rY`lzNEJt3|I*P(YEE!yFq{KcBwRe1+$B{#iE(}1J(v*W@pvhNx^PZmv&-=Ste|i_I-ZY^<|8D7QiSqW0%2TakTf4o2#5pHfS4n>SRS^#Do*L-&L`cna@x)h)uM-vkF2MabY6|Hc<GvYXLt)YEBg#Gj%T8sSUma_X;{0y-h-ha=W=z0PPxWUOAJ1Y8h2L#1wsLa$E$n$=!f>I6mgwxUJ{!XyEfXcNEc(CKdBQM;drcF56f7GYLskjq?0swj_3EKD(-tI8*Q%N=e{mF#*U^9$waeZ8xOQWWn`U(nME?`LV0a6{#P@J{Gu9`P9>i6m>%7Iq{liT(i<^A!DdKQG{$te*n;ktRGB0T3bBw-T#&rI-!R>L8NJhXB@7Z%)CGtkDeBN2C$)v{>d4o6YrVP^p{Tf9?(~!OiEFM8FX$@lZ^?|6w*2$6!jn8c`ucO9yUuy0s?)qP!@ZT#KcO~jGNZa;$}}rId%tBgzeY^X?401*@XLP8+I~Z`uLILnpB)-nN*-(jLMRz*m|>*Xjpg5XPKcAC%unR|uy_5EUi<pzr@|wbm-0S1*{8`M*N#(a2}&f_J9}62=H$-LLkaBseC15KPr1|!ktjlg2!(4)uMy>cjrD2AdB;Qdf&(R@cxx}O49H``+EB=bj<rvWc%InWhlgwN)OyXYL*weKUWcc{WRjK2o#l65E9<Ls=VO{<K1?p^W_QK~dv~a}VR!Tsq+oJ_ihR7<dI5}O9ZUEI0u(k7uxubuVFLjN8whAX9BRov%|$(9cD2NNRB8@zTi&G0W+nI*SY(pM0vAv7X;v`La8>vyY^nG^Pkt?`%X!(_x=Sm_yg;T&bfCu-Kk0G$$-5OzqE_abirF3U{P--Ab*kMW8@8qdp>cX_*=D^@T}<<bNqmkaU1Z0@#Wdt=sDVY+X!4v>d~TLzNJ8ax1&!c|q!N{}fFn8a0t;T8FuZjz;VNjxZ*27BUF+%ScL~M9g#ZW;B9R9WAV{##AcEz>01YTi3K)PAi3l*EfC_~Pk%UMjqTJG8jR~>BrP65ZrxktRfPhG)k@A+`=g{F^si-KCw`HO+>*K4JZMU0@jCYLC8_|)qC!2Aq*!RwMJGwtldQ&zUr&jekl47B3sFajywKXgN2naxs0MkGK7#5RB#PN7EAd)0Gtq<hk$<|8`<fA|(jzvTWF+&MKMrH&60097i09_eqG8=+Rx{(80x-J|seRC1<?^sx83(&pdx&DkrWh*k^7Aw<;>J3LnC5Y~dKY)hY?ZvfFKU46GG!q0V%tSoIXZGZdE~dDvT;9(t0#vB6?iWXy2=IYgzqXLKzAsly{#4O4t!5djW&zzXBo>xeA{6s$&58%7?1?aa0L$2jUD*_7W8kyz?SNc0Yvr?at&9zgZbPRe!tZhiF|!y}lAVMe*@G*2k|6#hTOVzRjX&qne5OgTVD!+Mf`f@wB&9-;U!;-XX+=PP`0%N?yg|B^QJqp~d@L|ioI*g;kdO1_BMqqAdyk~Q+iqrdfPjm69&ykud@SVz@m64@Z&~pfsuQdy>Z?0&y*L1elJs?X-+CR#9bZwZlrd3~xv8FcMV)77Y>FUW|Hs6@&7aI}*JH&juT-v!0M`F~bR)cVLk|cQWtg0c*yMXq#C}0_%+Pl*B(1s{^W!uy(@cpH^zg*KX8>bS|L|IsWpA<KsWQ6re$6|H!~ZJSjQP=|{kJl>U4>-*UFOUT*C0xps>u?5H%)<*P(jHl=I%Oo>6{#LjUff@MH@}KIHQr`f~69>9rGyBOxLqr__IJ_IfnkOWF@aIT!A2FeS5_pn{t&aiEe<j#B)JjLM*Fa!d4!y-Lsf#r`$>8Kv{8D2@YaY(kAg|r`nH_B}b*8N$H2ohu7#kSr}uRoGb0<$8njBv}!p#O#FV)l07$MGaqJxLnbwN*aDm*q!&`!jxmRYF-#<iIA1VMJ!E_jrc~CphM~)n!fAYtTG~S6I7}eL>4GmRaPd0nER2FOXeH$T5n!1Y#V!iyU)04&rC%K$yN*bfz!1`3Z0j~M923$z;H?V%a!})q3(-u>DUE~HtEtRh?z|3(Whl0O8)5thB(<`<So$%*rppTb$Krh6cw=rM!*E>|&l4q+h;XO0HbEO4)~p=Mif!xh>76+qVnMT;&WWsxS|{nrm$s#K)|`6H<CT>@<ky;mVf*~DMXJ?O*Y@y>lsR}y9j5@kPbq@Gm}+yQnZ*1N@~D<M>1nmABWZ>wn^Pyc=3PIzUmHB%V4XEbF783=6hJNrVxFbu+Nu~z0j2l+6gw_6*aon!skPIiIS&a9AFm0*6NgA+X#FExf$^g}I#)5oN$~wl2gRlZB>3qB7%3NOG^78RSnD>iaWR8~(wdM`9a$6Um<NlC>dzQ^#FEFrw1?`1B0}ZUuSSQWT|>HX=%U)(mHQt*k_E>`@?D~a=?sJeB_r?1aRkIf#&r!X_rbM~$JItVz*VQ*<Z9naKq2_KM}(-7GC4qJBZ3;yZ+Fn=HM<ZYbsvZ@RX2_i?iS*a6)d3k4I2d77Da$S%Kov1@Kf|JEvj8C#5HN0q-2(z`4)#?+q$(@p2n4Oryl$brBN<rQ*UyZj}~y$nc-oZe0&3P(*mw7;g&b>4eG(uN4-&_R8ocUr|1VHVA5E#IM5EySiwymG^Ak37WIVT;5`5ZHz3g3`Wkl>k#GT^;bYqVo*>q2fLssJ_F)xboHXVFKfvH%;BaJ~aV>sQS<Lp0ZxaYlon4vK|94biV(ZEdryQ$+h)Y?!i<~Y)eh{+Hqm)MTtNEvkN7)-11)1^tu{-jR^X&8+Dd>V#N1#Y-PWUr=6tptZ%plco5@W755FR0v@nQNJ9pM23vaWQ5x$hIlyjG3~tGt98tMlA)_H7Th^`45<t<qt86l0MV_2Xy-!)6t}dJ`kBr~qhkDZ?KmI9OF>hK=~*4!F{NZE{$#WppQSx2ow<;xmm$Q0tknouS~Xi<3)g(fNeNIt;JV`5!`bU4rJ@3uTn|Bz<b$@{qgz-Ne^(w!7nQrBcswhWat-0<5Uu^~LR%__>O+_hwxNJcj7;R$7a?wPv21P%KBt>7OeqH3fmyVe3M+Ak>(Y@aJ1*KBpEM=OVC-vWw?)R4C>hEPN=Zdhht5qZ!%{@j$ZQWjdL#6|1C0re%Wyl?2+SPo3n<O9hwH1IXii=@i9_U`r^Uv(xbh;73+%th5TQ`ZkwXiml{%Zv;QKV9#kx6VTl=glm$Lex{#fG#w8a^7Jw2SYcw40?CrUc7zYS7;Iq{UU9%et0I{zez6w>=OCR4rFXz$P@uC2?Sm%0=G~KR{5nY1f%agLMds-hHQ?ZzJpU=%vaXWe<jqP+e>gD+o=3Hhh|XxL2@jwR!IRu-h<ZR-Rt_$9f=Hw_h{U_MO12B|nh2!cmvDz|7P>mJ?*-UUi&gPc2Fqm<=s7=?6Pm?nLyv=|H|@Y?ul}9>*HG=)Qtl9+Ax*tWSSX_2BTnCu&SSI%3bG~<f!&okZUEFxBT%^AK_KqeDyNBBs22!MpxrTw+&`}BuMof@0%c0Qh6sG~?|E-0*9*lu0@IXf&BFA;ryAFJ;isD&w^4Ax75RkFzF*Dy3n9tsG{$MY!*~1aQkoL=g|llg=G|YD$^khk3=S$W*VTC=ksk~3$(RCJV@m2e7i79cYLg?8l&pB2%+ZjZ6%T(*!>u+vE%7YMRI>y12ASzTbt?4m>9HfK*1zPy*A1Q-XpK2H@Kpf}<xC6Q<Gi1Iy2sd00Fm*MUe-zvFx@nTEdc*)*c|9mGma!N43N+bKrQ3Mg2jNI7Y=~A&W`$h(<kqa8M-%Dd;5C3G(YBRG1M6VPv0nTHp#C-*Jr_gf-V`wh2M<eQ(MW8tITQgmttafnYG<xn?kK3>w0<`hq_sgfO!>1N69%^l(n<Q>`*`diiSh`1)y~!KM4yBbiNgFtvEkjOFx$k>u*s&TR#q%W5`Q|pJPE$k!3s7DIC&1)iayygk<!1xA7^{Hd#{weI!>IXCJ;<7gIgQW0#B@JG_%M@dW;5-kB)<h$sKgw@icS;2;A*-Cg64p6`?e)0US(;*W^^L8+>mfyW4JhhR{rlS=pCwV^plx%eJ9Va08Da+c~M<EI|PK7rBTgYbr=@p1w%H_m(;<4W{knQ`JWEWTGEB}gQ67{l080QM*Ih!{<j$)6)9R818-qN^~z$1g;=K0X%pWn?piTN{Xfh=RjfVVO9ZE>R$;vxs1)<r#AGK*~4H#7H1r`3n#7T&W5gp+_}rUJIOd-ipFw-zvZh-GN~ho&MC4Penw>bFdLi99s9gplAVM0_atz8x|q8kiVVfud&Mq<=nj|!+#D{H3i$764M~4sgPbit%xK2Ie)~&QOU-E@}Nsl4cdaRc-AcbKef>j2>DV~v_YgP2knTIr{lS%2h#srh}T{E*+-KyxerbiuLFr%0MtlxGCbKl3w%$6%@>OOGQ(p#7*_JEU_?}7t_dXzoC%kE+sB`AIm(MFShj~=sOp~|%5-TF_t_kMzH?ooG=%(8V7FOZlwkO~r?2pv{-lL%XJCt7CFW%@n4!35(%)G<8YGo1mvd>G`H;O!@_C`vGi5HMyMv$(9Bbl_mHzYO-qam%=UL=lElbEA*cXNlgua5s8rCU0QIzWzr>Bfrp?a^zt1P{ou~nI(uC|0T)*nWs(=sVB!-!%8ln`};2*4Q(wkS>7(3z`MMNN6mSqlAD{AfBP;_@4qSYKd6)$m)w(H@QW(qDkQyZDQ4y*Q-wg-lw&VpYf130_W$w*oJV$X;`X?GDlv9H)Z1svn$Ej(e6H#LrJwH_vv5D{crl&n3Jz*;>(glg<Szu$f3~Hp^z?SfO|mQ=@~ziOu#%|4)7P3@D_7`dh4Tz@K9}Vw5Abi2#-%fcidD7a9UY>&5UjUNdVKtUE{HY0vAlq@gis$Z;k2_zwbIih*O+;*h&IC!na!Q&2WVPW4rK;Edw4yB7}XaN&h511YBO%b#vbB5(p{B66gaThaQ?90WHCRO!XYbYd4M>W6HC?<i<<6tRGZI9_4E(Q|gr-?92Zb_h(8u4P_=%iM%BI2Q3f{Zr7KBjS=>zAj0w<-CHGwUP^!4BcJAosNfZsl@YB0;zn08GC{z>Ie%Nzz0mRX--oo9v;-+t30gpGx(?Z9?ZUIDp>b47l*bnR8z*in9g&^iythD@Q^Q*mex@nSd75OoN^qr&dnguGm)t7B=IzOy%1zFqfVDQt?S8u|5`lQ!wdFZrK`zFfi05~as{v;gZs=$?GRC}@gHmMX4_hv8s%=1*nR;gt4_#wsvl%7O*-n4rt!>~MR#R2)w&NjirZXuDnhn&)01>T;Wv7x5wB0Wij_?_a4L$mUp8+9jJY#DmFy7pwO^E80e(vm<w8)s%XzIp_9^v+6%BhrqE6cpUPHEb$F~a#oq5xWA_<`XCqb(IXw&@ac#F33fBFy@p430<ZcUgqfK%dGgZHfQO?!fTn#Y$5kPRKtAyi81{HAX7N=PFD9a83;e(WWAnrULKf_%jgmh41(6=`Z?GL<2vlf?ufo(Y#NwN3fJQ$DELd>R>{f{Lt#_^u*C@TSDjY!v(wrDt@t;bF3l?jGd%_qw|@2vUL1vDgl<a>rj*2@{I*if7@sCTc`WhA~*b%;5oAGIMqfayh~;O&^IaPqubQp{H99Jjac?C^uySB!bHSH3H%tA)B5-qOao>Ph0)Gck~njN(3ZB$_oZtedV7jvTb@ygKJ&&Pnpt;aQbh7DuYPb$EOSsbK84&no$IZ%j|n0uzj|4GP6rZppoqf{h0}F!hE>`nPE6eZSZy&_u!dqrh6a9#;*zgrN%Gpgq%G>b~Vh?&Nqm7IvdUc`_T<wzT0%c@IK<b4&rGqaiI)l<hm-2F(HA6Jcx%w7X~;LWlZ9FYsKVIL17?^Gd5e}1YK2_1{Tt;c_8T_4G1Zeqv&qcM$WEUIovGsBodK10cBSxYsMH}pwrW#6$IWLc`dr;s$IDQzg<@2WTZqENl7=0FaQQ~gTghCe*8}3zaWF<!!18nezJgaR$=(A$l|x(kXA<4M?T`E*i0sZ?2Am`Nn1z@HAZnI&3%UP%PkqZI{?w=z+BpHht$<$%<UF7h%gQmHOWF3(pcPRY%+8J(o#MxijdbRfZII)ik15UC>N)!q~1>j=K_i^xJ)#Gm>te+Z;+||0w(46dh=tYh@O0<71%*z(aaoHw5v)+gf3f)!j_L6KBTykFcu<HLK#*JC{i0_@t1AH--N25^yu2813+iN^u1Dlf6_1P78#V0+uJcO_Oo8)0)XYcWj}*0B68E?mIKsUm)DM(WA?_~Yxy!^p1&B~W_6ebkbpV}2oRA55*>g^%XzV`g-C5?u;xC|qcqb4O%z=~Qt2^WMa<*+AyZlT$+TY%Cqb$Od)SmzN4}vwS0qnvnxsWXf6m2A9AWtZAC()W0jQo<yn?;hEu;_|6m1zW*Q)jU<HDIj36-H<5U}|@d~;TLpzc=QF?UYN%lC9$n(x+cRyPduKoR}Tu_D%G>j?se8rk~W7ACKyS3Lc2xcQ=?8yimSmC4*{MQWoV<*Z7sh-s#gAQ)ljF`jBfy?7ZoVzq-%;EHT=i1YL??bs(lmGsnn1m+FZKt8GH#0H~%A$SkxU`<hjwJQ{S9#p;B=|!#FHZ|^-Jm*XslJf{^781;3zOKGX)ByJ9E)vT;L1e1s#0mNnfG2fIs%iejYv$-BR7%$eH;2ob)r|+&f(fVhxd}$^k|p7wAyCE9cBT$ehuHAoz#mUoHC}d>*gUgBkirH=`Ml5W4Ak>><EWIDl+1_yxsz|r4ZB}|<}xsMEpRLG`WmIS@%nU~qIqb!t<8W84y*YWrv8LO*C=R%NH8X4U_E|pHClpIp`H%*4-UVYb^4kGDxeIZmtdIaQtAsWrtT^7qf+CW<3?kD3$B>4jV%toTI&dL;qs36Np|%vWfNbS?6RI}fJW0~Xuoq~(F*|u_R8r80O9)~1=8e&1a^v4h_iZ1V6z4v_EA>0+IEsOwZ{^@1?^s|3}S?j<(#7oDIJ)Olz)?yt5qQ~gEzH}G}z$JciFN;(Vci>U8<Gv4lX80Z!IQaCwfdF%BJ+n=>=Kgab<e^eXZ%;H(|t=+p)OQN&*c<<rMBOwBy-jh4?9ShfFP_@y#=hH2FuHgbKPa;#$jOv7OKx%xGIew|vnG+G<!3rC>sqfV9SAcft@1EkVOaz+p&F3&SSfmIg%22~Lk^gje-CKh$<Lv!pBcN8T6DNvOBlM0T`E9m>Jy(%(H7bsc!dkv{6nnkx<}s<@Hh+ag2*2k+Ya84>~9e@lP!StdPNP|yYnOx&G`?y?$zND{=|i1n*q)}AblP~%L4&u>!}q|P_p*K9^`0?uk);jbQOGsiwfFZ#1Sx!|#AEzPE&H7R|XFxavJA$Gh-=9Ww6Jf{7JrqFWJ_0Ah{IROrG+=zI9_HJG}T^3s6C14wI5?kwt2EWQDFgWOni_F8zD;x2zc_FAkXv)6~3Cat>H;kcNv*%COs-de;_IDqNlpwEM^fm#>(##lAU5!`ys0sd^>4f{(L0rOi5vi#e{X__rW0-aMK^zpF4{zd<B#a+YZVZ<bGX_cHFYu?d1j){ASHta6r%<nYczUN&Egha8Q&?4#=5b`4`cstbeZaDU^I-pehW(_Fw(9#~{DlD|2rPBQEi}!n;kF@kK~Dq>`$9eTC){01c<Ct$Cu6y@w-Z$yb_djPX*pJb1w#Q-VQZY_fXc_M<WHCo7VBAl8;rvn56wZpumE5VxYme(DIEDK*I{nBP6z!zY88`Jt^lmF;59sa%B)(>y{J4Auq<V%<u_65j`N%DJz@iVH3Br!3S^L=Z^SZBwAGK@Hem8X&}W*?dYs3j1dyP|=pbf#!S*%mdT9}7FIwoTW;5>xa_-!tf<<>V0WHqD$3)yvt<|6Zk8}vt9l*%8tGXjtV{rF8R%jPMJ3B2I`0-?f8XFd~I=~VxE(uf;0YDv^l(QXKR7Xo4rq7S;DpBTt|G<2J9Tba#i9u2S(ng`)7&468J=6;qe830s0wnBUoGGOZxnR~KMG*ipRN4F1tzAGw;VjE$3IPz?Ou}Son9kq=RLBJ!M>lW0`Co$bT1dV};WlzRec5iZEKUwpCbPf;-N}&AJG|s`pM+Ensw+4)p%h#g6``A)9>o!NSCbp;_)ZlFLV#1uSIVDwcw+|o@~RfiL-)g-231t|MmMxV1U}~D1MvqEwIM`<RVfIU={FH!W!GLv-hn@?>OSphP!a$|=2Gk1XuK=0Mr|+5(VA<5z19&VryZlfL}zR_S`$Q=;s682?%JW)150@yZx5jIRV8-txzPhzKrrthZ{z@84XXnjiyzK9gxAVDrp50U?bE|(KC~f=Q+Uq#?wuU^Eg0VFx>E*DW75J<#X?x*(|+W@E5ie14XGMPz@STUJ`E{|{`0HAzT<36(S~KTx5$pM!E}3t5lO@0N#x^zoz{(pdEX=;aUNzE;=GzRPP-x|MZl(~Gyin4IRF<-?*sNEN+);`KY;#h0>RK|)9lL`v2Zwe7bD3~YMo;Pq)3##P3NDio5AzrkM7!LBS<`n5U_T(Sp;I#-P0S;46lhM6^@QZ3`Ce+c9S0U_^UUZnPvQQFl@0MAt}#Oz7UY|8E4(&9)#5D3=!4FGaG0|-7wAk<RH*|`<$b8e5_=+MF7Ts?agBbXJ;_^qy|%sGVal|{d}o!?kd{{lHKllqD3`KQT+K|QN|ZmNZGEY2UBj}?LRMfn863BH6~54)LYNBt)zz1E7uyBt4baLQ++&aFsmI#Bloc^R37)_*Nbx<O-LUMU_d5BMFX&}XMnW^+c@#~&+#1j*(YMG{<>g^k~1Qr{l%F>5O4!Yn?0xKdoEn3Doszfrfq^Ja?1C6^+o%(>b1HgiB+^;goJxAZ?m9<iq8H?6_7g6^kh1prmpeY!9M<*hpP{@vfwyvd66JG!iP~{i^glc^vj;05M2F;2#}=_p%^MY<KUcb8#$Viwi47tQ@|FwKoRS66r;><<6GDYg}dwR5gZ`*Qoc%PBe6SGJ_QN4WKVJYlQS8r0VZ^+rhsXOsGM;qvUO%xfX+c~ml2m;HDjoun5CfLLa7BXfMBW~3M>t@Hq4T+kHx%WWS;_c7sS@1CZ*VibDKd8z&K=D>$uL2ESx;LBZ5yj1Tj0<v5#fPQzIQmnq7nfVqzBJ^>pduBy8iS0U`V@i3UJm=uQsvwEa;xgw|Lb5Nmn77HNXM96Nogb&9ys?qfB1Z-)wy#F}7?V8KZv&+l39d!@hJIGzHw>0r-nph+&1vxmT~3)7c*pO~R3HB{jfA2i^)T&UT6PRXJ2eKRmV*PhmgSQS_iC?9e*&Kzs%LWXzg8>dhl{3vtXhh<^QZIS1T-`RIcl9YZ@fM_O200iau@u@nWs3D)uf9>s;?xAqz527#Vpa2NKh=C5yxz%-XMjcqoXNl)bFKo-hz&;o&L*h|A^y{Z%isO(d>rqVvQtQ5EL6$)t+w)qmha^TKAj^)kgMswm>PIj(ip27IObi=CP#C}&1GCgM$$ObO^>>+F@(Z3Al5&0Dew6`w8m%H>(x6l@F%N%|om}d<D&6S-g}*JMZtEF^A>=Lr@>0H|k0%O>xxbbSaNGvz4%_n^gi*&Ki8v^vc<3mJ)m3INr(tT&jF~Q0XxS`m*+pt?^M8%R1K2pj#r_ow8(fcweh2)f!(xmfo(%9FZ4FFY#DRi2T>>#i_sl&5u>zSz;b<|T5G7Hw{#V}-KgiS78XRWw6gO#@XnMVxSw+Rd(NUo-xH8}w>l!u#g+*bz`c!JAwtDDgZnDQ&h^u87>|wc?l$~5)-Hd6qL{BUmh0-fb?nYO@5Rmzx&?)=2UwzAv;l+Z5GF3?Kk*hc15qmtuLr5)e+ynGN*1QsK)9Kvsi6A7295QCX^g7@HeKhp07vxs*iTv*0xEV%aLu)x~?c|3o2>@mIgaC0Gs(Tx%;8l<v$@IZ(f<BZ?>w^Q|%z7<XN)!FRaW2(0->kL_lLS6cKL^IFeqF#-b1&KRiPX@w`B`y$G2{htqlkp=5cT(79l!0Mr@!8n^0`?ZEPLm*T{pIB=)pA8P>8^9$VO@Vh(%oBt{tKn0YfRrjIXyV?)fWx($Efo3G@})zWkn}lA~uN%pSQCvd0v)0ye)hH>3ogFw_I3-dw+I{r+i)Bv{BZ{sdZMGtf)P1qD6&qK~niWFUAjEHrl+k_!z|A9w4MVB4mVuPWwN6d@^1fKvRv4af@=(g$Vj`5hXXm)M)a5S@pt;^YJ-T9G^CI*U1wW)L^KHfRkM5n`TPg18TugJdbCdtsN27{>+<?ZNZM$&o<#57JO$>HpuA_ogRVET55+h6G&_xfQV0C59EN!?~MmV0wKF#oQ5Zqq+1(7ln;FKz|zNpM>YmKPdjYv;s^-X>a!+12y57HE29G!96sTU3nqG>B9<PA#TLQ!_CKo+mb4D5?IiTo5`<fSdXme4^OrqiOE3wOb>AXQ5#0I)I`fc*4p(gI}S_Qrp;GpHPNyUSd0^buvdM>=^hLqd84!vdQi3WY0u5_tJ|$n!<=slKZP7MMw#v)nGf7rsADucC=K|?rOFkpkA743K^G$&5{KTi(~L&N-9k+em>Y^Zd8~D%O+a2;ij~z^pvUr3tpb{_)ZYbu0b^7q#oYOlUiZavL;xvOYP`)@9A%JX)49mc>H5h`R*C)fm&;m9w>wU(TI+9|<~!kM4^b+TytQXiO6BYz+2!?!rr8s3TS$fcr->xOFtINvjE=`sSv!Ih%q&mEgjA~Z3n3By(8};C_qbX!3+m-XcGK!G28>hT_DPA*K;?vJBM}X4Jw8kEaUIo4eK)@F-CdYVNp@eeVbnZA7H;qXG~FaKUpDYme!D)aj}?K~FWezJyZV2`7?`UFg+FDBT>Y?zh!Jnl3cz!sB|o?j2b{Z){ufD#_`Oum=a6R=U@=Cm>~NkO>5I(a0}dq0f(3}6$k{=hdJS}#aQ_Dy)|ar`FTsFjhvg4%=zWax#JxEmBC2Nuca}u(61A`%CuQ&xj!LkVX?P58LFHgHF(k?2OIKx`7pQeSi^Z0{isZ@NR+GGAZ*+f^@eB<)_umG;o2r3_cfD3wMan{iRIfykRXpL`iY;bNNRa|dYU_MhQv6Osn6L}lQVCZ>$N<Z{66Os{6Y1SeVE{5;Wqg>W$+d~izzkuI{Wn@s^Z@@TCJlneF(n}^8f2=`Bh`xlA|OvJju;dXeOu?ham;h||F0Y#otJ@dK=evURqA~h@a5KrSuKaP;!(dzDfl|Q3Z<i!H|Z!~In-Zb{2pG8;B40&u%J=%?-dYs%8)!Yt0TW0aV+%px8bG;T)D@m2Bs02t%6)tP$c`O$J7!}nF<Hq$tn|BxKb)?yl<?#ygVxN8qp}7pw+C!OhE%A7<>gQjBWjxq1W$9w#B1>Crf|;c1!}O3DC)UP&9baMM(aA27?kL9<Dcs8`o^>o?Rd46G)uJRwXV4;m-%3$!iWd-k_MtoC%54>6=A0wB2t$zi7rEHnytBYz#_{7rk(kxz1_F_Bjv2xZt(BzM<dA^p{=8`a^0Ze2S4Kad;kuLN8&0$svIo4DIxKnoQowk;7pI|9H|Z58cp9V%c&L!;QzK&`ASlB!x^botjkUa7SqTc)?DMzGXd@pmlXvxT@Vl_r*2InR@Jd0VsIYGD$ML0&^9#gQn<Qu_>UIE`~MUKU*a3rh*(86Q~(MUY19kSoVR2a#qOxxDP#rj%qO^IE6<vd8)~-MeL%+)h7LhP>h@x?m2?Yes=eU0K)jul$%df5%|C)D+*ZguIds@Eq!NqSLiKuRAfeH6^qky7*y|GyPVzBzQ5pS0Yd7ak&c@0`IWn7?{%k4{zMU2AhEO?x(v&K(&@Y>kMaXxbxll=KybUuHvP_pNx=tUtgJZ!4yYhkU(cd0rJ!GFH#ln*xnNYDQ@NKRfBd5ByMRT9;y^m891@L_MJM4dxlLy`6Qxm1OlesTimNlgW=E?5-|D}Yg^cEX<y)CmJM)RsqTRQ;9Y%sZ&1@QAPzDbL-we?D5VJ*8(E5o$qG7%`C?3uY(6+>4PfJ!C8Xw{dy40M5Zun1faHVvps7t`t1SNq4fj@#V&y|#YT3scg6mY0}PO>IWZWxv3Z6>*%XEsNHUp=HWZ2n}5Y8ey3cCNKNO`C*A_Dx}=Zis4Q6p&iM>kc(!XYVR@Luxk<23hC@TCiN8atwLJ8-MDnx?5?fUgF06D8*r-gxn-A8sWGp?pPAzEsF;A%HTvp51q@xLBI~{=|Wg45tu}Ui~C2(3aP>O+YUFdZ-1ktMVbw7kCX=jQMXFuO46Jo8;A*c;Bag>+Crq&#sL`pqk$q}jpLaahboagGJX1)rx{c%s5NJ?av%Y$S9KiPZ3sh^&MBsiz_R$;Qtw(c-WSh}*4iqklYg%ZbDd4$Gou+iu@Id3%CiKws1ZG;`=F8*YtQ1-Fd{G^gOg6SzX=6D@($6J1`Tt8B?K)?@g_cAbB6}ORKYjRF{F`dT*1YTf7b{49yOEq9UoH2(&)6j-bw47^awK4T|ifbEQu>A1h1i#!zGPJRKen})b+_$`dO4)BTFW5oJ2@!cm6k_(U-o9TPe3m7#9NFMIb=ehrWHJtnh@q*x*LO{DKz~1g_i8V&~#xID9)fIRYx};%?80%W&KMKG4uCL`%w%1rHH+P_!S-CM3VdJ-Q=KL?*jL6Pm-(^Q^<$%W;XkbCSqtU2L9QNfiB;H6+$Oy8_Ghhf$3o=h}lUbBeD!JfjZINngI(>9R5nfrGkc2gicDbhGL`fk!8;QIk~E#jkh2Y#9VkL>bxK_|-7?Y5!u{(6`yfW~iX6C67|3+mlqStJkzxNsSHIeV|8&2*(>uFhQ1RuI9Y2g|O6VdS4-#K4%(%On7kvf7r#jJ0P)K<U2=rv{Y2r4YkVhr0F!kg`bB)X?%4yqnah13bYF)y6X(UknpP%R%Kzg%D3G_AhctF4XaRUfhcBx+yGgp=nA-!h7AukqyJ@x9F!({a4T>pP#G;X>c)$>4cpo{AgPL<Fdp;g?$pc1-Y?NgjfBGLm(3!$WYa>%!^4Oi&ZWgEil!7Zgi?fqJDMH5IFoQ;)2VZ>zaPXyZ_kt&vulz;7KQB%ipE0UDi)}aR@@D8CJLRx;D|^aIRZ`cK`<RUUJ--*3s?t-&c7-qIE&ijAGLV{c!vN764`;~vn%Dm!RAa|GX^}BPIiGBH3+ofUC&!qop(gEWPAWHr)_*pSsXLISvB_VK>=%l8uP{iBd&l(O|4dA6|ut(sD9u7hLx^S6fCpqD>zxid%XfhSARRzgr%eYC_FS7W7cJqZ>s5Tm8JXkQkuOuA8#@V-b6%11Q8W-``$i-XvS=v$6L)bVY?~HrrW@4?7+x|)t49qNE&cDwg8$cqZ#o*p1M>Jl^umVY)wxe&LVUFqfsPtM>=ZVz(}WQk+u}_$^yZuDb`d>YTGe*#xo2<sqO=#SZsPO8W2h;ocPg{%KSzYnes7Z@NTE2SeeW{e>bTIIeBRemXiD=x}!iai$Ac}{^!jA)jzkC2GODdFl1^dnAK)U>S~Cs8eO^YaHmk_G9rV*1_5Fa2Fbrq0VXkI3iMb58iB71dlQx8Bw-Cv5uLVhf0=y&T0&a3h}-D4A+(_!D)?EOM&xWrB2_G#eWd@J6ni-BJ4inT!5?yzhPSoXk|Dz+*?l?r0BAQft5v4ID=azEI;ev>>(*rNCR7*X2oSN=SXPiHM+q!^q|?XzA$qR)5ZcS>w-id;{M6%D4j5*iLYwuMni9AQN;*F<Q#hZZVFB8s|E$|Q=8I`#ED{__Skr^&FX%OS-M?&Y-K&FLI`aNYPG1n=2^ZXaqpHk;L{gs?sn|!QVgQ@p6!_3b`%85*ISVk}K!W8!`F+X11ibU_fE+SbpIY=0-#e{B3W3Mshmoqz^xpFzme&Sr;R<w=4|tpOiYk;Z$-S$u{7%SK5usw*9#Xo+c5>FEO;X7d=0V(NaK$(8Q#?6E=l!OaMh9sr>U98UL!s}u0UC0*+th=c4F=wJ-?sS$A=grSqbP?(<lc}01bH@@@+}|23PXsSb{h&JxHYul9$bix&cNOm^Nhtdd!#n73cOm*{|*pS@^!<6_te5l+t91@S2(@rI2+tzl#?&0tNn()5f+^eK@mL)X3pD+>#XjSbS#W%K+4+cqe{N&l&;!#maa01K&ik8n^uU6Nc*&?iLUIOi5T1z0Puc@BF51PPN9Gr&6sAp@ug8KmXhoovstZcpvb^rNn(>c2|)GWdl8xp;VJ~C&e&_qmJcdIlLILZ+>&;cbfM;3LoNixN2Rr$I$WkQjPZkiFVPYNJ(RH_-v5vMvc_ue-lV?U9o7I<rEzWcNU!GpxYu6C?tqqynJ!r<pH>pvAvqObsukiOB!l!#$VRb}!skJX?;1M-fh#(oT$11qmFvMXazEXxZ8TSz1XYt$j!i@y<dLM9^;_@YAxcP^bFlnQU#Ur+^IH!-$&x+{jm~XJBDWI;RRf+Jo<Ke9vIanv5U|11yayP^H|e^nKo%qe4ht|Pfq(Qh)#IWxP3f-|HHVhHBUXmNnEL|{M<7C#e!VEoqo<l18{5|%GhL^j;W5eWJ@<6p3Ec5;iz@rkLNP?X(hzgG_P>Kc#J3T2)X$bp4$OK+5ute~<PJyYl-A7W|895_nqkx}$VGUaExjPgSsUP9o7SSV9D3)RDbjq>LzTAFV&7h82m0dKiySDqN|f?S`FH$DN&7CU5|8Ja-FH#FiqO_anf?**^GZ#d0C_vb%bHwq2)l>5MBd+Z-%Va9NaL-#X2KGpbH{$;ODx>|3RGUB6<pxvayY$cT)L`Uk3rNPX6Lv;ffo`RT>hZ!W6@81%b-*GxUH!6C$@|Z17k35C5S4Rl+1tpEc$H>svfNR@dKYvzPl9?5F`D+x{alMK5fQonOO$~oOpd&X+##hHFB-!e1^#XxiZg&G8*T)3BiVd==;(+Pf?h+Y?IMy_dYR0SJIt@Nsy8s%)W#OdTdOy{XPJ8lw-Tq^y+?3jKY{iqhG6f<6yt$&i_<7cGWzHk#gc;BHKa6Zt&g*O~3PCEC3eka-q@7DS!Cjt&|*d<<l$>gRJ2E;O%@RZ}Zyfoj|EkvIWq$$V4Y$LyU5c0qs0gh8jAT@Lr=qUo1v8uiE-3XhYak+IrsE1kE^<CRq@suBjs|{y#8|E7+NVpGAB$MTq<m8^Lkfc<TEY@sW!=_Gv?i60XyE2Jri)#RtkfGk*+dJi=@d#F!0FGX#Q6#_iLMlHKEOZ1x;dYX*?m!P4|`XXBv=W~)C_-Ck;ffY8X1VrA<}t7@*?w&{OiQ}3N2H_L8cF2@g7o`9xeoPbL_Z?T~T2p?t|Wh+-_YOqso!SAb0r$BMa9hsED|EWKg`*Te`wBo~<LOFW>d&EL;0dJw{4F4d(2~)7IJCuf)!B%n)OV|kR-i~MHV1<FMQw_xba5-MJ+19DVHp>WME<Wl`#Sutxj(7^51PxwmBaGilJw@WfAV@LM1N$`2AS3C-$qI9jCB08!P@GQrWbR&cD+!y|_7i4D8m{dv9^4(MCEgAgOI{$6>67PZ5aUktnfHY&_1tPI1x@{(tM7=SW3!i1FU^-+2sA0bPj}Qf7E{3a7uhAGJvF7X!J-2OT;3tHP1T{sg@l`d)`+MsITXuJ@It|OnV@RKa%&Wy<*8*n+G|13Jhsczm3u-|eknrb!j}hKwHk&vyecCbZ(bn-Bb9WxZKz;`qGPbpl@^(VOw_@|N<ixCGATK~N2wT44Xe(>RW4FXL8c@uiKF^MFr>{$src9C{KcGR%U}IlVQ>kw+S*Vq{II$gnb(EHSa?QDo0=Yg$*lu=2S%INGno}Nmc9`>8CY}pSMK+)7aJ^*mi}-CXjR+Ago;0_Q@r)41HGh%3}h?90<udo?^3k&qN>R#)|md~6$7UHwE;-2uMG$aF$2$M2zeH2D7(zumitOVQ|s*MdB{jPDVjxpJt&YE$Cc+2wsuIoZhCG?%i+P++gE&v12DBl@N)9R5(?9RsIiC@`B(144-tpa?2#fQNEa^`T0O@h(vpUs6Kt}fQK!rGOFr&P-|I9W`R6E-19qH)Lfld-P!q}n#HjQ$J>x}`7~EPtAU#Yg6r?D`X|Q6M`#^+gh@ei6Cqt82FT@g9e~)m&|3-Mn;}v2NZL)Vg`c3s<df=s%ouFaLd@7$G)SqPis70<zh?*(Z!T);W97m<Iv05hN3o7Ctpfi}Asd)zx#l^Jc2)j0MehiLfgfV5dK^hGgU4idz+2VXZTpD#?n~-%RLMZLa!DI&=hR{hl#N5oXkE952{T(@j)2fHUKMRB;=NNiih~q7A_k%E>EKBfBu`wXI(S?K`3Tb1#pQVt!|6cT(hCYit60GrumIxuWF%gumnEO&@@!|Xr!B<ez>9d26b8Oc&EjNq4!qTu27u*p(VY}-T2K`2ep6Z9BZ>YSQZdK-x#nd4#FH+N_bOlF~Z)Nq|*sCKHFUz~iI|3-U;ajG;fV`l@yb`nFKGxZTX9?jtPS_kX6v5o7;!mI|Hqz>k&Kso7Y7QoeM3=bgU!wmOyYwFG#v>s!Z5wgG4YA<ele+)0hnlM2GD+uGYb#!e?FxeBi-tdb=A9pfaw@RH?TReaqWPg9bObjRt_yh|FdUK5!xa!IigFKintaFV3=$kIuf9(kM{cp;v9IeWnYIF+PAK)PkeWC`Izci7@)PuF-O)Z&RIml-!=T&G_NAn$>lq5;3+Kn`y=)KMfgMiRC?LdsY`|KC@9!W|%yj04d*C%MGq1X`J9Ga{IUTU=-_e8#tix1d@6l618sY5gzF8&dTC(#1n@Y9Hi3AZq&bZuJX8{dZ<pk=(INaRa4jX-R1|&4FraHDB(V^&z;(v<#uR#C>Nf(O|2a*x2aLGk)$R$B1){$Aa(Bb1bNmb;;tB11)Hp?p4m9m+b7DI5^Md-4B$zjkn5Ldu)r2*PlZ&R?jKo7Rc^FCs;0;?~hw;EbzS6dD!{Bmoybqt5NTDN5Z_@_st(oVMJ_BKVo>V(@=bf*<W6__nFLXaLe|M5R}&#t=0jEeqcWy5G-v&ixuZ1$#Fk<MSzS+O#4C55qldS)7nhUC<`cSv7AHIlaC9fvoom(xRKpuQ18wU1TVC>|Mdw~@XkiO77O2(~i=KnS_Gi4P~F+8?9sdV~1SnnfgSF+DQYG2GnMOniKS;8-(zby-JO7z|>C6KLLGlMjMNZOj89x(CB~e#=1-ADcP=si-LY(SIN3xGU$Yq46PH2uxAxs5GWxRQ_@vzoy%WT-TE=X-qA0ic+r^PTYm0Ja@aIF3SBsb$<<rLi^66);!<2LHkmIi0CVHwQ9hyB<U`fby{_w2^Kov^X-#cTW&+biXo<P&m`(b2eO);d~{)HXR0bYZ(x#~$M6o|w87jESf1K}Yx6s>n5^G^LSA#2Lt%r$Be=*&^D=RS33O&C(0UjnW^(Gp9$va@Jk?^|#_5~jDGE#p<PLt*?3TX)Fk0Y;veq_~k((mVDaUcg9OL)JjINR7F<il{(jcNWZF2!s)(4hHTHsD+IQnF!-!y@aFii-^ujJ?LzPBd<hx8vTjw9Wwz-#@kwZqxP70Qx>0~@2@U{s<(YI^Zr@wfk;Nsljo@)6-6ffNY<tfWsz#P_hFJP8tL)+VzKreiSznj?e_xn9HYX(26zX@)CfqT)loh_}l!k~*E+U2nV*6Tt``sadBSxuakIZ^;no^v`NvUA-?8J@(=Btz_?yh2`@T11qJS0o`#kld-P`X+AyvJ6)SuX|UC-5&B;<*3h=vkff6S@<d;d{RGajDzR843)0VET`jtTBQgKLn#pRNhG}vVox%~-S0JCJJy%a62--22fQQxemuYhz#a&TLCwGIMW?QZ87?|*R_lf=j3g%VNli0Fw{{kr{k6e?(<W5eET}ItVz+%zULmv9t$G~${hVF@M#V5f=Mk9g)IG5(kM74NN-!`{uD{|KkZ2vw|wpb-*HK{L2q%V3izf}oio^uo+RGCuH!Gak#fC8y_lG6YNXd-G5Ywhxo<$j?=caQBjlokIHodG5;E89wm7W;wYOG)ul_W5BNH$#F<P|EI-`EFX~g4tUVa=dvYW$tj(HAi{EP3y#k{_JL;f5RcJMKG;cjvYsL_*EMfs5gGZX<)zxqnBqGHwomIA=tM3lc>YDWa6v*z(|2E#V1u(fNHxOKk>@Vtwc|7A!JwH7|tr3NS*}5V5tULC+oV!^JUidKdISh?}$$5Q!`7Cby@1yx&h^0eG5i9&AQ^rqzdmFaT}zp0WzNbUxJfQyF06|_E1lrrW|YWjDp6IAody@BLR6PvHFrhM8~_?IJD^E%IGRzR53Z(Pbt@e7RP(qF$zDPF#r-|r3p7C$rihSDCaHU-}{fX>J$^6dj_B#;{fQc3YW|V59eFJ<3tk=y@+y}`fY|*wi1LFW>mV7feZ!q|AxB%fVlrbgdielPTc<2TtSApOl4hOAOh+q0Ml`Cf~oXuQ9M(S0Y|?ZyFgXMtPi50JGX{3e`2T?X7Z~7lv^M5FM1{6N-#4w3Un@XOMu5vHVC3?=Q9QBR>Ht|q$KV{{{3e6ljr^FJNnV-aZRKUh>Lj&B(`PtmbU#j1hwiYp^lXbC_R~S%K;N&Dqzp+9(D`!Lib{s^vD@wn0!w(g>dj*)xKQaPsxM<BY?opOZIbe+JN|6YE`S^h9%041`VxNx6H-Ulc6voDZ{{<lUmDAwnoVB46wcLhS}iu%t8GsA~wCR^q|Wl#wgkLG>tZ!dSO}ZQcXvE$0l}vTs_u?ays%$@R$p5#^8jNz*C}NVV;H}7cQ@yHE^vDy!xv?syQ&LZB0G4N)E(e5ekC6PAo@Dzl2_%t+`8!em3sR*Fc8mfb!OcrK;5!iGG%kdZ~cAzI(w9U;{h?bLN%`?e$<6hS@W{cBkZhH(o9wu(Sk6j=$C}fX2^Y%5!rpnGSg}f-Y&LuyDeyo;D+-OMo_$?x_dKROP!}k~UjAYefr`aRvf!thUNMB*oSxv(6U~*15Db-fbSGjPll2O)-Nrk%MzUj&HVuevYPOVZlH-Fv5uo^yNZQsAXi7YZ8pW!gi;U{W&ZJO()GO{^p8Jl0zGVG6=Myk|2U=IDSe-C!wwSUy&foCsQI_L@zT7H$5{3Au|+u>H)>-yV8b?$O1ctpiveK|5=ono}lAf+T!Z+Qy{fiH_Zv^`iC{7K=5LH06U;s6d*weZFaAVr9#EXVvL^4`T?WEFm-_<u*@Wie7m6~hBgYT9+jO!!2O|99U#TbU;%XcuNNt)73f3JQ6G32#RRMUspIYL<~4(e#%?8!f3oP9=vY(hwGFBsa{%ss4<CFCs*ig?YjF-ogyp;K2?6aDnA#52Y}F~M|7TR!rU=8E=S|)yz=vv?G~Hb?wu$Un19ASRev=t&M4`oKmJ}CoJA^Y3KRsAUjDgLb-R1#@2CAb~={$rSuG5^c1EL^Z{+MO#`Y3;*OmQAv0aJLWdOoi+LwL%$gE|Qz8yAQ4wxRh+Tmpe61|S2QzHF2AL&nNzLx;L7{g;t<7B5hq<!4vx$pRpsYAd2>;%3QY<ZBU<eYOvk-_OQtce{C@RG`?Lo8w_OHygCSkjS|JStYJyk3kI{5naN#f-C=S_^q7u;EU7n_YcmzID}b(^ySwB5Xb{taOokQ0Lw7on8tYjK8vkBH+>ipL2MoHxTs@%W31WlgPDFp35pQC7i%(fA`u-5rv4`7RQL9ZhOzcUQXB$-2h^o0%n!$3Itk}X1s)R@d1flRuG%n6hwuwr>B)?Lu6BWQ6n(E&ijo69!s5CkN&N}DPC`cAL#F&`^0K=mtFns7GcswIirkc2gxpN>#nPv@X^xNoO-3YjInJ9aXzc>lGr1SF8!zlINsRW!lh_XR;ERAk??m9*E*qwu*F<^ZEy)5IRjG`Nqhw*oG+Fa=F@-&6PK2WfFBBk@F;62JOpyO06;VTfUcQA>Y6(OSCOyeiX|t*^l{>LH*k(qblpt>~`WQjW9;qnWUQ|g+5}M9*^aII=50NoJ$e>l^<l_Gg98@0p3-!2G4~^p(Xz#(a$^(VOcm&`MsR>SB%MX}ZMPkq;sgXg$a6$0ag2Y0#gM|wp(aUkrripdz8l*pTng<aidXk>Wp|BRA?9(FSHVeT;A6V74TBl_4RqRALxE0ZyuaC9K^U^U(UH5~3+F9R!jlPZUHFK2h|4UH(n|v>=zUs8=LcYg*!(2Mbbs~+Ot|$mFoL~t5dM2w1*3J<Zz+BzcgRq*DFB<q_1F#j<OJOm2_x>sC5=6qWrzXcCpy3yg9j9jHKbmcZTUa%Q=M%>0ltNs+*)0sRe(7u(>4_7v1a$G!bD5}Ig|V9@U0#9~b_W~~gB3K_tuG&&Fc0?|oz_(LnquI=aeDvG*u)idye$leS=z+_KoEi__FUXT?-LLuvhGTHLYLMTFDy<yok?pEVnAa0F8jrA=_Q;K<=R)1$(pe{pIZ!54`Uyev1SwUn@#+ynWZFSD6t9SEMwZDL|VqS*$_`)8_lV0c|-P5FgfGQ)A6bY4)f|9RyOxJf<b{mfCDUr_w=95qR1~N`K&vS8l*Y&qfp+yYvGuSgiE%hdpz#9oi{GH98Gk20%5uf>a}Bk|Mlz7d)V$%3_)h)$srXMb85lXV~~OG@TL|Ye^o1%@fM*37NK}k1Z+3#EAWyK(+sdh^BWnTW@H0~Tyzrg@Qru?SzceyRdyc<@*|Z>z`Lfy(!_BNmiZXskHexc+zM}B9nXSG3R6BQm0u4VRV-eNo|Tp~;9fR{gfW85SND!<%7u#CWxCdE8Vg*g!DbCKb8A@d3Q-08%6K8Df)akAMZCl8Kb3AxW8gSoDl9ErOvM`eEjreQAbVW#cet!6Wd_bH5+m$8dHnvKT_VW<Q9XMP6=^+8?={4D*MPZ1B@(fC^NA<O4FGbphNZfZ3Ch`QWlk3W|5RAW8iABMlS`yJ9xWu@keZs~4<zwyK`Z{KgUT`R?lV(%bgvH1=QV)Dtkhx+gs51<=f$|M$o<iK2`NaHS--*`Ir;S0m&*7+m|jJI7Dmxo<r|kQQ+4<Zi(qpFP({?CY=Kk=u1k%>Sp5md%%H5Tg3wA`gdHX2tLjj@pGpmRMMgh^NF)x>Ji5iCXo*v)GEkIY&#@vn0=L)*YJ?SVvCBC1R55pL5B^XQGcwkbG>fu?N0M%m3Age!GKqOPktICzo{P;jqbzFLo9+0;PvM%OZQZ_OWRNTq<?iN-WQB=`7p)NFQ*n)CiqLgYP|ArWomY^k()>{azMe?AlOMWFf**p@+X)WvPB>r>Fg4Vf@<O)E9-O>;vC8cZsCGxu`|dA0yfwmsXfW7I2~F>L)#YR@81xX!)j=mA+%pG?F9ymy)7J2T`(I!}3eaDA11K>RlHMVyk@A>1@ku>$rS2Pa;x+(Npx;1yvIjtbTICYT1qJ(Wz;z|$XvO|2=r7Y5Ng>?iut#|c<R1|^2zOi2Od=x>RNUisP*K~_XTcLgPNX5oI~Fw)=<sdHd5yw&dj!$(ou2{F=~IrGVSqnbq|W}wn(F$o%@WvnM)143e2xj;i;|!{n9xbRJ>X0(B?~TZKr(@Og9zz^5bkmZ1l(2RZ{>&iFNZB~#b<qZ9H*IEbU#j2Y-o;yp3g5X=o(_3G3k<TJv9vnIXu&OkSt}P+hAr8iD<wj<+?q#a8B1kSh`*^Fkaq&fzNc#IspyhPkBdh2^AhX-l>2kpt8QHiT)=b)yB+3l7>@|>CqL}V|p?Jp$}TRnebOS(Ft%{eYDWkdLG2=)U#qZhW$D%6DEO-!d?-_*xn>7b*F}QjUjqzO@7ke=tgl2(Uq!<d-K9k6sLI?j6>I_{QE3<`wJkc1jOQ+^huOx34qFDN0{zeRT<}_&C6Ujn(1Uv+ktjVl`X*m!{R|MWZMd~d2eEm94iiMzXLb-r0rf=C__HHYeOxzH*oDUubt_{)q|%msI&5DoDkEYFF+n5s<huG3p&zaPMZg9gtNxC%*0aO?;jX8BEHc_Hw}shT}!$z{al%T#Ev{)PvcU+>7aD$UqQpe)CsmE7AZ*D>!Q%gFn2M93rKgz4MaCYLxh@!@Asxt{??KYz>%e>+{geZ4q#-3u7WBvMnmsh$e>GlXix9qc_4;+R`hHEmV_$Ow&Ro_X1g2i8k$Mbo+v`Cl8bc~&|Yb@&G0X@v7@|w7JW6h{VM8>=JpCO*Pq<;Lx<szB<73ft~_h4tizv$qS>&WV`t?5$jaj?j>vprAQby<+uW`PGHOKdi9V0NvpCKn41&2sQIR>f6XtVK=;2Z0P3D#R!6@|j!)vaQ8QBDO0$_eP)h01>#_ExjRY*el5X>qWJ0`~YOi^{We}nH*W#^<p$Y~3|2puX-wArW~qMXqVW_Z}P%xx>G-m3V2v(x@H3U9JeYV}rLvSMXpAFQQxn^W=kIjAOlLbH(Nao4@m(XobdIf1{Nj{6A>Ah~GLrln%s`KLd))t0sW<!7iw3fq!|FTDxlYf>%AU7057`*~J+!fy3YHwnWpVuolwpm5l*w-x)+y{6^sK0q|9vQ!*rNHBNcAz*3Kpf<t)KnmsLmZ<us?bx*GqCVXcFj2g()3`(=iUr9E)~Kp6Kf%K;K{Y+_*UK(hYVq6@QdC2c_Yk=ycYiarbot+tR&KmXBN!2`&|f8|r57|2%t9S^<Gn`{7wE_5Y*=fVX*KYuZA!Nl@r7xE^%A+aH;ynl)hPhK7J4-LK);y{_6N(c?e<92ku38G-ZcbtttG|+s5$D#dZpbw+@fe6L%h=Hf6;2^$;K$um(HqW(;+kr4t%8wn$4yU?S~C;331_XL>Es-N($|%o{Rwc%H~)Z{)nh5_Le-f)C&|+F$wV;UmB`0Gm?I=lH6bMm!$8Uww!TO90)#7mHOP_R{>CQLB(G)HULgldbkxiT@R-)FOMa?yBZf$5gPURuRDV?B7gmt-SXUwuS{9D$-h2LEBwT|+FEK}&a)eo7nRpx5#Ur9slxyx2S&87b3*Q``-S$EUOMxpiFOVB+OxmMk$gjJD99wcsNBs`Q)&Jb8p6izEJ^HLqc?ITs*|bE1CG0%obOux^x(F=G;{G3oUR0({+Eoxk$Mg-odOWg#Y(mKB8dHJ)jy#8e=|@FwG51SX;XF%zQ*f4Ps()C?~vSlY?r=@@=)PQ$#2vTT?|e)ohh+QVa!c_7bje!@4T&ezV9zhy_yiP=pJ?{L2301*eh_9TnD7@lOS->yafruNe%m-lp2sKP2w?qn8Ii#b+`DNz8T;v`S-X-A2ouU>Jp>_!ylGB2KXWefo~NWg-OG=ZUvLT!wpbEyif+v5KPgqm8ND^5#0+L{5MeUitx%+WHJ83G=_b&1E(MFX?A~hWT|RGZV`@KtVQJGOh*0)k<b3k$WRV(N!EPsB|_zwn)CLoP1AJQ3QoR{7oiZzMYAk}S8S^yy0qi(8M$7DjsPUQIx9}ef6lzYBdFxz;i}AL-S@>=fB+bvEN_WV{<3zv&d*UoLe4()`*SH#IO)a>ZMv=-<&n{|8mkhp4jRfkZ>?&}M;Ou!f~l8QLtSF4d?wMa`Pdr=>vZI_*==4zWdEf?ld(6mO=-5BLBpnhMlwIeo<o!t(I%W>&ra7t16^ZPM4@ZU^F;jh$s-D(^s0vM1$b-#k6xOkOf&FEMF_o3P*W4kE9itt0_+=^>&Edyo(Cl0OU@g!STMS5(eG_0$ol(AB;A>yx!bR>#t-k+1B6!=$`8w+Rzv}0**TuEChGq{^1+MpR6W1A&9h1lw2Fa@ngh$rsOD}g?mgUBs1`;5i=^g_aDKS84Px5(kelq@)=h@4pS%yfXsv?aPkAVM`(J_iWx8}O{LWTLy_tWKNS5g;aJXbCF)W@Tgd5@vj<Vs-426Y=WqCAw;fKZvZwtZ4J$ZLJ$Mi2PBnAJf_7FfJ_P|}>#*#CRt|B*0wVtHgADb}bZm&QN@kuw|CLjlW=V15|#`EWvX!SdKyox>K{nRUovyOk$9@}KfzP@O5DXW`d-3TOI4(0Oyhu!VKtl0!(WR<qnc&upT*Bkp=E<e>&1CA2Vp#OSeEnb&*-%#E5-4qH+>gjxYG&0F(Fib;6l9bgA7un(}R3FDzeFSHb-C;g#f_O6C4gHY*BT)As*0ZGDoSFiiBJ&jfV}h+^g2YDJ%Eai|;&ez%;%pG-#uL}2O)&S{I)|KHIAMjWP((H_*qx&!6({AN8PIwPi6}^CBTdIFlX!BRO~wXnGywIGR^x;@T6!%J*)bKL(E4D|sUxR126E5ThnmLz9g{d<$N1<%vIcl8od59v8ww265dlRLWZI|-eKU08&LVmBa6D+@LX`TBb~a{<0a%<5<1kVQ!i)S9s$6_l!FrTWWm2DMMir0j@XSo}_w1AhZRixlGj)aK1G?f<Sfept+?T6l;zlDBTU8(#<hfT2tJOww?-=NtMa@}|8v4k}M<QZ!|LeDF)VdnpgmhFR>$GXyr(+E@kxHQh%N3`vITT3=p2ze_9S@Kcax$lTI<KeqV!)_RSUxH*m1Gjxu2JGyulYX?krfZwZk;t{E?%!mU(c`=^^I_mKMjNX72>nT;*~^*+)stza*i%}JvL9?w$b6i(aGO#ht*Y#9Crh+zt&?pt`1iMXyAO-eKldqt{`9Htgh?M+Vl-6UsYlAfk$tzOH$cnUiLtILc`rMZwQ+I>zsb0L2bS0%Xom+#SSsQ%>NRgbP`DDbQ?f#QaKdWjUwDiVqw9(m|U5}Z?YUeC^g2rc_XlfEe-s9|A;r~#@BtH?Ds|A=&WTo3j>N~!+>EA1Ma4a4A`v9*csV;Pd5jQ)a{*`qAU-5mpB!R>_oD_55x7igxWG`uqbSHBT&`gV|5q5&}U~br-2CHR}x47f0Amig$M46U5_Ptm)$Jwq%aqfp@cW|A)@}QB14T4!U$aRiA)*6QOzdJPi=CEAuhwi9x{S*(~;D5+D=88HNN#470l(pwi)z-;f#Fq0)trb;zgiwGP8WwX~utmleQx5NEL4f)$yx_rTq=1GLL^->(C6a4lJ-D8GI6<H}5;2;2~v<1WDg_-DZ-S%wNWYZe+<Co~0zK<hD<0wKp1<Lrp0ShgaRv4-S8yaj^9<sby#Ts7bXLkQkqc@bHLJ$0juNv{*Pn&jhSu+K;1$GuSfv1)ox34B1`~24)+?F{ssOxgeeI&RuUWRVqwGb&Sl|Iib=oJaV43-m-p8va!4R=I0F?gc_^f<nhY3Z}+RpX{~4mFS2kj^K+XaoMr?bnYuU*Y-47@h7#hV80K4lAJTf`IAhJ=)72al^ZI7hc_jIsLAss}1Q%ymQadp^eXiD__2S?ATXZ^6P~j?Kgy!%HI~;R9n0Uloc8jET+cQO)<q(=9Hq7z^Fuv-ycSFlIr!<TG;&QALpdn&B;KV5K>vOr!iJtBiU4+5A05&&V&g+9B!oC?*>~OcV0tP}$i@57lPamPSE^^^MEt=M0pQ=zT2}mb!T~10Vk`$nvYh59d0sr38QLEpCdi{n)vK+mxD`;!-Aj1TPMq?z@fbvq$;@+J7M0W)Inj<&AU-(n+N@R;P0aYkDb_wqdF~^)bl7s9pN5jnWzre+xO-rKY?I?k*vpAhwI%@xd3WNAoKW78>hem^TJ@gWKJH|$3Z2XYf0ns?Fmc80d@<Y`YAZNbQmXmyHCT$q*Bv_jraAW?~z?(GGv!keNQhr5qEX~D)$LwJiLgm(7Z2y9?zG&9hj7^nm1Gp3q-UzAT+JjW#c>k|{6QenEttzbWxLloPTO%*9LUTrn4&HzWDe0)FD3q_1K5BbqAeu+PEl`=p?$CDNzql;}Er+|`;ZsKG83`Nc=-&a|AWO_3-9^s>8eYuW71gh6UhC2edI<_X9Y!S~a_4gKKO1Qp=4>!XHr@zXp_U!D*G0cI6CtlZQH2gpaYo9~j>DV%l`DAnE{Lc%!Z5+qmXsYt<#2Bh!`<yOmIt_+$3(qC0{hMfA8hn!3*DcAf^0%(&+V>C*O!)TJU(m(wrvLq4luoz3%a7F2goe|Zjz-84Ftp{I|6AVXwo-V)*ac==*&~_dCkQ9<LJM5{|YI|-<u!$goW$#0@SORUw%_k+Ddnf)7BL;y@!U?EiGVSUJ9s>#MxOu;d6PIi}J~UCFUi0|Fzw!`V@v`3}PD(HFlE<6{tb+o&sZMT@E_TT)-hZ%IZhWFhy}kpz7E5%670HA|rY_15w7)QLB1wf(U(tmrRlodP6L;s{pZSo35L#US?;6A3j$2#tmgz$4TOhn=m7E-IfHK7=HIKH8VsueA9=N)zCs*M{R|HqFc0j5|%33L9M#QIF)}O&Bu-_*`NaIrz$Z<GN|WOj_428E^&4xjroc{vw?P`MPPl7^5~?cMBEd<Y>?b-V*A8(Q-G!tsUU76w(5y#qK!-Y-O6r!kP#PuZYv8C0A3&FzVo4|?z(c|iR|QouOz12SmL8ZpK`_%Oa0=_k4hCCnWDucm;Xg@cA=k(j2w9>bN-Gnkg(O4($KvyekV9}`w{Wd39mmkL-t-H?2u!%MDm+fU*H%}9sE$J5~K@3$p7mHDW0^yEUw6CzxSblz6cx}%zO1xSZ`o6!p?+WwhoiB7S6p@AAtLbR|supxd=gp0tMQVzZ(#u1^j3f%jVsWk}MaEhm5_~XYmYhIX(zMty+@^1$g^%yf+!`7uTi$QnjO{nc?r*V7K)5VNi%k`Qi%;WiEIXcH>=t4!s51&P`YYdB!b`5lX9iHj)T#Vl&DSi1_SoH;l-ZfHA7$E-t-5c6rEz&k&+MB4AG$sPt+rne`GQGdVCs6{FrD7SU(|)w6)M1o2GT!QQv67)FpvK|~0d8Oa_&0H^gG7zvROUYZj9A)<!pHN<?V0zKVfP$-J45e;*A0>2~;)Zu#<or=VaV9t|5PnHPf2`Z8}{&q!u>D>kud#MA1T9CG4Vm#=-mS<f|Nx^E0ERW&uMHztVPT=RW>klYyN4h2ay}xW02mczjnHTNUbRq95T<9tn^#l`%x)V%Vx4o4O9b*IlBaU7P50w(3Kt}^=SI(|c3}q}Axp_H1-%%v`MG^mc?%^3+5OGt{gwqu^B$up?!3uVc2r`aZ%32I2@5uMhqDNkxch)*1$)zZ=Wu-U+F5FO|fY%cYi3@-Maj3rH5-O7T3c=R>D-hx+hIKasy(aa>T;oCPhw<iv&<H|{VsJ_8YRXY-9quHPSV}IHqaa<^YY3ztl$e*#Q0Nq#wf&=uygV$<IX`xw)lm?;8F8t`5vVTBE~b5&RVx&b3_4f1KOQY&^nVRZtU>#pUY?WhKR=}4V?8|ADGJgbTx1+KQ}3%h2N)V*VAX^`QRj2s_NJ%a{kPT>JoQ?p+vaC*c`M8!38HU&u(17F83?z@%`ONicJARj1A65JtRXSyWW?g~F%iyfXtNHgQf#LjjfFW0SIrG=`mhBe+L9w1-B516{F$HTb~XG`7RTd~)MpUOxdt@TaR7oqfaL`zm!}bw(&!U-z@|N|Hw3m(>JrCML_I5`4Lt;<#**d6GY0s}@YCXskklKq?<-~-tbcOq5m9as8L+F=GA?$ic_iLR_)tH{;o{hh``#{wGQnYvf0l%zKENVW4K3|kMc7P~&zi7GjbJ7ndeL<gJqS1qB+DmHhfPeMD<EOg#aFxoyTKE}G7tHH(TDbIChmm@T5ne=I=Qr&H3St{2Wjs*QUNG-E;*v6f<>IqbgYvov?YrKreT4z9VEdpQ!GTYI8a#c-h1)!AsyxK_rlm{63LjMy6<HG>=&U&o@JP2tz4z_6K^sDFd-P^fIezi<fj|ZHeIbQ8bq`+meILL6eV@nMi#kvW6xon8wO&A2k6}JR4~DP%*s6CS^H3_QJfc-X4%4g>YkyAWV4+?`Nq^>hK-BJj7<dfZzoZv0rYWxuYzsnPmDfM`jb=}LWUB45g90VD8A{9pD=LIG}<`e(Nd?ipu2X+4a@S(+!RkdKj23N38(X&Rd6LT(|Q(%07{1|9D`hpWI89{aU3QOg@TtC4})<?WeNrUos|}l(*(cccjR`OI$BL;^pc}qzyc{n(vSNK6Jr;R(A9p^R3fTzQMZ*#5M?=o-~(@28}?I`rM58ex8<C6J@9=%4*+#V(Pb(o|DX)TdMfHmeZAHLtu6Hu4FpR5@)Ec|{1IDM5+W1j08zM@NIi-k=|jOl=|gWFiY@E0{9i$bESubh6n5bRm)s!WU3>s%&W^~((Z5jDN4<{r8rHZ)&uwfBOeyg}bHWjQf{EN$iA~0!#%M{rLJwgmK3ir!GG<Y0b0dN`wx32Hj^$jZ*5+Ao%O1wjCS1l4vh|_reX<9u<_YVVF=2oA0C8_hR2v{)NG-xTVL6c*%o;OWxN}nDSmAk!om^t<oBdiMFm~rD>r$mD!TLJVOt&%Io2EW&#3X4E3cxr+yQD>ho1XX0V2<eiGUt3lp08_Sx1i6>bONy*2IpYbwojD7F&9)=f+W_*LB~}u0jbE+A+z8+rjhR9!R!#WF9HHW`cl|Qj<z82E`x}9MWDcQWT8O5>HoX?*VkV_3|TP#Mbz?>XC?Z$Pa^sUF?RI(OSdWbt;5GHF1$Z6^)2u`7hSb4FbtT!|A9W3US|qk#`(P)Nd*&e?`T?lWdP%*o|m?;J55>WnmRIMiX4l+wvfl;$DGt))aEk@q^t}HAe$)zn-+KNg~n|YRGz-`%@p@5sW)IVo)$^-{Er?*Y4A>De9(f*?NS6SfLm8w05x&VAWU-ZMuofv!Z0m&(meP+n&K)c!loSwQ|yz&>5asZJVeUGMgS+BNk{-n07?L^@FtU{+;1w$Wq5n@gLyD0Brqy4T-76y;ebd$Fsw&?oPSN}^xR|Lh2D;e?zh*dcc{JC$9K362WSQvyUfj|&X=gFx48iZNSfsVZ~%ia1{hS~!5%rqm7{2*3Z7~dt?Nz_D^|CAp7m4>$2FYATsobc%#r5xZiwK`3&RmkKB>CoYKRZ{QIUCHnJ4u-3>-2z8O^6FjgG%AeP7(4beT;2{IeN5ojqwP2OI~Ksy}C&0h$j)epc%-T-H;4c&bur7*cX^PM!yQ!t6K$Bwq6;nOm+UQA!3I4P<a6{l$fgi3=56nBOm-Opx)AE6BM@N!PxFiRssJ<cKQg%Zk@6{$p<T^=d?zx|*>s*Lt?1(u}-|E}6WBymUi?_PoN4%ji7=D1()yH)b@)zd8h?m57cDU95@(0NE+|U9ga{;j+iX`V7d?5&;Vwm##<G*}0ECKJ{YjsWP7099|$y^+Mf}bi93Z=Rv*F{*h=v@ak=e9llsjH6DJTQmE;moH2>>y>a~Kbj*YPdI&Q{IfgZYV}^XxUN<YlUK$JZyK}vRbGc6FKotX!&b^}ygDmxu&`7hPIp2>&Ap5=7NhLOP?ApsuU?N;1&2|_=?@|cSz}Zm2e;hewW79iRS}wq7APA%_bMw=pF@x*w3n6w{C`p8?o#)aiquhJ{d7%65q1)MJJ}cmo@BX)mbKH7P_qGD?z?MG%lCPKQc<NZdD>)h^0g>ae^2Sx<076eE?kAq|wjsYb&Y|_<fq6ll8wX0z`=zEmLWn%e^UD*7cXyF(d3tA#a)l+|OB^(F9dbHhWM{ENCZ!<$3=#Jns0lonD>&?Do`>djdAM4tX4JX26K%Tj9a^K%LYba}Hd&zF(!~}7ala;bYf$>@^@2-j2o51{v~0yPl5MPXYMamX!{T!Sh-0_fLGa}H$-FCitRn#nAE!z^i(`k87ZZn~Pr$L*jKpm?InveF6?WwpWII1|OCWQH__bdQ$9mD07GT6r`*^;tl$Fly;CGHll^u$Cuj1Q7&Df5}vQ1|?6f7FH3jUj0E;XawlA?&8l(23SAZMQ6rk{jX*{6TKz?L=d5K$)Qrap}1Yrufo6Y(q@z9^6p)XnZdYiC|5JBiZKAJ7>j4tNXhcShbbLo1&4UJ(S|=8mc-*C!4?If!yKotz)i8FV*`i4W|gF}^hoe8~N-{D$OZ0@VwTlVApb52z*BezFwJ;k6a}Vd_H2r-8Fv)5FJO({D^`mtO~RdnBYy3`S1gD;f!gTl6FuvcM!8hbJkTUoC-tcq)>kzPppgL*j!_Dm2CR_TlnHD#z)#9Xi`Fo#SFdl@?%_tD5ZXiO6+hzLwqai;|1{sVhW(kiEaSDgKSQPUIE!UBLGCjIIn_DQ`t`DJyTHH_^=^v;HL%5LLYQ;Dzsl;+Gqh&D6QcD+rdjo54b_6<8N~KgR}866ny;0&u`ZRv)p=uvF9nN*H5c?l}k$ctr52O5?ZQj7Lxg6u8L}nByhzfB`MA8XPF>1**f3cgJ_As$zn(+Ke)qR}3-QFXsyywy!J-HJ*4aho@<lVW>qb3z6#@K93xxfpShN!K!jk@j1Y!n7P@qE*zkBg_f&2(-=}dtxpnSdj7V4XB}Ceo*Hzl+|XM7Nm_0|Ov_u&jla}KBzaao9We?FMFb|`0DZv8$8426uC6}M7Jk}vb78Kb_7tN31*d5LB1pC$Ikb`Hu)r=h3ecJwN%p~-V$e!DI}r!QRqt96;sjSmzA92+%9os)r};2#0{Kr5%;IS{NJIIgFpElifjGzr{LH$NDP;BF|Kf|8OR$pkf+Cy`BAQBE6rA}Sfd!>z^NX6yW~NJs;cj#AZ+acYu7C=(;U2R2l&A^0s=+h{b1Fg`abA(o;h566wkk(5Eo|zL#|gm4Ke|Eerb|j}K(?GKA~h=Kp+;>x$qs4?uo$7vC%@^p0}WQbz5|OCrBt;%)L-QMzZ>vqiPx6qq+g35u*KI0eo!JEmW!^2n1!*xIX}0zbo*958Wp;&$%UeHU}QM4H{u|w7LtS?RJLwOplu+u&}S^96&W(6p{84Wj=k*`UX_|t>sunimtrs=oRYj_j3AjoUV{xlMFjQE(*dn<`G)94oJCW0njFL>g_Zscd-Ck`KS69Fg`}W`=4@7BTf)2}<wSPpBnU3zO6>f>-LZ6qriiLb99(!6KKxy%*_5%b%dZ05=gJ#G>$ETDZim9Pz&}K&F`sM*5b3I=&gU^Ez`9DQ*5N%SpS683w5?2vL@Li-V5!Q0aDZzlKM0)*VUh4XuEReR%ZoK6Ves-GqF8&_6QZ^#9ec&;c7Ce$Npj2pLbGVKdA;NQdRg*li#6JFKW)Cq=a2Okef1Rd9m4w3V_7)(r2>LkJ6bQ)viA&pVBGOMlJSkpZm0r>|9igvOdhYBlbmiqzE750avziGcf;K2EGcie?~<iq)jTziPO)@C!9XEfOd4>E#@h@Cj&x^C9mlEAabZ0n_PqMG7Qx$khL~tKTSTQoI^PTwbja%r*PuQ-5hh^Y_c>$;qL8iy;5Sa+mJ!cw%t!dQrM}&OEfo;Yli9{1f;eL9_0`hY=ALXgn$bSbU$kH+){Kspr^+Y+d`~hNgFtlNSc}=*#ZVE$A$25Xg1_|XB~!-Ly^BfvW%d*{^_1zeb-qUbj>o#WY(4jZRgCpedJh0vhi~&%IC`8%^>m;obPvkV7dIQ1>w6+NAxuK=*+i7i&VG4Fjq_MBiQTPxz8pp(-D_UmA)a^%iYuk+%hXEQ)H;RdeSND-A;#2gJV_XB2EabOzp>mcQ(F=_QAs`2gQy#CuO+S}G1awPkRJO8Ys+->Xc@DnA|xNor@(Syq&3K2QOr^j+nO~3qwV$cAc37hov&QMUvVbNoKP-ndFLK)bC@rzu)|U_W($w8AMl^fJ(Zjj1S&uAH##6oHEjS4M3e+XLVyS$O>anjysbs=$K==TTg<J<UW?~>rg$Pz?vT7&+1<S}rMIL_^{429076(Wc>`Gkgagr0>)4FYEn)!9;BRWeq%uYZ8*Qwcg#~YraMpy#V~8j)R4VP19)H>iBawEjkJ8P-y8{ObB*^!0S>LqLq3pMkcD2+!!uLq~CxjKY3T3TRLY9@bq)_sUB&_7;Z^}mkI`9%pFHkt8(;26g(;4+iJ=z>9NnG^5rgGu;j<88|{MMCc!i0$l3*SY`l3EGn{AP*fusZ+$@A+6X`@Svo#yk!i(;0C_+(tKPTxg8irtib;g})e#lyQ(2VjPFcmrubqyaxMrRvRJZ;@<1l;3G${9$=Q!wKp5fWa8vWEvQ08%uzRL%Flm>!?iN4uU6{Z4>tUSEWSmq8J*q9a?vC0=5K$VXm~iz#n#csuXGw#j((U$$FT*QLn|rf!yd(=SeQS&i!dIs<)I9&$K9P=q1%UthXu@IC}#H02s>iBItFu);PI_ZpwHk`f?b8L|MF?%p;v}eLE#swbl&7#;Of4)4|JpzAZTEV#j>Jr5)zfmF}d&F(w(RLo|8AdsojxSOuWkbT4JGq{q2${??&Q~dd8RU-{d0UE}6{;LK@Yl%WsVYuX||>LVH3Jzy$ac(3*9E^E7Z5&%>nwxe@`LaHZ?g-Splgq!0QeNv6Y!P?V{q4W1ga+PavASAXwLK*5o<ZH`~eg(~W{W35cuX(e?ceEcV^3o_jbA7MrkEJIar=n3#8-u>`>R5+MmIH*Ll<2byg3BEId*iasL1HsW3qHlf9mrJue6pK+2Q$$+ArD!LCMQ$f_<e{ylDg|&amudJFi3EPeaV+k87R{+<(G)MV)EsS*U{^Aknk7q{p!L9Y9E1ja0D*|NB7no2dk0t%N;pOb>6wUN%$ZDPx|l9jQ&6-|v~?$@1>tH%{3L0}^V5TY0dZMUG^E_v;$hL&|5B0y<x0Ph8Zd5>NG`wFlBI!p6QVS~NAbm2U&o1@2!ekv6iF)3^oKUdpHkAN4uXTz?g9-Se$}CSqYGKQ8fODm-i){)|6<x=YZ*Q&B*2$fV&WZg%RW2bqZ=VOm2~enPgC=Qo3FF(Wl;5qF(`(>4g~1SUC~bSv}pu~%ROBRryE07sX$Dsqz=Za#mq}#W11Wu2o4X06hW0o(8FJY2SIDvt9H$ruBK{+RP9tKrU%NDe>-l6!%R%80m^{`7{CM?QdQOGHZD(o83pA$4Lj?7WR(kvT9pNQT9=Axn%t2G7i3@oI~9%7eZOk(@0xpWRaNbf*R*RY{5*Ql?WiinqssCI-wwgM6$A))(-nGwgo^|&?>Q8Atv}2}+?ph#?xkDxyjM!<poZYk6aYX;M#f=+gI?Exf&w$ZRd{HM2!_&41E@7xSWuKiVe~t<o%O{CzhRuzIqmPZ?i|?z{({F?-QPzRqDTCzcFrC~`4I;A63R%QTVXo#{t@d=CH01XXy4n8|J2vVGDZh2b;sg??iyROYm2R4Iyontwz_v~<D=XsbZ-v{e93dLL)RpWb;o9m)6Mtr-)-y0!O<c7C~J&SQt*{K<E3<RN=NB)HFGf^D(`)Q7XZP50}%%3_HN*s@lq^XZ^yj@tQij!5{NWR_i;KOAOQs`$CWgGe}qkKjbKv$ZKcynq&qlK)(O4_#@*rI;7XnY14B&k2H5acfkxnr6vn8qAQu=S?<KUcI)yLF`sQ=TAC_E`q=2bR?>@%r(>@0+eDZ5`J|%rFqEh1kez0)x)7@4&-@;j+A6x<^+~m?Cd;WXavwn>bdVg#Pr|o$uIG>dMK;Si>QT`jC0EUIf0SYKoU>(xwPVLhwAFx*V)n}7YS}LPU1%`wt;X9wMBYn9Z|5_(??9$a(y{X66GD<n2Tg*yJnb}G-Z|H<`S_vaDB4MPmHcNbj@<H$BSEY<EC#_*??Be2C+w+1Sj1Ixv%MM5=+x}!L+jgw|P&ULzWu5aMzKqYh%IM^@lEDui7(6<5ZHvWN+UKJAB8#>^=~A$0D;<=k3EQWOW?*0nGuAU71V#w7w87_lyP!Z7p!_Q_r^`q}?Km0x$qz!m%c=I%dNf#lcb}hPPEFE%s-1f74?URrX=+;Md>di(MrCCkol&jPLf9;=(t5M>=Zzs#Yo|+T+BT(y#q*KX_?3D~_sGy-EsXNvGr;+z1xslAk&s{!)&$$o;BDW^wiUK$9oEOPpu>KdCh4iqnSE{_jEv)d!^z&gIORFn$^>d5bWkGtqdsjztxxmfGl^H@Q~Bra+<Hg%h=&mni3A#PSpB8*Ci2!Q&;*#^5q|ZthqZ`ED~wWpj87|UNZ&&bEFX*aszVr#F5;e1bd%$0V(YmXR!y~ao2to#nV8vP6EaLclSymLl|6~xCc{lAshgti#GxpPYF#~O9;SPEGij;^3zJ~ivMD-v5gej>Dft~nd)3qMU5zj9-YVkJTrda?hnpFqRn{{jBA#~{#%jiBejSRUC`Y6F9g-Yy514McNk$LK?f3{~qF>+z=|OTf^)d{5$Yh{v8QHqVu$&ZnXdE46I;#=V6>__O$VcR)i&y=?G1vG!$a+ySLOk7yZinmX!6KX!daEvKs8^aQLg+z0+@3nk_nW-;p1iI?6$VBIdM<Ig?pAD?#n^k=9u16^z-BzP%S27BP7{T49`ANKyDoJRGk4!nsFH{t+~X0^@o?xDUxZr1?ikzWO!}|uv~(bVHx{36XgQ7(U8K$~=F?I6Zg!M7I14z}xfLC>A;`s$5EEv^S_W_MN@0Vw55LXXZO{-*C{S+-I$D0zs5BYQZxo+tP*wwc;5;%FiJeGSBQ#lGb43{x+xpS>Ec6maaJaE$0PpT{Gxu}*&@JAF2#$za;m+#Q<VS`;@DjwAGz``G!vS%s&4ntYY8S%MXgFFy!(#IZu{2w{0wGnu_ot$oh_CdFjD9-ShJ(Tf*8!(9ooUUUS0jtOHZD>=_!qM?x5`{vwZ>9#C-fL=q_Jp=epU5o7Sl9@9~cnEO%NWAfl;|P0E~<jfCRyz!YphFdz3n~exFMTJv<*22?k|bpBtBr%j0({6BwEGVD{%$dy#9C+t{Qjla{#=2Cs{&kRZUSs;Y*X2TtrY&ri%Xk5A8=oUhtf6+dIww0{PBg3JRO15W)@^Xd@GouK;LU=T)Vss^8?LAY)N%w#ffqhZzXve(`Qv=}$H3&iq3^qmmaOk!~r2%FoOia}H|EO~y`!|<6F$|pj(97^HqU|h=e+awqi3X0bhkBSxm!(f)=`%;mSTC!-Ghp$FsqtQ(vt#gRP;hnq7(D}CpRTn*2!&bW(igs^B#sQL}GOe*x1%T-XGktRt|0x*jT_=!=*0hReQt_x5K8}L5Y2&XE9PX7Ul#6@!-nVZ5(hZ-sH%G&VGmf?~2lpa4RQLen0TNZHrdpw$3e}ofns|~HduNjPt<gA=RtD!Lersk7h9EEKoN^oxZU@y=SNA|`MGkSh?D1p<TpUHWAp3X^(wi?XD3&%LHXaHP-R)>-Y;05&<E9CKVpoIOVA7pb*7$s_+VlJMy&b>q#euw-B@{u9^DrX7S??9as;Z(GYrfi#zV4&K`*`!#-4b<nHPt=R`4ipqfBmQV^Jrt1_d$<s%}sqexgKBiMe9ey_x^SH`C03ntr<Vh;mb1{{d<X8R8cfdebzo@trw?9R8y0hT<6{DEg*5Y?GTcrTh8Rh34(JUZ=od$HqK8A3kxaZJ#{u5*P^9s@t%DUw%bm|bkKVfNYbO7F_}n*NYSAThut~Th^LE|<2;oRi}AY6Fy8JYcGr?rq14mY=zNO4sX8{Ex+Bdx1cW1>_p@3bbV!UJiLLc}<-N%!{zGvi)n!psRRq&?#B({q_`GM!A&SCG_+d|^sg9ipT05;lYljbd(*V-`Bxk}$-;&bx#efF4!M(IQ1=4!&R_|(9V#b$kw2e70E-vbGaq*0L+M`cfm-PZfUvA6PljTmYUvDfeJ)UbX)6l&;&)mo>Dk2JmD=HCD#RL=^g|fI5?{_`ZFXLEiaP($Eqj5~rX3`>%q^h;1%{8t2u1@nKZZk#=G;6|8O!35G{19(!OjtN9mfK<3SRNLO#rXwYHdJ>-QOqsE!T!9l<c8k#*>I%}T0EGF*sKXyvZk%)n>0+LDCd1aW!&|g)^I!ovYtpAGj<d=XbqO`9K@}zqtRER9j+>fbu|~s1*4sJp07=f_qO8_$FzOU5H=Qz^9~MrJ?lCIoimLkbglUTr!!K;n|`SXhrb`p(4$j5K8HSXUUewH=Mb`ULGI2$SBlo_NB_~a$Y~WiF**wI&j-D??*HnZIZGMM>kv>SjqKw=ZlH1P(7!<s=klWuKlq@B+j^+i>GMGuy`1i%pY$Zd()8PUrem{0(rII6+0Pxb)nbJ_t*eK*u%-^jVY~W?)gL;9S!Smbos2QE@2uNBp6U}FoHh1C3bCvZHwxQg5Cv1?>ZCtk?cqKXOn%-DsbfBq$#tgl_lV)TbuD)%+oH2cA?PbY23?q^WS0xk@F9Lw4~xSK!t0_@oXM{Ur90{RjUGKH4~jQzT>7nhWz3Ky_8v*=UD%_d4$30~QdI2_#Zs7<enw;*DS?9Lxvh+h=YH3SqbHp?<F1>i1bFE=+khUUFaRJRl8NNucsLx513i;IlwnBIN)QFe@lrf4MRW|ySYr?ZLjVFm0tkQre%^Z&SaL263E_O~<2MW?rZKnNn*@rJd!~*jVVZM>oE1&lWCP5ki1X&1b1a;WK9uF<QhFF1@fPRYT>_^q^+NxsW+;W+Iey|cc7({_gFi6sose^kN?MVWDbu0j+5k%TNF@rfVJ&@<#_D_Js41DM%$isY%}HnU7%&OCt(^^4!s3v5Zj1~nb1+_3uEUbEA$l?`B}KEQ^>}Suw;u)l<m2<@dU#^Xyqx5|5cf&e4<RO5WT&*xuhXevymu3R8#jZM>*&2U2U0_TMQ8^+uHNqFpV3IfL_#xDN9y$p256b=O;PNnHHCA~3RXls4Nm(#Esno$zY55}w!PkmWBx_UiGuJc7aGB(Qip!y$2lfKPSON+IlXVZlvUZjB3hGj12SRKrT(VXH7t)d?18x}uV^w7)}L0RNXhPTSi(K^TIvUS&3tezY1LX;$;>piIB6dsdWeN)uBJi?>vPI|6vGFh7M;MN#jX@0oRo0pb`c34Qd_Wl$8F1?Zx8p`YnKuo^#EJiBNTAYU$}+VY}tk?;<k8p(~MR?*5`?}SQvYxOm+h;!X6hv@-msZq1bs)wLa#%`+uD#JOy=a6IBMh`6tcGU@|5K%3u~DgdFpSLaRF<TR_jUfg|<>0AVc^Kc2tPl!D}22<-?VyAc;i=!xEW!A3O%fJ4ZMc=>iud;%Pt$x1tHaw@5ug`>X>jRQZS<E=#;!NLSJ=@qp^T#uQ(m)R;|ln0F?1r|A-C#=ruiXO|3PF|osRJ4LDpsW5Wzm0bWk``MY^(>9X9jez26OA&cD%6e|HcdQJvy{BtR^??P=CDv3+Q4j!ufz2zJeBUt5fqr#q#pbNXC<HDDY#p=a3LP{S1<sJzUK<typyUU1mH*UMZv_s0Q!a&4qSrD$tihX0pduO%8EFYd{sADm7ZuoJP}9Ci~H0sLo4ISX2D$R=_Jv{tgFvGlt!KZBOe7GSeLwOtpasUzeEelotXCNz@Vd0NEn6xsONF+7=v=yUg3SAaNd)JoCL{xA~i4*gvtRlRQ=yZ0Dt3P9@6oBj)s&e;h&6(r@C$ru~o&hcbUQfRBYRU!0OnZ`1k<#9ipKUB2f{=ubt^Q2=>M<xE%<?CL&K3j3N;$iWC1YCQdxB8-TmP;}S7_qkA`g{7}J;@?qU-)1h)#sd;dP2HfMkYJqCT%9Z(zTM{7yB6u4*g(z&nGa*IRzZ5pU<<O<rhxL|YH#=_)B2dnfDdkFGE(#9l5Xp0PW5Hg8taNL}z9drV_+JoIxmPXmfAUrhU$zaSi7@m#C-;~W;vU*)EW<ZONr4b%8;Ho_g4FIX;QJHEx#9#k-vc5li_GwNwr{y?=eq|~@MvS&c#?r}kGV)h;{h@~3J3|<Flsn7(5zjZt41+|B3BkAnKG!gsFZxVNx@;I*S_BhMCob(34z=7ql})GE%l}OFtr_eFv^lC<6<)uA-WdA7We`G3L@4oQ8ZO^w;}wGb%f{-)P{oMZiH921zZBc>*7)#iXfd>kU>E6ejQ857KZ6`+YpY=^%1N}w#K*GTMdAKa`qS0ahadYdgXX7#?cc6h;nrAkllC%OgF{IN(miO=Q^-pF10*{5e6iI;GkxmA}^Tl5$UiAo88uv;8qmHp{ygYn;)B%sart0e9G!yoU#$4Tv4+H`_F~>39tN{C8syMK>nQW6r{%Mkxa-nLzyX@SW$u^cqRH3%{@kcPokqkYTPtk`{1b*JP&mbLf}A<Z>Cx`v$+YeewLSO^8gko(6M2wPtNbdTYK$v&$1h7K>R~35SVryEo>*s$Q-$UzwK)teph~%6l_`}!Uv}9USpFb#SYv9p}iO;EoR}qd%e;zEEx^1MVVaj*ucLyUw#r&favo4k_Q$uJ($Zp)`<ty2_#<c#I@-&Izi&x17834>s(U&w1WpCcd=c7xHDMd|F^s8k5>m4zWfzrUabpgF&>DEyt7S@iwleogi9itcj>qcRYx`4eX(fZWO-BA7GHXpNZS9+b&<z;qj3-(BGVGO`a=L^&rA-bfZzb31{?1V9Y-XMxg3~ionSSazs+~YXV&iLg&-7?mkvAl+bb6!cz=`<!{RFXXV(5%RopKaefOZ6bR$E<B)o}ejC)k@oHvk4X^Wn%_pujnYs0IH{+|FBmKD#`J6*4E(ScfOM_2}-gEIm7?ef2%Xwa^j9yLyE8owxTEGwuD9F=D905pnH0=&2ylRNmK&ULRGRCh_+0I1;06OnF?Nioxp0UM0Foc<7_6vKadfRwX0s?wU_Zh{(SR)zMs9)q^-+75!0sV>M^HULjoP0zdSo*+$N>ht-JhENp=i^%c|U@sP{Q{OzVaf#o%sv~mj`Vi>}5--x!v6Dh}VXtaGcf%92%LS0w;Rd`IciI!1sUagcb@AxJbZ3NZ1d94W49F|D$#$hHC*ibCJrzkGs7<jc!&rRlK^2ojY57ye(qv+|(VuZS#zj>lijAvLu$(gLyIG`fV`6)|Jyk#59_pZD%m!XFhZB6Rb>UOY`#FVVx#&g<PHLf{<Sb9sB9!hPhx2e?IC8n(C}_@>-b<z@I!OPvC*v7FL|5nKZ}dyY*@^d?YbWKPJh8n$Mk8KUerl<;Ua=UX(4lS~>RF4RU7!$4=-MBKsFCapHs*JrJ$%M85KdZv#+7zio<M(Nwo_!BMKG)h`wV%$v-<)6=wK|Z9OBfV#3|v23-@`cr)Owv5i0Wq@$>d1;IOep9>PxRze60T`)Z-cuS3&R=fxc+-Nkq3Yxpi`MS~a$TMWr4y)<%>$3f9l(ca0tgQBfMzqj$$r%!q|P;xZ4p9l{jyO_BQsGs0jcUlZ0fqkwtX~4XR%o!62!?!OO+!Yh+DJdy)(k+J#g)c(Ap-LAMk-Nl$I<3r-t1>tIR3(`6YV#utmz_wxzdGB^u8C-xTgpQ|&3ulQXH^6{1*`6Z-y|3LdJMkePGL`hx=#<w7gz@kU9x6~&HYu~YnL*PGoE+-{Pm}HAZ>zB90Z=<=o=)MV;BaIK^<s5$hK#%kZ)RW@gbC@qvJa{i~EEs-sBxW_sHcfQ6C74g(wsRO}9KuVbiYz{&WKm7*hV#*r^<<!9XuWH^-Ut#GUa*?fC?|&1eXWDW*+#2lID*py-gjCT@Y~ikOuL$!jJ;V!h)729;gYmG?j$PS2PRRQF|ys(lsEi#`$+FHZhqI#mDzOU#@bcUtfPf=Yal`%x)&CWLCD5fCs^;d{w-w+|>QhtDM~NKbex$-Ns=hqbVR;dm_YMZmzDD>p?u#sW87pl&>jFDgeB=&#!84(BC{F-2I(f_%wp&WRaLEd7-zrYj~)hv<G-=pd`n9w16!_wlN+58X!Y(q;2?IZ=8q=mHL~BT9iLY+P+A9|fgf<%_yJ5)Qksv*pNN4bwEa6BkQt+^^R*8|~QbenvPZw?prQp9<!G8uJ^xol&w@WJ?B+{1O^sz?|xF$rEe<|IHmJN-jVWS3BR8yp$7lG#SmHV^q2Kf!3dg<44-$$ptfq;}*>sG5Cq9cdojy;R&OZ5`D}^+$w_`NMxl904q^>kWh}$`A3uWOm5(GI|iQplw~wAp#^bIvL7OV1F`;C*tq!o^aj)DiK3YmMj5B(!}B3R`Rr8yKOECTkxp+EE1!KQ^UHNmHdRb@5`qz`2z^T0Q+(Uz7eNYV1YHKJjsMr@&;W(6auh-9e(=PGfnizu@I#b_F6XPAU3i;1669=z;uH#l#HIj`6y$Q?(XeqU)+<gAS+W;+-r{9=KENQq=xYT3#*!n5Ww!bf5~OsYq{c+<O&U~LWOS#Xs)*Yy`^0c=d`Ne@*7IrZ_MNI++&p=B_}>P#!V|>sD*rh`m&wh4%`t#G*-fjm6L$peP~ex!u*Ia}syP?bomiBoCR~iVt{+_c=?m!B#eP9o;}HX$xsKJu!DkdJpALu~e=)_>1PZN7vmgt@o*ot#@80FMna#J2-f&YP5TJr1+x&t-TDYw@S_2{9E?NTN#tXE|AGv=ho>sL@OqOa9Zi}~|zf)!*8D9E^Cn#7n0u=)*o^I`+(md-l&E2HnLho&Fm~57hdtx8A9A!Ov&bP3Jkg(wF4fQQF1D|kyC4g@^2=HRVHE}EMP=wAQak?ycR>S)(eHz@XfZ<3>S)|9Qt0{~};)T(ZH-1_~gGXqMu@6kPO`_4t^-*+Kq@xwAmHOiwK!Xw{%BLA}jACy6lx8m&&gu->txHXu5qL+L*MjyEnYO&puP9uXhpF|lJ_#>D4o~WMBeyja`MLdE#Ok!>4F~Fm*1HWE9fNq}F8n<gx%e(Z3ZBO%x`ehe>*BCHPZ&>oZt-MVBzIax!m}}3g0odA&b@Kld{FutYZ%{mWLBDW0ut*P{1_Q`22bKpI)jrOnXs;X>qN^G&y4h+!L-gfb;R*&Wcp6D+*-kZ$a3{PX?B-cdXcsB+hlgt%N(o-t-|Q{rYJ9w(?%P}EUx-R?H=d!$y*m=yZi}Mxl1C&ED{H?OJ6n<W3alyBWrEGHXu0wOYayFmOHBGk`sD7`GOV7@e*8tKCRZ30l6<Modsi13F8GHL@}6fgzaiPd5#*^Tef()v+`zaTd3t={9D(9rw*>V2R~$Vvw~*{24(+7sBBi!gRAong1UcXt@rH`WY8UK{@7``MW@GLPU-=kLfJk-CwE?}L6|yi?SZTpgg1+c8SYiDD2PKHQV~h2&P&nQ`h=hAfO_%?*Lpm%`j0VtBapdBeYal>4D=u20WG+hek#co?)Zpc_CGnTCw7qwi&HSmX1!SFPKyRw!Dn71sn!ueKqy$68?IB6Fsf%b@FUG_A!b{ZkerB;DU(P@!%K;5ub}uZ;PFXZ)@g+uK&9_3ML-DPt2bO}H7zjuTeYGw3sO^$Uqv-*RFW~)s>q8W0cgI2TDf{MKTSCKKYCU!D{<1W2+(THvw4^+**qQGNKu4pA7{XHxy$f_IM@Osii+uuAv7TcRzeBv<DD2K>~Dk~9RTqNH;ikaH-uRiX8v0iz_W*p_6Iy>?~vb57i_A9dMdJN2%RM6BbKd9;6pOkFdt+~`py9%6V*1+UM`0%**v+=YXA)2h+Q=T_Pb2gQHO8fb@ivgYu1sXQfuHDo3hZ6bxA_$E!s?q28SBu3Nc5FLDNMm*O%S*lDM^@cmU!^Wh#cfR80S$a@&cZ^;ncG4GeiMhzwvEl|D_`jIQQ!L=!XtffqHb?1?z!2CBSjum@;*&4UY^YkQ5E7-}8puJLW5Ck)k~QEYLW6RY!89eIO`W$%lDdRabJCAm!lBcV-znWx|vIpouC(6btsY`?XwS+OEH_7MT*KXMRw@N&}@526=M1~+YM#8)g3kg?wPu>92z;q#DVQ)n^ip>CsUPut~NiWq{TwMf$pTAVkDlZLlxe{i6(Tda^=vZ+g-25->`HrC1?g`#OUa@h^?5crr-(S>QVzMLD72Uzq7bnD#`ZAIQ}WIz*XY{eztWgPU_K~V=1LNB4VAw$`Ks%e6C=Dv;9-^7gp+H{>lwSC9IzRTczlNWmA(-t@+YyjzE5cgHCKmnS;vtod|JrZk4nM5p;Be7;}%cu|XNqX|xYA2SZ+ucnaGTK|rp8k10fkdS07RO98+@d&%eWYOR>Q0(l<YgP@MoEs*qv6Uqq$m+88lUuLcrF;lwoenep-f^Sc+HP=#sRtj%Zaa?(3A^<bz5TElskAt@+ZF$;ZzAut_fR)0}wRw=$mDZ)Xb(wBya)4CivRQ^5xqQJ{L<ZKvabfv1A`sLx$LiOaMQIG@|(E<loCIc`oiF&E{L4z!xX!ke#9*NR*ZG66*)qO1%IXU8pM7Q;O1IZdyF81P<V7Ez{1elK>gQS&LF*r+wbeB4Yn+9!QaaruL1#f%X5C$;yf2uCr1YK}}y;gsYuS8&zPFbQcgHXz3S7-y6of7gIE8-qU`EdnZ#f=LGm0F!Lh?6M&vG8X@=va+rso8~sS+4fjb99?F*P%N+PID;JQzgjGQ#d7U<$Rv*y^9ITYNDW#}jq1vk&v2DN=l;>#*T93}@S1kAq(pnaAb;?@Sn%e+<#rlVhG0ySLIi<QZc;uvL8%_|^pOX(dw6wdHho&*&EwFZtTUhOG`Ll423#m?}NT}Q|R68MV4jVUc%JC)Fvd6N%VT`Bo9Dx|m?EZxBcUm9?6~SrQ1OwTjZ^A(-=IXH%2e|k_sa`CjhWqKKBy637k7Jo(k>aJE!i4(bN+dlgJ=EXg4Fahti5b}bnV51+PbR~X@jo^3Sz7{{rZWqL|DV|I{@A52<6fZnZWxI>i1fVgseqTa0Dq#ka|g1c7N}=5J@mQgFMdxMdX~TvDWlKc8yb(@nwN^xC_Hx~GbfrgqtrRcz%A711~6cW*?|)Ph;{dl<>Pk&^x22>lZ~s)cO>=iD6sfUkp@+@t^q};@3UZh`?2UCa!&Qv86zI&(y<0?vSz$i?x<l!LC)Vvbs<=EN3`DHh$k$nC&mF{6}dRv#OD1_8f)!!7|45$B+$x$Bu-r}v?R7DMSZ`b*iS%EDG;5^FZs+N(Y$w<XjOUd%DfwEOQ}3*{qC&}_(Kgo;hw~~u#hc4G}I!kTzVTx8Y{<+Tj$fsioFIAuRTi^6D32Lg-L{)Al9S7;46DZhOZ_reuKk&h1#z~-6eNXkz<jR6?n$z1}G{kMKh-<>o1!eYa8U(7!OXLkX<>dK3is32&!FoP`B6qv`OXkV~g#B7WZk7nPnF0{kwCD`Lei<D*Qg05yh$Io=$uqDb7BC=%D7;zxQ2|ft&8Ts{=|aH|SQ1Bp=0c?=D@&_!W-NUebXs6t{pto-Bv?Q;hGFy|GVym`9nkoQ`<ZK4^{cuwn25D53;#a^x@+Z<EWB>P}xF7#BImk&7)9;*-z4fNXGHeuXdRR7(mqHo_wdcZ83&CDWQ++q$c7Cgnkke&X0>=^?pydyR=^ks$p!Gov8PGS613z557Lk6MX!=Z)Ucq263D2BbhnhnI7+SLsOk$Yg=-GR2caD$Wm({~Dj5h%e*s_WPdKsW);uLqSCPDvYXNU)Xl?sG9`URx{0|a$w1O3BUJ)+BaigK1)0QI=Gj!#s@2)AH9!)i}JRZZOU2q<mZt-;s-v%@M-Ukokrs}K>$>6k42kd$RoCbe=K2=R!XrA^<#Me%(8wspapm1KVVY)9m;r*;<8Yu(6Y^N*6W?hz(o&nUX&6eY?rmC@jV2Gv<4Wm1;bSd&9)hMbE*S$`o{?=f9Tsz%-yJoOkD2;Yy9UQbbN0!YeDB9d1&ocm&%PI<-mL{&mb^OW8jk0wuqzt#U$mD)Su!u!FD$2i`-()nlTrs_BNLpVChe^clR!boxPlmF1$+`oT*C5747OI&_%D{e1{4qUfno^Qo<wi4g1rHn8Er(9T5m+6l56mHfp-iBaIRxkuT8s@oHfdFPwh2l@8LYVXA<E<&=lCBGF@`Ev3)~+C-iTtZGIaoe9|dENCtxn({e{ikj0RvLAW|qOQw<URh3KGH^&V;LgwLh~ehv&hv=0g2kU@F`=o+60W_mNK8Ut(E0uhKp2#~fWc9(4&)T+IZ+R>(#c4T22n0XdM%QF@QR*NlMA7Pb!dHeBBKp~GfnFx3C(*JCep`7(%%RB=>x||upkhz1xG1x;@IwP`H<>0&OhC!2mHR(0k={)^@_PF>9S@at8;T9C8U??Ur{7xv$aJdl+ahI-Yt{VE0&Z$Gc4`0%p&!F9E|fQZZB72c#nuv9j><T{Q}mN_a;n>--Xi`mDQ_aYG>|rn_S{s<e3Vm5#_xt5--D7KL;t)Vr}D0q8n~hMHng0-xMoowv3(iXKpC1o*NG7jDq?|xJ+nRzkDJPi-^w<w;5*&m4W^Yx+=rehFWoRAE-jQwbG8}Tx+&_tFhyLXsOIh7_pUK8WuW~%fdqkX1G=|pKo$Ia1Pam+fxArPF5x5u>Ng>FKMhd(yhc1ka`iLNpB};FB;PgeO+tN@%`Ao_<;+NQvuznlSrZ+zMSKK-a!})%bm-`6UIiISYI$r!<XGqD~mOmnOOkOGESl^pzq*Kw-RLj0!d<YB~&|;o{F9ez<yl(Le$N}$jlJa8T&*<;%ZXw*p4=DK$!h#XS0`YJ#&VH38sPs;|zu*R?~r{?qZSGb}EZOZ+c)oas!rgCm)eI#dS293%32^M346J#X`7;SBC$5OEy+BxfAXPnV>7JiZ-WlZ2G(<Ux~-eU^Clw`2GrLMWYRj8?teKM22?cvNi#O9}7~eQHjdQ+G-PQnW6DUsor^z9(ToX_>hRotH{wtSiDpZ$R?#ICfBEauU`Y9z9&%CZ2sh3>;xx1fSq_S2+2n@rQ4*#lEN%l428&18=}IYJWi*G)<XNYC7Q3lR0qvOzJZrBXpnFc?Chx^9Mz9h=6_D-!e3mr05K8u38oG|bz)_%KD(FgEyB-}mwJ)XmNPCJ`~DhEidw@>Mv8hpz)cne2oramE9D(AMXZ3BE)0Fy4~4vf*dK!v)f!=yL1dAN5Mel|yYosvX3dM12`7FMCk^3U0LEsVt$3x>W2!JYH_`1x&LaX?O6JxC1KRN+8$9Q7x*_oqzc)zC467U-*^9ljA(hIrvspVBa=l?bSV`iXQJw&WSJ)9q-=Pgmx8A|hUfddKHNARqvs!<4TI<@g7Vy3Bn~`6f2j@exxzF~U+1$)5HLt@V`e}Ma3f~jZ=-4I-yL6mv=ebTy4q2C4V<8p58E!I2DQv6)fwvB>={9K{vlO_2*)U@;m(geI#j)0fn38m5X1RewCy}7Q#|c@Dgo~&uxFJ7ffI0)%QWOgT!?HS|e^Z|i3!1D7$YDMw9g)%7cYeusihT{Of^}drf8xLborCc(>CoVEy-?Tte(MpV{?Fq?aEIQ^*#n@E7}KF*-h_NtlBPMQt;STs5#<9+5)!lF5}KCcClR<GEwe{6`Ofl0d@N5{Xy2tP+p`2Jcu#0n@yLS`;OAn-5P(A*g<Q(p5ppT$PXw7Huwn<x3<>USUOB6zQr0_eU^#*aD?@d(;^p;s->_kE)SQ}e>KP6bj|JInF_LznLu>imWE&P-aH^RPsW%A>V7xyH)3j70q3Ty&2o~HYNy?7J+yB}2puh^)aDp-b8)6!nep-$9d7hHMQ9NuCQK#RG_yJ3HCpg86KnbM%K2mHn{lO24)>CCZ;bB*z)Qplh>#VqcdEFZZWWH66(EkWQV|-RHhV;iy<g$mH56oN()pk9MYSMa_buJkPYSD_J_Ev7$kdI|$fvK^oQK*$-cGGz(!IW)*_p+pO#lCNKlwZ>eX;<Lj|JG88+Bjh$iBq+v<zjIKxqYnZPf?O^(T$tNgM+l;$b&^^4-^nCi4Ua=6$zMeAnk7LEW*U+!#U`o@owfDs1}?w^y9JcFAd8W-kTJni5uNw#V&MO3Fn>302MuTAm32?`oW?@ui>Rsv`=iE)KO;!%FSRaiDfLQ`_Rmsfq`@7vR%vXwUDt^)<lXjHDhReGcrKi>uu{Jy~g@%0;tRLh38l?cxO(_VMvFyyF?dbhR5gN;AF2d@?(m_A#Chw4u0I1OC~oc(WZe$uqz9vcPsayUn+Iq%ZdetmOXIVt7JbO8D6oKKf=PDGfGdGy+G4%MR>P4AU;MdW(A=Xo9#(Z`cxHmG24pKM;umb5tNLHb-qc~wK93Jh7*GE!K`3q*wCC2{FLR`SoF(HzlH1#RWj$y)@7@416u3Q{+F~$MG7;3HN!z*tBU=NNQV9cG^?8Zhsy+9O=&+#{AH+ycA4ET14&9K30W%?p|m3B6DK^1`)95+>1Nej-K}wn8Rj~%s2Y@KopkJc406XrGddt%tuwh!J8yU<#yykX!Ot|kOvy&OcOGBJ8jd7P%92Kzq!MCM|22^G){+3-a`$R!Rm?Vf4|B;RJCjW@_AG4jv$Zq_Wn_Xp9D~ENRxmVQkpFL&{-`cxec7dIf$6wmgw|yh0gg{^eUb92l?D$u<d-z{)@V`zYmJe9R8F7q2_FPq6hs-iLZY^9W}M>`6=v`7O`KC|j0j>j+f|uPlF(bU_EHi9D$`PExE+^&i;ydaL`uoMY`@c-Bm%M8z12`}mC1^!9he6n4ivI&?pup_%u3f>3;!IGjbXwj^S#G5y}zC+cYLvo^}&vdS!!F1%O?h}k|4jA&hcxFvSEL^ZOfSK4t*X5U5o3S)B{RQX2dE5++ILv%i!<xD=^kwUrN*!#fFMC;L`HPYJQ|XBJ@Uwmc_h|2ne|PZxF5%91Z(-Mxz#b7kW)cn5}+*Ca^MTR7k?zR2>Z6pj$zMfsJF-sr-`PmJQ0Y8fhu)Ys)<!jHaU|lh8U1`Su;uClJmY_oIOpN5_pa_$v|mLPyOF(zZX${Qk|fuzl`<D2By&z{yD)>|9`{l4uQvCzH$Q)C5qR@Qq-NuOMvnM5L*n6?DY1M9s-b_?8the(C9Uz@O{Nsgot%`si@ZIwK}$=JfGf)iuAwvGA7Xo4%+!U*rT_=J3R~UKg%i^l@?z8=fhq9om0{h$!xNycr%ERL#1#UcxF+EL^U1HjJ?mHNEQWDNj;>ZekCG_(W98<(nUk3^)V0XzLda41H5fM#<+D6L7oSxO>=W1bFI2_IG8&NYz@U@jP5Y(6eg$I5-Sl2(R4hqy)5wDNGe~TrgqwPr~^4;SSlg9U!wRMYbAapEjQc<lwFj5CMfD{Q-TNy3MieHKVvYp{P-DA#4n!(LIsjrAT38&V}x|JVCd)HBA-l_)itGUj<K|5;a6XPSdg>fS-e#p}@A@xL<Zn2N)dDSBX4|fk-IIcM+Fp{Xf@OZlJTd$4I!06u0d?w+fwrg|&Xd(21!=Fr11D3Ma9#`^%h=jks7UBuBA<5#(u1Gfk_x1(o1Xs^M_VV^9C=NFL$k<1@Jw=)H1PQf|aIy5@d^7y`gl=!YO?^+I~NG>|QThx}Fb&4j9Q!XT~?@~VfT!fK`1))3UY#RhXh0zLe5;enA)+cnUF)$l2zKxtU+ZOcK;^&I>)LxQI7mS4kSR)hT5<gtt^P@iGsSSlhFy(yuW>qUpangjJfl-!+BdcDs=_)RGfScbc5P-2Nvx#hA9kG>yWNEiehY&TOFhmmg5IyMZ14uPCgp6f5MJjn2o29-YFi*tjPiwGmlLY+_II)H#!NhBg!`(*cr#jXZc;CYqb{Vuo>qjw8Kvc5$e<twvHP%xIOnt1Mr+TK&l8nFYc2~f_8^{N`Zd`shQ5j_^1x%^Z>_l7Enj{HABh|hz?uR>GH*X1)P#d<MBtJ~QjgEC&ADpE%M!r;`*14k6FRSpSICo6sMIa<RaC0UodAu8LW*n)a8GbhuBJc#ysnS=XD$LFZ=GKlr-p#)2ESGh?!U0&H*@?5V1XCy+N%85sgoK(bM;D>w}yTL5NjxJ^RQUp@j-$-3l!PaKJv?r}*#~Ze0(axYIlZ&FQk{dOy``G~0YY@yiW-EF9H_towH4=wT|I2jrnbtEyNf^?l>&@>xF6B>lqI1B%`+R7?c&MsE*y;Oo7Ry;^kA$jGqEoX%#j7YEvuE`^6`{8=ZTf&#fi0ij?GB#Y2R5((=KCG&6Zh_x@0~we*u;Q*16`$X*;Q9vnWT<bby3hNV=0#QWzdwJa_$EFa%eqqr+?%-gSAd6M<-Xw*FiMnI3zzgMI`D_JY_YMBS>sAq@=y;wjF=c0OCUuZE;+uwO39~n}-FV>S{@~*V6Uo;y03K*x1YqUZ={OjObn0;vv!9MP_<W@P`Ft^T8*pgt|y@`pYz=bU}-bSRHm!gpu?w7L$~O8x?}kJTuiRydy&;5ymONj8mc(3UxZ_sw5{Zyo<@b{KE+p-%0Q0&57)xy)bzt-hgd`FDW;RV;_3*VUK&2BLlTMM6H=)j*=u_DzkYRl@GU7+R92rl%0zjRx)E#5L2ggQV}m`nl`i%s;T`ACK^^&&OY9u+2r}carlY?ge~x&wHfBgFuIG$wgc2TjMXE@FsJ>YFubOadCoxl5&N80N@-#~w&Di{%R{hEz-C!>`vR1{L^|+wRbPTsD3D`;YMRo91=HIMzZd9z$UD)(Y$k+)jlXzr9@1F-s$tE)T<}%ZRryE7h;Z-EAJe6R$H|sL0=NAeikks6VvhiKq%Vk9g%$CCWSaR2X99b1){-W~+(}8C^q+{-4fUYTRGm=PlVA1|cEi7=6wB^DmqeDO1o0XT`7Y!caM))P{2-(A=Iq?*I0%ztSrVEvX`f=}fVyT7I|Y-(IT5PXG{3W-hu@}NkVVz75OqC7m|Cd>ToYYl?Iq?5Zj6+JXK?aj@fm5Eie{kY%0Wj#6>*Cyb%DWCguXsQvj~8i0k|nTG~od#)-KI_KYev4bNkazthJm%0XuP;cV4S33Qg$Uaz;^gy0;07-9o6<xkraJO8+%Kn-a+%qke(|Kzvpi9XE&`O8iQQ3C?ks;Gk{rB~ev^qoX?Q%n`SWekwTJn?QMiX`?;V6V^dQiO4k=7{BtKw-sXRP-Tfn`JA(%V9%eZG~&T=zQgv8<df$1lH6&#l;x0btrvwN&llM}8oSOTj(*@L?Di`S>4}&`Z>nLIRK9Kj-Q;n!>idargirWoQzGXE6t&=>NNTJ0A9)0fRvkp&>&ir=={itU8Y4q<w$v*-<l9%xpl=4lg8QVoY!mOoe=`*l1kt4{Ng|x@M?_oH5@gCmjj!AUo2(SKL-*7(LGgL=Ekln58F-+FFf{Rym{<3E1QZCkzQz0CKQJL|1wI9=!lyM+pOKzddl69#VGl;$76Yi9O11k{v8KG{5kK;8m^zC>gBW(|GyEd!O;#ACz)5Y;U#fx-psJ64{2wG^^&?bu011H}$$k!EP|r<=WD0|x1@N(_f%MYEgHw70`SMNjBFK-qM0<a^s_HP_@E_&#ZnhSM`YHgK)5^*b4sQEETZp1?-)}uiKPW#SJgjk#@KV^p1b&W$(-7-wo|-=-(g*e@C_&Lebz}`$D%2h<s^)aQ5n?8uBlgpS?xpzF8J;T(d~b>Om^{8c-xz%olJhELBJv<W169)ba(z&8ojV-#vlj@@Z9m=eaRId(4FIMJAWbYmQ5jJb4T25P2tGoNKQeptNQViMM3v<1igNBZK`g#;a-hjxY9zG-0aU|4j_7J|-FoF!f;Z!kv#r~KXv7qbSo3+_0jj0C6RwFXy^EN_Mr<|h5~N0pDRjuFAjt&*o>^#;FDHw)Rv6a#ghc+UodSWM-8Yv2$Ui{*2g$D#Qd<SdNmGgM_7yeQ{5EE_{1{HHpTPwyiGX>=6P;}1H7$crRCVEI1UV}DaGQh<`d+F;W26bt{FqB1Ed0eqpsed&m5vM?0@yU%u(J`6kC1Pq3qu?pi~8ZcRIb>Sm(K;Tsc>t{B=_neN||?f$?i+doPT#mLH*M2V{5YV{isy~jh8p5SwI7&btU_j{G&^jnCwE%Nwj5(A-A+ytvpQIRCX#FFb2T4t_xI@1?-*$Fg@pg$djjPW@kk_>l$-kAQ=K~1aj-IJmawrFFOau#!uwlqVw(R=lAlY5{}rx)2cniTrVu=YlKa>?2g7OJ0qeZy4u#8>7~H{U?8hZd=rqDo&fyne(fMgk+BR1jG{X`-W6}j2UBoko$wwF;lO<Q#$J~~Nu|OMP!_r#rbbDYC=;UJ0E4HJ`1oa>>Y$T=h3IMnA^6gP?I~u!qj_f?!o|RZl5Rl#CLrhK8fFI49cQwIxfzI5_>_v~6#fY$(T)M2xf$TGkyPHurHv@xG8?x3q-QbuQk<lx_tPmR=Do-s!t3luYeizhr$7_&GgZ|mC?$(Se(*dG2plrw?t!<zyAt%Axk|pfs67Epvu`N1^hil=-)kJ_sQYGrC?e<*ocxtwkaR}A&x!Q|?neg%8bAazeFTLPI8%y1RCiV&?YVP)AGnCd;8Zk|Xr*VNwA@Y#q0D7%Eu6FNtHto%g?5|lO>&}1|6Ka;H4?{j9_v(t$b3#iKcrB-JSZ+RL<39RKT3Ylkh4v}ef@gpb=l<ec|8T#zi|acNXv$B(9UwV{m`t%rP`f_To7jdY>xju&`Pf_Q>8RgAN<-UY<}hrjpDlAP-sTrd`ki1kg3Q@9^4QOnm0P>?jZ>;aPM2T^b(ajmbRf;d(Do8`G)67D}a}{KngS5Ms&Vl=`bulE<Mh21Bg4w=XtZIWT0Sfq9rPk+f&VO34+7+xLd4G7%0ot22y@u7L~h32`<1BO>A|zj~cwDAfN02vf12`BZ&CjL8zHK{tIlmFBl$izt(_qX(#9i!yB%@%ayu*w1(hlXAz+Cp0paQ5tp?md1o-zn9gfaS}Dib>;(M*qf?kR1}?ET<cq-=O7A-V)6iSO2r<ynh{D>W2V_)8*Qw+W<Otn@ryG}t#T-h@sG?4xOzT&;1NVzmLt4A%W`~ils(iZ_<TQgA%z<@kgRz-YB5LJn(sG(OiJH!oXQJX$G)^K`E`ETH{yjJ|qu;7YWmaKvP*3-Z>clDOhKMX21<wjgfV$3J9lj0Ia0yuSdZfKIY%(uY7kyNf6q@AkMUI$|x^aB7Akb^q7rdk^KYq;<%zxoT?q!J>wse=;pibK%;jor1qiU|25!{#ZTPM*aDdv_cMhKF=vWau_8JAm*_g*E<x(Zqf9KB2Jlpk7Y{wa_3CrDi`mRz(SRxpiNnQ;XGx@4Cpl7|&Ieug7>0%<gd8@FQs4Z_NIG^pwJKPD?RJqd+>b<>#Fg2l42t|Pa8+|Bii$YJo;Nb{)0O9hlv7=tK-jZuTz;}X`F_=BR7TyR0qoLmqoTE|YG{_+fIN$(d-V<5c(n6C9iUf_w`;crsw=9X?qhc1uX@{ik8jy>o=m2YVSgYyQzu&nu2>h4o2^KFr_kCJDOXZybr3$BkHTuyetj!r+djDN(p@1i>}&WOvdz;~dW2i(e8cO~9WkkfnP1jj=Rsy<4FA-SuMJFF%DMP-J}?PgW+4*zS1N@v^C-h9___@|>B1jo;0=pI8;icyn`v^+xvtg*%{=UdWYw5Tmzhy}PWj%MXNRZYU78v#P@qULApV2tS|!Qq;o^XU?l1pwS}$h!(DCY^A9maC@I6Vy4$)87TT@ElFLT$l(4@CI6(M`uErm`8ZkL9~vagd8m7E(^mUe!w+*{lJ_Fca$xa#N~Q)5M@CcW}pQ8@+LEriVG>>qYNB(6*4IDnYNCO1X7N~LJGwR)Hk19V=&>Cgm}V%&;ph4PMqbBMYCy7SxFHBYhiIgKDMVig{ISvT@b0ywpesl3L%4@Exo1SZ<cWXe$d`>3QVUVSQ@F-!0)AVfbztWWR&uecu%B-`m&xqyJ*A&nsc(M##wBN3kO*6^7m`35AcwO&}*1jeUZAMS7C~*@0yeZ;)PrIF%F+ga)rTRD^g~ZUuecM#MTd7&+CAd(_x6n<M!c@cTxE)?GpFvw|b1lQbm-i7y^nYAYxPAZt=kRN?PYMzbOEs&LH;W2S}rHM|SCHC6LCM*EX8-j^a>~f;1Ce3Qv}oh2%J*tXekKbSL33<lrrJOxGcoVg?>|{UIUdlhI2Cxf#w1DcW=;17nV@OJ{xRF^3+wr$X%QHToHf>K5K_q<>$@YV}+n-=G=`GDgA;pLiG>0#;h`(GdjKYoT**OG}VW*w;bxAqGUkyaE{do%iz`{xH)-tRtkj0c+<LET;myR4Gg_@hJp!zf*ki3XM|5(SYPuVF63wHZuP6|4RX(h!XGj;}v<zl6y<(>pJfB-SPLPE$*Rqk^Fhivsa|fwbZ=2*(QNcq@>`xKnxSUx0)laGd4iYCLGhUr4FTxON7fqZ`pMYGr?M$MJ;PSq-R63YvMa<n-C`#cQ2reiLknVRO%J|Ab<RrJa|dq18Q;Oaga<$M|#B#o0}<Vei{rJnF>FVsI<VPs~@__;;-$Y=y_Xip0@;6m;1x#)0nCbZ||FAgnaMMDrd!>54onc@H|=;-uRpPmZJ?jsHRN=W-tAfvoemCKs1^V&<_^2!${7>WN}hb`@beZ&fbAkG$!ZSzr?cv6v$!GwJ#(f>>>6DjiqD}w}Q9d32+KJi<9%0CQFOA;;D?HbV%tg^7-!^IFMgj1?3+^5&(P1(Gtl-Xor9o6eh&lfTM=oJ#rwJgA?xGKFx~piNNI|MK~;o`971WWzRD`0=L)+aJmy(W(JUXdQxun%6P-5W$}n52TcD}D8w)N^RC5c(nxb<`q5%^pQVq0J3jUQiOX@_c<sYw2Ii?W=sjW|U8DHIEGs%afe}~vFs@0{Sw9SoE;E6z;ir%d?yphN*6-P=MRLJ}V*UW>oEt)_#DVjAl2D5Ol<xE%Z0@l+$U^=RVOo`1g6v((a0v}J7y<UTpZjYX=m$65D%;a4aLt%Ae_DG%4x%->$37|~_pM!ii@pGyYuwR8r{B@xE*WjLOOY-FvuY>{TESh&x(+An7#IbxNhc@Gm)WPLq+}TzD<+AeOV`I&EAkIHGc@Z)Z$m3I6~Oy&h^q3JZPeohJ=%2#6Y-Kx+tuY8`B<K8hTk|KptueSBzsc6{?3j)y<89f`lHnCxAJ|;3_2rT-7mh?q@in*pNV;DaAgi)E8E+D0!soV6!Y}cR*?t~YKXQswAom2a<&ubx->EDnyW|UFDj)AYXm0{Z*rB-*D!w$C7b8bAZTH&Z^@wBLBN3o>$FRE$E#A;7+Hr9Wq;|^dDRv!hMl@zlmA%A%=koV?&m!~+E_<J6umYZYGddR3G4m9l*KQ_IaGUmv#L-H;R<e{{mC|@X?FYWlCh10f+uZ0t0-Z#NcODIAe)MS{kc#C;U{fHge-_4&$u==D8>eePH9^BHXxfig!Zfcpk5YC@GkkZKd%opMxCAnQ(lf}G`5ZE>v7<P`kLcIL9r?;QWCz;-tXdXj9It2z!IL7@8jPr7g`#A7Oa-W4!N*XDVNstU8*blV_SFx?lW6#vt1{;Rp(g_hMpxR1TIBjA5G?2{NM5BA9Opk520}tx+ONwDMg#-c!Vf5<P&wA$i2R#&KI|zMYl?fQeR&ZPesIjhFJxn(T`x{Hn*mUpLpP=4ZO$9Wp_KFZq3g-Xfjz98=|`Ds0dfWyH050v0_>3E9n_wuLL3Pb=-`Y2<gz|(Y0m}gK-SlATzDNYLXF>R(pam97>^r@jT)$Dl9gQHcX5s?|K0_;XqJ*I9eGQXsm6+II9$iR2LzkZI5={J>8!tmx&KUf##3^Eqw=o!sUFm;6rRfh#OT0v39hYN!$>9jK#NDYdIRL05DuF@s>gZ@Cudh=b#=w)mL4&7Uxp&r$lb417CJDbLwYlLGS>C5s*+)ah%yt23kiSx_+Ub<ZTD5dAGact+}>KP}s=E$J+wd(o3+Y>@;XK02qh#!4yxkO}X4f$x(6?eDamqkbFe;R&Bk{*Zu#Jgij6?zyuz^pZ#e#<_!Ws$zWAs>UUd%wV9UOO1OQXP8NO;bcK2T>88Tb;wE1<%s-5jbuc|1QHgeC7-Bz}Phke)Ww+t_tpOX1M!S)>fg6e_1lf~?0F-|z>Lm6~wO8tcya1^7?5MWT4KXxNsiexP-*MUp+(+{}JGwgJR~ctjwBA7YN4`PtN(|7Fy~VL=mv)~Sd%i8od9Mwf@C;$SOlv+E(<Y+|Y|j+J>2g+4Lt7nUDD-aw9604E*htgFE=HIX1BS<ufne&Asfwz}F4pa2U%?PpF3OZYZ^yEjuKEiTNAhp9kc%`MUkwlq%(})|MFX8$P0{$65$f8JPtrLjO-}d_Uo>eiPVg%V#D>IYQLq-pkDvJ=b!?o}uTl$@<CqS)VMIeBF~U*NQ6#&ROaZL(Tm*{FA&0pV^s272D_b*iF$XWMmN{6X*NbGa4RF0PjHFs`6o1w#$CP9XjZl7ufmkPPQKFgiTs9h`v>+=%Xr^{}zWqw@qpSOqbn0Qvh)*2e_p`p_aNj*NMl`o8r>wvLAAN8EW7j}rtsmvd4fjf#Q&}&Kj-r)MRwu&$v6UVLbyOWCr`woLWD(t+Qz9$YaTYrfy~7YWSd5Cbx<SM3u`sK`Qk~*8)WAw>JBzs4lNwW#qT(d!MiE+4@cKbtiXb%4za)}DzwsR09YdgCW*#?p<J(_YNa2fI`n_0Z<56crG9Z=vkUwAT)=FBF>bMW)Arc!L;t;KD6yxt)pKlhI)CcM_>9`~tISg6!h|jSqYha`}LQ5O@O|7=|0!Uvp^KTKs9}~_r=9@v|)k{1<8&Gqn6xKhd!G<+jbd+IN!@7($UW)hFDedL~hTg&zdr!od!^l%R6-GL*Aa6=dU|7tKoH=Yv*uF9nxABZ@B-@=!h@H&vY1%}i4@Hr;p409iUst2h^#qf_L`NmMz$nA5ZN&e)@1Y+6dN4;<DgMNTaiVoTA5#kM(MB>#%L841ZYx5*QG)mRc82uKDqOvxHHkxAHw5*6&QukHNV`+30*eHPCUDMM=5;%CwB<aQz#NU^4*g)5TMeW+gG~!!?P-w%OI@njSgACV7t(VnE_=^?${&Yxc5U(`n1pET8JN3U3o70W9QIsRMj1iFm5_VumD-ev6-sa9;S(+aelFm8@OGQFo7aq!r>mVVB9@MdsM3cXfxsYcWfUdGVXbz2o(Ba}-bXB_R1&7MnS)wqxkm*m^snrqv4`98Af95Rz~|DKzUf<q1e-|Fp<oJ9qkTMCB6>~{gS-3iY=KR^BzSV<ntwQ(c+OayP_qZ6Jxv5ei6R6YWdNPXesgg0>d^xCE6JH^T)`-q`#Xz{iV*s-TC2NfUcfV_U+2dW;V=UXkayGXOuhN*^dbUuBD7f$1_yZ4JtpvNcv@$bM&74Yb+>R_!6-}+BFLAENttGjoYK7ZE%CfE>szy*<*;w0;BO4=Y_YAm4YI3g3Zl1fYkJD&C^<F(@u2DeA?{pqmo88~Clj3VqLq;OA`-=?J%AI52$kl|nCk+$b|q_u`$$1f3>Fpp%~KU`(4Gzq&~JD<4(};Ps3t`3zK!YedH+8$*qX#q1PGz+GTSVvlr0N_K3=_;Catgh0KfXUk5#*B@e-bQo5-781?2xv2&<wUh<oAU2%@g<8Avhqb;@O(RpUd@?v%VxuY({FSSVYxd@lp$c01)QIqyFSD|A{%?i%QZ@wB<03jD+$p`|)|!e+I&i7}-MNk@2FG?^dAjk-=)F`5}Ldw};<Vr_Ngm?&}<xMz04GRBn*VBR4(@hehh$HQ0>h1F?sdn5EF7>7P|VY-AX@yszwe84`5x};H9lfd@{o>5-VTf_6Bq_eV-m>`ZjSBS0h0aWsRuI|jrf{W|7gQ`%Uon|l~AN1NOS`BEedTJCf<bd4oGfJ*og=NMQnAow9(s9zZ975xtwh{~n!TEpx{FpFG`DCfTKDkfY?c@ZF%(8+ooy#lt!jJ?JE?oL&f_}p2eMz372Q~iSp%5H3w(U{?u7wSm%LIluRcmKAxU~v4?I%rb{a@nRUZDVU89ODpE^dOL%SGtyR$BiW)xHz)RBOj_@eJNP{cd;|7af+(#n=Qt&_+Un%O2x)Ub66e5`cHIB`N-V`mjZD%@rA{)C}Y1dSB~;Rj9QwqHJ_L?cRRhpq!0Ldyg#10sda=3t!h?N_Qu=5_Wc<e{=AcD5C9r+gZsqc%|TL6TJyv;kVQ<SJ#q2JSPQj$2a~PiousnxZo&{ZRRgW6Il?+tWxkw;P|ahjYh&SEoelPcw0sw!i)<Dy8AQf+rF=GIBo*Nrb}53S+HOk8_}=sgqw|(g9;`vFq_%pLKhx3VX@F+6bMk@XHT4K-C$u}pL!Rwn~2Q9VslI=y$fKKeL7In%cUy=s|xco;LI&_aFDS`dd-8QQ!};%3GGmdH*-)uj%I&H#HbqHWYI?AvZ{uI(Z6S8W?8X?Ox5b*^&Auam=#LNxLcv-TA#azzI<OQ{tG<#r2*GT$3L@xILt70pB?X(M%s4_kWwLK!m2hKSytJoa!LlEBY>+HCO5OZYx0;wF6%XQpzr(&htz)pEP<qOLNy&DUC*JDA20Dp5J~mH!$T(PNe8AHORq^%#4xSEi0#tWw6FpPsKO{^fGJp_)e_kcxJN<gZ0(e}sHpAKR=^bvVBCSC`tta&{+yxz*-`6~pw>XNHkw9&{)X=FGi@<Iig5@$^LcFojKuZ{ha8mz6x<ZS(jtU$i^f86zZ1K!cllVONzhN{xen2@`Zp+piiYfS#2!rbL?bBkOiEh6RV%h5XO6QvC&zp`&Zir5IVh9XUV@{dM2F7iR({kAEfcvpbZdZNg-in6;DJucd>Kx{5V<tX<Gtb#UFV&&`}=u?xjxd5^ctVOd_9|PSc*QBMgu=@DfEa+0w27o73*66^Q*DBWoib~o-jwvMChG=v!@r57;Z=pLJ$D0^^kCpko4C4JK?NS!7@ie*)+)Di5%W!hpkI|3~Mma7?r<*vCbQ5pzRQz1x2T%UDW=0o-#r|@*Yfdx3FedWgZE5cDw`sEVH}G6EAIw#@@!14v~1&;{t11w*a*LHW>yu^)ybn3*lQG-g+A4EJp)OB3&jA<Y#hMwI}&J_QRVw4JMl097hE(`Bn`#g(xL^wBr>&gN=iLh+O(X|He3tuN$OqLXy0lQr3uS(LbV}{gR_dofC=>7=Du61<eoI6qg@aNIZCVen<|2g|x2hsgJWcm*A&sy;q){15h$(tkEm8l$~WHS)Ajv290w0leIEqBE9Rh^M6N6JF*TY`>3W3wuZ_Rae`V2_M&EvWOGyB<O1QJjvyC=+ENAPkIfMbod&#?Yexs;C1U!@Or;iiIAmVJ*AgNX;s&Pe=nb|JP7^R_l0&MRo~Y^cvRfLchSfD)3~NqBY7XzGEsM&cs|uevDN5SL2vK_@?T*ole!1&xk9aAI_Frp}Pl?mhw}LF=YZ3;>{b2jv{WuG_yN!9XICiIduTQ@zXUK4H0Kk4ikq%GMm`LXwOLU_J1a|`4%dJzIQD5dOMGbgWB@d4=E*m8${$yqTeQtYEG$@mOeQwX8HcO}X|3h^)4ndRj^I8kVP~3Z-9Gh)<t!y%7jzCIziBveEUenf4l*UP^@J7pbe@NEDK4Ez0b!q;7Oaoz5v)Ta3`6s*+YX_k$RD+k=*jJ|U`^u&-muKs&FWViBjr8eZ*aE*gQhnK?A`Q9Y2zJ5CvOCt!R&W~!iIcVQaMu1_vqv4xmga>uuV?~-2r3iYGmU8N!JgfuA+_W`@mlGHvDIC~z;0rzs(e5xtgRbiRqlD*`6+wpq@0%E0oDioyFW|g+IgiF{YC@{C>_=ARVkeG^4KZGIOn4?*Q-Cl(*r7t>G;8@SdW-x<x?88#su~?(d2i}7qD?p-oqE?1-`pu+V-fwPBwKLpN}#yU4V-`uKb1DbXu!QPtSw1nV|LuG7ydF3L{{$H4#m@7vR4QL9;2Wo;)ND$xu;j5zaEy+C(@}Y^i8HVJhg!=hFVRmjyUT?F>z|Y}y?f1Ro6K<Q1I#i)E@0)&3c!z@JS3Rq_-ZAz)4hkr)ra2Oi8sJR#kD0tAI6vL{UDXNbFITd2+rp=ikWr$l$4&yEqHKe1Y?7(Sai{`$RtLgTp1VJ%@{EHdW6pmhoRSL?@%&E5Xi&<Vx-mN#oFv|c1J^ioVJ8=)^_N!Fwx9bCh&1|^ZslBC5%S%9ZbT&+xDCg!w@^?00<F<9_Jytb0F+Ph?clPuGR!3k*D+EL|<#U)}S!Zm9SrRbkNbQnD6$E@WPEf4<KS&3NoLlH03At;kS!aM55SJDy(roV^^X2=WV@KWJPuNRDIW-U@9SgH-7X_UnApIB&!or>%7A<};ammHkvj(>PfT!j`B_j=XK*BhU*q=nZV#EaE^%AmXUpPPa*+;;Qvou-imbHU~o^TsaBF-Wj@54P~bLb+X~!sLE}$mt>H1wJvzYiW7xK0g(t?aa@`WO)rp-J9Ous~aB_<@^IWJ)Y~Xu7*w#(kBVS95o@KMP22KHII;qR<KD+3^9Eln2c@=1|Ule6X2VW7=AJN0#%zu@CBy)q%3KMd^$gdso*2n(Hc}o1KK8w#xr~9y$&e&8kW-Cm+$odH_u=Q&o8sPFmY+q9vrcs3;%(<(Jxh0i(eG@`@*OhZWaJ-D<&cvJ6{A^y2c0QspyUa#q6~)>5QA=jp$&R*a=YV0(r++5@~Gc2ApR(fc4=WN1d<RRt>z!m+Ec*6Xv_PK&(4a*GL%_6Q-R)X<qcVFFq3)TW%;Y$y&y^gv!}2H{e-YfbzlwgwGa!)_Ad`@g4!g%k=E0xwN%fPz$X!Vp>I_4C56zX}UW=ILf_%LCF%^fMn^=C&bU0YD!_Jm{~P~(?;UU)dO1sLRr9;&2~lk(h^VNyVh<`6=z+OUmi0LC)(}DIf(gJlfS7I?z;U_%J6P%M0s7i;`u-8Fub3sMTr|bzI$e9{ySq>I@_H&HZJro9uJ|Tt<Csi>wWhfh8lbr6Yu3?)Rm20-OmeM{Ms_NuUn#TR((7I&W69?e=Z(Wq6(icDbDb9&kp>t;W&dgs(yBr*##MAXdhZ44Y-X3zr2r7c1SD|`ZRade=RLlb<UEMW$PBp@2F`1kx&g?7=6|&`pt~Mpb39$-)!wOE-@ix(d_JasSD%!3F8;nZ#pqC$Q?9%AjjDS7f!J8zd{|^O9XgNG!hI{v4(FxR9qb&F}0;PXADN6&KS6C@*Ky(YU^w@3>Gd?IhFo0EF-4MC7oAl_9K1Nc{Q<5{N|w5eDv@7CKox+4&uR;i23(a#1$ZU``}u*Q4kO<JP3#A&kq#qO*Daz_sMHLE|dT;ld}0A07^?gy|Y4C^?XD=F9(Jfm8IQtn1E*NL_T6`%$Tp!a<^}(m^WxuW|<G_dJrsT+}!X}fX0Cx@m&c|*?b$Tv4oPk<`}`#CYggJl2vB|0znw5F(Zv07_-5soEr#p3U8m3+plaRFj5~01nS|;AeGi_V?$RD;Xrka5K=q-c__Ppgx-)4D0f@|zwg9R{8dt(+H_v{??_?#D!*_^hsu>L%C+QIqGriS2MJ|I94DsrCK-Iw3f3Pm%Q~L_<Q+56!0-E;&*xaH*8ZjTQx=JVBxZJIO8Zl808u1iXG~Kpew3~CJU^amr^Fjnj@ic7cBgw1;%-^vJfmu?so$o491MBs{O~U>6ks^ZR3>_;PHg`l2uZvPEx3)4-uK(8ZQHiYwFC+P0UbN`@EHK#(B0e|EMK}B=43Pczbnk^UhKdBV{3b`<dED){bm79DdDInzj2Sae`r^D?cJrnE$*hKhb~u?7XY_&=nrTn-6g{W;cL_Y@5SqJuYw)%P41ww-YEXtIMvYODs`%fq*(`QsGMuqWw1h)=`F`1)SmqersO<8WFfk{Mr}8DlO5n-+QjH7l6V{LP}Vxa$AubI9D{Zh2+`(?YX}A{{mUPw$z_6OGA76J7A2KiSdxb4?)?o*7cJBMo)+76lBzh*X_5~N`(E;%$ofq-c1$PjoiL+;*Li}_@??@^#-gVZYEPtXUb1}qJTpJGZwbs9da@r%Q9??Z)zX9OzrS*q!`E%2kYbXwD2?JF$2QSFE<Y%S%uVQ}&7LBQzo;lt^p%DsC)C1KFW)|?O;JXJ0C^PtpsLy;>gaxVRZ-a3AH_~RhO@qSCHF#bZuptqu4<<EdDj1YwUi_2OWzTKr7Kyfjl_y2VYJObIG#o0<PV^I<`mak2uJLVOjt*X=WiNt8qsHwxq<p^<6%Kn@Q>DcR;pqG?Cm+7EOu^yRTX>Y=gt6Z7npukAMm-qI0&O880-4y`cSeS-!?0uK<PPCeQc$AGOg<A>XQHbQ5mB~fuNPM#|r0R4L;FjWS>6_A$~{(^Xo6Ci%<@x4IclTJ#K;C0G{+$Gm{Z(U$ewXBGBIrBDBzwPGZ?nGthaVS0>jp$~b+MSF@?5>R?HZ`jX~JJlAJ)&ugphI6NCA#P%@($hhHD)E)(<IkdW4ywJY<y6kq66l*C)OW2SZ*v^wA+AEwXWkd8tgDxA&72h^z<EwdpDbbBHDJm9;2D+prW<9P10&NR&gBEZFdaT*-dlWPG^3+zAEO(G00T{V|AX#3Ou_CUYfIZwirX+UiSI#EHG*?OQo9b8G$AI6@If$P5DTmaE=h?!l8EP5DzTMAVat}k3QCAwW1V}<wzYZk8UmjVL0$UA^&@0?ngwCxk?oBzVO>$*}l!e6N<%#Eq_#KA8b$Rpewoc0jZ(ciiucvX1?HIqw>F$2&K+M!Kzn)YwQvM3W!tGi@%QQeM_3&sS`WZP_dVStlu5bf@o5iKf&Z10DXrUBvlFuwQE)=l-D^)WsAHMpM3?XC(uU~ovW{zoyvobLvaQCgfBF#=3)$Jl;Rv+G=aLCoSrH4>!GR5endvA^r=1FH>%Kz8V9V@+H3aANsJi)hGH1~x^V@Rfaahh(=2DK2HKN=MOzgIU+z~VN*xp{~K9Vg*LA~ecD_I5*LV12*Z1?0fX{__Xu!&)@jp)OlXz7jVO$N70VnD8$rkd&xJe1~f&JT>ZsmKB{c4MUATK?U)zQy|Ktl>tJjJqVxO&#opLdYye(y7pa@uBNi8(Jju{MZ^FnMJ|wLas>&oOnz3WDzLL56^PFZ*`zTR8}@?6HK5J30Gsot2cvpMavjOe{Vysxr9QB>Cx$9;X;zkkkauIvi1uraoF6GwDG5N<^~l9Mr>;1t)wIg5w6mcE`cOSayK4M|*Ij9o)zEA&=y}xtcgUB6ma-&YR+Qu(O{3{HK#xBNrW}d~lE>}s8r7%E5>ro+Z3?J^E`X{|-k8LX7-4TEB_8H4G<zhVv;^3qI9(#)H!^;JwoVMH!C;6e8-^t1nj)ne!nrWexn%P!(qt1fW)Y&|CO{LOb9G`L%fkJ4!eni{Wz?4v;Lw)P4C9j`onI5Jq>_pg`{YbO%j~eNA6ZF9Yc63*$}j_*YE@Xt=UpBoiOWbQ*N1U9jj;d?%h|a-kwL<jq7o1q2SwR5j970_x^oa_rn78aXWD8vcH+B)q5)zr_|maJpo|-$lx-b?*A&#b&al;D6N*pLI(}mTvwjBOHeY0_85-Z<mDBWEz*3O$VA+(*NeQ$+1kc1azpZS0MCj&INj)#N2N5P}`Gckd{59P0PjTSl>bDn=Ns4JYI73v^O6C<2^?Vs?@;d-PA4_@Jp)H{SgM~qSb6S?2+%P=^m1HEkc7D_@+)e<Lvo)SQ_B=B{6|AjyVIokaDmNIvl(3o8FUHfb2oLBatY@Q;2jgrwpdhg`&o(1l$oKOjF47XQ2AmQcKCZk?PWp3FBc%u8=W(v^h_$uM?U1@KzqLd;1reeGaP+{*X(++6RNDoo?+Ref`4VfUZ32eCGA38Rn1edon_19$)jEj0^t{6llgK=FcawoPw*-#%*$`FQ4*pXhCPwN?TNNZr@yR3=pjaI&%CBuKha)$qwvP(X>e(Q%kr<1+@NBBKZjFTO7!T|3VQ#kcbdL-3%QmCw#~VscJ(hgHjWo&cdF@#TJ!35zu_G@Z+ic|5^#ZuRycs_hu21a^w(`EfK<<1s>{)<#r)iFv@IGjwKDT$jq69XY={f#{inv->h+horxLCc~;}LQ=m=?Cy^u{2p>;tGNL#&di8oL=r)G5VNH0H=B04_D&ne>Ty!3JYPEiT>0jQLY+Me3iXfkkmly$22T3!SmSV@Y-d`(=)f(*UxBnSn&=F~nn=iLdQXN4CwB!$BGpVc`;cg=)37g9ji+HpB6o3h5qI(K!E@CgL&?h;aZp4scfY9KK~(|Ii3Z5`hm%2W1kuc^_qlY>RF_&>o*83D`@n{KU>d#eW}~-Hx9qP|8-(1j`1kh|-@Z-d#0OVqqyx^neg|U%o(yPI#d+Bq5?NHINaI$GFDUIR!v5C&hXiDWTc<hS5Tk#N?l$jnkA150p*`7ziq77_yAC5R;xB+z5+Ow0e>Kmza|N0l`_Cc3ZM*Jlcf5*hO<5?n&_^+K7vRJiD6b**a(k@Hr3w3giRpxv!aA04n=1s;v+yM@Nwk!PUU?I<PK$oR@U-dtW2$_u#h>%C#gVKPqIpo@t}tUmP*;01#m~02oS0T@rHtNR*H13?FbzMmVrGC4KH^(jj{9536Lv-!U;Zew<M!7C~)q@mWsGi4E+0HGJ6U{b&Fc<>IOUXS{f5O_4SsVamu(NFsoi{Lo5~yTM~}#3uW~_sBwU@GMi>4FUEFLcJ5*RbI8i8E#hq74g!JSk9R}p0;_6=)L7u;~oAG{fX^AanKYsx&Sp;{dS22+<gDDG*bYU?0ro_eAR(BmyBwL;UqDBPOKRGXiv@~ZWB2CKwN|}y~S4v-f1&Zrm7VwscI42O`-4Gf1tJ<JPS!XD?JtES9-$(K!S5PZD}=`M7+n2E9gOVj%O&f1#r$v^@1ELX#%1ucout%i8DWeqfr$L(;Cahh;Y$uXAuI>Ww{n2K;l71*-`PbX^}(8kSQP#pkk!Vm>jk1L5`;C8x$2DhaetXeaBO*-N+VCfNq9&AsTttI@`#E`y8{)?v7Q{hB3=fj-_P=%zv}1bMCLRYmiX`o7e5(Sx)DnK;800A37d<p@J_$tP2PuKAs%ef~@)ivKbOF=sNcfZhX4mvC<AUi8nigk7FWtfw1yv-6X${(NBVG|3XGZ@_vKx&nJQm_Vm!3fd&P*#O35@t0(5bjZ`@Y#@hx#(zmKeAJqxb=_1gnIwgJ>Hk(f{cUPRD65(LGsBobB#vN~4Ua^FiCwUC;1u@MylgpO?odKcM*w9w47S_buGC39x<Uc@IbCM|514t2kf_w^1pZ)O@RdUNC+GiryFp)JASjm=T`fm&=*6d7cSpLPik+0U6s<NDFN1{K*!br}G$BFa+F$pQS)R#k|3T7u}=kdMN`h%Bl<tXUNeqsa^h#MO^=5J;+VENLULP;r3L%_ynRterLFNVql$cBm{PA!x*0b5i=9_BLIGX0m<HDs*&NH#D~8M*N_YZvD|m&r5=quvQ3<ii5wbQ9!CbB+J1^<sPTi#MS8^8=d&EJGv+n-FMwG;5<NL^Ms!8`d1*i(wW=u_jek#CQxm*eu(e2|#+4&~%>lrc}VQYw3;X8NOBKuhKi{qKxRmsBuMNJB}zi@6f?!LlA~m)ZX}O(7qazh$$Uq^}@O31Fa9HE@O==iN_ljI-XZa5i1n{0@tRm3}$luZyo`jMkiR&0K6{stZsOKfMT(NvaJ06%a%?OoZ_CbD+!d3zGT>{S#ZJavM?gRRW+RSF@ZJnh0_&uZnM(;57J;1DVoy?e@cHxrLHC6gJ^m%0q5%rjru8w*wFULGpGAU1pQyDuC?U%+Wg4K76M6Iy8ml*og^ZRE^7;a`{Wu<Zcyk^$ZFIpq}6@_pfwdMY8)}_81G4@?BhK?%=?dA%wmPoSLhlTB4@zZaEYS}=4nX`crX~NxeekY?|XHiOODS^f&iLW>F5QSjsJ5x7(2VaXIu$hGIHySlV0XwIqhK)?z-&M2@UH-L^@3y!}3e60Fh(Zb4<Sx7V>UpPwZgFz;iCXz@<Pj*s!^TcaY1F5Jq<gg2yY75*0A+U^jHPbG{=&5ggA(D?_${%sz~aDudc%DUmw4#6NFTQ#m;8<Eu61@NYv-!H++}Lb8!Iqotnq4u?<7EpThRp9&@Vvg({_CB$Ix8jS2?Vb|<!rY()!d<DI@DpuCm^ipDJN|Lt3thcy6-SkI(^;hn0C5o@$Ot2xGWzBWC?f+*3u9;GD)Is_Bi3gI6fpX_Qrz0Q{M0InY!n+P6(hTw!$tT0jwfY3d<FoAQ4nII?OZ}p0zo;Zcb1gr)zQMgC`Ow#B^L?5cm;FXvAn5Cd`NCr7SgOjE9-yF^H?ggx(%8*D!4%g8BI6Y8l!q-GTH9UQ4EPF{^7El-EtoCqVFCvQJuL$~V6t$>05;Q=?a3)zo5XRs%{`&GWeWb|Jh^3X#)e%OqJFq&To>o<(kSU}7|$uIl2)I1z?BZ8G3~LWVFP+l&G&uI{|RLxK)6*U&B;?mQ<$UA^dHWkb?Ykc;>?G)0AhGDO2II254WIsvLcaCi~*+*`~C?z@EvANt0wKZG~)Pjg7<zLYU&h(*{=P@{D0yuxv=I$m~qD86w4TjxB{WSq3?3yn2P2_id{&tDUW&}QV~m)Gw!FA{D^cdxO(IxCQ9$167lbGmtOQm2awBI+eZJj69^|xJU<nhh5wAuzeoltmpiPYM1^)VrkLNh1d9@Q<Cw%COE?z8*-D#&)X#gqlZz@ABfbg00&~Fi8PwjOTVDJ4hZ)|oJ>Ld<V=P7)>ix*u`|W~Wz2S4oF!FtIupy%L_i^^l<!ZIw;ALVAp5iXe^Kz=6p*YIG5)fe&EG4Jgn{SpY%v^GpNo4ZxiGJNAz2nol4^e@<qx%eubV7>3+6dxDx3dEBmhAK*2Zd?F*tj>`AnGW!4lYy$)euzuaVtX`&>p&;9i%5oVi07BL@<B!iKU)0fG+n$I}ScpjVFgSf4hh_)eBJXX>Yr&N*&Fm^2OcI4ByiDK0c&&$3OR)PBYE5@=88>xF%^OrvDT%xld>iEl>}#8sMskf>NqFactDd`DR<xD)l4bGbUI7Y^m!NgFO;sEGYD1+7hi!=6@1LgT#LE&zis2(EHsC2k^-2AMDO50>YeJ9?w`L@k{P^IBdp<<WpA4^Q`(62B8+z$Rx8B;-;l%Wu()<4734;!ilYMZIT&xbXJyCF#kxk?%>yhg;`+)?y6y!CKjJt8p}9aT2|G#`CB*twX3E69=a~qr@<#23w|iGXeljolGhi8;>?N5P7z5pp7;3x)YcL-WN593Sa4JZvqI6e(AY(5Ip!^mUBp6*G)E`3#rPT$@~6Ufdf#$$j(rvq4mmF<6D5A(V7~;CFt0jDY?ID3ZVkR5NLI_N%-7k5G}=So>8Q(zVP6H%c=~nlk#7}Ovy+Bnf1BT&7Vh?|9`a5AFRZd4>50Jtkea4?Fr>2vC$0!Eg>$_66`LEZ0w8CR;D{scU5+wPAO;+Z9<2U{FM8nqG3!13Bsykfautb1B(BgjL-=22#3H%A0ZVYwaQAY{1KQxpNNLO#fq2!MsA9~=?jyMIMv}V#u)A7+D-q;Sb*e3>B<G9@3c|An@H2nfNzbV^k9yO|PJ)16^Y-HnWKc^L1iC*th3${%=5G+5KJIrJ_dKWefTa>pV0pg2U$%5mc#N?W+O>_+^uN%4ah-um5_GW*J@T(oonwO$Sqr-zjdJDwrayyRYs8P9iG;Ofbhmk8+|u0ThQ$S+%r^Zy`Rb^${;mr_z8$YTb}!PabK8k|^6+6C7x||qXU8b0uTi+aK62fj7aek3PgT>y*^nB!M)4cQ35bz%_BOP6LP;XYB!&bhM=vAETX~~%Fmv!nOV5H2-$I7`RWEqzT_7jU9)r=<EAE)L;@t~fDr_U)*L*apAT(N#A$pZk!qEhASxXz*qWjR(hM>fqSV{b>*v(J+dV;Is3XEI;dk-w+?B0oR_!<_%M*th;#LiR)JIuYcXETNyyRc0P*E$v>cI!bTZ8vtgEVICp>BGTs?JCwygJ*%hU8>v~puWFgX1HB@89&-_BPY#OT0dl#atw{P<!T6%d)e>OW51liG~sWkf<6R`W*lv}g;{ku((Sijg*EVST!5F~PR9_%53^z2e7c_2r7z*06@dO-zkEv=R2h<PMl(=g4_gJdPp}{yMhgR{cb<eJ1*7@J;KeJ$-B_gnIEZ>~x+@G^#O*89Ra{$cc~d$T_s+V-chylAy2e3q(hEdj1oj7$LI-;K7o91fN4IpXe+%dd@gBOg3-e<ub}9pAMSPDheB?T_q0h~EC2Zv%13Z}yFhH>9C4?V-Ctx1LkTGa@<Z00%)~eJiTZW@c9K+MK;|gpUx)kbk=p>cC*Wv8Gh2Pb4ZO!NYrU|xdc-iG!7kRUDB)yOid64A;bE5Gz2jv2bopYptU;H_VDn9b*xK4Ft)}W3cQRuJrA-b6jCr&!Uf3s|8n=lWCo2=kuK~(DyoaEI2%C+*+1<oi7F^$M2rR=;vnkUmuplL;(>FVlJ_)<o5*i``SqJ60HpYzPnO*TW61fm4=pEycGvWMmB96%v;5|1fS8#AhPhncj{l+qQkY!sTOZ1{3D5Qyyn*N3-$dz5fPA+&CSES{oByy$0Qb|#0)#IRUHH7&U?r~XWL^F%Sb2YX~YX;9-C*z=4>Aq$?X_}4|+8X`lZ7$5TJX~l%`{Jg|t?H?T>{?V+ln;!j|{#IM**ymQR41g1c{TA8AznKohe;Nq&HV~S?hK3KEp5rvnD{uL8&Y2`fde4f{0kIswMb1YXl?bAp0I6t9ldCoFQgTyx)Im7oN|`CezzPWOw?}Ot{NscQAZXjK(8fH$-~F-Xd{FJM>ltcnK$=!XgO`83Mv5@L?X4vK`+*x)jV!#im*X&GiHYLadFDYRMuMqs<CX7OMgSAvO3e!6{&S*76TQ%cG8n2SaxW6FrVxYR6_3PQV~F5Nx-P*#Shk(9IzAXIQF=~nhH5c{`6GGv28k$m1d~cwUxrg(ra5#^?{s^^mNz0?`MGzw0h&9JN|XXAbK`uzhY3ydpXAgivCp<oLU*jj^6ZKAzPIGlE2?Kb7Fa_XWtBDvv35|H>knZM=ZBEb4)`&8=WU))%)rP=A1zWK4!%`;I=cOi2M8iVL%Pi<z&bekYVU4d7>@(gawuDXph!kf-$fxar`dsf3r;>|$woKOeWHV#sfnU%_<{900$=}hcHX>%Tbg*73jBcpQL*3%u+^BO*I#7C9j%ccbWr~BYq*LKY6q(;&GH{Yts>B&4FgLXmrL8z?k5m{b-{uOGN!@FSp=IO@*Dt}3a~TS5}AQ>ztU1HKoZ4x(5L-BT*T+N+P0rObEn{`*(A5Xo3iFN!--OAD~Faf`+IlQ0*6HNlNl}Cnr!#G4IvG%%*b6swAPJr<5A}06Yc7CbU1sl0U{baM!BiAW66?Pvk>LmvF_pvo}IL+B|IXf1zG|FXF0QL_=~e^>OdV?yRWroISp43r@>bUgKNItfcM-3ky!2yBqYGI5VzU#TqC#K{oz-zFC6*e49)ft4B{<MaGB>2e#bA^{*Jze@sPUbc_R~MsWMe3b=;-C)Z>1<&Tl!m4v%Ya00F9sg}j(ES$4^Nb1#(}d5)%s5U3LP)K2SJ%a~eq`8Xh4$;=!2SK!j)UU=E3{DPuc6SIzrbsr2gC++dzI|{$;X))izF>RsrFg+(^b(0>Oc~5N^;0s^gD>GQh3m0YH<<@ne_o|+H8>{)%7p42ufNTTe@=z&BEr$j&gP1Yfv8JkVZS7!8K0B7XGDr$>DRRH+dI{vcOXY9Ie=}xM%AY=OnIe<Z%)7LENLCOaAfmMDko<HxBK)uKZ;In4veRHQnw~Wtp>q#6!=HofG{-DH)I4Y#1lT9D{D5q8F}Y_)4(E=(K4l<BL_Q4uKcN7%VEY}qxRNk%7;*}>n?=c3o#NrQK5Q@ehVTZZx3Zaeu+C{j9Pz`y)|oJ1^=2IGFyX@j7%FTc9W)dy9>7lO@KqM4MnPJ)v_(_~D2JXvaTW#+Uh**F>=t99t6=sD{FEo-BTZ{V^G}Gur0vzUJfg(BEtE!CNy62wI;E@?&<=3sWV_MllF@^Z&DGPlV;UTXhLL!T+wC=vwMkRK0s-V6aB(&s>S*SPw7kKaG;ES5c?9U}#bK~kyL2y$16G=K|D7!N^66+X7akHLTp1Ofs~I*nugg<Cqs~kCxk;^Yg&Lb^1?MKA_$brc)>XW9AiRsl<_W>M6a!a}%Xj99(H~B~uX-%3;WKj+8xVCkk2rA-1Kk<$EO@x>Liy%oxGkzUgopEIKzm($f%bHBf4U(1H+>~Kth$+>Lebb493Di|^?0fmp(wqz!EtT&$~}|y2NH~O2&D<=D)2CvLCT1T+`{vA1B_+IXlrCgTMR3Q#Ni({UB=)eLZt~4k*G?rxrG|Ix$3@52*__)L}p`-E{qp(eUc6LkP5j*{1YTtIV<J47I)kQM@1h#C>9ehL0G}yp<ENFP>o$G$i9v|P7;<{M;zdasW1m(+kvo0rGWkM;-uJZ(86%yZbYR|o-ceu!vXi}df-8RR~9@jgx0l40$pBxm<edVL)Q4v>>xTJdS_)1+=!AgiwOJx^8$`@n4@|j*BXV-dLgY0gx1BMYlKa3dBYYb;bWwLVgw_;#((M$Iamu3a2p;8%Br<B(=<O@@*KuzZ72oi8gAV8n<KgZ*#i$?wy7Zg_5w!$F@qb8;~H|#%%?hRse*}B=W7?j$A|wuCK{0%AVU`uSj9ITg?z$5PsuL}vMcD=lB25}@c@ou)K@&B$Yhd)DBy9hX*1&VAtf|bdoWs6US-^P2mEzF%!>Ojmd0?8i&f+KyKq)^(S8fzP5>^349@l{eV=12XB~b5TyWuL?Zv)+*RiIFuAP^HZr%!G*^6OpGpRoe**Bw6<tNg0dB!>;VOst(Vl10a=V=okjhb7;U#xJ0pJmX@hFY0oASKVY8Bf@HoNQISA8f^+n*3I1TNml@n-+q1URAF`fCk;SCCuP>cVVLJWaf`V!ez}I1LVgm#npd{Rt{BKfGn4}7R)!8RRbteuoVJ7R;dO|cj>HUhuGZt`_af1<iPjWb%n_tBHt;pGb*okRTyE6a)GxHe6z8KK`)wb$?XVpdyT~p5O3*ugWM8}6tIzU)q!;i^a2DL62G;+Z7$%SJ0&OdQ%~BS3)@z`mUUC;VzZpDO0s061M100OQRw!fPK2QO9c&f`Zr)!pEA$w>L|Tx?No1Telm30Fv>?N@EuT7oG-ID2T3nsEE<fUk6K>zC42aDbvRHaMGI5^-*BUX&ia*34F%GC{(jV5(KmVqv+f~e^tKB>LIUe#OC0wipR3jbq$`6l64Q?tPlS5#{Fiz-{NGb3HdL9c6X0=v&VLx6qkr8#39{^af{0dD(VB9PtM#EFy4wx3+q&gGQP)?CioqDV1zXF4ls*8{@fG>gf>X-HRb0UWgOFDA)Rq~3&(1T>vm066b|2C67}<Y<L7j&mv_&PAb&oVn3M!-j=6XS+%#=qf`u*5>R4a9@!f`cRyYASN*g=LXF0qu6cWl_228rl(_&P~pqQ4buSFgxTs+&(P096#fWvDw-{q7as9zKM@(aypWU3g2SV_34B5Ma+ep(imR!;BymHP-baQ>v=FhXq!i;C}N0oVA!h)xw}9Nu4feKLj#)ko_A43q@Xq9ht$73%51QK{1tY(yn&GWFS+;3J<&|9TQFuG3)E^+Kj?GC}x^dHT0YnI)KH~oJ2Y%oe+38bEN8gK?RFy_dMV|O@W|wCkgG<WNcJ9Hcb6B534eQSc?~Z1f9VYZpl0eU+C9yJE%H(D|(122dBg(I|JrY^gNn=3Vs7}dVU+PtBG5t%~%m5XR(^L4TWKG()~7B+k)0daHqJf!;=XG<9m#2Q^BsXfS608kIT4XrHK(Q$uMVh(z#-P)}JP0;W7577W1OR%$%Jrj2iAvwWFa`)Do=mx?!mo5p6gN13;$<w#Lgj72hwoSud(rQPdFxw(f!c5fJHvnN1FhFcdJ&Eb`{`M4N0(BcwPrM=7FXn7OBwbjUFm8&ybiiu5{IB_|aktBT#Ct@lTwTgWKJch}Wh(F7*J0@ejekv#~Kg0L`ty4WSaY4-h0@biYMf;lFhxo2(-iW^UAplZ5AL`&d@@M(@y?8`pTI#=ZK<HGB%(*goL_Y2g8hRTDHr-Wodq0<bE^U|6s+k>0&rZPt8cJ^9;(*VVzwPGHRBYp~0eC^xey)4bd8RB9yh2v2qCJ6Bu{I$wS$%IQf3NLdWcBf-QV&a7-tiCLy?q^|s`z6n;bdp-$B+BExZIn<QCdfjI1O<vlje%dnx^r0+Xt$YCMM3=sVyr3d6$7)Br^x$iqKlTDAa?k3R5nuk6>^d=ZCjY=GZfYYZcv~K!yFs66GVVh0=?c5Z7u?|)Out&4pYoj%SI8D=L_eu4D1!8r7>ajp}F<~-Aj9@Mb+jnRX?gxfWgK@f`ple`42H|Uz^I!%p>8K@<O}TEyJH~wOE*IxHXx*Xl(Xo$b_%ty}9b)XktlHQS(E06)G@hKdeoKlAa~os<q&io<omQm)k+L1s6Ts6x^Fkn^HGckM#9^HYs%}_9!f6LLY;ALo5J>P+K}l=Ic<1CWX?H((d|Mo~1PPgz8dG;&3FwoMtQ?i?`+(aR)v{Oci+VB0{tA2g&XX){9uA6E)zGsOG5FwL}#-6Rbi$v7w*_&=3L#9g2fR*>F83sV5Xc71oMsdv?tbLY7tmy%x_2MwRwQFxnk8qu{@YJ4#Xd+%GbH#dxW}ZR`N-0Sqtu7^qD>!pvFZ^x7FGttL!!0K=@Tt{yqHbfxw;i@~HX3^7y_4NEc<#~{iKj<D^k_gHYA7(gT@gD%%PSI~?OZ^JgTPJLvSr3Q2pZqrUZB({QMio)iIVHUF;2T(^55{F{Cuv77@POSE<KK$q_Le)}rc$;mc2eA!8YCUTYJz12UCqzyU=_57RzEJcz6R{6NHD?UfX=JDu%TVAci#~g}FEY%XSNxX-(i#2i7^)fnp~K;W3)36hu6Yy&?JiT?^$SUvYOd|o9^Xb)^oVnrn%Fn<-0AzeK?+pdx#f8gr5WiSnp|E=3En2oD;AA!gpzofiw(Z6SgHvW``Mp~cp5I8KM1p$A`Ep%tr9F33?J2%N=7-F4I>B05mF562xU7EayquS3%Udet=MO>8Qy8K!oe7R>b1nQ*p-(3yc(0+#5PmRm#Fa&6#HF?sHoXv%n7Rd%xBwC&an|#koDgkd_;|TC<|9fJN%8TYJbbzl3R~%L|=AE>saQk8cS8`*eO!Io?lV{!x2np=9MN6k<Uz%&?-4cJc1*GmVKp;w|vH`6Q(+;h<h#JMM~7b>&SbU)rcBGFu340>PoGYXk^WWZ8DTs#|1f*0KiGRGv4A-<7}xBLS7>i<rwF9eWfHYo&IZB7Qpcu+9PLMIU)&+Z6lqFz6nkINjWsf7Ua53R^&*KI)MjIn7Ome)H};R;-a}SE00TZSim^8VC2Exc%w_*qGp#V_6B8hFFcyQEjVc^mc9SPn$qft4g(b$7=Xrh(3q8irfr+c<_7jmxC<`ZT@gO|)M7d=!drA1ud3qe;w3jqLYC>yb8_kndRH(TjA0}N4D(|O2imb8Q6hiMm{1>usXl7nE8u%UpNE$4)NEMauQBHwjkWgG8q&aa*gLJtyu=C9QLFhH064Qu!B<Im9TmB`9Dctlr<-{fLMXJLFC&3vlHrF(Hwy<@p&l*pDR64w&gFVVqrcCQkkp+qKIm@L3Ok6^Q%N~9nL0<@Ck7nli4fg=w&8aW6b0BZTc=7ULi<y^WvXof1D3E5?0>>*T~O)&i}1`~_BTU6l*6U7s<f+}TF(1T5z$WhkH4jHHde8S^Mjo?3_s7Qx_C8CB+SbjjdO4mL2QsR8x)x_`qWNOMO|zv3S}rx(ILBu-)^Lzr0B>IQ_Y+VP9mzb;cYzmun)yeK;nCi=#vCY(k1sYRQD63w#WJ9U9^UVOSQt!way_Y?B3H4NvwZIAH3N!Tn>BQ<IT+0?EBLsX%@LHa{%jOpnn`EbV{jg8NjUF;FW*^FhH*mPFaDKCn7>><xw}Ihhdt?4&$?NBL(RA(wGC`SdYtg3Eu15jDblJ#;`TG(xHK8v)9}9XhV~ivFt<yG;uzd#ns85ZB$tix3?zbcZeJsH@yO!fqv~PUqyD<l>EShOfSB}P-Kkoh4T45S^=xoNEjpG_4oA40O)iy%`NU>-l6yEh!YyNd+B<GV)nj)oIU{zNBR2Da;*I#LV}10axyHB!7s5ym;8oV9;>TDq?}g-q@v6>H766N`#LKMSAtnMc@y}r=p`DKnWd8#!>gM9Y@Q<+FW#Ui!ex;Fle!=@us%eGO08E}G=^`+XDci>Ef$ejtqY~JSe@5-DxqEZeP$Lg7omQly^YoA%ev@9Qf5=g|Lj>$!G(JeON73#qN}iYAnSqbdjCtI=KB3RSa|`YZJ<MI93Zfnfj5J4)XtujSKS&5PSfIG#DV{a9N(x*C#;)e<3qG&{G(Yc`EpVNU|{+yj3`DDz<X0O&(!(@Fvegae>|apCC(wm@4|E<bG}glDEp<nM7Zs%anakC6z@XQDKahGYGL)?Rcoj)dCEm$$!e3PHircC_%w`@y*IdmjPu|TnbAu?>`y}lC>(MP-tq>yz-o0nZfQDz&ab)0Rv*0T=TvqHc;<ZO8@VR8a(yPW^AGu<X>l}<EJRjgM>6o!P}A+>%7%vJRz4_R1WPHlf8#u>r?CqVv(qmc6uC<hxoBTWac3Cs7-44nPNd<uGlH6x(zUqIM?ugRrH%AwG!VVikgjhR&Q^y{?rZDDF<Ke1pE&b`j@l{M;5;LNF?43^Y3IQm(i-gk8H3pqTG9q3TX?wONB>d6&;SZAKlvXqb$Y2rrYCFw-M*TT$d*mt(F1~dtx-BFiE0Wk;Xr*YXJ+%m2Z<G%oIGJxONxxI@jQ&?Drl*6o<7e%`AdbkvmN3+p7$Jr$FU>K!A(<1|HY(FYD))gDt8l^7IOxyea1SZbFR3#AUiw_&(YKB)(bMCp?08@fc5jQOt*qQMJ_Dg8KfGAJ*MujWqyN;YCX~``E<%f0+i4hC5s$-OtGlT1@M9-ASIJj)g-~8a%uT30)r+WG=f8c{ze_xyAD8^KO0w&7=e?6;2+j_P3kmLR;o2*xl5#b00SOi8tLg@;4{{9=wxBK$zIY0J0n$U$ay5X%A&34b<q%>tHL4G46X$H?et|Hr(hNxCYICnZ=n7w8074>W2Ht71J1OV(E#Y4q7~X7HC9u~_Z3<U4k3Rec^R~2Ebe7W8~&qHqA0WStsvs{1fX*ov;|q508LlF{g>b@xNK&U8G=q8xxPjVh5C{K&*}6l02iAni3-UJ%CX`QGMtY0M#<{93(mub;U@e9o$NVU4CyDnK*U8hcNuTcAO|F;^Zch=$Y}JPHm8CKsy-9TT(Lcw*oKZT*5CYgwIL`%y*6$F;jL~Js!PRPltU9bjv2$H8?gG^dW@|=6o4#?3uXqsc8eTlJZ;tFOIJy`8touI%o*37$Rthid5O)>qf+&yX*~2bo}PqY)FBeH-9ml44N;0Vy=T+&hX>|<-IPqhVF|_T+R4(n<rotKhAe1<D<&IreX}mMrxfA{Ch^oURj_C>4o@6j<tsMNk&PijKh~gqKm(x#cvd4hV-<zq92BRB(sGkys-1xZG%}n}g?1STLe%(4HLbLdUG8khrYZ#>c)v$qH6LGUg-05!@j5xD_qsP2klr_>X9c2ri&CJSq1z$(!92Y#G7>LN|Lf2j`#LaXaL)xY%ZlBOmxUvQf2E8U*>1q`1RdAG-Q2%0WpCV}TUKqwn7AHPc7-4^1$@j#RUy<-@k7V1@4V?k*YW}ybNzP=5|^cr+KSc$lz2`Ja7wlGAY{Oc>8yA4e2tow52al6A9#{A#ZtOQjO^CJ!{bj*L6BkuGUN${q*t|t(O%VDSQ#?B%OtXo(=2{??vI^G?H_uwOXR&s{ErA>6iviASRp@%e<(}%S?@a$8Dj5RMApDTatcICk%G-b;z6fl&Xr?3S?6E)lq=Hin+Y73(`L+w4~@wf;g*wZz+tjxb2TMP0%fH2Ij$!5J>ai$GVM3Q4pt=sNK3$R+Zt|u#d_q!2NVvbX&;!<24sif_^MyfW<S1nzUcxP?puB47ewB%`F_>rgcfora$r*#E(=QAZmtN7Z$+-WAT^`ECXyH{qv-YfP*3myrR|X7^<;US2EdpnQM9)-S>_sU!(=CjK}z}1q9_E2Og?SGZO1vP-JG`ks?C(G5<YRk0ZnwC9kx}hQE7MTcew5Fmn2r6SN1Kb>L+i<RksUmBKQ`{Y|zxw!N$EH(cW@P<ye1J$;q}Q8_-1fkvPPDz|dQkPs_w-vom3^dW9`)`XUaHJ**K*SK7#iG-zlR+48yZd}$g{bjj~?%13^_BJg0V1EQNptY38DkpWpe5T#DukElqR7`csD&D<p0y?w$Zm3U0CzSaHDct?YeevsO4|HJ<o292rz^};TAT2-I}r^ufZW~)Gf&XGAUlg%S(=O|L8WG=%aKX61V!NaJ1o#^a0Yv+1NWkvs1jQb%6sDwok$LkGgHkWi#i70a+p>Vxi2G9~QQBtg`bPBy0$_#`f$ANL=(2Pf@ki98v|DD3ag|iZJDicL-*fzXllmZ7=pA{x2c@R%>pR_-eLE$FS{*q~yxByd3$o#{?xS!tOvy{hnGTa`1s*W1%4wVrc{UiYwknIRyqp1)C%u-K+y1DKtHp=u;gqa=RJ{)G3b-Wr}G~X&VTVia%E3Z;`9TnHz`^*J)9cXLv6~8FD)dH37s59j`xK25b(6dziWbzBmZ*q1u98@9iky6?I8h(r19f<jo*|NkAZ#WF~f^^oM2dpxd%5XL#Wej1778E$UDG3}&)trEK%&3?b5=o4jNx22*1KxFYJpY8ci$v5pWk4|&N){uY(IjK7ca;hO6mSIURE0c8;7+Kf12C{)57R}tIOB~)R8~-9aHLhF4(lc{2}ErjbDI+WM=MTwY|8bj)<(p9s}Ms<DN{-*GRmFycDKdu8D^L{GdKi{1K<O=13aUN%@83%%!{&SBpLLo8?`XD8Ddh1Tty|qPKz4p%n%k5Ml@i?ochjHmx>z|QI+MY9!9<%)(e{~bke+CEFv0`Dz<&wE_f|<eMMOsZ!e8!Tv@YX8;)r}W@Kn}IBc<MWMb6A!ND^(DC~#M&^Q(ETH|OoE*FkBEp)~_#-<}xd$TN4<U!jYO^!&LGAv+Vts5H~QKnky+eYS1A^i9^?(@c6w#KFo!u=jsU%%w&8S^ZwZkBt%NP4lIe=rSUoS!dS)h(N3kDWTEglAe#QCf@005LK#N2Ui2sRmOls^e!7T}v&Y(Bp=YTOGnCJHqD%S3W1Zxn$mc`?5v&uf1-(?cO&TUHkHT=p6DaTRWK<rjsP55upoG)sT~1N8)D3>tytP(7EXD-&sEBP}dzs8FwSAd<mVi#|peJ9dwr(;cNKbuB@n_Aq1aY{_{qC67GBM-#y5#4gWcJ-mr2}f!Ww-79O~b3;BecXtew5VVe@DT}+wQB#jKuULGDA4<4_nc~2|(#btIVpOYB;(q;h!4k&|$PA(U7Vni7S=K>}(5|II7!NJCc>cyqO6B8zMBv>fg#wQBRIYDsDiOEoiKmy_chr{Fn$&_Fc9Lhrj5@}{ynTeed8B;kFd&gFE$~joMj~kA5ATYNCcpw|KRz!mc4HjYRWO&>weq;$HKWR3P?O(e$#@35h;$qdg`w<T5I>M2C=k9rC-#crlJCgi9<lmRa|L>NK+xFC4Li=LVX_`C}NwCoW;(PAcxqfb?wz@F{J0GFT=AZlD+9NM};|=Y<HjMGXed%xEa`Q*1+bq|8mwZ5?g!(L_en0n?{qbXG>F?uva=YKU7a{M+N^Ym#(M8>M?%F*E--9nByT5l{-<M&2XXvjhng4lYkM7<^=O9CNP?lsm5Hj!kZ}0t_eE4slbMV>SWqkfL$|%44t!r=X_2(eFV}<ddGkbh+*|}WkB)f~f95TMHT)8c_?D*RrbG!A`bqHb9g|OX;`ojpjx8FmKozKbS==~n|ZrDR70$~k34;Mn*{G#`E>z5qcYAE{bm?BbzLN-6kj?OJxO7Ovd-p#J#!da5B%&GGNQ7SP>Og@xOOedyOBVi;IrUS&8n@_LBB`{J;JZd6xln?VLrI9gvhNxO&Q=~;888HE6xCbe*Ehh6(rzRMn4waiA0gSm=v5UQnlDKqg4H`JN7%RfS0u$6xr692lp3T@vlCgDE?4q4$9TCI8I6_n<3&Tio78WL4P+SlxK&Qb-$N2?ou+Rhz6f{tfkkARk1qgH3ni#4?Q|Ty6$^vaBKp?ARQ?i+qk`5rs>iFo804Y_W{F(i4w}WyWdu(aHot<OGv}G$~3XmlxCF|FHz9<dSxoisLGCTHM%EuUt`!07>#lb;_{GwbZFUR0R3fOg|5!2{3e7hg<NlZ+gnDc{VPLhlzYSF%nTGXYLEmo04#v(FQwKp#NU>y?f4^C+{Aj<?sK_MSZ2~a=-*d$VbNkbX}^~g{-fCQ2Nn2V56ONdDYP9VbJpuhts*dTem)8Pc*&`22p#DRheAbbc3`FxaUES3&NM3VuO0Rab)7~mEV56z{6si=VYz%<AwLK}$@gyZucAWR2dyOl08qS?5BKt3jx4;Op@A@Oi7AQsLCjtZ8|XJf%|PKIbca5^v_P>JOuGl9dCx!^%ghx`Aqgm8S&h<q|03=j(w%|?jk0>Q-7mf<BomXFU|aOrN&aFDRG;P~K~Fp!$0Bv1z<a1|92>p&q@R8W#@9wM1Q5<vo@lMXM%>qDdSQ}4iTuVcvplDDd(oL}!@fE~1{4oF;7btk^eQMaEujR%V&jgFkNPVP@%FWlHu0~Bfr;4b@DDLG%*S{H>bCmYaZBYI3+4hOgPYmBg&*BAD}S6=zH_4zXQlkt-7ZL9n9p2%2IpY=M+?56lwCsr6Uus-p7Pa{XH(i@$FMTv}5hAig=R3iT;C8H~?&de%0ThoIB!(IgUZTE|<VPG%GW|bR@$L(-H+Q0+489K-1?eCA?`tYMi|K5YD77N$YVae<u7x+nnb5VlL&GB?3FXW2#0|!aNUEgT}9py^r`|;V5BnUKb#HP3VurCe7-37Q^R(<ah0}Vi4===QjHMfg+C{$7hNE)3>5)uaN3MFWwz(s6hYW3E+uI?))C7gRDwG+|}%;PqM*NxlVtIm6YqK_;DpLM_2ouNtzl`nngR`=!x3uyq-g=9hMAW0I3Nw?J>>oZ74pJhFZ!S^aPI`p<K>V*;0C|tJAq$A>C8)-bM8qEf!(QG0XxhSfj7aE~S(9poW2CRWfRD))yU;zS!KlFcKQDH$r0imKE6%AvLSR`mD`M($yImx{f&P85Ir}b~#Msd@}Sfv_pt5;Fh0HSt#cXQ$=n6fDPgWO&+v%gkZy+6IN1Z-`CHGZ$AEQt<o)_d_u5-OsgB-qtKNmgc}V>_BgM8>3aJT*I*MwEV=ArUi;g&uJ<jLMiZggsqVs)c;W;Jz&ND~e0~My#S3`^?8$%}YB_Gx}T%<Km08&*L}2E>J|qg<%5HlIG&(Golu%71M3(9IkVezVXK(Y|i@4G`eW>9=CtZVRX7}TV%?v`x@P!T=rf&>Vs3rb~H3UwrdFEI`<H2^sl{rBBpHfkv_W9#~elGk9&d9JIApT66tgh9@JY7k+joc{QB5s_C?tgWk@4)B{rgPM@HE5NTgGBPO3s%DunuP!<hbexFLs&2WL`tK~+T3j4tL>y~yY=&xd{VGea6p^D}ue%Z#QzGe%K7(<#Pd;R<&`tr{uQQvZrk&KSimjEKFo;s(o7$(+A*J0)G#;oo9ZuHEa3Q680%lc~&$`q1wdQLZF9Q9hH>c}-N-v_Lw_Kj^`5Ds|3tS}0ESCK!$7vayK#?lrGjGASkM;M0H2p29FnTx&kmbPp*MjtQznIUB`TQzK(i^rLg)L8`JW$}HFC^I=k&_4#}n+cc`8E{e|y%4vUPVVyX-YgsE^6Jwz|k7Gq92}e(Ka!FZHwLxNH=u;ag9Zsl9#nF!sy*4Mh8DXHyWVu2bNw?P~`iRop?6frG9E(0F$}?5!%+ADA#6d+b-3Kb9F&H=%WkoZ@Qx<2!W>MU%sFnDAi>aP7su80ws*`0R_Guq9VyfY2I2V0o?1k=J{&O)(Ug%HCf9V`Ou2c{4!N<G&{bH2zt>d@bO!3@%_X<1sU@JNUhwzo(u6TRweF}G8@$X+l@QO>&^va>|0mJWY9KA3cwWy57JhOR}GeaC^nIAG*6X9e~Q$-?&??K3LW#m1Xkpe*A0E3?_z2$ps3uDYs;ebJMeX%2a(f>hhmyaQLbnrEXyR9wxJ&xSIW%#eT=GmE%#@Mctqz-m!JVhEhiCC!DF<f@Z-rPVUeO=j&-$ixppr3@+@lL&9o45IHE6~R?^HHbz6C)T@AVt_9NfsC?94I6UqzsjdSY+oqxUmdio(Bm~oEbAQ@ko&;qa*!V{^kU8vSJ@AGI%Bo6zjGE6n3Gga0?kL7V9Y3E8G?w9X3jddx?s|g@{$y36FLl+Ib9R7@LiZ5tGW1<eAN+5Dse7T7(vo`CVn{Q*S1_m?EnAh{ymDI=QeUyVuuai*-=<?k+JGp+vbjH4PSl4i)Kv!~qOM29Wp&QUjz6cr&aEcwkz91V9!IZs6R0Y~YVyV;N0UZQPNOSWWsbp&!U#3P5{=6eAui7fXkId1KtTtDz8F_gHy8&kPVwrp1E?7cl(n(4lg10mFj}b<QVvKX3>UQ!*7*Su+G>#r>a|&5I@?bH;8%C#rC244ICZW64R0O-`y>P9(=yG&36)VRIN`fBF15Z-?^^6OI&mCmI0w-R5iY^@FW5|NWp^OxWjc%l{8yyL^P|yy?GY8s*Bzu(!xNG3@#JYu;^-ZFH(!aGwSsRgfy$@mD2RAcPCy1s3bBd)lA%!7-KbndqzhS9#K+pEl^xm!Vvh`*=Ho{g|ZWlO7$r$m+a$XQ^_dyItkKObYIEceKUJihNnIXenX=ZER#J9ZFABJ?z|PdEB>yaP}K1&@8%Apz$#oWGnN5?Tc7$Zy9=5w`xNJp)nnX@n7t$&oUw-HrXJHzWY}BTOag@Txb|PCXLvnd}9eI8=K%55n!GcF~`-EffNA^#7M7+$<pLjExJ)<Gekv_bWs)t=8F8xb=hX>rK4qN2nQuG{B|+O9=XjC1%#8StxXxM6G@&*$HSh$s1N@nx_*?+C(iXr#{p(iBwoUDp_n4!@n9&cV^ZwU74o}IW@STYHSQ%}VT3R4Zs!A6rM}(gJU5;gG*qxaAt6KMLIs2txeS|$PJ~7$B0@dtw8K_A{FH0Lm?Dt`DHoF_laP1_B4QxsWYq<)r6D%gw&%(=Ov`cmZJQ{PB*!0>OLkN*kE(7o?Ay94Sy_8kEH<xqj6|XbMk=p9<-z}Vp5Vq$W28h(J1!=-S@9cHMJoF5SmaVD-~4jS+${5ZME^NUD5HHz9CscU?4&P+A}JU%QVTjBYEl)`bwX}hcEV#VSN}$)j#wiY48u`XNynt56QM?j+j_H+9L54ygVmj6xf&T#2$TXOH~;`nEG`s8g8)HY7Kn)#8($<6W1beJVHobhz*NkF$g5Ua)Urf%LL1jk^!_>cvR%6f-EGJ3@7T;xy5Ei4ySn<zuANrK{9tIGw{Xx3DkoEt7&9@M6!~`BYsx4rqRb4FUF=;Q^?W)Uio@whQl}aMvSF>S-5Or6Votp+z<|2(R77+WvdBhJri{{wP0TGN@fVFLCUdfp>3}{iIEY+T5*$pHp}_eix?Fa7qnF+M_4hh!D4Ct9MsDYa6e8Puqeh=h6HSv_cHEhpNuk)z5Ho~o6jt7tDtX&_VuHLqUTT^|6s{=CLSd}OGAm2_Jy&ln<!%!uY_0ej1;q9;DWTfsuf1&mqQlHAvN@<E*yyzy0RR91lRy9%9wrnC#PMi2nk8AB>Id|}NL0+vB-BtToT+Gxf*ELxGDK(q07d{o0sxqY{P>~B1itl2s|0W$DJ6^K9!ztQD~p+}X=H$5^irdou9ZF%Hep`~*R-=TkGx8TO}MFBB$3L(2h|U1O{}4biZ}GpsN1KIpoz#>eq5bvq22&p6Yj$HT2aNaA^{Mf@?@dzeUV}{x_vb_NvY)4U+R?R`p7Z?5=w3RB>!O8$M$b}YJ?S6K87zNX#}%%?wcEVy6|N5+TTnnVkV}W31SPbpG!S?9Y7!$CRmF8O{QI}BLV6$hP?Nrv{0nj35yw27c(zPA)N^Vp(Z)~PB#(rlI-Vdce$=ARV3}O69PYGlImVMIbD~1E7_*kUn?LfNz^&%(95tYl9FdU(d+68I@aHUsvKq!u2_6Eg&GDe_Q3`S)iJ(WXSv`Ih43J<nM<;sJaFSztzV4>Ii4l6#n|$y3r$)5y@#bd;606k(-p$X!U9*09n{AToG@}(^(9xWg-DnxSd7zeMtrAD9yJ=8?cMnWs~Iz6n8w;H%`rO1tB|Sf=sPMTzw(HRcsQZZ_)A0q3R)*97z$68Gg`TkQFWbRIjY*GgHmF^tVL{o_ZBkcVJGmCOxUhac&^M)T0lMsD++s+6!>9)j5e2oOJ$Jy4powl4|r9}sC8%y;<kXuW%8zZHvO<P`o+C~B(LL43|S^mCl+sX5eu$elO93n)TFu;U=LhTsu^#0@~GBGxc2?Zp@KP>;Pb=C;I8nxtVq_xG*|9QJe?E#h@t^*aCHb?a)%NTtHQJ<6+{z^C*2mjhyGj<$Bl1ih|b2wIdix=qBm~Bzlnhp!WooUarmCfWr$auEobtw#&o4K(t7dCSN42Gsq9t+>i7IL$L^<j-00$~bJw$Eg|dG9gN5%fOR4t8DMf}w-jH;|Sc}dpyn*a!pu&c+_Ub`FEv7#WL)XWvp5hPel<y0l04naUW}8F-S_Boni;mS+gYE}UkOV7)8mI7nLTro5h7LuJRK@tDUUfunGcG+9QI$=Ce+=*+W4E){)*5-1ak{_AUJ+6-2Nq2yBYnzm7OyKBc!u10R5CV(Ax}cE2KD`vyaJYrNePiL_-kodScj7nY8Fe~u|dxbmPaiUhbb(XU?tXrB_;ZnR7sLYoTt_6(4k>35@a?Zh@Kb?9RpR=KlL!_<jItVt(2VL*H`;Ef1S*eKM^3C#~)kRDyfgLaQPU6*kv>3kC$NH)UE}(#MKFeN@E}0vZ=e;XW_BGo58R}GAGg;R3IBvRNqksG+sQ&q@KFgsY9GiayGsCJpBAY_-Ws(UwYh%B}%cz_Jivm!!dx~pGyzG<^j2#2GodBc=gM>{<RP;p{^q5SyG8TlwtrKCQ*6rOLt~Kn_hXfEY&Xt0Oq0Wh5)!fJ`x1z>>`s@>eblIH_HOAebRS|$P?*@G^B0vw;HU-p~>Wm!UOEIDETXDWN1;^dv^#G5IUmiQp^rMd!(|t37JA{wtZyl3f4JG>#B-k@S#O#0(7|cT5B~HDy&~a6urV7Cd((WbU<Hvn$rR^K^gvv95qU1m`e^72F^l0#2{pe+4+zCvllM5O>s%Tnrm*@=A@|=!W3HyjgZIDSPTg}q9Uuz%rL;PU`J$<>g-4r_ct@;FNYrH#$ihC#=UO5n~)Cmhw*2OAxE)G6LsiT*lw90mzZWc8!mv2Xzo?`dlWKwr_hK&&X9W=$bILl`RK1j*Xa}jDSg*KSJtO(d;BX-p>4273ECAM0#Xu%M(+xcCG<qysI|yc>4NHo5>EG{tQN$-X5a)42Ry87c-~PHC*eIXt+!H1v<|unzB4FGSQG{xOHwro{Y1b>tkk)o4cnzLVMSKaqBOm+#*!8!$-XT0G47ldSJ8e}(3@SAVBBw<(2k{Cp`5$}m;%f&LI;`S1=bMB=~Q_KJf*#tI_CJS5GZb=Z*pkxJZV;0|9+^ZuY?MMDFs80Dp~o!k*EYm|HNS-I5eV(%o#l+Ck+PRs8=siNggnPi9BRL-I#<nAS}?OL&&b7@aDt*;pFI~br!3V_q$eL^t6J7X4Ii>L*pB5m~^o!)BbS+ZBe9V;$8D023N!tkFN|Vo1s)IaZ2Q!Jl<*kvCg`@0}zv0sg+;VR>X?%RysC72`FMa1c=IVY+x<1&2gjW<A^o}S08_A@}0i~OPwK&jxFL%7uu7}r`0VdurZ_9Ovb>zj=8cV>#HIFW*)#SdO>H*v-#xfAgLfpL_))Ds|bO@?X#Mv@`ZWD=kIYrP8I~X5qPDn=Q(y#R$>2%X{?t2_Xy<X^F~;ES?#Lb7o;Fptpw{rv9GzpLk|(ZF^o4pMHA&+c<`GPT{<_;olLpFJ2}K{%{1@W(`Vr6X!?NAnbsRw^m5kes!`D`(42H*p*hDbHDXB7kTl<mj(mfQtE7E$DM26Nstn^+x-B8@j-iRwYU#_R{FezjjOv9FQH4jE?LgZ7{$D<k5`5h=Q6*1dER$3p+gySP<}}XIC3mqqF#29Do%F*B6uk}__OKOK?40VTN?iD6c>(0t^<g*{ls-6rXTsXK;tg8Q_>7O~-nCmr^yayobkD0hytqZWCrhLc5hRrZv}MHk-9Ol*Pjg9PKWg@bqmc8&`vJu$1;Q>)=@NEhB$?iBR<{&UF#UjPJCdNg3{f^=IXBSL5T(GMt)Qt`Fyu`~&GFI+?nmun;v;mqKb#H*_A<RW!6{GLe7a0#a*_ZB42d#N7x(lMQS~hfdWmgh#V9y&FdC)M5>i(wzx688m_zAyou;ttHa1JLo97eoES%_QmfoE?mC`}zdhv`<czeuYNRYbFlVRqML9SeLMsjvpspoB^X?mh%MP@ePDn}@<ECKv)=C`mUv;l0(rd{0b9u(Kk6>4Mg5y|TcRM47H(<4r7Ln&WvVq=q8r-`i}i%W1{H;>H<wXbu~Srl6!xHD33x6k=Axb3*F;hT=95UYK1%s>!{+X~TCW=;FR<%cwUKWO_<Tp8C`H94%<=zetFYw{8qV@zG3Ca(VT!0O+>F)3N#5{JSb5>NRGh0+b-y)gltL&WD>4c5iH5mS?=EYetU(u}gV790ss&A02VF6H49VjbEidWEDg&4{iZ;>&?DHrvHxI;X}OHL|zT^lqe*q&~J{(L{22PWz3ntMUF7tX^Fonv_>Ot7QnniO!F8APH-@Lr^Ibm?Gy!069>RAeW)5PJKwJl}`*ruR?3Fw~L*+tvW19N1{-?===E{<HaO_{!8NR?#?<8quIc$)EkBK!xHqbY~{^D-W5b3sQDCWpl?ctbbIvXw~+1}c5;gE1jMz5Q(%Y%2px~sxR$5%xHt9{8iKzi{WXj%0xFI-@%|@Xzcr+_Rh07OK<cn2GqyWD&oFk>uyiA?z5OM5$>`RkzmvhQml);;8qA_)2?Str1nDKi+mf5yEy|flx4=>P2?@WU@+~=`LsBaVP8JSjM463okhB|!(D5-nO9IGZPsS44a*~oUb2Zwjx?l?YI^6G{@^+;8{qtj4DD^VMFmCv)W*K-M9D@pk4DCTNodJg+Mq0H6<O(f#F#5%Xz#rnA%q!*+<5GuO^7tt;L&+Y)Pf$AqjurQNy18m>DE2xLR4@i8eVQ*V)0L5tjt^ynl<!(of*~+sRamwTK<*d6ONG{?y;5-S;ekM{kbW|Be>rRWL3vjQM%k(?1rEtGSn)}~D(Tbnl*9=d9xt`~@SwTV#;9F|Mu^GoPv6<XNhx0L@PI}vX}_N5RGk)}!q;&C=uMMz;r{vO&0%Ed6NRRlZG?zzd2#gd;@$u$UD6Rd8tG;h3n%3b-H#(7OK=wG!B2|T#{p&}8pL;Vswo3+K?U-LPx87+1JJYb0IrH4Y_)?2-{D4;F2-BioSHDj!Q@JY;*m26Mj%#liBp%TLkH*B!1)0gf}QwOT*#2eHm@kzw)6Sm?nXO6;02$@3?pR7<&G*bu0JPcUjGIk`rNmvjk?M<_zd*`rouJ&GH*p|TYjKoXJvD7eGK_(+cNk}RqQj%7<mDU`3Yi%ii`f3^`rj$Z+J2_vc+|`TojgAgk<J>1vvB;H3?Bx<+V?md))My;-(v~Y=ALA2=r}?Z=6sux(e&n=|5QDe=-;9Qa1eLToC3oFh%tv1rxicK#2QfGgPsZfV67<0Vd+5D=|*t>&hf_b7f9nuPRqSw?ZxfiCq>Cfmd(BFr5GP=x1HNSH~~a8ke<ZnQ-OW?p~?dY`Yz8o$D(cb(UGc=lhBw;Gpsm)-?HL64GU>_;R&P?{!7o*xGCnn}%J5la;p6ky)*KqKe6$sLI%1tmU6ZzGm{{qbxrWkiI*yH=S)q^3agUvT{0>?cwX-<r+^4opJ&mJ{VI$h!&?i_xNL!0PD@qnBdH3C~N5>Q?Tr6AuMf!rnvR$D1^o0Mjr3;-+-;3qLSTz@oWj5A|fGtVNq$W(;L~`$E`3d-n;d`H!Y|BrThFqSE@3)=Arcfte>x$Wi^1|fHVn9tffeD2$+$k$O~_#H43wRu8GL(Jt!A3D9$<v*wfeo*_g^ux&?DGK2Wa`g6+vRo_w&zHQP7fL5F^!_htBsga`{3Loik@Vo_V@ufFpN_=C$pg2k}eBgjs{XK{1F%aH;`s@XL+<Up$>_c%oYOSqZTJF2R{LsadEsqB9<OxB1jy`Yh9avjIBbR}jT`35VG;jDJ@tvtt8f-JB|W|(hIJi<*`CpJEkObZa>_^qomWr)Xu^c+4ANL`0pnPVaeTMxZS9EfRqXLQMWsHi@<<M-t8(nqXV#QtFB%?vCDXuRzNi8cb>K!~{%kxv-lgQW0@K$}u*^f}U!e9xTTYv$$^Ev$q|=_LaN3;>!MNO(9YZOG{hhc)v((mvl9j`ghQE}s(|EpY};5JL5$QV-=fuFkDbY3ReYy}2lJFqEq5^dO~HEdisrZjVgbiy#3O^oZ8tt@F><R&xEuENPDD2%ubQ%oed)x`d2urU2KW8e~uro^gjD0j$e`?_-Q`@kw7Y27^*}MEGJnqgfE0cd{Kg5tvnkUO8@TIe>+D3x~U2<oIeeKS2K@kl+xGJ)%r?!5$wh7>a<DrQbU`%X@puLG=@cKpaY)`C7sR543Y=m+&l<!3#0eU){CG>sY(ivz02>QH|grIMMl!oNO25K2&;wCBwxu$6h!9HQ+At8DV7Ax@kaf0!ZWoC?V=wny&kKrV=e{2JuyKY7=Y=jeMH9je_LGm7gwfVBCTFGcc0Y$V2D#(kl7_L)omT53bZgh4sAt;9!f#r*&xgRIm5Mmy_KY>(-e*Em}?cro$5v>kmjYhtP$STH9!nB@H6kdc?vo>Yq?%W9A?MS?$yXT8i9kJLx3A=#jV^$RONz_@tmL(B;~CH@qS9uDOy|gx~lfE!$0^-)Vir>kiXKrUV0yWefWNM1JmTJ#)~OziyA62(hpF$*JOwdGc5$NK9xP%1$;psj#>}MunAl{wLRW>0qTBw;YQxo<u=<S+b35=*7%K^aWZki*HdWJR=9@gFn06*=->K(ey28f2Wv<ZYiXw2=%rrr06o<p;Crm(k0PQ00;go$<j^=A~Z<RJEIK;Zw4tkt+&rgbX2b%DfdrOa`~IqHf`^r_fnB*&nge>TzC%9Afu9Oay<cA*07Z7U{KzXp<1$b!YJq%9}Pw#y<|uA52SC^;Lv{yKhX2h@8)r9o^?p$(k3_@U@?T)v+`0Tpn`C>n6DW><oSzna|Ct9)z~8edZSMpP{&GL*-Oq3>iDlLI}wm2RYC^&7kj{0hNgPotAK&GqTsNSTt&v24Z#6ncMnQN1;FrVXxwiRn~-f%i=Ac>08^+$!Z)F6jHb>=x#zM@NMMhQEjQ_IPUR+63r9TBEK}wWC%KZG*YAogud5JU`#83;ZL#0aK{m;q@jSMK&QrU#7e-^xS8$puq>^Ix>I{z_q6lf#4dg+JXAM!A5M#wUsa>2_sT$y)vyz_{)mKAYOSNhq#C!t6n#c&6K63T8s|7s8`KNV$cmg^DHbBeH4-1=7N5E6DgAFi_-rov6w2cEC8ZV$!l`q9uz9)o3%X>c$xb!J^R*!b-V7i6eOqwIlO_%Ir@G;p|m0V4H92Tnq50`>tGf8cO5yAsX!W%1IGE#j)6^G_Ptb!K0vMBG)q+}9M$E5H2=YFByM^)`Jki)hyCf8f@Ee-XV+=+%0`9GSd<W*>y9>1>vfB-cj?2bt%jRef9cYekjV+Z}>GVZGDK~5N|$2tFqtb*6P<M$3xGaDW(34}EwHPs;(>p>-bZ-eZ!Vj_qB-i06ej8wMt=cthvFM$7`8cvj=2;OjqI=HdYA*baymM7m)lEG?GQ8j8*23NV2cugyX@OzQHq||OMJkF}~!<C~r2KX9ppGNe-7og$A-YxfIpzI}GBZKP=wNM@GZ{GVO_BQ6+0Jp9JOR+RQyI?L2-*Dy)Sy*0#yb9OM1f3F31b<pkH+TduA>#qfS51bex~`hZmYzd+kX(+5_B%9%k~8}d#A*OdWvUnq3lis-8vRfSeoA5}@qZv(Lsi#~3bMrY#^pO7USn)E7#3^KzLd_Ox>wN)F3a~&-ok;Z)q(T+B~vu2Z%5eIEl>SxEO?-#sRM8vcCGudIX8AyimU#h95J5|D4QZnfZpLbmP1K{msxHSObNgi%kN)wOBmJx(Q{q_abTG-(IwyLjKwK;Qks?E>&YXU`c0v9JUSNNHc>Ts`NhE;L_d^+mY@A)5(y)&7W7!DSY28-5Y=SGN<93&XjY1R49$1=Ax2(dWUP6Gb16Uu#eWsH*)(?nAv7?xWJ0m0Deb&muHlL`&Y5`la{S!}L}t~AdPy8(s}rgsu~N+#nckp#>{7yNyvff4h0#O<{U;jK!85vLh1o`vGfNVVW4L~HOWs2u<26aRp$4nqLX*Ql(sm?76>l`79qEE{sc5b2NGi#Kf>n7mm$tPm9WRfMU1BJW##06O(tA}@GQ=Z`=Iktw2v5}lXX=t*cGouLA#VgwGli~K(X4r%oiMQ}NG9yqRd2>w)UmMGDj5~`5PDo_63r-5INvFADj6@955VB7L?sLPN4Au<)+cJWaWzLjViUb%<9EQ~RscJKB%YvB(ZHKY%3LjiDQJxn)8LcK$p3O1Q|I*%yuFA5U=nf(WBrG)?y2LR6qJxQ&~GZ^8fs|giPRfVhZTSMJn`ij+tbh%2&j+%N8B^9%T}^F;|f+bOWI-gxD|onrV4$VFV8(gC6Gy=t<Hg$yc8TEe&D}NS5q%)sq(sjNfcVZ<uL-C^#h3T%lxRwePr}z<BV_f)-$)I)eSO(VaR1ehQ`76ou@&xCFD{xGkM^DBO)f)-apVn%%im3S!$94W$Tw?AGg@m!LPW2Qc=-wHnl4Y(O@2u?^O>;uw<SdC&z~ZhoKcBJOG4<d-GZP9QmTQ647E>`T$Y9N%`N%=8zs0ROY!!^Cp!REJC6;sc<3;y+Pauf|=7dh!U+j&s<leTW&RLlc<s8Qr;g<)9)88P#n{2;8NmI9T#~SryMj{j_ZgZ1*e3ELreS{h?U%u_hfZWIn0nW%a}olM3L|-k=>y_+a`>=RwHvYlW3fZYe+2`&Klo(w{g-58SBcgG$RxmmXQxW>d4KFA|7^P_^cd7eZt3Qy4ymNB&G-@Yw@TY)i~DCsiFT|=4<L~9l?aU<4OrLfv+{Za)C~3<?m=DCI0^cT`;Xs!CS^KO3p!6;Lc0c>L2x+6N;&}4d#oe#&1&nr0&~kdWP&XL#n>O4y??6@g>HGS3k65w8YfZwnj{V-2}bt!fAX*4Os_5w+(V^`<BYjj!?!80o_$Sz%8#D+53T#71Z-(y5#dvBN{gJK*b$?2$D+#`7A?79U6igh1{V6tu6ZX`4D*(!xqWZqbW|XRq=M>I_UcfIJ#t9w8-LM$0AGld&Pj4pMj#u>#%{`DuW28J)4sNrW3MPmG!*|NND9kJBWIYF*xLZkjza8?O0-I3cjMw-?CKjlq~M)Sq<$U@ML*RldLw4oTf0Of@v>Un{;OD6aP5_tN?$VA+5mWoMs+OSTs1Fk)~3}Z9qWc`rdO(Jqt8HTd5i0@s`@mBJsU%t=9nb)#PkAw7(VK5VG^=IH<6uqg5450EJS#e1fz-7#GKVlRM<bJDl71olYA9d5oE=o~*DDh16NZ76ONs8R-|2Mt6A;t~U0*zy1&Fl=mPD5phi4$(nqb>4t%9p0?I(cLgewfIP>=7fUf*sv&3nx3h+XIyTz%<qh<=%DqfGHi0IXL9Ia^IP$yfk9+}b)!r-1&59a$ff?>**Dx0>;a#}fu^O;5!vAa7Q=iYRVQB%7=O(q@F_sPgXPepz<+rw@LSm4}A!)hj4#=55+cn`Y<f>Z*py4+x_Co%k*uKe(ZioEX51LM|F`958_oC^4!C{^P==CMSY2prXMezH^9)n*+)iKXL!L=_c`yjPmoa=bqX_gktCtvvW(Y0w7CZv8i<N$mSMp%@W4?thy6wyw1S1P*-XNO>#X4PkSd-AZ_x{Y|o!Dzcw3gdc0>_}|?LZ#BPC^jL9>C`F$A$!3vQDPd}KXu38<UA;2q)H|o&NymJ0)NwKMkMEW5cV4s*ci0HF!xbhrKA~H?zI2;{7Yt9lI!v?-(ff@&BoKx5z!^Rkat39haC%nI5K9(CL@-XzEWCkBh0scRBJF7E>dm_i-`&&T|yv|fF-=w#_s0vRPn%G)xWbeqN<l)qLNEJdlEa${kgc!&`fMA_)tvGA|gO^Qc4*sg4IHlRUuQflqmQ@nETz<{0@*QUL23BUu_>;=QX_MRKNk;y!cdw>cSX@-&jBjK*JFmVGuE5Y=jp8<lamR42cZUZ0V@aJB<#7HOm2FB}eI@$_IEZD%k)db)&N}IHRHp@ifMO-9<!JK?1&dMEqeSWDHZB2lWSs+L(j&Ay$XV28_&lF_RcmK%N4myJ{Q{aX${`AK=*I9))}XkxK@>l8lFR+^<Dhk-~dCc?s~wDlI?|R}_dNiUm$Bzc_f0Lc3N%GX}PSI?p0kk#r#bj&Z&;lw;=R3(q2BLLknkRHxs&R7DGd(U1el5dnCK>t0DrnsMEkZ2oghB4uyur4|!!k`LnuK%EE-Q3C++aQTfl(TX)&9a5*fIt%cW$jBQSMoMedxJIO!$rMd(Hs&%J63nz!)xFqd19cM$Ffh{Oo0)m33CctwS?uCYPK;be+KKJQeYAi5_U=?9?aS(?GT%}ds{=8Dq;}-4U9FV}%ax5uyed?ZnR8}tHPS;jbxKEbSc<j{P729<_XP#=h`y+wDA3l=cwe~kpf(JSgjSyu4%Fc`FIj&EijCPh>~oM!J8F<?vQ)v0vR{akhkr<w_sUUe$~XC4TlqbOH01BTs<KBFke9BBZenPKgexV;dO9GS2+fl}B`fGx8;Mh6!5`>xFBBgTc$-zx5*x01jZwcCXE?P2G{cZ_b!F43p70=gc9Gq`kuDY6Vmi-g0>P8N8HjUkTfB%q^*4ussF*r8L6D3lp(AFnij|v}`n?wcRu~q?YV7~aNiGPKhC_>b-Q7t@nFjFYkpY|Q=rYk~Mj667m4TQ+eAI57_S`_K2$kjFnFcp`lSJzjh6Eo4=S2nvnrJtk*a9BWWiu5JD&)stX60PiArr?j7)_KtZlbHiAT=u2<k#WoyUyXP77b6&^<of;O7`sDiOgJ<BbC}~I?4=Yn}8~}ieb-;p*#>NNc#EAmVZy(e?s_-k}z=RwHLl`6;$0P^&j!0bz!!vOz|Tkrm|cBitLxy*+K(^MfZNc@?8Dmabl;BT08zkrb*$=*-rf!h2+9WC$u3f25~ZPCGRydmnN~5-)_n@w>JqDNP1#YxSHC}8ko3y(ufBjI1fS#YhB>U_<{s_w@m1p!-fig0%p+whK~-)^=(P{>AxA1)4pclN6@Q)U$oCd13a@qJA*@vApd|1>mc+ozuikRFO@VB{Q`@GWm`d#(U8&?_7l#qQc16w>4~6K3C}a7t9gJp|G1PuC|5R32B_I!{p$pnjRVyp79f=}3Gg%liI;X%hGBL5=ClSSxCEk5bf9W3ax>m70*La6lrFVOAsrqMF1|YN(%hStcy)ooiAN(g)CO!*JO3ES#zgu*T`U3S3KFKPEwxC{wFTic(x0X^oS30|G(BLsV{VBj#a-yx#mP_d$>PNnO2b6;O9Vs8?uMc&@(^9rxG^lBq`&WXz==&0bRK|m?u(V<SFg}`W5ytwv{s6mVk+~qP2oar)tKAb9m;FZzbW2f^?N*{sd-^HLS{?hevq+7-VdkG=!KXVu8ZV0kv^-;xl=hKREx*2WMgIc4C)W>&WD2U)3uUA4PbL6cjxalxh@H9siGISe&w$~S+tSouXGqm!AAyBTEfr|@Uiyw>p$2>-pD#p1huuajoFl(v>V8Z1%Va%0E&LO!&pf9KVA#R4Z8N#;<x>dbGwezO|(W+8ist3hxcKKBxl7D(vo}=!X2PjVj|lo&ms+@2on+*{0(N7B}I)?g*Q?{SZ+7??1}U;#sy<ug0FaK=wsd<xs0&Bt9lcn<piX7y~sGZM5maY#%l~zaXD)h3D7U@-dT^+U%x}F)=Jpz6BbyBmQ_qS8MD9+3DdTwV~DcE@!FRg^r_P)0&c_$N|hT<M;T5h4!L9h2P-Bow}rt3)c6&I%#i-$G&C1)IRDt;Y-9?6ZA?$8x-8<W@fAA7@k<VM>)>s+F13yNyemWI5iS^PIVw9YfK-VLP=}<&%pvkcSG*V_m(i~>h#K8NwTs-i86Ay-uf<4&DD;AQ@<!bh2in^$_&y_Dsz=4FiCHqx(5F!d8F*R*6#optAD-Wy|EqC4iTE0QO9~7KY0S=C({pP$mi$zNa1AuKv4IJsm?2#4$O#6DRE}A5wDNS(r#Sj*UMKtoUsZ;}++Qki)ji)DRaFeAB<;nU{wvTcVa>NhIWvM;&k`2AXLTarUsha{C!!7+*oYr_Rh9~)UQ-OF=tD$h0F%LCU3dOxNd3XSP!!`Hcf$L@-0TY4b>y<Y&~Vg6ZeW9@jQ=i*TNn@Oin-#{&Kqyk`aO@a)WhjH;|?GI?S|sFXZ8l;>=}~Q+LOi|U*jlNOpR8a2jSQ<4ms-j)P`-`!N^P2(m6IC*I4O&Pt5T6?l9;IF`Io4ZRJ6q`}mMG?p};+Tx?;HjZ!Fp#UeXdR<mVPeq)Y_;l<iQRpat48@b<Q<CtBFnkIy?b!{Z=P<9+F2bzVY*Cu+XChH+8n@*3ojc4#2a;=`nATJhq8=1Q`BB1)coNsTdW55B3Q;&6Y&Ow%<>+xLVH!sjoXN+6k-w$hxqNxMcsnB%k*810pS^;0?LC+XwY{xKxx6}E}ZDwyKAQckRB>>NZ;$J0`RY@XL(l9pA;T^4o>r;{L$h^<p*$1TtP8Lm;49L#vH#hVDqIovL7+i<#srA+=>k7qkIplcv*j~>O>~>h+9$7h46BIO2gKaS{*D1vB7|jzyY3Y~?fCHwUcW?e~fZm6s^eDJ1Js#Oo;KD&ObSc`DD;>a!0OdSk;Tba9KM%_fa02s^)Jzaq#~2SJylcS}C0Haxy%d%`fIWwh-{j`S*CGE68pdr<>R^l$6ug)0rFKzD)q&=Or^h8uiT`3sC9q<^?yiYql}~x*bGa+IQjML|(xDp6L}~nLUQz4*M3^+}KjeyDk~6FPLy1ibh57!RcboYIyV5%Nkm_@A6#wZtRP59t>b4l!PaV`d$DTxv>@H1X>7mQ{-WlDS98SA84L^uw@tz-v9>ZyTKAnbO;7;*T3A*gTr{W)~Dusbv3ft=FQkS6M|1T#=B)(U9)wydL#6EVCCh{a$yq!Wd4>_g`i1bS??QP-?`7iG>MC1vlx8|SiJVoVt;s=Hw%Ird<>YyVc(UYl<DZuxSt1vHg;^{n8lub_>-pqej0|fPTNrxNfS=ZWYYs5T6Hz*H#(Nw-pdO-9HU18{m<d|7|uy&eHGi<Cg(X&r(Q3tf*8A~+V)3J&kM~tbO6@j(6*5OPTQ-ecK*$L7Kda76LQVYhF6O<j%QHcgm(|ZZI+B<~kcRlhkN)U@}Mo@Z)U64pt;#D^m?kkA#lgA=uRx~gv3N{Iwruhpo?XwzU1&^DyFl0Rh6|x8Yjh-)VAzwtPV|k6j;zRJ6X^^nZUn>;onM-EW7hI(qexiY*9*|m6%UCF&%rs@HSlfhhZE)7Y!DiAy$#rF6OUH!o+=%_Gx!DdcYc8R*u-b?#R{>fE=cMUkc)M?bX46OBty=`CD*g6qy(VOeu^=K>)9WXb?6#1gOhXqXifUxSOIlGyndbPOqUnoI5h15irnP$fo;N-4c?1>e(qbZhEORp9xegWLYAWq?R;I+=%ETqpz-ZSJVcn58Y54{US@g}LM+@vP*`YV%EGi*Pl5#aOeEW4xq_J~h7XPnrhYBAc=Y!}5#MhKWM4Tz~i?t#?Y%)?$?;RReTv=iJtrGe<SkoBHxXKFiw^Ci2Rv#L=N_6+@(Wl$>q|tSF4U7WwV6>G|-mheB>Db7WPMZ<5XRLF;H9qRFQTePpvB7Mka~KznMjCJgp=2bVO2Q`%+8Th{2<GtX8EUJye>7<5@}N)8_JHz-LZ@v;Id}}vis`G^XE<g}2KX1t^Vl)ps<!Jc^oEO0&?$+5TJK=vx`j;n18`d8d>oN^^qR%NX*9DSXf~;}R`wD^sW%c0@?w*NT#S{Q4Gi(m?<Mb?9J8+VDKHbhqqLY~iqEz3(Ajc}z(fEuy=>d~k7~+XZR1_5dy0`WhH(+cnijdH2m&Jzx$EIMFp(+oxB|pO@n^z@^2gZsn8$y>{0Kk1+a%P^Gqv<^S0qAXKN1{5>KZt*R|s-LBkIwGQv;wAQ4_*;YnG12i8rc&@qM^#RI||74T-~P<?F<RZ^q2)mA4^r9%M3x;;^af(Zag`&`dovk|as)kWC~poqJlvT``VojfVW%=M_G@h4O4j8R6}d>*1IV0_ivB76{Q#l?ajaY?F2e6o(`;^7Ai<A$RQF5ni%TVV{uLVkMo)VT*V6yu@zERnk_)xJlTcO5d?BKBv>Aj!`2ya02VjMg@BcL`QNJ%Q3K(dw8u#N|y4kf>NGM(~#c|kI%jlQ`KPwOX^BcAnXi~)(|+VWG^nV`@Ss>B$Z(Hs#RmP+N=P(<}<Y;q?<2?>U;9zbMk=-Y0M1?Z^ay|1u4NkEFuk4*3P(uM8w)Lyq^ZcSKK7~XPPgrdMa(wDd9teH1DZ0Mw7}M9|i{fL7~y7GL{TJm*(N7t^T^Ugj_GaxpgY%5j7pnEav8m6tewv$s%cwezcW5O+Z<+s!R5W%}=%(7pcSMib8Yw!_B=JNw@Rp5s+o4>S8L*PH{MXmO7a#Q7XokO5`3yG{{Cv464u+FVDlnxdmM|4}}dnNWd~kGTn(CDOK-eZ%&~ic@K(07b|>0b%S6MNaBv}pYb4ZB#Nc&J=q;odygx_P;~Yf;4Gwkz^k-8sRUz!!wECC6v!QvfjlpWy2u-?3hILIZvs90bis7K6Yq?~`e^Y2BI}D`zc(@gz--J1W!8#=oMusx3eUF<8h#@yr2Z5sf2$UXJw@%^#t-U-zvWM^&quEONv9LhtqFFQAwtp=PZuZWbNV*4fY?GbCVtd?(0Ulk7T;1&Q9dEkV{#ZjDa=NOOzjZesFeIo)XhZAx_r|uNYgZFOnwAHwxQ6~um!QTb&O{*KJ&{&I?xX~d+<1MU_sXa3xk@1e=<H>lBE<vM^kV4v<CAUP2fZY9`jKdWs;)``yv2X<vDc7Gh11ArdSU|E(%Yj;(aBO)pOvUrJi?)ClXNknk9gpE>k&L4&3MuCzH^XIIF8QvHcdV%Jn9E&?*Xr+D}VPZjz)B*GJg%KrZ2A57XlRH(uBf708PuJl~c<^s!(Q_A5eHTLIR0zUd2wrQZ=ug5yo7f>#oxW&Zv;o4$bN?)|(I^}WNkUx*JiS{0X5F0cF~e6b@oqbQD({sc%t1@h-|AOMFCA^~Ber`Z9-i0BJJ;?iz>%H^0}kZYz}N(ytv{Sg|&Is$tzts%1ir>?M2bbiVN^F=por{K{V+BIGE+qtA2l$O6*{HHHE6f@mHw-We8PVFRGi3sm`r5ERO;(q4GKpdg7?c-QAixf-)EAmd$Al0-Gt-Fo_Vm!j7i7{U_DtX=*HaMh`INy6ceKDwT3whZ<{#<z4Q?f2~p)+zeoPHe|g!*}@G|e#?BKgVgee09xTWv+N`8CVdKQ&uSi3AogH_tBSLkf=peDa`^_BDdJ8FnJEMTZApQzYb}Z+hQJsM#rOF@^%?7FMaEafjlPVrz;8{jb+x<Wh<mVk1@-*TD-Exvb0p;{t|>2`jldPi<GljZK1|?{O+h=}kLS>H@u$66bT}8xcygI!Ocz>=@sLcU`3LaTP?v${J^{i+0*gB<09F0r2;w-Kv;80W;NBLTcS?tMoqMa}bt7juhk+muxhdSLwHWX9w2yP{LDxBpMizA||TLCZEm7O$+q1&V`?9UUFISCpBkS3&vygf+#F_Uj<6_<)d*CV557U?e=vZfP14#m%1rOEy^#t<LJ%@_B*(nOhv;$3Dm0%SGhxGG!p`eY>0Ch=X!3d?T@?-NRW3_#yV}TF8Wwz^F+Q_bQ8-zAKBawL*Hw$7Z5RH0&gDer*gUymPVH=x3ehLrE_9ujEE9Zaz>qjS?E`Tt<SZDf^JCJfjCD!bz5eYDW@!^W!6@W+xCq}b}Xn3j*dJVP&;vPysmu-rVBL2c$u=JX-lqsVTkR^m!#1Z_OGAJPjLV*JjAGjp9sxR!oobf+mGJ@_sbXY3;<v=BQl&E0dW@+ZWYn==PNq?LWZB9r)+T%w&K-WTjq>H>Nu0<dkRnb)Ub}S<MbNqNem0|rJ2<0BO%9JQwS++7D|1Z#scff4Lp%u#5k&FNi7b!uc?3088y6DdGMnq-XmLT%`qvJM;a1Su83^n-20B8X|NiH8{NSP_N@wHRNS&}EPyjA^H>bv+UvK;k%<FD>W$TiQ^(tSn#KE4xMiUUr&tv?hEE;kmk0;!rB&3wfs4R)K;7qL)GU<(?y8wrtNDwA=KAc8J(!QM{hvWk%Y&Wd?exwlw+8X>UZ#$u99=c^oK28L;^QL(gbmq_Qd3T;HN@_8w9&KzXhh4nTyjxwU7kGgmihn$x*n{Id@(Ji-eb;8(%Ieid<x<N{Z~5I-e<fS2Jyu?;64MthtuaWiG4*s5d;2Bgy7={J$|IC`(X%Gn*%-s|H|<G9!)0DiS2q-v_l;;(2H7iLK~afvc>kBB8J4KRyAVh^UO-}k;@WsU{h#wwcdE&S+T2W+fp9=)e@=1uxTNxFK4YZwY*1!@cdJjCJdC{YoKoh?=7d=2S%>o*e79_cC%$eHf8i5_)6t@h=d??U!{vj^W^I}K53e3Pt!zMJjm=}`?{;bx_30jSqek50zDQWja03BWsI`(5J3=5Dj?<%n2qbNzE%s$ncXsxs;SuiR+yk;Dw}?0CpPd_+zh~%7Tsm+O6h!Tp82UlrkB?UEuxC2rB^aUlTn%?R$-L1b<{fcO>VwRk2%9lh*fPO75CQg(sGKai#PIS@&y;L?N`PeCk>B&tlG>Rt4B@Bjk|M=Xh&GU0@8d}|0%$<*6WZ)^mfOJb!bnOAHSXnL`Xy6(B-KT14@tAemlS5(e{o`mF(G5Wk$h0y!giFEnO!FyyV8G#~<`g<)qdAT-X{>J4xbPDI0DQ)wdBv4%4cKKeQnIF{!cdpKX-SnxN!8J~77qYv@HvE2|9?p0mJbnt3QB@;UcGV2>+ypG`5JasxljO*N>uAmU-hhSzqW4eB^YrubDf&mS)triWN>nrH0PJOP=A(nd>FqOsuz!9<vG+~Z7tID5?M#w7)(LBEbv1L52MG3!j?T)hq|%Ghf3cAs0|%KF87MfuN`&cmBpIIW%^jd#w9OGY;*Hi-=6t3PX^6`C?<39xY*Fr%9Xi)Fj|a`n=Ro5mp7?{6{gOz(jg0zUX=o5j?-W7k$%tgem(zlWyn>feNw)TNW}k|<Z!WrIQW4C4gFe31vEU;9*zD6#YsXk7KC_tOpipr2xIv)sK80IGp1)5@1MW&TyW0i%;3a^eaO2BgDeg;qa1*4NL`3;Z!Zg^c$(Az(Dyhhp})N|ofedhNMySOB*`gq0w4?d?CyN#Z(GW4RguEnWKfSzZo+S1f4i2HHB`9vq_3G_9P2Kl)z`qwg?v#}+9WL@rdyW5ulzaIo|t{D{RTI*XfB*+ynQHZNC6QhiP=J>W)=n^UZlN4wN|S%%1^i5F=ymG@}|u&*V-NKLO-7Id9fE^8(f`N~-mnw5K{lkXNpkGuhemf!y@IvfpA9S}k9!CJZ+WC*3gv=EEvUsn_->t9g>uxgNU_Wx09MxtzyTPQ`&!x6QQ3ug9gbGdF#k_wNpexmPVYY9?jrR)d;Sm^r#TLu=sB&)_~#t9-UP(vlQ)VJ~7Q~7jOZQG~yBaRRz`sheBH5sXV<!}m>@2|I^>fJ-Gpz|4|aLM$E&zhA?_B<Xid~e>ck|GFkbUjt%#~HOszKsmXN7#02^16XV%M}>P&YW1R0f~THm-SXPEgJ8kg06Q|*Z?(Czn#V2@<^iQrqG6;i0lE{MFt^Yh(imPtnv+2O7s>FP_7!0)W9)DvsSJ)Sv`L)sAym>p60+w+B!|{M#$SOP;R9Mds>Zir#-%$9{7w)&?@72Jyq2h6+Dg%Q6YBR29t3L@^%wt=NY(crRt{f(-G0xFs`QS2Zu}Cc((w~UJ|n7OTMD6Q^^DcpQXYAhgSC3WnPvif%~1~;As^?oI5R72xc42*%9?brlu;I@dNmglVL38)kP3^0Y&_6Owv48uEJ&G<#2sw7Q_jdne@%1aBvwhICB)=8Bwhn4hb+owHk5!+X-|~ZOM&mRewxknS>&~fUS`qh@?_|f+)Yrpgo^UzT>JVy)Bbvlg4QZ%0Lpm?*}6<t@jN1mr%x*9kd7dhau4532@1EjVpjpKE#v_^_HyGZ&OI4U-Db(vAaR$0t;=X|5ygPS^+=&!8rPw9{AxPYbb73jhBx)o|tqCzI|zORN4p#V*I@aFlFCkKRqk2!+Fy_kwApm+d)W<h*X;K`HAs}`Mfd~<O*3y+?!`R_u?=_>3DCr#(#C+15sO;AcKlWB4QK~2NA$JfTdaw7}Y=Z)_9vz8)hgYH99L~vldu<V2sZMOxC!14NrnAcHw+si)G<DRhMsi$L0ETL`NUl^TH#*c4Ml-U2FFPNfS1TR3Mu8<R&Od1wq0Sb%F+1&g>*6|DJZ7Hu<WjNKHoz$=PU7L|Jq}fL+zHeQ8Jzm=w69)SVbrl&=MgJ3-@_H~~=v6Z}fg`v|s<`WoGUXEuU}$8FST?m?$w`luN(oW4hhtCZB#2bEAR(F2*}DtYN8O4pPTZD-iqyKkF}{+p8+7*wYfQhFPJE}>mJNce_aNz=N&NP?#md2k<_r$M@QI`x3u#gQhzXR3|KSYIc-cDIRR{_VO#+Smb_b$5kO=oap}_a=PoZUelMX;i$bnP}B&D6@k$ACxN*XpJao<2=M9?`3Fu0MgkQ(dVp|-HI(BGn8_pM2+u${6h!p4~5B%7rIC}OT?u4xM~BzrvqK&NLG3f{8X4yyYjIeV}X82P-(`J5<C+tRgzWKrtxtkCFg4mD3Eu1?-e&P?7}3GF_4tPH7H-bz)2CR3Q58j-VG@)*lpQ6?>9&4WKRGe)5nI1T@OQp`-52yfG3uUkwi*|@JGWo**x^hOr@a4qkW&b9G*Hw@;*^sw#^3kv6ODJ|0m7#W@T0i_xrJb00vz^;RL$IO?l7g)dCyuop_gu54^ujJVE1pl?zYNWK<kdE=(rrug+Bgv8;NQ-76v91ibFBQ4X9VJRhcpqdKsK+Y!my13tG(pn~_P-CV{HHoMi=Pj72+>`$2Zzea-47Mv*oqwj?tLLP(!&CiyT`aVXl9n-I%j-)^yaLRgLNLt@S&xln9sLu0V`$Dzm^8}Ou&Q07afAk6tCk;>T#O$Rp#!y4K3DQ956`*)0<by%P7mcn}a+mhQCUUcHr6chIZX~&9P3c{1fcC&ltT@CUGZC9a1p)Li7C`{r!>zHY&6xj4>mRrPPM~vh_i&N1ZoQ4wO^qt;Qv~!V2u#`%1H!^+>{nm79go$-?rCLC3;Rt&!1`epvl!Sa@mdOu=T$Sz4DS0(faKy3?+=1xia;Kn;@~mPRUX*#c<h;skdrArUcM!^<?}w5piVRF?{!GASTBR}qe5(D%UnDOcgwXZQwQJFl>h)VzfDPF2k)S$fEPCgYt_^2T~M_q@O2i#%e<bugsU>Pm997#Lt|ucq3UYYRBaP2)R5!h=!xRD$$>!VKa1Z2m_}XCCY;Ni=TbpaQkrhA;1K79%w10+w_?LU_X_>7C*G&Ikq)|qv&s(8>`gLyqNWyB+9hfdlr@;ZwfG?(d^$uEL_yMbVcw@Z6kAGDt)0(F<Fs}NIKH#cjROjX77CB<nnYuLI)(&5ftUYw6EC9h;ZE655`GwT)q96BdYUCv2PMrc9M?cwqibv~SrHW)J$ELg#8x5Kzc1t_aRp!648`ofDrClFyF5rFY;;%?;Y?I_CE=KlMxYqqb1ruzLR62Ki5{U%2>7|cY0<06*5!i%P6167kw)JvNp=kd%eFKNjiS3vSh8vL)Bs4b+*OUSj;c#eA|61yfgLHYP?H3JcM?vKCVaeWPG@)Nk;g_Kj~E*lWiSn->WQLQlV<1kFqTme3l#YaOy6QNTe-Uu8S#A~3Vg-fZKN-DErM{%g8)3)`HvGxFm*hGy>XhJ1-l~vft;G^q-I1}C7U~et*e>O$4oz@D}uFYhNec}=Lqb=p<;`>8;kdod(|7n?bbmC-OO$w&?N&6kOGZ91Voa=w}>w;s*^8$Gl$$yI?ig?h{7Rk^Fu9Q`<IAxo~EIiQL1DjyRg=kZ=2YJ5QbGbQyBC+VH<wlP!!2vr=S`HOb!ubQAy37v5Aym4mzBwB=7?~e)q$oWG4BQUAj0W%QNcoWkYC|Wp?Cp#AnEp^xLresuXr+-Ug3QMhCw)ZNm?76X!O7mt+X=YZ8L!vvpqX?r8eIJt4h_!=B#oj9)K~aKiWsxnadZpBSdkKpG+5(};AA!`Qd=3lDI;7bV^d(j~a4lCb1&gP=>R0n_UoJbG!EC+v!d)>PHvENUZRS3BRy>V9G2hx`(jyj+NuT=s#n%rl!xyi1KUHYdICwSBIjcI^vzVLmcX+Nn4HRKA1Ls;?mfFf7hikcR-~Dk#8Lb`^jy%?xZX*YI(Gt*<PH{c!qTc&zj6`2eN_m|?V97LU`vi#x|9)pmLVWa@N@E4P}MT%TRdHtKq+|3YVRE_~vnS=FVYBUR)VhD~VzBFFUOz|>$Q`MJr9!w;VoXK`YlW22*=!B(I>9<CXRw}Yf@1Y&dM$R|9(!4Q)_5rEIaH61{kSLDX$y54l786(1Dq6>VBt=~PxI(@kvOOT|>!;u__6o4B`-Dx6YU0)R4&itVGD=!iCNtoTh3Q~Bo>VwO<tEHc;F?2EZDAk}2AxdO?a|XgMW9%zas6=}|LKRr!c^lQ#;9C3`?beltuq$`8(^;@K^A?xd$x#U}jiBTv79t|LgsXc}vFGgoRhX|EgrJR6aB(A?8nz3aOB^&4^~!pWF_T481G^Av6!&k-+3mx!I?}7{hUdyEl%#NwMcue376@5#>y#e#*EKv|_3<%qep%D&1Q{_P)4-ivk#juf*2ku5J9wbOqn~%~6g-m4c%o~;6%1j^dC#5z+_Y<F?p4kYFmW-lsl{a0rN~+L5l>0HjFfU>6)+>o>b&bgWg*(4|3tv5>4{|rMXCoAsh;wVOXV2BE*et94d8t0S_9y`2Cd8Ov_c0I)GALtpsLGuPYat)Xt&FtJ*q}wdvYP0?Zj>qv-owyzNT6>*ryFNdq`%juqbaudvTiacVrzL=T9i<Rak_$EUnHV6<^UfzxGpSD*;)~_<9Ha>r4(s1A^Ek#Qy*&jjMd5Qd1k~IO?_p7>kW#aNhIW@DIwHRb|JskB0^sj%_SSwK1E5;XNP!>PjV*d5}7EaXCRjtasI@jfDbIueurGqVWjGP}dkhD||76kga=M8!hG2?-xu47}C432Sk1{K&Uq(@Z_17{@LwJT|pibGF<DGl)cF-+ej<xDfo<SP+m;8#t$B+J3wvYAsq9^t{Y&8zj3nZ<yozX%~Ge2!_;>?wvCS6c?=Pm0^?`T>Vk6wwtJGNuK;k=78EBn6H?I@d|c@hZ?%uYdRYR`GNZNSxsYlLpj&Zh<E09X-=r6rsuKo^O9j9IXaA+Ni;bQRNrv)OF03>oB&b6|^zpPWo+z!{Le$M2GM2Gi@=11kI#$*+%EA0@2m}2^8nSuHqr+Mb*%U(-K{~>bK}aLw(ZwYQC>FSAu%XVRGXSIa==`*xHe$3$E`QWo$N%z~V0%ztCZww8Wr8?}YiFB#7<2WHI_}{D>7=bh0a^;gjsaF|H~7x7m`SI>riuPiL}(jayL}B|n%-{CJZh<9Zo`(z1zIXXxTFMizV!QG&^(d2t6n~fLjQd>`yUB=VOR~Z$6^YZdwn(}5{0bn7A&$pjM@j6F{e;;F(y>vv%z6OPy|2&{`O~f_L8%&0(+Q!&uQxON^A9aWY4XIzK{#$sSi+Y=H%5%?$A-#9m=<T_t*1J0K3Nsuvmc}%k!4~HYxq5S{@bv(X&h^<RNeSKS8Vo<}MS16Gvt$VHx|8|3%6~_Slbot;5$)@E%3ihw)7hRb9Zlw1QoiN$=JfD780=c+H`abO2O65a4-vOn3nN31D!gi<NL1upmKWB9ZH=ywE&PCK}j?%4uK|IK?(D3me%Gtb>rmIYAjBKXKAFvmmM>RfP-3=H6JVy<8``p#1=2?x8G%3{xsAn1aY|=ZlEHef06MAUpRApdvBrG3>ky^3Y@axwvxLZJB$Wdcc8BIWG5lA!qiC8GnoKgXjsUwW-ngY)A@<#^-+o#gDZGMQ*H|e|uH^f>A}dLH5;}hv12M?rI^Hr{=r6F6@IxvK`M6-Tmf>C1j1+FCzt6deF}@c5@_9NgRn)9H;W=C)qOtNgMeMtOW;hRFDr1lVYNALF4DAUr7ox$9FhE1bSZlfZjl5I5%fbRP~faJ+moM5oSTvAkw`<WerjM>be9dXO>byjg^M<eWTPQqv1U-Gm->mz1CELbaN^Oi~Sc7U*s}O<^r;8=KB9)*9nn~>WxT$*QZG`(1)63<-lbl+7;mE?HUkEGIXQL1m&dZ=np^-It&95{Wopn*fF!_Uh+jxFkiCBw4?vI*<ohiorN=GfxAMk0I;YLCN$i@#CJ_ja8JJ#|D%r1c8Cx1N;zW6smmgl33S8>)PvRkWxG_#@~sC=jb_%R)~mvny-(&=5^zVJu7%M1AsEXg)4?Dyf<vL>AV`Y5xuRwiZ5Kesb^CBZ+;3|}x@$kzy=9P^m`Uy=T)R6VuZ*T)9JRp^yEKIbjS*}a%BwtBr>kGkg{Szh!wqwEdOjfg0+3-vgIIBxVGXU2h3WHLmaes*v0DN`6g*(^f7<vHElL1>8LrXTUA!od|6YYiD*;3+)iO1-3#am~W1<{?O~WKEc0H7rzuZNU1p+Yl5Yb8VcVv^1ocALC`zXnc(dT7G=sU3UjBzezut~N|FpRfT6IT%;hQ%$a00YeUN1949MHG<y3JO9N&TF05$;b^wkfSNnPexQQh}2fCs8Xwej1N=W=K4LN$?MMhh$Xqb1+gH(4&?dcw9U*5SopC?U6L`<(KG0oFCTBbv)UJ6X7ekM9vN4%s|8i?E2p7Re+3$&xG(fXIJMmR)yyC>ap*{##tfWjO;4RCseV-Nv%OyL^{ChL-bwWd14p}2E1>x2lEM<V$B7V02jPUBm!VjFFC1*}jB6iaT3Y*<mcWQBDeAHG4JXmup?u69F7Y?vy>aV3ia2>v4Lqt{Pz$Y2S8SpzHlcSKm7coj|BQwPm2z}dzT;rd0^cZYDuNK)O+Ilf&y#4&xtnYaE-he1PM-}^xU+8AJ3GcKw^wvVF8h`SsdLI&!7BiaL(GvxcYDZrr#UcZfa~qh&wMmi>XuT>2O6-D0;J{I1j9!*<D_vKqO*n0QnE`l4zNHGLG=!@%)4F)4AC5_@3PO`B$V=_c^dtx8#CFn4}0x+jnK#FA+})xJrn7d7XT!xHa~O19t){J{QWOo{=GZaQ6@f%PF;Xy!yPvaf*FD)nSRC)Yzo66MAWR+g|SwiWFDyFl(9^)qHypWf>QX}`I${B*TKQsk`(;~07WOWE;B&)$>6-k>|`odKUe1P{(yJ@&*>umUOyqEJ%D&x^Upj+TOMgp%i3lBJt<2V{f>NS9X`WsSfURZ>`p9{fX>8qakjcu>=E(D(Nx|aWL|7=21NaT<dbW8>U9=n%^JeM1a#3@{(TY_zo9MZZ2FP~qByffcFO3JKn2%ju5zY}?WCiO0qcqf*WsU|>)}XQ4ijmHiDJF1$=E=j7MjY*8wn^~Q%IAAR1hs+S*e`bMNmsms7f5LATidQ;j&uM0TuqgI~be63E<QvA}bv&fEY~Z4M5&lK!8gl2Cga|IcY36yM=o6F^Hd`BPy?rZVj1_go&NY*@JMu2CisHn&JbnH=R_CgQ)TWx2n=Mg;&MXBS`}!&=<O{<E5VIIfh9BMk*?1WgTUm1DZw`%`90J<s0xP(Wy`_CzkQw6{^A+|Hld8wcx-P!r;7hAco$eOkMu~?u~m!bHf$y8u*a$RGfTG7ttwbXODKbKJ>6?BX9-kp%0$|)aiyPFQFw%Qq0;5Q7}L!^sv>Nhazb~qC6|<SY58fDEc1Z_3#r`k%{1qu-E9t$JfvI$+(nI11ZdcU%v<tv+B0io7U!0+Zj^O_)c`tZ%tXM$Qz!)H-irhUSf?9IplXmB(ayt1q1Nws3ZlEK)zJaC!Z?i!;9eUkj(mFAAyNb=|A&eMEH-5HdLHa0f<ksRp!e}TZr~Y4tTdT4&?-SD4IXn&K!;gKQ=A9Vv?S3#M=(tPMbNe+!jFm<T6=$z_~goLFEr8elJ>ee~6Gglvo&H5K`+F3POz^Z#hJE*zyi*@f8UvE9~6~h;CL28UP+m4oUSI-}8xbQ>OyyaTW3;%P<A!ftZo8ZIW2v_TyQ4g;N8lGe{f+l<(n6_9_OiicQEhgVyn01Ky9k$0tChqx<odL6k+kOFh7;rJ+s@egKmkQj3sL$VmR5mILvjGT7{KvG4Tl>Q#*<VHX52lJSgQ5_{xyl--+6l&@w|k>$6!COq={jkDN8H}E8xnr;=01a+)AhNO6t7Ys}*=;x9NFXVX=o)BSj$?p`h$V;-V0&N}YPjkD8bX(Xz&!FkCprW~aa)ff&3YkR^(q~%lThbVrbqU4gZpvjPDH&SL5VWC&&#)Yq(G~RPWc-ylT}u}U3qc=YD&d|3Njt@TBi@A4r*$II8|ncbO*#O;Io<9+lqZc8)TPT^;OQzL0r?;%CpkCH5gw$`)hSQDA4FQ>Ypeu#&ch?%xVK(N3r-9D3u{`C2A|gtgi!RiOzcl{-X5=jD#>aT$qu?L9yY8t8^$AdWy<{a(*``^l-#!jm}Dkh+kAR&0aD>U;J@j{f92Xlp`+&ic+;2A$AkM$-h@$NILUCnUNq=T=HiLf9ytmlGGi`#Z6~1w=Gfym68$}xvm|h&;2!puAZK}+-@Sx=tI7=l{mDQsEStn%_DP=}i99e9WW!4XUI05p<+bx)wI=CMC>%M<Jxu~R%u#y$FC$1jNlm;u!b8mtXQ94Pgme;i!A${XOVXu|m6n?`Vj<+C)T#~j&R#yvqsTR8yoCDbedm;#9{*p6B%BNYN>7Z^M7mMApC~&xkfxy9CFI*A2+$b2H2qBxqpa`bn%NPrzRu#?+M1~U)_vtTN&7sp^Vtm!7>YUV-ZznF)qT?*&k89H8t2V>i(fWT)5f#J5wzse0eJ&`7V&nZxj6s}BO#H0-5g2CWc58VWJh>!+612F{==&c0~W;jx1|te<5EsCI+ogok>7vk@xg<?9TcQ<na#8tK-@P7wW{qc^+eQtoEe_jswioosG+U2AP6Pz6f?OMY)r9p*tB-~eCC?i7Kq*|TbB%Sx4!+c5XY6@`wV`HW6fh04%Hsl;@Nr|u$iNYN;2-GzC^F%1f<2zS=$Q9FD=S1hNZ{{NjLm(XaSwi61F#G0nI7b0vUDaz`2K7uU|&AuS@@#VN@6IYC`cvd`ogbsQ5Oj6jO_ATWw1Td<O{R>n3+()z%=0&pYwS&~#=PNiT4nbF}fn-l%DkNoUVnxIZljh~Q_JxwAxB9A<+X(~6~35wcSJ4hR(cdaQG84jR4_fT!a&m#F_a%_W&NU1`GbR21qED3J<!hLx34aM0#d5L6^f!t?-CfRSva{egS;(i)bRMwk_Z4LU!Vx_3OLHA}U!HO_NN-H`)o`(jbUP6kB5+dT1ygVVDD3vAnp#RYe^^C-&<^&3}c*FqX{kfyh_C5Ig&WcNQdnW7p67GtC*Rrg@RhLpwSuO=aKbhJ@0Qf>&DK2{jr>lfj63}Wtp5^sYs^$A1=g`s`?Se!1h$*3|@Hj}=<<oS>!F>#;uF9_Y4l~}G}#5yvNNC<JW5imsZ?*d5zcK{8PU%d3q8HdGH5fn6YBdUF5_S6^3juR6iUb7a9UP41NF?_C|ixk(#y+A_9R26{_Gq$V~u_NZwiJ>U@t`!AtmTHp^nQ^SaJ&jy^-~kov7Zntu1mmI~W_WkB@-gZz_Ook?fFQj3-=T`cz`7T2^PKWnuR3{)Gzi#*j!X3KjvXdSkiN-WNg0m4Kc_$-a4`ZU0X7thd)%|gVNok_?3bih+bQC9<MxJEww3P^!1q$uUW)>1eL7YNV_A1wt{8_iYs&~YU8~MFSU?5$wte!Yd!i!<c|zsPP=HmcJ8)1vh(F{H%|7TN(#RePG!;XRhyg(O{Hb)Gm8@JOs>B(P%B!xKHytq7$jxwEp}P-GdK3+3*t>ho3n788vILz-{6yik>S+KX)V%O1NAmC&B+C;lRzN2<_koULM!-%J)BP14_KgkoS;*=m1eI~%k3z;LZIi6t@d^<3nsSqb0Ox#OWusR913Esz_&CV;9&d($+|g9~fT)a;#B>M8cFbUKL&_u#b5iKvda+1i@p!uIC7`<$P^NduK?E)s&@N!u3dfkhw0#A{WNeF-I&Bc&oGurO>|ZBR#0UTeq&0wk_0mz^k9p(yl@>k}MW)MiI2}%O;W)7kVD0uQTK&ex86j&c1VJ&%4m$ugccxbva;@5DRN%7WbAza$HKq<R&7T$X5~fpoxMP-u7y}m$*tT+wbqRrly+*A?73mMIUdLk+Io5o?o*b;QN>rCX2tYuH)eaOx*V6Cexq=hdn(X<`<<)@f!my&!cy$aGDJ1`eF8kbe-b5C^O~-S~P}R7dl*LHviMB0^2f$Hb7mMVmN{iD|6YxFD=OLh;2!Dgncs=JewK(3Z<R_=80vaF4N(mUI$KF3+Q)RNUDLDFd`(tktu5IEc(NvN<gLEFF%y=1U4D~ei*TwrmI?};HA+NL6ODF5hy&%MA?P<WcD?})c45~me@IV<LS4~1QPVBkT&PWrmw<rd7EoFxnYLzGf`x61r)Pjx5p+x;K_GZ+jJ^-hX2*&s*j~A~jvRW<MJ#aRSQML|#(BLhz%eO$Go}QsjgH9k^?;=Ox=)cOF1f~HzT#!JuCQYFP9LfvJ@SZ)GMk_r6XC9w#jSf!9+(?!MZs`5;%@DBvh#;O?2X!FC+9Iap9tDu41hOYKihKxR5&-!EZ_s3${)!7XoO8|1mQv};JycG+iP=1$_%i7_MvNY8RQWlHet~l*>4^;0h+oO3F~(*QCX@qvY5$jIu2|w{2(SCbqd8DvIt~cr_P=H2lfcM8Hs<>w#<G2m<9Ta_eH|(Cj=g2)&0XKIzUXULCAm{U#?<x5RE_Dhly$b~__-l(85P!5_>GkRos127@pfH#?BP3SR-bt+?nLV@XJlSP&f$X*LUK@0Eh=GVhOzH!(VM51(_ltZivQ{Bdn9^DPGKMCGxz>^FXLo(3Jl`}!(4`^+msfnVh#eGX2LOWr2f%Em>O1v{%tYha$#M*VmaeY*6EMnlJL)!EaWlIs||QT52xl(Tyuu=ZL<0G=2QmPK36ZS>z(90pG^ve%10*qODjKnq;&~@4Q5U0mT3?9_;fZ$*n`Xw4_Vh|@%R#eSOh<qQV@4rF5Fh}Bxwde_-Zl26_Di#QqhbpdW0|x!E{kU!p5{A02UnPXnm?I7<m+l5f>_d0-QRdk(}qr5Gt|r;gNu=J<2+N*wC#woe|4X{H*+<O@p`jglysP_ya<szvxi(EcW8fi<4{jOPByVIfSrm*}m#V_K-e8u~L7gXqw0Dcu-pvl&LrWb;;8?J|G|Q1B>PooP&WWT~B4bV-FnAvHPj{dvrz~;R*{>)^+|7XL9mj^P%M+w2yF*LWvwBOPDT(YPb_oEpf6SG%c*_H85IwCR_<!Q0ju+F|<XaN5vl6I|;JCO<E2u9j8{l%UvY0!E_&C$Lfd=_Dnsnv%{HiSRw8~KZIs7SDO18Vl$_rR79Rua@e@|dT=o+uY|&lz2HzvySir1vQ5f^=!Uew`&wBzU3((6!hui>#AG#>pp63bPDSW6Lp6;zkL*kU*r3_$8dF_{3(=-#t4Zs^n}5Wn6}8>$wSc_Z3hFmKa~>o&bvHs)2~ceK#e)mb7h5e~lOa%iBlo6&rvY$CLzT{k42$jEdJ2}Se;3Egh1+<tyMV*vw{t%2?iGSHEPYk^{BOGeMajubQzQlo_k7P{wsnr5OkZ9O3Rt-dvnpV}=Au<4N%2%IMw?U5*Y*ZK0;)L22F3uh_s&k$8CW%wh6I&C1W<o*iL`IlNO>!f_K6?1FEY~<SKxi4xBi$=W18}1E0ZYkU@52+!a;Q~1(FK>vG4?Ii1#&R$I){o5*>1pD$=$q8HynFSuq%B1_eNV#e2EYF?JwDW=3LKnH8ihwc6f|%SAS%Q0hnH2q%@OgmvZE*@(H*wPsoqT?w4l2m1PJCEp-C6RGX8$OTa-S&vmp&#;Qb>h6T=!78g0rWoegp<^u_uyx@fNqW29O$tv%=nVu{8x2nBhwO>+{qh4+#!e8(o5WW}kVXAbEMj)4pybB?PeYnvBQQXkms#ToZ41-=%oBTTHZv%d8J)-ez!8pyey6IMlUfc!x=b|n2C6<wJaqAMG+A3ws){i<69~*l6wmNP2%ZHnt|q}bRMfu5iEEfPG>c@F%8YrWNKKL~X<G=Y=_(+@L4uBstzhTV_~!e_#3y|~N;oVbQ#Xt3hPSzUT+kNfVdu^?qH@lMJD>mKKY&zy4U`=`X=6By`e&&clE)1?=C!gsl@(qHaL3Fl>WbdkDy9n<DP3>c)#@fPGkL#2H_r4LuymmyZRkaws#%0hj_zo}<IQFVd*UcK*Cvc5bY!ay(;Jd_e;OA34|Z}Sv#FEixgoqvlpkmvn9fJFOt-Az>fe>oaPO3bZBR+F{O}Uar@!RCamtoi@LG&A*K7%h>X?*$PnJsHB=0Y3Sl$uM3h%=qU?3ISFo?X}1W@daMW^MF(wl~cbo}-d6WO7%OVQQ^hz84LWG#hXs#CGZ+E+CK2nSag8<}|^IXM9qy<c>;X}FLD7}1w)10o64T`D_*2maWEO|Cg)mJHdR@isKH$q^9;rwV|C7{aBGl`7Az>E9|zdqWCP#0y#IQ*05aB5Z#9?PjM$U?!nrt-2H?^DLBRL4(rZsE&K~4Yfw||EOMt6~W&ZYeA~&KZQ`Q7~JS({xLozaallzc&=k&S6^PRO8$Iw0cHN3SiuLdahyz$-vUH{OwhkUFeDL*jDe^Xu*gCDV1a430yyGz6?`8CEevIYJX^8@_G9w$=Ox<L$Yz3|#S6)Q^mDkVdQQ9SCkusVQjiGn{Q0WuX^7U2iXi+c^oJFhXKz-gNkI@d)BCNlo6E2dcuX)LjzK^cQ?N|Lz)`*WNb3oF;7`bzkgvIZBnN~tL@N?+Ven$SoCJD&93*3P@kxoK&q1|`nA=tyQ=72KQ-U+mmy-vaq#$)G^e6+oe6t6A{g=1DvQ)jSXU09!`rkPK{o}i&H8(rBwR&6JlgMxlOWQv427VvFti@Ey3%)%t&#vo|5Ej(a^whI;rUvt^j2~XNUc3a8rx8||yC;a3!w=Ry(oU@9)XUf_!lly)RSk!|(Jp7)_6NoUIF0}U#E@nZkV9(6j$7ZuVa1O&);KSwm+0OR1=iaX2BIOaMv@mQkk_+c`ymE=m<Sd(;H1$K-XYOXUO+krUDpvra^X18c(*euM5E843Y?jZwv^-&jXTgp2>XsTgC%K6V;9;R?G4J?S#v2VhquV<DFRN6DIsEhS5=OPBdK=e2}3R>v5H&5SZ_H}N*B9$0pB(3Px)vph^20m?Is=HPHFB=vn19c{-;2i(y-2EU33=!$W@c8vu>CV4M?${1qLtDtNYgBf$0qV?8!YuoF|Bqz0FkF-`{yod*RcK@F7J_FiFHPWCNzWRCy-a-a_IJJwrI)F?@4J{ytyeyO;y=kV2jM+}^Um!vz||^AP|EZVT9CKIQKKu{hMx95Obc;C-qGvN#fxmdA9Y)D-;y-X2U&PTha}{@2C*|Evb#wu19MxHy}{j5MWS!Tn2SCl)LA;^x31UdK$lr6_<?!4i*f?}i!T&-qPw7VAVhDmqhll-CDZ(nEn`b9(vW<7W+E#ZB#QOtmBiLz`x$9bzh%6SBW|Q^FIUrW5g{ai~|0iZzt94P-)+_sg0u)D0gEW8=hHIj)}GwgeNTmgOTMH$uqNLRkV(GmA48&vb@}9|rtX-n6aWq!lw-i}@pFEozETovO}u?c7iipie|4?8=)lH6wi?%~~|Dwn+rmR!&nzj~WHqz*=hrD$WF7JJTXd?GS1}{<-8Wa%4^@M!uo7Qe&r0V~MIs7Wz_~V5dgOeo!cU^0f!AuV}8s<VIox-0mj04!I<ZZS_LDM?ONF3DB|&LZ|i)>>}nclX$9-gGZo+Cdh5urldW{-nm89?`($w5(%<A<S;hQX;LqTfgnnpN+J&OrpC!RG=yb)U@LPP1VY%{<Un1Qr~i^KT21^B1#nu!a=j?!tT}O?4nxvn+sPdA<)DIv<<Jfp=w?3caj}98u{K%SNKSg!m`;8iu?7#qA`=%GXeQ%gYDy*bzJ1fiDz&NVhFr|RGSY8z<xFbs>E>boOAyo!)Jm$>V=h@A-@ghP7NAcS1Y`79B3QI=akyJ-qda3l^Am9Hc=-vP$3TL6Luu}Z>imgBesF~IsENXk-5sRf;XZdK)G}of=aI>z5Sqe@xP9qZ?LvC^;cYIptjYO167~H|;O8;t)^QeW)xl{yzOimh4LsuhxNZncQ1hk7$+!g#`A#f7HAq>tX&M*vg$%X;JO@h$*qM7GGp&QeYU8F?I}7_pMfX8zCQ~#Qqs-brC&dPJd&GPiLrt)^37@@U@RjO%Y>{ni0oJlI9zekZN7=Hi2%uSuq28)B@Hrt8O|eubgVI&4CW~$*w#wL+R9t2kVRcq-h)TTLC7P_OlW6Bb^;1i5B4xI}7Ph<2)CBj$xdg^+f#^%(S;rXf_zy~lTB-(oKpJ{QJuZf8cU!<4)c$?SJr%)SX2T9_HkUmViLy->#iNUt#Btv2GoA86HqUDn%n#;aQhKeSNIla?Ek~8rnmDY<w-U-%tWDc3@qWf?z5Xz;p4bL8aiYm#yQ~Z>Ij&lc%sPZ>!Tc1f_do;GzXC1Dmuvv3Y!{yly(pV3ed!I(V6{-rDz7p-sS~322eH6M)^IBeF|r^Q#PN~D{wEnKoC^7|N2|N<MEym;nSR5+MJWFjpThfyfxUzU-Z4M3zEVU!-t?%~cj8hf(qnKX?zp^W0O3lV6~kmFuJzFY6_b;Ez#+oj29S}0W1jr7_R~MFzhU6v@?eKn8!hB$8UB95#N3xRnGVgOLK42Jk*TW|2@9WGJ3VcXOL9uix|1%Z>@sGMgK!O-_Wz2uErqnrg^r_@c9;4J%#vkzD5d~BP+N@&wt^xTBm~lvbOSoL@F`K^+>qscT7mT;boXAo#o*6__qL_UPoXtC=nPHbj<5H|01i<gXUADX86OQH@*a-xQrYo4!jx&C9QKI`WlI+`;2po?v}*SWv|x^7I&`n;1@#{vHlBArRmQdCdnP!1Saz2LP=2&;FH>f6cdaL#VW=U!7$X(K(d&<^7MHF-BxBUfd9|#=QUJZIg_Ftz_$tkyuYu)7CSCJu^1?JH=upS@VEB$NZ<wUVU#o%y%_l<iL6`9+Y>6U|Qm|7>51SEl{O?FwJYC<?=wz1eps3jq>eedo2zc>7Sg2AKF)G%GKWa0vtScVoN{GSuS#}nrfItQhsl;ScEEmAw@p?^|crVRsu7=o&1dj|#bWa9N*N`n<UtAda=iPaVn19~3V}=uSVw3oe$WBM(I;^RjTdleYvg>5B%0Ls0So=gY)9OgQu3iY%?N?s{(zJ0;9Mrv7GvOnzy!)C4{Y#=Cx+RTS7?n<Q4QnOP_Vuai(bMIqP)}K9?Miy44oUTJg((OmGJM29C!vj8mhuaYOj@a<=IjaV%4~H6mU%Apz=KCf3>9(e(w<-%bVE*gS2d<qrnxa|$<^j3@%%pbilN~Q$N>9b9d-&YAA!x=p*<W%#gtY=_WqFT#pD6~A8E6E9xay<W3mlSPyaUrbwc#mot9S=$oOiURnOuXp&gr1{E7rDyyQG2mYzhPipLVNCko(#Ce66{%5iZqB6nc8=SHL2`pLKv3L=gB1HZZTXAj7rf-jnr$aKOK>Sjel;dEWlbT6?&pz?fZk|cP&1x5kcQVG(8ghRXl7E%5;3T1f5+{UTO;0l3na%6Y{ad64wn4OwIK438Bh|-g6pxg(I@#e@Ryxs5~b{hu-AlF;k%w%zh^|&hJQIMRSN#!<dZZxWphEu*|*D|)+yctBM95dKWH)7R~%wNG^?`;Jj>S%7)L$$*r;awa#@wgpIB+~Kn67a%Bps3cIZC72!L1OPfNuw36LVV1*V8EJX+7mrxp7ro^l$F9m_0W#OKO6Q#ffYeuVfKluA3D2dN<WL|uxhCVg6m0}2tD36#m`Q4f*QMf(C}0~r8UkzD&?j1OOLNHbx$JIs2a9&!jGbZs8NYM5}J|f4)uc)?@AkqeXAWe9wt_NSl&Y1xkGk##dlq3bh$wcurRChF=a{N+dN#Mu)_M%Rfv>RXuPiZ9a3)akbQZb4HOWZXmj=0ZVp60)re07YguPxF$s{#ynStL`UIOx3!qSb*;0f>Z9zlRvvA(gqF_&gVp+IF(5DuTix{>o>zCz(7>4J}d~uF04M{HFS$|1XYvXm4j0D5}oLkrhqMsx_d?>B$gi&P&`vnPNv3m0D+5t6w94SA*=v$y&It6zUp(sS%1Zfmx3R#<H?p!U<kfDlPwuz|Iq|&NzKdUIGtdTy^6eUXr-@}re8na~@2c?6NSjn_FcBILgvF{}uAm*I#kgN!%uWytGwz&TJ2p5~3CT^Ajhb)0sC`u&xtAg3mb#H{DFkixX?cB_Gj+UAZ<!oG~->Hq&+`tWHD4@yG$PPRY)Jobe7e)27C;Gr77TE@a9^oLEA{nd%7Ez@y@f_uRBVmD-$3xVc!wt0FbEyS`p_4pW4b#x~Lkez|R)4z~h|wVkRx)CcDzIZhUmXF<HO}2*0xuh>60kdy$SJSj-N7cDBl680;q(GzcO)a)m|*6O;l;s7ugBtsEHsViZ-KGs)&ZH!gH@3T4QG87eSyF}RTQ;L+irJF3>js2=Ou;DBfgYyO?|cE?+=g5puu0CJg&6{7kt6HHIKRhtWt|${Wi#%CyarKGJDsyx*$`1N)8olhQ$+>V}M6NH2y7N1E3W0M8(sv3ylFjwZ%VIcS<It^nEhM*+-rr{+5q=NQ+V7)22<QxSInJ8PbLpvv5VQYXN=>ClFdY7?8jV1^k)}reMWcbJ$B7_Iv^kkevv^ihLkvFhlrdyP7U8DP(qR4%iXZK|Nvggr+|bkFt(oBa>)XRU&ssn@VDlPFnO)#*4oVAo0IQVoSs4S;R-S$`h#F#CV=#(&)Cs#+To!5GO|1(KjabA+j+5t<T$Obn%C47qEQUVlgr$Z_HdVVO;l*hRk@asd=E?7bge*iHnz?GxAG;G#)Gv;)NFIjT%UDF#3IkL)dBpe1&;Pui}*?#^e*)FT&^#*UQ{wF3MP2N>7(;Cf<$I0IR_$VkSnDL?iqT!P~i5L*OqbRchoN>ybA@Oo=(=ufK4LjTTUnoXJG2P&`VOjyQic+ZE0YvsP;B;#MtX&bjN@iSd5Nygb^ktBH#MmNe_$kTcy@jdA(%banPw{X+)POc!OmdLJ3|)#(pDXu1ST9<AFN+6VR`k|#f{y7*F=sjZfh^wGK#u@i#Y1Pc#SK*rmtbvq*rcC=gcX5QkSf5=0+f#NOP7XGnhvT9;u%+S4>9>$H@I%&+m55tp<yJ^paH~Gy!BbBHQ<cT5+oqfSiXScfQgdl0Buo8Ds!nEQzjw3w600$U9zp;XuY*;ANk>G<t1R+U*PnmU$u{J=3=f5^}9-J`Ovh=tU>WG(dRE5P5I<$S9PpXpEtr6V`;mDmRzuftUdF|r(t$gP4_JeG1kHN|c<{>x_EBj`SGmYCr1l3W`SlRo;aPEXp5Lg_jj*)hX3l7d5{i4M;cixlp-bpA24%)e>-&4ALYo9w>5&joUA}wcK$SeG=@OC~6KFQF4z$AgSL#3O^XdtQ}!8h<fut$;lq88EGy;TR+qmbNRm0_6*lqSKwLASbV9)odJ;ue$X9o&tCFuw(OsByD5Co*}9j}g?}r{q0UqRO()tZP}nf@NKKL0%XZpZ@{{#eNw!Y5h;#tacXXo|3-&<KawPWz%tg*{58$9`md*JFJdal21EgM_KmA&uJ5K-OqDw@J!=o^u;pc7}t=~tKsrC-K9J!BGr~(;JSd$Slz7+8w*Rfwo84krN$+25Iee-R(N$&AZM5v?E9UA^^eL{`T85P>XaRC`@i8I%QBnMTRkCLa`gU*e~0HsQq=T5c~W1=kPW?pSj2{;BaAuF$jG%gjwS292P?{8_Kxl0lCi3}f{PW(K-}TVIe)ej%qOOC5L5o3YIHb{tm;26)~&Opa%<(SWIcMi#V5^0Hm&)>60fxjDKbFJ9CXVk&gVa)S(&P(ZYr&d*GWcX-DaD-W^uj&Q86KDS0so<Phy-~Uf%DNq>Z*h782=D5rh3YTr+>D4r}fkDxfI6r|nURQ7|AaE<uTmT+PH1rQx^0U=&%EPiHd)Ne?j|et$bo7%<pkP?nP=6k<RF!c7ATPT{N<dPvcdTMtLE7S1LVaj&fO($&$>Fs{`i>O-0%-@}n!n9S#$G=P8LXC2+V`pdbC7|z2UbHz)nym3J`L@bE$+M*%)-){t$hSdrS>?A<oLBiPAXD7`>Ow+7-FbWScGhw%GKJANL+}Fd)IHxi3jz+NuNkY<9El3rF+xeT-ZitxA%bx*4Bq$7<HHg(9M(4T}>9o$oM^@<6lwur0fTLl_4V*Rr%CLyE)lLfuWdZt3Qs)Kz0YK|wzfo8M^%FL7k!;kINR}Vv;3x?Zc3$5h)w}x*i+Y5G$c^S_zo)}j#(CVK*Ee0FSUh-8LL5p$vg<yx7rFXbE1I?vquzr@fq#m?M8O{Nt5Db%TYxExg))zaBg5tO`{qg0Mb|CLa|kg7yXrd>TtCwQ(xc|L$gNgWH?ZllgINW0D6~f3LP>x2dl=P{0PZtA8re30A`HRl@ZlCvZ2|bK>;MJxve$A7@&vG>8w6@TI@v=fRjyw-1m8dv2A@xQz9KUSZabf#5=a-=4CpL3U><G83{?HUEB^kOh0uDc#VAPlBHtoF@w(D`EA*n#fi@fTb-c5aZ+8ETvj4MRkLefcTEVKvzb6K;zaVHN*J-`1dA$Ug0zI{f3Mjs)h;j~MUkOMrjVGo@iMre?JHi1d*n1U8^xwDMMdkp~EL4nQ1s0P@5YIO$gHeC_epZifi_yh**bt95i@Q~CM|=-U#1<!ED-e$Elu5=@dv`OQG?|6d6<?@|jX69*ta89j1h9oR^=Bjk#gjiRl9tPHiif}pr`oE}-tEgRAl{dY1igM%V8}qf|MHSPdhaZeUyEQ{*NLLuBXJ$OR-!u)3e#Bg_Z5AlQ2T4|=bH{+=f*lrR~iO!JwRydqO^}zVdYS9%BOrHAd+()ROtbuiOtyqEz9iIfxWOw;{=<%54Q7qeU)J8+T}HG_p`?Y<Jlo0?;m=6^qT9G`{;x@K16}!a@3b!0Jy_j)qkU563<7{XT+k$RQ~*{b){NV_R0iH*^Kbz_@Q=w+1va#*ks<%VWt2JKLde-{$A;L-muu4bFP93?#PrG;LZ`#3}RnTAx|#kWUG1$sOHUV9Sy$hSl-_w?h#89bxhFR@(39n5Qw20?!JL@irBzT#Dk1Q>yc04Lm1eEVtV~ab8-8v6f)RC?5A0LPuVMR*K)~p@n_p}Nt;ZpO6G@*30Z+0&DB|T^QS<&>`On$@*ws){4q<7uXV=md3i5j%#vSUkiNR!USE?4zxi2!_w3(Al1Vs3aNQ;77XDS8b`e6@G}?6w=Pp0s1=5`Qd2;SiLBUQN)G398yYrxzY<^V`QFV0%_Zd3*NzQ^C6RE88_z^MFGLPgQ>GbO{TsJ%BW_tE&O+Ka0qoQMXi0Cf&g)%CMh74_hn;<%Kc9CJ<wNicw+?@BAsv%CwY=LKV)h4D{?Q<*`77FMd&#omj#T4ba@N~kYCkHBQ%^C6<I<>T(Es^{qxA~2=Mnn#m;WQcCTbsw9G*X&+a-f;E&m;)r92p>JAWvXfVeRq%T&{K3w1Ao9AR@%_c#mqVWPJ^_NJLT<@5$EH@xORh=7@Ysp^Fg|NIV+_k+*jbS`x?ru;Vb>4dAxrGTLI%g5Gpyjnq{kH%oHx8t!>*o4rl#|DugG*;1{*%iaxX1rfDe1JM+IH<nwW>Uu_3l*AfZLgVVe0{Gy+8@x;9DN1o;`Ixn@fGYh1;bsl1oi5cFW}N6`rX4UA63x>P2N;aiauX0R<U~nbXjbjA+`(w#6F8IKJ6lq76C;i<Ae_k`7TtcpHkN8@Y87uX{dua(-kAWI0zG0RgdQOtwB1@q8J*Hg&^_vo;7Pd_b!b>{>FnB`pB+29xCvsUglhR0mQAsQ%sG1`xuL1$(yKkFjinDOTiVPSxpw1U#2BQRjw@L?4o{>I<f<#90WyUv723_Na?ojvQATmVJi3jBt9l`K*fj}SiCIi6KO?eZ#0My?Y~9txHBH}ESj#>^Hn)9`aYDY89LDF&$5yl7`u+)W7w_Ibp(GY|*HE_R4h{uX0rdVR!H=+zc9Cd+e>YrO^AGU+1W`@557)ZbuYqjIvCMiOz_J>uawEM{+#KJolhx#VEFrtCngj2HMrDrzR?M(&TtNz+F3zYEX$t~a!;diH$3DowF>Nt=;D0kgH|XO&kllVb=}rr+A(h$o#^v>FMbUCVbz!`>M6(nwWK!q@<k#wcIUZQbbK={KSXSj7v%sPOjj`>-oe{TqcM^ko1B5U7e5HTxI8N{9c~yjN3rAApE_!ZHTQ1@aaDo)KyI}l1mr&G_`rLABsw^;@@j3eHx=w^{GaY?eXmXir`jqGPD8PJ+8aoXU-Ou7CD^xVtg=FiD23UN1HQQyLE3uCamrlp%5=&RUlDbp{Bw%k7^7}X6*iL52U)(GKwO0s*9O^PT22x9=6)GT(R5zW(DSQ>}jyk~3rlWPaD1qRd)VgovG)?({u5-tjB2jt5u|~t1Nm{=F8CU#ir@B#vBxDjSSfJqIx<?*Srhx@JeHFxzg*;81$1)}q_IMtuM?oy{l5=0m(@oQsjn!XKNuGD`_(~mMW{;OPA`S?Y2$oOzl{i>AIt0~^2rOok7TBayjec;XuqHw-NoX<8kYPUWc21$D=t@Dn6txSn5r$?n3(;pLI4G!3F_o+0)hTN<QvfecWfaWMI??eVr9@4ft#dib+b@!pQ*Y~ELJQz<>j@F0+I+jlAp;ji$gqASD%FFjU>Nl<^eT<f8*O7WO4@buo3R>XfWvp>^lHvturT~Y5Rhy}F5Or5`|yIz3@@fkGb&6y1P@Klfl0m<8v=P^jHumL$H5etzZ<{`nMt&eBN7al5BdkJt!6Y~Kkfe_b6FDJBuH$8AQhs8i+Qj<>-q$L>ng+(6d;)x%0$x{^r<HjaJVh6K54v!h(RT*`l89Cq_Y6ND{PS)@!Br)MHgLQa4(s3>xc`)4c{Y!rOmmh1iMIbm^{x2o;W0!_Sz12_f*^b1))SYVmKZTNc-ZFpki#iEuwE6!N@}Re5UP8;i(dH2Zz-4wCkmG>tF*z*ykONq&qm(*k_<XdR4BYe=S3pDqTi;OCT{yuzCp4BxAxZf?--gRV6cUmV_g^;E)MKAj*$iU?FRQ#6qT@_(RczV<nP7LcQgB7SGAu4BN$o*}6<cJ?JUS;|g(4U8^Y6Oo6hSjd04LymSt0YKIeHL9SEqiXUv~k+!4^N)w)UkjlHQUT7$q3#N?xx|t>V;9EG*nhK&sYR?@;(^m~|E0TQNZ6z<W>Dipd6Ktkn)nfx?W76O$!F;rkV7SCQwr9hy@bukHM5S@m7eXxG#a`Yk)72@`AIs~6RZ;gdQY9kp_rNkCa6ByZVme~u$und}-S;d2d7vFj&SXK{BB-`eT_zi2zZ_T992cguo#7eFK!bKc8k^w|H<bk{l{6fr*0BkoM)kdnm><_*_I0Wbi=VH1l1qG%Z?oDeD^v6Vmz^s2Q?Mt`&3<xIIG&i=$t7&p;r$&G$i-HK9X~7j(rp(+eZ)pH75$Y><CwT~z-ql{YlZjWzPb>F1%f%*7Cm=(IqIM02CFCDR2WxN!gl$ltQ-a%y4777TLm5fweF9I^`x#50T`uQ_c$ankzHlL<}%Bz3p33Bq8W1<N(=46_6scedQwkt*kEXtuscbtmv5{d40XRNG$*`1yghc7$GKE6ahkTt=FPdZuZsjzCe&@-5mM(W+o|M~eiim2l3dhcgc%;qhV|~jmOBd8V{~}ake5PThml05>6TVomNQJQ@GHoMH7GH8#+}iNVk{)`YzVe{rE?hB1Lm-pOg}lia^*P=lj2H=!?n%|C!0fB6D$>s6hp^l>_k?lhyNEBIO~*2sx8VzX8_7`c;<`Pe1pB$k^KM(1Vx>00rrpOd3g5TI)bjw&GgD{s%ickkNrQ{xza2Lb5!{;2OukT!KmYh>FsBL@=>)A6!Iz621W($@LUW_eEL-~rRmi1PV(kF^>4s!$Xy|JPa#W1BG1EpHbRUkT;6Es0l<z8mT0uwC>nA+5MZu5P$)s68IQmncUkSBqc;RVBc`G+wazCq4zOHxjHP8^*7LEz<`ZWI&A0+*J7Qy*X^HcE9xI4~VBRg%{oQ$x+n)S4%;oWnhNu)JJs;)>Mj10_Rms>?hI<K9HcaIDLVyq&Mg)_c70-u5%FcszHzfe+qbwa`8?Dlk#tj8P%BhLyxG$EIuV8GPForX*$r7<(n;<+9dLj2EUC0Uu7L?zYF4`8TxXv%65t^0=a|&!)H9r1y`vR=qFy0Qc=%IsSYAKz5KlrUuJT@Va(TmLxt;;iSp!i+m<!T0satxijDkh~vA|?Jt3uZ0zAiB45()S$5WFwen90i?G^~3A8MeP@^Kz(tNIZ|(&No0m%9cW38e#2j#S!N&Zs;g0o7>}x<I%zeTOA7eGL_20$0r~_Gn95+Q$A_@z?68l3m`Ucr@wnFBB%Z*i4h)TeCI>Qku7WU?vd<=jT|2y`@d=y-&KL&Kk%o&IpGFUu0&wI&Aaq-(7$r@t7-~|F=X>NLouxwyCPG_>UgQd2`8LCTV1S@sKHGsA>Cl{-^(<NfE>~u=`+LSdX$Wa_lFSwH<?jKgtpKHiM0Hkn^46>;zJv68)!Lt|9ws2RV4}UYVXz;1I{>{*7?#+ZFOd?w7E>`B3OsZ1Ffumy@$s70?SrE1L<5O<K2NNa)8H_{GYrAAc}zD+p*|H>cD~(!SArzd-qC?i{bYoKa3AsfdS{K(0^wm5Od8gva1ne9h^0q^qSuD_0}Q43)5;Sj`D1A2B7;5krRV%;f5>u<xaai2Z#~a807H~qz*4r9l7kdmB7&OgIr0}Qv$>I*M?I8V?uue=4O3k%lmArTaOBkM+|!wFbo!3Hl}ZR~gZcCVjqq8K7GqW3k$k=(b`}g7l}_O;e>RNp_`4<b0qLB_&X$R*fYZilyCoCK#g^2p#fYjuVH4QsT;U&u+5JK!BOvqwD&DNim#fqtFRGE)aa8ZL!tswrd5BvOnpz3X-_>NN<>JNqt>^L?-;O^9MrOxnc3*smd$BqY&8<=d-^VgQMQ)(>aHjFY6SYi66UVOk_)!h^7?Lx(XcVf6X(37)vd=L3i)rrF0utYzc>o;DS3JyZq7F1;QUnW@TbPgh5ezhAJ7@Os_^8Ikcv4(J2$(x~%T(ufjP5J_V48+%*yT|QK*A*vbYhI@zJC2tU+!emO~9}Y3I}dk!YCF8#VL(wFY<3A%I4R?;F7<2=s?j_rNrhkxk6>(cPq7C`&AQ~_OgiX_^1{H9jtDoh_iP9F$IYn+~TdfYP5@axCAZXuE#~F@?+Z1%O*lnWKQClxxE=;W{>Sj{|%^YNtL^1s!~z^gJ<3(%N;Q9?i`p?n|fg~ZDHjl72rx~)`X4j_z@6nL@@QVhkDs!4Y=2bG9Zx4V`_236)N~SvPVW^WWJ?5D@KBVFKT8^U^wL6S->gDhA?(n5FzMGh7W(oc6)18ue&SNLtdAfpM?HfOl7#BeTb;Tc20e2p~}VErD4jecfhdyaxD&9J`=*WvvwvliAs@`RrLXs<z;jnW|s23P~hO3#?>LRqb)|a&|RNr^-TNa;{^?r(T+z9o8)8276gv}gUYLyg%~$Ox>_`!!CP#FXsUi!TQ(7vuY|TO%fma(SQoLtZu!IV22_PLPlmFmf6>#gKwmsuUGbIM47sH_;>c#r8!XzLdy>xH6sN4mP+8<s*581n@)0AwM$GRjM0#A{9uFFc0+whWCwb(vn+6Qz8uJu!d;8Yu!q~AoPPl7FFjbOe8hC9pBY-SX^i3lfn#avD0uPTfnuOgy0W0X7=dy?v_S{!XhcVa*D_&869B7>+j|a@31Vn4EW!yASq*Ea*soB`)N{-wPXT~G=lk6T~IzGVD6sYVYo`4Vy-OWeb0G=PjaeZY*m2M)#bw0~WAk}y1e~mCOHb%NKi7_A7I3~ZdK+`Aj?S(6YozfLhYt%r-ubHP=r~q5^-hwO!Q91x{_*w|9%VTTpM0!hJkXG*M7;_@}0pssDt#6nSaN{s&tdI?15w^^2f?|35M+ixE&<^e}-TKp1>)#HBbw@k04uL}th7yWq1fi^zbgBNs)IK0&Z_WzD2N}NvP}6sQ{d%y}71Rj8`T}-=XDHm{%aR)Ww4NjHUy>g$s%Mbv-E(uuLc7jNdaNnss1<;^LkfXpPg5mqY`$6@2!7IYrv?V<2bk57u^t+o;=CK3l=j}cc_LgDL%p5GEWRT5QBqXn6T0W(baXL|rr^1Oq6IzN(liI%TtuknvP4RvgABP~aJf*3Mv3;<ke7V<paX2B?Alr$`dh%bG<(zOMn_3>x0kvQZ*Prg#xj}<c9TLf9tp@>vKI0ZUuQ(P<xv4PBI=dyRNk<$2i||#*b2|Aip@nsjS3;VCzU_)p7-;Yk<hj%f?|u$9;}*HWgoq}iV|8dJVU#e#^DWx>!%g^u+QnGGit3PJD9{|a2|;r==eFYwfE|_23GS+$@rfk3fm_{2vdSV015E+pL8lGhk+1stNSjC7j>sV1*780rnQo5ETbWk$c{a{CHHhl;EJVEzD@CyR-BdJR>jS873^@KA{_^zn&U$`h^W`mF>JS`tnCK)n=(g(VB={U7=sn9*2tPGD}%5VXAs)tT*pq`pU`IDmz8)QKNz0l)6wm<bcDCd%t;y|h`A{%!$jr>vCL^h)`2N2q#Am#gDfBy;}b>IH)<^^Wedo@l$IZ3E%;sEe2l;VC6q<*_;$37)%cC>K#LyO%MJ~H14k7?2&0-imH-8NpfEMp)^~CYS~XPl0EzSA9Ox*(N)OMKk58=ERtKd@Lq0s1!0I&QZ>rD#ixL{otp}k|`;W~T?jez~q;Ys4gc0^<7sE!eMt@QyO=$r#|DDwccw#+$^+fH!<LBv~K(wJA6!@Qu%UcP$RR9LN4k(CW&uj(FIl1rvV+(Li$HLmtLYBo%20Wlts}wr;LB-UhMwiHMSwoG#N8e2IGE6mVw9zSnI_hZ%4-9QKp6|w659!UW6P28|ft5uXqn}Ps5SK7OUihX@sIUOPiA%?GRJ$^ifY-b<k}k(lY7@C%Zi$NmU?|+?pFQZ|<eVf<5tBfX?`$EcmHWGyRuFq>DRd9ZzZj)ZYvB(=0r=W00&|a-^lblkT(owq>j8We=qI#KWni21X3!3gp1<!kdjJ~vGpd~F?;_!Fz%61mZX0D)Sz7C5OmAk-om!zFS<tA}zVh^|ZeEnrP7>27oAS9>QTJ5xFP%eonM8z#N$L|_GrhNIqcUD>)?2k4?0UUC>XUDsPuR1bWrAO{{epX6FE}@Rbp@ZMd_*?0(WVL@NmdP3W<w%`0%gDuB&ZWSA%+@elmUPP0!sL!HXJ2j$mq-7Bh=n9T#}D^jkKEpHig{mS7BJ~s_;t#Et3yTyfgT2|G360q^FGBh^JyKa+-7rj(V#?AdBXCRRDw!r^sikpA{=-;bf#n!lM?HVj1(Q18m@7M8TGdDVp1@!5t_rwrU}FlcXe^D~SEd13YZw1=6>iwQ=y2fbK7bizguxU}bp(Rc35kww`7jjqgMxjeH^k9KTY|WTyd3@$}QBq;!=i4DSf4x|vgbPer8&vb}1H)Ec-t7n`Ewm8&ZQ+mH&Unrf*fw=y$gB3G(v0TqH*LhjwCXXhK!VzR*5Km_42<>8nhx^uzAn)h0^XxCn1P`tQQF_gu50kk!s_HKKc^@uISI(Kf3|5okYGq0J(>46(zZNWrw=w+A2N}(a7sZnbQG-~Ifa-ue?A17aN_D>e83ZS_DmVjoLI(IDRV}y(E0+afNK~^CH7HQI~MrKWX6z>1QD^X%HaYIi%rET6Ouw^0OeVcecF_(9gLfKeSTygt{xq|J@SO9@gbX6~J=?(gtgOTgZH80B#_osql=!Ms|lZH=9o_xBM-4@zi`1{yR(+na?(sp?pSWWfyVzHwY(|+fW)hwDg$LEx2G{MS;t@|#-Jf$?@$&0TMSQ!K)&j!jL=f+N!%`d0hCXrRNF=`SjW^;jLv7n~;Jp@)#hpKSE8!A-OWocV3HJSHGkelZ%Sj_(hRxoVFm7!)2b(jZ{4f@XP_j!TvIcdXfny)NswCl7oxfqC-vx?={4;C9~58?e0#tw6!e+yTS8B{6yhv5^l#>zZB1mHGlFkVJSU8X{Y2upWI&w2%NNeVa!MInQ!j)XlQ>tsE}Ev!yNsW`9<S0{1dpvD<K<!iVpkt~rg)Fg&QA1h!Dlcjnpug9#KK<sr~R9;b8;avK<LPmJs?Upw=5+(AW=Vh;fGpUaV@J?iO-ekV(=dj|o1|yfey0RRR_;fARPqt)A<*O-fTm^8jaWRtVL4BU>s=Ho-_!u1LH}b-uFjqHp6n^(GX?N+1;<1EDn}*umw^X{aHSOU+h}c)dz|hyixOOL?dpoZvg2TW{9w-E2FW5)ZO|>)iPKX605CcL;L4T!K7U+H8&<D;Q?9_*}Pb1EW3I&YG60l@O@|60xg*;n8O{9=BB?w4iCT0d>!8`D4R&ybnfbOb8n754tbmJ{{1RS~oTC6M~P2iA5Z7|Fsh8bp<1336_8?z5bQU6o==30@m<Y85x8yekP<GbfT|D*B!rPUxxg#$ntHXar+)vrRy(#qZ$`Mnbn$p=ZA!3;AYhF=^4=>Y%&*%LdFUZ_+DheR56rsFnl%~ag70Mt`K!O{rSp#)o*$JO1rJ73-1kwtWS<Xiyjde@2hP+HC5K@pOEIip6f6seRExS#>cQW;xyMnI96<(FbgD%EPOdgQ7i_?KF2uQzk`hS%QdC^{h6yZh3EfbaLe>WXu<r&FH~`@6frGXM5F4Aa1F|I=D~dS3NhS15#Xh4QS}#t7&wr2v=!En+nbg&L`{iUC3}rEDT`fvq#U%clCrUOhCbB6!=fjWR-&$^#VW|9929?)~EimU1bRkv{<A1s3WGE^c<jp{C}%B|&0QX$o7t^X+XrHycyz&HC?N+!n)s+mY<gaR2&Tz@8B=wbat@USM$4@LdA%y0N!16rN(xNq1DmrLQr!+@vdDY+;z8O(q6`jK*ZZz^RZ!S1peZ34CmD*s%?WkIf6f{`)3_6f}$g0pcaatr`6!l;J^!EMrj_D@q`2rfiZSR)f45GP(sUbfGx(KiQN~4GNLj4UUb8F~Be=pbnI9edz2)iV3O)1`AYtxEq`W8q5uj8)Ibyu8M%c3KK49@j(R|j!uOJ9@KC(uF;Ty0~$0-++s<?5=#e&>Z`@df3-hxEZBWg%>v=+)S;CENhAvlfi@I}QOX-ZwNg%O5Ry!{n4GYzPAe0Y1w{o_DihPGWVQ8Mwr-hlAOTrlPr5^V)jrcoaoakKNX+I?FQ#q-Ti5!RKCXX5mhPOhN(N=qiH;V5GZ$-EEUR<UwnL7K4YjS)z&x3k_!Mb7H9_0v4COSgypQs8t3B%MwwZ2itnr~fZZ-C{m(KXz2uItLI&IFvi=X2)uv@RS+P4qs{8Y#3^!O<w5X6~=)li!0I1NstKGb;iGyfm_VT}~Sc(GD3^{6`g0YArO5?brkWH>e~rr%-jD28@Q-{9Q)+hJ?e>Y%LCY$svq>G!pt8}?=8)v~-4l`rtUQug<$&A;CgC32y9mSC4wZa(s8S8g``3f65o+iPZ@dAjG)S}V=i4EFgDXQmSdG7$oWnT%8kvr30Y85Jp-5=HyEO*cWJ<rr^wU4t~DPAni2MY0nRw34EHqJ)Jan7hntE#@ocirsZcM;0U61K$Jf_oSZ7?Ub>j?I#w#32UC?YQDonee!`TF)&tkdD|LuhA4SC$(gLR&M7Ec_K#08Y=gyFh02re^whvs?Tm8EmMPXrtNY}F{kh)boEn6dzGc#lgCg->q=6fx6umct#WnK<7*^usJIi-qM0`5ZgL7P8y8V7@pN9^(4)Z>kwYZW4`})Zjb%nZ+!h?5#g7>6j^l67ep^Irl`yPa~CAQ71b5g5hC_nkqJlP0<Kr93!HOZqp3!u|QB|N?BPa_vdt2;AcGVzX)tGs&CE%sUsFr15mf)cMwL)pM$LnucX3gxTy9lF3<OEFfmb~zTzw{{nhl?*_UOCq(Z_fyQvDy?TV=g(G(0YzBKm{P_-6opsUA7jjym|;nVUd}MFUPwTWQ);<nm3$IP$$9&2a02v;2>QdG^JW+=R!lqpl1ibUUr?~&gx#D6+XT0axwvB$D=S$h^~}w=eft(%r3RYTKF#t8zbUdzco)RTE+la9yruHT3n{z2`7)_n@|IU##bgo*Eml1Egd;$jt+f9+EUV%>2;L6O7`yRJ(~=}oZ#EnwMqH&;%0vfh)G}hQ>)CB@Rwt@+cOJ2(wU(PPplR@0VC?|P?gzwy#Hh2(d#F}wJ`l{sq}?iNUk+Dq+7{mrxZ00(caLK}XK9Du_N*cen50lDk8Y0)!aCMP$8sGw0)nA~Ny!PJ^Xb(0@};Vix>B8#q@K<{{P()wE9DXg9$cj0qJt3^@O@w??2Q1i5DZ5B&rW^Hq=p<RQ)cnP1Wbjk6T#T9L51te*vr>{my}!`VeA-C560`VU)~4_Ha2Nn8k1n_x(kGIvrtUu0pGI>#Vhe(hP7D1u&`8KNGM77w${o0)1TMUIj^T<-+o6sk>{c4P8&OFo%KbR*4r0e{1FALZgHI1d$!KLer1Fp2~@WcKcAg*Dz%n+XWiY}@4CJ%uKNy8zqWFgI=#=eAdQ)WtV@ogj%x=&-Qv7E90Az68ho#XEz4?+za8z%YHg-f7ESNTb~|-{>M4V#lgW14Oczs}C{Q-f%dvAcM8V9=y`HJ{(wB9ToJe4`kZcu_n4oOQvWjxMGIKJcp;465tJO*bTcY`yqUaw{{wyHsDeA0K4YO`&ikcSDADiB2DB?y#5lI;$Ls}l7k_X&rH8}e|KU9qk&5MBeI3V-U8y}hw13GGl>kX$qij<U;Djx;+7#c64-egf@4kUpqbBK=*4~|XV$m`X-@o;E|znM%N&s#Q?&`Ol}z_8X;fF-lXOnUkJBJZk~oXjeDdWpPkZ)Ta3(>RdDM5;@kJ8Z6-8GhRH@r*v6KfRXmPEFG^j%5JC4Qm=Dfia1+x+TjE${k?@fg0Ml!o24es86hV5lugxMAuSngzSJ+ruo+~jq>-}$+b}_A?z?wqO?{iLs4DA`RO!0pFHqJY}PBr$JRz_>EoVUbMfA~3HbooU>&`FyISX4`&_0&3a}CMB<g}E@0wH?*1;2Go8B&7m)^%F=tJGecet)Trtb-bzEL>JdG5aqh3H6#!!VFvf9md7{Zvn=qg7t}()0fx$0QD(!mQ-@iX{iM0HZ(v92}5H<l%TQ6pV&}9_R-}RjQMjH4LGgmA%q%7q0CKZSO9+*UOmZm&&qBo50t@Q~_(pwxI`RX_M6|CiX-@!Mz9>^>Zo6>FeRl8uk1HgbwIHZz{il(q>|9kOn2m7L+MAr0xvT^4oSj#vDWPsGkufY#tp0fR<`8EfexEE6_3-o^9l-UFT+*mz87PBOaF}LnzmJ2qRWq(B<tb+2F@LbHlCBM!?9Lc-44z59Sqrsin3oOe@*d&mWYV3+-CNVNBU|D<INC$>v9AyCXNIP~kcW)x<RBf%n_#A!nN2(j_o}M&%p>J+8PRS|1Lj#<j%OHS$3m(l2-6`Yj~RqpFb;g!57QO}bhYLbwLC{DO8n0*4^s8p1eQ*S3n7I$H6-A%bIMfWJ;aO_=d`^(MOX1uL&mPrjdHV`QU}XT#CscWEc#>SP(^Lc1=0V&3}*+0DCO+_`;iWs9Qrd=FbLOj9x#R*6ivI<pIFpiLQxic{Zf0S;QyviShn_VLPKgSQb!6{P!+MN9K>Bi}YfE|cE&p*jWvewyumEwiC_7j^CPdW(=?u5FAl1}IYbEQ%JxqisfqpkKD#Hd7xUkDW-9^5cshHk3v!i73!?b3M=9B3b^JnZt=h%*73ovOvkD3;We(KP@j(w!lo?XDQ#k|K@c9Kg(>g7jYG5-O|FEt^`K_cVia51Rr3L_=BBM^+0qH1kB=-+E+EcJn~2`mSOVjE8(*O`KSWC7GY$FVeB`NJ^T$nyjV6xhYiUGBmQAihmoak<zah_H>PaPD6i6WdA42ZABVm=Y+8UUYi6uZ`l;GK!0V6?ShDik2pIzf5ZpVR6B?T+XL^Z^;GX(=)42U#iE?#Jt;PbntGPl-<FN`U4V!9PWaCAj1Xn04@vpvZOUR#D*(R-lLfqvMP}xlv8az<Y_A=FH4TsS>8_SbPTJ+ck3)1+CIr=mv%w#pHTK<YjX_kGpbwb3{r^t_>y=EiHh1lW(v_L@MSM7RBn_N7*w0QY!>Mz=u{`-~LRk(T*v!#a%Io*V>8)--L404w5=U>RxZdlGBs_e#TBFJ<B_XT5E)uV11T}CP0u4Lo?s~@OepA`h*9f@9a6xa*IrMKsR<{Sinf&`PcL^6ghxjR_&YqFzcJ5<yxGP2^xw573r!UNy)`HK{QNnqg`<j;*@)RK)2Ngb?k>qm>?&`~Bb)PP^0!4!)Ue<+%Fr5ltkD!u)bx#!GB7;^K}JJPgxD9!_P-4g0Rc~~a)4t#%`1;zLOg3lHH>4i;^mKrt!?BPB!V(*BUjXXS0=Ium=G_!+TYi#7#)Lmy&e$*r%ISNj~VmLaueFH>Y>HU||2kLhpXkd}e6b*Dy@5N5>n!|{PLpOoj2y})PmtXk>)+Zd}jb|7f@CJGdT}mhQ*HnTx<;eoUaV61X^ZyH}@U4|RjZw3H(XZI|l)IiCt02kD2ZVJu-s_An`&}+C4^YfyJ_00-b;u<&K;TiuTuSEMnaYNF@IBKL+hRXMzmy6-t$t2WYE8f=B9wxCZ)&@lMH_aT+D8#meXx}3`Y%$BfcvS{(9!s7U!o~zg~Jn_#!|u%YQnGrwcgK7ArJ^TLwo5zTXHc7dlmju4@cU)LZ=`Py)F<N?X=Fb@gk_1L3D{a?zMyi7DA0spzaHqO`vNazcN6>eV{Y-VU_k2HyY+1BhDUVfjIt=72-z&M_5)}(xrM3Nt%w~Z`u_P0GthT?p;)v;RDh`k;d=EQ%4R1XU_I{spdBKPTmKzSq|(q((x=zJPbWREFo?95N%2pu&4cQ0?t-NK-BB<K^e_aSjjy1@YD7k5n1Fp8gvc}F3os`t);|<9t_Hi9OgqM^!6!+9MYuBAuEO@$o^dlQ;lY>4IT~e;!Wbda&JABlV@?ji9)JQ56{CCARF($QiSGq<ct^Mc=5Px=qU?cIcpkver>RIk2u=?rh~2OIkN)BFgEM8)!FWK5eNN++@PFcf>JEIuuPQNW0V}+#%f?vi6!@&&LQ<a*lqPfgjvE8lHcVFU>vv*?mIxV_t(jl>}o|Mb+r1Gz^ORHB=6B*q~Xy;V8kW|KENaJenIrVEv%Bbq~F2LL4z`C@2x(>)$8wyZ0I^1wdmne1Rap9KJMf@4Nmt`5Trn5Wyr{-6EL2Pt`txF4Us>}-o#{53jR`}W!wG@;Sg3<isp_k6+<+iFkn(E3obm2Fxq?&pNg!z&gaIFse>vQPn3{M%>b#yW&ULo%KlEU5(8oE=9%>VccFs_cQc(uNeQ8@!Sv9_gek+_9Z?NFSVdNqpq=%JxKe#gvVE7rWXy#}a-zof1PR{BfT&0;=*3#0NbjVP>_p3q^6v>pL1Z@CYdUUyaHe6mWzie|bKl%iXm{ow?7*V8E*fZ!XYeJbE)U@WH+{jP8#!kFnHoxkLlH%_%hl|(oTm`a5w_^aia=OFGA|cD`G82Qv~2pAF=TM4v6oBXtnrM=I91%_y|OPyh(1a;VqL1|^kdvpPGQeYX)-~ef<ALWdmjrKSH?P7ZlRAcvaN@<;Dmppj$`-?cOq)y0Q_9#RQi-jX->DD@agg2-_imE%mpblpod5s6L!#^P?9|`5SEFAs7DyJPwmNhO`QzXysEUPK@a-vlR&s7bYFS5$M7W^A1|bVzjK(|Tz}A^p?x}UUJjAZXNTi0oW8hJ>45lbO|;OsE{4FDgt#?|nM+avKlmZ@+!FR4`Jcd(n?k2(lBV=eO(6y%&{tam8guKk)o}+1k9W~>u5zf<nSxXxh+A78Vde5@SX6AmQ0@-YiM+*)w=mI+OPSf60S7u+pdY3^=~hU13-RAgb>TTFwv4e*p)R>sEGK!{l-i#`oxDeE(e-67+Bo=bbD{8mmmqW7hmFi-Nnwd$qPg%=A}BtT*;UJ?0;!}e(Z*|0*bbRKjZj1#&1VY%cj!!IYsOsRJ7~sM=}EzLO@gGBW|SZdHdWz~aZqk@%hV%3cut55FF#wVs_j@<4ezjxVi`4T(Zwq@aIC+uzBch7m)ZPN5K<j2p^je`0I(Z~H9~553&pkAU|(jV1yu`@hV>hfSxh~cdGK?}+QQ4G3hqERWmic~x~Uzs-bxx)Q>3;CBQ-b9LV)blC=TFPANt0IZL~Mp5h!u1{7Wp0ZnHWy#lNLh@G2y*XNJOF$5-(~A(fSTNI7m984>tuZM-f4!*U4L5Yc|ksDZw_5}BZ_aK>L#(n*3r84$7{&Q6iE#lfREwg2a}Yr#{R5^fDYM4I@*wN=?ju`j!2P3sEJ*dD8@SYaH<3iA3(_RW#e>bvRn3J=tv236bBz~4+>=NC`Q(gTBB)4Jd#Qs&}I)qnr84`0&?8HP80V#ZBr&75YX*ITAF+aXwcDqgQo;<Z?l*{U4+tPSlw4<8vV`GG^l*Pm=Qe5<ZaQbo&uU?6tw&R-05P0qn~Jp!ThTQi-{8%1d{S*cooiRKC#z*tW9G2HRi8K9=XyMH-j!sue{(gl_eT#f{@qy#F<n0A(o$2@?yr7c^scJ{MgY5EN{LQbsMoWsW{gaRXD)mvV`dv3C}-B&0wFKd^hg{vMm`Wj5Gk@^`Nu>#W{v4@->l>IzPfXq!QD659P?T=*EGWlB3AH>;mvP{WWp&aeTNN)}NfR-+pVc;piZRnaA5xKdgVB};octko)k}PcwjEyQ6k=2MGfrcIvlme%c6+Ab(7{eDaL#h_7sR7XV4CO*wL|s~eO%lX?oE1o``z%FEWxlytAx2>=VaG;e$xVE62uhBYRQTJ5m1=}DNXI8@*dohy$*06I`6(pfdE<!KB~rJO=V01j+|}h|C{~Y5Jz5bh%m*xXVZ8Cns#-4SmyMFv4$^<)xQRy7$k82hT^j@7WaG-)W>hO^7nC+Ku`f(0fe5+`?7H1ksfd-AN3cB?HQ{nV{89V_O27AqP=W%bu6d(IMwOO(!TAv#QWlBe-Du;3#)=l)&_CgI{Ie^<&--H<w1Q|3N>=~k#vw3NY?AOcsqxxGP*rai+oLLh81VBa=fO_}0)?M#6p*K*LXBYC9-E)Knv|RYI$i$nw=@|3!HGIh_<B+QM8|Q`o_dMmuGBwNA07!K(m&Cv%3$mt=#4GcCoS`WzHgd|T(^%+D7acYh5ke&-9+L5tHQwN@*&smkQCR5PJUF&k^D&tw|;)lk7b<oMA;8M(SG`*_B*MdP@_TCFeYU(3lD)GSb$yBS{3Tv2ibLguz!Xh&dD%JO-L5|rQ=s(elSeZ7KSGdAKxrHFh5ZrpextTuLN^1qwoQ<Bs0Fe174Vx1yq~D5`^o64n>+wOevj7_Z)agKH8p?K$=lV6@wiiq>2qe`LGz-z;Suf?exib)f93ju$LDe$7U{*b~t3DRyUqC*Ft<t@7<oX40WE;Za~JIC-!4eS@1hkvEvp^IBSqt6mKb_7hj;aFPOJ9;c++g<UqzpRy<+JWTj5@rm1e~aYom_6N{|Bxi0kxH(eDIk`;5)WVvE-a_6us<MN@9<R}#u90z-#>B@CbSL(TmvmYns)pz-RtxFr<lATEO60v@7Y*<1gOOf}*PEz$t9J@{8k-wbQs2#%iVUoJwPsXUk()vh{HmetMJUJmog5V2T@m94#RP}}pn)e%S?Cp+FI%KErYs#zvRS<n(W?!~!4wGpD*^<;p$^9v{Qz7PU78?<ndf21xz$(9U18}Kttq=NNZ9aiE9wq59>h*WpJ03$3n3$$^aOd#lo#?Hr5tWcSDcOoJ&6?{C*x}X<*v};i(WwVtpaiOP!P?5|RA3049rU|Gpds<;G`TPA2L5c@wqe5mwK!7s<&uHVahruDxBo#4$y*dp7o}FyY-iH8uS44ea3Jl*x<U0w&Rh#cK{r0vq2kxzBXRHfP-&w_tKc~2=J7%xfxk%;u>p30^i^Sm_WQ&Ol0W$c*Bii)J0Usd=Xv=hUBTM4bu@eygrS=Mj#kd--+mztJcW03MO-9)bIj4WZ{l-1wxbBX{RgN_Nn!CPv`pN2-O&@v@WRRGtXu<J04e_+(Jymeum{b{=npZeZDoI@Jf80UAW7V!1(5uphb*68ry;t6FkgX9Z_aMdqK2EC)3^sO&=mrx(v64g3cdNYBMHs=r>O!{_o|=~ldGFVPo3uUjZS3P7_d1g>n>ukjgBx7uWZyAd-@!m(5k2;b0}AoXpE6NY^3#xenH6DfN2ml?i{Rw0K`0XKI_A{=8J~5c<|m3zNu^H?2XI(KjQ$ma^Lk70V3l~&k4hmS#bTlTmo*93cH5en^5!N*+J(z3<9_hibG19!c=^WF(3ZC{?qr+Vvec0Ob#IouqzVQS0h>hnbm0Gu&Y2m&hi$CWK3HcQEKRSoBU|SlPa#Iz-=TogivN?3;V9$K%Kj7h~EIDv8G-WwUtq(c8}|&LcgIx*!LzZ&U*KPK8GWt7GDQn6CfItoz6~v@PK0katEC5>$vBS4X9oNyHZUk<NJP1cHY@(Yk7f~;Ad-@aOpl#$Nj@Hx~GA2IP~z7M0?+)xGHz|eaP$9_l>F^JjfhZO7T`->E|{D4qVp%oQ2q)jsSNdI<jtDT>vKaM)8hvH!yX}JPrZ23bsr`zA&7sszf!QwInrx(XWKbmm=PxiB<8{(lW$_0<DxgXx!ZcEK&Jy$@baO5#ed8WulMjU`}+}R-_h`pl%%G!t-4u1iP;YdMaoue=bPHoF7%zrf8nGzqI>g7AFSSvF}#>stbHjtvMNJ^X;a}s`$kr9mXw%lo>Tbu7F|-_V9`Q=4A_|(V=frV;UNK@Zl}bf{ShOuYtwnxDV(Xj5P`rZyeY&^^^S=UoO7uyF#Ux{B4l3OI(VEk71y8nIYrm_y8UNI{^f$(~yHU{o8Ph4Vh>PA(ipzK=Qth4fVxxi~Jn5Bnq((qCBA%l9NTOu&PQ5;PajXa|F(0V7inFHDJWigYun_?s(3^o_I+{DOHRX0V=%w(qPOVWHwOnJ(Hpn{q_!`9Lp63M!#5PmizIBigx7#Di;vg00qov|I~B5V$aPOqwsv3jBr}cWH`VGm?e14I_nl?d6QYnRWDeVN?cGHE$K2b9_&RPWIZTqU(~`ixrVH2pKI`Zc(ke#Xp1PBRu7En8EgTJ!pAov>FY$C#`u#Rg-7httc!->`}Z#--!x)1Of+}!YXHSps}JaQ$YgyK?w|}uu^XT{-l|RGO2iQ(YE5KX^H>udS$ar2Xe+cqYic6bnSq%aSd!D$o{|l<GpM2_L$T91((wzwP0X1kpk|`_Ef5JMqSsm}5t<pU(LQPfTV~l;JSbc8JJb%vUmlN)46T_-I(qX;PM+F`Q1Py(Uk>{Cl_;88B3LwcY}Q%%lG`^3E7i!HQ(5}=+q6cvD*EjDA0hIUPuK#Uh!R;AHzo5>k>{%7c_+-`9&XF|FTLc0!0bP=t06zwaNKP|iJhHwU<d8Y!(?2!%M|+XOJVNAy7WJWp(MpUfCwrwCj_($TSne$Z+|Y}?N_<NdAB`G^qNs^76~fipOh1t$Ovo*;%YhG@p*Db8qiuMX_c=6R!D7M-&jH-`GNZX@BZrP59?FB{$8dzn7%!??#Ig@0d7S7i7wnJRfj_yp*T{(u25+Q)Ng!%AzXKjffqOpc+$|a=VY3t0y|n&M?yjSJXDsjd_6^dbNJ$hE}av{O}>P#<x*<gI;yAEtURiZ5LLpxngA+=<q-)($+1bqcQu33k0=7)ujSiSt<%f89nmH)8IJN>J0M*@N&uA(xnfw|F=Xb~_Gi@GnSx6<{$|uOL?yNSU`h=9#Ta}`iMTU<z>J|qAAlBD4#GN3Rn}a`mPFCeWN@d(ke6I)4P1?vqlZnD+19+%TnG`jl!%RJoGQq0ux(-7x}pcKFM4h=F*%y4G*JNdDg9Yo7;<Z(&^G};sQ%1lMkh0VjGp|?;)uZ8ffrk=aC5xT@@e;<iIJAd78O1BEj&hzheu;*(Pr|i9+x8<Q5*th<G*hI#JA$e!~*!uq*VV__PhVVOse&XJ#;32=Ke%8_Eq40g>t_xDj{7s-Zx|kBY7K-Kf%2?_f49sR0D&agMC0|<u5{+h8J<7lzCW?!*#Aun6sNjl`-e+x@d4+uc^JKMCT>?c!9z5sZDIBXYOeMwqm!x>8ITR+!k=x0A18vbkeuNfK@SKyWU8z74-Na$CRdh3il~W`y}+~;JAV+GGoKjAQ+U>0FuXwb1S9y%zaq=hdYT~F7F#>eB+Gt2p4fps&aO=`K9$B$}B?X)jBzU!=GAf*S<9XFmX^F)rlvmmE~S&NRez<`lg0dRdk7T+66S<w+oJ4xQX^NtJ=kL%9sr{@>>8o0B>vO(nAA+)X9ykfiy)CvHoWpd7F%wHkCS>Sr<Xs+LDjbsj1oZ0DYYT3e^>PY`lI&k^nE;kmD-{`3v|DG341y`%aH-_#W2^!q<eNzNATEN}{mS8|4Nns_?7INP8i>vehpe&8L2C2QpPphT2IX!f}b3iz3g>9B%4Dv*EZllF)8o(2`yQ^w&6*T$Jox<Va45mRAp`VwU1w!{~~R3%^k^%2z-3R!R)45cCSY4ryoA(>BvR4Z4Nb3>PQ$-8=0l9Dz%kLYN@mO()IYV41_<UK@AEi6IWm_(ST887k-eiC78fHmAQ`PH%C=716pD<~M<Zs)~HADC1VA5{7i5>@YK;>9qmoLh7gV$S<Fy+uXhGr@)ca6l9G+Dn7-_HXd0jN}5Fq_p?w47T%+wQ^38Xjmiwq7ghi|rku#?l#p^h8C6S?IM~5p97HKR7}H{L^Ts&|LM(`}ybHI6qku^n<~0@vQP!KCT@W}xVHwB-dPfd8nJ1+Xt{U7!9T)*_G<U~}mJ-52A()g`Ho~Lu^78`E;an=A6{6Wet=;<?fHM)fg=3D81|?B*b-fJl!JD1PY64(eMJA^yV<34JNO;)c_T{-(!(YRynA%A=ewqE)SsP{efEOKBI6l2|*MI<F+Y```|H5xZd*O{Zcel+v*a#R?evsq4ej|oaoDDxBS}!ND)IA+Bo1}*k!FfQC!wq*x<HBa5$F52=UYs_nNeKb~ZaWfSWQ6;@-oMbg^A>3Im;ye91nRM{SZP6DR$K^2PW-V!(F5)t@+Sc|!+Vx-#hU)0rd!`e^~h<#?SbSrG#*W+)aZ0;+IU6sNVGhb+HbCHoKm8Wml>r(OCELfvr9vLU$sN5FLV$}^fdUt<Vc$WNlJPsr5F^|XOgco^AXyB+3Ise{B^5UXX41lbgR3>Rfd4)TstS>Ns*Rgiwy4|Xt-1;01PS{fv@2%j*54idBm!5TElooEGrhAE+n#frUMO>=QijHfuVwK@TQ|WkVZVRi<};8Hc1XMLagQb?b}cF4cB~}&!^~QupUOHXn^OW=eU<kKsP5pUz6}y!fZwhyic%KTtM$6GtC?ha;zbKighVe1SDnzl`{K}I)1+D9ER4McRbW%iC0I*0l+)`eSXK=(VQ^Gr8iZ}g81s~c?n%aDq&HEWnAN4uWpR3ox;bF)Y6Rx<@)R3psntqb{ob<bg0b5G2W3<ZMkDB&e{i+(`Uwlf`VGMtjtj_a0lnCdY*X5chegd1g<<XO~szDf8ycY@t(rx!8?*ura!Z18RZkKr)|Cq2?1Z312pxXSTNUqLK~JBT1ygZxx8PO3$N<sE@9H!^p80RKy!d0pb}W*E^&lF?Iou=QeTle4oibq^y=c*h&=t>Z2Eh<7~(uei|wPYqY<?PHK6tp&znSq5ru8OOSi1Vh_$N$$<%}9w7~g%;H^!rtm-Ug2w9fq0DV|t5<8iMZg%Vlq9k=<=+vM!P2<thv%#v%214z~DMpAXMF6Y{meCZWlB=zHA?!br5o*vITZ4a;I5UtlUJWe#M8i_}y5r$jfgRS6YLts*;q+z-^`}<C5$q{fqS7h|5|~c~Ye`vXGWsvYXJ=MD4|FT?I%u2b0jvWrU!c4WA9E}i{jX#&Wkk{)?NLrb6*sFa>r)dkNdj&;$v{RGwl0Vl%&FSD6_NBSleGg(p^v|PhEbAvNI|YAH*?(bv`|)Zzh6qS2n2qJjSkG_Zq2p%dm24Ga_|Kdy#_e){6On*JzO$~tpAYMY`4gr^I<IJ9uH)fa^-`}rqL$JL`m{)G#L`J2{#||%~hiS??h%xV@&?%oTy9RwgW3XLIblKk?F1i^Fo}=$r{Q7dw`m@hV~FDDtO~{%@aTj8OaLiPr;wJ3!()+waNr__V7V%$NH8Ns7N5{MULrJoIr({VghyLd}5=d9p3oSQ}H!#_t&&^RV#z^kbi`79-BSN#94V^qH~4^GmdEV40m<dv{V+@Z|{245=zREWh?_(_lrRlHm+e$4?6po)u?7~THR9jjW>a*-P2RWauD)=>|y_R-iIL*+J{cfPOe&~-nl!te!KSqT23n9gGRle(Q$+WD=ujUItj_iihnqV+0$_TcldXC*JZ@E3CF9bevhURrrd@+omTKi$g1+5os159SV@R4e$cB7(`N2eZn)l;&Uj!3E=Ds$ppE=rVjzE^<uEK6aRs)*&iFxH5ONSAOz<-Y!w9XGYe#w@D*CWgB!Ayc#@8fWeJwr|>)J+%CR`w4*C=HpFIuf|$>D=5WLKW~G9-yJ03<*X&4GasbHGkpyg@$0KM99M@niXZ&dxcwFW_sL=`Z#=TkS3XgTGd?bHT}-*$Fg`VjLPNLR=c5#+w7#Mss`djb@XUPdQkp3F2O%aic=<vvLGOEYs{Wcj$>VBx%-pDvmpuv3=ikJmuM`brwCU+QLrTjY?cKQ1&GdbeYQB*>YTVPZz@Tr;E%BV#v&ek9tIYh_9cjUj~zN=1g?9+g+wL=fb`KNH&Txl0Lk<(RarL0}SPmMp$JF1aKh12U$h2)HBv!f`kIjiOpigcM-I0MYS2_q{H_&F1+GDac=!0Uo8d!JX_(zIXP0g3T<Ip4i3AR9ePC5;~kEgnW0I}OU-;Y#OTb%$nTV!8wI;Qt_SI`vh_({9buC-97y8;?mUesOxoY+%M^z|$jo=AWB(+*&iB}wu|Q9P{1O+|F*8-yO3WCyM&R^zt7d((a2%;Rv1vVg+;gm3xTt*~-K&*6T-43g=M+o>PwN(dKycwYF?3$66}SOdz+KJLLsMAv9@N$ma}w<eSbqpZOtVPj9CeI5W&s65_{9~^VT;foDB{z<H<S7Gj1Bd;z-$vI?UM5WUoN5`GK(@*!|zf8Y%`tr)R4eBp1v@If@ho_B@Qd-S-pm7^a9DXe5Gc9Qkq9?Iz5X%^{H0VQ42ZALGGD_9CX^R_@+R%Jpn+Wp+vd=kqKimNvVHc1by&Z5zxA_Q@2z2vY)7wPeSh}Xx2^xvUjD%ItEc9B&Hr%xFoB=?O6+Afp=_EZy<t_82dR6QL^^TJ_Wq;C_B?F3!~y#_k{nw?YAyCc-yloaooishY4pFQ5)}JoC#j|14$~V8sDz#p8Hauo6Wb(LrV^KejQi-qG^`5M>E!vh1tdYtJ-_}$qS(%hM&1M8|(U!;NJJp)fAP-h;0@r`0VK7kW`+m?%0dJS87w&m-P~{$tcm&AISxYe>NNa;c^)&*rm0@I!M4$G1!%^qNd|Mn$Hdcx}?p%7!z|LKLHMcqpVB?kQmeGY&qrbGGH$YQNg@!G{><xE9^}+PBq5ppN~zg>emdjl1m%1xe;^Y=+M*-^_V!%V0z+D8aTt4v4Nsob*K5&Aj8}QH#TVby`}z-%bXU&l7fDYc@dF*X-{<*2}v}ZeU{y$9#=rz`n|{h#&FnfxT1{%)TI-TbTTr2CyxF3OigzWc>YFXiKgtW^Eq-iFF?AC4NMj9knz5p1%FTaOE!4C5YG4v#9T(m^JnL@lL|1Tck~dE%_C0-Th#7TJt7Lzvpx6~d}c@0UTfBAJ;%9y4X(NwUvnp3;xo>?(z@e5$EZE%q4AAxFn{ylnQgbG;bOPK(RfZFe0i+WVKOrzT8W@OTmT<psHCtw?b3|0TRzrcQ=LLFR?m`E=YU|Hf~)0p7j`y}+<DHV;HGBUoJ6zK%w8r|nq=_pg5&r>2B{kn@PrB2kHle;X28PK3<*0ZTx>PrFC<8+*|^n(sDo%YRP)k)Wa-}F(|0kmQDDe8IhbZ{;PVQhWS+NWlE-rq(xPG!P1P5iBpS9O-Y5RGwM=Kn+k|CQ7D#mSn&`QT7)Uq)8|olErb@S`fNvWn(*l^3ll+?jCB+m-4;m$-sU_IlDF)srQZI(mio!T(BjzJWo&c>z?WsYcY_k}Z-zDZW-S(}=Nx%y|)V3tLUtq4NaO24?5|@+R^Mw3K>LW-$Yj4mrOn?5i%7NNSmc9|LLbzSulD=^<NNxY+TZmjmH&BRL9*0zE+y;j;VNK9I+b9jUs-@}bN@O(AVkT8fW^~_6Ha0xieCL?F>UtN-0>j*oa|3@(90}o__yaefOnwE8NypGMCa7+_JI8nVH5{TAzVW3usxZm+E(;iuLSi0cuw_3gYye0@h7huEGbuwNxAJymvg{z?#H$$Pef))~M<1EsEm~Qm7f5}LN*~5n)<H8Sbd#ne2;B_hWuD4J>2R80j>&KLiTI*=`;mRi{`qA?JfTTe^;^!OH42Ov-j3y(BK}Ml;W#`*y^5y4&KK&oEqO(SMRVNn%YQ_Z(9gSkyo`m>8!4^X#keD}yqQir7QJcSC;Gm^US@Y2hAhF1Y?!UaOmSagq9ZJ2CR(h|fnTK?J_k)ABE|@hV4iclosE7>*>5Dj@nMtGt#j{x91#8XeJFB4PjG<cpf*CzS=EBiTFi5PV6HNl50lNId`H*vG;c6PO-QM)&UP^g$~?%1$beg8+TNO0b8(RFkksn7u?3tg;&{6VN;2JOQ0Re<GO{}+Lp|^%<{CVhHuvty&2eqa)2uBOxfcwKh8zut=bpop=PR101&A+Nu9HGVKuQo`2O2898`Q7cMH01zwG(SaSD)Y{UW=A(Up?+{N*8s@J*m)g2w9>4yzHGu61pJ=(~>?grQM}4TC>N@GIPZ7#m$h9!eP*%K1^s*x4`#vl$0z==~2To9!h@6poHv`(M%=r#!r7Z(<!LpSH08E&Mt>aT?h*@p{&NjR_C<|-4zbqwg*iWCF(C=2<}CS;jT73^HYS6XAkNUaY6h<5#j#kh8Ed)x-=xWeci%48vam|CJGKJMR2f}c9QdRq&uq*s=6S=<U}Ex!s2@|uj67SN~g|D?&`9e+@wU_c80Prr2nnm_Ccvhx9Ek};V(A{-gb#-i?i$EXTa7nSe~Ek8N%%XQ02C^Tg4~q4`}Ezfxb=_qd24M?xdJ@C4NH`$tnkz;v`wONCy|riMirx8C{dr;bfgK1)8eCBLM(JCo*H%QY>nMa&(c(6wsPZU=S*+Wnri6o9ma;HcgM|kKTkb_+(iRmH3Hk5C&%ia<eB=SuFgHVDEfkM6-zn2d)$_x{R|Bty9BHO@3lFglgzHhN>GcuV$M#h01R4T-&5lFkz)iA>-)9;;rC(rmj%hK(Tv<8}cn3jc<c?LAqHuH)~q~{JtR6%mZ1p#CX0kTlN%>V!PjV6kIx^cju*Q{sZTALkG0=G4Q^a4Ltx>h;T3UEP+Wmq1#Pi9;pb@ymb<><T<pUv`k6)v;`j5FHm^wU2`ogeWxgHFl+z6Md#Ej5JEG&u2p}AB>t;#=`VIFWDi{r&1h!o_G}9JR1QhS9QyfEE1J@|7oP~yT`TG)VX*SEMN*Q*I3d7<fX7pJG2aiM<22}5WI^M+;>cU_CU+?+1xx_q&nncf(Q(P1+>gQTHCyy!hOuxO!x6u;Z4YBLt`_wMq`G$f@YF8J2|}8!8iCO@!~`^AdBSEDhKn@89e9HyI$w1*VH28xgI%(1MA3=D;aFmgtizik(Bbcw)s9-W!bB%EqhwPK`+f|hN};O`Z~n5CUz@O<cWzz|sKfo9Yyi2xLLi%v{3+4M>kL2V^pj>C`+<w}T9Hd1w}i{e4mJ1ClEj|P@fGGl#YJ8X6Qo^FGhzTb3v#mv<K9YB4xjIz=Y0OM8Qr)J0-~jkV8)M=qvS9q<hbipcMt*_$T?UOdL-O-COG7)!No$K%RU$dkUHhu<jKa_myb*Je{;C)#b&a{Kin3%$%7L8cnWO;3&R11c=;M^kza7OFr^-kicuaxWn}aKV+z8s0u@_;QrLHA!(vPE6;j1Gp}Zn(Tg6LJ_JgEY<BnJizH3uxv{6hxdPgZT&c=XF7KXwMoQ#DtY=zeYs!s#U5V<n9H1X^)62BX9xk1c(2T=IB-Gee|YH2x4vKT#0he;v4)cSl18YQ*B{ze<M>VDp(z7(oe1X2gay`t(*Mjf$|pp_eAZS(=bj~cZgWDBzFATiW|jjc;goN~i^$S7OZ(*^8Fzzhro!}nNr&3lw2la-t<-HkE~)K*;e(e4c-bUP82oUSFlICtnfTJUuK7qa0|nci0WN#FnTJ?Fks1>*aUL?dueiM*>E)6}V;Ur7Vv`rdvJeIqe&Bt}0sTv7q}wo>DJKitFa^3KfNJcEuho6~bs`#j9CqmQTMj!&8%85kN8_Fp}OHVzB#c_P?nvxBNg3!!;OJmfo8OLpV?Ka!q4#Cv>S4};065Sdv=iOO3I8O#AawmD-E2i_|4L8Ca7n(coVL<iTogbhl*J?TuO*Iq1&O3LaoExgb>c!!*Ub%qj&Np-RLMV37HnUFQVD=PXmPnQQXO;G_Q?RO9E%}a9)ecp#<fE&Y5e;W&EL~jrBRlL#i4wiYYAqn`5#YMFSnK_45g;O>`Z|?@A!}_t6pxnOtx2sIh?GuNJB{H*^Dzqh!ARzYw{vF<y=(2qQlMLAJ(prlkZOu)4U*JuE1-;i%F$B~n0x%4<Jj_r_^pP5dyLE3s1c(Oc-r2!hS>)qGA;i80oOW7-D-S{}&+Mm*Oni{3Qt=OC?oKd3*Jo#%W6h_#Y>gyARo|8=mP0^|rh@5}P!tTbL87Yn0JEziTAmG-uqKy=2r@Ut=T$pZG*;v4rW39NA>^Rx=Lh%PCXP}F5sIR{=-4xKhqBLP8CnuOGet|%ZmC`^BFhC17z{!vunh3&Eob&4C}jCE%lIWb3Mb|Tj-wE|FXC-~({U+=i&@6R<!LZzmNtrRtG*n&C+-=TZjB|KLy7F`j7nnR^_$Y6*f5z)1-U2tZ^`0Zkpl<PMW1B|<NmT|VM~7jEHJW^*OCI^kU|AL2sTQ|cv?<1Ij@6cqblp&d7U-}|IM7dk^KeT-5q!8Lzgc1_?acN_s}hIoGZ<@^0T8d8<Ksx2DLH?k{Ml&;_}h0V69Bm7X9KUa{Htr*7)D4PzrWhc$4Tr)pK8GL&yPAa(%0<f{#f+qh5=q8K*UpM0e8}-0VEgWxnF|swPpxq&lybwpn+Q`sZd8=Z^v8K9RkaQ~k#W0svow(uE%s$simLaGywu<@Y?JbiK{;Aj53<NXFY+k=10*Y0r+ytTe(>B@fIoR$KZc|MMwOE+5BL=iv4{GBL!H%E@QIYr!3;4p2^LaTnIp??HOk&BF}!l#ycV9`<+o=Q3iHXK5N=B6Zsvp+~!(e}NLQhzYSvp?6r)3b^nY0WcUzKbN*tL1%6WLYda?B)c@Rm%YmWjc#E#b?lB>JmPiUi8sI#w0nvPwW+_IQIS4|mt%)u)f9Y<+!2>O>;0Ctj>|j*u?+S;9%-WXqMelHcOYJ~?Yh>+%8XosMFe+Z^48<4hPt1%aNgvQou0OjBjk+31q7?Cg4=%uunhOZKafPq-HpmIF^_hhB9vtmWp=_Gy<MTiXxM6IJD%^Nsm=L7uCX20dN(%%V@at@dJ{lE`5e|S29p}l!aCf*=v%eb07hk5TT4*sT}=99mN0!@cILbe96I|RoCvu&&{i(anmdMCUGfl!b+1e!su6?bkZ!ZhoTtn-|MlbH1coQ%ByK9gBUFdP=Z}bfXxNP&9&lFbZkXu*k?$FcL2_X_JDQx7Afjl9Ezc2N(VTI86p7U&7#%BASOXwhv~f#sRat`JCL=+3`9~qE^<|Al1HL|#W!g}l&?TNTLmT+`VRv#Pt@gBG@76&#@#oK6vGZT*0Y=!5kKh{x=Z$%;gAAPmpl~Dmk#8#i1wiT@^23&*+LVUXS#9e8>#{OEu0tHN@s1^1?^+D<XoZ+1v=*6yQce$?g>Qe^6Yi;i^T!6rs>dy!n`zocKOZe7#L;qkm`s4DHFpyOZ+>LVRqhHWJE<aF*+ZxiPY)<(>~{x^0$FVas1ck8f*Ha}n=6W)%q0DgBT-0jEmiz9!qq^H4OXpaw!>%Dhgdo9=~suAN7i61PsaKN+XICW6j6!r9hmCC4XH)VO=R(3PhA0%xr>e*q1f!2MpaBgq^^w_NTw%}gd80O!Z8Sdcs{lqY$?xWnlgY#!=rSp!!q<Sa<!Otl)tYO>-G`^v=Up3^U(t{T__a>4mdmusQvd6kJRah(0*H6=Qj?qKG$a!D{J+oBXNarLMyz$91$xXA=B0Ey+$iG4-F8*a`gIrjb$tPfxEuqgBEHw2Am12UM%&>zi@IU@R5t#Lj%jy;6{3`$YojtW0E$BWlQm8?hWve(J&a`i$!qz#3)J}bTFMa6QIs*?Z1_WY^Ys0)GRU+2w`l324X7{iqr~alnj(pc+#GjQUF!&@8`7$APQwO+=)B3;>22oh&Zxvo;${JcC9etkVyhBONMz>q1BO|RWysdYJmoq-_dkAym%5+E?mIg<C@;kH5QQXlvR((`Wh7Awg%sxQ~CL31Yjx=5He|yEhQn&C3FpIn<e5J%%G~3_pVJgpINA93QP8Ss2F=gi7;yI<HM#gC~}glQXv8NC4qb5AqIxs1iP~SXLr1n(C>nIkY<OQvvv{ZF$E@f5x5v9^2=}ZGLk6>M=2JgBuBsM9^PUsH4vR9+BE1RLBc_JesEXos{?dQ!idk^X}<MZdfyau+WLgLj2_$$TIIZ%xOA`XY<g|D5<{{(z`!Oekp+EtvYkfc80~HwA8ei3Krb;PQP*eaxsF0ccBW8*zb-K4(4A;-2Tv1$?gg4KQb4~Xc(p)t&cWut<gx<3Ic4tSvdUl7Udyn7raEdNaLDwhhszbpg4=T&1OS-3AuZ%~Qg+T9GrGImg87lMfdgIoaz0&@oZeOlxdI5r!S?_FLQV$4wu(tqGk8GZMLY<}b%2KjnnQQ!qPPt{)-rsG@~Vn883<h%W|@<cvczvm_gkxNFSJhN3;_@#V(b7xQBfk3zIMo8yKSe!KQV`|VSpJn#6cZ6_*CsUxXtwomCU0Pv$d7Fx5i~aIQJsBW6Z$-X-|M5nD(?h)K93XCbn;448(+xl&VZi7M+k*ycofqq~dy5ExBL+PlM|t=%Tk<H%4wYIB(~|0G9UHYsW&9I)l>H51{Kk^n51+bsnY19$=ZzUFj`u@t#+CwF+0O?0U`n%`bfBM4lo=qI~P{&}6PqkK(CY{gLSuVPyZUQVYkNeLw5AhvQ$x;<<#DXRW!y_TS@>x`FuBF~ptHNX0-F^u>n3Cqgmh1d!y&s2q8#(7(WPsJuzNehgZsWKnt+)t0~64^)3gMWY&RBV45*=o<L+d0k7eL3@#u`3+>-AW=elxmsYLPWxoUY}xXZIjv9gqbb2%8~^Ae&_xLyHbyL)sWUcN%DSB2AReo<oKaVZO#5XSa<I&eEKDI*lvme}PCV>D?){KrJ{_a2@32(Ja`)71aSeI8Z^ootA_;Mck%zIh7V&24M2X{ZQzH$FwmU|0Fot<}9Nc`n=D&I2wx76Ln1Hz#e;VB@EnK}B(UT??f)vR_6Jdrq{f7F(kbzR-vbho&R9ki*(Sm!)fq5sgVvk3b@IMJTZC=jPTs146UD(XFwUD6I%(3YzWB%}FLg88@3CpA4)4}L?9J06_N%^B|-@W+Zt(?4yl?^MHRLr1>#W6755>;^SEphP@_p=6m#|Hf&@EHxc*zVxQZB1Eb(hNo0Gpm>6z5d=Q4Uaqu%ntqEnRpeVRByW$Ri+WNz13o|#D$8OxrVini4-;al{Ae+R?ItpgXMH*fO!jQ7&>3iRH_CCr2MSsD%GCMxdEAdpao-8zg-#wQ-MpqXDF%6WK2I+gAaE3KZ{Sn3G|;{epzq@z^N632fg-3FM0#eCW9fMw#l4V@1vC)v|}#}yL=F9hs3!rx^s%DVk^@`L!Scpd2e*s#M&TZyHWi_bZn_?cWEWg+zXpBmpUbQ6ZKO0Ra8;nWdC@f@_bJ?SvGAHv1C5!*s5MNQ)ARa-}#(^REqAzE=96TI~Txv{#k#qxXg+{k&tFLKM*jBdWi+lKP4?pEdO-MO#M88uA~jq6=Z*k@RsH3_|V%+$P^!qmjK*WS5d#Vr}K_xz&{{nZL7&OJMhb(*D#-tj(tx!WbdZ{ORfsCf<ruMh5Rl}Ko<Qr4j<l0SRyl3Q00_o7?YxRURtt}TQE`6z-s^|@8;kHP0tR76Hajos%JIR-c+w(^x&g1t-PB4@F8J*Q3(;ERkwm!c7l%pqT^6Xlcl`_Ww}Vqa+Oi}>ErGON$<q1SfWO;GTZ|mgF_zD9%?wXapa4@^D<B10={7FjO6wkt+xDREc8CLAH`<Vq(tjOKUDV)Hd9>l$i8&xtZPmrI$eWIKh+%mIxx!^-noE?GGQe#W}nQoQM2jcy4sU!jbRH>1?+e!P@M4~081p6Jzm4(P~16t<>)YWU!3D>Ubslw{|1#!t9DDWxcj7rD!shXTtF~97{*G5R)~k8^r_iX?7YQypa2dem<r0$U|zh>G>UCUo>>>IM?I^8P?m4WS#a`$x2K&dN?UBn?8|z$ZesK30rX+g!9yoaBKn=6U~xWdR$;>^*o?+Z=|EatRV~{JDEIMKdM5Te2}#nucH3U_nb3z98_aE)PR^bpf_P?b!(}EJ2%j*SB-#ThDN6gvrb(KRp0DYG>Y#Gk1eg!%JWiY`m_cAr`f;om)g(zwn5D%0ad>ilR4JmE3i+@qfDL$Hx;If9R*Yb=r!YT7gcS1$-5zOQ{u1!<WQ;QsZhXaEpgi%wU<I4x8f)=ADbA>|_~Hj3aFEJW$56lX$WtkL)#t2x+aT0jR|1ktl64l-^3$Z~4KZS2HIR-}-(5AmE($Y$29`p?T-GkxxYWUd0uU<3s73NHEhx>iyu&(%pVDWvuWO1e>k&;5QS_v9xaK3`(Vo0L{H3xxW_^S=$NycRn<fy#=_JVNX5bv;)s+OyVeh_z)X-Jg6B~F$wa=B<)gQ){g2DN=@t8W%>?kb!Dv>F)#I><FKnYJl^^2gYHXZY2p<)JwLg>ykz=GvabI5nb^7%h8>I4e+tzSljzLm^KF(o*Avq5_L-c6jmT5|+s4o;anYysE3QCyumjsY|7-K|ojK8!n!Xj$h7iB%j|dHZufufrRoaQ4xg_KImuUSUr3(vAk9-&vUOwTxXdZ4qFNrlD(T$}4b<*D3dRd%@489qh^lKz*f3s-V1VZc=vb&+N>SKXaOdDg&`hCU4P?34lzfbCO7)JUPKfXbI=vU%m~QMW{lRayxCrp(LY8n%NpNq)j3PUYyo|o*jh`K+Hc%^Eim)pOvh}`lle9rtSLt#KD3?SNY;Ahh<CY28qZp`m)Hp<<_1oqh&P}pvHy|`Xgkb9BFhHqm^})%)dSg)_D4f*3xM~OJxCjg&J0c&^Otrf;=H9m8K=5J2@~-%&SFP&Kn-ay2>)@98NCgRf-j%UzhY7Z2aeZcg^!DXE5?M0k^wPZ!|mxxqx7a%gIY9zy9FgnfJi@NgvRRT~3B^msY<D=y3xe*zcQr@!aG$|NN|$zEHphsKy;A?)eoF$wX5xZO~0(`oN5k{ra?tNUoqIfbW-({634q>){4$1iLYB!t6uuaQgv;xf!AKy5s=muh92kj49+Tv?zX`<|OqmMVGI%s`}EX$eDYU6kGVJUEhn!&)k_ZlTa6{{Z~tSZg1SkzZ)Xzux)rj))Xyk5PoJuL}YZt?xTWgIzq`sgsh(6NT8KOhRf=aVNQAvEBh`H+Jr9+%#WWm9uJSri(iOUsqr^UuY?0EI~5iHka)}R=$17&@a~+;?IK^O>MQvo7SwOt-OAi=8^o7;MuIUkgC>#i?G1Nm6$cp<?9xyT-5lL>r!(Y@CHrrzzsWdZ-vs*Z+dI)kG(;$ruAUPj>W;Lkv5x(|U&Fz2=IoFR9guyq{aCbhOVCjYOa;t}Y<#A}i754+3`5(Mbv?}MMt%4M9d<C8RigaH2m>_v9QtxL7M#GRLns8qn5T3x7e$#;HRr2A$%`3%T3iP@lyNT^NvLN-CKg+S^+uI480J*>Xs}-cZ?@n<D{F(}zTc~K>kV(Dz+-uR9*XQimr9~Kv<}G0<{W8KjUJ#weFQ^ReP#79&ja-Gta7dUO>5d&{G6TdVprVhH>yOqP=u;J0S@}ibt)5DcWCoNANfb37IwwY?4Z+X2;^wo**^P5U9cs%URC5|6J*)(%yr3iNN0FD^!>I5vgjb(n}(OD=EMsm1eo0sAZ_ndd$3Cf-beaR=|GPCUr=Z8NK<1Dqo1O1CqvUzfx2sn?muBg0pZ+|rb)rz`k*z=<IG@_5u?q8i<*E6wr~2jXv7_6A5~o=4Sc(oASYvBRT_Cb)<E)ke%<>2r5=$nNB&}x6cB{!KB&M7!BRP4p(NH#xDAZuu&1|OTNO{cK@-GI-(<KmZm=eT6aP7+=60B|7c@=Y#)5v}jvZG2lTi6?_|g6+tY(6wF5BokETku~1)|y3+211LTVm#TGtzBUD1AQH)|ZyNXX934pJ8I0N>)Zm{A)L0W+=2Lm1kZe`beMUFV>Y?{(CwQtpVNc>q#<>DW>{K%^*lUd__L!CS_X4!=Q%E9_w%%G9<78Gz;0oUI~VFTp2T)go;UVe<Vg3#%g+5O}6)fKkL?ki5D-F2c!J~EJqS|U`n8|fEa)LX2K~jI|(MO2~kKWCkIOd7h)@{=veLMwc%8)qS&D;UY>f~29kI#cCc8mr>{ZaHnl=&&4@Ylp-5DYHPkXR2Bw~KSyb+#c60}lHxiz#rguto2`R6U{g!iOokb?%P7+jYXgt_eIPr@W9~#oc+Wpn(xhNk_)c@q~<;D^Naxm$+Z~w0&5E0%F9a|jx57<^%UJ;;RWdL5B8n0dIi%ZiV4CvD9EWg(C+w7;&j$BH==#$NZX$}1E-<3sD7fcGqz$aCrSKs0MryhkKu)WOjpnpF#ZyFZscj)!^3kQ;VfeDLb7+Km^sI2K8O#;#pwJYs84Ek-`KUJNY=Dj)z$6K;piNt42;qds5#!zYehzJ&lK@MpvLasdd8^G2%2!E2A`Az&>sm}(dX5(x;Qmw?@57_UWu{~9G;3W@*#vfO+mw8LM*YR+9S%&SOl-h@6UoYf4Z3;SUQVdEcq9!kw1e~Pha@dD0m$m`+8)6P8Gr2=2!2cb$o8y<BYT_t?0BN=lL-oSNSnZCndK;23pEfOv+adl4GU^}D_0Zc8j_A0@QUdc4C(*gVH{q`7{2%LRYP?D|Mv9D|JB{rLkrUhRkdIxo(wpA~9qLt`^x6N8rWBthC`W7!;~Rxx7PNHf-U&Agz;0le5I3v^!Hca5jsto%6y^GEtexpf55xSYQH4F}T@&I@6O3)Kz<*q9fL@&{)%zh$rPgfBx<_OOCb9;t8q(xdMd#K-nuUd$vFa5@Y+WJjv<GWO+2&Z(r{5*qc%0eI7(ORwq31iy2QXUBxZr$yR1Z{1J^}e<s0cDsNv!8|fn_%f_mQG9xllDQLo_<(x(t}E9>0o_<fkVG!`BnggN_*e12$ZpCHMy_-Y3r{vP~D|#V;#$md8q|?EjFu9j8N~HZ;$<s*SxYf$9P@bDC*QgR-n5dR$Te8_nOz7L`HTG^I!yZEk>Tbp(&<;b1$wc^pb^zM1a+;?C}<Jt$(Lm(M)#KEMV7CfrZq6!FbB?u{R{_=vFF;aXN&gpRt5W@kl-UN;JGD4O=)Hz-z4P+ux#NAf|L)l(HgKhA*Sig9BF(T>n~X)Iv?Y#MTIrmR%Yp|GrHnY8B;J=DtqE9Wh=Gos({!QkoOs;b_NTuuWcJQpm9@`zZ;o&Yt|08LDzb=1*^_1TjfT4NfjO_A!}Y4#*N$59JH7zn-+-=@qgT%Sf=pc$#Eogu4Dokr=RzBa<3TPa=!o;=`tjh(SWNic>8r=!dm)oC0uA5fW<`BQuZ8G(dQzC2dxg_5-Mxe<=cAcCkLMjhzimkR^s?>8gjj5TP29UZUI;Q4hZwg_xwzPqQQ^cF$mPn03GShq+HC3&$_p3MLTXx3|T50XtTvNR_yv+c6W4Bh}93&G$7YS51TRGd5}G86Vch<~i!ZW;`K76O6gIi(SkK#_Qu@)cq9LHGA0DD?@gnNaM;B#k8GN7F2im*xc3N5dVgzt<QB-HqH(gfj_uDglwOS3Cm1Y(PKZze`?eAY|{W#~qV>#00N+UE#2S*?A`3gtRL%?U~VNOJV!pMS6`N1j2oxlhX0Y<3)*OY2!V8RgU+gC0iNu=7JLP+>My$aQ(xF62YX;b1wR$eJ+tj^jdq@7|+4>t^^rq^ZD8Y<K+GnaLGb3&qZHOtt8GK_o@)Nw3^n3z^nu!OAsfn2os>xMOLUGMz2HXS-!{0qn8S{s0a__NPQ;u$Z?MmY|aGds-D8yFwto2i7`KjmPERIc?qQIFWh(ur(!CK%z(;|8HkM`=n5;Bqx%mAi6IDH-aTg4oe+l`tn<g5LZB^}AruQjWRGeHGixo-p~I8{;^;?2RFi=5jR0x=ynPuhh4qw^l0uzHEkoSZ9nH?RQQO%etR__>|8aSP=}j{$oH)(%Z8oe(f|J)K<73vouzb?V2pi3ajq&2REl?A<86pdt;HBTDa6k3l)TvZfM>CxJcv$jUrq(;yq6SJhRKu|@GXx~NRXiI+>rju-Gw7fkZ{RL8c1uIqcr`=%W$GrCSO-$-83)4+0h=D3<t9XO4DrVndvs2bFy-X+kQ-N$Gf^ph40{}MNdIlhg@t5mM2P5A2WDWP%oWc4X4VGg5wfdqQFXn4uFh)I6;)vqHPzq;ZLVOuJPlC>NBA4GT)W)Yc1EZ-*g~6<0_0AMBfG5jl|*9lmjVf_ADe?JQ=sp)%?aPpmpv|nWJa5d{i4k&FU(M7{%kHdB1%*u*QaK4>%cj@4ae9B>w_aJ<5%@Bo713B)~LGfKXMBLOb}~TcJBS~|A);1zoI8xezGSVPpGExo<3}D`VmgSy57b1S|3fp9;gN&Tx2hbCxbo2=o64J5@xvwM?=RS7@o<zaILAx7K-!n-ao8*e}xFMb$K`znfB?>1Rmb0d3SWfyD4M5J64LEv3ABgR%bn0GN-22sSQNu*Bu)7O|MC4vRb2%sCG(-V*~=d#Xhr!9cul#L5qDjDvJ5%t}?dyE#{2O0Ns|8004Uq%#0tY92ijTT*uHO;=t4;=DN(b^IZN)PuT7(^#+#Anx{k-cN3KEsqz15AR$a0@GT#;-@*X$Tc45cIdmeTa1UE-PCN+SHFzA+4B!$qWQu%*io3~T%6XL=2~)L}gvG`tAITnYxdjJ<ZR|(8L=W`<nW=06s{T)-8&SA0O0?fjf{2mqBcl90SGy`0=uSTG%3f8f#d3#XaFJq!TJ;*EG;lhu84g4=<A&4V!9vMrs%smO(=ZJ=r2FM~#VU5qh({AAnVZu#=ewE$oyVMU(;|u20mF-FbV2$NWtBbveOrizglgzTg8E;IqVSOx?g1oYuVY4d#HB;TC1D=GOdN=Yf4xwZtX^I<jDl+B#H8W*hru53lEYHJ9N;~Q4t=~IPer_;tfjK&o8krr?Dv^vL?YYQmw1Z7g};?`9)%apG8f-Ybs!{-qL%q1T*_){eLLU86ShMOgN4mqPenYA@F<2Tg<PC;FN%%V@OML;ytnwuf~T7lp|Tr|TY#P$E)CvTVdu1kFq2>4>J&-0!E=50h&fsn=s-Mt_mUM<Rm1lJ9Oj5a(MC8#_yxLuR;)!#Az2_RYz?w+NF^ecgura)Vds3<!#gEG9h>b;Wtn%#NTX}5;V>I(5J?|0AU6wt9Y_fNjo*qw>kD~+q<_SzA(Jz+k}mOz*Y6f9M`foSP(pnz3PF?A965#MzoQ!`91`Of%fjS;vB-!V1@b~+boYMEqVD>NDhdS$m>ri*{*hGD3fne8K<MbW0@6291STwn@<bIxQEvcR_BX&~k_ho7q+ww$42077(H1BI;L7lb93x;TvuU_YNADq)#hWM0nYVC!$kkVN{Kir{P1TSd)MVkEi*_S+l;>AoZbYakmdqqD7s9j$owaw(SH&nq=oqt`e=%e2Yzw<Gre^}23=v>{Sc;B>aftg~GK|#u1v6NO=)@CeMZdHmsRz_!669!>+nI6sro@D*VXcNW!i1V42-QI}YyUrZ{AO#@)ev~t_)BOtx#3I$BKNY5@K(K!LK=PqAarj)Df9^d)2~+Hr5_pHxtIq6E3YxU3joPXpxZ2d5x|?~8M`?oEmN>EB$_UFlrS%=c2R^C%>^kkVn*uB9zi^&J3QLJRWKq}eU*WkM{Q#7XR%!6k06q|YQT}P!pDnML|_22?0^FdKxeM2Mu|P2N7<1JzRas@-jlcUW%q&y{h=DpmD^|v<whU6vk&#CO0v_s3A1Np<`!H%6sx45Wjc({q%I>YQK&t-DJf}&MHP20zGxX!35H4Ko?X+O5v-tFrHc)eQVm5^O<k;MxnpXuxKytu_Lf-H$%@<$ER%K}s}k>6Vk0SX2c?1aX&1h=H8|AyJ2|xsR%=s3!MObg`mB;A3!=4gZ;T*<RRIl8Pt96fjyLVuHNYZF2PBLIHMi5SU3W@N-ez8honXMFA#+a0tF7?`1@Aa<+Qr3KkR6x`ssuP@+b9vtICkF7W1|tvO}QdP&9~l#<t`9iVObyBQhGP%MPP6e>j5+D|LLQuKN*(l1f_Q8&v|s1n*OqJMsp*w$<XS5-7>Z7MQjIHn2H_uS{HHqyHOl1;JHK$PY+wR{=!f|G<?Y+EG`x{pYM~@cN(Aw^#!&Dnx{Bl$EC_RC_|5-I-3dzoktm_%37ttr!8T2^x>yMLycTy{RyX8Fu|^316lyi4w;4n*dm^4b+SERWFmqsS+FVW54V2<7R}IKHU8tRDx6dOEeZ!{Ml+KctH|i;DC_W@D^DWcvKR?)P*4T_>)%GvmU^m|M$3m~KdS_EAL3v&t|h(a!jSo#>Rh7gAV@x&NjcBR|M@+u(L{^%#9~8}z5iQ49g(qh@NO%zI5AuHH2m*+{Prvz{fo}!oeBM`ztR98^cax6RrGg*Yfl;@sH-$&AMGF)=rV=ilngbI==<w6M#h7O?ll?%=xB%~#}RyHIoWgJ)55Iyr}~%J7rw*erqX9%%nbJg1o)N+>qc3I7qWnSXFQ8lq6djV)}oPu+ah4RtV?7v&Bik)j)F<zWy1Kz^i+8j+_xG~;R@UHyRh>OT*$zvDNIg32d(7f6RibyAOjNCsg%bk!iZuA^TO7cEmF)b{vTUIw|V(yV%uBDd?MV0PD%;g5XD|KEyB+BS|de(?)<USCqc+vCYD3wFo(C)a9OJ3GYYRQx+ZfSma6N^QlHFHsdc42oi$s^U)vN`q`8_UaF0ZNg8{0bKklrWnFHYSyui(je|-97^yg?dghySlhEe34DrOZ)SC!z@SJG>b2Dp4Bsp(!~bMd^IE`(HOt+Jbm$_G6jL}cmIYl1A2Lv|C!+?d~g<sv+-91-yRO3Ist7u$1mb1`jz+4ZmJ0!W51O=W9sQ^w7-rsxRxz-et6JuR8tWDNK<@%ZvRPgJjW&WA(p`wn5tL{T&EjZfF~>?qT)&2cHc3^VFM=epf+?S{yQ$i$aNPi-oiEE2ZALKZ8pGvyx>8%|nPLk23eI+1+q9gC_fQ-G_Q<}=cV*d;2E^XbQpShiW{^7aV9yAg<~)e&oct=~886(}{1RX_~*^GaOuh2ZD4Ks9>^<}l_)Nfur4@|8|W@~I^lC(0UWCPY;Qe{sYy=>(eC=`n_*%~@e*A2zW462pOc{K%>@#sLxSR!`90@EZY_V#TwA%4l=RvgkuoN7GcSA#Fm-$YKf$1g!~Ds9+^OQe{{hlS(f6V3|p1posS^)B2AR%m3S!LG$Q2Cv+A?OO@?*FO3N;qibz77>rMmxD{#kpEiw0G@r--GRW_yi4MD7g{hIUEe+;=ypOEWU1c;rRqcsZxUrhjB&%%9vNJFpepkiMo0kW3#7>PN6{<{EwJw!y9Z|2bWh@Ez0S5Pdnr7UvR)Iz*m-gf(K^H_VS7(+H)i1%<qsk1$NJqpWos=e?E(7Uua-7qwQ_l($jAk45W8R#ikwde>YEa}F-q(nbL5s}3OJnkq_J(7xoFCVijZ&kU+h&n90*`7OhRx7=_KPRmXY1l;SodEoX@*P8xEOas`eO)A1md?{Z4<v10VokW4mRPJp#(ra%~!)d!ay$A$lkouIBlFtRc#Cd|J#X)tNhgnbVQMk8bnMq7}H|r?-h@<z?wXE-?@6y8NC#MmEgpKOW%i#WpF;LMWi6O)!cARtkKqa>^~@EIjJQ!HxHb|Pjym{_%Tv=r6LTbrL#GzKoc*OFzyc~sVGK1%Jq@a%2o*}qNL#E6V5A{-{NPO8-93R^pMmqH3dGDBB=m#Zfm;CwZC9ohz?o`#D`0TO))o19Y8dm0$L?r7CHCdokeg33ra>bs<D}GheSSR@V0zBCwUH=X22)BIyTR7x(~__dj4@ggIsh?{v#VMeD@WvHJ)HSq!J!^Ze@!pzFtDKT@<{wn($irGE@eW{@VRv6Qr)CEy2uEuQ}}ODyB$~{c8q?Nr4IGOOAV76FM02?!jocBK+8YYxHRvyHXLFX*_~Z?KDvNaU^cwEF{GqG*{@x!UFkDafSZ{uxqUYhq6-n#qHUB(pF)SSf}2ejVBZO%%dqeZ^Z4jT$EeuBvm?!IM;-Yww5ThT)zy(VfC}k;w%ytDxjZGHjT$|`X<D#yfy6Odo=|JtJVVCewk!0D6(dTXh_3$$~9Fg8Q*;_R_jkeFIMCv3FJ;xKyJ7bEmn&i(HmwrN0b#||2)oA#1-gv3_`(#Y4p(ARLnr!Y#Yd8-C}F<Ullzqn5o%ep?pBi1tr+1rbfvG31<N~4~SWlnzQ(c0w)u-Y`8RpvH`lNd>k||kJABwp@BrYg#pmo2(1A<R5Ko2xekLp`Dg+E4BFg2-83@Elu}BOU&`F%-cA^(tAYc-0lopV0qpxtwZESqXXQw>KZ+dF5GHz2KWlY|Jbb5(USgMUs1N}hJ$aY?A>oi91F(P?E^M$_-bqc%m85zrB0%H1BqXq9<ufx1Fvb|9LHn_mc%Q!M-h_&Dr~@YQL0`|xSzRiBG8$S@j;drbSkX`z8XI1l3{=UWQe-sNMguW4a(Q4r7YbCRpzLN|Q@JvlndN2fWH4YXC=+Q>rAhuMwSk$r@u9&D1Z^^zR=gB_zhU7d;<scDQh@DW#Fu`?KkH5CzJ1nuTpi{An0F*rvce2iCig%2=SoEpvxRD-ff`PONOosq+3Zn>zCjFz^X{9!K&cd8HZZ6~C?=rH1}&Ra2nL{x2kim21`*aQAPcBjC`|uc--t)jQ`}`37LEfMI28h1XV0u%SrTx!z>dAjnB(OOQB-BQJ87iv-84cTN}vR@P#`{7p!%sz6n4lbZQ|Nd6RzXjlRMR!z&6*32D5lnAkET(nfj`K%T{qr;L66kH0)s@QMM!;PA0`FMKh(?RL}lwIn2r*Tl()G0?&rukjrejRV}mhbnW?j$?k2pwYq#yH<@nW+=r8&WbRmhq^#X8o%7_58jB|!YO~bGmfzVjWZbaJe>D6+5*$20Ud^&mYI&xro1>YQ%u}iYf}vRzrNIDsaD(QlXdn+58mIz-6%Ar|wt7uSn|PAWb}QCpE_HNoDaCWsEwn8wJbpG6a8=Ms<JORF@SD@j=TgOsDEqjLEq}=EDjXUI=C2hPb#u>)cUiKTz7qh{esciS^H1~X<%sCAY@p2}QEDk=+34~`;g3>}9$(Ra87d>gH6w#x+e+>#>Km#=^rL;W^6xTMUUmr>bZhu@vYLMLn%gx21NTzpaz4sY@@&#hUEv~1>zcs9suY-&VJNc<1B2}-`?AGmH*s4ophVM1Ku|*20WB^T#}6;`bqbW&9z?Q9s7PR)(9m|z!jSh+*uN`aKa+(6`7`ygwz@{DO_J94)9NWLshi%NW#VZY$pisV2XFIk)PgBt0_%kfD%CEum@Edr=Zm~r3##$!^qkp-|88u=U(py-xv_6Vlq)Ni%dI5x{t-83YGc=pF{j9>jBi&<uc9j)#kJ9$1~pA&VAu5R$IaBjLSaIYIGbB-GMR9y*OBocuS@&RO$Mgsf)Bt-EL@(ZPt(`zvat*4I87k}s82Zwq~u9n4h91|8g@V(0xavnV_6PLp3B-iYH2hyl+uX>6VJ=(1iI)DacF{(ixB6{$g9}_VpGT_lMjPbcpZcgp-f`$I<>v4&8L^z%-ovv?ERZ6oimr)oiZ-#>OWhD2pFe>F8!aypCCZG>x;*gF>9w;Ci?UYI~hT@>(_9(u)&hpoa1;J&Ub9GLD`?ya3^2o%wa}thkqMON4fs5n6RT*K9Bj6)R#9g87L_5*1Wt6%w9^z{Hl{{O`^0jLw~wipGJ8-JDucK_AD9I_`0!Y{?Pu|MTrRB%V}X%vrss_XCL3%<>Dted#W-c7!MECm<)9+F&UYZHnqppY))TNWwHigP0eRuI~~<U<DkJwo@^(3&QuHV%{}(^9oO`huQ7FjOBsOfXlFY*=KQ8>Y}vbB%xlaTjAwSJcVlSSz-?wtnNe(Tx{PBW;Q?6-<bhH{8SsxH{aR20y_-ZoEpd-^F4NTvV=qPZy|J=NdrtVr7uRW#I2V1IUeh5A%2?T>nrW5k(20Q(y5XXM!UcozY(Q^w8=uCkllk-P`DgahojI7OBb`k6S#I+tVxEk8(x<MS$yjQKm2cDEm)x@o@#or3(ZnUFsb<6(&77JVufpRVNAJ$wieLH|bF|(pB`<SqE7Z5?va;74Z3LZrS(|&+NO@9S>$?!-$;Z5-$rV3(_m0i~wb%Tuye^VkuFEKT9xErLOs`niNCRy8GT>MqWv}>_woT&k$&6b+*XCMv%pRhkAe_N@ueZDTq+!!;isRQwQ`XIP>ex0+m4GsMqVi(0wF{KH4x~tANXro-u)`Z~LKNvq+s*9(MQ+{X8@1;`XXRKbMNM@6v(r-3)hoI&yUDkv+ufWbW4|;YU}7MVfIj*>1XM_bji3zhLMblRK?E3s2oM-#P!>TnNeNs;(WXjC*Uu?WNqL_te2Um}liQRYNs|Ge>`zm&W~LMlNnPEE{zTG^obIHO@;XP)7{YCOWodE~CpnJy9((f+5R_3a4b#jdt20Z-R8poNl8j)tDnFahk4KSXxX5g+YliX2K=IjZB}>d>t_}oE3?y(8cmj(A%AsrRxHyg%)ljvL3<-(L21!PS4(zzF3uFO>s03&b^dUvm2a^-5M70flwm|{&PyiSZk&Yw+kxZt@Nyxkp!wSeBZA1L1iZNp4FX;5>;iO7*k^^zQU!>y08lH4d7sB9qI4k2aoZBXNgwInD>V5@P^z6gKY8D{f*h0Az?KJ~>owuXCWPv2Pca1uS1AHO|iJmYU=Wqzn*&rJ`IxF*h5*EX=pH&0T!YGcQl6RdUHoasZHY;rNwKr*B6*%lHSsxi}{G>|P{q*uw;TfUJsO1&M|NHhlIe+4+^6j!kg*3pL8QZJpAweWaVAE|Jh5|75rMYu$1Fs={ly$;W3zDoml_I-U%t#}b`ZlPB7|Nn8jzO&U4S%s%TuZA6PaN|){#*QSB2WMHN(L`{vB~`T9AtCFcA))n`X@|0xsBjSZmQiAQPBd>I)KT>E){a#OcDcE4bDR)l3T;Z_}yi6dYmi34p0o(3qv<;+3nmWc3iewvW}TJKZO?XIP_q=(U^5wQe3P67zyKpebT@KGPmZFqxc1UcgV0tAG?{nyrsjfah%kdoXN_#sS)RLh~co~cn}-=#kY}kN0KhJOeU*cKO$@;^}n?D3=)4RIX@GLs?-Ne!yG{V_87LZ7kKdOfA<xdI=s*qS7(_Hv|il<H)<nKQtLk6^L{Fl@}#S~>gt|8{Ic)jEK?HtTV0Z>?R$gK<E)C~P~MHb^CJSN8?=PHET6xMaQaYd4MZghS()W)%NmK4%zFqL=}ePm+Tq7}E5-GgKVB#sx11Ge)9ap&#|X*wRr{g_RVJ~k(N_tno)45`nY*)2$Lf6c1km$G*U^!`NOuzs0($VQnxp}#Q-N~!J_%L=@R=P9hsLLZXx2tDDF`y}Tav~Gsm$SHZsEzJ%Ad$n*M|d9_1sJOr;}-qJErZO-s+J3AkL*0?@)n>_|L^jri31fD9i*caFPEbSXuh(Kor&YpW94!5fbO2?{+*e?C7BHI29!D3(zvUEhW0jJ!fWV?GR43g`Tc5mM_iM>-sc#U@vnjecJyX14^JApqI$?(My(a@8<GzBs<!V8ML_)nWC73fN`rA@Xk!Zta^~O7r`>yi&_95@=}6wVqtWa^k^gS`PebtDsE69FLh<a9k&i&mm00zf+rv<T=%7##$1C;fNn;ka(#HX0i#eMOc$~{Bq&r|hMG<}poDHKfS+m+{f~f${+SFvF+RgX-0a^wt*Z)R!H<#DPGVUi`cC>18Hi6isYa%L-lu`(4hcOhJ<H!<Sk7Jx{+M6Xff)m^-cJ<e$+WszAlA!T1H3R>rfU>EA#-$T2U7#s5%_=|V@jSDwFWweDzt?U+c{l|M*AG}6IJUW)$dA;23>kYrTaR3E6nH$I$@0ZUgIudATI#!8AbKcp7dq>3-8o=p{@PQh84y)2!TKzP|&S1;UGD#;Qb$<fRLJ!LM5dci+fj>`io%5X`mR#?IYUJ!&>Oh$QuIHZz3esQM%Q>qK|C$tTKj<x$Y2={Ezva&Xy};mwLdS8{!ZX4GJM81lq`7B-IdvCL1Ds+<wAw;KNN-KYd6tT1cGJGG;<q`~9qC#t`lsk&OohIPqK0`6RW7#%6dukIGZ|(LUP+{>A||MV^lV^5fyuzL9-lQ|$tT5y5o+Dr0K*47RdJ@27RPL*8$uf>GJ+8%Voy1A8R!MfwSRdum&qP)Dr1jYb^LBt)Km@s=az2@HVpJR|U9;IxOe^u(+a{M~dNiNoV?`(d9V1Fmu-JZOfro+E!G$1m0{<yxsiE#~q-r({r<<VCO={4xwG4$B8gh}WB5mxGqOKHQ6?(%X<0y@OD1BXl33iJG8fF99hfgFwDRre&EU&g^8C!|!|`U~$D+0eex<9C_=2Tj~bRzNU-!P87(Q3soPu@J!l325^3M_2D9ALP4OD=6`EaX%s_X*+ri$e(nv?`WhAY);BH{eYA}Lwc=RaaqF~yyAO?*@LzrzBBVH>Ax!4OvbS)~2+7V;fTnMuSE&ThfRP)x@ZWfJG6(|xhZ{i7>4I#eC#cD0xgSg06lR-?3mh%`&G%}!G%0_C{VBxJ#Z~(N5H(Zlc~U0bRn8wnbXvgc7g{2)<x^G`)}msjE$Wt73hlDrta*g^*wkNkXZG0w@Nxzuxjg@mwVR`ID1<X-!*(y#ww@&xlX@k5Er%PgppTO^9ENG$YUp6JTxmC<00dOZQ6LhwW>q#KoGzwst95$~<WGK{&qL+G(#L+K8ka!MZM@T<0T$7-yWs0$sfL4!C?sq_utkr1oCS8}(kLOu1wAIZ{8TuYlOU@IzA9U+0RT$UgX{Idh%ME0b9VUo&iqB9MNN3~PfkfLz+KPk6^yPx)oiKMQWrgLSFh;GSN)CxrQ5l}s)kW9iz4i3#lk2#zS9*L)EG!-_#E0k0>5asa&lsL{ssebpjO%oc(eSF^cwj&Jl+&rkJ!RkGSkGeigjBCjVu~$%ZJi5j^*XFoULS@5`O<Ol<Zx>uxjS)x>KB7aGuB8-)>m~9MlBSMz3w%=q-$4aPjc6J=eq-$dlhG0v#~hxTOGvk<1=T$28Kr?1b^N8QOmk4ezP29tx8|GL<&d$VmK9IJxaMfEyPD7A>x9abrurCOfb)s0@2m_u~e6%eQEc_G7H=#$pp0JHKw`SJxQm0Ic84u_TC{qjO9ZWIRda8I#hPc|33Nj&yCjE|ZrL9g0+zi-^C1dj!a`LpU3pdWqt;Kd2u1GpKI0x&TSfz`%x<;O{6#srBE7baJ}2<nCRR?ULvtvBP|>3-hofap-&`TgN%2J~2bZc@Qwo3#1U|0_&`oL9ZmcKj+^P1<sR};dYdeLP~L8CNu%)my~&#R7!(lh)Pl#R>`J@bXQ{aERUA_Nogerg(SXCrKIWYnMLZDZUKEkNyGC!3YfKdLYf{^b~NFg)M)V9$umrQxhPG)370iFmcW9h4qQNh&9(9Cco@y*N$dGi13{p5_a_|B`J^lY<p;5d&n%fmR{?B!+7y_(pFZ25CKUFtT?e~J;A=TBLP1V7vaXoxgp2izkt00(;Buq_3q7+yM>=BFBp^_qmNkr<uf8(0(d4f@$>%Meq@%pjN>hzxdG_OSx#Th8)aUzQb<f5X$9&pJp|a^H3g{-#$qx9qzv_h#7`&y7-Is8?8&WHXyP&Hn(N^_9VQRknkgOC~H*Q97BM~wIo8SW)RrqkFOt3Nr4pdrV?w%BWNCFv+GEOM>s~g}EJs1C97yBC%ppY18#xrH?NkO2-Z`LT<S(QRJhAOEw0C4sw^Yn(rJ*L9$Mk$yLN^n#JNbK^Jch%XT+0^5^d4Id7+A8^hqzQ(p7G&EQi>v^aq(hNBi7|P{mCWrqObqi4+0_2%T$HmHKmn58;fdr&&@x$~_ag*iWMJnQVBhjm*sZgE2*ci|iX`!upy@vF2BMe|WpFcz<#DgR@p29q3Z3G*Pq@I77wJ8?>^$&M#>jZng;I+#o5=WC?U$hp<q*jLI+qPqKlTa3)9Xx9WGkeQ2Izlk*N2RzsKhdcO10gB1#OxW4)KWx(cN|hen*D=#e9D}6rW*uv~MJ-wWCyo8<xqyJ5%kLpssMd@o^D#@cFi^=b#zzuSY)hk|sg4bAnrU-w!*=-13RE4HhC?Ji}d`B*)r7`-7kOHzp6!d7({{*wNX)g<Wj+y!z^l*E`TQYr`a~D<OU5xS0<XDXsQYb5e#9O3dHvK)<C>&!SiCb~HbPH?|1<UjMh*@<M3#>0WSjhpV#Qb9F1TN>Ukoxv*|qR&8XKyHeSW{r?h_COXh`89Ta37GVJH$$Z+A3C9fBKpvP8tP25n651b6g3m>nP`-6>-}lKy1ozrW<0qRSl=;&^5yy=BQ~Sg}36nV5*(c`)m7lhgSo|iA(~&moo36ZoFsfo+#48g2Ble}7U=>QTO@zMpEQ*Z(J)n9}{43pO`VR}o3H$eH0kOb?X@oIEQ<2KW5#+U=d+$dY1POWO=)(5Kd~m3ixcZ=jE5i*0zHHXL!7Eg`t4ojg0`sAKxe19I;-yudfrm|e&}~Q*apvN;Iq<f`(iw9`32%hv&LU*0s}yOGGC0^=sT0)`q#eLoXhCh@yK@s2_|WM_*jw*NIE!Es?tF-&Dn*qvVlW8({CL|Z-DcPG(+`zn(V2NfC_o;f#qok^vg3N1m|-^gSnZOmho<(A%}VSu9@E9#Ft+Sd)Pd7}ByP5e@;<l2h)D&}^1z<e_vZBpXzO&}Oerd$y;vU>TW6jdc>3c+ja4F$`xnkKISu5tL_sQ+qfm#rOXtj)`54-u|E6T-j3PgtA+NM6H!@h9=pI->4*itn3$EP94R~h-!qXZ2kbFhQMyp6yi(0!jK%?We@i@S13QHUOhs?x`+~MErKmVEuOWK~YtweCTW(L~%{TWe>Jveb-+aDT$<zkg#a)0X+I$>2u_7<kn%ROE&jHyaiz%h-*Kh3VLayi4ZIMF!NHstGT%B6nJY!M$<)kWoG@gI`$ag^a4o)6)zJ9HXepmx;j8wGr_#58KVtP3n5tb(^88PPvg?()*piQ_a;>T|?ax~;2e#jx2s#!#sGD8Xn}Cld?-Jdc-5Er`YFwl#9YdM&TlLn=R-w#jEmBjkScQBE#hceK+n$aTGr7H5$p3fi<u(z|0rK3h-_S6qQSTG3kG|L#R?eS{7SBI0G1LJxH*Y9I1+exsYKnV(l46@4yWu&}3c9b4LOcyXHBe*(MTl1)$|;LCxCSU&Jz4Uk^*_NdN=shzFQ!K2#pEX2ijwiLz0e+Qt)&!pT(k$@}4II&H%_al3x#fAPjEc4cp!ho{+`OC$`^s`Z3(@4J@GMi-C=Z`?zL%&k=it7>dOqSY{ms9&vOb)4bgZHX-101W}4#3rJ$-UYQJgnW8{e`z>&CrcF(!c9%l?zk7zK<uf_Hc|3313UAl6_ePqfO~1Whb7=!&@t=Lx=yfvA%1Hn65}0*Tq(wl@_#SQh~jlN?b`v>+Eg|-n^NTt0<CC(S&YU6H6Q%MfJW%VbA(uhV$?0AIIg??N4STJS&cYJFAX2Ziu4EwPndQM#F*@<kzC)>5R)m$V~b>6)f8sWJrI*aX}Hi3z|PtpzJ2d^;MvRfURdB9mVdG4$i9OMkihy7gn7jLIB$e58*Q+GZji5G<#^Cd#xGgQmRb&z$|7;-l<>#=C7VvmBL{ExvdEcNO1SsU5i);J{-`ObT{O(8JDkF;3(nJOXuX~lM4Da20*t?x7~oZyC_Lzyr$yZ%APoART8raOk0w8*#b~O92XWf)9W2V1UdqQqtKCf8UZE@5Pby>4<$!O5KFNNVa)RCIB!!5E7X2dSGc#C!S7|?e_M<SoLsRh`r6Gzh@KHWc@A{njk~iH7TG%kZhlBU_gPY%L031x+9x!rDHQ0TV^(17E6zyExu{YpS)L&gQcLHQC6Kh8BLIWp%nA0JbrUpo7EByvX-Ss$jG0DbHhZi&ZHp~%qs^H!FKHY22@uRkQ>z@iWsx-g;2Ju$n&(g#fDjwJSXLWM3RixT$Z55clkzCKW>`eYw8z}WzF8Iaw8vaRyruuC67krB{qYzePosbZ)MTzolPs6HrVa(U^_CCBt;6b;(qvVc#+sEhZwjirjjy5+&G1d+1P6IA-VLG29GoJ^GFprTHTUx~zT3Nctq;82hfn_c{f?CU3H&b}9HvXFw;1NJ`6WCffa_Nr1kjv_%Etu&D9!8QlKXO~y~Bfd!9gPD5$po9)QtoraAyZLD^WHW_>eV^v(uKNq9x=282nN8pJdR$PgwrsQTnQ_qrMBK$I9M0Pb;?9MC;izGEci1P4TWGbZ4v_cv7=3e^1nnmx0(dM(tnA&i3JFgjr;aibC8v5V)Nr94tDZ^}7dFX{f=tdcEs~oXTi57vqvRky|h(I#%APqV)E0pt9jYm4T^tqA60P7;;kF2T?MN>&yAc3Unm-Bc{y%dFYE*-`JA^tt@gD;^1lBC^f$7onFZnqK`@H=|oI^)93hAlqd9{16Ua{9{o=WKB5G|9cc8XowIR#F;U9ES<VRc9&dL<Fi^KhU7vWj6wwqCK?C8kVgt5n6M-;ZN(&pvN}!yb((6YoWTFw(eRzb)A=3o3Ew*W*hg0w2X|8O*1$(6V2}}rrqycU_X*5o=>5U|a6e{C5O5wB4j9cJUr%w6Y<VoP#N`?3LW`!9OerC=t)&WxBe2i3K71t_YS%(<Pd(ioQL@_+q-(J?+Ek0QWvLuW6aSyEaZz6|#98r&@LB8TpSjS2}FiClSd5LK5arn9Xmmhap$JV24iAm5X4<H_nKo5@FuqVf^pgrE}hvX95k`1PLhWGPNi<g12(~}wHhZcEScnGPX`O~;ZXglq1%a89uS{fZ+(J*m6On<4Z-xBEjZRDPYQP<!DHjvxCv0%y|k#wr5cht?4z<oyvQ`RB2UfEt^1itVt)s@zG$p(+)Pxqn)y5sl&kVQ;7E<dCE|1m&hr8U7lEFLCaX>n0Ql!=J`LyyPHwN)aYv>(dU7|y7Nir;74*JVu28{Q!1Ova@M76C`gc+4iXM~ncj2s&kS6}$?ge~a8XxUaY%W0f&+tu9MSsYaqyKOpo^G8q_a#&wb5ZHy(=&q7dWrx2CRC%j7Pb2HC)JZrQn5O1d#s45{YdC)|Zc<X8kbxTiwg-pfS6=n!yoCxTEe5_6m<!*7(N%Kd4M$7&o2yp30*pn=Eb#GhSn$>Jp&*BP;3Jm$VU|h-YIY3Zt7G%H(-Xh#SVyS6?Sc_{gY7rP(GVN5#sRj3`I83(XLUM8jNKnTJOnY1$w~LqN#E?XEw(&utvLa+z>&pNmw$Gc0b5FDm(3-GXiiPkO8MJa7JdG$-^<2$rx<L$V2BgnFrWnKdaYfDmM#jU6C}g99P~GndVjh(0)n=Ty;XHS4FEDO&d~D;~i0!JW`zfLp)0E@I#^?*S0w_K{l>c3>WVRE*Q98mYf;`@!7EN&-1jbVz(4v3d{H+aljJ58N?-MyvI52nMA0|}(){Em-g^&yspK5`7A;Ab_S~}YyO+_}CwILYVCUlz5^Y!kpz%DV$r~$c6WFap(G_jm|;?z;A%*@>6m4c;ni51vba~oh!1K8;g`5ElR*cm<yczI|wEmMxkig2bpjVQd>BJ5rmyeo=qL2*FsVc+9fC`JL1@Yo}&a@)zi{3uxYb&>=d#cbNcS*0?(x(C|+R9Yt}QmcMV5|2cN2UjzaW$xcK6NAU4RwyzCrW*VcJjcRB!11tI2Kr*Tt~fug)tFE&f(o}U5-TU6{?lUoG-H@Ps^%m7{X<n)7vhPi$9ZEEHCDtzQCeA<+o&)5WAKY0AO;<-r7c6=#k&!PheJAkKwQWRkp|y#icJfN9C1o7@WNkVJC1Chjt2d~0X6pB2UmD}<Jl;)kM6}y{C0e;9GpC^kg7}q5brPwJP!HcL1QYv8Y2#c&bVcq81NA-*bfHTuw16ZCC(MY%K&aMHh7^9Olp#48(k|QHz`3UCV}8+4K{1D93Lpu1*K`~Ah^(}R|bfNabX|adMGBWiJDkE|NERp2!Jqg?do}yyU}jl1R14RFf8(7Cg4uzs!7hgQ*_Q>qdDKx+rfrlt~9q=z+&o~buA|Cd*Tvlu^+#s?P|89P^o7UAUOLsYDXYTEYtc#0LVJon2&^CrB7YRI@RL;y72l2+_G~er_BpCKtDC{r}knU{*p*&o!iJ&i-i*jfN{vadbod<aeos@R6s)A2C_YFGQ~u8=~8Dapq1N((-*<6Ss8s*z{hkYo{)W3qf`=<K7PlX(`X|$c%V!g{?=I<gnA^#Q&Bw!%n$toqlp&SLr;`p2`YJ{&4yEK4e+EVM^f`?6$0C#wZr3q7VKA(Y8+td42L+i=|#L(Oq>A3!gxJnXd%hxsnOyK3J63HL;Sl0&>v?>YJiMW@X_y7Mkh5dGoa=YoMra;u6N8nTSm(WhmJ(9m8pRpY@9R)2w>uJd0ED~A`_4dcBKH5)w#udnIAGJ@WMyz_E}O^zdVB*gTGR2o~inS9*JUS!e>O$c|oCs08v3TK-1O3Iwz9Jx;!}|6dF^J1uWpe0V|sNjy4@B7O9RneJY<$YeBp&Nv>4O0t&<C`9QB@48qTS|6mp@qAk%L(nO-7maa+m@a+m^<U^6@t#`KJ%B?n*M29^mKkp+sATS&Yp52Lw{rY${v%Pq{*fvcIiiE`hdwkp}dK6$ew;V~SUUj*cg>G=k9W{r5rfwToH^P{4MMGL40^%^mKTxqJb@dFfD)%0A7@=Lt&CjA3vt37u%LUR~xjx1=Hc{x>Xwq;$62L;%vDQp?#QDjy0;K~SV8k2wgAUlVWfGpadsHGXs2UMKhO2uMo4{)l?ADe0j3nLKe1T~}B+BSXoV0WzYEiQq<6wK0-a}_@Zv)hJj5#w#S}urEXlXa8C?}51B(H>f#&xVBv`3iCVw9f5nynl@IofF<=zG&CFsy0kV8kR0-mdcQaICH64TCRvXipTH=H@+bPuLF26Lt#dcal6r2$Z8`C{uhyCOW7i+`*4(Q%K<bVQ>LI@+srYepU!6QXe9UkpBc;t3>it3XkLK3TgcXNX6&h-ssB^y?e15B{U3D1T#a9S041p3`i1Y))$WxrYUnEwy2Hw`SBv3HNYWk{i$fe%@`J+%dK=Y{mq4<f(R0Dex~;B^p{OqEX5*t?$YgGOehvir7u(Wq9b^`(ogX#HEqLJtREc;UeTFYMFTFKA_%fjhymN-RxVc2!^(}2$|DX#<gToCibd!Np}y3sm~a5=pCYsX1GlM;Hq9i7O-c{z{>FC0;}FPic^?R+FWp{9$#Vg+kq#3rE-l-sDh^N%!^3j!<@MTmXj&RiQcr6k*12TY?S4u^TeP#3_{jg9<~1eEJ;DwQeW;bBE<n0dX><~LE*PJH8E7psim<X4huNX&UjWsZp~||5L+aVom&TIy628)B+vwXl)^KLdOjWJ3pY1B7l4~i>vWIaj3>e-PVZ`$x49689t`NYw7VowIoei@nrDBh~pJ6K$B6Szz0#Y><6>5Y<+GTIxFh~l4QpKLH!S4%Fu{Z%+$&}y%CXTf4Gi?0Zhr^VuXdtJ-kn+dWt$s93kdm_=#iqHlPc%cqLjoYi!oylMF~;WxrC}&%vHmp+<)j7=oLs)Owgo~-a6zi>kGk=TgpeH*UucKHCjJO~kq+&Y-uYv8u*=M)_q>Xzc)v&7lo&88SFnCc8f#D-#ejlAO-96-Wk=+>^CHrCEjA;u2K3~YHq7K3iv%GPr^ecSiMF+Nd}^G>feRKJMsD3UXv%SaeoKGwv7TNP(S)fk8UXH&`ymR?TJ<4gu44|M4tTBuRgY|iE#IF+YKAxHV(y~JPfA2-7TBM)lJhX(nsY9j!lIml5N?0$p4EZ5%S7NB=kj);j*0K;w@=mnocz4%UGg$n_raqs14aHGdqd)**d#ijc-hjM%iI#z(b0|?vW?SP28&@<{c~==59C#W9XCCvK=Uc>;9?+M;6Dq$+U4t>`6;zLm1W}2b36>WoG1I+IkroK11Q~aG%Dk;c}JMrWL=t-IMQtykp0q2+~UJ?5YHrIZTpKQowSrLKOCjEw^xOf6JLyQ!hp(fY)&7PrJsB}V(m!tX#;p0^RDBO2O7Ty4tPJIkDjh2IyQh({Vdc|#u2b=lOvq?+MwVcTAhdQZ6TdnUUDorH0!Il(q5L9(^4nmjPoMs>7VN4oF9Yj-1quM%`s3L=*R{)VG6QC^ERdQ2i?}JPd2!5ZlpC(_wsM$Y#KgM{%;Xs(kd5lT8{293|h`oJPTa@!$XUjbSIOM8&D_aI%(IGaD|OHd@P@meE$gz909xX2s4HKExtP*WGUQ%4%@OKSVfbM93sP`pTGj_K7GBv4qK|rd%ijFN=7wDooeWw;Y|E64l|5y3aj)fkJmMuZAHVvB~Gq!KZF3SW_cg%d3MmrHV4cs`}e^nRD?(#TfmIeB_9~$-w2tkCl?@X=Hkn51C`Jqm>D_=%ii_#h+~9CVE53`8ru=RA;eHlBKWhCN01Y}buDc#{WCiI`W8D>2SPU|o<$v4{$Y&B5wm%UZ{>g`dR|G%8@T7HXL(`k2@;2qIPt&|<!gRQ<Bh4;)ObjUPi{k&+wBGZ$x^c5kaFd!d!1PFpWa#c8Qp{WO+A(ZlXAdVeM7jHnc!HLbY+O_7{Zqa8n_J}onR?EVe_+%dXa;y*e#>!6%GO)5S6{U%kLFhV{&W7BYx6<F_^*v3@Gy|{gDs`7&!;n?q~0VU!lt=Wql<<(yRxgUj;!T^BU6<zYbphYTKO}Nm*DnSUB#n9v-jZu*z(o!;X+7xfBkn;L!7C!|QutHHlXhcG30<m8}YBXtHiLsm8=L?haf{%B*UAPlwqw{NC}1hs;Kgb$<}pHZOg4VMFInY<^5v^!`JK1j`o*_iBMra~UQ#X_1u0V_G)KI<#_L#<K4`BOr!6+9!{EYjJIy0B&|YoaHU;g2YMPZC0O)jZSid&rJg-PgsS8)TxsYrV0t;50eCGT_eUFNjcb`R8l<z_?d$GQ+i2$tq!t|6ss_qf&o-#2u`A2GH;-=!W@y%^$wr>h6`wwp7JFh8k}07hIkGPDw5sHX{txk$Z*6q@>WHYP!45!BXRR;(hEtFn?hyb4co-2a*dnuRtQCH?7tOx@dAwB6Toe0Fw);CG6w;#Bd%>QzNsL&$#ADA3y?xmlil&`!mfUuXa8-^RLovsL<XgVV2=K5@m}J)-?1hJ|HtCKXqG37fYc=>>v@FKlu>R>VMis8me$e{)#ddMI1Po|o`*3=Dr8=xN4KGJG#Y$a;$4lvwF5~Dr6R})pP`;ztI{RXf8{_F=MmolJ0cNB`6%NR`Dk-+8)8KWv2o#49Yn~sgaJml-2uq>6ImU0373LhPFL~_L%*cDa%!cJ;p3FkfC*hn@O5qR^-pk;9fE#r>6mm&ayESSsV9M@wF7J)sOxT1@L+n3W>KSTWM*E$5+1a)%#ZVmdyR6d4OqQ`?oRX-ejuoa9tkSS=TiWO%bt{Y=|z_4mwgAzlBQ|IT+iNZJZu6J8{`isFkY=_B8b|1pS}o+DS0gNb87_WN_>jkX;H;$Y1&{EY&l<FpUP!_n(_qcX<2b{H%Xwe7gpj_${c?i3c)ho8YU1?T8L)KtEeQc*M{^ch)1$qiMNrFDX(&chn3IA&yTV_!GzPUX+#G)%+I6v-bJ_n1u#-di;)G*Afb7NL(=>U$T&F^nB5%(9xemGQ-KEt;(Z0i7Hd*oMBwe+{axKsMGt>NBTo2g6=t-;J?`XUP6BqY6Sc$Ed+R<E(C)^KK%kkmcW9q4O*{fU$S{tqrL>Sr&WaYqceLmDQ6jRHU^E<bJlh_gaP3KeTk0j%F4Off6|&-|+z)l@a3-eVOr61!RUc+^dK9i#$M}V9DsG!*@LPe0lmkmnkFIqsR__5(SGHsfXsZf6FJQ(ze&~t#3yS#CU$p_59E{I;`XAMe8mqC>jksq>MOZ*{24@3wMvK@Weq%B(BxBv|uOk(xaiW9m)e8ivd^?+Y*zADq4AQ=hd9Osw|DuiuwcG_Byo7LHGelWYw}}*Vm1yIE|Fad%0H3C%jYlTu&MB!_nn8uRLJQY^GUJ)!_{#%MzGG<fWGAY-hvV9mCsRsO#>a%l;-^(Xvw*E8TA{is%x0r*7G?eb{>t`Ci;(P_$BBBc06)HPXXXQv7DPw~3lsr99T~0yc!l4iNlZSl)a(G&c!)vu9~DP?lN%;rJ0$!0m5w$mL#>?Zs&|-FvKFxYLen5D5MfGX<;%=sQP(@4#bLX7xvR#s<B9PBK-Suv(175W($ns)@ucSQs+Qx)74l+g!%S42I`}Nq{><;M?s@RQa+0o-rIQJ8vy~ffs>U*)A`XOo*|TUe$qiTLg=Q&A?~W55K1UHd{w@^Hta&mStC71_kMv95^OJcT$Lo2%R?<2J_eI(Z(gLSnOK&{z{~51(PixO6`|uI<F$8luMLNSsA5Dp=2aCsig-BmwBTGC9PpZS<-n;Q2KQ=nM<A7P|CUaAjU7~q!u$qZ?RjtN4&w%JJ&%d+Kp#e-A`ykT*MEZVzYKUTCtazT4IvsVnt$?T_A_4z5?xCNJOQRd_n%%bMm5##KekZfMpE~Xd-&&TN-ojlJz{c_HmVU}?;LgrdSD&R8j_3SLjdSGO_F-CPhui2)-h(7%v`eN6tI5NBUCP2dIen)JhWTz$Al4yGqu9m}KBUhF3T+_Mg&WX<O+z}tUEL~J0hrOmeJJ!{fF^CLs*r@cr-LEWl_>lX1UU5box^|YWq%L(o-Jprcc7=@9M9cmwu|&Nf%B^SfoOBiA9@pA7i(v*I6$j;5$t44S0%W5!*|zlaj478#AI2K;PosU0R8#-Z5)hh->RjIeTJ+@=8WGX9P5b7*$p+cEA%h3O+qiJ*HLCkK)!O}5MtGai7mQ$w}6lQ#c;Viv%&iTU!ViM=XM2b^-&kLZ7qs3u^R<U123-Z0$kF@D2)R4rifCsn=(Gu(>J0Q)8*rgsHf*=D4P@FeLQ|J{mXsOhEOnc$!)3A%`t>;RI-OMn>1IV#v{D}dQ7rLA1wJsSN@X6yP%W48)3_HbDq;%jJwr*cL`=cx$t%IB4nbHXkyrpx=4XQ*cr0ww<2xsSc~taqG}4-9Pq2GZt3avNe7aX3o57CC|3UZ4zMJc66{Y~MC~|F(o2|w05`Vz>78~K{j}Kdpok$R0NQ;^)l6R0{GqY2#feXL&xfjX=!J>IImUL`9wc*+2OGe80xilDhB1B{a$pI|mPi4t#n*xnEDg(0Gs$;!jar_|w}=OkuD}`hj@}#2x!Nz6m2qckkK)BC0BQt?3s4h~LZ;Irr^nH<hzKkA=MEJ^6Ws|cCt(RR7j`I+!OJL3CalsGTo7k#JbY<Q9y{Yjzo+YKaW?5pa>Ay<P&G7xAh_2jNjo0aI2Cw8OReoA{h%ZE>{tq;9r>pz{cf=(OTCb=>Nl1-3P%Z_NgRqnF3*j3k8WU#4wU6iBKefsnL%=O9eFNbvX$N~((KYK?$la@7s$6HL5^u7k5f_6DiF0$o9S%mnw`ZuyG?`NBdP}Au7egwW2t7^QF(qw|1qBMW4+{dVJV*8%`Cy!S|ko*QHCwmpM^q`AAqE>l60aAME}QDtM!x^qh%F3X2O*i+xbprCPZaWU`QAJVf#vuJUMx>l;Je-BCOmB!B9&^VgPC~Be4RW-KfTh?4w?*JKLiqQA)i^!VDcGw*h(!>e@J-RCg|`-o^y#zGpK3D>3lkrFJ<q$#C${qxl)&q}Vj24f+tuJal%ANe$9g@yXeE#0Y0t$;0-kG!IrsjUHRcyjn9kYs78erHF`JeOR}DeZ<2`@Fcl<%qucmydNCs*n2-jW^G0rQBRz<l35rsi^Iw5`#$|u8sWm+?1k$|a|zjA2pup15mzk*AvuWV6j3RL9Z<_*D^%p~1BN{L=w?$|QWKRfM~7Ad@sNX>TCMZ)!vem5*KENA&Yrx{Dcex7Y}OO1gbkQ>^5&p3*C8jP^Q3mJfok4}w3z{?IZj228@a}v89O#D6ff|-l|k8>`Xh-P0T^zE4*Cj<d>ep^wP7Ryqp;uyaU&p|{;b?`Esd;r&Y}`3R*Ahx1^T_W8*^(AOx*_1pFj&2(`!844u)A};IrF*leX9>PjC7F0mmOsGzZLj8z9sh$BeAZK)fv+9?#=g5uzi<)N}@nm)MKkVp6Bxb!Dz<NTKyS>2d_39;-hrREl&`<Z?r}3^p+9SH>F{@j-}P$e*RQnFKH_>O6@qHcTi6yq>yrqPZZWh-BR>y@H;1Wm;KlD4LK1k$&HmB$K+@%hWc31l}e|b$Am?BQl}U3;(XdBkxVi?nbpk%~oiJb}EC05fr@9=+q*=Ujmz8G0k3;V2-QR1<@lhx~Mh`8x>BC5KpJP{amuJTOrv`$Ye&Ok_2_q{T7Xxj5z{y2s2hI1h!m|5T|mT!l4~x>=p`CVmf6{xEmiCvlY0(v=1|>q{U2Wi$+r2$mIY?rOmKM=_#MJw(skhyLSI+gChhWc|Cb~gIvaRmnls)Svy!QL)Xc}5e|hG?VSaXvZ9kT{jy7)wD8Q@W+Gsu1gM0p9Q0Qp1Lw_9C-gB%(53*hM7Wz(GaB%j+!9p_GcUR3@kX{6h{q&q;F_&$eGqj3Y<l<x7Rm`Om)h5b>xHHA<ht8T32*db0-+@z#KB}y=5pzR)9^83ZqzUl?Kz`%5%(O|byA3HATkp(x{rhbNX(uaSHpzDV=x91rYi-ALstqeq7kdD5ZZClokjL+Cs=LYAmOXt<i8~J%pP3ZLoOd=k<0rw&dr?>9UBxVST$b?6mh#lC6b3-T~JIow9ebVjQ#n%HA;9SIO%PCA|bDAT=N>(v+S>#eZs;Mbq`|QB-MW17rq~gSKpIOgW;-(N4wVU_D7EPW=xvEAb2!ag9?$5{}uX9h~<_|lp`}toPDhd0;RxX1jMX=>n}VTtrXqd^=snfWF1pwpMQLmk7Tn9Lz9jo2Jz1tSOHSDBXBChaXT{D<@O+5P{WL@AmFqn*f-pmRD6>swpGK)r19x(RQ1%)!Wp+NfBl(GQyZZ{JGJhDY6__iC>qGpR-{=y(?GP@vm-?!O~osU{F7;D9tsjjLA4bY=fLi|_~w3f$z9!j3Z{pGC|iW?sC^YMh0w`zvVm0t`d3xpg9MZ{2aN<k1)wwHH}k72qt`m00s-<br(mygL|I|$M7mw7L~B<@JJDe`hUXdZFcNvGfU-cpLqL6Ooz?Bl^2;T)?}~m&s&O7c<}WWPRJ_`fpNb4-Qv8MkUAA_+^4W;L%eQbo@+tjvrO0feO`YFSUkIe$_$pGuG!g}#YOLk~af&Z^7!gu5(Ed@|;n~L}1If2Uoy1LsYh|j$aC#Ia8yB%X5nGVk5T|M@EdgW1Hd5lRqz2ipi!vq%|8~BiaU}ZDT;G#!SUJoh0yly9qZJSyEJW%|6xB+Ogu6w|w^pF=!`Lw0HLS+_Xv9Ix^u|GB`3P8bAC*#5xf*}K;VsE`**|%~99lgSc%$;LQEApsxhk|d3P}EPLu)5l1xC<^O@03^@(wyqV%c4bpKHXr&b;pP`$lohMycOekp)!AXmL#t9B`e)8p_C5u5dAZ*?mCRnI1{L@4hxT@=C#Y#CHuAmQ_G+=+&1?33bL>O|+x(jR7z<LODebZQHd;@<l6rPZs)-bi2IMkjv^*pQbJ>onbRYnRjJW0xzP8FP+Ud=zY<HsNErXifd%m;i9I9`0g$?|9R%CO}}PX8YciV{ifuGwv#r(?p<5K%Tl;k&Z_CcM<b*hm`@2z<{{(EST<q+5#}uQsxvAZ?xk(MHzr&U9s-h&D~!(Wov8n;5e}A*lxH_cCY&a~?6GrGRXrefpy;sxK*1L-!@LW9vWo<+h>dM|`~amBSt?>npasClnM8*)Yk0zL*I?QS!8SqSf5l$2NDA9zVBrMvV;{}8Fo5CzM!9lw9Jh9$Q#TwkwHIXcw%{)cOUU2(1(3#g{v~KkO`6^`+^xUeQ<)5(1OHLwU9u#YLe53OG4%dMclOvAXf$Z(JK8&pbCGod(F94g#&~vrl*%`jh^WViW2zAgn3gV<HvZ!0WIuvJSDBPBoF0s66kD18>l4II0s48o6f*#mngjeb0H6=_0ss_Mp^$u46`#R$0t^BmOhpWZb`w!;u}w)yNp8uWl)N8+s){0p2R;Eg0Wbj;$+1`-#v;JP!ZalTG(sv%$VGzywwA}jWLPv<9){$CgAP(g1nH5TvmIG(D?S|*2L}|wDhh?t;Bm3yg&Mmx<}K9P_=sp=Hfuj2w$-|u3=TE}NI2ePct}t(CdvnAqfniabh2tb%yUl0*Ip2=w-1QSQ^kcmU!j~(sdh}i-ZPrquAz|0nb%bQDwRLfW)xS+_L5jlO`2RyeI_P_k$A5+;;652a`Z8U^ji-ZMm}78CqzauMNdk?Y-+plx3d-6^-M(#wbYqf{UmiINzb2~`w%N6u_|48T_|WTzaTD20Iju{8C}Zg7MMkjD+B|>PBQOoXz0oe@Psg|s*jWdY(r;#W{#x1<3#DJrWl?wnwwdH9C9{M<YbdaQ6f%FYWTcsna4=iz%~^5WT)1C%TU?2rTZiz0ukG#O6k2vWrxhCUcFv}h`t!kmR?tS|4r(-dhObtK4V)~TuOO5K<GfnQo<PaJ&u!H`sr-01=6dmu3Snq3W(=s`RvCc`R;OPXWrl5KSmq94HFIj4zW6~3oyU(8f{2mAkz)g&i6z`SwNkoklLunq?DiS>Drmxz9-L@j}-K4hj@#<E`M}KlRGecIiT5KF1WNolSC87#dd8!8w<p=*kNG$V5V;WUVC<YEbM&oz7PjcOHxnHzN#3bH&)e36O)&h8A54yabGi`D3YX>UZaY!dX$wkF$GcWRn;neU6mZ_>}DD%walr|H;J|MAHDS2?a3||DbA(spAu5!47t=ubZNt2WNg^5VFNSbgJh{hARiwf9}W^=u0XbZSRWmfrfD)bARr$f7z^YBgvaU&cp=ObMQH_TGR(Y%p*_87Dw%ZIig8?+&2<7hn=UdU?>bX&_VQWk{L0xjsmt(Upw`S|KgD!B8^no)$H}Rq!ssoAFR^DSif!(soBat<jglsvx|$SYHJ*^L!$6#Ln1|DF!$6u$$8nlO^k|re2E`E<uI53I#XuH%G$$wfAj2#(DVf|a(n3>*Q|ZHWo(W=WbN#os`<mP0Vk6|5{{Gv}jJfee2N?|xYf$T?S$b)TJ?)lc@ohFw2;xa&Vj+Z`e2{=9Y0_<G5s{=e&%If;#>&KhcjrXM?q<(RwodcDPSujd^!a)jW^*$XMv=t(?&E9iPzi{H@JoyalQDEmETn(bQT2{27k8b`rRnr8CVTrSg<`nenPmRbXZB^b`(_xEdDU#bZ%9D`IvJcJGG2^4&tfzx%SDP6l&3(2<^+lnMuR{A6C)@qTBxWz21rIeh%lE&0yN@bgxRP(4>O{HfB|!PHZUqYH!@OTd03FaT!rMqAs-J&0X_>NFkm1trcXx$2n!B`bZ}4)4CLv`g{qgHQM*kP6-^7ZUnp5>wCUi=?1d=*mKv^C!mEVs{bGBXnc0c!t*dooO*Q0FdM<=4S-ta9S-THUq20c9up@3(of1l4L_S8`+|1^1<9M6Nf4jTX#2PaRHjIhPb|P+aVpbDl6lLyZ3>}<!DTn@M4C8<$*2*{(6c!$s^|agRure3`35uDI!A!&RNXVL<rMJwC^}B}&tC>N`SgS?b+Bt<)GcC1Yx)`ZD7q7Vy3@FXF-M88wKWFprXt?}RJM}rc5e8tBtDAKe@~yL&jNq^_tq6zH!U)V-4mMbKR8c+!j%=)CR%<#d5_BXJaR3kw4T{9kXgnH|&$Ui_05{?lEDSeC)7-UTRoki52VDDK{j)eGS8EgkvgcWcDCZQB)d`q-Mv94SaJWC{1Sf?aUe{xuco)WHxoT4uL`{J_#XSv&k(7#N?vNz5G84x9L8Q3uOfUK{iq7!R#3|#JFJXX~#wZb59B9gP!4|*g$Z_L5fPYaIEx{6am>WrQrY>59+3k?bjJl^5>bi$S+4jGxe=$ax*+g%sr$1d2pec3h$pd}FS1aaiv0^I@nn6UVs`~GA&sl-2>Z$lkD>$be_HMNOS3(E;)8sa;Xd~=|#p%T>soH&VzV_b++$^T;*m)5>N4csR`N!B-41-s%jp@;V3jXaEE-M$cV4y~BU*yw%jM67U<%GvOTRW>$y{8C1`mn+@81Js^km#*Xbsk)E=AYw3ywDvcszLN-o<T(d_38acwd%Urhi~VyWS{DDkdEN=nJ*MfH9c3=k=Dswj6P+nkc(w<2bO6D;aU;PzsBP*@YL#Uj7VfU6|z7)WMruj^mJF`KME|o7+6s(iVNcOsNf&(iX9A>JFa5A=_F2$=)R<wNL4g>*)R}@g-SHMRP6MIT@BA-!(}aq7<Ljx#mHbDe&co~N|iHi$b(TW>ToYRu*1^3*g5|iDZm}-N5gdfMIO_W<nkW2h>L%wR=}&-(HE!nUdJbxrw_=kZvnov@Ho%us23D2EL(oVZyM~7iD!WJ5F0NbEDB*hRDo{b#hYC?m2IwuJ$=I#6DVhNWl*`|$Gb`Jr-gmwh{s2tJ527?nvfjjE(D{^o!M+EeEA!wS9ENekF9)WN}>;vmDY@mG6^)aYM)0s8iReYl6h$Gd=p1sQ`7M}%C1h$U;e-=sK05in$9$cgNtnT!cuR~r18;fX{PY5FEdSo`uvLARLw_}4k8GY4k9eVA3mv==0LLTY*aVdOY)$^JO68&l{F5Xss;3D@HxAC`7*<p3}9(E>q*p&#XlcG!TzYh&}kYbvct4#qrc)x%}UQQ^Ji27<dMCFD>9J*2GT+t66uRQ6fs%67^`?p*w-Bk<KoiZL=N^hU>wwnq*mz^y4;aq7Ldn>Y7a6+WMb{Un-J>V#j3js13@_G)`zH4DDl*m&_t1)lj1jVd+UGae*CPB&789xIlGeiAZ-1?hfh_<$!9@UQv`OoOFU?c5QAGt2Jd?UCd=EEW^N|t+Xcy&o2fWipgx{3=PkpFi_>q$#1Ugl3-qtx8cY*NnG{R*|Fr;prR$WWQMa=IY8Lqm@`Z&Chc(h26zuQP9tjE38Q5(jkO@K;v!oo6;dvjx5g2*~o;(GjCEF{5Q3#^kn#vSdVm7Tf2T@%avh4=m8~jc9Ds^pZBcSS2RgC~0Y^PCq=jJYLm#~#XW;ykB_|@;)7womiAuMfD)U0@sZq^VwFfO*BpR-u!WRM8i$#Xtpm3r(D8H4(5w@Pd~Y$H2%_*){*hyqwZaP9n7F>qJFC;D^aZ9&*QG$Fw6DV|p<ilg^tt#a*e7TxI)c-rp>--s0d!)(vYArPzwpkD6bxhEkCMQ>4s6~fKEkLp5c>_)#T$QrlA`1CN=A&snipVYTqEHIvp+lOT$G7d{<XZ(Bav}t8YWg4K+VkoRIaRg{(y9X2d%Quv9oH5b2xFv=rZNm63uDNS!#bX(6vb2-FS!+`Q8622r?dHse*<1dM;A7w|q4~yiD`Se~>O)=jhk{ez!WZyj8)(5g2~m9p>i1z>)?LS;1`v@GpV^Wx7tI~TXchW#NVEJn?(TKeVSL)5UAy|ET~gkC`Me-RFdlnxaAd(3M+nxi;TgG{v?(o2%7(?#SQ*1988TYshEKd-Ia5HQwb_wna$4Pp2CFxt$2$6_BrgNV#{7>huz%-KEP%}xa~+k6S+rxyeKi!+Kjg*RNke}&PWvizXz_b2N?6!|QcO7YDdsQJc0-BPmPrf|4n;IFUYG!1$T(<Vzq=~%5TKAQ*2Gxv>W36<oc)>ai%DY^gDHh#rP+LSlb)1aFXJ>dXe~Fp!e>63^=5{u@8dp|yIlLE($f$eRe3(?#cb6Rl$B=jTSGiTouSlKT3H0s9;|%*?=33+=t?<}v8Wl*${myj9<?U=D`K$l%=sU!J_#=_<NI2yCr7tfr-YPH8%qQE$<QmL;Akm>;A%4-hX*sVA<~XZ4@xg~y1qGc<loc^O}kDt&ciZ(SeSt90Z9%E<^C1fxcwj$`Cg7wkfW(28@^8s6@XRiAF{`Pf%l6|+dVgPg^=57auG3ThV8gfa<^qyP{vbg5*x@kP7G3Eu9BkadxRZ3yBYzRRRz02pU$)lBjN>S6TSY?Enkgi51=qvQRpm_vMFF(X_$;6oyLdSQ#0s`Fvf=HD={x8Qvt#{)d36uU{phs(IT`AvM2Jfd*<7*SxnU!kvBbIPG!*6HehWQo0qv<c)da<dACo6C+*G$CRj3(l!#%SN27*mB7Uhs3o3J}bL77kH^!-r!7VEXNSS2iil3X0+GU7Zps=kO9ZF<ZGxyMAp+WvS_@NolT_tOvP45Bb?o@))Kj8*Ov74>f)SpX)Fs;2qzxoAQ*ALC1>?KXHm<f6-;bu48-dzcQXoc-jluP~I46-2F$M<7mS8CO78T5hn{8u;oeUH`kO$&#};OD{uYR#p6;J`HN&(lD#&_Jk^Bfy_%>o%1xqDwc}`Iwsj!Fp<&qKVF<d^9Zb)lKmgZ%@+D%oy%7GvP&|-8EP0o4qiAnJ@H3EHB%d?i~1jiYmaf4S7Y$Cm<h{*YGOf7)JrNDR3=TQ>Ik6AS1<9hC}T!+1j4J*3erZt<I$xkGXj%ZtDuPOx@|AJ0z_^XfP6Q`*rC~RYMI^*?wIoZ5d<<W30RahhzaEGMu37*kqm-OU5z2AVM27o7MW+QsJ~ziMxP+Hbj2IE1&Bx_&{EF2r>F2u;cT6hP&2D_}D_q+0_G-rl3tHnjytZfoFxfpr)}$jF%9)g`tYXs~@i~IphQvl(g0wDL}7HQsP%&gf>G2ZAGAq7Umm-J3*5Q=FX>2QlV5B0M#XrJxo<2=b-Q96VSI&wt%ohZ#V<N->Fr#W*&2R2~GvxKX<KlYO12?N-RD=KMPhxN3yL5+qWTzzaK@2)@Z_AK#L$YkY15{ByOPdq0lXIRoND%SJ-}#<?Y@XfNhHj_QMOP4_V?y)LRR1M#GTxxL2C~UKZkTXY*Q+kXnHei><~V#({No));PMgtKPez6)CmA2O1eUn8SEk&F1_ithDxRAy`<q|X+)T_?xes_C_8RdTQZsXqH1w#m(*jlVtj?js7hQM~ghw)N+vSnQ7sk$Px&LhXZvRk-vsYJ~faGcT14Q~C2T*V<+zSooZO2C2ZtJC(%bW!q=|*$lAG|EQqwP+gGwzw&CRpFQom-<x*8o<9~9>9n<pF^MsE&*e13E6NaS>)%McC8Kl(E;LNND3@yFaO1b|UOWg`l1RAbI7XIB5!SG=5n#0-sU9#Q6M((%9rY9l9vQ-8H+(1K!ql}~v;@1~b#89(Z;@dwAXo!|rsy`utx_JQ%)rQ1f&2^iJF|)Hox}{Dst8`%`ckjxR<w7BPznbP1ch1H3w3!Fo19+Y%HJF<4SP6jhfAM+hP_kp8MDMw9B(C*{Jx1?v|eJ?Dase^WM~<zw?eIZErW~dTeh<>Q&=zS6sp-TGas}NA@he6YfqOp|Il!QP;uJOcy*!A>$Sa*SrC}iFDD!yiVn&|STGqfq4^%|3ULNx92-jb&UgEnChjt)gKp~W#HIRyKoVuaT_)dge=CjvK}&1$;HvTd;^;e48u9U(N~2KBy5IsDlZ#1}hiSoE;rZEnw=G=ut8PY_#~2c)NSxnXr*zIEStP_dQz?EFMnKogHWM7E;~MW&@UzX4i<B7`qiI~q-@L)^M+zC;ntj+HMi8NdC|kou3vpSyVdx<d!HAnxWi2;Phok|N)j$Nm1R8&v$O7TY{{c0av;QZ{sotheO(|9unu?0FF;AI0wAX$(@j_EOD^I;b{>lItk>;j;*_LgT3kd;vzP9C`6i@EPIDn@19?n<%o(6ZhL~(oYTgrt|E9rl{BV+yfQ_6BV<!-BzQr1D14tC(2ryD<cqO1np!i^A(5H=MA*mVw;q>gytM#B`NW_=uPF9j6|sh>WJf5ZDUiD7PlCQuc+Il!}P!b1fghqb4=>d^S0?C23f-l-|_@X5iEh7Q8HLsJ^thT^{e*R#;aW9l6P0|Pq(9pQU*c;-lCAa2S^9G+NoYu$->P{v~?*|p=g{|aX`O2WfyIS4wMM>g>&*3|_@*tt;pHH>kSgFGm>tTid>7mvI2JwH!^X;b3&WMz6!uIN;LphE-QBQriuGKDS<RM9p5<dI;E;)?%7pEJmlJA#6d(<67HifxQPX9^u*)>%h{Q{Uhv_`o8W0jD5Dln@73tT&2++1jXg{wtXTUfPN5Sr2BVK>2{FC<&i@(|`9|kPKktW}NDkrVGZ?JZa%~E0`D+`<_5i>)3M`s>pt~`I_Ek!cp}t4gYIZER$Ds^P`Xl`#7OiE~Sg(kGN$6|DZ~?1K%U_kZA~pAw6K`D>!XzajFLO9=kO!c8*OS6zwXQtD?JQP*Dzqa8xN-)2GqwPk{e3Pige@G(x+~LR&2)_|AQRq<TVX&Ptv~lA(d)Jxj)@MUs=Z%-jH{`;1$>=e$Hwp><Qll;L{T_smzXH6i?_?>E-Zq3>CJ8?e)S>{(QWY(EOq<KiAZ4GqRaM|hSMkY&8g$B;zp`_+t3lQ76iqk;c5Jw8j*j(>54>fU-&`mU_@EbI7Um^jXn5&AtYq!~x1sH@{8`hKj~WZ`^PgD4@{L^`02ErC_8j`eQV(*F_ArnH-F@?p(!IJd>`sw*y<me88L4LpD}L#H`|cCOv9+enz}($B*b1kw9?NI@##X*Qg`a@ReM@%&RRVPR`#>2)=@apTexqgaU!!L7tt78@hMoO@WQOp9;dbZ0~ld{844Ti6fjX@Ds}k_LX}l2m!JF~UWiY0Dps%P0OxZ435K*G+u|2uFD^)Bwrb&TqnfwmZoX=c6vlIyhqg+c8qi0VJQJ?lP@5V1V3oW%EYrCgAZ|5;OVwS@kp^R840s2873M#GOV<=KnW`ARO?&0>xh!QO*iRZrrBw%;uM(Rf~>{OE0@XmFbo$AR1HWd<7IWT_FW=4R>WywXl4QTLoze*fk!-8oa<mza;P=c%N(aV-fLW?;NzHc3dlbT+77DRc|xOyQPcv@sH>*k8?H5N<Z>n`DLoGBlzU@IjNV|ipK?^y4se_m8hwTp`!KL;dU&6{#)A17k^Hdn7p5NC_m5VxyWQKtGtS3TjG(^nro#<87T<v9(9=WV;qnCs=n$Gb<}zF7l7*-?YAm%lsq4|N>t|OQO=sIw3i`!Q2mR-v45289j4r~g~rHkp*FO6UfWKG-Hh(KCPE|{KtOtP$=&IlsAq(;oJeXT3~*+|193UmJ?D@<XoLO3p-2Z`lq@A0{kH&w6`JFBOF5k`7w@#S*eq*E$ZRSAOkx$cD?@2wuao_RTxw>rI<U6)7g!Ht904gU-$1Dt@u?==TO>fwVVNZyNY7h?S#Nv)Xgkk=umN>ESK(4>B-<x!7oU)-g?bJ{i%+?(v&^Fcr^(eZld-yQJi36u(7BIfd_y;)6sO!x6cNvBxw|0ic#T1U0pXT6R^rqJeO(7!#qj_Y(G%6M1U;#+#mZnM2%~fuFbk7);=PEECeg`NTbh-2Y}7MvzZR9b(O1`Svq2#A*Pep&nUA!zQHvfJNcKspB01<ki|q>)L=%PAd;t1waGap*rcD-#l-2V-8GCZD95=PJqGcAL9GA9pWhY|W`n;mmh#`z040puWcv6<2z4IerX+P{4MQ7nCF+mMY5phN^Gz*X<kGaHwO;8Cr6py+{B=uV}J1x+(vr2B^+#)9q;g#Ec)8*ULhEo?Ywl=P0)uz8!<oinUi4UbpDXvY}pre^!LUa=OrtqG%+w$4|Y9yG&yL!d|@9^XEhR8EH#GaR!Mw=vax31O~^L+*1<}@?bQnlzA{le2Na~{mvvE34&Xt>9-1Y$(rgP5~yPBJaym0ntsE#80>$o<!joDYyv!T-^I0TKX5h65yCAu{$1X>Lc=>9KdX!$5))CGS05&%#ZI_z0`s4xMC0d8&3wx>Dt91uoyQNAFiI$ZEM%$bx}Ya_;pzk_f0}p&_15k|5yYejCoa0NU$G9%F460@0e{@<NJ4y&y6Z+O>>Y{@z0w(=U2VqMgWM+Lg>ht(iEBPoAEdu5Hq4D};11BSj^WdGtcO8AFC6N8;5`qZmiwWf*0!fa#fIUp&GwHv6K@*^dq&tDQhWjI*vGGoGt8aN_wBlPkv6vH=_m3)$#NnG(|$v9&6wT2Kn~xd}-xq#{&C-vCboUlCX{lV4(Warw>UEhWM6IVHrD_SP4ROdC394vfSp0l?A6iW8zpE-lWLz|9nG&wSaG4HTbtDoqPL{f&R=7&p_Kmttj@3k!V`*jbW1XMrK_#0J_0qm&_YOEaQ0DpLwUK_=hy0t4f=|0veuqC1E8pV+8?0jKZ2q>ZtaWn+ru4tLW1lJ}fQNfmH;@nSo=Z9^CsR6}LaN#~deU<|sqW2$tq3xzH+_z(4ymNjPad9+}IOQuW^Qc<G1n}z#$7T-0KX9KB#ec}Q^zH0FTegt>f!BJt%0OO<Vhp-4$7ATiEcd{I$MT1>Izt-x)f8%}y92B7a`bRUe8`e!=k^|pj1OQS7Tu^;d9CoE~5de*`s(ej3TxES+MAfmQ<4BizN+F*AkF1B|lL`b}%xg)^Pu4};P+_@gZL76N|Df>6pnf=?<iYTY1({@|;WbZW#mf?2dF4MAJN<u5_7Ky*6EcZP#9l|H5>$y3i=UYRnx2a+&o+wsKe*>ED5`47G^>|?lYv&skl_xHIzbfSp^?@oMggipghl0*Ke|1n_w~~m37#8r50x}bs6jkKDZ`a6tRfGF>R9O>yJ6(IQWJ&R0?LaeZV+k(%6WWyL0bTT)9PH}mSN7($>RtZa%)?^cIL8)44&gY^v=h9p0@%h3Li?Rl<;}8MQ$m%L3ctYB07Z9hlj01pn8Si_qgA4+pMa>Pxz_>g{bsCKBMCvD5C1;H_KQ6gw+UkpzpBJSk-+XK5UBOTUKH=<|H2$E_vjnxbR^ld`ORY$q9nK<Z2PeZaGWUSp}n;C*Z#L{!8uB(`jo{Dd;aX1#X<>!t?Wyy>kk^HNKA}F6mi+4pw?o>0Om@<Xp0kdV!XG14`r~cg7r_I#5y#e2VsK%bJv+y(o3$5~Cd%qct0Kmu?L-!WwQ%Cr|-P(NKnULFupq*wsS{SptC4bH?U#oo3o^LPux$Zv$=&kCF_Rx1M-t-fHkHJ1Y=9dk?D?ZIERh2Y~2jpteFaH?20VyC4(^_^Og{w)e;n7ORS%U@nl+)cj8g3q$fuWRU}w`bb*BJY?u!xYMWw__08MQ2J7Lh&&RHyUeUzZsUt8KRrY{t14j9C3WvG#QlW4Xq-!1Crw7^7&C2ty@BlNWKnWegoI1v#qy~$>aK8WN*JUrw*k|<iLhum#b_gA?95ilCIEoNgPzN#6?Tg}gEeo^qZGX*D7ZI}vCAr$Q^2|X=!w`_DrT)M9w-$s%?v99qgn6WbYQFfFwCP?y<Y!*0DmwF3;ne;^y=_>r{G!##_&#>1G41P9yq7p`@=+U8Nxl}J6!id!M^ghL_wcNy!9%sGeY`1y3+Tbm3n}${yK5r^WgPB<uXxnP=gX!yMG8ZcPg~7;YdaIsRyoWa@hgXod%xTf);rl7U=F(VS@^z?StmsT@eZ}+2*l^f)PHP$x-Ds{5x|{<+ar43pI1iLQm>E(sFDl0aCEqhwKxMdly<B;j!r?0w@4cv{5HJl#h{C4kr7m>seKUDR@R*#H)Ne5IXS#3B=dlnxJUCX|0?SnndVC2ZN0fS0~KX4CrhSG#K~2o)15rI9Y0O6YmHi;EMH^kcM87ja#?JCl7V%PL`x5mkheVrrf1@KwTbBhyMRx7=wBVyT08|las0{h*tHRaJs5~h=Tp~7-3IWj(n7aCE<v5Rn0GD%a5xP5OvC1RiJsA!wEUx_9*&OC#vv2M(p<ZK_h_E{HajitO+2*VXB0m`34B@J@aMetwUXfud1{SDTjo`X!YWSDXf(Qt6H8Pp$LPFtB_^a3bd%{TIw(oAuV~VJ<w~APDVT6dyLIX<oG$n)bvV*3;XSeuQQ0okP98!hS#g)5k8JcAli7%V%*<C;X;-V$-)PZh`(tuaIRhCIuF8^FF^n*4}b!4!D2-#NUhnUWkVsa156%sZ9x8bgw_m8-man|2>Vt`MD)^B6`Ek~^97TY5D|jpTOb%ddC1KkQxQ+&$R@snQ|=#wBO^5m!)3{Avg~n|3d!JZ(}f8{vQQm4ihywix#5zRLldYX;K?Ot+n@xsT!O_<_Ad4XCF$n_Eq1A`ldeG68r{Lk^5_+%YKr273;(cXwE9dEZHeOa;=x^L2UX*Q`Z_VnKyTjOOehe)gGd@xr^t|%wR8i5B2Fmj+}G?vK*)7`UgZ#<q;PIBS@=d$^*nI%o-Y`25&d#{q0D1g2t>ku;G4tR?KC0lc}WFNc!(8nx_$=z-7f=yE{o`F3%<os<M39d+0{>wfj>Q{Zje@8VZK&188)ahw)<N3rLLvdA<<ofvWP+|VSnQXJgNW?Q;D+NaOn(g1NpK)<E_0;v$H(N_g~W)agkLieVLIMgTz-VldI%G$B?nMk%Mf`4qQp-VfV%8Aw<D<1bvRnw?J-88OvMqbHjyOkm@hK4CY;vCjGNhW50@61XNQ3Rcz-mM&_^0SdoYVD~hVJj?IVq!x4Remu31mO5sh+YG?rBh4l*U04X<FNL^oHcg8^{x#;|r$8xkB0EZglgUIs`kj8TH0NWknLa-9&DsCc_JZ!;svp@9B{`RmaG?QxP#il+P^*+cBLkCm^o^KGrpHdQ=0)XRTD*!;S8nWdk;6T7dNkk}FYbRx*tC*G#)?_{}>gliysg=w*dS!Pdi!&|ilqTEF&SCE^vFh2<@BTqXq$o5NQ#jEfUe20LG6^D;+M{V(z#tMz6<m`>PK?Us^i9(H@<pR3C6%4h0S&Lk)@$R_Ur0t?CIGvJ+Fq@u<~Y6%uZGWL_XXxV&oI*A$tkpor3HODhd*JWgo5sY!xz@vq0*AY++l()Ew<d@OeuG$+R2##^m7%<q$92QhxuC?vG&2{ztV~Y=OIqah>cMPDvXo}3ay1_L5YB3NW$sp;O5-zKx%?##uFI1BWNZB5c2p)u5jo3qZH~$4)9>4#Ong9fyTAOUdV&1Iqo_1D>A0mD_S$;lWzrf-8@7MF7qtB+%>_3&YeyF;7=w+MpdWCn3jlD9pcsGR%I0-U{mabFYh;UtGd;2IG_PKcs)y5SMC8f)xXN=4}k;Q0hhb}nvvHzL@-lf;z~0yPNh?gCT0iEHgzMvmY$-Ive=6ZI##*sVRV-o`0(|PC}#?4W9tGlV05Kcpfw}vcm{suL|S;xDI~>0t>W|cO*K~E>_SFF8(r5vF2r#4IV9-c=Cp=q8&*tpk<WA&zRUSV&N3^=?Dr1>12^G8S^L_nI%@RmBoauh`~88rfhOWeKCSs=Ep-XHy{F>DLExhZ6Far7wZY-W!>>q&@WT+d%$m)l{Xp}>%%Q#t<u+1BPr%dJGF2LeehE~|g{iJTQDlwN(0`Tc+-2>~ah-Zh@|sE1TJm9?Y$BzWfJb<MQfuhRW~Eey`vJT5$-`6%_ZSU}m_faFl!vhAu5TaxVgK>2%s|0l3zWP1tB*jd8C<t)x5mn7Vga_`JY_6Kh2q?0@Gfz3_VTuvta^x-f)$h{?&Y~sji&fWn|O878=_FgS8hbRS0@aW*(^UOpR~L3qMMLO#+#F<?YsL#svOdn@GzPb7XFx16Q@mki(}+`ED47!+qW=7Erd1vZ*k`O*U@ZcYrzgy*2t~9KW>NmLQ>$?a@}s1prlbhAbT4n2F`d5tTB^ITh2xecT>cu<p!UusKwmfBT+LBt4y#|UJ4IU1C$*{3-tpvILfU*1JtVR85-KX)c(l}!yXui8WMBeTPwb)o}2qC3d{dc&=Ukwy#D-%T=b&8;G#xWJsOX$q2Ma6K<@*y=FDeNFEuM#Ei0xy0kROXiK7}RnHBRKk1j0DKyP(`l=hig?ahE6J9D@r&iBbBR&eZ%4EPX|4(5lm*+9XxmIljUux!)jx@N-$<ibF|9GxqUu6_J+q(Vn|7e2E&Cj!}g9spfwaf-35c;n5C)w1M4h}1VPQ4vGdYe(aqt`Pd$1nobPoA)K2(Z=?z;r)_gb1NDI<zt5j2vxO~Y@j}`Hm2GRi#_!%=iUX89#O{$=0_V3R%QWZ?;GRmP6l-pr1o{P%-Lf?5&0U6trx$GDA-G~Hf@gt4=|GGhe4-CXICjf$}EcjxB8n@Jo;y<&T!fI14Dr9sp~s!U$T0JTJaS0T`Jp2wl^q|Jpk5>Nfe`(m8&^gjDoK%`?Y(9K5p>GGTTvY6ks(_v@A8h=+Gi|=sw^TGftjMeUGIXbkAUkS|H3V);w)0y0@z*;m1+QStO|rXalZM^lo31*-p2p0cNjT0RNDs{F<Cf6&X9Ve1%(ATK1$`L9Y3wvx%BxZ?Zyxk=TA%EYu4Y*?Hs2D~Vue6yEFZKLg9mJwyS2)`#93egvrOd9+H}Wq`AG=9e)Wr!Qi%!Wp#~x%>dRmbmo&oRKL=%)aDD-IuLe(=cAKUbU3UD(4@E%-n!PKG%aj8nWjgH}S9xv7xdEt9`GGgXvLae8#*(>1CuOW?zcZ?l+v=m09`mh)B7IP6fTU#nPDTm=fE)3_s+!91gQPGWpImzk+Djh|;Y;tLu61yOe}O>!$DGDqsMi&HAWI&i_nZY+l^{ep+%?Lk=}=aadxqXpS5dOmYdb{fjpND9sQHCUQo5M)gWnf4IoVVb3UCRkG2RrZ}_uXY~`1ErD#9@f+VHSPe?`POgl?<g0VOYh_UFzN^<W2K9U%1uxyH>+rs7?8wpl4(T*6dsWap<-kNcm)CE3O#7GD+oBzq7xDB$+c!%N@bl%5)?mvKqs!LdF=|2iLqTMUoJhobhc%kb=r-MO03eix#w!lv_F=~xc7EIq@X0)Ll4MM3AHrLZU2Q3lAYg#ujfwTWZd4@^Q|@@R!G(?U?RysLtxEcmIGNxoJeaT4m*|Jrl3<D=IlK&L)!ueaI^U=;!n2dzbUelwGHIIig^D|!zqvvcz^2q{UH6H>8WjGV`|_2i_M;vW2c5xZmFRJ8JZBhpyT~U;SInD8IQvFP60-tQN}(D_2b{)H=(L``mDsh45YO8V=)akc-fB>I{N!dE%fDuj#H2{({nxI46>5@K3n!@-MV1_ulYg2lWt?Ek`eK}|Od3!Gtuw{^0Bgb2s@^7>UG85u^;4#`oq^>GSBLd$m!>UqQAlRNG?WJeLrniD7`_tQqam|zg`L+*5KOe?oK-T;$gHKJ=7NHV%u1|MhgQ@}Tw~XhO#xKwaAxRB2hGdK5W@R}12HPhzn2Dydm$*Ez;K?<9@>Ga3|`&`M(NO5J1pH^no-{ZNs^>J+v$I-5@UPQs_oq&gf%b9TVdFC1|`4%o;_0pG{Y|2JurCGQaZsE`A-`y7-nS-4m~>u2TVw8e5n@C_&~aORSKXf<nN%s0zMT0y`J4H(hzYED^iQw2XpZp8qOgpNr?mm7sp6M;3@tJCWQDZt;$^*8MJv9>FX4IDrLkta}D`*@~Mt<+%{KoyC5PsY0plRSA+$CI)UP<5yA!rxtu=dN9ZU06&miGRAU6;bQ(B$CfHt(N6~@`1n5Og$*G~HCMeB6sp3ubtvztkLgqCCfr2pZz|zhOHw&}GhrTONx{6By36gJKR+K%S8M+zd{)RmS^jWI#dddL>fUzsk)uK}jy*l|_CnN)aRvgFEkYDud`D-T*oqg`A#YG_UT4GJq`O?C3R2iV!!<>5Qtf}EJrSC99C=3PdD!QL(Fg8U3UM|ooRxGx-0I+Gu9{@F;dZ;~VO64v?e(PJPw^5jhp<aVg?ga<FcTJn=HEWVFJ9JeTe&a?X0{mP7#<;RHAd_<eSc^Y^dq`1u8GxX>7ZDe0-{#tH*)PSax>cm_;#&Ml`@OQaxI?y&x>ZsT;7~Fkp#Y`;qyX<K`z9BC!!OEFd&*LbSgQq*rBJPGt2H<JYpOeH$AaS(_TtW`{Kq^>>5WJoVTQjb+;;u`{?ZK;BoGk%^_kV_$}-7$@q>Q5|D9#m^I6vU&cz}>YrDr^l!NWs6KhU(&HA2`GrQ3coc{jq|LUf)DY|}?K6sECb%N|J!GF$L3cZ7Pa0IV30*s!;!fG*%I02n5T^=};gGK+xZm$83xi|QV($5%U68m(72lkn^1MrLerk+E5C3KysGy^e3T}v;LJ&ySGgOrf!Lf<sIB>Vew(O)n6_a6@74}K^m>Av(l5&%kzjfv{Z*uLsjPVk!OSb0WgG9b~Bw!2(g4sj)uvoszwwMeM;kryd;hHt1nSN;YFek|ZeX~w0JW7zeI`ibH~Mc;}1F??U3oLSd*zL&KE>nG!eE~u3e`eyP#9i5t;nlkln;BtxX(!1?w97A`xs)5Tsi0)tO$47tEkl_S=UkL;~QmQ=wMqyQn9>Nu7J3E?GMLgxOPqT((JJlx5X-Sji0}EgOC#i*TnUk5HF_iQnQs!24_l9=b(cP4GwfVaqaGaL255AdF|LJ)&Eo<Bd#Pd!dxy!y~-d(|GqfyyLhG|;C&3Dr-&KScmzH|PME+IP0t5K~QAp!Q32HjV?@=fF5%{h!$o{h^?-)&FE<-S<s=;_%wSrf>djq4Kq3PHj+<AANxpU{tgy$cXzNA?!_(J|~;{;szD$LhSb<X3Ftcy;Xlgg3uoof;;rWw?g6)gG@cEu-;<aTh32+id;#5Uu?{Pm5qUz({(aF38!6-a#$K?yMl}<5PUSNA7HfQk0F|g?j0En3px@XlzPuR=PczDuwb46~fS74UfjC^m_Mh0CO+^95_524@%?#X+W5y`CK0~fd-EVl0?YD2C={xCWY|`Pf;MGh%`ijkzk~xQ2{gHBY&2%%Dsjt2bfsNeYY32tE3Z0m>z_IwQwez4DY>n7Qoi0>5F2<sUv{HzwM*d#>0N>(U=sfcbiEcWj60F&CH~jX*PXC$I^Nv39{_9H>CnxuCbB*s!pY?`2Lh*95j71kp0^XYoQto5YeL(o7OF{1$Cp$1g<6>W!cXueor|)1Q}d93hcJIQiPw^!K>qMdL9o;<<OKj>NoGq_jbYxs>EhKnZ6`&N@)3r<g8a}b0G7JIKM&;w4OEb2k{Ti{sGX2cV>pwc;quR+tjkq`;=xN1QAszWa9}NB`gfVjMKs5V?tAHlFL9GtYKNb;f6I+BW7X#o?)pFdZeNA&8cKzfMY|DE(Rf!9JWgh-7nZsAcVRsll>bsNUeu+ccVJ1!y#%G08jNaP4!;Vyrdxz;vzg%FEA6QDowHgf}{o>RgGE0i*bCj;ipLCTA)8pzb`3v%1!gAa0PItGog((Y+cT8ONci3a(#|M28$}mKo6t6!NrSXt*#@_<^El1YJ;rD06u5zss}NfB@r@ZK2G+_YJ*I!l*VfVy78Q<<&JerM4toLdaNUTh^<^B=8rS@;FnezE3S{DL06@vLHldQWYctBw)=VQ6?j^dIR@sO^_QcWhwY!5&&nfsvzGqQEiXEi&Z>5}58^T<EK(mLxVl;BPG{klHccHhKFrm$>%2<;ZMF%k77ZJ~$W0<WlRM6@-ng8h03YEmq${9a7+kP)pP?d0%V|hnmU_s^C1HHa=KzB29x5Rdig-iOLy;`L)^|y0@CY8{&Ldps@JY~F-bP$T)m&`4?}HD60Fa0(kRFc9Ep(a78vwPyWZ@TA3Nab)P^9j0Se0gi0|5mfE2?XtlY*$CL|Q>3sDx@w)`}Dm9Cmp)ql8)r>MEagO80GaV9gn~DkevmYjS;oIZHuV(GZME-uJeVvubcsU^}QTOe^9@Z!{_QxBa2wS-Hx`I#fFVifI8*YiLXn{K&{(%&K50qv7`1#Midxb69KEX&H;*7^}`WaS(7G5we80dv!7PbyqUl5>cOE3-~e3*QCb?(#osLw@L-$H{!0TeK%=W8Z3!vu{=yf6Un@!|MOk>kx?Q~IVzkYfrgcc`NAN+4z;zXrds7qci||4ghY|sFh*)@GTKxLZnt>)NDQDPuR9ti3hz+df1I(Db>sKA8F09r-3HUSVfc2ccFgu^`spX&Ip}YBqS`=_wkbNiX%MDDg<mC3V@>)e`|Q9ePK5{5Y3^&e!5XOMe+O6gW^|bL_+QGjYI5`n&btVN#?j{BHw^6--2sJz98L%+0~j7M*SXndY;LsM-c>&j>?5f{J}?;`L8V+&8w7$3@8vM<zcEw*{{l39MnS7P43_4gW8v%FQxB3ZB|z@HRu%C#h1O{;R_IhJzw<E8cRxZIo8gu}3g|;<8x78&QPt*ld1AeIJyZ{;Eu{<-Y6Cr2I>d_xdm)1WF*r3iv?%!-EPGZb4rHuV*hGC|U-|Lm#J_u_X8_|Ewoq)UvfEh$iuccIyYT&v<4iTQE7e<M^3=%QQEl0_^R~_9kf{Z;W>)|d5}O}v?Xwgly$Rp4{Rt=RJ@*1zW@$Vs-v5p9G>7L57`n^+U_H$)G)4<dsNJ}rdUJ04WfSD%ZeM+`%!Db$Z1@<`hjSa7be!%oExVeEoQ>^mC0%ObTNY=>w_nwsC^eW3)4l3BtSG2~#)=^=B>LcJ=l&ZjpcuufT7bhtz=aIh;RS?{Nc=6LGyk)@1tgRJ+j1)BKQ)hN6}5Fv!rw?hMsGFdLr={Jwbu>{ZsOZG`@kSPgqTT5q4*xB;YfiUlX8aqDH3~6aA^1ko@lEXe2!r~vP0z3h;UrD&ic9NFi?jO@AWY$I3;W6za&N$B8B17s&g5lz+kXYGWG^>#$<nc5}KDqbG3%z@=;Raf2XzAc|Gtz?(=JKx2$9mE|~a$Bp1PX7h-OhpxLi^V6{8(tU=98XAfL~jDeT?z}IJww@Ub7z{#N7ZF(FrQB03AN*w{&WGUhw-6t+I&F6!58a~9*&J8bN?C~_e#Ftc=-qh@(352j=f};dJ<skgN#RnL*1k<3QNd88hH`z8iMQrAQBDUzri1+7EP@s_x%NV&}Ds50lok5o&4R?lY7wj*%ZfTpFk8}EI+s^z)fZzRG$Q}>8?4*wzf<;J`_(PPzHO2!Nluov;F0CImw7tP3yckUXNpa2ZZwV&eaiQxEM{(2Uo<L2yDu3wnK#`+Sd74@uXrghowxO0@yw3gCvn6eBb&|qfqgTj{{}0a)hvZ4=N;3~e4njiaJYuj|7>yu9xuA~Eeq|SpoBtChMVbNbPRHViJ_kXc%N9!W*p(GiBq#zQl>Xs|?@#&THVY$h?D<a0?XX`0O-@J%VBiah)>0+^kiAIUC8!ggSZUxcxFV$!NmsmlZCQ*duZcUyS*$YDT#Nu_frAcRUST{a6#I`yTy`FEfRdF&n8?SOP%l!lJ*?dHVh`7ja+BP{$kU(;Bg)#^66%u4Y!=%V<TIXZ&N9JD9LjP(*!#SrgD2xPt=+x9WApR=1p!2E)3bIt(j(5}^w%p8bDKR+&WKQggy#j}<@F~Sl?c>W=bOW#*@mocO1zWtV9YLiDxx})^MEviOyD8eWi<`=Hsr%|o-@OXuOX$Ps`1=43>!@VAB)n37Km_&()I8*(4##U(%;p#fBo&y*Q9%I;`c79OD`kknI0KouceCLAj2O8YQ!5q8g;&_`EVcGesaNN-G`-luhbE7IH^yl1L|(SA*(hODAihO*Wj~&OdK}cUef>waYz6>E!wmrsAdjf=l7Pvq5-)8R^lHh_`iND!vO*aY3%*(vc$QYgE6+Nhm@bF(8>P&bo<MtuGS{lf<wvyvI-F0YXdo{xa&)~vmDZ`a0nsw3gHW4Nc~RpB6%8{gQV=lA#9Q?eZ}HPvAIVza}wjfWN9ABGqm7dn%&St;DM#_ek!^a0uU@V;e*ye@wOKVK=>BO_<k+W7djx}ZqZJ-+GK#5T5jZp0R+7Z_bnQCBZ!G6B{$*{!o`8+D>u7k18)EzuCBwgKVHO2gSWKRPYzp;5v@<`G1j%68C}?ojHS*n`YiDZc95ZI<qd}AM^o*FSNfd_ZD_m;G6HHr%q72P4|-CFDJ1Q>pAr0-2U=X1TrbJbk~LodRPH8hs?!~);gp77lxj)}K<FSEWb&2;p!<zsP%;pmJ25LfIkm{URscQKC0romFtlMO<n|Mc0An0)f+o!1*s-x=^A_t5*p^hE0Gc`{-1nULoTGRQ(260B&d)<~Nn}7nc?jG_8<l28@*lZn_GPtZl*{k0s55enp{x05m{f?_VfFxoW|<bfr6Vb{tWD&oMLkWEGUQbHwVhRwBiMNVlH$<K|Dw9xKUzK6{ktfv=*eFTRm-!GMHZG7Nc_}zCaYn`39GhXbWk=Jh!|y)j``~!@FM}E^3p`eJIfLne@X07L=iXKkRyzW>23wnLd@xa<9>b&Bxw<=@MS^7P3-hPw8G2-VQLZS<$tBnrfcdz88Q5nT7M$m4)O%l(Nca}x32_Wzzb|{L;IPlCe`=`lziw&n4Q8vlbM4<Msq25pV7#jpjr$<t+IrENU_!}YUB=$NvJzfGq61!L>Fx9AO_VK*#;uCDX7k{;{iw7ywoL=bP02oHZ@>OYT$vwPRF>1<bL}~-5+r%QCPUT${gmvoE(goPZnKQ!i4DDUfPDGqIl>hOw_bSMNq*nyN?%1dyH>It8aG)l+P9WTG&F%r&Z9^a4iKhjZsAc3TuIko?W87Mn;nWKPHo~tG4cFmlX7HP*oEx^+I>Gj8{SAEO|OL)5p2KQ@sWZ?EZ!(Ld~UTe8=Q0R=m$aP-1^Dns)vdx?|3C9Qf!tFmcX)aN|f3E9Irfb6`KQuAd!7^A%hmhZXBn5a41||CyW2>`7Y;)X?(#SAHrNZ{DU1aZgx7XUGUZ6{!$qsWznHN`|Cs-tvo&iEqI82|Kvu0Ply9^glL~h$bUr8Bkz^W1y601>Oq@{O)@lBzGdA=o~f*`9z0(3;k(+<9_HEnt`3wgx^iKEE9=Jge6BK)ewR0luR*|s(5j3Jc-?GY@gJ}Xt`oXHnAaELkupc5vUQRfqZa$Tr1}W4wR--Ze|oC=Vox3`nS8rgssQhc811mJvTstQ1}x*_aThS#!_Iam65Blpp<%u<CoAQiv&4R4UYXW7Cpl7SkMX{rj89Y;KB4hu$1DMSYRJgf&Y7}Zj#%hCo9po2xr9}mu7_kU_DyJ$X|tGG?Xkbx~8%#`U85K6*U{^_Va)PJu$!QBLF?q8wxzPQhhWm@t}zzIob3OhyRQ~v-rx#!NagY!armL>*$dw&ZD9g4xQhmaxpo-G(m=D!kH>cj_oRjv!Hjsv0U36ckCutvK|17r!RLyhlE5pkO4qr9|!1V++$%Xj5WFg>aRO<{Q%-Z4URLS(CXNn4UlQWn8Z#kAcpLX#|_@tr4!)9Kr8YL&BgiIrBJ9kzUKiq<&z^#_fQHEesaRZGBnw#%Bz!VQ<5&#iSaz<Ua9Wp2INLpql|#Byb4WTUx;_T>^vUax$IwEf$srgyyeU{wkuJ533n2y;QQ%OUKw1`M3^k^n1AWsQa@-dney;s$1_DYQSs`4Y<)^1f50dV2n_#qYLU%F!xff`3Mu-ksfj9Q&oRG_)219huOEfS5BdH^&L)nHbpQElMbBnFAEk19fJN7&o1Q8aTGdKOIW?XgRxpz#3z;JUE$pWSB)30mOddAd+kAD>+)jy`w2pU7XaL$KxnlHW%TS?r%DjEF1@j#My8<F7`hhMX^*xC&>-0&8h)CqmCqiS258wA7=5pY;c~QKlnx@&5>y%W$4E67R4wp4a0X~?|_NPjGC=!KqpdAZWk6=LKi@cLwBje0gLjDt=jsHLvGOnNF#O!gEcZhM4?yLD0aE_g@oxM5yvd12{7a5p)tY$X^3GZh+zxr8;ATfImIigNO+3Q#VAXJ}LBJK!wT~!J*O%vi!=RRU)_hj?LZS%sA#X=*2EYwxL+_}qPb`JL4Zx049?8E3npA0T_8s#i+Vg#%MH!<GlqF_UT+iHk%)VRyoPL7KY*easugi-^6;n{g3Bg1zg<L8|IZV!X-A~6BXfPfy`SaxAufb;Ef!=MR<8s*~2L<nIQ0Z<Iqb`6UuBPNc_hfVXhtYBrJAYr0drCq~VX_U5+892WT(%6|`z1K_I87appY}6cy@ZeZS_8lE4XgAU5`^@A{P)vmu=^bH}JFN;~B@JyxGQ=exm_oRX;C{x!$$u6p;rrg2;`4GrGo+K>H=JYf2L|5;mH|)Qhbio&yn|!CVSUNtv^B#x<&!+@qTjQE`42e*nnp=A7r1Guw=xPX@xkXz8?BO~u(&$y7!+=_Gn2-`NbnIUN=MKOITRL>5fo?C&s8?D5>X64ETH5zu3Iw?>d>NaUGe}xpBT<`3m@r*{|_4PBNrduRK}>om_)a`B%wbC6tweB+G9<UhAv_GpX*OcT#>Pc_G<LQx>tMksM*vzs2e?T6NELYP_aoNx`rNFva4a7XhikEp13wYEyWR2)Y}+yW^#X6%gHmbF$$Bvv{|6<FtDI<O@s{2jy6nELp()>oM;z|%z@I4{;vfuE-o79?XQu&$l*>^D{`9VLO3noDk(Fd^YaUw^dbv15QaryL*}&bdqK~aCoOD!=n-;hYucdcz56mx!C!3q+UDzIH`A$skRFTIbReoPChy+Eu^`&ryL6dSVu7(OODZfk%}2FS+POef+#;0FdglPu<_rUGs$i5<x0DC`^FFueh+mc&`(D}_B;o95Zab)_XAXuqNc~xw6BlS=o1_KZh38w+g06OIx4^Fw-{6G!#`_qHqR_~WiRunpe&1no7)k(!K3f_oVvwaLcm`Byc&>Y9TV5r_iZ-u<<;W$41ZJsjBW#xqcn1J<4v4v@<BU<LTg3TQEb0`wyc)1!<-<(G943&Dbq_-d#Qwo4Q|p=(ui1CM0j+D|OPXauPwKld!gRZjp~-oP>b6T|^Uqb6JdaVDj|gP-WvBlZ^!1E8(~qzL{iBsDG_jEm(>rsN6Vyo?QW<bMA6#e!rfxa%*gIFPKf60>eYLqSewwlXI->+}2iKT6ri~PbaCD9;&K-!?FR;mpr=p4BY&f~4415^m8m;U^O~Rn?A_eEcYX7@}<J=RGJeylzvE9%1?saWuY80L1KZcyfbYoips-x&usbOZP8x$EJLFxD#OVMo-d3}QCFf1mtj%0WGrFKuTfLRuXe$jST%DJOc8GulAmKGsS^QH=OFFt^2#be-uw{NEf(Li8eq32cEb2k6Opino6Zk*vasAL25abY49;?ZD335Z?RFta~a+LtrTAtk%ikcK^p=9LkI;lL>D@K>M5K>V<3vr?-$%_^?jRoJ85BcZC7C83BJjKB$*S?0G4dT}6~6b5`*!>G4&hmCL<0Yb*|wV4@Y28}%=8SSijNo-;pQgYQmS_cL;t}7m#DzCn!0|6ToB>GD@?0|PfPo_b3{|&;sq>@yhiZM2H%Vi$?wmFGjm}vT72d9<a2)A$Vn6krXi<{R=EjKD$hlFE9qiI)AiUqWtC3v@!T4F=HYDFf6kH{&!ABEfH2VfUwVDE|-L7v-v$0-<R^;uG>f<wcLxPs=1F(KV&V1u?+u;VM>oD#z}-BMNxmD6QiYj1SbdKojT6mq?HBf`{7gyaktx6ep)vyZScCsQQLEdW<doZ6eLhLp-T2@#GJhuK9reqG>@H53`O_iqky30&R!1a7#SaU5`8=Gf->dJBYT?UC|K=pkt+9ayUH;Qscuck1$5D_0Kd8|@N`bj=2nklp{W4E2;|KrH!8I?rz4i2IJA76pwS5t*j*UyUimU)odPDjD&v;Y#VPH>5`gEZa+an2tv|bPUx5XU`3_e&`l_C_R*!pZg?Wg(qwln{TvZf{@f!GYNP_&{lUoCx}0{Y1uBv3D7%IWd;o>M|*s8<E@K`N(!#)BqYIay@0sbUz9xp754g@R%TakDnRyt#0IP95S1v!xZ{Vns5eRsv&AQv-uDFc^EcRFSdFb}=5ze-{-a9VrbFDh!ux#qqEFE0(jU&=teN>(ThU8Yu&jN%D;zv5^>!melI@>64Azxn@8e`qt5a(z^)H)=;A<Y^5~!A6KhQI2K>sI|FN?~PONlEW)%?{V6uKpsIZp<&-NipyQ#@)Ml_OtdLHr;a%L&{Q>sn8)v;jnKXvAVCu--}flQEF*Q|$SAzz*Ng=b)~x0t8TIwf~J8w1=-kECa1R?&FwZU>~Y)MOub&1~!8$9IJx9;d8MC=t>I;va6<Xpbh3#JRi8)@wA8R1YDrOOqc>5eeyQOkN@X|C_Ij$$DV3uCJZmwc^C1a$6HWnN3P>yjzT4xWG4|?->Uvjg$)?i&!V+S?LY)edj4uy`hQWOCk7LG&RSyX&w5lRBSg^JX1sjX4t(||Ur^kadK%S-c{QPWF)$Oi=NG~W^TR&ow-A=gZHWn)i<5s#<WbO?5;w71NpF{qzlcyJxoDzPP~f;X$;1j^c&Z%K*6PXfC+B)0yQRyFRh*-#fUbVpr|+>GvU62mhPmB>Kf%Ec4Ss6114Ydx*(>S6Rme2huiR@i5GquXKdZ>oBk2|Qqt50Y%P?MZJF+1J4Zw#Ryv-&LlxbE`#vH~J?oVi$a~l&BYk$)RCqU{Ao4S1jo4#~UKJc(43lfUou)`;4(yxLW0pou6MN9iX$y#$?=<wLp$s*oHFDS8U!8rFLd280;MA)?sekDc6CFkc{dOi%1A}@fhjgse+osuVM1r+gVO^ESmw~GX8EFxl;5Wg@t!ANj5s{rki%wz)BA`h6eMp46n63b0&9PNu-8iWRI0gN2Ww{cYMYB3yd((2lxnf&Y#__rqxqksyYr4g>S=`FCF+4?5%%%=&Los6o;a@l<C7*HbV<bbKuIUFq>Urye}oM;CZXO$`9u3J<<<RlbKpjGR^CyhSCEXCQE`kWT{KN_e;RFIltE)v@!uf2h><jC(}hJ&^&XIBm9akszSo7K;{DHffz&cTwU7z8yhfDZ#IveI%*q6r+#0Ar#;5-vU3(C)YI6XHCQ1Ed;?O@uJZ@EWMr6V8VYmP#S=;HgnvJjSLF2Vrp_0k=T1dz6&c1@cO41ymUB9zg3#ipP7y2Z;@thpUvA+TZg1nd&^as7cg5YY@JkJ-ehnV&)V$t1d~Dbx5g62Afq98rQ~wa7IG<G?`A~vzx>1sD*9H^zA8|$V{So0k=Mk>?Rrc#^O3d9d)ROp?uB4@exr(U%9=YO^{!DuK+v1gfOyKFqBP^w%l;VWRT*9DS13tc5}p=)I(hKB*yBXFjR@>6?&%YC=#&a>+HG>2ES5+*OrQ+GP_+6Cy3{=(aPXN{TkuZEP$|rSRJ$gxOLT6s&TRaPfcWgF4{{}Lj)nAO>&}1c^UacYDmb2sR36d{En+?^zrIHE~?v$|23Ktbh&!EC0_sk=|yOH)pAcyljbzCbHN9H0w5==$SV>BY9g?L@2LRT6S&Jm$RG5rum8!nBontIDng?1fIP1w_5%$F&&z3(L$Y{UvDNWTmIv%&jKR3D3GHniufHj>0n^tk+ktZtn?w1ol5M2$i{(G>A_QbhW&@2I8u43gUIUPJEeB1L111L~gY)5o8*o23ZKf4=W7AzbNg1+70%<ql4!OzvAeG5G4)=WA82^LzH$wMKmBF)d#lk7j_L%NOc_|w=kW1dt@OKUT$}@&;1VP``nuA-`s{<9ZOh#>qQf*nV1PH-_H%#@Brm5f)oHz7&o686h;k5@+W^EHm0^PcK#2i2{(<8l%wXH=BBYd&qksCVMXE4#=G~F~gd@q#HX^xEz0mBnw5&ENlRn`n?fP<~^j*gTEf8I3lyduCU5~HiqIf3-au+n|NxQ<l=L`<>-<l_<-U_GiBVExsv1G3RpOor+;vLqQ(%Y0%M>KQ^3_1(g-wwOXhKi2dT1(?_O3yxRq`U7j5hDbURVB!!1U%92?UOi&=L3d6`jl5i?<Zom`;~0y0uvQ);Z+|~sY0XK~Kv?)bnJT=)If=irnpOpF(3dY1aKqeb;A}d=@-ei-%>%UoF$vgoc#W}GkT78u0Nb`w8|2~yE4m-SZ)h<PZKX@;bPHUW8-`T^+7HzWW!V54*MEdmM}mI%RaanIn$hAw8?d@7jAG*aCAyDciTRk*^5^40A(-3{8wm*aV%V;bM!c2P<a`Y*0$H7KvKw*aW93sgc7TiN8a^0xMNbjTekeE%UWK`T3AzV-A$UZ15WZ~7tvEAnHC`BvMKJm_c60-cSvGj%MhBsWTq{(2LQATvjI}uE>Y{vXA2WUI4tcizp52gtI~;GgCb(#Jf!#u8n^eLN<tfxHw10vA<Tn((B@Mc{dm(Vo^2tCb$qMm!A*U^uoi92W4ve*V>*ZzHu`u}Qlwo>3`6_l+!A*WVo)H}0uSu$fbary)_PtR`<eVi7JQFDAI6=H=!2)t${s42JPZIyeOZO8uQ%KOnN6S2Mg#|~5kv#=`C&kSHrNGFcakBpXDXAcK2?34DO1<8aUFOd)xQIU#%*gcB7Yf?hO-yEw(>-;`{l)<zDN|(_#V_yyB5GP~<4VBaUPv2KH@@WZDK8BFlxN<V2LsP->scbxLeK7qDRoOd-eDZVqfmJpePVU2J$dj_H>c}x3?k_;zOU!rJBn6Op*@>XXx9UC6OF+u>?w_f2aqolw0fCK5X1rZvX`>)>gm1N_s;nuLkMaLSH?!*{$Nr}^^3SHj^~YOybo#))k*eYKf4N9`_k6X#rXp7@CzcBCtcy}`bbYc^=_UqT5;avB$UMFYeX1^aXVqG=7u&-bFof`<o~zJd@a6!(u?I-)!+GooHF&+&qI&_p8a)7W=+MAC?$X<6=^XU0Ma!kw~-OZn$533K?RzSyI_ZYcIyH<7(m39u>-q37xZd}Z^M>if%g6dQ1V4VgbZ1oqR-<pfvlyW*bDDsDMxcLTLm(i@bgziW*#G<96Rf{D6B*~5YcnQ40KulU~<^ON<tP6Z33!mG~t@Ag>PDPQSmYxKl>m*s~8TMK$(+3PiBK!lL-Q9mzaC+qPfa0nFByLEwO1hh>*_Ukd4CW7LAEdZ@Rpy#K?N^Z|h83C%LvSq8F6L$>1{47eDn?Ema?4a1i%)AJ)|#qzei*3;-4cA!(t`cS$_HEesMAieW{9U?Ptn3kY=u*M&q?|Ns5n)Im3``C@~=M2wyB7vHOuoL4{SK!cW{|HJqoZY4YlGeAT)rbe#85jU(<p!F4&tZq*kurOWkqq$)cj8`Mr2+KhnB@IBxQ}ne?1x~7}2)b&&Z6FqrW6yG@j-{)W_cY9xTn&tGETsrpzj~xlg_<yzCIFbWz538LP;gTp<47+3{;<Cd`_B{E&A4K8s^t-U*dl>QXW!KSu2bLQkyBczXC&6r0EFRyE1&^gjvQnH<6eIacg{9(;6;3nT~v89_Yl&W@!LCgav?opZz2c;DBPAPkEj{`uo;XlUyUkBU%Vd{a7JDX8o&7s^g%ZJ4w3~AKmXOdWcwbZqD<~~HmI;%H&J`HZqM8-6G=zmU!s<dJb_z+NW-v9rBC$k{#@8J#s`bNm|(w8KTn*_4`=pjvQO1}JO<`J+%N&%k1l=0VX)znd5r#1iYa1ul|PYEj;5Mu6r=c5Q>3RC>H&%Y?AQjSxkc*a%9P^626X>tqznvTeoX$pBrdNc-BBLDF5hXSL4PL_QwFs@%+Rr@G$rZ=;XR>wV!F!3x1W>^mXwDEUUM1zq@?ZR)S$9cw9~Zba8G665krrdB61=DHj27BX>a<YUHT%vjDbS+uKGM7m7*I`tV#XGpIv<PH9V>yBnXK3@FRhZHYwxi{TMr>Rn625vjS{ZfL|3DZq3JqT2QaKC_TUh1O^s1B#gbxWx`?7s3E~y=@_m{)fQb);yj3~@#p24@Kj{elKAWo!%Q^jjumsUF`j#YPG6vG?ooTdwJ4#jbYz*a%Zk0b&KLU*DnE}qZidm~)sLCOaRWWg80Wc?;f&z&<S?95DEfY;ktWHxy+t$$wL8Sy-2um?Abdshi8sXC-dX7W%*rFXK4tNK^2|{&zy}`1Bu)uQ=~Dk51gS$)8x}5hQ&pUBCg2s>AzOaVo6$I?+Wrn^DZHb#V!ANd{Cq+t1cY(%V8NMvr0x11=y6v284pjBIRn)woT&hQbi=<SMqN<_A+AFrF1oSIfi68ebMyG$j!u^Zp5X3YarZF+8JkF_=bnL)D1DB!))r1{^u)vGPGPBMF=|)c%hUE_2{feK58@P=L;ASsB|*nLFRms0K}_)8T{j3UeD<2&XN16W!mqU1>&ZmBHXx9le`jvXN)|WQV*&$fpDvJSeq+1G2LyeLZCYjogh1YEQkYKkL49K4r|W;^1^ut5eE-naj%Gh$NT-NJ{m@%omZ1c3bdj9FAJev}h$-gz(+CSnT}0PgK}0+n*nMb5I8UpKuw<X(_}H4rq$h~KsLdRZe1~V?qVp4oTn=~#(OgCQRNsDtiazwA0VwNv-sJ1T>p_V!_;YK^ZH607nQ;hT)?W1dWk6;$pvm8TPNXT0@}9Ud@=3GQ#9zPj^?VP^Y=h!A@mP6H%U@6XqFAOr&A|w8(-nkxf0oVL@WB=M+f_1Pa8z#AW}4}o3O9Mth^ZNdc`%8biQiIkp|m1%SwY~K_(Zs32^vYAxO&X2ZgGkA7$9t#ua&(Hx>RN<O4tHH9VoTU{%y+MJF^)5+Dm#jYW?k(VPH=Gl~1bVMZ{%13g=T5v@U&2I=b@$*+8YD?^E&8G;o#^YjNcka9s(XIeUHn06QWB>ych@dUu~PR^<|5Jdhp-aLl=T#mXJkMg8Ii=3K#Tn!Gw9W1Xs}xp4%I+cmIx^<u%A(J4NSvM61aa9#c6(Rsy^!&X|^P+pxfo_ZSOxL3+0{O#qbb1`1XpF78|JmTG-zYTfEqVThAlo#_3aes&=GW?2I_nPNN2K8Fd)8@ghQls-wzBGINL5;u3OO)HZA=6(uwLtP6BeasXf>7lzrmr{m$5vBse;=!-qOf=Vp86EyFsJs^4q{aak>LADVn-yew50B#f8HPQK5ZN2JM3a~<8kQ2*dns_w6?EF=b91@Qnj^)CUv}2VOBj$?Gk9YQqRNxFkbCNWY)hCU8;GtSJzA~K{9S*4DY!TpnaSmEr13h<WY%;`AlB5+B&$1JSD@G3HBJpgV&WLmV|YWZ9uEIEUQ2_Bchh@aBa>H;ksG*gZm2+g1@rsaNNvqut6sYJh~p#te45)7G{RH=H2i$B~~kAe#cjdYZ!ZsES2sq(!3}S#@0i;6l<<-Ra!CeXDgni9r<#fLZHWSr$nGO{!e-xGVr32w1?~EJF;s8i^B)kNfErx@*hI|?OwVx>{cKmQ1E+Dn3+baR&?kRGjy8qdztp9t~e;Gb;RRAOA9nqgPib}Koglx2oG6W8Onr$u(<R_#FFr252VzFP&})(?+qQSn;DNhF<5-Io*E8iPUR&1{+|*kj~P(q%M&*2;9-Nl61mztmL!6~z+rTsf&n}R{FZiW+_>@>!U(dV`Hga?()_u>We=jx!<4;J;?Z|jPwbJtIZk53?Si!u{6TS?n+v&j>>hGw%u6vH>+h33F{~qepGGfr#$t+6_tr*E=Q@+gaLv>5)m3mlIX%`RkR7Kp8f)spW%PD{s`%2p=f|ki;HU%DbLDJFm^NREdad}<O#s*f{`HKHiPBzULSGWmy1>=(tKW$<nRdxhH$&q5_R;s(<%dMWOJt8?2-jeU`$l2t_F<l0KV3Z($s18zJ&o<;i)w2FuOYqgl-HxiBOsNjjj?hZ^G3=SLt}(2O{f;zRniYGcKUZVU_m8#_`VEpwOx~lyo1H%NRsEz8<On3d*zvD(WYZ-SUz2!saR^79eGUHoS>0zCu$(uH6Txxrel){7$XiNYLwxcXrEB7VujGQ9ZbQmX9=M2X$nb#7cET2m}R=dNZ+GeHm#bfTmbjsU%T_<#K2OtUI@RdCm1dKUDk1*RvuzbZ_gW8b*+&Zvvfq<#d<hTvXd`}P1Y^>jQQZEpQ_JD!j5S5bt(@+!z%yop^&wK_2e)gU^bCJ8BIP_wu+_SN0PXPMt}f(1eZia8r|DK+1n^fW1SoVK1#TrnNPO)PHUhG3q31_+|9l4xFss&t%!B7o5j;n#?jYPO#QPmjKG=n^{>JGe1Ae_8%zC3F+AIV5wJvnaRV(7U?&X<kq_Wr^d_q5KAk14Gz+EUoo{tP-iGfeviz{ocaqe}v^^~FWxD}@nTk&*S$^UCWVNBRf-fh)NJo6_hHP6mO1$P}?!K-l?Hh2gjv3t8)lw8Yw@_3OZGl!dI)~}<)b>MVM+)f;|56cj@^{ZO<=1^bPUZE9Ide6Tp;ZUWZUIV$Xc$1i6xDP>cTzXYWpLEgtvAtbV8zmqBN~fH72h*0%2HpPGYS!S^ZI^@nHh#mGNqJKQphUWxenX1ZHi)3Q2+u_0fYf(0VP7JWFcvm3Ks6r?7>11T#Pgo6VO;j<~iVDL{(G?kpMzgL{G#*93-TD2xvIm`(~><UUrzgjqPwXmz<vqETAdi<puPBOZ|Sww(q*BvwCi`Hn)iH&bJ-ev8Hpr;~+RPo)9OQ{fpSNd2`QhWwNqMeC5xL96B-gUHiGYTikG2TOB)p<GR+++k3Juwq}hpr&ojs&1Mo{@)+^i2%(JZvNC$h*4*DU#&_xK+<!aYb?H{ShTZJezgxGT)v3N_qcF7awdj!7do_M<#r^e~*c!Jr?`B&Y)woOtAD)iP2Z#<8lM-cioUVCmMNCd*NAKO%5ZPrnw)M;ZiI1<Ts_fi1H~KSjVrRq5v0#P{0-6LoACS)Hxmh(c8Qng=bDsGQ|2H+6mw9t}YdUQ1_SM^3cDwG}x~tn<+OE&NtzW~q*jX}cK&iN3CIQ--`a8R#0IgSdZFSjPy4J33HnwbKr<>hCpN=(K)g`ya%H0~5Rot<2?p93IY-aTnBG#7K>{Ri;Ij5N}lUbiLt+V9eH~<9mc<e*PQtGhQd#QjY#K!ZPSWGKa6}!v~z?q9xQgX6ds%02eM@AD+)r_htA;CVZrX<V17a1AM)qg;N_O{@-&fPCFE_i^uG*vaDLiZ{TMo!PTTzunh{x`y;F|CV=8&Nw>q_8j?Zdk}J@X!I`@qlzjgxH`kfWiP1VPP+JZ1g%p@jR;90D+lCoTJe~Dgp>VpSY@-mTJ2~#k|K;h-3nGpsM#sqeWsKRj!f>05C?QH!@9cp|C%?h6e9yshUf-v%J{pv_zgUIxNhfBQXz(h7eeo0OH`#4Gs>0Dg{Pp)<o?M(*;ag>8Vw<exu6kg(lLdH~f;RmPxm&Os2$XRVG>*F<GfFucGwA<AMc4sdy#C%;*ZWQhXpORU;wL03ws+X(9&zfl`1-KmcT{1OR%Vix(%TvT|O9v$5$FA|#X0r$#$2gZgeBMf1M-)wHK_j9_I;vm)p+RpD8PFxl$3a??y3LaWYsSHlYmsd=NlQ`Y%8&haGF-MlCaIM_J&V3icsk}!JqP{Bxwib)7DhZ0VZxQ4h=z`!3?c3mNYfaDm3WR3xZ7g=#DGbt-<v-QM8q&vBzs&k7KKAcE#4N62zfOt9>lpqT&o_Uw&<Iy7&emp)CNkr;*ePLn&0t%K9Z`iJc<bPKS79tvYr;F!fm-#c`6)PbXZ|d@dO|EwApJ9tdRRDwLq$C4H*+7ASz(O>QK&7NU`|>;dM$BC2&U0Jc8z*`?{cPUJF12}8wRIm`E4#Nd3Q%*Z?cO~zw^i5H5f{<5Tc%4^ZR&`vtCYL;-)t>WJ$YYUDyz5rMLBO}_ubsinK2!3eWIl3Tw5FW>bF0uYfg5*nsvW@Tkc$PF32JNyS8-eyPKMN!elx0&Kl@#QzI+nL`E^zK!q(es3f2T(=1<$h^<$$VVjH+7ZMo~Coa{h)=P=YI&q;k6HFE5z^X73V5Sqx#59pi&MM63P3$9=rYXnSSM9Yzce<vNs``dcv#ZSc+GMNhu1(ICoE+_SNNq$S3=(fIB`H=*ip8Q?S=}1vXc|TiZr;<4wRudX1+;>)f&~<!s1+INLnJB@GA+zvq$NUvKqMma0{XBBLUeRcpA`cr1g&5R*J$boDv`l>CfIyf6$!=%BjXz*S(^|RvT%VGV3^E>2gKf#6&q1+l~6#-#On;#3?l<Y)7pODN1q1>2je{z70}A}7|NO+CWF1Ziq|303CSorvnS%?*`~3z?5CGfeJ=7nP>9KT*%udec_t>IlH1nVjTifybq;V$mRVei$dV~*$ut|3CweFzKhwZ?7%dcvO2wPCOswT%wLBEcLkfxKkyMGnQ2BVgER$vCvrYmdkqAUxrS|tr#VV~4AIcX+Y1XKOM6)ST6h%=K2nY^}Qt?K77U^RmkwQuw)@98EkH)Bkx9PDW5&$3(5G2D;02mk!Nr>`rFq}m}kSg*6w4#bs3(!Q=C>@JKFk>8nhA@Kw0RX@NKmY^)FWZJ-iG<KWJ!+!v&j@~QR{h4^5JGe5r|-RauNut~<QoT_J_W}F+NI+4TScFB7I-U;<$Vj<)<jf+XWnjzxI_d<G#@`_rAYz=ey^K4<u|H_zo?%Za6WB#GH$!50O;l=-{~9hu=2)%sqS;DiLL*k1LBy|1B~@coJ`Yk`gHC{jz%v7F^!9o00?0KZ;N-m0Dz_jLbRV=vNhpeKu?N{yw*ZLmtj^2y+R#MEhsJ}Hrem@m_b1aI!--m01_~KtI+yGueE1@yrV{G!XH-Lr1(Way8>Il*hrrPX|&Lsi7F&aV2EtGLOdZL(H1NU?VQb`2{dOlPtyigt2WqqPZVn=ua{euqd`aOATNi-wa$s4Z03N*;@TXL6BUKE_3WfRfZRv#qZiXvB%`i0BvYN1Nh6l{L@R#CM7v3SDTV>H{9khP>|H*c8sU;|*eeu~K)<tY=*H&aD|tDUnAp@Ps>=k*(jkg!CD1m0(RvyE2aA1UT2$5wr~;Bu$Dnz5(kLIyUIc2P)1|}_Pd=v9kmwupkPXwfz2GIUvdOMS$^6Zgt(Ml@K*$<HT=;p0f2^&7HiD4XE;8$Ua8yc5MrWeDqms31oIGK`?xlsoi&oC5`&oZR->hM?QF8Lw2bb#=y*e%%#=32(I;#s{gxg40PvO{S2oLw-dQ~FDxzCkHIgCUMh(tyxbTp_XjbVLli=J0vgS>bTyhNgw(+9npW3M6w+`AP*v%C^ZGFcC+nTK)W<LnpnG>m79u*>vzo*pd7)x6pV)}0ll30j!$viIpB&NMFz^P+(B&n9M0@kP#oZ19`W2oa8M2+FG}%$sY90y`j-^O5xLfS@!%O_8oJD#Rv+o31Rw?rBEsRmuruw*(0+Fk0+>j_l1yl4Y>pR_q`GKRtVr!!2gqjfT<`SOJkKrI953$^D(?FX8c=PfC~`;n|2zca5Yez_Ch$L?LOmfsr8F@3d^K_|(9Hs(2GfLs8NV1Pbm)(4okpEfqn8lVyeKzlSyTXp}+my=9mAg||%-18LRuw9FMl&qGRBuHB2CS4L%&D8#w8b;KNpc-a>}tTu@k0XWLqR8hs{tjFO%)AqjHlhk?^9M<KB2sBLsUUZlP+qlXv_ZQSzO1(PJbQau>9_AY53miYNl`oY+NXMEZN(Y84n{jR(1$v#7(TG<Sw#DW}BI}+&kyPSX>jIEAEcM8J7q91=Q_dww?C6T<rVF4$b<yq)0~bdb@8WC%kS6%+NzJb+K2%bv#DL@YL_;H>0e>mm?WXY)z4dU3iX_KS%A+Iv?L5&}Cra9?Jwh>A;s0C-Wq&_|xu4RZl*n_*LWz8)ygNWK&Q*^1-&w`w#U5@J8;IAwrowlL-Otjo9RHBt#$$#7oCVmZC$Tyu4GQo03dFxR?mPScV(j7zQ+HR3{qR6*vYJZ6s)y0S#*LUi`vfLY;BxGf`N(6mBPsE)4;Ew!5sdW=!dUlXYMm+$$$e7sTOncznZ4LZ%l{1AkNp52xlNmh`vOxr&#ZIEe}xq|A-*p2?4$J=MAbLiT$#6GS#{V33WFr?!A8!!RaopKdb3%VbH~F{AaL)EN@H&ZkcHECq)bN(n`QaqZOEX5eMW>0yMMCKwu;=50Bh%C7ptj;og>XqcbV9NMExNA76RZEH9XMg27ppLO7_=xu+?2pQTyuAU2Qt^vuc`^B$kbmJM`s7g+)&Lvb3AJJUs|Xhg-W0NsCn~-OR_7B(nMpIRHxXbWmBGiDvX-xs1nK4Y5ko8#`!CDQqgdnF3^z??N4E^}ePzS#3!@j$0NXU=|C~V{gt=p3(UWhUk+j!KeUnRKlN7;^m)eR%sETOyjVM!5&19DmNh*b&-LlhA9l`YG{ATbAILSBDdx9^8W;H)1{4)5oA9i{8~BXTa8ckQ)WvqTjz=7Qeg80vMFrpy!f~xlAE~(w{iVVp35kdcY?MYmSlWhof;2>l1|-M^okW+D@pDU{%e>1Lf8h)R~4Y|2`)E8gI+>6I&+m7v4OFS`Q+`jGn4rV95%8Sk1(@ii&8QN`erU<BThjWnqbKA)M@ZvT_f;#%KZ$5P2aQfHOv;;HN#29c1}4pwCqvFYXBzpH%3QrhNhE}Gdn<I07Ximy}X=@&`JpK7n>xpup#)sU7Cgg2ZJXpbK?F1_jo<U)bIT}`-;ODgLmo!-;5Ep=O_XG5;JU*|NG?>P*nG(rwuuB@p0T+^2wDCqJ~c8XbO~gqeKR)7BA>R6}>@l81csP|C21#=+Onp0tajwd^FZ{=F~`w%YZdiN%K={Nw;JJMuuPs^|KN4hTJ!s^mHuAu{ncu3kD67Q1Aa{rIsZ6QKKG(dwyN8&7Q}hY{vj^HrEifGY0JTLtRz-wht7p?o{%VT|k`rj6esTEOA_(*PNu8_JIA+`1(9tP%myemlXQlG;w3ahX7~{(GIl&=!r5E4=SwzVV*Y_vzOn<{|jeGllQzRC3`weC$Uo}NHq>}M<72WB4{cKM;$yDh8ea5#=%i!1pfFG)6&3$=(iz)2VIHHA-kMO;vR|7E$pi-Lzg?DaRiBve1~K#7}=Ql*5syUX>MDd>Qv?C+Zh(4L^R01@jh4N#~gNN-He+1(};8c-Mbe+V2>L{l-q_O^h@gjz60SUud}Pxi5@SZOS8P<#Y>Bj?GkZH+7%4;!_H^efW$mD=?zzUpvx^(0EJlnd*M1ScH6%Sz2e%ARBy4?`hR90%+_$izVHRwE`+a`I1D^}2-c@fJs;(<+253k{6mJuO1>E3Wf=W)A0cen>kN-%=3^+C##e%oobQgFnLfJR*c~@9GGC?vS~_}^tGWo@F8f5+q$N=!z$qVGy?!f6+ov;#jt2R95%?B(F{1qY13&1(w!<Ql)8P}UuNv>=&=j2VBqW8W`f1m21;!UDiUu?AoNwe~uNiqLmMhINp-DUuaxf$AVbYV?xK+*)KU($z{}*Pk2zk>sh{IeiWg@K7I)LdD#a7r@geonc+Np+0d8~a~eTn=k1q-`47b+KC52dFhRkl*nR_<T|p&?cee^w6aT|X{MA4(;6byz?vBO$&qt;RKTNh(+~@OuFb@gw~r{_#E|_VbS>Bc!!)?a+{15&+?kHEXQpB&Ce>%f>`vuyrnrDD*H75&#i!vG&r-Ru)B`742bLi(x5)4mSaz{N|REd#G<n^Z-vr3m<dGnxELh{bUp;!Awfj@GP<N0gLTn&|lg1!gh-~J0G)qMPjQn)SldSqd{k}F||3m47!2*4ZIs6B*p9lF(i^e>buj}M8}RyFg=<FAH{SA9pQh56mS<D(Gv{m=ETzhhV|y`_IzK39ce~g3&z$!?843aQoM9+K~w=HJ?mjkNXX}`6jhx?Ry)5_`ouT6;f{O}N9?DMe!At{RSxbwD9NXqbcF;9tkt2PCw3+J2Wy!`!TQ+*c;!OyyrjG`A?t2wM?Sw4Fk;NTK{gsy6O!#Thj94C24+Ts&soFOqR!lKng4eV*h{oucrj~nFi(K(wc|S;8pb^HOosQ4gQ5|=+8UB(RS}kQZxyzObR5BivEr!4N4nE9(`@EEN>cbDvnrv!F?@w6Ir_l!%Q%o1&C2EKRl~?_UfO)-#1%KS^w+?Ka&=G9mZVomCa{^A2w7qv_QcJl6~ig5LFo0%?jCO*G4$b1U}W18W~q3wK#Ch?$Rn8l)(han_r4#-+zZO#;wqPemh)9#=W#T;=7Ydd+$1uyd;D5XOW)RpMX5$Z+a#2~3?h}G)H?)A4x_^zjA@G=7eR>if@9otSf-M(BlnEV9qc@}ZANZJG~M2(6T$LhWF&TmV~QbZt@B>jxPlo!8U9c$%vy9Hd$16dCq;^rstP4)#tXQ>u73ckvRsK;dAvf>RJN`(8GmNj5P&6Hi_62b*D_goI8BOF0k1fE+3oGMb|$M(+Uf}g%Qg!U4%{78Finh7MWY+ANn$csl8Dt3Ow>0cX|s6`5=Gbp?bnJ|KNs^sr(y6xSK~PZwu$IGCpgXW{;(XShFDeRfGeEvsTAOOw=~EHiw(0gE^#~nd#E#9Fr`9TcR#FF9%P6{Sct1f(@dT}bWxl10vWo4YW$n0k(S{wjK3900w32q$nCLm7d69a_uOQZ54~=|+T5LNYz{CLCD`XrGJVRB#sDXT&`<`xTvTlx{-}%>NzW)z=46fj6zpyR+S`s79Ql`AG5x;I>(XBHbXRCWqTi-$9)%M|_YyJ&r^HC=>YqcRIKkQ(mzE&}Ujg3Lv4fVLJwQk!q)08a5K$>ntYQ*zL>NH$sZ)j(oTHDrJrC5A>{ohiG{K~F_30pB8Y<C6N`XiS`<BbrQr}oXt30cL{HgqsiqH!!`>I_nY`H6pi*XOV#Jg1i&5ynzvtXaqfX51x+CfNeaHC+3qUWpZY69Eeom^bl@qi5AJVPu8nh5vNxIi)|(z@yp^&$9-Wr!c=aq9@*hj^pud-|b$Qh~iw(j06Sb%5en?PyH`@Q5crePn4HK#SoUIaCy0duz8EcU>_eVA9!P@e*D{HZW5dHO;k@0H{aTfgUXli6U;&9&D3Qwo*E0dNWxmvAB@+g37te+Ze+<l7M~|fdo;n>>%5;CEpOu+yS^-(E)CtJ$N&lmJhK-?bFNRVC|4kYC21O*kEi`Wc^Y0tEpy~`G%c4x$@Sz4+e4`HjLLYn|{+)w|^=CeKC@wLkaTLmPr+MYz3bm1d1a)J&qmYZ1_s5%QnV8WkJJN6&s8J!Tb#cg8#yK{MY3pS2U+DrWvZ~Nzue2rPcl<$kNtd#Q{Xi5z;hF3eQS1tf9C-%4j%@{GxmckByP;Q5Vxgwkj*MxD`5pg{zMZ!KXY2zKqqdV8D*rtVk?TiL66Y92EPAR9$n_UkS<Aw%!VRAqn=T?oM#~DI!1{P+7yZwU!Ve`DYX$a~HW=DUKcQjrpqBf#X7z$?ev!sxM#-K!pUFoxVCWo9>YTgDcqWIOyY|b<YvqHF>pmP6d0aE$wNDaXU#~-J3JX1@X*$XfCo&3MFY8qOj&UU6!Gy7`0ror6?v~SIb{uDNhl>P#+t6!o(w$76TKI8Kl7fkN8mJhU+}fnZlh=fht0Wg*u-M=pITq+OFD1tEu?dq|A8p+R2&JX$rHd>t*;9+Uv#C1)^?&Qrim~2SCwayFwqXHM_%>u~;QLW*e;_LBj@hAV)z(EF{nt<`v=!=2Q-fjQ0G*9Q~C^k~{Wr);f)5g$9jSPMCvZ*jaZKQ^%B(aH_OQe^?X&d;p%L_D!frZ9B?G<c1D&CM}(Dx}bUS1H_W1Ai7Z}AXB2N>X8yj`Ko{Ha%7AJaR<9IaVXlgKG0jYOm!&NV8(;aM!k9@1_1zET??iiu%!~Q1aG4!b8fE|J$Frd0>$kg4ug?}i|v0Nu*B1Fm%_uF`Cy2wd*OZAGzxayL;({h(OJ55(&?muu0ZIEnZ`BdN|)Du+C6>Cwt;I?GZMTt)>Z84t})~R6@~p`;aCwmC1_LIuYPe?V)m@8EbGEP|6p*?8;zyke(G3)Z=3~egQ>0+=gmDT`#S=zgq+if9@rd;`sL$j^Qd-|{QOmrZB5pPaQ7KG58uFj@Z!gYzYPGzW-`aHRR&NyoW{<VP=*{O>F*rHR2vWBF}|CZyBDpwsWxwZFw%e<4rWnIa;=Ep6@%XEwL@NTRtVjwdf=~r4C#H(;&<P-fbCOnW&%2&-a+ySh9f{$o<GDxp@#AnL<tZ}j1PE=1t;4e=2Zm^A(RaJOIuFUGi$+Rl@RbY8QkI^#Fo6+T-lnqOu>s2|5+L4bEqzQl9z*F?1b5>Rf1IxAzrDpr%ehc9HiMZZ%MGw<*@5y0_GKUn$Xbtg9vIxIA>lgX9V&s-=~4j*q}$K$`@8{GUZ%pA;-uPF$?*gMWcf_(deBk!?{l{x-=Q=f{5u#iNdt9(UJrnkw3n#OvyIpw3vZEkW+<@v3v4D_7Y(r2Be;LMEN!I&i4@mUtp)s2cAV2k&P7sY)hRnp{~70Ob$eE5B5ra${IZ?X_!Z@{ORV$KVhP84KrxTIDy4|90UxZYwFolh7g$WJjG2A@G$28rhGE`lRVBJ629SGXs!8veeMO)b&>|Q+8G2ErL76p2$huAX%1|h-|~P&j`by|b5eQ6@?AM6v~24IC(;mCGCW-j1Vq4$i$t4t=u}z}44Dp@3M7J=JxrYOtLuS>@Y|*t?ys{)MM~de4wy(P0#J9Q>Ath4m`jRalUIGtsu(+L?GMDFs0x~xa?w{r_Hpm-9Z<w`Pm}@e^KZELB=A0FfsLkx16Gx&aXL%fE^CthB6|wZ{NJPf#Ya21@59!d{GH^Sf#!L6JH|%@?FTu>)@7sbP;!81+&hvE1>r%nUGovBCS@Bg11&D#mWn<(%-Fgc7!#2}C3urVFq#rRc+g@wW0tFegtDigz@qSLfP`}Y!iw+)fv0q=@o-|Ic6^DsN5t6IJ9fZ#kI0c3ny>>!n##<DyzVE=lje4J4F3DTNV^{ibU!4s6+yL<3IyN16BX2pv)_p^s^;j9N<ojLQr)v3AVjX>(e13dGj#Ge7FxCiGJzJgCEZ2eMf;SHzQd>UQmMf{Rwg-bLfZB=@++6cZc4!{X`x4LK^^zk?N!|%l`WLLUDzcQ2aCh~cU1h3!8k)?@IL741K8d(eX$?9w+UL<#2VuKkqmxPuR2*KdV52xPZlK#poPS*WfO{64hJMY3{;<ou9iuxocrzVSIqEakBK<wtkdfeVX!V2$16H7qhBDC|Gd9L%UIECX;BbumN>_X>ovL1mi~T8loFwI6%L?*#IXML7~G6GAvSfK95h~Tr1L=oX<c#qAPf%K4CfR=w;%rArt+#8occ%CSANuS73P)PQ;C^MHP#6(XTyTL+K3`MksmQMar0(sAVAO5_!6w3KZp*4VqPrAJ(8HHKyzT_aa2yH=isQE7aXUxBoK#h0!Bez<DiNe-JdxU`TncDp<I&D{0o1oecNSWqR{bqMl06V^s*DJdA^&~Uha@AHOAOi`2W{3`Z33R;a45SAo~FBbZ5z68~!`4<#ee;_tklLPc;5;&Wmr#KZ1$zF_q98l-6s*2u+><4pk?Lna;9{Uok8IR)L5}0V}b+pf+r9M<@)rO8pLTBSG4vB-TXJens4CQjAq@C>z5_ezMRm1=}g3-P7%B-(eZF8QofTS&w<MLT!;!Rya`fWFagvlO}5*@>N>@5I1(2Fka*21THdOXk2efmw0N35nTr0GWO~h*mFp8U+UVRd;+9}qa0coY~XDmx%*g(DHN&Sv@)%LS@G`bgt)Ddij|<L_u>HCuT%rM;5)kmOC`XvD7R+nH-G54Mpg55+qPWnl-)$R9N}XqwxIg=xE*4#t}lttI^X3ryepTkv3<z+20*dq!-K3qS4eO#T>Le(3UPyo7k6#eR>Y_82J7YpEqX=6zX8bx8BKbIbWM`|8jBeuxqO~ed=RtyH*aVtdzwlGw3&n(8Zv~3#T>KPU48MAtOU#zW7(f(#@IStO+C?1yOr0d^fE?OjJsS8An`|EOBzhd4I#jRS?vWzBUv@L;<TfzI6hD>3(Db!V5$0bNL%nIND5X)w>0HjA%6%=^&c(5u>4;(jX^7^if@dPkW_ef(=vd-BfMCM!+i`0xJ0p`-0<;GG0AZ{{taF7h7Y~-es4tlD8k2E%k5d<a{H<pM*oYo7~XxAajO>a4@C7iMWJm~PDDlG5W{6vw6K~g1m7|bq!eq&%MqO2#sO;<O29%f!)WEsUrQ{NEgR-i1%<^?3q0E`TQ=fuWG@HWr~T495(|%v^)EDl00uVPvta{|I2~2TxL||W*4)|K*qCL}V#GMHH#Sq~19#Esrgd&)>hSho<_-az%`rydY&Ig6;@)W(o28|iE&F7~0+9Im(W=y9cyEci0{A5rre+#8PwW;i$2s4J@La1O26a1mhO06tvz35t&enD<dn+-6lPBuckDnfjtCRXuUweytw*1G3#?~>&ZLd3r=hBEuwmp5t@x(0Yn={xQ&WI%9X4iU$w14S#@?(Lb8juERQ2YS+Gj|z%3EHBC$e{sc<qiL_P@R0ZNj0&p<VcxK=&?ICx+#s$($$Cu(}mjs@?(Y<^Lq;N!GwD<w7}E~p_!R$P9HK;u0zi)mtShm8%c$KY&S$)mt1#H-h*_MuMa>W|H#W$^pAcApc*jYMMvWYlCYHIF?D>Y^WRR28Ex?U=<*2Jf=y@dTO|w3_9&OUk2<>A$cQP-aMxJfxbKoUOP+S<l1~*k)^ZxD(Yy-~h|dC9lIM|likm_(t#MFV)<fEM(2iH|OjJmj{d6|e8Au>f7M*xT2NA94Ng!Dq4zU%LP9RzC0jtfY)r4yL^u7I{aEq%cO4-ne&2>YQllzoFy-~dJk`sWNWB>w){y9K+(a`Zcu2kv#!%V6mQ`!xgollY2vKXhq!a7|vtvL{prJT)KItWqUI)*Rhe4dJ`7q)3S>f`@Z@N?C1;0@{h?$dZj2<FM*#DDceW@Lv#c;Cf~H(wAE`cgY+Ed3VS>k7~p?xDz$F}3Qej?907Ws$&eVKnB39ajOjMI0z~2ATtyIz|Lnsy+t)j~D5E8c<ih6V<417xi=Ox`LpC>l;TE$x@tg=zipiw_kR8i;N3pQ<K`O1Nh$o!Nf*Lhz&SF?3V3`tL#pE1^70SIc0RXfj$ocJCW`2*ajzqsig@}KSL3&Gh@J1;@LyV&tL-qL`fb*35a_b?V|aNCd~DB)0K`60Ndanm*XzVEoXlkbl4;LHw96i&d0-RSSJ&d&hu&?k5{bLpYa^kDAq*_^v09E16<{R+B!N2Mj_kDAXi-R^-;yt$ZAOWJey=Wp}lq@*(EKDi=NR5a2Nu;yr85TP7VScxP;dF_Z#ZI0pu@*A?v*UK%P3v?Q|0%x;{bAEcB@XLz}A3LUFx9V(gtcg#jnz(ujfzebXUb&jh8)V|#kn10)D9pN#~vs_5(sH7K$Z@$I=olFnmJk`cG~iKgX|>xAuHsVV+Pz;%*|Tv<IGJAQYwl^XfK@-0G1x>Q|P&S!uZXLS?UV(Q^yxk7rR&by~Ia*{yCrc_$6w~wYa=QM^t$t}|hzsW?Z?%pz@OP6eyuS|*qL4|ne_uhg|9~0ZGDdmoX=&>z!ofg?+t-b)iMs^Ni<pwVMnC#z5wS{9&cy|XMfrc=;Ilbu)?)4&U&=H#bWPs-o7Y)s*DeOHXyzWPRR7A}bz=nz2)_3snvh|8v;C@dJrOkegfKNBn%z;fvwnY?rio6;FUJ&A0#QAZ`$)HF1n+P{Hyu^Ccf-kv{LP7PZu@O#<aAL~{CIRS03ZpCOUYT;TK2{{u^&!J2(epfJ<N;1C=#!1tMt&+w?vz+j;-EvTr<%<=w*4(UG`+PSKO`(Y&ZMP0>gMlN=}&<|d&b1DqcVpMBAnJ(Pfd~^-cfs2x)awT)FXfAtrc$61NuH>lidz((%EAO2<JEF+|PeWB@?eGvMxW!Ox(kGhL^yxhNEyxlwsqU`iLt~y_9-*Etqi3dsrl%F>b6|k|T+XqD#pIadzB!C;4>|vcXu$`yY;A{f8XE=9k$ae)o($*g6;E$o}isC+N3u|6r5A4|t?k5v&<mpZmL1MC_@>k3v+wYfPp;IZ@}+?JSrr_(!R&ap44lc5y-k-M7`}^}l$W$9_GOJ=J|ymRFS&?2}ivnLFlzJo*yMp+U%51PTEqct4xDe+8q$pwI%3EEIyMx2vdzbHWVUPHVSUb&eEauT<4~B{;3>)TP#IF13)?U83pVxkKv`ZAP5K{cn#u1hIklSmaP@182Wa>-0mq4$Bf)t-^T}qm^kIv)(t`fNwvM{(ruG<Lft<t_S_=jE@IN+w#vgT?IlrI-oP(3qu8$-i*f+BKyxGdU4+u4atgE>;-_h=ObiRcUgCIm%oDMJpogv3I@LX%639cDag!De)3TXm}uiqi<}4^#^l5Rok?3^!hOhba^eU(#Df&JxXXDGG`rBB!bZCclH=$PE>c~3so_nKjEm5>B!LnTA#&tdr=tgv?<<eIQTf-L5xTq;`A&qAH#LXpg`cU?D~oHu7-)ldx!Uv%y)<Yy_S**L{U&F&!1)B0#*a?!SM^np3gKVH<Og?&*|PX21_4a>doK^8Gr5?wcCO=-7M8tjG%yP1%1lpX)g0`Ay%sa$_quirHUX2+QNt?w$*&?|i77kTBxh)zfOixaP(vVi$|=JOqYloKybVEg3?WN>B|pT;*biqPy|Dagsy`c0Ztpu=8-@tau2wEl<MmF<YxJVX&RB|L)=cw)<!GFNWk!Ny!5MD;{6s~-w@%5!4^zw0H~(z6c&gYeRxi*K{s26fKETkP($0!zB9VoD_HfYKX32yt6j=3vmc3peblOhiQI(67^ysdOA+1n1f%Ox^#qEJ;_1<p+VPpWk1W18K<tLh~PI;#KcGd57)*MbnMM32D5O$1y*bmnL6ox^~+2fM|tYUZ)*M~^|wrYQOJCrKJ-*NV?jgrnxy3-m{pFU34hc#5ciDo;$h*nr1E?eUQta3#vFERwf!@*Nak(^#Ll`GX?`_<pz>I<O?g5G9LlYfc*DcUt9{bxKzfoO!u767{fb2yj;St^b(*^OU-=V5Lly^l<AAIZ>{ii}yZ3B4n~N#a%LKo?0mksGYz)Xn}bX?0Iqg}=bp50rFOIvzW6bLNn!4A+unC1gJ*(^$_tk35BeWN{gWkf%SxQj@w{)kx5ZvpZw&isDk|4?1csQ;*q}gpHlrz}32dD^;#2J4kTd(brKTSOVOb5fb^)NW;vpN%MZRnI${1&Oda~aUCY;?rZe*bB2G7pQc400LAVxpMEiQKVczNG^P|fwAq?1JuAz1zr6-*$bwFeGxb<dE)iftPuO<iE7ll^-_drIQ;7Vc9B|H|9?WV@lrG>re#>7g<8?(-czSvSHHv5cy?iP$z7Mj>t0!KP4&eDCn(kjs3l%aqtw%Y)t$<JUch^P=p{15~XX{KvOO0oFG-G%BJ_!Uz;j+x~MjT0ZbF3HEugbS;44!fgISC&uRL?j-1ShOVhQ76|0x{5342!IOQByH?OUN3}$lZI>kEwG*GL?}YF(R$JESt0dOfRAyXBj-Z#F+Z#f29I4RlTm6%Jy=mLV);8jb1x}88L9Wtmn;W8&cO=ijnv&ac1wll~cw1XPll*7z|G&Ia9xv3~|g?zFsD7msOO$Myr<4+_N`+)kg~fMiX9$X2Q)AZmmFWoBGy|Uld2(k27t_UFt}nu>z($rznwh(r5e{{=Co?A`u#pRM1REy2{%}k2BXEfiP`Kv4o^UBnnjkVq-biGHy%3M8k`?H|kuUx8XHdFWtSn862*SdsMj<>nMW&Ru7RWPdT4Soq)v=+g``PnqDc(Xkqmc@t8eeVGyO|Z*aVJ*&79XbDOS4@O~E6-Va_)=8wgbz(k<i!Gl~%xe5fH-YcNwx|)q0sY?Mm6almr@08Ufq}fQKuX48$av*I?JAzMJbqTIbYyVHSbKlbAf@O`Ju37N~Q<RQ7UQ3AwILty9p`K9=QpdT--Iy5WW=^J5JdjEMR<QYW8jScOF7_8($n29AiIos-twMw`x16x{*yIc4kjY|zrD1Mu@t`35+t4mOL(w^Aio0<H*(wNTfJd%)RDAY#`c*MSmqw)Vc@Qdj#De1^y)Yumq*9%g^-&@YJ|D`yh8%+|4ZjQ{mh!v&ivT*dyo%u}?DoUCI+7r@wG}(0b;NH3NUeR!A}|7D4>rDt!~htK9~Fq@KmN`xyx@_%P}{Kn%%I!u?(8&Q#96mJH}+pi7bkpYZtXLOpNizj|1mBPzEo}4UASXZ&$RouGffeA$2g{LXE|&ejB@+Gu7x<>=CJa1y50HHEmD@uAQF*1W(-;E0hIoc?Np-3Q`jC6%jd0@W&ujyA$BvcB(R;*HVI)!SA?VB$$oxGR{N@*>m`nA)n)ECL4bnxugn7v^N|*Y54fS8=iTp8o#slE0xtGXsLvW8T%2_blAb;j>)n%&n!s_cAK;WP2@ZLZPeiO?z34E*YNW^-4|m2zje_u(laVkG>Kal{yh12%EWWOq4DtEby#nfJtY2P5Qq~-8w*S1Mp5NjKc2)HYteZv9CYo!cD!dfpVUGjm$qF<D1ZhRHtd<Yb6e})Z7&42yh%c)CxX9KHS)?LO*_#OD)Q&MhxU8XPHY1F~MA8ze3m&}8=gx+R?P_8$SueS>LGG&xU{Mlj&Lv(Eowi2JKfi!b3r!zSt<Jn{OU!?rx{E@hvdw`u{kBuM{_4Tj*$@CKlaoG{oP2_3Oh4j|bWJxnfU{#l@*bc2xeD@5C}(%W`tKd{qHF0d71NIjECF(8ahZ~yc})LErNy4mCQ}2*UXU7Jh}gZ&dQk3Z1F!OUA}=-*>Og(}=T0s%H8-+D*aOT?o+)=XChd(dQ4}maa+WCC(c#J?ZyWwyDwKHZsvl)l-<`H;pYD9z<`p4ig|Nm_GfBd@%@oqJvLJa_t}rAa>Qqd;ySoT%Dv-iBxg<>O6GtFVUzTDb(c!N<)e^B3HbQkBh=P7-nt@8eo-7Jo4vfd5idW1f<tM)4QRfrOgCCbtDl6{;`ZJqF<6^4ei}{v*C@HLp`1Bge{tTYt`KA>pBm48JGpm+3m0F5F(TcR_IT@i8zvVZKgv9PE1o~ScZKHRYa7_d$wBa@D50yxIuI&WM?{@!daZ<m@A^%Cf_xGPhbf1P-tc>7kD;8SC7O6qZu<fe{SSG((uc`J28Wm->^2b;*yeTJ!iu7VmD@n)R`zF&h--a>Ldv5b-TWj}(_@R5ydbYNh<W1IK)K{+9;l!y3*w#&>DUjU)#7aHw{hvb58+uImYqrsxH^*%lPnLstCQ40%wt}UnN+aR4CyT8l5qy&!QR31YdG#YYA$vWM+-4&4+4wBU``<7%NOe1r`K)k>jmzT6CIF*aR~_b5blN#g#5X}A{lo5ibu?9tlBQffa=ujjV(hS8q2`D+r)cc0zHxH4UkK(;y4hyzClR-O!5peY`5VWe+d-HCsHETIY5tZ5Xw`);tTMChYrL>Bkj%c6V1ZPb%o_*_Ed0~dUO=s(6;h78Rs`B1K{Z9-Ooq4(fG;4{!%7I)p`fAxL^w+S+8d7cjilKo2>lt&22_jC)w@^g%2iaY?wgsTpx%{U*_$i4B^xy=+KFL|u?RCSD+5#mLIW0+m9$hvA1x)6xT>h2+9gzF)}C;u5ao(m5muZ9ADkDmo>KqqMy`z9t+NXHQzR+&3Ljgik_J~l+6EXxTi>JN)9EXY=SVK-dZ)f#B(&vgN~YvmUZre_oXEC(wndipjdb%kUsCh~6xg!koHAND;gu3j3u&Cyeaq>@HP)XvPN-EJ^~0BN!x*Dw{5eq+l#Z}9R&Fy|I91u*Z`?R1x6(O$omSFnMooJ*Sj*PZGcXnqRzj5uCH?{`Q)M#FVwi&(P$Ts0V?vw;r#ZvP=-S^fkzBuQ2kVF=QY||_Le~*Ok+zi$H8#A%o%XN)g}wEZ)q1r(Ez80mX$cidw_NQRy&tzr50Zx}HtA%0ccdPQb$W8NR_c|$3VEr!o{M2B4{+Kv6Dl%}h^Lp1X2I(D>zJ`*t#NkC1#-d{qgY{3494^mgqo1yEgGeKasiguqMq|6r}~FRX&Uu7&#5Hm!MQvRl}V?NdQP5_liyt)S%>;8v3+a`h33TAlJ;$tHd5)=iWXBVtwp80UagF@-gqaT7XFvmvM>Kywf?2`R%^|O<DB(Q8Iq=~c0T?queI1pr<HNyr<RSf)+=F3<-KxJTcbrGibUGs%4H9W=GK@{&N&i!$c4nq;!BJKQO2g|F5O{~NQK-1k?{AbN#eEA>dH3SEJ2}8_)+w38|M@^E=+N5F6-%CysDaJSC}aY8Vsz!xk8<e%bn;oqQ-rXSb_wS$N{8`^GoZU-nx-aJAETR&(*P3(Pod7fHY-QEtql#1RkhR0meHsI0f>kw^OgA(+X2rHLdRS9{o{PliP}0?`D@v(YI0ADisDKPe4m<l6Cq<=6TxsJlRIIkx_ZF$K!F-<EeI9Pg~souUmh-P4u7VRrfS|H2U&AUioIlVM9O8uGPh6vh~?ZEzK8s(|`%fIm65hLDGQ5RKZzLgd&)~+##0DCFRX^Q7}M(ym3Sw>At?deSG~w^xt=>y`Du<Yzxnh*t*!b0J*pzA>lR4Th_TFp(7CmxYPj2X<$UMT(%4&SOo|kh2{eRmByc>YE2J_QO18f8IkMGbgHJHOt#LS&>}?0k^_C@K6iysfMka#N6!oiF?jIK4E(`!M)cMxm_tyRfZCpKFL%qTy8_WqzG%<1tZ8VR9MWVRRV=6ur|<|uCw#*>-Z^WbOmYcQG31SBNKohs*FsREQM3&Q2_hJ9<dDVE{U7P^?)d?Q>;(v<VSGMXX2CxeK6@0JmQg0zlko{g1^Q&%gJqCs@_AW8h7ZV+oyH?WWLq}>bEx{0(~^3hj?v;+Bdz^D8`P{Q48yEPT>6A6-vrIK;54L#r!E&nS8B_Z2a7J1Hc{~KOjNEu7mBJr7u1Ei9tevdriT(DTRf^C2*RRYR^F4!<Y~d*f=dfFe>OhS|2)_eM)0BjDW6OJd@Oh<{Kj;8TqXya;9aRyJQvF25s#i81&@h}^3i#o2{iG~#66Q7fj*Z99*Fn@=;IlLRUnw7nee?iK0O@_8jmMWnt8=4U$(wWZ|sli>Rl1%PR^XRQhtRflw9)A%-f@Y+CbR@q8Isb@i6I@kYX&_<MFg7T2Yi6qoU&9n_h;Mtn$W{;cJy<(`=i|wD+Dgk!EM!$k87YWQr{0m8_{?2-&u6qF1~$N|L)$O>?bz`5Eu)U763MRa$*Yo2u8F3KySy$4#sgZjTB1HE<TFh={5a5z%o^VxsUOB%Kz@hYWRIyqs~H007{EdQ9~~c2Zh->+NA}<n1NIwaPQh4VgL|2xNI~0a-E*qprUEdVX~tmACE&4RUn>YtZ2y)l=1}I+e;=Tq3eu-4G<upl<9)Y*ZKC=Utpu8PpmyF(Dx_Q4}(V!)YqNjqCNJ0)1fRAty403(6~(bu6%QsWow>(!#aIyNUfaT_eSm7PF^8Zg~#+_ytO1sd~zg(u8826Am&+!U09WL4<AbnpT?WHMXF|rVIHVKTkMt2?tKWfqSf>D&CX5prrRD*01~`yGIM-NmwteKy$e`1e8j?9#-h}?{#V&wQPMUIhRH5piNaQ9xT4Hl}v>h2!wF+DD(06Ooc76h;=Z`$%s+ZSLxfCGoR-eF@(V}y-Mkt*4Q)jyKt``&t(e;{UPI-8In$MEee$pc4?fqHPXkHPWV2hm-MMcX~i{0he)1L&q=?MG*W|G9RE$!otPn7_e-vNzNY=A4*A2+9T1CL_q4#+&s{6$9%wY0o~FzY!RSSZbFp$!V)UK-qLU+cr)baUxG39Pe5T9duIYh?vNh#<Uq;9secQT*H?<2arbq1p4$UTOTB8Xy^^Uw@7bpJ%@-{hF9>7cDT{SXEqtUn!=5QLVk)ejt8h1XYk)#N#h_E<K)3Rfj-X<Qh(x9ecP-DR0RC#MuddOj9j)>X`FGNddsxTO>g;(&K9D>M5F%9<zm<*>Sh;Wa(!bbCrdm)vM7ISbjRbZ7`|8kjYS4&a^GS@UpoRAI;L!)Fls?=p5n)b5R8I6ev2?>|;g^7ZP&!$Zpti0ojk=&iZxCUv8Mqh&u@`gpzG)>b&5-K-it{_g6pXT+1xo2=aRn5U3nUj%~48=<u$`huXxe*W;KuAo0@W3Gg1wJ8yLDr)qZ~9HW+p7QFu0fyb9cNeURzb8qp9w5sd9@PbbZY*xa*fOF_#0$>YPV<O^RfInskLxvC5XyYkxv>NB4F?w1A}@v>S4`VZMKquTPZ=TYLrestk<$l=N!k<an99Sv9!WD=MZ5(&Y2@Pl`u;*KsZeNWuAxtTBbZPMD(4^8PhjoaM7Zo{i&+RR1fcq^>KvRO35jJ%IgxsTRH<I?|9r7zFEP`-pEyZ`>WzqHB8Z^CyoOFL>yf1h~UuMr7gNYFMp_s;X{2SB>F*H<<I~V*8n%r0SI(}0u-<+wQ=5;vcJBiQ`PfdV|<;G*2rF4;l+{<u+)D_4$bfa9o7@G+)fEGl*&?SdO7K9;KgnpdL&BXZzPpgN@(N%*)XxaP2VxT7XF6+mq>hL+;}Uik6rs-N$oe#Nwsjq-$wAg(=8dN!;IGHe0yWOv1`RRavg4z84pmLhQs71mgL!KVlG>xS8kQ$=|i2C<@8$XZ}pdx*bptRQ{v#3W?WN77}RJq@B%OS;u2s5Gl9z~f-3?LNSc`j^r&aFUAp3ZX-;doao{Tc%FxmNlin6H1ZT+WN*OATsIDLpLqP4(uU|)qIBmVw%a@BAzC{WO1mcYUc2;PilzF360!O~cn~RIgaT%PPp~+bp8J&A2?|40_<&j<uSj(dBGDb<oq=0*#JxMmQ$|v!)sRxBf=(#1AZ&KTmL@DA*>rV(TVNeZVFd$+2(#TtQRvI@b6<K@V&Pk`G&H)p6NmA=me{A_%F2z_cU>UP4%Njb%Cb$9j<k@x6Opv^(kA!<T5074!J^hcKBpMuH%y|NRJfNJX=Ex5MFkwOfC@35`<d+NOk~{kHn|I`LsKc9sbG7AinIOm!BG<4Z;=p?AOT`#O7)W3+0gQBi+~X4TkB2k)gz@KlOA#i->44;mLF!EI_!;F%kzBSCg7FZCYb12GhnX2B{=(#*dDb3I#0?;6XeusF@`jf!%Z`_A<7o9Q96tX(%q%%4l+#*RZIod97*c$vWqrNX-Z`&|hk2=gl@UIql3w(EzOGWdczQQ53`9jO>F~H#>8rP#l(%9FOA<%gAqm06N9q*?8eh6}B3w&WXeQWd{lhx5OJYU8;Jo!$q~gNFG7j{`Yb6GRpDV)YTpIr;rt+gxtNG^ET9^t+oc?cVmGXsdj912MQ4R@Iixp>4oLJWTR{Wp1!PDvQaScL<_Q=os{2za8FQgnxA0iOrY6GF8(ULB&N6<0_DqVWTAFZd;UWhw4-nVKd!@yn%smw4C^lyb3?^8}Bm6p74-kHHvWMCvz3+F?C6TSz{IUJX!3MFqoC6Vf2Syr4hOx_{#b4p65MXQ~U|KY8TVC)c)+(?ZNRWfOvbwVXHS`&!s01@)YA;**}8K+=^Lgx<Ip=nd5piFXZ2>MMqXXv^cMu_9c6UPLxT@hF)9h971({)|fl_wP&4YVxkuMP5GTMlIo3e4Q2dg|$+0!Pji5(TrVsB}O~&J50iAu@R0Ch;w3Nh^Om91}X>0R)b|yOIDdqkDigmrb1&NPq@L!T}4o42ff4E3kl11kXSLBHTlgqzL_rv9+{PY^$`c#gSTyD~(a&SRX@+;>-boGwH?hA4fa?O8RzIX)SDBTL1n}iQ&`UI4#C@%6VT}s8DgiOdvpLs6c_V;^SKHtQXUY<<na+uJL2NnA#g9#x7NuR@!T=YY}Pit~{7nO9SZ20vc<Jg<s%nGy|}psD${Ltq}kS06+_)KmZsV5lIB{a5xx>qAbsp9~8n!(@IbU#8@R367duTGtwAl5OD+sfIu)3005qVC#^!&7`M4b<klmQ4^>8Gzq*`i|Fc}dgt&Nfsqx3PhWK}*yF#G&DaF?wnnW1=*=I0NCwO+3nBovU$+H?RcXE76LhXi*QTpJhMH1pTHx)Rrx6%Ua^>jF83Rbt(-bqvdqJLHeLry9MxW%Nl?Ips1c`9=oK<MDnvM<;p_<OC?*P(j1Lp79&8n%&mp@n|59#9T$@)5EAv2wjZ;i_ZaqhV*tc_7VH!TMpI=CymH$jvuP`Xiy+Xn-UHIDQaYDlBFr^SPayiD3xLeZUq$gF~WVEuyj-+j~V!uwvlbGxt+HVy@apRBiT#!ZnzrA^L1)^KsqS$x37B#etNm#Reo4?C>9n7`syR-Rc%xp_;w*#!+VQ7+RTQhMs&F8y4ufSGlF+XT^pIX?7@iti|0-aywp9$oIB@Ml_6>`Us$UGR}Woo&7vG%K@MWk9$@%2%ZWdmeAw{XHcjrC^kP86#Y1sgN}I%_s<a-?LqoLvPI3xq;W?!?6cE*9k8VAs~7#|0k?-HR6S;Si9`V(wTbQ%8dG|PoHz<leu|9Bis?mS?Ej9>zodSIZe<=H4MtwpwNTA}@s5u3Bi_tCkQ-hil>O7wu{zR2u55sQHQ)TD03YU?Q-l1%y6MTdvOmo-gygL;$-BM!xy+?WNFaT~-5ZsCf2JW62B3-}U_VHBle*H-CN1A+l6iHlYhFhvcMP2|L0)$84JjA$?9ZSfbTLG7Xrn*8X4XjZbOBpn5xzM*C&2-6dL4E};v-D{*_!Lnl;KsNxPn6-a3P3o8Ef35qJ=5RRFbM5^g>L(T>-6TPJbm4xi4Em_FCp5O|E|6XSu)K!hjCy{sZo-&?HW1CYL;LvC<<{0YB^95{tPUz~`kCEcHerFDfW3>|QF4HVLlKbVw>$ER0_=q5p)N+ky-N#YD}^ptH93=YX_SUQ5Wt`-g30M1k=oR4)W@7QHrjMXF?jMHjQCdXYYmyxb1wJSy^ew6gi#!Zp>EHNlB#9T(6|7E~(hiTOHfu<3QtOe6Tv!+8^!i~aFxq4HM{jpSUYAsL3BjCPqihE>I{t?alD#*DdFJF^^_XV6NQ3iMETw?Hp2!W)Q`+7sZUMH@4nNU2Motr(_=-<1MyPluo9^-A+Ho4o<1JUsv1lZxq^PD*eZ1|6us4~h4Y8)pNj^T0k8pNM5nT;@X;H$fj&gE<rr#Z5FkQtTm@roys?j#%&1U9_4wiG*OhjUJMdW^9mr)%M5iBG0R-4j!mB>a$A3D}MZ{)FvHk$GuC}Nb?DN08adoABo@_C;Faats*lSQQ1k#GmdL2bzJY4?XLlg%6JbJjX^zy)Br}9!xJei1hwcnI>V?40k2G)*FvX2=`3yFARv?kDN-f4q#`Gt9|7p>(MQK3kJOtK6-x;;JXTp#e4nMe>3h5b>r2>BkBTz}5r?f*G#p<AEVyQ23^9K>O*G!}o+Z7p)F-`r_T|Uc(^`t5v!IlMV$ilTBNWAO0dr)Qds|?IA97Apb71%7a~igCHDGwI023DT#&E?RzvB6Q^MmI&!vc`Bk{=PEGPD+X_TAHFe#NCmp=(}XtQw?zoj7L~sRyX;+Z_;&N>D4b`7f7!vuqEa`!#R~7*ue6joO+@Sz(!&JNWbOAit$6(aNyIE~VpV!nXH=onxu413Jr%Ys8J3Ur_))U)9dI*<U|N$ypG6<gN2h2Z1zGtUrdxXucd4y46hxR}E19m+DJQ_vNRMNUNyh1X{`8eP9R);R6o70=XbR!V&rbK5&C14l<n@e2a>HsEk#VYFDj?Bj^4L#9<MMwh}zsaO4NQS?T>X3^Ry0bZm@EbyzH%*jOi?jhX=+$k}UgRnCN!a;*rN&B>fc4XOjj`)M7IrxCVhPlY3K<D&%w;4U;{kc_v=is%ZZ2hT|##xV(SNdi9X+0P_0{!Zl0=-R!)k-3`KOUb%}@J=qmfk-+GBTEKVVwX#1{7>#*F{c}4A3&=70kco!r2!q`(ss7$^W<PYg!k6q#_$Bk`<!I#R6{>UPI}}&!lbMtOlx3&^!6!(VmW2CJmRNy{=>5&^ED&(weZM7javb}wQ09^B)%|rrnyjVd)ppH#_tG17_anddyM@uOQ@Eas;JRrSfKPX$r)Et_6%+DY90V9pw(Mr2*`pH_ylkJTjs-r%UvHat$yM79%euS;O{;k>dH<iFlGyvLr=&(%=`&9{hBhKOVFA@YJO`+WZ;p*D7>a=){K)kVOd576z>PVt=PSC7>xr1d8}2d$~OOoP+UmhG726M&J5t1xku?D>}z;0fb>1f{ZW;^-O?gi3)wnH)@zP@kp%1jN-}5KxiA`QB0x%={0NZhID-MyEv|o;0N>XV#SBOCvq-oHPPqS%m1or9)Da7*3Fo9@$z<<V<LW5qzW>3I0{z5zw{C};zy}=jcXia{#0A=zJ6!VpXC~BI$2%%&yUOm|rNPWU!_Q7Lo8v=ZmhNCGEx1`8j=voTxp`}W-A}_W2QAiP5XA+zZP@_Dqps1>w$$?6q=Sw7Q>(y+%8DOm&5e0)e2t1fadJKv3gX<ipv`xt)CWSxyhP~bL%Ug9wvgGt1V~+nU_MCc*uw_UGMkNQK;2TlM1WQ8HA6mJodClU-BxW%Z-tvw6nEvPBYWX;9y$BF75r$DreX}c{w}9r*c?z4U2MRqF&HkC5Wcv$$2Z?u#vkYE;P+49l%-e?R$?xt#*(ODt^?*&d>(bI{@0OXmbkY(`Vw~o{^XomQ<gS$B^iZH9y`cNSOlC(-PI63&X!2dcHIW9bBwu7#PA#N7^(N|@$Z;UumD>5OsKrKlr^lt5_u6V1%6~|mI>#|dhnyH9c6hnl)En$7GYi6{B`S#zRJr{mDIQ5CHd*4Z=dQ^(T8w|4|Zk759i>#f!ho}>|Vt$;n53k-j5t*!ZI^w$;eNz%lcRXq?#iZ`x*wTVGj=dk{5NxDqCGBFm&|T_&mT$b?N)c_s7K<6ktN}J67+~ie~|VYw*32KpZA1U=P!qfq<otXDNnONi@}-i!T6`@5jJSq@yiP+gYq}<zSBI7xHhk+P6~JnWFY_C4Z(q9Pn{)jvP@740=<Ph@doH+%#1<N17TyTb9+8lNh8$RSzGoDC&S_vSCw+7V(5)M;n(oS76wK;_v$IRplI~R!{(ag!@i*jUvM~m|^d(jpB(EynUd(ga?m_g;CE>VDrVPt!~hY?^<*wdPC3=$D`J>HhKnH+u*zrFEg$<GoB{L=1*b+sJSB?LL6sFHAFSbp1t!-e-!7Y7B|mz@zL3?C~IxP@=@?JwdbRp`qL1YBg1|T#`F~=$Ajhww<2#th<FwwS^jK#EJF(&S((2_YwJc;Q0m>_-k&b$yW3jyM0&Erajamcd|U;WJNyGe)A+PxSa6&RWG)ajRP`}gh@4mFf9be-FvO??0q=fX6ex8eNv)efeu*qv@kxS)GI8ij1BSqh4ThOL+iuI(C*DH<GgkuqYOOzxJ3+J27$`H^&x?XzAlJ8`yz<)6O8cbE1Kc+tbWk7*Dysf>9(s_51#S^7983vU6i;>sG9(C}*<jgqsePBCT)`fG;Z%&)sF8ENsaW=&tcUX>n5;%!lLsbj0Oob2P^~APXOg@~RP|!MF_2q{H6yD=$V0yd>n_22$Z%-nXwEL8`|&Pj(C6qJ3ZBsce0p>am-pINzxgisv_eS)F&2%0TE;di;4!8HPkbJVXq~d<v<i>MG3B5(*)^!f-2eCZVfXmf!U~FZuCZn7S$iiB)-WD$w$XD#OfXoYoi3lEoM+SjG>@yCTO&Q8Y%D#JBdo!|7SeKO9obpewlcEpvvRp1#Q;18EBD#!n6jvoj22VO6(87sqpJIDp9~kHid<dXZ_Iry<}bgSnd-<XI8^g$el5ccjNR@B3_x#W7cvhjh2q1~?Ov!|jM@~sxTgFst$OV}37I(M+NwI+(a&H5)e-gvJeC^(zz@+5Idd@`U1|1jr?DQTkh;s}33&)7KP`*Fehf5L7GY3euizkrP9-LqN#bN+g9)j^{#+`Rx`Ny<k}XMaI3lmEDAK;sVecIiC1_$F6saZ&rP`pqjyF<Q&BNdHA#=NT6cjSUZvSdvG=MG%SmByv{#?oWZbSF2SQ6wGQ_XP{>Qa12B+yel4)^?(;>mwnm%abGQ9sWgsjHkN7gwxzDx+KMnScBmA2)Y;v+b6-U1Ks{$4|e#e>Q8dvCgL>D>os)2AmPRZRk}ZW(e%JTMx|!iL2>F@{Cc%Tpe?<euu$lNqV3{NU{uQ#8uvJC|s?@%zCJ*wN{ATnpn8-gXVsF&`7?Oz-903LCGcf(eI8Bj<<A-HWJ^t8a`}12W*+vCHd6!O=WH1H$x0yjpuQvUM1aE0N{l{WX^@46cCjb=qE)C?9Qj5H2e49nb->bJK?N7W-wS^hs*VPex*@pJt?38Lxd%hjiHZ|1cTJ5dm9&dU$G3mVuf4_z{kOW<@W^RbG@c>b2RH9Tj|cAy8-9=4y~em-?0W=@9|6bX|=ZH)nsU3`H}r`ZQ|h@Z6Rj01)(mWVmrJ<_X}g|a{@tpMIYc56i|Lr_#Qmm{XJtV4$|S&O?A{MmMX?%dk1(Z2EJx`WOMYWX{1L5u*qo`Ox;F3D!<~=k2`~3sdlHF9V>G#3jpZ!8$55I=!^q5agZYS(0WmNOUeiDb={qg)9Dp_&`R7sNRp#BL`(Rnj@bV%a3SOCe}3kDTci#R7Tg6J@dnrQGD6K?7%j|>-nGpc%i^A_1N!183?MWq!KpA>GEsDyh4Ek{%J$Vxrl4KdcyBM0%MPX<vRSwDri=j#pTb}2#Wopk6Vp5wunmQz#DN|r%oLaVSa~VHOhI*cI`tCN-U|$TL3NOqJDYo%rW|z5(@wq`h3Xo~^TQ_*1dAs|6r7qwa8>@6Nt4zsa^2Tnu^*sJkP=`GmT!B2w<AJG24B%reUTiBYhl-kYPw;PgLqgswSzJ|Ij{`uf*a1K*(+Q5v^wyDt6Re93|#Kcq$_&q(xdNZTmHohfAd>cOE?b<+g^-|H&T=GIbgqILl>9F=R|Z|NzuRLnz8NcBJUk>lWaT9*&FB(BY@)g8Z}~C{&ZRVSWd%0Vcbh4-{HU24}kay2^Q1?B&_-Br(KCsr+s~Fv70*gU}Q(TP_5x!cyiU5N-k44$EgSZ#_Ho}f~R{wJrWdE_X0rSJKr<;1R_NJLJif)*x2;<==ZUiI#E{T%TD?1#TO5*umhViwfw+9MQHgYiHiKp!k6yNT2Vl>{c~BcZq;MaJt44-ohSmQefO!pZ;Ist{bg`4kO5&RF~#a6Cu|Sa4yUo0BanNi5BC5SGvyN&!B87QZ^=yC3w4)y_GaIo_AmcTEHtuET%-%8Ug6aE9utM#F!Xx6P|T<~qnF!YmlM08{BsoWVeLWwoHggu(|VV(d!Z#{im|Mep=f4TJ2mg*cp3i9`%7Hc@6G~4#Vs}mc;VsVs>Dv>GU3T*Ncw=b0Izu~Ci?{xFv+fV+Dm&t=4eKO*~rw1x*OBP3N)_*76>0Xje;&giLwh00G@#ZPSKVIqdJeoYV`uQ&=_UE!srX)tnDZnYCV-DE@e3Z;%FAg&?iS2_K4D0y-SQoSY=s8tnzsq!;n58^r-SVoDn_~XuBv;MNac_^Nwv!C1OVn1i9JjTe}V8VYl)gs)@3B9GdA8b0jj$#g9xl6c-M>O2+E?A*1YT>u3O?@t93uNuxmvm~h9AK!;=o4jRo;1`q!is?=RKBFB*N3t>Wl$<%*4ixeqMc+3?yZ+kL!q(nXun?}fG$6|nJQ^9}VN|;Y1Y>eXAb$y9Rb@a3g0c?qm=DlR6hS^yhJcpr89|(-*l52AS39@;@XlP7LYz2h-?nUW84)>n^#a7xVce-niw%`4T4d$cGY`*&dm^vxb(@JW|sKV^1p}JHSCQVrOmJR3Wyw%AoaWdEn25c52OmKb@UfpO)Pn;+rmV76tE3pjTF(|uHEB?0kjWLhN@EtBXhO*Zxvh;hcpMgx^8X=g-ZwBy0FIN#uOx<UWN}S*BlpOgeQ$mMP+<t3;4g=XRxt0l9X~V#h)XaeOqQEKU)qFrhM%@@U0uU?h1g?nwj*Lj4{zJru=OQ6V%)cDL1c$|l?L7hclC5B{{Mx(>0i5KDYt0lm@(wiCt9A(Cu%EBnmfG6@wL`x|fWjy{BKc8OK9UkC#r4HTnOWMxsV|@Z<nt>3;I>b>H-%C0PvDUnHTxC+`awmmX^A8(0DfDG{c;TIdMQ}#^59$Gj1&a7a(>3EOQ7VoBHq2#g_it3$lZE0MIE;-l9wha@KnPbGqo7Iq3@SbXjwAvqflmKAig_+vuvU8fN$13y)UfDeNZp5g%74bR-IDh2&==a;Y<T<3LId>0s)2Z_C`z*h*Tu`Mu{=++u$jBnkSnBdsZ+VPWchK(5AgP{fWY%*jV>nqS$J8qz>kPvq-feH#keGBxFdqeiL+Vl3WQ8#WxoKj7S<)%GtW$vmFOkYmx9qo6Y2lAEqx2_QO+<@+{qJ5wJ)VCWUxrbnK-Kuq7VzJ3})N8aDPwnck1x4<1_KZ8%V215w==j;as`QoBsUS-GKjM{<XYF{oJRl<NtW86MTPki=FLU7mhl?W;(7GXms1TB*wxkyZ;hBX8tz9*E>vTlk9-nXNZUUW(<pCLN)1^n8GHsczCVK2?qkE>59`fT>HQ(9a8LlXr}$O5-{T*R%Q$lcg+S0Q<eL4Gz<u2ED1A{M_<5-><44O~GKrH^jU2V^kb4Jdr%YE=eRIhU_WDYsCRy%41uQ*;SA<;!3yUIV`8NuAKvdfXQZSZbguTXXn*WPk3dXZ~w6HLrS_2DcO;}mahQuAuW(PK8|OOu?Yo*O_PHXKl7WKW1;2Z{z|$p_zKdOX^s^|$i~rS1^Rb*qJ4m;&K3iH6Rlz?p85*d7q_y5Rl_RPgt~H2NcpkY%0mdaJOZi_ni5K*L4WAu+<#j-PuN%_T07e#6|q+3b8b1hjHnb9#>KWp%1iGXVRAj2(Zu4I(P>Ep;x+TOYL+Q@boHX4iOqjrEfThslaKD&JhwD%#5cO>4qZ=IzgRkGMhkc8z>lb~<q*VOdc*PCwsd8R6w`PS^pr!?AaW1zX|`||KeNg0r8`Tgda(`DQ>)-i9k-M9?v~kuf@L7#7$S0_-fT%8q{KuRQ*>bmV_qB;3OUW2vf7Qy#5f|Px|nN7=y6Xm<bS742!(!&;uP*HrJMloDOr4v!ht2+bLBCLLfs|UwB5#qlTcih2dB=_KXAzW`W3dvqkK$o78d5jlJVz*Mf*Xr>YG+q4f(rld$`l^VNcK&H9R4wX8mvh=}m2n)6S_44C77QKmlW>fa`UR3?Pms)1X$x9mOjI^@+t+y(n!E1)ul<`na<`Lo(<PE{_%w8R35is4;Vz;dL3R7#gqnHRLZWaNcrGoE-qMxtU3|T)oVnhIRSrhoUuXC;4JxC;k&6GHFMi4{|tC2VMxkqM|jHzK-smL%=Z%d^VH9rhwmcyqfr)f|52xVZF!jWtMetQBw?0aa`;XR&coi4%Uv#{Sk@8eSjN67<6@3c4fYA(jb{4EGAde?mI0{wuac0$TXVK?eYy9S*ULZ+((k)V|w*>WT8b2Fcw-jN*b<Oi+8Hl@ZpV<fzbk<BVey5F-cc|Tu1+N!J9PnMVspHI&9zv1uNsJtGTMjq%vN6Mw3xD2P}m`H5YfZU~~py4RBym?bynMj#$Z|4jTi42_VDKfpyy9!eX_73MZWqCnMIQZXj^gSaMpe@}4ZdyJ;*w`5p{IA;u9wzK(Tl#13KmxAsKt4ujZVepIsCpq5A5mKc@?=B(iqrY@ThnU+>zzCr)j{r}W|nE$11nWbG_0CSjhvlXxRWST7mR2n!g+tQY{sA#9Q;krfgSN{jhFmI;7tfaH*lIW4QMN;&V6o2y9wvCo9mQlXCcHUq!9m48@yU}4w7r<o6t)!1vDV3U9`QB)y6y;>z_T7<2tMjqW$hA+fU?L`B&%SJ?`~IEw3LW#vD3T;30Sk(FyD(o=XvBkhv;izm@iY8p!%$G9JH7jq{h!LIX%)+%Hpt80YeP~m%{<t>ImTl={#Z8Z1>_{)vkgwbUNsu0Q0w6poNY%j{~3+=jcjfCMb&A925&Y)lu^Oq#(aAWFqxOF8}BXh?eWodwoSAJ!O2;`8QMSeBuJ4hoGm6=ib>zW=7FY6SZf_lIYjoNN!;%SZ~^1IvAu{Lq0m|~fxLCxAQ}UG2?bd_9wZyUG<KyfTRb=$RvJg*?Z}Y){A`qW7P|u)PUw$%vp<5BVlt6e8+L9U#yHzs#v2z{j$0_dJP@`)hzArV{{+#xHd8@60BH&@P9N1$Ci)}T1eGng9>JX#GyZ>b%-#3R5Eu5W9?ysp@JTG5xUEhP;^NfXAB16@*<CE~RmWaJh02(e#=fFUjurzlzSytTBu+O1=r~(%qf-^SebKtI0!T{mqUg|-F)JY+(bc1)GmV19AzfP02c4z-hR#DUYh8RfrW~>2h}j>zD5i9HQBy(DN!%?}mhDQ}KekER5R<?c8)Pp{7z-9+9)=5AV*dHy1&X*hpkRh=@BDG6z)S0H`%o;_#?YqOzx}Vn6;GI$MF+SnC&-*qn}W#+>5zM+S?sVn7aA6wxZpe`fkxO5jqn*PZQdncGcPlsXrV3<=zaxIX3%BEoz*g3*(<~hEP9hwC+e}uw_6F&?f_O#?FSPaxysCzCPm`fnP60d7<_pdyGCNzp<{gPHAcHaK`TVKbh`02OvPy>FLj440w?V|M^7n4u{hfJLFx3{k3M+YS90U|vg4cCCwUAvi`z|)$={1H(ziXDFl1eCRJDl7)l<GoC9sIUo;lLCp`pX;#-9r{_(l*xmP0cyClAF?Lkbe;@V>)PaXg;ytP)8vo;kx=A&X(|_<S4qn(~dT?EGd-j;5-P=Wd?oHio)NrWc|4Ok5$ne0@|{jI^kP0=Kd4ynzWOwF`epc=SxxE;R#1gftN@s4=bU=^FoYaXNH`NQI|p<=$4il@uu(=R(zmN=)Y>8sI=9r$SSEAiAvk2nb-%AvUy>5*p>pQFX_>d3yrlYbxqVaJ>KT1}!zWTRol*LZY`eQ4@mRi;$n<goxbSIGyn`Yf4#PD0kG+i^bJ(MSVM#x%8l4o)jzu>@CHYtr`I%Di(hg4_ZM>R*)oC!<Up6M0sWh3YTW31+=#|_52d7ZSC7_;hPHc#5Mq>tLZ1eEhusA<241rr_d8q_Q66lHd-PUG#H&)Q?_*aukbJ`fE*jM3drmO0V&Q#1XuT6Uif*)0@SLKV!@Hw<tQV7R~Z_(x4E|BHy;ItGz&a5RbUqNJ-O>iRmxJeL;ePR0sQz+F*zXF)vkZ{JGSfTduR+=&s8b|1;At`hXG$8rakY)v|@w|E`ocgxXkCNwpli8Em60y{wg0cXaxemgf$kzp@S2WKrUB=rj7oXzAGLUEs54CaL^8`#jsDpl3iq2BLiwR3_U@s%(eVp#Wqr-0VgtRwzta=ielvDoUIk%cF29>I?LVE796{TD^&+QgU2e|gI!BdNpIn#mOI6x=m0W*PgXSLvxVtnl>9Z`A3V>O-kv{S9dsxae(45v&$PE#J7Lg93sv3`?jbDvj+~dOjj?O9_Wvj@15M^B_FC6!xR{Htk*Zymvzr(pjO*z>UgaIWOcs1os7*AA#;s7Ka}nHTFE5t!_m;SulK+jTCQENf>^mo5_7#7PD8?iwMya<4^@)*ym3A5M;9JQ-Z<T5ViO0d?n7c^bAPrRnQXkn9X@of`jOmWB^^AU9GJ~z@O~GM<VDcRKA!!2g*9EpwEZnT&z+en!mupPIsiS65s<q4Y@~W7IuBbc`2o&E+Dz=@r)&PTbuL@Kdss!vLf;=QuLiT|J5Sb(vl#vjYL9B8>Mx}D=Lk_a?9YECEcgqHTPZX^q!?pUCNTI~nJm`RcRf5%VLYSx63YFjqKqkX>W&H*ci&S2TTy4t*GTn$w6{g(*c1a?3t8Fh^?Q!p@6i6YeZuIK~3qDzwj<onvsfip@H#_4rRyTt&J}q24zEVFeRuzjCL;(ZbUPjX<OpKU4Dka#YY2{Y5tq==^f!mOpaVIJn<>DL8f&bBB4Ycca;_EF>X-W1W&N9Xs+^_95R4^gHR5sj*JqDi2e|(QH2hL;y#{f|1`M94NBSAma{eC>3zh~W#-jXs3E>eI?qav0GCgr+?&subehNbrH7Rq;T^YL=Bv+^nh_5AGsdS6b3$8kV3wcj1xq6RDA^JgYTpI1Sma30N6eiy&;sT5V0-<riHABlNBZ5o0Sjxn*i0B$zSphSdy>26*Jm`FwNFr_0gLEjRkZJQaqz>IbX`mFi5&YUy^RJ5HZT0@NAclSiB&Z7uy0jQWU{6jjp&o7sGJ}~9yyapopboG8ZsS2zW#N-OTYts^i)KiS%Qu=h++}jjZ0FsXXo465CUP`k6*$+32wQuPi$pljNz2Q}1EJx9aKQ7?g48jjD@*^G$L2i`$N^Kf8zX?~5;h2J6R(R8=+uIjy=;-vkttP3X<KyS`_O$M^xRlDBRZEF&<yEPHU%GOkz^PoU2bfFXZMx_M^LP3Lc3F%yt(Ce&0>I<tq=5xnh#ZH;*m;9D-URFefE`PsVB`5VbId##Y{ie?;t(ZjtZMf3h&@+8O4OF3-<sg_#XNfo(3aYBc<J;owWW&V<V$I1icp_FDr8hz5iNZk#HCXyoJWu<SCyI;geH!z^mP`tq|4U(T|Vzr6YrmB;6!GzHi`VX{Jtwch<{UkDOO&tvv+$1y~yInL))6gW;v}vQyw+Fs%>&|I^k*$Qb`84XU@`8c>CZq-K0rv+13fo&EAy4d!CgLlmu<FENBfki^LV9KzpN$^Mso$%gbGT0rUv~U8h(Fy>5a+2$rbbJX0a@u?oCj`#*KFEA2`5M@V+|f6JL&t+rN_v<k~G&aW)XXiF!UUl=oej?!lIy^8&oY&l)!S_Q3Kgi|mMzIk{^aJ0z=+vimFmL|L)?}C}v1|^I%Av?tW-tlKoXng%`am0ZPMA3e?%}6k3+YL)W)<P0NN$BgkqgZ_r84U3Og+Uh@4@W>^g48`!srHgGSY<;7(_yS%gkq}@B%tz8-4tM!MZf6z^hPj^|76o6)045ko|C#8Oe>QQGeBSk?eJSWfAb#rUYbBx7Dqvy_a1GL*Gf}{;12x)Tg!1I5J+L;9QUlN@$dUz04x42&=AF1yFULh(CodIbXd-eKX&wwZ~Vlc=d)_+rNSi_SCtzR{KhE2RXq9g&d^!i2cYY1XXYb%3R(^%;xt3I4jo}H_x{@8mf>6N&;29awW0iTxBO3+y#W(%#82j6XBR2eJ!s7#TQ%ATx#lz$z;9NVMe_~pJOgscJQ$v1(i%4akqNaFp$vD`9V4+!d;FHzlTC8$jO2ZYDuDC-;m^Y?uW0;k%E}aY?Js(YmLH-gse<BbXjbLXzoIwk6o!qU%P}*SKM<GrHKJR#V(6cZyrOI1V|so}RZcST0WxCyviSkj!muaeb$UzM3Z6Cf7*Q&-YpkCqW1exaioRdoYoF)(%=s~sl;R@~!y2n5aOoSQvK`8`4iED)y>NFq2^E7@b+60<_u8gQi4<d8UvXUoW!rg`agIIIYa%<Mh#-LVq53%trU24Coe?TzU-4<v0g*+yhb%%BThyl;Vr~?$S7RXi5US!y3?=9F8}v>jV9J?R+F{9Vv@<(~l9zBab2+0gs#eEy<@m!;-=Qn@UWy6}R$h$ozLdk$WAM=L(CNr~T%3W}IEO*hnyo!Do*WlXpjXTXyEwfZnEcBD_(G4@NFvk?anqy*D)j~ts_4?B4X%V%Yg(!yIhr~4=}OUn5_BQxQ*g}Hx}s@}3v_}Ko0{&tHhWT0m88jOjT#6oXv@oNbcr4aEbxLv0^D13BZ`2Da_~NkWP{=^(D5iZsNa)^e#<2~uQ>Q#j%uX!+YY<mQp&R$Cs<#>>vB5I0w5oBD~e5mqIzi6ErBP4y@CqeK0Jn@1))-pf`I&w?+%y|D}McLxE`F`CRjvM0i;Ys1gz$3Xg5vY!!kI`nS)=IF3`lBg6WGq+F^G7Ai9Xv$Y5cQWxQ;`2D95AI!-cpoaXE8Hn2jZFT#Gokaa4y>&Wb;w5qlMe}!Ee3^zDB&)EW=R&S5ziN;ES>-4i$!ihf7cg#{rA9!HH-dji@ed!+yqq&9`a8Wr&y|mT57bgs%z}d<qm@|^fch@E3{_KrZ5ie3Sxkc5S1Hx)fB7x|G9gZE?_N$<{9B~4V#Npnk(!FVh)etUTl_Lqg*guMN2&x2PR-X^O;&qDnG8!25wknAp#NppNe4-%(ouL9TaQtCfIF#f63_Q!ccm<W)TZ3QphrdYwN<Hmzyv2UbQBcA?lH{(WB=(1k{vPajaja6$wH(0(J;{<IZLJCHCpkudPXGk?|A4C<C#u7@krCJ>(EokU@>erBtK0Ugz42?J#_7@*`-0fTEq#~K@1YaQHxz%1Gu&0*DoUQas7M>+!|b}bgcl?0wZE)YSN>tYa)eaj-hAQ(*Fi!sSF_4Eugs_h;f+z_24<8ZuJb+<6s49_Nk?TWL2(tOJFOl-?nV-#SQ)%A){mSHnl+O5J!u*oskOAc?lpcK^Lx?&Dp2#CmTqez5}&4^qq{HKUq?N|w0CRZ5Ef#=bb)b&ba}Ztn5>QDtlHvL^`7)BJL@dvi<2<y$WK>G{HWeYWvvUb=!<=5nfRrikBF0=@h0p8S^lVB=vnbw>%#vY6{j7coO-B#32WH0d|C9$cmT6IwW8O3j#77)F^g}N)*VtC{GP_E5^?|okB*S)O)ZdRNH>+!T$tB^-Qh21G9IP-t2r9saX>bM%}JV(=~YDp{fghV^qrh4G{6uLS!hrhUSC*d=4Hqeu@2!11-T4kANUG>$hPSlYbNvxk&ufP8@T%JI9{b)12YdLzZFs1Rr@AKYGM`nT27+zXt&y+jrqrY463?QI9%yz3X4IS_&%kdKo1tR&X_e;j{j1TA;i?0;4$-h4^K+EWG1L<n{xj2+nx4;x*6!|UgIX8r&S$>M*ExTxyReOK+Mm+p61IxBE4MFJ}Wv%C}88fhz+NC$^54N1vn7JPgP7ngd{?4YBpuBbAVxo@~1S*Qpj_WwlbB=j)ZV1Mh{=y8?$#2s;bZ$*6;EJ?J1c`YT5s7UOrW#5Rs__x;1{aIgMI#;NWI|F|t59DTL+j=BS~+{iLNX$qw+czXBMX7ECV?09}NG3@;@b%=c~LF%z>dhB16qQ{7=R9DIQTlMQW(dgX`kA&np-rDwk83?o6b6USLP+a#q>*CcOc!$|8Db1=P?o&}$nlqc`WfELf<0w}BYdZmrGDUgZ)N5z>V-p&S9m2jx#krH_v2_u8?=@_GhrS66ABS)#+rn&Vt4$6PUV^JZTtet#Obewl|IFS>Ti(a-Afv&D7YlRlvhD_ImtX<J(RB&$;X}UaVXGciqH9@rIbM;s}bnJ;xwO|7($#g~mQyOBK&3igGaZ&Q4?8K(;5jT-;-o#}qwyEk9#6Q<e1Tg>)?yD`1z+p+RNF@rvd9D^v5V#G2+uQ3qKKSh5(uE4l1{eZFQ`d6*07%k^NM+xx#-@pSH5;yWLEs)WMck3=R)QC>Z5ercLE`^iVK{J!*S{Lj1ulguxiXO7$?#@g(d@7i<RT*2;`3x0kqn6jT3a6gnF?A^aWp;Gfj8<b0I7>POQ*B0lGN%FL7rCI4%t}e;htON-Zt<`U#R;@1m`!e{p4~be$qp((F)#LzA`eL<ROvB4SWJ=G4X*!^owa@+tFy(<65_emDkom|2_p^J7gB(69>axl2f_vbCg!|k;aw&PpXT6Z5n><vxCNurdPgSM1;6%wJR^En2)0mKJgWo1B;h9FFL0!C29{-tmfgOJaZT|Vao-evIcn@g?3ehPa*$*0Wo96SfM`@zHI7a70YG+#$i(3ZR9g-^56?`LWoyyu3aE+H&|rHh5p{Gp6ezTr$`qI#oU62gjJ}aGkIzty(^qThv?~dKs)H><$ntKMKjO{ev&h*jnJtB<?`_=tH4K`XY5O#rs@ue?kKXsEJz=R&KX1ZmjnY{6b>umg!NA#0EAHZsu$=Hn<f^}@-YIv9u{Po)Xbm?sIr34t-XH*P@w_B_S6ga3VYLpZTngFUgo%HWwX8B9o_=Lw(b~*)N*p{5Nuwm%*9fC#sRhOcqo+Ph5ne0#xZOXx?BKB3ho{F8WkWm*ZP9yjO>$p$cJ;f&WL2a0Pw1~`QZKvc|xaN_)<SJWm#Y=;>!TEgco9t)BE*bWV<y>`l&l9b&D^ELCGThJ?1h#8zj3$i4|IIrF5@@uT39a69Q`(riV&IiXCbMWW6u`Rw(is8;_=GorECww062kK_AS~Px*mn-#Yo(aGw5kgGO)n8PJ%=6co#Ahu}IgCD)92WtXpY#&^$rEi^wzOh=@n3bwT_*yJjL60}i)X^2htQ0J9fRDph<Q7huM)51$KV~yqGT|JzwG$A>a5^5Ak?-d@V2uAXsU+Xs&JAgvUg04s=?FSyTDujtV^sZ^`#tsV>o?f5wRcK`a8u%0M<Sh+E_#mwShP!RicI9id^t-F4RJR+329h&{c56bp8%L~WZ}9|Q-OhsAWleFsq#hp?#E0@0d=WaypT!jYfYDxPvY}cc;kGR;p^In8|EDuki2_(%0x0uq-I(eUb*d_90NJWZM%)0ki_&9uadZb5gpK3yhz(QJGxR!RAl$c2Qj{DW;db>>B{2__?ap6OBO#b`4l0kD(LOlcCvml_;hDmcBm?kOLfA^J$BsnZ`n%MRRnPWH?H-+}nePh;fY;*Eo^>fh7BRyxa)kR97aE;Wd^m@|KC*1^-urrY>jDPB?%)Ai>h*eG`d*-%{JOw=va(8}YjA0LLFgi<&Hd<KmsA;+b2B&yy+CE~dm{$bk8eRCUHYtqv5EOZaF0ka`6-y^g${Aatd55$_;?RD%^iortcDq+9(4NzSeI+|X+~WZx#;L~Mk5KsKBs1e5(%g*z-lf&2uJR3tRLwuuJ99<p;^)W_giAEDhB*OV2@4pa_bxWf%*-ApTUXfV|aPP4t!{}Eg5xTFNd)L<}Tabsoj0LuR5chfJ){vzYq{^KM7uy12$Ll{VY-I%ip4)2U=Y5p{LRx{=sa3{LtxOrxku7e=*#TI;d17JVSZ=JxXgSKkTb2lsL`2rQV1^TTNsA3bqoAxe9Tw|LsVPZO(kBEi}oH#LnrGZ^c6OqNzEU7v~@<OFsho+9l`Cp}oOGhZe`k&H3G;KS>>!NYoIV7#GP1kK<kdSn)qxnVYBGPmaDS6wM9Z)LNHq-m+3`jIYG<!pqa>bqHk`5n^0DX5wBqa9ZF^zEU9=6cJ9R_W7Ixss&bb-DFJWxwjl7nbnzzSs_CSq}ml}Z#>NJ{Dy$SPC5{<@4sZK+IS@2MvT2suNX%bx6Y2viCZvWI#;953j@n-cH(|Vt<mnfs7b?;R@H2wLfHR^Jr%~7qd>`E04SO2UP0yn>_(OhwM;18Y4&}v3UIz;>MsKt0~I>AnLab{E>{0;*tz~bBWvP;EbEMFXEk8-RCPN@fO84|6D0vNLIRFQ@bT%D6m2JuDunLg+!#`3KS7O}Xj`Ka`M!|A8fsQ!lFvM>0|(4AdnT^Fa_5V{P=r~EfYbjE@SKH{$2|(K3rWHktSUg*lpc=}<K;pgoNrpuzq@{jD*=P;D&+mew;k?}wZlKssK(!dGc*umb>2Ya02`-Cu+IprfGy#r9`g4h__IKd5S@Yzs*5D93e`mf@fxvVX9_`q*$W_5O;p?oxf7rD4lN*tKvZfhnXYqhURg!0gG_JA4?ML$tvM@yi^qY}0zl~fd}O?zmYMugkhCzeSGfbcg=YJ%IX^c~{ms9T3`1dKy{_~0AD_cNYcIypT8KM${+84HT01^6<c$nj)JJOG<5j>Z*(M@Am=BF+H3v}Gkr^u=Qg4}upD7mWo}9K|*-PIX&I#tj{k;n>HVwW+y*kVz;mDSTSi(Kn3EB;6RR(@Zz~n*N`$ooDzg#K+WaSIol_YG=vIflE7prrNoL<f`5Kcc{*P9jUkUct#>v<1~@p=MWMkCX~?}L_WtMP96@R{~*^X{CW*YI~D%9<h&?I}XP!$_imDIE?tvtl%UU6#NZm9TE7GpMU`qpmr?C<$R`0VP+$^M_v+MF@Pg*xEewvsx9qV7%Ams--OGooup23QHa4GWnXoiTvwzIQ`OFV2Dg35k6vhQgFg!0#bBo*p{lsmDtGGijU7_!|KzIS<I6P27C;<(i;Gc3I)Oxt1t|<mW*C99vGpHt{aE?$MD%?)p-$wQbFDhB2}3cgaa1PrqmLcV7*{P(sBz_A`;zUL(sfVsm%vn-)|Rd5&ZVaY#&rt*dY!WlaSeY5^ycw{tEjQ2zxRzd;m@qhUU`lNIyb`dL%X8zG{}C5YB@ef88S~k%!G#v>0TU)zM0VR&olAQz$5IlGx79+Dm_kc@yOikWjby%E8$@GP%z!*7-Bt;KLyXhw^(&pQU7S7y<IZ1G?N5G#bkyenN279no@Q45`4)z4LqlGFR>ym)y@ry)kH`DaTcG4Fs#ytC)0L9waF=P&;eeB5OiPli?1i6_;}hf)3=C%?>vWeMAbvJ%ox>Ayn9iK$HX33cuOpG++1wbTlL=X!VfO^~1*;4r<q=8a(Z_m`MzeHx1JYFTh74_OM$v12e+vfRIU-5C*&f^2Iv5u@`dS>Ilhf20NJ6U_%njDDt<S(Z%ZpOw;?#-UH^1I;_!I-Tyi?KLRr-``D2)05K+!Q1(Ou!Qd?mO1Q|cxc2bRnLD1gnO}9$dZm%6C|f;@^2+S3NR!wv<b$s-SB%<h>>7GllaP=M2Z5p58EtH#hRUmNmZC(=g1(l_vn0e}nzeLH>%V#44ivpROz4cJ@&p2&8%&H;G!-oq04^d_L0*^98CJ|lz%w1T)3Or&it{4G1-}(~Ao?qg;$;91UgfGY@K;2Z{1slvc#(aeoEOHDm?+1+y;+M}6%N-aZs0>cF6qsVX~@qz<N`fyP>up<)o^vXlHw51ev`U#YaUEkh_fbR%DP49smQE-r?V2(zyaie1aQC>V`0D}!j7{g{<AAE9p-i+Uuq1z%8ls!FyE{C4Jh#>@GpwM&tIUXC>(P;<37=v=;T8>0SxOXBT7j)jaJ-NS@Wi4b85@t<!xd$Q(?j)V4{+~IcjG<F{I7U{>0_3YJkM@X5Fh1g0yk!XdVN-<Pz7Q=Nw$lUUW*Tca&VTc<yfpIhK+4mE5T1ZC4az>}-P{O7%JUEG5=daq2)%1BWt*5L_T89brL*ZgRH_#M26hXg0X&7oD69xUfp%W}k1jF<_HkcK0>bgIXp~Wl|F4qel!Mu4>?!;dLD1?%$7xgsH01Y7_J&1Y<<j=uUSI$*<>vphd^W)J9-`Y_3x-B5S59w8HVWdYl7I>8`&G#Cr?S;6>tiKFUoHu(Cal)E_-zAU{mP*C5;b#3tyiEQEmB)*zvYB}5R(GHwlKA*F%1x)9YXBuEx)qRD|E8~;dH0;{S6objM$QrE-2y*law)7M9uPDp3nzI^M9l>x4nz_gwg@|#Y|O1C037CvFv0T3VtoH{E+_6MQ9rAGJFgE0B95ms<4xnl}2#)J19sJNW{I=6%f$^rL|K#IyfwTn??#6cN6q9|mZ$G6$dc)tU^noN+;<qcf&PlaIJKs`n&lB*L{SqxcPHoeI~#lJ-QQ);T$X}lMZGPqLM9`a~sF8s0?nyi6_B4m+=fYgrEQZa<%+vGKgr~(Hy%~59j&j5vXHI8uzR?XB{sD6d_P#Lzo=-_fG0gYrEl{ywDv*W-+VvwK5A)wTe5v<w$7s!C7!M!OpK?M>`261?y)KBe8AxbPZ9e{h25DADp<1oRV^SrLnw%neN?sVM#Xx|OTqB+KDXX+vovh)G^i+_|XTxgKxE<T~yWz++(&3or2({W!Sgb3>7yg?9|^sIsiS-F}JzSctwBIFYKb~(OU47Y;f_xsY@OI*-F3FVqP4s2hwAPz>}Jz+caH_;G_sL|W-!r}qpmmXJB{e6RwVchqdZB0R|gL%ip0bqItFiOD1Ra_9h85WNZyo+L1q2E()HF^!K!ysswxawK5OzJ#(ueqh#_~7rYQ5!SOSZLtl3f~EMcbGTUWX(y%$Qj}NCeKKy9>ftrvSsTcSC=sL4B;Cvv$Gk&z7pIY8u8whkn{Sf{0P2D;)Wy|OQ!u}3DSyLWUC*7!ejgvA*%**k86a0XN#mYNO4ex``Ilny8DL2Acxes;l)gl^PLIywwetqm;@<dN}b+TtC(-h7JIDdBb7M{X&jeob^JkT{614^uSew46o#Ma91(ipg!$1-yAm{#)UwRmh2_WIoWSl47`7)R%SU7x*A=iJ;=n?`5EU-HE3~ziSAc3`U<7$5`SyG*mJm6)C*^KcE8;Ul#EP@oNQ$$%2PM7}&7fbT!22K`v>XX7Z;U-mtB)nXP;bojicpiJs&qJq82pg5|H-u!26u-OjqWeVUxk5&jt^lucbE4Gc8NpCzr}hLl{%4-b&NLQ@4`T?3^5`$G2Pc$q(%<=?XLgjoLJq3mk}9OXxdqP-`{}Lp^olhp8-0M=J*%Km#ws&=Ay5+bafpb6l$fQV@?BG-VmZrHgA}gAObW62RZ2O>naK)bcC<S7ODo|VRBN&-zm-lFN|A>YqP)AW4^q5&|3sz?&K@Js@2(k;n2k~=A90{O9X;Ea}m;@o%*a!iX();o&BR;aQFzp6PemUc$L#0z^9Ef=2{G-LlX*Et}qSBiZ@@0iTfgZv_l`Vc?l?)l6Zk!e1oAliZRj5a9KAM`w|GPOKTw3E;_YQoGGkeD#zlo&%)Al0gx8iOP{HH%7NR0Pd4w8tk^9kc55N0p0aEigs-qJ35O`^KDr%<nH=7Pj22)dbxLDWYRlAtk4t8u{08<5hDA_l0|6%im){>?<<%qNPz-vQ+zcCMaBxEP%z^wuNu*@))WS>R75ly#;^2f8k`^5AClSH-LIpd^SZ!+?z4IylcMbvTeJPX8g>ruZhN&0IgOYAgPliSl!*fD|z<2-aZ2hL(P`KSf+p(Ap{Tlo-U}0e30G7Y_7{Xi&H^F03YzU4ETIVe92=oJFsb_}4IoM0+kxW5S#OGiqLmjdqyURAdiSYHC(ueV@?Zm0!EzimWc*eG~0=$r>3vdP75I<N@rL5TvG-dOoWor7!m_&792PL5~rsG7w{D&6v<vy$A5QOMVe{YbtI=&~|U4;k2Yd%5~dbZ%yC?9Fc<%xXcIAJDyun`RHfd>lSnKCIbzf$<{>}Lk88^W*#j)JD#nPF|XWONPKI#v;_Ip&Uiyw>|L>lB4py&M5$pVGxm?6Eq#0>@&G8i=UOmi;8kx)nX57}%7i3a`WDy-i@ZG%41jY(|l--rZj@p$XoO{oGZP0j$=vfEJzJ?a=9LqbwRfAmasUf%gc>BlL80->a!nB9G91l+xk$NY7A$R$&TmsbO!b3k>6gR$>^s9VFVX<rn|}bfc!}h0q70HTgjPI}G7u0;EeRH;|T6_Y61IoD4noUXwx3@7<BJfuTXtn|^;t3$5RIsu;%_aAuQ$40Ai<^sVA=Y5pX0t`a3RR+Duay^u%59hD>sUrv0}uF4gVxP&rX9#6Q1GIW!(s_gCg4G6aThrB;p3D|TLcrNB)HB)sv5Pg4uTgq}K9;N6_101sq$<|P|sZPfGAaqAV%IhpV_M~j72EpzMt;4%4c~RYIW10_l^Rh6fMU_***gfy!|B<*l_2h6@1lZ)c{lQkV4nEnI(L@O%3;995V^<Sv7$^t9fOhRA1z63xtOE&AZFYw)19BnbgI6%56wTZ)oGb+;dl6@8_XGV%DEiYQ!G|z6^D{)0X)hek17{DtPDLzBqYKIIqc;H)v^M&M#FW*ElExhEQgz`CmVn)CG}`+XL+ryebxfryy5{?hl%?2@U(F21e<D9V>DxfbYn9@=;}lJo+!oLq|7X`I@0r7e(21D2I{82WZ<Qea-*iHH@5iaP;R(M2ZK24|0EEOwtJvPAver5Xvnclr^nHbsz~M7+XEkKsuAV^$)-%xi2=s99$qOvpGte<9CrG;Y5IGl(uOUF9kY~UF-OzrNPy@Xhvd}VjZ0R*4sQ^0H2+U?wLD?Okv0d0;1{mA%luoS;U6&3%&3>t{>_p|q$4&GztN4`4z@JWk@C}C!FL3_s)?VZmX0S2=+XEo-w3`Qcs2KopxhdXD#l2)EsFX-z@Fh!W#l@6&WCr(v*qROW^GxOl{aw>!+EQetrno(FnEtP;9c_sFGUz^Jz6BjHQ;cDUw|I){m_dKg=P$gXhMX9Y;JS^0pUE``Jd@D8XeJouIqO6+vHqNw#shKUwh$j<Y*ty_)FvPWw{3hfTx{q1vhHFUBX(AZmoJ`Fw}1xD#k@%H*Ivk+*zz<Vb}v8~;37o>n7rP72~VK*Wk~iIcCkPS)r{Us8Nu=V_VSqy2tzJ=xy?3!=+N{wYXZ8k2Hb++uJdn$3IJp$K<gLm_drbX<8jHu;sE8gP-qd?XekZ<St3M(*&E+3<}=fIwaHY3Cc0v9R&K_k5h`VW%pGdj1MZ%(F9Uj14k1~*u2qD-!oA~Wp1%2B@LZm5o!xUVl>7vw<sD75=xt)MHAe4;0Lp_kK_WP55O=G9=cD6fM`_1kR`(J`V~<-D#02`T=BeOs;fnwwx?ZkSqZFdi0gI7^qNG{n;cnDO#ABR|Y={8H&d3;xv*62#Opn$qge&p4sk`QhG|(u-`8ixaob>4{l#5D<>ORIjAxHl)0CTs6s=xhR%&o3-dG_F3@em=q74K#>WTc_Oo;Dt#?3gPP`H9c_oHnS%I(k{Jc1cfC_;!__l!Wz1)@uN1-g)B01ul=L$}ISoH_3wmTA)_f=CH{q2Dns8bMD)pVyU#|RI1dR@UqR(&dBV83D_rYb(HJ^knmONL$Jn}>^Nbf<@ke~BT74wn^J#-MBs-Q&`2S`*jgw49$Z1sEHmdb$N=`=ozRgqf6j0lGES5+t$v$l=Vnop|5j|T;UJGn6B7i4mTWD`z?D92ltrqFQ&5i;BL4(4HNI6DLTz|=C`~0H45XGL=3X#{1Hb4Tp~gv95muy~BgW0;y}nqzYx?1|4Q?KsgM&0{T@pA?q2B|*cLMxfJbxtlo-o$7*97T*3Bpijf=-w*Cag6Povlgcf3LUd3-A_D{-hzPcCdQdr=LKM2-U&VNurP@+|%qVI8HGQkatTpOPnKtFiwAvSUvaglRzGmVMuxwm}Reofay^DGMEvZ4x>)$^N%?g8{9;nq+1x9e`e9tg(8Jrk8)%V4f!}V*zci%FC=9Gv-=H~uOVj0@GqAKcI!`UVEqt`{c(uvuEFK~j(`y-Nl-?*9sKWY{OG;=fYb#IPG)+FaM+7gYv?@%^?c$&7l<1tk^w|P@TwL|<eU9r%rUPa3Fs9f6`6z#D#05vtBNm_Pl1FkbkX_j5O6%}NiAx|D-DCw%0$FT&gN0~PG+UI_PJD)33?DwCc?u-_vjDKn+@Sd=)8~12Z2leKdfo+H0PWnG0YO%(6+J%fsvySI76FJNX@_G_o4HBTVo9Ac$~H4$>FHc?cCl>IKkJiBsWV5uH^qHZADMlLLJETRoAst8;o7N*_w)=+Rz1}Pi>I>L9YE^zPUD>^OtSv|9L8KHH=5&#t3KHM!*OIuchLBdp!d1X9IXZ8Z?EQo7u54et`Z-P{a%9UtN%-fkJgP@IuvVAWwpd$sS-h^#KN%T)#p=tl9W$1&0PyXqKQT13CMvj=5ZNV+wS9ON-nE2R9HEL&&oa8>8Z-pwkD+H|Y6dzTv2@W9`z+4(|P<kr=&q<s!OM%vLVa`Eweo2KD<MC*GlwPiHc8YivRFn9f^2#B2j@U;$SRgX5qUY-b<TE%ywk6sQC><+PFA<uUm$imZ9SQgT6~&~Y6@t0wiJ9PzbQ5krCTSm^fAh+m!fE6Nw@*J$o$Djx;P4P8k*mY|X#w*YQaM(21=2`NJK&E9ZjD%b&0O_xW<Xq}ZTm`&j<%;`5#jer8{ONwGVrV`cKUBjr7oFR<Ae+JiBpUMAAKJpWp9hL;k)u_h*CsQM8r9JS}t>lIwm(RZd<e{*5LtPPrQA!a!@K3!p3j*>lSYE5DCc4cZ-jtzfgS72Qp8{)=OKCR0A((7(a$=#)B}B;Z<Hm?Tf<t0+OI%%|2Xkzjo7ybv`wCLH&E1@?1iErS%GRRZz;&k))T*RM2IB~XJQV9tOTU7w`DhiJ7S+Kl>p7SkJN{syhFT&mwQ$d+0Wolnd~6&$-bD;$l;*y<FP2F23OnK>#!&c$>k2wRiNLi1r~V9JGo4q@Oo#YMWvirscha~X=nixyUar>IJZA+?I-a|95hD;J13}{PEV3N}y<|@be=hDsRsRe`o}<CeGeo(70wn~uGL_GZtpghJ$QU##m!RmEPj!fBqZ%z_SQrO6-@}Un)E3yQsfI`nz}p1V)}|1sO(LQ=-Y6qPmq_-gs5*KdaipmkNsgtv?#bPRHkI$FO9Vq9LR9!bg)oTPOH$-pPb%?*NA!3|GCxWF3ncI~bTGe{)2lpfVxJ@&FX~@BLeq=yvf29)%JQ9{E(pm<l>&o&=zdZWnE&?N;1<IUWh8GlRe&&p{ILI!-f{RKHxayuS66TOOQlhWe}H~4HNG&Ceh$~-!iNU`>`41n1d6(^wiLM;8!zY0@`8<Jw%XOIf*UE*js82?7BgU}AYxO!_M5uFB;Os65f)dQ<2(rzfm({{W#YD^zF5A{)@i-I8w4~eLE^xONqj^QeMHQGwtHg!>5MXes#7Ulozg{I>GiJjKSYaPFR@SchP>v}0Rz_hQc+7slEotpGIV@jlW>h-<n<`anGA*Ai)a~21zLh6&Stq20#A(=fWNpW17g)DJYTW>xmHhst&ZOK$@l7;OQmlhU~l(_fr<-kIE+l%pT@m~F<%tk5<!^^N3V!!=>hmZu;_uKr(qLW`V$WiEYK|TKi_{vKJ-{ge2^O8|KR_d55d@*qMl%f#-fUYunv6r;6A!z^<xM8_=TVoVxH?AnjpQwfhBOj6oYf1WA2e>NV7?s#Z}kAx|`+ZW$ln_vv!6OhnTpP0Js`U)1NB@7}Kqcrtk<sFEwohb8k{oueqYMz=VzoN&F6{JYjK1(6vR+3-|LVv*&NSm4I~<RIV#k=eO}p2v-MVMoX+^M*BB<)nt??siFY;$lJ`QS6-UY#IG3z2-Th>o6&nMO;u-nUue>otA7~dC=?)&Ns=Mv%5!|4b&)UpAadpMM0{MKv6g=EBLGs1#dt9jEV?Z9li4Ai;tGi$?w5DLxrMY#V!sGt&13}O$NPnZ+!#TrQE0m$1b;L&HG&1hfJGdvck08)+Q{#vO`E??|1hOMndeDxd}bBN*oq0$_A+kRG0cMgOG(fbHb0TvbvNl3`0p|FMcJ#0$|#`sQNra?_riRhsyU1Z%5!BF>RXk)XfKA4xPBg-$YWcr6Jn@J2lN^x<jOI9jgF;BC4$GNC|Wg<R3F0|b-hE<Ov))lN0T+y{+h>Mz<y?7q_Xy&I36l?1+12nr_VWJiGZgV$(2y@;UPD3)@R_wA^cT{OxXz&fd9g%1O&s%mc_j$fTCCNL>&CuIh!k%a6%WdvOOEORlOd2!TP-in^=yGhHsiP-d(>K35w<<z16!kg`lXKeMwd~OhVH<SJ1N?uvB2EBL3h#7~fiN>2uuEX8sBCuwJNoF2AIyu1Lg}<N|Tc@n~k+r#uphDRc2ogflS9Dem4_nc(#*(Cr8l5tYF4r3lkA(%B!c%}tQiW%S%XAmtr&OQfOFE_ysvR!H9FK$uH6?vvn_rACJYuIhcQjCoq>f@i++tsrqBfJ$J};hvDdaH{ePnUBP4K^lF%7-07xKxKC{;s7ZCb>RS=eYzJ;^R5ykgsI(5O3ajR-X7HRfet8sqk^#g!Rd;OdBV(kDQNEJ{X;bl-|9lXYo(TA*63*>4dzlY>;b8|iyIZ6vOj3VySN%XWlLCcdyJtde(^1u?MsWHI2Asfp&qQeMBx!zjA~{kLxkyZbKoCXw9A`3fEzjMl~~rZH-`G-p|CAR?Gd7zEvqyrqi~Pd-{*D`9+EFtzHK5GAUT+Gp#JX%oXxzkv77g3^0~9=yW&;a1^q7ADP;gTNDe!w&f1ff4UUWryO19XHTL)q8CttK%uTFk`mm?m*f&;(^~J~gL6a7@viaF21Mva@+H*Mb26-|QsiO5+RaF8{0v;E7+*t;>6R03tSBk4U!qus0<hUP4K}PT)gR83<>%GyfK$p{Gu=dytN_Dc(#ME&Xe=+?y-Alf{X_`&3pg@WELUD(_E2Si(!qY?ga`K#=GzcnGxXj-vzN1s-7_1h`%hUo3z|;2y7sxN8d;M@mEOsCPd9Q2l9e#ji<W$&7mSs!51CRYsK-+QsepdU;Y{OP=x<Qr)rYv~l9F%vV>0qP&<Mv~efQ1WK6Jt%AE^L6WyL56CHIwaa!)SL%5pO}t(e5E^!KOprvERJ4C*@E+JeXA(?@!au2hpuy^RYqibRY0(s{I0#3@Naen%vc0%O(vKxvjK;O;n`G-3i?Vm9gV_s&6j_Pmh3e^dJNtUg3EvT$^wK)&JrooB0fP-~L|L_ya64fhUiIAC4r=H{0|@7S}I!5*v+X&SGV6zX}l9sqj3a`54b81(<{$KsDGDJY%Ma08CI!lC4AoBJCzu3Z&6|D@ahN1g87(_2&Po1c?cl53tHv=l42YiD~=m?RV41`>po;Y6Rn$CnqA&vfsTW<r%J4I(CvS1scEg2+xFt3sZ(ZDDPCi21Rqpfn2{RVj^^Lt=d}Kli>33*v>n2CewHo^ZCNzlXj-(I_IMXNH)VW&I3MaGDF(bPZ*uHe@~MmKn^eof`$uW*2Z+$_1v*puulZs#M_D!Ui=7kV4p$(#5SQ7lbyVB4*cow0kN0te%PXfu^=d%OcSYgtkTFZ2~N|GU~e71+X>(YdD8@BMqWmxq;)nmYkDqrQx1R<`Mg<;jTCQRJZ2CsmYKEb35bT|`(fwiSYzzM3nVWqR;---|6ll_F_=J+q)8Eh#(NRwmBUu45F6H_h9F5RkwB)_>?&bpzBmHP&Ke<YU(T8SR<nesa&upR(#l93{B6$7co2Ux@nAjisu~zQi8>Kzp^#q5ZorWvtvKA*gHo5R`RV8(LEy#}7=wkBrhumynn;u8PIUK&EjzNU6Tr)1$gcZ|p?_Y|RD9@bCdI>`*cyMqk#PJy<XVMmsMU|zns0@r-|kr_k?<2QA}T}{pmR2nm&?wIr>b`CaeD8sLKE^O_Ou*clkAtN9I#c7OYySyog>~;x{F=N=iwtBs;1HeL^Z$Sg$soj0KO`ZsPD?)Sa4EACh)g`|4J~&&eXu2iQ~Ru8mQ-;TLfE4FnbuXV(m;pb24IPCQ!cx&Ncn_8=^i$Ty41umljZHH<R>G+j^X$7Y(R$2n516TwrwK*oT>vLrY5q589n$OxamU*=PnCEzFpShaI+96YdU*yL$Y_rd>6GJG4l}2gk;#Jm?P(QR#)ZdOg8rme<e|l(j@oc_zxMAj5=pY5g%Vis@v<I8HpgY`$G6m+Vu89Y?X8tm*Js{U`38g6nNVZJEjoDI_6N%H*I}zF@d*1DTjrawp&~t&e+2^)lz};UreFi)yajwc6Y(VTSJ+t@V%oc&xMmL-LjYGjsVQa2TO{rZvQ|{-SLJAlGKBDI*G%h^E%;W4&qym$PSdVmGKF%q?xpa_kBfX>laIXPPyqJ0I%wP<_kD4cQyxJAmYh%B@xpaD-r^y5*BgCw#3@G|3OEjuN_K2Y~qKRf7&T#Vj64Yl$FYYAy9QyA5DOoGyZcz6Ydob)-}X-T&#=gD$~0joSr-kvf#+v`%sj1Mk7O=*5Fb@9R!4u{L41`uo8BAjw?^GBf()*!Y0=5Gb6GB*qk@)90qBh@bl{<?sI}1A&QtXSfl+HhU?3t-PHB1UGIbi{}-UfWR3VL7`a7l*j?9*#!yu{A{COs!;R|9sV6Ffw`Tht;J+GtI%}KJ;@fQJ|NCCgDg;s!8ky`<&AHU<s*uYF`6HnjSoXmej()Lc8A?PWh-vm&KxDQumG5Ir8|QO79_%vwt`ltEP*aSfd37#z;)7qeb@gzb#Ap6-SLiiN=*eBvlCzxbuyj+`%3ll$jtNm!{jY<Q_bBD)8=#*jZua8bFo3t0c)dq8i%gh-*HaB6G&-%3G4M(lm5E&MPBW^a)C#H;bsZ2PS@B<U=Y}-LdurM$x-kwfZ(xVPT=G?-e<KjugdC~JA+r#L+{keILH9uH~FtlBXTr08{gtf;0K4&nLFvrlk769i7wZYVL#POK5?dHa<JTv(|_bZun>4Hd^0lh#(zAdm;t$~Etd5UkB1bt|IbMQeRWQ|=^Lw0dPa&RuwtvuL3f}+mRUQ4$O1aa<yX-Bxmv2)n?3@Mm@MwBRr((Rw_s5vh8>^5ZKQ(?Npo+;pqKu*=Cb7|80J^vApb)IqB#sX;pc5=>)@`1ho02QSOB+$g4A|M{o{eJ3IqpM3NEv9o$wb_mqrZS5gP$E!8=$grZdd6fkp<7I~pwRfOHsXHKzNO5i0g>ubW;yxS90=5YK*;nY{Qk9MAYf8&wx+n7n6hzX7GC{1Vp)j9zv@zEiWhEL{gUgN+Xlv`g@`{|tNcRg~fAX&oV=iaU8KOHvQrpQ{ql;yd8q-?^sWLN%w;LxEU`$SJ;QSVrsuUU$=P@b<^tlVYkfmvgxHy-h=`3$Y2Sy#0ABo`vgSUG6UOYa&B%_29WiR1D|3qlsy?bO%_r=Kgdi-WU&kIwmGK`h4iJSNMSsCVDk|F!y~2w5i$b8I?~QF!F$G6f)!h)WbF3^(c{IMIMB>HW3iHG%X&7EG%<MPuUcfm{m-AY)5OeInEd2Od7FG-nsfgjD#^o8?%2*Ve-Ep1>9l^j`zn~4PjH5?`R!A5o^cgv$K5IY||qs`1N9*n|)>qw&<gS_Q`ospV(|Y`}j+Zp8S^)G)n<)QjXLiU_a=ruX=o#&X?G40TExencGvFQbK#qAVf=cTsAFQOQl-npq@Q`hDHd1fnZRk2g|c?Juyf+yLy+9UBdhc!`lclc;f;cyY=I`V;wXf?H}-wdDUJc23idzi2i5X)lgF?{XJ8Vw0L902-qVbg;B@5uJbM8&;|PLI`K2)Ckmh4`FIjGB`7-fK>#=4lHSatWusu@bn{*I_}?oKr5`R!r1_!>-WqkUyDs5FD=kX;V904dYB-d?LAs%Q%UEb2ma$ufMss*lK_WkbXtr0F4Z6UA?U!9EU+Rv>w<o?>rmQ2%)E`&6>_@ycAY6Csy>CqpEz(=XJK8D;TX2tEZddyeP?)dR_JK{)(U7(+1mN!Rys6}@xYMi|8M)X%(5A^f`|(={ficZ($Kw5C&+lktmasP3IMASzG?uspB1o#c7_&E(*O(Q>gq`#&=hz>WhkJlAq$dDdqXOM{^j;vMpzsPUZj%<nB`3R$HEe`p0HT=(u^fh-r(lk73z>;5oLgCRtkgBRi}<IO@D;F-@4}*r(So9}{saw8CTu=W+JvD9rIkrVErBB~WWkxpdAJ(JLAlJgn=wCHv+6P7$a@yTUz<O?+TQR+PqMcSJpSj)BqL)osKM&Pe6$p*r^EEqV~AKu`9&>M9u$d!y=8+xZjgx0m5(ZBT})Wdsu*o7gu+H*Psim~iU>N%_7eLK>>SgNI|hA{JL`~gCwO7Jh*su1U9zy0aQ#hV!WuO-dl!ht`Bf}*{1&S=1)bnxv_`uX8)*O|DU~~1exunxXq{_i3uI*kRtl!p{a8_&LP0v{f?=qW(2Rj5DhDoEKr=M6i$@4R;A;UMyzc*)jR)8d@2!#bEwu5dF3|bu;NBs1p=IHm`k;i(@CTZG$CZXq7Ckyo>5{v~$_OBZNSyEqiPKnt5H1ZNyyY*{Ux_RhBcxgGF;)mXo88!DAEAE5B4dRdDhzYN`#t8%6`ux__L^<TnL0JS*8!J==V~Jfu5Xqc06Wsg>B|XV%d0n`LfBmqTw+$mQUGTMrgCY1e+$9k3i;r;O|Pjs_{gTDw~2ykaGo*#5K>xx`n)1}R8z8WoFhEF$q@tUL*ly9dq**7x738HifYH90s{~>vn@V(yKeQj+UI3`^9Ej#QXWMoWy_nSv-gk=q)z=uzZD>=sRbBLe2;Ildn&c`r6}UPxG2_+);9QD*lfZo*j<I_T;sm&LG*1N{YH51#{x|RWaATBW}_xC9?o|3_8+QmagEKmfHD1Bn}^)M@RCD&7ipwK-gCDcFW`;EQ0d0#imH1koU-|uWtFGqDLki<oQi$Z>(qZowFBob;!7{R3onn3$x0G6(db+7$O}6tn`ENLqW7Ui{ooCG*7cwbQBmC#LFDxH+TvJ5$oL@MHr85pbFed;B6D81H`p^nP|P22jn458r*GF3`5{=Zdjywd!cJR$259TFHXd|L0K6-^8P&*<(qb>R%5OvEn=?@!#*A^D^}<@6gS9A_&II5(dSH!WR<C8Vw@7`rYRdBY1;(W-I*xR3AW1JWfO{JRQO00bs%Jv>R<@$SSiYrL*@jGHWsl_9)ogQYVhMITvs<D+AG>0Ni)zK@#E10lUf}V70nImTJYBeH47M-{4m0=pe8-$K;@Mc`PO^AjP<lzegO)*0Ak69_S1g1x{&={TuAw>id#eq0M0|nsCzn$JNq0nNT2B5G(%f8+!u(XY5$~n+2A6|5X7gxl`(RF8?!gg4*wY#2p2DE!OUFVb^1RNqTR}lsU>Su9BC{E0*;7x@0@OEdCh*AQT=eYxwb25K`ftGW&*t=B<mt%X*6y8RL<L~Rhq`#K6V^mHwLjpzZZagOm7x$MKs+g5$CSHIl6WLh;HM2V9d*h?bsMvvhf#6msD0_m7%&TcOE6UR#~;Hy@0ltO|9coX_isIB^)uju(DyRg+&u~GkSg(ZcckBZv!U5vZAEmab9N<?nI68lzYv;<OIR}~sb<u@EX+QI^=s+wqB{!c41%bE*|S)oN2K<=8!>elLsFkvG1PIXd2>36>aco!Loe{asYr1qQ1Zhri*%DBV@1Af$k1}shs&JxA-swq9Evn7&f7eHI^{LbyaWnJNlt42Im4CJqEF1j{b?J|cmIMX*YzHe^pH?^L6;wiQNRH#&3;d@%me~UvV5K>Y6jdXKVY7XZ|>tiIW%<AA5vs>IHV<_lE|1s_t?|~Jx?7TEd)r5weSc+e~HdYpzs*+qz0ZIFDnB4y`f!&>%sTum(2B<^K1iLOTn0cw7Gz{_oa)*@R|hb#GWO-cRT%melG+(r$6DtG7P?NSkyK-pI=n9va^H9El?0+oF6<QFk5!jLpG#~i6m{Sk}bvM*iF^Wq<Zx)r*v|~rm|ETii5L<>s5?2U+YI#KNGKI4T;+omRaE&#}nQg0V>NI9v9)Y0}#x2asl6%jGF_+X2c5UTh%VtX*gFL^%og47yN5aZe-G>nrX^-49rLRWB5Qmpdr#k!H_A4F}jtJ6S)+Nuag731X6E0RF;nCH}^^yp6lagC2~<pUmK_kODN1_z<MLhoU|JFS~%edDnKu?16ZUVvC?k)s(y7G@aW_RKW-?1F!<o-Z^icVfMP1i3o+z*tQQl88GiOUO6aoPjB?sz{X{-5@BS}?zCtWt*$iRsk)xFa<Oe<l@!V073em>-cq+h$7-~Vp-p)AYJb{+Z**4d?bc38lkw0P1VuzoYU7>n<v{$hlw}Rv4G>jR<dp9&R!2U)~<G%<GvyZH1K3i^(K?(?4@hSd405kLrUWFKOEZ~j+G<{HAx#b@6i=&=`R*g0}Nly5!Al!SpkdWeo)H_hg1lQzY#k5C&c=g1Kc>a=x25AYZ4VdE(#+~KkNQ=;SU16<aJ_iyYhYv$?<?VDt5GsF3vbxO(Y;D@^Qi~2YmtL0Rq4x?wODhu)hi6i(%vq6w%r0&(P5>;J+dQf(-L^evVOia~d~Lt7-nJ|<JtSvX!03O|$A;2@0zK)=&gR_?$^V6XsC(MZaY5Coq<3%S+wQ~*p<^U0;207O;mW+~4%w+=R;u7Rz=B(K+ciPtJI_cX#jAlXN%nu7h*8do(}9GmJ&6?nT0V_!WqI^nSKH`HXB$^H*FK$o5}eIfPQMz#Oez|S3`NSi<lssT9Wevr>lc8I2>rGyxF3A&|5uC@iATajXhq7lPqCa<TtHNfzYwYIF5kSQBF71+{07_=fpZo(o0RruS26oo>s;ZrqFB7S7;eCWQp+fDBn?({_|yVTWQd&@Lb;81vX4;{rHwAY<LnRZpl<9e8DpwS;_c^&oF;f^4RuED%nQNSa6BW`fNnrmv9^!X@xCXf8|4FCuSk<PyOAiDm;*62Dd;Uju5O2<?mN25yEA5baakibON+3tY=;z*4@x<63GN}_*)SMc%v2ghva1vHK=4*+=qJRv!yg$0{Aa6bAHePEkk*D^BA_*${Q`(t(kZ9J@pbnNNLtU<gWIORyiMV<7Nl(js_8~~!ur@y>bHvU9BHtEtXHRSNEE~*Hp9ZsxW6{uK_)T7zU!e3D9Vr^xZrp;g4j%?9|ok@>^*i^1Ce^6Ihpbq3d}e?zycief^{R+<pAuYY!hxN8E!*a8F>)04&6yRRBza4<&(<;{G%+)svVJd?TsN^eu-DaQBQ#~%=e0C)3qC<r~yj+K+<>~LZQ;&-+{RqD>8ji=%UjEbx=q{SZ!5RJsOVom-9BQg1oC~FH;?t2$5n1Ovsq$=}t=4cJzkFDDv3Wpgz<1?2zdQk>JXe32DacPMv3N8B)?=o-)F0j?3lO$i6nV^AtF7+xJR)c?s3eYQk{&I9R&YB=&G#0k16Xlf@koEKxN7(o!_I-31}-;I7YjqnD+RP<E$aPf3?WWr~Rjynb4JtnzSxbj`>Tkhuo^qAH#rKv*oH<jU&(vn^%Xm~Db&nkweD4BzfIEH-1&4G=a)|A?9V>+~4Ox(18bx^d9b_O2q@A~89KX&e(hJtBB91*vJ>1qA5HvI5&YQWO?mCZyocNB!R_#zEHS_ooVapU+iinOR&mMxWg8ukAkNnNDdOG#dLlzO5Vs6Bz&5Iq*zp{zQu=^?r+PaK&QcK_D3!!WWrDalL>9oF~1}33HjVjjuU4g#=bwv_KN*{6wkB!eeKE-d9qHFa6KZRBNmguUE}La}=KeK&%6Uxu?$+XWq;q19zlf2OrY&j|Cc@7MAP*7dq++NG3{*IY+GI6Kg$eEJ0TUCrBLW^CUKQa|jLZ8HM{n-$LgVD=Pscn`<kjuLLKh@{<2ISkSs7iz(*rh7Qs_Omta_N|d4tG{rt8g56BE)Wk`J0H4iVkM;xp8Qb;L7Zg3|DsE?bJjxy1H~x~Wl2asMcLA^?!U<Lp1ns8eYBqEo8tC~z{qp6}-^(F05nXkYaKhB7q9KuY&hDLQkm>~RZAdFI;;Z|Hoq_a>H~@Zq-5-6jVR^h8f^mBoGr9SX8q2jKD*+Xya2repOW;j~<}Up4MUNg$pas=VkrHV&B&^mG7g39FcbC<NBT~9`_EG4dAhBo-0IXjKKXLT@_7S}t11R>-Wx#OCjc#03Ftn^ws`-KnC8u{3b{Wo_7R}PC;34+ldh!@vd#6Q4LLv=A7DQN}7z4Bf0zhu4W}mbst9&oy+CL%9NoQgTEZSUq;kqLy(jqsN^Y3?-*mTWptXLiJe@;$X72uV0H2vYD5GpxTNLvs&y+AJkD~P#zEf=#3tn*d6dYCVb<9QD#B_^~QT15NJi!4I++@JVdJ9e?ERl>c~Q5`zKXF!1AU0J_XlA};pp}*W#WWwp;g~)}Z(Lv^}v>K$#0D8@=Y%?zS1sV*tjzizPr%1<4&kSXtnJ>**pA7p9LGET`B8U|(^N^D{dAe#VoF7b*NmqUAzyn3P-n}EhMXe!o2e&3x{glNq8{k)<Aab@*U#vHyFF5#Ofao6FE7x0V0uLRlzQkNRdrPO(=9&swp4HL!Yi*V75c~+Cl`iLz@d4-#;vS|H|NK8wEx{F3?z13ii?5ZISx2&#6(>^6dZRbBrLtl@d6)H2(3=F?AD4Ap?>9Q#<#AtGQ>^u}UJPM1J#LrcQ(lV!sy3|XHiizT!2B^2Xb5AN5fyUd4S$K*)paeKN>--~sf9N?RuMlx#wJite+3A6&~ikcoi4zlZ8zaSIbq}D27<Do5SBjq*1Tu!MNEoieZD(W6H+IckU}#c%A>*!tBH_d{}QP!K|u?JDHB#rY@yy^8$<K6N=Wr3kgJ0&0h@=CFY!`r1-l%b5L;dK<$R|zkIu<0b?dS@B&KTfrbFAl%`JeL)}aQR;KXlgh7bP>nx*igeYa9aA>ykS82-RSI+>GK>^zG#DtYVsG_&moG>MuW7kTiwtPU1;eICY7kVN4ZKZA)QZRIm#Xi^2AU9ld@3w_!3Jts3^E47}?JfMy-Xd3<lI&L1pW;vnJx*}`7&F0e;6vunbK)Y&F(UCtezUadv<!qInTI2)4;n&Cw^Hm*A9q|2M-Q<GYqL?@Nv{|<qrryb^G(hHTVQPkmN7ww$CViJyv$~5~g*>?L6QoL&QD2>Zt~gLL028ifGCHA`MOz3cYnup!H<tWj0$%uUiZ8nB)twBfxnU#1r{68<z3_7!3c%wq`D<#hp8%e04eEfgqEUT`{#IeF_|V1=Dc2Y<VXYN86?2fB`^tGY$WsL0-V@+Sd)1F1CA@z_yBFsr%k|YT6x(SLNJZc*KW3*wb-8`)xUO(?^edH{B=@Q6R|wj;1F@EnEHuyU=ERZs<M}|72l5>Lr~9kq9#~dSrN3<*+klSp-UB}ADcAu;&p&adt)Ymk>79KO(Y(qhs@sL{(v5%Q#ApvN0e?F&GyGZg)z?3wc5W(epf9B$i4|f#EpKy^S*y!vF$78mvOu5FK`~~2rGaY9XF@_UIS|U%V_DPN`dzPEXud4U_xI2X{{R{D%4~f>j;AO$b$SXCkoJbh&JhcHHYrN&XvlB&X)1`1j{|<)Ld}7lF&O`2L9>`GqH@lvIR}=caP%vmV<(Yn>`4LmOWM-efdy`|JHZA%CY}e6Fi)VZpi<5af38xnFhhmi6$gzP1;}S;7T2Q;O^^KZJfH<=2dzQ~4mR~Op*cSCW`N{bFx*rEK0^oceb&4JmnsDRI^60AS#D#lRnaNEFJLdKN%`afp(9ybUDZU)%z81TD^L9jzdrHc=u>o7Cqowz!CdvCy2RTChL10iKw17B+1GgRUg&kH11=b$Tc0*~gHYD8))wzwB3){VRk8@#*rjSh6m&>23_=%fm^{r-1>|(IkziX4)9=KL#y)o{qGgIdk0KuCSKp=EL4Lb<IFrOomo#6Tjv!@aM9-6j&lwlw(LInnf2uurmUl7$2o$s~;CrXl#a@_yw>=Wo9Huw#N@Q<dg%;t34u!1!HXEQChl(sk6l{5?9I2&a4?#(!miR^qcMcHHtrZoSg4rL~5W+0Xa=Pd&og@Nd&t=KJS?ni>B&2XIhNdtr=csd)DrlA+Hj{C}yg;ZKdXWqG&o1^phro-(_&%=2ksS9#w|>=l2d4@opwo?&!_Kft1f~i;T{}!9P$1)xzTTk{NM<ujMBu5&!LMs>M{c}B={r!<*WhpFbuu!aA4=s2T&%Es%OF(M%jB8AQTj1?=x4~tsb}`Zg;9qZSUr8NbcIxj50JJky`knYw#8DO0oOLiZ%fDt=DXie5@5a3BKpDc#x4V9#HDIf!{QODLLR~om7)_|NfY(3$mpYS+RhGM#-D1sNmHp%F7tmP5$4XhP|Y({0*NxM>_@2Z?gW%<r1-r-z)f|VmYl7Eks!U`TNitEo$>V`dEvM#Z6uu?c6CN#XF~#Z1(XZGoU4)Io`+fD(I(6g=pmx50zE{q`HsXK+88B=(4lljS)WBXXNFzre>#%2?CcW4+C7QzF3{|;OVY6~&%&1lwG&tAPey|%M1H*I6(1bIm?hd1ZHk8%2oOcdB~C$h+jbDk7~BMy?a{kOnSPySKb@4?EJ_+!{vQc@>Q*%}J2D36PhS{`m0^NeF<1{15&~1fJcXU4-e9|(K`fF(A}=a1kq!#ko{PN>pnP>ow?Q;X&g}&>W?O(pHL&U~fJih<R(v|q`uB}H+=X9NHFiF1;GB;UjnUe@*@FOPnsUCKWtGBaSYWC>JhO+Wd2Pbrvr9Sz=z2JeV_rXs*pEZ1kjMV*M?#d`Ki_FlPj=RgZs6W{EI9_PSRHgW_%XTvUF8O_l-#%oydgNW=F@=u1jQ9R8~7K>KOG7?n9Urv-%=5856y~p(zo%03Rvq%rykSid@2_m3x4KP3l&sHlZ|jGm=qF>xkNu^H;w<{*5(zah3oy=59L@h{O1mUKthJSops=uY!f8p+Raw8Zx4>~?Tg2CIGO<cr-Qi;{DfFOk-N0EE-fy5GDkYe=ZQr6w|;JCJpncZr4d<)o4o77uCTl|!7N;W{VTbCjDZVyxXxZP^WaI<IGg^@<?(HI2CwaFO$9iA7pj#9Jb24!&j5}B@CZ?$L{ObEY%>8KosCEU#{}U!B46E>Eyaq33c~ZslEIoJ`!9@`$Y{_Ly+A2`C6Q2}p{U(3u!X>njJcZY$$}B=aitH^(cXVC;1nvrM<7E`8!h6bAm}o?d!bgfWO_W_R2wS4ZA40pR;;t;eeWBEg#tREXIb@tuH%H}G=>bl*|1y<{y71;>h~O8+4uyWmDvB*C4+NrZ6vnhoiTt~ToI+Nb_qGe_@#`GDP=+EjVa83r8QO@0_LT$SIS1fWE%S5M){){eAbZNc<KA3Qvp8fdkAKmC{&BMcq&Lar{XjN9~lC&7iT9XvH<XM+@gt(mZxb})sfKS0BtdRm?IeL(?FMVzCGe8g({(oy%wk3UHAI8y=omIB^G}U;uKpYdUln13=@g!Pn-0qs2QkK4YBA@DQ56q0sO`{Beh~g^g5brlR}*EOCD8iZjx9zjVL)N_AwEl!Sni6-tR+KhGQ*LL(1$+BMRM`0?0VW*>`_2-Kk03)T)L5VzKc{al2Ye-%Q=q_0egoWnq1_Z}kg_X!?#VUNS2vIGCDirUA#06sWvy5%AATQ=+3nDMEznWv@ua`%l!q8fgkWmQq0Jw?m~tcz~&xeWE^Ur-g3D;})=XL3xxN{tYyu`=+x@LuL16%YA`Hx^A2^vRFMHAEUEDi&YWKxxGAA_o$dk6oKccSZ`4DFBOY0MVC#~SM+bUU^>o82DNQOnrJsV=f?ZLp_RgUF%C#1<mXD)!A`Ji^A-U|v0s;Ce<yK;FEz|2Ga%R!V2xIK#00$%ELggz9mhQG*$q0Lap!&DW53IVmpUwh)Gk2ad8f_G(6|9LmN&5{hMr!iE50>39SE<o4e4KAHT?7;ZGkLT%t@3anGd5kjr6x2=Y?e;k$F~?hikbLn)Z=`iR*XX)*$40reN{I*skuC2-syW_-uA}qPHZ8!~6t)ar|w#eYMM@`zZtJ*<k;Gech7XBb%s4D1UvR-(aPjr_dsr<|H_`T!cerC=IPE6Cs^^fyvaK7#PZkFsH6(iBwdt;KrTwtcBoN;pjsR52J=H<A^|8l#B@bDb^#1NCWmGtzTm|=XnG5$?YK5RHW@`x?flTN(}OHLb;3&>=bgxmNGbsP%s8#)Pci?c;2Ui_&xk_A!b0y#M7i%@cM@lOUe_!mJyuKgi(w}cN<k3G$9aqVC=(ec1u>?8F)G!8)P<<-8Cq-0f~)?sO7qopNVVMzDVd0IE|XH8g4d}ISo46cWy|NB@oYW)hh25ifzLdri)ex@A>J3D$(g9g}-$eJq5kzl2OvYt68AUEvzijrk6rh^ed#Jd2RTGXC<dA)fP+sHc)43+!YArm;E_+^1}JAfx7Sn`kaEc6D`n<<FW~-;b@|}`D3h6tP=ElQsIz5#Xr&7s^N`8PhfTr)#-f>>Jje~pv=ldwqQX4AQp2(uPe+`C_gn}yEN}GzCCp@WdMohRmM?^P?<|D@6gUJC6y+LCAtv}ybj;Qm;eXB*W@zJJ+bh|A;;NP2j{7l99>s~G3?)u%<tuxk9QtIrhJ&-2FZ6?L3!{hF)Rz`>Rz_W``%y;M02+CNsRCe2_i%UO6N*Rzup<=d;yz~R4Xp!P(C+Q)@gF>*4%5cjrsx%#TU9s=1vi3qWol3w9|iEk|v1L`>I7wBnh*@U_{n&g$xLk;7B}=1fvJ5agPo;#dKp#&E$+CRJ1fM;nX7?SaKXWN%Ui2w#^;r+0YGd4jjTr6BoDz5>%L8OUvN@e*UATEg$J57NGqDWx$BX9vrS@YcNpc`NC`XFciC1K<&amX1{71hAlurYVBcuu(^-zUY@y!|1>s8HK2ux(<jXg_1iu-lx14RUmN1K&?(VI=TW1Jn#NlUj_ueogC|uH+q(XpCMo(mYoVt$dv`j-c1XmA1E{ICb{baIU++IqVH4CW>(VC>s8q^)$%q<(2aE~;WwMS*-x#Z8!oD3Pt1KqfUk~1UV(FHKS?X5uY1sc1dIh1<Cy5#kmQ|N#I7RiNM@W40IVl-p>FU&y*6X<^25Q8be#9s3H5d)iz+rhE&P4=#)&r)Kf$CTkh1XJHrjL(56V0u8dmLJXN*D?m_mq7J8q+B4D?IH$z{@&mS(7XV%^$BEpKA$l;{tvq@vik8U`rhhSmcb&5ryYSlCt}^3HkaEb*7&5;TJZkyVCO$C{Ub$jn3uctA_Lss0ypf7Xx?yg5J<|oSNv4@>@i3D|?Vjm&lm<Eh5Xu(uhkzR(QBlvfFwphTv?StJU#X#?!gPSE=PKrZ5aa>xJ%%;{gb^2n&WQ^ouI;>JHuB(%&SRRbfEAij=;{)JY(bkg_L3jv#tpITE5y`Q?14ft53@lhIB^zosk`MfqGE_@L6X5P0!N;i%Y$YVd3LD}?F|Uhm@K=wbyiL=?C2j`-_(9vAX>l{#Mw67J5Fpl#zsB&Fm3HzFUVpB0aSI4|_`LwyD$7`I%n7*1+{9`})}6rKWS7S#N)N)NjI?$JHKI?23c+w`;h`=zO0nvdUex-)E0a@Vbr_~KH#F8t2_lh~Y%fqcXKfeA4gbI#r^=$lZ|5-nPG1!Q_0yY!Q~Dj*hv1y(Wj-fCdX^Ic&P3jsd%0zesCDmfZ&X$Id5Fa%tLvH&N>^o{2&GVE0Rsb55{ucGGUeH2MYvBMNV-o<AoS}sK;A~mk)SV;l3tEjYeX^ABeSX`6}dH~4-J|b;D47Q7S!B`D|XR&H_dxtYJtspU<B!0|jNfIUKB;tcOH8x?KPmw7wtkXGgs!{E>8i*LFp>gM-%dgk&*mTW3PQX)xON*XW>k5S!P&w{RCm1sziEoQFCANNlOS4>lsXl4$=JsOx%?8*#Fcv|fpnEY4fA0^Mw8jvii~a;T8A#|#jLr|>It{FPc%u%b&^e}COdM=^h^IHidECE!h?n6*{Bk~n#FHo$+mT#VtLHQ}He%l|fF9xo{^f#*uUn8U^RgO-w2aIzxf#bqe8V4_p10`;*FggRT3z!bIYda8X!6y>o!P7DNFfg$dn3<hZxXux6f)omZ`ZaHG~@L53TwnwBqfd|hsSDn>?Ug;oh8peM2lw+pjrs{ffdH?)cgr1HwYuWp~@hke7}tzQ<l*tee0oLwREC@rsuk1ZDd{!lPC(;aLt=r@|@nLkN3_a{_-85Mc08_q{uFjeJtpDvonR<1DYp;L1ww`t^o4+*#i2lAolgb3dC%^4PIcUazh6c^C3LSx*f$>=CdxmPw)R5mlL;%mP+TUcxdG4o*0fY)j*8_N;H`~2iV8Bu_71z7CC%<S<xYibKh*i!<%Z}ZtyBZXcO;1Bro=&FZ0+B8sN%v2<*%#WUlpkKC^=gTvx}Zm0*I;rCGe1qelmsTl6PK1UyFJ30)ua`Bt3QQz7g9XxI63e<tWYi#^*JO;=Ls8axrHvt(@?{2;;w*!o6H4t@<P40Vv50^026#M>6p7S8!X60{WQST=&0ZI=*ogYfYcU6$_w^~4`+x&W#_6#TJEqeT4+%l?n7t=Y8@EseA}HO8s))f)HouX}L5Vn`pQh(1xNaQ&)feToZ@>^;_~;gu;_pu&rfXv~~}OZoj&F%{UVHiG{fcLVlkadwnZsBrnJq3dFB?CFMiW(GX%-rMY~)AR^+wENf58^+hszR1!*kD(?ynNzU;O%fwm2@S}bM2$y2VbvrHtEnphQOWBP21S;QLA=^~{zS(<H$C%t1F|FIB|L>@kT*?05bXLXfJ`_QgKQjk31E68!^eHjYQvERg(lqiiJvK@QgyF!rn|uC`nMeTqfh)?NqWhVx_Yq+m`g<??}))!>VOQAowF6!%$NN;kkwS48!b@W)cLw8PE%XTd5ZjFys)`F_=IsuZ8~Hx@^e(Om!PF}oHJgF9|%rw%z`EX6Z;Xy#;C~43K?pY0UOJ_JjUB)a<pU8OL_6qG1Ue3PxXwqCd;#J)L*@#ug(D{<{+{rHYB%5ywF3ACn2JZDJ!y^()%Kbn{%0rc=%U_NaY80f>6QOseOxL3(H9;AQFo<$ysR15;fa+&o079Ib%`C1KMz8`nPF>@4ezEkC6jpdV0Y0kMKAt>tk3@o=l8^xeBtF9jHZ=VQ}{*IW_`cks=#ts>)TdYAqLAf7Jsp!4z}+RZ>7-GK(lG^h9K&@CdXOqnPU=BA12T#pU#3%dK1?{Q9dnnLiHt7?}t%3v#*iO9;wdbz37M<zwn%lUhmcA5gjFvo>>F+iT~C_h`V0jD-XHTqofA1Xtkc$?$v1AO(y0q3GwCu#(!04i<Ouru2)fmm19fIiyrf$k(2fgDg_+1&PxVvY!(#0JPNB5foiYL08DnwHgVM%V5DWB`<E4K<KZY42d-=6dkg6dZrl=A0idQCVLjo;(~OA>kWUaT@2{lzlwmSl?oiL{1Z=Koe$5|T&l2>Y6`(9zT24R3Gn<m0`^T+wi|h@qbDP_O07Mv?#iE5vpUFS#KLix>yl1pA$X**g&Qt;1tY<4?PbVmP01>5V*NqY1E#z-_<fPU;5V^q8>*hvkBXD>OktTsiXwu~o%+U-@h^Q1R3A8Hk%<2NiyF+Xf^LM)0#6l~^=oS%kdl$t0Gc7)Ev_~t25T>ceK%X`_9xv*bTBN05kmGoRp$0VEP4H?C6Wz~;eTfng$Fi=iwtkS52j(1y*paeMD^5}X-s;sJGhO!`^_C=vCoT9PSlrn)gGyNFC+7cIyVN@O52MwK?@34LAX)glgEdd$OFs525F~IT{TjiNY$01x%XofyjF#i)8u5TysVd@LW{0pIgL)@G0sVRt28kD0r!GS7-+8G9|GseOwR$SS3(*O`ew<I%31Ih##-eqfaRVSnja_}1+_*6;k`GW_Flbp)7FGPg<HCb7a$uBP*$TI^>((rGKl?StC@H|+65BO%7sFBI7Nm5LIPU}(I<V^QEx$2@}bJMRt-b82<7zj54u5$+CB_8R1Yu`e<2+R#-5B7^#EiX;6?l4RkHwWM<v}a2r-Yprm2Wzf9D6@djEZ6s=^+6;xWRtQ6_Y_=79cIiLhkmdYSBH-8uhIsCy4m^Egk&&Ts_8|Hi-<wcvXDz5P`iE}Gb&oLK#05mCw(5FJ8RN2&Ay7smm>8rUu&9wl&mr&E|fqHFvd>^e=tMyqz{jrfSgR$QyNR0SD|(-UiQovyrNwjUjbCxxJ;R}~UQpudKZROf=9p`lbNbi4|WHKcrCo)QiWj0k8H9R((iF$nm_44|&$fT(iBssB(UJD|I`tMDb)r~oJb<E3l6B6qcPCtpbD?X`JMVCTyoS+sBtxc|2AQ8T7sNjCr<iJJ;-o(4RyzP3SE!1f>Ml70=1c^ZD^MC5G($Xc8X4cEvd4Y38_qtA|_J`mcdK&D0EI-CEoKW~y4I6wNp*95MfPH%YH6rd7#c3sa5f2<ZCG|yeCQsH%v=fHiNpiJfA-OPo37cnr0qcf>vHX9id-Oy^KHA;+Tc$5s32H1@WLk7Ib1;?<dHUlz^tl~{N;CSAgiCg}5)+i^9h(3%0npX+R4+{qJpCRcQ@P6V0i<$()H1X8_--6PIzh}D&Kh9{R)UyR;&Bcob>54bK@0w|e^w>2Sfhz2T7l6*6JV>Nm-sr#J=cY9V{*ks8eEWjs0)V(HtjkaEB8&)_3M4>DOwlQj)K7HK?^kigY#h}*h6mL+F{*Czx{82fmp{0R_w4`@8a#+aRW&ElW@fVSX}aZ#I&uPJgsKOE&2j4Cb~g;0Yg<#|0f9$&Syj*U$5N1-M1u8_wn^RymM@VGa2IaQSkHh-!Yo*R&X#lPQpO)IuxD6J0DO#LQ`7|0q_5%o2mb>zfLPozjQGj$Oh?HrQzfYdS8roCxA|5fo4UluZvwV}^~uQsv*L$Y7j-;F<_>Y48DRRntNygqCe;J2jbs0a?2X+ZR%1KAm-RvZCsCaE8GAtpL5eGy&nc+nTpe&QjGLn6xWN#v+jB5*nE(%lDgqUHUt`uTBewzS?2b=tXPF5gC1Jj$aLhH%DH3g*Xv_jH<#fsoxw)*3sb!q!fciH74HM*8Tood4F~2Bzeoky#7j9`f$KFIu<p8=isdBgk?-?+a)k`*U)<$##Ad-<x%P7HPQA?7im1FIiYn52>@(&lEA4Q;faG$FtUT~Xp0e#<xF|~Rv=Hy`bUL_C7&P>Z^_jaI+S9)wgQC9ybD}~&h0YRFNm7*X9Vn5!1`EZ$Sc@BhYMxyPv+MC1}dUH(EEY`p|x-P6i0hg^{eb=MCohvI*`a?s2H%Xy-w4-oT^-!vTVkLWQ!<JyI3DF&l0@sy~Y$TMZ$pke$EfNH@WR7qDYh4Nu*IS^?`z<t5;FGOJX7QZA_@>T&lH~l~LP@%_w8%RGH^GC233H!yxvoy7QJ6#6bv^5FVl0^9f_CRdsdkTEu2vdRTe;o|R>0ZJucWQ)di?B+2?&Nlvw=E1DDYtn5JO=i3se<QWHsNllN5Q!=m1C~R5a?K<LbK0MHNhRd^Z6ouQ9Q7oQ@$yoUQ_KPWz?xUoEa1!6Q2M6v<AUXrn*;BB;|085N0KAt9wB*o7DwNXCEF`RQ+<j${k3U=aTS1HBO{mXuMlNCT2zS@OZEfym_F)bN9-yHl=`82}pX8BkNTZx30@#SyDgcQ8%02aInyEGN>{#9b!ALg8DL#jAu>h#Je3YQDQTRZ2ApOIp$gi2)o3N_o=@D+}0q0n*Gl6cJYjt`bwEj{X82A4UlDX!J<1NY-hGxY*20+(%B(v5d2Gm7XFYB-rb!_;RE))ay7w%)7r_7lfFcc@#^^qFO6R_H4ZZZZR@uC1f!KN)Z7uLhwq4stq6q68IfOMBS&V!E^q8HjtIR?-{POd5_O|qsq)vp}VdqF4kQttTrnMb9Z<5PDw3EB9w#YM-$oP;P68C0uBT10<V&)j&5S42Wy6WNLR%BZc%^Ditm0_@6<c`^!lOj89hsT1)Y1+vaBCQ)xsUC=sk_+ANMKl5&YQ*&SW+|wOX){$yAKBw9bmE55+7De<&-%g8963GsXvoSHp2#)v;btFDCO*o`qadA?3WVU=SgpJpwifQiO<aJNWqE!$vs2z4xt+uA(M;Z?$VHbG^_msbz$9j=~5%`d=&iITaF*E$K`CbIS*P;hPeC?xC}~(jGthIGjoaw!cfCFjfy^R2l+gKRO8chO^enTP!c%bO-5AxK4TggpW$^SJ^FQuvq_Xi>2&Kp+m`+3-!z62`e=HC*P3t>HcImoTnB-3Ut*%SDo)uYEjweuW%mmmLFyF>5rmfF&GSHx|s9N<mc$;^XaCl`f%q&(6}sr7S;=eZIhZSr*bS)e1@`3kQ~bvgEL_;(c&D61x_tdD6_Nk)eu8oU;praG3pNVNQ^k_H5*baWbS?KND>Xn`_`5uLXUwu3UTObc!6Q06#`;GgvkZr2oMe&xWR%54meP7F^JK%gpbDPB<#_1EuU-n-p}Y%I?PB$>d?hFpLBFW3EgR=AKx2Tz`%if@pX*S-#PVma6XlB%J%uxVVv>lPv<6e@gwYaaXLud%YM{7=zh}wHzlME<)qKW_dTh6lFA2BCJJBFjhz6>@YE*%ZL%PSx#|SMfI7>mnh6rEQ!QGjNnI^A%nu6~a0E#NLXxC(VU*HP-Iz3RwP>>W7;%vYpX6Du&c!t@8qoES0b<dnQJ^-nVMC!AM1?{VhgHqZ+yj;cy89TH{l!VVUoJe7&R;g1E;bnb>1*y6MsY?SE(xn3lhsPb7FGtvsG8AKn0Z1NEVv>x;06vr;07SB0mRC&GOYY6yPBc!vyVWO3Jp6P7iyCp!Vj=>U>)YVHAFFORQCz9F)j6e$+7c2YJmw7JF0*I>V`C;T%}qmP?=(%oY6gOltvJg9Ve)=0GOBqKv(PrrL=Sn90e^sh*U^(WGtfPCb%_F*NjE%tg98pnlM;TDjCigG9)FU(B>W4IvLe##(FGy)rpP+ndS{!ecF&q4@hv61H^)Ghe-kih<Cu^&>C3wqd0*fi&r@k_Zblykf?Tgi0=Op-?I@b8L0Uhs!aneoXx|j9OjuilnrRKY@$|)Wik#-Z4gCZWFjIe=OY0bo;57X+fZeyWwB_g+ag%Pg4z|KU5!HFRJf^|29|WoM(Y)RwXy**AysN(6iXmD9HEB=EKQ7{uloldgeIztw!h+3Sj;(tDEA?Q)i1`+pjN(R7**?`+=38*v~l5M+)z^N6Re&>5A%2+g_du-8C!1jiKxP|p)rKo<Kfr)b8_n`2&Zdmmm)<8*#&8~s<k-O-Ygg^bj_)Ag+jfEMHHxFRf9DfA<%rz@YH0YYY5{jtfHxCYN*0%u>=x=D*&F%4v2N`hrQMGZNevgqs`KYImC5B;-SU395nNT1scb8{GH%-!t=+4mh2gnU3ZiI*?mGNd)Wk;D#lLugJf&=iUYs$n#H^e+V}E```Cho1QHfPTs38Yu$d!9z51b<)!U8F*jHWa#B)v_L9ZCThVR#^c>%(9!7@LSl=eN`lK(9pW>~h((@_>~P(hduYeu4trE;z;+fIfj_L^W0TcCRt#Oi0=wD48zWUJUKQKv%1>zsFXr^4^#@q~T0&Gf;G4D5{K!8$q>SmM>JTg;Ei#A0}v|G~yU>i|vbKoPCt>Da=mS~$Yl(`jRtHk>D%O?7>0n|yOHW7HO%q@mbgOhh0e3@TR>N3^LH3PdAvRcnFj<5^y709_XcB2h$bXrR$<jM#$G59f3%5c9`fd9go+ezRHFC}*78<nAY5TpV!f=YGr-L$yF&tJ$dN4G#?HA;T^|ZwBnCCXkS7n@FK)yJ`w+v1;LDpii|&L^Op;f*^t+un-}Nz<5@^jb-C-cqR{smmP(NK#q``p^yZKi6k_R^$eCqi@>^EDz#QBaGEFDR%V}zJ{HExz*v@_H3bk1M3KBfe_$Aet4hVK3TLYvt=zwCudZV<l*VdMsBmFXM~*(&u|Kwx&$&4}75LjVr7pS%CGTVZd+iYVgAg}ezv=LhZxliw?Z|xZ4X1nhQ35CANt(uw@4?wLzMr$7#wm%wz96$@<a&_@o0CmCK-@Q#?_G2DqZ0QApRysd=_Q|p@#W7JJL2FwNF^5}O8HM`Y>(X_lt7+~kj{@zKfcI}?M~wG==DHj$CmH$!TIie`#bzKX$10Gay5KU<<F-Q_y8l+wHaM>Z`a-JA#C%4#A`xY0%?rEmo43+5jo`rA3_K{ev6T7_IK;|Egg*!0v#ZfUhcBtYlmw_W<P!MiWB~exNiO&obR>AqpODIbJy<c#g}Uk2Zlg*%~l_F#azf-7sT?NKs^ADrs~*zM_WEU0~_WIGfSHXm#HVN)5cENa_Ze>byN4b*-}q#YO!jqYM*2*dQ;1qqlZV7ZqahayYOE&XT2sFGs+C2g^#IRFOv=g)5{lW7-(~bwKVOasnY{n@ii#0L9nr4P}@Y5sdOu=m0QfJ78q+<N{4#Q!l(%+2quoyTQLU9Lu?{cTZ07>_rt)Ts(r6jG^y-U{&?r@H&J0#UY)4eSUm&3t{Kh6tQk1n;h6A+`GWVN;&3c;Gz2_$HxBl=6ZLYb@ReM%IP?fLghIT_%^l2yr2>SV&bq_FpVpx^6~kJahsC?rAR7a9A52mLykXrcz~j|vA*hz+WsU{()~B#j_Qh%91;pm2v0wF6&pOyKLmL1EJYZsIm9Ip=T~aF#uFow`#UXEn9gb0@b{@c;3YD!u?dr%NiUuFc1r2NGWE98C6p9s+SnA0!<tgW+3@c(qt!-M3hS~8LN2h{=9c_MW|G)u?s?rp}RIN(k8i9vXN33BHjD9v(uyi&^rF|^9h_p!%YAN2$FsdPSPf8gX*1s9IKy_mZt~+bztQb=+T*3QN!&<AcV0bREsWNXodwP}ec`MH6JUR&@{TQ9aZ%OgJw|x71ffD-biD~Ly#-$;nV%h_iA{?s@M>C+ofQy4KpfNq|K>~@2wHg{sW8&fc%D#ov&3&&l3d<m-36(%X!?yk0wT1p(dC_%r(3#<z&bQxDqfhHum^b%fD5}{S7{j-wJi#8Y&%SOCAh4SYhr`KaDk>b#dy}bGbbp1vcjygp(*nNcFI)VUKH7KjLIQZSfR6p<Uo<Yyx#yTT%n<7sMOy+1N8wO%OdKJ(Ea!!Sx7w=u-hZ9mf*)H{@w&LUpe)xQRY%>ay9wB>hWc;|3dOVV7OIBF<Zw;NwUoLB0=1E+dJ;(Z1npkm-VVI~&VfLnsRHp(>!`Z1lm=6~|J|)}Z)yTDMpqXWMO(Y*v=M9{W@i_YbM<1w)P%AzD}H-eVbP;@YSP#knp+fj(<nU0&nVxs?bm>*m^$?jwcB1Tbc=$DjM`<8F)xKtNfbu4EW@JKszfp4@r<&Z()jkO%~aL4clp{fCMyc_k(Q#~icaab3sj~e0L3Z^T9t#5p(Rrxs%6&NT3J3d7ULQ>t~E7K7i#TGstRQ^u3`~fDn@r!yJc0?d|0pUI;$h4nI6_YYokW<*tJmYHVv~hY6irK5L$_sH#EVeN^N^!RB1(wHMlpX{f(+(A`Yi9ctDA;sPJG>;lXh=Xz%YZzD7dX++%Z>`1e*JA`fsT9VusEKN4uLVm9w72)HTibpP68J}~Z_9z~Z~Q=ISMe0S>T2cr~3uNxm*bhivr=xv&oeOhUfrU?X+Fm<X93RohMO!(4+mU@a?!*%VQQczmI)|??pLJ3wC+zV&dRqCNYs*^Th_KBoU?-{79ek|CxpW4ZV3Is59`(zW{g){N#4qVF$;!sR1lVMfr7^g-dMMO<$ljg{7uC-2tHW3BQaX1V%4;=>@gbPH*K_aP=Ok5yeQ#6?1dyu3_(!~LUO@)a=1j5VFRE&ygt9{Dhq02@oXe`4QrY;w$RhGTNJTMS7ue7XW_{pge00029KmZ&b8c77=U^te9X&x!!2jyuAN$G>Ps=Q|{K#FCmxtu>h_$X>Qvs8$Vzm@R7_4Y*QyA>1ijZs@VQde>8>~Q7}-EhJ8CP)%|sE07EFi~1;*Buq#l~`~c3bPwQU=o9%4%~K@vjhFo3Z?^}js_S6`BK?tIpf)x)EGc~Ca7yB6lY`0Hsh!Gz+<$X1jQeYv05{+RHNrhP)=itEV0Z7VJfQV9JII-?Tiy^_@DuG5xy44&k^(|zJM0LSM!(b!DpWADQ--<18kfnhHW^{6I~DFSL?#6Co&`b9jBY4uA_;YUR47I_|F&y48OUs09vJxjlsZy8$@Oct%(LB2U|(bGQ>z={V{D~7V9`3X>TE#&E$Pmx!fHMx4I!c9$Q1#-P~wK=uvoTcl@9lK@DrofXcecWuXzn2*)j}_F&(KtafgQjS*x?)~$QVU$LPI2mhgI1TyM1WCFwQ7?b{Xw0&*gHH1QRR9->bL?YY0#^Q3TI^Snq4>Aoj15X99bDL9YpkH^o`M<rC0JFlL_-T|O#P2il*T(-!MwBZbaNr}6{cD{Vi6VW9lw0I`8|j9PEqkS*)dia6zMq?b&VkORu9|v4lG6wSLJxX0Y{+r;daq0R%S<1DQAG=No~tUoV3b_#zo%T9-Z55H8m|BD>fB!s)n3#J3`WnGfj5oFfI~$qc&LaRucJF~#j6nZ6wFz|#R0S5@3ZK(|H4z79Eg5&Ua&k5T(2-1Z=!~%CXjXqx_O!`qoh{B*I9AuX+uoU7k1man@<V<(vi^;vTBfT&*CYj?KoQ0xKDo`0ff5I!~Q4W4?~k!#UEc^p~R?u$rx||BbcwUFm&~*m>@WxmRE0D4q^pA>Gc@7DMogXUoMYv@~s}rYS>~9EgRItFF*XaUV7v3p9#Kb<WtiW59j)y;`Yv%w125mFAaYt$M5%bh(Pre@Tcf>jyqN<ZYvJHjxGrLO9o-EIf<SJ2~8Zy&<Z>eCTK43GXC(a7iMl!u#3c<+R~rs#B1Vd35T23tq2Vg&#58!HT!x1ax743&HJe$J<S4;T7<5EYVgWrf>_i9y3*B{UIu{qf!;>!2$x5d8!HDnkQ*^0wYKdR6~|h7YqWs?-awM&AN&|Q*}`uHQ=t7D{R}s$se9FaFyyGKq~Dl@c~4Jn97V#N-Zx2Va<9M)V6|7*%#VdBfA1oCi#t$12PsUuOX<LG!t8TzoW0&9&Vj0A?Ss0fqBN^|Dw!r8g^xWwY(0UQvZO2)bFPTCoD3iWK*uyNBiDmL|ExTZr9Q-Vq4%iYHIBrKT;m<(7^)nroPJnSJYSoUR&wwxnZglXbbEf}GA<jOHxF?V%+9pTHo-{Nz0sYhA*f<|-zi^%A%aoKh+QZlq}6-dcE({iws@KtmK)N?%6EBR`@)3~KTJJfYIja<Ii@s9R279@wqT)`Vo4gHCU=SKmQu!DNdFIu_WvtYw1tHRP*m!GWE&^3bCcA7iH}74t^tPi?0h0;ry%``i#cKN%p!$Ks2Nw6aI7J613sXV2d!eJ`7FB0B>VCuzw@k)(s94b^MB*RI-;_eqqm%sdYZ!Xg@mP<1sGSFS9>q-_toyOCGG{+{bng=<HJ6$w*E>q#GBp<dknH=dl7qrpk0<i?k(Mg%}^vWLhbQ<|BXvvoY-8(iAaV3^Ep^KywkL5xedPqeBcz$801SKT8X{=$~LHlvMg2}9ZFz&`6wLr$x6Tl;3DWnwW)a798tQSjS~k%kWqH-jL%TwjB#Grn1^bkPyeUw-#zJ8`f=RcdaLLR$^ZX}ERqHi4op<)6)t=&Iz>MW5mL0m<eD5ACt9Mq!)A>Bwj!dsGg33rp>N-DnVig0C|153G3eCOSu|rJ%<$#VQc|1Atd<|YiGtzw1^!&yA~QizxR~Z8eCAiD1CpSYDtR3Cqhh?{aYrOT)2H?tw7P5)t0`A~&eDK>YM#m6?|%6l1<3b#c0#ZSGhG!9OiM?smKfE$x{TT~8V`64jGyR&JKY7)3M!ww+!ujv1q*@FdTQt#r^m-{l%V|!9r1I032~1T)=riyRY+fP;GQ-V-=H18sIIy61PZ%D(km9nSSMA}q$2*75pry$|9#z1VpqNFB8|<hAyQ&&`emRF?4q8AXk<ntG?JNukMDFY7%_h=29sx3*MfaCEuv95&QYg#)Y;FG)gKs~*Z-=p%QxZEc&P7)*#^MS>5<kkXCI?Zp#ACkyAiS2C%8jz^(jndF2=nEWeL5GiG5f(vDaw9My1r(uvZ6NiCj$L<uFnyvhP}y%e#f<GWB>qshyJMGA(@VOG?X<)8fG<!=#*EmATAPS<`G*eGfn&=&a`wvT$~gV3<Iskf^DEO@U0+72KpC(-`-N`L~zTAL?rHEJC;v)-@|L*Hu-UmPl9FI<cUs&8CWdrZcEzf*OjSF*5{p$-sMoFGRA*RMKi*{C;tH#so+8s~(1eQ^;345uf@h^;<CJ)x(+r(dx|o^NoQ=oR1)8BJ>$a11I@broIP>6_2@ZLVuDV;|LRRsvHGH?bSkQNvh||Q&)D$rHQ|nSb-@Wgx#$=vmph)1p!WF_oNj4-8aLK15)GBWpw;x#_WbQ56!H)Ut<O!x)5};y4XisQ+CpJQVQE@=k6jXH#3*BmKH(WTCM16)I?%(KOW=<sw>NZjinoZ7$lci1G?P@SkYG*hikl9c@AYT)LO_H_GBcPyej|(0;&)wmM*1D0N&2mm0Z5^+V|sk1Y*loOO%VY8|RvoBh-&W>ssF7xeSA1W|r#2KmIM#46@2`^H#`&TEKMA^7Rl2#L$Ql335zRF|9Ygq<7@!bipSzViyFOXvqGlhr1~RBs3*!>xcnk3pB=Li}?2%_Dz-)fmYMRi*lR#1lR(2JQvl9&saj)%^PHj-}=1e8U95`Ez~#E!&hOHZpJ*dND!|~0yUg~6uzlh-0n}u2&s{CbpF1XhgLM<{CLt1QEs=I;#BU(d|e<r<PS&62-eWx0xj+BK{aZvO&hHShrr^|&bn^Ixs$Y4qLgHqWG1l!Rb~YSiJB1SB6bCpTX!b`%kZ2sv5OC(BqR<z6S-)p2uI?9fQz6wnXdFO!&58!4gjB2r(dy6qGi$OJjnm|*R2@@wCPvNM6gdVCy%;?m@6^Fa;5GPN+dxn_4;9rNP-QoY8nU3+3j>nCM3f*_)|<@n#Fif`a$D13e8|CL)pdUSJ(R+YePqQ^13Mz&W}-QAR>qn3WNZWmyI2y1hQ~|Bzht<m0R!HH=X+|O%z;9g}iXWHMTpYV2Rt}mJVt5zM=o6Ao%Eoife5^fqXW%vjV!|d7|3qe6$S(N}A3OuCc?KAh{*Kp@Ax~#wZgHxwp#&5U?ixO`&=w|Ljx?oIpavFsWsYE~_ks*#h(+xP45lr6=skQbUSho~%3{_&FFtG5A||5jCMsLU#5s;W*a60L+0Vr@BtKZ9A&q$hKN5cbW)nj++udc*1;a(gi<mabQL^Un_7Rfkp)pAA5ZJtjnZBqHhz|gH77i&JI-2u%m=VLslIPB1nQcBS-6*`;}&Z&<7jc5Co6*iiU>_QDFi#wI92~!n~lX{V8CI&}(%6tCvYEsnBfYx0?*sO)6wlRM!bwv;v6qx&|{<mFvqSXlRT6Bc2ws(o#FokaFE@2?uQwWLG&2#pF;uVR|@4Af^IbX)*DF%x*pp*a>Tc=J$Ze?Xnhm-B!%K+yS=!0YuVu3z7&ep;cl>x$4{NP_p$7_4PumegR(;&LD^;Y_q<P`r&dkv9msxAO>=~<<WjiT(9OzLQ%7;Y?2U2|M7w6>c-_dG30Vh@ui`OPlFMUPE3pV66KZyI6Gm8#iUB&Wl~+GZ4%0a@r)uu8JmZO&OaHc2)>wRy|Z%6j4HoDarHmol4`(`#m#`A+^|)6&d0_xD;waTH1gox95ut$EazWQRo_;FrV${Y1wp+=19`u^LOaGFg>`2ypcpypc$MDHc22LY?Bgm;yO~`hwGg<PafnCd$uAdp{$0)R?oc=Cp>FI$O-DpB_AC)GJa>48iFGI;X3)ucVmM2Dgr+c+lFaiDLW?IWN6x5JjMWpt$A198ta5RpO22fM=%E0`Nh>5KcHka3amycT2FF<<cTu747RF{&UH%&&b8Q@M_c|3-zra6x`zf=Bxvc$=EkvtSW2%am2$iH;vd(<i?j)6Ojrxnq_~(;yQHX(OJjj$TsTXr313WIU*&1yooIB}`H_})nAVE^U=9w!Uh;Y@h$Z}G7t>$Q2P>+cT98i}WaULZ#CH*I<%>_PeZvu2X?^0%EuZG9-$tE=k>+q4;_|aRuegu}a*{R5mvJ$-@LcZ0JuLuJLMbFLJ2vgl>rX#=hk^as-LfiYCW0X=@amHJFQL)nc#r`|=cN(m+*(e`TbP~8agF_buUZyjPzMT+Bi=XSE+LyAv5xkFnBXlYBW3gKmB+b0A#KXC(Qb(u+E)be(7B2Hml@Om&^y9_VR-0w-9;`g<CE;^Te<r3<^$xec0d*<NE?%ApJO40!S|o&OeT57U;$uE~e8$s{C8jz?FU$XpAAMN6SG)`_=G4U_aa<~7ieJP2{-skM0AiR!<2ZoFxM}Gmulw*aZR)ogon903LLWDE>cQJ#76E_#mcX?JtOU7Fz92r1<xWLuwo)iK#f2QSK3AVM4N<l-zeUhf5DTa&xGCU2U&#c$E4MGrN*j7goh1uR7tpl~nXd+BSQ<ZVs7uf@5)v95k9~mt`vC9JwUCqXY@Y9iJ(^;_;*HjTk&PY)C>Yco=HpcG26Ol^%QYdCAW1e*T)QD<v+j(>x?g3x%Shb1@@=<k%wFV)ZS-{Egy<qCz`oc!JJkzb*yYW$zyEPw?>zz_aB9s1JX;sqXp>Ge-q?QqN0$iY6;i2PvY2gvZ<J@32iIf2DW|c5(224QRZz2#)((Wii|K3sMqT;r@^<7k+s&T@P?}&L6D#R{5Y3BLA`t*mjFkX}BL&+(c_31kGNW%g<Yt!EhZD5?V{+>_Oz$_H0jY-SA%yshM#-#$OVV4EY_3fV2mR}SoU(DV62mt!_@eu;1N3C1&Iv1QSJ~RAZGdo03nm@keND;#yD!N$2<`l&xv3&~(aLC6#`MBKppww*nDb3YQ3%9|TI-4W@uC(Vi|VlSkkR2r!<~!YZ5vsqSH(aFi6Z%~WAbdPmk;Y%ZPb_!GN%F1S6hDOZ>!*C<z`vj29daSvMDs=*t}?*6B)$RI*EnvXb%7W;gfD64Irh`tYoQH9omwUfgQ|pv?6{t{R9eZuM|YGC!uKgW;RNcuoAM5pHj63^y(87E&#b_QLUKiJTT)>orFnlmHS3J60;BPw1s&o-ct}sp#0}e04F42ZyX`K6+xj9y2^^nXFVUh07E5&bz4MQQ-JdY57qt0{;V3-8N^OrsJSb=26Q7hBP2HI2Q8um&88($3QGxlx;e|NETJ0COwI8OPj2Q;nem3_Uaj1jNga!IF#qYMlHxtAat0d*%--$vguBp{JEE2=KUvrbyW*dggc;#EcTl)$t#jZDlqJ^QIn3z)UB8G>u!1xr605QoN1`Ugp;oa(`{Z|0(}6lWe*>CBV51!r&ui^*5$KkP7aTi|qjODu&M$%97wL&AGUL@I%d<CSt|KYkmDntZ)0~fwtqJv>qM>6*v#*}Ks)%p`Zw40UtzQDOc{{3iOYh^kg@Hl%79v^^=^6X`WAi)RXzoKR2|deokUWq?r(uiqogJlW?w<vc5J#TNU(8g3QZ9$FsKEDL;hW_NthNVQo4lAtU32)a=~7)RV)?&_hU$Vh#?e9*E>SZsc5ZRtc{<_9pS*VTqrr<PQ%sRF7HQ7Gd2F6+sg&g@>sZ>QPH1LT;oODqH)JV=IVef?4B}}kdVw|&h%L7&TDaT@mu?Tz)@2BT3OQ_;aE8S5dz_#oYCz8P&(zYDNA&0OB)LnTDa2Ea7VH~m!S!X!7SmKCyhbxbGl$(kE-wYo&!*2X)1pJMy6r7iCw>@$+&CTh2C+Sm&_?hph`g(sMAly;)b6C-Z0DSj6Y5_Ql=Ri5bJF2()GL3r)lg+#Fo0&oP(1g?E9d@j^q}>&wxT5Qx2+CrEEwj;(BNQv4<Z0S=Kl$>OJwLE`y>;9MPNz=*D2Nu2pjg$r02=uAt&-7ZeiVbD;|g|5np-S<-VP$b@MaJH>F+2hMhbtkB}?{lK!OlwfJB6^*~eps7Y`w(!N1?E9450T~!Av(hMS^d93z`7;<<Lq>GGQ{v}WO=tdqP6v#t}O=cy>Z(|E|3Qt>CO_!T!5S7Rncm0YwM557r<IM!D9GLqt*6;d8z74%iyx~O=s4Cvb8!qV;P_Z>f7%^vGH*uhp^eK}90I@V?iZwMuU4%|aYez29BZLm1QO@k;{;(}_-w!R1VouN|_)^Y?IF!F2?ZL!6R#l@XZYq@U@#1Eu-JRX;>ms5F@|fH15R)gJ*#o7@I-XL4f;MFHqw2RhXoDZ^L;LuXiujIqE7ynhWbu+Q01j8k=hGUtCo3tgSi@Qo!BD}%BTt^r+qlCU@uQa7C?(+&e`ZJ!yQ1WPovI8esyVq=g#G6csyTN<x;jBj6r_d4m8;gtuhdUhtVFKeF3ufF^u*qDSr(wzyz_h~zz=`e=qLuR00YS|D3#wr0zu<2!<fEWs8}oJL|+X@#}BB<g|U;e?d35UL+1|bZL|38yUP2NJ(}t!bUiYY8VYG#X1<3HZ4E@#Q}=Vw(i#o%VZk*jSc6L?#AZLq)fy`a6P3Pfm=^14ex)5jEDNt&n1JBG9jdDhyh7%haQU5FApZIU;hC1+GB7J47uiI~uAMZt2q2(BTNuA8q%vzP7cT>NW$khRK{MlJppo`PzZfeVexJe)pT4a<G(6=^2e-OW$MQk-A$c)sik%t|d32GyY~4wNGC&O0c%*5H7F@MZv0mTsrw$B~0lu83x(#a9>QJ;_4FCLEPHFL7)SSPI_~N{Htt^yy16nHCZVNHi;iqIBmy^sofGskr#?ahZjC8xfx~v3Vj1004BpJF|v}ZC#S}2({i8c`Z*ajN9wDb-!dMeVVA)4u4(bjH)7gDb$Yq^K2G`XTV78>Lb#n_*rQEtJ9_HDajF=nqT9aaSvN`-J4{_`OnZ9A>CK$0tx{nmbqm?5}yayoM8fezhLB^|i-fW+#r<nkMV#Qny0TnQ#jcZbZh&G7Gmq@%^YIU4A6<A^-<0OOoQeWnu%7D$>Q1D>J1BCO3-yVx)YF7doOv;D#R7?B51Agx5v9+eLkGnNnwBt@L+5skoMJx#ClAeZCc`~t_X=zWTf!r;8#p9y3mC7qrH%viQ)KM)%P(WLl_4Y4E3*9&dVA=Guv4T0(!h{EEOEQUo3m=<h5OipRLBgY;ms!`oTg;639e=VJHulZtFW}^{8le-C@(u7+VfI9-U4mQY8dSmu0ZMR=dzo24hS~OulZ8hqL6$<-N8ssLHZ@ZVW5CU46QwdO-UUX&peQ!XBPUl??ZTP12j!?)|&&d9x2f5n2fPIO}Sx!KpUeD-4GKqA$(i05qF0tKZ`Di0W?Ih$$>21l17a<9XaA?djvvy|W2>$>`R74d_VB_@GjG`%|FzpGA%Raooz&K_Cyo}5R?I$!0Hf_G`7hJoO!Z?ZbYMw|#p$$X~y-cJ>eS@QF0C5TMA?edU370-ypdK{4j-BFPNsw(I_``7i4<@m=u0JqPjbQL(g@}!$KE@4!^qK-P+o8V;S_l1fe17(PW!6jUfwageiwNcyU%PBpaaL?|*I=hDgWV*GbwSH5V&@g)iQH<7iA)$pJ0cn)6s<1~U*n)DYv2P%1lMfzz#ap=%7FVqTZM>xMtSx~K~;XQE9H%)qIJJjqsf9I=Nn5k);Cn>BXc5Ch-!j+nw527|E_WbIY3cSk;+oPn~jX$P@=@l1A@xEh($sz1hdepl5B)#f(w}N?MWHExZDe;LW(k{kcenq%7ZN0L@8pm`xjMC?2G_@rWn;Oi$(U`X}%_=PLhh$J`_5vEUP%NwVa#06o+3P%qflg8AH-UUS7r*PEnh9OeTCK;yJ!imDq>{8@Fpw<`ddW?=&UlV!euEPa{x{#1PQt5EK+{PIvqxzr}8!yF;BmakHL!QSXq!Wqx4;I=Xv=OGrO%waPO3azvUwlF|UOx?(OZe2KUi@W0ze*8>Zak|%z;RT+3ANY|UdBWIQ_9+DPF1e~>ygLy%9g%{V<hXnL9M#DIJbR((Hd`Z}jPpMOFDkdyP2l<SVoAVb8zZ`BaeWi{Vw@mo4%@HvhQ4ppJi)ewHdS4Z^s|I)J46<0RNp3^st5?Iw5G{T8x6Pc+^$AU6Lqc?zFuhtSAS(IY=>1uh?}>r)lSb%x85O~zl|&?IcxjnIQjhP^!O{H>8Kbr|nSvI<Ml95Y;==>MVtf6__o4^LtC+_KmSDNASsn0R0}IRfHi<{JkYi!a{V^7mr;?YgbIieq#}WKj@3o$nbiMiBcyqVq*=`a{6UJu}TQ!`igiYy}4U>8scBk5!+gJX{G4^p!njf|`FJ38>W<t`eX3}5y5E&D_-lh(N6ks2Ig$;-xxMZ8JT%vygQ<te=G#%`0_TJGq&Bxn_Y$aZX4ynlv{&#gfQp2y31!R(IJVH{&nDf$XkJHZUn4xkg;Z{g_td}4-S5IU>YXB0fgcAR1_Wc`zYP!5k9`&3is95#gI#z1j0IzV;W1aK)P}Jk1xQ{VQ^nVk7<YmVR5aFWCRA#z?jYC`$DJ6PwA{#NXsQnS{c3)Cxf!Yr7i|q|tCArkKV;tfaLpJ6KL`~PgHa`miMv3dBwNF+xftPo)K0PyC5p*G=SA!~9%u5;Y-e0eC8+gl#`!ChXX94j;Z28?zFmP&QRE89oKDxd@kQiiL@Sr6i#dN18_fDUGci{rg>4pJFM4;)PJQ;ZX%P<)-4|yVC95g#V4k{AeR>B0q5pyGmj2Vm+{P~@~g#pDZK3a`bdh8VBY)hRu?oo5g%mMWjdk`8j&l>J^VIfID3aGBh{YQ{)uB>}Yg+V6N_Oo13k%%p8$dA1Wm6RS$+^NiX-hdMY30?429Parufe5<7K8zn0E5XIkhggi$Jt$PHz|8vGcf`v4HjJ@O0`s2mFy8j<+L2~Gyjg7<FcMfH7xa!^4alSFkC5WTiJ?Qv^ELQTwf(MotKVWIyCvz(0^^`aPPd4HxtXgVPz?1QkN;m+hE3zf-K7%QF0Og%dA^EhrWl$NFFvs+EbV*w!a_SE4|tyl@D^?z1<}$%Yn#4oA1K99qafylxJJ`(;*M?RQ*oPBp%6+bkIwYvx9y38z82=v(D`sf6xzCGj1IqfKq$0F!(+b!CN2uoL-ffL-THagK{zwy7*<dQ`KKpUQk?R72=9gRo#u;FxG`<Ixa(^@ryL7eqCDuYiTE!JT+@OLi-CeB-;y&C8wLskr(dqFh`Vm0IbR1$`DYj>Cb%QW_mQc98h}7?oO~-2$I+WlINDt5bMovMP}Q?+Z&~wx<7-K13YZL}WQu!Si$(S_PkMeaC}Ba#vn1~SXhn<{-O(<i_)Uqr;mpl=1Mo)uMLFQgalHv$hqRnUX%-*~SMnBw%vSL<?LwtT<=?f2)lCH;O+{|A5$*X4STdd*A$G7Ms8t;b|H1Www;Z^YJTFW1umO0tQL>~Y6rK4-EXgYBQ({}@P<t}y@e27znmR+@5HwLn&=FI&X4j=ND$wNh4iu4S3Kz#ybL8c_5>~RYjP3me?AI%Z4G#pYfbh9IfEz>vG_+v({7KG0=^TX^?XFucI7X$P7-9(v+SyrP%!@7XB`ow^S39eyqOyWaMztaM6I9|ZqXvbQh$&l}q>W9y1q~f>&|NJD$g&U<$0czPC!iW+rW$A%m#+%d{n+f3s~)8)en<Qp>_<k>pyriajTB@Nkh=d%#nn+JUWsj0-pB+Za5yr58We+~AeljC=TXYkEVXT*TZO^xWNw;Q4oGCHGeYZ_M=3owc9pELvr-z^Z?Z-qjdOul$;C>TQLn409*)`3)ib*`a{tXCo>P=OgKPdii;p#p9qm-@3WJpMaed*pv4@-<(uh|5b+i>cmQ>>LTWk!0+Z+p6)@;4*%1+%3cl|cWY*<(w2W?hzdHfkfsR+P9(S8S47%w#)LLf@y0gTf`dAtb$8z)!!Bu%ve%HYG__e4+dn-BsYs@=1)mv0uEq~l4gIjyg`Hl{XdqeSSY4+heTP+k{|pqh59es_|PEb}+ZUgSS-QmUCZl<IT2+M;G3T*~07mB=eWz}Dt13WjfpdDjo-AEx(*LCM6SKzxw<SKvHjl_zW9MNHkHrEh3e`h?oHJyZo?U_tZYFLmeTtHyEOjUtr{sSN0M?9UI)J2#IY4G=jh0H3GkYS__DK$-D>o*b||GEy3Vin)hCk}Jv4q<6al@&cRMxs~GR$@yk5Ik-u1(0T1f=)oFWW8_X)VJTSo21y?nHcKiPp&eC-(BB&{{MmOW7V_`KOaSs0uKE76H`iuS7Xb1VsoE=>j0&3X;$I-?OM~DevDXh@9(-6}h(D#wcWpS>7vl`gA#E6s)7Wp1>(S6Y9I@Cs(ZqVMmlRa0ulw6?h?!4u-52uQ6tVtVJ{9iY^Dh5Smx;aPVmJ;qrw5``)uV&)7^uwZ0Qp?b<7WQ&Cc$eK+u~9REiH;X(-J1Ky3g>%7jxlx#3sf@1Z0D0IKTl(@^BhFKv4d{AY&=|kS5*A<GkA`R_~ywU)+0LMU*j91p7bg7q>CWt6UL@{)Q^%U&$-dBj`vCB@~A2hJnKCHPi+KVCLG^9c$8me4A3hN6Z@i2mB+#cyHd=28bET+Al8spdFCcJ&l$R(cP?G$%|dW8QPasuzY`C&O`kX3y)}i4=V*}KlKll>Y3HHAfg(;z;$ge2e6Y8q3&5k20K{~kL20(&hJkpLw*qkISa%`X`Vc>lac-ySc2LV;5Z({KQ9p+bs$F*EeZ1GDj*&N0oC?1hz;=p&sdnhkVg1;=#UQ(=D=9JO|V@oO=s;b^3u_87y}D8O(*Cf$gNCdcs>~0uuUH9sL%xlMOESMxD<6A<Ei>sHICDDK|<ULGVo=Cmz&t{k?3GOhcJDaYoe08=b|FxQvcOV$J4b7V(S7&=c!T{j}*DRDz{*JO=E133y;f$s(b7>pz)L!5<4A0a{#?jWyL3Ce0~B%)Qs|Qp##9r>|AB`x)>=?#HopF1_m!q2_@9=<Wrje<HbpE;LAA?l_ac$(Z)*)F>@U?z-VHKF2~>MQi~eviNVX?J~fD$O&<x;<UDOJln)n#3afTs2aIJy_izwU-?n!lxaO}Wlnm;t>D0=KGxgWmVD~p<H)%Ng<uQET4Dre<glDqNknWhK-7fHBLX*ID0tPKysfPO{p)+244aOkRz-09KO9E>4TxgM#D~$JN72Jq~N1_a3MaX9gy)Z1YMNJsZVSu;@)y7RioC)0|ooq{aKD*0><0#dITdhO#QHD<O985?41|b^_9;w!1D(8olt9vLCPC<3iH4;8~oDIB)=8Y{RK|jMyR{hmmf}k|O8Kh(L26R;|7M#@jnav<1&x212;=F(;a6HrIl057}(3nL*6hhYt1pG$AV60@VOea<>+%*}as51wF8(Q7zj*9nC0$;{MSK8Wlpr=p=Zo2c;<9KyX58M`dob{FUkf-P~Sl@&#;q@!>?>GmnF(68=mXRKVx+9S*>ORo*df?&)s$KX-b>3ICb@wsUCKO#(yNbWBg$`nwKK@oLj|BVk*tTi$@DbwoxwQ3lyqA<Vt3a;pLnJ7_b*KEkPM`GeMi-T2&Q`LN>Y{8PICS-4ioY<QL;D``cn0a!1Nvm>Y-0zfMzue=(otwfoDaIaVd2o>=k7rw$?!M*6{s!mcV3Hb-t^h@5?sU1ow>Y^hBd;i8>AjIH%)o0%Sy>_LVvJ%VyM+YMRnoQ&BB=n`k|2jXMyx-0h*lV8;2^_dd~X8Zouac|E!wCJT3J45jgRKnLyFaOi@;-fE#?BbXmG~pT~Q3g4i4Bo*_s%u9qmf2Ka@D%Bsjpn1WaWsK6$LOPcs(TRvMxMEv79&m#bRg4wzs6F0oc-7W4&_#hTDa2ql`LpP~*>CRxCd-Y5oXCO65+DM?X<G)nTvPt;|!hCmo#%aoyuxB_zmWHsfs)&4L&dIT<y1Y)S4h+K%1j&bctB~ktt(UJGToTo?B~I(<6z+1A-L!a79@$%fSR#X2R>VT|+4ybU)QQ(dzMH2+Jd{SfLzJ#4P7m~D&3zSg3Ho^&D5Y|S?SI^Fvgi*JX!<XtD*zN1NfC<wT1^>ONyZH~AZ{wV9A7{x68{bD^Wtd#H#*1&j}BV_&kUlE=(hlIg<nIJs!(XksbQ}s1Rd{L`q3e_&#5PjeqfpTP$~I=bIct+RvsSs+>$BBV##Fe<?{L5fdNW;^NneQ*mPJp7RjL&u`>-tycicArBtX0NbMw;E@g@&=Sm3^FG(liP90Hx#VEx9T(Gq${3p%*2mvouwm|B-(<OQ>7~_*D&SNBmRSuDi4@G{JFJb*NEv0=p&l$p%DMIj{u$OvXp_->`PHb*k*OB!kHlEMev8m4FG>z5Dp5f`s_1Z`BPVK8&>olfI&^M-?<9=K-YS$BM3>`ys!N;ywBOYfaz_A&Cb`z88e)F0hk;*`TR}i*RyIYgV&*xaIS!+wY?7ccS*af4s{4J3clLmxeELzgv6wuhY&u~8~SjK_+4#+}t*B6!{a%$R*h{~_2>JKqJ1HnRiz6$Kx<5Rl2KSmXo2uU|hK%P(cU1MF{xcb9VxIKu;;u%qJMb(LT3(n}gO+QS<VOjXBIhhPt3K$meYZXKbYvW11a@vJn@Pg{l^V*KNzpfcX(Kwy<Ropu?tqL1~J<}FX;JrqK3+V~_Arbg~gM_em91c|en<aH~c9Wy43)Mfe{X-$qX*w`i|2tt@#7~%qQsde=mwO$Panx9Krirdw_$@TlS5+hF3n8(JAr_Tle>iyrEa+wIC!f+sk>C%1W96$Uagbm*TTYiwGH)!jEEq06Ns)QJ<Z|9U2II70?UbjmCF&u&qA^rlB#Dv7iL2*aXsL<hJK!dtJ_*o!COJ#wUFdN-%2`#`2lsw5WCOIEQQ4lIH*2dNcoIOhc!zeIBouX>XFtKzqHJi|aF1$=s^*F)N&gKQ*DR(Dk)`I4hEnW*rCr9+-@gnIjM+Nz{Ds)#1fhTWb#F+mF4-Ra#P(aPxuOGs`LQa2y0!XKa9h|0DH@vGZ7eP31QU`h*ESMA&?2d%Dw~a04~X1Xmf)u5rh8)BR(wS9?rWWwfb)^Bzx08xKxiumn{h8x3_lSFuj;Lm1rLg%y`FaPil>?Ma#0V5!=NWt_$39s>eYj2s9eG)lZq7hO_iRCa@55xXTcP*=o|>uL1ozCR#CV@iio-2;=@M8koXhEqBg}{u~5#e69O+wRat>LMY{pd<?u&zDeu};<#HSRhp{Bx$aw<}D2I%UFNchm+c>9^RlE*l;UZomP?yOmu`1%%f4;;)rWB=)>_#XyI1tZf@E6)ah5IW5l`mU(aW}j$@IVJ-2#T+9VZP!%NqiSnjLs=5L4@xIK~OEw%KTappTROB`L?xH;N8T~w=T5kjVB^E#Ko@TD;*=P2nXM#nUV0|yA4WNb?Tv_Vl!f_7z?)YE$V45nNEdj#j0~Jc}Coam}|r4AZd{SelyIv1;W(f8Qub5s(V#l#$RFa=fFqd2BWqt+K(Fwq3+**h1)D!T*tY63BM$TCvD<XA4jq}tL4-&p>mVU{s=&2h;UYuxrY)Qg(#!ZY6FiKI7v;`2qG;iG`b8F6u10MxNis4j<g@OBpX3^anJB6s1SznazrSMgGubQh*Kj2;xx2EWBrhokZe4TJSm648zcaEeOl|v^b>xKSWXU7xB%xs;S9?J07ppA(P|)1N)&#nvoL3fb-nal=F6HS00I|(xGwBqo!Imq)tRTeiiQwjiVa*4rv5O47B+pM4xT#1+%@Nf7i17GxNbI?;$6T}_3?V$Qt(t3CT~*<%{hRq6U@eit?aU9XmlYpt*=Sey;WL>*C|(Kwz3pxe;(7;e8gtTPI$KQ(PYVD`kDBFkv%gbBQUf8X8;BmaQ(FTa3Z4a5gjwC3DLecvv4B=AJJ-=DoiT9|7hMi?F(5UD$waQ6hv7ClgO}D-HNBSkAZxn0}AgcN)1>GO>Ns0hIuF%$qmtf^I<2Jf+F2-_5TWlt|W7Pl#g3ZS@s&k-3iX(3kpAe0omD3ME<GCDHgShR0)uK$x^vlJ^$FGD~ier^ESiH#*w_{OvKp+6ODOciNSMQJpsC6HrB#}u18kyxp>#ppD>Fx8i$x$FEIsHpvjDW#C{LO_nA(yKB^vo%Uo&@%+R_3-8T*}&4QRGx>isHK!tm9!L9V@+(xQ)XttPJqO!fvWG?v{z&%@4!qnX(GRuWvXwCm(Mf;3}9|Mi$3$Uq|%{;UCn}J!v6Rn3RzYH=o$3%Lp;ZSQ(ikwG8k^^oSpccNIM%6#nLlU%$)TS`jnl}e`!_U0pPcssqE!~5n=Pi4Kvwb^k_HHM%TP7!ADIb5alBsf1>P`I|X5uuPKqV9jhvzY?^oJXvoLK?t8TKaYGg6We{1!h*q&Zc#H++cIC=md{kH%=VP-Ma(!^WC=6#hYFZLoW&e_{JPqPdChtkC6%0Otxq;?SVgeO$LA+PxJH6?h!3UTL$odrHd75sV+Qah~Ku#GrAD<f8*r$U@NMiBPRzaqgW?4Iging0Vk`W_$9X$hnD+3kgnIG^43C1<nssXttI#s22mqijqHmJZ<R3`j=!ehDbx?x)$lXMMY6<nyPnEZ5YZ*(LQU>(bWLI>7uTDNZ^3ndZk}KfR-7|k;H89q0Jx`k8e1=fwEV_sbbpqyn|$17JW^TgJ*dkVzH|vz;LioUKg&!=AWs-nOqMfYa`y!Ar>fhIPFL&s`iD*9mD8SQQ=O^Y6s-zvVz$Q(Di0%1X`|M8uQ9(WXz8IZV;^vn%Ep6B>JM7nl!ykLfFXCW?6dhk*mpg&z(UDo-sQTpih`|#Y3ytc_G;RU4p0GO;gJ3Fg^g3^oiR$P^noa*a^;MQD$xj-8y(<)2Vv3K#(w^zEU8)Yl7-%2gSaM6RsD<z;*g(h3EP3Xcrf6e~V9Wu1ppJo7m;?uSPaq{A3O1QSs9v>-^2H*Gx&Y#~@SdT7R0#9_(|#_Q>pn&SlEF!jVLG9IZy%cb&n5S;`IO${!vvg@5MAZVFy(wZW{z1*>`_uiwx2IU80-9gVP7ZP%jy*@JHc2uQ>m7dQG5)s2?^8@dj=gcC85J_M*3zw}g{Y?h5)yV4UOnYFTR8T{irV~60zXl0g1SdnYrR+RDU%HZ#nT!;j7zmo^-OZs)ur%^^)WuqZ#6uem`v7pPowmFcqIuN59hkSTqv?W;CJaDPWGxuIYQyJhA{<#9;NodFn0)z%Kgp<@b8@zi1<}4^ZJRIe5Lp`=MJikn>o}yFA(V_H^fzIQf)GCMc3YIE0|7S^>SmC^6FPCMtCP~sQV6*}KeJO&V2lKi`eq)5OHmPM~L7)MMpO9xpk>mfU@4?03hdmFa0l2)GzR-Q---zkxW{<!bS0;+K-hK%|<(9?ngkAdc7S4egKzV_26WNjWhtJ*(VacS0`2RAW)a|>9&(l<JI3zdSEIc#EQP7fYv5#S%8$$EYx+X4A+5s20^t3m13)-{>ksvF1FNqS|ec?P(Lj;y>_s^0ZWV%JQPR9=y&C1%Qx)i;N^_A=mOp+3qbzL_v59Zn_<Txxyw1ZnI!A_t=Ul<yRi5b7;2Kq{f0z%UtP{b_vN$SKn#WsP<ovX2(-(9l7I=bMRfV}@`hbYl$0gGOki3WhN*kb>+6roL&ZGs+nfj}pObT)0xhE>n>j;0p|TMI7RpSN8kYj{DmBKR5Tw{%$kC*3EohnEeJxH_1!;#}mksb-%6G$LY<%|GoTW2yw6^f@un@DxFWXp-M`J#_Y!8wp)DX*B~T*V2YI&4s~H>R|u0iXym@4lP8Xv??w(LwBs?^zmhuXBhgJzBxF8)r0sSUB<eq4e(XQz~(JXa3pzTA5Woug9$dSELFc>iHbunm<&~Xf~Dq2m^B0L?#^!N&01wtE3LxRqb-<7w0?1GPEz~!jEPVPYtlucE9GoM_j7p;InZN7Hof5}0{Gmkp=Sl~@hZQdhRyr}>Z@%1dwEN@tlc49MvOpAisUu?%l7TTT(quh&Cyg!_9aEo{;GmBhw(FHjz*P+G-o{VnAU{oK)V9O-m$-s@uHguZSf{CI5nCYXbc^whPSL6-!1BvRb@3Zk%<OWl#bD^E28UZTC5*I(r<ROWfGoBJ!}PCm)Izn_FsxbvHaefYofsu6yV0WDmA{rVnM10pZ*)sNAWE|j4(M7GDlFb{z+2CQD`}We>u9Dq;Sg{`@-hmOdmqU$2Ul7Q_=e(ic|X>)lzibc5>PICW>dwNI(d_jTC3vZMaVS+p0efM&5-`x*4m8P}^z3;n)fw^^IZ)fnu8BW|rc_&Ac-yz%8HbaS*W2^fHyXUX&vM8{cK76Pz~M+om?DDLYjcXu3UXJc_##4(sD&TY0D>>-KQKD>inu>h!J_2ixA%rm#x?ET3b~;-1vI9J5q`YBi;@p9g0abw&g7BClzP`CPp*rC>8Xu4agP=e9gzbh+&6t~^7O72AO`yywG5kZ>0EFj*ylhbDNCgDx}?!c*FA3HR9u=YHB(@#t4@+2@vrC);Uq9@=S=`csUi6uog=LvrHvf=Uz_kK(>RN&_6sO)o#p!Pd*YkdwK&BEBk>*rxqT>>y@afxjzrS){O<<_vgk>w@Bii>M(zc(e}&u}luEgU^|Vm$j($>oSR)IB4-oA_@8w4(eQC?~t=ZS6rlnswlI$TAa!s?&?l^+_HEE8>>;T_@X7l4V6&75cN^o>}I`-oP#<J*mNdBG(=uQpl1`8?^w&yVaSS(@9@{j5*F~|w4Kv-9u)3?EcNf0xbus~)Q_xT;xrl+8jU9OjnDuk2Jrs<0795y`(}|rJ{CG~P}qMfHiqLS!#pItp@^vbrJqk|O-WrFqfysR0SN^|pk#wGQQ;_VN8WwXycL1De};ULhK~0Qx1jZ#1XwY~3R(Y#OQ?I)xsR?LqWyy8vGiD2QCv(czSjeaz_?~r;@)Uc2z+K$snKIj7a7_~1PBC!QTnxs|IF2Zy59wzv0gYi99wnl(Pobk5L~>W`k~(Py@d>Nx7;k-a2-DzWVGM8fd2|>*^(>&JjqkVdA537m|7D2?|ga9A1zeTbZPHLOBA%N`COaxj6_cC(mJUnIz8^qWj`R(#vbAt2~qf|2^LL$(~RJ6Pbe36;1|t3r>BFUFAak;6Mc79-nq0#8wGz*U|I^<yticCH!&KnF9(PZAnPOreXg@M-c(Eb`@$#@6A&YqNB0n<i4(<dN3*q4Y9G`SO=uJ-BiP!(*suAzB;;B55q2*4Oa7ath0?^W7H}+;bO*bHneZXps@NMhgRsUb#K6TAI0`x&QKN@E^E@PEp#h+SNIwf1RZ10Yjbf9Cp#qAP2pWmvb*Pp*(4jyp<+cY?wGYn2a~6=;R1)j;kwTo-A)c=;NM_x2OK6|SeoAUdL%8DC4M(J;dWAymN5rv{0JC8T*j@M28t8|GrupPu;bqsQ{5G&hy3YMzF6e=KO*honj=staT=zOsWT&ehhg|(#ug$f<1H{Mv1UO9!q-wq=rI=xU34GW`5(dwN(geOLiNo!Ed~6<W-Z>6azxjBII;<7mr{kf2&>yW-5lgkziUm#S(4`(k@D5w)Ls7)b$M;^B(xr0t-Y`zhO*xcPj=QXokN~vRP)Xzk*pz5~)r@i3<k`r8b|vhr@(I?FNQA$2n+17=Kip>iFaS<Vn*<A*&#SxuCz#GZW+cO;Je$riBWXYYwh7Cfrn{$yEE{5G1%#itzb|fmO2`e*GEM<x>Mng?=;Y4t$FFxvdTGdEn0#w{>0R-UN+X#F1$d~_)Kh5(e?z#~Jt~^t%(?#pI&7jCkc|2P8k#<^f0gE<!?{Vp)Qo3cy_v2eFF_*d^rFBj{tuL2pp37ATn`pne8G+tlI>qGT9i(OU6x8hfIyaxM^MzCUX$ErFSwqo%l|3{rw42Tr7;WGwqM3jn8^qwT5RQdZY7jgqGroP=~rj1-Pt(C(f8shf+I@>i_$H%Qj~5CPRGrwV3`=|iWj<g_#fgzp_8jGU57Udd^z0bdK`Fyw8}CEG%1{^Kao&wi^0pNKCS5qBJ$yv03+K=V<blDD7#@}uXz?B=HDX9CG`URqky5cN?P-6ycWP%M%1wWP)`-kWLdI2LWLuEGH=_35S)7v4Ej8>)3k)wL%t8E_^sxo&CjdMg?1grxO=Z>j@9sdCT8)!v17$O0em9`b!Lubx}_ZQHY8;%tQ)c`kQ5Y_U<I2b&>!7+N>*S7MUJzqD^@s9;DHPdW8|QZgrl|_X^HYMSA&Y>%5r@?0~{CD;3gv;;QLASz{G00PaCF5v>4e9UuSkikY=VsSxe&>!+<Tf<;Lx(%DKtT>_ZLBWTQ7hzdh|Sed&m8OCloQ9$(J0*!F}1(H8=<fH4%T2W5@clc)*RL69F?&ZavxI*(A|?}3o@5R=A2x`uX)=V6F2t>d^mt#O=?iX%5>T9MB=K`oUmzen~$NaZD&X#_^ofgibz`nguQNN)Nvj5z-m$SBPa1JkT&pvYkl5A6cKRc@1oJfc;{g7f<J$b%M`%(6<3|4tHAx0sbae0({h-ifcV|4K|yj*Vz2>QiXs9@vtj@?xK8K<lYKC9B+AhO&72DhF_dawPPEs9E8+Uu&i#05m8nnzk#fawg?=`J*;wv1-cw|CUHSxK1}9=Fy%Mk6J=>Pz&wI;>y%N!$uR$OM!MU+~bHS^}fTZp&z;;GI4-w!bX_kXLygOG)GFTW0Kk^lbg}aZUmaXN$^_`rW$-6M>Fl&UA$E&o@%hxKWV1@uI!nbT3cx)rx-6EQ@08uzc)HAm9A(3i)*~ghWko6V)|=~+Uou3#hd=K9#C&Pmw_PXm-|3fsOK8!%WcO8?OxAmY2-^Q-s~%Lgpd{@qcDOih=yVm3-S-ju-2hzVWJccabgDZ(Q78`c)?|dv}faC@#jN;I%l_67WYoA=dz`Q+Xe5WG2V6!Dise^&9u68Gm@dZxdNs#IpfN9;bD+*_L6IFi=N(*oc7Mc@rF~xF)9eNKFKSjnT}toG1fg?E3jpZUm2u^w1Q9f*&y9yFI$EzTd(EwhGq_ek&o&0(`YH>P6ZzL?rsZeJTeQ}UTwzNc}*8>ap@*JDwMCf1T)hOCON$&X*Exu2uiciC@^M6<7azr#HR)nQ6eDpT#$h5@wz=2$B@R`Z8!7lH2LPdun9Ih0zi>}=7DCI`}SX|>1Jc!0dftMpDG{{a#%k2)XjV^kQAkF7xG)F+`vzdJ<5M92r`EV^6o&LLh_LzqwG%}11Ey0((ThV0NL@NRFNMwicblX(^^hu4V6>+Ynm0+y&XInY!zqMSQOb@W<4B(Ki9&*PgOxv8p*vy6ce_7Z<?%Y7>F!qFiAHK(x7K(jXAbL=lBKpyVlic6Tp15Bp8=GDulJkN8Ryq1Djcu4q^1n<VRH_1s9?d(H5UtL^i|(<q}mlsPEiqOM!z`f{%7Y7+BK-mIB_1EO-C_$gG^s&X`3HDJ{GQY<RtgW1_PLH&5xdb(NBsUVLTarW!;ZL9=GvXLI;sKh3=Z0f0ElL^9_Brzz$|p7;3#0#x|Yt;5~grOa~O%G2~+kzm4*SQ({9L3`9Adk?X%7SE<sq9)Lyl=Dw7oo;Y^JdF$zHD<v=s{bY?Gq%a&0`xe~s_PZSGwMUZSu(r3BWn&~u35o^jl1Hxq28IlKpRcLNb1Ae1-DR{Q|&_#Bs{=4zYqv@XSso#u1E{Jq?v?MDB?wtKJL7D$-c3#tfdOuW~kQNIyuRn;zV&TfzshAyFE3T@$Lf*#f$r+sd!0+i@6;f)39%y5zjKSn@}M>a%;5D<MJ-evpy)$$x!Fqv9~L<d;IMz73`+996E0GwHPMM<XspuSRs6F4thjI5VhRg&;Qtq;8lQv`cE4vrVAH%cL(|rCPXjd>n3SrtqDsvv8h_VO$GdR!^=?S<aVQ}_Du}^i6%h#7d@pj(YbhS1DFprA8ag`iAv=&8)S^O#}K-rdM>QsV`?lw+KC5ckpYIttk2q|rNeBiE*XCXG}9=yF;P}XaWwS|>7n3E24iVFogTn*Xe1U^q&J+xsNZKrZ@0?Av)+K+%F@DRpI~q)-AVw1Rb7`A4GgbHH{F~Z*i+-onpL<f0M6DwhPE7DHu>`x>iI@^O`druBGt-5m95mw0}7HX6T~Q;f5m+>abtIrFrRH)S)0mjKCZ<&hyuBQKEC5`*f`;V8Sk6=^({U@zGx>I$U|s8A=34l^_LpWIlCnPax}ILG1t@F-gb;lH?{41ue+^mRevC4@|H!ZfCRhX&1n5!<ZQeI477H-vwqTuA@l9PLjCsE`GOsvRc!|)<_Er64o8{#%8O*Y&6~;EhH3SA*~P00s?`1qn*1a&=M?!iP?KCF3+Q&*(CM;(KQL>CYcL#aBOl^f&X<)2i`SX2ZPHqZSrX^s?#gl$rT>G6l0}9Vd9!hPvuUCk%&-UDb-^0%)U*mACQ&ExyZ3M$Z0mLs0PEM|TG6YZsDELNWPKXGQUVvx&2q#+mr}Q=jMXV3Eb3Q}D3LAR%!Cc>LX*<4U*8n~cP;hTQ{9MY^jL|Cqd66(Exsj5UB31qrq9{FQUeGxDZ=fJUPSIz{<oGrxVO??&aGC3Tq%rkj|Q5BN5yXA0tae4#7;HT%tbt3PzDs?Gju1efr{+@4>VgheuwOVq&`jzfRV3KXlYZI4XGD$u6NnMj40X3t;cm9j>PAD9GyETQ^v|uJ)GwFkpSy)G^ggC_o+Y9GC!n2xcYy1+-Pp;fNC`BY}UD5qtV(!O=?~|m)f?IFoir4g$4L>6W^6>nlwYBG`uvF?!BHEaeD?B6j}<ay3ML-FC3o>t14#2q@mC&5y9_O#tYr7&j<;ozTS?kRFgqAm1VUg%aqvqqw-vj?M{;_m|6m5g79dOamii~rxs|G-t(hi4_SwA7XCn0+yNIWa4h7s77wVbP(0c1sm>eUBxHZw8Ga?PAap4H!HwW&+h_he>9YU&S>3b}Pr9{h&(p2e7S3oSZ!Lg)7L|%im7-WU!Kq_*;yyI*pCu(&z-bgkloxT&3WzTgy85K0wkGMyi(Qd9%-BWZ4!K;|v>xG&y(CFKh{JdpdujhCx9`+clbc4=aw%XW4dU98I7y{y+{zd=ISOq-R_I@V)Aobq7!}{Y*7hN)o!VPPd1M(@&msh!U=_;HRG6oHY)ylkUOAJk|0NluRVMwDXKw&$+9F!-d2^<a3fZVgbmblO)6$}N>?c>x6w-GyY%oT!67a1%$M9iNh{F$DEh-jI5zzmM8BfkNe6-VyG|7+JwzYUAVc^A-VYBl-x_Bo+S__4hBsHP8+yA37YBa?xWZ8v~@`cB5=sUCj^oKztV+2Wxc;G$D7d?DreHjg+y`MgVSvXX#=CShd#1FyfZ<;K=#3U)@#~oBW@e;=aHV!;|{|cVFK%Z)9pyGDgTM|N1mpxc>9dfsV^>k*qQm}I=RPko?ps}Rwh~63yWb=9=twPHP>UJDX2Jq@;!wdJ`7V+{~DCN|`{la5Qdm{%#D?o6*#+*I?VO~W*Hh-}~YLn$hU$|igdAb{%*<`mNgJ7YNpRm6MWbs>h(z>8TqUtsaSlRfvk%lZc{x6_bT9|vhTUG4X)^=huab+TrwZJE|Z=qyC<SUk;l}Zd>;~G)?RjiS6=)e=5sY?~D3j0tED?rgT%lF&gryfCR6;R1)hcp`2eRm?Ol8=u^)6p5Nttb;|<kTk9gXBAwW`+IT(fp>*Lv^D1T$M^0jAtSLuZIudlUa|T*ynt%5tN%fV<<?IA*Hck??|cI7P|wey}Q+g<=z_TMhk*LcH0D3=2;w9X!8R@KvK9<jzoiFB#rgLl%c>odX#=RoaIiw(@IwM@~ARV>gB6Ys!?{gVzp%?pmozEUm#KA=~YP{TyA6#6)+;2DxnW2%>?q&Q!`2qqsqY7;c)rDf8zOQFe}&R{~>Fq0>sRvEARqHIz_43nUWV2S1J8@zZniDYYW!E6@iuIj?S=)o}e(%-ECHYwh81vR=Gltt~fLDTL49)3Go6o6dxTs@wWW=z4zE79`t`kh-4jkuO?Tz-lMn-t|g<J$Zk0z;FLo`@`zD(KBPY)s?Ra{e;Gai9g&mCgi?n@UzCFD2WYWRlnrt<A3BX?dBkYC>T+z|U#8-8tchWPLc%TzXS&J+H8~*AQdRQIrQyVhsF#W_jQ(h8vgRjh8`+$ZmSso)0||dQ>pga4Wl{P`GyU-2uN_Tow$5#-m_-=!nQwelPdoha)st*^Db9IRPeIKhW;T)jtYtBLc)z&p5(l&yL&ueRD3bji;IEV<zMq{Wk&%^qt5ZEZCg3WGo9q{?L2sCXE9tnblyw77ru8}SM=}r?aFV7q)mWF;*<$D~zr?a}R96zXn#oXbY3_F4Qwbu^-)ABrPocllhBGZpEb5j)ct#9n^eg2*XY#UF<^rAF1;AcJm(!#gfd+nuR&nVhSL+LPAh&rPR}*isT`el${jy=Ptr@)WdFn^kl;6JPZKyT<&HD4bkL9atbUv)h%RP)3(ik~Q(Z_A|7m*xc%RR4RP>#&4AzJ6v10H7r0pC)y_nMS?>0eQ$w-0$MQ|NOEqAkCoKG?xL0>s3aG$;C`<AsI`JR+M0&#H=hkq6}kIRpKG73nS%ni}TRG;eCna7IEBnK1y62O%?6wia4~>eq^SvL;R{_Xy5P+^R!#h<YDq;R%F=AfGP|cwkrY&GV7yB=AYAvBD<UIzzvzSR8GM7%G#X|K#j)f=K9Vv6vtB8)weT!Rz%)lt2+lYt8H{#>lQCN3zdmtj&vi+_HEnns~ls)_cv;g}Ljby+?M1k#q5+0b=T0`X&M#HuLwiJ`c85coG3u>w#(l%*Jt>prPcn9d79_``gw^UG7iEZ!s4B_Rf@Ay@a7G8(upngE}d3HP{}yK%rObp(4`clsk;hoy@4%jOaL$BKPM%cN8fzh23PnJUdGe=>BI{0*`nujHN3yZG+)P5W__J!#kuY)8d|3%S(s>1L-&bPn@y_lLnYz<r$2=&<E;$2_7cfya9g3`ASMnMua?Z>TZfOt>@}+Q6?j70FOy7AfVqQUDdaM7VvXgtx@RK@s69}W*^tF;@|Aj`wd%_s(qVVR7L@;Vm+zCd{QBUjtFDjTurWx(s2&Wo?SxuW8`4N8nAbBMzV?npGm;oIiKixOA7zr!>8I<u74x(-=TV;`8f2(gFV83=6=sM4BEfOxUn|F>O*GXLKc^2a6NnycwfLyNss0=2odK=MRI*;yGkE?U<isgmBxKO4F&MFqF4j;3pfeu($z)^6TNFFdEPE<6$ZrEe>C{Je;mMGbZ^IuLaBYMTQ?}m9g_UgRYu*;7-`QaDYM3lcU51wjMljb1;>=<LPUlNOyV%UGz{Hoq50_#DKa5Wc$PSR29|1?AV|%vz~HooziSjS#Mm_E{$@^`k%PFRS2++en2`5X=OZGi(Ay~M!ZtA1Unb}e1qS{<e{=QN5?F(M_6C_g83QhnOU&VH=>@Kd3)sQeL_yx9U$^^LBFOPZIvKQMRLe~rK-Pg@y`4LK+aMs|)=;XZCgNuOo5l)JTyiW+E*L{43m@gdHl9$^(Y5SBn{6iK;l6aU>w}^~(f%5actZ~w1BeFbd4UQb;$kwGA~%t1>*E9zCe$Ntc{U|q?(Mjuk`pp=H2h<_h`V6Qu-2Ah*ao}Fo8ts-aJL4&z3o(`rI5nH;D(6GkTct{`6Tj>8&sr;z~`MkN4X=`fRRCtL<NBkKMtXQFCo2Cef?q1unpjBUAnf=p2rrJHd5p?px3_La!JGr--0lX;cK{tb>N=j6(}k=xmJGxdMpV>+o^s0WIL+j`aR3^@!RzhM6WgZdHPS2)I|-E$v~CM{E)RgPNhihnNYThOtuQV&g86>y<y8<AZdwgm4i}S4-0f$wU^W7x;13NNMcg*8`Vt<<)@7*jd%A9IVFR0n^H{a4y3F;P1Y+fkv3JwL?C%X>0HT4u1WbAKhH^}g}*{HCCs(1_+tObXrN1V6;!N55wUXdKGHnoO}B#Z=nJ4*{iyb7zrli&h~xfzl7ZOt#1>-~{>>-7y!M6eBm<7zI$(a=GgwVa0}hUy{eXGA?DpdS2B#D0l6S?iE~V)*hrTbkYJjB1RJ9p7C>B%|SA%fimlN96^4EEALRLER0{MOq-Pz<WZ-x@Hj&6aZ1i|%iNYKc{S#ME)90jBJk!bt_1{HI6s6%6Kkrg8{C%2N{7^B?^vkphXd}uLF9+#Bx9qH&JAXv>v(;Mos85huEM8Kew4=QV2l?<7A?D#HHUuW|<C5i6JrsQ^j^5F1&&4)=vR_<icBmNRqwl)Zr_$7o7Hmko{NFx4~=pPfJPn2{;(QZCGidKfwggW(3G@|>G!uiZd+<>C}lnkO!qgJ?<>~=_!(3Tt*$&@CD0$i#~@6AA(g43nIAYUqy<V*SLJ9bP`#Q#+i3MfaW$gsJCYyd;{f7@W1-H@BLh*4JaIdu1r;T&A-E1K_j89$%uFlALiND4=-Jts+|C}SyY-o(qx%1{(M#qNKn0_pVahA^>EA#I?i<NZl>wfF~gMB$Qus2Y1H$NL$XH%b*Z%Ic}9fBE};m0znuYBXpMC`P@Oa;W!I@F6l1KL5D9POvb**mB!S3$3~(HXEcR)hRV&JjRK6P&6g9znTI!T={0kNi~PK!mRFh2_~!^w5|>b4EDK$#_`rd&2q))pe8ORKuQEB5yb&~kPh(fYv*iF)LKBH$Bj6ns*g45g<x>UCd9cL;z>M|ToOdr{MvmvHKcNvYU}%h;WKi%yjkysgAZz)dxGEAte5~WQh<20nfGFezref=>>Nxdvw<%uYckPfu}g!=d>s}&WJ~b?o86E2megCqUGG~gotIlJSAIfoxo8}OljZq(IhSBcmerElflMBp;5Wu2w~a}({FpO&oeJy8x+|PyvKRn)_WPO={SreLLQ`76^UC<o3OcNX@__%(i-)Q^EvmeD$6GeA3S$8*Ja0|$NrkqRkg~6_vwjALw7eJHpAcpsgY_$n250I)tSGy4w5ob_yAe+JA^nv%Dx85q+;?Npt~9dTAy1>T17T5bekR^Pk`NUCOF7T?(Y>YCTX|B+Y$^e=%vg>S)*_Zer8Onf73U%SLJT;PW<@ZawKlRkU?N5n2!kuh%OP%F=TF+-b2Az#+U>NEcu!sbxVx!HnK0#$tt{oXEo^>*BzWc2zPF;R&k8Jcggj;f7P`Rlx(}%5KX-kopn66dwztJp1D_;yZh_m3Lo)m4&hB{r+!$26w0AZOuP$VZ{(+uXGpk_tW1xsgsXv34_gqGwuFy6I|Jef%Y#AbU;`K4|d9OyIaPfXq7~I~GaSwb>uB2r*k@wc4k6!HR1dE374ImiR`pr!<n3A085P(R`j$<WKYWIB4Eqq^s#>|&Yw+h8av|BxSnol~ri8y#6V)Tads5eT;L9JsS@!3aIxgg23omGXj^HHdTRKrldUTTiFjG8YNqc6f~b70OwR^8~iU%b+%MNrDl+JIc=@zMslcD6ZWgiZRG($T+&!9^>9MRddX+z-ERNi{x5nB5_xSN<qMR_6DrFQ4kfVk=Lv4#8H6vm-7Cbf?kBEXl8hTVAL#k2Ghi^wk3jqMW9w+X<$e+j5pyZgW(W!egnldsnI~`<Zia!f6u2X2){+s6pWh^QfV)E+`#NC&EVu1=RH)BEHCj*Ar?=?T1@3bJpkyUwiW<F?u5~TgS$i&kNqdL5G$FhP)EOX|IFacxt{}87OxS?8tk2k(EDH*4$R9N%OnY?sf}l!cdeRm3nHyM+K%N(Wp)n<|q?sn-fT?_Aml93|y)Qzg8uo$Xoa&N<2yJ_A0}$>u*_B3*+l7hqtmPl3Px@9JB(&mteSX6PuBnkyoH|4huVD#lHehpG$i+ineFr0&>+~zq;6(9|*-XH}4CFvA&v)CaW>SWE??9y=teW&=egY^7j^5V5Y4+9I%K7+a-PLveMPWOd)95W{%U$v>44*OV8f5a8pP2@cXL>`!C#7t|#+3dSJ~)xM-~gb08&2xCTU^``v$4+X71=ABB4z6MwC7PHqP|6!8F5zccj@rD99x(^2i-fwC$}T$FcN&xJ)yr?7YH%3<<|VhrZvELPpkjHi?Sz{_9?&~c`hU$V&?M)Y?VrJ%fw(xU>%n!0tf!GbiIf7~XQ1Hvd&N&2;s1erO<#E%x=8+S^nUmESUM(Ls_;>rCnBMW$liGZ4`0{@f&rPx9L>3CeqE#D_;8NK<*kG`uOs0wf-9y$-0;fs>tQgMjZ;DA1_Y@h=%BGb*i)-0!SY>cO}>;Xow&x_e9Q^dw)O8=G=S;ojhil9pqK?1w1gv>H8nzCtoo!7^Y7D6^m_*e^gvjAv&^>|j53v$b#xaMohq2mGka^s8GPG^Ea;LCvgjDt2)o{Hw+5+2LFXnQ6=@HZul1*XWsg(^oMTr?`*kIa&xb2H-?SQ5`I@#Q!xj4^Zj`ROVyNCjen>PUr;=@e2MS8iLhE3>{#M(ubR03hl^Mf?yy*JC)Lo}NUyHDp2SQ5uUifM%BAw2e*;44l{|<$DejxJ^mc;sgPCa@_AJ;2d;74T5gaCI-+tkxVlHA{ze<XoO*CALGy=W^5>ryxooP<iZl$3-;7>NNk0}_2pI23rnfIH(>VFPVvqc1aY1jK%gxWl2q(Kr6IZNuWV=@+C-c1%<VB8^>O3l_&3+FS!r2Zy|tCvY*ajo=Yb}3%LV;`@sp~6RwRLT0mAW7K$+)K4fXCSk`+2JiUtaBApt%FvII%GaJ#5r?j3Sh8K8L~{TbE#MVbLtR7S{IKuhGzYJIpDtRm2>f!XFp0divZJ=u_}G0~42Qy9TH?G~sJC`us{fcCg_MyB4=Y{hGq#~eX-(+&60Q`<FA9x3Kxva{%=3ua8+U>eXtKSN=^*#^yg)jYHc&B!M(;W$6-h#w0b#E?2RT316p3RTSq((KTFDC)D`5?p=U395T7q){X)I{O81N~ptd=oPjCv@{jdghHX3A{~w{>J}mZBX%Y!BS-#6e?Tl4QoA-Z_xmf3cPdO(YocQ=TurH-pD>7Xf?Zkg6xfm=VVW2xXSlC?!q`5P*xZQqe6JEZ5UoQU`Uiao-^EzanN`y5&WAP14IitNa7`(c+d?LS2V%)Mdw@*wE06AR`bTj7aaAO1?<vC;*#hBX79@+?XYt;*5f{%6KF(_6NtVcziU{W<ry&wE;BZVu>gWegEUV0RmHjBf*oTsvb5k<cQwbuq()2ai>}tfg6UspS<XAc7T0pTtspUsq#boKKmq+XH2ak@K0Q+zZ&vq;4d1v7JuV3L4$N?(SNcIZ$wlC0FcJBnCgt>d#(5LBzBg7`Fwa)i7QNK#8V7@%y5N#^vrc5O$ez>4ngOAk(q`pJqdPDYKkSdy9S@g2Kc3hYrzzCeHK8UGEG~sa@9Y3EJTtq<z(_=8o<vYU;s(%#|7$7ByQHwD11(R%sANGYA%(W$PCnIi@v#vUeCIfn(E{Sjv*B;qB8Le%o@%YZrH4>2kE#&?(rD%P2iB>g5LoL;xam5>gLjQMAak?blA!?G=k-z+>1*oX8^Y2a7ON-GgskqKJu%Sq{BTs`e`eY9W=(n;ARAz;<8e>6OrZMWZ?2UD{2K8HTrmNlrlRw@UalsTxD&mW@EFGsdV*<o<;aw`396>ia9!l)OYR7*dSg;8nnVJoDa!@)z4SJaWrV#iO?TXn`LLw?y+Bw=GAD*90i4cM8ndbiHGcF_Wf2vZ{78xmQythk=QFc1Ro8cyP{(hA6%)RVY($%G&X}E$$Gca&c2?}aAI0Q4WjFDd0^m}dsHyeIIwuPIkO{RTcDYqEx0nWYRIb9BS3mC!W!5EEto$N}Q#?#q(ElrhI7ME2x9A}xrb?NQp=LF2sIUGy|LLiRS+#f5)_MJs_l;92KByYeBS11kMEO6&q{)k~sXl}A!xZ^7XlaD)ceEH8TaYbp$kYg9{g!RZ75DjK0G6A~R&-{DQ-!#cG#{Jz~6o+Bog3uMUZ?WS>y6=SlaH`yRW$()PdzuwSDBa2c@vLwK-8z=Su~!6yj1+AC>9B1TsMzGs8)Hi(VMa`QH%L<QzO@dQHJ%=#K#ClJv;}+$(pN7jh_f3bnXGwfkq|UQDinn_Nj`a!jo1MOZbN|<0lWu>m=8$tYnb~pq_g;zaof$oLSvm4T9rX)jJG6D*K9&5kX*D-4${c|D`I+mnGJl(j2_#5$U#yZjLtFe@KA`&X<E?RrdFgxw^|<|G`nx*i|Du-chBVc56vN3BU1%eU1C&7x<)su(L0Mb+Di)@7M+FFb3T`u5=R=qeq)>9GhBpW*XA5>VaEDVILaQZ^(8{4@VPhF_%np9<Q9hc#*YW9Zgy9<`4@iYX$d^EgVhFX)&sIF-6Iu#@;Cs@m21mGjOicAD9JqW_LG&#u@SwTltp@25u?GR`fKtq?F1gqIR)m76{6f@OlmADq0H{=m*rOtcrquWP!P#s0=y1yTf}NG@}4&Lx!8Dx96V#Y@c(dTBm%j|7dB4{?h`*~C$yk=7K@wflE=&2wJBI9oE;<Gaky6K^A=@_AV{xku-bz%3db@VfGr>k*p*y*;Q^+6T9mR4NjS{p#OFc}AaLlZh@ipB92V7N@d04j?(5??I?vImm$mLy=sfD>RZnlf(1+;+8||oKP?IkAV&<g(vP-}nFKG3Cl<&<sDc%6Fc8bPamWh0m?~h!KLWn-P^%d{N<%FAF(w0V2mX;towY(rqGqa~+uatVdksI`8DTs;zGDzX3lR5F3Us1JOS<1%&C}-VcS!5r^H$9VmG6Wqjd*}3pnT=T;0ow#!MPJx7Q%X*>Lbl2t=k^lzh}wBSXz!w{XC+!rIh_Ego!_A@VWId_LgEI|usR)!v@#}z<lNGu_WnUWp+GCxALS*GRDL(9ic`iKxN%NU7U04!WabsPwtpt)?m0HSpprN2`ZQRH#%|R+*-e3mp43uS`TQeG4Q4}c=>cAz;8B9Q>3_!;_fy^C)BPY??(~70rtn*KfXBA0${r@y9f2A4!dk#Mt(>&N7)2SEZ0m7Kdjih}pN5Ai+xgIAN{d(*Q$T@n&i31{Nm;Iy134=G{%M>ve1$5a0-lF9^U+?+XB2J9a`5AsG~Z~4#H*M~ZwbRP3)g%M)Qc4QNKmkTbY{NL<C(AHb`HV5-5q+;JBJtyewTr?nw7DqD|Dvch)6E&l|c_mqv}(Ha2tfDm=hY1Sk*L!AAqqWtt0zTjXpC{GmL30P~s|QZ%=`LC*MgOl$zPnVYtsZjXG<#_Ruy;hWSmJ(o+qab5c!^mYd$~|Al|&a4929T2&kcIhSC3gg?o9_c_6jl2+Hs0!vDg{taNrjCL;sOui#1_MF4DrdVfYIfkR7DBfUkDkYdvAy&a`(aiJYF=#LyeG@wiaa;8@q2fwXT1kq^UsX^yIj_R#?%u|Mh-zNOBgzic?U=I*vir;ghO?tA<S3DPW;DhaZ!<>D&+K$aH6oe_NrXB%%dQ~qLT<ZP5IPdYCjbb1!UpsR+3e<Vmbr$_<^;vcKX;~x^n2(fR%6%;50|ax{4;fxwd-7Bu8D=vxEEX-K&ldpw16~S=rt=lf(y8`d-$NMuU12+Fvmmq$bs;{rD$=vF%7s&XA`1S?EZU9kKatq+<jH!zwlm)mBCQ=<tQ~Oan%yR16}21b1A-meV{y)eZN2jU^$-{U)DX%uhEEVv911F>GyW;jYSJ;>Oh@i^YwxX$Tg;iX;t7aMaXc(f1b9s+Mh?Qu`<OYBSf7AQ`)F<<YFjF$UO+4IV=diDtJx=V%h*T#BpBPMFm`Coi_Ov0VPvpTMacF2zfA<?E0Oa{m?f7FnFTUSWKbzPk;DY65j|46X~Rsd!89I2Oa(gzc`A>1WZQQ;tl|PtydC7Q>*5W2-5UId8{xi^!269r245SgFt*I8FJxxi3XM88uMe$S4E9r*G&Kl!vbS@KM%NS5{r8q)))RZG*bm=HJUxnfHaB|#KJV^U}l>F9|ub;)L_twGrY%W$4<o=ccsBQpKt{}UE$cf07p*d!%x_brWmk+7t*ltKb0Z!le;MbbIjQ&rlwIfNx^<(D|+z!VLVL^qgN)%r#>Pv?v4#X?mx8B3?ZmqHF7w~iLV_JC8vkv-xx$IG8kao9*0Tcz=$UjXQ!{D9?%CXy88U>b?w7Gt3~*K)=%o}>NkYQ0?K2k{2k>Ap%GTuHfd13l-M+_EXDh1mNleR9oqK)gDesWeV?_+7mST&2AQkDDbXX}BR>V6H_iKaE$^E|%aASRouL(o;KG}n2Fq1U&yKZb)xq(LHCOGw$dVLRa#WNzT2$&csq`hlrG7D{9mF$|@Xllt$yI7hKw9ZzcN&~qVIB|kBIZmDhr^Qwy&5-~pIf>Vmi0klU*bS46!07W<mWm(Ec>lZg)M*O<eE1&*MbLPR1g7EIVisjH@`ANfvu+_;Gp27=a6cSCJe*tNuYi<%X@x+<eP!hQ#7fkSW#MExLV5Izg^~p>l1n1kt~rd&)@R9b-KAOnV=mu!Ug~(kUNgp*DWm{frQ{<>uWNYT#MO3V_?HZKs!~6(m{+25R2bty%i8wv5{HiK+rCvJ0+}bn~+Z7N*If!8z^n>+!hIgDQ7=>!Rxfr2hc^hz@mJPS>1bp%0YaNU@W<3igU4e3h?r{6S1)zV_vZuR7HnvZT*%;gMZ!KfxXHjgeN2p-pzQP6|PC*Al;*i#J=0Hd;Nq1FmIfnICKO(;745&R{vBSZAf|jCTA}jAgMZeUOUn{P7%Sz#mbMMY##wEEX7h!+#@(5fsJt)T9h*{BcPy3Z9(aq*`@*zD5nH+&_lXnpis_&)xZM99=$y&U?{&vw2oCo;?_pga?JG66A_{kk)l>v5Ftb!D^i2zJ{K&tC#vnkOA|N26z8#H`!}G!O|u`a-H5=SVp=B}VwDyt-ncyaL-*~YQ@m4wu}AgZy?)!UEwkh~5tMA>iIn5u)63#LRU8?<{E;vrZkJr0nV)oYJu4E9AWn?Kpm}Er_zv#R;+7ETp8jh1IZd<)qSQq&*JFtno)vdt%@h0~_?SPl$-i^)95jExx=-3H7Ta}}maizlR`RlLnCx!MFd|EQ>FH^1?qOVUa5J%&h9v%U2WL=7byA3eqzCt&82L6xM%cY1P&%iBSutm1^zrfmXTYXvt0`EmrqlbJ>*A+Mm=C5?>3Xw4E{l3LBE3CX+lW&VdVb`<1Q0Pc*!x{=ucnE0&ZT2)7_@e9Rt^UF>J+q{!!UQA`H1ox)sMQc{bF~`mx1`%Y^K(xR5&CB*62Q!O5#8Bgde>W#Loni)U>H!=#Rnkv8z`Q$iYbZ+&K0LcOnFsmtqDW!FXG~;oFhgdbfxI{J3t2WM&=69jFE?Fk(yT^x95=(;h0$igVTWuh%1KMPe+>^oo&_^;q|GJgTv1_#m<nEpQr*g{M;X_&7N)Nar`JKmARChvP`u$7+!cd3>;n0XsinytnGqjMKR|gQJ9TrP<?Izb}dd6jsOe+Fj(Y!|#Ls`fu|K&6sxsJrzA%2d)Yfg%D`H%!7l|i!a6bwqG;*Eqfi~@dL+%Cm609(Z*2U;tc_>*K$YH6#vnQDoRtZ<krDKXcJ#1<Ei1_t~KV))Vo_f{elw?pYQ7KiW~5pauC5gjN*0TL}uPz5>-@VHh3BP(W^$0h%z<r1FPad;b#S2Ih$yUfH8pwwQjIlH-|QDo@Xw6>?j{IS4<+Jlxz*sCr&$L%|cg?`WfJNsrZ74X)?b^zEl>YbXee=rRL~(wZY&WmQB_uXRPM)k?~$fW44cC;S0dyNr0qs>9<2XeBnHvbP`&(B^@sK1x)}GeEt_+e!o421m6cT*#TKY!l&#z|FWDu)OuyhwzMe=oA?F@aO)p+X6073fnHt*%S^WX|A$~PoL+z{vn|GVwXet`GqK$0Uz#V@5_T|wkv{&`;}>M@u88lOKtjhDsQNmrMU;@YfSca%$j%}Of`|7FhMempevB%^N>HZcB7W4Ya?J;F)bSMasC|qVNtv;v(1r1m@08@i3~?2U+7QB-b*$fr1K;j32YM5DFzRc@=DX1*Vxd})$D9BXruHXKt|=c>s+Y5jTSm=JHA#Hp>Q^KNbG`LsjD281Bz5cKzH+c&ys~%^9O9dJ3Wg}aVEQl9tj^6Hh9ng+Z1q3X&&F6djrEuyUFbUs9l~tr)mbQp$!?38Cv4^T<}=Ah;(VQttYCqPP8PTLb%sa^O9s`*hBZ+VG`9kk7I6e%bDk6TK<nNyo%-?o*WV1PM}JtW&jbzSXqPR~Me6B-!|lmRKLcnD^);g9a76i~+F_4%XJ+`D7{n5cg7k|=BHSdImDhFZ`=o0%<!2h#$4aP;lUc&CV|YOaNDyU)=yu7~6hH{mSIbF;`x20nm-7n}`8YHGV9AZQ;=QE6_}Sj%EB#B5xf6OM0h*{FZQ+T>FjGK|OrrsPV-f_>sWgk&oFqpfu-Gt8EXj#+WJOkK<dnXHa*8fTp1}=|+dU6L+l`-eV$j?16MhSnWecx_OS%2j0v2D;W?Dm`R!!`L^_;~d3XE~EFd}w4+mH*OHC{CG;a68vlM(uDL`qr2y+TKMM`yxo9s3&VY$2zWADX95J7{CvLuz%G38pzoQKv{dOPd-MCCeBAdYC&VrP6?yS8!wGx)WTn6T^}E40n^O(88qP%xTV#!^yw0K>e;$^-J_YVfpk%!18kq$6pyPB9!P4>w6eSHQ|?D*^Gje7_Wdt8;EiBp+&)IzwaF}{nN!91nm-pAGhB~32h~kw*!Ze7NIu$e~3jgz_~vLia0{|;GwtHn$JmOe5ebOb8cybwJtKA4h^Ck?s4twC_0%#^yzrmxwQ1@hov{NmwJofikEBMyqcO(B+D!1(w)sZ+VgMHLiC#{pu_d>alr?Fu;Tna!yqiEf%$I!Iqj~2GiiX)F1#wN%mXO3BXKe{%Wy2WExjuF8|w^Zk!#c7V6D&1dFe0t3uViY$cXrij76{>Efg;qloR8)sX=t;_ve8HWwvL=K&{)|#LB7^aAF6~0&r6Acamkv9Fa$gF)36c`jtsv!Zyi<<UeOkFIQi282x6q)i6BD1;4~=#I|dxi0yUcxMDDLTd8hD5n(G5F(6HPjXYQeamQ}cyNLAi0gWQ{EtJa~y$q`EQ3Rs8=lRmQqD<WjBczWqG?kqh1rh_v=%uDys1I;VO@RdDco&~Zn(}^6qP#2!+!4V=4on06i|SPA`yCH)sP-uV#0gj4G;nW;94JH_WKP8U9yXX*88T5H4g?SikGCZcCmc|a-C??wy-HgDlmWW;-MOLznV^eZIJ*3%@)BI8al0=U8y#r5#d~s622m*rdU_5jiP;w9O5#{+dcR^`eeUafW=to`Pq0;rWpSEx4!{<KA{q%`V$7yXAOY5%n<<1&;vL?S*-ftkk{S@?!1=ilDFJ~mJN036#MXk3FAxmV%>GtJ(65U>Da#Y{SVs~g9w<RFK@VP|01*M8e-I8nLZL<ZddZ1BSq6Ky+Q!B$24!2(o++@|mkM_DI2m=v1v`Hsi^p41JyF}Y_l>z-s2xR_m%o6oO5S3>9xeg7w}5m$HX~3Lt+~z#qJ>DLxT9J}C}mZI=epZRX0+ceE~NY;An2wIHm8GgWz0-(sJonO_F4X{R0BXL<+ufM0(GtGJ>~3~zHJ!S@bd5}gGI^~B9$@^x5GacrPH4#c7DQ7&vy<TEnLO}!nDK)T8R7K9gO~#X=h20cQY67o_3Cs0YW29=Dy{*S7Gsc8HwW;9GcT;wq#xXXH5R)#HiVNa=UHAR+F=&?Zhlpc^V^RO%C3kMd+=}1$^`+L~n}&rwwhw#L%JEHR+j3E$#(d$r-UeNzmi(+u=EtN_+|_5w|yraes-543q^iZudb@Wi^}-3a9AWWM*?Y3-8$mK2GDzlIwmv+xHqtEWrP@@pKdkkt02~FQX?wDT%#OObi_bQQg9<EI^{PU5uUtXn8`^M_>`{dz$7NQ5i->kL3~z<4_Ru4o)eufyjBErAY|ta^*M!zy(XmqjH6`2rXCpwaca2@tGTL8<9^MvOfD2C;dJxQIoeY9)2PXpNH|N4=C5d@f%vzd}VaCk^IS1@beZ?GmI@GIJu<(Lp(QU9RpC85^#Sw!m2)*<lxYsSt20Iqlb%U#F?2DSXLTX>gv&$dmwFld%Z4ti@!)H4huh3B=4ZLbWMTa-iHg@fE7UbV8QJxbA&cf#JK1{B2;0_Nq}ULY}<$V%K!DWK}BLk3(X(|(Jdf)%tP^|D+Dj(dhT3x{{GMP{Gz9RJW6F+(RTK;sdyrvJZD{|>xxLCU+t(&(<kU?w7vdXsd;^7v}t0*><5c<B<wH!GxTq1*_-_6EyHNR>i==-|6mnC&nAz(lE~?B<i{Dr**~Ond*=H7J&MG04IFWpU5xO&q~;wDfOIzvxdCfXBTUc_w|0QK%?v<hYrW_UTKQ{7+$iwU{c^{dZ&YRE!!f5OHHM#VnO3q-$_F3M68Dir>=`!f)p4v0pZCbINg+;*c`BV~8c;Lqix%9tBa4vH`J2@-TWUuZEK7s@c2kr)#&uA;I0#Q%zXWgTogN0?qM(*apvNWM)CVQhN_RXm?i)$^N+RND51t8!8{}68mW{dPx=)WxOe9y9(`F2j#4A9BCNxfN23BAIB%;htB~)+S%8NZi#GL@S(*vMZ7(hdoH^rch?<hOa2+j7Y9yW|@SyIe!F|8uF92$+O%5|FYsO2_a;`{@n=XT_zDpCV<0OW1=;oGj}L36~s7$BDF<I2`z#j+6n#W-9ED(*8^Cpg+y*_}YO0o}9v*~o5>R9$(l26gFJ4+{~XUExtZ7!9>2Xz2b60Dh0A#e>X>(d#3zZcKlIW%?JhV$vDlvq%&zD+VArpT@qlgBHhj<?AtPAL3LvZnKFxMoVVE85?j!p2ggYk4ENfS4*^AELc|oPgUV^-MYA2<i}QaPjpKm(!WUHdlzWHfe^5XuU^|py>ta$gl$`LjAzs8yJy3PYK*I42%B`qO#)hn)KAYo<8Tk31C{27jb;|je^K$1o`50WS#%o*cw`j<fA7OY;~c|kiRd$r^RC?5k-bQ&=LT@T$NSz4eIgT-VpifS9%qwgW%uU+r#_@zB1X85YuxI%BLY4;7<#!WuDW%9s{_AIDWtbC(mEJW;8!49L@lX)-mfQ!FwS(kS;blXYlcAF@q)9+KH?X8AcwOvB!z@$$5-?<Lr-G#f9WtwQM6rT3x4l$2HKDdk2d3>n+28gkC075Nz_9EPq>VnsbI=_g=y+lGpU&a0mO32>|8B$Wq1J=eTSw5NpviISX2*q|M@XGL|O&V+e*=n?6PWdBLe3e%6YvJxs;f$gk!*2(ty5_jyW9hVN)t%$M|&Ic;0N;-_2Ym+F~1rg1z$iu0F<EU#tL=w?vaUdll@ZHwr+iY<lVVcvmh1U~?UFXLL{DBDkSdX!@|4I`AmRt)=+;=pW_g2T$mlL>O?%LDXzyHkU5r^Jli@ow<>3tL{@G^KdegH7HjZl0mg5OPzaonU6-A1BNBy<_e~wBJCnacWc1()P%}VQ}f`e(rdT}H?cA-PXl|quu#peD@s5_tLYRpWN(_;7tSfpR9`EqJ<FtTni!DOIU7OM66#B~X^g!5t^S?xuX8<T_-t|haS9pXk~WX>j!d|sr#i&0Z7&CdKl^!^gsbnZ;rw$8e3?Hj)3)bi?`RMDJ~8@s#tEj6FRJ;VO|JkeJ9~+f`-@P-r(cmKZ~|^J9Dh{7HV*<w4iv(GD7Kb*sG87Rzzg~v{=Wr4*^+p&wM?-~hQEqaw5X>~**z`KjpvMcJx{S7ZbH{P+!(1fqMMuf-t*M<F&F=yy}|o>SnPk3pR>F!=dnAw*Mqnaw?eduo{!ei_HhIj(EXkgFuP%R;XFw<79Gx%;1skK?)J`u))=^F(?w?7qA`INLJ$mT@8iN$kIlw6zd2t_<>W`dg+gmXe1{uF05&o-mQGhzNPO3I_L_&U#eB(R%>vDG^gQ`PU8>+7WT=lWI#}^2ig@*rtGOd@N=JyUAPw&wmI|aKA{|B+iGN7|l?g|v$xZq6@L{^~R?|Qlvf-!wKWKJ+;ln?OpDN1lkx!J*`rjx&>V!E@8D&%K^a(lhQa?m^>@6Kic)tX!L`jAn%J^W#32{h`&eDD4mILZ807Kpsuo8^+19Xm*pD&0y<_AQrmm0hY?ZDahNQMngDC^YX7fDp-+n<krmF9+}9B?fF66I@L6J<VXVG{StHZ@)=@%Bn9;gg-C_;Glwt`n76KMI#_`2Q`i?MKlcaeQemZ{ky7IVvSIyW5<7ci2yc&jtg-JYe@4X+=oxW0+;GD(~Nf4+-=iaTLT!NlS!Ag4Pz`T854Nrj{j_i}L@yq>Fw*Xm{joIeYghn%L`VDa;u6jLP$vyv%cS_ND#Nwl!0AjL!v6>hqe%0Z{YPE}(|zbN*EcIcARlQ0R>y;H8Y8b+R-F%96h)$R}aCVkVW15!Us<GXImiG9zbUhayjn#STGzqHAnj=+Y(#(Np+`TY+V8^|CZyj>uMC!S)(P>Aisl+A=$M-+Im}|Bse$-rl#1=O`MDsx?wA?JF64s)OEF3dF2>iUtz#X*7Q_OBfK*oJ`N{Zhe3q3iU*0VUty~v`~%PTHFfeKFtRNW%_T)=qty3)b{SW+|&1&&rv@r1@`6B9FDfeg9EDpmdr}6y=V7nmLR-C3if;*g6_nd8NCnyyh^=?9R;El(vJBK<Pl=9kCWBZQ~PhL*uEj^4=D4AX@xbBxJ6vfMi2~5rjAp;5sHw{Vqg`q7SGq<7^Y@JN4<{aPBe_TnC-Rgg6hizKR62QTSyhgVLZYxw%ow9_{$Ugc{e*{*hJfHRk@P?K$=o3>aPL=JBKs3PK4IC^77T>4sCi9b3D}}TnJ;g+@PV=7*kRPCBdt6-{^3B=^@yS8CMkwa;Z+J=fi4`TV?o8n_s8U#7iA?7m!DDFT{mIXO2a^-3gJwk{{?hF{KRCZt1KAa8<yD{qNoAMKV^OdDm`oBLJF`LiRk@j5A1fptc9G=;vKG<~vWc#$f9cg+TyzHh4txlq97nhxmWFy5=6x<px{s^^e(B9K7Iz0V6H!c^JR%zt&6!TJ&`>48nMO-C)oBC#V64*C+~bjGLT&{G*Zi-fl~sFrlIk3Zv<oyB??tqVkJVsGM+>IhqBB)Pvb>tEIW}XRT2TOng#q5}&-3I?-?UbXh8?71N+nuXxl7SG4yRu;QK&SzoBO`(i)!+}A~z%6>uW%^sADqw}s`Abwz@<SHi^^)n#05POF$gqiI%d~(+MwA%+pw`8B@D_=h5W~BM79Vx!BZqJ8e-{}8pQtzgMx3IQw1sa~!nxnPw>dY10A9FS$lT^1qo{<L0VMT?cW#`-o)C@1JlGcrK31oaOPp_>p<!P4sGHW{|iiUK(lBUeSue5%3C0g4fjfb!XKDz?3d+h=J`sn4EcWX#&7soSjXCaIP#9f}Q7ZkD8zay}Wk?IO4Nl~KvP##zW4yWHC2M>yvH$NVh>e7sYdztY?Yk<E3rQKmYC+#?&8Gx{~<AiC?c}iKnVqr;XH;0WfF@A%^&!DQfqIxJMCPy365F=F|Ni?*~x@RSaX1S9brEMZoo50vWB<u1E8D#G1<Ar9Z&n>jR<&U@erCJd4MY%!3`+c(^Q+a4~&Hc1lI_st^(6kKe%SZ}?=q7jM_7<g45M!}vgcacysWc9#FU;NFB?+yN`<d&zY{-XK^2D97WJS@NSyB3A0@Rb7&RNNxVP?}|CuHMZWNyW;(;ehELjY5r^`V$A5a1zXQ$qlU6G7XCn%u9t`6wB;p7)<T4wz<8K$s%T)LT8EUIL8*@IYYr%=^9lNPri>zKh6Hho$pi#YRY9ZFABF@wR4mGPrtUVbg+24;v>~%cEl`S|GJ{*x|sp_Pj6)Sa7CBM7>*{$-rwLVF_Jc-Uj7dCYq2Z<fKX~a1`-$l@HI66Intw_&5&hc378~xUPKBtJaM*B2ulitx?ngD#i`yZ*WfY&Y4!^%uF|5n8V-TbTiRRM~6gLeoP)hH-lz3=;-v2jfrV37Aru9p^T$44Jz>EUC@2p2QkmB(zMSlspY2I&-by(zZ;Y13M$Th^hl#`Y#``uLYl8pAdQs_<<ls#431ty>|TBxF}!t^MoE197i@*3sN!5*5Vj{pNEC%pPaw=ijZ&O0vq~%*9~p-N_zZLhHOlB5kATLSzhyBQ#Spi76oLU6#iqg2zJ9E5rp71%N4lHiVMZ$3X%FPtG;x~jC)2;whCD`slgz}3Hl@Ug+9y{X4zCHH_6Mg*vpIAdTrMsjy)`eK@K{Ji5e^VJIGxBA0|}8;?nbikQcgGSI|4Zh1?EbrcbN-8**UWRL68{oN|Zo&Bw-332^o0)<}^8%c}Rbac4veEK3=<ukpTbGM#h`a=WAIeSWP*373C~^O=+d_^hi3PYq6yTVi3=YlMl=?kF&AzK7?V)O4AkSJ(f{t>l^`NdE~gD!?wxp*Zc-1!u|J4egxn6O7vFKtL)`UY-xde>|o>_1f0xnKUCl5vGBLk3aeAaWZ|PcB0(lT&#U!#O`h8(6@L~Mxs!04SxkZ&(wNmF306z3D1Z0PGc^gkBZyi6%~Y?*Lt-sx;>p*n7*`=4bhFkV8i@y(cs9!fkcmk$Y&7C-M-%dgglcYWX$a4HbG|$C!8xii(-O@}zSR_L{28fCY02$d5&!`eT#2~!uiQqX<2{Kjbu!!DuKp*EI?`ZW27BtwjGX{J=EW8Cs)IV0yx4fzJk6#UyDGsqjS)xIB2Y_-9ZkTv^tk=xh6l-%<n;I!VMA2S<esJN#gy_fQRGou$ye^IBkI^l^5d9QG3>keUtA$g`xTmQ8~$Zi$%nX&BemuJmNJBhd=+=}0kU*dHk|JX;?<6m(D3W(vu2XOa>W<_TdtlYJ_5+5{KA&})b{bI-sQcKo}{I>?HnwQk)7Yj`WuC5|Hb{2n0iDSE93`g#g49G$`!>3rUK!7`fN|nqLV6QiP$C*K&(IcKHTvwY=ya5I`rliCqv<nt%d^y7GN!>OY^xfPa{y8w5~FO*>-rmjrg!qMveE5n_wadk?;*V0?-fKd>g&}J2JmpX%INiN^tCv_ot+|V4&bN-j0p?c1z``{BXV;4T`do)CRFmR#Li(%fAX2L1Scfb0{RhGt}4ZS7y=2GF8S%ni_9Z32HSW8=w6~z7Nyn@24h1!J61pbc`h$aeY~`N^H=p>p65qv&RW$9xWX0msDmzb~dl8K*FFTL-fDNkoAWjxU<6y!;BU*P~hQ}uCWLB#ye&)yQYhjRXS*&`;+=b&~FGutTWwI@*Zky9X~gthtIfI0eRd`PClPc9ZI=*<HIt9ET735n*!dazY2p2^Bvol@vf(M4LsGRz@)b$2C56!Y=KnS2srGAX&6<DI)xeOx9yOJ+mqwdODLCf`A!CKRG6Yps0Hx5w}zZ8K!b1l*U91o<&0<$&+8B~Idu}F$-P;1h{@WnE-erpybyHRhX`U=x#&g^c}%&IXB^N^V^2R8xATOfoz|VoB^^nnme>e5NuQ*~Rj`%1p2v1tn90_4xkKbf9W8nbz7;wZj|H1Ld^Cz!3eCImYhb;ku8kmksKW@uN)rLxo#*tUnPc<}H`;fB+(&75{avfkZk@EXgr6Avp$n+ne$YM&AXyX|tc<5r*@W#rSF_FxjF1S`k)bj@bMf~9d=e9ipHbjq^0+OtTriw3Qoh{@Fj$S4`B_z&z-RU(p$=E3t|<|ZYU%Wulj5o(?_`&>(II7AB9q-IkQ4Z{_dv^ahlE7t0L>^A_>wkZqG`A4EyZ-+sI-qKNh&z@W3|PQlp00sL@;3O5$?-@7ltt9k=~V?OBV6orfcv{e8;5fyhpeJoK@8nX6;Ihp5Hqm(H_Iu&^eg`hdiQRoS`G3hu)5~vJScN9$*Z81AYrBFgxxL^2WD!&^rVM8PgwjqM+}>YdZ`mE>I_$)gJ{Y06Pb+8qodD9dJmuMiIW<zRa+?gHEU0(I`>f&E_q3RHkA_?2iHJW4sbQ08NP7-09y*lU|EU05C95NG2NMKX^}=cAWMsh<mc&9P!DTP$;c2Hft14)hm0`<_d1fO}Rqx|9|x#N*w_d0UiO-MSF0>R33z83C(s+lC(0J42R)cAEpgst?u>T?erNV{P!HPoX!|6JFA>>R{B!PX{$$zEms@LaZ!!&8soRWhT*K29bl`@Z65aip3cJ_k7e8bQCg9LLSEMuF`y7L>_}mx_32C7ktf)J<iQ6K@LwcEktg-l5=V?lWD$j^znOw*0^k730n<c9J`qnGOn?D5Y5@$&-N<^rB~?zTxNT4ns4nJK?Ap{5%MhjA2Zv(fJ@>d96s9B+wLt0(GU%R6vMWNOCJ!CqWY-i38<CxjqDP@PScik%h~gBAqj10cG;}woMqk(N%WA7suEip4P%(lAg_Ainha+4<74F3{9ELmGdt<a$j$3lr90oIN?|5O+Aa$x?6QWn|i+_uMm0bCKTJJ!%(k3LDC(ddim0<fX!Rd@`YkFOD0z>mfR@lV^n9s7@-%}1rYbyy7N09Tb4$;-YL4o+-7#N&~?@pZcghdzE6Ee-UR}(s&Cu!`{bc<QkL{GQtbGggapZ;cUExLY5VFX;D{;JZb!yq5fRk=PEu~n|C{T=)+%dBs%z2knx?j01q00@@z)%ce55G%U((Q@go2|jeh>OLC@P6`_e8|th>pCs1}#t1Ea&p-u`Mru9xsIStDtrczjC#}a2JlpbAgHUcNEvjnR6ujQtB`ZEC!~-jQjLzUs_h;c>j4DfH<!}0iLVqo`X_jU5Nk~SWUj9ypdeb37srB&f5P@)S?!d7dq)YoBO&lSp!o>;~Cn#!T4MBUQyKzG|3{KIE*<MvJ-p#Nv&P9(8YyLgGQQ58vb3d7KHt~HR>$MAy%RCO}Jeu}#_rnsX2WX#I2Y)4>Qg?UZ+^jm7>KVZ(!my@b7zQga)Zrq$lp?Twkc(weyllZ@LZ6Eq7a<u@MrOif{)}%jYkie-Smj9?na4;CBL;rvo@JYAvyn9XSVMKJN88uf3mJ>(Qg?&p<Y5WjtD%mXY+6I(YJ?^YAn1vM26}Sffry4cg4+y{=|(7~OVN{!=HB)IKqJ{)O(;g{vsz}xR$FVSwXn7DPZ}xgC{gc~Dx9>TyWWO~h@?MOxPamRH#?6LQeiETl@1cB(BAH>8{lxNHM=f99*a^r9oh&Pr)62-tIkw2QVa|b3W<}Dcx)mz5fBGYNSpvvU(UE28t-8>QV{Fo<5M9X3DI{ttqFlP4-GfKYtxO|6`Tc&$H7n#3z$~`;_@GP&S-q`T-ue=<-*dowUb)NMOEx^cY<Zq269XoALqdwwdY38!xmRn96R_TX}aSGcc(keLRs8}HJYAy6%!Es(r4tBUL|viT_ugxc{Y7pdqztq^pN~FzXAhe=!+lXM9|xzF_QFn8Cs$@5!SY}E`_8gB(@tO(27tk0QQ>&P&vy<pZffl@qxk%+WM(OE=IOY0u>k3Fo9O#@K92m(az}|vC+aRt)&!xgC$>5{q4g`i?^o1lG4bONGPe?kR+C~H4c#;yyQ5lu>wE<loyd`u&y0$F;UOZ<AADy&x%48dBM~;J02Y$k3|Xnmm0eRo}%4mGFXasEvO`;DiBP*VWZjc$t8>#t<|_P8)X^vkggM@#f>HFJU^+$KA2-b=FUzXl@SS%>=1Nq6_J=CWE%vKcSlK;(s6WZDjU`%ur7s#40my)a<Kvns|adtlWLfWgCv~zw@n0Q`NWl+LP#i)vi$%1RwOr*N}+3NZ!ugBB})t-v>ZhTGW$pM7(uqW`*!!$_bOWf>*)?{eSEBo>tNz<tPp5N%szm?KABD+hC|9WaBXqG(GgXh#n5+J1DpVb^;$PBM$L!VOMp5~5^NH}V>T42d}Kxe+nuz?jgv?UR+Lc@n7YAgIx{IMfS2ry<4Iz*i3D$tPVy>8#$_+M_!axZ=NLO!8_HB++_Gf=&JOukrC%2)sM6-f#nJY@<Y}f>{!fsp68h-6qaRyiZ*B-P+AFwJx^P1x#m2&HQRWNFfH&XfscQ-0z7`EzWNJre?!QwWEf*^(UTmR{e;a+zLgcRafS}T5XOe1J7c-mb$B*F3Rs&1%zhz(N!Jf66Y)8X+;2x_hh`l3;zorpN;dG$oi<Nu0F={=8by^O@Xv`O;N!*}{Z)r_P7?z6MTSGSq2sF!TKAOA7POX9N4^(NU82I;GY=`k6g+|HR+Gg_2K`0}|?-iaI(|fXl#wKku-Q#M&l@O5(SUG%>OUd8dKjhFoyQ*qs$7bPvdxe(>^s<mzTeT4KxyE6k1~Oe06Y#G)wDWO7<~bYqb2VDt0RwTW9QgH$T8{2ka|WhY_PjIYmvDli_WvX+s6eUKvRq=EmCn0~!BxGzaHruDW>L`LpdG!Y`M@txdoY9S?Hp?5gPH5u1(~uq>CQO-tJ^=%rvjrVt(Ubc%$Z*R;BzDX;|+R`p#Le%6c2TnoRbIRNv6V!7oqpAyrl8PxsN#3c2Z2S+9|QgW7ZW_6Gd1++Aj9hbzF6DQf;pln4HU@dcSKN$;`U~=n%reN26BX7s&vQ+cKzP?lVe?#{8W+3{l;y3)92zpk|ZJ%wn96HBjB&(f>!)q+Ejd6z;MktANkq=X(1fRaaymQpnCv$AfU&d<Bb0)J{ya<PW#mCx(qTqR2fLO?v+9RDPcl?0qG`CY{XYcOpN5V9Rz34=zg_GggZtH-1f-;5(Io?-F7O$|dY(Twq?Bn(C_<3)<OI7@?9{;_(vdND)UyGF6EQ{{vvo;mtHWc?0W#SJ*VV_x%gA-@&?kvhY;FNOJPhrQ`KVJ+_VHW^!BHzG*$Mo{6P$IqOmP@f8YxsG^{rDA&PjD|IQyWo$`{>}_VT@NkVKL`fznD#NF=;Am`P9H`D(n9Fz`_C<2ri-)Afu>XLxC)W|5F%GDz9=XvY2LH8{qFTUJQ)M}gPfK|$(^2@(CQ}W-CV8LgK0bs`@ohK@g=vOnEJYK&8~|6-5BUpVfn7U>(F5zeGUZkb{H=|FZUYq|C!2M{gGtjyWSA7PBRxrM%G5OVsld3HVTDLt{c-ucx1}+ondoQ`jj&kCJsCACR4APa>Pi!&aInj75j_E1D;AS~ho_#Q*rRF`QlzNVr8aa|7$^(3_G3DLL;k)8YLX$(j~j%|hHK-JLs*{%*~Q)>>TO3?X&lPS0uvokE8w=^NIlV#eVlIxs0CDzD4*)DFHNkgz-J3+MR@sC%3nId1Tp!^zAX?%Y=)n8raF0mP2s-~RAWut$N({yL_yG!7hiz$oT*lNAe^AaKTdwo@)DG)$m?DwyIFmCEDk+i13C=yt85-u5H(<~iLT^QbU{cdl=Hms?4R!DE^I!jE(}Fa2!<5jP~?m-&rNF8Q!R>fx;fAY4_;`<Q`&w?p8^Mu8V&Z_S1FNOHWoD_$~+{(@e%~T#bKR1-DQN0G>w9n0DWDj#EH@eDnxKfxh6MAeif0B#u-U6#`pjr?8Yp~!u?^po0!GAT7^JbNuJ1!MInmONf_Kfp(0LU(?e54UEIHPnbL%>RH-8Ag<m+wrleExw1;f7gtc3koDl8}c8mR*c##tl-b+adrtenI%b4^5_Kcv$S=CJsG!2ro1=4+{LeL8Tu)dmtO>FU|&gO}3q2O;-aP;#RaEqBxSgH?0fCBIau|!oi*PTr{0dfkM4|(;Ls9MY`sEMWj@j7(-7rAH{(F-g672P0skgGNcM2a$3GnJXZ5SX0iv*|aSR$B2xj~AOt_Ah0=Gnz8PK=Q_{zD%B83IKDM*CHEQ;l@&8NfexvbFPCcVb@eVM4otPQmA1e&?M6h+b3s7;^ICumCjMnl_i^m7b)?04X$(U=*JNsU$lLIq`AW`W+Ny@TrMBQflL}#fbxK(-~c@!&8f@L9d#Pcm!Kx`!2#j?oo}jyt%YvLy&%G))AefkX{|K_G3dg|SoXlaN{(+VuDL^w8L?w&M5iuic-E7)P!%B~(AND*r=+b<pjqh@5kV3<Y5+5n2)*Q076R6OMJ}w+`X_J<q2$Z7a7j4ef!zTg72gTTP{ns7py@|EO|0*^J*12?A(o>gn&2-bVgDh17Vx0PG-zwMVQ6=Y)aR>VTJN2|Ez|cQTv*ZIIU^&jSJ$qn^_0niaC#dS|EOk?ThOSssW3^&^wIUrmFzVmNOaY-xh$q83=HJ(`(gmKDt80Zozxp=6|e5(lF!Ha8q*0;=wcsJHl{VGa86Tt4TYk;rMwH()#!+X+cP8*EP+(_PMN-VDYA+mk1qA3OIASLubDF-Sf{Kgp|qE8FXfv3xsN{gic->29X{l-Lfv9ksy|9gk-P!Lx_h_Xv=kN7X{p7*|B1cQv;#MGYtqx+yrQR_ZlyjYRhnAtur8%b!B9gKDQ|bu&9}782b>+!eZgAEaCw}b2vz9%fEr~|NWK!6UEzI+V9I;%QW;7$E(JHbhy5J6g~x-tDnd%jh}_!@(aJwXT<b<v!}aVRfUVfIOnG}LymoP$H@rH@%8W?Gx9piofUk+ioS7F4r8*|)Xv&(B3UlA!9CPjglury3>UK?2GmiFxMT}kJTD9)nL5`kz`~^t0T1#J}L`*7D<>vZ^Op{Dh;^%A`W=S6E@{hvuXg~`szV5I{t>?dtljv(4GEbLdOXk1Z*-`q(mAXS_>okc)qF|PmJ5692on;|wa(663TQvn#7K5hpUN8@1fd!)u9DPZEXZ{cPGs<ycGXdUH2qRnvuPN=MKz@G2{|akKdq3tt5+zy-D9nsjr!Jh)wj*cz|EIz~P8;AGoi<#;yc0<J!aa1)Vug}!Y99#xbw!IT|B*KB2a<5mNqG4%A`bRZ+lCr^<n^YA(~Im1H4ny6fI$QenV!Cv(<!dzH(nxQmKJ=2zYEo!S%PD;f}N;Gg#{-OH!eXW_GCAxG7!TgAw>QZRm-ZWh&rR4gnN`CF#>o)=>N)%F!O)6PW5^dmH)1eF^zzSRUN=Y0|uE`4X7VVqfh07xugY<iDLDlBtPWc{GUXG0t=%bROJ4jJB$^|6t=@v4HDuIN)>rv>hua#u(%}%UZ*y{64o)DWITjB-uC7B%>}|9ko=7N5=c*cEQ<v|%Ile~8k^SU*p0&qfO1C*w<Yrch`g8ybEpqc1_JFUPl@B4tzPqPG49X*&o6BGpq5Jgp<&Q98ZEGQP`^>gd}WkUOU%mjUyxx-%}Fnde*GQC%-Z98)*G6EjkHa!VlKu<2f}`_Rz-tSZY@jH*z%iP;DWrop)w}fnvBw65SR4*II`&@%(M~~YVYQmZ|mfo>q{DO_S@?zv4SOy4EDmjiM$-iDTqTiRP@akh=wshPLhE8xkg|x0UtN6uj_MOe+@BA2v1(}77)kZ3qXnGh9HSJ)h2th5|OoX<anaCtb+niIcz~$3}HyUjlh4g5#A-dk`+bhqdOmhkPd%+)r-ARh5|xTTNR9>>^TtFiD8LtkOAFm9-G*;ZLUZ)u*_Ptu{UlkX@GwuLFvb0|5-~ArUOxiRyg%=7Ob`s*Nxez8!+-gZdQiMDYRhHPi=OG*_=`wp+~5TxIcu`GZY>vI9NgnUS6n_$rkWsGG?1n-e{GFG#ZfABtLZE1>K;_rD4McZ2+<c{|%xBKjlGGk;?p~piSR(Iz9#){%~y~I1ZQ6np%@Db4iYBjhMF?v>cntZggta15ln>WajWqLGC={>bA^4E(=1#2E!=sW(%>#E7=l?@YuG$**PP5YR5Qg#?pqsiyh5Ww9kK<;5`INT{@ygH9~ZUR&A(Q8ZU|qat6+C=_!Y5Y>0(qsub1}@DRANrVb2S=w9{#>|g`4%0yCtt;Mi-934|<b8cGjn)}LXWw{A6h>js_36SnNK??~*wXzcmaYXZ4nf;;XuZINa4KWxap86m$nUufuO;DH0(qVEGZKHgi9!QoyrsVX~AW~EQQWVw3CxGrN9zXAE=2xYEd;7H^dgXGko*cfd&98E#>plRhUqyA!4RybwAF=q2Dk2K0E5MTNuchmde53kM3rLW1Fd5JemuC0crSD1!kel7-1yVUEpTe@^vVq;CLD~#gG|@3UCqb>GAd45el*4{*pqG}JW0tR+_=G&bQ_^h+uMu8+ACoBl;U(6YgN2c)mnotNhJS@HQR;00#!E4ni`I1_Xt8tL$GQ^QXY?#>7Rf6l{63%p)|6=<8pdpf%wz<!MzemkMMO|dyijR8iY`i4t*fmE`O_H^k=hlAn;x~TTYWk#wf{t83l>H#p4wPIf$_^><OowA&q4#25PlpzFvnhUDrPDTy!`7+rQUZm7o?!_Gjs%J1qiVbuXXifbYK}svhgwkgcE<OD-ceCYKb2*>0u~?ct%G8A4{RqdDQRUebUwhMYVonRn#R5iaMx4c;2EV?18%{u44g3H`k5dYLT@Blkk1Y4uy?Ao{jwU?0HxjIk_JODsMn*SK(V%iAlT9oFyPjh>C)|9^lq9Zytdh$mFnb6buU!YY5G^i~m+XII*5n^-qY9CqMg1=`Z=fTH!wEY_)ESSR(@RT+1weKvB2m7v6Ne2FDQzA10vS-XssDTZ+8LvQCE9KzLYh_(~q+7wB407STZ^b1~JeRw(xGn^u^Y!AW^q7v-LjluWvu10pFjA06O0#YoiAu*AHiifKu|IfN_4Wy8Y>Kdj=w1eP`$hyEEsya0o%vfz;`_49l?FtuYO07JdcL<OR%dSGWCUuZ|SeRYGpWd=?EYEq!m%myinA-L`R(X?i)a95xek&=oT<rLey^XKL6M25nEpCAh;jo>rx2I1UDxTEJ{7+~*95TM|{cG(zqQj6sL&Z3S-bGYq@Ar$Ojd8l|q8Jf!G{|O1Jn0*Z$^cw|Y_Ap=V9L!(*%1*Ci>C<gc19xmV&Yu$*^ad_$2fC8V`Le8nEI|JpUj+F`MmR@NO<DH@nPM6qQR!qI&?qiz=mMa%p^hKhIa@?zN6K1<bO)gBcfzk=F7)Q7#?=7&tSQ~B0Gf<1$VLd*NCPFmUOeW}%FgRi2_f{wPRYAbkhKu446TH|7MNo=T)i4_KoYbDFTk@IB{5neF(spy(TMMd9H>-L1Tyyi_ppb=RBh>dnS*l>@RB4oz7nDwQQwDz2fp87$?sCORYR7~dTIG<$nP{}e$N`H@JxxTLDP-UWHJe#Ggb<q?-UlTz-Hn-qi#R>#q-Z0-4<fhQ(Ay`ZNy8}s0cj9vDEDiKxs2Zrh(Xj^Z@`7<5x)70-9?WgK;}bO}CbfjcZbK-q+k@n(f;R9T-vA4QZ`il6qXoLI8u4*;HS)OL9<2IQLhO;@~=FdWJra$i?R@F@Cc-ZmOAp3pJfI6xy53eBEdixVa~vdXoRRXJH`)DHOL7RZdiuP>~*xV*yS*B_dXow+|ZJAfeoIfJ%+u!M|BgM1NgKR1I7>4DQ3JSAlO3<XZp}oj1e%z>zfwL?gY&=Zx3j+(0RWHPt06m3_hBvd}a9FGgE=tzs#ECwk7UssY)~xVT{@-UM}wo!pMvnF+?d#%*?8%fqnS6utrCop9Ot8xgRbQ>;7cKCEIjmog1;!DX4L(tl>I!JoQO1x6Yip<??Fxtn^wB%f{fC|gxpfQgR9;K-YVtu6MtQIr-11a1+)6`Vd$Npf5(!3~)pxZM+7E@l#t1Nu5dOJ)CFQE$al3PQ)zhNZdK+I@|13t07s)g|`L+fPpb9i-1sfPD`SZGaGheVB;&I{r&yO0XAZu^tixh<@{14hI_C&!+f45O%a}za;9K8c{9lkCb|gtydVbWb36d66-DwoB|$|{2mR_0f>3e+k%dW6w_5fcQKS>ZB3f7e-#RlQ))rCx<TE?gsVNu!r7240WQ)){;9{EfZ_=ildb>3PqhNE4o1e1TJ@Lf^N%`ZBz*Q3picw}YLk#SA8u>?|2OPMmne~AwR`wP5-|ZvrqoLJV=BeARjH6dq#rh#bpR2j%SYOQAkB*Iloo1I^G~^J{lAHJwIZED9B^rA-lRlOv9bKiJ9dH{FK}TY3CpcRTCgJc<MHkOb&KF2bD{^o%&qQ-X93boH*_+Pq&5*Fy|^t~Wg?&^?TS3LVgu~D&_5K;QWdx82FanB`(BMOn;0jS2t7HE9@R@wg=+Xr<zRHh8<D#@HL_Duh4NpX8Z(u{I8QS~a&;N^wT%OOX`!Bqjn*yE)4Ya?3yhBtVNHem!)$fbMqMjET*MPEjBloMDurO2DiV#u!bU6FMY!ror$QrnEs+HljHE~}KOEfck2EgzT#slcUKSP^ZGZp5=@Z7pNc==RgWGtu4;|Q4q&yHSVWdd-Ty!r=R^{L;oR}!B;4hp7T8&s-nTM%5jbwV8j$?-oYjT2Kp`WU!Qz$KN7GC1>Or=6=0|7f5qrCS_O7b`K4e1wY1tCaNI}uKkEpRp1re%hDy><SWF+GQ*5F?=>QGM1n5mnsUDNiE=p*^^NA#v3{seCuLhV-XwmU4(u*(i)BwAT(!Z>}oo70SKzUd88OTa+9{qC-U4wJ$)jEy_DYOM5OLRb35AG^3UUSdkDYAIH?}iKqmXoV^T*3+h)je?+nEmX%fnRn@ZHl9d&iZV+$xR^dkCq*Jg5bJ2=I)zTigjSTpkD4)FWD(`#Ncg~4fPh`s!Y?+Fm)injQk?>}pMd5h;+6vzNhB@IB;yk8eH&(MchC#(-8v1ToFJ56A`>aOI&sqkd)Fjuyn2@J3{U3+nWz&pu%7Y<Sk6#-mXk?PsKAI+WECR+Y_I<nze*x9+#!YB;Iyff6z^pI~%o>gt4D8aa0AIQlAB5q@s(36NclL+9>M-9r<L(Bi<>X1n<ynYD!?<GFphCiNmhJ?iOl2!>Ml5Y+HyEBZZ6&HQV6j);0h{gmO%Eg`*zVFSnr0XNaqCKD!rna?Xm#iGw#qE(fIfO|48USwDKR}nY=TS#Y&Rj_xE-Ys2yM#;KB<A+-b)5JSwTNNxL;1x1%JSYfY{PQU!pmo5Kzfj3UFY7oN=NSx@|Mg`%jr&0#Kn_u#kv`Z;#W{X&({q<VyU{WE-MNf(diuS=v@i3q<fq-I7m|ZCa5-Cai9(9N8YvW<~nwC`V>qWl4lP;09P6jhc*hC5j%Q>F41VXsY5mgygSBq5P#Fg}l=7!5$)cM9W0}99Rt9Bj;(t+gJZRQvc~(Vxt^7FD@;OY1-}HfpK_9oU>OKnhGwBt6VC|t60%HS@PCPJ{Jx#{!L6$!6;_~fZ!wYyoA?`P)?C$YIF?R2pwkLP%56Yeyb3Yr}jF`4^TQ+_*15Co)N=V*>|N|BZBSJObEGEd?GEOS!-f&Fpy<*!X*vr>wt<f8cN3^F&P$~8b^upG_Kmhkz(M_IT(X$zHvx;DCxhm!&4;8(ex2cD*?qde~TO12f5pepKPe$26>iyYK8UQix+na<(3cHSTl5HD4~tkUgRYGXHjlYsYk-Io^}8Ld~i7zap_Y<)Q8w^9tKhR^0_cH^*|~>KA(^0!t3+wEx5V*nOX_e)fagb2n>AnTNl13&(KLBc<|?mrEpw%(N`glVZbKN*bNXD&UJ-xhDf4TB6RsTiF5dzk6JkbV(4_G??F#OT$E_|+2#rEn{+(Hd&)M4*~r(8&}qa3f{kRd9S7ZD0H<A)lqNAq1@N@*c6g_+RYkClWZp0uP@5qNI&pMr-b!zg=w=)^u1i)jJa2c!TR~h0VW0tN95BL-)o9;5Kdd8963WR^SOW)->wnrxZuR``jn_I>2_&8h2^qM;rXB&jhw|iEeuDZDiC;U@2m?<wzhsHjXsV6FB&$k;AgH2h*DK2(Bqon!=<OLGguYU@HUR!7iSG+i>?`j>3+gR~x2W#TrRadjXYL*&vZu+hIE*G&KhgFR`lAv5=r3v)!951wh0$e*{uz!C_eeRSrEcnh)Hv-@j_N&$C(5|4Cc09y9)|)w7h5r!6qiJV{un((9#{@4ueP#OQli`=9WLsM0g~Z##7ryrP81hgRMQ@ZA(i|cl@s}RG(-sbh&A7b-=cdg|8aL?;t$<-#o;*?jwBplPRj}`H$+JY+Anq`$;hq|f4{w0WfE681bWwNifxX_or7&Ia8?V6O085AgFcWzrW8Qo2_~lzMgj<Bw)@Wm!U+N65iRzs`yJE+QC0k22i!pOkULuL_`C+=t8;+jO!mmxLpi<B{6RW&h$P6u9_}xp%o@X<TJRaxRsJy-^O)1+F8)SS3X(O5gdHh}O{f@zg@vAhEJ9LE6fD5iM8PZIQO-gs&j<$K>$8z{lr)b|=yJm`cW#J;K9IMW-uzrpSV-?ZvlW*&c_~7t;M03&l%Zk*DW|c$MF^LeHf_4F5U8ICG2?S9RTsgm(3w_ivtbxUdjj73or)lILkpAyX3x?_F=0JqUKz&~Ms#*nD7*7ieR7C;xfw5ZcPd?ZO;XNx<BgqFBZ@5Pi9dY0^4u@JysM-eyObQtTM@D(7;}2z8s^ZZ&G3mfG1>gTe541npH-l6?H#aB5)N~isfOlz&JJeQ6Bxpk`-E;>K7>?f0eOk}X$&v!L5i8SnHuD=Db=JOC=n4O)q<V05f3moYE4o|f_J+)26PFB?onvVijtla+hX(hqvQH4neNS?(JKp|uIls7?DLm6FLxf6T?f;|GjU;!c!;-f8GU@e<=0xkWCVK81Ln$cHiCu8se<G;%8qI9nxE40JN?$Ui?hwRgdK1)gHf8zblWl&Gw#?}!VUv;>f?%}aG6pgFN29<J6(QAA!+iaMa#KG!yZCE*WBRmP<xvpiY?B((>w9b-$NXV&*j)2+5UDle_NB#=w>%|rr)sGi6ny*Qs$(S5&7Y6S$Tl!Mq9Y%vJ5N54RZ~#yv0XCB%jUUy&059Yj<E@KQL!b&;LlGOj`;#@fW=yai+&=gx@5#h*5AyP^zDKCQ1?vDwl5X!Mw{1@_S0{`7pF2k--hiZuHZY)O)1xdHTLy{6~1GR)0tM=;|aAxdZnS`A*TiY2iX=hy_{8p<u3^YGb!!;Y1>>(%2Zfh6x_xzcSxh4icXc!8u&NP^lK>ph`_a=ONjyK;>?8-8Gb+Zl*)rC?o0)NFR%r`sNZ4cDpp`@LbHmR;I21daOo-6lYv#xSl?2ui&%2@ot>@xBGljMkMzAgU#ndjn)HAK%n3k<M;?;=YTLpF>TS*#kgB!6hzin1e=S2s2U)lH^Giu5o3=8=`o)y068PB-}oN!pc6sUj-Pa%--S#!S{#pS>evG3iz$~!WS@#I+-pS_4WX-1OlP|3C`c2|>R4lo{EQr5=}MQ56{Xoyp(4mCEt9hFiUwz$d78^6*^SYW3cv=#k@?Lav-BaH#6SNw^pv1Lw7*9s+nK}WM}uNt9zwG5M7hWW^<extoZ9yzHB=LJcM(SZPO|8W3y)wuvUb;1U<B68#WM(OX5o((TUIk5M%uFnaE6&7LLSQLs!F`M*G=_pZAk$ElS^8Z=8TxXq{jez|A0+UpCd5c-`Ge7xIny5XflIVDT6{4jdHqZ-T|XwK1Pu@mzumWy$iij9I0NR`sdA!N&`=OZ|11pY=%`+RAog$CQkZbaaB5Bge+k^`T%@2dQ9#=@t3R;QIkshtwZPy21YoRi=FiaLq6#!zQ-~y3fQ{dM28j9CiTc=I=Vm`nC!pPbr8gXAqPZL79z(*b+(O>18CpbibwQmI5o-ehId+#GATQzK#_?`;zMjqkwuEXy6>dYd?$u_NG*!Lh4VaF;r8l#R_X*P=Sz&!GDR7Jd}YMy>SI*wBzQkspxdssHz6Z4@Cdk1EsAbxo+x}*$xrsTA|~g+AqfKY5z*Qo;>3gKoFBU)?Y#G9;xKMM3Oo?|m>!ZXAcvZX0DOQoIU+CKGQ!m&Z6{`bu9%+At&W9(t{AT%zfdMt;Wt_B10#s@T{gq{PQA##`MSh=*O^6LBDkktF>B`)2wHDCRauS{)0}$HvX>qVh2B0o2Xa|Kf1p6EI}+qMI#ZXn3GOq_E!m$sB%sgc26Dz7DG%N;@?a5*J5OdJ*%o^G8I#;h{-CH*JiguDtRMPpZ?>#(9fS(T1ElU_Ogk(~kCdr^6E#G+CV~ViDuw`10-Z3^Jh@q*RDo&;Ruq+G{x^S-jCPu_@i88K#Dbm!<LB&zY>f8hk#vMel_?QA7Yy%}6+E9HKOyTH(5rMy<<&r+_U>E+)u%yQcz;8z0U+$ah)}MR>^1l+DrI}x_XiTo{|a6KUO<dTnHHeK5RNeu=A;9*4FGd(u^{{xHblQZE>d&iPtZOaqu}@~G82X3GetoVgXR<PoJ!M)>Jra!Wm<Y1vWx{ZZ=wx$Y&kJCgTmdvV!{P8tPgr-N}dv%1l{Wq3qeM8`XozVw9R8$o5a|N(1YzQBjAA8C+8a~u0Bji17%5a3I3*84F8|iIMXZyW1&!fzp#=Gk^i^|Pm**Gl!k^Dr5%b6vUiKG67Mp7p1~wDy37oBrM{PiegBC+h@3|t7~D|G@`dbJY#1W;5|{Bx%w9DLegX0@S^xm7IC-%;OEMG95b=-(z}gjasn9(v|J?%EuKv+26&R8m=eC*TX7vZ9KE$|4?I==spow5{88ny5bJDJb{tmwgT9E4bA@o{s4Vs0|kKx;TbzP-pwAC<}uwiVAQ}Qj%>xHLM1EMW~AXHL}1H1#ZrHRo!0o}{xZRsSqJ*%nen<=GE7Gzc&M7~jtFz>p?+3+I>=~E>J2=4MxN5XEP|Kcb8>_O@O!r?}%g#S~pW}!Ls@c^`g>zXOyZ?;pHw{37bGEkNW>HudH;?pqc0p?uRsr8J4-%`Hq3QutZB+-165)_ANn7?;uKkuKUt-S)0S1P_afRhG1(TZy7QpG4g86AG$aZ-Z*GGiC;G&Sf7#uTeXcwKqjboR;5wkdA5@nu?IoajsFOn8H+?Iz}xcZt-!4@>fglA$KN>9#hj9t+sF6EOXo%2~3k=yeFwTZ$<@R_u$yBd58!sd+#A(OsJ*A=Ca60&>8M{?t;vZ3zjX$3L;e^MOzJ6kQV`sR-F%(GE?}ECl7c0kC|O9gtcN;^6dnUxM0T{0h6l8PEww&zdnKlx?e)mTCm#0TbPXsBGe4GKZV<n>HM_*5A)B#&IwKyT(g7J5pgiEesR67tWq+Z)-YK;22RIz`_P&MLnc~p93qx<NPtEAG3=8M-bq=<t1I2<J-4qdSti$sPKc)nJEt%>k|;|<U2#u2zqS(Og#)KA8a1%V4}gHd*1rb*%Z+_-^7*urW$lfQx*rHsR2zd?x$KEu9WCutl2qAn37&YWLW>w4VDsH`4$4Pp*L_4P!h;>1pr?7M61rRPEf{cfu$1y!cIa*auKltIOho2pb&dVq$SK|SxG~6401w!WMwxG3z*T!ASJqShT!Nfw&^GD-q|4)Gh`skFJuOGn@grqlVh8!zqm1R`Yb>2)SkSAae<%9Tm{aKigKlg-N3R*R`fjiO3}jPnk-Vm4ckwvQ6Q3Nge%twrD}~Ghvmnd3xuj2%%Lba+Wp73p(Q=dvV-P>wmt`R56f#_z&gcLI5@ajIZAoYJmsXC9Xjdn+64p);3c(7^$&!b5^gZ^S&vH=%(LBZdL^2$+(&-mN0LCm-8yQUsT5YFetG?t##bk(B_1gq#OefA-MU+n+{J*7O_oYpqI!1Y-Xd@?mZ#i)JL7wq9b}xX6~HN76{ALVOZEF2+%O)Ol&9YZtNp;>eiCgNLYtpe%N%j~NMu|@N2ZmAD>05KPvzyxrU09-bfPY_dmf2HGilceT>hhhtT3@lsded+b4Q24`Jt(vnBYh-FySSrLN%>0o@}k5jyctSAr}?o_z=-_DR7)v16on0H70q8#8k%CSgrqqO*FDSi{Uww6IkkK1I?@-T4xat9_<>*#V3~!7%q#8X~B}*MsLDnQtm!)I%{6=__Vmx#WpO}l2dZZY|eVHb$DIrxt4>|tp#-r*)eD`O(nK;XGc^+%T;7>M~MWxLLTw*m2U*(=|x8ZnT_ZafvjJ2k|5nMx}%wgeDD-J6G-gz-q2#OZh&*BibFp7-C*rLo;A}OQFcRQLFE4A@*2UthDu!av?ZVG?DYBT$V(7_N56eu=J?9>JpdAv#9Cn-0hFOMWrhx{z{w_503)H|SJ<0FpnjoV!WnByz+HnDT-K03yYBb#OaEG<O>VJ|QFWfW%&Ph5?O$6EtIu_+7s*{k%t$n`KKsP0`ScdOT&X=hLmQSvNe!n`bKw++KB4G}sr+8#l0Y~av9_%KAsUb&MO)m)c3!>PNzOoM!iUu!)t7a&iM2391VT@QR3lA)?P;b4=Da?VGqrXmcBHcFGJ-)Yas?S%*t)LgtSFL|TZ;z%y9zJTAiAO?j5PDFv4jUMqIf)q>DNbI$S+@~7b@}0_raceE;GN9e5@;>_dAU$KRdQ5JxA??0bnujB9TNHZ^rA!ye*JTshi#>EbGK)(1fqSgv{$BIE(8A*M;Nx)CtuxZ;UqaCO55#Km-*QN+OHp5*U>$SO?tgux=lihIq9tjepARfDLy;cQnT8Zn5mR&2I5mAaV&<4FMM9;bzAufeazLYEH;B?oJ-pwO{7GO*_Lay<BP~nzX&#<)7vMv61Y0{+pQf0fej9#xo#fhxXc?vJ{-DwQRQsl38U2@CQ^^bEeBRTj!Fxs|Ej3P)|$y>b4cuAI7h$cP@?hxU_~X+q``sa|tez6L_5c8C0<Rg7@z4_q<Onub;XOJG8cPf+udig1wPDy)@^sJKLi;w?6%ri0Hx~(b+07%85>@>c&hV=*~S6=TYfRJp@z<7FlCdxEDlW9RfqZm~6bG>TfYrbpl{p7icicyrvqMv(5N2$&KH6K+@Pxm1SvaY~LelIE_r>*va&P1iT33+`aGx2r1I$hO4yPAD9V!_K!d$ESGv%b=bqG9f?|Ai5%-3w|N7YZ``X8VlhNkEFYm8jBmMCEa$zAWmaDT(wCusdC80;&VKVTUw~Lbb&%0U*47Pe<#_;^;-aZR+RtOhG%W<i0ZZ5ba(M-CF@fetlBz{jT*RmqGMBfZ@X=$zuClE4=xtFIScuqNeMDorv&X2^%bX}Hh-oUeZ8=q|uJsgVu-&$Q(dHQIrJ9?n34Tf2`+Pv5mY%cPZ?0%F7BY{(qv?y)yI5w8qym4-0<5v4^VXhAR-aQM0-%1~+SQYw86z#4FHO8hvk2W`l-%YcGx1^(T3K`<>}HZ8B<X%BZ!GHN+@sp2DY?Z|EFn)qqT*7;%;WtJ>)WJuEf3C_Du4l&b|g2R3+xKMIH(v$#A&@*w8?ptQYWi=v&rSKc7?zti7>8ux(RnYnFRRfU@*{q98nJ>xZv)EHO)+=&0c9J{BwwOxOQxn%H=RB$noo=RM$Gu%+%58;92AVqZ)kOc~qRMMIVKRB(oQN4hH8***U37kFf7^Rr;--w2zE+yYrV=m$Hr^16D6wccd?f0q8r>t=F4d4~vCYv1FYEX5~J@Qaxf1O@1h@sNOtXEdY6S8eR#5clhE8?o9I<9UDbN=4(NmsVX&=tAp1X2+G2L5fqYDB$vxjkK%Gr2*}<TQRV<DRgP<EtWkl|59VK9rw>~`LC~6FoUEnxb=Lq2CL%mSY?zW*nv<LqnhCF(>}A{pF<+#YGM~aZxII0NC05ftm8sROHasySzC@YBHB44oDpzuBspHz?jP)U|zUAWfH$e56VEo}?AIyjjlKZkIWSUvMTQB17Ht5K@pf<NxGOkP<ehGZ(qPsV-X;sn9%F$NG-pb985EtyvKd|O%2-V4;QHZCAJH+H$WerTEn}-o()KSA}m-Q6IAww*ca6rMUfIWS&n!Ng#vP-&qxT5WvO%j47T}M*=gvm@wTyU>}j%4#?+(5_JJu^bVDbj31PV@m=Z`P5WFj!x?jZIz|4;%#G-IY1VJRJ#%pY>n_W$mLV8B^{pqPFXgBMg8Fp|Osnw~4yVW_|7;4sx-vWat2SXi1_*=ngo+beEJD_C9-)^0N=@$wDsgIb|cAg)M*G5HJ^M10t1pr|Zm@ckg`kipT;E$}r^@E`&@2z<i2I7qGf9qIUq+j!5ybGX6GY3aNa0BnWeocNtl8PoFL5>MeBGN}ln@ypv3l>R;$vk17%ezBH#K(}KCC^hdmsr$fZTT_3*B4NoU#(F4t{;yN|xe-VJ7B5UGDl0Y~Fbv1NAEb5Q<WuI8?K-3%e8q|@6T}3Y@f-+Q*sN=-y-^Bm3%$87UVYkwby`C)*PX=2+wIu+>%NUk&^cwRBta`8t3CsZrK$Zg5*Ut;zG=ebn+eG+70$Xd5dpeutS3|@MP*YW;N2(&hiaD9>!6AOa3B-rHVyPcHY+tt%*MBVP)MmO31g}sGn#WK#x(pkm&KdcZY92YI%y8L2o1`qt*UXwhQc+J=y#Os_U4k`wT#?5Mf-G`W(QEBUhGvWnw9M%nr@lbt(@f|L*77WLPh8{JPLOZPI;7Is?cJNhxy~rkr=O(aHJd&&DNJp@+(^!7sO47<OusyU{9ue%&8+o+H!h8wdLkeSXSh9a89+NF&zJJ@V3k{^uCNRekRvXVl>>#MJvxA(Wv~yQ&)m?$l07$Iqz?f~1*sh#U`q-LIk0XWn7z{acEo;z>2&Xkh)Bd(m0iOyfC1?N$^ps&GpGTn#}HOa6ycG}-9QsIjK-Sj0vU5UOtp20;9J~<0twJ6+YjT)XMbbeffE{I)eD{xMf<QY63Iv!+Gl_jarlgM=G3-<#ju(1fk_1@uxKbEf~|rF5ql6Bk1w*KQVdi*Q1pDlOz^|5R6-VQkO`qgr{l00E<!;AR;$&$cc|Cs7MbcZh1i9Ur3rI1l8O&95F|hV4ftK;0B6CSOwHi+MgO5pY7wcMNeCa+Yp}$apOxesUi31`PlPD}0SFWqK?EM`1_5r2?06L4A-qZ|votgGg^Oc&*wzOkk8~mm@xT!@sB59Y-XEb%IKuG1r5TKczIZdI+0PUqN{-!oNUfE5!iX>?^GjGx&Z|_OXfIo!&S}K5U``$BfozE7gDh@AanY6#61>v^4Pbz3()H}n2R>x&(mkgv(RF6d_3LwKg^t<}->0J>4<=}gbHD*C43Uc`YHtU!>=I$0D~zw+%G}w6i*&+>J3N{dsM$EvFIa&BLG%YG7>Y=5oxj<9h9}}|OoS`Q95SI{8JQA^)ItXoE{A4#A&fi(PuO%JnGtnRK>;?5$2AZbpqHsXvIAv61S-4?A~*`e@4d`4JOIZ05gtAc8R!HD0}yBlqap*vq`_=nsUaK)09fDw0S__=&jF4=q@jUhZ|1Q2-u{-@7ZTg$rYQ5jn<M?qbMLnX7lI-Mt{D+^;K&>PI^r6Q?hK>_+sgud*(T;^e2GVd3VtjEyQ@qXg4XIY&!o46M+8ZDUVq}_(2<L<fq`i~fzvqLz{E{Z*9nzRbX%}OMHu4?5wkiG%I{_idDHI}f2JOkhsl50KA@)J$OLH-Rb+4A9P#m;K!-@7^Mr8@NMn%}hSBLl0v}Sx^Ya}~T5-^(C2Wp4J**KTXModMjJX`0nHshx6hgX#-k1q04}64i9ieAwo}KE2q>dQJBEk{6VX}!Jj)6u(g?<9(mIIuE{EH_+G`)U{FDd6iI#-j3hn%C<E@tCe6DOpn_2&uVkRzt<kPVHf_~U^Ls1$blMUVLSqp@_9hPs#`umC^uWUnfViXpM~A~ytzn4X2ZkS!}^tXg|7*(+T0a8O8$ViO-=5=0IQB@Ue*I?s!w`m&{BVjgm7{n}}olpa}nYWNWc65N6s_62qzcvwM4#Hx94CPr@yw!7<g;=lD7iNo}XCj^5S9K2wG{T&}1VNX^|Wx4bchS8zS;0SA$Z#ohv4PHG?H=|1vh9-Mq@frsY0*5a`kQ4d5iq*G-sRKvNs0vfgf|*8iq>{_s$^6@vff^lZ90S$zz=m-c()y^mCYXh(I=k#aI+|xaH<J8_Tt37#BnjFD6QhSF)wJX&YP`ZBu?ZOmYYuZBM}(kc>?;orho7n_CSV8*jY+r6f}A}~PV^{WITiG5<jevW)f(!1F~|3eMY7DFDux%;y_I08E7uH2G!-tW7YPf8HHh4cQRC99^=J20v9B1bV+lhhJQyN6QmwS$6eM~O9$+0o`#kC=h{Gu3tQH~`JC+pxP3~tb!b~ISn)Q`KV1zDa;eZ7m!>se13gOSqxP4DTlTMi3ml2VP)krxb6LO>)Pq0I^fCdDIyyp=k^N>W`&-TbjG@+CTai&o|(;gu1MDOK@xZDxhJXV-=qexIv#H_M|!i1GZVW2mR8LJz?g8p{;PK5J16!tiFI`&ts*3aBxyA}?5onT`|h+UBcy3$HeP~so4oRxbb!Rjubbf;sgU<MIMz`Y;6@fg?RB!qh{AqX2^8~S3=hpPF{Ae7I?!6Rmb!YT4k>wwGffh~wP=2u8#lZbF_nY}=nkzqxAYLSLc#WbYD(e;>B8vKC}3d3^p5DQ-$$HL^IDfj4uIpN{HidvJ<N=ZkcMr#2wj!*p{krC-1&s0j9U(hXHTWDD5DQKZCbi+;rLp5GZFnrg1p7`r19m-2G_hXd^ZdKJYr$)#XR3Uupc?`+^nhSr<lo#@v5K{v=qK?BTCW4!l;WGy)5XD?Ov5QP5R7spyFwb0kX&s{wenlaSw-nI`!_?4cE@L%R@tAlF>)ALMVwdO@Y%WZ~Azq02Wm*aGT_Q5?gd1TI$AqGV&VgzKF|%!JpkpBYEZH2>>F50X!l|{WT!eow5((Q9vO<Ntqn3qg3W7^`ZP7fW9I%KVSwg}S37-=}L3Za2k>xWI!LWpqVvK`5m3en@gvA)X%G0jqfe#);_9C(zsu(dUceoP~C_YCVAxOc#ZnV?*HdE<&RYs(;$s`&qODyEZj$JLtjK#Rc;LO-2C{7v=>FCNZI&Jk3nvxI=!F32C){&sT#zQ$3RYGco3p=9x#QC5-f_AJ9@gNe#Y`h=Th-%^}_QEWhSH5e`P`jSX3wke2O+==mBRFGADo;pI>>;SuMV$X!Mq<QvaHee@l0P(sU2+lXH<Ii%CgIaHRYm?HOpM8>q-;&h>j41c!~qBvh00-Qng@Dn05T6WVaU_a3?$>I7#5ep<0ug08HmUbkN^Mx1ONb(4c*rq1{gG8)gBK2T9JSQN5B+XxhKt?Zz>uvN;Qi=F|!>&!tenzZ8{BWW|*P@+`=1?Qv&la<>3frkPIH!LW~AZ3MeBnqLQrj!`qrnmMNAflhB65Km+p>!xF8Si*9`hwK1g*%uYbuh_DOa1zhVB`?}~9#oxP>bO<<zLFqiT*7IUld~!8rGjIS%Ckq8pF0)l2J4^zG;7~&Oa>%_YYgV}i4{>pb&Qh*}xl(-9w#czC%#CJw3Txm{Z&7)VQ!KE70qJ1swMsPat`Ma_v#%Bri()j>iXo6A0{Acop32lcvJ5TP5ARH@?*$mH65U#|W5etwU<u2C!A_U#uyFO-SsS9g04w2n^>B#OPxN+zAIX#PrBO=E+a#k<D_q+WK#$DOc__Q%1YUQUYsr|AUKi1d9^JsmW3ZZt^9OEIf_#|4n8<`C41ijRb;$VPvIpi1js<fVGyK<!)`YlZz|U0y!$Q0kK{<h`<Z(9UQOxh>z2INOuckOyScT<arkwKXYja2n&vIyt(d;=2s?0VlU#_3`fMLP>yPB7pC_XTuF9k(J8g23@X~~mdxre!ZDm_uf7>zizuET~4J}{>mDA7xgg$p?RSyQ%6i8>h@*`>Fz&tq5|VEvq5XQgzX_Vxps_gvI9T4mZb!_ALEe4@%nZ_Ka_QAO6M4a<m7p3(u@OF0q3T>pPE^wZT?lSMXqV+OiUA|B^V);)*Ft&v7yR~%hbx4C5G#&6}Vpas7~zCT}v0wya6zNs5;^0&JDfb||yEDcr=SZ;i2nmsk4kntO<OpT$&Ip4wX<_GsNG=lMdRs24jNzxnW{G%-%0bxP?ytTOev`=V=5a);2al9HA3dpw$I3DZU=M5x<s%xr7V_Re8n@3*TNcb5*z(RE>)fIv>zyFU&>nLBnP)zyoL5`|-zhbsP5;kHpXBZF`5#0wv?c+UB==0^P2s7udvssGCL2iV^pK>)?3y2T5WED*P8{m;L_~*^<`JjZe1Li{=Vju(dcF^W;t`vQNjqb%OvcnLx<!lNX`(GD8!=P1oVucqXrkHtgXy@~gBKCo-FoPKIli_c>7=|Cfn>lh969@NdrSOCf1sUZ;yP$`3xQC!&FWblss;R?=B2E@<KJp7t;t7W55${9#CmTjH-Z$0e%~KEpIQ7p1P>7O#BrQNMuR!_abPno5-Rt3LMh}Ni9AE%UUbliML_P?}F)JQ$qb3^m*;9uq=pmjDi~&esWj&Z-9e=J-Si{ST2!eZ9u~_cI1uwK9sR#3!D8K6!eitaMHDqt<SM+lV(oimz<oCA@Cc0S3jSX(vhQB*>E+#1Zmkc%LEAxVP6sjhEv?hvqN&5IpQbtxjRyb*crI=rp6cZ%x>6V~;uyt=-6FBjDB-48sz({Uq|1cS=7UZwM7e=uU+SGR+NFtVb2zvK!Ry>JL(?+1OQ{}*eq_OzqpaT(!W$|vqyE`nLi{1bM7TuP2!RQ^XB$R%u%(z^|eDr=dX3a~_6IjbJm5L|5rV4mKGcbwfKvr>nBZUDgh5=z2CO_bw)%Z0zdER(E?2tzF={MVn$)?tH4=<>{uwP#Y_FAH7i#su_n8`eyb7}t<WOM1#1V8H~8;Z2gjG-JEM(Lhb{kMhTeME59rj+aoUgFup*!@oAHtj+|3V)-IB>zIo?(sUMp?Ck(D|+bIwxDFCB_t$uim@>>>3bC?Ms4w`lAx>?mP}-!j^jAr4_*<}PLL=;+6y2R*Cu&=phPCYpk89LTG5V0b)=|v80eVxCs0qt&<-5Hg+LD@k|xv{z+kn~By*2BDDr56%CO(tQI3K*=E{Th5O6{hhYCUu6ST+#uD38R|0MtAn)rf>j6JB?*Nvt}2h?VUFIKc(Y?Rgb7$0--E>wV)24Ab=0H;iw{=PUpbi<1*@QmQuq#HZ11`di(@($09)nB8=KdC=#WmHoBU#rQ-A}3C^A&$E!`qps2{Wc-4lg7FVfyC%1PsGDPfi4IqaPzO=bIkkXp+*yJQ2BBofLiG~2zpk#o;Xv(>Q!H%L_dt_JKSYQ*G2Wu%yaU`d-x6X1A?K#Y`<+)fzUH07}aqZ;9+S;wN%`YeNEk}=N#6jG?L;yX3++lg7397QA$L*Lj3e*<%PNJ@siS%&ef*VOH^HF27L#;JuLv|LVZnS-hBo_JhVs|?+f%pp-)7BUo;gV=mIc4LhoIsmm_aE>8bRV>mF3~c~j_>VT){5;M0mKN)qm^f$M(z9tKIidMR-5275s<0xIufQk~01%~g_Q0jgdQRcD#rK97xtJ0KK*WFUV>R=-mC4p$o8pi>nDc_A2-9@*h~mHpw_zJ`zTt=69aN{=StWb38B2EXObjFZcx!kQPu^aH>A=pGH+w?c2ZcNo;?>P;8!Bkd}QH&G8EQf;u6YRFI{jK+_Ujz)x@^+TELkRLRVqD-rE6SzZd>R!1z-|Rs}>m0)DeD{4tp<g*gkfgrVhu$xa*-=$f1?j5)@EVZsP<ac9J9zLi_y`BYh163ftGij56}p<NN&iVcK2mPT=2B=ud@8?ODU~v;gXI=@g7px?v4f-25%qCtcgKCBINLpcx64zEHTpMqW|#1vyp;uW_Y4xj=J;I(XlJ$oaT>0}WPqFb)!aF@pOLn&FI<F+j6%Tm#7Cm&7;LWb-;pr@DesOS`A<sT_!iWC>3|62PIIm4u}{Q^kmu7d6UUO1Fsiks&6jxyR{^1~eJM<z!TaXhf=zaBJ@hFlTUS3`g<L)A;{a<4+t<a%(&hN#6=<8D7be048P!qW(DY%o9CINNku$AoYi^7^8la+yS$x<d+U#m=8@-0akog`|#EB!14i6sgv!-6-?OZzCrh*zMsz&c^xXb5Lb$cA4nWKFCsUoX?ygH!1JACoZPYE70S(y6%zr%`B^(>~{yOH9PU{U7!XpR!lNClWnuo)wu4=Q5?T929|oMH7v*mKAC_Tbk4bo~5mGj)S=gt*W#(uUlLsD4#>Zky*?C}k(MU269w5yZK@G!=L`V#2yM2&b8rh4F}2c|G(&@>Z*e(HQmD_bQb~xl!!-bMA7Ak}5UbG(W!O5Yo=rT#v14GnW!pVM#JA+sI+QM(76x5WgR>#)y&N__W%60%~wc^pDV!aMTziWwh3owTyTxtWy~l2r}8x{~%?qSO5J&5WlLciKBK7Hf|I8SpuizCl2=$s5FY0o23hQTv<Y89)qss1!3g>&x=yzGJpS;w4h27luNB&QS~Y%HO9pnCbsmmWBXht!T0^6oK1drWUo&=S~OEhV#K;il-;Ti(;}C#)4ZTG!#Sm3O+cJub+g0ysAw*B)&M$~?krWhf>etKnJ*kpG%m-v7Fpb;755<9#25VyAfa+nD$2L$&=wXe=9%=2tGsibH4-^#3Jc-<?Cp7c7e87;dGNS!@=8<|eH%2VF#?#_!B|tCm8vHk^6dX*azAMyLBWjP+^}Ee5qMv!>_+<j9SfzJHm7|I2zT|V#~?=lFbN#j=uRuh#DopPr<y)uDVCF9?eF7p{EuFHUn#l2T|FSE0YCCxXucUbRtJiah|7avgvt}Y9Hj8>fjFzyy;H!)fHnrvQ1ShsJ3GZ1@eteF`iGgvDDIYMTYM}yn-~xwhlQF0)}!Gy3~EHaYBatKgv!##zd?7bt*0B{|LRTkBNTG|(?Nwr%AN>Z!1w?HCkTSfV++EXE;t_&Tf}(}r*vh|syqfk%Co^?t8PFb-*#IZ9Byv<1(sKkA5|FA1yF!v>tgOOfqoC{RBB%YMEvCUSVy`F88w_7+0(AV80eqQPniIzUM#F%ucbip83@q>{KV7F8!`Yru=Xp<9E<k?dytAMf&gfbs!9(8t|Zjq<{txu(?1}n+aX}7f_={x&a;8A`5crnOjv0}igasNY4z>Hm18}9hdMwgp2)1^s28UHcJ^(r&GiOr@V{nj^yiEK{cReX{q1qX?2%f9Ktq?IhU{QdTm96hKuM?hggKM*X=aDFTJ_nw;;DwR^gyE7mDG{yJYwkIp_wR;rQRSwc(8LT(RbxvtgF8VL_Alo)*z5BSmfSUq|V!U{f2e6o$kTkHV9sJcj20c>N<V!2A~v>8+Ym3yS{>^??bOO*5nHZHqX|H6;e&%*Ec#&oPf7aprr7EqvZu!glj+NkC+Yl{Vt^Vxblu^&2aOD_yTtf@LT~;*q)2`hvSGF(skj|nr_F#EtxKWz_QxXy=q5jZw5GJz9~G7LC_CtA)P@`Ja!&_PBN5f9^ovn?V8QnU;PeTk0@(vqemq^ST!OUG4v5hQcF;ZF4g(U06gpmbxyzGOjjgO5Sn7^V{=GD@APl}TmoYKaEKRoq70wrh!)QN;7uNRmtEH>4^TwLtsH(cu@ELESw0Nhmv#pDDw1L}2=~_kieOyax_st?coaV$n1{s-mo23cx-jU%iDqe>fc#O&p$tFoJB%{VVazYL__R)tXxE;JkDHOr{d82KS`Z|>&Fq;1#4!(u8i#(s==%;4d&JuXvNS4+w*TX@A@~gGmfd4P_hSl?8AyCvgFZ{x(i$)eh2a$B{nXHOfXF`glH_c@X*w7{c_S+eNd3PymT$eegj3I7zX4CT&HVyVR5Bna07eIhL?J@rIQIh{{)rBgiV*SWPXPGz{mjZ2lb7pFV@mHE(!*3TW(4peb?n}fbSue1v&+fMkXh7BA5p^br;-#aX+F^Emz41T0!pjS+iy(rE6$@1-joz<fe3m}F;3rYaZ5Ah3mA}nch_K7_=~M!%>VCG$(kANkt_@DaHn!?SI;Xk6XVx7PjcwH;|j3NXS7R$ChXrUS%DJ<d~yJTa&J&NiGLdlpnXn`Gw0_Ok+c9@q|GaWB>&p$B*B4V#6kQhlFcJEBjGPCDFs;fQZhMM2buL-R1bkbmVVfyOBaFaH}L7|WLjd=zw**gNVsZ01T0PN@kX1g&@Z!RgperjC=YCeSl#+7#{y?KaQ_tAwwQmC!?wh@v2TQr{ELM>qlcIwq{dTHInYKKCvmE@AhZl<l6(*ZMBUrRC1j5XC)%fb6P#tVKzlOfihGZ;HL7~&NLu}hzhH6J$7~F0?#WyPEZv3u@BFf5P&YPE>LLg_)FIvX{@vzh=N<j~j&dJ434Axr?%B!zTI0O=K-oU(-IPZI0eWg)lUntTHlQ>prrj!kwVM>6S}w5VuEI`ep(o;Xzdyuboj?Z25PxlarRFRPI*r7;*<UeC{_h***ptyT*W=Li)>IAS1>ZcwHmP4U_Y>+hPUzSOZGk^Zw|9N$k(GSy9a>v#-MANKa<j#3<)k|TtuC?w4x7ljbHj{(rZAbvfvOJFDN&rX0=Q{gRWv5b$HqRgg@)}^F0kXv@Y3{>0TPjZ$c!{gtVvSIFo*?ZI;2^z(tZnds2!u_=$-P<;?QvOPISoDh7-W-|BgQ%Z;8i%SIqfWg0kCzFA$tf0E(CZr#-RjF2K!~M7K_Xkj$)|EXKnK3~}I3b`)b6UX+Kj3Fp~~X*V7kHp=3*oVUPamf4F|UY!d*1$wi6rk!8`a`D&s;HX&RAkK`wF^Hq}kWSHlyapR0=a)VB@H@iezv@(*GljS_D$OHhWC9=Hx7W3#If35HDZqf*)hBsC{iJd1QVfco<DP;p-raZegaYD@nu_ox#dDOr@}|Ie)zlE3sK)GIZJ7duv)v}836x+dYf66Z&>%M-(7f;5us+>__Q5?mpTVJ8Ne=b}inQSJ^#xtdF{Aw3j>4c=Wqd7LYN1(m$~i{_sb>K*nlKQE4Xr;MS@FJI7>}u`Le=lY`$cJ#a^pa^f)Fgm;db#$fEn7e9SbIVT%3%g#>SJ%bGx-fvw(5O$}1Y>5q|m73|<TLn~m_142-4e6{q*%vmY7PH&WTv2f6}1KA(<C5qOFxNNcxx!MK@Ny`ZS(DyYzi;j>#UiER5$MdDI!l-)m~vp&1D&OUa$Kgkl846xcY*Q5z(b0=W(^lPIkx~u2DCe-~r;lTD9nsS=9H}v9=3%OhgRs*TLmE$uitG(XA2KrV_xJ)9J7-JCyKzzWjXZQ;buwumUe%Sw%hS`{xs!;e9jW+49GTD{Vnh}MQ3D=@gMb5qy?e5xSX$^<MEU0>tFxmLvP1E9QHqi!4sW-`3;+QB}ezJor#uOPS{ra^ALxao0`9q8AzjT}2=mM@cRr{g6_X>l9cQy5K!v}LBO{{>#J6{kW@~^x2zTlSM-AT9ql4Ljwr~HEFd=5B>EJiT+SwY9dVT)L0CVT5(gLC1KvB@UJ+rJ~Nz970(d<ep@7?#}d>0>}-ybXN{;+0mApNi}&Iys*;m3&)ak1u#KL->!VqsYvvt0N=ioYoVlJ@OldRx@$d3n~Zqa+$T61(&F7OHTV*h^n@kOdEEZb^Wn8Uc@E43wFcfQIX9Io!mte!d%vLKqH&XQC0zJZ<MU>P}p(CBJe9{)I)H@l!FMKe!#Z+z@@d2S=j5@PUVf$lL9jRTP__-m<SY7+NUwneScOMXm(SP^jDu&ai7BK>&(BiZ4^Z*%{epFP4S3W02o53QlR^Ie_$9|yUgE-oj_52%HIx7KJhEo!+y&2QlEzfC3voVD|SssO0kic&p;GE>e^K^)5c{=-K$^YNTR;tZKBV2xMML<YoYsi2w&zxwSia+!_g@eFcG+5Lr$l`#TBzeOdoEp(gtOG^zXurx9{<a|EtU1Wnuy_U6G2=@R#T$V-22xlY8ZG>k{M}EAxv_>^}|k8A;2DH*}QPd98hCd)X+9u?|Bh^hXBFu%@!;K$+aOzfObqP%w#9t?!y=+(K}#?UDljLe99>63@B)to);Qgp=D8TVF#<S7lZ|EG+PaOM}k6?8||Z4Z3`k22{3IzZ_$4N;$H4>du-kx1Uk^W#<`yq9m{Jy+mZ6S?d(yDsWl~<%%`+(E?MvW;qb!#)V{1;zj;;0qGM^^A4p`a!Kg3R|Umi9Ffj>LZfSb6*s8ZZm!as-LjuUd}$d>qAMqak5mL1B@2Wb$aK@R?zTwK>G@hs1->u>D&Pw<*)H<9{^TaJBTjIYn1m%qEc&_lXpKy+K)pH~hBb~cssc7|5g5^R($HKgSHgeW3-#wm0&QP4ReTp?R}V5k7qfo%vFH5pYQq?Xh~7rj3}HBlLb&a6pv?o4fX_=rSUPx@WK&!C3JM}tNzH>LkPhUFRwIKKc~UBfA9NM;R%1eaJuT6j_48>3*3w`BcHKiwyx^Yv8kl_Y#e(#d-Fc`p@m%-!uTkM8%IQo1JR7v_V7>J~4T`qy`I;=lD(sm)#yjea?=q$K+teck>(j_dt1kedj*VZ|M4gPSA45Z;=;;3^!8U)k5ZdyGA2^<s6>-BD+z2?(`W$Tt{Rww`meC#lk?Mt3Sze#)6AlU5RLBiVjEWSg;AtP$6s3F^PI)M-B42Yq6ELam-YGNOs<jTh=X_?|l)=-3y^>e<!y=}wgIkW<Ouy~&lfq4=ui-D-=-!E>;4E>kRL}EpkMVf~(X#HZz%F83x7a}Ed3O6#+wX@kfGZGXxXrGLnoCVRGq~b|?Q>&k;cNA%49KV*PqEbFkl+Z46iI{)m#qb2%CFISK-foKt@w+WfJS#D<M}s98zIiPf|t0GF1&hX3$G(UC(PQ=lAvsh4-{)lwA0(V_*iBFWgGK%05}|P0-Y>xaFqrn1Zm{EhvHbaqqL*Dhv`jI8@Ha6?fGwNv-`?mCleJ}{Fq(VQ&v9ePN3D8O*)?y5n;AaU{|4=TDx+nVJD~fC}j;hY=xYNe^yI#wNR!k5{8Fis##oBIee8i_RV8u^1Oy?w2*XNz8G5j2+;5<={Jx25>$bYU}0XOg3EYlE#H5T1pW!9K)v7T1$iL=)c@eqDyg#5ofnhP7JQhp^FG$fIY9^~>!d8@QiEAq5b*v&jkh-$LZIRYg2`z_v<H@eL8jpE1Z$%0nTvihK3|?|i#js^c%n4<;7x5?>iY?uwL7x=3GKS=GU<%r4wbgfdKC)QXqVS@9>Tn5R=afzRTXko?2pEYJDQVBSb!-}f0I?47f*f4(ygss4QnHP9Dh~_{>4G^oXEF^_bcE<zGCiP4VI_x_L`Q=<H0Qwx^vPER&qRg-{1BZCZ<AuyE)r--fA=1=v)e?VXnC098@0=e&sLJ&Q`O%F8++~%w?cA!I8(;E=4$&a7?SzIqb|q^;ziY(=Tu|DIg7$r(1+4OSqc5?sB*&z3oQUW`^cyUYyV`VGk_QYCSC92N7UvtueMmXfaXoT#Ij>y4H{NFiXK76B)m2nVV;wdhb)E%6-8G*tUpKDX>HikhWZE`%^K<iz@D4@Y`<WQq|b-Q7RJjvzw1HZmklPf=4x+{im)8EN=jGbsZ}I9l}{r^{-EUr;!?!(`au?w2__SI+k_)N*tC6>5oHvlD=DWMZiIMHzMA`QOg&bp%f~ZZ^SWGCE)L8{$fPO+u=Ud>~tANo;<+1kN01k5FXyi@o=id=)<SICDl*RdhIrR;mXexc5{4xL7J$5R;>1s6{GXB*PxwsWeNIYDyj%tUFTmHWFIJaSr#2Y$|?&VGZQ@$Sx38cu6Xg|xMIWhY)*^u(MxLM8HFT^F6<;w=nc&fX)W==ROdnpM`4K^05JnRv+%#^ET0Mc@sd^6ls`S@mR85cS>*Md$l9i*Nyee3-md*DOStL7uQKS?xGhQ_02)S(9J!jM1dZm4JIu3ghpPk6Tna1udw>@VZWIN~7fAz5C;^&!I20<t@F*Sg>vuCyp|10Ge{}vq`>XyEK;;0TNV1!@67tszw=Rny2n9s}2r&UQ0Y3ql%Ny%3gs?~*w&}Q7*d}3^U_eU3KncTsnrJvnWZ{&jQm$SF?SiCC<#CC1WK|xcb*_Y*N)=KxW`PkELQ6t1Q@+b2v7T*$G$b1pj^;suXds+qRPZu-31~nrOrTr*8fcsu3M6Fmf0~P}*|xKB?SR<?#l^=*#mC3T2L~FOCP7C)!{Hdj^+ppOR_{OGPX`bt)I$k}1<QuUg~Tone+$dv8?C_^7tK<JBdK{zHzfOf`>D-_<DpPtzPxm`_boln+;-1hp1rxYm*Vcda^l}}?z!SG?zJ$H8BrH|uiIRH$5rQEe6|ty*LFMecjDT-Ub`@RAv3Rj<i-8$mF&)r``wJ3{J#C)iixk8>esoRnNRaCMOD1k?Y-}H-{pJ1eTepXxbC?76s|o1mr{`z8?nLqV!z|n-KqDz{1eZ+7CJ;Mq;v~W-uqPtRu$*ozs=9i%e39?O8df>pna?)8m4a-{cb(;bM?>9vE<R&(+_cBW3%-&+wG-YYRycmR$^=Ek%fUwCSx1h=hd;m>{duH8tcCN1q6XaLYnm8Q{lpj!AT5GWkLfe(inuYSPW#cvEW**{`lW1=iGRG|2twA5lFs}@NpIcstNS}xKIk&JT&Sq?DfulLN>qW?VEXu6>F`q9BLj~ta~?8MLVj!Hfp3SJd&~qfMM~F_7X8G+}F<d+qdDYJ`A3c%82n%G$o%F;%FB|QG_7|kuD>fDneWhGms8M1dF6i#u9aiGHFFBlZi4D5oSh-*h{sV$sZXX&(T>?ch~75u4cAYJOG|n&abRHO_^%)0lV5tL~vbIm*#^A&%>PlclXDuf5JhAS!67e`;MwaLv5tmTz5>|o7Cx~&4xo&MhJAEj>2>jDzqp}1S^Ly5oV(|7hgBI^<F22O~i+f;5=|1!pcL5>T#O2TQ9rJ_TJQ#Dz=CnOGl)F5FHVf&Q*zYYE(#|OaP3OHlrT7nUxlaM<sboHZwf~CBx7&TT?|DGMI;laiEV%LXMq67sr%bAv8(6DJ5tGG4nDRJNc7itC>T&PUWKe=r}>0$a|eG&>trzN4J~Wj90m*r1Z$wZOzuKn4oxykWHp2((t9Ob;Ml{8f}YhH~H>dJ?hZ-bxva5sS20F@#eR#?{d2;OS{#XW~{;1D=VsJYXDhrxHb|L2qY*jC}=zzO$bDhQhJquTM_RnO1In-PXmrHn<!;^QZmRimS(aF6-p$e5c5bOHlblPk(j_(aFL)wg2OC!AmZ?iJfJAB5*5pG2hn|Lfmkk_$wtZzNs^uP10X0P0whRaOd<<`IE7J%glbPR6R|7dhzui2n3jr)S3L$aXwsya)en~@N<d>q-&CB8Xh5Ql2?s_;`lUmY4n&A<9xNOe1<1|@l1{WCNs{6?!&E_)C5jG2Q39nR%7Wn_Ma#bUpBAoq0^uYk{_Zxjt+!uZXPjx@=h~_l1t<>SDz|s)KH@*;N?wn-PM2fn=VDiG?eoih{_gF=N^}{EIn#PIFVp&_@9(8@a~6>m7lMcd3J~o&n=|!wCGO*|EEV|_YbNr0^35b+9$?sWuP@IJjTd!co_j7{Ojw+sd8mK69Jv>s>biUPM($s|cz+iiTw+NgrgFPl-L9M;jLN7awW}soKmY@B02mmL$^%k?Jd0u!4CCel)FFtL8yZPRGD;*cghCVvkpPlP0SH6@3I>Et0Ol2PT;A#mvNs}xvK4nE&UQd)1+}(@&{<x6vpXd}X$1?Ioo}vj3*2X>!tLe!b<=Tw>bWQjft}n({}+HJlanz6WY7PVw{<95hy{_%qbry?dO{pi0)54wG=#-b(Ig=h9{a{OATkv(?pwd@7&|?a6C8S3>y%mO(ge3c<Q3En(NxeAL24J&-rcOXMcV*xa1py{7}9qF-l>u8rQP7FVLia8NM58wlG~f3^w9(&!gaq2$za*Qy2F=(F&63pS;@1C?w&MkguFt2dIT5DdZSd=HM$2i(T2H~W)(DW;<}kttl_J3mtaz=0SxT66x;N)5U~jGT|;z?0HIB?=9=oOusKJYz5O4r6QJTb!912@NL(Zq#c3P#Tj~Z!`BXu<g$eHJFmj>2*VJ4`UN&!Mf<dsxhHQyb7Vi8*$dp|YnrzqkG{I6KpBLWYk{9~E+W<R9emlhZYN(&an7CSdRAsva5q<s^<N++u_^C~-G%?jH<ow1i{$Zd({1u4Ir2Zg&Y?U#O?+rm438uA^^!?{KW@gYe3z)Fbn<c(Q4~ljBb9*<PlbFqJgW?r3WFy4(&fQ^?#fS=pDg9an++Mm_yNdq2M7Nt(`o2!uFF2lNJz0^~!Vi0elbd8OBs%495AK?i@eLm~ZdxB+A*wH4VU<?PX8sAV`gmdCm0ouyk*E)+?f7N-+ImpC2+p>gtuUrx=;=~gObRgqRtY)4$|ACai}#IZnTf}FvJHfDCqYozdXa^06zSUSVbe*DoQ<zT>M&4VePd+KNg>2iJhr(?7`iW`Rew7Hnqc8D)t_htS`3vFJnfknj#7vVa`g=1#&SfzK4FiF=9S^<V}o7nytP6`(W1l3{fL(>-#+UKfc+2}VnWy=v5!w+4v1cq@Q4r<@uEjLwGC*SLQ2UA)s?<WQwX0J$|>KL<sMmE%kZRFh2?$Y#{i-@F`0rdVxKoZ$x%-2^5vsfoxT0Im77?QCro5RrfKwk%6q4jM{Rt5H}77n52Hn!T98?Y<EIm;(#iF)O)xa`W?~*&aQs~(wjc^fJnHslgxxiNbIhJEb}`s3_%Ues{0^wSSgU@AVc2gnFy@{4;UYi*fRtKPW!mW2ds-kh0SbH3K06(_9O7P8hAu^AxMd}du?9d{F78QQQIPG3F|$trF5}d(XeGDUvQ`kGQ6OI&6ul$PUOP}_n6mI>E63-1TBQY<FF0no=7J`?O79J?24uGat@SDSg6m(?7pn1l)7R1hFrDFNQ4T;#aK*wwa-_w=sjjalNv-`=T40z2QWqwf+WUe-=Y=4?q}8e7ziJu6xztLpZgW%$5Gm4u;jtLa2ZD%(dXeg!I2ZB}&jl%ETMI@m-b9^+rGllmZ#fq+`LJn)D;dli<!AtgB`DKqZ6Yo0ns0$-T!I2aX9nB;xHJ;HVzpY%KwQi5QJ1Hj2eK_eDUtyum;Sa{3UpC*)Y9f~u$@iNe=lg_DMCqs>UaVo=(g9gyqUmGTOA{2#g3IH{`U;6%mLX3brajVe>9P>=+R?2k_9o6u~^Nr?w;Oj;SvbkYJ~@XR-3*)?$hB&gW+Q``!lw`NQUOc96oRa8YvydU>fF<ePqd2*nlDUyRUO{_$QS)0k-+_!^1o@(;3JO+*c&ea)>LjeA33dKA=5ArXE3Hyas%Q_PZz)5*@9H*nU$sRx1N{x+n5ag1=>3Gr`ZJv~X?IocIlYbvGD`5Kv09^cTWZrA1srddHNVARuR%bRl_=W&Ix7_%Tf7FlrkjXmuf-lUE)%9E0<dEAGth<E~nH;>}z2nCLyEtz$Wf0@l1bltZ|k6+9rx|KrG|#B;1epsl6>G$6!JY=;sEEVXP^ovir{_|)>B<%)e7_){L2THcBll4;8_F##~eIkA+1siE4FxL+SH;+@n5Ic(@)7_`}kMa<_<$Fme~2@LuaJqzir`kr`@CJQiw$FB;ri)f>I<C-r5r<$kt1(BDxV{M|6Af)8(7*OQemAn;428<qX%-vPG0;dNqz@9%V3z8ZNDmy1h!iT`QAjs7y><<b;WuKN}v%<2(Nk|Lwt#$lJ*Zl{W{L_j=|5kK@vHD^>%I<Z}%m(taOP3sogK{M}OnuGPAr|vpoT;uOcNjqh(FB4C(TQhO)1FUq)zu>Mx>yAA?4h)CB&i|t>6z7Bwvb1yl)=XCZnu#4?3+IYDe^m4$RVFPsgLRmye7ITVHVGI(UQ{<KH}piNI>ZmS!p4CLfqmfD5Njj04<Yd$(4k1U(h4C1fk*>Dh68v7dsAJ;GFM4ATYx2&;+KLaUdLATCqZkZ!uPA2B+&_Rf2UHk2UoWhY1V2a3lsB?xM#&h>0NB64$`-B|=8|!_FLvG9}6|l8PT`Msl@4jDlu)k3fEaoH(}3UxiVMLd=tYRZ1c{W)ElEPeWj9jUOUo+vehC0rs%CY(anqeZ*aLlF;xd4r)^Hitu=igss?~x-grQU?*NQt|#t5b7PPk5W~wRyJ?6?#wQeET!5K%fZ>F#WD*$Q{`O_|w>BpK<pgkiTHxjMU4_umGADm!$QND8aF#jmy*PrH@(iv+gEmj%MbX<`Di(Di2Vw|dufL|9Dhpp+Xk^AkYhJ{~p))8iTbVQ=WH^D8Z(U~4g|AkfnLtvFKsmo3-Q-vRvuwxt>?sR38<zFiaXr8IE$cBjfCa&VfzdH%4A&}}As>ZMqKoB|vPE%S91Lf2lpIyuAHD{=e(MYubiW-{o(T?-6q6=f2?e5WV1{wvK$TK)q$2^X6emKV+IqPCo?v5Q8$tR$M2R>EJ%P$Fyv4?ZFL<-M+X;6D8BmQP0*0%bb^s*+j}hixaly4p3z2Cs|IKo~gudah1(zFvb9&0i@f4>nxmX~)6lSO>j65<tqZ@?+b9p?8@7M!_)FbP=jy^~(am|fy`Nly;@PFYO*>ztKN`AoXumBJ$ofQe_@VA(HOw%BKeZV}jgf#{Ve&-CcU5o3I?YLHH$@YNJjEct6HtJ+6)Z|$jBd{!YS@JITPgB?%y+TeQLV-ecoe)bE@muoaavGY%Q(8~<O)2cg#HK^gyF6+ars5S(Ji=;?&PDmNxeAJ9?uxz0k@nH?+(_snku>KIUL(%Fwrla$kT>^?F*@LoO?fc^MYI6B1X9Z<N7j343}~(-s0=a6`$x1Ib=5^RSPgN6z+*<-cCEf3D!EP3<3O+i7?4;thQKHGMxY1^0pF4YT;&RZ5sBI3ne0jfAHH&w*9n|3v`|*QK{g^-X%~=U7t$nmIE{sC9?_az=(IsObsIlf3sWFC59MSM+p1p`p3Iuo8=~OWh4-p64s!oH3&w2~0rg+js4_Y4+3@~<)F|zxQ3CGD{zP(kYSPcSs@FB4rTx#MRWicLz<LQG0DfCI2D*ee*ym!0Yvc0b_%Be*r3HLVZ7<?^HgHW|>zBHxIxjvrIJ2zQnmvF%Ir@VxqLnF2J$?MnmQ)H=o8cq|q|KX;1}CK$Nzjyyj(cRIJPNz+c<}j9axUDO7`;vaiXr?rPxygIy-XzRq**Td=MfM>s3((9EccBR1w?{!|5LnlwWvgtky^2j@9=+cKKKh~p>y%?Nzqt|9GA~so(vN^XikpM2%~Tx2l#1P4&YMWRI+l8>JtLEnZGQk@Sa0gNn(XN=q(9^&X2PoYFZOS-q{MiV{i1E#(EV-QRgWj#s`SJ6Z1=Up{e4g1|Io_kDf}ygO54d1+<hyc@{+Fr^#J%C_EmBGZV!+2V1sgPjo~}{!r)#DITE&3f4_GTVr61S+5eljnf5P>m*>aI4j78f;fAQj;jm^{X?A(VEBmxMj;;~Bn1AcLX6PNf;!k&_6K&2uvZqf@enNEnfrhFC5-wVpu%AXS3)}&RtCOZsOCiEqp-4}s*}HnFM;m(^rW>e+3_SZen6m6W^JJjhcH^Jv#-873@_ZoGfF)2$(^iZdu|m$`X+Jd9DjHK2V2FvF31N@J)}uk_~H<}n{zE<L-&6m1M@C&Ub~~_r9|pm6rahVXu%jT@SCb{BYhNjzeB!VAsv`pBSQsM69Ew|I3y)Qia)76#1FwYF}Q;b!kjk05g~Lzqe9#{icy7q-?buu`C9#*^I&z@+s{$fcpF29cwiwXQ~)LBWt#ILe7TK;wB;Z<d1#=Bj&Btfyy~-nNrB?X*+B`r9r<#M95`D{lXTKp)D9$%%MQ?2Nkd?HYHZ59?48ACsVZlPm1Ecak#I8~D-|zb2S8=P0<gKXGEB_R2~SY!+9%2R1&AzK+-L-}S`6qzY%KzMr?X7KdgAui3SF;;fOFw&fz?<4c%ATUU}w0{%zyOfz#<EDU9PRct4NF*=Eun-!mHY21q)#5IYD(h9dY0t9{iEn$NkrAZ=1y4jqTTz&<jsXRs|2e0yNWTE(`3=3mu=5&-!B?uJfL;o7-CTG@M&ow&egSTF%&=K+CokP%|l1QKZrdsSQd;!JQU!3}LSelidTf6nflyDl2~d{Xtd4hw10M`}l(FFA)Y2yZo@cKd_fpL=dc#m5J4zTH<Kd-_KB!w^q(xiFI$gMTdbM@CQy8eZl?($0=93AWdQdHp0#kx<sesIpra~4Z$nY4}1|iytcwAh*|58!HSmh*%CJ~g??o#JO2Ws3!L*V<kASS5PIZB-9u?vI~rF^FZOk#ZyorZ8Z=XsX9&bwaWh^-Re$j_;DOEpWj*Acu{uV^8o%xf>LJSQ6#hW7I3;K}p${T>))`n33z6t`_x2dfmURpau9>2g)<YQ3(7810&Wd2DGO20TsK<dDs-S-jq<LKe(BX9K@A26#H~vm@^ie8(kLk>xqBFa5#a2N#K&dEV<m`zOOI{#z2n)Doe*Th!0Y9Fy`r_fXwwr&-T>t9MXc|_S2i}<|n&<+e?oOco<V~ymok{0MxdHFMoL?P`l*wl+H&ZFw9%deezYxVIo25$P0+@l&yUu(3RA6^tIMcnZ(1q`S>c0LP5teV98=L?NM$hlEP#m&g@Utz1X(yW1k+tss$AqR))LrmEJfc#{^A}Os<mO3#Jw}dAq3aTHuQIvsD#sJYFUK^k%~iR*H`luj%o~OKe`7KG{yG4lvbMV86U_Jm;o(^kBTh<CT1R2f_O4jFv7=R7u~mQFgwYket6+Tf)~GPxJwTe1h{zLnH%Bh{v_$^#xl(tGXU!f~8wy^UdQNEz4l7tfA`8R^lGT}3yGk9jmq#}4hy`q(-qJ)rB1^*-V_oAJ9Yr9_Dkd5V=6@xXW%+guhlrmII?hXuA_GSId+NMReU*6=9>(3x#`5jB;!sg7n!B18B^p(%azHxnk*S8F6z!!cQ=|96uf~}4l|Bz0lfE;2IvH<3A+UK~+|4Pi73-N?=j3l2W)1Gzv*`<ehaE|)0NNW0d2=Z0{ZwZ`>xG(oVQBn{_KeLfQAbA8s!X&(Q&rw)-I@uF>?HowzfXJfL&RcBdAZWxVrIKtkW;I|Cavhent;oLb~zO9`glj+L<sYH6xutclq*JlRu758?iq6wZ+6XBq0)?t5AuH^^Y6~U$v+v<lO+Z_cB?JU5OheQh@U9Y)8Rxy!I#lO!oLgcVPeD*wm)K(Gtc?N6LlYZU_nQ=*NLeEfpAybw%>@EOn)n1rLIrKnLpeem_2kl(fC!B*;a;3@PnA&A&_ldu^^uO^Sv(Op^#jvvN9Jg6hP)^fyPe_jNbL3eFtUpCZD(dNxa+El}orc3L`~zylL3n{mcNrW(en<T9-&sXSUxlw8JU1_7PCs#-9=3lwnpg>Bt5h=!Ch=gfsW~R|$P_UKMo5oT+e@uu7eu<0@hy;g>sU(oI5JP-^|UvON?pI{(CrS6dRnt6@q<Z#m0CsGkRsuTXlDY26}pBrj6qIxnvgfxwtF24v=}WF41WToK#C|0gHsIR9IQ7+{6V3Z?9uDkRra4;a07^g{jN%WTo%S_Le$Qe43W9XdH71$Ea4I%R)t&pJmMO6_uOj4F{q5MAR5v&sU<|2>ZVqlafg3@{>UPk9id*zYgIXRxy;+jQtn_!?M?qxYM>?++rL#<Hss-t>PyCuE&}NUqCE(c!sHN{`oe5kZUyLK&n1NHSEXNQ8zoB0gdI?nibwL3%fWkoyMso*22>?lLe)mZNu&Mj<uaZ`-)O@0k`e4#?yRI%8`5;x(sQOUJy1JVu8aIS9flb`^Hqm|kPZ38@;S@Y(dVm}Kav7#ohS?6Rn;chpOY#s3+hc%hu4C=W+|rzIkV;REM&9W@_8c@=o4Kt-a~O3;NX&7u33KtCIMTCNq3iyKe!EO{>|MlDWigAhHgn1_lejkukEwFW%~?+7eT8`hKo!Q*$7ZGEQ=3?Gj;YUgb>gZY$W?7V`Aw42@ma3($IIjk&c41be9t#Hxzj~l%x?{hNF0C8cwG>XZ|uBON-e4u*Fk+-4gEf^b5?o|uY*%!t%!YovXH(2kMo!N~%Nw*hOto>7W_Y9fmN(OjwbC(20o=M1m7Lu-2b`R$ezo#99)M5CbsbA_m?zCJ7s2Fb9fA#M}aj}M)RZ^+I8`zWsr<Z7Bjvh}u*kN{Gp`1WD_;WwR2H`sVSYXHt=<7)FlFHY$At^~=ghtSMfz2BToMm9Loy$X)al{U3fIuwI)A`GrYtHb5$#Te&8FvT5pRg&xvWHhD9!eUl4^CHDEQ9r3R`M-~2ymsSfzp_8x9sYBpbY;n4Q3HSq;oeF*L3T-qP;ge`xHqW5Mf`QEt%a3qMX*f&260Fs~$Ui#lv%UU^SnDv-&?Tz!{kzJ+$W6_YsBBQpx$|)~Bf?JX!q563je~9GNHbP}9ScYKhrJflpz2e;-MUm-WnNYBu*<PA%R3vpk&}yNSF;=YSJv%Z>z5d+Pl3JBWkmbhEi0IE$YMm1k^^9!~YTQEief^uHh9V<L4}M}t-Tx{k4yZe4(f78EDv&BH=qW0)w3np}i3+)Pr|+#R39$Qy~gH8b}bq^88eNHxMd8FqTTiHM45BBVN3F`cXgun7HEc$xBA4%WDs%Hrz`Ab~KBAj_GvFqtBF;og_}1GFC>j#Z_F*r5&+MYM%30=>@`U!Qcy;{QQ?Qd`mCHdCcT7(ea)Z=W1CT*P-JorT{obacjrQ+GVsk5iN&rGC6+tyh`tw$}G*va1Dth8wln&8bh{SvUJtEP1^2-gAeO-nK|19iQ>QIlacEW5bT2iV_?ZY#BM{a=%h~MwJurL$mP>JRCf*hOBw#r1&@`{?|-D;Eq3-*K5`Pl4Z2>4*;W)BY5DF4^2O<;3g+X??io5bQ7Ugvt?wfCG<YkjG*TDd1It=y>x!pk5p9R${ah3qiYc{&zKx63E7k~xtW*ldXO>-GKHLi(6|vId7#ue?-_;f6O{PyoD?aDQP5Y#jbq?sRtKz2_`I(Z@U(a?NP;p&RuOO%8KedF%s6R-8IME|OLjP{)nraMNg=JPcZzD&(5ug5P*)_VuQ)2V2gZB{nVb5;fJMDbI-ZuKl6MszXiou_M~t<lTvieNdgx62KT}eF&5jETqNJZofJ*WHw=hSJSH0}5E%kLt(mg1faxJix<9iY5r9wn0LD54Y-Bun$9b~mSo16rklA@vq0l*qng^@#8fTQe(ta6oAmeoeZ8?Yf*W!v^xEeI{#Bo!(CoU(ZhV?B?r2N1D>wgmTgVq%QQix*ZsI+=g$+HO=SHify>1?J2B8+J^psbSl2Sj#Xy@p#ILW|_|BS278%W0@Qy56862Am%J?ls7aB4<W7-9B|QMxg2l?W4m$Fab5}(8KaXk*MdcLLnuUfLbvcs78<*8)y_^nNAV!CQ0Ygm%-PJ>C)kd*Fsl!>#cZ4mpHhOQ0cS@ss+l0Lao%Xj@sWYpNpl9=*%~1e>G-q}34@8pm*rlLSZ^52toz-|iRV{kvSWu$l|JE!y}^|^+t~yMa*+@ih{k2bTDA$+zT!rK2Ew)GsHykU8CiVS3aEE&Nm<PiD8Oph`@1XO4B}wi>5xe;s~)1ANIi!2iX*QZGt!EA@0yn_6Dv_vKPXLR#5$TRDYpsKFe;P4JdA$-p1Mw7{0$HtmcZ;ZOjAS#4VsV?KJRhd<;ckdW+$_cv=|;V+Qr3g5z;*H&65Y2s26~s0E9ib+0D9xGO3!MCXOUpm#R-;m9JqywNMRW-{KGg+X@_XPK0$!j{Kz?*B)wYPpF!aaCno`kSHqL50hQ?L#J{#cHT9g+=o*{Z<w<xr&=f5S8~orOM8Hzln;-SpM|*2g`M^q!1!$vCTG8I^qnKvy6fh~9moU@blkOb^^*K2xpl>x+8D|Mi80u~d1ny?{Z5xV$Dv**L!b&CVCZ|Qa;(w`Hy)20EPWA;Cp4=<z);LCs>Bc`Ul@^+E`Z;4p~AQ{y3o_%JNgsxzUlMU)Z>5-mhdBbE}b_L8ajSrFE;-^2~*5dt0~lJTEkT=F1EtGI63{$AM7C!2R=5O1opS^eAw8yhG{`b2uCR^TC3dmlb9MXK7Rk}SR!;V4co!xRh4Av67Fznzk9m4m>M4GKi51qPgzFnycg%Wv{?q7pJ><`rF&kNeGY>QZw785yrBZxBC`n!ACp9~^t_b#eF)GMrV*U}422<r+C>n}L;Ra)9z#?811&k$%9fWH6!9JpBONk~8BTAD{f%&5UmQ@Pwet-a2KMGw2v=!DQ25ELSRd9RyqUrSn)1uf2^FCk8I&iJ|5>C2DvEggh@EK>Lq|}-e&Om?S2UJ0UFgf+d|=jyqbC#S<5pMTi;m_u!m;Z}&;~Y}J%{{6Q&w;jPgc?AlB1D27^Qk>*f9aI(}3<_NP21aZo$|_t=*Iwxx+=^AFOeWLE<9OV%UHlWl+(12P%Rd7~#1H#$A)X6LHF1e^_oV7zVRS&yt8~cOD}}vQZnu^@_>4&Lq&|VD<A)Opo1jX=~g?63fQm74Lv8f`s55cI@A;ms1KlkpTYm5*{%L-!&$Zx&@81J2fU5<iEZ}F%!kW=J9_8qsrtwme~zS0sMj(#Kw(5`ACltF@nasCtK6)63G>)>ovH>i+4TMQv%V6KB0K_XO@9PM&H^6#&9xO?ZzVmS`!?*_7Ai(U)7rB^elBD)Zw)IvZJD?wF|_AmKZ{-nYsp`Gm9_bU(UeYF3th=FTh1IL;wl|4fWS@0gw_+RI<LJ`@!!?WY=CuV+ItJ7qUs8juF`y7A>foD~+tQ<y`~S(C12bgapgM_W}-fNvSh|B{CvuP?<^@lw!$rBtcd<B@>7aWw9pmAVu6p%50x`Jj#81&oL<JXz5c(7NPx0;=pQ`X_VbY=5vk+W98OcV4U7*aGSu-xTlYmu0KC0I=7Nt=#x{#7NQh0JSMjIu^HS)5oSAw@HyxNG80aR*hAmtuYk-f;=0+Y^lyA(MgOi<<C^1PMu|LWJDx>K8xm1T8Ex=Q0mD|Kj346P>yOMnPgPprvI6a2LgUw=>x7fPXC^TcbnWS*j8}UUMF99JbNwY53cg<K$DYsH>y=1t!A;0!lMRl>GddXi7K=78mwgh8S1I-<4NXg^n<QS%hRE+_kcL61%djw}uz7oFH$W=pu`xCqnDXyV1PG@5ISDq2$-Dl(1)6<R_a6l)_S(EFXZ5tcw~1<ZVjd}8$4hb&K47?Y;sE2H<xqb7*MTN|4G5IB6qVo8Qk_HSP67ueJeyr(*D}jV^5v1Ym5s?lY+qj@Km`5a&8O%vtb|wc-m%xXeCw8_%Jo4IG+l!X!f`)(HEL69$12lsmvI2^{tu`QZU%>f0XZBbO#)?dcG5ss@+?Iz-QE1qH9YGmO;TiT8kR1Iphk*pCYVF0(m5`NQ(5xt2=t0s13nx2mZQxJ9n_Nr7QpTAagTF(w96&{VqXa?&Y6JLb1y-ADjOUxNM0_yrOnPH4$maWSK;RG<@U*fzHpmLD9rCj(idsz<V1wi^rX3;wZ_A`8uhdOf_!!-LAQCArs-O2+@f1%OwXG0U;L?0&^p=8dmU1@{%{dR8^W|&K#Wd;>f9A_Mm1DvYx><Us^ut@zJftFR`M&#yBqe|+0^^Fvs_<?LS^F^z-uSbA-v<BqE=c02goVXLybbRrL^QA<j(f@@zHQ7L1tmS4mg+xj&mi6+ILFlg9jBuqN!K;=4+>9<ULP9tu^G(nb04K_@~Y{z+e+?u>R+zOYEC_|Kts*nqU?_tKAOzwRT&&w~n&+csV{yYLRGZWWg0JhB>`F^VlUgrw*UH(vdwmrtqi+yj7EO?IRkshMt+1`@%#$$dg_E5-(5w4o3XE{ZXVzgFquP+_=vRk_*Vm{61r8pzML;isZvcM=_ndJsp8i2&Mn-cS9V5j6L~<8zGskDDRo8H>?#%=u*O0UDnnPN!BIEk{3<Ab@LZFR;4A=A*h(}NGw(?n^!Xf7C|XjI<X}<YmQ!C;59Fv)}Fk?$xSh&CxwpX6EXXvE=u@w1c;XCW}(96S__eG8Thw4Nzg*i<*XYU*_od2Xk3IAY8qB4UT%Dd@W7BmNNnleO!*w7WvUefqAN6YN$e1hD8e?SC0fE;e``_$!#KcOENrcLlj{}?Ndh{ilpa6;Z?-!8uRFx055UB&Pu~F{j^{fV9r(s?G7KcN`F%ev;h8U-20liatYM6DPuwL$N+~6MDI<5v6V3ns+#g=(0m}i!0aepB8e?s3A|_BoaFXXmME3<R6rdr4B7=8d=mIjG>7erxJIN(-lBa1Nc}MU)YTG)Cu`IK$eJp#-R##P&i=D+;PV72z^&)mfcbF5rOeC7t+G|<XSd}$Z@NbcpSX4wJ=_D~y3VmxDHwm{Sxh~gxwg9}}h$wX6g^^TXFipWsn4YxtsO027l0eTZbf0kaB-4DE7!xs_eTMN1{I2UBWG$N8RxvMet6X4g-*Cc-3ClDwp`)ii)WpOD_Sk%DtH0`=kj_bB7p*IBYk2Fr-ZBkpmu79!B6Z28ELyZbziGW?Swk4pToxz%Pgqe83oGkt;?1(P<xylNv{hO%-ktFdm}v<`lezjQP_#??7NnPekcjSAFaTl!X=}<o;w~wnu8fL|M><{P9y)D^9EUrle+PN1e5#CoDMS?L;}AZ8b&4?-FCb1`85?XqDB<x?nOG{5mzEa*^Sl22@URi^kmf(?a?Q5Q*NIJKtk9(neE;0&-242Y(rWbO@HY`GwSNuQE@Va1IIX2$1B0o2;1Ti0Zxq{&q6-05;Nd+Os6fC08$>72@efScaBFka{uCObs#wDVl5>uGaNM@B!1L4dnmk|fqIk_@!hu6GGv5sx1;bin5|dSPCFzap16#D#p^du~E7$f8?$}r6k;hJ_Q_U7Hvbbdz6~6t<j<aVpq0`aRv2Gl7UsS$EAJnFGyJPq0f!$=fc88n`2;9I>=P_GTPL=VuC)$Ub`)x_xDr|@Jc7MZQ{=%^DU}53)C0kEc*vllMgal{w?Eg4tdsjGpYfEEe2hHiBIt;VZVtKJ+#khUenvB;9QSZ|H_NU`DG$OCT@hrX2e5gBpGS4+q+$t1^r?Nb9;Xd*;D3O1TUAc=VmnKggsLSNi7iM?bT^BD-p-<YDt|qbT4RYUM%~9Krv^W;FT$1bA(Lf*SGcc593Pr>IE=j)uflG!&^5`(ne6vGN;{@FZxvB7CtCe-K5GtR@*W@);YSQ9GR^TNokf$Llv0`B*t#N{EYt$SF1!_=|%&eNz_BPwQ!XfFa@y}?Q_Sbc3?DRgIt9m#$*;JPHXENK*=Y3+YH1d1mU*hF@l}S%7{g8V=_;_)P8+dwe*c!gBD<~3A=?9ye#%6AYU~E-ZN6?}%s07Am%&wak=$y1TOQLyAV@QTc%<j8?=lVM^Fa`|W3?qsmMz#ne6*FoS5fm4gt77EXoCPEQ5flv?GGw?gu{FU4cH%Pp|A?Gr-+ubpIwh7{C4X(M&v`xAyU+>rncv-0Lx#+o4*%LQj34`>xR1Y7{6so5^Y32@fQ)3k2yBg3ru{+{CRtcO5S|tE%4+z2Wt|(bt$j3?G>Ot4sXhES<n=`qz3#&>O#5o1<<S%hOJrU-<Hf9|i)yx4SffXuo~_#Bj-zSIvMhZnvODya21dy;{hn<%neI87<6rAZVOTYJ#8=6jNbv>X*I`XY1R8cSp|}gRMdG!-<#n?1s2g3U5o2%v=rA}8_>@i<hSOm<+*{h=(d`kX9*Vm-aT(9uIMlw^Hb71!eZzr6!{IwPg0O{fCBmI0xx2L<M-GjLS{7UXlQb*uO|sJP8{uwtC~|Gd*VgGh%1RW!IO9XQ6C^&<>C-1hJE@LjJ50Anxm>urN-a(JSc}*Z(s%oM4|l2AE5)F2;J>7-RQ{p(y3d3gwN2YoDt$rosyMnbHie@&X*0L2x}i)Z_6Iao`aG1|_#D{SiLHIuXX;JKuZ>q0@5C{Z(d~y$)#-@J`kAP+>B=6HS}DaEtu!6Tm%fR&_WE~rR41Qs#w&WBNIA7LZjlFim8@lH`ZKvS1s#9!%%}pTPY4+ptAd>o)Iyb@0iGyAvOqVe55%RCBq<_-C{!Bla)}fPI^Q9xS9sh~@G5~@h-l;y?iV}}#O>GslSnou7@;Bp2@j6J<My;3KotZK9$KOglY;Q*-~-5VFf)kyTJX@*@k^omopi><%Joz>%^5SEb0O$=O8hn!*ro2OD{bXF+lGeJ9-6jYy>UZc)$o)~rBgH~gxxEhl}Z$Ok;>3~K$475&O>=4d1C}x86y$GuP;=AY_j4hBQJK<RL0FhZ`-x<t<PpCC7PC(3g!uIp;A=ltuk6kPPy^JLkE-+624U^o<g7jV}%~*k*)=nMw41f`>7RNpn+^YV_BB8w$|8yVcpHK(ftL69LTq=(^uxg_<e`hS@u{{HPw{3Zj32-nCMy`I4ar=*yl=@`n9v^$h*Iv9$<lqhO>}$ODoru5&HI*yf)iZjtu%}*e%5H-vR?Xyp5;_Ffw4+>5uE1R-)0JlqtOcL^u^1A_Rp12ne8n0FO8Clj*q55T%c$4MJxgi9te02jr|88dlaB|1<hnYQ2crZM`DTeAZ-^K2YA2(L(O6{a9Mv>4g`S&|gzQVaX<AsU%Hm-P&sJ!=sbB5^bJxzR1LM3GcKNax^V;N$dHUj;JKK*|`!>1hX&zAR-Zo1M+w@9F0O44irDMp$8OB4aQ33q;OybQxJq8A<iIBAOJ8B1PB0eo*<T@D8sqnL!ZD~Ph4ct<R(6LZ13;Nb46B_-zGk`Ln>7e<sH<>DDak73Sn+2M$23c%e=4B;yq^VA?6ur6T~dB!}%x8UD7TXGI5=AYDB|OsRRC_`-oa@W7!X9xd;vfi~G)=V9)c<#13aCxM@MwRKCg)&(g-gDp~n`-e#!BIfqkvHy6e@zTG%Im|4gxk)S@Df|)N^LidX?Tl(u`!K$mAt$1uH!r_2cB1DcjK>=y_%J2IV24rZSBgvnSsrVe0bKN@H&x;lRkG62gSt9-7^R2#aMRY^7RZYaxIk4Ukb0w=vImK29RL-^-8U;(!{Dw-{Q@D(3@meaB(C3Vo1Lip}X?~2>P9aG%?V~rgACUi+{ad1B)LuSQ7}}ZfCxEh4p8hR-Yj*&sasfnDy%H+vI(5KGOk%T7b+)&+bP%Ujfd|55C|}T5nckv{C2dO%iZoCr<6?58Eu+KXgME~%U~5S&KyA;}A7{q-6!6=E1lMPa+m%v5&A1|;$zjV3d#)mkNeq|~QtGQw5D-z>7uDXE4yaidxBKiUY;k`&z#r|-dtt$luov|%*I(qcdTvNz5cXa^SGbpo<6HhZPG^_v1A6@T2QJ-~QW?OVm9%j|B66O-@RQyVG8p%Y5WJrtJ#pGt0!bYd<_^tYPyXbLDgAxLEzqs^hY^o@GgRRLXW|!fdA3w>=sD?Qnk|GIV~4~b^0C(+Q=U*PEReyQbU41y5yS6?3olz^l89@(8A9gXk6mZ;_PS}pbg0-5p>D87!B52ci>-J7PlZW&TrULgBFKs%>~n3saDm@@{~l~Pxa#x{JkVRK9~-Btu(xML5}<Z#v{R0RMvF|}`MC-7yr78ynj@%^Z}y%%Q4CPi8EQ~60Q0Ca4yVJ5USSz6S9cOB{{zGPEE1GPk)EL`gtpxD5MUyuV)}U!%3e0(Q)1~zlSU4`)jllKhMiSx1RNH*FkuiQQ_58N&)GxfX1+m(qFe-Ke&eAjFs7;waTFH1RPItCI(<0_x*I#NxhYZVyNlDdxv0kAxQ9Zg2eq<i6u8C^zj1k@aB*xu{4vZf&R)`C&yod7ujk*b5VWM~q7-M9wMc$K3zYLnZSGBwAd^X#2|9ehw#A@85&%`4|M;ixc$0lb&_ux!LhyB@TJisMt7r`OUt%iLmwhV#v-)9Ph4v^l#g1Ujk+Yy!8{Xy(oav$mQJ6Wtpvv}7zhzpubS8JaP%_lUR!Wm@j6?8NuoG<V!79PZ-5*$0WZVpf2FTay!y-t~eOV|9pzak=*&<X7fz4;`9I&&afCN4!!b?;F#401GYG1(FHa@?i0cPgw<--=)z{v~T=N_l^KQ$mVR<48+Obk?LF$(-OYZB(_Hxk>uFwq><Nuh-%y|d|C?B4U2P*wm3N1zbc21U$Q!=fUYBf_NU0obtPw>UeS=5Dq#SA}|jPdPq98p}r)x+XYu!pma{LLE*G8yg(yHl<I>-sQ#WjlI0WNL2FdqdBoT^V9M3`|Z~NVlfad$*%y2E@%XIEqsNiQv4Tn4i#T05ye!D)#=i5<2VRYL*)j>#&?o>{JAn|o75&RwamE_gp4Tr1DGHr|NS=HSlegkq5Gxff<if5!d#8|*%)K7o2CnT9lxN=<-9gxW1t>o<|bt|RKwf`0=x-aeO&O^)-WGbiM=U^8JwK{4nlKH-;T5+EhBjv$S1KsXc~P@s6S|!&Jw{a(g0zqodg2hF_bKrlyaEldLpu2=hm6z2l*#bHBIW9iAt~RjtR8|23Y!$1HCo`gklM!w{*TaiZ9X|>oI8D8~_8i;Cd-Q1W`BrZ$Kl{a|}peuR{B>N@)pGQ7^L!Q;SVv0uyx@R}Zdi+hr_FOg{)=^}r<K(cYjlpjU5DK<8!xiwRblVi~~63Z1*r{AmTICZ5F7LA&fDl|`zGqUikP$Ti#2n+=mdiXcIS1IO3-;i-U6AFx`2w*6#{%iIyX3EohB><KCcohe;Bh_w0w5D4ErY97d+y`=Pz0zT16{Bb`US;qFC;GvPoA2ev;Ow<fOkw`xXA(brteNruWlh#KgHZPw}iue1~!&pQse>8gFPwqwO?a%f^hv*n60TOiI$fM=aZe1)Wd^-KH)c=)fGysaiYA|^`j!I+o|H%7ET#v}u7x<NiAV2s}o)7zKYqpvup@CLLl|{D=;zvM_*tF>5nS78eg)Ymz3t0^b%SIuGWP&O(tozBdU3%)mT4|DqfjyXLt8`2DU}@`7Z=o|%(ew4HWGpPa)$mhk)N2MoszR(5*i!5m9lvU0k!boxWtT%YPnaXAb`2I22E{+#mJxVAQ-Wq;XTkg!)c|H%eDP8W_g$dy%M|W8+a-alC47FRtSGu*ZdsHy-Z5Go7emY)Uxdg9wnsojczk6B>Lee`&=6*>8va{tH1<Q}&jXSYeQ+&N`$rSe-y|cL2z8d<iX`$}>}bp^=~qlcoX(klL2kH<fgZpNV6AbSfjXzrH^KvZu{l6`C<@gYX|*tnrvyrr)c{1@+(f=vH=}Dr!V;xj$(2zE4&I!7EaO%Rb`vmKd96s^fv03`I$us3o9buPw`9gOsa#K);9Bz_FcxX(oM!TBVHbm7BJOF?uPK?#c#ZhLL~$RcP#cEW1BRh_#TB}Qo9K_3WyW=I;ixTaVpu&pU(RP`;)`woh?;RVFW1$TwTr$ZG0a}{vs=5=1Mq5@yT3ZR>_2Fi9n|X~HHuaA(-&Ij#PJhqj-eI=>!Te2N&^xq4g;qv!d$4K0)NJWNgoeaML}sFWIJs?4dgExomL5c{3>C~Ne2m;vgS(OEO&^4Z^Ym&SFj($8O-v(gH0@KHIRHgAM9;oMxj|X`j->?f3SenjGsN2k4~lI1^2`$bJ<v^m9OHAe8C6OKvVrg7<m%5<e|n5D^C_#v;Nh~oSfcvn=0qtTnzNK-tQ2M`=u<BEx@{^7+$u0+$l2Qw(Wct-?jzeKXuzS<69+sr83hKxfzSdO|&>ZE?0<I2^y#yG8__4)1D^^59FE(H_AS}olND*ld(u>91SH}D5Jf*tU|R8XPEX;e7<JJ3}Dm<jhgbLSq80}8w4b3Fj17pT#)i!FnAtV87RCw5sGC(u$rIvUtb$kDhpd6s1a=aq3k0z6>zfQpsD>-qpF(XH<<550RbVcT;uUuRs~1IA|65>fbmrzPMj#Vt8Y-Xm`y;^QHAyf0XE29@la~boR}BC9<3AoxKZvc8Q5DS3L1X?R`yVyMd&V!i5Ef~zPJNki6e78rXqRrwb&SZqXw$XuXHK!C1YMBJme_)#I*XbM-r+BoZrS16$B<mY0Q9oMwL%wPqmIA@d1vja)DzAUw($;3?^jU#_{pHH_7ODs*ag?{P@8Fy_8o)iAjP9w1D*cJic1hQ`3McxIA8|ozm1dO@r{65X6<~W`pn{_b6MYzUG`@A(%3QaQ<zgjWdL1f~a_S%0gxO^@my}A5F{vvB#O|wS|=fl5dB+-!QdKa-w7hE(b|4;Uu`8<(mjS>`D6TLw@*%t9rVQoDeSf1w?Ok0^icUern2f7Y6_{z>qb(lmzPSg(y`CVya3{X~NIX1rthmGAUO1MlR>^HqR7A4;7A+%<{7BPA6`BT!V#wN$T-l)BNQ(eTl46LTy_lESg|Y)~CPW9qWoNQr<LXi5es1Gj0J0Zhtc`)7GVW@oaSU%00Lm3^uT)m$k*0uoI{_V>gHqjK_j<ZqQ?%0&#Yvqs}lkvqA4n?Lk5Y9>TbK=hS4)iS>WqNdT1N1$BcXo&f<g4OTU9RK%58CR4f}JbOQ)TwI+q=ZQihnRK<Nuvwe<-{#8ObjqC^7=zgUIA$$n@`4Ea=T^zn0+Q|YdP!8Em}$o#mPBZzNBRWWoCw6@A_+QFZ6f9B(>4QeCGXE#?VkZ9eA?%Jfm&L;iq+p=gzoP)9}E?eW(hneMlqx&MvW=`nhx{_EMV&!Enp1&gI-5}7K>Z+I5a_`DUQYwdwc_;)KSmC8s_Y=rapR#8CaQr@9V7MWQe|o-_05lo=<MasB0t>)z*^4gt6?X{Rt}`B14Rzi^ulh@-UdaQHBB?(dd}v3YzO{n|g}^d+EWq(4GCm#>Oa9oi(k`C-#@<d{Dy7eaX^CvNs~Z6%YsOYHY5j)2Vn9by9oyyK4`t79vv_Wv2AOaOYOH=2{3R9vA(d-;9@njl4(>d3XR%z+^AMfWsK)J*<oHefg^OTh>z-_qnS>FPWx^&g$_$z~n)X_umCIsk=3PpttSE!^3rDkC<WPrZ^f%b=!w~<PAC;eD)Tp3SyL+B=qWx-nfVk*`DoAteyhWi(%agrGKa{{+S<ELeBx3D^h;w<+LliR}~@j7k1VIIM}#Z6fBT<0P9Chd;?I@;}j?LTVbS@E%U^G%O4@#fxuW{@g4UR9*WvfY2|0D@ce>8PS#EG@4!w{czXZzz$<5X;~04n)Dl$7r|fpZ(r4n+Ym8P&f?Hf>0B*iX4znZv!j3D|TANv3=$&5>eOe;$OEK|PGM@q-Fk{}CTm~4Y!4t<Ess(Vfjy0~Ejv?@`6@0acs039bNy#<h?65!%PL5iDIjk;P&9*l)*agzJB0$g@a<)qa36GJK8e^=V0uv(i2Z@lpc$|Y7yhKMb@{gL}<($DAHr5#l*@7}Go4#Iar-nOKOoE8)0C{<1R_D{1CutNy(gvS~BjAd?Pah$;f%{8KfP*Q#1Ro{?pbq3n-0)?3BguH=h*qU%-$b*Q``iptv=JYGu~zg3(A$Hv@8!zJEFmxIoK>HUA3d*MEuMLLnjANdolcx2L^O#!A)$kr6JdyfN?0M5xfQoTQ#WK;!D6M$sE@W*OXM3r?TAvx)Udj*1LHU05vDWoD^a4vahr8PuCl6V{nU7-#DZfMKig~+z({lugCt46SaAX-pF7j~@PnO34H8H%a;BgrsY!8_E#Jr>0tKKE{6=Qky)y>nl0lAl0Bz^md6d;?2LB-c#l9C4z4H1~=J-My;jlLv=_<*inktEwyQRPW$Je70`lXE>>p5^MkIC4O!64_zZa~q2g5Y23M)F<1dax3j3@kR{OgG3^1TxpD(0l~RDar>izfi~pW0DILq?Vnh60mZ<##j*zKss^3{>dJY`H2XUJWJ-f?CurPSpQX?pW`Api(BxnROas3HB0Di@eBY;927S@)jHHaxS1hY;X-b*Qg?D_Jx#s}%`r?!WLsUCEH}ZM!qYLlcRj{NwN!B1LZGMzCYRM1NNnR<O)hQI-!^^<gKB=vdT5|Uu{E3^K-W^BbKHS%uCC%eZ(!d9(x*2(E}49gX@kjxeUsALEV|<Uvtl>e!Ccw2_!%bj4*AsbwT7#mb@FJjDL&eBzI&Srbql^0eCh}p?+;FVY~(giUDBSVxw=@&Gl^yE!v!35Qf?1)Lo`BbGDHf>Ae>4jv~0=$25`S8JdpV<JYxLu(H=o|Tyv<F0&N6_?KTku*wmgJ<&Hwtc^ffC`2EzB-xyx2WkSi3avIERJ++_nCR7rYJ`#0=q@ijdI%EN{41Yawtc&*P&+Qb0i`}h(LXw@e3W^@h>m;EqjG<Neg?_TNN+Y@CuR3HO)Z0(d;mPpD`KO@cUqb;xC8cFZ%yh3KX+AG~zV2iA**YL&ttR})@8qrT*#?8$rtQ6qM+Awa0B=zkr7hN1@s}DuK+<s=U;F;HkUyFUA9{flW!C9^gYyWgfaT}O;)Fo7VEv2l7r3o?CaG+$)=E+hjl#$w(Cv)|BW04HI7V1NbEJ7;^!70^1L%uTQ)>KMvBd4;w!`L%=#+?qw~Xn*k7iQW^JPA~2+Kc;jR`l@5FP`8cnE~G?{Z@i!<8%da@#GiIYsWc*)b_5B&!vC@IX+acFpcc+rofBRS_g_(;QzJMA6G44Rj>4Q(bIsU^DpbCqvjbWi}w%PPK{&qN&bB9nouUW+;ofYz@7#)X7OZRwnXkH|F10Potwrp89#VwWAciT&9OJm&Hx-R3I?|i2N8yxb(u#BAfIAy>iZQh*_tIJ`Ij+Eic<>BJ-_=N7eq14}I76Uoj5K5h^fqJg^rNNEtj-cFV1{prH;zqAiiH(4$<iA^PLOY(xfhVHXW)y6uLjWe!t}s~`a^ZveTEez8M&>IlmD5S>+1k3;TS$sHz4d%w8_eS^%uq&ah6x?1}Z@6gq=$4L>~!?FzUNQ`1Zsu~jZ?x{eIS&bz;bu>{~F;3weDpp3H<jhUVa{F5Z@(c4~bV#Ysb1;ja!bdA2yNHS^WJ0q0z6s11sXWKjouwUkt|6T9dQgi6LgC9ieYR&wb)A+}IaVp@F$#ubaiFssbfmUEU7*TaIjLt3{hDj}Kpdg9!ef6Zzj*0BCv#9cn{YCf7IWCsyz-2a1s*f<5R)-4xFq9T^G}DYn}RnGSzA#)B3I74H59E_Wu9@V;DU11T_mT=M7HHfTe}csWOIS|t=)wGM_0?>v=+xfNs0GWwZzT3xh!YiZ);dlv!}1QeZTt2=`wBSs2)J1uy`0SduZgYL$VotRm~%=iBndHXKS;onV8<j#sm#HSX@k4(XA%Pw!=JIa$M%C&TvZJ{=8EdfHD4vaSd07jJ|5%E#|estY|2zj}9vXP}TdI&ir$Be(MyoHu<v%NDOqg5_<k;@bmvB<9htVD#aD)kH&W_px8tfc<G^Pc@_lE-H0F>rPYT!dpO;ZT)**++I%8Pz6oe|=5Fw=by0EKF*NFAXSc(rby(Cw$4-}EoRr}B(O@`oz(AAP8MptEn0kOEV>Ljd8I^8yt>|LFmK}1PO^dL2q@)lIm!|E6OlCRI3hk9ZT*rMIvRw!#7!Y|j!@pLulSztT_8%OL>!{*?F^o`!yqSa$HSL$KQ=qQ)yI4ghudbsK$*yEL<|qk*^0!a)VVCHoXKZ%N!0~a64J@*N1<x{AA~NDcQ$vw^RIRWwSZ}XyzfVPITUnVU!CuS&#;6Qh7Ke#sAoD8>C40D=7Qbf%4~~P=kbQ7EyZ}rD2s7U!;90!<vt8F~&*veaLhV%gWSyl)BfnDrb(*k0uE|o>1_R#C_b<nJ-||~S9cptgkUeKVijDJ{>xqX$x(;$(#;!n^`N@4pP29Zk;dc_Tet;6gxuHc|5Qk~x@5qBHNWz20sU-_mRlECDFRvS1tMLHiHJg+k(DF85GvmY}pUYwyo*v~S$-Ml3jyL4MsD==Y?I=*VKKgjob}}S(sxL7-DuQ~+Uzy9Zw!~-Qbr*#~eM}um_BAvFvp9kWA2l6;yT^@#d>XQvP!b6{vk3%ufH(=h(@VPZnVY0<(e51{M>;^~U71C6fTEQEC|oar4p7!bRxmCQ5C;K3fq?v&f5}<O>l5(aAqJwZ_kGSo6o_g23I_`U%1`pwWs?I^>XT5+QCI;Np}6?lrX)4oeC?`FE{|%8*B)~E;?z$<N-^Z%(Pw3+N-uZZ%lLq*L5_3xb%+~>Zf?kcuO3>@WBY`_Rrkdr!#-1ya2V#W$=ec%x%Ql$22@8!$|&w(#lFDh`0WKZk%3ztr<Vb(0gVMcK9LPYRb75O=gaqszOC<aQEt(X_6O2T_fQq#wdQxOnevxJ!Q;rIqrT~xp4y*M<*Os=>P(94DcP>lT5AGp47b|?1A<Kmwfn7|X(!a3GM~*{Bi!sU=ceL+;+4AkygOiq^D@=Mbs8(sdak2;G#$GzdCr0|MmQvywVT02yM-G!g1h*S-{pVJ7@T!e9ncFl=g}A|vUmuGKCr9~LJd$1m=qXfR9<(&H{4yW)nff$$|xZs9q+aNMz)orn6JGPGcjLduf~cf8d=2IIgKo5jkPGy)BBRSNM4~U^c`pOI=K>$Kd$SB)(tz+Jp-~bzqeIVw%$y!^+r7!KPyvh{5yddHuBq6y+YSZf`mo|60do#difb6&DPmgQ9$N)l(F_o2~vd}U63=BWeWK}(yAYwd}Mu?vOgKYMn&wBOD{BWNm&fri6Y(3pT3Xk6I2)yI!(^l?q6fQ55g%!9oo^>lw4Bdp71dL`P);*J{1hW^9>hI<jJPa%tIiu6R@c&0{#rtqb5aWMj?J2zwhL7(~KO{^HJB9vuFs{x;BO4d!a;w8#|6&7S*4Ct_Z>6nfdI%tki(8%r;#2s3l;zd;g1=A7BwV_Yh^C;P@meqDw?I@Q8e2c;9&=<dtZK)o+|_gDzHvS1TO}|NY#|yXvqz8NVCSEDlv-4Hixy&hn{Xm<Mo-yhyKQQ|K+xa6YV%2Li3(NW=wz3@8L7THl$z{hj?a)hd(mr|Rrd4B_V$W#fKl9yTZ#ptO$X-}|$%8*pX*o%^y?ml&->Xqt*QLB!nPGKGZ_b_PO|Y)=j(^#e~k+oiR!`Ag7Ct%Db1z?!nN?XA=MC5M;Bmf|vo=}!V#I21+Q0LsT2YjaDDOtuVsVq7R$=_o;wv8%xdKGNwlFedU$lf0tEL+kp`<Vf?p!_(!P#(ikKR)ZWY(L5Pa<{D7!w+D)gD0}K|JPc2k5x3#3<Iz5q1&Es87rqumtfS2E5GFndU{Znc4K2bcCkm&8o4JghY@;TE4$zCSLD)+pr|GlAutv3cAd5|#cd)o^nG|x%WSZk0IOEeqWCKTUZCl4#`=7IrD#?)QoL0!@T}F+r`5u~xzZe6fdlIjQrf`m^QTZBYq`jGnbRiItHY$vAXtpi6KQss8<%ecDad{D`p*d7gJIMm0-a~VRADSbjZ#sH3=<ME7EK1Kt{HwcYzEEOzxLpq!izWc!&~!;lG%@Xp<|Vhw4~+_2PczS0&+q5xI!%rH^~37~rEy~*sqapIqc{t>kD;ntGwvWGaP4Yl;zu0ZnV#rsYedbs1rkqZkWVFWE!S+ACx=#t+eayVr&}Pf3F<*5NG4BRMXUD0I7si61=%V-Ob+!glHJtle^&rPPXW=g;3Cv1l7R8M=TJ#JiR=jx$2jjy#~|w=2z-}(&uKSun}xJn=g{ly8072jft5yBPYElDXo}P^@>K9Jp+@hAB%~~oC^ZP#^;q_}&$%K}si@Pmw!Y)V0{CEEg{D)6M*Igo0EkIgIyR(SPe&23a1;Ny#ML*KwBj}am6}w=YB$POk3WHSurnus8spmyJ$UsR%ouz6&;Vl8&tHI@WfGqo9CnOF^|tA)D;X)4Aj8GDqxCr~;tpzqq$WuBV!^IS3x2Mm!u_h<puaIGfO@Y~4(@d+;RRlwI|>~zGkj!!_HP_?{6%ygdD`EV_AiCf_bNyqSS+YBX_fnYZRx_e;>2c@7UHztXNLXZs8@HUJm(|daPFRTsG(ON<&u<|h-7N|&xOTLUVMF!Agi<^KP7*`EeQP|?|j3+!>NBBIxQb(JD~Dr1tEo5r3nV{1~1{@qfHx8Zqnw|-T`fT9=YQ)N!|<wfeVYgRhTZGDI+h>3=E;0iX99IZenrF0*lGk@8cE{3PH~p?s!M)V8B!PC7;=C@{kDsX-P9(^Tco*V@T$KU{<_;PNHhOSsvJehBPEPa`7Y$ZzzcB>r^`4foh8QEA~Vq@;!G3h=^}a$TalFHd<Lj^p#7oP@d#pLqf@!FLe-6PAmveup^9}A*Bz%;$OqS*%gvzxLvrsIZ2&t#zJ;G0RygNz2IH*<aMi2t%Je}5d8bAmNq=Pleh5I4{r@-WQ*=MJ5rueDAM0R0(fQ-X5UkOeS?^}3h@gYShC{((c%Oz;AG5x{zRq(jp_BEO0Vfao>W=w@l`S~pG%IT<l;cgSIGnEF}6)ouK15a;+;_G=|~cQt)eU}9oE3Q)>;bbsh?p*n8~s}!rf9#r+5Hn^nR1Iuv$k9^`Y-&&!=hQT-Kb~)dP|@@dGNe(`54J8?i}Mp_N`%cyyd$MI}{u=u%P6&P%XLO85}Ocj?nA^ZUad>fkRD7x%?0HevpQrv%D(MN0`L7+CLLJyN+SWWlUyVb)4$T;`8~IukfCQUngokfx|;&XJ>gSQbFh8p<$wWE0McNAZIX5>O9)#O`|YF~vIl=(W6FaaDKwElh!dRWUHFi(}U(BvI)HXaQ=X1IF3y<O;d|qz#n{J*>aNq^slVl?9@-MBG<U4%f1mBck0Fx^4-oU7NfyKoe5zL4n%9;o4Bw5QxV`!H%~Z@cIrN9rQ<h^(m==T7-l|JQ>M|jJg`><0UGXQ2f)>#;9KW6R-Hj1l$AA2J-=u`a_#Q`I9?-pnbOCeh}z2V~Kh?b3Y^!+@K7{@=X!3V6iOpkpUwzrfAuy-EtqDKQ`X1CE}jO`wK*k7^X2j{iL0eBuu6fdqi+B+(wwdWKgSgYG+oaIZth*(8~;@eT5lC(-h4I5|Qe)aln@N+mqY>m}Y!-!b$af_$+`_*=nHINFr@eTH9xzceAt3BoblF-AtusH|4Il(xpP1LxOD1RXL^>I2fYj*K7G|lK10y$qMht4SFWWC|%00yKZ<DYt8lDrkLDdhV!vnxkwa^JwV$iyKBCp<qly$j0N6k--~TEA7AhKEZDnm0xL%ojfXkR|Ex3Mn#pt}3I}AFPdBLzSfTH~j~iw@XyTCc6tMhgtYjGgSo=?hwW8}^C^{qsIXrPK2OOSf?2xPkar{gPbuS2C8grirf_ezS=-Hj&{}B>mgigo(>i12UD6+&YwRJ}%c;&>bb-@(F(r;g8idui3VE-(RLPcQ+VF|DNzK?cc9C>=a-{OsV;*wlp+AiL+O!+lF7$HqYHDD(!keRQU3NdnIi_olY^U)Vxc$xDCRF(YKuE;3A9gM#?bW-clI$iTIJ{StZWEH91PJ-Ui_c{X&B7SAO8B9=3OGdfprK2jW`sUFc8l<N^HRNaPLDXrj2Tkh*OMS!UeQ^vPuI#%W!5r+@v?Kh)r4SAja<94N{VfmWvLx4at&Re@lp`>_J0y}Mz4J(*YvqJRTCcfmz80Q$UAK#PsFPS9XZklyG^h`awHUOw&VMu}b;1yKRGz0m1Ty<7=D(lC)zi$w8<03$pI;$p)~FrC2&yeON1L_d56<UNH3bYMW+;P1vuI}3O*T*Hs0zYVPh4hk-N6fHHWUR+2SNL%SkNOIVOgso#iw}QC*Oy;Vf;q-vK>djkD7zP=c>$V(Y7!D>|;se7i34<4ldv}Q;F>^Jg%O>xRst$xrokX$flVB<P+2Y#k!q%F$#8%01nGMQZpHK$aLdI^lj}kq0xv4RcPZUg1jCJmb;h&?^s^IitsGahOZ!x(W%9T@6}&CIAL|OzLx~b1~UhKHM8s$rwd(k@W@TQT|aX~51mie2!?3yOi1we$7F{+Y!P_dm^8AEs!K|~Zwo0$Cim=YXK*BdPZ6Zm=)4zvg<vuW!i($jdp)2ZyP}89WV_KQJM(3XtfvYbMWN~rX0W4}4J0wd`-Z>55yHr}<yI`UeEGhzJw1F-eimu#Aynh7Sp>CBK(SC+0f{jlKtdF!fd}ha>Tn&77{CXGanRNpBJ?(s(;Mp8)!@~c2DEDkYZ31c=MpFNBd!!OI5#2Rz2<>;z-qB@_aNLNgO3;Y6F4V15Z_pC6@D2R)tkQtRh-G-xF(V)sLK*;9d&q-Atq`i2?S{IgO~yGsRy||^+5W=xRGMI?lxtFv!;S25Vc;$Ne6sXRMF0&$hH3{4+Toe+G$pylY+|)VdvEp*K^fTrT_5c^Fp$hCR_fJaXnXXx4e)E4`5^D6=gygt<GOW{ZfzlzDBD{m)WoKM=O7%UsC9NVvu7r3Y^wU^<SM!OP?`+4qS+PA5E@*fR<klUIc~3FECD>byzdaQ#3({XYnmGfmXkc9(&@W5OClIzfzIQl>S|FuUb1eA|aL^6G^mA=@_(pB{8xs({Z>OsMEwU2DZn;0($kSFE&?(w8bcxANyEAc`ZA9O(ipMJrxBB@JxV>$?cjl@w`zdB-^H?fL1Fk4|SNrwX#S7vtIpfM(oOuq>c3riw-I1|4~W%>CWRWePCg7RY^2MTv>E&s#~^4n*2O6Y|q4|^4@DiVx+t}JFatah40^=>=?wEw_K=sf{?W==dv;b!wVoA_l`|G{%a;kwx-D`ForCXg0LDkp2@yHCLJ``T`5|QyC5yGCXbw0<>1=zz;pX=5h-E0It*8D{I7FG+zuGot5??Qm(yiAdTXpmjhpb!_I7C(LIDLLd8b*7sj>7@5qigP6K(&l7wbgV0mCoXO{Rn{f|e@7=ZmK?N-b=b|E;w{CH(+oe9m1{+no%X_VFx2ElEm!GU|V(xiD@Fb-#B3iRta?1PpmOk9)t_jq!PD<d!ZkzS0qfw&B}{!w#k43=p!jK7~Ua4jet`Kr-y~mbcU<B+#k*U*~u5+YKQ+?R4<4&16MH`i&Z_YOr5J_3y*H|KJSVLIe#VO<2bzRm7n!vBal7!nqs{M8wzUrA`wjWt9|Dq`iTPZZo}p8Z70u2@<JlS{l;E3m&iHcH^GI4BJOeS;A}Jt_Hkq0e5EI#A~2is_8jn(q>EdMGI$tTTqRRWM>Onr2!K5OmQa!i_dQHywWnNpfP-RA9R^m!}!*6kZ~^n`aM6AP>cdWH(FBIuv~)N<E_H^Z~osUDdqh64{N$Jbi&*6U6!)EODQZD!5${|t=G?D5qU*~gv{lew3I$Zc@e@i{kE+xWfq{t>npfVz00pu%SabF3(w6gvoaeFAdY}H4ysZcXABM6SU({*T3jf#;1t+?X{(=R1*3qDvD)|owi+TrM`laM+O5k0oVjP#WGLaPLWtPldRG&iH5eMl;2yD(j&RdD_R0ZWEOgE{k4CVikd;tD6TI6A4Z1{xx;d`@`}e#;>szHl`A`RuS>@F5!u-kpwIzz>Bd<hF*C*;PpxF}c2NC9*n?e?}mCcRi_bV@5b6MgmP@m#I;iBIzW1Gn0T0EK?tGbq!$jG6<coy%KYxtnv5@LL-P`}7}LYj5swy``(rBq#IZAT)rI9feBgnv3(-gYPgP=wOS5`@)La2mO&S+VQL2rYj3Vzri^fGQwkIHgp>a!n;)zpxB4LgfxNfgh7wznvl-VRnE_f5@*fC|U^RBejo8(6&T%Krtox(UgYn5idmnjSPZPFZPeNP18BILPk)lQTh~3q+6CKtE(6w<cp;07i@5l+rU1biQ7nb0<+k$#$ym9P)^eMY%up5Fa=T}@14r2>?z0F!@R!9EDA_qZxffiTkvBfI!-pyp>lTQ5B#U8Edp2#DVM0w$q)GRihh=&h_GRs7@G%fupZHAkvurGLYIp_nUxi@!`sRj4+>%on3a%_g?WV(^;ULY+2~xwS`bep*<2VZP~0*$G16{Xo40B~9EInvu2DbIdB%+X7EJv?M(@r?A>?#gAuK!8PPQmU+Y$=JI)T>T+PNCB0$8HW9=g-Ru6*oLBmLv@)F1Z|bh|XR@92Tl-9~3!V%H0wt{w6YjaTF;piY6ID9{qyUglb&bMOsL)h-VC>)?VDCw@poE=y!Du@>B`XfJH4fECpI%jMkliX#sCmslPSDcMb&Pb)jHs=0VQFg4I<?a~Qhx#e0OZH@M2#@FE*$i4mcKdu4a-311nWjth(wUB-5y?y*;vaoR)!aT!{?<fJJ<IMfxURCr6*fx)*T~8lO)T1P{;kLCitL;jodsYe=O7>%Y*Gd>eywh}lrZ|9A5E?n^_P=iOU69iyEE}15UB@tbRR}l&L%t^*2_zu^eA(kcd7hwjc(RmrJJ?*)BQi(4FuVpHkAlMl8m1?MdY^GYaShBkAjW{NwV*vYrWM{i%qzK#bW=hITy?@K+Z&$iGNvIwiX`3?NVqnD6(r+70`B6+x|tc`YPs?&gNd#$(W54Ozd{K(J(;77H81Ag$s{W-%^eOv`Wp(#3m~Y8U&#XZ?W~lR0ZWs+`GBbSvWCTqI((u0*In_n^OYtyEY>XAl?(*f22yZoEMS4J8^n0g9Y19WMbPyHrcR<i%8XwP?i)EfpE4G!#JoBIp1C45dr~J`fT51GU!uCo^OWr%B@d!@??w;Zl<_idpf!=*j=8oC5YnJ`83ZG6*Anby0+sWX%Z5siVHKw(KNk^>Zm!@M-B0`gjM(`T020zx0y14Qdeb>?^?oFIo0p~_`ng=dQN#}FJsBi6lK)dq3M%d_OV-Tg#l2&y_^#G*v~<?Ji@j9FlO)~$L7`A(fSfcd<<gN2=o-C6Oz$hpVBT6MoYush>s&TczrfaQ*1VYJ$LEX{<Y6qYDCvO2V|=A~^;$1QREF4I>d>^jJA6{Jv`}r7dwkOS!)<3Zvs-~2f0z!Y0->)SvzLcSCp}CcUP^m*J&9^`ricco1Tkr^ZXFt+(q&miR*h_wC#Bj9-4aicWE~8&i+GwMpbh-fm~IaH4zZZ*QdNB{MOSZwz>!>2GjsxL>8M<z64O{e$d|;Aq=x|yIwce>$n_9O14*^010qKHBb|T*qK#t-tfJ9D?d#D=wR1mdEx5LA=oPZyv#_V*2B{MM00RK&O8}#Iy*s6e%>kO7>MfZHqa^z(JGf#oP%6QoVe+TM*f{ligVqI(rvkisqg)_ilNds@t2dvC_zhyL|7=@(y<h{UnZo%!pG%@krK&nB#Xb*_Ci@N7nxiU0|As>bsp@?hgxXUcruwr{3F)q!sB0OX4ni|!i_F++4AX>wQczaS<r1=QDx*=aM67Jm1FwZOAVAGIQ!BU`hs5hfU4%^c58pP)P30Fmt_WmNdEhs=cl}~I<WN-kuEq1Y7Z=jixdj_}uJq~6eCsI;I3jWp>wmlQhdDe+PR+JbaJftSNcgJpq{W9P<9{;+z!aBSRWqB+6f9HU&~Y<fm#Lkw8FG5xeJE}TsoMq-<lBhxhF}mIP1@8q1}n^7!80}}W2m`~y5|nnu1BE)(X|1m=oGal<yvDXt#akm99+r~b;IC?L@1bIkT9E;6tScjT#g3ZO1GT^s?ra7W=R3qO#8f2JW!O|T&jlKQeS?-jlP&!gWsNd_UEsxF8ut<1wtS9lCkH-$#GKhfML#3LnKxR!gHL`Y&pM#1RotSm{exKB6Pww)gBr%#j>jgsQnqTpG|&4jUUFrl^w~(vj-EB(`g#T5f9|PR4jueMm?nB*sNB=Y<Bo&rvXyYLRPY;Cp{f&J_0(b3T?k~Maoe|b<pe%%HW;5q2Sz)zf|`2y1h0ROA;f~rIa=AtnKu0Qi$Zwg)hAlP0a4h7&CjCQ=`dKLJgYD$45=!iqDWi)(@Qs&HH6#kzi`=(&m_h7nXFj{_SS_zz94aP`<O_Z9Ew|N@&C9ArNcUf3s$P+l(NcGCfeZw23Q3eoa+Nt#kgVixVQ%$GkAgYueTg^Lp99)6JS(zPRcB-iQpmulh|D|G9%Y>t6+`Sm+;73-)<x`nl`GNjV)+@zL-~-K!>9<mf)+A5@HfgIrH_2&%9jEcD8vU$OBj#Ju+ahFY@438A$oy>2@>9$eZqWE?7WTAhL}77;ztsG}C=XU-LyqPDs0JdSfZS>%J!Aty4kdxAOr$Et?7?@Q_9LB}f(8x+|Fs6t|bmHmA!yVbr*#dymrUFY6%>9|ktxJVtZ{Xt66y8{cqWVgI8-G=(oj!>-12w|@Xbv<SNm?vJ``wP-{8l&2X&fTe~<I|YQ6ou?Y%K1S3PK^*;*bgrdO^=X`W_2*L8xg1ji4;wW3>rSke8W4T!?mj-;dFxzg#lCo9B(cD^|CzVC!(>Fd<>(Is8zq4CC`RK7t)L%eK|H!qErH?&jM2P!JqYZx^4d~@Ja<u3GZLsCI|sw%s6WOxMb#)2W_kqiVOftDq66%p>%y~zy)7g*53Eul4yM(9$}BQ77R?slHde1p2c>x5!xBE<RAU-xu&W}RFY;>p?I<}`x1PGvr1zFW7bKIN&JY_KLe&-AhgB9{b1mOMwo-lw24f5n#M8<Q)@1u#=d|W*b^L1kAd24WVPioVD^d=Pa+LUfl5h3bShSq91uo<8Sp=v0I)b=lNswhTfrUu`rJxK8{yg`^6T?f^2A5*yp9lCI^h6JMzCfG0)Vb*p_D=hxY1haq*sXROb_Oq&z^$x)sp(Hy|tfg$Ww^g`}3$IK3q3AQ|v@?ct#4hGgTfsCy}OXdl3K<0Jucuy4%$`^5jnyJ8yT{sT~tTA(%jCrWwf5C6#*w3zi|t4sG+>;CR0%QO~zCJfR>SDrct4#Bb@^W5f@Diy<pbxJUCpkt8wLs02~$w3v56J&dRqKS5uyr91hr*@8bYIX-&BB@!fwq><j=U1@9k@bFWu(07iTZMzVIfnZ&Ee%U19_qEpL9Rqc;N9POB=w#`r3S{jnRdxbyw;g@uzUXT}fz%`C+E)-f-~P_N2LE$7P2SHILrNNC{-pr2Uc0*dpRLyLPSjg*gRXG-x0t}_39l~9wiE}hkHTw;A%wT;Tad{vPMKwttfRO`1MVVs_76CK$*-*RP_-R{aaU+$(soF%j;XHZWqyXlYO(bqGL&F%l0&X}DG?J+OGjHBUZZBQ@|M(`?7pKmHk=Aoe8jRsfsA?A6`LU!#c4K?ql?Iwoxy<FsSG+c-|EUeA=IUw(u&pqkHRMAU$}%`46EO!LI$8G&bWIVg&e8Sp8NykG1>$5^+xxD^ofg{1%;uIv%q&#;tgj6)9{c^hYH-HV&eg31=cP)RvXukLo0l;>e`m=6QHouGizXhJm^VRltV+dnJiXNreL@8-u$na;H31iPmm+6(Y=yBgl8XlY7n8CTewq+pyM(7!Obc}WHAGx1wqi_tio#-DVrao+;&5g=H!kq0MLS7=QS67utO5g(hyO(i%e=6gOClA<znpayyNPP<GNkWLD!wSg^t+@YX|mm0w~GOYXa<el2=2DR$L;MsS!(m?Ec~>HSm)wDa0J2$m&Poof39S^1yrMKfg;gC($4|!h=P#1!1bK02wL8LhJL4qN72YILBpnKy3Yj5yni|&Wf4G+&crt0ZS*|#0ef}xp4mg=BS)HogXalSXC+DY!3)cY*^UjxsKVWb9uL=O=weUxM-Oq%1vAjRaj+C@#Mu++s~a5Zt@GO#d<>!1nyieD*`#89nMvj^N{I`eS8XpNpTMQ*9`qr!Q%dLH0Qeb>C4Yh@+U~tJ(}|q<_yHxz3GKQ02E~4tU2s)1A2|G9g{#{d(_u-@<n!B1fMtDTdvI2H?vZ~DHw?=29aS<_^bZ6Dv2D#ES9>jS{O|QNQhTq4w4qNYf?Q&w2fg-h~Tkn8vu{s3O9b%P1JeibZqNSl}J%ZNVU3)>4brgpkvWGHB6MVNNS-9g_q)U6l(qaTIkeHCr_$Rf|@X{gw*HQSHn022<(7t^#9B?IQe0KTsnm;6^;x5v-|9jRw|%h7!E_FH)UUNl7ad_ejB+Fm63*A{TH0!cjkfISRgEqo$w-(kqC#L5*x51qrv&+O7aOtwKY0MPL36wBQCSS4T*7;b(D#Y)t1d5S`bf$s((ROL4e~4aWF%@_dD<2P|S2MF>nwvXw0Y+F@zXp61Wrq!(s532=J)*u-<pZ6#&|d<qDm)rAgCz^{<_|5Om@!yIJCLO42SEEsE@yB++)3V$<L63gc`6%IaF1ypV2Rl(`_(5t`Or54|rLx(Ph((G+jnjUca=4B$R{o@3`B|6lM@YZWGP`T*K(EuWN3y*sI?r>FXfqCGk~dj*#fDbq@}o5yTE8z}O@@+6@pPImkgI4@YLjC69vXi3UWfcgW>NHyxKU<BP)DeOP_sA#5pV2zHC0D0Q6UTj?8sx1x=${iJ@=wye_C2r|4z!A*Be_D~-m_9?5dNt&l9QuB*DmXdCBMA)IZ!mL;3#7q)xPESTr;qUQ2#cx-aYvL%e>t394)urhKi&;uFb*MewL)0~luJZKUNdwo{jq6}=}VAc>VP8j91X!I+H1zM=g2o}G`Gip&yn9KV>xK|5+Lt?DC&HGi=c;m<wy2c*;Fdv<zW$4We9(RatG2An=?W^)Ncp#=PD}|Q<P}j5x(FfkSLFBnf_C<h;&0lPFoo8;NnJ<m|(#z57^I(D<`!9DJG_t1O9mjhodi*qs~nI=T#_^bc8d}1g*qi+aaXVgcr{RK%ej^CY0FbT?x6fdj)i+R^&<%iG~9OSA?6Vf898pq{378TZxFHiTC&JMf?mtuwN`6*hYTF<$maSENB`bt(r#sAZNJCtny(?vfr{>9@WF;(Ucnd9^V9$FwAj*7^y`InGRfvDw3E)8e>24MTt2IW9pl{K(li{Kjkp=k(=Xj(-TJ2BRyf4qi$lQwd4}hk+Ap?^dl|D7oi0w)YAZX`qbavOUo3zEUJ!xI0*Y2tzVvVwJN$S*6l^&z}cGX55G40Hx60pxsWd$KW$?$z@$QvbDb<m{fWm`e7XpXXsoP6Th`FYioGWUd?ACShc+6R*=H{rI&tEOi5x$Ph(M0$!)7~8DxiQ97XqS#gS#&kBds^-B#JD?TPp<MCmOUY5GCOqI1F&J%&5sm8DM4>-~wPn70tsHAud$+C_$C>b36L3g;O4d;`5RN6bSI9ONtn68*}{}gTkB`J={!e5K7&^jky^A;W?k+OrG*`+bZD61+h$lK2RN>+h`yV)HX5RQ9Izy%ixMOl&R%oNMUe`F+HVCYssOaeG_b9fopQ{V3rJ|l@*PU1YNNH03$Mhu!|twnC{R?c?Fai`RD1}tN}wH5IJAK5aL8qbmT;$HTW3z?M*%{&*p(<;3p#OvdwTnl%)*IOShC<E=)VJHX<K<ns>ZwFpvL+3m&+GU%c(=^!3mV;<7x36PnY(x$(iCFqZe!ZusX!Yt_tL`vzX?Np;wgXFklbqxJa#HYm@4gr>(%d`JFcFbR~*Lh%i?`(!h8{Gy|W+cgh#!GH3#TKf55MZ<g@Rrfav)<5tC1{Of`g&EHa_ED;nQba!N3Rp}|Xz+^L3P%^F-OzDm<N;M`T(AUvxfZt^M&I^V1bbO}sI|Tup3SCGDA47sLTjIp){>qT^VO=myqD7r<5aYK=_H(S5V;oS5*?<Eu+-Sl;c#3^U<e{Eq>q0wB(58ms<Cz$?30&{bL!9?N{8bhxhH>Y&KTvCKDLdF8f4OwZEghyXskNK00UKKUfeLts_MXhRF|LoO(#VlQe$Jy8-z_yE$z>bo$jo$g|cmKRWRe6m*yU9WmBId@*Pc?h)|5g*R+9?P_WxUq3^n!TkDax!uz>ukUEXeEZiX8Ov|U)$wqBpV#uXpX`75m_Vd^Zm-Wy(SxFINWo0FCM3EKO<b{CM%SG`wHUp5YutmZH0In+%@AFkM+_4B|fqFL|uw(>9g~aOowUeO{S6h*a<-VXmUQqp1W{=Z}pWgeCWQYO+l69(Gx?|jK_iN7Qer86Z(0!;7Osr~9Js68XRKX~S-1E1eqZnav73P}4?~Rb<n0vVhAOtJfJD-r<HC)FP2yY`ZtJ=f&dYlQ#xTEiG`ti4OP4O2xn>l?&4R#dNT66q@B)=D^f&CIV-KbZH@1KTHTgPwcqDCys(%LxiwsI6s$=0x3bbd2p*zvV#V|I8rKjgAgth5P@lY72ooan1q-`7y<KA9X8&u5q#ZaCiJ2?Y!^vkV@wbU7ESYN--kGM>M%%_&!w#^FS5y*`|?SxRx{e4Pv1RcK<iB!&Ft;?a0{+X^OBTM@QOz%^rtkCQ2p9{W(K^x7WHViJ7WAArEWUYwqsRiqW2-#Fo-qsg=1ZL~<7;m_jZ>mZ6gV!{*VsO#rh@>)Yw(1{PBLI@4P-Bu+771KfHJLzRueWMc5A=c1X$R3pn`$;#gdacXog}5G*rRp9~z-A%Ui^>|{M3WKeGyGMCA9NL27P|woz02PzmaFS1oNH<5Yc1sGWKb{2p_EonqU3M~CgYY}JLVTwL6sg~UOc<{0=XaF+30QKXmsn+V6%)zac%xCvhK$@ImT8i+rtq+|1w$y>2zf>Kh?v~_1NEszfm06A1Mm-G)HNL>%OS@q@25nhvcv`Kplj4(eJmtL@IH6BCeRktpta+$uO>^(f@yR%F=oPNgJG}7|rrGZmqp_wZfg%%lvRmA6TAM=ya3V(vzx$&*W;Y2(F%{-&d2^mu(#Iw5MzpmX7a9AbT1ZVB8oL+Nd}RXnI<3cY|fY{xebms`SvcR@V%-lR_O>PCN~Tvu2zupLd%-q{e2H=MBfpDfIDZ!Qj4wg_<-T9`5hxV;9VEql1a1S-8R4iCc3$Lu0fj0C%R}!B5HviQpQ`$<1kTZrW;J+d#6meklfA2jfQBaQQf8D#YZ&tpoF$%u4sFEX}Wvt-SKz1%fFB(WEAbBc`x-=3eVVnjZ9cW!bkiq>RwGu~$vAS67;HtRZ^IBra=ET8mX&vk24)GoT#93n5nkbXqMNUBwC<dVvH*krgT!HMUB~3R-LF-al6GBp73a71uL_il5sSkj&r6p{)UkK!nSKXs+MLeG)~4l8IoGrLI>Y?v+SS5ud6c_EIn(j_|b|z6@_rDxmj_l%rhdB@)Dg5w%fZzv|D1HixLYN)e%j=A81jS|_9H-Y=pzr|c7xzCsr!f<S}?^se|^Z)SB*IzuK+mgOJ;liREoLJ6xEK?jY?df+0y^yeCJp}f|_?WgU`1Mmr3#`K)T@!YCV{A=l<r+-=9%d4us9HkAE_h+YOphpm!N|G~haat$^``47<YT1tzrA=hUfCP9LI#^AEimYU|?N2(j-bclx!C3icOoT)&M&&sddf(VcCG2Z;Yr|?p;PboUE>$r35DS>tJ(EywrvUBQ%W;M(N&#+({@`(`M3NCvMW~}z7d_kcb4`2j%2VuT%|pE%+Rd-eg<@9BKpdA(rV%*}6(4fjO<-W2_93{c>+4$hXMZB*^Tl<sBWANfR;wU7A4*8Qa*3#{TjXA%TE{7wUg4Ets9et4rj}NwUiZytr#2V9wck0^?w!X}WbF!?h3}HGb9CPHxppn55D7GgP}AuwppKGLn4#dzQ{?(n<|ZR2?J|CzVL)Mou&;1kU`5xy@*xzC^Vm!)Ex6U|X3p$V@Si}O45v(X6x#!igQ%Q468uYqYk@#EvcR@I7(km@7&Pf6PJr|@sKI8-kNYS{j`rk~d%lLpJVu*0n&`Kq-UN)?0&O7}!Gz-=5lB`3@GG7xGQ969_C2wXJ)KxYV9avH>N&%SzZKoZryo6*DoW@%%U{rJ58W6lGR9z1Vn0yHQwCm5Fi)<}f+ArO02cOw`HuANM5ny1i_PNsGn6I9QLGPyYEJj&L>-3jFt981j4=9A9|*Cb>QXG-dB+D6eWseU#9dBp_W4bv35K}9g+q2p`ng=E%=p$OHuxDKQOWv09=wrl^{EhfF)&v^mk^O0b<}fXwlt_riRRRF;Af^iwZz6sC$8d%ht=V>ob&1k`PQdgmSr`ps!#?S;x9B%H+NOj-zJ<gqFG=C@L?7{Zes4$t!cwGO+HQxlA*kOi5y2tB=bEQUsnpSySSs@gv~N3x*FZqP-`+tbwL=nI)W$%VKaltbmTf<)pNd(=zq0)Rjzy`foJZO5*7>h$`$mXi=9F8Ia}7%Gv_Mj`8w*b`QVxBouugL$Mtb)K&4}nKA+J0fH4B6$9fkr+M1SjFP7z-gQLJ+E{)Rsmu>FoCzbxBM@#kX0`C#x*QjJ5+Im_dgnsD)IixFH$@Cjl14`f9pxoe8sCgfEG71xTYji;=(5hQtINQNrNET&AxFl!|{CH~#Rj^zc*tkhS$AigUd$kJm7y*WBk~IL;bo{^B`Bs5b;!<&IA|g)#;LcJ3iO#>hA`U4k0sH?aU9?s9mQqS76UogT<pW9ow?2e~0EGaA0I<*%>UiwyJ4hzhyy4?6-_FF5p!kmM)gw+1H?369&*$g7jP=~NHh9OSxaTh0(UISDieEP!M}z@-{hI`{d$?5ErCZvUghA6jxVD80fc*F~X@ez$hlOoxfdMJo`z4raLgF4^lBUUEfLJ-0USCY22if3r0q8=dOxEh0x2eF60WI#HBTeYvJdU@92-v7B`HWni{7g$`JO1HcZ6xw}Zn11OEKM}2p>gm$w3R62&*Z}Ty3UPT^>==1f5!OeVK1a-g;G0`@pawUa4DJ6cg<GeZhqd1^<FsiD0#*?YRNg-EPcLcJlv|{H9h7UDArVk+{KXC1L+xY^^VpCzlvP<jbBv-<rvpmcLlHi-Y*aj>zhL%e6eGsrcbIfnA_JuyIPr-g4HqT-x?rDP`C&<39#nr6HuoW1M2h)Cs7D;mf9TM#Lwm<L-M=RejRtR5tr$dv*X1T>c&E`3;r3cAO5i1cDP(9+kH&(BXZDWd5AB}O|<daOE*V8uPAf77F!Ax%@-dc!FB`oGgJS|vzgXvd8KC;|9oF+W8@52VNv$7)=sNcRrG4M;r<*_&hqLUicn2t(EG5Q6RJ;SLY%GsTnXq}5f%_*x^GQE*fz~-{QWZ((&oGiFAf1g^b|_O=j*G&%L!dFy1E}a-Hz`SFD7_iJ7f#eYJJgd{oso=mj{h~sC3)LYCr*V000aO2Zh8E+H5x00l<jf2gG0tmrGMchOiL{MG%o91TcUg001PQ0MPFa2TCqgt1W(fv>O+#UBU-g2(J;h6mfrDmhr|4%PG>-;raGR>}P6rx-|^bZ=G7TfL0pd=@3oOb5DJhvi|Xp;uD8VF!fLwS|6BY&Ln$aKm>9q`7AMYu%|`G=Ju{d6j#=dG8sC)EFn)T$uQ^F9Wp&XRn4eg{74;<3GGF&0$4?FpezIQnosBlg#=h<j;|M&A2RGGF;=^;Jguuh-bJSrF(o$!nACQI1X*;3@_7s84qA}je9|u@Ks8M5zfB}XRp{iCqz13TsX&~#@;jHY8;0Ye0}X~Q!qT|3r{U7yRh@$>5ut2`7Rc6vI!W<^PjmjCo7J3)2K3lNNTClP(S*U6!C^_$|1TmG*}qt!i|Ct?U+iR0hChEj2Xxx+#y%tUNye@MvvBIe>IVr2U2L-QJ-!me>9uPnr97pG;Fu|7KwxpvEP2j@W^Xrq9s+7-mQ2&0<M|9(_gWf@6@V_)w+?g~eH_H2Xd4dyHczmaAbGW`BM|x2n3U=Qsql+dtaq;D_CP;=?MN<_ARBqvD;6(frLma6e-SjLU>W9K>qD6TI=7&!lBIVKI46^wMCsE5t?(*myN>^2;_#OG2>2|)Bk6qN%^r*zxxxVuSZbWABTz6s(Z~d3(OeIcOZe*{mDVOITI8zP4CrPvASQg7NHePRR>fied-sW-F_d_Vds$m{AZM(!=E!Kheq4|)Zd7}UttTo2=|T~Lijo1LfWI743fFv{8^A^plKAo~V&(Y_j=Dp#of3!u_wUA*3Fal8bACbPb%OTR<bIZ$#bQdV4S_&03#-CJ+=RHfROgiPsSUviO>7kJv*MZ=FaT4AC_5~N5A@B+0&D*>3$X*1?$`(BlQfHK`0P?;N}l>kW-&l5BBSnk!Jz&&V2T?;I!)VpKNB~l-lNTa?4nPYwdP!Az!0(humzM1B7Oy2n%}W3D2{+(mR2WkC+B&wD}OF22>^}*vTAOp=$CMF&u}@}BODB*2Gfg;NQkw$SK*BhK;!KVt9CZ1Q?ihX5S!>C9UIxa)ewkxDeW~pa}{%NsxpK&RUk%{-X>HTXc46fu-OTTVpb0Gp!Oz3-<9hD)h{6#!y=oyM*5(&l3d&e+KpK*O=`j)(TC1g_g26#KXJn$){WdWuUz+2#bZ4WzCksTFHGbRanhCN!{e?;s#8#r3rT#>K^!g;WMvirfmmh(C|4$bopfcAASt{@!Ll9WnRQU;Ac8VdBNO-&3J5N}_lpcJ;3>&rAA&MO*F0`RdBTW-1y&?nSFk-CY@tUV4_Jd>I_DE}$+v6Au5f9~#%+6;$Qu3ZCU}htHHvEk7%Df;=uB&(dS%{0By$l%&nxoL$kfkS0cK?R4*`~pxbR`NUJa}qsHoswdIEqqeC~@6&)*XG*b!wRYRSO*5rfubhE!ftAzIjtv_i3uFRRz69_M+isj_FWUAT}WOwE_^#MT9On8`xLo~gF<-Ytb)fKs1pJv+2WJwJ-1F$HcKHqpU(f6D?5^CN2dv+Y;#uRaqRB2?$UB@CRQ4dqQv;qsuSkJAJ{5c3zNzbkeI7BmxZJ&f1qLC9lbDsA4Rl(<z#Ke}94<(5UqQHub(r%I?>gI}=>+uJgxjJ|oew@(BRi4{?v{^srT(8kdKCJes~v}UZ0{rUVK5k-K!M)Ht=IaU`U@vUU#`1J>Ho@l)fkbJJ%^+=tEV6}p(g*2V1o&Z|7j*wp(`@>Cg=Jp!>47o@*N7|&oj2i3Zl>9C;NRhB1znmwxu4<L$0d(1f)Dh{0%(z=BfNj%Djy2Kmn$g8akSl2ZH0}XMg3ht*R<g@NZAuFHh_xLZL-?1tBg+JpFQIRUK$GKTZ{(}x4;R0T3x^$DkRJ7|$Tpxt#&m`<zx|uy?8_)>a)BkoDpLx648(MHx1D~AB(N{zHQ<pA@pUb~>HRpzSgHS-yX$iHm?Zv!%S@sKqN{7JKrp4yA6zB|^h$&g3z;p<*Vnlu&<-#R_<{iNp4*BIuxAfXy0}?MK!DxIURcd2vt?vXJ*Q1(5xKGQo3@u0CGznwd2)CgsM|XtuVI4k5tT#r&PUQ>T?Sad<miOztN~k1eT)X?x=>WsSu9e}C#f{r4P_*!P-i>-v^k@UUJFUiW6Yui^c_tEzUX$Otf8r+95|C;deaE;ayQWZ`tYml{L<m3MYZlI5ZJ6BYa613qN5IKNzr;&=Jglxxz$L2kSMG5Dnf44DQ2wLFS!8tsE+@UIoIsP^$DJJQIK3U{P2UrF}Dn4p^Ryw$sZ9;gA()C)h7$blMOaO4^fiM|8I6w*ne!PUS#;%bxO=TY_~Xc?wZ}IfjGSPcWcf~Jg@`D&8e9?l2WH>`Pf=e4I%$gXO}%c;eBd$&LKn8d+k+zH!ZL_e8R<69<b^M<7Phkr(Asm52Sjgm9}Hkr$U!z<T>`mxm#ifWFe_{JWRD>f^k{@q$s?Bd?PMkv39JLwVq&^Cd<`upbT<qp;QN73HIpc+5L1G6C>J57lYCeeos51cvf8&!!!<Fr;OBOTI}w<SX&v4E%Lpu)AG1DmmTB&vS2jJQoi(~CU3gAZ`!UYiQ-KOk~rCe7Pw86BlBR*$G~QG+5RdX)s7qOVDLGOo3~~z3?T&so{X2p_8;4|2qr;|-W)6`YhZmlHo6UDUr)8Gy?;_-@Uaqrid-m3k<4)z_2#)yGe@nOZrF)HJz8ZmuLr6Ce4&6*+bwa>M{JI0TWsWFzR3dcDMKB7*`Ll)ox^xk5N2J){wHN;7{Vt0+F`5-k&;xR!R#9fqb<n3u-eIATE>lj_fOy6UcgPB%Vvfa`%^zV+Dlt2FGK|_(w?e3xbklmRzMDm4R2a9L<!aY6O~lmHy{V8IE6GbK>nxA<}^sJFaJq#2{1b$o84Fy_+~}I-Lr3A;gA^>nhbJb1vyYkSUy)Z59J#BW;C2v!(ym}cp234v=f^}vH_b}m5R|k+R8=CmKAbnHF7k~9vR_}lPZegmaCPaA<xK3(}l{=FAi7{p$h(nn(J=d1LRtAeaAdkP1vLxNwXc0fffrNk89`QIGI6iW8KDwly9urikulnfsX(W=YAnEdy)2Va=U9mE|76^T>gsbM;Te>+E%r|ON+u6WjX$>TCtmz814r1d??B471F-}RW1x;e}?TtadW`j?5@uly%9lG2-_Fm8<?&$2c#HMlBr3ZeXH8k%p(w1ynJ$0Go)X$J~~X&ClW~ED0#r_meW*J6bu{rvoIS2RHLf?;?7;XC;S(2iHH@vHS=arCAqcy0A{rlr5A2<6*K<t!QF#0D^Xzm&o60JA+N_3`<i>y7zcUrbjm$Nt4y12Mx-SJ**6IYeJwo^4q_uQHsO#LNh-x-xVOpae^53e3os_<P$q1eslbtsF#IcBZf^1a<cdG1<A7xbjT|_s=w-s;Nny~ARtfJIfQNpTzoHz+&}M5~Def#(ka46GJ)lGYo&4}hQoO2;NYNcQQE1%1;#-N&nE|8ny%#|c*<26_9R7;JNU&{Rg5sGZk%-Y1#ifHDz=ULpSYo@RXXy0Z;Zet%<txtk_!7}cJPX5PdOO9RujD($?=mdR(NQrYmEl5(?JIOj?4zmu`=gz?7_;b6%a4%QW!gnQs(9S#>`EUh7j1(K(Q&aEC+o%y29qmu;+cVSg*kLwTrD@R7tmnk)FQ&h36Tf|S;_MaD3XNeiHi3;nc??$s7GRj8-Io2+$Z<IYHa=AB8-$qmVf-SgPUSB#+03jcsb8ssMs|$<R#&W7jrA|NIb^gaYW0jHYGNH24hb7ARwmoQ;kVcL90u|=e4TNK9UHcqCBy4@Zd9o78@b>$LNz1lqGQKtcL<v4gx4&j@xdoW%*(g<Z=t3U9pXu?B)+tUh$d^9Yw~^!dngqkQ(b)<=4C)iPN^{IMz_`&W<`*1(%T8uizxgbXaV_fNbr?*zP1gSrCs-2i$lRrBb5YE)fqChoEoUT9lnmg>@>mMB8eMT#b_MWeBxpOc3SIk*Z!|9?hi2_v5ILv4IhDGF9aQMca_?d)`y5_FL_amkg0{s*@%{Hc8X|x)5&;I{2IfPHF<7w64#=t{j<zTVxbLHCF$>W>-JobUn2ZaA3mkKXiCBCQunSBbfB%D+SqkbtQ+o!&yPiyvuHxQ4n-O;;7}H)jFC5syw6(8ndD0=1Jw%w-8N0n3G9GEP3#LIQuZugyYOnQnWcTgDPIcz5C6dxM3O)ZgegaAESe0b4I<elBR8;9LDck9HzjT%-FVn(|bKxI=D5!*6ww8$J1iiRA`en9Ay<WLgX|O;>|WRDe<i2ErGMZ#5>ssOJw9NnHTa7_;M=G^UvENyn)qwiBMt$qz?h8i^#O(Z>O!TKRQVzL}>S^**}fC63khJp+FC73O{U%&(>!(SV>+M!MF>~yMRvDWov;56>V@zMoMqGiFjOD6$C><h0;W6_N><QYZ-QYm5Gs9jqfC~wKp>})>J)94wOT}vwdbsl8bHVwSea2B9p*%=ukdyV1Tj+&?_REO-`4c(}j`wIr|phwA{(=sc$&YhDao5ytaK9i{}F|sgl4I{k<x|90tdDw|rR#OpN=w$(+OtYA${nDx^=LQV{DR)<WPlm=r!aO8DB=^R><q@5QRwyY|;e51YtO$clDep4fcB1s%jeVFn;AoqjfZgy>Ga``6Y6t-Kx|zmy|V_Q9}M>w_@~5TKTpV}XH4YqjgzTR2eWdt;IV_2=Qf$NY7j)zc>kLPBax?(utQE(Ic`D3RHFGZMKm15{JkO)>qjC}*OT?poHx;)Mcp1_Dua%_V|?sezuA4RANsWXY=3)A3YRLx(>L3r52j5LcevZyV4A4HlCQz0o||`W>iEu107S?k|G>JFZ9w;BsY|cjkfx9!#*2u>-<Km->|EW<w>eN3_3W+|3)d-sT=b2yorqb?W>ujg09dS0b)=NCTF9W6A&|fKzAK@;KhIXpFKzpLJGBJa9Zv+xQjQ=CAuU3p3e`-yR;v2*<6Nq`qz97#9^FUlf-;e1aMDnx%e{WPVI0Xp^MKM>VLo4!7W()Bu%bNA(6j$v)pdLrA}`OnaS-!@JEyv<+(OiNaX_F<p6&w$ze}y8XA5%P`#c{B>AYI@iqvykS<ug(32)TFFN-Gh8KH&(j5xok$Ak;K1|%J9dIZ7fj2YP1318Kq8{Ca=W`vC7@$JCn_E$UF#-l5=<9vGrZ7zo-)$0Nyw3hVa;Tk8isiG$REnRh6P%lJoM*mp=@N>Q@;~Hlnhu*Nfe%scGUtf!zOC$Z79S=k=Y5>_I$DBQ~r=Dmwq<xOCx8XKd#9fl|y7Bm^cR@Bp(io^qM%x<qi@ED5v$F`XW3=+4P`f#TJd&*KfFnCohBS;$`MNv^xy1$p}=|D1*KbNREU*`Fl=^OGNMR7UbqKOnFYkiO`5krp8qGIWdHthQ`ZwpE|v)OA8_W+lD^59GHgjQ-Pb^$h4us##E|w$YgLftQyDoTS81ei?8B&<6WCpKW}KN?;NJl&m+8x<_5H!KQK2C2W-ILI%;=ngr-G{aRtHMXlSg-%_9)BjT2tIHv0Or)cIYw@W;~H4ucNE%hx}Zf_^_3UVNn=&V<GAHB4=Y9Xf-WNE5437I{?P^iExosE^wCVx3MFoXq+A)eah9hDayAs84q2wdT8+eMp>Y>2*>d4g*TivBz9W)@=m40Awtb5P$X!FDVUSZLPdHlu{52pyW2FUG8GYY$$ej>MM_{v}S^;6hZ)3vEd6lHsG7v*p=${#tBgvbjW76BHAmXqno)x+!8w50YMz?M!=$&@qE4La)zLOD72a+)f#mEd9xR@G)y%1t%Xli@Yw!{U+x$%7m>Nf1p7j^976vEiO;ZlqmIEi<-XSr9-~pjg3blCa<L=d@b%y`0v1nxtEVhAM@Q{Y52f_sprdT1yo?sBM0ZXwg=GDTQdl#vmhceMvV$fFPEgDuK#Z{){H=~w2E8H(j76-0U&&G;3*rk4010I&+>V8FT4TIHz$7UZ%4N8GF+CB0Q0DrAE)1eM6k%bVBqgMPH-}UwI+BxI8bS9LXh%M@cDn7S@q9t#mBASUzhb7n=TlKb>@s>Gy?<y4QY!-4mKO)$sxSUXQ+PNPx`g_+XaT>)4#9s4to_NTUZ!s^Gc&FAEH@`VbMvQyYAd7)oahrrY?7*L29ur`Wf4tfPW98l!X0Ab`^{#xPXk1N3ev+Hh1;JvGn=mBP85oZSL<oPDh@0TQPVGCxgmg36Som<R5of`_9KNwT86vID~kLCVC`a&ur|YlOiNxTp`(G$7{aY0COLCGa=HWC$tvl}9PgX*pIUQqJXG>b)u{IWG5dgO*%&o7H{XUHI-r)ZgS4rdYjRPcQ@dhTW-gSn0FVw0D{%HULAaz?w3bl3^=HlF+$@Rj=b2~fE^j1FFkQNC1y6bEti#M>Xt-0Ywn|b(yc<kAff=naFc&F)V1dTVcPS0pB<kh;yRey8Y1U{rwStOp?HM<gkr+s_LIWHR$@d$muR%;wh`?+!oK>RNqTPqC*7{uV>PbDcKZ@9>o5_FHI>)BU9gla<>HAPB;Ry$u-sJl9#UvrlqEQ$@Dblue9oU+_)gIX&N9_qisGE=YJD=MH1;rQc1dwS$2JVhFC1l}(ggBgyw{^u(#6kl29)3^rr_R`b9Ybn->AY-+ekVwC({HK-^A=YlNO+E&oWXWMS&L-Ze_YxwSK->|bw$LXxEb`0uEyB+_im=pTDkrbfx(J${me1$T8uU?q<rtnoZ@!}ZTRA#EoEWw<}A$kTmAv?@Mb(SEfmwYFNe-XqW+2w6-1aAa+_A4hf;l;(a5Na92p_)@A2wR%vn>!9-pQH+t0aPKRoQPh)Xl--4a1tef0Hv1g)$5TSpH5<fj)&s2$>p!OA5DQ8PX1EfMQ8DfPSTnt&+bD$sMR6E!de+5X<Q3V_l#+Ys}rnxbJRddCppuxsy+T|$X~pN=Dgl7bO>K!!hbK~7ymtc}asPMy=drJ40QS~l52^|QK8UO-aYJr40u$vDllO)Ai)&tJXLB9tRkR_rcV@SJ9tmHZ%NHIS1j<!&I}<sKx-D%_ff7(I2>+o(Jnojm9pE=o*`VZ*&b=YSXvl0#j1!+NSDKyXl?e%1wKX}D`RlEfT#e1Rki$Lj_v*$9FbcGfkg5CFZ$3Yd!8<RiC3y`{A;ODpY|_>Pe#vi(t^@x6N5s^=-r1;iLbDE}O!Z5V&ZN}RCsmJYE)()_sOI1!W*4Icsp{{MKp)Wk}hCc2MrJ`wjoD8IR{b{}0D3?ohJvs0rYL}0bZIws_85B$rodQT*|cPQJU9j8iee!gMMMdpFjSvfA+P%dDkzka;rW9#jtB#g!Y^=pOg#;hbr?-`Ij+_L`=Bg|LcGWc6HjBXvuGl5khS{L}3K@PVzF{6-PjoZ8qnIC6D8lfwyf@RRyo4o~nC4du$USYX&u3YY&C-75@g#LDFeL84&F6nI(ijB>6d~4wevh4!Rkcpu*(WXl33KfgD+J1Cf#4dKZmX>%TXDnySYNHVBSqdYHCTI1Y)!C?h_d8Z`S7*8bHU5^#VXrPK{%*cT3@oUvcQjUdK)9%Vif&xb)#UZ55SrvOiHh-l$>N_<<44l&>Vtu6qGSZG0>cU^5l79_DnuacG)@?8mEX_=H(X7z@h*VJVUJLB{z<Oe1|{-HNXPHsc>&2&W1o`}%+DybdHEJ_ZrR1zN`bQT$UZ^j5aRm5khP;WY1kb~%3=dKVNg7wT`v~C4X9cuSR0%Hqg_3)h(o4nz6~{-r`I}oB4b=6fNTMrL9-Ug+D6a0lmnvg-MC<4FvpG}sQA4aytd$O-xLum$kLW!PW;vH*tZpzqA{9^j|SiwfL;;*BLiO+3J75*l!rc`X;@7}4=L&0G^%r3AWGBcC?X89V79}U1iGx2I@Gn7i3ouQjfzI!fRIV4<7pYxW?bU^h=sI1-heXUZDZoZ6A|Xkg;nS-1tRV8>Lt3Hx8$?pPR0^Ne^IyQ@Kw@91e}m-R?;>^mR)%`HPCM>yUS<f4DEbON^IeH1iV3oZ*iLIzHy*uso@Gik;^V7N+aq2Qa+uG(L&4qIFCQNelk(AVX(%wt=&@5KJ&F>v<rq+ePQfP_qilV{na_x0yGteT64heiXeZwdRtp{rEj>g66AF^K~vMzRoU!O5S-1%!Kk+_2?FAoecwRpxDilkm3Csvzc_BmBF7`>1v_6mwG=Q(qe0EhN0JOeVJCGL>;y}WzIE);>Y--D&QQA3!wW}UezkoSS0jb&fpWDpNJ^5fx5h`==+*lApF|6Wq@-y|-E3>{p60LM(~F}svK@LN!O~q)W2g47<+n~IEGpbiYQ|1lhcs})FHMPpdWsQ|I0F{AN4<v~pPJ_)%ijg@{$Msv`7}0#q@+|_f2%MDHG>}&joqA>_^S~n|EX8nU>$P6wjk>(R4Vd>;e;Fp*wuSrNHMb&$kmGeb7b+#XINf`h-fz@?7LQ8AVaHf{Z-81+wD#~=&xyy+tP{U-329Y4L&;4)r_I-<~vAe=sH{E_avjR=tf!K;>P34R3uAu2J!*qc&R6w6RA~QxcS0WHw)YekDFJW=fq#^J5a`gc<ba<SHG&9`9QtCfxc+aL?Wsw2t9=LW;!6tpJ3^jGxZ9Fk{~usd>(xzjmOgY^f2m#1Vm=7Rwy->irs3a5~lui{wA-Axnl!@Y3ThOJ|6ufnv}wjS1=N+6CbGWjKZdq8Nkb3W5&{>0H>nn1=e}JI>VQCTsukVDNH9aVI{wqV$}HD6GOz3(CB4F`3)`N=YseDVvi6cW1uXN@L<T~mcAafRl{s8tw%mht5&?HuWY3~U|2bret!vlFcm6h@xRl;9DiT28O<i^li220Ew$8AzCu}OBKiM{yyGi<Otrdpd;_Fl@7UIG-A%Z&4eFap>U5GVVsc>H*#51FevPyBq?0luI{4O8-kW7`RL5SOTRJbmM?Jc*nQDl$p727$LzU#}{<YVFvu;HOd7mC{YV)8Z%I$T#6C*rtR$1@26Njm0@SUVpoA_e$Y9unUp?vy!2=*#QCD6ihQ}f+>-M=VMoE1Tmy_|@?vTu~^Z}}}QP1}FSu#6&qaZjsJWA`Po_t!mz`|h?2CDy~q9~ykcWb}a-PvN`%H>X7ttvGO;`q4yx{u-Q@f@A^J3&&A1r%oC2JH80AtP?&jB+6%-)=?NG9Td3KsgK`R{z3unzSA-riN0Rljx;qnuuCe{mC04U;#@-@a%%Z9-4^7z9VL1*if^==wGd5*<xb6IV_&NHBmFChIBTwHi!T6BSlL|_Luf=FhUyOiLa-~7(}9+ft)~B0(N{VH3*YPu+&5=-iAgP%+h`1ol=-TzeVGxxV*R8hYf+F{J5yhjW5`^o1Oyc+EWYO5g=9fVGR$U}|ArZGfr#Z%#HM)o{Ln*-0&fBE>$~0#B;vE%)`ccdZcW00Wk1so6Mo58(NxL5=G?|~1!E-gVf-%pm6{jXNb1UN<5<P6Bn8@m=8p_{M*<;t&7L3EoEZ3ac&kS}HvX+-c5(-AWj~y=?};mf3_7AMCGmRnyJ@<LBbIavjp{h5B9dl-M!Y{j#mz=PDqoR+)7iqVDQwhQz=3<Cn^l`tx<zmkd3#OorOl5OUZ79;iU3-VQQJ|kyO$~OeTQ*xQ0ABtw8<sMFy289NSUSsOJUbD<#K6^0T(ks&eV1k)-P#i+ry{>!CN^ssA0AgE~*(@)04%@@m1Dm0D@<Us8i`JB>UeNDwM1u-_J5k{xybRplsz-(0MOjLvKuH!P_1kew*!}62yo^7b4!r&HI-%OOzz3LLsA;jXc~P=Sw7_CX%$l^luvcsD~sjvA+}qAMFd*NBU>78;(gDx3fJ`$f-;noC5`^V{MHi30ezKJDRU_O>abGn3wF$4eezV-g@bLBU4g*7G=2%g$QgljAbosVmCivz70NjBjPt+rdMm^T~Tf&0*FT0D8VzbmRV^(vqmsl^U<aR%mmI^Y$D`qklt|y@qi^KuNTY)ZuM7oF8Xd@-|R=yX^Tmu$!W!x&~+vA0FOi`D>ogBr>S-gRIn9$<`$6r5lxy1$&0D=z1oO8MRA62Jj;M&8<SqIo`lY7$1p8&Bs+~UH!HnjZG$8E|JB(CHTGMD0rF6`Ic>OSJB7h`bxywS_g=lU*xlTelvdHwlf(+@5?Ogv7<}5a(fp_|r{k(2k|T;jTUPRrfn@tjxZ}c{Q;YZ%ZbM84hVdS6TI@8#uuo)aaj}|45S*?U%1=QmhkWzbhN}cneIMmnWSQi!TYw#zn<bH|gc`Wfz%)}pQY)XMEk>Xa-e!(Syf&{F`vbiZynmeONT~$Fn$Hw?9dC%oI-A<*-q$R2_3;>p|4AlkSOc?EkKm<=ZqE26ErcUNaR2|W%a>`>W={qz{n4?@9abG}@;IH0yDkB_j3xO#Qw~KVKxCSD%Bb2<^n1NG=NSNqnp?0}VP$3bDei{w2Gdrm4%=knnheBkaXG^R9RB^d^yV?TT~6&Me4qZutQ=F+F0881HtnBYS=VyLW4281+N0<kC4TWGO<BSy^MVfuD*}_wC8?|=hJR(|QHE$#FJ!Q)pIZEIRf3Td<F%sZUG^Znx&GLWRQY=Ru1b5MtHM)-c9(i82=B=w68e7E^(XhjK7uN~x{Kfm4XC>Z0j<T=f5-_%iaFqQ8yU#^$T{;743XHL;ml)jj+H0pPuRgjT8ZfdjD?=;DY;_dL37BQrHurl&6@@=OYsw7g|Z0pdIhsz_@-uEzu`A5vhQ^u@4uTZ3j4*pV+4zS9u*@v%qIbsahot8adm(tAnIyB1&68V&#`K{*FHP`5gH?iyrW#{yC4(U)+DVIy?r~CZ#V$(0OkRe0FMBO0F=zUWnIs?9E?Eb0Rl7`Z^|7R4g*@TgQl%0ILknAU9m81+Ujv)YX@vVKv0<I)XQb9y_L=C1ynt=>>V>XJIQr02UZ8@H8rL8$}rQ#i#}XHz045Nq?2N61Cd}+E4NUJU0H}_uS#XBtt};3MlrRxvX|XlSXMp5SSWU71Q@d}3bjg5ZY8;DR&B-bb@{l~-Wp*@RwtF{`3Zg+|9$r~dEEasJ~)Fc>sQA|q<40$ygQDQE0#a!Or9Xm7YDQ~y;8iCR{M_a1I1@Jv)1XY^um^+{$)-a&a;SCR1@2Y{5kO9zq|NUn;#PS*`mo*8JQ_k)TMWf)n?QA##`f9P@jqVVk^U@ZLAt+emF>t`T5Y7I|mC-L^xRBFvt#Z1Kw979V^B&UHj4J(|c-l?*Dtj*S!<yP9nR&zneZgt{x~P>^GkorLiofsbqgHNnU@WB64n`-ssj<8T1FOd6oO-Ykt}94}H8zQ%M{t<8vI#?ob)(N`dbs=u-Gp?yCAa<Aa{(e1A=oyX&~EF$R3cT<4uvvFs>LEXDF8)h8v4+?kT(VV(}V!|qTBB|d7uI4EYbtt-89_D)AXeeZqRypmXM7pGOj*K>I9R`x?1O~%CxRqlP?p><0&yQ=^G`*~Fb*`s+P?`!a``{_UOF@pTE?9mw{PQFC%?he6$C|BUrc1sw0KyZMvHcSAs?IZ{ghLUe&+}mlrP)euofKP>9Xx+bb{cRfQ6=4F6eyH?1XKe&?FaQ`FA`wX>@_<C3#xM|xe)M2Rl9QhZmxS#Q=@64qB!d~_5F!o?2n+zg1^~G4sRB`XTW-LVIYeqSUmU=(5zhMqhu1)eTF%O*yBO%Qnux#2>s=2lg6JNpeLr!jRFbvu^!3d>cJ%}mcjJzqCjwHrQwLCs(jtv9<Up2(irJ02Pt6se8z~8~hj?}ftuyexoe9OJp#pp1hq*U@4(N_yfRSon7SA;2x+7cTnt>ZE-+K1+Q=@PsmYn8z2o%^p1f&6-GXbr4`LYiRf6-$6Hi;-4LZolnGBb)K(YeV(Oa4hsLfCy7oOySrs|ztI>5D9Y`E0(f)%R;@K|6hBPrOsjnP5v~-Dw`fZUEeNMB(8bz)_8jAAq8;Djm#NGdB9By&3xrCn{0vxhb{<lUN&qm9ww)QUE5$FUX&zX4)zfm7+8cyKPL!vd*-9ndCgIi&6L{X%w~zN1caXS5Z(phPBP?u93wIyeKJoAHrdUlG;s_(jKUG6Wof~p^qn5heCpjmWym5#-ke_r^9COCf%CK!t>`;JA&u{3dKf*Yo+`aC6qw%x8Q=D4~WSd<OWlAb@KMdCPW3|x?I^Su>evFudzGGK=x9IzU&2Z5-@vJtTNiQ9};HDq?cEI!i|8HN8jY)Oo&@{v@(7|LgDD=H@!WCH@0{7Uwu$0yva0#lgo|6N^>@f0e^%T&M9FlJ(IxhxtjNs%Ez^vWvybuas>|=t{jn#qntidd#3Ma5lCz3Tyw-DJF+CwN=+k)Bi5Yb16pM}C#_r%>0VtW0vIS`-(RnE8ZtI4=7{3xT5G*bTtzk}=+C9F+|nbsU<GJ^VwHeh5FAL5WUiW@)LIV<4N4t+S4v-kEr~M%t_$%rca;yv)H1fBH`=jF6S&$u2v2d;5vwb?ps_H%gaHTQcgn&)URuDyRm^y_z+Ip3D})>iF@BY~i@n=10>_FXvAlg|6sQt1?B`XSc=%J*5=34N4f1u8P3-CiC{xQ{4IbnT>P4P`xENFjdmsmNgly!egRs`m><1H<aA7!gNUMq0j$V`~71dw|-9Q}`@P;}fQ;`v3i)+UI@9qy&Ni)|FK~MkXjW_DbL5Q}HB_A4s#N?4J?evsIbw_v_<0sBt$_>NJ^|evxv=j!ah^SbFWUTmnYzj`KtKMr*swrIWln-n-3aOMv4}&c(k+R#A*M%G*uOGxyZdxmU$ld}Nd6B%%;+w~Sr8WHYL1oneKapa~!?CGJi26kM8X?H_49pQOi@F<G%RI&bL#aP0J1W!A=PXNFbXF<79Ifn6w{3JtdjIY}#YnB>o(Fy-d;cdeZGbX&3qs_U1Z&qM&XA5PQ|xvQ)yu3=z4q6#&B;5GLREmsM^Sbv&;tXDr)j;D27p)mSZM>*Y3w}lkwHMUL0V#|MGoAew+y)*qYM;MN-?+$jub}o*2I(#Ofe<-j57`g_;r(tvVO7%Feu#tgGOTvl_3pbz!w`1hiv<ohRog+1o{uvVa|3M@6|0p907~Y%`g$>*=9o^Hc{+BRl57PFa_W?$i6L#F-Ng26ix~vTm*#ciBkbUlIJAZEc(8pFG{{80<b@Kue)0|zL2y`Yrs&Ada9LYka_4IZe1#YYnNcVnFuZ}+gy5KYxYio6a1sxk1^pY0>SqvQ%qBi5>~?52ke^bcgZw6vcBM?Y~9<pK*P6>qEQ~s)gXpJUHr>h#WB!h0eFb)@+X*4o_q#ULyK?D<EeD8871q2zIZ7E-d=~L>*v5DAlUuS_r<ysZNf$wI@TE?^Y%01H$+yk1bUpLIp^ap5t~q$`+Q4F873KTM#f`hk%A<ugZXiPW4r&K8#SdO22(Nf6UaxW^6ORKA?Lszqg>QLX87XkcN2HzWBbD(FMrcpJ7V7h+a2n7GL5GzXjOPWq+;>;0OL5(Hi5>xMejlYn|1`$2vBcN3$oit*eDNF+S~-XlEr!mhYj90E0X7Y<7#)*Rppa!sN3#>!?Qb4tYBYrsa~Qk*HqbQwpB#kmo++8D(PyQPuDCR(m}F%$GbUs4+cuKJ8jI?G}LoO$~-0bB)cvy5S~<a*}yW9E(Mg+6wUM#9B2$Uxc@Wz`8qxFLFAM$kS|fiQ#!rIjXPV2Xy9rGwQZzbHNbf|etMB@b^rwlN(^_~xWiiqsH)33(x&(`?wIT`L5c?W3d=!DYhc%RqjVvf_{7gYm>!H$holfDi_P{qoUa8-$NV$)v<QntIM_8A3?^*Derx>;UK&o#x3PzDSTs46tNPnrGjYFT&I$>>e|!p=2g*i_1QiTW7ZJ#|TmtX^$X;66-jaKn!b6q@^%m5!KFJEpN1i+(&_VNI-h$EmQp~4~Ucti)YZLC4#gk>~wqqn9w}1<L1QqeLHwHt;Ferx2cu~8HHVZ2aEVZLJa&j#53wi4wrGsXG=1)%RBnI`RP&jgnGPfn|%<<3LjT1MZZ<-NMZo9fV;3oCo7vwav@LMQG5Sh`1bf1<Bu~Ns4RIE?-{6SEOlcS(wq&H*faiEe>CfOh3|0)bSY{}-0q$)8Zynah5)US9Twa8>KVK?iah3DXbDjH*ocss%8i9F}bu>cXNpFdz`TYL;hG~Nz1w*Ps&E&a|88UL?rDU6u{@5~tEp69)cYA$Km)~{s0srFoTB{NolI<_Ec4a*xqj+HrpH=mY6h7?0k((u3>H4j1dOn*6qIR)YW?upk=utVdYxTMOoFE+oYMp8u<6U(jSC&BTF_cov%W9QDvS&h-gaXMn%9&;DdD4q|sc$Hm<lFu|s3V@!Uu&rDd!6@bRNM3eS)6C8ov3vek2QKTAQ9wM#9!`ot`LzD36mgn05;H*yxH>zjg(Gt!wjhdr6RKtl(YFKRI3yIyRXXCL);33|{Fi+pP3{ZQ{vf@jJ_}P4?Ie=wh2G}mfY+qVg|;4ZySUVwkzdfzSji*ksj-B+Qw^k{fgZp3HK@|tJ?>(}NcU<aY3=WDTQ)pn2DTV8vIOs~vn{9uC}6d>5oZfkBZPjh-)gL^o`UMBL0J^8nopUSYmxH0AU?DyTS}joB#yBW7And~{+}Hbusk+r9`TL>Dz~v^HWl+qbA?Na8g_-vbzOOi&QYss&4y|guEdY$mtpZjf28%8)ZbAANv=~zhylF9MyfSroCjKUZsUl~ICR56-~5nqa+!x@YLE}<o3JOo#fz(HvwzBG+YZZ~OC36p_6{nmZwbG&FuFj(V|z2XV4m=lvH%vOsVUu1pTUsmz0&+;2<sLWSh!C*bB)z7?oM$eT%W()=8_Cw4m>5|HS)95&}?YLCRpCD`*jhEUph)MZ6qJ=B=S8MblE!+=dhk1uk||VG{abY$5YXctVNttmn)*r`f7$ARw=xaFO{vg3B+(@z7^NA4`tAY#DI`*%r)K7LCrD}&~o<DsfdV3p@{Dzkz;jf^j0F>NF}4QXs4RaN~BOH^HV?4)Lx271=y-bia=0;Ud5EtQTqL|75BevB@f~G9dkq1(Z6TGSl>7+Wd<NqK5`_sqXgNzfbpmG4CLyAW^6nO8+Fi;;ZyXN|0Kvja=?1BX;?J@|G-_*Ek%EbRfo!3&GuDr*Y0&gD6;nZ*=SXb?y(>Vf^@wBnjq1sFuZqB=I2~YN@60F#yq?Yw73APC<l^vX%(i0f*g1B4JMy}>$~R>DMY*;Cg55OdU0>a*44z1l5!31X@EFX84X~;Iz0mzNDdltQimND43Ivgx#R{c3q;U@)$j~fYlB$2X_DOT+XZ{xr^C{?46Gi}`DYkL#eY;`ia-ytN-RL#(-WO@-SVWQGexEXj)I28vwov3gOE;wf`<5MTP@E&7a)7(M_)8K<Z+Z06!uSanQ?clhcfS>X%OAa=$TK;qKTlLOtJke%S(#Bcvur(_jZ~Zwuz4kFKM%OpRSALnnp;)0#Ku`Cu0ClS*W39e?7I!b=9&WNDEy}MEzi?uGUb3u^E-br=jK*_yax5YywJo3obgFnMg~qvn1`SmKWHeP0+HN<aZq)f=nZ5ewhoStL7+Ejashz<@By2K)F`W&lRdW5|P~T@GhaeSwp$%om}WLGTic3Kztrb3xRl6Te&tmcY&euz|IVKILk`jA9zAOku`|(u4kE>J+!~v5U=-@KJGrS)?1^C4qg*kJ=Z{eIN_zJBr-Lwa2m#0eISf@x`i*24Rab=c~6av(_O%l^t_92)9?5fThF&Wjzu!q^#8#TaUaKJD<6-LrvTuqfIcu1zXPw%8)cJYWK+=c=&3r->Jc1QqnJ{=ib3*!KgExoikOu!c^w2+y`yAqvaEynAm13YI`=AHJ%_Zh4aaw2uOJc)rbf$_*x9)hel<#ML0fZlz5M-_ng_s5#42W+Sia9I+NR<LTL1DEN2~S(+4lrnK6(CH<y!8(1txxh+~2pck;qwQJf48!I;%?>XseX!)o81K#i~P2$_My1KIQ7M(d^W{*4l;GTA{RYMaPM1OaM&l0B{il0iSAQ*c&z=h3GUPFq-~MHZ~`?%ZAS((C_#vRPKuHdKJfU$WC+oEvy)!@y6h6+y4xK8%-Qtd}4}eo(+{@XD`wNtag23cK#nM>>#Es4vL_?dY?2f`&$q<QH5pssBp+JTZCF<$0OgP6^bbbJs$%=>JDVJnGdBwf}I?ydfG=2VZ=$WJTU!eoiTx;nu$S!fC3ujf!h&zq3&&$>~WA9zEN5dDL;0)g>Pwp|Ew|af=duL`}u5W-RDCD$wpSIfzN%VXR8u6Gld$)*vzYnZR2RSUtruy$AtN8{0s_UD0G9V0%N@yR-m*sZI3LezC#2ZuV_2z0xE|ZBT_9T6ydssr;#i^YDV5Kzw0@Sp>Bh2thkEXV`wgws22!8d5Q9z1B8L!Rw^LTs&^)xq447<z2J#Q(i|$L@d;+U7$)ou35g_3ZFJ+?9(Ou}=pOIwy&g-8#~U8D-HmguaM_*jJS3J-hPEM@;jbW_le8bh22wJT^|%3y!{?>vCe{Z!dZfDzi6am)_kI82DWWnhwWkchq~^<SJ%pDj4H*M`<!Rk|q_?=K2AFFHMMM6m2Ls4Hf9)Vy+&Y6fe;Vix5&mAlnU8V4j)awCz{Kbof=WI}{7cB%`qdJ!b}|I|s@$FgF@Qt0fR{6gvPJgIr#u1OwuwBj$vRY8<AXe$RDXW7$f^7s@imd_*ngcD5NXyhO)!co@<K~Ic8CBjPeaNUHII{GiZM;|4RS#qn;%b7O5s?Vj)$%>LhQ!eX#rUl!8c;TP|`XJPD%(TJee^yQAu4x%weCf)hWM#MRiUTA|q*qKJ!Uj$ogdXdm?1h#`>N9sq(M*_xMSecbH)1DZy~?sIj*iID8(!rhpDb5x_hw`ow{yGMiyk6@`Z<ssIe!Aeg^I3p|1wsA<m744%&5u0mc<vxy0xd1@?4#;AZgoJ3{%GZtRGHqhQB)ay2pvc1bE??E(ghk(s=^kBsC1<j*}0wLs=-8&1$+33OnzRv!Qnh{RNZ%Mn>&Om^8q6FG27v=yT@4a}OgzxU)RY*6Fx*~;259PbXP(6rUW<0y`r0{Y8trxr8(Aj*g^{Q-vm%oYaTG{7gt}(Gjfobx7<N~5tXR6N)V~r^GWl+WjPY9Vw#DKmf!riMacOC#i7u(6|j3U)o9kSv%YO^~%7v435@?L$sDTj65D<KJqF$!Znf4=QI;2Fsijtp6S2`>4i;tV9tl7#RNTP)MySAKg9{nD4Bj5R>9I-lea3t-ifjw~QY(utn+SJdM8xwYU{g*o)PaG4T)f=}dL6fXJ5nV?FtE-V5EH3zR7TGo@d!Oteqdb!$}7hv`5>{<<D0GH?0v}n3vO9I2|*OUnDnxZ5h?oSpga8gA7Ax<Mm&b`J`>=LT$GV46*s!H92Do&*Tg6pDg9mE6|BczRQy4AFG3DefWpx~ILrCVy?By!Z1TD^``4Bsdz7Q<k;a}`)F1`aFa2*rj)+!ff?G-}4<?u11i_sJ^BOmSrrYDR-B=V*+xhL9Ea82sqkf_86zx|42DJTZRr>y6lfXBA_Os3Lkiijx!^vx+wYgB!cK(wIySGEmRmKI91wJkOU1TSZ^jD$mvoT68e%Uw#Mx48O-L!obADIebl%VDU4PQ5q~B4PW8aqK6q#!;brT0!h^<pt8~5u_v<me_aA^sGmh%b~C|r!%Qu&q4!JHf_RCQjke5ii43&^0?Q(LBsokCo4akjCGT@be%+n&&POusO?J@Jo-d97z=-#d<!6eMGng1mlt9Ms2_e-MP&g5a3WqABs}Zm*2H*poZT%r?anXu9LX2R&(kCUTDHhkSELv+Wc7W&vdZ%WFj~E~j-Tl|HJ)Oy-y)~IA6~RaJfv+P0Q{jT{1a&|om)JoAuYrgNpz>+1se{k{VQX{!K>JtXYLQ`NrN;ZGB4hpyZVH_f)JU=f4!UF|AqwEPb+!|Y0tXQK1kWMd2@Qm-6`_H1iBI;KyuC*=D(P*Q^gk&UI~AQ#)0bga;*Pb?BJbr3VZ%JmI&w-wu{Z5v>Te}!9Oh`{8oIFQ0@kmCqGD#S@5DmZT}}z4rM>-=epT|VR{v=IWuCRaeM1|T)gwW5?2&_U24aXW@7qBbYU7m?KprN-GS$1Uqmr27(tn1%7mNr9xvXU3MUX^O(uTW%&nvsA@*1$WtSp)K9KoeE$GXib#iD`4ak18F?hi-oUOgLboj}1NfMAi)=`6%0oP?AXfnjW*m>Jn8XH9`9hi{)&Tfn)UDyXtKCI`{hsru4kjxLXR-I-iYNU+-6C6m`EgP>wZ@6qun4<CjITp)rMVD=_ip>9n~BG>5kETKz&6|R?^aUGE{zG}CmlLZclf^MzJ+J1QKL@Xvw8f|2$zB^5%jAgrRn(op2lEuf9`f;mW1q`BXQ0sFclu1+#D+lgQX)#&nF+A<P8*v$ag4Shx+rBn@cfT8N`3UQ2MbK!)B1^~z!ay!~r(04MO7s@eph|(RP>xV-B>9j?jZ3H`A0nSdE61RxbFyo-O!S|-*u}~ju|XG>s7cTQao!}q;zuw%-%|>5OTg-rN2H4|h-8`f+!h-2U3y@dhOMHAov26IF92w8rNY{@gyQ0lWMzfTqyd{3NFQSOJ(Tb3u|Ng-8Ri<dQP4M$>y6x7lnhh&LR=cDt64Go72v5$t~a+c13x81)2o4A&WbX}fBS<$U~Cmz-c(U^J)UyM{c8I_6J$OcEdM(c*hxj6b;$Ts6``np;=s_od?Tm9$%H|qRcz7a|1fS_0PJ+J!|z+sDK93ZA!ROusBy`B0bC_;z;p)7TS?K)iJiYf%EEZyyJx_x2R1ads9^<nBTf~fVKn6dFUF5@zUW)v+rlrhFQ)!(iSKPDt|`yXOw31-XD9)-AT8J%;!F>xEV<m(!EMq4pJo@@#YR=e6Et&Ua1X$N$@lE)eoA7WeOHM96|K>^@m*Y>)i9efUcZ|f*LvN%aCc#$5o)@&gcw4XoX8r7ZT+r_ywGT4T<N!$fB^nW1(Q&Uq*e%nl$2mgyeL4io?(T8XjYoY3>waBRIQ%jod&QGTRXzi&Q@is+sLu6IZcpx*;epk6Z05P34HINRu?4!-EIaAAB<u0XWP`=idD1L%X-mG{WK#G<|Cs^NEd*C0ZxI3$lu}kvi*)I(l&)TgppC8S{-EJHk4xw`ypj>M`Zs{?0c)&@-jGyAZ|I~jUf}9%uW^qk;5pL+I^D1*9KDigfa^nE)@VDJ_sp{CllEyakWH5ay5r}^+@PXO_Zi85&$uwS0fa(Ikk#VX(}`pqj$@w?rRisnZ#PP$|e>8vKW>JIK=4!Wl`<V#{`ZOoJxHQMT53bTzI4WpF=`zY9-Y3xt|@Q@oF#9Zd`F)u|7U{57QJ%hpS+tXDtY59;tI+z}Wm)xT;J^i###Z`>sY^XBC>J9Cw@9M5r?z*oO9~LQ{y2pxnGx<HcD~ybJ8IUw?v|JI0Xte#fee>=-5k;K&X4lmkW1`%EFN9D0(*re2LgVEm*SmuST%5MHGR;uY{WFY&-$J2J`o%_l80ghoAfg?KM2NYItRK0>N3n7t<#aE4UUYZq9=_Fz>=+~MB)yt!CXt}ZRGgU&k=Xh~o{YZkpW!Qu?54!C1?<}wZ=)kNu2hA8EteneAH8%PkuA+LVM<|WE21LX|5M}i498;*WUn2rMTk4~1F9%eMgs|>JR&^AuV?mCmAh-FS$eAg)!7DrATuvKxy|AR>GJ{XF=UhGUp^>RfGtPZt!SZU-9jdEbX9-+ZO4|M)|!PXuP2<#!1C#OE<pAod9z}D{zOY|ZKPcnz9dMbQ`%ps`0hBPEU^=#W2k6=1$2>d0hLabhpDM01@i52Yw(brw~5hE_haCcndQq<Ff3!uDPESb<qT^@#6ct^!veSjj=nz0N`TXrIQnB_egowHDpIBloyA$RJ0*T2Z_Y9_!T2QNe~0QQDr98lw8+Tv=gyUvIkLyJ+s*8z6rv{~HL5lcl^7Ga;vMj<vhC5k0cVuXGYAS776BGX{dF{5%%^8wn;^ML*r969+Sy2Mw>(n5?f6+T8SbWhHo3)wBtD??O<5e{%CM?mt8<Wibb!GdTi1iZhdaGG990FrXNE8&`SXi%Ixa(uv9ZbGV4FjLKp@-&G9yf2dE>cAe?-{q7g#~1MjcmY;CeSs%ox%%TMoL)xqbM`Xc{$)8c?22MvMExJKGpX#WG67K!r(ClYrh$lcqz-uH!V+IP20^eBZNp^x(BYi)UwQ_B>tc(Vf5$n+j+9=gT1O&X@AObUpy(zAcMX#nd=G$KZh*728NSpgTwxn{!RbHaX#b!T&ZR#gwhIfRApR5tLNj;ZpI?I0t<dirKk;s}*i!U#gE%O_UCC8jL(Ev~x50HYtd1Syy=bf0?#d^pO`hE&>!bX8k4KwS)BS_4%XSvceL>cLGED}cg-UD!I<`GxOkU=454T0bM=TuEf)QWXK46o}bVtIr1(>Uyh(x5725Ev8Sg2KsKrJ2<^kOoQn9x2KbJ1AB6q9Alp|7am!Xm#&PDkmp@1|XqG#&_!q8bdHng^7q<~=>oAk7A^(u+|8o88T1jDtO$ty|k94HQLU9B-bUo7#5c{4140)}=nJ-CI!_(P?LgBe!o~*Mr}Gk>Wj*nX&|ZBX*bS4sgGuC|1*2C|5ns*35)X<(VP2p?W&Q*1pFoxQQ!R98pklvBkur+YKVc?g-#rfZ`#Z_H(iatj%m}KEe9ixwqF<MQfifqe7~t+fa#56<kq@+E!Ea)4*;De^thgcsWK7Xt5O2*r6UGs_w9grS?9h`<ob<qcDU61fIE}{O2I>AtjYVz`?>hpF}~(Ss)s%zh}Q?_i$#|T9gaDzbTl$q~}*7?DgjCdGUiEzm!r+!Y~28kt<9AZ{PZ^ChFfoct=8C1>VQFc&=eD2mLz~ZsTtYUCq}6z~HvQh`f{Xc(loht$JcM1&)1Vo7Y@wOdI@o6P}Bo5ef%EPCQfmSvZ#Vo%TtAJ4bMnNNOB$Y4WV8QRnItxaK@^7ciqMMS%-n+7>IxM+d0JO>_26eC}=^J;cvX+=CnAaKJ>Y>Xrdj*^lynaA|^lI9%L<;eL!7>-qw~5mjJRV=;vM&ctfFjG4m-`w>AN-v4PDPNX*v+0a88xjlcz0<AQ%T1JvhVipu%byOG+Q$<8LSLgR4o{}NSE3&<(aUiy|p}CmAseia!fAs+2fGN^)E*`=Z0(3>d30d32*C!T>;!2q;4q4-)27xw7Hq$C}rPr$AT$6pHwSiP-0=c(}A9F6k(%>ah-UNkd%v*~>z9FiRET9nIB|wQeD#tgSv;)2ZISX@w2xe$65tOA!8ApXK5*}-w$i(R{G7lfA!UQUS50?n!>0#SU2mrK$h4QZpLPH*!z3D9okjd&B2DrlVUBih31BmcujGD^<Blm>1i}g9);+>6`ZQpnRqc|R3sAX8o+(cm{wvV(POYGLeKr_=_!fvG{QpSJ8{es@^b*&3v@s<s*U$zmM#^w}yB;oZ3iaY5gR(AHOZ_|FTD<AUrYzKFR66^5u5nC0c5>jp}-Ssavb-NO};u-3&NiqR%AH@n_{b@Z>-$DuFlk(B;P$Cmf%@kv+Z;sZJe<t4ODKrDEAla)pj>mPauo_U=uTO4FI_Z5@zFUb%@*xdC?H`AN4ZkmxvRrH%dUiDix%dr-Rgg&WA117tf<zyzSQ7B`cY80Cu=i<#n4_^<o2?vf{r#Cj92GjYU+~oTjMz=~C^2pE&iaZ<<RX;Jx6ACZCgTO7Frq|6=s4vBx8w%_g+ZUpK^=!tX@awh2*6<`*A~67vIN(X&f5}kz8lV#--@z7vw_Sf64-h$6bOO&P7?Bahv9n|XCz60B4Pz>21NAe&3f5-yVA``2g|>C;_O35srUxY^%C;9%hTE*HyKc9;mRG1{HrM8RP&DTPdZrB^#~8K<%erteeD@C)SNgjn+XS%eZI22t`L}@Ff?-zV(L`_jP)ZtplQAdhIG&dJt>Fg-ixVXmiZX$%872fi!pe*Iu7~IEL*2V_?l<2GKLu}HlKK&r#dP3TL?l4&8ag$68xC=5m{K~-ZaB;_5L;M3WI=bb_#=1vj$*jaUDF6o4Jz;{_G0}H`kC|6Qc4pnv6TWrb5%W2s!ataQ{TOkmpe{q3H2dRnO<LGPPRUn2kvt+n<>>?s_m-I2Ol-GA79Cg$Jl+F;&4lhyT<+#HL-TBegI1)A&E%-A<PUX9Cg8_iiMH|2$3(V779m>EQ1}8CNgPZ}!MQ!DAsp#ISw>d1+rxMY1ELYmNQ5DC85Lgi~;vvIGOvJ&rC*iyP$xzU0pILc~&oPk8Zj4~ozGH&2K7z;bs8W0E<PbI%PfVMPI3;Xbs2%+XvZS}U^aZpv2gBbtLH4?^hjVSEe*pypzhu|8weWr}Mi4C-D9Rz-T)&ON?`u89S&x<W-Cs>F92z0+O^@6s9o+j2~b^g7GZQ&la8N+A`zYXravPEVCPkOPKI9UIsUv`dk@dh%__aRpQlSpp#z%vw9zZn~ArL&q4PX;O->!{nwleW7zXbrgSuDr}hfRTW+$LumGtS*SP>ytsWJt8KWrr8f<K959E$@e*f9hRfVTbJsnwRd$L7*%=F()O%{{$e7ibr{W-S6i$d;P8t<PRfOX6Y**DnJ*K>}z51oSJa_47w_3hj>!SU(iPK9sdIO#x`TAb%__aPO{=(R6goBy@Xo*^P{OL>C0^Ebri2ns`b=2ZJcoxm@72ufzN9RjtR}~K)E!n6YOm-ZoA35A4MY$NFo0|G6##7m{Ifp%8nOGu!thgeL%I}wYa1DmPBtaGP|B<2-<UlT!M@u*kLBaZwYSE_Zh?86plAL!Zu;i@<r54u+dujB|&MQ{!=SmxRgdIY@0?Cx^|FS=LO9RSeCUB3j_?H<5#^BP+Tc<9d!q#pfU~l1z@MT9TI|9{ha*#$wboc`b$G9X%;BvS*Fw8K+94#AFLHi6MBHOY`-3|pnWH&(U8KTmU)sF%Hrf=}1QfR=8&j(#)0gs1+U%8V^GNtsUB#riy62=(AGlN4Z0wMxV0v|W6#`Sk|9Oa<zM$=BuB%r~uc8f2msHN`SQ}S;vy(`*P2da-*QT6&yU|YcyqfhF=6$4_V(J75c$QC|bA(`Mr!T#2msiqGS9eeL^A{1J0-su>7_k@&txw*YvPfPT!)A`mVoMMHLvMvqi75_zmmlsHvD@nSjZ7a%`Er3-k=IzT)%3g$$m&OKF_=R~F=L2Qd`<99d!w7Ed1@%kQM+Q`}V#TD@{)tpZd@{(e78p>NE=vb5K(H!LKbe&ecaMd}CJvriPLWOEJ6tN;WJxX)N(rg<lhB47=Y{T5=^cG)pbX1rr6R%7fCCO!4YlKHx`4W?wp1$10i@VAXL8D?ZDs2iANmR5ICXc)y@3>E=kY*W1=>6pD1~(1?;Qf7I2se?grjZhrhSO$IuiADb*HILHMCoaT@1!!KGk^|+(|>kN}5Df2u<Mbrg+kNp65m1e$w0amc5!n`K9#sDut(FwkJyeg^?SJls53$LMbVam~6kmRUy$}O~vP%Rli>KPc*YYAuNx5dnumO9c-o}BNnZ?q=KLhX&9TTsGL_7qB=|NS*!Mnf|SZL)4y2Y(`;6i5SBPeBp^4g$2K;fE~ALdX>rfx5I^15t!6rRdeV1FY$w`co;QsgkNr)bLT8ixVAQ+eBtdbLXNaYoa7M`>hunODFscMJqAe)Px=RB=3qKu$F0mz0B>BX*ifvZJ9oY{>bvlbhPbX3&ZPK-##!ixVnj&ec5##5Op!Z$em?Y5_uSbkO0JETzVsK|%V4j;!INcx`C^u4_x?N3+XCbT+Yl>o1qyGz&9d!VhYNyjVp*$V5k214M(kWdiC>MzA?B{9M#p16O6w#^q9HU!yqUJYIn4&6)P*n++FBS=&s2JgND5-Xac>Mqo@^MFk5&SSBg%Gq*(iQ;G#Q99Kg;@yc{xdSy9Gw4tJr=og9PHW9CGF@`a+KSXVN=Rltap?8x7yVQ4iOwJvkz4C=o~A8W4f^Ti1L}6<MY!^a>kfRe24Gda{Fq9w`@w~x6=hDgmhCV#528n{k{{htxu#2z1f<gj6GupIX!|(jJn^S=}<HMmP`j`C|$8H{|=#5E4(uuW~IrHbX=RodisVO)-dCZZ*dyAlv|(iLvL{jr)j5+;+U!w8&am-el-?FFo6s0FFU5dGyL4&3#RUErj`PdzmyW?_>xPGc5hEQWqdj<w53aQqmVd`TlrWNf#gAjpZaobY|u#swT$iiL1fv^QOEzEw&(v_xVt|vR_-(`-7cfO@@e__lSbK9>}+n=-~e@OnNg53W!ofgZf4BSYL(27GlTay*{O8rq`1F-PnR_}E~O0~$e|^a-q8jbBmntYvYD}AXZ*WI+EMLhcbszav~ez))=dYyWK%^5KeFV_brC_jCbcL=+h?7o$pTq!w>)42e@ixVI{SVB-p-5H<IC7U0Je#RFOh^?Ia$$!>J$=!`S8eWeBcNXvH*s~=Nz?`n-QBW+oBxNn$vf>&dxH<p1tYKF`pxJL~efLJb9x{ZOh){<|pYS!@<!)p_%~321Ep}-QBE528i|e;MkBqr<^kMb!=odFuobmp@4_`$|}3Nmw6;!6hLidsJ@U!Lgn08e8ZCzji=#Y5E2asXEDLP-Ml6ij!x%oDJ094qcc5n)3{m4v1Z3)FNZ3}C-=h(H~gOvfyU1uf)l1&fK3ny6Xe8zW0;N2xFvMi2=gb!;%9U22O*5W|5vjE(pvB<JYDG?P;1V~DfD6hf;V<C3Kz6TD!)5M%93A}3X^|EpMHk*OX+mVNaIrxA5)Z^WnesXY#i`y#q4UNVk#LRwpY*q+yGuz;=%*TM3x8|<n{tVuS2!<o0yzWc~$FpHOF!79LI4OPAT{7$RVAL!sGE&Y+E_?qoVN@l<7I$`6bKfmt;!n_?60Za$)&;gC)Gxc~#awWQ)3VU3(R!M23@*q!IIq8O@t6C7r(%yK2bR=rQK+q}5qkqR&|>D>)0qDvaYST;(n%pGj+VqHKn+v$(9<t*^4qWJjdWsv!+aa5Lg<BO;wf?RIyiu4>c}s8Q#|rKm=;IhI**mA9h2Mebg>X%-bxRBKYDRFVN`Vo?><Bz_h_ibL^1(;$ViqLX55p+MLwUx6k&6%iuZm0C+oAhe)S(`u3iQxj<*+PB%X+Cj5$Wdt{gLP_y-(0HVk0;&{OB9Lv{z9{}uc5L3J9O;}hlNilhLh5wFmK&p%l45}<>69?i?ipVIj|Y;-$d3;kQvi|%9<f#q11E{Xja)s9MZ{zjvx`;w7&xzM37B?IysdEB2m{w!kGB}kmWirVE4<h!O(+$Z3nhXV28vin)3U&VR5#dZCle%;scO(cw~-}PPl-&|T0<fNG&B=CZ9tIdtQA2?Wi>WReAQcwNu<J)@&W4y1!VfHLSl+(!>QF}Vb!fGD_eEk?$l+tN->cFVnSmgV<ZE_WpRB>Y&trT%R&HXQCt>XJv>5|){F!&9|~A>gvj8qz?c~zLUl=40YZvi5!|$IYqXq|MmSvrM@A~#`gN+VTWVvQD^5hg>AEPmA;(FO2natUNPJcr0a6*fS_(}~6kN}%QB>vRI3@G<6u~d$W>^SgmUAWDZzB!GcK%#`Ak!sCf86qO={?u|F&X+k50=e7n_>&Xn7^HF+^$)6_m*)-jPeYalpe`*<L__%BD~cj+2EALZ`Y_=RH4hQ6^!rRW=kSX1be515?eKPq7S0<WMU$5(lx>}t$1GTfFuic7DDNBeLfVmVxq2m7$7`0Fg_z%SEG}KpVmcNYpqqJ*W#hEp0OR{g7T)9#YD+(oDZdRNMlQl5BRY|)2(>XN%auW*!h8RbuKPEc(8PgfL`@9>Jkz82$6Np&_)Nw!Xx{3%x1(o`Y%W0d6U;aFbK?k`A*lDX4>DMF@`7;lOPMog2jmSHL==Nk3&nx>*aN^P^b%vh4YSG0j(CS6q<)`AP6XvFaQ)55{TsCa6A}|hG~*Veqju-fbnw%hlr!XKk>)X!T%!T9TIF{=)*!5K0zKa(j3TksqH1B8*u4@Ama<hybZ`B9xSxkRZkFnfplz#5!Harjd`vxma+>l(LNfO`AZtuOvqyN{&}ImgA$Edd1S=Zn>6L@?`0ru_tXoR24aKQX??orEyMf9xZDk@$TtgZ!%#$PATbOJ647Tc8?5GTI^0Eia`&PGI1rwV8s#OF_@7SEh<GVTlXg07>)0*ojx9`#Njm+MChFpSpSmH_RzJ3D!qpeHHo)3jRPmhw6yZaUzUB*r8#@^Jy(j1b-YzDC8D?Y%r*}R4$~aV={IZ{+BQ`}iA3sLYe5)U@yM^vf3mT}s5F!N$noReICv=k39VOVrEQKiuudo0gsR&EA_F!G$(3!sQJf@0J1$cu2r$1sBrFi~$?3IdVkW7;n%Dt}AOrA-_WJP=-w`DgQ1Zb$x>iTY<=qF`bj5+|b-$5iPa%nB~89kWxw!spLM!GJ<fUQ1oZxb_^LIry&p(bwFe)^Nmp$w0YiLpm!b{g`l3TPD0ojKSNIGeJQq%M&2!m|p}^#`>}zznSDCh`Sgf;@xZcIkGIbS*Qff$ea_P7j(|RXz)1g&?y@X^KwCZKq66uggMwK_TO;$Fbm>TuS39Tx;1!`eU&YaV0n9*5)vZPaeXw$yO6~Fk(-~0*db_3lJ0rla?K{%ZaR7soBr+Hopft=v0Sj^hP_i=4|}iuQxo-t$&EQN1^+#9eNWaqMq9QTRz&3gnrwsZb{N!4%_zZTqqB#s+)STKLFaGn;$NBd%WCL+d-G6J{n)x<#&zq8ix|r3cHC73<M<43;}DwaUf$U1lYY0g*$KgNfoSyFT?@7jps4i8h0iPjr3!SFSu^CM)FN9J!rhjU$=Iy`~C=5*Sk$1+L>G`GkPR|i~E#o_7Xhw^TO<e_?|sWrZ8`%Qc3-^Fyqn^<I+)ZAMXSd(}(Ih78>`S-1Ge|yC+Smr}%gjNtHVJH((&*d!Uz@QVg^(Lh@V39t0I@EihCpqAX<Da6fLi1u0ePC3)^^dpMG_RFY<eOcUOHN|!OR!>6m6aMxu00>NnDKx_HfllgIJVG6!m)R&Fh)vE<i*Qj(R+eHG{qX*nfSdZxWnEmXGuyh~|_Q!!1io||z4|2iS=G3G@bVT`sOsfAtO=iQ!Y6LZ8EVS)FFKGkw)r_JxHE1s}=Y8vp<-+xW9c3f=xN9Jv;3jNp+b-bz#1HBh#9`tEiv_*RCM*3zu-t3O3kSz+*3J@7h?(R;FsPXi#!=Ol)782m$h)ujn*s(*WU{R%D5RQ@YZv87@47@Z;b-yR;#xO_rog!FfIpr|DFY+JN`z^clMe~w)M>mVHOp)t(=@v6eGTN4@-`7)O#29ue*{A%rNJrB<A?q^-+!A2+nq;1y!JH#dIMI);SCcahiaX6BMthzk+zYe3oqv=<(7o!)=tT;Y@Z7M#(8!0m&S=GcLhGd<-d~>S3eiovK2_7`sPP|*b5QM@`=l4MPJcH!A|)#<qH6?YP2%EE~ZOL40v%nw;))taso5YrlAs1zXN~HB^BC?+XJ*SSCJn?7W~_AVI}LH^(4pzIG>k5wf(wE@@7pj8Gx(X%T_~ikal|~VVt74x_oUH?)CU+H-{A{Xyf40u!lXe941qI`^s@XF>oUsw)T=F;@5Us@e6*)NLk09ObWt%UDRxI(fu5B&6?z5O*k96+A)^WL*7BSs&u#cN$_V~ayW~X_eSn`;vKk4hzwXDJ335}rlL<yuW7O);dt_9hIb?b^@q%FopFo48D5G|qiO`JrIkVu$DDLGN@BtVGKe%rq=;<eP@>BHZdCYP@VnJObDJ7Xbder&$C}0^I`b8xO;WG<@f763@72&MWe$zxew>#jn`Hx6uQ>!Pg@+2>p3<4_&nxYdZK1_P<qHAv&_@Ej7m2y%)whJ|$uK%j9`jf`Cp2qq7qU_7y;bD0DaX}yiY?GIW_~Jxd!we@iOduYhz2)?31R}{bjW<9q41Dih{Q&+?kTvlT@X|`%tBKv4&!fLKoO<EEVWfT#6(k1HhP4MC{X_<9zy~44ussQ9ct4e0by*y#1E8Z9?Ixg$nb>8EofKhd62X+>|>%gMQp7Gine$<nEwk~ScDJi(y!e6jJbv>@UpmL2hv;X!gabRPWdu8s8ykcZ=)fSaR**ZPq9}_QbM-6^eHh}r?J-9#DHcPvtE33b@49d?k#MQ1u>^jXDcx=E>PStUw@Pbf|}T{Kj1=7>A5>AGjVNRJS4t0+Q&OvPax7(KvRaEPe_?ZIx10u9eXTiF!Vv1T#9=$!3=&jhr7VuO;nn&a_44BMlp7~{kbSL7EXdOAjh#R;|m@0fKysH_X#s|bPZVT+`H2OVcaDkW9M@9Mlt`81)6Guu-=If#4s*bdO56oH!4kK`ii+|cId}lwSe_P54mm+?Gjb9Vhu>^ZQk>-ZSs)J@R@NH$8lXtxl-*W>I=yq#qslx?qz`0+2)Dpbtsr^e3k_}8o%kF){>E05%2WG4!hZ`)k+&NxOA*Lx!+L-B^1%4h}GZ4lpW}rpsn+_uZYII(o9kU7>82Y`_(Z*VU$jt=4h~9m7gW~1FvFIZfb|~tDJa%Jk%TtPfXl=4Q`H#{q<W6oQQaG>+4op1_ApVpw(CM%Fw8n?E4!xN-pj<dax*MyujGmJoF>hTa>YYz=nokpPNXfBG_jiTMzI(6uMtUZ}JMA4NJf|Fx-|e?+oE_0Pi4$rG><%j?!NktLI+>AYG{vK08MEm$x;P3$)lwydU|JKoLMQWioJRX=mC)Bt`lA8H0}85La3@Sg%TiY=bs0{%8&cgf?Z+keP*ECcvwwtjITLJxSw#HF(Q2+w%R`C1xCX)tbZLDe~d~Kca}vy|$FP3e<Q1`4?q6(9aklIe~!b*cZTQK74zDiUf5Q2BZwCFikCJVGJX68oQ|}>N?4c%v-jryVWDyGarzakEPK90CkYWotW7TV8`rQ<)l@`PG2#r29^}Fg};ut2dl#eo3$XNhJ|eNtSl_4$|T^cgPe?ygv_Y}7;`HqCK2ihyQ)*6GM7_r6X6*2XM68V+A6?s*f>Z@0+x+r^+c^s=T!<1&Pb;(P<hVdbp?TFjU|^?Pl@60(h7!q@$|$xncx^Psmw8G-t`iyowJsp%@floyiJ0setdR6Bk^EtSRY^{k0>bJZUrNB!d%pKTpaT^O^gd?UA;7>hBo<5%Q8V##WJOs4S;65L*1cCwLBl`Jq7sbz~h{W?bZkV6L-DS8$Vh4XM2qH(5lhJS@=LXUH!AdtJHTvoDOp4h5xd5oB*rSo0{KYFa{k3MM5*R0_|9utnd|xEN0y5k|?)27z^$AR|A1*7A*cPbj6Xrt-XM&P(iTrM15O|Phnswc*#R;_<8kht2i=<)yP)RbgiJdPktavIvy#wEzLDr5nKidpSG)_95l!12ngTN@AdMM2pj(-k17IMih5^#9JA4U=w@<e<Q0&#a|>LeThT3*kURg?ljNR$T=F;HMTsyISeY6Z5t%|>R{5Tp3D=nKa#x#mD)xQj5Amr*oFfj#;ogJkpL|#G>M9QL%-5}IbS43y6dr2@Thnc}E>?FLoCq_E#4eV2)<NdstxpjX&(yb%aWMexFAlq+o%@WOJByX3uFflLyT7uWJrfx(bA6F#>f+S|aR~HYUzC#rW{1RcK<1ffUvwf?zC$d?UZ->+v|JnH-?i=OG3#)DnoJvh_c<#oW4iVKep~-4WI!XUH|IYIL{KAY#T@S!`VdpR(SSe8=!X`sA+zHds_Vp2uVAAWy$KLAD<m&*YJhHz`Z>SIVwmWhzEs_Mc>2ZxsTh?oE{U(-3tmLNqZ01j9E$%(a$?eb7vzPQ27^Wxk3^Qort#yq=l!jYOiZMzk>eQZX<6d6@#!nuns+s^=W{A_a?yM`_AYBBh}NtStZi9KCdO^hxy0xUeMmaCLo2E361ej)L~sT0IpAc$J2!{^6K9pIbpvJ8W(vID+_2uE5H*GaeF<F}s#8DnoEn0g5K6(*WD%E>9nb?dm=csAI-C5}6p~T9QH`P|=3orjO;Y_Y&U~(`mxzIIOw`Dg$ht<Kv5N|}RO~iRO!(2{04VTG0ODpcz~z(BEL~TJ6v{@4G2p=t+=Bd@eF@QU(_fONtEvSD84wa+C7f6aJE9YOSAf$12oO&aP|y^23g&e<q1O;Ppo;c`f2W9J>ygj#lYqrKQ`Ohxwsum5MMw7}>(y7UNt?fk6IBu`pDFdPGoLyioru>_ld7e`JB(a3@tFA90hyI&RWR(2h_BXyFs|&UJD=gHsKGt6pMg<xrLt@4uRPLq;}f~)lsPe`a^gUojq#Oao}Nz>(5~u#S@Gf~>a!s%aV}+G74R}yP4sGq%M4UXd6+xg*Y!AC10)g2%)y;X>aG}o_PpF;J=a?nnTKiMB+D&mXQlyaV}ZO>1Ae42a9oFn%Vn<2Q%+0X>T5O_w!0SmD&~-!x9ouPZve375QIR;YCMDj;&8K*MF+tcvX{0loC39FEvXAencHx_B5#^Te_?;6aswr%_VLb`=UFPhtklH7#)%4$W~_;T$rRC<@ORdoo)B|>QWH%0lRxHI=!4ZvS1cy}%Ok3L;|~_`#pYDxsG8yyd!~olfYW1p&TpEtXCzkLEMbYPL(vQ18s>YIWHH)f)?S`rKPPJ8shh6PK8?ZMcYf<B_?r0JlCxB=CbOJy<&!Fyo!WtFzVTICnv-*;inOGe70}C~7r1FjTISuk$~q1CN9%Rh*?}QUo-198l3=KdT9B3KOLrbli7iy1gQ9^%%O?%*kvJypR39yD9NtlF`po%YQ=0N)`ngo7cYJ&|m`r5@R1P@t`NIq*1!I$pp*u9vZ(ukz;ZDqiK1lNy?qalPSdCP~+J2mboN(Kq?hL`r$t8*poG>woC985}Zd%}4;!L)Zw37BCrZEPj>ULMzDnf9$Jw^qlFM?4dFvS5rkmclc0icpH(_<}^x9`t7oxrC7FJJ&|AX^1F9ZvFoSCYMf^FDVH!i*eC*q)zbZkrw?;KUdzzBVTsLW(xj!S&*Tifwfvda&q2Yqct_FcPYtc3@9vqAtT1jLiu;aiU)K&;IIj{2QPxea2fjs0<lG>olze=_SO%5kS;`rBXxBrO1!N58bnYnxm<nh)E9L9isKMUs(*i&@s}=J%}mP!43edgWpz~FeIpOmjH{-;_v6%U!fH9xe#mHWLQrdp<VnhDptwGG*(-xkM^%|=AJn$%AfF_4{KrPO*C1VPVK2!R+B$au7pxSIEtmv+h51F1H}9P);gut@Bm5*EI3)#t<^^;aY<QZQcD)Otvb}?VhO@`YyjUOP{Q#zzYS7QKrd)RzeyJ4j`7eku@aW^hnHQN>69~|fTbC8sy^oL52C0blzcdG^nTGk*fUAmVus;LBl!N&)s}BrR-N^SYnPUow-qM+SeRU`4Aoh+tcf4ffLFAV7*6X)xguQ)3)e6pXZ8<H#f-&IY{d3+@_a(bs^Do}4VZv;pFk(zhB_T`3W#uL_isOLbc2AG#gn{DMlBTyLj#qd&t1Goo`C4bi8YsnLGaSlQluyoQBT%g_~q|6chp@41X8ko$cTO=W>Y#IdV3;C7WL-TKOrL({PYJ*XIV*@KmZX^fp20U)*PbuRBlWh!&_&(Me`%tNT^>?E;*$4eV^1R3d1-pA__Ryn6!5A(IjL<yd_RC5Lf;2)6%))jDR&6&1>Z7-|GVH-xKz*7GZ+}#;q=T31Lf9qlEQ5lNrK1=aLroLBiNe(wQJF#8(|YU`?>nz+`~ic~rD&ht&e&`FtnGSwE&tfCUp7E{}_NA>_Q!qOZZEvpl&>0K`ieTxLMf!ZAcBF%x$F5vZ7CLQk|i!|CBHs~4XR`I(k}w)T6zkAjHp0}Sh@fSO|f0$w$^HIVWk{{hW#K^V8Q8iRLP5o4y~=QSE|)>8N$V}@L&wCbNI^w+nA<oB*EoFm{~@)B}xDM@Fmwe=29RrSF?-3YXhmjLi`WUyEjsggPE;88VE>Eg-h1EpiWnw&7EeKrH8F@amekNc5l4mxv9<1A8@lY{%oS|H%UR$#k_fWR@^VCJfeqXgiBuK&%CO>n3<{%TN<4D9v%P_^b6HcLIUR(qg_&a5I9Pj3c1y!HNVV7t~E;NV$LZ%DD<vIszU1Fl17higon8K3VqxT|8`S{$4BTNL9TLipgwrN$K(f)ji>^CBh_t6&XGc~y|{8^4+3>=rcpDhm(cIz{J83{a#I(2q7>tN<DbLMS)jBL93XyMF!xz=+G}nh*(33S;qz4Wh~>i9gaOcy{Hu*+;I%iw3%L2L~RlXUML1$mg_PIw`U1N>4OA`JlwwyhwGcpTcsqT)3JJEc-sr+z6NqoYTgm{HXI0jgft8jlyw4(@Cv)DN}s$IPM&fl_TIsL+|-h$6M6$nA-lkdlr0y-1>Vrj09Q~BnW>Yd7}Ux!jMOTGxepW;ZI5{DAbsdA<aq{JLbSkJkmN_t)v0^Q1!x$m=Jr;&|pT^I_xx(&5u8{9rbpSer~`h6OvO~H4vzS=hr6#ix|$Ans0O5t61pFfYb4GFhVLSMOEEbpb8!qP&qp4SV8%{b(BW=UJ5z6%CgnN@Rx(B^I!!>nVGTrUc7$rYPQ%xvdBiG6g~qinoes2qEe97uMLVebcDK&ZE|vN5+yk!&8~x*VAX~jqn%s&Jpu=N*3MR7NMLs`WEdaKb%(jCl0JBHJLN$u#r^j+WXhK(=yu=dP}Z;al*kDuD7!aANzC0~Li}ajQQ<);d~-!Ke;7{j@m39#Xz*FSZVyWD1KX`(um#o{XVKqNoMapWq6$%LJ+z{W!0I_&QNRHh&RAl^qbnHk5->oHvPZ7ZssTBukojq^B=L8&m27Nx$=>HZTP+AfF%HwUe9>!Lh>iN=;l*n=>J$lyG%>m^yk|dR)Dt1oVt^fBb4CJFnFG+B0}^@$&LGGEfS$SvB%A_6Nb}w`1kyhAEfjfWpYZ-P7`zOwK})_V&yOYSG33p=Qhj>ABWC9zSnF7F<s_nqEYa?@{OECwx4&LVAo7nRT!Xf1CF3WuyVc-yWZz`c*-kote>L)irN&8-Hn_Mw4U-6zEzVRVoXrw^i2yboQGYhtYE<!|1b?-bw)Ms=SROlfa+15~QB(q5bO$Oo$>$G0R*vbgyb{BAN^|FoG4nNHY2Qu)yX4v3am122LfnRl4NJJM)t@48v(s*#PwZOT((?HeIZ{0B^%<f@0K>DUSmmLCc^J<Hb+V~OsPN4#&p#mfqg?l!DJv;<R}u>uw~BZJ>0vLC<c*dY3Bjc?i)9kyFX~rddNM1HHt{R~AWr5^9ZRqV5sadu^&7bHE?d4?{V*_k+l7_qOETP@4<rma(~o5XMoze%ywG#2ZO(!8E@+nlyWAGcHOn<Et`pO&x@HaEGQ^gK$#Jg5J|j6KX28d^Z90CokuKZu{O5_^0gQ_OfHbqDduq}S9!OP~eerC~<leyG`BaYgE6WKX*>2MJRD5fl-pR<0?LMJesJ>u|TA2Z{=mQLOG^QlUObpUUxv7`bBwz!B3uw2grDvO%|CV1anI|+4A+R9gnz7wQMCP6`ie_&CxpaNfFU@~&V|c6XcHz-v0kEqRTv1NQwp`vNOOc@*SVi$1zRQoiPdJz*x34@TgakeM`zHQKX^hJ55+tqdu;IS1G+;${gYCR<On(=`Y8Rd|IW@Y40c2EG%R&#_K&b>%x!pfhq}V!BJ2V8Ii3?xkz8-!=r|Lhv#YNJRz8RAtFi!`;9p3Sx-)jAq(#wkDdX(gWxbN{}@cpVwFqH8TA|tvtMdfSMRl6A<7VQAY#Wf*#9HbPCUJO*vUJCY>GIvPnVK@inN7zE*>L+bPm|J7D;9cLQp}m8sh02)<;opLsW?IJla`ABWF<<=^iVth@QnigDtB#pmsw}=2=1KI00(PV<c-;p?e<p)W4`azWP@yZN4bY-UbVhcX`-l!8gqZDz_|Y;Xn)}#F(3QDQ2B`{mgrNYhj@0RBpo}DvpFiJ3=h>A~rSKF+G1*GeHN{inrZ%hpSy<t;Dsz_V__DD%GZ!s+K~~V8hl{)4&E@CGWoL`4>jMu#ITLX}^p|Dh%*DH8VnJ@&h8wK`#ocSLg}I~Q-MKN>Z*+tvk5Mo_J&KMk;%)Y@j*&QQIUp*u&<sG?K&FCbGx+M<lfmnQMZkkJ&c`6Ky0xX+<lfqZYP<l~rXiEJDelg{3M}0N%qfS-fD^e+mlVXv=;C`PCFM=L)VPNFR^+nh=_$UGG#GRIjK))XupdYbHdAy*G9Xs}ed;6iBi;@^H<)R2^s;)FontONW>ysn$ZNP11@ZE=To)yaaHo+0L5>T)Q?Sr@Z@Q0RXfN8ZKTFFJ$=x}wwA^qOLRDvWEH*AyV+i41M5s9<A1|8A!Kk+PWztD~#%vvhC~wgCZn(lYbPl=@4?QIzUs7{am2m$LPZ>UKZV^RF`=DS{`8TbVp4EHO48%9cw1ZU#g=XSb9gs>+mfxAg_=$6c_{~HTa9p9^H55zVin0^z7v4DUJOHKH*l4<eXQ#F5l$&Bp#Lh!B9h*fBcqGA@65v>HTe3{a1v{9>(9)tjFivB}Do5_td;7n(((=UUOYLNz?t-YGvN(*U@4i1xn<SgsnpHx7T>>hP*ny4g$b~4sX&+;=rA;*xFe_iEMhJ9h9pBKhKZ+fW8klQ#9?L62mR6eOM)v@XK%k{CF<Gr)1z_}a`~BR`joxF|3%-zQ7;0~en_1nI{f~1#m~5)4Aj*RT<*W`5hsHZ+au<hph?vaCE<6-J?LNvo@q2upQjHl^_3=!4ebs_g-A|B$)6%MSeOw6buIN;qM5a`g^XTv>HCp1Sx-s&<7xmmJ;Rq2pXgx>NsX2Hk5s{VDpgk3Y7Z`p*c;W|}BCnEkNi6IvY$B5d-yl4uR5_oVI>lJco>!*0br#TJ8Pn&0fX0BVLTgwuLlxd;s3_#9x70FWsdubMbCF)?#p+Q`1mALqq$4UmogexqTvwK?25{)KX0jSYtg;e*A>HEgeko${TDKtzkcl?|83{T?$6+yf&L<${QiWAB%tYbpQzOStU2p38nAUe%?;Ad_;{<AZ9}*maloHqT5l^vK>t{}dEj}mCjt8B#v1zMu?+ziG+dI3coGBG@SE$)xZHl<~{bJ;C@S{UrjT_r6^To|qVDxbp<gJRlbMXt@EFT`8SYQn`&peiY0?+PC>Idy};Bm5^=RF~m#;PIbPqG&54X`6GOZ11MRzZN)O(=-&p4Zxwpe+7TlW4#5hE4~__ty0{$SW#1bw*@?Qj+1pk-uKr_C$jw1R@goB8a{o;-xN~B6U_cC}RU8Vf@u)_hp3Pt5a1{X2%Ak*#{NNHi~yr!Vc5=cRml1F5om=1`T*I=&nyP;okGzXn>r`Q~8%$EsOU^kaBe&{n*oJXsrNEsxpN(P%gxUh}#mxPx-5wOnAE*g0B9qK{c&6;tVS!aguEC6Ay6yfbx2Mr%dU%mA?=Vq5JP)M8NPS3Fb8T%4qYAhzf0v3vX)iE73Z+oItKNVkaG7A02C}AfMB!A-~+!M47<`(eP&s0)y{;(6i&CtnfnVi%eE$_a^Q0j1$lYf+9rRGBu008^DFs{+T(-Goa7oEqKo9c2nblrR;e#W|tL!n}WY>0;)Iww40skLn4etbaIZ;v-Z{1k0YGOl+aBL0c((If*Z&8?8~L<0uV5&6kTO?IfpmRzk(CwzeRcF%@LaCj*~#$<ml-&N+?Du3weg%6m8C7B5YdDb%N!T=$F^KERfW^ufz^jLz^bM<!(qWkzqr_o`EKMXglebLSe<lTOz8?gTPQ*Dth-LL4L|!-c6Eb!j_P<SIa0$uNSnmhoU+3J0BH^a|+&x{uWSlD^&OKbdi?GVcV@#VT{N<A^$P^ke0Ywi|t-OSPCzS7b=V^n<y^`a1PeKy->Cir{pivzMA^a@dm$D+VLshpGJo-0COJ7I`f7@iqkJ4pZ&GAT*eyb<~Y-s-*dVdeKVry5>83vEP0t>lEa(pLzOwAnQttQopOqa<mH8=EY2lOh13Y+9%z8$=m7ST(R>L@vFha@DvE;lMSCjrt4dT%$c;Ty7etd7tq6gsFbZP;)y|zvh+L`<N%0)I-4j5pCTl$$vlL9>kt|i+5=C52)}n0|FIYC^S)~{)VU_%m5~uuE7g!AMq=8%v%6*{*Gv;s<8L6E_fg<7$-uv)sp?VTjG&#&yIxQ+?+8YuVCKlHDp0-oO7tFTVGy|l^L8(YTwPJ9fLEoTkP+%=~4CYvPeFB@#S}b~5cqFbU3pH9zo`OWDJ5%X&yhEs0uqkF$RbQpqQ%|f@=5*n6rz2-JA$gP$b7A}q!1fCBiOz@<C;RrLZ_^QVx=?*RmHX11Y;5BP^yJ#(ZXrVNE3@%JXaX5IkxxODjMOfB%^~C5N#>$T8sGM<iW%tS_~Hl$GvQsZb?wI<Kg(9-Cd6H?t&Ao%;)H{2$6A?<kr37}ttg0Mzo~$RY$&(8gcZRcZe~~L*sONo6C+DN_%fx0W@Hf?Ei%=w@s5<WqA8PiwT_tB&b@e<A#^u_)sAXw4k79${VWJGF^BR;kjhUw1x1gUw`F7Z&?#;(K~B(^h0%jQ7k~E7vAdEcb<V|%dbTG$A~CmJ;MF%_hZmtS=EdF=BeCGY-H9C$Yd(Gijf$b*RDf=TBjUE&=xf5*Gr<hFaCI}Yj@V(@%t8BZ4xGqzN6i3<ssgG9Iz|E{3_i9F+BS0HbIUT(_%va&5+0J&pD<jOW>`OP;deN>wlZRqiBNTd;fd*!#J2-}Blr?aW_*+rvl=Q;S{^Z`5pq`YvtiY%?{F~EyPS}OKj#@4TcA6+5L|2IO-k)GGy{5Q?(c7t1<>YIJ(A!r@tHLaOus7U<K_Hyv(jCvp5CES0E`)~1vn1Ik_b3d5}lIxS)w74o@`+H*X5rcE?7!8Yf_}&U{tRGi!YXuF2+n4jq%!Ej9L4qsKRp;mGYV;+xF|jP#0d?O1;L6JcYo-4>35*QQQqy`Za!IW(Ahh_ai}=RR(>#%xQSXg{A)?)yR0Z{Q`*%#ieobi&}p$901M+)S4XTl5GL%kZOVVllFSURRs~AW#<Ei0j$<0>(m>Q^DYUNb=;ZcY;9;Xa>y=_;=S97m5nZ<rUCJIErZq%;-U7eBHCr5JO^-rMZk^6e72fm_3bY?jnQYCqJKx_&`*IAfIQ!O>j_pPzDPpu2lLx|ht`Jwg3lGf4BM?Saiw4$$Sq2qhGe^0%wdX=Xr{bY2Fq;9#9c&rT5#3$WjO-S#lyLF618@qPKNKoY0mi}CM{goA@nc4TU}Ss7gM$-Le5dw&wH7_uq}j6{8X{nl;VgxI7`~Z>7gPV+=PhXEMo)K)&q<=zLJckG>zmXQ7DZUq+zl>VO*H6k9=`m!=TYxJ(RDo(PGUR&e@Y*3#TV7DfY3n3|&?HNrBsq01}f*EEN9M%atp|?aa5d;PI_Xc$+^0L31<k?gdazv)lk!YN6ITAisbU{5{2%gEzyDf=wJ8NbsE+o&0ihV0oqXX$$|J4)PkG@%tQzAj6<VS65(;qq1E&SUeEJ=|Fo4^#XTzncX3U^T<ynnMD>dSIS7dkrs{2Dy@wY8^f7K;1#_mvgC4|i@yPQJ(Z*J>`|Ga)G*NmVL(P0XMbUlQ}I_32v(s+GJ=}*qPdH2tEE(-B(j!r={HTCLvU*#-E1S4@Z#S>I9z%w4Stcz;r9Id5iFgsHt1(CU?&Mo{usN2gD_dUz7bJWEOBhJU#Za8D-m~);AFK*((K6$fCdy>`LwZ3Y_Ss^)M<~?`xhnXAT9(6tKT9?@A_AUQb^Zu-GJRf6$7q2CsTu*=~Y*C2Hc!&^F!+iz3WZ{eKi3bO4q)IDi8V_d>`lU*K8#p2%Djqha_olSxu%TN~e)akd(swISgX0zL0b3+e-ad-R=(dK7%BLQRmQ|shoi;30h=j^mGbiKu^pHWe|?}BScrZKdLq_tq8qVU!9v%?+KghX4C{N+VF<~Yo-2(ke4F1QB9|pMDaIf736oY6WIeO?kKLZH5r%GL=@y2n(YjU!<e{S7O(**M{+qb3MH8V5N?3C04FMyLT5&4k>F6Q)@Kp3SDy|>tHb!|L_1mD5Wi)0L_-Hq0GW^zv79&$wI0-<OPc0wRxXG#B!v9}cAZ#kNa@c_=9`<SL)eAZ4p|@)ixG8{vC#O`a7O|>-2tzz$BBt~J%t6u#hWA3V*90>JD1+sX<BNl&EKT@9bGy_656tQLftB6&m{CM$?B{AS3;vm3O?D^@B}?=Q8Vt0Q$5yZRJvDOADw~#;@m_-5n#15Y_79QUYk6u0B?n?FeW~x)9;V?H&w`ZwKv=n1Ov^3^5#a!25kUdW@DbB7OBXy3Yh09uX)rSkEE?}+Y<#q0|{nkepQvqYs&>+3^0U6)VsQa<-Gp2Zow?jdKDBOT8i2Jq{>lIlO_Xk8ZX?ZTvc6~M+*!^CskIvXpws~!pIz_)>yI5l=-ELzj{8gAcRx<X9tUw;e;2;=Bnc|fAN^l3Lik!n?Mz)lSQAQtd)n*6M@yNbHfmtfQqBQnhd64w7)vh`#Sla+0V>Ea&$ljftimH@O~mms;;y)Sx>AJROiRcq^u1q5#iW)F^`AWW}}mlV2|HJK}=R%Q_*@sA4t~fe5yg{2geeRaP$?YQ~G)Ms754_nn+;Mu-aGvPYF70_Kusjq=ehUO<1|})+UKpw3RUwPrCs}0A|TrC;>30fge(xB$i&Z8VY?eG_aN+iU`g)#8Phz>`083y&e;=m-Bio;2+npfAZ@dlo;ay9}duN-S~)y8ulJ(*{O>_&L{{a^Dg!3`=yZhGQ>nQW@&-156k{$;xm5<acK!ya|oGoKE{<``gMXV>$x>Q|F3mUJ@PNXTfsaRobgrT24tDAD&o{OB%_zGwDM@{g6S`sk@$o>DsG_kq_wS)gn^Iz`DkEWWDo#(pi}^zB{LBpZP>}aL2zmQvF_U+L;=By1#u(6oiYJ$1XI}~)E>+r+kOWX2aJq<Q$=us-4p=c_k=4Vm_$w822j7RD9K87lbYDUj`UGc2P<zhh>mKN_nv*lQXi2Lkagk(b58wi9MlC92M&6qiuA^Kc~USs71aP7nu-a=5uYcm)8>#dmx0hJbSZFeeK}*&$1=i4)Vo$DxMT)2Hiq}?1~z;I4JVQ|ncojZOC?YLN<LUhe@tBfcFa=U{h<x>R>7z$v`Irx+|7^nyAl^JL4mz8qG{{Ao62%urttz&4CY>z38OQTc!QZSFk)QgM<i@iD<{+~on9SU+7hei_Iu+l6mxaUwm=l8dVvIv>+JoPg2-jCP~K~xJ+ku{{X-5EzyJ1nFGso4I)A;xsXe*GdI`B2Sk@0X;Fnh5Nzo31GAN9Yb1$;86?FZeTB|)+Ed;X++21Nt%If8<w+b`PpA6}tEF{^^AvrA;-&nF7h`Lmd3{LQRq(})`KmPH$n#nvld8csbC&=OR$Z7D9TKFhM=+FM(_DEQe4OlqKp-DdEwLBSi65GFL=4mroE~q^CJ!Kwjl11Dl<|B;oK5@6cC&;Ex3@)Hu@njQvK~%;~KzWVwLCpADCRiz(o;Tj|j<Sm^ig{De{c*llTS<5#UqpX=D@>ZKyD;q<B6?A^o|_KudXK`UT-4PH+dKM?&WW+E9`!%c_V9p`#XiqdF(ffG+w*ike4c*foC6Gt8{7(C3Qp9cwXzvfrzz;ob`1<0z}rU88N}{8oGJ(~@1iXt1i^2UFXLBbz<*&2!R<lw3WgSlydKG&k*}LlkI0QsLLT#c7?YY2v-txQ6IipNPNr{59^A^c6J;D|BxM?4FsrVd=!0tybQ=RJn#)j*;1W*4P$JGBgCubiw>4mS>?0(vi5Hsi&@Q8}Z+7&ZQA<HW&wB-k!s*>_*+STwX{O?)?v>x_>zt3(+zmOtMv<ZT)3jO|G{!=r)SNaJX2H2`g86XtTK+hj@?nnJAD6bxehotlHBCeuX-qJB3uzZvX@G{kOakW#qlf`7O9n#l*=5P8*u5k_9+&w~!aCpc&Ox2$wj)}DS~U|Y7qg$_rraZ(HC3eUPmNlWXnth-B>4oxecSvO)2ag+xRTb~3{9l1@JK~R%78)|5~4ua>5_6i4{Ju#@bmBqO;kKN>JMHm!~|_;b055|%8%$7ye15@dO!ek7{;{os9Y==?LwMv?WZhai(`Hmx5MTv)r&Mr7enCb=@dF=;=e7ASAwLkIG_v}8%Nr*N|%5Y{&+?l6Vq(r4_g0Y5W(@I63Y^ILYxn!Gr<}KE0{J_A;#q~A+)kQvY);~N6C^Ix^Q~Qm!Gf|UR0fKDNiAje+RbM%Aqe0?9yhotEy2p!);de(}I(R<g?Xv`QyQ1c_MD!AA{cULsTL%=|IxMO)n$>Pb$ZN>2@*<fGiB(sov&T6;4|Su_c!PwqW%r+drXj(PyM^3Ijel%gd3FM(mS8zc?EaE}r|PQUTPwjgN|{NdkBkDCpXhf4Ga)|8dP@CNM%3B@*Locw9l`Jo|=4My?NDuM=79R*qAZeD&H$Bb_WaQiEBg2MN!skxv7AV<a>#4O!zFF+-46vdAbRPqbpAoW$aS^`$_MGyqz2-!hx-={Kkc%s1lhLKK$oB4FdD^}CmoqIrF7aTUXNJ9H$CpAFWw>1ND?6uKon7J?x7L+4ySPfy~|$R=W0%)CL&L4|?tHloRO^`36YT+<%LPxq|DXKN9@N+n2)lTU2Kw;qq?Ug3HvXw3lH-Vk|?H?B{sCT2N2lt;6|^R>_DIuxBfl(+NF#`h}vvdHHFw44&xsuyvX8Q4r9CPp5lMLoy4B8k4PIRsh<=oDf395-!oH6~{{4Js8p|1FQLfOR4$Ts`>FSX4JhXlw|-&oB17Y0xkM$;ynm1`5!Z5UnT_qJu%jsfM)`I^0wyl(5R=S)z}EPZR#sI`E@Y0YaiuI*%dphrlRl`^3+?8C<yB^9qBJ@q`IS%R1QC_aR@+SA@I>XBxaY5_Ie)Da>q#+#9zs{D#W(DC~*75fSuNhNZy}=+9cUPNKYcKw&qRCQsEgkR~a&8rS{ksdfc+0oV2y2l_;sgb?<=Tb7171B3)i)IQMJj^EJ~Va0DoCbXI(ZslYI1yusg@0Srod|TAcca~s8wlIfT38hdA*1a6!;;RIx`=eU+A9sGiQ`{&rdu|s1Dgks<BiOtVO0BRQiZU=gq{De=QiCabp>Duay~3y2DpQ<Y!_ws(0EOb8GkR<3+M^Z%Z@%Ljg?~@+^YZ?^v625rfey{Q4C8AdEC{a54$M^4ujVaY@=PZ;g@wChyDjz!)@n%qK{_u@KqME?8jMx&pqY5W3CS}Y&I~r+ho!dVPK6i@bap)Yh8yQts3@$z4Td1<VYo9)iK7nSD-1y+4f+Z71!@g?Cnzn~{2plzSxCa-z`QI&#*{Cn&W)6yA<j|hq7B{F&4KlP?yE<0apq-_tX?{l{jN0Ank7B?nO+Jfpn+581iCH%C=0tGroAW@0WMYTHoT&G)UQ1BJh-&Fh#vG6st>3K4GM#B(D*~%=Ek^i{3ArCp`-7xieFGkXLx3SE#Bi9Ydr3QN?s8N0iCM>IwxAnz;6ZM@Aimo>7$^Ok&<{gR6`IE7fA@`ZfOmzNbmC@2yigdaamw(MG+1pF}X?+hP3<5dKRGOxpc-IW)1s|w3>MM_uB+R#K!4?cAneR!xHvU1Jlf=?Osd-_LWk>tw1}ki@*37-qrE}tTUqOLPTUVL~#aVSJo4fs~3&$P0Syq<uYVe3mO|8+(_?+DF0fQF*7|iaHAoqZ{S>%r*3I=?bZ<wF$hl28PG?(6luE+^(tNEkO+!w4mrxDvY|sE1iyHjKgMClY?}=eaMR_PTO>l47WE36RwD3=q1^w|^11oCtjF_?T2YE-VicjWub9|23~_+^1;pAouz)$lOta)8n?ig@0retJY$ZJmTn!r%nWi0&8l*m1Xdu*RA^{x(;)8Vs$Bt&S#Nv(2dtg5DAJj>esB~;kk`Rwc1)N;eW>Bm6u03<Uap)x)!7Ks<bF+g1tULJKW?&n-&BA9107`j9e*4_w&}Mjw$yr!U0fm;du6a0#K0eC2cxa=vrMK4MyMVi_&qouBzWkU|QeFcgW;ju}9Vh;%EE%E$^|C~N{k7?<QsQli(MMaiu-a73sb|7ijBKA?vA!1AV2q7@1VIz7UHQ|eiv-HFqm`dWEq^!jnzU&^LWuW`JZY>JERw)B#r@c$o*7}j{W%EtL!%&4ZP=0RK-{$3Gz~YT!l<XHnDo(AJ3>BMI9ef%r_}CvCMFuX5uw6@^Z;S!SJhBzcR&+e>D2I|#O_0BK2LHNCDBgcjXeljigLaPB_=~UHzd(>hza0?#WgW<jadq(hKa6JC)k5Ii}r`#QKQpb8aCpxL(WTlhlZ#}?_-x-_2xgS9l69$_pvB(HwG*~97Q>r;z1azK_OxDlZE$L!pYME8U!o=lFWMqr&xxL9@t(pJOrV&889)GvUVk-^xLqCiiBy?LPi12F%1gNH~^s%M|{C1j?thoP+~)n;*ClDZD>19_UhFOW*cRk?pd}@2}#k*n~uN`%C#w{HyxD86IZSHN>X%Gn`j|8oPoE~Rw<q~P`Lo+Zx1DP6All98M*?N3bwvw?@UWc<omvXj&c~`J($~22M$fQZ&!HmPe}NtjK9ytKZquI6R0>t<E6gZbhom9M6`;{=4T~sYQ!dX6ldmdI})*yq*A2=SBU%)$Wb<$MeOY<tIH_qP0SuSkgN|XnfmBa79A4<army~8EQIk<hc{+GNSL$RZW56{pKz~i9YnHLM?>6nVT!l34snt-Egx6zA4$W30SkIaTp^zV<4L7%bSBlYhDm~To7X6#CMGjbgI^&YZ`}bxmSI4X)sp=%^-FIAn<$>*ptmcUgCpfQpf5LNsghZkv24Ce0mUg`c^P<wn>A9fJW5G3Knk>>N9^W{?%->bY8g{C9~0g0N-4B%ow!?r{d+6)#H7^ej5cBH=vM-P)4~h?2Z4OEj^?#>>T544T7iSXX8Dr#OSTPq4}kaxigkT3&1Jt$tHJXM=qi?1}S87n^LY?ppr;xRihXT1kI~ET$Qe|69IQ{OIU@wr%7!g7>zBl5us5wyhBtFuB1osBvXHVeWl<0KLJBaujMb`ZbRI#lUAmy2*?pcI*2nS4ATX;O2s?eL(sC<mulU`J$TeIQslgg?NvYS`<d&8GPUErFqWNOOB;HfI0X+O=30-wi0P&E3nwtPT+^YAWYY#Bt6GKYlVaWu#RrWsRlKr0A7IyvdfY5M9c!QH?yTvR2Cy1xIP~?SV0@uwU?x&SQj26RUU1sue7eZ=VcGSH1UxK)v_Gz|IdXPUgjM*?d`KJEoCc93aYxImVh<jFIP}ThjhBEU7PMsh3sYNBF>GasEhQ}!KvBs)bR}yd@Az}Fa`d^cw+xZJsJMt@E#Db8X^Tf;&=X(LHzs@pr~rhNIDF*LZX8i*s{93^PheKJj<ffhR>&~&wXH&g(fvld^ZZ7gQU|^6owpkb@^k4Cyjtf+wtl$l$uD*qg$eh82RA(BjXlG%r`+>d*xW5t;D!x16cp+&+nYA8Z;NUGIO~y@U}|9`FfIAbJ!AA2NHG$h9mG)3^s`!S&>WlTCl4gvF=^I{_{A83Y}4yqRM8@j1yFce{Vad<&fQW7iF<NmhmJY_domu2<~jS`>Z$aZCf^1#;60spElL!i8obwPB@V&0!`d|Hon4z^D>iQd@j^o>@aaC`>2N2gYe~Ns_{={j10N?H{AWtC-UtI<Wl9FYw|dV-@J0H^3Ey<@pidNsT~5Gp`EjQ6SlmZUY-dEo_STdv1cLCPC?$vC;Q<APHD>a2oc}eGUvC4Z1GthOnyLdjmHb#QyW}VNP<)1vvlmqenRA+=|0Dw4>N3$e`E8QlE~Zabx(HbVeM#q4f0UH-t8pmjx2_*Rw2l;@7qx5s)1jQ-qBi7q#Utle_9ExEprepqw1RfX?~M47M5v$3kdInsWJ#_w&q~FUoHH?Z<hSk+0TAYe$TV<Cyf5@rdPOvt;^xWak-M4_{-l2$nwv^~SsRI1OB_3$eb#QgZTS(X6+$eP&0hBu#gzbb%&;}RDm<LU+*W?<+NNZ{=Htt&ex)yduIhiCW^$W#j{rw0@2+|{C!NBIK+*_TZoDXvq+z{PN#`<rK_^54F-S#RYWgR%&rOwo1$`$d1VTh^8<tHfHQB@&-nDl$V`MSnztt}#6qdni@!UE}C8n~iO+84F|64}#zga~3S;kl45aC8uOLBMMt)*}g&Yh(%QD`hR)<=z!q}FB!kvHVZkWjxG;X~p*);UbnTHIPK;efviyNL!Nkr$bDa&Z>zTQ*(oNs%9eV0GumE;$6E6dcQ;J10@b$%fDT>3qXLPpi<!OyO0Ffjg~E_=m0}M%w>#vJtKuHJ<OFP|7N0y__wK$E$#Pr6of_eJd^MfkL%B^&8S)9HH_q>C;2I5$zu@-g7XAk?I^oCqpvSHE0nhS6^BbU_q2{2h-<+zxM~zRl#K0G#dy%S{p(l65t^+)J8JL1MoDfK!tt7J&XOxu~G6dY%iv<ozXO^puMIC#>-NQ@ln}lf!6(;zPr3FF=*>C4kB9v0QKr{!%A%MxBC_8;4j+$K^GRW02IU@kj4y%Xf=y9Q|WEM8<(`i2{d38zs9lY9afgj3c>ay#4R5}S?=kp@J2jul&o};@L@oea2?#2({36N&0WcO>%bMWBY%%DrlhSGBH&BXM`>|FlcE-JtKb>Y2cSw!rbG~U@<vx%j0n)Iy$T)|GilM#W%_o$p?M5xB<#rH#s#uc=c>M&MdQwB!f^M<yHN@x0ld-M2faZ`R5rnOq@_|qbIf4kg{TU5oyq9Q{R+!}rHy;#|JpXC4h*MVsh-~f+ua$Ps^MJoCa|A&?!k<G4ju_gZ3K<=uUIiyyO=w6%+a`G9LNctt+Bz{re;E9CTfDcKm_9gzOnpp(8kGo##M)leh7iLwI+@gU+lP!^0$Ro{o-qmtA@)?Yq25uNoDk^G-~TPA(H~mT=QVDxX!xxBsG(&dkPV4OcnvQvkgC%4gyjt(uLK`PK<7@UU2(*eRL=nrTQ^vH+wz8?%NWX9@w9}K+t8L1~~*483|a|6PELH5VJB42ueWggW`cmmc~b`p5nX9cLPBK15EuUuOt1a^^=YkBDK)hH;0gVE6xmc6C>nu)1;k9wAv-8;5iLwt!T!6D9X{_fsnlA)lhOj{P`h)6KBFHH+%#X^H*SMBP2#50A$?flw{WQz>^p-y-j+TNBWA_@1d(K<u3s2@Fu=;Z)LeHTALqm5tyF9l42K+04+A4kOf7(zJ>g^3?pPfqk8dO|0FZTd)rjpoC4q;>dB#c?!sj)NCjws#0rH4)Yjeon=bDvMNOVm6l!=SJ4<XEIS{fQUan2$`0W=WEfk1Kyldji+7(C)L9;=s$Sk}D>LJUTjYMxr6Y;j72^ZMy&<JXL#f#=}yJ7C+;@8KAcbI6a$hGvT5_(pAs!XqlBKQE_-BcRBvV5)2dlrgLkOwZ=$!ghGw90g+CqsOg#YmVhczXiRI{AWVtUOII%l>!*W^A<<wWH)-VI7p$?F^XYN0UPrekzOVJCQ^Ezo4ZvVMYX??2mF_yj5W`yEw#E3_zO;!0!7c|JNO|W_LhU15ny7iUo@78zqa4aCOw)ghxKPqre}TA0uMRHxr8P)5KHdsi11Q4lpRgRb~{(v7^hpnF=vGazUp*g=7)S^f`nd^~=ZrRu>Jc_Jt<RGnM67XT33@BXn~-<{JaS^sClaz7`xMzVR-|t79Pun?24$1xkvswE)z`1%Astw<CZ)vBD6PmeG^<xh2m%XxJi`L6^}a&OSwojjsb&cG?yV=;}!xTjgb6h5mT!aAZl><W#~1;~BAYrqKYDn!o>$dz{@`8T0;V<f98=LSxqQ#4KaB#y^S?00e9RMx9ASGwDc#AI7%z6p$~^j<>X>a14yW(BOZZkyrf~U}1C!$w5zhugIadGq?qRNx5jA<>L3h?*GP1kV&5{w;2UZ_t9F@%=Boh__Rp!^Rc6SgR-hzGRs$787LmqPc_suUg&ZHheD|#*5bRaha$>8E)q+b(WU|z1NUQuhyOI!Y&~Yzu2|d2$&j?H+`DGLvf%?s*>F%`lC(sPBX=z$AlRA1dIHsz1&<?mvROC}8up-k{x&LdN%P`<OLK)KI-RCNny*jR&=v&UW)m+)-Rtsa>5O38_iUe!rou$(=$WDri`$8^CWd7|vbvkAd}ArX{|R9sT`1r`JaoorwB5V^v1d*y9Z!Ud!oxK9n}H}Rf^b=G3Ycw~v%Hj?MuK+7$4gb4-k*(OIm`+G9v)vcW|D<$X<f#f*e2`blkwvpMX@%*%f&A;bc%sGy!Yf9F`Ky?DmfxkvXohF9AU$A93is&1Av<YMY=CEyeR3P*VOaN`MaBTKUy$FNEiVr14vK4qM$SjeAVKGTR&_5EG}G13+>oMF%WK8ho{1<@n^!%#Qp)j$LG|9I86sjA_$X(JzF_sC&k05__{F!W>n0HdjBk{q=uqovf*~1sg`8JDQs3$wJm{_crWy%2jXy85}pajb@WpS%!je(v;>v0{_%}Jt;kPCfvUCxif6OvGy*k1qe1SYHrQJ9!N;&U(Pq2x-2r|4KtMao#-z3`WzqkaGn8c@nEWX(y~iibaH+B2ql>qw5{g3#cd?p`Q4AMW?!s%=|0`Mjjs{-ZEzAxfV12(^7cDRx8r_od$$0$L!k#^P9a>FE*=m34#)`)+J}(9NK0$rO{(AT^14J7xw~LAkfA!J*<X!wRhGNX3v~F11v;JlBB#AdJwjQQ132>xA+vNRRsG8R9Vvx|mjGsBO)80(<oVeNAu}ER#W{TV{>FeVS1Qv>eAU2DrzqK=uBg28afGo5He0m=IZ`a2=0LuROD&IpzlQ}60F#84b6k*}oI5Vp3R32{;(yo1dU6EK5U@Gl>&dQ1t{A!&ofiSx=`q`vI82o9Xt3q!qM)I-xe{Cacl&%h^%3Mn3xO8o9+o~``pfjSmSmr+2d&V8-cy6@OW;sNY)P?TM{Q2K7c6BB{bPGL%d8z#9jAhvS+bm+x<QTOSj5_gBJR~WB-GjFzQKV8dc=D`(^?`~j3LkjR+%G~Zn~7OF8`*=iH)`=BD!K<@;gJEATHOsGGcwe#{_CU>Lwe=l`2rM`#(v_Wk134Hy1!f(X(0ZqgM5fN*F~EPA$6qLD)#@U-l9c3Ra9fCfBQ!1wBwyjf)*NlTx?tcrsfIJ`CXi`L^<^F;q0n60_XsF-o|PbC;k_W5=OHg1o~!`0_9G`xbF@i)?t&t4PWEHxXwzrm|?^pAo}|?ktB8CmUs@T%giNJhbnz-EWUW*Xw{OmG~z8#Aj#r~gN05`ed&86E)j}Lh;1|r@AA(wQv#vqO05tm)XsMMG96BCY=$Il*4b~KBQK&PXFAqZ*Gs$oyBg7YLg4xF#AlsGU4LbQ*cqbINTi~_q8L-JnBO5TYeH%pJOx|5h8(I|bT9bHyotJloX!By1U=xJ1d8i#<aOeewHC7ERJFN<1q2ir!<Rm`veLMI78e%VlZT9#wGT6+G@A4H3KiR+Q0Al}4rrWJ8v_*`eo~CN&+c5l4D<5%lUME5>O9UIS{N#2dUrjJ_>hdVt1X61BCG(umbV>KL$#fM>SB#dmJat|<|iap+yUj%9=c}!=W}6Lk#d!-;u1=9u!(yH6zZ56ku~3R8occ$`Qcxf5*=-PC^eta-xqr|=<vsI(1{r|ngQou4r`D{sH)D_P8vM2cL*!QW_iF`NwNKW?QJQS-GZHv7Vo21$!nQ8^$MQQZ%m_KHH{|FEnbeM?B;F*?g1BD-j3<g&-jVCE?ap+4govw=BseWC}M#6%JNU_xF=Q-bHMAQ=>DvC`a0VIGL0Y;{j)-;*l=sN2N+n_Fud6^M)K+JgmVT1xn?MxHR5Td4N3v6-TfJ;PM$!D&8(W`$v94a*qw<+g<C%w>N#8CZ+j9P0~<|aLd~?qiY_h!(+Dv+3T*B?$<~o2#p%uim#>c9e<5c=W^OIP!67M7PTapR7L;cMn+Kyi)iC?ghu{jrSf?vTlN1xWc`)`TUqCn*9E`BO*q7It1wrO|x#S4nn%gdEF#c3V)1k(~FrxW_?xb_gC#<@l5|21VR@{l&<;Np6#}aB?FH_MVd$9=5zPg5_tBng0O)d!Y>8>Y^8$S^F8zo1<c>g+~@JX^$ZhE@nKxtbfK6M2@32&{ZA4?nOJdH+TOp#OKcYE3vH%s3BUU_?LHtCn$;puaFrw3Xz1m-JH@1(fs30>m|tNJwZQg@D!#13~01X`ax$lNf=(9{+rhGO11ztY7iZEIH|P($vUSU{5NUU8M;Jk`HMNE68nS?#TGXch;b>-R_Z?={AB!u?{!vhTi7p27xN_BYxDY@t8kW=k_M+zp2%xi7av^1#%zJ00z9qes_{iNXVbI1$%o1>V{G^6Z}3wpyk$tc`(O8_~?^+@T3{gMRLdZJx@jH}g-3kWFr=qo5)eFGxm)7;Er~9hC+NKXxKPI8*x>*-2H`%eZ_1LT|0K9<Z@StVJ|-CqUF6tX3{H3TR~X8@FXDZ1ZE8EXP?k59L)xdRsti!0-X>b{`2h(nbTlQW-2D*14*fpc=?jNjd*~+Jye13MZMm#dnfhSEfydu#?na%)wmi4Wzgx721pQeWLJ!VHS6|IufBp0$p^=VZPUd+?UeNKcr~Biv-|-uvBa<2(M8m|B{`8$8aRXZ6Ei4<jTS^eE2~Bd=yL5db2ugwO>IBXAP2)xld_PFdFrm7G3ZY1P;z0#Qi~2aEvCAm{N+#iabKcrup2laU^+T|MHuyKFCGXBiAYaa95kP+3=w^;(^6W<bWsb8N2%VdkdG0XNX1O0R9Eify&t=nOSYx-mbh-sAjWo#<M{lr#tJ=W7$L1#@THiY-KHOC_4sCO7^}&y-3U32`9?ZPK7`XJ_Z`WasegcN$+Dd2nduW5%qOLvbgbhY`@p0%ZrxFA_j#(;!^0BK+al#>T)$RI2dXkBW`D~h;T4@^vw27<SD$`Ru-M-i-Y$3y;~j?|70;WwrTJ}Vzrn^AAi9V><;e|DffsJP2~RF>5Z@$Qj@_!s(B<ByXq0>cHVDD?}_hlQ00MKWGt#qz8+<K(ZA$fLgH+|fd~T=1=o++42|!}bxcMncSrF`-HX-TJW_$lzE;!eDY0`g`#cjOrMZZ-%L)+&x}mU-)QP%ov~31DH~d-1R&k{xwvUct2$O(Ghf0FJ<@M8K9+Q18xZr|gUUozanv!^%&1}VpeIVeK!}57psF0xa&HnZ9;8wVbw0LA_EII3W!vo2y%IL(STEMB3fY0d4;y_PZct0#T^+|F=n}Bcxw_wuH1Zd>B3?cIIVnq~)1QsU{bRn8XhC>(WRUUHMHqxf)o99J3fXYP@J8eb+1PC{uyZyt>e%Q{XMl3|4-9%rTu2{=Ly@a}%arLyo8|@?WC0(Y?rkk{o72gV8a$z%-nw>cUd(JVr<0~ojDZ#g80tCph`Dq_X%>nI`jC-rn=YrAkT^viz#ZOP`Jh$U{c%0=JIi-Rv0O`VSW>9wmc!+w{3&nIqns2ckr(qc_xylXAg8MV|o*Tvi01RpP0+INn`iE;!Xc6l(sz#VzeR<v*EHZR%>!6mQ&wd|jnRR`>f+X9QYcr$*Lfq-+0D4&=7EBF++q@>}(V99GHX;RUbw;3|jHp3XHz2Pj#xK=4C+tP+CrzVJUc`VoX_c31Oa7t4jf?h;pF0)4N?{KkpyzGI!~z6euKJq=9S`goe(VI<GogzER+~E}*tPvm7Hun?wZiieACltZGyA3z)$<IbHQ+g0IrkZWA(|s}fbz#h*_z??J2&w*=V8EV{3lP4yG5#93KyTXSjhXFNazUh!nV9<spb;WmMPMRPA)e)wRTL7t7rB6S=2CAU#UjAs$(x4BfR6t^gps>c+dH?-F~c90i^)mF=L?Rut!rlz$q_e;!&I%I3X7zN(y~2F=FDt#C$`BHS()%J^$b<H^`GPq;b)g?qqt+s5t^&<f%?=quyt1BQ1ng&H-8N_9b)BJWa)k)vOqd67PZMBNJd$92_SUb!R?43TaO2t$kI~C=IovH0)`yJ^6#5jUh2DWLlTev&5seO<hP}<}5s;vVG$FfBs<l7YRSnKjyP!v|7vZLBQRmrybpTVE5H=nNv>Fhi9sgg2mFw1`MHEa!5$_*B6RS4jmkBul20#>YPTVhOFSE0}&U*^Pe){i5hNZvAzzD!D*>b!8n0DI21ga5mq)Jj6a01ts2TNx`ZC;-{nE*=LE3SyDT~$q)g4%xIbg&wT=m=VsQbjaVt4I@r&?Uh?=0?dy_B5%97P~tA3zC-g|lDF=+D4jan2#kpMlY$WlaqPq(frg_&GpoDp}M{_<0D7bOKsmp1YdaWB9QtuJBQod4BDX7!Hcz$46nZXSk&E%7D40sTFEkLQbyy9Y1&!M9cgWHCpMi6ZFly_Xi?OnN~UdD9nsk(Uh(OsHNPW55n`8*1(X1zg5^+8yL5;H1}Dv`SWjF47z*-4PHgJKQD7BEV;UIbcvH75@HcbpuQ(N1j?Vu$gxONfTm60C^2>VPR(=FJk6}I&p7ElQ`iWQxP})CKr|u+<Y^;1h~kbshR~IH^kJu3FAdbDGpzPw|J}+JNd;l&(mE;c>=Ygz8xDD9*hGa2kQn&huc;T*p#P%;6T|P1b_dt%SB*tkN@Gg38+6ug3h;t1cde$Q@W>&09c?RiCdQS>0}3sGLdl5AfN}BHkEFmmn6_Lir>@Q+JjJp?x`d<`6N|ck%$S6>_%7~5o?`<DAH=gECiz9s9BD+h1xg!6_FlUmWLHq4G5Lprf_Y{e9H`-e??7zNSbs(fOx|+Au`wIFTB35h}L?@GkYk&;4QAQ)1|<I!l0K_lFal-r&rLgvS3o)TJi5S|BgJ|*zxsy?Z0qM>m(yW$LQFh4omjviq8!jr=aWBA}>XS(IjE^>`3rERW7p3Y}3vIrawEzYKlBUFX0@1R1V!CB%3kRnTqJOwc*AfLhVGiXBrgk2So=I96SjlI|eSGKIa=&L0f`d{Rqy?p!@K>@RtYtQH1!_QlAxNyuu0N<|!@T>EC(02hOezf7<@>X%4z~a*%=IbqG@8De^^r5U)xbQ!K&$56dS9{-~ywHgY7U3DlC;n_-<{*X|67E-A{6S40kItI)U~n}N^W6pug;r89`KPa1J%^oaB@!&SWj+>pm4vVo6yz_=N(D>v`kh1@&iuc`wq5c?&NLxVk<Pu~dUk0{JZET%ox_o{wzfLIH?O<>1*eq`3dITf*2M<Nph%Z!LCmri5w#fYMiE=oaKMZkJ*M=&lAB-|?qtbH2%l790??m*e6hYpOW-S3XsA}ofhI6F`5v`V}4rY~Y%xQjbk(`~K$a_mhqL^Eo0#tdkQU^7q=b`y_c7_Jdb0ZV4<GIPv-w`W#GB}aeiZKCXj)j~#=U?MzO?<ND|jgevA-?5RXeaFZod5cLd{!BR_JqCU~4OLyDEy37*5HG(Nw?0oMf!E5kw!rD2E?cs&j^$=bm{g5$QWvsxWBdpE9+4Cw4#;Irq|fO6ZEabL8wh~2dmsuZm-k_@9$sK-xc`@dsu+r|1Y_Gzt--o5>ye}$&Bb7Q_Ft&!_6^v717tiDzt9p`L1wgkhQS<cOeKchgDNB146}LQXN(x!hS@eNt*XU)`aGOyj29QM{gQl`B#@H4N%Y^kof~LsSvCLV)P3^*SzGETfQ+mWyazsoOG#2|M}O&iTuNs1)PMf>@bc}cT?fGxcyt7~MH+?|#}z9w;j^$q;(P(u&m?|%?RZX~7?}!sGS3F+e`wB`+~6C@YJa}4fa)^d^QO~cDE6C?n1WNHz%RHhnFPYoBc;`2NC6|?<-B%k*I;Ox)F(XJ8;pMD1A8ds?yN}Ini~A%LKs%{vWdj?FL{ro<y8ig;A*4`YHP5{)XGAM2S_YU_SBi!SQpkbCx_hlQ9KgH06%7gC%PN+17*_rd<**|G|rc<8zh9<kn@*l*90~Mh8O)X%pVZ@%{6!$)dhmd_HC#q;bMgbWk_qhpdRy2i=>G^p=YRU<5uxu7})vT=>^XX{Lr%)i`|Yz-C&-_xhe>j-&?$FL#bFN&~M;PkVU6Zs(ctP1ab)=)%e^UGKpSUVT2?k%cKcDR_D9rVOt=%T+V?_I8eNJCghJR)$eAQfpA5S9_Isy_r#tdw$;k(Zqp=#WRfmem8ld1ozK|>XdXP50@R_`vS1Y{)zZ;_P)7kGcRV7(RQFsfS7~T21bFDW**!q*0i;~F#VX9Co>U&}634miErcSL3OB0;xrUexwaV6Vh5tAn*X*k@^TpN*yAIt4_+mwS81}~t@yB<O;7RWmm_2Td+0&zjsB=^hUN+p2+8FiVW9?s7j7Bj4SWyXi+&moaqz?phbjzsfsJRT$M=WY}PqL^6WPa%XG*l1Lzz|kIvf<r;kg<0yIje`b?82P|aXq<H?j0S!@bTE+hEh#tltO4CtP|hzi%ez{l2T4`0cy=HVb_-p*O;QQnI9}PIi;rwNM{DYl?#>5$yy4I5YE#CH}DV-B(il-w+S7wzHXGceuA-=MYjWU2?*Um+%Z8r2pY)NS^-a|WEq>55bF4P(s>LfInf~o6&#?8+|4Jb*tu>UmE^B8RAz6>TyjB*7!3WSlq<gFY%F2R1G6#?Kik!-h%Zt9s)1XG^Iz<c!7Xb53+x|DW1{as`78LKD$<l>D!eY?R_A(Q(JC@i&&$C14pM581h$z|l!04zNH^N#qPWpT-m=9FDymAC6WeB;5FxU94@BWECQq%eX9VL54Wfv1CLWX@XXaG=D1${X4UzI)Q;fEL=t)6IN}ozVAIZA!=}KO-TN$v*L&?}dWdZ&iu>h3qXXDB<YA(RM2|a~!3MT0ZRSDaiJPna;#LF5^+ekmiq8D9yY#n$MTa(ZN=?7@u>t90CmT0~_eQ^=^s)Acgw7|9rw@f0YtRlJ_98?PSBbTY|kFc%@^d7?{iFq<4oi3gW$7A`HPk<0MF7NF9UM;+;01fd+%a`0t^ap+2#<{Os;&wd^*~Tk3VY5ipF!2T3mauFICK9YQ`?NI%T_@ee4%NyprBFz!M#3{-!v+TQcZ2rte*C@hfxrVp*@-*iIPm@7t@4WlC}lT_+A<eyx2zE&Ug0YL=!ve#X>0=^<o6s`m4)<8f+X3x^tktgZ6gk-W(u!3{6we4yJS5`mz<W58douiuRDZ<m!08b(GIBn<aOX-YZFQK_@U~wEpJ0bO|bwM!;i(Nv}OwK=C*{`a@%0v?>rXERh-iJ3K45l_&LVXlKjxKszD9G#ZQYrV_Pgg=eBE~S<*_Peb4L>`>(6L%#G~MZn!GWIM2@*PWk|%sCfG>WF(rPA@;x%R-i+#0({dwuzSq%Y4Q|Dcfs)b=m5H|Sv0i-x-o{bPENnd&fu-lH1os##-v3*Jd}C_JzMat_THTKL_})X99X#bA;hkj-SRE-aq$Ofc%8T2ytq=ihdiigq_CMRNAYFcZ=cAzXXJQqSVwkE;k=parF0s%EI>AB;g=(l=_7L5T@1InpEgQq>UG!$K-d@N&%21{Hg0_|4k*P{vH{~XWA>taKoQV9+#;(D#{0~;c>S0QjF82Y;`Z|(X^u)^50A`7$?NyLJW5RXuEAHH4o9<kVZ`$@^){*TL5hOWgyeDNtU)G=Gt3q@q+@p2kDU}yr){mbGNjQ#xE6_pU@=#RWn$GmZ-)ME{eR^RKnw2|N6S3LXRtHpSXO+vrB)ZmN=ImK7Kh@5=7>qx;d3}BLsDx6re01kA<_WjRgP^Lehxu3NWi-`n($s{xks`ZvnXG11biI%+{hD?g1IWd7aTt6y5KJOGg!}G3tO?w3!0jV$-*-AIn#$WF~BDHGDX+wK1_;8sr;*C+5Kz-hkeY3PfssqMtm~3hrw#Y>F#H@37fQdQPZ{p{76FYN9&NplbdwNdwy=zgs($Ld}QqN2kl=&GUZ~4YkcJV#&eDgeN$zazT?~95~kC{eyxcgY<PF|K%rjTo$-|P#r`5H*s=tbNucDJMHR+QZF2^o^M{m)<71Y$$Kb=Hnjqm}VqKNtS;>Q0j@Nh4Ce+G<Y~<A>#eXxE4xzDIM8cEFf933o_PW%rK)%<I6td-l7T=hE4Cm)-ukSd0CvFXT!F9?x=_^TTSLET8>?F{OUJ-4SqY+MDMA06yNgj%pGw2c*gmWp^ghwsB#(U@#_ZBOyvK^{k1F<op72+bp3pVHrvV>5X_<DSAtN?+MlUz|3#xgxi5|otIbQp6h8bZ(F{%M}M47qsT63Z(;!6iCtqYIluy+!X=lm&qkI6d>y_Ea(QAt$u<+q>*lD_#SUu;`;E%ZKz6eiL4nZ|`7Vs8K@Vz9-HUULUFvsu&GlN@0>mgOJ6)+$`1%)2$sur>580|FQ4OQ}Xoz7tB*q5d&{*0c*K1P1v$<AmRuHI;s#)1`MI7m3m4!P~et56M*wY`V$Vt>5cp?QIz(HyUzm7JtlDw3PpbFM?k`k8ptnigWixon||}`x7UGA<xKP;S1lb*caZ?$v_da9XRc}RHi~zi8b@w(L-dk)>onOtvJ;<qO|y4}S0}sVouY8=@8SG}=)$#MfI)NVi!yndND<{oge}dWlChMMV<a1^n5{Y4hu&LFd8aYmN|HfVfEHo1<tn<>y7j+|zJiGKoo+rWtkR4nBmvP)hOz`1<T|d70%WwZM2RXW(W=2o&>;YfDEa=I_26|+r{gbi&3JPuOA<FD1Ff^1OH0z|Ldus9`o$5AiYXy~#%}0DX2pHm6(by+<)?6qKP}$$nDJMby6zPpB^x%_{@|?jYq4<FXy?E)>wu36>>OANZxmZRfjQ>2YDsDmCL?B@w?dZVXsluW5&x{j5`eI#i|5p^=D8cemCy$OnyB=HR|>%~%vt}S13ek|alO6Va`28zVxp_?`X%(!poCU=g*we-QT&`{vPtrPq%KvKT{kVOGR5~_ch5#PxOy|gl}gdEC;^ELHssEHTm?S@9iTe8{N-`W^su0>NkoRBQ}`JQm+q@sma0=mD-b7^u7iw|=(u{Ha;N2z_tey#u6kKMgSZ@(XzqW7shodl{V+@LW_3<>0I@7F8$9B<Wz0*Ov*hDolw28|M2<WPz?OW4&Xi~fruX5{0d>nQyv2afh~qBnBnU!C_+MlJ+Mbq%0I4jAJp>02(0kg47PxR!@;E@)=Z*p#o0ehF@EDPL^0=jSewpjh7=`cYKP+Z3O##w&EHBo%&iS`Cet^0JkZDVB=zsoz*KKJ*67<l<JxRzX1oDdw090&kbD1&n%DK?SY`#~b_^i$Oc_xrORoJY`KG+Mj**81-`6Uac1^GtDyux0>-X)6f|3khJyuhT@%KG8^!dy4Sab>h#M0Sl*ag}OSgbT+p(y#9J(!jV{Rpy-6$^C&O_DOEJ+TXd*28e@r2l>mAuCvTB($|1*{uQJuUiFR|uWFtm^~=7V3?eV!MiTD5qRx6BF$mUZtM}3Z+vBt;0mka3T#5>~`v4Z$chkWcxadExjyUBZcmQj{f9Eo|fw|>)28CXP`pz-dl)2L!jqvu}@tuV(X`cd_GiPS(*}C@NPS%iD%E2u(y-FTl@`9HGS1yQ`K&et;%n@n&?s@&QOg|tLwj+Bnh8c@9-R{>YAW!IYQn<k@;1aj{-o{Q~trT%dF{R|otfI6&(y~Vtov1|AlZstSVjNLkc6eJ>q+v25Mq<qviJJfomjpFf2ur<bfi49K1>&%Bk!O!9T{4bQg}M?$JtB4m-)o!A@u~q8Qs<zdX5%0D5GHb%x2xn;@amLtpm_^P@UVo#7~GiQip0mVtFbwWcF!Ga@DhX;E%6?TL?D^#9k(;8Kk+E?G-Apl5%jPfj=;4rXi@-KSKKBJ+>O#3PnmZ*0$x-2zGPcf1HYsf3Q}hV;A=3#9JEHw0x>1=iW|dEZD}M*;8#GqV1nl^gFR-hdUQ{t0-+98d_yYA3#TB^SoCnQKoZ=H5fBWrdfkRnjp*GzdfEc~$M~G=-Y2l3qTuHX?vmR9hzcR{wtx}P+-DSSjrNxlcqG}&JRJMAs@6S0mqD@XI0Cu~3IN9zkQJ8|l>vub<8f^p-)J!0JK&@S4BWIxJujP&8dcwv*krWWN$m4?dHBfE=ze2bVNM0|@W&C1#U9VEh6Q6?3ew_EBHOh>$IpEzzX;zPNQiMGa@g7>K#c(cCNWPA9^19HrqKpJbjT1we`{?Y0krlw#DJme6D=|{hbKJ>&*-J;XEx_GwcYrndL|=QfWqBugJO6PB?y<;1OvhhD|NvSN`ZBbLvce2V_+Q4dKW72=<UM1Ei5s2+$#Kq%pGo9bh+<;c|hih@nuLzt9pA8LYtVKldzW|Ms3KS^eY?(K|yR_T6SFgtIOOj_;bnn3b>(n!0JAuhCy0qLf0+Jb~Sc`$=vN?Ol^LM!lg&FcOY~jr5~inMXc$Zyr}~$>5zNt-m*J97&3M13KJ=qE1Gy13r73v9KsK8+^_4i>v$^d2GIaKjy*w-`=WSjK&GQiJUnGLuT+~<>QiONKugOoF51J|!(kbsRoQ(tpQVCs99h4Q%QhZA$W&SJ_fe4XOtT3*1HYZ{A1w+2otIJ;B^AwMboDFP*E!2}vU=P~Sj|YxGDn}m00GK2#RopaB*!ke-Cw$1?R=2u7YP%#)OtqHdK;jBK0rMbumiyvEtY-Y3#|%C3^^n#PU4c0dTefNR^J;rT%6j*fC^cbyasfuM4<rR!UvW#QbA$?eBt6>b^#kQNMtj8&ag8XQ0{BOJaXilCC99HVy@^IsNXQavk4z{)571g%a%%8SOX@LgqjBp{T4k-di-6C8m<B|Hs`N)u_Qv#AeLKHInt$KR6fVUX(^=8nsRHh|0w?d?6%f@@UIHjBRVcrWtW|C_mq3BWUs$SetsM@zT_n}vnhWB3DOa1X>R^XP1ut4;_+9L<5Ud8K2a79u!*NGAC*FjfR>eQ!-XBBFr^N69+x}){|aqx@i&ojrf5VsoBwE-Tpl3D;61EzR(L9WujjpGh?s58jN|2=GzNetKA7*vbIH6o62lh<FcAkqg;HVS;H`}C>SB$$vVJY-g%Fc^S){>O?_WQJ&}F6q#T&+i!d2w&3j{6jIUVLot;?hRcw%);g+$(j;jqgB%h4PV$fCxJ4ocy851X3Q{ZY7RQ!}SAaoc)PL}4gnD#XR&%<f3S4}?-Twuc$bLy}Cyx77y9$#^T0zCo#eDxiCU@Fi)~ERe3ik1!ZA8}qZ&Y~(#fG{+FB0nUPCs6?=|34tF>%P#sWVoXV;!iN{5ZD~p+EzLu9&yzg&8==4qv5)wV8+Lu;HaNmn6<!J|YJmEdg>+>yx?0{BXt@Q9-RqP}<YbxXyy7?+)qV*s^L~@)h4DQ7-U(0#-uFhmrnxywZ1q18DCSkxvHuZYiYM>o8hCtHgN<@!mWh4PmSw-Ro$)Sn?6b#DA`k`xFEBYgj?0`B6SF&zMHK(u`_HpBL{@<09L<<~Wbw9&0+i?C6k#UGpk@Y7N?;C?hOx5klBFuw*-37-M)<H}#+X~!Ej)3T1W;_O7^B)Nr-gr80}ae0>6H$_ckPD=OHG3)AC%<j{@cYvOkK6JnRI6{`rN9K)AAxAqAzH?DFJAc0T;2uJX~mHR;*;k_UcYnbxiMHh<i|wjNtYx%}w<}MADgHQRyc7d1FZZV+N8M&_e>nb#eT%ZO<{{`cC|hn~`vm-yT94T!9yCaww+2=)d)WQRn~V5!YGB6fJtfRJetmuVvyPpS2nGP|}>4tPV70CAbV;D^(J>?Nioc4g?>>B(?JhGhv$!k(2EG&Euj#D0)x0*zC@*ipOwG$A7sZ7{NdC8I}(ax)HgoDFa?S;vq(&N_tU+{9cT}6S^Mqt0^Z!NU*k1t<iy7MqkNDQ~(k~1IN_E@$m5N1#+tm!I~p2WPYAd7$vq7qLn>tD|?#9rkIV7EgGZ**25hyeC0*<-;DRod)l0tPjf_zF*xW;w^1MTK}bS5UFS1hXb(S<-cg1nufe0iI4<XFXzSSnF}JcA)X(phKy^K47zfk-J2)5~^~a2qm#T7eAUAd&SG44YYcTt2;MP3aJ|7t)u+<3Zw_}~QjGx|oOe6n``LbKjSXN+jQBjn*ZeQ(|Xx8U#nhee0`0s@eFSH5_tH#Twq1#TeUfDP-bw#@?g8b`u5-t~|DNMVftBsDwg!Zad+S`r)P-kx`9_r`(vD-RA`-36Kv2M5GthH4tVSxkhj!F!ON2*@?v{c(gga*o^L_H1j2;*RhQk5=i)(Oe8WE(vcXc6NRMlm+}0Y9DdQH+CEAZ*5B$x$py`eXRShQ(PkD6f{|_9$yiDO8(#5*%?XM~L#!O<@Q=cesWNAyY}6=m`U*R<ywk)HIDx@N{H;q>O0po$R92{Id62ff*Da4C6Z`@&V!xfk<V-_k+_T6I+sp0FxmllOT0X@JjjEuNBRex{dS6D3pD!Ng3f)%y6=t5R$STsLz<TA@msfh@xqsL3&r*0Y*IVqsJ7j(yijfoR{2@9R_=J77&AN!e0C$Tu7C>bR5l+0t6eN&l2&5$Re^AWegc>dS{ua_!MqUIGr!MKFvzFeYHXWH}m{?&i5b?-J(mVlL>h3`B=-Z0_>gIhUk0oi(%cm7gi?!Xml7uxLAJC1xbJurfbYX8Y)k#tT4awl&mfdgo>rIP*8eIvJ}O=4EpuR*3Jc?l#9PsIc@_bF^!iC8oVRrp<9_&*vss^;RWfx=JUk%N~(o%no{r#41nLr9nn`Yg{CQtKnB~6y6h(IF5f&$N0f!4fK}0=f{-1er>d%eKKhH`IRrX92Fbvl4gZCA)<B8CN)2CV5bi<YgclrNoJY|Syx>SHRnnkAXoHKOUoPH#x%itQ*(I_$Wgx^DtS|V*=*cRvoQOz}33wN%XLr_G#nT=j^#m}zIkLNCDA>pjM5Nn%VWG%Sv@j_1HD7>3RH&2+PL>w-PgKGp3{S0{T7}#EAMXt_A80A4QKV_e1ZnMq6719H#ykrOU3xu9+(XCZ%h|TQR<xfsuba)^AT+c@0HFfxDs^TQj|44K7WxquqRhg~nVR@$FaTj5jMmq*rttk`s6ACFF~*<;%B7H^aK2nW*RZW?wW3V~FN2aG&aw$%ewhFW)2wnaiU1$?S{V56t3DjO)61pK)C_Ig?2@sKi*zGVj_F1C*83KS0eyKUV(*}?W&2heONSWZF1;#=bShv4v-AfYmB<h>sf!|J>47%Tv1KuNIP4I^Nq(IsJ82?APNWj#8p0i$AyAmk?t*YR7@ja?aD=paw78UWC@IXVJG+_IEtP|eDaY9u{$?3V)8Vy(=wU=)9^ap6*_I*_NHGrqj&y--H4m<Ld_%CO7`0fj*0YP%y(|K}kz<2QIS`d196n-SpqTD|+!=ZCIXVEyJTQFVn-KR}8yLvn?@62j3M#n@9$&x_IRQWeDwW}i;WCyA(w(X|^;smm3YJ?=qsNa9Oy|~Rx~kA*vBT4FABMxo0jeXzaP5|Mn!{8hse$mc4*>&#@A^_ALLtia(XiKomqg=|fMMq{ZgE2WXrQe_03<dRr7O`4UtvC>?Zl+vp68U{0s3XHq;2xhO4hm^K5ab(zxmKQe@hBnkqq%AC2q(T^D6W15wt+7;E7h2iB?>p-_mG6fSQWOiCBk+vu7ijTkyyPS^K~1#9k8mmV6u{<S9l$N8g1*@Qn^0U3lIhQiyK=o>nq;Hp(bP<Tr?|VC`_!i+^&IBrt%jowzH4pyT*gz#jtW%0V8A<%jyke)x9$qo+U0nss~dyeN-;@nEY9rW2Sc;qU8-wD(yY-NFg!8U6_Yj|@@~LNk|vt1~1L<J?&}BeC>xU62ZEk~c|Z5VXC-AvFlaML0s~Su4OhQMXbMgdiPDLop6B-vmm<pa;r>>*iE!x_Unwm~ZETrf9~WQwijjy%uWRNSAMH-kn#&fjix^=m((dGYKvgeZ^oDD=CK8>~fu~3ML+nD7OFn-UO{xCs%SG=`L2`?xYVbeTVS)R3a@9ya0A;{~DxcT**NJmZ;$PgA@*4o567U`KspedwiASud_8mNj$dHnnPZR9zbw&X2}<8Ew+G3w37XRNe)2rbjQp!@ENxmIiVd-82oq3(q#(JtH_`5#`0=4bj_K*3j-PP_rmcpMWD?2R)R@R$8P?-ILs*w1d#Bi609fq-|)s@QhFDBemDYLp1Je7Vbh=rl!yn|p1NfN12^Tkv`^_Um=FZ+>~cYpQnrY5j(o^NFE839voaV8x%L3Chxby~%?;5~9j9BVBLIdLC6aex*O5&CqSK*p(-=K5S+el<*`0$NQDDzDnA$iUVgw%OunHPoR#-*f7lbGAstM5qYx`dt#>BGMu1>c=J;4qaN`bxaU9BzYiA3-&jRirg&`xv(eDI`ZgU<fPGT}l!(D_!5d+N*mh))zDA>{&*u0xj46=hHy=bYhLOWSf3yw_084{?errBP2+EVh~|)J>*QTx`pA+)pVNKrRHYh)`u@RqaA<*Mdcd(D2BMY%TjQCd061{V=HtzI>ZOGFjOB@?9$U=`&~x?O_yNGX87v=&}_+Wx=YsI6T%&4hp-Zz`lzJI>NKYz+j=sqn?pqo-vbmfur3>5QE-bJ%~$HA1)OFkuJ4h2qH5i8G9}aff|EbA+t6F%Yj;FJBwb7;WGlcc-;oztlmfcdxaUYo~X74nSUU#dmOXcxAOcC;I&wUU;<Q`5%t<zNuXUI7}=WvuSVHLuz3YjzAR}E^#<e9<E3Gskqs_ZF<psX(MYfr2vt<X5qyOK6{WtDwTB2dGzxFU`%m>q6YvO|A+U6DB}_EOck69JF;)=bP)F3AO}U?jrH<cqf1COYNH;r+-(8Rw3LT2N@{4N_7C{~^Q{3`~UfqNvU>nb@ZJ&NkMk?XV_4h$SPKACMNN5ukHT|O#w#-W+3dN9zZblI>iRq{-GH6f8Sv24-wRE{ckL|Jo4J^wbJ=m)3=N&?IKW<b8=AjDnP<K3nA3kUcP*$|qDI4|YGcr+eE6gpjJ}gn~78lAA&B?E-emz3sh_M%TDN9oyEEsWtpkO<~;Q@V<=9@48fZ8gHjj*t5yY$&yQM_T)Vx~jj<x~czIvxw>^Z64cqJ!L8HVnBBN<@br_I(@eksvV*0>N1NGSK8il)sO_S-uRB6(+g(UwNC;#%>B|+2a|MNx@-=J}0-pMD1`9Zt#4E0!U<u3rg6QiUO@ce@o9l^0^LTiM>4Z=Z4Q%2XXNbtD%=HIR6CNSZP3Xd@Xm#WE6%vWWqeKdm3%JLjdqAyhF%apSUwtcZmbzXgfs5u`USUvDnr|l(2bZWAh#3id<9%{W8xO?kPgogDWMiN5<ullDUp?F-TpA7A3jO!E?Gd>Mrk_q2up3x_k=3p3Dz1-+`f$uB_eOj-Oz09cJ}`=}kw@zpOS6srYu{9_8Xs;8!`6$9iW%_-XqT=S!_HX}T401OA;WJyTF@E=2uIc;sr*-Iaq<-%S=4!TC$k`B`sbLXvM>ShJ}%xbkjq_5V8?0N!dewJDs0c3T68C=XOzer+nKUJaWk7zXq1?(c`cR5wVE=+J-Uwg1@o9|>}XZ3AV81ej{|m>8X&EJI_E;p!G>!!7{BLcS<af)gfVEQ&}^Z#Ws5J(rPDsB4HLK6+PXodlDCwYqs20MF8-CTY<MF;4R@)t@GQl3YcI5ZUIcg=>Ijf|_5MoY0^Inbg1(yz7gxSFcMeVG4bEZ<0*3Hwr~6Q>4T#Fx%d@@kdzQck5$VEKx(#643w@b5Yfw2>23vC1<4HK<hL>#ki+a{}_4Oz*yshKtT^a6cS!~I)Q~`QYVPl?APpYxgY<-b%utoBq}BZ@};*BTR7<@7&KcdR?cdW12I93WD^^rbG^KaCd^lg(^FB|;G?0<&s-})JbfwGo-YCeh#hBmzqzvbH1p+JVkLr@7O~t~zm~r?_5ac68@8$xT=DG?EzUA}v|y<zw%HCLBIY;(gMlwvx)4o9>INwz?o(vs-WT<UpHZY{u0+#B6I0Is_NNQZnAuWr76W@`>GXPzx@Z^)yv8~CI1=(X>^Gc>qqbD3maV^iU$&GX6_QAZX7YOx|NMHa_$mr5X2#`1)<%Ib&UPv8BQ!D;>8)?i%2SGZNitVOeQ~9gGxL|YcD6dimBhfL;Ch(|TxnCl75Ru@k7a?oE(QO@{JZG;j-g|=ub*UAyUA1b7--ZU{Cx|T9f6X4nGoX=gf~E3+6|9Qa6%d2M_xN~z~Cfnq-f)06Y1D$VDgvuAXz2*?F-Wk|3zxb!fsS&%uAbHNEz`asJ4R;@?bA6Wce{~W${!K0pzIzkY2}Q$@NO-x)J*4gqI<Fpdzm5^U=LHz~<-UYNb&tc$x(SC1M1wzyfycuokX5o9y9|3UH;f{_C6((LTF8SPP1&3C9M)=y(X%h?py@5O+sfds~TY?pS2<6azfR=O4Hr!`1E0-+L48V@76E3yqHS`IR|e3_!5>s<c;T1{5GIVC2j{p5}WUvUPW@IlAKYgmC0a!$z5>POTfS^JS240c{&VAg{F5R#%5@^WTIKoX4*yqFR2fQ@&vVz`;Dj7$HLy$eEWooLAAa>;gdTPX7fMetAl$Jvh*-ok*;V5S~|C7|NOatdYL<vk(q7y=uDBNd5qyyaw_+=X5EfY6uRQlCcv-(q0=-<b}4nfY8isGL+(c?L5^VNsSWtbfEMjst6+=fm3KY(8Lo*j;)|A-Uw6eN4L?1Yk@YGXwZ?YaNkLDE>C92$taI!(1g^oMId0ejWXi$Qbi)Z9^;=4UpIoVAg}Sr9Pdm5D~Dru67t`%u!q9}n{eCStbip-^R*t&@42{<!hjeYZ%Ciy(fgq_RQix6Mzv2Q?#K6<PLzPzdk9O;$4vluoAL3H{fSAY0D;89iiVbRba_%Jh9hMBb`%?oHyV<*g;cL@VPIwqcuBN`ib3yXX0n7WM}+$Ux~6$mg2V<X6+@1vZ<cK4=>nj%e^Js<QH-^1xBe$t)lcEz9KdZAHQ~LZaP4NmA@|?#EVyZe=8zunDIUtQ%AT$}fcyRvH>sGpYGF`YN^gPDr_*D5FR8pQLel~L$lZ*3ZIZ1?5={VfE8wProltdUL>(rqoB!s!e*EWf=bg9PyE{C{oxO?rF(rq>SRIWV;&7jT@%wHHwt%<UGNW35UT?_b%&LJn)A+F*2ktwKT~@LYasO?ipX_M8(c@IIpv^7e7ydS!4ps$1s9w>9#8>#X&idFOcMaAAjVA3$e%tDd4Dkkcf|+!;S#bBI0ZwC)=4MZ_0~7Q9-Vvuz+r>TGC-6c8;AxkM1DIZY1X!XMp|v_5y-SYPo?3e%ylD9^O^Xfi5)GB3d(Rk3X0*45AtqYdt^oksd+VVtYf<ck`SI;Qc4l{>KU#jK@5@<X)LMC5^^@QM;{oJ4dg)3K9&|rTYbW3L5a`slKb1y^61qyJYt15hLAtDDM{1{u_yW|XMBz^pHAHtL{1f5jCPeA-_*%Gv5|-_H3K=|{kC>4rzJk1i!Ce$a3SBH3=swvRSm62lrv7j2Ri>i^jH?BKSx{GV0DOvWy%v;k&O$&xUs3asRoh25AFHo_l_O#HjbYq3*0o0ML00U*eNyW4PZC|uj?`{=3RYaE`5E<CvCxw42Pvtb2?iP5i2E1^G@z5{x7H7{Azn6Ge*u-pmHS7WaEqw*4X{Fo7dUtyQN%3K9SKZFWd`t3`k@X;$|Ry?+t>o!1dC<W<aa(ZDPJ`FC6qkl`!Rp;#K2-u*040R=d-5em9>fBW~piaY5!}NPot#_G+pOX##jacdUK0tPc6_Cj;URp7H9EWVMD_!HpS>K$SJa^C&8X|S9^_ean`D!HQ&>?^evplzem4nNw2_B8<V4GBAb$@n=KGZ;OGFN`sYAb%>jMtVR*I$d}5b9mmcVREs^A5cg6ub%FOB9Nn@ApnVG$2g`{rEo#|*ym_btPGcacS@+>|U-%Q7?Nl3%%7NA@Xfg)f11$qAps08o|`Wgqo3854HuAi@VvUK6>VkB@dnL^9)6rs;4jXJoFZW5GJ_pOj_;Jqyi?D;!v861CifL;nH;ebj%*Du-|P<Qs<lPdsYusJBXgeLm9A1(UGPxE~28o2<&zOXawcHhf)z;|yso=!kKJoJ6XH<Iim>WcIOARq)Yvlyf7Bd3lzm3gbZLvI|1F}K5&9)d|SZi&c|1H|`MaU1P`{QY&kl@dM2PF+VjmR;jyDE_UK+2GhWpr$J`yJe5fkC=z_`46EZIt_<sXs;*<IFf*y%bY5c+D5VymsOCbLd!ll*N)Yc3ZzC<#U|hppHZyrTZa)zKb79T&x%V2&6t{BM#70o4^$jS;^?B7<sA<5flu5cxh#QSLoqhX3;2)AoZkwb1V-sgbhl-<5N0~|Fhk%%oL(#0eg8uJfcMz80_T}N0MjDckLzx9cTt1XlyHMR;eC97^gkx-m0!8AS3L}S?vhG{_`1epM5BlouVWF<y=btom-%#3h%ILQRT!acQQ?^OT*bO+Cq$?dA}!ue=!n<jP7uL{eOPF718sF$gq$K#@cRMm_=*)g)FGY41dbJqOjB%h&-JYjk7A#a_DKI@!n4a0W7x1Npf61}7Y)`n{R+a}u;dZ5HWQaYElcJrj%gjk0~8kWcuhI+WZ79Z8k!2Oif>uA)gDw(feD2O3om4_l-p3$f6*PU^%#XR!k*$0i<aDBe=y=XXS*gRR(qzy)DPd7LT*B?7w)?90hJ*D1A_^kjS6>#`)b8X5K<B3Y!L-W^8%bM4N^ojSYgVbg1WPul6s`f0fD2uu~P^5!mC>g#A}S9F6r4vKQ+=drE+8NqA$9fpHu9fFMp-!zTtt$jo)J_`WD8|7y#&E!c@ms35=wLU;2v;Aw-lc(t=R%$i}WMhZGllL2WU7wqVc~Lk&s`LxXR5jupW8cCk7o<c8s>eihu}J88ft+!4jP<N1ThZaM9Ip??DwP9Od&VekW1Du&(SfM`gIs~poO>&~JpE-2c@RGEDwGl(){F}%U6NLwp!cuiIc5{9m}PkGqeY-rBMp%x+Ix?WQH{fY<qno2L&d*zBq$~T&RU%~1rz1Of4tDXECU@m8ty<`oN#S_#w=+==1EpT}_CcUeqqV*j?Z=nt(N(N92Kz9zGT=?hdcqk?Lw6U=RY(<s3$tu_RBYf^ivyTf%c=0-a;f2IAj03{dCS$#mjI(K>o)W?#mR6BH`r0v==^*Fo4YoZGLC!w|sgR9nX0!{kq+Q^UFrAQ%YnG~c<#WPuGC``x&Kk@tOj<e1%((Becxal+vIeEkj(8%TfzdSuxqlY4X=U*f1k3#sd-u-O;{5uga`wAHXoC?4H3TIw)Ns<n-NFF0p}Wx=*z*L&<Cbe2aOFJi{(p=ix|7lhTUITt*|>Wx#bS-TD!I3dY->e3Y7cK&s>v|+u{0Fs6IKTeewd(eiK|Lm0a_yIikDY`#j5*lr=2#{Ll75RJJ>BUOb~gEzZ}Vg31IO3rM*fcPc6svs;|8J0!Y-(-h(npV)bR6=9KQo0TPIuGRj3ryB@4{QrC(&%ay<>I?E`ev97)I6r9-tKSUMbpukNP<=pRSZZ_P~AG#_s;O)G6N)9ox9&DiwREEmyQc4jve1l4_Nm<zD;&OI)=K3UK3#!z~zG<H8pl(#fmEEz8ioOpF%2-JZ_7`@mo|22ay{zADbUI}nCyW&Z4V1@Row=PW%W=(ejqr8h*Q)~m=>veXMGP4~X~AC+(m5Nr^2XeI0^9QT2){L{TN}(z&W95B9yN?{6umg|#Y%xMqBs_yL~AXl8O8TG@}Q`|3qC;<d`qK7j*=(VGG=YO&{s^f$0JKD?aXsL*`5MUo_&qV^xp1{v(~xrtXJg}p@5-g8S!jSWjRc_7mFwr644o{op5AA0q3<WbL_ZOP6bH$7??FHTc&KCTAU*NpbM}C^$D<H^GofIq_2KObrZ>}Dc5>1K6oem-#rD;XCl<1x|1b+8d|ek=|{6Z@J1L{?7)h_dlMI9Ta%x{G7kbne0o%B4rR%6uwbp@yRh4LB4NzAif9QAv^DC4xd5nBxDXoXZtD}JRvyBy@#LaQ?4`URusZyH%OBAUq1o3uRr#y1yZvP#A%#3R(pYb=rAPn(",507854),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11460},{"Atlas",24705},{"Heist",43766},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",20421},{"Region",55303},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15547},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88441},{"Mix",23637},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49359},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",108840},{"Radio",14955},{"Guns",37445},{"Boom",13509},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",42831},{"Arms",91142},{"Skies",11986},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R84"versionTag.Parent=hud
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
