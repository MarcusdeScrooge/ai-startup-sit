local PART={start=true,armour89=true,inside82=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpaK;g0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8s#0~_?pp8sY&~T=v0{~xqN<Dl;e;0@x0%#QM5=LS+=Hz1#IUNqMp#J~sZgd$mQYr(B&2f$s)W|mpKOdP55(!_{fR<7wnPiHLa_1%v&0_OX52MFl%ozp+wghDa9|m-cMkBW;oci1cRO_du+Q2~iq-#!T2c4T;lo3A1*tVCLsOp3xgleA;3RqBr`&1xkAwaH8SHd$0#{v^p6PL__E3ry4krLS}FW1I}1*$Go->YU>e)w=8AGU?;h6|ayfeYEpfmj>2VexGtVFmydT(E!?)Fpv(A*`@+GIG?kLJAoGfd(O{P-TlLfP@f0NC0)=1Pz!3K)JvvAce|N07#)k-O%{ZnL3>h$61f)D!9X;NTDzg)Ukz?IPYz<F4mfC2>Z&h;h>Qrx~`iH3<f3NJ=Y8!9X6Wnu<77%9Myx-)GEnci8JD$Die-JNy$<Tg2jT(WK%sLRSQH!lcB*efD5&Hkiyw+*Ctff@1)DB*dO7ev|pSMGMsat^nJ|V-Oe$QlZz~iv3u!ffJzwd$;KN_q{>1<oQTk9A}eh`(#5zbh=B<opjt-2z)&$fph^T=ed^~aFv7NIfdm&yP#@ch+CT}OBIKlQXbA~f;ZU54iU19$5jrAFx6f%Dt5G*0fYTzXArU3|*RBw}u!SsirOUjOs?v&TNyGHSYSt%%pR9edt|Ae2p@M)o91<8L5=9~sb@+f-E29$<9+0zIT22sQ^v+?h!u0+a#dx}FI)_)c7hQLW8r`e_&{59+h6|VD>x*L4^|pjS0&Ho1HMS6o?c8MqwitokZJ|rYh)Lei<=VZ_07+5%V%(PQaivsYQTTucDd?Zk8}2*bmX;Q%AOS8w!7X3~5TYwl0&eTamacoPw%t>WNw&2X+D?-!lUS~Dz|e3}KWgB|h;fObFGxT|3aASxcm=g1RCQvCx3I-+Gn46&*1e5od(5iW)D(uJBm!Zes8$ov_w$^-ALoHwQjO3f+trhmN0wh_yD#3Al}&+K6vRLUl?YL`ypJ2&i|yJ)ypS6UT4AjrvRXGrT#Qw$qLwBPhpYEA=fPS<n^&l7ofcdOb0MqpaNxyJl(hsBHP9u#i^JN5<OnMTWX5IEl4^(%9gs#esUhP+Eg_+WU-aeEyy9i$WMWUn<dOnXUwaTweg1rczV_6qW$Qlw3tDu_j}9Be2L~TKJaow5fU#i!88BRIG#QHw9X>EH{0a$+TG5`>ye2;_Am(D4*XP6|;$)m*2z<Z_Cy+n~UO?>w+(RTs##&;uv6ekCVU>N@?){u>if30mC+#QNyhLn%%F1<hRq?D$-&8~-9nl5}PH3WRF&v^yM3vC)5Kut{M<u}5X(+=~Bs5ZIgl%TV_SKaYShW^?CJYfAUX$ak6;Rj|EOmjRTnHbrozB<__89?M1yoyA)k@5S|IB&&&YhVU(n2^ly|Rxj4V1tK)QjHKg*W-RcSdYm*4VB8wVc&w#BO&)&RB$>5l^ulwbv@G@~E;-8S+*wkbz4f1QN)AC#3w_^K3&)iTKmKj-IvFX4p^4gn1L?svFf&9ZlHaRJ{okR+-30lYD}2e~Ps(-31L;80@3G5m4cKePSssC)^2}&u$QkiH63TGP$Qz$4Xmz8vTD;r^9KH`=Le8-lo12^Z0*X#}Np~M0Bzh$_NR_MAl(9WHex8d^7&WIq{5is2y2PXEC*UvJw)BL?V$?LZKR(c<&RTjAB}<b0PwXSj^})H0NA~QK=Mw6^vuzE{9TsZb>JlHQ{UsM}$$@6A_8(rF_wqfJ{h2KqalUW-M8Ws@cG3SYYmG-C%$K;emr^XlTgD@UYQQJ2X5rba)+WhD_JGk(nz9w+SU`h6fC8st#eder`V_SE;Xt4uUR;X;uijAs&zHNYtsE5F;*_S+Ql;h|4dGx;Em{?qbK*h;>nOL`;Df(iLKItyyO~s?;1^?Oh~a4_(*GuXfU^*F+~q9+!~P1#1#s8g(NI+7DV4m_;=ZACBZX5miJ;N=c;CTDCPAU5V@YS7>~_lrrIP5b2QUm|F8+XOhtfsjjrt4Yta-d8+_50S%PEj(tvd=}?A%5Oepu!WJFj#58>8-R=&O@nJ8dE+f`EK^N$XYylIo(%jRY=DCj1-E@t;-q-Rbg%KOM1rebRIy<6hZFEhoG$DfH6Cyf<yZ^$D%OzeF(K0dc|4UQ~v1jP6&v@*Kj*&#<C)o1;Uqnnic|Yd{9n^Mlo4b|uCoviOy|**~CI$F6DZohN3rigtS;#Uj<b55uV~5^He}a?+jVl;r4ob7(VAuN*Vy$<D1cnmEM)MjRs0~IY!^1n4|Gyml5@H;`-_2h)r2QgyANeP{gM0yDAH5w{-`gUb9Ut`RQl<t<N!`E59?W#m<@ZHfK)EWEp_BYrj2CX<kz2kLy(o&$qyU+fGMPHq-j8XHO)+-yYCW}OhVGtp6T(e1H`hp?Z#Eld=pZ!&^)T%^u0z7dd}`bSln4@-z&3VrTgOCQM;BY8$!uuH7jklP;jbAw$SmFTek*&YyGU+^aB4^U0%~mT1pmLy$Br#YudKkmuw0L2GK-4UT1&>f=F-&?&mx0)3<-C2`e;M9?A&Am^m^igJVC-7tYcB_++9m2T{0}Y=(}w{r_5+RI>nYkOj}T%yfprW#IAuD2%ERTmJv~jlIw6C+pOBrG*rm$Zdfb^&M7f6)2*Q!*mXmO28_+eb}Wa?YBqCPnYyvbWMHQE<*%9tpF8K;8W0~ic=Gy;sL@wYjESfP*{v$eVG!AH8vX&f5TZ)yphQs=C!&z6hFXZ#EUL9n^}yrtEQywELp4Oz&u2q?IZ``F+KCd?Oq7W}9x9H2P?rH)$?kGp+Iz>fB;q;YbaXLZt-b5Z$F|F5f_eup4z7!J>24V&UT>RdA1;r&{a}Txd*v+3$A`!gIoV*cpk>v8G4HKbaDW=b{djHoNo%K@fQ8@yH6Wn_Y;G$ZQmvR~Bmr9YnYDtVE0tWz&L*#v(!@n#Rfr2FgrEarHMmi7soR<PN$<1zZaC+=tSaY36FQK`+mT{Ek|5S&8D4uw>v9S|R7)6gBI-jGiD>Up%~7i2wh%vsXrHXs3|iAt>%+ZEh~`0@M6?cEyIxYwMwk_nt#h)XhB~B=CGu$>>NS!H>ryY?N<k9xDmJJgR-2?03tJ4tg^iX|A(mYleWliN@}XU#PbQcsv5r$@n9(3~cgd7X$(CH;NhiZJg?rMmI2NXvoOE_ewy_QeuE?cfB9B#7vJPBE)y$&EFwrfh24-5r8IkPgvTV1%h|le$F7E4zkDkC<Ht3*HpHj!j0|+JZR-#7MWs@U?gm5~H^vH<w2nP;?-~D}`Y)`h?Qlsf{Y`v=}+fYzA`n92&bX=z-D}g$#-SGwMI8JNq5^|kRMrCe8hQ*6)%NXyNy-He-$5Ud1iVF#oxQ@xhoUn0g*}EpaB~?<1R%NZN>vTF6NrOA;?^oiCD2(^bOIk_-p{VE;KFAdf<f)!1reNOK#!L3oW^r*DzT}Tj#yDeaIA6!Mu_e>@zLdI~GH&b18$zzk-<9K-YHKBCDYYo!gpgtT-ew58fG|c2e;K&ph0^5+Rey{Q@`KzwS`S^^xk-OEjE-kxOq>z&iR?(FV+(Y1FBUB>KGTtIWLz2fA+{Vh(y?D?G81}B=vZ5MKAk5uVjV*G`xcvrGxNPoeltJno2Jpp88uJywV{O-3U_6xt}Aq5ryah}rT}eA>am|+c7xNoQ*)tn%WkP2Pe{2lFup~s7*p+k^OVi7GwfI}E1`7$j}i7{*RE~Y|M`p!QWu>mNhO^BtvzBh`clt7W<IEiZXqow23L;2xP`6}(cvbtdtWq0HrCeD)Wg-&;Abx2_S<JQl1t~pX(>yRLFs<;Z+6%Eye+86hd+77?u!d=*xa(cL3aGwq&<1DU)r-{h-#z;Hjw#frLoyTj9)NpZyKND%}Ys4yPlW7juu*bnRSJ%4m6pD@GW9nOw2{pl(4*~`_tZ@4Zg3{;(5cc<S0G9gRtlKYYVuYX>K93-{wTfB@}|md2un}zNR%6FJyOQZle?SdrTMbDLX#N@Y)gAWb3tiJiDF4$do=~Z5y*@)BgOy))VyZ(-WVoA@wNYrdM95j2AHTA1CFMg|6LIDeCF`<{9S%s%pMo$*eM|3Vl<A&HN0T!*7i#{OGZna%LoSjb>nmU7X(9^TY{=X>`i|uI0*pakI%d$`LZmywizccWDc4#09e2S<$_Zz(!nTG?_Umr={zb?+x9IbOdzYd1kUl_c|^^c<Edm+D^JjrG<OW8(`O1t0;^z0j1IKL0MG)O{s$}w{i9}Qv;ouimu&kv0e9X;6}5MwwKR6Ek?(-_Tj9!jt=hYznzNxuP?sfw3n}hbN`zivOnlfHf(x49(((OtFo0}Di2a-xc$~8oAa?p_*lH)by?W5IL}0i^I$5@bNz!)rSF7o=d(kSemu9M&t-1sm=2ElK61y2OY`OKp-PA~g2C?IjB{HUdq?>}8X6WY?KNc|g<V<py^fT0$CxrbAzxrr>i1_AbzB$$Y17*#8)ntI9yE*NadlCaL+z#IBZ9IHWQEh9tJS2E=&k+_d)DRBuEw$|u0s)>0Z1;KQ0LjAXeE*6LgkR0l&A}*BtK#UK`qLwusj$>Ks-~wQEOk0JDo#hQO!}UBx3Fc%R{1`Y@9OZY{TxUN}`YzApwaf_BgJ03nDrhSs%{UI<0j%ioR6TNYOA8lM-f2ss|;Y)>4J4Dnf)+!qK+1%XL`}!P>~;a7wIC<~p@R9mb;|$+&ZJ{`v$GR{UY*IvmD*aJ9rq3DdqA`J2<>Wd4{JDF!eW7>5}7ampy=^K|*L9lD1Tf}l(Kls6a{k4$@<o9OND=d+|S{)0454{A<Gb!d2CHZ*kbppog#hRVk;Qc5RW|Nr=6(}o_9h$xfI9+(Uq6ov+l%!h^s<Iu3Nk%2+OW@F=_!O>bv&&)5Suw{JT2Ybei)1OaKiimh5#lWW)FoTQ@hz-UD!@}iIT?r-B0SbrGf?B4Q#}ApkBR50Hzfk_<m$RXi%(L6+&nTypQ^tq1yXBlwHoxz76OoY-5-iL#`;3N?8WtNKsK1~dq&7Ag8XYtn8X5H4CzKD)H|3izQaK@i|HGzlQu^I5&Pg4!c}<kDpF)SQ|4H`{#`vIPsF~qt_x&C&G#VNXGCnY#Hhdbt`y;zc=}f85en=<B8R0+kWDIt{=yG~P8aqOt&|<?fPANCSmOe*B9~Wr?Y&fXjm>$$~zR`h!gT@BN17p#l!D2(Bj<On`*+qx2WB2Umpz~}RrJRzVeCo6LQ5xMblv6@DsYChB<F~v2$51*68M+BAUUaoHxe90fU2{uw@9Y^x+T{71I9mzpPVNfYYGVfnDr!Dlba;4Bu7P^T)iZ_Z(2%JrhzyMkn2nB&2ZvhXdOas1dE6CF6k=-yh+1lE)v9c2q3T3EO4L$W)SNY<I8!xwUagkLi@WRJZDWoNhKCJGBZIoIVMF7C`mo8EsuHRPzQKyhG_{e51NR;Ta>(NN55j80N1`--7pe32-h=MDr<=X)9ebaBuu*DBcP+{X<ufT>bg`mjU02CFNU@_)sk9;2XeTQ2`v$`DXzixQhxu#?)B59#&8-XEO0?JO%)w6~Ye!luVb;`+v-T`11Szl+iV6-Eg#PswwiXMmkdDG(_=?>MqKK%Rb0QWKPRN0@i<2#p2XC!9WsYjuG`W$speC~9$D|5j*Yq5{FIVe`H9e7MMV^t-B=U4v<nds{WJk7SjjR)`6Hz5mdRm)MMko~p<l)~j(SD9^x$;VO!}wD4`OsZuzS#s+!V;&?3d?6#Tx0s%Ei-Pr%prV#lpUjv8@gjiCt63Uox>R2jLzR3WuHEQl`J@2(@8JUL}?q1EM5E<FOiFy|Agh&>k)JM^nY)1j;!4VW4t_HO4qxTu$B>SSfjQwy$eaUD=wQT)lkR8rAZwVB~nOK+Sot=Cw!0r_|QK_$5uc&Y6TUdn;l<bvEP9}?FYUMA3OGZ(th_xVO78oKm!+0FldSI@trrmjy$s%EVaS~1c2aAL?<Vp5@$*uzo*+YLdK?({3Lu1r3okm5GVn>zyT|8%P+*<V{z$}qUd0IWPia4B=7+xLc0jLdVb*_-IlkslFhO+7>o{IH#~$;E{#DeWPwH)?==t~qe}{i_R;FcMS9y93aO@i0BIc8C6r6&oE0r%@2Z$68Kt9co5jMyf>J@0T$Dnk8%1Loalo#MSeDVMIIIYL#uUxsaM$X!II#*!F{z+n69t)~Sr-zC0+f4B5yBV+3(C7i5yFCksh~7#FDR9zghE*r(8=^9SFk)<$;(9KRS_y{W!uVy>jACjsI=9qgop?L0uTVhPyien5(z{yiA0{qo9qK*V@wl>Pb8%1D2PKa2vJNTV~jyyKm<kr0t^5E<906Oiw<QkxVriOAAOGh`~XY+i0T0vd0C=75c>%rQT|8@MFD%4KBU#Wiqj+lLv6aFZn>T;;5-Z^(Kj{-<Em?}pI2ZjRyhu!3xaIn3JedXd&)}y9^$q9^_6F)OAL{>pjMHhnJ!xui=|sQSe8~RgRc7EW3IR>P<HCfTJmy%-MA@ALBc_&MJ_<2q*v&AQx-S|x7YPSF;dt-G>WMLB2|un<wLnqs*F8*v{ZcPwGNl~Z??}4e{sulIS~NKUp1Cdt$3{y>8kSgjkIyuPJ+Elw41o^M(sp6kLQ;WZCW-z@aTDYYdXG&=?=om{H+GxpDze2zk<!-7Jt3J_bc2-3;!6uGieJYJNqdf1A=w+P{5cNMx`o?dqdOEOR`jTe*G(rS$-cDm-WI7a@f<zYA~N2&2U(Rn2O;Bb^ocbhuC3HM)33Ukga&Mv5H|x={SOi{VN+<A2hAaVpwhnC+XNqG$cr})vqV;SuU>=1rbMhHm0b*a|GU!(+ML)FNrHS5O`5!KeR50kNdctSGQiYL$0~9j4@|UvDQapN)~pxQjKFJbfdJPHmxoML6rzta?Lx8L=+m>P06CWV|RUO=#e0vQ$lv=nuCYkw!)J$3$x2^VG32vQexc!+5qQo__gRA=&10mC8K>L7hF6OQ$m5IyeHKA;uY`cJ_XQSz)P^B;S|{0?%hxgB`5oX<L>I`7nH_30sl_y08hd+dk#y!=3J~YK*uzT_dXqWLixf#err#<Q_SXb<7)$c!uu2DDy9A{ccqE1_V3<ZDIg}fu*wVb%SLQecmpY;NE+_}WSldNLP_giTJTipPrpSHCqs{M4utU7>USMBZ*fxB6#K0sIn-~uC7NTn*d@)wvWI*9j^Us1S*^j{SY_X?b9#kAwc#;%P7$ZxSlGSKIc()p#xv+UQ52pR=!z7CQx$m)!g%N?6UO6nk?0<4z{Po2;bqO17<R#3dNcClD5OtS=p<%mFzwAR<n`OtT0wStyYm}3bDNl}gVn%Sy~d!d=zVJR&a%o8yFKPYoy)JqhvTI}*NyC+@)qs7rJpW0L|}w`t8HP%I5ccgaFvSNH85NZ;ZNrHmSxp7Fl!jxOCUaILQvYIPxKkR816Xmc;<jH-oW!&GNDnfP(B=Hg;msWnfkAjn9;ZQE?h*dlr`|FxY*4&ebgE0^c8So*u|Z|#OMcu8c7AxaoQv<g$Z*c&|Ypq%?;Y3ZD`s5bpa;|&0WwUlA0U(_0Qw-iYa#dsS1)w`CQBKcXGIB?OC;ul*1;UJP61=dR*u+OqQcxH^o7FA_jbMP;FbuTPZ^KkW?IXL%JjhktLzrW+>;tZVm}WCe3{$LQ-bQwGLWy5tu#b+7ciui<P-y+!otbw}wS~?-?zDx*9V5jv6Sb5wBeUZ*9<B&!kfAkCj9g5)I6foP^=2Jm54i)&i)=>Yz(1socDo*djjMi$*t+zfIhYM{{i%!Sap57MN?<Gh+Th`3cZkgUBhnAg#Et8^G)g*v3k;xCcfZOP9d0)ypTDB%v8%HJ(8H`O!(mYlN(xlt%Rw?2#t{R2*3fjiejs)-k6Mfo4M&g37`CZM9D|GZP*|E_D}$zLW{p5YWWii+3m|Zy0iWfk@})Q5vx!Q$3BDc!7ETuDMLd4cc>Id3ow5r)JHZ;dg)}t-A-gVvFTGbNyJLYW!kV5OE*mqSslGCYp;ImvS4Rj~XuKhdpzBi@jyq4IJ@LTRb?3Dy7F_%y=Ec?b*q}_$by8B-q414TTZM=%uc^MK3nxa=n=hgE+!)2G;;Y>bwea8TH(~HRkwqi_A)ZDzv#HX*o?3u<4c6n|I&M5&8uj(9hU4B66UU{vL~o0#C_FF`{+^Wm%Q6<7DZh=Jfgbob%kmqhW$QMbV;3Z$QOGHUuAPz@vw()&DX{s%Ww-kW8tz$lx^anzqd%FfJmo{pzM^zbuO;y}Mc?iQwWJpa#-{AtTZ=Hbaq@dOT=ue-<SY^_+8C3gJ^hKh!bv3K#<jXg>7-Tm`deZMSKGqw)uN;b;v<p{Z3<7(`8~A5cfB63g+y?9RiPlgafDN&FtBj8b>=g@h-Z6<NcnbSkA0_+V#QK;44PNSeNQGNpFB0n#Bo6f$CB;g(K+C}Te9TH)YSxqRhgBHJ7GlNP)3`=;RPb_i%5AT!joX!ju!Hb*%QkA`{y?o+rOC|XDX=ZITR_`HV^eF*O*UQAUgIBT0MtE8?O9U-$qJMy1N%t)bnS-*8%%nV>T-a8idNm435G`27e#H>9=SODV$LwH91z>SZP4vd@tXl4tvuV!7L&6oEc{`4~(dGl}`*M#`uE0l$_JQu-|52WA)-%lUf3C*a(nlusAihk*e>5uiWC$W0({-1-^7xSwLTSHu8DQpA|$gEC>ya4SdFBlwn!gW(@Pry{ca?(Ei+#UT464+a(@x98H-HV7wPOOIQM9S^*sM6y4e?l1OZAo#uW4<k4VNtaIkA|jzgr{ZAi_24G11LiXdlhD}t%`jJ(saCIi$TtPZxIiKXmscH#+b<e2|#RCdKMhr6hAM<s;m2Ni%s5KV8<9Y(6p9ae!#CB%EGsK&U6$zP|D(fz6Am=!J5xiM7H@l)!m>7BSM0r)}dmPd-)BijJ5U$267SqF564xjp0l>WDj0vM$+k#3bgs_0cFBt7NO+hZY4@%+}q&-L-j3FlRw3Wk!SbRNhg{;#bMPw^_?qGXqFa060YvVMId3e@=B1|3}bOS$8b4Ip3-myQYna9^*Mv{DNe2yLyl5gO$f~9Ubf!PIPS|2oSSuC&biM}@?B9mFn;tnF1Q24GyPJCK2CB^sP&HHzYTKoTEY(gBYpmtR#+bK;*BzY!WZ~Xs5T4^KoOnIfE#7pAkpK?Erjq>p>77*1}w7GZupf;ji@L|hT>&&!%zZ-+4dOulYBq4bgf>><;W#@scX~plqW&2*p?b5#7dg;<AON}rG}>SpvMx68`HCdHy32F?3z@FUA7>Yf;awJh!h|WOm1A8fFCCpPC-rgJeU)8*ESgRXjM1UYl7%kQGnE5q^F*uUNVD>KE7x2JcT4>Za!waIus(MwD9TN4ONNr3IjyiZ84p<T~(yr#Xl50jE)DiO%SWs0H9JB-#v~QwUx!CfB_b*>(Gxks=b}@tefg}fL_!}VdJD`$4}6z=zGU5MlJ~?SLteRig`!6iZ&yTLmiZ~eM%}IBQD!B$PdsRs@p*;N4AR^6d^(`^NA5oe3#hq#Xg=qqFQJ8`EA)Zn8--bMKx;)r61hYw_L@1ik=?y=};ySEn*m(G7*b!5sgcQrw{GYG)hAqDNT?~kMXGIdGs0?c(0<6B|;4Kt7ut8Z{yZ_<?DbF3u&tx-F$YR?n`Ik$|!a7=3b>|SHbBWQW=PJ)B(2g<}|3A-H3-<7&mMS;43uFnZL<-r((VC*;NC#4C-@AfL-)*r1hY*P%t__A_R`$A$l5Eds&|K#z>e<#F2I{C}*nO)Lx0y#^O%may?3Ku@$`hqK~y`R(vRGD~hG_K^BOV#P~64DqN*D+#_|*<ETxr00^0j_zOgj+Hi0|6@gJ-2XU3X7DOY5%3O#wMXcv)2ALYW4>l7^;Z(xL?lo7`0ycJ|rUnLUX+;&7Y}eF;m|6R%dxykB1~O@3{}bc?JTQ2%l$jajMmTD9wZ`dHu<4I`oZvLc2KEg&)koA}`3`89V9+km-tj}br~740X<%9Qp+L&T8+MT-Vsgg1DWea5_eVwsUE*<<T9Q`4^+o=?+Ps!YROYBWP@*qw=Q};A_8T|czXtV$W_ihNe>JX+-axX_-eZekgrGwOchDCkw~v0lrPw#m_z_V_jq!NB#OXVTM!%9_ED(QQ75amd3qtDF*2(_~BgO<2pFIK|(YsN^4q_OVND!lC$tmgWUW&b@l(mCC=H;#Eeh2q@_yzJLqNIRxo5wT`5TIbm3a%X}---?641*>!0>$QN$P6&&h5{DX?mCt?&+x*~cyoFf-!5?I3JP9aS7>eK9==fNTv`$~LbF0dAE_N}3W+neg0lp;0n7AP+at5|qjStuRzVMuep)j0x*?yqZgBJWTsf?rZYnS6wP1cQ*osOzGPvi3Rv3Qxzqs$5wEfuDM(vfHw~!Ayo1p|chyK)eIMLX#2_z7J4#rJXWrzbVjSbx%2o$cLSaZ?_84z-3ValuN8<bM$E{UIN{h)rDq8)>me-$QKe?7ZqQPV=I=O344c8(0tXSEoG>|mj;Y-R$SiompvgD2-WYam;>O-YEnrefsIzpSq9y$JjrVaIPM@xf`(B+7~fY}`zh1TG43r3s;P6eIzyk&lkx)+WY*4u_*Pvi0&9O9&hvbCBVz%|n`D(MOp}odoX520r3_@28s$BTk((4z~13_IF$QB?&@xoN5XL7*dJL+t*C>VRL3i`?32ij`UOrN)x_^*?*b~dLSzXVx}t>$b~gd5b<>{3)HF+dMipOhJ^7DXH|Tqdy#P-Mj2`YKbLqs3@NwjdltyonQvbG)K+mfOzSR+T1hV5vw&U+F;*z5{}3+={nQe{Hv2^FQ6>7S9KT$wMdX}^jJsiPFA*;nOS09avnm1WZ9O7No(q?IK+c0+V{}8RjTMWm*ful;I4D<grG|AXiGq$LV)YEkf9^YzL$m%xZXEvH7rbGBO3LtGV+}qhPywdn^!Pa`l$_~dD_H<61PDpgI|(s^Jst3I^h`hn3C<3~j!{Zvf8Q#mW530K#@G+ALW{(HB_wUbe%HDE?+fvM@Vh@pBw*G3RCo6?(I&rj^d~=aZ?m9ie?_VxXD(%=7*Eorb#BEMum16Hdwh-5Co*gy7%JjRlDf7_I4&|#NW<2?*qPreO#ed!$e8R!XbJtR10pi@27`H_Lm#BOQe4?7gC8y8Btw!9NbJNj8P+zEPpRQC3PC2C3+^n+z9<`vp1qGo%}5u-pp)EvD01c=*4daVb+in$kHt{uMHmJ>YqaYDg(|c2*L4{W;E{_>aB}X$J+@?rZH+X2xu>rwM77f^c<ickj56bn?oaZ`<Fg8Hm2osYp|SaiGv&fQcwbJwf2Iw~K1#u<Jg*9lKV}VXhLXhDAa+DMzp&9G;a%JcMtd2rz61z21{y-ob-R0D5II;5wF&p)5|I;wW;=)}AMag3(;JETuj46G#Qb~$AEu|MvW)0)t@A?sfp4clbvy_+tvau9m6sf);QsDkBNQY;Z0Rtm5@O>F;^JkVIdOUunha-?8upQYs%mE)S`d_oVrArlg3NpFo#XGkAfnM}=*G1Qs?#SOk(E$gzif6Gur-TWQ9Tr*P|sl+Wzvc3h?t-2(1jTT<`<JtM$z4EBDleQydnmr85qjNYs=+;oucWGioP42j|`ZR0D46RVWWEgDI(4KK?)=@NCKajDJf9Zek3H2K&|*;D3KoK3nbfMt2#h1K#vd_!m=0C))NhF;&1%rMX#?0o-7Cq7-5C`dN8l`^9{`Rh%(xhlA@bWes-F+K}{^sN5Cx+h=JJusNn?#@7+qg=)X!=6?6_#9x+DriQV&gd{H!&hNlYHKkDgV11xJ=U#6+4y=lvM0}(MW^plJNXY7IF!Td`e@Cr3XztA7o!co4?+c2kTxcQ5pqkjwRz#74f3Z&CAA^ZaUifH;!{|y||xN*?}(e>2<z3_l%5bf(#|M~n?u&4tPuU;QuAOdQ{M4(Hd2%5K$4b}1dcRz51dvV0LuKNc?f;8e0#jM4Tn>Ku3sk_C8NCsKVEk;O3)8As{N2VOwa{$x!FYO<|<An<?E|EoOk<+&>jMD8E(nG<34(Saxw=lH-f_DS9a+?3+X&UJhTv(XG2mAKF%i-EIQh$ttaW@UfrfCR1L~wFTm4n~HadLcQe-=M3cf^|&#xR{w<ndWZX2aPGn`CV%B@1qZWU=p=!h!%%MH_T%=xUMzkjN(=jrR_j0~Y@{nO6R$@2g854})#BXHT@HAIj>zqUpknWH{QaG&R1P60!Y~ObsCV_UnmW<m_iQZ<DtO9Q+q@X<xhdD)8|a;QdYPR)|H*zhL8c@29ya+f<<NQ;qjd_{z;x^k|zG9?eWCqoPZu9G=Y>0ZsZ9@6azUXZ7B<w(XX>i3%KEvD|EDwPMC>ei05i^2M`v1kH>veuBfa-irBIU;azXZxz7M^j%KbZU7+1?IB9^;hb-i4!*fnD~JrFc!Z?I(*~5DxzmpXDxX&Flcg!0JYe^$Mt>JV_=)`WTt>ILMaCQ9oY)D)Vz7_g22KKQL^LnMM|?ufs@c>0@B3_mkA$k`K|jRk*!J253ycU<AyPMtVf6b@|AnqoP`wc)Zwg>bfqBuy0N0TtQ36o&VsIrR<|PnrqVdDg!=N*v9DzO$q1^9T%A9%m2)aa)QvKw$9v&>GdqednVwJUv_9JD;0F03t5WN<roJ$#-j$L{k(@V3-_;&TEeD(hQl5h1e@U#F;WFA|sz<Mjl4uZ_Ujcj48J~gV<o+|w33%tofecM5gZ(d0)Fw`g_qzTP!pq}COQD@xL=q|#Oy~;v|qI6drX?bp;#85oLFh=MT&02s+kHU3Ha@;{1BrLQI;z!ili81-k5muWI6+-5u2_Brad3#P+X=BNOG{}`24B((-3^whdg(fxv3@s;}sU=hXZL;D4|H07`qS}#6f#6^}aGKom!FUmLnmdXA^qL+OoH<f%2BD|C%5r>VSy19HDN`USta6cg-TIeE1eQrxd;(w|0~24G?N$KO{7oHB@<%#B!qJH=8eBm>&=7hQ0m=ZD?SX6nC>CS8zn~yP(uuW=P6uy3*_=JT1&K4t<~q2Eqnz;g!AK%;jUKkct+f}QYiQ1hX$C2oM2gKxfo9Pm*y!Y6m4enG=bypdFZrEr(5OYx5FGLkBrD-w`m6g~qTHdGX33N34AmX-FGeh-=zjk%B4lJmup`$WhA3FqnFq^+68XcS`qD`RIGR=KH=!$=q<^wlNAs(41Wo<Ayanea8W06(BKWI>`7wjF729)b_Kb2+#lfGb9>t*2lh*7C&rNuV$QuyO9Ro0<*(-Cb>*13E(}GD*aMJcgaY-i>m=B#Hu#^~ERk+p~0BD%tyfwhY#yrSyG0^=)X501o>4ETh#-V4lES=$Jd5%DZ+#F$<$h!5ez=A(PvOtl2LCc$f)BT{C)Nq7eeNdP?q^H{K5R$6`QwU$^ZOwNj$)GGxsVte+MS&eTj2xfecs2`zBOg*U@|VNBwp#l(p-gZO)7NZ(Km9YDhAIFfBX>^4-81n_dJJj*>t+t)hsB=z`oB=9PDXEHXSgdCPX?ynf5oTS5`)&m2R8R$`QbCTO>tMna}Odh`&@N5nwt|e_>K1$ZAbRV!Eh2-F7MW4I>TTmqEm*=aS}9jq6_?lH9B+5(Iuu+bs$b&cfJ@tQtR(39wX(fi-d`kgFf|KLLiFI>+fFWME;5ave{MLy$VQ(6Ca}w;l4gVUa~tlm6LEBzPuz;(`$uVV|_B))K1-vBH@`f8byU5_t6GjS#yBYn$0VLB?S5SC6<}8zQ@_Tu%mYtPB}QN-Az3bV|n4Rn}DV}S6H#(gb^7vgB%_Cx3w%?x?u-1K4_|tf!g3tR^s5cx3o^hCOMPq$d!)wlDZQckvfv?PBR1oF$JyhUx^<KPCfHsAagWdZ~#C(_<XBb_fHcvBw7=FVZZthdlrj{1v4g(ZbM**vu0^I)6R<BfrwM9A9*Zz<vU^C@P{t}_phWtz`883M^*X8+_S=#9)kX|;`1nCN6V0x%aU|Dt1IrdULmMBRZLYoF9PEjnH4HSuT`$Tq~o;((eM%jfP)D?VSwcZAkG5$hwxqT0sx;c-dHQ|kRRmk<lsB-F(-(?XXa}Wy#-@Z>22UX!P^&yN77qJNYk_K61X1_Y8W+#1ga5;31qDu=q=T?dg&w`Hp}PMQS`0KO)#=W<Cp4ipk=H9+r@r*EXTMb6=7}U(C{&Nesn|apH=V`^(J~cPO<7M(m8)<(d|G1I~@GP1-_?I10)!ku#ScQgDmq-1dH@R$6Hu;QVd?`=gkfbzVAPz@j)Zpy;~w!co*c(?C59drhOi3qIvR2A!IxbSnV!qqyU|a&BBchfcU95LYR`+=KPQ0@*lvQoDI5I+X^!XFW0NU3ZD!}>m}t4Ck2J1R@`RhZaY9n>cX5HRg_mi1M*pAZ=s}LIykx0G$Jve_`Rz&>adfB`{v0G!DfvB-M(>JGAMXc{DQ+AF)$$N{CG9>;8^G15l?M;yEe)DJ14M;F@X{^B%|q<gRT%i7V=WjQ2x?kZv<=)WqPGXEJrxN5IOj0NO+I2)jAgmtCnC<{pFi}&$9?@{nFu-g3tEXowdc)Xbs4Pngo+=FyFqp7@~osQLDG<`V0+CcdtR9h4CSkk)u%xFCw$KQF6W)T-T*RNP4A5FZ}nII1l;+kPV3-h}i9V^@rFQlqO`7PNzAUzQgK6mY|}>c4yG=?{$!iXn{STbjh$ZS=yP<L^21>ScLh27TP*A<h4Iow}2d_7CcaObm<-QB%ktg%!J&d8;<@yc7FFj?LIBMdFz=F`KVHSsQpB^t*ZNv$!Ar0W@0mL#`NJsTp-bN70^l{R$01r(Ozo?C}x@^<=igUFwmGa$|GIj-j?aIn(fp;piDgcfrV=0qm%Sj7*~YvjST%YV*rXy#5u&rMoK6)XQn9J--hl~cqZ(!ZM0_A&jt2PHphP$kFN2Yc-k6>#YRdc+E`ZQ+E+CCx-vUarTFxqbE&=wZp|TD-MI~o$9es@P_unu54UlqQ27$HHkd&YmCqP2k~}H~G*YAdG>kWd`XRrLW`PV!h}5QQ?k^!bK4}is0`ZT^5@Psk=xK%jOO`PXzIm5%wS#xoM&g2(^~>BP4fjyz!qo*2^?EJe<t7085Xsj^p7gtGl8k!S#i2}0o<hA}J>Q3580J%lGNgZ65X0J3GM8&drg0P@1+&&m=Bpn7E;KHzqG)}vY)Zx$m{+wOEwnyT42J%tWv-h4$F+sF^G4NnCMuT_gK9l}lsi?~;Iu!-ylG|EmmBNnp<loQCM5+tj@-V}<ci4XSWP0Q2i;fz>S89>6v#X+1|WBXYZB}C0^RA1*weyk4L>>^ZRx~NZ3IT)M`&R0=45e|Rl4u1<SPbZNF1WDvv&m*M`DaJ!$7v`ON<hz8pO$E$yEV*Ogo^9M50d^sLuyfWUTHw5Kvj#^zaCRfh!V5{7kR!E>klj8FSi{E-J3J9tN|mI*NtH1vl!Fh0-ZLC}#(h1aYvA@M!B;Zd}E33%4Cw!gXeaM98$HYJKcCwWWSh?+DZD+0zB=rD0~sSF|jg=(_+3bvoC$c={1q!WE~p9ys3T;~*ST%G;JmzpBA|%I!8}Wi+#y+La+5bD>-%#s=@O1?*Hv2moeoW49lmY9=$RN9ohMCfTF$3BbpqHKVyFnfq#TLSoIN(C>>x;A~fXD%|l{rUs_|d1p-spyr=F5LqSi_wNC6R}|=IZb7STQ)q#CDEm8oaZ`U0W1=9fmQG}{&E_+ILecVr|B2f69UH0YkFQR$dNOi>Kvi*)Z!FjM<+J8TjGQC}Ol8w(@`o)1z_dV|Kny`C{@FTjcXM=+UV*mL?y5~8<nr*VohSXG;b?!uvB9Y@YLf*4acz>2H0{|r%_k?>075C8hemIS5NI5#kFGqud{EAd(lu#a!S^g%$2EDHf%3$rsM)d4ZfWGFimN2eBk~QoXL+sy%d@C3*2g}XS}D0<t9ot$f(~Y5+&z`teq_`}iL=HE0@}@ngw8T#dFpojMrvkx>5D4Xz%UpmI?AQ?)O%`?iT$b%aTpoWM!`A`hi^7`AhMM64FX*pQx{<XIlb=lN;v7N{HTU4P@12)@JSoG;5G$}9@X+=#Bf`QFmNx?`d26TJH&^axQ?z(F+OxriF<xZfdj6MeGvHQwmTbZrrXwzWe{+SQ%1f)ZxhieL0QAp`8uUX$@d(!f?5Z#eF9v<V#OZ%_#lqXwcHeI^uTTc_*R~>_g7Cwzn@9!c&=1%I#2V5a(bXYIq#drYQ14JGNk^wafryk%S>svbmB9(>75nox}7;pDpr*Fwnwp0O|bZdmwBcd2<(MTQ^Ifj%FPZOTW<KM(~4tXFp))t7lS(PySS39pbZFNgYQYfr$SgY?_JUz)<&JmWT{=9Hh!F&_%1KIe&s*acrzw)=A&_=RU7PI;Z`x>DlHmk;i~8Yzs1L-J%}pH8K@x{x@;`L$KIONepEar9PMLnSkM4o4Sm;ZCEqd^6lj4n5cDCW<7j!r82TF!G!OWcRq=8K2m~Slf+j9bUXf`5-@&;4fh2{#;(I6{D4if3JVhzkM^NSeeO}XN3I*WA*el9V@|-3of*{g%A4Esqo3=)~O*^9`-;k}>La4Q}ZH?S{->nvuV3a|FEqtH0@wdjSZMix~#R6EK*d&>;?g@|0w-2=QW|gXahV4clw=H$ZV3kDyDjCOq+i1`B?;J+^&&unHxB_4JQ6U%wXvBI?5BZ0EmZKwSQLk32%BI7|f#@?v2Q*<*e<GtiwS(&jbrVlYq1sKqk5Yur?bq>toSRo7ArdW~>)k>ao|#eCe{tyf96HW&7}M9nRgSLP3~i3+!;mq!@H5MHC1YtU)}xd*I%cIlcw@q*m@I1<KOoItlSY|Ym~n5!$%{_Xbs0^KVNCRxaRX#RVYrcyr)dQ1f1c_kHH=L{jj1nte3thrvp8tvXw8Zi?%_1CVY&v{^7Cww#g}n?O7!I66*zLGwJ%@nE)Isfdy}bXVwhCkiIa2A;!=FWI53LE(MB>_6GXj)fzY+;k^fta#rl)DWG$48xaxJ)CYE(ce^^#a4Ex$meh0ZoRuTF+=`WDZ3~^HwduivSJoPc@F){jc0$cy0N5hpIm<It7IpUc+yD0ts_p70|+ZKGhe@Fx2cbftNzzHs#30ojuQ7Tk@u?HokgowEOQkoJ01k5FaQDeHwt;e%e52k{xhs@u93cjt?NWYhF-0ouwKZ$k@A$pIJwM{Uml&frS#3;bF7*vv?p^4=x^zIAdLWO96zwp^jY-PuvaiGp)-D<fkcN*K%@x@2gP%l_dc^=9|>=_CaQ@4Uf(!rm?cs#cYjE=Ym8r|)+HBkTFXi7jnc!Qt~8WBW?6@sz{J^F8IgC|CD%?7`d(lj!;GqfjRAChumAjFm|Mf4W3(<@~4u-!yj52GB<=?gFSj7?p;NSs-t>$fva^v~!(F@R-<@imqrcmhK7^l>4+9_4&O^Fk>Vl8dBPf8;K_kC+d;Lop*?geGP)61xd6+Xck%dakM<Z>MJ3Yt?#U_=y(osfA29kvdCT3^3*gZUR%#0f7aS(x|>Z8Mg>=K*Y9omYglkRC{8t9HUb9_R>Ls{AhcUe$KtlNt@`$o>cxi(ZmCh{c#c4MisfcHWvf3W%Y1vE&@r&?5@$<j?S7&G*?EVh$y1TBHYE}fReuPoRZ_;jbV?0dO|XTEYC7gE{d`WQ;H(Ju<c4`9jwzk@J+a#qIhbqCw^@quP#Z8ZI2o%RV`|RSEBS0CLF~~#cry6$HHwyJaLH(w}}w8gUB_KuzyO^nV3<T=F5+Bow!T~E8^u#y%NX|<gzy&JxeAL+A*K(O5_!<6bIrZE9T70<)~G_KrA?F%?{|(tQMI(Y}gPJ3^>z=|7aJ~mD_b5#BBa+&a}F_m&!<XBLJAfHaOTUrA$ilm_0uhIC}N_-O(4)H8`hdqMVFHkC{&BeY`C4%3U%1C~f~Kz9T~Yv*=!ZWVX2o=<$o_k43_^?!?QfjK{^>mVGMb&Ms2D3$-}Yt|*YI8MKl}mLnEt^%5`B90g?#;ZK?yH^vD$jQW%}bUF-J?JE$twT<f`x_FsczEG+G&b>B;_J6q(MJ*zSb0fmuC(X7~%G|in$3%$LciR)xY!oMAHz-&&)OaqsG6n)C<r|YfQs8J>SM*sD2@YFR;8!$>mOS>J^+2XbvsEBzDr5#lT1vySM3nI7N&Ek1l3x4A*fGmFWxh;V5H#<O@e(*FGZiLV-Q;_XEP!us>2xucg*@;&DlJ9Yz{}?R-HAoIIIhZqN}AY=ZlWPG*{@5qd2?W}Xy6xI_<O4E9t4blwxVAAOWl|iu#%NNmfGg`O8_9^>!nz(>~Y#t?Y3&K$w$c}lK|qAF-ccZH<%Uy_r+paWX2u3v3Z~42TCnWQV&A`Z`g*CRcw?PsN+cKHVnktXzet$m6a}b(LZU8hK6MwIl_UCASGOn90D@ibHawFSU+(l06DulyDQ?85aPj3i$6kyMwYr+1%Y{WI$aM<YpDkkuE0BUe_eFn%=q6RW*t1<M=y#H*=+q3C0A`t6`rS?dt^k+(ad3;#DhML42Z!%^HOve0AF8Ha?<*I-Zr^(PlS&!LO5ZE5ytiY^UMK3Yt`1M^{CUwDu5I#ugA8PgXJtLSsJ&nJVyxEq}%;eE^?0Lv6?QjT~QHwrSdA{b<f5n*i5lL?<oMExI_i0s%yb#oW0(WY`bl@vs0V`oSUjl$h?&~Rfi;(e8vnVrVmCV*)l+Q1K5Jn5cfA2BoNVI?~as0B2nb{7ww^xBF;n>%B!kQKY&@5S3)ijnt_H-i^*X(MOTg?z@0qq5xS6xhSO8{0u<@07FkAFt>t6s>;M+#aE{d&!yfE=>A*!&Mx;R`7T`l}UZANL)feS3y!hz}5#6Hy3!CNqd_}t#?G9K+evdt?w;T~fpHf^f4&nG^7OvGixYA_6R&XuT*x12RQHP{c=7U8xm=P)*S~fq|`fTwj+^Eo+aAD_4bP*fzL9EBQ<_$%?ZP4YnG8}|&+?cz8^?F^K!B`l_t6th62+Cb2cnQ|+kgZ(!T0Lzd0yv!IUXg2uj#~=C6Ij2AZsUk(nWFdBD}KE4v!3j9@dyLmD`45;8W54I)kq%b13lw-e_hK)_J(`m!bc?ZEL3*m290hF{85Zx8M$++T-f>qwJW<GC78cOn*3mTAr1IRJB>vLU5$4o7e3Z&ei5Vt4m;_s<J&>t3nz8rN+<BS&ic@}Utyh#a`w98K6_>MjkpL=*(xN{=|$S1%>S(Wv{PczA0By6kcx6z%LI{qxFT|BoW1=n|6tbCQSRh83~DlISIQ22XMvSz1^;P5XYxq29m{AmWec&Jgssvu&KJzM!DkC{Fd<ke-v1~24_T9f_El=sbYV~Qwz>4b0e*QT?65q@bZaG5#VZS}HrL}XgB_VW<H|M)iefGfkxv6KalJqRKpklpRb__$;yl!`Z?(0p0k-^-RZc+lFgk@rASI;T*0-=eR{6JkyRNd;R#$?GdbmBTx8$l&`dM9XC<A*h`hv8T<^gP%z5JT4z_re!=F!@XQ<-xC#cZaf<AfjxI+(iQ1#h#&S&Ua>F=`U5UO@T*vA~P8Wj2_mc?*sxs`=lA;JAg3_ltQen8nFe4uU9s^t)w8^@!lLih|~wBXwwKiP&*}WYRRC<@xOW)H8T=ml9`;VW7zn%@0*FA^qyJgN9vH;IdTHbA>3r==o+;1XFdFax)1tpa^nOQUG0@*P4P0C6-69efAA13H9XwYwBR!DZIPPg`)~7aBwcBsV#_}An~!!-b=h7dLVw$DlCv9HEHjyhgaN`@Hq8F$g7KGAEe+~e|GhFqj(r%-+(FTE0(E<P2D!iz5azbQdznu%X-&6tMG}|ocQdfba{@zO$#r?B9gHB%U@C^s8}q$Al1hGylv-s^GKr`NwGYKTe2BK=b&^TPBK`RV#flN_+((jeG7L3h~L)lj!1ULv<xThcw{=fM8xti4ng)1h>!eW55L=n;wZVlGb;JaQ)5qj&`>A<1i~6H0FBd@0F|!|TN;40hAa(G;s7?U$1DZZ_?)2Mz`48pdxFgpF(NOKl>WEXtf#3_k7=Li_!47G9dKBe>NKFpQq)DRs<wM4>Fa&?$jSrfnL~`-)H8UgWwz9W(Xaf<_@g3Fz77^7?>s;QJWycNAhDJs!h<<Ll#Wv=#Sjzf!WnL*>Qg^YV1_mEe9<Lx%@aqikfO(`&zBoZWmxlc-wNJ3SdVZ+QAA9Bq%6ARJi00kREGYn*(0KsYw>C?q!#x|-~eXK7>!W}EpY!e&`iQUD+*SRrwbbVz3P&htG?XFrYl)2t*PNCuSMYxn36HFBR0bhItbdHpY<M#3M7!yK{#qhC<S<HoX?GMrwSZ2*YzsN)z=Srcp5!)!^+O)2IaaiEu1<51X>5($@DuZDgDYIvcST#uzww(RzG&`V$-qR9UpjRfobo)zLF&@?atP`#)6Dl0^U=@HWbu{iF2t1H1K6~a=~*d;p|$sqvjoaV9s$71{UB3EVGr%BTDol0sIO|kho&J;Jz^gWU8N+uJbExU%!rh<$drEJ>V0dxI?g=eK?k}&b&CiDJfin_S4V%W%<R`E()VVg8wHo3Mg?SPb!jdbez_c3U~B_vKO$^2a4DlVe<JLdSGK`Z=QJu&rpvx_n7@4tan1~WWF@@k|b%){b|O_crv}f3gZA3vk1+$<!YZ%(hk4Ibjw(Bx)N{T5FFtAm;u7`&@dA-nuX#~hYpU}bz-n~2BL%BZxaC0r%09D<Mun;?YBL;BXAP769pl7co)2OlX|RstAQOaJaIRlDfNry>NqIb5D98jIC&?wcLbapH4D1E+1*87Srj@SmF25)cTvscK)amn6WV%^i3t!s;f%cCBz(mqv+5Dz#6ZjAOy&%7*7KKo=S+VNzjIWMp!w&k^Aohc-4HyVMmR;TpYt92km{K8dxl)B?6&?-M75TkN{mri7@7NAGe>zkIca1;n7$RIh;SHYIz2DMHcC)I0x#I(n13~0!rR9R1aT#ahKbX7hlJSVMb*Q(V$0?7YvME7+&d|i0^kKg(!chm(3)ZR>8TUrISr`!=#k9v)xE%f^fIm<grlFu@Bk)meXiA7{RQdaI5>W;{HiNm!IECsQW}sDB_3-)U#-fdf0gu>JF+FsI9^obx2pE?eS~ZbU+`P^EAW8-oLchjYiu2u3Wtt>kd$yTW|61x5@mPQlv(LwZi(~ukQHQ&9KKk}<=e*!9pUFiMcy4qgxn!Xmy;!PQUAhQSel!PG_aAtQ6T&BRM|tQW_ST0Q19patg`im-60pIe2%lqC$;GsE-#0SW41S{rAn}+jE4<W&@e*SMrQ7fi68WukS18^$<NB&w4M{4eDw8V0cA<L@@v}tmhvgcpurN!z*=yZWAOuHT$~%tKO|V45w85I@C5%c;u&)$6yUZXQUdSz_cx(89(qCK7@(Ys-_(mQPiztFJd4|#e9%2@FC|UB3lHAN;uo|)BP|Tmb8_dQXs;QM=Q+`D^W5AK!AKQl;D1hB+#UfQnhOH_{~s6v>{u+rGH%V{8MhI7z{l@q;pPlMb6;a0Y28O~(S1M0D57$#0WV^mRC^<quQM&)3q!lC^s0sCDMyA%s`k1UZp&>why^!&r5a40-Q1{pN(9ct){xx455AlagUmuoRjeKxnO!vtkIRu}B=r2DWY#x$@<zEdv4fBGR+nbS&ObK>ET%xwlK__r>>vAgZBdyAD>A}_@!!TT-m5UkUj4724B~k`;P|iBl5=vu79cD-2oJjIWE%XjBWu3}{f-4W67!ddJkeL>M<|{4nwIoNnS9G(>h-i*nVG5`M+R?YoRtQEd8*MPYIiFjfG+1soO537mdXs|Z;{}O4|vu3fT#CwY;F%oH=cSE`_O^r?DI;-ntBXDGnxP$t3|Sf-|lll5`dnyYI&_kQiK!xLnY(8PL%q6Nc^&aYe|6BgX%qC_~+q4=$Lm0)QY@P7cT?dAw1p9ehmMh5XHqZe%tAQ4tfJ@QcxLs(3{0xK%xgu*GFJ%2G_qEfJ5qT6Y}>yEjgI0a1Xk~-6d$BihQIsWDj{Nh$dH)@u6{237E)e2BJM9yZ{pmY6m*{K*iyCS*mwqg6Yj^uO%O$5lx<OY;(1_G40weFek{KY*IA>qQ4>t!IKG56>z3R;PcLn7ZqU5U&y!efFS>61%jMIYan#hELg8K&y1?PSc<NsDCAoEHbjXHUdhum1TxoCeu6hcGLsn_Lgi6tcsV5qvR0&r14-v58LEt4c-eO_ul+E@L?=v7IPzAMUqZ|fd<jnV3~`WKnY8*up9DeB(Q2q+v9!-ooD(4!_!+8C&43j;6nICFGUtc}`7p^~zUp3u<MEl&fRW8Psoc)0P|iWLqkaVQF1H;RDIX2g*FA!kwTk72BC>OgW?quX4wMS!?Qs^s*>cVQ#I4dXftFTsgEj9u<qF-sC6r?L<_l>V8YFmG7>;5t19=k@BN1dgh}zm%s<-I>@2lAtHaL*lVjvk!m}UIEbS;Y&tcWYFrj|KeLmdkGLbT-OFJCFQWR{}D3*|P+QIuysAKkSNo5O`_Dp))Mt>H8wMPv(&3J{nmT$t5@6t^tBqJ93!U`AQ^vJ!Hmb2`^N)UXjSkGKv7j`=ScN?Mb5WJ<lnsETnfjjl7CPwZ|4T=KH#2vJUpFPN?@5r;>NIFylX*`R9kB`{HZ2C-nJktzH_vSs7)ZOgaWTep;=$KBpyPo`*Nd&EG>ljZh6yr>JEZG1$#)69^{W)26Z1bVK7c2Ek@(wLSJiBR~W#`!VM$3#<CW<o>76g4X&&1i6#4|yiw(I`Xtm>e8rpYhDweP5pAV>rJlG)5TA*p23AP3~(Zf@*X{yI}z65e#-}iZ__KnfA_MoJYoArh@M2+2W<9e9f|Pswrt_K7B2Dmhb5j)d#ObUa@8F-I`7gx#o-7g&zk!%c->+Zb*^^R9R+SG|?ZJ$=1ZNAak`<t4BP8Eg0{bB9_fO$b6EIrFEJHpo{dYP4gol6ZV<_g&F=Ue|R{nQpu8*j#tUz^<bC>ta4|)s)u=`+=|1iaL&Uzpd4E)9aFGEW|QFPQJ<J#v(Z)&w4Ae-st|^TGUWOXVUDy{&g55t5Vd8_Mq$+(qYRfJz<f_cH6-L>%;&D+r^a6}E1S}koO8sbTX{Z-U{$dtG`K6*06{blKP61|uk$SJY|X4AD|i|XM_&N!bDSxT**BW~(!O`0e$T3Y#*y`FXaeXYxNT*>`_NUcm#NvmCah7rL=Z@9F7~I-l1IXB;DS^CbZ=^Aom6<zH-qYgr5?I$xWH&rEzLtFv>JZ%wIIjJ-SqHDZ<U}JSvz@AC{Drod$F#^J$}rk!qqu)r0H1L<EKw^*!ANu<@g{`RR#x$M0q!oEAmgDR?f+ll#oacsWzXb^u{iqCyCD-q4i28{$*qfvBfB2Cgo_Zd7;b85q9_E?A^>xKWFt`e21?rSrQfYL~fAtX|NWJ(?doC>aVYbO(ROq=4}!rBB!1@&%r2GSD=7AGfjYHB6;0}TaBDk!&)v2uEGE`EA1z_T_m>;pAf>Qi_^}TB7FK8OS^g3Q^F*V+;EyPhmVN<LKMFL2<30Aj5!IuOVI>CGz=)}bu^3!9eBO<y7A~An;3{~2Zu8~n?UVoTc%u%&godE<a0lQ$|cOQVfB&tLDnC_-jg*FXs;CHp|_CFdbD5i?*@7#aQL?7oCo8p9~xOmyUV<V*1lY&u&U;vt#=a}Df27SZF7?>_g4`#bD+4YDw+mUokNnQc0=8WS@MQPKZV_s;}ENy-tQ;P?mN20<J^^+?p;`*cvx3NhBW#M(ZjMsPexVRE)twpflMasn~e(C{z9NEhQR^egE%@MvIzgw7b4_6n0c`S;z(HNUle|WnZCv`LDo^*8mR;7qol6?<0A8O7y2M5<iWiWa*`%<rP7;($GIo?pF1{T+fZc{Ks((%W<<|vOj|H+l@JjDh(`blyEjy&;@GlQ;^Rj6F6L9VLYM3z;~>c#9Fk*B-P1=NYSMa`(Y`y$+2vPe=;;DnwI?AZQ(dBD>P!jykS!6vcEKP<DL=?8=6{^6EeyD{Ui?G{A63LioX9s!0ds613oyHIdp*>?$Wf@I6%F!N-h#LTkmKGwb|pL$oGaSkO+Zv?)g<y2*)=f*CVZnktTPgnhf7bw0zYDrGVt)OQ$I&^DkfgKjOeEk#nrGv#C&ohABR3qv~eWiUYx@(i33%NXtF9a4)gwO1J`ZEX?c&~8^9TiTm;3gvD+G(G2nHYUo5z2WeLqvBDTMSyLq7R!U3>}Epr_mUP`T{Mo?(ilPhq@Y%3I_K$I$JhQUetb*Yse?P}w)KhqjKiZ&t;n%-J9>R#_Hr1FNyc~41_hTpJRP5p$!i<o0bDHZGr{nw3&uRh(^=w~xu8K69P5(AK(bxnCEVEE}8HVFEA%4vXlYcCA%<A}M2ZUaA&3tF@pgx~!VAouT<gcT^eF2u>tVXZ|_1MeJ>R7km{?hgEuAo8R0kCwe!jG|*nlqZBAsd=FHCmOYr4{9R9PTgi^15Bw(B=W>cXDe;8a~uI)m1ZR;#<>Ju*~E0l|14nZPzxaI3`H=U<$40N#tr~5-MBu#D+i4g?cBgO2AE$DiTB}yC4Kwq>(9V-DF#*#Up^?=3>nv5xuNQIHr+I%g`*$LOm%*AU{SF4`%p{JcPH31h8@8#I5SzUA~|GAYI3Xa@47x!O4<iNXA}#hHCV;N&{pGC)gO*ReBj+nuOl6^@BDQb@c`v~s4Z6xzzA12*f4qLQO3wf`ay{Nd!W(uqB@hdgrkLiCg-4IbC--soRHcAhF4r6I1mAh8Qy`KR{4lT_a*O9K81a;GO_5l<Zy}>tTxN;C{>Mu<M~X~9kq}G-8YDwV2Co<NW<c4cuum$_-_5Qw?u49>3A#IHfN3EJL~|~N&%tJ^t<@AOl9S(5R{L`1|Q9^)I^8<bsDTf_R*pspfM+?0*cC>*Rke$A9BR^XPGOLry1QPt+ES0EMU+aEW%M^wm(R^TfV~Np~yfb5F_Uw-}<OQ`^M_#E{hhNjM1P6??UA*Mo3mt8M|J*8o@1p7qwf!1f%3>u@m3I7$}@jc$DEwkR~PfHvzW4cgj;M&(eZ$6htcu@mcT#Pk>=&?ludO%az`e$Pq<WRzNofjLU`SF7E0e4BGgAaMA43zGt4VirORzMC0GBDxn(@7ApC3!QyTQNb%Vs;e{y}xFt6Ph+@2U9C!fNjAB+!o;a!;<ez_h;#I1a%1jkP=8+SFbS5<<ol-KFO&-D!^-8pQQzX-bE0dzwfYjGg==~iT+4t9rIf_v|E+8#><O|Xb+I_|{<sp~JU7x_2Qz5X?Jtpj$K!n;1<&(AeKUUgb#X4QF&{}KS?Oa_|K^HHJFH2Tf-}Fa#@D<aMhPyRh0f(xcBnRyo9^5M+iO4aj=~VBcI>=6(^}Z(f5Y$@w0s3K33_C~E_@@L^R?Pu@hHy<b;q{bm@r8Mno#6Jj3?2%{-?i?EYBZ5D;~`@;mMrh-4#CY^&Z2#e=PZuW;mjb2lisFukFzpOM?3o&{n5Lcrxb=YA@qZGK-v+L^F}2z)UOfFzciv?S7pH$f6)*fFSPEU##^PGT^KPt(vdpRtSQz@@Sw~Qi`er$D*=KYrtU&W1P-Eqq*#WNECIjYpm~$o2!sY%R00go%puB$2<MhLQH>n+k|!f@<BlIo#~dfijKiLlZ_fSx6G?V#xi|O5aXg^A-|fDP@Yw#^zs^VVw*n!FEH^)&2oVtkH&2l6=jKts-BGh+veT&rBM(DCbyI{IUv_{{z#>#qAU}=`q7Dbk5n{0qL8%t}AUsLc7o|gid++eVAh{gz_J8IvLa48SfQfFmUHUIHNOZ%(lmZ@C1&%$q;`*+`14be_OoW}r_DP$J#)LeV8%s(n`$QpT5)cTxm|{DXmAV~aA$<Q=--&o1qa|x)jjM-T+;M82MDd=MXG*#3S>7A{q{?vX%NECCxBTWigbL-4wx=0_r<t6%VA4~u+yq!{Ig`V{G0)A_T?4l(7-F<7i<bRKWvp^$OAsq~tx#lTj4Vf-Dm2QTuNngh-AZk+2^_=QB8(GZ!aGKL%4%KXtizKqZV@d}&7Zk;ZkrsC&fYb0w3F6coXKfMUn870LzsI&Bnc?k#g?x@<kZ1f>-pQSJ@5PE*O4%~t(#q<Kh3Zo+P!H<^o2lvw6Wd|rBBnL;T3Pq>eu_5M*E-r9<Ex85bJxK(!JlzoU-S)0~3CI)M^VbCcL``_`zwaor@ZLuzs&{yYtQlfic(GtQzq&Y~!%W5(gY=ClsprQuh*n1DOk^x&qLwxp~=RQc?M?6N}QHdi^}cHU>A+iRF3U9})7qv}5fAWKPLk(|9APOS&?^DKIv+N_=90b{2=cP!@KY=c%f7zmA!y|E6vH?I|<_k6O9H?Y{s-keh1SI>@hjtm#Z~za8U{vDl_eq2;2XPS}C_R2fPwpQsc}7s+Sr3cB{0+rh(6@VeDP>Yd5?;~@I;4<PB$ZX`Fq_8}%&$MP8oA(i<|2%tXgnp;u;-J6gmopgk&ZcgY8nS%?7L5e^d1`1e0&bS9TT>pOO`5z??Io>`MS||Z=$H@r0R0K$>4hF6v`vWMn>X)Y&Y>B}LgC2|)k2|z@R4VO4zK@t!s~M||kE`a-Q_vMLTqnL|3W2k=2vc!9{<ON|Q8{)#ogHsfM%D-;PY+)QvH$qYc8b!W@ClKIYS6*3zc4iTE`MAs=h1X2P^3?A7JmB4BqW~qMLu3BW#(DHJ>+W90og-4IVSXPUI6;{?PMqpW@@QkEjCC1oD>9wSCOl@ghon6Zj}eMIyINX?iT$iyRuIIG?N9k;Z>uwRkBg-ElY&;wj{~|rSvQ!NS2#wHX-~4<;hLo0a36!qMc9x8@d12TaIj+Hg87&Urg$TYsaUNp$WXRHsueh?x(})+^`h<!0rjx9s{1LlukpPYDOYoqy-}){6VS48PVuIpIkWJqpF6ohR-BQdsYHyn<<~nU`4AUwlAevX#Dc<cG&y;WfeGY{Ko;>PPtZXAg&1D;v%HHfDv-?QTKgxx0QbI5|^0TRv!!bnAmAy;vvDz|KDhP(`MO_)oez0K(kU}T@5klOsOd~PQ$#r_?!A3Ite7E4(&+{FSV2q51TRI&!(Vzi?1#1DPRqXCsV0D<Az!05T|aVjPpM5QrtesTh2f5Ww1``qzS@Vsj8L)Lo47r&a&`DCl+hB;Zs24Hopo6<T&<yOVDAXZ^(F@`I}2lKgdbg#S7u(H<%SpLaCsvwCyH{{d*Der0<_I2%i&=u4kcMmOk@;IZo7=$-7~6<UWW^A9WV13jn6v2FI_XaEXYw>Wz5Kk52m32ju>00b}M{4<nrc=iKq>T+QDvF243ApZN6O8z(@H^LB80m&ZpBKjSXvI<ZOj-*!T4+XQ*H<&|DrOoZyx20W|(&x;Jk^S8GBwtOSGvx?jz=%d#lBs<*;N!t$plv$YNYmbzLKvEFu#AjX%YD@wj*xNEx@T01Mx2!-)xD7k4_Vr~cZ#VsRR6znjW*bp%{b+xTvL<!S`!p^TZFJ+&&dgvNJcTI%0rqO4G+&}=u|~=Rj>dNcg7HKjpn(`AP+&%nDMa+<H*~<p8i42)#>QL{)C_2Fyc_q4mOve^*-G4wC5xRn5LK0<zRnTOftZjPDd1AK$*_#Y*E6~m+V&|CD*h=k*LL(pe6c*@?4mTE`e9`asrzbE-&9+i46*T0J>5uI@pv(50?-&Aw`zc$Dl=YfVe4as10gyB>Ou%jx_HQ-k45d;CAKONbVZ=L9wSqBLXHJaKQfT=yqfNck@^|L+Ngw7qqt{?dv$$94s8^FZda;!(`4}EfpfEepkKYrH*WJ2i-g8F&2x^Bss#u4P_A<wXpYzRQPmznHi=xI+fUAEtSwwg>FWZ$2hyC&p>j!&X4gl8LmbNO;|v9N7MWIwz{0(CrLoK!suIKl!`A(}O1AJ+ow3;yO8-ZGj$!*dgtq*A+T_MGe#%`?irq`G-`F8^)5I_j4-6v^Q2=S^oApqGsb2bQ4tNRL+CN;|L<bG7f*>hp7@6hCO^uE?%ydQjp0BWzvN=w5vOr_!H??ET;2;%pky0W{xUU1fq?r6V{!`&%m#_^};4X}|UfoR&k$`Yu>)9>xC`{5sE|DgxlUR$-OSj%0PLrG2M$3EsK_1dmI0C34rrN_V8!v$Uc}E}0!s&N7U!JE~k@%@9`K|1y^W9Mp#KF1TFd>&T<tB4qFu9TEHdH2MCpkNvou8(S<Ky!)s;1AqHoi0RgQh}a$RkZiJx6hHm4$UY?;IX(oKeQA1Oe_+CEjqimZhk%$7-}(_g1pME@(~@89bi!u1P3?m4C0j&t3$nJN_jQsed{FcS)>3UjBl~S0Z9eNmcQ8K%V=TG8Kk>9_MDGgj6I+r2|t~7`D5s@BfxV6&%<5Uj98I7<ejgb)GwrG)BStJu?<oPW_T;uJ(9<6}`3X7|5r`;XwFX-0{kY{LsqNYG~l~`%u^9=Jd^UK;~#dTWW0jliP<h+-Y+7w80FkRyfIZUn`lw1B|gM-Q&q)RT}$O*w4)EKoeSUO%T+N<|te^zy%Wo`QBvHwpukJ2d^_pZ@BgTW72crY`=ZI+nG_FV$5||z_)}E9TZem-YvB-vtB;~Yt1mJQfP0zQf7utZb$n-+Z{(iZ7OMOqf?x0P2{P7rkmZo7I#IFx$n@7NBMKGn^_=iU>qKnpgd(FR=Y^WAVkXn7-0Vq<hBZn@gkV%x8d+y6wqgPb18V7Mr?GUvj^8`EymeWtlx*`CAf{|P%p504ZG0X^a;f_3F^e9Acr|wEa{aGxa`xNjVj`{nYv8$FS^nAH8W~GDkY_j_GdNj^)28aG=zIbBk_iT`OY!=<h8_ipg;~3P4tp*>%B`NJTr<aA|J`5LN&6qo!LZ14#Mw!IXK#}daEZ6Oed$ULH`z=OY3b~dz|P=?(UT?RIYUd0#8wz#Si9Kk`>too?A^n$b|B*HsVmQu8IF3x>59x_NbI5uwkAY_i!%br36uE0TeP8+g2M!RH!J{!-EnczHr88e}0GEz{Pe`1^+;XzK&5`#?;D*4H_wJ{f6GGC+?1dLPg702)7#05F8i|EyqD%ZBWz^;4f|~Id?l9u`z*it6s&eJ8l2Vtrz=;T(OkCLGCTv;yuYbqKnKQpKlKTNB6b_k}JZ-r1bDy<6uS=YB3Zx{!Xm-_MenddnyTIuWr%5H4FG3Ihu^B_(e>FzUZ5=gMuL-86IKJ0}9kB8=t<2+ai|%4$>cB5Jy3pck*S{C~wtTcg2xVhS#z0cCVU{VgWHHz;7}|hXD0w`;s84NiBz1$up}M3UT?Qu6MisxGOsSIV}|o(3R+D5Nw6MyYc{?J%6U==u8nx`s!z8jvW!CVaQ{sA^V0Vwh~rP%*hGpBpt=WOG!DO;Ac8tS^Jhdi!N$?Z96}EHS=@R?;EVebIvceM$(#=-NE4`sHeGmK7!2F02g6z1LFc&@Cc$iwD##CxA3Yb-0-dR37p6j_=!}l?Im3{bgbw)xv7}sp)t=cbe?iGSb~>?+QAT9Y}0lz0tM<;5adW((%$@+V+RTiCDL=p#3YyWC_p&oR*Bml|7%|()dsld>|$|zOnd{OqLAC$>Y^1isbx1RC;p{L0dKRVSQk={I_35%Qcfi*7XRCCLHSl3fg?XPfPSTP^aS<F!F{Ayx5(n=vL;Z``T$h?#L0e6&}rK*`L4Ef_eZcBhL{>02vf4DnFW_NR)^UQdifdHa%ldYEs(|_Lw$#e^Ff@#J)1EUW+oDj2Y^^P$Qt)wvAZ}UkA7U0z(*)INp?OGExIBTDNTC=uS|PaPX`gD(|&F5u7Ws0-S8@>?#i1D)<v5TghVD-d5`bbUz$0?aH!ffpBLU&3W5Y=9mr(!*w5w6{{2EXcb6az1&T-X!b|ASKcTU2P0<6!A`)(VsW!kkJ~2TKn%2(N^25oZLdLsV#ra-0N@Pw!XWA*qkP$XvU>ka4*DCy-m{s+~gMfatQCif$hF#1^J!o2ND<?@T3^EOB!^npk^aADTj$|7zil!Reh$}c29B_^R{+wvoBW6M15*d95Gr>dc$7`0jZ5X(pb<PPf?9e-xK0}yhVO}$H?Z1a)lMoqSp`moPIQle!IX{`Sk_euB{g8m2P_OmF$*4CiBCogG&muBQ&g<k(uej{}KDPHs=T2jNqr})C&jy>=aF&rUY>*oWKNCnqk}u#{J}wx5f|tSyK(>YNa>2|_*f)HkfRjvo8w8?21$*0}06xkI+CBgIFTNb{=Y+p9r+^Xuyb+AB0rBYN7&NUawuV^QTvRP+4zR?fQJOaRC}D%mMGC6&1*^u%7aB^ss6@m<ADDyM!01XUhFS+XB50w8>u0PfZZTRLW=~H>VC2@EiEV|*;w`#qYOHjI*d^Uuz`{!kSX7n4nN+#8`(Hd4gK7o;v_2Ndh+uuHir17*_r?^9{A3+?-(83DS3;P<#I=sTU#at%Lk|>8sOF(y`iH(0E$@_v*W06A0p|suhuv0Gdb2GATQMCtpRWrC_e4CO2^QeDn0l0z@EdTiTXSU2G;<|J=Ulam)CZk9_(WG|yEIYM_giOiy9zq>Dohw`soJX91lc3fB5SbxjK|xMh!=0wL-8Zg_J?vY)ta3h8nE=zKC1!%TACn7#1YpIYpKFZc*BE{cNfC9wKQnH2MG8alq~EAG0_9Yrvs9IorT-n?eqC@dBf`@*!@F0@>sTEvDHI3Vwt{#XKyyNWdUMeE^NYFhnqi;ExHQ5^5H%>Vy-w7k}>IEs5WJc?d*^`Fk<JX!`39<NUb&sN$g@H+7a<k)hF6A3d6dc!}PLA_4I<mbqal_pw4Rnxs9@+g3`&<;FYjbgg6-^yO7u*uGTGLS^N>HTcSU8x5x%)2rRR(`ckk_W!{j3=(V(>EE@*?Jb4tD_mon&iNc?ZU_T!t07&LiXDiT6RC`X`2<XSw(OIrlLUiZ`d%2o=#!#$sy?*pWu!N{u_^Cn4)quzFwTYUJfxF&F*LUx6EUar8tzJ<7fH&NMd!%$Eo@|>36T{K+3kw?q5mSx?s{$Y}>ELN!J_LDyLaP0U!lTN5xCX5T0Ml|tKv34`ou*{!as$m#HM#sgFNsP}C{so&LYz`%Yd)0ZS<xD=#Uyhnk^~XpGFUt7<uLqGch3=Cw*4H3CY75`BPL>SGw7&EfZO2mA<Y*Sg+F7NW3WEGn(-gP(g3e(oFE*~+&$|LG-8`JCxw(B^U4WFLCP!Ch+t{|5v;Ddjp9@y7G*3KL~Bf8(ny0K>+nG|9Ur{4k?kMA9kTKG7+37ir5Y-N13zq=u({QIrtSx~N@{aj)XDv|HGWq+b3y^?{z?sq&V<K!^&ogM{JDP#ft+>Y-RhnpMnWn?aom1y$ToE~snu>6f}oiWf4qw}z4-<rfd_i~9v<6e*mzc^d8;{WpJI~d_t-A$hPTL}Q1&WWgkoJf%_DgwDt>_htro*2tvvIq;9sU{ef4Yt4hr;=s??H4o4G=OBdpiBfX}zG^XFVO`?R_*zFw<Y+;(@r!Buji+3&xvvpbj@9~D*Zgs-IYA0S;KcgYofN*+jyC)eDl#L&S?L&QuGI_#UgVI-PkRsaGB)M*WnXP1sr_sre58ktNHvIvjw1%eXSg)n2x6QXOyCQ{7Kd;v+v+zptK{34GtyZVaVZ$3C?<MsK!bX5o7N)|zkZlqgjcRbV<W2V8(G~0jK37`j=TqVaz7`rLg-?^I-T$&7Z*yio{;cAm+G$Bn@6ZFWMqV`k}ZsD82(>=*A4Xv-4MAKfF7Q1Z#5|NwtoI;;Ula{(s=PoZh5zNT=y)85{Xv8c)Af>-RG0(U(%Rp&aCE>>S6S9}|j?I;EWe1m+kxsgR##JypnUUkY(MCe*!r63%ZX%UM{jW#oKXlN8s^UofIs-b!`Gy|qLNP#9wKg6tfcYukdn5#7nEDeihj-fwkDH3JpkWzYE*%suPecT=zjCKM%-aZH_Iv^sM8L=^<Kb$RoTx!uUzjeEArlB!Q(;AR;pWDUZaTAs^Cpl#75U-rRgu>amIJ*5D>??HJLJGmSf#j#eYtTPnX3{o^oa}vukRS4MotHw(@qGo3{v^LIcP#WQ#C*)eRp7ohf#g=p4|LKQpKPkN(2Fp+qmy<&QO=KT%b(dEQZ-ugKjCqUL#UrZ&cyB_H3h{>{j*?G4WDP9gy3H;=`P&u{1LI!YtsLVBj3mhi)=!!7rkvYg~QmE56fJ9L3$>*@=c+_X9)E7Q5=deon%`Y%B{M4ak9|&--whp+YbZwo072OT0#BMK|5#2OlEKRXUu(1!eE1Ja@A@J{*;j*muPnC#+kR>E`{67XhYO14kQG7U`4cgD{qq81G)j&#%t9Gj`EN+Z2O?q=5DVEd5GXbfav5J!SNQWQCF%>~`a((W@SR!VsZQ5JX+|PAwK;RKRmn)-@^_8F8yZiJx3&RW4<a56u1;RbNa$@LvG|uswum4_ilO$#;gwQ~X$`$^eXW3f@Mpgv<Y_o<2xNa6eVbIn$#QFh6K(rXl9sbeVQwA87sv(jgi;@}diD&y4Q0MYgXbjX9Q$+7O~GE)syAK(wK3g-*oi66i#>9Um5UWtV-_#AT=`%X|tAG?m@VQy+%TJ_3y9l_SC%?r4JN_tfH#?s96_pX-OLJhX+u)TDM)niTPd3xVfKZ@s9^=LhmILTNB6yUQcLJ_mhlZcGL;F=GOu(Gh^V<%Vi2#^bXw<5a0-1)n${7-LzlB#`GHD?3top0Bl|yY2y*Fcz(y*FN$nFrc?ayRJ^;y2IUeEj~|SEQ1!6uEcnQ;XoSqpidNgw^z<!7p;_*(YHCk6C<a8&o->SCzB|#{~K98p+q5jnx?3-1!S)E6Y$7HX5S>N=eW_z#d8W6pXBh3P`d@&_)vNdCo3WApil3o>S8R4;W(~RY-pa<hePy)y!LK3M4EyimkW&KR9f(sX(nXNv48P)A<2~#l$yv9mMzWX%uL?`B*^AK1E5yX?$87TffML3Hpq7~8!S_Fge!@GG7OrSBldfEa@dx)9f}Fv3uki7uATwBpjI5Hx`Jra1UBHr!%MkW<vm-_EM%3lZHpguuo<L&G<Y)?>g}PwdJyRY8gO@EUb&JPgVJg6kOcswN`sMH6i+G}yzWK8xZpeu*YRueWKMSEPh_q^3Msz=9$+EiR)<wUEz+Q#p42^_WuS~0$8#lC-U<)iRJkC+LuFDLZ*qk?1<3kg(YqKTL<kPR)wjAGUEAw|sYdgRvY(cO*uGu}x8k80XnS#PnTji`51#o|KxXdz+BB_&&aEMLurEH{4l}Ko8TsH5h9~6Gz(I>fc#$KQUL&2K0&3~EppsLlD}<q<+)f&ZCwr)s!dNQde6^&66#6zP`LSQ#JoC?|2hPoNAU%5U-?4{h(a#X<TVyKCPk_Jnl+B;UM0CJuW4w|kdDq&MO1IQWj5k9qJfJ@|pzbd1*b7F(sx#*Xwrs$H4eVR;`y#v~*lMg4gozZq;mHOArz)*R0I#;mu3F&7a0xyjhY{p97^ULJKR}zU{m)VISIg;bGr)gePg&c5x;NSu0t@HDqOf=|o%<V<D6FkORl|sgsa!4=FmN@=rXRe&#$Hz&AiO!pF*5iiV#3Sqi$DFI!=*2S1zj9U5ElN$LFVijC2UX}f=Su`PzS=U<k^i#UF`S5NlueP+G={pkYQ9(MND8TIzEjIwH`P~E#XU!71l}=ib$xJ-nyhBHV4|K9X#AxeIl0wHT#118nZS9LM}+Q5U@))2ztOa^ze))Dony3sERvqGYi#1tCOJTVtuk%2&+vx4M3O3g$Fk@NhX#_?2L@5z%lCPfVS$!x{}bRnGnRpLZ0xnN{+i%<1VVMw%mdlFA)CF%wdf0K{gHrYs1QS*#3eQ<xo+Fq$3<u79PfzCh<hb+IZOFa@>LV4VV+;Ii7i8gd$l*X)0Q;axg<*Oyw<qt*89+mTw~ncC2|QgTCY0tZKeYy3kdD+*5Q-H>XRwHCInxrDO(tfDm)WuR%D0fy~iz^j%7|ND9_-(Q#Tqs>`V6vIxPMsSsGpaX9JV54i?lkqCNcL<7~48-}D07<@}9^~#AmJ>s|95V(ticvRD{s%(O{fTWRDS@=AQx9$uqn`Ypi=q;i;pb4pQeOEAH>&oZdSXn8IyhSvj%}?tB?EoAL=I0N<KseHwJb*^U8KyFDgiO+;5l?LAd-Z3lZbv3b@^k7^th1Q%uh!+75V`l`55%axbk>5eMJ5>;9VFXPE8<15=$i1tEIofkV&uHAyky#PY2*3loE|9BZ>chfr@yK+cgi$&%mKB8Or!$ov?n`hOhnU3S$pwMQ-R22OJo{^0&{jpc%4Z5PHGk#@Va{<a}Xf=vIV7npN`n$K7cMM#8KI!nk7bB3O@^N!^rPKxYL?y+ICQRGId+H<?1L_s%trtQfno9f-CE@j$9b&x3cBP)j|i{2dI-zon5kq)JEK%RqO|55i#4MEWkP+0r!QHsl={lMH(;sN0;Q(7^RJFF}~ZrX0E~}Jhn*xSJ~CxX~I0r5Z#JOWfi{oE3k20(UWPK%zV&K>t;SsKhk3A1vEZ{OFfaSYTCsYQmzT!xE!Yaafk<H5qcy~0>yG2XlG&s6~q<YLP`*^CZ#3+T_dV+oKuaQ3N-BNBT1Yd(-L4zzN6GwztBjdxEEj853p!N7^+Cq^A+P)IN%(?5!CJod`-BgqDHk|R18d20K`izr)=!@cECC1TPanDs-t&v8!|}TI@_GY3VacJ#d(|$(LtLkdOFLK_C@+b0y`LS6LuW^2l<bGlHxx=J3ZpAFy^d20wVXuM1-j5UjpYqePJeWEmUy02kUU?STEcTNr=rnR!+o|NXNj*y=D^td`Mst5N>iApm0S946BrMYN*}t5<J<+TlVeIFuPyU-XcY%S03C{5E4XV&>}DbZ-yX-!``49j!K><$$M9hzj@j$?HWh25)C7hFw6lMEhkk$n+=<ma8mp7j0xEjS4fkz;DQ>j1PNrw0!8{ow=1<v+?+yr;TXaHAeJ`KXP*~+{g9IaPehE7OAliX>U!jsa>~cl%&(_q_^=GoLv!pVuMMg0LsVcGe8@{t*(RrLx!+jHyn*x#v2~;8VHFgF4KZ{Gvz;z2#Qr%(il_?(f81YfcV1n#r|WK|FqyBJ9ehg9Rv*I6V(pybYO^@iKBx@~Ob`L{b<teMF@Bij^kUFMFrJO-B;a(-XYv=4?dOL?yQR%8?wZUN8OL44vxZ3A#rHTObQd9(Dv$LA1lyKiq>hp_@c!m;m1yx~#@N|IfZ-0HC+!OmOfpfKZ)7S;TO8NUKH)FT<Y|ORS9{0Yx{yjgz{Z1w229*XXdbi5i_)w5ukM4tXhk-vh2<gN=ZaUC$#Pb(ds{OAPY+7d6<7i7k7~WCR!h+{tjaOozrJiT{#x6#yAlL!V(bOwpq({^^KXACH(2+}$dg$G%cK?bl9{_2S#_RJ-~3<H(1CIHy`SC46{S&fg5*Alawpl@X=|BBqyMdH;Ihp|h?hV<_PzVG*4geNG-rj@5j7xcoVRu&i4p;z>+1!Sq7|q^a@Gh~Z6$W{H4C=1mt4h`U*Y<qZ!2*FgvW`QQ{43c!z$qh`sFXsrk{E*whJUB37f^`fWL83OJ;kHD*jT0`VFAH{-+}KO~Mo^CHExq?ktCW`^r?BXNpbqO3QZvrdUBqHjMime8NCNH<D<w{}P-no<SD81U>#d{fdb5s?#O0dp1xDq?#B3`?|$fv8_itqBMaNIS{WJLCy_Gh}LXxQlL&<qVHwpt^^u*I7L(8JeS{QmbZLh{j_$gGNzrnI`FuYkyYOR#N(c2)Rak<95Rj-a@A6OwYgXWvB9ZN-OqsqfLB9zYF)2ni~J^cy@2{wiDo~cLT`ga>*wrq13Fx3wnA^|VB*WmNN{w=5Uh&!iIm)~pIa>XL#-U|nH}cYNXY<CFFj0R0e>k61phQlE~vb@pHHxtx4n#J5(dJ6qD*pa5S}F8L~Shg=KXfssE^$l^Huzr6wf)zcWx}@1A5%<M4D0~f(cgcAFN9e=DOz%I1_u<ExQBmZ9fhIebP}wV^z;#iM%btNyBhs25q5jnnCIkuE6;!O()>JIjpD$tnN5SuM<K7Aqj;>WGk_59Bh{Vf6hnr+dnHw9viwsJ<d^NTP7HdISZZc_rwob(HIX*`p|FIjtk(%0euaPK1-J!8sbZpmnP__3|<L}OrRJuCLl`^|JMa^%1OsXMQ;)fX!iF9Hl?XqOcOD=qYT$eO+BVLzIIUONInB~eA#RHu*vp~{;0+z;s}f5y!fpHu4up?u3KY?S*8~rqx7wcezGfMrqUbI%g5CLBCyDC$Sh5l0JDjj!hF_TD1j56YB6-QGa8nXkN|@0BGE3+kY8c;j_hM%oN6FZK61Hiks;ym<Hn~bU?^6WOQ}{XM~tbei#02rmTT0Npz01?MP*@12_WACJQ$We^?3uyooZN?{i6<T{E?RU<io_t&{e{$u0p_$7k;t@j3;_it&CIsGN;N9lp|-?3Ky9ZFDiV6Jip?-0=6wBZS$GoiAH7kp#E@o#Dt~bJ6vUfJHKMaz9&Lin{=D@6(OuAQfk5vl^+L~n*riDpi!8bA5A%?>LN&qo5NMJ9XFvG<|mx8SoOTxk^W>gaxgbU;RpIm8X#T~=}Q+K`*R937>Q~6?BGJ*Eo@rY)V&6%=qkN@2?z$NtW98FW#}_rO|{_}WX;{uQaZYUcV_dfKU{`i$1;Z11Vv?5pj|s?iQ{oG<-3q{s*Xpg-XOekqt%^0EkbY$#bz{jR5mbpqU?6VWLX@6N4o&K=(nV_k<9`7z}w3`sEwAv_4=igC34XiTY-JrZvqy)0s<ay@P{A3K_Rne)2{TCfjy>5M=`AP@i9;XKJ6Pzo{t<9Mf-!%EFJ6f$o2PgphU2g1|o%zlQ)u<OKUl)bCIwj{$_JbZ6cE+4v-h6iFp7;L3NR%=|+CbR#+CD88cn)DsnyOF~VJgnr3HAPI7`%R3L*aG0G2)v2A;1J=Uh^w8UD4d-OsUn3EW<Bl)GNN#N)YXAc>W++RsIDO+k0le9=-ITsNunqZ<PnWqQ8O%Cv8xNGgS$KmLph}~~%a7ho9zA<I^Lna1X?0l>g*w0)GR%P8QqKm5(LkEvoxm5VYI}jsn{+<J0$CcLUq`(tM9zC7kWcbPj6TTF|LIvJxpCvuF(i=VS!f$D2>xV2DIlxnn15!}0&ont6vO}f$@xN4g)hrYfTt5djDGH0!-i2`w4Ad7}5%f#!a^AJ%NFH9k)6ZIJ^ljirKm!GK3jy=3geK<j2S6xq0+kQ(cN4;nkiE`y)S~}AI7tDH&XTV{b?KqI{c!$YsO<DGBIke$R|PY)lv$P<E}YXe2K0aJ`_v6YWt+v<=As-xX;yiG4w`ZMBr8Ut9RK?fN3=z)7+zyJGWB1MEn`UqjmoA`NGgwNT2ecrq~Us?Q^fR7%);FltUbQzDWBzZ3398N*@`uym5HP&+Dp<+FOXnyQ`o8cygT_t-0mLG!l$c<Qly?aNv7la5V_=F>w1pjEw?M-f>~}?BGj9KC{($J%wqobrMpTRqTk4*)72ISqZ`%2C`JOXj27TbBy<jWj3Wdu*2qsH%fg>1pB6oksegHz;6scXH1L!p$u1F-{u~W}A}RWJUcn?C;3!eBSvX^)ijF--9lU&ZBqvV5#5Nr+a5j7w#IZXNi<s$zkLkS5X)Eza#S-6p-dxNZjcety$Uf+KHC_CXlgu*wVyCd}#F?dLpvh|AH#u*STCmr(gt&Gyc^BFWBq=T03?53&Rvs);=Fb;99w?+tgk>_kOVpx}Oe3@eeYm5H%i$u#XeEgc&A<!6$6jK4+C_gOCzRH8z~gY&Az3NkxS9Z}aZR?u_D)I0Uo?!e3$4&B<}_fLNZ$aSjAi}qFmc!b45)n3ZuT1Q#g?Y2<+u%_rW*<zW~W{sq&}d;vkVsnne+43Yht)Xq{9OeQ%IcuQ!um@w$SkFA~Fl7v}X<GgG4_9S&}Qe+8XCt;D&Mn-Dnv^!_1J<@E1SW>xN$zUh*F8P{)-F=OC##a9dUt?l`qAXeMa_FwtU;ExRnYj-J;wgGe63d&_(&bl#3C$%?nhUlt#);Ur2zUO3sbeQmhX`8le6y5(Ki#-@q&Z{dGJK8HwoIVJ1;P@WcZ_@9PesKb1^UdQA($~M=iCV|<8s0-y15PQKaEOX_{{j~A+d^io`s3N9nAMqLk=~rlwM6ly2R%fM=$NEW@o41!q9EIh!V39ZF5Ou(VB`b=St^ClJ&?o`vP*<1-tpl>;@E+F@tE8hrC{?Q)I%C&&E{cd3$DFWyR#?Qs_F@GK3o<dWObT-XLs)F|FxydM**w{WflaJ{wdLhbn*C<xo;n4}rroSSskj}qd{gI>tFYz~D1&R#6BJi%Z6w6ttsyD@(H=fW$@nDkCYs`-srgjm%4Uh6A%|l!-*?(aiXf;nL@BR~qc!ckqD#eYbGA&hlm=mWt%@veR2|BMeq^4ZBz+y*k}LS-FxNsjj|&C=K$y!Ne3I#RINt4+lYHdW*MA0QXPxLMNsjc7A^)FUk%eq`Tovs>mAr>|t2Z<xcBld65X2B__l=?AR0psa{8lOZ*^D#EKw};*J#!nx&YJ2TAm;&qK|G^@jk9B6^^_-P!H}4e`LW5brZRtWfN<2fuj^Zk?)CDhD&1IScV$-a@>H^qaptfg4$?-oveFb*fRJQhRAvA)+0rxQQB~6IhQ^n;K8^DtwZ}ZT@dYyIgA6a}oXl)YAqD{cowDnYSs9Fh@D!tLebF=x;eaL^pbCJ;Bc=gpiT6Y9a3U=8`8O0URK=fMVcmNfPYSB7a*JcVAtjC{5nLeua6D0V!zCkk!4ie<fY4nw_3lpOy*$t4ie?LJQIYiNIZzU>^D40;X3$t)njZ62s*xi-z8v-?U5IF88)^i5lMszM&cXED#F3`F_+aC;v%}nLAd;vJUw{G8ZfDzQ7i@o3Zv^IsZe>mzk;sxHu|WIi)Y>z=5M}`X5R61iZz(7mobaZfyZly#|64Efr>TexKMhXVNU$<6dY%8Iww+zd4xS06oLz+a^Rf$Lg{3)b(QM%wp$#9^V?koRQ&$Js={Rx_2!$k&o1Pn!p4cC@BFRq+a;hDZZLSxUv4KHW)qN(k-ks<+5TZmVYc{Y&Q`Yc*-wU&}I3dy;eSR&r2+f|7KT^%3k31o#6SKz<5=yJs%f$4EzR9@K2eCa+F%lvnhzyzHQLF#;xs7Q~XxS+CBH;7Y9mtfy30G)=oKBe6p5kxRXZ|8i{^2C!jWl=Wf<OmF6Qf2G#w77573*78_eLOjY#6EXiW(D7BA~<T!LU@+96LNRlUNi@0{eR~7uS&LNOpvVg@8I9o~glSl4F3I#2ny(N*R_)PihiN!$+hfgf%E`8P+(mbsPUupl&LNs5J^hz)`H!)7F8J9(4=<G~+#pl=bliBeW7!2&mr$m!t_+PK^FOdVsIU)As8djm+`SDZ@$@RKXC9IC3YXLXDhD$3VcFV5(zB--uB`#dI%D+jurG7}q7zUjkl!F=|ZFJToNSqAAY6(Ck{)5&9JVjaM>**0mLnvmS^jCjnP<Cs4ZVQB+br!#=<u5Wpj0qaGEe=Aj|^+NMMCxDNP!6g-IkVkFV)W?^RO&pT6gL7LC8Al+%Sg7Pd^4HX8Zejx}4EAmJXHnr?4>PCFOafS&nSCrh=Y}|vnJwVdc6GSWE@C!n)I2(&CdP;GIEWDYQM{-%Y@)}ww(#ZMavSl-RVv#I^NY5$u-TnfKsf)ek>&`V8(mnky0L-Zh$G<&0fxl(YM!)w9bAmo3IRQtXw7f6I-6W!|DT3cFtVDPB(cQgGe0@aPC>XRp>b(TPb;8K+LKO``&j(Y;hq}uzIQT+UbMX{!u}mnVmRy<&1l${{R=7HH_zPP;EVPj;Ve-M|6`Vk{B!MM8gXBaDB^luirj~<iUFaICmSYCSHLZwg;#Arv*mv!LcAQ(u<_{cVJ}d5y^E*b7QW}7RIXIssuJ>OjB;?}1B}A)O33Lly{04b7lQA{2h50Onwl_hf>W%k)3-B~lJ*%x0G?Swsy&1BhKuU);63v&%<7^CHd9bYzGbQbp<nBGzNX2Ny@-{LV{s1#Y1*HqhRh&JRIMI=m{@()|MH)_+YD}YS`o^KtVsYj{A~||pn`p;=9Z^tm5RCY#1c*bn(3or_*)DT-aDHcye;aaxzyvoKz~oi|fI3T-+DC3?#Ma~q=xzfhS<yMNB?SJYNyX*Zh<8U|I*y;QA>CYTRPReWBmeFUGaK7NkF(y7T4%9RB0|==;_R++XsnQNc#~=fY*Qq6fP4xSYA=KTi~2FC$oIU`wr)lM@*U9l+z`;kKg{5(1IfR>a}%(ameT@LWj6a?v+OS7C-K{&6au0#D&0Bfb??m{3a#|j^Eh98qtsl^<zr<c^*ukl1gin+LO<xFNZazRu*iLVY~X8-zH`@oKq_1Ed^Apx@OKpe`!#u^Wbh3{hX$9+E3h?C-~1%SU~{wrRyc+yQknZa^+2c#%J7@-KY<t2kxjhQK~PCt%p*e{oSGI?TCJsI_f;4;{&*sg0byc>D7ws6$eah3%)Eb(=vZ!dZkOI2<Ys_g`>AIgE3gYCvX)aYdQJ;_z!0adoAyg#i&#@?ip3l`#zp&V1EFv^JzG742H5r)HBBCQ$GZp*i8j8xTXI!x`8(Pq)&~+~gmNul$Z8;N@GwQ?H;XH>?bm>dzl6J2O+b#aDsx20{LcxUfgo~l2&uZgq7BeCa|$PtX7`MkKQ`p**Qj?+wH;qX?;8t^#(Ntu`HMP45NVKke0)w^8xmxs)||ldmYk7~mK%biOs*ToL9~s)9Mi&hcXp~dC@>jA{Ry8o5)o3t&LL4+iWN4~pmG|8G>Z7vvlFlnU#hLGTYPYF5mm*!UJhZt-+IPobOrHnR+~K3)fx;<z~COJ3t1HOi6DAMQ$066f#tKtI5*1Kpj9Yk^sisKWL$kF{OP3ukI4k6P6xwCLGnvMM+*m@{ls|qy@0-G?KjVV=IWbf7Q$Mn_#A!}Tof!xC5FS>*u)fzo=pO%fd%d%Thw<ih{$>ncJJz`zw_399H}In*)6>R3x@cvy{4-%>D^s7s`lVYx<0uNaupeOFB`28`KcvMu-fwvkYRNSN`wKY=~z{T1IsDGG;<hE&S|<sa)`dsDqBn~gA#1*0Q@)+T<1$Yn`MhS=~{UkA_wgpYCXhUJD74LOYIA<TP+l}%Nq{URsez_>&*YB2y-#N7my4RWJL2Y>fu|pE+06x=Ci}*0KUauTIj}CD}s{~0XC)VEBfZ&@)Qm=#)R{j_>X`(g`Ku*%%T5{=CkjdM+@R!un(;M$W+Z0jz%n-NGH~0fYmjNZaPb|(Sp6(ju#l`Z>V(V3~e0cz=R6?3wCDB7YnezEi#Vp(by?cit&l?nW-|AA@k^eA~9$`<583COOcF8TT_Q<5*eC39W`4uZFEI6X?qzJ3I3E@L{{@~dm|9;@8_HR9kLTa>Iq3%3IutMqo6~TRJS%Ho&UCw8C3mUQix_Gt3sE_r9!IdkDb?qjI!vbQD`g#*t`we)4I#zez*#Yjy(h9>%_}*Nfn%u#tF28On$r?Zvh^O;apTb+gh_fxY~T3&wjHT#~0lrkXP2oT*x`U=#dci<#gRFa)35%T5A-z7zYxe(X(|>!*CsD-a0&PtUb8;SEsWFpo>pZNGOzYANpsY*B_qKiFoqO^5po3tM!BbVMGXQr`(~sqY?_KHf~VC{Jj`sJZTO?ll)XM0@_QTU5S@b{WWWxX=gfac^rgVHTBs0OtCD!Z@P=veb*-hKjW;oL6m)Y1GJ*c_-?A!?D(B!ZoB5fkc4K=y<7xZ$0s!{sgfZKy%ZFr_<`&rE8c^VWT{a4Ci@g)B&O1-S7LdJds%Dm&|4{xzO}K;XB#{?Sy?-&rFrf%+b8mH(57Hk%NW*#rXq9Oi`&fjNXkCFQ~oJ?)Ns23iaPruk1tY^0yvwZ#h$2`S;Z<~+I*BVIB6_}qH~QT($oigLVb969d{K>&p-L8kT&S=_xag+Hig;DiV$cVr>9&=#Vg=7SC@Q?|D4i3i`>>m{yobL&Ji&#q*-g%c-`O)@BtYfNC~{^0tAf1Mx4)T{pP9FH)x$eV!UsAT;o3tCM2a6CtlW<JbM(*F#N&#UV;mvM706LELj&NBOuuCG68aH+>D9n7Py33_*WJu^CUfQ$}4oX_RzP&+8@{nYETam(AZE2AT)J0)Na^w_$I4JY{M|2NZ=rNW|A?fpvNp*)HB)VL<cAbXb)NgfokUrKe;k7f`;Gp@K(71m8>mM_OWAt{IeR}d%kSz_w}l%kix)3Uqbg;nZ^a21|&ohqNqAOBbp1+a3~SGk}7XD$tQ_)^ECJU!0~eE0iuMj(bGexRrCbHZ{kYylng+DXpFcXEMdrv_7LNFzNx(*4L?Ty@#tNPJ?<TxFucWNuaqa@4n@|SHx0tI>7y7(3wQ=oHpw4(cGaq2Z_GI9r2jlBuE(2=v=~1!MJ+%8{dHB?Mo7V4AKloI;Sni3n`;~(-ebGlfXGURa0XJR#e;lcLktnQ5SPk&HUv9XD<%=04&*ufN@6XkqXZ^&^&i&O`mtG;O7auiSQ?jl=6EzJ>n8(zrU0sOkP|mRjne_cgE=~?w~VI~s?BdP_*VSr=-FpOQ)VMRfd(z<K8l|<+0k{Fl1wS3G-aDZ*S2BA1TGx`C;>D9%o^poIm>;<+S}jW>@h2#3JcA3X;$RA__xoAde0g){qPfklN=z)LkQ{eE66uib)l)+Qc2<V-+b-v?N!}uj}PLe;-Zq!TpLWgaLVMB?c`(D&Bw{k+0!=z2nf?Omew-WCwBU*HCacmnX7#bI2>GHEF~-x2yiJCXNaA=zNjox?`3vf^nVM>47yyK3X2R(qY~R6O54m+{kL~>-J6**i4{6<X_j)<Y<Jd2WY0#nnH(S-5GqNzE*g!6;wV{tH(OO^_Veh@Gu1bDJuY1E_;f#HwF?1)Ytz(IoZtJd|D3VbJSi&^5XG{oXt@<!3U4<{h8Zct2o<CED498Lb|&Kr%-00OycSG#O=KG8lzbW`%Wlk5{D~8sK#)uXOmyM_qC3Hf1xUJ#=p@of2-Te0WR~c<hm1j)z)nPW+-G$V4s%7ZWGbL3FXH;}I@AA|S^pT1C~)Ah@%e;A5Q#<@P%yvHoO4*R0vo*`K}M47WM?}G@T|&YK$78Q`>&kt$82et+v$WP&^}~r=%Of0>Tr2mThY65*|+^e<Rpb!M!Qs+j72I%!Dq*vtT)>c9Rg!0s=dzkf7~B&z3f)yMCCZJv<YY4p0ZLzFUz}acE=ggI&5f2Q+ZR$S1d)a{q<#goVQHb9<wtGoQ@BWB>_>ab|9l&K4LQ;8?XC1ar^S)P=iI&s4COAeFZaHGgVjd-4mJXOW<I@p&DbUG)?8KwOu`Xy}7{#$oB?QNmLU~s1v4cHo7KuZtm<;l0*<u&~cbHVOdO<L~X>D4N>iLI~hAWJ{VM8GHqftV%{H*1{)F@S7>P@&9b>9DhzirUfmA|^;6aKA}%%-jNkuDm&rlpDNo*3vv5B0Iaj!X%WRvmd<zafKtwtuQPtR*4^3n=7MIk^R}SIu;PA$(#;`1xW$|RzW?k7_E2ggpCpRyhLDtpykKH$8&rS<vEHV-c1DNaG0L9ov`OU6?($i#z7GpCg*R)}u{*Q6nsgrWENrAU*WgWs?679f&_B}lRM36+84J$r}S~a1uw93ZX#bcR@(p1)^*|d!7`(k>FL@wD_P!&dHxipE(ll8v72Z+c<w`WrZWka#935;vXWh`-o%_w0>;=*0gTbnaUTtWy_T`VjKWus@<3sF;tG})X)w~v$PJ|P^=2S<QMzw!tsdGEc{Dd9789=Yzs0N`Ib&18uRCXSxi%9LZc1>}<x$^<|oS##K<@#|sD9swerDqEd(-tV$YhAyg8j|m$)buYeeGjG-sH$xN^gbmhSp|1BzxQV-3!B|v4HW)a&uj?l3XrtEj-YQC}DZj>1r$*Zwb?c=<)&k$@sax)JUyd@j^)#W&rFArBX{6JCRm!bskwT~tf0d;X=3kLyD69)V1b9524v$CjNFLYZX){79=nYm`o%^F^<;!Ls=>!gI0fP#g3JYUHgi~!c(nf-v(D{5237`hkXbtDnxQ@mi?y{b0t1AM)$Bh+TGn_<@6P!eo2txo3?Q|Fn_*n0L(CP3;yxi!?-eO&uXJns_Qxp^gS^D~!r&M~=R91%{sPp$5pH)c;X$>Qz5GWD|2EziObev0=2cv>Af{YkRS&AT{7%^r<L_|bHG$|-ZhA~wB4J4Y<VQ&tLQm=o0Gv)@6y4?PjMHO$#I9+IWO@Z80m--v0FQ@GUj^GZ|Y+T__qUB@?5XN}sOu)PU{|wr{zJF`Qy!;tKincyvc49f|q`cy=L3fSF#We2%X@Z)XZmx*jwm=`oOk!u=gsPRbUw5|+g`usFYk#YhNESzKFJ21S1&yis2s%P&jh$qcXh392buA2fY;*wreUvTCABv^a8nR@RM&`*_cjyxCBMow7)}L-yzBTfHo<Z*6@+5-tNt2z7g4?Lp!_wHpA!8SjDN<;~%9U><PnA41Vr;`4AtBF@+eP*Bc7mkKj1BP*3_OD|0+aDe@uIkNh(gLWT+Q<>u&XYGU<D!PQuKfY&YB3)j6z^C9$Mrw5ueyt!$BBHV;*4>p}`sl1>VnC)m;~-M?;n+R4;30Z?ZA!CWX@E`rzL9DEgb}2D?RGLELyan!&U&FSurxYCg6`y<(}xRO<%%NUr4sM@>n0ag{wIn~R(m&h-XgN=Zy2Y-it*Gr8?1=Oas?PpqfZt7i;F_(-@JpS@TgbucyoT{9A-6f&^>`pvQZv*;=W7?P+An{pOA5U{Poy(+$M?(8`swz=LR<nS(>lDH<3BK~Do_=6L*e93_s?i2iX2h5n<CIT+DW5lPQSirDt95yH@eGvj60s7-`DvcB;(Iw5V!)2g(U&sAXI9?BKjOu4@SB)G=6r<poO56`&x&yL<B-|lYpn^9Be3iu+>l1Cnk#OwG!sU5srT7S+c7=P`2dQN=gPJ&`lMiy1#bH1*SZ=u0Ca7Cwy}u{izB~lNAO4GssS!Q-*&G8O?9-N7-p0Wz(%ye3=0<;x{LCqeJU@O3;D;n|0uaNFDO&x)p~RvgIp3K9M{!<Ypz9--OULdaX@;9qQz8vd;Ll}cD2=j`T-6JAHU$&U_rplLNOuSNFX9Jj``7~(q~o1K4s75Rso!?`cmeeJo2C4E_;2$HVvy>k--FpNtj?1>CEt1+c2kz6b{3-`#e#!rUmIiDCDze}+u=F~iUTpEkpR^n`Atk{%S`w^dza{VnWcx3<mf80i+ph+GLHwm!H7w5)i2|}dP|u6ipRu4W2wtO5!>gU$QX{D7SvHJ?QQpowr3q+Mno|U8k+zSqYAk-K-k|%+7F2u!pGwZ7fADl8hz8dE!h7X&w2vM^K+O4IhKsXvei*5$f5OLQ7ndBBfMxA=yRb$Y!Nw;w?ia7rQx6I3IX2vljeMNXQe!c-PCminv(P@zT0j6MMG?P{NWN5hfZ>A#P#kg(w?Kkv#Z{KqA*rhzS(FHlAXv`2ND}~f1zW6af^k-Ct;BwZOMTJYmOWvKU{W7%!P0Ft6yB@XX?qt=1L0qOeVgMFcF4OF!=jF&4dSXwoo_#-kGZ`F#z{-+~1Z&b#1YNtbqn4x>6grzE|!3Z7$b8{7s_$c_8=0@SV)z({;H1E(8xU!lVYX7=EM~AtAIgMb@-poNhEq_PtO$(2xMjMUxHmW2o|C%JnY8!xy5w#RZwiDs^VHPSEHvaNX0@E4L*fCV4}l#yuH&yLPqkOU)CLGi;tx{5vzn09U&XrolpL0gvo3&XQIlwca6a3tgercPObW1vTm-aKzHr@KVq13R4gHVpGRv0JyWmclrhaW{h%2UQZKlHs8(AYq9OJ_n#UBVO(qid=gpy(qykpv=_M$!tod}hx^N=@~zIIX=*#t;<F4+UV9NzhFv+im>t^Ds8F&iRo|PI#7kY&tBrjZ1nAq+E=#Aw`q4#uN6(-~MU9DqdFeD-r_SSBOj);3YyeQR2iD`ob{qQcVwM6ItT(TG5$ioKfJyUF825#1nu-01MKWYaCl@_I(9!OYC90u+cwOT6Kd`;ri*y%aB@DZsB2vz_!t?_}(wqnP|G`d3mD&!5m?_|#*U2PrDj++_C?#(wLQkO;>04hY>5`_0>s0?Fy7PTfM3reukz+n5_H24;4(^+8v{s-xZ>g-Db3ks$za#x!J{$WO9e0b*LotyWfl0lfFkgOzOsIE(EI_e560bx4CR{{Zd5Sa>)n>^r?`Rl-Leke%S#6Vo4Cxv9w;vdkKcwB4`j;H5%z1?ZiE2e|O($3(iR2$B%l1t3>QFchAe*BY8qJ&4dO9DnW<~!}TLbH88H_>YV0Ai?Ai-tSMp0&xFIMv6#*K6QO){!m0>TFU9O>>LXZ}_9)Ul%{e{I1W{1JIrGYFo}W8g<Of1A5CSYaTsiwp!VoR7MnK(zw+sFn27tCR#~+GvPU*%ujt`x^*26@Ja`2bh^sUPRgpr4m%L60}VcY`mD`8xenB9irVzbG)lXA^}L;aTJn-^c(^}s!+ZDNMT&It&)O{ih-f}K!+Q_W<72M!#d78)!#Ig=Vqs&<rf2v-O#_V{MD65o!OY;!I=#(SpZUvys{a{b7yGHI$ROrF=sZ8unKY`!B)%njz*On36r~6OOOEd!($W4pFHVK+8}+@T+4qcZq1EYzHs(Ul*QUmsJ4ApBv%|*gxd(t3T@%x<aX#WFxc*VZ<6~~Vwh>bchJZ0miDyWuzS(wum9Y02`3fg%jwFa_p|JL&7BzNni%*0QcZb*Ul39#{Liz03kHR~9Z>(rvq9}k`_PZRZ@fZyTpC0^Ldl$9`%LCbWq(>zzt&Z~{sM_6VKK>&RUb1=!>cK9Zird@tbH6}agY&%o3oe&2kGc5#U&_$bK3~hKCn+B%)c(diY*dE>M`yx-c-LZbN)ZHS;HvYi|e{g<TyhhG`fSF2s~AzFY0(lN${)*`@^>p;(~OutvlZiPh>uB=Ajl^all5j)#R?Rl#I!fHQJE+9EBCLuky&WPggXQH^pf1iH@MFri@AHOq{izI3{xisdo+QtS|bpqA2zzXe3y`gbJwRtcs=MvL0w)sN<;B@f{#p9fkKRne;ON7zkDFfl@}l<NcTF--&ti<$dz^Wp`t9(GMb-zP~+@x7{W`rY-Q!t-S!M&jaTelJgAKYm5BTN8=(mpiSxoyoi!ReAY|0)t%dR*2IPOJ>Uh>bpXJ+^@yS6k9YrHbjuLNfy@ONscujs5Giirxkl<Mo!}C&`<=z0gXXpWEp3N22%V8egp0GIG`_(1?v=rT@j}}4S2<(Ds~s-Df^S#xAw)RC>I(%*`j`~pM5%MoTt-&WYw1s+gvJn}X3G|0*mc$D?hs(0NRvB<UQDYg<jGn^nKXuPmEUv}r9MQp)bE}nOHWaern7p*A4owrkCn}INr{tB={<(X^YCqf(Ecl$sChRGBa1+fh_mEga)#DnsFJgV#>Zct`$J*J+Tl2qlCH}ecFYQ+)hLpKEZfKN^WYC#RjP^yTrt6rhlWfbf3M*$y?<X1*xG$c`GhgGh@0ofl=L2T+T@Li^)0k+Nx6tlU?~GWb0Fvq_7wC5&4fKupEyG%cai*7T-eLq>K9R!nP<J)ta8MYdW7<SBon#ix4OaX@=pQ#cjh~61Gy+-pYcN}3+6&`sIPkwZ~splPCS_2w09lm(qRQ&T=$7WH*;7qEdjzv6HICMy0ys`Yqq0E2yxX<p#Joj|6D634JO87nEBSC^Hf;WqLwl&?<}*tB;axQP;M<5Fs;#KLxI9JEjQfm^VwqheNAOHIb$3L?3bZyw)gdA3T!)9Agb{C49zTFnmjYas19-Mm3M;)(y+W;yfg7fX<QHP6gLSnTRQ9KIEV9E`ab%1j^&Ud0tDysN2Aama4%)iH7x0G!fU@$@n0fN?Tr2h9m{8S2=RBj+8qIh0q=zT1VczPapbB`rn0kK#DP-LC<Rr@v#o}p@SD<9ZJwcihufr^J9%6fN}FI<3W;$+vA?jhzT?o&@KF~U@5<DxnBJ>xQD2jy{07(;sChbxPe`fVOy8aS`Yw>bOYvgqyrU39NsnypphL0JCM?P-FGa;9_JUBuEewuHR<eo%O+3l~RZB87mefmw5JQT!77WP@q36AtErwCgZY+IDOMHbK;bCLGF+p$v0cOPbA6^Ll43`{l4=7wohDOm_11V-L;tUIo&;zeide~J2!$#)N#LSFaZcUPc+xm(})vFNmILNs`sLTp_^;Xqr9F}o16<#RM#!SLzS9&q|b2~;sKW4Eju6bx63+HyEkF#oP3<2s@K3vlz8>N%p-vgP_9C~GXEr;n8S;IQ;@!$yFZ5VI4x#f;#&%(>(Q?14dbv9ak{K3%S!9#uA`U1+f7K=3&?YgWDAeT^QfgVB^dmVIibY^6b7Hy_(ODAstQ{7<s=Fe8s^%c<gk1hsILeQ<hZDTeb`8v&Tx2+nIhoBR~Oq7#cW8PW5IXuK+?pf~5FMaG2Tt>$Z$qe$;i)R6{Aw_M_Mv&R&ZGzs^Y<%WE2p7@Y&Rx^zT^!>l6R2A%0x=IuOBAQCkhnKTx(sEeUM`Y7vx^OP7XHYB_Eg48IK_$?D8LeHMuyCX$Rb-eTMbc|_71yDv1-zs(`(9Ym%X&5>qHWCbY`zJMMj*Vn=N$MxhJ<v(M4HdfFllvYlbWf$)w^Hv>MopxqH`Z55!hW2`?#RcGnPJ{XMTMtw_t`bp`#h?cOd6C?p6>p+K?z3RQs78-Fe@nHB*}pyQp&TBOyiu<>f=t-LEOgvCH9>3)^@4qJ_q1#G5xG#4(Swv@Fz9X_pfFh1z|3Xq_kHC!>S$|VcX)cX<dAzBuh@#Ka@%hf?1VK8+A=8}Dm<9fS9VH>9?RA04^(cji1>9UQ0uxCw05VLAr_9}eYt@0sY;g?Zab#ig7s!lI}42Ytzy8uw#+R3G8!$E;K!_GE~qE>v`n(Ss<RSedxoU^%afTXBmVqNWnhNLl}0cE&i@ye&NSEBUT7Q{jULoH7Nxy^dNvNcOE{wN0mcw2}dMb_ZAAt7b8D>9IbMIf40gA?2U2hH)?wo2h9Dpv$}0g<~93$t5Jlwv?YVo^q=c<lonW6V1E0hC-Z%UJ-Vel_7LUQ^|5HdZD=xIo~vdbbc^RereRB)z7`%jxnd$5oO4oFd=Waw{^Ys-tYFk@Zx5rq_#$l%NCS+D*N5o)^s+fJ82hTZnJ(%dyRjN{UF33-~ld7KBSvfUOsS$*Mcp1uZvIDDo6k8>DN>evwV4p3*|OCn-sChy4xIft8KQKC(>fdnp*iz}`i#$=Dd*=!x<>PpiH7JO}}&^olRmDQ%9nKg6OVz4FOmo%oY@qFr%U6*=^<r)0kL<pfAj6m`Qu8Dv=i)+vfH5Y4y&MFN0;2mnxCO9mKN=oIu+gSYT6^bj~P+t2VlhgmaHOUVw25MAgt0Du$#AcO#U0CNBtMsMd59bhY{Jei=$m!5T_M<A6{dES9Ks$zIi%8}w@!l)N&6P8SO&_5*8>gd?e$l$OLix24!T*B~Tg%zzc^;jxRk3vmQ|9N0Ap77FHI2p=QCPvOkrW0{SsOJ)PJYl7CaUeeQ5Q~5I5LH*uzIr+(TDmBOrK!>oS#GpU=pxIjO@3ZgiuWaYP3?tc5!*1%V)$c27nZ^}Et6b~Ux2(M6l0LR9((p;4OQzR<FmqI?6d%6{wJ9tt*O#JVf&Qn6Q(O_%ARzr&_?XEdc2kM(YL8;QyuHX&h)2JeT@JeEhN2)u2%cESS9+kIAS}~nBH3hSuL>x?%>v4ZUgi6FzEMgoBIcXnFBp@o%g`*ALzNm8Cx!A&lr2(2j)lTdDl74F~*&D9Jj6R-9Y;nUuo6Z-dM%9Xt8YX6o{s@NJ6be{tK8IIm*b9z^MM4)iharMxv;7w_U#echw^M^-XQH|Ft&oqNm=U)A-@<cK@0QCc$9K;bg;*v2c@ziUETA_D=~d2b%4>*g}~k_}2h=4{xfIs_J<m94~LI15L$pbH>7i1s`_c9Aqp_#(<OY1ER@Tc+*fU2_3}>DHV4sGf`L|*f?V^d#0E~x?VMgp4)EqIL<%!<j{HYuS|K%pXVHQZu0_z>Z~HoSWS{)Gol!TLy49|Nl+o=r1Sv;;9RqUAghK?!`NvH9wpW4MU=3>GB>_KV1e7{hj_7@ZdxBI1lU$XxgI>2fK{g|<#j!h<_<FkT{-m|W(ff8l3Q5h7wI4xO%Cc0ou*GMJ$W@Ttb!^R?<dwl_3{DS`K%!ok|efOh!H}H<AK;s$>ojyPv8_F-C?pRnI3_^**R_MkN^D}>@r0J;AwTLTxXd@tdh701o^)i0Ez((+^H^R#^L@kQGypZ3Y94v3#(Q%gQcTD^GwhO*8XP2+#Wrc2!G`Y!MDEm<Xnjqa+?)<qJmmEepPQf{md{lcXnB1ei@m)-HBXxGg*pH7-Su!Y-HCjvaZ`qntp#0kc-L<#vzL<LLzr(xw(DV%+2kw(z5nqJOaHjxh^M(CFNlyi9sT;E9AqcQB#?)CNBm=Q&pb055e0b;$ri@>&W3j)%Aq~l<3)b|9QFf)@T8BddO$CFUKtx?O`KLqI8#Ns)!DhrSOwQYk*QM^!@NtlZ5%1fEa7tBg?p~0j7XzZV5Wor8k5Vp`wpbC}(Y6nM$KS3Dg|oe#yxJohv^CT?5Dtjgyw2+71eKBs8a%`f;*6muxT-lRf#I;KaJudx}zbW>cUvpwmol1FnPEg8k>O;J2kUPtrI$f(TTS-UG6w)?4jLSRGuZpgRux41_|Y@Q58i9z!~Xo5=YW@mb!XB;Z{eF6h&uCUd?LX_YebuXm0lt8dY<-dUaqYNih?w5z~@ck#c;kH;7QASD)XU$u@Z;gHPhO@oabnDim~1lEBD+>CXL&v5IVZ7ug$q*#qB@g-c#2eW^3%|no3%bbM<)Tc;AA{qXyazqE%R6nWY_a3SsOF*)>$9o{qoHB_FLOIq-^Mk{=^3H8=?&-;LAD%}zCwOgwAMD4_R9|2LU&qejdBXbEXI**Kv#3?7eN@Nf7!o`8v7u#U$B3@*6&6<lydg3VnnLHFO6QrHLpk8#%ORjE4*F*-<Ee|vWV|lIl&0!OMZKno$~*f9zHFC1%8A@EF3g9l*Y0Sh`8{VX$^an0Ed_Xs3C`{&n*7Hovm(4o<r~<2BM}#-n|+;S?}PIhpbyKi4u&HI|JAq1XlA3jB&+%PTFf@!dXa?Q&DCae3oP8}^q1j7CpUZ3kRtBAm#%%eXT0Lw21)oMQR!$(04~mWNr2!~d$$rL)%U0B!%EwTits^&1p>kC`teYQ)mpW39e1292Yni7q+=UIy+RNeSK$zBtr1(til~@45_xB?du;tQyIMPNsJP=4a2#_8W*@kdawrdWA=sG7c#u`-Sy^}vhDCV&nQNGMW}?68U-h}3oTbkd9d1D1jS}h~LoCpY?o`RrLrjed1O(WLxTOc=dPF04XH2v&<+KFCB#i9g@{@i%CcH2nLw%t2dG>cSxzZDWWH`i+Qdw8!MQE+zChDUSd+mb?tT)YtCIhzSTiP<c$1H^m7kPo!w!~AP&G3k1e}U#e_%setk>3!&Ew^Z?uggV%Izmj~4QNL0eH4g1Q`S5*p#(9wirU`~urRg;ricP2Dafmd<C{Yc<nYQ3+AtWQ#OMzW?Q7JYr7OBjaq&?By{REI*hV(jwE`0mQJq8Ch)#gj$lwBo3(JUxl+wD^+}4?eYX2qnSRoM%$nb?|hJ|y=)fj21#UT_GpOHJ<yf}h@eJk+3@=Zk|ETri<xQyw1vs;#dwX=!}8xhvtTR@NA6~oRdy@?5$XPhnof8ebl(d#pM;?|<KWDE1RiY|>DHd*nh{2L;`m}GsMxO*k=W>LcT8dFslSJml)B6h6hLY6+~Ni8+2g4Fj71F9HDvOdn${p8x6bqhNQw|^pzHCPQF4m`yR|5zf@*iE|&AQp|$QaaKaa)8#HOZh5cl8~`_BUFnU-I!m5bLK#sVQxaVB+1i10xx8ou7uK6x_e9(S6x!$sgt9vrU4E+Bd^zJ<7L_hbxKyDHNsPhq+K2!&hJPiUMB0322J&o;s8pq>nsuL%K@!L=T94F5+daB{JCDbv4<%3g&k6mVRe6$Rt!~`Ap!(f%@lLOQXNG5S)r^1y($?m&~beE2)Iq0MM9vDprC3N0;;Lpd$jDIr(Ak?RKXh}DNFdVU9x{`DhhE%!L~yw<saWeJnXm!LNbj@h^EVu@FOytL=E%39WN*V1)mQTEQlffgKw>#PY3K>+00Ubj95z>{uG7qHg(X~5F!oz85R;$CAz~W+M&a(6a~J+u3+XW5<xk=lNd=^h~b_&#RYDrmhcYkzhKg0C96uiUtnKLsjr2W1&jqJl?1t!ICa@{v0VvQ8B_EmskEm&mCdzj6OR&)K3OI;Cgo0b?Svs6{tbc=ys5P5M7@&IQ}W9wpys49x|RGNa2a}+T`QJWxKKLLyKqZ=(;Kv$>*f$sV7@xuGexH2{%gxJX#$JswjY)c+U1Rd#Ej$@){|cpUhuLZiUv@tvbj1E$OXem?5SXU=SmT_ZWC9E;_z=MAF3a$E&P0t-rUieZI~l7dk2N=4}T(XKx+FOU;<`mXO6AP0^HtA#B288m^Bv>^0&DAiRcJwL!_<0#lBkqPTsX4*@S<n4`7@h=EqR*Q8;8$_s5Jz+JM8ic3t<dbrwfU*G!rW#a~m}Rwe6*pWlz%4*6458ndQo2gDjaIRy`*hKI^-qp_ZU4fc<oSIhZI@W<flw?m&&@ciiUP=W=LwIEk77o#D}RS__*uRKjSm0TC+BExm&h4vJwI5Qywu<hOr%nZ8LOy1-kdfE6ap}~2@Q(A?!wefsOEg=(0jI4c(&z3ldaU_<=5;QZv?Rz$bew6jw7}$uilxoH*Zz&Mx>~!mA*xJMuCY|FGB_Jjms9?GOwdFHc(s+?#LWO!{D`(}I6V)@g^0XZJOV>!Dff1ZG9Y)r{suDwAqP&=s7L)T{xdo|V)B(89{*e^~&KXgjX5Bul6f|f^bbpebItf){<*&%9K;SeKglBgK<zq>~#zZ(5v~U3GLqG@|pldqo*Y@A5%O;~MjJBJzOftzNlYq8wc>v-GmjHACasc+{q{|b9-XPQNx$9xEq)3?MEAk)(Y2?!TBW38cEM`y`lX9#6lVV8il<SZcKdjxd->ri}829B78<kOprvN{634?(<F<5(dZ}o(Br=((>JxxCw2ms_jgaZg3#K41qoeVe#U>It6m^3^Pm<hwf0EY$!hX;mH0z(k6Kw-j#3Nm*9aX<(|fCmX2EJ(nhfdT;z0Tr>{?Z{hX<U=;!NUldX{Z!rYxNScY)5N8`r%#HG7R7fr(=-d`!Qwi4qOQ!Gcc%J>G4mn)%o^rO6lX~^9$uIcjg?hlZu1A-!8oyE$|4vv9Yd*Ol{KmW<(HBcaoUR9p0>MCKaPd-k&1=<B3PLq8MNX%b?w>M<;X}e=0^HfSe%kJc_ED>AFR<0t}6B>ghDqiH~H3EyA*W&Roe^CzwhMjNs6Pfb@KZCgFd5y4P$k&*iPlkAFp+M{i4$2QaLB+728*=JQDT9xx25$h{v?9(Ee1Zk9MU$QcB5}95VyseoR~=>dyTp5oL`Sr|S+y>hdEwSzGy&;4N=O8xrCOAys{$dyaR)F<Mp@7eD_bho_xflm8*ll()Mfz3gPPRw_41x%tww9mH>~#b;ggjO0xiW_{Liqq(QYosrJH`ytKy1}CIvp7}eRPS<IM&ZuLGdY7TyBk~Af$k~jhr*VqWwgL0-GFs%46S`_fL_v~*rZHU#il?+Q5zm}`Uf4MV^!PU-^bQ$P^ngUH$j!KBSF7k9bOy3+XA4NceoNX4zm?&u`*!V&(KiL2H{Z;xkmYC0B>cp5aqygUx<PT^8XE)>En8aC%F6C12FQ9{7PnsbIfUyGC;ZntVQ@u|xUXlc?F%7?XdhF`bFv|>9&%fRHu#a?+8<j1X;zNmeLh{&cncY%)>BQvbge<|n$|=N<5^p5U0HKkE=w3Zh3)k1c_u%w9KzUuRneBDtn1BI6>~nrVQ`%&uBGA9zvO2ctBPQdk~-mzpH<X4zVtkL)3t8x3IGnZ8<`;r2#c8T44{&a>MITs?YO+ki006)&oqC2=TmpdQuePy57To;b#Fly35jX@J{bfYcX+R^`rl#=D=9-BxVeEPy-<yz^VRL4wk?ygyF(wLpd5F&_F9GAYOOd|_{ETTe&IOKX*!MODYMnjli5e#x&9Lli<>*ZG6j5aa{HLP^n_q?f61r4OuaJQsfXS|S*p2MIMuU>u~kI)ngdyP9o~_z&6~sTuChh47nnt%``P$^$=s3<NCzxq4hs7ONHD$H6ytyaznpct3(mg#lNBNyHCpgI(0K`A(*#K7>T>8UE_V3Meu@mzpk7(8HLGvQ7LfCi#M43a&a0h@;wH)bT<txHg<MPr`V!c}=h)|HoFM-Hhf@dSfAY!hTVE(hK75cgmH7FD!X}nXUmDf7B1LdLTcKS?fOs+uyM0;4R=Jq<b`z$(n<yHsd`e7zm^|k2E)KgN7wV$~XK^&Bj6&~B?tUL~v7MmV?yI6H@=PiRrX3NuWs^yJ(mFZBN;Fk6$0dn86noz=Hvo$<XAxfQgJ{1Hu|NZODvLh>ufxGcQ1wU;ai#BRej93{H!ji$g0H35tYTtj3&P<U=?zysg#@j#f^iF&B>}{>YX?7sFETV|c4%kA<lP;cNiNY5GCz=`dD&E;{L>RKH1DT!IWrhum}&f0h}pHvoP$G1<qeOY!XEIq=Jj`8{iC+NXsWdn5D0nyHsC6x4ZPuOr2VL?Maz*5jWH(yss}==yEy~$Q`{t}Hu2mVt?7EYrs__aKpuj#5}MZM!pW<Zavf<;|GwFfPuJIiqQZ?lQP!!Bm7=5>g>dAudXKxf*UT8PB;Y}bu{0a&|B8fUdb>#qYSEf}Z2P}CAB(u@suaO3Z$lxJ-mlimIGQ;~DO+86r0gQy$pEeUZYxCyW=uGDu=fVlWfO026+ii13_Tde-M$>)-o{+XE&!!`ZOjV0d@x@O6|@bOpPEXR$C%vW!+l+O;ZXFj&BL!)yXWYJvhjjEnQg0vJUxO_MPuALBLNl)tp5#X>ne}dIBib@7V@HNzGm<^#X4SNZ^{33Zn3AEZCWO|<AP9cO&)Ma6H)FE)<*Z3X7RUJp+GxhENZ&f;aIF)lrwJ5DL-)LD&*BPFv85Z{fTbdoI0KveX0(YEyd!WCi-f%oEW#lmR=C`WI%$(5%4WC<QgDu>RzkF&loi_`q-}o+9)I>8|5<@Q(R?}`h49{_iEMH9jzb>ajT3j#D+-n^}Z33o=}<x1@rJh^V;bSM@OoH;Q406AuK5ti}cLvKz`mk4rbdbgeu&)AyFQaF$HE*1=d5C`ds+>xXN|ru*=-2H<bu@Qm&1EPBbvurrfq90G<8oWv2OknqwB?tDId^PhruDt3|df4q0Q|H4n#fH$ayO4)}uIa?^Psd3EOw0;H|?i{Lgsg$3YZ8Ij9-Lzg$vW6<Tat$bjeUfmddxLNluG4ZRND~z_LbbpROE+~FF>kBD{=$PlX^kY)PRR)I^42L7eTTyWUV?jc-)EiT%?N7=TyL7Chcj1ie-y<}c-n{*c96ylFPFK=84M=TVN87rnO_BB^3-LUp=`<9}`O+)MDs8%rH{R+@bT;xCfL>prQHo%&!jw>l7OrdQ*mYgq#-fYh!u$ntGy+jsT}*j5I9dpa5jVn-qptpZ&;Z^i)o3lazvxD}p@sc_Y0Qdh;X`reTowrmpbveR-p$tL1cWoUZ%FWLi*CkF!>)9JCY`vDY|S8LYE-H7L{r=&J5{UpYiKjrh%R5VNWXANNHCtMw@K#1DCV5{z#y-1>m$+m0;2sfmZdL7)~sU7*>Tff8Tb0o^#t94BTW^oI85ZQu%yL4deo@J=>+Sr0*7kb_W)yQplEH=PPB$YS^%>`4wJts-dCe2yN%s>L-quhM2+L5<aMBM-K-31>+Hb}c1jA(ymXbAieNPK?-xMi&l9;6>u#OKeZ)FVGMKcK*f0vjuZaYnoG~WXE#kq?PCz+ht!SB|@#Ag_f0z><h4S~DMP!$$X7Vd+7ec6<8VSM9fd?>fgN8iN`)$3IK2iG!Srwk&YVVB?#Oi&3HJpE+^Yqugb9xFiJa|tIqJScwK^wMDR-*5mzht?T@tb98Iz;cj8e5Pwxs(VB+$MiH$Y$p|&D^Lwcsm*>0;pqf$Q$xOq|Y;g1s%c*x`4A!sp^Q;Brm5G8&e#3UWS=qLa3Hayw{FZJ&(5#%pZ5Nr7%4w)c{u>Z=N1S#2lv|LWOxYPnt!g*_Tnvw5V%-P8Q1>?92X$)gFDb_lP}<9Zr?vQkPpFabbn1Y4|u0#EH#&H;Rgx7QnfzbJ0mM1J$$kC9f{PniTn-NxKp&jEEd&cTM9e*4)~Vk<u(BET2x`)KgA)K-ZV3IQ=miIoGj8*I4PivGj_TN{KAsU(B4|BY!8k_QaBYrRhH3W}}TCxFOyp9|58*V*z#xq~BnxOvK9#RLeC%L@&L0f#+6MElpvDAVNv`ecL(c*j`}^{Hs)YKKkVA@Kh6Yp%9f2_pajse(&cFNK~MR!@R2Af=&Qf@dGJSZAs@zCz0^*Fp9}q*z+3>Vb=7(u?3mm8HIF<S#Ls?Q75fv)YfnwYYzb>`#G*GaO<x=2DsB4RH!AMxJ2@eCO_&dw7swTM%ic51*doz;H1tfQK+pA4%B^Rg6M*vEm2{y(3Ea>71=_=D^gy?R@KqPZz<`8buW%p%`!x|i)*1(<TWWm?J|3fzg#z=N5cTTTKB$h1bA*II;wBj$CYU!@IejLcv$#-HSMZwHX3FgIk3sI{c6R8hC+)1s0v$iAM9S%G|dL;mP!o`kP=1;c2o|td2biyM%9UjTmc$T5YDGJq)+U)prOHC@_}j1#2g4*PQW!>qsE9Zv0_b)y``69%+XmiD-TSdM;+v+ge~4IfJ#q6I8C_K009Bk?QBh(dU%3|q%m@eQDzq+1F9fkAd}_8B?At1LE?r~D0pNsg4})bxdHg5jZeTDi^LewMr)XU%wGakCdq;UbQAap47BcEW6!dey;jfEOayUL76ICbhK4={1XX?35WrX_<I=i;jLLKY7RUHl*3#FYVk9Deww4h=!Gk)?AYBOh;u=|R#->!s{+oTlO`TIt6I=hy=MKyrYkQ)e55{(BcA#DweKZ0o;lixb?~IlIk8%quJ@l5`|AB;?eQqGfY97c-)OiN7AlLe>e(BJ#;J$A7@#=|{92EJu@<?XE5?3|=gdJ$Bhl~J}P|EyuZ$uqeD6RaDCw}(Dd~WjNe&+$+If)>*?kmK7JI&83d>hE!L2z!F!S7<(ReNxo&hdxzztbiYcnX>s*IZ#j?Lkf!U#P)%YB3qjg*cEtx)-kB#k2!SDqD`jI%JMbm216W7zBgI_}sd@*EvjIdV^({64B$8k1)v@QvJ4PtUibIX=tvs-=oW?H!8_-5kpO{jgPZ={UtWD%Z7VeS0VI|8PXm!aD3TwDzb_u(+!BIK-81}_nY4Iiv}?a*+efa-S(Fjg@b94Ez*)rl`3tgaCVZ-y7*J{xR-q)#ZnayXuCse-_&=ZR|UJUzfi9{2DkW>?^xn7%k@Bi#spm+=-*&HZF_D@9fFA17g7<*wXRLhI!MhTBSKF#z!SA}Rt~M}<anYh0<?etYE`5O44|bQNu)>;Y6k$$377zt0F?liHVj!zGoG1%tZ&c(+aVu?GO3cQpeK0#aw3@#VH-im0SShZbO?%<r$MHQ4^q2q3j-swq_yyn6k^lbiTPM>x7;zFGc0cmB$IT)j>Uv2@N}I<$Ed%?qFBaU=?Kb)suITjS5Kq<q$Wb;dkVq_z~eMea6_?H)zyl@$3pjd!sJ=Cfoi01*-V&u-6J2WJk)kTU&1f5eUtcZgGLcQar7~{HpZ-elaO6gxW@fWjU+3;oUbjBFu7o=B9T1VGqcyd08?aMYlb`%4UH-`BNJLn!*P&@F{3n_&lF19tQqG{#J*;k6KCd@O2#HkMjf@uY(zGxjxV8=iXc6*OHDG4&73$gSD8bSJfddY9-#_9{fOuS{<$goHz5hicwzW7Vy1b{=+gTE9Cmp68|JvZHa>~rmS{hyFxipn>|Tk{PWsU-agw@!h#dWLR1i!2hnU<ZMUIR(3Kg1sE@d*Y94gv6k*QU^q6n)m&mvR8niOQn-MCH=l?;i~L`fM{6PYwYrX>dLGAqkyT#`QbNOgodk(t=Wumrt?3~pjdlC7d)HI8s%&g|E!m8tHImp_}WU}l{;TD^qt21E;CX<9;FQ=iLxzck^#5i!b4(~vS+E<|48CqrLO^SZo=vtHi4{(gc=8e-4YxuCE%EfQ}W1~H_@UYX8~Wt*ARGz&T?nOA)rZHCw>5;4ki7d?t78wXD!rx|HUO|oFMrd}UqGeZsgV>T)uy-OrFNg7>obB>XYga<np>!ejJr;>ypi}!=Z`#9z!qlU*K1BTD2<CrtA>9c|m5Hbr1Mf2IJiIfiG0Hb2$jEQheK?5NfIY|p+gIQBd27H=p1=(^9&oh+dJtjsdHlz~kY6eG7n117*<S~y5DdkuXfaLdBKzz@}0a_-&-Ubqw%`gMr&x3$YGeO6U2B8RzQi5y$H3z?pWgD^C1C7SrkyXWP2Je|CrNNbinPR9*^HFj}NO*uNR<g!S0Ud*o@F&CDmTycV_&GcxCMk4tQ3o8#foVpe_<*HEO8ZsggR<6wz&nY{%X~`nE20p8(vlN^{w;RZhrZy1$<7A&OXywdeeb<3V%%qJz@M{Nr@(1zMfB?nSjXWxx#amqYYMeaTZutKYmhFLtq3mHC&9|k&2SS*R_K=ejYlXkXp9pVWq;kAKEtbkL37MrBk6DC&OhyQDc7GEij~w8_l+W_m`kjrIv(vJU~C`cVe2(rSCOr5*w%b`G4lof#S(?8@5M<h74ZTDd!LKsYKcyy#qK=KQ^xfb1+(*8v1vXQ6nF>vgDHCbCVKLQOh+JP2aXD?^T5c`y#TH@OsXY@Y8l-(ucdl!KUk$}RE2~9`xH}q<6JdD#Nt@?ua%zEOzq%Wc<L$+2>drr+J3~s<6Kq{W(-=$Fbt`mmSCA!^<#EoN^5&94pT-31aE(yAh;T1t-6#iK;yXim?%Rs5br8tF5({?q;Wbg{l|C(>-DLe%$q@}qvpk)r&6(XiuQTmvr4pgZs5$lXAXi_;^`*fZ1qT%k`)we+iU|bL>uqXPyo!SxfI|4>t@?2Sm1OD87(6I^jgsf)ICstJrmX@-8P49)ZF^#dKJ5ku~?`}A-y`q58Pos!**z8iWwq1rFm?_?~^K<=Ph*WMCXNYx)FUN`tdt!)@v95Nb=E}a#@+70Ks>8>9ENzXXWGkc(#2|zp4aBsc8m#C6*@xCi%@_Pjgd*Qx<zN8iz^H>ZlzKCA%cldxItAP=*}yL$o4h(XN$!<i&9z**18>-c^=D7UFgS)<;2P8W<SeEpOBPD~f-`7jk>@{47PF{BK(r;>W&%SrnY<+HEe6&tbFhZJw{wZKOvaWowm(q9?-9t6>hpPpu{7xY?2}r-`rSdDb%rafMrql`*AWX|cUYcZpra9Z=rEP1%N<wQTDShr2|?%LK|BxQVk%mk7h8>yK}JJ@SBP_a2h0-I5glbU`2%uVvLp$gM~gcIt~Qv<4O|EGdh6egf_|+XU0_HUl;!Jf_^ovQ?`0GG9eeWd&Ubv*#B83k2oeaOsB>#tf3umzG$X**uSZV!52?UR$!Hvb$pP<?Aoa#51HCPD_9h!|N*60cAz90HI@Py3)I`pzI`zaiuT)Bs;!&uN|ZHha>5uO>*8A3)ir(Ib1DxY;CA!kBb!FMk@iR2u>q4ix>T#Thq~ndV!Ak@8E<WiWvSn>lPi2&aM0pHxq04e&RTWmPkKnK`mteJ*MzbMV+=Z`2qflJNk1urC|aLk2fkX3CVn64>t}3+P2rdb))Z{AfsXt|Mr|LUIyk6SWAA`^tKyRJqJ5pWL(_w#+ZD0`{1^pRc*O*9yJ7YDIUi(S9J^<+Q~zfUsBz60M}6-^Sv4Lt*_<eI?rLNTe@Q8+|<f{5Dr8d>$(f^q(9U2FM`YJHm5z3aCB(qIK%}W^!qMw!YpeV!1jI!jLhD|Hr^WvS?B~@2?X}cs>ccUT+GMYO6S@pitF2tJ$$D?S=Sj`{>FE<yg4@!nF-=DC(&d^0K^qR5xkw}t88k#s_;E2dda{$V6D=^)S)cU|3zg9TO|qSB4O*RhJ%X7vg2xqrHJw-zA2@hyp<#b!Dw7HDvbKkim`j;xMMnRC<3E=#Wjd$Xy8E_9$c_AF<~gdPI&8k#;%1aMweK{P6}r5Lk;I;Q;;c>Ln@)SH$%E=iG+y|m9m=y00m_xE@m9InmIx|Fs7QE1Hoo79zy6ndO7UOXq2ywRJBx1g!CDJByPxtn1K#Fya&~Sgo~`n4)Fp(`uwfZ0XAKAF@$#cM(lb9m;Hng2W0p5Ttu_}y<3}vmB7rtpd@LIZYz0Epv(m*`oMSTRuaxR%Q~DGdq<*wd+9>`H0t%uys1~08urZ(2rCpBUup#UDS(Y}$iLufScJNO0Mii#tp1624DD<?<0bcwTr|3K8IiXXfP((IXyL#Z6ktOiKT$MhZq16|dI68dGAenJ$KxCEY!Zh!gw}R|utBTk{=f{7G+(aw8fptXG!K9dF0eN8pkd?Ct~k~ly1v57PHTYlt}qP)1;pZH8SWM=*z|5;_$^%kao<{77(U_zus3&wcQw;3kh=GT@Z)h+0@66yHdwfxq|H8H5RWlhkE!w3NrU>hC|4Px90bPAi9o9!@$2d;CYpo`GgJSZJ2cddTWlfX*rfV6!gb=b1TMCCmpuB&c9~itm4}3v$|fp`*v9M=bJMoP8swW*K>*P@skp%%E1ktCUG>q<>+h*UUEnRe0G>YuXb-k-CH!4k!kB@7g4%d(esdfM$6`8#AOcD8H-sZ<)t#|=LLK2a7h@9bY^8IZdRiKBR=@99<Yw%VKyRUf9vA15i1(%ulNma@I_1Sa5H8ws+1qS<Wki2oP9BGL0i8HD5@X>UG^O~yDh$swSP9<l7g)<W-1Z%C36gAPls5MX<>IOIjU~`xyz(39qKO;#he_vJ%a*i#Y9Ql^Fi36#p@tL+gMN^rb&vV6y+}qE8WjPG=s3}|Ggv_#mvD3_?aDz?+sKcq%pA?C<a6q`2k$#$h%q7l4Kvsn^FR8pT`nJ;I_0ItVWYQSwW8N=c2${x@m(2p*ZM_<svUN=u))eB&bV+HV0P8Dt8MgR9oi*Eae?)nwF+IvrR)oZw)1qWyA$E6UI!M0@yF+J9{84;%J^=83=dWcYb{o{m<YVi8Xo{)=1+}E>Gin&k$9qJuZB2?%e@0hHhXtY+yln~Nn>8kw#Tq6go#BqdazD<EOtP=E*?BB`?by})_nI0dPI;Rq|TU-TnY%h*ai=;t2-CoI(1uRiM?r?2?~P%t$^u7vp}jRg<}-+!|4KkV6pQ`1w2>r3z3)9)_Bevy4ep;-eqc_6=zFk`VX7fmKOx#i-C1jf~xl09r6(ed7Hx@MtyYyYSZD*RqHd-$gMxeS5S<D<gf2HeeBdqp$C~WeK4#ofBY;#7P<Gx=OH(~X4!pihmbB5)%Y@In_lAQ8D*ME3Wg*gBB8o6plti^?PMY=@z1sN<<HudwZTiFP{bi=psOFrQ6lR6vE)htvVYLhG448Pfrp9psU)0rX>R)zbactvr1n!Qva%xX{Lxdl93Qh1crynd&u+!TYhE&N41QK00p62PpN$`87fiZZYF6SA<-lcd+-@9lmhg;a_9gVu4Y=K*LC_@zt(W<$SRxmaLWT+20X7O*_0tl&Z)jZkE>{*}y~Lnu+lqCWR~XJRqul>JlgSC!ifaQ1S-Xu*4t5_LxV-lT;fT>`-~S|$jU>;())7ECB?dMKf-mEP%&EkA7=XmF^GoH_Neh(ihqR&>$OLUfoK}nv0NM%t&v(I4WPTKKKLz^>qKvewn!NX0aF@qjqA(=&);;m!8M62Rm46Jtpfl<>cF5IGWQg#7cyvT**@vrWq;V6^auyMPrY;Y|pCAoncDxT5Dk1M!{*N3wnTBG8Q;}+5t6-uc+Y!M(j3uPmfD7Md?4-$XDqb;d*_B%%zDmYuJs34`I(F;y+mR4?k&TtX{=%3_r9^Mur!Z*EuxE<KT?<Vyh&pudew^GpfsXXfApr3M+VTzPUGBb;WU|=7?-X}Aa>SGW5%+1s5HUx{2voU}XIMwue?sQgR6lB6hz$IJ(*nA0@@GCDVf2=S3`-(#O2uSs^y%6^hN*I93MGFsC!jh)fDjfvl%r#4l=H?CDT5+jxAUJ<V<y;dj5y3VW`Guy?i#@*rUgh~xunL~tSFyBl?Cg6cyB7PuH3Ogt~HYB*}9<}%p==$T*`fzxncn{?d)xY`YN@spx?ESvP`IfC`YQ>%WQPqLTWUgfLGc3eiizxD+>8|uqc5N_9k{>GE1I^h2c2FY|q?n)?V?8H<ervA*&R$-(2ofajSXim|==FHO^S17n0M&Ps`wG@dL)opJdYS#N_HkPjalpIFoRrV&|MdXNhh|o(b=WUWtisQ-kDLh)<n%gM=HOBwsYSW}aPw9S855*mcd&qSZrDc{~CM0#7953Ar<Dv-d*lEncLISPzjnvj#Ft<3eFg#2ShF2_7VyBCHZo*o17r$3h;a!S=IU1kd6Xwt{v7TSB{uh^PGst~*L&6$0a-W-1GI!2SV35Rsp71j3spSSAH;O^l6FQcVwX&8U0{7Cvq`vKgGh&a%O#Eb#1hh(m`}pv<$gUB+34*c>V!29BcAVXU0AVe7525#a2qy4caDtKiVJQ+PVUKpHSi=dGkcGHe!dH~bio&G#i+MD^XKh~QNcG1e$V)K6D>h(Nz}auWNu58*$=ZT&ZXR{Sr~wfsM*$u)s?e{G^+Cw$h5mxqF$GRt_4!OIS|PKni-OkOrFfrT_Q0lJz%96r#FsM`1>9YzR;fC3s3!r*~ivE%)&#J)#qx&f6p)Pr;<rDt6;DaBLrf33((n|4NeOIor<-0=WkYz2NVdI8G;)Bz86{JFgzTn(jRi{h+EoAPQ&v!ls}$G_M5o+oQ%HKtvoYL-*oheOD^(*OpDKt6;fkT3!U7Eq9Z2OBVCIG|$Ua^ZFN2^)0qVM2qY`C}q+?*$+kpn(i1;9!wV5XPI$Eh9tNk-qi^e|q<P{_YgM8J}ND?>S|^yOjK1&KM~-KaLIIvrpRY@Z)=PvNwf2U-y*G^n1?t`cXJpc0X;-&m1SEvLpAuIGK9%mJT^me+?UUH}|BH-ye2U?r!ckzd6F@b}D7l_#b^jj`L|ded$of*by?z2dA^7v#CFRkelIq{C-N?sdGbqDgC|sb$rfEp`0I~^ls_zzRhwn-S)WeVeALrM}IsQPRI<u=SMi<^Xc<3{MbDoep7cj8ScmE{GLjFuVGUOf3oC`5=v)C{o%`&?A<X+U*~VGziD)mq2#Ckc)B=yK5d39VPyL34Pj5(@cUs)f8YI0n_+wZ%a1Znb}A#BF6006haBfJT?pfIjWo)vrYWN8qU16%n8nDNPq@AO9`)%aQ%K{|_<o{dv!LYnw4-$0UQuD8!aHVv5TmnTqz&Kmf3qbO7Y-ISG_V_XzsMTo)7KOkE_h}FB75H!aN)oci6o?QSCQQ%)mm$<?_VS$b(XZ6Y9|r}*$eV3=SPd^jDfS|#EW#U5cbCxDkd@$=PCV3W)@PL@_ea9)y?3nXS31N4`>0-$E2qO1czbX3QYl8qJ{K0;T2+q-cZ10Las$x++xweQeh#0dW_Rz!T<{e$pOz>^Mo@_5kOcp?8mnhP5oj(1?HvjR7#%UgT;a;e7dwR4k=ui;6T9vf#sfb|EDwbpn`*?^+Na}rK6W&zI+o(iudG#hYT3F?Kh`lVlxmXAtbfd$_xPNW0G7TP1J(_En^*|()b@F4+^h8aG-)oxL`tJVg3YykR^jd@$DQ)CM4}ffd>KI5^O9u8`w?AsE~Z{fQ7_kO`41tEEYbSkXqMOqiO<yfnplaF}tvms7aoGe{75|i4IT|xi0MlV`EWrr1%aWVsx1Bbqc~#F(1Q@+l(Q@h7I4LJ+Grb89PLbT_P7H7m|E%of^4pXvNv@Z7hdO<97^evWxP6#}qZ;bIhNHOx1BAZ#P9sodnypZCk~t5U3?8j0)o%iCRhY$<&gFQ6mwnkwsaOQsQOGXtb-H(d}OaIPGF9u}_AY3Q%5*TuC8}RT7CxqY;c+tD|Fo7pv8lHdSJ@X{F7MHk}nwLv2-1e1I~|H4)QC0gmSJ<50-C&}U;eA&yRIR4Ik1Qixilid0dy!qK9uaA>GeRaMn)TMP!8+Q%o;@tG*bQ6f2Yj8v6GI}+{sWOm~N@>qCS9*hnNjE7Z&1%rk2P*tVq7@N?w3Zh=DhS0-_>_%nd*9dC0NL5X(6Ic|C(!@p@YuczPiRI#k+o*vyRAL}ka-BBX&IIB^2np%anL5>Gbvg^Om`;dDtsoH`R$?1+QPNlssMV21WJ49S7t72lYK0gEwd%zO2j77*3*z=FB{mwBI&IXss2f+oz*^rdQNi#uZ0B07M0TP_AB9cg!O^gV#^R~+3dV#ht6i<sDykqZ_T!<B=Jc@HOcoj|P+X|xa-jh@%|3mfm|@mSzw88sw0s2(eoZJoQi=)7g&&559iW5|D!@2wkZ!aiD<87Rlf@D!U-j&Uhs2@bVT`S&tw^$Nfo-N?&y0!KD5D7(wbsb(Xk_MMWEbb65<2Rx0s`ryWV;KKNk=(c%*TZZQ9q4}?x=kso=lc}Eq<$HH0H}*I~M=3p0Gja!9lgG9TekuboFTV=Om5Igb5L;P)DXL$d!ypMun~;v1W@h<Z*CB@8c5!(($3$SJxx7VOJIKRGrAa<#Z~B)H<(+^gYK|I`~{=T-oB-$~6pGKH<k^0X`U<YTr6e%~W?Gky^q>qvsOrr<3eq(T%3k#1{?|nNv|>GZ#w2$l9PR&qU!$lTez8!a<oR5H}9Cc%s;%a7-1n&EqsH*`Sz*DG*Y<WW!n~iU;K(!pLYhtx082BN{W_WD3{FCSyk#s!Cinxr)NlQFLM+YMJtr2NijVwcI_Xis8|eZp%lsj_nY^Y{d#^AAIs%!}z;AAOO^kpU`(PZPybOIkhVyc<!5}<@j4R`b&S!Bn|vJVmUUWY8VmgG9s44@yTR5RBB_b$)&<Wb;zqB<r6oIV_;@ux9t`kQfr!+WWn{6W;ea{md>YZF0nyXQZrK_Qq|bCMp=Z^jl@9Y)4bNtd!&u2EmbSEDDSxRBDJ;-P>r3aBvfq1DJK8}Q2-<)k&34>nK;csK$IWEql{MyQUt_gN`go#gABn05I`US000mW1hIL}epvO74B@uvtR3^2*qLu3c~E6MP2^|{!k5*aeBBt{@-EWs%0SwCj6$0U)Me9AQx7VQQw#FK;`8jY;;7J=cn_*l(rzP7FO<Ng7Sa^+FpN&fHE-poRP2cL#iAE=atX9;G%B-5x?hvI%(Ek1ywzKKLA~cg<BR<-|D9R%83qlCoZ+nS+LjO6JYjjj$Jn-Wa06nEdI!2hL?}19BGF@^)Temc(XwlZ=nA!iH3vD{Vpn5mTb~u<Te?B??iDzypk(et6-$rYPV+AEpxEffN#xzEa9I0XZ)DK{lk7&vMr6EtZTEpFkv(|%%Qj(xnsOHg#!>LP(W~&C(#?zjtUa=3ql(VGx<${uB|waLytaQ4pTN|(@)bXn_Y47pU#>)nZHod>y+?1H#ZE*8j_~)&?7<q4`1JKsGSX*=7}Bh}8Z*UeeJJkjLW0IjWpebNRk_&Y;}G=v3K|CrJo;t*`+dUU5&-qukR{+o-XcVU>xa<-+Tu7{Bme1QZA$+B;3tX$wum&I7zRU(<D&STc?&>@<)qE0iy(*kl-E~1{b@%aCJy350fONGov<;J+%rN|xmxbg+<|>4gmyDI^HCl~JohX;kUMeRU;6WRsBgIyin?BSm=WE`AI(#&rTxMY8&Sc3!Tbu0bP-958*-mqW|uxVsaIFLZYd&Xr~qS#8($0kgso-&A`q^YtmDAYS;5a!jGPe+T2?qZRgBwR-Y+fJQ2q7t8)vx4^pkZ+&C@G}pN4ZTD4{&Zumb3TyxKNNWS+UCUryJ?KRwbn+NWFEkZ?QH{A_5#w9t@ctboLmK^ZT-(~)N=@qH5>sn~4HNI2XlDO}Mbt~7Bjmol6c#9VG~GN@~`BvIwaqHmZLF{j+I+Q3@F8SzilVxhAq@dqhvYQIaxU{q%N2xwm3bx1`mYA@QPkiAdbVk3?ByvVT7_&ygBY0@YlP?p@bsE^PF=5md-f24c(Y0-3GMP%kcW&U_+t4xhk{hFpbi*f_yV6=?w99%(t!V8~UGYnpixkGa%0RRZ()5ru(p1(q-j%xo8cb&OVqe{4S<Dc_}AoC^bB6RLsW-15oM-EtRqPoYqd1$biR#wE-X`YoJ*)wO6YVe?Ss&x;`1A1}KRuDO_0d9PRtVxs^zEh_JpI&uTwj8EC+c*$tErZ-JtrRYkw0s8DP3hj0^wr@$@<}x1IZ$NSN7o1i1x4DukXT_HHTfTSuOp8vJ|Gc8!n;g`k&Mr0G%{!x5tqo^r+@<Vjb!Wnn=TvLt1~3#`?w7TZ2J{*%5`{-x(0rWB}=)n4}#ss^Z=|W)A@i=G-5Zcfqv8%-dJ3rt8JbKTBG~ddbU4r{_L;UiFjTu<PCd~GleCiekt@O(RPeE8xm~hLW%4O!1UFgBc+uJo?@p(hirgDCU-F#c%6{%Upb+&92d3`sDA`a2U)ZrR6-yiW>5P~jt_u40Lt)W!N|1BiUPm%uf?q$p#zubJviu<&`ThZA1z}{I%>Gx8CI1In~3N2S;N?KIjtg@YT8=wat^2PDE?`^X%+A#CFL5=y(A#OF^>cNOv;7N>OnZvmB<gk_vn#~ga23w^@If+b_I}?{j(drm%n*`KFQS|u1Q6w-|J`%wXs07qMDyw$>{s;e8`V~MzYO~Xhnrm1VIhmQcwr4dAZg4bc}ICI+?A@?rCl%gmbzVfCQU(j5NZLep4W>iL+qJ%|hJ-gd$7if|{+thQCHr*ip0YUKtoXiSQ_f3Uh*$w7K-rBx<{gDb`AqvU9<|@5@&oW21(EgZxCc><zXu2FeRLR-<s=S?7y%>fJgQEuV!P-Y_h)RjjQzTw)~W@yIP{3emI|v#)M97ps<ELyKpM_$uU?Lng^#y^xxPpNMiMNNQ}GtPmlIt-pgs<haKvg+Cflp7s`JqN=~8(K$4y5DeNqSOU#`zv;sPwWGylO!V~Ic5?sCcqQJFZZ8b%#Y}^OHOAg)E@2=J-Qmzn>t+k~A>OOcyDyYbx4Ulz288|~$E@)eRKSxS4}d{TUUwp4D4iuVxdX5b72I8+!5rNIf}M4Pp0tbZMmjWmS(}>1Mg2<%U6Bn^x>E=qIk4@^QSTo42FL*0IQf-JbJy}VmAOO(^^!zwYN{R8TnhAq!WuR|OXEYWNvDyrKmbI}=bur_jZ!`pHQB*=7(9ttC5y~C&%{Y8+bmF5%PqgjnMv+Z&i#9~5S#xHMI>3KNixBdjl6>Z9$Z}c;DAY)G0vFQ^@BzoV_@H4v@$;)16s|}AQ>vdgc*Ui_w4}tSZ;n%inIfJi_tlN`_<U5jGRXLbcICGWZ8w8x6grL4NXVh%TPVQj?s&xS%2#RVvWNC2@8z-*`s;_f8i!y!rw5w_lhMAJIO?*qL7W^$i)a3q@!QW^hK9S14|8n%AXsx&_F818KK_y3JKR3bjC>oc!3RkpD~*48FdZ%7FZdyFF!1-Y!7Ks6%~sv8}s+wPVCq{JP$Z2tQA$@I0r*$;;~uavhERB0kI`er<48Oq9D%i3G)>>@oU4Iv>6}^#>s~E*mB9x%_0ZRq<dSl6q6+s(ss(dZSaTZx5vxCNeBVbErd~*g&?GL{IbzSSx6mJAl3FmWen?tr451O*fXGg-kFx{Xtwuj$rE`^t=V*le0q`w;cPEsQX;Jz4Zwv34Kn%F_+TX%vu49UaE13kf@e9@esY7vEX^9e$sHoiOvG9;!{O!0aFZaVny(X@3K*`!8BBNC^ny^JbBr`>*I5UK2gWXjY}*!)-bZKps*%x)4tA8D!*jV5Jpx#Gk<+eQUrr<i9$xMOEG1_^{MMF!<^UUGh;u%USWKYihH|B*R&#;<jSf%0*vR<D6?n2NVvPS(e<q+R6R9lt1?v@q3%o}?VDNY9B(U~Z7DD%KmOpRSu^iyAtt3TpheHsBf)36j#A}*kdD$f*()|efim)exd<UG->hjnLSHm{XdBA)I=v?l$1h$xcZQ#uH<)Z9eOl2S{333pCfnYY`A`JnZ0tsy3N`1&d@wJ1lY%9lw=@E=E7n`bW7X-A49g1<PW09axDf5mzT2eSU`Ua2+s#|AJgBs+69+Q*<5u;{I=1L8MPgF-@)(E-{p%I>%2`19CXYZfO>wXe5+y}k4WAub9zHuj;B_x_Ezdq?%{_S;kU=>|3o7;06hx*dXJK86j<*`)t+%QI22h-dUI-3nfq#EWccZG6UK2gAgWgW!w96F_b3&Typy()9W{9<~Z38^#_avY?|$LVgIM;t@I(s?6w^Fu@Mbh$*l`K(GJ*vEb@rSQfKR5I7v#V>-JPx&SfBC4PoC(iUfFj78CD*XgFvEHu81sSx!{2;4cmyOCX9TYud`e7#S2Wkd*I29kgK#B!A9!xrE*)oXb^^yWnaAfd!ny+7uakMouv?wNik+ie(bp1J*2ug{_FPw+6<2}qv;dB$r8cRN-X!2}!XARodq_}DsGT@VtwHT)<16b}vM_aJcfHhMf_akK&4=BY|e!5_lG!IJ%RW@@UsW2+>y(g=uf>*0o4-+NaYVgB|7o{_Tx&rN3vR#grCjJm)K|TuJ>S)$<N3l23Xt66(FB!eHLWKl$T83y$)k7m4FP%?09$h>ZrAgRVfYjol&b76DH6@CKru_axA3h%5XH${5HuE8k<`|NE86x3v5q7wxHwyU6d6S?N7(oUl5F%)jKtYn7Ud)IbrQk2qqv8YqLiO?gQS{1O#DA~ch$J)=9-}ji{0Q`1lJ_WE@#|<{#hwoqc9zpMyiU93jD-O*VBi4hsOiRi{h%<kBK@Q+?AN0J(+C*EyGA?m3UR~@I4$D|G-3%~2zB|E6fQ$H97+KbhSERfOD=ZxQOAf(l;f>CU`uF?AUGbWHs|SyxMQ?+2GyVzN7gGO{i}wZ_+t0@;V}AmLT}Mb6l#)OGPh$>L@pGnpww2RcX$iNMm0NdKuv@bPZm|R1}r`yyie==FG$_Tr+ZQGFA7NB0Eh#*4KobO_WZ6D5*Nw%rfuYU?{SO<KazdJepF*e9^n8zLeI@j$a2M>0LC#6hifb)+k#_!u<al4QPM@R5F|U|a=|7~T!{diH2(HAfb$|<9W5j`Yw&?UGq0v1<E^aM#wR4M@&yb`&n#98D_y*j+13k^@}%XVBw&J9YhiD@3Yy)n8V<Sc3?zQ5Eay5b^R92`LdN(M_ob>nPjX0Af;HqdGGl$E+G_AS5Niz;%C+A{!O<@tPdPQG!2A`#3SNsVD*4N!LIT?ko>2ym9d<#ZLCIUryr3ma50*u9(S%wL2BTG(i^=?Xz`TYD9`v6Y!^-VfSOQU~S!OW&iIK_uB#sU6DTO~_B#8JmZt*(chs&glPjpcj`T%o!^Z>Mv%F}S@;Y#G!UqZ#LeX%>iDeEr%ZUI0N1ABaDR6UdqfTSn$JR+pisBo0m?)Uv~K(_$Z!Lmorim*%TH@Zg1di9A<WU&VhNMs`YJn%&BRQR+GzH$&8YZMyOM!T>oHwdgJhF9})gUAB+os@v$>^+24y6M=!QpA$|jNB)T*2RF3*`wUTpYn|*a~{GS*aV-*?dIeyT5~|cV49Du&^#pU15{XYY(ouDV`GWNRP@zU%Lf~32@HI?!}Q-!=G4@yM{6(c)<eREl$Td=51RB|c;fi!dsko=?+?f`G*i1O4uuB5NEsg+${fFZMU3S+p9HKC1N}XHZ8v$LozVCyTmTxzbTr-6nPswY-q~4b@5_W&H}3Y@yMoQDvJ$JDnXfuTJ=czXokjj}1feZ_L&+o*O|BOr@nG4q$F$w^hyBMvmi^E>UpWx$_ybWZZ}uE4(92bSW@Oj^HR`_H>|{M$al{YdQ)-qZVm*3^gWqrs<l4gtik#khM^p{=F;Uzo*k0g$;8Kd#ya_V7))yVZ?>0w95ktK)qRS@dFNn;Hr(q>I4&CrA@w~}I=SYa9wiutL9L54kf6rm^ekclaGqq2_05^bPpV63W2)E=hl8vKA7PB$yvnG4a;<DXJ(Y5nIYYh@phBO4T^v_RBxFJ$8E0A{*_=wC_pens}RU+Hza-PU00if_kPZC)m$Qf%%$mDNTP=Ut9XBsb=09foQ!sxI*OhA%I?mSSonhd^=CS~kob2)px+7_FR<y>U-gI-xS@M-cKaCd(~b&B2XY*z$HXEPI+F}8;CBQl1*@?*PrNYUC#PrxS~1i1wJuR|58M{GduGKZ&&0B<xpwbTKNJ$pkHL_mfn-Q&;LZ0<&*hJC~Xe~~CeIx#$^GJWM-Ai|*)U|EP4&kcw`7$qWTqHJIQR6ZWw=`tpRVk82aYYm`E16cf1jS|?8*wYi^N&y4oux`|f<{4`xRk)B@^Xmm^D@&;I!L^ji+psJD8q;_DSnaB&VcVyom~KN9?#+U{&(ls(xVsI&3f)0Mr*m|L&N&3vGG%Yt1ovkBwV8B$p$9q;XJg}fUa)2s`jQ@F<yqzvzwPbR?e&JdJ4!5a^WVG&>Jyseez_*hFv5P<IiO|UoCYS(X>TPG4~jWAAbeNU@GLMR$O3)ZU;$`0D(Jr;vj3<MEJI<vm_R|YIVn4h$q0JEV5*W_;-+-mxH8{Ebh)0?M|SzaW@1MXq)qVyfSYC}RsP<q87a@5YdK^f2hU?s*q4d8eD;>gSY!&yO&2f})3b)~5X(z1B31rZlO;=FUQSLDL3XdrR7|fDNtx^d?TLlIyP^`_nBtud2UVBCXRk>L2=7b;431FMA>MMOJz4*awR8615l!TrhrZ@#Uf<{#p)y^b6tDUK@&Hh%pKWXZezPvF3nRgul3ZKWvwh;Ys{aJ=5U}(OH>v@ON^_K@-Dp%k_Qon-igB6<p#nwu6Ap0g&uWOo8DJ+~j+~z#!fxxdh<3v$zcVW`gh1TLnUNROdsR{eUSqw6YM2bI4POk-mHKE!;HTU^kT1>OkWDZECqp#9Q<z63T{=Asdf_l+=XmD8@K6M%PK1&hee#}aD(Q9mAcL(z=Ip-NH}%#8x+VJb1noQfxKtC_a^uape{a|{ps0=Zcgl(Y0$zUo7^aWVp4haX=qy~H7Alzx-cHfqOmTkDrY8vW>QbAI2{>Q!ZDbj(_hx;;^W!OTfeG7o7Gy;n38kbVy!)Y&W=cMk41$99BT0m~{<Ii31^|@8uQA2d0YaxxIJNv9B4nPZAiV-1rGvhbi-86V2d@wz9Sk1tDHF1T#c&Jyi{c%BakD^c0yBv`T=_5&s-rO=7Q{1^1%)&NGCz7oTJCFDb;ExeGxcc#paHBt*qL~V+jS77+_7zaM#AAxyn(c67&=B*$Ub#lAf9+yEsbX=jWT8;ZoTTVZk>t32zhR%=vy9^^LNg#?Swg3hQ%oibDn`{Bg^11fCB$*2aOe@SL6+$hpq=7Z?1uxaU?9Mg|L1E5OBgYDpEx3loLZp2?!>ifV%KB=pA~~-uv@)$w;`8=-Ty1-V=pJSCKmk$F{y1Vq6?Br@qeG5tA%U4RopQ&KmH(Yi8fbl#t{km~`_{P+nt4mfSFO7T6-Aoj&!HWJ;Hmq-zl4wI}BQNxLwNhQ65x@R~v&$X)|mu?^L^Tz^jXDb5Tqa25&*dSB~hNA?~q3@T0-{9+!PL?D;B!7}u7gnJSsKGlUcv{n1JU;TNltt|{DKT*351?6g5Cf)M_D{D>;foX!sTt3Pg$SqYpQd-*L5<4J$Y0dS0bN|cs4<QuzUA#lCF9bF%Z`5&AQ7LtqSdrcCs%EeZzx=Kpxct>16dJR(!H7$1sH_nK(#k&7^<JNltRQg04~rv)>@QqvtG?!c{NH2VjL|4niTMqKdb?xJe)}#SxwP9r*GW%Y(N%;Rg-jMjQ~Q~}0rB6<mKLZvK~&DHbBIy0pZy|ttnk6@w#qyrc$P2hSqwm-2v_qu95TdPXHysyME_5|o_}XL57Liko@%bc=%odt4CErEoEK;^7Gz+n`c^4N+X6{3DmaDGW-iiS)D0k8(8R_a7JBZQWHA;}_;VEyBI3$VK(IV<ezIijblx3u(Sa+iK)N1}k9AE8GX%d<>M_`NMV1rZJbmsl3>2w#Fd}G?abkl!)g*9e1Yb}nEP$3psrGeaL>4q`8X=-(hldJ7N1L3Jmn5%{!x^o7NARU6hUmtNUyCJP$%{Abc+ndT{m8>yD<vs+-DPF<l7$~13C$rOv871^_vWZ#fcY}IC3&bF(@=mz>&0X6KWk~v=a$UkmC}w^Ma%jlzr)=vagHAbMU_}l)2~+Gg2<pM09%?&4J{H%GIDp*!dl1aD=jzXOnOJOgI16aiV6mB>2bI?k2{9;L*H!%QaMgKRGOgCwm$|5mg#e2PDgwJHi54EU}i_7v~@1Kzn_N;4;E0m6nnsiY~OvgXikRdkR~WCJGawX`wVS@eI*slIg%uwW>Gk7|53Qjozz)dr+aj39(+Dd(FbN1+M9W?h9*#HV6G61ymCs@O5A%RT|)!`gov9=bBJwG0TG6G^~MQYRvvg2Vk9V!`-jwLKtf>YkjJBhv)0lOqXEK6lxdLXl;lhm=6{zlsy{U)TIaCi2+}uaP==nfWb)AW>JVj0qPoV0G!nz<I8m|!Xb>8m3htwoe|uQqF~#)>BZuZ_URvnh?aCgj{^?w&CTyYWn3y^94kcu;F=C*aYd|InTE-WFnIol5;X~%w>19D3(jMm0{Xg6c>yQDK2iZWUN=Xzhm4VRUEv1$X?8px#Duj;GxGQzxe#jc4M=dhCTGvgp=$nr4cA|zVI>C4EFxx;k#|W8G*4~_bLu;x%)WCW>y8$2n`!NH$lT?|#hzl$<8A2fBf+LArP(cIGx4aQ6$lp;LZ9G$<rnOHNNT{C5q>M6T^1Zfek(Dm7hf>HGJ08IPO+ffwMxZ!EA%u-jca%LJ(6rty{2}loRMPj5FSlZ+_za~+gk>p=vL|x-H0`mwGM^u!28{qHLm`~LQ4Jh$o0Sa4H0#(vS*P40AS1ey{s3!#pOt=SwB|=a_S5Rn#pqyGA+4{ZtJp@iH#HX1BT@xIW8A&+*U>R8wVP{DP4)>{NMwP&&;hDM+0H8ss{xEggE%F~E6USM`N(BLzV>ilDY9#E-*Gp1z0Wrq5{agcIt{^mIy|lb!V~oz58}_CKAgz}46mI9Q|Zv%)eqUS=qGKyP)3X%!WbAzyI*io#Q+Ot87t2*k!u3@{5RlWAdQq}(k>d)NrnS4iTQ*AbasoRw^esr^gMGlKWt6RsMkbdRJ9M@#|{yi3=Bz+mA;K6D!hS37<BM7;Ijb21FtADu8%CLG!j?kX#f~VW@Kd-<p>o2YnjXb<E3t)A}tx6upkYt@A(5lP>`E*2p6hi0#O8?^F*aebYW6Avi5uO#&@_x86%X3Dyk$-`aD7(+BHh&k*^nPU4+_K47EL{kpvIVO>}=X`H2}^6!b17g@tAxE%cf1GgrlfEmrM}s(}-OHB{NPTKV$+DAGPzKG01-+}-_vc=^lz22MF27d&!HunYp;1-)}AQh?}mnw68BBP4$3Fbfmmo4aQ^MG|<v^f|WJ_X;C!5dnULIw?QVXT!wBu1C9?x(R0iW*Pkm3R%OT37xv%0Vu*)OZNCbT-hx%CJe+rm_z96(O|y{I|j0I9K&Cm$~tL&oBF?xNMSF01xJ3RT)_G6WOt@<DIAm94qFKFl)AG_tvdsD^xkH}3Q4AunujWlp(9=P3_21cB&_2Kz~_QiNgxLJCL(0TjZEmWkvK%dx;?W<#U4KDA5LUL8fJhy{9{@V@seeoOy})~*w6*ACWE*hI>?id%6kA4QSnwwFlpZdiK$UBsB83t&VIx}Y9}5`)0Y(%ma<pq)m$a+c%+MSWCifUxo-M@LOH-faoYmAE;<c)(zRb0V2%n4>E>z<4$WCk+s9eOQO&fJH2ZxN`%OPTMzq^sB1b%?@Q!0anwd`K&QL5=(R44|{TU*d20{e^d)AWNzZB*F9ms)T;g|Yl-Ct9k@vxg0CQf|p@Xia|qK_zBYT|t<K5ixBwzo9n-9GDUo94)_6;&jh!0UUk*vfN0iBNcc5+<xg4RHBs$~7x*m_N{)g(ab1a%c_taF(#5G2800V-Zaz!x?E?uRLGDMv-zeGO+1pyhta4IlVGsr%=NAD6pmc_qm&k98+Rk=i-jy-@4~iDm7rA-VH4&MJ_v3W7EU#%;Nabt<DnB$w5G5@ezJfWpL3_yRh=*Tg2N$pVDP)BZNkDHTxXfO{C<Jqt)HRoe-5_U?B4R-{TkBNv#s=paGle8L}m!Z|S^1{CSvGX9y%*{r6yMO5w2ZZh@CJ!AazVTd+7l)Xn=JS19)O&rqxqmgf8I3HP|Y*6QxV`wE0hlz@)R`LV@uj=u$<WeyPu3{>W{ag1Sh`5`JCNzC&X@V&plYjkx(I3S5orSmH*yGU>bZIAZzX`z70al@wxzE5Z8RD?gV!tkX<U)}b4CJ5_*-N=OsMQ`)EOM2L|wz)*<7C;illd&1(Bxt3Pk01H$R0tPuR{>t(=*Uj89(GP*z#wi{lq0qpkXC^7|9AD50P058<qecKYW~|rm)oYDJ>!WQ1DNi$dtx(IZTPe4K@K0LS-F9Y{u;a>Ql)di#GT3EpZWYh;`ZSG8M-#Py2XYWSw2o!d;39Id5&y^e2In*z#zgLuz~*?Smb2#P54`P_qFbVcvr-8M`|0+jDPrWP}S(X1lBWV046jj?EV`5lVDAsR-hg<p+Ju2L4W3h_b*2Q6bV@lMPgKP4kvnO{!$!Zjxu&{uy~|%w*XZkLA#AN4uMl(-e)@SX?mb4Ko~ePjp|PFe~GkG3BtKmcXjWvyIbcHVV5paQA@1`0m}Uorb#%Y9IrSV(6Kmj^dc2w5J@~Z_jTW$zy1|sIot9QEIV?e(1{6P&9|W^=G5OJEZB@RV%jgbK&SS96cf#Oe4OiJjhnsH8`VE>VbpEB<{)?jagG*i4KPq1OUz&;PEqP3!H+_GxZHD|L6!8Dmg*K0x7pg1pfyW}TJoMTDIU%-)0C&F0~90-z=6xR4z_=k5?W!gQkzMY;Nzf6?`eW`Eda4XOQ!JHe}%(6-u-jHJY%iR(&M7^oz>s~3J!Q5C^c<UNE7esSL2+yD3oA-r)zcG-#2!eLi3yMiFJ*-m0b>KvUkqCVCb@;(duJ);J{MzjO_3tfVe*c7}5T(t4^h=@tL=ct9hN~oiK%33x5~e>QvdaCTG;Q3D5Jp4{Uk7IYjxG@hfIAOwjWTRw(oAu_4qpyJgz07Z}_43lgMkgbhqi%QCz~%FfL1sqymBzxZ%|sl4w<+elS)n<}CA;7au(WrbZTsQR^80gR#U-d>MwwIe4Hk6Fg5CEC3o-#2c3(l>nf>0ni(-N?Ngi14d7>eJsN017mSX=B!8S^~QNWG*t`%4!}km@&pU)v@@vkN+Z;tZt^k_i2#naobkC{@y|wND&g5Y!C~V6^AimjEyG-9LfUj0@eam#DHEfAS<9y9%wWIdAN)cbt;olhcX$t=G2_;LOHoAs})swP@o2RcvMX*t$O#Q%)IJl$$wsI$`y3?7`j&L^mx8E#m`{r{t-_7-iuVVuJy&%gP%L<Ue~BLX{}SXRDVX)q*3X7x)bA^Y%-fkJFIi_oD*S9x;vX8>7;E-j%sdlnM}#J=aK%DF6VO+;%EJ}DqFPgZ)%PwXQw%H1%JLi_)?yo%ZkI1%Iq{flh!GUSNzqC4U8-UK-tKYlxKAv*}lSQdbG{wXck6qO|^*ftb@W}GVV?9zJAvf)6B&R>Ym$l3wv@mI&@O&>e6!_9q2)BvbKD$O%LYIok3Jz%*WB|{S>>UaB{HSpG*&Xr{hj)GD3<QVVP?0T372bS&lRxHQ8+fF?3W+0$OYkvxQ!nEfPU5q<DBpnd^m>4#;iC)*}jA<b6R+ET)8&>eSR!64J>~jZ%%8UU`pdtzaRCNScI_5_wdwbXaJ6ign^s{#-nyTw~BcqTVP+5XEk7!@#0i8;xEIZL)``rJk~eBXZ$ySU2l#xaT|U>N4LlRQ_ZkjwXb&xv;V*k3=oyXtfTj8x;zTq>j+H#(Vf#6aty33S}WvQ`Q$!bTpqfqA*#~IN?Kz;*nnlXR2i?oSQ0FAbC^qz&rqb9@FTd5XRBrz&dteWT?!`Ojc*U^x0nN?rcQt%o34lv)@QHNpzI-N%RQKlfwHdBZ()KFBW3QC1d6ej_p@3Mu#dwrc3M+B<+4B6Cxe*5-L0XKgX#3jqX1FP9p40M`5F~=-tQ2U7v8nfAdFkuFCu9$o-RvoV?G`p^&O~G`S4PfmIBtqmeT5m?93#dVT+H;Zx2^7f$!ywJE0=e?I!|5`V5xOl{6rQ?ANvv_hY9Zuj4F<++6KVkiuDsIh<}KZQACdKlP3M~==ELYmaM15<&6{|W?$Fg>MIlUH>zX3mu^lV{I)^}HG9u)AB=+FCaoC&*=T21dqhWL(C~kpB)s&E(laFs*e`X=R;tqjA`$%vqNKAONO$j*;5}p&wLQF}@9tX`~bOrTALQY@m0>1v%|ke5q59)nYv7tv+w1Z|_x*UoY>{Qf#Z83Y1<+C&p4TP&zG~3-(qlCB^bmdy%-#ha8|Rb7XkNXdN8g(g$Y4nWk&f$k!QnQy>~K_z-2hzbxvf3TQBf29g1xq(Xv$c_t$r8yHEF@m|>Jya52?LnFNKiZw_Zm<qcn>iX8YwMgUf){<-blsH|@;^ZrHK)GGbsyy1d`m*}dSNjggbEZ3z<Us7!4j<%Be$Xb2By}ePz{t7d5|K?<@#ipSQUpm-T9PC=b2=_h_sgh@i%#aq8QGFDtZZ#CA`V`~aXL+oJP!nnr&A~lEal=s2aO~-u%gVfA7#pw_E>4rVFf>B!X}g4S*KF4$du(AL1K}HK!IRWWm!i$NFdo^p*@aT$S8A~{HXx_wF$d+Mjh+sPnvtbaOzwY4(Fn>Nz1NKwyZWyvI0o9NK@zNvZg&Crpgta61s<&+=B;GrD;pyDJUpNO@#3nVJH!X%H1Q(bI{s>%bb;E6bJ+YWnF=?1@c%QXMLWg`nc+&F!A>QS|&cZmK|7Cw*Ds%U(FQG6LBb!=#55|<yp=n1Qqf~fr1uFp)FQ_F8b3Z5d$WiNvwoI(vLdtALUUzo*z-37F{%i&a>cjM=F`(l#5s;Iz~lo(jrE=$uY{Y96{Mbp-?DPHEyp~FzJG_pk6epuF!*!%YM`^>aMC#sJrS==L&|k5yum8NX@b=>!LD_>b0zLBhb4lCvqOuM1(aqv8E-jiu$a|pca9!X;e`aC9<r_>dfk^>P*A3G^(djwMUjLjmnxl9he5=t~Y8-qcY~|Eb=~S5d+>W7%)xwAuNhM%+wZQ71k9-WluMqUey5~KMnqBV6Wa{=9Et(p7T<t27Ns3jIbZ8v?O4#+<3XP1f!RH_bcO-78Vu^77Q`|%Ls}Hm2%!HRvNg*`cdLa`xc8dF);x#QBirE6}uQK?RDzat-E6~e)QO&07OK?f=HDX6cLvR=)_Anjx|0|L?&g37YYc7iiH6a5)u&*7YT@m%R~YRh)cwQNPMVJK)?Y+LPA13)c6)CV?A1+iHa#-t2k8cX^;wBCP_z<7altCVUB2MU}(ggpl5#Qm@6zAqGy480m%j!7zR*SFjRPp4+{+_C@c{Un1Y%UWC`nFnWnpQfWgP8$`uiV&Z7!*RrvL5zs_kfl>;sn6tULmmc|<KeJk;gH2$oVT05_$!Nf)4_#>v5Vu`Da3I`$-sKvwe0v@F$`c;@{_=X4xB1({a@yT!%d;<aLzQv_Og=HfpodHNJI4zNoz=f<q0|l5mq-7o#GBFX+Fwu}7U`+9fI@3e}rUsl4e5L(KYs5e4rFc5UIymaB)_V2nRo1un;%l*_ar%_h{<OHxh+Sf7r{8HmO0O6Dv=&!MYs;5EX<PY_y2t77U-3sd>%4MSuO4NDvtz^Mh0>>-^u}4IS6Q)p^;o~UY<sP=6x%xQwDV!~pOjj7@%yY4yS=u;E1{K?UhDGygi%`DZ{z%rH%b|!-|JO|Tz_cW<8>R`rG$}cZ0CfO>i-I>9d*dp3G+u=zp<~hPP2yzhfGoN0O8=zQEIN_N)?Im-&DE(cFGW%dwlQK@jLC*M)(>-^O^W)cu*XMZ$_AZy1Ncz<_e9M@{}ekqzw*A21bTIP5>#(=KMruoQ{}b1a&%{$-%(C#PR1>OJ|kxx)-2mVBi3Q0fz=(@10)dty9j&_P<JtTYjZC;-9wZt&geKdhJ~hF%XA`)gaWucJQ9knChh20F62<pW^&$)zdLHZ1W^^3tPAOG3)nCS5A#I?bL?|`xt=0Xw;*RkNyxr5l2GNdP8Sy)IFLvVfMuKaYp#sj5AhL(lJT#Z)@N2HrpL>bqJHAUcw5dO`%Q@nG#AN@<|c~>7!C;`HEG{vAZ=|he84C_&kub_jgM;Kec0W;JBHR4Rj|Y(w2HWC#OjIp`%)zawn7NV|cg!JLL++Fjpoi!<=3C(6L4XY1{l%a_g&6`4RVnXAjH6@5;iK@72WdWp!-*UrsD9_UmaLkOHSUj`DvV*{1wBp6+z>i<p@*aFa9i*koWhU=G}GORBd?qVyfo4$@ag?&yeI$3(x9uA0;qWEzp>qh-cyAXBceuGnbQ+tVMm=<U)cZ0`tCTgt8ymFVplB}wv;wOhOHl=b&o*Y~L&zI5L|+D7|5I@IJQUxi{oshn53>Ezy=J~COO^Iq2#sh?2aakdLAMO>UH&2(K?q&4X>zPmN*lbiIENL-i9kU5JXAd*wGmNZEPD06991Hg#j(ob?EOBwwD+Q-8Ih4fFPes`@sUJil8OU>)LFp>t5I1f;w&~v9<+iYTQHo09mMP*8sWsy4da!7;G_`!1b$bkU`H!VeA)~&Ot1EOdb6iy5pE^q@kAv0!fjaUeQs8|>Pk{c8(5!3K6!T~8F!s)m?kU$VB3JpZ$<3npLiBXyoLwc{q2B?A-==s1a9Xu5f74d;)q5zei%;mb;SFE@3=yO=T(GL(7Fkc>NQ|G{)3Fx%A#I>+dBU0)<BWT62ST(2ym9om8_r6D&Kmz|eozdF)G&;nbbk=wKezCSn3#+hG*SIvwJ0-pFRq2#(CBsF&yHEP`VqsC|oDmVi<9$gjmI>^-@Z}TZms^#_d8yMG-Rnhu{9G?_o&HQvv19DYc;&=1!cKgNnAR<(%FE@al?f_+_sU>ND&4+I3yY*i4CXQYNT+lNI_EVjb$Y?lFBck{I;fPj3!O#-00AHY<6#ga9udhzGLbxw)1ZbQw1bOLh!I4j04+&VILIhOjX??s3<$^w5`X|<z&$!ei}D-EG+gOd0cqqG6?30L#@9qa2~q@kok(IC=!#PZ*wL=%mdK{K|Bd5glxiR42dO%9IxxvowNK(rEm>#&R3l;@lRS$ga(^ackm?3fN39YlC)n+wtbOuoQT3c3%NgJ!a_%E;#gDl+Nr<$;-#T3osc=NFV`h#Cj0tyS7%QlWo_LL89l9puU$o|^&PxqVo<0`cVbC=G&P8YX3>|=zr*~tjle&aA%^u^1YR}=3bknQY$oVvMfzt>#e6MgOHgE*JtmO!jvie{vw0<!l0;6pR1D4kv;#Ev=QAwZ_Ax$jy_alymCUYY6ZESEiqeuuKyWpQ>!`Gj#5tG@DBZOGzG_4GAB$rp=!&xx+?NUW-wHBdYx@um-#~am$sH}WkW(G3M72=Atq;NuZ^7by4ntq(^AePe>%6TV~!&+I@jGM?OC^o4iRw+8I1svPlnO^2dtNyJ3Skp+B(B#z5Ie@~fIB(MHvRModFrj%AG;8S$)4y4&mfdBGz531flEb(VaeZ?>sSp~g<tO*0R(zq}w+ukZ8`;*>-<|ItcV7|s2?)n7C>Bjo$Hkbg2Et6am~T%M6c^Slr5l|KB%<q8)^aK*saeq)md|dM@hr2wXvfy{6?_~<nCN?TeHLS`S*D!8-!IYBM}z^K>GCfYdYQ2={v?#4Ol`||h}2M_Z(Kkb%@GTLsKKP00?=-<VtabkkcChjr0hG2Ii|&=LolVm^O3?Gye&jJmnFR^*bD&x=s&%nUW}s0p^|gD7EG5jNeWDKB7PCDexCCqX=&+(a%s@d&5s>-E{KiS^WYV~rOM4{eXlDNlcjLLFA>#zGDl%KOU{Uo)rUcIcRqkfe{tbd*9AW^`w0c91*4htT<u9`+07Z%b)>TBw|l%UH>z$@A2KNc8G*RdAA(T+qBPB_Rj)BbFXegQQ8zFG{PaRSj|iD4$m`RwvJRH|`T)|*haX&0zOsbhEZpTNAxcXN&;5XN5!iHNc1vPNKrD@jzl07YtVqFQAHEvt|3Q2_j+aok(1edD4D>||HaMn@W(JAn^-LXkAljoD&#LyWTzx&mu07H&G+*ekmIe*&<4|;%5R%pd$Za%>9t#?8C`NP6FP&lt>u}g(3Px_*JLm#V2jH}ULRFw0TwUXG6RJNdSblbaDlw!0y6HMBBK}Lj_|I^G@$l7C6Eg<!v~!Rq5m><Dqur&}ZB5GaV>5c>;ynW(`e?B&e~ppsy*-v$cE$U7m&ZHUL;*-EGAdCo@=s!c_~0?1m%JDe8SrCJJ6Pqca0@a4R%1GoP1G(XS+q<2dz8s5-(yL!1iwU>TzY=-_*{p6zkXxx#iaDnZftd^qX?>FA^;(y!_t+Z_!kl^_Tr>?0~qA%1LwWoWHqkzKu^%HfIm8*w4Eq3l@S-}fTJ3M+Tcr_H~<tlL5%@q#f;2h>yeweHiUC`tut7C98`CsH-io=3Z0pRrRoLJoLXwsrr7Ns2(*Qy?rJA6Ku>8)%R7cY=L-)&++tRYOUl9Fru+^<;TJSAqE0Rbqf`zgcZ@L>iR-L|G%7_iB4%7zyVSF`sQ`?spwKLFN}2j^P%B`A$)rWE(A$>kp%?>ep;81HI^h7@8209%3HAAZO8@!%>HRrnhp{_If!#cyJP$Iy;GM}KZpBE6!vCQ257DQK@zH&jp3sU@j_<78^D4tJ&LsH;H!@sgT;h&eEwwix8&x|j4F;E6`zkR=3>_6Kn2db^l9AIs7yduZ%P4~rZ%j2h)sfMOJR20f{L&Ni@-TE-pKVUtMK#3$b3;m;SfQ&?`|Y3l=h!-PwPoF*IrWq_dz888{XA5cw}-lbfUwNEE>W6?BF8CToy&M4F-tp%Fx4ps5$`FUN>j#?A+2ZHDAAn@mw!Gs0X<eJsZ*Tsf$^8*Sv*zRXGHwSPYq?Q8cD%nK7MYnf5;pf)t`W<y9MIS;_Yb0f3~qo?nWesB&=cY0EGDioehtrZO>5?aK^&BhLF^P@{4q6A-!Y33`wYA0;0O=wQZ^vQ9$Wh{o!h^c-5%wC2r>lropJ!?Hkzw?xFf7S`3sRO^5aivawvlM+%5DiGAFa4`Q0=Uw;ElkAV)2l9*J6@8<;0(aX%KMe*pPvJiKbkQqe~VetGo1}ztW#fQ{>N9cWR0@K!7Q2d1aVn1sY#x&x%K;<BDL^f^5eUAV%=j5$%Lv|E6zk1NRN9>aW<R}Q{{j@;bc$mOj#94*$B?q`wE5X={z#e;`3gkD-zhLYrak$gMTO|hHs^g1ujxkhAHG?`33V1BVSIrEOLHUKJ%i5ee$PXDfMhGj5LWC~g2I)0sD#)pR8~KZV7`-*hTv9wS?@fwS+yr5iA0t3CbO^U?oHKi}6^5XKv3=~ptdHr(*T_6TT;%)zP=LlxRMJh8QBZud*pmhRF}JjO`sh}3U;*wM@REOHtT-S|-p9(E^^m2T>_#<*t8{#&14I=G#IB!iw;?~@R^hF;RlCzR=8akn5E8(T^!KHCS9Wgwl>G-A$4~f|w_Ie2KyWKj(#W}72j>0K9xfk!i<gA|W3%Hjm4LL@NT9ht1M!+f@E^mI|0cbttv8o<x(Vt+Dtc*@*XzVJ9GT7n`f4}id%Mn#DFu9$oeDtJ*Z3qUP2`x?6$NMbtAwR}n3$SDM6#btM6y;{M6yyedbA>v6))HkB#M3#B${ron>_NT#UrU&II-XQWDF9~OJR@*FjEmv2FP2;G~59iu9tgyATbZgBKZ}`_a8GtW*TB*sA-AQ5F+EODiS-rt&iI=+KdD%GIE3xMd|aPo2Rk26t2u0t@3lUThh~!*g?t6|Jy_blrCe*csioNBPg&5=q0A{<hHgO30I(YM-~5J-F<$tKJM;g&&~|oxm%CveHRD6hF{S+6UJBVXNZ!_wiH_h*qUjJj@s2LIk)$lz@1Y#3Ki?z;>t}I!rr~FIZ@tN!yy1-2%|Oi7EN|)F5DP9q@$v_#1h;-jm7nutEIU`?q7g#%`87dgJpJ*)R8KF8?T3^mrzX9)8YP;ZVW(1W<09h0ea&TQ3uD5rQ}Jc9wKnSVR@BjzL4`TwrjoN0hZa4R<)P@=n6c8!dU@~P-o*Jx^{fAT`ji7eb;w6<2AcQNXiL&=|K*#@d@XTE_VK^@+UD&y;W~yj~&S9>fGOn#nTV6P99R<8nE7|Yk*#;<A!*5SYncv<XgF_{i5_eVZ?2NF(Xrc5bg9<b8XSC3o7IK2oj?^GFr9j&B5sH@9yj@sG;Li<)M|xplb3L5iiB$&Bf@QQ8;#=XFoPo0v)ZL!|$_%i-5iCBZDK|_O~a!qG$F!r#^bpe_#9MvhCVOhpA&*z;Spjqoyb%uUAiL@SO4k&6gI}z4`*u7fBHBxtMn{BC$y55VDtjjCHP%j#rv?wOlQs2k0<QJ;F<mX6qUFQdR$c&H8;}Mlb^5aCrtMhkZbKku0=HC^A2mu8)dU>EVNCE82vrf5Xh#s?$dv45!mC+?4fJ<ghO(OBUk_932222$A2gJ<r?0_-tW%mLstmRnKU^jG3CMmV84ISjENO<k2pu@bOoUte(qcFh~pcK&afEB*$=b2?FS71^pv*DWehjQ^=qhF*GHMAqw|t@B^J(fijQ7|0tn3*suqSZ&+Xv{QhzU>DY3gj8fntMr8Orik~J=r~nS+f60_+kOd+gpA{f}Jvs5>KxuRUUbev?(}f29Wbb;_A(O-^Bi75DcM8pwjydydM0-C01%*z>=mEB;C66F`ZVm$?fAj&SG`x3I*k9-Hz!3lAMeN_VnV=!gkMz_1(Ov=LE<dPuL=R6_M>spo@!}R<G7V3L(9+s%04|1Sg=vXwRowwkEu;}Q^f2#PYhiDgQa>i%Tii^Fe1Kgxz>BO$v>v$Lx%6|c+o|GnNrzw?9S-%a1GY&mn42aG^R&x;O**~G)e<O>tc|=O+E;OjrKNwf@CWkCCmhPV0?-nsTN7EXD5aE+G}~zyN-@ynY^Vr1+pT>c#euEOnQj*^b8vJEcQa#vu9qLn-q>rbrKb9GML5_*gNaxK9^vo0>tM5d`_Xq(oTF*U*cX&4>a#|g#X`g_F34ucI(_4S-wtLs5}$+Ur~@0KfL&;kC>WsTe+NjJpRpCmff+^|gqFU+`<!sQ^1)?O%w21$*l5Qui0(P~!_YCD`e3VQyW^u6J96mhBwcnAPW02kug?Phjc}_Lw%(V1aI&xsEVXM&p>NDMti*g$P$w&kXdKkJL;<{jOodP%w^SH1VA>gZVym&7j=>&9`!AUllsG|P)~%b{KBjzx3;ABHM<_RC+7Cf&=Zosjju9J3xB{0S?3+LXid?HdrsUS73HTu0Uy$=LbK6{*$=jXU;l=x>ZCl<`WRYJcAt#0qSzeEBUZYEd3x!ZpCJr9wa!haLtrNY|EoER!H**?KvQL66gorM*drEg8(EEKX?~x0ejwY7mk)$36N0e_IaH+$eM3#4{$*N=_xUwY|JSja4m$QS~554bazSYh_=HZ<VY0zTrRF9|;l@y#J3*+H<N>JThb~PCw!&)Ng;J4tIe+0@W!@njI1W65UH)63-o3;)DZ%p;}g@ehgOkdX!RIc~zMI0$h-O+d3fxC>LhUOaBG_EUx%Sw}rBaP5-%(gCW!Z#hJ&+5@62tgXC{e20dNqtLo_Gie>ghm{7+v-qPNBENH8FWX7og&a@&7n`+-Zx&0_9hn)u=wB6b|<@%$hKsBMXTs3&5d-tM$i)fc5&3?gF?kRM{Ls!8*{&mlTS6xs!>WyU`uGALuz>j2Nck0W9o`;DQ1oxKEAjMT-e+GEVo@+{Q`1#wN&rxP?{b_&pRk<^%h>(Z6s|fGEs`HbFfk4tuW59$DmL?MW35o!|)&=H8{~_`WjX^=5(T^@!-)Ni4PI%j2A0Ti?F0&JCOptilHqu`I#LP3d}&v;=TUkP87qsn&*bo857KCs)wo_5E^2Vg3~_NUc$7Q`sq8BR8v1oZ3wBVZ+&O;`m**qnZNZRTarLSehRWU8ZzwZ)^!|Rd07WM(oXmbpfe2XwhL;Ez!y{hh}K5QF`DffDPkXkWz1)chTk#@wg{X~E!Cx}vd9zNAm$x=`|b(WK+g!hAL+ichO=Urx_d*_t&C;+l56IR_Z%t!{|$4K>!NTyo@G)}7n#pzO^hPT{VbK=2ZPy&v<!w>=wSy+I=h3X3q-ahh|kS)6knh$VGPmJ6qIiLbPRwlk@_e6Oo|kR;wh4h1yGjYw(gGQ5Sa<GexC+UDjwo_mP%9ix72LwBK0$w*eH8Bj~&THv&{3QS5z^Wgw!Bm`rPB8y^9~Eex};!8Z<>Hbp{mNCznfjn-;+?R9bLpsHDiRMvBo!boEuY#Pf6-`K2-krMXO<1GK?bG`9skPu0$b9@#!+cia-;;Y;2a8nqT+tl79n30il~e!Cis0VuVkO6KD`prpCYVNnGo#k3|KqZCfzp5w{;tVXwhk}p9g*r6t&n)8qt_t(tzYO(Q+o?10R=?(%n(c3p2-9zzS%hoGmRi~5%>5Yq|N6mcst*1?Ph5;JWJS-Ny9T`BFn>@Wo9XpU;Q;vO8pP4yvf<IlTvpZXeN<)zc#5OS#Pu(@{)+-ms#K1M}CdH*wOYX7s1$=50XoN$@!KN+RA`wH5mgz1*1>hjMnoebSQ!+s0CQQNAjq{Vh9GUJ5Vsdqq5XC|SW;e#vzSFo^tFuDk+Am&gqCNs1e0H{ZwM>`~!lJz=I)oB-DI<)ORA_{AN^!me1<!)(-7F|oYIibE*;Ic(glhI58$4XXjq&b^Z6#agTEhHvueldYr?p=ROHxF7O@gpkj%<3&bt?()9t%i0kq{TxnAm@QIb+-aFBGAK)sd!pZOuip2c43o2IWDG;mK19Tb9K&oHR%5m7cW-S;LeR!Vum<ffXO{KTJY~1o(v(Sb$n*MU}Y%0js=ctvXQgZ3Dm0J|uoekt;4{lOM-CS)@+RTcY~W8wfY$pUO&8#k}vpmb&?>ZB*|oh6lNy%)He5u|Fl*-<O#%c*N1%!CAepDFGny*JnA(QZNpEa>tA{KxGN6MdP}MVPBcV;vZ+y@D4(NkD3i{zo|v!J;75GIa0OuVZjx@o+A`;HvMwJN|!^jVpzq}d;l+@MN6enfuZDdL`23FC9g?r&X_^1ao9wbnwRa@qPFGQ#s^*-?q)03oFDVhh17UL4dYjB#9T?t{xyl9uMOIC8{wDKQiVzyi<yoUb}aSQy{qzr1LjoNatQ4U&urG*1)>ukOiWsN1V6q-pp)gu;-*vr!oNPuE;yG9p-dhD7-S%KsC72g4EsE9Xb4qEQG@s)C#JAvymew5;lreLV3z6Ea3`AlW@b;9lo-Mrz$H3qOXK$X-3g~FBGcC3E|$*i6F^uz9K5O{{f>T)Ww6pv2v~^s+utHck8<;rwPd!omjQ8`$&5qaCNs+O#di|jx1P_QbT_0iiuX-Y<u!<P2%YMsGyw7UFebLiz_*IkNk)xQTP#0*jTf?*<v6mbSk2YY;=0DvH887OOq>6jNT%5R9ivrUyxD<QlUZR8BQ+qW|Dg<TwfkUud8vdx+(frL4qQDMIsp<W5X4|C4HXgWY#c-l%E}M<Jupx4yTEfyJJ-cJ$Ossm_qGmaJWU{-x-+s~NYSF-Q`Gs;jY<hxaNEH&EfiC6`wWR>WqMy}9yK;#rg+iEtC)m%W-^q64Rw%_T=9Z{j`yHY7zGfaqi;+v1x<n^Ou=n;fn#8P1o7=igs!+ju&O`DTbgGfCWxXYC&I6brYv?#!AR1RVPk?m)9$8lAh#z|^vn<J%z3T*&lL=Hk1l#%PFu_aQTDSP@<bpTqCQ3B`)cWFAr2u9PZ5{pxrfK2A^m65V1e1Q%`zKd@7q$(*y5k1$6TuHN;py0pqw6W>VOly20k~-6^MSZA%Wsy##&tw(~d?QQLYF5`%41_6~`xU|1Ekjt(SO#fe$dTNUj5*Xh3JWJRX%We3Z!5KOX3gAV7xwM)Z!jm64YWMiN2*d6CrWIK?3dR!rFlWbFQRX{!d9Y%4y8B|CuvC68JlRjPu=o2iOEq)a2L-H@c@%Kd%zM{vRbAfLRZ1!iEfq#s8yaYzpqr<V2AJENuYqSd&fP$u(GYY3^gWahq7g``({k)NuJCGjoSFu72gXM^>1b((9RcXv79p@+*dl%ory$z@^a;(bmi2K)gHH-~GLf*7t730<ZjrZD}p*VnU-eLVh;X?FmB;meqCaEGS{n`gNYQf<;p4gy0nf`xmCQBa7`&K4G%;|9T?mTY<0x+}zD-mZ{AvNMLplNZpP+x+heB2}rI&WfFurEWN>Ujw?&i@h0=XI#le$2LPjk6b<q*H!tnOC=W_w~_WPuN+C5p}$6iA4uqBaMJc;p(q=R+74Q1hYw0f#nx7NORsV{LssVU8V2-XI1vsffp+fGV|o+G{D$l8!3CL*wq_MUO~jQfH9-yzH7mw&fVEc*9_c2HP_PnmY=|(>fdm6hmE}7T+092t1aE@Kv?p-V;4)WQOsx7wgIH|GIly{(ahM~9zSV{?gDID8-2p(hXfS1Mn8w|^A)+CWeQw+z8X3opDF27ygc24#jqbG1zH=~p+-SFUdnvwh3xde;AbF##l^@>9n?eBYFdZd6Oc^a^kGC0kqDjSqT2JPyj-!b^%mf)JS6tS|HU%V|5*-F7s|ZIQVdse@S`vult;qYvDNUT?=kOL2TIn))41Ir!f)#pn=VZ>-=r2ZIq|OK%=`*d#Wn^n^V~u5SWMrWdDDe=EnW0H&;}igpssO#3C@!V!vl>j=h&L#*OU~!Woi9RZ;sx1KkE@O7^Ba0jlyf^52w^!lS8A|c`{sPa=lg0Vr=QM7@(j%z;s%-ko_c(QNXG$~yta0m2URo=M5rgK6aQNR3>~g%J|<&Qq$aK+c}E{#+nfr7HsTX@9=H?yziSNgMH$?*NUX7Lx-0PMQp$F(gh8~mV70;9-~ZpVn(LY>0>F;4V23Rc98rzI3@wQIX|02c7YYjBmh@riqDFg9%|JA}Mp^()q#--%u(Zr2kaImAe`WYg=pCnN9|RR|p+WbjFw-|~u4v({Iba)tMD2H$`>)5>vP^z$K8<edpUY@|NzL&pB<{9;No}cK9!MQf38AM&$S4Dy_zbi?oM2EH(D~HiFP>}xExO`GAN8q!qi6tmf6401Sy?0?g|%eMZ84Fv^Q;-_St$l<wL&Q!?;aq!oG0-<FV=4GsSyhJyt2mo65mQ4e|&>=>@K#pilS$=PZWkm0emZpl>1IZ(zK|!+}R!^AY;x1lmrq>K^f$ZU7-gkk1nclbJmqMtek614zP$ED`Pa{Ir?64%A{UqpGhUEo%8sY1?EmBQHzBA6f5ItSTe>CwTw2V;XHOFE|fk4%~B9R2&<-#>~L~+u|70~M0p~II-QWlhbWig)pPzjI1MTnt`S%R)t8AEbNC|_$<J%)c3r@nT~jOIGmDu40soKrN8{>g?A|5`SVYQ8><Gy2c~#qW=5g^Pl4_gUXg66c`0R5sMm3riHzc>w7mG~vgSu6r(3|G<{#c)mbIV9k59$=o#-G1X+V~hPrUe}Rl>2Fwsb^yc=F!R$EAF=Oj67fnMA5tYcYrL6=;PH-F>Jt^k|OV~f>sJ}^eCJ7;P<8I58N86zq*I@C%yXDhaHb|iw2J67eLX2XFg}|8!i=Isp+Sf=<nyOQr-`;EFv=*H3Z^re{~iVZ0<~p3sUKDLGz8>pMis3p3E(SuTrmz$cZ6j9mdOJm`Nn$%cUmQZVRs2vn_4}eF1%fT4*0KuqA=`z_$gF9iE=Va#;Nb?j&7-Akh%(40Sb@k6q+q7pPIKQzPK3&Y$;tv2TyVZ379920|En#U|O#d;Zp%2OC%K))$G5Cbsu7O1MOg)0i8ZhHC-C2BceJt`v;}hp~MSm{^98vt6P^OC+Zn5avivbUL#Dbh~r$T#^90E_3rG=6aK^9IALDC)3JyPOFHV!l(y4q4BYhm2sKP*g6!XtZp;XFgzBjCxN(rxS_I*E*Gfdxq3|O!Me4A#)`Voo+LHrW0!FysKhrGc1s0<;`k^*3j`wZi_SzQA?Nn`vt=e!GN=|m=Qi*l?o%c)B~)_Z;6$8Y>8MDNL`gALMS2gmx4;0M)4%+1B?qDdj{f7!C12m@H<@IlH3jz(iGdwlSNWPuPZ=?-$)$WZ<O3W^)%VdeKC4;}B<;h-58~%8nQ(X}I&k9*W3k*6l;pHPMI1I<PBD>nLuB1Q>fZJx+JAZu!|apo(#=7Vx~XjVE^0{eNgx?fe&>-O>F0f6ldo}1NLVch{k<nS6iqmXsMf&}e+YwNK0I5`89173Iy@MZzj~KI?8qND<`h>XPNAG*;Z#ABwGP5*CMw4Qu8-VDwR`0El$UNuKw}=Yl0oP%NKokLSHvUt8zJ&`%*|Fl#y?I1A_HdtfkhjiXzf{su-ThQ1r?az=6d|#tzd<Fjg-XWP8s5vWysWFZcx!GJ+||Co<+wQ^m8#x6LOJwY?N5Czu37s#W<C<5F*J@&p)<}lV>%queb}kHC_=UL%D@n;YM<UPnNFph?Gx!onal#g*GL?+XfVRg)i~87MqcHDXA5u@$9tJw6ogT)lz2h#UCrz1@-^E^sMsd(;^700#?Z3z?N=QY;aDTyQ;N)rQG-)xSQ42QU<>_d#IkP{S80And_~e5*YS0FVyCi)udcpH`p>0z7{4o{tZYIbk#qI_sN6s7d%TZIRJY(Aa8Mv5J3O-k?(V5H`azni8v`{MiAX*K7(HfiX5jb<vJ1En5RI69r~F4MldM{-=kC{gp9NQ0xBTCcAy?miyni>J(tZ<aY3ierx)<Wi!p3A1q?M=Ji}A*pdL+=e>wg}nVcm2hij_Yk`vjN^lMOUeb*AW8B|j=2QO$4B3))0gME_1i=YT?XICEpN;hkSAk>A_iYUY`eYsU?U@|P60@rSci8rgKK8%Hez7e<%;s_!-NkA#!NAzhaUAhYS&}L+f6wrl>%pB|qY5x$hJSN%hy-3nTq*in0j5@h-ap7q^t64%M@qG62LO^Ze%_58?%SJnE^3jYPvVtJ6vGgENe^_)2lHfp;rf%=M?DQ+BR%vn$bK=ammi1ygEu)9Rh;aZ9UI)uu(sUQzWdz69QRLgYF<F%BwySI-3xF<8qn93GR)aF{-xEAUIBjsv&NJEj(}f~x&s*z|$9QohUj@LwB<hLyLjVC<`XG>mwJ`D>JpCGW@Sb<hrWI=sEp0!>@4g)r&brnUa_fMJK#Oj)Va^V@9Egvfb7JhDTwHr|6>KAj>w)dqB8mzNGAH|l_n(;eZH$oIQU@-9YhCfqwI!|c)J5N~dIa_KJoLn@QTY!+(scjwG@&+~yL3*AO#J8=rF<0tX3BbdP%4jEf?GjW)62He)^78DFIJa$UH1)WxR=G7MhQxdKWX+I<{`S?*gCi=2o*pqu(l(pVlF}m;@lT<vKnP>(#V3#93i+P7KAU#-M8ob{OkoMVle+jCc-app=iy-ppUc?7BuNrzzyc$WT9U@an%V_yE-UtMrK8M$0MWaMd~g@!+lrCdrC4ZMo}NGh@~zKK?M8k6yMB4Ld^+BE#>-RPaQ}HcR2xOei30p<ogD~<=Saol`1Kz9T9~5EzdamyPJH}u_-!M*4UVq6Gl3pKs`g}NI#i*%#UYn`LY+Mav{!ejRe!ma{7pCG$uwj#dRE8T*~;Ur$V9yVL0wq9GiwL^=#GG_7_z+AXPYg5RGsJ0_ccJA*GN>{3_`BAovy{b`_r2Xjl@YKPuaf2!~XJ<lB*-IBHPUI|K|sS!X0ou#MipLTVtqLtWjZd{ywpt~>eZhG?Bk>_j6jAXghh*x--KH<1Hd!WIw?P7kqn*l<H}LU5z3PH<4pPMjw(5RvmjJ6RcK+i|0~`i9O#1DC6~(=_7GY|UtKwRZa&ms!XH<^YNO!xpVa=qCI;RZQpW%qAd_aveU8BmcgD%m|4?QP>3%<K-9Vb0_|Jehb>;GdML6)IDZXuibm{TofJBS*|ruJe7>}CU-844`g7B_~|sv&Izj>VjnQ*x{N%QaSO8(aIA0r+&H_zDk8QE1p|^d#xEtUXOg6E46vA9=AzzDwhKDRQd#XC{S_}0R%TGw;3F#2{a+XJlcyD+ZLrY_Q(9iOSDS!+u?<2*Zy>G)4r3Kga2qZCW+QT&8&_6sUtoNaAJ<z8n1)<L0jC8TIc)XeLBTG18k%hwD?jq^k`I!#JpQyrlkw+QO%n1h=UD)mDSgn=h-+9AUi@o1kpble6;ITw+Fw~-hyNmAk2(JE)HIz6ZF70MAZCoM{^0Ih@ccvRbLO{RxYX&&3(KXNquhYsjIEzR0`L0zuW7D`acG+6^+W*7Taa9Rp>c!+!AR2}!Dv#l1BY~z$s1iWtW_n46mS%RFM1h*p>xeCTv2(nw8cXupuu)Ex1Q)S-*Yqmdf~+;08n%LrLR*(J}{z&@05+ez5R6C0?LzVX<Hp=_mj%}7<hni96rN$&cR*btkZW`ixxta1a|GJ$csIM38v4;=hmlsuvU5(r{B)5_t+5L&WyNBDUVPAGutLj<&aju*3O`Qa$+6jJug_=9Bub>Ea$Oxbn}@MhO3Cu(o;cQ6FN<luAfNGu$nDY56IH$be%q1MJc-rrB&(|O3HedRW{bXL$)xi{mx7z(3%O!>}M5umdONtD^hs~HqR5Cv>Xe`0;`z-&7E0;yWznYwhF@2^G|BF3@G@A_QG~((GHCa6=@R|RoxC}!Jl(G#o(`BlqadZ;8C8%-E}c^bPF!9ILie%3ncows2%=^eV9r2ADphuHVpZ&6SrlRrnQ(*w!0&kif!oQ<TO$MfwtQdN8E3Qu2nil9}8VF#J!;e4NR6D04>q&Qkhx-;6yz1SH;?%Z%rC$)?<r=ubDZ9VAgZDvABX%-bWvZk#95LHne1Z5lE5()4Xk`yRgauHI_tT!k&%8y$?CQ;OOidy~Y%zTR#%(wvu?Dm0OUeJ8(a|NfJKFFR+S**`i8=&<tHJvFs)+$EG7Psq=GQ;Dm4JcJGD<b_}3;k5-jibaQ-q_VG+QbKc<{Y<OPc%J#o0=+5r475F-ULm2vd>`kQ~TKrjMvd}A5WA)8)>!B|Az>$#RcS$icOEK_29(Wy+A_Uti#`3M9PeQ}5E{DyALH(pL#@U8ik57v)xUn*^V`P`1o&}G$7FIH>G->+eTR7n=WP`X+hV4L1*K)Fg_~yWH_Ce)ak4Rh@$XacIa`IZcK!OE5*_QI@R`jeEa*L!p+$tY}9r1N6{3=?tg(ts4`!caG@e{piqj%-dIcWwZxl(ER0S*yu*Z7GH#m=D^LQUY$KA2Wf^>oOJP>S+RjLdpYw>+i6qVWPK&T0`6Ma0zsMuBE$hZ*bRrQ@6nEAP4Zhya>1WHVah_Xk1SsS@Z^i0Ze>_8|${5m4e`sqV*P1yUw~hh|LR%YT_ibu)=2IjQAovaJ3_^5k1|;C$;rONU`$%x6SrRCgY2g|s<^H?H6ghonarqL_0Up;d<82Bfi@Yefuf@PQy<l0#0TH{Wr?f#t$)!6#D~DF8`*NQ)Y|i_(g#U~k0Eg9IFNE3Gkb_N$2{{xA-oM@Cj(#sf0OGlZAJ*)BUpwII=193oOTt3$Be90|l9ZBGPKNC<$SV(7upWg;FDHLJxBPJPvDs5x~Oah{G#hf*snyM%CG#r(HY?Y6G&T?=nJF}04IBQbF@Sz}vtuA8AI-Fwk8nB(juE5CRH?XCp35pFRkO+bV};#rV+$f`&e9wR$JUt7g%{;k~KfAZzv7kA9~+;KXoJEojK2go^OY#P3JmbfMxISGCXpDo@da#)xzL_x_ebElt|#b?%~Tzn$nPoQUIlyxn!Kh|}uQGwu<%hm^LCJM)pCdjawXqfOpcmlbaH7%;qHW@W(1W>!Z_t<`J3EfVRKm<tg3o4dYU@-X-`nC|9w?GE67D+>d9;L)RHp@bv)<2D}K_FtF10lbPRE0qvtI^bB^C(jPc09eX!kDKmgYis3jT;$@_lR1<Y^(3AAvR4D!6Va99%<152CySNGV5_(JhZq*)oH0BU>W`SVMa~)N|IeaFz>>aGfV5e#)1A9?tzCh{a5MKpCS76IJZdxJGGTac7lrduA4*ktgcy^6`h7zhm8SGd+5M5GxC$zq8Y?pu?qP0`4weHgD(QCO>y2-)n#7+fceM0xCTIPVnv~cm+rj@MM-+<Ig+G?8I~qoX6U=am^9h7>7c51&*v*9{wQ6aXV=I1T!pbFPq<E$Tu0fx!7A=iEhCPRO-G7AAt}Ih$DTCPSLY6+)0lXQt4XN5<(p3Fc3>pZghW!;I&X!JGZV)JP%B&=8(}E3C)!mX2=3f_6RQekW;gCRbFRol*|bouS@0Fan#<zpQNg5yh#-y->f6sZB?K1kPH2BIOiS$Tf^^5pC$ZGtxnfhrQbZbxl*I}u^K2k!*9wGSAnbLWPJ+cI)r(fD%URpTE6fQsOn1!`fk{=^i_lmh*UDuA@B|_4JA{I6q17KGxRW&-80HP)CU%@TVN55SvfqIcig;#;UVnOJvY&hw|F0YG<imr7PqBfR<CdS)n3CG@;$9DCTjddW$WvYn!Z8{sggzSDw3<B`2fdWc@hsC_jkb1`mMP!JOqCEA`AJN3E1!%jw$&`e>oM9Vhh;D)j%^`w+E%WH|BhO(((#>qdE6N#eJFuDTCQ)PdjmHD5*=UN-e)mFCb=NwgePP=jHirSAS3$#{cW3qXExTwLN3y1PQ~kp%a~Jv6^-xY#FU!D6LdfW9B|)g?4v3F42CdV^&&@M-lFVxtf+B1+|=_XA*q~`n&`V7`IiEm50Q)i0D-GBqK(w2;GfH?WQGi_t>y2bZmUU30ao4ecBgPDGGP-*0JEgWxyjC$Ul>f)YTa+&X~Y*r&^@V;w#og6Q5l!akrEq(JazIP$e>6sGm^c>l^C?bxUKD&h-p9xq|ZJs^yKT0MU=?<V3#lI2Z_co7^XJcZxhz_Z5Nx|j)~tZlZloY3Gj&K`LUuH^Ejgh8JLjc_H<7nt*>1|Z&9Ra?NJKTA_*2(y#`UKso_Wb{pFQRbba=D5j!GGK_>H3b8(=g(2*}K+w6Do0TNA@@RUNzlI%t+gQ(%)VxhqWSTIli8577HUQd98*tSe>;P*AHUR7@|U9-95gG~Ls?}0KFPdfMcgkMvV{h{v~<4Z9nW=kQ(AQasjbr=bKB7ju%m~3bCSH+Szni}ZDDE1O&+kdDK*npGMNsfV+a-nUM38;sBXg5rhXYsC(jvjI`cZC1pzmfH9yrnrYe6Ujwe_=c(u;@D6VY=^)699IWzhyj6lx&`lEf(PWEg(p(NA!6iq7TXW*IpKv+b;RagB?mz{E6pLtr?aYaU>%Tp6aC?gBnBPAekDYco<C_UBsGhGwhXF@}~&=1-K@7n5fwnVkR#&v)D}M<(U2!RkwN`V=WU)b*Q3&er$t~3AT>4c6z%eW$kAxXaJ>j0t}GwKllkt`(P^x7_vvt=+yt{gIt31lQ?d|9NUvNZS@o`k|x>6l8<#-$3HODfyZ>9>eeX$gHi<A(al<1{tiWfDH1iW9tiY9*%#bmco6%>V1hk9JJCx+lISfkBE@{S9)0%665n6e5#ZBi*GmHi<$`va*p7IA=_bp8;|u30=;>mGGR+sdNq(qyzg^o+*~`Vys}5v#`v(y%c}2WbUF15^Li+e(5RUg<cVIKS`n{z^-wVeA$%U-Gp^QAN_P-emx)TQwkylu5a`^%~{}>kOCp<otWTa|3NZk#21IoIWg8v*VlYzP4!2fpNBYPM9KGXIG8U=(#o;bY~QUn?9Ii}|g71|l`cF?n%ds880MzvXB@VYLJC;yB~E60h~)9@`VrSXl+%e+qB>G$W^n?4Z?C7fc<>wxPOxZBF1-RQR~PvzU8f8vS#x>8u*C|CH)cPINT{p^2md;eFB6hw~+QW<7J1uaQNGdX(MOZUs7#YanY|7fW)c4r@3SV$tlep%;jo_-(r2*<a?cVd?6l(m1YJf;3mc2a)6)@_}o(+c=D>!<597`hxcKiop_Eo{Xz(Pg0mJ$AGhUt$y)rL)X8a`<2S`(4@`Q90#a7*0GMg8+Ue#w2fojaM!JfL&&W1~%LHEB4vSLG#wOB2dO50E))rVKivUf!~XZW`e>H-Lg`zlU`1#<M$<lX+%~IUrz4?84D4~iPqSmc*xWpdStQCk6Qx#929u<L@7o|bJP)S2+P|j%^0T^TmJ?3jlwYKTG%ck)lARg(Kz|k=QNvBZ~pqw%^ld7@5`U01N)Q%__F9v1k#pxQ%Rx_d57gamW}!mRzmCJeZY&WBBMGAzX~VT7*U$-h96HHgmLaiY5%E*J|>FDAP8HwWE&;<63}ZS`m8PTCiGu@(s{miG%u=e>Yy*Sm&3O?y%Ib4O9Tq;@)5K*jPmm4)*vV5=>N`HP)RTl^v`2)dwu`cM-)PVk2av>UGd2sB%+U%=qzbs8=3K~>58Tq>Na(`Q$t4A)3`XV|Co;_8AOXW?7M~?2b(NiJSoW~GF%uABMtu@k@&sCXO2aNwbDEj$rHUm#2@0be@zV^YPjbJ2YiR>xoYT=Z;BPy8EV*@1dZHCrIqghL`o)!3>H?f&u1^laz6<QzI0I?0AeP^0x>hp7o|+NvZ+{>7(L_6vhd94IweTjIZxXBHY2WG{nLjnK#3NAz2nXBU_}W1TDS)2QlJWkKs7&9<E80irp!oS9leF@rh|3<{+Ps|F^cq{KG(~ebKH1h2Dmqs3?=_C^X|mwjfVJ>jGaBe8eY6KDAY|Ido45}52<lhM)<_oi}v!f9V~N{be*wtOGJHRQnL|J{<iYg+bMiSC6LQ)4}XgWEGC|wC#B@wX02!>ldzfR<FBPT3dOm?+G)2;?C#xcrZ-qmZK^A%&Lm<MZToY9(CjPlluZ&{x^B>)it{)uTh1-1fz{=dUgO;pzXr%H(A0K>GXk>BIO>Sr(0{y&3M}SEP8wZ7RsUZZVY7YAWC={t0h6Id50l=ocK+NHVH;IVCfhE4k@#RZdhxc{owjL{zLt1EH%d~~i-|V?y#iyb;U$I7s=yrD#Vy_zHp2rl?fmWjvkw}sngNI-6$#Wg`_z5fzyBb0k=RC1J;_;i>vtN<f=XW%#8fcqe)^>5!6sKC#R1!GEh^4LPRzh!2P|Rx4Os_N`aM`S(vQuT%sNS{yB`sBEVvF2R61xaAK6UM#ist3*xaNLtG$N~y>9!#IiSBI>q|edNZ^dJbv<w_bST-djY-bm4>~SH;)Cy-@T8(nxd33Pc$4!~wN!4Tyt`0r6A(k6X-(oZMG#G6#oMXYSL~2T6?O~@a3Im69%nvjEw$JKPR?>4gt8BV&PWVyTT{_(Gw1l;L<Tj+j6*S))R`g0u7kWd$QzQ(vX7P%4)k-vB?=sM;_QPj$EfTAs|5Qk=g=4q?iSVDuuLIcEed$Qyn<ySH&yJ-*1|(lhCCA`upPN)>yC<8IWS8|sDt2$n%(LTiO;hCCVLu+I5%0f<u*hpWKC>Kd<w|~6_|E0x1=AWlVFIhw*_-uUG><;QbvkR-CWpkjNF-6SGS2Q$+3_7dY>IZvPugU{fYm;7`wLCeAQ-M@^+(qosvM~)OmX-coOW369%A0VjSeC!^WTk{>kw0Mhc<U3#qb|W{caa#ZzG5$4ln9U|H!^!zBK`XJ0AmrQ=5|lc1=U5r7$xs|0+$So=Go0;$PB#6k?>hGzav3FP-sR(3CMk$r>(bUhb$Ca}czNshea15T8{8w+`&bJdOy$FRZPG2kE&wn@Tk?#u9%i<lG?<Wqqx5_j~8V8eEqMxe;|*KI_rr|mOh(3t2x!Dv!f0-UwjbVEj8j9gS<RnFuv6Dc1p5v+8>^bp2YwOBJ{agGpdk_b<_cs48308l*$=wm6<UBk#cwOvX4V%{rO^+V0iCaaqz)q+(3fL%Fx*0$YBsThLvA!@A?PNwm)IqD0v1_4w<Jl3T+FJA^+AzJ`kH?C=6rP~vP4nzpSmwn^W*^`{{H#lKgsGESZ4VhK|V#6Uv=*%Hj%|`2^&CBA+lj3(VKpI``vD}&6Hx-AaHkcVb4(>#^{?%fhV8OQs6oA6>fatqd8$G^#r=wsnj>O&oENWo{h!aYMC)%<PrO3VmP~!Ul9EfP>U<t2xwLvKDFI8y-k31H{!ETa;#UBu}f5Di@fYjwL`F3M$qpvea7`(q6=VjMyX#Ms4L61b#6#&3in0rF9RSQsq>K#=R=q9ApJqmqK4ZsLx_^aPx;Nd_DZ61LHEsfltfwx_0rsV}%#(b{#7Kkmm{g{CB!$!VezsyiXkfv3nX{(`J>n4%gt&?&sR8CWE$ljr|iycI}EXTNiW-Rb&P-3YJ*Q2lZssI3gOG4hCLU}^~2^^&~QRAB#4xy*O2ZbDGt*_zQ=p#UCKW4#01Oeg>d4NtI#?r$ZPD;m>$Rp%%BOZaL;*{Y?n?EbO5PTvCH8pHV1eT648xSx<-ag)-hqt9AqQTP%$;9AQ$AWE$ai%S}oSA85%3OToXfdJiS-^IWeK3NmmP^JMAD(AAlqHEvqxUe2_Bt5t(nQ=lLHITFqE}`>nzE1a9Xs))K@Zeb>v5JY`<)}_Kb;$htR644uZS|b<Hh{=EJPfPIP4(&gL3f=$q@u!4!<hnwXP9Z*#nE$#N6pL#%6M>e&MHC6a-<OC^PRziC1}Nsxm#wlmO2?04yP#cGg_uibH(MSRE^C2_w6kYH~^NOVvP+$IeIEeL%nRBHN5dwI5cs(Z~D5PtW5m?;mRQ)uV<;hJ+M%5fS;-^ekK-(>4*OfVEm3c^I*Y!i2_xyDS<3mh7@Y8H$;oOM(q+tiVb$RTV@XKb`VRs1S;zn0LI|xo`z8S5r;sW^HLcX*BZ#0-Ws1pO2c}W{ECLM<b#+>*c!1&o=cTWboNXh{Dw7@}ycC3Dx}{^IHXG{00mTg-W5wlWhh?oY3i&5)BdII>MwQwGz0sT!LXwhw>D`zGSXCF3Hjfhqn@-yl_SlR_P-7BY+gN-81l|1RwkFheWR=zoQzUQ`|Qxw%|86mAUQ;xp?xDUkgA=?XN0`Ql6nucAHEnZMj-{;lE4J-RhSrRvkvmP`DnWZhBjv^*%29K7q@3$y;$!!|8t2713g#z<AN8&}K7+d$8*nY<T{~%_g_8oM|SOL9qw|hJIdklX|I0O$G~nBo{}4cK4IrY2LUF?>?abID^r!PqV+HcnxS@F5wtAii8TvG~S98JdbLZ_BCc6cG8wR-ix$aR(}Q%^AFv|7=z|#w*DqsXs{Rrrk{!^24gga-XbF^+dTX#j%FOE`Yk=ThdBK3ElW>&G5=I7|GVQ_5H=-<dde*V@@a&*K^24UaS-qu4D!092pZ<jE=#53WZY5vBe!WaVP~_P&SlFM3#~mx4@uTOEYeeVE@2@lQ?U#a2dC7_C+wtMd`V0gtQxC&kydN~U!>iMiF+L7s&A9ycGxkJ#kuo=sO7|gN!%mTgzNsP#a9e-=3}9WG4n@EaA7#0F<LHY804&f70>@yLi{f$%pR`V&%y=Gc6OG%{0oL}l-tFV<v2XbwOpWsZxH~@^jaiL(R`j|aHuOrGTuxR)3gt^etM&QsJUb+K`Tg_8UwVc43PMf#~@TKg1lb()J^*zNH3n(edu~utmX5m#azM_lIWUE-34^(y5+FZ5jPkk)ymdx|Dg4aK9JYy0gh`ULljSg?}}@88+1oipK2G$xuI`G?2}DIEA@Hul$1u)8atj2d;W<f)w>?>tOcYy<`9)`^;~}IvS<ltx_)$SE>T<ksU3SJABvR|1$iW4uY8!F)Vz2Kpu~|_>~#WF0wSPHU&(KwRAbl0Aq_&GC`7{no)#@?pMl$;>)WYVC_Xvc9?|p+th7Azp|POWa#|}e7_)|JBMbf2U4Z!;$r=OD+UeH;s7j~Mc67GyjN_^F7F4kV)siruAksCJwyyzPsj!a%<I0%f#kh+>*3}NB<Hk`kO_u)5ufX~=9CAV39scU5irpNKfmOyS$9Qvd2Bd%1l$tm<`xag-NROcqgVsHZS`yh19Q&P^l<9yFVV@1qiJRwHz!FBYNGF%!o24;I1T>y@aUnIJEe9rud?$}ueW_?J476D_E2V=c?vY(B?4&5Xf_J#`uYO{wV7_Oe)X1@N1`6^L&V8>v2w>u4axuy&0wZ;(+=`SpgYZ=q@MuycYc1bb*;@b*IWO|;&~6P`AGe0F>L-_6vG!M7Y%}5x;g}I^!aF_h7lar)XuM$p^lLbuc{G?Ez{9Y#apZG{7R<VjWIP<kAih|Qcj`NNFD5IMb=6}CX;&PhQFKmpPWLJd0?TvTy&{cPj1`b9b2%<)901{RMT^p9jKN|vJ%p*do(Kz?dv#}aaPRq{U&kJv7!ydAo~bzRDa&aR^wnWio~S@hx~)s5(M!3+?x!!Zha~b2r-k-W3J}snhx{nQWAMu0d4vL!BsW<(gkGzOwc6q*y&NwqOw|!$DWTOq3mxuu6WL|OutS9B3=mGC)yf5fa6m3O#yMW*2B219^&o~z!=PjhAhr(?ujnwtPVeA$G6yj`_U<V5u#km^n3>IbO88H32ZpMMY8sRB@t}dR@TOCSgR~Z%le*R&7bpVhUwd~D2c}s6MiKVQC=_QPaT!#{2VQW!#tHCTpxsoS`Y2po|LtNMWB%1|yKmq48J2ium@6?eOCY9MiWPs%T*cQcSAvsOXz=j8pX2KU!nXpxiwxPTPv`E9NPKz@Q?Ft*I&Qb1>6dN$+tAQv*NZUV9(&S=uQ0S*+_Bfe^zc10Q6RDM<#>3_jUv$Dh}z+eMb>2#+ojnq`7$OgOgqOGchF=K5db72Q&BLcOH~}z-c%{yB(H#Do?lgy^hk+ok_-a5fdXB)@v`tJ!yVH(e}n972G)bZ@xQ0y#D%ob8lwWT5EVqZ4xg<>c#QoC=>K+YO;<H^iXwbbqEONIVzO|XZytt3gjVk8QwP_6ehl`|zKhDf-cq3Qu%$h!^oQ;AFp9oQ=|7=R3Z5krF7U%81x`E^TJ7+~`NEc{n?S3pS&bUaQK7fWn{BE0j~-i@96bf$R}#5XBSvrp&(oN*`;{m4PKL@g3=?*NLtEbQ3gH6kK7w`5waAs=CaH#3O>lM~X0<c^w8vii+XznTK)P^jhzy?ETpaiBiq8t92g80OK=e~6Wx2%+W_%nDvP1b%=B;wf0c7*lYg-aWcpI+d{|Xt@<&libWK1YKc34CuPgZ#d-d0=uxjrCZh{zGlNQ8raK`(Hk8?JghLfOdP?=%QM9gHaY{_~0>B#8D+bo(XCpidi8+6<uMP|s0`^a6KN?VL`D1>4r#wI_Y-Z;K0zx!nMbVm~0j!_=3wmeMe0qfPA$_uAXnb?e&Zv{N!4)V1Vj;ZmlL@tGI|d{Lc;vx%%2Y$Yx(7Kd5#e_BCmQf&~ZaHy|eqa~R3>7dU;4fI|}JB>7*BV5dC$u!gH9tFLlG-D0ae}t>MX5+lm7Yh{e=WggYNAtKW5+<%V8&isVuz$BEo|>Pwy&3d0`Zs=}Txxe1$O&V7Nq-0(Mz%w3yX*6FV&A`pL@D{Yu|$SB8<U)dx3h*dfo#kbzeT%>pfHYa8z({-eDu@2=z15Ui@yM28=x4&Pa>u$T(NdWUo4aNO+N?&ELvWjaRE$fHA;7}*X^oI{2@dkRH`(p&wPb(9i^NFP``rw)S&Tu!(e*J@8V8L1)HnCSa61PJ+KBrQ_(R+8R9Aj9@EoRBPxf-?v|4WJ#RMop5b`uH{5ncO1pnuM+a=*FO7{^ZL*S~r)J1zNmsa@o1Rtk3J6*4Z+!42ar35~^ULZYM<rFaXm>ioB*G5tHY(MBqg!*7huY&u7M_^;M{p(27w9mc!e%9&jsc$`>?LEW9&4WKp8&V>Bz*R3R14I3td*o)j-3O_^2w6C<9kprlu^xnSX_0n#TI}a*SWlb00ts%A>f#82#^MfMa)x4T5|!gatt@OCKUH=4!0v>jIm(`Ap~RqVgO|T85ef%{g!_m^(Fkb^*!irayDPy<2a69es1gt*nzXz_=s%>Z7h{K?xQmXi5br)O>@$#VFKBYSJtQDcKxqpG9xMF=p?57b3Jlu+f*1;;>%0{*7hV@CyD9cw)5_ef3dg3+*6z>MT@!D{!jd`g_^MU3*6?XznVvPq-J%~)wPdSjI|aF-f~q{&9H`LH-ktVh8oS6o)7v(4dn<+3@ZMyB>PHoF6tr*qG(UiQfAq<_3Oa%_NbXq_;y*-q5m@Hc?($-abN?8fEBRvSEK^|Rf&KtEMF>@s;W0{GK8mNYV+m%eqPpoz>YF|p5}D-Um<f}{x-h3tO-{pe0lTl2yMIfa~sdw^Igb=R{zUOaPRvXitBB?8y~l5C<+SAJv8O$_O=5VPA|80Cx)UJ>t-RtU2q3%cEU87vjdiE7r>&}s!QDgSm&VEWX+Uo@9ms`xrT80y_+91{je5%>Ytb{&z`B4slA8p8Cp{m0C_&fr1F&h_8}!<4lOuevJ7Kqlib`Y%i^;Eg~+HgthUnu<1i2)9FfN((r`p3Pvf=wqe1ead=QBN705zRAw(Dv86g=Fkt78LDKrL8>+NtH$||{Wc`?At+LianujLJ}19{)%dAsZsK4gAbY?7$K@o!58h{W=Toh#9kYWZ5Q-o3_2ZQ=Nd(*J^O-JUy;5OE#pPoQFF#eUm9FsWL^hK0pq31jhBp?lO0ae;H{!ZDqg+9pKqaQF|8=Wv650@~aOn)uZ1Hr3Gp^AR6Xbzmd&DaRI*9RP}kf!v055&XnZ2WhkAqQyve%PJI(BOOL;qp()*7<_|fFGwll3<`wJ2ywyN#KM;%p)Y`<YVmV;4i6R4R5ri^vo}D3%@GXruDNcANj2Gydjn90QrDU_>&Ww{RZE-XwP}`4`Nc%xOQW+yR}w9G#q{}`+6#}Z^Nk0(5q2l*Dscq<mm4!1h-5x=QHcR5z7tOKs2onWRUqvLg^S^_zzz@GaAG0*yrr_#1|Vpuq-7?zg_x$!BL%m~H?s90uc}R37$K(Y>_r;%MUgS5BlNmN-Pkkt-1Fm4JADtl({Yd*!&iN?<QS+kk`N=PPCRc&ptQn?k3FGb6x^M6MJgr~?0}<Clrc&f5k(tVH({BJi-$($0GMF$lL~VfPhb}`5ynAGHXamXE(!#Pb(DsBpD<B{G4PadpPpM&=$Fp&j|m|AgAT7^{C~(}kW6q-EGS12KsK`@b<I@_OT!=t^bC=*8+V4D(XAEr2zuspaIrKZm4$Q}H;NmuozfXQthKfmOoZg^;M=lOW{BgW#zGdOAjU+)c%)keuSQCqW9K)m2D?7d5~&VX^AtE$%t%<f-aKEMQCb-VtKE8nF?f>!SZI>w(5RsZ<~3x>G!Y3u8>M!nyNST9QH5x#&R)IZ{CuxIV%cRdsd%qt*tkuVi`yS?0-<g!=9&IA#-E3RnerM?W}atvMcesqMv`X<%{5Q$kF5@uz$&hE{^e%FpPVS6xe;3-fL2@{0gS5_j293%n;d)vfw~f!Y9Hq8T$<u2?`EoWFnFn&h7n5NHmn6TEXgQD$f=@Pv()pC;h0h<oUmzVn|pZDaqEN>q3V7r7o9qynu9;#I8bAaPfLY{Nd5*&)_GEunuThnyp_|SDVj;yFQ?)6zd<@Ro^8;h7O4n}@r0~5#}U*?Ess{&t5893n2OIWR(hLm`Lttld#b+v-m)N4($;w{|DkJ9Vs0FJW-;dRR+YRkShoB*6XT|Hhs=}5qen&oVj-S3RXk@Y4W(PJkH3Tl9Sd#X2q5lPc8jOe6~M2<BAV7~FneQjA+2fRLO52m9jW>E*~}t13G$v1v?y>7g2o9%HbSsrf);p{S!7LQ=&${wfXH%wZ~vonu?89D7LnlW?R`q++zj3p&^$<#<)U>FP?IBP_>m|{Jaf|UoS8I6Z^<Ftvymo&0ua#qLvQ8Ai;K^xVb`*9dDl_DD%=yI7<wB=gAq&T@6%c-bQgK-ZiKSl3gk|E2jZ*Pc&Vqdq~^4$@(KMdto%(NO2xds0D-7F`&PvwyM7#%$fSr)B#n6%-5=ulrFA5U<9}aw^J&F#E$y~pxUP`uoltJB0`TOfd-OClPrR-RAm+%vS<*_U5=yzoR2RWzeAhXK5f5HIs32k3(8NJ{vA-^r(9IY_GjlUJ<#w4aO#<lvj%OA2irmFhAdr7~m_=2Dm+`9gx*I&O2=W}Zb;C#(M?qa{Roj#V+&CM}D0g@yx>4)v3?qZHqgc#t2f0Nb*<B4<yW+7C_?}PnTtJ!$NA+QxLd9TvJtLd#I6=!yB)$sOPkF!|6=&R)5)$x4`#2EE$z1*9wiuu8mIPUjMOoQ&<`Qz)keXh0vRqoyXta`x$ETg)=Qolm>1C^1h6pJ}XRBRik`|_T6@GvVTA5E=k(zEm9TZ!m)#^C{ZEJvHq0L-vd17y4yHY8VMKWl1Z>p@b(@PJTqIE`knwWQY<MBQ-e&S;Vr^@7M_!Yn1y%DyjrVmw0dRlhoV<8$EO#7OR26S~hz-xXG^<l8@1+#R?6KP7NdNk2QBV4p<6Ksj6#~LTcxnwJpC=#BhYuj`XHNG)e9EH}am#MH~w5CS{njlX+iG?&>k^4$S<5|48^IBda3}l#L214?oEPgX>R6&6Tz1wJ(XI0S<f)E2ij5fsWd-qKh+FbsLPiE%ueJ*~MoX$CqXoX4pD?|}tJ-z4&E?TR*4P+Omij67!IZWV#(s><yNFd6_?S1p}kiJL+IvQxiK{3#Ph<So-FYkO~dCh)(&JJZFBAdH3X2z?D3Z|dhi*9P~Q6e-8+syu9MEoaa@c%E7)!Q*`nwOG)&A-}}w2m^4W^^M=g98``o>~3Tu`Vu(%?yQCF{7Ve&gp@f5BdIJnkXpRQV5>VPmGyU4QMLJNv)PO6K;75c&T|AZc(9xKTaqj0y^164LM1xmSonmMqKf&1*gNKDRV^c$P2qJ7o1QhP22e;n#847@?r^e-bO&B<gXhA;j8b^0}^Z=?H__orJ`VD*XR_+KeUvl$oVeLy+^+`6m{?6uQasZS4Wz_3zC`7$!og|rxoPjUQ8$YO%@rX3%V*B!J=v+O7)u+QJ~*b<Tquj<fEK0zHkI^RQ$S1Z<N>obnxWPUmqF)5@5f|-RSy^b@%=;sHuu}w;s=G*}{q*f$IdXo|gsF&B`!%&&$jytMlDWv!Xl~o-wzc$#0!W?_t+oPzEyUmn1H$ZL<fHm4npBt@EkkTk~|F5F@?h^eg*{fu2Ah)Tp91q>%2qWV)(Re&ghXBJ>CJdZYshm-+8iB5b<H14w2V9>aZJQncJkFD|&MA_7JF!v>I0(#cQjL0^*iLGeso7cnb<5TTbNB{kR<wSr-o_ISI&sVubWw;33>!CInd$uO7oJ`00^fat6(Sz<SNy}=%Z!0h6H->80_V8dL(0xOLT)Vd?Fyk%rcH{(oKNX?|gi?`je>{hZzm$(+L#VwXib4FU_NUX@<s({7y*_QdaumL&I__8E5APh=reVntM%{#O!VhkI)hBx(DogskZx%FLYc^R-3M$Hi(10pByqRLQY7-{jZj1;rXte(cA7KKDOVLxI+9P%V7&Jc}m>yn3+&OaXdOgd?uWcKjesVsyEqRA{dk$L!>*?hhJJ(IbEeVNXRIB$-MLPtd-DJl?$?SN?WHBYO~Kl2}$*0Z+j_*p^w*-Y+I7Q}O4vmbj)*$DC#NQn$e6&kVaV#WOEl~6XcfKU#)BF|st*pwMdLP$Wz!!)5xPTnO1%}=TINJ$tkEyBYZU-~@5h-kGOYjAQ}M*u6Pu1x%b5>rTDPlCerKxMM%bJX_lDJRjz%=DIiJDRv_0l2DQPUopIf}~4<PXao=G^YhviR+ipUmOwI?VI3xsPBjpGGHumng^FTOi>0q5(qJJY~xn~Mvu|wf7@_|rC=+(g{mSv-Vg5MnFWUz5U#SW8Lu5W83qA3DuPPusB;B&9s|S4Jcs<?JP$`D2G+~>rr4{hITh=VQ}zCcVn2fRN#g<(F(+72&1tj|f9-t@wl<L~G%Jw`?=E19vxr%gC2Xm9-dh?V&1-$nm?Q9Jm2L1EF1e3*pUrWFB45tGio)xz292TB)6@DFp{rxvEo$|G4<-r(%8_VtkX)e_=AwESPi8-*Yia8q2i^FAL?nE)O`%p8y71{|SE3ZeMuI0UlMvsCOP4KGZdI1&k>n=$LWIz_>kAptz&1=iz^zIGC=p4<<@SoFn61$KmmNBCq8=L*s{L;_uu0Jfv-&JZPx-m3>=Si<k}x;V%2O|5`bD9Vm1i)nFg8fXS<>m1Ql#Eb=;tnj_l<z+PsM3BvIv=3dW7P+-J%R`SpVOt7<6h2u#Ro}*nyYSb3#8ef=G@$p;ZM8Cw56Me$LydUE()cJ|EMVGD!4CnDxtcc^McM)2B@B+{6Xpa!{pH)0rZ#MgMuk6_!S!cBUh_RQrlAt@a&MJm3R$Uh;fRd3p(A&zuYIN13&~b9tJ#D$cQ{FY(?wXnKn08c^A6*IyJr-x_CwOB@*K16k%R>KO`4BV2kB+)6GE&<;5Tyifa(X^p3*(0pgNjx))G=+GF0<g<pB$h1c)gSwM?|0EZTdMa`Q8H8G1RK*V+oE0{2>&4BSK&k_>DPck4nJ5w1n6DCA7-WwTU_dc7e-&M!UkoNNPxS?DM57$SvC5Mk7{nrCv+4r(8xoRKLxGNC>WOhC_8=spFe8okH%9gqC_ZoUXi!XVaD_P(;Sn@eaBRW#Cjs%O)42Kv>b67p=9AVFPPo3i`i}nC7#3aHxfUhNJzC|I<=HqatPIQ?qp}AhD8+LQ0Bd@nBl<ZD+a}RV?6~D~tXNq6z{6W=?2zJ_M#%s9Vr<NfG6E$i{C{}&17J4oZK2#g@N4N2IzK$W^nPFQ_{aS5-1=inx5ee`EbbhtTU;w!Kdc&7O3V)RLF|hwWkjIFkObloroJp{UTA|`T$UgTJsbZvl=X=ILAY(XcJ={nvaJ%d5Lwu#Vkv(udPOYX)O^=z_>-l4)m93IwU2^(XX(?dKS~PB{?D5AKtD(nxzquyfCd;CVJe;jqBA};n#tmAC#7Ygnu-J17Gp0aNv)HkK<3Y8f{MA_uvHo)Q4d`lU-ug(0ml&%F}lbcFMy|#-LKvPi2gV3myi_*rQN^+<m1o~SGM7I1$f;tv<b>A;&Ti2NS|;3?sEpU)qU%?6;}xtm7;&!(1JIhpi8OV4l|^4-m!=oh*hegnj)Bp<9r5ZAX~ff4LlPv0`$hh)?{C^{*sQMJdOt(pw5D{vFh>h1m+gg-pb_vJ*JJGD*T5GWYz!*$^;l8KvfFE0Wkl^r!_084Tjtxm_J5JnPf^S3HdRmGpvp=0jvRQ0b&8;B6ng2g-Am_bQo<ii$kkr-cIa12}`p$gg!DvwW%OYq@wdaq95L?HzXF3XgYTiC#y3;VoI?ZLy@31DCUJn)Fu5(R6!DqYS|-VTuN+<($@6LXFOf@rIPma#?Fa9szX3sx_JZ}+XAsBZ5}@sJ~BTwSP_c352+a?Ca4iBTF7`f2f+e^W8nZHB0zvbczD({t>|l#c-^RRz49IBiZ#(*?^O00xtyl0_xQZRLYK;n47s{-QB_qtRZYy*KWL(2#++@mU@cw?0}YRVSZ-;;gql#Hf>dAye?kRCF%b;M3KdW|1#u)0LD&*^Nu&%BDl$2LsQOP7m-Q)P)19}@xXwyR?@FOvxlbVzCzeGTMbELvy)Q$Z$3};vDoj|6Du4h3k3vu&3Z}sz!UBfmpu+|ZHt1l&1t3t6iP|HBm}o5!LFP0s4yHmxvWWhU!$lB`5e6)Tq4<R`Y=!|5%F>uwZ6QjV+53vhPn?m3%sil=5^OLuFhBqi2(Yjazy^Z>5(WV(Fu(_37QT@nVTcWeVT24E7(S4200az37y<}jf(HVPnlMGt*}0@xs>G0SN+{gf<_yLARVlt&S92G!$VZ}Y{*b$$J;I+`6HS(<5s#m!Qf*!u8K?Zm5ZPoYt0*sB79#ab)_nRBc~B^$4ILS8C~CB03-+Sidl#}N8Rl^4)QujsihV;l=V=Uz$WBA4BF>1ox+zENF;GVW5IFGFB$z2+3rs=BQDcH+Lg6v>`|N$}+$dGPr9@=>iIS9qmHaD2hBr4JVV#OTLL{Wu1v<G26{$WM#^a&jEc7~2k*N#cUKv$#nUl!u??`mv4_d4?G)zRTGCGH!Vu`8Z3s;wySDW?mC6ORGtrgbCvB1)FvzYE9?-(LMQ_%7mAr5EGR|!exX&{>uwr3$#r7Sr7UxTWj;D%(M$}`fKnkiE<rQ%Xd$@-KOKN-ds93h^GOX9mJxaO(L*|~O<vzVDaticJ&gp76Av>?OAMMm{Qe-(bqZzqjYtTLK>LaWaFm_wI@Ulp%j%p&K>lxJ#cOL5~##UeC%q{@^k`Y?(zG&*8aG>uKMcxTS0<yW{I@`MzY;=k%BLB~+7^dU{#61g^&REB1?*T7+P8Xq1=!_19xvEt?_l~HRSms}qAoJfc)OeMOAi;5^l{1yG4D9IHwSzRT^(@trfMVU)T6v-(^qDOe{qF_BMOKq&n88uw*8Bbbl>CY3amRY<=Egz}vsdu7mW>z9-WHQ$+(hKs`K8!j=!&2*HHCiV_V?F0gYw66&=3=^5gTdDD`$<mw!&-f{QCE&)Dl}B`H%v#-HR^wCgj#hPiNq+x_UAH0TbwzXqvMJQ5q<dw8%W(nB}()QPwIFVPPBg!@`$IC?$w&rsn+1s9QXAQ1$Qn`g^2X`bCfZ0R#T+Arq&`#R$k1xN1`z@i~3WFFeO2UrJII~l&)_&Nh|Bg4A)N&vJ_50FW=JF`rd1*ZK=}8F~=JVuf=@o@a0k>so_)Y4OW$D#3UQVq@l>k7s<3voz^Wnk^gIy78iy-91-@_lQExRs~xgMhDaV%@+(GJxt62cXl|JP8uzLcRfj{Fxg+#>wB)7{ijW@Eeb~ufoQwoZyhTK3W{lTG{2volGD5=LV=8-9*a{hBT!-rNB<7o3W;&^Pipj;&Nd9Oy6n{t*LMFE=W?k4ZBAE)RqTxpJWJubSh_Evi6E)5)J#8FC3`bT&Y%7B9=_Srg8K2d-8<&M#YCFrB^{1Fc=HZmp*QH((Gpi~Sha2=#&zhBWjzUs4YJ~If9z>OPM*e0K;#y`i<G9ct8P_|7E2}8CHX{zFRDI05ky34T8gt0xoVhC|@?0uXEKlh%R!&w_al|q4Olhkbs7@`pxV4#5y<dM1M{3h4>Z{C2JmJiVX8e|<F*6R1!kXP(5tb)hEJS2VPHl3E{ZfXf<*xhdif^a{&F$>H698jn0T2`l!{H%GQp84)1LT8@Q;Ew&<Cqu@rofuy5JUhN03ZR-%n$*9fB=AK2I!QX1zyOkdG>C!U|Q<sjD4(#M3d$I4Oc@4kX9WixUtZOa*ZbcMa9Sj*6s~EoH`0TyPIn1M4bsVcqw>H7Mqz)<z()i4kb#Cok&p6vJ&Hed2xf=v8#spcgsm6cgifuMC<)yoG}wx25!|L*=9fnmtdDxQ+KrC%sUE=mY&WY>*cg^F91F>qXDaR)RF-pxh<4$e=IK*S`9{q=XWMn66OTP%xo0xpO<l<Pl=i{+R766b*fNXf;L}Azhm4}rgrOCeOA&kcg%YUzaNiBoJ-J7h@84G969l^o%rUXg^EwnfuPr!uz9E46&;|5jhkPnG({&Nll|>JX_&z<H`E>4SW7@De9_IxP%bN<r-AuQZs8!49KB7$%kO>xv~hb10U_Bjz&*f1)4{c=DO<8+X;|GS`2Mc@ymJ2$fH~Q9cfsR{^Z2UN5ATNv-a91qgfN15XkX1lK$r@Z4efu)wgU7MV?Fy#Ian0Yp?G5sPAzW#VvMx6b6|sGJQ28UCUvNILO$Fq@&1+a2pIT?1=6JkH3+P?y<LE#eFRDMkCE1fWVs*pJ0>vMf4-bIy9&Ec8`IPgc*$cTC>4I(s|#g#sHs+bimv2on>wGR)n}U}<geUY1?u~)$TY{EJeA=ft=80h*ME3GVFFJMX}`CbJ0deGaSw-;*^J7vnitOM?JB8)1Qj-rmc)BUIXm&{f_BI2DD}bZOl<92a;RXd;8YD@%LU(dfaSdUYbb2W`w{7(3lbcd(QjSD5Ox&JVnF$Z!Mc<uWSnL#zs^S$CrfR=PEO=~CEfJfhcSWr>LZZ8Lc@?2Qf*mgskyFg5Wpk#O8jHlE64t#QFs5@Sl4a6N9+fUD-{iX0*yOvC}?r-b-j=39SRIKP~>+CasN>1-r^I(X!TAlT?l)i){!qe$UDksY&YunkMA&KM(xjBajgj}i})1Vf51zH=05{}!YwO-I#jEiwQAi%Ex{=1=!}tQE?ay)d9Ik(lJ+M8M;wfQ-~jN05+sciv5f$6Q?%96EcBfA*wql7M(D3@g;r6h)<WXdIP@-NdW`HOupmVB*_H4+T`zT@7+rrX&A&yNnLGa*Kb$m8mRXu(FSBE#Iv?^p-1xr(thr8m9X{fAM6>$R4^oyN4{h;V3J~h&L=rV8DFxvFRPH15IX)c?CM&IpUON658<E@3u~WEm*uTK8nm9Izic&f5?Y@Dz?|soNSKDR-u_(e<eTMTiR9yf=RJ~t&Ng-Fneo5}rpMp@`+qc|+O?`}RS>4|NlKs9D;M@j0TPjH7X1DzZDr1BEN+}0Vl9CY~O+}1M`ad=bSCP3*0gC>u0KK;a_5`(V{2Z`;2z<)LTP>el6EXv6kKztSqKRe@7`jlCk3z$U2p&7}nKB<Q@v0-W0qo72P~~5o^OdRn>DT#L7k?{jS<1j|eJJL`9e~PW$^pR!a@NEs10s7Rxp5s>_uc-Q4Cb^fZ256ZQ<b4}<WF>5qU%1Z<m3Xh0&_|qzXnk&VVFViUkjse!1l-$eaD?vXOu=P%%I67o_t$NB?DlgHn9zPN3TJuVa6>3R4+H6<<Rg#!T}i9TPlu)w2>-{RWp4^o$^9~tp5-bbPh!~@T>bjLopF*fiQiB#fU${N6jnhs=4WfyG}S*c<2u_O2{9K6X1lC8SL{!uD+J?4`(El6K41d;Y<Mxh*)^HVNiWui>es_VGS2(Hn^7PI~ZnD%`SwK&KrwKJF6g#!SF8^4<o0@YZ+07&MyJ0p4~3|Nf$`XQw^dcYzRL!!V>~}E;=6imSq{j8oj0_Z~hi;&IQc1bq}U3?TpSe*7SAy+F3tUT_6tjpC_BQz+_(H8flo(DeDD?upd40vMXi_nQILMc-1FodtN*W6XZZ0z^GO-&mF0z007o4vq2~EwcO?wEO$UPUvFz(XEuGqV1Dlw#HYH<qXIO!!XF~PlJ{0K5_wR2_3H1o5Jp&ejGsU=3jof2n(^QcoY&kNdozT+OBb5y&FqkRi(t^T&|WI<gj3Tmvd;|E7IOS;TX+HgJ`n_%3%z9$=!rW$XRO};Y^&ac6~(`vFXwl-r$xy7hpz=@-*OO?GpkHt@E<%yf48g;vrN6%lL>%|`;Z!nMlxv~8U!iull++Yiu=eV{a#r{!(<Fs$-?5p#;hz)z@@`zWocdG0C9qVCz$-K<xB5J`Ae<=1v`*PP)OwwgztRu8Fh_kKBwF8>E-n6L}|s$;v`FhMO52MordfOr}JNiHW(|Zd9DXphn(wGAyZZRC-a#ePD3P{@VT-Gxmnd!UfWd6ROdS2Tv)N%$OrOav^$i!7Fx4qxS-c)m_aa;&Y2koGyo}hA&^BO*e5`x5{rlJ!&9LDsb3N#JolM{8XeESN!8FR9^WyD#x}R3lAJxfH+9~tVOU{X9<#V&s?MAi)8%MqF}aSa?9SB8)8pMm-8|2&5Lq?5)19)+z8G!_4>n6|%;*0rpVR-E`-?;q%sW9J&>8f9bPeeGwdrJ-`p{p8MhW73&bW>Ib9VB|lb?Io`M&Vj#C<SGv0hQfyyee9y%{kxQ|#+WIu8`&j`=`ggE==$^(%GP;RgO;6bxeeVqhxBAN5RPkEygA)#&-`o~Wny5jMZZnfq_9I~(*xdwQL@fx!aceKGQIUcH&=giTE<PFG}*A#?88J<aZ5e*?Vv%zz-X%Il2hp(k>w-f#D9r*{)-naV3^_&7`qff}oa2?@gN!Fs?h$BkmfCd6vw>rTV{Vhg<O$(h3biLZpNaPUZR;I5#UiqW!1MEc1=EaVP+m#BVs)gj^=l@R;)hXdvgPm^dyyek7Wbf3)Vp<f}&NA5dSjpk8mPFnHc$N~tJWd<aBm&zy~^|3uvE}cRjze~G`Vp}76moDcYw@~hDE_jE-suY})DT;Ji%C7T4*rm&xsguc8*0FQMvM*U$zx2{C%G0tap#)H(D$eiT8s+?DQl$8cM1w|xaFWe%CXm4;T-36Etu6+>tArzdfsb)RK>fH~;SxGlCPScaew%lUpGvIxg`>|60L3hPOspi8ww=Ny5nyo=s8r3B7N71eN|0$MW}w<GdHBgS2VTUV2-?J}$pbz9)$K-*Xm3mX8-Z`_{wQ__|1RJ2`axK07n}VoGSTCB*;0x=iPuiVwsNoS-5-IOq$jZKT9Qx=*CYEpCrirJB`rM=&XpFevh7#cK@<jU@s)FsdfMy@{Bh^GbiuP3vRXE|^*2O2y6I_?N6m6rG<k^K0Hxd)G^iaN;T*7*M)Pc`Hr^h#ETj?`8v&|xWIGxFF?&OEj+CDW*}s4lbRlG^MqMPw0}1u!jQqRy1d|)v+>q>;f>B{#ou<T>d&cJo(r){*Q={^N@4*lZs^Tv!1FuAcHDV^3+-0O8dKylR8NyxPYN7aET88(|gFTyhHag#aUk<}cidSO3M4P&%Ozkc=kn1hv-_^L{x|VR`_OT|Ut<pM8(rXaNpC+z1W``KK;)Qk!?Gw1Ee2VhC*guJ&eTDMg6sQ7fxc){@3rY!&^ru{Em{EI%eTQl<f%Rz1;tbI&u?R+ZOnXsE@}!a4UrLutq{H-%;LE4$L>j6KA3MoQ+BT$+W>19w@=q<otZf<XBK63p*&p@FHzY$;yS>DCzN<YUzfi@dbZlO|v$MZESX!`XCYTG-$OSQ+ImC&Kn6PfCz+hM~lt~b%oWDJV(qgnszUHsnpJ(ti`2EHJx#+bXXMB)fsGL;FQiU!gu&x)~adqJ~Z7D-<B_5XuR!vNcC7sziptNc;nmxzE3SHS=9n|~Q$f0m!pB@2!x(5XLfB_(>cHSOe=tt848cx`;6@&0Iayt{q$Xy0j|7BJEovNyzF$)XTY{@r3{L;_>gqM$x0x~!m>k1?y!WcF2rGkSEf}=!X479_^7!wM8>xpm%bwt#kMq2LBJ%o$-0Z7;#Db!GdSFqt2g<e-`Jq(gbocPxP9(`$BX@a|HhfB_Q&B|^%C!>l>PF;Sl+E7^AdqJHnslICM6@;>CQ{{?s8eD5T4;AOXNJdG2bCPCHu25u$YC47hJ(Hej)z(Az#m)rN(Y4TMfFj~z_nHUgd)>gS+MfaY13rvE=dfeZbFj+&m&>|;tqBmf^9+;&&r1zsT4u%<lr_lXQ5X9cVrQ)T;d6H)4q2UhOo0B;@W4p(^kv-C*Y$fPB@7c(a|KN(FT#+W$3*{x+}yz|{u)%0)ctIUcT8rVzcYH{_Fu=n&3BEsfyLVwj4A5C+<@b>9wmOJOwwO?!K&QWM4zX6$x&J1ceC8_L!NG$O9(vpOLgsDm?(rWMy{xGjxSEUMk!|iTj30%jh}p=$jIsUvve)G3+GsgLyiQ-eJ3kAHom%7#5=kE?Nwla3tkmw?*GLr^H-}|c3$6RjrDy;HthSEv>c~k_^njwTK=+#Y1UfN5OM5ZC<JFXSnG<*dbsSy0j5GMWV2ZnIt7En!JJ4_eFku!RlIoqHgGEsjy}a&w#og4MHkTIy^YOX0q{G^P|JO^pP!bmsdAi{N*Wy?J6iy5SdB4>NcH60t>w)wecFe9o{kNHx)7sZdKd7*3mVMX<X^-<Sy?X<SW49ImflE#!^ApC*M327a>oLH1ejC}H!bmI<s|_L1{fhK-jEqhi1+nSKn7~<Z$Ibf>qiT-dp@cDkdOO9&CEbGE~R1$_{?XBW_-poJMJs`EyF{MKVwJ&6A17{L0JSpfw3repAr|*<R_W`f1V4lE_}(&V{UpZ;Wq#fVCb#2MnnLAg0-pPK#RlzEIKJRNXbu>rTAg%p8`_)Ok=Z1Z1A)SPl3&XXT&w*5d$t+qa2tYZ9xF)RFeqU>r<;6+ma0E32;~UhCv4aMbeWJ9Z=ogcKXFsiZ1`_PVmRy<9?#8%Kk^R(2YSva3RfS-h=}piYKB(Ihah_)4=cTD74%V?SKT?5F`rwmndd1PzNYG>l9z@vqg6IDMvbF<bwtf`#)8?cxSi+1nwZQzziQWOn@TWkxTvsIj~saB(hOEO|(v^$i<WY+3~sOeEIFsVsL!NKUDp#qMz)hpy^<q<~BJ_`n|nHQv8RDEhzzl$uAbJeu+#nh7^8%==ztO7CG<!`h-)w(%;zOLS5u!|HN7$;61(FvMl9?`A?mzk=%RxWjo8r^+zf09QBb+al$MT!=^Se&R!pMCgXW;a(1}m6W>_zp<4p>?oq?Xqep5U`Sk$fT7OFDdhv8c?MbcRB^j0(E|-iNM85V(Xg=a4?27=AW*PVPMz(!Ok|fh*>Kly`zMo}B^JI09&eZlRIA{u5LPXo)sPREqZ*=~tR0bHlMB>?DqBeWOx~>||rUnNs<DiNACW9(qIEFy~O|+NfxqcmS#M9USn-*o-4)IPX$P0M?8J3o+`B%UbK$&hrQ%-+dibvA{VSnZT{v>6a2)rS%iug7CQFj1>Q4=9A2zAu*35J6(AbW2DP^gQYp>uZ7<R4ff9+sFWvnQDgOwv9HWzj4{O?@0&7IQatXbD>8T!)Ze9Cm)gxKV>IO+c3-nf_d^jqKDXwcfu@vS;${k7;``eg@mUNo=Y3w}1B5`)AHwbD^*PKS4%xrYeKlwwi6dG8yLv(PR7`Gkc!Q_W#5wAn$-;1!+{9$rI5jTo-S8_@9(*g~w`jDrcbffXX$ena|}ebnl{udduuI_Ot9z#0ay#V}Eb&NLh8iEB*i0Ii2sb7egFsq!ZTOC-EhToBlz9vYizDxf$V}_M?`f$PpMj$nZo}?w=pZPq;zTf80b0F+}C_Q(rrQk1RkB@;;B4MI9Vu;d{bLDbc&V<ef;ugt)54PuxFQG6B?{-&_qVvE$+0JN<EeOFggZ2_IagTK0?_yu2ZirV|~M{mk$(cj;c?=p&BMzHdsTu3xRtA@RE98i~WP_873KW$h_>ZY=&Lq*!7jh7rR_M=;Qzm9+zAbpFYNO^7n0=;c~v{~ACd1-)wn^%}$;W>Uh3lovMkJbF-~<_(CU>Jzt~)hn<RG>un3l|KR){JS!1G$!otkY&Juw_?G)i`po~@gmMjsrceBBMq;Rs63D&xpH%K8gc-K<H)ceD^cEm+_`=X#ZD(g@X#`NW&85O-Qbm5K~Y#_VPC7}vH6J;V`D}N<uwf7A)I%zH`|=icf5xTVTv@zlRA%%#-r)qAP);cQ_5LmL1<s(D@ZUWw~i7dp1qRuW0V&>er3Gj$94+i7ubk<w!-*ujR5A~P+xjqifif=vFaI>2O4MK;_Gjqml&EZ(NIXrEEMXm{h5-+l~7VC+$kr*GHz1x_bi1np6!hXL+YEEB%QlR=;oR}ptN+C|FOaTW5;>MlqpaeR2WRq{o8EJu{qUa*#gy2c}k^7^Yc&Ndh_?WP$Yn04hx=xP_0cBR~NV{NpykkDlkdakeSQBH6BR4@-M2+kYHn#GhVBNa70s~pe^=Lt~(gh8!u#bT_h)eiiaz@W|_~F8~Gq?zEV{rJCy0+pQ0o=xsh*{V>J{Sq)q6}O)J{Cnlt3K%-!{R%6-Wj2BC*Nnerj5&=$JRYPmNl5#%x~NKPU;KIf*A>~f1md<dsMO4=nEfssrQF<2EK1-2Dxi#`{IHEMSjJ3O|=FutYDP;u46r?hG}kr-O6V49dK29gY?d2liOe((;9Da$J7*|3{7e8S>EKT}9GKjmKEGzwl@h$28DMe=w15^xjPmy=#c(&W;zYPiX+<HsVx391!2Y9O8RK}QGM>fCXyhSYp9<0uSUx+0q%RVn-8QF3H-y)G!xvbvcOc-0Wrpt+2UJRG=3*uOL=Kx^zK$UGzXtHD96<+m_Ff+OnahpQ%IVL{)81#7V63yK;yS_oRaYXFL5qzoZ2k+K{(WU|h>zu_OBypCqcch53OnNmvRR&yh|Ffb4XvH-FGumC2CQE)stH}~d3m_zLJG(^fGT6vrbcaTrbX$~)s8H>jeP{lpP^Bgkes5bb-bQLwjDz#{}6-iBGB~;>ivyADAVi%mvPo<g?l1F|aX-sg4LJg9&DUM~XxKY%b^m3#0AcpL-sxgg~qM(+@+SF`jIBm&K5w*LUixdnZ%i^1wsd_3lq)Ebj2n|2J_NU!8+p!>i<T-gb(?JWWXO5d+CY>n{ElykNv5w<CTg2i-CgmS?ROEISDz-@FK^VX6|Cy<K&g3EtPt2;QvtMy`wffAwV;wY6o|s?FbfhwCAo0U!P*H+tO7+vZ%tVQ!Lu4+8;Bx$@Vd;s)m0BofuJ$q|!V#HIy>kX<W@7&1?f>C4DN{F-($+#C7F9)tW}@onw-HB5Boq^y_-LwgMc@CGTSKTkSyv`&Sr23MjnPIn^T?-yv|kh#jw(ntGE0NXRV#@}vF4a8LX0Ak1;=Xx$$L>cp{dj+I_zoeY0acMXUu1=AuRIysI$fb28!4$t97MfM)V`%daHzJ^-w&;{w;|?{#$P`{7XM76XlOph$9i>ONL3<X)sktO*vIiP{Q=MyvlS4Ym4hQXbGBMD9D?OvN5QanIXp~cDBbZ9VzABIkwlJr+Ri}oz_d#f0%Jf$~a_7N*~EQ>goiE^eG`frpcP3qiDlug#GD>lU<K5sV>XTV2eR_Q4|g&0}6KVAi`lnh6@y&#u$_sRzV_6SO9>jlWCWVppXF!P=Epg3q+tGVZt4oASgtTFd>5kkKn`#!nMMo!Y3CbIN$)C2cZVBP{5@HnSeq87hHIN00{?Bh)_TU2~=?Cfe#qqVGZoyz(D{OSnz-rFhG!Diby4zN&uI*Of}L#ugcJ=QSNIe6GA7g>TjA>977@{Mc9T?$Yd1snJ3+$mR3GQRn?3iBM%i#W!j1rnsKahFp2BER!WT}WY(XVc}EzQMc43uEH7lTq65`tJTH~pGrpv1MvL5!Fnb3rB+5vXK@{G6dRjJxIH&_Aq~(+LGjmoE3=#>$kPw8CB6j5iqu~OgSQw9i5Q8x|i8-ST5fKpyL_|hJK|#|tW$P{w>=yguj~!8J+&AJ1u4nj7lNoy*YMmsVbXJDdcnet5jzu&%;*BK|Pjg4mXYO0<&1zCLd-plPRC3tO5Nm<IRzMkdGZA8V96?J-Qm7Bm^DT_2s7rTDQty!MA}MZhL&3IeFrx0y49C73IuaIAyLGE8zRVN%5EE(QKn1u?JGPNKtzVt?&EoJk+pS{Oe?~J1R7{zYIV!5LLxex8TfdstKu16){C&w1-E{!S?Ilyv^0F_QLz+enBvKhZ8hmmwX2PZCBrws^{)0=<v14zm=Tyj5zT}X`7LctlWXU&QkGfy3#|c(j5qb{+Nn)_t>_FuAv7vz#rL(_GtCi3xvnr5+_W_qm*YpBR_qG=Qci$FW3~e*mMmr)wmM%$h%f1}6S}@TIfTxUISwDIm)~1Nq$mAa45$ZT_st*AK6CX?w|7^0MJH$W+`x`A4ZU*zj?Tk?{XD}#JalIITW0by9Ci&vyKK%Den!!;EMfA{-8Soz{Q)b=@W-U0K?A4URml+EFb(MizY_DHAU>QD@$Lh(78CS;r=Ri%c6!Uq2NTB!HPK$adW;jXLeBZSA4|cjU%0C8YJCBO>fS3<!`OD%-)S}l+5U)x^cBwd-gXoilnWmjjS2q1?m*y3rR)2t^lpEWyhS&!R0>ErawUq#4rd?jI+J*JY!j6B!$7lY-biN`%*WT+-%rg<wLVGQgn#eu&=RT@>L+?e%V-(k!U(4H#QN^?=+j5ne5j>7~^OYa{mgKOIF-<xJ;T1^Rasjgl@p_?G$AjJE9UFLk_=f(UWg->`gafV8$%zkk&D~w$6!Nr)W%qnuvMMWH=}kct@zwGKTpWZB04*=&p&7F3;YtRB!&DC#okhv@0a`%NrBKQor4egY^pj=82D0&I`SX96xv<x}#DvIAxRjQln4Pu^y&RR+ILPsaf}!R={LTfdBIi!hR&b5W5O^6$;|Z44QY8|sVZ3LuvfHs(BFS6FuUq_YNR%!py{bsfY0%gR6nsApdPDs`&w(;|m=!ATn5<(f6Yas3hI)qdn9Tx_p(bVKYQ(Vf@Vr;&=H!(`2+_g2_kH+AQwcX6lwembWWBA(fnfaf4@nfZzfNs(`rjVFt1G;S=jGCs`50+EYc+bSeN03?*PUVCK>|?no6C3>NTljnH5V7ZCnuPuT0YpnFR#waMw`8q3zYBA#r>}mo%qJPY_mXcO=ZmgfFc?W98|`5ko6JTm9HcmSIB?xI^o}a1U0p?g+tVeC9Srw0D;F;aNy}o3&IA@^|E^|o{T;EPN=p3hIub6layQEV86zwQT`BsJR|CbE2lHVP&wn2Aw^da5g1yH8)1l~1(6G<9RQnEDv2)$CpZitKc4`WMPXZj{nbxg<0q#~=J6xP5a`q{&n+Rvc@f>S-WP~Cnlo0-*6)}q)&}ahh@zllra!VT62jti)7$PYfQ_dt$UYXG78ATK%EsQ@PB)4SU@aUs5u_yp<)sW7@PIm%<Z*!0oZvP<5hxT$$n@^%DWoexE_*f<&Z!bJ%NYaV0T5b)FDn$ef&&DQsnO1wo5#%$;lSO=nQkI>)O+B1H;55GgHdn=6-yoN&$Ht;kNrpa$prhkgd28I6)9p&{3VzsMA_ggESLy735JYf)Y#alU4jskRf}m*`C<(vg%%hF%}@2}PiJ;7qn00=Ciz{kk8_hjvo)DnBWU`nYM-m}ztkN}g*jv&tNx5JH$cdJNx31`R>KH$Pe5-&m(Q9@k3tM}y@V67n^9`CJI*977{fGYhcxA`EIUA#`6htkB1?Ls3nM$h<rmE@A{DKwSDE>_iECy($e4T8fu^Qh=x3ao^awapEj7`2smpB>i3AIH?@RBDUVXp)3~(+0(<-#1_!B2lrWHld?eg@<;6;7Ui6Ze=3?*(v%FDTXpkTIGI0x{}t6AzN+5k0_q7qhytmy&cKU$dHi-8pCA2px^BrFsRT?g=S7*=};X!!%%N$9?lXy!i-yM@#+@T?_~K|?J)PdE|)Lg?K+;49Uy-={NN0(dw>Oko}+Oo}C}0k~tIE~-gt5oB}9md|H!Kzqwqb98N;fjimQH#$$hvY0@}(n7MlWKlAaEb$^4`mp*00WH?#TzcAL5+l+7ET}n8_M{BD<<P;6bvBdsIdd6%(P!Y?pISq%wpuE?WP)6C%isW;fSi@IiQI5i<Tb99i&5glT>22F=%>Yy&f(&tLh3?La3;z9@abw=qS~itGoj_*T2?Y)evlMQNJl0s44}qK5s;GrdL<Zi&{;E~)F2C~c%#%BcHpu*n0m?z-X8v>MOAcLRQJ^vM%<hpk>!@iqy+k1?}wIQhWkNpdwH2$49!Jpue%Y>DKHMWY@FxL?4|V1gM=Dgc1}WuCwwe^#gakx3ZE6i@df49nJ2Pm>>{wk&vXXC3$kn&$<x-40TQ_bKNZpCAR<r@meJ=r(1q}riSWP$H8oVDV}XRk&0}9a8Dc%H0AORSh31&HBAFkHL3`DnQ|_^B(>$wFsap0}lkpzVK4G1dx;__9Yij5f_wwD>_Zk#4x+X8qh20s+@(dOnh{F?{AF;K$fi9GzbgQW$eRUj#=AxWTzU{=eq~+?L1%$*;4zFbF)9e8R(#oY;22Z}m-djMzHWXLn7>)s;!x`sean`yHQ9eu;jOFsXypv-;VYGmK%0J{Q|J_0Vf?PKz-*@L(K@p~EO5;-oAPkpQ!;tBAkATqblXT|z&EO0)>|^&_eb{C(V6dBsc9@4E7cOL)^S@e3eX2j_e!mmQ_7Q|SzOh&032Y4P5uzMJM-yPTJtMudT{8Vkf1wqJ)JTV&3nZ4r!vcT>$W_)1is%P5hH_s~UHKxl)2$OOU%$|6u{)e=m9e6LGB{PFabWLmUU_Y;$Xck8GzDTQy1XA0aLH~0Uk%2viDe$qee9iQGxJIWEvro)Bm-vlE_qA5SPU?a{gL|AoBU2FHvHv(QRsClSHU?}O#l+gzf{)I<S?-r))8?qw#`H>e|t;0DQhmhQ;6_Kc$wOI?D^9YZS!>HO5JqK)@O#8f*SdUChX2WM^%~FZF32osFu$>F6J<wOj<spF&CTcUh{DXB<t%?v$2Cnv@tbWX-OTbrh3@m1w)rLzs+3SKG&wa#~ky*b^%Ayum+Ezl~jV%$biDydR|>7>O&)U)XDyKay(STRE!kVqdZZ8ozOUG&AHF+$uidNUQYc3Jr%i4<Fmfa=L;|`Oh|{ye|&!VQ0)RLS&I~iVn>Gkzy}NqxN|H^fSN9=eLFhj|G#6UxpVRbIAcMPGjm&?L4XMxDd{xK`6+E8%M^w_9IaEnQ`Vt0lAh9PR*M>#l7dO8GvkZMP`q~lb}54>z>?JiaP)RU%siTZBd{|t##fZE+0MXVLW&Tk*``}>$Mn03f*>2rbO3w+eE`t&(b1I<ArJ^qa_HdL<|rz?Np}jWC<K-EEelgQ@oRV1zn0DTTC-}~lJc$f^4grQwD(>qt(B?0cxyRJETzm-Qaa^t&C;*)^G}RtoxcYv46YG1_{J4EhgDI5DPscDt$vbC90~hyND&zo(H{%dMkARRwU67M=llCSFT_c@lVu-<d9FL3cRcTexX6wm4FyAzgC5_PnIeYsO>Y}S*z}iW7^Wv0sw29c=A_x8=os#vV<=1{Lf-%aHh|3qp-*j?XmTY$-H?&t6%|&-S7$bQ7c{^EPTG2L3qMVgCTSBATS9B8+ulVnMlq4}v(mXMQ^m84(wNRDhfe=(p)3|SSt^$I_*qmaILXhOlZf}9wk<e{?ld4!=JUZoDA_7aGhu8kGhJ*ALy0sQ%-1;v=7Ib|e<*)yW5PX%;}qAGflC{oc#(A51zw`A>pFeW9?(f*r8W<{s{6buvndn@p8y}{aUm`hHziZZW=Sc=Radd3)0($h71Mvn|F!g58NYpt;b6e8gedC|*g0o@X&)lG%@5&KZ>CkAlGM{{#qZbcl%!hWI`2z_Jip4Y(!<Dnai(5roOAlah`>PLsyqrF4S~3GGR_0$F~cahvCxh=<{X}dIH+?Qvl=NWC`dXJF%TFclL*8TaV!`@pk((W5yFXZ5R`*L5=D5<Ama!Tk`WORksu>UlE$%OSJLCk2M+^u);)T>V!iQ%fK!mRobA(`aqZI3#%o+7+LQ}n*_lUzOk^x33uS#lfz<Tuibq~+BwEu$lq7eY8qgby@i*s<3Mb;6oqF@pwpj&TDu@qKCbu>PVXYIHq!Sv{Qv}K6TpLfb1e6A%Eb5#Y|3j6mHyHW>oQ~?B#3fFrFg09ZA$0U0D@d7IC(`VxDV)V~y-k9GHd#;DWc-Qvr~@=eVyh@~BVFQMmZSj+nF`8I5u~6*L+nwOqve7jM{?X7R9wA?UQcjrh9pBnW{M~qYVS~+ju5`J#PhFF4{k8rYL{qbwrK%42Dv>)#%5l^?poGL0ikH9QKMN*;3=o&OLj0(+g%<msM4vmBN;6D527}9teZHapIXLTJC*I&ClHuQxaC0&apYr5yoYN6p`j8CVO#TB1Q_740i?QGWn>{(8O%Z~kk{vEg8ZMM>U1V;un4$$-V>L^ejM3U4$MiZRDqDLqs>5Iy?;T6kX%d;KOxR&$xjS$IiJOoTc7H;FdCqsmx3uorTxr(PiiKEFTW^YiQ={QeNVe!W*wOSOSr>!w%g35l|FNJ7*M0pRm4mShk(=mZJNHu?kZ7CR?b>HA5sEJ5n;w&;&sfwHJxD?ShkcObS`N4Xs3on`5k@9GRMxHOI?S*fGNN+`r(1?Q<BDqhPYh(a{~)&gxr_QIs~$@4adx~SZ`Sr!X(PjR>;XX+wT0?D`P$|mEk@_{0XNFGT>G+NZhP^M~ml_kttfhl*4ala1URoSTt{iL7>&Zs9-T{e;<nHCig^x9ic$g5K|!}@-=U1E*^1IAUO(yy1rOI>{D-3VSDB)opE00zT|9sN+l66fRYg-E23_EJau`=$c2@<II=q}bmyEEas7oofg}CqBFqnnnSHk2l|Y~!?-!b#3V-ap@ELCX_YEmolJ==zx!r)dax?qI@plK*E-%Dk0$a3Vi$DctO8B4*bIRmhx*MyqcpB{Y2B(hV1o1S<LU4)HD+G<f_73%%YQ&<1H9=U8a9=HU9rTi7MmrBRV3Ji64Jc2Ag$|M?lHEEC3Y!p)y8y<2GRfa<%`hW`((^iu7Wxg5E_JB=WvY#kh6CcULK8hTy(hW~jNpL*$MRG`NuLoUGZh}znSn7AAPLB%cm)Vutxa-c<OqADgOv9QB1fr!t2*o-IFn6}(J;n_%sWIz%~Eir4-SKF40x|bd#4LFb3jCjI)h?Tv(9KCZwhr{J7Nv<z-*o<2m2W+HGqX2Ou(QZz%<@QOO{26L${M7HobTJTGCxa<h$Ih8#jiatfmTIhrTv_OA!m;*;^WDInL2v&#cMyecsRSHVi->&FZ`oTpkGbBDjCn+Sg9Bk*cBugABWs5v5`L1EjBn9E=^;>IZMRXII_HQHKF+WyMqHBSsvbrIk2Y=#q?a{__STCQ6K&v|Aj9H(C|+s$t$nCS{6TaO$U3)cwyi<ncYe<-u~Qxd~DRsoo7}gD{l#5nLgiY#@G^_n5)u=2>E<U8fEKQ(RoaBko+(JMT>5cHY?3@iQ*G%y7kL0zF#up&Ia};(=MgFo_snx#7A{$S2z1N2>0<Tj&R?W|$_*AQ+71x`9kar~q;Q%N%p;JQ0<6PHRu&R9!D73owOqpZWm1Gx(~P?3@o7{hycpf=#_*dK|B{<tsD2m1m%<+X+G3XKd{H1dj3WcHh}&>Ybo(h0@zK^LL0Xq3eF6(F_A?QYecoIFJ<0_3{Dni|bh4!34mqLOujs9)W^NUT;m9NmIGw^qLz%#7@@7Q77jLEZ@AYS2VZ|Y|voJ?##|=*<^@x!Q?`awb@;n>JR*5RRJzws7H^6a@6W;R-9iDM=ublLi@Gh5vj74a1-R<t`_HTd)iqEpSovt96Zu7igO^~YtX>P2RLlKQqU^i+0Tr_?{H&F0C`v)Am3=i{_Al1%CMrcTj!g?TGn{jNsOCu=zqtM&B+8W;mA~m!LN_laX95W$l&IZYE+?uO8VYLr2sAE_qM2r{hq23pyT&pV^2f|-~Q}xC7{yI2I)_#9e*W4zw!>Q;*ZU&LFv+8kMtf<(zgsvhp{BO)|7M_mh0xJqS%mpx)dUN5kyi}-l0=cx~jY^i>>PuUd*h{Ge=~OaSS2zJ6XjJ_bjtnb)1TB68ZbW=bGcaOvNivL>kDE=zDpD;tnEg^QyjHo1!~mwoTy&;M6w>3?p$YV=DKW?mkl6hRH~k(z&O?b0TweOkHhFHlwNNb=A8wm~nVPecof3pSiS=#A-<ZUQ_URF=;W`%6N2z=25v$O}jV{YU@h?E-|I|6OqPN9ddv$im-E+Pr<|NTu}~XurSn{;CSiZTNUwOA}C-Z1B~p7Kt>*M47PAhhaxqN<fk!5F``KNr~Tlo1pb=AFQFxYm>0noVMs?oFME|sK796b<nj35IH7WctQ!J*jWzuP-d$U=QKi&I2BbR%yskn`5?P?SVwr)f*_X;gma{syrl`@LbD1onX+ubTZzvV?Og;Lzx1QscyckZw{Ouqij@XleA4wsgP9uP1zkR30(hk6F_Nh9ceMGyLXdd0r;t?AYL4df$2D#d#*G}s%i0%y%i@j##rwPPru)jUG<yp$~VUnk4M{`-0&W~Dn#(N-`wABc*O8^+uX`?$4&~o78!{C@hkjlY(uZDJGZL^8ZnwRXE$Dgp~q(lRtlS@#KCS-dsw7E5f@P|Xw#SYVI-iRTr(<!8dH4f!E-$O8#*h3oeDQ%a}!2fs1*WimOiK*A5+}Fn=oFFOrC8|A08NzM?uW0ltdt{ZQbS_q{&jAaR$$y=k+~%RF3j1o{cdzQ{MYINhqj~Cv5jWR%5@zMuh;d2-*GV|mGg~*^M4|=FXtys5DGATYbpU1VopfVWK7K0#=p+7j?w&QVd2%hCtbbbX5DAP)pq?s#9;-;}geYfMmiEH#*ABg4FD68|<7s=tK3=_R^o#|(ORa~Bzaf-mCx}-h-7RVSTWkD}={0T0g&2<P9Wgiylzp=jQ@}Ka$ciS+V$@yXCBs_)f6z3YZ|>`~L7SC~0=Z<5SJs=HKW=1GQK}j!AhdWCsQKF7ZOt)p%_sm^3!#?hs}&yxhp5H^G6PWQL7YS+k{sx9f;1EEc7~)rVS2$Q@>DizhTy?&xb!HP7rB#qlI)aRSKv30F+8Bp>WXq+Xl}lt&#C+*c0#wP5wE<4Shla3(u1aS-g1USM>P&9b3`Sa2PO0~AQ^ck^kp{c2M_Km+kY^UF!nIU*oUazZrk0X@^MNPUMk6HfA<9UI4b;WgDy!L1JzZ@Fyqt98jV=bSiVDb<A|pgD&8PDptAl_QCMzi!SxZ;)PG=)>AkfkM^bgBJ~iK@9&;Fts?McXI4^|<cHDjHK(FP=MmTb2bXQ=VKI_98La}2S!0+l@mD{Y{7i3zk<<Z6=IH1d1JKTsm1dLH|#A_W=sDz7EEIBC(G<wc|s6fIYAMbwb)RK}s4i;J|z{#UpZgkN$y4J?goi=Nh1s3`r@*DM*XfmIk0;2OFrCu~Kp^wAZY#dU8+Pa8ou`A@(a(oqWleP%Uq|58|W_Dc37U6y7>E_6u`efc!zVnUQN^6CbF+m;{@cTc;hOqwp7XfJv!XMIER*A-GyanAT(|bWSm*`K?F<g#5vgg@O5Lsx$YO&mx;<_Bt#SY+GQx=hR^g<cLKa{bR>-wYc__={}oE=3|Uj+&2`TR7UoGtWcK^Nr!{Wz`rYYQ{g#5^Es<UT692$csb;nN9yMDoy$_08XuhW4=OS`2O;+|h5NH_eMINz=_z3t6T$BSH-3n?_dv%2vg$7@3N-lbRGnHcYDv+j$_!8-tmrII4{UVHj)ZX$ociG(0QGD_XXoz<@T?@0E&-`QsOy48P23ppm+{Ui@UPXm8vj%EMfrZT?#VZfm;Z$)7#g5YAN)0|_?RBB<tz?DcW`cNiLEYiSeT$HwDhLrn}RvbC92Q-+y^HZQlKv5{sho;q@*s#!2=sJgRyPIsjR=!El8N#n}|@J{p(!q|@cBUvJEqVCLsL3Hs*X*&L~%S;31I<VoyRHVBuz^Fj;6)MOa2$!-gx9Z4#QZpv=T??BhNT>%I)q-ThqPLl~-I1z0jjGft%4kfKh|RjZ1@f+0_dN;b5lF4&Z(?8?FbD<%o<JcCU*U7DI7{L*mymGcCf2svdMuyEGK>G$&taXx9`Uv|SQ&own}C|S+%1X>(*gReG#xFlYI582ZyR7n=57Mx@dsF3+q=x&mu$BO$D4#CC8gzUX(MbJ=?DD>eLp3*`T?{7paHwC59v4^n7eqGT$o@*DFhLVg2!wr&y|s`g@M(*S470)iD+n`2P$~b$vnrR8s@SuEWv1FleUsc`9votpN_?=e0-!Fc&I^^-r~Lo8=4>DmAXMeHCY}UV1NvOkHo~=Oh`;rFfN*6s|X9ug+!qs(givosP1GztOr{YH0)wWz%VKx1+k2_Er(yJsE(8Py7qZB)t>0Ot#cVkyPg6<g!3LuNrGJnQ2C~TN2zC>Phn)_jf_AeZ<C-LWRPf_$4puqkH#XQgY({{BeR*JXJG_Ptc*u`oC^C&$c&ePnTVo61C8iHL%MjVfeaYRb1oH%rBZ~FAeP2*Dj^6Vh?fNeECmk{u&9VGAQb@^nC-qxB?VI$b0UzveULzjNkK4BfI>^<0DsuWS+KrTWWh|^v$8f!*`_9RC@61w6UtE$s)>M@h=3URrMe>BsO2bGtS$&B#7RMmgOJahy5H5zN@ZG5t~dw~8xRV37ph1t`j=YfHW_|0&$eK_3G-YoMEsZ@tPY2hLd3!23V61RdeGsJ-A0+{kOYA_!6o7xsCdpT41~%b8#G?g^6FQtTdNRu<`f<UkvFld@O!XaH=B*?Voo_tQ-vvh)SaAZQVC(g>D4wV4wER)vivE0BY1!fY-UwCF$|oHTmeAM3kjJ5E!)*|*WE3H!@^n!tIFy7%G|ZLIbLnmiJ!aHE%&bJx%>RN@0gi8OZ9DC^F9UI?Tfg3w(XU>&_7>$A6ql&XGB=Q7y>e0?#<_I<*VB7|HpQWA#)nVGjVlDoi3%#^xc~&Yx`~lnyrgY*w~-8dy`xHg%3OM$*ijD;CvTkfCKvX6}cC|C}xKRmETU2*|Bw2`Mt>wVpJa|_)!3ZkmZlpeINdAQ|U6pUfCp8qTCuMm~43|>tiMwC%jhoC97_$CFhSGrA^)1c5KcQbgUCLAmw^tW~$;{>A%WX)%TJfCne-z3U+if5W*0gU<kga5Y$HV?DIV9K*igj<{eNO$8bF-<vq1o%$xF_^I<^~54=n$;mNXr@i)e?%ODQ5jHFd7tm?gAn`^p~ou_8Q0)t9b$IsgG=Dt%5RIat}6$15QEI6#gLc=n!KEpzSX7AixXE(G4)__^)1P(}Z-_m?0NK~x4s<|?|Z0vrUgTM1Tx(>&jZQFXTZiBl2)`70A-J%6`RV~@XxO8il`<a@`F<lZe1u2$XJd9W7OY?YJCU|ggNY72z+;hVQE!DPMDdnT({o>NxpWfIt^>3Ue9O>TqzH4s`%$j4S$?Z&)v+rbf&c9nFs$6Y$Q=40t(Is-epp`AP)#Zsg>b4b`3^FQe)0QBCgLh-*PS<n0dD(h1r&l@bmALkdx#pH7ThVlJu_*mkcl*uV*KNLIb<FG9T5GxPj^(!hx^>OzsyYs6JM*)dVt3p)8#jNe>Z+?Ex1}KwhGV6Wh{!toH@D8cF=b6|ZBE#DqGbm8GR@>naCBtUmi?NGUjpt{8>H*iTJ}l-Fs)(cZCso)W}Qq|r?%}St?PPtfe}cPjX*77qhWi^$Y%1+#cY}Ka^${h=KmzQ+;BXZy=jw^a}!m=!>Ubq)y27VSJW~KBHQbAY0DO&Qqx;=yWH&9j>FxtI^IlmEV&(<Q#Tk{b63>Xb>GRDF8jJl=RUu+OYh&t*-clSZ8P6(EjiC;b<LG@Kd^KAeAnD+ZmPG{O;=0zM8$Mq$Cxf$5(kw2(TTg2%&M)FyzCuww5jJ&JbW%A6Bu3g&Q&QAqAXk#L*=N9I3E1xPa#NrB50A(CPWpj8C9%|0~yar(Yy!+5ex}1FtIpnBv$ict%|kq(Oi7vG6|X>U7Q?AQjsd0Op^vp)>pdZX=+_66WvkX?~8obi%2RYjf6xgcM1|mQj3Jd$w<8`xTT<w|D>qP2+jy+`XG?0KIByayx%2S#|DhX!MFE7-UG>Hg&mrl7!QUTC~w~jiWKzE17Rc}g;2yxF_d&Nu}=kMc_PW8n!$LYOy#Le1BjL9R9=UpqDLhnWkyuzN(w}fV)pSSZjE9+QH37{x=fl7sSIajJQ*7ZXfS|47^sCL2p<cEV_wZymXShb7K^G;kV+5Ky$`QiWP|}^R3;yY0S^R0kwuvvmj*;c!L@3o2ZQlo(59}u%IZr3i7-)g5%Me=2m+EB`S7^dkkD6zph4xS462I4U5k1TGRn%1H{xYdYPxDNwdq{HS;Wk3^VIME-CxYStg%&n&Ts7<KelgcIkl}erLK+6txFB>+-RV3zHBiIYq3nXn=+(kKDayApT4`^mxQ_NF8{l|v8r>K?M&VJ>ozxkb#-oct=-BbIYE&})xHglA@lb-^SA$|>YJ|HGJW0Od~elEUum$lwXs)PbIe+l->8Ikno`>!0OLRa92}EL1QLNnB#1%0_oSi<(n-$a#276Wk`X0^A&Q7Wpa2033^0&@08I^WKII$n?Kxchqf7*RG=()>c{6&iAG!w5HX@8XPs>y}Dc_pPg1NkE+xG%E@#u|caVwj&(lIP0nn655(UbeVIk&l{gp5fsq1Ku3L@hto&RO4PK8aZ=htry_81vLY+e{u23*!Z_c=8-0wO6Osz@bv3`30~D5ibBX9;k>gMj%UI>&{{*sG2U#Di-)y4`#|0cR(ELn>NF*{SJggP49pCB2iN%&)um*J4jR{yu_}_>skeaCDqP_Ngm%%{r%v~#EvnVWOXy)WTy|$ev@_!CVDh|=G%_p{1$6mWrzCin8DDWWhWJDV(|%73R7c1H~eLrErkt1Q?iJ?;0Z`e`X3Jh2^>@5N=#&hp~YlIUZ6r!z*bCv8mcyf9}#_4g+O$~^X9V~&3(=_oP925>vT`)o@l3pi9x)y!T5A973S46Eq#iyqtCYVD?=Lm^MXaYTw5{+sRxdfo0gDznITl6-G0SQ4Zr4w*xyLBmoy(w;v|#WB+{)Q$0Q!aY8y&{%Df_cIa?h5CXa+aQN~>q$U}3VzS&1PyhnT8{@QR28-p&v__6@wGq@QOAv(ZFr)3j9n7FP^l--+WpmVJ2{)l<1X_#yjv-+D2dF<F^?52+yG(JCyg|fjAoXK8<N1<uJ=3#kC91G0MXz;`@a&g7%d_ACc!3pX`F%cVkbPSdeyBk4Z6`jx0#}P&45dah!N@UP6Bg*!KQ%V)-e2<WIejo&#6{X_M__qBuH{B7qKq+eC@<<((qGCGtU=soGLPV$dv|JU$9BL#Yoh5Aj@rCLcz5qo}yc}J;1E>m6QNJE>ag9|tk*==tX+S*Uuq*^u&!*N@adD5E_qOe=89c8DK)G{Ver|iYkYBMZrvp8|P6-F3GvzeyJbIxgRXkdqo}?J50EDvs8zlH>r-;8Tmc#+a?ld}9+ZcjsgFXdfZz)S@=e7W>NJTGci#2iL5FOTO6Lq}ILhyRq^36781=^#R2TU47U4JNh0H|j}`>iya{MUu^j!`=B;v5piNWHv#pwwLM_623e4gL$>9!(h$U%68ArRde>07$VE^xNLCPJ6a-XmerGV_MCuz8ICKcF=sw6pEF}M5Bxe9$qf|=J-F0EC!A$4cbrxx*;K9pH}zcM~_)wVr?G+f#s<5F#A{+NV))WX~rSS_IJ-Vz|I@}MiYOj5v#bhH<ow=gi$k$*-L<3nsrAGpK>#Y`1_weKiM+GNnx~e!FsF_vdJfd&!9}iba9D5OE`4K0}tW)3*;6u%8F(&ptm~)fpmUcuqYsTmgI<{7sp!L!vN5q@o6Trt#OMM-cqeHN`fOlzoJhV5ahU5jI(*$U{#kuQb^iynf_exed8Kq)`Tpsd~O=vn|2<ZlxllTW`$+XRLxiT@Rfl@^vg^oX)0s;WK<|X2qv|ixr5voVIYdVsAT+dN(DUdBwrjRCuNhYy_NC?BrRIWS^gaZz+a;+mL7h`@j7%>oZ`w0<;WZ2rMf*|o7mGS0DNzXlr`uxNf6XF(3Nfjg9@`Om%|Pmde}()Jgqd+(96K2J&!I8Qy5Nx593&&cfCR{(+Su!S-ahyi6$@s<5%AIhtgY%1)wg~IJp?Q1|Z@c<uyvgpKcK<EH7jxKD}x6`f*7>4`u-2+E>yK*lY|LwB}!R%zEU~{^)&=;U|Q^0SEBaD;V(bor`}giSfUKl1>}sV%PeN{?yhlV2IdUhSLJU^ktV=HtwT|kn8$nc_C}jntsdlgWLmDv4Qg3@fOYwWAA`-)3DEfV#HimLf9$zu7cx2CZ{QSfFDB0(1*eG`M^LhFbHiapR#foflGur>{j2h7A98mE3cTUdBRl#hl!?7Il=H->`q`K5)m=m8Q&Y7uSvk21rt%-@J53YzwJS}0Zy#<S2|EGhr(i3_9s(TLodg7{8U?A)s<wbaRpw%pwqa0&d8h7TC<woTEeZ++w2x$RLX6W(<4<!dWZfrf9s(}mh!!(poibWqh(Xx7)Nt98iul0q;7gOgWt=2Jp*F7f1>+G7h{~>)w!leFZ>w_d&qv=IK)`7)zQXu);^T|+eeG~&)huP9Bm?ZOEeii@6}Tnl6D>`hAsm{EC%6%@l;Fg(<(I-Lu7-T!@i9T2>I3z;L77-AO)U9->Cm&x)2NAfbq;D4x)mhzCi7X!%jvx05fmwC4o^zf4HwNJ+*YIAP0B01ErYaJIY6Sx5xg`nm7>z=>&u{j&G}KCLeyr#?!aqU;M!Ac{srSL|5aI2|H83eDvk8yVL!s5Xf5h33NQ6N&~PtN0@7f`lsi0=~M$530{^LO=t_QP&pUXErT^6`QJQ?r9gPAWL6Sxu`l?y?stj5nm5<b8yu|Z@X8oF)^^H~ur=LKnw!~{_oe+*X82YAKp$c*aE?wM|J-81d5p-HtY2!tW8;^9Yt<!dL(6?o(q;FVv@h=5%I87fh~09aqvzH%H0_fXvX4;o84?D-UQNWf%?F|4q0eC1_PS8UIwLC)&m(A9onEoUZtVo7clvS5Cw;Ddyh6V+IDC7EzF7BWD0~*vgN?r--ut&3Gn)yUWN?4h$or}j+Dz55Sa-2xj7B?l(y!jym(42?30f$yv<@`D*u<WtXM~{Dc0@G<5+_}2%ugOCtVgsxJh<8!Zt+dfeZkZq#Z@hLPz~b%hv{xzv2^RH-~?J0QJN>&zCIw{;;1g#<xzO5Km8J7fst!*Qg{kB{f~AS2$nh7PLSi;KI{?>(F5Sr4oyzTmCIrmo@(J#DzNO{#BTc(tUx1oC)+2&XesAxFJ<7Tj{m2{#e;MT=acwSx_E@8ntg<U3K-DjbHwJTVmbUfX0Sz9vJpjj|G%Oh_zP1^Y^)dUkOr&k=!msCU=KX&lmVG2{!|f66hPt8m=Xk8DN4T}W)hr%@+2lohg?>`Aj}N=Xa4!Gd|~WTsrLp{dn~0BK4i8uWP`xXNOYQJ#a)uk7Zw92)SQeqv{Q76F=7c|Wuk~M?I(vC(bikT#8_<3a@$5vYr0R$y`#A$-A2U{y{0mPAdM7ui%;w-m42x+;Y~d%m_SW{jYxZ<mJ#fJB8usu-{O?&tLqG$zJBtO#a+noK3~O1Ps-_RIpH@)6fGs@YpuiCm1E#_Ov0LQ{a$`{;426?U!{rm&AZ!?=VDanN&Dez?sdh>swSw>&>!SvM6dj=6$eF2A^k6*pymM1stWBG`T2@hg7-ys3b?4OqbU4r7V4^%va8FMca2le<m+5%nXwmEZ0r8aqXu4T9F-P)`w-TBzZm|NCrgGgI!EoQJ%!OZs_a+1p3&&zN8#U%;}RBy)by}&Ur7wl`_aA#Rm5q2;9((YrjJz#43z{gGaxUp62Q?6ELzPVGzdp#RZ?KSW1MYv+QYu*dcPQ<-_a0?f5ng4V@4S-9ghpND|KjmJUO}XuTRq;6S}S7Zq!!&R<|)y&%;!#xKKZ1A^kuw8Lv?>Yia6j8uSF~+5kWuZU6uz0F0im-!b0<(krv#D^x3>#4QW4ZMGqb$Z#Ql0CmTHv!Ro(Vcl%Bq$p%4wln3=hnTx)MT4G%qoNe7B8QXYoEoM<!QN+%Cn^KB(?+zMNhJgqeW8a0{bO$mW2IAe=9UT%cjE3m5uFEbkT*9}&j(QSxPYmtT&Qw>b)g|@u#x{!zG5Pr+i(6<bS-bS)SV8gSP1<|^0RkbI1bV_F1b67Z)fS`gg7?O%&_pN<g&v?$!HrU13y1O212D%fSaTx9i0-RnaRraRwn9J%%bPJqA&z<7D0w8PTF89>!wI0BDErGAJ)234#aUTTmk7kSYY#e6?7B;!*(1{OMpw13h@W)4%eh4^6Z1nO;8KjWbyrA=R;=tckv}J9cvc9X^3h<AdJ<Z&HUrGVPQC7SFZNp?O<SVVw*03N9EJa4B~Ihl;s1}l+fN0LN~Ormxs{qm0Arae;^qPe4wJug*BQTMB~c5WbPvh7o=Q>Tc%?#<k+2#v^7~})wPvMg380E?8Df*A-%ML1#U<pELU^4+hEYwB9?_yt$ziI3U;O~^oO3ADQJSJY<7UUGU@aI@D>iOogXmvMNDQVX4o@3EJJz%($?jdqA+2FSt&3;{wRYNjX*ET%>&0(MIopHv4u4DS!65w!!SN7C$gw+Y#R16j|}+to(Hl;^d-DFaJ?v4oNWM`Mho;~y|?0)glS5GuH7@`YsRMx)ffXI8|WS>DwbjGEp7qj5AtYqADy{Tw7q-0a+QI_HU@QwO?<FN?Gl0_wVgJt=*)8sSG|ct6`*Y!K%#H50Z30Rf4rOb*>Ai3Az9T6Je<U&)0O-B55aAb_q^5j#|yOTXIGOcnsyRfG<C*O$*BR^wi!}wYEtf}!2F?ER=&vzB31M7Oy8DH1N;d(nDLW&u#O_1B<ihsEplh03N|9byhPX<&b|Bxs9d2!iOnBTyr)=0Ezl4@Oj2|aa$|~wlgE+M9Vyc6)2ZOtqQl!hcT9^GsrH%?Y}f}YSKn50GBG-$YHXC!_jWT2%DG$~|12rMk?YNEkZB&=oP;{dWdR)l=~;{@vY=MN5}GF5J9H&eiMF>TQZrT|iGY_2b^J@M^VbVD*YcWx#uxxJ;|n|ugwzFZ@|wnb3Ao&v#I!A~20r6NM0rvE#s&VPmfl`5Z_K4LA(m=cVcQ0s_EIW-{CMdGtv8r`4)-?4z%kQMX1Vm_CHK1533hd5_Vz|!29H=Dq|SBaIGs1;9MMDqQ4Ay5ksuo7T8yTILv~J7yrlDrhJP7d*eqJu-`#({{4Bym<!gb5k&7&RG3}@eOxmv;Rh)220ocC8R1Dr_uc}(3UgZN;?N$0xSqkYKPX4x8v5|G`*a*-1CAxya_&f0mMn<POT&E-#*Sx#_V)wc0v&|$G2;p(3lZC4lHGqqJ;b4!JNsP2Ke67i=J$V_BWYidGBasJSCVcAjV8j>iBkd5%-c?#kE%^d6l!36hHbjV-o90IX$S4r-pejR<u-Jo$6ukKYQ}GE7IR~-Em#`iYFNvdotkeo(+Odc-Hkoo(U7#RVNrP_Ed5m!myKjvoI5H~~Rk<{MTw1me|JTX%ztWOxxgUb~yy1KZHR`oTrOx$RA%f@hDZ0#8$KzH$+0A-P1ZG_&JB9w)W6g4`L5;OV*EW?*Kx~66=VlyMcFpC)y(a8m5W!L7NTOH$VraFG#N4XvSRJVnGP*KH-kw^gAY{y@Qis>z7r8rBfg?CKrqd*;eZw38RW`S5BOApEdpy0TWCX9&ZpkckGbGm{fTKm}7jBYmLryZlG^3^Hm#4!yrLUxZNTi$#$CS2V@W))2{8Am#+CgwAv>;z#0^yqu<GOkUb>6blQS7INuuNOy$^*hq1oix$HeF*54n3Cvn=*g}$ve3NokbpDp(u#0xP!<$oW`}bRKh<|Nij6^hRkYYFT(6=mQ!#)hUVu0O;$s2V|hA=mOo~hDB-&;b<l~h8jI2LnXP{&bevmK+;9zAa;y%#$Yc8WV<=zXlznmd<3~neW3ma?RBz1^-DyhJcG$eyzE<1DCs7?O-O=wL>_bm=%saYuhi19t<4?u@Se8-MQtTDe)|zb6D~eSmHzH&T%3v(Hz>fCU-Ylp{{Xa*|bxAnctr#q*Vhm=gu9(s%7{7v~`-kc_C1)d9Ac{yj*wy|tdM5s*R50QSVa{9EkMZ+gf|xvD4+or;Spy95yrLiC`=0)^4mK4X3Jluhbh6e*=In78>4PNhvUnyMAj=E6v&!c_RXnCphy2v2&`_m+R)>NF-AU=)L6<RIW$!bhZ6a060xuxgnPqjv{qkePqYcwob`>O$2X!L#+6rR9=pR0Mr{5)_LCt?82=C;faQFgD3e}JzDQ^d5YIqyb@jNUAGI$IVPy+TtVLL2Y0(~<>Hy#VEF6{-elVxPuiQurMPY=iJEfGzJi#vDBkZJfNE^|uL`?Gge1~{z+XtRvwXYD%y@YL2&rWLAfPz~mx@`k3p-UIxXk4g=Ci@c5O7$k+<5C&S1Rg!h-$>GzDu0=pkjm3wW8Wt$r?HPV1=|fuVF7H&}SxeGzy5CXFoO~*gYBLCUCY5<X8DlAfEr=I2ER<DGIw(8~IH&+WBs$zkfcp(~gW&cF&{VZCmg#C}Y&B^RIuri(@CtWZ600(zi~&6X4&efaAxgj&Tsz5g2$`HQE#eTz*;6}JvMVXSop5pxN9SrHK2el%607Ih+k<{!1o=_5^9^hKl)mXXy7`#7koi7r!b$?LNV2M0C~;n8k!Q~tyh{42q3L^{p+%aWQl`PLAOy<o(5xM`?opeU**oPTl$uLOxdiYK6^`Q){+82GfRUh@+NgxZU2#(dCUfPLk)G&2k*uz?UNSEiBP(jI$eIH0i+vD}c!HM6SUsnLe1R|>k0%8{q>NKI1~eh-Ix|fcTvF>O5RwdCERKrZX*U88>3zQ&yF}fdvfEXauNAat7J+VzZiJ$;pNoNkl-URZM<FiE(Mcr+)v&ZayGwwBq&$|UJXq;8>Zx-P=R%pb<idjWq~bZH$<R@NCKZRCfxN;=!0j0^0Z?|PLcf)S(1S(4PsykN@-~|)i}~$C&N0~V6fcyWg%yDjQkX)Gfi|7fUZZ$``%~fiD?~<GqLUMh2Ql;KLa2gDCE-;aqV=uyUVy`QL}iNRG5JsI6CHTQb;p|o%dT@fAWfCmUd-z3X~B;_X`Bx56g7qlEe>n5LeXU%d3GGQGy{rTM(ytsNp>FUszC=2Z>$<dIVhGPnKjq^Mn2CI*?p>16YMM7RLQCCRIFhG-&@EwKL`c^7ETT}&x$a{GdxCYnmYRa1~05Y2+9Cv6<1&D5izLpBq?&;KR3ni#nZaqDtZ)-7=zick)_L2+7@oqDt5)%a2=b99q(upjqtTNK?OWU3ae5reIsb0sx*!odDaq!9z^^9d^wfs?||j2d{^JPjfd>e-#e;1wg{&vS9B^Xz{{8yAqdk(c$pee{p`ixa&a)d!D>8$Ug9Im1_M>=l`Us*D&S!etARAt9=YI3e_iB0^C?0NNP*z+SX`hMu0>V!m7|%d);jn#On-TCYp^;!;-BYE^x7mY8eaOAIyySST6bmRYgx<459gkU8S~0x@K@Uz&TRzaxz<MXGtkCtnGJa?+X2)5T51m~)|nCcw%@s;0@>DVXO*M_dA)~0GkQg(I3?jmlLW|~dMGF?)heOqw8oaSOUld#d%B^$b-i^^q`#nM!eak|Z6X9hK!S8s%HT%qDpX~QT2!Ob)XiTWyC?oe3Zk=+IUOCO=adI05@&|9nr**RN|DVl8C{+qM};2lXHWWdop`|$dJiWz`sy)}j(VW)$Aa)!Bm(j%2cjJNPCHAkgq>mVm$8del>dCIwJ@3yx#~PlO9Ettgw@eh^>jsr(vluicRs8l5);d6QqjC%7h_+%+1p|)r66Tx0o|%mr`;V0r`#2AT5B{vupN}G!xf5OuAJY(k$<?)(|CZ&E@Fc-f8ywYO^HSmIwk*k0}MVx2!i(PJ!`Pleqs%0id^$g3&kT9XVlZ=@ddxZl*U)ZloXH-4>(1r02%TLkYJ8f2TFZ2#i{^S^=x!78driA3^VpfCgP=d!vVX92B1^yrQ$W^>l&~SzT&RkF)j_xP^2<Kk*1n5Zd=8Yfj|aSI)oj&G(o{-*)Pm$>Vd{&f21iomJmIHoNJ0Lp;Vlcwxoub+slyM2fL*np}E|}erhA_%rMwo(wGlsHXV=P<lV&QO3xO1F1+)|O-wO!v>S;jJbWu}Ti|Bkwy=5;`ZW)X2uP7np$1iY<s0G@l+<WJ0xfqJtjwhs$?W4-iGC^wl}PZw%^_j!&ZP#fkMg|MH$ZVjo^xrZxywfP8S9!aZcjZ7P%`icnX#}9&gZzg+=r4eith5H36vMc_z!^t9Gks-F2Z^H{9>sOI|hxdGJGreNng`%NycQPumEVt+~zLg+MJ!qP#f$ib0<)&jQvTal1DY}GG?k~1y(AWUdUOSvAkYK&2hZROB7%Y=}C5kh(LrB!;dOeq%k3>t>#B@vW6|y5!7m|kFyOs17wL9N<jFa21O5mcc4iqa040h`?%^}tjb497iVul@h`DdHVm8wwX?q?S7q_w-YLlFatD^DD(6j?Fvj_N9FXS6Cek^-qX{G`*R}%bc}CC&UHFEeR}^}ZuTo~`j*vtUfaM5g%^><cD1xwGGbCxnTumB}<cB3SJ*|AXfR+f&c!cy2o&y0Dt9sp?Vv}s8QFYIOgyO`2OMWKK<B+;Fe-=%UCO;!S3JDK#U4j8N2QGx|^$$jLyHEd@GoA&Yt*-o=z{=gE3FG2fzBRePjy)6X)}i(EWl}9;g|y$YVG&l?ZFh(Sg&KECk_MHVSZUXyps1)OLA*dMAq}g9mEZ24z%r<FktpiAov$b|@(vZNQrDy<m#Kp<Ur5oiQgfqI#vac_P!^fhQ}eWjw-eaVQydYD+R_}fh_^53dyY&>n#YU5jey8e9PD5vJpi$M?Y@!SEqoPZ>1~dPkI9bs^r;}6I6%eg!|QR5q}&;5dSK0MNd3s8o%JxfnaoBTO}PE>h0qKFPq548JfC0@LR4bj1oA=l1r;j~+Tt@*1BQ^|Y7)U%eZ6Yx#EDlkwI%8~@oe7YrTuOvlZtn}pYi75!LCB9@QI>jQB>+=D+ezbNfoXXYo4Ct5zz_np?WSg`0$T9a3G$Xof-=Oi;>9?;LNw3<N<up%kb#vsT{x$Rtb6bcg{PQj&~F}ikHw!MeqH}PESF<C3ByYhjF@EFGfo^>}Wb{2~3aOQUkb+Sf9q&Qu=lD=uB1)6?679h}hDZFOoItWP)Dhz8tec^~U`c=rn~9k=G2ISUK=fvFai9v!x7iU&Cr%X#D&7=+q=xYKkGT<)p1>*^^?rKmky7wBtF!)z)MKD2_)y3@`UdK2;#|SD&sNTSZq5%G_iWO(ZaTL<jn*B3r%3y_H%#kCBExFL(TZK5{B(!UfG-dKO5QgopzgoFkx_U4qDfE}RzyIhs$1Dq{8b6)b&b1*$3vH=HTHP(U#~V^BxuzbACxh+n>4MgSq;;eRlgvg_ubi%m#LvS>t<#ikr{ihwo64Mn%)&<O>Jg6IIx@~M$ASKTw>?~hO8(VQ0p(MaY&kn2L8U~cu9O?r%tlB7eUW!r}pr$75b>DO}rZ~4%8z-F#bgH3`16(*sO6qpy>3a{Z07V&R#yWvPQCnYG9vkTckSd5#hHZk5B2n9F~R2Rn+qZ>4W*>A*sov&28+Rg$1LwpGW!^q)?pQp*C-X=gIvSs=^tRi!g(STj0UP&69MvVYU%LipdrM%&9;cB0Dny_eQ@e}Y`7R@uc_*-;??s%j={ENE?K986R9-)S4dqS^$BxP{3>BU*jqry#e-B{AP_ggW#qf#R;{6mW(3}xsh@LKi;1Hyp-?BsMPxk*`^2Ukii2x#@&WN)NSq7||-?<dp<eq#H(A5`f?t1Wc8Al^~KQD^n!I2x%i>O9_nz-AS1;d44$a12u)YYOYqlv76c;etzJ(CmxizsozJR@5uIbvA+NM2<dCj~x5LdAVT=;J(Fy$U!=}+$D{&(v$)Rp&E9BfoiUHA@926|F&GF{Cwn=DK0>s(|qK@?UcOy2=+Au>?%*X)b$%=j_L1ozW9)k_e{<FoGHJkj#$o|nM)S)#^GsGG7YfBFP%q~ychl*P;JmL3BfxKV{xA$Sz=4qXzW*pP3ZNG?Z{IGn|H5;>(Bucc5~jt%jcb|*$BWqGp8}c%mGy*6<j9|kB6Z%@FhwQ@f#jm3{y&j!KB$u!pKAQ1_{H>)me`7<H%`%TY!9ClTYgw)SAZO;Tqq%n85I|;?*Q!96Gmg8LzV-bP*U&{xel<Run<*q<n|#ob5l%X(*LQHEzpd)^uWy+C37hWMdHK)YIjCkP<QiM(Gqt3m69&#WnSz$u}S(Pc0Q64T?w|XsPw!6RGiRMPAnzCDGdGILbB(<oh`wqF>n!*IIfI;)8BXBysZ{kpaGEL*bXp7KnH$^R_E>{ub^YjeSigB-TQ0r7R=t0Zh1-gUg)NS1B1ett2PYLiQ|RY~lS|=EKzDm9^hj5(S4rD#`+wBofkBuVREm0w>!;!b1!G>)aUW76KliaYc`hXKzYFv=5;7b>oRJF%gZfwKf=`MWbSyVc8D4Mm{hrokmjhWYY+rE9y*A%+GQG;o8%R?pgCwRUjh~5~}v*5d6*xK^5-hpq7j(ATMX4jM2zIeW_YP44_zYAnDpypZqe?w*8Dp;FPzil>6X8W*-1Ble??jB+r?o0yD61kwoYuNhEz|x)``pg2y09-m4t>{-tVZ*Ce_(d1nX;#h%D>)Jse$WVyn#+C>80YkDE_!{^>szi!wP%)MIV_uZ4YKqtt(x*_QA&zz_Urk_2}m|qcOui5shf{9muSzy6HObT76bUD}DJ_jQgyQNIW<iH0?Dz|WgS9B}~;27kUpob$Fn8xIoN3HX$vhx5?))yo=;sx5kan(c7Zp5fdV4Um$Jy>E|WSbm1(jwmWgxZ{*{zhJH&EwGtq!bDy_A!-=3l4=Z2bBia?GOsb1wI+IELO2C3P%;@&G3vp5)Ty(n*CIxl<5guUNz+H=^{-oi~F=GLOD_(e{J#*zigm$q!&_h0I3`GJO{<iI3{G7H=2gduaSOHc1Qg@OV<PS8lQN=dV*-o`LJMDBYxL#15*5G3N#sfEFHh2zW};_9M>9;(-&T%0<E14790UXX(+Xo$)79n0P>U=hhkJ35kSq#r{1uSDv$p$?iL%v(9$Ju|HAf#MYQU+zja3TOl8HQ8HL`5lB*);?`8uZ_mmi%)WZLv$>-NJIe<L$#fdkDSj{-Ggk|b_VAckzm-<1#*3(LX;tqRM0P}=Di|cMfeKePAE8X?f8%zn_)dBh1k3_7JntInBH^W_U?6DvjRLqZ|K(e3Fi-YR~LKW-;@Jt3eQxU&E$}ifcT(||(-wFZCw}e~Q(J}eRoe_)EckH0oXTeFX2ER*1gLpv+QlB3@HHIG4lnJ?*9Yl!&2#yv4KB(__ZswrLO|1c}5ft*n=t$zBiiF3QLZ}6ScdgLz6d;OVQWkr#xx?GJUI*ZWUN#zf7Di(`P`(|yo2C3s!Lf}5TLO?L_%sJzKM7Bd(dIvETcV)^XMseCCDaM+lBIEoCbJIEwDMz<1KCda$XTvxs39E|3s;!7SJJ{`w6Mc|CUe()wX!Bza!cH%06!ssprHL^MoyB1ib--X_H2uH9OxMRD|AR*3@=>87%W_)O)|#x;*%xNSI5!k9}U;U8fMmsNa~wy;G;sDUPVNWVXcDTa>s*PDmbHZ*d3Q%dy@ebnoc!1Q5pPfGjY$71#-<x?@#<<)?Udo7}}_~+@lh2KKL+~6A^5h0ZerVaOM)nsJ?X}YGUM$M2J2FLo~<p(502n6M7{~ZDI*lN2EATxOyxWZMs*qQ6ZnQv~1=<l`2X|c&1iTs3Kgk0BrMP6QMpfA%+EWw?uV*Xnt6*Qip}GvH>;WEZ@~<azz%tZ(RKs(4#n~;^F5}*;j#JIRAjP!Q}_-F60+&z&~gcJ(*lWJH2o&gE+74@1vg9w&ncp+q6Rp2>jKIC0q=@GWf@){hvfM)aA{PtP-;0`Ka+Jgf2rrEb|mZL5T|kZ5%bVsq*YdQv}^BA5m@UhfrUgBJnakv8R}j`M+M;vE&KJ@wdVyVn{@DMh7b^*P2AlxY;iY%{etsq`TDu@w*NDJ;V=dGQtp_I8!c<z0n_cp7FV}CtD$|BC)%RmYw<sTGKr!Z@Yn5PE$#CNj=|Y#sjN{ADMwsW<$al1-~2oyQ9LFy-(p|KBGEoK!-(jnmRxrk<LjfN1ilYrA3h##6XkB@rJ~+)l>X5J85w`jBt%v9{vbfYjyC`BPBvS>PI18jD2XTox>Jgf<Cy+QVZXQAD=8*pOWaOW`JhFrzD%FyVfh{3SEZ8Dv*1}B;RYW<5=Kc9PsFssZzgzxa!mUs%SxYqv$ga{_?$;Mjw)XZ$)U54F)+cj6(?vy*y+JvoJ+OAUAzk2uWw;Yj|1Xy3*`a#E{mHvIhpd(+#jyd739jwRtW1Bv+sjba<aKt<Vqu40S`2&~cqk6#l1E;_l8;L<sF+Y-7joW(Ml`aT4W?9esF+0MMrgN3-|_2X<ts*ol<BGWz`Gi0MT;#1H3jycV`%BG*=yM?={9Hy}D-UowY>OudN6jHZzMQ#CPrT5yVpmxyZ%^#QDh{)9o>&z{DCighVWuuJ|6m~<s(V=p~d#=IkJ+q9dcK4oazdKEA!qb*%Lx?AyJHz=^7<#-83H&mNQ^i_T)j&~{x(QvIXWHLY--V*LDZ9p)@v%3V8JSS8?1-!Xa(b@LSkVFaZa-A9_jcc|%WH__k%H^ZAtqSZw2C%{{e~}$&PmPMlsaOUdHWyA%-L+^lfu$)aimm-o!`=Oh;yc@(cpDg1U&&ips(5c-Cwdd22=$Lsf&TNxmu}du7t1bw1XxN9v&^W`5~>Xz5>?z`exf5AEiO$_uV`z&FXVa-=sGYhVI3Z533mL2$yN}0nQ56>F|GrF#t~|nhM=L&08o8-FXE_D9AWxI-K|oV7*Kf;9Qc<>2~(6w+2$Itv3&28;uikCE~y)jpx~gKF!2q+Czhc+pCUSwAe=^@PAgzl(!0EN5n9;4$t>nOqfCQ$BRT&B-GIBHE}XkI!wmD7l@*qA>x;gAhc?o{J%Y5u2K9nv9XHE`5TqB}a>CLz0z?630mwTgnPRWsp(7K8O*8KUaUW;Zn&$3}5y&fvAYH9>Uz8b+VSC*()cdsv1vcS{*02xq=nOU#Hk|}>S>o!#T%mvchBm_!(<FT#Uk^ZXV3`gEUFUTuYjn|sBC$$z^})Up(=+Bfe3~*$Hkr~9see|CPdB!?WX`TQ;1mm2JzX8%?T!V{05XK{eD)1dk&<n%E`<_EVocMBQwoNDaFeM?pS~d`1BOJ9&G1Jw=Ys@l6mL@Y{t2>&j*5D0Dkg?BKma@${uyyLZlxAS83NA6U|SROxo0lW(O?%-;za>{{HK7l9A0!bYQgd>7jw_xuWuF$#v0k_R|M<YT!Krqbq)*snd=EqsrvV*Xm6t>u2%D@p1i##J!R3+A1dUu9~5cVJhNkeqt0CuPt)1fr}rC_0Cq*)9MwQQyD5Y&sW+###!)jrm8U{V?}`*DNFa+8<?#<(V?qDCa@hdaY${yGZovgId^o$I#0(nEYKnO+z*!&QyYD(dfT!gFRdcWx6YnD)Xw<Ni{rxwDI6NQ$cXy`QT0?*scTA;#fhOOB%VxWFW1uA$@16OYN&%iyDI`G6@^|Wur6`Idd{W?4S+xm~b*qE#^#3RgVa|pB89n0W^t32Xa`}@KoEmin42KLTqhtgmlMaNJpvl?ciANgvv(A?0Wg7tqpkS2i$vjNB5fk{rZ((+XrG{u+*_O($Sty7H#UG0J6s>>tyDX`){ZbA9prZKuP<=&&>)%&Czk=B>y}2bqbt`xsC^~vp!#H-&x7aI;U;JEMWcKt=pSX~#rj->5Gh(PGDiEdi)2LQt7@gf_Sv$*u?A4-(R5Fvwj{%H44Gw#o5SWqv5B{5@a4k&uS=2(-7ksF^U#CD8^}Xam==6U+*EpaRdxA>8j;_@$+#HTYQ@kIBBR+fh+cu#_tC@+vRsCnKTZ?s{i<$^d^>7l2p=K!#*S9g8q9xc+OsZZFCNbbY^UHHsN8||5Ti2rX8rI{4(M>lf>`Tp3wQQqlK~pB{SHJ{h7qGIU^_!84K;$GK=Bh(R6qbl1qC&suXC+~4oy9uS7H2-7yqQ8b&DNNBVlR7P8WxT}D&55MCn*ofdndEi9R8kj?W*t5fmvhC73=_Nn{bI4<cL=COZkxuJwWqrNfafz?PhMNXsNF2nnaUFMEyFhHaM5S!6ESqQr)Q<P4IFJ#WNwr7KSGuJ8H8Ko|2AG43<b?l}6r<$qA%tv79E0)a}AXUp%K!2soULo#b@v6w5Z=%o7nw=meEka3L#nv!OR7ww6l_T6Z3Olhgxz2UO$g{0MV)+hBppu~#EhRhW?&>=#TQ!q}mx$J|S`<$=1$H*W2)_dXaUkQagQ%K~s=OmA=vKSPp%4kzC{G;#rNmPZ0YlwdKj$H!s$%E(0kp}w}QEhtp2X7?^WbDkvaBemEFG}RkInyn2GPB!ZnZ-%FmNTHTUIp1W800pDMh~v7hB<Mr3Ula9<l0;J1ft)%hI12gzsV}ftNvtO;%hAFisKDaDlm20fK)3zr+=*;|FS#&x44>O-hmb%Klt|k`l=8hq!2nE@g>yMEV1gvYfoz1lW}k`200ouaB9{lb?VW)XE#k0ptST<koc)$(6B<xM!}og5H!0s+PB+R8cB5FvSsV%Z`2Xwy;L28`%bq9atUU_18m<3U1q`|OJ;JvZ4GobL(8F5j3KyWv93vjv7?d`VB8mnvk(1jRaSL#w@*@xTGiew(fwRW!4c;kcVQ}DN6aUR7RhYDvO@A;R&TSj*j~=Ue-|NVw>Fq@_{PhbopR7S~U@kc7^^SgD?=+O>2eL@ih!s?yT)9N*ms{A%3`$|AM$oj}l5_W4qq!@rgP`MHMNDL{A*KSE9mf<5tsl79Jt?}-P=KE{Qdk~LHzAdsA*3=xiQ@n}l6#=k<;7@%Uy0iDO8m?#3CsKn3maAvw$8nF<qZUY?Z|N8=Z^l)dK+w6dPFLQV8W^F;7%V~4UlVmDC!=+D7qr8b`ZvXOOk>Ggc?Nnt+th`cZHmLAeJGZx<c?7dQfHxF0BWl@B3LStLc7FbccmyBI9SAgB(|@=3j4nF-y=)aHVy@)1qPAe>xMU#e?~01WhBcbu|AFzLWbQX{n2r!jwMP&g@DKM$olrfB@SarD}wVkwZ##rzd6s1Ew&hu~U2Y9uojFg3Dt?DO?SERE+vc=&yFgJ}wdZCxDQPUe~UP_s`}NwX_%nWwmEDW96}vxXxe&#=@k>fR<J3HlaqLNg33q^;$^l8<HM2=bBrfvhQKppPm87`->F-Jqh5OX5`sv*IKvAxsjje^}S*<tO9`#U+sC804+Lt?3=#FZ0P70@K$qZuzzzBSVTwK8Vyccb)I@BL`3)xBF@z^I!sVmq$)vtg2`bzWkkVr7Dw@%>f%qsJ?HKdb-N4UcTeE+nT=hMe|6LL2M$D)dI7W1Srnim>G;-l2{<Yx=fiX^%p?R7dy?kz%C(dyBCpDCWts>%dj};vv4JIL7N~wOAKwrelI`X1!_e#l|I5MQ-+vKlhLfA=y84!x<X;&r=dL9_Bx&sj2u@d%LxX+r=@JKbm+iWJihHi07a5xw4VBfZf(OCloGV5L*`dVXlGr*r6Cj7Om^dsQ8SGf6<Vk@S&yr_j6Cpk;rf)ME-!h8ki)uoOL`8Ik)19VZe=r9Iax}Kh;b3agC`?{v_5vmsrsBmgW}e~-2R!a2DH5cDHI49um&+m@6mCZ4;}E8$+21UpBt?Xv-16koB}~H%SiQtip8BTRbktW*7f$#3rL;!jN81JzcPeqf>Je48Wv4G^Y%;0EiPj`s)fYjF7~{m5AyhXNTjX=nCoiL;p%cMN(P-#?O9WDUKs`YxFwlj?`c@PJgMy<)++js+nLkjpe~HNm|IFWcF1^#feP$T6YjuU=$Sywb)rH_I83Gsgpsw5%n_gOuqtd9dyKZ9%Uve?h@Xb<~-5F<vBzII+pimTWgurhQz#O4St;Las-+DV>85~2s->_(8V5)H>Bw;DPZRJzLsb{4v<h5(b=@?QX44`R^6m`03aKLAsi!q~Wv!@P7B@_hAE`a>EW0*98xDXG_57%MooDc9w2A%QqMpB@u&Ov5G_Ekuv4R5C`PSTh#I~19e2IA~y<8Px@K+?R=mc_?pleY6NKc>DS;L^5d^A8k6ZXm#65Wuomro691;CHA<KM}Xd)&^{0jz#1}rrxdKhW2$?fK?@kUStPzxYfr_kI_^Zr$Y^jqT@J!0Ks*(*;M%((=ek5F4*HGbh8yxzeh>0n+^b=)?7gy!ZS2*DMZcM_3RcR<Nc7$B8hhYAenBg77Q~8R58ME#4Om-xacZFQDj;PIajuTsiRz0@v|bjg(PW44^%6{bl4F0A*twE)C{dEX0yREvI}mG`^*(0JU07=*w0-_jq$>K&A7uJNB5EBDHHCLMr5zzuI}Gz>XH4qTy@n}K%w_iQ^|XRD(G;6@Sb)414tt0{o2VSi6e)yPwp0`OiCy^I-Ur*hW|O*mx%$KAdhIugmZVhwfxAfH_X>i;jR%xJ*L6ME)>B_d8;GufQHbf1)&t)F!B6U7i<VeOi2ZY*g>e+%@9;(_1eQYt!t~=Fi@oD%*~AdIPf<@=ZSL_qFjUG+{{FA9BYcxn45WVwtJy7H={$G@T**ivw+6L8o!}jO`2<bR6z(rQVmIyK6N;3e<_fO2<HW<8t<)nmeM1c<oH8{fErCooWSO&QwkuQpJ@e-_7|_{#XSm?`aab7j(8+#uA;7)Q>sscUEbH@?BH!g$E81R@qZD>yv?mj>cp_5FJ;dSZ>H_=7c~_Nv2CS1F*4)Te?NHy>kvXzxD^w~%A?KQP8%ZznK32c;bz}1+L}8rjiMHLVDP?5O0!TBki~1`zkYTO;wxU7vP@oci{@)ZQ=SH^^&6zFy6XYGZu>F0bB~2-fk)tTQXbGBJW3@NDjUo8Nuul2{0~NYM88BfIQ*IM)HVm#OOAErwzFUDBHJY&rn2o*&N1{L2}NwdT!0d?(}?IIb!n_I@vDqDOk<!?#Ydyb?#n0WVUE5D{MC>46l5)(Fe+z}*0}&y%Xoz%87v{kSxS^Kn#3N}kkU;}|B!Nu++M{w^OV?C^t80QkZ~6T`Beb~%mNDK2q{4jYlzwa00000c(QN=a3$3h0pMtdYOBB0>omZgh;McFtPwZg-O2vH?!Jir{CCdE?(UtDzbQ$|W6($d006;(l>&tVgaS1_`ssX_{iuV>fr|%AkMO9qPWV^=KF3c^VC5$=1z2EU=EPR2O-5=7t|BxU%w=#8n1hi~QAq$f3JD2U!Usb&TwGShMWHdF$XFN50M`|&lVWG373s1<krfy{Ql6}m!ssBW%MU>)qpTB7CX-4(z$k64)1f+4OPRQct_%d|E#k}-^+Ypxi>h03C2^UcfW)B-N3%=f(w54ytO*KacrqBpfoSf>59!f8(V7M>5sk<t@&+t0E?E4KfW37`PQxH!cjCboMbcAfr*)>*I6`V!TuL~`my=qD&^5L*YU;ZP!*_TXC$-uKd(j*F>U)zBR80=qh}3-6w!QFn`I*ELL4g!$q7XC3a4>ssmdmb&+OV9)X{wfZj?^wwjM;0cD9dF-Zb(mU+~ycL5d|X^s!j!SM+Is052IXy#=0Qj{jq)5KvUBbKI(poQAX;6c{pJ}zI~XoijO6J15FfmWwE|#Pz_!3$KGH_-Gm^gI-r9l7~!N5qjl93=Tuch#EC)&=d-ZJjGcN!;A-JN(}&Fox)eqQ%S2%02SV1%nP?5a_oF~j@N|aff?+oULrFA_2mXwh_8$Cby}Bt@@P3hm)qbLGwb5F8Am4!4h+LzBM&zKXY4p=@od}Ia!#>jLq`QZ1&iXB-m66gK9ng3#rcEt%@;NwTNB7V@NB8v|PPd4f9~P`RkWxSwE*?w=_Ts`thC<H=%b_P8d%ArSHvH=Dpl8863V6Iwb8y6rvOt4x80G&(Y;Rn(HN|Gt^Ra*!64iuQ*41cfE1b?c?5eJ2{@#>yigsQ)q_axi&|-Z5sm-4nb%%D+pwOMhhS&i52G(dCKbsbEj&>9A?`0KCCIWjzV0ROeCz9Y99?3H{o~SpQ&E~lVVw>;}2bc-TUddJAVVP!DS<D{d2!S9fI1os>=mt0>Zj8#3G!p!pov+&tTyBK+RE*S3l7y^Ljp=*0Q$^svOX=>j-T_&<I8m%g7GDWhefhsJ$#<&Fef;iabQah`vjrhUhNqidlXUMsQm1h>{DG*}UWH6&?o;Ox&y}tyBx7~&vLpD;o8O(^hX)0)Q_1D17(;|~z3%t6Jv+L$tOgtqQlR5@bo8B=b*jhX^#k+3Z}UqrLu_<v)31atd&Qy)oa<o1gmc-7RSozOVTia=0-R=u=nzLgIU@-b0{E>YxSK-dUKG`$=Ca?lKVLI*Q}a#wm1?zGs<tR7EIbz0#I0y*0oESehOeow>8+f%LR*H2(?wwapJ<)h^X}GOPt^5DSnVgOwNq_j9`y;Z``4LG%+i*Ja}k^S>4)1$JhA5I^+~FG;Zog7PnP9PFS;MLJdWGkjfI^h+}+*lQX%h06os1ep7gnr#hX7NmvpMjf(1^-;ysUCB)Yn<YQJ0}3j(eO7r(sf`lVlAuliL|$X!CB-8p?<#EZBty#qqhyB&^#ZKfyTHqnNKqDP1NQOR5cVAb`6nuRXKwcJZ{S%WI-xGY~vw_c_5M>es*`>N}hXM>qEkWcaLaMit*2zP<QkuM{4)bsh#Iq<!YetvZM55b*R>Kt^Tj!x-?2czMmUVlFMcYdYx(-XRkN@~E3V-4Uatf+%?I}a35^rRQDosxE}GE^m;)GLIu+6v`Yc$q`~rpN!;-5jn~mXA&7;2%N><AV$h5kDT6#NlwJWP$O$XD6JGb^xn<a0n+)`M2&7?ME5|UU?H1t_c$EnCw17)W?&uma@!PdyW`p3jLl*(p9cc+d`If!i^|?SMnT!O{mW)&T|Qi#3-$!Vsw_mu#e52XNO?qbQY;Evk8}F17%H0_lSMWBayz7<+4-k_U(9*NxyFq1cYy<T~AN<9%s!@!T>W#I|wS0E`ROmRP=3zh$~@+fS@P{Q>-C<JrRmOk^?f9PDEcAA|(9?<)m(U1~}Xqa853vaw~L{U(>^u9Pizoy6?A52jPv4h%+v%&#I>5Y1I;O8!TMQqq=jf!eTsNlqzid9V;e}c6`tWt1=-7A_Q;&1r-3$07#Mr76gDHVJ*cHvtVYbwZ<&=yM)|Jbt?}4k_m+FXh#08#2SV-Al#Ek_YOgTI6773Mw3hB_T{(`t67vLraGN>BVcX^gouw+Q?O`6&w!4&FQ49cs_VII?%i1TS`D-T;+jcdbLmahn1~_bZX&MLmSc#x%-<NB7Z7%ey=%?*7sC*K@gvenIt;dFQXQ(g?=a4dzu~+^n8Kw%EOK2}{P^v1p*|m7W0tpGXSDJmeE%4IJ{T`_?q)XrSx?+7u*z&4f%m7kBHZ4yk_{&SPiyf;;m2Cx+i%jscsIPhvm#ZgWd93tza1d?B7`lUd~ai&6cpcKe19Jw-n+phpm;krtb1f*QlB>N6opV$Z*P6?WysW_JQ}KXAR8MHY~<<_awDEOrDKodLm>Q4#cya<;%Vu&8u3t`#?e_$9_qyj)S7?le!i1T?AA>bFFi6z%BSgp5T+jN2OBs}R$~_D>Yt8H%_Z4DA<?;zY0Iv>cgEUafmx`-Nghsxge5nA;o`yp^yyQd3kleG6_9Z~&+D78Uwxjy1TsD_h?SBg??xbAc2gP+Uk$$_fk3gx7^B1Q-VP={hw=ClafJJNBI6)Eg0(MSE*FjuF}kor`18#x;)kbib@$A1YG1KdJ;Jx+&4vaT$(^{OllrQRp{nzIk6@@%o$lO<h59y6mECte=nm%9DP^b`tV<`kN-DWR;p73nvluB44zl?vbZ|yXxm~u$2f7ZD(!uABJ__ek{};br3eu~!&@SM^2OFFh4yk*vElji0m+!3oe+jL#e~lko&RB7%RQ@MN?uSsapQTh;9cYww@)OFW%4w;S|NN9%rNhXS$wPGRFgpBv_s4$(4`eXk!~uZ<CJ&^?!wEK|+}idC>vWsRwh5z?)S1#rg;Lx}y_sr^9=$Ih5N<ZCNogt2pT20Fh2P&*I(5+9-AU?`x_9Rv-CIq<`tBgDUMZjcj};rjApiFh;k|yoi|_1PibJJ-%a;$coicQh;WznJPN>BqdQx<>CWj4dF%~a{yI65}cm1@!>Cd^_)!sM1^ZJkzf|FURoRx{wNGUN&2QR)kEv53Y)<{wuSf@-VuyTZ~!>riqK;gKUXRY7zU7U_a+R<ILlZmA`*g731q%g{9F_%Tg;_9|)#jQ({w2zKH{X4d&yRCe7xzbG-Bc%RMZN);TQo3|9QunHq4I%XCEUZt-N~d#||KIlEYe}EV3A^F9bQ3=gcz}QaM1pN&oOpCLHf{F~9nS9;B~KdVjIO`F|8&pRN^#Gtd+Os6!Zo(fMM6r#cDbrorTG;g(?{=6=A1+ahxHu-pWvwEH~GDq0Tcj(FaR7JC=!Vz5`j35(<qWZ6oLuU%1&g|P&FV@0U-n#N{ljqfB+1@U?2ei0QvIwKg^*+RqvfBnjkZRt3In7<nx}HgN=5yZDPEepOh!65I%4X7o-)kQFdvGBw6RJAa%TE*BIE5K(-bF`k`@m#?<~=H&&y1!Ux^6Ym*W;j6*asp_92wEw4H$^bNOYheFo&XbIgoT>!=kDQPLA;{g`!PA9LZPCX$8(UitTiXuH*f*}3&XahhCmp{NYYzMnm-<dy1q#qH>(a(V{-1#{pNU84^=ygb~Qzu$CBpq3+^YBk6*h~P;0Ay$qsYyEqr?7&=kCw6D2kDb;zzKepKXi`i<v<jZ{^7n5i0vEtYF{5q26-Z!D;D|nAicZ-__=fTb{YDvRGBq^Q`UYXh>nFDH^>}W8+iVDyc=ZoYhX48^w>%Zrs>O+Cr~S?78LBAc{zt0FUc?RO$s6^Oa2xFkT4KElxrbJ%K1F-$f!ldQa_###8q~s*J?ZYiz()*oks*NRiVJ0wN54u?q;0*pD4uJ@5nv2r7Sa~vk&rMTvK6)o1hyN3rl}>7ixf)4#goklfXKFe$VTtaJK>u@|U+e&LufCE=gbSiKMfh<AqA0GKy$psaYJAxhix(cuRz#B!sWvt!*qGDW{Sg7emvAn7kJi*0FJb#lj&7%bZqzy@eMp^(uJOvK=cYzowu%bn!A}maf3g0ZgI!N}Jk{XNY?+>1PL2+bir@*tbo}RT|3piD~g^gih5pF_BY|nfBALs~PfFN6+By)fRtw^G}NXIg6nGUJQQ$;_9=db-SfPX{XiFz!}8CK5du2IV~`kk2=h*C3}T|3pW>UlhWEEV+B6$sJr+=Ja(ULRmBGhqw-ddSmw=S&8U%QWqu)l>S)gX7dd_b8G*)8Qo+e#PF111Nb#*86f3qb>U7!_#$#e7niXLG0`&zx4d!)`yBtdHoyM9A%YTaAm+K+r-fbP)Jrm3+gA5oZ{UlM;J(*2H3fA*LzV}npf=K-#D}J44S9Av?kzBH<0a%3C{+N5tff(Z3$zVxcMH-izFW2vt5e#z&KHmj;^6Z;{xLZ!B_8XRG>QH$f*=ARh*LemhsRorC{U|Br`M8k`IYdmfL*Q_~Qj~Q5USjnbF1=TiU)7Thj3GEFjP!+tHp`ED3#iNiI4G;4*zzY^^P+Y@{llp1GLXS|<$)%qVDaSY-IRI~^KGOwe9eI{dfv0``1aoFEt}4U;Em$K8>$imsT?U)pEwX8%F<u=@s`-0-J$(AbYlY<^P(U=XR4_TrBk6FVUjwt1B7{sd-85-Vfb!Rx_z+()L{!;%)J|8tSUpk^BW;*(-1-FYaj`7Rl|9Lwv76+wcZFGsQA9aw&uQ@DhRakN@|h@UM=k`L4!ANZ3zr*RD*aEw(1G;^!9~(nok+?m0;kX>UAe10zvecwFra+bv>Li>ZegcMgkj!nxvgpJ1D8K1z}_}*f<4aQo)dxrSt=*F)q@va;mog;Qjk9r#p_Sb%ey+i(SE)vNVLji*-2tv@CpoE2C5`04(<~K5(~kNTVh+75xeEa1C#%T!V$~=y2>b|9lD7v7StdxstB%QMM5SSNBH$JEp2P1dTWEYr)KHI?%<)$DJ3b3y5%A>AeU~k&XEV`d?hp7rnjoFTnO%jZ<xs3SX4x2lQ%lemi}os}vse&TA@z+!k14g^#dxsE4&jk6ryclMu!!G+^uH=RTAdn8)`f4vGN!mJ49s0#KMa;$E9zo4iD&oHc2q>~W$Ngi)L!VfO~ntgc4<q|l5A2jiEzewD_Cwv8-VK?43k?y_Dt8jKclfxC;EHj?Z25Ox&feig1aaduh@-Q>CIsgnET^fUw$Yxx~l&2>)z9YD(?F5AlZK9cf`O9h$1mJQR;4X;Q>zJZyW?lY3Si78nR{L;z5oV3&G{b&QMK4~#{akXi6)rIZB{5Eqce#)`IiFHPz{Z%Nzs=0_l@a5^D9O`by86|)-OBD3z1!97N=IMq_Sa!fU<)(5Ki-L|nl2EcbN=xvVy7J(PLuxHdCb+A#&l7t?@}ju#GTFcw(Stl^B@8xhKy#X&Rmrh_yYnE4>T_&I@mwxbWeWc*nKjRSy0z`^3Ii!vZtjm0DF<7pr<#5gi4nMj&!V3~<koV$NYROe8;f2Xe~$0AvB>zXPb;ZG+OBkgM^hzuSPB6txPNE0r@pGEDlzVsZ9a}OcabcEnyk~*DY9-g0)DBEEilXqlkHA36HiwwODGIzPtojr-x6w!r!Ae72Z$I)i3r;cExyvqpukutscORQ<LrBK!TE5tBF%lNjX@DU=_6voVLQ7OSNB;gHkz5cqh@;)i1ypkBWbN#_W5xy{JTaUUMD=6`euah-zMO!-_*yBtq`4`WmAT`frnvR2ab?ZZN{v~3JPmVNU@s+td>7lO#&pA2wwnpVk#J%9iNHve#!ZQ$ct&4aDs6)@-5ej7ua$rlJiFBlof$$ZVG7|Zp)!{L=-;PfXTcEA2?|fVq($y!&hlQ$(1#91LbW|iopMYHyDKQg9YVO9hZ7qu7{uAPT@H0a3NQ6snGB^dMi~hXu>ojf_9VaI3OYq7ZZ@f5GI7CGZQgj;{W#;K!5&i06^NdB0ie1g%a%V=U%G7Jv`(3g_WU+9V@kH|0kC{1Yw{h;W?EVIM8tlJg;OGQ{bg}F)mZrGC}LBYbnpNaKPHpVLT$}twoYz%(#s+%+SH8fNxudj=7I?3(I5?R%_e*&&G=FD9Q9Wu{Hs&d2m@BTiI!nZ7=JQ4EIUK8^jW(3^ajVNW|;JRxT2+1jvp=vbb2EEXo4+E;T2_QIkbD*=wl&^lzgRC({_fKqe*}@b<eZTg(#ew@ZR6a8GwLH!#ORoe;JHmD@R*Anfjt$VjAEj<AnBI47im$Dr75@)~Y!`QXpcJye&#FR4&u{z=h727~!o4YsJNtfWBFlGDU_f<MLC4tQF_iv)psSc&1d*ChEr<&Z%=eYT?FB+PQvZ)12-5mLenXO%bVjQ_Y`<9?;iu@2Nw2Cg0jp(~UlK#GM@Tn8qZ3^|b}LH4_+t&C9V7Vb?1{PYga^Ay^noxNHsSJUaaIj%<wZ6WJOcCRVsx<=0>!w673%Y&hFiqkSksg2RX!xYl1?P%(VEm6&{q}$Ro`ty?L4=6n&d^-UaV}>^Bpxokm3(NSB&=Bf7C+DjDo&IRTaZ1zJXAt`~JW%k8_hbVP5QcRTMs2wKB}~s8yVJvWD&H1#c)LKy`$vcA>5@0SH7d&vBxT0FKR<Ls@W2ZB{3yI;kiz6b`zz^-g0BF$B}=tek<A+wu+aZ=LGM<eEyRAQRh$p8wUMcoh<?$(HgAHTvgAM7uf-P40kTs4+YX-<U+MWe#gwTXtszx2*%X4@PWZB0FYDddPkz%szH9~bGdK_9n0?VUL9eERSG+g`k^$qQ?!zlDpl<d>B1H(qZWNt>T|~t`Do&6fY*R=UU?g);3)Jg3aDWL4yq%w2^xm#R!R64o*9PlCU-|zRC;NUe&+k$l9#O{Us<N_pbilXwr~u_mrV<H5Ikm}jq<|jI4&jY4-mV@-)U-niGUcdjnmhJt5N+!k1dbNE4B}q{-m!VDvO|(iMJlUh0<@*`LXnvLnlE<gXUvkyuPf-_Zi#)pXg@U!QZ%ag>~LIQuLv67cvZv>b)ijZKcPPTP}y?kV>IzR;u60&Gz=VZN=V6KsXGiP%1f5DTXuvxSYO!71%0-1x?V2PGhcIXoZjtCFYBUJ1j-3xGJuE$J)G%VR=>D=)9FBpao>S|5H%mLH7ZAVDR)(X9Xh7?=Us&a0Qyy|?9R205WVd&0m5Z`N5lMQ)o4XD2!fO#<*8=fFne-oi1&^Ph8go>kRPdAL2DJkhwlT`X|qQ8MW3a+3(Tf7FnkQ_^?+Lfz*`+EV^&^;z$TsB$!y@I?tfnd2xYI+1UkQVVWLeA(-<cUD5JF>P+YS^E+73-4L^WTA_<>`j>tF)*wvF7NP*3#UbrE?AoKI~E=c#yG4Xm*64fRU=(V5GCVY+0tA1+%hIhUQl6!l8#k{|oqJkW9WFQEwPdI6<STx!kfiK>-r$G$fI<sBF{B6N#+B&a24ane4%wjQys8HeXI3c9I35aWP)|fvzIE%TnJ}%zmN5$ly4Zu-aJ9Z1m-i)_U7NkMa5xtjPN{^P=t%b|pF7%c^T(J0y_6WLN%;m7(%N1kw0$IJ4{T#^#DL{Ld5?IaT)nvPC`08-v-COj$3MT}BEU^F8kP@CGpQ?fAoc9c96CC*^m{lm!T%vYN=@xT3!rYb_ZPPCj-N1IzP{FSOq0knD0Ktp!jeCD_f>g3MyCu9`jfAOq&$;DJ9rjitz(>=1LeUzZIM*ooVh!#uhwZM$+Fd+$CLTgFA|1K#>6mwR*AxN1_WiDjFOT(W022Qko$h;(#4cLrqykp6E31<=98>dt>>jb`@8G{Wy9ja~C(zKI@X30bd4H|Z7!9&rulbtwAldd;@za2LKHll`dQ;s|><q67)BN#D3m?|a5}N@yg-dSxzyukb*uhLWESzU#2vajUysxbQG@AT1For{;7Zfh)V4$)sa^o#3si5mMeWI*3Xz1bRL)VP21qI}43QEW)H+UOTUR$$I3}4tONL3J<Y=U8we(*9Pz|3(Z;<3)6zBHT6Ni{5P7$#-sxNAoDTObiTEuiyrmGX07>4imJ(_f=@(s;BvZj7A^r0j0S8U_-}YT(*=TJy;G5`S^xz^Q2v6;cEUcTq6-lv|%OZ)W~5(PSX51(aFs_aPIX3b|iWuF8omaG#*zSAC@-X3;<P_v(*xYfQB$M5DmpCx5BL!ZIam5soHV98=nc&bv2Wb6~?;1$n+6tAQKPw#^<!`!QhA4SVzhc3lBjLty?sdzsd_YCzGPuyhL?MUR0eLlW6Y<g6JMzBvGWV2)|T>)vqt?PPW|=+yqgpqgw#jjx$|;<lsXA+_~P5OvL~P1ap6IBD3p^$ZK*o#(eU-hhBW0kk8ajoo^V4Am`9V7$Ym4_JiUI;m)@=hw}dl)HEgF4WoFQ#DBkY~NFxFbIC}p6&t3!+fffx*2>SBdGQtUOjt^w;2+S8lgBHkUpoa0J?S#g@YaLPg=ClVJ~BC6@0XkTQB*Vl}|1a`P32S?*xY0_<*Z+#O|5RE@$Wa*OpjE?d{UtbXl?yvoibHi}dC5_^<fX{a09HdUF-hJZu12u8dP53K!i~x-Y=8%#+Q`!meX#3Y<|eNgrqiGMlFWyb^qdRpr+TqFvyLHUWa71C>OVXt<4~+n11YnDToRYx`|uVVB8(A5mRYtF7uvKxyFAwvMKAFj?iH@YuuNQenpbX&XGc?svaIN>{g`d1t~qq{$SK<UDV60J(syq3nt6R6Mvgi*I7K5jV>A*9}yEPplG0L4MGoR>>gF&idUAO-^KAw$s8KyuC>%QqG`gfl~c8ano8+BE;ZF&ph=8!9OK!D&j<r<rXr=;10?vh^}RYGl?H<@Kbi87ih>NQuy+D9xODw)>Rdx?{ZllvVMI5<BLfN1aa?tOkzgEaYq9qTA#v<Xd8-~m5bP~Wdo_r1~O=Ql={!l7<yWC@|HQpo3t8zG3l}&!1ydK$ZHZ29Ju0$xx)S=_uBNym-)cfERmg&D)lK!rxkYUs}0hhgs~ao`$8$BtRG8pf1OFRpjGB-?l&QMVfXjj=kl5fu8%WOAFzPgSGt|ECS8pH<6XLX@LRJ^V-CeCl2^GRXnPga7b9ITx%=y%^$2eWSQzYtV>#G8cB6%kJV^LHDK83HxCox}Dc>S0Qs|Vm>uLt{W%ux7h|WGXccGiuNGxI=ayLJ`iG6snIy{7#Z;{z}Wfm*$Wt>#gw)pQA1f_F9ixV>P7w)l}Ch&&hg`dRx2p)yHPa9UD<gs0~8uBpba~|r#F^{6mDUgaC6*kxYj=rlpA=|Ltm!-Ecqz=kGQW7$kc2n}bORm+$tMu?FJbjnh!hqt*p{9sVEv(23Qg;G{Sr*WgcvV<TpbZSYKpY8jLiWp?P_Isrm5k&RQW^*32;F(0uW~Sf1ve!_a|9#nK@^wYi8V<t$LMlQM#V9NyXk-m+7mzceRJsU>j5%Da$@stM^)^ON))bzMJcs)N2*^$K#7n_Nmxu*Q1DV<LJ;hCzyNzZREd-l7Al`izL_UR0Nt=RhpgRs1htS$A!1Qf*DYJwu4>L@^R5u$WomwF?dBg;R0wwzTiB=$jR_3JV)e0Jq_9=r89{2fi;k`yd+6BgI99~G%qkM>{E0gu;hu#ztC~RrgLx2r{ILmW$??cu5i~IRLJEW9_qi)>s*7JDQ)?27>Gx5X08luTr?eeDyHp=K7$QFNJKm~s4Z^EliCzf|c1A+>5-p+<hi#1Nv@j9^L5E~4#Ya1Ir*Bc3ULx))_~wtNr2c=DF!RS=BhkVY!({o3N7S49Vg19YQX+xzaIXY&wnf$cK9zU+&nu2TE+yRPQlvB?SJHR30tQRtpe6(@p>x|_7jKdZe4>RPwCDrp(<IeE4p`)^=0UguB52e-5e^aYgnj|<kT+E^4Py_^Q_w)l$Y9`*EZ&52(lM*eB|cd%`HKqo1`_@=mMhM>HH+Zi?*j<Hf$+CMdlS63PspAh91^bOfI+mX_VR)jM!Sa)j3nNruKw-Q8C18o5tpzw`jbAwP2J<S-E~kicwH@!C_0#*!NiYX<SX=-tA6zcPXZjf2bAW<GbxJ|5$s-yy`h;O1Vdjx1JyYey`xE#3)seq-5C&b_aSq)#bvUag>^Qu9OvT2GNtZca8XVT7d&?$LtB`vg9b<Mos+1m$ed%wuDE<;uj6ek!{P*O>x(5c&+g_ZC`$0gpE;o<^(^FN2_{zoaCgy+)N;Y^Yc_HI^*MeR+Bj=^+ZEBZ`$#RK7a$|j?Czf3-nsZgx+TZ!2SEanhJhVJ3tX%Q&F@TPC5DOwm6SNBKa_6t5l*=!-hd8RwE;q#ZLP{}R(V@Yy5xVrdpkG*wj-&Y9xy_j=+6XJn0=R&SXn16SlsOg?OMO-fSo(({CYT69*(qbHqdYy0ex^LYeUq*_LtDV?x<gPBxMD8AprvzwQDk9#8!box|J0=(jJp<h$wc@K?5Hg+E2S!J!H7keqzNuaGC?R&s(al2R&<nNUh=Je~k00<01W%W1@VJqtci6{yF=!b;ElSE<gs+IDMtIGwC7fw^2eTLTj_Kk1Z92f?bcc));<Bm^1^y1l<d*)`}zQfRk5eVh3k13qBtR>-9MoF=JWLY1_G73RPYuHZ|S<e`HdeHCAL+1$nQjK(nBo#rRzDsR0_6g$@OYtV2*|c~0K>T}+0|%dsqYxpG8O#U?9iuDZ{vSKX9w9$6{cF;$8whRzTpKKDy+8{||XcQ!qL+rm^bBPK-9?TiSdcuWRJ1aiQDv~WvEFf$w@;4=oA9hb(q<90#^>)zu6po^@tY$3%aQU)uw7S0lZP%sT^SG87ABB6Xh5YM9x#^0Og>CUlnm7g1a(t-|qL1X}7$?LWGKZmK*j4|n|try2RFVCfs^}MQM*XOZ9W0*Rp@&N;(zCD0-|Af2aMXXvo1koiPPj?l$(msp7=i?dn;2APJrWNYX<ylWzT;J6b3U-h{^|2;YZx$}v%N$yIc<wrigNm3aF5XjK6TSCLY-;;gxpeQW;kGs;MBfPBa8A%EIwe>v4XCC6nc>{CfdnP9SxpLgckIjdyo8>b<`rtU;_-SAX&o1CAT9%no%6|(uAjC+Rs@+X78q~X8qm8o#t1NeJwvhth~;-2d+}$XBaPRZR6tZeYGmjIKm@ii-)(DXi{w+-d@h+81;jZQxLSfcUf%A!Ac>>`G5XdM9<He(0Lj)mj!EC85+$9@ttM~S8!nDZNd1n8@M%}b-1hs1Goih3Q?@A*Gf!y%e<dxKxmE1F3>0AqVPH77uWF=CNZ1-h-(YhH5G4xL6w`PB4;mb6M*)r0Lj_pH+1nOevb{SX!}=$)i*vV#ZK_5zt&7qb)tQ+_p?oD}k)mqD=`lvi&)cvt^v3xG@h8|{0Sv1-W|hStDurWZ{m4yV2FdU$(@{7!=?L1Z_E+Z52KUF`vpc?!zZT5Q0-JN#a<sif{j{fO|6hOQFE4fcf4tTEC^}(~mPo7MiI+gM>h@gDSm6gz$jd@0LMH$YX>4<Ps@@r8E!gTQWL?PI8Egltt;m=Wi7_%bG7a@veHmKRHtZ+S+)>Z@N1qV;ko*sgm|?&<Bp7;7=ZpoIB-Q0m`_>DKDW_!UK+yKk;P#AEg62=nC45SqmHq*j<23QJ`{s%qujVW-5t2O7T?GZDOQ#<8$O~hLbZsXc9pPNq;GeVd77(4ojk*>kr)1X+S5-?oso=Drw=hG7xF52K^Y_#~AU3(cI8xli@F5L=6}v=N(B`_pfe=`{!1*{CSPH)Z)d94Y?1$4C`e8k|fn&An_vp#>cCe9^y22uPK&)KYEClX@W-;xGf#?NJ4lj$-R1L0m2p{}XI33bHxX1tMncvil(co&A(`KJ|+mCbl=YP?Z8UITLeEP^RHk_N;7l)2i*0n+~CR{t57*^cH-PK{Ka5VY^?F?x~GCcv6;O$UL=PvR`oh3<n^qVVGX)2gka)$EJ{QR=z+4OjWjVC4`rrL9Yh&foZHy%(~WYK$`$vBuXDULha-s@!eomEmA*@5#1q*V4yh*kh;H<L_ID!n^?<HQ>Pz-@N34YSl^^2g@E*{5zg&qzoDDD`vR=U}SY_@6-%4=&vrT-|4&$U7ZOUk30!hB1s8XV1Wwn8Fcs>sX=Ja)E5A6w6Mxfs#5Pi!CUHX9%~iJ*N>qbJ9>qi+~@MI6hx|8V=87IF-#r$W)VuffBS{iWqx>Xl5Ia1~zAN<-4g*V}=fY4g2yUky$s4`O~ZZ5pg`;VE!J}{Q`riQdxT)Oi-tevJLGS^;ZW#6iTV$09pl@1g953r#*gS(FK?6SZk_;I`UxHvlpX&06{9n*~G63b&4)%?)whlMg_tui#dW<1UqeJNI62K!Dg1s$P3M6masl;oHx2(4zOvGfQqH61V-(KEh9!aUBy5Kvu}l{E_#oSS`Ni~wPjP_0@N_|h2;Jxi%`;!Bh|vm57m^F_xLUNzUwlE;Z_|0E=3$6mZw}sP5cU*jO`X;SQUCIhOLOK&Lof)UmKtWTQ%89vox3~OhXbPMDz_^@0}%zKo^uOnhjYRe+BJCb`vlLqdQcX2BPgp5|H&O>RUJjv3e#IaZ$LMZtCu^xv(&KEg9sOsy|cnb9)gLx{ml_z03Wzo)?b``5jMLjy@m)`_vR%+7@yI<6zislmPnGtA=0JUc%dz<Y#mY$aR|$FYswVPU2I)YG6`rZZl>!oA!G#NcZ&cQ%Jk$hkGe=N*<vL+RCYv7Xa&bfGxeg){y&(mv6`=7%)MdnG9~C&JU{{%Us?m(Grd)C(Yp}38gXDz<CJB%v!wEOhz`T>H}Dwf@nfl{}Vt;B%6EIPCXF0ky<BkT|z^h7wU*#fdVs59KDNU@MBr-Dk@w7>-(wJhIH8FlyATlI2tUqRvj^i%Fl9bEvw~jGN0DEW8v2y00JbDgO((>z#&v#T!mCZ8e<i7u--)$tb1G2LLEE)028H1mQDhqp6~iL0zGa+JfomLTytoau-qSB6WjpfpG}Ju8k*xb`<8(rX7tw8()VjUKVAsWzO*51(c9dBaFzd?kQA3l!K}eAeq~90dF!c6z@HU5jNQPgJdYOS<!PVD38be*h|z(p)!FPDm#uDXqoBN?j#G#lRZ?10s_&$lXuU`b73cRIdVW1(cI`c*I~n?En#K{GuS9(u!suh(i{pR^lmx=ITq@Gz02<VLLC}w;_<9wd!vVIY(*hCV+8fd0rUu^fVL?U>TJj>!gDq3(rq!2b1S2nFKv>BYxUMBH4!ufG#Xf$Q#>QfV2V9Cu{SS8}*H*^+Mir0<S8{*^f+MymXPh&hartpV{JUAT@7Y!7g_T{_nMkr3&l{F88?+U?r=zKyxb+0m7=qv&c?*RrhwnK<J&6`qn`)>kI3X(Etn=0iy*1H-xh4|lr1*fnd6nmCwM?3AsBT6*oy+KQ@~QptYP$5MyxZ{-bX?En!0a)?T*t=!rqZA}R!+Y6KKn5c^hF3N9DpGU;gPGX-mHX4(&ZYC-;!tMyIwLXG4ANNKlLvU=xAus$@agoaRL$Fs&xf6;g_N<)N`pBkO;-5B(8E)wJU*>PfYvLkMvwL;HtJ)Bnfuo98Azp5Zj!6!KPWgR8O^j!Ja1SkZ{APVk}BsMLa<r));lyn4~?W=Z8t8X#?Sct}Tvh5?EqbW(mWm5G;Mgi@%t3Q^ig?0?DC+J{#NG5sSPICUu$uh-bJ(h@AG$o|1AJutg5ap`20Onpwy8f`4kUyF@oOyN2K~F2XPBv~q*G8-HB@JUm$-5GVFANP%E!iiRh9heXCm!Ia@*690<&aDk8JEmZ5kQg!rlbtJ631kCmM@J}^{uMVs6Y(~ogh3{GQ2Fu)M2+l(`gj#?r{)%LPI1XunlRp=c50PwlN~SiHDy1rmrNC0B3#qy6VeaG{uMyMfu^4h2Ek)4=LPet`H)q<STM{k8(*UB&LnS~H#xp#Zn#>a@)M41WO10UT?sTF@R`X!A;9(DL{1T&>>m!*Yq#4r8G9;hB-7XC<yo1F>8F0z$o6byPZ}jYe#nA9oqy!=W1vqB<hl_5yaC>UFnTjf>7(l-tYuU;<&<>3z6spDuLe9ZW%^&c%4T1@}0x*#>6~Gy{RKO@w!Dce|f^{)WB^??9BWRy9BcYx`#v!qw{OcNZQVEJsM=><82F7g4sW{BUyLy5_WZH{Sr(kBshBkvrNHkq6k<m;Wb@0)roC68y^zU#Og~hGVfCIn}@JOh@3_}u*F&57ueo@W4;b1S1O`DV^vO!Lv)!~8egM!1^L`Ch_6u!#MA{`E!Ocjb>w=^=U-G33s_)~@PyQdQ&@P{5Y{p&#WvV%^hMt?}f9IpD}Onf>EzE`9Qg4`6F0})nJA_cB>4Uf<EjKeVDg^a!aJhokzW|)MQnK{hGc&_!H76wp|p|J@lHuV9ljHCDaj@LoYMdl3BGY|ql1t2bAJ~!OtQXvSiFHbT;{yvVF_`DdHb4MBJ7@?rlzmwz=GKsFb;aL)Dsy`Snl+ldWoC>Thk@x~G2QwOUwA~ejg#DZK6Z9Dne&%*m<O5v;I5Noc!Um@C8GdDi4)KjSY|HaYdnlLQYcsMzbS~%DLym=kHA`FZWmzo})JhAMqE!&9Y#|a8G{QlOzPG4<>pM7_Ve4rGO-|_j07r?ibAyXn0nOFd7;$byZQxMGNpXm`5E*3Ro-TlHPqh4vX&yj{Du~P1L^Vvb(~rkE!#OXp@Nm-H_@{}q*IY$(`pw;6aa;_Z$jd@aWOo3NLQYC!*uZ^Z4SR+fis~FF+zU>}d)BbpqRkx+nddDgQFXcBytVv^oF4J$*#Y6n3W?oSSw5)`bu|;$0%YQ1&cqk~iK}=7gthi4TU?In5Ila1(6%2lP&fRv6aph4_%`qac?v3tFevI;zxL^pY=)Zrb3ig&SCrQL<DpPmH$z|7p6!dG5WmSw;1s<Q!HH1baLwUD4^UDQccv<8hjq+D7__|q$SODwT#xdvihIkNQbZXvOKw5QUFZ#u5^LjreG@$8z8Q=*3C6%m;09c9z;H(QdKNl`3$H*U{#(;%f=*X`!Z(cmFN%PHBa{p8^Jc_SU#xPz!v_T+yzisLX=`u)!7ZU6i`!q`t!@Y!!OtkB^PoB?<^M^PA=_?hQ=8Y_jzCZ20IR~ccyRG>#wKiL5-=jqCjW$sqk8w>$Cj~J6w9y$KTK(xK3~15p5%<FT)kHWw@J<fBA1P5L=6rk$W3ng+2jN&gS%eF;9H&m?|l)*x7do@+?q(RP1ND>(m3SIc4pv6(>^Qq!Z<QgvrVVgtmpbdujzFVheS=;=#EZ8u%2T`uS0{e<KYLueKT27JP~6g&~lPiz<#k>Mt#?q@Km1hK(_>_2P6EclK=Yk2!T8=#;q7pSIQ%16lwVznoFriE$)GN9_wiy>f)7&V9b7ZX25p%$wS+4?d=fE>Ws(ILpMqKAa8C4bhS4UqU*UB^quI|ptL_e@vC^3L3?1RdH}F1C#e9|ukwC5qWR&^8am&JS8JM<^w#BcoK04U>FkhFuO~~=DgYDiT48B=d^(+&tMe(#$rarfRS`<^??n$Ek?z5%o!ng7C>>!k$|f}n%-;(8%>R8^gQRqHOpG`mM^C6DN_-)OwrIGkz%W(F=&LPu39?}&A>5-8z_t+S6%0`=xHRv&eLJJ~kYV;-9|1H>#Ino>$nk91*W4-YX-^pw-<pFZ16oOa9tu;a1s<(B;!+I014n6_{?%!f;nOU?SV-hb2AfU_1xp~rLI4Uh5D{=Q8mCE}<I~p=6^)`#niymH>~5=Uitd_LbuL>Pz=)V14B+i?A<aAO17<*?-Oy-FM#F=KUSN9ri$YD*Pkht^H5I`l{QQ@TyPC`VAxH%FJ4I*{@jQpB{-#^kkyMnHlY>%bX-1qfD4JQLPSwN%M24+YyRtDz@IXcLusd2I!~m#VGWDZuA=0-2Fm+|HO(VrBn%OB??AQ@T|2%Zt7&l?`MMA7TpQC=m+k*E-#m{<yHPHY(x}6G@BoS$y2mdb|paF>%;_*L@h<sG2V~KsM!8B|Dv&b;841Hl7<u5vPT>%tAiPu9tRmoE2p>2+08N$2teodi;BU<XKKTc*5eDl<)QZTS81VwgLVx-g|*To$uQDKD2m&f1jc49RnaF7L;b;Gx=n~RqXL+GB%Yob>lSU?pNdRv!#iSRG&Ap!T`P&7D3VbrUQyQVX)znp|)L?cSkEl2ZOD*u=EJJE64ClUM7v7NLR@c@{nTDD(!y=+x!I8Ve8g)!6p6{|9VU}gjEHR%~<M63u<-PG0h0Ts3ax@~KdVrGsDywnZ#W0&Xa!4s?Ad?m?@rMTsN0*2>K)=eqUvbL2xx1Z%reBD4y8fqer#q{Gt-=CS1abO9W!{V@luGHLuzF%rQ-wU{j@FW_t77~SB)>vB>>_$Ed*5m13=9gYxl*PF#xpDu^$-q_<b9G!a^7FvJ9N<4@@yL?x=>aSjG|y>2%MDLi@7(8se?DrORalg{j5sQwU{HfXCn09u*wh8ILTU^lG@R*Gv3e{y#1|B@D(mGJR8x=B@_ELIB;noiV;j8ZF=PfF%U(rtw7o9s7*tGCUs_uC6;rjeMP;|KJ^WwVR~8bXyvI!lSj_A7jfLppd4~;)8x3?d-hD6GD%{}>Zc<`l-gy|S&f5Iqz;Z+<v_|{V+@xq}3JPnpWF+9>PG>r1d8B!FA!PreyrW;wh~>}A(gb95S)EEv6&r<M?JvZ)n5HTC6e(lQ05Mm@zpf{M32vhMX9xzMAB_DOtzPuI80TV`_yGc6RECSJiekK3vIJ=aK-K9Co7sPs$<$Msi7Ja<Xj16Ss4qDc*+;BUnJ>-$MaSVW`2~3%ydE6rV*B}?vh+lc3GD7J2hWk&1ubLpKgh#vV1xyg{cF7`TID+*1z}TpSD>iqqj}IzCd;nXsJdW`IE?A43e}F+-SFRJ{bJ@*t$tces|E+3DGJ{_scX1Ut5^nS4rbeu+O$?s`pdvDLIWpP5P+#$S|$ZIy{YqNWjB=l<uKTA02zlrl}ekH6%u81(>l(l)74P06HNB7%(16X$Bl>S7`o3tL%?$MsP&@$a_?X=v3@Y>otG~dVDm!WTs5?YvGhs=GTLp8EV68n?S}_IXazC)AN5``enpr(Hj#+qQ4(>;=pmRDB(#AP2I}(i2#3riksmUS_9vHC@HJiWaLd?}RK$%OI<-0WuIoc-b1azD4a`}d5V0Z{kT%3qM@8TX1qd+<#3mEm+6P`J32kK3&n3xw&-zRvmB$d5AJst0Aq|QpWgW8HS<-tqobnx}mejvZgX*))FpazlEK93i9?eS_AE~EqG)7fqU|F5Iuu<jrA;;V}(hd2bzOSGdtM#xKg2%8s#+A5&h9fN2(bi`MtmItz^BaMixF-xmv;MA{0b`X_%h@LR>$i*$kW6e%f;hl5Avs@PG-B~MY&oxXbQ|<kY;C}#)`);6rkWrF^mKk^A1MJT@SAqwL7WPEZbXxzV<i*6sqjaM%GpBzZq8jErzr6A<(VaMI`}lSdVM~-q2078mlm}lS9PH#67}voN6T6qJCx<V@xY|eG*(*|qC3}ErXkj@H|jFgPmHRNS)u!jw3Ua!Wp$2rW-h@OuGHay+t>d&%61v83`V)&>zRmw^t!%UO&}nK5QHXe8z61spYCBcWL^yA8pR#!vT}f_msnv)NL9O6e8~SC)haZw2s!|r9Lam8lllaU^8+MiW6I4?Ht49JNedqm76F;gsoqrre73G8y`D{~bvILG>~!xzKy>IbHjNNQ>>Pp(L5>u_)A#d#0Fo96_0evQTy|K7Ax-pE!k-a)^r3A=n*g>U5<z~5nY+tR=mMhHv$Zu`e*-~OW3{$b^AHVwiuI|HQe%UN?BI}phq-7#=4wSE2zQXPY#2es1o}{d*6c;mw}e(}X_Xcd|MMh+->jR>;%I*=G2-F!a*O&$8A|O?*=NzC6m_cwX+sn%%T!--K?+Xu!83+FQFg8uW-Z1%pVqTDK5XOz3`Iq%q#sgYSz0`dCmbO~r&TTn1DBn~3re4US~5(<85183T<5r<{(NT~x4VrG1>c0TA%?ISuGr3h^9wf}%Ndcz4ko`iuTSSYk4@bw9s9{`5(o-yWF&?r7Uj-h0AKahF-2_(0kYN#f}72B6bGzN{Tn1r^9ziyjl~*_p8yofhxKw7C&+MeGU-cV!*DsMYs!qvp<4;CJ~&WCKu|;@e#8;_A-{z9xRGVsy?&5GtU+%|PaC+v|6+1@C^eh~qsawwzBKT?SKljmJTkycmnHG+>D9C$Snb@=OuAfQ-~`aVlPV816<H&^U`0Me;J$510-n4(kD`G?4cI=N!!@&opfvth)zi1L%=KN}yn@&yLuBP~bPfgYSP~MqO(H048Vw{BOpgx4<UPuTL#z!THccW^I8Mjk-NO35Nq*!Fx%R!zl|Cld<X##P$7HA~`_G|Vay4W3SQjx}IMePbP`jZak=jYU;|SI1>vE|qD6FaAp6|BewjA9F@UkAQ-@2T;x+O6E@~^`+u9CNDqOXcVD#J_==C*)Z+aZdamWTjwJc%=F-*li_q)3xqc)`6ns(ixV1<vypB%2`hthBo+^+~;v%_Ba)iut-BX}7MpmV(ZkTsuAK-I3$nRXRy$8w@IPArVg>TrT0^d%e_zp&61)0SOAx2Dq)@E78~tSXZG7%wIPhvfM&NZ7<kw3iLcoKDN)T*?bV{wg=Z7O2GqyfICq@tF<gCa4CnvX)v%&?!IiE>xKt?7u&)gT}qH8pFXl?DomWF7jT>qz6yrQ9WJA9B$ate{W9eL15Bkw^SrVzIE3jiE9kCTsjEGjy?P|4%B7IlW?|8DpiDL@2;MBTCl=d9a5)j1(5Gfq5q;o;0;J``$8$ge%!Q~{2g(^vOG2OaAZZy9hcpwt;scA4M_v2J7SODKVjF^Q<4=a$t6UG&by*YF+IQKsoT{N91g55AacZgRhz=Bk$ZBQVM_6=3NeIc~rlAH1n67%Z?eVtwvdkPyZ;8wL7chpC0MQ_N$n^QEcxZ3Wh3eZ>pNvFEKz;`Cxx9MlR>K<fdDtZ@Nm#$p5S_jKg0Sg=RbfoTzf@tbqsXVi79lrGK)^koV5F-Twyp{&iVrE?`u!EGXvQ^4J}0Prn!!C(E1yEj&XT&~eBWuvf16_}QEuiHC`u&mJdJM3*|Zl{!q&Vt);S|^1FYxU<l*cd*MKsg$bHX{4<P!2VsbPrySBe=YEe*8y(U^+P4PJB?kKwL_G5!%M0}MN+D;`W#p`5DX>R%hg*s$?xm<oC-->(IMK6!2UnYOB1b`CcYOaxsQ=5z>bYOy7Dh$|aO0ywI=?vL#VAeIHuw)O09LAn1`-2PL?@wMfy<8s$97QFJ`Gy9yVDTUW${gUo<|}K_8Z%9$%$!dz0`z{vHv9-Am3EKqAh0g1QAvt`Zgh}uchE@puH}(|Gf@^Iph4#^L}P!v_fh|FQdNOkeZ##-iOEwXwrufv9V2HZbxm~Jh4)yEDl8oVtFGYI$!0K;#UV-!Hxldfv`Sx0s#-%8<Dk%h1E~&NDr9nygf&Wtq7#R|9BT)_K4=jhdgjh?EI&ISag=Qr2~8oROj0+h*x4AiEler)Ii8MUJiRwgxb<D1irp>Y+l&gts3V*VnFq`2x$?WkGy<J1+5^JcEi$jzlS61$?|abV5si+?sw+^h#ah2aWpOIhx39&mi6XO_M27F~s9L=e1tZ`E6pC;JSh#!hKZI)1WH{ZEfI~Np=-8+h)TPb$UY3hDA#3B{P#lk87#$<$h^rfHDc3mKiX4!MWeD5zag!0vW1n0z>u%M5q9Kp$SD*imX$w-Apd>|v?_t^-Nrx4|^dDAsU4YeL_&O+E5xU^LR<mZ~Tb4**Gc*t+#j#nE&glc9hxhA@$`aV@VxZ1b7>~Qq?sNUuWtr=w#l@bC7bPS!w^7BlmX^2_kOGf83f2aX*wwCan(@VvMxy%tR$L>hBiEW$tuaD*CRd}Shr-+;z~&EgnC<76&=c1YZHu=N((ee$iCY~0$-FkDxX-APD~efH&=`xzj+CRJ^C3H*4%mTs&0k{NQQI;WgvJDxReFvjgm2QZ$-(`wA0JqjQETw8sy}$(4Z}zjO^?$P*NGr1eXBzyjN@qIb!dYhw{C)XzV<Mi*9Z!iqnZ~*o|I!g|5Or~{F*}^$#f9H&?<^y0sBx0$m%fMfNaetfXAZQ4?|bciyb?YrWgY~?YJB2oRkdhY95}GML=HVMbOLQLrd{Jf%l7S4v49VPI3bIOfWR~a^WR~6>o+xEsA`n<4%<jvYnaayDp4GSfsg@S1phnl$d)FAzEB~{yc;|uc0{xE<7nH!fN7|qh|<{IRuS};Bty0DvWg3ucF*M;)Gct0xc;bB4*lgKwIoq!zjR29di}oE5I4n)Z<jFLiu8(izED++wY_a<ioG}JzFEr1`6-|jNVJ^F+mtneMdmSE{~WW@M0DQaV}$h#Xk}_WM0zWQZq`W@^_ylFzPMw1;I<Lm@SA%jurcxSm>lzp-DNVe7UK{HlJeVYsDOTteOuwE%gK)o~ymk+1nm;Teg;py%dEFeP}sByuvsRrKMwq*Tx$3o|e*`k4vH1M@(kQH!8ii#r7}?=5W-{F&v2X0yn7F96ulI40wysy%!Ke)Lfb)el%t@1*N@*(Bd@Uq8j8=T|mKI3n|=HR@~qPQOtTIasw@eBXjo2Ml}hNs`Qs%fHyl`TG)4sB!)2U1%AV)+fJd(Fi-bfQ;~x?1&9Vi-m~ArS8uo<xy^RQ|I>pz>W=LTNB6B0L>yx7@9CNwFlT=ECaA>{_m19dSKM6z3halPLtNYSur031sOR=Neg}Q3(?xP%L@IVP7a<MKc19zBDbxBjcP(cr$NTC2f)2%Z!W`9cvuOc8k+%L8WU@q*&{Q>2RlaArO*F|PD-ceTtp>{Lj=N}JsO8}y=^g7iDP-d)hg>X+aftk`t7NH}y;)3OEepO)-Bcz!1RFltEiGqFETEgIR1~U~gcp;$2TJos+BM2SY-sy8;BndMD_kTBli0x7v!jHXU?JiY5Bk-bc9!??C|S7B1EMHolxTyA#Y@nbu##WFkwf<Cr8_beDIZH1B36C{sCrR9z(=zwwMgMYdE5?Y(b&L2*W5I(EVTp-<`{>=@W>m+2o0|%mN$_cu1T=E)hacarg=8e;ABOo{7!;<YJmHG2D=SA<fD@cTrWU&;}{8fWsvk3k#V9f5gAA}{VS{343D)?il($v9ib>(lSoVT>kpRk9p{y1KF__G#KI(uI+`qkf!!3j0@S?v#>xzD!)0GW7&yUrbYMnn;dw18l>*q*E23;J!kJ2lui~qV=DSB4DKSXM6d?R3$hi^h!qCr*W*;S#Vt{pBlHb4;4YQ0PG2A0qz=;)!E~NI(V;_uHA}EHS)Y*JcY3`zmSG1r*gLk$Oh>m9)7g{aWt51YHPlS(2mpJM@cfNA4er<U)w|kBF8AY;_yBTp^fK3zEd%|sN&(kO=*b}7H4!*v{!sPyJWp0o~UVQ+#FjOU7jQk4Y-HQ>A`QOr$Sre~9>lfpEs047F1V#`hyS2gYqi&_X$|W)VmfC`;9D(z<g@$19LkIF9{Ob9bTnfFEuBYG!dqVo&4@)Q5R+^l``~9g4)_13ISKPY&m}%;IxQY_DdhkA(Zz@%L#8By3Yuw^KR*CsRc9E~kH%nsG!>{wOtC(KV2p=8hG6k3k1UbSlE7*1FQAYj_TXciJY@S`O61d#A_jR0`_4mO!J)LACTn-b74D$koJeMic6TPpT3aJvh8$V@v;Hi8_W~BUIFHVIw(F&tv@e-Bn9lM_o5Vfdy`8<eBos9*uv2k6wYFCpaqx@3ZlH^p)92VL<Q`Jw6@JHP(nmc&!*U>Ga>V>o9hdKQ~F|D_|Z8A~?*Qr1NDrn;yZ|5BiL?3*I=KL9V!5>mFHL?DN!PRd9dR??r!s0VQGO+6*VYsFJ)x+QdvBYE7Bb*i;tVs5aH@0E)J7uro-uvC>;){R`&-~*#0KD$UfAdMZ(-E@M=1-D89NFnz+rfL}dXFA3Pi@f6GRPiRJX!sv7Z=&o#poItW<gx4G3l%PH6?3gi|Sgu&9A02N#5XQ8}<<G&D~d4=*CiQQ5#t$oX=La#)PO4QsF}zfaoI6#3sU2(aL@tU4fH(tE;+%&eSUSp;9O7I;v276iJXckeZH^4&kQyelUdd9B{dUyBR*Jtcyn)?C;NFZx;Ra&iplv;4-2}v&7+A!`!VzVxZkN3xk1MxRB&I%YH$}owLNlIBthZ*h`|zzEX#<VF-)&*KDbtCx}$aQo2=^O7VKYxWCi>P@=?vuRnEfd~9UEK<U5*-Hzwd?GZ|>=+u{){f}huR=;qC_jXQ~!Vpec!NlfH8RK!=v1@z-d5m`}I#3pNKfL1Bh~INRYhZw6v}xF7W}Z1~(;9zCnrA4ptGDfc2mgJ(^tj0>qvMcrpZHUdV9PEHP?_^tZwyypf<&mBfyjEHtH1X#S&lpMQ)4hciNE)BKu`#B-ZwVq0J2F3{8~7v^(9oVs4)*<O^znfZxhThj{b(5NR~25jcQCUIpSR?3oRQbtS^^z@{L+~7hO@_=2h$CCVB65;H6%b{Gc?qobs3YmJ+Hm-C3FAiA@Ado35SR2i3*#S5>S(lmtD89>(w?QE0=T%zdBxYv*%PFD3%XLQ&eq{~V~dz^U~Ld3yT%K+#Dy6^Xp`__0G4h??9}g_M+L)D)$Hb}nm0JQ=Wrxj%_KIenGtewz1O_Ri9A5;K~p&2yW2BF#4SqOeR+y@4l<5dS@ZkwO|MP9?O}hDg=X?e~P0Iz>=xz>|8n<9*eKVw*SF3#(|tMyeip8J_Q-Ia*sM`yn8B?Iv`kAMZeU(F%Omm#NuVmn-fek<%CC{K=cH3rXU~Vp0lTR_lts^Tv`b<*P&^8_6mJcrRNM{Sf~sy_q*aLaeASH5Nh{g8@_cw?^h|DE;^CPO5D?>Sp#i&n%+u*3q(cgOAlwSoxlJJ41W1<Z-M9s?!v<bCswVw(4`?Q}G~-v<;>ukunS9kvzy_T?2p*9L>X3{9I~xuJuP+RClw=ka){_sk3b;{NUS(SIFv{K!?4Us9mLLn-xBe(F`RNY^!_xa6?E0v3+Lb*40sP`=?n7pHI^sM^!k;YT}ap(o0vskorEw1=hE}(RZ(rvTqyr%YHgxT(extR_a$C_jJtU0!(S8I16YpgO{T4%QyzF(iF@=D~ZyW(8JBckNzazZ{4J^J@mRc2kT#9-W6&0N-uBAKTZut%>w|Zq8B!46jwW(iccjSOmh74cTIfd_FjP+fljvrWoyvkJOYw+*@cx4<%RieP}#--{R?)kfcF?AVlt`dS&U2y^=lpEUf#vtF|-$NgP#JIAc<qJodPfp=lib?a5`AvN?<PJKN3Wc53dY@gb|fsS|K^RQ2da={>)wyEVo;WFQ3tZODu(Qs9l<gRo6bf*_VA<@$^7(?*pc${l&C*2?(+0<Q3G$!pT~HWB?N}F|W#a*i1s}f$o9?Y(%Y~p~g(85<wXnQ_#bCN^>8@Wu-2f)Y5-kezk@5J7R)0TTsOco!REHfdSdBMJs4u!MYU3<6xg>+;H-*AbpKA;^shNe)cpCAKkKm31tJBcn4Qb+aJlC7YwKX$1Sdtf_)F2W{`wEgMU<Plcf5)M}caxu8|41K<^h&o`_*hVBtXuNB0Rrkta~qP0UpyXfRbZibi6154Xrj{^c}RXDFt_;G`<beQVDOq%<b2JkIzdX#-sm=dO3UXf{G9_Cmm|xRm|oR!zS#)e#L9W*$rG<Ps@C5JilPfQ|IBB_pZ<SwIk;2UT%dnGhA+|1HkMbkEkk#Y?@K4e2b+$U^vw-9i}N9HoKx=!U149Kp*ihT=Pt`>M!^TNE{Z5Zc}nQ1w|vz<8SqLABud#EIs%$`=F&nRFEr9!^iQSV4X0OTumQQ1f+q@!&|D49d0>jN5c^cJO+?SA$33esKyit(!IC&o|=|%(!StIzj*=Aaz_%AU8!rWUE0dV7fuwk`Nz&dQw(+VeW+;hUL+|DYTyD`>m>H`2t<sM&X4jNzi1I3y^^*$i6ROJD5HlN<4=|B8V<j82&ln-@Kd$lkjJNpFn99*Xn~SL_<xC!3I9Ea8uf$aq7x;yoi7j=?xRMV2&KC4~Pnl8AjS2+a}oh_j;N_p|MrFwb@KiV~Ug*Gjn_8lK=HlzYm%eY|EZQ4-~0I$EPy{({=&n-p;BMR0<eLBa1j(*gX9@)Cdu13%m%o*O?R!1QG$7{Fnx>tabI89aUfrl3uB~b`4^R2fciR+lSiR$OAPIxO<zxv_NU6a~vu+4|f4D1Iz$h;;9xLxg_PBr0<(DSJ^>Q^-~#Rgb_kG&|}%$X<4e`95}?oym4E@$`&Y(kX6Di3-32-B&O*~SzS{#JCG7Hny^7gByjW;)aRbhHUIqM4Lo0~2B|=DfV1rrfdnit4410hyquyIKOU9c!q<@Nt*_HlSpi@SNk8dD;3CSuj5nwzH4>gkR39y^J+AD4qxw^5k$x7D#%?B$Xz$(NQ7TudQzPvJ)?Z{@jLFgxgU?*07fB|HIlpDp+o|VX=&_bu23ixLyJ%hD`&vP#7^%R=0O;~ZD~tMPXdfT-HeVx}mzhO|5Id)}%NkovpfBiN47;J+d9==2u@@y4V;OF$Tji2W6K<RMr6w$vKwAWQx2Yzzeep)fs+fu(Mp3LI$CwUZs`yTeZxsOI81FU(3{6Cfk5w2if4N@QB@azd<Y|wVZ633wFc<oS=x~WtF*b$0U-9py1pl;;O&IbXBlId2%LS4;LsfU8WH!;N0toFwdis^!hJAtzKklb@ei{IaU)|Di=TMLLcTiw~+CZGb0V9L1?za5^CN}30h)-CD!K9GF_dK3(=2-`w8aJ;W4vr>om6h2j&9nB<tTKaAL&#Z30BX|0)-*JqIC|tvr&J6Ax=EK&F0Hj{vfBSl3q!Pyw$&N~BJ}lBXHuKmSu$o)1|jD|@<3R?(g|1o!Z@%Uo0J-iBUAjwWt`z%n+ZAqygvB90;9sWmZAA9A)<qtVIqo}U3g^r$L~3&E>OxkGK`6YcS*$9iLII24;osnhSJ#A?1qY|*yCs_4&5zgT$dTKEGA<v4kEh9pRJ*I+BykK<;5{NG<2S969LQ&bn3Bd(57K?W5V8c6LZa89&L0?UzSo-8S1g|L`}=~6bFLi2v}BWRL2%j=9S3+FT4<s*+utH@lt^0FL6tk191^M+7_vd;D-p_4RP5V;Y$o>6k%qSv;y@77dA6;A;A!v^*SfM6`POtPd)B1TM_!CaF{vJE0~2kdJnUL6m#lk9fVq$&DJX9`jc$mxW8&Q&NR|6wEVGi-U$F9J;w+Jg4#*i$T&y6rE2*3O1)75<0^29#mh>qDu1I&{np7;Jzu4fyW+edC%*CJ8G+Yh_V)R<r&--~OGj%_B`?uImi4s!{3MEpYIaT}hEi_9-_xAlo{Mr>xtEniC0No4vm5S)(g<!MI+{g%|5EZgY0aedv&#v;_=Q5HNqRK!Xp8BwevtAjM2+@8KSnS?cC7S@<rEY*4)v(bc)wE{Kgs}xh4ZB}THl#;o_?AjvzaMzuSn9Yon4ssjPpv%sZbHnoTeR1Z=$#(33W+;RJ9><*6?mw?*LR%paAIE9o@)E{(PtS)`9D}9?Y5iK0(GsdPr*(%Q#*wx(SqO5g%jE+s()@g}*G+b{K^RB-yQYNW4ZKum%SV-XIDPB(&B+DoGvmm?O&?GOVFRje_zWnmej^3obvk5n;%ucA40ZRl|^Q^7Ky3bPMS?MHOGLZ8P8Hf~lT=B4>=?=2d$|d29D--o1RG`~3QaI#x=7JhCwo?ork{)Gt9k#MfEOFgwhzOEK2`kwDF)dc{NKv^k)V#lP*WBbs~<<Jm7sm;3<sHgZK4C}y*7FIqBYjM=Vjv8ih`rq@v}%|2aiPyhQWQ=3vKpS6OUaFbu>ku88rWsCzuMVt%cY-?7XJlX1Vz5nQj;*hX(GtO<=NT{s#r3`%w#8a_;r{k(dDRB0^q+a4-!YGr|A)tA^&#<hvG!${6UX^W?zDZ%wrhfTC_&gEb0E9ESdADn4f|kfkR8DYlJUQlm>mE!*HQa*ivNFW41L~||@Iz<(eW4D7rLKtKa-#1sTmsBd20`@dJ$c&Wp*=QnjaC3N*(8N8!yJv5OO8p^yN&IE2-v@1v+&Zi*j<h18?E!^xIO$~O4{5LeHjJVsnJ(Bm?Vs6#qg)zskIWd%cRa8w=^rFg<jlkQ$RZTa=1Po>h@&JF8wy+P=@c{50B6VAg>Dr{F!-rmAZhmz?h{a6*40N^$#wLK>>jn=v=8&o<TblMhex|H@ix?=j*wP$FhlyAGuqg*0WO0r|TfcMRJDA@Ut5GU0&u=%a4V0Rm~85C=f|Ks%lM;<Rei*BwqSv`1CyvYn&Yl5tWWTMb$L98*pGv&2V50g-9e`c|&{{#UEuJlmH%y0bPc@YOq{#qew56(a5TOB|VFEn4A4dZHMor1@l9mBvw$NuS6!asNx`$s=|OqKt(ahN(!Q3puJSL`a3AZ3LqpBXswHdGM;z5GU<bR6qu<iK1L6cl8(npm}8f+1q@Ouoz0=}6HQ-Ijzn0<JvCvm24^%DFHW*Sxy+rH^)tm`5{{H>iUJ~(Iu$!WXoDl4obWbj1nZ$}WGqfHv*eM5gE4sr_kH!y8ZmI4cvxzI)IyOp$?S~lb5?rhzX(48=V0Se`Xpqa+vl$S9tpy^5FiL_W7rrB_Jf<J=eCuNL*S)r`tM_b@W9ZLn!8mjlk}W#u;poRe|k?_pDMvXDeZ?qRsFnO2h^nc!k;ZRCbAeDa-La~B~T$%Vw4kcXjQeCM{nmrFh%u-{7e&1$`*_A))H&*894o8Bbw`)T{AnGmeDtDIHbB-j$qexWhWyF<6Zq3uW`stm?tQ3^aVtM^r2Q8SI?wypiqXqpGm7ApK`e+Z}GCQMfxAhbr7B!gXy@5@TsTPy^_b6H33We(zBy#BS)U4@sdcfK1Z0I{s2Dk5c8}IO~N11nkiUZX3c1!OHRZprzux1T|kO%eU~~XPV$K?JK+`>%^1Yc!`-_2kV-(oN@$cdW#)c)hzX*2x;mXpugjha78g@sdZxO4)^WZ3xXLd1{{@5ncg2l(&P1YFp)2U0IYvCHraAp0q|RcR!w2KVJFGU)dF`k7kT#3ZQpk@MPBYy54-Hvh9+-!uo&yyjC^a1z*wANA@SnfXkOgHBKb5<E$6IaydhUpFFc(AK)Ge`r0M&$xp0b}tRK$XPjmELCh6qL*2gm>7KlU@^vHuN>8#$#_VF9J90dAQb0S^R%s#5qeH6KrBb1CTvj*y~4Um!4rbW^<46sAJV?@2T$1d(_g$wi&~mk<@A&Vo;hg^Zx1h*6y!zD0@3`DG0xiaATh4Op3Jor+iHB4MD4M@fkG98>FOKBQq9LTXPCS!FXZETqYgr=4(VK7d(bFW;5BuPOK8g(SmLbqmntVY}JwP_URD0Pau&LO53f260L&^PjC}SqlUNe~8Y~QxVP-kOOU2aL)U2l_YRjz`2_fjVuX$Xe48h{c!~Zc>)2ZndkRPU3lsfR?@$6V{0|W!V{*V%niQEi7ajQ0W_eHXI{bx5%ZF;OybkDj~%>F8P?+--zK@egeH)M;+%*dT#vy}xPOzE8H54R`gK@@UFX%yT9sHQ{Wgc=RTB*W_;4e>!F!Rk{w>9Ilk|xz`Le=k3xf{_gFvHyP<{JVbJ3!>xrXC9oxf_O2=B%mtFCE!X)tB@d9N2}{hI?F>9Duyxx2!Y>UXUHc`{*#)d!awRFLZ7SjunH;t#n8278M$=++i(OR+NFaz^-7m`23H>=6<L300n`RDpb=Jkk7SV@SY1=Gt^Huh(r^#KP&=FLfX)B{}2z2Uhx{1z}ltNo7khfvsJ9b2YcJlWBB5_}yW69OUIVQTn?l1v>U*|Jx|xHL6Sw6SuJ8h*=CA4d<}Zlp9nOa5<;WJH;D@!|5xOdLeiP-Pc4oPssD8G>j}8K`d4sL1q3ezc}7*bqXK*+E4s{GRhj;zojN@-y?W%<{tRzTt%I<I`QS<rWUMu1wVpJh8D#A+2Ufe!iJTe8av}h%zMdh(cGIsa4t*MBa5x*XlGbpmFQ(MQ3*1mg$RB(AqJMP`R@*N&4HoP(MSj}6|=%rl)?HQHSuC<F8}MGD&23m2*qz=y<OBm_Q|Z@x&HMnwR~oij6bT5h^I3gGHCiFw$cpWB_gq5uxtpJiF(y$r0*)%W+@_>GFhl<Y{mT!^+*PXnlJzD=B#NN_m|6LZwm**ROvOV?%X)CGq$}UL2`<175@inr<%O1V=O-hSlH4pf#v)*dt8-tiMW>GQ`<3XxTFNBp~cH(M5~8ne>K>lnTB89@G}wK$aYn-$xVIWbS~+te1~e0A<FTP{Cigm$X7O<;JD%jsCw1qfOd~It*1a!XosHreemhbAd(^-!X}3hsFG?`qXp355-ldi+TjQ*9;xbKnl2J+>eey@LLh9Zx~`Ik59>e5(kYn<&joqar$pue?109(9dMVOVm_M4pZ)>*ouR)J;))kf=+OU)M<)a^M$uOLJcR!X(g&Ct>7+#RN5mWAc2$gS&be_~=LX?&qs;_rcMtO{q-TCLc>mzE#x6m6C;YT^2@o_?rb}oHPK++0A0Gl%>rhi>z@?)9^7=Ex7Qm(PxT}R8QHGT{#0*iI(sDq_Oz5kKQ^z*IkZMOxbI|)hVIj0tWS4cUDnme7R_8&JHnMzCHN{VKfZ<#rtO^i8F!xr4!GiR&v$(diQ6buUAoEyB#<S6&O-JzU2m>luy)@@W5B?|j%0e$mU-z)J7=x*pw4F|O*$V0rsZ?i9$NN?EKH8EtzpRKRf&x~VFY36cxgp(EVM7vN)|01UGaw;!{IY7sA+?`YWJoG8vlfQFbfPA=fhg3_5C9>^Pyj`b6>=~^PZOYjwVmuIpu`b9R@i2sSHdSal&(r5Y6`;k0-#TY7*PYQr%fIpx$&d$A|hs1%lW)>tJlD^;H|hhf_?In!O7g@dxh2Cg0ZePv_>fCcI17s?er3gvq?>_)Gw0YA-GiG%#hri#g2PBKZM-^bANLpL?Q@rvA?`^UD?gnVJ%!T)0IfYRVXbVGE3Gut|;D`ZS;O?0BD~0k5A;yM-jIIAjjREpjj`NUcAP@;{I~ASIR$7y}r_imi`?;P4z7oD~s_u)tupzW1?v~_<f966bf9la}B&Had8J@UsN>twc)V2Z%Q3AqWo;?RKmtcSWM-*OwK0#&bi=1!0DBC00-PLKB}`#WNyHMIV02vXaxZeaxXdWWC1WnkBruz1}>Qth%lS8tk~9PsSi|w4nLu`Bgn%w+>D-mspXihg`ojy<6=RE*xOoTS=$NMQMqUVA8{4>xwevB$9?7jlYHb7*d%PDbqZ>F34@>KYh<kDHUJd6Z98yO@#`IqD{(L<`IK0M1BsM#@O&CCF##;!0ZQV?B|8v_YH~$z1ONcQiU1IR#TKakR(PkFqV)wHroYcQ>=Yj1PpF%j<w8oQq@<+Gj+<;k+e3Y-sybBh4Oaq70$T#T-k<*GJR+nAdQcjwgk}VU2&mFyp~pIprJ<prp(J|R5#{PK-%fqhU$f4K1Ik3^{fI#R7XiY$a1C@&kfaC?k_-jl;le|L28vP}hzw8LoG=*~1`rG*6}^5SJ&4Z8K^dq)lby$bwH6e$5KRU~A);JJq&ConP+AB^n}*RwLZOI|PKfHTAW0q`4Wtb#V`QTWc)*a1Xiy&;WPWflA#GHMgpLQ8FOy+#fx`}%m~=V{dnLty1;%pJED*ubkVZCAh73zJ<wi`X;a$s*KqyN@grfo3H1C3t4V(>Uq_G6T6s5CZg!6h2ebG<bUH$a(7x5aZdt1-f5}U7oo;zY|hyB-!P5<~b{dWCZ>n`WRO@DT8shEkEtlr$T8UGHy)4gFnE_+_v=HJ+#&z-UDF3iPF)#Z0}?EI$vtrIn|+oAGv>$SR=>5kW*?!S)N+<fh+jhi~=Av$s%w*JPujQGBoh<|yPm#*#1sV&vh4;k^$y<d^BZF3&$w*AeP{GKh_abZJG^xaGS{%3W}PR8Uuy=47Y_QXc^#JfB6Q%7V>MsLf#sck~Xh6)d8EJ!AaqHA*NJIPWGx!S7Nx{*(kXt*ePkfa9<rY>l#&cY`nmfhQ;>t56DI5fy$;OJQ3Q1Gx|IF$h;(pTQ1m(x#|B*{`4B3Nip=};`%*aNW-iUbPC?jl8S#wS7O;1n=%K~X_*nJiO=L8y>SeTT_lcH6Ipg$WQUR8CZSYb*hQNeW033iHB;CdAAi)tVz9NhkwI5(v<75MV{1959?rdF?lAmdP5Ewe{_|nauCz#0gVDy-t?Fp&TotgE7LLL4AavuDd)9>)Qkk2|BXd{Oov_%mpp$ddc$z6AKNTtESg^t}y2{`)O`K$hYnQ*nkd~!t3aML+Ps~<9Nn}7}`M>C9Xu{w><U9Qc(*+x0s4v^m487@}XKy7gPEmGOP}1l?YMI+GTzwVP`xO<<r@KI$1~EqrTjX;>mX9-S0a~zCG^!YfME?qtYyFK@JYorH+F`AM+ZGFu94X-`J})rD3IaAHUS6oltw_50u{WGorOT3C@EJp~m`nyyv~G(Ngt`UnWk+%O6f8QQ&CR-CQhHxcI(*Ywzeg?JwnAmBi%B!)~4%I1@8#v>N|C9LX}oMRwefB*H7h$|z)2m?({<K`BBS(ZIXh&eh>T<j^{dIq-l)!oZMFYeR}8GA`QKfTWFx2zHi%8Pe)VzzHK0Ma1Un*hx*db1`WWg$#-y+?~S$txYy!@e*URmc#eyE@t1h#9+ZRu^eQwU7qII%~Fv&2YLuGqcQS>(%@9HLZ%wc0~bb?w1CvveY`%cWJTNOscmZ)fQ=2kd@23NC2n^qW_ArFig`Oi;c0SJRIKUa<GBawfk!0+K0c%elLs8Gn`<X-yE>DohYq8EeC%`in&=;mK^uxDO6svzhk;jac+VC{gtclpsx9N}g$Mn@yG70NgOs7tT}@RJtzH>YAyY<C&-C@BT$?du*DjBpvPTy3EFyz|JfUUW5M#n(c92IdK8dQ0*DjVM0$9n`Xi<z>I12K_cpg=XqE9{uC556;IpY|rnkEJ;&yrPQAa$A$lheMkRn&tR0F~PiA_C$l-?6i7v!`RJZN@AoYKcs%%@b?I-?A6S?6i5|k&(%N+KOeWU>dVOe&*ZKZTd=17RF4>)2C*-W%gYw|K8J7;Yep0<!M42D3=}6TMy#R^@+Oq{?^sysv3P4p$%)FNBN9@kz=|mBlr4dX;#zQi~bLhogJiMVfbT9y<fi4=}{2@(Qs7a+DI?jNP1EyLL>40DCdo0Y$RR(qWika-`>55>Jyd<iVWt$La~72V!~i7E-WlC7ZwT!78Vl?CM*zCuz<p1fXQUSJfN7cSWE;kU{I;R3@}+t12|AjTo`aMA%K7i3X91^@n8bs0fhsL34&#sXkc*w#zHY&rUE7y2WtWfDjX^-7%-?5V3{nyFb0-M01nfH;$kvQFb*mv^p|Nj^KW-#)}_&<+N;k-<7CFab~(eX&$<6_?tERg>n-P7*KJk^)tFUpq<0WTlWk-PL?!g7_1)e|yzchK-2CY;h#Z|JFUi{u@;vRuOy-LpAJS@W`MveA`Yv?Pl`He^ieu~Vwixg5c?b?AQj|iNt~M(su^+x@wTV(%fjKsEVt0i~Iy--KQ0JtL5iRPAeC^qgmfM{kg=^k;t#?sC&9E<>x`L^^UWLz9{d&i52@+{MNwn0`UJ!I_Ov1AonGp`O131q?leHQnV|dwV$ZPLZdnuKxx{1iH8aVtdC|aM%`u=dNQW&8`0pmhqGM9_OJEadEJJ>b@kH-QX9k1J%nyLHBn&^*aV=tMym=jOkh`!z0b5*Xvm<uJ;lXjoCEu7g{=&QG#GrjA!k=l6r`0^2&+%J#~kZo>e&D>vAYO8ZRw|(l|scqY&m)=g-ja)Tk-BsRpuT=EH{Tx4z+H3vA{XX2KoBq7D(b(9{E6(rBwJ99esEDYPGC`Xi;sn2?>h@9E@HxF7!@N6)U+9M{T5H16Yt3an?Zw^IPKB^zC7R{$8x)^kZ?sDnGN(4(h3q~#Fjcc84nE4dT-%qd0(8hcVii~gd>){aqNsre9<E=#o$BSD()ISD$IH8<)>FL*NwXvjlEx#VL0P?(EYe6sB0S$N0wGjechDZLJ$7!IJI>V5@O9nHTdCA971Ss+-^)<0zK+iWhC{{VfC+<%g90#<ivx$1(Y#WI>S1W0C|%0<MjRDUF>{(zVlacr*oV34j1#IlfbongCOKCl<al}x3y4hWcK23B%T<M8h;F&VI!Xj>C=xc!YLWx4v^J7E47>~s02)XSl7wN)Tb$W<QuPcs?{4gsjK!i;tN8Sdah&e2(l|4T;i>o8k`<jCqnO=)z-XNjD<RS_Vj^k(_Gd{^I_j}<nbPkMGr47L!==j~%2iaJP_NFz?DYKUM7V(wE0^sd%heJQ*Xr8VE3xrZI7z_a6GGu1M20LgFLwOLZ{4VtZoZ~E!CvWz$y9x{y=rUY(Ok$Z@2}F*Gx;u@j2HNGJ0nvoyQmtJKB#0hiqe=70D>Us0OLRa7#x!c#Q||J91jyc?mGk`N|g)H1GG>f&_qawoPmTW0|Ns90000G0L9qrHLwobZe&pv;4#y7(z0-{rJ7ju;TOvoEwfclPyd)E=CEvvcIh-jPB~}YozeGXlL%ls2Pz0lx)vi1BLdMd*y&wdm&NZZi9$AL@0Y9)6g!H0^6`Kg1B6pM#_?gGIaSF77w7!DV4!cb$_2hlKpHKr{HE_9-3xB&5s<FCOq~jQB+jl7f`$SHmvkIa^)G|nB05_EH=5jvC9v^%f&)@~{ew@9-uW)As9%CEY2C#=K$Tw^jwI7tfxLX>tWOYw7sD2~W;?6RHy=aNw-0yPk--2yr%J=m`&ykz5r~SEr7qBs_yD#y&n5tV+w|yVav0e;QJYX6;(!ha;1+J@n8s+#+C2A@NYY;l?uGxM|5{aGQvPaK8TU(jOV?*RyR%_1aewYhT)Qve=@cN<6*iIVj7yiXVHA@Bp6f^wA-lMGW62hpv9*;E&J9X5%%JaYOtZZ6ZrFx0NiA(qN^f3?Nc{SIi>uTa8@nHdb_#Zs(5zWXWq&=+yC>8W^LMnml1%0^2!Y^ulMa8Vopbv`a=f5B2T>>pxh{GU(d<;!tAIGlgHAm4>cqV&DK-kgE(nzCR31Z5-I1OO2Dg&*_H=<@z#^Dfg+uNTF*C&t1f5v4tLuGmcz7TE_IBXNDlfvJfI5liy4CoSy~r=4JH&xanSNsN82WdddYF1R{t8L%W|?2SX$tuHVSpSCuk<L&r+7m|4u_9B1Sq~sOv=n=TIVN!ABP@k&$P~%m6Ca16m;()+FF6o)YA66LHvM1Q(-0>yx1MVH~DZ*2TO)s$A5?T9*4GG6$hM!yzvjpyirdfFws3e2AYyS68xFEKSnlP4cYZDN<C<c_psM!oj(xWWISy#r-|uf+&CWZrcc=WmI5?|t(!Mm7^or>S!lIjs<?q2g#W&QFf2Vx(pUMgwc*GSug#b!So3SECW;@Oxb(=(=s=gzfRkUZR#{%zmj<^N-|tP*NM6KBMFde1cd8dUz+?=w^ZM1sLB6-5D7xKvO+Acw0Aq=~n5YBO2@6pnHkF9S$y0?2qQ;<*53OmXhr99&e!3Niy9?0z6c~YPTHSj?UZIuY)Pp<svdKXno-v+b{ttBK)(>+%$C^T^ii2ClP&_}rL?(U{+3M{A77g)}@BJoK*DWxt49te!dUs?BX8HgN;{UuAVED%riV!&}u!TrMSzb~bH`mYE(5T9xhC8l@TOAv=Xi)wTV$kM&3T6_j0>yaJoCDg4H_UsbN^*Kn{Ix*Lz{35}_i0d$((0lvL@S3-VPkqhK8_kCXKy+ur1^$NE52#9r){r8`T{6SsHb>vKznZ(Y9@&`qLm_tb_&XB!Ibd|+onrU>sZga;EZb%>Q-{@BNlZmYkbBrauPng^a&_(Jw!e%JbuMmjk0W>CIwQLhuN8<%{od=3ETpdtUlfeI3Gb63*y87CI;X90@v91M0*L#GW#P7{ZGz+xUCj@HR`3j*ayq$YxbjfRL##?bzT6~itF-8>$rviZ0@Omm_C|vx*NAt44IJ%mcf)Cm;4v-ox>mKm}vFstB)tWQ%guc@VK~r0Q=0e?FuQr{xB|ol#cR*cbXm)hVpp1AO4k}F67EVY%|5fUbo?$9Omfuv~=S@x!xIG_s&-qJdU4vf9a)BU&4xdV-jsT+Z`HBzz(}zLp{j3!T8(koZG>x`gX84diL!}{SD1Q@H=`_e)Iz^1v4U@!G_=jZ$lF=VVdI1Nki|8e@Ww)JyJ>A1;*EKe>aKgsO8}F_pD_tq<(gq2AsY*Mv}Yw%|%~;jmnoLedD20|6xr%3S`cC7S}4{DpJZZ9e|YD;7QqPH8aq3#Rm&(M}vyA)|;h+i?DgB4w^3g@`yD&&j7#(h$4-ni%!Gv98E{t*!Uds6>rZ}jsj4vNx9508a1&kd1?phDeyE1t322*F`P3-)-vOBjilwko6SK|uaoN5tey5_(v1VFYiGx!c89TD;_vfVf-@v($W#LYq`uA;Joly)`^}0q2p4ATXoTb=a(~q-QeR6r_e<<-G1}cFwI5j`46cD=^GIVD^@xN#cVV9gPIv~eBNMnd2UHk|^iZiByJT0`y^<NtF%v<Ju!r=@^Pu37RIDFAD9?35ws|rZ{Pfp0ADusXtm;&W#K_gT2P85qVf44a6N-#f2BAn$UL_thcp{WB#G#UIITf%F4KSn(Rc`!yR8yRb%Gxma)dnK6&0xf7F(@vq=;4MXRMmBTr97h4iejS*>W&buqsHM8@p3%(<iiQDd5c9g{AgD--Cyw#<6B$516*ZXe0u6P$tLodb>E0!eP~r2s^L_Wng9M>>?Z2T6|U_fJgO}H^=GZLac?R2sN)Z1pW+f9yNcNq#(8N*J@9Pfge*+#Y0Y_F>>^5_y(th9miKu^ut13Q;h-+D%5*S*&*aqf<dEN9U3%Zu!T28jC8~Tcd^cdBa8=l<H|+w5E_F;9zO?o3?@`$`+GT>U%YN632BIr@{#eqXY}-m&;+;$M#gQarfE7%4CrhfdOIxYSpKcj&37*0GNMx&Ecd}RuxQM}+?IS4BPi}n<L{42uMHp!>Rsk-6{%*5%%baa6K<ej5n<mP4Z=36~cq7pEaOwuMpl}y{y2leL!}Nc@@Z*#cD%;d?@iG@9<w~<tm`hTkXC|y70wXr2(g08hyNhF!X?lPC77Y5Bgrp<CdQ)k?hKK*@LM(-OkQ54whcVF(!ajD&KG^mpfB^-tV8M0Gzg+pl1<s|EScFdy0k2{Ow@jWsN4(7^XMfNERFiCk_5BsDmDC`n_s1|fj|W4IWoMkrZ@4ZNlWpC;8VcSJ$Hu-EbYiVT?xu+vgwblBgv$R%m6FAJHgxsVBXLBPA9yJ^;xV4DkA+3Zg?NDNKGACe@&IZKzm@~!Q6U<aL|UsbG6Y#>|JrOYkj0REEKpv1=w^Huh16gGpP=l0{S_rP>H)KwQdM*>Cm|pWMN}|$x_?Uj1+;D9U##qUr{(T!w<RY6bi%VqQ}qpCciUS~Y5}PK3XSrOeGnW@${kGzCIm8wmcpG&=_iE1a*f~tPxplbjZp4f2#?qS56WAn+Va|ooV=a-T!5H}8RwjibjU}l4tsKEju233IaejZl*=KDGqSFF9J~}E%%H<2l}L7~AMui_kNx7@?C6)$kP)GH1*sA}fd0s7NR|Sa%8>(YY<}*A?&<KD%rA?wk}~q%es*=F3gh->guBs!jg<wQ%<Bm}kdHdp@whqq%u}bZ4c9caXQfR)vF|j2j)nxbzQmW@L2z=NneOFrOa>yyw@Auhe?rRPc%*te1HNZt^rPxfnx>>}xGWV>kvLQbPw*DOI9Nf|KnC}Lno(s6aCEeS2s9gZ)ok}9YmoreVqd+FzQ7#L8k*-~x_RUzgRm;;>9#><gagN*);BNkfK1@V#9B$})9$B)dK#r<Ks9VQ9B!IOsSq+MAr;1L5Q!nZOllk|n=`ZQwZe8|-6@0f`c}&gW%Um`%_7`!ZV-e&UK-o>KuNwF5CAaHho8@^C+5W`?W{`CIdGUtgDlcYEL=cXb#z#&nrGFDHx>9GCM&ryLq$L?cFD=Rq!+vqs*DSQvVri50WN=12!8C_nDU1_BN@Ubgt@kjS-#SOBs62CPtTqsmb{5(x!1EF61kZCTneKdeykhH&3E89XcmeU>*5&IZx%S6EV+&%1aeBv<sm1LBm711V3hMnDF{8qQIJ@ma?sV1Zu|&e*nrY$*jn8_4%Gv?9*{J3Gs!`D)<K|qtC6dTpH(%)15UpC5iE{fdJiZarl~P8_C^}wSm*#DTpH@6t<sg&46GM811#-xK;e2hfTMJa6ESguMx3}07~M1N@cIZl2MLo?YaC%TAQ@)Vk`#vqY6a`?z2(MnUp$p^dv^HZ#D1V>A{hDAoJL2@f!%W4r#2aXjKDH!F`BEvl!hy&fN{q+SniEj#;P4W(jjI>+CHt38eDb!V|*qZgcwa$v{Ie>>tAOLR#zpAA1)9QIX8TFA?U}@fG`5#d4}#b%X5H~P%1oTU<St;`TR)s$-U5R8desmCO8uRQRZki4+8SqcVFBpzDhw6xCr7peRR!n-t9^{?JRWuaN>3|VlLPzZo^=)5xP)!g4DfH-Kk!~ShD_h=)sG|`i@-#<;khC7<T~d5wf=tK=F=*pTO{)30{-8IkfM<Z2EUPBVcW4fVRH;9K(WOj#kWFuUls{_>p&Guoj(}Nuq6uRQOlUza2gO54q8i(4X9X9AM*+cQ`?Xi9HybE|ib-=G9t2i}GFJV7qDm$M@e+AHw`!e7S0ug%32ZRRp)-ibuC0n?r?2r0#SDs>C)1rjQ}GLj6O6?c`hciSUsMg;ZOH9eS?iLj4Kp%?g!?q^>uJia_pLeHx*^4oQiJO?@%X<2dD-R#ienQRRdA0j^J_4EBf@C$I~MqM}<TH`QEb@UA(YPo00NnwQ8^T<fjvzo;P?arSs8;}lyfl?X-wS8RtcK3v~alPh3L)F*z%sX|6F3aIx{VJ`K6h^%rXbqN2Uw)@r|LcIei%GFc_I^=#XiQS!v@W0S1;IK`Cw2j4`=VS!Pn8`(NNSvap7t*a;Xk;*orb^(%!%02T=Vc#P!z!YnGf#{QbnDPx7GJA^9a%1~9&__*(>U9FSU6kd%)Vo3iQRwI4<XDj3%v=5Un@F&D@Bf=YuIJSAI_m~fup*i&%2?x%ad_?syih=D$i^&9D)#c_YV?ISB0y!IO={;)a}*UoPx1gTBN7r*6Bl%$(Yp1`r@Jy3G^kW^crp7SxS$hfdV;W)M^F}4bd8>9A)5fML^k@Ynd@>WZ2I3uvQb<_!6~2U;u7ExBl_h@=gbwTE7{HqglYD4^u4;b{(FZux*xKD0q%F!BbsZjFG|6pimOmE{yU)OQ~6RASCoaHqXvcsL^9%CBWGgJ%5Pnqy0P9VQOfg4;K`ysfKH<$r!1xp@XeeHR8{X*d1l;g<26AR{ta{B%?f>-qb}K{U_Zo2BIDZK`PJhLuPQlT9q0>Mvtpc468<e@M6+PmnsmaL(jLl*xJT}Q`S06zU#CEhKHs|qFqS(1(k`N#WG2E#qdcG4fik&{bym&H62c1gzeLu0Ba8aG;V|J6KojiX_;_)20a?eAz+4VnO?JK5D+k1UAJV;b!to|1#IYjcmpsJJM+j81Pc7&{(I@dFpmva56Ac57#l&%2q;N#%_vfv2kTMu!(8yo)L-hEJP2Lw$D%Msug8fmr74(zsY<RHFH2h+Ga2p{4aX5TcAycDmx=5DkqU*?!?(vMBpwzW@*SV9UTN+q&xEa<&qiQ*F*e5n`Yq`$Wukc4u)PfuzGzFz3D9E^3p13+rrB?&sdhUpWz3cXP{KSs6NfY+`qhqvPctRHBEUp(W=l-WJx0IP--?UCK_cEky@E_@y#AL#gi0e|Y$}PD3A<`DF}JXmb}Bx&JXQ45a;Ga_vCY3$W1Od;VTvaG61CDWj?ADM*kakmyemm0##~I7T?uqAu7fWTMa4pN1wEr{)QMnrqO0%gv>F0NextR8Yuh4TQS8JZGB>f`Pu^M9BU9!HlBj+G&<ih6F}MW#VYrXUvw=z9nz9q~oZ)dK<Yo3ejzhcFu;IBn4c*<gqL2b6qe&+N$VyAZgoNtq-kQ6*6}sXOFsy)-e>GpTy62ZHn-nXpqTg5*YJ@D5QgI|&{#*;x<HXaLhCx{0abqahoyl3wj*`DTWzXTS;$Or@WX)O+N{JuagA<{6|0&QA$SyNO`ZpMk-O~APLfT;0O%jE?DV(zTaJSCU5#cUBZMs7*CF;6#5SJ>Xho<9`qdWPklL8CGkAvk<K>oIOCf-r}21ZmiOZ_1>`7L?)Dt&lB0cQG_Vqr+fEEoL@Q*tXjD!9;yw%3(2D$^}T6<3s&fws;12_U_JWBZ~S4jO^xs5J_mrQ2hdj?Hr5+rOSy7owuBU`0~7@QrB<7VAAIuW>Gc^VQ%MC|4T+!s^Oy?zlIxd?w5M8ucSpJd@-|x+kI`_Hb5M@o>e;D(#iAT8eX2jKQA6-LzALqJKD)Lb3`(H_gblwSXX)x4yo&+_k>=Cfs{YfLi$k;H-L(h}=HTTTtQ#mX8<#HJ`Tfqt0RfgqwU=5|C_$tT%xB#{n8A4j`4F;(N2vZ~zZ05U<NrCR7DEp!_f}^(jOx2zWdCojeS1^GAd*RCU*S7)RY_)wTIwfbc@PX(;y6`Eh7gH8EB~)+fh8q(ZxdW}LQXv0bKuCmPtY5m;KaB+1BMGV=f8Nx%BHgmn@z3bKL#cC}l*%{2BV-To(pvg%lSZ>8E|Q$F1C0W_ZqN`Hp9)57T~Ut3HPqRx1a>Ae(!LWzy{nt!Ez$1C#!eh0y0{cJfwoe1(MYSyWC4olsQ!{uM6ZO8?!lR;(E9fy?0oO~GOm^dMGU)02*POkIyA@5B?8&Pv#qmPL@s6%;cQFDu%ox|OjTA3me&10`grP<Qjl{p=sC3uJenqWXtBJj9|xcFt7bPZj4XRWx5#DobjZfjbYRUxL%s*)#ZIa2GgwG_uklYLz>XN84S;-4Kl<|~lDcK~yV!cwhUNJO8@BO2NvM&Awo2AF3q0TG7B7VqcUG8~COZMe|O^$MMZzz7L$z@M$t<Z&?<!zjvg@yW?t=BfO+q`1a~4>wEdM<2Nd+OIkpFmhLw^X*V{7Svhh60II>Azj4k9~KYTnqwB#se}~}ZO?I=HYFo1?rW^E#Yy7Du}zM3&Vd^&^;zX$knxOgT7l*AL~vW?81I0DU^Mm>HeETA)g)GQBpOhB?25Lhhhl7K5b`4MhzSDtt_o3i(8L2VLgDX|f@msKOgh8EZAaq!6y5iV&}4PElnEo^Tt^hkpV;ug?T_j;fPR8a@Ueeq)r&&7=73iJ_>7cNUaSThFtTB2G>B}ov%2&vq*S^N^*N9oXxJ!bt3<-{dS(5Oe_GPohN&V^$JTBEwE6YgnnIPqTBHKNU0OO-pff~A!rV+A6?|6Kma~F6?Tki;4ty?s{L#16Y=5rTZ>b991qj{VFnAeMTJ41e5#am@3)1>t66Y%)YA#gM+9}R2*hpJ%QFgA9n|NOak21Oxc6W)piJIpHs`)bgW->NbuO)}Qi)(Cz16spRiBS?<!)B?@eJCIS=hpdpAKVT%R2gmu)EM;VL4&*R%M*a!^N=bqhKKBPa~;XYv+g-)O^EwKg`l=WkssD2Mrl?yI<Vf(+JbFou@-Iou7>31lmZB|=uF4MT?hEDhO5YI&sZGG80Xy!fBX9fnfIsTHKmP9FnM_9P@tG`i*SbtXhd)hokKKJvX{Uvj|5PdCc)L;P54&M;hGAO{5{)HsgTy!fIS+vQOoi$j%a*zc0hXwxIGvZzc*u(NufUpBAEC$y)O0|kr^h?h_wl}DD?y)X~vpWfRxcf2~)i~8QykTr+Wfnktl(hXA1DM>X+q&o2S5Xf(%sFi>}Ew1nH1}8e2+b9FVIy**%&V+(NGAh#t{hH&(@-E!3HjoR_sJ{WN_5RmCyx;^2%^jdoCFXyQX^^o$wpyV$bgTl^p?6JT7z9Sq)w1}h@p{p@!&?MWr}Y{vK>E~@IQ?Z6Z`r_riNX;r$^N?kX^S12YGUSy+BY9TYERz`EGdb+3z6@-E-5nd2JCLT=CUsx&uLpwP;3bmT3WDg4Tv>MW;Qf*d?=3MZg*?FwNH+7?1vgKQbOO0RS?J+A$mrX+No}^6cP!4k#2w-8tlZR~zsUoD|^n+SG#HD8}FCn!p6r~izBQ19zae8eF>b<-0M=c>WV6i#hkVW895MezuvUfzTDG7sGdB<O3eQO6NQS5*r>93rjI0-zSmSJ{tuWx$uR&57qXf^oBFH(%aj81#5jv=m+krE*gc=H#qY=p1R^$(L$Tabx>aYq^}3D@G!RA{Tz`z4nSxsIPUU8#cn5GSPSFESYx4!K3!a(!(RR@W?XF;EX1{4nXi^qk3ueyC#y5eYW-I76OD03A<25jgnE&u+p9k3wsV-Y0s7hGIPyx3C~43)VlUL{<Eg|Io(2<}xhxD#+9<Is6GI<3mt_D2I67WH|X!VeYw~bJ`jFD`%~N<EZ|<ya}Y}^#F1leW|_)&>slC;-Yz>Uk;|L#2=_9ywLii!h+C7q-)=%uRbK=!R=RmTP@+1X#Bpiv9J@JBVi>Sz%Y{X)hQrk!U8J3-5if~Nq!!&S4pJuN<=b?6;P;cb>;HvZUbbZE)1}fUF~py;huQRLGk=Pv@ua2#`9^E_%r-8bSaSKEx~K)sY1<CMGHOKuRR>w4<22Mw7170;rjk1tk7uMCop_>apW%f)qhs~QXRIZ6BcA{InQ$8N?EeN`ZyV=o*7Hl3I>yvsT~Mc!a@6Wi__-B?Zqy&V`6~=HV1)+X<VDg7@}+aW<zEj4El40zJ13|K7Pco87S7A<z*?(VUlY@4Ea9_?{*mUg%T|z^GkUtQWJSx)ZHR$)KrSAA$YlWp2H=XU+W!uDMyHY4|4evc8t8RqthGc?AH;)EZ{=qtqujF3Lo|iBZ6&a&sDnhjTOdG+_?PYV(Pedf9kb&1ijXSJ)HgfaWVs6inM_ItGpn;?V?IRKvX1qw?u+|wkKVLm@7D;M3D*Kg!N^!{wB}anT+L>k+mRKyH=O4!sRHfvkrlb&G%^P{b3D=UWh5@@CT~6b4e|~E5R%b{eDf!4yoY7VtAd9#3a3B2_gd4(p+Rtm34o3SWuOSWd&NZ$5naqbW3G}2zylJrUnZXTM^Oin(Q}1??Z565mk{XG`)ZT0^FrO;Q{@mm2Q9#gM!?n7oXA;TFg4a`l)Ut(PGdK5J{v@X@2ZtcSLnoU1E)-@D{7)Mc_$WwRTpaYg*!X9PVP##&s7^mT`ri3S4yBJR6{=V9q8i`6edS+`C-VXdm0}Bh+Nrd$`Bj{L;mD<Nkf;d2PlZDChs6XvGna53Qg(d=ZI@$Iw_&aPhaPUkyS0r}@(ZmOZgdrw??Q9pZ-U-^m7WNGM<jk9O3F^8Ryb%T8Wh@#S`vh4!a-%kFcBMK+?~co4VO>r%HK(zU8tS-c8{fznwi{DgyLE(d8p)oS>70>TbJ$e`1-U^p2((v6(f;F2spaEhUswni{`DjCpr1$fZx*#T5Xt*#a4usHoQ@Y1PM(V{V!^w8*}dK}~i>5V-P_!z-H$_)tZpY=@*u6taM>`iV;+w;W12~Qk-1JCIp1wAb>hDkgIVb~%cWo?0;9m^?A*x*kvp^qS03%}3E;OA&+2p&rAi(?A%>Qc!%C3v*v4!GV+DgO>4YQXws1!mjG&ANlQ^c`rst8{C_RM0mZPOH1draU-wGcKzG=<k_u1_*i|<X!h-U~g;MYe2ndpBFVx`zch}`5&>nG0>IF07M0aJ^5Z-mxa)z9)d~2z5RtQ!5G#8{EojL7r`X~0r`873a^2%_l8$&%)zM9=&>?AO@`d%NL<$hqDRf)cv185sdObXnuop|*ws34)cmPuwKyj6b>u~urf}iI@Q%?s?ya0pgODRau4qCQD`C01NQCsHWyab(?T?yYz6(0l^JDdLR^TBpn3MzdT>t(Ms2W8;r`X2R5$W-VFtk51FHnbCHr2-4Zf&xqq}1><3`#>=`Zf`on3Ds*W9=L8W}cMsD^leR>3MLF;@k!-eEzr2PRwrFcLr-Ja)(SuygP%v@#p4^GolDI9eK)0y!SYg#Ae(qMMyi1K_{$6Uz$w$`nWQEU+6wAryq<X)W)kdQ){+RY}Qwh^#pW+Enh(jgHgRG7?>NoD8vtJ?}LGzhb@Qz1jF|f`lQ+4<bz>ni5gdvL5c=wY{^AUV+5kmbQc@kr!ei%zBL2j`cpm6%a`1?Ls!s_d1=h%Ai@nSljX0--L2x_c*~|&ymopR2yFwX`;WsNBFw#C;k|Wk+?UyY$tgXoV?g^K!dOd=b1fS*BaBMKcK13nUWxV<S597i?TD`J1a5QMF^H;htP=(-Y-e%cjspmr9a@0YxSgQGMgQMGP0eJME}UsXrj+*_mNjG!;|T{HZxuSxQOyPEZCfQrdMLcxa~AdKePUHr;fI57i85@*MvPRpK!kLzD*E4uCslN4heS&E6%1!Kb-#5y#_aI8J5^raDZVQIPgxMd!8%}AyLPE22OnnyULXb(<?N#O;OU3}+62Uycjua!1INGVqfl#Id(uOSa=gO!qXt@Zj}$MG43Bv?tc*f(e_8h7fju}Y5sb4n2-WxHgIGm^8!EMISYfHY)N9oqd!VWz`<+z0))M?o@mSc<G#FsYK$7}7JSN{k>fW~4Z|&D(vL*@-pGhY7qUuypAnv-VE5o`i6S~u*(2UFELJMx2;boOZgq7*=*&7II>C!*JMNk;|I&zUVBd(w)82u`}HW8j0b%2fTP7~jtEY1S>g-Dk)7xr8F6xS6)?ySQ6jFYz)M3~$k9T4;I2=pX@?Yq3SKP;!V%Y?2Zx}NtHVnt}L#iR+4Y1E(zaSJ4rMtLj=c*Wm~u_dsD$7^*}?*g-_fPFAGNaMZmo6fuSpC#Zel)jLpU7oHyX5&IDPcne{aCNI8{_se<F4hC(I?@6jR#n>frdTzfWN9QT>H5|jF8_wp3R#KKgH-mpQuuoi6~r!%kycZAE08@H-+K}62PLD-`@>l;q{f?66tepKl=j#ip}zjhUJ7(>8=P27>4UIsaMdar_J+bVla}4wzqr$-jPARwU?B`P^C|Haj#BJ^i*p=bK`{^wVS}^M=#c|@HqC&<#-^;veG{G8baN3TEGbI~ZAu2}8n%(NQ{AKte++X3x<2djmxDR;rehW!IgJ%~*sp?1N3HX_WVTkOgFjkqyGjD&RhoAJAl~7a_c$?_($MVKG@6EV9{55HYu5VJUB#!2b8L(y*8Kka&>W2l2Z3<g1cUvgmN?lL-LX2Bih<mvO>as{Q-+FhBCRGsaDG8=1y0m;82bJgQs0Y&x|3&a`2MN6fur&g&y_&5dRd|vAL*D_LzR-cUiJZ~`b|{E37whcj*6cFyD+iHRf5ZEzTyARM?nDj1_&H66ah(IzHFEh>t|)du9QO%&7M9ZkMx6QvZywi6q~I3Iag$`vBfM^adKNBxrbVZujl4}6Un_-(vD1Oh+AetwJ(H~zG|Yl&B1H4-d4ezcH0Rmmt9KBbo)h(yXUq5k9O4ebZB0e@B*>BlnAuU8-gUDhgYJ?BJuxOoIeD+Aua>o`?|m0Zd<%1N{Hd~amUw$;>lLutDz12dQ607r-bIJi8W)RL~OU0I|cy*HG?!J|Esh~>=6%3{hH4k6hf^IpEgkEk_LGgyPb^ThBloT*vP=H0ezA|MR^^hB%)iLU2!i?h}Ht7Pb+WtR68@z*YRhTqd<r%Zae;S0)2tOUT#YXAnK$B2>G9>QHc^)+)0iA-;D-!$x~CB1G3;X=ZRaar!G77y=@G31c0q1{huN122o*s1)ua3y5BVVhm{Ivgb#Ayyp!2JR8mZs$}L)@|AJ(P3U@X~p|s`;a=C22W19mYj)gm-2Q=I@e>YLk@2&$(8!1^6KDb9qruQdxK%@N9%;lBuiO*0gHn^VKFUSM4aH+rdPhcj??i4SYSxTxA0~O+pjfNLoF*gI9OxMdR4*{2Sgy22!@gYjyL5yJi8-;YoKjfK3kf3XU=0K!!hSF90+Qir=**{pYwtaua)X8sH^W7{>4s<UM;HEsU8<ay}FE-DP2Mcz+F5$-h-?U)sQd*!~)VP%9X6G;hF&!7Q8KT<TI}a8dVqvmMTlYG&=&9?`{dFKe4Z;O$5O|i5AiaxMZpU$~wn9@9P62(tXc`c0_c}a($f}d7z`~>71n=U5B3_%s$?9&Q51SaCJo^T~rkha>kiK;dMoYZSRIzL(?#|;88wXpOn1Nu5M`MP_0C8??<N6E)SGld1$fF;ZfVsAf7<n=7+({i*lHbgir)M&Yf_`mm&qIZC+)i@L(FC1J(d@B{8Q*HcUquCEhxu$J=s82{A793H`y!m)w|3QB(w&Xb*A5AkjLDPyl7~{e#E>2l8PJd>a1Y^sMNEKs$z|#6Lx(FV+IS?z;5pdGRtM>^j#I`@+D;^CAu@^y5%6X87AI{~`(g+EInGVlJz7$eZi-LWG}UKt#T#X%A=giFDD?qh)C|*p+MWvc#>K@dFBoQVKnSFh3NafW-~S|E%pPC5Gfb{x$=o{7YLgCNji{4YQHqKoA-GRzHuF<$Th@?JO>Y8P)krp+AWKc_bj>5C`6szo*{cMnbnAqjjd}0gc8HgHoUeFVFQyyrmu0=nm&GIqh`@@%i6P=DeXR5670^pU@ghf~i{)(wtTjA6ig`NJcBOFQ#HdB*xS8f}iDmP?6J(nA`Rr7a;CA!)PX6laOtw#p{Yjw;c~3hPhoCHgM<X2=!V((cmRG3|0%tS=RBGj0(<u3G6fy|)OWW-cmB?Bvw~XFsXs8OYR0EuQ8ymaV#q}h9#gSLs?yr!}=hz$Ae{Q^kBHqN(EWQJs|CP}NXDxq<ARv?p0xwk%;OaynupbT?c3vys%?(+W_wGfZ74(K2mH{g_E5(o4sZ?CLY}2|?<0UPD{+&MrCJ#qD`Gy1aFu7x8qHG8(L69+_*<l5ZylmCt&k0y&OOWt}%pobF`V2fn>7W%OhVzNMrUW~n&Rt(Tli75{@E#n-0<Ajct-ampj-Pd`@it7GCx>pv=tY7#QujrtOXucA!+5Ed0in>027ogPlhhBL+kVX}R_L`2N^`lMe+%|fy0I6=Vny=M5+R$>XFNf=%6SN+z87_CdtGgwauGU+8?!dcn;vEq?U}u6(Rfm#DQr6K>H}6ugl4~4FL$#M+l=<(N_$bf*t%~=PCf@%6M<q-s?o~$JSi(s_iqOl2LqD)9EiII;xx!9(6^y2hjj2~fzaoMRQ?DcFhVKkrP6rel|Mttr#ZlsSGs!mZWV0o8hX{`Da(!CXscS^9LFT92yQIbhG(Sk(}|O%yqFw)dg{1_k_A(<Rd*GC6jIG0#-M=26}oBWRo;sIm7G0OTF=k5oqT&usq{8~P;I3pM*(;{+x&E)!hH`JT^Lte0XwTq$khI!!QSFRXOY6;Wu=>M7?hHRF!HI%^@pZL&J(*S>#A!N*mMDO^aRlIE$aX=q*KUaQM<db)#2)8GwYvHI6bAcQ{Y#$q6h!RSk^GQ9yp;QAkxiqXEvr|x4!c)k&wgCGJBM;WCKLRw+V62ILf);sZD0GQh%Aq(oFC9N<4G&ykyZ3^U!QQ;y7Y-9zEzMDz&UMLq=jlWKmP^1s#}2X}A);;Fp^4O8z&MwgZ_kD;)gx0v*508AYIa#Ds&)BK6l4n}7^2{-1}y<cX{uolOCCz>5rfkc=9(@f&Q2HW24s;OBUW64eEeSV*Y5Uh?ix9Ub(ghIV%_F-PA3d1-vzW1RXfVJY(?`?a7-^+T7CLAUBs{~wzL3tD$`?5W@}plLv;iL@rsl+?QW0jT(s$D2K^6*3_p)7^B7D!af`ntiD7y-7}H_*c;mEGe<PoHFPjj;Dsp2wfu&Zai#%Sy<!JoLt|;3W@3{r>xUC?xv2BOXD;U^Xf`f8={%7<G0U0elf#^3ln$VEEv?u4BQLcA~fLI4T<r5ARo`_T4CtS-9--x`Gnu~&J=SEn7Lidno&pYD()~WAyuGF_re2n9NH&lAa0&UHlgczIVe0NnFFIxfZ)m-TtE#3Y7`uJZlNtjiB+>RiV|$V))+d)5z>XZAnMd~8##x4mAod2(14J+7p^4ZNQhFg&T2>s7J|j(*onO8@xPUY23pbY0C9hZMRwj1x-YY1G`y%}RyhF`AB1+|#R*pLUZcW5k7^XZ08CM^+8ioYS?B?~xkfojZSSaD3Zn9!qnm&l6-ZH~*}$l$xCHgy3}|-EVQ5Tdb@FVPDha%h!vlCvj<my(QEB>MQ%0pOo^C{BoAM2&SCLIC`qw4Eet?K}iyvtQNnqr_!k(NVjNWNTq<bcOJ>a*7zplRe55-YgsfW7~mGVepXc<ekn>hw=4#(>NDkD{m5#@rwDrf-TT$COw(bxjDdS1?^XuZ{}vSlG-E74r(d}J+0=>g4ysG`cE=Y~Q5ICImYgSoN#M7k-%dRV5ZAC>PFzj5zLCLOkNCqB;H$%~(Dkr9C542NxdD4@H>ImnTne&v@$)f?-4E($boJomSs(EL!!#nTy8lkWXm!R0%h78(7;m(2Q|FhEtSeWi`$#acMQ=-t!BYj8PWEMZx&rnN(obEIQI8VCV+z_;Otc8N+01o8fFHNdf@ozc`7qm8#00(4w(>;&xH6m}p$b?!LvzJwa4*S4_Ctsp@5bH5P2oP`qNYYGLLMgA70qFHz(N=@bUt<`$hvt*5h^fP-RMLBw~pISJRE~Rd>d)^BGZ4B2wfl^9HOBi9vGn89T_b3pEnfT#_)i~QdJa&6hKjVS^ZB68YUB=PD>_IV}dx{8{v50cgL%c5i`!X_jpt3s1xQt=v^3f9pLF|0mc+VOD?`oQec%)%w5D<Z?V!hEq#Hb0le*q#BRCehE?YA4TKS_Z%Uu9pAWEFr%r<@4bERk7Di4Ge`VMC`MqBOumCpxwY8OH+R7aV^252djklJ>!T7aMiMlWU$l9u>p|BthWz9{YisE0tkF2on}$RmB?H`bo&66)&bxmPLwtMtmg$e~rKM>36w-*6r|Y=nwk~LO2ViLBe^(zOak=O~plQ*_KTJjp*K3k|kTeY-AaO9)L9(ouMnS421#uL%Y3mjiR=QrO_`Ky`%pd(R^l!ovFM-F3L?lT}LB*`05A+uy%;XpwvpOVKN=i-}D71d6@*UWQ?0lRaBf+38NmzP;daB)M$bY00xo;VB=>FB*BJMi~IW^w9(0eIs0G3b8}uFKuo3ajX+Qa+r{r(0&tOYbckyh!zP9!m!VO1sM9zE@Y6#Kdt^QRieia>&EmCy1v_^>2Lf&YLUB@;$vB$TM%jh46MSfe3gks6BXJ7$MV-!$fs6Ia-%-ocd(U$@MfwdzL7iIFO##UyZ__iPM#4bF2!MfMLZ)Nu<*98(^~=9GtdI!urU6@<gDalGdJ1|R7Pbd#2cUzUv0<n%z^RFk6=X`}Sc9>Y$+LxfT<xz90Q(A*1#H)3m*1#FSxsAQ%9uD2XUT1u-xQ^<d8!?AJ5XgJxC{%`w+kK`7OPGOZ3mYrJZ)hEUi?v?#sXo&)uC`q8~ZLudFDj_A~>{7C>m_{H)w^M?`6e;2BF?wSbd}z+sxkWBT75me_)6zX}nz)HG4R|RrMKSP^g{by&JQhHG|<@UTKR`lpiow9uC!>)cQb}CaU%e!8lY<n<-v;)lUZMVH!N<UN#K!s~so=N3>WzsgfDv<AhRRasSXY;p#VppanIIu{WZPa)DqlxA6C_uPN%{y0bVog)Lr`#@0DEVd!NhOd$$S=)f@s=;h&K(1Wmgs$q=AMjlc-2U*7EQkt=mDlkw(#{lWkv`ym^+q#xj5Z6qNrasBg4U%lIdRTYBcg>T^WKh-aqzrIjE^{^`;>{8J^PUl?9ezm1i|$=EVKU8qGL%8Zr~5jGE4!B%P(vkrT%PlE*%q8(x~|tjuI?mY@h+MZycx)9K>cx^0fNG`w;U<XEgSzKM;(;EkpTBg6kRq4oW2%$+8!qqv_Mt;9k*>*0r34kwlpo@Lul#%;78~Gx=i94+BR{=T|C@E0eY35>&Rp-m!Y~iDJULv5$eV&S*sBHY-R_dCwU!zM21t~(THTNszlYR3+=44K3Tmm>4$sBc>|t;V(I<&7POE$w8k044}#v(Gk6O<8LCI#x8CU|Nxql$<Qdu&GS;~bE^|>ndY$LWS)7k=6^7S!kVC7|Q+R73P=+xjcyRT=lyG&IdkbKZW)+Rxnu7SqWzE;2fT1%P?O%sp7IH$!J24>mdx5a12b5;%PV@SR!xwoCTjwY6jUY#fW?JD!0Q;g|_(rpFs1-^z$KpNBB(vWqz)P5`2^?tpk+?MOgyk}M>(PW5Y5)*H1xuH8wRFV*`X^u`ntSv@E?QVr&*8|oK8X_LFRNxkqp^Bq)+uh576yBmpZ1-b*b#?_-02?#%Mdre(h|!=EO;cXGU!slTYV6uji`*4Il~YzjaFJMc=vJ<FwmOZyW(gtQ1OZ&mQipZT@%FRo&Dn|*_vgTY0WHD6wFh19f%-QmtC(t*doT1f=)SMg&G_2a$u~FNp*c`V40ao3|*=V`UWt9@!R4ku{tolf+xnF98cuc5g)&zfsbTbCOS6ya)%&of(c@%a4ibAGROU{<f{4+QnYb5^ShG5fpe~k{OfN}NaKG)^S0pk@gz8@LcOo*w@mXB8vw;`>m8WjM!_sxG#B+`18~40fuPb#Sa9>t|Dk!kgbb#}W>eMghj&)~BvsK$&di<BK20$ZXk?>?N@?tFXJKVlt#DuvAZ>aCl-&6qsVJrgHfSbU+*=Q=uMILxRqn%>@j$jhgmleWpp#beO9R~xZCw?G^Sb|CaWz~{WPs2Dm)oZZTCaOi9uqZr&ESya;zlp=nkZog?!@5XeY7W6QV5!&{GHL;OD%3jPoWo?Bfgw&-3pH`zL8~UT#)^_1I#$wBcJ+b4#3d777|xn;D;I25#MNVRYQLAhFk^8l>^i`EZ&F|>wq74$s5mlg6)BjM!8QW4xsF%1Zv3fOg;c<hNulpcj^EC=`MZ5(JUHM1NGTD*rN}j>r9-^3;eF?4(Cs*9QdE>m2&q^DW#0)-n67H0h<5+sdNYdh6JeusRXJCU*~hr?-;VKV;w_={hZq2M7b9{A_fw87(iVn*wF++&+p|FMnR>~ZecKqCa;}tJO6fx8j^1pI};mEn0{9uuWQ#<xA|(P^Lz?%1L(E#)&{GAM8Xt`YBF?AU4O%V?-)uz`mYk~+s@8iEdSi5pUZVFf|8v`uw;8*zqxcx-|;dEFhE8D4H*SIkWqjF83j~CjBa43&AzSq|2lbfB?y9-?LkQya>wh!1142OU|H_9nX;_8jq*DA2Fio*CD0qX{aM+yYi~{2{|GP;uZrujUn(u-7OS>M5;>Nynf<@Ft507aQabKb@5B%)wDlX@eJkX42?(l0dR3X)_uuOJa_+n6!1pU4R;9i0q1N0<+wYIX3D1!FVV4CA{`3nE@5_*@t~RYJxL@ej?c?{>HV(dL;;_I&0RoT500=;U1`?0}0}TrlBwzpq$pI8h9uEOHZ~%${9EcitJfexVh;*BFA8??!&41dI9)JQ1JSc7_umSqgRqq;4qUVx%^S{??&OhB9bh*H{(LT5P_S;GP(!EZha_8Q@2VdemDf4dKq+Vae@2o|heL%TW7wfNd-!y+&Uj+C}c|Lcao!xKw0au{A#6kC=5B7eKBL_+3znUwM<?+5@Czy*#1s$A&F4FW>3M;vRdesI>&j6LJ_du<5^9&X59%yga4qrCa)HU`pY!8@?RiED>;>nwQL;omOmGl4UJKo9T*DZ0J?yZy4=|g5$_nwPd*@G%lgK*Lko#<}^j{`g!qQ?RX2~**_)qbh-UKULKyj>u5_4f6Hs{3H1to=FnI2Zrh%g^O^>$@{&%_~{>9j(9rNZU51@MX+{QQs4XZM@u^*BMG=GV)3MzNh!kIW!z<BW^s2Qr<7nA(BXlqP4GbG@(%5`J|(s@H2ddk^Xy6u%VuH4BIyp!uK9!;&R^`p09tplAkO;#>=oc&XleUw_~@v+OK_E$J9j>iDCvNg`CX7T&RldNmCeZ@^VgbWGxC#$uFLZi^L@8kwQ)Vo(Ed-bMEQ4x@E|1c^A7ExkK{<T@Nt7lZoURuF~g^hfu|O@9}*5HCb)Gt<~nG__-wIP1Q1_Y#n)<wV{YSn|6xC@V-KW0&cYYf3dGUeVmWALl}2`$!eXPGURKl+n&3l7(}eo-+#%Iu!HW+$qKmYo1nwLP!3g%dt2{AR%U(>E?wT8lKa(hRS1XG^*M##`nA=ytZn!4zhYL`^yc}HE%yX&#NW&bH+5fO1+P-cRdwA<4$<`2@b8c!!Km9vkd&MK9d5KLOt!bWiE%2S^1E;Aqf%=&<dmwn4PB%^n2)uhx#*?Ke^=cYZohQh<hzWi6jyrI#6ni2Bas^n8ZTxTAhk1gXUGEAwmG=3{jsOM?vzLT%llTke#iR#Yq-xh@w=2y19IhGUtUS8#Oq7G(>FQ4LigMxX>M#RcU2pYTg}@4LgpImW!PGg3V)Tct9VjVc|vwjCA;a{{wJqMpg!e|5%@>$?b^^a$+E+;TL!mTQA|lj5(%M0b5S7W!#2sA7YGR6jl*#fTf11QSr@5El&qwTkQEpeAtEdl%K~{Ghz`fX0tE&J%`O3OBndGh@H9iD?uQE0fI_9T*=#mydGMr#MQVff#0Cth^H8h>A{n5CGBOy%<QB;;t#t9YNT@rRh^`MR4j9Y=0TEN{gm^SC+CwHXwKk!TQW+hNh$8~wjS&)oxIkVdmc{qo-8#p@gJVSo7C@;zg~S+%7wz>o06juzif_bNPlB*vdm`cWh-t72Vd{Ym{%Ryf795>QjGM_~$@EB>qT`8CL7qlphDI$Yg#cts=^!1MEE00zA*QrEqJ<+@Vs*JdRHajypj78cDLs=7i{;_5@Bmp<B9M+oAP;Q|8U)EneJqjF$;8k}$Hl@TG4Z}}LY%-b8d#nNG!7^z07h!)+t!!2t%4<=!uBMR{ndTSKKpV{__fpY5N3H3Z0#*ZMA7HZzNs&S%g#=nS47L*+^<t^{@C@hzOZWK!2F*3ttS{%6sCDOircraX@bt-y_Fm!lBW-{`*r;OrDmp4nsuvCm8SxTv-|K_^KWHNR~^j~SL9B(JxkVFC;3-OL3+>BFyBh~l3RNiNYI`z0v^a;!79iofq;w=jepUby#6Tih_c!pMgH0)>7RYS)V2I^SEyH^yjMb5Iez|+n$`IP1J8YvNX;C$x%j&KFkkAYx{s|&B<v;%o!K&^N0)Box#xaKEDDH&B0}++EyqP|JR1=HBB#$#-Nf-@*MHvjxwpOVsjJ&o-FCiCUv-<V0+-<8{_j5fz4CUqI=id?%a^#b)1@`<NK$6tzK@7+_d?WFJGJ07n?M3moCh4?vQ2o92g4M-+<dh4Cvg+Wq(9PThQVl55fUfT<uYV2i8V$3m~T3D*1WyByT5JK7_!F^hcA0f8^wam(9}J;+cXg;78o!Pw=zrC@#`wP_0`pt6Nm23-TJ|en*9SdR8}qFW(Ecj#bdA$PTO80Q3r0e(yza!x|U<qfUBv(EK1oz-rhp65s1>*EKUdFbSkVjvicJ#ER_f1sLqDkfHqP+mZp*Zjq)ar-|<T7&y-7jy4}#aZ{dDxQ~13%1HQ_yxm9zutuw`80*rc?jT$1CG`tA5s3P5K*t#Sp``lhXwr`?tAtzJ3ZsgY86($GBRc}{^`*agF>)od5?7-`u{cE@BE$a5m3g1eO;{>JA+%*!D8|L=OWRgD6s(K8aa<g~3CLTHaQ^*dxdt0u8FJE=aJPc4KGb>Ioel)Gf%m*epOkg)i5<Q2m$fS%{6<mI<H(}KJ?ZCtN0|5$N;qA@eq`RzP-*aHLkkiv*=fTmtke+)E=JLzuzt3@cOAt@?_QFE&q+eA1)Y<mEe*5ZLTZ2s70}@g7hmr<)JzuYHQ7Qjm^8Zp?1AO>w^??ib`CAIvUFl<Prp>CE>)H}On6}+F|8KwEglSFq)PM7-+s1Y+KeJ=WwoEF!mFW^@nw@TzA9I?zxtY>MX5vOpkjbP-uruvJx2iho(*NrLovw3#np)j!5dMn1hq5Nt2a26GCty$glztuQbsHfmE3;LpP^P~7*|+6gg)3Kt)XKc=ue&{heJLS8c4z+1oNMg8#3i=25>)^K1qY%ARw#iV%XhSR;ENMtMBw>Wm<%9tc((ma5f}gg9wkCtr>sw%J2{`THvtpQzYCvx=xBcyUJVS@2L*))(H<HaTA~i@uyEoc{&w6wp*W=>YU>R9spHoE+BbEm#N&^pGQqf5mTmXbhmA4h=KCJgch?xj<uwATKvCFNh0py${?}9?CeVOc)GIuH+j9Qf*UXyRsZbX`%zr%o=B|$g+R|^|hJXSMl!pQWOd0@{-K#pd?)ih?<9+(e+oAJTpEO9C^D=#w?baVi_q}&4sk7H84*j%Odb>ZfM?r@!r35kV`QM#?J#ud6FB4{)y|HGd_S}0tV&z)u!Gi{2{)5!Gl>sBh<bbm$+)vOGX1`o^hi=Z_|1Pihs(jw8nfpU;P=&_>9@+Ww;!(+AW07x>i-h~`nOr1v#udwRs^vkxhKA%A!UKI{;AUXx9Q4~l%EV3BH)8(PBgxBtrS?-}*7&Gqtp?IiZ&}>58l@UbC9Wn_(^MDYth*mcvldIb_rI{Yai-SgyaSp0$a@W$7j(~|W^!%15+?_t=Brm8uJ?-zXj{GB^qi)vc7p?i+`haG{LL?tGfW7BQO!>R9UL^_LQnX3HB^33#nX<Y8H=R?y`~B_g^gRK-c5ehVn$v1PtYX}GBd`sHm46A-fNuJt1#^~blIlL6l%6A#WDp0M&csnr|X&|L<`}>Nm!y$dQCxUQM7yRal0>fuX~*A+Ojrtkg0Fhi%y`5SHeGkl6T(S02}s`K%uCE^FK+{8lp+Va}M9N_u+HYF8ej-Bq*#ppg;hLw}<*`4_n!Dp}Tz0sWz{+%YEj@>#@K0&dHxkckHP}Fwj%e_6}j#frY3@isN^6-w*v&xz{we9Ik?S0PS)vnY5bC3zNMoFVM53K?BIk+9h|;*?%)(xRoE%-Q9fXV!^fvSrY?NPK<=mA1Q2R(a5-tED0GUVp5WWu@M8KvUzaG7!HT?^)`VG4$Z-#9pJ)$uz4cGTFbRyJ0&0`f415$wb}Hi*F2DmCZd=oM$#o{7lI?bm)vXbIZfHvVV_lRg+Je_V#LE*+hwLr-PFJVO8rlQ%t0F89my|3LP@=U?O^KRr3~HTA=NCNi3+6>%OV&WNfnS&{6Na$r^gB<TtY&Eg0UD5<8!|`8zY}$U?@nm7ea~K26Y$}C;N7NU9_w(@lPg8ai+^(qL7sIR3*d*GRg@A4ymG|;)(3SU@kF2L|oN$)%3pk5zUh7fVhaz=dmS3g$3uPLbOK-l?avmUT@nTgCa5*RZr?84AFS{>YE&lJ~5LR3#pP!ASIxiz)F=82eg1afR-N(hDrh{iIup@)RkG<YO`ysmI}l_Jdvidk<x?gHU7c(C=Gp(wiY)SV9_e!a%jZZ2<bS5+3zWb58XMMA>DWHVX(x<yYP_&HoS?lN_ZhObGdC#6dE)rTqx4vaHPj#;dMkXkT4;UBru4OkwM1SG-WcY0<w6NCXy_oC5aa4kf<BXvLF#yR(i~}>9Zsv#DIwXIH59OABu>Gj%T_WN&Lk3JS<w^YE|zb?Cd?w3X)0bU1cJJ<b|Y1=TYHE4?}t$tO-ZNKFzMI5;e9)9utoVb=b&cdt&s4P^qZZNabl6)ijX_6AuV%(Mg3^Jd*~NeTt2vB8dRn<hme0fa2zhq)2mBsx+aC)}BHzQnN_Pk2JHeWU;6RiW}9jyp_w+iLhW;G9~q>XN8eaM8ryr*zt^rGzkz`gr<_I(ZmRcMx)WJ>_~7Vo<T{1h0~F!P#6`VvNYqk@X&1C)3S`!I*OCxvr>k|*r9+p4-^9pN6M5KtjhyE1qDTmD&xtNu{1g~8jZ%Gk-54Xflv??JbPyG$YUZ-*oJH(OG%W9M8zTDMTMaxHXCN?oghn$<nJI7D>Y+yRj(QHaZ0uie?(a2L3^seQhE(FR{3bWA?eu@i4#~_9;*4Dbv@P`ryWkG86x3OTI(2RvqiMlnn(5^os5hP1j_USEm7Iii}NVe)-6aQBOy3dvaF0nV_DB)nb0^MtMD0oqGOT76pPCoq=Sh_u*ZX9!sGFfty@D9A}Lb|HdU_sL`PN>0-#GZlnHqp4o9<g3_ePqIp}PC*=IvMI2dq5M|3d3tp$G?BrW*}!UlEF=hy+lhsM>a;(~;r!Nh6Hj9^0gwnm2ofoY8NDvgP!fu!JgY%UNm!r5zx1?uxp1i}Pd*<5Q7vJh$EA$EF#RTfjGlue;Tu8tBE5hz}asHz7o-%bn=>;if#oQB5~iooFLNQjWf&{>gzgTslC6OQVo&rktns>lm7bh52N9mk0z<_ZBqLK7Yd5i%Z3B!%dJBR9EOsi5{+b$T{7GVYD{!RID+HqmvG10#sf+Wj`dxyXxboeso#6ek(dBLjlLA{HK+k#UJJLB^(%0Ak_cq97-P%5=>+WvH>KI|NG4@!~OoQS1rzH!>TUmez4;kg<6lDQRQRY7w>~;!+Vg5wSKgl98Saa{#fxold8d%z@aVmIJLtDF;#u)GUtetnGBts-&E?t2i03fjBeRl51J|l%XOr;Az`X%oH4Eej){LHXGhZ?j%RmR@;C)DrH(3h6;#5#%EBeAS#%H1qm@RI*P$%lOQ%h50n^s$PP98<8TuxIx^x!)VLrrCM;T7JRGb93IpST*vvTCRI+jrp%gh95;QU`Ajp)V{X!5A%amzM%yid+JQjH*j(S$auvjrVfS{nlHfyCyCjmx2QgZDj^zH-()O-;P4wADRKoJfeox~8cP|G4gTP{4rSecl}uoh!%u63cp&1CYr)Qph)P?Z{H1Q-f2E<9Y4LWTrG<f2JUPSSB%nNr1)ER{#CLi8qw<8b#Bzl7eEDP<%Gr-zwp91ja|LTd6c$n!)Ll2%lY<`DQvk!BABK2|j<oz81)!=h1HXdI1`98cR;mj@Nib73GYPsV}8Vo`@HI3Qg(j?B271-r_LF?Kqs49iL7TvF3WgTx7)H=&WsqYE|_f)+0eB+y<b$$;d+05YvPCRl{JyouOjapl-nVkbXFcXtf379P?901N?P^S}UweBuKFaS~xnWV!_JUG&9;MpMyb<Z4RzuXXb#_dBL8HxsI+Ru5i^c0bj&5v4WK?IcsR+`dr*H?Om|a}bIhjEq({f~wA)I_xrR3$s^~yqhs}>bQVd*;3EvTfK6f`9D8=Y!$+88r5gj^?=}o2(xLZl-5a3R0IGh0<%B>92yc1<l%TYoF{^ws1LLuiIfY_1jI-sAX70NBpGXfLSTRZ1P}lK2msz-J1d$(vBC`$l%G{?TTNTlI+$TC6^`RfdgB|3t;gWSW=WWR4no#6qmSma;KwWn#u{91K3d3PsM(BX4tTcmUTH0Rk}qj2DYAS3YmS3zr;4`}k(U35KvpdYi!kMIbq4+97m}g>cbWSxGo?l-340fnIdnyu6T3YM>u0Vsb4@E;-B{xSGb~$lo@&6NpK^PiK`XwAb|xE^Jxne|=l!pWXk*e#^_j3Q)8C}&=57tFA(g64nb2s7RukdW{|sP1)R~1_9$s5o71d_%hAx@AGi@e{J@3rEZ0!M{jDX3*1#ke?hJ^FIHnDiTv#U!TF1x5IV7jG@wpy;Deu4a>T6x~D0P%nVTT*7XW|!ntYx?=t)_pzBaq{S3j4Gv72vLEP&^}Hg!ff=oDHckhi6Hf6T`SXu))d^dURp9<Wm*+9Z@cnu=($q!7`5u)?N_b|6?m#0UQNAiTq~v_zybJ_EMzhFM4P!u>4H{!Aoodvv9Ozb_}F#>y%)zFr!0W-?D*2s^2Lmwi2V{8`CnXHR~kiF2g=x%v$Z?+RAuNAO%PM6C}k)?oL#`Ne?r?Ge4n0!u|D`xHuEVq#P*KsCej|6#D_UVH+pWF*6PTbfb%B@;T({o1!HhDnxYrci$V3cM#0JfAJ?-&B-|ycQ6dUxiXbkq>;-k4g6<d122p_nnm2!{eUH|<_L!GRq&g+&d<Vc2h4X~|DEQ)teWNV&N(koa5&af*+JDf0e<)h|SMGrhUVA*?Rnq4C|FCLFv<t(7$YnjS1qeg<HerpvBWy%6(vT<QIs#N8L~{~8(kF%~JyBNiFuT(0WL--i?IYCFYI2g53V!e@?^n&qJmGxfTAU}8oJh#5H@MJil}nHMI;peWV(M*&QXU~ion|0w@`WW;$8FlnDadsTmrG=d!Pv+!Jqq@O^Y4H}_KKQ65y9v3#z)5t&d?1V_Ph)Fzzvd7<i<R&x&6<$H~MG<omws?FXS*nvsUT*H3vz)ULE_mcCC)=es27v*xL>Y69t|4p+NZ?I6fY}Ln_z~HCDxTTTRqc#@F-?cVUHiMVks`G}9EPIc8EbqIAt0WfB*9#^5(P@S40{DY)dKsTeL{7v4bOsSaltbY9t?^D9%bWH``|=@|(ibYQ7a(A7ifmlxB~38+}SMBK$ND2i})=}WZrKTl^kJTl<<MVO4lnx)bhrl^C3^n0SHd0tIHxI7Aq&pB-e+MFQ7uu`kAjbbN9!b8et+5sDvDj!6*hPq=keEN(=a^1^cadO?FcUr*Z{_)h`*!^C56`-Nj9|L5om)Fasf3*M(?k_cV4q86Pf@%uLGd;uyBOpaaqpM9@4LL!A&<M(f5*40CrIhRNfXMC!3Ovh#$pD$_C;caw1dS_VKkmiclKlMUv4rWLfn;>CRAjO}I#ICK3jtuwG4phn+!;`Mtp`x}ExQJU#^Z$VV(FzurRfY0bRXR*YzGeVHd7RX$uf5*A;WOM0|zM$h%k0DNIvT-3i>=;&h1Jr;*Hb@Ts}#k00Jx~kyN|(@$U~wT#aPlnYG`K`PgHz_gKc8m#ZKOL{>*oe=NglV&M{vld6Ch_1Ev^fLM<wzme}W(=T&&!THd?3lV4xyg=9fAH;zlqDA$EsFru%XOPCOCPbUCZjf7nUUjzdwD~XKo+$xGuGkW_3E8J{eJ443p8qD3V}K8%vc(i<OiyOwWW{q?%?ai?$)9u;F&t4qtU4S@==u~dlvuC+d0R`y)hmk`3DDDj;=Yk{j1&VuWPlWJjSJoJOBwi~O{)Aic8j{y+J<cRd1iKSrmeBkGiX}z8`iq@Kx(i%p+POW5Q689tYjwod<|VRrUzL3$EPo6nnVVG7{*KW%lMhRlv71m={f-Je8WqoLldh?4Qr;8<kYeeXjO_LcXi=(bc%1A5m4Vi9L+fE3<+ekwjDar*gaJobfX=#w*SUHnzwTKH%nSA1pr9Xp=7$3omABUBb6Bo6E3YdO=W8@1J~_T6e^n)hs7rD_5<G+!1t{YA@<dSI$AO|m*kgu3df}wva3~gu!h%Z*3_@}?YNx=Hdy-AiNGDMU7|^#d{}i<1}&+>RJ^|Q^84pUH!BE-*F8KZN`DHq{L!fxE-}^5tP2Z3fEE?42yLUh^w2BNsT3WtoH<1wMykF$ffyk*_0^$NGlW;;jESzUl3TgPGs<GMKze6OC9&z?UEJPF&YU29r)Sjf4bO)2`YM%p8r#me1obVBpy`PTY23@0WUJMEYwc8Ww3d98%9?Lkc?DZ7teu<?=oA*ic8)L=G=R0KCgMDrW<?t*kJ=a^NVD_G@lqI?Oq(x$DzTVI*qQ&Gonat`QM#Cv6{z=ErXE?soW@Uq;Uz+5M#kBXK4MzZI8RX7iUACkIR3c<;>uGQmS?Hy;J{0-ngR3#1%B37eNS!JYhulCUV+nxea9_4G$Gp9*w%ZbLmF?s>e&CU76hfbLNQdv$$KBKzd{wz0<9gSEw8y|u_T5D_k81WZ-s!agckqrn_@p8hQNYpryzyQorI5*>=H;_Vh{9;0-3y?75PfFFU)9pzzrT#B)KbvC{rdPpv!)S4E7UBy3^<kIXdprIzZ2|1jKhue`s@xr1logDU1nYzC%`BLGlpH12j`74yFcBh-f{;Qmu1Rttl?ClO+y)UIxiQ#GrYW_*_`lgw2Fs-%qTdxcDQ*?>7)sBQB)w(YdB_7E38%$ln-%opqe)3CmhV&Fw#VVt=WxdbYc)Z9Ej^grH>aE+}(lP4@<TvD2p$OJsCd@`JyodsCYJF`Ddfa$#t#Ld^{|!=`_rrNhz5iT4)kmvrMC&MMUjRUKh#{>Q_qd_V6f%scEMu=sxEI7j}I(=j0LnNbn8&Q^9op5Ho)3f9k4GL<v1;oJ;OH@VjwlvZB83ywL!uFyp<B>Y9Ar)8LV*3l1l1lhi|A;ga5d9P~B%F8zwAfY;d(B4ltH$GvLk%-(!pa|-NqWhMge<lLzUmZd3^_yw2x=uI-#t2(;2&VDI<ww8PpRZw@+0uC~GylBa?{$U5Ky-;SNknS+h{z~<1@<zLkmcTBQ^R)z3?}+4zIdUky_p%PGU`JQ$0*^jkXJVt1w|6BydgdJkC{~0DZhkO&~N7?HA>^nUNR^K#=$A?OR{=`WT*RS5ot2%og4AD)SY%hgNqdV3_%f{Itz?z?IdY5ym>)LRn-r_{RfHeV{o(-twW%LWIu!$gjCakCSefj_I=Em!W%_oa627A5&Q;l5p-=XTX-7u=H_Ad;C}~5D{U-_<*NuAaD{9?j~f^EpeU{vvmV2T`;WR^YXXeiDURTJ$s<Xr(i%2z%par49s8r2;5zkG)P}xdY7fzBPDNXA%oIB<|1%)*EWVztN0ft4Wbz*7@s;p;(ASE@o(dV9JUErRC%yf_FIuj@Rwuu6(+jvglB2%wuLEdrF;yZ=VwH=Pk+*3OAV;HlHywXk_9!C(Cdvc@$(hS?%E|<J-!MG_O+u;Pb_Zgs20&KQ(?Q;5nO7`sh8xXx`2z<LKXHUF=Xnz-GSyviZK5<##QYnv-?UY|HG-hf$wu%<t~v@$Nt5wAO#-<haTF)y`tK|Nf@sxmVQs*bz=f|zt|_KI7BER#CFM8bz+m%2IAh_=>jvWYJ;CQ9=u|*OFdKg@F5$V=kmx2sf)+(QA2E-<FHs^HX@WaHD(Au!D;Ghx7v|tV`ryc+DVmwn45&UMY`88=xKtx`PO)ln5vVXdx89}_IW3d4K16F~-eMIRmWpWpZN5PDrOXF2=kg`zd;_Of4%7@&M~HRx`j-5lOPC)eE<R$~+>6<@wCCqNW7!mcDoPsT<)eoLs<;98v#`pUGYxs=DP!4N6W4Z~zb{p20k_xOu2&xQx(-j7Q-AO`=1QaUiR!2S^1R|6v6Dta?e$z2@;U$0f3ijH=<KsIf-9oWX1SThA04m^@-xTRme2GA^gry^ibjg?t2;<wx})H(m~8$Zl^Wxm<nsvGB=m14bxE9P6@Hkr(2X&bE?Gh=AZi0lNE&pakooapO~MNCy$uY+1+>X$`Z15@TROy*AT{A`qc2QA;H4U7<Zm9$w%{}kMlx`96{wTVi49Rg0059$fQmt*ya7vJmci9G5BgAF$>>Mg#@>-PEAE)L(PRWv=RXgd#B4-iU9^A!piektve<dW@jOIv$alL3Sbraw5H`(C@@=^T6$#CjL#gI#Npgniaxxv~=e|SNQ$z6T0Er;sj4r5&jfCvaOa#h&1b6VKtR+}Lc0jyrMbIs|Y*Js&e`I1U+8SEx%w5{By+bGiy-mY8diCWgcn8qFlD(ImD5Qj%n*4&|3L1_z-H0up25k^SsD1}#cN+3yY3zT_zNqn5Pj|c}+vGLfCc2_Lg$&ve4U&zP?czMYm1BO2<&k^ycP?-t&7|AR-h04FKU+4VQUyL**C%}Na5^N!b&ya97P<eeAvtPVMW#ErzcffhpAFx$4PNL$1s&uiigsIVW6+|ctDx*d#gmd^35@_ZIqcT{DOyOyGPVrL53~{pFnFH_R@4)v8n<vgkzV9}H5*Eb!Oz{AJz@A*jt59;iL6SVt(Y!=Qko%D|5I5$-2C}O(z<Itr%sIg#gtT|Q~w3X0Av`t@#!xkh}1N857RVUVanBU{qzli3un=7WtmhbSTM`FFZ7(j|Cp|m3pECAx58=Y1In&YZ4B(v-gpiV+LS6>gF$CKN-)dDV>E6UQmFvh8_es}U;%}pTQ+KDJKA?(fgP$NcNfLD!o@Zy$qv%WJbj(n^rFfekWRi#2!I~ESS!;v;US`?MVfS&CcwtkDeaj!!&oDq4B{-+bf&&{XP)%Ql~ht>Ey(rhm`v@8lJ0UbL)Jd6M7_KF@zvu=G>y;va1E7-4YF?y0Z>R{mrPgk_m@*m<Ts8`7DS1F)tLt`${$<iAiSk;ajPugc&_786YR9{pkr8X9;#M`8KIeGZUQojXcBJ_=Clk+0*dRU-D_W=$tmcQICO)1GdUtpYL{1lve}99u%{sP?_6@L{jeJ?UmNz<Gw48PG#&b|-p9{k1P|azb6{XQ4a61>VJ8)u&i@}@sq0BlH0L=6bA__dH`d77Yu(-Ozi=iD5}{OEntf&+C3R+S07f_N4ZMf-h591`aEiy>h&n3>Mp-vN%k1)u*P8x?5HVW6f=$;pCa-BjUiH_8*5R$ckcQ~T5Q<q^E;DpNgUc1Ofz7;V{8+;KRnom2hxs;PbfpA{18kqIs)3<K^)J_b80TTVupF<%cLn9$HBNtV!eEvu*rU7*Eq`bCw<-1B@$bw;4KUkErx4x+gF8aI%oK|my>7QxWp-xi9_XBHVtZx1&hbAldJuI#C82x0rWT0aRIy83dq7u$q9NaM7#fK}P8T%*p32dYpHyjPMTA60WV1DMiG9GB;ujoMIBBPIda?jTYzJ~zAw#wk%V)644|<;RG<k~dY7(B$@~W$(7zlV{5vRtPmP{G6U%w&jjj@3um!>0&kr3e^nq~Sxoe2&L5ykngday*9A^kike||ZVR!n7HO0p>fpQ`{Fn8K;)q63eV!(n0m>qC*5zt0#=aGT=E;W*O*ZM++Uof%BC%^qk;z5|{b=qR<sVs{d)Lygw0sl5=hy5<$M@qSL_7NC~5NK+&TBJr?roHn@9Sd$uyF9YDI#2rZhw;!p<C(@R_ED$)aqA_XByL7a{?@j^y9gC7X(|<#1*3UDszL3PaWI?X^!2>DjfER}PV@x(LiTwx;Td8^mC?<{JtL*B*r(qqccRH|^^j;twS1u|m%e=&${Vt86iO~pd{h%a~2qd$VFD?Fv7o~N)tI{<|)MjGm2)|Tl2;tjq9sZ@F!%xmM{*I<ZCgrq27!yud_6zlK4ft(YVldqZhv6w``<1jNc$0nYVb>p04ymMDrJ#+3uJ~K1zF=U~EVo^;i2^6qhmustCVTDu6slSvP%p8+PdAcvxKC%0oCWJg!f2_v*4ZDMH2UZ{!F~NUJ^YM|5GQQ8pjj=gE0%wE;I{L^&Rrj73+uup6E|!&*DiA^RHaIdgg&1#EMU9~e%=_hO6XKbE_FSSR+S?w5dgAcA=4;P)N`ISZ(edwh!lJKNX1*dd)8JtQrk$JdQRsnPU%{LnBL<?f*2`x@#`;!*&ohDWcUiEgrb{l!p-*iLfJ~aMN{v}E&$AQjdIP<Hqlk%;mndEIVy%nIE{#@dxdzFH6K(a^H0WsL>8TSuy6|0I#qO7;*Jh$#bXLVb76wWkx6!7R!h|T(q-92WtFN8KJ<#P-1e<ut9|?9;F?S%gLUd#7(%}9uM}*_pRc?&D)Wd|3*YmbW6Nn8I|HXC1JBTZe_;W>3L-X|UQqTRv+qa<F+l!3sWm#-%?hj_a2jJ$v@4L=U^l{;?Xn07P<x0Js_D{Lj9a1Yw*YvJ(4^6Mt0`uSvUn1rco0(dQTj1E2Y&L;TtTToNCJ?)9xcLMl>87df{G8VHgKHXS%Vx9hjVo(b^=giGNDL!u_%2%qKwZVs+xF)La@W`1TgLdKr@3M(*bB%tryr+QLE>zL^+_`zw9`FyWj6xO86A%uqixxMJHLh9LPFPO#~Q}kjF3J(AB^lDxJP-;71qfQKWXFQgd+Y_*{tVKj~aG3{#e8;a0;}h>Y*oz75I3c-w;K{Yv$J0E9UKgtXQUT;`Jm7g8x5>-Au}q|Fx=Qv3*$$jF4NSu*2VXxL<@-al6a*b9PxP;`sVo&bT{+MHv_&}U6mTDdF1I4bb>2^ze90Z=e;=K-n%O8@O_8-I65$>BwoRLgHDabaT%52G2gavLmKk>>LyzEm4PvQ!NiljhCRRnfv!{t=L%=BSz4&~2NFMGhRQSpGnRda$KOR)E8nTU2ekVE7j^mY|x!xCiw_y90qN5SJPMWXJN@!skP{#9mKtk$p<~>k-i1kKvEtYh!pD=%IwLY7V$p_RKFE%ek5sgSc*ogLoFyTxnbdG-Sb&u(FE7(gfMjVQ-5_uLP-B<D)?Ky(+5+dG>10^9{|`vaP3<LBLEwc7hG9zTSgXW@^K&&biSkxb8#%+Ga$Obat8M(6Y;pbPA>EZs%_1u1KnexTBy#jz)u(J#G0@+s-+LDvy1uKGkrMir`59CJo)p?(5Ioa(c<|qM;!<QjIU#oE1z+5Q(^eh+Y*48EGS{rGe1mP`r^*jHN(6r8%5@!z6Wx*)QxvCXInY?O-4ZY|d_YjQ9i-hF>{h3feDIwSXhM$iEDHgrM@u+FrslCx3_dzl;zF7$Cy)tNX?xOf9S-ii0++;U*Wds>Dw<efFl7aT{42ffR7EQ@kA@-Jg?Vu1Gm%J__`EhibkkIp(F~BX-a&9W#R3+om#1Lr-U$xy`0jm!_MfDAycdo)q=PQRk_Q!+7fHB`+U~$|y6o@japi*z>4NDd9^E+(<Tz!2NHy{0Zd@qCX1e_vhlREny9jY6<S^$F0Q*!z415BnX4gIt1ZA!nubdVVZnTYv+k8RRWvDmSt8$FOs-=fGaIfy#-hH5uc*|e9&NrU#Uaaq?acI#yme@uFM#;D@`?Qml*}pMO4UU8NBk|_-6xX3M8WPDH}FU-xH;<BwvSqDE6J`_N6<qt3=I?)DWo~1Ra@~fCU-wR!i)HLc_5_f%dJS0_^o}fLtyZFfKLB%EX*QKEh#@dVE1Cj)@W2cBu-kuhe|rssJtMB>dP6eBf$=Wwv6_thoeXN46?oFA$->5GuD;NzPhvJ!%pLf#l-=U|FTOD>*|kIo*Yt>9+G-*~(n)M*n@qa2@=e6BdC#d%|$ct1HChHlf03ENzWN%<GU~%1=>c>k0&27xWE~$*lNZy!V&8mJwg_BlI&{r1f`}Xq#P{oGEEvu~80BQ~5&sA#bM~8Y+YaK#y0bH_a%?M6pav)tuazp6wOT_Q8+WiaS#`HL7OwR$r5+nl@|!5(#isZftvb9Z<gnaOrIM2)VPUIBHmxtGk#mzhnFp%}dJ&8bS8lVm+9;$+`s^eHWoha+dCZUuQ60{g7z~aB_h8Y?bs##-_djM)9iw!FMMI8sB6v72J8262k{vDmUIe)@EUqJq7INeuJf%TxdE*8$8iK)M=d6E9hkO6fJ2+pM#iMbDhSfBFRGjqs3~x;7dQGbL6w<!zPG7=CUAJY~1HZsy`L;5Do(%BY#+(>2DR8ma^X-@EDgk@%|Jkgo!z+Yiv|mg1NVY7u78?__X~;av?8tO;Sh5>Vi~1lab1r)Dd^kFUEVZF7ZIEGjk7R^kNM(J6(0Q>@dG|m%x$o`@=yGKCKAdKCJFw)b+#l^@uwXw5!&vr2q}|X#nJ0gO9PkX)$;4m7FKoE{$BpIj31l#1}Kq?FFclVM~tD;wP6D|I?_7OVg(vfuBiah9Fq%#ab>f%iF-3weAuO@g~+NcMd)Cqle1rT=!92^3+gbUrPY{DiA_4K#rm$;r)0-oT+_1ppb&Tqp&gDKGa*m>+1k6SU=(+Nj3R;+x{pJ2?h7Uty`k@2elCS1}<?3UKtS6?TmRx69Uo)C`k5*^PnUq5|)g<kSddrlj6vap(Hc4?$;xmv5~WX_XOXNaJ`tn4!YO9sadxX!+q+oQa<-Etk0sOqBR*U7{IZwcqBsQI9FiWd#j9lBEKBUpW1yoT7ISMSBjotVL5V=L&6Yu86%bY_{f&sF0<OP1cRXpd5RR^bT5m&(_+7dsYY2kik8|$dnF<R<4&JkA$`nnfWE=-UZwOWv&sq8tYFMsxVuoYLfQj#xO_vBDHDo~ikKn)0gFJdwPAAN(K$3kAwGjx@!46_g4o~_D)Y8*I=q2f_&o5Fz<m#!7C-lEG}0UAI2Tjexscpb7uSTgie~zm0sXIPSGlk9<NG>ZUuO<ODqNz5UW-?Nk~0s7O++{&<e+ht$l-crY|0IS#Tyuv1;YS)4Y-QFU1C#0Zk`jV@t_joGniIg-Vo`6h(YvXM?VI4ttR3t0Fqd=0L9Rh>V3M?Ily-|d{n@p!OO1pJq(gZb{8Y9A)J0`P|Ypb{t1L038sAq^AyiS-*cij*x)G-Y_Q3dghGWmIu55to|7{tbn&2ij|LBDCB+oFiUC~8hH>zz>VE-ucgc`cr-M;$sGi#0H9^#4Tg$fIu|U4-ze^s8;Ytk<K|q@Ra~$Up5E#s$Gp}%MUPC}j_na2AHHNAs?SgNkD!_%D3m!f32f<%1?&RA!T1lO{e2MhRiZ^>dXW`IDHoh6w*~I+mMze3#F%U}Mu9~b-`!ZRX;Db~HXWVhfz3_QHHgg4eF*phE#a?w9K(t6?4^YkfuJ1Db+K7C0$D6#GCrjxNQg5mF0OUH=&i+Rtd1y~TBx+JlBiufZmrM7@Al6*TBfczPQN~HhJtSyNy5rErbkgw|L_Ye@A6XGtFSh%#*>r5?3m^+#gm9Z5MMU@F_MrKiG${fF=L)$**4g|^@UABc+BguRVO>PIHS)#`eP>pQ3AFu_gHA?tR&L~`%==>n(jOlzpzFG-0mqkg$*}Poh2$WSJpdz)ZZj=X^NdXlfXT*NjnkY3)R~mo9?bH3gJ8ymWWV$NY#6t3%IISw$vL8?A*vc7kzmaAkgK@(Yw4M{DgNqEQ(f06QY2bya&wSmzWpn{d9PRO5z{s@Jt<@=S3$qTXV_bQEjPVhD`>9zXf-qe$Dv2-QO}?S(q~rz*!ap>uwKH^DylQK2NMdTPlu?EO%anPfH*-gWaR%lRwt3z6;J>rd?IZ~k2@)Jn>jKFL*VkxUTo<6<RqGZe#moX4UmMm{hIxUR>NXcFArap>yTxaVJR>vsd_cLKC{+Tllr8A>yLrhb`NKm;ked5z9AQBZNy<5+!6R9&~_1sN9;}p&eQh9^=ZwDVQ{!8F776{Vh#x_9PSFW>KP6{+8MlWCuIK(@L@QfS}n4kg2s&dPx8|RH&CmJl5TW2=&pL-5YY`wd&(*aHB`S=4rA0Hkuo8E32A%Ik39I%6jwW&GqB_mypr;@s#j>|%3bChm9E~M50IgPp~iW9*p3F!F5!)%J9gh+IGP8ck<6GvRszHCdNfKA&YFUTMTz2n1T|%QVNh~EMc?rIxPqNNWFC0Yk(q!c*|96S+os_2*b-Nz0fP}b!%gXS#4{B(T8Dz#x>=$EmDa(gH1@`y7{D=QmYW||r|V<8?uNGqqP?w0L}<}d3G@y8a40A=_E?t=mQ4d3joK({Y8_x%YC_k2<*I2jvGiEdEBOX(A5XDz3fcE+2z5a21Qspzm@JY1=j<72A#?NP;J+&gGzXB_K$bTEZ8EaieRwg=CJJs-qPc<_VMTK$EgNrWIN_0|^8iK}Cf8Y6)h3w)4r_Rose#%Er|F*nBB4>3IZaQ-Uhhz0{*)T>EbM#P3zM>Y($>G_kX%}7ubC}bz@oHsw2;sNw!)|tfH`un)yNZ=dym964cpZ8&-hbk11D!<lpK1p-q~n3gq(R>4w76+AXg<Fx1vYT@IEtRFQTnKkm3XBZmw>v;F4B8;Y_2>0ps1i;8H{sZc#222n@T6?wP}HG)`Q1*&PICn|p^duF-IsWAlR*Pn-m~=SPXswINO(cC^D@=j5g(Ofg~;TF%M@@s}-iw9%p2Tpj~`fd|y^?iU<rTG`=%D-5Vfbyr_CcN1dp^iCDBqD!9ls{fRiffV3=qOBbX1^?r8P^DC#+SdCycRNKWYO?{&kS%BFk9T0MSsU{hV~9ajbWZ44dxPa8oZ-;!z>W+>@SSfdQKr{V@EI4?0cEj?m=9q3PI6fj*dDJfgKW)-CM|L`h;hBh7$Pgm_O+biGnf8XIN1=*Yke#w%rb6kIUFX`z2gb~M)Z!R5?vZzw7pO<9SZgc=0d}yUB4M3@(C8;Zz*PeFC;5HIy*QfS?&V*pn-Wa5C)05^UnHtT)>sK`hF37a}jq9<pWJ&GiAFnx-B95?{1_DQ4^95Ai}>q%D*#$^A||#j1MpPh)gm==UjG-QKZxG^Q0-La}d~ZbqX!#Rj2q5J_w!b?09!pZJS(zA4MepUm+baXtYtQSC&ItPM8Wz-8E=TS@mkH)pd>xtkVM)`Fc9YC~D}Vawgde$ztRHHEY!@n;@4Bg#RX51Ph#mbuV@58JGd6NjP{aQMId`j4)OelQamZ+{m-SZ?vZpwZ$RKW~BsO5Wo^}dO{8bT<LLj?K8{ksC38mTx@8LMM4t4uG5R=@vB(RoI52G44BwFuCZfCqm$wy+Vi(kRtL@2CqCuWhHs24#IH&uv<iT}-uvMSSmU<%U*dR^PQBiNVR<eCcu>HP9c3_lIbyP!^F+}@QIQ@JreBR%c@Fx6U^|6^SC3@#v~9V8rr?kE&%eC=8pYCNwIT>y-RH)Ud)U8JXO*EZDL*gmQT!D5{5#Y}_tz?crvx6lWSmGbMU+UIM7zA4l!#wg`E!P3E9~!n<Fn3gi;wMGiT|M)AOwHhJ4|*cl)crYazOsdI3K5aAK}t+AnQJP>BM~cni+&4UL8GtOi*FPAA?+2Vexm4C0!}3BL@_-?b+A1UrbuFZd3FIE6Ez|E3OY#B_W?l-L^m{Thp{`pWZlbO}>{`*bx~;Szf(VJvEfI>LP$fq8>Pd%A7iow-I8U`Niq(Ckwc>G;v8+9<c~l<h4>Niu7Pz=9GEPvFDlc4xuuJLeuQj++gL)9noN0DgZ)gsvZU_N~i1((3p?9>zm+p;kjd)MfZQ4A?Zltr&z%HEk<4F@BlhGy!b+6;svKbL3zX`QIxDxrT~(cDc2;u==vMKt!;4r=`s3{^rJX{u+@;e&7IT9`bN+BtE(hAm|A8FBZ|v+&=llm54wDiaJxsxrnrZRJ7y1|9h})C_}7PVD!Utprp(D;pIrzVj|aK(Pk09ZiGahBP?NLl86aPCK~>+Sbvn>@xkV3{=5!V@V`KfO#)qP7CI(pc6F*lq^I9kgBfv{%0Ldoox?0mLwsRwJtGkFHLVT8{2tJF1){|nY>_lJNpDd~FGPKOFaVOZ#Kj|Ic?SZ)hdTn6pl^DO6$W%gu{mZZs);M&KDMvRs=^<GIAJ$-;nY%lZGsh-|1!y<%Oh07ZfLQV5xF)xGFe%0f{DEPKLg$D2lw2va3}pfyN7sM-O&kLJH97;N0#HGk1v`2Hz=(a;a9U8MdMT#{kqCmFr8%)laArD=v|EFeA4zl*%x6c}uQ!uRde#5+lAf|1>g%3W$lh<4o>X6;SV0dm#VvJ!Y0LrCsoe<<-$!#S1SaRdR&7AUa7~GbT?O)TBgl;bs@?K}+8Mjn?+6+DqH~t4T+-{_xmVED#^Xj=&j8|matj-Uh&fP2whTE?f4*az8tzwx<_MVxK7*FQYj+28!^W_Hr9`IyQxan4E*55(et$Lj;%IH=YiMSoih&T_@QEGPv5rIUTkR-ELn!O+q8#vi0V2^q5FeBOnJq&XJj=8P1om2EdR)Z*61-|A$Cv5sp1;Jvs0*{$FsVCfiu={f?u49Asd`hG0JSm>EUmI}lfK^cYs4ljYn(ts7ZB)C;fTo&Vz#u1r*06RBkz1~cs1C+Fq5Iz_GAV~4M#3r>~5gV^9eW~pq(D$llr4w;pd~te;Ha@LPz=AfP4B`;UIgK31E_KJ?rQHBm*1u;U%`?f5VEpa?mbq(3Q3M@C-;XaNdn~n5Dz#Q${fmzqw9q(V8X)GL=$c6!Eeeqj5Y#mb*7>3kX*NdYF8|*3yLp>A50ScTlvg;4|lo$b$<KKX;C^|4DNfdjFp4ucct`Z-G(6&~5|&*A9lh^KX=>Yrwl*Lq>kbgl&2iYh<SM!P8fy!YHdW$8Kd8ati9uGY>kDZ+nRv@~)c6r(Pd{B_*Za;xu`-y}9N_?*cy!l2S&oe-SUw(L>M&O|3_BA^7tgI#K1b`^^^4c@B-CDtH2Wr;q?xUt)&T@k@Rl!2P{fwwKLW!as9W0{HbolCg2_ABorjK{W?@M2x~V%MTgD&AS1@jwHt_d;BMSe&zP5I9G0iJ<&ayW6%oFT;49?tV3P@>N{S(2mm=~<uH`Q(ntC*YV|{iDV4q+GJF!v(ZLN3LLDqCi`kPKEF?tM)LMR<4-_A(v7J}3QO!}Lsni%d(Q7NP?bhT~V_eQ>6Z|2sA{Xi^iCd6_0VHeThahRRwTYa8KXy>G^lk;y?TxMVzZXIW&@T3oG?ccKwP;Kg*8WJdF-L}}KGiPVO^|H`zaPfyT+G+gkW{d-xb|p~Wb+=-)<%TM^Fc(Qjh}=0lwY|t-hjH&yByV{=MlLMn2aVT;#HOhq#YvJU{(P_Z1ahctKj+S2;UDV2GHBaz$iDje%9N;R8`meA-iaE2)=t{(@~*gu@1~X7V-^-QL@dm;0K-fO0f#exeOhZ^uE%Wycponse?b5-?m#k^rC6Re}ZJO9f^+8@+U>Y*7mMpV5>WW1S$vMP;&!d-4Nl(c$N7)7wy8~4I@20I>Sa&EgqGEIT^@MOc;rqWkx#Es&>A!#QPxM7y*m!?TaGUZuP6nWgq*Z_7OLb48BPiW~6B3=Zx4RfTD<chz_ch=R#prQsE7}ZQ5WnpRcb|fJ*5BvUkoFcpT}q080PUAh3pLh7xPhcUKtdD+|E(4qFLjUxwQR02dPv3iSm15c=|-b1&?6B+|vCd3|2&BE2!9EIqFCCwl_=Fv6cjuJupM1F<oQi7RY~%Ar;yWoIpl3w>B?kw(oLh7eKziFIgrL}OhMwQ$irMAPreEA!_nT|rY|Bk`&jpz}UsBL5~@fw>L9dw)`<<+_0!L1Yp8t-gOEM6~ap=r9djQf-qJKMZ0Y9~VvP6KvN4Re|9IBsw#BSJwh%EmQrNVEOVG!yaSn<HG4x>`@btc?PpEV-nX7LsSnz`o~6vI?<#0?b!<Cg!pzkb3+Y(x!?J-!%snuiNbo+91wFZ;M>awI_TtdoG$gOPDT8ok-0>6;wgMG#%t9^W1hvrel7b*OJ2kwEJ-joW6#&}2?DNE!4=fLxnHlsZ*!9hI}25T)!`7WhXR&I!#^El`47Jqy)eC|BEU3XDcVX0O`|&&Z4QW1c5PWPgQ49WW9MOnbsBqx&macH37I0Qfq#QQ8qio=&l;qLB50%Jg0k?n(y7r?#cXDWNhg+_wSiA%81PfY0JICe4XdEMaDV8D5m>B##p*XM3(ajy3I&R;P4#7iQ73NIU9RRgY50|)A0&_y`Naf;{MsXTGvn3yR!F??<o*qR4Rnvg{aVz=)7^(S=-Z%TA7NmIj&|b=Q<8Z9dgZL=oCXq;VmPycmy=R%Pg^MX<-cgoS*p#J^b{pIPpm_veX+5tx)bB&L&7~+R8Q^<XNSoYdT^snv;|&wn6Tv-on($wh4v7KR8D<XnbW?*Oeqr*$>YtgjLTaS%W3rp=sL%7xRkm@WMFBim;D{lKutDF+&GIt-5}yt(2t-rc<2hKz8ss(XrsEZTb3(<7Wg&U$dCB$l)W|k)jJ*jPzT+<CH-nYZ}I`0;Ohg7K4Kd+o=V22!DSS}_wMM@U`Qo9NA4U66bo|k9|+~&o)=8+t+Fuh2TExq#I<=D*Vpkzr<2my=(DTh8I6tzQH(hYK#aXn?lRMx%IH}WIEE);jdzT<wC*x~d6t;nC0H9!-39SWg0#ss#QxJ=U1m9=X|^ZG{`srS(6VJ~08H3EefNwuT?2_)hLd2o@5n0%_b*v-lt1qExja;O4wm@!)|jv|D5jhVs+9Wz_Utz6F`g5^2*!MXK~W2-7rYS@wWTQ@VFWLS>X-u^y~zJ<0P*T-g-1c1Rst0Yc%)C#J+8L2|I1Mke88xY!1jHp6!@&V8=)*jrk$(CA^4qy5J~`0kkad6%04jrGzxHL;v{JGcn_OsXpA!v+rCmd9tipQz~=B@PGkM3h&U@Eq+>PWJ&hC0N<KHwx<beG<Xc<m^i0T<I^5?3k4MT>pX)k#y7t7@rIRl|fUh2f^L1buu9jf#(^7~iWE1+YvUO)kvC#bM<z91y1w$O-_wG&qf6Uh-g9y{n^$wUX@HbmG6ZfqHp;pbgkTyp7loRjMp!Q#`%0}s{LXRV^p*+N+*Gdk!rM?c{&Xc|oT3YSy0B%f>LZD+i#;z%LC_nH2p=+7<7TsmbOpxS$!5;LE!rh-VBEB#fA|4)aep}6=e5vp3PSdL|l7V$1@{;nYc+3DJ85tmvsmbK0JYm8S&;AMlI@=%ef*S`>48Fp&N(oHDGv`kooEybhr!i}u6N8k?L64#){+-yF2Gu>YMr$|^P=N)wCEEBc^PsQ|*)t|0S*$@RQM3GUQRpj2!O8O>Ns>f;lk^+X2|f!q*l=HbUm#og8YGM3>I(a$$El$Y#D@(Ra*slpz>V!X^vN-1W?F4*WV`Maq@eGtwQgB@2PJ+GBk>&_5?IYImkQ7^V<d{)z7eIHGLsNzFHLMR?;Wgfc<jkt#vPl|S7mgHhBsK|Zr))1>HiqXC+*@p7XKb!6SZ9ovSq+RETc-;ND=_-P6RR^NCyokw8N-kdCWP+?cY01KWz)=j<8y#oLfYmbB@v458$KOUq1V`J7B`j#6s7c78cz~3_>ncYe{!oI|>SW5{R6;Zzjq7<Y5>JSKEs^sd3aImwF|L>zbdKHK!9`gcdA!-4O*sI8!o!YjmQq>Zok((cj;2k(re@f++OR6i)8!yis9y<bstQcF$56E4ORMH3Yrb(=dj$=`Y|Vv+`7B)T?M}$zTP;um;E>DF<m5W(y=uXa}XZH;bCNZ#F)|w>W9@{*x!X90`FUxLro!x=~PXex1jsH-HB~#Z{)}w@8KT72#TCYz)>m^Hc5&n^RsJhqH$ZK=EZw;5dhP#97Hz*s`#Npj04;aK@OmX8Jz&i<z=zGIedtnh#m;){2y3G(+zMAb4y!1f(%n%TFNWa$d3^Y|*ph&f6mx*_F%@%0kYjL6?)@k(dq>GIyvRh#@P4wpR3LrM@xVgJldBeoBg`mly3Vt}uK;#t=sbxg;i|0X2ca2xP+@S&5Sd4mML^D9+~)o&u5jyu*W~cVM>mz&#1(CB`3$2qhddAl@sxSR@MKjqE%{4tKY8FAT>-94o`|BrU>F)rtzB5h*Gd3A>K?BP`f(kT_*Blk<usT!u0P^GRGNjdUy0DN3Hsx<o0y9b|W=+68o|)iy33%JTXmWJsxa5e{R5@*qi+fAK?W#n}#I#y=3tC^qgl^}%!iRRFd5s-59ZKVzBQb#&(+Ji5ZlK#X{hGq~r0K>KwXv~O$3$qNFAqCgp+I`1REkZs2FfgS-(lGdyH`x6HTbw%3lQz!vO16Of&Cs?{niYU)S=LDj2DmI^LJQy&p2K9wz5tSF2rVxYlmjG)9<dJI_Iv5AkVN&dJrX>z`LN!_dl7#$=**Fn(T|ngl0pnKX%oUaaC3IHl!3U8({nV3tu<D-lxe+)Eg|;O(t4*Ao&!#e(hkL<2iOv4v(E-_jyijZDQXc_Mra@vwwUS(QJh$?vc0wYK8ke$5*j)op16bVoDsuRBRNgAA_2Rb|1hg?F-$MI)KCqy+#W}Ryn!)jKz@?QC4CUDmNt}<_3Ln%>Myj$lO>X~F?^eBc`$w13?Q4QAe%!qdw-z*j%9@y#yBpX^8~CuH@S}a^>IG35$!vLOfeL}8gr=b-V-gWsLPJX}ce4iGi1qS?pOS@G@hsK*4MC<Agij}Ys=P84XUN(B`sAhEaCshkU|M%E`}-<9Btrc0{u{Rc3{_93(G_VR!>wWwX)Nzqm|0*+uJwk%zR8#1azZu3#|e|4BWr<gnx}K$ZBGwB%sw)VwI8>*LdtEmhL+T);BNUe;&*!Xg|waZv;+R0VPvH@yJhp7xNG}sGWlVT9ahi-Sw5+#p$bs_#k5LJD`|qDDCmzpP{;G1(9?#BC8CWX5yrY4-&rERe_7l@z^QyVQ3`nMk<Ql4Fq!Ow0NbN4V-iy*pVV*F!&_8Hg&^|C`oqUyyQ#cPVF8A>Gb*%deci}(`5bne;Eom4hK6Nq<)tlwYgu<!G9Oa$Y7nUnY(`j;&!x_D0@eDdVLBeDP(d9b02V-Hd|{4MN3QS%qeR}IaSDp3V}DW4v8M;kiT9mBh!LQ>*pm2U*67}6^pnB1zat|EC-0UBlJp1)hSN4EPI5WP7|wgCp1^^Ns}cu{FBt@QkyTv!<0nLJM4*N1$~Zpx>^$q;0pc=Vgd0OqK{egWI^J9`wGB69d3x&YU}a>p%l`{H!*ExlrL9<6&WpF1b&NLfYJjjINTTjYho<{l`6hRBwo)FCE+vPY#C>MA#ydA~j+Javr2jr1<sxjm;SIZZXhaDcQ-$rRrWZKl=|~8F+D-%ulr9LO3lcb6)!3a_(8u?L@ec{z6n`xmAR_bzYTS*39mAWcY-rxqrcgPG+YCsppH|%2EPtaifr3E=O()A{P1uZzn1-q3vN-(Q&0I6yJMx~c%Z%Lqn&pf09%T}gBB)MbBhO*saG=EUrn#)kY_TS<!10EUKliX%crt`FFfUE}BH0)DAu7_;V2T(5Un#So#ri{8%i?A4U}I|I4+1N|LDPKe4Z46g-_kpxr#w^ypwctAqRQ8WX>mnib_^h0WkI24qgjTWYJt3H6Ub*x;V|{0aLdOFmG`=7Yg{3XcSQ*IyjY3`r~vaGGN>7B@cK_SB4~}n*P=0bRw@$Q@S>|?V}LC4n9s1K%gd&gGcZB}WvE^<5^BOMSa>vyX!fc`o<8}q=C=r(L22B)rT@tcjv=LWS|QN(_f|G8O+JW>iW6%-W#PTwx`-8RM|pa1&qvV3Yrk7vgaE=@M)n^di6d6M;dQ>M84;^m_(kK_(e?%rDu?8a`ZQI?{{&hmW4$sFEyZYLcC1gZ1=R09%%VmV%Aoeg(GbxBX23l<x_qfhci?;3EX{35sJh<?rG)weev<5HVsE3_W!V0A&&TWP{081ibcwB72~T=_j^!MNMbOmcQYS&J7x~kv%@_tRc}PTjXvs0%BP^o4nc>!<wa6kJ{{q*@$6y=e63U~JLs1zO9_WN`H05q!+-AEWMb5b#!KmPPQ>_eS2D0EVtyE^DU2|gc<Q9CR5$DR>>>u>Sn}@Ejvx>X-X-r2j9Wie$%{TZs`^3<Jd$b-EsO`%t&s3{u_eVA`%De^S+uN*$G@|+nRp6>XS(D(U!O{u|wb)X%xaxTcjvVYWW(;<!8-la8Ae_~jvg0=9XCqQao^{_rU;2qVkPfYeeLi6ed5&fXDzau=E2JAmA3<;V`XteK?8vTh{sPpO6ctTdUn`}`E8auw8+0L(wfhn_%ua-H#oO4Cfqnf*Ls+)Q5*xYl1F(dPcMAN8&RwJ@n4(-HG{&j8{oRaQ)d!9lK)L_W)CCZn_QV2*hMpUS2Ye_92bIk}dV9hW?kZs1vAJ_0xkSr9*ne+4oI$Wb3}+5UiD>)4g&g|#Z9sDnmyHdx0ulPPBhyFnjewwUXy~%=^ykzX`Q@$^cPCE@O-W6k*TvRWco<e(Hv+ep`T9eO3&s;Cc}vKXuZd)N2M|ll^b^{IKQn7a`p$Q(l*bE`&iWatdpXFaT^p(9|G&G$)lwa3qCK1<N>{8E2zT(W;}f;jEfq_4A!b!BH6T(!yaDE}xRr>Dv|_k=Eg?px-a%makIALyN8T5S%l=}b&uuG&lL=2Hm51;KM(8h4tKe%Jtt_BI%N|pF+_sFP@V#+%F-Q&^n?Y=))l2$)Q3bk16;O&V-midK<ok?OF@P+u1%Am4O9DS=gLN2-Fo$|2czfY?K{{^u0uKScuhKM=^n-q!$+=MFoEp5k#$%`GQ0HEr%4aA+@xBBayt_-fdVGb<a($>v4&Fpc;GQUXlO|L{WOTxLz8CM;0PdaWV<0uc{L$@K=yuEEU(`%8WzuF(<D2nxw0xuseJx`Gu0?Ml)dnmNebJ07NWu^V$-Pp{J$?70sGug|K_RMxk7?scXwBcn*Qf9zuJ-vnf9zCc_NmIc+kS?vhVO$bwbO*pQSWrJxqh!?Mg`Xtti<5kBrNz-TG-ZmZq@=<R2c+e)QRJyPEv2S2f9)}4#RAye3_BDCg2ArBWppiH}6^5Ix+vdA{wOGEIyoKJ_&l<Rp)?7L;u(;WQ&z(|MF?ZA`Nr}zwtsdMi%i{ik@e-nKlR^sSuM2mbaTW@yeG|i}trsLIR1cdu^f_|2Z?5b(+0Sdk2CDrHW;d6EIhLl+KIKw>lG?#x1k;>-1MQyRF?4_)=V#;?5xmw>>{!Zd%FC+}SgO;Z}3vcPSvQ#v?n2gW4Ko14V1)y#(uJR8_d87TaBnYGU4apG7PMq)$Dm*~ZruuKEkL4tignb7u6c7Y>~+C<79DP-nm7l2Au=ywN5VAGhAVAaJYQt<3k(25xMGzSHo=XM^1b=<)P-@iAsuR<l>fy&z0xPJ?&sRX2PV5b(mr`WjfaTwU9P(Piu)w=2T1;sGB^!Nh>TdHkP5A&wCn4rL5s82MZD1mTbPLIM6$6roc|1Y<@HQy_=nxPthG@?K`XFIiRtI8wfk-k+8Sa)X~HrO#LdAgVVv$e2%KpJd}rNR9yn(B1c~RF*@WtG2*v3E!w6VtkPRe)y-I;1StV**AUbj0^Y+x8>e|0BQ+b19Vw$M1zrz@TBkl&FIhbmJig52udSw%J=+NyK%;+O@%gWql9V?+W&G?_GZPz=6&q1oqEXz!)>ihA6)hd{igHz?={zZ&w9dIDY{!4c?62$a>Hf>pG23{(Y_!E?ksZOh<!IvWcs_EjL2;#1@N}rFM0W=r$4AGsjs+je|`7e9^>-xyx53mOS7THibM7rW;7tQ=R}y0Q;(+~lC>DeOxpq6bZeIEBw+dAk1Ks0AOFJbDqt37_m<&r&p`v;)en6&LbkJ5p$m!T`-P356KqBcn2TPGoUlSZF6(cP`ke0Hv>~LrV;HR+N|6LlH72;vtQjH*KqbI3r4;(Qj8~E+90~JLDs&O`1vU1UJ-aE)*Fl@SSU4uO)oy`B;&ik3hhPg_SqB{5wVh(!yE>cm+r?TxgS8}5Lp<BH`0}Hr8k{sa()uT}hplzq%+-8Q=5lja=<0AA3|fB<p74Nfk%i-wZDz@JM7Kx39@gNDNHwy*B#0r(FwCmD`M)}?n{~!TRK*q{wn0nyTNw&8qe(5Wf33RZSCAfuHLD4z{r(z9sxW529_5w4XZE!K7>hl$?y>|t1r8|HU97FYuo@i;ytBOT7v$6y6zh-psMl3vGFKRL5IZ$p_b0HEDC6<-PFtY<C*QuDb|Epg5>-Y64$FQJ1msKV$@u;BTG$F52BfkhD?qTamk@^h8>q$bf?=5Q=-Q&6SX-(0;|)jWF~$1pffU$YbjgTsuqE_;so{LQr{ApSx{}Y*R0g+eI+^BMmwU4>J;87Yd2I5>GpO>RBJinX)5qw7hyI+%96mDY_;Yl>*61fPDD=I2h)9?X15WkkzX>tYfiPV^{#I}nS@awboWbcRu$$o_7dS--NtiO1PuT%)R8Q!eKz|A+$E#3T`KCq_<1PU`L`$Z+KBrE?TgZke9moQqN!&PdX42Q!0aQnAo76^DBLju3xLdXHy`{SdvXL97TlsU9L*tHwpF+HRyVuO25QCfGZg`42N{1<;aT&A|YnM&SKIUXZJZ&>k1n!AWw*MJ)H%Ye#nX6=v@{^1at2P;v>7f|G*{ler7sj-96A83`v<dh}r^c>4dSd#UZ9a*oS_wM<j%@5V)k6GRei$IqK=rqmtP4=;JaB#`o4Jz8j3Kq|866ERmJ?s(5Vg^^AQ}Kj9b%fI!02@bH-%F=2zyn^45gSA0byl(@&>|hPAD4$jVu$|s8@LXf5x1c@eVr+LyaGN(5h<S<x%UfY9P(Mt;DWJV5F*Xm*;kUT-YqJIrQwMJP6?^)&;MFPW%R;k;%|XWW|h^Kiknn5kN%7T)ju`H3FLyqHEo_@WqjYkD+ENF>inY4y|zutP})lD@y}EI*+%w+5j5Ly<t6+AaSX4B=SeZx8EG@9!$EIw{8^?-}%{Oz6ss;N1ZNL(3=9Wdo>WO;4uIesO~;n=FHsDsYM+)mfIZkkyq5rdg@p}SQR@Y5Q46QWApv=B+t`hy&arl^v}oh1UCO8r?f0e<6v;tUDTuE<??}|SsML*M*&U=HALs`mUQieFz!!fGYCqURMZv5Hl#Tda#&&buRQx}2h&Xw+{B&eU6M#cy@a?0!8)3*FhfO6jJFEtLAX_B{E6#!<}3e8Z`_R^HG!h?I(n@KK_GUtZl#X@u!B{|{Ak0Vq*~?D#IoBAghySF)0~^+M9PJN&Sx-kfGiiF6l}%gVbC(Q;U1u~=S8ulf=Nnc^yawoNYR_~Q0cSrm4UqS!+Sj_R@$`;SpF{p@gfRbDw@8Z(&(+p++uD^<6@YVoL|RlBWpLd<`aHre%*x*hY%YeDjN)V@oLf7+-ld7Lirb4XF}IA5}36fk4S8Rpv=N)G#fTG<FrQg{DiED?OuyV!y%({=4LtrwsH=MSNs;4#0LcUssXh6UTvjfB&)i+;2UXw7;)eXo%MkW;x(P%HZSN76P<u6YJEA!L$J@oiXMzjl_@~#jx6<OkF)cN+^~{$7}t~m%2dZcKFd<3*-LSp$6kT9=Cq!;!<C(<#$C^NreoE$i31Xj(!C4N6|NF`!^M4)PAJ+tQTwQ7$-!XBYmY16GXJ*ui}_&@YGtm6d0=hpko0S2*sH??R3#xxHemgU!!kR_MF&-dO-a2?)(qGZrFXq2^#Wq#p)bxh&Kvd?b(*!$T@~Rv3Cid^PFws+$jkI5%ssZ(i`{-0OWz)TIRgVI{Rm~Sy)rq1*-pDsWYx1%I=mD8I9g+O<+8M%`{ciDq0;W-EFyihM<@J1=nzsnn+rA5fhWP$7-O4O)8={4rz2-s)DX>Opftfx2mQ=gV0HoaEx$Nwok6tl7K}IhlCiRj2Ty(24}1gDL2p_cXP)W9*@>?6gG4PjVWjHKercn^{8z}tsEP1tkD2#?6RBezW%o=DqGDM)q%@(j-6<?K#zVp;9?F<KHh^>$^`#&LuHrn%v^I19gq>#Ic3ll48vSuuG0M;|TtyVgmCl%U6lRW)JOrvx?7-!6{kNTquOv~?%|*-HUR`5tPBq=(ane^@0BNVit3Q$Ez49iF<jH;}42PD&ab&H(D?5#6Db2|Em92m2ceJS$oD(AyA7bPCG%Kms3u7C(qO9lD*)epu2(92|QXChXc3sAdi#@XX)?G$KxEjdB<>URG9l`*L@7h;ERQ>Q-=@O@Ng_zjBFd7rRd#H|xn6`vzvxPVvmR1q*tr%*b&PUX~*91_tWT4Vl2x_Zts&BvB*yU$iTJWN`6f4J&UOxl!Nw$~(FwLWfd`{#TY9Q1JBbedi&LhxcXT^FwfbO(or>GqnR?c<sBS3KCh)0AXE-WJrm0;1vHKDaihLEA4r^t*H-XIkaFCu-=gnKa+&&IMeq>LO|@|Py=;NDF}nS4-$5#mYsXg(+%1gbWri-zp7F2+ehJvl{ys|NzG1vj-^;TaV6$0#Ic(M;m=QrwMqNx<_3?NxeszAiaDNZgbKLkpp+1}nK_L_ql@vZk&5ZwE-~nu3*1n~D&%z`#Q_FAzG1;;0w;EP^@K3vE9pwGI}(J{)G*B5YCkrxQ(y5k>B8B#q!Ogk?H}xA8wIt6JMk<6}1_dH^4pQ4~PeK=!_K3<dkY6xV=Bl#1!e(86<249Z3$SVJ;3gQJmK%VFB8=U6H+^R=gsGe%@PAhTcsw%}V3OOWWS{42mP)v%z$9-h8(PX`?+MzRthr%Yx-&<~IEXxK0KP%Ii@Uf6poQ)b+$4LCFuWW{3(JY)Tujs0-bJ0?SA_<qOY+ZY=|2IMvleUBp)eGq=z7kIg8^TsmXb^g($;c-$xP`+_2<$D}M6FU#XLa4MYa(nN)7-PdxJ6h6CITqHZk$S(cvgRTeIOep;)G~_B#-gZhB0b~Va&FpdhTC~s55UCVoC%JrycupIIAaJ98~5rDfgSX~g^~^@RtuAKr}jUx5e_@^3jiN)r>yN-TsSn>+Ej8uwRva*t=dVEp{)>NSUt)<-H<0LV-It?gabm(RSquyL>G)VfjZA5JG**-TYU;+46fm#;yZ>tf4b8wAZi}5j^kl9;=hfz<h(Jbj`ag%eSI~<x~2XA_JJ4?ydf;t`Gz2qQ~eZzcBh3c%U(y_l(N`Oo^tD~Fy0FF6KQ3pNE**T*QTQamEDDgVd5zl99n&$S7oQ>wzVIG)*GWdq<-CjLB)wOi?u*{eZ1gj1Vz<qrOv<K&#Z$AOGC7n`t*jQ4LY4G<|q{S7xH3|VgxaUb<d1Z1Fimi5FSt5;J8s^A38b^q_Q39X!<ewlShxQ|FSb4`H=|4<SQQ_OfE`KU*vblZQ0#%#Fn!sh>PXHn^%11N`EL$ccTW>mT~>3$%boD!5DyBJZiG2(Z_l^<dHw}FeL?ZC03ZkAWco9vLeOb5vai%b|ciF?iEtxYP{ggupae;+?Tyo?ni%<qST?hIqD!mM+-U>9V+ZR+@#KGkz7wPULEX7s0`_qDlC=ky&E>D;Y;*NUS}a7>R0Z3<)2@rDEkotX-mvo1~nziAE6HC#X}pMXcYj62L{rPVF2)kTzJX~EguPnU<7%$KYkd-O^K@3A8Sh`!K2rZc|;*$Webaz@Fs#2@PkT|55>O$d||UHo?#Brj!WJzHQ7QEpgl4fHidG*;ryaELF~zAy@_3$z;_4f%=POAV6%chw|M_g9Tw6_f4_W^oX;0vV%c`z2Sd|qAP{ewSY5xyL{Y+osW#)0k)n}jv8IQjGmFA4V^5?)rX6zzRo3I6PctRy)L8NeVD6Tn14O@0-vBuR=}7r%QkBVjtjLUdY{@pvKZ7F2DscyJmStx`j_I8$Pd!ieK`=@&2Bgxa%G}1xki$2XO0Fixb4gaC99jg5UGXG1C*IUHDk84O5F9RytuN2MhuaU-!r%FtZ(|q9B3X;;shSJ5#>+c3zu%;@Ua_mJZNCrO0qxrYZl8|XL~)4m1$Tak2%JKPOcm4E+-CUrv5JZU)RrWhV?G=dNEN5o#rCx}QfacH*^AJs`R(o(%ro;l?J5vxA|}Cd(FJl5_b5_~KzIO+?Gh4F<jXvn;T=^y=k94~pR_eC?g6Q(g_#i1K43=S$T=|YNrRz<qo8r!GVMAr)6_(OK%E7D{0j0sl6X_-k`Fy^v<6^%dOzNT#0dPoRNLdgrl_?LmY+xDw@WJi_wC4BzCLrRyogER)Dp&ELo^0}v67NJwyeSN);;VYMi_-s7ATpfUrAq{g&Ny0iYah<tHzQjkM}k@QQD}03@zvssDCt=r&ZhTV?$&)!JaAr)qilrU9lfpn8xudc3n+Y(Xu3D2Qa3x;pqUwmP*s!4ik2}@zf#IG$>~v%|?X<5oek~8F$1IpahLu-(@*&AV#X#)ey=;;&~(omKG<b%d<Ptr9Hto(=YE@@&1{@XZBIa%SaVZV_L>ch8vZu)AMFVGVx2t5_d6{;R8BbmNG5ekYs==%i((NWYhi@Qhn}d(xhV1&4XzQ-3GG?+@}Jcpa~1JB|u|*%8HL&sRunI>gY*^pWb9$+<|3HC2e14Q)-vtm&?*;uzJ2XJOuR+W28$7vkv3glc-}UDPKQ!Sz=UAEMICY&Ojn=(-cZ~HaedX3(6^?)=Ath;zWcTbZ~hd=|$w#NrdL6QTwPOqrpZgjS&s)Nul^kJD~{NbZ7PPC{pgiAbNb!Wbf{%v^`TxXhb;=6nSx-(^SGZszxxWtO(97Us8{h4vkx|Mln_^O;V)3FoL<-yP*AAWlW95#@BX5Ydun*ffiK%YHUvId5>s!aWRMVV>pUhpdmo6+Zc|^pd;+eb>s`qv;r)}&AOGZf9QsH@^(iv(#lMxd-cJa$TV%{A!jQlTk$4Grp-)NOc4r-L*h`3CQ!9Ziv$BstEOM+98pJA9o;4y(a><`nnj5C=pY`-bQ2<{H|Zlq<DjS@6B@)ciuxfb%GFCzo;gMNQr!OVa6U44$G}m}|I}l$$>H12R<c{^8H>IL$fnoRu8$P9$~jok<qt`bYF-}RcDPZi_9z!!ZKH4d+zAGK$*nDshN9^WplFPH_<a5{Yy3EAcD2yoXgu)@b$>_vO6~gs<)8goAy49mErXz~=`!B76qI&3jHx|y);I^V;jLsf1V$YfuJ8^7nT~d+NiTp~t5S|Oz&-_`P87qhYV9UMy3%|_u+rgi!c-_KlBmTHDlYI8sH3{W+QL|mh+e)O1w?1z3Sn?3gH$VHX2tQUY6s8&WN>h)-g0=$XW_45(l}6dS7fm)Rs0&N`u$!IfFU1~E6CH+6VG?kL$nI#2syzKU6(!A#F>lxm&{R8b42r!+XzPEWE?42Dp_^=;Yfr-^@r<PP$e58LmBp!dGhLAXuAmbC;gDQKjXsoE%6X}cQTM-oO|LB*DPx(Aqma`Law3A<jg5Y1kTuQp)XQSJ~4li4xNJ)v)Q*R!8mTs%k?eIY*{|aoat+b)kMsE(<d2N03CLNx9MYon^o{gV1LjRgtjLRhv=qfH|?EZpJ0MNXFt(#hQkyC*UVqCQwp(ZI+WSS4W0>$5t;Q|A@my6{(ElvE&AKfYM}fP+?|}HNi?VF?wtd8R}PlBQ6jwvGlZ!R47xAAf`83?|KHjQz|~H#fJuTr`R(LV^W&gjBj|ZG>S4A#AQ|RQtEyY#h@av^Vd!TnSu#)*f|g>gG?$z}m@X#$9HvpQLx~ys=mkbgo!PBkpBldwpiXbyz+LnBI$LwSG^xN{lvn7^lWFTjZ+mWlZ7f@J<|DO9+}9B}iXKID_kqIiLQs}^%j~x*nacJDj|&-@Hqm1vJo@<`X?U|E<Nr&oVmvNSGB?hFA@Zd#T|AN7SRSL5c<LQ3kFcu5mmhk6W{f8f!@;S@dNsgE7!GeV3Q#<vY7k@?l;Gfdl%pOb?J>nA#fmJe59|>C%9Ng9*d9vq;`zC3iKwKMwDAO+3KTa+sroq3gc1m)v$&^2jS;On($9aW*5_1Q+ZX;Y>70HV-z)#neSNv~nVP-u<ya%hp5APYyg$uVvl6#u7U1d&D8z}Ay23}c%r&bla{{h#8Ctf0QyU;;r{<zAG${n4g*iR5!=kl)Bn8NK?93G4RZ*w=i+8;@W6Dy5QEm;j=+KyK+<3PSwV|0NX|^l@jW{3dI(2fzHo9!c?T8!F7gik_$FCurLAchDuQ41pl>C528xt-T-#d&%X@w`0AMR+S`CC&1ClXG-=eLaZnxW~yG#us^-5SqAe$>GWM{AUj4LKxv{5uS_B|JqgUi?EsLK;ePlFDN|?pPv15EAP(Hpx3yHlIsgP0baBG?u4eepWnIt68{YYuG5Grkz>Og4KJ#I8V1}P9zL3{<J6pRFQywbfzxlrK^&XyH{D34AY4RQRnXHZ6YW7VD*%uT@dD}V0Puc!dxhA1pbM}H_oGj_M~@E0NaNA=h+%}T!ulcbpOKgRHWvCEL+Nq`d{Rx?XT`&wF;n~fdProfM9(FcG~6m&z@Bv{I!mqCbUBcJc1G<{e&*N05Oz~=dL$T9nHGrOAi`=4bxvJ#Ue>y?#(}*Y1$v)-&vKW62%?u2c>ofLZ}lNJB<n+v{yBj2xq(+$G==vj>myMB?*?hnq2))cMWNm=b0@m+0N3y&vE81{{driR`g4dtqHkYM`{Yh&B<e6eu=8PE>HZi*J`&X%izN|ztSF)_{_kgKiOgN4Ca}aNKK6u?V0)?ZO9MH#VB}WfwtN{!mwMRnqnVmZ|Edq3cocfSW>fnGN)fXg)RIy6TT>PQFKZERr@LucM^EF6Bc6MsYZO>^HT%xba`7CM`8Iqub_~oB~VN$xZZb9msZrLnbt;zqqSOPN8)T99nUD(EctGPi@@O6YqNu*X${6$WAGnBOJh)a121NO=^Tw04K)$vC+#DqbuazM^cFT4*cYrPQdm<c9}DBLE|t#D#5M>RF;HGDF|vH%N8+tb_O%dr)S^zW(>zS5+;SOpo_x(e^+)lzGY3>2&n-j-6?-;NsH7g17EoWQQKlDNbnb!3Y|Iw0cgAB_)w%TK30d<rVrEYpTrY%0(-0JeJ}d`+B{f$xA>hJ7$s|tW(8H4b6Y?7p?lwY8kI$D-8WsSFs3=_2qoXa48eFk^VFq>?)2JCO8cIA7fI~2t1;l7@B-6hR2n<LMK)27lsUR7HldQ);RJ|tJ!67RlHDuQ@)F%RkAE0pgDOliRe0wzCqPmtZ>8v^<VKrn99$ignw3q8ii)VK0qoji?h5t|W2p?5olpX<Y(&FAgjjLdUvs<%*Lk%-4^B2-VXg_N+H$aeVbLrKyKwx1%0YvNdsC~V^E)#k(pkrP-?aBWY#28Hm`fURnL6&f!j#zNACWZu;1xzx$5UtQ$-cF&ASSoN|C4H6BMF>EV2WCejJaW1jPWkVuWW8ha&BI5-O-X`Qyjq$BQe?hB|B^j-8S|i04hY(L{>c%2DltNvtE*MAG0Wv@38$2pOFtFs7d)Ua9TtsHn;-!Kw_Uj?&GKbbpm{)#>7lZA_RD(&t-$ImEQ^(A2Ap;af6RK?c+Z#6q@Ei62S3a;u3cM7IduBC%@3|re=Ivsd;z8B@=sCFgt(iF<R@rIsAyALc5;PzNcYD1DM~mJC@!qWjGr6Wn3y-n0t#F)twDO5wewb~U{9z-q`u$4qLu$k;t(HS(Q}UMqY?Ub2IY1c$Qk<b_m&l_cpmF`b4n*I{-9Ki-(i8dxVD$G(hZd5iad*&yz1vg?rd&T84VEpuSZ!mLw}jW<3Q3>BROpMdSJ95DQ=q83r6l+ufPgPxW)K{n!7G2QXfD4E9Z^d_rgTDFIoI12s;&C#*ZF9qO2gY+%DolIj(@Kylr9VzK$ig6nyz%B6ENk6G6q4!nltu5u?oHksx+=r%@NuA?ZP5(>X90UI0aEEm|m`1UO;AX*i^pl*(>QkG(t25fsP(nFFFr0qm?TTdl*ee786OQD@0h1;IuLq2*w(yU67@%D-xgl>w)@>`;C<ok|&t{@6E5Lk>f()QGi0gd%uTypb-!3epgwR@RGWvHC_3DiRqlxCg90t1wyu6f6%FD|SxiT!@b9+WSdmy&~y8ssZV9=ovo?rYUQKhY=(jH0B6k+fIRy=poW@k4v$99`GETeNBw8zfp;TW~v%0haEP*A|3;A6e6^0RVk~8hg91k=n8-AUU5Fps;T81XQ)2oSi~D+a|hNLlok$@X<$^OOFqebH&=Yn%Dh$&EjLT6RFWVeqj35p5cM$v$xSWg7Wg&vG=QNeQ3N$FYZq&ThG}OMmz5$~qMl1QVX=hUfit?3o$k({&2xPb4(_r6O&F>lI#a9}XhrIAV3h`<Ua|6^l`BKluhK5yZg;eaqFW-f+pwvYG&zDq_uo@7!x~1V(#liCfhLL`Np|$Nt^Q@kIaY)=J3PSZ)@WhdiShvJVNruhO$6EAP32TeJ$cr6{wY;HE!G}3<&)_gSNM?R0TrHS8@}j@PXs6Pfuo$<89^#(V%j#En)z{ThxaWdsp64svn}c!8y^6D=>j=^(hoV1VHnT`5Ji3=7^&L1bpg@u4<i<&$Q}H7jIx!}Hm{y~Wtbx2#kgq0hVWZ_z0qm|CKhwSP1)6dE53Tz>pJo%Ec4<GnT*t&)IKQl<yd&V?A9rj>E0bpiCGAyek=>uS<?0KEJ?3CLY&%LSbp#<9yESUNWRP|rIy|>|K~Cc$UiG{mz=naJbT(_q|Pvjw8P1}C3*oi6LN~MFeW7unkVzI9m_4)PHQX19(`>BcQJ7E9tgPbK4pNk&O<SP5i4ym<JnnqmFHEer*=s<LRh=}rfnjlak1Ilm9w?4JcQ%`R8IHznVzugoG{9v{TO$vv0Eymj;rR~M&~3%n92*2NoX|R%30lT_D|kJT4fu{XoPV8X4a|*GH3Q-@1k@q2p9|>gNnXdBfJ@DV2xBPxx{%=_;FmVIaKY`)Ulh1Bw7iztpz7w%zM>i|AfE)T*>odoRua@R0a%_@q_LACH-uej1twUEcI8{&RQ$ht;AutP*4>X%fhD|--QKbzv~baM}`$97718&xXd>iE6O}|@RcgIUI61MV)DW|<q5@>B;K+`cZAfT?jMQL2=gu@?2yGArQ8U@6rqw2iNJy8WB1>5w4BlpAta14uRDY94Eb8yHMR^GHWq-$eRsJ;=wJ|oD#zaO7=tu=$>vD5aP{xIMBw!ru}dYg>Da-Sp9LdaJYhS)zjqlGqFuW1YFcV(a^2-Oq6EJHL#S-<ZJE(1;%z#(&RxdSuwh6hw~T8(rPSk<^&iRh$xun`HZzm}dj?9_OsaD0?S=2<fX4(k0FdlU0>@Je28hVfMJ3?d*|7YVid<?)WrqUcv3h&J7c+2ZfIh}X(#}nS*0$fKX)jtL4_$sbw8ZNyvceaDn4`>L$(HH`&8I^KUKkmlSkR<Iw8TuaJx4==A*>=eo-<GQ{kk}@tE#RGL0-&m1{-R3a>7)Z&S`D3rY^tJ+brVx8Y)@?Tve~*xRiNti2X)eN-UF@j}J}Na6f)nMrR)4*iUT{T%sRA{bB*@Cs?+Us*AJufMH}~qBQggDHh}Y$gKs(x%$dUsQiL4=QmtW$XA0}?H7aLX7r#1*zr#iJkMGRN~d~o(?cYRoy%~qwq_53qwUXJn+bI&*JzJ8g$E|!+gSB``~4hr8`igf{@_tAek)V{Rc&`!V<pNm#+yn#lCMpvCScVkJNySi7IhnhJ%zUDxXxRhL+t2_Is=VKyfycW(R+Sr#ZkUj#(`&JqOB#Tn!}R}=v;j<&SzH!>t+)Fp#=`OX$5GBX4mgS)-r+H29GT!WAO)e>8wtc5GdvzMBy+s4l8LSEthQI!&lmGF>BXK2Q&6aw%U|uv<+bz{?WDo>_-xcgRvA1p(_FTc&eMD{&|s@g)pX2Iy1%k0_5UQy7tp?FjTr@vU#!pC~bkvwbXkH0b%4i7t(I#MR`3>Sl#_y_6qy=cs!B2s1FR=na=3f(4_$?vWl|sHfIx+F*1NJTt-yyzauXEk*oNXQQ1_P8(js7lD<n@#9L?R0>^{VfPfoCgqr|9;cd8!9fze-b-2QS>wGI<D&grjo~ly6^@MmwFmS=mygFZ$1lkQ~?SWV)Wu0Af_|4%sFouIPhrZf0Gn!mxh^dB?NDW&CiG{+&c+KNk@MW;2MJsc$>pGq@WW%W9f0aO0xo7bl>Zgdd*)%Q+XdR4{tH#h6X?$8=2=T7{Hh}D`huD0ivT{Ri`G>OH@S3nSIX9+OAMxl}**aC!B@}tvktlQwTRx^ut?4dtKb!3oiFslOQd=Ui(n3MB3oOL@50`ED9jCMlH3ev}M)Ig&4T@>)k!?hp{M7?i1eYMzk5~N(@UcLrm!94yv}+0Es6DWcr@<hN;?D*wYR3Zc0}S~2-<4s=syzPxTg<?L<>|S&c(%sGR1b!DJ~f54eW1>BG@s5QFX>FM^M_B7Itsa{gK>O=@dsVSV9?|E0+rLj4QxV*F5!4&T$`jN{6SUIJ#d`B;_)pvh)i@zZwAcE7py!OmC;a8ZCgoB6~&Dh;eC@2@rwi+e}aC=7m=1y86H=^*!`aw*j0(=ljiHcW+|{Gst-J`L~3y|x(=~~u~2oIVQ<O%R-iO093Ybmed(ahhsDma22sF!?1@pf2CnKlI3iS73)!?8va<=`Bs<4icMA&zyDtXd%N!k?jFNmVt>6ayN)$t=Ef$lOs9&tec0cW=R{tF~S8`Lw$Gz`&+MghJkwVR&h2ZR)!uA%tBg%;kBuNmP$vm+$0$#`R3(pbN2XPn)qNwHXg7{O$XI&l=a91Ll2=CLr{Bt`5)dKVZp>}<;;StbPIGs<yVnTM_Ft+RKG4Iy)k+^MXDiZ5ydqELS24o1IE<kjha$))UJszJw6#m5`lW>IM5m6jH>>7S;F+TQ6?gorxS)XJiC(sVdt0WY<_O{Bxp~#P`P<sq9)KDx|wWB6HQ#RWj0>-eoA@+(|BLhyoaO1sD=o@%oP?St4a)7xi$W>u@@E?5h|BRA-YH8@OrSg3UMP8Iff##RokbUUN@>SqLw?`_+ezjvX%eFO*_09#42pshagpPW+0Qp(wKbaH~^@)lj*z)N03AneYQ8xW_GKxkrs6RYClYjx3C~ZItB*(U<Uko6SPKRM*JmtoVu(5<4Rsz<5ECqM4&5a`%oIBy<EgXm~)D7z#_fXZ>gaF!_;`$9X7zwX0tV>caE59PPz+ehgs^EY(e?oI)Ejo;lg|Fbk)TI0(6{a>tg>)Ep2JwSn;Po-y3ArZf-X>K4hUVJ8%7!dB5mt`cN(bS_vXaQ*#x_s|7?$g30}A1W8JZ&C_+^N34-UZ#R`ee-OTnIg089=%KPyN$sFB*CW^JVX{uKi#vBEzEXLX7f1Zn?Mp_?SsW+!A8wdMO0m8m=aXK=?GhVxstn3hx0ke*_Mtq3Q2$R9Iw!PRrjd$4rFNGr%Mn3&}iTWo0reD(~nAp!D_I?B9)(>N2So=_NRdECX3bAA?<kHg{`7>LJAd-xApXY0InW$GvMukDh$IDiua$BD=+*|*3#`;EKT&h_UWD$BnYZh>-xtKN|B=%MIF=!39jyA@5j=`;lhNtwZI!tB`tZDvQu%wURD%QN_yHAeLs*)BQCODw-_t<U)+FMN@~<TVw|*lSiswLG9}3W)`JB{E>f$6aCal#Ou!5U@1QSjwi5riF91w?j|W46n};v}J7E<A+p%2>%}=#oxoQAk8{rJEY!D5Jqv!?|tq;XTeNU{VbSZskVm<MJx;kByU8(yl9mm`V>l%)c2`qc!Si+w7LT0@!`Nsa0;<W19s=<foXu$@4b4KyVVidfgOD5dF-H~@b@Vv*e?R}YRkHx0g7OWsCCmHaW4))kw{;ebjCAuT;VH4mNG%jvhHe^hIb%YzBEOW%KtH7DDh0@kG)S!w32awyT_z%eMt^#+j{HX-a$y~f$}#Is`lVn9s_hZrcYPMJ9Ra#%xT!!P16z_6q23ip>I!U-()Ep<d#y@3uzJtV|fiSj#q)@=SQUZZ)kA4PzX79xj{M(*2T@vD@zRQHbp660VU^^15kTWEa^KyZ{F!#=rlxGH7+!Qx<RNUV-Zc1%zrnn8zL7-Sd7L0^aCc)7HR^5u%0K3F&l~y91`8ja`|(%peG?D>W8A0<8fQIm_p;+N#}@l2pKjU#H6Hk<zy$)Pss+LQd)&l37HSL(J#z0#*%WbMne_HH8#@P=J2t|^hE(nY87ohE(u36sgke-DUL)gq~zN%77|830Tc_qI7~f^@;wM?ZP<Z>E-nSs_*gY*3r)w_1t}iuX}JkNv(8T;O9#ocVv7GrH1SHj$N?rUsx;D2s{@N&z2TH#FR4}A8h9DW6Cf7ws|o$yM1$n@Gi&D*@SsT$<G&Pi-hBetO12*DVEoHfy-Iac^)bMhE(Ape&H4IxBi!D@5VS1s6I&$_B}-}DLmNPD)>F&UZ7+SQ#aw_`ec7k;GwN)wlim5MS<(Y*P9_cUXIX&q>*HX+l!8fbs@?GgF;Y&*96V2zQviBr1;PL6lD|_hiDgXeQC;BV#_Ds2XRaliM!=2d%3gBrZ}6wNf7TrBxM!wQpa(z@YcKUOT6|@m(!2Q-gDbP#0CeH!xp!$u1fgNxn&8UB1?;9a#SyN>m-?LtxRTFFK-M!+iR}f{>ud$jri)-(t3KvY?luvRVn7GAHKF^FWGmC#9t;xAD~8c8mU7CY-A;dr8>%xsc62bS>p&9@I;l1;<Zfcv)d7S?axc;GuuO%+ijgCbBMHQms&p-q`|$6nT4uv3;C7^B<(l9czzS^fhyduMOlKf&M2JY$c83~yIW9!tGX^3w)ThS?%tam+lV$Q&L<Yf%b;CfA(?6E#la$z1p3p=SaVL#@mCRD}76jujyzkV?fA37^>WjZ2v03Nr(Kq=;6N6XvW4~-5Gv!HpI?c7cEX!NGL0$3maW@o7bySw55~`uKSPs3gi<btMXy$!ExXqMJ)f4#1d!Pz#kklGr1MjG}vjR#NW8OcRAYQXufUBwRJ+5^-&n3G5Ukr{klTersY<3|)l~}*geHFrku`9>*zjO^262DAXN!vb%2$eM!=5%-dw<3G1m(n19wQ;&oy$PB^kO@pbhJZZeXa_xc<a9yREEIi+is8RvgjNpgFp(WKiKPoyX;B=4_;7lSE^izIvL-r0w(pIbc}*DcRCyg6=JT98_H9<Tyge-)mrB+OK#XM=Ro~IdpUtYQdNYPmt+2DnWu-qz`CwILkDEk_J5PR>)8uP0X)smb?pxD+L=KH_sCCD@pE;I$!^v@<=)8dqWj}bG_J078o`c*hDMVJ@+uhIM%|gDkzvGp90(F=3Rx0aR&SAU5Ux;T4H(#9V67MJx@ZPqUQN<9A-pYEmlrfs;Ze2c>bJs&y2Z1lRbpf(qk1@&k^OZ7-Nky8+B5<N*hxWOzP@EX7`XQ$Z==Ved-5h*qMdHxCubFTQBvKEW$wgUK0@c%}bas3M!bNxh`CH;T(Lxcd<H{#vI<^G}lU3V5u?niM=MuNF-3Z@b!;fd|c@d`RyL*e`nrgCh?m={8)Z+nW3>&)WSfwrW0cccylOz1givfjlc*PY9Em?wY{o={GHV4vYC_RcQ1~p|uXobe4+ukj+4bumm9%#Arws@YlAh-@bQpkT7l^wE0Z_2l15FbuC0^p<CCZu|3Di{W0hF~wZ;!Hi*T~-{6umq7AG>C*V!haztNllcg=_MS|HhX0q`FH{DsKvbSsR!kh4)nA(l^HU|-G?3*&~NP1W=FkFgVRuLdnsqf0U*t5W-KCH@zw2j$nO}T019rB2)5jn7;d<aL*s>T8&m=zTdM#iYH7GYr~z$O*$DpCSN%8vf@D}3m{gIoD18s^%dtaG7k%2*$e#RU9^Q11#aRpPN-Oh(IJ7Cv&IzQ+(l(kQyxY6|b}Oy&`XV#efc@S7mCCslP#7jD>(@PVBMTo3o#LD-*g4H@c^sW`Cbfnmk$_hGVD>bqXH`w5j^tJ+J}vEabs9gCdP?oIpU!gW!B?6xHRiqKg4XSsk5+*>m#<Y}1>ATbg~hzFPkg^gIz7ChMwIa=cGjQ+n4cm=bO1gmhzm4BVmc&A63wg~AfhN@f#-m%^96uIKK=Sz>a*#N$-W0FOcruKhl>l=0L483x;|InGL~OCEKdtIIz`<~dk~GFJ2fQyxCaNt-;0U8+^j8x{gbtdOr_G(>(=se6gsGYdo}69LHWEjVxfLgte62f8WD61`AJz23uN0r5Le*y<Hz|2$&mi7RfPS+f)Iy{RrnSz7%pAT89IfBw6FS^P4j<`^b4?Xws=EYA2pwGcEESLg<(I9@nYlXgm;J=kLF)dXHsa<_;A6#uqRG02AMKDaE<9b-?9{wQ@9Kggd+A23he4nJPhzUgfeux!F1|u8p9^<+JK8D*y-IO3Mb}X(hmWnMAK2jUO}2(1P{S<#^zfKSHj4~2%DQ>rA5WRC`o)+(s7jnDxJ*DW0+P>b*`J@>f~4_h0!rPL?+6a{a6%;BSA>6h>;{b)`)Z?ECW@pnJ*UV6e;kyKEuE~kmff|i%1}-{KXP<uA>YPQ4cn8q}d<;_En6{Zx!=}u5U&wN!xk}M@2+=?XeM)czFvZ*uL1CKJzL^21Do?#^1vEOGf}u&cWbx&p&ThO@F0BLplL9`PcKm8JVTZgKSKkE7?@O1v)F$xg;RpX%SS*@%LI^g3EfTY;6$u6iRj!-_h~t(F19J&x_ZcxY?(#z}E+d#_m+2Hc-`&I~k~3TLgwXrZF1C@|ESpc3icBv5Zm~-rR;h|56<1RF~^i2iLgO;(ZE528;I1HjvcI^l6X&(>1bv=R~j4@a;>bgG!nUf}vr0`lW}dNLp~5N?YicNWx;23<cuzzO$pyzz?jooIKl>gzV)_1KNOkrfoO<Hb`nE(k2dAspKQyu2=)spB?rZN5b)jUznrrI3%e;Vcj7UMV4=oe9Ay7)Q8nvWwpSuu_}|@wN5w;ki*D^MoC2<CsT~dp>8G1^y`9d7ua$cYeTSIUKQ!+b8c_?ZRtnzXd*5!6vSG}un{^+K!fx47XbCpTy$f2U-pHQ`N=O<1+l*F<y^j%B(yR1?#?joARV(gm7S~NWLl=xv#5ip{AlF|Y(HnkNoMGCIc}5D3OY~aTx<=qzQhJk+4L?dlqV$G=$v<A|9hlA?Vr8o7t+~(pz53bzg0(^%8Q6c0H6@SS)VDyi~!MUflIq0nN<Z=fTKXS=ZcjyTbeWr-^r=)CTU&D$uVn7$o<L_I^O2Fa5g0(^;JHFlgsgN4?cWrS%58Lws_pvce;T@5CmQok?|$BdaPXY8sHSz&(%XS^e$kHpYVySqX6Y<vA`RCyt=NVrzxEimvj+%Utl5^rzy3a=IzYjsN;Q9HNoFK*+b>>aY@4Y&WlZ1ZysSusJTmG(*MY}P<g%<$I_QI6BYbGo-|Yu2&MqQJ@<4%(!)V9ynuAw%fGeidt&y1Y45ssbs%DC<X3f1J9VBFFaDM{N3l1hd3lbidu0SdDa(hY*C{dxz$TI}&r70>?p|!b`s*+!Kev7I+P^lv@L|NH$d+4^jskm9C2nnSL4^AxnA$O7xyBe{P0_clpsA5EDv7ln@Yt#omQM4B#ihYb71Fd*oD{k%Dp3vT=k>vJBzGg^d~W(iuKe{12mEI2x~jki37kNNwGAL&1k8J9Y<}6E-P${qz6$(2A<9;$(#v_E4DO>N`-OpLm*;81%LZt2XC48CD|yo%mIV0Glgv*qDp2UET4gddKb1)buZJygRZTb+z(e9Jg17eNPJ4FvGz%|3xEt`<$txw^{Dv)h<+l;-8ai>#c~7p!@EeowVaRnXNH$fzBAIHb81R!8Wijv?;`Vi*mM<S<lQS3u9UXV5Xhhau6WI(QB2%?8J4fvj6%9Vo@Nlw@;hP_zU4aJaQQ+Sk+yJ)zXxLD~@YZ={OPOFBsYW6h{la=Zhu6{)*x7x7OP*gE`ABFydW{8zHeOBXIqvI#xM@CQ5Y*9M+a%T^WX~0ZzdltAY&CH2C@2Kl5x|<C7db8Z3fI-#^y%>kT+7sS*&ZEXERzLl(L!a|zf#2J8hdwmt_Xl3Gfss7yKw2`2CS?==<5lAbtbR~^T7*2!*EY+y4#`E!C^9u?R_RT4k6}WT!dn&=L8e7T6v-p{RSqYK1>1IkDBAlAek;=x<hw$5WVdsPRg)|M6XJdkRKtr5G7riLl*{SATlQH3mL^E%7U7JtTfb5jl;Tloj4Zq{LD?#xdvFRP|)Lji=$Uvt~_>@c^Q?Ffq>L2lw4s9`-9V4uG|m23yWI#n7g~C95?MUB+p1IvUpg!`Q3mIHax&JjQU5t7XN+e%8>-@G7Yk9&U@<b&tGCOCTJ)q1oasQ;+fRKi{SjS6F8U?Nph9(_P;4GO8g>`z&8>oBL`QYZGE(@dN8@&pADh|WYtnSp@Xc87>y=F%SKzs#iBTQjquz?3Q(&&f`K`A#g?Xis^0~4o8ZuB+H<Eo-QL30?FI4P6)@(<IwP3zm1SUOFN#JtY}`&Nnc-Qs64qK@E`0X+PWmkJKndTl;)$p<(DqMk#GnMK5@Ex&i2?x6!jy2OE_tLs)h(`BM#|APw%EVD`UKeS_qN~+#s-w%j{8ceRxY)DGhx<)y00~r3GhZ^bl26PDF6xTu!I1=4IS_|&Ux2baxp~0DZ!diB|7_N=4*086G9Gpj6Fm?`~qg}tbED}!X^O>t72F*g~+R+7gs({j+mskqx18XsswxefvkeDY6B2STJ(yYVxR9vEY`JUREstwgrE)_ZIw`F^#V<sA4_kyD&Ou-%{%|jS*-{{C4Bq!`KFDA#UALXXl$D;)}o*E6L9c%s1@c)oJYhx&07UTbwgf5w_0$*Q>M(S6$3DBRNt!11~JVfdj#W}9y3xST*T|m5vLtQmn+DSBa8IoVaF^9N_d{=8pbyiH2HW-C;^NX5MIa@1A@RYJi_*T_&kn#pXnu1ZqtTMN#mKnG#H$RGd7W*x9z$*jbY>7pQ|#r%nBmQmJ<)qj|iTq%cR!ve(xzqZ%`=-Z@^Jp))i?ycnc;x)b4F#^oC^#Z#0yvI7pq+K}tp&UK0F)<z<t}&ic*sR)~<W;YvL3)t=2@dO0jeiN%pU)1Twc7~OE9xLC$9dal!bdyT)sQrqrNFOPr|TH<I`kiltd{=MHv5p&J?-YG*Kle}^0FD8tZ!0CaB1=}qvzruF<Hh~Jm4Dpj-CBo9{6&_Pp6Zzp%gJhqeVeY;eW;DY-fUT^ZLORgeTHcZ{0ZVKtxH{o@OEqBHC>EM({)39afC43%=K(;77*c%dR8eQA3<$BmEDoA$_=mmB%AYp-B#rS{s)L}uHv~Z#;hY@CQ3gm=JCJ&xA$2QN{+S-CqwxYZm=bZ^*k+lY_|9FdlyV0FAQHC0Nlpv<zDV;P3(uMEybvNqslcCoG+#4eOp)7Lc2}vH#c9wgu`e|K>?$hB8eOR%|8+hvdprQ*zB?)C0tk^>w#C*6B>>DtFXl`xTGDS-5Xmw`8~}l|B-n>RA`GoS_7Z|v+|y!a6EBPnqSdj}W0COEyc&htka{{B43x+_Cf^p`c3SN-bhPmtn#<=h7zAf(gLqdY0^8Zc=>bny+}DXlMH+Y4zO}g0T==)H`u3QekJd>$gIW8hl_iO+1~-yyK1_-Qwilo!OVDM6q7vC)It>yPOZRci2;zXVRj~Sw6WsK%kLQ(eR!4~MT%ndmsi3urKE2gl{|e^YR8Qu<ES>(CR=k=%<rXuY_le6XFvtNKRS4QoLZ%aQ*U~m{GpD&YRl0VM24S#|!2Hn>6?uRzA2mV&<^{GGLRb7NB2q5|nlQZNn*HW<M@i_~Wf}S3OesxlmQ^qirJBq#30l)EAB64-L?q!JJ!Hy$7m4lEET&C_>VLxHD~SUk%7@!f@oB<<6smpBi4@;%kA8D_N(V`HgYIgGECr8xUu1;?tI`P%Pv<Et+37$E8K;9OO0f?YSwSq=7bC+qNjY2fHqicH0TODKy6E3D#f|YW6}o{;bPfBFaO|({wv>gXgBLts?l{(__4!6E#_nuCF1z(_SmeZGdU+vcIoZm1D;+IN_{2H}zlOj!ArPgYfLQ>@vd7$s;>927&j-WFZstYAKf1=vD+2WDEVMM}3S~cSvV}N2l(D?OPBa{pRXsHvfb6jOel>Rd!rSyN8*4#f`e-}mUE65X3qmD{#hk;ndk4S@laNj}(@U_g5s}K;;!L*AUo|xQKTyY=Zw@9F#!&=N73+@Hk;A`M;TA+PXs9+(h-@S9k9HdQ4%8P2w{EGl*LYfF0YRBG8CZ;EWPlla)X3zbAR=h<C6BnsA4?qy!1ul+Q68Kwh5dk{lqCz300RU>y#3_WWSAc+e{%csIv+&Su#mvP874O5k63-Wa}Z)z**>l3SU}tmjmpMbgpe>t;ZkhR=f)qbj6aymoF;a2ZdPBo<;cf99Ff~C9AxV_E<nDAO5hfJp}Vie=!ciQ)+b@d?kWQvLnuYayzBXvNspz76KjDD?f^-Z*&!%b%s}N&P(L!J@$x(?e;)MF+suIKg6Ky58G)DZc(wn5*4|8_0q7OjVA@IKv5y;!MDh{t<DLe+0Z^_;#e5qL*p<c9)Rc1+;5Ct7KOfDVZB#MojQ=N!d+TEr2TVgB8xJKkSORy<>;QT%a(6R^?MkBy+sr%gUcNA`WAEU+#rK>JLF7_|$ob>dg(5bZ`D}3H+JjITXEgBHg3GO58*boS30b((s6_JRo`Uc(qX6XR*A0M>sHOOIu^hDPb5)GoalX!`!%)<g_?W+q_i>w%SPY&rz8u&Y+i1Y`%^A}kWKKAHkPeU2V-fRUK=$c0dAeBHatd^E0n?XCCpQtpVH&_Z90=quXm)8v6zfFCh>=L4)H<+{P|%j0^X6aA&0uBxk%KvQ2^5DIC;^-+s3MRpyk=y(v5L4@Xi%+gG}0g8s%xk@X8aA6kJ%?;To^E{q>B{S^+Xo30v;z>|Ji_0iH|xMM3KKvP0Xm`rkR5~2%f$j%~5GO#y8ym1LB`S^Ckdi4H(6#s{u!*_mG%*zWRFZ-scGj3Fb?dk!#WK`17Q~rY|HATvAPcr-{CshP-b0g%3PvoC8?MI@NAlB_8%%u003cWohw4>;?yd8YSz;%4(Izw!2;=&af3o7a3rK%<X^%INr0EeaC@Vsu>XHoZHkjF&3VQxTNBYcpLxr%#rVK!$_NrzU;w1`cIVRJh%RO0-QOC^czv+z5nVBtfaLDqk_2=n5jt6Qi{IRliExjluT1aYeKV7Q0=^mcjU1>;#B%MPAf0cZ%6;I6BhP(HDvs<*rHGj9Eb?dP|B@7RR_fLAKgQ9G?=$?@e^(JEMfqKz0YBdGLVh0D^)1!E)fPqf~iBf?n@h`jj3|gB}9;Y%;QzIVW@(b5FTp^VjUuKM(D_fAG?A$4&uLZTy||4LjaOl8hl(R(gloNIaOf=mKxtAp-K2Mi)njgU(P)Ys_RjoQf!yG9a$#C@EV;gr%rwrpgdaCiciqU25z%6-0Q9rW46dNyA2A=#9rO+nX8Z0(AscKPlTAN{Y>!y2m@Mo{0_V0ber}X3$U<Sv3ilzl<u+FQx!+VE#nUBDn1q}pi3E`(h6XmG*tW^D&Oni(T+M$z}|h$6#+Bs^!!pv+sZIKk@uSrz`^XDW#5y7=8h53*KER5lBAqw2Eaatu*iq(w7fc=*h7@fs)IeckmFx+#wieheFk&wP7G3piwf-f-_2*hqx8crC~ks$K+p$27N9d2RYTvls&C2ZJ`U%yc$L68s6Hxu>Zc@!lu4U9BX_y(HG8Ti$<{Uq7a(Khn0UAvRr~3=;*|(%^r*6dRH0h~i^)8+a2K`AhQ5zGQ1XsKgMmHf>*_@^ii}u2CIA~_@3R2724i_E#e2D#Rd%6VLPC#?1B`odzjgz3pRHoQONXrfZ0_*<bmP%;9dxHZ%C^JZYJ1N}j<A~o_>po~`e@}iBb6!1wAsyTKV8lTBaFHa4U(ad{t&*zRaY5`@#DG4lbC6Hg@&(tqZa%ovjb2eJfM#=s_L&#u(4%?|95BK+z`fC|7585R3BK;rxywHcDaa=qG2vfh+4=}!YLLVldeFO(tinyD1uh5R$ADAPvuCHgVQTboK-3pj*l1G_fp2*H1Em7SrmrsJF-e`fe}l-F0Je_x~B*)9;~#?MamV<c@N`}VU)Hg2eQ&cG`YF1u-ZcYajz5db6<UM$oP&0A0?@ftS3iFM=h~?h|gndxqlCk02%U1%}oc0vsYw9ax=>^3qm0Wh;=hF+5dt9jAS+6eT0f#GufavCH`D(?~(wZEwUK3*MfxTnOwe<vuBY${7KMN2|#_Yu?<_+a<NX&_g3)TYh1H}q1ns^7|o5NRzGF%x(b(!W+J<Evv1b4)EPzr!6;5&H`)5Sha5j7$kcD?)jlaL2lIY;EvTEZ8u~Tuy_=Hd7sr70GqSQ4*k^~%8Q>6-s$si!;hgFAO7^q^m~fJ1+g(1Kqc*2!U}o=~1Ya=iSg{~~1~<ru&yRZ8SV2+0<b40Pon`eP@8c(wsGEtNlIwBkk^jD`c4AkDhL2#6wIr5lTz}juRt*l426&Y}_m@H*n&^>Yrgu}$p%Bqv22#1`;SY^{IgHhLNRX8LYN8d1LsD6=CU%2_jN^h<@Ez5Z8A%=bfHOB;#?UP+g%Q)cfdL*+`D1P*VE4iAR%0>q2lqYP<a_eHl6gqjx072zj7CdXsXCm+WF^xZKvoQmcqNz%KDyLy6xI8uAAb_CJ4K=R@5>5sccZ=3Ac~r}X>JrwU#5X+w7N1_M1~$#@j~o?&b%=nS1Tz?t`a72#equb^zBDh{f7waK%!uPpJ{u9e`E|JN-zkfpU4~o$8v9tt)}UzyIs`t2fVVSV5nEUyXhVnAZeFb32^7Lr-yZQ_i0p2=d)qEXkCrD(q%FA#j}Ry!*YOQH6OV|yrPlnH#szi#i#&r_~)~iN2KZp?^bFnD5|I?{!Y^vebI3kZ)Zh0mIuu$NPneAyuiSQel<_4{&!+!;w(r6jND82@?@0J2OwFyFKyzvzKPTop?}fI_0$IcBPcRz^_#ciN~n6nRWY4jV8T;MP}$NTFFBH?*`4Uy(ze(SM<h`UQyQC;>Ub0)Yw$>cy5;##NU&poNDcq)!xC^aVqG6sO0%F#T+H%e9da1P3E0(bqIgg_r?ko=8n9?OOTD~~{;R*xz9V-H&t+TwHz*jjeL_MEh5)olG0f*F`>NvCC$D22M{Hv5)}EdHKWvLmR}e+{u*GZpA?p#QaMBw?^vf?&n1};Tvn&29B}LY~^-9mtluIDEBRc27VzTFpC|OAyujqiy6s04tf;hJ{&?UlM4QQ-WqPlaaQ+6shl{);g&UvQ-6X!qP55d`IlsJnwymYp3`=|iH1UDu49@8);1yDI+%NR<^;*V7%o%YoF<He$uE<o}U-70?Okpeo_rhEepIpp7z-+`imi!Z%a8BMD7!Z=m~9GIRQx0#tU0;G@;O9bnDXcQ9F-%hw2ZQ0`B9m=xcHUblnv@$WIa*RqbK<1lZMjT`BHmzr1H<+LjLbWM+fEyN(hJ(jV7s(|WiLlXA%!^QFAdhAhVo+rIMwlOrF%PZ&0}(?-L%0d20IsZ3H70rD%da2mYx&nJzV{|&G1uvf=&N(5(oUtBL-7*mN6E|OV>^$4xHoE0@0&1Xrq@%mJL(XTv$3zmHVH&P?R$JKqDBrZc5>YnMf^T}P=i%z$_!jC>kdh}5}j<2l|tQx_UM3jB9l7vRkH?XDhWtz_=;^IWTS6(9gn}-WG~D-{s7YK*agrbaFUf4XdoMH==@Ee;RTNm!OGQwunic*-3+n|Icu@V^makK{m0okD3L;&OiSnVy7-u(zFp;*{WMy$32!X6m8;Aq*`EDG6iwqgx2?8Mj-w2X@Excj`$tP5*$uHjq#+PKjigES=TVT+s~2Z-C~$)ziC#DJPKvB|I6(DB{&~x@hK$2mPM5|8`M3ae(qtHEM+)XilT2#3lfBsQ?<A*N=x$`tdLW20b}Op;+;Va>F_we?*?0|tBtc$**vGLxYx<XL>ZcVahUNC`mR+%_mIh`MYI5e~As64PbfABm74|-u7Ci-vYGoFjRY!D#YG$s5LXpjWAnigTMs8i4j!S0y!F*{%nDA(7LWtT9eDmOnycKw#Dnb2ApOrv0_K{OmOrx_nh)HsImKVNuxx1;O*U6tCgq(mzjY87!q3#+k86MX8vwmRVA>+1XbZi@RNw=PKvM2z-e7W6wbgRUsoLrd|tQHu%l@msQPso4!ICagAv)O}!3!xIIb3vTLuu{GzH|H1G-UTf>0S6*fB}#Bh7MX-I(QR7YtYy8-pi;CPyig>P&2~}^SlI`gEaWxymCwU0pUfu`@r&Q;a-@fQJZ%~vO$K2IzLbW}(+wBypyU&Ir6FQb-Tok?OWQJpJ$=1$YV;}K>~rP=ZS;JO+l98_sO!XrNe}N6s$2*Ltga~q*1lCDrhpgjyvgpcs(`o-XanSWptgYxJev^AV{;8(wP|BQDNnDLY5p8|+rH^WQbkmpLjia3-JPL^vZT9&fQLQEw<JmW5G_nIP$h@Fv>He7)n!|Gt9N|kK1=IwqRiaXI~uQXlU6Ko#BtLbp%Xf5<m@IbO6Fyu5n!K;b|EY^2T;OvS@V(F=F$N98N-bmx5H6bkv7K>Qp{T*;#}*wlFttkHZhYPNb$CzwrJZXU(&h%$AymMhmOFZ97X?<KCSL^Yn2da&Y9K_=K(Bq1d3(lKS$7RXw(J}iVzMgM(sdE9?+64tLj1W8`i~t``V4buZBh!O*|B!md`m_zTqn0$cmwZ>SaWBZ`vvOB}qhtnYJz-;A>x@%*_MI13v^8j+E{lA$0IxWC|sW9hoKc|EDv4+({>e@5PqS@87=u$kLyE<%IIxe@5BPPg^qe=lR+~C)}n@+s#McgzcjH<Nn@$DdpUj^6|$$lvBRfFGA^)<N2sQ|HbI9HPUgr2M*it9YqfnjQn|={jZ;Ukot68GirwvAwi!*r*FPL`luwMgz?{VezRo-U9MWUTA^tp)kEZ&7Sa~d7UDdb$5hD(ZK}re`ua#kdXYFu7*9N{v+lB}uZEzUYqi7UBMMn?l#}Utc|{eW4is0|+cq1Grd^?okTj98yUfEQ6cUN5W`Q1Ps_Ic)HA*<2dz$9XWsknRwTAEx_S)1MluRUy`I}H+leb7yi9{kz)j&R}e@|7KuTpKbwY!(>s)DAYplj-#H}~n3)s(bagOw!|wYIJ7=-|X{vm0xrectO+ZIs73W3;wv6tmVrMN4|^m{=3hWJ=vKP5iMZn$<)NMrB+@T){=%jDC^}J~uIp`WVdts~Zwi?1*^;0RqJJY5prc8+}v|dsPt3l;5-V6P;u)W)IiJaz7Xtup`&E<ilFKZgSG1n@o(kgc%d7+ElmV^tQWNyS*-HzH2Ey-!<iXB-*zcWjDg2osq#H_j)xazmEKS#9P*SUzjmQ?-WOk5Oqw>A(AvI&}vYYhpX*>qS&k05{-s~(Wr`=fTnA#gSE`6u$DE*jw;ybKeEjii;pEw5W4M{prTgPj_v+%P0Urq71XX)wOWO&P>h?+W>TAtR~pJ<Nm)~^mLg+oTg)y6!#l!Adr9mp?(B2kt~+(onasozX_<@0B(ovW^m6Uaa>rHc@v)-~59@<M8DUr*u1jPs$coa*i857plM;Q>toV}(3P;m4ZDXpMOIj$jf%(8-Y6#2-BVjNY=98pjq}df|G_6??AFa8q2HU<~NsZdv2SREZjnU+x!D^+okufZerO~wO-Do~_Vz!`<=aI-ny|h}@oTgQ*M}zHLMio`&vDIT)6NxgW3hL<aETfEj8qKeDSzk0~DR<=nGs0jPLm)d*Q*FuX*0CCV&f3<21IMl!4c2_6)?PoG{oE3tFrG{{=6(_yC!$Hx?VO}uPkZ{r{hc*o)_m;WNlEj_5^rnQeLAnYK}aXDG71yQ36=P@3Xt3W_tCW_VV78KEcvm7YSu)_p0Oi8IB^);O&nt}KA4qmO;mJMoD$g5YOO)*=W@GNP1er{Wv!?ZDJDt?#u}ZL`q}<EQqhV=_746}sCTvNxKSqc?p4vfIDcJA8k~}5$!ASfzmkR^9HmoW)-WJ%|84c{Uxrkp5&oy>az@Lcz3<P3-A@99ulK#J5QDRgB=l|g`rqYJD%Y)r?{7I)4iwS^QU(cw)IpLY3?SQYKl(!7;B2g_STz~p(w#5gHM7@}wam(H%_2@mr!~uTb~71_DU;E##+b1Sn_(xo3Ku-!_@KEEXfN0e7cfYWcqku6pqQYLkdP3uA10oh?{ihS00g1cCdSlXOPHtkgySCU*=};Tu{CNhWK)rvstM*k2cN41LN}4LZESv&?jUvdkB+Kd!}`u6(m4#jfNi}vRgnyLRg5!IkBLc4k!EE~QgxAJ^d!SwIIyUb3^>({${?+V2vM!6s*E=I)N@nI>1v2-f$>Ddgs#=}p{Ve=kQTKz#T12dH?fJjEDB2YO-*Yl?Oko75687qu8xccHC@Mcmb7}ZAT?DNv8@Z(oT@6-Ft}wl>U3FgF50U`eQISp77RKS!-BV~jd>f~W&*Nvn+yiU5+N<WwV%`NhkDezs%v%CjtGu}R5u+CVu3+Jdy9dA!7fxw&|zF6WShgI!=4@AwWn{V+u!g9fA+=)sWa#m=+tx7e~?Uy^YLr6<!BpNA$8QF{-GfmHPWdS|4$R=99V$(Nb0A0*wJ42)aJ57ul5>^qCfferF8Vo$FgZ;`rK3Zez75SQ^M%tbKZ|5bae9j_6X%W2lS`TO%So6vLv+&2iu|D9kIk5$)B?~)A=t-=J^caJB{+?_P?BTc28dlspR*c7rY^5`A>Js_+*UTbmGDVBMJQ}gx+%_l^r8P$Wi+5lQ8o0KN*o>qJn|pFhpPtb9gvDE*?V*N>`<j%K*7JCtX-{+WPPz<Kd?TasMDqJ<fK2Nh4DYZ>`Hf!X~tVmv{8Blq&gbvurA;Ts{sgHZVZIz}U@TUATk-3OE%m35VffqgpEn%ht-p!UPWx5jGZ41dkeNkqz5RtuB(T4lL?!rUu!o`4h8bIF}>Af(X=6=*qzZ2N!Kh$FXQ@!ny5KQjZek*^z3D-p?_X=g<2=IC<o+x}OfheXr+yYk5a9^zt+OSSY_KKMnage!O&q?>l;rQIBx+@L4}0gzr)3u3ybiMjfYH2n6yMRsq9<amM)U%rA0FuD9n%K7Af*L+IX5Z-3`KY6$nqIiqYyKelXt4yW9HPMhHac{V1M3!TpAxbQ`e?H@h*JLP^jW2F6FY>rcUf0{b)zsYm^@$=)zGDZpM^#2Io`#WCT;k$geP2FMq=|7)i&q<l3OJ_+z0U}XHVjT;P1iSiJB}}OX=fs8%M1w?gM_|$@5))5BX9PvFgnxuT3ZF0C1jH~xS*U=u3oZHZcw;%RVl9m(Q=yYJy3V9deNE!9Od97VIF3vA`aex=wPQ0H4lF>hiaN(<MXy?iW%&P6<0++yC&XPe2Xu&#B1jl`082mwPLLEJalqT6nt%o%2Y5i}x_H3ca6b6x(X~s4c~Cw3^O+Q6A&l$>H~?t?c<-P!o>a41w5Evl-~n@2Dz<?HYKXIIL24X2ZP5^kPM1MBvzE9F)-*H=$F6j>N(H9CKtTqH3OWS9dGO)zXYh+QqTm7x7g&fy7NVg73AMYbl?jyTL~s_9S*KGK(nvy~3ZwyP>ZC(xsz4bU8IjOV5z|9&5cYd4X|w-)Qp5Mo?5*viZ>3w1E;UNqgWJ%p=>p169|hX(+~QLjTa&Y+^*m7+uypBh(q?LLlTcD{er#D=7N3mW8Z$;bBz4_2YSr+l)#Gw8){(N+M0u81jq;eyfyM5=p4~KBM&v)rOz5JZNi;|S44{CvqXO)HxJWDj1X2K8;|Z6=e4t3X*<e}VuxMyDGP_~fAniuwBY|Y$SWyH<(6Q0L2sk9bv$<$AOO8zlB)Tq<F&U4mg4t*)RH%@F#q+^}xk4Ql&6VLpYiN+!ST-iWTo^nX3l><=fkLzF3p!Wmb5ZZ-WV{8I45br77*LQv0tUn3(Ew$xi&N>yYzS>2zyKr!Tr8Z<1Q$45G?~9Jn+%0hxq!i`XjI;YXM+38xnc1@jZh^6pbKa-;j`Pnf|t=`D1h&QLxu>Oh)cA&Ji6fl@_aIw%VVK}#uKW%4;>o{%!MPf>0GElA!QID{n}_OWWXRnnxODt(GbPQP5JW4U{FFE9?^x-0JGuI*-$pF4aRce(s(pi1vBNyU^W>QPe|iJfu(cNAj(Y!L#T0aSTLCm&!tnbK_SXuaAYVFL><>IE$X>6;6($<d(STx4`&JsrUThPa?*leA$))*CZyIuLYkPEBzDgsi9qr|0oX?eC{0Ua=X>1GK=*5QX#vu|U7n)FZ^cLfhv4c$@Zh=2AK&hC`^DwVhsM~&WBk65|G4qB?D-%HSh*pP-3`LY(mTbgW;UXHXhQBN7z|csZ!G@y!JTr-=icA)^)kPeaJ^~lxAEKkMLI3YvG+gD{U^CpbYm4c?aq)XdujBA_{v#<eu&2ycRGuBJ>Sx1<U-e_Q%VR#A*_?jHm%;JQuDp4A1sv?ne5o_#p#@e1||A@spk6G91KVoV8DAW-)DP2_~87vP{R2P#u();Ma%ARoVx$U1R$gW^X8J6l6?L)9S-$gjC@Zur+hIMk0-moArN?zHf{cf6M7{{4S3$HL1H(Q&$7VmJ^*+7ZiG)auz>WI-|^wb=kGf@5-aTjq@DayMB2auknM%ttge+s^=NP&cww*-M0`|9YE2}n6B@f+blWCuQa4nqwZ++vhqIYBo5!T(T@JUQX>Z{^_oNl6#``aW3b~q2M8|4ImAc6`=;Th*LK>uTPZ5~GwXIw}FfN>sMg<V2Q&a^A7Yh6o3ZqcEy&0r$KR)>S+mqD&+b-j-8WIP6|9Z9zgFqy1XXjK+olLE3h#F!uE2(!rfnvKSsiAk#d#WNfacZirsiHf3RjS$-p;NJ|_2(oaQR`|(Hwm@2M4-t@ob}PgegJ~w?rmD=DhKm+(el|Q(<X~rIa=J_og4?oq9fzas`f3`;_L}FYt+=*gsPcp^xbN02Pv7yvfOIU<B1+6%?dfNuqs5M1v#D`%x5WfskZH$U-tW?uld-dbngpa+sRC$fiAj((f#CY*KW4`NV`S2Z*G(v&Dl|f^YN2%HZzoR8I13phqY}Qj|8VXoK2AoGW+Cku&oc`!xY;&q~&m$!;MXIO;GBiY=eMc7SgA-)IKZw^J&mOZ0l~V)5JcyQZ9^|QELk!$DfoBgKd&hK5QV{GE5Upsw_jTyBXGk(>$KhGDvM#Wp$yqHcdK}x6-*h!a1Y2J14bTNVTbbYg4l-Sc9~h9I9$*dq}yf)Vg(mu`4Kk93R!D&eFNLL{w|iSoj>9s`XgN#4~NRBve&1pge(5b}Acc`MuU_+E7qb$y^lJZB?s+>IAeb<HGnFoU{rMzl>+93}v^8MKXbQquHuX*0WU-<wRB2w#$0X<AFdfoNJf$)Ea%_>cmwZkH<BQo2bc}e3eYR4^o#eWV78@SJSGMYvN3jPPBAK_1NskLY__)qc}ur#lnfhq{GL=8$oSWLt`})WobTE(?S%;WsO#|VUTiL8m2L&s_9zoh`G(L)6}Ueaq5Tz@rhX`1}S4Ej*5m2HC3#JfK#=p(p3|#)YK8!u`3kxO<mS1yR}_d^Ek}1wwcWZ^ZcgswS0aGBhN{_<wr^(r0?@*)AcZ;jNa|=#W^XB%^tg-OGJ+FKf+l?=!y6JBL4k+4JDp`0!A30gpYU{g21(`l<;x8&03YsR+EKmo$5NfsiRH1D#pUOj*Z3C*vlBDblG%ze^h3G4nWudy3>CY{&X$p+z^3*2I)7>H)VVnWe4^>jV}F7meINFe*37$=!`qIOBfwLuWaXhztTczh;s<r(Fbdz*X*+WssD4g!4_`Q=N$4}ek}iE)a+eXgLdyK<d$Hg*X3O(`D`G8G=YO8QD}(3Ktjqu+CVXD)0s2ewF*?ChX+jFTMM#NsN@&<ITHZ@005If030AD6A9$;XgnNdSs3mE^nnPIiw}k9u~JB&A~Fbtq(RD%fdL>8V1NMtz!IR>VyS~md$n+Bzlu4zBgGVTwY$xM4;pM*ctu$#cacm)B*{o&VRaF>r1oTKsEIH{U@%5uC+Kl={#DItj;9vC+fI-%@agS7D$){<lm<hM{1c@v^&RZ-7Ly&2tn1}Q1(oPLFW-{Lp}?vl{0U;@&~#@tn<%{x*;U)zj1Y;yqP4&`WpF5i9UbP{n*JfdCGKlkE@B_9E*F^6D~Ro%7^IfCo{#^?-;aMyGeyhesM#wlDGEVe<D^oQ6n}oW1Az@+;GCkLw{_VEbhRxHaZRLHbZh)QhyA!CUB9bM=0&bzrdlfDtaj`2e<2h}lbV(^rneA6HkhR!b@1)DQw}V$nHi}QCqxU#wr8{%g!9$;V;;CSZsB<7e5n|@=|?6lKrD|#AwbY>5fq{wnC?Zu<ddVd?n!Vo`qavigfi5Tpr-$?;aHzX0#YN1+w<h<Rgs}bO{n)cW_p~AbAok1=z}l%0tHEK0_N&qG1cF#alFj!3RI;ZxOEPlwpQH$E5$Y6>UZ`NSfA^otJmNM+x4e2$kMLfh=?}cKPQ`m%Bk0Er`)ulqI_T-!Ld=MPa5LCBSx$EuIktm-VX+cbP!K*p9MiV=;kEm@S$mPE)4V2`7ABwCR3<94Wp(JuAS89D`*Tm^Z;<<;q2%LMPy1;QA#U}G}{RelUVjPS~)d|iqGWdsNh>0+_*yx2{hPq{039c=KBnPhWAK^@p6b+nH5wk?|mQl7p5oHx5b_tTVSzg=as%lAcX$dYYq6A&Fkl$(`9uP;Ki~h>0I{w3%;h3458iPo<uvP+>3dnw&cXrCLG|VFe{s|zwDmCfWy>UH{^B(7kMk1+h9cA4u72A-T`0`&Q!Rsg$`FyZwal};UsRh+RI9`ypcaiEaV3pPgbW$(=j_%!Fkk5Yv_+<U8dIeW$I;n#z%?e9L)rO^RljtzIjkL>BDlGO6hZs?D3PVq@{h}jUl@u2ilh?!6}uMOCmH^FTL&0)Su~0W<!%W-7S7$r5hapCCDp9GVGq`_3SFrC-*&;ZD%^Fg2q&LwMm2WMN2QBd7P9YMiikR<?2)>HM<+|c}U2Bf<o!=$VUR$XWECWXFM;3lXfAn1~rChh1Oe7xqFxv_(uF^;uLalpf=%Vg6SwhlaOhp)a>eD4zWum`y)YhevOXC=9YEC7^f$)mvfuH_?~uwk7flR>TEBW&L$;rYG8~z)w!bSY7Q^}SDs5XKvEAvHI_x7IJy%~`t-rdi(%*6PHQ9A8EeT@=T6y@@BevL&M!g+Xy7(9uf%@|hUc9xvJDfr#p$ASP(d7fjgaR9X)q5DZRh)0KT{<<3QbkNDwjaNK6bjis+!gH)NrecjAl%>rBr<CzEEXQLG99rl|+|JfxZ9uoXD7X>$hGRKPfz9!~P{M-cE^{M`H>D^j&8!9OPC{{2CD&ne7Q*wx$L>e|&ttp_=4vJ>qv8UdFYQpn(114|E4HFHHsEU(uLh1CX!UI<wMY1QUKv(vilwtv&A!V`avqRh0*D3@_|gdZ<chvo0Mm#mzh&tg)BuWmv2S&eJ77QV05<%5aq_2zDjMM79Tdih#JOCviH;>VO7D@4|%@RqTZbaat9q0yS?`P@;iRDLEo-dk24A-Z`H;W0#@Bh>Q%`CW*=oUUhxNo(Gw1Tsr~2;+zXN>T9!I$*qtHcjH19Y~0vFWHy35W?9;XzGwwRF&ieH^JtB+LR<PMBx;+(%p7QE^Z95axI)>&#T!L9R=Za=wwSitNvuGo{Woj_QroE*-c5g{l*$Vl?jok|&LkbUY+;+aEKGXmg}TdJ;*9pRug+6g{$_QwHDPqVieMwc^UQ-`uP~ivs6*W26fx^0+mDCVDYA>A!BXqQvtsL%>&X^ahRPOGXX83$jhV)LgTt$`wwQaHQ<Rqn>vZvgTX5GDS2tj%*$Q?_#Ia}eYTv@T(I49K-BocOokwTAP;kH@)o0^8tzVRT)SM`pIA45Y_=FG6Tnm?M6$)^*21mlsi7bCzF>onxZmGwtt^G|>Q|9a-){RvHKL;!A#+`{B#LCu7OOw9SQENo^_#a)`swWzKh1aAh9X<)W(gZ)U>vuVn;C&+Ttl?vC&hmw*P5`>C0j?_yA9oIoq18xx*`SS#&Qkyk;XtU7Pl?b{t=G(0J=&w4hEfJidPV{?jT|Z%PTJ#pkdr*Za(>ohW>Ela5rW6&I=9ig3h6!|IVz~C3>2G#47VUN=N|{T$N@tWVG-0g*OpPhf{;ZN^3B~#(od!mVhhTW3RNkKnhlTPvNuUII4v_R0bpPjV22m1WhCFF<@5f2h-e%NG-0+)rw6DBAP26U2aiT2_Qz{k$Z(deE^=860ull_<>5JEep2G`8sh2o2?PN0=i93oOh&=i2#?7@O4QE<b)m|qFOMhh8y%cK9#Kdca5(%JQML<Ln~1>&Od6Zf>L{JE(w<oIxMQzUZMksc8hBs%FWBnqnIr`;{=8#JLK;Im>~_#M{VqV8DhiFtNVpwxr6d;W4%C_}<VXWXrS4Mu;MHlNe8E%XjKU&+U_b|#P|43XNXIOTnn;Sb;?aU&O(3ZLr5Cz7oN0P+WG_5q6ObCjWLP>hsGIe?FIF5Iw3Sdd<+o&cTHI;oQdHV8+DK0Jk#z_sLUV!mGL9v{Uv_^_XuQP0Qm9pc!p=Z&>BlkgxnDBFLSEs!5gyJw_yG$+3yo@{Upy;-<Q5#HPZ_)mS5sM}Pz7q{C?#JpxK17ZI(b;9(mf9a=4OhgPyW|}7~ZNV(y&a1hkK60e(p1amx`S#e2m@i))+gzG5zdB5_d(z)4ST0bG6wYhKv4CRdg#STZyCAAY$O_&3Fg}s6OLttU&ppL$nDLAA^n4oYZwpuI}P!gRrE%y$Ds8*dsKShq#&~UYorO?CAd^LUd=};OO2Udt5=70>_f|$@1(-l1t)0>7PbdGG1a0ggpA7x=7&10SH`nSw@r?=>TEs5NCP`J6Txu(eA~=J#A!-#ubCpP7OeK*qb>+Y<vC%vG^+ziIq6)WGsgVghWKAa!V3N(sp%F7)3@R;$=>Sy~}g#J+sNrQEw*mK1ZC93vFbd1FD})I`Ewy6Z%k7hje1vW8u5e{8u50@2ze{F>rr^aw+%Mw2$m~H@j*0TQ%DAy4ml0<zemr`42ne)7SWirO%D^)+94!$Pgh#eC5;9IL|#2jFo_mc^}1q3CC1rOYDiKYM;<}Os_Yl#`EN9CQypbY6@%fx><O$ir>r;e41CfNv#~hHh(%HOb51}i;*p%XI3*Y$u1hK9gJM!Sa2xHhe2oRpy{+qom-Na->ITJRs+^1QFCerVL`G8661Klz6*e`^86EWEXz6uVfg`(^Y;-dMx`n_J$2o)>dA&c<pJlPSqT~7+LwnI^`6Ry<|N7@qv8pyw&l!5xY3!<+ImBRgE8XmCfO>ZA}T*Ok}~}FZM4w;#s=F-!TL1${NW5r58HY6k7sm67pVEpLVY^$K>S(-tD->hdCMTQNbm2BDH3Qlk2R(s?p-eS>no_qR^gO#eOTneA%=A|A4+uWMzvG`B!BTJ2iEWn7pIczS#kiyAO~)CZxkq4=&hpv4DzY^xyEFy+*t=`r6?;zG@ragPBG?Tc@tBYSO9!K+961&SEzm33XvtvUoHPJHhHCDMPx?=e3w%alQ=}g@n6!5b2SlvmSeDr5O@3Tm@<o1ga#JcopOLwx?rFiA{gs@GSWnlE-1d8H-^`9NMjh>dz9H;;N=#iZ6E-XQmw^Ug{Ou9b#_{Y0bkab>F!Oy%YvU&95;Q^`!-1;VbT|~Rc+1IFL9YNW7ENf(2$FY1dC^TQUxs;fYV4!v?zN3zgR?!bcuYP02;Ss`(Z{X$q_L=H8}ooSX!##U=EWDMiHeI?R;KSUQJ+0nU+mS!JET&AJ=qczE`JJ0dghy<C~od$GVe@?%}Mr<i+-+_{PV+S=}JFW@*)-wvUUU>Y57uO8(A8KZgy=I|5GMCG^pp`~f3_ah}?C8fqG=%+@hkinTBBC>Gf_YOAUB@|PWLhs@fYdP1Qy%T#_mQ;xM)lQsq5R7<gxFKM1x_u9cYf>Fei3&gQVxcYW)jEv(VD-ZG=y08K%A+5WL5$Zm37zusH4vt$x&8%4NpbAYhOFc+-hvZ~%g6if0&TY6JV!uKu@&`ey0CPf+XWcrhbN-q+o}@9JZ=&_*AiMN&7y-;QIjEZP${SX5&a|<Fld2mt_{K?V4+LZ9{9Q9ua@fz{Efh<G+2tYZpnVq{hg46tf4ag_Bm`4{F#S&IP|9IBfELFKZ4y7(b=jrD!2Jzo1g*jMbuikr5GBXhH92OL_VtYL1S_kjxbw4LSQ^P6;FAzz;p83xd90#<T+)P{BEX&*5w|%2d+8GjO4m4Enh&3{owKIDe6AI$@%fQ_W)ncR?i=<Vg<2tQK{6}4+6XxdGDBNcdnwMUH~)peFm1PDXJD*uLO!y4vDJ=U0ExY}e1BNqlnXKdB|K_!gUHr@)HdCE=lay!`OMrn^u8o$tX9W$qbSJdiw7HrRxP(OHIQwq7THPtDCe$Pb59mRtZ60Ms)_e~5VWH>?2<YSoEf8$kvwU0pk<(wQqigm_X5k2e#q3y2Q%&6)hw@Mbi)kgZZ9u;s25?cSg6{eE<XVl^`23A=;9&o`vuBqU6$8#*g-a<Ovo{3K_-J!xbBpgPQKaV;9Ccv!TS4x<^s_2KWW`9|3f25X|VF~7t;~PNVmE3BXQpNaPd>D{d|T#HY5o!d3oQVqR+&A{X9;-CCZ#M5LXtEmHNx7Kmg#N2vMq(l4=dfxiF~=JGwX=S}KKyW}yo8%fOp{KJ94M(ROO=Fp+LvF~rzdO8L~}Gj)=0&ltpcCbaiznPuL0Kz738)l0cIj2S2~gR}_w%Sk9r*RKU3STm;b(*QM>7;VT>9r;#KYNdU$^a3KM(BuDQZ>{@xBd*nY*9nr~5hBIY{p8e%?Q)yX2RzJ>4s!eb3o8!6`a0_EEPtS`@*X1IP7;?!fJZLCg$rbW=n-=SLIfb_QoDyuKV_R3*exTPQ<!acSGG&`5}WYuZr0_+6<r`-X3aphgZU9eFPB+XH98m7q%F)Q$1FVx*;SUt`+(+51n_<~C+CTq&_cE4IDlX3r5zonF1B+W&2M=?wo4-@Od2bnrL_k>`%axp=_>oMOEh8G7KZYTuew1-Zn2SCwqRZbv&9@Vt!up|hEV#gAJ?F%#M+3ueaa*7ede(hG@TeYXi8CV8-4%^)``L`69z=q!pERlDpzKQ*n{zlw$e|8D@AI$tdONP`JSwMNWf^RoTz?MtA}&J_HTp7h$+}X-#S|4HG>poog@%d$OvOru&nQFJX@uPb5;f$wS?rU<l(#p6ba{X2KNN*^gpI`ysqYatwyVxK74d{z7nP9>!Hb1{x~mF@UcTX;i0>ZJwNF|7q~l(#qs1=(2gU`RDwf4X2VI87=?yjXJdul_;guh*?n<KS3ZuVh0rP%PV1hT$Jr}$lFUs$jEW^s(VrO6B^uSUM^wqT88GL|iQU{nQewy*-|NsOSb-Q+nRZfKuACMAyCwG6yRd@-8S!p|+e1USb+siQZHF{C>L}m{cdDUA9A*<mT#;L&cYBJ3l#u;-=}s+B0vHXcwTR>GS+X!Z!03j`#4yx0o9{JH1k@yG@?VF`_&zij|E5s|w*<TF1rZIbUKOxo4#sTzmL}U*bCTKB+0I*M23`VTwo#=(QV=a(E$?t!1tz=4c1h>#+9Ck)>f!{1rMDBUI4}HeBaberU_f@5fSFNh4dMw#Kw+89&>eJI3BTnc4NYkyv+N<$RCrBzE~==BU8+4Vm{%*Q$=ZCqDvRcOnxB=L1%n_q@Owf@b;1j0eXm^nd&cw*?kx07ESfpXJSI4_1nC3nDL?M?7~{xXYybn>2NR*iaAU)=MKE8~c)7j1MfbzVZ;6Qk68{P@k)84;M2p7wGL`7io0|L1W!VWFLy#!Y>Tdal%aq+*YDE;S<*Ao{w$?IU!fV`S1fWxO3T=9Rg9;84-l>vpcOYEOD1y-m<gn=XfLe6}1I5bkPa@>%9X7pql}bQ}>}&_9#%JauZUpHs?f<NB`5?hHBW56fovKfM(M#C{lt`Ss43WL1vSF{7s~k}9gd6dvhpj#Z|B11L{X<s|WSG9zJ$sWxLNH6Be}7AQjqEZq^I#%b7$)RB^e&a{k69xZ*S6aXa2IEMuxis<y4VB6PW_G*Fj<2#R3amXu6HX+qzAG>!x`n-ge4-4Hk>1=?#HZCMKRZt%8`>QC>3^WBlKj8-Gs8(0Ywf4@1K4+MDK@=@I@U%GNUAxtuLyOc8nHM#4mLP;@=!%iYe%6^ByAEKs0vXwlhRyu^65diy20snhRV_AlM4cGy`vRbC`*q@bs0;#+ZU;K^ZSjX0I}FoU4-c?F#JINCTU+iFVmF7<ep<^6cd0EAZmb>fw{U2z6iO#6wtr_V7^dA5hN?VbyS<R^8&8$l6y4@|XeS2PY_jK0zX_yXO`)*XshapTbleb-7=oa2LOWPp7IEMy8s^>JVRy;US&rk7wCF`h7doK^^gRRkRW#0;tOf23VV8DLRj=(!;SJqzRLd;fe3F5iC}ZbTCLljuIK9gG3o{teBntVN1CI@9;Mr;GP^*0V5A=x195gc%L9-cGFh?i4B&PRo0!IsrKF~=RaO-0c=|mOqlxXi&#N3g($MDU@5H*258^zie6)(!i?mkFM<{Nu~tVL7+=jqUs7BRfeMkyt|taob&ugBP<?yn@<G0v7I}T$J=_(%W~6su+kn!R{6LNG4I!16i{5X7280|><Y^gjScpkXJBY<ObxU2SmcEfqJLjT7mb{#bfOw%`J8r-^Z~_UV_;1MwB|?>ik9l~mDjm$iIrLczwU4HCB*y3te1Hl>Y->YZGZ)zc(dW&;L&Ly?ic2ERJUF)&n=;T@?xF81k*20Rc-2eQ7JuS1r<PKZfk6zdLCJUkWC_jTK*by4N-_^0w(iqsr06tufR-H}J=K!{W1m*}&r=^7AhRD<)Yzq<8FJY^^Y2b^Iqflv!kh3$27a=C-VS6%Tu)?&tahtY(U^47|AHKfh{1^B;RlZls~yAD1FD=2DRFp5Ku_3nWxARhjH~q=ata;n<WNK#ZzjD0Cn6Q|WmOk~+5^$Zj;vu2XsNcP)^j^M-T?EHqNXV!rKu9DS;7!&tNS>Fk~6JZft~clV|7cCT?0t~2C|GWjCqX1APS?JC`o*ScRA&gx{ZS&sjQZz#983|eR;NTAz^sowqaJ=AQDR^#GI1nsc%%;r*4ejFugd1&+x6_ij%79`OQrE`fQfK&&a%uIpg~2oy@xCIGG{^E%k3AfAkj@t)B6NHnRApl&>X+gcXt=k7d`;;`XUsTdhPtjiP>8x^qPl`-s*1UMu;}ks3H^V*=Z=)ohDYF><$bcStgZfcLJVwIHf**U*0=m&RW7w6X4ub&To#xg`9mWtj3=A!E$F^qE4Q{uB-Bn0*mz4w8>m6|<A;=sm`yBLOPfX*qzJf#Q9ohDOb26QB$Xw3kuztM}&ui<KhN5R#xqhJxvyJY6_?e4}`kVKXs*jAJ&ypKqPK1PW#yMTNzt^qtd$lh$RlC(8==@p|1Dt`sv>q?xgnDsty&SCz20_<ywa8nH+UbT4;TEmD-N4=r<}fll`E1E8sVObgR^3Y9g62p(9E7i=>Y(mM2Yd+~I@=P<&#2fix7TZ)0^XU$Zap<G<coE43CBZTPj@(7_gdmJZ55jR{OA_j<vc?y=7-lOm*56>l91$FubohsI`#g<HgkVo5o7XQv}*H#9X4JJS(2skAf@PPpT2J-o0lFQ<?k!BV54hI5^!8QUGMX1raSHIg{uV9RA2Wh_q=Tsj`(<!6WFu<ep)W?_kq*yAOh#L{p_-dadp9!9Fh$o_sj8H3xQ~!`77fNMXMPO(sksdsz=+n*UIGLfbcqIt>xQu(^$sR4<0V4%rE2)Rml0Ga6A58@BxJY_ZnAeoD0z~P4Ylk+;N`X!TN2$EHB>=KzTk4UnN!VJWW8e}Ll3_F+&b1r97b${D+H?~w;c%>seh~|`Kr_y@$T_eUTwNvOQ5Z*j@jd}=uOgS$F13xK0kbvYMX$*#suqL0&?S;1bd-%S!T&xT5yVI7Q9R#sNP6PjS#L2@9^sqkE#BH{`!yjtd4O1MC{>Y_==&v8sG-Ey)@I>yk#9arl=@T7<YY9Z+@#83S-NKcAJiKFNHY>V2Z0D;Yzj;wHu;I4eP!QfA{U+<q<vJwJbmScU!x}t>*05Z&{!xy$=C9Vx}Ff_T2yR=eZy$sJDAx6ea+GW7-dt;zy!YeS0!AjV=C;0-2i3Nd3fvv#e3GO((H^OYwJT5Nc?cwC+4gJzH+loWMpb&riUQ}Nx!xTyPx<mxNF^BylM)`_<9FJ0{!hJ1ey?=n{{kUu$zfNQMvi8(pvPb4|JIr${ZpEpOs`0hEwFy9nb@*S+b!s3>Fn#o+m%<AVT#XW^zF{SK~OThBOzMP~0o=d%BN&QqLsqW*<TbhM<F~B<S!FbM-Rp<1e*lc3Zz$HK9&PXBM$xndGji={-X?+@mfm@``%58+eKo&6x8v5k5@uyEXx9fq~$s43)#a)>PnEr52k>T5XQF>XSGpKh&!xR2j-lvHk}u(fDT}FYRPvMg<=Ox<>hck&z(r9s3C))y_@$;Q8mNS_C53y~!vC5nQA1V23Ze`JJl17tEPUzMAs#X}A{oYN^!++|rZJv<~?dZ;w2Z5wa!6WZA7L-%z6$%b%x3x#)Tf*^+jz{1YjM39<-BUdk*&{A_Q8!yONgdWH7PDtG42nhW(FOch58f1YR@1@*Eljqdw7w{*25t=4`oOT^?q7R#HN`38HPyICM;;1Zl^*THb2A{6Wm#x!5SE{O$YAEMN3B5jHnyg9Dpl0P|5-f<RG?!5^(1#I48N(&19-Vu?9Y=V#>exgWdWe-t1TE--@`Pj?KzZB*_w5gdc;<%+C$&!WaSEIOU2eM#b)z9JXI^{1lCl`Yyy@Cfp7!>kV^mYH%BKY8am>;d?6sXn{c8>7#oSy_hN|1vwm5LAoW_nhkipY~<qv!e!bN1{+hEuBBZTb@mMVa7=XX4KTvu!9v14`Pe&+MqRy2EG#_>>TW16bY9B?dH&!=lln-g@X_#)O9UcGi*BHa&N-yUP2XLyX_kQ`$P%@#7^VgZZVjKcitxUIs*fXpZz6Z)VdYo!gSH3mp|8!;1b`Lyx&du|Gn@MQ2VxMXP;HN=B~<F0q?Xsp4@^c0YRE1tDl8>I$mQBNIAiBmGb@%7u@|Dlg6OefTrC#<yw@NOA+)LX8GAF~ieuwQ-MH1UCph2v_+I&ekJ!T8!Y6L~*BVg`y^`)qm4+D-UM)C{8?`GLMKufr+YsnjsG5WMUtV8`RpCTeYD;TorAOba4ZMQ=Y$5;DCY^M&!Y-AdO5)z6OKLR)nr-KNz;yu(ULyVET_jK7QIqyxbt@)*@}oA>2<n5MU+3;k$NWYh)lm&CU1I1U*VfHjLurX8SMNJ(U*<L<Hx%HAtKzC%^s{;TxOa{RM+q4-d8l{`JB<Lbf7DE=LdT(4yrWh1qGY-PMJ35x6xjgM-Mku_LQP-#&i|W?dtJ{7ANGdLRWP$+C?FQCokgj-UcnJ1tj$<@969@<+-U8<U9lzlgRXmI+9?ahcftWInB)B2A41cI%b3gSnCwOuv`n>y>ATdo-|85v$~RwPG(ule>41d*!T+u6qyU0^btIp9E2@Bf7Ekbq<z%UVelfMfsAKs~c)s-UT8GE*c>~dL*3q8=Pp=w*<_v{8BruDh-<?<wp>Z;#3^&gB>hQLA0c6j8VgDNJenu$EUP30*?kNLbV?Gg#K8JH(EZNb)KS19)>OLN;-i`#=X?4NHTgLC_O#FUKTTLe<+r;r4R+zo|$^gF7=*62So$$0wXV=iRasUY;mwZgbD?_)cPJ<&eC!FI{@iZqERJ90*yzeK`ERq(`jy}mK{1i2>B*GNP553B-NKAW(mwS7(_u4Fix}w;2n$-5cnEuUX~JOY`m51w2_d;Y|Sy1M*7Yk0t#ZFRP1}Uo*@($Ds^UyY=eDwaK)XYk)y9~x*FnO$mH4{iLl2$q_H^clBX2$9UH4MRsH;CAv@4<G80lUN7@?<-}H2n!kn(x{C*XraKlf+1@b6#za#{8WSIPI&<fC?%d$nb(x9G2NYLFNDE{7)m86jVLrf|q**x4hDSc>e5nj?<hNjP*MNSa_3l_+LailC~pcEf}^a2vbbJ<*=PmUK0?jkHXiq|1y!g-ByTx<UMvRZc>ge2$u5V=uE4}0-dy>^Hz6_?qYAJJ*1;v~EP;2dZ=c?-PU<qC6ta<?5K9DTq{T=#D~GMkzi<S0L)eMMv7dzg{CS40N>5QS2}x)7IP+jTF4b=o*On|P0#2_ho09}Pm-<smR4vPUTPtE}{aw6GBgCZk(1Zwi*@!DN&HK*Cmw<Hkf5YBRYWk&W#Wik<@(Lr9UQRhSW?H<A#i5_U3Llf?-CB=1@wuT4f>6R9gsWf~TV3KG~@@+luHJT3(&V=7!(vvn$<V2d2E8NWWPm3R9lW1_}upy$X;MjEF!6z@BTaX$mZylQ=|wZ^c7B4(|z`<|vo#Oh0c`4@tWj`|e|UL;Tk2OVJnIp(bnA30^I5iymM?8!sY|1+tm3vwrD(P^%F;Nv~@n(@08iS$I!itWejHYiX=<B@>%*&~wR(0Vg^MBW6Zn00CMNF0%g2oIz}h!O)zV;(Q2oG7qfbu^Ijv8#3mMHHauw%07i=35E1D*oKM0+e%02>}s}M)XWkeVKGI<14eK4hwJAIfGSsE2fi7H053r&bhMT8S{m$f%oe($R~u!Pk+pEsq`?PLoJH2x<rU(yA;X(A+r+Hsca@~sHR^2fa|fiVHiwT4nYVyWoQVL?Bi$L(Jmfwp#K*;JhRF7WCqjeh_DX;M(uGE#r>E)-Yg48`dwWjhDU2t+*j)bG;4PZNoni4x?{}r;M~9VE;X`rBLmG$GZEPHbg|VB)V9M4QE#d)-=*^l0}+GeD(WL11$2mlw^yDPYFyA_KH<*T$B~_c{bjhQ9{>_#B(4(|f@6idxln;k5}?%t=R_Wvjf4+u0M+XeYzP1gL``1rqX9~|!PxB<U58ax<gWiFe>ZZ~gthrG@H}6oOw}`Ru!O*AMQ_;T7jM}#3Uz>Ph66Q5D*nwQT}MOIRgY5*RIq|+%@mrivMk4PQv?!6F~I8Z-^c|SK{iunW52Nf&5Adg^92MJsE6E0(2q92Z~DE5j?UZ*hxa$k!u!n4`mBsR#U$SpMu5?ObUR7*PgNme%=r}YE$Tdx4)E9{bdR#~GHwfIAv9pn>c0h;{bBKKuGb@uWB+f2nXvYUi2<-8rVU>IuI!j6)zb0)8ts-Y&2X{H6|wOuF%ocRMI1cPBOS%TiJ{;H4{9{s3gMOweGW>wFE8EoK>NtqIv5dUQ^N<UhEn8EUQWgBl%bbgy`=V%RN+#wVTiS3o?0{15rQddp(Jr+6fB6y1k8Yt!h??Z7xxt4bCq?LP9#U7l+*(XbD{b@A%sX9*S=cfU0Iz4#$lP*XD)(gbr)2jwd$DIk@YVB38{9;B0;4wc%rC&EengFX0F_k6~7zSV!hxhx3dy8WnbN4_hZEzkAc;K^JEzO{w>6gW9rqb(hA^$7&gj=g%6=uNT2711CeJ-I@W2<Vh-XR?YQS*v?!@c(c%*Zj3i97NOGOQ9DAI^K$FvNVe?P&nvKJLP)^X}xyLE5Lb;x>L76T{X{f<mU@}i*Svlhv30XvV$L1<58f|<|SL$F9LWyXj7nQ%}5uANt@w(&t|NiApqj^7)V?5p>3XmDj>4r6!_SB@sPTM4}q!Ka&rn|0q@uz6!<v5Pb@pCJrkt~Ct{k+BtPF|LEfIIJ=3=9K9v8Qkvx2=FeJFhl=C5P2KrUD5$ApDp&x(NJxp~Z)ii72f(Ti%Ez3~7iY&l0|#lz*etLlJo8j#wC0yh80%OLl!SyKn(jtZ#WRT|z>4jd&F)aW*^ya_TSgNw<W%sf<lYd%$`?X)Ld-Q-pO_v}G5Yd1S_jqR;BHGMJrd;&%-$_{uS_U%`9=nr<Mf<4=SoG={Qcv&@>AGB~W$1j#tPktkE1*wid6O=`U>dzac>AA*R&s$wsZhN~8<Mscfd-(yGvDQsm<N!kT;3GyT4O+rC$KogV>nqAa|>FR5Qub5pzy|4wVl7l{b1jq}vWrv<DVVLoFBo*$K!7*8qMWq0VODDA!)0f{AFudvdbsoDyd=Uwyke~^s4Gs83gx;gv+QBwJT`Hnu!cbu8>7m7LrP0^3=9In)-|>ZL{0$FjKUWF(+FF8s%5M?<+@q$IEx$0YuA=kCL!@c^#BUu_atgs5;-;-D3&An4_rH$)W>7g$hWANgnh#XdJ!x8u&X$A$wH5@GZ=RN}ZO2Or8vvQ|+)L8-1|gp)aHOwGwhxBtL3zfhZ|^!jAQ~`4r0<+niJ}&7IUxO1q*}YC`;gkp(m-qJ00o6=h66&qO9tPrhL(__)kl0xe`q@;Vz6)4BLLE}tQ=tQ&;{^Gb(_CLr*CVv!`BDl%oy-S8+oA!D@}q)UrdYc=8SNHeGPRxfngtt2BEHOICKaGX3?z4PWLqB=h$NG#;KyF5|7@%)jo58xy{j-d~;pwfUhw0LIXb(ers+u5I=c32?M?n=9wB-C`M`<JjI!bCRcG-U&adoV95_p(~CBCZ!O^5c%rq}f<07d@lh&_cw;zAn=BE$o}?M#+cruCH@U7QR*>2qJ(M?3z;DJA1MucKs>p|2YU32ZnBM88m95}sI_{Y-k|;>^E(8vdQNxWO;JTQECJ94MflK0k+7}4r_km^qi%m%1E`pVv9%{FMO2#4MsR*poZtJc#M)?)HrNWOUPuQkGV9nZy^aE67iu+Z-7F@Cc7`XBFs)>N1pn@emc&GE+G$GP*={g5z094sWEVLJC1-tBi*X{SKya|nZfvlQ%rxeGdRmeLrnLg@z=aOz_ti!0btzkhe5l#oytcS>I8B_<PHyZIjedJ^=l)SuM5Q5$ZRo$040d5(%KMf|Sx7nn~S4l6%BSq^`wrk>sSdD3lQRgQPmPujk0!Ueyw95&evmS}Aluse92>#T*uW?rZ_dMzW`vTlVb?{%t?<{4}8VrZw@W~@cTVivn!O18Os`-Vf``q>I*I|RA*-T`DSnAm$YT6(p20S&)R+<deVK?Qt9oSOrxc4{b4|7$U2>5I*mKuE)#C*)y311FPXpj}B*%p~Y*PVPWDh!|Og`8e|RKC+Nz)ZhLqkd~eU6y=^gw+C|B?3xR_Hj7@c-09*4~LrX_>!aeg8k+fQ@4fJ1lsV|fGJV1Fy3}PRqLJ|n)(Zn<x!-#6yMZ*;UWiAByl!g^?9JOLxq(<(GZwu#}23&&(^!n&B~~=7R3RpYStB)?tpjPw<r{YGd_j-#Nc<3n(F*t5&(h*fYj4iDHlMg#!HtZIGCnp+dSZ_!(SjpYc{=aV&Ivh_L_~ZV2+ZjkF5`Ak5L!zfG+JMdFr%eKBiHUX9q!3DOmItHYr%*I5-NX>lW?hgr_T;6eXaEks5U~x0_>WtJ-M*4wcz)fbI-KJ=qd(l;}&$NP7YgbEEMsodnD_KOL@=-g?hWhJIvx;*OjG!}#FF=O!lNzUL-Z^n&ZNEVZ)YttwCIwlEo<%&qh{3MGO2EhtUNk;GitN@5-D@zn%+kQbgN5`J2%)$z|uV9G6k5J+%<JuQRy_246_?S~+~wrkvraKN^qiP&WJNp*_e>U`95x{h&aATlnI)j)^R`6jwqDx?l7-*B=)6dmxH0dTcYn*$u8YP~pDlBIOb<?xfYW&`dDE9Zqg!Brdccb^wd(W_i`9eCiQ<Y1#aT`cRWg+q;cCe8#&S4TdsQptV%r2pDPW!j>BZeWWzZRp2O0HMwuWqp})ZMYOEsTL%g_+@Fx=xC83UddasO!l6g7H5Dh?qDuw)d=V+Nll5oLzse8M@HNlhRZXyk^)3U1#X5AXM}PhVBUuCQI_g|Y_h~G>j$Ud1XjzF1_(i@6|0PtQ)|5<knBT%iIi+6=h1UygnhfGg|Q5J#6&TW^1#78pVaJZQyAtq)<+{K=aGw3<LRp*%%Lg+0{j>)5+tYEoJNot@fW{s#o==;?3G)65!fY~7%UuN8%b<l-X7q=;0yH%3u>cL^mJVqYU?vdH7`ToDtLhtPUta!rEL-+HWstO%8@WZ9wi}!WV^!<kZXW1o!!xgoLMu-Fda4gS5-gZ9m^2heIICBg-38yeS#k5t(AoWhKwpv2<f(F4RzF4MavHxMJAS@*w$l-=CfSRF6dR=l}#&kCLiiBItdM#ZWWcZd`4iR5lzXnWz!hI1n6(vF^VI#GixnGMN9qU=(<U_2RHwO(X+y|>S_vB2WU{jJ)9<YyfUPd2))vMVn-qw8lG9@(r{9WkRHN@!IB`?<BA;CoDOJW_1LUxc>1k)coCJT&jZI6iyKsFB*>@nlrR=nrRB-R|7aMEIOMC@$yE+;$6?rK(|ReS3%LTpNSbkMc<9c|P3ZSmb^u%0L{t&kgQk1Sd+#%4M^0es0TCQRT97KSh>%s!)KJ47$un{m9BoLFW(B(j;*?l@A8qfDAo48XL@-3;cy04(m=o$@_>?SpI0A_!?DH*%la~8HMlo|4!0Sa!8;Z7uXqg7Ix;lC$MbJkf;a5mSr}dNrWOGeVlWYcO?j%q3&c}h&pdfG`w7<n%Lj)pG@^Or4&YcD6INx`iCie;C9cZVdz|#5bxe^`uULGarei5{wcOuOdQ&7+z!{|9Z=)7p1A&6AgJtw);M8}n*ivz(6_c_R{pwDtzLxWc{AJ+ZKZ?HXt+IR)=Is^an$VH9nA6Q^+r@pe*-OwK&5-i~u3AZ*KHGFVqGEJVtt7_dM(wfQ*&jJTogL>06wqh-4x@-;(=CDvR;B(MuBd&4K|Eicv)MUUBt&rh$#5ox}&5hSHh&68y%ezr{5vpVJ;mILWlBqyc(0|T7@3Wvk9Wb+?te|LAml7%p)efYqGQy{uV~VJyzz{rqOwqK=b87IQ)J=_i@s)I+<8Z7e?q57A0D9KVgzz)jf0LjQ$2?-LIDWmuckzb`d@M=Q(&@Socr6Er@N*{_arS5KPq~Stu;L|=twgZWVuDd`fMF;Q^|<Wp<=_XBIm}G2yEyS?ZOpTOG&bRbFN*bqk`G0iLE=#NfY|!vD&s}T_a1tE@8ks7E&B46#1iYVNY!2VSy9KCO4sH(gsCe&^Kf<KlWuSxWHuy+Yqm@WgfY>L1xJ(KDh%cx(6%K<K35AR_pH<D6b=SzK2=({dxI)jK|6p4!z!xK?D<)-!vy0h-kY)Nyw)Q`=8^M_=wO>*vPHbOhTa(Bb<*|^F(_j@LBt8Eeti>Z6Z#r}%G(XQZ$!>uu+%uXy3?GB)SMpUT-!MB`MMJE_se?__-};*yL34QM!z!3d#<ftiG9zah{<2=Pf_Y9CRt1qN`wL{@Jo1(GH7Lh1%wsRcGAMI8Gv%Txh28&IA#zJAq4cnvTQD(Li5l?9TB?3Zly7BNcq*@Y8K-{tB<3e8eNYF+=;;#J17T_k8;Q^BilOWPG<Ffi@bNw!mgK4L~O~}`gn-3yxua{GkTgm5RlPO@`<SdHxM0a{<AUDCXYnU705+Z-H~q9xJw{_$Dq!5eL5C{f6y7HT};81{1jnK=LIV0hGD;?%$gnDjcL!U0cePEE0_Fpq1=h!b+*_LJLQ7-iZ1`wA6u>>sx8;QKg`jlJ|p-)D4xnVbCv$^rhBS?Oyez8epYn7VYAsFMml#1*qG;{gm%mos{+Vu0-BMWHXgB<sZ+BUDj%r-MgJ)GX#sNUP9H{%Lt?(g%ofo2hf2+OQ)CQ{<A!ZpLHKQ4M#d03jD`4ARxsjIf;qp){tTSnMw5)Io~6uo4Tr1vtslMVU#`_-Mk=XM;67%47QMtd2*hVNtkDDFzp&LmA?o?lA+5Odsmq1c;MXFEWi)vP;_7;KABs5ZXFgIDuN{*0g2xzl^ee8}bhrm6`2-O%7aNZ~j75(MGW>vn2sAHP<G)wVw84~VlgbA}fJ`x2p#O^c%pBx5q})M?+~`{s7XvpUMXjy-e30>${J9#0mNFA6p~LjNak@sJ(Xggs3T=S8Z9y+HgjO}yy8qsn4Gf$KBw}Ly`G8LB+q*6}_;U<{J$#1f)-4PL&;&wricCcWkgU`q-oWfIn`)?vIl6SdwFcqJN03p{809^SD(jUE+$wf1UTYMfF_}4-bEEjB3U4m=2XbL*9P?OBWq>h7ylbJqC#PJl(C|^D=%d_{p${<kFolSQjh0lY08)6&&g~=zxQb9jk;`LB036=}c2q(T)JFZfTw9;wp=vbY&9iupW*D$0n0`dQ@|O@tZJrFcj?g0E({bM&;z7vavj8O4G8BMJW*b)-e3+Qm*3n>h%<BDVV(6We&w0TB4Ree*=C^VY=4Ce$bKP7!^coo?V#6Yhv)9nNRmu6iRmG1Y&s@}B92&J+?ycT?n>sRJJB1G)fgXiOAO<yp?QF`nR#wvrh!nELPC5d&f?r!N!7{`Px<RA1xFSb!xlYQ(uv^qcUX)n~EQdu4A-_(I*?4*OG>`7oK0MDG9c+_d@zpT*3)QHkbVriNJ{9<p@6mB>S2NPuBMGW_OxHtl-5-)RAXEh$xYqPeWI_?tZCOuPx@s1@Ve!OT$!Sq!Uhr)T+KCsj=na~i>}eB+*52AH+2U6$^naRp0FRixhfLcW@xms-hUH}MJ^IAVT*c<x@Bd+>zo-KOgsS-KM_^Myz<?crj&WG2G6@E#rh;5ab4TM1Y~b^@3L%axpK3OOzeqe@!1I~>wU|^T7YuJO+{ljCX?6&;C@t1W5@0NQY|`bh_Cn5xc1q8U;V*(86Jlx=D*AL#5YRxpcnYDI(JA@o(DxY-hT&zl!w{ny<9ztGsvA~n>yop1%hpjnTjB1)U+7;6R)+$g#<qqSs78t76b-HKZlF;vdyn&aRY+N*0Wg2{=uEML4v~V6l<F4lASE-rtjFug_B4{{`XjsYy-l522-nLEJN!{5L<+#*ML=N_U3rd3smHXPN3)OMQN$~U#CvXlWZ@v8uH}a)^oO?eVsR4*oIP}blu_7rLXkKOmB>DG2{Y+0B=57>TX~MtM$JI;AF2dg9>KuG%IX?MAXd}jo%CD&$)L50HH<Gq6f8gt5^pc`4$-v_cq`5GRLD_-3&Ms^S7J~K>f<SnE5=t#lu3t!a~3Bzda+Hjm|P<D=6!NQ5Mh!p%L)V%s)5XkKn!%V!)+@3AuCxzddAyALnlW((YNZw&M^tqnnK+axQ)MjNyX_5K~WONJx!4yJZfq4@OLzmww@t`>a+s$;4DEQf0`Ud;~qqrXU>3)XjVnI8@c1X&>lucUa@8*({y@he#v=8CH-#YO6ARWUvw+shm|1$80C%par`+uIif@y3W(<9Z#e@r{s0qX3(xeT<_0Ve@_m8;5jV6^ge*b(J=vH*f|PzJvD$i7^IQ`+Of|^{d93D=3OzFyTG3)-_L7BdN;3>%9Hg(wn<SC+w%AG!=SMsxOn;<CN0aO1pd0LKXD>Yp<uG>GgRdP#Vq?Vl?gb|j=2%m65D+6F0C1#(bQ+vcJwoI5V@N#pY0MKu_~qp4ZoX=LQXi$lIixBCY%;{@N|OEEf!Go%-UqjEPl)P!T|BhXfF_y$4~-<Gvwd|xDo;)aXz}7N`Xd7eHY)hKfZexC)(0)SucLqalrALVzQyiv3E(ViQmk{0qLf+J<d$Bvz{E^VFr7Et5809<O8xZ<6#~W`0zo^RwHn-oM0<?nu)J8=&+7_OK?uw7N{sl<2<Vj0qXR9#o*F>@O1Y#FBjzwK`B{YZ!FRdFsSj<DE#Up&*`I8t*N~w9{Xv10Sd8FLUJfnFuaSIz@V^L6^?eXU%b?Mv!|2@3XkaYx4QF}@)J=(BHk}xfz@z)aVP_qKb-8CXe{9t{Q*l80tzc{q#w$a!fuVLcmv16YIYGNVtGC}^w7!VuJDn0xxx7Y>7x*Z8TGJ->DnTI^j{?wSHpc2&mLc+ck(Jcux-0N930|XjUn_^o+2Cxd#%IoOJe~V|MOYkGw5bH7!Jr%lEBsIG0~QTp{?<L3B2o>3HCz?=bObY-GH=157=ncENi-Acsc`zmJvs#!N*vc_xV?tmV-1V$KgaWW;fIcj#g&k2I~6xFC;%5jart@Alo+P-*Lj|M=%D;welxvXIw{V<@YpLuVrcyRlGhBN2rYoWQG@4xCHELWlTm1NtKdcGAYbU-u@O`7P@+SuF1-k-da|_+ms|<<dEiax($ymgSpCj`+Bu*RZvVV|B`=_VVgLu`bokpW!z0xUK)e40>XR~;m8p%T(i?3}3pYwUysdV7tBzKi+<4Cot7_!W2u~av`~lg9D1k~0K|W(ZQnn~A@x*=2s_e@!pNrUZ+G~KC{ZAPQXi-dO5?69)TbAzbKPM+;OS#@Lj>VHsXaxZ`wpP(Zo7cPIUS$Jjy~;&-1EdJWa4){U%N%C3rv!csM7`6fUkvig*xfGymX_p!)tH%)qaxqB2rnoxzu7dPBhT<j>4hnDaKi8=I2iD*z*+Ay#1}gF*4X6rAVCu%>YkN^2~coDL9wIz0YJSfjT}+`!Tn#O`+tN7gVn_TdT^<36eG<?Rr#o;&gt0+Y9fErV?>GHGAD2MuHtuADGB#VF~bt)Vv*nlh2UzMTB|t91w(p4!a~iehW+(7@Opa+-h|=&ii->ew`SEIVp0nYv48m}(2h^{jZR@4(s7nre5LdT(g6s4S@Wb-!nr2qIL8bk1kc@U2@_I_fsjr&LT-yPfdO7K3oE8%dRxSgYCrW{8`pj+{A*HI_(NH+k`?nidtDw`{JjwCeKMD@OK;g^Qk9LB1uLK{ycA&6<v7*8M)`0uc=q9t@y!+Wj;rV>pTS+&ezMoFvU8m<EFa4@Te=>2l|r(nuoX7JD{Ylp1Mm|@I?sB~-mcmdMe}4`RKD9)^no`?b};#4hB(MUnOO=OH_|2w3P|7Q2$T3vNnTZ?n-Js++h#YCNIe)<^DFnRi?tkJ%H^T-!xtb)50wG6Af|dyGraoF^#BHI??K?e*HK~vB%FupULMygezU6y6Hyf>JUG$2oQKVYq;)9DO5A_yQ?bBSaCAP^bdTOQV0f-PAqAmL-1Yn=m35mhUPqXM2Nj3uhYaL65ge1MBoD941Y~2~6vF^DGq4+JP#b`nnR|}XQ=ri|7=lm}^Q|`;2cCNQDkunn-YJndC%u|(JQI<F9*sNHGoM)l>*f+q1GDeAQLs3)zpQGPz<k6dAf@CKqJMYHe1|<PvXq4>?TE6XB94?5Kjb`VXL!}pyV|}{(=xF$l`+Wo>A0Lnn62Yf`8|WvLivWe(Xg_F_F32vAdb~N#%#9*ut0;@-zu>#O90f-+k!H#0)PtE9I|LdjM6m|90nCyXWqT$J0IypK7>uo_FSoDGegZX%I$kpEF4pUWoAVK5u+Pa-(?N5t?5v5HF<`HJa~C4TG4yM*13vnY-KwB0i|Mq%#m`Bmt$VHMz_j6lT@PFjj;ZX%y2SlwO?Pxu+O4xCKXPQ!ClDhU9Z><>NF;Jk8@=|=GjQcDZ38Pm64TjKGY>OU`2WrHb(dy9B<_hGN$&=F9g`ZJ#!Yu0r&8-*G!axT6>wV0RwYvHt#g<i8-2HTcz`}bBv_)TEi6@P~%ySHc>=ju9Y|9prJXKJ49mJm+iIphqyc;Zmoq!gP(eKeqb4eY7IcIW2F|BquA=MD6sjf!GhH1x|55O*y-Vx1k2@@=2ThM2<1V$x<AvCaPIzuwsI<=P#s|1ERY5H9_iW_ND%f{=J+gQbB#Bn{!ij4_`Av0`~DRez&mY%!Jx0<FF7x<(l2Hr)se5wo$W?=6+v4|W8nWM1#KBuu9rJotg{QIGHg1PBEp*nI7qr<hO^(9dxqTb<F@pwh}F$f$gK=lzu~!SL<g6I^P!M~$ZE9Itwn<|Xsp9NY!C_RD+RiJ78mxH4B<^hoYB6x{I2*R4Y;A>Kxh|9J(id@kNB=Arw%kzFASUH$`vF8#M4j%{HO5STq4U<@?y856h3wD@pz4QN0EfR=O(YcHF%5<HOn2tdlMO=QBZ*1I{_Qr2BYxRk!ZSnzblv&3JYh9P$>H`90IA6?D)?bqBIKk0ZWJ7HC~85@<;V~1CH4Eh1|Ir>&sLLAoGUA6yUA`cDIMvWl%51#KCZQ{otF$tt)gUFp6@1XKQ&DfH!;KV`hSJ>uJzZO!a(|ob#=|@UfwO2thq~-l)sVHR)k^w@$S1Q5ZY%*C1#Z#PtUacCha!Od$N@ynIKx@pyDgFWsVH+P$0NYrEI$a5oxhi`ZjSRUQ$C*0yP_tJ=<$7(?Aj)>)*WkPH`AiLv`;*TbYYoCZ()OY;<72~tE3IU$m|Uy9~dGi>WZ!2OavMF^NjnlV!Z%i{B~v%o$Qbq&?jwN~eBas{?$lBvq+9ISI9Ytt&PS7yJERr;;34$|U{DFossc}~2;ZvLIMiCTX)3KleL(n%0_F~=8bLcd@_)xkfVN`;c<GM|<;l%jpA{*_HZP<Y})b(IqAPSlm(F-TTJ9gBN+ILBSt>sZ6!LdBeZ>Z0g;l-EFl0YfPx*uUmBzuE^5X3M<BIuQvPRB9g-=|HOV4>Ps=xQQ2V?i^v|F-@k_tPCp9LT^xS6QfI^%6D10%)NSBqxASAA!y7}Kl4@pHkFQWvw(G4WE|v(mjZtoaKt4+<8o?J@l=*w!CtdK1R6VD$`>0~+J-ss>6#lBVUL$0$GjeC=znl<EPwl;$#2;!b0nZHoT%<wa2JlQ8#>8N8oTnD+BQiUyomz^fUNxl4T2E`yIB@L`-w7c$zp2a#9&X=?0X*>vB2uMv{}qcu9c~LFmptO2pdHRnKpfMu_PLAu_vTG?JH!5w8qSNF%E&dE#!0{6Bdk}IcZ*F)R2ae{1ckDSXgryB4&;s*{!rkRSE=$!qZ;0ic0{-@R01)x=vhjanI4r;j~$4j??An3vyv3SzwHw<s_aQlL46?t>misjB!zeHa>Vq<Zd*zX~!p;NDS4vb#(X#;3SIKgOKyG&$s%U-yK!5T5pF<rOxpF4^twsafq8ABh|vxSi6TArxsGtamJxapZ+&}96G1!BvKGXuBA@!j+B9Ts#TVT^ibDVL07X^jv*;+1r@8utMv#^un=?ZG#`%mU#p$FZwUh&n(%z>lhP;6!z~k5e9yQFP$|vQ__Gs)f(`z{?1K{BX#2HNZSF%e)i$vuoUQo)dM=zIXZ2dqRO=iydVtFMr92{WW{Yeh(Y8-Vk?(s=rr3ckVm00H2!ebH?zciz$p#Nsm#)Nx<g8+noAoTOLL*h!cgGTQgx8aDj*&t(m@p#fxCoJ>FKKN+N~_o5A6m<Q7kvk}OCRl>(hjpxDd9Q=Od%WQ6}X)iG%}DxsBh})PF5NdzGlP5u5(kX3h|P0g2T(IN-fzkx&$h;PyAxiI64#IG$|-sfx_hcY0x4Om{a6<Fdq4kn?P%J9YLv7{O^`I9(qDx2^p}JmkX&I$MC9jgM(|Yb3m_&B-RlAA|@zW(9IgaJOKi7gu3?Qf!dsQa!s!w6hw!YL^ZL2&m1~xhDZjq0YQ{4m+YgCy#N;=`dE%Ssf`GRdv4Xi;&@G#S<P&?{O~W;Tbp^sSylNf>VPtTk!S2kY@ZAj%|OonAQV=?%p>e^$ya_aai)YD%mFNOkwf>cf`*c_XzPO2HU_s5M_oOK)^y4zQ<bi`=;p3&y_rlE5vBotF(Z%&KSWtGY60!cYkorrGN*ID2Y;C_JAAgnS04L|;<{jP0Q4-^UDtw-S2i9~@9U{lqRiGVhvpX8at@onYk0P$gK%C@w-<REWxx0QdQS8Xu!{u&natCAyT&FdoZVV91<U+PM}d@GmNPY`3m`!xOjHRMM3f{#nBW;dB0}2I86B{|ww5>Fval>{`+`h+0WlxUz#QBL%O>|V?Ox9d0g@8A(IvqN-@|^{qvo|MqSKwk2Ov^UK}tbcIdN=xnRS4R%=>fGQu-aG6p%*=(&Q%+C(IG~#lI~HTq-k}$O~yJuUCs%9|QTr;7bG`5jHxEBYY$ENwX1wv~SJn%h=B*x7E(tI+H0hs36royVE4owJ>Uwf@eWkB#``KZG=MG?1}0SmV2mP8xV!%RuHwF1|CtInhE9HqF*6!Vcyzner=9H_=5J!2Ji>E!q_q^?#lxv!ljr|<C8@NDZ^Z1ri~#_pZv^0v$+>T_$((C)QVKBghkky`&8wpUl5x@Eixtxligm?lnifm#03khfjDY|EnP#^z5O^mH`aNVNl+d(&ASsaJKG`wYs%gbOiZiICHZ!J+2!Z6j|c&4fk|UVkG@pB|HmJ;+oD??P1qXL2WKM5U4NLdJgJ(Y<(B&OQP>e<Y{TSMA5-o?gEzi8adCjo<xsOX2@TvMku8sdY+QH&G|_bB>ag2s$X;Ctb3*mI#LAM#4^y%Y>(_*LLDNqWu81AvUXh{FXW{lBaLCn0Tym-~jIq6#@ABa9BO!#b0uZGOj|6ktcv0*raSFzXp!&tQ?^wd+%4jf}ghNh72-uvIBlwc5Q(Z>RDI5oFT={3`s$aZfM|Jl!#+N8f`qD+mbqG6<Wi3~9Ke&Q#FaTB=zLKik(uXyYHfnp=pt{z~340h``;y}`taTIIpP0k)ov3{&ymm0{OAC8sa2*st2P`#gl>NP|SNJ77mjSkwNURwZQXv?h$xE3ANZLZ+KsLkR5hM<LIC$th8(jCpO<$lc*JYeAIHX~wFSOxU*^Hz{0bwmT^#FS<KOBb&z%mew(?d!K6SiW9CqwvPN#1SoHWa-4d+(T1DK6MC_X{@ZTCm{?^7P>MgIJ(Z+OMT3P(caW)1~&YCHb#tFnf^KuI{+kYCQUeuY8Il!7cu!ZuO%GJ%JlMo|*_^Z(ne3PU!yLzq^qXNl7yjYc0xAr+ijg!=vqO?t6h<)A170a7?^#LC|bF4VQrCw(D?n!fVW86c^OMJ@!z}-`P!2?R&AA=XSi{|2B74)&t$up~1-A1s^@mm(0(oNb^1lk3#t2DZYY^YQxbHvKYAW<m4TP;_458Au`c=5A}eTF{rsL!kT;_TwZzZ&G+2%i7-x3%8OO)D4h3NAJ6qV8*NeBO2-OHN2gjG)69C4aK1K?P`fro>c$;GFZ&E({&&nO_gP6PrRDN!1dJ`)OgFDl;fG!-x*`n`3BKsT8g7uGn4Q4B6RkW1PU@`Vv|Wcj%HO7QADcryy(Ri7B0@j9u7>lIOwFN*nG~fo-jT#Gs;RPmHuE3T+o(l=)y_s<8E6=)?SU|g1kj*%)56Xv%;|*~QkeS|zyYfTpow49R(`!NJ8)|RYT8A`$k50|ajUBwmFec6|Aa-?Tm3?Ao)~73pkwBbm5aGhw<r%1mV7q82ZD06hstcgE}H~?dD1`n6YpF#5sqmkktQ92KP_&{wO2!{i(wC!i}N-Uj5W;)j3laFdVs5wxdF3TVMC<*yqxVGC4&6hZI)Oi7<EvXN#=E8P`cpGgevqvC>g_+)<8J}@C|Xv^zGVAs7qJL1Q=ha?;=<+FuYO8wEvwEf;6~HvDqb_2VCQcusLg<dG8h$XT(7)L^svtehf&|nL==fp|-drw`TjX6=GIm%EbVgof-txz<ao*B(+Z{1->YPiNfQ_W5Hq`U5B+W@YHY5LZr&+|7L}zE0N(S$K_*E#sA{<8Uck3%N}i%M_f|X+ra;f9aI%|L(!q+7eoDR?}1k(p{$3hG-=b2MHp%wE8c?Q7DCU;ltV%NyoW#v@(0w=*g{miab*vhNA8Y(2yLLag9lGKR&fsq{X1V$2`io~2k1ODpmGc90kHXhSGN9{CEdDUi|3HU*$j<EzQ2esfItX__5>6Nx3k02Y}Sl8zdgUst5ec7g2jezPXy7_fYFF?rs*uG_0gFinaQCYP(P};7Y$;H1>|v*X|YE`Tox$%@E8v4DHQSblvwX{=Im<3sbJcM#YWM%=i8P672jRIOyfJv)Z+U+EOUk62%ek3=B%zJT-me`CJ{E1^i+G-byIFM8>c*cWecL@@QH@+4^}3CBW)VfNZO2NCM}96#qFaHY4le&k5YTTrxD4V02n8Z%y%8HaGT*2e~QxR{l}|_(-AC{AEr<SmI!29msk#D!zeOIn`Mr72x=SPGbZV~t3iUPN0r5b-WU2^V?U(;tgO+`xt{9>MD3jCA{|Dw$mZj~0I0i)V{k7mUJY5O?GroNzETsT32nzUkJFdOq?_;n%e$m{h(-<`?q*~XxDTN~P&>*^Ish-cl>u_ZC$Y6OVVc}Ay?4I6!XGE3CsR*U#0NHCW<P2@l~p`{p5Y+_`Y{E#@KYync<q%p1SQLZ`RBoGg{MH7G4Z(~?Huf6YWb7Toq%a%!O47Z)=~b~D$B=sfPX}|N1ZchZk`1D2UIh3!n#jzP9`>tC)$uuqLJiNYL=1sHkz-$b}po-nL$Hq$Z~C$%+p!OE=4XWmi;_&E?p3bs?-n&U64(ZqtBgnvyLH9mm_u(VEoM<XOGj#L1s0-k~UC2>07|znPCS@-zeW+gMik@oB#oID*)3*waz-{rwI<W07+j;mJsF;?e=GzoB7}cOd|A?Jh#UIXeSivL=<Xe8A7d_7Zkh{+n&LJ3Y{T%r+dyPf$As;qR43}k~ONRVC&7S%bjF%^lYrffGOJ}LpOHFE-v{ZBP!b=^B>I3`km1n9q56qw6g>dS3YjmP!$e0c&J$x2aMj~@dSp(t1JH2jwXa{YW7;;`I<b@DO8B+8I%xSK53MeH2ss<3XSpjId_fSG;lXHkG;_X6&%wft=m4C02$|QfGEQ-fpdjz>;L0n$r%T);_rxz^T-X=T#}U<Zb(F?qR^+$NaxPt>E#yEl=3z2P{~*$F~Y4s@&ISn)hyG5X~9+Go^aShhG+X-2b)F;ht0BM9dJqAR`V9uwlH<1Hn;j#89wunAR-#J28veA--dO)s>hkGx)Mig3FWH;3)Nv<x8(Pg0b18&85%pS2!RwF1c)M5ODXje3_W^EJv%@wY{1io2PkX;4Jja}3aejrVN>mJxsz;;HE>2UiqWeqP8T>clzS$$7mZ}q?T(sNhaDXTA4rn!Yv*^G0(F^6_}ncIZD%2Mv#oU`U61K@f1=}6EgLpK6o;BfqXYXXZqb{Vlhy`nVHE3Z&Lx`U{$|Z4X+;xPqCOmE*{IhrL>I#ePmmBD#|Cl&eNimPJr%7IC4~bD@zQNM;5x=<p|~qczD9}+#;iluYm$F}S-OEnLrV(NSB0KI<u>V@Jaeqx&cD-@9EHa;Lza0C!(pajtC4O^IW!U>9qDLLLl%11Utg{T#)2v#^v*=Got^{&81r^(fNlVA6G@jPToo3e<u<Vvem1KNWPTHp>e~@-=jJGFjvgjovPw1L9U?e9cq*G3FlUCrv@a>#q&YcGbW{*tDk9HVL@JO0>${Ay1J#WgbVDx%hM7yt;d0uUhBhXwNBs<P*|bbXb@VQsx#qD&M!(`|e!uS5eW1%cx7)6^<uTqJe~TXp$mA34EM?)7CFbvq-(SLjpc)l|{Kl_7)u^YeNHk)65kARp0*Ou75`ehf2jz0o2CA0bQf|JavW(h{e$mg@<spchQR&D9c6Vu~ob+c(lJ5`YXCb0J1K<p<i%N4mJi)r*Db1QP2$5I}Sfz6|x+SGsx-6`#!WMAdoC^awH8uoU*z<l?K`k`IAcMIpjsaIo?}W+&Tg;dw(J_3b&#s(G=+lWdU{bs}r-Ez_#EeM5iALOROi7Bau&+T_p%Src2ws(a?L>A|HVN^r88#nWsGf%|IMYpG2k;8AvoNKJd9c<1g@b~J0aK7&UZ#yNJ(<?E=VRO}sw2-lfaU!W4+hWITm%Qwl^Dw_KV%1+REH9$jPR(fQj|@)(&&O>3X4Qgb|^jOS)ehpZf8!si!xE=g{fW0#xLHUWnV^$iG}$-HTb=;t5bGR!GiQSRh^JehoX}@DXmE2kvqpdx46hsIiYp`qS64a_=(7r8;#j!D<M3jVg}3qD_SKDZDKJGp%?O@$rqu@Rp)!m8Ru#k0S7_rIrFUdV1ez)80dY*Z`~cx?N4iGwtcz~BNZh}2(YG~5z@ZlW#f)JrYt?zXsK#u8c5t}6PVnU#y8>~{$LbDV;aVytspX4<mw|oiUE{fAqrfyekkcvvpT#@p+*5M3EP;upr1*cGQ<EUZL!sZjh7K-R8iG6npE^12q;~ki(H3KTLPaJ(5Vg=o6&7OwdU+)VIIsk=k+BBh}^?|dggyZCP6Q6JllQcn&8hTiQ36<(p3=MgBx087+Ra(-4w!5h$gEEvSR_Olpq~>Uzgb~lalm<DFtBy{bdZ`2319#q*#4jVuuI+?xzWS*CNA4A^EA0>ZDOh<2rYT)d!%8y=6Ep`6Dj|2o69X<y+!0(IcV#!j?B9p;6(x35D#c4-cgW?BqAY{a3_hl~Tb8x(IVRfUz(OJN85^a6oRu8~!RXxnje8`VJOrwGDOl$>zRE?pi90sO8V0`z?}`L_jVBlkWc}H#z?w<B-NbY?Jzh4qk&CQ_4a8w)x2x;rva~$4np~f@Kw&`!F+i^kgzh*c*vOElxZSXj!^YP@tPY)N33~LICg5T@d?=F{9DOJM-h=TT~7s$&DB@P6j8;uNjxmo#&u<s?lL7xX*-nFP^aUqd01ISTfRASZv0g67njUBT7MC{+>w_Xlgs9@f{YrQ(C}XYr}zLElNOX+~{SWJYdZRB^>Cm6!~6Gu3duIcaK|Hn&KB6>AZPAhNbMe{;PxWP{bd*=ZPK^@b-Yct!r8HdFM0e9zhH_JDRENuQH8dqM!kp>iyE*#HZ`(^7U3IX0loG&%-82`80+kJbF*ecy|qq3wO=vcHp5~M7Fu(9*$Bg`%<vXbmc+NpWm8_*T|fFmD!V^t8aIf;mVg-gxg?SXcM+yVdry^Lg8Y|Dp`eouD~~GWm;BKhr2t)LonqoRA*w5jRE&*)u~E-&IPq?=9uPXw3L@io-q<=_bEXw?2DSX$OAJI3PK-<JAke`(ol~ABG>F+3b_s;iOf;CZ(G>RP<r;aANXsmVn6Lmaj!9>n5y;|R+lQs*i;4{<6CL{#u#M(D`T9+SXzwrTpWHj5lAOafh1<G5dW|<S$QAU2Lp0ERqtq7yp0P$(+G3yh_K14!XQTXBeN2PXc6xp_10-6fO=nkmYn6@iT4U=s+k-yPxTLU^b%O(=dtkf06?I+xq;<()$Lt?uu_nbd9>K%hCqZ)jyrq(@*ZWy&$!V3ERj*1!PM&#r03n`Yl%Y*^?b~c-LwHQPXgs?N&=9IQFW?4WY23Vl7CD}PP067{Vk)=0EZD4c0l$HKqI0}k2;H%=bZ-3##FV*78MMU7#x-aY1tGPmt=&$&~&^d*t2gueG&VMqY^<^J-=DGa4NiVAMNt!MpQ0h7#p~AZhv$NYThU_v6z@L17QIQjBqA7E6xK4?#}b9n^jeS+wdPFp(~{Y$r#$bq{}4w2vRF2d$6F6b&w`7)ht563qveZZ2#_;T{sa42bA<#8^v{1ug)taCe1u0b5hyhDhcCsa|7(V;f)UCAhJI<HB248Jh+M}mbM^}?LLgAqRexldhDof+SUDNs^{s<HO@*~BGsmxMoD42L-bED>6KTAZ6`6!>xMnW@n7q=L+tBy>@ztQt~_s?Q!)>wM+iVh)@FPkq15SJg|L!Fz>F}6LYh#Dxxq5~u=B7b&+`DNscLM|3=@;b)1?g5(~i#WpO@h)$G41f&yXhw)A1}$8a-1uy9s?*a>cY<Z?LQ3S2G_S#P)@wYFvI(rlXx9m*5wJ>#1oLqY_gl-Z?^%f(x=s6S1yapOUqLHAiRvOJKQI;|dri?e9Q0IxO0oksOhHehNf^P0&+PV-75uI{kR7853n=#vM;P8Epm^zBc&*vhv{$IOlR!z9s(^__1rzap*lWWsLSlDzq6aqmn^~+%t_3R5wgY#laQ;9Y!b_U`raG35e5be(<mmN4y|yc<Dna9))FF##<diwKXZwJ3#-fXEs!zn#ugj59wxFZ9V_C<`f%P7ZF!L#)&xoc><NU6mga}osMD=63zlXQSH+fdT#OlF<32({PHG#Z8F61<6L~N*2o4+#F3E2A&~sN`5%lk>xEpmbAoG<D>NRjm#Ua?Q%+qFBAm)gfzuu?>6g}YD0BxtZN{gx5xQnIluwVgN8FOtr`E(2%mHkE(1ia4#OkXENEvmKJ*7Vn6m6qqyj-XVfm);xtrOCSZ!WUGHL{rLT_|LS4hcbRnWg@f3j2e-8iyS*EnjyH{LKKbaT;<}D-?5A0oakc3R{Aav{wg!Ld^=L<@mO`C&uw=7cVrjR-up&Vltp2a1fJ@Y4>qMO*hn3xocqevPWA@2{;CIX5t82EX~GMYw7;voqV@o#Ir62031dYPg01KiJe>;40X>Gys(KBoNiX<hSxim&<&|PZ6myaNe+9M<lV?4Hpo;^LGzUXysk_jAIsE+nQ9zZOFrF~n#}1ZFm?~CE7gE870V?d%Oil6@^yv@_FYZDmy9!7k*VsJ=y};ekD<8o%C2h#t2w1gp-C-#_E>}mrHvXH1rL2(>X5U0LO;f8*ZtEYKyq6f2}!B@h4kw&R!LMH4nMxmg&Z<4%U4SWxh;H4!DKaRs(u=o7u>Rq52mvvv30mDzlO{pVG5Wv_$LgOosCNa3#~VTe`+;eN@Gzvxe-sMK<ooLrxAf_2+}kfCx#X=j#LH+C?p2aq=Z*!V8r%HKyTXy1qLmm$0E$A)4t2ODK-c*^tAbW$y4u^M~MhC)7`lK#Z;@XCw^Y3W-;#O+4EI&C0@StmJC=gnEKm;SumxKg7(xsx11mP9&$KS+f9E|JH*`Wju6`6myO&2+Yd3ryc>3_wu4J=Ni&^Nu<_Eqk<mk<^1<rc#uXuk9-fo&%!`AB<nQd4p~(Dcs2c+}8T!;|#$@$KC-dYVinVt!EzvAZK5$7OABD%=!@Lr7z|TY7Y9xd(T=mfctB{dmK~*uxLpHS|^r@U9W;v2H-y1pRSK0S~gV{^0_J+Jelde_G5IP-=I9n%@a`!aI+rkFCkU0Z|>CA?u?t-eeSb+%FuvRv(-(WCf2&qb-%tTfLv>h1rig><<qe;9lCB`Yx)P?m6jf4cidX8>#WDP)}p{%0DQHE$6-b30AYu4J7JJWEs7#`#^8|_(%n0-c$G+OK&&nI9I{NEoKZoqTL$dPe>Rhe?j(Jg+|D~%vWaY8ygz}Rrq`X2u&Rvn1nuy74Hz0?(G3%je#r{o=6^qL+!iRA)QK_MF>$wa1#zyn|%B*Ry(P~<Yiyy{MH*$Kf4@Tf#!&tBC0wh~uofe@H)KP!_H6(#HdND=8<V#U%?@ZP~W*N_!{hP>Y48X^sgprwN1emXP-91?{Lqwsa!I*(0<DF|lGxpLSjwAZyOuGT57yly+hULhm)^(sPV#eLTa{rZxaVd;yKM`RvGNlfvI{9k~r%MNfk4D46?`4Bu*{Z{e|8wMsLZhfo1qnPfIGVB0P8c4iDjK{db-r~G4KDTFX`o*<-%7stn6*jbtS^+7~yS8GI&_Rgc%=6kWp#OBV4+*3R#RgtMMya={k@ByJc$wmYdOl3MYkjfV){QG!>?%`papXiMnVCiLfn)<dohSs+U<;F#YR<E71zcZ%BKTQq3dhDyuT}$n0SFapz(|d@c!AszI@E)o-(RQJ>d7`(g6oL|w-L>*E66@Fj+*fVl#WZsKV~ECz#dUh#m?>cQ~jMQi@N8Od`m9K=QUE9>w(w@k^LG!k-YhI)GztBZC2I4nC#`=#ya5GmZX1~X1U1p9*Zw6J9AqA4jD-VoHWUc?2gapGu%{YXg-oQp%yCAGt`VnT<Sa!bgDiUZ-`!DXA|UpGp|r`<}<q4Hi*PoyAwvJ1r@?a%Y&H&c7_`$95<z4@$f2N!3mQ;&!om&D`$s@C<Ia?xdI*2O17xp8Ld#&Mro7&Xo$cXQQtxVU}$3l(0)dpaslLdi<s5-#EOX!kV_@1V)xTxl51Izze&{mbg=nTKdm>5bu0UAEli7n6?t3Rn=h#%aj*V>+@h52<90AmpGB*fVGDw09bn=_WZNQzCmp0eShTc8ZVq~Fkq^#PwDWf%wi%5=st#lpaCpmu5hEVhyW>^jNM0Vt#o1bnm-2TO`49v(;~!ZXyyB5rsLKw3<m4FrCRJnTq+_lAG$~s|4>Hjr-o+UdAO)zqvYW&gsGW0902L+MLZvZtUdq=g=S7ulXhyYPtN|)#K<N#bfOB69awV&Rv}W@T1SJrhh$9!e>eIghQ-{LBB-`s-GB`oXfU8Hjr7XuoJ<bq`1v>bH=TMBY;@GMXv5ODTVg*RCqd!?U{X+o~|6Lgc_NYCzL4r$Z&AM~Jv0*oe*)BOIK|Hiz4R-=X8vyDnEJ%Zh#sf7uMFY&DcL6&SD_Q0N*okGAlN=CVWkT8T3&byShLn~8K4|+gyou5Xqf-fS3~7KT6>WyxuI!Dyq=v5(QzHro2?lCRyy-oUA0cYl0gBKp{A=QM@ctSA86xuFJS79o-IbeF(IXLV0D(ai)N?g4DsoM3_EVuGq?Kc|u+rvWD~lC+f?9y$!}BkIGeR^#JQKnan@7(sZh-%<8-j}$03zTPVoy+o>#g(Fn;LztzewF1>lq9obTnk;-xu~Nf~_cacc(d&XDQhW2H%4H$kj&RW%;7qT$$?CNaz94K$vNu=QQi?$C9a14p{8`6o^Sb0KfQ`xbmcC7-?59e_=xT+KBjJ4}*ZP@_JrxbAb16roSNcJ-ZQyw%om|)@cK#>7YoI231JY@C>D}52wWS7=^`t&`duc?=s*F&j1H*35{ueVM18@c+zPz+M;0b?{D8<N*nS4msyj~+JhfPD8%V#i5Nu?D-UNC$Ia+oOk@+U%|B-Wa3VSj37QyS_FN;MtRm7az|a_w36o)fB+RualjR&M3v9u&iCQn!=W6bAqdnkUG#-P}rq+@%_Z(-&=6vY$!sBtA|MC70qTsiqj3*!ovq>-mGH=X3n_08l*6&B8M$wT#VGkd2^4QewctWYNExktzjzj{Nz;izBd7}D4%ClxhrKoJ;V(4^(h!r}pm(36?T&YI7b-fZlYqSaqj1jbB-)}sgb}~afLJXp+$N*1>JXS5j5N@!X;z8IA%%7J=>z}_XcCtGa@V3SBJy*(^(zrWn$3=G1>DtLgv%i628x9NmufoN8a$b12JhI+XGLbt_z^03Ak;&0c{ZvXQu_=ox9liUJ$mWT8&VDP9$!NggI<+4|&lB-|ly9?#m}V6!+z4@zBndmiE~CuQC?z9s%7XPSTl6mD6?_zscML$xrT&t;2nN3)BZX-(e?FfjIH+rLrAMAKSo&H0k$J^<3#qHqxz&^(3-$km+w3ho6kQ<`7(_)JIiQzWJ@nr(h(j$?LhwLpbX3d|U79GkVO@Q=Yby%PrP{COol~=vKgh+S&C3n0$7Yt2&DH%!@=mmdYDOMoaB;JB>!w3I4rnGx@`Gtos{7@OvRm%>zaxQ?`-69E=#LA&;IyA7qK^|xE-2rJKG*sM-X@ix8;5X-A1(N}mU{u<2N}`e>haI7bf@n3vQ+qikftCDokNPTlKzgP_Lxbg_OBA3Fra!tPt#)yTV~pgmwA8H1i)oNb9dn9wJ;H#fPY>tGOOymni1XUG-R;D>hI!;C%m9<;>cWTjuH0=BTY+cjuN)&=W!GF3K+u__f*8K6+5Hb4h(SnBKj4>8kDcEJ!FJ8nAiEbE~${mF&TRw97_5Kk%x?<gGuOJKPi<wCoBNR(P`#6%9BN^S8mDUwyX%*r~zQU3L^-Uq9-2P2W!2?KZaOG8Q4vrab+&!czwZkY@_Fk65SH!3Js}r-w;&EH9_IwgxFWez#`ScymF21wgzz$*pK>kQ&|fRg+}(Me*!w1c6NuHIK!AlOZ*k=waa3H-VGgka;oAwen>Ml0}_{z#uzgJi!s7jsZV;4<ME|MaBQexprW7Mj7*Ce!LMuPQu>=cT*vn%I=e=&pEoB8kT=PFyMBE__zi8s)tGDbs02ljo2QN^!6b7=j2)Gf%?9{W6<DH2engv5eIv@t^B>}j9K^v{V}bjp-qigl5hxvY&alKS`Uufr)!sMFZBjMV;><@*r3@X{08q2X0*MuaV#yiCR!%EN2qjY`JuOy@Cem3nE=|C<Dra|7H}-}Djzk7k50+&m>v?hz05Q2ruy59POug7KZ%k%DjB3>C4|qkFdD!Q|6&C=?CZVn@@}~gq*KZ0G?*}ozp__Hjb^1P=10nzkEL+>_9LbrtyC!DzTw<Eg?A6hD`UMwtGrRLocF)QW=YS6@LKF>B`#lv9e>A>|S&7LyEgg<g`F|#gDV=iu1b6Uod><PvPuHPI)0pP;CVdmDf;&Q-AmyNJJZr1|F4gH%9`)`)_B#hW88g{OR%4xHXMQia$*o><-aT~HU?nb@)ii0|bjC4WPk-l}!*?MCfQO0;l<GrJYblwvh+BmS^CZ1_UsMZ1>Ro&MxUJhZT&>ni$hA>Ntajr9Km~S++X5Gu|8SULA0>il_HNdwH1zafa+t-n9w|4vfuga;jjFDC*8CS<Jt!v~bS!?_P7@zxsJ02^=9KxT>1FLSCbr9Xi?$Yym7y-{4%u6P-m*aq*eQS@OI;sVb9LH8>0Y$$u_Jb~FOYDP31?Fq)gVR@Nhj*Dyvy<lvpCZ*?R0)vd3F|F^^Gio@e_j5T96DDQK%VSQIAe5dZ2sRf)Wd7kbR`|?$d~b@htN6Sk?mh^7_RK2bl_b`ZxLQvSfhUV#`C%)@Y=sdR+&aQ3g=evHQ%<#WMq6q)557yv!9gEPjSINYcgE$-)hnrn{Yb6pYoRVSWL={Ii|{UlW=4|FpdVday{8#bM3sw>q*6{OCen`KmAA-Ov&`m*8e{;`D_k9w|f}wVD#d_RRqkn5Ks(_<%X4uWK208NVGC%#(3C8nnr1AaPH!QClR$N2>$mON3gbKpoHTvVzi0OrUj3<VaByMr#mXkKgVX(~|YQLf`^ueM}Zj2_o`@M4$$Q90x*B{(2j%{f$}gq2yO(4Y*UHWE&On^lzszY!y#uWeQ+Yjco^&wJq$4!KAnxP@qb<EETa(+L`WS<lg9mOF<lMB4%F!E@FS4%lCh_ao)nZf!t{ym&=5L4(IXXhYBbuFI(ext|jk;ZxF)iQoS7dEs)u%ay_wek42b)NTh}ki6{*InQ)DA?NaEyH_%A&O~a;Y&FikA49&h|c3er5%lQHwqIoWF48}z`C*4)-2_nT59t(nn6W&69vbTQj%j?jZUVwfU<{rzU)>QtDSbUQnQXoK;4MeuMgc%gzZxLy5U-1Ao?*R;zVv*tTZ_jvO9k~a5;nB1Kao2&HPbRDF#sk3gQ9vGWbkwkZ18oR(P85m(gWNDt0xr|2#USJhj|<NIdY$;K03y0t3qoL&>(f!$vhbvxhs#fgs)*t@Wgy&4j1X}X!an=7WC|kgm0+0jbYln~qk0BiQ8m2~aaW(KJqg!b;e~kVB_gX4$LJ-Xbg>pH<m53a-KtYUgiZu2(XA0u+m<TeHJn+>B68ZBES7SXjWRzVs6;socQ9<i0UkHSFAVRPuJZy|aG2KetKkELZov`GtffgX-!0N?LTy6}5y*)AeL2=_wcK&WHf-wL5SZa+Azr$uDuzgfYPsMM!nnzs*-ZzhJ0c*Qgt|gssQc(gkZYsNK*)Ie7nNfr!Z(_tY=KdUEFGe9t-3zJl2Y(;00x9h!suC!8EK}qM*sUMF4sANG$4&=qi4+J6%TW*s-$~X9p6Sql~;jzeRq6eC(vPY5d8a5UlY)G<;0{Iq8cGSR@&N2*l-qga8Dd9_F>Yx7Jbs|1vZA%(ZC3l2|S5i^2Nc+kNgTSS@wU)p={m-qG^()hN4dJx`aP=GZR9mC0--oZ32E7OX&x=A|P6c?Zt>YM7{rQ*G;*-I!#!WS26Nx?U<f#Wn9F&r4d{lFAkb;Ni2E)j=#_;RA;^SW#v4}d(X!GQm92zPj4<R9G+E!gG|thKqs#61VFPhlMs?1J0O&A)8C;wWc<b)H=!Dg@@XTt`7rdEEqHwwh4X*ekv$l9Q;7&JiGB${auw}o)`qN#M<tl1dko)dE~42XyyrQ|_3Jz-l>c@>y;A%?CEi$1fm@ri7MI|j{KljSquycqfQwGBGW2La2pyUU$P!k+5flXW!S5-uznL>f+hg%TZIYu7fhB-Oe_i6m<oMn}Db#s?6HtBkwdl8nGI7de_Av=zA+@l&Xi%qL{V3Pszg8eG?2V*!cDR0^=sc^kc^HiSw!&;~QGsnD$gnU#QCHobcPUjy;?nS+W_`kjDpA+~i#7vORt$H2o4h6p{GO{jkz<?BNDmfx(X39ODWoV4`KNY@C+^A>Kw`ZEg<B)!A8e-IjX>19au-}5lC}|O>W4KTn#QI9knW(wsdc_o{0L|*nCY?%#19^1@;US<BqdFgVz{fM+*jpz6kU%<Nw3Vq(k~j;Ws#g4itVkivuYW7sI*HS;1zN>^&|wZONxDeq>$h)y48Y9S?Oas6IQi|Mt3jCNq1oQXSr5Q&|8<z;!o%NAWdUW3CqBquFffcd)Zl`=KUgRy~S5NF`K`qo4lZXW~@A~*gB&t1#TwjS&E=TunWl6wf}{vBUvOH<L*E!Gh`X4L>C9*x^_7yfxfT$rpSm)1XH2}or4UPA8;@oz}AvOy_hW6b9^e{XkIGmO@Xc4ir`{?-ns;wxQEFQcBh5?5ctr2MWDQ^LyIxahl2sNYPk@-DrrUK7z(FT%m8C)WEYl$zQ?aEfb7G3Z7=Y9zuS7n)zy{|j)uBKcnICaP^Cb7g3q_p_Hr2ZnZQthxq@WQC`p*Pec82Lu?k%%)mbNfIoJ@c2qhG%RGNR~&L3WB;W=3&@b>4524<YvoXEmGtnS|R%xtka!+!XHI+IVcnB(Rd4pBwHD*v3|oB~*q60e}7cu9#4-wWn|>u1BVtkGvPzp9)$ftr^Spu3<{0z0>Iq@`lujn<3^#T^dD&vm9H8>#lrU3p6jX?=v!bd-9@r)Qry;e{Px_(C7HM8m)#=9HC5m|=Q-Vg2nWSTbNzuuu8d8@p2X1_MDM8b|e9=VO15+7rP$0TBm`vBsuHiuvn-Q*@Ah69<kcLd;I3<n{L<aqmsR&12WNF*(6}rtatji+Y*D)02fe(dSZuxl7n^HC?O*mT*-R^Z#SKFREr<ISmhEbV55l7vbI^nUbR1&ihcbrpU`edh}ftF>qWvLYoyxhq1ud1Ppe&+A0b#u1&-B+ei#jRCZP%UbWnNfS1g}?qww*>`S)loN!oTFTWDTx@L^&8u#M`9qbykC!uI}f9zGG8*U@qNoMoCCtlMFXn^D0h)L3fGhJ<|7)4IM0*ab676+}buVo}(jZ}ToM6V~d|JQ2;TidbZ{p=W(S@?dEpE9%rrRH~(JtG;d=#&h=<eN~(0xq45b5AgAT)l%EXI+3!S97^5S-vN}&<+nM27Jn447~L7>OIl|k1d$NTu1Q|F~6GVi_Sd*8#*#djnL_HL`Jdz0}WFw0q8817a__qr0VwM=$ZDq5eh`#vr<e<mV#81jDyH9A(lL98<&Kijm0$9rX*p7G9Ra|!y_j`Me{1=8P>u>F(19L3_kmU43z7b!Bk;eClPC?VudBqp4?&E#2`qV8F6DU1M>gK4-HuO2#X@TZX=%9sDIO_eE_ce$mLblmQ(~yopR)C)Z>(x44+NO8am{b;?UN3N9dKL4h*uVKi(o$BQ%A+qO&QuIM&|)mia2I6G&Z=bec^ij~mp#r%@e3g*J^~RD;>u&>SS#*g^Lr*q5rBxCdu=(BAE|ddok?mHl&s*pq?(uIn|}CQO^}q6yz%IlvFG_;-SOtY%JVYhn>l<_E8I-RMaBiS_iZi`xZVFh`7j<~p`Pwmu{7^K@SHl;IS46Nr{B4Y@816LMHox?A*j?KjVBG$v*|T+0-cw|;_sXzyDY0S(N(2G9x2{R>2$AMbl8l(_;XPQGz`u=2MMrx7Nr3}-3L>J`)lfzjaEKCoz10!_t+C^9L&r3J5x#W!{1zTIiN$g_wg^@7JkUtVyIA7C&#p;Rb;9N=pYCc#5<UHk-hc|z%s2rsXZfsOq*Iz(@V9*%+4P$HZP5&VosHHL5{ACe^=3qsHsTn>CV$s8eXa6Fw$fT(8=X23j3QIxMT)1#Ogh^ETw?2RP&sk=%|0wIWqGC80<FL0M9@5lwXF0*TK%%4fP0ZDpV;+<k!tAC_}&E=m?gKwaoZm3k-gwY9<Bjv(>192DF6;g0M(F8?k8M9&ynel|lvghtWPEUHLhfjDmeiEE01(Ns<w@qNwS2n{?$&n)~z<K1l(sGw+L}^(NN0zi4{%X>(KA|d_sefkBMh44d4hcu>cMYcR9FbdRP4+DJq$i5*l6x<hc1ALuuj28RQ`stFY`_V7oJh*i26T(6;jZ0pd35p)1mOl*1gczrI}~OwY-}c;Vl^{N*7<&Iig*Q<o){4qcRZ41zATJKSuQCD4?qig?!ZfX>b__>vHU<orexVvHp|O1s7D2bZZxv^mc?_Nm6y+Yf$>A?<G)<CIxxKEas|(O51w2YRN-%IGB~PSX0KOB$^kyV<NQvDTjFv+VmEU=K#x2unVwvNrhkjB*6rNf<qvJwfGKd7T@)*}?<JS0#)d|fBC@Xs%K^QnFhA=-eWNg2eZI5-#|Y~Yq2cN3wvCse{}x)cz;*YCL#|*`PQ+FJQ&d7x6VX_lg1c;P(0Hn>L>&~o^{4t-hNEJ*g6dbYt$<0!dWOFB?THI<ZL{7=sG*Fo=!-@TT-x_~qs}4R;gPv)Z21!4yYK0VfJbn`_<v$GEowAtaD-)TR15R#_vB7eY0Fc2C<|!<0$=in(;7Q(AT;qm$SV{WxiN=C!(CI~JoHK@PhS!#AE6ZK8R(X~@_tbK9>MZN4B5>EEmEKohQ+@0iP^^L8=*)C@L=2xcD-AyZ;T2v#xILaOfjRi3y-`z_~oaCeApfdA9-tt0rA2|_^r%7@Be&o3e`c!K8QqXCYsviv?Yrt*RBDkbBU*tq8vDuqHO9?dL!`aVvE5m>PQK3Yj_NZW<ff2DOknRPn*00&oU^)+Aj>6aJ9l;e?aKOU7o=M7(*)gVpy<($Nt*6ooKCbXM3VG<V|lfC(5V}X|CkpDny}~#sox3ijj=Z>yT<tW$siyn9&1o9uQ%8Y`Wy64rI!wgh-iyJ7J6h{VfgveML8TlK7=Jn$X4O#)%ns0eu*iWJsw?L>40Jc?x|E>I7x0&MG%-Ke}N?u@!Tyi~ti~2+?7F!e-qCSrr)@qOTcKQtZCKSZo*kFMowe4t%@CvWHrvXuIm~g4t6S#G|78U$>AyiR(1prl(0k`>3*#*YhEYSaDI!Tv;raKYfa(>ymFbJjp<aNiMo+o4BvW%7P{{v_S;w@lHHw#qmOEO!71x>y^G7s`S|1B-#=}3nEd0{Mek<^i?|cj>Bqf;*I)uwWqToGJ2rz>T$k_3l03VNE}iCZF%99o0Ds8R%@3ZFA$%pT(^|nwYrze{k4Z#e2`l*nr9JoM$6T9H%CZvz(F;g{Jakme_OZccJ9Y5qMn9F$}g_YfaMmk*}xwtN#Vt57Uh5xHIt$VpWarVD@IZ7)2MA|lUOLgKqQ+NfxH0ANKhWqM7!I%bz&MyI=B`Z@v-6ZdL>yj2_N(eV2Z3l-?&;$MR7i;M5Z{r_BgA`@BW416IE(RL{(kbU;_d<oQa*T2@p6^b6Xsp481i=uGssiXSSB7*NbE&?+)K(HN1h_)~(LGvh|Zpg;bT->1&!-i`(go0h2g=3m5yAzX39yu7y(BOEh{r#S=TVd6-87O+z*c9M->6ChVLXc;lE7F4YvRMJQ(<c5g*6Nvi=uJ1tEP(pkco%x-gC+@2OsxMeepZBBr>L7X3%H35inr0oH}L{5d_C;4T`(QKZ4%tKJYeK}-|9&-W9moQ(5_Sb15dzHx|L#}07Z2!r?SumJ^lHQxHQkJX6O#-TqyJGkkn%0sL&%dn2Npl;*SDXPHG_N_ntxh>fOOKotZSUj;eS8A$kiB*n(lUYuc(Yhv=EiO(!+(~#NlsR+zgaEshxCad?{Cm=jH{eVRi12CK`--6ssC5z5upA=z&jsEo{NZEwuFs#;+<r65sQ1IV=i9UAnO8LUO-iSs_9*F>*L7Huqg1hpNPUX{+1H&$etkATK=KYNEb7Y!DoW+V6B0g&`pm%$uohZ7mObB@!mpSVP00_6y`%$oWPh$q?3o81$fR1_^gJWt&)YP)E=h?h$iADYEA@if4147ci3$PRP<hjuWp2SBHm_{k!KF7!(T)ovz5sX6cfOuxR*peggelkJP;Z#u43IaPUuJ67;#f!@G$I?Yk8_NXuG|w=%^uQ%iL}wq!YN~;;b!ZJVx$nWkva{--#ygx%7^o-p`0VEK;R(1o+a~j1ZlZ{V;`%E1lTgdmbW~DF<Orb-B>V9w|7v;3>~fAf^;pWkxNL%n>Yk>_QGT^0>Mg+awoTdAVOab`;RVA^!2+(K+V%mYB-bs8=pnjljkV?vAkG1Io=YkO&#g1fwXB%B(oiy@^si;vIawU}QEn5`I%~R#K={Dp42scXSz|++@-`<7FQ)sH_$ZqsWDsIewban4-lW9M?n^=D2&d<k)Fd8$D^=U6t)nLP<YB+CCO>e-})%!4jcb?5F;THZEQtzKm=<F}tIoA7x8kTFn!ARo2yUvsiw>T(j8Tq^3jrapSN)nZKR}7pE8><NRNVVCX{I1uSL2II^?H(5CYn8)^V~6x9DIiiqt)#F%E6JMUFNlekC*5`aX$95D3X>3d-5<P(Hkh=sz-e2%!th8uXf%W|h`X{|9X-?J1de6;bLxZ|?Mt=nvGQ%eIFdUH_C#BAh-{Ahh9r_OBP5oUd7D;d`!N%tOym0NV>jb7!4daYm_pn#GVDu?`DC2N8t?FIj3-5@73alt@-mV6k1_%dR*$7?X1ha)F!C{nAeMGh3~dy``MU?qj?)=W?C9N5v9u=36lE@yhuS$eNr2OoPe_+SP4@%fPt5Bcd?QqFcDKe6efo>FJNuVL{txiDH3oj`ZkW8owQaHLJ}!x1KdrPQ>c36?j5S(Y6KOM`1X9Fze6TN&>tT$bo5w2CuaMXx7Hs?u3FuPU!2smsbj<BRW$R5!wR>n3F7Cfg{Tp0o*oS+V-{x9;V{ZxkXC_v<|qjb-M8c;6crYtW=e{zUB-a(|;JCxFL`G~hq97`Ve~Tk=r<s^^SZHD?_yAI|n&kz$zRGs+s(w${x8uw)~;6+AMdS!LcvcNmT|IILC5m1wVMXcfG;liM|HsJY<*r39DkHSDQ#-Had)byp{eD337j(5NY+Sv88WNnc!`kkGkDWufBtnbJW)2BsJ|Ff4zU7BuB<e5)N1<D85Sfp!0gFK3iKp=p6TW5pV#g|nKH_F*3uwqPGBwaD$5EEc6BRiM!Nh{Hai{ql&HC5Jx~VN!ri_F48uZee7ujO%?IAWCYkx0Uf~b(jWn(HbpxLp>ztP_m@mAkrmil97MAibhKCBZO9<L+i@eM7su@si+g8aEO&mrST?f9S`;;AIP{i#xo{l9Mp%C6?S*APpU_F{=s{CHh(A_@ct|3=rk7#x-67oW^Ohmdi7r9$`XkMH$mPATKX#0d*>uo(~`oFnRvTAw@CRn?&Lg5Q7<cAy%Xb9CszageuF#fT@$9qFX5So%6zPtw=vh=#<<?zLh30R(cc@C_+@=Hb4jfT)~1{Z6X51AhKE=kQ!${~Vr<r5MoF3U$fT3b5Z8MMK-E+`zbN<g8UAa=B}3&;f3{hbQEv*VvCkjyBi-K8PLFU)s~@Ye8((PgSu+?vB)^0#`6^3=#|xO7te_rw=2qYwt>!3C#S5IQO3In|I|qJA!_5a}N#4icM;JM&oiMR6KsU^&TH`21T<)b9E)=2y>qs5p6O1q&8LPJ&wo+Jbxm<H{NPP=_!D}kH?2cM_tX*cNPk+b&kFLbLgKpj}6hMh|pXFdkEeXw9opZ6+kI^86$@64IW-vu*K&v7J^-6YZ$M+EuCV$$&UO}$=1nxj>DX(iBkRj=2Iy25)rt;dkWl?XU2eJZchg*}P5!nQ|Zp^vhVpA^6A<Fpj3YYxKxj&zxO|_YLk2^^scxtPoO>@RP6}qLaG-4*VS*kj-d)uvkv;iwa_RLh|)D|pXOb{C#3$qN+;?}X&y9xGYOgy4g&pf1u#4&jOkSfi~*l0tohg2(M8>=UM(MSH?rwHO5PvEAr%JpX8;Q%+-jt8$NU)@k$cpYXC<G~QnnpU>CDWH-Ecj|O42!Cr`9rc%6K*OZ;@rJ>}5{~Bh?vHQ>^ho8x@dP9B7yT{3$Bz06lgCfxSvg`~!_aa%!pF%A7?DD3XR0?={z9FUwJIjXg~dHkA+<LkbgD^L!9qk|ZUI5CF!-}yb><ateS|(yEr}`_5*NkZ2xF3pcixJRqj@o1IKleFN!NN8Suqx8YhS5RHMRTclj&&D4G|HopII-10nPIv_%h*tb3>*f=o>W33{D(o*o)fRkcY~%kQpz@di9{+lx&+55%~!KD@Z5NN~Rm$ne<+i7<pIh_1i@b%!0SBQfUDoxX3vYt^_zQa&>-F;$|~HTxu<MnrN44@i^aG;Wa^zt+f25C9!6YF4Ebs$=6zvRKxsmT>t`<$7*(XV{P5leY?(*XTUZSL>pK~@2y8r+Q>g8e^fSdmK<8RggQkhL^WW{qpFzG{S?G>W^Bv8*c=R#>LmV+(R?H}89G3e1rO**``)7avino)_)8Tyzd18%JC?X|n8cI5be9W?b^ZFS-wO3_8BPSy#O-JnOe(bDbX2uBF->E8&f3(iFqMyqvI3K`CY{g>8m{7#2@D=hCfJ!`zXe3RV?ULi6bKz4P^I>S!iz@)Xpn%;m~rCZ5Dp-RYuFL@)z~jU<~m5V14M=(`)x~{&r>N27dJpHf;cx&4X!YF?OU(0AtkC#%{lcwhwZt6EV~ED_FP4g<ua8mknG_0X2!4{T3|4GTP93tP>n13-|odYgFuf`767yT>9z;4`vO5DSaakdPm}4>R4woRDOovUV3X>2I*f^5a<gbtr=4Q`s`T<vW24<X_`isp?w2~QyaJ}CeW3G=wceMhdlv^@{GTH<wukn?u#1l&m9n#TsZ`EBX6wZD-X4B472c_yi}bI)S7SK;hFjKIW0SHVQ>@B=b)}X17@j_nGDpDM#Zlc;h<W|U@7jfwJRtWc^{ooB92&V2X|-l&u~IqrcGe1$?Ln-xxakNu`0hu}!8^&LMz}0`s4-NftdS$_?;fs>CVme5Q4cbnc+!Gu_Nkas2@4m{5Mk0jyQ-16lx<Ez(NZf>wrcwADQ8KdfZSh4S#&H7-&4^CWsFI@>b!orS?wmd15iRawnI}AoPw|jYq@VNlEy0hY1T+u&L{zUuSdEcz0}CxaZrBq{lg(=aJHP1Fr?DdUEZa}j&|%6_CmfsOY)iGY!Hywrf|>xN;3NcxHctmfx8J#xz~|J8>`g6$ck<Z*ZZO8*qVQJ8GdB`zmmd@d;cJ}yg=q}<nYeuAb=#a0~+P{Dox;!IBhV@A%+=dm;?FI^QTyUOM>l%tj%?dX>2!LW5YfMmA<Cf2U?@QahF!~sAD~>dsv16Evi>hxwNu(ru3GHh~$GoiC~N|5oTU|0=xo}0`b~uwKz$&POCMChu5Fczt*a05mc|%lE$ufzP{LT4LyzbJ%^s9PVId6XkW?NeBAr3)uxnM2RIRK)ALqu{2NWvT>Gb|No{r_U*l_QZCvffVvcD$YV=Zn4SQp^@3qpVefYu_(<@)zZ%MIAA2;?(rGqZ1dHp$Zi6%$I8(b$&`J@;bA#Jv+QKwM11D@SxCs`+@uloI9zDqlVXOy+iNGH#&hX14!r!1TiqtWEaGW5Q}r{DFlhRBULYVT5a>-}}M)lMlNu~TAo^|GeM$6y?v2Mu}gPO*COF{=gl!h~Bj%;a~L^!{|I`{mSCIR~#SBn0n2+WtzpL82(qCP*&#S_Pl>C+zbp5FIUZ$7qSXt#YT$=76KL+f}QmOS@h?A0_2PZK)5Ttie>w2Xws#b2^2tOq8#u8g1<@MCFYFDevnL*Ve9Pue)z6nm2CiURCPH&z%HBi~wOkiOt7GN33LtQfAZeY#JIBc9p$7@9lln$c9!(PN|%xfzRcK!BovuJyXskuJ^28N^tgUkCygRAZPMp^;oJZ=j4wz5NFNS4Nu)&I`P!woEXM3huFLGoz7dO+>#LP_pTbN)mrIiKECaHHPveoe2!s{*{$)y?p4+L!LHHNNTK}y_{nvm=xS4>p3tdKSwi9^rmoRoO-RmL)eLN>D_<K~ZYh~RUcJm8s}@CW6d8(;7a}jLWpioSuGW`o9%rdU<F}KckLI3lD)D3Yh`1NJh7V*!&;i9kqD^_4Oc%^d8GGYH7We*hcAW^3FeHRM1}ch0EW7;OwWUhERkm8GRXpXCSEJJBt+UQM|1~VD`}OIL10JMx?`mN^sIFZUfv%V^Jn%4B;9PWT{%ny*Wbf=(oqM#Sv*d-{(=YkOkz8?HYy>`@Rl+i96OZmIgWw0wYV(+wklJk!<6Rr9aag*cw_^dDd!&$ul$W|Zs_xF+x$5o^d4X<^TmY(am1e}Xq*}v;l(frvBfS(jW1PSR4%T(b7Rv|Zg}@v?1-hJ0sT51QM^e$zdpql`m6MrzKU=Nz6rYdl*nadN;QRe6>Kbk7)8)T@Y&+I}eQa49|Ca6lNoh-vqoAs)E)um=qAaP!0pjtzV-&y=phu`iZ5wGNs~Erq5=t&vNJE$GBXK5M`M*wGM4}-#%W{Pgz7^RkD<G^eA7lLf@I{^435Dbl#P9;eK!aH&d1k3SUqwt<(D^{6jy?O@uF1aBa+1EY_IADRzhaa6Gu)p#7q4ePJL|0Tu?W^9^?Q#1xbEwzYlWXzVmwvY>DuzD$?3wqRmKgCA}tAIXiJ6&WO(TFOqP@fhy+G(XxFWdh!GtZK>ha)2M^!?B0|K+c~djm#V5lD8?FmAdxjVobjk=>DVL%M)gNw#3~h<3%`<<?rMz{B#8o*uION^n!mwaMfI<ZVSB?iNpd1+)r~qL(v<y0s933{siWeF!VFL_O(4a*K7jQbTiVi@?!E&6lL4gN2U>KOelYS={4{z%#h01TSH+eAET}}-1p2_4P<?>8SFi#Z9HVu-CBiT|eD6;oTFzFZ+6c`p03(5+nW#z4`eCdQG>&IlBLeWs^Ch-*e3rm4n=7A(4TZ7s=y*~B#d;Pk1Dy6x!-=FK}5*?__!Qp&#Y6bz>kof3uNVJsHgH8_Zs9r<L^2?Q7uQiiOw#r=kUU~}Et>wNZviv9CN$j4)-5->b535Wn$*a++qVk?rY^kO1B1uIqE@e>-fL3SBHkpKywPNhm0ERt_dDKJbvLhi45mH~yZK;!VAC?O_yH(J(+NIvJ>$M?h)aq~SI^=70;`_BF4RHYFw5@n_d*qPysV+WM`#h46jE@zghlJ0_hq{j|pHp@EoZ<w1{@**-?OaMu@!*3C7F>Kl;^Mgx)@GUTtP&Os`hS_)lui0|oJyI62q{=CWOxLlLx&csDqAjB|9x^&HGHsX*c=R;J>y7BUR!cDhJp;^%zH7zObzyU@7I;WnQ-s2TCC8ps553tW(odEsnq`GOIxRu_VcM<D?ITC^lxNkg&`=VRMNM0Qrq^~`!L0$UN6MbTVC&3Q~GxPrEf);?ws>W4u$9i?#AAYdLwl$*7m1qupgG;4GXmScujD&&l9t2-b`)7M*H+-Mw^6dmX$2+y8+^Fs;_sI@G+@gSbI*Nt<`7mcl^fn>Xg#@_1~0#`uLO%--Yz<wNW{9Zm_nYZP0%kj{fE!g#V*(UKk>*pm%~+a0PK+({jnAmb2;LsCPcTj_2*?9GZK#zuusf#tvN=t2n-&-?o14*A<qdoil2-oO#ZrWPg{KeEYqHR9njuJ|SI?6_P-hjah}i!fKr5Tq~JfX6Yb0H+6Ge{<~MnWQ9(U*enzh8ee|Fm$Z3_BN<z;r<wE<C0K^gV(ZwOa6`dB2n@MUybwzqWfUf^mXWqr%~MSU8<%Lv0;C`G>bIPr%BzeJ&vupi{&F5$qgEMtDq>iutMaZC=KQvpQOTRDvCb|n+4X-_9Js6w_2!ouRr=GCQ|(L94=H!-ctWY9x>c&zBh@>U^1V7ABWJdWxF2y|hZslB&0tZ<tbt{jP<f2`5Sj%>KG8$-OFw%3{#sM+!v|XV#ZyI0-6Pa=J(CHgO<5^Zf-*%*267pGs(vjRxv|#ghEh8}Qdwduc@$HU(N}`9)f5a1jG2winQ-LNEG#S|O^%?Cj2IZT9QD=dcY-7D66Ev(J)+YcECuXfDx+A%14!ZlR@M!zzDp2vgM;%SB1Rmr8POcg5ix>O!hjI;qjkqaKZT2n3yq&bd(DKIQFrpFulA9Ejh)<ym7}=>(rAC5l}aAZnad>;m<bamMp#zLDu9aDYvjy){*d>Tk6O$xS^7z|UG0UDQp2<m=ESK_ocn7HM@;57(x4F#X$15p*CY8PLMt&0!#uTt_p*y&Q$&LTCw0t~JCqwf7z*{PkVW&JQ=vAYXl5kcWExqEfy7T}r6k|FrZ;zwsZ`mF@ja}8al=w6o4NIg<|dQ$Yyv$CElDc~|JDj;oqwy=8vLfyT8pyqv~Dq_@@su<(;fv>7;<r|o{F=j70dcu8LB-S!|K_$Waveh<Ubmw?)`T@NF@4h(WVBn|4}5GBqGhSLT>%1yIXXGf<%}`TR(#Sf5feLrKy_nnOyZIlIkPXeVr(sc-KUh%;KbDs;wPpJhr8!1y&W-(t$+>QHD_@%2n#8DDy0hu_9wuL%nP%&V*`+H8Dw1@1Gi%Un;6Kca=^}2)>l8Ny(bG%~#=m2w~2^{8FOG<x2x;M&x-MlgTexMI>#z7b-l@jGq5%DQ$+)!US36XHFip^UU`8$=B_1uS+k>nvDBZ;Z|JPq-EB;etpcP5evy$uWY(6Cq%szoCYzj%n2Hvvr~SUG0E;eMw>HoIwoh?QB5{Ep~Z?1)a3&SVU^DQ*Q~q(-$T!SX4ce>XPi_tG3idH0|cZ>VL6=$v5`7L>*1E&)m~I?ox206o~RVrnk5Ak36n4Y92$@a#Nl`}7>%ZJ9O(zNp~#bpPs9krm8d+$QxFPK1Tka~C;|gB7-5hAt7l1ns>0AHr@a6aNs52}No+ZULNk7weo+K0x{T1u+7Bn_RRlL(2K22&KUZl9eX?4MMrXOm9)H&&(DsBi?a+<bd)zEdD?P%H#EW$5{D0)?ln8a9o4gnC3lM)*Fdx`v07+v&^!zs?uke_Q`PJ4{)O)(Jah?kqvu|)A-sl`0f<g2D2hS^IgAObz+xwK_tQ5p9bbx6=zFH`{7!En-W>bNs#DIPs1(;`hQd*T<V0!wx9_xVLIk5Uf6vntjyBIp-?qv~+$>PI*SgEq8v10SMfZPOyvEr#boU+tN%pM0X=T308ipNYb;-HXERXnO*8A*q~pqa*^v^@y$UCA*@-Z|&V%S7kQ?l`{iYCA@2!C{sMr#C8?2E{)G*F3@dLoOZee^BqW!2>l;AD0^RmGouW1K@pT>!^1_$;SG#@o;u-^`@$Rrf3vFv5gSUAW6;8ELUH?>sCVq<Hw&tr5TCCwfU7s41fkuey6Yu8?|tkEABcP3%X9IE1&F(K|Ne?H!iq$Ou7PJptz3quN|P2vAY!mDBi@oe?aS>67K7f#Yg}>8MxUKvEm2W5_B~X6racNKC-gxm*c!BK*&r8Gm(T5pA(6Bq(ph3v@A#uKxLDPp5Cb{ZiOSpy%p$3(ACBn@3P3$f_@IX5@=j0>8HC0$tO7SM6V#UR>oqgKWIjFky=saS!LElXSQSoV#G6N*Cdo-eeo&~O0S}@fAnLcj9ZwqKRukvTiSsFRB(Zos0VD~#(_w{400yXa;zu$DJX@@Gy%F|u(tkbt1grcgoUX-fKE*$Q}_{tJL2bfMp#3B?z%jP{+qV=PQ0pjWvN2lNzZBQ6}!J9>1HoRHZl*v+i9lelqqKJ@J0$mv7U|(!&FSb(~zh#_f}z7$@C1QzrYaRVgsV<)e*?h3WqN5F_8fq1BW<k^dh#EgCmq^5JT(bgn0+^FyrF+5c|G;zIjvX#I|Ba`v<a<q%ef10JZ^0;$6P$xzB(rP~sN6xN)MA>Yrnz7|5D!Id>@{r4{Stm8U%ptyV;M_$QE3qvXT6^0!HIV#6<s+d6!&m@$mZ)xHSX(Ugd&e~R60Tra9UCP*8tHj9$1F|NPiRlr&vD=%uf?EqW9%N?Q@avcn2MEovK00SR!k;Vb9DzQ%SU9aAeh0#(X1ZG9wX8&k^1%^j30z=pi^6_|xiVCv8wm?JTB>P=|2o352d#~(11-^GGM$vT?N{gOorw0kb!yUT=w(6cTg5Xu*#fkemdE^Q8DkbN}!$pqrHzkECmJ&GIDzYJP1EnQ=7DJzFF!tF5P&Jg{@M8zR`WgB?O1<||vm=iORD}UC2~WZYP{Km};Y}#DsWU}Jj`6nnbc_E^2fggTTmhyegr5eJb8MXk5_cs86Ln>$v8sk`nWx2b<NK0zyc~l|QoNrNnKu>CC>{y$U1GT`M$aOB{RUpuZ-Y!1DL8bOlSXN(fm8YOUgXY>9ys1TYCwG(9=ft4i#ED&#F4x4m7uvi{<hwHPpa>buJ?uN2$<4E)K8ZY+G$3fu6d50AYqG(VRdMv<bvh{!(zR$K68x#^OPEk92m|TPehG5#YOtfCIt!(vUKgNy9J~n{5=KrZEpC<d}uBT;{~-0tXo}~>*O8LA7!q>!b^fk{2M*Tpfa#UR19rGc#sp1lg4EaU+rbQ&c2lM1`u{HC?G)VBVEt1IQP6n_7XH|_Ts1kFo&E961SOpRL6QJ1HK2rqv|t3Eqr?g@%}6IZjxby!RtHR>be=7QRdSOJ@QCcK3#=3ne=u4QkBGKHIaq};NGl^>Wo?=4OpX_wL^jQK!Q=skwB^1TUC3CN`3@~nBpcTPRT!BMq><C@v0dRaS<*Wiz+8sg`KUE3uy}rWV}o#4R3|)4W4d;or0fnke*C5H?B$&N5fW;4(}8a<1{4Vx;NF%bK=J6q3#s>;YuJcZBBPu(-J#D%CsfJQIEjn5U<rK!2gFJD|J&1sVCzMJLarr-TN)+L!ESeO=BV0q#tN|ZqyKlkcg8N<V&A0rvSOoNeQePT|$1)Ie~V1%yhw`&X8)_fk<d-#KWfcT*>ZO3^NMcnFuk8W=`r2op%nNunh{!9Ej9q)EwASZoZn0%XSxgQ(K^^UTUbLlLp|}4Z;eL;y+-;F>EXs!wDMB#b!hCk>8|I=lNv$4868iettzRpc`QrPi@Bi1lWEY8u=LVwmJxPi@BJ>ipz{*OqZ~&7GRmsILWk>&ArS^A4}7w1;C2W09)``5?FYK0s%x^v4>I^FAk|XY78sUVX`=g@STAQ_BAHle$i<_<D`jBpilVX`zeiPf~5yUT96p}l&0b!T&)=|5x8W5I~5>vA8drh_%hb2HKmIWoDkR4Eqv$RPgOZ<9d@gev~6yW<6^6M#_AQVWPJUbp(st)G{MX-;+|mx6rQei@thEFb}&#^zShnf$}eo|{fMTyXrIgCWRy<4xL4a=#^R}RAaAl+WQ}C2rr_IbXx2JE5VZIQaTS#Q<e^bpwd~SXv?4);B2q2?XiTdT8R^@R!{btzPWi+Xb(6{Z=_dx7@Wcq_ofpa|j+owDC5H9+$C-k=7mgxtQ2fA;B%n-6xV7ZBuW7vQNpxE(*7Xl?YV}HzZ@`oDwR+D7cBO*(H;{~Pc@JFXruMt<>>T&v&pLR0B0jty)@0Rxp_YghQdWx3yb%gi7CLZIPb40aH-g`ToNg^kqviYH!`3cYYHOKtlpFuUlv^RPcfo^!Q=!5AY66_)4nx6+gk^Bleyf+UR21a=i4sGr5rzVz0!C0q*nL&-^jxMJs)!8XS=3PmfJk$umjp9Lqiaf%Iv}>rjIc^g&e)ij&t^qFhi9!j7zT8*KI=aa2)Crd-!^5csguDNKSbF^sLe--7T)-ztey1J5u1Br8YpnuaL-<X*A!5!Oc_RW_}dGUC^Um`4%pIcxwLChJ=ON!_l~>?)@-9Qu5x?~2m*D=2HWaDGqx=!Xk@W3GAMusa|!G`+>=!iD5pfQ1+8(3bwC9ql#|2V=1n351xmX+jsR_~2vUlUBLb!<mI}@F${wxkQw*Vhu<Mj(S4^1qCyay@LmQPy|GI}q#IK5q*Na!H;}OD1Jzd%^>I5Lb4<_jcKXrx|exy-=9t#IDglF~G{Jf5wFl;(`;J+`y5bod<p`v^^mIh)ik<|TPi5fwsfu27+t}Qf>w>l=e1`>J?%=qe;TcER#;Yqlg=O%=rnkPd3i6-3gF9%G9`S(r&z3;Rb?m#|2YAlp-z<*qxdM8<UXep=`Pvtp5fJY6ML@LxAAVCtB><oHE9uBREV^}RQb$18*_3at`Bm<okfvl<^E7+UI@5DG^)Rbcgn)oG3W4r$Si=9Fnaax8nK%0dEy|~awAQN`M0&h{b;>xTB+eJ#QFD5(o{8N#KGl-i-p8{QHKc}C>wTe~?;#w>Otp=hg490kO;+&7$Bl*`HtTTSi5$`%atdl`w@k-$7vlb#~`U~HQ7XW7|_VybyNbGE)&T$XZ+k7j2ISWOsEn^iWRwxit5X>`g;hE?5w43oVRy>k-?8{B5*Hkz7(YM^_#6oOuzDhj;od(DV7094svefdhJ(H^I$Ik3qy;8N6#6br%$%Qnrm-K$c`4L05>YEb@=$(z#WCs{Lkyxi<5`m$;pfvtsKUKdx8(}&ff;Okb$RMHqsU!8?A9~(o2hp1q$t@F+|K!AOv<5{a$-5c(xI=dmn!hnzDmt3?v5>tg*OY4mQxpOP8AQBmZy=)tc1-fU0E(C?7B!nW9_DEc`KwiC35f9#y42;bOJFflTh#ejf^?Pex5*PW2N>ca`!rBueo;W)pacMqQVFjoB_{Fdtz2*a!DewhKTPh&PGk!QC5Yuh*%nt>T10+0lfgk|!}76{q;OA72#S*+PYC~b7UasfntBLnkQCykZMj<jdQdTQQP!o|+O)Rat{4{>4BKFb*xDB8LWTdr`(Gck(yOkED(-h?#Y|=#&GG+%;{{g0LsVrK1MGtDTXLnOUgCwpU4G$j12AyPq0eq?aMqCPAjSh3KY2EKhdooq5wa2OT|x&PJsA%i7l9lLi}CcnI?K%MD3TNfIpk7OAidfaQRlKLv~k(8)l?P~Sk_2p{l%F?&_Ou*S4c7u*^j>oUjzOKK)c=g3c3#rx2}*5L$pC+P8FNZxpmH>AaywxxefL&?CDnN<_3aP&NrG4Xqr<~tuCq2s$eH3T+5+Ut=d5tCuG>jsUx)YE(&cMwLB1jY}_DwdQ2xgGR2H@;42#PjB#e^s1=F&O~~08W0*7q9Ma7UfKJqquTF?zG=>IX6z>(jc}nNNjI;26`YZRR+cL%A--O9&h2h8xe>J{b26#?1l!s$BS@I9;r0yO8fkAc~9bAYZSDqt^4<Eh$OTfG&-?`&lT@?XFCCp&oY~sr)3<RLANO&9$EE3G6E#OfgkI)|ZXmux5v!$SANos;f<{WeTwb`IbhqYnfV5PBuYw@*}F{CmvZleMQXGK_^reHA--wUpg<wlEY9r95CJMfsYbE>Ze#{tOQFWukl-l$+mr3-cv5Yb5Q8#DoqX{YJ(!Z_iNmMqF2{zqf{!wtG;i5ysUlJf40Hq=D+%DekAF%EA16ht#E#~i_MHfLYy6Pf}gF6jP=hS<=Ku<xS4?!BN%0RDL6pICIOF=ET`N`R|sJ@ZlIF-^73UzN8fCiw&7r6j_a*4}(#oBL|nSL7v;RLYNyxc`-V!fd`}Z_m~q;hj;Znsn9KFqNd(h`Hbgbrg_GwbGWzr7Obv!MS@X?~#5eq{=WqYSN{6_S;vr`#y(K2Jm2C$^8Zld{Ch|;j}4RQ$4P@-a%l-(IDk6HR4-9mH_+VmHdumTWfS5Evc=924`dR{v718wzzFXXl|?zgvXp*B9;)J<5=?FKfAPi_VnBQ>5+UXq-=ppOoAM^8N}@r&CT#(9-cXYxK*cNKhSigqkdK8okc?G+9Ls}<vP;M7sD3$?@+58VnoStMYsSTJj$XM98kK?TN`GeIUQlODAmJ&;Hn?`xAk;4^g!0zC1=8OeF?yhmE{!^?E9n6X3+VnW|GpQ@95oF-YMYh8(RS%8*d22D{tt!7-C=7ZpQqR&LQSwztE`UIi7UFJ7z*X02*)|y!Ob}O|iVpJjyZ8O+%F&R56+1GMV!dJTz$aVhUUp@cjLH_K@}R3RYp*s?-yY{w%iU$KiKv#XO4GpCWOr6Zs$0OSbB>h^S4jPt5+0%v~O4?5tVQoXW2(#8~~A<voG1{v02P0)V2*XgPjVn*x`Jt&HrN<FsZ>sC%^NqMp;Qut#eUh#ZkYsTu|Z-PSE8Lu<}crVT^br;*?B9iz3+;l&`c#PgjILm{I66>KgNA%v{kM@Rr?I=dT}dYSw{HB$T~h#pBy%?zP)lUKU=@kX$Uv-pGI)8SXYq?lnNsNrMq&N@R*wn13reqL|;(gV}(d*Wgqhgg4v$k%)#7kCzw=aSGA%7@DSSC!A5;+8JB+3^3qlaC9|9+6!E`GFIKJ6gA-G`Q))x`U~CaF4eBzlWn<3du^?Y=1Hj75Uu5ouKMHA-*)<HZsnT8?}73sFw5J$hQemZ5fX9TTm;vgqfVM^UNVgq2_qUdaiF0pv_RywoL)-k-B24OhX#<nEJ0q2F=q{>xaMovfLaTu03D*1TzSPQ%-+sTf@}dVUZ&=_sLL7sE>34ioUR_Fw?MVUKt#`mj-bJK5rCZ2fGzXA!rhXUJ?Fca8YkL{0`8iw8RO@S6TAR%aB{7_il?|9rrFF%H%@{5GpJOmRWXIB@!st4AW**DS5w=?^Rl%UU}_Ex7ngON)2`v;`((em=be^+B)MQlU|!!MueSNUAplXNzDOTQp*9>0l}ZrVrM$#oe>mfv{{4#;#E0}-j{+`0~&hiiiT0Oof_PEDQs)hCPg9xxJYA6&J*MCh}fNq{5ka`#~-e6l+IWv$^k>Punc4(KTf473BcQz38x5`NYymvO^`b@;lqZx?(C;_^8M(O<=YOf*ygUAsLeSaK>Sk^8L7xsbm+Hmg&HSJ#?W|c259s*M@6F8uL{Y19sZeb#gWMY@Jl3){?+v}{lQGVDdzr{iOtOL(B!fTKrE#9>vkbzl;dSWZX0PLdAt+umELt~3bhQ}_Z+MO94o&UGAbOV6J_~fj3U<+5QRBn7R@N{H<d+mxOh!%cgld5I2OTPi=AzPVS=wo6eu9}lwP;*4h}S&yXMsR?ew@nJ_lGAIJWm2IsO5k5@Jtj+E;iuMF#bRk2y|R?|VLggsqPT!AGORYcOshgr4qN<34ep*yECN<3u*jK<IVBVp2n9XH~vnfrODM^oa`Q$PG?ytycI}z98|Sekw3Mi8KqjKtPJj{eBK{jVjV5QfUw9ZRNKtcJUPT%fIU%JCtz(ym#Axb*k7_3c+Uy#GGKSNo-{|h`@C6k8va;4H<TGO|**;AlUYA>ZEG!dT@4GVSrNSS&m{~ffwj(8ybA_ASXe~;l&(Ybl)?v6u!|~-T7Legq}2gn0P1*;wF56ig|urhQ0fM3$l8u(GK;C1JHYx&6zukBIE<2$+&p#n+NPBK+VO?kc1|I!5|W++Y7`S$D;Id(L^}q$h^80#Vq@vhHayc`}$}%Nvj_`m6Cv-2)$C_5It7i(`Ni>@Lr4=o)u>E{he+Uj@%`!G)%a6>;&`Myv%~QH*_}vF2uDNM?{@pCWv#Uh@}zz>)p3o{1&RX0h{b{mnh)ywGy}KO55rV!H`Xqop&R;r#3JyynCV(`FN6>2AV>C+K%K<z%~NG{~KNw@sT-EIw_J#KTHe(s~+8)+T$hHLS|=vvBlbP;6&=C+=fTos178xV22LiBGK^Znq!M|Xq+sV!$w@mW{?~17d$bUC%L%XG8+<qUkqH_VJXT)(UFi9trj|jI|dW{3K{?mEO+mXd70OND^JR|uBa&n>#6Amvv(2-nay^wu@Dab*=R$Vxy3s-mIfIByPn;>-ZOg~Uc4dUDT@3+X+uWxjKl-%boJJ~SNEtj90uI;*sjg!EG+zz`p<<7E4ZiUg*6EgX?;AaBErQp3d#x+H^j{%u+<sUDu~T@Ef7OOIB;A@WG*Mo)LnpB-7*OEHv$7AN2=tISRrg~V_+q^sZZx>5=;Pi$BYOsEpeBV_w%<t+5&k`5*8@X3iT8Gb+pu%6%66ph(7=*4n(sHGs>%qKo#pq$<u$)Z1h)D{sJ%fV{Job4zXl17M<Ru(JMBZqvida=zDtOR^eRlt3V66lCEQzgpI+z(;Py-Q1~zO2*`hFMcN8{lyst$9Hp)~-h87@rJ@1v#9TSD^{iEV1>?rT)ntiq7Z2xnJHx^$0DXqAPvJQ#AgxSL+vIElYdnq6(1|W~7SrXyW9*e=$>(A{&oi=VK;~?OtWduS?Swy%I<GWh2fJvL%{!k23uY!N$J#d^ufGK5V<kON4zTowGROccC{}haVFmO=EX|7W_^+FqB{0#^2EEX?lk>EJbL%98hSi_95C@>y2#OI_>+uQOsz?|TcTRt34@=q`9cOGjQ)&JoZwGl?ojcBiNeo4{39RODab@vpGTYKIYvm?sw{`ci22G-wRj%0`b+wOca)02=oQN2{A<KlS78iQBhys3=EH-<pJqZ2(vhPOw<^P2~rG%pH3|bYjAZ^QyDOvVhy%`Df$m{tpuT7$P_IvJD=3hPrdMfr^CWT?EnQMM;h7gS1;)-L%D@Lo4nPOpi2|Oxa1zX(g@v3rOmFOgQ1plNeY-TG0&;q7N9W_*>L2uTb6+OO`Fyc6lZzlcK3`}<3ABzX0_p#q;396x15zm_eJjVYR^qtgxb<wciZD2lc;O1`t0^H%O%}DqaN_Yq;mUDn0n|6wKGOB2LGDKoS`a9%l&|shY&{EgngJnaQc0`U#m{ZLs*!nF<0M_{XV=lroRT4NJp-Q$!zpjLY)g2FMY;Xm|r{v)sxqp>huqG^x+Qy3xa;6-9N*)e$PZbtbmV#jGKDAm){9=+(j{hIfvbH@$Cgtoa8J?cZRb2hkn<+ZPy){x<KL}+QvA+62MGOmWMD>~fiK2%D`Z*QgrBWIU%;n5fO-P`aV4+ji0TlS-a~|YycN-KWh?sb<$78%~C2RO)GmEzt$cl)|XxXje<j`^RbjA7^;Po0vF8KpnkN+^7k<!K1ghdF@=AVzNu;1|zh1irIp{CA2k^@PRcl*nvn0;`Cr)+aQ3a-9!HciG<ZxR$Z^vmhEhQnHQXBaYtqUyE_NgaWP!eeKrMTXOYoUR1-e;rZ#F;zw-A>pTdiRNYX3!iP=ZJq2&SCi1bF#^>B0IP{NlZq1vF;jFP+U%~$I5D)G37}Qy%mejW#a)%F4<F~xv(59Nd2HfPXK*06!H+~oDQJU`I*js044oVBXKHDOmV*^EF-cO95fs`6W4|smPYJ%p%(}sLLhd);Z|+2iP8Awah*bj&`(=83OCrC07G_@FBx4kvaSH+HJcZy^QnC9=lC*u)TwK5stDiX!P13Yj45xYe+LKkDY$orL9c=Z&@eKg5XcuE>+K~TFr&SYPsPNdS`-jpBS)FTLo&LAlW2AK2b!x1&K}M%-H0x`0Srw)TQd3|ZmwO|5i>s(J!m0}t4<LlMMcz9&scQN9{SaEoRNuk}IJ_=OBNeT-l0!uaI8S;@hl%?dMb!w7cD>|!n4IBSyw6O6l@MVev~Noz515Ics@!q}kk9bH$1#K@dxw#$Pg~yF_;vREmwqi4+IG%y3xTb=P~=W{1d^fH`@@t8m+V=M=j<r+&W%{+Eo+%#1LH15_AgUinu*^ngRBxpoBeUJo)}JeioK7LjFYL}_Zf54RZ-S81`(swjSUCmV3MNHV2p3KqZeiLQ7{VUl9!uT1QOnHk19tVbMIl}M+j1UbGzt-wkMhOw#G_dd+jE1lr>237+b7q8vxTx&BJ=D2te+fN+L{oOVo|n6GjWBY1<GLFMlq#C#oAqq&oEm&!tshCl2@@>j1_82ox@Sb*4w$Y=IZ%_B&x$&&<csADLTtc+;BuwmiH!Ht3@vg8bducO#8lQ2Dk~FZNUMo*WL^?U6DgAd2x38j~U-^-O4C)Suz@>NT-QTlB{o8r}v}cri5$7zG;g!R2#|8+q{F9Z2`uRFL&lQ~!J~A6F79r0o<u*gvcAA3~@*n&%))g@4Z<7>D4<I(pQ@s0Dw+v=GoB5QM&xt~Z>mE&Np4<>uRxkp#^T!s@78Wbi>?jPxm$RX&Kl03ML6y6cOwIytlUH~N`v#tEln2jHoSn7~jRTiC%C`3I;PjeCB{n?saW_h?l$?h_?_Wa<as{1`p}#f$;Gtmy&Ch7TUX+Avk9YQ?xpq+1Rmcq7s#LIWZx6-->RG6-gr)FL;}A&(p)AdrRm5HyD^mIjzr#16uWo@3`2>`9M3n8$&`HwB$f-jWHJDR8Dxb!$+>t;N3Ko$(Mmc-oW7-7JTQzOI*jhTfAWz|ocxqoN7w<3@k(4X=U@vQd>EUM-Ok!I@!M&)G3{!NvbT#0Ev-+x6IU7z#*0^d9u^n8O|54w1h^ndB{}Gk$o*=A1Vq+3Q;BVN(#muTUHQB>nf`YCEU<F676ECyO-B{>-5#S)Qzhy+Bt=!@cVZU5V6dl==u?azW;IrJiLA&h04d((ABNB<Z#oa;2-k>FpZLg9*`f;e5eZ5|a;prWt}u>ZWMRpxP|)-0EzZeJ`sMJ6{@|np&Jy`6k+3o__R0l18Zd#SSw`$&KW6_yxOVni{2EzYsu?_w|z!%uqC|Wal*Bht_Kp!C6(phIM~`F~IeZE|mpRdS8|~lt4%73p%!BHw~B4j#&|J5g<JE2F8DV;cmFee#Vg(l&Wl}orvBk$^JM~!|mZ8V&bWw?R)cn4%|5x5SOu~>0Z(EJfO31;mOFqD5Ecw2SrDp%c}Wub_ez?0|w)c-YT+T#JrGW?au8Hqh@**2|v36Fug^=8TUS|TX+r$i(ED1^RshDe84GGd~#feV#YHVBZK^3sxx1b*~TlaT+AyRq2)-zS6fb9KxXDrVNpNu5PDvk(5JZhc59;yo#nMlQJtDb;QP6%b6>Ge6!y0&3On8B-6TTGCAVVQ6sM(o22O@r>}YJ#Cu=cO7PxNoCPiqXA7Nsznv%ly9}-%?@z}1OX5h$xVScMqp@GbM)8@rm%u=4ix9S2wUl4+EW=jj)!0Jk^6h69WLL(}QZ$#Ea9C&wl4>SfJ5ZL<vp&1U2)0uW7S8SH`y*vDS7Lb0!J7+;o@k<v`2LCran(%PGPsk)k@~af;2Mx&301~NdL2yM>br(}<t%W9NYh@%cpFmbr@3A9u*-QlRe;{+(cFYAkN!&sSC0vphV5zt&Lh?L+*4>tSzK}mjeDc=MdK<LZ>92TW7O2T*<u;;J=${WfuP+vZtM-}jU6G5!26#|w<J^^fY~V~LS}U|`8uhAS#RmfB#Tk*CR#j^?=k8z1mW^jvc8|zQ-Q<|rYvwFBIQdFq-iSbw5@ZAg-YaNmQH<y|O8ovc@RPdk_PDh`=-xheHcTRQS=xvc4?Hq^%Dzw`4j||Z24qef<(a*S1=mHEA}<;fuU7vlq%n+7Ns@ryUuCgdV5QAoa2Tb6s%FsOj+1Oet%kv|i!$MGNJ}tSWZ)}B<Dz8xn05<fsy3SXJNiVEOe4l#0wXHxjGKlcs=-B(GhpTv+{Dc1zuoqgw^3}-tO&m}E}AwS-j&1Gt+>iz@56f^cjTc8fBb~gj3#{IU!m+YyU$t3(#;6RSKh9s{3es#u%wrZ#TwrHT6;&G+X=^^OcbW{-0<gcU_524v3Xt^+9~w~Fn)+!yZ=vEhzELp0<24FLv~J!HbF}WMIVcIFg}J4Gp6@^*OwE`50IrIq}20I%ixPLFk(|4%NG^2y|y`e9g^-gwNh=wf|F4+9tnbf@}>0<8sJ?<>W0a1MtBprhXGBLy-$sTOO1K)wZ=s<>VTF?&W^1t8}N?#e#|-ng-hAPBZ<h35KQktyE^Fxb#*%{#s7q@41AN|QxkF4ND*8cHyTde5jBoa0$`o=CBXxB#ZKdd?)+d%0SFBDC%(ddLpj-5a>U+?I}MNS)S&Af=H{f{kp0|lKnu3?i13V6lYeSZ(lIm+dsk;;{}1qVN-f5#kTiOBT~r&$XF={9^CaIE6*!!zZ~)i#P*kZ@{WXP1Pg0<IwLK!Yy^xKjTXeA-=*Vn_D`6Ss&YOZefE2i|cXCJb18RoTksVaCvgWq7(w%+!JI}(N3(h^Q$)X$TJaI`o7rG;Qb*9#tueZthEbMz^5QM|``?lL3%)oTR61?vJHd64UC8RChWfvcTeNM0po@`EpBM6Y~w(PEUG`J7kyG*vyX^By&p`$wy1;*Nb<dRz(BG}3vuIjHrd_%+DakZy((6%PDu`wl2l?ko^lD0L&F+_Es9YHzPNQIxZmJ@_3<Ui69R{HDCptngJNV!?(F5<b%+W%Xo#UBU*>Lq1W3QO@^&7YraV=r7ielcXoruZEX(HpTVJucE4O{Z-*FRK~jI_%~1+5V?ANB_IbHt7jwu2L1nLA`D9D7b0P9y$@R8Od;dzGbUfYaqN}Di&_xf=d;?v3f=>M$n!zzU`#V5|UKp+eD<Y>p@!jycAmhXz{x30&SoN_Aw?xdlt)pF2u<Zz+RS#qAA=*D$K``!4E_^3oTk(m?_^{!SnjGD;RK+IWR2!F8}v~wfjJwKJ^A^of%HMvn#D@{$`EpmUiL*ynCi^&<ttd``6eVoB7%*g1hsFyp9Lc*MpOu^}89^B-U9uudO$I947!RO@OqpYsdGy==eM)mqciMWM4NEy~!^{wSg%l{sJBKH|&bDCsM=2k(!$N{l!4l$SMd~X5>f8k@-qEs9K2~9BQ_U&_T$NR*glvCdGgeG1B{7>TnSU$q1fvL@8JIrZA!U0BMiDjhc0$^X4XIgmrX&#2Y%<b{$y(X_ohWvbrjJWbf(9YKSju`Du-^2xt=%z9-}&K<#CFjsvPxi#pyT!%vAw(IR4;yHDD3Le+IL*iw}~XaY@EmaoFJmb56F13;Mb8y7{mWvKo=O?^915rkNmn#BE1`F6e)=iJ-1I0VB70{TJ$R^umvfXl#V`M8?9p0c;CaEfoJUVv`96C7G_Z~<xOjh{IK+M%3P^Y-Nv&f>=SgIhrkpi^dFt{|I_sVJ3tRo@#9VOUrF1pr`&{RImeruY)@`03=V${;U~`3<qeykpx?iW3&x_hNS3y?CtT{9dPt^0*wzj&~h5V2#zdVy@_S_sKb=pDV>QMw!lJ`)T2j3gKJ~ZCFiFb!=G%gh=)+Y6rkmeNs_|Ce@2f;W&iHb4(;vcDZ2!AseMbSO|Gq{{Sq&5o~Y0b0rB7LRG0rim@2UodLoliC!m<^<1tl@D8esKHTc84p|3r+X9TZow|+qtYSeiZW7G@V|=YJ3BALCVARv1OYcid8m=I5fp3uGLB+1T&#7yuMRyY`$&$63_t{`Sj|e!$A#XcE1%){DW1f3RhnxFLlw8`728+<aEr}R8U{m2!K@boH9$xuM<n(#pe9miPY1`LHo#dG3tM#p4zyyjRdxf)|{&*(#96EwJ<4JhT7w(&EiBL{MszEcy$g6HgqQWe8=7MR2+v0&pj<?WPGmc-5Dx?pck>kt5&T>@|&#svx^-WWTxl!fq+i}aGYe_x`N|KbsmgA)Z!3i#+3QXzyx&&TUaEk&!&UWf--lPM?i<*Jyc?q1^kY|qqQ+VWuYKO|q9yc28+f}+S&os-Z<|yeN$Twecz0aRNrvYw+p(F`x08c?A?1$pU;u<c}EMp?z*~mq0gfc7NRt!)gL2u^(q$ivhiwE4E_jds|^!;20iw`opnM#8!uOblg;_V%Txb)Y*Ku`wyLaAMfyyntPqAz$waBsjDzA*^>YpO8}9;wVuEBKLmVZ5!5!NiFJ=tfxn8Kmg(Zei|pLvXZesw)?ImY1g1%^BpAOQ8Z*V-`ZNRIupSHAm@Jr6B~#XD(orQ_PCMSp9@eDIr=J)bON2!2W0Ci$L819>AIgjrG2Dj`i?{sRC?kUOWx6FjOX^S<aAsxlKHx5}HNPuVvjo^o27w{+8W*rZ+*F{9GzsL|C|3PmC=gM3is%h2?Pbks`A_oAubV&n71~Zsb{r>Jjz8AMjR2hT>w&<&2hfp1ji{n02rmM>-u)rgOo1^^pS6*FOc*qTrYAWK*lL8N9u!jcLtvEU}{utPp)uOl{)@f#nL-0*4R$*?1cTLMw%6dXPCv6L_*<H4WFLvGK^HB-FQ0z^80}zg;7}9*dI~Lu-txe-o_~8Z>k<9p9e<t^6t(j`}sBCho*?gk%>ktJnT8irKiODrA1$BVzk7-gV^TL{T(5E0{~EudGSkoulOdCb@o(R$WeyiX^QCf{!=8l7yFZ1``S8k!mYmjb0ixd(#|9!zG58^zw5U-ziKmBW1LY5?=pJfnck4m?`m?uUJh>15F)I$dAF%XPJ0v4`R%=_z}P?6=_aheeGf0ON#<a;f>@xJFFgRBY<huP=<de@yWrHsn=}8onYHf<7%brs2*(9(4x2R-|%LCKb^NB4NQ7A|Em7-z`0Sr+(0w`tID>+glf+|OhSs!UV^W$vRh`Q0B~Mq)U3fFcb(c^Kk0u4C4aOotDQ`Ruac_&D|Fkhre%M$<I%A2P~|$HNEB4xoK?B4w+bXpyt;ZM=fz>%lQk`P^X>y5`Z|~iFBWFMPi6~58r!X;c3-0RhkcJO49%n^5HgsChqNH7_OkIY08LTz?0Yu+>*($^fhB2QC{X%8G9SGG2p4pJ&~L}%nG=sLPW{`e6%~|B4?1o^IYq-OsMR9hzVyKPlo`)qdA%!W2J+Xy;m*=2MsA=BdS@jEZPk!uVSuy#I&!Rc|Mm9L1m3rWXX58e?p4>(88X{r|C3XDlQh)l>5dp#*LywDqnH!od+jiM)*Js!6b}fM-9Hs1Q4HwcKu)Ade`L5$qZ?)Pz%b<NyoiF2q(xYU2gB28%!-N`f<ObCp({lgOfMhRL$gDI+z|rR(+!d<B#Zi1(@tD=!6{IdbR~I7Bi5O0beD%RCa9PT?Vk4!5C*WvcoMrV9&(m?(K6HZUsdPM!iViYags&c8E)OClO^>pVQ4Xc+BX0e@#X_mM5LgX{{%kkn=Y`F^olO_E;FXrQf<L}&(RygpC9(~W0Q9#L9I7<_q;nm7wr6n8t&tuCZKTaRyeLRO^$1G|9KeV!j1#yvc?8fg!I$wDz|-3Pjk;ZS(xQ}X(@pmz3uJ1yxD%P9u5pgkW}3<{B7tfj)KCBuaVUF{+0uh(YuCu`8Hs*v3rBZTx-U~=D{9VZ*RX=BgdnS^<FsC_K?z3r;KU{Q`r8ovhq&HT2g+h1pa&2T}9^i9|4D3mO-(wg6uO&gl58w^5{rgAZ!4^WTo6D(DFj^<Rp0|xat3DyCzI)E3d;{PX)xaBC*$hXvOKO1|;b-<lDK?3mNuEdWML+ajPExJu3&W9o4u>oJ>Zt0JzD*jm3y<xGhKO=t+vOtD`8g4Zkmw{Gjr4JhxE|6iihHt``uFoB%CqR*DqS7c&=#qP9JRz|}OYA-RJdQg8$3>o*03J;ox$D@euS0Tb%Uz^{I{S@s<6d9HK|(9P5I--`_r;VuMK0h$;r1DUvPzY?K}SRqHP3rmF$rN{dm)LOHE^(9+T_6%cBL|Nb``6^_h3lwMBQLNsJ(TI&~4*)EwG$9L6LnviY5~8W*%TRnrILj4}HM}25ku*KUNBj9eei#7S>7snG0qJU>-X1M_&Xt~ZR!cB!J76T{Cdxc?b=S5T*~l3bu5x~W^kz6q$!x>v#AG}}<7Q%MwXl3l(`rsGfa>Vb%lAK^1M${ZriU#7F=6i&88dWVFwn5JorBvc_x8@tQ%-9!99cw@lU@QlPx>enWR#GlvEu?}qy<PMNYkHy9{NdQ*%q++ECOSIPQ_Tvx%0%g1VI|ygf2#47(wZZoJV(?7iXA`)x@SpG7H%;n+gnB#_3U4cBT5IbDi$)kTRTZIU%AUGsJfN@Sy7`G;=uwC3vn4vq&|IzL7WxM|Sm@6yU4!ErBt+dj<a_lD25y(UqYhZ5qF@jf69F^I`|-ko7<hq-yBnBfr`MfLwbAW2cb0$*4IqnVosMDrbni3K_n12E9VFH~yV#c{c{k!Eus+YE7nLbKGdv4>(l82yz8L9jG7fEk(=paR-MaD7)08JTbv*2d^G!o-G4FHlJ@Hui1jwi$oafoPgV6L+s>1K?0ZRMLQ5&a643e70lsUgYgXVafl0?1vM2KoUj~3Z9h}pW4e|3+(|-IMinOQpDAa+$rD)q+dlp-<rT2{T);9ok{%8$D-F_N`t~l95|gI++;2gk<(2<?8bFPp8lkq1iX6y0&vpUzY|62R7hBO_$d2_JT(2^f?_*M`Hsk>I1mtxL(xaxuKJVsr>}EBy8Jow=h#FESI5rg*WtHKbWKr@{@m8dFDEZmMWLsf3aNgpiTTQovU5IkeYn9Kivi(tcH8nnhNfL?gtlyG?mK`3WLEx9`MB|VK(^Ve&s8P*R$(4uo8#ui+aUX*=Vd_VE{%7FOa-;LmyL_yU+5|XQvTNs~pJ!xA8QK$DW+)(Q5@IU!F1Ig?(`g_XS*9u*H}{-X)~9A;*ES4Cg-@j{($lkr40X=)@8Q_`OzYVMq8p+T$_U#_1_z6^$-*G96JG7PWFc+`xGzH#W);%azY3><UiP@+MI)XyT@{m}M3RFaPlgG%67gt)m_o+qk5=+9+V+4s0W8=QDY!M7{25K)y`ETKnnvQ+ug!}hA=c7q-GoObA;nxVPWU<8a!YMt_?^l8P^e9!wWaKHD7cSw;M*yIwkjc$;Xkvy9e}e@hyAKxpJ|5Y8lZ3W*l|&95WJAzp*@4rgKbEh>VZIdFR9`Gr+n5kd2;&`tyRwzs}B3%tMG@Z+442g)U2$yPvNAO+QT9YI%xMCh31%ZF`P3z4%>(Z3Yw{B+<3l9xjnc>bMq{DHPgOU(D<mXpMw)Bv}!g+G4Cxe`p@yM3z4LfVj;{)jmE-IkrxxDerJR61J#2)fM?FJpi3^jv0zmxKlQm(n)Co6KMve3#~M?uNWS@js!F6;53*dpDNlfkq2xpBw{r)B=2{zR8$fswOQQ#LL#dgbP5zo`53$Y#o4-jpG2pv+5Nira&X<_))1swTG;_fR0*9B1Y0Oc8V}@M!d%<<P*(J0~|8d6S5tsiXmzC72g0HxuMd8&5D20-sZqXe+!sBA4;G80@QXfSHdiumH^C_s(xNdpLDtc>h!Eay?;zG-=1+wn4&=3A*_c|X${(aW(Z^kUC{{BwhN&gIcvh<UrEVaB^z-CGo<gEQf0bQ&>qEM!%vTl7%4HI#Yfn<Q2JT1=a&B4LGv-hNY{6uV%lZVv*mg8O?%Ma1-Pfz}t*c2Y#9d*@t!u^U=w2xd~=8PO2I8xJnNPk2f026)*4sFxH9rGjOvWBKohv;P+7|yc~kOI|J_(3G|*S)6*#eE>b13lL!QY@IZ5@+rtN%wn719dByDS1ZfE4$^dIOx-?V@FNaopoT!ncpN#QvCUUV?J{T&yRtF2l-~?e8gCbDF7sGPA1xvk0{vlCw8fla6pxPBg(ttp8OWnd84BU<nr*$PSrVyxTJ<Ltj~ke6owT)%n)#-BP^_sxkZ7~SLD`#FtFwos5t#W*g{D<TemFYP-u2mBh#`i=D?3nyr5Abb?!_yMeR4q#BS_bh$VeACJ14BU_as)UIkr)Hm8D8a(J5hb4F-b!PBVr2E*Vy(^G6O`VhSMe@a*?sM&7!@`6<yjQb-1RpuR--@cIacV&){FOVLF6G<A=sEAqW47~$Im@3|3k*&;n`wU2>S#6UvmSXWmr^HF2QK&AZiK!c!Pb~U;JvCBSL*y(ihCXS38?-B(EpU8OgqXlES^4et%xhwRVkl7|R2wLeHYAB*r}0xvp|xKs4XBM<R+>JUo(Gh9==g{YwI0ha7DsDa(Hk^_2{(b=SefHuIN>}+%q^xex;T=&=+^!{8C7`}Up*NtPiA1G-6lrkwGBKq&ZDu;@mmnwkmO%yQ2!1PR4IBD>ZFu*Q`0F>0%J<1U}M%MiBsOfGKQCGu1A)>z*`Dy5n})`f`yFMUfZz&Ov42Spk92h1=}!K%=2iA1F|R2Qr>upH-EPC6NsQ`SE|dqF46GGd#KhrtlT}D`bp!;AnXEmiE&J~>@66%gXEGm0D{w#Z&EaFS<a0ltiJGPOA{th<HCvSd|yOFOWwvkL7sGkJ3O-C!%r(A&F8KUr(81}3E5h1LuMd&XLDg{fb4_ynGskiP;Q+<X-%$(YnPJqX(UwX9hhl-GM}fXm%MT3XsbjX?mM-z*~8Q>LB~hG899P^!LyQ$Sb1x&qdL+j2iRHrRoTSzFUG9*Q#O-F?y|OGNT`sR?n8q-FE^|YzNS-Chz<NktLe`Q0vm3Y3=5vu&Xo_Nj}#6s5G@8ELtCRFucv>}{Nh&*^(r8MEIpAdz6_eJkd_)NXhHABs8wMBPF72O?w*cs7)_^nZ4vxI)12NWIb=}IbqaD0FMUuSo)5tMP!{pASf!{KORlD<TfE68Jw90}U5M5b7GHl-psJdE(9swf(+sm&8z4=BYAU354d3@i)xO4qIfq7@fl**@L7uDiGmHkSs!dDLH>>M>#?UAix6yj$q4=Fq;e5PGCZ{^D`L<JTLUgNg=hH)L+DuvSD<~|lxGgLwSyHykmXn+fmhH^GnZ8zI*9!?8beAJJZ>IEo?6(x*f5hmjwTUAjY1l<Y8QVx#M4-9fsSXSHFsTE7$}vkoxK!|+J2t-~OlPuU=R;aa>&Xn@sYB29;c#re(_jEoQIKCmopJiX2a{shq3dEMorpG!Gg3KC)3l*gqH8g5B>ZbGEsf!hrQ)dkf61$DWLtZrmgt*#O$BH3^66KB^7ptqvljnUd!?xgQ4TyCKt864oQ{6r^%wc<OmhK_4N{TW;o4UvuoD=W5?@;X>L3PJBIgmJ`3I)f63N<Th9a*FbIqRcY;%q2Yns->48sy?y}1q#WAENf;ZPma>uW+xq7TvMS#E>x+WONRhAM#H7gt&f37?wYTeXJ1b(sXJ!|=N|tn*Qc_l^+$GTISPE~Tu4p=4hA6?)Pd{%gSr{u*)1W={~RVdFCurMn(?deUZ}^}}-r(5bfRhmK+81`i#VjTQ0KMFoP;6dSZ@FFh%lS{(X|JCC&q^B(Y=M!M7PXj?PNlHq1ZNWO%=&ME>L({&;R1oAWYfGVMJVP73pd&HGL#IY6u5t{@8kqX9ZVhF*-l5@9~z~s<B<&wd79ZPOaE?b2vd&Jc~$?YD16$@;nbJi!(@1Xb5$+Yj*@7fJ&XYTClBlt(G*-;2@Cf<JZjZN2Xj9Uyk{6h7OaI&1cy-_7;96V0`5$wS+SX|LSfIG)I{bkps&l|A*P=D#TAMOL!?g%{Y{yqMWFS0PNA3-wGvbsx2F)Pd^rc3S>*;_{eCKXyiIM3ima#I3#0{nARCBc*K@d&c6`%Lij|AM(8?Zme^pj#BYUpOw-6Dc{33hxmO01%~!a8VLQ3$pP0kl8W_Jxd!V6TVQPV(lj>Tv6U9B1M(Tunky}f?*27;Q<@Qc5Ei_K{&_%*H7I(Lw~=RLR<@}E6IJrOD#q4rT&kkk?_IBRu-*GZJ-*Mc1u&{PNzlVZwz(?hNn4oxS2Jv0+on2SyqagR(k9p{-5ib;NqkCoVb{EmuhK`-x-k(%P>Farb{EmueX|9CVqf!*3JI7T(-Uq`rg;A&i7)L*ex3w&CVY$1xyjj$l~5SNl79LtRSymsJH3^4$(aTcfmJ@@%%BSPYhfq`c4e`P@6z&vFqD5q4!9EV>1(mCFN@idW8ZZwM)2$2I#4kbmK>TwnI#n+OBeY;#uyAJDq9fwaZXxPh6{<B)E5G4DCvL67Xp_)r?tkN?VANQfm5;IQfVBj5f@x20)mYQZts4dxJ{?cMylX9EW6<nU)S1#QC`*(GVweK6zwR&54J?l{tFQ*>{bp@WC9;I{WT!5^Ofy7|F`t16*%20kgq$MP+S8qYRDi%9<$vLa~`cHZFV56u#gD2)ccqz1bxWZ4ljV&~Eip_ss8yVKb5^hf=pu*C$Cz%_8$7B21-P)D_5ZhPwoA@}NL)G#oer^7$m(a5q0^7KNc4<{nXRtxA-u%mxmrM{hJ999b;$;h6fX4ShyLi5I+L1OCD~sysCZmFBWExX`VMCr^-TMRob0o*<C;->4dAgmBw0#_xIpDREWY!W8qFHiuHb6@Cir*&&2X@`A#kNe}|Oy7_F-1THZLW=f==(axxAv@-@wwopXI0G}MH{Q?PFbQZw2Hu62MO5%p~uF?WmtqN=KhQ-|UPCxPl_ArY|=$ojlM6x}(MJiOJ{laq!@?WCQf8z08N5?LX@VX}0PSOihTdn6glR4l%@I@MG*TK?Ii~sEB#AM5jbR64=166;Ak+?m$87~2EY+|)3ROL#g;?+;ZTM?3NorQ58g3SC$@!a1)MW7CZPzo8MUz+g=9b1P8NhFdMBrK~g{HY|{I8<c3HZIH&0yNwT!K|;5`fHEEdv8%yN{U6b!4zfkRJ#7`p${kw7zOGD4`ST73ye30@zJ<quu%%$Tv+g_0X53+g}0xMIyy`+jh^e6bN>+GH1$2o5ESfU(BOb}i7@}IG9RJasYOCCF%feZ^0(S};`c%QTU|F)MyJ+tpuk$X({8N>_LSV?Q;*6HAEWb${|nE5cGza#RiL;xY7Axlef@#Z$yXV}xFJD8tMvL|UHs=^(RCcFYzOb2$lSk`-7Y1jD~C!1hWmLfhbznScsG^qId}^wE1RPEsudg4Q4|{7aLZym`n~U>@tccs&i4sCH+lruVcr^VmQ9+=qg>pO{3o#J2|`v}sb~Z^t2WVz)&Cr91LQzc^o`u=?iahHB(5{Vn%b=Gaq2}XKl7k=S*z=IBjR>G`Qq1MQV`fBVd5W=FPuxDL|RJ|1V7Ttw{bvJv4V;`F#G>QG#W!ujfx_EGg&@RK<No2Syx8-gIW)wS}_g1^CugS-?$7tgXk?^4u5!WYdhmq!K%ie95h&Ue$=X99GkiK$S6u;C5#{{mvovs-|k+9dcEe3j;k8eP<2jmcS-}=_+Ur13BdFPOMTmqn~6`JB#UDtZB-D3F$MBwcaXIU2%X~e{uJILNi|ib{5pdHUyt}hO$ws15&KAMRz9!kU?>X`ig)ua5ln<qKx&XUx-%4kZW?u%ff^Fr8hNG_4Qu>j6M)U~J_prU@1#kPo{t_hWU0moS}&Hyht2BCsenyW>tCI^rrx6eBco@P{O2@n+!O0%v>g5m5Cp@>^=;J0!cU<5kZeo;Khs~nRN?9}4?SK<^Wh~%CL573lJJsY_Ca3{+9@>xuL>yG#;~|Vd|)REm&fT`<|G?9j3&#0tV_-h&a0Jv^(q{ZD1-n5PdCm}z<#5z#Utv&iUDy;URIJ%zHoG?z)J8K0Tx&r)$IWnc0&lhJlnD#5tMut73P3IkE5w2koAPAdh|yRZWS)7%jYTUkjJd+@Q*yi1sG_v?u=iMLT0y!jD4)@$A4P}SeOAqon0mvCAXde?xPoG-OJ0jYkY9$bSmGA7Sj4fKR4mz5pjyV0FK%{!Kz*n1dcN=>fQAKJw+jaBB2kAPOb3+k(+O51HciQPX^YfH6&7|h73Wn>;nX@ACh#QICM>%yRdg87uq&96Nit$mggXlc&$L_E;Ly__vtBz;tgqBH~l$_KsS^kvrv_w7!hr}>ciZi>l&$W$72~JP+953F#nXca%GDt^ce3<+LP)&!EV+3ci^1JI=0ceN@7yI;}@2ZeZ8uy_{?+92*+yti}yTC8L84XBI8LnM>x_obQFUCPV^epJ>6z)5y1WX5tq1=R+>bXgzC<R^MDt5*Jl-VdK+~7EMIMmlZU~`)-g?7Ly#Hkz@Etm1$%Mp^3zk*?6z9#(8E)k>xJg9<2_oVvk4Y$ad^4TqNEsmZh|oZm&CtR<QP#6;tZmEm1_MEjh=s<n!`e7hcYaYuKQ-JRuJ0e?q;HbuE=ZGZy9i%K3&)7``29iC)Fe6(WNhDx(|~QuUdIGgwsRyLJzI1*iWYXXu)}hXk<rI=F}(G{32O`7NZE)U@E1?7Gd?aA$18{KAROG@^e`cZmoA8s|cw_tg;x%%Az9V2a<X&Ey`Y<yc~(Ac#Y2~!V;Cs#QgWxA+-wuh7KK{@89`E2))|Ha{CQqS$>3{G=It`!reonKU@0mgXzNaXXj7@v_>aff*57HVb&L^_ZdDsHcg}9h=#>hrHabKMqy$stW=1fMC}X6uK~F{XOZibmms1m-VqH%#M_)hl!?h2G(AN0aM!vKdf*xwd*-BH+SKYj11tAXO7b0=Ytc|TmjzfP@u+TBIG3|rvGzcsf||}US<%H4LugM^wS22c;Ev!kE<gUiXX48KqM%Fpo{96O!*=@9q5w8vM8H+Zd)B|IKfZbnM>uu09{(?tkf0Ag^C%yB(M<6>maX^rI1#FL(vmk(9z?9Q5aP!(>V9)_p%|wDLZ}BB8d)zsSDVF>o<Z?Dq0)kDgNdwL+@Yu70Lc}X0O|Ossf}n}^h7mwCyB&o>l4v66Lw$KvzN;!T^FtbH!-iX`xvFiLTl)zO^Guy1i>l_nTf^&kz~sMt$(}C8V^D^Uowl$C0c30HnryTP8xSKJE=ze9gLoM7Ef4=IeTy(@oY0GKjW-Ru;4uk4^b@oz8S6@o{b~UG^sxpV9Of9Kx2EP!{!LiAn-|IvfO{ER5Q%WFViSjjSN4<HUSOS1Rm<>1}O*LgQ8pIx8&v`bz)c4_o=pcKLZH7riS!7Tr4!h%uI`my+Wf<vl*N>@^pkkq-DvnD7s@=1bF0m%c()GwP-oRAaW`yZX(b*qIs2b9#7j04h2XL;=IFZR0$s?s2{Spq1_U<>||*mVT#rOJe)GQ99Qikxiwk`y5vLgQh|>1^+g%9n8B_5cD!>u)P0KW%unl|_$rK_=MM5DY{Q%>>0ySbz25QA`l~lTjC(XlHas4pELBaJ_gmX%$kB!%XxWGQkicbD!PQ1Wg*WgLh6F+Pyp>=|#alz}uG(~<cnU8_CCeK9F*}un*AfOFva4NK6u$DiWn*qg^WRuSSRtHSZJaY&Akl<@Vh4d?#16-+2|UhUcoS_TJWtUQn;@irew>+fHYq|C05P~Cenjyj8(Q)k&@!3H4F*7?cxXFA;*6QCegcM3_+*CCgmEn5xM!;T<JDrEzb&~J`2d0Ez&#kj(|nk!Ef$=b9o~$FOxjWMjz&F+;6N~aNk}cKkn}&$+U2i`51~3SVOg9`%{DGu@XjE8@9mipN#sJ5F0ju1_qQZ7;yaQdz%Qcfp4d<LAXlRl(t3Pfceh+lSQlARoTQyb<YY70nx+mK`lwUhfNJOL(Ly*m4oPigg$O!sovG$R?p-OHo9jSRtz{qf=}C(81ky0Q3GlK*20hnK9M2eFEH(gv!fsHNSY8+~gR=*-Bzl&42sn_M+8cb#1YV^q97V=q6ik?fH?-)C*VW<kr^-c#WXexbOYS+EKzNg^8s8*g#Lf;_+DH*_)fsvA_S9j>;5Eqk3#W0_lP=RCUO~jd5M_Uq>wW#@_k@0QTD?}`R?oZRLsR}aJ)E<!Vu$JMNuVhfTA^r#qG)*zz%44D5uGW8aSYS#bXC^APs{sTcPKIz)v3r$jnO`{Fbjo#AaG&C;p$txriPqXMLUyeO~p)1>lJLtKxmT)GF?*<HnTS|(fLq8k!snnIcUQalH(4^Wmud1D6)umk?Pf2bp%870hLb<DzRRe?)ErDj|M?pyMlJ+y2uLESdi#;!qtY@pA=V((J>$lo|v*X^F&ZOi{I`J^5#uT3^yymXNplkEnG)b$XL;<H!fq2q|mfaWbA(H1n-oE+p9;`y=k_+B`sEdc+MZewepKRE8Qn9C07JU##?z?ba>QG5ddI2&#{e0UVrJ7aeXh_)y|AKzKp7&$azFpDaq*&Ifwl}^;;UlGO2aEiWCX8j&go1{rxMyfj}R0oK~I)`g(DSc!vu;^bf*eUI03ZV`$mZcJTwMS2!SB(u~teS=0rsHi}I=RC<8UvD<)Dv~>o1G-LH&@r<aS|5O3j)2MKJv4;~rx*y}-^LM4}5wgu{q?1#1Sz!_LW*CWp5t)~B=DMDsbtzwFAJU;6(tui|5@ogNVt30=>`GBQ$OVbEzfqT6Niv+iWOyQxtDa+Ju00H~1wanRi9(7^YJ*Pr3+H-hpYn{l^m(Jg=%63T(d{W#p0{pf(J}pvPOT!`Gl=@084P~d70{*zp++0Bj|Px?G?hqlw7}vszyG5e+5!?5&?Xy{t85Sqrwo8thHW47RJ|!4wA>=j4cNKnQM5s+A<VV>0%<GEx_yt`GtF4w<UQA`YRbr}Z5=2}#urE*HzfYH=0EdC7`%y;fu$N?i^61aIpGkSp<nw5=d(RU&wCwJ3xG<^ZQ6YX0za{UO`P*iD7;>Df(T7z0ojhv!y4e8q{?<Y>TZNKO>0kSZ{{IIVFDcastVX8j9P4Gjzd_DPS3?UN$2V&)=45o{YFRsU2yGsCN}~p{V+AxsYh?+!vc9okNiFH`=JHT+kC4GfR7@{se^k;Ws4mnF`{N8k!q=SE0W?I9oaDt{#6v3K&;$lAa179%*HY38h8%0esp%NE1)Ma(##Heopjc&^SCwfs9HnSij`9>EOxJ&6po){MiI4SH_uO2j_v+&a#}i(znjViCQtp4%EJ<*nOHkm=0WbD&alE+0YA4;WT1`uN#$rnNXxWbg*jc{ka;l%qZ^Ky9{|QB8bd&43)4KRHK4Q_QagGFO9kh(<?pnJcRE`0IN_LCox8Q`YggfhQXKD)MOvFAG<%BI_M||M^lFiZ?$M%;wOd0%w3?jYhDb?ph*K25uL?*O!5hq?;bz&FCZUQgR|V_{jifXhk(^2cw$W8CRe_!9%acXZ!cIu$gK;AUZX0zOB5(&g#v3)NLD(Fcx;|&se+4$K9$xxlSK@CE#OH+s)%3-jKlnh)h!ODF(unE8S3HojbZ~5e^p&6=`+N)OM0l~IFpfi8NLuGTtVA0htb$f7C`D6L0A|`9PlsKe;R18Q5Y6qF@~rZxNDRu$iY{5Jb>XKTAB6=Bpzl+B5-3$RG<J@b>4o@I83%13w7Wo2U5sMRXBmxw&;pz{bVi&0Oj#&R$AfC3t0Z9<tVS8P6%3Grp^hl>TXGW@E|{nz9S=tvE1M!Q9iF?*SHi1R(}}RVi}tOsVl^d*Y0Ap!ux8pP>AHO!n^+uQIg94i&h)>{6*DFDEPtz(k@O<)!6AUwfoB}}7E5$WzQ=&B6PD>qO?Nkf`t6oLc34e}a)~&i=|&akGVWb?j-TRJ0r-$Y(QG_^a5E44rf4@|R&YBz?>!l09F1*l()4)Adb{nF1bz*BeVfv3YXKP;5Z8?1844L^FX%n;b`&=$d#=5nB-{Zly+b(@KfdC`9Ddv02K=I103*zC5EGR$199fle>LD^e&xcB?Cd*Ce~lAVRpJcc7Cgv!!haZEjmQ~!hlJs_XgE*&9qe3M;G%^|PFbZMXH-=ffFQ$H()VF>Nf5?rZfZoX2e(|SqA6mr)(qzG`!o{EX}FQmR1aI4yh15FUit>x(syoQplO*pF!u*HYAa@cwArLVt-%TlnnWSQ$14eBUSvlPpm6D%&%o2CWFxRlgr^vx%2Dk}*Z6`RBbtatFas_(tera9asZyd5p1fF!sOiLL^{S@2H<n?q9#p49yi-^`kQfh+S1$Brr`nGE3vtl4IHt|@N0FxgPlfaT0+m`>p1S8u~iE$pY?v|I40YM_y;mY+dkoaiV-W8u7<bZ=cMgE1q$+QX;a?G7}r>Ly(%44M70~Fjac_tJ@Fuse?M%<q_9~LJh8`005DJ!`A{f#Nr0Ag>%OQ(J1LItp@%GngAbM7p|!p`wp+4ktjCmD61GaLl9N@G>C~(WqgnaB&J7qO-7~)ea!e7-y*sWQt`k7%B$KKeHYG5l6uI<eC@4?$aHD4><gO6S@TfgqsX)Y}-fE3&Q>VkqH>RPmZWzehzl#8ZB76~#Xtc{~xhA>I?3t49*ZKz@ls(vZqW=|00v-pbi<x3MDvfcNzz|HpzxWoFA{2D{cy{4%iha3l>g^f0Y$CEyXyKTG1eodw=Kr}rN(UCT0&|-LQlLOfdi6?-?dFz3Q`6I>Pr9YFRZF8VG?e6&B4B_Jf4(z;klHD06EkwOjv7tzY|V#9M)|^Kuu?On($NX~qS^L_6+LCKt(u6XqN2*XbU(QlqyPg-kL8HczC_*rqBHCR%|0s_GQLa&U{*$&jdhkL)+n0U(H35hJF<%jeN*V>G!vE=<nz{Vi{&P<w3b@L1~i=u)<3FWpZ6y4fB2Y>M1xBY@bki4VyI@Ar&s-EG!paZZblDVjNo~_1&kVjP(^GOt$WwWMu>!-!+7)<)z*kcr&BpvtiojOkwP{TfJ9Ax_w;UJ{F1DihX`SgJ@`;c+UWo?WD@_dw3A3w9G<zej5*d<@{nkG`DiqTvOI6%3fB%D+$)gPE2g^o5=*#V@hmQAGn&{38X%OL0_-?T)sQLq1<iT{BkR|JtAEutYAE7(Ud^xLrdSsdF^Shb$a%1)8^vx{pq2$s4VS~DV;R+=OszdH*VjV5g*F_<X`hE73bmI^p5|H^{la;VpD`%plelrPnd37}l`wh=D<t38vf>4`fMPu40mp^;lRLOO56Kz53(4pzW*8Rj?8AeyCSXPsW;=C(iMxhEjd=fJyE5ToC9*WAj;bVByj3z&Jwo%cxs@Q5De8-;QthbV5151Qp(Xg+;NqIenP!>v8`EG-3lJ%6*BUXzi#(+<{A&x-i0+^D)zVgN>{2MX8rxi*@M+6vH5qNUdtWIeR||cvfy@KAPuy>gROY|xlwIk8b5e{bLV@GKh_H*>pk2hXeKC@P=)^09;{^w{KR>4x=TaF$)7S_*)UQJH#vlBf7@ZL3^bC@P^W-mO{?x1VxL1ucS8S8kY)V;WmsBuHNkoGErhVjChcsQ3E)GB6JblWUrP}`~@Qq)6i#8n)6xgPkO8AV0!CAxWJv$oF*a&MOKd8SJ9}Yaide189E|dNEdhiKs;yx1uW+B*dW0dR1ELJ10bO$3rl&uiink8tHxJ?Ti!Vo$7YZwG_B8Xhs$b0frRcHBs|AUnPzBNRfJ@Rae^Zhk=#hL{s`Mq5n)>C9yyp+)>8?u+7C3zSIoFxD-*3_qvGOcYUse>@0z7`Ilg*CIPS^wW<N!k0Xw6VZXPGG8eg>qe^dfXe8_syg6(OMlk1l||PLb&MB6TOCdpo-IH4osOmf!#34h~)BXHHi~v*9Y)G0LTXAV-H^?4I4kGq+<QO?3POUw!oWevAIk5Fdvd>?4d3DZL6IyKlb|=4Aa4b(m2-Q+o1ffn6swwBA$@bSFBUFa9D+G3f;+lBS!o*^sZlxVW<MA-B)9~`u!X@=5!En$_Ma0Ac>vkXkjZD>Ns7$cL`0XD~S_`<di+2Gy=+z2!8gLUNaza@y|;|zZ8R);Yz1K;oJ`$`4~F4r-{t<YQpV5YFN&iqJyaAqiwdWFW)pczdr`|N5D<#I9A`3)(Rr}-c)km5$8O@V>Lx8{(#T;RQ7Ia(nPFaF!mL}`eX!dwNuFWZXyy%LF`1WrO%ifDX)=d%)lKm^dePwaPL5z+d`SVk3efA>h1*)UiQBuyqyRm$bhRu=rh!sq!($U*tU=AG)KZj)Q~GtxRaunDO%bT!-Pe=XB86>3`n2qBaj?&VpbE>6KYV8TfJi%q{3py=JZUeC^J-u>~}gw6s1-Y)u9N&U&y@b-EC<8G%>%CvU^phkL-ijqhdHTX-AMGl4Y!Z=F$OD{A)l_7W$3-F=)*_*z|HxaI?`7Z|OK4djlgd{ZHw3*5Z1l5qudYNOfTMA`ZVe>}TQ%c#sK($4{LD0#6&fyJRYlbnx=9gk^igc_hK(FPwPPWaJdGqU@N&R3F&Wu`V$IiPZ2-&As_x=^c_re=x^0Um`qt`y{cjO-1EL1u?v6#D}!h8ZpEn1lZLM`AzgJ+8WLOXlSQ?HoO~kc;Tb8D?FtqbAZA7=aXe3IN)RHzG_gGrXai2%Dc0Zvl59-tcy=c0GDVs8z{657{MHnM$LMWm;ZsJCXACsD&Hj40TBqfIs9+-g(*BVGaOVZ9$}DM?t8{sO`LB48fm-B5UTC?(^$AKM-A*1_*H*;pMI(L6+NR{9P&p}4^!vG65@Vt09>L-s^k#my@-2}SJD}<L`B>ZL{YGZTuDrznRW!C?i^T4>puRB?P=%7VRRbK;=Li@Re5hCeq~}f-6is}Ek~ClDREdCJB^(PtV2avq@iY00GMW}^3UebiSy`FTJWP*gD;{#?^sgtn!JGm6YE*|5p;0c{-ptvvLFu3u-az*=a@mR2NHj~G~O=#z%_9>MhTk6F<&#lpvi(O)&=hV1L46Tl)f=|x5?(5om+SslAcAD_7~$d?|_E+_0YWYm(Kv~qnWOu^QbqH!OWR;_*oJ3L0vOv0@oW=#cV2?cw(AI>3$sX(Vd~1(*<xss|J>bOVn1`wtN&`U3a?=QWs|0Ca|7XFEg}-U<sxJ)E@AEF-Vj}oUtED05E=&RK_-6<pondwsnw}wMSsABSkv%Zw6R*U9?kU3RiM26-1V}NM^GS<mdDuF43zgI2ZO1y-Lu7@zpmrV=h}o%XT=tX6$s_QQoZ?$@KN0TJkxqSw<(n6WdMta-V#A^k+|16v`-gzb{58AmqZStYLS&OAsQ@mkDn=a|)={A^{-SXut`}Ue)jAlq`C-K%_nc<Y7h);d5pJQpCj&MCiabEx`}|Gkqq_EKhcPaA{_;V*#EMiIPYc7wKtG4JrzXQ7x^;C|KbP52Y}BsOEIb?~hduY%BG5Ql+qI5%e_THjg=e7RaFUl=9BR<+mdndf+7MX_xaPf~+pQWH|d{q%C)yd753E6!+_`S~gO%Cu0N1P_jH(QK`~s53E_T!N3P>8VKAO3B5t2EISKAB)bR3g4U7($<Op@rN3;Z&q?IIOkXc<#99Qtc0}xcK*Hghn?9_lh;&qlz=4k^@gt_iKT9+u0tANPi<L@PE2?D>;0FY8q>`}sK|lr}2DGhDgWUo<`hRQ|UXIL5ZPB}0>$i|+S5ya7ErkkPTcI2w@nm{{P`WNSqB(*IMWp=?!8Im;D`fM*BaL^H52?YegCkYdoM*k=P#y`2v-P-T3@2IB49nF^d{|IsV!Iwshx3?ujciU@o{e-->H{AWn5^|Vy(_=2MlXBuMb$pkQ}jhw`z;80U?jq&?~zy)Ur|+e<B*3~6+$kktK#~Qr<ETaL@%Ya5H~?PHKCd)N|2*aBJD{6LQgc*r_PWbHV)-{#Gt9sM%`Hu0tyKw1#sRtBfi>OAjpswX+av#KI)-Z5HN()9CoD4Nh-*a5$80-!VnA~2c)3XVB9|g5XRXvcE1Y`iUU!KDpQZzYG=$PfYiG5j{(>*k|w%4Go8yJ+x{TNu}1U7%)>+<Ni{Kp^P(pyJrS}KEnuO@pa|O=HoHtoWjXPkUbmnZ`AKHoLWKnYPlw=J$%rhrlv#H+2tnd#AY#T>T$aS&VvonUYK0n-&kja{SS8RDX@}p^L-r%lF!oQJ<){tqWNCcMt2O(;v&EfM3wgbxRQ*IDs5JgmUjr+&NFKVGu?h?T&Vk`qnLaMgtEEOSnfW5K(>iLF)9#q)E>eUnmVIDeCxQ}Xi_&lT(&Ai&n;J#(j3u={`!Q|IO3D=<-4=jdsDDM3=0=|>sxf15_G2WuX>3>Iyc4FpwS!S_t2t4KLL64?Pp}3zO7NU>f`&e{mzd`X{&^xi*%1*Uh5OfZwu~voft8g&5=#`no>pQm0|cBt9s$VKeb~ZVDtN{-X5m|h<)IyE3Z%RYIN_7;;Ky*9Z%1L>fRFb{azmaYIFQqSM)kVji}vRM2IVu!xLty;(L1|>Zk11rZUP5XZ+L(vMKEp^7OD}^QD<ikuWK&Hbc&^<B?W~Nc`Lw|xmYGym%@ln%CWKT0l9?9CorF|<p=$cQL@|4oDb%OcQ!Cejrt9vZxt$7CNZ?qdsU(7)abA;wvHh<1E)rl9$%=80e*o4c7^^GxC?!;UiD)*S}DNPD6WEa=AiN(Ns?$_2~<2O$|=zFyLH1utkHtN|BxY_@(Q6*A7Ib{w-8xild56&QoYB`nhBL|#LNZ=2?B`YkAdiftD^(rU5#6?pq6Cz>(V6r+))s_KCv(Lw-w9*8*l?%=Vtt6DK^ro`7_MJOC-a10@SG%MUI$H>hcZUh3-3B!fJa@hwzg&jZf6QApD4>iC!;OoiOHpxfHG64UL%_HY>5Cu@#({q7G^15`CZ44%|sTz?+Hu^Az$FVxz~l(7CRSn_XC5L>AaZ*2!{M=wx=fo(g*+5=3t792Tw5+Pr3D5pV7+5$i{6=1fP_k;xnKR0f+4PH>G0zDUL+Sf?E7*4S?<s?lP5r#JpUVjy+1bZlW}Jd`zx+w52MG6+iva~^-U;{``B-*a{eM7p$9FY2|Oq|bWk6gLtg3Y(R=?RI3+4~k`27VjqU-t4yh@9gtqSLz>h)kF3Ge98g`6Pf060NmlkbSe_^KeKI99<%1ei~`wSZek5-4Ll=;$Cn22X4(irHar(%ZZI8)k6(sP2sU}a=LawC#T6YPWQ8aqTPCzf{$4Ptf{E!OAKZz4_I=v{WMdNmSTqRpqABhlOxGT!jWmCxt5_p>FO({2^C{@HghbQYQP~zzL|KfO4QpeD+!~itE^yLGUI$l|uInXrzh&ibpsR8H8_!yhAZse(q!Ew@OSpOJ6rT^0;!%KcVJj`BaQzuWv+@Th*V=Illd}+E>xj1*wK1mqJ}tH=75L9|prS9|5t4I9m_K+%R`x*3RSI%>A$O<ZjS$VX==lT&Y$&Pg6q>r2?7--g?VdRm)&$*9cd(+!^IH-qu>c6tfTH5$wjt@y4{P1`jPY&137D%=dHE$c0>X$moCtN9xO(lsZJi5z-=P+U_vV!x@=!9WgLHYUYDdQ6QRp-M7o!7sp}%YkfR?|UJJTp7kuPoa??Xw)m{?6~N>_|fOqtfb7U7Z4Kj$F9uB?$3@}PP`*`EvP6lhFQg6>5LM*~0<wzBPmic;qYby8v38-Q&gARK2^k|Q)T<N*r53Z3+_3_O{;*49RJjwnB+EQUkVhT5FAUZwY1isgZ7Me`Lx2W#DXErrwFYFHgBJ@r0n$OW6;5U&#*!iYwSL*GLqo{TcYpbs+R1}I=E-$p*<-9QNs8y8%68&?xzc;$YHLGk}CQ!)sQirblRa(^3rUug}MD6Vw+rh7OX43L3<k13PZI4aYYBDfM(*MIP%&DoB{HQ~YLixoOlmBi8`AJwrtL)|*x(4vF19>JlEkZA%bQ-&^%QY&M)9GCW#Se!Yqa2%DfpOU_A3H>05#o2-=5-5Tv8F{hM2@ZX)Mp3Rserc`uP)D80bvejOpP%vre%lL__-U_(`5mr}MiC5xCKC2xN8a!kME`I?UpLG;@d<iA;#EW)Bb)B0C@bTb%$A|^%r90wXMVXv|0mjw_F4@-Pl(0Tn8a_IGP-dU6EJKOJxn+%oc~waB-TmQWzeKE<x>NOa2Q<La0i5+A85B3bkdb-w|R8H5-CGH5SPA~V$8a|rDMwWlGwUUQE)IHvRJpd-YD!DbUEW=RQPL>(pA9k>0;F4vx_W|jbsBar`|y&;!QUbjZ3iw#Zv4hEOm&P+nu#TMBC2`2}Tk(WJmr7(o!|6|9jq#HHRO;9&a>ex`uDLGQ2=`W-peGT}po_P+VWa+Gr0j|HS|R21qm2K2U(OA!NPRv8Y-RW%>x`XiSn_3Ux_!L&mk(dA7w_#;z6_nD>n-5jgBD6mDfx;EJr?*q?6z_%oWbFGIwiXPdVboj4P*sa2<xQb08J_iM)FJY%RDuOSaUcaP$&SS9=+G>+9QQFb1SSCWDC{O?TvSPn1voW59WF*-azl@X=wyo9XQr@3twb?}|v;AJlO6ojp*t$Gw0-_R8pHfJL?XsMftZ!GZ1+6h;Onnpr+SASJr;&y0jalV?!lIS?#n#93;vq-EEUhSEKV4We@qB)u-!>trC!mA#)PzsEIk&xKI+%-0;p+c}FPKO<x0FSH!Y+_cbZx4Lcqi@zjd~(=T-Fj%PZ;l{ox|*}W$F8kvJWYHsEmj#0m$l<4Nl3$!!UJO}J})mB0+G;die?#Cgco$hLEfFuo@&&_<oWtl4)vn{n*b&E8R9nBBZ}-=L|+=B4%$RRHNr0{2O0)<Q4SyOTSWl@rQ{Szu$g)%I$Die+$xtL)7pP0gM&TZf=U#e?1!3XhiJ@(GE2g*jYvnh4hgJW?7g7DY`Mr`y?4RBosk7XtAEr`;zj0nCTETDzsDx|P_>P<7MhYHO`hzIc!p5eL=tdN=D8kNsc2f6;`h>eNpbNY7H1`ESRagHjz8REYNMt5x9PxDzLw)Tp!wxtV;Yf{iq^LhnCSiyLX$l=Y)i4eQtBb@dv0m?1y22twen(Vtg@UL0FM*5=|nBT03%o-GO__`CM?ziDV8@|%oE|E508oD4{Cx=w%YeACIi%tU0JMb6E(3)U@<{|%I50@yhON$AFUD9&JufoYg2vr{pf0pB(k#qB&v?y(LO6IO_nc&vH)%?JOKak>q9h--zV6gLc$hr#$Y?j*+DUm%?bov=f<!~$)`N%P0ULORE5Y9V8yYXX?L{iqTnWNXXD35Haj_vqIf`zn5%$@u*^ME$HF|5dCJL`rZRjzTf|`f=CY1O$DrF@m?mGnu+yX{3n^$h%)fggv77CfUNn_=7nB!8o31Vk54y+B>PbGhGWz^9$q&CHYg*A>3Y$S?T;YdoVq*cJ2kJJNY+T<|JTIKfPbqCAqgMl<r^{xgY3r8U$v{msigZXauu7l|EMv4@&6bYkePcmRu0X*=ki;RJ7cQ8?w6a=~Y+ntQziW1M4}sDok(U}01-FG9$F+x1JT2bz<uFQ*(ykb=hEb-(YOt{mzopK#<SkxqKfB~r8n~o^;!D1&z;P@_yX5SL9uZ3wRWh}QGV``g8Ibt_q|m}2h}VWZ?+N%+3mXbMw5l~TC+JulZ?&L?g$OM&?Gj=XRdc?SIk_&tme1If6l*FAX@A$0I&c(<xAA<AE*)Qg(D;lDS`5S-QTTGHuV|jkq{<L9!DuKo2@YDB{4eoHrLP>p`BpLtOp+yHR)!i@mAcIdiSk?x08N2hs|js6dF+DKoWoxr=D$Uh9W}J&S5yN49~GW(r#|YApTfyWP4lp6kd@SMXh8=^hW8LdMGooG7UO}ReTg$6p7tN822jsx#nL)tnJCG|<tze;_Ji%<7o0)UeYEM#GBRoN20E-$i|_YkZp&pThDIR!0MZ}`C4?}Vt@UueaTagbvgzs)oM&+j&om(e$MDPX%F&?y!HahVYM`QK*xoR;WT({VZk8H#1)`AN&;v4LGBg9i8%C%;H%IlzQCvK(*e0fnmLRi|g8G3CwDep+mE@ebl@zW3XChb9(G#Ki4dgxyglpGxl;G9z=z5&GQ<hF^ey+3@<@y`q7vr}DzF}Hsm*740A|(zvC0mn6T*rkJa1(|xw1ilPQu0CGY*ZJQ0~FS@#0)Agima|gK$xK5GI!hsi`(m-q~lZ#p#zP|V{z5*+({=0Sd)H1oilFQd|rEWl}b5*^|DjzSxFQ18$OQdnU+-YFGUcnOQRmCM(YAJpZ<6@pQOk-q9bKXES2<0@|}rrfzHus=xb3E{2v07!*rp75!EoV%|TUgQ|Ky4W^O<Ux#MjEE+J~%t=hYaX`dnVBxy5%)>qfTE_|X(VmDufz;`7KQ@^)0Y8JjIYWp=#6B;#KIv}~3NEPiHmePmC1S5v_sD4c>uN|QPDj+MU$2D8Z=SU-lHuOssZ$CtwDS|R0L+CFJ;T$#XP@GnD`f-Ou6J4O9XffjJgjiLww6B<M=M+g~MspX5BYi2_WMtL@UIqmUFE5Y{WMZ(^xW;e<2`2=y${~AG5zsQAn*j5lX22R~L)A^_G-a5j=g3H9zU8P$k5ZI<^9}PKP$D<WAmcW~oHj6|TC~4BGlgNGi}aicFUV1y*;lZEoLCMf1sddR>EUF~={%^>6yAFl6?E0+XUBUW3~wobN2Ji~E$|zc{tkAw#P&DUHx#WF-4B(AA2zmB3l>p|o=+HBd-2Qpi6<g@5DDkJm(#W4!XAgCIHnR<Yk}u%z6Ap}oml(zt2(o5q}4@lTHwuxnW8r&h9z?J7wbA+c631iLK42d$T33XJ%S%6^aY1%u(RH~DpJmaa+wruI_4++4Xu*XkxirqGr!N!1dn_xdvw~N*V-E-a)(kO7dYl_02_`Tbl-=&oOIAMQ)XXtz`qpO+WRGg*qc;hkI}Z1E76ImT{qfI2?;~P5C!z&M3J+FY-j9zXkrc)WY6!u@u4#u$<^(a_T;C?^Gm65dON|!9(o(yYtoMV6-DoP5>CUtN_Z65H%5;wK3C0E`vm2_tIY?|p~Zpk>;76yu|z5+km!TX?qd#B8?tltp#jE{CLdtV*gT>T{@MWWm8f~bVVdD!VI2U<b!LXg(}Q65pKZ?SgzS`qJVE_z!_k*O5_;Izq`jR4J5l<$2LN}+>EzA);D}h6CdUL#nM}TEog)qaAKU$gTx{&-Tmn9cY(}jExx3TpKK_!mL+Z5rV|RK-O5emoio3$72D%fI_5J6>CJyH85X84C-&c04E#*m@C18jIu_py>-9xXS$ZCj8Y9+bzYV7V3Z<~tP1NRn7i2|vdBq}*Z2LS0|Ca?>&%^T}&r5`lNMVc*FxEnKM1h`3QSsf5Xn?e!sFmC&BoQxbL#S1wV3D@*_#C&5$u!%6@yYB?uje2GXeyRgF02({a)0r*!rlSM$VH*ltTV&)~N_xx+)S-xH;{k(WMGI0sY_(*%3|yryCF2zfScV~XVhpHQ^z7m$<I7~+#(kmKV!)|be+W^9A0QueHK`mx0<%tumU$bH+XHE?Hnoe!$D4BnIJP<a!ka*Qm&{v9<AXKs*PX0x=Lk=31wz2-R=gli5(pOA1)eIwAH3lMW#N@rSm;c<o1$td>1e*kc-&D8W9DktO;M5+nBvoMRra;2A_&1W5P_^@Klle7CsOuiVmGgEem*9FLVFDX_K7{oYk&lxFkrLD2LKSe{D<J{3Nlk2(vGk|lc@rcqzSF_Ky9{)tb{3;f^CJdOUX&)w58)-MCNxj9_lMUZMMypPUl>XR-*LLqRKc+1PrP$KZ(?~h3cE=m_gfn1NyAr!g*h|xS+wND__WH#UfZZ8|QV^X30$D%!|oLd2Z^{qoC*+tq5*Ux&6LMhw|`zxjgaKx}LZm9P;oohM@$%z9THrVK*-ZeqAU>{y8MqfJ;06aU8rZQ0R6t^SQ<n?eeU0q^Eo?KXfaR=aStCL?6iS5e6n|^c0^8dp@zZRC820gC5ED&JP5Y8Q`9-l&w=}91i??1Pk;6fL%v}2EPW=ksk#p7=pzplw94V#w^Jr7Q`a5dm|ng9kwvfbH6~)!BAT^eAg@b=@S-!lY!5e>M~eJmfRYW!I+AbYockK76L>juuo$hgoq>Ai4=`PQ?(O_s*A=3AjZf*({*eZg3L|kVeYMgNIOBq8n*y9FnCHOFBiNjRhXR$pDifueCzzM5p-IKE#MIKHX|p(J+w8>t4Iku!7j7Lh0N?>QA{5O87z681T*xS{DI8+i=ASwCx^w#VwCAc?HOd{ItpHvZ?bWM@B%EX7#)pX<$=6dZ2L8@BY?d8e(E#Gr8z1@CJrM>eY%d*iuFlE_gf(g`y|X7t~(f`?8z%vp#iDdo8Nabs0M<{v9qKWK7Y!8ztDJESeORqUp(V8=BJ$-B>`H1R7jaFsk2Y)Q-!`*s9;pesj6RlI7u=jcVin<hIo7qwLZtVXPO};73QDHh^^0&KoKyAhD_5skw@hU{of?ksaL$x=aU*%f!2D^%+%pcr8mm03=tDo$<YDhnSJ1sqo-OG9oQ(@)wD>EbZTI`#<s%K^Lqo(j70>%HX%2w`8)tNUvFi3`dBF_14!1xJ?aE4kMm_Qz9W?Z3FtQg%K^F621DfEajF4*mL<@?(1A#jw%f6&a3j;ps{*>?r~%@ra518Vm*#Brl@}~@h8@`v54Bpii|5}Z(ms)1po>9)21B&sqE6)!)UysacXrxuy(gwUA{L%zj*?H{IXUgTzj3lxK6$-}gNO+)n^_7<9otYuMLdfp7@ap$n)Lse3Q|YA#ajY$O7ii84+K+;*Y~Gd&B^Rs95Zxz8yuD$#{SgSCR1Ka{tXLOvcF14oJmr^GkLZE1a7Cv@{Z)vQzyqnNEhFmkNK?i7pqQ<`N4g|#-60X=a)b1$`4laDeKaP>XOZsugKZ!?aEx*LjFW(vUkN}c{)h*{9GM|py<f(_p~1Uj`bvE0Nl&KVo^Sb*+tu7OWn-kM6-bmf>dCskXEZe@Xt5=3>20CNBg9j0Hpw^0FSBhF?9O7)ZPdyN}t6M{>3*7k*(YnpEOQd|4ka*x+by3*r~O0PFY`bjDLFk73wpiPBV{Ii}h}veyy5omU7(Mek$9#jqrUWK)u52Tw?doS?hFMUA}v*k8#_S=23I}xJtK`YPI^buch9EmxroHO`Coxw)KTNrFn;N1YXK=uC?{0Dylc$;@K9J%1SI3EIlZ9CNnE8qt}?dZtK!2pXyrca!c9YqotLYrOPZXJ>oK7#3PGBWJpT}WQklN%M#CCIqh_q;%GM;ctgMEjGqw_0x8s=h@LiH8mqNa&W|CiJ)ySi{76aIWleqmM}Kp2e)HE>S(3tSwG~S|78$^IIg-;sZMGbeqjGvynzc@=zoj9jw9irE_DfNt)A*gT^Ibe^ocAMsq^qIR30q>;!5(6y${jO5E%u?+(mCk5iw?-AuQ*l<Uv~|MK)BXlz~x!n0_d~!HGei^DS6PV9*BjdK_%}~;zFSdO9rv@V^~U{OG$r99Gcp*66PP%F((U_&moJmOgf{jSfYPmW^r-@Dv=vDdvDb4{##4C<m_U<s*lc&$9Ghs^6o1=YWbt(#m>UNqMJc{{lqhaFtcAhdvUZUyg?44G=n(Wy&Uzi-B7KcOG%eh3^=bf_Ri7ExuF+?r0q{7wIlcJ(-$3T6LZ(zyP>t+UsA2g7`1QePa98IH!z3_LhG<!+iIuBDRHGx`)+5&w8k$nLc-Cp(V<Dn!NEcO;S-{)DJ;ob-9=Pt>|tUjrA&S%A6Kfmq#CvJ%Kv)nrJ1Fh|F3tmu_`sIZ1ASuSl`-gvXe76cY|7t^imp9<+z&H4I^QadN{eVlQw}eaw~6<J~4k7I!%V5tg~9HM@ehLU=Sn}6A+~miAW7&B&WO&z@f&WE}P#7Z><u?eP04iFCJ8<QtbTVQ0T`zY0xjJw7w`)zFR?l=~7JpLOfowD<LlO(2>`2;Wf!;(&rD@o|T2u0MUrSI?TpLq0mL3{x9ALRm!7?Xf}v`#a-t2OUgjUp+InV9`(Q!0QMme49s>`f-S#OLEiMv(0$PznG+%p$`-k9g=&jDvDuq{B@~7?+|>{K@-l(aZtMyKZ<FYbZONDNAK{KUn8P4AF#?%027-t?S`<Iw1##()hN~ugtjrUTcv8qM<@B}rwh*S$sQ9_;htYI6E8B1m$6&e&at?MM1~BhgeA1c4yVT5nE6f(z!tm_GwZz3RJ)m<%kc@f9szTgTM>_a8Ul{%*2?VY7Z2%-v^;whs_jkiL4yUdb_hk7Zphj~qvcaO{7xTc0a%HxJjP*+mOWL3&j?OIdFlGG|nSrSp0b3(do5s8+K+KK_8=?H=uI$)0LPaoV-r3p1D*z5$gkGt@vvtAsZ(M}9%<M_j74i+@`NPlX{B<JKi(~Q2I4Q?iH$f9gbx+JSLl2QG(@c*hG_Y)JhKxqTt40f%T!r-}(DxwHEPAE?yG79YItsV%D!_bRxDNKpto%&cK}SXunV=h*t_9Eneh(%wuEEMP0jvOOC)ecY1nqAwQiRnm8HP*VjIS98=M=JL;?qgi66{}S23%oMPAR<{EEh}UWwKLJreqe~yg;hM^`^?Jt;=J}d&vKFNHVeaBr1_`xNw_}ToLycT!4uV*Rhu#0Nj@TDkSuPFlsUud%6e}=nUMjf@DWo1M2cXrYU$9P?J1z$-U()MTQgQat}wbrIbJ7nq<@gl7|*$?xZj1lX-W%?3Mj-NfQIUdh{30H;&p4rFhW)N4y?0t&J=%nu0WlknHI+Z-%^Q-UgHShZp(QCk-%Uic>1wsQAJ1LMuXJ!gO2r0JDJHOU^(RA<I_4q7yI2T1qyrg=87>@7F<xvZ=>r=+gke`mU(DIJvkMd!DIvcL?0g9~UEHy8aKvXWv93Wf|Ky!fMqkR)yEejcPYP#YIn;jlW$58F~=}8#xr<sD9iD=KY6?5Qg}k-8fT4`<!ZtPs(hzG<r$;nNou60<Q{-`hi(j&%&HP*{13wey<Y<Tp^7MY~#~DB#sZy+A-5xH=sR;17L=`0#>kMm8OY_Quv7hP-<I@74pb;d@!TG(t<pM?+^Wrkr*0_(cdYr@@cH~iuJUY<LuSY9+SS3ah~LU+_$OrL&Z<mS;)_7q7*39nap$yN^8eejrk5gK5Esa1im%uAVWxbK9Dof<v1oJ$?BvGEaLK&zNfy@N_oWY?17r^-k6tsp7t{oO41rUlJdo&Ewt2GC|bSShM%d}o^8o>5aqy_n&qd*?v1IIx(;pItynv|JHRG*cV8fg6dM6*biC(IRD|8z;{%|+vCH?{CjvG~O4EskEG7kfw|M0W^3xtP8x&k!o3>bVcZX&fRTn?1rHw+gKEgLZt|UkG`H`=_8I%%)Qb<B~V)lra<yi)a`?l(bE>ZjwS-wPAgh-q$iki994JpX7wMJciUUaLPZ+Uu2=*E;bW^$cry?)|-IcAREQz9TvgI27K`f9<FR>i0NDQf#bh0lkL%Cr2`K?kIMx*WrUydeg0Z?~I@mg1uE2<^}ok29G-b*lNG*Ab*<j4xk!lB<I}KH&eox9IYSjfbMh5#DXqCWWn9k~0`q!EWf<7+0itE%cn<pO-jTrBl_5r#IxDTXL^ahJyLvUl~#qR1pvt=CSZ0-=xXe;~B(lgw-VVg(I7IPrzM0*0h)PxOBr7QsT$QnqO^0Gp6w-QmaX28E>rDq*Yl?YBo@bR~7Xwv8D%Z*Ju-ezhTZ+&ttJ6Rr}nZZpc=40fdR4Sa0+4`^8q5<{*>c8x4k(ryZYpK}4aAKV;IDZeX8=QxKbQW|Z0iW^&PO<L8{Gk!%&odTBs9<JxUAh%qN=rw^Ibsi+`6%y!0RiW9hIF|f{}p~9p(ZfrjZj$W~rcxL{X@!<jA`Uzb2eA#))caO{Bs}zaaS`<#R%b%rCcCJbml02x<1t@t?t6ek{8C%N}I(^=iY#LmGGfOYhkPK(&Q;J&&xP>f-7^R>l1zP21Wye|g1>use5RRAv9v#%9$^k@Q<u2Rfkx@#=mGF@Zl#k)I1%b6~oixu}*0YTyRO&Mg!uz^_2Qwu1{gT+h3mc7XfN{qrD{XiKp^T%oMd0WXatrU=|A>pwu$@Cpqih>wp%xx9<l+c6ac@*^U!}+gc|)fjOMTQsK=4#u(U=z+%k7VJ(2}`-ip(HLH%59~r*Z-`XBMx=&-i|ps|CX8-n<GWQL`4pUZ6T4cSOY3%%p7)IUyor3}2O6Hiix(13!SwSfD%bx}x$_iuw<Y8Nw|`wA6$u>3<q{1H2>nL~znSl@r>AQldj08ICGT@ZdLQYz}c1olB`)v^B>Oq=^kmn;Wd;PN*XG$lfMaK*&lH@9cihjJGC0AsL65ag9ThzS$!G@N3E6|D51FMEZfGaZZnZR=ru)2E5$0W*(K>ik_rS{JpnVxAhCgY7_fHvdy{OJv!Yk=3F1338dpm%fU<^F@1o@|94MRFnng)EesGdfV2oh$S6OECJSZZ!NcIRV%;1&*h`lMH>VkNWs4b0DS=?A5E011VgPZ8Qsjgp{vNUiK!Pj0GR<1e|7b{)v;(!J;vo?bnG@s8IGrB;_|&Dc+QoWx^%f7tD|)8NVIQUU245Ep)F{<6Z^nI#>{BA}Hl?-=Xh#}RgP>sE>(KLZL#;+VRY-BWjX~=pEW9blspY&xH!Xw~mOT7AI)QlZ^r$`qHe*kXzMl@f_S4HE(?S|2G1C~4!X6aG+pjWac4G|`j~U7i7R-xqH<ztj8OvGc2t9*}e5o53{|}ltjAxJ*!<C5}NtH$}MBp|X3VUQ8o>@!U#=P-u_un{JT?aH71X)Mqq7J)kQ)3js!8DsCY?d71*|b{jtmEh$bfD8_V-X|)&-QIU2^a|!l)%b=e{VHl)RAb`9uqlDnu3m%KE1UxasYK1V_>wJb2dIN5Or<THQ7RG*3W_!>PdD7S90{Ar)Y?q{h*XF-!l`3@Mb9{BY474oF{K&a!XfX21nA$7>5a-LX=|Zy&t<i${#OH$ehuTc_adb8SS+}`~Q<!D#buZy3*MlGFUJZrLzi1NXA>Ta#rRgt~Jph5%J!{iu5^<J*X@X;dV#kw>Qie-+>VI9u(iS`pzCG05uhuJao69xaLqmZ*Sh(muqJYC7uW;D;xh($o|F=T?1H_^EA;;NN=L<OR1gC@YF8jOb{)pz9+0alX-KpF_Fh^&B}Z`+B8Aray^fjHBs}2H$jg;mRq@@92U=E-Dgw~cZL6Qih>O~tgK^6@#qJl24^h0t}7<}{3tn+w=xJO4Mm^C|7x%g1h!1NRWjoiRPM=b@N~hoc|rdK&A1Pl%w17+|HPm)Bt2;`^fun29qjj_qBYJHI5I5=LetAAyh0U~G3lXRfJw`gd%C2c_F1b_Q|hG>N+$1J&J9sP<SC0>!J-0yOPA8Q;9bIBm!%Bp6%irhk?mRm1S6oAEUB)bEMRU`K2uO(&3n)a0Nw$uiH{pcZCSk*cNLH65QCZYD}Rpvv-2+X-?<5tx9YId2+s}tF&OjGD`JB>fHHl||0lAi{BnD0TPOVzQ{y~j#9xA>eDP|O-wGL|MfbDBShzm+uBi_m^|N8}p}tR!@<t#_4M~y2YXXt;9Htotr4<W28W~YU*Dk6(>ABBM1DQ#t&guQVE8JH|EbS&}TnBo>VS%yDrp(qZf$$L9qfW1MeMM(PJhYRiMvv&Vb8C-+VVxK~$p;!?zR}|dQ5Jgq1q;$l%!KoTFT4bd6^Q2yIgHMgcTd7v#`IwT$@?gv1E7yk(|j6V_91rY`0$_fFdZ{n)P2|(Zq^SYDYXn0I>)2wv@@U%6UdM)NC&rlUo&=tS(=HrbphVyr2bpmF|tsjsIRk_%~UEXhc-TdsErv>8uG`nA5K2pcv~;i-uIO@!uhdaGQ_VNOoR2`U+C?NSmLH}3PdVum#A-3Dk>Dc?6!5A;8}R2da#C*)8Y7DL%OUFnMS%G_@Pn0G0!(LpDm-<FgoKh$n@}_wB1GW3`Q{5)SxZmzs-pij-92{=1I?2YrrOhXo{KB)_}ZNOANIgSsI#^)3rNnG$7@sxr_k691^GA%f1jGP9;#+p*6I*EfwI+7zKOxkkyRS;n7v(MEGY!+_1o;Jj6gN<TULZ9vf+cr4}^7j*k}54Zn~I^J56Jy8*n7)ondLw&}1()Z)Y52TIAAc8gkN(V3cSTz8NGn@}7Vv8NCTk!|`TKVj?KxA0{Hn%1A2D+9-=HPmzv&LPsh{<noix>I_he#bw6b-?^5p~0~TdtKPKPT5|5WXrLM6knGL0Fz&Gk@X5bjq06`NlV*9QoiTzcHKo{YIy}cT4QgME_vUU5fS$o+}uxGj5T<qO*ZBk<xhd<DpM2YscbM!$t<ookc?$!&CKyE|7XHYMOzbEhg}ryrL*Ukt=GW$!P;R3v^+M79_-u9hYiy32UeODd}LJ5(-Du}&sbK}+@?nmK&SOaQwmDL!k*3g76f!}d2a^YP4{%4B0bt;7bwHe2&zL`5|jduT5O8`vV!-~!55}1$<>_A&G$=T9SkCmi~mSVu0<!BGrYQ8Pz(xPZ}-TBHh?U%z%k*O9egW-Q!8iroHgs*=l5kIw4E+sctTU>1-Bl`kdK?~2;4M9g*`cW!W2Vc-*(gvtNOO2vm5X<XEH%{8`h{{yY`Y;)n9aoOMQ}8wh3^zC2{uh#Ye@O=<8G=%np(of`&Vb3c+U$a2(&Swwh0o*hl^@9pR<mM?XPZj4_wqEw`^=(RtQW_Bmc0p>uPNCIgj`dQV6;rlBx2)Qdyssh@Z%zvZIIZ8<9jP}DB>@SZEuaEAAkWaxw$47(<r^090?4K#oSDr*P(FFNR>^FRy_#Yq)lJnU}X9%G&RV?eX3w|*<*0Fv|7cR#boZ#Ug|llf9Y%8x4FNw1Y!)hq!O`CL^5x6<M%eIG@dbf>4{Yc9&%*gI{-#XwVfMu9S!Qq8i&q_Rt5aq*Z{S%}nZVe<ClXnBxgeeCfhOlFzu=bR4!?3Z|Uc3k-rbg`+9JLwtFPru5qjGrtLqncML5D>dx=m?)%i%<F-uruj5SZYI`6#*+ycoyKR2$-IP8D6`a`4xh?x@MEE3@HN!WKnx$Ou9{#Ae<7Z)6E8S`=A0X&x)kJg-3SP*IfXX$s5&@om7$z**ZiStZK!B?s0!7NmDCb*+QIMQ%1n)`qrj-9NtQDKBiHPk935Sp8;HC0t)GDCO9yOC^-NUM%YrEgdu>{qVJ>qV7f(ZVFRskbwVAbc*jmrC4`U+0_ZI(A|hpnY$15^{v8HoqEu-DS^{4J33F-a%~4<8<j^pIfHjG{H8&at#&?o2zbeGma-w#|^QD`$qJ7Ql*%?Vr5XB?)wMbg{%pKYtyY~>mdpR#`S`X4e?Xlz6+UWHdj!n~IXG%CWY)H+Kp$wBFBQsji`qW&J-pG`R{lS`=O_4R&PVaDuVll8lB>CB=6I)sfezAsaKjNCcvMo#$w~+wn5$$Y0hLPW73m2dDa<s+F!Qq)2>e?+~feN?H$f%$KC-Yzv7R!fH9}AO}NPusV^Gmsh^Ii|VbOdYIxu~lie7%wC`(nk5_Qd$c8?2M!<eo#&YdVvG6&LmB<k6v1!aXR5jdbA_n6SYiVX45h&FxzjV{`jR^o5sy#+L5PiXqr(V`{_YUpzh#X8B8n7sdiY#j#oxkffAHO}!$TN%3eYU3^HWsEbsQ@Ua|+%5qU*8jw(7E<Wy}auOWRPG1RG5I^a=lVzDqsUK@fBhO8?%&t^Gv+)9=z$pdvV)1H5LGBmR%;wIdHPQa<Lgnqa83T&}^w-HXz1XwjU5?mHUx)zG{$c^7<uw<zAW=mDVL+CMlvJXCsB)#imz4fC{6)*iaLvfz*R_tbi}cN0bXZu;zl*HA%p6SgTGu-HL0WUWI+$QBQ!eL{{2b5aEYuU$M6C(~f`SEBRlwoFjK`t`j_ZiBFYYxnh?|1p9#-XnVUo!X_h5s<cwu$E9x-{VLXykk!h#iof;L;!60v_Pus{?G$DgT<wbivzU5=x^mrftGqYQdy6o_SkL|`yrG<cgAL@AdR7_1mDq)hD|__Ij@zh{$t+6!s%E7Y8^LY;~1bcA=4ul~Nno>Pc7wia@SS*qD^Ml+`-g{Hv57C-OK-pMO%$lR<qJGtBz+b&&h&CN>AxtDdZS8bFbM^&w_I@FIP8+td8>%BJ5-tXIL&EI;gD3Vt$%cf}?lmvv6>63MBbipoH4I-39@%5gvc13JRMsEF7n`)IY{xTEvgEd52>+N3ttXtY0F@AlPvTin0hPy8HfzjZ3%6o}w3rNm1E_%q2l@myC8oqdwiJazaH}?jnVap)jrahH1OpOvm=RZqUYP$NQ7c+alHQDawlYHH>0fVPOo<wTYMVCb)g+$m0I&l=LfP!hTjA0~jA_4*v8PN{VK#l{}M7mU?WZjr6Lm9n86Nei1+~ftNHxAUmpM3~QY(|YZBz1Kk{m0R5m@cG_@;W!KiF_fvpjUPv_ArNqwAR>{cVL)oQdLmXBUzm>8LFeG9T6!>3v{dUBStUYGz^aw_ZZc(=GY+Nvr#1`M?=>L!#oWfL>#z-2M!WD)~d1L5q2ACU0NC$4-Xq0A~G~+oQB2*Mwkao1Q!by!*n>3^ch*oNSrq1l!#=+lB^;e5>8{C2BX1%qAC`Oid@99p+J_TDikQBq!0x_L_8~|4@1#G;>>driV)__$E(?aK_~>oBNzU-;Efz}$9P2YdY7f`U0n{f)Mn<joM-RlH&Z%iE_ZXLe9OA4|G4Z1K+edq^!EHO${D{pSdh+An__WA#*Q>*o<on<$pdt={slHLaG>NZ#w@f7=QDgbDEqS3E##XVBh05A;opTBNv!`T4@Ux>joId{gvnsQgH#wED>Y-B0MXl5#mX4XQqCzM$Ff6{Y<xG2S9cgQV{q2Z&;FQpQKG`^eZ#q;Gf01m%Pt?0Oui&n?+-Ll2CF!N?qX6$U!5siSJif8kZ;t#cAJu9*f0}seT027wb~g{qbgV=Qb^t|S<$R?-r{3tByQumg&Av^R9*IGY~L&yjAk9e94!iH+;RM2>!WCOvevsBt)@0NcQ@%UbMmihGnqK<{6@ce*+e7fX{dpmMNy0Pm)Bv9tNYr?Lfoy}d~=pN|C4uq-C07dx9yn@&V)IwV{exfdAM-l!iB^^!@;0TDj-0pfS@!P<bv*~f}6$z$+9dJR0V{{RY2G{fH|L#6EGZwfx#q<hzdqpJOY5Qh%hWHL@dT&Fwz5t1&q`&p@0m|1BLV1tkqdAW#42TKob*<#oCAqkwhXP;FB|IZalqtDstoN$xwhu^~`q7eW{>wQShPIQi1u9JUkKztqsam9;!6*##Cgjoxjc-Y>}A_RoqQ(nEp2U<U$RT|Kg`roaly21l3l>g|gw1LV3*fw0R!v{Bf<a=sEPNsgmS0qw}OEj;(dVu_Gu$)=+^%BZTpjxuCTQIjIh@dp^7RHhkaE#2a_jjs9^wa-8p1R{o~9aaN>k`$C|GL;jlfXwcl<J#?qN?PM3dCM?e)Bel}>N&;d}H2}t9Wfc8nI{;4B``r^q5nJ;khgRaIRaT`$P)DU<UD<4151ULh6MCA{@|%y-N0eDu5}OUe+Zgi7UCZs3zk{Rc=6U!rw|Vn8mTVwx>KclB%1!jncdoYwf+i0)?YYs#s`6Bw8;E^V2)20bu^9gr<EpB9GV{IWZ8_u(bCfCP(q88Jy6c{}4fCF+BdhdDd+$ElDC5k=i_T<aRf!(+`&8PG%*@cUT6gEtsh*BKIeONTY`62;l`5aU#o+HNEezS=?g1Z=K%k*}aotr001(Kqsrr##78u6K<*ja!yVvq(8WP~&2g$=-n;f@>49dt;(_PkHa^77zaY0EovMUM4Ymfb{%fGVl4DsWrm?<D~(es7XW#b`6g#!kO=O{3rOA3kQK8YaqbVE?otgckW%W$SFa!8jG((JGH{6t7%JqOaYEoWyov$bqt)NjZ2Ber<a<<yrNUsY^|o2po=Z-87dN}mUmw0JAuSqwJ>EeWf?Hc*3{XCIHAjhrV)`nc$5wJMaVb%0uWSrv;ar54RRU|9!1NLc3OElgJ2s<=FW$+UogFq0|qs(3t%g*e<i4-~~QRWVPqj+LLC-O*bcC#Pq_R@t*>XT92!ajHxfR6{@qvfPF^w3vpfA$MFO>%v%Mf-IE_iv<GVqj{WX*;|hS1%+6VF<<Hsr<(uR7-Ox;(%qXW>SEQHqwB86?>9QHRBum`P72EK-LbJX%+*{#VFN>rEU9ZnQmV>@{=_HIvs}u_tXywZIdf_=XSfn*<uR6Yv3Fk8kyRVMr%p}3tKRr6BOs7Uuics~zFmnke(u8T#%0kjE}6+Lwf>$me|(mu(#3|CxH0Yrnw+eJ^~{7uB<M&JVE_~k4^G7KfIuP>1trrwdquWe`~}7<+HekGJBO;D^pc>I7&-rGS($S}r)G~px_)AEZ<oyKl>u^wAv^)Nn1SJuDD*gLv+OkFAX&|{J+wolVFe1B^hqi0(&7XNP_y?pc_Kp?$W&Y{(vq_;F>zeXn0UN)2BeAcc!j1wCk~;Q4Na38RvHXVA8*V;oA{vGry`B0uHF9-qI`F=r?A?pM-FuL;cz0#?$mNM5nPg3k4@ZE<o~$?cGf)C#0J)d^1BlF2W$;H5$Ab3Qbravx7&4_8^nVl5n_r(Yw%7bU>eNvFn=&H$G=E?K{FMI1y16GQ{DnzTqOPW6Em?dO_|~~examm0_pkxlK#KiN^jxMNE+Aj3=kfRJXV>urjcZgb<_*aTyT%%T$T*SZ3E2cKo>BiUXdZr@%It<9v5?%kd&akU5xak=qn6jg_&bhjyXu`R@JY3a1^(-jObqrHv%5}RKo~dhNX+T?`|&HU(+~0WP-(FCq(?K8U<DRsD;!73$1_`qS;u7KaSU+Ng44-oQyaSN}ZUE*h*vSAc?{Kw)RPE8*HOn`sLMQoB<1>gy7Blt#NL<0(I$s=;O_+d7Uq(cziOkHrX3~m78E$bSibgH+QGLQNJxzo6iDH-ureHyWH7!Z!-$T&Zxq2xE+!#WuO5<OBs4O(YDJ7V^iG9Ol2a&X{qt#U(KNn%aUg)5!Ewz_@zA53R;sc>VYY%%QpnZacf&&%CwTaTT;Ov_)>0{DZu?O<;^tD$Ue@>=6K!d)BEg_ZsOIUO)<H`n2xR9$tBhauF5UE`|5&p36VyI{rB-FxO~o?kaA+qZhg5SCx|ZdM3eJRoXJ6Vub&3S$5`vyE1$Gk%KND|FI)t}iXI0kMySWZ=C2tw6}d1?n1+AcsHsCK<*5f!&-D85lY{wZ+pVlU(@NH8Fy9nmtYd(Kc$rhD4|sPX`*bH0dB*0%Tqu+Z=h<=UhM9uA@h`3?IYT&37t2iONqG)QGA`_HEKNxCt?Dn6X@;iGEz=32IW27j720eXXHTU~2-HHDGg){jSx7r;Vq))nS&ABW1bX*k(%5$}SXfx;1<V?B4PTAf*rTRE?>d2pHB8n0$rKCWXR%ho#R=4WPv<%+`tz|&pOz!LvoytT#^VvfgD$eQCG@f_ira_6Mcc1kDV!*YI8!vhqm+Rg*M!;?T`Vlu`KMH$P&>wPjP-=;n%0u}OJHGXA!0Htg=_%CrXkQL$gA!FP&RzJ<K|oCiXC1z$B+E;c!jog#XO4C<{M)er4D5%HNf1zA^Nu;L4n1Rb=ElwT{7c-DhdMovEax-g%SKcmRuL3ao&#1JxZ?l8*6X~%3OC2LZGTkDQGr9<}h&r6=o(W4B?Y>df8R1uW+@oGx*ba%P`O^neJufUoZQwl|eWZ#0sg-0wj9|<BKM$*;PAf+$NE#U&IU>5|YbYcB)Nn7<Dc%9ams9rsJZ8TjdsZ{7I;rp8nHHLDr63!`UKi=E4?y1*q5V4uy7Fu|9RmOZEMdQFYs^_483!W|@;GlD|USVAM7?2wA!yr8g_Rcy0&ku_4kzVK8RiRZu4J?i|Y^1eJ3DLo=J!v8)!Cj5*`L)Ymt#1uCecQrk!)jcydNGZ!1@^+Rio8&NWIuV;$9Y{keqz7Er=&kFxB+D`&(Mr#lS2K}IJuC>}NBPVIYD%ZNZ{#bQQwIEInz8uz2i^t*9CNM>Oo*V?l0fhcv1Q=>^-ejd7(X<Q(IYrH*T|LlJv;*eRq=rTMb>sRq-oa5hqxkz>%w16$2E@I34=F&uo%Cbf44a(p-1GhjRiHgO^c2nXYsNvqVXw9r8Y%Re)?8BAdXzd%$%y4D7ofIB?`{0AwM<`Ny}5Mv7(Y+VwhI7Qw$7dI+?yT~Ix(u<ep?ZS<G5mMKPlm94l<xMR&s~KTmgZ<si>(OWS)*F73{wt2D`ewmHK&5;SN;UA_Ia@L`BM*$z3ccEKl+fLiQK6<H$Y}!`w*-*#hFS>js>gLX}QHhq##n4l8tmn!Il%%tAgc3_v8J{CES9`D}0j%CS~92zu6JhHql|#xmL(i4oeyZxDcGG?SS7FpWqB9AN-mmn`jJbd5am0RK&Z8ylr-f9pGEfInuvl926s#zy|8g3Rk|t4sY=(d+~3NuYlyBVk|ME)odeB~QL@BDOsk39&(Xf%t7;#%ef8G4fB?E$jqnKNxV^_Y9!N$omU8E?Kwj->rMNZuD}i?-gUesS6p&`uJic{4bBuk7=fc957pF6tirsd}fZf52~s8!)jVRt_AH0S;XsSWd00BkqDPVPU#Ok{M)T()%2jis^lF2(_{Sg+$eJg<L}0?@BqmTNM6_a`=}`PXAl@&Dosf3_(X-~UV7I9p;rgwrD7gZ{`1dq*wzxP^3MOPSBm3pmTETJmO}8zmkIV3=l(B`0@Tm8uKQg-_B*l%6?Yk47=~(EKbv^#B6nmGh5<+A@>&jw&V}Bk1iKa!J+291DCBt}G`wsCf??274@N0wU?TyZ0`9=J-&p29MA*9Uk^~RO*OFd|EyQ1FFu~-Gq@;#mZNu!MLmP05;4-)D)7mleUkxf~ld4C={4%E^0Cb4k$XZrJPl-@K8#I8{6u2d5B`P*4lt6*3PjfKa9*QSBTuSd0ij7&dQjn@LN<QsGE<1G6Oa_lGT8)DlOr;FXm%}VeptsDv&@7HDvkbtvG_&N!Z0A)F_f9Eq2aKsH!zb#rUGVC1pJfhr5N3hrq+owLJo8CDIl|Jio{59^_^2>snQ;V);jixYc~`PbOM=9^`-GSJU3U`R!(EH-EUFa&?x4g(<uciL+;K#Qf<8Z9scONhxuaM>19CA|`Se13YjZzUAMh<SJ3&e~KE_#z^W*Y{pYzZb$tKb~kRLrK=;~z<Atyj6j}tlgZEoEKXd~j$7$@bg#(@7LD?@2bb+{0tGAQfL))Y70FB?7#6>LNvezRJRm#@>ofQRR@j8LAihquZ-WJvit4a}1Ht6ZjSzWdRQMM$A_QIQxV@1w)~PXD+2nLPiPq5h}-Wdhhr4{(#Vmz$Eav<0QQ?PVM(K66JJ5X1Hcv@fNOu>)QZxqQC3gs@qs+V6oLcHB=1&gB#2Td;zy9nAW6%~^?3KAQ;$afI6#AtE8XB}lI8KX#!waqo@3Er#a$$Zs#^Fo_kP<O_d8{5FJLb$~A93msrUJ~dBNg}1{hym$rLeNY-3AR;;CMQ%MgWU|?{Id|ww<0Wa_r+hts`{JZtl{BzhN0>kw_{!jz3@UEg-XhoR`M3t~5|?B=vi;^21j0b^6jfd!EL^3zWV46J;=ux&bRrY|AB=I8Mji-a<F#7OwW@kKJ)h&OfKEH^>1uj9Tv1|vV~2UVD=<F6WC|?_RMpmal1GB}inj$@qgjD}kAi7XJ7&Ml(ik&{!7!(fLkgt+*P%op1I^*{#x+XAfea>LMVD*<aK&8!Q~9?A3F{X*n2i8B0UHumIO4nW1z3i(3;l2Y8NJjBWjsS3V7_uLlQX}M1Sk@Wy<ztgnd&XCsca@d0M{<rf1m<n#)?i~lz6Cl3}?#qT%7JtUyQIDWPo_^II{1cfhG&g96}txBARwJXY5){Y|Q`tb=rHyb5*{{3<?1QVOEtAIeiM4y@mJ>=_xOro_wHP2JBWn;@-KI_!pl-%^9BOoMc4Ocz?whq3*=rEf=hk=spY<Z!}&qP;ikjBF=C@mE&1Vy;kn{&EN0tp94Tyr9*?bp{ldn%9$gL3pr2v;WauiP8w2MR^$6(ycwrb8JH_*Je3G{6QbfrF-3R0&z0A`rswp%R;gIl{qL9@n>i@-&E9=8x1(rENL}<qD>hz8IjdomNYO-o)sUBfCxeuT_t4a1N8oz43?rr8&T%JD0N!<3T(y>vVfONSCDIH?lN@cY-FVv2n5*$lR7(UOc6E^cE11*doS5tmKEK8Xv%EBgC2Gq>S3`tuE}2G-6Lz@Yx)^ZrQvk%d>Cl_0vH0cUv+M);!%^Zg?Kf9#;2R*>2?EWf;PMQ43J2;;Xi^gnA;K8ge#Y<cuOK8#35x?r{3}~yk?tNK4rCviGZG0W50K1~$b@#x7eU>^>f&UO^NzOJ=`I9ZVgZ>o%OAPC1Ine9iDL+1#TzYXq&+^!;Sksi|EE;^mR*#~!YCg%eL**`b<{l_DT6+JK_rtS9YBsV*?c1?inxRnMQOO#2Ytc%p=}k<AiH-TkO+UFz$Vs=2T;JdRyG!0P4=Ft4Z{7h($TfLR!)4II)WEi_s1@wBm52QFl+o;{yd-p$bVS-Jkf-Vqw#{W)>G0Z2H2`1hiEZ!xbP*|6av~yzJJ^UCl{GFJG|}l92;5LI#=PRB^;gBfSO3!TtN`*LBO1!_IPB<RUMD_h||_z0J)gGCzXp)as#!MqnY1Nxi8(l-y;8M#Wt$<{_(VTF1dFAjoL1wR-00NMSg`Hk(TUW!XQ>e$Z&J6-RV%OF9~OfBbf&?!1)o6cyg|49L^6~cpR0pYU3x4$tQ_s;J9uAn}d$ff;j~*vA=Flvsp4i=wwq5U=pslrwnCAdpG^(pi(mqvZG@ARe^~$MhYNh?hV<B0W{T=-lC0r?n0Ja^Zef4nREg7KVoMj5SCk$z$?h3CTBaxcD*uUus99GdU2Cn*PrpOj?;N{jQMzZ$!jl&F|!w3c{j=zr)NAeadd6D@?fBF$Z(ATpVP+Fo!}-A+wQ9@Ollp`<s>MTY7UxtD2XwHg#rA)WdFVwF=qm(k!+($+0LV$Mf)XIW~%Wah;DTg)b{s*XZZe2+UnpALvA-Fu*i89vDk`tK$Kkg-A4gPbL07=6YYlxP|uAf``p1;+`Y7>%9HbQHr`HFA?m6#q4QV`7ElesP%OSvlR^RQj~^vUgWj|4XyGf+f(K0T%2~D0%qGe8{4-7up@K^^K1QNQ%UMH~O>^4amE7;S-f%zUF1PbFlyB4Lw>rc~)hg7&(*6=l@zaz~t13ZGanS^eRGNuBQ7npYGVWPREsx_@M*=gB)e{_~ksJRrSe{u)3|`4k)|bsRYyN6rz98@pISuf-sgs}4abMkb-4R;bEtv$uV;nw9Kt?q7*B^+EMi!q}_R_ke=RG74_i=Ybu0xV|u_3ADkW!pR>5$w=w2vA|$S$|j3gICqF7gs>h@866h8x2fr2BeHb}mK1UhTH4C0^DFzWnh((s(H#_mm+*wkE9nnAh<U&#3jVLn$4apvmJ-nX0tFve)-N#zkvLKx^*hw<!`h1%jaE-z$Z?d!aK%xTumuNof&`#WG;DW&$@phdh-EOeZ5-!HAj}6&jJ+ch;n8jHP!pt9}_zz~Pa;Sq7>+4{75nA7hq^CS}16I~Lzu_BT#PL#&8uP3*+=r&vZrtvLZWJ{Ed4ma-L79I=fROioZV=&9K;Hk9hBjFRDa!gAx;FHL?I>f)*0Bwb1}`kX#u3LSi~kGO}<@CV|>j{zL(<IluM#GICPB~C}txGE;ij)Gd!ZAI2XNA&)m0<$-B%}ZOc7fzO0(!qHW=|I_8&}2G`)FVbZhB9+k6RA;6sR5Mk`X&erc)i`fSd%{8*xt8d13o_5x8qIPa9WPTD1IzgKg~onXMRcbqC5pYJa9jJl2MxQ(1kjN4>O{?1{F&{)tbBuH2e$wyf+>bd~RB3kqZfE&`9A#mXDTPzfc^hnX`v>q2q26q<cAw7w+S?b4OQ&JqB)pcMpWcu0n#YiE~#L!Yvw9IVi{4LU>%<mj}88nywz5<z!eFtCS!7u=x!L0wnGg$`7<q%`OKN+^T}o1c*b@$Bk6OSnPm2v8J-(Y5r_SIXr4A;o^vw#52pf!yEehpjTy^H!iU!e+FA)`lmWWFIMg)2oSyGMLg4Mq+&0fz{Jk~-r6R_BtTM5P>Bh`X5x@4!TjRqNgU0|MP^_dmG~d@m<>P1+7g--_32g1p<ddI$!|i@0w2C9X<cPhrK+p%I2|40aU-0s-v+uDRGBqR3flmOA(?RX2vd7`kkD5;X~Zyc#Z(`m3;^Xi6E_dF7RY&T?M3haPt%C9#5t5X_g@~DHRJ?sjY>f`1QLIq^?L6@qX9i1pd9s3KF?s#ClvXiqzyWVvJ%lXN)JyM68xwof&)CapvP)7mnQJBR~@yz66N?A9UL%}VC{Y^3mgPFpfYSqX$>qsSJj~*zLKJ8vXv(vi=GchOa`B(a8r>9wYf*Mjf1cTz=})9E<by+V5Ryv2T{UE`QPjmJe``RQv90RgxUyWAGCBodnGD<+5SGiaS^lrp6Aj{C49j?m4o@d1_W~JJLQsNCp7R`wd=*Y;hv&t*fR4ch&pxV+i)47VB8qp=z9%tXjY2(<}j6piO#XwQ%U*xzy=r+!V>^+o#uAst~6k^iIjI1a04D`cz_u(-mD*mvs!amHbwxhn)g7m1mn>b5xQZ`3SlVVxgoJ}{Nln$>Zt^U>)msH&{$O%5`2X;8VP(-VZ!&Gi6uIbB`}hjH}5jMFJQD{p^zA^BPxWcj)6Ra4ZG~p>f6~xLqdPs&h7{{`qGMfFfqU0k3xsiLZnd;>>#l1!*3ALJJ}~dD#Fs5n#WG6edAZ!=q3bG7tUa9UU{1u{L5&w%h<W_k}VVPd+Wd3Z7WQ0LK;}SFOCveiQD;^TTC%()rhBn&q?c6v9rbo(AUx7v^~uPw9R3&=-n&AvZXL=uU6l>p6mcK&*+DqunN6COx-CgtyLJXlO)<h@W`~&FUHlPo*L>M@(GUgLixS&BSb;L91`pJ-BX0#hPuk1KU&RauU<Cp0C#}th&kw}3f!p3S~$RR$$P4lu#sv|(YmH~a$rC2fR#3CB5}q75nUA$uQ24F#k^bfg@Oj#oXuWhoZ)CZ4ZeZB^Et|@r4bMeq1U2xJ@WXFGb~PsnzT%WENy)!6=96Re1ai3C`S}x=ZHOSSWlS#tH@^+4CdeCbn#vFHgtcQ;Sy|LBQ*h2>x9-#xX=V7BOYxyFy7yVYfXXn2EmhYzn~1$Q>Bt6hHd~Iv0v{v{t~v*OR;e$?GXw>oq@_F*#nsLJ7J?IObH)ez)Q0k|JRQzzSh>ft)okpstS)f!$^XBRYf5c{~?ZKKUzuBDwda!5Or0!U%X2qu8I(OjkhXr^TS1_An6G#@L;bN?16}f0yD7ICmQ)vEqX&Kfb9-bJ-viE2;F;8wRSE?)}=&MmD7+Wvn*y<X}&dKkwP-7W$YvBQpjorQd1(?BBcw3jR{$`WCvk@*C1sEx?p%1%a_QDa8m}viw}?1D9D1<fHQ_HW`r@kGyouxA6@~+0&a^H>@Ac51m@6bNa;kpQgkTI<%3*t2D1B?{Q#;5fEsndc4FSo^xB1FJt5EBrV<a^&f)xkw&SJjs-l22y{J$02VAPESc2OUu<zp+;-MfhvgQcsF^0_GnuySF<jq}!Q+)S^IvO>a99RNbb9Ur66&7%RrV9x~ro(A-B7t`xb~m?>TkeDnBM&;&hIMngU3>wc`>#NM8q?25f9=W|F`Z6cYlM$`V0!E+RTHsA>uy<|(Er&oN;#86H?lF#wN*5=9Mw3Decg>R{4Q@DN{ZR<2>zN%AToqxEg1_z6)n3|?UC+6unq6XvnKKPBxPt?jXWl&MpAk@14f5$EaKY;Aw8I~36d&kIR8Y?!-DQK8SCMVd|y9DD=1KQ&G|>EMx0$q@Oo>2MN;d(HPZkZ6q5BleT`m`28$SavFcfDvNG2CTE|jn#XO{3a!_?qxPv7icxa&5PJsDJ|1z~!drvoLkpLaH_Boml^sw5aDUcyigQJWyM&v`1zf`oVD73e9G|!hKX|+Qe9eQZL*r<hwc?Xz}&ku~ai34!PJtMR-<X(norpo}`Oq$%v2aY+VyjUF6SVkG~k$2i($!Jhr2O5FO=&y{9rqhXZZ!eK~J-V1C&eUiYR}7&x8|AJkrntgWrw$oirc-t%cB+LII24F*p3);YAxla$bz_ptBr7r0MH68v&sDV>VzfD`HRMIDS-Tn8Kl=rz_ga|@C#W8FNks$}tmJj!0PRRs{V8zVtyzZQAcGJkr26{!iUXt@isG34f@gNn{psnr45<g`IgZ$#ws>Z$=}b*}%I?YDb!j!Oh3^FiYoycJEOR)?M7+K>%~nxz^6ioFFI~y0S0J)gk(!HgYTvlBX->tKVM=!*b!+G*Mv+H<1&=h6vl6gtodIoBxI8B{$l!yTvM*1+gM=X&8b~Qs5G@?(7~kf?$bl(9&On&~qSr}^0isN$A-n(qixwb&cP<Ug^;1mCNq9*LsQr^zxSlkseo=ZUx5)Mo0|&8V=|GKYa0S6@A<F_+u=bb`ceLG1E-Y_C*@59;n3IsCW}86h*aum-zx|1dyR9JiFj&IX=B?>w#I)NMLCmQC^!Rm)sS!sS+-OGy&cH4*hiGtKeX2B!e&(xniF%*|cu^e<)Y#DoR3dWHdfF_|uPQ=%Tk(=lw0&e`Q`$`AyMeGqi#}70T%B9rAMRfx0vM)7e%>jS0~zP1Lc_CEp}5`~lrLmWT{71q(~T6jh6UYWF(d8ny7Jb(A+IA~F7{nlW?WFy^BdTjWR~k0+q~*Hu=(YQq^0c6Qgs;EjE{7A2X+0YuA;i$7%2BDE6DISp^zP<W*g3FSTh7USJ6p)w=^?;9v&h6pHkNw<OmnaHrFoOk);b!bP<(Msd^p+H>0>pI=0fn#%V#jx)+v$CoqojYunmuYQy;mH4<5h<01M5hph_G02G|$oIdLnP_2cP=5V1pajH+4XtbjWWDZrwDYDi*C~BNhJ<GGv0$F#6Oj<eD3~i4_Yd#^V*$j|B2`DUz>Tg@Af9UR5zkHp~D#e$K5Z=)A_YTP@OuFmEt3Pc;-qkCx<#OS7PkDXr(%E;n9BGYO=-RY06!-_D-DT)H<IE#wt#Go)BZ?GEJiBA<UNs#YbwKq%tWMrUWwdtXwy|65B)SsBVjvF62+DcjhhXwv=OMK3-CvL@ll2lFj!z1ubkdcqbAi1rW{`T+78We~Vm)JTu!7PQv(Lfn+d*XOJr&Eg<knNGTTK=N{iJDuyNQONDZanwkRL-}-H`#TUkR7SBT}`!9pTo53UYy|hTdW@sb(yRPO|a5RPd;#EWQ|TWOZs0m79HfQw!QNFdD@Y+X^tWRQ#fvH72SRTV$F_KuOEGacbRI_wKTGq)^i6u;k7czPXEm)74&cZ5lpZl@4?S7zM{93mmD3&?+5b02XvYZWISM689_Cu!t@l%@E0u0ALajJL}y5KU#ALU3%~*E*APpbb0m=jtzz!XFq4l(X2iO<v=^r>hI8A1w)5{pmMlWI$izzLJC5scNZRJvsVOqehBa)>Zh{7KRNGa=6u2RFh-=FmmV@h<P}tnVqIbR!wKvkm0eW*c}6n>V9hW@wOVNr5?myOFhGh`dSwF-{I+4=b~Z^Db2)n#wql7u5(G+Zd7XfkX2;=5lG{L6uW)GpH3P&p=0$L8RA_zs2&0-P$?xwX3B+xrkRA=Ije0go30uYl0$=KDsjyJqjGqG8rw8-^+2i)rv`>Xt15)w4e+P!`FyV#L<tEY12$*7ni68hvqGrCv*RSCi9D^2snrt_OQ^@{9Nv71^qGNOHXla2qJ2~_#^^%=t{+_Wm>K1__Tn}ec(B85?N$Q)LIwHx=hYlf)B6#*wE$Adg4W3rs1o*uy&0caUr^rTA19Q_@ZK?vu^|5qQsfN;_Rq0_wg(emY^#>u7-8ghbBlk;=OVWPMc$xWN73)I}^KZq-S#d;maaw3N&eEY@#x^cqG#rNkszu8IktN3Q!JU&7RLl(N@9!_msgxjZR3}x6wF2Dl*g0`?V7_=IA?Luw1@yRMh9Yn!QAWataPao33}O^zLRA{4`>a6n{9_DmjB*K#j3ucP^ulp;1qRE$B~z~N8Tmoe7v%MkhXU^c`LRW7aYWtdXPIIg|3FDMY26ghU(pzXwDHmOl$07&6KvjzA)nUUxM3t2H!=rerc^jN>M*-WWB;Bvp-MCIMTcB^VqoDDD^4NIh}7FOT{WOzmgb&maOQ&^lGQ_&lJMK3FTy^R>W5c`m<+!NN^f~9+P*v2Gt7GaL%~~!Q)k+~b9L!)epjDn;$9`1$I?Af)aBJ@o)V6i$LG<qvTWmN@pv~|a0Wp+M&Q!=AlD>4@C{v{{+3^8wW%1aRn24At=XV%Plf{_Lv1t^=rP6`=kPh_H#MM13{#buaZ~aT3In7vEr8bOS}2gfVfs|wYA6uX=3A473x)PuEV6e&5Fmu_WDuUI!CX2_NYZ_v1RFTWA;^Q4pq80$dG&)4sccKxaRY4@B`E6$4c?IwKNj!~aTS5x^&tisL7{W*;*BA5#)O=>&>5Gg#D}c=S!LOLo2By0{5*T<Z{Ij|iYp+Asdyvl(h<~ck3BE&RFQ-9&*(($D%O2Xi2~-jb2Iz14HTK!8AyoZ_6M&9z8WT(%+)@CbV+Ngf&b<j$AhoonX{|$LSXV#Sd3r<?6yiE&uxe3+wJ<4ownO`g=@q0KQ;N~=oM|5C8`na40M-hOK}6Y%)JdapxfO&4~=5ETOJ-tV<F>gDGF04fN>VGF9~_rJ<(`1=rSz8`#b*gs@99?9MSUnpZ4Qasn@91k-lFr{1aRXC|v-fxM}8OmI#*fb><!1j7m1;j=6liKEORku2(iD)NeTpVdsu{7!1A~H_Vfyp%E~6-E+-UJ4YaJ8+pi6VN%@{B0Wrhlv}@QI?HP3i6AY~f-ezbDMFyTtD*<y62B7#4wzMg16J8)k!cWvS`l@qeLiGU)Nn!l!Mftj1kS~u!^%UbNQG_g!q|jDJkn)I_|?N-mCrR?bt?;W{N>ih5}1ocb`p=BnOYGX!z$#K0th>m<nQ$SA2V%&v+MfL38WFwJZXS)CTLrbhG_Z*f>zk0gKX@n32Yu%iqtf+wQA>h2oN*IC;-LX?RV}ewT&f8|0O{mDvrpJ>=ft1{@Rl|=*FKfKXZ@VXK5zyi65e1=XurK-BTEIs7|N6^Y{Sj761AF`-_fxfAt#UlS<oxl@chDCG?0IjXy<MR0c<TkhsP=MOz(!^wIWWbgdvIDmot}j=>@k#xc~-EDju8_}Ucn2bhh|9EzLNz`1NAI`A!+ZN(pC*bYrKpD+)ya)UX&bWHL(Lm&%t7*^JX#ihhCi>YE_C1lpp=>^_4bqWVT>Vj8G?jquNFGPr6Qg5sMYYdZ4u>>EA(8Rrh?DQlt#8e?js%&qMo%#_9lF!?uWugO#yTzfB9s&F~gEHO^TzO8LLqmov9^flOKVyr5DV^1&XBQOD4Kn;$ccy^LA$}{|t=rGv9>E=QYqychHy*W^{(M7k@Dtvkw5W_@{5sDjJRl(EKu;%Z&J7uw>C>xV4hfS;hS8~U^p4ZmQsEBwHL#PFR!t{ewHR&y%s#@EVg;knQ=_J0h*%HX`VHd6KKB<J#Z_Vz-4I8Hj^Eb|+^$QfZAJ#Hndgp3=HqjqdN6hkI!QBthkupzc-16b$)9Mli;h<h?B$mJpu@z34>$%tk7OdL5Nu=_J)^^MvjrCx#rmE*J?WMubs@1v5ZonDrD-jBE#7cwka*e75ahDYMIeDu6Nj=T8eY5QMDV>7KLeR0xKOWob9h-R1MO-&&?!Zem#T3i&Ls-NuH5xFZBG}UEz{ks^E4*Cs%<|)6E>^#rNw8E=tD{Q43DS+OTfGx0P?pWxoY47W6XZezR6ZSg>`~mWZia4^B&A1H{@y*k(p~YN#7Lc_I7o;8-F>{&D;cl`kXo{Sj|3V28>Q^!H$j3Z+_I@3m{3nB`w2(9jY&<Z)G=9l`&g`e0=FfLc(xvTSL9hr1`?*hkvWe^@uQDkoaKF$D82`x{jM~(~C0q(sD7wTWeJm$W+k><%Z^NTjy$=rriUGR!!I!q;yug=@(AVZ(L(HiU2OSgy5S1aBxA}3x*VgUghnh06_w;`@$O^LgaY(G%>LMDEZeK(CpYCDr1e@be9oGWc@mwwt};O2-v>mcZhmM$_MnV$=E}!uRR50*BH<Z{!aD?Am(BL5HXH6?T<S^csAu^j0c2uuW53F$%mBKVOK}{tcpXxw3+l?&9k0{mh$a^jEBq(a8s$-{JFZsf_||!6mWmNenL>LAQvD}t$!sHZGI(2EmH)ATUUe~TA8NoBUx_<)|Q>t#mXofgloVB>6Gr#OZE8=hj*)V(2qOovJs(ii@uI>FlI>xM03}tBpg`{(h9mEQWxx*(M=mam1Np4s|TlIjxrQ10|NDQs|fs8M{Ie7cuU}9!V}58AA)uNde&NTi0^>&oez;pR;yQ~O=#Rc?fDin1_qQ)EcyH^@o^m&n_;2+Ezx6WQA?o)4*g&#r-xea!O_tU!MDvdTe&s8Jt5|IErB>L;Gxuk1w2b*iyaL#<|>#?&pUIZyknmeuTzISR~1ycM$!03<ZNF%D8@w9WiJMD{e{5A=w1-gjTH??%hQfSfoEm=`bfK-(anD569{7<yT9u#LVJ=~SCGjcK(0s>B>k!^Xq;uh>XPvx2#=j)B4{c%4<kdTtKPi8)#xNCfFM^Wi+*pa*%qsIIR#%t_xp1KI&EAP_OS<uOA+-FHmC+<ELb34^)(N5X+jfu866eJ0(%XrqSrV{D+MV$wc}3ex|h#hgB#h%NZ?oKVTspyPLizUeXY^##Z^AQKTK~%h`$qXIr2gbR*vda?LXOGHkxngnTT8G05VT)%8tFKo$st`6*BZ@zi*`_JnaGzg24HNvyoSUIsfe!CL9>6XQ9zno#b7o%G$~mlMM#y<G=|80CDQa8a?UT2u`s%NYp2J(q^&`dJi{uL&zz^ww^<O1Z_9#uTV2<zCZIbbf5~dYkR=fd2L2ZwZxhwoF2iZ`9o0Hu2}be&{MD-_fvO9OrYw?68o+lTPekI(_!Mv@SHm+JHO=Ucfv?8xZ(_sJzmhL@!OD#)XC0C(p~7MkL0Kgs_S@o6lNfLs6o5;v6q5DfhZ=?v-~*5QRfNLE61W7_3{$W>N`0jO}P<z>YJ&yAggSL#;m9Rp1yHH69*=3Zt_1p%+dn<5#VmD$)t$@<*n%50|7zc?oB%ba_C1U_%8ta>E9t4J-ZYWvNhy3gWy)lY-RC><H&w{VxSl3@gH0M5n>kp>h?yIV%k(qjpbUAta_=}0;WAgLja|&EPHNIs1+`8<EneXf6~xP#bgryW3cT8m&TVHL8A8o0ET@xhaIz!(pkf$r!7HhGE2Pii9pNRh9`*5`I~<OH7{=~hb=9xJ7JRoljSOiF4$q6j)=Br<Sp3xTk_68r|QuW^2Ca8ca4S5|MThm)V7hU5iS{)xOUnjQ>c1`DFj31@ou_!THjh^W2n(%>W&7NI#q2{YjjyAYBW~K8>RLzpb!YeraDK?{{PsZfApDJt86OEX}v<|?h+RJDRNIWwuq_6PCZmOF}wV(`WQrM`drM|Sfl`a3Dg_evJqn=rb8mcZIvz_vHpoaMSf`4%EZPE>c}C6*}B0IsH|jPq8`yoKgk=F^D)5Sv~iVp3O$X=TAidyweaK7i}(eX5YM>Le9Hs)u0L71hIHbmNby{s?rZBPasfSc?j9x>?K+h>j#c0e2RbX)gc^jD&Qk`O3}97@6x0JUuZB5@!9Nr~Re;8G)I^yS3Z+0~Y+fN@8X^J=bWs63k#MP+6hjNyE#byGT$4^W8ph7AN`M;Y33W`ird@a0SRRWNfa5nHgFqIB1v2N5p*6K;Op3gW#~-1VVDm`Vazw47>SW@`!l}zQDiA%mgYML$C>-X4#-ci-?pFWsA|-&iG=$?@P7zV7-#&~vbr&Lc!=gxT1%Z$b=wn=1&|nrTLXV_3cv^}cVN@J}l4-^(yR;8GU>Z`Hbmb>Xy~Uje832ZlTBVS7IDervKxIlvQq%c|4YgGUr2q~!Dp~nVShDj!8-+km6N>9!Ojxk6;sqk6gEypPQ4IA&YXg>~&xmHilo%d+hwcbTl@U*VFJIC`z94Sj>Jaw=e>A+nz#h9P6(3G|2U_8AsyUw=>&4tvaI#1dN%}d8$vTU`E3)17bVMDek#8`WWV2B0VJFxU*e7np2u`uiBnfM2Z<gSvm4)!8PUEnvAt1rNJ(9xDfDEBlG#KD@{1VZIt65^{>=jNDkwMYQ6dH?g_PDUr<V)@8#%08VzH=fqSK7<7vO5aQfGf~6>z9mfHJE>v_K7*8P0)AtQk}te*Bgz!t!E$mxr73_zI2y2w%C@EaWT=9tgNkiR#H<-=!6E3q>6A_R;qj?t$0o0vE_bdRVbv(3wK0DG$sx-q@;Y{pGpuS+WrHGsz4DBfsjWm))3@)7Hd6r!$NOT(JfiD7&nUG7zjwI@?1Og*;}-m|Gnehiq@^r1B53C&R;RuNi;rD0xP6_2hsMiK{;nX_juT}sgPM=`=cvmM}L40iJynRc`YGofN7SIe~80Cgc+=9Ql@?!j9nY%mFp}j;V)EBI@H^O=K7JPPs#0Mk>5EomUKO@P5E(;p8VlMOMQTVlacYmrBZ9wMfc2-E2ULo14L{lQ!igtNwbF4Q;M0|zjgnsSz{YY>y&idM`gbscBWrge?3hEo!EBl3{o}93m`@1b4;}@S1Ai_5lNzv%)yB1{TeSV<B4W!v4mWa<oPdBeOLdt&vUrT3Cxl{zqc}&uPW&5?&VRBaw0(xTC|QRCtiLRCJAjgbN`_$z4Jy2sklC8N2KYi|2|w|#xV6Nj#njUfZXZiAZ7aIE!);o#k>{m-<}mvqW3w*YCc;Abj+`T1aF8~y!8H$mZ{CvtC(gA1p`HWoIU>0HN>s;i+b_R1Y-Mz*X{&#*Ypi>8EWB;3JFfasH=u@yg8I8y^$!5jLAJ^KBOZ^BEp68@@puo!=nXW_IA3fe-dNn-N3ibLHegSe?;T%O~ntx{uF(Qz%lIwrL8XpRM1;cb-Ipd<kF%S=yCS$q3r1LeZ}s!<~NMVB<tcoI;V~u01QC%A;(8iD*&vE^MLtwnhLqWbMM0@%G6KbaR{omCrkUWULn1ljkw?dG1c+aFRljVnQN~B(l6^#FXdHjTk$1oHpG6&V9o{Vrl6&r$AqUK_h@AZnSCaOx7d?wlnp~WwTIgZcARNKYfp-_;53~5u9ie~=|N9ttvQDq`9<waxjz=zWjb%|ROHA_!nsFsYegTHLU|~HE>>@XQC=<1Tl{Au^GM%ZTji(${#d9IhHx?cas{Y&fM@nGTDyH9&ifk6v=TFZ5{=>26|3ghe;g!nYE9_Mp<%+0E?6vUg{UtUSvVhup#QhBa7EVnMB;>k*k-LO)Pvs$W)z=9rjd}COt3a{Dprgx!Gw0Lc+~#UKKl%4aQ_%%=h_<oD6?QtcSS*RbS{?_JpFHRz#u8Ko{=X6=(TyU;;pF~eZ6gj8UZs7iQ^GfAl<k>IL49eqBZkBHF;r-wV(L9TF_B+Mo|^MEZwJ9oGDBC&+%%zj|rI$bp2IPRt6LA%iFvvjcL7dfciDopPxkta?wa~bA*N2H_V(loVo6v{d3-B7biGL>K{_^5heZ9dVY)B({4(^BRy8<fJcv}Y^)GXWBwfr$ylRD+$NErv0HGj>kL*)>BM?OG2O&frZ`#PeP9Zzaw$2NRz#C{0jQoISu__5bNg~6;JjXHpVZBto;GBEsD;b<aWhBsoZa_`<AjVU;<UtNX|{R-n3QnQhGp!k9$l5@v{X!sdQQ!!w<;!4Sdh`azHU<6btT~3^Q#p|uOpgm*-ifxfGB6pWYz6gJwBFOf`JqX&7~WOEysu49!PcYFE!9r>#0TI<(-c#H#sZy6uE_FbT>0*3{1jPYR@mrPm4H?!=bV(6Z&=yvDuVGrQFvUsEW@HvRqsSwsm1R(n&=^B$ve@AZQj2ErmF8z=BHYrhk+6^yh{cqo{w)X6j#Dmg-*;vig^>SO1D8>tED0hlBCZ7)_|vf6@mkHasdQ34Cu_h2RI|vQWrx_hC}AFj-e4+UL(gJ9#D3;QH!^AZahgS0<)YHjW>0$E{horD@}JMQcKhNd@^$JGqi_`Se95^SqhjxF}*(F~nY_jkGv)6g_;8af0#t46%7#FCSA=cQ~2h|Ljl$cVaPwabx+Y;@XdFjJ6D_#*Gs@|72Y0foz`0%c$0UE{nDXDede+-OB=4z6pX~1z(8odIq|q(tJ{}Sv|NZ#A`#rsy7kRe4F(l`$R;Aq0oZ14>jdp)J*S`x(|LfuQR3ZC|F=mVc%nw#9;80v<U-7a8<SYbF9NA9R0WdH>60`+%2cbX~e<T<CvL`81$K3e_cqofzS~)%cSx^Q}Sq~$2jMz!n0XTd$)LT6`&H$ie(l1YfF0z?5YHNu{rUX0{jhY^Z_zFk~pJ55rq`0W7b@UkejdYxb}E;h0Zq9dhPFHEd~cppk%kcbIvhAPt!b+0TSpgb#E^$(d?kUSq5s{-=ZJ~%`VS>0we`Obu7dT6-+(B0oZcDs_+Rb6VQg#;WB<n+X>zChv6)9AbyfcVVARP1e=#ePHq{>v=lSTLS?6su?1YTCvzGlZH0dVo@69wl}~QLD9vv0Vy4z-9I94@5GL|Y7_I`5<d|0VIeCtv5m{t|puSi#W8VYjTK$MO&QBGa$4cbmR4L`j3s~=g<))it6foCoI`WD;z|v};;;JL7mMuW{8$9Y7-6@~Vtusq>B9%MH&in4rCfdT~E4S?zy18$9hSFY%m10QSU3Rdp3&t7TugU-M2eERU?ORtp*8G;p=;gXwj{xdTMEQ{bK#2K1aoMLFG4IIWr{!Su^N{1BRvL@6O+W+A(v&DE7<iw(k78#JM|FiE0QAzMq&%&z%AY9xlbrM#wif$PHa!s5=KQT#yk@wrol$f`Gb1YAm9%<#nTYp)cJJ>}y5W&Ix5j?^_X*!p_A^Qi5Cda~&Jh{SPLc(I9cVAKGpglTz?kp#3m1x&E~}W3mY_$j3}Y&z@_rUYZXXjUTQ5}^o@!5<Rw~6WlH&IW(`DR7US7hPA$fRW3elO1)OdCGH!@iFB2Nhq9==A&J5%ofC4CS%PSQfjKY4TYW4T0m+=FI4WnhKqD^}PTz7WnpQ8q|9duOPLa=6m+ji?bGy8(p(frWq6$6MA9PO>6oAVF4@z^1(k5N4fH)dn(rdoFSMdoC8zeMC1Eo*2j>CjlrHznci^soyuvJvQ)-J!tj^4uKQZK*yb=$Q;^!11LxkDtnF;JL`aRE6{IUw$4Rk`IFOD4h0Gz08Pmk>snJleauQ>^;}!Ntm8LiRM&~_hzfMBgS~dnKQ>baQWT5Wx~+<pnrK%~1**!@Tdyh!>sW@~XLrr7vk<+`4%41*<cG|y<9HO7N+OKY1H;470tUxAcyuN!D3dp~L)t23$re$G0|8LlYso!O#`M(jy(sLS=nr9GXx*FQ9xd*c=c@~4G&-b-hT-*);ibHOtIytVgLwcL^({SMtK60vCs}4!Nry$fo2pF-?R|&w(JgLl5Z1kw2z$hY;I7CrUW{+F-ph5NYZc!tvH&I~(X;UXNdc-Q?G)~Deo*jA3%DV2iijRSPs7XYS|V+<AL`Wa&Zq%5B>3;^A{-UG(lGPf=2Fm$_Mv4r%v4!N=pP~o3O%}JUPa2k{oX0O-DOj*=Q-pxUC)$QjdoN&&-5R>E*LS6YwO`Fj8mSc)jIU<J}R_NXqCjC$(!*2tdUtDGSXDAv7Em5(2^*jw<{HTBR$j#b(Og*4iF@alcfWASUSZ*evy+b&0p&`!VA!qfRK*-m}G;i871tIj8C(YEw1dS;gQ1%E|_eG8x3{HfCP;EA~0D`nVJ-c6LLXAMuGiwilI|AS4%U~HFMog&KCmJ(0^NaN5;L250)LJ)Qz~0;gS_rHU+*sGa?GSiH{wMJ14El!lc-Gv`2>i&(YJY*Uq}4S#J!)w94T7Jgg}`BmC5%F@WLeVR5PTF$W1<Rsq8slqKD7CnoWoJCPT*Zp^c03(CoMs0q1!QHwZDN3rSI1=avc<SgYMF+)%Si7Y4`QWrr2_ly$6Do&7Eg_hnk*KdKaV;CBPd{E>_;6MX_|8Dxuz{Q5@gpdx^B-GM$AuSQkwcOg_?uu-f(IL1wu;UvbuXe98hp(vR89=M<3aNG!#j^iNy$CfWU*;B2>deuNgL>+GZsXhyf}M$P3?-4G437_&EDx<9kh%-0Gw4&^DvCU|N*^!WS(U>yO*o*#u<y<hiYXwH2=<Op$#pV?9vrLybsB+xVs6^2LnX`+lM?G#RgoJonyiAJA|80#PJ>!Z8*@L=Oq)Kh_(PB|C)I$eR4<v;f(p-2Wi-et!%98}W>qAVL~mjKifN@M75@;iKj|~f0#&;eQvVPfYQ<mX7^BE=6w4~Z;mR0QGIi94|EcSH8sG|B*CLl8ck!Glhg^EPRlrF|g~+&XDaK~7B1gOQGHBsdupCEFrz5=n55@Oh`{1<4^M{6ldg$IS@tfn@$1&35inhu$1Rf5fkrV5(hZan|N@LWf7(BM@br#qp7pw`9jh@TIEc=AFs{31f4?bT9=$eH5jFKUt9!k)8CV6v0fc>c1*ax!K#mh7qBB*pz<2OLDjtj52d?*IA%4*_H{uXm~34kI{kh~buRc@w*vI%lpwV`0J#Z29uivlR=C$Df>ze^L^W83d$e12$HS-^nnn{#pP?c3xLXzq_k0J_;NDGsVD3EED64azw^;|#5D3;?%GhU_D4uA<BpvnbX7zb4?7ICC?MYezb=68h<=eoW3Elm3mt>r2g;YFRkw0GP_`tN*5FU+WJ<LIX&2bxzaQ9bPfj_cJAL3aEJ7Jn<rwH4{{S6xcOA!V{n;Y*)7g(H=Q47dqOc7v8X@;Z=1$0-=C{%20HY1Li^f<<Vp&vImkdg(VO2u*-(IWPGTlCy$}#bQM6h1Kr`D$u(_)rWPOeSq=`3@P>vcuVO9`i2eMsP|w4dpSP#Qzh)w!L0qkWEHLu8z)}Ns{LibrQ?s3HyjcE6&s`Q0&v%+)zQ@;XH4mL*t`#`g4p?sG6V3p`a<y3y7Y@`142(d4`Ra5aU#1M1t$1Od?A9gebY7LAjn*gMM3+4M)rArobnwTZs2eE66!2Cc0?>r|u;oNzy)OOy@Itd}guu8S*l<M?zIM~$#v=5wyH72rQ!El=m(*0A&H{Iq9N$c9QG*CiynjRytO;9Lc^rtO1FZ&=42v%(l!y;&*JJ!=sF7P8o-VA{CO_@}84ytL2cPT-)P5M%Ae69pfZTRRi)aN*-{Uy-?iA%K0GJ!8q!h3^Wy~V}-ISFz&k;?X#+7kn%wN%@kn>~^hc@_y7@=2J<><b0A3=`@4Z++j?jN98^#Hqk)>JF0l=wz(M8JA~a^!KV{4~v!DGsC)#RyKx03+fNJLsyVEvDg7-y=xa4XqJ@6uP>vv<bK-f#F8oUoL49;tPZkMMK#?$)u$_q?Tp2bR2wE>3W8k6r}hHm@y}9q=kYg`xdkb8%@SBEb<!O&kSP~_V5wYXp90Q)@UopRW83++%7~|Q&zQ*X$)+I@)m9Mi6veJJMzGpC=f#mbO#K9RsR?3AcOj6c!(uGF<EAl_zYY>=q%jQ^V}&URvlqLjUQpbxIjKD3#6$>F)`)8+rw6`dn(;yh&q(kp8%=c{5vxG7@~{Hu^NayM*^_}i2t&HlNe08Ze~GfYy;Xd1Feoqov$!nsw@K!f$gWlfw$L<Mk8cg2~GX}h5u?`kid7Yyy>)1c34R9AWk{b&DMxTY$H{MOaUUDP))%6@q9y@qWFs6qI2nXmUdhGeNF2h!4};a@Cw`tTNQO)TSvs>B*F-|D|b7!f$xH85APtez5zMNitXW8+Z0rrrX-0VWmN#~273SFQ{>mU4+{TFe=8Wsgh4jOG82o_avfK3wBqoDv2#z|YbSOG+_6dUSPNg!ak|d?Q?l&BHc^T3|F?}^b;1-`=c|n-ov>iRs=rp-b2ae^ufS@^7li@V>M$>w_6zP3|Evuf&(w-M3$+aeTS8r{ylsK)l4~6^hfbB^?dNk9qSJVXx%0kpqyYxbja&6|zNL}Tzr@=PCX}Qs<j<B@0H8v0w4e1_C=i8n!-G<}jv<ML!kbtIf*#fghba}$*S++`oY-w&p%XHJewY}k^=44#Lw~qsY{fkbFYU5_TvqAGp#Cgb>d`;VLD(PKG!p<92~XM3#88_XH;SQ<V|_y{lnXC>6yowy5?kP0fr~x3UxzAK2SRojzBptU9RCp}MT#(|nZh5w1H16}%AW%RRq^*$O{u>;Co<O0h2|WTE-|-Y@D_-0v)JFC&(Uy=Z>kxxHJ~TIIHX13SR?|S_^GYQOSH<_&r=iX8o4U5#|YEy2v?586N&B%58VV?g{Dm1=^SdRAD##^7g>-6RE#Q%aX@+<ka%PyEOq_;lV;eX;d<9%ekw)49J0MwD|QdFS#x^Xly$sM?7n)WnzPE9x(r-a=h)wF$uaU2(LcX>ttTB<T@Sy6={_&jWeh|@_Hsz1h)pa80yXjUY^6?v>(jOa{`CfSZNMUKtm1cGvk%T*0VagU_d_$$4vrwh)OSBy^|Q?IJj;<9gMUgjy7S>1hum_={tlAua&-WI8mvcIKN#N;;1}q1u~^x3o2<d`P2gMzdGgDt?AJE2SR$__rxn3bA)G4(*&R_9*<sFrmT*lweauS#!+3-f<JSigR674+aGoD%`V}3L8)|p-_C#Z8c$6w`p-7oV;P*{ZS%|Rx=X~fO@uISARWh}Z<mhmAR%`CrN?183%8R(m8tl*#fX|C|+u_hCg!jF1qd_#{0JuXRDdvJqNN>v${@QKS_sQvYA|ZKcRQmsI{VbwPl;$QxWRjl?q>?#JjX~8}f(nAyvhW~9D4ZE##1p7{X`L+tkZ|rtp!-<G*L{bD^ML#aW}Y6!=a|}X-7&Rc;Z8g(RQ9rd!uA#rB4<KBb_<Jr!g^*MhPMAVn<+b`R*WhqN|~YCt~0^II38jEC~S*=J6`$RuI)*R7x#0`+aV;xkmZeGkD-Giwz*qZh~JAe!7&8oEn=ThBvXiy;$5&=F!=+F-NcmU<1k4M!Z|DiGHCU0#DS?sQ};k<`sPEed?O#lV!<c$dIbN`E6@h)r3_;U*N+g(sP^$Fx^N&a3UB#`HHzD_=4pl58%lg|=bblF4`0tZ-u0yutBg1)V~Fxe@+icc3a_bq&rsjqhN$)3I{36oNpsAF{pyo?k)MCc_V**)L-##&SS}n;1Y?e;_3t~u2_z|qA<U0~!hrS2;VDOPCz~gz@E0}6C`Ic?tZ>+gmZ%&A1x5@+q&14sihBFWtHe-uEZ|icY5J4n7@*|X#P-1VKB!8=On26YM@Vk>?EZQnK@NTcvuI!k6<_UbPUV3tRGJZP`pQf3WO(vX+&HkHk7j~~qck|&y!ql9$mvhwIfPy0xjK)ns%mJyhC#B)+y(dqmo~*e*-onqZW?bd)rh;yriLNaAm}<qxo!QSW3O1~O0gLEj|~AsE`ngS3``RS7&+2HQO0M}Qmxma)47gnAM=c;81gfp{CI0h*MR^I+Vy)lZ!ym$Q0H)h`&>#o$%Rk0S_yWr5|%S1*j%h?h(>?VE~M>L#Kf>!4v#~MfF61QfWg|7z8LRU2d3U2gbH@uFBmX%hFC;B!DT=_!5s<V_73%U5Em*1em}6!CRZ_{+|MDv?@;q_@ibwJgaB8GLgc54CaxSNFf#Y<V~U<$GFD+%;f-K}Fv&KFdZ(~KZPkC>@&bN|CS?F~u)&R7JY*0ExJT}Bh5juEl17IAL7^AoNSm^oip4g;P}=qj%^4CbKaA{C1ODE9pWWdlSTRiNG<Z62sx?c#*aPIxKq5Sk7);skjd^x#^|)(I*HK;J4&B2=$eMG`7o{c1Ytzy8utB{yuPu?UM#ztf<ET}HHeqC_P+Vl;1L=$Ff!McMKLz?lqTRr8wo2rvaPN-N3N>QE1U_|;&bDwZ7-2<MB?m!acSt2%mf-TMk*BKl3;W7BEA6Y-36lmXbTooHX^Waq2q!cX0C$3q17j!CrTZ^X`y3iS1kIT`DN?)iU^&Z_vMn>H0!w&s#br*JSzA)1`(QvnOX8(~zLZDNdg$K(Qu(|P;C;tI71LT|a6LzIu*@|LFXn=J<i_n@DzQubFuU$-VIo3Ydavl)RWU$@MQpR)KS_zhkjnu)!J?TaHVP<YW1Vjq#Ge6rV002a0JEk8{QrLbU3-Ui=vRBIw7Lk!jO}z&OG5f-qvqBcdp;0YDgWR9aG0u6N-2|+N$#kzjs9Lq|A*Iy5GDa50SN(Cd>?kM`Fi<k#0qQWvlV{#y2c|yZ2OJfBpK0FTl%9tW?D)sEI}TR=NRlkY-0J|M0J)&7|WMBBpC!N7|YB|1+)L#XlbsF2Al2>iGIX?iYJQlbTpb$3)iqPW7$&t{QMM)6i`4y!Zjb;10(H40#Q}J_xOdd>38(Q@YS_U;rj&z+iNSglggG9`b~tGv`V6ipP%__b}edI_6k|ni$+FULTy&URdsQRGbZtTPP}n+o`iyw0+fL{R>jncl#MlkWc{CZ`HGLmqOtw+ULS4|!i0(HKeWvU5ZhiJ0ZufP2^J+jPg2@sT-NlT?Qk{`Y1_~LZr1^nHGK)CJ+^Hc$DCM;eM%;n_Y62D{U<CaC?U?lPmr?UqyU5jE13e4mD9tG6T1|~j9wVNTrgSBwWF${M$aPKW@4szvCgT)+jfa;Sc-}Hud6}@6Bkh^^bvWM0!QbHSxG6$I4r|Dm1S~?rFE%nY>+OOR#li*k(dC2(0+)ruoyf;1dXp`SlWMR8Dz}F%qPnh&F)&(UReCSM&|Sg>+4v;viK_xb&o!)1&_zYLd-xm3#l;s0%4$Y59!#_-+NtE|0kwY7RKw6P~y0^EOyK%EMr;k@jdsbNWs+#%Q(0n_vj~>YD%)q0)0R<RI0r`)ky_6kC3=<VGpYIL+x*fO<eOP4t)hy;TKVq)=zmn8pj9_F`@XdkNFtp)GVNp;g$>}qFE<vdD~?CpmQUAKunVGB5gTC3(B<c^~cht9!4Yzp%8_v9VrD$NTQeLUcKv-Gd}0q`?+*7LO7>$UOPrNnL?+u9d-2ed(W$!a7x%*Y4qq^eUiHKb{U9!hz1zh0uBp`N`g#<di3|Y+Z}aUtL&zgQrNHEp*w7r@pW}mR!E<m481}qYlTw23Y%Y)k9veNQjR<5GJe6qs-ZAZ_7^6@(l<}?d{2hT31dRN6wbK)e8N_=H_->gjhy?j{!-E2i%)>;*nE_}c|%C34r)LC#O|?+p?3Kp(ndK$T~2O1*C}&(lDl+O5<t)4yRZ^AbIo|mKIx`|7n4ius!+j%VIdJ+3=o*3L#@YSLt?}}OiW{8&vkWqxXKjb!m31>sC~Rq9_NY90j33cG>?&pWw*44rcuyB8h}kHfc6^o4?5cuHV!*SbQ8=&L(Op3KPI;6cnAb$thF9|0(45FA7P%6&<1}2XQWaIJ3d(*dUfqEI_Dj$<5}CAwgU$o0~j!95o$jgsdRJB32BY<Nq@3o^fxPXj>;-wl+LS%&`cH>=|DjM(;X>vZoVmJrCzz)pVxNuIc<>|v0XzdU!*=|WuFfEi?6zL8Xc^2IytFqf6&e79O)quf|w{!5%I);AoS->LfYK3=aiDx>5kTxuvSWAl@Qjh9P4y3dWDk4_+X^|>U)#}@?6l63|(~&W#s8p#^)gA86SP^UUfaAL)eo+9;bG6NI@wHl02vcdKb?O004-9fC6(c0319#9uZ2!;b1(Nr19K7w1EZ>$&rM}Lgp}O7%s%&2+?p9Gl)<E298K!+7wX+@zUEtXfbPXfkzz7(?Qg7+KCZAaA0{yQzdNDs5!3?ZV>8rw&PbhRSGUVta`_i^-TyUt=IhU0l@E+C?_U>!YKg3T$V%Wij;yE5f{ewq=fwf$lmqhx(cjNb!ZO`E>Hr{d}+UtdTAriPFbC<l(GsjvW6W#`l4Eb$im5I82G)0VR)Sc+G648D*nc22K@>oK_i`xmEe4j;ka`UXi?gMf-F{IFMw{A>^4=ZKpM&_5D#-ads=JBlnrF>e626dY9NY>Aq+9cCE}<*kr5ATZHsM@_QtOY^#8cXsxTLCEcLUzAk+0Y$Gf_H2k!t^Z$dCz-!ov=Dz4rXcop)LOd{vHC_rJSz4Yr(BT&?W9~$SZYOvrk{Hr{ooQhM2y-}M|TIbN?)l^WunMqJ-$cMZg%Z8;ezdw&On_h3#`HVF1l7swy4f06vdEBKy!I7u2U5mQVOFu7R$$P$~dAbptY@Cr!XRUH?ss?ZtK^h<=YA`o~Jy+8MkB&*E+^a9@jE4dCXI=;=Lo#eZ0{dR%)R*>-78`}Xg-?&1WH-!1!oZO?9uK0bmw1!*qh#gBrj0uCN$;xxdl<6FS>x%QUE$9Da^q7^kVCO*X<eap?B?gWWrar~F!Yn_cYB|BN%9G}nsmn${kn{QEn4I=>tI=Ej&A8|m8UgZg~g=KhpAFJriSuYsX0}nRC~(D1uP_U{msKYqpS%2m<{2ExaE4rM>1Idpz=4gRaKj|kp4Z2vVVetwrZ^G(#04GEnTA>s0c8gvImyyf+YL$uj-T5-L}mwKl+RdiX#VB>yaW6=m9JXtVRZYtbo-k{6*F$aV_Lqn%7KgOr@7um}IvB$%++eO*MnIzv^ffbsa4`Q+-&C@L*hTSP|f`6dNSN3gk8|tc=>Yu@LB!p*3JR7~uaO!F`vjkKSZVPxqkp*gD4~LRATCSN|3>oWdvqPIR<rI?fIlWD9vm+<!#;=_oZ8Bh?F`9b0c@3_^ht=_N006_jSGeBfC2FuhCs1_#d$b<X-je)WU$k;{%L!kcFrAH#>GHve>3z4@a%yUFmZ61C||m=zUbS=G?OfuPUqU2NxTdR_^e>E#0~mUW=9LrYyXnV5X~%@u#QiLTV;$6@Xt$^MefPh#|XJq+S%O2yP^8n#(Q0wH>d_EE|7LX)-Am^D93#$Lv(;6Wba^1i@oEO#<h3T1uYwZ}m-ET(24w<xW?BJ;XmzG5O=?xR=`LB%0zG6KjA)+$47a__4cO#tN{*hcwk@N_RX;Os-i#sjE+gvu|~`@~6gdpB1}!vQ49<WAccgvyW4N2k7QQ~2WLnhG+PuCjIL{C7FVXF^V3^|u+EK{XbY=Ld;x>sW3=l~H9}uI9%?aWZ$r>#dIxEbX1U-@>7u<R8*;G&wv@o>}^GEMqTr{_YGlWyejl#bz>-5m9pL1e_Xpr?-1^SO^S2et_%;ppCi++CY`81$$7WX&y=MIXsKA4Ktm$Pcg!jpq}kgF8N%85a#4ELo!&B4V|h@LBT-=S&tdeaFeLC=DELrZB1Q(cBJ?C)mu_%IOj4l6$aT)z@*it?~&M0x`H}eCe`s8zCYsWb&;Fj$=aJeHvD>(eLV)(I0;5w@e$W*Pz6O$LwB+XgTxkr$Bo7sMjK6MT~JBtTFgPR-f%MG)PWpP0Wk>ga1tABdMlL$_k;w49n>dORI|89M%-a^H~iq@kaZonwpQ<PO-(`mxWM_%MfHTg>k~Dz?Z=t?y2gvi=hNB2K;X`rLGIY`_sLIix1RW_59N7m9^<)0AG{Ghver@dJY4w~JzRG*%0{d6QcCQLS%FJ|5J2GNtaHcB4MU2m@tJT0LDoVTx?f}-bkj-z(-6FRo{?3qfGco|N_7^zv~f)w{hXpx4_Q`XI$|fRBG_(NPiTqwK<Xim6L01)ax^LnDIBaJ#7U3$3@B~HbIGcu-lB5J9$J_2NIu6FRL#8vcHj6>LRAUbkJoQJ+kgr@@I4RS<Do!7hn`8U6Hs$4>s}5%eSks9R3P+rTnVAyTV5hSNLuE*f>H>S;+^ZMt1hc{nBX8F6J$f_f)IsbMN!iD(x@&amy^XJ6$lK&9L`ovEnw;DChIKqZEH&)%<dGE!0FO@QNU!EaF-toMwFiNwy|v0ip%pmC=;X=*+*vyCWYXzHRdtwD)Z=23dU50qUzL8<|25bk%wfahM|?H_+p6fEgeRMYG!;hG&UI!osn^Uq#t0)a)kcsWDd($OLQ9b-PSFWj##frg5&tpdl^2BoAQ=0Hon_UtP|vmu`HH%zGyO-m-v2C)IS6y@+5$Tx2V(*0Wsm#vTsZMrYtgNf78vW6sZcNNYfbO88?|sRr!B-@$``pK*|BYZFF1lk^8^SJjq<j?-3bshy~jTYKcVo*Bp0F?ep~0(8%VX;pUm621lA$bmXPsGF3^~t8ooXPmDWa2O`XmJg}zuA?6g;QqO(|S*A4-oJ#O7RjgW$UzCOzfju7GJ|HpQZm>JJ=^*mcMrsB`506z;;v_F0E5^(0_ZgZb4af(3hSR9bcCUl)kgC7brcqtnR_Og1HJwdC8?YEG%-yu&2LtX8Ci^9LyYsy2wY!_osGYj7R4Vt#WBU`7#Lf5noMk8g8%_8t&frxbc?wg-`YTVqUqBnd6XUWC+H`g}CmJ+|40goe1aY*&-5hK^Yki&&Nt)}#me^DIymI1Adz={VaRe+PHbc7bc~-_fX1-mxf6sSV8u}H{6KLzcWLGJ#yLIyR=h9?Az-R<0z<{KvAB6hs8<OIv-h%##(-uC_9yX5+Q9Nzp#X9O!kKejgx6X=KA6U<Z+||Ut+bih9Q^tL5`AnD0?z3fPEXy?(8%H{JZsTlMZ(q@dD(GwDXkjZzq(MAeaq+my{k$(ws-`#QK-G0}DX0yNm0G8WAFiV$%T-nsj4FoU0t6HSw@E=WF91cCe5iMm`EP|dpuYsvlhaP0lO2gzQ9<Tfs^1`c;ME@=x(XC(-rW?;f{k*fGfGGfQX!=-_;sFsXKOt~4PN>YdHcR_nE1zeB2|p{X@~VL2L#3!QNWas>`$XNS9pd%!j?7TLF>?e9T>S0F*a_NQF@3XhC!K9jQ7JFvxDuGwNVz82GUYoZ(-VF>e<gx2}$H+zY1RRN_GpkxQ8CCOfEt#f<bb_0%`w?fv?_)12woGx1`3obTXyf4;(E2z#WB%!Eg>NQaj!qUP;K;Vicl)Jky5pWl?cgY_J?ijiCck2_z1qXUKCozs1<sAvewL#Ss{x%LLd2=gP^QfD46e8hG?@Z#loL-tQhn&*IVCs7Mc08V&qB+Jm1oREGQ|V`aV-mRFf!3>J_>suv0`uxx2owj#^*aGR)^l0bTYF6KD|gGSOdhs$MBITR9KdJWeA3aQC5t^?A8Y};2A#8B24ld_a<3j(!h{KzGxKY^l2h@sG&v{e2)ES0iIqYE%>g<wdl7oVZF73$@HgrEtjiDP2ewtneEp1iuzgt%k~N;fid#*#zp4$s96)}_K25C=Ed=#vR)eH+ik0j3c|72W|gc1%KsaL+x4#jUekDJB@G>V{DB$4R~q#h&}1Y~uP6yrq~2aA#<b5{Ui*e<-^`^<)_`qPV!EYvc`D!7eCQFm$qXW!!>&F{Y!<6!FN6m4e_UxJni+GSDRxCZT+(4mHhl?tXxj0f}LeU-{%hQvmiz+!Wp(PB}*Pg%Cs23ZVA5Z%YW(ypvEpsxB05#MkK4aRm$3TLJksP>*nG=;f-=yC|C+N{}Z60X()gdC$|rhX=Q}FnZVM@d71aiDmr;G0NLdGPW;JWmC6UpwRvTYM2t5f`ifY`guK7E~f{6cF)62XIC;*?Lk+rXGLcwUq%nMhm~CDk{ZP882DPMC$oK!8O<bnAL!}p3+eCfw_$(w>T6EC_p)G>>Pwn=nXM;5n3%vw!$j3c5c!;LNd^EI7Lb9F>O83gvg+a4qzDowC~ydvy=H6r-T>wG1}HrMG>+)~$FpH_>L@i3ecGU|rBA?4TBx)DC>RG^=V?p+>IMEVFF6CLy0FB}=Lm8NX`7ymS$BIk^f4m2hwenA7GyvDdk2CB+|}g-<;6+!Af5mX^jaFfD~3;)fnOzs4l-hVy+R`$8KPg_9FVMS^FyL=;`}!8rpmEkI<ct-D04b(=4AOE**hZg%h^qco=OFeL(>X04T;Ee(lMpTw(>XZFpJ85e-D2*@VV^m;>p&TQWD9_wm(@p5Ghb>fU8Dg`n%CJwo6z!yAH!2s~gm^5mps2-ArTd8s}xcqXEA)gFu{R3~IS(8J4uQi!R_s$uFM1{45<OX$UK0xf|^efG2P~$l+KA*3K4F1mqcFQPhI^GH5;zl9S-ndOqKk+I>gqTxgkG4K1PNAdV6KmnY!W`}5RjbNlN`t^o-`SEr#1ya)+;k8lb)d*?f#wgk!5mH-SA6dX~3>w-?v+M9^cC&DLq-0q$x#02oz?$z^_J|5W4@%<4h$4}gupQu&P`6y5og2%;Y;3*JDLH(EkmS{_M&mbsP&Z3W375;KoHC)(IIou-GTsR~ZGyCcKtk>`*3$Qx&`yhZR=Xspi9i$A2`oE{MI=|q98*d;L914Gd8QTr)snqNS#uf9u^#KW%m1kKCBP^^0`02DvhKBXk5N=*{qHK&JLM~e#;je!|G7EsqX%gWDG}o5=TG}HJ#nyQ{H{d6yy9Yrlx6=hx`Wa#X$%j}eFXn?dqn{qAm&FeVu@(m|4~!ub^?5ooN2HoE6-^#)RGx!69Lm-Ve}(yaoNnVk+MC0gBE}qt<nKp^B4UTz%n(k7=4HLIp>aDYuS^gM;Zi<S^pvtFVjEghq}#V<l=Ku5eKBXyB&um_mx4!V*#{BU0Z}!HQk$a8liw_}k((Kw9(-5W8@l<Sv){KA%81-$Ru(cKbEo<6$D#4K$cJ^?_#)JAinh%E7N`6e-=D^+B3qDq%d?6kDzfGn*qr{jL4iUknUiA}KmJVKhIlFXes*OcP?0NVlqU)Jx}s@<@EDHbL)CD{yi&@-nImed%`d!QHb4t9&GN7WSA7f*d&t#*+_-zJ3G<+XnnK53meo)waL9W>R1Ec}81xvPWgjl<x3OV|^Z$gzmRl_0vvOc)%GYlWr`p_Iz`?@!nK@9g7C7DwWEaUm+;57b{`Q~6aM9m@VPHa7oY|Q%^vdSQ0EAN=^vNJT&w+jsC6NJ)uE&Eu9K_(U>OswBy6t2>GbmEFCAJVYoW}`dcr8KEB0oH19<-qS2RX=b&s-f?r9H25m`{+|#j{zO0PL#S63|Ro**V%83RxPdNfDEYm7Z&JP0S7TD5QrYZ7A{L;zaYo;$3r=<jk58lMj&EFO6YW=^?|{x5)9#l5vn{;F)r620S!ZzoWC_z`9Qa%MQc{AK!W~y-2PL<@<2h%BEXVN><gEL)#@*bF|Vu_PRLsz||OyIbL+!8>+~=>3=X!)uXZ49u@<SJEsvQF7QtvDf<G$il_FP<w=v}_B$h=peIV?wZQAs#6PkTd~D&Vhv5944+#iC7)N$i=tG;+8(*+Xz3HkDvkY0A(^H&;KLRj|Z&zFoae$1U+X6(M4H*$zSBUrH<3ontOYVIWl)FsiQHATUz6y30bniPS7n=iNt=c)M515x5^lmmGc@fSsfRB-$_w=riv<L`$t@S|2YvS`6(Vx#ol$B@`IZbH0XPGcWvEL?}QDO8z$BV)S2!Jw}-g<ms;@N*02rVe49`vT9as&z*rB@<hu6+#+Zl<&qIa&Oj<k?qcIE<NL${7a%o#}d%Nb~KxaMq(jq&VF!<-u?v0T@-F({VBgauygbCaSNBpIB8X``OCe1++vVj0q^|d^hH95NHvaK5lu5XEuH*OLy>JU&;A+pgaZ*YXI<15`~he42>5AQZB6NiA1zdBBIYN4{<+t=daw)$o-FFK=zWzh@b;pq`CR5bDAR?`dzSlQmUY6T4oi&si}tc>gJgQ(EBEkavxS6F|^zU#7Aa(M^&+#8yem;jq%5Ojo57$yiuL`!B_M>{Y$@dGbRBB*IRNDtWd@zZ<p4v&d4N$03^L-iiS)Xk98Pb49ENsl2|aLAegRGUL(>?n`q#Ia=7QkA^<#z^^6?l5=AqhbNsP5>Tw)MfPnz6y?5gh@*<=O^pAm5FpVs=<We@N%DkL72|=wfDxj8~IP!0wN$?-^jzxZuA!FtZo5IU%M^(Qm5sb{1LRzUKrMv=Iv%=~*09m^VdY48Fiv#7#*ICU~{MU$7bO6U18nvSRHVj*CcY7U0#J}oh0l02{UWh=ki<TV(?rn;rGsS%A4m+l)Wev(}1CFaHrqa$X(~mhD?w|yNy)-gyP(?foGP2QXl+jw{PD1J@ulMr81TbgWyRDYJpu<IdS9UnUM1@}@F%kOP#XE{IZnLr<Pa>|79R+GE&I$nxJlo+lRns)bG}}y5^a(^|8A=(@By5c5G_WJRpF&ejsvXb1dDM^TK(C~&jV_!g7suzhcoE)Fo*bc757hP$W&oO($vD$c%n{v(RZRM)@o|c;qmjNQul<Qm`Q^e=6!X$>P2gwsf{xs42i?2ovk%!<Pfo9RkpsUi?*Uo_tqINzeW7oI3UjH(q*5tgSR@g}W^137Eedrz=<+LZExW8q7K;R1iKUqf4M~plLXc{u$y|s(Elwy^I@b&w^LV-k%-bKPZ?c0p;O(uUiha$uR(NfKxzfnS!?@9=0FL+szuD8%=kyirF!Fmggah9_D-#O<=|ycd7I1|+|B_5=RRNo<yi>LJCx#Rdiwdj4Ph|Y^!GYa5#*K{Cn+TC>{HdrmsD+6a75gLQRq><sX7VOmep~#cW9~uSjTA|o0JpihhV&FjxnR%C)>x@qO1LJzgh6k_77xeykvD>R6SCdR&rP{lloYAZKloXk8!0yqV#}hPVbH4N(?Q!^DdDP=7zy1)>cwliDbUPpu5Fp!a(KM!GLl`n=pjQa&VvLV_3M#SasSv?Z7N3TTFKDD(FC}u<o_TEPHtCh4=ymE)>%6PF4=I1gt`lpmcRSz9J~<Wz+f(7ZV<EL3EDL&Bjq`{APVF;1d*RgVc`!|(604U4$8$&5L6D@=<1z-lM4DqkjybaOUvw)4ekmlpnfJ859}#n&XeGz4Kvna1ohc9mt&+0oPzf@b~S*NY$XkrH`ks-CB~<t{03(eNgP0=iMb0N5S^+8{rN>~RV6_<LY!^Oi@7IGq#z&E9Sn&pa)V2z-Vxs7Chh*XcK02o9LNNp9l8m?$PAGY&KZbbHf~W|;li$W&Z3HuBTWC*><tgtb}sDe*OY=nsa5CR>>^NG9!iv28uTj^4D6d<<SYwH9W3UN<B6j^Z+DFPc4a@3R{vo$0|~(bD=<wb;41#*D8yeJka+nouajbaK-&<vMp`%}^&rj_X<Z3V!es|-nbFK@=bi5%R;I|Hu<mUq^T&Lffq2)tM%Vh1p!|3y{uDqMz;>9_++COtMu#9{21#{>QLC7C4q$1p4-AczpQHais8sTz2pDFBB1L+4ts%TrJ4<OQOQJF5wExDm_1+7fwS1{Sc*i#D6K!lQtYm14L}br6C03x-qZ(vDZ1CEkd0&Ql1z09wvqZ!%i<o^PGb5c-p2?DNLqH0x+~+eSz$XvqLI+<UuLt0RQ(>!0D0!cC8p)x0Yam^kUpbJIgG3unr)MIXFp+En_m2=d0lro{FI-r_WQ=1)2)Ax|%dx<UXa^j3u_tk1y5_aGEDf*xqDz#;vIardpi#$amFl1%t`))Y?U|j!GO;AYAqAwMdNMQ*ZE&&geo|5*c8%MCswwom`@>`D#H?fEIb37!ACB4n7|kNV7qOS3SNb&Kq~x9;Hj`e#5oqWQQ&8H^tWaw7N`oYnKJil6-6^-iys1`}$M&i|uw}n)BPZOZxoL6>ile2I_!^HwL(f#(?L`8fY+C|>sV3{QZM0&ie4VYuCjV9`3fVHPG|<bpka%H{u!wt+^Lt-@_J*r*!ZEWTdnB4uPa99&zEjBtG{R8H;lyx`87N$L4M#XHKRCDO63%Xu3D?|9xmx!x1-x7O@z%-3I``K0ki?A;yy>7cPk{kFexj$m@mm#q9yhvpyjlXGi3f?9T&V4eu1Gu=;k+hb>p>;L7#4@=t+?4D?wf|%c&I*z$c@kMY)o1BQVRk{^N6Pm_mtk$LHamg`3<g2kv)p%W2gf7dVJ$`;%*%`Q+Szqy3==)1Yp~=rHr;Fh^MyN9&{B!*S0L^6!B+Fblhd|1n3`wEI6cgt&T;7a<U7YT8Pnh?v>z|Ucg<<tq2ii7xvCAs3cQw9^u9TlIJ9W21WFJ&G7?RG#U$sA>i}reIk*#Y#LxU$Yrm8s}zZW)dG>9wWLGVqr&NZIImB1%%wA&y|J0O*am3PJ?RRT*|(zt@x#*GZfb~H1}%q?b;a}h7QalZ(|Ks}mu+J3yNclwyq5DmFpG>M*x#0ShZ>iQ6DS}J{nbe*!ZkaeCs<E-+e=m{9yCXfz91BHP6oN{&7H=r3ANU*n;|XKxCJcE_mJL2Fkm}NsLa~qWWJ<Fg^E|AB;2tQ=QqS_k6eX20}XIo$nnO&YNNiLFB|R#KEf4;tBd})bFmQ+OeB<aAe*On91LBRIPj3;DOu?gYJ{Vk^#v^Tsl}KQ|4$*JjPPhr_7q1m2ksGa?@qMx@z#TO=Q^%CBC4Kb*;Tu19Z?;6yBjH3KO5a9r34Ab)$^)hm-h>@p6J7Pd~{hkS^34>fg}RfhGV#^9n!INgMmr_G;n|W0ADBX<w=3Xj<8ODVL9P&7$mLrX}Q~$sGQ7irIYGeL2D7Wu(s0GE|p>?!cMt#Kq<CZa}SxxA;2_7xe!R}NpzZ=${~BzMat@fttnF%_{VvH@^HwWyAft8x9{r-CXl1C<CuWZ)D@GFl@aWMOoRP1yGEy2#U+<@m3t7$b^iX(+1!It<!i3L-bAv34qORr{`1o^5sET`Fpi<;32&RpQA0t>ZyMrEO}*ibw?eQ14f1Ij59@M4uJIeT{h%g=FVP4Xk08isv7fN9m6L@I-iJXshTAw7rRf$7!G6przdI?cowfb1tnLW_eVV0r*=<xZ%F&Hb!hE7#@+6^vB79mC6m?oK73tO3>xiu){wwBG8Hu@O|8AE8qBcMx^6)w<cB2gB$8tF_zW(*aDN%&B%!$&!Y2$nvt7G`sq;-?%<SfiI$hwd{H5e67eU^=2<Vv_g?9AjKfg^_|T;<fM#>yq-mEM?1#9jxi$g3S2k7o+!$}fd+Z~;SW#oM)I3u8Ha1*2y;df1dkzl0PVtsF8M8_>@dbg(xUyKzhLmIDuRpHx@c4zj@4olyGYA^S7fEUm6P;p=ec99Y=2AQydM^!!+n565)czfl1d*b{e=a9ap2g?MyNnImi+2&0jG;`m%9W^A;2b-pIp1em072wPk{l2@+-O&~?=U%W92B(*5fTNhwa`WBkN5Y`;6P$@JP9kh`Q|2(1%yM(zF{AW@Q5(FAO>a!++^z6_j`v+=}5?W}Uldc+4HsvCqB{k~0HoA^Ugrj0<YJ8s8Z|6#3`?!58c#}5xlm=+O)(=4(aY%iO3n<iKn}I0d`%yUlB1%XIa9=A((0Kgo!Hypt#?%@Q@u;ee0KRmxFMMRc84nuS94m8p$UUOR2pnibizL26*kKTp0_yEL1HNJ5SFH=%`O{cY+Xd;Krnz%k8B?s?k@7T)AD-5%#{>wly7@h1oOJ6UJl*G=y>!uwAXV$!&Lk<1hI}>}ezswr!xa@kZ0{OXyuVhDOf2O;*qRk?p&{KKV*tFp$mcGySoPA<Kw|be_}E7P&Pf5%Ou}c)N~3~bJb-h8C7GuD17;XUJt;cL#5bZMAsQ(l&*m6^pitol<dkxhTt+9h3ch>c0hb#iBt*J{Z-VgJfSU~;z6L!ee2<?Vx-(0=bc}W^9%qKE6*z;tr#jT-Tg_FYFITQ*TrgP^Yq(8(!0P=&kImGH&pJiBC#mXWNf?<f?#NA|4)TV)>9{A`f;3-k&yvu+oB&=8FpaAmSDb)ppXE})Xe7FZr1H#0HxkBg<C}xy3oi&fG?z(VTU_J32FrkSOoNAw9_gwIKanY=&(&Q15z(*ql4}+|Q55I{o+EY{vfGkGFxE&dnlx7|ppqP}lM4l!1}|$XlhgOYkU0%~Y~F-Bp@^VAO)GueOM?vzKzX#=Dt^<&owtY6PLUS#j{AJlCsGC8W5-3~8sMWci(Wp?Mcvk;661c`dO<`s%_%03)KkP{GW*+nf*BezJQnrb@ZrDEN{lzw*z60K+y4X$S0MT>Yb(qrEgJSy6l1=+r2=Pc#qj2rT3v9T+Y{wcVdsJ|HtoTF4VwJN9=T35*P9Yxp}Li+J6POn{AXysX`Wj?kio!G=GFt(Xhu*cM&fXjYHc7=fvuX?h$)L^P1r8joR_deE-S&RejxZ`S_Fu;>Pob_V25U*VLIVxR9%?M=n-}P$E7+Iv};}UO0I;AK54N5gS$dHC+vNB<QTjTjM*;FGakgr<Sw+4K*e6nH&=|so4r3d6~mN3yi*)#BsTgOa|-kgSYy{v&drYWVZq=I1wS-|a@?1o+JJQuJnwwM-EY|;oq5L^YXOaq7n;D8$cG!V9C~;_hpx6^t3Esdo9h0=ni#-~FF&7;DK~a+gVFq+0duK6fj3;B1kHeEUnw(H>;)*&DM+`azkukN8|+>-J>41f5K^<?W4tlEPoEbK+H7Re;=JJ(k}!}fJZqI$41UtPG(G)%b$nLaCBGA%k@LM@A<_s<DRg%5y`U+Piv=xYCs2WNa(>gS7|4}H5%$BCB+du3?ll%z;H<?HeWlp?j7;z)dqhN0OfAALh09gWzMv;2Qu*mibYN5x`+7+BkpB_E{rq8Q=BD?*U{Gg&F&S^4E~iUEH4eb12rK&+8-qU-G2@{dvzkA=kT;~|_`+6KE*AU?pA%-)9H`yaNC@#|)b8JuDxZ2}0dwI?tJIF(v|<BC_P&zz(+xe&1?n_gU|aNeEFR{Vdp7jw_zyU3R>;>mFzswjArBuk564`h!SLbUy#O20nBLQT@0_nX2}Mo8H(i1XfbN2Gzb1Tmyds6;tFGp)E`xsi*&@XM(!Plr;;l<&hpFG`?h60b2mR?^?E(PUvcxx;a+&!V!J%Q~P9Cc{$i@w7EL9yf8vQaE#R!_Qu~mWnn?oz9W4*<dVWUFDySTHPiKih1EJ0}0r($vdIag2YBomd5n9)*!!tiu^)Nc7?E>2K2kQ`lO=icpFfYk0^2ir;qT6@Yv$qthkN>=W?HM`0RQqToQOEL_nyz#}zDafqH&ju9*^T=H}l&tfjv$ia6g#0NysPgJZftoQ};8i#R#^vwCAg%@Kv}4Jxt2RF_o}adT9>#!DhC~m`20_=c3e8KV3SI$SW#P;PGB1}%sp5!s&TJt&lG803@6`O{`KE;A^qbe#Dtb|rSmc3>r;XE-<MDqSg10VD9%2duaGN^Yg*1=}Dfo_=FNkQ8gKF4cl>7z!q=^5w9x1}(|5;<X=3wE9YT#mkwOUcsaszkr4a)WhN2hOmp;x;T6nHw`8Y;d1%<zM<lNl??3X(ZxtC2D|Ldi<yVqaNd<uGNShbi6<Q9jMdV<Wf&OVHSx@IfS}Xrf{cPKs2K_S9x?G@m6WuqC3@NzgN?S&xy{k1@pZx{%N1wuN43LUYhW>QEEd473fr$@QZD<orKQFRScn!2JIs?R8o}cI+t?f)rgOvD3GyxSgfJ#rvd!Q18f&tU+wP1i)JZqmFfe!w?~D8s+9DB>m*IuJRgg=CO6b^Hgj>C|#^#7AKG*3}TeMVbh+9YS@rs%`XIB_Wp3&AgO<%0h$H@XyjePMCHBWN3PP$Ab})xVsd=7!NV$b6a9Cqd**|(g>(wUC+-TcH*iakY8c8iM~~hd(U#t#(gzE@Ot8I!pdZSy5Oe1Hgr`#V_}t7h+%PGcfiLEmfdR!aajphcys6jD>42%Oj;4q%IfIT?j;U6c>5Fj&!b?KOfY(&ZT%sw5vX5p2Pu0X6^J(&j5(61bp*yPD>xQ7GO28maYQawph<RaRmr6$sa7W5rH70WOz`j@wVZ`n*@InK3u|_a~uFF2gURP$H@x4|69-DQDDVQh1R_#BQd6;o*X&pf#kuHsLSN-H5)nGidtC{=_FS}ytUtv`N2_T^B!=VIA_v+d2?Zwz3t)ix``x0Om1FTMgbJkBzs3r803)2IBA!0tbrC03Lu5unUMhOHzd&h7`Rh@4a*Bs*`8_GF%CY!f%tp)$^!>STp>iA(_?7Eq&Kc|CHzThY-a7|FcsLf;;BzEQMy!w3)MjeiuVM1iwk{>f?;-x<=Bxge<{k{8g6=O)FTj&c-L{<>)79*ljS3Du!blDttOz1hy!`^(}ZZ+NdCnA5r_3w{lG0${0!bhOEb~?8twQm~kK`=gBtt4EiOI2$Mwu{G+hwSQerZSq~p>aFoJKBQz35gV}JfQ`C&~#Dnz!}xZGS7XFIJ#Az#d!ML8U99DnyTYRF~e|zLRa_;kz2@=g&mf;6;D4;WT^g|R?_w0Lsplo@g{yi+Y=cI1fOV}PyH9^59pIKR)(_Ss}p5`c2;&>eHk_zLV?Cp_XEF!e3L!`Wxayc%r>s)!QU}?Y`COX=kPyiIz>kGI1O*3^uF;Orm;bSeDpihTgJ0!bTvQl0{fDH#E#-=_gzHy5#3?<0!z6!FYwj08`f!oWuMsmeBBZaXohdE+fBCjh=3Z+%wb67NX!4w+AjJi`OnqJZ19I0?Keb}NeomA%RpWJIc}krTFuCPV2<#q)lL{lZ_qKeZDi64q-xf^UYrl-jD3`R1;$(jDk~c7vfn<!vLUyxu(Se7dmco-rpYaz7#a<3)#}!;-gPz3%$MoQJ#P?OjY3p7=m(2*sVeJWS8od143Q1kkNGIREJ$pvVw{65t_kY{tbJ*hhfmXT1VE|}0;dQw7B+kW=>9mBEFQ?qsTEo?#+`~3gxT3TMf0+&B)$<3L2}_yCo8RIa!d%uEa?(Nk=${g=J;;C4(t7ZX*4T2dlqyG(o=;nH$<IqwPyd{wdj9l_xrhGf!Bid+1JCQ%M2`+<f3=cIiB7#{SCCm_55`-r95r9-CqL*dnFoVSv6KpRR-Y2JOEAX^#%m^|Ku$+ecSu4X8V*%3eMyS^Z*0dIooW?5N+MxUa^6T8h;%puMWsqm+GNFHi5?CHQ2t|J23M0RGJ1zly?a$vQcR{o<gyNEJ|VJv#SkKPasZ*Qli283BL-8p`3y)r07~K$psyG&^i`jpK-6Wn0J`ygF6wy3&g4!eLge{ubovm=k01DIwd8oW`R7=(4xNbb(=XX|CJJNNWNpdj_}43s`AD3k@WsZHT5<HX!Q*Xedo`rPjuX^cn{qxt37pzjX@HViTn+%^?#s@o2jHeO)knMwXG||W9%i=?Mu<uZ6~EOmvA{#*=zGj;;|8$RztiTYoL9l?&^-u`m_fx8VT=Jsp>M@76-Kg#Jm<lK&duBbUQ&v0h-LP0c|20Hz-G6Tq-UQrucYeO`lkS88}TCN@9ACMxbQ?4RFu{gr}tho5}OEyKaao;m#uS;N6`S93Ku2z91k8D#-^k)!TsPi<TiCd>3`F7N?YPv7%W_4Npdhh+1<m(;_*91*uBh8f$JeSF$`!##SUN9x~VmFoX{DPU&=8rcV-xZg_c6+HkRBM*~6Oi_63xltaFDvq(Z%?_Q1>^Omo|UxRSUU#HQ2DmpIdqec@HzHeW#jvFaconk!Dx(r&TwIrW4C`INIBnekWkCkFAD+?p2#20~fZZ%3I1v6w!D+zi!-fG6tfzVJ{x0+%P89e&~_f_Gp*gg^&%REmA5a45@yE^%K7RPOsS|2boF$rQ9M@t(YXS>ga5;0|8j+=ifsi0dCYzj(;aARA?`hD~23F6;3r&nycE}}Do|0qs!bD^@w%?c1I_If>^1=Y4WX3l;tc_|T(srq&AdH?C0@0!dxeFDR}@<9OgpI+6<KYdnHV$LU{Gvla+m+b3+roR5Be$2!yJ~I-5Nd$2YrY`sYxvx6*0J-)u(x@yk16gP=SXbw9ez~)gq{Lhjm^TA07Ov1n>2+-JrcJPnRRrGPf}5xS^Y+xdM?}0%5t+A4+&>2J<h9yrM7SZXI%Si_XHYhHBgY+4JX`s6Xws3z(rWQorD>cnQ^AxKuq_HY-q40J?T5~iM+y2|?&KNW8xH@xBl9IpzmQkX>Tac=tXXta1L0kwQC3I$-q<}L2uMvk>J?5!(juy=(rxg4vRs9BLNz8&e6i0EJi})=NFoSZ=!tQ@>7KW~YijnSZd7j4CB(6vpyt&5()G;zzPcnB9phhC{AnvHYR-k%HzC)B12c9ml*q--TtV6FEU0)ToPsm^1O9nRXfYDVj;*&83CIg;fp?W5n-6xDvwaOVK7lTpOsZ-XRlmO^_!dG4KRpr|5ygmpwt*xyb%$|%uL9;Mn`g=lZ6(R{_+F@wR<umenZV;NsYs~^snWeYB~IBMZO;<*uTU79)Y5UvhRgqbJ^3=+^Pdz09Rt!rLIi*tbVTqE8iYnZ)_A$WRmaP85>usCgvoLq9v2GQuy31-7B;SCb~@p<PZ91QIiQr4l%8xt5eD~J>xm4m4+NtSVi7m=ZE8`qLvKRAdx6%z8?|*L<~}*^qPS=aiLTuItY+-|beF0-A1ym;NZ0;lN6^_f1|KTF!uv%me~JH-8Za(SFaGkAVw%BSo1toZm3F=|D&F56ajoUUZs6p+1n?a*z|Fa^+;gP3&kl|IS5DB917b8hc4vpsyDC@Xl+A5Qst48*=%EM>b2RF>Cw^^)#teOvoaIcH(J(fic%Ga(<t(a$>7R`=kw*?fGRb1Sm`twgKJYwlkziZ`8uP(PYG5%T%%B|}=pO8aSC@yA>eYXR`RYK4A21tG^&`=QUo&<+b&-$c)QV)A4hAOIX30w}sgkxn#UW75FDZm~?U)|BZejXAvX=e?IfC|hR6~`e`dtdsyo%z^28S$Nytf0+O!Pe1q~?A#j<qt#2IyWF20D^@2^uc=SUI2tM=|I|zC&&x^g%#nO}JLkyFIt!*77NRE^K^yUl@t}Yooa@)H(w`$1(a;H%Y9&`R9y5uL7TX*kP_Y+MI$5_@cxW{+z3;@P77t3U5b27qpSKkc$+%tgkD}n-6R)gOOVaPyYwUp?@m3&0-VzMvE3j+eh}vN}pW;G=4zhg|`YUSPO{VUAccTvV+4G_ne*Ta9$es8bxUW&_2@}fnls-Z`cub@NS&ivrORf3`F#1;@4?q5D)(#Efljk$c;CX3a_s{x$um6Q<i~$O%E7K|5q58AML*02c8#gYj&-IHVm*ZwOjDKPPn6u+_m08RV*%?HD`q`qwA+o`rFyf-!FnKGE>_C^%UM0ur7dr3q98zb;Bu&CEiwR)YBi+vVd^LJA?U^qybmSJ!|=loY(k@rS7e1A=p7uDUIoG-8cg4`T3SNCta21bh*=gBLbucGM4BDq*4&1fB1gkjD~4(7`oJYSzkK_<<zT%qpT@?1vKs8vjOX-WpFRMbPjgYxWa`tS5sRH)P-b_3cJ^Y9jBDNUS<UZe+0@yWjjf*&=64@e9C=D@+`-)9LjdjMY8AGpzFI<Yqik-tUaLB{;zR9uc37Jh|<QWIqwm`-c_uVLMwY`<o8a51aJZMLH|LY3;MGJqXU}*paUG47DZ9$LzxU^WaBmck`az(o$tcJq|l#>@F9HvCZw2XF39z`vOY<5E0M{AIdnb|sYR}4!eC>$V7V4{s^Va{GCud`?(NsB?_z@tBtz`cq_^50;U4t{jfqYaonb5#lhHIy(==(AfH6%YcY{WEFtkpGqe6a^?=tZ6ITaQYIO(9Hlc7|n_zPNsr*Tp>6qQbDq?ptnV}tzH6mbF{-*cdT00RB>1$}wFdkQG=X+^at5NSG7T1+}Gu!&UG3QOUfQ}%=a3{+rD3&0>b8|X-ZtV#?FP}y)Y6bM;Rfs4gn5VnXBNDcXteg_~S9V<29Qj!1y6$2d}+wL}=7k&Om2IOO-6#i2gLI*OqY^VY-9UwGZxIh2~dLV=<W$X(Y8M87$jSP*}0qM+2AB6S+1Ux<!dckR1V=T4C4&j3g7o^ie7cfMRQr4OP*@1_`q1Ri_z{GpnSL=fzbWao?qY_M03MLH@_@H^P8NvTZD~*?5HqxI^`d3M#tQOV@p?kE{QjhZ~y`)3x_N!lXy0rdN#{ZumE4=1QN+*>b*k%8xyS3FydBwNY;md066)A)fLi%o9{$EcaoF9LpcG60r^yt^+@TtpK-}=j^m)D-4eV0&1OXo{l=akb@DWQL`^U_9cg$s)d8FzXIdn4*pe&$1aU82oPhd-gal@?}1ArCG6`InsW>!ek_ozkVPJ>|!G)vKwsE<Iuv!dmHHZX=B``ukrpZ6Tfh*Y&hgN#6tO`jq~B>z8$VO?yS3@bdZ6`n<5}R=&@F>+-tf%Xv*0C5KvRshsnn|NE5k=><go<vykThqYeTzPojo@~d>$^w9+j3lm<(eHrj)6ruZG=WwCI<bp=~pml&*T6YrCNsYmLv<Synu>|-165haxQ2%c+V>Vs}eZ3{h8YRn;lIsHs@H2*h!bs(u*PRF$0As)Zzr`QAj3J?P>OxYz<aAlD2TjsiVmaZ%%jTnkhVK9fz(9hA3l}t8Y^X5N3_vr0H-Uz;<;$1V&omeA#1<2%mPyaDh7%|Rs}AG86X7@+K6S5bon`?TVd8r`S$AFrdyhr{P-WSz+}221A(cpE?92bXKVC%H(thiXDys+$9ki89=VeSMkiZ8Pz%Vf00z*<T=CFaH+Z3k|nhM$hWIOd|?)oqLQd%dQ6M0=uBJCqHXPU#-ocU2D<6-JfFJ(v{Y8tr^x_i&mA~LXe0wNVgs%50!E`CPp(uxvGj+MqpJ3Q?Dk+Hl-8Br)4@Gqz|mPXTPrP3bA0~tB`*@vR#)qFm9@>5t;)W#}2shG@*#)q%5#t2TPPBCkwU;FE04@aN0C*^oum;DK6n9uualOt??%ROOCJ@V$<3?)cbLYQiDPT5mBud-E8tz;+|kMe9Za7HY=yo6+~9Yf9KbHd2%7kH$g1T7Dl@t~fXsN$1&cYeWD{l~?R^^&a0vdVq_WBEt&xwuco@s_Xp&yD`M-!2kPNcGok1>K@wp{%`}KAm1KNUfw!FX>);QipO@Sfh=X?J9r%|9t3gqqn{2``2sEuX5H&uLv!San|UgDf*=G?N_g~gH9Q#!)RY#6#ATXvQm1j9wnXd;vh{X+^p3&t|CPbXGZs49zjheKY`hB9QdBuAl(WDyS-aw(%y$VV#2j^7FE%6N(;Lb(!0UoCD_aqMoLn#J&nVZ!#K;LBF}fL44cgR@WDnQA?=1p4+25zH?$cxR7~8P0h6Y6l~bZpe^n?WjV*E=2xB-cNH54mFh#el3#dEd0uerNkZHaWJu=~Bb4zb&S?Lx_t5QzF58a}gQu=b0bE%bdA{39bD9{gRl+W0lrr#o*zL8D`;)qxx9~Ou~AW)Ma&}<6gj_&{3wBLFt`5e6+$j$chf-?F34Xe9I@psW_OsD0;$kW1fC^{XjlFEy@9T2F>y_`(E7V3k=15+40DEN#fna8>(Iy%_xU>Ju9K)9aIh!oQP5%6GsKW*vsZS6{V1^())q_sKH1o^U&>xB^!F@X`WvC)%rJsiFv8F(`BV4^NCwYzzfspI0gZ&LYyp`}rjIABWn)HE+j1MnrzC6HdxB@$;S9lq&34j5i8nS4Ton$NEY$m@%lyorSgZMcn(5I4676Y7u9G#Sx&`p^WR+ND9XW@+>>rE%NC;7xIT1z+_UQv2OLnCk`QbNpv%PkjD=?C8=jmtOHR!f8@j=q194Xb}<pp_r3`Vq6pwR=~-<Z_$%Gc^pj#AB@s~X*$6)ISe2m9ynT4{W{&z2?6Qo5Mde*R6&A-Ny9^7f|v)6U}tS!%!8vYjJQ0>pxIJsR93y7r6(MZqhVtm9_6G9*t^a7Wm9&0q`?}*<;m_E%g$F>@l_g%`B#ls<8OwBit1ht2fO!a8fCpo>Bzm<xZrRPX$B1SO|IAR)pj?mA^E*np^OuvLm{5yJY*S%!{T;Zcvzy4ra_e}0$GII4T(B#1CiVb=ZoI|Pc=V&*ee%e2&sh=%E>MyQbnt(R4TM5?X6+Di=y};8i<GZ>Vj3^SyiNql~Ef=KoqU66}nWF6~a`P3Ui{0RDt^E6|Tiq>_inT{BAYJN^@g~{t)dU=naWHlpk^r#wQ_E{d0saHxvp1lJD6{N^+r^NJBG)LIGVWkcPG(VajbFp(^N-5C@_}79Fx^kj0fmp-Y4alg1E*`id%)3H#Z^_syS<pb-)q5a?17gVx39WN)_ZDz+RZeQNx~NGI0V`?QgKQ%^mL*W)&*JfaH{Nz9dCFf5q;$&7_TAP|G#B}tb(K)iF5yU%j#ieUFWXB*GP<7u4io2iYI(Rf8JY>5Ews3~_tv2ViTp(G|Dmc6X1xIAT+HQv0xrWtdXhD9MNv$FYBMp=$KAR2Vt3_Ebf=aFc*PJ<SrvS7gqv0%XxHMc==a2DQW{3kIZ#$8Qw-MN4Prjk%o#BJC0ut##ePjqJWeLO*pXd+RE>kd(erd2A8vBq3uA+BQ9K!a<EsA$k!#gr9dg-|SdJ9<Ovz?d;?0I4br3HgXvB3#H_T3Vc!v8Y3bjSZ^ea6g|9SJ#O+mRO?Dqe#5N<xsWNI3XR6Qsouxlz!PcVeLS69iC9yDuWlqqV8~&NQ*)(qS|y=Ox<cTf-`oYa77ywDh?FjV~b;HZ79d~dbC3MH~iayLT^xL4iwtkO+{&@D5mmes=C1WR%32AygZ!0SsVJ>TrQmf2jyb_=Ii;jwxms7biRKu%N-%PqF692Z&8Y7KF!4Yc+b<4Ce+`W`PeJ45>lx&hZPUgP5CrlO~|ze9C?hyp6;DxT#;ahY3`$$C9Yk|d$%$A<H%d`P%jSYQU%LCPbZXbse8}9V9R*lcbwkk%S*~>CxjQ18zqiWzUA_gZaJ;0x6hIic7JZI4-g<KZi}U&qQuD^x;aSKau7aByPo9ZMwgWR9#5TApHzO94iNGw$))Z2-qMy86fVEM`H)uEz`jSPa}|8~)~Bz;n454$oc~}FMro()pObkp;YItW<z#ezzmHJ1&HsxUQJ#y%ida!EPfz#Rkt^K7Eqrxk3x_L|{B9rB4dc59j==HQqq7BLbVy%()%`{KB#c)5t7Wtk&W{$xmrX12zxU^{mK}biDi8EQrg%fWMMxiI-M;Mu24KnuT;UE&m*A%qCyJ&PzN4xdtpudqmuqo!EZI>!>VJPnyo%JAqa{QC^0ZpZ*ladTQCC8Gl7kbiL90Rc;7T<n<VxKc?SUKn2x$_hg9%Ys2S#P|=w8&V^<9H2(*|jl^e?bbPSOiTHl4fS&1S^1N8Aebxi6V;o!gX*hgCFB5YDvOw2{r20Ky>mZ8#XDM%OmeB(;T(O3SkBb|u4}4idMrmt`4cHD}(V=5a?PN#hd%;fS&-4^m5W@SQuFa40Jv-5D9phc{U0miR*_Ymr(fC=6+(y$%JULYeci#_0^hK)~rN<A8Bugh$4KP1!UPnY$TlKst2T*l72Ppf<n=c`_<{SC7Ep<T7hAolP)DCO>-_SEM7$vMd{Auv&!InrNHrHjb%Edx^%B#h;4gel$+eczCCytAV<jY5~K93L6?QWL#)$&>ALIbV*ohmd~=8uldj1SQMJgFkYrm&lE`ph1xsVjjJd1Ov{+{yVaX^W7}uZ6`IVTPRF<YF-mG_r!J~Amedv$7ZN78_VB1At&&`EPI{?NXzClFHK8~EH>)SM);=8}t+iPxRDx)&U09$GW8ARl_uE0j>!2<rA<1ukZ-y&JqQR?zlohRi)xr4|zDs>-9!Rh4>`j5GN4(|wT;$-Lo7-8CvM4C&!qg`KlZ$poXk4)8!WQO`yP=Ab2vwnt4Stcw>Sxg?-U?dqffj%O!Zjs@vA$pPsiZ8H9^bLY&**YWw9@%5murB^{^%chU#oDeTur0D42MN!MZHJ)n|Gm|e?5T}@H;M@dWB^BA1R`xm8GqheTx6Da9bf1dFs|fo?NR-dC{kk7W1-`emb$W#=acJiwJ4U__RV;A<t>;q+V3$9}zej$c4o_hSVt)GaV0<)jd|lON<$>t7WCv*V*qDkOE#kW5q>N`GG~3DsQvdyvw`XOJ{hLi~!mx377<tXo?(=*Ahp`b74x>yz>$i+O$6<7}9r>^T0b{?}XziC9IYzhPJ}XB<$ERtN<gO^>P<$P^3K`I6eR){HJj~`rNNa$_yhHb2}K!-CT~;m^C35d*GnxjNc*C(700*z105lobVuW9?6k-Cq@%6n(u_h==&i(b&g7BK!KIVwZ~nym@SbEU5tgBlYwNPJKC^Bu~Z}4LrW8~LyPpM`QB{AnR=SAByOia-UbH-(b?#2GLB5-VuOVVBX`u%!TccyHFFG!C`Kg8I3A(0VyGmT$tfBE008;`!$1HW91+L_@^CmBOQIyv^gVQfNt4PCMbtnc5T$?!A{mPyqzD29U|;|P2?78JxK2q>UPgwuUpGH^)i#WTrA|vpkyLc2lhOJzyKwY#(b#-$mhD|;Kkc(lpCo=<Pw#y4FonS~Nh;stA=`=^z{A^Xii%#B`k-R7wZp|Gb+1t?4_5vm6BF*Mahcd!J3<Fg?!A&G`jcJQ1G01u_Y^>bmAOWP{4RmWkzl@j@$v;E6SV7qnrJkh|LqJ9w+WhgRixyMtT$*_v2>aKYxXsh)^owzv@2esA)e8BeG#}it`&!vga;$CD!I%xMp-+WSaX@*^tJiwgK_yN1GF8Q*i{b$KwY;j$ar(`<#B4<LyGAln!w(o31hNF#~mV6Uvbk04FK-E3H9mHMZijhR%>`{A&&xcx3p4lfD*kBFd^K`l|DypBGR3!h$5QLug%z0l-9ZGwAu}XA)3V!2L1S+tHn{SnE<bCu8*M{UP_)%AtzC|0-d^n($F2+B`}agCyIx^mx+grXd@*5hfkkBRtIJ;cquq9S<>f&Uz2VlP}Bp>-7WZJv{&lQ^H0Kg<YTC`%?QYv<GVdGgwU^y4ewJ*zzIhIP_#%NdY9GE;SPTT{49jSoO<vJ8iOXbDjCDhpFx9b2jMXv2&)#BP!0wsjv2hbq0<rBzY|~kPXQ8d%n{l(bJmeCRYv9>r9C&;@mJl=2KF1ML!RdRsaT!DLCm{)>$=RdR!)dMzumnRCDs8puz3p;5<mZVG9Rqrt0*c5sk79aPls(kA)Ks*6wP1Kp1b}K?y2!$MIbT%;t>rA2c*}ekc=aLJ6uz+^&!#Wg5ZQlL)h=F60OM-tCb?JhREA`aUUTqlvCOmmhX)S!YFaW=85Azge0qj*!er%TLdtH@~1*mJcZtG4z2os^59BmQqWNP*3cIHp%AHDp_aRTgW}gYib%M5vf>N#67Qo7ky*>q9G_-_?a1{aOfnRwX{cFYn}cvNoNlMz4{-0|ghsyA7p3pEk<)vWziok{Zose7i?0(oI~~4a8pPI}rAAw1lJ2Ns$EYpxL7Vy(Zt~QKUT*NN*(=PYvQu0N{jzvH*;xy`f$)poNgj4^SssElXjXY!z?o@?ye(>+(bB)-a&DHO6KnZ|bZBmdbXaNM!R<nFcRbBSNgzU2%E(cp*~VVv-lpjy`K0Bzec7Kkzlj*4MTYM{cAJdKd2tH5dUwWqo&F3n5njSVSdPX022M57B{<ck$^?`9&=!}g_qS)1htJYnoN!>L@=?4f$73@pYlg(4aO|f`!7okb5;x&u??WHRP-CS+50Kw}T+gO6>pBAM`cQWt*8j1*H4z-3H0I6^j?k>$rLMEF5WgkWQ{+N$KaI6!*253LSzt+C3&al6sV>nDqU%tZg`0E6ufQ0yk5qUO$-1_w6$|K4*%l$jC5msaDJpFzfLaz=JfjRpFl>S|KfFM21SmyM@&l$1+_T@cZMwsndIqD^;nGXooPc{B`?ZV4GE_XEMp2qG>@krwlZwCzC(-E9QpJSF36_g(*5gjBJLnagACH<bx=uwD55~F9f?C&4O+KC>Vq!e0rSo;qyi2+iH>hhv$^8VvosLbP`R4ab1{^ytNLXY3Wv;^L!d(F3ml;p%<sXUeo@+CSz=y2_R_BNUw%9KO_Wuh|e~q8Ei7@^Af5U;;q4o0TwaHao`EYGxDmgpi!dISj9BwQn3Qtu*R=B(WoUN)JvuSU?aUQI$N@ybM1a!MQXuArvcJGa5d1<6XI&AToS3>uJz5Sjg5t7aE7LN@LHUy|5OAsK!NQUtXKD&l@i{v2ci(Lxe=#P52=jt!)z|@lpa~p@qevrnIQwn^4c^2w9YKP3q8IKZ`Db#iQ*6J|QeR~e_x6*Cy6FbG^ZEDYPhARVI)gGWUYBxm+5a5l3Gkv_Bd#W0=$l-4rg{}!}2;(;}W*}80<PIc9d0fKWS{jF*Uwuz7$vUOaZRwlz-*b?VV}v#T*A$Mr>Ih+)6^u{#;vbRYQlL^FIYN;83IWd>83;)Ui{?}BF&@zUCYl|+4I{~l7$r$d#R?m(1a2=y$0M8)%e}v2SKZEw3$@s!svii<T%AbqC?2inC31uDOy6TEzl&aSsJjSiP!=y+9h`asy{Tw|h60t%axi7vW*=bqkosH_u95){ON-WS0U&J}vDo6d<F2{TC7lv{BapW(#QbjxLk5>zEM&o_zz9_J6|sGg^XJ<Yna)ZGFCq+DASTmJGOZ0Xf<BNl&9yksX+Kx=Hk2;vQ5{`uiL)-CSP6!LJZWq@Cu#Dt=BRSihP?Xb?kXl4j?0l%%x$t1<Bc35D|j{eUSwO6hcA)0e=@NEqpZ=c>?r!AGf(PpQT8zQZoz-^69-@ld4;?Md8k^m)k*!MdXlpIcnkfV>T2UILgbBs(amVh;wxC>8&?K;KZpbK@u$V|y4+qpu2jxBy)BG>Uq^Bs66FiDX#WwbV9g{ZXHm#TtE`!q@{Ja^D?keQP`I*1OjhF<C+><SwQj;bO_K+;CQk5C^={gw`Z`1rJHE*G2H`8+z%dBAbtpuZQzTiaw)%mC2GmZ#a=vgl*A7V2+_(;C0WhZpoCa7qwBq<Jbs!aVkFx4*98ybN8a%4nL)Panj{Kouay8nE+~^onsC5OU<q4mxUjYG<G_khJxsTZ9SlFHb#Tj!z=D;xkp$aUSKv0C)2l_!}klVi%ap4+a=6nApbcX9?!CO)`3-vM>TL4~nB@&00r(BmYddZuM1wc6j2<ZJL3mpea^TJ5(FiU7rH8=?eW9#R3T1&`{eok>rIl0-bY)-lv-769%-=Z5~3U?uHc4~Xr#lW35BS=8pF!QuT{kBfrTZmyv5Y&wG6XK*G^>y%q5`y}B46J-+kWdV;toYiB-@Svc9e<D~1d<;nSt_VbP&_11^&avE&0c>#@Fnd!9)eJKUhGBoIv7JgXa^3;!cw)g-o%H@4I1s==b&|uF)K#e4!Z<4U3#YQmcG*)$A4USdW-zu4Q~5ckYD;W10cIp={D-C#qn_Frp+`{qW7S8u<YuLj9n=YsYKDK;tn2CEj^9G8V`13Srmb)TA4QCaFPv)ffnNm9eP^C2yl-x_<FMF=sPd36jnHd8wA;YS?YKU{BP=XQbsPABi?|*+?KyxnKtbDLBlB4>4whE(oYKTI8g2ZMz!U<_-u}2=Lc1>#vJb;Pp%4#E9Kn>_j9QpJNn{-R9-w>;%hi_;H}coC1yw#<T_soDsZucKJ!a7tBVU=mPm>QB57JTjGp3h<dv3VQvv0EsSGjt!ePS&RxiV?ZIUm^#c^#{dCEiPS+Na-?CKuD4uxouhUO1K^*%`pP!NX})){%-*Mj0-LiO0u|Ixln2@q1{U#U&wlkodc_qS`Qg3x(I0Q!yvs$=ZvC|#+(HW*K@79UTz!|Rq!-mhuI;@V(BSzj(Sp}*Cyr?)KXn^r<#i<~T4oj=H8<S+}7Q(a1Wn=g=ItFsw;2)$b}_Pu5g>ugxeUBFzFc*}ktw<V}y#t@?QyH31n#;dIpxe3oz;5tJnGv&f|R1(=f3>KZ;dg1SyB#k4jW9%TpFtNe-C0zhR3rP*NpFk%}zMgl!7Hou;9iU2dlXv8`qF$MA%!zSRy~HFBj!3mPm_LJo=t;-wlsonR1J7j0AFbZX3Xt4~Jw@%_$bEf=CI)s}GkP}m+-@1X0t~<lkiJCfSROwHPAE|B{)iGPT?Rg;f&QUd{iKLx$X`k~wuF^R2hTvD6O)10;&0SaA(SZJGOQpD=H9EuvJ?b=Q1qO*HUE4|jd{$hruWgh@q(RMHus`#^rEM^(Gztr6`(^xPjB|j)4A8~g@RJZvVwgDq943|wvg7g>K!32y_2g%18I3xT(X#FJD$F{G8~bPW@-(B5f6~5HAYQD{?g`Y#$U8T6A`*qk1uiGf^eFZ;oOBQHu?~XSNph}^EYbiUTU{bChnUA@qy~tWticW5;)nTX>Z!j?^q1sJcSF*az7T;xmIddwv8AQ2dMbslkw7mQ5Z@tODkOe&ZB&Jw;>t#TeN1SF^HYPm{q7|s|fd=Gwg|Cn6ywYrIzRAa@s4L{N??N$--01FFiW9Ofc5<+5P(A0i}Qnx*3ol%mPPFezn-AX)&N3bM{<&Mhc1G#za#(m1F_6zEr7E(jJs7aQtMz7q67p^vPldQWxjB%{co>x7bQeHKIuO1q-ZIv->Ieo(CK_5Sd!aq56zEBM6Kk%@&2q{igscSonNvQdpzzCEU+C5rp*vdyix;2hiXMvqjCGslgKoHf)z2;V&LLm_HUs`H@aF9ur)5g4nRm+nk&~_cSPbrGWfOv~+69{!FAfbAJSvDIf#7NO09)U4)+3j?{${6bh=T7$nql->0ZDanpC83}OVMQsy#yopQ@7OV>Ic>gMMG0-YQ+G6c|UI;eGl2`iNkeeb7h2BB&a1S3Pk+d|%yRU-w@o}SO-rldzo4zI)-jd+xZsx`+cRSeErD7umOmXY#Xgl%QWGa1sVk|?_bGB7_3n|S%jM2SK+QS6bOA7lE%edw)b7E7S#ODq_|Vcd)J1nA+=5>iZ#9xt;_nD4J7)fyrqMJ($gMu*xxS(V-I0>Pm{))##NUC3NKrrk^-&=!*<ogW&I-R4%KGO%8(=o}6xUfaeq-#dkDGQ=w<14FbEq%%II11YbDR+trXpFC{Jdlz~y=(rAf(&1kdTW_K=$pPwHbT$VBmnYYRp4w%nIPVEmod3W<%QDl>LET(9gGMzW9M1A0R=f!4i-~Q`lWJDCLkxy~on9@;g4)g|yQnabBOR072Z6870tp{0z7w%IplVsxKIr#UokQz8q+1D##U%DLC-L9vAA!q;*mvy1jP=n5-j5_S>aBB)Tf~qRqqvPWmP~qjAe(hZpMo|7micV8M+Wyi*dX3up(<0FN!p4EmtBZb-8_^=8v>!yeo~EIi|FV?$V~N>kh^(zcHCg*@!$#@pE3&hG;li#0`6<uLrA3g@o`3mdms&t*3S}Z{!EC$9*Lcqt{X8V=Ztdi;7MrO5C}vy3vnBq_5*m^N{%vdx_Ev*;{F7czbp|jZ}Iy`VB=ouFj%`yq|bK=LyI_@5gapdC`ulaB$u28_e17+K#5){r98R5PY8)x^X)L+3nREYFh>WH=ij|cN#3mRH%4|mgo**#Ks2R(Rb@nPL%-unOux{H1ar7Fwiw5y=}U(*$OG-&ot6WsGrAc;Cn`$S!VI1iBFuK(@T$&_x8fxv-2(&UR}Y8IC5q<6vbUDrk=UHU5iyOp9O@@_42(p8!|;p@3Jt3QQcO+@ss09#6dVzbHpJ-V6yfGe*sr>SdDs`^V1J-U8muz04#thiqvwsWcNvcBBOGygR5vJVuz@rDV|${;ZlndXfyGwepzhyz_NYVmX%g!|VtMPQCUE8=tK7De(u6k*RQwv**v0J!x$hv>DBM0xq%p1sV6PTk8`*GF33J(tu9c%8rX`k*CaNR|Uc1yBP_f_<k^V~R?(_&vD>oQT!^=G)41B1=2|6GL(L8T;b#=@@#WPi)PH0e+9;*g#{5bizjV}9etj9sTerBu*lYQu2Wgjt-`qKSKph>yLdX$giBz_IIh{zns<&RZFSsn4qNyD0VkO=&~;om#Na?jL_6;BUFpa|-UTB%~F(P?xes~Z`)y?x;pIYqa)dm)G)NHBq6jQ<CWh&;}oYrs`t+QE(I<LS@v+8WV?V7}|}n<m8z@jxm{e*QoQqg2h28~3eiLg)u~Dd=bEK%y-HJoY4+axE^cjHum`t<M;ME{A1_RD+R8byJJ*#A*xRlPQT^1&9fQ^~3+s2-4=%(R*xq2`Dj2&slo8F%#u@A+BcVP72s)NYqMtdJ<kM-<~2*lbsbp&wEFabXdxoT2j~l^>Cz-QOI((U~3fy;CWVNKzzpq5lxLbDP3RJfC*n!`ug)7%QlwU<ZsZq8NNFH##&zTKNTh7%wdIlX7Dvm&i2RaNzyGh_0nkj5_U$~<%*ZW%#tq@XI!I`GP^^IKL+b`43T|}O=L5HXJx_>c6j(R%-{F$#qm+r>-o5(h$v$Op$*_aD(b5w1R3;a-!j4KiXeoKtzbw5SXu`0f8#E~x9S9rBUDmfpdb~2kLj<3iE@bKu&P3JP<^kCRwc?{Ws~G1HxOT>rYE%3@oHt-ZDr8cvX0iJLUv#$;9@K7n$JA!HUOT*fP=Hb&HgadFFYRLILJ;jq63PdGJI|clOx~>2Eqk%V4Y<`u=`ct`4`jPlDia2#9;0KE6R#LE&5(|6Gn|fd-Y!`!nwgU`B5RDabVa{277_Dt4vLnH%*{|3svdFCk%1V%4g3*%9tf?OUy&=Mft_*w4tU8WzLU>fbt#wLB&w!+l%KX=ZD{D!h5a3jUiRdZJy8Rta8BENAZV)sHj#dk`93c+mo0GlbRC*rS>40{C^@mD8<NEZ36#Uf|Lni9;$G$P>%bZfy1WlKlX#IFKW#$=M_4fEO0u;W+7Pe5Nk_tZ7Uz$c6|Kk%nh$ja};T3j**F_HcbFxj&Zs8Z&1!1!EEBa1_zMC`<a7Wm<uzGprpwkK)`X3TxHDlMEB)bAr2b`<y1HFSU^W=4RQAqJ?SXq+89>C*}+E#Z>YRh1lD&?U9NU$+a{|h>L0&C>A{zUq_eO7x*$BUuM-0~JK@TBedj}AFg*@Noya$<8iap?C6~-{Qg`;CovA_%je)>Ru;RQut&K91s)|6|QO`$M|ByGpXROTy$GhorsGz+2PYw6Z#_wZUP<Ws9Obe<X(vF}m2fMGcBut>=^$nSUY(}836pOJ<(1u<xndX&>y6}>TiPafPuXMP|YE@rk>q|uf$9_wxRt=V(#TNl3^1JOg=cX`XlE;@@&?Xy?&I27D{BH9&%M84ZU#4hSxe;X2(03w8twQ$LT|%*<{8#2+tqE4DddU<@<Mj%uCqp79g`?fFimuQHcIMaD-sN;V<$OuD=WoObhh47l#?)=W$w!egR{F5v5EL6oK`{2YuA#6|UPIT$e+@{Y3(GY;1UuSwZOfg$+n>2=KeHIMn=+TxEgRuGNCu5*340&#pr0gE(AD-Z6%BO7l>7Y!#UPT(Y3yFATQxO#bvOrA{HR?b(3G-zh#t<kSHXD_R}YRHAO9=mcw_h1gd)UqKYK})6*6IXd{lzpg#+<A{7gi_^nPcV)r)qt1Le@jzPb-y1~Sc|iKc*n=|-nR^R-ocPISUESGG7wTf{;;K~AI*47S7YQ~QDLn8v0=Nq$a4dpkV`(Q=HRNLhE|g?KP7&)-vDILNc7--*2=*zwu3@G!!-vA?E*`TAo)=iHH*lc4yzrL)OeqP6Wb_zFCph==?RM$KYH_354zlN8c-c9{l{;ZuXBK#VI-3&KzX!n7f8t~sOJNuk)lmHg>pr+&4OVw@J}nlcq1au^YTl8adJHv{w=iaY0k_>{qLtbj*=Xa`{)S!G$>T=7kz1hd>Wy3Gztt_46ohF^+}%2YQvMnJQxm85%6<)2%N2KD6M7EoBw6>n^mXwne_Lr;*T5^~1?M%GgmlOun_IwNSgXJtJX<&d^QLmL%)eso#SA1mPe$yLQ<Zm*jy4z9=bR3o{0Ux<XPyK_=BC65tUiWM3stSWT@XUB>SXN|o&CJW}aLR5+#@lSt<ruRLacMFQx3n)w3QJ%=APGS7)oUO?UIH5w|gSXP=)*f^&08F8F8Lh^i6A+KKvX;4Z?DamLVJ?$<^3gFclxqqnBiY9U^S~wbL{B=3`boquQwSGTAEJgCXj}Xfaqf6Z9}kdC=?=u(JR(3NM4QD8I%8Vw|An-cWwV27E%p;^fC)gOER<eyV0cRR9ZjMgiJcOJ#`wkSpiGC(pB>+0#WRN=m~Lp0OFPn@aASryQ1Pkd)a7>(HE(Ls9g9R$iz8vSe6ZT^)G2>Y{Y)__;9n_%2=o{hUKG#}CM*cDoSb39Kw)$$u%A#7;&U8`{{Sqh;~vF3vGSE%yiaM^KCx}((Gy%PNQ+*a`^Sv^w1Ida_ONBdQB_qHM8|fU{JmRJlEhGa(zY17Kkbn#;5ioL4x<bPWNk9g#iHGBetR1g?pOfbAAtq_u#RbQM>m^QO-e1MrRk$Uhe@w}nz`y#>SvOg^T>LEc|EKZOa;)erT4X?0giw~Up(y%-9{8E$_fxV49aAhr>h5-drQZ3!pivailu)+UZH!Gq$S$G_90o$(5u2iSaH5kj3v#P*=GJsrPodm+xkZuw3<&zpoY<w)}5*zrj3rHI;N14?l)~#u8{Icy+Zpak*Hpwznl>;{jW9_INzT!f50gSHB{nV#oTKMJr==z{{g3z^(@HX;ZFm121s;!EV^o=SzbX(uf3}@Er;woehHS(#Gwjrp*o_dmZD<HhdYf~nDTMVsNiEs9wb^zOr1Q8b4+O$Y648hx@P?^+pw6VL;zEsk5Aa5?4+t+h3a5$Ki{F!!7!}R@W_ph2Q)DzCy+pH$p({`(k;M>jv049cIEqb)--m|PB#y<t8e*g`i~<O%}v?~EtY%w*k|gKdc(7hDu3|38!VCYT;swq4_rZA$ivdHyF~N3k6j2tnCn1e@}X-K&nL`l*m%;+#{DNg=wL3F4HPmXNG=Ff>#}WK5H}E+nJ~)R4X+|t$cOU10^KS>o4i$P?EJ?eA(9jn9S3BK|3D<g431Kw8k2MMWXtjNKAf~KOkMXr{O2xe0*m*dtMNWiM51DB`V}@rdLI;+lnD~wJ>SWv0~-RzX4QT8s9)3pB?LfPhdvVffm~#oBXuL4H3Bp8>d^!aaMV)YWdaR*N4>0yi>TJaVI4%$Kj-k~RVV(xIpA6J(Ey>T!VaLr^;;nL?AulxuTkVinN}4b;=LP!D3vI~X_Z$<O})(A;lhJKk7R{6flEynr>ro22!xs_c(b)Oe+f7LRa4*=1uJ`rn^fMwe-sI37(}lJ@F(N@IVz)Tq|NLW9+HEwSUC*bn^xp7N9;(cu(63}ek=iR6JZtG1n*COxi1qvTh|P^B03>fWC<AC#lmVdaVYW-ycdOwmbo8mOs3gm$2jrwQDkD&fX4CswBK>yw=RxmdCP~p7e)q#NYMb}X-r>MCm{1>u00H^+2PY1<bI`$O`gD=Hq*IsUvWGKVJF}(wCTUwu&&{`w`jT3#I^x+>DK3w#f4fquvq*U3V8CH{#<ejX9O6%sbTm^WcV<N<CkZA=Tg_LWEJ!&m0jljzAPA_6}t=W4nvUiE=x)<Af$FghIk#Ph~K<CtsjZZ>fU+TMtmH!PXG|dAuqAI#wis31aNDdW|2~gCiWM8X9D&)Zvg;8x2ldpAG=lun%XH2?}Ky&mLTqOaCy}B?=b-p&{>z{hzfOdfKp%60n+|r#>LcBg>alhn<((MBRvM{S)gMmQ_jjX!o%u(z&l66K6M$UfgIkCU>n{xu}ssAMkW$Xiq?+}0D_x`xZMU&OX%MBdj!0+;#pMx)yH%0A|rzueLCd(<xX9e$Ti;i`81-g@=<8cw&Z#!0kcc*Bs&Jqd%ojE^XkciyIo#$)n)vbmy$=bM0jl^6gGJHp7L&-x#lcgYW{>mov3oCIeaKKa<258KCax}hlN`*rAj?lRxv*tfl)Npe^eBpcofz$hL672&L{_|l>DB>(aOI;_4N#!RiD_}MgQOgNE$?l#rpVM36$mO+e6MS3IhLu+6U1R$W?vOaD;|z1Io~JMKsdTw3YVpPXltG7m;3IhLLq3<NUMF5UICGLjQasU4{cQVi!UmXMQd@^l4rms%_}?olSk#8d^Ct<Pk;6c8zMQ2n~z_>%6}@L-Ha=@|2wf16@w%2ms9yP~IGY<h+4od4d;P!QuhI{grEY4f+bVrhG&X`41nLLVaE75?gFcgN(hCe<*-~KbplZy6e~BERAlR`XI<-Cn{2NJt<2Pgru2e0*Qv`=>Bh*^y3Gy6MXz13cbZeF;7u^2KQ37v~~$nU`W@F&uJqIZijsnnpNg&XNlcBXL5^92}c2_|A}wy=OMnEh^bL*ob21;V*TrBEccQ`q39X=mxXvOtoA`H9_XA6>fY>DFId`w>X|RB`&6eO@3g?9vBk)%Q7lnO7{dqeGz2lLW0g2U$>-h)R*~7;9I#A`Nu6S?l2|CC`YI=tqUOG|5lteS5>%nYe`!&hgx)%yAdBSC4T|K5AC<l24qWQjMp!?{UqTGlK-d2aOC_GB&bf>cC7Ib$F6TglbrD4~t-T#_>d&omgbQ+Zz9*Vr96!!F7}>47O73U>d?<!XXD!9S{Qpv~^>h$b4YMD6eVW9@UskN!6dV#49dQH_7qq@eq=D7@EH1SB%PUoXLpm&q`3SGWe8&C=!(n_Ct0%nIQ;9#Bi9htZUbP3A^_3O}=;k`r=9K=X)j>Kn5QWz?br4z!B8-9xgR-+ZRslon*oV6%#<1S>{|ZhGP#0PP4G6T_pM6u?yyhID-q#(LEBK9Iap+Q_)WSLR`ADq`+N*3`EYkJ%N2e=<vmd4((r?I#g_Io`Czg0WXF9j7mHI)~JIFG05{_dXmhe8h-21@IhPE4%5Y;efF0g0BU;DZhCgk)1Hlg6${L(P`LjEsOK+fZ&b8pgO{KC-G2^^qB2-kBYQ{cV|$vn!U*I`^kPtN>BX}+5v97XTuV(A`-R3i~|0JHw%d0bFJ5+MrY6ZodKG(eyM`bLRd&tSWmrN9;pTC%8S1Az5aNAW0zO~KgJuByCc2t{~iaS<l9alh3cGYoUa5{_L4t%3e2igrBTil6x?<-0=B#4P-z$Qpmh9x=npy1T|tWQV0~ionPmkC5SN+wLA7yivtPL(SV0p#sSzE4_N*hX2ei%S93AbmE38&)LI52({Z7E-0d)2Cdj!KDDLRAHuNYHsYDfmFUXmEn!K#F?Cd>w@U>P85qh(-jV)6+JG2LEChB(qYA|}CO!H$24;z&?G7~CZQ+Yz5K#6>b!gn7{5m>8ls<9<MZdj!ic$Bkltl{#sOk1fY}J6ivGE=gR+Ulz&%A?pGP(;>fy|^aY_;C({9Z1G@o~=T$@}9!ZT{?74;%K&$BK_1Hub%tNf{I|*vy2wGMgiWXj`v<X+qa1nLMf3*xwC};OY)KTN+Us&Z@hNZik+MZmf7uqC%Q}1GODa42w)I5s&&CXyUSKR;+$^;+_(n#RE5|5NsX0j|6LKd?ai|mpFbciwxtpf@Z?Uh^E2+I}~*jv<6&qu)B|%yv0E!{_u!%4+->=gqDC15laW#AsT&EZXh@$Y$QJYHu9k_vRyWGKZPQ^`RS;TYtD0ZPy%(|DFTtd<u}xgA$}Q;n*$U;yOFP~f6}|Ek`9*@p3;Z))qbhi#QG2U-%x`WRMFjmp!f}^dVY>HUu71kJFumEtH$yY&@4aO*ybuc|JY7X%JTl3UTbTNpB7>@6&gY;0Vc@ZQFFq0wK@Hgr-0Q)O1-449qi_PDr`PU_FVx1Yi-M5lw4?!$VGCr8^q{NmcPz`8{g@Q3)Ho*2#|>AOLDSE>^ByJtQt`@&pP0lUt?7k8NK9w;0ui&A89ICCxd)3tw@Mf-Ma(>w%X8CP9o9Id^L#eG0X+fc`_r$d_w0d(x0PdW8Eau8^l4GRU_S$>+PET`0!I#MvS=Orjb)Rw~)!#)z81FRr}3XQv>=6{LY%@3q{k=mB!e+4ks2E-{y<G{~R;sBOdqwF97g^%5NzILjV1BkKKI=3J!X4NH`zx>yF6Z4w&#ceJ50Vt~<BN`W?r!;6PP~%E8HVH$zgpQF<1HBH~)yD;Qs8b$euzhh3@ovaST(+c-o&t`NrO`|bp=5|CbO7aAnK$;-|-;DW5cZmWm5l<M~?7>=NcMCTx!@avmA@Y+@gzM_zGokjho@mxC`Oi)jijowo&-Z0)b)mfR+Fz++5@u|j*?NhyeKUJt<YH#{ez2?%^=<vtX&3{Gx-&L!20S}p|7&7O8Cn%%4#C95yxy#YM5T(JDzQ?x&Qqqh4T|;4ZIqEv`Y{@FN`5*$kY?@^`6<spLHK8+`O;|~0V3F=)6BdjD+yXi6D#6($D43e9coB<sNI%wU^&&gX`~muh#v95Hp0x0BbCKkVU?4)CM<l<)T7}fgJ$|TA>!GfjXGsKi%QuEpH&GS-C_tar6w;-50@u!Cp;9I^Qx=T4RKVU<xkH1$0y$1JXIr~U2NiwT^HkN$Rm6p=Dl@zm04!R~X+?|qe?M*LoeqU2h?572PquGIFpEw^z9}Kg-|9PYUkUl@yfXIqpE|^9c{e^^0TF>0#VGoKhr_;!16N@^u@iQe@oK7S2!aPo7B5ZkMlYLILvrEgEW*&n2|Z-BK{alaTCD9w@q0r{={WWl-{<8T2R!JsoEnTTTBsxh%c<$a&)HWPUJW&2g`M4WK%@gt0T%vnN&NZ-KAwin2Ayf2bD@Nh7Ry;xyc2&v7Z5n#M|fgB&1f!`GY5M9ziRqMaTGd#Duxd!>mmNjo(ac)Crs1Q+MmC6)Lh%&=)XTK@Xm@QQiRebe3<5kgpSSOm-BH097J^!uRx-W>XFH3__)*sf_&Y#vK&Pg<OY*~QIIljwF^NJG0E98We0;-(wWfEvSOU2AYlbyB^)vU#+8V}1+(m#az?g;h@s*egLjpD*hEoFBoRVZ&xVuQRoY5n|J*!33I3M=hwq95F<-%t*lmXzVGn6WBN74{#v0C$PeC2g?BT<5^HHwhHQ9))+2D`U?0?jV=SKUX=RKRHB<-NnqC+zr-4Wu%O<O&>72utD9=0A0ktlB0e<Yv|UZ~A6{3GF(JKEk>0-GQr5R6giS-xo0@ybii@|7g#LrnyDf)#dUG&W|_$kdiUUw<vEj<Rs`%cLwu99q{YJLzE=+}kjgvC;XHnbnMa$Ya2meiylY>jAonM^O8b5q*=-Gu}^xw0<k4kj^0;G}<6zhZEl*j;>r~TAx1|%qR#`biWX#$V8NO1g>*!?kJy9QXCJ9`#8eL2s5m;B{pTXAuqFFpRYDZQ7gM)-P%yZvhi&GbsmpKNIzrN1e-#{2NiIH?gmeft*~Y{PtSA9S$JG&C6{_KHW!Rd&p?@Mu;trg0}+@<7Xk4OM>tbXF{bNS>~}L5C9hrfR5EzB9JxPp`L+~WO0GDCs9hWNCABfm#%u-8R=F}l%F0#1ppq5Y7};Q)c|W7ax&nQ|(Wq+sY+^9<OJ{||meRUSz3C3I;^m~i+JW45j_7Pxq-@?(D^<=%_DZnQl?xc4*a<5JQ;KWE?gYlCU;C#>HKgD!ePrLbe47s1?H2JR+g@b0%M)b>P7~2qI{X7UC5!_ySi%jU?5}tK7jV=t(O;0ai8f(_fZe?g_6PJxS5G$9{!Ns3v+({CqPUD094<TVoQ2MwDE)%*g<lUinlrkK_~JSAI9)Vv&{^{%>MoHp4L1%gz<$wzCF8j}spavNz*^~{^+%F*BPP)JBw6`7JH0;3zqaL4skbw3v=h%y45SVYI4M+neS+VfJma_08)5z`$M{u=Opc+3IFb871(#<Hiqs_wKO<EkT@@r=IkiGhzy;ZpGw&8tAX_KXg{mTgc4mSg?74=JaM+7^%eNEENh|+Ss&lVGp!pCWmN_3PkqddOgEWD^hVPd2A(-jnGp$~aFhUTpl;9(j;2}}go~F}&e4h74*E8Fq^`^s;iYy!sNUI&|P1>Hm?eyy{ur`u_Mf>SuYn#T7_$+8?`J@(`*2nIB^Gs=&H>xp93iH<-bDRs$ytdI~FzOokPVD>?YgGpmRddU(-O3|cPP}<oBR4+mSG+yk15m-;-zs%OF)i&4LQOytLhsz}v9KH>7;_m;_tsFwsOg{AT_`9+vz8QBrsR<g%uKqQo>iSc<RiP9S1s|nNmRlXW407!=s+)|j)fS#gF5W3JEuy;gMgfKYSutkSllCqL`NrECldIu)kL-@gz7yA5jwdaAiVf%O5S9iuw)<txHd!De$Q^MT(0d`PKH9`m^pbTSw^RH@rbq8;cKa#o(=8nI_vaDX%6xfZZT-u)CI&4PtA33=2`$>rf8rQdH{?2?R|=v)pTFCkdTKVEeuIzC9s_N4G3ilpDx5#RZ-tIw)ev%tDE*G-+!|GnDNxG9C72`VxFmIx?7B*B%AIGIhf?^p=qg@^A`x8CDdt*Y}~0EO59|H3$Fx}lGaQP1iX!VcP$6d9J|%{Fa@TEKUP2{D70d!=0R)W7;#<7PYh7dy9f==f!%?)HCuNr4(*VoZ`u!1p;sFzWW|glzAt!};Tgk&ECDd2qsN7tS!sct(&eE%&g*!f<YirU|CrcdY*`_7XfGk}8FCfpeX2HblK4JrsCQO>GB`5H^fsC7a_0g+N$|up{2zclmy-)Ya##hF02DbG@`hCJE_)x?=qFI<>pFj+-@X#WZjRw!Kjg2(CN&&nKZv{&VID0J6kOzf6=~OZY!d{EGS_`Y%329H0pU)KwE<kBThbX1rMsW9Y-Nv`b&8brNY>|uy(j|~>vU0lpGeu=AuAnn>x$x>r1>~hF|I=UHEB$FbsU%ka^6#-bf^vp`HD|NRW?Pc7Rj}wU@vZa`!C!JWXO&kLGynOQn5QyE`+c={RnK+YMOk#PGG&1W%0j0QE4?mo3V6pG#Y%>Cuz)>5LLPBSAHgec&%B9{&93a^gqlBM}xU#a_CfZC!*rPWKi?}o0yRRbnA(+>t9tsTkC7rfWV}iXZpzWDj+#S_68KcxcfOmHQmYRvriog?25;4bhUR(v@Ab1ZF)=^vtmpanrXc5^}(UN6Mup)2~=R9>bPlwUgZ_0#mcU;A0_%A{6q+NgAgyu&$0nxJMTegFr**H<i!j1FFS%kcNGG+f#Ozx0ROw(gdL591+MQ0=y06azqem^8j)_@N(w$4Nrw+Q{GK#9IpuHsd9oAFi^T4Mq8(jIq2ajvPx_if8&-`wZzjPrJE2TqxJOzRzx`<5%jg0xo&)V%r|cqnxVQz!)AIg-9jre_4B{8170);=tPm$~Jts(VJjXI&*Yi~I%(KF)G|(M{Z-n!8_>Z4)cwGfFs0&7X&HUC=Qoz>2nHsM*`$KoifXe(Hl9XI#K#An;4nqE%fr>8hZTM(8^KSpqlL`O{sBM_N8h~E~cJ?p+0DYaCzD8=RjnrO>1z2$_ieqtrNtRi*N25hPn#(D)^_>2g?^kxTrHZ0SlWg$aU!3ttS-An|$eHL0^6Gcyo(3r&Jijqe1j-P_?n65X@&5)l7Gyp%1V5+h`XTh7web+RMe0-AA%n0Hx0?$_%o@&fcpW}6D|$X|GH+_s_(N79O{tPJX$*IH8Yyh|RSrrVmwQr+IL!yD4fmPk0Bb7`J}k<n<;si=UFo+yf?Wop18zH4!-_WeL2nPRyzB}FXs5rOUlo)izaJigmxRSRB173a%`T8^&>^y$lA3Ny5>!7xsuHEKjNrhZVUZvUT0p1c1wzN@QR0@$)urh%GiQi{NMe5v<o8arR0NQ*+3SHQ-Dh*|`I4(EC0q~G&83O+^%{uJBonmmqI(`&kGxvS=N(zzaEQMgzL?AtVG|1F&$y;{`7=4mUAoRmF2xB?J2eY<#xl(WWG~M3L`n`H`J8q_A$G`R2^7LlP74Y$W{F3bg%M$OCc9qOSFtFd2EP+Hm`{m*2(W|Nzw+KtFSLtC{twY}mo;`jw015Y5&}INA=n^c$_#NphBnb>zSCv7>k}ko@OqUi96wV~0rB1e;-h4dPHZAeibRtdX8Lc4N2RbfDc{<0=N4A1fA~l$ozI9>#2k)B4m=X@WsG*ubn;RFUM<~p?#dQnlY{;Y+msbzHkQ$#TpmRIp$l!0BzDCvN_KWncD%4zG5FX5eM0N=dV&s6JK9cwQD54;NesFXN-o5Q-q&4NK-5<|kc=spBmm?=T!eteQ}!)B<B(G>R&)lO<ca#9-9UC8dl(cO_GWx0z@UflBlt#vsvFFW4BMN9Xg`l{e_g$f)}wbPlN!mPIBCI8z|gj&3EsFsw1wpZq0xe;(GB(`6s;!Kyd4fUz<3H<#6L94;}pAL>;c#j3+g{9E$<E1KUBWnY(br5eiG@YN#NaD2uQFcij~*)qmVVhZ^AeL>xy>m76e$|Qxx$Y#keC`kuq%9IH}DN_5?jPEQINk)1HNX?SICmYzKl?)n%Z!C&w%|3MgspWQ@Eq71;nPBBzEm?zP#`xvBphGcj*PTauN%Nt+i3EOEn;(-n0vbeEGz<2P1IM**}wY8r8P@swKKcgwRXUI@0a@|inksq$z20!|V!oV#QyZfsD5QGd2UOTLL9(oO(Wd?<J#sjYD;Wg!^Ax>(-9G*K+~moBm+0azondNy|CONpSsvfnuh9fWv2yFG?D!s%ZQ85xtc1}o{d^aWS}o<To12eGfSgo^AqLz;<lFoTcx;t={-`kKs}Z@lY$GB1qvA$pvzH7mZc>4J{ne#ejyg7Akj2<MRISde!iGsv|OWoTPhY}lDlx}AQ{LjtRsh1>fH+cz#(?t&S4n}VLelA_(!6)ON3KB)scl$p`WU+~5a$CgkK4mKgn=OHBJ>EAd)5*TJ(ucRqzB4YYFQ*~R?K(k`P16%>zNfTiIeArJRt&!~;>W5W9pktsjw!`?y*#^BNnYvRx7{?MH9%<C@^piHgowhU#5#Sa!6#_I^ho%O2s5Z60@Be?Mtt)*7fn$X$Qv>~MsZXQ{9IhC^Obwi5M7nnrRK(X5pAM=Rwc9uv&(oVd@&v<n5xfMmm1R3`gptF3xihTgZ31i&@twF{RjY0(AJZy#oFKySE6jbZf3RkouItXPl&fX*8H#^s^cgi-sJk86h=!ZOmk&94a9pw&fR%D6N4-a4_?eb=5ewPD5La7LGR)dS=xv0lef>`5hnyJf6?H(W3c_7%ZcEBMl&UQL{sdkDAvH9@BCrHmY<A7(H?asE<;CMYWr@0ipW97BR`JADHspQq*dDqYFReF%%+pNT7y}!5`=OvzAxXtc)Oyn?WI!1lGsFb=PxjRe&G3rF$S?&`0{vVV=Aq*6#b^MHF=^}qwm3D}^V;LAj5y7XFuG)JPjmPLb;azt*p4r5YvTm@KF=jin8oLh++%;<fe8>GL5c1PT`Jme$g?sT247td<~zuXUZ^d!MV#dUv1{YbWhX1xy-7dh-Tg*(GX!w{T3ll-hGXQ}B+V58_3$ISyG&rVNmc`11<zXw6%19CPMArx#@ct^VJqQm!`r~C>Ob1+WEQX0VOdLfI!^%Mpl2Qzvp|+jxkXA>65y@Iw=ssiCDcX-a73HwrOew1069;>)4DP&H`ww67x7nI-r}cydF!xH7@}F*=WP<sCcE)VdRf6nKy`p2iB0;D^8ojN&wqd<>e0Nnd1iy1PS`Nxz0ay}e%7$Nkui!JrzMIm`iC%V{b7JYT^5N2cUEA2bJ49d=a$|IK(*#BU;R|MB_e~vbi@i3*jOJ(hNGrGsctZ<RKCF#4yVXG7q(4wd2s#k3tOWcw08lwSl=rT^`bW%P=tjwqbMPAG{b6pbXzk@Dekr9XuHTplg~yQ(;n^#9(Mn<))U+h$ZZ_0+bJm*z-W9yiU;NvkkA^CLC8x+ADg&SWAEnzG%y1oRf|d0ND}ZpXOqdg1KMh@nFzDpmN9PH$__ZxU`Xc0!fpvuX)rRqqX2+RxQ!J?ymd8TeAM=ffE&`e<=*)Te9eX<KRo|EkxS{%A#Z8wT5wIyFcir=C9(Eb`$UPwS)&Hp2<W~=Jv3lpK>AVi69J|i!PlupDj3q9zYiQnWDmGVvMmQgBUm0O8#|)SR>xmQBEM3b^l#D)zYJMjHw_#K`OJ<CK_kvZSUf6@e3A-7lo)vsD=Mw-(d5O9_EU}tu^`+o_D80NG1Di_z`bgp-uGqUn)}Ack>(-6G*xgA8?Vy?LdYcVg&NBm9_FHX+WI`m;XVP^z&CI2-x*q;bnp(hJNk9)s6;!8L-*onq5_wQE=LY@kq799vLz(!<I$|k3>z4J9bJtQsf4I@(r52N+LANU@k}-ZN+C2gXc+-+pe3&chE^`T7_!@ecZd5SzpFB1?>^1pF}B`9Sa2aBA9||Fv$K}u9u-tI&I?i{z%EUrufJ94Z0|Z|G$&mF^a?i&?Gm?gxC|_RoV~PXF4S=I!tToiFDn0@O<Bv}9_>XKAcb)QyuCLDl#{m{E)@4hk+V(+OpAv_ngh9Cm(>Vw)rRyQalL@-B=WCZtknSBdP1;sgE|ik?BrV2uKgb!xNGKf;E3bci*rAjRK2D;g2y!AgTsx2)<}e4Y1PhGz*06^mq8U-1cz=yrpSh182^xsl4b@IOZkR}43;9AFv|Yv7R=VQ->F4GUQMsC%UC5t!I633{HE2hNm1b!C&;b#cVpVXfC}|h1yuH-gfg4q1f1@?9M8TC`zc)hf(L=!)2NjY=Q!?;m0)NjG07yoff?ZuG_#bT85tH(@xn8;M^m#OsDjOv@W1~Jnp^9KotAn5+Jn*sSb-M-woL$1*mq3y+*Ns3VqAoBdC#`=^;%%QK~P?ND0>12G|I+Wp@|QSD{e`ECIr>OknSH|P;u&5?C=B*u7c>1D6$X5n3QlauuLUeuA%Nq{f`7S>|KwN!<lUYXc2tpVdEDbO7A+nhSU?-cDEuQ8zfMINe1n5*;AB&Qwqt5I@Fvd;8<Os$K`ML1bpZ_J_K>BRu)=3^l83ZNPUk$>(VS59$<$oB`vYV=;~ZcSAy4ip~W@<GBPAt+>-=JAXd71*OZ#_S+MyMcSnE0hL%UIbL6Y99M1=4<wU%Nt28kZv$j`RhVasYAIx3~@m|S=3m&Vs4;~FfouAn)sreAZjfJB5EV*{aZc{T7kq#R<NxMj~?pjdsa{gENt1db&tf}dU0>>kp{-MA~_@8hfBgIZW<IJV<XnGh19?<Vl*KPVE3z0cmi~9dDk~b1WZRokXW$C92Z(R`MN4c=Z8^tm{D8*=sZ-wrhpW>h1%y>or-R|HB=lc;{qE@Ua+*}7YBZ=enr7w}aB^d%%Viu(TJ&cy7@htyGa1;+G4DbZXyC<mF`!ETYDyL;3bd*l@ZHWKnbkKV5sg~jLy&M>-;bu?t;7@1$o~~}8fL`K<ril(uuVD}$h{C30`d1MrB-Gm>h#qK9FU2%gbQfoO<JP5+n9&Qm+wg83yTZfBZxAc|9S??}iqO2MhK?ohx(MMz*?(VUoar}=)o8D#vLQm#4G<U~$*_zUzRqBNoI(5rLtD6oA`nj;w2hv6_QDW#g2^sRaWR1A86aA6ehFI6dK2A=7NKoH=H}k$@JXt`4e0fR%+2s1Xy$-!1b0que}IiGO^j{H{*atxqZZ4zP#4iXpILR>3hTyI2L%Y;fx~SvlmE8~!J;P$xO(33&?g2FZDPAW-><lRy?T*E6mMi8IV6S_N4C_7Vc1#!lTP6v@0#xMgBBI}(#@*VRC^EytLnY5why@z;A~KHLPIP2>KRxZGsibz^9rs~bG_@vM+D0EzzM7$yT!=i)|~tpDM|=i@cLm|QwC+zIy3u8+el)mSBTgljv-||=1n0!!%tow(Cib&1_}aaynQ$^I8%#NbSBJe+$cjIACbNAH*w<{ipltBER)upXpy_$gCVDd8+&HMp_c=v!6`6twXdvKrkJQh#J2M#FPa17a^S6T-?pGU)~yo^P=n#hc4B*u;L-rzr8VVDiHcEHlehZAl5T7ZP{*D;&<T=fn~n++_j}N5H*{HgJ`)C9AJ*(J<O5a3M3^83P3jw6=zv)xYS5bp2CIV2M0Pwk-ggkM4RQSi{GrV6hI8dy7AioEagr<iRXX<k$U)(MCGjGYTPk1o72CmYWuaDZI7n%ew0FB;0tZPfmZ@>;*-sSE8XFlrc?6v>lrgupHXOFfuyTpkP8sB92UVe)a!fhanhmjBuNfzuBlGjCz2@64u1yNCJLpP7>UFswM&p3$j)?1UArRf-Lqqju>`o9s7g<#ZQ73|MvaoNjCBTYvsXntr{9w;>wGqkX6t^oCg@g8mf0KT$_K=-ES9`w}lf1ooU>3BgrB|QPF*z#!wx1@-xD=5%$Rmi5CnW$uXo66Q^EfCzn9&}^1IDv{0`ZR-j76&>I72m5J{LQrWo3uMN=@80w$0EPSvC-tJac|F?`}xI>H~zk^N_#N5w*48v!=?iQU`nEfEJ-hF`*)<%3K&a$IeWLql|tf>uGQxRh?fe2QA7(f;ag%aHWlq{XGh#>%jjN*oPqw_|ZOu)WX9ufqnU~lPnfM%~F$@vswwf`H$u&BvA{Ey&+*u`u49CI22VLUZX-58wGKX-jp+`n4<)*8sv@qks-;i9X&JFoZMk)D6;m}gq_ad`yy{?wmi7Qs^vF=E982JMWr)WUzuwVf(FAZ642h!;&0E@t1^s`6g?VtQ%1c#;Oqt#jMq_3=`bcKj-`UQOy~?c6>Do`{w>*{s^qBTTICE-jY$azjNXV)D-zudj)VI946w?k>%gnhMa~4P4$lk(nQFV=6i*7T`Kd)_S)W1TM{=W7xwxEJI=OKi`wVB*q8CBC6GWzseMk1}&Xm?=f9ss5K^KGCRSh{M64hx)W6+FidjWW(v$q(U(^M~c@NP!QrX{-xKE)d;a!QF(G(r&^7~C&PSA1!aMSn|;3$wIf>RfcOv@SLzQKr@lQ^<KBX^Y+~pse6ZWaP0M=2%}Keow~v#2|6c`;PVre?^s^*h2(q&wF(#Wq!@MEisEL?Kz7qC?`i>TEkv4!2~x%<3o?tYlR-IKLCl~A{SM~^JQRNHr=abk(<h8QDrGuvaD6j+p=~A2a`yXW6MVR{gRvJG2v%fFU7iLy@O;Ol<|TAq0gi9DMMKIn^3d&RyK7MTiE9KDhI*^v$5aTEiGQ|$&0xgl4D#gzfqM&gIS~d8C+@A6F1KMA)?PPLD%@K&5+M<fH+Jd@*}bKVzydLW(DgP@>g7ZN6;wVdET~5wK5hb_ZTCbwlSkB%SqvLT)-H2Q|x*UNYpZzY*_)HLC;p>?-i=E{bFew)LG~G3*&V4@R7eevlDNwUsD?s?C1UG@<Ko+LF$-Xqkzs?@mo4%Bo#v$bL-GQBtm}qkjYqvdrPGx!WFk9g!3{aBCYAbf~ap;(<Wu7)2tEKn^-8d`A{xdLd4L|06%A}kYTW}mN$3Np)#|CtC#vdTB4x3>;!w=Tb+4HJO+kR)P*b*GkBKQ*m3m4>%j)4_X3HoIr?ZwvDR%5dNPTRH;=z}c9=5>a2C=4xG_+`MbQ%ZPbMYy3~MPA3W<<f#LtG}X2?-|U!c3FoqSiw;zKO;|7nh9Kf^W=dqY9QE}<@9vJqk`JD`%}A&WMo(ZdA<<7hOyNX>PX^J(hsBoq@acNu=s&Lx%l#**!C-sPKyqSpizfD!#|-WPg7&b+K6^JgwOiR@-x1~%^L-Z{o9;J#DUf}Y!TfFu3Nn%oiG(MwJflPGq{6q$?-L3*MJJ$3-r{*dj9B~$RxRRWyi{p6)geVX^|#t(jipu6j6*!YfN=TpX5rJ#myr3AzD_}%lp_b}Vh5I?wlfykn4e0ORKuxXLhv@EZ}<9g1lMi6^Nk1pyuoi54%lr|gNfxdxv_?sGt!fQVwVMs;E%kD7*w9=JOzR%Lcza0MDUPzpLwZ)Po*_UlrtBwo~LPPzyPtvj{CY1Ko;y<|oMagBfzm*AMNj;X(;$mhD<AcT}0_jG#UsnOom)bdEH1;!M%^Fi51k-Z6GDELwTQuXWV<%jFLcpuy3G^=?$za$3tfE}!rO_FTA_2c!QhOM{NLhb?(tpONL?K(7`bPLfv}kcSA+Htd9;+Q8MYZf;01^ChTZ}=toq~Y?z#zX7$(Y?`#{^o6(4h*N=bFgw;Zq=`Lthky63|8z0_;804-)9UCs2$1P}Auz*Y*%4%#{x?JxVscabn4N)iSd9;3Q4iZ@klYHCJ++U_t_bijk*#m<yoqVA0u9iC3x+zhgH;gO3U|`3DGhg5rz$5U_Y9UcEUiz!Al72Eh=^JeY2-qEeIKov%K<3{G5D>y|;=vf4^?p{1V%L%><DDohy69rNh!s<)p%!9R={<-rHVuQNT(8b~BU@6RptE;Blj!dJ2=B10KSpiE*A%Nt+ID%1tazkSpXkM|tL^OgiV5mI}g;ermg$5hSc(J7S%6obR=|9?nxC>|Evx{bomwyq-?(b$m-f9(npRS_$hSB`fFHuc?`75mbXbK`p0mu<1`S-d;Y!@W}Fg~c1;{>unI57$?;8c9+#G*1fV70<=u>sN!LKsbJ%_hEX6hyK*|PX5(L-Y4U(q4g=g_)kf@T9<OOf6G-TWlOH=8=Zkwa}0WJ*~yV(-@#~|N&?9o;ZtR{GE44MX~N#9wVjABcM=;E`PhvVXii){<pSF#5nMkEFFG8s5Kc;n5Dgj!CW(Q_BwHubTtyM77CP$12mH~=raxth9hB;uG>K+P^56xL2#!5I)WvI`frtD9Vhr#~yft{MV-9Vpz5F?kIU;r3V~*<$QBHEm9NWVkl1B7dX7b52TdTEv!!x0Jz7U+1&%BO1o?&OY{u3?Hw!7DqB!F>I*Jq9bL^;fGY%+}_Agf2h<Rrh8L;$2rsARR-(@0$U!KC<L>>%coO%OZI>`$4$oo_NzIKNbtdsl2}_%;E>{?z`4u>vK_QME%v^fc@Xa||V8b={TPu~Q~|kk|^}8;YXtp8+vzV<o>$I!$Tg-x?lZM5RUe!STc{b(;dLVOCZDR|L<|;w7cXMsyrh=*3RvYtAXmad>)3l9o>1{68X-PzNC+tYk1znVDt)v1egQiTL56EyS!>`3+34mZ><Gj4+v*%HO%4`$;?>FZ>&Dm!~r^G}5!}3`oMi#k}&8J{igF`3-eO4&noW-Un@IRg0zuuo94yhevYq9UXbhYPIto@`>XF4h95d*KynTLBg9!vt2F$yxF|S1ueWz3|CIU4&F2X`k!Ncya^^@QG;gF5xgvymp^ILx>2k`dVKWKdF}b$EoJILn(TEht4Ele#THN{zfrrM%j|m$M1Q6|o*l2kO~haj6GjVcsY%1~DyDc2S>6~G@g@N<6(iTV`_%u0o){}%d5|{5fuv$D<Bho}gOH7T$Of(>gT;y>6P5f^#?5mPuc~+_jSX6S9L?}uoTMidsCbcd{T;??1>*t8RDlhs7pl2mgh?~EApg<<2mpsbe&p3(K}zDN{dq^QM(e-c5m0xmaPu9Pqki2wMq1d)w_Doz?4K@j3p<H!yJ*WUK&|;eOn#_yMOa3Epgb?U22Xp!9cS&5Bby%LPwmJ}>UUK@XuP9RxqtpFQFIXSwAZnq1vgx*tPsJ$e7Hyf|9&rTTDiwzrEF9zfPNj7nak8Rz?dA3m>TQ{^emAbh=>dgyA*2lx_HQ*u(N4x9;u{*Qs+cB&)s{aGdiT{f4Qtb;hnVL$x}Lmeop0O1JWj|_Dj=FiDw@g+7C@oA1=)QH8D6@=Q132fDz)JO!{y=XZ}YpzP>v-uQZrNfwGi|JSh$pE-@&_BPXUW7swGR=D-#bzN3@s0B}EOW5qKzy4<$^P>!A|yFYxU=D*Hj^U<hGy#&2AQ(2&5L*cL)zLF%+@H66g71VI=c-@=t12WI25C%C3r~o0z8kI@~7VbgF8L<}SI($p2ty1X4>j+~kRXnNlf5X~TWcdSV8Tx<$?uTL;g(HEXx!gT}Ym#8qI2wMkL&ri>Ee#?j1A1=lAGeEIsc}DtC-4qVb#16ise(<4fI?qSO#78!Xr8p07lwN7Z8nB%ga?-?k9y3zIk2>+PdWPtsH~3=fGSVn{DRE&So;AgPTB3h6YzzU`O4H8ppB7@csD7OUZ*u&2@*%nm1KB1bYTrf1Ge{zBjgXc8@KGGUpC%KbBiv4_l&e$HfpFrtSO1Z)7R5J+3gDD<Q2;#@tB(N$*u>GtS}?$=EQ&GF*+A!CvWna*aMEnL%RO4BzO@S?E=aavjB+viNDYLb96Owwc1j|%@J1ou+zGO%!hvh9xsL}HStU>7tnA6?_6k(YAb{f6hgH=(qa4;>kIL4n>!U(C;7no=FS)zB53G5%P}VgYH%Ct))ZDZLQ@FE1~hDriIgjEA<#y!S=Z8j<_u7TPD7?`?oCu=iW=pChk-->`oXPl4aG~2JoFmGrHe5qbBg@hb6?C9KX&eb)UeRT!|3c*!#d`%E}b40`h{5!<82+V<tQ-NbCRKUMW--d9jQ}5&d2Sm?E6T1wt^c2rOhw@<~fC&#JC21>)8;z>z|N^IXt&VAF-$49x$zW0n9hQGzR!g0$DN(e>_1568)Fmv!l^^v9<`EnNw39DOKg>ZRukzuu!M=9c;}Tl`!qwAxuVI%;g$7c|s@gP5BWh`~eNYd^vRt4!i^(5~^YpKbABS7)v$r&vDF4P=*A`Ge92ma&F(jHxpfkai@&i<Q5ilBQ;`6(z6T&v{QCo3VH{v{d@AD5X}AYCLCifcQx(8U_Ys=J_fAxTH%%kU+=Ihf$%2}G(nk_6Y3%U)SL!KzeWCMTD)$4#wYZWoG7#c7jvPHnWx2dib#{Z0^3`4)fmYZ;L(Iz97YETjC%rg;TSOkQE)*x`9^&|wy4D8diP-!Nuq>^qGS8ngr7eE5)2vUhGHGxWhqNcGzl>-tDtb^-98JdaQFDa=$#a7-GlmM4R0s)3pM_r<*PgltAQ@}<YCG=S=S@f#UBJ6{=rShfiK;%3KUY>+zi5-NoLFGne&g+GM$@nhL8rxD(9jnqzD{~FPF_19YUC5rXbbHH%VL2ne)mc3NCNdfi<RQ6%;XiObO}H1vLv4GlBUP1nq`qBm+TIZ_hqpG}I%&6iB8?nuUFg`@%M?H8mq!Mz`ax%Zm-o3-0smpDL5vMZ2{<whPDp&wXxu3}Q*>gR?3rVOuuO`;nuVJ?5K-(>a1S(<wpQWPsB0UM#^0KjFinGQn5*oUKn}@Bs?JNuM5D;zMCH=-^#W;Mu>!P@9@u>euP@@$d`VDwT51mKOvuU9ac7s?2ALUe5^Aa-SJ`RVIeVp(xK@FGNwkvqtpT6XuHSCTeFg3g@jMZ_(?(@GY4YHX|O%ulmjjnA&EM_CY)x4A34ZKTLynYFMm7x?n;S;jJ$1h)STIc4Gr!B-A54zQ7EndfDPcSCfw%&5n`oJ4QYho&EhJl;3jASEOAR>1Iv6#6%z+(ke3O<vCxS^2)eZU5D_~3HX8M$_dynw7sMfH+Juj3Yc9U7D){WN_blA!9n0&qKpL-+!n%tIOmSt24ahocx{1PeksFD)#jouNy#jz6}o?8<R?IV0xZBjBd=*`qpmaGu;0et`&vk3srdXtf2RJH;kq@BaM)S`D0q`;xQHGFk>@Gu5L=a;1D;W&JvABL`h+FSjnf0+VwQX8CNotD#D4#8oo-p+8{91IMH#=W0{wQ0Sz1mXSLy^>P46Wzkj!3=yKAmMLhdBF+fN`juqwO+p&44Vt$kxMFNBm}FT_W*B1bc7WU=ROr@igN#x=;=D(tk~>mM-CuE+|1N1fG{JOnivfYsatI!e}mF`!Le&vH-7crbUr;;j)h6C2MrJQXatkYu0v)Yy~PhDY0PQ`+z(2)YGxOGNi2bQDCHTJPj@yCD6?KFmU+F$VL;r^0*t*#)cv2c98-nCmcY`nw2?*T)X;lG!jDG;!P#shw4ky-sgNs=N#1)h%aj+J<a|GrOXSRzqu!e|i>__{iau#$ukL#_NB;Q$6$b1!P5_xyZOogvRTt0fcH*U&HlD|JgTyEMt{w$4+&s7-b%;2>EC(qL+uRTAj{v3e+_vja0d$iCo0O#}*)3?YUt45m7l};INQb5RC|sWTQy2OT^lNPuXGqeh$^2Qqja|!NqFWN-{v&HxDc!EEDAZpM|kxR;#y}CfE|ox;sGX{G;t-$J)^fB8-1{QEd}+7yD%!0e*J~n&gfE%@ntO-_`PPAN-A|3uvwv6a_VjeZ(&1PlbLopgKNTqRa-Qy_8h8szAm{EWTD-PzOQep67frJezzjQ2T4zrO#p;81(I1rHj%1c>t@Sw?Z4Ya#~|0bFgKex+*UWB-E|}TURYr!<U}f<*I3s<sXZ$pe6TIpsKkVsE1P^k_80m_r|q;(i7e!7?N#D7@lwv?}@l3gB2BQ8&%~9!08yq<su-2R3(Nh@OiEHoWbPd#ZEJH$Jj-d=BV#6V?mxAIuj?<BTNWy4XPX4*l!YQlq=U-uGl}oVrNK9{w~}C6eHxq)#odW!_Xz1NJow*<us-c%6SFTSc(EmG2|r#w6^`wy-cpnEWKYzu<VMFb(bbvLNkkRQvo09WRFKo^)mtkuYkT-(ca|14w@U^Gh<j~C;Vixfd4z0-D<Pam9z7vu@uc8nEc?dlW4yDNA20%6vjY-#2-0xKd-PO>RMNR879qeX?=A8z!F?QYbDy9tN0XIfZG!KY)f<z>Coj;bqpV=I}!+>VFA3y?x`Uiei!yZrc*KXwTl2W^y|&Z0od`QoH)jX84sQ*AljjpbY8)pBVwM&vu6d|86q<RWTF+Y-p~rr8fe7=63%<uKHg9(*5N50c`R{ALjTuC#?uN|F!ozi5>3FUDTk7AuU*f%-U@I?u2D{ps}QDT;k<g_q>6wza|I|pw9o^dkdCtCamb!*c>19g5@Y$!JrsZ5NQJXLCi7whUQK4|?nG6_<Rc~-p`!{?F*jm{DLj}<44qvFQNiRT#z+)qBcj${nD>k}s-|kdR4D2oM{7qstxPlrWp3N<b(9b@PBSMlUdIu<j)~)O!8jtpf1nk_zm(k9#$uUyw%PMJS%~v00!a$r>nko7|M1F`SD@IoP>L~JNR%!1Rx!~5#d4@bQR<!_bctrmr0Lzt=+bjvk8%pIDijqt1QQmVtAa;3w9Ygu_W9j;L@oJBOHHT#Cs+l9@erd;de+lQj3CxvmEPDuulFrNN&I~MCl9bPwE&_n1-j{=;m_>yLGp2q%>I0Q*h*GWi$Sgx;)HwhyTtF2fV+o)sZMwKU5P74ySU;JXuCXu*!65`G{7`YXN^1bYW@Sd0dZXYwziv<(xul91J1`I1&Vg-Td-hkA+*LIg7zWK3_hJ1KnX*dC0^>Z?Kc)1P-!=L0qvz6T<p4=*8!o}fqJ%DOKJBcjTnzM^w;sV8(06=3AkBtoTYlUXQ_a>e!68S8JymZLT_IKZ%Wf;65t*2&K$N&Yx=2dsw;o~niD-j4j4giTD;~0NBVk0`TY;`%Ms$oLGa>BdXG2PI>}gQdlu+n4C%=U>zGAqo9g>J9l*IQ{Vw{d8$98q_+MAT@}8{dxd#H$0RX253NM@ew2eLQQ{A3AJs0wZs2g0oOHnjcu4XX88=z4Nq|ou`ccTGIJX4n#j`dk8GiUx!)NgzSq-u*?yVrDG;Btroh+hy6y@*yj2TLP0&5Q8vmy$+S7qVF%2XeLS87i*t9^E@oV7cwwzy-q*I3qXVgtHNrwkbV^X;a}HP9Z$CE)pyMXLD6vc!uI|XTTQChiIpk)lZU4zN5_6c@fMm8Ulr-==ISw;!U3ch>kvrU0hz+kRV-nCS<l2TY<_}mJeWcEn_$XSeNI0g-c_K2Yi5bn2EHOtwiTk)R*GF>*>Y)(|_*fuClMwM~nF#rZ3o^VHHBXl;-X!!;i}r@~~9BmB%9sGO~jQ7bA>kn9|tfNDZAFM@}Wuqw)?<dGr4)f`P1@y-j9J2hd%sAc$0op@%!|ZmxcIMQkW_R2-!XU!6+-M=Ut90q4i71pZlxMiebi@ttnKCWI_K$LKV$#q_eUZgDxm5Z@$$iU8m1Fxi2;C0o}B2sp8B*-HXtfORcKth&Gwq~BigcMhng1yPPm^aFP19Rk(NiRBcSmCP#;_@!^rzvB33MoFfznHw-bGqJ_`h<*kaRgN(lwI>W>`lIBf{2tUcBqu9<W*(SEEC|2zITl0|_z^h1AE8T%<GLA=3P%(c6V&%_42RMLi3%s$)zYM)J;%*Zz4#820*q#72qHsWSb6|hHldX9;YU~vXd<baGELB`)YL^P3lg;Qy~x*zGXb6@3m?in%g4TRg@^5o$Il&a+*Ix=;$Rj3+qSxb(v<oc-+jF-wnrzTuZ?Z&l@X&CwHCz0!4E{{zAdUTKp^B|>lzS8il?#jP)4$0{7?8%ngitJA*2s6R=$GPaw$>RWJaJ6fmESPSw<$SARIv-vBw3>^QeTNsLMcW3Bzf#i(tBl()XpKG^pJ(9Hkk$JWEk0yw!fb30)|c=M)*;so6+@K?69C;=j4?Exr6fJrC420^HxN{!Fy$nttNczs0S^yXta0_5`1`VK1NADZ<Fb-W+$LT>^+fV%5Io^MEl0Twm$f^osY$CNGCCOF0=$qh455iI&pJO|SH#6=hL)nNzt}Q)*{sI8<aUzN`KLf=w2s*blx|$mmImc+-SCq{qpCa)cSGDIcfg=6<#03ysT<wYF;|huBxlvtcyHcdIs<xM66neAtaEzy9zh+9kH$QWOl6CC%vI24XeW9f#}v7iZu_S`z^h4<&;ZM`RnCxaJ>9+k${y5Kxr}T|<J3$m~83(IjQtf<q+mLm=0h5anbcd!__yGE7>r{+lyhnMrB;z?N#XS~vVLp1Kvfx^|98`e)_Sn(pC^cW(vGjpYAB0K}k8e1C2Eu>p+KW581x<^HQw+6Jb3ec**ScU`krf7wu2jbqvQBGn}7rcWil6f%%(s~G5&MlQaDBaN-F(u5WzRz6`&k!BD0(sKxQ@;RuQ!D(VC<VjBv))M@_s5I#fGpzy9TlG9n)2N|bK(fD8wc{Jiiep-J<GKy{ikTU&x^UU}6t0w2MkE91W%2@;b!i&tK~OoZb{aYu)|@2(iX_Ay{!=zMp&4XRN)Sm)t}3eC=oAtOES!R|nKFMyRAQ&!Fpc^lq|aC;PoRwEDHJCBo|Cqo8jz+z`v<t&piLTp7MJ%L4evaaI5|9CnSXaR#ZI9(gP=J>zL5~=9cH`#zydY~4iH?nSDQp|vcDpPx3?Euf-SAVQb*A_0<?T(c2YRC7f}5O)}gt?_nS8?jcla$?`D`%xa>D+aIH%mx3DO%x<Z+`JXY>0TH<e8WkVTUXxM@(?H}dNheeJ%WYC9|6tED5;&^$C^3<1dULQ{&E^`&`M=C&!k1?9X#(U^YraNQSnz6$pGmt6EZlgD}x+i)GBrzQkDNg2c2~1+{6TU|-Gp|A;D8UWm`i)cHltHdV-LwiEua2q`+Gi@Dn80U(5CAS}Awq%5K`H%o*(Fw(P>mZJf8xv;gTgsLhEA8!dWvj@(%}U}o-&JIWSWLx7z4#l<-B-@aj}xmqkRbviD>Zt%M6-ABD}qmmnw(Dw2TbF494OtDNM7X?t+4ML3EonR^}*sx#t_<cWajA|AhM@WcSAH1OnT~*k=!Kl{}|9d9K4Vj=8)IX4Q|;M8yXdJ-ZT<=UW@@`6BlJeyoaG9%0M{m?~~7vt^%+y_I=GGr1&;D>Lgviuhhed(FJ-0<hj<7~CbIPF133!c-YG1;_yrScBbow$9{-{}=%XcTlOb<DNUFT@-3|N&XzRML$gKKp7&;uS}`0-4|Sbg?9`7YO|%aAK57_O?nLNPO-cjzqQpjt@$TgeLv9PU@hMZ;6Qd!&$FJ#5?PT1`WXli5FS7qA@ngH2%d=qU=<Ek?lcwyH*#1@hnLd<EdrKxXz~a^b9Lq(0<l)!sRpx7i7KAYQ(`-zLM7UY$l>h}12$EOZWn!c904$Lsur0{nzMnJ(K)SQ%0Q;c1Z>gMDd!Xi8o?E(AtL~|t>_#0Y+97aB}SElDeEk0>TX5qrDYtAA5Zz#?`D{bLW#Wc25HNvplZ|@l|KT3Q8()Uq2oq;&Hr)J5^|@@ZJXA25In3S+PJar4ki|Cj|79z?nSjG?Mc!BuiL7K3wpGk$N9HMgqkl(ZkK8Pc+EtIerH!|4IdO>Frq-v06;D>-FdCvlmjyHz_CJ20373(be_OFH*oY@l@Y;Ctzp$S@@DE*o<h;k1JIBv5+(q>nyR8gjMKi_ZlTCHJ7IS}dh(rWE-z-%9y3P`4&%|QzK!LJ3rz1t5ul&O3ti2qcdG01L)0+__?@F#%$I@qtJ_66-hzVOG8bh@ljh;ClOdeb|D)c;5D0X6L8BF=z)am9ojRpUxdpvkOZ9R^wC%QlXz(=yk_LJ@|3ZZcC6?PD&_Ha=>~|l3!6PmonR0o8g;03c1frl4+l^MtzQhC%5hK}AnhaI^HRrl&YqZoA!Z$Yeyb)I95fQL*;<PoeDI`$U-I{yG<ZAGM<neD&*tv2Bh>X!`kCIC#xu@eOLM$+tlC1&!Zv0po$>tpsEEk$=1RxYEudL+a2bCR-@!NO}OS)guwA3X4+;NpU1tX(bgAyS6JOldF;K*n81Lj06i$h&JF6w*~IR%xVa8P%3(OSZ1y~%XS6vi+f*Qi`!7PNc>k&-|XRd4TtaSKphPuYsv(P4mKpOm4V@r7$ykLl|X1iXNFtUO1xSf+`0f>~f6b6^Lf`^kaVs1-i-!AQ4w-Ld7e#S78f&mMH^`)f)~=BjPQd&jO<KNdbOr}2X_q<IwgGG;7Q5H3Jd{qK!>#YiD3#;^Qg7c9Ele+aH4<Ve1>m-Uc|e&JZ9H)tv5)gp6uE0x|9*Ph{G!8IDpLNBFt2_$C3@70x04-x#47jD4dWkXRz(iRJ$OObupD#GFJKGrNXf>_+j<l?9$?H82++%;Abh^Ex7W_j|`q*-*lR-O{23Ly=vcX%xVI0ZN;(qx0rQ;=V&DHVIL@*|?Z5w;X5ojs2h1YYW!Jn731QK2ocQG=EOkU4^-2L&n6dVaVT5f&5?M`{YlaDPSqqwT}n2s{UEv}(=-%tS*NQfnFr{0vA$ci7MJm8LaBaNrGnQJb)W-Cn~F(UV3pe^bjmh7o9IbOAA}ZD}$tU^$2~YD)@11zll4zd*-__WvhJ?#XYwR1vU~^kQg?`W3<OWXf=i9jGPX6f>%^fiM1$eymVsPw(c+_PXPlE$%Gj!ne75++0;eFfP6fZ8n5PaVn#Hdfk6A&@%78v2pY3hQ_gjE`XW3jNHSc#KHsSf?Er)?iK;@7zSUZ=hQNX&NZo+BX$ELm>9K^XptEJERO|gez>U(KHL8c^-pguMX0gJXXVp=+L;oi7tz@b_tCQEA_?e+u**xMQKnUSseEAt6~8h#wJtJC(!!YPRkR{tI(YX8vZQiv2gBfbx?~R0&M`r#*PPnYHoIqTzp6|%Hj7*`F9aIQ_)ELgIiV0kk!N2D3<O1Fky(gna+=Tt(R>dpv$dBdtR}z{$9wo*h}4!esU`}L^)7ncwVP=iqSmv2$);ExTI7=a=sR+~%9Nwdc$$HIzlV6nET9`Cm#xi^KNdl_A*L)Y9AL1ih=1f~U1OT&M;>iLaJOE?6pFSSKiF1}g=D)q9F<d)U<c%zK`i&{n>lQK^vZy($Nj$qsyQ2O#$9ds=km3S3U3|uvP2&AN$7jr&z{S34{dA%<b5O!*EnHLPnb5hM&X_)_1r@HPEtd=WN>G7=mMcL6$+mM`BJdF)g5uw-9<axidZw2VRnnFYT(|NZNh~Yj%6KbSgJ`?)qz;k83R9;C?dMUznQFs9#Pzc+}r1|8%|*C-het33N*}{Z1-USb&YF$Me|k77m-i#ry`DDmJn-`P(;uO0@mB2`Ex~!J{#4ITlALj-LRfUQl2pBF0pi|;uuImMo;K`CkzIYEC7ZPz8@TMuh1aC!7E{C{G;;aPOE+ZJ~F|ECk-R%Db3LZ4SJoRQitP#%aB)a8v8&r^wQ5qQXKHYZR|AnvWP$6kB}1_hnWlEjR$vv;KZ{#CQPx{R%RPHh_8T7MZ*Q;*+BGsX}G~MDN%;}HGjrn@%$PkEd~%xiM9Ai<a`9}Y5^Lw1iZxHGlVNf?9*%#SvdBsFc|~JRVf~OI%TrIco)fTHdoamNNhH%n+=c`&QT8pBs+2Ab{JfhG#F7yZEJCqp@&rI>EJeD+FTjZo}<sGTI{uMOL+!30{TOz-((_lr7ga>q)c$%%krF$d}F5)5sl?5kpmT}zAJ1LhJ)@$yD`8CSzDpiQ*7bw=k_InjT#egy88tpD%&5q1iy+^i?3g@0l<CGRiF~N*6_rwfaP^uZlT^Uz;T6M8i266+5QL5GXa0bMbXIREHgKY{7K{kROA!Ip~k?nrjcnyT~O|{x5Bs^Lhe3XiA0s%d@t&e166Cxu5PnMN55#7LkmiQZ@&F^93o%mXr{=5(C5j*QD?~|mzloJfL9Jeq%NF}bmhHDK}z=950q?%K2GOxVqb&uaM0hfjV`<eR56|fb-k6Ao{8TV6L48}1AC!ubWx>15*JNPDjd9o=~<J+{3UI|{F6EX)KX<}fg3T2XM07!qu?)yW-X}?2Hr|hpVf$j6s~U=#GD;MZI`Ke;(=7z+aj_X&2^H3V#SPWriq207=M4^`K)xR@3S@Quj)()Q~;C#p@s$%kt0{PXVO65U6B*+fdC!Bps~|sO$Q<#QRQ{G(s9JQUMjA|jyDQ4#Z{)QMS)SK)hY2Ibkd?ZciS-h=1AX^;_nEy9JHxjUy4FNd>|FyTQLHQtFB9q7Jl2X{2^m|tfqx8++)g5OcDy2e3<!n!ul}1`$fsV7KM12LUy7DTosvNGZx>%!|=+kz7xl~7&XFJi)3qQN46Px1Zs><8)NKQVQ<le@6&Ti*?`{MNY|cI^aLcK2&MNQR5_i=_@q4zXDGS>uI7k8di26~o6Ud#6o*f)cbA5G4%(l@t(qGN82r^9;KI|XB0I5XbABrbG+!ME0n0KCQ#1=!S{lX)C}I|J&U=sq0&Eo!NEMRdYviT^4Xx>bQWrz-StKST-q8{LazI)7ziM0~m%jin=o!HLkI_}2m9uc!b+r`pEzl}$?>-9|i7dDYn_UAJ=moLWijKQHp5Fq(V8~#4)<a=g`6c9d{9q%cSl%o9inI;!-6!~V(n(Ugk$UgH>~DCwm_OXEDS;5aVq&GOufC0E9MVJEdGM|k|Iw=u?%%+6ft{>WjIY=1=5+oFpjAXO)f>>P%3B`#sxRVTyvp41rB6=NcltC2CQQl8me*ma0kJr?he;g)R60Tw92ZSpKIg-e+s8UX&ZG*2<htqH;Jdyz6&msK<fT9HcUR1EG0ug?D%{ZS`e-B$*UEar77JeXIG$j-W6ko=cP`&?OSwli@<s}cJVC+wTrD31wY!Qd)uyMvu)&LNzrzFT+4%i#W(UJ5eGhEste<&h8Lr!tjkqx}vz>UuN61jH_=Dptke~SXkf6u<>ij3Bra-C|^nrA&<}md%1vd^|I&(#A85+8Z%Ypyw9&leTgjT}soOUD<0DQ;rT1zN|`}Z#2361s!Vq`;x^-HqF_g~<$@<$DN`}Jcg^{~foXGG5#i3Jd$J~Su2@FFUk6s;j|92lq%?5Y$c9Lw(xr3`C<Ja-Q<B6(e-SfF0Pi|d6)Mv#Xw8W<F<M?}OROxSG!pBzE~7v}BBteXP=+L`H>SHx{gm$%Z4QE4-qhw-8-`*#?RHi<4gEN9`Vo(dX?oMpm+45^X{hz>C?P+OUt1##Vm(t3wXxRsV~RqNcQ;CXD#UHMkL+u4`VkCZp8yCBh%#`BnYO?jpW52iLZ3hcvcsv{MklSq0rGM=Iuu6k%?MM<w^e6<ouDp+~f{7~>chT;=KjE0myLwopZUWmUgm#_2UWj2eZR>plm*K~`UV*eizWlO}g$7r2l+KNSjl`WT0zX9|B%q8{iVlS9>Eq_ChZyO!MTj)E)!I8J1NvFYtm;s;9@~l<|`rD>(A9rG}%!mvEDVwax`C2mpay{>ZQ)b|;hz&QUz?YX~Rz>s*{)PbU6QbEo_H@Wb&+5Yu6`NhSJCx!<MwrsGC#?{GdvJ>NdW{1$EHe-JfchzC-r>Nx1LqKGv{?@qxug4`-=TC`xhWTB{}d5MXxn8bYZce65V1eQ<>zliU<M1dkexj&T}xh>pP;uc2X0R8<ys$AvjdYM+je+#I^Ojn7^aQ^-OjLk>t9j}C9td?fP(x{2pq_(v=i*^Jgv+3ebYp;7mUBFg#!@|rvT0WS(xC>QHV@_L}VIW;G%{)s0pwpG7)e$3mJ?EU(#zI@6G{4OBY)x+`xs?OonYQB++yT%b-dZCe1O9#r;r?ygy}~$u6<f${2GA27Sm0=n6pzPxuB|ly9*JKC-O5Yd0;!XW?{zFU_0^gAL4bj}}GoXIaU|73dX8It<<AFtQjRtmpC?-&(6Y5XBHnqKD`s4baS2Bg&CE+CM=<FmF&Pg^408YXI_Eq0MJ(XL_v0uz<^E@PC0Mg&2*cDOElCipXZgtV85#0k(l8mMEloO37GNhE8>E5&@SZ<cG1rY^JxzTL|Y%AZ1T7Jgt-k?}bFN<~<7ocTu*d$4|&qrG$T_Tamiu5@w&AaORiCba9$?`KE#Gq;KmherVMhQL>TOGTI~|G7(tUtR?WTlV|18IIJwq6wz;Qe`6374j`Wh0-13piGPh5pRX*W1b|N9-`O;>pC~sLic2h1uMM-p1W}ma=(LN|{s4M-5ISaAEl>)6TAAdi<@n*HcTu<gauSiy)Bj`W)l$#iwouM(J(me_W0rQQ(u$!s4Iqn+ODIBy=eyk??Z<YpNwGdgom~YSz1tf+-KBCinipcGK6o25+%Uq6-|bQc0~Ee%6AI!|Wr60mSKiGAyg(8B!aDy@X}FK!*oYqziv&<t{tq@*H*Yut;|<#ag4_1C7=pcq3^1f<DcT0`TLPHP>?eW9P6Ck*Os5cfGAhN-1`)*WBK!cMP>KhhV<N<z3ucE|Ly6e3lh@Tk=96w|1Kgg6S#=C2o;pE57<lawj!W}_io|rjQ>axB?Qa(p8@e4zzV7f+L6E%7860I5dV8Ul9VCgmLX=jfacGW-M|9v>|EdSWzpC~d#WELi<<dSxV?up@D8vu3HQy#R@7pzi%EN6Y9^fCP2K18!wrU6qN7(GBh_O4~xP0|d=7BF(zaV?7zheo$T7GXIRO#`;N#ZJhivgot{f|@ri8cw;T58tp#C4}3C`2YASLFxkl7l++%4F#gte@M0%6d(5V=zrL8Zf=MVq)kd2&($<jT<d^Cdr=0?j;NWpNb^r+)mEDsX!{;AIF3Ogm^v%qpl+m1g`{5)4J{})<iH6cM2UK#e1<=kLy&a6+Ga{l<3OOw-+MduJMvAdKU;jr4k~{)s02tvhI*;M#3TCO7RD<1JE8Es%JUx4rgJ)#wnw%a(x4!dtlq@J~05|f*TmCLRN!nB62px0vQi$@X`VG03m-1*=(33cC$4UX?P4{gQ757Ub)x)gW-?BNcmEiZv*2&dBP$i*aUmliZGRk+O&e`XxjW>%mGrkjnSSd7+kCt!II6*Gyj?0V4O9SGfzvA4*cA`quC8{9J50bV3PugH4N!uE$lNKW(YtpmX3|B7t53D+YS)rqbA{7?G?fTI!JB7qfoI&vu!>q0%0@b0D>kf#A35>fFxEeQA(pIA@dAgaTaJHr&B1PYj@~pQx?1Jngvzfzr}h^e*AShE_ka1Z?%0?{J#Ho98`vn+d=U$xn>HDMrzXvHBU3}Awv{qW+V<mRvQ%t(JQ${7L$BBm479-!Pvz%kc+FI9oAhP02U<0^7ZlooCa%~#|EZdy1`gn<o1rL`;+4}ZK>o>_N3u;J8AYLs(UdL4Uj}NA2I?Si84UC7(!9!X&{4BTa4jcMoY99t}X|EDTjk=f~7vrc-mS?C%|4Y!1?jy3L<~R^&m%Gcje{GwUZyXL`YJ#@|OUK17!yzm&4Lksu(mU*+3#)z!^7Fis&k}SF|U@Oy`yjc<K(puC>5!fD-y{seS+*@td^6%oV3nd3HGltpK!NqWTpvO~);q*ISlcK_{sKv@0Y@^uOi;`u4+@b&}08IA{ae5C^GYr|l}ajxz?xso$mgaN7PD4shV%aUw%%+ffb)Bht=Wr(H&x4ht7^<TD8gl0j&zh82O7@~`rgkK}7#Q<@*)5V;zG#Amd8d(~cs@~mmk*=S4?H@Kab%3L`ZLPS}6S(rLt!JoDW4pM)Qc3y!j>gG=XhzeN@I$Lzv9&|vs;p5!j!qCecZ3xevps86fy6KQmjZF5!wZwEH9+B@mf|Gq;&29+pJ6?Ayc@5dA>FRe#X^|T9-S$+hE9CHs0#~}xOy}#%OWWI^{6GdH;B#PEzIFBrNC{CNZ@2WqPxBJ2AB2QoToP&4nX|`RzgO~%^XmRM1a^=`z+(JqPN_}cJ{J=w($qz(z&&m+P_S~}P~vBJ3foiHX7YewP!quG0fyb^6J?OBl{5{@$`{tJqfV9X^;!$2!rt7>YGc_Fz^MW=Q-b&C5_(r|P_XLYeWA3^|0RZDWKH@Sg#f47LFDOkP~^t+2-KoOblO{2q(O=_DWw<~)wGtp1<#~ZoYO#U2f+vUm)2CW4UZyd;*`LxWP;*&6chNlSyj@GWiB(y{qIlK%IW=3ucaI~i~*i!|0NpAGsQ6~U))_mU#e+oW)ulNVzV4I{d#FJMH4MbZ4k$;YiE%aOC+~_JML-clWr~%M&wJY02vkl>OG3l$~-c9r?rm`a>Ar{8jJHjeL&N~u<KYt%O9m{mqr^I#v&o$Tcj1)X4{q<ycIcq>BM<YIb`D#<{VEgr8!Z);GBNHIG`4ot+Q8VF^>qULbu)0&A#^e_hwes2{)6yke_-&&r(|W$n&|K`4C;)sB^<yTC(imVn1#fLok?<5i%DDqmj@aOeSaB_5breIWko4`j3f!vss9=`aykQ8a?r7O=Pnx2n#qg6Pp#Pffw8y_&9HV1S@i+e?bA0%9xP@XyoJ{oBT2t0Z}SZzg~P0MmS|05-_Z#-&e>DWLY5?lUL37%=U~>-9~kY2JM=zGk{RVPkl6wRgic9f$Pk6mpyEC6%YvIsn2mJHXM4R8x?_J1)ep#DuaOaachmCeu!|Bm>O8UKjf_^r66w3lu3<nu$aDWJO0F+%S`Aqmp=y>__;`+?dLlUw#I_&dnf!HzaBJ@(Jg>3*gI%)^dMjQ4J8M>(B(`007YimZk!PTkWd;!(!jL~09ow+3{|%7h7~`NO9g(DDP#2iY!twgMZo+_@h!kD6tF3b8ib(Cf5GHTgF=QxMtRJ7Q6OK+X%z4-?W{|<Gg5MB8rt=N!Uf-q5~T4@*hY};`V%6;4h-(ns^Rv7n90=#=I1`hx~Ea`ej)BJYXgfPR1(rfvgQ51PzTs4uMWt6pxPVhK5YynvkGhiD?v{`lJ!RCBthFfADyR47SYNEl<Q`weMFSKa!IU0DYeT1^_VX&m>c!>rnr-pZ3O{g4j}#fBj^pnJu1ld{LM&<Ng@0`6ZZK`lLy3&=IU8)bQ;F~!Wj=84#XZeX@CMK7A2RWv#DWG2|uyC4g`ESReRxJ<xVPcZhFgpZ~`PtP18Y79SF#KVom5$_3&J_!z($_j+Tii8UO#ywakh5usy>KNdwb_hUu7+0OdVO3uaqsJW9D4mn>m6aW#dWI6AAGks=bJb$Y!1Jl{5X01mQ<Ic<wobg@wI4cY%_?usAPA+Gs?y;roS26b%1lFVm#uL&|_cx=d}3(6m9)b5$n%y|j7FdwR%rfII8+YQ5vDam<qVLPFW%f>pZsN3JPK`tM-c^~x#kQXY3KK8jn^Cy%Ejd%Qkmi+?_2ZC2*G-=-Le4Y~+xo_gKE{%H*V6y^V#|QiIh^&QnJMMZ(4yqO65;S0x`Gq`lB{iUhvV!(-Ix-ks?2jElAD=~gjqUOxdx&$qLY0U%gYJ)_TMM^q?0eZ9?*s;T75%;=L?iLQXXSUn(g<~7R5e-LLXZ4ynQPE5$uSwplePH@qhm0cGK*~Aq?v_eEMZ@e?2M6|B^)y+V7lV5;ZHp?Yniivr6UmiW3;9F<PPJ=@g#h>fp?Z-+u$#bp?8U)KtLSfrtFUo8=ag9gN{2;Jf!#01jac08fV^Xib`K2cN6%U*M%_Cxi)~dvimad{7(^}ZY@&D4f4XVStx<;11^DZx!dA0ks_rvjct*TjrnZ+sNc~l!Qb~sV65@dl2z2!-PUu25^vl;sqfJMJP`Q&t6eN+rxIiI;ufE<?}yZ$7+Pj3H}Hb-^rPAj3N7^`3#363)mD53n#_a>JNP@``jD>cd9{7mbBwDo;4Eac#VerMPo^O!g)vN9^9r)%2#(@5z{|#tf)L5BCyl}6c-rE7f_??an140$DMPHM<RbO~1($}l%#xns)BzHIh1SDizc#0V@Vn_!))Fg{02z(-!F3S^ix15MB)wcDQ!Efa?l-fc2(}wl6=E|pI&>O@Egptn;=hWB1FV%KTn$;TGBlc7I@i)U>DFSAZ(o`vhbf?|F90wZ4@HX*rg<CE4E0%U1=t*4-F3~k<G*vme_sYPMll4cwd)JEVxb_fV8=R2DX$8ZNq}^<+l_{4gT%M5)~hOqYE(*W)&m`b0Q<I(kcAZWi9qm(;v~?;Cj=A0BUbspUDgaI^*7Y1i3lN)ylpXUd&CO8Ey~p{x!>CHjxG9H8EHTKt9ul!v`&A1DyBgfx%I_?mHa{rRuvSN@(hWK@2_)Qv1&v)wjZORB3`jt2Up=Z@EmyIvc&EJaSP7yP`LXJZ6PLYywRV!!|FLRIsbJ4xYV+7N&qa}BNA-X#TLwN>@@cQ&+L&hc0|W)vQuv!(}zQ>)9vcelS#gR2l`>e?Aa-suPTEK@v;@D`IuQYxG|Z378fAK&mXt~$F0{E(I<c*NY;gWbGCo4?Q-De&wzZ=(wjlIt&w3X8mzNSirufRnNl{dd|E88kCyYu1XDnioCziM_Z>gWJbb9#VmrB~jK63cY64}YUg8NPZF=&iI(TWghN1b}KEMMdwzEQ)?;Wc3wc8Mf?g4hsy;&uWzL0(=z6O-MKm5x!cX`eY0MTxlh~mm2GMnUR6l;L$$GALW?Q<(^FAIU|hrOaEX0PWZxuLQ~%F@c__U$!Pw&8sQVyN7pk}Lj|0&1kCDSOTL{<7O>KeiO^B`?SH^mA||s^t+ff1v)lk#XamD~!Kjf3uUC(X+1~UCI#kxM`NY6^_6JmEzFlsE=3YMob<Jw;}2#be98X31x?!5yEn|7S%}JtvlF3+#&RgrKiVj4*M{T;y`KrA<+@KhgXiQaY(q5stbZckwD@soe%{K5p6hF;8PrKno4NXv11Ox{zOn6maH%2-j<rZRbNwBZRk{U-AZ!0DoW^Wl!$ogKk<GIxCEj{4-lnjXg`lLSJZ!!CU?j;?FQ-tbR)LVO^H}%P>il`MKiK2`O=mUK)be;*-IIRr-H_XZ}D#V+&UEmu0R|vLrQTUXgp{gX3)4V`Z}N#$xc&5c+!gpPOu4ep&cZW{$$$=8t6Ozp;~B=TAisX%Kw4Ykf?B7BIf1~-+)^lpfa^isAFDUr&-ukR2T+7f^uy&Kt!%5<*2(Ese{x0pcfUr7IRdy0*x<*)={p=ZpqfpI=PZc^eH2CfJTZW;1AlYsCSUEc`7HcW7O&C>Lk0eJ%8DWW~}qp-5WGMF(B>JODNXC?Xoyv6?LiD#si?<LFgW21|#~-<};KqQ{$%LI=Vf92Sd25sG7n#qY>^OAGO{TCoG1Z9e#nAG*E}0*FT;+RkdF4Ig(;K>z3`6O8R69%-wJ6>=caB^)Z9tdu3I*6@rE;RN?3HB*Td>l1xcEU9*Sv%o$}PFVIDfWyH#f3(;+n(A#l;&+h^tFDr}>aPv#W>gBzi!hy-fZ=gQQ`f1P5aM#&hj9VeQ-hp?;<|iagqfn2&oUHWt6LTtH(&MrcAVPQ<Y&2n%+LKDufbs;`wOKX-bpjJeM#xksynf7UCz7613*}#cCzB*{U)M|azwVl5DgnrM5JndW=u-wd<p7{}>*qjaw#HSahgwk`xr4U?A%p^^#96SWV@Yk+Hij=rvCtP(m=mwie6xv;>HDsyOePfsbE26L;B8JHW?Niak~;@6;l|?q;1@NG0GqXcrh<8e%cRZ^@4>Fyqzu|jpoeN#*u=x;d`ySpUcs7_*3!%+<UL2eEJ#LGaqpRLLxYR30>7EL*timM?K*~bS}$MV?(Am2F{%U_>i$V3tu=Fhb0ITgh6;onS0rz~sVy^nz;mq7V`Web7n^jk8k^voe_46xJ~}Z8lIcOQ$UHLuxI~RnEFsdR*<ey}kr=ocIz+3rnRx{``Vvqa92WVSx4AlEvwj6Hwu-BXKB-%uBeCh-?gaWp>hVyO>=l{-8=QdJoaK{U4C|NqU4X>t>U!W81qv1Bv!pw}NR)WyU@L`_MuMuF|D;kCC=GiI2Fm<q%suj+lpFE5(=6|UOy^!J&M=QlSX`ZOLjur{8MG^SyktXokugZjUIj@sqx{GlM@*eRWxUA+!i&7-PB9jv9s}eBAB+k3Lmd;e{b%;kf6smdTPYZHkh2#01p1blADm4926SoHrC4QKKjU|qiSg+bzk;X`YcxIqrEmTRvGXunBOWFDOp!C~`scd|AQs;6TK3eOuwSFg<m%cgOFxy&dF5Qjn6v4D7=4M-p}oJIgk`~63jqpE5Ei^=2LT^Q2&91eX|IrI7#n7cIwUUEu`{m-{!)Q@b=;0s<yyBQBCEy>&M{g!;N2z1s4<$qbs}is4qd)@5|){iS{nX`$kIwk$IfN(EL9x#W3(wl$1wZG7vL_u>El0X-*fuaHOIssoQ{Np6x;lJ8uJ1{st#bPfvKygdho6G53`$H{UUr&o~*gBLV()@kmm0~X0d>EwQ~7hXnq!``t*tpjJ^X;#DoKJ?3{jrh9KGazpGD!V`EY``064qe+3!7PL>VA{*;#r@7R3T#1ZTkbYtUZLF-@W4+$A}%an5y)#D<Fx8#LV>{q=4Z|B3l>UFlP2Pr@86i>{ftM8z1Jy#t~4dj`=9}sy3=#5qoUM|4<UVaTqjL^1$bs&~YB7)z;p!ngDC&TuwEERUYl*o@)!da-|iW<T9`(N0G<cKLInZDfk1jOLpl=h3lY&`SHS~ZCqu-C?R|6YyB(v~m@gi(zAC4};FMCJPKq4EzIvO~Zv3P2$lf{CwE`Te*CI#S-C5gi#FSnpN5Irw0H{CoYj53W*#%^?RMeWqa)VxI-twgg?TT3SA%7chAs%Q5E1R9KX8jvpq}Cw{tKg9;H<Bn9?7mPq*#ei2ytx2$zsmCvI13()fq#H*-}l=erk+z22fmD2LhPm$euCOqFutDsrryOa_&SUZhXXh?4l_^c!v3t#rW4i4e)+ctLP41a-vmk^gy<e?F<iK2s>qv>w#eeLxqi`L}ge9Nt;Fvta8ZnAf$AQ&I=XR?ebr#K@q9A@dW?I1h<jub?%1Nn;|Ar`0!a=Q@}{K0UotpWH=p0@+MtdNQfvpyHlEXQTXp%76X$@IfDsZ8Z~HLU&U99%g_s1Eq;G{a4sy?1mp`RD$&X2y=Q5jqyIe!WwouqIh@7!&W(WPsq<9LkvwLgDn1QI>NVEb?dcIo>S^u_LsLWOq;gR^1slAz6~owoHY@rEyP)#FcJ5qRAOEAEF|$mY(L3(FSRQe#SU56&&QoJzxmQex;ULk8VXPAv&L(arQDZj#d7!z1Fhx7-aoyjM)10>BTOa%+jznGxo;MDe4XWpOsp-dofL~?7b?2rWxZ{ds|&Y4G#vS_qDlZb>{Wax3L)((8i@qhZC9ZKfy~C!&3sd_N+BaUn^_auk2l$070Y02zsO`7z;274$dpLI4cbjS#7aGKQ7^-<RpigWah6Ya?i_ss+LzPVCilLfl7G<YZU%W(h3#am_7I*uWETWTT$GtZ$0HgD755p-CP9Xwr+)ru9F*ngoF9iB=OF6$oW)sSp!JAyV08fIuwqPq1~`sarfuXNQ=0;Pp$^>Zm3@Pc=vyfLPYSs^{Hr8%V!N+QC+pjYvYV+uEd0#dXnufvDZ+gl{!>w@e)~`d1-^RfSbF>Nw^&k%eqiy?mzy=hHCVBiK^WAL{->|imHqNgEooA8Cgc${5|yMFpzUw-u$Sy?J89OzGuEKQ7{MTn<uK?i-y?mmG5SWn@3J%JK@1a7@q3grOwg9oS@l9JetJ(v|bOF!&t9d<QD}yxh`_5dsEW~owXzBxuRyJ%s%Y*L7oyd4oSEHd4#3}(!G>F@E7db11X27i_fq${0-3x*jerGmf?0hCv`<cLd7%uIpSV3{8HQFnqkWIl1{4<Y87QxK<kir{><?)*%Q#>NbJ>lf7J)dxKo%^gs{wWur%m;t2d(xdyz(c<2O&&%zB&Zw{r$nl6fSrNT808yR{%!Y_5V8Z@xN+D9c8+V1Y5|hsGg7%Vl0WDYS$%Ia`L#aw%#Zm<U48T@+)Z4;uJuPCAJ6jDxxMnVztwi+oW!n?#n%ku)(`8)m<bj8kiJy}LQ|n_Iyys5AjAAFyAVxu@;2i14nz=!7yp{VrBAsCu!_BV*^}qh;H_7!H}!@UUQWN5wY)c`hUxc0j7ladYa8Ye_&sWrKa#^N-+@m<-@|E4pz`noWbA&I1gbk?9`f8D@oSK6|G$IrzFMJ;cz^6w7VCmxHA^?UoEW-?)T{IjwY$#(67V5Sz6nI!yG8f&ER9bYd!aq{^QBcEn^oCb*k2)%w5eE<avy@H$dSv2Z4Y+b(pvk&gHgJ|KAU7yn}!2qmX|2ja^j`35V=7{a#-s=bsaz&R%@VRH(yY(#^9;C7(f8bg0;0BUQ{!ZjHfu7%wZmAhRhNjxYqU<E{10464FD<D^L1XHV6sEOo_fic`)g%kf1$-%>#ywO@CgosG8A|k@k`U`1*0V+!bRsdB1XaJsneC?cf>WCr~B`#(+fBK<z;(Bg2Jlwv!=BAO!?$4Uoyg4gte{b%*=IuN~^ek%L;SI4}KC>(PFF)ow|MTUs|F$3gvq_|l?cLnMs+hn8f>KNYs@hicv2nphjrG4BvQ+kT#$?T_xWMpld5DYcuh(p}%6Z@V`PIRPZ<`r=ulpLMj=OF3sr1I4$4xc-ectnH&Q?W=TP|+vqf@)Bx~tk8QCqt|#VQQ|xjPBYSWbcDqH#$zY?=Tjim|Owj+~H}1w@R5Fi>MCs||&&{xD+@&Fbr8trhzCgM3{9!T}p!AkeiRy(;dJR{t!&fmmm?s<(On@!nxRK}$yJfMMZ-_p|vP9X%BH+9LLy1|t&cW3@K6erb|-Urm@+p9Z>KGLf+tm@<wo47$psjtNT&BUbxTOmh^Ql$2XyEN2E&ZE(2Y#KR)Qi8?(t(rU@d07H-*5Db_>@)H?pVxh~gdyw*a4hjF87SQJz&oY}Biv+|=tRf5oqmHi$gQu)wwQgplpdd*)QWyxrAz_$CITSL+fG6#}$Bf=wWl=LV;o+O|X?Bq(er+DYohvC}SxgX|@jK)MMKn3NH777=O@iMb9)?lLhmN5cukKgT+kKn7E7T1G_pQ7|KA0s6_MRSvNn54F3M`#s#ScGZz%5%-ZV-PVm};Gs+SI%&gT*q|6?UatY@$w*qGNv2dB?k1PPPBo8Md5|WDy5oXS1`h1|O}8Qltc*waV@E#3-qe=jCV}z7a06z-giJp@i>JA@K|DoOm#rH#>05#tlJxkf<sfs8b4CYfH|%ON}YwFJ*@60*NiBX>XWqT*p)}bDf7q7kEB(KU9u?iR+WB;F9LPtIP1U$LDhmB=unbz7+EN>N>>3Z+F5qmlgwAn||>->Ig=qQrlPEoMfnIBBrV__d6Vc6+#j;!33EqFcF43JA7s$;tu=KvxVQQ-^X@g-bBC={yI}ztMW05OnDQqB?OeD)rP{y*ol;Of9N-5ri?7#)!UAgICbI32tv1JlSG$rDd$T@sU?eX;DCH<5-7SstipEZW9wrSE3ko5C9jN-b`=kA`_4hG>d5j!jU3csceZiIyB`D$!Mg%-0%**`qmil;xuJA9fF^N6xR51UvQT=!`7@k>lu&Lu?-)qK7SCuM*H)~|q4I=tg9L--H3yy^9lJ>lp!+za9r7~ETQqaUkvkh<++O9Z%ZxSuI>?|oW5$&m1*NT0uovO%1u&`nUluw}8dB)KwdcmqWV*1Wix9)WCfSlx7iWG%nPs&Y<^4Kw68rox3Z#-Em2@H}PPW{jEZ2b(-ko)wMf?49Bet&`K7?>f5p#bm?nDczfa;WFI!e^>fzmH&5=#ri8tUiLrC(v_B5Pw+m$%v&lWeYyOA}VCDhZ;XLWupWoE%Mh={pzV-i?G+8J`7Mec8)khbNyLzr4oYLpsW%q2!YPZl@`T1JRKvE$){_U_3qiPqDswl#p&=pYy5^)URHLCA~)6$rwz;3OeoLBnH5C_|wU*cL}1sV$%daH%bty&I1}NNoL8CLG}+B0Fn-A%b9dNr<3M@KR*xyrQ^eUkxu&m2`!WtL!KKRD%zyjU9*0eD{OBnnC<R5$kb!4j<Uh19n0JvtVz#>!L(#duN1op;&)QOI~@yJGQ8Jg2_OZ+3_RxCRfCf7wFyDRoHX~4VuER3_z|Sm#1!NT>2mtff-ecMLTIr$8?I+4UdE^4*QNaT3JNy{CV@iuAQmnxX59LETM6YLdrU=6Ik?mFEQa>tdA}2Kh)YY@cso(7yn)BiZ(BQ^`10kYs#~B7dJ{9@hAt`LA|IjTxGYgf1F-Q*nLuLQ8bkWWBXKVW(O94qqXh;6<?jJ5JO(rshYpQ%Ksqjm<EWheY4kHtN*RxZ4+Cq`VeQU5ivb9Y+65Bouud0{vkQ{Jcc%(%1ro|-Zo65C78mPrBk7dcS;Ufm#?CbA2z4g?g7Vs|+ZLi-kU1UBEd$+yQ=G=fzN`-}0B-i`B`Z~_CNIsMB9_A~hEr^;@!NDzGSfV0v_mj0<tH{&e%fWzViMtS7`byq+Uv3;DU89x6Y3n`fu^*l^0}nq!dnprvpB!iKk!zXe;zSU6tou7mG)@4caQ{;UIR(CNpKfe3HA~^YV5e&YXpZ%bS*v%)O0n9{inC`Qa#`rV4()wZXz0?!VsonjzP^-<{nT&<2lg@NRe~3?cL)JPeF9s%%Fwmi%Yo~k}x2@bM08ed9MX0!rVYp!~z|TnkN@BhUp3%4l4s4lEN`>?Ms#n=s6)MSYf6nYoo<1fS#>os(<u_$r{HGVH+V%de4%qz2bJM2ZVR{L^HW-O32c=7LGAm&~lZIW8Shp?MylK#XZ-9<;nU+<+1J-+_{)FvW_N9vd|!lq}!F*mB7*gbP&Gjga~Qj@Z}1l5za$HE++ZGq3b`&_93jBDzXt_B#eM?&ex2Q6yYoLQ(0pKG$)IImue4J7bsPh5>~OSeax4XOPcQe(v}l;DXT<_B@qeR;c8!n)+1*)J)mC|MazkQPn5_WUvU#7vs(ElC4gHmxDK$;-nVYT3Tzahr+Jsw8bJ%BbxnPpra@DBf=mJ(IzC~Vq&{M)jY>t-dH&k~<b0uFE9KMt+c{KI5-LP!<dK#IJj{(Ge=5Elk5Qu9u|rbQ*ZI1;K7ecVidsYSZ5A@f4*j!rmR<C6SHP6qn>uP>fk5dHfi%7LR!TAdCdlls1Wr~VK&XO;PC9{|GcAFU7Y76ktVlz%tPt>jCVmIK$<N0}D*_J0g^w9^Rkas_aAg5&9L*jGwHr}~qA4u3%L>g>u^|UHEdqK0p9Rvr?LRRBxF`gCl*GWvBeZ5awX~e-J8mI{_?jxB=tO{8pXs9?0~`~@)EeN4@i9BV;y_lMX9h3iNAm&Y22(6QEPoD9hM>C?->u*g575F|MwI!=uDt-E8<Rj2(g_C<D6MyfsdWv`Z;?aig73IYi5~v+z^ktN$AY6@KW76rrZI4jyNqC~iQk-G7v*V24Q*;}uAtBHrjUh<WrEqj15c2yc}GW`%>*adq4e`6zbd{UP+F&@#zyjUnTzj7p}HzWpl^*M%xW`RCHZ!;z(_e-O@vz<W5GQywqOGfZ3Fj}SZp^B!6X4qpMpRbN7jIH<cF0K@o}j+IfjY}D{=GPWMCLD5o1o)A(OeqTv@}K<scr|Z~z;mCRgV|>;w|7)`rEyb7S0^=IjCjPZ)Z=&#KXwwZUDI8)h*#4m;L(yl#VyfBQ2$Peb27&dAkJE2C>_3;1pE{kwD#AqXA`BCzPeC(cli%*j)c2?rfyc;Y_U>8C1YLLGFXm!*v4+6o|KqJ3H5fPdF%-JYuZ*UMdOVTLfCNWir}IufAn7m*XVPSf*6H1t?4q1Cu3RCl1&98#(gQILy8Gks9el0S53V9k3#E|D|q?3hU67VXGHXdSJV?W&9il5u=Hnpri;OpYc=TA64Hz~QT*`G=WV5jwkxccZ{O@kR4!;X_)Ikf1ofv(R%K<WLq$vgd2WzyTiKhg!JfYtYgPkxQ__U(u}K)C7zFCzR0xD$ztHKJbdD+O$X(ha=R|Yr2gu*`2!DDcH8Hitiowj~T7^QLZV^i*v2z8P*5oDVJ9E=HzdZ2xSfs8h8d?1|9-o0!ac(0*~@YPa^FSS~_r?r~COwTygpsEA~`S0fIkKK$&ho_5a-#ICk~-xD{|B2)9LH>ex%Bo%8`?#5547A&l;zBJlLK5p1W^EJCfreqesdE<$Zajv0!tpGvkQ6h^AmZAox0Ii=+QgWZhQ^qVzf&s7dfqt%r=<oo}D^kVsWIb%E6)tO~@JLU{x{A$XG;bTU^u%QzpRU?cPe?uaXxGCMC3QzY*9k_3V(idpA7FVCM{Vg<3R5^RXO)#*Us;U7Q7<f)JWQ$^5sEUe;4d<e;o^hs>&_by>u51V)y(nHcTh;^!P#hqWO74{obRwa*N)0k`h)Cdr<hsPAoYCjh94bVE(_un9${QV0DovCd3mej*9V8MWxez*$v}L45Z+7k3G@S{{;)_Jl8X`windc&jUV~kvbK!&kZiA$;@y<P$zVr?tOiVziP$|8sHJZwwSmU8)s`@vbN}`P`DiszKjm9nb2=7FdFd^2^3*i7kfsnw=l(T44i7o0`^ftH?tPMSOdwMeyh-i{;e$@A-n`)Ej^!Tm8vhe%qPcEsK6|4Fh9~NyYeZN!H9ZH7Kq}$UT)(~}wB^8na{KsfSwKkxlFoFLRPapRcDiU76nfvPheZ|bLD!nVYh|tEMqEgYIQ{~^Yxoz7lo<osX$RI$Yai}b)*xFcZD88jaj~f(PFzl2!G#r=?z3EHO<EfZVnDIp)JBr=JQu?o8RV+a7G?~!gfwLg0t}1hVKGp!A36*c~Afh9a2@Vom!YADZ>h9BjZyAaoST7;+-vIh5(*PS<Vg-?cz6sRCLu3fS>!cE{)H;liJ>x1d>!xQ9!rxtb5DID&Eaj!uLED7J8XW??qnWU`j1^8GM00PbwKi#FIxR(~bSks!)0a1U-r4C~E)+(OTC}wOr$HBn5hCnW(uhN9|1XZgxHfH+^tx<IIo`Hz>AYHOIKP{tGvwQmFO5{|Oy<VSY)dw>(W}TKDg<GO)9Ludlx`AZD*r(?`@I$y_I8bo579=T=2d%fTF~%jv)NP-Cu7L=ls6O#L3m;Rh_N%Fk>L(8{mkarwYwfuupjgtOjW(9_9{@0L7i%|sj;(RD5iqcwpkC``J;|Z=n;bndgw!aaA1gq)Pm_&33YP%d#H)V#3MhXBveK-fH#dsojV~dHLdp}A|NIxkVsENKyc^>5EBJJSO9TgsuF5YLT$<#uO>Gpt=>pwt#)eiTB^|)uhqPI)HE$p3T*=j2M{Q=ezj^f7_Hw(tF3-5bSovLvU;V^WwnxC=^C6@PU`l$Ppi=j>vU+ZHnpp{oOQw*XRTUv8L4LPl%lQL8uBNuAmViODDD&%ImlNck%u3o^A{B=&+`_~^C<Wh7%hQt&=Zq~2#V6E3}@WE_eqTYL}@UBKoSMR>w|olbZTuMz9$nkG8ZC<B=jmS4BLPKTXc;^6>R9FgbYKY^jg_@MpitNX_E%2rMF$y=yyu{T(%age5HxQsM9dkoRdu7;rOrTTwJ=_MjSvuCM5bn0TH@E1jK+^Y0u}hccjuCLZTFb!GwvkS(atBWtBb`^F~#TI!I?2Z@tNS1mlaeQu*SIec3K2HR%#z?lt<tA~UixI{czo;EzBZ{o*bcmx~`=nzNonMwA)YZY#pZhE5@4l|M@@<?q6#Ox>e?%Os8%1c4wgEQZxNK1v-kE`;tKt>)5FszI(E#FpqH4Z4n4hhD$Tmvu8w*C3T=Z)^Zi*)Wy5M|~ZX!g{f${}$}C0zG_OSZp#^cg`{RU$wQiP1GaSRL%y6^I?|KS8_1TFg8?C?4O2OyJJ4>V8^hnyfFQujfsST!D3(7v4_)a=}u#)r1wScLo6$%6Km~Z7|D|XYnHLuM(D}lOqpGQ-7)MtnK=}4ED5$e8JcRo;FxtkC>Gu{cl)HziP#cVETVW=Tj`i$kLgP7eNCNWQ#u$JB=nEs&*}z!mDI(9fGiIY4-URRRfmM}m@T650KqsD{bOS0YY;(5B#Li%A`_oXZLz_JjF+)E8(wCGUPq3B!Svnc#41X+oyl0Vf(>W)<@iiw-&JG7V<U3vU~X^Dps;!XDi-Qrh(e7jh`|cZ9LCf-u3s=xP{0a|qCn9UHYiA&4{H;HVObwhb4v?xB(g>^bJC7@R1rB+rtvOhnat(?lA!~;x-jGLjHFPu$uc&W=bl+LF$#lK+6^`7XJ}3@lbStdH)hqPTg>B)u*UyTMaVQUFk)27sX>Ve)+f!WF{4-ZjVncmIL+alLjN0_2Qibd(B-mChpsFGvkAE-ZLN<@vxWt!Aa8NhJO+xL*N16qG@52HSU8}V00aE)v6#8+EjAf%o@+jgyDY6JR2>R3<{ViZIm_tZ0|=_&1c5G$J^qs@7xpVYJT}8=(PWqT77bU7(i1-C0)u@Hg*I9ir8BM@Lo<fV#j@C0kAVj>hSd#YWXoq6O=PCz%X;(}HH=2h+^{_sOa@9lo@ZGdd0rS8ba008uyFYrv=_j$L`5~gF+1QfzhVkbHaiRQ`_^&eS*w1a!iKlP`Jex=)t1dz00$zdAaJ~kOAzBk;?X~2c8Rq4(w1eqyeES8WVkRUdJtG!WZ^*wQ_{%TTDQsO-mEPfQBA>0_HC<Kdz)&i=KobJanWsg{NGrf3|6;At=H$*^;C7Cy6`M~_FMmjQmON%zHk>zZeLu$*FJhFo;|@(@1r8u)yy1sL3-uXD9CXf=*)>57kqtDjxu9wU2mDzG&|M6nPW!ERo`5}S^z1DhmSmqV^J+>>GwqNITqE!^06%gxeKIRoWo`DB5n6YkM=wnFA+_j!JkZvAjn%h1#n($;ExrLA|+vhtQ;a)M0BVoM2PSLFb=N)J2zDd9a+rpOr&Q_G^k))Nvd>zRR1sqYmUp#28`e5JMMKp)#cet>@5G3<8Z9aH;^bm9E$IRD%9bvf#K!`jPqI6r0V%m^aK_?$i#!Zw{0DY@fZ&>O|mnw!%NpV|8k13P=8hK>PZC4l0Y<Np^>FeIwL&jSVxmN868xOojNi&YxRtawaE?>#-A%@5ez7<Os8u|wX0)gDdv}c+~-3trIDeu6>3}~g>-4H0e(I`A-k<&<`<<_!mF>SbU9md03av;b3gzvICM-R5C@~dSRCe=;C=KV2$IPS#R=nuxG+Uk6w1(uGR`3401Oa7Mw0+3L8A8c70sC964IgUnz(-#v*qjWzy@yhCz0skMMX;_??Uu5xc@A)aG>#+4L9IvsiL1BUp-TQ;93BANME;`NW$NIr=5TeZz6H2fpjvMQVoeH!`c<;)-Zw<X^P}ek=qj3gUMyId{C1j-x!KhSWn~>Cp2r(t71c<>e7aLJvQ6YuHWv%RcOlsb&L8_yDbNUt_^kBAPtF0aYDLI`$k&>T8v9xQKEx%KIB_7J=@fZbnSn;$j3A9oll%`I&bIw3ws(2cjA)S4|Sm$_GuyT8rdq@QBZW&Ylgu)In9h8$C^9D3P=T_kkoqBh#ADqsU2$7W%{Lr!tN|)tKiz@hY=&%rrfiFRqThGT%j4NBc(H)E_+l=$Dddcb*Q^yP=Q$Y0521%3NoD{ujGj+^8X?#cPr0Also=&5lMQ0d4&U1gignoK;X!27(04xuVZUq$r*tL-sE)aTAcsS_uH9L(l{<`gb1D$Ga`ePX_E%-TE_Wz{~pTdzF!`A3o_J+lY~2iaRW%?3u^L}7IY}VM?fZOPbo~XTG4^g9NkXaj<GgAhoLeTnvcd4@5Z9H5m#Q7BXjxehuzGuLi>RS1z4R5t*EGscrzZCt^ka>uuBvc<J@CI-hTHIy%uvsZ4P!VPSOo!+UXajZ&2jMfyr(O=xzL!hA|P+BMfTPxkAQ|8zmJ#{Zhiyi;e4;wd`Ts((Hs97Vd(`MQ6QDHAruEJ_YvLs-zg4wfy&xhyyAzH1{@OdFmqR0&#(BimH2;Icd+9TovwXR}hlwca|3aAstmtTm_|z;a!78fN@-<;of+?NX(9b^k&8fS`zZi<F=Es^8KcEArBv{KFVnJYb2}q;Dbw<gIhjWmYaJfPDTriM3yL+SJCa9tq}3c^8PRDKLCo1e>fL*z>(NmM|C68v89m^0cXKk5bYnx0mZFTr3RV00N=Ifbq+MKb0A)uVBZ`VhJU=gZ>dWlmz}6#mgf8-=^zNhiMe|AtDao;k{!#u#r`Xe%P`MbN&|3NP(oQlwVj5I-E51*N0HuAMf(2DR#?X~UM^^amW!8*0Hw@abjx0B$qbrA8?CWRkPIBFTFp^mMyB`B=J1TpX?9D2Yp=c5skKA|mHp_(xyYXY#)57YE~kJBSX!Fqw3iH1L%zp+UR<drf<JVrEgW`+Dj*C=XzNiFx7>ZsM9P;Nf6>rxD;E{?b`<jQbH;EfvM~`r_6i#KMK;!KRXOLAC0PmcEOR_@M{8VCuCqx-_!4Xx_M%oFB)SqDYg<9~?N~J~yyw$4zp}A_qZBRd7Zm|EM2<Q=-($tR#>=V?AFG6!Ew%S)s1~5fHwRF$yqNn5ELZ_D^Jab8`h%k1N!1+<{&P#K)(ib}DZYUw-en+0^V_Id7FGjG{vDmP$1407HI`DqYFReD&HkIw2_V}C9T3yNSu8P8-HUwQn&PP+GLi7hy#<88muIQsT_3ryidFbz3h7xrw8LuS8-LIs2_Uh8+{Sai+9)YtGZS@sam$D#EQQBNR#a6vroFvAm(6*zy;F&m(aIllL;n#V%2Y12zTf`7KHPvLC@&WW0jqN(lb^B9Cjy`U(Y&nUWn61E9Gq5U=AT;ElH8N}i_$kR_zn6U3cZgJpj3A&iny<GhqT92C~PxX0wQ=+PZ4e-I4SoD#wp&IOF|2KY<!z#>M$E*Z)SrzsMaFp)9ECLkG)c0_q_P{$&^S`P2gT=aN-{`o3`fSX`_m4Env{Z2P7++HTajeR^ni7$ch2kM={gZ5@t(^;?Ojg@8XF2o>`-PJ1V(DfstvgE>r&+5$IV?Uq6&&r%vDm!{8a4Wmq101IV>!Sfc=w&=-9NRUtG<uuUf-W(hGI<it9hQz$zW?pt%hj`K9u8p^sAl96x$0SQi7i9)sIrs)hYQmKe>CrY;^X)7Xb`Ui-PSy}^m_fjNgMC{_0VYn>+S63a5D*6f9SQ>rcB<Fx8j1~H-BeSsx_1jQtZ6cQ@LI>SSQPj|S3qV5KU99!6a63xRZ@UMGSu3ECg!0YOrnulxviX|rY1qu+rCRHFfPYbJ(v#n|=-4>dn7V?Ba~Lm*QLd9fIc4eM4-T|?vc=)%#hD}$o00J;T-9w#9aByrdHt6wnDb}e=5-V?2aYTqN62;I8TGkdJhB;?z#y_Tl1n9yCu^r|bf;7>FWi+}N#=;*_(y=qwqWg@IQJ^HApaw<*SbDO-7!DvC=J_bmY~>v+mARXU6Z$71@z-n2S@r{2xvZPG_sIBQ790*{Uq48zbQ1QKF<Stz2&OKe4f5DN(48#J_-~=>-7WT!Z#rJ8%#$3dmgCj-wmv7)YQ)J6BP=vY-)n9tq0B|I67_!ZzHm-SH&4b>z%5DQo>5jQcr*QAVMLI5m%S9_$;hsFl5R)pygQr8P2=SHTbKId|60;c;iHme`iYpc&^6EGQRyZms0mFfp(L)l_%lcH;1Ed;GQK#fv~(J9hV)^B-w(PG?MKBR8UbPXb5(Tcu;$>Z661q7#su7<qm!s)UtY|qbS>+j;_J*5vX7%NKGG<ZoCoDRM)a+=LjmRs|PT?#3QrcVo8Sm_d6}l-mFr;=(q_9y8VXUesODOxK01R%GXy4I0?ivZMOF8*{!5&nfbw9SfNF&4aV#$K97_Ym|?0$+{IE2`uGjDwJC69yWqcMi^jKzb2gHXD<El<&MgsN+}+Ns7$HoYa(J-?{0gwL+RjALC6IvBXILI{`0X+nmTGD9M5X+mutq-v^sk9M6(SVcmGA{Hrca=V+A%HY#2$ip&E=-6Im+(_`9q8jTDpI&oWIELv8qW|)}pA7@dPn!zi3=ba%)oWCc2yj98f(bk@MFcw<>7wxYd4Wx!}^h->uH|8l6;YeTxD4^|S?1iPL~(fpaq>JCAP^wGsCAVpZw=h*1p&o&0H)j8rr66y%#utU~Y4LNs4b<_cB6=VFBH;g)d$!lbk~nnw31B6Wv;gHZ&E#K6=nW>$sIdjFaIe;>!q!bn3SXoC;FVAY6ScmXLML177y2^PP}gmK*CCU}DCp{8^2kyM{v<KpqdHw_hf6r?H<_L@r+39Uu)!7IMisTN>5>!h)P#Qpm0OoYk(Z;C}ptankPO(IE<ZyNZkkH{xRAbOLhT_HI(IB&c{qAA}`jkS75&{Vd|r2|K6Ry|0g7$cb`D0wvhD!!3whJAlc2`~wlJ)qc)ss$W{1nFsRj-X&}pABVk>uH6V=ag4)@BIQ1#~98hVF=Rf4GvW@a6L2?$H3887C8DX$}|^yv>)NrXo0lU70C6p7SxZp^phQFi<J+*0kJ|>mzF5_KDi2OAr*SB)`ElIT0l{AgX?{lF&0>9t1KwVEoNs4N@U#$cpt%3bu1!mC0la@-c?kMl#MMZ?~6jgDL>bXuc%MzuA)2t3rahGB76$=r`g#VoxwAh2#^8)k|KG{BF-YP2=&9jh*=0RRJGsl!tW*p-mgdvb<|gOeuh8X*b{}gA;Zps+<9*y76G$uT_LqcrgA$+@ypa00`;Q(v_=&QovPi~c##uPCj4kBuwFvj1_Ljk;+j)_Y%G-q)0-`BTXHRuSX0&xz@%+)iEQDLn1wy+h;`LWZL1x7)v7#5?hrkOxmk1fGV`MKAf6Hk65Mx2-rdQNonmFxIfD4o!Y0)|_R=P0tiy#smxIucPddvs_C&u7z)!&`Xl+YWA~J3N2;#Q?`n*LlnT1D+=1cEh4@PE@EGHK8fJ4*dW{h=Iv{h>aA+HKT&X^xZm3iSt5b6@YY0=Pu1YqJaU(&Vq96<Ey{>01ARKqRsAewKym{wS)nghRd-XQ4nPH96?Xkjaf(CTZ<XRR|@J|{<sPG%knTu~G$WT_M=Ao(SwU29H=;dyPR@`bR3S2&@_5ne^%Ipc>yd4fO&e9I)Z8JAuk4h^K8Z}ok%=LqP#zFendI!E=zl(thm!6|j&veEp)ilCvbI(!@&(s*a2Cu1e{PLg~aOT<&fcnpJ#G3bQ)1ZAciP!SBiS52IfZNr40=%$V6er~48LSX9d@RG7SeBTylc=+3wn6rnNl2riX50bEXfl<Kvlz=u}_bn^C?n@Zp-(w|?0qz;<#>mCw4|7ygp`Yewj2emnqf9fWqP&d@W&REXZPe9ohN`VN{<>1p3K8pNPVA$gh*JOKe$&uh<;}ncyuryI$G<i`8D&!!?8Y@}3?E#UOXKb65|Q%=QDOct>8lzvjt<S_eDZR)YTiz{i?Hj@@gMeO0arJQDkW>Y)eSP<$lBC$7#j%&7Lp_I2Jt7usi~MD9*=p{tdg|JG&%_yY{<kZ0RVAK#Zm$`?>Pto&d6L`z)ZyOmH&^gHY^HsF80~HCg(Ac^@_%b5gQ%cB?15G6iLw_R&f<?+yiFhHUz=)7e|g0wvWrk1PlUqvz?9U9wN34fHGogM;oQQO;<we+7Ds(1X;3mcQGiRlvjq5Yr1|*m+i5N6HnZ4lCtp^e9wedUl$SuFB`MFaw3;2r`YZTo<T%Di=Ex4YHf{9qV05mJ`>m-Y|kW^3A}FMpw;CT@+to&+zW6KVBd(4c_=mY>J2mlUlD=KS}VZ8Lz^8cyBvpgMa!efz<ZfNf)J3%oH@fm!2mH}E*y*C2ZT6zO$s8|IidL-u|2`;Bw;BmFzygd;@isT6?S~}q3Xz_iJ}t~zFfYV9E2jEtq|nrwf<m7^WpdKXz{@ZGZu`5vvZ_WlVIg@hEo`yQ8ZlctYJdi96yv1E2-t`Cnbn!xwtA;{Me<d8(X^Lu!WFW`_^7oasdx%prtd^D`#^7>IFB2Ksl&!7bFR(fnJrfiN@K^*;ij4kDU!fkr;GZqS=k4{^vynd;5v!93Rh*c;Z21J!ktxkUza!YiK>oc@jh+73}d@b%tXK2UAjg?qpN23C?lJ05by#10sEy9c<yGbI|Nai$mtPT^Z84%w5To%^DO=TmEtV-0YWLB)-u&2j_8^nTletnSJFq_%5=I#_>j+h4a0C!y?5kaAg3C4w-$#J=bNFGu1hdaZ6=^u7N5xDvfZ>wHE`aeQ2lDqYVo0*d<S_!O{wuZw&<yLwRyS9hzJ7TZ6WuhU%Kg?}()JbXvZ|xUij{Pf8k4Ani?xfqXmWz1WSJw}M6m1+-<L!pDQXo!U4_Zkz^S1OS!}hJ##tr91tM?V+1j(?hN4uriUDc(*2@9I^(;81EpBe3c1iklZ{0hpd?mp5n#@IsH8hF!1EB)r_r^%%=Pi6V>;cP~wz_GVA4UCnbkh<Cy|Dc3t4E7EqjBQY+tn8-QwMBh|fBM*rQDh1+bKW{CLWnAkcjHen$wa|eT(m*Jc(Dhnk4;wi{ro`UtjmZ8uBi!tgv*W(r-$~+S?9LSVBVji_t6@ntrnesBXFCVZ_#mSEQTu`y6UYsOZZ%H>8S|J7aR=p+!v0|YYi(n|2kwfk)g&Fd!Y?tTDaI^rVY#F&M_GQ5=Pc8%<nq2iBvYFqA74JmASv||DvNB?N(tqqYe>I%JC^;8^I;aF1c0U~Us(Q?6K)UVpfh9cEn3Ed3x11iPEp`0@{PKwI7oSj@?&JDm{;TQ&)p^Wk!olH^G~?c*ulV_2kfcPte?{F`)MI-32MqQ2TM@QPRaBTH>B$w@^b)_N-d7m$I4P=$KvyN)t@g1399osWNSfvLmyu$?w-&QBuSDJ!wfKU30P*-1C|<do>v<IYNE+d&uZf&!`D7LVIef>-_;hou3<1cOkh(6`Y_z&&-gc}mTVG>ABS&GYtwvLBr@^JC_*AU%{|$NZ6hjBlz<87V#dfm-`71k#;&}kVR|$aar)D{Wb6fV&0JFuKD*bQEI}>i8o5J(bo}fXkPC6I~nv!uP=wCadQB9Vh0}aY+gtChHuqWg9T#pPslAKhu*|M31E-IUnimcaAZK3HV;A&R`QHfdfy`QQs%XQJTuH98PVFw(~8&w8lT8Fl*K}7*vQ<XPax<RWuh3#y$kXzRk@V~~T$=zAGqAA3_$*sD$C3;hpti0#~W7K$43(j747P`HrH{JFKp*MSuy3y>kP=i&O#RcOL8BJ4OC|iF}kwpIsZ6Ccpy@Qli6<a!H9ew8kof{Ez_5bXu_>HgxFaUVFs&T8sKGTMfsIRb6-qY7?E){!G9>V$E0CxvgAQSMb?9g-y`7Go^uxC{c@5mj2>}&7ba9;3kIPL>s79)9Mn;H96_3z`aY2}bE+n3?&A~p8(CR-?(#LAISpx^6qfZ@|Yr6k~Vt0<&ZJ5$IlayL*rgGo}n0W`96G~`2a>9*ntbXxj$XkQ^=W*3BHep{Bb7S3Aq(>7>SiCHv)wtSyG6QJ~T1`9+OKtO8Cj{9mcICc4o*t|B)cXX~cfn!JXC_2Y{1BWNh0E{+0OsPHRUBiJ-X%%@UG9MKy&azYTaVl@klJVtC$Oq9d?;u4XS)gQ&BFNs6bW+F%LjEj2?gsE0p|yh0fP|$F3MFtN7Cv*B2`zNiHI#2@hN5PK(@!*Hp-+`{Z63;e^xjhsD8D8+$WbcfPvg7S$oSgDBjeUhECHhP84%TF00B?{T7ysFWsz81ePk_&S`n}~S|#90E-mobteP<tWO~MyPO0{zC)ciaBCoDhP18Mr_~}seZKe0~)Dq{`#9S=FVly-*idk;37SeZo6$W4rCa@e;!*h0}snT_nfujB$yhNE|X7A;2;LdmYso(o*D`WBinklSnK}HXExotkM2e4O$m8ZR(E~8|P)`2N=u<Osf_34$v&);<uFim8uro09^Kk^*$U3YOqNOb!OrF?}gGyxGQx7!yJXn*A6%%Gtx4vQ|*GH>jdbvr!X+2cZ9T@!|(iC+yL6l^N6;f|o(DXIzwU0&0_YXs;#fsj*yEbe9h8paYCSq)?mta<>xUzi8{#bF4qK(Z5+jf4h5vVST48X=={wlSx?sS&PmC@+mYVn~o-8ctT>P98P^Wv?!v=e{{%Vtmi0Zxbx-z?034T7%hRXLFXWeRwsGq2(hl65+b^0Guo15?&Gby5$?${#)^U8ozFASdY8s*COx!u210(tjMLnj!PM{pblX2AD79?Ndb0Q4Zr!^-K7Cm?wB=%3ikHe$%00P8hNuKB>g7VQ=xb`WS`AHuw9Ylu?f0Ap$pXfgtk%>P2kR!Gq!3Bl(^I;hgk3-iYd&G{UY6l300M&v83Rx^ppjVh;{lsn2Bjom67k>Gbn&!Cr)xWI5wRW3*;uI;Bk$zGsQq;)WHOYU3nwXYf#S*d-lbFhXI_c_}OK!ViZ{^hTa*hIF@9kH_!%r@}49jP;>gNV{~G&X%3#(4E@?R_dy0n4AUr)Iyx#Pa&+e%ul(*1e`%W%9#z;ajmsfo&Qd@-dQg@rIneF*Y2)4&Fm*}diNkPwSb1RP3$?_T#wYXz5CV)WCjL)E0zpkJPz~x_|8WzNM<FN6#nKQceBVt^p@CrmW3^cEAN0VDHxVu%{9eFjT>kZ1asS8QKQiIYH~_sFd^=-?@}B}VTJz3<_rG*&V{nPX1=I&Ih0|W9EGuI;(8J5dt(u#e$uFP$uVIcR`QEN(7bGL%GH_GJvRX)B+6*USC2zwVXJgKlmG;WZR=zf`HGt17YDL4<axkNR&(CaLlP+{{JS{xoj?>AS2mSUB;&*TzXUNmgqWxz-#DW~4P`MZZGqMzVrQb9d-lQXdz*np?sPZ-|etRiAA}S7@A_0E@2&&+)k)JDg`#3w-8y4#;1kl<tCJn$__4b}4Z@P7kdX|M^NpOfSp{4`I%U9q6f{`LcJI9HtLeMfcG&<PJLodul%Fk7#et~izK7MXHw9h#-7rzgSAjQe?oS?kopt33Am=yWoMYHC1(zRKT%;PjZAffFrR*H-DjCq^-gT<M&-RBpwKhXe~4+l3bpTDDHfkcym9T2}$(S0NnM)ryO+;={C`awXJqqoHTGg0hAq_e5U2xflVQrPEo4}jFBAzGTxyO<7HCA#td$UXht-lkK_9Dw<y(dhe<;gWMOK<ZK7n&>w7M0;d->6(a}<$^|zUK)md10ppwST|W%EfKxxvO-s%RFfsxl7=ba-~WyLhjwr96i_V$#b9I4l=)jQaHj6&Oy6n3An~xsaSO9Xl?bu{D?u%UM=dH;ejz-&_Y~)CHxe5>9s>S$V$~GNt+=r~F&Wi{yZY+DPFF!f>9@u<&=cF0iyz*+DYT5F53ox2#Kl-~oS5bDG~$hu_ba5pM8FvArzqd4Hk+m90r<Y7YeY+T?C!1<N~T$>Kj3&*F)#hu2O#DPB&HxAuFLmT)8H0*f2Z@S<faYFTnWgUMzDr(jcQyT&c@m)blP?caW(&R)k<73#<(Y=?bHmv_*;PT*Z?cCMG)-65z0VQc&PlP9UfqMSlg#Y_C_Wa)feV_EpXAhp75<;jy5)-`W=Z^u^&pUIvbB(#`*F3{oXwr>O)uJcuxh9C5l-B(*u2sGW{FX_8&D^lh+KT=)h8&`q2p&Qr|!f`AaoeN8gq-92fL6N7#WX5-{jqO{kBkFIOs6;!Ir_s$LrD#B@$LAX$QfWLt===%^x<lKlHo5PSIs!?QsoS0tyF^~3-4#Dj%Vl<6~H2-YhmS1Q5ru_tPU8Nbyagvua4$WNU%#2%vunB@5SD+a=uA=b^0gh4G68Zu~#?zFLw>@Ld1qEv+fQzC6>RaH6I@}~9lU_yB|Y8D@Rrk54;X5tGn3J|{ErYy)z24MlmQ?AwpIEDxnhmp5W{nfqGu)}qEiWL;3{_;i!jWxIwqCEt_595NxV`3ADA|p{S^7tq17cG!KV<+GOZl6@>t|5laX65#Hl{r3H13b*Ald)<iif9WZ3_$q&E(+>e8aCdKgFva}MP|`e2Xl3RK_Qu{8t{||#zmY9M_)5A3>yGxDo%4C3tVX)1oe9sTM_&;&YaZYcO#!%j1|h$o<p9p*hfkFG+;45nS{HA>l+&Y%Mh{TH2s@*?;w4WGmYjJf=b#Y4I!v%K&Boj{lUG5lnXKbjkGnNRGP-G#WQ2v-NK<Mm6Glz0>b0qr;*`8voX%_7V&-n$2MfVYpe3P>|~odRr*|^@*HN({idytx$xkja!kT<3OcqW`xQ7DZVTq{z%F7!)68x!W`!R;>W}$<G3`=IS0Lp&3Q%&|ZPM#95Qy%2@1RdEeMBT31nNZfxB>|F^{yjI^&mdra3Q}nK0cP*eTV~6aNl-Vx^*%$#d!yF#9QN>CwOjN7&?}8mawwyt;rK0?0A$%y+OqAbThxZ$xcN57d8Xlf*+5{c#s;vAki-+c+E}ChhLH~%1g^BltTcS$?+;5r8(^Aupn0isN}vx1}Uf{IW-W7gorc~!unuC?&3t<KS7U`00a41al<d1)YnRmMh;YC4X>fa!;RN7-HOxu&Y#u>GZ<s+QIstPMO(YYJ!>?_QCeFxSHRD8C>7Z3w~dq=B&(qAM=t)|27B^6nQRmFJl3wB`)0=dP=S9L{T=w;xyHru5k%k5W1zk-sqPq{rA`)qRAzaR(|jBJtW|Wgykgi}J{lHL$OgO7{S;ff>gF-s2OeT;I5HrpHgzd2@y3k(FYax%A2rV;kabA?Q}#<_lQVtiM_I%$;U4gR_j{eXa~n^-k)PeMn|8@k_%nba5n@U1HqMNu$?GcE70{hHshrC#>3qK`0f^1&+^Kl)o?W~E{^N#=Zm0?lQC;ui)GRnHDW@iAew{%-W?4kEOf)*zVIF7C(_-Qi5BpqgdHB{#Z87s3#(litO4xT6xBgLT1j?CqR4P@PN%U{${>YFa1!Z4|A>r&I9(Ec`fDnj2nE((QIUw(Lk9vJNh17f(4^thH4SI(4&!X-9P}){MmObe2RjB2YesU89UF4v36XLduWR9tiRL?RX?vtqm^h$(Rm-k?Uw`Ez0-NMH2pN|==w>il3Oc)~IMXRe)JxmW^{5@cok)%K+JjwpE(Ro4`4$f*X&M~9vTYRZ8LDC_y`blRXYEp~S40^_Ko@z)+TCl9IMTOo-`BrT3km!u;J+jL<mmPOn;T=A^8Pwh+29%NJiEZP7?!a3SqsSn@HIlgXL)jFeEdd*saPE>goKOc4+!agn-lq;(X0jF%rlr~^o*{kv#M(*^6I2vyz{}|3(M-#ZYNeIKscweiZKk0rjG;_g${zuhW`x!R0|)$(Y-mBCcWQ_sXUORUqI~sHG0RsXzicLZekZ*eS%$-nxqimq@KFv;ROWo)1i8$!K7rF76xdb-LSxkpDg9d@j0&*e8Robr#43hbORKL7R2#vaxJ!s&i2e}yvfLu)1j03M?Ls%xO=<==_P&?B{e}@t?I^^pIoiP@(P*=4cq~OmekeHW2+R=>mXd8^j&GhKQl+h<3d;D@fZiLvuX8?6iIazSbJCy1`yx!vG(OSB98n=D|IRAu+nynH&(>3RZ;y}*a>4GlI7p?2rtx)(SkRXO!43FN&_p?Kx=mi!L7X{T6wMS(q^r-s-nPpYKWC|wyMO6Tc<|oT`WVoY5GD@8#&v+*yhIE@9uhqcL&<AY>h)J+CJ{`D={DM)P67qoZ~#HxBv43J89jS(k=N~sz4On^s$StvI@JU7i#Cd*l+}4cRX@L1(IDs*!ang(0#t+$_8{WI$JI@?G}+u`3_EB)8JyaU7GH>=@k+_X2t{0_s}6*>5h_I*i!r$w%9m^!FS`Fw2lHiw9>yC?E<@`yJ)1vUxe4JyRA4U&vO4T?dap4%U`*znY6CMDta?SI15hONX76hO5$Sa!1F_bQNJc*mo^I7PSPJ28$EQ}aa<=69+F2u7qyz0ti7W|P276Q@MIDZPl<)B~F>M3rH#@=MFb1&?5X_7eL8oM61^0;J1;_X!sdg$ia=D$GYz0hKM(G|z840e?MNYs`bcB<b9h?(oK_%L^E91*afTIt72{|?=9O(C!V3nqlzRKtuNC;A}Hsb;|(Hw7t2%moT5s+)LTovRZWX#bBe%^5e!#Z(-_?{N<*6Tvc@SYtpBM+{s*07klb;kNV(A(z~Gh6ktQ$iky4;M>*Ho}nvLBK=@l(P1gaX{L0C8?vcsxm}0iZLgD?OwchaaWWL(mo?7AUYw)3q1ekS}KDUf8Azh!?0$<U|i#%GmNw$p{!<^kPRbmrT8D>mvQW^>2y|oup~{>xqXy!)&|O54R)KZT_G$;V9$lZ*r#8aSvlzq92jUIMO}4;Tn)i<JxBTiEVpzrp$Y-!wcAu71V7<dQfaxNiALFkSkra4HOsTWE{V7`_4_0dr8Q-Y-?BWOO!1n_`N@)SRT~N7JE-YTPYS3FM0%n*M1B;Qe8U)}@giI!hJ}P0eO$W*6ZogWG!!Xs8hqaA(+r2C7p!WCC|v`_7x2(`4j8KjI{=bJ{?(G~(67iE)hZ3SfsZaCN;N-d6!(re;5musD<UIZ;{j_u5HbfElSRg&!oe^oIfqTWICLS8ZKUZBlmOy1Rw)`G3j!w_+Sl~xRwtVzIfZg0!U&+AihG`^i}p*zmb(XN_G+LE4Wm1P2d`A;Nd8xRxAmHh<QBq|K!`h-XBnQw)SGs|(OCvWy9h6S4aTnt5xAdU0bwSVz~oLt<9VGQJMV4LeGIb0VXTVo^=BuxI(EtUS9CKH1Y+fMqCzp0M6&G`3Jcs(H-SUYC3)hU>(bpi{3MyLfnsuFE}S0xr0F_fR|}|No}qx=nkWjzm_sQzVZIK5sH?SjQW{I-TGT|(skBarUd=Cn9jcI}JX%EUVJhD4B$<SDG{ig{JIuN;h+?2F{|l7)cn`yVqwEm;&=DSyNG?i{^hr|@C=d(-#;G-*aTnJrVKiDQQ)R}zWwO$~vx-1?BV#l@4p{B6i$0io%vPQz$8Nq@Lsu=tWxKxfV9b@HA-d~yQk@<%Mq%1F;a8)bgvfpVfJf>bUeQ^BAg=n85Wzr9*LV|(gt3E@gO6!ddvLYbyW9_SiHX|-6idZTM125V;tA2kY{(XYKMII4`h@HPwz@XeDg*UcU*jVM-=OnH2o@}oS3jZdjGP0CjO;W}n-EQB=gMX2eQ~V5E1GMEP=MGJOrE&E(XlHngs(UD22Z`gz(%S$b~szk8DOlj$VcThF-tk?!g}dUYMQ*xQibuu+ZD?I^SmVv<6y1OXR_toohhAgpD+cYrAK4%)Y;DYYbo4!C~Fqi+=mylV|uK^O(j%s`YvKk<6*zyV8NS#=J@EZq_q2I4zd)wS>&{tcv(kdrV^V|t)~q_0xr8~N^5AMTVSK6#i495p)y)Pg+mL$t~1c(vZ1mCBE_K*6BaK=lwh5t$2cz;SU3}%VF_rj_Gf=(iRRrgIxTRRUk6P@fjtCBw6O5)ElGIZoxI7!%#K@ZQ9CHsyc(Z!j(oqI1t!pd6J2Lpk}M5~3iD0$9G<d*Iq6FNq%@`6vrkHLKoQg~trW<aoaDRE#xM~L`DRO5u5!>@*tp8qwZ6GMLyWA0e9C}FWKBdsgk9>0L=p`n>r4jzpfOO;PTRo~@YXOBd$R>UhpbwVcFR76j8H3PgzYhIipj;gBT>PMfk~!%e}n~pw^lC1d@lpZJ*bAW^y^2YJS*@rl9J_DC3Aw(9ELzY@<Q?|<^Y;z=i0k5^sMjYgcY<Poz1g0$Dlw-RdxD_ubJP=#Z7c{U`j|`H2qu=Dh12=A*Z(ZPsZ9*lVVoZ;v04@lyDP4s9a_mgX(%_*tzU_yh5}aiC`yHB)!04gL64&mpzwCRzls5ru8&-QJ<MekTV?Mv^K;K6EJW}&rc+8iIT>G;1XG5XHHc9Qm8c<t%O-Nb<pM%#c*qJ>WVMGVFgd72$bK5vsNK(ZMAdn`E;kWmi>(;o`n20QP9sxClf07493X%Ul<|29OT)F&3fP5mw!5wEwXZ_0sB)!e=@3+kfypQxjWSo(#6U+GmnX|X*qlm_jj?Iz+q&uD{OLTD3Cl0@TpYk0zX91Fbc*8?1UQiLBg}i$T4pSSMyC}L(EcXg|WrW&n*Okq=vV(b)rx0E^%xfm(V3}^rXbUjWvqWONq5}Jqy_}au0Ey#IIt1V>}MAP9`i1S;<X`^?W2~2xnGQh@$Fbnt5BKm_F*ovbL2#xe9)s;Fwst=2cV^#>OTRq@Io3w~2nbA+QSwkCKUv4~kB#<|sjw7xv@_Xvbc+d9aeh-ngfNq2c9b7CT}zfqnZC4Q8n5(?scnGO67C5tcLoA)DC^EYwg57GK3Yt%dmZJ1VD$LX?ke<fQ8+TbZ&I7NJHm)Fewz?D#9{69m*2;m>3SxCn!kL5PEZ<N)D-Clk1;b9gVU8Q3drB>pii^WkUzVVTQjVE%IAOv!%pSfJ6UkNxqtEtxiAe*KFV$}njRTc0B7c1i6Lw_bXQ^KW@6KdG2lzW@NijcKe9VGG^s#Qn?|x{y36D5fPS0;y%ZDtt!Wef!p>N1OHE2*?9cCUBgOR1Wp`$`_`IM<tr(ibpQ@H+SomIPlj780c|Yx^j^7n~q4Objltoo{sBM=e)QK%P8HdG*jmsu+tz^YktKhR&xjLtarEgI3ZVtgaMF9KbDH9SebG~UzttFv$z9_F{XE9#K9jJtfth9z5zUWd+qBdpqzoFr2=5Mc;>uN^;1yZ0vsP?;Ke^eoNEKiB#V*!k4_`iz<8>6B@nF{Z>TAQEzh38vKd|bjw1Kggw~#2EePi+Y?Bq@9CYW?KMxC<=MI#6jSU(3A~0HT8B{5EOR#|U<@Xn73R3aJJd&6JhaqLLw{gWei|Vj%cIH#H6D}FrAn5SyKUg3Tv*+O@;zPoAiOVn7WnKZ~dr1uYF6<qa*rS-5WIxUdC!X7@g%msqrwbn^#$d0AfmC$0A?Ql7(tVh)?9&xMhZz022jp?(sRf2KxoL6b07%HLB8;7}rZlb<LgH>O`9C=MZZ1Ka1>#0Q8J6g}1{-M3LO7(^%4ONXJ2t8-f|gA2K@CuSP3Ay>IIQ(PT{0A@(3rUN?B{7T3>J4~d@(`b?FqrK2fTrYO~y4qLX19ornpkqnz*gKj7Az`wg;B-xe#^GCJ_dVsD=VSyafN#b%>%TK}@$MdRI2I-k)c-%I4-m?Za)ETU^-j0#%^jd&i{YHg?D7E&`Ha*-rJu1vIOGD`4(xN%3$yu3%P&ysMPZoNus>K)&{xdR9~+Bx%+qFUtlWWf8^}=+(fI%}oJG#`mq+aI0O>7B^v;x^tv$#lb4F*69Ei<C=%;&{L0!akeAw*t;B%kDRHEzA3j(u4g5_6w>$ltTZq=!$D;RnIDdh&Op+<unO@oz|0DrL#nMKV|CV&*qct~P*gN|x}OBnEsTO6*=qU4#^UHX&vJ)%W<gK8fJ}@kXaOYkC<Pi{i=kvJu}EYq)PUN6)XN}0Yh}b(f6^C+{=;U=Yt8MZ;%xnfd1)AdOe<Dis(}*?!O5@^0iL0YWDKU)3dM(`iWB@6jI$=)H?*EpRl3$=s|Q_4;V3s_91BHe0FCY=wl2Gkj8X?*a|*+@egx0FTA+dCPVJ3MR!OQDrRPU`J~OLaZ~fDpExio*FB~BUInn+AL(+rLDnCTRW0fQ=smVf43Q+^j1jn@DJ@IRm0q0s2-bv3%3>EMQcchZXGn|+_v3!>LyH=zd+d^Pdvv0PPI2KSBfL8VeR92<z+7X-URQ$7NPh&;Dl=!yBAwu1Obg(8PdDEl?jI<^B-tfZ9=?Mf$QH4lwpxzT1kE7Vjn!ytYP2gg|S1{J0gnBmJe^XK=u-|eJ`he|XD(;5aoj~DJE;$Jy2DF<c#bRwP=X{(ZM!gZ(Hqr{Mh0+747Cs-;Oi3S@xH<JsIf+h$$P0>jNW$e3j<GP?dUVqQ&vwP0a_{g$k3~_vb23`+uh;ByzNb2!x?JOxfG%uS-iD#UbCgKbG=8tM1%`F0R<@-P#bMxK#~WHh?|Llb5~cJ<eCN)a2mjX|D5yDetfu|V3uBH`rncX!fj%1=M+v}TA{YVaVR-|S%gh2tiBb-(%Jx|Vmlqn+R3z>}L&5*dsdoq2dD>@^Xis)H9czn9sPg1_P17%R*69=wr%J*Nd?9eu3ZZ6RbBw}zGJ)2t+=$qgT<#avrN-E$nzrz64GaiW)}OajzCip0DR1@D9O$~dHON{d@GmK=gUp{abNbHFAeF&Nv)j*_dlE)_B6N7^BpueEQM6B17MRiwt|uc;H5*fIH}yZ?%z-J)%jM#G@9kzj1-ndh2?W$kBMXI;x9lBU6e=qpCJrrOLnTkZ&UE~z-#K&bjC={}@mX&lgFWFA=vbRL>T;YG`=3{9JD#c<7KU2E_+$$JH?BFI`tW{-|FKoc&}8XKNRRY`K#N$7Bot_yZj!SGf3U2BZ?TiG4vIQiHReDOfW{~e0+lyxpv0e;F#$|yF60_g`<#z+U1?Ky(IyPbook$~leaqlQ{eqJ10{b!T;pZ*!W9+<vL_~yBADR@bJhN9^~NuXN_Z5PX!~EHJlv#J2ccH~K~9uoi<V=Jz%W|mA0`EHw!w<`JC0=}jD}V`#o=7yJ5Qn%+4De}G%)DqbHOHr1a5r|B@dU>3uZrVWOKDp#c8?2WgrR%F<S2$<NgN_U-Z!$>9i3sFDL(&=bW-Zk8d!Id~3%Mt){IKtT2$Eb}Ys!t`ziAYbS&)^Br^%fv*Bx6nTQBIR<KkX2InX!&m|`irGd$S&Xl}j4)8zrjVoh%gibrNmMI5XwE;12yPFKql?5r(d~w~j)3b+I7Uc*K1Mv@T!WUJs8$u3gE_X=?iRO|$%h!djW+C%*l-Nx@RG&$p1Hvd6@W!r^_K9NCd#qx!5>OYXz$<w{k)vrkUy;mz^79U6`Yyo3YTh@A9Hp?6i*oAX_Ka*k#+XO^1BUqnCU`I$IdW8U%|JnGK?(ClT)8aa6c0*&sY+65YC=NuYQ!t#}k|P`W>#I7BI4|7ax$b7}jvL$<_&S@CYL#b5?Br7JrUli()ls?@6iRjvk2;b|5c6Ome3l25|5xxP&0s-XIL6=ju&PE<Jz;xTCog!lHLsOas=#U3j3r&rmsO8T?*E=g}>BaUZBHyEE0nM((y9?%s88%*B0j>oQmao(%URQSbY4eAC-*G@|*<0`gt8KGIvh1qb!YSUkGB69RjIw#+5qw0OJT&33m<8loGH_f|Pu{8e9&f>7g-sR)5NnI*m)YOsbaa+#7X02CaRLw#R(M*i^~+>G8+t_%0A8E{uDf$i=q(s}i#`z&W%2wnvjwEgM!5Z_DwaPOWfP$Qz$34|V~&%Ia`Wvp>QLRNx^j5R!q$Y=lZZm!||{Z8PZKoA)At9b*Y$b%yB-&yra#!EsFEXYShX67yX^#vwhdrnO+nB@)oO@rI62V2;IR%kKBQmxRGKjX*+Am(YYc4ANsz8KV)GkCALmv#&2`Z3CK7j+xaS$63QU|V=~Ma;AI%<8p#_CWBQUCo;YF@Mrxgn-UH@h%)WGY!E-BHPezQWxTXoD-cb4~R8Y2S)Q~V)Sq0e6rM*6MYOHKpS}Cd33b9E@3&sK?Ugm+UH4n5jV4JYG$ixo`g>B_m=u4n1rWF@o0JN0r9p&Kqr@*?(ol{er65}0yKLWZfU;GG(Y|R7G9YQ@{RCk6uM=QBjWcdAb(KEm?QvemMF%jHZ<5gBWOv+M^0auglVws3z_Wot0{^q%}0!PY(E@MC@3>Iq^tNhmD~Hp*Ccu46z_kKc>9XPa@=q`&90--3K-YmkL!&?DZ!zwM6aF(DOsx*G_VTlG;iQs0|Qp_xXWeBj=$X(9GTDYd+nW!PL&!v>L$TM5M&~RPI%WUx-X!(r-1QLx+k2wS{A{dRhZk`KRYf5zUG;c%)L04+L5}=#i~^>KW71zOBazI8l(=drZL99#E>2IJnisj6^o`OQ>WD*S%p;7X-!s%kthrUTt;ooj>lGPrH#ZWBv2dp6uUlUrg-T~){CmfqJf@`t-=-d1nUOxMq}2BJh|MnO$+o?Pv^7co}JOv6+2)zp!jMPQ$|IKxSQ?mmKTqa&;*defu=d@@5DjY);VP7%j(}r@&Mb0Oc0tT_oqP<zYK=a@m_|Gmg7ee_@f)+=$BLPyUR5XeeZWi0K9_Q*_OHqX^v|9k(mY-R+{{3Q)aQCR|j{FKsY6A%J&^z7+lZ)#=khp;tHTYF+-|u4L(u;j1V9!Sno^@-S(llDQEbE&xJx<uEkSA<oLoP=-O4mc~uq*a1VEyy*DDy^E!Z%JYqS>L*N14?0UV!X~L;~B6eB~33iwMpi>eJ4a!0~Y$(SjJI&D!uhR)OVh;Y33+C(qaIVD<Dc(F$RQljK=B$qkvx4%~Zd+8J<If;q>?qYQ@+CeR3@aiJvgIC`J|INs{`l4jgFEM+hoBmLhD}iGnx3FvJ2t$EDjR2Xjcu07I7C^UPt)-S5<qr2=t|_CP#)L~GP&nLiB-<WzXFslE8LSH3+rDaf}x4;RQ9m}{%K4iwR+qd;1v0U)JJ+z!&XfgV88x~@YiD{k1#m304*)0I_eP@+-d0?9UACEmQj5=47~kv*Ln;0%S3Vu43ZcRMh^mv16rvGY^rg?X=o4(2tbq$OuzOTtf7#IqRAf<?EBnda9i_(8KFK&fslh|kSbD8;O93gLu5d)9G=ja%?zou0)aM{51oagBrnur5*ZB<n$dN)K1<b-{X;9A=NZ3x=ga$-AbS3anQb5>L~!M;XP1Y$)3sxEdDSU~#p=h8L7`Tv1}3n9m~x#h4UmGsRM`1MkW;WyWhMsCjAb@K(9*tMszGey6L5gj7`qj+nd*0XJy8;XJGnhLW`mE<p}`O+dAm2Dte}5Hkb_p2`~@qQt{Z+Wd=OBBI55?oZoN<$fM<i`1+0f)`pP*-uIob)dKRAd)N(U-9_i$6_Z;AQ<AoHOPq2XnbTgy(pO9Gdk<j1!#9HK{a0V$!XM`m*3;N|tfl1&pMyshbxLFHc@>32E4PGPy8662Uv&R84H4ZRS+-JT~fy^g!?hp>f4csA1caSlsw2x-ee5Zku_F^Y~f^&PIlv1}3hRAcq5kImL!V5n4gaINQpw2RJH&jtxSP=ust>iD)8p}DdWp2{317@yz4_ifb6}FO@wt^zg;FMP<3(5!;`p!iN=8>&hnkM<{;*~lzF|X-WW^ypmI=9}|D~@mmXVRHi_d^9?E02|{)3PyWS(-2D(T#LRQ+#=gCD93G4m5?XL@z%<fK}A5G3I_@yH&t}oaZ#$djK)~16BjbDj|@2ghB=wfd8Qw1t;ahwNZs_n0^#|hx1v7YvjgBha3esxxqvn4+^hz?wQxle6&8eZ9~TTD2Rn87H(k3F6hF?7;;ZnG@!pJ*)POy^z*0ts}pIps^=i;m&an%{iZp^NOkT2&->lr|LAwKl;Mg~T+^R}axA+a6o2M+WZVeGNE0aRl6M;U-zNoBED1>Vn~eHpQ9O%1H$Mx2CYP@r>y&hYXu$|pWPye~p3L8uHI^+M{Clj-|L$a@a|JS}F=?5n9=<YPRc=0BQO#2_t~x(i-P{H>4e<r+>CxOexX?LG4T?}A%Bcd#`bm!~gw(pHi`fV<Q%W@1y*Usn44!+@*vRt+O~kNOn(+%<eA0=fM=g5$w<G`%)Avj{w<Ms(tZeMNeX2LI0Yje}ISl|xs|WvzS7UOTSWHWfynHs-4$+D)AsgY3UM<*t>zvP8e((EHt9oYfBNT7G5}eWa-Ixk5kpkA}pm!y@KZ7fO)YPEgEl={=F2S%Kv!#zUUzb4<BWYoygOA}^7d-D;8P15I*|Pgp63HZ2Iq$F5hoUK+d22qO8yI}Hl#mS4t0HBfJ-vb+x}F~Lw~=HZHW(&JjMrBI`2DqG%CM|M7e0sR0^jj06s^$bt4HHP22js3PJcQ8ePFH|auICEl-v`^LFI+&ds|LTn$GSY9GTU4+7l1`4Wl?jadjlN-9>*@&A#lf|GpR6nfV{+?Y~P~9(QS{MgV@{6Ar{F-iSBJ7{mE%DW>ccJ)kA*kFB}UVN6h;d^WGV?%5)u*7%bXbyS?AlA8gZY&05|r8%H+EY{Y`5ue-8Or-3EfYHf!n0||#3uwpD)O#fo;u-_(<(H3Op}q_RsTUtgm6=_DKq$(&$zOrvu{@0>fK|qjH_j^_u5h*|n`w7sC*q%1&Q1TTKL?|kqIwjK0V<ya+|p6zWEk?dRh78eH>$+XeLOdZ7Ixod*^<M(nREG%hbG{Wq<k3*V~H!V8Ip2u^)cxxXi&T=p@fiM`fx`DNT3hh0yRLv(43>+qqg7^O|uDwzUmOO_R&uCDdO5Iq`%*a(;G!_5DZ}`(PrvyC7<;7V)#tJG6O>H{hte|P|HLzBV#eloN|E`4T#Nue=Ep|7tTo$DCyp^cKQmj8xu@;Zz>YHF~l8+7hZA*fx&~}?A`Ouh#GX?BY%EESFYTylI<=L>_ZL~L0YP`HTq1{7N+?|2?$$Hrz^(P9sYdLA?glN?xZmjLLC!>^?zmZd0%l{g^&-6PIsiEZE8jc1fYM&o4n$y|8*mMvzmp2$Vyz8nY&>n_&|8-Q9HRe&Hrp1-mzReeeHAOqaBDWUP}jjwuW|g=BJ%zq|E)QfcMenvIKVThe6JPjT1sQT!`!=Hc&7f<`r%gMEgf;Y6y#&MpKmWu8}w|B@VCw)XG|{<h<hnEJ=%#swaqSLXK(v|5i5Az|)&9r(*2TV~hfI_-s#q4aABES*vdtg~}~&TS5bDEkVZ>_SjOQ+wTT~q{}TC_ZfVL{;UHv-?Q@4Iy*iRPbP_|@5b3dS69BTu)HZxZ2UY{c8g9<U&_Tpl{)xsbP3VF8@Vy6Sm*eoW5R<cX`)|wF+}n4)})Jq#CCInMuDZZaSQ9YNze*q*ti!8sHn8?lgAPiSdOaU106GQbScW1IR+Ayqa6%+jNe%Yr8`W>dI~0`Z(dd|-^9kCh~vX=3PK>`zjP6FA`hV50A*w0R*<&puemipTa-^DQ4n*DZ|b<dVJY@u{3%~zxB0!d0H_0Lp+Jn*9KcK8??y0`#gK5iWph3<U8?b+v2qQ4jQMeSBnyK9-UO+cO=jGS%$_uhlu@m#QAupW2&NPMm~@;5JFg;Uk6&}#B8>nC4Oo88xY}KOR~*_oJlY@#Oat_tPKxi<$4QGu^G@Y)O4Q#AE)eluDvw_m$C5EO0c?7~uEA>{U-|3@%an2`U^glO8Tt=KgEZj?Jwl4B{d^UROsd}_s2KXklDv*&BR%7NKO8|kucO<=B!xBSZm?3UQ;l@DWMc)1IKZLyw($L+XB|}jZFHy$kZ_H@unJ&{up3tZJne#jo;%N0Z2%JF)eXY`V@-Yfo3`-Ll@cfr#Sg_%a5gxYC67KJ6&90#ZvTIqU1oqwIyCASZk^)wWt5e)uwUpz{JrVpkAS~i+^4JxV4p5r=pSZ~e|%opz05@(6@+Bw0=Q^!^U~Io&%{q^C#t;4%%{zeTC4SUQ>rBZZ{&R_aLTt=k{u`&l3BH&DMTbHmB}KhwaG6a5K%WqLB7W&`p#~p^O2av6TwaJSj#(=N<gn*MmoZb_QzIruXb5vY7?X!*5C&vBQAAdTw0Em&o)qO--bclWOVNxKpbxkP^Pm`#{aN6Af+JP2?LgyazQUPN{Qn<K$uT$gpgOkaWmt2cA_Uf2#EmYBhaGVG}xhqE<WUw>JXa>qeS>L-7(XUd^fikwD0IACpH_@3H|_@UN{RtgwtsA*Bujrg8vR-nWQJ;`?n0x$$#ex3S2<f04pQ#lb4rvnS*wJsc7PQoOKq-lOB4U7cYM#B3o8c=E-Bp-UpbgXS#RK=P8uE3HF)tHe@F42Jix<cuQiB*yrTZoWQ8WJ02b;aSl)DrU4{@RIeX$*9xvzoKS}0#G~1zs=KUyCUmRNR;PuaG?nA`i*&~RStY#e5~ND+^x$vwXC<xw*N21GSZ1+ov|Mpt_h5L&H`IoywkmrYxC~e~rC=^tER0qGfWh(>W|leRU-r}YtZ-H?=#MD_dM{vVkhd5?kCy;CEilq0_YgV_RbD6X28YERODKg#N;UmAcS#s*%0I5`jk$iFlQauu^|iiEh@yEY4W9%4K7#}sH=#1(%v;R_S6!<e>;&d%Z#zzT0CuO6kOW?VbeGv-FMCXBrxDE%5<1}q`9*284VN0KT`gki7V{$f>5=9_X1S^jDvsY9)$z#y(MWT{l{0-s9RDCUiQ<He4>=)oS#QsQba}#wm1i5qjkCw%CvTH+3VXWg?=|u!*fSN_(qhV}u9S%=9LqU*B0xeC1lq>Zfy&hPAzHO_W7#zk>3|RewN(Naf_ZP;=y-2`1zGgw3xi0w0|biIe1uuJglqWO(BQ?uBr=(2Cr811a$G;?bkyjy1uUttYDtJ$?CDE5s!!tKV=N5&j#40Fo`kiiWA$+d0lieYp+jsRk*nudD6np1GmDDWi~B74AxivqHznx?7>=GBD=D{flfof$s`rS6+T~=R67saQ_GC+L<K)ik%#YiW5ljy1zIWy9Gus|flUDE!-yvP$-jejrTT5vsx0<5NPS&G-3DvlQJ+nU_!Tsd{{L4l(qI)n1a1dIXsQzfcJ33~rOJfsp!$D&)j&96I)OIcpSkQZ{rygzMEG@9NV(kpxf;S9_U=hZRh(R02C>Ds*bN<yp0Hec1Z|dJNZrzz8sg#36LMfsv;na_0f{uzp|39n^Iysr$QrQmcZDB=L_dJTz@;@mgoZA?dKwg#Go7K<x5ePbH<j3cbvVt$zSyb=H_$DU#zH(<FGf|SL<^c#nGno1#XbbaD{NsmgAk_aDw$6-#_;ar`nmcak=+|@V#KGjm;@lYRBLX|>{sEnGFhq&O4?3T%gD0be3ET?>nr<O9sX|9g-M}WK>cFC`2_VRp%NnS+hk;fC@(qrGd)sX+L7zeRZDX7fM#Zha9g`<?i~O0a`PG3!QK*ApfaMc)tNoKNJysPO<N=6xGyW2lsX$5>E-+NZh=FP{H5+)KH+EHnQ8hJ7Vd<s@TcMakH3yNEMQFyYAoxsvd^!jd%ATAf71eZ_#x}F(&L+cvCv;hqt=mJGpW#CwRN|u7&@wGDuAwvgk?%HF8Af&_$^?qjd$+U+{IP34iDe|CQLNQeJJ<#Ub?EG_Hv%(;uvnTIQ$0XI9feXI06fb|f!wy0rL8`YtIXL&aczM+iz|}w`U1#61h?UWH_^+Hh$)b|RPBo*^gU12O^^;_she&emILb)u3fSSr5`EvD?!dNB92yLw7@f1!Vq{yQXZ{*jC_Sqk7GQ(KzOGhB`}%QtNqYe8VHcL&vT?S(}?N0^^cw_Y+0OS&b%Nt?a=~YG^WVtbcyi~gM*k$<RDPqS0#v27v)bJbl)vg5#D5iSN}``{9b1747tfZ<Rn6e;l9zXL`O^B?)DgOY+)64rk2J?sxmyZK=N-0sL5F5d$+SPYqrRbM~$Y!^;^#Yv1|6mp9)rfHl7Dr3=aS^YZb-RGa}K@KCEH#>H<|YPbvoI3+m6;lGyKHnEYLAu#;X!YF~5TI@&JUdNfH@;YHoq0+lbsX%j&fhT@7Pa_K|MO5F)$AOI~joDT(I*JwYN`Qbt^e1!A!x*)i^^vo8%v@v|^e8iSWu`WTNjIv$B(H+FC2Ib6;+`rIB_H{M~I#`HJ2yv^Y^wS*SUZE&ES7F4abN+@Ht`gQTa29I9jaIadZECw<A=XVpEGk4x&d8pev<QgW?ST0u!)2(eRck{zo0;JpkOZjLWEH91Skik-_|5Rw?ySQi&E>e66V{&w&|7`2yU;$bd8gSxZEGkR0Pu_-L)K9qfhJvY9y@dG%3)ieDAHCv(vj#uK!AV|$sL~`<qta>@NYt`;B8<7Fw1iwBPQiW{o(DnndlYMLx*NLsNTY#Dmf;qOFiA?4`8^Cs)qm9KnuvwYNkUFO+CK6gO^VQ6m&Jp9UevR#!#(UyvAVM*ep&#-JP}?M|VcW=*|FT!ic$X2=?=tTaKdLrFIiTOJ!wy`-nc6^T$fMOlrG-qjXJgC1)}P=v_ZWI^ad`{hBzBlRNRs90J}gYP_%^>QE6~tG)FSfNI_5sb$T+O2Mt2*b@un-s8!x1_fzt$22mW*6P}+ZXf--hg@5%KTg8Z)2i^jAk5%OBR$}&lRMD1AU&c)eV_|aXXI}T>|vtvZA;UtC@TRxZ={(>xTTX2%(Wf7_pvHJK~`>rnWqVxv6RqnKod?G+Bk0aGa?iohKMfeE3<ail&Tm`GYSS7laK^wRBcQCCp!<V)yF+>9-)Jtw!Ce>#O+wI;ViibrRY0eK<VTU=T)!mxb*1P2K(}jUh3lKrxX|CfAUv>2~kA;38MFzM^J_!IzUhC>RhTe{9xxE4Aa!yk!CRf2?r!7uERP*_)`Q1%?i^#aKcnAi8#M*Y8DUy-di27*bjgZm9um1^qsGybMlM6AallbAzA$-praOwNkrq3RQWTx+-~TMp^?;mGGZ-%xNC|?4XvF+qh1hVey{<7aUSa(wSV{@b81Q@NRLfs2{c%#Gt}S$jG0UYcfM@xT*|h<rb&FC;kiPu1%r={ji#stfsfHYZx|qKZNotNkHa8@;%_c8%9T+#g^(dy3h(oC-Fqd$UoLnK8h{Iuk?98xJqd}n{Xc)J1-Rau=cR5u3xfeXSE~}vAU>S}G)Hx+DKJJ;@CD4YNhd6+^JE*(eFW+~n{NY%fdvEVxDJ7jRHG(qshrS47I#IuyU47nUR1<{VwARBbFVT&q1F^8#vft-FQ@hf5y)ZC<!0OC7*!dbSWWjsJ$x}RA5D+Szrb!!X`)Xd_g`mvpSYX@d3+g<Q(UI-&i`6;1Bta>0_zz?^y{?<9$XCnUo$lH>%itzZ_}Ev6c^a*j~K(yQk7xNvkk2dNM<lbnIqyRUwNiWTThoCjYSh!zoBKhY)Y^^20@@f1NmV1&whad6{o{t0ySMQ2oNFe_akj+)^$Y~(}WfiHinomaOR?IVHRKFgwORG0`?oQiYy&r72z9LyJ&&vsTMJ+wbhc%K_A)@6E~2upRfL@#*%o<mrsr`&xzl?-jcB;cVk^d$J8EQZzq*FbS_fZl(|MRQx=~fd8&g{F@3%6IS=k@ANx^XHV|Yls^k@dN~IJt6-z~60Ng{WBWpyesV=_iz?DMesZ^ZRp`CLdil0s5RElWh8daY%LtDQSRM~@-KlVu&v^QitZM5A~+tzLc$V8I}Qt;Ui4V1XA#dwndkU8o_C<;tkn9wn5sWV3}JN3`kmin2gaxz2TcW}p`&|0E>WJ|vk95f=4IbpUoCTxT{i;+{F@pdTjMyE-oabCyoggM(2c>al|I0@O(1D*BeD2y{>YEm&qtwiuO=^H7k)1EiGjXe7Lsa*qrL-UP7VM)QnodX9FU+7ki!FaVnhxUCtb4KYlTxi(aVZz^P0keBe&|xjJtV2usK?$of&v*+cI8HT)Lh;tV=@K-_By*&!HT45aE-8Xpel!3U`x&^8+0#7&zOw+4jH%!5dmrR!7RxV{e3leMPZwM};K0z9@>n5mk;^uLY@j=k(bERVnO+9l`s8!gk7N~q8mfBy@&w&9Z$9u7J>EQbeY0qLrOU8(OMvXlTSLXTsp+!g0Pavz3ZpCDGKUEH@ZS=ogVAMeaLJto8ypJpwG*A^jVA|oOmTZb1ee$e&jCNF30j;QU39r>YgBH)=_7+M|EkaY)!kH@7qQf$#<`CqHadszle`bxs<P#Ih(@nd??}D0ToSKWLz!opP+Jj8n-JljMryIh-?~Z+G9qA0EHeE(ubuVrh*|G~&Je(tGbESMW}UO-aMaYyc>&?|e!nFxb|5YZJ6udFQsAS1aGuzI_=5ncSWPkLH{2huPdRDdVhaxALeX1`vV!f$)L??;a9E19%$>j73^e7U_USUYq~RD^66(X?!0+tT2tLGr-CaTh3xap)zCuxsHh2cFfjWt#Q;Q`<4rwC>G`==o7nk_~a)=ac0f9ui5CuuFwDm|1p-VpY#e^M$h|rO%xBOu)zdJ)X%R|<gBoyyQvee;78mP!k!XptqO|MC$yDUv#_*+qZO>byC#n{b852P!an*L-@;g^C#*VZsuLUb=EVTZM|>8BOd3*$^AQydn$i5IoAXM>!O?_&b2fv5(>&;H%^?cbMR2TInxMDW}|Ro&Dr!(!F5hxmQJ)Nl+x)IR!{dFsJ=cOXDjS-4fh7Tm{-iqT^Lrzj0)e@P~>5%*98IB#@sh{uafjNE{iGGje(3z4D%(bm7`5@Q8j!pF)slZelvcXqFBeb%{A9O$(}rFINCUwb8+h~xRE2;jF6|KzKd-Pss`D+@9ONx<m>9O3c0+@SYDkYa;R1e*}Egl1=zH|UP+47}i%-t#>-TyCg!-*Xz5&NgJ<g9Vft=Lc(dBYgjA=3}njtZ!JIR!YU)W676P^V3~ve#bf!0c883IB`hmoICBO=8-lsom7^o$2J{-=uH9M2PE@3uqHc9D95x4?3SA3jX%{v2wNXEB=|jYIZ*PpZ>oyqLi{ZUj)GD~0mN?D9D=_*P|G9l&x+|H;5-Nc89U6!s%$hU{a((2E!RZ;#2)k6HP9sLj`S(wFFQ9?`+~+0`Y^#mZOH2y8-j%4NUupbGf&NdaHX?dT<B7m$^=JwK%X#;B6Vnx1CnTlJ#SC5p-dkC)9CtjFvnPr&zx-rO_olvdFRw-tX@nWQ3`HkUD2+p74)00ui+(Qs;P)T*9{FQZ9el2>)VKm<u#OrMuT?DH40jx!6Z~I(2H7u)O+)?Iv9S{+~sA$IUVcHq477!!0~2kR+XpV7@Hcs&WObg+DLiIuU5U#<AmDifx3%$?EooFj?D~_lWY^N7GB5Ebudkjx3F{)Ie;!-Nzdk*z_Ridah%BqeQrtP!k!QnnU^Q_(UIf^>+Ja`Vh=g<_SPltx{?d3vq`M`iWVXu*kerhtC^PEcu!p!K_ID;i(uA@=t~7A1Mg2Aql<9F*IF5ev<9Q^%l{!P;rAG-1C;3@M9w$mGzYUNg#_v46qn^uaEsZ*aFc($QwR<E4Tqcy8Ultc9nrXjP=cqoeiYYT#Vy_4y&Appzbilp9|Xh}Sd5>rnA_rAE7*L53n&3_djV1&RF!f2niE%eN7JYpi>VD#Bm*2tP$iqr^r!}T{5Ar<@70)M-8|AHa(J*+t*tvT${uub@Im@Wo{L(v5SbnUZ&5fEPrMiN68rd~B<GO6KoF7~+ouaic=Ut$`S8O(s{LSG9BzT;-;Y<E;WpIVID)K);ios|&tpUC8^!g<y|_Quf*;sk@JKPV7h<ef{o_vHKd0r~DKH(d`u_|mi})ycx`(8j`lU@E-uy!M2%)FbFZzFhxGjiB%Ifu=_zlsqIBH;>n;iY2+qF1MFB_or-A=wu-Vlhy6XTW#_+NNbDdT7UJ#OZ9w1Dr0%Zo3>P`==r4<M{;XLbTK@?>Ocy5CdVNpE*fv0?|%5;c(}c?VWni#s}xQNbI0B=+l>kr%<AF5ghs{&I%+uNvKmbXJOqE#wDTQwYt~_@migIb}ryA00^H>Q%!+n0%QxGvjNhy#qeC<>O#dK>rFOZw2Gw11+J%@N_G6qce>)6x{04c!0VIb(gUY^WurgaNjD%@i9-P>Rxj>f~HVXVQ75plh1?m3~%ehIsT-I?pPRcmeu-I`+$lQb%>>g?20uuudr^blK!=$5&m<e9R*wI3wN}O1ggzWZ@hf?UdctO^AYjOjl}BAPkfK{8~H4qZH25ik|5+-N)tn*!L8g$*_*qj3N;gBvh0{yPpZKw2Rw$LqJks;X0opSF-tnR1iAXyvIfa;grD^~5`Ed0Yar*(?lC6zXR+yS7Em=qj2(Q;XK1Qd8MgW$X2~&mHL|NSp|7BKo@?Yo={Jq~fIY!JD1V1VpEiha(uZhfb~5Uz(oW3)C?<$tIK$0)LI~3ZD{YExXgcCpf?E`oO+Flx>~g;O&IQRrVP`NTZI)n@H4p2c&0dDfjDtdgkT~OQSZQa`Om@IRKVkwUT78Ed#pEV#0i+I7+Vxyu&?{$lrrvNyz@cIXRqs654uS!NXfMZ4z;xSV#SNco2Mqup0`vou^Oj*?OT$crG8}H}6vYLj$K*xABU`;DzU&OYN>63PcDt90^7Jd!{lSQ7)p%;6>I&HejTEJDhsiu6LXSbuzC8o=b2-66wQv6{FcX9Jt8iCsTji1GGSM<5Y>*aD&6D*ww;NyAia7I!^uwg)V3+O}n#e6UDdD<@+_~k#C$B!-_N}amBMI`9XWm9XPNR0^PS&Pjw6hXD8<4>o{8tqk-_oS;1akG9bumIEVj29$9XU8Iu?B$xr1rgWVJdW#OdGSMqgKM4fU_WRwt?)Qvc=!(-{D0KrC7<XAnopkgn_+hs5L|0TOuUOK*F(stOQ=8PAW+rYRW$lfKK5;L1cRQz18Q*Fgq<*wT+;|Q_vpk`jnh8dYf|@ujAQa!5!(>7j9HIz7mkluq4MAULlue@%$@1uJS#<sG+<FSA%X0{KreMZkcRUm8Dp{EN%unxXS%|*V_5GcKVD!-|85^XaUV7l8&HTS`#WQK&h{dD(BC}alchdqO51NUBa<k4k8^YaejYciRiscW^<c06lqh-h}4FPR5@l%;Bcr6&f!tKk|@^F06knzD1?kpx`rpG(QCmaQ>!u<&uS4mi*$D9yuv~Hw!?+t+XY0tf+(wdPIb~qe!DI`%5E9v{S}OQu0ttwDXfju#HDX(ON3<%ZZGOKhyfs~aN%4>LUkiNA=6U`fBC&%s!!Xah0^e*@{8~&>3;G>k+G8E4R@1ix5lzT)mSSsY4Ar@n?_<+^FTa_D^)*Q%NU;g^Wpd|F$F!%F8>wK)xtc3#c>FZ8#9F|DvyUI&kTHtUY1s7WNJU{MyHf>$FF?0GlqQHJm$gHIj6xr5N524Sw4)eFGumBUDg{Kxp)wqxOcShWg<(BvtkaHDmO$?a5Ot$U3GA-Z}Mo=NwzNR8<!1*bbkOfI0xd4Egj-7J8TcpB%iZ?hD1;}UzZ_qWei1j9Pg(gvhNrWmUhoVd%e2A$kf8!V0N>ljNu9%v}wx1l0pJ)Xlq7D+=CYoQWIQho5%^b2;|rDmAu6b{FlL_aX-JQj(V6<Gk5FC6IpO?wSIhRr%b}5tWX!H?n){HL!g;dGH`prGEP!avi&#G3y;Vqx;z+FXLk&`sWk%XE<8YM)oL0%#?AtH=>sliug_ohy@j%A!Vk}w{kivrs%u(e)O=n8r2`S8q3(oJ&9`l8`?j~y35GxI(9X8Uz3gy5OS<6Ud3!T%@ChKD&hL&3p?e;FcqF*4k*w2uB5uxLlUkO+)L`dnp#<z{rQb5ax0j)aWuSd^dCz*?ElKb^3g<@|B9<zGgl>OH_mD{%!tqk+-uaOzv2Ilwl|t0L_yT}Crf_2aDdm+dgiJsqy3gxwtDcf%kRgp@UA%3oY9rq__RpHB8?1!?g7rP=u9!?eNfGetz!d3KTm8sXMo^5QG;ahc&Ti0woJ|TE_XiQNrK{qJsi;eFF0nAMb@uV({m|1a(!YsUCUF7Njc$FBMB(lnJ?aP&1)9U=H~olRl;r(%-raF9ixrty|0*4sp#a3ATYd8eF2<VjRFx@9g-FM6+l$;lnf<2QY0&Vz3OIT~_fHAZKlw0Dih)noa|10Q^z6C-vuS}=mEtIQ6FElEFYj?->+FfgJdf1OBUQ>M!d)Zx8q<jvbIzZKcdOo%olv(NNU7QHaB)609S|ylA6rxU`(g?uR<f$J$tg)5ptCpWj<G4`wwR&l3IkDJyM)_~z-W<0gG_k9IR9StiHF}+41CAlw4j{VO`vJH&K7BiA7?+|x8L2+ATJ<F?(P@`>^2HV#?`&7^mKK*3S+sGwu-!a)zg!4yE6*h7Ko$X);Vm&o^vKwZ~VnQ49EOFZb6uCQwHi#ijcg&klfXlqBVrT4Z6!DM!vmm#&?663HEI8{3cN03!?OPHSlp_V;m0ar6jHI0((?+i{D^1AWupq?v2jl)FdeNxJtKlw&6}13>rNeS&{UGBl*EwJGRBu3rD4+nuP*ZTT=^CRQ}TA>OguAqF{n=S?X?{jnEw1bp}2@TR9y#l0i}ffFiocEuDezk5>r@Tc+duu@yu58BK*@)cXP_cN&hJo&%rHHIx8<=~+!B8|iiF*Dh}7zgHlro&)l-9$N=!G*GfRL8S^0L?Ez*W86IlPhO?<YhajU&YkjItWgS*_iA`rJ6&pDdy<!XjzUOw%I43Caj?^s5~0QUS*=Q5=?@7y%VUIe7hKCFqNcEwK)57?Uw8DkZ6D?3lqU|A_~`1C69KOs^>6edh<o~t1W`-k=4x2%?klxRyfNC$KXHtkKC%-TUP@(uPbvo*@GXRb)x%HVE#v=J@^-^5yJ>jeCe*g`rD+fMBW^I;q{#tD@sq_0gER}6f)??Pl__X1vRadLRWT<f(%}R)z*f&WF<mZX#%%1Z1#bRc1pQa&&q4K`3EifVwF(*uTiGJ(kO_y*fmvaGBqlNx|H_RWf^xlrgL{AFTyhF_KGcv}p-u=3VW?8UYD0cPue$v~<~~PSb~3f287sg^ocSs&vHWea0wjz!KvAjBe|<>I=UEDhfmGLRqy0rw7vq~M9@rF(HvhFu9k+H|3-r(XXq;D_OlOBD^XjOTeO5au&Xl1z(*dk#<C+dlpAL-oD<bmt5kZQ+0I05P)6)`|j#M?z5+MHrI|-2pvBPMJo{{`<4XDCw@%}mo^uyb;D}k>kh}k%^62P~jYN#o}T=O+S<`={&D||8714RBNBYRL0aM}Zrcsk<2LS%yGbIZpILFM8}-K#$>W1E*PhN;Mn)@o<IM+ftvwPfr(QYOmE_3tqgd&-a;F7`0TiP;L|C!&rw?-0$PDQlrK3e~_`2bvw}$SerA(h{2>{BN!56uD=kidD-$+1%7HS_ee9DFMAAbM-jr)91)R;1=^i_x3C#Z<7fTYuuG5!exlOW34Swg&q~j;I`N$iHg;J_#Vv?0vCm6U)MD)=3RKMXqlF&x4jC+|G42byeRVSaX3fpn1J-ytTjaS*~a}(vGNIj`2(NjILk&&uh;WqtJ8u&eO*apQHaVZt9gQz`csdBlP96aQ`OW&0uk*~4NW>93Z5dXFHOu1Gi0*#%A%Z*XbH%FLrwIva%q$f?>Hj`N`CY+%_L8xCLJeIGs|Fo2ioD`;D2PHaKpHHJ*+LRiid7!k66KQ__f>jnS_z+W{lgwGk~7esLY0a8I1JcO7}87vCRXIgSf4)&B0yGDrIsAc-qp_sDfm;IYR}I<yc}`^fN5bpaMu2W<+5K^5m7`Z=}Ye0SQ6{G)K`^0^b*{rKhO=@&7n*(LxBd4qEM{MaG&r5UoJoCOE{|A|>LM+Z)#OkYGqk3%>lu<#iQ00fG=PZEV@QoEkh7riT<3co0Vp=j5?<?<J*cbkcLiWbPY>MXXrbaKSy27_C$7S33_%xwkZ$BOp}1<d2X}K!0fv26i`rpd3eD-J8vX{NQUy^W8J$&>EsdNLvmr<WuCl!S?g?S1ZBA4v>Z?1QQmSOW#3&70}NJS(oQ8B~?P`a%1%o=x*0dGTa&(Mc3A=RJi)P^1dw#C`=vc#>%a6q*Hb|gwYOu;vK&5h1rW`Y=mDPTT&zCsuXvk-g?Awjw~FfRuz<S&{-2V7lTBTNYPfWtvxZi*B3LhpiGHs*FY!U>BhlG^01gx!~$OaEkF7=_de|)uOt9qI&ZKO)0$swu8$g_zVgC0J!{gwp7qI^U_@)+q@7OiBJkpgqh=6jEQoNoVR0&dr<~Yg!+TEO@UMjh;5A;)olHH~U}XqWNRP>*ZTJij@KLzrC<A1j$NTi%8_@bnD6iPStsmifSzx8-vunqTIto$qa5P%a)dAiYS9#{OdMACl8pC_7ea~$Lqb}P^F{mt{$E8|y!gGX~1JECt1RCmw5E@LOFsIoxeMd{;Xjc=iSo><TAj!o<4Tf!kGIAAqcdbG3B?DfAt+8EFYsLlu^0+!-LCzA6&-!gxlaC1Ea1fi(s8fqV0UHj?331Nk)=KS}iapPVPK9|SINcrxYey8+<1gK)f{7bx!$}!q1Ffi_#K{7v826^XK$l~);50lI-L<bj$T*ld2^QOeuO<(V0A0iiCgxLsZ~O|;{2p7|V7RxyE#pNNAq!}n1t>=|Z#ApG?--1J&TID67*|R{`f9;nV6_p8^Syn0rY}TzPNBVzj9^*F)=-0EA=$w+5^Nv0`H9MSX-{xI!L#O8*Uq`pBX>`yVeJebhS3~v)#1_sQ%jO@QSL&vO~d(iPL##?IZLvFF{*k;iH{N0fMlXaG^dyxF6$z6zIc--pZkfU=&Bv-zf{ViS?^rLbU-cRpzR?evzX7c*J^v63e4g==wY|GYXJ9`{*GWNsxFyP)@1TQu!mbf%<Im-IwuZf$<bfF9PVAd-A+VtfcY2^_dVhd3@1<nl6=xG$ze{`h(IU^xZH;bEc;2^JI5;Luw|3%@wIno$jdLdil&?(CSTgRBrl~90}mB`lStFMP_&Aw7J4Z9b|gxCGLs*RfZl9$<bbFYJYRU^J=f!3hT>*HwlMcFk7^ZUYzs1oF@}{tEAU+9U%3Sh_*Z=-MT%2F6HYp25pdL^0u_D|l5MzOz%Y3Q_P)9Ws=znNjo$Ab|2dYN7rHl_u#xZlW{fZ|m?AOgP$8qE4NjYMJV@1|IhbG2zth>vy%;`CNb%&IC8;UH>HCcTT`?#oUPcimdnn^*AscBa-VG(|K%Voj!>p$fXBPby5gOPutK}d1_m{{OF(BL>NVS4xHx~U`ZMXFHy6N}qn)2|xJkXqkt<tYmM(2W`pZmE<M|0z4-;{KYJ%9hF4Q49@qoLDR0~jm@-gHyYOQM-E!Uo)e^hQfH^9%<a2nfq)h@O9^JHkY^SHAqgUNbX6lG*2QVwgGuISVRJJK5b%ly$m|diVcw=dnG_HK~Nh`VUBZkRQ5guZm;IA!UVd|EuxqGkVSQA~&eA{UXfM`JbJ@_w##q<&HPIfhOwaf@cre)iVNJu=HJ1*-V@M)kCC}`4Lu_WEu0E3<g_&kS5UUmY^ga_EOkG3$BCwq7&d>feR5lMKYk%6*)}f!?ma&HPQU*vf%4AMQRdrF!r}K7Ri|rIhd4D-+39zSz^(Xizq~k--61;3q7@MeDWzXpHi5ub!QzElz8R*N`>XfCUrCT<%3s=5T&dE;>bAg05tP-UM+Jl3dkbUq|3Jf{$?+ltO}*kZvNu(9&sqxQ_~q;h0iGHp9!-QLDVhs|NdC#-RsQT3iV`n$2{uy<M3O8>fV!A08Bfg%v@BU44hbVDj!!a%Z>PTFvAeL;1kpkF1ypt3wkX>7;McnbDtda5O+cvBn8*gvIKXnh(%;!e`I9HxlFJRZetwp4KAKP<-KMFC8yWIO_F!Eh`~wt3^;>`36TnK)DKxisdL|V*t$#M)M)-}s^Y%}wUP*22XVre_&voAtH+X&n?ID**HX}h9moSJJB4J*8A6Y|>@z<rX2;H^%|~WJO==9-jyHioFA$L*3;ED)CqleD*j{OfcogB2j59{?3Sw+|D&ImqY@m#61ThhyMMI;q+Sctn3OEtsU>9exub!(0`Te(t2{C*Xx@{Y@&H+@kwk$U-qzQ+h%sNFU0p*pLqBDE|D24cHq7u*`+a*0B)A6mot$vWA8`5Ld4Ye3&VCYDv0nkF^d{p|diqLaGR6XMxnRP$N;a&Ii+vapk!8dpXs7`b)3LhJf5*h!GgIcc2qsi-9n?>~eyZs8vt2EVC<6sh5X4Fjtj++e%#$_P*^Dz_~H{47q=Eqgkko8S@<hmYdse%Y_&IC4v_C-E*r6WHQ(~qHEk;%N8CCN~kxi3KJi>!heTy?MQ(L0*9X{lZs|I@Cd#fIc2XL2YF&uw#1A$$w*h@*O3$lwk$Xp)0#$d~xQT#Tg0|0vMN%5Wy8NMDFkrX|plx64A^UqV4-lHmtx-5#Rq{L$IyBw8coVU$8kgitH^AKn$BW=e{N&!apf0!<j^(apnA$HtTXOrDp>w&dH2z;0=(`<8J-P_BE8>hc$iVZ0jmN@065Q#w^3>ZYQLvMe>tfZhl{3<et$oMHMQ9HFN3@u5aGpu=$BHu-VbT#^fHRn01<Y0K`?qWrYp^y`d1Z>Zd7hoJ)xnz#EiNQ3x%g|vtTkQCH3+f0yrWvU4YElCC4n@Lt6YD~EQ292w=5TEVKEl#+9l8gXvck1?q)#O|81(8I)VVh*%giOs0__%1P{V1+0S5{AxLZxs7m3{`ES1t{E!L+^PJuNIaEi=nsmikx4&q{t0XGT?JuG`~AQ}G}icvSe!hahUfV2vUOwKR`Do-Ev1r3#SY0`@>Zmo~OaCq%t<WA&@vE^O-LDnlD2SVHe=>HIJXn^VKp<E6|(?SpVrZ*v#B2|;{5%g|h1o?dwr36Ls5@(C|O>sOLdmu8g{o!&n#TP$57vw`m8QC!79<={nwfMIKxohsvDv2kZBtN1X6er|2h-g@7#$c6uZJa7%a)A*z@!bu2fXG-oq@2JEAA`|WaggHbaXuhgxos*3gVM>R|l05#5bkqoLvBRh|(|!Z3D|bteS@-;wC`5i#dtl|ibQt5^_TFG)th<Yw79$vL7$JL0wIz8hY~A>VkPj^AFVO%5J-7x30eKD;JWC?yS2YQU2Dt#zDc-&CHl;b;5@XF^RJ4ZUs*9g!=zEbu@`j*52-kxP60<}iTcl#XJ63L+$R{MeJ6um`W{65Bx1W!c3H8`Cx_ETSdS6~?31clkb5h~Y8C7D>4EBm?59E*M&!a5@{Sx6k!j~*TB$~}bX+RL3TZkqYV&k?43Gm_F2P;;qoEeKW>4BV7cJnufRHH)%^TaB&)#x(LKyx#<TP2_|KQtiG!x3seLqq9}F}HqW20Zi-k7l<Oz}-a%%DKXRfueCp>js1#WyD4{*S&0+dng?Jow-vWrp<_vDU&BgC)qSB=9hCgB4eSIyd5LALyUXxCF5Ik<X6hw^KyDh#Nx<PgF3eOz#4f5x}@*m;D;Dn<dQH=9>`5|rzUI5l~Rm4rcGo<zD5)fQgbrVIZ=zbzQE2lQeByYspVv^x9VTiN#xKn_sW>aI#tF)@pjMbIkce6X}Ot<y{T20>6Y%%ShoNAuyCc3RAwOY;0YeJ6xmqosmCWB1g9na#IW67AIFd=7yS9Ma0u|{DfJo=@I9EN03|&tw^L*OTUtYwj)|--pp2_gkG}h2gp%M4TeoefNpa=e`Lu_kQ@f9fHpm^z;xiDY2ocs1f!K!97znp*sAklD!CWB+A;433Jo6#i@?VW5?>QRPD?RtHSNP$W6;+Z~yUep1FDi9y5zUqEzp?fyzs?1VrioG}d{(<YScNB`l^&-SgvLYAcbHy6F-?}ey4Z?=XYmTo3g~0MFyb7;EzYgONYl`HC93T&@t%L=ri;7=uXLlSm<arLo%qaOFv~LObm2$~UA$S@<HIrD3Hx2{@5HUO$b9JN6kKmXon^++ZC9>Tgj3C$cgQ0CPR-tmgqlXso%s&Pb`m!h^4ZS;M%I93si;NkkDIbCd4P`PQx;3jfc5VxPd@*}oxMi$yY3abC<Oq-)t_N!5EimrnwDA;g1}V-U(Hcp!s;#mY}xvSi~GFEL3@dXL-=Ey{~-Xo)FayM*)~v+)VhyeTZb`v((G;u{u=W297cpwd^0CykrGfcTXSY;Wt%=IMj=Ea5c8niD;Cnvuk+ZA)x<B@pf{+<qX-1Gqhn?YOllq^^aV1Y9Y8(yc6FJs<v2GH1W{m01ICAh=f7meVGLHYf`%$WcORl0Vtp5RiSlnx*^YZ!HT>?R1Km)!PIKTH8o(_SxDRBxslc9APTl#(&#hEFjvF~nmd(n_$I)IHT3DO9y4<2zR$`^i<U;Iu!3rq52c0<NCxw>RKy~Qa4kL(i<3opPjo58I4KgyrlNxJea6i1@D$>@FK_4uXDw~g#g;j(S;+sgDy5*cweO;LoenK+#biD6pd+3nO(E%TM$m{!eD{+r??@_j3-r3W{RO2vyX-prfAGO7<u!T0-@A&pI%cLc|pu*$N0|uct=Z4n;(3N7sMVdH@bt};d`h%W*DI-|Tx(1zu$xgb_b!!3ui1)vB$q`f#l5T=sIC-E7hA1|zKBB@3h5#cV_NOG=bE|h!_XW<D=mq(vlf9EHe>>HbLqr9wt2-WlGPGkvf6+Ip$dpiuU#*a<Ea>w<a4Si&hY&+ILn6q;;r=D5v&u;T08(+DGj?YtGM?mt6`%=iuoS1nNMY3j7rCq%9BLcUPU&-Y@D~}QjWN~#h|h<r@me`fAvF<!m_gEWhn%@s<G>Lj4JKf?PlT4mK2K(lz>_o}HM$~vITs>d6lsfbvwVdUp=9Zj+`6yQyx!%iE+3cuF;yQJOs=6Wqn5{Zgk5{}#IIg3_2R~Rcf%_U>@G@3>m{`HPQ4^*bJizb6Kmp7)ed{D59a&2iTKvC$^9<0#4=P7Q6<?BU*PFy^h&#Gin4_UaW{GnS+w3anm-cc#XI&s+46<i$butUk>MKTl6HqyH{bi_O?P^c(i`%<@&vtn9!;rtrFxs=LM8iPbl<w~TJ*Wk#ZcdbIPxU(5X~k6_`JeVx;PraJ#P~0^lIzZIT2ypWby&A^SaYES~Z3DL0CFP4iH~V-^3p^4uDaX)(7v~+2NT6a*J;|j<?mt02zJxmT5Ur+glx_npk;ux(a|6s%Q_8>w_$nIxe($qKu*O4)Y_JaGClqR8s$u8=;dPIj{@N9q%6>bY>fkF}6cSQFzgEPc7flg$Ts=TPzz%;@*jo<pj4Wx}~;txq^if3Goic@C8($t4}sYPF*Sz7+%oqDCz#OAFpr4KuQ#&Fg}{VZ9YOnx##WpKxewok!9w)*r2Dk+tXw;n-y(8Ku#6JmPF*(ak0$sJzX!Ai3t!~vH50UYx6M?6B6QT$I2e*Ye1fdMbru}6LP&W6_F<^hjf?eSq5h(*UoZn8^-pyF$}j={b?8$ok4S8`?^oz>pv>(r|q6)*gOIxUf^^gjrD%2XHZ^o-14=jDF}6;f@o9YPd-P^ejS~%xvJF(q5Ls_DiT0{vgbAL=JzP=5N`U(;v#gChw%Z(lxHhn`&UM&q&Q#MOju1`n>Kbi^gBP<cE1%1nyu}--pkxWzwB)5ECYj-*3EdowovSEC6HeI)8-!_EYQrezu&9vf%#fEgf5C>V}Co|U@$iC7t6iXHQ45O@CJtw)8r_LLKq#&l_SfH)QV=9&n)1Y2Umm+44#1@?*hw8A|t~}GS$mmlVI$bED-kEw;XA}#jp4paGdno`UVoH1j>&k2e3R2Z>+tzQE|%EoTg<j8cD6X?sOBCu#ImjfounEluMY4pJdCT5<Or2WNF|mgn_fb<Yz%fq8%MhB|y;*E=D70ea2o&M>#sNnN&@~GsjHl!~^@^r4l?~4xSwynBWr!!F1DM0X`D^*b*31M**oo8ifsqB@#I7K!nt$u`KuQAF~dMAAzO$%HlxeM`wthx9evpM)?=|ZbO4!OWWY?Np6EZ$V#^#ToY7xe+NVD+4x|q$pqLHvxE`NrKe599~svg5lS;gbZof2&j<A*!PX~*QF}n=vX;4T>j|4M%R~bqaedA;SQPEOyZI=!whC=nWm2Tf%V{N_0s~e{r$8uQa#M^Vxa5jj8X0;$4uVZ8#q6fv%5j5T*T67l5G(<TBe5hskOIz;k#I*Trq;HYNuvT}bB!gDToTQjD-NG~gyUW6ZNS#3wd>&b7_gtnM*ZwuuSWByM3zB1PJvjZaBa{`rnMB7PfDr>B6tC)nB&LDIbSefl#CV|mz&$Rz|iEO>9<Y08hd+QxrxSyTJ~3M;p}bDASaEl)CCKFu%v<sm_W2g`Jb;sDYgMKnWD}URgi$a5`@#0st-2WE$fQC>&J$`I<Kc?5a2Nvekt=CiRj=cNe!aiz=h0cyLV{S0Ye?!VqBLdhQs}xCxsfg-l;CE2)a)@ve0q3Y~m*^e==XRZ&F18v|hjUofZZ_`jl*7{y94k4R3O;;?<x4sc+7C3efBGQE%Z$EhuJ3tQZbXd%jV{K$ty>Lk-Il1x`4xa1qZ08)%76tIpbhdgjW*r%&O^Is69L1m_f=hI?3yNUV++B?TNaZ8~q*f033aZii;6^|}LY(qc92$b*R*Nn9kU!nH7`)QC8#&pEh--X=nd{Co!7z!<6lmn>%)W)u(bU^B7hG(@)fN<~pGNS=$~i`&QnDT(uJoh_XZnU&z?{?TKK?KTa|_GG1D+`Hk!Cxnj4l41Q{9tUjR0;<YzBtq~^hNulJl0^ea?oLnqN(TMlk~J{2sH-XP54_N(H-lQ$F@6%*nzB5Cv#+hu62k88?wyh<H*Jzr4+)0F;lZLpDFQMAJObShy0-Hh<=aQ?<iZ63h#G3AG$^{uhT_v5xR$lEp%6_O2brlt9b?oeK#`1wXq4W_ZmzXXaG{ATXl}D<pmCrmK#SnQAoGw&sw5KyAYW4;Km^}+Bn^Tt4kFN4pgbZF-pxd{s1WVirydVoHfll3@P(<%1!|RLUl<35L1h4WgYLjg5WFfCXLYva=<?_OC4F@rlc7B8u~?8IB&mKJeXwJHY$u;{b5dB~Z`YK%=puyfE_omOr)0K6=nq2Nbp7VzA>Sy3KH8D_`n}=&rynKNggi-09`n)o@jW=3#`m+ILI|C+l0;&|t{}5zq<WDDo0CmGAnu#W_o_MjQHi^QPuY;!w31K4`0{6q9dYm-d{k6YL8632sQjlhw#RM|N+8cgNashVA75m~b|-l}S~<|zvE_SwaK3xr{*SLFjX)}gkGz&t4c}Aw^Qi<nzzB71Mi<@Nb$5FR+pHk5nvj-28YA#!OZR9*PFcZ+5JHdNVx*eYbm;H*Egg*!0v`}cD|gxO^`n}R*-xLW;)MSquA4sx=X>q(r>Yn8xoh{e;;LPPJTw*<0$l~WVlHGTRRv+b9H<ZAPgJGdmzsI>5NMb+%nWHJmniCpYqYTwwv2jrr>d#@+-#^PH)YdWCZ{QSQ#&=s3jRP)bc@U<-i80NIrf^Ic%sa(7CxqOy-+9~qR*IMppi{9$3%@Bn8o)%!1kbtXiys^BU1zLP3PM$)##HwhIw-zhQgYyVPg2!66Fb|iL<ZUBm=9tY&M%rrb1=2d2cfH3f*79-#c^*xETRo^Or4tOaJV<ctHaEnLx*W^DmyubM8sehMB>-iK0z`1a=f0LJ~!i%W_^U-fCO*z5g101V4^gv67IGpqOj0etK5{J8P&8k6;K2?=@C~BYIR*QZ1#fbvo@+Q7aTk@XqY)R^Q$a-hbyhot2^rq=H&U)s3Y*Ott^+w%nVFI&9HPf>E?J35xcCjl=Ad1ms+m&@eTjY!i#$9#)9xPkTg7+U>D1G-nppG|T%L<@;&-HDDG~r_P~v+t)&86sR~+yAzyv(}9+kvRDvhv39~>)UuTkF&sZp%qh>ew>GoZws-m3PLo^|h661{J^SWdbV|QnpfU>q)U?=gFg`;|rY@+KS+;dCpA&4VT;oO<S=2yXDBG9Ry2wnp#Tjs^7~QdU#@3n+_Uf+dj?_ftVEfp{i3!K9#@cNY6Z6zeXY=3!;^n=Nz@bWQb5Lr=#2)UAXn$j^DPyx~4JHr~A}lyWSa6Uk0<`yc7=J=S+1z7um+<ecGKd&pL+MC41k2e#gB7EBPd#w&bpP68I56&v9z}OzQJn5nYR5z^s9rZdw&-prNTIhVTJ~t62#TUk2f}RBjT+U*0+vW56F&5vrGB<b@iyrV*R^*_LCJpEoEMOU5L^qo-pgj!RcZlLDUHJH6iJQVLr|y6iKr$@ckbb3$*`~q7S7<uyK6b)=cbJTEE@bMh!xq!k)dIMuw+Q^l>uR~@IQuqjKg927F&;@K5E%xxOfL>u#|&M`lHcvP-pEqea9?Pzh-dBGAyEo7Zw*5k<IUyBF3xTd&c$@5P^;!X=4qt$;fG(oj(0FN4LR3uDoeE;&OC!qPThL`s+WU-Vhz0mi;iS*$n26g4Z0PD$sP#g6rq=YGrcda5%BKb`DPbSa<rX8yO6YsliAUBb7XkR1Ru|pw+PMfH#77LMeKVW-^)1_M;gaxn0VC`QA_X(A{Cb_V)3lAE7&)P&(+KjL$g-r+g@#_FT$hVz5kndFlT6+rlu~I1@|?qb|=rKZeXRJ)XIf|3!%4oHx5`e0JGmdz3Fyj_|p;QcpS%MIQLT1NKdTsur<@qlI?C<^cz~fcWu3K#~A30R@^slBOzSr3&ntEMO>ggTwIAh<b?HwLzgk)k~$8Es3RdAIho?od}IJ)D6l`5hRKdxIn}jumJO9Vu>J{CKC3B%b4O|!yC11LQtbjoef53Qz6PzD2%etWpF=(kb)~)wQ;sh<br^xl}fZRc?AkehZEt>R+#X)Q0qq1CJgfo>|yvRw*0*qX1Dp-s{|5O$Dg>TFAUDJIHQv=(vQ(GhT?l~`S$k$CG^)5)6_kTO9Mv5v<X8I+*BI^PX#U#f50;<+C+hb3R{n7@>KACW#2;T-Yd<r6N89CDS*(htp)nIYx^emd*wyfQFPFm1C@eCM0L@G3F{`$3FCBFCTcybPBt33G#Fre>+C`mVxFxq3W6=`21W4MR?8TSu_{xAP1uSG2<-tv1AgwIFT0lzC^<_PUH(FjZ%T$fBkcdU*WkPG*h_5wI#54H_!7DI`rrp_5y717XpI122$0F^P&KWlHGuuf836U`V0`i6d(I`XC5Ve(d`G>wl}W%u)!<IRdSLKO5rqzYLik)wpDo>-G4^wy?m^_gDS58)Yf-F=v4RlSF1n2<S_jwKkF2wUdpF;Mr1jR=eqjE<9KsZ*%TLehSapl|_$g{2KLv4l=54+(=I?E@{xSR&-Lg;{_8=8k+S)W|TM~E}$HTywr($KWnh|Mm0r)4AaxcbzHlb5F-V;NpA!xH<%4X9Km&m{>JQr2i*&Gj)Mz}DEjd_Q;Lj!3t5)=5E!(PxPP_}FoV;hJTQDidjvfSR!IsY6E$AYr3h$^;i#e_jyTu(YH$Vh;sTI*Cd)=e5JpIR#-n<f@aLGh6=-~g63umF}A(0~XWQ29|wwTd9s2t2W<sC6{}paNo1D?aY=p;tH!Idjf9cV}fEj2@d^dLV0!WW(sd62i|fP+<E#_6{8nvjR=W9G?sP{A@k~7?%Cwm0%M7@>zoSDm4C+Zsop*^f8U;3$Y+PSRRLRcHH^igAQ|cE{+yUlz8w?aMY%57{J!_zrDC0HzySlt!uDn`79?~@)%6#b*s{HSb`=nmdGr|Pf1{4w5VdX3SQ3fil7UqG<f+jk^n)F0Mk$aARZG*q~TyJ63MbOkn}w?!U$AK&IM_qI!u%UGKgd-q5v}p7ytnRkeO)$hl1iTP7Ci}uF-P{u3rur^z?Ho=7yLZG`5lghx!|}E>Jq?+Jo9**Y!?!0h(Q@v_u9Ho)9zv*wy%hf91~3j{KqypEJ5H;7Hg8iBC?ZVX7B!86FG(i55w94SfeO9^yl<1H`6nC*&z=)n$JkGm@%b70VKix4cym=&0lIIe_TsrE{6Kj~#g<8H*G^1RxB4=4u)cjuViWLGl9aK4D1-q?MNpyrW>;o4>FRI-Bg%h;df3!gtu7^cG(fvB)cExz)0Bl^W2@&$+n9mzHWDV$5Y)w}UW}`O;}#k@&nWq8*x)15K==YsCT>1dcnEi(FAdX~6ynaImL8@=KHVJi#V*Ya6g74DTOOHDb3lB|4)RxWKr-9>kBZyHWvhS$J!na4c}{$U1gOYB7l}TX!OkDfw0=DDWe>T~PZeL1YjH0+R;TzxK5hX6c1_nv_Dh`aQGrfvM<lONGZa0>I?n{P#~F7=zfBx-A(5=<$^;{Dp`@N5i+**OjzoK`p~@E%I$MYf(!3aT_IxwTBsciU9!hg5bn-mQBt`5kw{>nj1tfRgOxO?7lbx*%%Y4@*b&;dB#Zj?Z^Z0P7#T#byY5t7yceH@{J>t;`?j@gXQPQb2u^P(g>gAY9o4?z+;$xYF_|~CQy2_2U+L$3->Ycr8d2F+t-BbV?Z@@nL2H-Oyrq<=##fi;Hf}bD12j0ms=VD54I_CTMD=f6HNudm@VzxUnf5GvsJDj2P34EC;Q?prkNPN0w#@7=v6<SR05+y9E!qSNlbU$C}}{7AIBXO<=<Y=M~La*I3m*bk-%QGlhK-eEIsQA2Uz~@n}(uKfW{re1?sjUB>12uZ5+}KcnGKjLT<0WtQWTGi{e?W#jxzt6<Sh+$vNie)>uG|afZHhrXar1hk`00pxNzQf<dDu8Cu3A83Wu=pIzEWkgq6rbXEBAY=bf!d0ca(CRg9?MY<+qWTnk4uj+>(ZAGD?Ta@Nf4`-QkI6oCk@6&be!eSC}RWLAxq^9^@OU_4mRit(^p+gv)J_0lg9%}`8O1`gB6yUt2Mq~b~SE|Y_92T_-WjKw+%!>7;Fm2XxQ*B0A;k&p%o$EA-1}_{v1do{M;)vW}GIFHVjgu>VZsP_(_)W7Uwf(un2WgA-qf&tM7I|_Sht*t+uE0ps6zcX0|H!oFxY(V{;;t*Wn@YItV+s!ERPDl+r9C-rmfGB?>qvpWg)H_vpunS3*&n58C(rHKwR3;yY;nkRiQX3fD4`fTkehN!oI{~H>))wpkUf6wHD~D(3Q}GbbbJ2Fxa>rz`SoG&p`g9N`;r$mtaV~2BZ`Fs=;1Q)0ry^=1y<=T<FT4XaMV&uBKAT#KOhum5hhiZX*7yjqst9(%1M6qAj4jz1uyIIfM7JSsnN=$8hvrh-+I<=g!&f>R1LonzPBBIgp?&{#!1!h8om;`o{ELZ6ID(MHMkd+fKfthzJ=smMl90*Jk4tIN`XE&Wb{p5=Y~r$6og*Um8a~fLnmS*l#I|Ck76$-O=+!;*eFPsiReh$k-QV2tFli!r1Ijm%kN?{L}P^<y_o9JG4V_Q$O>==6E+#oG3=p~75WIp8QMYQR3H{d<9VW+UzASLfG~-aA{#I*ZP|I4fic{47lQNzUhvO+gjD6J7R%gAi^%fX3J*NlV}F0=s!|7R)5<XF^4eP}Moz&<o##ROSpIW+wRPMUio3kVUhfj_PvU29=%=(00vGHDl{2b7qn?lje|c^~%ds|Ni3WRx^#FK`-B4tQ);~k!gR>}J7?{<9ppxwlXRAW6U#Zy*vN+uDs;A?~7&ufh5ZSMrG3;sH4O=e?H-1$R-3bDp4?KxnpE4@hR7}}%0fCe`P4qP)LDzMOEz~R{N2Fg6ByuT%`(5WU-Oi<-DlQ%@9n!X4A-!K}&45NfL83sC$9`j1f&M%N^Fc{+rFFS?E~j27b;XWpT^z3*me!^Hr`A;sRqKk@{$JWNd2^uWx2OGRZ$@12XFI5`Ps6*oEC_a?t!Nbq3d+mQn!1dR`9Pw1HW=eWh+Uf5QN7T$3`#<gLRw}ny8?V^v#VnkT1o)_hbjd}-aa~(za^LlW7UIH-*Dv948clpM&4i!d&ldNA%xcArzUxOsb8zT&0{zx=;CLFMcSvKXw*I;-81{9>Z#6y{tB#PQQ`U-oZFupr}DpLTr5Z4wZjMrZZmdpyS>HKE%quS;%}(bgSEU<CPC8bSav{?A1Y%4LIz{NSakN~E9%w9#>2-<bzn|3tA0e>x4d3sA+Oct3MR_RhT}pnIrBSY#w-lZQQ$GsSY{$#k(e!H@um->c&mIM?FMKne?jAL9M0hK_-Lmvk9jcQV~Q|{GY4FEuT8QY=IP8N2hshg&{c?s_kPyV*0HuSi#3m4PGz3aa)+GvI&|Ii=<HuTE1F}A#NSK$njcCz4n{<rX>l(#Y>OV@^P|msb<1t&WGj+DB<J^0n~)k@=k>~v*R=9RYXVm=kRXAF3`jrkxrdVZy{?!?7$1I&2z7sRv8HhpHr7Wyn;UPTI0$N3m>^n#j)549grfXW70pIq)_MY+gi*K{Zu(tA*jndCcy9*W6K-CiXTqgpo3p`VuMRjI1J<~x1=~_e<GRX+#RMS6i86pF0dI~2p>A{4zY~tIBeOw8-8Z>oWQDR<>eR2%Mx3-#r3Oqlt%fS1Zz%%IA+}s*9W%~=hcw5#tUNckK%qS#@pF&HjhmU&h9Gc}lvI^8l6a!!+)9O3nKz4oNg)K_7ju*x@&+gz0=FaXLT^uEZ_N5cmPQBunZZ^JcA^0PVEB}{6lAVYfN3*do0UQ*X0`F_$yiY%hOf)N{%&`(gPm+GgT-tlJ;qgdB}Q@~?16APG$4<)j6ZQeCnUgKgcXMMGRyn~_D(GN_SR&=#zL)3JD`Og>?E^$u}A}9T%EE#7e_g6dr4ye_M*;2c&>H|@)J*c^!f!vL!%?#jN1K_5`UQh!#AJC?(7qQBxS9lCGIy50zmo-9I^N!_9D*QXmbVMq|A{Mue1@Wk!)On;(8gz5tLM?7Z9K?yJ{8Fn9#&B9omx=_vFiQZ#Iw0Cm^LOWz`(IzQM7bIF=ZLS)qF}&NiMlgNj5FmI-!(?sttP4jfF<drm4NPmlzS9|T#XFr(k|{{N)k4#NhCgag2Pa~e$MptYrG;n*`}^P6SGX7F`hcazLn4U85PET7^F3xdgiOD2?XgKYtBN%9aZqPyVo!zW(w0H(Gy5NREbr>w!(QY`*!GR4|id9|j)b-KEtm;V8N(fmdXWO^g5aW_bCrVf*B5}K3(@W&?7a#%@x*t8sP^BZmoQuerE++>D)vLHKbu*9*PE09G#>(!u;XMp_y%qjRWcDiJ+OQp6PV{a9<mT`1QDoM?a!kO-YH@D~>RO7bXYy95D^k_Z5{T{^P;?wEvR8bb3;No{>rOFy(LNBrpj`bE4D<{=X8+m~rbn4c0HjhM$$Wmo#&4Qc629+5Kr65rXC%DvJRC6k48pSnTE59GAOuN-C9^AtmQ`P6>>z%z4Y(hJ<OoxjD5x43RCy@qUHIpe{Fo^``@X=5$-xdpM8uXvEMXw5e(7v?E>y>LaM2}Wj+5<963wxe&Ti0A!z_dQ+F*dhdJmJ$IRu-l$UlGYS%2#$yg0xbwz%*K8<>aZV^%=>^dkPRGh71CAj(-Ci+f7^{xYDHKLtHK$|GXyrZqH~<YdvL|IIJ$qiNlZwD*N4rUu)0{n#ZKA-!)~so3IgivPl!GK=Su$gm#WQv52(DT=cXag2zgs;&o=)F|Rk6I?XwxnP-6twxfM-4P(Uo+lr=m|FV8#DLBj)FTe!*NO;SjM@K~d1RfF*F%)|ISkObq`;ydJ`UN?-ya#d&K;&?gn~F74f5<3)0uu<ow}3f<le%ObZkjKc+p3oPP|~EJF@%o8{CE^O&(toxTuMRz@YFUxBQR+2cYZ;{9OmI&@hXXT+2)QvMo3S^rtWLMre3Nr^;ve*_l9gO%2pKE40w54ov`QTo>CCY(z|)PetR2PDKHsYUh*I=a|ms!6WU(H%4W$%7^m`v+OuzrUR6%oRpe#?DHT_ADkMUVo{jSBs=7Q46}9~s^9P6lj&Pyd3SK9cH>3R14)WyATTuENK79e4-#drCZll*22Cmsc7Es_1&>h$tsn_7VrQbw4NH`~9nh_~w9@M2y4UJ3aXs&o46a9UIn?#WsQfM8jyWYiM|E}fo7@}38(_&{13L|Z#GkyTT_Ck`vEyTfCPQw)G^5xg+%UR4U)SC?xIQ%7)iy<s;J{}c7RU~KBhBjBG$%NX)ke*xuc=hupt|N-N2TrYs+Bv$q*KNpk&7d?|o0K3;Xara(5Vxg%v@MMNZH;?13)g^cYeQ~#2B7bk%~*W%Q$J=5Qd<x|e_z?0c{uFY1F)>p8Bj|Mlaa6+YWF(CvykW+9d5cO!8)S^4WxOoB$M)>{)luJ?#`Nm`-e(cMa&i*WAYZ`(QE3@X)Pn<m|c9<4bX)Qt_H-|&aX;tDSS<)OVC8s&TRcq6r6!;z=CgfGsT#BXnU|l-Y8<?M1>k_jRI1af3l#`?7-pHQSy7nBVKCEco#ia?B2%!k_mO5nl*vwyLKD~@bUbnUfIo2Z|uC@(J-usY`b}Ht-13d&_T(oi}!S0;`~FFchbx~w<c;-mMf=K3;4+J&QvV*@o9h3RuMdm!2<xJ@5+=q(E#=o!k{$m4oLmT5z+t0%6S`TI`RK|n*^b!du=S09gFoRqT<V-2@<V=)@zDg4VfbV7p}vYeO4)e(N7PkI}DsBg`)gPD;|B0dLBw0v}lv<kr7Iv?GRXsW1+Vv07uA1uIL?w?M)Df6cx!s7>d4pOy#ZcYTK}Eu!e2o%X`Hp6El9?U&B5M>)6dqjO(#$7JxG-@S-*uwJgM)!nw#Wq_}@)a8MG@BdX##bjF$q16}M9)p_V6X+p?`lD<%JTD)r&E%C{J;#*uAEreAi@tY9sj0z_5IxIjfpY$c1laB`T70s9q5i+g@^JIqml4ALboejBgJBA9|uBN{xz_sYvZ53jc<IH%8M#^_}S0Qw3+j=rEUo^BdtzRp9=05p_UEx|yJwij4lWRo`;Fp$%%LI2_H!HgiB|mn83J4UradWvUn-_fT6bpsA)2$joN!bY1^J3OyO(HXsd0E|3ha(QZprSiExtq&=$>1>0qe4zvfPvBogX6yRc{~3fg!MR_0AHP(ifLD(Y{^dWr1S!R4%|*)(hj^!Kz2Ww69{tu4uO>e9S;JE5TSG~U+o_5s^cf=+jS)S)}*rsKu3}v2F5PgqnN15ip`kB*Ng|LDZ#QZi=U3XSX3OPoclrGNrW=5Ko~>Bd@!kN3vzL@1d~?1T?wP~Y>l#4Vu1j#RLi3phciKL0E{?2j+KL&t5p?r1q=;jThnoDjy;vuKE5&Y71Xy(*y6%VzHr9GXq|_y&;Y(trDki*EdT;hFc6%z&I>|Y$TKj?BF#}T4t7vMpG>*L8z~VF_jBfF9`;L+C6k=m1vq7hQ3aRd$%WmEDs1B&;yUn$3B7w=2(vB)&8N#1r~^Ul&mA?7)nDoWyZIVd+UhDSg^PHa^`m)m<5zfMdB=C$j8r)u6X+XF=8mcJ6nf^*UZ{o|0YYX&PuV=ds){2~L@h|0Taz(2CzEk8fpyxlg+#A*_UpWk4a9nmUmodoq%=h`YD4=S;A*Hl`Nfzqy?-85*iHTce7fG7&xC16gsM#^??%E&7MDi@=8{CBaX|4!*=M@oq2QDjK5UaTcjxvv$3jIW$G!1hP33iJS4cvjY(Nxi5@NG(bNvA?vUpn+b>o;2I}INbwt3Rp(-2kr+#>TM`Y<&Tu5<$UGzRn>21Q>lFAOi4B}{>8Bqq%v7-Hx>j3QQ`P+jsC0|xUV*ZM60JIksdoT|ejN)P>V6Pi{bMl6%!^-i(O+D&~d-NA~aq+!vC>eI<nOy2*Sd=MK~h&J%B<6!{ww3Ct?5mgf^A}uO{a>C#zwLxMgeX4l;JMbK3v~3Fkkd<;rB2$=TCkHrJD^o3q62R1Xq4uiXkq)d~L)Hh2BjzJVj`&;&Ab4;&D=xmPQQ8^tC_b0AMfA|tRpX;}{s3)Tj#`b9_V9odfT1YMMkfz&BH?4)P%r=utQZTgIksSs8{V#BvJ+cFpjvYRQdME}(xrH4a~T+O42F@=sZDLVE>b+$sH&;9G{N7YO5p_?@;>?bPS}mJ<2W|8!=<|$GdS<Ypk2EgjBEC5v%cdE<Ax&~+cBT6d$Nl1RcOxC^6C4;0~8BDOe;0sT^TIF4Z7Z_0{THez%(<nc`Dl;esEjz`|-;JDNGdPqZqNmBEYuqC%MbR-B~FNcl}au6ZK~iIkYe$M<MuOsLkf~&Dori2J$Vt_jF}Ztzz(ohmuY8pw?LAZNl|ILItEYG7L;!0Q8=yNPB;CZS8=mlfh`eA>xUZkE4h|&FsZN$}aEkX+aa=EY3V)vHSfW@%yPt5d9xD(g%HSTeIv2Jj1zFf|x^1xp=JRj>;jhePi=wmYIwaLUH61P0A^^Lw_JXyvOhk&VMIbfj><`__mOM>N^F;X)HJv1gNlfY(%N2oIG>!{g#qAWAP4tFX&L?4~?Umk7L7k-U|4_tlGjv#Tt)Dn{a*M@1`Y9kQ;po9<sF~R*2#5j+YVc$+<;KdBgK)3K5=3N=3wmWxNqC15qC0qOJQLfD7HK1Sdig=)F-M7d@a_2mH%aO_s5=%GdbE$!R$UYrLrIVYB~Jh|6+HBKOpfuWI|I#5x#Tq2=_RC!`%>PM;8LaGo+D0_o;-$5^qku{k*;^#&p0xu7~9wdWH8sfGe!D6{C{Y0DUJb}t)Io=dH>0P~{Pp>tq)mqzEMG?8rt5}k{o6GUSL{4{GHO8J;!&}OwRxQ7Hfgm9;U*mbd}-~-zjM7)%H0>ll{V$woSK<s=Cr3Sq)hr9))2yJysp>9tP@SX5-4jw9qH}r4!4V*hfJZH~HcDG>qd_@|R^x`;YC{|pgj5SqBE6u3QwU41{2?gs1NEaYCcXKc#Km;hfr*y)cM3bbo3#@#c@HZDks~yg+<j%QqJ-uAdEoCB?hIt@yUE>mh0wz61-3ag3d0QO}0p3@3{4T3>Ex!t4S9AwK#y7!toXZx*IT(=`b&(z+VOjbatWN2{i2>5)geX7Z$nlGYWwoAN-M%wS-bVL2-Nt3td8byBYBfq5;5ed{dhT0QR-$!C1+J;o#S0|B!^&_>ou6)0vITY?B*@X#@>V7bLmPzfN!J+JTwrlq-3rOx;gA3X5}wqcj%|=VKRmalGt$S>8uSm7eB*o<9vOS?9qVKnpq%8Y$_olC;);}CJKLUs3%j+|B3dw!RrRrOT|n_>uIfD>S}vpj0>A1phgWZJ;ygkjkc5f+KEyjfUJ)%4k&A$KVsx${lm|xHURl9{&)gv6-GU}oaqxv)ay0$D*B{lvZI_nU1QVzSUx@BV;Fr*eNOmdckBw3+Ne?c6yA(J8h?p1`S3FE?OfW5r-S_UHiC>AI^i%v%&Hf4-eB8=%^f+=4{Tf_J4iID*sV2=Gy4Y33qot${TFsbN8j&h1hMplGY56`v7P-S^kGph|!O*=}B=524h-U(Ovp7cqNM-U+_6vnxD+!hHQP@kJNi04mO!pW~38o{GDbbtDaazbv+sbeN^>*EjQ(&x4P`?}DDd?}`tq2UlM*tlpMZ2l}A-6!z7IRksxD9x)`ns?K@2*(;&4FNM@*`&v*62dKgAUO#tDxid@G4_}sUuTzrcgzlp^~{U3ZjH|@je8l@TVMwHbAD{LKbL}nL#958+I(IaVxT<Vk@vvL}F@B$pZf1@PS46wJhZ6k}?Xq#YjXC@{Ue9q!-odq&Ff$hyVFlwYc@0(>rdIh(c5;BV~L061w@4I`nX%l3*!<psZ{hT?FQc)`;U~)B9z9vb7^Roh0;w)_xP5NlQDo32U}C!y#Cq8uYp-yR)~rxO)61irCh>hKC_<XD`LUbKI)SGZ012duX+JMlAxoFRHhdSq?N>F<=c0hw~yk_E4UzL+dy(oc!Ov(u7sdD!;h47SMnDa|M7^fezoh820z5We5eVwxE`65s<c=^}OCkB}DXDXHpq*SZ{iR>|pM5zZKq2J`;(!GPRyjrf~#=aTpyEUfNOcmNg>gMa*OpbfGa%l9H*dnJ-@1wAtqB_x9>{fPKDUu%u-O$#UGon(YvOfYgM9e@kVx0?&H=B?0h}`ftPz6Q>F?zz9QDnHO@(v8eIcjicOx`bjLo&N30zY}sw=-7({RiZ5IZV2`UEvlK2<D&+k!!BlY5mSj%#!C!zllrhvJnvwOzc563fJfqkeiRptB-t&WuCgRG!v<RI<3#lVT;+#{~qglKp;FE<4NKw-lo5Cm0cCAy8spwF%*W4Lh3$tXHYaDLzJw*Q8sQgcYN!J2f?9#7wftAz~q~dA+mou9oGDzP3Xw3y<UjEO<Y{WkHwGfJuHiJse+tkgwts%dM(%&GHWJw|_4_m^2d^oD%>a?NnE4kl{m!&~*jusFYYw}Ah%qDk=`CK1sK>lAKW@EvColEcn)Qn3R@|>1&=nA@kH2%r_&2lg&6qYB0`V~U8kkb+SBi*mTHVTz5{ln+OQi_}oOX0){cfgyGP4T1>Xm?&|+W7^L4ne7Y0p{V1C}8}Vy2rL<>{<agYGs;{|8n;YWJq696ew!ogEUzWjGPVycaP(jjYSNEu@o}_CLENl&%=N$PeO>kN{=?$MvXMmMU8j{BJ{Vtb0u*`<X#%0DG-7Q)n@7Y-(?CnS|^<EqJ1%Hur3TPmIMrrh6@G<f)4E$?Kyx{WUrNQuZS7W$wJ`oThSTN7HeAKHc)1-DB`SIPg9}ga2x6}jI@p6?*FV1t8`jb@{61l8-|yn@!GA*@62_W+jQvfJ;*`8oU>C<&Ap9hU!S^o^ZE@RkSs#C5!2N0c~1aBcw6Zzn0${@{7eu+BjJzsEh~jsMmmn7Kfe=&-pFAkqI28;3k!&pI?+3basl941{#N+^w7fIvS4#UH7a22Z$6I-mrxx-{xcCeWlUN{^Hdj&EMPQj9yR5)N|QHirG?&D56}Y}{(195Yr_aMM;GOOom!z7YB{d43GMEgCI{G)cs1PBArSkXYRdUf@Jp)dk6t<j;l=e*kZv6BTA`)|W5<*YKqi)K;I9D~;bK@g(;OB(9knC3Om?yp!5|Dufu2C)pj8|sW`_UdL2#aKGmwF@r}?0jZVvDcA!VGvCP1=AKa}<P;byVcBxSzzklAwEhUpNwETfp|J&9pAo)_AWT{=(BIKnbni?TpW#me+CF770vy|U!;u7!3&VhvRx@FdDMovv*}>2ww8<V&kYIVTsA+_f`D82dwF^e7<ePq54l@2Q|j@Bt75hNL5j|2_b#sNv_o5Z&d$G`-7nVnXUWbEop#(0PnpTx1n!`E6qE!sC4mkeKP!Z#l!2!+vNGf6oTpqoTn!_!6vt8@xByrWwY&S6OC=X?K3mL`eY;<jY-t0cBYO_y*t!3l`*Xs#B9}vlt#{_xz{jN{VMS2QcD(={J0$sOplFt7HZ((X3Dn56;Z^pa>}*+-`H$7kae7_u{u7Z&DHAG+5+>!@dcl<JqcdlpKYELCbBZRh4ae{`cX2i}K4{qx~sWNB!hk9ctQ5AC{<_E=X!e0Cd6uhN3ZeX(ZD_@(X<J>F_W#AhC2qIJYPRh!yM_KSXFmtlWbDLFD>IcL>KfcsZFE#PDL`O%e!z^-RsIt8KBQbd3S^3Od+Twx#|oud`?ZPTC=F1g6$j73{xYLxfij5}Qv|tq$LSPa~4?o1kcnNTy_?T25dBr@aY0D@3PK;^y0AgK8_#>Td{3tD=Dz6xaROX|LH~5&y55PlKNecJv$<br>c26N5_}j~-k(e>C{wLI1ioCt-;g*7BII6&{ZVeZ#_r@}@ZsoAXF^d=_La6mEXM#2FYN<676a*b=v$9M3S0q}V@)9jo5BOarAT1dL~(oJCnv3p)VuM<M0^Pn&e>?I>c;05gyiW!V)TRR%p0NtNguX|uG9OEKp?Ii<l_Mt8dEg}YU&ve1;v4*9T%TMP8_bfFCuSPj}_*`Kvp(Fv(Oy+P7D`ZTIUu<>)Lgf@eL@P0#Ch=Nqah$sdEaWv~_Zw&)`b#Dg(wOTM(n1ibMei@(@Po4@-4*7v<xQ%1N83$qCsOBbhG6m`Owrc(p9k`mRva<#1DS+lr8BuK%LE>E(`fPwH)OIuKvRx?D`AG8jSB|tZnMoU2n1;7wehT+I8H*`$p`ljr>%8F?+HyyFNwI<qjLSzxfG|p1Cr$d4Ik|M|fl=Q$i~XcSGAlRS5gk%W*f~5o{C&^p-v4u(_zEB-N)j^<ArVuefOv8fsL}1D13?R~GBtI+nczWX)(|Y%S>Y~1<;qJvL$kb^jp$|=f2ahG16cxZsw+JE;A?|J>Z!MVldw9Br<zcw+jLevmZv9DGEF5)z>-y|JQ>X}4piT<La?ZZ>zm09>-(_;lT%(28e1vhM|OPK{AeYd8a5i7tFH>=T+fwp)l)>85J$z<hEE;h@3X*^;Rc=>B0P|~{@`H7czgS87-N&WS2bV;H*Ae5Q%Vf37Vl>W=rP>nW><nlVJZiC<(F0*z#Bf8igC$G3%KLXoqf5mYVC(96i(-D$T@C$F0jbkQ7Ew4>CLYg#ndcBID-&lI?G4}^oY&Q6SWdX!NUdi%oQ}=-3dQ_Ju2n_mV83;&a)YojQG{&Pb!i^>Ip&#R+z+c=&5TxrE^qj&NuAJrb$Z5p($17Yfb^ZyeYrD>6DuOFz)X3t%In@ao+)jSqJNfkby{%+=wmZAl4H|krUQQXH&U#^8qwew$oh%NkU5EjSb9-YPo6C(&F}zfGL5SVd}D%8sP?K$jY|cGx_E~gcf*FV!<)kZ&zjQ$rtvN<O0!VkeQ4L&$!LCh|$5tHdKC)V{Z1@qF}3n0w5!~f9_M9U60gCn)cl2NB7Tow8&$MVt8K}MND<8ot=q@*AmY3`WC^qT44vL`R@IK5=WDdTO<JNj^tgYg#dje#ytmJDuJ{KUvqATHDz7cKDg;Ry4nW`msnjHI@o}JE-<#eDF{f#1VW?pKv3&oULa|2uDW2R&!&m3ALJx-k|l_3t)nI!#aMpoo?CQjH|mr}Vz1(oyg!NccTLm;y~6K~4V5Zh==u3^3l%tgqOWY3A9TH75v5K(7ew1u)xk&iNcmj`+<^LHA7l^k;ps@GzenFXY+WF;br^M4L1gCrN9RoqM_D-sl$ym0D1W@URLZ4DCe`8g^l$XR$v^Uv86aXQS4UrRF4I9bKcI?RP<Td$-VLf=r$k{SPx{EA-kq0b$Y=+7Wr(0kLLs4R000%9$tEY!4k6ke{Oq5w7mRFvF??gf081qe<`J$RfwSxeIPHqdqf55us(CAkr&NkB@`_qQJM7Nr7{*v$eOf20i(mEn>QVGoVonz#f4R<#=Mn@b{tJpvGK591J&{@uGswabv>{|r<cS58L?W&7l~M!->BWu&^cztnf?L19m;`OZSRl=O<HLQy>vQ8ccxrDY)gjz-`(6t4{u*!p0jX7g`2G=O5>)R01ngwWHB#cTr|sw58l6_1mENyF<lTyrKP=uFU4aGwP|0Pj7(+lWCL?VuBX>C2j>->xQsfQvJVfq=n!!Dz_yqh%(SngR5X|BWH~{fKwBqHKyuO#tQ_gBIAGZCoh34w9Uj4bb%mSv0`mL`e@yef?6}>ca4m}Ds$R*_(_)5j-8r2i4tDMK-@A{;onOwgupZPFPq^+kE=l5<rTi$5Sh>$IsuSd1YI(o+1!<?R?Afjx_Cx&o}K?Cb+KQU_wr-}ukg5kR1w}_mTOmYiw{Jg?lQ2QiQlRP(T^@7somv1$4u8*};<1o<iDeO$aPM~MAS!L-%d<uat2Zq~GM370X;2UxU&S1i~N%5mfgo)2$EFuv>O4^J~jZU_Ua>79+pQ!j!*QbK7c{0Zb07DxK6<m9ceW+tr!~8MI$J?C(WdL*|UFc=}7*7pwA7l;q+d-jCv2Wt)2g4yqo?3K2CZaJywjYCRs6EcNtC5V)+6%DAGgc2E7V^?kUQ7^zytbF@D!t%2mu~d8q(x5xT;YoNSc{`q^2@1U|Bo>%8cWE=ZUa;61v=(Oxm1r@bwP{W(u&pDseb@rIXl|R?mD;BU2T3!g5W`SX18O|A30HVn{#Qo<FY<9ws{IoL_u&F^UQSqA5g)X15m~LF+(416+a<5>>{i{gGagZ6$!x%!Ks--4SAIEK={O9+i7_qF}dmMXdmgMrZ?n-AUoI-aUYi;5>p!WMUmBq3i`Szz!HNc@S=P)qy<LN{yGBu(}h8?5F@Hb`~)$$CD{Af4JefQTYw-=k9Xuj#|sJgWQtFcj3W|z<AM$qDdo+j@6NK{U?$tSS_-pqnd)bU^>P;O2pJ7p^73GTk!wKAy}LFM<Ax|^xzjMw9Kh+tvh<!<2JxjGeEE$?{F|rZR5b|a0Eb0<%_0ld)rviAwvrRIo?@0tTc=uIkq}%-FeR{eO<MqW3Q~mbepOSoTZ~5`V>k~K<$6rnO^5ZWdR$5b7CO5>AECa77O_&z4xaJ_^=P!ld|!*|Zl<s=+KnF;agMP+l+S(f(obExrXDb_rB`9~=CyJK5;A+K*<2)XKVK|LQk}lA1FU{n{`lgtvVG1=#tOga*0{EMNk$rWzT|kF#>908ufW%Lt{@&KdTFK$tIsGIyX0fyoCNB|bFY1yuCEfcc7g_^MA4NCnn<w|@F_|6xJ2AJYM=v`mZ9HqfwmFO_Eij<i4(swSw$y$MJLmHlOC_<kt_hq5}y|dZvm_@nV<=Ld{3)?G~5<601*~qQ6KyA{i{1v0&WYhH}r(Q%0isZSr5Nm-J`}3kVEQtSvY!bpzay4Un6AE;k(7z$?Q^p3kdnW{ZW3kF2Q7RsdaGAIzP2VSPpCS&cp&p7N)x3R<nK#1HrsSW$e064Lb}be?nlp2lG=_mr#br%PQ3Ay3SeGBS>dS?1?yN^JTa7ZZI#knPG@ZhTH#a;NU>L5|pg<qip*a0vZvcw7rbqQ9P*)5`SZ4eX_VzV%Ss$<Mm3v{3@CNJ-)pS1ZxVN)z-zOj(Do;9M%-FnjXT6SsiADso*#R30j|_P$tIk#Bx{pN1VrbR|{*^v`_nV=E{l@`aBv3>xsDa(W@4JnjR!YHr223_;2L=h(!3KXCKBCpC7~VrGy}}G8J;N+#36Ui3?3AqA2YqRK6#ohq1Xg(PH+R&y(3bb~x>INC=4G^pPxgJ&fPk?5L+;Cqts%CnG&5Q>%j!iqx&LS|<5P3{}~1`7##zQiM}LyE^kfSu9Cz8*c3e=8**vK+kir#}RsIh7mV-ykMJhY<RpiL>tk`^OFNN<aQ58_5z)<dyEDuhhRIY^aj@o@CL#>WpEE-#F6Jef+`zPh1twBDh2JL*FqkY6EfDxVaY}iC1Yt5>cCI?;vi|rI$TQ1pL9qHL9UAg6-JI0W8uAA@KYPvJPWN1D>Zym^G%s^IW{7#j!$%Sd^v|bBaj$rQcO9f>=q9xp9rXBu=44z4xEV{hx;Lt;!Lp(H6TZ>if!O!j4EmwpdeDJ2eo$09)DST`DD~daDK`f-_4TD#P4100R@^s4`~9}JNjQAYCKWV@zWb-CV$c8A|p&6)L>>^*;s4AN2Sj&K2!icg_WLtXxdw%mH;<<6t4k>ol5K!XN~xb5pwn}QAWVz|M5U-tQoF|VQUniF2R)$v@B{%LlrAxc(2oYc1yK#J}Z<C2UKfX%&_~;o|R99pPxt>#OSqZpfEFre03j^K{)C`f(%$opSU91GKEA)xIjR;37{)Tkqyv9fvh|dk+RzT27-D4+OnXx9lL_HLv@*1!4Ue{+LR^NI_T2-Q6a>a*QAw-<8+l@XpGk7xzQo_Q7Rf_eONeQZ;#q!Yoq~n#vXXy7bq>w0iMJ4EH4@w?~uQ7z)j%|DJ*oto&9x&GTPTwCk04fN9H7kO50Bek0Ujo$iy@&co&#Yq%dnn69@cX&w8$%u(G&{6OJf?6$ZOsVlQ)4?Vnl{%W(lQ=HjlobjsW35(IP11Py)WyI3$(9QKJGB*d-?-jvEdYvC`Fsn)C61;MMRJ;_vf6nV7p0O)&yQL{C*;0S+PaAokgtfP=EB@gR+0hwjDwDZnKm~xo-Y%%o~mP=K_ng~J3DiCZ1(HLrPEdx1{=%-Nuaqv1e!zi!L+T#q&ILehCIN7FM)_>9J5fV$7JyNCv$!ebPw%%m+R=p*av>yz0qA|0OkZXt-TbI=4gajd5g#BP@5w)?Zi1I%T+{_}<xp~erIYo4MaJEejiZdqXq`bn8*EbdW<PG%xCN*+Zz-)})5!Mg27i9Hj;MM>R-eg_%LvosA_gy;tIdxCd2P!%(A9`DoDCwI0am&;CF?#}5-MZo^AeC^z1!_$?R2>8Ua6=Q8`i33dG-Pn1Pw>Rn2w)B84CB&S*E1QdTsCh25K?fDRSWolwicBe(t!Q>h;^~LWPEI>J9kQI)PDZChT6fXRgrT54;QGNcbBCYclCu(x6?>huX?~pRK?$PZZFpPt%IX#V`<(=*R8Y1!ORk3XW+L=W5paoy<^=%P=JeA{|+=&9>sx076YWIfD)DT*(q;O9RK^!5Lu8b0jw_W$prM;{P{!qcP+mQf+D6P1cZq7McI&g(XL~SqQ2Qq#uyqz`B2X-ex)hds~;!iv~$P2!V>ZM;8&;83|Sdbhvp(<Vno)KOm~n)#}=~Kir29}FfJ!?4{CU0Yz;T5GUA2#W!ps7Asi?T%byzP&k>w(bjqjXT3xDz9XRBZX3<KLe;<zzXGD!t^@`>QZ2QZE?Ge+FISgxSaB{DnXGpsPh&QYyRw#rGS$AG3_=WLdq)P5J)-6XZ5p};i;{@QZnUR8<UM!~(gjdo+&6<XAW#zahz;5zm;MQueX$j!X1#81dTN<M4m=m3~;DhmG5FxG4>&4!ms1qi{)>kTwcj>$&47GY+E?8(#;>Je^^yItwa@99Dg_VN;S&!*1FsL(#hY?hIU=|W^IHW-9;!db)YxEahe+XJpzP_N7cy47eQ8y(8MB#j#G0earG%zTq5W%lCcm}wh6@fkr+%76a;R3f--U?I(v_{XH<zyEaS8dgy1H(T;2g5FQ`9<EXyuXqOaD-I0hFcIH>i0$~2wbh%yM#-Qjr#(~45|>tkM8G9>Z81x5iALGb*t;r5dG7M?L`rMXQ-REka&kKu$yWaiFraHea78FISV~ZH<y&O>r31xuoVJ8l^_S3H5)_NI(ch&D3!ytlp!=ek-uli_h%+1u$*+_6;3`H5m<9@`LL->@f%DrgqVSjg^!Tu(@{iP>}AS-N{(YV-*p=Fy{Y#MRir7Ptyv9wQcE}A8*o~%FkbuRin#5Y%Dzdv_bAkUBd9?2X*_TWGRWk?sT5@kl`Vy)xk+a17UM0q{)yrU%@|6&-4ayQW5ieMV|J08@AAg<4v7j!^o%q`&&<3*5;dA!&UR3We}+}?5wZ_?HH-GU(4e=91SIO3MXH<P5^$|@YES?UhQZ5;&`xpPS19(1dSzw$qa^qETEZ2T&=<nNaZ<!8UT@;0MwO&*yd0k00#6nGlYHH0MN%V2Q;2pB9#iRI3cz>7?B@|A%6`sTVlu?`R@+))#8lxa3D_cXXoD&FFZtppw;6gd;Oy!u7F9^wF2(F?a2Ld+=o{&SbjR(Tz8zZOxGal!3jy-2e36LL-Rc-Cyx(@fuQ)Tjs|MQ6t7Xhlu(|pXS)|&Z(0w-)3EO9N!CQL~+)~dfBJ<g;YmfQD!88ybsV(3$MmXa*FH#h@M5CYk6Dgjr6ma!qc-LhB%68`e+eBW(!Ne!M8nWFRJ9uqDpMt=B3NUfim7J%%%?)v*ivF@dn;Yj(YhbZ&kA@px@;<5-zSF66>egA(VZvo7XQ}FYIG1@11#MN1j`0(~afMv+5>CEh?yV?B@UY{}!A&rEI{W`typmTd2flz_9t{S&9}Ei0Ri#Vqe6+|laJs-n_z@Ou))|HxBg_kolv?@s+ak1$5c9FQZQwe%h*@1p_bQ^zDi@#{+K_ZaS`(@$X<Ouz^@rB)y!<X5UUa}a|23ASs@gJn3EUkXxITKfM#urJM<fxbu)Qi8ZyB`V1RbUQ5h-O%&$|c_Hp?vzw5Q|qJ~$}7&7}OOqdomNd^t2H*M>-56FT5&jUyUgRW8U}mgDKE&_5tEap4%XsGQ{}+Jh@o5D=BVA98gckMna#(0)WsQGai^4a<SPdXVg@aLwuM`VBs$enZH8wArwu>18s6JDZ$^d)+rQ0H<Nld^%n0#rF?Eiz@eWlMx{AHxh?Ld2!qJGKCH(x~BDB=Bm$0e1S!KNBDz9hgf8B&&!;~82vPZ{_A{>dx)bqXrc9Vv?~uSk-#x(8w9T;1Q#Df)_6eF{M&nxPV`xJqUo;cU7j_M$5#(K+$YAi&QXx8S*ObiAR5&w-H-RWKHG{V0~K5F4VF!Ts(sTB6)Ql%-nh-Ls)BGFG+(tN-qcsQZ(A|8D0Kz|JL{p3ZvzcyK1R%rXl$k(=*!b(*u|4E##pYVt+ym<7h&v=GYweZ#J-dt$@+Zt)KDfjXzTZy^@B?VZFCDDameTY#DGMxcl9wm%(xluxC*_yyw0F*l~yoYMD(}*dzuVH(-SF>a3yi&wEguR)nW6U#BCr3{w8+7<aY?TEd^Z#&dI2-=sVV0LUA50Pj>4cOA+%LQ0YEi6{Xks3Fp$(c`k!n>nEonPl#mp`9Q!Rq>AMN&=<ZLzM9?g1MHT>K|j_(0HIukXZfh|I7^dKL<`hu-M)DGJmbA$9!WLgKbD?j3R2H;;X2#s7Q0kboy0Oz)|FQpM2_b(Cd<K>pioDMxWEKhpY%xs8nT^KCdS$aZo87K3W9L9KG2v9GhVKM0jL!c?Q_6fQ3k7Q0OJ7OUW>Z=0FF>r_vSKz-;>Y6>4*MYrauRB^;Pt&0oq<?3W>RtC7%=$$faka-~Jqr>_j0&2j1LzT8@$S4_faI^%wX}-Bjj>S6-qCkQ^MDonP@hEP}KPKso5LewOyF4&bb_tvqo{xkH0iqWjge)=c6KRd@?MqPB_y0-fP=j634;Zj%E^wd%Dg2_$QCW@O1F499aqL9VAjl}nN2@Fb<}13)n4`7<JVcP%J6&-I@{acI`r3LW_@p$Y%hrOxRKQy#UjU>=fvEJ5%S#B7fx&}(G{=wLhJ`E0sfl5Tio!;Jry&7i6*8pkPJL!%pcCkoS3`BR&bhfwwFr$nxgPTdY6FIE4NH~)ptl1%z@R7f8e+%6N#vR0rIX;TK%>>op=H)a6^uc4$b^?knjw1rPN^obN40emG}YhIkjv&$_cn>?ygBv)@fr-rXjDC6gAjALCW$(I@9gw>kYnNJTD4);>P5Rr-JNOyAow5aEsK$u8W7OO+8!CdI9N&CT|Iwx^8gf6RvA}JN-T7fojhB3Tq(7tZToTC>sqwN1ce64{cKouJ2b+vW-i6}~B*YT@e;PKh?b((<n{}9=9AB16YEBdAE7w+i5C8dm0&iBc?KI<&8*01<a5h7fgH>IF(LXKifE}teM3{}djoF?q9H24szwIL1~W%i@sRQwSV0LT4(JYSP!<?qw)7=+5=EL`FL%bbb4fWzNy%nD*#GtRbx)g>gqX$Pv3^JAv}8vHVEH?*|3sOuNQ)Kco`A96Jy1X@#q<5kX<V%AVyV?2a15Kk{|q_|IE1r?)*va?--=BH?iud<f)3RG2li4RzQ;B<=M)FzP;OnepmHdB3a)1g?RAT!LM`T9iMN;5hS1e*49w0ZqYj#B#v{a7WwDdWXpT0KV(XSzt)TPD;m=Sddia6PkkBPQg8O3nQtY0p{BPLBZyF$~xHMPuHBDr8}5D`bC1k0se8^sOoOJ1HK=Vf;=93E!3<!h4muq^)!`TY&);R{>(peI6$$?QEVD5}eahBj^<43=@3<Ch?o;{R>NV7kbd`gHGHyVcZ~mITm&0-!Uk2q#+eNk2UNOSInb!?1TX0GB&|3;#V2dTr17Hf=6%te5pBVckbPx$<#yB=tILZz5>i((ip!mk?*4ICAW;w$a;VjCj_}{Ith@>(50dMNMiM4gY62ffKd~nCl{LX;;;dfaR>avjy6m_<STY|5eRYEAIpb-uHp{9=<GywGvSwmJ)*g%|9OA4Lgx<g&q)7};$a3$D{vA!-7agUCOU<#Gnmq@?8tUcr4pdw6Tajq-Y%U&z7UTGhw19{#(qVxU|*d{Y1h(779UvUvO*3C^}5GgM4Q;f;f^)iX_4E93&-4!)Ev}VnYp3_aAH((Be?lmJsqtauYc>}S;y7P1e7|}CN4o;zPq4^I4-5`$7G4it-}D`rjF8E4Igu-Unx4=u2VV-pP5>f#uS&kf1$PSCxSyCR>Q-;v3IPQ7jr;8dzsaHE${~kpPHR>(&chQ#;G~O{q1NWIE<AZR1Yqym_qu%O;Po$feJ>SZ}W!Bk9bgJOI3-J!34F~2Vt4t<xj<?i!vUu+KZR;rx6a1`<8{iktG#efjrUq(j!a)d*dcTaIr0{!C51eZy)aHgV)T57#}wauyoxN-Kq+wqv&|s*eg>*t}=EXzB%3pv*J1Uv40940>FYolQtY+QQRzY;s-WZ&*^sF4OTrtHH^roR}XCtzi<q<n>Oz5%NFHd_=3M-x`E(Fw%G^|oQB@pafA)nDg96QMo_awGy`o=VSUadz*X+OG*(K45v$W$6<!#3UTpsA`eFZX@&rzo8A$<j>O8jq*6;ybK#<3)<oY4U3`=bme1kV)0SxR^)Qgj0mvK(co^LVn3r7|UJ^7L}0Ue_=buQ~-H5ip3y7!b+3ggk~s4j}74~zWEzYYcgLc*)XnvHib|HUZVvpN1Ee>`?1p>PwzpZ3o8sOP%q;gsEo8wA-Z)0n~S^$E?g`fNn|v1~1QY<l_&f0RYV@{i_dJqMOx^uG>V`0B8e0ZQ*!-<mV<%!KkWib<!7&7G(chX9&ltQF`P%QAn2Q6j>gM|+AB_C-uBoop|7qqo`^rrhlwqSt!vVHnM9)v7v|(z0dNO)eJek<pzZPB<Jn#rVIfivvddzMG5}=iycE*K}-<86dcL)fIR9-hk=9+ZPg^$2e@!X(W-LeuX{HV|w-wBn_Q&4E=-}g>t&k-NExDfogHzddAoXoIVl{Ney%|y1y7vpc+!wCC>kQc%`sG*1|~ihzK=E>p53kMjuLPNZ!a~%z2CcQTQ(oZ~fV3gw2~3HDobiGz|hB208#wXaLAMvHM=C1^lmKTUSC+&H+^HSsF}Ikskz+=auL-aI=9zlqHE8j!)7R2bDB(6lQ>4zb>`1bpDg{w(dH`m-GFnU5)wIop{AOK;Fx$Bpl)MDa`I{17Vya&=g^(k(_ECu<M;&x}1+%i*>z-fS?KB22h9@U<=)7c4H27GC_s7(##LNe;zD<HvfZn6o_p<p&oe^-fLCndTZHQIolJ*A)X$YHA)5H^7HD~FXgOnRU)7do}v`dJof|G7-`mLV62{mliflde#K@H8!^1z_A;B3%v`{=`Bu%tLgu_+ymQvei&f(D$tvsg(kCT7w%E<oCdU+*7Yj46-2Q=*ufH`-q>S|~ZqGsN9Sfk^57d<?P=|BgV9^51@l))Pl`^?%B+K>2r`<1S4kiu8N+X#@*IdEWPF02b!p<ung}r*i`_A2ZsQGomv9`Z|C&#WpF^&OEo*!ZUecU9RncI%Bt<dQzLoxP_qA3}Zd|r!JcKWFqJUdGvqG7#=pfCyaxLi1_xxhO*A4pe4$Y|eF(bB>c@YcUsVs$?gA;S^ePiX%LKNK&P-nM))Q|Tyh0BMxJdu<35k&g`HNRjv~N|_`R>;$`IDveAPGH7jSa+#Jwt!0eC-&;QsPShtAUNpinl=EcV>WAuMbMe0<Hsswd9-eQSs;E>n5p_ZDO`Y2vG~Uh73q~0%?_Ea@ooDK}>5~=`CYm~3jcnC^eP-84;@)gcA8#*8S*2%DsvI>bRSc@jOZ)W5E97$L0R_O>M>00zenpmdZ%ZVf-HnDjDct+exAhhH<0zcu)rGgeOK{fG2!-n<DZmV#dtw+PPc0TCxA2tU$z}*yQZfJ52NyQp`2skQD6Ypb0Jih51(-^}#+i)@AD{=Z(290vo17$q1E|jDb`QjeLXg9Xt~<sr-akl<w>R?qN$9#T+cfE17zRFjTQJcp3#RYW8TLfAq2i*xf7L2I4VF*T!-{X0UoO&vl+=uz?_}N<lrV%KTB*BN7mmqsAL6hxQ~@A^*9pygS#>obFFbGOC~2b!@nQ*#Mp?fOhr%`<7TkKQ$U&@+!7g7flq;Zh7rF<oU8)e|R^pdf1#DW=D{Ahx%oHuSu|hgIl@=Gp@L^rmW`p~PJh^fs^S^y482v&NEYmjIH^R`)ncIfG-CiNv#i02jx3?9a-Y&wP{jXBhkLS)i{Uq%ExNcqL%S0N?Ch9$^6L9UsH*zjRQk1{!=E{}a9yGgiNa6Le)0k;wmJvu%3X+~bFD+3-)2v(M>RbI=Kn1WGVPOpt=_)W1xuO&%PwGB5E2qHJs~eKjXRR|Suh_#>eJm&h2G2qB-PHT(f|;PnDm;{_i1-A?OX|^`UwPON{m6x7dfF{r9F|Lk<YT@8K&ZeQ;>kcD#12j~p-_Z|8@Gar?U@1bwUN12BT*eTh(a#xWS5rP@P)!hWmETvy4NM^2kR8`iFL>;0lEx@7a>r1`f~YINz}15%F4d~GPbznvPHqOyQ^5=1&_1(Ey;#J@AK`#E+o^w@)TEwP&QjXJQv21jXG37ayKh-u050+mJ^TJsVtssQ89{Z1+^lXcFzJtXxFI6D>?U2r#CD&<4Pyya8&Ov@DjKgK6)-`;Oy&d;X3_K`}x(yheG{G764M9!=_zi*C=hPXOT;uX~^?g6VHAj5$WLb);UVElRb<y$D+mf483B*T}_H{Kol7g<v&q8?G_Tn1|y%AFp|GcMnX>jBP<U`6?faTjv-(K8De#NWXO5TRSh^tCu55!H{6z&d(QC^bineV7eoLc#^UCXc^$Sf?su~&VWmZ55n%3MRbOr&%@wfpC3r>Z!D!3DtjMN52z6pX-g7&gt*;h-pHN_If!69wHTluY?{JA8sHi{K>x{(cm%hdOQxr3*6m7?d)63(^r9rxMmC3X_q_qV?q|7(UwS|TtNU@MdIQ!ji+8@Q50qnx?%>gSk1}{lDeQWd3^4|8!JT0rfKuclsP8;TkRfnya(X;W5a$f8&*06C81m}H9q9<2=#vf1o7PvHy1%U>GK<zDhRuBIiaP1GC!VV7=TWN7XXBU+Du8s8-s3PMesIowH2a$s#oYfRzGyR*E6bacx;wEEx#F?tw4SnegRMsGz{jLzw%o|ZZrlYZC=MN*9k-toqvav=;C)`Sp67*%&f6JIfGjz9in;E9cUyeiGW5_!2F8%j~6>p$qv2=p-9rk^GS6`^i*rDIHiqipR(X^_edWxP!y}u|kQ4ZrlZP>U4_V;>dZ?7z#0Vu{84{T>Big`K;fYinsU4ddv{sl3DXn4!gt(9hNp!h4$JhE#pvugV<ghUQzbD>5sbMj^$2+=Qg0OnG$sEnPKg-7i4cc8nSpY4i;kZgGqG0$+i)MA)i0|_7<p+eRnv98%fD;m3+eiDab5l<rySAbNOfY6eH+)abnVs1+rE~tm=9K&;v4iT6pCCX}<_t;Q-F;cf+ma!(=cC^?pWjHQ<*Y1q*b&uFy@fq7vY{m@`*K+fi^jsv3(B9SHbLm4h5QUq@K8FJjIU8&ajX#LGrg$+-2*kwOZBUV4D&%sjg9NE64i&~B{gs)0a2g4?wQi#)oL0*t;K+TU02ulKh_nB4C}`)rStQ&k!vvKSxjDBP)1Y>vN^@xWk_s@-^59~X*kkXjUNI#3qtgEjjXx|0Rfm^FaVlQ@uNB2U>>rQRcqZKu(R7X$P5L~p#>gcJ_(V)^*s51R67^T=cpCMl)GxFE-KEYw2f3i@A6dL;0w%H=P`V{}uyl8T(u$Y5E{(hB)Vt+pvFJMDevZm@^mHJo6BO_Zr8S>%SyOjtC&i&Tbxpei0r*USQ*V7*O<}Dq4yCV&av5<EIT4zv{85cQ5cspDPkG5`otwFcj3kkf=2#~^QAg*T7`CX#q3b8|p)n=VG!a~M&kWkuP&kINZRGhh=hh@)|KFNFs_81!`v#DM<DP1*p#s3+6lp^OyK{p}N<Y*sY-BjZX=C^>yCDWEq|I&I033h560)8(|4gpTkbXO@?*o4FD@ci8PzI3{LUF)47M8`-yrPyks0!K88VrFnck7~IgGl-IcI1@`N|gx}Yk+D!2-`6o%lVMK7iJki$eU)omFCJ^l1&)>4%Nng6X;id`?7&qic4K}cyzZp!(!E1>%1F2U36!Dp_}d^bs;ZhsxYF?Hk?X=xBLIF@e9Y`%&8~WUK!KPvKFR}{7h2>qm~eFMayCcY!DM{dy>mtq(`p;q{@Rt?ct6q*KcKyIl`XB6e!s819W=et;y1t(NrcGy_dev{BReM*`k-(KAb_T0xBVed(IDh`VK*Kp)nSIlJpM*`lzW&#T#BUtV5k{hPCYBru=Sv#ZaC4lR93cm9&Al!+GyY!7>6eW2K~?fIFUvLDL;uFekzs$6wHc5$NT}r?VH~zk&t5C>)!{mcxr(gT!6Gk6kNF?vlfW`z#VnrEW&g)v%nfUlrae0FU1m(zE&7<e%{L=#N>wwZMyKjn8C>Gh$t|i9V*S!q+~e)-FnBJ4vbp>SoNK>-GETsN=l%;jo4Zd=Oqw;e8_JF2tTl6RwH+#0|QsJ9IMCW83Se^1D$ddufMQ6rRUU9>H%_xOm7wGfDHj*XkMYic|Z5XS&l#(XrrGga>JZjDaI~Nos5oK~dZqnrX(+K|Q-HD?NS)>Koi5EEoCvkDISIVGy-p5S8v@Y9XsM3Z>%IBr$oo`hx@#FQ5^_jvks*bBA3}Ij>fl@ybn%+}Ac;J%xxNLrjRBC!GfP%rrEJl1lX+J!aJbLzQ<8A5wE*HQW|WsPr#GLi6XAQkU~gf7x2XZsQpGjya^H6pv3@l0yvStkE?w)SO2KY3ujlhHp0r43?hGfUpy5{4+v1Y`smJY|)hhhgTz}mS80qA#2T$dF)isQPr~vPBwp?)L&?Q$&sMlzx0dV0vukd@%9hE$xLye{ThWuJoU2yz#)HJ8Lq=UE*5e{NMYp)6!Q;CO^<X<*QPrGCs^hz5y_r-006SbqYHFx=D4cD^L4mAx~nH@%sHQJa}s%4nAG^e8YO7|VZ_Zi+=EOTz-+H)ZPzm+wxROt+;rlF0C?leDpJVMsWp{0Xc4#}m*^e68q6ONkS-g<5r-Tq|2Ob;*e*qNoNv*}2>0;n2%S?)NZlgUbJ<s1Qp`>tLw_b+smYY7=SbCMJN`Ti<$(~fkK)f$OnhRr6dVDB=&XPL;-K}}0dKL+fQew^=fmk+%0Q-V8YbQZ-joP4I5D1R%%g9Hg|CnSQQnQIM`kzE!LQ(B*B0H2BcYhA^G<|L&KELSK%9wvOPE14=^moGe5BXsLlc=|)3sT_Wb#kjbkHC3bqusmSSQweP6*nsAv7D8*I@G4tw4w)P2K;Jp$=Q30r^Pj?xj2*Iy6vtItAc4X|D2G5$+01Y@6Y54C@b<Z<SQB8#w`7oILI*-V*KdXLQw6)=ATlO1qbhuuBsxU=AOi3O^b6Y5E}5_C&S-m~havm40?rT0?FjTG7rS#Hw}Kt%t0C@0^4-me_Jb*6s9=V`5X+4jJS{XcjLDwc#yPh?*xw1Tm(R8i#95h%ik+kw|kJJ9@!?azJ@_9-&CCk{vnT{gF&GleFUE+hP*|+@>c_H?3ZjVRvzIp@nC~2Ksa?{`4m+h2@fWa|zVs8zEbDc0-oT<*2*#unIwy=tHGQGy{rTz1g}^6|-?rI;XP$PVD0qlo2tNU#EB?^58>4Axvet#|JXrp%S}|Sd#nQIL;(W2#}J&0?cP|W;m<>?+61ygoV9ywKvLLaJTU0Xf<U1MoX+qd~{)@b?)tv+NR8;E{tvq>{DAjawrZ%+>sz5<gZqqGF1;Y<EgyVULD#O5~WDKC3>9YS4>v%qJa4sJ)Rm6g><DtvZIdjp4ZXX@)K}i1B(C_P{fJ?gPlLeM`<`-H&_P1`mDLzxd|%{n9nLnWdn9TR(>ChxTMEnXC_H^V7*zPOX-NqN)w+_*G2Nz&5O=~ji-%7I^>T-g9C4Y<}YsbF%}&*(zGpNpkR!<iCVn*5Yj`j(7HZA>v3jNlzYB<Y^>mN1e(($OVVp4dUyBC|L!5JtPAWVWRFf6Y85#scL7|7Rk29379h(?A{NU1vIKus0UO^JSxIE&$(=!iyRu88{S1ZO<7~`BVB6#~uhg1L_BGdLY)R{MfOd0Sc?N-XFu*;n*nf8hawhYUWxJ6%Pq-$<xw3kqQElkk(-6;)a!+8THxqmCI*;k)nV+)q*?O_xawqYlS3LYUD6Z@+y?lV$GP^6I$U&`1_*y3bsH^-Hm)#}c+u|PYtOf!vD&vQL_7K?Rkcw2}Mg)>g)}yz#;Ew~!p}blID*$+f48;v{a?snZpuCW+cCKHXJjPwt@Cn5{9CQA~BTc@Mmqyb~5tewy|EFieR(QtcjxfeoWVScC#+-Ls42$}>Qvz+qLA9Pe)<~P*X)Q3pz;@)?Oi;fD#|VLK?-GB9d?g)arhgPH7Q-8*h*@q_BQatQ_gy^4RVqw@Y$WHol}{)?=xTlB7v?C<OYyFKnxLl;^#=u5a`ipDItYBtSYT&H-_bvPE-Yj;0(^>Tk1G=EW$J)Jbei8WMySLpKy^0L>WjeB{>s15=05X_IH&n`FwHxtV@r~`bGLkhmVd))bd6vr>CD=(1gQ?@eFY_od*a#1wr$ely$rPG0oMGvQiBc%NDk<4SZDrmxfA}YsuV1>-j9}HvUet8WBv)X@Wq@`#fS0t+T8<Wx_58vdukqYyDFnA=;+8RhVpY_BxfQp2o*D4#vr=9erbGUy4r#gr6|%zD;5Ii%?Z<Wt8s{>V772}@Wu}T-W5!aGdhx3PZEYl`)pR9eb>#+R)m?*Uh*Cg!4(i(pjjZ7Q5Eh53hDg=XU5C0z}t7T;rPC&G}1zXCC8_TcbuM`>*r3(Kv`-1PZ1Eh@RFXMt;*f4ura5@hA!4!Q1hLTR%O(OcVOUVA$iP>3hZ^q6y|q%)k1X?rfPrH0IpfS3}GFc`I8{<+{8K_3H;J?Y}S|CCL75;tGGFrq_JjXp67DWzE0V7t|)!-i$dSCu*JfwD`rF1<PR0E=~$dGEe~1J#vbxDMJN`EFa@ITUMIAVnm}ERO@Qys&IZl$Tvh;{CnJ9ygnEfg_><#F1Z%(K6R(B?#4pYk7|}b1av=>?=3SGt4TPg!#;lhp4M31r#*5GD(4!ueTNWPV)7OqHcUchfR&@#fqfN}&6S1|1xm^uS>(-LQsUMp=zbnF^)t`mIw)Bu~dkt4p9wV+dqayhVg_!I+(?RLi(+VlPyGh7hR|EN0n^Mk1t4Gz2i<%_h*w{Y6sVx48n}+kxVFz_~{q4MXM`ie<U;V7m3&$d;sCg+ljIkw<GwV|8X>K=(9mS<Q`M2c$I0B@E6|KWE@Q!lw95~|s0p=NVk|0`e$_IMXel~>SV2xi*E>{)?hH}45gc_@$&vcO2f8#Ad3mD*v&@ohIX;ZBmoVN4<s34rahn5s7(gIe0j()5!`JB6O1_l*nAt;(a0K_H?@RF(p)Wiyvy8_C{6>{LJ8Kpbd@%<i}XL>yJ+qQNSifMeINZk=XW?Wspf#0V`LA_!Wvg-N_a%;kqfZ{6-%;1dMv;j<FtylFJq&lK%qmGKMqrf3<luCsOvG=~huRB~a3=vSSW+O1Xg}-UpCVu-PkHYvpfi&#{AGxRd0<=|`@1?jmdoS0vvs{SN>&|vx=Z*A@jV@gh6w3FW&?mlCFbDXDhyI0G4)1$tpdv_j&Tl4mq6@KeON}%?N!8J5M*{yUz2VA1m*;MmM9c7((krk;-p4T(-D1;sLYLqd8*Jvie6;l=9FV%hAlXpZolT*wBgFex^Ax{UXUjmECX0n-DOgEg?`J{oX@T{erf7?(&Z}rSArxrB!&T^Pay6mnP+gU_M2i29&J;I<2A{#l!JTzp{CTfcr!%=oZZrI+oYf`I*YM&aq6PD~^-ZBmz$3B=AEkAC!YxxQV_W|BK<W{bK0(=rABTIiiJUD`*{C2Eo4i|Dj)9*O$%flH_HsNgkKP2M)EW|q?#L^hQ(<yiq~=D(Nb|x{m5OgoT|Pqi;Wj3Y$lr};jxD_l{aOiO=**WU-z8TP^b74cDTd`%!Zgg{1h}12S&p)rm*0`6#4Uh<$Y7Nfkya%={KdPem&lE<Xr2mtDCqbN;cihFq*OdL-?AffGoK@F#opO%v_bW(u0NMs0nA9ZB2dVZeA}j*9gQ0&j%X@^ZfY+#wwP!}z{&n!l;8#~5+GeQX94Q@AU@*lZz12qdak$=3Zy%27}Ew16Fne40?!T{>Z_$6eCd3Mi}n8;L&rZtLVC34O}6l}WOg)5`)X1Kdi;%U>?34n*Ujf8O<Id@X^sbmw0qRBDPCBZdlsgAmPGQ;gfO8b>3H|!BTAOilV*?;R4@vkK=J4P<NixPAk|(Wir)i_t@;Zv8CnXu#KE0bGa&Lx@CkF*X<tImnZQ#}p-M0?KmKbD=91u4S|bg$)fF9YDm5~&sWTx>W3-}g{Pd(&?ZcfF_+PH-bm*6$Bc`o=fqErscg0x_9doTEw1>PAfXyetvFX!hUU}Xb88$j0^aWsnr(W2~Jh!HfARrD=Q?0Eqlm-D{4}`d&9h>(RlU{^hB3sgyJQ{nYy`s;+yBkIqVC!lp3p$c~Sc62UY28G~MdAYg<Gu_81?lM<EkL4*y3Q1<vxA1Do6bQ(-fCZEUH9|HfKqh!oCy_(w0M2hMNjyg?|Hj<*oj*?87`WO8jut)CQ8RDv@fjOB#^}p>S1C9(NI$+d-T?I?TO-bI&D>6YiN=X1_X8j9zHY@yFxr0C;;qA%#_jt41EA`pz>b}Q};^49?L)|^r1(uX@8z_1hD><&0Bgqqk852isS${ZQMxOGs|VdOk|n?8d|A)BC%fx;a3b{suY}ugDcglVqdgSuRivIFT?}gDyt_Vf&U~geKyHxoBwVw1p6ek=E*~Gd=iQo7qH3$*0Z6oDJawe0ovu18y^r`rUS7kil|1h!hRgFj2bCrN=c^D5~tk<001B=5bgn<0hj?)LlQJ)IVdrUJxIrT<$KTi)o!BdUffK|czLUFtwx<Z=)nO33CePwXoD2PB~>jW-#PtDh*T48WsxFYtJ&}-Q@?a0DLL(x*8~T_0}h*$gA5-j%L8{P(lUj7$HwfaL~pdr&iI59AKN?4MJ3T<9#Re+*~jQe?-vQxc%tOLw|Xd(_+(aH$kG=#F%>DhcZrNG(IrEwpT;CKOPy=l6B)7#S7c&XxYqU%=}an*c|ykKBo>=uD9j5BE2OYm#5L{cLq7BP?XJsAQ?_WS@89dxl6Y!A&R1(OKhU8=AqySQOfp0#b27etJ<P<@1YciJ-n}Kd#flS^Bs2H8MlWPVO4S%%h=arQ8^oc6CStPmS)?!Hnz?jp;tQgODmtc`WweQmvke<pN-SeW6g|Qfta3(Gv_8}!1D4F^dvM^Or>bAX4NXCYlAIo9q!#a~s^bV`>TgXvUY=>-s1*&5G!WvEOo<*g+_r~ey;~zT1OgwlK!3r7`o#>2K<3h5g_awl1cX3<C%^&=Bv1hZ8YY<F02CrXA%X-97=Qu>G&CT<0|En(fWQnUY}io3On?NcJK%*$zy%NhXbUYooFD@XC>&q{G2lFWhIz0+g#a$tpn?YiI1qpb9l-$(S_L`)2?Y$mL9U?GhOJB+qhwm;P{?O%xqf-eq?SBli)m~r3-@4WCPEETttV5Tr&V0XAFpOH+Z}tS=s*woM7f^mrDD01t2v{3hEgUXDH1nGtO@cwtVXivE2M7PAY4e*{F6yRtA4-9A64o>r8^R5K6IgsEvGzANK*Cb3i8Y|RkuVMohiLK8df1G`O`l0@@r)(g*q#Te&GXo%_P1naXJ|qwx_ufLS%7qT+VD_g(zKX^X(_|P#?#JrZyzG15(gB9?8g2`ZKvqMAlbYs%&cNL*Ll59gZVaTr>5ulGo&cM#xx$XGk9$KHi9DhFyK6YA8O*k(PJen*ZLbMh@;IS4_l6Ou{2~;9ttaGd77eb*58KQ8F!=B|PKNbXJQ(sA1NWDy#O5Bs0$Dc=DC&p&F>BM6e!h#zmjYhmoXFE3c{yk*SNvvbK&1-{f*O0AaKr<<e=N<=r6_o$_jit7y|c7&RKzs571#q(qKaQL8Q^`QS;gDjpUQVFONQGc(dI{4m1@QMr7YH{Ir8-9sj>S5$>Rc1dc7IBf*mC~ny!>&KBc#3zzuDf3mn=}U=RhD1ag+`VXc+VC2aNE;KmBc+=8#(cXq*4{EFu_azXE@$r4b)i29RZ3<uB5`Xnscmt8N!OZ57NRec6GxV&lPVU4OW7Pm=(Jl(HKbpe`@aRfOcZWr_?8wn&8<XCnT4=&DifElPE~msn`F;_#yr{(he|ai(ya4}$eWO{d#M!7IS6q^ik}%FP8gn+ahAF%wtbz5a=L1k>-kLLwLLV`kHg52Mrisv>RW~A3RxZFwJ3Bd=QFDdu|y^b={ezHP@}5e*J;7k%3)NmH9jZC5AAM|D@F5{Y~M6AQ=X6`F>$F}cnbP_C!=tnt5hC_Um~iu_Mv%{mw1GTRni9=C1U9sip<E*))F$NL+L0x;!1K(;)Tg|KNt@hgeYW>HcH%c_=~X15=kP)cCVsYJk=DRi4n)GckZAFA2d|!3gOCe4V<uItth>wBu7dUlsRK2h6j2jk<2fPoSD`0CZCplgdU{-ME*fmofOrGm}n*98$!>V@>Yn4wkQKIJjft28RZ)qR;S9N$3mB9Vn&?wrH99Hxl9F#nBn$f5Q+3MWg+c+>9P?QDN@A{(sZ+4DqLmST>4c{$tNq{lBtt%=_ApqBwSAv9EU{F&8c-x{aU|x_vCNNEstc1Dn2Da>BbRmMh}udPS+}=WGZv%I7FVbX4@^oUq(1lTy5Knedh?7;1pwn9V{!?7vtA0bNeRENUbQ|bQTdOT~VcqNFqgDxx$V~iQM&>qWWw^?rFP5tEkY-q&Nz_IJQ78X)oHaelz6x+#)g=E0<{@wGA>GNVILHIFD?SaONl^A!f-`d1W~;_O}&N61|>{M?8Gjjy)~pkRQiWI?zIPhc;7)OKoNTB9hWgqVUSoxk(i-o~kS?Bh5khYUtjP*_3MvX-N2*B1k%CJ3EKd&${|AK|-&WU1XUJF^kjw%6J=Gi9gs5^L|q$)FEkRT$|`R70X1cdT6Iibx3O86iXeMJ?LRv?`&w1s8K1GWGU&+x4(zy(2%EFCPe?drKqRn;`?Mr7$XyLa4j?AD0<^>aUP5CsMM{@3(NtNqyY>T2Fl^cG|&Ul$dElGVF(o<8cD}tF*p{5ig6@FG#JJr21oz`0ssNf4LygM8tKBe@X!~@XJ$4A@VQDzvru=48d_;(OLTN&8E}xF+xAQbim^WZi^y6~AAp(<tU{M&i(mlehSkedXP?likr^M?Myihs13@N|FHf=N9bf-BWisqDfl79%0`sp2z#Wd{Zk@oMW5IT##;;K47;Hv{@@v2-!2(1r;C>NiGO%$&Bz?s2=y;Em`I(vqcorU2kU_rHRVnhAJ>*gxGZ@z7_^Bm~M6)!DruM*9xY3mX>C-*3uTuE`;k(z#{*mqU!FmpxBo`G`Q&W5Cd^4o>M$4qOXI7uE3W;*_s1*S@J;Pm7Ctp2&F<giHDZrlCw$WE)nyEY^oP6SR(ZMn2F^d=$UDrzokVE`Lw*YGN_bGputy~`U!#^Ff8su3<Wpc@*ifMG)O|of&n5wrwO2o-VSB)xT&N)<`5|jXMGMB76Fi!)hZzb+!wI`YOiNS6ztnyGJHcP2rl{pyi+5=ntQ{H;~ed<Kxh%J7{{0^k!*ShLZd30e)N$&<YsJu4^bFi{#iQeMi<!Wk~IRZlnCQduk(u!BNtPd`MumJhbBgtc{avndba@i>cAuKDfz~vOM2FwEc3f&)9goLvSiKfKvh+(xDHemmvpR{XK?tM(m=R;UHUQ4KXT3Lr3m3K*q;u7eK<@y3ThP4ANBUpoVLVeq!U3PQ`NW1q{2vpuewW<|3`Y1?ZPC}D<dNu#`1O2LfszR`ZhGhfYf-Rw?1g#g3F2rmuyUU;DGD~9`^4+C%KF!UvQ2#6ay?Pe8l_h3En3Xer!J_g5rgngtiNMWtbt1Z2gsHI9WhF%-7a!CP%tGmeLH$(poXiQs7FEetScj|4Sp;Uim12qSnT|HZ7Y&%(6SCLjxQ!hzWl0u`n_HC~WMY#aNRsSnuuVJgDmx^MA}aAbviUdDZ_jFC^1_8tWuL?$e9vO3mRLHNI?yzyaTb-``7fQP7xME&U%j^xi}1PA?g`>UR>eJbBfL}QXO~GpNv~YBS&TMYxR7Y+fpnR#o2tAhN@Vm&J>bEtK6T3A2l})~!>my#4=w%VnG78-H?VAr5g2_h>1dGj^d4z4O5NeU!A`w2!HyQ?B`FqAR#rGxYH@zdcwF5J?t50ep@4{H6-^<qR)x3i)~@+lxq{D>Lr62Q{~^X|g{(c%(D&JG_BGqo3Gg-X2DV2mSpFXi_wE^jaHu8Mf|xAxoLc@Ll4t@eXBFkGR2qb;ka|9BwQO-VauMjStmp4UQV9yL_e7A`brnER0#0&fOalE8{hdIwnu06tdcQKr#6-{|)hVKrI=>z$9@c}jy6TEXq5`qX)WfA81$>mdBfzs6tU1MXAT8eXQ24WQm5`B$c_RS$k4UF{wun?Lbft=YMRfSY+@j}G5(BaOl~Pb7@6Z-@+#!ow5wDfk=&O+k>_>ZXv`^JH6(U%x{$23B#G?qn=uP7is>72wnym#Y?~5)xfqZ7B-ku8xVAwQ4*w-Lyd1S{{-Fr4y5i}(WG)PbJbvlwQ?su&y$HR^N!*4C57F)YDuy!@VElSndBCM<3+`fyQ(ek)3CL{>7l?Q%yr=$OZW_BzKev+XMUj!e=J#Xt1fVI7PCzgsEZeISknuaii^d|y*B?^1Mb;UYTf~6En`|gBmZeG&Dj^*ZZ(9gJ*w1SFdBbS6<xE|sXwPJ^5Nz_vRyjjxhTt@7}x`;h31c+rG`!cV(?oKUBhFTkjWMH-2^VRgBIrW+9^Q^(zd1#iCOetj-Gijvp>3_pc+_xNh(AG&8!`XsA7fMq#9FDP>Hk+%ll&a_0v*#j&0t+bZ<r<-qcw+}~T>KQo%<IfZGeoK&sd>Z9XPoasi@jYd1LbjpWDb(kqB&Xid0=Atk-TEgJAux}hhB+sCcV|~(m$c%+i9B;`8fpY?hT<m`-g8{HP}BOq2th?4}lDAKLl1&D$T=fhO7&QDd#~Ws-fv^gGq5Do_`UIHIH&^ILH(xX1VfJ6`oi_yCFXTEiC<-@;rnw01lN&=&PNT-S43FR8Oo9ch71(tEgj`;D+nHBhQfHJwuh^{$h?-^cJMKLLc6if7S!A!6K2}hFdiq_E{@|hF{ZVqu}`KAJo*mz?Kt3zB32;8!zIN<EWAmkq&`7QiS-3yr?7g?c4JUgR$)~rHXhNvZ5VUE}hnIHMCNM!|{XeaJ{T8B}=k#e)MPWC8`<={VJ%FXCDiFWSXvHN9v4!>4hIr<p@yjP`uX1aI`tO_pydNE~`-$fcb`p_I%Kb!lqFz)10ghmur=%CQhkX5Cu?_l*lF7@CW&9hc$`s(dZW?f(Y->DyRUMDW#fn-^Cf*(nsw+Dn91{_Zg;-R2RVE@rp!udDqhVk^SVID373|;f{lr3+a`Gl%@`tj?QMG)Tx}5a0Q0aOg09%(2@|rK&pq>WSuS*lvNZlI^2PD@KXa0N~LMACGGh`ZKxAoRGpt0bZ)M$;SMf3_pc`D%zr?mShzIoArTI1CC{4WS+@OeG0+&~&}@?tb+b*!IRH#~$A(()7Dml-A<;U!>EE3^o>+P=nqg3PD5p^n(0I0@v}^$${+(10wG>Ko%Fo10MW&c=iz=QjwV$AX+U9F=F{{(>8C5`%pC^3fvU<id`#a-f2Jl;84f<E70e5JBw0{HGgT{;wY&b9V-VhnW+6l~P1=gg}O_2_;Mo9HuDDN;#aZt)*tDBdE2fxxxh@*w$F+=@)5FbAQe%nD5<YX%(QpI&d%*GaZ@!KOVwYM(PHvsqa^xNA3z|?N%3`>s8v5A)un(+>;%|D@3T#&Y>{E^;Ks=!}1UVGL1Sw+b|4GLTaz&A4Md<VanlZ1~1&+btW57l>t!oa4%j4(KLYjME_DbFN;&Aupl{yjwrqF1Sk#+w~V>7fCw_g@JoyAuZ>l*o_?VhrnCl24^|n{!cTrK<Vg!ODhrPwG!|SS+j9-Sg&jv23U1%^;Thng*;<KAqHniRR(&(1hyC*=qh&dbku17p3&NRMlmEpFp@4n;Drf;vC<77_n6SVc93zVXArSk^rnJ`Y5<?m8yY4qH68HWR2rb5*JHwvg}_182Ctc2s#<mrVJ&fFqX%hQO&OL?OApT;&jR^43eBrvnQmOo_QFBlk8B0`dKV^AQ|;;+F1j29K-QYF)C|%^L2W?IZDL)9pMmq8F8SW${VcV>E=rEfsSGTsjnihrrskFiqideAU_b;%pu44Z`(J@G^g=47Fy1Jyun~}v;X@*(77drv;;mC(~s|~=YENX3~~C#@bl-~zwx@Akxz0dT74V9cqsc1vBhvQlpn`9K%%XNhmX#)!>uF!qe50JkpRzj{M#N|_H3X-rZL;&4wpF7$!oy9B$UJ;kB*7n0Yc^w`2cO+G8pdy!qAWHQwv5q3M#!Q1;D$%0fR0j0p=3>FOVt82pyaO1wa-26GhIa!=eXV%le5MDQ5RYLkhr+{WB|tqPbkWSWM~pkPM@e*J7K~Uy%yiW3{c7d~|S7Ytw`wvr08(<o1m2<rG$uN+tw6diZE8O3Q!=kg2qz4p~TnQWkCRA+n$h!DVT(`UQq~7gH&nK)w|l^i+t~@5!3~_DBah7MbpNY#eNVsgbefa@MFPbnhfsm2U`~;F&OHR`Pt>1^n!6f6m=W=+t0h0WJV1i%g?=OifyV9%&OLqA&h|m$2)q03L#Xv`ES$F<J39d}0BxwwGj5I0w<25LDC~j7`4+x*x_6>;|u3RP>fu{8#?=rw7cnYetg7dxZbZ^(B!R;Q`bW<d6qBLiY~+q+>w`<$z}?3>u;CaP(w}EhqE{7t^oPE7ceRSqN1arNKNAW%LJ0scO|pL-2jrL80#R!TrvnghTq%T_4VRv$lHD39)<EV{6!T9?_2D6)D`vq_0#pVVt?9E)WU(Wb<X~C#|uGPhwPDpw2C~=ofMG+vA<tOGIBTX^939&1US?A09!#z=E>v_MS4igaG8%yau^SWh9`)!o6<ka(H-kXI%c~&%M;{V*Vxy?@rY;Yn?!vnuxb?{D9`b30gbiZS4m<lmFq3E<KaclGfvJ`i9iEAydz=T++(~;<cY)zY(2*9}(S7uh65o^x8ALw*I>DG3L418ozhi9l2K53kMwdEbCe$O8FtNG_wPB2yo6Ip%nSJ=~_xOJd_XZy+{p>V=8Nv!dJ7Id0qdEDH7|^Y3ca}PKl7|Nz^MDAT@I%M%U?|l-~!3ZZnDfy%X&68oDX(xJS0H`~sZ+?@+?yXsmP+ubcyih+DRc{RLbH6M(lgfDfG=xCOWY`50QK-6Z$FlTAJlZH=VRC%ankWl6|G*}^%$#O$r#iydVjZW9bkWm(mtAMnlvZ(Y+Iz_d&lW<&k@Lyi_T4%lRLOhz$|m=lWjmmTXP%p-en!prKgKVIiXv?<Kgg3=Vj<bm)Xe~Wb`O_I~2YF8c9u5*$flO$F0h@(GxVBIN<@g{t?JWKd()JShGIUh%lR9#?pOi60uo@lNBYR7NOFd>R^TYwQLg()d4Ik0M%Hi3D^k~b{;x8P0bo;YV9M6G}A3n7rUeD#Hhn>p6;zl~C$6>9_3|C-BXwau_|gywn{GP4PTZEOsBgb=c8?fN1TsLOqK@3-u0>Jd7<730K&Z~OVTvtI+0)5spcd0y2?s&;$XEh{zp-W_*hP?bmA3Y2c}`XSt~hL0n8pT<)-B?9`Qh%KH=r4Fn6+CE8?%Q_D{0}Ya-4;3P(5urk;D|41rSb>9*@GGfpCSQ@#mV0LRouzDN$Kb(}4jGv};gTFyFEclC#Ly^e5c16anG<xkvxiOm{GGBU?-I&OI$ey%e;&!XTy9WQn$@B5-Kj*GSAsEY%RUF<CSq*HB32@j2w&~MZzb4*5jEwNhHe>$@1gSbLx|Y~b7dkGC?g&jxqk6eeFMIv{Vt^%%xPRlW<mZ5he;|sH%(%!0U`~S#(`G&qF`drIx{*rVCjm`?@w&4IX8Gc>4PjTbpCpM0xn>CY1_{XJ-x`_;9X4}p3#D#2M)%a#Ph|uA^w)jqA#53c6So(su6*YUzOjj=+i_2d_Wfr58Pu}3Y)|Foyjf$!Z;UU7=QORacGvrI#b9J@hb)^M6%_EaE>97u{pg2#q(9NKhwo4g?ap%a`m>59|`-eojflB0OZVZZM`8PZLOD+De^1~?*;^{L+c9s{Thk^gm=cfqQda3zqQUz_Gx)?zYJC!RC&om!B*-~bmY8;51xxebHCgXz|>=Aj!Fe=v1AV{yhDNW_p<W??`BDZ)!9U_>H+VmO_ydqb0Z#9ZC#pGi6`&klU%x|m<XJWta+WGgRYMViEcIpgub~UBHpLl>GfiRbsKVLmhLe#uG-Q}0>INEl!WP2(f<o-POe8qv)BkDU7f`aC9TC*tZziRMy1|=&(lJ`xB;Zhq~-3BK!slo9(B{Ifo<d4Q)j?a;U*)lf}801IA2(-WWIy@1cdL2p*qb%5J8CxWne~M*sy&%8w1OWY5IS2w;vP$O7(PV(tL4H93owcmzM+>oJT794WaVwPz@fdD6!?>)^6oaI?V6y%dagED3?at(1W9Z1Wv=}*q7U7!IH`X$#V|D%!?@tiZvD1_O^4RK4yqS%JsYYiwI%?wZ)p|vf7uP>Oi-VDyir#ltjO?4S1;0s-_{r!Uf_6kXYxJJv+!ug33o3LuEKQ!`#%@PVcfJo&}@iP7(TbZ^BieBFVgc+>p_c)<PXujW6Epm&-Jj4+RJ`Mq$M`ZYM})Diib{J@8L2VABX(E>|*Ndv$|bAEUtuvz6)A9%>7k#y2<g&Bhot5j_wJCREUr!yLlM8HEDGu3_gXMqL?5X44~4l$eE39-qrXh!(qz;*JjJoJyyAk(iF%Ru^~fw`j|j8^^3>P@#J7ViXpwj|{U3MJu%O?Zv^0?Hu*<O>|=uELDiZAJ=#ZATwqj;K$MG2#Q_f?7mU_L4@o4$(M(0y8unzBq7}|5jUrU*~AvL*;e+lANL6rbOu0zNC^%DMQCJf3WiF>Q<?F>AsP?JNz4+xnjvcX&?+r1u<bl_AH^XGIWY8i$i~vdxd%EJ^+tR8*P{3mfp#WH8w%R5CI3?dJVVj;p(edqm9xFix*egV7L`C^PCXh^zdYl_0JyKE1Z_$<xq2%?^rxGSR{dm!?9b-VCVx1&fM>0A>UWGy1Yxqi5iN-Q1Uf$ZZwIbOgwRHx*LUlrat7M5$cbeqQj<C`?R^A{YRxck(f&$;7*EatMeRIKXT<T=675~%m*NJ4zp{_ZUzXA7(?*fAjvJ=m%KqmfP3g;!^EMJ%Z9MFmxSg?&&~Qc6sBW~K#Uy4_CvH79{`p<IMJnzNOrOGqKOSyyfl}vcCPX6&``~Nu>k${Ep!Oz=T6`Bv>W~Pyq5ve;Ucjxa23Cz|L>Ulx;METDwj5S=N1c4$FKH3K`4$wB>lmx0-#k~$=2(luK_fQsBPyHYD-3j|#yM&Qo0gdw{aF^R{cj+~F)Dsi^i5RB|8p-T{43BOTk9xw>27ywn&fGJF=ciC{j1)NFxW%xl&rVD%XXBt1h5V(Qf86<Tj7wf6t$(U0HF4<ny%p+Qa(cQ6lG+x`Pr42tOUEVIr0t>ZJL!&b?(7wA8T1FBJzr*EJCV#x=^(qs=NV)w<il>a8%Jh^jLY>00-uwHMDP|2+6ei#r3KHy{d2xz|5ay+Jvj(bC*8QF5ua0fAd0WB`-m!sEbm8r+xGzt<1O$q8!>wRVPsWf)K}a3EGe+aR@7bo#-dpf^*>~XY&UfZDBI8K4nWO9(>le6?Jy7v^HDk>`?V>XP0gc_r}@=*`PbDLu*lYBZMtlS2Fk@K0Hx~n6V9(PZkMovt)*Nc>Ip<);*Im9R%N*@$f`YVa!3Vw&F8~pfp)Bg7;jc-YuzAb$+X+H;7<LCF<e$X9w8!zqyzWI5y{O=R7rJ;-fQ%P9s#2^*PzZ8DivjnVm@ry)HN(-|=N(FVU~m8b~GeYkbE&4^w`2-YkoNDAyiCoGnaK64s;Z!QMDXHMewxZ^T#IW*KM%I%u{l6y@*_ESp+e%lB)WzO{2llALoZqqx3B-k&aZW0fK+^O56w`73ktv{SZ!TK>7~IX`N@K~&eZhXmVRqyq9-&>f?e{Du8`w8kV5r7n{C3H>A6)2-H4Q<>l>srX-Y>)iDSnPxZhdCCZXqhcpKIi*vB>eUF6_G(F#f>s4xEN$Ls4xY`_Ke4Hn1U9ghUy_y}R%f|y9C;9(c^L*o3+C@0CE0=ADa|3Q+nvtalkd<j<og$=jIxk|S)j#AA0okahd;rswJcG>q%Uby&T;#?IT3)cw@nx;df$dVt6h)^Gn#8E77;GThWlc2ag~mJfapjC1OQf6HTMfbE_FbbzJ(Pp98>$W-Jcg3V|wlP{Vd5|(sMKdy;>=65zwV%_GOV=f;Ry-v#;4~mJ6aP&Xir$)T2In%V)yIp7M;5#_g@s-udtDTc69PZBAfczleT-6oCTDD5^YS$D!b9qM^gQ6?b5qBvx2i$e$Ki@qO+)T+5Uu<yCCm*U6fvZYh4@YptwONM@NA+(=?4>8$gXre4G@E~#B{DL)qa-j@g$RPmaVfLL?gCd-#a#}066bF9+pJ(y5LBK8r}M3{(|eSEp6#*AGq1(&9W_iT#1VbN~D^JW60{~LszBiwM&B3^zE(X6@1^-17p-v#J|t<!n#j^S7p0eXv^IGO2>Bpx8XZBjBzH&+&0*lLvOZh0I|_;GHcGZNY=aXqv3eczR*AsRNR+CRHyk%h2Z-CInjs=d~1J*j^w2*vR!b&cz=3_~pbsKOc4&oyW#a|?*!LrQ7{Zi@$xK3H{1B6JJaU^CZi9kPb~8`+SZ{14r$=$w~Lf@~Ptr%2s0>IGoib6O-fQhawb)Qe<x6%X|2`nf~}_`Ea1<fr|Hk{s{DlGhjH9f?`7*TDYpv9qVOBvYR4A*N-37Xl;X%-*03a8{e#E?R$kzk3>Ge2}1}mZ`4!(GiXwdW~JaAz-J!5-h`>bj4d|PIeGf*T=*Fub6O~w-z;J{?~$M(cx%_1q7B%`e+5=k^%tR%eT#pzIcY{P*)c~ciLQ1bju>0*<d3l%PrhkF`Yu;w9wk<X7!inZG%SO-bodd+QEdQdr2fk`GLkEM$0p}30Y4{PfnZPSQU%bFwJdjO7UH+JxLg5d+u-ru1P=v!F<$w>^lU7gVt@X?Sd4Ci<($IaZeu4P6OYF0<3XYF*p7x1vS=*!AMQNAun7n<F4*w-HP)AJI5w#=MRz#P=7XfSW)*-Gu6kC+;a~QJb9i7bYG=B3>A~R?zbTy3x&H9VY!Vdz+1xVgH1fb$3pn?O@DF;i;YZUA_4WVIV9&TFEDE>L|?|WMSCz5*FMpMUUl=;u!vL~SO6<n+zFcioB*8wb<BfCquh^mrsIS{HiM?sOXpXYs9o1*j+m!)70XCO)rn`M${uy5*znU${yNo^Pqs&jBOf@L;>NBBIn%SY+3b+w+*e&`J|`#~9OuM{Fi7;8cf<Oo@CebhDxs{4s?edT!)a0Pa_YBfdRV6=E6>AfdPt)jB@^$I)kg<Lb)A1AAJm#DL!^kvi{{E_!hSZQ;2k)%50Tnqn`T~=MDD4H(Q)BWn?{#u@|tOAOrr6nVivPo@6b%Iq8S-eRAe&cu&Y!rPoCgV;_O^y-O6JkJ<*~jlcSrmWJ>qAH6!FpQOIJ%eN7?L>U@T*D)przDv>lL&m)u4vO5M<c{2B8gq9&|WJ2nEs1%n<rqy;sVj0CWs$7r53|llMJF&w@C#p0L&8M9Tj@VOq&E+wEM(kny>f~Qf#qo=Lqq;vVO}JfGS6H~t%ysC7<gHA7N<{kmC;6qSa+0rNxQ2{Hiq>+}rbddDc-01Rn2?2S4Ns)nCiR8`U3K!Q_0(eg(uQO>Z+$vNAzG0H*V(DOMmJOQDXEL)kr<xJzF*kFsE5p$`l(uqIX@z*x5k|@k%uHScI7ZtB+2$O)YBu<Q?0%(ub-sqaY`qWzo!uewILo%3L#=kqF5uN@~g(#n_DF1c|}>%tTKM*&~H@z$EMp{)qJ(a*KF5m?)ai-JXP}VnWpJZbQxW<qD-6}(&46(i7YOCgWj3eG^mg5ff%a@|FL0xa44ye9>ej+@(hDcs|r7TxZ>l!n|h>ZsUn_`Q9Kl=YGz*bV?;&UU#==u#Bw4tc3M6%#w6xqoRv|Qv}PpQNtrVx@q`qtGiHmiACr{{AV?4-L_t9uXNoTB0dV>d6@I$>AB)FJbWTPZl)&MNJ{PkFKJ!~h%#u3L#;i>-@?_Pd%p-!NnhKfCCU-M@kZ-xmF;HBzpbSD_TU)#&HQ2J`0esId*xF6VUM#{N1@pZd0%8<0+tWcdl4SKyOFV^~5+vL+7Q0m5n?yeAX>!$12vkXi$L#<<_KpfF-Po4B!UUfL70ZeeA{IeUQIilebTCJ_3M{LV*{mX(fvp?GrU&ZzC!*EweNj04#27?NjLq;6uGu~~ETb4?FGOne%ei1|Od6fnB#B7vDN}kmZW14X2j5X&qOIOcs~p57)%h1oWi0dJ5KX;E%2ygN0|9)~r9qgn!P}sR_*|)LKhNJjjN8N1zVINcQzIH${_fSsogD9R?7^t+#14?j`}A9mBCTe&9UUPpeCyY`s7r*0iOC=gc#S6HKB>xbSa-Gp0^)gVD=EvgS=^J*W$)X^t1OoR5DI&@3W(YeQoHMj>f4C!3*Siih|~C=-(tF5iYqw)8&GP2!8xeNP;5CjX5`cZ^trZ({_A^NMTUvl0sX<{_>j`@w}QvhaEP`oA1<Z&H`R9NSU8wxiA0s$w&i;0lTJ@e)^aGM!&=gnAycFCD1}%onA_<ojv}og0;y4kHTa?77`Xv0N{kg^-S@&-{}+GXz0`f`9ra@n9c=G1OCbVV8+82-@R$sH6fKmDMp7@_e<<$+fKFywg)@!>aK#!r{Yi-v4eZM&O{yd9N4u@jZHGKuuZeylvMgn^6mzK)Bhh3QOO~MwnUnAC2j06zO*7`>|0Di>poI`Ws3{@G2<q!=6y(%FN1X327{6qHS8*U`8s#9w?}i%TTTqODc5YOHWKU)7RDa`#@8{^faL8jSp#=O1?@R9xU_M%<H`3@z0%ecN({4*oW)SbKe6*JBr1<?zTg7A$(}TMLPV||Nj-?E@jQc1`X!Ma(Li30*;MWUhRC0Z(;EH=Ym>S4{cI|Vs^Fq8}?zbzs+t39BBWgj{C>ElW1J&p$Ct1zm)d`}6W#u`Z+&_G~A_r{AC^I>qgo)2=<j}Yxx_*bEI{3)Qb)WuQ0m@JtTm5|YBv4iW-BU+P%J&LA0Dm5C@`Gaqx>YQtDvXbtLW!XU-#a)58|^;OL=^b_k)x*HCp1ZK!1<@;GuR?72Xf(H$WM<#1C%&tkXFH~&q679<ao!ia(}S#q!4?fYRs<G#=XHw$~4}rp67-Ny#lq=gZ{S)n5CooT8cDvZ>lneDfauvp#(f5HW<PMB@;tNFtmSAN*Y<H-4u*!f?fNnl*;f(<Pphx(sMQNyf+p)$to1o!{8|;|DOU<CyND~)g+7PP`4P{5FpEh$Af+w-S3m|RzEZKS}3UPFZqD`g9>^QrO=^OAEiY|_PK@_`)FbCo;dvc;<rc{RvEyiBFUPS<gnfxd&24iyXSXr&_PNNi>3IGndAl<1veHq&UCdV(#^gBb#oKh|A`+V9@FXtR0qnRK$)stZw;ClqA@)63H6(FuwZHdp!vau&mBF}2VXk)U~~y8^bRn<v#Q1sAENmiR3Q|yP(`5{R0yUw>GO&Ia*6@W5fUs=@!4KHd&a4(g7+U5D;Z7#BY0&7lD=K%G3=P&_~~wxc}!kc?mr$x>XZ!@?EPqwQ3B4RAq~L=z@bq_8fC@H&OtvUR2+-g7QoD<F*bBvlFnOz9MEGb$p!)CJt+x_AURDpCFaA6r5DiHM9jpCE1_ZmFofJ{i4PgO8syIdTWKb_;O6`&5jZ`s-OttFz3D67Y0^VGs_eQhZxsInpUlo*RR(vs#nYVP-Kes#>3Dz$dhA&+;=U<}l)u#!XRZz@+I7W_d54_>EA64O;_+|q0C=MMQDF6hS%uOtB)9rPjs{&RDe%1SuemfinM7}}I0=nf<(E*Cg6}~R3ye?|dsq6xg-1S?o`)gU9sp8W*Z-wq7$X5j;U$7p4DFwW<*Phx6W4$L;_J4sX{Z{yRFlvZVt9rQV@F-E97harXeWYpy^;hmCAs^eR%s}wf+zJA$the&RusFd=1n?w4j!h4i(}*t|MVy5iwmm?ve-$X6TdE^Ajoe6V1m%&2Bc%&p!z^+#HNw{2FDVf6O&q{oe`*K`Ka&JtLv>a0%>AvHHOV9BDU6c=y^mF=A9eN2~k_+C;)}FD*_!6ADRet4{2VsXea0WJh_q%t*5DYyu@b#iLtw-^dcfZ3+qBJU>ek);5Co&7;e=Xp(Xsa`su}~A`pKKpobi!{9_HMCBG?af1dvetF`Vqh@?I5XyC%X&}$K5X&**Ak3BjHtMX$4@^Xa5Th#HEAIA-+!6Y);vdYOFqyBW@3Rghy<N9sbnMj|Biq{pPG^gg3udflPHZ{{h>C+CxY}i+&AgB01NY~$yh|@Y>VCD_bLp?F$<^!tX^z|9ka4b{?p}kQML?K0Q6y8(cM?z3hswY%IeJ&1&%-vy6A|e%n*K1a-m|F)gsq=M41smXlq`uasRwxIWkqQRyYskyHVFtJY0jV_GkNT<2+>*jwQ%&}fEVqVcpl~lmcli-k58m|<7lrSKAD^UwN?bb5pGJ^ej&*NA#tDu005iRMAHTsHY=q(n$ODN|#ja2%fmPHgXr}6U(#ufAS7Zf}0O(ib3B@W&0kvX>M!VdpmW2Fdh=ZXk!(vr4j=aM7$eUM$s+X^;79_?RCr0l@tPBJJ8co|Dp-WTvX3$V4+7o_UrSOlA(WEJfC%=aY-32Wow9ZM{71x^7k{f`dyb9$d1E~mFL+KwY&`;G9SMufLH*Hg=gJ6Wk7Y9yzJZlCq$n<zaslR%xrR0diCLH?%dMY_KOt8=pQ5*cAe|ebm@@D%iHVd40Iq<N5NVr|B!)=G^1NvF}qO|)cdcrGMrL#Sld#mpifHv{lD%stec1o(;iHM4uf3W|c|DyI|91{an14jcM6VOS@qk3q>_wV_h$&JsydGD6Y36KOdscw?ddklRy%8hi{J<9n07;D@iD+D5iKpbQF97yy_6QMj5G8lW$<M8(|D#Fni$Mo(lMO4f?gK1m3$LDT2I2J^8G}fTyM`>g;CS6k#V~kND-R|rTJ35>WS{fm!;!xwtvod5<^oGxoX{gE2+actCe-Sn}o|SX>d>^03=NA<g)1q@ZtMvofAAQ;VRC0++;r=^hX8B~zTqb2HvNHN}{UZ$DXM8XJVU*9UFVpD03qO|52VXzw@q?p*n_d(a8c<kl;NYUcqQm6tRH^k<@m&T?C#H0j@xxd#*#K6Li#eMxw$xtebBB(ZzlPtjdxMu0N@hr7jQ)7WhqGeBe@q4h!x%qRO&O;f0bP?Y{^a-R(b?I@7^Qnr1DR1jyLqoi<o}k;FWsmAn=D!OXtspXC3n+~9pOffaQWGnS$zI_A!Pq{w7)JZ1_qDE<C(7g326w!<Nr1G_-u@tso`iq;nassdICZNUk1oCK+VGjRQ;^vEKXAz-DEhYd<kQ7<T*cNxmFxj8WG5#-)ty`?Ivo@*-x>~C5io>c6^ThlMYPhn$I%Icjwn_<GZl9pL1Iq<G-_uDEsYvv0rr<9L!-*$iR@WXYcj~BS#5)e&h@EZz6!nsD&)#>NA?YTx*TrKG9i;X+qvz?S4*3nt&ke@>q3*htcXhp6aQX*xhR4+1)>9ayIPQEL+0Y@1OGH?tkv_T}&{T#0Q<tMwuUTchhWtcx`4|!eE)bG8&A%*k;;v#XKms`N^gawkkX3G`^$$In3R0FoQ4Toiq1Fr>vp7=eqhV26nrqUZmQ6kTnx~yw9jl1AQcp^PzgOv}Q~E%7+tTqL{*Y>4k1_oX#{SKc{db+>ajnH^X*xTy%7FbZqqYei+3S&`KP?dYHf`<7D~MITWD6Nk$tOOXISE;^~H*7-~t4c!3tphq~<$pX|FtelnwEcU>D34lY(cr0~%Q*=1z<C`0#m7^9T_RC;`;AL;9Vo-ZCx$bS4k2?d1=ijZU7L9xqL#X*A)9vL2Zm&0l>+R=zNsEIJ37Q##(kB2Aktfr}QU7`!ybUGLKb;H<2WU+Xti7ufF)kNDuucIx99nq8ul)-pB>#3ejM{==TC?Ht9E)@+7Much2z2a-VT^P0$V}Y!xvd>_uA=4|WvOX{%K0a3SLHXFsUL=dl)H*S8;#V<eL^d;82BNT!_OYGX`Cw30MIz>zeO(|L)Gkhkh^ubZl?Dy%L(xECWSe6}g9Z&7>EdfITP?d?c~jhGHw*GCr@BO<y*i%C16t;xcv=P2p>$e^<ybGzUY*WPu#XLO8iiWBvQ(rH7Yk1cyFS-`GDcnfbDt6Kj(DUREha-UvbIvlSax48XvMgIF=4d`z=aL;+6wawSq@XNJV1CvM~PY}I%T7UIAA-jBOH7#KGzsxm>4|r1+IAZ4coMi39eWkS0zn2nGYvZ-Dj%6*aW%mWO8MYoOYcmy}t}P*Pet<Ra1?yQ4mfX-93m!F$(59wSsVm1F`<~vlT=HbH~ACA@$0*;2Z!Wz+@_bMFs&}7d9BF98lPRZ`oX~81{n2!ai`|LL3T7q0kkwp|ZGbWh%3rl`%;&5(mdJ#u&UbAI!5Gw{ezb7R-iN6~yQOtg{@fvlSocCW?xT4FI^HSZgy>5af^!78jo4f?CW{jLc{TO9PrTn2TJ*Lu^u{DkOsgP-INCBeCl`g7w=8+vU+l-Hh64Uw`f3y9ow1MF^kdrqBBTy%4s1e?4WUjf_mYWS7(wk~;5_SQ}g^ct|7?sv;L*ZiBZOh*xWdS^?npfjBFJ1FH|^_neIOKgl@W-t+$>giGhnhm;q(?~E*8e6Rn(D5Jlh-E%^x4(V*C{HW~c(<zh>#ur(#^ZW^Cj32pMWebJSed9l8XD{F7&u4!yg1#HRrW#CW2tfC8^a$PGeAN3Va=P``kR5#P4X0%CnwUohDE&FIv*cd*{b)N&>Ak@Ng+AT6-(;t<VL!(mY4dxOc}f`@#z`ZEKmVHpdyl-^AB@t`80DjJM<D(3y+@ySFu-I2q07n4lOc_>f`er-{HJU;y109PDVxD~u~3Lz*M@5$l@Jwj9wFAQEf>>fv+>mT?IW#bgeK#o(a?44XbYvo(#x-UZ5vaje-jglNcM8Myw^%&%(7lUI-|>Gr^<dMBT*Gukxi|h?aF4ev1Ft+X`ot#SrbjPk$8Z7CQ}JPxgUP7ekR9}UWiBp(l~9e8WK@ecgjWtB@#h}s`L@kE>Ew-3KKO-$fL5AP?UG&KUL3$q$X`gRS5@&grkmB4mKy)PcV)K6J01X|7BuL1SI<9BC$)Y6xy6=qBsi(Lk+geST^?7b*&iuN13L|(+ZnfH;F>ZM2pQ{J+}5;+36NKiei3E8W4!>KDxB4_#xW1$|tziBr(%v{9J^FL&7*L=Qx}iE6jqitE+NRuBzdzCEK#F30+$ao2`8r+qbO5nN!A+q&$zY!rvyUl01d|OJ7-KYRd4N)oGBz+H@1TZn)7YkJ{<()zRDz#p+1y?`V7NX;T%0K2g~9%Wql2-uWopRX1zK*edMb?b3)9Kl;yTbEGi6+CSwIX4)Qm%Oh;tS{>Gy7<+R?a<z_5yE+{lxUskO_Uww<8MnQQ&0Wh~_4rhI`T|$Pm}jh3G7>Gbq&g<5kPoNo$F-Fa8|sSfYjrWh#k}iP%aG|_uwEY@)!J<8h!7$8)ey$9%j7JZse{olFqp^o*4nz4_f^f;ek3d;V%d~f5p6c#pU>1pAR3L|2Y+QA$%vU{r84ch97ie$h(-kwncO>+?aUF5YDhxc#nD`dmJ4f4I7~3Q3Zl`dm9>2#i&2<1ql~D4GN1)95M#XTD-tyjd&TYhSxcsg_NqcvwAqmVM)#pU>|<f9%BT+>E7jvevrLo0l_{+o0|0qoFp_A)qq>YGd!tC$Dkgaq=-<0X`3ZNiF^j^ly$Z$CK#o&UIx&GbPUD1l=dV#J_OE%U2~FjxD5g7>?%%6>nInQ(OTu-;m&a2r%knUGC{dQBR(&~%<$ddV)Y0gw9V<U?Y>KUd8pxV5j+5C;t*T0z+SN8#^KM*QO`-*%!Kj*@s%7hKdl_3cv0)d>Wv5q;(IQcUDh|0z=z<}s9yZb0V6>=;YUR+@kq)dwhh0`p@6a@^Ry9us1)EwET`m=?6q*koJb2(hVHXPj0v)_S0WSc7WC8|tcOs2!1^6Ktfy9Qe60<*v5sdH;KG4Sm4g(MDt_n=BfCua!K>%R{%*FvFESyjQ3@m)WP4MWEyH&u07AyqTg<wGfZsTYq1q*l^AR+QO!3Id!3L>2FfeBs$6;vqEE?b&#)IOv0a}j{B6-wX$^P50~-@yt*&_HDN5<2kUsvx-?U7!R8zzPpI!37{l7CaDDAf2!sD6s(&t`BL~8j(ICZMTsqAp$P|0rrk2^{!jOVc;ClL5015x9@~R2s^=GKj2y*QQ(7J5lBc|VRExv$&nDDl;$^P!pUp{o?!`#ff6P-X&HJ6X<1N16PG?QgkY8+f%7pyYB4XK1Q9|c(IKU%$XMp<3l$jRd#Csdh(Ve_<ic@nSh#$MfiGf(#|zZbSiC1=oE8@z2pzGfg?n6q$H&Fuo5C+1l@)PP&<hViya2LLN-3tqz>#=Bpr*m_u6*IKMdZi8PXT-}eKG~}2XS72BPS@a!C*oj@Bz*VE|@S032wi9BTSb1q<sX51SpUnLUUj)^kA}0G4zTVX0{V*9IIA3l<wv+QBYP48^f@Az(_6_(_PDQ_Fbi}5D@2)Jf6$ii|xc@k+62ubIR<VV9d{(!<ib7$(AH_8Wl>iYqfH4I@mO-cdcuiVADd$nYf&VwbPi|TGm~=+{Iq*;)3t$GpihiWE}_uV-)t{WpElk*Pgm|7n@8*Du;o=7bl}S0zj(vWR#IY58h|{yKj6M7<uqP2b`piE|-hDTnn<X+3c=Jh^TUq)v|qRt&z2v>WFDOohq?NEKN6rb~o$-6Ak;`M8x82fRB(uXZS7I$-8yqR&3B93BCM}{LZnwU90%2jMsA3^^zyz;gW=Lcr+5(NowQsI&HwHnAD#Y4m?OieDlQK)K7iFX6`Tp3JS!Bb|J&U04xx|g2Z+*nd$=pdG}m)tF`0totrWKXH6c}j->NG(M;{yPeAxKK4yoN_3e0)fXKLbi|po0PBMC*j#3w8`}6;MSVi_HlXnGDU)HWC4Gqn%g8g2x*)J=WyTqr2Mzu<lnPZle&BBc<|22G$)hB`6ZN<$5ata>1?rwkZ&|%4lIxTNDY+^iRK&gT(ENYDC3M=#soQB7gfPd{WT87fHp&>%Z3D%a1Etjn-L-#tQE#vneJxo2c;)%`^q3g(4@|$MGEf}opsKmEvHWL640OLRa92^hHBQl9Vp5`D9CgMKSAxM=C4h02CB^0K3hT;qbh%hox0008P00988BqKgaljrS3B80Xm@tFPXoon9CY1~7}L11Q_U;)E@z^ib+vitkiB*h|+CSPnA)evhrUdu&A9rYSZc^H>GL^krV*R~VXj~tXSyOVgrOH%(Sx_QFeY7z=&qp;cu{d!*7vPbzos+Q_!-q~ElJO6Z_pj4RyHlo*tE-!5+Ehp&tD2{r00{P{v?VgGvOjXq8fNu*unr8D`L=BU?1SlR;n)lZ3MtD^k7}FEw{W4nDk^G-r^Fa()x_Y9={9KClSJ?=_`M8^@hlzmI4M<z0Yp%Xxb@Xa_5uJa(frMQ2Rmc0ns@*K^?;{4W8HVav2=*|NcFZvWC74z>OSlTf8_~7l>R$<(67O}@0m*~MJO13TTh1=C1BeLE0wyGqa=%8@&zPE~AfH<gjf1)QYY1Y0Dm7Ry7n&?x>Mj_X;J4P76R{gIed(z#aQQ)!7u@wr3zZuF4I!<5hj(+4(O{gK)#Jc7_0e)={|FLas!liy%1o~%$n|aj!;3!ci}}Thn_2^Z=QfxXv2~mbo#H4;i04On%F=FTn7m`v4B)YY4=8B_n7_O?txPN8UqKoOh1~|0<zBxU7>c&Wl^v%TaRie9m4hi9E4b@ujt91DZ)}1t-kTSqXl{7cZvEP8o=RRji0g}`?*g)uVaZWM1aPI8S2~Gz*U<v0p=b%oB|&=UX9ZCWV;GijV-Lwn0}p|RnxqmTxG0`WMzF?s_RW03+~V<6?+$yNit<er2)2h=`m&r0RPNN6`J}Bp@lA9L*iG%%vJ)28b5r^;YbRf&1<`Bhr0hj872iG~N+ry&Uc!G<Z(cWoI&0I`1C%B6eEw8N#3-zQ1ct6yG(SC-A1TA@Xa|r`SqdR>rE{8h;};Hv+ADiN^hKWOc>qviR<-gN&#D!oR9d931V7+e<F_jNI}b+#6;@tgbwnxSX5UucIP6YLE*sgnyBjlr_joU=on3x#m%2Zv!==4C#>+lU0u62w(v-B6ROqCHp4<TLLpvnBFvfdEpQ`tihi&TwSdaPS=j)=Tuxhtd3>nc5oK)(sZ1*EQYTS(YR0d7;H-oi%h|to`&uTB4Ap&IZA*(NJx*CC`rw_$?6mndwVy>uE3{YIC>54fV68`@0`_QyURdN>-J6yE3mP&_s1wby^YyBfhwA(L*T}h;b^>#tU2t})^bF?iQw)JOk$O=|Xy=vck|FoIQe-h8~EY*mo23E803HvkAEOFeobQRe1supJ!nEi5xI#qLo2nRiRQnm#o6^4Nk{N@CeC1rY9HpM6YndULASyDFJXR^>;GcgqST+^=y^HgDjmWD9~w44fS3nVGn^@&Wg!5dnRz?`E9#)2)pl3i+tmT@cdQPsF?WHVYxl^lEv*J`_mkq3}8KyYlDuWt#zr4|ZUpxX#cnYvZ9(;i;#oXchSLp^kUyv#;F7<s4L&GCi+amd)U(>7Hqg%gtGzHKZ`OhAI8k7Sz>M(-D`M2Q=N7c?TTNJL2w9G=4p(!Yy~TWHf(A?<2zbh8)kC}#;va8VPYboR(*u@5}EN&wdfDb=o>wr_3g32C2G>;(-W6rH*@%1Ae_YL%z4=d70VyytVC;LWqMbTVpJ))*-t3Gv*1Yw4Xa9G!i*y~kAOCbxZks@x8_KI(Dxyka7}a96i>#}uoTXuFmpMJYXU?@AU6Ujt;=ew35BNg((d$T7`^SSS<!0yaSDLhfTIWn|ghh_J2sGP2koiI?w0L}Qlz<K!x!MlP*>I<x57BJ{d9f@>Y~M^wLYfOd8Mjh!5}8UP~FrFQUf+8VhKC2Dw+jz6^EH6<P#L&c^H$pV=X*Ox++QEC69w-5jVJiOA?Y6wO1Qp5<BUi1b(w$v4~Xl8JPKO<5GkdVF3j#Ch*04B$9kM5lZXxe3({5DQPNn-V$ypmh(RO3ycXlyX^JQ0M}_T0_eVF6h~Wg(d66P{Hw=%_OYzaI#fvCds7@lo|wk{`nUz^196g7lA3AsYQH=s`G|d6=>d;1%Ex03}8Ip=Efr^*|-z$&sY`4R*neG&E}1K#~F5CD$RD#idun>PfBf$o!orA%oUo^|0b>qto_K?6!*CVXKaL-*uxwrZKvXN84BI_*GMQT40PBnmbJv;yDX(q*G&c@*Z@)i<bB6&y$2IiM88>|NqEEoLynDyj1Kovqu+;+`}S`Yy(XQZ9EAJvh#=#kcDay`&sC3Q{*@N^!J2F?r&&|qA7o?-aa~AhKWD&{smsmH$+R3V_`%aMr$>wXudxH%0=VV+vfxt6Tk!I+~nO?y#=e}NSLOE+wkAi06S-xGKjf>_`0nR=R2m?*Jno3+k8u1ht)o(Qbu?=T8pPGGkU#M#bxlqs-v)9>xyiJ-H{1cDkcJk*wpgwh)#5hK+g~>d31SH43FMTC1gx#k54WBEx#JUyuTI9HaZBRDR$BcZFgD9+}`F?(w~uE>P7w>#)L10TI)W9RasYJI)gGnHM%YQwD#uukug94HFZS<SM(-H)HVt}U&Ek64o*DO7u}2k#|tC1F-ow`--<lJke2LYt^@-b1(Im7PR1A_ZLC^80l8uLh@lt$h|b)abk16H#<F+0lK{_pO^70=K5ueQf@Ce!eiH;}M;>bKk=&A<tBeu4kibI}C|;V9UZ7MQMDUJ`q)OhQrY!xptRO62Q-V9^*d=2?hd`5=GYn|+2Xe>3{HLRbp6$--6?jl*xJZgcV|m8TLIel@fOks~KoG87j$`i>+_CbGSW~Cs5UV(G1V=%;Z1hG_by;rJ*&mO~HNs}|`W84Ks=_YH*6MQ_XQB~eoJ0Z?8MYFUg1qUSDqFj@&`~1kmbSOYVN3Ba+DplX4AU!~w^u|Tk1np*_Qy!kr72zy5|+jYo<4msR?;g{2CJk@QSdFIF9>NdwZ<xXD&UGy@5~zs!JIn<>Q^2YNVN(t<>5{*#YCH)e+4~Bq<r%@$Ps?w-o2V;PgL@8S#lIE1NZ?#ccDJ=oMDxe1CewH&k0vWAY-bm;b35p{GR3&y1gFn`+S2a{iW~Txv<5P5eW4T-B%QZ;(^di(e-jEBvlX6zhf}fVQD_Fw}3r({}`WY5oCcnR?=Nb&_SqiRUo6?tOs|{zbF6}qX&?{f%w3$w53|{2s)+b9RB)~QAi<?H~kO@bsilMg$xjva%lU<E;a5u<i!Qu#rCmn6ZkTATXtgvkJr+^6o{X)7rHBOl)H|Q5ZI@NgYuP-<(^$KD6QPeyo*Eyn6;@_bs40LJ?qN>ic~wL2g1&Z8|*UZCPn*@fx|vQ*IkZ;R)uBQ3fvU87#mwe?^#_;1clKvV~)y&NLG_^b*2c2rTTajIW0`cPN6P5L&usQj*++e9t5B!<jl)Q?(5Oud016gvCnZG(*%3!Dq)a>+CMy7<NwH`v}R<4A6zdBuxGp$XlBYvuY9)ixNB(w_Zgi<?(po8thiqrSIyf+fcL`+?huM_@0Yvz*9}PV%JWi7S~mNqR)5i;oA+t{NmHZ*FEyRfv!x0VXWe^AJ~&y&zSIrgyyN<R89ZPtekqs;Tphm&Yr~94HqO|cHWb)BN}J_-G^0IvV8^%%O_M*di4E*3cZy}&a5oV6%boOMC^3PCNb}s-ZqKU(C++LwVOJz*Lvtk=q-s{wHY*J%iR6wpjOv0UO?`W*z-<@RkD+Z~p+HfPdH{FT?wb?P+^WKHmzoXet*Gz;tfd3ipg#>^Anx!9lA!)<AloP>{WijK9SqD3;pRL&4#f6KceU`I=p^IQvM7eLfp1SE=InfuE!u(e7W?j02J%QF5m1+ak`2yf)R_jDX_&>;brj3?Po7eg!i6kH^db!1QXf4zC7mt!bYgBN7$R#v5KwRib%{I;Lf-Z~;4$ty{IU;FXXiMZy%@r|RJL8pNjlLpozq)OnVX!=zi<opVm9$D^g0EA=HoZZf!`>TgIm=^g<CC=uOl3u?5t<j+mtJX*0J_xe*<Km+3?%cKH>oH+4zw=>vCrcQ1DT#h)!NCy~q?3z!6H9*N=#KVUFj)DhpzJ;vlfoWp^p<rI||}jF3pSQGTl)ZMb@)LTL4H15~zM>7OM~e^z>t-3hH`{5MqD<0p$tPdoKc1D4_W@XS&p_eQ05w`wNLQ+D5iw#Q=Zar#5gF-+aTSVjYUupoka6@`K_6h8aHf&D=_-%8X7d*aVgkfe?u<ZFDakV>6Y@HPp{rzh--bdt_J90QNMxta6Ak-K1t?Mih|zJg1l+IhuJtYxo$oiwZGszmyMrJ38dM(np-UGLcWN>G!3MiXJ#qy}iv?cz)KWz1i(iwkhEPT$u6Q2p#)V?%HP`_`miutrd+O!fy{b+t_o!qtpai<^PlKAUm(4P+K0X24>wZGnMvZJMdCbw-1kvwTUsE%9aU@7heH1OD|_LJJi_`<bzKkGzFp((O0X?-jFb0udVz{U-Wo<A>_P5;znHiyMp39MRqd&m@b*P-7%fr@(xE_8113@_r!+|I6EMGOjF`)A_K@ZxivRJhf3kSJF_wLz%eT?YQ?x9(k(-L(ISdJrd+Zledp-nW(33o!8&{S#`p5^=a+v(Ur%emH{c}FS9-RaXjpWJQi&GCM>T)0nw18M(*#uBzyOlG#dsSciRc(vd#{Q0sYR@YD<Fhr)(u4QMP558N3Z?-1kbFRSBmgi-(`w4Of`p+c)fflahFZTo)m?|E?bpIUo^0;7%uG31vM+<Kp50(xga#rZ7dc#mSbu2BVhB8}jLqn#{>*8i0+{OJFNB<Lk3BDXFh|!EGDf<19cU!7AbVS!D96F<fVqq!Bv0?n$~hoCKPEau2U@<TbqBQ&LAjJ0fP{2JTPOJfKuar4_PARcREiY~5Y)SkqN!h<?GuH+(gZ?I)dK!zPOPjF#V7wzc8fp6qN0DbE-f?;P{qt~(Z|6N)atryu~O3+AQ*8NnrBmN{nPH(|Nnw@Ffg;66iMZoKyKC07jaUOj|B`GlAug}2P7D3y(c)vHv%s}UR=o9Yna8f^AUIIh;@Xg31Xi6m#0m{zksw2#L;Ta+&I20N~UTtHS$e`ytB9|7oe`wTJWz~goJWNMy@k-Oxzsc&_urER<_Jio_}l&LN&OzdPX6U{NREi%5-+nbSBrb9NAmzbpqt9Q{C>!owWu&Yttm9?3CstKT=5)&xIuJ~hc-ZpLX)vMg_2aVU~r}`5H!_41f>$OQ))h0Yd(C{L$AKDJOqpt(L+72jkJ-!pQXd_DK(Onl)Q!+L4;tuEQo10^YsIwjMLx{g$*EceZ0KOJ6X&2ClyVH$?k{w8MX+#H4QxIOP9ql-E<4+Ea5bI$*H;thfv^q>+@F{@nlL@X64SfjLG8Y6Q4O%aR68mVse{7ye=_At}kttZ~fVyNTcvF1&3m#enN~90=Kk|}xJswwqBaC~9_p9UBD9IzL^d;4U&E>Jp9=0T0PiOAVv<iF*MUswSU?KuBvJ^Cg7zlxrR7(r(GZ3SHua0JxfgJ2H<}cliJL8t(*dcA2R;<hV)Y98PY904ox`@--lrDWXH}d@Sq{sCI<X?+K7N6~p+O=Aoh+Zz&xar>kn37D!7_L6@muzt(mSEfm`w0x+N~ocs&BOE;#mUoUjx7R-qE9cY0z2!}hDMGIQsRZqUD`qJ!>E5%55oZvS%d7gG%Uv}?7NgbLiFA@-V=$b@wR^f^>Bv6acr8GN`fFsGT#WWd)KBAN}wQ=LMh%xg5iDEoX4J$23u(Ae5hts)Ek}a-p%hC7ThWN+_n<Hifww}O!#Z|!n1FjrV^M)^TbG@3iZ%C4Nm?hi9;=PHqXZDg8WE##k$xN``(LR1<w=BbaJ*6BMT}+C~p>Pw2?uUfT|XFW9~ZiGnW?7k&AfCj_*zo_Zi&iy>|%BfPhj^kpCeLpXgi^-VM;T_vTKKL@-*)aC;__R4xdSvNU%0;}z0G?+XojSdm>3fd$r_yCf*-7heaAYR{a797~cMOcwP7Fkv=wcI8(XO=0-Hb_1x{S%x1g`vbf=4zZY9DqYVjc_Q7p>9sdFvWt^6#cVf;9BI!&1A=GsLc@UE48`r@6d#~$oBN9(06^PIOl*Bj&%XwjwUDF9^D;#LsIIgQ5vdp}k^IaUW*gGheN)6~VKoCll+Y!23hgaoqf!%Y^iFVvAE+?sz(EGR(|}OAokQ;q<Zh+Kd|YcFW145qqhw=0IE`rkAx4kcl6+Z6xOYlFfVW&va$4<{=Kut_@rd%{&^akhrN&FFe1Bd=>_HCPy;Kr3fEnQ5TW9NRU3^*IjpI3O__>sNuToBC!gPTYiT9IuCv69C3eq<pVgt=HS&k9RNgX5kKQlJ8uV(B!&AR%acSt6Bp91?vxq;+UopfBl0<(p0CrhM@ekYXi?c}?<b-jEV)uC?AbtA9T$V~&c;QJy#Xnk*qu&}tJB|5u=-rU^?!CoMud;s#!-C1VerN7EH)`xc@GuZM7*5y%jGzXdyK&QpK%0kL(uTQOF+O}`sGUQzCBaL|SLsDE_O<YGdKD#YPXCc(EgyEu4`RdGIvaW8?f%L}|911S<H+ct-^jfT%fIgfxD^_D8kI@ppnDPIzREV3iZ)l$IC@RaOTB*_q<^~o{F<=0z!gMUI9VCbDZ_zL#W}RIGK&veW;x=V*k>YjwhukVEzLIUzg{G(@siLcoyHpoxM>i7h@2L{#vt=4YRh?2n5&2qWQW@a$aNF%RVYAVLPDA^Pq)1qAu6zloU;ic)XM-E(!!iTaZj42U=WZh!HsMDv!baA{h(jU|hiOhIZgIGhYo@bWB!kaWU9rsOMZaZ?q`2ATKtlsHi8T)}G%pw%zcK{fLUDx|by#<n$fkzGKQ^ZSXBo<fdf6_zSJ-Ubz~2$BOl4ZHX(44Wh@@@})(D?75FxH@<nFXYiAL*XcIgBZsf;PftZWp4M^*yad01Pu31TXl%TlkyYJSxRO0rexzrn5um4wi`!3YlKpdp-m^{Ib6eQ=wHk^WPV*K#s9#bM94cwEs#`aO1<qut~rT<;yyyi|?`6cUwn{EjQ8S4m$B`4&=tcR-IZEGpJ7O4qd$`?p|Y(SU)SkqcA5U1i_~m>LW~sIs)PWEg~0e8?0fh>Aj{K@-N$^AC(3dI)|3jeL;Uzg3MhqoH$JaFlE|3ZNEDxY-r)d}DP<bW=(Tc4Dg4(=*n)f-6Kq_3$KRMZsm;mT-<nizh1|tF_N{f&`4H?-DsUBj8{Jls7|^bwCDNQHmL8m<hq8Rf#SVnr6Y#cIwA40<7Cq6`)YOM-VTN;|H3RuQ({9M1~QUx1rF+Z$j~86*HFF;P8?%JMun#xET^tdYd2*-d81i41h}wfx+2h7%0p(Tu`aKGNTNDn7Zi69HVx0hf{ExVs$3HAf`biDWs3Og+Lad2Nii%zL33`)^m{HDa)Nfzz$FUEoGK>Xs4y&8^lAndpg2F89zmDHYFnid1C1bw92!q$_kcMN?C<F2cxy&_$UcIJsgqpD+6CGC`976K%u_Ge-%A~(7hHK*t&6Ep)8^i44xf?#o8HYbqi<UA8BQ+G%?Ph9l^+&=P0H%Uof)W?LQ^M{zm#FRB~3~{<KosCI`N_{<yifq+s@lo<Mjv@roHB&W?-Bc)bRko3}IA<@)ar{7KIt3ZN^kM;r}F3iaULq!2~F0!mg6%RHfvm?=fYJIXLW+jWrGNWUN6Fg7)6m7q^|N9?w@SC_L$8pE$vUGd65wXVt4`sZQDBMr}&f>%4&whIpeU6Dzh)Xuo#@nD8&o+432CBATXvh>%L>U-v4D3%-BZI^{7l=tyQ$-yV6g9XF%)WB#xa4LU{%4Uj$ejbiUWfpcCYXAWM8OWm0KX#51E=(lEbl$?a<V6;iNU*Xk^RS6r)id>ma65DRJcQnU$V-A{q+%oSdCjLTT)7;{Yq_HUKuM7xrtr_%q+}93U-427kLqp8+)W#!E8FVO$+Bz*%mznJDe;YBr{_X29M|(>3T5Ivq!SF~DfAYG{X!G-$^U8qs1<<D57B^N3x^MeztU2r6ck24hOY#x?Ze01CAIw4*k<Oc+DANBN>a9uoe;|^SUtjmqpu}ckA&v4hShQs)<+ux?QG`)8EL|%`D_UV%F+XWENygGfG?6%{j4rHqw6GIQ-Tbhvrs7R{0HMqX0U4=G81&q@A8ab*Rh_SZd8agF0Mm6svtKoN(8m?jPb9H2w{eCO-L?itpXyRouxBSg7`><;c&65(Pi4?aF-FCM`xY02|VZiaffA*Zp^r&rQkQDM5-6NelYv3(N$+Hm0~ZXr_NJ|i6Y@w8g@vuRA$Ja0Ku(xa&!v?FxP*k)3V&mL!tNx@ZwX$5u-kJP^k!AqSB4M5<l7Vr?l5HY$YdZ6ee!95N9{@=?P}3-tr3dWQn%+yJ%k1JaE$%rMDld#f0Oa3sTQ9ZEWTdVI|JVujJ`EzF9VZ%9pYJgH8O%?5aL81DzuCMNxHh3QC<WbY8jEElaGz-ai#H;s^Q6pS@tY-Ks*LbL3L)2)FyhrgJOt$vCX`;qEnfjYF<(<FZvaEgIj|V|uEYO83h@eeCP}W64?)!E)eZNnem%lN)`V%*-bwLgw%Tmt#8BiE!(}^eAcA-1+=M3TxDA4_=|B%geRoXE{PAxqCBvzE`m+uYHz_-Av)l3M)(y;nLvTJ#3oeJXJ=VBtFDc<}-G7hN1k^lQw^OMV#+#zRvqqh9Nise^edqAL3~B!0k#VZjhhh)HKbnLolk3%>1Sbo!}<F)?gzMopSFjG&nfuF~!2(wm4{D{^1S0%6fhU7+a+0*W)M~Eu}V3b-^}XE|{6O%$z!oNz?9ckxszP-zGabuzhx0TwT%<2s>S$zmwr1Ne&51dSUP2@OUVQnUV1bJzPTJd3f-s9L%KSaZAp+(@h^LA{?g3{Vjr8%%Xuwva>Bb3K1%!IY(G9(^NWeP!^e24uloJHpAFod9LB4ZN|;Tr?fiM)K`O!Y8VJkT0@I|VPEyxSDa5xnst<#H~Rc~N^BKndZKu?z~{LaLh-WnY$|dHQA7(S7re+9m2XijG)-9UV{l<jrk_HTmGe(nr{M?IINeHgI_lxlog1&xN5PF+G~7-=g`;q@ZC;|9caAC7L8kQv|6<w}j(<);s1}3KfEN|y5;Azb8WC%*p*EK+9o>TH1Dc}X(}SLRO6{`@T~o?+0~YjspfXa)$omq{X>PD3-e66wASgJ&gZyBMHszE$Ywd{_X6<m8DakUvVM>-3xMr&Uf+HkB*bLM8))lQf_Epb`SZQEbf1XA!yT$WXBUm6CxQtKVaI4LfsUE^MSI1*J!$nr1#0Ai$SYPEShHuzo{q+0<kVG8V!${M`|Jn%4*$n#ZIIY)K^8xe~fz?z)OD$z7KLt3<v?7SG8oVE=CVeyjnX;5e;0P^z+M_C%HZXn3YBKRM+c`CGw)vWkdhP0=&z#w-3{{ayr55<lqqLT4@Z3Zj@PTa$a>qz<^^<B5B9yf76=n*yF7sE%vqAnT4+furBwwS0akk5cmRuM37;x}4pumW!e;qll8?~Sk%{rs4AjL#g-lC;L84u)?p}JaoI*IK5CLP{b+z!Tew=k%*UGA>S!7lo#3PG9A*Rgf|N9H<G8pk8|TOzJe{BK<^ZQ?~EQ%iei$kFy{K1uD)MESj%hQ(9+w*9bSuEDO;MxyrW0U2LBV<Z`4=4=CSr=%8o3gWQ#@58kDXiE@N%^s1MVve_)E9H&pb?tZi`;GNvFR6J}qH$I1XVfob`iq?J3OvCNRgPl_6Gpp3!7r61Junp;(~T8Jr#@SCw|LzKxW5=bt}~k%Udb>1pPUzb9!Cs=p5lfBxv?B!9w>w6i_V0U+_@%Ij$5*GEommK$3wM;mBGS9A6!{jXz&>b86Me#8|#EY#klk3bds56c2#x1O{T8j2s7Xa$lakb&zUsuqzqDU)vDRqaD74C?-_CLs~a|@YFhIXeo!jZjA>3if^@o}igA42(nwHj|4X#NZPwyX`$vbjEOcujfM=}VskJxY8E?X@MglSm$M}ncYJb%viLI>Lb{)|~v_Z)im6NsseC29uWoyUkP|P2gv68&PsiNTSgUd%K_GOhCUBUz9cL_$kmP(Vp%DA7Mafz=Uj3!gMjg@!NwuYr|%Xw1_a9+NFGBFu(0#eR|*rlOT$7i4k(FE1noZZf!<T{>Z?KL*ckcJaZ$B$1?N<K)k4sE}=V|o*)lSwb_d9uzG-@}@@%g&13pBXa(jMqfq!^X*%R~!#iwARLlc;|rz=Oq=_!6(d4m`+{{2F!{Ic0=!KAOijp(^?r`c~BRZbY?UzU0wyq%;O6vi#7Y~yZf}2rho`}5$IjF=I~~>MP<Yaz-@0CF^a<cXcSr>;R13VlXyg&MB+|C5UBPBFru9ZL2Q+w)0%4s$dFQ%z#=T!a2XB79g~_UX+ueV*cbrrG++f2R)acV;MZ&V?dlvUUD|e+82pXL3U)X|$7=~@TSn$-3!m7Q?p<%?WDc>BzZ-PXujG*Np0R;Ce%3PIUH+WO39CB?pi&hMIU4;sTDh;e1!u!d?BKXhoww9Sz$-MRim}&GhpEGeDnT{UDgR3<sCU|LY7l|w&GZxRT2L65!Tjkb6DL2;sn9-(k~A;MYY8)9PZgC>HpyE-fvyVuPN>bpdvdXmV|xZAL~@2Sj7k7Ks693=CilfafRff8kgBF00IL>m%$Mo!zswoXI98*v^n82Ud&&44E5VRn3vZQ$Wa}R>elftsWM8>)`&sh|Pk3ADkRFqUsDly~Ei$GUYXVToJ}DJD3p?$WZX1(J!&tMxk+IFA<L-j#svGa!zV|pQGzq8Xh&^seuaKYVuN(PDZYgO8T3_1a7;+>PXmc*R;#G=GyM}BLSwPG60^>>ctmLP;OL7#MiL%T=NQnM8ZT=OB;PjlN{hOSV^sYJ34#gt{v>(LY?6h{xKhkmQD#V5H$)axia|N3hrPRnUjd@#Gn+$A%FT&G&cn>=Ul4?{Cs7D#V4^)@c8?ewuwwfz#t8Q;}vgw)^9X&L&MYlC8BY@}>sJk_wS5ryry%rF)1PZ7(K;Hz-%+4&p1ba61vsswro7nzQr%HO3#aE2Q-Q}q>RU7W+*6Bx**qWwzN0i$H*lj;+LCX<jQu1MdM>^`829kCWH&<s>@{?F(JzUJoR^|5AxMq)(VaXPujAT{hqh&LG<$Je$62b@Xwp$l=;8Tpi=UH<l_>GE03ESUtFNkvXgbZWWS+1oK<I4B1I`9tl{45ibHwvN~q1n%sc<^nKk_0}|bPFYnYTvl{gk_lK8gZ;YqUon(iVDn#T?6K%ibbd>s*dY?M_W#VkmXk`$(DXda_u)?SfbKyU#CmbP%r0qpnw_`1qof0+#vBs!>%sw!0YJi42B=t146Drg`aMnTmzc7SUNbDdYd58(f}-@M1BCZ{x(Tjg?RLQ+V`kKYNeT=S1)KhOfSLfa2Qupp!+q8)r?38%nH^ik6$!;jo4hXoxdUF05uAFjx*nD?=)#}f@T<DGn#Yq!uqY&#6D0O;-Z~+XvJ4S43-ufcO0QOtv^fCLz-s(r{_xJd~TM%9N~T#6$nLwk$AA<pa`vC5iR8kEW`SH*f5CPTKV4EAmA$OafINZ6ZjhRq-#cLN+qC>$fi?1h8ZC!JvBBy%nq#PylLrRNO3Y;^3Jx9XfyU?5rDJ#6S)k6)F*n?lU;j2u+J8Ib8NIB^tBuK@2fWab;ZdxN5EmA{OEsZH&<71)|;$qBtr>VKx(BL1(yKFYLAsZI}d{`wjSd$LYiz$-fd>{E#*V@{{N5mZ2Pkr2SE|%GqV}kZirkK4z;o6rWQ0nMmy0&2q<*m57}6JMQVJa#%C0SL0YL@5}dPy$G)zP0GBs74&1frhg=;I)bi%oxul>$*~Id8@Mf6&&2s3+2mht!Z+*$Ms!dG6zz+j7CCw6+B>=vZ9*a|f2pMUhIfTleb-0Ed6O~8K`I>9QH+03G-=Z9}pOqlJpuM0sq_o6y2#24-DOW^>BH*fop3I1U6Us-ep~zGcjsHK3@wV{~k(`x<^UHj6D4QF*OiRkQy!G|5iNSsQ(FHmkm94)N)Ou!4F6Xknwjv+wW4Bfw_9q4v@cucM-8QocNmgqyEi*SS(~*TB>XUpvA`pN_*x1ISvIFp@Faxp77OlUMs}5|<)>f=E>vf%dK)D(f$)!t)>~SQfU04&@KtTVkWku5$R6E`27kNO5@V*`*gRwuuIIy|+n-eP%JNnj(Vq+Rc=qbhsVsX%gu}lb~GsQ`$7vz<wF*yhvYg}0%^;tW?@}kG~&IV0vh{_<6$h*C$$BuZmItyONgW=XKuZ9#kdAS@R@MT+l8RzXlGfY4W++I{6KHeM3LsVw=#BDNy^S7XQ6{uwg5XK?11>Ivi=TEzvn$Xh@>mXOekJ5KAY-}7au=)^<)npdl#3(J+QAUL_WecP`#PxeURRiytlQcQ)0u33oT9*`VPlra`dA85WwL0HEwQ52Q7X4rlKLiZ(9|oF`U5!WVNmSimK_fi4#<nZ5^oF|_Vz=z9)Y&9v0)7Py0dZ+|E)=rF#wA0|gP_nc9E<%L>JkPrWaw~3Yr2F}E8<wshxUAQR*@kpa3Q3EC(eDSYX+G?oxUn2eX`lDs3cTZatd~oibj9H&Oho%^XnJ`HEKdKaNI;B@`y!e86*+5@y)KGXlB4BOoMW7KN7?0U}*c{hmwF`tmh&><~({ECy2-#1}Zu(p~e4*;PrX(b&;feO_{X31S~tD6UaAg{&c$h9j>VrP%l1<lH;I#Fp|zTd$R(^{bSlv-2|)B)d!dyAGxKL#?bCj)j)QeLDmW9iPi%ghcZ6azUz*b81vh;kP^kb0qvHrOF7p6;*C3R$r#f}%#j~dkr4qssb%$|yYBZ_F`wkS*53p6_YN|GVKBhA3=j;&)3Q+N^d!sNJYKhZ-|#oKHB?;Ljx&L4T+5@n6Lp2DFA~ECiPS5ZFOg@2o6kP8z10OBhK2>n?oY~ZJVj_i0<=LuJA}{L`2<Id*h9jk*#>)dqjDK7>m{x}m5s=^75@&K?YhwxGB%m(Mpqz@ef)a2Ze(haG2lhsh{jzCc_Sz!uXR^`bUV0wUfh8%0G<YhPKOnuTHfedDI?E6an4etL(NAqqBn>!zwLH1sX_BgtFncJ-Be1UOdSq(zqg@j$a~R;6F(wZvQ02Who}2i)Aa94z9%lksQ@lBHaoE_ArCKuxp8)vSSe8io*aJXbs|aDVk4_#=;25u0t!~_rLqP~FborUXd_PPPX4Is<<JHN(N$EHjr62I-W^Ru_N`wxz%H;ZCu<@1z!cA#+&hyM{kw*UaNMHf()9GroLBG47lgV8lNU4)^%QA`Wrekm67E<6U_(gM{al@CWv5awW0^Ta4C~ctO}6gl%|s@iJRYoHhLYp@v~03^s-rAZSaRo)J)$zwIFcWY69Tqg?{q}fKK-|+q^@z-%*45xML<XW(;`rU6@EY00zoUDfvX6kjX^<$kYe~Uxa+<8{|%-O-AAN_qvN8zeOT)xTJ|dHB%bvaSh?O*7Q;d~l^tq~QQ)2TdAwfTimvJTY*Z=41Mv`YUFWx6#WVMii_8!sX$4{vo(g3g&|}ntyL&%<Yt&OCxo=f}x?VKpJjiXAA#e$ppF3|0=pF^^i3Z~nQ>xTg6m%MT*zJiW{YM!3(bJa7AJILAZbPFMWLzVbCSE3s1!`ExHt_rRHQy@CXL3!mne17Wiw5#5117YuuJ>uIoXY6od7-tJ8rKGWKw_hGoVCYUlUch&nVq&~tibbst49(A_NFD|a2(4?>Max51+FQ4O%WwCbki+^`NDU8VFe(5SM5(MH9j4nlGg$xCIC`U;DYrVu6e~ZW7z!cam|D=p8a~I)Qh$NG&74X71h-v(vW`dz>N?~qLp?X9kx;ZF{)6u%1Ppkg_Ol{2d!n?AHvlZ0F7kN!VSk+zXmMk>c^25)YC#$yc$5h{vfu|iHk_{?vAH~FYpGjRnBfG>Fhj4prD{Yq6)GdXYoy11qspFL2OV-7Nx-w`0FUO8=xssSgZGns?Hw<|FCJKy(<Sf!DU@Y6ua<FRu0B=Fi3_^{7&=tIb+Kms5dN{g2TfaV_yUrB=Nfz$`gP`zm0=6pz=^)>4pqnY%N~CR2)tXnN5{n3Mi4*n3ixbFnUb2o+kIGK}|HBriv$-2Y`aA@xKW`=j~5y*_jKPPqq0;#7P-a<~mI55b4e9Ztgv7Y2rc)5vuqYq=3tvq>0MuE4kJY*U`vy3sbWN$W%IhBa>5lmvuhU%>4*p4{tzp;EN=73w(|2)%WPIT=3>$5H_84faLT;zpx*A%h42y%qoX(!O@8pQ>(}rqee6dSF3`2FJ$s|?*s(zswntS<Ep6ShT*M>`sWD0at<1eqnnM9Oo31jql;LosMbOttLR2R#3~vt##d&YiV6biZn3}}bybu|tfFybQu^caQEqP$AKMQm{%UtcpC{3NY}EsMO0MY0Co2kPxT5`a(~34K$QX_2R!e`T(hRcKxC}nO(kNXM1MI%zfjZ$l@F$+%bpt7W00W3!C7BreG(wyuOkz0+W@nf$1R8{=66mK6-gHBY?Rl#ylu?3TBgvyUN{$XyMU%a4SCMX&WkTFUKMWNTIn3bhe_%!;O69A}7MWSioP>BN;-@8nQ_UDfI^hB0l^GF}3z4dUaH%yu(~h@Y*ELG|*Pnxv;v^01t%R0cp&(mbr3EI!y-uDX*^yMKP4|Qd9q)clS*;3ay(Fs+=xowJ9BaTCK_Vb~4CD@gv}{6<b&C38i3K}B;*pNH&gPGt+7Y)Pm#+{Rlx3^do`5&_+zITr_<ctpG_Cn9lz}R80{u1w0y;Z^BG24nrjD3~+xTnPCeS756ZZ(Ed~J!2khwuJ2oe~60gy?>f4;eJ5~>YCzZNNUdSR*~3oA9UkGBm)F%HZ`k;7*-sy7bNT|g^6OXx~<OAGcra#9=|i$9ZTmHG+`eSAAXHkK9;+9S_E`#_>Dp}Q$5^0>;8s30|}X-WB3$f*A>8Eu)HcAo6@`m`pit4JIm`31FA2Z`@gVc;OwKmR)IjB`7ZhyE42gqg?tP1k_{rSmEs|D^v-;J3XdjXP>cNPkQ6a2o_2Ead8imHEPB;p7Zp1v%e4|MSa4S2b^Pp{?yxFaXQiq1^9ppkTtxQ$_G6DhiYTCH$==--|f3=@_J3L;u`JlAr{6tJG$Z;idw3o;d><U4Y}WPzOlpBi|nN3Gmk(W+5Vcx$lO+aC3d8p$pqsOUE*7zp|iw%KC_7$%dKKCQ?dN?`bv~ZHzkrW}}T?2G>Gk(VbSy+Y!YB&V<OqCQ$ndvj`sYPk7V1x;Zq8faAYkH7()Tg)_2{<^W>DM77wHNUs_?hHd<tDJz5)t@{1B%^y|G)t_IyfF%p?BT@^V(vz+1cND!YfK3qTZgr)Ne}2ny_^a4J???`>43DFjuL|d<e{5z6QStHqbwa{LLth>+=RYc1mK1xFv5BLEr#>SYAv=pU3D%ZkPw`X);j9PP-2S5*9|Pg5Jo{-$9??6ognwlrI}a;6X|nOtBpgWrp%W&#g`$6AjR$TawuN)T^3pc?QSA`6yByG^>MP-Q*7sW^0Z$mv7$WB*k7a203e8o-TtCVa+lz%EOzFnXf@C>O^f+)3rGSbeY=;_XO_gzvLhF(70;s7@hToQyuq)^kKz%^SI&&w=@S=CJ^4IOM^JW8A;VwtVH(+yhKiV2Mb~8Qbet}J(pplROmEFKTKl7grbn6Z8{1t(}8nQ7y$lg+ITY>UM%U@1EY-(9Zih*#g>c+I1uvibM>m}pb5Wal8P(=NtlkTE>0(5lmj~YAd+y=u)-me!jA>?EvrqYL2qI^aR=1m*(dWo-b6V3!=Wk9CuGXeq7R|0X~cQ&K^JnwCx>ZQMwdN}AhNGQ%O!y(g7y>xJkIuts@(io;Hm5f2&eVo5HrcY~#y2kS}TaCQPXZo41e|`40smut{>=w8mF?1M27la#UuA#<LY*5hacG9<kgrc&I7mP%JW!vA3@xaKmM#j*<cDwE5@<Hqta2&>(Q4MajUq$Ak&R=GjrFy7t^>KC0RtVh$t+*za5*L9wq<I0kP#0)<0LX7uGu@ZkkBH0CYMN0o;}x$jS3=zxbk(ZXe{s2`Y*T%Z+zQ`LG;RcHM)9t#3hd4=QBglP#zeJ8o2$?EKK!${OkmG{ygRo-5-`_!Wt~FqD0;=6>TDr33)wSYKyz(>t5Cqxv1@2oTZ4ev0N|f0voQk#$JszA3Q{uhO;zwRrV8eV3Acr!>#SfB6sXjnU~r4)dq%A{2A}XtPV?y1?EmKe>1RHOgvQ3!yCkUo#PoInsGg-*zkjKGyt-iHGft=S*tn~pH_@dXz0CeR=jX!N4LBiBu5H>t_w3Os1vrFIrgBf=`IZ&Pk{jk?l_n5qHfQri)meB6^UAAA{#UMORGw!TUv=W8))n$z%M<p{bjr<mQWFkKJqX;J6cmUCMQi6cL0L<#@w1oljac@k(47T@u1zxJXMA-u(Q<}9+X4e9P;MUaSUh)B)TDw2=j@RqgrQ4OgZEso&y^5xugK+!-1=I_0<C5uv=nu$?xfXu?!esa*`ho(a|T}fdDnMczOwq<x+Ia7X>LR9%-D^EUS|&gl<9FZT$pfE$y1PUC{AbxH~ToMZ1r_l-Jh?n=-RE(lLe&obDK4`f|sRMI|?Nd^_4+qm^3p%<HZAJV1=6$fN+fY*4fd!s|y0`6G=@!Vh%$+{f*~p!Yd;<*fDAo%)HHHq;doV=r;@e)J9}`j~-mQ<zopFx(A1KkJxbQxdgmX{0z^K#Y!)Jn1FxG6o#NctdC{@+R8Yw$QyU&0e~%&97mjWM6^*`47Q6r=b;%SS}4wk7+Dv~&s|;`?*v`I&G0O=Okem7bXk$1ME&7MAgtc>ok>g^hGcL|oA775&aTPuyW!soW=?ggsw5TBpNm3$<oWV3+be%tmk_et7I{fcN!fX=tEgq;!_&SqdJe>=o@A?WPHM3uBD4#A7^SQO_Q)RBM^AOUDT0d|`BmTN)ZwS71{mcg`i(ja5F9vLKp#Mvkks4WS5zmytjV(diSfRE)@arvF5qkrhfl|OibWI2_J_l3dz1v=|45L68g(xn;9-{e(kYFnvJEPL<!^Ns5_upKh@AQ3WXntIT=6aVEl^^^6C(2B?zH4UfI@uV2@Q4WfFYv$<J?RRZt64Ue4|~Ee9VK#c%96G=ZOZ2(#}L!M@uhSVoKIf<A<Ox8y@g5CAPX9E5dH^I#L0~C{7T;ujAqx2$<krv(k@}S9E!aT=<9b(1TVXY49wlz`(Oo6<U@OmY{^B?EjZMpsx;<pyij8>qQGh8x8_^7&I$bQ8L3olX!!{mq5&+H(DW;&OVTjTz{?%hh?ISk*B<EAi$CtLsPDjIqR5p%Sy!mA|+)1fZo4wdZd(D8?7q<gKTF-bxZ=!drOK*&;-+Ehljj=VNl$kSc!5OSdl!?QdCAxon<BVF*NU}SLjG@#3w7tbhx{L?Xzf0@@Gs*PLG%k7|=}tZn9YKK|I#XuMLr}FXhbWzAvFC&s@uxvI?eD{BQ)LWC=AF?3xGVvFgM!z!^sl6tKQX5Z9@HKFV5V(e#J(VNkcyu#3qTMDc~^O3!~rSS?6IWO#N-a{N*x{Qp4}=w6PITv8^@qUK!H^KJSEW)pr=C?2w92)CACzbwAkqLP@LdsafeAPY}~Z#g0;e21fd^pP8eLVdlnr#tj$T>)BZ^i&$Jv_f&PYTwoM03dOEWhuVtJ-%610hW3R%;-e+TFavAm-#NQhF=nmB~6r`JD_yI7L8X-UTRij3QX@pp>qsZbTqWy&0cV4o0<vlQw5-W&{25>Uo4M7Q`yYdrP!28rUc6MOvlG?f9<In%(^J28tUC<Otyw=q2}FvQ~g4avHRkJP;%1=gL&DI<FPa{E?wjP(Lux4qr(wb(TO1B>4%PMWB1PtJ4c9j5M&;o<*nn3tnm`r*jXPmu%>%YT<o5ERlCecX~TmDYuk_!w;yOaFPui@(ov_USroLS2o)g~SbSuY*JZ~cBPM!YQ0!>t<&qQlv~j4JdFl_o@h!hpBHg8SB}!MH__xB_S@GUX?45Z3|6gdT8Yyu%YVdim*1aC(Je?}G=Qsss!r9y{Snp!89w05MT++>x?UzUL^hy5u6A?17C|}?X9r0^aB4#+Kxd=ehtY1(l)Id;N8x3Qglc&V|dzdzEtvoM<H~;*NO{!H-_gj9-de-Ao-Z@5gjfLK-`p+y#uSg{f(r;v%#OEk168_pj`%Rrh?ZgtZSi()+;g_=-MX%Bo-acK;;#+jMKDud|ROL1Yi<+Hb!vNVzc=4{KxahcUwo@uPIRXww@Z**W#lhlrdbZ4s+Dzc@G(EdJ(gJl!A-IFe{aa9|5ehq3(L+<(%s4}b4UAC*<?VpyxQKn4TnCC=@CR@G2<RbcFtzf6mL&%qgv_ByCO*@iq52zrVxQ|7j>FE)6wBQ*@lS4D>@1QqK&LkcCIGShM~MAnn;NaQzlT4NK)}f9-ie?hQ>i7H%`RfIHJ&EOgT(QIz84@<5GX0__?)KR6ZRHz1bp{4n@RR2xtcRmB?v`I*j!Hlt+NtDh~M5u2c%R%IG;kNSp&};QXO9`4ES6Ow)20e;_fDP!YZeElb~<9F{xl(7*U%~+&CG!-CyM^(1lOhkKS8&*l>J1iFji2d?#9LTG#*XJ<^c5KUCPf$$=o{3mQ@}zc@cey@S*Sx_hHw!CelvdLq|IY!9F$(?iPa6a7gmd_#1%!0RDr9<or~{th1g(&;mQ&=F!iNIl~ab4(uR_1~u0sg0#t9|nqnQbJJ@LOb`EQhhu+ytq|#UTz$g)cm|dP?<mxoQM;`qWt#Oe>82R0z@cUm`b;>7C&$^v>g4B-Za6j8R})*JtD<T3oUat%Q5^UBxmj<mRt-fw`SS~D9kiFU9=YG^6|^+k-0)Un<!k|ij*~9dLHj1hLPhul?^N`^zY?6>1bmgAMB(0BLbKr)<azvqY;XZ*k}@i=Oy{qBZ5yN&bmFmX)6Oxf5NqA-eh#>`*$7cmeD~c43kb$46+4w+UJ%Ax?=VFv=X+4G90Fv$yiwskJ_K`cpuy_7~^eQzLHIFRb7GvZB7UQgv`e<Lzef*G?*$go@qMwl5cOYE*WoZJxK)06>?TbXuDHx=T85#9ei*D-+92ivquql6G7s5se0mVbQ2)4Y14PynkG2j#_SOf$LXJ)Rrycxox+-wYXGBC{aiyUaKpT@wKANSkG3Fk$1q3(ng0@xc;EAHEjxYk;wwZge11nRl+ngW#x#wMgoMskgZe1iW+?Z(7I`K-A&{3=8It#Gp_v=aAeeWcN(aV7vhme81acpE11UC4%?4yYv~;3HI#WZr0bgk)JsC~AvH9KV;kmP8BEp|3Ve3)~$9NgL!%)S=(IBd$HUK!FNuh%1&JZvW2m@*vuq%TIT@P!(yl20b((;hs5AC;VcDy&_eYoVsSdUh&l9>}A2(tWofxB>4cp~b)wM+Ow_}Fyh>a0dfD~;6^@Ki(<1Z{|GwOVkL8F&PU!OU1%6Es|=$LNxJN<J4Ijo+E@Qh$hIVjqY=RssIeu$Wl!STa1TiPX@{u}KBs>uq~KI*rS7AC#>9><+ilgIT_c4%4|b&=p~FcJdw0?z5;Dj%tbUHejWBC7~gBc4-ZC$qP&fsBZ-MPVXmK0}L-;R{}<8tD;PrfZhS;eY@5-d8rFbusk<=<sctM-Ms)aH@gt^n-m*&_DYD&$#;EmoYJy0`Aj~(M%Ch!@JG^b&b~N^G-Yt=6@2L^gP?0Ypi9?8Sl?LsQqtA9!|PlD3*_QXtKM<3TXDW!&)9}_daX<cKs%Pk+iczX7hxsDydp#UgkpFRP1YT1Zp89>KQU|sWUd*fl6qD0rE8ley>kA`+j8c-EgY2631*01x2=}oYGS~cBo~Vb!BrS_R*jHV{baX7H?x<x8d{5(9r(C5VpJ$?6+79@p=Tgy&Hq?eA{M!;g@KwQvcj9_0lz&|p9pA2;pdlApZfw+0uVCXvN#mfpfCp#1=lF^9vCpxXGx&F!InVK>b2Z`il@f`Alq7GX>kl6LxmEIIPWQY0l)=qr_Xi}zy5l7ymz;5GBt%7qimt3FlvL*%7!ZzqT;#|@^8T=G}Wm$Ht7AFNM81<2lEz_9*GooP6Lk@5WqR&iF?aDN>BInFjw$9gvo>NPv9ZTM2d|cBLC}D-^ngyZF;IN{|gyhG%m(PxszDlRwbOgqQg^6jC5aZnoW_hd16=+l9zaax|z$N5>)1lUVKsHWCM?cP0NH)MU!fF8qO22XV=V5ivZtSx4lYd75iio+-4>aR#OIRov1_uy-~50r?C!QT~u>nac9=hzz4v3vB7D6a`$jvkon*dwx<3Z_d4Oxx+`?h<~5(XgWWD9m_P1~y%$z>GE08aECbxCzgfQ9)E3w((`R`1Qaz2mwoUpy^g4RODM*(Yokbcuu`09N8b4rS;y<^#lc73gT4-jCZjDo(BFjmc)_J8Z3zh6LmnP*ZEcrkp9Hy9m2-p#&k0ceWkJ0P2FuWib^f0zq@rYh6e;T7m*gQ+6^y(*%|24%6TBjw8T7K%mG*!my@bAirgzoMQW8aOFW48JNXG@|Xc!pwTjyVOf<wp>bE$E1|qw+2btqr!7_5_((R+JjhuP>i{)cJIE=rBJ{Ca{lZKNB`8_%tpM&-T6m?T*Po{i>oCr?jA*!=tSj02VFtIz1ipQ*j*<5U&bo$jYHpr*~zgZTHjz@3DqJ=dSzK;O#k-HV<ML=c!Aw=o3P@@X%Oj=6{jddSW#+yI0@BZFJ6s&Q9GlXh^~XO@(>>K<-&>bb^71>r^fS6LOcZ`$PV)q?6STANs#vz~d9mC?aI-TmRAdYJ7wT__TLyK{-vZ9-62gu40utDTHK}c%6Blie)U-4O7jS55Vra>ebE+WuQ+eU-}WlefQ5Js`h<(Y$}$&A5=*H4ydwt<{-|o^54*JP7}xQb>yHe#g4gmJIU4?>Jc|6&3`W(g4r}d72@mF3l;!gZLKCQZV9WyOc(L59VERDI$aof9aCf>0(D!$q-vJx4nm0Zi%+wW<>)g$YO2fZN5$Zz*Y&_S)FaQa7cduLSmh8Mpez%@Nv|xw;mGQs_K6uTBQ*W&A%6k4@$~fdKHGBCInLg*_l;`Y!P@8@;z9_rMgzJkFF#k<P#nYRVOp^yL}>n<9m2b#8>YV@ht<P;ey8&upU*sw6hgnt7^Jp3gT@&JE4<b-JqOj*3t@t_|9A{H7H78%_?|_4*;<@$d<G@RiEZk#YT0or9X|DBDZx(@M%K0=mXLU}i(Xcf&7lhzxPIz#7~(<+0t+4;_!r_m`@8-tsr?2arHGQ{uP!18c@T{Q<^ZWM>(_(95cnW(02LL7B;5d6TG)USmsX?i|D_PU5`@893*p0W4SVS~X*dOpH?^HS`MFI6dUXFsuR(2!P|_7LTU7Q^UxsIDR&j0MmXn;XVr3cDh>`tgG#w$X?bG*Zfv-sSv!P^$^Cfx2<#;(Gm=ab<B`jo~Mkp6i*bt$&y|EE@q!sAdlSVv;7I;0j@S^lbc=kdfz|l1Q@)#TZfybzVdvW7yQcy!SVv{2_SGJYfnZ4d+eXs8c;V4WtmmtgyK+kVglR_}*TH^F%J4Xhs2NUP}IKjGopm@f*we`zv>Xb}M_+E+kXTQ2B^B_@WBa8|du1<mzps9X)dTmqzw**T6mO6dw9&EtQN<mCr`{#)Rc6{C-!!%;0j%n<HBPP|;Mz{?g=c!Obyk$aUg-+oB0Mit&;o<kUNYP{Mh=xl313L!G61ok7bl!=cGKHWcYI%31j=oO(C4ZygwW@3<Dgx&BCl-`bK4L{p_MyH6ERg!{k%4QD%Bnm+gdQNb4(d5JbgT#)vv3i#o$T<a^JdtAydn+%PMZKi+tb6ehjzm;p`<+42Pw|=1f6~D#VIT@XnnZwtg7<qwl+_FgG9I#aaOYkFv5y7AM1$vc5WCoZ2tKn@G;Tc|9O<s%@d<+@sEa>jO!=|M&y(&QNj`B91UxN+-V<34p+Le&Z#tn>LMzkU!>tAJrR!><~@~?>Qk|UA`-*5v?UIVHk62o-=*tz7XDa*R4g4N7h^<yvF144a=>mGDJU}YT_GR>qKLCefI1u@#8i?(OaalS4mF^9NeEpKihI^RUWj=j{DnuLs_lFEBjyNtB9-~Mu9KY#&oJ4TxKB}}4!sROWd86`Vb}@^PX}J-0kNGCrn|wMjuLo9#m4`s7Kg=Ly$P<09aDz0UD{Te`aRY~_OS)d<B~#BPR>#@!MlPYgdHSpr@w;d*|NnxG8V%}`N}=i{yzUyN(|MU`JI#mUAvk2`eGEe?H7oKgWw8O*HY_8nSPA2*bNokv%h%1q`Ic%xfPYLqbki-6%j(@CS7b0GOgP4>%9;YT8W9qBy|%4Z?>RAhoizex5vn^j`73&tO>qHu!x7oDV8FZtq@DtIC$}c7WfN49?J+3wcQ*!A?O*8o?<lRv9W3Wp5rkIb+n<hl|qU^dm>Yopa}>WeIt(<I!D_)6FEMSz+1Of=~=fA+B*Wqi&m$?ruB67^xtm&<4$ZwT#5AHajH@fcF!m}@PE^^*6wYq?s9I!n;=hFvye=LU=vB4sFJ7ffMtqO(tgw#h9*(7+IsplvT%uf;rQ0)I~1;3%)0<I=KmDf){wb+UlsJ=!EXG=_2>;H{*?b$$#0b?@ksyi7=Dn0d-a8#UPi2uv$?~Q3A&31U`%R3md&rZ=9P0?3ZDq<^OX*jBW@9Gw(x6EL<BJvsu?Qf)pr%?DJC_G&mGgMs8gmBDc_)xCWh@V<{4I%L>QN!z<=a`6{23@LM6Hhb__WEY)x8ah=auetE_@|kF-cu@S9NnLyT-fYR5t$L=lLG28*GX=gz-2AB|~zRW%GKfuE!GhPjTC4UY^@bG)}<@P`pH^(*h^-Bfol_h+{$$BTcJI1In<H5UfXM$w1vA(GRlL1`%5cL9RmIuA&(u%|cSLV=wl(cLlRsVBD#D~U1Yo6jHB_H>mL?Op2gl9LRYPAuQ*C=2dgPj`a|h4_FY44l$yg<j=H+;~*&&!V_V0>r$}U3?}r=sQylqQ)3x5<~I@aZK>%9UxImQ8<tQ3O=@Jul#b;l6|zg`it=|m6lPN$`Qp+D`^)D%42pwl9U$(RS-h7J9Qmrzvh<gfSa~qF316nRXhcTJal{53M2U(7I<Q2#7u!ymx`W@Be9}vVFcyNy`hN7Qy;*-QSR50iF~ImdJ;~54hfFu5RcJOB5vB}VOz|)=myF#Sh;IEP1KLS3^#8r-B}ab^>*9a0jL|)J8N`#OqF`<GK}cUwfv5zJpfbiBgWG1ezcA_8oW=2cgtN#kAtS!=K>q;7|I2sp3G*(G$yE5O1a}iqu~H@tcPvJ<Uyzp8W{TogI+jG669=^U}RC{FKQdli#9L6IWe3xDWX*2$p6Ft2xgFhBZQ~bDys(RD{u^cb*Uu24O4-lweL@C6eNdmY6mZQH9Wltr>?$vdU&rRoVw$WH9^H%TuytKN%a8?1<CLcJ!dD{*rZ}l?iPuu4COMk!DJPpqo%e_eQZ4cJFThOl7L1@`13AzDoRi_$?q4FNF9j9I)s@B+HOfCPORorhY<3T!DWx3N1j4I(2~CX=;ANS?u=bhzFt|>(KuC2ND?;VhR`z+Ti3~j@L!}dBw+IZ0`obuf^<}iHrMOP(s2a?COPA2c})H&R>=&iPq{|ZD|zLD_yv{8R1;Yyhvo;d+=h#+qH63Nx;5!T>gNXbU>&bWe5<VH<nC%tMQZSPHKG-QkjE`z{M*6T=)j)cnG%RNdPBpq5<4Rd2l)Di)aP$kVJsL805=>k(#e<7AvN4|PA^>oNfL&miEuF<GFFIRP>S%HnnG+kz1Q9Q$ON6c#+T$+u1YsCUe;VnISo7OnkeYz4660#eHZ@@lQwn}XF?`^=F#<WqzEC0oJT0I@z(74)C~pGM1nD;tYs-G_MQ<Gj*OQ67O-N*^>5X|$<wzcBA@b%pg^@CP9AMuS<kSp4G`;?WCn$Lk-(0~-+0HO)jGZexOnNZGnp0TQ9Y)UJU%BIbZU!WXE2W6IIGg$QwT&!f<LocN!!T8{>i1<#YS5o>kIT|=^?M~%3>}k3Imu+j;)*z8jq|425&uhH{dgQOE?bLpx!cMkbZ(|+^CJ!yr`1{lzjh35`Q^L#Db*36#;Em{>6|1Qf242Ne%ZS<;e*MY9Xa!Qhq?xOfbr-)v&9$=Znzi0-)XxU--PWfs1@h^fKJyiTNzpw&&}zwct_n{gC10==aq`<4t?+MH2iBDH?Tv2^ZHaARt4|a)mkMivK`ed8-g6>hGa}6@+#G_rInw8Lb!hG|@Tk&_4bRA0vq|cA>ShqCGG&UaC}X1-jyE9#MYuUL`nEiZ0K9T8_@Qy%qjGB*g_3tKd%b@M=Z~yC8md;+}TjnQ#H<cI1R01VTmpqg5<4KOd}2GS^Yc{YG~859fd^0w}#u`gtXKQ|YuU$%p#_wiJ`FHbc^|^o42e?K3}lKu%Uxut<H}Pvppq{$%=}tF`n#TF-X$goBvN9JJ^Z{2#U<%Jht$ug5L+dOPEdbJ3D8n<(O!$i*Hs@sG0+9vc819><6jbXkXA+PeFRu65&wr7#17-Z|_alsZyk>1dCD?x_~kRJdFb#=n+P*C{=v`K>@WGzMCm!hDrUn~>yGRcnk#3d_&Iv}YpXgig9n49_NsR`$PV;lb<!wrp#Dax%tb+i~fgK?=k*^Ed$yNk+wr^xl&6Tn_pd!Af07@394V#gz~dzw~iJTj7Ct4Y>=mqlMa39+xL#X*-vJ{r7lEmvskBR#haqvPMY6sgc!eoYau*fs48}8V7VTp?ne{8O=&DaczxoxD6N-MGWY?44n~J7ZSDe&0AU>em&xLGXiu4%3NYNE;&vwczW)RCKxSnmeefo(}fb7zn307;b-y_eYggOZ<ad(t2r#X4&q)+I-mi2W@S|O*)W&h(Y~T?Lhi|l01Sm5Q{3bb>7@<!>8c%&Sq1;RrFHFTfq!2|!Gb_7OTt+y^6)eq)w#yl@Xe87WRY5+l=YXu;$C}&r~awk!51Jv7ujT43a#F~9x@0~U*ME#UNE>r02yB~Z471(9VIU8j&%ZCRrtRBGRo{w*3m!@qHArJz?m=;7;dx^86J58XHN!DDDND<RjpOz8m^4se<3339wdv(QrAqSPX3411%G^-aKF5Cr@?MDtty`W2k~ePUM9+ksWxC_lfX3%h()Ka%*IYrrjDpz$a+dhu7^E}=Zj8S3p0XNcmBoUmcC!Di>uH}_4bUgIH?ds#8gbwFh^s**<I)CQFS+2`Zhu`nf~VG02r-_io6pl!x|lF5JqE-rQdl*r5$Gxd{XUe2v_S?k0~Ma1}eHak!oLMy?LTvB3%F#wS5F#-xlk4V1sx4wZw8Yjr>18$J=atQfU8;Pb4VC?kN=({tX9yyjHLpLRDZv<bHa$eheVbHn*Mt=0Je;^+Z(^@(;^Lk?W2oZKZW&tCsCc1Vp?x?~NJ7Wex{<qJ<vw^JoB?2<fw(?TVp_dGPIe<xt9zWa4f+JOy-s8ZJuJ`M*WwW?R-3oLFgjlqz(G<XkU}g#S1!OSS@X2{^AsLLz_?6ME=WwU3GkVN8mL9r;>_PIw=Xt#T!FCJ$>xz9)IQyyos53~t>u;^32f(qhoy#Du}S;ocj|M*C=i&U}bR3OGN~W~Xz92Y_jgrE%+8e>)MVRP_r-lc{?*?^eSrEsfr}8inrhb7p4vIJ?j>MnJBi+?oN(0tQV1OWb2vTKomETDnHooP|W708_V<jFE%;8?>T!uX(<rL#>Bx2~#Su)>b1$?7Du~mc6_wr;rMfoL8}=peOSvTG29*uN&uwcD~zv1}7?bGYoTN%e?bjn<vebr>XfC&Fj#a(75q1O~Wh8Ap_RD56MCxYpPibIoIT;S<4MFSfmD*CjcFbW#@(DA=>?0UvVc7>_(ly$H_zHEq#+s9_-U0r}&-gI6fxkwv{t?Q3<rQx)z9Bf6%_UsPMm{NT!ragi+xp#PNV+l!#AZ6LSzd>eq*}c&!~S4yemJP&|X}rCi@PD^7w-wee}cd{1+mLG6mRFG6eb90&+_B%`-{zqpDy<$@UcmDA2lxG5~S_&h~#gEtnIL)IOJno$EJllhv2S62OkPA6Pu$i;Z+K{aB~aPEcZPqFjxq6WH!=-C`>x<iE`b<;yn|M9wMn5v>Uq6<*bf9X^KJwiz<NofI>D?+Kvzv97FJ|F3wN@V(gy!f<?V$sDPQ=RKA^0SVl-;XKr$mo1-?rs2!qcF6YvJF4tA4RmKhu`8;A!4|~aB&-00@r|D<WJ2MBn4>sPtMnAkhcW|pfo!t%}OPk^C}aePNXi#gyB0u55Dru3G4DuEuL^Qg-@ZSYMXYm=K`tubE!71ULU)|Y)AUk9<&#S$rtxoIJbOayF&G>eP?_oXH1;t7F!X~g)ocYt1gfv(O0aiie-2zue0`+z2ww}&PensRgZD)e~h@>jbl<-EWX{X3es6QI!`TbWRrq9afCU<NXHn5Fk)wKx)s4wKD1Ph`>)CCMcFgNBdTfMUW9dqDZ2WCRY5s!V>3uE#4QIOdv@W96fed1nk_0jBG(lDKvaNkm#|}nx4;2e^s~-p0Vtd-^EP$S<6Rd0vCd((nC?T0<XA?K+=prSTYz3~X1$BxH4uynQ%eH#2&TOIS20y)j~EtvXXHJV)1jfpkTBF(ob4!KnV{&~u)2Y#(GQ-ZEbU>FR6DD&KprYsq-PBGjSO0QDN_T6jb|Dhf4N-4{2M(92ug2qAEd3kaTGf#gv^*(&=|)O&>hnEVKegdjX3->07V!YQj`JCdA+XXLvd~s7{qHUUd!_`ILgGymkA*4_L+pt%hb^F2Zr%hBQ}_4t`o1@Bc|lzf2;37q{XnW05?KJ7izp$cDM9QK@_cN-t^~=_@7Y{O8Xp&5D$JR&k2*E+*Iu?RQ_Np?6)-FH{M@`L^sK*l~5H$G#FWRrQ^Q~iPvEybw|?7L8b!?21zpwy0pfTK#&%qxvwb)SgP)*2ARH3gI!JMzT3b|a1$s;eUAXk0g+}x<0~m2u%?~w_xQi+y((8WE7@CDD22twduat7(#0Y`avCD*iY8|PYre8}*u8j;dM62by2eK@gy--o(q8g*Q|8|8$afGBV=1t-M6m+jd=r`i4+hYlzwFW^v?%E31w0;w82X!HM0i@`$pJ4<%`gai(i3uY@5V^)9|$m3Qri+Y_>jp4PN7H#2pk`zeW38u(6A~RMSiOkGb6Gds4f+>2?+%-_Ccs}q=Zcb!;}aI6#He#-B>mqnX28<OCp{Ummd_>S{a^nUCi=ezf}t6z;sD-tt>8!MU1tVRO{ATgDXT)<^hP_`9A$DS!8LM0m0`#?Y0LTr1%>v&Ep=-r7qaLx476}NrS!^Uo>}w*vAc4kD{ZZa&79h?9U^oYjB{|tt<U{su#@_lK3(F8B>9=EpQW{Hg=Q738w+xAZP4&FznCjU67ID#coX1sM7t0;d>Pl!PMKSsp$o;aPhNB#L#bG$-@y=Vun=EeOuVl-Dd+sFiHr<M=1NJ^H$Y<SY-`~5*s+IID>=}@uoNf0H0I6Le^LfKwwLt>`gNxMC}27AksZ!49+DwcR&f-cpM#hwpXN5LZ+}U*n=L!z6@&Yld7P()cr!biiMQGc!P@`3F+{u27K&{6-WF*GY1ju&is+T!SV(Orb8lN-z{MICx9~R3HTHHOWV86I9v0-xz$$_?6K-S)yh_Rpelt6{Sr7{W`J<2R^0zUb4EE1Vu$s=4gKVa<h~Pfv8h%ZyKDEHBVb0NSMA8Y51wPX4Xb9Q5)0^=M69=8^d927uJ=7YRfnV@o{u9NiP^7%kfz=-A_1)L@#3p`dY9IPm8CAIHm%tA-7VSRJJ(UfQXF*vRufZIrN<LJknIq*=D~i=-@}b218I<S4$@ek7R07B?pHW^YSzQyGt+T0ra^btprYZ$=yvmqodOkw6T<)*G*q#Sj}hTW2r8^>;dy8UG*fAa_)mhK4E#V+;!dH2d~~C|ldG#X1j`LO8gPuMLI_kjVb)?rCFbZ?K^;d!cMv#joYpQ0eg~5Z;WStum0LXHNQ|1)>w?Ih0bxV$^4AZ*>bI2`&Vs1g#l%}3GNf6Ud+6@Kg-p6pwtMM9Swan<L_&PmHUdQd#CbAXMU?2z+;0xX!?lnTek<*!DV&*f$|v5I%AvdJg*j<5VJWZ9#X*$colJ3!m^b{AjuNL`4mG{n=gs9-f@5)An1XAU+6d0$@<frDg_C&jbI-_NKlmR9R&S54Jmja_s<Oefyo<<~fal*#HliJf8QI_oSJ>?;35xQjzdusEE_ON~1|h~0V!%aDZ~*B5BU#wj1ppY<`Y(x-_6TZnVKtmE(6+PGV(1<?*#B~eOouGfGi7+rlqgYxItG$%abr*N$OPG^#%!PnFt{CXIU#BWq7>_ea}$o)Q<Ma{*ABFwt7fd8QzZuE-eSdC;XvE>L7O(UE{k2Q%i%LLY}gMJ4wwHT!%>aj<i3U<z`wpaqdCAwaCC?R!vu>DFO41?$-?xPlHRa`4%^|96tllV;Jhe@OUfmcJt{~eLZeSP5N)`qup=@dsxM&m<XZ4!ICiMBQRfU;0B^NDnhS^Wng}gwBvkG`mh^9VU49h)-U_f&oHrfTqI^i;H#)u}9d~JWV2z$YQPS&Rzn?0N+y@*y_AIcEJ(hJg&N&nJ9R0zdHd7yBOPa}o>ZdvJU8ll}&3bTn>FF>@N7YOP<DqXGc6px-*1?8_SG`+c;*0TYIuf@v?b5P${7b4M+t*|6>#9fsh$TnVfvOGnn5_Z2u;!MMArEIU14F<Qqe_DZV{+p8%Q+~ryvV{^4OSzuhCL=x=zQ@k*~JDnLc)EGm-U!b3<3yx@0o{rm+FkUJ9@83P;p3Yc_1e%-dX_q3I(!D_>YIfS1$5apXdw*ePG+q<FUF)J{toc_>(}mCF34~8AcIuZJg8u{b^D2FK2+*vYO>QL8B_G<VV`a6sr*^RR`)KCM!PWFQAQbAuWehGKDu35Wv_dXxR;p&5_=lQ;W~EJ71yk#JM>@J+IcZl1BD&k_da3h${)F-V_Jg4Bg?6^Zbx(=-@4{6>{)%0+5h=iD(*;%NqFr@m4sx7|YaIRqQmiAXykFUH<IU1hEv+%z+h}He}ATH<Iu{v11!o$0ufChQAyB1e?#0;4FqMEZ@jd7bqpwCn3zNZGb!zGF^pT6)V<S^V$b;DyBoe6j^x!sl3zy1iRewxkOcQxrhXfJAgrWsUoJ`1q_gb&3-o3XXy%xB&(E!m+#1<hveDxhsyMn9?kVSB~Y44=Pw?LZxVf<(m)+UKw43UWz3^5%1CXMF?ijYf}gnTviM{XS|$dT!@rwMV)6Upl&E0)`$)sf4>L~fWEqB=rL&5+JB+tjvX)_*oqEWBj+NJ76-Yd|IJY&S%4HhyQzddFJ$d41L3{Ys7%FjWz2e0?Eo-8>7RI_a^2KMmJXm}%7TMJ-DV+xs{uFA}Rs)=H7Vu`kcUaQ9a#BdSWkQ7&YL!V8*w2Q|H-!u)0OxQ9FTt>RNs)_lRaL-hmVN~^=^B6)GFEQ<==QOh3F}h!<%12{&@;5|8FGkz8Q&+oP$N$Yw)Y~kL<xC`;z!ZQEiF@eLDTRNbO*4A<InlyQKm%U>8+~nBBx|0d}|0HaJ}OP^|oz0&NUJCLNeY^(~pI*x_X+pd32p?jCSP~!_3K6P(^BhbDY>20SzyWJ3@Gjp3aY<Z&T1TqmmJ?%EA?39CUzCT|x62)WqX0ktQ>bv~ioR?XEd?54?uoRdf$p2JTn>E;rXX$+AYgcVV9?gUa;xf946r6%9mD4ow%%Lks}yQ*3vs%;7yInue^#);vHi9^XNaWCQdh6w5|KIS-^Pw)#Vdm0H`?TO`#K)HV0#mu%s@EgRe(TuA!U)lrZDWlxLe!~JE!1xM2)SU6NG(lf&QC@Vv1QORw_!a_Vv>goLv#54Jmj@tX9PQk8+aywcojWn~DheZxe#<QWt)qxKprYS;a@Ov&*>CHR|^oBU)7ZTaSqVM4ergM~(@Oqcm>W2h25K}^I9OK)wS>c8gCKxQBr;T`tfgf=MO5kcn=vCqZ5tJ6d(jZHlC5R(5i((6{t-<fXQAY6T`pb%og-XWMSEw-B2lY*L777&l@kh`N`v&2TRD2zEkXwZ{x9;)PWf;M$g>~t=;1HUcV7&Et6bO}-`wq}jsHK5o+86PQ5jwAT!D)7ZU*IfKUF&4&cYsz}&GrP*ocHWyd-J3?YuvCjv#Obt%h<WfpL1z%WrX-;DNbdExlYAP1@djmXgO`nglU2%d+U3S#>95V?Ol>+m-FTo*N-q~BTP}=uUu7WnE_%2bEJU=Lgr+1oTj)jgTKi|$l4n0q8oVb{o7(;E1Op_Vc46(W&))~9_Wso8necc1jRjuDq^J5+I6rU1B0X^)H`l)JHfx8aEizgaZnzLq0})-F8i%_32=>ImJ~v33D04Q#^#$Ldw5k#w~WMo1#d@E!mOu^`_{+}O{1fwwhIlCbG{~4<ap#T%c1i(WxxfTOth4OHnSv6wBOAd$C@gAeD9CJty%9?Rt2Q8?~ISzszxU~U`^F4A=H*$|53wNFO5=`KRwaNeP^>?*MuDGe-_aui=W1CeFr6&I~F>iBSGZ3cZ6}ZsCm8pR|v!3!ny{(m)$(`wDwWN=^3Uv@Q3%Hrxj?exPLD6)=q|LMb1k-yWd%12NeSPz&U{A^yZUxiX%pqtIo#7Rav+2s;)n-+`QF~y4H0zaw+hsq@%<6aUxrEO<oElQlXKl@W>qK9H__HPy_ajat$h}w#Hq2WL1eWrO;GY*HDrchn-p{fE@G{4d<vpHdGDrIp}2YP!#v>kwyrG@k3>A*ogox7SE0P1t}<$V7m0x*!3RFuhM4$nm}O3vN;)A!;WMv-hmPtC43|d9G97O)QhUTbe6n&V<_xql?^3dhN;+KGn6msTst8Iq7Qv#x+u}kC=od8sEwO+ix?LU6TCC83(!Pyd6Rvy<6E+=0ud=STnP%`c0RXm%a}7wLpTAa_qdiloyg~`z#atwY&i)pQ$YM2-1QWUAJPEV<h9U1;HFh#QV~_sLBQZ*Dc85XvMAuk4t9i=Ay<wFl3zgll4RLSXm(%^#kF_mi9IDLH2+Y?ru=KX+;P0r@R|O0=OnXCK)^6GQ0R^oLK&ZLYJEf)V5ma0k^N~lmQ$mvjX!lb2vmq+=kvnD7ud4hmx9GIYALj>Rwp8RqsVVjZxTCn7-0V5?6s>4(ASAUXBV9u_J`*n(g0#cCpnL5m3KI5SD^DLhmdkm#S4g+!p<t0a@5xW6k;If#Mmh;c<dS9jR@dBk-pih^CMO2UhM2XxDcRdn+H&f-Bw8W6}V$yYOH4#qXJIkjs2n6)qu?KfO=eJp3voRw0}}hg#5c3TQ9q8Vp1ZmrM(Adu7_%-kv%2n#koj)q7%BDl1oP)7=o~s^z{7~uav279p~*+RpQ0Up6kJ8${WIJ#*4UoqB3v+Y+Z^JCbrsgSy1WQWYlgQq$=7GZ$#WPW#AZMLy{KV;JJDru<&0g>u)^uwhm|ikyo{Dji-W`LA{xSWH<*-U9i~YW(?9IfgI-d7eldAtzre|X2Vd#g*%02;BP$m^aWdgO%-`I8ND09R8!vzEu5?-PDK$l50Ef(24eHV7~wBg{p^&vVaJctxKC^ay;d~F)yIw@D(J<*H1k6JWNMC9YS?`U2!KflLr6~JBQw;J$qv_}7Vw}|4cHDo=#E%Nx?%1<H%bA&mT=SUKWx7TUet630@|+3n+saXj1xmcE+B7xm|GGf)o!Q4@n^XZC3<7}R}&9Vx&Y190Vc+t3SE^`a&mdq@9X(TY9U{QmDfm|Lanv+F_g8EpDi0UOro6NaW>+yf|JuybLVHs5cI%D-EL_)f>r~apg2*bu*XZ3cSPD_=jog#uW}B8n5veyXSjyGgL6Ij@Lmm<Z~1TF-Fs+aX@x)8Ev^c>h|iK|p3?@-Y*VD)cGpd{H}3#oV5%9AK(Yk5ICL+bb?ZSeWS$h+RoD~5ot0X{Wk@sJ=yu+;qs2YWcXT7%6mcJ~j_>%NWuZj%Zf;^aLKpKqnWA#vKmh9zm=1*H@m*pqDfhr2fWc^s-pb97e<R05e2_8nVTFJoD$9+8Ba3^Qfq4IT&n>@nRB)G@c^h8q=QvWFz*Z!WT3w3|moy%KX%t*jE#QX>*iX$2OU%df1-{A*Y0_(8UHlHM?)%zPXkLGMw>1F`j~*Unry8;a_)(HY+^)#MOO}-WZw{o9J#|eSNZjC+5rlNPZCUwRe`QXd9D|-f#Ky|j@9uO?<e>!Y5Sy#?8>-92=a4cAKbebW{Te0#^s2Qr|AwWm6zyN!ihgl2pyVcn>)4yoTHzg?CYM=)bcw|BDK$$w8YEL89hgJ~BN6E~YX;sd!M%F_=b7R<hTzQr77cYKm!5;Xh1r&u;K%~Dz^FQ_%-+=@c(FsZUgIlw^R0RsN3s}O6nCP1i?t_AU5_<X<G(AFfJe)&A^JcM?;86qwxB_s+*-A1UeKG+nq4>dwFVCrM-fyg&iA~y!yIo%0ZF=N6gG54)Jao}sNU@E#~4Sysuuj&pq-(_llBQHGB^4c%bXRyVr(Cg9qrQ(0}QL<&}-C4%N^dl4ih#M`sQFA|FgsgtxcN?zo27`ur5=iO05Xhv|orQY^p$fwun^1?ItmIri*d_GlgDq(N8upxw{1I_8b4ICro7Jz(<1SgT}a=mPJwwA+Q6)w@DLDrKc=%51uJXVo8?J<9*dND$P&|y0}C{m~5imX(5<htmtV`EOU1I^X>u>UP!ceGvWtVK1q7r(Z=BfDxjSj0HEAbqQ>)NGN0HA*B)@#rTC5rICx`-N88rv#o2Oy8!uyBd*Qq=-1aQC6j3w)QkAuJe+EN?E}`1l*SprxLk8tNEmesf8Igk=#ZVDvQp($lD1);sJ;>awU}gR^zst+}7^vL1V8Eq+`mOZp5^=)Ln2@(!2Pn5hZjU%n6AYH{090p1l7E<#CaVdc6XMP?-Pka_4P$;kLLi;VeC~8J^=rkgYAuUw63YjV4z`!R2>nJW{5sylhigD}xCXtpk%1qBDKTkK<J`i$53qw!+GAu$lfin;u<>dr=r{|5Q;h+f5FMwHkL*xlBOh(#y6-%cs!AeQcT|Su8@1Sx#qdDWW0^9nKTf&s2bn5hnS(?2EXbM;Hk6=aeU$4yu0!eEMT@Y;_WL2_cJ@{@lVqUz0Nkl{p=$mUUtj=c<k<o)5hK{|=Ya#dH^?3Z>6La3oW;>q)P3=fo7@T6pAr4=sbORJuC3%kSYE|u<ociP=C<L>(I5e98S4f>Gq_WxrXiTIK*`^2j~*U51&xA6d->Y$Zp_Hp^JXX~jlP2gg%n+FWYo32Uj@t%L<)iZD&r}C;hMPCKg;JK3UJY_92C8R*usvW!^b+DQ^=(tHw6zE;_RS9bkgDB$}XY`vEz^geth*Lbf%QIw=gCgVUL#VOc*Fut{V(j8jfIr_Y3G{R2&HsEsGet6F`Qe3#a`Kg&sPV@OVb(s-ky0?AjpPt1G6>Tu!R1Ew&14$Kcb)Ofq4G>pVy~NAWwe+90D49=&#Yy&3c}-zXO+Bd6|WodBmvXWTh0UTA#(v2MHp(oY?oUYx4WDL?iC7vf<cCTmodNI50(?xh-WGKXV&z!Dq5F(PsWNf>4n;h<Dh79fPl&U{PSq&qiSg#FXL@k-;lA{j5<9|WwC6Ak%=B&2H=cK0O^&;JT0T#(_v#6Zxjur+#HCnJVy^<Pc<P?Vmb1}?@h24tVi8aO5y`M>f12=9QJI&VJ&|3LNk^9KG8oMJb*k0I_#-#T?iOTMfP@zEH>7-clP%?3DAhh=UFm%q#4!;TM0SKs(_eTpU)cQ9dnIfRbl{)2E3ZYKcNLq3RydKI>s6jiXIaT+fx7t5PNoFYXtN}`OQ<9sOrbt3n5J+TN%Bty#NOv7(=(GWrLx<z>|A~*#rR%TZ?ft9!S^070}*Pe*4R`DqeQd38euK(Tw7}LO}^!*YErM(n(=G{8_Eo~=r{v8a%i_=Tyt-YsGB&jb@c39xInDp=E(GpqD$xQY0v}UP{kxSPNdS_G4E0%RvA@J+Cz(SBEU!TIGsz$FKh}XH9;5EYr*{tI3Cej64ZkelZZKZ>oDc{w;&SI?EElu!HOI!@%*BOG`U_zqQ)P`vXy-NxusmJ<LvyGIGv@TZ<q`fXArP>BTnw?4}iI`5wA^J_xiZ&h8VzK$Jz+yglNXCglMtQlA3}l2@1wk^It9LS)@q&~uVGE!I`7l<BD8xAuF?U9r<x;38*t!a}TDtnb<|l=UI^=oM9zn721b|iFH@9!;jGK;^i#JX)<KX^4FYGrw7I_TkZyEb41G~I@&kuUFY#DBTF@#T>*3gbdCH?jFh7PetxbE<bUH5xiY?XS?kmt0M<C6A$$7G8xjC#9_HlQ~5qJ3Qf@2`it5^wn=VO$%+_LfSsjuYIxNL2)@{8`rlvGZ3HG=1wl9zbT~;C>w9YEo;(hB=w=HT_hPn?@mu7)P9p)*ehMdJrG4o!4^wdnstUMo-byN#@lp-q9jXf-$Wac-b^%%4EdI5hbH{Q|BpQi5nA?_vPYz$f!z9Fz|;6Qg#>x3WL$fa@@zMPME}n%XrE+7r51e#jB97UyUvC-})~~xjhmDEPGfghYj<$+WgB5)iXvlGtejIv9u_%8D^5n`GfY_Ys{}sD6m}*@sc`+-0A_6hjJAth{W(0%DF1Si5_}$61Z3)>qD?}tP8{FqgtR_PCu3lMypqSw3YvlS3x3fA*u+WVr=F1y>_)iSW<S;;S9o`4#}IU#^h_}RE7#N0$_u6RiqJ!d*BGF2lHB4?7wJB<pwZ_8f=>!D|2nj<0?LdCs#JnVFqU#I|UK_w5@9at2IzJuLzP{H%tw*wY?!uW%Za_=rC0#e_MV%0>4}>$zdzQgYkH@1!Y;9n$-6n65Tn;CxkeN(VO4)LWa_>^TQf}73LdlAep2;<n90T{+mj_WKbk7o{V3^XVuA*8)f&G&Z8MeyT>;5o;NFCHL|KVM#r~~0BaJqC|hv%`N+>3jCsUx0a#h!h@j8&EMeoT#}Eg09f(h|KO8=MfytLX^B*?eZzi5%7I!%?S%<3#xZmtIaeGy*RfyV;{+9`HAKaT$_$H<@7vRcxdGsT_mhWJ_Q`|Zz6S%&sxm?{f8jMwkTVpO|{Fnl*xj6+E->-Q;$<dwn735-A?wZXZ=cb4wOK1EqaLZ^Q^CD}qTBZRaM|yZL8Ns?mSv8>tYKr8*iu1z=-rY7b^oW>^Vi`!_72j#8CxaMGx)lC<O#Vl6S*ZKn_>tvq823`y*zG8qm=k*`cpG)FW)v*f!8&JBWDP!%G7&Zk`HdtO=%SVbHY11OEer7D7g|vXkXbqaPJ}@%@%-n$9s8{*o`BR09U{GvLFyP=0|S}I6W{F49PKu&b03)^QjFPjXym#Af06SMu{?l0<))CriG!sUc+=c(fo!3?r7hyk)nJiwN9%Ose-GJ02LrClxoRqci7AZ{K+|A&M2#b7#q%yeCi>x<yTHTojfEf>J3@o+2`YXW4Tlg?J=Ff<%c3Mnm29(AvI;iC6Q?Qiu$J?E404Poqx~Ysv}GuHD~20^oqFJG$^)I7Q)R1qb_0~TqW-&Hfef*~Rt?dg0Clu#+9ppJ5Xo40VpLz42l9VVu3<xr`Xepfr(HSDgm{&b^V%Iedtq)rVBh^ZRhSUm!Fh*;sTXdlqKiR?7DV@?a^_lXXM{yZrd#8YY=BHgG)?xxvCKc8>!3G;)Lb^3p{r?x*{W6YZd3>}xf8rR$rK63e?krK_1?D>Jfh%$0yF|I<wL9vEpAmmc&*&5ypqkf;V*GMG$MS2^UL5e^iit!5TwG(Y>p-Tf6>NaxHc$-R{5&Zhr{6m6aN##veR0Bh~wUTmg!I{ZAJ?9U(1xTlOp*)l63|IIz$632-hTaZI|HXlJuE+=_}sGttgZ8kLSxDF>zIanq41)8)}`&^AP?n^QU^{j*6wr@x{>TP<n#qGDahY9{4;INKZ{a3`UgH(&cEWH?EwPXwNkuNt{3d3cC**;dsHUK81Vu6OxT!_nI(E1=Hpdmm$^0ylRVM30r6(&xQOw3@PkX@lBv^uw}=M?EmpoL*PrQ=L{OJj=^W?T%qP+gAKO#Y5_1@^3CEF<=_Nx;am^$yIE9Wc-f(J4e?N+C0{=LEk1);%#C+H7&wBGn__YE&?<nwutSIbN?n~NU4|lvRO3hC>6ne#W)j>ahh3cABJ@NjI!$~uQhy4`cS`H!T0o35omDv)AYe~|pVWgnewM33wp&k@=3x0Fj7KC+i%KkjWHe~#erDjI$k$zbdjIIfZ@Zl>`+rYV<7WUjL5Fg*xH3?FjvR4l%QmI@Lu8^A9#W0SLeElgfEh_^0<bp$IHBRcN=n*2H&W$O;5mXeO1T$8oDTgkw=VK{gUunC@vqSf+{T0>$#S(V6%e_JX5Gcap<9P9gC+QQ-uBl#A1QCzp+dGf{<|8ZRaSgvT%8;JPI3Hk455&sVdlh?PQo!UQv<kaad#Kds+{eI&o`7UzWRr5K)(3nF@%K=PPK0T9NGsmZ%%(~5c3LD0F%lc_-qQ4HxjXee5}<OYc2ndnJ2U_Y+ipf0o)0T@g0m9kZpo=7QCFn`F`Ky{h;|}1=sIkJUCaTLXLiVs#R0rcMCTd!AK1z!8vfxB{}V1_BN-xWrJc<%#lcG)uDe-ag~SI3LXd(&2@8zX+^+=fW+`vgL3Te-6mP!HaWTTd%N4!z9LXym_wB<OpP>LOd_<RD(IQmF@J!7Z;37wZR{OO#kYDBEGL<j>)`4Iw$mG47iL^Ln(ERUICW7o>I0HlBmZ{Xvi!by!DSB|AoNY2al9j(*up2#h>?Q*m1tH7W2)dTZ$`^>dht-U63W#hcb^z`(EhyG0M<0{NFO`K=d#Z5rv?*$jo>rSFjE1m#f)wb-;8ex3|h4Gi2A<`CT0r`PO#UlxO)<v1>3*6`KSWsH+e&6b4yeS<{ZHlnbsO^nnid&9L^7>1M$xHe^3WxNS5`Yk3{I)LS+F)3qfcHNr#(cdkBn=^o$#4w30|=CLa_Qw)txiP<}FDdfQ9``IW=?W%{&rQA?COKSYlTkiRFRh7b9$4;QL{aaJf)NPEm3{~p}T27r<vAkeD>hlKUfFoNvp&c@%_b%OX))gl_yGBL|FRrSFu{~3NFw+z$#{T^TZ?^b|~#&s9PyeV3QRZ@*%@mE-WGTs{^dO2l=kd^ssN&a0-dwF>=dc7NwHa`pqzAx58jP&;L1xwh1cn1A2W)sHB5cqq*k9>MOGhFE*+Zm+32xm)7@=EG+*W-*AM2x+_-DeC$e-C%y(3^x&?r#$hHpamDrqY^Cd^j{0NV){qG?$mRVXG#Ns&4`0qX0G;R4*`fI;g?T-F!5=so{ViPqnJ58A38!BZ@|ItS=nx$Y4t;WlAzlVqe=!tfZh|6;1#}07n4Qb-v8`PS&5=76Swc9*KZUpu%09fL)macD2IQu{b(faRnt&B~x8km8tTJ*X+?b8POA%)8;rj!%Cxlm2c2;rJWvNRLa<5Dyv360-%uTL0DsX3<82kKbVNRj;>i4n|WKhQr}%9;c(M&0lvu`;xy36*t0Q|Lzw<Ev*hX8Qf_cG{pgUQ-d`s^PTfX0X95o{^V2qky-!6emA=o!<nlftA~qWs<MMleu$hzLvt+}N&21hb)$rgzvECggl#L*i7VF`QT|&9Yvd{mO&L0LA`9f;h0dC#?^BfqweVJ)DLJ9KPTdL;flqmPNziQZ-P!EifRmP1_S|6X2_N9=VMa|9eA*JEn&P|d0%joEB_uAgB1&7wC173|YtN~*n2rw`(94;uBONMiTgcz+oV?ff<Q6XEgiB-l#Mn(#fq(-F!LlhB<5KdOp1b7G2x{55<SmYNFef_(ewH9UJZwGJ74W42`{tyTimT}Mr5>FF9i!%se-C;dEbksYEp$M;l1%OK}b^1!%W=MRablmqFhN}rW7>Xu&St33j2acQ=52jtK33nr6>R(0DIC+HV>0n)7PZJ^fKS<^U&>nh&x7W$ptQ9o(nZ3QF5D<o##=P5@qD$~W0P!C%v73OPqjEJ_ZCm&Hy1%LOk=Gbk>XuzB@C<ca=g(a0R0*+p76XW3qfC}PICEjL(6)t`AorYVQIf;)0VA4X8NDg2qwM`_5{b+p=(E!hG|U>^5c4{aj}WU&7UX9$^!6{DT`W*p=YxTslBwYs*GJC$Ecj2rg^*r{3Ebo9fXE1-C|YIJ9=Au9*8Uik7c5(6jiRX;?$?%9&P6XovKXXU|0vZ9sw8(W7NdN@zVUC%;by3<ezQJe{9Yw7AkR~C00m1?Lfw8RmUmuU&g^cW=wTro40{tuS8J$9PxPT_?Ykd`LcRDtPT_1~XEW3($EviHkn%+je1?TEq;{Stt}_<mv+M0y=pj4m1u-Vyq0sBOofy^vwzK%Hf*Pl}K(6iBwVN{5K8jnaN0KN;8A?@5128oRZHUhlU52@4tb_E?U_kT$YzjNym*SWx|Ek}eKEM%`8-3G0MhS6>0fptrLW<0?=9Hl2$1BO#yC?X7JBzBokZZucV`E~7#Znqq^r?CV!EMEv$}k`kmR<MT%}=>KI)(vFyRa+4p1fPrWamnC<ah)n44rw43NLU7g?0<<OA8P?+h4r3bp~YW-R2Ku4yb%a;z(q;o}OlPqRK7CX#v?LjA2OnR81q3@twQX`ai5CV<>B2bVpPz=<V73Y9WMSKWc&f!d@4m_GGR0$Ta}%l}#YJgxL)&{^QEBK?Fm+t<8HS2G)=a6duCCcWJ=W2V~Z}01j&hDrjpf7*Xn3_VDe3Hx3-HFQ%>&iFo`5VjPd`AX0A~6_N{T4)LaD4ON_0Hk-|3$CXJWYR7m*l9gXfJ?IB*qFUav`2Q#n-o=p){m~M34^YT|FtsSEI`5LpBuS(@*^){PzF1sD*~8||Iu+~2t}NS+ppEW_z#w4zKr9%b@d;>Wj&lnZr!X^S44htmPS*qBT6;ynT;YZA1zsup9aPjLgZ|a<q@aGQfW=pM0)7$i@<i{bgmf6)w0^~ljE5<>ut>9or=$zmAF4O$7AH(S>O@A1V*QAJAvHnu-Sla)A&(oy2Mw8^>){BkXqZDYi5oLj5g$tBC9UiP@TjD@7l(-AWc?$PasSd0a#=}&IH&WluBoe4Am~7;qZ>eGq!j#B-3DSau-A$S%_sz6T{wP>xF(QMJ_)E{!^+{50=0JmUDBDR8bg;vID3#)&NxL~-rQ{k+2*7FC4y__de@-tnW&PJ-(8Z@h3eT2tZ0-~qZ<W3+Ca?EU6!Uu+nz36u8zS~306v2w-T8RdXa=V`DyKcDKrYH$T59m%vjt3OqyUY<{B1N2c`Ccq3Pj5bcwz?GJqY-ljZr#b1+H!fBTH4=qF-@*}}*1&5n>Tcge{5)8kHpZm;n(sq&P92mmtMfJnqOv4mUaH-g=09x`ZWa^S>OVvP>dy~!|U7U0Ubb`t1F^i_a;v9;k`HjliR5b;9C5$O7O45KbMEBtyZ2Nuii9_#mI?+BrdmhP2_7X+US5LkXVQ_2Cu$ZHXVX<erTVG;#iB}bn8n~y(aql%qZIiQYzWoqJ0N+Ce8#PseglA9fjPIAQ?5MT+ahPDWp=4hk`a)7K3)0p6_N0Szi=(eb@W-0>*7z7BPkx4UDIs~OpfcTCmo{wSW4f#TCnSm^@K9?hnpyPr>=&&RsY#&fM#4glJF~t+C0{$JAZ_$Hsk`3Ngg}HF~H)7uTb2!$H+IET~g22Chws<g)>zwoZmv@cY`*MFMH`+0O8TUh@B(ch%U+_99H|Oi50-w4eZD>M`K)_4M%#@~Jx)A-t&S7p8)38+E|7)S_o|mq&-?1by<MQ}Oss2ma`U<m{Ur;MM?;e4`5KOw^jhr}Ka@E&Nu>c`J{%39vxA-`(8C>FjKLnt(R>XV31@>2#rQ`^lXDOV#`J|m!ywa_|lmw0>Wd0)*a9v>cXOPU=L*N-x4HNG%Lc&<by<oj@4>Ya4u@nKc27WUP@@=n+lx$>stC9QOMX~4I>7o^!x=;N^8xCO++k{v7(S|Y*ly>sZ#LAf-N=$3nyRtMu^vf<|EM#|D|BhN4l1ndvnq#(3lR)neLV3@F8-ii*#Mwin8j07ONbaY8kJ7H=uHVQMejoGv&wFaLY>68q--=Hmjqmxz5k`WRS+odbHk;mxp~39l6G=juF!l;YE?>i}U4<`17?B!Rfib9&Na|*p+{8kwO@Ykkix8#fpACTs(=2$f;?+f9uXC`!AN^Q?B?c3CK9Wl&u6=hUq%9e4_AudUG>w>$65Un&_KG<zMw8NX`V-X^A%8>#7h$fRFCTWS*SA%WCg~5cMCe+$tCCfPR$xUI;0EdCjho_a&Jp4R-fz+H|080&E@`l&Fb#GA7jTm%MPp{M0ymNh$o*PYNupYj=a43{J?q|u<D&rWFC&a>|GU%JLWn)nfznmC+$5a*ylqLW)efaOmf)LwU{k>fy6pn5^Giy@x3F*cmnLN!LU`TW(lX<}QB!aR^fIfazcfJ;2<b)AUsO9YBd7^DxQrL)2IRq-s!LudWn)#i--29l@0L?nspT(rbQLxV7eKC;#0Za2Hl376zE4bH#Zc<{F=Gr?Tv2ZTnAGs=L#xED*z@xr5)lC?*vLuLpTD};8h=VQ!!HE@_KC<oz~}SMu4C&wch$;QSI{I!^%v@}9U;_fJk)IKVxezPWF*~FYOjF#t?^#YvEOP24-!k{Z{)G-I;m2(_1DlLR75V2MXOsb7!^Fp^-WB7`QYLSB!XYGYVfcx?#|iSEu{7rHYxev$BRvH49{QoJJL<?{)WCe9C{h=n?Ye%J~|7^xX$3HgY>L#jBUU&vp`arHA`imoHE#Aj9Et|uIwmCV}Q~buBAXHlI+WSv`=XtQ3i1!H=Q5HIxA0JL(c~6wjVIy!JdH@`9r~!E9hAYUE>xpfKZ|`vCnM5zFx<jUOP}RU<6aZUuZ~do*q)X_lM0|2Sn#a@xolj)^>NjykA5M?Czmgu_!hHCD1=i$Q<s~VNkT-lqiAmFN~w2WWS{24VLdMU<I+R6xPtJI-lIYSf?nk?&dGU$m*tDXB|i-)J4ZnHYcu?f*?7cm@5+45%Uyj(NC1JLrPVtN;jPB3?n3Sw>|fB{7UJX__D*`MWNlnLVy+KFBkXeiW4=*W=45z<+H!oJvWp21B0@H9xvcFBE?*q2B<0l2CHpD@h`s#_x%G7W;4zHXCJ`NbSS_k9yQG~$vbih%D}jYvhwX{+1f?WCN9~qe59iu{Euz*2EZ@7^oi-Y-E^qgHA}0OarpNei<}>L_y+Fuq;@)vo`ebOf-J69LiI=IE=06~f9gbEh726!!k9rj2(I;JrgFiq0XJVDtV^hG8R+t8c9r|vS>0NbQ(cM_x8=hci|sQqDfO(tsH?JP6s4v(3y+XbaDfeLZ>|58(xhfES84LwfT+o-?sBEQ(*G+W*#)6Z^Q@f_#KMVwpW4GgzVX)e$S_5Z4^l>IIu?7m7xC5<41s)~Qs_cYgo&&X|1w>M7AgJtQC~i-{&3pvQBw0p4*>s(1dVJnw5;<Onh#;a>_-10&$LWNcQA-@IxufD7wV8&6G&A`n*}Xt7>P;fql<$@&YFqc4x`(Q>~pDxEVEWp4BDXrgOAWn$E*nRhOfCm>rMM<V&w^?9tUG5k9<_j2ZSP~qkBT+KI-Ny*dkq5dY~*Ag*D1SWS^$TGl!9=5X+ik|6iJ<KG=NM(vy@4GG$D%gNYBMfT)xkht&zmm}kv(XR~QCbuT`X=ZpaW7k?_xj_jrF%0vGb24*W&Sgr(Wl?ccwV!K=;1wz@@Dp7(*@i)n=B?Vz7{%@_Yn>k3EoYrb^30-#T%<ibFzS0HA&D=K|H(iXln%v~Ef_^A+T>^|Xk7kX587=v0mM&D+Uef$BHnnmKBaw3Jay2YLx0PCWZZ71?ssPr^{1In#RbsgKirq8>Gg8+}q3Y-d0csKXg?mH1x|@2Kgv~s)WY{OJ#)|rg+hm{_EJLQmUgzg=;vu)OZfKCA8Edu=xTzHQF*kko7xHGWZO?z!UAuFE3!3-x->)C>$l_@mweWw@%YoL}Dc2e{c2mihRnZNmG<ABV{2Nzkl<Xf9dqXkf#;UHb8Nnk$SAg08-#<*+nS11n$Ye61`f9?CG*baW-QknX*kk-H3#K=DITb;Fde0(ok2|EIA4OH33~JjNpu4KVDpmc`J&n07m(W<@ttoDXRT9+leI^VX(o1S{$BgiI=JQ78DPUdli%lxTL^eK=Q43a^koPm440OnSg!j5mDe3O#O&DDQYQvYlnGDje&wZgO@QBGhZ>$6Q#9l)!MjBC0pEc(}X?kDEQfZj1Rjw+lf*(eQ4F{CQ!>=1}8-TT81H@1z@EMad2;nLz#p77rY+hS3u7od5J|Uom`46NthZk|9Vy)=ZiQLNPf67%kmHsjoNEFA67pT)kHc?-)FJP5L8%-B8&wLKN&nCikoM@D`F;}H<xm`5UH=KT1)>w6qrWf2?@TX5$6akDR6d&RnJjk3J3Z-UQRt)Kw8kA=Jq3ie}ru=taTROvS|4_?TLc5D>7hqHs+#x=!JIc#y<A&F{*kiSL+F-J~rf24D#&v}@9lN-`Z+@Qa!rDML10g3Fy9QFp=$r76B<g5Xa?e<1_Wpr-OYAxP!yHaw@&&Bt@qb#rW6Tlsq0(Ny^cW4eSt}8Ph029@yBQ605<247+|GRr|G`!!Xt~$A#LD_QwNXA8#0>w2M!zVzRa`{(wY<*yPo$)xczWib<x`CIsZTh7@9_lX8jnD`*C3Dsk!4`W6Pt@zg0Z>e5)7bT@!j0`83jmO`7=E-N`@cgEj<w_HU5iNF?qklD^Q&hT!I39lo!QYP@4&V5Zv~wOE|z1U>9f{?VeEzO@B6pGdu!H1$w!`Q87&Kg63^2Ql@q4t&>%Ip{-((XD9)6nWOf^1g!+Q6MTc2Z#GkIx&$xaw=t(YtE8`38ge@KuC*FiRUh9Ck!fN>6WKS(q+Pnu=I5bjIBDlnONB+{SppOk$r)^uFM=w$`t6z}@J-CMC*&wZ>>}7E6wzkRx*6<AZ@w-g8|ixecy~}J=9wq(EBjL-X@X@pN#pxit<$rJlouMb>4uz}@6=d*|26??E-n>;I=O{x_Yu&9_?asy>TvV`fqI3%?+4uF*fhi~@SP$){DZ_Bd&$=R(C|<K&G(rLQ<Om)uJ*4s4XZ<Edjn*4op%?W7JO3)nzZ>0Du48dzzeeQ>qR~#=9+AKzc9`JJMsuW@)z^k??B5bQl4nufWlK*!)7clMiyo<L)}@Xjh5?dE%+$X#ZorA^UZkDC>U-YDYOUrS5t^#n_i?3s|l6Xv&gj<0JT6OAvwh|$$&Pk?N_#aIDR7JT)GN-hG0zDqGTx83s4i1b!_T15vb<;B;K^-b5ayTpi2&uh`zHXH<FYr)?Jv1X7mC}0yD;j&qxLWI2Uof7)0Mm=c40u7`K1->^g6%e)a|HOXqYVqydHRxep6#`8Xo&9Z;;#uS%Hha8mCdN8{*-39j4p-n2%|>Yt&)&WO{=$GQk>t@avzB<|NU;k?cB>FC1ekZPXKc7>40=EP6%Ma4XNT5{(K4swP#H4vz(xXs+@ou${~y=lWLuf_2BB9g_%lm&K7zz8I4VOU@hX~^xO{lkF{-_Z+LSol;?9QW7HY($?IPzb6fa!vjHeklYg{8#PpH$8t~Z4zP$dtXc*EaEenOZ^6RVe!JRZ;hc3vJaPNLFGm_mBn#a*7TK-mHK9aAcxE~U;Pb85Z}!te4T698e9>^0IgYVOLE|+%VZcp9S^L+$gfIBb6J>tJ>y}!pLLe917pykOHWk2+5E&c2HL-;Oa9v8+T*$JJdDupf;%-ltS;lz5mzEk@1O@CnTshaNH0zWuodQb%KkAbfVx==rGf_w>3sKz%KJ|Q_}(z1H@@)Da$MiSoUD|#3DUTN0ObY8Z163ZA+I^>my!^2NJ6sdQRK0j$lTM!D^)>&va$>Cj!(2dL5q>CUraK*dK^aE=FA!_wz_{|l)$OtJ!N@GWPRb3XO`1g%V4kLYEO0Dd%zxn6}Ye>k5Oy#D6pZm1oU}};H?w=1Rax@mSVraDgiu#11h+PAw}?V+Z@cmGw|Hp)P>*U7ZDuYjp(|rSuJw!iQQi_do4}%)qdkWuewHx(k=)<RTXjzoRwS3BvWP+O42bKq$CcDmVt*F0{a2&0o)VPjm;jm_*KY>Hb+fc4~6EGF4J<saKGtHsO83hZ&6@czVaEe@qoqy9WJEW34);-wT#ug%*%AK>Y!yXGMWUGxgpCXV=-(>b3(hoHai{7cEoBF#4&fbMCHSk4$H0@L72f{dS26;SP{#6>TZ||jV4+SWp{PCDQ1?Y2WCzhi{|~LwC6<1I6@N3tTN78l93|s6S}N4Gu>O6b1M8@ETUMnX@{Mdw5o4mMS=lqPS#Bt&nJ!E^s-U3Jts3{f;P7S>4Ya(rF|v{#jv!S7?Twned-LUI4qJz6>&tAby?O??SyDgn7JLyMsw1%sxFvpVpel*?!?g06vHYLg%ZqMSiu(C-gL03vgvF(1AIh1w@8KNp=}hcMx*JdvaK4S+GM7~Tw2V_RF$O6?wl<?p!Rv5qCvKg4gc~w?P?XPaA<95Q#DPaXzrugv<?v5nX}WebT-f2J{LL(2AE$$>COz7zd1r@peN-dj>@itxPi(+m$vCHj;Wb*cQYBo%@B<;uw16o5F83Ebl^&eAnhzjwXuQi#wvutkz$&Z77w4aq)E>Z=h<4gj~Q~&Fa=UrHX%SD;PIesc1t{Ol=)tq9M2(%Q07Gd6pN&RP&^*E;XiFZ&YJ`%Wd$6-cHvo;i@YNk!P^5P0)+?W`lh10f93MiE1!Qx(X`zv&|~$*QBvlQQX(->K^NG8w^Jf6qXxef|Kfw_y%)aK?+#UV{9WG+uCL}W!mq8zXIrDGDpA!4{i&lQfcPXTw<qT+X`SL1p9etA$t4SAZ>+CZvU4V1SzGm?@A8e5$J6=_>9Q}!ql-*{P!Gk^dQ`vl|A0IkpBXk1Lkdw9fx%I*o+v*uLQMQ`Eo{=QD0aVy`z>9*;_J%iAz)U;vLxEHC^0>%kgm;8A~(wS&alF%Y#^wIlgEOs0S6o^8>ZG%B;mME9+^D5-jha^wATB2@I~p=wg2Hmer#M`MxWvTU%Lm6pQalJn>biTqLOkO+IxK8;7FGdQ3w{7ie+LI6DTwfr_x888$~mkAd9uw4Y2@>+E&qxI4IUtoHSK2EA4hRw{6?DZO~^wZ(HBCx7m>$-+SLCMrHy%!|&rNw_7YF1o2vZPtqc6J%5R=N5zPyOg_KY6!#~OtC74Y&WT90qHmqexq8bEN>09F+StnR4Oez)nw?EPSWPE1^ZnZ4octw~Jh59wNkpT(;Pjk`Fw`XQBJTqG-fqDtw>K#ur25zOrT4<^6A}LJQ{E4*Z!UVYz*tn)+TJB!o;|vh>W$eCOTI&ml);7|{T@`vuQ{*n6~~fRa5^f>xh}1uC};IUYmP+O9S3?{Ve!}mgFWGuBoB|ZmNOZRs%|<O1reb!p&uKco(|H_2bQWFb(ID*C=6rEYxO$u{b2SVA$R7P!Wh4b7Wd3Db?Ev}I=_6)Zyow_t4oRU#Zowr*z`#R2^1v!T_PlYeiDm<L<GVwcDu&o7$x@lYK!A*eD{Z8eCEVbx!#{k`92$MXdoMzDE`m+`KVJLELY!~iX?uJ9rC3Y=aBEi+^82S<6>rbjAUGNtE<>0F}^A_C+`^-aH3?WC{bC~@@Ox)npv(_FGnh)yp`EL<OmWY|1^p=!lX$envPv%OZWe%+=42&;06EqoK;vFBHXwdMDFV?DF)of_nd5w?q4R|*P(=uql6LZ@14XjT$W|~q6JlOK#W{cEjx#Wlm6I$L*Rb?4LQdcqjeZ#jI_IdDF5_dgRfi-gsT7aFcSGAl>B^Rzu>wJ63Dl<JB9bWgJJHyy*osNlUf1e=fgpKhW+yWUpoKsqem45E&rSc6Xf7e-#g!6fkuRoT^&S>|12Gv+FA|W`K>?f2)lS_IW3y{3d_VA6&g3bwp0=lTm>a1E$I(u6h*Y(x<3Of8h3>S!tdYDCyTa{d34V*nd$FF>r7DimjyMv<=-K$n532e@9=fR{=HAqCyg_sML~1(_<^+;M9dH6rXd9|OMWRK6Z~3@GDJnBk)$5I(k%rX4GIr#&@w=`Anys<RRWAqS{yG3w}KH$=ol++3EXB7S%`AqgCHpgVXLqki12Pzoq`7bEMIhImhHZxR){`cGRoMOB`?e4doST*$x)&(5%KE_a%4+N3q*(mN+@8!XD867j!Cpa0QR380WtwLt%Zk8BLkvHsA#qoN4JY<=LcF3#@E}dI9Hx!nSYjL*@u_19Xj_$g<)henF*HJd6^%c5pi-d94h?p`1<izuO;WoK6#`M5epBIk2f}9HBm8EO-T~Xx4CJNamjFw16G_-+2Fq?VO+MVxv>+9R`*8jQCh^EjQW#jUlvhova&3a%}j!cms`q1v+?tu;<Bn1`8WAfak?}OvmNg9nIM$5bZi|dv=LL=-F4a=F*kI?gc2!=95f;5m&laO-ky_5Hn;mKR-q&aV_MAAnVtiRp`^*gKpZbfr3;3LN`;+Lsc(`{T1{<K-4iFyCpzr;62%E<L*{G|xloZRu7e6vpo&K2W5Fu(f}*_pAjPohq)jJtLCLs~iU7wU8W@IsCgdQ8xoWo&8@=8rf?PD&>PW(Us&?yXoa%j!23Q^B%Ma}!JgAFUT--G%`j(~j2}UxjlP#ApED&4%ImXI*4tW3&O%D$ivf*<!Zs1it2{)Tc<L!R7N+qE>&Ity;1Y<LQWFrZ}6e4Ik5~ioyl8Dm}CLNcHY2n6C69@#Sc&Nm=r{Mqy3WG2J6c{29h~v?CG#(GbAkzF4Ax9935kw1PX5cIeOmQefGYU{(KmiyS7z{KJ4c3r!^G02Y#gbkPK@b|lfQeqe3Nd8_BviAQ4It*(g?-$ye^xigJ>9>#4a_E=*0Bz6RRP6kg&;AuJZBOM7Pb8ID${FnYlbVMlge4~Dt$6GF~7rZ@{UBr5_rwlL&4ZXar*C7@P=;OrSf@L<g!Erq!CN3nZ%qY4hJ7ZhT4I1r6G+95p13v!R*L_aaW|&%_-rdY8ZsJ)<tYK5Ut36ZFRaIjX#q=!nYyK`+Q`-)q`ddkcG?=4YaaSg>XexP#8=?PO+{X>M*CW_T*PS-6MS!e2U^P%7N8%%AyHZN|zrZM+=N(?h_WgslmGVT*ptC89_~4TGolazBc*l3`P8jcm@%qGKHWbK&rWR=-H4I!;kC9&8hm^6GW#$apB7X{dwO6=&_e36t?(MOQflmYDt7vllBk`DqV%<G~M!xLwF$-jttPgVWruQ1Ih%NkUvDW9p~O2%!&_LWY{K0-2BkX)23`g@`&0&aPU`tT2qy{!r9;KtV~Klbu%_VWPt-rdMkCc`m@9Ng}$J*^9LO^GpGa{Rrfr=L0KqzU1(@vT8-|GkqQ<y1p~<s9wQaT+Lm=w`7NC;d;ruuw3nr~c`;73(D%*vhf#R(DVZ+s<Tth>d=zjB=4EJoEnMJDSKHyQ#0?4G^57elfHN%cNVaR1eU`Nv_aBI7z6qk0kMAP2C>|aY61$J5g<JPlCTcw&b{9qT29-tJgF_4FxLK6UZ<-7R>S1sPX9<cO!2cbBRxoJYsV}%{&_6*<ts2tlT4X^IRsqRax*OYHOcysYSs)FKTESZjSq-s*_p>#6G|yyKiez+B^dE<RGfi01U7y>fcoYbdvp(BYxOm^~21@jfE&|@Gf;zZQh6wcV(B~p*uQ~rvRE%E3EzqFJK!JM?u%jw{-F#RO=*V9mUNys^lIM5>D)0Afj><USk*VZ;A}VzF8K6VaQk!?^^xAycvG;I8TA;)ujv4};VUdJz?;UHXF^ZvP1R^y=#qk2qZbe{%#Lt@*VV)aT*ZcuBPgzLiurlnowx!@&f4>ce$2puH1nAuEKP)AT8p>cc?cK{6Kw71Ax22M_tIjWegF6%s5Q7F~T?vDmYEYb;F#jr+`)-29=ZX1iv{no-Y9ylaoY@9)j7wf_8S|m12Cg(D^|!o@w!`(YUAx-yKR(=IdRNmE6jfkYQ?E|kQfF0rT$r_&r`;I}LH~=#>|-2y%$Bd1fG6i$*CLUQmr&iIY2gCg3@ZQ3&{qkmTyv=-&Xt*Pv*UY>&Dr#8K**&4mQT2-#WV#J;*FQP$vq;ihmpwO>2>iW^$Eg&5T+pkG(FxDXK7c`nR>EQZ%oI*5b}8#fGYXbW7|vaydo7Ovb@c}Pz_yb2K$1;i#2lb>JQ;&7&B(w%!|*)e!w<g&o%(6PFIA!+#-yfdWr>PAz#5t+qa%4gk|^r&C)#dN7@3XbyS;Mk8b0S29-|vjY$co4Lq9ZN1<Gb^trMCM2Dpj@%1&4rpJ)l*A@W+v=h5ur)Lf!$csry@aaW@YqtT$K;g3;^!v_|Kh>~E21+~Df8mDqA&bPH1r11!cz=-HGK+&n656KUkNW5^BTVt11D`(><W+5TI@9@zr*#wKb9yR_vcAqUl!H165Q-K;fY9SJBts*_9A9r7RT#ouCpP-3P?H)5G#?ibj*zL8zXhxK%i%3I>nt9H4?<H>lnfA~09v^r1f_x)rKvPTR(GqGrC(~sp-OSX-hEh7-*6oT^2zl~u^ObDXPO-v=9ld@5hAmmLt3}M1hO5;iV$}L-EF=}m4ECO1ZzzK3B6A?j{m}1v<LZ$!vI40Xaw=_Nk^Fnf%@}F3PTxFF-0h5oa1TRFo+_dk!YcI2BAwEfFHfTVIC%qegY<X;Q#N(hLFS?T;1R7-+(UE{OhdZ3NpG!G|5wAYDJ6`%iXodJ{CW!An6kgo!pA2&_!6*Af?6pZwW8-FiRkejQv++m*MdW2)_>3yQK-szYUdkTSRJ3KcP|<)GsDy9qPbQ{TalU8~#v$H)Z5PJpS2DvO8R*0MvM?yZ!QKRI4K5%GbZlhg41VjvOET@!mqu9boL4wu7|@!3oeTd!<B@r3lmtFzi&!b~q&4w)1N4QQDRy#&KL+SA|h_NT=tSbj3wypsVoC@D_G|1DL+D2}w<agkx^j93fvDQtH04gun6Hvk9N(+T*lNhQC3yP`*fQh}KPr%DAA=lDGuH&0M|KV7%*TTJ9I6E|cJya#_M|kOC1tfl;DCQ_NU@i7lc!Bp}f)%X!;nbw?c~`hP1t#}}<;A%L4Y*}&qN-P)OpGlm-zE&Q)s9gkg!2k^009wk0#=B56C68cF&AmC_9>2F5JSSzDE3VXc287+My8uc9DtP$b@lApqR@QKl#_)2loMyq5j*#%%9>}fK5m9bo3%wtf0_6?V-m{}_3#i*cmGsEY3!&OSQ|Ag?@z?{beSM?O^SD3{7hLAJWA>GJIiltfd1q`-3VgDer{kzoB=~ej)wlflJ;G{_yKkS4wq7ULz6Nd5ibm=}39L>F|6Q+Ochy}JmF6-CSW`*|4+nu?iR#GQ&ZQ9ODFK|PDly%_K<$L7x*!B(T{8Pv<JaQcN`i>o00Vm92Uxw0$Mx$x*VxLdQuGy_7AlpM#07-hcHp3bmC9i=d;5Hrc1?sF*6VX{q261Td84>dV<^S5!O$~s!Y!L)iF}}SX>IMZCo}8%pBCt6P5i#Np{XFMc&YxG?1_$}%m~O|YEFNOQ`v~&GXbsh|t4osR?+=UY4~693WiFvQ*<JW_?j;O3`}nvFp@cA!tEf4|3N(nX>9-Jm22|LCkm(V1QoGk&tQyKvl13N+E%bDH^cga2&f1<3_(V$Yx^y_dnSVmE#~^$AL_tY-I|i8A0?4Ki-ZpybG)i1Wq^Kc0?!FDWTpOz$2}ao#YW59F6bd@sU-mt1G%xNNyEtnwOAuhl=VaD3u#xlcwMT0kpS83;vCUaMYCvY2sp|xZ7aACAoB4k*N49<SuAMmLG3F>d#{!-V-g&qbf^kpI<)E79=Xl1`(L5*GTOCXL(KIx{{AIA_*Fr`?x5NxyB><YD!CZlcQ?u(>Yz3|x=lSC3yuqax=34s-)OFF<-k|0V;TyE8Kwu}yHl^+j3MI<_23_xYz`;eIX*qa4XmN5@%ht+>MKIdw{NDQ%GoM`raY!+u(JTmCR}o!?hkq4xs1R=<?T_&lZ=olE{h;X<=21P6hi+l(ncYGi>z@oiZo2S87|3?I_L2zvh?A$^TPW0^q6M##<yQm*+>l0k)e9Noh57}E7rKot!RjLg=tcB3j%grXh^P$}dGdxAuDXU7USN<dB$+g`g{UTeiV10s0em!wp;<t2@wU%WZ|lUoZDD?gh=(x0(Si~x(S8xz*ea1NiklDAzn~^ja#gUmFy9Z|LiZbKq9u-}Gom$YbmhWMw?c-c8k-KQ)wmLdj^5_Qg+9j>FqCoOiEN(=zCCHthM{9n9|t49C^Ao*l|kUAgt}`gJgW|P<r>hcS1y7Fq$jiD)tlKbp<q3b04TI%Dip)C8ufEu<;IYM2{MRC8<Q=5x5hScq5J9`TE$p=-s>=o3-y`lOnBBUH5SpawFOTrVtza9wlwSB2(cZ1z=TMsYTz3sejyb$!#>0k;@8QI#Xji6Q1RAgHM+lqOGx}*-NZw}FIHVlx;XwlxR4ILhK>P;MB*bcTG~0aIJk1pIx894PiPlzJ<bnNLer+u=8Es3Pl4LrdsO&SDunbPS4^qWs7$ENW(pKit(k36QOsB4N(z<EISI(gV%HK3>P1IU^-8G2qT7Kr@)WEgb+M5Z{9@Ag95>=7;(_S$=YtZrZRjL|%&mr>;-rYsqDZDJh=$xh<MY9O{@}!_O^3t-L|#vk5E8(EhfPA-mazUV506a7qABLQ08$g!9rCfn5z};BQdu>EN#-Yz%>pz%V2=fU{+v;9nbshw)MKoGy#`?VOM<-*vNODu9of#1*8i;+D8mMx#2*mGPXKv4Wga7{MAF73_%DLX&rfLB*z|VFvePZtZlmfuhD1cIgps@vn*_;9d1gZx&^Gpi+ww_D1JE=o*{}{Z!R$0iP%bUW(}f7;0cA2OPT)&Xo=ntE<M;s`C6GLP2z;Q>)l5d%nziqP$MsA;+qq01{5NDtL+-X6<=hBBR>-c(ce~HH3!CtAkF{@w6i5y<qV+*PkP>xF(M7cc;=%*fGZ6q~BjOH=D9}f3{}nN~zu)_|g>^ukcI5&5j`l8nU}1xEMR$P>+O-KY_JH+Sh--iv>-EoZ9MP+=6+$9%cq?B_d$tCH^$h)$C}@kg2L<N=zT#MFXya5G<2u73ejLKvN*2d@9}BI6^KHo0nmIM}ss+8%i!dZ%Dg&?T^tPUP#UfB5^n+pIV(H#EY7bQp3E^s}5W%jy?v(=)eWFO}!dl5r%#W@YkPY)EO2U|AkKsLws1r@OZ<xrmrTt$8t=0sS7^GrFW}9MQEYWiTRn_Q7zX~`H3V%ehqZ;RSF~0k?zLR2^_SEmGTg0Q53hfi~0~BA>^l+e76ov|u7y-a-Ny|D>Xcwn~auzdo6^L>ufup}cNW#rfE15fd{gChm%o)%Zk_;9is7aB?Gsl=ZPBU-Fb3geS(__!r=+Re{dYp=y6mxXJYaE;d;$B0cE1bg#7y>GY0Y>u+^*=Pwp>Yckiu=v|@A`Gfp^W;(t8;ItjGK&a3{7E71?=zKgl)uZEvt}dfE6orFVr^4{aYaKCZCJ8w4Lh35#OludvY)1UQW3)rSKlTX3_+5F4l@Nn{QX(&zq?rS1~AjEvV<(a8LTTw26=aAR@Wj?XnWYpI1B-(XLNEX{L4Thigr=DUhr6RKp<Ek2*8fwdpz}Q^c0mmSnHx`Kv-nNsxyw+eu<j*gDoW-A6}YWyUxGDS0A+!=T6kO3Xm*s8gT7L$}nbVoBQu^pj{~`@~Mt&>YZ(T`{WC26m`fo4<DMC@)4f+~xkOyLcvZC{D400hnC?!~#D@WyJyn77MT%AeiH#c%aCm-`X4kcmoZyA^7Bc1s*g`j>lG>WI~QUy_PD+f~tMa0R1GCOs@i=ho!1F!;nBl9n$Grp-P&bJ_q<wzxWJX>!MF-UkuWGiYy0;ft}4cLU|OAX%~!Ua0`1>Zj!wob{>Yj1T2IyM3kCn;!>{X?yyYuKq?d^#%Wq%g$V@8rQ?=7_kNd4mJPZagE)Ko8`h(OI+}uHnU0ePbZiYTLX{}T+x;WUQ8{J9GLVOSJE&%LCM$}a3vYAo)*j27R3w$JP~LfF?Sb?$7bYf|6A%H-#9;JIB6}=+lFegw){&sr+hZ}DTQ?LaOsL^NY*R9@Kf3uKu?fFcBT6q-F${=@D2g$;P-AlTuX%FgP1xkpjZkB=RPfOT(f2)CeBsLsfyVD>|AewzwU>octmy0!+)!MoWev!n;E$4m4!+~Q<PuRSJu$hIG6(loG-uqOB0M9~v?wu|NU=`ZPPO5L@_Ohsb5`3;OXOvcyh+llI!bOCBgp){p&hoXGx-8!Wx^ZaA2{x!O#W@ua!Hdxd|T)WqutjWPDV6ef2^TZCz((eFNUET!_8s_!T8m)Ju!;GL_pIs*%qtZMf5efmVryvJaT!f^vQAvVd1+Fb1hyW_cYphAj`)hzF{h!=!L>VdhpH$qTC3=>bNP)XpLrhALQ%>Ex^aAuZ}K4-NvlWN`?Q=NHyA%h1h92!<%^5fAUFs#}87hR`}#%lNq{Yg5@9_WR{j7FP1p=Q~GK!_mr@KcX;cJySc+MP7$vO@f79D2Qpp5ivOl*T#wpJ8adE_#^BkL*(l6)AmH-8fa9mYp9K(4>4<hr3Qden)=^wpKR7$`nRq$!-b2l>6Q_y4Wf8JUE=UtvmLq~wZRo~8%&4S~dV4LZ$%bReMCQVwss7A{qX1J>Ew^4^g(E$b8xBiE&q#Z#AqoLtsP^7UP#NkU+3=?q_@pzaPCKaaER;?oSpy~-EScJnqjFJA%%Kx)`3>eBxW)>^p%X()((2NjlaKkJECa!WyW|uAu1GWX)mR|Vxgu~vfZe92tR`NRd=V?!@VffHBI~Xr?4@10q}CCPha*1178qBfn>;>I^%pL?XCJK-rzWMT{Qc|3cDu|lis>7ooLmp1Wq^=zxkpn*_-h^AFCmFDN*UyFR%xlR<j?w!{*oldT+)bI#sYw&CXJjI8aCES1!h!2VlqPF$WE_jm~*1t)=uLTZtPPF?1n8E=XOfyF}m$BlE1AT2#ySVy9-=z&`uoL^D?T>Qkwx7{E@AEr>0@?C0e@K@7kTR?S18psKALBU{pwG`}!nALOBAHoxM?7StRpIMAk|evk~fN>rQ~>r`fGyhxA<WW8wVgjjZ{ydWR}QC`G-$+8qAXG9s`dBCT5Hj#M)Cq8yWx8f|YwGy+I<XV2I6Q<T-&_N<m=jd^i5?u^Ci``e^o(40`zvTvlWH^g&~47n_vS`sBlN_@#PCa^yK@Ic|C^kjVDR<oLz0o%y-Z1#2>x>pM(2n&-8Xg<*}l=R9_d+ToujTpI+Vdu*iQE3%tPzI+k!mZ0ix=7Wy#}3?w3Y<xAUZ>QNnw#*`oO%_DnXG$_MeyzXD}cQjrH3svkhyiZ0>!&yRPp5EOy;pv!9(C)g%Loy$mwlw<80-6Q7m!0s$$<)j6_iXMC^2TP*I1W1~<IO>T!U?toDt#8KVDT%}7$)tPFB6<0X&&85a4qpYX+jqg6CxsZqB;!All*mMl%EYUJmQc!@4+0J4ofG?>*WGgSyZQfl={p=PyP1Ltt68UZ~uvCdrgSMm`BdQ`D4winW?{dGy}!2|a9QIOP%u78{-u8Ta3c0z$3IDaW7<{yeri!tB42bBHVKoKR49TXt>n1JaZKYEx|A~z&Wy5f2md7TxNsSBAaRRwNg=Ys<6_EtEyK8<VKAcTd5?MeE}HiMZVH5%vyXw+VjadUFE4rn0a6XRcp_ETitN5i~B8D=N!l&>}^Dnv-Xq>)?%yt{rRKBO|cj$+8=2>alxrR~@)h2f;Sc$jd~>TqA&{N#Vc9o$KKu<RWKV{JChQ~70^ramD8zG~J5bvc~SB+EAor*r$%J%WwT=xF0Z?LVUmz1Sb1W7BZ35i@9-f#1Cx%+kN;H98+vW%f7>BU%^D@-?ub=KcAGm{RVQ1p_aw$D=!m$Eou@3Q(7`vBf{s6j}k(@kwv7o4fT_2s_Z>b2#@sC_~J(bg?-RV%TS;WCUHMhRyh3ikEujaZ<kDqz9BR=_8%xQ~G)`T#h%$Pl|Y;6bpFSu&`cfg{O17NmK^gYdz9?z!&97ogN!u%)-JD1LMCrV)f6$WAh@KFJ+XYVNz~JQH|`a-B$K^=@|<0x|b3&F(9&LbmZ>Rg4=Y&>4-JDe!sGG@*1OdfzS%bV*N9m?D79do}%qflsH9pU&w87<zT1i<N!+No@~<7Zs-E#Feh2mfp?{vE^s0;t^1%4=;V}G77*Yk=uNJd=R6?k!v2`&q&4@M3w07hs^1pYCmm|Ox^OEpH1!u*A@-=BzDh`la6ver&m{#Zs0H%uU2VuZ&_FV_$wiAe+z-W}ZQUZP6|APheYek_@TIOjsw&n%Q9>?^Pc_4nLxlF)@6uLs-l8ENQyfVAS3DGp5nXdqjm?dkV|}$d-1Y(9S&dfOVA-nWovU1Vd}|1@m(Npvh0Q|N*nwezFg(k)>>i<6IDV;!ga$Isz`w!^mz9Q`a<9>Crh1_F>Be)+MLm+SCLEB#Wr4PB>N{23Lfj8T?1MHpbOL+vg01O(R-S4K=+ocmUAn@RSdx}@$MAbJ_veNlhiL{a{8;s<cPgh`yI&3m^n)REc-Fh%`NiGh*><JKo?$g}0#HQ5r*n-G=<?`iEeEEBtGE51fS69!bEB)GIt(@^{Bh=1SK82Qa6Kpw*_eZIi9lh;h$|Qu=@r;04=Fg%F`yh<Sgp0x7_?jf&KgWCm@wb$y_3Uj9zLMV2(^IOK#@1j@0506at-XJa)&rtH?~9_D?mmi<p3c|Rwz4D(EqL$ot?Hvlq=bU;_uQ##vNK!fPz3O3>W{+sYq>x`Oe`YKeQ;b1G(rPvG}S_h-Mu#a{;C)U7$W;ilfzcFuPN-Jdm@&Ja$GxwyHV)5hm->sM`l9FQ7Oj>rK323;p~Q&VcAiruQ^aI?-r^nyB{^y5IX}3(AA$`mv}COevSis<n{Xlid46XNpzs)yr(XHKH;ma;^E(DB7%ghmUU%4~kwQ2OZMhjf<Yen^#G5*f5Hgo^&wKx8Q8b#;Z+VUA$au=}FhDK=#oyzOlOVau}rA2&J{8v8<JwWOve6pO6Sp5U0`M&;w73>a2qLd<ujFhK>oHCk=|#&=wFriG0=#J^aRFdHXRmU6!_7BDiD-q`z{!1itt(t;@Yyi*RrID#f3HjC9Ug3WnM*hcA-8B`vO)Ne0#YO}G3InNLx<w!9<INJvb^kKh0<*o1d7lzUPYFFl7~+K=B4>|}74*go=hv|<TlcD~e*g8cgr)G0w0j%9l%2#zAW$SQa?LT(-4kOqb=0ihB&OKpersp&>;?hM|&qs1~eJ#VF=*Pf2`rr3%Ya5hcKn1&+lH-;|`o8wT662+V^=D!BK5FACPBe~Nd$p^OD#W>*AqL1QYZ5Xb3g2@k;sRVSRXE?}6bt~kwW@>lL7kjjLOuNbZuuyS9DT4~O&<8g}6`AtLFc;+gYW{C2FG11D!;MYX;DCeCh{bB3%jqpna+Z^h8$JQd^>Ope*H8zIW1CWXemEG&m1y(c3L6)qDdYnjDQU}F)!PDXYB%uoCQb4#lEre(s04sd(aL9j9N8b+3u+WV#Mw=>*mNcBgxH}LV#=VW2fTqf96~q5?n%5!!?XuCnMOBP$5?dcbmTd&75T)|6!)^Vi>rVaLfrfeBdJ+><etlJmAw@$y4*Ek31#v7Wu2!A+!E+n&aWFbF8~@Bj-Ej|<~J00k>Ww7AX|L<w<AlKw~bcq*{ohkM1x5f4+ngrvoAoPyKUbNFM;;EXLmJX)EfJ|Qc{!nKzLh+cNza>_u)?2{qq=z#)`P?V;k|~fq&wmPy6viYY3d1sgMV)g-w|R$yZZ^V9}jbW2w3kg$-$(4zJU`L68k4m^}kQ&MYrZaH+@T;{o`2)oc1y4+fVoNpgkYc<yFQg+S29s{c38Az{zJ$r6&ENgSdub2%^_Tid^~Xj3+_jJpXYWh`*t?6ZiP|Ffm})nhFq_6@*5&lnwGS8;K6<?y=6&3c>5u&ElK1QR57F?Uys3(XV@Ay*n4I*4AdE4*m$O&mB&2hzw%q}l9oQjQeOL<_%FJb+sic|ccngbvrO?^ofvN0tt_{7163OCqX(!jO-8DYVjibl^Z=d2zgJdoJlbaiNE#+6B{qCR`1+8+x(eDF^G#SS-FlCJ>SvFV^FWi7^wGK$sMHcw}YNWNRwRLzK!nQmNf@(hX?7zf!S}W)MoeFP@JqNU1nBI5{11=6nBz7^djjR{%-yfTWZLrxvS%A8gtfs$pTy@P&Ss1gQOEJ68m776PNPGU7Wwe*o^hl7#5T6{dM<>C@XFAT}%KPEd#OS$PqimtmFXKcJ9<#em5+gl3hT6!QH0Lh$6UWEpNG&*FlW->7d$6P@%ExllZ3Qz)OPp%oV^@WB-v8&;zD7bFCp!806T%0}H0LulEm2YG1FC6rPg6a6%wEFB|>!%VTRaWrFQRE`PNRLTWgON->v5x?bkw$|<@3*FGywaXZ4yLUg}Aa-rGcvYGR<_H#byGR(lJ^Q<&KgkuVO8XGIvV@4cLUk!{Wri$skuL4-1C3sQoh56j;hay6M{0V<R-_SsKsOsH3QPQOGyZ${7oRW0+&%Hi1WB_hxWF9g`GEli?>%rq(&kJL<TYFHrMog3yrFtv#sCZW800w&6kv+?ba%*6z-ghi2wOHm`=|qHi9irzJ{XLiA@X%!zB76Tv-gFxx*J43qE!@cT*jncj%2YTnzWbj&d>;gnU|u(uqEhNyOJh1E<+}lm>Jae?QwD2$vrA6`TE?z)Kd}Wi=OChA>#k_n8nE#nNY>L(?m?I!tI3Gj<toCaS(FAwLwVYOrB}U@q7@ycu}tJe}3B%_9Ofc+XZ8Z=g8l)cTpGorVsNSQ{})qr66>stWOy^UhJHNV=-|w!1S-IE%cJ0`zGnSNTzonPodkFEI_{FbeV^IXyhZpGKg3-9qr6?pc^mx3P(*YV5Jvd*@{GZs7&p)RE;B4r>59%%w8;WgKdYJAWE8C1Gas`Di9gn=Hz+3Y9iVua=UndVG>-$qf1!?g|U|y0T6y5k-sjkf|DTMQumLXp9CLH>@fSilJu;aFpSnM917%f#FxAJxh02LRE{<I5}~{&DTQ`7_x4>c7p2XXrf~`;0q-DfiX??x!c}+)RGfovHdSSuLeP7qjTGIr3Xguyw0GLi)xpiEdbbfqer7*F{o9{bfnWhY;Rv2E=*z6z$jIAvOhV4Oh!Ov}Msb62^^&yj9AqAUVEvMb+$aa10D<mhj2tRnN33O(7|?zl@gmdWpBdBtu#m}|A8BiLB3n4oSg|;s3rn_Lm5>x&s#>-{u`j7th35W96nxwoI^!Ia2W3u5(V07D`y|44bpXymt{vR7QTXcEAp6RlXhI>!29=FfFpGYCAta1O&pq~yz$sag9G1oJ=d@SFsENUM9Dd6ojV&N5+0PxXLp1h_83EBS4Kt0}L|Kw9Dj-Eg&~tBB5IIZaaj!r@1}pj6d6)A81?e6-c*r2pzilJ2SJiWN(y@~`?e6;(#(d#UXtF*4x30dhw|<CbtXRR&h=x!YpdRifo?#f;MN`x<vvrRe<92(L7M1v@W}VgBf-x}EN_a=+4nb(LUTTIL8%V;uZYN8krtFEIg%%Ux{b$Ph#uP21HuvfhByXIp{n-p*+;}~CEb>-ZXA6mry4++z8~vvTg_#K9+*M>LBI6%yeS}1WoB^>pkv~RWu`ze-L;%`$&q)C#dDmOh!wZCl`wIq$LUvA1Krp)e)aE8TT|r1{GZ2Fl+22DQv7agY8}4{0Vj*#Yt5)Um8Q2_rNhK(7w^YUf_44%gjA{5ugfjNfNOr_~p#IO%bhEg`+E4gVu|i57CxLk@_%lEgXVvW0smkCtZoSq8cvL|x;7z{)E)`v^xc)-nu9VE+sUMI7%JR1-!8iz50j(o~BJh-Z@$G&)vpjnsB<>6NW+o9UuLC{hm`s(vnX>`<D>QjbZkSE7a6jj(;H^uDM74{dl5aL;NuCnLaKV&hk`#`(VSJjC0uXzbb95HhVAe93E&SLT?DR<uEWMDcQq8e7wfnn;KnL|!6N$gb<b~jgFSe5?s7VpjR`tqE+5Z~e@Fu%|dE3y*B`PKd{?)8#3G)bl%^X>}==VAPmN|TRk|fv9Wv`ndL~VleOb|3-*=C_W`gz0?KwMM`(le^V4s-L0kVe9z6<TnT*0C)zbcd#%Cf1>6YO%&G(_xt0`P^wS&rN*@MNGkNrp4nD+m3TxB$RxRx@Mu;pOs3#ZES)DUB}cH;3{E_D`RBgb7Rkhd1ZeiBttCwD)2Ed-%X2cp_t3{4@~4h@8Tu?Kdz+T5p5>WrAm*BgMfGDJ;T1Go7XMVq(xa97yM-^kAYU}YyvjVkxM1dCI(h;h?I`$C|c;V2ak6=C&CbWZj`GKI~VeI=(_$rx8)7aUAL7A^K2{N4wtpcuMI6oP4EVn4|2JXn5|J|+qz;S91l1As_cG+Zv|b)CV(&D|521QDaTfu67J~@RZ+wQ7DYyM9d%~ZwB0ibsfkh#h^)oOPN^URfD{2CAIitr+%oboU$+UBoidkqX@ccb_X$O{VCLu0r-6EqE(@^NWV63&-Gnc+<jEd7rXao(Iy<@VT%->E$Hz2(8-<#TIfeKDTIZ>sS|$&}lg3oMU}&k!W<!|3p-g@qnkWS|XKSwcvhpc~i1Qy2Tbe33Dn7B_F@>OWRb)$`x=iR;_cchMZ8V;}ly}=3JXq@vz=a8#JA@}&#{@K;k~cJ4Zz$>v=Bf{Pc;R5)rv&H}$rUP1X^C66BYDG!G4@+Fg}L5A+M%CKK>1g9am%(~Fe^Qw-B`T>?<J~*^-E3V{MQ#HOik#ifL}V6^w2j6ZKi|X?PQTmXO<Igb)H)qtzc%e^FlSfITuZ6OJe5iD!5%l>1H*-E+@Jueztgtig#^#`uyl?Aw=W#F=z}ZJk=jQqYhu>M1jtwcrX~3yHhEk3|2t64JkGx+w(Arg67ogDgj6&zEf^41PIj1051=<v7@jB{5gaJc-zl-rHHDzP5LH+g(40n0T!y_U~_^;h}O1Jmd|h$s%5Hz?kKSmVqGF^9cD^8lQ08Q0@RPzzf99+SH2GQtbyCaJ618_fvo{I9*LNj3V1h9+IGx<T=v_aQ`f||J*In!IY}2tH-6Mg*UK&qfDn5c{N4M#xN}u`$;^ohmsB7TB6xkZ=5}v~ZcF!L8`5$knne-}V}fPd_GRm2BApU9nQs|%fxA2JP=CK>hEHoPA^+12TRg*G((K<o`Ub}Yfd{?I+J3}ohc5%WMK2C>D1=6xmbvu1RdgUkeC|b0s8Uv@oHamT=DB-i(f>{25t(&cE<N$D5eHba)GLk>(P`veDp0*k4%kO6sTk|m(}aYk-S7)&$GO$>?{IZ%YzY^hEYfIO9P8nE3qf_mPs7kyv)JzNwtTQ$Qn3BIMVjR;&LqB~(AEq;0K{%2KRtF{P{X$P8R5^EAeQg5Eoq-N$%<%#n?1ljJ_n80wA|S$RdEEt-UY&kM6Gz&Ph=A`;2V1~EGaA^3Za?f9+Z5c{j{r?16)(M8x#ar|0|j?71%ukvW{=Rs>G0q(X3dCg#AgAet0B3h=jDD40`XWy%wf0=^Ihp`{E;i_^C#p=KG0hFNtQ}`|#oxWg4VIMGGT3iEn%vBHkx5?w%gciCa;A^l)au&CzS)T1F}cJpAM(iGx)K6)A?Rx}R#E0Gprh8xW2n%)56Pb6YljFpN_QPMHUzmznk==KvItk>BERTYqh4?0bIX42(_1ba6Xdk@QASps3c%#suqkZ60+`8ZPl-PX{i!dI>}jlX`U%l}e&i-$DYSfU~B6z3EpDrF_G3*dzQjP0S=&kby~~;$4)J+k$zyx}i)lSFjmY`eXkUC~q`|7aT1!ir?GL?EQ`*eYR_uhhx<Yahk=!a6*kSl^lL{X)AfP?lJWu3VdKt@m}esEyEkftvLezW~1rhB`!6PjK{3y3l6G}Bct2xVfsi{rN7{y<Xso`;m<No{c9je(Ref^;{gqWsh>#S(2N5QU;v7$n1v!41f_?KfQIsH2S?ACjXZ?nw>(dqi7^4SfpvP%;($#yrzmY(`FSL9`%yY1q0h~Czth(nHCXGAE?*!VFj4JlNZPn~yM|L-ti*HhA)xF=!j9+vmQaT#`nP689vaXm3Y&T*-94vd8cTh9Bt>Ujze*s-hvqvSh!+Z&c0Nd5?tsk3<Kgl{wc3_2B#^t6W@zuj(DeEpaHci>%0!S2&B3K8<EhjaB5qN{pO4yRhL|ik4ap3Vo=Z^ALJ6w(8`~KDIi3*MJ8JjEt>sy;K|O;tGw;aEWT!0j1Y|%nLX#kA!6}d^35RT=2U6r{v_v)M<bN*LG@7mJAwKR^ucQGxWV~96O~5V0&m9nKc0PWlMDaJ#b5LW&bYw2zazE&ql@oD}MN-o*5SRIeUeT{h^JZkY?0GU+`ujOb9H|ZE*fFwdguMc(3n%38EO{NYePzy^5ZK?+^(bvf6_!LLCr=WezMr%JUbceXc}e8y59tjD5Iy99%*gc^bUV}kN2!mrK!$X=cZZ$Gn07EMwM1v8$68#Tg6QKfm`9)@rpK@~7AN5-A^JjK#F1&}s25L$iU>vK^VSOOz&$=DQ1ysnCkhm&6Y3kPSi&amwncaZ?*lP;2^IH@pux~GR6DV_H)zlPp?R|Kx{HjsvtYK0Low5F6Ci|f=p(LhR*&TF^G++qksN4<H8Stb@Motr=DmgcMxIYC<-ugo&;69nPrY2&?ic*i7=O_v&jJ$nmIcP;AQLkhl4OBoXT{)XPA$-TG&M0>(_T$7kUd)RJsWP(z3tYgh~;}lqy?Btt#D>D7McXW(!?j^LvozgRw}4*2{sBovg%Zkcp!l7Y+qs4ysFu!!@an*z{Fwl5*Ls2*Zo;1&F;96n(@~<kK{$gFXY3eN(Dk@2peAUfrAe^ZL<8Qznjr@k4uH?XYpgQH3Rquv$j5ig(XINS*gblifd$eA|Y9GvE&JOFiop=X_M%Rh<D!G&Td3w>1W7z9z-mm4vXO8G&QV%xf?7?=p)_PRnPF7LhuH>);}LWfXMy0YA+TX+}kCBS2DeR+4yOwpw%-(ohlZkmD9SLWc#=3Qsc5~gJq^n(fD__XTyHSNF#EkBFI>*kl2*}7w@HH{EfIGc!`z2a8jZH78DFtOavs}wxj3*e<GS!o$^hAs8PB;01?1zhVHt#vwvcd%Y@gro{-P5JVz;t0rSWM4!`|JXcE>b?))yW&XU0fk$I#~JCbH{c0ddz!*OS5j)nq=KY2UOq+sZoYXajSBHvd8k0)ftf@N(0gaevKR0{xmfEvndWvQoC+y-FHX&()jL{GqRz$kUvTp%{lt=#cwL@Hq1;+>zTy4M&J`U@B&4b23KG?&j<PUkS^x9s>qyaWu;5H8Tq-2+}8(t;uAV0*Gd={X$-0078d)n79P{(DW@aE$Nu9-j?drk9s-uLBz^*=JlEoqfvDPk}4|tjIUDen<8Q11^!q%AfT$@(>(=VJ!|tHs-!Y5S1bHVv^Q06n|HvMkse&s({tMFELNcxMdLKb+k7~7;2JGoE0=);tyvbc91_U>H4!~mwwuPbGuu10jcZH`OsqZrfywst2HFe8&T?fPu5u{AqH79+DbnbU`tt;5=^ps`Atz#b05iq<4JW8|1g@mS8s!5qaN^2qeB`D4Pd+zSTSZHw9+}IcJmVBg(zTOLgZ>hi7F|fIrH+3J;|vD6|bXcsG}?;#f;>!=f8N_W||^?0%4U=77&rNcQ5OoIr#xmwjIxkaeLxS#Sx0IJ|dz)DD)!cLf>L`qv4sfy@)uV2rtF(H(n~9(uT<3M?E@GDX7O4I}l>Zqr80ayA_Fc`Vr&zY78=@M~;9Qtx@=qdb0s)V~))zCCi1%UMXExasCQ5PJ#euvnzLA0-M`a!+8+QL4cZk`|$xya@gK3$wKg0R1HJ3ev(|W1S^miL0%P!`?5RVoU(Rb7Hf18B&KDs`pXzW)iaKpGnzdD6nTC^5ymi>wz(Nqx6n+n6yQU6z#RoI7CA0-+;RZR#IlM3I3-^BkW%X4NIQ9}4<bzqcd5!N-Vgt@RoVk^v*P4}Ld;#mvQWM1=mzybNcSbJ?&zBfPr)u@Hq6urB$yZ@(lFtFa*<b!aK+Su%mt{4@oRYRYh=6Ssr3b4%<b+<^%8l}fJmV2$S62?kzWe+2B4Sc*#Bz*T{1+PLHX|-!)fIZAO#E98+cclA%}d2daQPIOXA#|_zMGn3#o=OH3*>6k`f8fqOy?M1o;2?NG~U*nbI(y0eNW0=^Bgu#zn-xu?B6`$|jN2S~1Aa;V-`ksW~ut7ESfAWmE4VB@#@cgH0v4T3bkHgBMdWbHey9EjR^qXk6JEpoWh&I<(Rg9EMi`Ea~M_6r*dqflc)kL!KKBb)*f_@F-6ZL!uA^<_z<og5Obrb$5^P>J-MUbAaSN*5K%B!n_!sYW+^t%a5%eq9q^d>3`foOvPno%uH#$y#^#q%$sl6GZ1&!5I+50S(W1zHjv(oGGdGCXg~1hm+)2G(3jlmyQ8pAE()=w3t)Q+yD4UFXEEjz-%2Xk&GrT&9+2(})4Un1xtF}M0O*t`XWBi>{XaVrq!BQ{d54-+%0f>ld+r>1C!oCYU7xh$IawS8IbcETHF~3p;>H8I7AIw)%WlvTC^_jSzabk>%aB>L!P-OGGMrS|@ilKpz1z4eN+0dtcrYN-jN*$UXBoekGhj)e+G#&pgu~)g-;&B#jwwcWSi#eCHccnfd#jIVGIRbbi39^;eEIYmcoLJ;Pr)r+Ixn%)JI~)`8(nGzM$pGF03ZY)GQEKE;1qLoxUI`y6{hrXlE03CC4_pE)Yy0n%_CbgRb=o&UJ)+ECaXV9fow|inlutRv0!T94h?t>8u!ychd0jRXF{O(R}VTe#+#LhvUtj_C^*zR$>BYWuiUiI8r{krGisCrhe-m8UkG>uJT*Oz=3F|i0R5D{SL9-4Ly;r4a8x+b$@v)m?89iOqR^X8Yh*B@H-5I<uYS2)6{80dht*qU*=cd#Mm`|HlYKz6T^zJm@-9x<lm~zWB}5mJ&8^;UAkKhsxj{K$ajJBa9h=<$<hB(W!L$_Fn{4(Ciy8fJS-4o@|8{8e+rEix5i<n%Z0<tC)AEoSlgnewnc>NBI*HdT``v7lR|+s^K_D1S!Usz~-ig^{Au%L&0Ha3T*E?{bAH8J+p)Rk;o@K&<)}io^73<*NH8}))DpNP{hCZz<#^CQCo)ox`9p-SsqXpyf#JeUBB6GuV*vbNYcNJ-5xr{etN<sgaF+-2wt4tgQb2=hAMZF}l1<FXcHw}I4&TY;%lq%>v%#357bV#>@aZt`ttw>`HX4ILNt{FnU(a@AIdpQwFHdJYh>QYPC%1t!303d>v1rw-5PHEF9ZI{+WeOI^1P-BJfEu*bt{v|C^<E?B!Pxm*1)eQNFbm$CrU2cjaW@9TG7Aj(Wg850;aYtA0zGRyx$(To-;z#b5g_~EcKxVyPE*9^XM(3D$w238SA-Hv5y*}v~NbH+`H7K4?)|rRg_w_w_f6;i?cgfgj1heeV2Z+mlmAt4Mc<j09$BC3M7+zo6jW{luDUwS4z9`TJdNOt>{SX-f9i&7^=vJ15RWKX#_;Sj45(GW7V1I-@#w^S=EE{rFThC5}>OBf-FiM}eDz}0^u56%KOS>hLefqD>K0tBE9ZA{}3UQGhBF<(XTYm7XQF5I`r0KJCd1SwNqED-a$t`~a5k2xl%Oa)>U>9-Q9xjPHR!p5Sq1?%iLA|}KCLQ3D5haHu-!Lddgu3Mxm3)Fu-l&v*OrgI9mypnMU75Y;)q;X@-?jN8KB7)?+e1CQM>wTTPS2({gJUpY#QwKE;;LZ~qg@@4fv4H|>@e}LTbnK(5Vd&IsRwGR)_5YcQca87Mw&DnUhw&ol!`|j6@2=uf3kuxL8S|XQB9IZ1KpW=h#2kZ=p$DY5&SQGhHD|+bL^dEGhp*aFvHBGj4Bh)exv3Ic|wyzY&9h>grwIRY>hkkbo<IkqC$`u88mmV&a1>X4v>MaB-q@@BlEX~LN1XhM3(wINUChkO~EvyVg*Tw@Zp*<_z;Nr&y0DQ_wYJ1o?}FcdictwSb24r&JfC=9+|4{UtpUphykyGnZkHxppyc4XXnOT4GZUr0&NMr$@)efOk28x!y8fm<e|J;6-!~7;iFySl?$!mKUPC4%?FzRVlwgo2&ji0a}(thGog-Ymi(!b{|yDuQO=15Qb|E;`-%_IEP=Ph5;W^)JHRPE=WsD_aCW_#rHmk68MJEYuXgux^5^aQx*AARN(t@Ln*_vV)LGTl^>*+K6+9wm<WRry$H3O1>JL*v4j=N$re0I>454sduy}@)JjTA}&x-x*7eOjOE_Tqk!F&UMrp$HKU0(oaN!O@c;0~2fNC~mKF#0rqkD?d6LSZv5N$z`5=pVyOGvJxg!{D-=w#Qjxxf0}PPm-n96I=NXMZ*ngx$9+IhzcdiMo(BQwUP-8t)@kMf&yGs#rt?qso*yT{a0BpDw!eqyfAiA<N-+hAzXlU?EOH0BxFlcQ`XCn-V&rzK-+>pR=(0qr62Q|(=v;20&```datUg)3h5vTE0j6>;*O*519{4G_5~K8^s+`!~;%rsc0g*Iey~2#)As^+{29mB3(;5T<IeZSecQIApqtCo(Ac&a+>xS+4fJyxW?N5ELj#8#$!Xx`C8W}r9^8g3-*i=bdy7XWddSom8~^c;z|6g(C@SyEZJZI-lRZT2HV0QEJgF@=5s2%LH-U3as=|YYaSpCZY0B7d0{a1-IoTZ)^99`>ym7^;{Gf~do<aeULZ`2N2?ryKslMl?4AZMqP&@wZd5vKz>&%YEndCD#-pU@)$*_Js0~cO+xX8Ssu&cb%SNn#CnG4jNqQGTU`b8O@`*cAp}BHcl2xt>l^gruI;RV&C1ML5p0oBbW(|)x*HS|sjX!$u7YQo9i_^0L9n0~~s;;de(Io?3%AOvhdU}wXG1w)vobt*sW+O0scr?W-)cnvf=#$<BitnstlSur%b)}xj9oCx6E*aT2J_KZvQ`k5yvII>P${l-v&l2O7@+|8J)<9Ic1dO<*S*>_%zI&X!tQuXkybMS5puJAJ0!{eSkU;c~1iJKjlE6a8xR-ypy(a9Zq4YD}ijXQ=l;W*qQc5~<rZpbvEtzf=Q5~|(O39f%eZWe|#UdD!YuW^W{L4_+sa%x(^aaXOBE_LJy?&y&lxuZ@Ls>Zdz;ZduF)1%BA-VWG{Fg-#T)P*}z>T=7?kpis@6=4MaOxTuea@}dDqrUqHNrQcZ{Y)|1rVkF%TRfmU2UA>sKl{is&p!aArEJ%Q8`OhAY_J#B6tapww_~a{qrT*@t6;I9ZD9}MAVw362j%k3pBH!fL89|^Kv4dU^@bg7TvqJN#_t%GC2*qF$iBWL58{C@*;nmi=|l4GLG`W%%hu#RwXI2fE3ptaMuOwSChl_))9is!o7^Yy#ebYeRD@S+*Gl48R6KW*a9ETH&3U*8TB(#O}{?I&Ag&uVk!``I5(h@N2b!6DhHJ-g1`LAgt4;f9c87aF^IVqkWys5De(3AbBEJdxnqgx+^7sS9h$8BU@%yO;Vg4-=3p^gxPebooobZu95WV<CHi}eB2!&auKl#U;=LRmmop86kovJC>y54fb&$9VjCG<#zDjvQi(SE!JkLzQSox*&r_y|h;Z()nS6+=8%YTWTRPrb;D<fE0aYMMQP?=+nv;|rQk1%D~X~m*`GXhQpYHd4ym=`>t&pHyPf=3^+cItJVSd@t0lB=p0{lq0O-*-VQ_`JcxsBXVQ3C1@7SSx=zJUuHQN}-@Hsa`zlWSr3;r5T%KCzeKF?>M~>u;qiDH(x`V`LVy)RK6V#ogeM3`RFvDOnI<r<D8UWsz*!-#Y$N&`zJwiCnluKN>ED6>Y*YTdFI078cGstU}k6a4UZB+DlkaixGd)wM-qppAP6TMux;k6fPkowDY!ZYe36f{;TV~W_*({9KlcY=FT=sBi^c&=Cr`0(wDFv|C;S;b%#~ySY1F1v%4<+|Ov4s7A~QDO>?SIdd@3O+R(MU8`y++{bN`3*=|9hwp#AUU67D0fBP#<}2?0vqfeAkONee_4yc+)^E$R8?Z%~y3Inew;FoW09U^x4#W|uIUA!rIKbkCKTjIDub_3bV=Lfhy9b|@;u3~O@y03in$dHTQ%*%`^}`_EQpPYC>WE7#@JNarYc{A$K%>$FXKUnm0E`}e+KqSQ~@a8OQP4}cVMnClG$vhb#a$)Ko2l;(!%&Gq3T7F_-ldrb794ZbSCCPL(U{lyX;oTF&dFdd8|Sl;DoNm3c&j41Z?<ui|;w6iVL@Cj>_(ZtV(al9nQ={9u)w(zE${I1b3@(}=*=^flfqf<=AEO<RTr$i2R5Vs8z&6B<z-E%sBin2o5Rnb>Egs}n1HPCx@vR@Cz@Ql@DFLk4SLkg@-vFq!s#+q~oL>i)t3}kLd2dIN!;KHnNgkJPARSlG*Lnk9DY6tb<peRD4GdZ|B-7H;%l^_p&Q*m~jmwFF?m@L7A;i;^nEWDsiWpr}~C3haM<=*Y*l$B26eCn{1ibP7=g+OO5w*)#oAuq~_8a_^jp_270qbkVn+oW)}L-XZhR>5b$p#57crYt1jzXp#yTg8<HJk71)QJ@yIEngc^Br2%^o>2pXWJn&YBLO|*th-<UCm~p%N?wk|6FW6zPOf2sUo0$iau6A{6}L>RU!--?K{<3rXVV5EbNE;x*WNUkn$x?iKTDx!*3C^4iTK}vtwH{X`<x!;iMU25lsP~l5LeB*m0H8?LPMjXaTy97|6b@dcb2N|CoRW4UTzdf8X5Fxj)axqPXnrI7ugtNzu>z<M-1tz<WHOBU1!lX=_RfKKbbTDFU=#u)Oma=d27r^6+WKye7p1cj1)a(*P8pIZ;M9$wLTPp&67hYT-2E@t}IyOpPC_~=35<a$A|^u{Z{Vr{m6t&K%AP#LJ?%q@Rz}t26T(NU1B3ilS>5h3;Dv`j{RDi9AUz~az!GG(#a(oTv&9cy(}36^p&dzxmy1`Ko;M%E+5^0(rIEhJifyZJl<}~3K15Xjpq0rnf!Pz&WR8LJF0FGm%X&zWMde=9&2k9z_7SN8Qs9t=S{!}STu_zxEq`(&k|E2_u_A;9;vNenogS>Ul{k#gyRc!#lcCRv9>>+XP_HQ#{y*&ll$f(sztN!8EDU${U3mwD!(B+2_oseRt8#rvd9M$k;k_M%xNu~0(2)`g-BA+Ezw^&3rg|)F9NdP4}ybPeyf1VII)0un(J5k_v4<+7L|D8(LL=B5~PzoDuu?VQzOp&I67jQ3OX8fDdk5>W+;V9*0Jl_LYPwUFc6wjHppeU4i^1X13gG7#gwC7M@poB+A2JeXQh#-rG>G{F2aUfstWm9L2lc@6{IUK;#wtWxk|ZMt}81y`M-HP$s>0I47KMB(Lc}Y;!OlsB~(a+GXb;MXWjGS9uk9pN7|4^e)gmrX^AyXcOVuLE1_#y7+f94SGW=_WPOo^Hd^tJ%GY~)Ll}wW#93Af(GU`FvX*r3!--7f)>_dphsyFFEJ%E0BL%!IEMqgM%Jx?CzlR_%R7T9^in$lA@*s$kUvagxsoC$OFg8K->p@FhPAqkbgCs;8ePiC;?~0$Gpxm%1T^2a5s9dv$!RN_%FF?`P_0ooMp&yNpsFmV15HX(LlG16NVrS38rZ-HC#JdzdI*-k;g{&26e(~1xW>V|5EQJmYUrg(r6F*g)O$m&7Pj($u&`dB4q>YJ%0TgVcOImloFy3fr$(}PRQT8S)%vlYfmS7i3vjUUxULA8p(K4V>gI(DenqrC0AY*s)jzCG5*ovHye38VW0Yb-BZ0Z=%>iF#HGZYdS<deXksb2@MWHN;TQWMyij)-j^#QT2n;3H5m_wuC$z6mUoFC<;F?f<E)1mP#go3Hq>p<k@u3PP!Ngko4KTAto2yVZ045;-f4^Pa>#4Bro=|C`B`-IwYho=z%B2zx)F94s!RNd5CzeZ!_M1tz>hdZR`It|{6%<r3V7vSyBHH<z*K7#`nLxmfd5f&NPsVKZ(xnF*n0zDCoYH?Mo)JKF^x34bR$=>lrCbgbw(WYE+cyfQiYO9?p<_AsI1py=d1g1N{6XOqe>giPh{&cOE)_x#>Uu?=K7&i3Vlw9Py*F1HH~)rB_WBA{^K8`luTxZVo0xE8{h%_XkGI~#HBGAu`MjgEoqH4eDejtCMZ%R)4>^^Lp=u|wv^eD%E@dgtmKd9c8*_}H^|AJb(bpb9T5fs}^r_0)QFB}6DV)df0Ac5T~xaMF5Hltj<O7|=8t4Frml;%2{k;nc_<0j4dy22sc=X&yCa#BxRv9`=9&d$A$gk0>qor|N)Xp8_DgaZ!c$C!IthMp62YjO~HibJ4D2xOl{*4!FSHMW^wku?kA;VXQa<^kZ%B7n8wWK%r?6^)dZ-yeo<gSsvR<2vZqggGJOoMDX%pr&x%9d(Q#8kGl6*c6{RikN)%6FTnT0C>1F5A9&Lov)#^1-|sf3Y@ml>z8c|6Xcqx`1_rMFvuzx6e4762HJ)2Mo|R2)8aB}I-xXYCb4G%^N;hqI3hlN_Z53@;9RICm1Y1w2%wsR~;mY^NKR~cEItrPtuhuTaVIVd?YtDmIcZaTD(etGQ+j9?UZw$oX2n>0(kD&(g%i!s>cZMENQ)Z~C_BRTrIV8M)S!5Z&0MPjKk)<ix)+-amZRom-6Ri~!^M*5r&NDhdH|R)=Lrx!5Q58rk90XH4X5}UT<@lSzUbmT?>JfLt1=onTSw|-zRiR)LnxytQN7r<u2yaM}WaO<7iU%7T;?l56^CU?B!y;tYmfKMjeM^hulaZ+8u+BWg34J{j)g%EV9I9WUF)uPg{NtG}V!Lb@YINhR?0+bs=L9}rMGWU-7$OZ%<L)f<d2$GJk<*_5bBk!gCH?%8v1+tRmkcS3M^ta*?Tcp}#RB6k`i)hBEbHP3FtfWWE2TbblV7)38|3n5dOJX;Ka}Oj#$o<@Q-9wKk)zrzxJLtSNk2r9#?Ddx1snAOWToyA165ptLPrg(tz6po4fQS9w{LOXZ3{I$d8Jl$vg*&kvEO{HQ$SQo2()|VN`Q2F3CcX63_74YMy!n7+B1(sl43{Xk%n&d)5xIVloKRU7o)>{cau@gV1|wVwVOYp6>N~h4}#@~w-K!VMsC>9TLApNV@#_E{<mcgzd6u3QAsLScX%PL5G!(je34l5tO_X`Ifbm{S8F2na82|K+(~{RX_wMLx1W^IA6+n85wkVZS5dWVC?+Txd2oV?0M7Lu4l0?m6X|qH-B|z08@U5!;7rW+{eMn)U4*x9f0+*%45t+&4nSJL2!X{Vf@gJ<jNAY4G&2S+N)1y3yjqN7mb_E?%O4&n;oEK%hEmH6_Ye}uXD17_TuX`{*ve{S*qfmZGc(DXvhjDLt!krkb|-@^I}CpR!KHk`Fg`jAADYPxcZC0<uN+yrQn`Yd5W&VnqJmMG_%h>YD<en~mB;l9O-{7RJ4A8qyS4C^-Yie`dFf**mLdJ#gTqKowl1=a435y`>E6;~xOmN0sD7}?W6J&v>ss5EwUO83V%xmiUL2o689zW^cwO%!4}Whr!r!aXRE`FD*NL6d%#R;+7w2QgGclsxrmgBCjGVlxxWb6b>z|Oo(^rK=d@yks+uA|5n|&W3I>y4<>;%h0JVcm{{(t23NWJrjpKGzaegi{jdMgL0BMSGWsbhU<JDFI7qspm}9(1VVk?f=h_l^bAIAsQJo0h9PI*Xq?y8ehhxY)25h-sRN><QMJ@^X3NX^S(we-V68jtE-}AJFvSWS{T#cGnskWJ9S1&RVQ)muzvS_}yrjVGyg>_XQ}3Ow06nVO{KA!_IJFOASx}?zxuiAKGsxzPbsv06<$eu8}IL$kWcP;hMnr0Py~$^b6SkaneH;_JWDTkv)0<=w1v6Nfbk*oZ{J0L~~iEdO17Fr8Efn9qBGGa3}UAV<n1Fu=pA}gP{pM9B$EbWJr@7(<4o>w$NMvpKyLt;bdU@EZH_1tnnfk7}tps2gR?TuB#svmO~T;b<u4E5qvH!%o>+}PR_bO+dTy5b{&161Q>ealA|6Ds)t(~44z4S#VH_YH)R+Td3+jjoCip5Ut|zx3ut@N&S<uK{-X}%drRz88KIrSFLzv*x0`TRQ`20GL9a1SP-zVrb<6>bTMY-vBtpLEjnB2XI{6pzAzcj+St*$|l4AdF#tW@CG=MK;lZa(*T#UmH4>Qbum5JJPpH$AuK^ss4BSfCTcVC@O!CPm)XsCFPfGY|OnU8iZS>u<X$&-SGBd6b)$)2jUTu2MHy)?D>ZO*dC2*sKQPGwWU{zC}(=TDFwm<N)Ioe{6ly|Ym(Jjj7FRC&_J2>MAkD9Qg!7^&t#5R9jp9l{6)&CdkG@Cu|_hZBtHdFQ^NUxqHmk2xt2cqVMXwEW7apCu3#*l{kG7gLaRBlgehH*E?!f7K~C{hfj<lET24PHQ}4)d>{;b0<(YH0BiCeEI~&G^X|PrV9(!EN%nO^q%RQA$X{FD!{tOu7RDvNb`DFXsruvEqx@LWFgP$Bi0CwOb;)$*rmhrGU?Zji>oJijtLVx`ksBTEtvQ@KVaxS5E6#5AoS9Z6xRS^rw`)(VUs7OwP`Z~T+i5!DOik{gs}C*C}l0+>;6QM0?b#gz<gcv*_wGx*b;t(Kry-qrQFkDM5TDGhEZs03eJyM3AuCnYqi7JJ+U3BJ6B?l(O4o`fe_u4G@;!V2TbNBmmDE8qC=8CyklnJWg;9y1Y_hw?5r09)JQQDhER}nBn$5{$@_aE9<de(0*w%HnIx@zu{T{Le7hfnN){Si98K1^|B%Z>bX44MP@q_@1iHeK&|ql1A(VAV9?z*QtWA>z^hRMNW>+|1!}vsQefPD>OiQ@S^w!l_IB_|zXHNwFZsv4~14&>bLm&loz5r-l<%>xughiY7+cH7nJTd*Ibd^4Oa-G~f3?&7S`^d1Vcc+is>2vW3pJHT1{bxbz+8q6mEifpLjno?CbP()RmOG6#zD@s#2a>|WfjiM&M1lWl3i8fprlkMzyq9Mz0amyvpCQ1}bk%rIBFV$eaaNGuXi++m6AwT~EtpEnIEakWaan?DL8wA>Z(oSsxMQlt?P2yn{kh^N@n)6DB8=36%P<?AEE!y?Q1CO=9}|m<4PDr#oyI|MXu00HN$}B9PC5lV3<zLr77|?~soPFDsC#O}!?lGIp`nVh_R!U!{0E51D~JnIW_7&zBTa}1;$*qfU?#~}6?lDfz{6x_bpXl?<b#1STUiCx>ue;LD-$nS_6dCftZ;gg3$r4%@5ajY35A8D%%0TMLaMP}r=-*<+2l=-E1Y=W09KN*q#A(y2r4ueC|bL~%X2;MDSBnUHA{aL-^-OX$ne4B_J}S$O2cH|2TGuTVZhCiDt3enr0sNX6m+0A<PTys#T@M9%B1S5IFZ79jC=X@O($bxyJBAyR$uEbFV;iY3P$%{n#wIr!9AN04^mdKua8pdaRvGn*pu+;tDwQa!G~PQiO@RnMZn!bJp8*_=9s>$tt=YL>>>eNHXIheKkDXLj3OEf@FhGo>h6^4|3?&iw$(DnW1{x@VE_IP4-@rO^j(0zg9$jaC=#3P+EY%;uZq!KIPLl0<X%`E?{75J$twYhe&C%Z?My)uZ_o&di2h<AAgoC_pa(dsVt0hu`pN9T<_cGbtV0-^*islqz(A>n#&m<}DdP=bh}^?RsM~YZD(h|%=u-1yh*Y`%svIvgP(TRVkYzqTK~nU{GVZjNMVKSZ8G9v|z2)4&;rb#*p?Vb#?8_q`Ilciao*J9HlP3#2uah#xl7-rIt%BmC(qv@l&+lNJ-Kz{CH0Af>&Qk8al__Ma1Y~)mY)hvb%%DkDzUV+2?m>dc=kT*{XxDK5rhoSkG&K|)OAmG@!Cw|80<uGOd=H$mX*kT5B_cYLOM)}Rz4q}93zl9zO>!wxOxSbX|BJ}CGcQ1ou=jmI6tlG^w98<QAeAp7>?V-KO!j9nBgpZf@OP;LxeG-iL|IcoyYds?rUgy<L!J1erTeNAEcozx1p!quECba~4m|P~5ZZEL8L+3!4Z*pi8Ljgria9<A4d#P04<F=L+A2!@r4nEOBQx5o#u#pcaV0)4)<N~>KAnbiycLM!m(MV)cIG%^S55Sc<jzeOKh3j&BSm0|Qedajq20n>pKaI*TP8LJ<5Y(QEES6^MUm|E7Xi^E)kzp2Zr6@ZlzeLwiTc(((A9)VE{wU{X)vl9>ZH$K!8~C<oLlk;uFc<WB>fW;TsYc5digo~!IW>s5!t+8-?a=>zQ>xFMqlJ%C3Js4onODIOi-5ft)?K?y{iRne0xQ--{IT>J{HtPw5&Pf7?{QYgfnLW9NAci`Td|JPt18itqo1oF3%@k&~YI9;({eRIzO<luL=c#YDN<@VQm>S8~`%boXx^-h{iO;%1LbJ$;bai=oc!tE~RDU`Iv>B`;TQvoJi9W78?1+s(wCatZ@@@7?M!lpx8nw{lY%goTDr!WE2O2y8Y|(Cyv#RW0HJ4{I|aK7Rw22&Q0X~HPYFSYqZG@2>Z#0gJTXH+?00TPl~z%<OCphPYUwmDH_BbaFe+yf9cPP34#|!1<m=M!|q78$m-yJzozQE^jV^qS9r~3H$+{8sbb;uuF6^&_3D`^>H4}$T~hvEaaP5|&os0PffDZeFoDhnb{``Jsezvx<Q$)wmoK}BLV~1AGqVguv*LsUjWGvW|BN_DrFnFKXG>TI5>*68C#Se++7@=YQ<tr6_w;J6ARmd(UzA*)1%+iwoWE@rhgS^tRT;SZzWOs@w<0kGi-tE_DGw{18+J7rCH-iUiwZHAh{-76Bc=cbo9W<iL>eqm`FFPPA}q50!S*PFf1)FLWBLQKtjQriJN6Z`6=6;XRo``pO#9DwV1)tS0Xqc~4`2q#IgW4;7(~#u{LVxkW}v}j$P!$p-a-}`tTApRyUcHlqUA5m6d!b=pvLO#Gm8*Td=k;JLNqC7xiS1AnfHdC00?*%AK4Mred8A_o>Pd)*<F%%F|vgn0>-H$Bb+(b)k2z)M`>QKdpi@SQwi<-Ie?DbyrcM)=`ish?PaT^fQD&CN9~ju@c-Pi|2UD;Ox<&WS|KuN30eP{M=RT<f<2S2$&flI9VLi>lB5bvFb^tub)wh$%*R?7qGa`KZkU5DO9AyOa0)0Zp0yUO`C=T-l8L~64GUjp2}KP1kNr{}1oOPX_-OXW+fg@FHe^rEn7z#dk^Km>=l8w%Q(4S}cxTjD_B>a}QnOLg`1LCZN7&D-D;FasZT7U7w59`tSeYen_h(e?Vy6YNa9F9=q7XXIblxGwS0YC@yGDxTj<o7ALM>DYe`tPBk%WgdN9S8XxCDpn_vTMKHqRZ8Nd!{ocoI2~a&re;R`H>KSGg`x4>XN80Z_4=wWb3R(7C*_=4EmQXGCk$O!!}EU#3Wg09Y}W{{#f9B>Gh@YMCVv4@--+I>D+Hr~giEwJ9R?w~8)AbI;%704S!dCW*sT+jfBYZ$3hp?E6NOLMjV{rokwY5oK$A%e=g62$c&b9An>HqJdGiGpMcPnS;%+06aqogjoeo2|sz&(%r^QCcDEJiOT!i-U^6M@>u%}E0%cQIsgkQ5n7JDqr+%J7ez>x*T+BA*Mx!&%2QZ0Tc1y9C=VcId_m0UP05TtD9H|E(~khu8~KMS=o}uKO8&hg=asdw*|xgoRdN+9S8A9MwnddN1+~SiiX9tXUaCNlSzzUXX@RNrB5(Mo3DRe$PKqi2KsFAS*+}ETD`c#JU!z0}c$%LKPLAo6*%g%`$RnT=rFeDK^yq(RpW8>4c2t~OBNYdM+rK4GX_mTd%~!i)x?Z5c+60A16_BRpKn=Aerq`9_FITNxSYWUFj4=0K!-zqOy+WTP8__LE3>D&IL_iaO%_e4*wlhU@c`f+14fY3g@oYx&@O9|_IRL2rQaH?O40d9P5zr$I#_K$ls>)hxGd8(``dr*)=v&X8F7~<NTV1ah;PX*8t%N|04U!lm%a-1NO%fehW{gw_$C%b4g7%l$7mO)xxx>{%K6<G{U%@t6Y#vfJzTby%B!9jnl}(+Glu2tMup-q7wt;T+JsXa`56iq23!6<7^r*8KttUQ%GlM-drUok!Rf6?hXc-VI4)Ip@Ek%Ze4RfC`!95YTL>&mStA^IrRni6%Fpv9YH|+H0SV`+N_KAJ*<L0hth*RbzksqEa-x(5Q_?~fefaEjTny~k<Wj38lDY@mmG^WaXs>KzsOXa|`aB1k%0`qxOV1u&H)TNhcMLQ8O4ldw6<+?yO4eDyFd!>&OVj4h%5~2b7kfmq9mh{(%vlV&Lt4%6`c9$EajL??800WN5TDwH!O+)#;-^OC7KAjG{zmX$EHy;b+R6VQ;ZwdII?c4=8dzPbf+J~<O>rC{CjS-<qW43-vFuSOcm_mcGv~%ql_6#&F8}6rcG`ToI*|ZAn^m|M7XN?lY{pa$2I?m{cNsEUrg4p@ie5e?eR4YKo+07*+Z~zF8nf`<`(nhl{0BguHqub^^sKNUQFu+U}=73#i<9^5*)IxA73#t>5DOkEy<+bCeqY8`Th<>V>P|wgEkt*-ilid)G92Vt-%(`3B39q|N@Oi%~Rve&b1~w31ZxlvcWl*Lbx7>uwX<8F4%DsPnp4uEN5(PdHuceEOIgtDB#C(@#3S*FZ+sCIQJ`8Wdl<Sb`Bob5;n4>v#XUQ1eqYWap3m8{&Ca!1Rmm7=QRdA(uau21g(B&W+%mvSz3aGyuS?}m4_4t&PG@KtZZNzskd~Y@iJ;QAMq3}E1#f(bc#T{x{b^PnS&ufP`7c!Wk|I>`<Ic}Equkpw|1*-oAbeB*BaDkd@Qx5>J5sU&#<1>vDyhreNHB?fnN(^QC`#n3rv7u}Ub5#xW8yy7|lVURpA5@DmY>#oU>h(ek$k3mGh6IkG!4i5LDWt-$ZYdj(-<(@7PX8NHi|Hmhn0aU=!U|}FIdkLs!2PYEvwNyp%@$hFeDhw&Xx6krACE`wJ!#DmaSU>p6QXQ|xl4odLZo`0YxQv}b?EaMgIeQ5uO521Byj1q0w`O5B?(uANoUS?0h2E*24VnY6YdLpYz+_+9Z-O)%d56G);U0z0H0H$Uze*WI9Dw7DmcR-8Jgo=!s;%KcK~Or`(qTe2>Wy~hAEd9YkpCkc1=7i+x3Gp<-xuSYx?*^B?wWWTplnaFmUAyf_LpS8!N#-W{p6PBs{+KhzMy6pWX%o=<80@YQ+DLA_aRSgx>Q$0ui*Tx0oESJqi@`!|HFCFF7WN`wZ%bBH`qK8qQr>rrnV(<reV5jt|~yveP8O%UlkdGF|G+A{m}&s`1VJ&q-ca>t=u&P*>ygs-H}=`?Dk+Yev22_@i6+qwnpx`Wb*`xHZ6UTKgWD`=dl?*?sm17hF)SmQ7QZP=a;)?2U+8JDJR1ji*<{LoFM+EwLShpEk=pK7qhMA|NLtE)3VUqE`^DlJLw9#g{YI3&Z(B8~yYx5SJmvcG;>R*U>oQ(e|dD*J)Db;BL={5jTzT1{k*Eg>$Ir9JZGa@_8u3+E6*(>(R<dDvx2}DjDfsp%2{$cx<g)Z2}!V%7u2N)M>0clTk)c7AhP?XooXOE$0Uv5(sG^Nl$#|iMI7L*P?tV@WalTQ=iX+e*|CEO5k&MV=t#aH)jnIE;qrFPEw*zLh_;7M2h^uER#uk3yYoP7p|c!?8f&`xG4?w3>-ECY+@3}7x`-@<caRKD`X9;EmmpMbC3rovrof*IQ5$&V9Nvw_N)BDHZXQiYnGzpd7<TSc3glSPp3o^HOG`J>mE&`4^m&rd^?zGHRaSc86LVjL*U2U0K${(<GX3NS6WmGf{C)j73k#5cJ#fj;db_?=qdpcph$@cV3D!gLJRpz6p}tcTpue~dVx_;`Nz$_&b!8kU1BnlmD3-F4~(3>p%b#D8Ek6yx3l)4E|Q6evs-xF3JM?pbz&8G14FqtG@$^Z!KzdTXEn|%@?dWpl8+kCgq-r0FiA~Ohd!JMnHvT(GiHp5D{G0Ekux=}%*?wl$>FD99iJmOe*C)Dz$1cf`E9x23udS2@`0*45gR>CICb1^bggm&ap(y2vRC{%hWW1U#SMn`-(Z}O`uUa>(X5K4`z<i)?d-zF6Br|oSJk#&e{qA%^DDR8A_ZQfru#tITZacpvNnI%^~uPN1htk`XE*3Hf&;{?$_<_DzEsS;o+~<Bx_fd|P)%>!>D!FH)V?Lb0&~tsrxJGI@vwouG|6#+5cFm42C<<~(8urFpaNdlJoRLlDXHMZ9yHOdxO0=BS+XWgbp>BV&j#&%CH-gzP<m%0DgK6EYZxINiG<l)8}wJKqzirNi%b84q`oXg1HmWKiw;UYR!k5lQ5IHqgCt!55I<{Q_YlHGu6SX!B=*GW$QM<uu~^7Z1hWTa7JOya6<Y6<2=!@Vpk~4lDrOb%TS7GGwHyvU7a<S9$_5H8h|{2-d`KA9odMV!kmNFGZtB{;Jae;C7>=h2YIGG*77M+y)$gZba72sokADNiRk$!PkuV>Ls5Lsw>WH!`axsSBAv@fiE-N8(_fsSwoG07<L3VF^GFgcGYjRiC@m-1T(DUS%v_J6rGq#GtG53h_bc>&O!s}_9gO>;6hr3=}M&g+Rs<{X6)MZ(oM!a+m9bGe(zNdMek^!aSM9Cq&+uZWa8FS<CBaN^X4i+RJFd<cbh?fM8ZO9sa9BL<wm>O*;YYD=`u*NxHe%J~%V!y{*DMu1oRk}AMlaIobgbo{0XXX_%(GE3O2@Vt^yA%(1(}*UZPk{XB+bIexCR@)oCR*C__!0Si#Lf`TN5RPenCL2s!Qkpia1|n;*OE88VQ1e=Us!j520WlWf2H1ImBnp=D_D#ENfO+ed+Z?C3~nJ7S+o(2OXG%L4KN^UBX4F0I0L5!E<aZZM@0R;P6><>mv!JoHyeu7DYFs?1t46&v@M<3bhvZVc4*V#&<o>oWcH)RQ_WE`_oIVB5hTCBjg*kHbO5St6?U>G@&g2hz2%X14*!IlgKvQ%iAwgtyp4E!iQ>bN-GjWUqdU=b+ggSWl6O-3NOI!1uoxzJ*11y|tpAf8GycYrq(O>SPhgLfu1-}AnY5(1zwg3Aak5j0bSpq6S$`@^comjfe+jf|P-0t`x$}x3JNC-*f6D>#P5$j*850rCVL?GjA-U$c`xK@9G5P)5VDpH8=c)`fNI<diH9x2awo=$1MZ~Q9p6a5fha6>E3W)BQ@?L~W9HC(_4$?@Ki1%mHtrHMi1e@e8Hq%0m7nHRun5zN>?2I?zv{u+`lbMD92{?6k6I@4}N(bnDxrRCn{jbZUcK3@Wx~jG$iPB6~3j3ghXmrd&5w=|`5QoCvq_vIC<KV~@3gA(yXt@fur|v$!H6)wat-avC{V~ay{Ofd9CmZlEucR4JHu9X+UPcJr>ZW;pfD6*h`}Q_4MoDrorVyl;J;Y>$gS*bQ$T|>*r^CkbSoP;YUA8K%M}^vy?i|X0^+`H}M%0deo+fVat(i@pCgV~gU&^dPfzF?zRY`}Mn3((6^g~TXJ`H=ntXgieWA?-(|LWSu!U?A#)|K#+U~Dk2@j~T~a8MOg5hflW@FC<VD=0?>?!0$}tDfbT#Q6kM@KNParevc$*piA#O(MqjrbH$&_0|V4wco7}FFed^f!b=C>eV$|@~?8Y8_*WbaH8OdNT1gAX%6=#?sm!ZChUw0r}xV)2N&FT&EUdFRen&GUe%4F`k8LPN2$;7aNn;0+vf)Re+L~qCHYO?JU{g;_0|t>lRQ`3PT6si3Pg7mtLOr4*sh!h^tyfF^0$KXWr^&BKZlE`acHg)dac!iK*jC6f^@Sv-+h&0DLC+XMxdXqL;c=i$i15w@Y5Zu$371)5ofg1r{a6pFNiFcFKCI$R+rr>7tU<)A^8~}(iH;J{D%0`gK%JS7b4mzM1avw;$237bm+gi0e=s22oq?TLO3L;Jt<BlKsV0YKlI(sKC5qb7*7_jXJ+5ET^gnA*nqmQEs+>65E~rnP^rq6u`3a;GuQg%FW}q%W_adYsMxsrmsAn1fm#LV=x1P{>Y7axjttHBnz5_S<9pNFC`voj(#BS|t7W&Sd1;!!^H!}GU@!APXX2TD0}wCD6*Pqz1PjWImCZJxxyMyg(f8>B0sOB<d;-#jnusspXoJr|gZR6{)TQ<vGE!PLHSkBnp)5MMmLasnnD)mXncdg^kJ<O4F%lyn072yCgz?N>6x;m1fJnj|uJbJ7;{~wTlh{`h!PH7VAr+cb<4cL-)l3AZnr-Fe6h$q)D5~lRP);DP8k%#8zB<7X+!b4lWV=@_t$~{90<7FszgQi~GFjBY!9};himrD0aNq#O4!-Zor0wdm4H}w<OCwOHT0;HZI$@ngRJV~*;~?wGqkMo6rUSH+>#<$|Rjiaz_C16!vKH}o4a$6d)bH3&b8&H9LiD6UnGSp+tY3KwR|M@vh3SnXUs@UQ1lD(5j*I&;oAMI-ea^w~{W!sy+c74FZT}`@QyvjI$P``_9&QtGn5G<`{>d0u+GiyQU(ki&D?5eLP^3g+rokIdCuQanb>A!S<4iUlJpgO)lVURM#kJBesPaTHgI5?Q{>l}h%gte057Nt(|Grp6x@Gz7gacyELK|f;Z6W;!ebR%5$&*L90eUhp3gsmyAru0DBLYT{D2byQHIcc10i(fAe&4h8sn&{4<5b{u*JQm`p$x__X+N5(Sk-RgB(7uVfIB05Dvs5INJp4Du<DB_{2)w%>cy__vCBVey^L2E-{5K-4mkHsBsmynVI`pTFwfU5Y~dq70!ij-71NIqodC=p_xkeCMZ+_?pOQz(zXdfyPpCp~g&0YHJ*6ze_eUTf5qJZKd7*sFz1OHyNK)(!2xm37LpyprjIUqgenb#-&*a^Q5e|TawJr?P@#b#4c~k`q=~$UH+~H{vM57KFF|^Q<m>{0+k)qd^4pAq>(vEmT;9lUII~CFBaTkasWtb~eSidO{T5-|lW*npkmKh8}$k=i#lduES!6iYG4<g!h1_JfXMTN6hY@-WHmN0xe;L`Gz2l4^oz+{25qE{z~$x>|6op_8AP=($ya`&~AV}^T2`SUM?-uhKNJ(r{r3vjp<?Gkzj#PXzj-@HVk-wXFqlF%aDfpi~OFTffFDHYwPbUONkudR<wn})(PyqL3QG@_3o49jRoi27)wI$vG|d+$N!hKCPgbsConz;=4ohsYpaYr?v|jM8CrA6%O057Xp`F)$W*<syJ<1~O)7fJ-sw1P-znJv9qa>Hrnf-H5WcQZtc{l`#sl?}%S_k2u1UWIS441t;8y8DRh^-P|{J6tc0c|FNolI=DF=98<m|aPOko)zLo!Q8)Ru_^FV<^i=B;9KE1jiX3i=Z$m~?=jG&(&<;esImqBHTQH6l<JiByDwqD9!efv2Kn6~HtH6U2HhMj?NLXa<$WR0Wb*7_BRy`sb0zAi$Q5KKX?>3sNt^NitM0l{>8=ExKea~_nh{zyI50Sv{G#ra|iM)sc#Wpp#+HEihLB+iOS|K<~s|5QqpC4ht@@xF~7Og+pHQfM$13e_I`=H!|UAby@rtmUMGvX7N#cN>qO0#dDf^TODYw!04kc`|XoW12YU9fRNm1;ukWS`FIEg|Oj9p}uE2ZZd))(?+KJ)fE4j?f^V^<pt4Ko@|!(7aIyC06U+4Gg@?vp2Q{KEAccje4ta&05ibmLQgyjuVUW9Rwf0kwJ5WvBBGr#~>}7Gb67#s)Tpd%YlU#&C{Br7p0}$&eS)6N>R!gYi%%+4q&(CM#>iEU*re~nU?Q8A4uq`I^V0fkbwWaCC%3!7J~yI=#%l~KUM-XDM@JIPhQ?RB}&DdMb~I&*D5|75?dQ^CGU?5CPeA!(^`8y<m|!vK~KLaB|^fa13o{$m;xbv>sU|Jeg|QVgp?n6GspiMg1yf5owvI?J{9OnrY*m56qu2aPRi0picaL~)wcJ|!v}3UU70cFhAZB*<tk=`B0!K^ohgEB9=qbswvz&gII1;FQqzbvU$&-3@AVe00XfJe@=YI#!gYM<vsm>V9r7B#n=@s)^uqhh!$Lfg3cNTx2B^S(=2XDpPAvBYmoa!+Zu=rGW9z89`vnxs=+w@5F@A?+wGYOOrm=t#Hm2_~E_s2bLuJsBnN)LoDr3=FX&kl8noWk}7Ex*Z8V`3hA~o7na6C07wJUCVkMu1byP=*L&u&EFQh(86hX*K9)LndFJORoy0?sbfa>J>`GHSA5g15(F*6~34P?9-L8#@>`UTqi=-C{#3y#vgx(ldrJz#@EMsHi?+8Y)XF4@tz?rW2~vm9?nJ9_EEjI`-HK^p#Lm!8cItrG>I=DCw#oMM4){ids0)_G-ahs*bM=Tj8REJhhOShXHgu74UukcGD>is}0=(@n*Q(uaoOQi>n6yhN*V{DHs%W67a5Pw|FlQ@JO2jOc;59I}RV<s-JSG|2h*DrlUuVLr$Y~cx8#`N)5KdRAb!F=Mq@kp^j2O9;aJ709CeYXl?$5ph@jNJ@0fOZg+WWzvdC;UP@2)K&1Dwd<Ye3NgkD7#H+@5R0<wUd@b*_^Zpgmw~ECoXk?`w0~yZwt|dSqHQrwNK86xwoK?`AVwW$@*DVjsm?kF*i3t9E4e5VoaS)a$t7jlfk?hF+o4(sgZT8$9UO}b^KL>sv^WBb`mV}%QBXa2_+o@uyNDr+HbFS<OGM#!Y%SW~T1V|pK1?kr{WBXMO!uuO(|E-ZO`GcYpo;qu_av5Yf3Vr+r7xfCYOfn;>EjRwq`>8=QqEA2oaO8^{bzlSraL0fI<@5pSWtb8;AaT?Iv=A)DJp|7~AOSEgLZfXzA9O30<(B;iD4ihY_57e%hWL#wWs)hSWR%M=u4Atbfa(fNA^{))Dgo~E(QNdDkaWqgQ2ebc|GVIe{QNbv$uhX=8Vdu+-|tdgB?kMejK6W42aJ7Ta$yqRi|k;Wqbc%tXSE4G_w5K+9ufi`lhCh#=Fw#e-D;*ZGmR&O$r5-y!ZETT&1z%AGHEgx7X=sx8xbm$?Q}Ttx#T#<_i?x}57xOluRY9h`7YJhw;yE47<W86l%U2Q^M#9XAg6P^KkPYH)Q1BjL?X=w*u~VGs$!b4xX_FSbLoe$AymjsDyj603&y2Vg1wOeA>*z+o0(a67xbKl#?cf5N+ga1`5I!B=f)wj$u^kPkg&mgOhVR`d6mKh(=p0AA`)~}L?@;L`rFC!=|%F$>#@0?E@@&)3Q(*FasE|!2qE8Z$WQ`0cZd*084fJ;^?Yw9hEjnR7o<7DL~9c1rq<z<bWR#l3KSYm4FsCA=`3{&urkhQq>_trNW~;+m2=KO>syxIK0f-wgVsPQQ~*&*M3Y#oa!RnIk~Gb-IZd<SKG?g@aKBftNQ%1+wWVt5v2V#+Qz>acZw)Rjcgfoss{6+-l``AB4p}e6-Dj8j^wN%wc$=9!*Yb;URm5&lFVwF({GZjCN$9**UGLc^XPV7hXM67%rW2;k)R=<ZsI}(nm`crqD+&~-56XE&SvET^P?l1S0&yT963Ix&ELAQtm&(YTw3RrcN#~q%epn|7*dxQoUO^ynmTnTFP3nYy@LRVx`M4Ko+MF4i(MUFN%#6VTg_?@%K!6}Yf=Pz+v}|UQm`eG(kgtx<zVceA8k^o;i~YHsl5?qJ5_?anU%%c}8Q=e3_KGgEsp`l_X&z9jHObVdP-ohpXqDq25&3X1QEfON-M3*&e{$Eqo0;W42_d{X%FDaCgpFI@#N7s3!fsD8zZW19iCP5=jRH&+fZ~vObADJ_MRjD;x4)E!h4L(y{I00RDWB4yb6TKM<;ZllN~floiZZo?IvCTW=4=S`QI*F5i^IU3nzOVIg{t%fH9Kgf6$z@Ey5R$ekxmvhMHVn7kmuZ(W`PA4PKZ|6MTHKvC=9ybVxcrMtx(nHfJj8sCWwbd_16Jv4OCcY4saA}>Kqvv(E+0m)oO&X14KeZG(t8Z79fiYM{yun#_02=qX=l00Y~AP$!w^c77Z*K2$Yfv932mi$5j9}uH1oPlt?3VXk0Qrbp3qVhtgO88*EZE6btv79k*P|vMkH8y8kaIH@*m4O5cC$;(X!<bZz@<m(0@1_m3OpbCxXs|829r^*T`BvV83erR;}t|8=irW=lW1>%Df-A7Aphzwi2c>&+bZiu(F@Eyo@xLfO~#{7Hw<`u=b0L5?ite*9+c$oro67m7l#KmOPQ-36hPEIpWGp3Yt!`9IM8nJr7cz92^luP7Pz_Z2tpYTS3rddt@9ep~BNK9`rgo*!Sb^YAaeE`RA9#(&VS=zF!x3*>o*9bI${y<Ix<Z%2Nf=kECr%l8im<Cg2JB>E?B0tg5KvrqsO7?#RJ@{l-|1VI+1`5sO9ZoM*~gsIpg@GqSN0$gfgz}u-0A8e5F>jsBx#{mgCX4*UN53A_*mEEhsY88s4N4J!~k=Q1UP^RNqHHi5$c3g}Z?9e%o>4VD*h-O;BI4&B^n$tCE2q@eYLOrhRa<7!$bc~m6;-h;P9YM&}<sEkCkXqiQ<(y^n&SMQtTs@<?Pzlb+4aj@0uyOn8)52^VwsqQ@0L!;>=LXhl%kbJkR`ll&{?<B_&jXRB(=_!uYdutXF&Wo78xaD`F1Qo-a{9b-RZbQiSo$m_-A(7QKnA=MAlUL-!0%$0nqW1ly?+=pw^^Fcd%GFIN7Uv`yI6?AC;||r-7G)QgdKD<bC;@uo2VqxPO1RfYJ}+DL?pZS@Pu`6P*@<Umv(24gHqug^B{hQcqll#_RbZM9Nt-*9d&Rwcit|JYAi!C@n9SaSKVqms4~cMQ>DImFAt%(lwGl|W++G1git&wq>k98-kc!iDA1iMFns$S->q(ThCMp*?KxP1NQKwpPF0Fm*Qet%NIlGbSiH~dgaZRM0965E5HprMTP<RBU5KjsS!}1%R1gwiszD7jw7Q&Xy;rc9M#KfaV2V8vgWypGAYw(`{R2(fMKf)JfyFoJO)13Nk&q0;IN%IQYyq*<J3u$=c95UY&k@;L4dZEu%))Oc2kYv?^}6ut^^_F<S7e%sn{`&SZ**7V*Q9DSb|m27((=I{(k-+!(39CyFXSf9RbhV?VU;JjAjy+3y&(T4J=vT?t_>^0#vDW3o&wb0ZX&So0gh2pitHBgX~NN`chOYqYqRNvRX2(wV;QE7nvJ6WjMl(wKhOg{dOX*}K7IUXw(8_$Y1T+u?%xMIA+4TAp}`!qKEQ0=Ce6jtEseCCCx|0}tRCpVbLgFSqt5*t>>p%s=!g<lH_jd%Q|U<MWroEZj(j`q)n$IRuEABCSOm#uQT<J&Md*lSgL@!VH1PlE(|{S{FzCSkKaF6NdUAor)-1u95^gu%Q@<>&`Ukx!BC<peZUW<vkvop4qB+tDpB&&VdgW*)&-H3&=ewomCUu`lYi6gWNxJ=@GEYI*SbKYY=<(?_`t|M@J7rlF`TJNHvX>C#ehJIx7*uu2P@b#ew;dIm2c?F2uHb0CQg7(T0q?5_h}l*bYEggNy`4wzo>^*L+tj(>ELzEqOrZ$Hs)_#vDo|lm0OQH*yo(;<W56=ZrUa#oml9r#@}scdjP2({BVs>z>2U~Y#s((Aa&EliKRQ-tv&5aQ0BX#PY{6uCAT2(|=DFo@KpZORkY0DW6*#WKJV2g?@Cc}_TYU7+$Oj!|WpE8JN0cy&41s`ats(EKF%a<^VYiT}@CVLum3Je4XJ801Fgr+%(#c}J%Z>9;wX{7Ib6Zdwwf<zQ6b)n%cqN_XDyV<vPQa%zV;mw-o808mdmR?Rt+IrqZ=hct-W&Nm@C3O5LMtHfS8x+Z3<wRF`A8%kS9vIde*U#>E7IDjWDy;7@1&INo~0%xo^kh^ljywzUs>|H53)JbM~K2XvTD<VYr`CYjyfuz=o6Q^VZWKSHwo)E$E!EXog3tIl0)O+_Wa4A)Wx_&$Ju9JmYfStHp)lLoV}+~C<cM3thWFL3w3VM6vj&+QVJvDggs%I#)wKz;`0xHsLDx)xgh7l;1|*Tm?|6PwR-@@XX(6(qV}OH6S9lJ6USKa@FQ;SkSM7?i++>-&kE=qC6peH0o$Xxsl-2$+`G`L@Jd4`X>}>w{N#`ItGnEd?eGpPkL#5*HV%=e13%nQV;DrqVm_6fqNDI`nfiS*Hm>Q)HTiM+{*9zl=lLAX&d>L-32&LT7$Q`;hkswYi~=A1%KJ7SoL)j%0&m1{u%?Z7_P0%Z66`k2!xxdB3<W+cozw=NKhiP}ydqLo#!&zgmuGXF8Kwv(%I~)@UyvMC5yLH5D*u#mDx)-G=Ksj8vOYrI%U-Ih<DJasSQ85UmQJH_qHI&LWG`AavYBN%-<cp>^))R4I7YbEn?3)Q#WMdt?sCs$<JcWfNXe$^ZLXy+TyY7MZ&@pdQo3;$sNF=Gwa;9#kl=n>zC3|GKMNo@voNIE8T>(V#3gr3p<9ks<?bwSYu)A&zodZ#nE2_I<AW1>B1jemw-yMmlaQq-NH{7k1M}Jn5@}$<FHxCr%3y`Bpuk$Fyf};5lahNODAd>sZy2nJy1F<`i23eY2<?na1t44+LwOtjOMV_~^qXCWaWT*B>N9Uj9I{4CWi(Q#Fvl9cnP-Q8b<$9+HR%mSz9$OP`MVAR_)-B9J{)luXYH_vx&DE*9&V@p@QxGL6R&8|p9M5QSpfo&3|2>kuw)H`kTk0~-vV?bX=<8J!>gtVFG!%_d!&=lMHw&zls^0S271QL`N6+sSNGcV?!N$|M?beW@kN5{i|CG$2qqbwN&7!!aIfW5DYUr9{K-CW^wIHdFm5nZk+>Z$C_~GnV#X23o_PBJkOZqp56NfG=Gg5kiR%k9n2S#`X#yPJ*aMGzN6*1{^-F;;87IM$g1R!O=>(2a8<5F%6ft^5GOr^90;OiY*gDwM<4Yd7RDutgWU?vi#TZ5_@=WruxRcdFbc(I77Q*Iur1werjzd8g^~sPnL!_jCxE@NPP`yRZ*Nh=d0Ju|AxiEea<i`{D_uP|7^I!;CB7ajudn5D0iVL?S!&@OX&+hPj$yx`#pebee5M+&GYSvqBFp2nRv{*N#m#?v2a*0XAgK6&wXv}Lj-0V2XPh_mQ&*b`|9old)zEW{&xbc(7`M_ZTWKC`ccd1Si;5L?X`K1lYJEz6jhyOg70cGD+sFQBMdA}Moq)aa3JX_(S)MVeeMI+EXUDAL~H7+vKxk&42iNS>uv%?*zU(iv3G^mR#<awZG23-DL<`|vjD+6?JYPAA|Aqvv{<`ylK*JEpd9fVZOiTjSAKUNkSRYMTg4IYUGC11M;dI<Qps+ANM(pjDvgdQ>%o+i!88n)*h@0w<owMAeddk}Efl25E}=Lit)s<PO<XbEK#ScUon{8`|8?TiaGWf{^h15h6wkQv@juAw)vlT+RrHC<?Ah0{$Y+LYj83@rPeFH)?w_O63xdJXhE5S8*aMdPjDXo)U?qBE!Z!mCsgqPeh9nGHt~iP(QFSVzbvZh*sPjQrxaBCy}0!4F8yfl5asZi$Yy-gvYqJ}t?OLb?1~ko=zC5`Q9UQ7kgyPYikY+~EtK7A!RU|G^~V2gOttY*J)QL-t+eS{~tc7XNmUHp!?}Y>(uQXiY2zRDKotJHegs$w~!blxsuf)7}Ov%>f5eY}omQ@E<Q8{508Gl<yTT!qysT;kpE*OYx4vPGI!s-{$ORYPoQYNP`BbQ*=2yUrQ*D*^?etN<@L-%v*>80ZPU~7<Sw#V95pGqGQM0K22sL6m~=h>n6L3J}_$TrTe!o>fvQ|$~a!=ovk_`AQw4&{M0Cn7BuK|974#;1EZBRGn-D$te!e1*pJNzLLt>^V_w}<M$%ImfdHpCGPi`Za;y9*S3rq8kPl8+EE)o|a$z)qc|7VB>sa>~dY`r7iNf#+nS$y*3nFRC;wVTQ{t<L{JWZpTKD9YW-H0@!5%(NIDcwkT0`Mv^0Iuk6_L4i#TkrNQh{ISWi2KnWJE=Q5%)DhZls0_V#%S*v_$sF_pK2ze9jfoTEY>!ySwap7$|s_)g&%sYAP%_M3V}p2@4RFd)9=@8rZZbl>61YHiWNHR7Whp3i#&ius=x%}acO7|#b~X?1F<}IW?+WjZI4%H$VHd>0$@*Q_jx^%w9lt~r;}M%vH-kfIb*sAgHA7+0r2pMN057Q-gfGi;uYnfKu!J0Id0R0Hq1<a+~qaIZ5P&a8Y1t&J2@1}P%V#if^``pq4XLk3mKO&))7xt7tYw8l={VQO0|@flal0YUDkx1uO)^WClf3B<xQ1Uay4u(eO*?=r)=qjaiH*k{xDas+se|axaL?Rzqi2Ht0d$2JHWYK3~?t(t8Q`9Ipfo^iQGT}+dj{_YE3DwZF6q<yyG6DW*MpfGVV9EoH37(xd~9IXxkkfnd2rM>Zmsh##gMomWV1x$(BW?LmL1(pE>1O>GG|enfXwL&!q)#IiXbVVY`zp#zaFhR0|ZL&pZ|_>@1_QNKN6(&ZX-_1VpJ;M^;9_87RvpYm=&O(NarvcX2(QiBq4Ks>mVe9c-CC5;tt1^~Gp^MMo5ClA>CFe=jkAuYlaWg#dcAsIdCo>2Ym?ecM-^TwT9aCCcg@($v1Zi3($*lsBPHP?iz<^aZt!*>+=E2#6$?wC%ed;D~k&X>o`f{|{7x(p14hj6nJ(On_EC(9h#!?Jj;Oduy=Ja=%-|gN9t`-7_kug)Q%4fi!TKh5APD#zMcK_B+?XT{{jp_1O%zd-5hTfDsXJ42->4XqQDuCB{1g<1e+`u&6aIFnBQD2aFk{Ih$y1oU055!qf(Ng%2pE6FD_qRL2dpkC7jaCVWYAw!1P<ieqgM{SRiy0U$E+tZenH6~2ek>$xNA6f*RnkE^?}I}iM{5PeR~eOUD7mRoNS!s37SYj+Al$fwH&k5)VgYBio*%q4$ZxvpXkr&I-Vl`@QD4*sXT)|OS&Si)6>i2`S*-3C{}&K@7sG3eHh!~oc92-{NEEd{E$KY&E|=!Y+G)w$ujzNHi4UZ}VGWZ(;hPRr?q55GGO*H)z_8q#yjHvI9sC#Tz#Crt%HUR2d-iwF*2Adb892s;eQfm2EMM74$#Q2q-5K4J+ZZ{7i19+xxO1PPfcqxXtTem!9k--6=>on)_^_YC~L4;w9?8)WjxW1O5qGY~{*M*?vKf2|I`rCCKtL9Vyc7BD&@X`KVHjh1oT@HW}<FO<@A^{4pmyf7;G#P%tkVcMFjiNUu={wG^<hCIu}+#)j`4t?jJ5;v3j1aYELvnNQV3Jr^fEJT6(6R3p2+>9M!8x)on&lplrb}LVc{WA#KTr;Th<~V?onY=@QXSV2;gyv7l+mq8}AxqrHINK-w?%KdX>akakkGWvHkc9&<Pi@<p$xni?HNmb48Ynkyrzg+fSH%Ge5+kL=)k}$fD_Tu&e;XV5PRSM?2UNm=;s>xE!<`xRI2vPMxY1bcBN$*nIs^>j1bj!XpVL)i9NGyn`A&r#l`AphW)=+Af^N0vzz1pveqk`w@La162}1-C40i3WS|QjC6C0mfkBud(P7lWgcHuT{Ux{DaGzv@%65P1pDf$6r<sE%j5|D~jc@Ls;DT_h0SYy}cFe!uEH@~<^LrQ~v^NTO{j)-Pax=|_{9l3$ym#Yx4m)5ED7v?pbNH1V(3e(GHFDaR!leOuAmZ>1eKj)`RAIe-<XmtDJ#b>!JT6)D!kB^y%fYhCT=>eecku8}K!4SnJNVItOdQdmc$wQ#aXk(TQ<>Q1Dlxobq<ow#y%^j~uE9a~O^t6{%5{)5hh_#vmxF*#v&|L!qI{)W4ne76c72W@$>fSgCJ1_Ei<II`j3vRH-8_-U`BI-iS$hKuz(xm#mfPtpO!8W+Y96h%^nmtTSYk&Fl+`w^0H4MfE$1QxAF0Qo+9h@!LsO70)uq9?a?*d~*M<2AJYO>OcwB$QeGN!obVu7FhqW*X=Or%gXtv1;Nsa#iJ-`C<0?8c00XWtAcglG{M-pQg}P&JC^>e~=5*jF$y5c4JqwMA@&^vrc_uRKtz%fu$+&qQvk)=lmdFzY*Df@eRF0rjwqJ2|HEA>l?@xxM6=-8%~HFrbYOul4RM69IpR)JKSyvY<plmh<SbB=rC1`@-fSx%2#tZ@eaO4q$~H@WBLY(CbW6!wp}l;V3w>07^BdV~X^-?NQ(fze=rmdCwiYbB_Xwc2#O1qiQvB^#&o4wiZTIFE@`(3nk*kJ#jbh`?`qo-E^j#uP~sl(Y-4>2A3i+ptsDmB3RZrS>nlY$V242-j9f-LX20apb0mUi~=HY0I9f8>FjSVxq%PP6@P)YQ?Lv6hUSBn3`I@bEFkU0n(r?^teQAl?qio5CQVw_F$YS#ar7{J>bWf6<U@abIe-@>+a-REdzM7&m7li!0s>;k*3o7XL$xVmVI_|)p&{GxN%pA;YeUyFo}=^<424^j(zX)`fYx=SFeGET_$V_@JFEs`q*_?AqibZN?9B;UoVbxNi3Cg_9VrNYlj-W%Zc%N9aS@;3AlYg%qVU6*doZUhz`vlA)5NCda>2i35q`Vz@m1icn?i$U7%^l<kJn=b#jPg-epX)AYdG*!*XHgOy;YhVNXcKEr%n%xZgreXUAc^rDkwZ9OjnxK`2H<qF(|Bw7(L{cz%U=-u7&zC@dYxBM5bka)h>%>zW550sP$wO{cALFm4qS*LPofcy>Ne<l{;lKY1OTOo?*h#!1xoUW{_EQNG}}KDrtK7`W0Fb;5rJSow_)}zFNg1^5H+V88~Vpk>`x~ASX2;-?U)hYVQzM&%8T5cm%9rlUKT<)Leyj6+=B5p#`wRbQLr%QMyLxZ?8f>AuKj~5W2tm9Bu)f`st|``jD{yN@km*oVqeI$LllfXif#e1{SwaRc@o`s7(qhg}}rfIM_&Y<GK<Wd9X&#t2hao-bUwFxevBubT@{@K%6G+>73b6b9riP2>1j2Zoml-GA?0knL#|q&4lJQi|53bOC;?zXlVyfE6|h?_ym<^la34lxuj$>yTc)Rf+e;>yqT)ZWfOnLo`&<MRou*Np5=cqzlhI7tKD!HjGSN{a)frolScs2%<eJRZbvn++I{at2Li4OT)M-5MS;@z$_3ov1Cc$JuyuT+%W)ld-QV9TvW^#XxBT>z#M<O_fga3h4<-~0yuUME4ce#&wjJjYAhT%&QOB5d)nus}TvR%OBQf(69SePko9(KVoa+Sc3~{Y<tkT+m$XYtTw5(R5VhT4}*FHsh)JC(cI}&Mg7nzU|p~h|9MUcE?Dk*)GTiO2Rej+Lj)-{Jvn*6EiMY-t^NNMw+0{oAB6=FlVP=+WyOH;4>1zN7zX8)%ubZTpkr3H)kb$bldfp|ux?+W85TwW;nH>hcSV-4f`OO`BA-S5kO;o3NC;P=$jkBBH$kgdcX5Q3U+LU0$Z$8~HKo%xc>osr%Zx$kBGftbQDg_Fcwg!dIZWqOyElLZYWAI(|6Ri{ACPnA8B+N~VK4wTt6Y={XVQ3)(S)0B0<vhyXC5k^`RsGTuZA_*bma@6FMh|}M#+58dof>6{1pfL=b$pwIy!JyUJv>HX4n^m!vFS^D1u_0y~VyoT4053|$dp|KmnvQwtUUl`M^eKu`9tPfR-@yiWu(RSCXJB}qhANXibL;*%HMNDDlA4RY3pXjxIw_1WkPu%bnUUxjFmtldsSyc48f19Sa~4MIiCyAu6v-D$Ub%AwEsfHA{o>h^%pn9@Dk!0eK(_fzFsx3rEr6}Vjf?_99U+7~xt+o!kC|ns)w&;z*CpFr{F7+e#sf$T0OW-vC<QK*?TFpd1fA}8OeB+$6nI3HoUx}W_)tGfwky%a>94AS?cWbQt;3SRb7j2a`A3g<_(=ixn@}*Ul5V2MKGV?nj5a;Bzr-Fxg$rLhOfRYnKg||Uhk|edCGRf(P**(|ZjV|mabdFxwLdfRzo9psyjzhX`COrtJaF29ggi-Wun&I(@X0IjyvZ5`%C%jBlxbhIfQOXv3)7Nad7F*-oFHfPXW*?B2(z3%)_f%ln$e+C7&YOnF2^)wR$umH@l>NrBI*vBD`K}FU;N5W>B7Q?7Sh7|4L23|h>8S@wfP&S^kTqb&kM*{L}To4I8%`Uz8Tb_x=stTjaAjTA`1zFT-;o(6|XSx7iFIwzrX3Y@c}7o$+wg=!j19Qc<@)3TI*T$BW${Pfn%EIFH1a~o<LM_k)NNGA`gZoGaPW-QR-0u6B}0Mu0<%Ms2i3KXp=$FW@0AcU1u?<;f<tDMJJqYFubEurJkDfcp1Iuq3mYYS2HrX#18plt6v1bmR(YT%i<K610~LKHp3>Ehk(9)d%QEcu3NedE_WyGD?7s<r6)921zpQ8EGwM0(|FF07EPQ5;O;`#1bq=-4+CW%ZyOB3K78~{?+fh6m|u)#TNA3TkRs=fOt^N7p2qBV?t$w1+`h@Uo|ak5you#wg$fAL)w_Otfn3*ULd*~U(h1@%b2|HF3K)VT7*bOnU-g5>Wu_wz6pzrFW&+G!(3ACd%+7hunn6r6t<w7n_1GI$Qjt`mOav^h#AT+f2@Tx@ax@Sk?sLT#gccDIW+O|_KGH`Z@%oLtzu_Td;z||7fgkFj=UtZbsXWG%e|xjWe5&~B2zmPKvsM=v<y~mtmZ~)gR}<<5@Gb*9gsCmJ5~}8eJ8KO)t|&ENI0fu`bGkoq_Ydz{U}lADd3>|iajz~d)y6Gf5|s=U*TclkO&~W7A`qFpP*1iAJ^n_o1m!_zNW0NnvTIk>Vfv8}znA6os>iRWf4c%KF<>MnGBq^%L|E);m-=8Dy8U=e_~n5B1u4ERxM?#$>*FwMS?6Onl&u(tu+xsf3f8*yi1AI;IaPAcvKD-vAPAsE(+YEcM8j`wXSWIX=8#~hWD0)e<IlK@Cx?!ez0c)wLUH|iOjR0XvKTNR`rU4SmJp%CahxQy{0cD1+?V47^_^w@;J<0}HE#BUaa;6IHP?7U>cYmupz{&QVS3xBzb`2jWBY=!yr1rWg;j#fVK<%fOBprb{0@md;$^(96%kK(wpc*05qZ5bVtlp~sBtCwXxBsU-Kx3k^O%{_o>m(Scgtj!7<%=M{b7;%Jj|m_s-FZlY#V=|k_XD>%N^jHOz#Rj1Q0<!U?L8C^u`;dLqye>LRYN-DQW2)={5mZ!O}+Raw{%fNIF70u33+h8NKk!n<ZxDB4d*mMKS_@np1Bk9@dU9Jun3a=@A2z7^QLLl;Vg}6~3?u0{J&Mp{eNQEksrrB4(GCQ?EyN1;}Ge8Ub&NxH`Q5tSf!OI;3c6>hR0Qel0YQ)jBV%C;$B+*1ge#g}s%zTN-sx^hFHA{@RD)n%AFwo!D~;OrHfGVEa@Q5VVH!mqV_b6lVpI=k+AV8m-eO?6;Z5(;d%`HJzlnrY*Il<+5gRCs00R!J%qR=>i-7I~6{KxnnUYX?9&EY_{O&YbcF(v4B|TMe)N}y3TSyB^8XE?D3lzB#~Gt%;Xf|&@Zv)iVuC?ss%`T`$2IG+6jKNtT<ePmH36TnyWO-V=8y4^LIutAWCL>1L7Nxs{D~245@lf&xmfRUgP9&BF+&UcKWGWPq<@hu>o<SM&ANB6LP^MQ_qI*?<SXIoHl5vC9P$VD=c#u*D5gCPtp?ZN0i5yN5%UQqYDXL@%AtZ48JJnA~1>>E`jXZr3To|ADz;*f!<4TR&!^chBT=2k%Gv$sB0a?;mY!%P+XI^(-Ju5Gu`d^orXPbPrOkop(2gSQ**GKMTkdgia<?P_8ktRM;x`iph792{mTNHmLTeISaocg7MxBDS-b8%x;JhEbYIiZiG!R(K3T@XC>H4wVsPF$3aC|z$Q8%rN8j`IS}zNzy%Uk=h_XYxyp}AB!22FUzw&rrBk5xZygD4#iWNi1g{iqp(~<v_FL9Y(oHs+WZTA?s5<wgLF2lg+6}6e9O+1Qu%`W#uH9kQ&<{gVC^;kvAr*zIu1+wZGEUr0Uem=sZP|07%K!D%=zuAh?l82x~^@5x%8=D%zivYL<Ahi^6fwP^YpLS57JdYJD`lCA^Oi_Sk0O;S4%=X)TKu&-Vv+@W1R2sFE!=?cACV$I>#(wXfGlqMR51WSe7RZC8lB6VNPOodgM~tp4V%kpAyJxX>L5H~sA$RD^<ZghMA3DL&JyZ%T4VC1M<<G<wJz1ElhKii!d@vm|<O!*<(2vyr9`&{>T*AvkR^a@T5h;)B#k$VYA^NF%7Jh}FJ$^2?V8-rD56OXM(R(Z&l_%HzsAmn-WT1NqxD=LGb*<a_;NhQN%A+<a;F)H%qxXlC;@{xY)ogaAvDBJ=OC?7WeD^&`CA`cm1~5D-7)+ep<dRq{Lb8oRt}}2&S4Fo<7hh46{NHOaaj#PklghM^DnhPSUztELVgax1QY^#(IjBFjT1Mk@I#u&CIhBls03qJWOw4aM6eG|?Pb!QcwMKBJESRAq<*dYMKX}H`bTpH`NQ6ux5sdq~{1_-S8tTekjZT)J96q0tL%kpKc-Nto49D{^ULQ$^&{FA5cb1u(98fMqcL4&L2}cp3#O&`(9K>5r_`NkZ&(k82CDnYf!pHR*$lKHT5o$QLsaU~}xtzps0it9;4C(OTM_cI}u2HcIvYPf~wS;+R!62jtKtu-Er8p(`0n2URv2F9CrJ}L2ZvtiD*0&{~G8L?(XnFh)Pes2NqId+7b%p`K{ZLPmjP}pm6wi{LXtLtLm>-Kf&oy0eSR*%s^FD#+p^*IE(?P8RO5-e~O0T0&VQ=e=p&4uq6R_yUuMTsp#iH%TARNSj3N1^7_#=;cyFD?;qCOhlxQp`R^dR{fB#l0Sp6d)Adh7pv!MJyco{c5~$e|atBmw^V@9c1m#i~OIiYp$gjs<D<8U6lg)P@+dKLWeQl7u(|FABbdX0oNu2X$N}3$pQ`E%q4#f*I*;+utBB!c=vU{J?88<ja+z(kz4u<B6PcH5Zo|>h2@JEk%+G@aueB!tnAsT|u3bBzo3$7I2Y~LrO4-r&MwVhTUIc{Q7wDW23{aLC^LCMly~I1DM4etUikG08ejU0khj)hHCN#*!Ss)k2zjgLj7v-$7!dag4NL#_SB^`?>m(A^TWD)0XO)Y^2Ua?c$ed)!Y8HbPHtQBWC*Z3f&L3piYwUkE#P(t_cq{caH)ymJ@o?$Ve|B)t`d2WdbJEKiJFlwA$WyUMt>5(kM&axPY3llD)rWz(La+%eV7b9H<Fb}YE!<tV`{QC?B2bO>dq(BvvVx0SR#NBx0_}WU3C?u5>`Q4MO^f<@+;m)If|Pzw+{42){GjQjE0Kk8Vg2Zb^cUPo|(mQ)-0UQ9yHUGPXyIyjRIJRrzs7{kleR<9Y~Ro;RsX(zi=hbBNeuRwlNgPwW{(OqaaejElD1kgTS@f&L?{)>e*q?8tU8C36=)6=T(&PRyqrwYu|~ZA8+e-6fx`RZk3c2snZ9cIggNjeR>^l_M_uLD8Aist@_1*GswSc5RE&|z;A_>GzaFe*u$1?W1K~8PLK}$7}SdA>}A)C423z)>7WESTyW-YxW8Vp>kAwf!TxM@&LXIoD3kgjZTHch$wT=CdpR_^orf5TU>wsNj9zoLbIUIoFPi&7rzj0c6FBz6i*}*#pU44LD(u{0Wh5dhXm@=sKmu#N(+9%@uUB%!=%*ms{-kV3K_HAk!u>~vQ0UE{t`(eBQQwePgs5}~8)w+Sw!HV`=(uKQ8+dXoK{?rFmMl5l0wy6S<j?+olOUE`M|2O~V7oip2)lH<yP#E)DF>6b|NGMle=Bn;OWK+jw-xLnSldDrV<O7Pa4T{>=~Mp{JxhsoXr5vITXyU4hlCg&ZXfe@xZPIZlBbJO0K?70_~8#YshuOQ#4c91Cz{3S4g*-~SUrPE!Q9;)veYj9->?m0DL^MJRxLBrX~xdkEap;a?f-m1;vc_`LlhT-uNJ*iX+?B?@i;%6D8d`#pF2QuTDi@yq-xgKS0_e|IEGDm+1ujv*%j3cqO`3_Pu;SeF4a^t<&Cv$YxVd}Q@;S$5VNvkhLchdwUXGnGQ>4hMi_{<-o|O&J}!iBmZ6gGt~WmMArV{&;bUXT&6Mhn%kBaGp7Ztbz*uOqIOPJ0JC>9-c4HS?C(OUjmPpJ7uo>JqE#K=k4kj<yarKJ-V2MO*+X_RbBJC0{E7>Por$JEi=1pK9$nlX=x^heK18F?0^VISU+@y4AqCs1zPkI>kG6RLEB{Es+$-bEpV8^MWCQT_UpqRn8kaec9*{Yj=eO8zfD_R;nT#zE*3JW6msPk^Z7l47n3}<xs@#s5dx~}aL-f06@7CP#l<ERei%#^s1c{#wbXp0wt&fbVf+;;j+I)v~U^jY5nc}4|iFS}nDKk9H?e9ROpG(Abls||SM@4i5?VRLHcfo>TB*<dEg;r&;yY`C^PTmXV;C&$!Gw4$G+`WZ*>rHb?}FEkIiXh2foIc$)er=RE!|5VX37!8sVjf<no2G~%qaGIw7?AN7(Jo-!`(0V2YcdPOKYX$&@zGqdlmz{|;rZkMMFjCLE^X(O!E2RWDhJ#5Xc2I)#w-q}GTP<6BuOo@D**z?Zl_o^tM?y{uSjK}F`q<0?=+E9T2Wv8eS{Bq*=2Vnk?R<y7AmdTs!{)i{!vTFv_@B4ba3u#03W3V^K*;WEI{S7yy`cjTR$MB~D5gA;Ib{1c(UmVh_A0A9La5#UMT$6jkPnB@pJqQJd0JD}z*ay}<MCqOC3vH5KD46Zm-UhenNaHDHH>#RXl|Jba$j!y{Z)cK@oV6YQ98_0KTRNHW+n-6&Z!M3(@Boau6jEk1Dfk1cdK0roo?Y~_#_4cy_t`yu8T|_o>aSDogd@VHze(2*o}%TwDd(=<`Uwx8V^=~2)tDmK^deUvMQdUqz<OZcu8GC%{EQyva;sH2G#j#IIe0ftnQffeE4P+K@|a%F1cFyro3~lO>z-EJTE%av%Fdbo&94A#Dr2>P?7pnu+azr6A%0Ub4IBMsoy$XKSW|AykURZF)h;>qBTA#U&DbY^NLW&t~OanG=k<ruujy6g8AqDCmpv+YtaWEFYQTWa*tW%xo2sEMaonxG3U5v!!gh1V67bF?22F$Ak-<KnwqKp^*jTz@&s?Y`GAwqO_Xi^{8R_8&r+kRB~vwjoi&u;OF510Z;=TWc^biM4d%%y&hQAJQC7q6SS6b50HQhn55vR}S4XBqdgPch$CNs*$5@_jnVwjbT!=MBgzvPUDN?}RZB*-zFzU5KTn3i5qcReCKU0ng0*9Y%`ETZQ?CrjnGe<{Y1dW-o7Icu`hmA3|&r@U`Hn)9(N`EVm;wq}PJ8;72<ShRj#|Hvf7>FOS0vrD$7bp9h(HK*LbqX-Sj)%UbDewpOuaD6D{Xo7fu@|=^fZ8(i<TX9FW*2NkFiqS9_@hVbV7PnPD%v-@t)KI?URV6Bov7`Y$N4dxMRS6_HccO{eyk+*%Xu4*d7Yu<C>G}qi1^8O4J*_&J&tM<qkk=3X_flt>V#jDNHnpSQkuXI9)p?K@bN7gq7Y@1d6X8~%v*n?r5&nVDAen}=<Ri-WRsd-;5Ao}>Uq;~P@?A*9GBc0iTA!JO6pkKxSm#{R0fItXEaHa1pp8pK=}!utasGAmgfb~sYVCr5ROH2KwVAwT>}j+VBZ3ezQZ7bN+)xE5L^1LXyT+Wdg(s`aqnw~P%lUo=rk9Hk9EqD%7>?$K+ZB;yX$-mk7BYw?c<RKmYN!X-(^sfXCwSm1#ZIVx&6aS*f@7}XeKWn-SS~gRf#=tEeVB@W{lNg;vsPhUWnk2V;i+$Bipc7x(!RChl1rIQ9*5}jiuPi?Q&Axy%lh;YV8yy7;{{3Sel4vQf@}~5uz~Exst10lv$PQ6`S`lGV<t(Fk1W~H+Qm!i~U)T=8(rdB#IZz3N@o|=MP!6t&7mfSf0{t9%~P8jqM)=`bXTc3WoDfuJ=@zn#1<IrWgLGHIDurpi@%hk!w!{W*3TG4P7oMQ8TPKgR)E<HVu%2GNPgnP-_JcPrPLd7=Olg8Oe|o@GD$kR}5>xc`mIGZaLuP-t-xr7f+ghg#hH=Q}atUYh<|?4*%ipvON;Qji##600|V}@`tjD!RtOqxGZJe>aaCzmk)I)ssf^AgZSEU(<93JoVgOlH`kt26WWQ-&0To7SdWoB+ltfswD%7h0W@sc8@D1vh{unB&BsBTMTrKyH;b@*6z5U$lTbIomdG9LGB;<(LZ9-)RjtRe79q!CK2fcPu5yxz`Uo4uTpUA0htyM`XEiH$F`;Cz0xu2(B2(B^MnHWCDx!gF(J9~#fErTH!{mvlLy1ELJh62bsnKG|X8rWw@RJ60OhE&lAiy-RTgvA40S{$3n3leYw*66kOoSwc61u%1@Wb;=F!CzLyj-X*V3A1JRaTZ$$7Sp)FAtgBn!OG=ICx~?q}EMR-dv+hITpeSvtCZY)arOz(sEg4EoVe(U+t9*w_z<MNC;O4C6Y~(x7xCVgAfESJw<Z^{0}tKhqtqUoHGJkos7ajl*$DANbgQ5Io%}DnWPg)YDasny{)AMNQ+Go-@Q@so>PoYOt;LUDN=(&@}l#Q0|;HWO&NjMq|Py0CM{uWt(Cp_vXm!!3YD{)`9$F&j1sH>_F_5}dH!D}zGAeSk@45Z#Niuwn0^;60W;6anh}PJ5hrbee}Caw&Sp((b9&s}JeM~GY~(`V<oqZJCt9-mG0Ec1_<^WKH2mFj<0PjwdFq#uvLnirBE<;b3bf{<8GyrN<Rf9KBf9_)?LxtUXa*hqU`Y}auCb@+TJ^w86~d|y92sB$Y2^-;Qbo1_Ng99EThx}AQ&!7EXDz0P&><TjX&@%{)#**e1-t0Mh7-K@GyOiSCR1L~g$ssJX($=h#TfiP9Z)z<41rU9AXD}!)CUCQu_Yp5l*2qItnVaZyHXCwB53A%dREl2I4fq;qhx+iR7i9s1Dx|fiZIIy?D~`w8Cx??_UKf%MVW$UOu!|p2dhBpr>Ib8@O4w}-cUxRzIHXRZ}xbz?5`C8VRi^|Eh&^I;SV(HpEXDQ`s6b)*Czx2sBSZqx^$?dpUPfoDr>Tx05Ie#TQ|ax)G`}D7N@r(cTOhMR3tw_vDjq%(FEOf8%MHzQHXe{+ZWG2ILz&O{LpUL9Ysbi-rJ<7HQb8OSgrMe!YG_~!cw+0y85RLTC&G(a0V;CFCM0|y3fr@Km<U00Lm)t<ZAE{`*c_>SYSd55?~RfEw)Qd+4fF2FcG$h&{QQLni)j(vf*fiFIu2%E6Br>u7RS`&k^gO`&gFqOpqC%X4RnZ=ggno-load<OLCN&AYWoZy2uKO0x$4jPK*yzyF1NN-vh!<Ic$)t{oj*lGAn+9A@wv*+guE_`E%x?%^<?3m4p@btvb{rW$!zv#c<u7+oy477C~o7@CASus^I0UN-Ki_VyV@JfSL90v8gVV=!Db43EGESk)q7`i!tJ@!p+aZzVFP+Pm&sgcE!^<$|TSSA&Dn0>-EWvsf`_6FjZfLJ6XGPY444lHuVE;&_~c9YP36v)d{50VOm6bDZEpx#%o_$n2$w%<>$AtxD;ToUm#;-Gj2-Zl?oI(*!M8KBZ*@P`eVLl7(!n;f_5%Fw(68$BPQ`r-L-l0?@PC>u=<y@zv`z@m`ed3GB3VZZ<lUcS1<={s%$>fDMyeC6kvCjH~jxw7oLXIoLzud8Y4cw4l|3p3~itW6XI5ak`gjEF{kL7(2^pJfwd4R2$kQo&4>@B!-CvwAluhzVRKU@jqmxg!i}G2}V_9BxyMGrjw$X804a~V0GwI>+`Ib=8lw(tB5;UTWzXf9NNsbFQUmnwee~R`g#8+GtZ%f!6=H&853qlcR~%lowJ8LrKg!5lP~gz5|%CoZmRR#jCMs=f4)d7H<I}j;za+!AIN7k2*`FIyg01@4_8FlSSi_*9&#ANO)r<7R%V%9neJ$+cGBw#dNz<ObbH5)>S0~5u5~ZGhKlExjB(s>0gj@Y5v^*w3Z)p?TFyAvx_+M81v_$dUMj(=%1kwT>D=k2S$IM2KEJymf+)K7kaH&?uBUU;vXmy>TV}S54Gd(@I0gsTFl5_qlepW^Y>QH8afW1C6Ha*uiW_a^tG<zm7=<5U6|;Wi{wsjF`7vvS-+J?9p}q!loQ5BQ^^$cS-?b=^Ugi*EvG#I|P&cN$K>-VdXfS$0UuNH=F__}7c)-I=i1gJA*$6+LDw#H}SUmKn7F$&d(n?aAt{?+}rnA|$`Qai!Auhn(mS?ZzcDRxsN8}}0on#d=Wqy6FoEw!`zrO_ECjJU%P3zK>Ypi#SEv0jQ;U5&8dtgMCBd7LzqF|&_g#|mjn;gbe2|};{1}6OLLpp{ZV*e)@eYi6NVAn>Cqh74+2X$u?`trwjhX<GP%!N<&<?hcF^nYH6Nsl0yg{n;sOyNu=d(mtJ`ZayVgoMTUf@NX!*FJY0>t%s!!j5F@d4kf;jgIUvwh%*-N=15_(0n63b=yhU&lxuPT7PA@vUs)WmcflNGlHRfXpYvTUkyb)w2#JSp<u5p*rkcJjJSarW`7N$C?pHy|FBTM&K*CI<TI*QtvNw9JAMWu$7yy!V{lm3!a?9sJ91b3p;U-fUia;_*l(d6krB!z%5AgsWxtF`|D!w)NKzora23<)?>dYPnzCkZ@76Xq?si@~zUSe1>kIis7GtNliY^B)GD^vRkOih-$F%5_PYYEDR?Ke7jt;|huuyUhup29}t&~wDP{USDta)fZq#69l2>=hK0-N}8XbNI|)aYC;86s1j79-@!9`r3fIB(;z^OAN*1RqH3Ko<t&s71yFrF1N8xm7peBKy7+W(XwK)1rH+O;7=pyuZ39I%?}|J8<o&?dzL0p!KkCW}=ZAG6E~{*gs$iiNNY%f*%131t_8HKP^q{6rZn_;NYq>sd|khWMbb{F`zom77aysow0&9@PBADIZp`PT0kDrTvQT-$x-*&qSO-ApO9FIfuJZxwWwUBrjzFkl{ZP4mCbwjDtsbxuuH!V3I)adm1$#<yv8?o^VJW*Gspp2Z>zcBQaTlLM>Yfzh1u)w0io>~S8o_t4WubAZ{Jdde5f#a)<-;3TcC5H{RD)9mb)4nirWEeN~D!%dNt}@#-r0#o*Ez-o?bo@@h!~5a*`6=-Ud=IA%1noz~xu2=XLM#BC4{}P?1Q>qFT>*fxU44H*&R!Ml+#R&aj0j>>{`yrjE4`InrtU@^jA#M-Q!Y@<-g$b5AovyWsk4H0TB=jBS|N$kS0GJM<u<%Jb5Bsr>E<fT$o+yJ(1*Q534ROm;6?ThrtVI1cl*KZ32EE5QIPQzrVnX3PZAZq_sbsQqj?tndC#GVO(mL~4=(bwJPuhmKwmAPa$O&~9xm+$9rdgDH)d(Bh`{!kCX$|Fc=S;&6cgor@tRlONc3Vi5D*8x>8yiD=>Y?O<{cnOfV(&GA526!r<GHXaco(VBy#x#}GfU+&DEXohEw3+_J3(b`ze)+{=tYDOJuckQknc;OtYRG}cw)PklVhn$cj+QJ!2Ol_|71&nUh4uI}sEOu&v?w=7f@OPe}q50y$iy9V}Vw0EufN&Ixb9o@(G&8G<Oz!H!gBc{*`oxZZy7=U}p})r2?hN4`zyrSiCNmvGda32NnVPk6)|`)wt~v`{<keLL8_sH<6(i@_5O=Q6s=^Rh4-_KNo_H9HSO$Yt6JcOg=nSD_Q{WJ1dNl_rFBKGPj3kfau`PJ34@iJ!Ip%Ae!%mblb{LFD@xU+Ei#3ZMB0bOQvl?EkRREyuH=O~|nFgceo}OZe@<o0YDx*^Wd9fe%*4R*<ZTGd1JmYDM9FDD0Abl_^C$^?mppx1CP^BFAiJeKod~UXA7c(w7(^)S1#|WNNn)qYlyM7C2R9lAdnV7y7&LpsOBQ+BfR6Y!v+dWM&q)X}~5Si44eb4rE?}~^oHViMgB&M1CXi7=^)8lTD2*8;&j>qw4UIYU-1Pz1dblpjS=09rZ&$M$ABHSdE2~g`tO?w!K?pnd#$s{l$Kx~A$k2I?MKrR0c!uR@7SF5f~8M9w)9!pYT?`0f<ROYFjLF`vbV_dDL(;8e<PFg6e^bDPMX;K9EGq?p}-d|c4C`(E?Qbc@u-g_db)Dw%<8wU{a&U0&l%zl3OBYT665~kDrRpHz{PyVyPu__s|QQ~4kJYa{SUE(cN{&(lznvf<${h<ZAJX5Uz?QWbv6HduVFF{&{)7*X=EwT{AxAuq`QwbPI*2$Wx5ahFO?p2`s_`=FoHjbxKR1x#;FVSvzo277#!a{4axjP|YkuW@UmZPm4wzYgbJCP#Wc;pH5TTseIwige&WIn!>`N%=oC;zR3yR-Qd0}f~#6xy&@5Q<MEbiC?;PddJo34v)?&oSYmiL*$aE~6{J`{Sdwtb}GFwMl>cNG2dT0in9g$UwmbLZqxW8YBS{GW<13NgTaPpvO2+kAw-OV`=#4M?}{uX>r<L*R|q9yH?G4O+)ioB%x!aaJEWM#^wK@vLGW%7&MQ21hb<Mq;ommEtog=qb*{D#m_C<__!i~LSYN9+f(gzPYa^2N3+fqRaIh-8jUy*Ne+guSdH^oH3!NGEO8NWrf*^%JnI^S%4mFHR!TrLtA_;H32P4l7y}pfZdoG4C26JI3{D>d#z9pz))M5gyTU1syi8L>e0t$;*b%FprE~_}Sj7s3Q_00pYEUtm1$T0Nubg_zg#37BO~SawV)P93K1?oYQ$jS>OD$z%LAxq+7tHUUlLjwyvO_yuhv4P702v8XtBTHd>uJ0_TykB~Vv$?A90Fe@j8+s#CJD+hw^pRJn)2%Wco7CCaZ|n;dQP^c@RVq=cvD-d(wMzh4jI67)|8SO>7Cjq`TLPW+-n!rOW1}#K@)=PaV3#+v)ZMt^q#yNX=e#kWQ_uaDp`uaJVX`9;pY<xGdC}}GoLSlVyY8e1~|+nx4unc*0*fGdc=N#`ixR0SHi6)x*#lWE=gjLin(4j!R-jP)3tF20&YYT3e!7F0~mQ3q@{AaxQv1v)8O}Hx?z8eA2&x%wh&9G+cz%XCUdDY5*TU$6Fxbr6&T|4ZCNJ3W-=ps`67YnJLDSDt<Edv7&qwO#7;K<WyuTK`0wzRt(;!vvCvycnDN2x@XZwVVK-}m1C8V})pft|;5zt31ayDAziLcWA}#5FQhq*NBoMHu%sbNqG7LN{phB&C#1&FFS=!+9(xTP#S`12pd-$wy2L`}$jF*!E!Co|tk{DOFl6W#cpkpbovW%(m0q_FV&c{$cxMKD0afPmTGc$@Vj<F0pU|>E^umKh$mqV}XC@gm4sgdhmyEe~ALHzI(WLD|5803X1RAm2CPnp~#Ylt9bc%YTcFdEFWADjHZ#Nt5uGD>gHe6720(xxWqaQ$uemN=8rgJ#P35G|Udmc?jM|C%Q^hAeg%BTeY^b>#y9",523431),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",12401},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",23121},{"Region",55882},{"Dynamics",27011},{"Geometry",147394},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88616},{"Mix",24138},{"Display",29322},{"Force",30227},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109009},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",55748},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",66548},{"Rise",10300},{"Works",39053},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
{"puck_v3",84645062368667},{"puck_t3",70998231222529},
{"kasten_v3",100771786350352},{"kasten_t3",118507241477369},
{"stamm_v3",126099077597107},{"stamm_t3",132530776949418},
{"lord_v3",75949447459073},{"lord_t3",134333636298854},
{"treff_v3",134132042869070},{"treff_t3",133793338969762},
{"funfer_v3",113503418837218},{"funfer_t3",72727572776793},
{"sek_v3",112311425013659},{"sek_t3",72488774990353},
{"evo30_v3",118981452664983},{"evo30_t3",128916967974115},
{"bastion_v3",104429350578300},{"bastion_t3",100206898831469},{"btr_v3",94746701368135},{"btr_t3",112963829106408},
{"gun_baton",88602805043043},{"gun_chainsaw",82978143598373}}
local CABIN_ASSETS={
{"cab_hai",107095390712174},{"cab_kaban",80660952078214},{"cab_maywald",140693763028005},{"cab_sonder",77273146623242},{"cab_suprema",102630712020487},{"cab_kanzo",92145131054638},{"cab_ironvale",81086833361816},
{"cab_braunhof",82132736361804},{"cab_rampart",80099061750257},{"cab_miravo",81852106372965},{"cab_zuffen",134874937682043},{"cab_gelande",79428565087500},{"cab_sovereign",84095264557415},{"cab_vantor",131596442143230},
{"cab_regent",71225949679157},{"cab_serafina",136943183396565},{"cab_valor",122011599463660},{"cab_torvane",130920255101757},{"cab_kaveria",118844076051048},{"cab_aervelto",115156774491707},{"cab_spectra",136929408899622},
{"cab_taxi",140001348063114},{"cab_corolla",127139580081220},{"cab_sprinter",92896559420833},{"cab_eurovan",83424096442506},{"cab_gourami",129104825674976},{"cab_police",93973725033420},{"cab_lt80",98054237132968},
{"cab_sw80",116342543198599},{"cab_urban",117231627414468},{"cab_lb85",139407524184433},{"cab_cq89",96499182587575},{"cab_taxi90",133701872060480},{"cab_alamo",135141247728650},{"cab_carter",122046481481182},
{"cab_illinois",134761510307623},{"cab_murphy",113042586063871},{"cab_kiri",122629642785323},{"cab_sialia",110108499624276},{"cab_trinity",98003510568769},{"cab_negot",118311029735678},{"cab_chapman",80091906236598},
{"cab_ace",117717188400454},{"cab_ambul",94018149774780},{"cab_travel",97186480276457},{"cab_lct",101085981122711},{"cab_police97",91023901958949},{"cab_saba",132802444043856},{"cab_phoenix",102550042828597},
{"cab_asti",82696892522078},{"cab_tozzo",101665744889293},{"cab_kirir",129236999347188},{"cab_rod",129437962338681},{"cab_canyon",112899511802737},{"cab_bastion",100310749874872},{"cab_puck",94946794031702},{"cab_kasten",112042969162574},{"cab_stamm",112736892149945},{"cab_lord",96901247509524},{"cab_treff",117954197443720},{"cab_funfer",123170913039840},{"cab_sek",90330539896830},{"cab_evo30",133353168102389},
{"cab_zhiga",125367391851866},
}
for i,a in ipairs(require(store:WaitForChild("Rooms")).ASSETS)do table.insert(CABIN_ASSETS,i,a)end 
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
for _,i in ipairs(Boutique.ITEMS)do if i.gear then PRICES[i.id]=i.price end end 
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
function Atelier.style(pr,c,p,appearance)
if not c then return end
local old=c:FindFirstChild("NYDStyle")
if old then old:Destroy()end
local bag=Instance.new("Folder")bag.Name="NYDStyle"bag.Parent=c
for _,slot in ipairs({"cap","glasses","chain"})do local id=Boutique.dressed(pr,slot)if id then Boutique.accessory(bag,c,Boutique.byID[id],true)end end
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
Boutique.server({note=function(p,text)FIRE(footRemote,p,"note",text)end,store=store,R=R,profile=profile,spend=Economy.spend,mark=Atelier.changed,save=saveWallet,refresh=function(p)Atelier.style(profile[p],p.Character,p)end})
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
local tank=how=="tank"or how=="tank2" 
if p:GetAttribute("InStore")or p:GetAttribute("InApartment")or not p:GetAttribute("OnFoot")or p:GetAttribute("Ride")or not root or not((root.Position-arg).Magnitude<=(tank and 26 or 20))then return end
if tank then if not Force.take(p,how,root.Position)then return end how="police"end
if Atelier.cannonCar(car0)and not tank then return end
carAt[p]=arg carStamp[p]=os.clock()p:SetAttribute("CarPos",arg)p:SetAttribute("NoCar",false)p:SetAttribute("NYDOwnDriving",nil)
p:SetAttribute("Stolen",type(car0)=="number"or nil)
toCar(p)
Wanted.changed(p,.5)
if Atelier.hustle then if type(car0)=="number"then Atelier.hustle.stolen(p,car0,how)else Atelier.hustle.drop(p)end end
if how=="police"then Wanted.add(p,1,"police_car")end
elseif op=="cannon"and typeof(arg)=="Vector3"then if Atelier.armour then Atelier.armour.fire(p,arg)end 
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
Atelier.byId={}for _,m in ipairs(require(store:WaitForChild("Motors")))do if m.id then Atelier.byId[m.id]=m end end
function Atelier.driven(p)local id=Atelier.hustle and Atelier.hustle.model(p)or p:GetAttribute("NYDOwnDriving")return id and Atelier.byId[id]or nil end
function Atelier.cannonCar(i)local m=type(i)=="number"and require(store.Motors)[i]return m and m.cannon==true or false end
Force.share=function(p)local m=Atelier.driven(p)return m and m.armour or 1 end
function Atelier.hurtCar(v,amount,by)
if parked(v)or amount<=0 then return end
amount*=Force.share(v)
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
Atelier.armour=require(store:WaitForChild("Armour")).server({rootOf=rootOf,carAt=carAt,motor=Atelier.driven,launch=Atelier.launch})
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
local Rooms=require(store:WaitForChild("Rooms"))
local frontCF=doorCF*CFrame.Angles(0,math.pi,0)
Rooms.raise("front_arms",frontCF,{parent=model})Rooms.raise("room_arms",base,{parent=model})
local function spotAt(cf,name)local p=part(cf,Vector3.new(1,1,1),rgb(0,0,0),nil,{alpha=1,ghost=true})p.Name=name return p end
local door=spotAt(Rooms.mark("front_arms",frontCF,"door"),"ArmsDoor")
local enter=prompt(door,"Войти","LIBERTY ARMS  •  оружие и броня")
task.spawn(function() 
local cast=game:GetService("ReplicatedStorage"):WaitForChild("NYDSellerCast",120)local src=cast and cast:WaitForChild("Seller3",60)
if not src then return end
local clerk=src:Clone()clerk.Name="Продавец"local h=clerk:FindFirstChildOfClass("Humanoid")if not h then return end
h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.MaxHealth=1e9 h.Health=1e9 clerk.HumanoidRootPart.Anchored=true
clerk:PivotTo(Rooms.mark("room_arms",base,"clerk"))clerk.Parent=model
local idle=Instance.new("Animation")idle.AnimationId="rbxassetid://507766666"local an=h:FindFirstChildOfClass("Animator")or Instance.new("Animator",h)
local ok,tr=pcall(an.LoadAnimation,an,idle)if ok then tr.Looped=true tr:Play()end
end)
local function waitShelf()
local f=game:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
local t0=os.clock()
while f and not f:GetAttribute("Ready")and os.clock()-t0<90 do task.wait(1)end
end
task.spawn(function()
waitShelf()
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
local terminal=spotAt(Rooms.mark("room_arms",base,"terminal"),"ArmsTerminal")
local cat=prompt(terminal,"Открыть каталог","LIBERTY ARMS")cat.MaxActivationDistance=16 cat.HoldDuration=0
TRIG(cat):Connect(function(p)if p:GetAttribute("InStore")then FIRE(armsRemote,p,"catalog")end end)
local inner=spotAt(Rooms.mark("room_arms",base,"out"),"ArmsOut")
local leave=prompt(inner,"Выйти на улицу","LIBERTY ARMS")
TRIG(enter):Connect(function(p)
if not p:GetAttribute("OnFoot")then return end
local root=rootOf(p)
if not root or(root.Position-door.Position).Magnitude>14 then return end
if stars(p)>0 then note(p,"С РОЗЫСКОМ НЕ ОБСЛУЖИВАЕМ  •  ОТОРВИТЕСЬ ОТ ПОЛИЦИИ")return end
local human=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
if human then human:UnequipTools()end
p:SetAttribute("Room","arms")p:SetAttribute("InStore",true)
move(p,Rooms.mark("room_arms",base,"in"))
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
if p:GetAttribute("InStore")and(r.Position-Vector3.new(-10287,43.4,1161)).Magnitude<=18 then return "arms",h end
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
if R.byLot[i]and i~=R.bank.lot and not R.byLot[i].boutique then 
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
r.Name="Row"..i r.LayoutOrder=i r.Size=UDim2.fromOffset(332,19)r.BackgroundColor3=Color3.fromRGB(16,20,27)r.BackgroundTransparency=.18 r.BorderSizePixel=0 r.Visible=false
local bar=Instance.new("Frame")bar.Name="Bar"bar.Size=UDim2.fromOffset(3,19)bar.BorderSizePixel=0 bar.Parent=r
local a=Instance.new("TextLabel")
a.Name="Part"a.BackgroundTransparency=1 a.Position=UDim2.fromOffset(9,0)a.Size=UDim2.fromOffset(172,19)a.TextTruncate=Enum.TextTruncate.AtEnd
a.Font=Enum.Font.GothamMedium a.TextSize=13 a.TextXAlignment=Enum.TextXAlignment.Left a.TextColor3=Color3.fromRGB(236,240,245)a.Parent=r
local b=Instance.new("TextLabel")
b.Name="State"b.BackgroundTransparency=1 b.Position=UDim2.fromOffset(190,0)b.Size=UDim2.fromOffset(136,19)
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
elseif key=="hop"then if spec.cannon then if G.cannon then G.cannon.fire()end elseif spec.police then G.sirenOn=not G.sirenOn elseif G.works then G.works.cycle(spec,v.speed)end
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
versionTag.Text="NYD R88"versionTag.Parent=hud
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
local chase=module("Chase").client({armour=module("Armour"),G=G,R=R,D=D,Motors=Motors,flow=flow,street=street,player=player,ui=ui,scene=scene,ny=ny,vehicles=vehicles,sound=sound,foot=footRemote,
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
rig.bar=spec.squad~="army"and not spec.cannon and module("Chase").bar(rig.body,kit.name,rig.body.PrimaryPart.CFrame)or nil
if spec.squad then module("Armour").boards(rig.body,rig.body.PrimaryPart.CFrame,spec.squad)end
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
for _,n in ipairs({"tank","tank2"})do
local u=street.force and street.force[n]
if u and not u.down and not u.exit and u.frame and u.Hull then
local p=u.frame:PointToObjectSpace(Vector3.new(x,u.frame.Position.Y,z))local dx,dz=math.max(0,abs(p.X)-4.4),math.max(0,abs(p.Z)-11)
local far=dx*dx+dz*dz
if far<10^2 and(not bd or far<bd)then best,bd=u,far u.tank=n end
end
end
local pr=street.copPrompt
if not best then if pr and pr.Enabled then pr.Enabled=false end street.copBest=nil return end
if not pr or not pr.Parent then
pr=Instance.new("ProximityPrompt")pr.Name="HijackPolice"pr.Style=Enum.ProximityPromptStyle.Custom pr.HoldDuration=.8
pr.MaxActivationDistance=11 pr.RequiresLineOfSight=false pr.ActionText="Угнать"pr.Enabled=false
pr.Triggered:Connect(function()if street.copBest then street.takeCop(street.copBest)end end)
street.copPrompt=pr
end
local at=best.tank and best.Hull or best.model.PrimaryPart
if pr.Parent~=at then pr.Parent=at end
pr.MaxActivationDistance=best.tank and 18 or best.unit=="army"and 13 or best.unit=="swat"and 13 or 11 pr.HoldDuration=best.tank and 1.8 or .8
pr.ObjectText=best.tank and "БТР армии"or best.unit=="army"and "Броневик армии"or best.unit=="swat"and "Броневик спецназа"or "Полицейская машина"
street.copBest=best
if not pr.Enabled then pr.Enabled=true end
end
function street.copCar(k)
local kit=k.model:GetAttribute("Kit")or ""
local want=k.tank and "street_btr"or kit:find("^bastion")and(k.unit=="army"and "street_bastion"or "street_swat")or k.unit=="army"and "street_garmy"or kit:find("^gclass")and "street_gpolice"or kit=="police97_t3"and "street_police97"or kit=="police_t3"and "street_police"or nil
if not want then return end
for i,m in ipairs(Motors)do if m.id==want then return i end end
end
function street.takeCop(k)
local _,hrp=character()
if not street.on or street.menu or not hrp then return end
if k.tank then 
local pick,u,n=street.copCar(k),k,k.tank if not pick or street.force[n]~=u or u.down or not u.frame then return end
local p,l=u.frame.Position,u.frame.LookVector if(p-hrp.Position).Magnitude>24 then return end
if street.copPrompt then street.copPrompt.Enabled=false street.copPrompt.Parent=nil end street.copBest=nil
local stub=Instance.new("Model")street.force.event("drop",n)
street.seize({x=p.X,y=p.Y,z=p.Z,yaw=math.atan2(l.X,-l.Z)},stub,pick,n)stub:Destroy()
ui:message(input.TouchEnabled and "БТР ВАШ  •  ОГОНЬ: КНОПКА СПРАВА"or "БТР ВАШ  •  ОГОНЬ: КЛАВИША H",4.5,now)
return
end
local ok,far=chase.takable(k,hrp.Position.X,hrp.Position.Z)
local pick=ok and far<16^2 and street.copCar(k)
if not pick then return end
local model=k.model
if street.copPrompt then street.copPrompt.Enabled=false street.copPrompt.Parent=nil end street.copBest=nil
local at=chase.steal(k)if not at then return end
G.sirenOn=k.unit~="army"
street.seize(at,model,pick,"police")
if k.unit=="army"then ui:message("БРОНЕВИК ВАШ  •  ПУЛИ ЕГО ПОЧТИ НЕ БЕРУТ",4,now)return end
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
label(frame,18,8,w-200,32,"LIBERTY   /   АРСЕНАЛ",mint,18)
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
label(frame,dx,dy+27,dw,24,stats,stone,14)
local a=item.mag and string.format("Темп %d/мин  •  Разброс %.2f  •  Отдача %.1f",60/item.rate,item.spread*1000,item.kick*1000)or ""
if item.clip then
a=string.format("%d + %d   •   %d/мин   •   разброс %.2f   •   отдача %.1f",item.clip,item.stock,60/item.rate,item.spread*1000,item.kick*1000)
end
label(frame,dx,dy+50,dw,21,a,mint,13)
local entries=item.mods or{}
if not item.owned then entries={item}end
local right=list(frame,dx,dy+80,dw,h-dy-114,#entries*62+2)
if#entries==0 then label(right,0,2,dw,42,"Куплено  •  дополнительных модулей нет",stone,14)end
for j,b in ipairs(entries)do
local row=rect(right,"TextButton",0,(j-1)*62,dw-9,56,panel)row.Text=""
local cost,col=price(b)
local title=b==item and "Купить"or b.title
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
label(frame,15,h-30,w-30,26,data.temporary and "Временная сессия • сохранения отключены"or notice or("Выбор слева   /   Модули одного типа заменяют друг друга"),gold,13)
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
if not r or not street.on or(data.mode=="arms"and not player:GetAttribute("InStore"))then close()break end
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
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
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
ui:hopButton(spec.cannon or spec.police and spec.squad~="army"or not spec.street and G.works~=nil and G.works.can(spec),G.works and G.works.hop.mode or 0,spec.cannon and(G.cannon and G.cannon.ready()and "ОГОНЬ ИЗ ПУШКИ"or "ЗАРЯЖАЕТСЯ…")or spec.police and(G.sirenOn and "СИРЕНА: ВКЛЮЧЕНА"or "СИРЕНА")or nil)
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
do local ok,res=pcall(function()return module("Armour").client({G=G,street=street,camera=camera,player=player,foot=footRemote,car=function()return v,rig,spec end,garage=function()return garage end})end)if ok then G.cannon=res else warn("[NYD] cannon: "..tostring(res))end end
do local ok,res=pcall(function()return module("Yard").client({G=G,R=R,Estate=module("Estate")})end)if ok and res.frame then G.yard=res elseif not ok then warn("[NYD] yard: "..tostring(res))end end
do local ok,res=pcall(function()return module("Showroom").client({G=G,R=R,Yard=module("Yard"),Atlas=module("Atlas"),Estate=module("Estate"),Motors=Motors,player=player,street=street,run=run,mix=mix,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,net=function()return G.estateNet end})end)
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
guard("inside82",function() 
VIEW=Vector2.new(1180,820)local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets")local t=os.clock()local function got()local n=0 for _,c in ipairs(shelf:GetChildren())do if c.Name:sub(1,4)=="cab_"then n+=1 end end return n end
repeat task.wait(1)until got()>=55 or os.clock()-t>50 report("INSIDE82 cabins on the shelf",got(),string.format("after %.0f s",os.clock()-t))
local function seen(p)return p:IsDescendantOf(workspace)and p.Transparency<1 and p.LocalTransparencyModifier<1 end
local bad,rows,slow,most,lone=0,0,0,0,{}local shared={}
for i,m in ipairs(Motors)do if(m.street or not m.hidden)and m.asset and not m.sourceCabin and not m.hatch and G.sourceReady(m)then 
index=i cameraMode=1 spawn()place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})v.speed=0 flow.protect=flow.time+3 frames(4)task.wait()
local why=""local kit=rig.kit if not kit or not kit.v3 then report("INSIDE82 no kit",m.id)continue end rows+=1
local have,plain_={},0 for _,k in ipairs(rig.skin.parts)do local n=k.e.part.Name local q=n:match("^(SI)6%d_")or n:match("^(HI)%d_")or n:match("^(OLI)%d_")or n:match("^(ORI)%d_")if q and seen(k.part)then local pic=""pcall(function()pic=k.part.TextureID end)if pic~=""then have[q]=(have[q]or 0)+1 else plain_+=1 end end end
for _,q in ipairs({"SI","HI"})do if not have[q]then why..=" no "..q end end if m.asset~="lct"and not(have.OLI and have.ORI)and not(kit.meta.doors==nil)then why..=" door cards "..(have.OLI and 1 or 0).."+"..(have.ORI and 1 or 0)end
local st=kit.meta.steer if not st then why..=" no wheel place"end
local h=rig.skin.helm and rig.skin.helm[1]if h and st then local at=rig.body.PrimaryPart.CFrame:PointToObjectSpace(h.part.Position)local off=(at-Vector3.new(st.c[1],st.c[2],st.c[3])).Magnitude if off>.35 then why..=string.format(" wheel %.2f off",off)end else why..=" wheel does not turn"end
cameraMode=3 t=os.clock()setMode()local build=(os.clock()-t)*1000 frames(4)local c=rig.cabin
if not c or not c.model or not c.inside then why..=" no cabin"else
local want="cab_"..(m.cabin or m.street and m.asset or m.id)if not c.d.kit or(m.street and c.d.kit~=want)then why..=" cabin of "..tostring(c.d.kit)end if m.street and not m.cabin then shared[c.d.kit]=(shared[c.d.kit]or 0)+1 end
local wheel,parts,own=0,0,0 for _,q in ipairs(c.turning)do if seen(q.p)then wheel+=1 end end for _,q in ipairs(c.model:GetDescendants())do if q:IsA("BasePart")then parts+=1 end end
for _,k in ipairs(rig.skin.parts)do if seen(k.part)and(k.e.cat=="I"or k.e.cat=="N"or k.e.kind=="helm")then own+=1 end end
if wheel==0 then why..=" no wheel inside"end if own>0 then why..=" "..own.." pieces of the light inside in the eye"end if parts<18 then why..=" only "..parts.." parts"end if st and(c.hub-Vector3.new(st.c[1],st.c[2],st.c[3])).Magnitude>.6 then why..=string.format(" two places of the wheel %.2f",(c.hub-Vector3.new(st.c[1],st.c[2],st.c[3])).Magnitude)end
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
guard("armour89",function() 
local V=Vector3.new local F,Ar=H.force,module("Armour")local C5=F.tiers[5].tank local delay0,jit0=C5.delay,C5.arrivalJitter C5.delay,C5.arrivalJitter=.2,0
local btr for i,m in ipairs(Motors)do if m.id=="street_btr"then btr=i end end assert(btr)local t0=os.clock()while not G.kit3("btr_v3")and os.clock()-t0<60 do wait_(.5)end assert(G.kit3("btr_v3")and G.kit3("btr_t3"),"no body")
local y,p=Ar.angles(V(0,6.52,-200))assert(math.abs(y)<.01 and math.abs(p)<.01)y=Ar.angles(V(200,6.5,-3))assert(math.abs(y+math.pi/2)<.03)y,p=Ar.angles(V(0,400,-200))assert(p==Ar.HIGH)
local at0=V(R.origin-640+13,3,1500)onFoot(at0)live_(.5)local tool_=Instance.new("Tool")tool_.Name="Held"tool_.RequiresHandle=false tool_.Parent=player.Character local u,st local clock_=os.clock()for q=1,1500 do me:SetAttribute("SearchFrom",nil)me:SetAttribute("Wanted",5)player:SetAttribute("Wanted",5)clock_+=.1 st=F.step(me,clock_)if q%20==0 then live_(.05)end local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")if h then h.Health=h.MaxHealth end if st and st.tank and st.tank.pos then st.tank.stop=math.min(st.tank.stop,8)if q>60 then break end end end live_(.3)tool_:Destroy()
local su=st and st.tank report("ARMOUR89 on the server",su~=nil,su and tostring(su.pos))assert(su and su.pos,"the army does not come")if not(street.force.tank and street.force.tank.frame)then street.force.event("move",{"tank",su.pos,su.axis,su.pos+su.axis*50,true,false})end u=street.force.tank
report("ARMOUR89 carrier here",u~=nil,u and u.frame and tostring(u.frame.Position))assert(u,"no carrier")
local function lie(pos,i,how)local before=me:GetAttribute("Stolen")footRemote:FireServer("hijack",pos,i,how)live_(.5)return me:GetAttribute("OnFoot")~=true end
assert(not lie(player.Character.HumanoidRootPart.Position,btr,"tank"),"a carrier from afar")assert(not lie(player.Character.HumanoidRootPart.Position,btr,nil),"a carrier out of the air")
local side=u.frame*V(7,3,2)onFoot(side)live_(.4)local hrp=player.Character.HumanoidRootPart hrp.CFrame=CFrame.new(u.frame*V(7,3,2))me:SetAttribute("Wanted",5)player:SetAttribute("Wanted",5)clock_+=.1 F.step(me,clock_)task.wait()report("ARMOUR89 state","exit",u.exit,"down",u.down,"hull",u.Hull~=nil,"place",tostring(u.frame:PointToObjectSpace(hrp.Position)),"same",street.force.tank==u)if street.force.tank~=u then street.force.event("move",{"tank",su.pos,su.axis,su.pos+su.axis*50,true,false})u=street.force.tank end u.exit=nil street.copDoors(hrp.Position.X,hrp.Position.Z)local pr=street.copPrompt
report("ARMOUR89 prompt",pr and pr.Enabled,pr and pr.ObjectText,pr and pr.HoldDuration)assert(pr and pr.Enabled and pr.ObjectText:find("БТР"),"no prompt")
C5.delay,C5.arrivalJitter=delay0,jit0 local where=u.frame.Position street.takeCop(street.copBest)live_(1)report("ARMOUR89 taken",Motors[index].id,"foot",street.on,"server foot",me:GetAttribute("OnFoot"),"hot",H.atelier.hustle and H.atelier.hustle.model(me),"their carrier",street.force.tank~=nil,"kit",rig.kit and rig.kit.name)
assert(index==btr and not street.on and me:GetAttribute("OnFoot")~=true and street.force.tank==nil and rig.kit.name=="btr_v3"and H.atelier.hustle.model(me)=="street_btr"and F.step(me,clock_+.2).tank==nil)assert((V(v.x,0,v.z)-where*V(1,0,1)).Magnitude<12,"thrown away")
me:SetAttribute("Wanted",0)player:SetAttribute("Wanted",0)chase.clear()live_(.4)
local K=G.cannon assert(K and#K.parts==3,"turret "..tostring(K and#K.parts))place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})v.speed=0 live_(1.5)local body=rig.body.PrimaryPart.CFrame local gun for _,q in ipairs(K.parts)do if q.gun then gun=q.p end end
local l=body:PointToObjectSpace(gun.Position)report("ARMOUR89 gun ahead",tostring(l),"yaw",K.yaw,"ready",K.ready(),"button",ui.hopOn)assert(l.Z<-5 and math.abs(l.X)<1.6 and l.Y>5.8 and l.Y<8,"gun off its place")assert(ui.hopOn)
local dirs=0 local foe=dummy((body*CFrame.new(0,3,-70)).Position,true)local hum=foe:FindFirstChildOfClass("Humanoid")hum.MaxHealth=1000 hum.Health=1000 K.aim=foe.HumanoidRootPart.Position local ok=K.fire()assert(ok and not K.fire(),"fires twice")live_(1.6)
report("ARMOUR89 shell",hum.Health,"button text while loading",K.ready())assert(hum.Health<900,"the shell did nothing")local h1=hum.Health footRemote:FireServer("cannon",foe.HumanoidRootPart.Position)live_(.2)for _=1,5 do footRemote:FireServer("cannon",foe.HumanoidRootPart.Position)live_(.1)end live_(1.2)local h2=hum.Health report("ARMOUR89 a quick finger",h1,"->",h2)assert(h1-h2<230,"no loading time")foe:Destroy()
footRemote:FireServer("cannon",V(0/0,1,1))footRemote:FireServer("cannon",V(1e9,1,1))live_(.3)
me:SetAttribute("CarHealth",100)F.hit(me,V(0,0,1),V(0,0,-1),10)local left=me:GetAttribute("CarHealth")report("ARMOUR89 armour",left)assert(left>97.5 and left<99.5)
cameraMode=3 setMode()live_(.5)local eye=rig.body.PrimaryPart.CFrame:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)report("ARMOUR89 eye",tostring(eye))assert(eye.Y>7)cameraMode=1 setMode()
for _=1,240 do v.throttle=1 frames(1,1/60)end report("ARMOUR89 speed",math.floor(v.speed))
for i,m in ipairs(Motors)do if m.id=="street_corolla"then index=i end end spawn()live_(.4)assert(#K.parts==0 and not K.fire(),"a gun on a saloon")
me:SetAttribute("CarHealth",100)report("ARMOUR89 PASS")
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
