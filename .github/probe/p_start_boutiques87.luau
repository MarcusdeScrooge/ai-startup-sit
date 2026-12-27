local PART={start=true,boutiques87=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Airport","Copter","Guards","Convoy","Atlas","Heist","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpe$z`0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8se6|6)pe!Ft;I24rFwEc>;~JnZ$nqeqIZ}TqZw{t!%@MsZzshh{BWp&)O&cxH+Blqi@Pr@AzHb!p&m-_1iO|a4Txn@1BGmgSk}$)DVBQPk0ptPe0rEYWI(2SYFGej5XV+HxAW%M>7*N1S2M!_|2nfjl^5N0J5i)`zlHr<0aO4drt)K03F$c|nP#D`r9!}FyC+$!OVvIn61}eOUpw><{?TnvA?c-;U!L;g5`oFhPmppCqjNrvUeA$R^$%J8_Upyx2!WWKZ!;yd>0_3{RlyDvQHuzd2fC0nbiP}{Ib(v}f6m3-W&pBhuY%<XbKDSXKDJsQq$+cp%=okGm-g6Y!#>RC<Q`|&+dV#8|s_HC*>Ah1U`_}m#I3sFG@yDB5PRoN*(7=<n{>zYf-uaDf?9Z}&_*Z_0t4&1rZ@4<6rJIPW#STIFFR-firK>jS><Wbz+yx2{T9}x=dZDb{hEoZ9ajiKdt+qO(w-S|+)bs429Lga~A*HIz0@JEfL4ny6q4wXB)itXrJkTq&)Mifr<9=5hOP^udn8J$xKM1&JfU`?ft)*NesYzF}_1=b?jRxBJmvTJ*eyujn$a!zew;|5Qg&TE+zzPco(~b0o4h<q5wYzztX5?Afyk2R~rZYKvx)za0Boc{UK%fl5$XhX>PJ`;V8F3#K4s3k`boY=Di4=e-Q!}=k0|`=Z(TLP8n(k;g5mJx15!KByX}#s+!qWM)KnQ=v+U@WmiMY(*Byp9h>va48PzckJK0cXS+b>vP!NEJJ5Xq25JfG@=uC~103RE<-0)UVaLcX!9hd~Heqch4IPMwZP^EB0)z=fw`lLC8R4b)grb4mftiOV4FaaTetWj2MKrcS!>MXE^6Ws=9#Mi#WTj&2>?y3ZW<GBW3*(Torgi5?5bjcgpt6dH~2eB3&nL`V_3URQ`g-Fl-ICw2^brPxDh{l7%Ejw=A(X87KxO?z7Tm=-nvKA~7aPq1Pin@0QY*9wJpg6@W(>#dF1Y|w>uXFQO-*V5YltXA7u2BTXv;KGZ)*w&|gz4qyZLJ22QXyFXRkidG0613sp*jm?`tA4)^PL_rcf_n2TJy|Tz97HsL<ZC_XwKh|;jHbegjTbMYMcsI<qRQ0NkWHa&h&wud1^zdj8NAWT81*kxLgGFd%H{0B-M<s#+M9dmY^hZIN`ED@JXd<kP5)!FO{RA7ngkX~s8ZPMB(L27rG1AW79{)N&@#<ArOTN_1U6%i8<|9TG_$%M=$;5SAjUwSGZw%>(Lq+_$w1nW%`)l3!Ovyo<?$VqiLgo>Y<r4Ylv6~65Q%`9h7K9IL`FF($YYhln7vFR9OaA4RpMj`FUON*l@+4}UCte~sMahLmsbijVW|UP2!H<;<t`MhPS@_)Mh0y}o29bB?McXjv965G&KfKoxq%^fEQm!VD|Q5d#ZYT9jok$`NrI=*3A}8jTrxI`Zz(%z2S{mkEGu0t-Ez^<rpvrWd$h4MRtCC^Hr*}#aigKFa>2-Xto+i2@b2Z#(&#d_a$pbI@gB27rMtLE^ur5cr8m~xwtNiAW8w)z2>3RVNvHtM<0>S*mG+KuQKzFBS^1TfI#)h8XWm+GZJE8N>#kpjl5=ywBoqpHk2JZZZ=amEQ$>=Yn#}xX>7Ca3(`{y{^cnkW3F=j&lFozMM#2dj_*QiQQ$7x{<7<OEIT{NvtuR+7fVWsJok~mgon7~n9h7g)9zC;s(y-Gc-ocH*JKZ_Q`fw7C`y3hV0DzGK121x~c#a~5X%zBD#c*+f1TLU}QFR>`Sb;)<6E9<g2dDvF3ci4g${zqON@NlbCmU+BL2*qRV0~k5G#aHBL0FNbk@B({6mKs1;NT&|`sa@h8IhM=zcYuJjC^?X$cIUZmt+$m3T9Dtk|tF0Di@6bEiL^X1PO~mmyc{hlr4^mM+Xlj1Z3oFqNM46f0x(&^~}4<{<TzU+DnTmofPAiS#3Gz{eQ1fWdzc7*8X=N>+jgU|KAV#;n7sP^QjgwY4{E|lE&mFCfL2#2fJUN{W~W{sd;N>6!*P9E1gwRTRnsGZ^RzYt@fpZ(SGSl6E{}HUOpd9&Pn^Pb#)laSuMTMVid!y8JmQA+S2%#l6&Hdd$5;R(wj|hEvt<w^$BZVOh+n7shqgq*2dNCd(D`XV0rDd)W(+8Vy>T9^-Etm*2?KLt4nNgpJu$S&D)jB$Abrs)7M;TsnO3QTFSRiw#;f3p*kMZ2_o_yAWlBW4BJ94bT{6N+-pvERau@vg~UD7jgyg5l|qo-(-?6bEQ4Ujg4Tm@%O*S?Pmeft4a%UGx2-`FbJ05$HTAgMaUHjLo?YQ+9uhm7eqk4s*JmcFct)DHZY>7k^}kRWUKi$Fr`QMVvaWv^f|1`415Ylgd7oIFt~F~K0TdL@QW;^uCwx|o%virG6B2mA_O;l@l$q7IvWOle@WP4_`V*QqqP#(2JL1#6;haC#NhB{dh8b2OVXiDzDH$w0*l;XJ+h&vWU+0`xbStjzKgIagtg75OOr0ZVztv(5WgP3q5c&13g;kAi?=uQ=?ww@r04U}A5>jOwrd%ooZUK{0sN{A!x+8+1AOM3v02mx75lQ3$c}OPk;s=!D%aO;A1hfb#2}CdmK?)*ckU?NT1PA~GAOHY|sICWfJ~h|4k_GVG8k?FLu5@xClWEOaotONVK-gsV92Yw`p+5<vV4K*+YSp#Qces!#SN6054(~f&7+?$ho}QYAD^@T*uWs@wriz{I+7MR;dego8=ErLoEKonG`+OobWjea&!er5c{}%L^H(aWJ=ewop@IX^Tcb!-)Yf9ib0Zmg^&_bev|MV9pRA^mO+#W-#GgL`hprUBe@*qXV5EWTSx}=WHi)Ax24kYRDR7UGruzS>p^0bq_QyO=vO*usW*;=uLdUU$;A5s=r$@|;d`o@Tk@P`wPKR;^cxLlyAhAHM9LFnx$r7!HF6Yixnxsi!Sc|bns(Lqt$Up^{#2@Pgt5QLCj*=K|;TnJKf8^Pakuyl+zqy`}7@H@!tg=&8de8zFh#yVfi9%6F(e0gqj5Gm=B7vt~WjKHTNJ@W!L1%SzY`DEvier;xv2v&Tc;TJ*HzDneGT|J<lW_ikwtB|=R?U>2MN`pI518xJv^go3Bw+dR32(~3Z8@k1`M7lQbDWwc6xGk-4R!H<vb9L3~c}5eV|8>=%^$W$sRV^{SOG?k<g5^s9@DSYUkVmAk02E#M*>Sae#QzZ+77%}qY+;r<vxHW0+bO)E46cLU|D7D6pTne)g;f%m8*9CEV30PArAfu*?I%Z*oR_d^mV<aHl`QQr3VHdpgf?i+o0~Va>uMm~tWP~F;Ubcbo0EU5uVnpNxsqPD`Q~!!2J(dcO8XT4VRgQ!Rtk$8hF(}%3RH*7F9A4Kw>wE4wJu*HP^FfR=&?>M?0o;qctO~87uo28%!T%IxsWwJjod}Y-La*D{STQKoEK7pE8xXm|3*d<Mw2I37AAa=N9`pg9-77hrux390zOS9z%Qi|lUWccMDx>C{ZHngf_LD~Y^Vw9Km*%TS4z8Mxcn7<4xy0Q(Rzz+5C5_F_;R#FPi8qx+9=4S`j7*?xsd~0GLes*wy7SVJos`HFa!<7y&8<XmcTk-%h_Xj6pA&G{D_F^8e-GAt8MawQ*todh<VRukUzx)3y2+J-X3lkbs_ZU3xXYf^FF*;JWeuY=ciWnwumqD!J`Pq9D}$&s*lXoFJ`Vna!hP1Ef3jAI=8aS(-gaXeEp5u;i}iv%UXioRBQ~%rwLo#D4EwP2#oZdBXiam0b6Myz(t^@dvq_^p%gnKoRwYNnt#x>;{fE~ai4eHx<sv9TdlqFO3i*_?qqBG!I8JBy7QQ}7eHUBf-&`8Am8#h?B~h8pf&Q8Uz8n0H-&}7F(rU>-K_=xo_naxxa@ny{UNgO>b!M3caqmQ3)V%(e7utBw@Gt#eE=x*W6LW@LyiND@aK5ulo0~q%xTpC<mM||xkS;0E5t!JN9$})u!$nKztcq1<mOY|DMt<Tires|Y<Gc<WL3Y>ljp5u^-y6UGmHcEX<;qF27EN5`1|pe-vk~-N&aRP&3PPtWf=Fjg8VnB*W>IH`>xs{v36p}bVnex#1s1*Xswi6+GDm{zX0o4G${wPHNCRiOfk_%3xT#K2ZPHhiEr~*oGM0qAi$^1dVGmHN0ESc(2w_j`mrt66MKR~!7`KwSHxD^Xc7s*IRJm=p95jL&tm&f$dq9jVhaTN?f+V|9Pj2tdmr1iiMBsBc*IbhFu&xVXsdd%Rdbk*=H@9Bp+G@5kOE-(w8gWY^MHJTE}jr3Mi0^DsNWZgey-k8+h6I3CwgE?xtIBk8+zf{B-+)t8ANlAvL+u62@V{~fh~2>3O@LAVS@i*Q;%LGmd+I9(kirTYGTB__h;~7C+)40vM7y|Ru=fT@J)Jiv)tnXPj<JZWzo9UrObE=Vit)ph;DWw7f3VgxC20)f3;!^p>y8}k6!PVKPpo#v>^%Ci5d?_EU$q?A+Vq@(AJdNd!WMXTkktcD0x$i)A9L{`~~h=PN{z$Y`&F3Y{t}5g$!B{vwq7T)^qR<lw`Hbmw_!F&|?n9DAC`jTN^AUgBXfyVh-A-B6im(-1SE6d}>yI?Rksoa*J~5f03V3RD2KlJVMBv<6WEbzrR+N24*(6A!`jMHBRUCP-~&y2tn0(=MPEu&E~mW**g|34tHQ0$U%=s=f4mWg)T^9>_Bh_I>Y<z`Jx^E!bYuYMWaO-0A>OVp!(R8@*R_;hjr_bX!nl9$hVGhowi3R0t@V%fS<{X7y`6c_UlEAJlafR3&9X#XmFv7T6ci|@z`uO@?Ij{U{y{<2cib)b`%LZ>;B|P${BwSdekRm+y)nYVd%jy!0t@|dXj`<7}iF`B;d+~hzcerBxD{eV*8ezWe27nho)owN&lP`Eg0;>bLWd0kThDYZhLSN*3-$Jw>P5`-~_WoJmdbTboFqa$39MkCS8XPxA&ELeUrNY%XZZ&Zqd_6#}2N;O~t)S2BN#L{*>cjPRt{u4rXjy+uL<35{Qj)kR5HOfmsr)ik@N=ddj{0c+`ob7^E>yc-&_HUz?IN578F+!@B*kz{&xZLgZ&pi%*JBGij7?-rE<%245{bztkR!ZL^a|5i5Zs=GWb5`Ia2dB7ePq#D#lyLhVTKxJpc;s^HSjEEk130IZ)9w^s?;@7PPz&Mo8q2zSE@Q~3&Hu9GUb;0CVKc`F04KS#$KmcP#fix?2l>_KrJq<y$``2)LHjex-c&MO3^ImT-;7fJA}4;1g4gR*y&BdW=Q7x|sSw2R<5iR~kFNEDrxN$^D3gH_Py-}sQO#87lD)&w6&%)xqdZKwUiTrrvrRlV@@t@~CZg;CWojO?HNtlf;Wmpx{gsgyWRET>PpC_nHdKx5l<)0Y}axO;hD`9gi-xEvm>&e6jseT!ohcaWWCRX3SrtjW%_ww429*2jQDNKvjO{pm54>njFP|2v~ZtnX%aK^JpWJXmqg>{wFB71V?x$13yK%5|S(A?6cA4MNlunkE~J0Qr5qW}p%gC-4Ux2+NYe*!qlV*4eT&wBHCP+Cb~_txAWu%R6Bvri1LW4_T5BX{s}W?oZ?OHHGB(WmrRwIg$P}qI*J}=!cxqXDUa=2mrf^IF|s|NyEMB6uAGyW=^VhbmH*`MFSjDKBCb!<8^3&Yn6WwJXMj_;W>ON`Urv*CB<Ev+F3bf=8T6CJ7oY!2%cvmGeE&CXc+*E;tOw&dj7m0BaL|Apu7Mi1Q=0-XKe6*KS%|Cjk?i<TIDNRnb*LFSa6hnWuK5PxK~L59Vn2Bnj|o<#EUMAm=}PFxQyaU#$o6n$T0vjH7I;v1(pV7^_e-_h>+>4-nrC@RnI-tOls8c%s52;E`S9gSzzf=+BT`JsPm&Zj0RLe`z$FI_MX=3G>oq*ouyGZHOuKZWdD%kwpT)ArCU7?t-r@f%qJcb@?JAd-28{m6N^8`p>FV~Q$Ts9h~sSg*4h+?fGMa$`14`$Utz?<F|`0{lWAzIPQU4251OWV*i7SO`gB!0QZsZS_lfAIZH9@E@25JzRw>ZdX}c~YsW7=nQ|ATpSl0FUjFuNqx+=gbr~e{B`}4S1VWn1X41m0JP|{P3me0u%GQ_P9@MPd=%<w+&3J;NJ#S%2;VFc)wNet_Rok#-bbl}IZ&g*9Mtv-_axao0{lm2}jDQK2xu}dbuI%Xug+e;iMwm{A<e=#A;yk#C36kRldQY#!6K(0Cy5;=J>SnLcD;PeCo=+yb`;WG(hqz4<lOl+Q!s!aG^*ST(q1OwX6Q<_(^Tzcg9b+QvvUY=JAiDlPtfa4LU7L|xugm~$XGw2_P*fx(?D#?3zjOZ`98DRk7fbE`Daw(vxsHf%t`;}`@1gSVb4~`1+o@{}uQ{}@4!~4-Rmt+N3cC~c2I-irkfbR4h!&DVWC_%@!h?}La3R~@!xub4@!?I}r0|lxHg-(NST=~2Rrie?r#9xVZu-y7+ssP^Q%|VB(BT6LEv8}^h%ZA!6>ZS}3r`8Fs2P9yG!1H|eXv_8+s7<RWhtBvLWwsg*F6E5DXql#WowDyf8YL&s)pGy5*1=#|DbY%1IBPw7FEqzl!dgs=L37e$1*%~jnB4_(WRIvqm~&q?1`e8{iKo*j6XBz&bfFSJJAC}8`P)UYo?QnQti^83P)uD>K;RlG1^kJ=!}`;Xc+*V+k;=~ib{5zp{0$m8JnSREDpj*;O7-HUbzB#1Vqi>Bw9n2#r7DSkz^UCgz5oKq=E2~&L)%Byh{$yN!DB+faYmdP8_kmR<WQ-LtJcQ5A#G^!ji>%qO43ve)6tyA<;Vyk`(1AQ%ozu4EhqsILovrwd+s6It!qg<L(L!sjdV4=mTlVbdk+adsM~il>Dc3dBOwN)mUMkjN#5^bNi-XpLyo4-6}hmn^5E&HaYZ+8Ap<Qf10r*OjH;HcSfu)B(mdT1XqKClm_<C(gg`-9ol}8qTySS2x!0Rsb=iDaBUIe%UQ2`5<Xf=RH+*NInn^m=s$9a?wez(~H+@&+P<_@cqVqEY%2OhG(4`UG;siAdCX|d3=20v_z&_N{47k))#zO<<4$UXi^9?!T;eUXb#7;2FsvMEo`iUiNW_-SelvC3NmPj<gXWpMaHuSpj4f=TMyf9ti0q}i`BgT}{Sh2Pbz+wQ?3Nw-HzdFEIQDuwLQEBEf3h-Ozh6v9tC0%-Zb^$(3={^(fZEEYDBO<z$THcnzCcoA55=uw>CI@Q*g3D6G7yya6<$9yKj|9@1lWjETr4xcVWTj5RIv0$KCZA>|ZlAh$z2x0ML*7VN67q+wLm5xz%C2q;>q3Up6oMfZj8#Zfa@W{kpvODLt~lL98_WGw=k3QsIow$-XVBU56HYEPybBluYPZ@Lv>4zwX0MSHk9PzoDbnV)wSDrHT}h)y=(sd+c9E(9jG^LEUZZ^jk}ltwf@o01l^9c(3Ug}S#|vspVi*9Vb+w_sVgK5~ky58Bj~)l`v<W_N=t}TfR?D5hiDboGZ3ijoCnFajMCWbYM&`%@;qw|R$T(Raav9T+bJhc7Opq8pdP!#(lsXNdu)G9VHV;w#x^uBPL!vW87NzHgYc}S)_b19pc~gSy?JW9ji-L$;hPmjVL%$g~r_J4%ZZy|j4NN_!pKc}d$(e!7R9I4ry1*N^IHd#2^;s6h@-c{Pvx&=35S#AW!v16pZ2!=74aYD3^e`j$+v9ZJ-Nl4a%mEBo|DTuT3l$f!_vpa2U;L_Yb`7wWz~J47w+@!FN&x>~8V~k$4ENM=5NAqKX|oD%g;2gFzYS>AUU228L~{;*8{Dy6COpVfN`v~lyLG4;4Q~P;X#Y$!@O&RT8KvC8=BIFJIzsp=>j?Mh))`+-3D!FW^vS7Wu&2UX5hSZd&I)Ci0%u<tk%4WcnjZqafa;e*HN^-9WGM!2+C$wJuS4vW*1=yMHU0in*7wsncQHW{WBfq1&mjMU4O9jDWvFs0Fz9KVN|<J2NwGiyP^4r;CpTowl2@_4Ae?)sYC&{{3pUNxNTU8t5KI&~q!ansb_m-9%0!L-HZ^pSg*YL)wul95U*5trDMy5y`ejg!33nwAhzM0xh*|i&M-6!P_glkeykbMclgbf*95;>}k(@0vPtA4N&=)|{{eV}POyU@IVe5Em<5mz`sWOWgr83)IKoEqT97QiE1i;7HH>49OORmIb`xfW?HVOPbFHM~Xe|4Rm-<k!?<lliQx%Sw??FynA-r74=3y*I*)b_ABE+;ESILVPXrA3hMs3$1>zGDtu*9+6p+1nYyiIlD13`u1e2_b6fzeS#}j7Y?`c?o8={Gz^Z5@#f4wFo|Ej=NF;H)}x2ga?9Au}qL&r&*=cr~@+B5NY@?P`ijeORhMZ3`=@@E@n-;Yxz}%{?k0-2$7H}rfok=N|Qk!DiS9r5iBncZHW^&tl}Qn-17-?VDiHcB4rML!{V|(b04%WI33&tb5I$nOaB@QV!`sWVf@ARX7*YxNNAWPYKn1|@dW3AAN%*~w}{^2hsQ6DIfZ$cAQ?urv|bMYqVN@5_biy6?R03$zo_HnxhjuK_+AdC!VqFDXny1OPFj#g&G4Dq1z9Wy*|VX?Wit9xxKk0r{s6(j;7C}hHHNWI5)=V=5(Vu9TqpH303lBz4yGHfmT=fXSd<dh9zjJCOCoQ7AcSnGQ<IiGf3s{(t!gZX0~I#+c6c$Gw^-)3l-YKVn~o4Ny;nw40)!oRZlRCJqLmhjkmu<Z@HwAuKK$vnK-KLDDr9|HIlSOOr65jH_1%_4<yQ#fqe#bK<$;;s`JgaYNC&uRQ$K?-@kC&TZocU?;Y<bMYKO`UHzwFAPhHdM@!*|%)2r~NXX3rN!S4=#3w<(fvBMWMg{ofV2F7ZlbB+ETgni9h(${K`2EuI(gp{yZ(Wun56M*ivJd756Fg$7l;8KKYJ7_5fm>shL*ze(_sY(-XHN*0IfXGM;ygKW&$PU~M7MSIb=%8=FfdYC3Vhr<FOU>aTfU#8*C-~PrR@vva6_$5rz*>Rm1X*mF{p{)fQ@4EGtt8(#O11EJH!+ms@>v5`h@s{FV-5&H(RCYr-`20AksQ-!Wef7qNA6Wz8wQanC?Jg%Jx>*=Jklkz3vx9|B0R+l$}HWrCXt@BmWLaQSmT0<*+BTw$!mDmaaAgdj<aNG&L7NR3TNqP<_ea!De6F$6h=jRC1L2K>%?Cbi|HKRI2QwU2Yr@w5CuBSGh%GQ*blj_eSI<7A~w1bZm(DPCQqqyh4nbWij4K9T6*eY>>Vr>76l!i{ZB|DRRo51KB@>8gF04@qQ0>}ZnUw&OR$D#kR+ato3>v8-%Kq>32%$=ma&m2vwC;J-TAs>cLQB|lFPGvm>*D!%d_`<z;#)C=lXI&)W=3sp`o_oDl%R13}!oB=L1UKqsYtsz(s4scWzsXkw0YU#0Y1-pZa5JCjC#g2<12{G4Y3X0}w}B?<CPd8Mz@K>GR~@QoCOA?@s;wc5w={i$d4&Mi>?w6TF4bBQ1j9^Q@yzB4F9dfD=V;#(kQmFk?nv!5G$+#kR4ME{uo^EFsuWyAw@AkI7hM9|1#gq(SpGMx_9>9XJvu1<(k9Z<q8+%~n+)zmhC-3Q?@^4gb&Ma)lAOzW9GIs=v(8@wI{}Bh`asaI_-asGnW)49+t1Hx2^feaK6yoI53+za;d)GW}MTu~u4A#l1Ur+1Uvw!DwO#O()3gl=)Z<BV{$*AA%YolUE`dfLF{Rj4(YBq%71dyx9lQ6B%H_@5??*{Yo-oA@i^yQ;4s!M?(vXw3I4?vmu^uTDXg<18+O{-!COx+!}TihUyp`N%&d`)8NX~%O@+0gjv~|d9@$|_ig{=Q(;%8A$1nFhd26zSzg%;l>J-$BR;zDnS$8$bfiJcV^l4tx+xWOOZ&T}Vj3@O;(d$%`^m1f(}dd)Ao3K}g$TZEbYNq%qBm+T%zUiBV>4f7KXNYh!Z*Glmne}O0__6wK*k-s5g&|xW`KgSEIkqwH)J^uNuw}Ib)bsoI?Y9_Olb*S*X%5u)KsJX0!`ie2vMg8vdb7}?<jn%zc$i;tN|SMZ!DS)lUJN{zT);GM~EX(f)bq-pFKU51FQ8qXJEowKs>7D#A3H40GyM*l{#8for4?ck%e*VlBYqdH4Et#f1@Nsdr*JT9$uQXOQk>Cpp%IkrFheSI4<HJH2eqnl}FqO#$5RkP%SUKvW9?<OW-Ri-DU!RN0kB>v5u$v`@&5YLyY*bGGd-YpaUm|f=wW`@t#TW-JxZq;3_8Y#!^zOp`^ph39`}I?Au5%n^w|uMY@(Vzu8n+38H1tBB6jp1`5N8$6$xCB>G9RvnvN1yc?H}jH8DokH{p&p8*)R4ONlNh8I3hlGoDU3C$}J(p0rzp~kob336wF!uo|dmDMP2uERcjjNv~BVw(utF9rTR<P@M55q*-=LxKl*J;rB^^3f;j>uEUlpCNkKqusG5l<EeHirK-OUW)&0vM|d%fkoyP(i6~R7(Fi)xM(y)sF=)lYMP%1a*Twi3kiRmux@wW%G=X~Zl#FKMKg;$f5}#ta07wuoQZAr47KlT!$cEwV7^vbP>++FB*p*f(jf6{11D@wmq>p8+HJo9NZciD5#lZ-wsJG>@@I`PaTol_SLo)1*fBWP#}{mlf{ipvg35b4$2HBMl3BL1XIaA?MSm6-%uF)8%$G0~c@i}4xKF^Bp4K$NSXT>R?y``DAJXFuN1G=0Bl3?~HZt_;{;T`LC)$;b`pWW__qo5T%c7hG(*3F#%+v!$y3nkE1*2Lg)M{H9$5mU5H?uD?kH4at98`i}(~7Nva<H+cApF}yxj`YmFrG|7Sf;u`FU;JPWK}%E_~8E?g$_7#-wXDP{AdI`N0;1FDR(f<oUOfhG_JH{B}8(DzFq>=vG0Y`S{l3SX3m%`J!(K^oEvr`ff6C6A=V4@(F$I|*lh&-ZMvNtj0N-UEu+|qD_ni`WVK{)3~*uz6c#;To=W)je-8y(;L~7YJD#K@X0u2gxEdD^GjOko;*Ue0H-OOVhYQ{}y(m<w+_S~IT{`T)%0xKN{w8|d%Xi69OpTIElKY%p!ay5F5()6U^nfkij|KP29-ppX(Q;mPIx2S$QfdJ<79$*9*Ai81eW*t0EYMb?jDJDU{?;OddbVB))TK*idRYNi0vMiO(Ug1VlIYB`k`MTw*2NltX(!e_A9pgc%6lbu+>wm>VA3U*O<skRSqfL1B~!)?4hQP~W-I`tG<0a|dM;a30lDY}bga^W{p5w74iYVPvuy_Si_&Zn-O>b+<z;j@x+@7*m%TnEck#Ie)c;U(<9lX@F&nusz`yBXPzzXwvf%MQY;tAgJ^lGq{Jf86G*4h4pABVnYJ)l;;Y(Bv*xT(R)JC{zmN74Ju8H1>BOK?(dOncG?IhA<G9r7hQp#Z6N!07u_rn>IUbpN9OgE)*5NMMWH4>|m9YFFHA6^)SQZwlKV!{ka2ZGHxgVB-%u<@N6I$w3el9Zef#|g=zG_qKU!B=Cm`2Hgqo?m)a2=bWj%HnB8k${_E2;}&_9`~dWN}??unDcqxtXB@;_7`0_z&>N^B{ck|N-rtWp&L92fZU;2iwW41$f;i!T!ND;i|4#aVo)copV*X`V8u<u=Nx4?uGH)BFyO3%3XaTYK*<k$Ee@MKJSZPk{s}m$nR=cwtpi#}&mV2KMpB>A3umB0Rt1QvE3~!Jo9dNfbzlNyas*_SF_#dt0hn?>YqFKVFP;t?@}c>LrBq0OCudgGbkC5WFe@DFW9m^2cvC)7E?X`nyu~;_E!sL1;~FVd9QqK$RGnhYvZsY$LKIY$v8%`>xGDkE_W&7&1w5bk=iaFj^s+xq*v6muCO(OphZ`p)%<3v@eCP0!AYde?H&vQA)tEU|V>29CSu4xPEM8Q2>3Mz;dj&FCO4`-TFg=ZG=*Rtm?})Wa;Sn~=0#82+u@8h$XH3ea+KRyI2`n`wL*-WmLNh#b90b}$Efw?2soDxDF)myMV8`03!T2OQi*cV<1L;?+wgz{J2z;R5w*i(Fd9$>^F>_9CgRv3RK4o0!za^xF{kPXxQ_xB;mVnnlRVN9o?Hl?|uLf&*b_3^nTuU861a?l$JHK-o{>Cx@YQ;*}ERq&?fGfw$#S|4GeVRHRrS5}}V~uun`V<Jk7!+(Pxcy~|;OW6`jFV-&9RM0V*eY|$kT%#n4<ESroWrw$V~XsibaROujj;vTr};<#0)In*;tlff894}Ks%&_cZhzSyQ|+h{*3o<ls9~UecgyaP176WSVx&VSVVI~k{`7>X6Q%r-_TelUtpH2Qk+iyqqln*WHYTSb6A1^v7p2lX4Mjnzh==LMgJoMSOUMi)U4IoP9*P)&UDKMyXKZ?MQY|Wdr6fshE{<upy=Fa3^Ke>Nw5IPxg)Gp55U?Xt&Qg@XzZ5PT%6++ko^B%B#)5~tyx}|-kw2XSQI;|^20xB``)2I)+PT8v5L3kYZp(8>4>En0GHgU921jh8+YKHbwng!4y(yy6v7$n4h}bhzUBo-GBP(H%1Fyr)wlt3$kCDemoo+HF<)R8-yurc%|8u{Tc3k<Kj=kQ^QV!h@R~b2MD2HP+<?C)5mIvWbnLlopDs;_4TH?j$F_S{;NbNlscj18Yv8AD30$<JxA}q;+{hh+D6^p(hf5dGd!ft^#-)wTkTp<8<@}@=e5dV=LcEt2`rdEskZi6ueurr&#Sk`4lcl%ZOpHkVGg%RO^3x^J7Rw|SKv`skD5C?$zg2EFKh-#R{U&uwdhJvrWkPVtADU!87p^WbRAVzdnD<*0zuS^{lHI%XPp;4%5^n^S|O-t{NI9{|K;49+T6IH$Y;xdnKV8{h=I+)xlWu9Pt6oVq=8||4i^#VRDhJ*-}%Qv=P?{;H{)|jq7OL5Z6mt<0h@01IntqV=mtgv0_8r*Pu6d~CR?9hpO7#H(GmhQ4OL=#2Epy#%@a5wA=1GofW94%Z-#N8b7bP)nW)~KAsXbX2KHCiRmQ2*df_d{Se2>Vi!IGl(9=p6l*kreI+UcuZIij*kLEbB2EL02ym9=wb{qKMOF$(s(qm<?kKqP7mOq0L0pWTLJ^Zn-^D(c>HXHdiS|qpsaVGD3RB)`vfAB(uETFO+thIEU6uuvzQ-mgg<b0Bv2{4ageFyJ6djlFp5`$wTvK<vk*0^S{`aKp~noEZyR}NP<-{SJe{G<D3~6;PuC-g=8De3>z{`yoBnaU5rJno))_Vk29u2l7hZ*J^>2c9Jaz_Co#sO2rdK!T5(?xHDH5Cl7U<q1^M0C;A{Y`UA~Z;y+-?DD+6k|=E|twghKVR)077(Gbj<ra5Nxu-el66IJby&07gOp`?FpTLp$Vz9A3zXH^V9ItxfX5ypJ+XX3Bmw5M0aOR!*Q9El)I*oG*<V;-|Wk{<3h<8;_1GuB3gAT16ojx3$87U2j7(xhDXR7PH){Ww}T6Jm?G*@xs~7=MSaxPF6|Vc!T{U#85kqdr1iI$|~w>g9^;gar<7Bm${9@lIK66-!J<d!scaa)-$O*$>^|EnqDXX`E<M=mgAgmUR_OW*~aUIvf+unkQMgw+R1(K@zOqA9&t<(qYfS+iGi#tbRQ9H{S?kw8T(kck_G!mlN3jBxvh8PEq;jE;z5)Ze2Zc~Bur=w1L?2}<}ud+ksNm4?g$2UH1HA#bwf3F<s48W;!ip!7#}OtvB)o0S7DJ7CQwOX1U-a>QO_wHH8$EAotF5C6|^m{lBC%fhT^FwkZp?0O{$aLL4!B-DY=Mf9y&6hCOxjWvfV};2X8G&c|`3wT_+aU#B1LaqH@e?C760l!U9=3lYo8GzOo3yx*>eLwjOP^^AcM~Y?~9RL`#MW%W<l#al6=|gdG0z14`Q0VQ+cCFL!?}ba~<w+`lkE>~JMhlI0k^7fv#O*OL4*%sb=CQIZ+4K88qjb`=&L*fEd@1XXwsVXW2AVeBx4%HfBD6w}7A=TtGUnCU`LHqMN9Btye?Tv}-x6eaD-eUNiLfI%n2whi-R;p3DqW&oF(lzFtt@3=8v=Kw9&xW~D-sZHwgj_R~AI(KC?cX?>pw=i?K9w%u7UTJB1E<kuPk}4|!n90)U<dIFX=npNNg!MFT0cDJNfbazp<%6-Uq#c{tIE)ycUhm6ZC$q2^Lu3@=ZhhRjNB_W7_0<%7;}O;Y(1|xZf94EwX7j({;3N!Za)pt1OrDg(v*#DbMnX!`KO)#{R&zXo*o`M6?ZOgN?lAS<+SF;CfOvTv<%(<z5U5C|>N(`ZtL7?^12b%rFIkK!A??TsPfZ5*HWwm*Y$Gkh-XcV^MQ=^dtT+nf#St-HH#^F`@TWwLuL>M!)a~SqOoMHf>K$Beh$YjIMWRL|je+*rCy>vOl+XeGp`nV-zNt_&6YwVPyL41xC|j#N))Xwm4=zqw8mxR6y}LiDZAX!^r)R=8XIP=0zRY=P5y&ih(O?-4p^b`GupqbZWY<AWI*um<ntBPuYv+cZPv659K=PwdMYV6T$$QZuHqc>Jmp|?;0Zud^LeLIn?Jc&5k2?B~hB3=fP6(2t;MWdw+3czNBh?Rn<n5eJ1s(%-C@o$u3(<q{rf{Vr!S*o0==2OxVu%EflKofF8&fBtLr1+G0mD~!SXKTOT(JdG5@BY0ig{7;`D-)z-;<0l(ycR#5jvPnOhgmUNkUdCE?A8BD&RFXB%|^#jY(4?P}%F~uqe12JM1$PGxR1A{XK5u8hAP~9wDYe2#iO-6y`IhGjJjCLwT?d$fZ(dYJy6=BT|&YnnhcuHC{B`M!yvLo65RsEx-_F6c+WKbzmfq`q)2>($kf)9lvRWGKLDlWg@}F(*!XS<Npo_z%P)e3;IR^&cOg9#7YLOVB$m^hZ0h)MRQ6tAdqY@)frLW_`#rJn~qO)tRgT^>2T{`d@sq58p9Hvd7o}!FwXFy>~_`>`sn_Ry?F-l(I_4lJaCkgcv$Ww@T2Uvuaq*XI6zN;<&ij`-k4h&Y9o>+%?<&hb=dJJm=u1j5d*E8;jT-+bf%UCX|!WBbZ24(Wn1P66{<}AZ4i!`^T-REZ0&<|Q9t@PqX!5pvTxBc?&jMbe0TM5rxhN4*%Ul+V}SylQqIUiRr6vbmswR_{Dr1DIiEVVKEo?Q$?}i%G-u!2JV22L*o=Jbx;jFBP(K2IX|4kEH}odZ;t$&O?{r{}?uSGG;CPUhiHmWZM6{Gen6(QR=<Y;x&u9}QAIdfyf!0CImmt_fSl-<kkzIN|P>L%Q(`>@@7srS$o_UK!s55Hx_^QCyywPGMsv~*7nDt>fZTt$8?>ued1Vkl)E2$Hbn`G#8q+&2!4hD6-Yy8?EYw**UMr?^QY%jX+nt|H!fo7V&bHw~iIKes}oII4$9vy7l8B}sT{!R#27hs8yjAtddP#N%a<c0B!IhOtNS)d2h1m>vk-tSjw({SZk*&@&sHVW`&Y7Ip_9bO@^r;G|`TJWh3jtWs+(*9EJHed}`tb8oHA(OEOn8_`uRZvbn_E>Hv9dY}Aj^7VyXfxH-RN1r#Yo^8H%riwF^h!1p#$GuhR&g*9@f$Y~7q-wU*(hz7w{_6EGn9WDqCv2Nn+AsD#tx8E!z|m6`pihK$?v*E119O{9LP$@n5~j(<(mtR5tv2CGB`fnb!?R6mnkDE^9*A&7KbiomCr}lu~PX$X1C%jNI5aAvT@k48e(UP=rGbdg~!@f<Nvxpjwy<7UTIrb;Q@I}Xmnh}j~FO?an+z??ip@^;L>ASz*N}H;Ma%QOTChKyeQ})npx7F;=EqEfkWXYC3OW~h;M|Nb-8>dTBOGE!=qRYo?Ym5C%tAH%tBMH(Z?}goA#Y%-6g4H&GT73#p2(UFZTS&JF$WTh)zUsDz8wwaDVfy6a&F%1w`Q^PaH6J)~-ih7ks8a1mNF!4HVf#yB`EyaWSk6d9c<fqnE;3e6}8iiQ<ow02yfGxDllwwnC+ubII)PHw;tdHs^NK#sjwz^g>Kk>zFoEDv>2n!8)84Y=gl>U8mgdB`#u(m?_q6-MNVN92p2T<^0&h3=`1m(a|(5@{V^A3es+TiB)om)&h1IAl6U)NrYkuV4#qYpFv~_z29qB9<^T&4u1)=S55eAomCDIAsjm=>=POJ;LuQY&xkg_!p!zg5Do5`U;NS#Upu4T%c$)T6}@p-$Qy5Ez@i#;2q&b`b!2?J`vV%tbPG9Y<?RO}Q!Te|QKqgNe~z?`I~+s9c=~qAcLu^Wp!_E%Z6qP2WvwJp${j1rrGe0Ch-K8vm1iVi2eMR^trPUYQ4>`?eZ7!iX0Y|-W`rgNI16ui2-X^S=WTE=jSI0VM-sut4$^vVMsv@n5pfokGbL70l*9jjnd>;>OwQ6v>W{Gq98P|Q2|@B<2OZlFJa`o2kvkjOV(kYu(Am|um{}OL5c-MpRY*{9AoegE14G^vYb~4Ds6h-|DO=!oe^6vm4i|LvQtP?29}z04XVy=-!GchH60geD_zZVr7%6<{SGsArkG1Abvp0iIzkEw|CTQ)g2jlQK1suVoX*zDD!olQ}a@8H4GjnI|klfI3tYj0D`~VbN8-U+;1ShCcQD@l>lTH;cLUO>sp*&8c>w{^2t<*kvRcN6TyJ&EDXhlp6Pn`K_ii?YVJd^}4K_{AZ!-piQxA|eOFF!jz2gob-^+FK>TM?T(5pYh*{&F|}Hjg2?Fm9jk@gGgmIqGR$W3m2E0MEX&KboR@aXT>5MW%ySXb-e3K&m*C0aw?o26PsSMr(h!nujpN-_ZS{9oqQ&fr%OX4R&Vm7fgn~O`!u8kH|e3rHog?pV=)F6l#n9=M97QWRIrUo)W1`Y5#SICy^1uFHuJ;ZKK<wY1+%E&qh<@BeI*r2^f`$-#*{eH=&dab}b|&SVH8nj2a#aQ{8r+#O&KbZn*8QlcG4|Qeho{kctn}Q|-K9vYSLdjX~21Q2jQ@pVoU8zQb)6b@Y&tud&`i7+un7N1VWU$iqjD@rvk?^v*?9+;W=o2FLPOoFxRlUwzRU0(me_=5Efp{xB56a*)nhogAiiKx_4dD`OxbFw|Rzdo<TU_13xJCfkF<JTILqqFp>B1)6c0@u4yd%w2|uIH66FE=l@7T!A0_LJ}c#o>C4~64p?++5lVyqx(-x!=yP~Hvg&U0zj2Mx5UfbIwCaAtYbQq+z^C<IMCGlyk8bgo9=pc`}G;n&$!`Ter4a&fmV$%zU`<rH+5&K+ip@Af@z8^my4A;KBs9(F&JUiy;hKlG_n=h>RyYIrQXt4$EO%dE}Txhl3`!mTd8|KZ>1#Rt&ObCHf3;9>+Gbe=ec{dPu*}3cmSbQ5>`i3@p4;7+E{TUbxd!jw~;-{mt8@(&c0!fbtp+)&!(}bCyKsVrV7Bgal{$aZ#<;vz{djt!Gk@uAKu+@BgxpgB|lkSgC5zRpL=Oj7)-EbNEydb{FPKj1)NiK$y@f{vE*mj%L2`tXBOZbN8^IJwRW!84JCjlc=9NVQm6|Y@C+Mq%B}Syq*nJKp@PJ`Z~I9jv>U*kWG+rxtnWH|6r5p#LEROBF-D2P@Y^h<O9&$yptwxnu`hSVw0n3ip$z}Z74keuM4K`Qoq^r_r7)ET_CyUDNu)D2)E-D9&xSgkJ%>@!fPNdW5ePyO@-CAMBNbR~*}`}>5KC`?a>&t7EWo_l3Bzwv1|VqoxgKvd7o6s_`LgLdCQ_f(;M?>4S-;S$>L6vViB99CvodAN0}V*B5~AFjF1l!LYdDmOy^;!OHfc{%xp{)oet`5`wE&_7W%QKY6BRv~@f*O2p29UyP#Pkxa}oyZ(VjY<e@^YeH~ifEgF){)^0@bR!k8_`UZ*FaE{ZIiHx0Z??4ur#7Gnmbw)$dob_GVTC(Jlt(qDxmu6N2N<rp8bjc!2L{WVtD?P9^6GP?c9@PUBY%{3(u&)rT|fM`DlLk8fa#Zxn|o`<>~Y^AcT%?5_0BPN8V!(I#@l~}9X^g<e4{YC|~ei+sz75T%qMI)pJIC?DNG|ME90lKLq9zyVtMjgz+6NdUHt2r@w>13Nar&_@1?_-t}WSDjgAJcH2IEDZ7(!IzDHG?uN@KVZ@Qc5XN+7N5BZqFHbo_Oj7wgJci>;W&mRcf!X`(N8mId6O&{};!UHH-1aG|Z#4su<e{N|&cH!kag)-FvZ@wrdx5yw;&r$Kw6WMK-Qqwmzmsg2JI}tP@Bg#4UgG%<Wbc>&+0-p5LkS-HQuUUfs66SX0?@Z=E9b_|~m^o~CJ-7YN5*<*Q-Im%dQm-q-#78@h@vwacahQE9fGVW)~`VqlH1CbP_s@m-8-QcP8^>;AX6j(t^OCV0`NuGzBvlliin)?By0Y%z?RS)JkARfM2;LQqX|7Z<MaHLJli6#{W_9IoehUqjNatt)HF6&z7<I<ZZrZa3TYy;o{AT&kMQHfzRfUFXwdD?BR862&Yl#5cRiXd2};zu?UO#of~r$XSUb>7V;m=Wc_^#I4Sz=@r!w_d*_%RL-mV>Q?iwrH|h=Hm<o$<6JMp>8`UYIu&TGSB^gKr-`52ur2e=CiB!eQ91Md9BNWF!x~ZPOq-LxOw5qqBd8G<8BNA*y0@_{m)rMpx@3PMJpAm8CtFA5W(udW>6DGP+0wmjpLv*;tn~xUrPf5Eq!A<y0Uo3b2?I0v$JCd+B={MpVRcn07}9LvY4LnWEo<7)ttM=_qb#095;CGB602oR6c7*&q-1ST$|5pa{GKc!L`GD|XiXNBQ6*AB8evGs1Z!#`!rr8Ph+q{4lL;j*7dB*Uoj$7(R-BDdHB#@2hU$YOEl!D$sKeP#rBIv%f!0zKPjWaRDU=#QoRm}A8bP6#UdIq(6$o~8bfmzbL1IB6flWzB9~I7}<E5+Ob6bKi1gSt$tVw7sOipq*6A4Dp{xZ=92qZ}(jQuKt;9DRdB=3qX>rsr=qT_*2r|MWE6VIe_z=5fRuM<=+g<fg<Z$;8k`J28scjvzB*gE<)ee4_G>vYX=t)!P(E7jjgCXhh2mPkcJ%bT)eR$jlj%3A3RoeO4nOtTDc6uEWFVAA{U$;wz)u|1xCPc3_@voLQ`FYdgliKhNqY6rWzNIB->GwW~D9GmMis&86qUuZIpdw;1;<E9o0)~?k_Be0qI@iiOF=GkR_akXDn_Ik6=vpLr=%~#7AP&`HyD6OkdJY>!`f4jAGaG%t^uitjD%WlbeHo)Av4Hsl&!qoBG4EtkzqL&H&cZyZlR(Ug;A{T7jTL0advBP(on`@)}ter398d_|UHrPU$uvm0J5YLle`H4ajlZeQ(XlY3S-U4yLBL^m#`4Rcp@Fa*$cRGC_U^rD04blopl4D_KeWvE|G4W6p$*cEPvZ^>H3Hx;5r-K6|`E+pf(*Xg;2Xf$N;y{l4V1A?$i{3icsy-$}NJgMhHR@>eXGq?@IzyfGr0ueQ`*<v{JIVa&N2dh4MC5@&!~;=CQZ9Xu%X~+i<7TLtS^m?eUg~nE@~c?u(q^-JI?w*jr|r6e5>4!KpIgWEDxV4wuIJj)-@Wqb&+4z3y25sZbL!Z)>;GPi4m2Syc1K2erHCp{5mDQmF(%NeAPNgck&p;ws6teEGAbwwqLnA3LImRZh%hinK*9tnP~ZVS_q#Whf|L>pCwRK`Z<H^x{j@;B2^yD~HpSY#{q8RTPoN@rVFjs$5&!mYMQ7{kLN1_$0stYriH`{rof56@J*Mm*?sHbkWmDFeHMft>1r|sFl)yp-DCi?o>?z0R+Q*Z(U7H0HG?+lbVAJ21b;25eXK!;ySc*4k-?rK|b1C3}uP_wwj3`U-<e5640vP+?fwDl96Caj`Re7j@FkET`Qk_@;M77khTf^s^Tkdg5p;*O2A~kRM64xXmA~LEzl&CyQ$S%tg0d>%<96%9J%{gzY>~~u~L~w9CAfoz0pV3H-0|r9@=`SS462@i&hXXde-*(&>JLcLybIf0JtiS)fkGc1Lm$`GVFPqnR^G)A>+|2u|<uki8?u+Cy32gqp0v8$%nhqO06!35Ppa1T=cDL60Ub}sMPTe{Gt2(84mw7kW%g@)j9b-1y+_i?z+uCt_JU$-SXc3FRCIRU&oQA}*F){=&fCI)w<ATW`0E5Ay0);An)%0dw-{<R=CAYeL-kNL5+P`+I>^<*PZqC`g=Jwg{?zi)w>1!<;E2m=&^Q<_M4%xu|Tx6;vtGW-Ji`Wm=PJ)i5hOlvkPPgjd1U<t5$u$dHWN2teO@Q>NlUM1IK|p3web~TZfD1;(M#F$g1VXC{%MS^rYmuMT09F<q2_>v1YZ8)-R3;vfDv89T&q$@8l@mzXkW3^Utg5DVN@wLiaj60r5{C^E02(kjc#sy@Y>-Sqz`#HSL1RD>B9SZ(Nrz+)1gmFKf5wjG>qLV`8!i3xm(3VsoWJYREv|2hc_8EU-qf;!Bae}XvoQ5^i%N-479j{E5@Co62tg>3T-mP=lg8R~?d;-#qRYGU)e``^QY^OE`k@21#4{nsS|VzaYzC3ftYlT}lxT#Y0rOA*ARLm(Lt=?YAgAHt1NIaPq53Wr89jzNi$s@`yMMl9Aoqi9cPztyh}HhyjBnlLDn<X?9fjd@le?Fi1k@tElf0K7Mv;b!Or-q8j~6$yJ8Qzu;iGWg{ObuX6?y9yM&f_yKdv4pJh2Y1yYYr2F*J4WZT8{cs^*|AHbe_VT0?^IF6k3~O6%#)sWg~%4pW(<R`{46Q-rp+99++b0Nd1_^f~qJ5heESUrB-xSVtb_FbmCM8eM*F-ymZ_Zs@xSUcK3RK^FYKH*mjF>KdrpB+&yu)7bGt!_fRM=XN(uEauo4){E3)R_S9HvZ4(8(VOls2da|Hg*->mTTK}XLiaU2HRCPBx`ioSNaak*N0M!5dK~(G65NFJKzI!2rToFA-=vO3`K@}uMJ@L&5{-g@^jOc>;(Ev5W0nDV<_*BlW)pnn3LoPkp)@)TvD9@f#0<PW;&35rsbP?y#4Q`rXlP&_)48A*gCNcqcGNt~bDmB~mo-Kl-4fuDvOPzkHkY+U--NeO=#ndnd~ir4%~~eZnSbMycoe(xiIY{NFjt52l^i;(d$lYqGKT7v=bl`M<A|;L`HLbEoj4Rz{eTy$Yl}NMWT_mj!w2i;E4=%22w~iOi{VR*!=!;&;(WxOuf1t4cwt8DY72*~_%U${)Yr2uTupF$<{3MIsvqk69hyz?06%x6crSy)9y*k>Rw_i*AZf6AP@5?fqn#{P?*wJ*F9_vXfNzf2WIp+#s2gd$O@JMD2HP9}?O8)M@M$kFsqs|B6}(<E`jj7|Rh&`}!=3`Sg(gI?1OFXI=J(*?4`@k}pbKfE$)^s%+fMJjp}$(uL1PZoNg$>iyN*cgm$vQ<V+5K_E(Es^W>Bm4sm{y^3TljZgF;_o0v`f+ghyGWa$>Aa7V-~=SYfV@!$K_q%<viQ4^m+!PwRwZx~9*aQk*tx)GKLwM|h~fioZqu*wzc_#;O>851eJGUy%lLDam;^n;3_Zv(R6oVQ`DgBX}Jk20!`Hx|Ih^9*b#>*D=98Soy9*u=FCq()cIhXosl{3%AS1Vz5TZOQ&Hhk4#>`wbYSbmklmMAN4$W>Q6_=%w5oJ40rV6`~M7VuS9Eeq-9t4IJGvAhlm+Ds7Zg0TSSYg9HEF&JBp`QCD(ACwCXvDfBK+3_pWFlVGp8c=h8_~7Lk?A9%_K;DN~L0Ciw(KBMTrXwGtU*9IR>9SXvvg4C_@L2=;qlSl+2Jy(Cf>E*!JjXvXhI54qV;zT>4qSS7(XlBlQ4spSfk7sONFk4Lb6HQ@K6ZJ~-t(bB5qlT&v=UhA|iSL~8zY>2v7cS4P&N}A(CR6CWDm+AI7+5Uu3s%W}7zl0Df3pIy2JC%e5uLW85#~)m_N}7K8DCEbG0;WP@EM&^X!cLg$)(W`lwYcC*x%8#JN@f#wpe=TF`=;O$!62YHg!wQX(GrEI1hF!5xC8Z?y-)2nP`8je<J;MjytE4=W{&p~URf^(g*9X0M2SMTs<uuGJ>Rxdd^b;x%UbI{%r=0`d#^OH53~-yqftvt1ASnD*bfXsn)o9zK5`w5Y5*`P7MO-+l_-{VGTv%w=FvR(5m>1K>F%0*P+A^{rLe3NglI@=fp&2-Nmz3yI=G_im@p{AHw>=N-W&Ai#2z9eOM-6*IhG!cE>OWB)R7Cc$CUy$WOEd>D_RDoHp<%5Xj4JHTL!tVR&z;}uwNRtSL&+Ogd+QWCf}E{N_{5#nwO@YYcPIk3Y|qU{GSY1MP~3fd7qOPz=%L@oY*JKyApQ%BP8wpdHit8y%NNVOvvBKQ!J+TiDxlNJxM^?O-<OEwWa#UZGAOFpeQIgub}#oT>`-055+MylUhaZ5G!SYkASaE-zpQojL3K2qdN9dgxyI{%FoaPjpg~xqGnb5>lCpo{<Z0)3c+xm8xnj_AowD{fC^=s_5gd2EV?F_J>Gq7@cvDsoi}N%r6xO+bdsG7IqQ=odjjIndn%YK&81nAz&xv=l#4LiY{693BMcYi_Q>8PQ9K)vgo7AFwfXyj*NYSDnm~?Pts($sMK2w0Vxg(j|ClR0uLB=Jj{HqkIm{m%`rzYfg-}p))?b>_#~<(MR^RdbmqEt%O$S4NMCUJPnko~NJDT|tIU!aU6o4W*Hlw&v5dTGQQpS)Lp9<Axki)%I9qk5NxfVu+*l7Sc51B(b5X!bk*Z&y%AvkLFKq&|0CNH3bucth_UQLvmJQh@vre{`jmk`#_rVk2$SU@(tH@tQri>xcuy6zHyAPjip0A89BAdaprNoIgJArF<58o~3t3$}||m;-3lci3x~_Dc+a(f-*}xuLF2KaU>V?L7C7>NB4@`&}8uB5EgnCtBC5jSEjgmf!e~tLoZZ_y^F#(y_kVL{;^gNS~1p-%V!{w7uW5?lHly1L@{_sBY&zr?KBs0KKtFFmwuq13)OQh^o#m%7X$zFmyH26dxEdm0d>6MjaPo6>UP15e01Z?8m`f_LHCkBAed_g?Nw?{9>e?-;EHwxj(WVt5)`Zr_SoLP8bdAubO#<Zz=EQTU3b0J+}uX)ej)i@_^mg#+GgA6|e}-Qc=-IxHK#EZJt#W$Sy?a?TzT=kU{q=^0iXDb>r9DW&f}>S!=;}jVSS#&0D^0nj&8s8dpHRWgcHh>A5d>y<?{oA)Q<R^DYwtD39H++I)|M?c}?_W1)oXk~S+=Pp(__m$jmrqy)yhP(-L3?~a4fos2`^2oK>{SGgXY^?YXkZbGHrYmsuT+P_@3K_%J+iytK}_@g-3vlHPL;@8<Y<QqZ<nYDB}vVc%YWP#dKQB_Hgp`L6_lr-pHN}cla3(OuhC%ABPSUUEptKub^4#*)&YXf?l?zwAldlsQY<5_ILOLS4!3@9I>m4+It*Nzn_FpFLbJ^-(UGBt+;0R}SBf~RKH{pUfB7my6lD34*HChKmTS;eyc;4wn!2oVUvFv~ts2gExN!-N{Uph?H}?QY+fjZOo{vyV<G7pm@AB9_81c2c%A_!$nSd%CORlCY#gfNLztb04G?j4iArxsyO$8inuHq?#~*xEBtr39<6(VoSb{BUz={<KCl3Fli-r=_R5Uq{m0oPvaah&#yY=Dz#*}Q3cqtoj2gfu*`6P*F`>Kwy01DYs>QgLBv>IW>ivval`Z<7TsAr)4w_PUvohLY`0kKLE<$fAZFcI514&I0^v^;lh$N16f&K&lrzB!H$uZGmnk;D3^O;G8Lj96k(u2$ed{Tq?Kn0Bq3eXx+hLU9R6ney;4eyTERTs88hFnYlW?<tAP;JBuD+_k)FO$qvgZZ@8UY%k%(@(b<K|O0GL-z+z|hA-yUIG@9_Mqr;E8<bKQEf7^k6)(<x0Q^o&b*m5veYHNA_;4O}e&oqFXD3DH&BFoDx5+PG%i;Y<`jhu))~+mvUo<GdpPLfe_(}Z|i9(tU;_Z%eDN&zJVkK%5=YEZwc?`_W;ensecvr3jzF)3)nOl>RH7lnVm5zlued`a<oxBC(Mlkr(7`~V;LuQeho_W0qC})0*WoP&*!T)U0E=HwAg?>se{w>No$`6IBjE=N6)sVktK7EFAX;G`6wH!1!A1<hj27Rri<-kPvE@OBzeLX0OOpQTx$svosOm<OS3=&$V=Xc$F-71Nl+1x`fcq>k(=PDQ-G#XfCek!bbU>|5AKOf@W-*io$XO!k!o=paQ`t<e6K0+#Gbq_kPsV|Al!GtTgq|~icyqxh$OI!$L>LlB>-oH5#?kf9%q024B52S`yoKDlWrCCQ=NqLT*eJisszy8g@Bf1XH=*{vLW6Kozc9&w(&$|UzOZ6tzzEIEFw^e!#-WRtVFz7B+RBu6w~*wX!VGNJ`zUVgBP!2&5j%T)X<*p-G!u4aH=bnLya`m777|7V#P#=?C2{<ip4S(v@zA^FCb8%r#0!vg6#HRX6Y<s&qA0prO7`1V#%^$!PzQt?Lxu7t{pnZ5o8?^WEnf_c4#?^W918x#If>taX2PD1s#K90hINDV;R}8Gm?8u#2&+njN^GMq4n75m@g?apR5mGx~-PUPHK>x$#wc429M(qut?xpV`$l1TsxvCBH5!D5)U~MsBahkxWI)$;f$T%6QAf$MY#;0E?}DeA@Gz8(^Ep7-QbT@M~c1;qo8xrg6+mvYipIAEZ8nNH#M?OyWMh=9R*S5FNWL7tWq>uknXd&jpT|k`ZKqvg~ePvs}gBODPnzy(J<h@(I&{LME`>hcE!eGX0R%pg!WR8?KVQtB=IO+0X6&5RCB6~-D;V(r+4A{T`zw=G_X>6p`k5Bz-o-kJqE-3aTfjK8wv;<WuWq?uWI#ha*>3R#rb^ffOBlJS3vIlp0)yD#46?%X~sGJqpV*VHZX8lN_IGtD8x=P!Z;>il&@(H+U!TIBV#J`*I@A4@KvA!;}c!$Cuok|qD~`WQKv)vVv6r8?-U2@KFg;i6r?wRcdj1z(A^J5*k_Ula|S~ja@7LygUE7KJ9=oJ=pz<Nt_w)n;EAyeS;HcRM$DjrH}ct8Tgh@Ed8JAjW8|nlfxsG*QV4t*E&V%IL^BCRr<rnHQ8@8-NR%06g6_AWZfW?dh!8cYIZX&fWX%yRRqA*a(F|#d4Rn%lTb2gFzmonxk-WOH3QVeWw@=)e3w!)6C`!nJe(_e(Uq8?kh|C6?+#pW?Jz^DEflyF$GONL)xmR40AU+E`nTG)_mX+Z%U6H!5V8q{J2L)m$0s=@*cABKrSw(!9mhp5y12(^u5@}VT{@Km=Pr_28)EyYf3`5~7JR+F8C}c`$PFoJG>a}!NE@V!eczEY9W?ZPw_oIS~3lQ)u5)ruOB5|Q*Je3S24#&lDOjo@%95Px87^UzX@dG^wMhOzf%&0?lsuhH5>0(2^xA9fW0aM3Z4u3jzmh(MWCV3dmVh_X$)>}5aS+Xjqa4SWNI(GYGvfFLV!*0T{EdIDF;iAE^5<35eA`#S}-!N-SH-nWA@&#*GcAv8=@N}!rT`_LK-PN8WMld<te=xxdgIc^J%XOi*;#zhKFmOck#0eqYEGh7<CULNWu%W{&oa55jp2y<$^w#W$2d$-3$$ve{Uc6dn$j)zWKZ<cejVc3gVXnzBr@>j4xM*^LmCeA==YSJHzC4_d<L8ej0rlv?aD)h`SLMS3?L~P!u-Z__G?8dx0D?Uz2bTjH^ElyLJp1nBB^y5splY*q5s6WhFTNgvg$K#-IuPlPystCa-X#?pz{^`|9`xc}IZp=x1WO>-kCICZioF-Xhr|ivZdP|7B0%|<l6aSXVm)vVKiTy@=wBR6MVw4Ip{?BIM^tp~l$+ShAwX;7cFRxhAh+HDq;;`1HL=L)Z7w&YtU#G@Ho46f&VYF6j(V=k`cJ^ycL>ye9_=U2^;_*Zu(=|pFWUexhm&F37}}eePu;zMNW9cUD7kpiK%g@&`?rhp$echK#nI^vyO}hDyFf#qT>S@Ez13ix0i&JV2B_LgWgi+Dc!=BxOT1>J=V+@Lk3IiC>rXm-lpWQ4@?(w;!pZO)Alw%526gH$(Glh7V1<d)Al>BbO9wD;fMIJ`i;~DWnSjYG9o&LO-Uq!lTIc8;^RbI$jcf@CLc5|gT;{Eb57a=ZU=oHNuI^WR9<&6Hc_6=Zj<=*t0%|pFh?tk0!@9QrTKcYqZa|FXP3GPszN^>6^QS-61i1=OO19LKOhHx%y0Ps2eyonCRR>ca=g*h7_fw&4hjw3PAmzjWvLNpT5??dR9M1#yOsBW*l4JJr5CRqAXoYU9a%+mK;2Go@;hbom0is5f#3h7ryGRl%(Bgzb^s=L6DiLc)n+j1(6?87=g>WLQjc%x3%P}@s=+#mg@a-|7MqX#N>+x^FzjN4_?6xu{g?=HbVaTKqScB0(l<|0wSA_iGK9n5QutNn?rE6zu02|_x<7k(SBp!5SY@&8N;Uy>l!;lPEK|0{BOcmowTAE(gl*9cCCbN&jWYsJAR49Ya7+#euimIrm9E%UI7izWVXTM1SCC=HUjt-4CJ77){dzM5UWv4ml;`E*H&S8*zqC#(|#;|o<C@O>LjP!J3oz0Qgj*I|oXg8*|;@8?7Lz!G09&;cx`lLt#*RWq|*ZpPv<7y2>9hxpBY)Nx4l_AMA0w9IV`#(m6Y*a)jy7f^Qf>nEYY)c65ADybN2qKu3>e_#s{*+y!M#f*V!a3sMuTzZG=q0)mwTenzf;D)<)9cE<rF*uq2D<n9jG@yphH>?>L=amx0!7XQ;ffltnF-0na~Y4Egra*ppv0s(xv?9^7jO-lnurt~OIOj<))orNRjh-;Vz@l``f;5D)mvaod<sFxQeatV%gj1gB^L}IpyolW&h{j-!VcB>)0u!Sva7MB3GdH&#AsGPuR<t{7c#fnd=?+45~4I*tY*ziB55C&3Rj>^HH#NcDZ^V~H5$#?V!kAL*Oj70d9>F~5_;8%%tl>5n%95fG-wCVG2)7)QgF+P|N9V%<T0@EOx4z6-Fk7MIQzd?n=cXuJ&S;gq%D4@pu-A&Eqa|=RJwUa0V)$)l;qN&Ud=a}|BlS_<o#^kYmXayfXQSo0&D6o!&o4tQ)3pK1iU(_h0Rg37`aPyS)>hpX{LM%7a1iqQKcQNf(KW<FXbsP`Lok-@gba0Z9iR&I;GH=P9k5WOqkW4N5%X}r57)#q%pu6wNm}buzK5APaR+I_v6G6Ub@SS1{%WjB~j$ovs^Z#u@d(SAgg?JES~RS*1YTZiJ9f;p9&clCRWc2oQ+sOqiY+UqLO=8$brCLr>90d9&|P13nVD}HOkCNk^{`{))G~0axixuxxVqHL4eteUUZLennNJ$ePr<bm8XM&!84x`3J#iY>K1Ap?(?0m1=QL<iC9I4Y;pRbzWW!G0aYfCRD{Y6X2zvX#yoRTUO!<LTV6zDSyA>$9``kTyr${<N=5_`znKG4{_U6(S=g*#-rs!v8+TF!2hwv{D9rrJ;|A!FIx9p3rLt2Z^t_QFRB3}NOyd$``Kn=tmuA2X=3s|`i#Onlv+4gM70m^^j#ac+1Mh$pWTM58&ML9v1~~!$>v9A}zLCnqq0dWQs?Ll^c1Qv#s7s;tBp{8{&~9!ERL&8TJ|d&Zy9JC+d3U?kvzcPIa-3DmVK*b`7>Lvu(&cvCjf|!krBuV3q(pw~wO_iia`t1ZqCQ7|_1-Dc;u?55nPR~z*q7yhK?Dd;9v}v6!$lYC4?^MvNM4HYr(02XQVvMX0-8=1eCA&zA<Wl>AYRUq=gQdGWjJ(X+Gq(W+DeZQLMF&zsf$G*X{&SQIozb-=99`(h#l!=PHPNh{wO*~AgIW7V9+Q0-@blZ7&@RKFRCyCA{LTgamADYJ9Hh;1%q-letEsax??bEStG}#>pqNww~8rz@`b^oa;p>zI0PeW9QiHb_$DXv=I{b^oPA(WDkXU5>rtl;D-HtPeKUoV9I)NSTe`(cLtvWROn>T)T0rnb0Rpi=J2Ex!X#85o*pgstoaP3(RupuP_2&AqgGD(iWWH(bJ%7M=UMBo@ar}RSGhXyf{(wxWA~2d};_W0?e-QK!wY^Q5PYcM<1I{=|=7=ALFlsJu8;Hc^1|jg^R&|L5D^8Id%kZCrBo_K7K>W=%kX@jpm|zEslCu!wMAe+lzN6pcS^|o}DJkeZ{DM0BQeR*ND1FJ08Sz0(j`YYjzRR57jGD3hp#Vs<(n4H<Y9*8w`W?StSq|6{tvq!H2dsQ~uPk;aXuH{jG?iz<!!2VG`&v-5{K4ZMGqE2)LxIgG#@vP=aXN$>b%zf=Vry_+z85VFMe}dsDcJor%7;E~c|~`H&c^@wGPvUf0yQE0(R}6M<F#p87~pQd__wA(jxmntWX%PBY*d1Iz>dWP69FqwSubJNHO)1{KI^X_A9{bJ6-4R+r?@rjV?)mJpaIhH52j>=WiHkA+zGPAmk&CQ`d$YwmB@rT+B|3sr|>nA^Ce1lo_Rc~36>o&VTocUzC!G|gLKl%9Fl(;;I)CKgzZY4!v;-~XqsSi`@bUh<CiupaQb8;xw5}DI$+*^8cA?CJ=f2Y8AEY25_}2On%wyhbR9zXxXS;KORx7rC;+HGO*!(R^W}BaTf|-~ZDPJWiTcooM3@ZB*jgWS8Ui94vv<MS_ZPO6e#flaB`d2~z=S3Tend2`B{3OAi}Hft2x|R$qFBtjYh4eaNOXR{A*eA(pPcnmtS_jF)Muh(1Ht}Uc!eRZ)tA2Wvg456d$FDgzC+zlvO#2MsTso&kul{D#_D7+R|wiXQU)Md3=WE@RNTqQ+=+fvErf0yP^*>sz?n1}Z3=^}nrm%NirU`r-4{b}|9*hM&<VM}tg;UpV`>=ktSYHdUaHVT9xw(|`{Nv25E5w^gmGp5fk=XNAQ1u;>t>RNEe1}>FuKkt1rP+~HG*zVg!GWa)xL+p7^|a#EY<&@{+sB3>8I-K3Q6k0R=(R?XSs>Xl%?qxA>qVZ$k1Z48E?8m_6umKCZ*@y^seq{0Pg){2D;U2PQ(Ez6zJ63IHms)QGzDVUk{|-=cynLQcAjQL%+Sjn`KQsWE2|u#rMQ|1#p$r4a{K`kWwL%08rta1D}AZ6{-1q575gZ{kEh_n!M%aBIg#~bINM+$CGBV`(0EbNVm!1W27;7TsAXE8;Etn3hu*AHD{IJW`9jq)H>0CH3*k&`U{hXa?OlaDa8}9WsihT=%f>yp|{3!opGt<1OE52?UEaHd3pk!a67hofr*5*8S3zx!=PgOG(i&b%AT_)9|DEhcMAma$k5{AMK_n?D9Ivi6%B+>*0DlUN2-~pym0a%|MaPTHt-10m$yO3@8&Wjt#qrq#HZyQ9+p<ztqqkC_?JV{QPGaQ(>n78%^TdhL-}#WFZ*ylF#UKFSMpYcvOb{SZh-B76<-$_;ksDziSq`ZHE+7@ap!{x+38RZ9NNI1`B~K)hw|58vrqbTL+lQ<OFq)B%@*$(TNf^=r`M5OI2+6}4a}k4k6LL+olFCV66RW(Lr@asmTYgrWD13k9<ZLT2jC__7s#peQUB_o`@8bsG5nC+N>W0`O$ynr3B{TzPJzv$3$uR$nY%|NbRTzxTRvo^T-!S8ZR!u3x{}32Qh?pEoP0=x@77%&jN9(LmciJtV{O(a(~YD#KU0lQ?;gcLJBlAldC59PT6%tJg<-0`;UOHB2}9C=$pQ1`TnHew!JFgs(`!YWUnzqT7ht@rQj+y6;0|~P<dakzIF*{+i2<hVPV)X1hXQ__w#xn77$IGEovJO7G0kFj!=o^xn6TWj<gL%+Sbu@M?6F~=r6a=h7w1vt+(5LE_k4wJic291oOl-eQUAuViZE8&h?hcj6uK0$t=t^QjJX~;Mp@u?3-vBwr)i_NLN)5w1H<fbN|jGN{_@xVP`S;;N~cHjPW0onU!_+y*?|))+P6}s3;Zx2d-35|?28IVa&y62nvb0%MtkI=#gqCN15!;SuZ%wDwK{TWNM4H5Q<vT`JB8(OaBxfNGKg>tRkNU?t`sEdW^i$l6^RG<dZzy1y;qi39E(TYMk<0Etkxb5di?nZUaS3$0i?v(43xiV>>8Zv9<kjBJL$GT(t7usaDOIUV>7(G75+N;pItVXZEi68RK{$&@Oj!c&Wd%flVTtn3n5Z6OC&??2_ho2Rp`{nFeP~bYj&wa;v~}yx-1G`$yE1Sj19d1xG>s&R;pKoQ-oV170xGsTr6RFeDiv8JJUiISgJsz>*A=`&7uQFut7etrzo-m=m;6uC;6&B%V_*Bgih_RJ0i{O^=w^Dq(biohjC_lUQ^+rmr3Zpmvah#Ethia9WJ*y*M~(|aGB3U)%*Z^ve<?y+H@Kp^#K?Y`ie>UxG0q5q)#y}O@0Mt$pK7Wgn1ZBK*Z`WLsBsFLxj7d%?@RG#3Q)g(^S7y!z2<SyNDwjNm(&nl(b!u#7*9ysi-1Ky&+>RllNy)H6$i-tlh;dIWL=$3#<*wG?Ya)=-o`}yZw9L{#zqSd9AqP;<JFaj@YZbHEK<mdVLKBM@W0T&@cukD8?wY(A>BR{Hjqb`H~S~ftEPTSIB%<<if3@I8o^*Lj*IYP1#BN$w_$%wj1k7n-8j+nN~RZ6v+W{Fa{BtiRsKm$*@0{3cO9;LM@*#BZSJ^3=2R-@J1#ugm|JdC@p0^)H!3=<>mJ?rFszbOU7f3Ra8sdXQ|<io?h63E&kNZe5>)ui*mff$8?@NFot2;gJW$`Fc`{<tmcF@AhsADB;}oH8y1)DJ9W(uWWYsm`^8AvdxvMJcUu1||H?(iC6ZYXF^<lmR$%Na?oB%)&7%txTHSjO6~mv*a|PEB7zU9BG`hdPHNO58X-cKkyoA?Q91*m`iX_=%UeBAmG_uTAP~|E&%fr-OCi@VPOV$u`haT2aMot}*)$;vf_cK^;c{g8+`;4oul_rmBhWP?T-?hhUp!T)Q0zTfgt+f%NkUoCkxB$+F`CbUkNKMA4>L1<J|A<Rr9V`8)B6Nn=k1IQds~t3j*CSPlemi}_)}EaF$O`w^#3ejS{dz$K^ZEOmI3LhV$sAsevDZiO7Hy)C*pkV*X6qT%3hT>%1z?{j9R!FPZ3hX#xv88Ci4I?Q_^(M586cY+|G)&OB8aOwH=r-;;<bTxNTQd4Mvf2FH%mg>)Ty$?87%!+C;%omXO5Jd9^$b*hV%&&495LyUE#(OG#0e=J9b)LIj)U6eX-w!!709?CLl`Os6}~V3ELjMivkp=#V{f21rxerCdY0_zGc8|Iv#0>Oxa`zs}GTnl(28aHJjj}%HfL&=SrMx1eUnV3wYibn8w5#A_=G6=$v<CCz1(OX*m!deU!Ygq^gTT0s$P&YzO*ji<Un#y^po)gY!*+oka9&l{h0)lg}yT2_+x0;Zz25-Kd9JBgQ(PmPJ#LJbjPE2>!IT`DE#9Y+bn1kJopZH3gG8y$|!tz4|o_=SrKXL-nZRS8jJNG1B@(MeN#0>W)LOy<sz~%6MJ8aJi*oj24;d`T(`E3-oJ-6C^_9Xuw%LqDvViK%GN4ldi_i&1%V8eY_Pqg8^-M1vj&{a(W;W_si1aS|woe>mjsMmb-V<nmG=A!~uJ&V#~^(k86C~LbQ1I7YVZYorw0pfR&2vxy{wvGmI+^G{ljXN297}ZAp?9)-A`cEE+F*EH&1XP-k4$xQJA19RFF$PQ(t|;!ksXqGi`vxyL|UamYw0O!+TjbVs)YUdmh_0}S1LPuZg5tt2hlSj1b4?nHBVSDkM;@lw}~3#TlwPB&{<NABqolL4{SH4SEli@AdA_8?&dc@?!^e|G-{z>t-wmMZmwZ2(Q?tHoF@^kD4wqgg!NcwIW`2}K;phK!u{qayvovIuB9iyga5xxlcxI0ruv9hh`Av<?fe1TPdZ#Y)83v?EchVPe*vk)(;MAaqeRNdLhgVn+^{G${zIYbq4bzt>lIdS)=olwoj>a_I$eXhJR;uu1+?E5iR$KcylHXQy*YXx27bWQQwFXzrJvxIBt~Y|bnIlPk1PauNNHQ@~ucAXS&SF47}|G3PeNbJC&uXoT2L26CLDCIO(mk~F(&<xjgjbSg*9=<$dbl`ZiS|D(<bj!U0<<aD6ZS5+VtOIr`$N|xtLEuk7HVP!^iZs^=S-&~Nq>ap}(L>y6ndX?6D(sg;mB}R{m^tTXzQCu>EBGnyZCeu#uFJZq?eoTu015Q!3E-Z9q4sht*((sr;(&=|}$Ih>pH-a|lUUn*j;R6{TKDDkCO%g3?YP978rO345jKXwD!a(IlUdeIlQW)g?KPC~~yglv0EOR;g2#b*J&H6Mvp9YE)R*Rf}Wo0qnO^^r+&T_|744VOa(_azMC{r>BONy#y1{S{5OY`y^Y#7CNT|s=8n@;7fd~tVgkq#&?`2zK|CN|e=fY&KS2O|j=OlHU1%CfbP2kc&)6}ua|%Mx_~baiDstjfq4q{2%i#&aQtbpa=9p|yo1?w=9OBSI{|at#Q@mD@o7VvqeG6k+_F7B)jp<@n3Wo}6e|nIL3+I^jC3Z@oru(2KGF>A;v)H&<{UgqW&_Ok3*m7DXYQD6x;ID$$(YamB?~aMnVpCVq8sDje28KZO~Y&~mfoJ_!ItkN5vtJA9rDOm*od3@mJCr#!qzUCbsew<DL-2)GsvO3~%A(lzr1k!WDrAV%=3oHju|u10J13oB-3eiP&gPJr~5?0ko3IzfwA&h*d-Rq^CKVpw-L+}fUfZ%SVLdxQkE-bFjC`=6!nI7K1-5g^;DmI_Xb&LTTwN_M|G9&W?_rEUOg@dTy50(E$3_fbZ48&i)cKKPdwb<XpGy<T$JV5SSX#B5LLvrjH<7+DyHGnj-&DbDz3+z)}20`@9HRa1Bd(YJj|quMEqvDj<Tb%0N6ka^nWBDyQfMQsKxEC)NAJBhL-6Y?e{VH=gJGyzxFdlx|18Ee=ock6HF;hTN825`N#WvX@|4cWm^XYzrR5AC&&g#E9|8QmLyS*=KI8zkZ3d?>wDQHB0b5#F#M?7ryZo>qbbNCp*AG(W=?^k<Z(izyOoPDTK~nR-qex;%6^adS3uc#gA78(m5y$puL<dv{3wWa$}m1Zt4CK#n4r`RB=#ag!DAgO$~4cRe>2c60j8Kh{0sedtAD^SVfFKPnO5?vL!31}>Z~+ki!=0lMpyGYBxyG!czJ9l7Z%O~3^1F7~wGYH(d?%1HYBE-D&Pb)}q6gjrFTIKc^^+<9=}z!yps_R@al;*rw#tv6I^Q&hR5=_N}g!poRQ+lG3sNgY0yE^&fLK(*JTR_?3oB7wJB@Zxsf%2{7txs&+^=^+-|JN=m!qssnaZf|$TdNjrI?IS&o8>MQ|ewnB&a+3u@@}5PvLn5nvwzq_yBV66Gg&0<4MSnq_)Qe<_1qIU8jLb`So*#;H6I1$PFV64%s$!3HAbT=g7xf1{REio`(j)Q|KSOx&O_#`7v~UhJn>g+Q-)E0HaAm&Z3hzgP*dubAZ!v#ilE_iX4<2RE&?$gbq}DqC)0r*-%C|6N51_pO76Wu1;I4~=q=1gk&HoJ~u{f9~0I}h6+7eCee_IiF8Z)|?c1+%v5G(J1%(}+XfWUX<bgcq_Q_ntJuBtcnQLnhVNU6m>;Q74R=Ge|xt`_)%pel0u3VgNmBn_lNftn;S>Y6sF$tfg6e@X$xe=6E!wL<lYa8EE{x%E8f0<)T@RaQu=C*B|C=6DRg>2Av4;mZXI$8rWxDciBn8cDD@&kT`<jG^1?HF>F`OH(a9J*fxRQC^VnVYXzdM@K(4G8m4+^ZG0P5;UiLfXzIqh$DaX5A>w*yq73QbK&Lqb)5!@ihehoXKPpf;9?i#?Q}E00}??EZ5tnQkNU;5y06+uKxsl{MoFA|bh1f~zj3(qJ1%{KtQ^ogi98g5%9eM9j0-J%b_Nj1SQ9)J<oAijF&DYkCRH!?g5lQ+x)V<ViETw~E%eJ0!X)E@=CT55-R!yAYq3mAkt-?N%<DPe{}yHgIhj5#=uh>Y+chz2<D>)IJ7cg_fMfWjZevSU9d8?OJJ3+D;z!D;HYE;}t3M*oUv&Gzkk|)xA27X}BVb!x&+exFiOb+X2q*7Vm#P|F!Pks;StJKhC(sC<J#8sYZtRkd)9WEj>F8en73Js;RU*Lg2M5OgP{9LMWlMDjHqV+0?j1$~{1yh9YyIYXTtgF)?o5x0uq<JT!4~#tIO`;{YI(4ai2x-HN^r73A$IM*a2&m&_Yo!R8#Amz^-!mWBSW1IA;7haw!!KdN>M;Jc|COLUs>c-0D2TWi5(-Z1raMw7YJ-Aa1lAn^AC<5C-pWIq&ZtIy*A|&OY?|7%#P}xOeZKv_D5W(^-_I6f<)Cq9hl)J+5|@Q=6L`bfwMfkd@n3)DJZ)=n^EdV_GP0pP(<%#;L>6tT={`}&m&fZ+)oXU7uVoi75_`pIJO+=MAS(qnkF!1jsO2JuVHL%>ki0Ze$>$b`iI~cKoDz+IsiZs0KnZi^pwAP289!%sO(C%5h@r!#thsaJfLKR=#s9QwQBBeKD)WfBvVQ$rQEJU%JJU-0Ehrk0bc=P0eAuX+P-u5FXuxj!u==-4QGPFA`>so2whg}?{y!tGdoxQ_kJ27(Y~selAy`>`d;<_UYOaho{v>QA`pi~D;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow<%mfQI82tbD_F=N!6!&sSZgmI$gcap6ovWlM6!{pm|>`?BR`gWt5@H><0@Hg#(vsBXSwFipfJrc$)sHht=z>Ner)ce-{mIwSVz8bS~$kvBf?fBl~4^Yf>?mG3WT`9X(?VPeIl+>bRYJAcmyyWK79ub}>y;%F*jcG*y9F2ykTT)Ku3{x)~_cCAo%1M~@vo@Pain4mD1iOWJ$nM_==ECX@DGOR)~A(4z|rE>k{4Z_ve&dsfUw|;iqpx@`S@nBr17Qi5b6@XPRh_+3_sz@Om7a<a)1{!HF;?g&B-&s2~chlQG|Md5|?`6I!L;rqXy?^ZsRW<qu__ziIZ4ByB4|^!2!&oR07&gt1A>7t~*L{hq?D32!th?-VN^@PQmrM5b-hB7ue)j(;xoW9s5hbu}L!o<BD3FryxpsZd>Yw=>oq>R{bM=QX8IJrqb>D5x?O3?Ph<_hpg{z74Q|H*9bFHCKl;8oUGVJ44AlB97G34jRuGR6|$FBRINT;I$3Ijn^Fj0a<lz<afh3V<sooli?{c!2PC5sofi5;OORee==dEslmU+4j<(78NwvBV7f=ew`Y@4fL6LFZ&J2#k`HTuSP)dj4v<a=%z{9{(xB*X!)i-yck!pe86XjYPz>Ury*4w&ptcJXhZ(=|V>%psEQnsGLHKdJYDw$gs$lR@xu3!gY6c-evU=DU&l%fk9*%P9|1-h4L15ZP(AeUAwQ``+j|900Sx$vrCMs`;_MvK3{#_;HvVv+W=WOy{8R8Tp|icu2}wMx;8&&>eLmXvTLVn$H${EiA{{)ZSS2F+W2_H#uAe;#0y6Qfo0nDH7}Du7o=cu-K2tZ$-ILQR!$XksoSQ!W8$S1X1i}oTax>+zo$^d!iT8T!O$>IUxie}CZmwhbqcpfpb+Te!+ZkfqQP8VyVsvvHZG(%&NuZr)KONa|0s+mHgwNHe+|MErZyBC28sw74g3h#d#)+;{)}tgYCpvj*rKALaQZ0_x=!}LT%{aV1e*D&j0Pe~kl@cQ-IFdbG}V|`yQd-+kzJyNgGu)`*p*=zO~#3vZ}^=0UTV+4p}4RK*hL~jXxejz3qzvP$0K|cu9UK<a4Hy0!~_jR`E}JTy_2CUh>HL9^$vyMtE4iR1O<kn!VSK3rY=fHWwBZ?t>&Pnl@<qsC9&2DiI%OjM5sz)WUaQ==!$=_cEV+sJ)shju9^SIu=hos?#pI^qNt;E<tENuI#+!NyL+K~J(6J|^dXT(7fNlU0)+P!nfuNQ&54{q)`~QVo*F7xCds71VKp4sp(hU7nKU?%9J+dV;8ZOEKn)Khsu`08OY_0fXr4x`mO>`#P?`V$TFc@XX-FEW;}mi@g&s^H2UAERO-hnaNcC|jO-!H8Po6xQ$)mLcP7kI|ll+@VObs6ZE~<>fLO>!Sa<Wbu?SaWMX?z?`4<-lG=~QJ*OdF>M2Z{51U<$y(q-BUgql}mj{z(T67Luss251(VM%GXfeJ*r76le_}6xnE$3A4j7vZxC#pa6mi7%Z41U}X|(08Ex)sLWFN$n+6;SRWtp!|F8HY%ns+g{Bli6nfBbP;xMFL80V8f`Q2{Ffz+Ug9HOC&n2yg1{E?>Sq<Z&qoZS_BNKTviRA%_C@N0_NHpqnJ~|*E9UveTNCon%O<@a>ktKhFxA)s&^WJvq@7soeFd7w1oC(Z?PpN}(IMs&&dqO-UQer#|$M|*_u3<C=yJYTlyS~5KASsy5J*Smc`?S((R!g7(V?CY<4j=sP2VlSpkEda4ZqL^TFBr|H^N~D%LAWR=%)*7LZZG|qVVM61wPLtX%II(r7z&Dn=6Yrfi07;{(T>M4gaZHs0OO(nC>V>!;xegFRaz?_OdW4Ma_T}Vc0P?eCuNZ36+>4p(ScYvU<{iTGMUCG4_|(Zp>_=>>++Xbfp6&SQACe;Df@~Y@f!9t6S5maD4lfN%?&p7C=WE*cwk=wTaiNT144x2N6BRU!U9FVfJ&OcumUD$Lrhyk3?n3$tZ8_%o+=oeAViQI{EAY|kWPR#W!W@8@u(#@iHR$$cfu$OUJJi*Sfo<n-q2tQY9RDd!lN=nsf1;L8HjPkA1Ek4WYAbnoxQ`<s{+h`WDr~pQkEO>!d5h824#q(fhf$0Z-xX;j1j@KIAEy!L5k<-ndIgNpU1~^LXD6CK!dmYE*C`0k~Cb~rubB8$@SXeWi)%~?tvAH08CKRctFtT$tWt;(+Y-cQV(mexzICj&5GZwIEZ1Q!J)b2&<Vvn>2#eDQd|!z>Ytvcnl6wP0@j2Bj!6zt>H&c6cH%Q*;JD*?G7y^tw=9Yg`FS^V*<(yjmyjI|8Ajmasjtfx2=K3*=YZ|h=^az{qY{>AU3(b~U_E<(D*H(RAvkMdL>N7xY(SBU_kgQabR!gJb{^pvb@Ak$HS-cwvS$ZrDmI$>XRF8X=ml7zk`XbCmdM{~uM_4Z7k@?p9%0bv*6zh7El%$>+9*q0otP6>8)$Tm1_6Mx5Iv{8n%(HqvM%!ydfg&pM|EU#3*${CnxG=Zry$o&wRNs8tZN^D$=xEa&$MyIBnCYwr3l6F(v5QM7zUNCded-_qtz?2L^SOtH3T$T5;9*KoX*r+*wRUYMd~Mc+<VqF8muc6Kfo4JM7)xg(No!qK$D0deQ?NV=^DK(m6vj|HNBTLN(DZS8IyKj!7YpsJO;=blmfH8zqlnuJOxjO^q#09h0jTMh9(TUP6_6veP`_3_J(31_lRh<-j+#{L_`TPa1kZuadaTb6zUYznd(40QIlPfwSm<4SJmu%$+9kq2!yPn8+t5|F01Rc^%517RI%2^Bmka=zEmdaEdXs@5s@`D+~VE)E>mhw&hQu_<<Io~Q;sBwL&FN!p~_cGj2(}s9urcM5)P@M2^Sr4pV{CVq(?cqyYR%x0~Vm9YDGtnTx{b*Y+4EBzgF#>_tUskiI#C(Fv#s|H|g1m#f|(pTIovpC+=K^gDRCWffbbxl1tHcPF%5p!o|qUvpl!-*KLX&<4Wo3?ZttS={+^@pW9KkFt^43wxIGB&O<^|n!)5t*fKvIUZiK6i3W$N8Z7C2eud#}n_MYoy_xEnPPI(L**PD8SXSf~JO3wpqeYWB6Vfn<a0%?P*Rw`m&))C`B<9(1WUhe9+)&i@RY7j5<@H&i<=i6WpQa<15kgHpe&oaVdr0jD8;Ce$0f3#)=aXe)UO3ErFTzH>G!%dbbzR*ySJt;yXv=8G@D|sJtE>IKeAM6eS4AH3Ac^gj^||mu%)aEjFpLaAE2B*vxD#lEtm(P)akD!}tz`xtMc!ZZFGs_v>~#d+1nym#xg>DisY5bvmW2#eWv#UeW@vSqH8TC5Ij6r1Wx<5feK#l&vyk0X*%ySjRm(Iy%jrFoEk}zmFPzn<alBVyI~ylH-=jDRGhbzbZ%o$pzQ#cJVyD|5@O1qgp(j0sbT)^mgSqP3w!$Yd_Q#=ZSQ40mEt|>Ss-Aozg6<ewEPm?W4|sb^x{U{ig>Kj22|9Y{>Ivb+7a+S~VQy{5y37Q3%`5ZuhRgHHMLh?I9JaTImh>!`!>YSCO^EX_U&%{vFG!M=S0JDA2fmCMzc~e77-f>+)dSwNcs?vAbYJF#nQ`Gdt)M{#;*15`^3HD&#QW2`ydlTt3eHZfD%<je!LU}F5n-l5Tkk;pY;0~h5B5m3z10{gTv{tLK$<z#7&U}M1sBxgSul`XGIu8m#xm!PO{eFe1RD5IE;+ah!?jCC{3#!{C?1h@A(Fk)<fn>=0DS*R65OF#HLtLnO9z#)rN85Q;nz6o#n#oI(xS-Nl0(9{&Xmyp?dTBUs&V8|m`~LvEE??kmVB}v$ig&rls^{6P%OMG7Z!PvYdWxq?TBsi6WpgnAbi`;_{EQWnR~L}TvbBz$<+8@P{N1<gY^FANN}LDX@mpzI<xmmj8OU<Nd+fH;TC2}4m4rFNx{1HvDyu>IsMZaS0eV=3iqoXGV0{RJE(IPZiR0#DNs`k_tFf?A=cP!*5q?1N7|izuWRS91jsL%O@{Vm?(XS#3=1X+Jq;IvV3m@xTA|T|DR32`OD(shStc1!pvD+7^hWJ6$B#a9I0DLZVD6MgMTE%`IO{sP4BkG1d+S8z_KcC+?{HNMTZQIhp+s03&R93!5d&QMmI`RUF_ojYZYo&(0{2rVY2Ww<hZy_O>otH|!~Es*%y(U;>^NZDY7)}f;_}i25}Bzbd9i}4GoncD7}w^vmy3_79jLY9C^+|8O~4$=ay(!LwHKq>%<@z@-V}<L^{Ce{fZ=qYA4YK`B!~T7um5R*&?^d#^3J@q;3v1Ze~X5%17{2{H)~<tA=a01>CS7Z?SgmUrHL4+rx47u9+AZf;F=I(rC8LROx?*QUl8=>Ij8S<%zvn(#J5`w9EZwmeVnmjmt-KtKdenZkDcZq(~S-WeMAzo<~heR4p1%;&`&(d<u{aFPp$LolU7hJPAUWI@JPUtQ+%FOUd5T>b}Yx#ARCk0@Af^}kW8cMwQRSl(;_zo`SAU(DVs_e1#<iHP#&`y_@w+1!;3jW25R#{78a|c#|Py*=;RjXPch-txV{&;JK-8Jyb9^rRA_?+iVUMOa&bR24E|JS-}b*GPG#mPPzknHoa=Fg<+Cf*fyQn(XkMEXAPUJy70c4>ZNtX7F2{<PmfGuBgP8{f6`$#JBms+;m5(CP!k!Xq=N2t*`ZvKkfEl1@(ASRc8o4X3nt?_O9rxFEvd^!>!}9CkzC7lAbQ8Ccv<CWe2X;{g>4tL+_nULNG&*Wk<rF3Pq4d!{Kniemp{l>}r9@d5%V~g@OVNv@?j^3oUtSySM!Fjqb0i}oRaQzhUb%Twf}-gFptA53G9f*OUyLh$y_`rH$j?`gK}pUftj$B*6{69Y4oOxmrfC#Bt3M=vvGq9x{RHEay0S=Q@+o-?=S?PTfrJ?^+6)r8Zrb-9suX_AF~_lLzLYiuEe9PZEh$V`?p90KfQt`SX7E1A?oJk&k|~9zMv5u!))wg|_}(pxP4CEVpHn0=_8UGiCFe|STOLj^2RsISb^!J!wPNM*wg%WubS$@}#cnn1<F;x0-;VynNe(<$hFI3I!5=?snope;Q{D~!EoW3yY~Y_AQ${WrM&amhYtS|2W)yThD@R|}R3*fr;#pP+3CE@)unbhTNymI)<WFOmFPB(Ce?hm2lVVaJ@8$%^X)#edb2J8KdFz3DaAJ+*EViga(7X_f%U2X<pg~}d#*R79zu-s}n`sbHGr~HlsoViO9?-#g0C?AR0gzlK<!RopKm^wvW+EL_O^|io{7C|AnlLAPOFpZi*W7~YiTubo17Q(zXsidEMq35yW}Qbe3RXRZ)FLQ2X02c>?or4;`C`W$;1h^~{yk;Hq}#G#>wzHRuOO}0)SvnKF(?pUcVcfQjT{F|pn%H9ssL~NbwGn^`9y`ql1mo~Iqy<9x+mfON-p#P3PkmeTbmyL4#OocF9kBC#BJE13*lSeznMt7-DYM?!_GT1?*$osmZN=;{BT(BbmT{MG-iN<NlTsi7cn`+_m*Ufl(=<g6<`803$;j&b2a;u(Q*5Q{#3i9TV`RLNv@@l>Q{;YM4)zku4OeXoS+b5j&v474{X%_85QR>E*DbgBBh7q3x(X+`Gp3nHfd9-I4o~i>u{MLe9IM|r3YtBvM`AMv`HtN%#$BP-I1;Ly6~|}=mtVwxR5lHi&E)s6>1?^AlFf(`kiaKSXs0RWxpa-Q~5>RMNJB#09%G#D@%7#k)B?Co24|4GdYyaeo=|jtrQ<a-tJ7;LZJO!e{7krEJcfn9(iWTb#fW#Fiw&)ZcBRPpZl4Z4+r8u--19!U6c<M2sE{E7h!<y<K1EWLsq5ACV-JJ(bS_%U64_0IFj$5{sZ98g;MTg{FJu#{O?Hm?si(Q8}pnk^w5%2M8}~JwV!Dg^yOI;H2j-MCNq_@7l<}^8~2+y$Je1ue@IiN`bz#;1z5i35q5(`cA}Phc|+A@pa<;G%=a!f5c(zdkztHy&6Kp3`fhXyG*J7%w)U!}--=iriYq>W>1OyC)6G|yZh}eHz2e(s9Won<NB}h9CyM=PPx<q>mb4{C#88vg`p;7%$?nTvbC>sx!%-4G+;Aw{05Nph^%j#A$WozY{tJcW+0;V6Ix`443l)bYW$0A4C;r_4wi8p)zu}=fn#-xAu0bkBMdFC}-We`P{N<%d6O|T9)2D=R3N(VoF5UCh;7^>jOz=DO>kuJ^G&=cXsBoWgZ>N|iS&o!eX^c+&b(vc?AdAP-fuukkg5TNB)Q*ro;B9}uVCafBj#~BaRHlcUG%!3G>;OagGSCpT`Az)Ov=P)ZaN8<3ZXVYsq{R%_3Nvmu;%_icTm%Ujb_AA7q%s*f7{hDZx=&8gu|L%pAd}sLWZzLY>~|A>9Y0LsDZLoGJVA+}`z^q7`O9+JSc`JWYgW=>FJsv-hlXQ>om$0kvuD{w)g%oKje3z`hy}@7N*D?ZLEK)gBZg&Xx|a@Ov$|>E1hQWE#)M%4NCA;){G&f`6Z0{=I$m!S-gpj8>)Ws>Ls^6i3r%7JFFHL4D#B7}B<^W4q{DJklGL!Rp?Fjfi<pOY&clCWh0#mRs5Wd^f|E)96mB+YJ#lt{76ZQ74nXK*S?sdd7dMcJai^_=vxI5f^jlRbuH`1%+LAt<1~T_Y<7avu!z_rbvJMtaJ_7hQj<H+=c}HTb>1EETCa@yyY&-`3K~~}+>mN@y0jaGDN(c-3TviC9OE|PZIzyLZwKUK<J1LeH3a3sdPwo$3bmRM*V76V>*PTHBs2y-xM7IuV8+7rY)?ribR8<3{!w_P)B<_jMp8h|-p`G``<b@pQH*oB`Lm7<^%NXAC_p~@{hLp9f3a8peMS_l>v$5qqN{eWx@e`GH$D#O%Z0Z)bf|!@SB?>ABlDL~7!;muK)a}0vne``}c$A2Yy{D1qhs#_Q00~>-l1?GxD6)bVQ>=#n<)e>X!eZjG=W<^uw^{%WW!LE#bp4v;%+xw?MvH9qVRfw>R9>2XR){?-Z{Vs=o`taM@%mK*`^m||wBB99S_?0EpW?1!Mv#uBH_hF5E4?7UEE|1NbuCJmzfiz^|JsfKJq$El@MRiBpsZAfShZgItWJ5A=hj7)76#71^nd&6(Xy=ummF*|@mM%qio6Nea`@Y{a$wD3^i`V#`%(iCD^x22wkA=LR96<p_RwH`VtAlo5W7?g!{ARMa7BVAW79Vvr0Cj*Hkqb~tm|R~+I{&{&M`X+aj$yj>)Cv`Cl7B_Xs}LSt$3Q=l1B21B7gv2-E;X%;TQ+|oeREqy0o%yYu2kFROMuAtp1*)h!SGG?t`0&)r8!(Tu#=9V8}kNrJshdSoMmd6&(ghvd6EG%xVZEARvGf3laLbrMTZDbnNMh1w9x;z}H8J6E;T<qR`%Hg`JydPYqk{2bFy+c26NeG<(W})nA0ji$7qmtAsj0KPR0jFTfV6WB-*_Qz;z2t!B8_0!-4XZ-KL~%I{U0Ai=H<$8pt9lM^Rz3ll4fRaN)50G5@NpS|ftcWQMexGd#MaG4ic7+}_M$!;;WIA1xNxnUJi3m0hH5M?Wu`vM5}BJCwubT(z<J#kPW^8Q)z=ok3N^f<J5YLm1G&V{Oty#xC<mCl*OA)182g2Ugg3r)_)m^XMy(8kkyujB(?aN3Av{dYRf@%Fv2LPD>`jNWPPOFg0;Xb<mvGsFJOJhY?Q$rMp`Xek(yzZoiT5U^qM$i(6N8NPlg)dL0j`b6l#=q%Y44=D-?+`sgs#3GGh4uLtuJ^FaAhc3?VH|_ildQ&yj^Sq+DSWFxQE(pF-;u#(^MBftV0=$mAzeEyUB_P@Ax;><|yrVCMjk-Qqh!~JZv0zNpbwMjTm9uPk>48aeQ_zAehrvZI0rddb<*@LM?em&W$&(vKb1qM!h|@}$ekh3za(Z@P^m<IK!*8kCNc!|e`YhkbipZw{tkiz5)ugMc?|lh3F63@yb4Rp)p4^1F9Y#E%-)#oZhlkTp)-Dh2yoCi}zF7^HIp4aKV9Sh%#fS9oy(ICECXO_(me0<W$FyHpCql;3$o%AstzY}5msY7Nk;h_1N2)uFSt{7Sz@8|7c|K995th}E4O^@G$-?-~b3PE|r`NMkoFlE`A%Q%`;IMwhYmAJDzQBfOiI6wnW2X%X1a9KflTb$4*NG9#YsLsH>Wz4l)dV!h)qwbqe#u(7iVPYOL5%NcyE|QAX!ol%uoF(<>H|xklolP+&<j;YValFlsw*hY0Oz{a9wv<_M8G8?`U-aIqzQ!(1iROe`1&9e>>7HD*s_z|LA<GWm5v&90#F0^P^;1K?}*MFezyedC+14(Srmd9((=Uc=L@bp_?iOSUDYKUqIwF&ZHe7l4YkXD+y|Zozi>0&_4m8<1#c5LfS24c0Jd6ICNOmyAOk~L7*qh_3f~cW%B!lWePV>}$?oo*GBIc}2}EF^!4d*a07C#$0QX}0fNHI5O55FQS4!tf%89+)%8~0>tU&a5fsVyGak$ff^D<G+1d~7%>O>(zDCTVP<W5w=oY(Eu-*RR}6=?HvjGaw_6)R_zppXNf<6-d6-tG5uJ{oN~_330fWwey`MsAqYN6qII>E~Zdz3H^wcveX#erX-Ilyi1pjGy9uS}nl4FYd4Y?$Q5#cN>0X&6)B+8i@It<f}vwjRpNO2?XQtm^p)zg@SUm1^6}YMa$M_3dN-&ijz{a*so*?N@5{@l0hVgt6?mPEVH}=G|D9NNdXs)3T6^8(Va~KRle6c>2!;|ug_~Grt?xsIT=R<wm*+@A$&r($!iIoEmG@+ZoROh@?*$(yyyv|bXDvQ=8C;u*2!7t`lE*VEa3N$7($)T4T3uC!YG6zT9gDy*eRxv9&073P4(Fnm2!OYsNQ`J40lEZ;FcPoEtaHFS8QCZQ<j9kw;`eWBETpGeK9r>8=4jAJMiF~VUtYSH+Hi=>Mq($N-A`Y6DgS3ce#kICdR|9A+O2dElDo}hFyebs%Bsk;HTPcS!=ppph8!`8k`!v_bygo<7$Cg@{yAK&!2`4<)5qfg!5b#e!u~Gi!pm-oK;+gZkMEljp6x&(h$W(!=|CYwpbK!M%7b|is49W+4NOqq*Fi}*t8^nksd(V^QxGgICL6uIo|@j>q5W<Vz1vXvp<#zJsKNpO64fSKY%89xx(0L56r~ZDW=B@l>;O~K%u6PKmOE6^9g35W)*dW?V5=Z{^b0*y84Q{>q;QVj^tCOz*NT&b?Dj)DFKINGW+gXMcVF$7<S8b<HP(DkfefgeXwl;R<{xmo-DQ1ZY#EK-4Zubp$Tmeach%ZbVWN#vfjQ^S6{r}7L+Oz_&~=jzL5!oLO3N!k4Q2~a{mTTiYX+FZFd2RX-u?tK+G^z%UT0NPT2z0s(K}Hj;{mjcs6*gj+;#`Gp*IDMKCANm|^B`w^t&-+)8HmPmO9-<wm2K&RE2>pcup)Jx}DSdIW#lQe0Utn_8T9vA`GJdzzZyqq{AXy-RhfAYbL6T@0BPm6%vvgj>s)*Ct4I^F-|@tiJ$~LuA`UAh=yjOX#l#8LAQutl4fw{Niq14d(n2kJ4VJO_*f3hP%YN#frf}WxW9$`hee$x#a3R!6n7nO-=ALaYt1$hi{fx=}ML;zod?s-&2^3Mv)agMwd%cu!e#hH>@VRcW+s@waCJg?0Tx5R0+?@Qu-z+HvmqHR2U}0C2>9Nyn?LWq$kU2ep|@qmf(~yJS~iZt5;{#Nm=uA6V#ATfX_LW>QD!^Zh2;*XaIJHEVmV;=;PHLnF;~rK9F!9u51{Hk-&KO{1D)?Ze-jryh^XP1kT>Fx=tw4PMc47$H8vRJ2RXFi1GA6FS0ROU+%bP`=OMA<|5lsII7nuYzVX$q!_z5><h@j@a{IiTTj}$Rk2HQb95;YRpjUQB8LiRc`@=BKce884JE!SfOxzt)C&oURjwAfVJux81w-rYduITS0`Pkhd7hnzUgYZnj|v`qh)MDVkb5xYqK-)DA%azev@Ysleb%XD_9?*fW-@*$xl>SOQiJYsHVEo{85TI+$WQI{mQUs4bb=E8EH)n=Ji@H+|Bk}3^sk#uh(!24cw6=q#Y|j*NJt=mV}=qP)(Nz}vmeQhKO?O*OmONpNd;efG-IV?Wg4TrVjUJxQo|8V4*CV&KeI*Isu7}v2gFZ6O61UrY(}iBWs>R(!-b~WpCE-^qS|cJG*AX#-W){Zg$uKw!CK9_czzUE8y&#GKU2`>0(E9~@t<jkt6K|ZZJ<ga4K#lnh{N<HuUn-%7Ig-Zn>bDe6;DB*)jxE~CQsTV*cC#Hp+&Yx*U)RP76ftI(|wVC5Zuvu^JYxvf}yw2<tcX|FRgArIz6{^oD$}}Fj@md3$^YRtppkRJ(Xd{_8mpepxp)5#oh1|$2cQZv8l7n430wRG7Ubc+~i!RU@_!v?}v&oIw?eXL?N+~xjrBvd<vHYG$a7V5+n<-6?UOzWSh-N+zB86AOIf#mEc;8u**W+jNh#_;&h*vBBoO(OR&ovxW%Vhh{qk#a@Vr3Zlt{KB`=3I!n5~<3Z?>;2Gi3x1%pHQzmaSj{23T#(w4j}ZR4CiCg$YAa(hTCMcXdl+<nHW#uIlJ8;j29t1gE;sfsQHd2!9HeO7u5X_{xrSS!k?La>55sFJOYbJ8#Z22Y}~l(Mwxg6Kd+RVI^b3~fZ~J+Ri{Vz5*6!4w`?#%=%Ke8eRNb%oXRZQb2axK%SM0p~eM0h%?miN}76a!pl~)szc`U_qgOCH7vZ0<?NB4iMhgYVve+Dmcw~(12#Q8ie*l=0O#<SbuU31b*{`aO;M|grk1;Mcbg7AC!@~5DDh3O_6-EMv_&1?$1ZDM`IvBcD#hVmCsIZ^A~tdM|ouz<MoGCNvxzSBt$k)IB@uDCZ0mEKBv=lW4h;(aH!_sPS;t`^Ir{L<mg;+9-`-xz9CnL6FwOgl_n{}k(r}0f0Ne@1pnm}+1itA7JzuV*f{@)vs|K@<H8Hy!4HfPq!fi%HcD*XSybO}xulc&fLaCnN~sHdlc&Dteee2%(5S$;uF?M>gN@%iI%QZWG)(8-lguq)Ti5GShb=Rj!s~g_22vW?yw$Mf3e^Z^#XWz&q+EksDbLc|^{vdO_0hDzhQJa!Qiir_fqDv@zZKLsVjBWvnJBRI(#;3{A{mX8Vt^omV95G)4`eMNc?I(t()GUI>b$*cwG53I1*A7=1n})IoLN+~#A|;0c~iS^K^xr^TvjO~tazd(8JgY0cv}mi_$NSMHVycz&f3mQr@yH#hirL2tV6^X`-`=25Y6t7+rpdk4r{=q?m<95nBlnaBr)rNF)i+fZ$6{k`BYdLKU9#e&2p{3N&^CIZAKSefzJ|;7W;d+rK-5AhA1fyCO-qCVLvIh!kvqJnVF9WhOZZ@Hr%C!--Fpl^w<}N4jN=Y;nr<u(}2Gk^j%LNM}`RxT<OjnhXuI3^;O{|OROwP16^%ye_MsSp}m|=0Sc6R(v@km1_01ofd&Em8sm8C$xF8Fv_dHAV&VZU`u#P+O;1%|{o_j`fivKPtSaIe2;52F0o}2f*i1Op%1BnZx44{hb+V(;jw68T;lNnUjA8l|Lhh5T34#T+w{spgu0Vvs1OpUF;QtUD;;jd^8v;yr&FI3_kOdDEi{i@t4I~~=Ub?YRz@x1&if(Shdm_GosZfoiDq9jZzzxCZVD}r}vM;@NWwsg%Vmyl0JraQ4Bg4o)J(@O9yJTHk3X;i850xd3-};NbObVSfHpE1u3*;llnB-Z!y)=quH=!xB;o}*z0Ct`bk^ttnlb5?gAFOReTd8OIXgbjEEFQ&hMi|lTN_ENd&#g4G1SoK=kjDkk4GS;r7^K8Y+^Z1|0)hqCs?zF#0Q#OOzij)mx{Z(b;`q|)beZd{jRJcs?e8hXt~E<Gj0}kq=V7h>&+T|D<F(896~0+^F~A!X0W?Jb24p}Au(bo>N_v@2a$GzBJpeiYVpznZq$#uCz~L#*uW+(+9P&bhc$3<05p54qFKx`q$~VxgYm&T1JQ7csgJI&E@~Dr6iKfWwDNpztW=w%%t09xQmwP+IX>($xuR!v$@27;@gdtHvpMQ)W3<k77h4cxJ2T?o2aDJhDjagyjLrB5e3_t5lJv(RFj@c#B;*Sn<Ygu^V6*XyOey-UHb@ScyJY!ocx9rMNEGO(N?W#6c(I)Dt!jn?kmyM?Fv7iNe)O<Zt1kFnl!3E9YGtEwf=B|+~NWqt!Atc1I36#0zI2)ct!Qv49w{;(VOppJLTkba1%|#<p?rm}hgmkE5OWHn@!U$l%32mZgfmEJ!lR$G~02`0Uk&=-}G)Wo*d=xmu)1T@X7$5{x_=P#@rGg+l9exP7`+W#mME%tiF&vVJ{!TzdpILH;xX5>mv);b~l>eeT{nvkF|ASsM|5t=n6PT#<gvleSBe6z7K#j(DsKL`6=JN8$euF0jy=aPO!>Nc@(dQ|^0rb)ip(n!;y)Gy#?~E&qbVRQ%2J&8QYsY85<y*pU9=K%RQe&ZSwdc>bk_xE<eTMmekr)SUu=@>`V|Q#Y1iLJ)z{<MV3ujrcMBRGPTf1J^KfPYN|J4Y%PldC69Z;ctMXB@2_6j}3RuOs_L<HApoo~|2EgIh8w@%|7Kd>TG-9+D7M_n(iQyIOpChQhvo#(e!BUcjfzMYv_Q(J;DV8MR0Wi;-F*>cXD{|%V7%h`D8$fbj6EwMcSh*A#CtpnoNjTtRtSm#lgQtTvHCFVgC3F)l|E^?G7+<{mO?i8dl_yxX`lDN@4v*&InQE+il#)m^c^Gt^#y;yOPUQ9QB67cfzp<WgIfA31$R~Re^3}?2#)C!y!6~1K2?Yeu5wy5jao=}_u;_t`iUQNdu&FXOu_+s>p+fOQTjvf@J-FO=N{&QqQp|{?J6S5_rVvL<7x%vSjv#)Td=Lp8|hiQOO<jBssa|HBq+*#IuQZR3-vhy)tEIgfntTTdt)Y!J0fpQlfuT&PPz{Q3Wsnn5^GG&_wq*^4R1(EjaSOyk8H>*5kVp11XJViOd*8P--35OMPeh3!yg}@Y&U|&3myES+nPqT!g32SX$=W{gWTQ{~yfk@J+;`L6Hmg=IFlkuGv=4{G(;SNr1hAr5}Hq9$RxbTnT9$cV&(ur#mheO5!H0QJLFjFW_C$3HNIvCRzD>V~|2sz)@X`Q2y4r$#k^K7Zs`WQB_&r{MRVt5(->X-_b9hi(4Kcqfe_M>voB4XAQwf{*2^gbNLnx#6n4}}&gGjd-(t&4^tCsVj2d1^bmYfm@zA(@h!vFabaktwEU=gjcB4zJ!JVu^-w9^9^-B*40znFvZ>;L%r9l=JIcQ+c7HB_REz$6JDjWf%w-%i)_|dJ2zPSqdf)V5vM2xuXv@#2KHO5f(z&z!P-`5lJP)?aYJ45m!(ZAo|qC&(ep<1L@By7~TXM-yZs<+Rsj8ppz`jrBy@%g4TYWI_vBZtR4-bc0IKugZ~YyS9z69MC9aIihGKpa&kkR&-Kxu=eor@JM%F>IUos>+QoCk$U=8^r`O#=syPSFCWi(nlE4$!(%;pxmjg3xGNiKj8Ya%)B|&B#GsY;i+P>(cJGIN%g;cW+gbx8PN~ov$apTWGV5f`r(V^DRynDm^%ejz<P6wp8@|+0@*qmUsnrzSoS<2Na;Wq3I2telb1iMugA(A2Bien2KJq39MV{docTXH&vE`fKVb<3B$P3TIvI{N0DSpjJ_pIM8Uid%yjrrwP77>g=L;o~+c{Hh<8Irl}i8xz~OEO8-ESlg;^r{{Ot$OyM>B$jN=3ev{8f#t#VHb!)>p1d~Ybg)Uv&C=g-y<Xq{vU9<D+iXP{TOL<|?CFS{(|uC8T8Jn*#<cz6B^TQZbO2-J6z_E%``nHK$7Y8j3RkMKFNKm22KP5c6ki`#(@X$ek>mMVIr&M+SXzuuD6p4-OO3?58k5EbQ0^<;e@BKXBmOZhe^G`Zrj>aSPL}{pi=z`^Ml|qBQruaQc(q$(I^L@JO<Eg^c&i#0D+sgprT-*zPd3eyViO1(lXlFLc5WLykn(4Yeo24W*5+IX%$J^F;B70SDcs1wg%?~Y)*`(0SpPlrSrzlKKH)_Bj`<$CY<`LRv$B{zJ2wM=%^D+?S%HY2oMrcX&39^q*q={YQv$T;%T;wAEhcR}+-sNKTuT|R>o|LV_uMzUE5DlEbpZ{%HXu)@Ufr;?xES|xWtU6W0W)0a6e2(ZO46aVplgOIw5=t&Y6lC$8mazIFOXy7k6B;UF=S?*-xp@e4Oh847#Omd%|b+`xELqYk*3{3F>7LP?C{u(j^Sq35f90%)!o&T;8=;!b_wK)*MR1NBW+tR6;!1ES%)-sNKa$thnP!y;HPwPbiA_hBc*U8ZwPrahsLvl_cXCmc}yXkmM&Z$6(8UHyRdvSB}1!*3|KkNtGi1l$A2`_$Q2jJ<*GVAXaVo1I<y4VxTqt_0D|UUN@neveyG}<O(ecMCH7KEHH%Hx=(21#J)ylbR-;Iv{pm8MG>$g66;``2MeTDSPE5Q%)r5ZAxK3lGx?qhNB1;D$<@TFyTd@T{n@8U1K2joPW}_Caga<kG2$YRqWa+++j-2Ig@YVfZ2i2J1I1nX3TbwJ<6f4$P;^!APVlga(sY${i>`FKwxHM9bg*HnBp$S$=@+p-RzMQ&FUG%AeRaK*LRyr|<ZKm8kKS!0C*}(U@p=<j!L#ETSR~7^V)N5A*vi{n{YqR<Mg6z2^(p|M8U5WlvTF3_!Wr`#_DJb=2wkec4sY1PJaq{@)_<FW^l$Q+yvZc(90J>#>3k;y89VB678?^%f=LEL^vH-FGmwADz9!MIYh%(5&OojB)X6OPY;$9<xXp@nVgrN~LP2#Cik~VxSp5LFzQez0P9YUi}CRHxf=?95KG$X$VDYOxE5Fo)&k`6IJ<u}NyNI_~On_1FYctY%1`#6pDMiz36#GmDjf#Z=r?AQc;*Ec#w5!F}}%gs^I5fu7VCEWf4rBPFu)I_GF(gYy|08I#*`N0jvT2)soiiM6k{;HvEnCiv}BoF(;U*wS#>eI6WN_7cA6D4I-J!8&;ydB2&$>uIO5`s>?R4>zs{IShJ7?v0+A@_JWvQ;#!#)lD3%+ID;wesqO<e)OmW-IvD&(SK0$$?`wdBo&4W(If!(QrfexHd+oh(^X1u3_4199aS8Nl_wUa=}wm#UV*!|FhRo0j9{j)<2%-v#HoGlbN)0o;9IxGdkaCp3qUSSu=>E8J236)9|0$DH(g1j@snA$R^dBB(zcyq%R|>NAB29!^4oez48!Gz;4<8ubwaHpyX6V<7VfuFU~~y<Ql4>><-e1(EQSpdSt<By{KrE{hx*reVdY^<jx40<czK$GYI3-OQ2xqVi9N6n9!6Xq_Ie*n0s``>9T2fERxcbhNxkV8`W;&Fx(Dp3Mx$YQvJy5Fxp9JvkD@oBl?h|sT>tEmi#7$nA|2sUN+o>%1r1a<?*om)NGx|YZF%WiXyC1c@}vIYfg}lyK#NYlne<$x#fHnT^_s7_$GrA9;-u_4sm=N;D%NJEkL}&Xk20hl)Ck#OQ~Tp#d;y>J<A?ifs1(Ynnkdz>1i{{bi9_|4`(Jt#(?)A@GJ?l&R&mE5F)*}ZYrxwn3*l9*z*NAj+19`rTNcggytG4(IfMR-w6RLpp|cCAuLTx2-S;DGLxzEaH$b7$~<pK87+4S5vq_Tr%7l|bx9t6C83UrsPvd}J}hxXTu@khYs4GR2!~XtgQz2~>4Sn03@{5xg%jecnAHK(0P}*tj)-_nNdui3F-ekP4SW%ya0EeY-(AIVpzwK4z4fN9qJpgkFUn0grYXZ*@Eu`8Fji2FMv?YY5=kQGeO*-NB98{q4ciiNbR8lTiQK@)v<p3^&$KLor8Ox+%rOOlb80Vy#CXQ{Yub;2H+$SRDw^QlC?clHLB1hlj?Y?4`!sPft^8c#a#cSnKWg~!bob4`NJdF}!GekP-V_abrp1hxJPI+HYB~PsfZGoE>;(Wa+g?{jKS~E!SZZpX(u6n;a=WLA()E$WifE1fzx`K*9Pd%_6>Ff~n!Q9n(9^ns?=ql+ho)WY5DI!&+iBWS!4D3da?8L<P7a!D1z5U%w=xO?(VNxWYo4<}qtnm$Ias=x$0)f(AOkUA)c=p_wze+Ky5IH9dCV^<O#59z0~CEN>5Lk0!Z$x-VCnG&Ac}EHUd0?hf{1N$D8oNC#7)2$x^)Iq#1}G=LiV1vU3AUBt0}v3?x{g}bWeOePnGu?sf9H6mO&!+&|X)h*ovZpu3wi6sHn~Bv@WkDMDDQ1!DdWv4}ORPLCvrMw~uD*M;!#$KM;YcH}*^~BLoQ)Yw5wH7}f*au4`SfWed+}6xsck0v8KYrFC_NBd^VV{hk!e4@dgPUJnFva*Qv|pG{zF7vSN>x5j3m0%Fe#f(|oM%Zvso&=q9_R|Gf5UK!~rBKqf!!h&<J650$rgC~8*Tv8?el_p`yPY8c7Dkgc2;rS7Rl==tdZHqqEir@k~md_`?Ig0iSDu63S+kDWULP~pN<1dq5gTTN8m&JKxq*g>Ne(EKiJbfsJ*Ll1^38TFx<R$nl#X8ADFOt2V(a~R5>~4WTQZSbq=1hlpj$L~GX?shZ(MF2W-qodhvMND&m1eM#cQeM{B&&XldpjbO;N8X_v0zKx7?3e@kM2^-D<(bjY5z}sT)_3Qjsj(Uh|MU1iGo=WDIB@Bi%{)~??CC)uJ7tvH`qSdEiq3tZi*#%<k(s)lbC}r$GM=OcI-rW?B+ByW!_);sbhTWh|I%>0_H%EsKu@yk0&n3qy+k7V3WYY<EWOB1OT=nOXX&$Qki=SbMCGK9*n@XZ6RZT{rId4af}+@Vnr|eXQgmzZf!r@4xHN5148E;J8Z|rg8qzEFYDBx=nT_JeSd<@#)?`7<7v>%OmR#R85gYdd6!@sjU|%Np#aM9&t{`U9-w$HC37MFfL|IqUC@8hRD{=Oha{olJQ_8BFl#ECZ%j0H`ySt-efNfBx_st>eI+^dw9e)-W?8aA%eKY#H}AJvi@gHpoGhjAdaMiGPRru+DNJS&0+hAF%#59$g}*itj*%Xn7Tct5Rk~KjUKSsGsI-G!r^t=@kdC3(*=u5!;F!`d!0?Y!m8-sm4jT1(w>TZu?)o{rNDXS=fPnze`^z92jXMnAc&0;U^UR9x`DNRtnfen638m#3#Gu$z=0NiLMjx~d121zq8S}-YdbN8unv&Z<cn{Dd0?PPrc8eCpEY7L25qb9(lAKMEaCMbiA%VCc0V$*K^bLwe=WlNV;uX!f{&!bf<aw<kK>p7crk1hSVVH)KA-bK&1EshCd|J;F#V>MUTTEN!J?WWtg!Gv7&<}gb*9tcy(|0sgV0jwpfj~rkE6AQdrFL4l++?~$0K`pbF5o8M;u%=B)Cq^3L}XV4vH-XVt&3C$qom81Zz)DDLZaysWM4awBc>4pftub2tHvj{I#_sU+T_p%uz-3}CaLi)Ai^aRbcE*(CP;ehEZPyP0PkV`iA6OKxsclDKb#~G3-3mt<$f6ZZ%g$rv1MirUQZJ1=tS_wk|CAd&Ltah-6evpGjJVa3AV=|zBW9dL7yzUboyT3>>V;F6JfDDjCe4~(KjLK%4qd)ntkRb#)-w0YA6E-A}!F_;KLpR=6)N5n=zT1;fs9d3Io=1>6((%{&$W-vOiaR9dtz}S?BT?hce=A*q?YFPfK6`w6GGo{vJDEsAx|BP1T|Ff;oEI9J65{jJMkkxZQkydxwK7fot1KYz619C&)lq#Pgm)iI>3~n6+RA8$i3)@bgW`i>IZJhl5E?*)d!i167p^;Kwf*Tk#Z0&8qRRXF8S7N+6ZxE-=8n%*Wacpc`4`IgHiiSA24AyfP3{o=1Z&&@CPYYnu3lU{>1BaYk|m2Z%WY<1!;1#I>C;v`d5cUL}J(?P*;0-D-#)C(hMaVDKz(O<4QHyt74d?#QF~zFm}Gbjp;K3nSfML>&_-+Wk(-1f9%wZHq(z#1EkhKGbs)H`TU68qG-elKF5@Rpo~%&9XpZSC&=7mEfG~h9#>SDHTo3230HNE#=|=mY4YVDoH7Vb{uTf8v0@tZQvDl#{%A92DV69Rag@}8c@;{!LLfQdI0t*3E`b=XGRTETp$&QO?Oh5!6DW#Y@6C8I(btK-5XQ=l?_B@N7gcopi1n-pNT`ZW=kl95i14RB(P1n2Z+5#5#F5b{o|X}6$@2+pUr2C%TUY!4s`1n)Sc85SvmgVZ9(?=yCZ|%wBBh5aPv)`K~WHw$O+stk{#Q*80vnUw}uEi!O*?RB}o~5K$3M(WB`<jfbn!o5(4#Y)6NGW=-PBjp>z#w`g9NK8>NoEr2z4UBKoCtL9Yami__xwl!nc@3l^A;S^(mTUt-vz&5i}<-W>oE81c6FLCs@bsN-NEioRh8uqd2nPG(&cY@vY$ZtDx7<3UG^E)z=~;%Iiv+2Pdk8pAA`Gz^P+jhO|onhb!w6BfNZE;jO)2K)7gKMr63ik@cBHdKT!PNL(Mz@krI8b;q@1t8*E-|}HEPT&=}w`ZkpLBm_m$-Ey0OD>3^w!MYxgS2r5AoTe9dSJrIP6+Vhj=Rd?vgSGtO(eSd1-}-nm~|2=%!Jxs(V;<IurI8~;XCL<hhG8|eF^fnpqF_1O`P>|?VX<U(Eh0eF6Ss#8-XY8q}~6Thnw>>fXVusyP1#G(PF<Z?4s>^2OM=^$`lErYQYo0eb}I0^6J78W(aTz3dW5GhvQUnplR=)h)|0cvzp}OXHR|zN9Zynx35JfyY~Dw%B=p(BOLpjM*uxQWfNVwmbB<yAnrW0?P^Dh7eGh_<Fd9H{mP{Nvs^IF++{6s&wz?`F=R;biB%BQv@nU*?nkVXl@gP<^GK19krXAweSz6nDwkpjF2+j%1l<zxd;d{7)wR+|JEtybT#<l1HY#;Hl7RPtie@?%sO@yJrck$-JYxEe#?9aiYOn@vs~V0)t%6@j8S#o$w9mQUFr1PAF8?Lun|u{hbg$pD>+)Gsxh}=HEcElr9i7Q$@hWC;zD7a4ugA)o+AC*JoLI+Xi;LmWua&XXH{-DKcPpbH*!r$eh4(nad=Y`Il-{_jmbq%);6My&bc~w=8>#A>Zve<Pz@%W=!d+B}fOWv}JAmMRs!d9)XZ;81i5i(|jzOR9BP4xxnsPu)abzU*Mrqa}W7&aufowBd9pqRnjCia(s!aN7leGPawYd91Hwa1;O#m{<mJxC>+W?_)mE{JsA0Mxb^mo99=7%LnD3m%yEM$;K!7`eBpd6JImQwyxz~&lz*>c&cH9>R3ZTA7^okAK}74~XYg|(4xxoaSfDU+@th%J9JjE{84WH#DikS`rPO>;lTtpTL@594Rra3xQsu$)(`eNxCG^FSZ!HRLIRA&VmO`ty)$d|e&;miA~Y64iLq2F$djo>;T2B#Gv(2LXxR%4?a+yIaLX4%0t#=tIi*l%2szqA&ypEMM0@GNXj=)N0ADfVzJW(NX7WwUC6V^%)(GSm^itb2Pn;*A2x^mh`o{*sN|vms607&xLm1D8d)gUvEF&hJ;EI9M{u_l1EW<N8fm+#}n>Ix>{1O#6woViWDf_*v)$P#LIh^EL*X=oDYN`0HnNf1%G%!mDE>2;&<pxd!iBRjz2Bi-IwOZm#^|$^Pxetv<2!i#xRIwil6#Jl94w2BQ~3|;tK@8C^Mvi!_IM3bt`B8KZ&rR^<i*7!luTIZ)C%Td4@g_nrdS6VDg^+P~K+)Wvd}I>2AvmGGgf${0G=~82!1sN)@>?Cb?UJEuZL;R;viv{}vqJv6#SyWV!tyLLNw@hV8a^=Gs3fF!qcm^AEp<;#iT?-11>>N0Q~CsscXDWIWwj8~Bs4oZ5#3WB|0oE?~$61;+~bpV0Xpsu@l;1#{;Cg^Kh>1o>(fS!M}~Xq%HK+~9`w3fc-$o`QlU8yWgNT-;YHHu|mDZ<iU-C~;ai?w5h7l_Zq-j)TEC18Ecwy1z6cSx}*I_loOYCa4m#j&_?sw`{fs?Vd_TCI?J^v$K$)=ZDLEkon0I`V(_d#@Ur`&jsKpKZGr-&*`VO%bfu?Pzzv_y8p!UJIrqpWOy<}wUU{^k<0!IQ}GV-C@BIEFG)WE<(l0)q<*hm?x9Kw2CB^R{OKt%*Zc?mSjG%<;4>i9b1S>hZvsZK!a@R^t4h(83>8<B-#b%0FdeO{w#j9;ZZibF?GCHc75nalW1PVb@iu6lIQhs*`e9fODMe2Wa+TosF6k|3fgcc9`&af0UyYmfIYQ2!w3gtc{3b}TCrcovGs87R@6Y7etnbDzB`V26hN_go*Vyik;~e|c)nVD;58N9EQeh4Yp%*7VfNdKP=F_5FOqL{CI|QO6H*!EAsqoOUu;>85as%*T_r*|_r`9AIk8FFIb|g&w+j&u&GxMxG%<ABUWxM_W@>u;O{s@nd!i0>3O8M@GZOVJW9)#WPOoS=kANL>lg+c&?27(X2`4UQq64c_!n99b_=Kc-kA*nTg_7)4sVj{ePu0oEXogX$P?VFHiQkt2RI}g=T*|P(%4|I;GdBUCu7oMP*lw{QOHL3$O3z8eTatpD*+i;vRI4nBL`Av5~RkyDg+Oh(|AFkUKqPGy^M#B&5L^kNK#JGFI4p?JnQL>9I)R-@Nl>*co0&4agEkp23hNulhWoV9nUE${%7i>?b76u1-)_#drt6Jz6udRVc8Z>oO5i0!TwVN%1c0tD5LMwY`<oD*vL(b)A;Q7Geh0OxT0;B>EKh$l$>JJ!59GW|3B(tV1nh%CT^WJNU$I-EZ{zrM%-}5|cLV+LXf!3rc5AjeDSFBY0)%v<Rq<8kWONr@?xHhiRIy_9Y8M(ChYZU+K!@~mxHo8+er%am_|CEwi>3C?6;DLoQ|L4D~J|VJLegg>*=;WaheanZ00W>)L;c#qZe+ugEPtG~#EUoo?GW}@})$GF%eQVf`uB{N2y2QM1BL`XWZ5#gJFnLhF5tWhq+sF@*v|aAXr75}MRB+im{yI1iCET0AGfYXP5aH@T8B_*OVE_#d4-6clmP8UNftWz@AaQ_ctrx-}0s=^S-|xKjT98a=TV*$ROdBF#Afa%ldox%ZMZN$EBoKb5#f`s#P6!SXG;mmG|BKt&OMPbGK>`W<o>NwgC0rZHJ0l4F2ZRa|BDDQWmZ<+Y@VMZ}IcI+mxD9ha__#K$g_Win8AqE>27`PJJop6<aBw`h_K|>&q;hFspIX4-5aEXn$Z+tlfC&f(1*aaUJoMuNhXy17;mBwY7}W@p2h&E*S)(IGF$)pgqnOcO!@E4tA*p>^UxKy>2FDZsdaNH){8US)`%gfdVhfUoD}8?L_XrXwP_PrcMt-F-su-U48lZ?wh8nul>U}vk($eU3T<upmzuMd1<ZOy-?$RoLh_oJ?3~Oo5RwJV<wU>BGktu!2F;mRxfeShS0S7=}0vT|Ca8QUKfdCNX|9_wY7mz>z2L%ojB=4JtBT5MXhX5XcfeAD~0*T{tCVAgKsy^peET770Fa5ugT1xShw_3MRME~CC?TlR7=+=vU`n&Y{b6TetKc&-FDeraqc>b0DH=>U1-<Nn^kNz!&)UA8H7)M|It*qBEt@I;0y<++E=fD5OmfC3kWB=(duYIrcFU3*xxLRB3onEiSPcfZQtzV~mB<H0b;rp0Mm($;8Q^x!}zlLcl{@iHvPU``vrVG`w<0VgWZ1{XWLM=<u$g?+oYP8tJJR(ZeM_rBdq`^fKY8FV-Fo-(|Ivj;TFc9WA4l%Deb1za-gJ4+ZG}J^&J1p*L95Sc-7R{U)B*SHRrb<_dKeBdR#aXyk<aLNc6P30m*%2w`5#mvFm_3bahgg>3ARB3oQi)9&4|&+A1;l8K3V*FimzGmTHvX)(n??ij2SLWLchYW-KR$C+s_@$~UVWif(v{kdsC@rWrp*?O$z7o!lc?x8spt!)>d6GzSz3EEJXFYZdi&`pb0|S2=A`Sxepu;rjj`uwv)RaG(~ly(5z>go<<Gmj&WC~?A<WW)J`X<@Koz7pSMp<FuwBlsL2UF(LODYWPJ47WM`wK2MtAN`86TZ6p)#>UKeCE(jJ$3Q8&c18I3J;=JnOYQ@bXlXe0iR;JTF5H(jv&^?GVfA_VnR?+ZUIQ6<)8JxO)MSwR-+^rgnKemu2x>YZw@9yS+@Yz9w?Snt<0tTQ$=axdUT0VS8w>;Y?tJ73|_dkuJT{iLp~zdZL5LT$Xfo+|_aILwzVnOBh(AgrQIrMRmiT9*4nAHNmKudzkv6IKB^cdD`-Ht1J~q15u%ACXC2rXPzL501+!t)K%kqcSe{k<cRju@tO<N7Rh3pg=-L^C<bE&GF|Lh6pc|-q{TYn(1M)qT#pm4n1NPjm<0+XB>qB`VHs+oWiqYN5}6B7o^UEI?|QuvaZ$8}1G7Z|b?#2)bOhyE=S{BV2nyn~k)x5IA2<#pQnIcLv@#J63tF@95oyx={1{=b9wnA|LPy4h;t&+g8AYXsOYLKpa`t2k5nWZt*1Z*=i3ujbl|h3BENN)K0Em>f*iz<CqS=TxFrXb8L=ww@0=7LG*oqrCNE%#T&<8-k1{@$k=WBcv8A1@XPBYuv$k?kmPS@yTS`?+XhHXtiuQISwvAD<Hef_R0t`&1mQmF2^QIBFXccn)MwYL78OUJp$ZQ7piHTGie+*yNV4*kECjjPxDEB2^H<}~d-ggxvUjXS7K86)nZWZ2%dwvn?`+0mN%)n+%wacCJ#08JV|<|umgDADGCP;ZQQJTpq0neB~|h7+}Hebv~OcLa=dM#(y4T^}173v3lONL_jlww|CNZ#>$J6IveYQYMN~Gif2t@+RUVbj^YRAo#9qfz_IY1q!xyU9WX48fum=7{`rILEWmm;im7gt+V9#%>t_q#$^M;B7(|RzO06_q*{jR20NV#%5=Ub-pAkcm935jgHog+Lss>T5khm>v<pI&JgcPfBaC?Rv$z{^hRtFlwV3jxku4-o<$|+$T%~t96ilWfa?0d_1zMhkQ5yQwX}i>|p>RYrPjJvE`<1XgB%BVB?x>m8c%O7lOks{_kQoLNG-oiPe)eAI4uuWs6FUPQ?fy76y^jbudgC8;w)}t0)&5F%pTEqaJnCv}FkA0Fm%H8|!wuK?{>J=i&e@M|-dEk`a^F-R%gy^3O^wjri#dsjp;#QNt1@zVsD+_oL*&ujzJHJ6Ll;3eQup39IvJHuUw!w9KT8$YDCbE}B-*Nt&T?+|-?Q|5#&;{Qf;~=Dz~rwnOR#r=($Esq6~jh@y3&=LbM=q7`ir%CtheE4MogomF|l;fM+o;t(b3rwwl;|ixq`0J=vsFC@o15R)k3KPAMGbUzG~(BJK>y{#?HXFkFty0yJURM=t`-iABqWfp}NUehqUQZ1*+s3Gm&;-jW#6a;*pzbLt{f}nLDF1;W1xms0`GyFBuAIK3!99&Q2_4d>+M(ny5)nsNVFXy@um?f|R8%G|)qKYmXOMlP?;pKu~Kk1Q&A7Fo00eDEaf4E64)Pj5Gv64+lA8WF{HiuYwT~nvBU3nSvxJ2rf|BQSmI6)LpXUWmJGM^+?1*6p47z!3BaUC^<9j7hzdymr|1+CHxUafk1Ls8XKWFSe3H{lj7(KAPQhHRh4EsfGiB7ksUO&%d2f%8Kcdo4AEbsv90FPM2<eBxp%GkjZ8C<Ffb;tg0yPV$rRNXWFj+YWC_GNOP4S0iIr)ZrdH{U?jvCC;(|?=rWhUr0|V5ois!08s{(WPRe2SyD_rHMs)8I2hg0>$$rLAp+Bj<SF4M+M8wQBKiztCObL~0H71Wfef5^vYa|GjA7|^obbxo2-IZr1t<ck4D31nyqqk0q3n+AdK0D=LLQl|s`rFs7%FOre*7tClYqASom3NX4IQjR!uk|Igx6euZ>CMnP{r$DD<naSSibUK}>aeG#xKoO7v_|`SKYMOK|I<ESw-|C*GPN#e7PG^ZiX&2^M7^qPcMNMFZnO>_VcX8fia+dQ<O@UC9nv)53_0^O)ZE+~<n&1R2ikhgdsGdw+O;FUt^d_eEWQdxWD3+0_xXHV^(qOJkx^lcj8iWV$Dm-8;e*_e)ufjTtl!?+41?G(I%3e=Vj37Md3J+$iGfxnSJkE7-Jg$Px(nyd?6M<Z=IixgJ@Aht-%uSV@;N*dv=6F0)SE)^#e)s0Iyy<1gpI*rF6x}_Ju35_-)A!g%De;W{ru)mt`n@OJK^wW&7e^WRWq0si*I=X7T9%`Ry}2NpkTjdtNJ$|U77IvwwAA9cHr-t$F)O5_hT6gAn6u=_b6KBGpY%mDIyWPJk-uhVlhONQ%`tNkqcltS^JIfB^z3{}4og@?jCwUAhY^?jSqX{@RRuvLm@TN}6pU4=ng9yZKmaHpl1^nZsX$GWu-OOnLrYc4Q3bTvEXhJr8D$t4000mG000mG0F2mcIv8syv~YY2NJ_K%l^Bv+Be#SWT3tM3Hh76HLmOv>)+?V1x;SKIE`tFrXFaPi<}NICu!wIN5n>_SWk?&B&J5o<^1iW&f+U^e$M;Q#X2K>g9LZX^h;Xu3yFerY5b+G#-lc_AE?T5TLmPr!XyXmNO0>kvL#92=zDxoSivu%+f-jL~>L8iJ$$Xi_>J=USS@SHacZdc~6SJ=mqGwQ6J-o&FMX50(%6d*2pRBN0JX$Ck(ZbdDu5y>7h>f!&1Yso4Vd0fBdrElZ1Z~Di4RU-n$!LM=n@+`Aw^KGNLFj>k5^qbDd3-sLo8%ozbM2lQ6$;&55b@;X;kh4Af4~s?50l$SKB@)nqwMwU)ET+Go_!*tC_yxC4||YI2P23ov;jjH>9`F9zJP!hvCFY-zI1SDrxE)Ar7fVBh??nJ6-g%@(^-gc<<>?JX^6<GKsSkK3LJ6que0wwG;xRriUXm@2={AwpAj*$SCEynx|@)HjEbe$7NuVu>>A{R5aAg8fQe}Xq!3hxx*;x;*I`?vix%vzVYt`a9&uvDrHIlb90J0}L)W>|B*xZQ-nHPTvSHf6Rbo?yOvYj{9u1-8#+}%AgZbP}GG3U}cD<6bM%!{-UNRx(jz=*gMHZ4S7UT99CTgpKyigVGvquPVP{QzbDZ|@oX?VR$V7N2T&;kQ4M7i9g*@(ySDNJZ(xdQJc5^4$;6aL2TjPY5F6nEJf4o#jnw1~I1u|F`mQ;9W_6-`+cfoO5<M)w&~5b``;6e5+)@$`uONT||x$W}BOjya?8clPvLnzX&68UiYg1QoC<GWeTJd0W7qx0rmRp-jVt9(=_;09i-h<mo$f;1X0w=8|8Vln?UwjwY%4c1HsnvAJF!<h)N?MOg&<%Ar?K+!@lmKbO{VMqw@c1CMVM;~u2}Z(!47q^&>6NQ&YqDlAJFhXsJLxDlGbE0uNy?c)L$=U?k3n}hS$u?HR~^l|CrhFegYr`#4Cv0GL$(%U1_a12NJUEUNGUDO)ZH8w7s7QbUO^5(v<1w3$EvClxq@@r##jjsnZ=d4Ln#oV_5ME`S$y8{y@pbLSg-1H1{NgGpTjml(PDK)>O=8ngiL?>30Lxb&(4@~a)OS_cwh>!a?MR`p|xK1W>U4p&NmG)RagK}i&hz9aUrs0}xqh<Qy#5S@U(}9wTpKcaSr_(<U%mi%^hDF!UVmKW7u^>^zTWp!&(NpL0H9jz1x%V*4kjxx2?qlZsK%RGSp{Hh1AJhbsyG#$6NqrN+*?>-D5Xoitm4Q35WqmtPR>k>r3M@J+dAh9zh}1hGrpdtM2BTKlqyq5*R4R)|`ruwt-*Z&oOs{PVS{V^FO!tZ@EJ?YTi?!?|yfP{|P`G#-x;msoSWqYqLb?;}21xRTn~Ck~JCp(nOLo$Liz4>6MB_iL?9_9f`G3a76K*;23VmaU`S|(y1yhV28Qp8ewzjN@mwt-VAY`L?LfE3A$JK18hGCjgc|4ZRx6w|o(t^u39I284qXLQWZiO==j@W7mf^jV3i(?7IiSM_t9d_s<#t$LD<LmfNTs*E9CG8D?>s+qUzz7<+5d<;5cYCMEBIM8<LdLTR85x!d<L+Gw*Q5O{dO$V<bs`~gnnh6Yo^!#J1h5hlcd|(7al<pmIroj2eUP!wA{4_dF3Jm&1j-J>UG|B?wOuwuVlHPwIr=V2IMT8OexZqr0H&)8$CB?;`_D#Iaz}<BwLEwztI(vVz$vNnB&SeHkO?S~4`pdj=0-asccqvX*IaH()Cglj&^@V;yb1gtH*UeCT8hXbWF{xkK*xxLG$Z?auEaq*9NVoO6FSvs^)4aDfj++T6GJ&Tk=66EACYME!KnUCc|@e5Z;|fg9Bg{;;UiiQkdQ?HWU=PK81Ib4%YXup1J|tpvHBV*w2Sg=r7T96I!TN-)IUTGMuzS1jOI{IqI(@UBDTvA3ezir5;iZE(eZ;aF<(fg=>{i0x0m+9hiynK3grOY<~Y(ovxjm?v+{a|WM+!~ds*MHX+>384bn4i<9k!Oe*=Mth@J+u?o*2|Q<&cNcfaNwq=<P~Xmbb^>{S^?!|DR)g&wQzY)tRggT9M>I`RAgC8YMNw_tBf#OZhfJe$MI*eF)OW}eo*ndWEMU8#*8;;3@d-stINOdCf$r8^rvpW(%#iaz%4p<9bN0l`Cyw@edNX086nt<yTCmp|Nl`{%+AYp9TaKX=zs^rWE}0orQ98Sf{uB6k)<JRcW~wBpjBz?D%YNaR9cV^DEv76>52Hr74AwZUIqn}{+&#3r5fQfg{p1HsDy>sXW2CVAAY3{|OG3?NKDbAz1;%VnwU^jS?x{?CcG0Vc%`(m?3%^^=TtqE;dsvO_&1tUujJxrF>@5?`?kw%UwXt3AOxX`&@d*H5S9=7CS0#ixS;x0whqtGcm5-yGwDF%&tb)N8(d2BNt3))jPku;~)u96jz*(Q7P{^416O2j2}(!y%-XFO;PbdfLM^FwCT^(1?>I5lfd}6ptBRJP$kREg~rBbkODULt^)P&)uw2TcTcW08EJKAff|x>wjfAHTmJREsed7ls0bgZpqQtj~y@85lGPe)yIO7KdF6=@h_j#;AXw2dlRdR&Ey$Q>!&$B8AdYsAV@kpI(zQ?UaX%Gt1y8wpPzph-Xouj8$r}nEe8q&j3ha2Vn`nuR~jpHU!zdMcZb^aEbpGnka|Zopag9&ByGo5V8);;bHvzlOXJDsWLV(%RI{=9{l&GL00BcXr&#kk&U&Snt0FdTWbHapA++vEgkry956k+uicPFE4x8CeRe<A(-^ir+*q%VIM6ndY{TjVK==(J#Eo1uA<=onov5Fd7FnaT<y{u!Y^Nd^I^Nt&e?{_VB(PjT0^4t2?tC<>5t*?C+ZYoYH*}kq0@%h;S(8ELoV{r|h=I%ExBSTFs!!Ch~H`gcKH*yTWb=Ee=Y#vn1D5o6tf{3?mF-6`4?!?c6pB4gJF|&89>^7{}#->=!Tg-|W8}D^cG#C#ooTfbYdt+%P56l=(C6!L<ZAwiGmGshTQ}LOcp9yjYlJ-n;j`GQY)bo%pIoiX{mOz#{2{AoW$9iT?8<Cr_9G23MVpO5doQM}{4C8B2Vi9F`dgz@~<X`9LVGfP?okMS}gPnVkKUI%?iju9Mg*D!vz-A;tQ+cKkVpsY-z8m#}tOWGOn}iqQAOqS7{I8wZdWce_ZupeqAf(3aE$u!6=n-b}7(rZEoPROXNx<Ecc13ORDj~-D<MPW5rg>5G+Wh+Bxm&h4>MH_+)I@{e9*)4cEy&YNwE@Y)M!}0ubS~2)d*Pt(95?(WsiIjw$*958w5Ath41es_yKo#blY8eBh55y=VV&hvX7D_X31{Pv7ciDVv@jiQkJ3B`HJ2_s89SRZOtSfpfl5T^_o|wCc){q=??m?u6p;Cc5Z%AF&j%UUw5s;xi9AOP5jjw-v#x!^?s<_aoG<NJXy^`t<@V6m+zaa8PqqxcEJvL*fkLrZ$Sl7BEEle9MJ!trJ&^#)!my97c!H#1c+#-*K|^1G{)uDzQli4YUiXG;u!>RgYa>PXmxl0TJXA4B(<eSK#b-@z3kRoze|8oEqF-Z#YFBm1u9-<g<17szz25{}!t>-^Dxa4ghR+t{>~}P?c`;9DnW9B4?raYCbXKZ--ev=vv9lvr%~94mgLBJ-(#E8qMMN~!EVSo)cOR5MkZq55%L1$>@TB`cEJUbzkc`4+2@WPL5S*MybA9z-w;b5+Cff#6e^0N@#1;`l@2}Q(tg9y_MCPKi)`OnooK0~1<vf}%vNEXJnkF8YYw|d1648l(x*3NCeLh%DulfQR`4%TZZcsOmUPk=34{80zBun7BRDJ_4$8|mzsSr~|aA9?Y7g;|TXk087!P7RRxECNEh(}MV+k*EXy_RDjXh|WHDu5k&<#wtqRN+xNE&QW&R0j>2%m84Mg#@UbeU`pXdNa7YNL~X}HC+WP_yT^X5cV}_lPcr6pQlo@^#p5`;>g>unpfa3bQWvp446USS*QRCxHPzU(zQlK2A)>coew5q#l``t3Iwg4ifm%KA?jC<>6<iQ>3c5bwe}tiRs9{Z1`8h?42Q&6I!qx^gUg2eF$w<iCe}g(4n9vHNdzdUtWIeGpa5Q-^QUT^KqKY%Lot5<K7EddNueo@wJhstrw+U#c_Jq4Kt{%aYIL=e`Os)7W=}Ucd-_0SKM6!8X1J+>iauwye>9@UBL)Q3F+HOL8f%75LUxegm(0N&4H%BN<|IA}tZi20{rlmG*)6-Qigf-AIVcZnyPZ52!C=$X%nGiQmqie{XT^H!TJT6pm4{QZ(l;{{?x@vhIix|fiPhb57Y3i8zDZX$iL^H%8n}&<6><kFm_9}I8x<qF$hRcXqh_$8Q`+JUuI~OQU<oI0RuhtGWhpNg`f7WEBu+QAFFrej$)X)BgHC*ZV9eSY^*PN@$-_`qoL~l#)UCA@t%PDk55q;282ve#`eX0{|1EfeMi`+6ZmR5;@*sQN^Y}3ESf_bxD=Qgl&t&U6I8qUpz;MKh4MiKKea!r=lC$&0*mu+lgbTHv!VZR^!L!F)a?f0qa-BuS9F{<d%Op*ZswF3Ja>uPpsFyb+lY&Q06W#h?7Tld}VT90J;q~2RWMQV54F<JIAdBVl93q%*kkbf)xPIMIY&})UNQU;K<ph<=R0f<i(6q;t<ODD3W2&5Jm`U+IS|wJo!|ol&R{DcxL7UJ3crGr$+GzmT4^nU}OloWxuRvQ!;`j6*yJ}S6J+rKjU4#X@V6*z0J7aC}DHR`pToJ_!FzXIBY}F59;v*Y;LYG2<Z#qB@8B5^0ng$6gEhs^}6d@d42^bG$PvOQV>y$BrFaZo(1Fb-5W0a%$`VawTJNpLnVmf)4^e!JDtyeqzb0>cYL#;6rc^nUkj-hJ0lEK1B7R9oXWT%kSA;vr37U`f2=7ba-z``z!^EtU!UPOKCP&(!NLYcTb$NNMR2wA*3=LSK!->ORBa2~vAL7aAz?=1j;>qrZhAUm1kFFAIS*cMDwBN)kFF6grc%!cC^uneLS0TclKPCi>jFsuav1{FN2dZkTx-$R8FCt6@2HZs*O99ZB$N>q>FZ!Sf{p8>75l(~7R%hjGQyZ|p=ne(v>^1a~`3@3uLS818H>e{9z9>pU^$}vLaQq+dn9eTUSLIlKeVmvfsFHM6XrShrAQtu7JSNyFa6Mj9)^90(*p<5HBcr!z&a!J;>pc72K9yGKbp$Q9r!Hdas%d|Z3*U@7|9RAkoI5>EOsakRYaGW1)9GUY6xG(%n1n*CcpJbnV5tar5lu<K^x8=dxuME);bjZDI#j8U1+YrcRB|NqZv{K7lh{ut6P?$J)WsfBc>Q(#R@mH+*)g3A)@uAV!kVXCgOmwFS$WsaUHT;V1Jp=a2PEIox<T*eM)KN=#mrl$Rj*S0gZg8^tsgQ@Fr08ZB1MahMF(TsVo=guK20)TC1iq|%KaJP#BCul*ETBZs>C}qN7e9~8)07ATaGuRF2Zpp)Nu8-UC(2ZcrSJd<Ot>Ce^TR97@Rktj*j`hZ;1a4EdP3Ft@g@C>5<q=GR0|>ln;4HhSk=VIgn~bQycKQ6`kGfSBE{H3gXGRlkYB|-i#W%0otVb$Xr=-1D+zm{T4G_(7Gc1BkHq1^+_5AZR9XKkF_i-1kLjKIh(JhKQUN<29K14)rS+c@oLO6$kBDYKfdF5-a>2(?#X8Zv$9aXQ&H7Ad{MFMjgli#3s2@qKC)@;QM$&USVkY4Rtbux>;8EY^pn)ZHwV#a`*rR;g7m-gASXo|Y`Ar#l8%DmYOC1N@ILz8x=~iA?!||u9NPYq##qoNE8>EEe{i=r~NuoOwtt(^vWzTV83%GfJOxKkg#nW*<MF1Jq``I5g&x9%a1DCkkaw5G*uN1UGjY^JHmZKfhw@=l5OerC_kCDFjW&Lh(kwM6sMy9&L76Y$&W6S~yn@!v&tnsj6!ssAKUg;9h%#X*SC<+YCgzA29QmLjGOAzp9N6U7nPw6zbyOr$rP+%H^`>`KqpQU&&Y4?;ikBdcu1Z5|0PlHiQbv7#)SAm`AODf!pRAYpH1_eG3KrfA;2`^iJ2U%!<407jpZ;AmDjWJ}Akz0)TF2k_|YolVP?}iay3bNk%BrWsD$MSKP`2}TDg0iQz#W^1-o*Row(4q$c@xfqch!nB00_?)H21v%2yEM6dsV9yfISrTXDh5F9K~9|LF-!d^HI{%#gtWxqyRxZ<@=2K#>n`C0M5{29F@pxSn=k7Autgtdn<}D5TWfX<eWBspFA9NZGpl>aOst+uEl9=mVt%HN73EiL$nBPddy1s;K*P&f`PIy%9~<$roS-@Uszvp_n&!mG(DUaD-!*PGhea`XY_v?$g9pI};ON;%m`C#olELV%Sn2QvTpc|in3)-i?4gKh`UoxjX<7x*C(zZRLJ)rz4FZEjNYP72-3+AxN-=xg)5=?>u4BkI=7O(qr|V(rZsaZAt;CokHY0-`5RP^IuGWmc)NAPrj!xr_6ZT-2Blga1P#wYWR69Mk6==626jWUxqY>XvdDyU8W5&~AlYfk(x|0VyY5`e|IWkhC9{yroLRtc-TpF3o#ciugb^p)AL#HxeT~2`Pk!QK4VB(n@C5FXv*Awt7pb`hpq;|1nn;_K|MT9Q&>l$7HD%T?VGjQ8QM|+<f(p&!O*0bW$0;dmu<g~8pTEQX8nu3iC(BEtUmPS(;6^wCbgZOpxs?zP_T2$W>m+?d`396TXay4m232Xwq?aNkIlnKU0e;U)DWV`rO^=nW9F%FtGvdmf}t^Keq^oY9YHqhaU-5GuatK640>3o9@@-f>}i^a{D2`?r^Hk5hrxo0mBvUI$JkBX_24tr!6G(FS4^_?(KL?y*^=%njE<)wr!8kf2Fm>No^Jrhn}7D26A{Z+7jzBMjNiSn+sp(_h}6oo?I5v~GCNkpXz<u50~8CT?Wn@8V#5Mj1tO(DW5qCzz^*oxB)Bk)afLdmp}Oswv!&0cJW+!Vn(P}=g>$N4ZW;z<=(9MBbqY(`q?w_HRmywKo%<UhvR8hO@qw+fEv4=J_-b}%fDuKnD>R<ll!t`CPNpe>g1@cL%#R&FECRq2KhrQ#TdiC<OU+?UTF{;haz6*{!yPXQ8BXW?=p2Y_3nKoljNLOdoV!wg%G01NxPzA(G6^qIi-oPfgyT!}}Rsg&}RMZPk1)XEY-fqdyEQKl=c&Z4^^-=z29$km+|<VkEt97j+2QF~U-EAiRV6sjb!ENy7BR<pI1#P46OI5$i&I*65htNBDd?)JvjveM-2<#BE(Qd=|;9K0Fldyda4J93weK8P7>7`eFprro=JDHCR6Hfy$(8;{bRe8$!Z6w**s+Q>~$>GLN%VSott1T`s+4`LL%YC8SEmR9_n#%tXPgJL^9{JUjL*v7_;hS&jgg1iMh#c?voumu<Habj}@Q7@IhoCB`pzfn5!(N>%fGqQK$3`2QM&sCV=6G&!Us(y=QsNxHkE78cRNAAOE&5@@)vc=o)^4c2m(}~{3{7<98#8NDLV}lmM1}MJ1aSAcw^GX|7!k(1kb3$SrcLsOxambygcq)knk>k<P+|(R(_h{U|vAqV&vqCzo<eQt+!n7kS`0tGgT>wjjY9f04R#ilIvnh+nWZHovGCvQKbTZXCkqn}LJzt#vJtgl>wu6|56ABj^SekBk4|yscV3Ag4V-&CkvmoAbjQb$M1L-%V#@o_0sTJDj>Nm6uPG<HgWU)G*1`KHsW^Vtd{?_efdsa}s#d50dd?;ybDc$<{N?-2<?e2g42Lr{cT_Pz2&2TZGBNnS_xG%~dv#e}#sDW~}C}c!+C*P~}%nz<|4r1W+)Z*ndoMRnQWN6a93F8d8Vnk6CWN3g*`;abSR&+Zs`-l$b?!+oZ%}31Z=OCnlo7EovFoM03;|`K073GyM0H)!?tZY5!;$tE7AQrLultv1NL$+fFvjz`TJ|(|PveS3#0B&D-HXt04EOL_h6+UR{ak9%aR49Z!DWblYRTaVAD%3w$++miS@FrCSBmL0E;ru|e8lH6zUPMj@?0&`07uQX?7n5a3(a%S2;pjNJ`MZ~1Hn+mgm!w8%^%es)xB0%s4aUWmI`-Hv0q{~aGp)lm%<AZ4N6vj{Wj(I1Eli!FJ~-Qwvc(6PX5ll~oO1>#4|$0!2yB5<Tm}ci<W*@U1WEl!poO>%w4O@v_;H|bLCv%mUf(sXb?(-MdX;8Y+<~umEXY_H{*Q{Z*wQ%S>5C&2lbyR0WP@=ckF&#+F%5=_t@%)!Z<{ZJRw-TR=RZqLhh<N&!k51%To}g=ara#x!i1@RLMgtN*y<Ab)lp57S8r(-PaA38T>8V<3k2#onr+~OK=XN{OwrCxXP3RfYNuJ&5Ht}L3LYt$QLBxfxoKQsKrGp^0T)PosBOC6zV56t*rTdOxmu;wpTihqyAszrMEgNd)O39NFg3O8gL6@(5@~*Z+9M1*^$-q|n@VSlGlU)vI81wSmv|I@-tnj!dT=(oI<t6L6>-xSv3CJ~-8HazT>?h48o|jRsm5UQki&ZA#<j{B;V67PoCn{J8=R0hr)(GLUP+(<?f!^-MNGkNTcx@kbj?SBY4Cs4#DpY%1S(vAa1KMtn?XHY0Nx8>M_^TbyLk~m``#`O*$!c=7UJ{hP?DW;gaS}ZOgQ94zBj-Chgyfj5_jo<9yK>MXJ>C&eL#i?ZTd&YTPA|ccqAY3jCVzj#$fQWqRH9DKqQrN-Afa|J&aM1n1FM6Ix@9{iaIq|j!x{uKKG8c9a-Z+Ovz0e$$01hx2xQxXkh^~g>L4pNlOKhDqcmsIw-n3Ho6p_Ny?)%D%vaudm@^~T3OGn3=LH5S^1&3<;Jjji%1Qs3RlL0>d(;r890^Ig{w?PaHF<xmSjZjjVtS#S7?{i$9r~mEl}M;U4^#_S_{F|L`lap)W9lB1ni!kI~Fu_eG;+Y;w^0Ui<}o^-WW!Hz7-<1ANN*`*s&}(o;PBFes}34#5Gy1WiPv%4qb~=>R<>8^sSb`w=!+U0ln=WBiu1kzdu5{;1~e;;j!9V5wFQ&NAZ;d(DV$L!B6D_e*J0=RBZ-iTE%K)7H;QzHS9|clmzjE$~Mxj5K*}~y*$j6w0<`3IYKFCN~JOC=T`#khjC<k_JiF4cc*%pe}l|PbVI{)?eC>XBNtl)9+-~Wer{-Nt6e>Db<rT`KlPDXa2p^oxJHbNLh*Nb%OK=>#`*M1a7QZTXsRBa?WqnoF&en+3O>jPJdEWD#V55Ez<kdg!<a&#CRsC&#$v=P%(4w~TuLM)E90#Hbn7>}!18btmytW|JEuIj1wS^*D}R%D&FlX1Qbd~>^3pDIhz|zi>Sn9;75uWCpn)fh*Q$Q;)^el>q|s${;21hqHrEtW4Pq=#x^)_x+g;aR3SHw><mJ2WypE?I*pRwOF9H7>rcO{4Jiu6Z^gTwkags<#_;wGIu9z=LLkr>C^J~M+?QG)bDe_05My_!fbUOKtmtsAY^LmNBH3rLs%|_wKYRxnFiWq1_O-pZ-(OE&lWj7~78{LD*T@`m0E#Z8)c5=s>{(I`{a(i_~MZ_M6Kc4hZZ&oTEu@fclI!jV159@6kdw!dFn=3-)eL>LNC?hiDzoSA@mhTObh5m7dMJ=F3F_#63UzYBvil*tera=(5ozT>5+mnAu>I!!MJ<7<pI^CD|Se5a%%8izTz^DH|&p<#Vn5agH=i4MJlmJhSKfv(Q2)3%kS~pfWZ|wTKgHBzYb?bs;#Qw+z%n+i8E?i4!kWC;=wRIYlgu-dFS!5bK*!*PS8Rza`G<34Vb4y<s+8vKDiS+Q}gv&y`JCDj!X|&BA4ySRP3Y`-|*)bUlRA_}Z!cfvzru#4f(Ev83&Y%`OJVYvJ-@S<PHq-OT%3y_#q=3I+;xUASF9RvS%RK>*LEby!!lf0dJ3xO)Zu{pfX=qr?NHz~>AI(@>l9210f!rC`3cnrMV<EFvezj9-l7~8Fx*dSfMzzx#vEuZ8Gq`G5ZQr{Tuw_4O(f037pVy0&h)QZ9m{PnQz+AE~7wOGq+VRcRIZx=GX<4tsUB-Mz%9{#;$WKN141hD2Gnm@F9+5Av+Q~1+3LXf&A0g2#vZ7B8Qcq&RZ2&oH0d5s6hg%CCT742wNQ$*suw!=sB?174|LWpi=lgTWnB$`c8>wjOJljNcUYk9LeHRxhsVJhQ>P_b)Q0u~<RYGbId?}~gqq*$~7IVDEQ8-I-kq^RR4z)Q+HxQUE*4WTIV+Db*>cIg)I9E<mQ1ZUaB!K2{&O};~S3YRS&H~{S^*S5VqPAcc4*cPnu8pWc4}e5q2&xw-1@}1qYtxTUJG@}k2{m0(V}4Zz+Q5YXn@f|?$d?6KJ=Nx#Vx2MaEVCzAruJrJJ_beUg<lt;@Rhn7k1~c>5}7C->2nN}o=SV%{+r2TA*#3U!oLTZhn!+Y<0nHp2*duib!9Ly2s!WQorjzZ>r}a$qdV3`tFssnk4rzN8*3#D$7$A@`pE5_LXO~z8RhL7G2&HYN&qk*F~~XzbJ{`<LLpjc&&wuKD`Z3S+7^(2YD+X27&&KT4E$#h*3hoyd_vVr19V*2KnMo$1l!Sc+ppbl-21rWf(#I8+G5=IB3{X>MEQjsUMvDcHdSSY8yo{z#o0-Bak|sZ9)e!-`8z-zs`7Rq@n>k!qgI(E?ZpE2@Fjlc923atM{HoUmL|vgTXBY4w=3l0Ll_TY*VU7efUR3kMk{W`$GDUm@Ryb(R<!E$VU8SeyOXGhN2LMEz)&h%%6*V7gEm6~yg@CXoVM!XLAq-#^~H+yakIrfar%4c#kFn0`#|45(G-J8<g7LK0lFtlKE@^iS0Q=~Cp~XN+qAZ}EszY^oV&S|>cPIB3c{xOkjV=Bjd%$<b8vd)tO3I=3gAdvuZI`u<TBERtm!G0+s1)cQ;QaXLr^BH2Rvn3JiD)a&y41;J%HyS={+@lZv~7pbcXXd;1cMCp5VoHIWWI5>0o0a7f#r`UmwCGD;Nk&;X$yo#@#86It>0!ZJIv;Y3q;5-TGINivh%*akSn*m8K(<6w-j!c$NnZxV~p2Vyz)vQ|Ppq`vL8!tgLmOod%$Wps-IA`m>Y73>NKS1z}%Q_ySjiezv5`_Nt7j^g)}{`xGi$mlY8Z6xDGjtsEv>7}Z1Tu494Hno1{+<>BF!NY9~hB5>l=BFD_iLME2%?qj$}GjI}X2PgQpkr7NIky{uk2Df8<dHR0rQ>;V1ki#rE>Xr~x3Y}kATx6V5DGN+m-cZQih6uOeXk>E@i@z?@VLF7i_bIy(PH<2groH^2!?3AuDo1>Bn7S)a&l<*LlfN}6tdL!)fDDAm@ay4^J1lV$-sqVH3q2e<9q@)VVx3I;;kD&}@|v>7bP7wQG0vCMPM3%38A6d04K-|)SU85U>(_YM>RTP{k3NBgpwvqypiR$5<?=(SEP-0r)27>UPMnKfj_Pifie&(t)ZaXF;l@O2s~@l%rTxnE%Cq=|ly0DQ%~c1%A3yAALj>9WxK5FPbg!TY@a$N>3Ky>Nw1rE4`;wAluJjdZyDdt*ZQRu%hwUseiaQ*lcNFA151)R}?DI0q(1rXFx>e5&Cg|O>h3%Ck6N(9&tn)x(0@ZENk27o}1H)*WY%4$xyWq+|6bTf?AJ8wXcKm!*fnWvNHSp$B;N$NUOv{FCTpu2xfw>TCtrjA{B#tC4r5-!{RirJ?=b4Sd|4A+YD~_GSpuQXAn%=S$4+8UM_;7WfUj4$MHPi^+CvC0|_6ZLt*<1ae;&yMP9WK->9cLlr_{JmMEVz9LkUNm3=buu$1NC&F-@KID%^8V6mhfTGFqV><;kID3bliyh-`U<6l24&f$ts+kWi|k2H|zYv<a)UpyApgAoUT}o#pI_48Nx~fpjI@4+1t9)&TbBAU}*UPO(YFmrvo@5&K)TC{og>)cPgl$)^esl%6WbdLd0{ewVtpIyg?YlkP}67v4A7>@*<yPSQUeocqgbZE5|G-iWptO%$v7HK|pdUb#!ngi(gy`y18s+84FSgMtts=>@m3MjO>1J-GFg1m3|S-F>6|TPgW0o9PSe)4*h5j{87rgfy5fnt^5Xg($DG^oJ)UMEzJWH2~&;oM-(rhJE_rT%QOH5iGsEf=pP5p99<rJ>i4F@VECkQMhkr~Gx4=1BhMX(6bC(-m*DbqtUZv@oCJpg<{Gm#NGhc{OMu<{?Hz0KtP2Ij+@Qe~=N{5Ba>0xhs?tdl!ksFXR_Qo%=FAcHqHck@Rp(YnJs!HLfH{i6&n;;B;lFarfJyMBCfYwxCZKicLj*1%_*pIjfP3prFs@Q>Qb$4T$p8Zj2deZOVAyHItkQjj;$`?moY&u0{eXW&uj~`Q;>z?$0iuI@>9C{kG5U@1qGK!AqxXSqCOoB)rS=-VZ&NrUU?3*}+QMdw$wS}V>IN6ooDu@(Mo~12SOX^35F*eXhu#287L1@GmcAf@Qd&lZ?#Kg2wjh-i(pL)57Ay8qD?3U{pKMGlhjnb{6PDpfkmgXl5osQRPA!SvE1^WqpRk+1MxO_tOEWmdw>N|Ro5&8Z+sJ8bqr)&!YJcVM<zi#=n+>;#R)XXeqCC~=N<==gR54FtO1^|0{njYwK9HdqDwJgicF)W0`?)B=cNLkP(Fqs305663x9lk_c9xO9={fWqZYC-h^SK%~zJAhlJp-Uf<AdUU8y};PDfWQ8qOCZX)Woe47*2ntuRR2>*<2tV6SMXc2oiZEE?(Q(_O^Y{j{CKMgQ>v6x6r3cY?9lGQSYP#J=D-1u$ye}?Xk>QU0WKyraO1UXUf3c4(2+l7h71dD8*Bu<Y!INfGU9+*&61zUMuaV0q(1x#PzqdT#O%ejoKeIKUZq_fRQCtxw00aIPGf^S&6uIctM<djD8p21_AenZifWD$D8xq+=GnS43hO47XfqRfTPA_B_(=+LeMTd-FZQQn8;xBA%+_E%R>yTN6%XXX~0Jy1I4~^b{CZPp15NZ{&4fbi6kZsvto92IGG`GIM=JhR;R&OSpz)=+b+9vH;G+&d>64EaRty=91|#R!@)<>N-Hz>eKd$)z+_@MK2#O+E{$$bLYtb{*PKXj&l*s2UrKnO5K%hjlZRxQ%i$P;5YKvnHPs6xl+9q-j+ZpVP|SDugSYc~;8o4)s0Wgbb@=P#ZZK65!y_AvvQ|08JWZwwL@aYN`|#DulV4nCW&xDgU`v_|$@Ub4sR7%>22|K=#RV$yZHfoJih2SAVcyY+QRMMcxK+@`6AD$<RV(H3Rx?w$kJ+g(W&EVMQNWe&u8^qc869Yxe{pIcEd0bxNw;DRehG%m!A^jmc>6bIKo9Q4x1Mf@DFCjD!8ESEnq^wTC+@YJ7;Wyr4PU+~K*)slF|knzh+rGHp1@oq9VD(c0?D|Mi-U!m=nxE++Qr%F8^3-_wtuV+PdfrO2N>`XyLOv53uK=u2$m+V=O!!-I%BKF-Q6m|B#DmSrNk7KBfbDYNL%V!^0hAn1*ETJuc#7}$fae_XUS(LWpax2ZC^7Kr70+dULg02BA8yoZ5LUAzxd3&W|Xu@(cA!g=XnQn<SZJAtQ6m^{LO;Qpp)bC^dTtBOl#Y#e+dVi2+P$*e#;$3lpIxD$qBqZ+qub2KijGdxvJG>XhOm}0fdG(>Eg6Ij(PY7sn8Utzmmx<)-8^Nw@HJGmC=I9#RR62JchGxF{y}CWud#-2Xt6hvdqEM^sgsy6RaR{1_pr%xs;<O&zn>et?P`?E^RupE@7n+#<0vCB4ui=8ocAeK&jKe?5EZr)lT_aaIFa)|JI}gCtvNeAV)?)ir0w?)J$bl@3kbm>L%%kGL^CKi!KbmxgkzyBOxOqev6^KEdv&I*NvJm0;^-@mR?HE4mZ5>PosWc8CEQc6R1y=b-(;%M8ZGd@khpzBt3qyB0U(PMPtGg10PuU`?;nqA`MxS*leyf10=<86i`Cx-Iv)SN6Drrg8A#cU0tg)jB<TeFoIcQ*2-qlI&w3<ohIovOv-~X4ceYiB&x+S@r`0!cPH9;#W&5Bh%*zdM;4HIlrW*wG1`UFS_e>>MK|48>=JfDYox7fLy8{Ur-HRgjDtcq?mLsf#-podMV{u0^gpq6Pf%Mat%y5<Q+{G-{h*S;fY5H=6xnYK%{nYYlNM4ts59NblcD&!%V<B#G16ch;7se#?^-VC@3Du2IQL@Pb7W}p>l#N0nvg*|Laf8JW9-7LEG2HZqSU96_~D^q9}(kC@fJBl*GN@)Ua#&=dA`*$!ay86|2bjL59IQ2bC_+Mqp--n2Y`$RAz42LGwP)0pot|97hTSc5fMwT#gR-E1@FB$D!qvWkys=pZ%ncwm-4FX`HXA|0YP?#hr`f=vV%83X*8MS#{4;+;E0_pb)|(y<Y%#OBpo5NEl-07)A~OE@O=W&%^yD}e=lkT?~pQ<OM!b546kZ!0)CH~Dho$!ls>xuo~`n^qLPg}NkK$G!8j!fI)AbPu7%~xMK$xB;$`3S6C!K@%~S097%`zSv<@i{xBUfj0w5pEz<@WmngaeuNhgIrM{wP9R1kPBZf(iePyQ0v3W#KojJ>NQxoG-nWnnY2uq7<K2y+3}G~1zDpZ2GUCykfD$AEb)NO=#;rgCh|U7`)1petuDL$xSdWc&vA*&R&n6jNw7tKx9FT8=E(va)g*vbii&XBV{Qnqi@ALcs0IiITtDgR~%vfn1T=z!;U2F}~|8!w;XcJ$RM)2QJQ;^@$#@F=ZlF@(?uo;n5Of?NsJUlE&h!{$KDYX*yrIO@F|pSDsMcus9#wX`TS40D~)P1HLq0HyT<2sL*!%U$yt_5TaihM*x({Rv`_PR?R9Cqla1_CQ>hgWP(jsCM*0PC0^qfw;LP0rd#M%&hSId@VEuI7-!DXwQg18q6p50^OYuq0ln#B!=a&D78Lr_M%0o5CF$W_(r|5N8fGI1TeoZK<lN%OV+}Ja-`n6cFWE?{l`!?njyFMb`<d^|-rA(_9lEh)eSHGLNw8-(w;TLuT?_|o*H!u4s{8?PF!VI4YKBN)n}GTxC72vyLj$v6cXWvM`-QA8TSJB4*1~IOa)lLvuE_1V&3+Oxw$YMmPOr{Ij~J>{$J|Qm76XO%RJTq7^1$Sd1Z&;g;9;ujQ}0JW*BLA#I_j^_^!jch-R%YN(kYxtNDs*f^t)-ot<=EOPq@uM&~=t%59V(rwk@pB3Jc!>o<eA(GZ<cS?VsBFxbPS~g0-}mWm(~f#&_>}svNIqGfd;omjb=5sq`9sLc5LzswfgWb<Z%67DEaL2~%C>?8m4<m(nLriOaTALNKJ}+NvsiC4RD{z(Xj)-IafJ#S+eGOHX~H((HUff_?l?*b~-vmArj@fcwAFA>VGpQqnKIJi@?c6P%BIaX!;|N-=C(Z%lVbjG@1c5U%~2f$`;x$@2|CsoVTCTm&Q5vDv%NYxbq@c1BMr{fc(OnbA`J;Yod9PWGqWNCHefpgE%Qe9uQ0CGhK)mB&^e$CQd_bjp2TmhrD5?}iX4Xt58Q!nUA%Esw{J7KPPt=lVXc%M<B(tEqznrv&5i>p-dkuQ(ax+F+yjsO+Lm8>Aq~3T0g|_w6jLhV)hzv0Vl;J*rPSIWRJ+Qv@K(B&3e2N*-2~nA!Q$y<iWfB8cG96!`B4{9}P>k!;|XTkn0O7ic)wS)5Re#gk@ODXKS^)t(E&gF&l)c&#)V&IsC_(RxFwc-?p+^NWN|MWm9tvP8Lt5a*F3nceIlPwR^v$vpLuP!X>AAtVft>67|kQSssCk?WqUIy1JY%UXz%4E=((rt(gjwnpURh|U0+X{1!v1c6!broBiV6g%ZT!kn2IbRpXBkG5_6Z(DDVCrJF3`%+xJNfRGx(A8d`z_!Xxm3y|7z~n4shs1o8rkZ8C_mS5(>Y410pd9xz4+?I32jA($%@G&4{zgbe%>8ma`bNTjAOx7sCxb2Q&li1jM#VY@*@PEQ*<H7}n-E#I1F%4F=CP^~h{a)~sOC&C^q8i2ZAZ7xg^?khAg5FkbLx|b{}kY?K9HOMi5DMmnH-0J`h;|aKZ)PC3D9l^L<ofZ%&EQvHPTUJ!G(`)cRchsZXmS0`3XMmtLCxi__KjNV8WbLJFn0-mMNI?Y3oxfA=;1vp$iGYDky!=0REHGY0l@AkUM@sMjBAj3nO6=vP12vxd^dI!4l3+X3#68mD(#2T`WUl#(*o7m&y+0k{VQH(Fd~gcub4w4^Uj-6HBY(6X6=I09YTV=sKCD<q?+NaV`>MDS&91YxGlZDZhq(%M?J!v+8NHkr^4hwH07MI))KzrB81DH8&iypt5evj46J&ZAmPpfyigdxu)!iVLute2@^<?yTn!|;W4N!cC^RA5~*3Cgz=7N!=U_H8exN)H8EmHvP2-&&<Bgz&Eau2npO_dQGy|z9T^B`#(1VT@;M)XUZ0<dcc3jc*)h|kc<Jvyl8LRbo#6kf+1vj*RC}2PDqD0^=Gsa6bK@pA3Hf0+B_;CALpTCsu?*of-V6@OXYAB8*Xe~nf@dZmg-n5>R<EDcDTN5PWioy(p{U5-<JnGIe(t;nRiEF`Kf8_MaiBJ<%^s7>zPrMxAlQFy3A{H)DX7GL7AF+Zd^<uj>!@<L*Z4WzY|zy*pKYNqN6g6~2_IPPTCo@AZfP8e-Q{F!|K66tp&gF=3zF}=^zFWBn0XMH6_tejN2S6#2)WG|0=8Kt+k(jy_{N8n1k^c1>CdED2Ya(JMUBTpd(q@4!C)l!k}N!v;S}0?{^+`Uk!5C8V}oH`h^SdJf6A0TF0g`@e|a}0EKfK_eu%wY17RkVL{sm*n6x$WU(6~(Zq?^YEE0-E!n4*h>;RLD-H!(zQTFTLAwyIisWQ+*)|Z_`wBBUM3k=2$)>wbSh94nD;SUm3nsK05wmb|GQ(0h?Xlw&tZ9&PF+zVB53_%%G;6_4RsPTn|5Pz@I!z2s{Rqe<Qx?eOT(PPp&Slf|j8J}<o4dx`aXsr_8r0^CWI_s5%4!Pz_qrE|Bbqm|Zj6~qMu?b<A+X+6w2U*ig%t*CkD$4V2aBV(_*1^{P36(>7GU7v^tzAtoTiAa*fdAg9l<dQ=z<%&6cVP{D5%0YEs6ywXg}G1R89p?*R()wTis6!Wi|;&I;{-bo8E&Qgbgvn`BwQzhj0wdRKtOl<b6J+KetYR5Y_1XM8cAQ^#S?;4Wt3Qgfv3sG-zggY>e967QR-X_lxM)CTXq6QPHI_|^L01TtcnxLI5+4ZH=$uC$x!RP#gjv@Ij~?CC{udlahq<$X+3@lFmMoXrKI*EAz}t#6`igX1b43($>B&F8L#ik%kmKY8pAj$AJEe$SVEdBoBBM@==n{z!vFy{aG;jD{DzW14=@6n%8bh5(Sx2Me1oin>ekSO8<>S-0smefRSsQ2Qga_1mYYsk3P2D@!lBS%Ct!n#fyyAO^p9a*G?x=;J&3iUi83Yor9iV<IZ1RLnd~t0<<oflAvW(vFC7;9Xm-~wIkNRts@y<tw}vdx{6K|TEP{1X9$4-fFMcEgEm~8UvU>&o-R9ur9vHm-a6fJPX<1O^6oa?%LkU(A)h9wK_MgY1&lQ#4+Fbk+%SCzDH)(sb@agdvgsGsg$LGP1lHy=3aHonoFAhs2X}CJ-Q?2+2`a`*u2WCUcDe-Mws}}xAL7Ka28!fN<tz>kvgnBFcEC$Fk`{v|P2*dieH2k{+;G4@$(42QBU-4p>pi+H;O#r&V>U$5X>aRT(YU`a2Mt!NF<BX^_%8H<sy$P|}%&1|m=0v$|M?BHcE)+ye;f5|_bGkKqjO=`7Ea<h8&>;gcmgnP$2b>R}=$~Hvc&c~sm0dC^$~dbcHwuhro^>SO&(xGC!@6(rfouvT5f&WJLU3YC-rfRFVqgAXkNLsUD!-nQJZ7LdyDQ)w6UYVfQICvIV;FaiLvzr9FcEbON6Z=gnDgzrkVtVPfXiRu_iq-+4z-yLy^us4rJj|QfJqub3%>nyExf}-YPhzh-qW~g@C%7BcGE2Eh4wTiBht~^mkbrtZquI2QP{iLX40Tr%t|odGMe!Lf&h*j$oH6HGVcWxQ-~C`4MnFGAgiK2`~ZA!yF?r@$S_*X<^S)zO2wgW!x`_6GOy<6DLTJx8a*?f&Z1;fAL~h+#%hEg89gBIsa#f`u!~f~0BEdqrR~KF$-f^7{P5=OLG3fZb<by(oI=V!JtX#|epFQ6mQ7&-pP0?+M8sOagMV#RPLie5#09IzIOBEiZXo~>%VonF__r7bvg)2uIsWi6fCCyG=D&*nCT~p)a*ju*bZzDcY+RRlw*4N+sqIe^fjV*%#jybl>nq@0Rs;@FZst7^-<<iyP*q0Qd2t^i{t7v*>7yqPLF4|H0~1?!U?~HX9Rk|v+$bx+DoY#lZ#M%}L+Sr}YN*_@%WG50>E31-(UOp)B;3gCnJlZTD2h&^=s<A-ssgG4d6~E{0;P>r5`fB;RmzcwS?P2n96AmWgwl7C9P1<iwJ{n|CoAx^V{fmJy}brKK_MUi-nsqt{eE`u!RKH%_4RI!-NAQ-+t59Cr~41CJNVr`yV+a1X4ZD0FK_$%YybV#5C_|j^?G}I>hJsgaQ9cAe>>fC?HY9N?VOn|duxt8$m`$Wy62v~X0BU%Zu_w_Z3mN`I<r3QR^9jZ8{{oBm#c4`=5{mHBy{eqX_EQbyOehpQT8$2R)Xj}Ktw!j2BYwCAuf0<s+^$~UOrD}c2pEu`&M~#r7|fulNlW(9g>iV0tT{-D~rs&n1{*mxX|<|u)^w!$-#%hYAj<jqX1KErZlBdh-ze7LL!l<2L#Lwm7U);|L(VYfMNqdf(8T+8~pG2e!us2hK~8$!EFBa6tcT)?-{oJf9^3*P|1hMCsi=bv3!tWO^Eu0<pQjRfv{OK;>`MyR9zsCOtW=t<#Jx7<Poa!1rL}PL{{Xpxiw8&T|K5Xj$UIpqNjV6{x~qpGIQnsTA9nKlS-mS1_#Cg2S&p+ni(VV9MRVbZ2#Wc_4|8tVBk_EjMD%R0MwD$jF=md1o`$5J_m+Pp|gAqKDTj)_FM_HJAU}uw$*nKy1(D%?;AsR?=dt#hh2m2oinudx;cd14XwFjPQbl~-3|6@j??h{*+)sq5<fIHu8@z+2}R^FqNs|h=uAeKYr#p%1<HvAZzi53YeEM)Kn+VpgRx7+B?Gi2ONax}G_}6RNEscFG-Vje9^~NQK$IR3sM2UEUMp9gbd2oE2@^%xSV5_3eMYg0qY?-a!b0^~RjVz9Nl3p;R8?zqEa{5Mv=l2Z>rzp|!C9q@uoEXlOPn;47s<$|WF<M_VoF}jN|Q{4prTLXRaJ>DsWMHCZ6qaTd3b1gc*KRV8ckFvl}ecip##*E1Qat<9xgP@BPR<h<sy|(ER4pe3kMGKU>+;39PcFvtVC20D4-G@7&a<$U=|_4Bw-naa6qOK5f4R2goPDit-PpC-jJ<>5)a$35fb+LVWc9WLP0t@2U?GCaH_=%pNxY{<Bv}|NQejv7OS-^ij?5Fg65l@cot4W+S;y5v<HFoLoL+0zuDj8)t-RN+gzP<-U#>R&+B+O&V7GC9=L5ouW3K;R>A6<H@j}&H1DoAZX64XcL|MHecWxc0aX>O)<s+G=bQR#+gx{_)2t*FPrPmH3LY*5z1G(bUBWr!Y}~CAeRDYM?i=rZ!>3!X<86!0<y9nN*jStQMl|=zzis2dUJj?Rl5Fq`!S%2cxi>fH&Up_thVER#@i%OqayXp4fLhhO`&wUHSXeYzG^jGS1cjw_`}3$L1Ye(Z;<e+=X6kf05uFOpsz2z7T)Vezf8FkaT3J^&4n#;eFtB`EP*}DVv<^=!)K>@!i?;^lP((yj5Gc@@n2?CzOhiC%ItnHtI1&jg3Q@7Zz=O)fL`Oip@~4EuEd$X{NvFa)vlbpaIpQ!K;7}LRB@%!jDYIw^g)-u3g)}Nij}WP`!XhKm4@8biM9|PsfWo4oVj&1@P*7|n9zY8|Du@$^1S)l8k`i2?q<G@O$wkH#kEp8Hx6kprJJ`Aar-DNNbzRd}_}E>RwJH0z=A6IHMu&4*$O_wQu;I5dB#>Ze77%X_toBCtF?1Xp+7zL!5;^M)Z^2|~>|kJeyxD%J*kpS2C8Gj>i^V7u3>K@vELiptT1UaKPnxjL<+A`}SU@BkIu4z@NOT<X(vfgbp;$%dA|k>vFatIkgjiNs1xQAaic(w{p*q;Vy0(0f`D0JNd7Y`dn3Njh$ULUxvldZQqI+yPn_IS<-po3AA%iM0FTc?Z|9cG#)30vBb4~*TWKjN5$wS*-eg=>dhLz>1$plGQD^r7Uff3`yVLv=EMHt7#A;Ls5qDU!nl-5$sBqYToA|irW8VWNpP-tObTwJ6_azdO&0y;R>0RbW_tBz1Cg_s@0&&Xjk8b#8`gPEADsAMVOKW?Q7Az4#v)|f^``4}g&#yCdH&t_RwnZ-J}e7kg7(D<Q|@z_>XRXt0unxhspGMX!@7c>>~@M!K)wm=^Yvk{F7Kmf71N-0mXR!W&27Q%!kIygo?r06MK3UrW^O1dGiQpdV{lvqkDAR!fykb>yY%Qjk8PAmC|DxbBQ6qFMXYXAc&DVc(Tk|-zago4DQxvsV&9T{iQqKnm)WtOXZ+9ibIw-%?q<uVoiiclC0H(L-b3PLKdc(ZBc)0yegFfpuHsYcDr&>~SVfI>(>F1g9+Bp*UOe7vZDAW18hr(x*SDqNBoMzfxZB#ubZIAfFfDNu2tK^7ONDY964jM>7_M!V%C3vp$&5@Msth8d^Fv20$CL+)Sbmbo4FgZoC-NC^W*vz!^}Ma2whBuTjzLpdl8<`E+^(a3lhK_PjZpXuMa=#=4H$yLcJB!+}o-imbJnihjn$H@jITf>(M<pE_yNdKinw#>HIS#GMzXLtV8ruH~hr|B}0^ygY{SK~I5S@{_fkBAvhk9W1?)ny%Vb!I_xp+I>syO7x^OvWh`ssviitEy5BCulg;7Y3Xx7^O5F6mPXwV>CE(1so@#Tw!hRU32fjbx`?jYf#&LziPkZ_ibOtkKyC@T(9>weP)=hoolZ-H^{Knaclaz_31i$ZHKM@`#q?yDJyK~zVEUAw|?9WxplX{|MqVA*_-?O!PfonTld-NzruDJ_^sEyD!1;k$L;)f-T5nf*WCYW<!(>kYlCjNsngf03!C$N-cCfiuDYHm1t+BL___VLhT7l$ntppLbl$$u-}QMRx4*X!zg@R|=-Rh`uDg9--#t`s?^`$L+IwC19QH1+LI@$;e-JudhyAb5DOBg2-R?TJZ&}}4Ww`o~<;&N9$I!c<#{)egQ4_Jq-}8Y_9fjj%(I@nw=K4UP?#<u(wbrbyJ@}k?{S(6ff84ye{kb)F_Fms@=NvwFYkuF%-P_#Qz1#agZBGAjGvv2Vo1MG!e*flPyVqTIb%i3&>b_6s!#AX%x3MGH8Yehrl6J{SQY!IqoP?TFxUVC1+A6V9Y3`qUNaDJ^$IS4(|8}kpUk9>|i;}zhm_|iOR*jpIkbhHhos&>mS#jvh<+fJ#$?x34W!i6@+wX_U+W%wc+JldsZF37@qZgF&0OmqLF?K0sTuFVR|K!-OgREC-DL118X|gsQiIta&1!j>Z@8vcd2sIilDt<uB(oiuoC757FE?8uf1QXUw7LyTG(hiLlDr$_Tj}H&YSEeay0Qe}0R!7G8;fW(8j|s(cpot))B27R@8jMJcq6tJ)Dw(iYLLj-;gN_kWwkLGJvCUvGjF>K{gjLI|4iNwZ00IExVHhAB5r{-Gi8v3lJncS2V~Y{U&x4}~EfkRfCB#9PK?nf@2+RP%U;+dLrd<RKw-k_iZ%_0QIC06^q$B_tFM+BRfalEM83Bvimdy(ZJaG{`;%oq|x;H2Y0QR*1f#U?s7IAWVYEDWG^89lgp7S8lIm$H6|5uez_)KvhETS}c=NT}%?xdYjz6I<Rj%m{GZ8p$y#?Syxki{yboBx!_fT4C27St-f{Ja-CZNWQgO*C|;GGK!LQ~Pvh!_-FLi^M7#1jIm30&spiT+Y9A$We#%dZQYYXwCnsNdE@%g2Rp;INce7hW%d%{X^{!j0HS`ttdkPATkS%Jp)MWMo&<I-^Zod?DMK}t`B2pX%0vXMXGuj|9^N|YVS0RoN(GG{oVUwsh>gqp$!)rORunOQ=WEz?_ABKK5(WDcW1O*^(v+3#)&_|NzGmi4Q(Wsczx4p#*^^ma@xe9Xcch`C8E*Yk?{T=nfZ*@@AhQs5h$=YW<@hnqj?#=-3&h@OY2y^$Rrf!h@sTJUK6C7@fl{=6OVM6v=z;bzD*?Ne}YE~W7Dz2ty;0Q)s6;1(=#TNYg+3SUzE_h<?#{>;BmH(MAB^AMei8Gx@tB2;|->?Or}Y*{0<EUe+c}Xil!%dizj!PY8w73wJ7nzB{q+OZ1LKJrQT|r>XZOV046Yu^e-rKn*c(2rnjRcVWkMN5pAL4nl@Q8fa8)xWE_Or@O}1dko3r&k^pwx5H5t39q#jIL?WbcC3@eL<r_b@|F7}j0u1ZJTHd4Yvx7sZlurkHJsiyR2CGvw>?DAr;Gy?M85KF;^KYd$hr6ql$cyO?L|U5I(BfZ+XOG@vnXfeoeYNlzY9Jk{K1g({&L}cd#%Y1Zk-{;1dVX*%6n@E!N0-Tq;wb_bKQsJ1h5JfwVs&Pof!+gyHOJyc;TyW@h=TE!lDI@EA3!mxacv)ZcYq_>T}Os8<AH_D6m)mb13a|E2^L%;%_K?DKk#W5_Yuj)LrV1HmZHq%aqK{N^q2eIP=uilCRLHGb{;5ES&coyK!=T1z5taNzsR~Z3pa2Oy1Yl3DTy36k^|_ZiOvtTFU83H%#xYZ?FAzu?;V)Q40o$xr+kvP>B>=nVa1;OI6>k<o-}^dso`GiuNUMm>;wL-<q)fnw|UP**;s$mmboAoH>Nnk(O$dOlhRXCh{yPUO`#A*iqVGiM-bt|$YNjytz_k3qT~oyat-ALqot5Q*PN4J(h6b%;zJG5gadH5J|!6j1hDcp-<YVG08B88QinlEFB{^&fKHG*Wbr!$)du$-t5NFaMZij_R&yAL@XBGukdE0=BT1!G6`5`Bs!xhezW=DT&ih==b6R+4DWkGVdTTdWdmDa*l_*@9ESjJAjE!+b@j5qbW?WY9<ZRibqw-h}@z8V^ns?HTcMaPG*gyi7gHy^0W<lC7{S_qNlbcn7RBT-y(+AIUh$LPO+ec3RmHW~SQ;USqkcbXwN)-l1c7>!+OR4qw+mqCU2qmZbol+{Wj7MS~Y|WvJn6g03>D<K-n?WNToa+?)kC*z7opbvq#{VukV=&PBr)vyp4(-@gR8#&m8#-w8I7=4Ar!J;ad$@$Df<~IkL7k*Z8grmKCX+M`SHAoUK5({@5*4KrY@A#^t?qC{a6)LUW+)Q_jlMA}vk{T}8dE&n=xQsU$pw56Tvuwl>>#=xzAVZ#nZXVJSRF(&UT}QoG|`tdXVkmk+%>?m3EuDveX%6&gX+-KcAbNxP5P&!49mw!N9B(`sia=54~q{^^mbgE?7=Aek?g841>Fi{MxT3Lqy6FthHT?S2@6%C9<JERHIcF|TFyba0wy7(S#UA#9=wZ{vV1Skrp{>t9ayyHGp4G!B<Et&0AF)Y(LsFV@1!I^5tztHuZ1+ZlvV2ONyoDz!Z5WW4+WB1t{NQ#D0eKYAs;yaG{bUl1N4+0VP#(qAoYezU66%kb$SwBH9!~*UBD0@&_QZ0Z4k5u_Xa){!JwKp)_i4Q0+OS}{cxHxmKbDZuwYE&i@aqNunVAX1SZQW50QQK%gZ*BXXJ<H4V)h2Mbq<A*(9+HR9LZ1da~MRn@d0p<3BuTCE660?-8tLqj7q!a0H0*VZq)S9l|(|xaRTxC;01XQwynD;tdNo#uA#wzl!Nc=`1eLm@FLehpBml+%66O?eXw5=tqvt?MD-z&fVtgXh7W&e?oP|BUQ?=ftZ~)MV5i;uwCSQD%MfmYz>Jq>bQHgjT1dhBEYh+wmXP@W4#wPDN6&2A21{GwXsQRz669i0kA+V)JV?}e?^ob8=#7@H$cNp1q@%)T&FJq74kek$~bfqux3rZ#aBzab{BQps5kh(2r9s~EY!Fl$t`)K`xKi;k{FHQ;ps*oxGLbp5uh%l+-#}I{8oz!KOhx2;e;8Ld+D|$MA}!0XkkiV`53rC+Y<YHUui)b^|qzbLnb$iRi@@41xKK7BI@C}s!Cg*gfOzR2hsP$vTNiHp=XCW$-aIoLj!;E)A#6WzuKIS;mf65wl?bU5(>KEw4jD;)T+w)*o!d(i0+UoGQ@<j4*UvL#!$++h`j-;RjR_j5acxfY(nct^2}|4pf4aGj6X3b@TeHaf(d@=c9w9TX2KN4?(x0M-ldwmeo2mh3jlEh?Nk;0i$QjQJivW^r5;6(a<iROrd-7k8iT0fqC8UGv!z^AXP=RUaZz!v7e_<f+Cn<X`Qi|4*Kh`hrKCMWWc`bSZ{L=+GV&dta+QIrO_|(ZNIn_Cqsj=LV}xzmxuP$-c$2E#HLJ?0ErT`{nVM$;XKYc%b0MxI!9Z?81Pv(5Pn=>Pn_D!#j#ech=K@iAfu5h<8i_EX3W+E{NIu^q7_swZa9-i9Ww^_h`Dw2rpZTEz%swcREGccW&m;Zxfj(Xd?2^{_UXrA!gi&~>KlSFwJ_6zXP{1Xq({>endCKrBYm@-)h&>Qsa#%ltfva{bFK}=+*`<Q7xe=On4sq=qgW`nV&GkrIzEfulV_RZvsrBg<$<T<fSADQ%qDKvNP5C+*fFK*Dxlb$|oKDESRri#+Xx1Y-dBG<fSxa%_BUVL3bv95&%@0*kaG_vGCJqre9nFm0FNgDcia|O(c(!3itpP%oK`T|^B7`orJ|Z}TN(JjMah_XV9hehYqeB!{PaZPx1#*!|Te)*tkFHJ<^ZvM`AjS-`JsJReafe6YY^`2VCiBdt0U<~>vDil&CZ02+8p^NNXSXUQ0#{7R2$-f{`4<nZD@a_Y6q@4FU_OD(rPAQW8R2*++qw6Ab~^Nw=rO?~|AB*X!jZiYT#-gKy_8O5X=E@dceiItzqez_U+78(r9~Dv1szJ^9{BGO$h(sL{|zfL6|K7u1G8hr`vY3ho<aZd)|n|I#_IQY9rgjD)qfB*0As}m_FA<@>D7_bbVNF6R%OAdR^D8&mGcFE`WK|C3wnw?cEG8!-m08#cY*jTY(V$)A4v@&RaFZ8Eue8B8FZzXC*GFwETY=7pBT#=_e5+Yvy%KmFOy^FHWbY+Z7|i1@8)&)jGqWarCn+SyJAtX38Mbn5kjhX2Qn?O6R#5i%AoD=lC<Q(lH<CmE=tM>Ru_iVJ-8dFpo1z<XC_L+j!}s)BYkM5sx>)fcbT{$A;1B?q89B1q>JZ;U}<@1HnmJVqp}sh8$2in>K%@D7^DjnL9OBX*zB^pakkFr>4ZoWez#zv4maxin8)mXA-7B>!@{8Tr<B$z)Aw9i%li~@Ww3Z-n1OLw_N9z$%T0_rA{M15eD%rC@&E^zLv1QOkpOM7V#B4OqVzf$E@-E_j-ZqS9#(>wxoA9WDD2D|%cb!&8jcJl+q5^oP81z-sQY@VX_?O5yY#v%JbK0Z0KsV0N?d_3JwctD*t#uYbp(dj0NscBdbPt7D?PT0T%L2U22F&HN+oLR5>l435=C`deAjU_LwHsVVs<o+g2}0(Dmyd_)q?FofiY-pm&KJS#JV%ahKi-xj=)-LM|#Z<j(n^>S3}*6nkSM=B_ZPBfj!}mDlla9lY6Su?_9c5D7CcjIbJdO%tKATvk9dnDkorwN-MvE0{oOhD>oy8iz`0cj<}o=sPhb&R6(hE-%@~Tt@fvVY~#nN3j{^<y%l8zVn9+^JrvjsTUYg5ZCq#$X&2M_ubj4E(DY*Qis(QyXka&-@;9bKIZXSH8|U?W$g&6;w}Ixnr!M0l&>^ES4T?z?5HV!1>G{srt<Xj&WQeSvNn?h{YH~WRC-23j+5yQO%65IAdKZ!X69eJ@L*7zn0=B^?g@48J;0Lgd<qK-X2-7^5)k%Vi4S`sfS=Iw}Ki+?OK-C7<12e~b>T0IC6Kz2OPq?2LNrQ^cP!QL(TFhIxWm@1x@}jgwBNQEy_HzJOP#0y(356Q;#W&q?n{U1Rba<G)j>s2z5hKS4n@}fJrCZWnC2G5p6-y)z%-jQVi$wR+8gd5)(5HxmP<>2di|q29;XjB+G7nl>i*oPBR~uTp_mnTUz^$)N`oIgWXy)X>?#5}Q9iS{^Cf=j62i!w~W^<ybKoO<b{)))x_fYx`_Dq^lRAGF*2*FXsmCyTe;s?mBrBZ%<rDuvT<*HnuYhfM4{liL4LF{g?cotIS4<8HM(cne#vhe9<2M=@48x&Jk((kVDiXVRAjKS(Nz1S5{b13!el)-QOYL%Q+r}yB0<S@8zdj8n>o;V%o%Sg|t{`a^#(LM!FEiy8L6wbRYO}YxB$9<eF!e~I}6Tl_l^NSbO_;&Hlj2Yp^I)7fOv|g27N+6?RnIc($jV35;a-Zoz7v6fSEZ4fwr+Eq~dP|bC!6sas%6ZaNEVGg*7TTHHRQ`4_9Z?ijn6JOjij09U=nphmqMPK%U>^v9k@>X0c)oeCKUcXR$xAp|$1UisE=?(1&ip*^@;&i_uiGrUHSGC;xHg2vO(vUmep;nxWC7PHAocnz7O`pB2E0cMPsz?f^x~xzJIL;ZMp^yK89L|(H;h?LfB>kXQWBDuHw{~sxQ%ESkhvHa*`Ff%$x#0)Q%qB4$+XA<>4t;5BR<F>&B-eEW0JKlZaC~sj#AIC68}-*eEoJlNnwm4GRq=zUNWy^zPNw1-#BJHR#`FQZGocrqM~6I9g71`K#uyFH8UND&JY^PXKlXY_X}dNnW`mX_?+&pAK^&Zh?Xsov5}WbNmS9d!uE1BC@P;oq^5C2o@(W=7bZ_3q)W&1A_))ku?SxCQ)fMF6ZwmP@C=PFVxLhWI;<R%Ik~vwe2Pg4CSHrE6w*_R1ce=-sACcBQ9Hd%IgMV-fwy98=NDrw7!oNsdO0<YtaMRVAE3pTxL6P-Twj;|eetG6#!a1vF5nt4`*3`X%M^iPgB`^Vv4OT#vjpJ0#o|(<&fLC&F(Da!;j#MQ5_x8B;Q_;)o(k<}2Q9-OQH}z%p4QY{!Np^MILUEHg`VfhCh3KF`8L2Yd)Io94c3FaKe}f>rte9^F(_?LctR$oL32c_>stc73H61Okm(3ryeUp#$J~I5FT15VGFR(M9OVdTR+<eSgf1C17%GpyLO5UUUPU4KOMQ)Ls;3W?+f1_h?GBeUVfo<FfdDyD_zw0e)C7#G9-}^wVOM1vTyYSv8_|vM(O^X-VF<e*DYd0e&9sYg$ReLJm&013yj8o)Bl;%jO$7b7)1#14y|z^41467M5{YjzeqgVHCbQKwztN$ik89uXpensRO4g!L5q=gB7{$BF_!F&ul3+KIEU(~ty(oQYybPv71y|H^mT>jT_wf5QG2Ak}4+%{E)Mf3)?2tvJCx>|2Ey{o$));dtN;O;cyB@WD48NDueI`9KVo{HzvQ<$GCygN2Zt|w5U4m*^zFgBNVUUoQbry07bomU6l~YD{?(2e7Swj`+E%aQR%}qIJg#|?+Vmh)fJ(7$)LSI@%cTmUyA4CB#hG^bbmmo}42=HT6gf@TkCjsw?xM>n4-cUXlQ}cl5XZUhufa1pvM8mAa>7e30Y3at;4pkbl6-faAlQCxSmfR`*{@h@ScsMmR<9poe!6YW33&a>CKI_qv?DiN+qC11^pJl-xPKDe+R8fm3@)zl+8K=#AWbxFTAkbm3DWOHO4N-!*F)Ss-HOLYvz(A?=_^GH$`u$?==Bbj<MwcjumaK9<nsbXJn$;};zL6n`T*P+pqMptUe0M>XROLt`)PEwe1=r)=5KJh?X>cVO%HR<~RzT!}Yji?zkzJbpA$vOj<g<u(e#BMYEt}Dw4a1^&yOL1}GmEAqWi;55TUh(gY=_Do9iU{#IpCpB6TH&nW}(+4c8F_k`By3yOmyJ>TWVc+>7)$gf5ikqG#+IzCiMA#d)F*)LxSQL*ve8#H_7w3;hER_pNoeZV^ZoWrz<X6XXA~Q7R9w3bdyyhK#8$WeX#6{%Z|`mVt{w@buTUWvUu?BN__90Yf*x?aRtBNAcFU;c`cW7GhkM>B>-T>uzF4`IbZR563bD|pSXsfEZwgmM>I};DADQUMP>aNssOpad1XD2YQ#XU764Z30P2V^2|WjNA@QN^CQxrX+)^e=s9HdCW9+E{eIj#4K*ndYd4=QMSRoCP<M8)Pe2sd*yulGl=;+cEUVu3j9Cq~<0MN4opyXYFaNiCrz^t|zapfBMt^nJKN-Ig@*7rMwdZawz0ElylYpZL~?@U+OWl(g)rf_iJ4K65?+`SeAq{BAfU<Mi(dAy4z3Ob^hbFMXghHQV7`A7+9jwjOss6_mw83A0RUAKi1fYY|sGUUnOJf<~QCQ<I;%{H68V{;f#0O`R}l~bLDOUwHSH~Gip7Uko2y2P&lo<9U<Orrh*aV^rBi@SIk8+xX=?d|Skl<^<k;8h*&LNIqyhR>aap_7MvH4}`FNw*=L_$LZ3U`sp3O$^x8NcV57Q1MXMZw2Pq8I%<IJX=J?57C;W?eR6bp)N@J9X`G>BM+a{l_8AQJ*cTUUX$ZMS4H$Oh8L;>%h2S6$AX}bn?83RxJ~6~@i_T~kFG{ji@YiAF>t>2fI1Q`dX?pz52`LE#G$>$6$TpkVe>*=j7yVVh=Hvd`^B*c+*;QT_`f^EVC@uaMTL?^ToY;g3$LX~;~=xm;!3!it0jb<T{t-j^Ve|a7Zb9@5hxh_X~A$BW@V0E6Mw;i_D_`3%vKl;onF_LjgXtG4}hXjUGlR@W%T4UG!bwDN&56Ima-j~WkG=DD$1=+rm*@|+YGqK4^Sk2sYj(iT8pr3vlG4S-Kw9s0@!oJsnFyq({li-7B>&<VA*VN9&la*H*Sc4?ImdF{7u=*9`>A}QzeDCY4>F)KLkBZR<oX=WJ`EgZ%_s+Mg{R<c$1#6eEtr1E(n|sxG&4t7v56m<W1M^(i$;HYJdqvL7Sp=3)<)u*Ncv=QsT2dNe3%hlYDUxjOXjUi#Q6I;)2n#HWTelBZur)VC=L7n$M?QcwiZKXZ`xc{N{|c#$TbtjBJa)9#Z4fygUH~Y(6YdLfzaqWxNsrk7Js8Rg*oTC`{RHDaKFiNyn6w2K57-cfeoB*(ss3n{XY1EO?{z;<&~|42K6l)wO`ToaLl<q8|9AlEoS4hrp%94~LhA2qJE}fOBaz3HZ9Te~V|$DEVI0U7scJ{+BqK%1%bic=ntPjujn)&To8ZqQ3|u)kze7hWrz@skPqpc<%eWY}rs-`gP^9AZYitE;q6gxerT}5N_DoR1d-Uyx4Tpw;D6f-5*VXn+KqG!xMl+FO+#iX+g=thXdbmFfQu@50VdYu(R>CC471Gq(TY)BK{?dGMRI|c?0Q|XhSJtdmwv>2$Z;+g3moDKGNnx^mrUDD&Wr3JVw+5(@5+9R@8=q0l@@3V;8_%j(k@X!tGb?S1V>i#KZa8B6`fGLBRQOIu*>rMe8Ek$D_GrLHfoS4`kT-e;G2aE`AxiGjh*)i4*|8bcmN_98rBg>>3s-A^lN-*B2J3G9U#IZU3@}X}|$1b_Ptt!=X=2EDhRd&4D<H=OUROI#{inh2kgon$dJe?*RbO-;1rTX6{)25DB{lSvhyDn6ZhQs5EP(c(`<zpKYv&XElE&%8M=%4!;}f30C<Oaz!?SZv(+}O6?Ys$?k4=kHYW@H<pxFzLto{rO&U4PodD?=7&%CN{X4Lk1eOAlan80E#VvFbPga8D=k3Z>qBlgKzAzmPV5DdgyYZaIRuvuNM=P$MIf23jE_-O`Dl34c2es62AaYNL?+M6*kz8PN7BqOML5&9&LH1HIt@*427@jN8z*6xd{O92H+yj{*zE*_nS{VyB@q|^Dsqt=v%%Z)wF>c9c&iI3<;Qairh^Rg1;t9#gDZ-aDmaomQyDSh8j?a(rO4ihrPHt`b}1BpF)VRlG$6l&#8b-a$CFy!6HHALy}{kK2(g%7uZ8pkX?Ed2-Ck0f1F!3t|8nn>{C#<C%C><8NXv8cJb8}Ao+A4Wyllk?9)<THdLN=h4CB+3Rg)McA!%)vyv<vqof(j%`$iw1XFg%(!#wRBam)7$GYO?FQ>(-)605e6h<m0%Kq?p8=ZODLUndR7#JkMwNLXZP61E76AT2Q^l_6b@6lt1~WU8cxmB}M0Ld?akX5+Uz=pSd=HcFPU4?QnXTKH9F4dnGB>tB9((^Sm~$O3b<)zCaVaJ<PhCKI<v43We+<Vno^x+-<5T05*Frk;ta#4ow*^3SmeyiKK~sxfUqj6aCv+7xLdJ+m?7vwamzo(m4N|GAN93kROV;-CwNqm4GiEPsJ!yl)%I<gUFOQLaqv4}dUyprK2$@bYsQ1FU0Vh7cz;C_m7=EJ(P3vWp4VLt5voy}A;r-Zmxiu76+6eGj{}y}))-(AXu_-mauA)*klKMAt#d)-b<c1Qg3>d}OQO?(NU4d}L}Oc<~K%ItCK+KK7#6gI99)q2+R#>3F&6A|9_Y4m(Hl84@aAD^~&F7)b4)i{76mK%yal`=4+S`_T*>(@16ongH=P8flyCdwhc&e|IJC=Dow}JT>?-#cleCYI2AcVZ!vC<Pd7=5r~#JQZU+<131@KS1`b#r`Xw~Hbi|3#%vO|KFvs~#IXxUbRZ)%q{k?U<5yM(jRn$6QMzXSYEb^;X_&USgUlh;Ho}Y9NhNojR$oBks)F*=ubVQ_PvoungX8p&dv{flcbXs!ya4-uXfNDm*mG=h3zd$Figbnt3_cz_zR+?bqS)_GLxEy^#Y6O(?1tiU2}bnz$M9$crs7J4)=Rj5;w1xStXN8uIcDx>Jvn!iPgMh6l_xA-h^O@^v#WZ`qbo<R=qo%JTRm;mjaOri0z%&Sxz)bx-j$W^r(~sWp{)XnYkB)nI`*cV-_Mtejg;1342A*3HyP3FUv8({rUBYsAc1(F!P7Mb@gKxDoMccF^nn3fylyn!sRexX5;(8Vi7R?!jsq%-HUB+#Sz|7MAGA}AN}DAgq(ne-9lJskD3gj%#nVW@!BLM=a-<$UM5zZ%B=*-yJyLT^;yfht$9YJ)z05{xO(%9>wQ$_Nkr1AT+*sdv6k1GTMur;G<2l}XE0JNkdB6gah0_%|^dB?i%%oLf1i1>I5Ps#XS{dDti{myH+9(PuU>Sf0y}Y5{TUa#<U54#wl{t@gKRt00^C2?#e`~lM;qrdJhkeb9Ar5*7y_6Uq-K!Ccq&RS#Ws8Tch5VGXarZ@@ok{!}f1kVc-N;{~qR~0eMh5M{i4s+t25l8)5epStk_~&J&P8hn&nm_S8&xOk9QJlj0CMg$@to>y?7a~HQ$bQeutn1n&DH+61muAtU}6p29L8en^DIJhKs{E`b3oa+MhkllTSoP$beSYrk%z&OXLjFzAUB5h$f!m2*g*1)&C-%vXsLY?mA4HzAaHrTGq@<EJ=!(j@6+Ogl2-hsU*-fCpj4^=RH?H^g0AIXjHJajWAFON8Bg0SBvU6?gC0b{#`%krkHs^y%8z?6O{%8>4TX&vtv0tJ9q_25Z6FV?`>l%{|JJ^!sT%z^*QX>&a;5q0e^Dh*F2-#`KO<{CyzDeA(_uBog3@%OcZrnqxw>h!fCIhm%h6+Au%P32;$fJPrE2n^iRT3Jj>;&S(FeB7$8wb#whr!7#A3BXL%`?+v-dD_y$X_bslOk<k+a>ozUGFU5WntPv<_d#Mm>j`^+*OI0Y+mmDV4(EHW%e;^f~$hM2qx^@;ausBSJpq>kyLNcU*L?rubQ!=Cypg&nM{6N<Che9%<`2?%Aq-=FR#wF(tg!B^aR%)9*gul;{x}0~PTzYTrjsRr629=Z9!2t6!GP*$CWYR)#~_FM7%dI&wlRDUZ;JY`+7*?LuS(Y-_h2{Os&yvlqA3xOzuLXUub`if5ozrBx8zOCMzfiGR(oBrESSNe@E8IF?=sq1ii0ouTFx1oqGh<~=jvWD59CL6T;Lp(z4P9d!42VI$c|lsREMkL1k3);*AYLo$nO?(h0ZheP{3hXP7v^oY-`IND?z74}8SijhRlEKqBfSwZ<LGfyrybVk?qt~9tgEkSsWN7w5OS&mqR&w7hTtk5J0FlT-vQFWckKrtO&Q&&;f4&f2xo`hhX=f8l#bmShJHTyHRB~%A=^E2{0&P-5&^CQd&BxQn7-X-kRKhOiCEBj?l54@N#cxmpB7cGs@1_OkeRBDLmcnUVc*TQOVMNg8Rbr$yGutVeH-AJ~Xg%6~&0T^YqLjvM@*QsB)s2j!h##`_xR($|yq_1Wi&gg@=pRhcAVH<F!?-G@rW${A6I5>irsKk=>Ca%K+HpVeQS@@_*g9jM7P;VO(J?v|CtRXj!p;THa6b|sf3JL{nNhs)kV_CNY7p={rZ%8k8kadeDX~tBp1{=%u*vq}7ri$xI4RC|zM66wp@MztY8KGIp(w8ak<)J;Z46;<Jv#RQxPIo&2*-SDg$T)~6SRCWpIr<$(ptA_uh25kH0jm4gfjs;HOvP-O5sovtbduE^s_jaa_D4wV+NolQ1-uTrfAg#nZ8$a5j|_$)DGa+%q%V`yx-3W5CBhCaodvFM-kG$(JOOlGPR%!6JHcuN93yF9Di4-&I<;Bca9GXt3vdh8R3>$83!>rK%$B)M6o;k#uzaBK`Tekhk`qMuy77pL=#&6(-QFk7Pe-L}8i(MwSQw(@u;c>?$F0lnw-Sf|mapYvX;^DA0{mR}CsQmnim02|T!F|bPM7d}ue47s$P~TdYLoj~3slRKqdTt~EA1y1j^(<b!y!AS&3S8V-)WS>t~Dd`$A|2bkjb|+2(G92P6oJr6WSQF!P=mSula<)<ES(!H;zK;z?wY&E*-Ke$>AlRk_$$}!ES6eqWRR@ZRY#Jvx9liq$5RqSQF?`ZA44vM3FgzAiUC>uC(2dypWN&NSe%ob1KQEzDi6Y!%-lU6vV8iK(&IsHkCYqmp#>M0j;uInI6N>NY?gloH!Dx?#SBRflq=!p}DFU9h)}6RaujRAq)CZ+@db^gs&+~ck3aHAcPpGAs<a)nfgX+Q0Kq?0gEvTACmM&9nt#62kW>FON~Ge%0k7t3Exz9{GlsQp|pQT{7yCw(UhnoQBu)^nj1kxl~?GHM?0zcpmO2j!`)?uor$&Fk!&~3*$Jd29!pIdA)_<Ntdnk1bsV8{DLR`S27fVPx5~Dj?`)4emBCQgF<nX`ZazlkA%z_TQV;9UZAeygOw<Y+8YZ>7?n`J?F(^DA@|~MukTzeC+B<Yr{opH{{B+h)1Mswo<Rv0G8_J6Hg-se}RYV|BHoiimPV!>n7w5$+fY!fv&au{Be`&;VMuQnG=?TUT<cHX4;nKvFXPCBFKjA?o(duW2mW9;Pw}#rh#Mz77%x8Vco|!m8)(N~7trE7(U*b9$_JTB=u1=2=a7Gx*wt#EG=@(o7h?WRRg&M&fiNkJ!`piSCz}!m(69jm;mTG2HUU?$1v<O2qA1SzX?~icfBU_xna+Ww#X@xc2Y88`9_DjChW2h8f6*8w92PuBjNPpBF+O+jy(b73a@pjd$|MKFFY8>3@*?hyo^f28COS^+j3xvTc2}n1Or#a?WLL<_X98?Q;u`(;&C~yYy7mDhR;&COp2oNzrkKCPON@SE}ZG@~;q2gW7;h?DAUs9@C7pIq`OI_c4?(ayV>@-h8Svhfxg$%@?+WFHV`$Zy1{WqjBeVVf7b%xvAu7V5Mra?h*mD6ihyrMzGS0Qpy5Zk`$GSm&U!A2@`*qh5VV+>4MmCl}^XM*T#n3tUi8#*r$g1=Qa20}x?x`sFIxx(R{uHO|6miDP9a1-eIQqQ2=PBiHD%t4w;7ofSLy61Qso2XzQP@)Ea11>_7z;qsBjBBfRy&9u@<E{)9{dEVrBjW8{N9mjKzJBWi$G7#J88hPo+)M;Xee27*cZN#^xiv3TZ_f`Pc)UDpu8tkZuask@d1ne1oLH-i)YV~|S7|TuAh`_=;wihvB6(#{GVxVK`=sRW)Rh!2J;e7S7LDYP62<Xw6alv#86FHAv_R&d-0Qd*I7@_^cneb>qay8K7;FY-OW1>s!natq!OWau3XU}B%Icg^1iaVzNQBjk(%+XgLQOt%Zy!z%|A!bzEvcQ6c7^SBJ|ey!D5$)_^}Rr;p-Cr5%BHjd4~nzz(qOG5P|%Tg>9Lg&;00giL;o6rfOy)R%FG!f5;REQ#rnu5WG<dFsPtw*N=t*$n`7c%eN$zhbEtozRwXQ@G|6lFE)t#M%$pjN16=G$dHA#eW<hMGIm`ulHcW_9NO<O}@a7V%6gB>#6{IDgD>Tpo>@q7s%9R6bsLpccKxy}Ax<2#l{N6Us90;35f#yrZdVJb4(xYfMa4Y{2E4y3FM&Dm*G8|%~%1tq!%ROy+b-hyhsSW&1O2XR)jS(R{3LJjJRV#xcuxs-3+9Eh;+`Id>)Oz#nx@2IbOj_gnHaYVSB!CvpX7?Lv5cxK*$y3HujUPa9#l++|t(+aWTnOuB%!n>~Sn>gIhFD}OfGXfhuGWZ97ox0Y<tm;tXf$rOjU{-__JP@Ys<smY#fE~}0!?ST*!_?oGe_QcRZBFT%Craiml%SxHc+bD0$-wM6*Fjf&U8+qV|tr=CnOmRm{ahF5n3lcBMG@{Jad~$#H8XIqX4`Kr5}%-i7zr3iGG|hBk)`r<TLt(U@J{-P3nF6A_7?6RE?|9%?ELZ<g&u__g4Q#ILO2i@W|08picDZ8O#h_!aw0^fFqh>3+M9soDx1)T%f(j8z`L;Ck<HEwqZ>h`duG6HUVNoB@W_Ul-7$NBNok3mJr3-mMFz7X4npWm1dN}5FexI9_b43WUnEyDZbZ`DyiSfo~EoSBsoXFvt?*|2fmuGV&xRQyu>z#ufaU&QaVNo&C|Ki6&E|1QVL(Sg6Z&oe*-CZ$Es<?9#8H-x{__MZ?hUG(~l`bNZQ&rS=yJ-GWXOe3p-HK$%eX70AG^9tP62OP`yVHl?0UEbN9#nT>HXmO^^#+Af*gpK!K_CT;nT2@RWoRLLrJ)B|K&Q5ABP7Vh;NQW3YvjYU|As(hnNDAn?dzGK>%}B7IDdoN>v?*+8fj9?7Nx3ATLC`GHYCDx>t2DN9|D-~&@Yr0X3mr$2bvk|yG6gMqh-`(Y=AtnvhT^yfkN{^BFZPCBJXaB^)-@|SPxCNpU08|pI)ra80q>7H{%=DHL2H*b%vOaVdltUB_vJw)22^woSt>9UZ|xby#vF(2;z(MTI6rH8Nv?ip>F5wU?;4mVXdexE#+kji9*=Ch{fe1+4SoOm?o@GOPO{7buZlGmPCXZ>gJC6vVJ7-<mh(oE?k#d<_&&6W@5$s{Hua90zA7+?VEVPLNV4?JT)88E&F^F|nwVR|F|Bd*e{NJP~Ly#jm`v{fGr!&kOI*@!IZPjzW)>zt3}&bhEdpO92Sft@Ne9pZ@!*AMfiaWnlVd7;vNpYxGQVA}LkP1EBUqqQ}U<77G1Scj|leeEWxojmnOJT^iT9;l$l>MgyKuGAr?MJc>biDD;syMCA`z0Dl4;#!=>ySjaHI$Vd_lmKvjIVB=Km&vZB06h2iu#*h|7D7LReTEWu5LdPn?nn==2k+)M{2$cHc%#chJ6s_cxjk6<Hn{wX$!{?>XnHX(;LZufaAa#%0WudK=)f8U0(suoE7an^vRy@{UbIW$0)DyGTMJlz^`3Ore(<O1#7P|?Ak@4VmmpQeO;Yr#WqIw9gQI_^ikj^5$z?(yGOvqdN2XC|65JyHuFRn)h-0#l+?X(HC9yQTBH<7A<BO5b_|hT2n@gB?%DW*V^dy0%s^3FzDOTj(vT(01lXTZywTOu*q96n~Y#6tqtpn_GZSRpMpb;omLbTFn-ne-b&{TQciNIZ0i9}$VASAgEju2dSm5Msk$TSffuJ`*%OIr?$MA(<m%!g{?$gP(E7>Q9$sD^3ygB!vPLZXS9B%r6`C=!ii7^Va{H&L!r0Q$Iru5m5CMf6JX&1<dFYWp)ae(gTIzX}pYxQkhkG~=>eJ$ne+RuV~7AX%rMTrG7++{Q%7q}=~t-G?q9zq`m*IAry5<b;ipNQxz=ptcp#58d#HbQKMQ@Ri+Hh87K*F>JWi2NX6tp4%yrvc~~apX{gpBir>h4hRO>N0xyBmFs@m8920YLU}a?Yi>HrAm>6Ul&yyKH{vC#gEYq-p4S4GW{4nP>#?PQ{b-ZUAsW(V1msu-m^|lPty@PYQB!zL6L+6Z0*DI<6#@bxfPS4L5=)20p~;)z+}`3&wnonr9rUBO5eyZcwLMNA(hf~1Q?j4j_8z!I0o|O4O!RQ9?xl_y<Rm3Y(pYN%40Tr&*`=22UTX#syzpy7$={d%rYIk(k5N_>(PW4HqIcpsYH2kjYBw6wwXRnj2~bevzksD{HQHP3OCuy2Y2#kY<Mgy-X?tl}WNADq#_-*rx2W&!RX=P4N%uT4y-AE%`N~_}#n!__tyr4-Q^V&^TfTNU!!cv$Q!)T_>-g~!%(>6I%8L*m(*u#A=jj$Qme?8Gb<Q)8<}(|W9;rPz6u_c#t}X=@#ab6AtfvJ2657FGW%dCQ#$8M+XRZR}jdDk_Ye5*?2<Q$fr*dAgosg|Yp3f~D;{(OOc13&}>PY2rSjTI{E`Ea;0fHh5s}**=URkcYG?FwmmvsH-RRVH0O<;r2RH-S$0&pNmkn>ST2L#Pbrw#C2jmI$;iImkUJ$XtzLQYNPXj^5L(rQO*`{jq_8SvhM<3XSMkH*-N3F4Qv!4yKGlW%FI4tS#h79p&dKW@c|7mH1xIYR0;2Gr5HH9mm5G+urDufl0iQ2q?{2vmKpIGn=>y-12`^FP96f)h+o<>>Yj7_~!x?Yvizr<c@5_g_e)f}HF>$LBt^u*_q#Z3RzkR_GZM9QO(JPDaq8S;%#oUoyCCA_sNlHn|YYb<lz+vCSUfi5`la&c-R%?%cdDZ1n%f{FL3((qU}Hd-Eut<tnV%cvd{%8=UIh@%rGDo`rIzpJHq|HRU3)AB#{Gkk<QcIKf8=NI%9gpML4ys2>&fesM1>LONQZ;OZN(K^zoh_YFRU4{Q3#AqwM5H}j+PM?>|7Cga2iW6fVafr5%CHMt-)Dc|555x}IHl|UsP+1`~RlWXFD@uuuPSw+5ws72a$fNyaI-kr{$0OwIE>pu<PPY`|xXc63wh$IO-?EaAT?UebKp<yR8gK8{4ZpGz8U^uku4dTx_2L5B#F+AqF1t#nQARdo9o41ebVOsgP*d%&czDNa{UD+<n?J^5MYalk*O!R^6zMBE0q`(b~1tBnqjR~GU_T2bHXgSP(MxA=x>AR(k>fVS&lHzIuPPGJ))f-~voiRp%ot}*jzS-HGFmmLS$3cE2%MmjEjO!lUR6e&qNwo^Y)nRN>k3AAF2En{C*~1_QeAW{Hf7V!NZ7EuWI`WTXGWJE(4aDuPrrpQ@kNo|UQ;0!yQ-Y1IP^H)0rZDo96ZHs$#rdJ{c~y7cNxnY#o)}ISZCDPK_%L~fj#W3P2cQozM#u5MdH|Y}jMCulE~X%TYlA+qAxNZw$soAt6kNyiKy)aQTy7F8hhEAD_#RcCqGx=ZF%Zx|A2xY#AMBMPsK!fWx_s`EwGTI{6Na5$ECVPbF#*AiQq16WLo9#Zi5MqcA)gNC@ms%$eLhPUTJfoy1oLr$bqY{{%!ZPlhmnz#i)I_S#-Wr1_ySw+J(8jbVN#)>1xxcnDhy=$o|6y&VmdfLV-EbFT`a_ogSJEgCt~FU<&Gm#g+8kws7d>3M6tlf+5co%Ui`pv_l6v3?1V)eKK)%bg~|E4ams!eQr<FiE2j0W#ob%>oQjrBM2YlQU>A{_(XZ6}I_t;R+IA`oQxGLt2*Z@#r4AVo=0=BBnFH&%#VmxJfr`mtn$<0sb4Eoq`*%&Z=^e+f^%^(~4t}U@4tZwb`X;=fe<$L}4?zW&8*x+;d;)vjqeyw<^Uq3SmbBpmu4#bED@4p2VLdRcS>_un&3u_@PFa0EEY%ZAAZUC6!pc<ybvKuOLOJGXD+H<$uFNG-+iaA+`we_mwXoC(+csnI$@;3x$obJv0C6e*oc7ew81+-QVJeG06;)Zw%0+xeD^u@lQDnoA0f|AU{)ZZKf&|S#zCcM9s4O1H`=Ie~f8D-W`^<FvwbfZ}CxwO)thU+D!8wBt#`R2!=0Z5;0aA?xBeZ1|Fkwd~DTf69xPNCrh26gn6bjUbV)*!;gmF~l=zQhlTz&C&?9ryQqRuCN)l?j#?XvT~CNnylzWU+el&)+Eo4qynHQ2YNwM@Girm`+u7IgQyn`#=PGh6aSj)VZSs|(<PiXW>XhjH2J72=nElqn@(IHHa12e6}72-PzODJ|KZ20fcN{)qY$W$Y@{Nwy5*s*q1K*QXfU;*R+pVW#fP7cm)wZ>`lRW1@JCcg_eOKJ^y%uH8Ff$rTb0v#;*>1k-mGXY{bYD7haAvqof{*eu!uy^ti(A1t~9k{sboCpj<w*$Grod(`AJh?rPUSnEYB?Lcq9h>ZcBpbkEBNvpc7LF5~&ZW)CJ1d|27lyu!&S>WpWqS@pAn~^jBtS69r2$|SCaj>)J7vJJ^_igP<E~Dv@)Cw3M&7~D>GXlWx>4V1(BBCbl;N{oY!RzGPZej)Uc~mfhqT1hcY_ojZu}$ezJ#>27@TlnpisAz=b=dx2#077DwlDPZSN|@1gj(Fl{IsCae<H1KqmH7*f<(8Nx&oXdi5mrD7mZu>$Vj|suUuJ9<pZMLX8lV-m3PxFi*T(nVb-DQQ1k+>tb+<_k}+$z^~qB`p*DIfm!Mz$>hiPheggyC#IE~vny>M9J;`bs9#Cx8sZl{_0VaX9-NPrw5TG9ezeuJl2XnCvXYgDqgc<a|%0<(Cm-Az1<8a~-W8pKw<ANX*Ldg{pl!jmDQo;%q!O2gy|Lb;*bt2NP0*V8?RuS%agwozcJ~%ni@6b8!l3cSHtMjeza=3<I!DM!7z(pKtR)iz&xjwAtaisaXD+a8kL^8$qd*w^v3+a`Yp@ch&<o#105{Q1lok?Ag(q~FUun`(zu=we`rzoU16Ej~A7ImM`ymBfu#<{J#j$_IxKtj++(&A=li?fl-Ek!*EDJ?wV2ywyLG-R2YE1nbI2c?K2yW%T3l~)x^aL-bWH$33`Nl{D}1TR8lzpC}5D21=?qu{;qaClIto3{0Hv>K#(>w%G-N_45o0;5-H8FvV@>S{j)TZMM+8pAc_5M01$HUWuq<a&r95UAs3NXuesO$87IM?zQz1Q!I%4T&fZCP1W6(pig514GC!XHo6hR?zsbz97!zJeM8ZsRR*yb%mT*Njv*Bv25o7Cx3E~VvCNL>n1Qw74izJShFcp<Zj0x-I;rzRAyu>Q52Mn#Ek0~_}2+$o>2$wgS&4o>^QMN(F1m~bb6voKC^&A9gVY*8@uT$D$pzlZ;7L0<4;NMG94pstVoK~johK1j=*+??Zfj8&?4d&5U|e39sI$_H}HpMW4%rkk&LL&r5-Irazssb`YWUqD;Xu0)scZL)tiowJYNDT4V$tIr$KJ})M@RD(S)TAD^(fQfH+nm)@^jYn~fIG+*psa(;)MSVe0e}7!F)SG^al>MG*Pnv5_wNJDNr6RNnI9B`=eddpt?Io$*P(K$4EPZ}WKQ{QB?Z7%sP(fcR;cIX3M@XPfq}c)v%8x+FSgz9GoDThm-7w8`P!c7%0zH3YPt%Z!)p#hAH}Vv#bl8eteI?o$xHoN03%#NjmGYAgvO(7QJQxU8a9=FLe~`if`0c(bHmZZtzs@^pvvSH>dJ#^_m04#|I`9(*xx2!>fSCs{>xfSW!GXlUZ24=0{P7?l&p;6ky<;Q!#^rOYSL@mJPD)g)Tr-i+yf1j=vOR)J8w-BM*92|Pe14qxMT&fcyFRi``FB4WX&{E8`x>|SeujnG+QUE7|65N8j8e-WZnxe`MNoXjTLY`}DIN>=$K)uQA9T|1+A%c<N^u2rzadbHf*umm3WpKhxr{I>Hm+nxe&7_@mm^Ij1n__|1;Y8*#?ljbzk{Y7=?GjyWSXDIb<f~<0_1cov9`}%j^$wUwV_K*wb>%pZ{(TZyuUgmkS%a;m0SWs%FxYwv?xa1BP#LhuoRnIe2s}x0il~?Ex3evFEstQ_MyB4lObB%}Q5Q=WW`zg<}0}wms%z{y@dCG0d^s%#5FAJC%^;Jav)N$^&pPrmFZ^(S1;>#>ldF_k;XWux2d0Is?c$^*r$l~4kanO9ijMi0*DOkwLaJLN$DKI>CXldEfl$_2xz@&)euS9oSp*87waXb>A89xTXD3uPr#l2IRixGG&zfQnY3Y|3~7$N}k^R`5HEhqvt11ZMrIlCIZK4cM4M&WPPs$+#>{Y1!ZCF@}*7eCG7M@ZC`Yw)g`uouf=yO;(!89ZBJ8H#=wR3bJL#rLns2^Y1N4hu8vQ~~DRVU<sXrG47P$9p(K-XR_oOw8vgdm{=J=kc=@u?xM47?oC<(`R+@11R@}_Bw1u9NOq0G8<iHXph+gEU^Hpv_upafGbK4D26v100Rt*xU+XfL?ohOV5T%h0XhLW0i!r2ti|*XA<|0C&CI9V3O1{56A#YDewb&80*0fCNf@mS0-#lx^3^?lTj*jT7fSLlnxHG-;*)J%VxEyj*c~dSfvg5#11NxiYh*x3fM`^KB0x>T5J4<UXjFJTbVksp(5A1)cJyI3Aa4HzJN8b|@aA%hw@My785!--Xh?ht{aj>3p>G#ve8<HO{R{^J@CQ+l1QEiBmVB|tY+RvxPji1Nwwr6G*g<>|>CK}7fKh@9g`gfjwP1&J^&>2@Sj6`kZ*mEwU4*uw;2F*e3;v5ihL14Cq`gcd%n+l_!Oo*g3Bhe1<Jsj{kOR;V+>kpC*SkPRjk!OnYy%exp~?d>EW#YY8XH;xz=5K(h2dkpCiI-1lo>8Tv?7RnSu|Al=wcm*ekM9n%3Y9PGxz}mt(9&TBGz#-g1(DKQQgxhKiR=nL#R+h<aS3!B!qj7{Efg#Cxk3^IPId(oNwm1gTrhKP7`?ujdvuB4NX1L=KjLO#5bZcXXJV{yy0}S+pHgE+hBE>73$~^BrK~eXRCrVMvsNL1crJ<StAkU5RHv5f()}}gr=QBP#lJZabnjm{@TYzbB!bvCka7I2&GpLlmv=l{s)DHGZ%>+B*ASTcM!;#I*A$>rEQV*z5@(+-Vw?ic!kPrI03k<{cUNuL7Dn+LUS20EZ9Za5DC)<fY2gauYa1Ove3j#URF2?VJz<M;tdCea44`3F2W9_BFvS2<zmv}r3;;39yZQ9K+Xlq#lAW#Z0n&&8q{zG@tX*hF!E95=6Wa#)?zH7RNF;JIIp3EYeX^Vbi4L7kt_b-mk&LJUL`B*#$CeI9$_c}^f<wRH8F&p${{ZKj-br$bEPwi#D5?aa~~54mP$DjLR4sjL>v=jMq<*Wa%`d)+hfFp2&2VoUZhDvh=nyFBPWEFms1w%96iI!a4U>7E<*bysCH0e!EgAv=NdYwo1x`~GRP_XCdAFBS<Ep^c=1p@h|pw6dW9mmtV0peaIX(XSzSVDO_*{NlEs2De27zF3fnOl)L{9Gc<G8XZrZbHP#!e;+k}~g8{|e%q=`W0!tq^>A}DiS{2L3il}nh5j*BZV;vx|}DQ1X>hG`!4(%w{_f`aYf79;r*^qUI}PATeVKfJryR5_**6Kp+GRHkc-*6>W{8F?(s9HKP@#jFyo1cg&wC^-Fuav_~tLOuI6Yls9z%2tLB3C-uh0?9>tXfO#vB_oWq3GY7B5{@3FG?s}V;$lK**Q|yZ&ukQ?Va+=%1;a#WfukeBBJiGsyLfW}cn~J^8>Dg~HXdJbf#h?cd5R?bmhS|ja)t6d2fbX(1M={0!u*^@CpO!JX3|D6a=lqMJz>}deiw<xe8li2qEN#FA5=7uoPBs}uG|n6vm-MN4GF=Z$v1PySWSdzgPeW7|9m?Vi4bPuZXQNph_Du9pMUC4*hz<iDM4|{D7EG7w%HB~L0MeF=S+uKh<fI@i)iXUek=%WjfC|MQeh`JeE2BDgAKiJ$|me(M4vNL30Ex5oy6>KA8~Ll46+=#Z2w0yX8?pe7WVkzw-ApQhYV?Lg@_+S`mrreoCZ!3m7(&FrVl+bjKv%(!y!TOV0J3u*^>vM9;2+!<Z#%yQV4+&p@p*}`yV0<w-6jkJp`>!i6N-OtFG>D1OYRq2{1??h{ACqi)v&#R0B;?iHk+!h!hTuLIWj9Ndy2e1Rwx|p$ZHH1Oeub5{bjC0lU4iNzjFvcHiow=QQ7_Ywm=}1Yyl}p_h%oEtM_5EsBzLX?Cx2rWLPR0CQdAT37&!*?_C9AIGUzhnq{sr&wzcd4BjujOFNexz{Fne(|X1YyQbsYTN{b3$j5@21S3ECYn>V7vrT`gGiTE+bdh=9|5`8$;dNjK8LG^h7oh-s!hv}0TOQZvu7TIh7j|a=4ca1sXH{;x!F5W!9GBzgD3XNTNv2D#)TdbQD_1N(KB-1*;-BilAf^QmKt=J`2zi9((w<heXFuE0z~t=jpv?gb!`KFohpoqfqrAPC=kj8UeY9Bcbq!n2-oc+S010O7wr}M>p0f*SaI-dtnz5DDfnHaf_XsXa<-u?<yB%<hDdpccsC22yq#WFRm~$l)n(UY6hN`CmuD(k{ZXd;ewT&-NDNa5GN^6@qRf3Yj0M@kGK6u{O$l`A#Wue`vaX%f!&^C;=$pq_F65?w+U3@os>pWXLwITm9n~AW+YSq~|1DQws7q79<R^UYZn{UAUNb-hLPBuxX3IfH;h7p+EJ@ADFxb&*G^Ng(_+(y-olm3;$uW2V`gG*HhW!(&mE=t5&aAUG%jSqDe>h|f>trT6nYM{s{+^HPQHrQw5_WF+WHx_15>xN)+z0K_^Vr*zb<>5cJKAX(n{-$RV~GF1XEP+IgbY&fiXC`4VYvz`qnmyNpr&QDTg?Jn{5vN%^G;3<jwP*}F{l-#a3`!U@X|25rGX#|&?ubBuoQi#e$!L3?A#KwkT7sa4rW6lj0p5+aav<%c>-x`F3F}7TRwO>^cgE49$9l&C;l>Y*e~p!I=tI1oNEF2FX4Upu=9=V`qa_bcV`%HCSH>|cp3YcB#T{sKQo6d?KcAM=*5}2oHbZl*SX-f$`iHCmSxvu`I)~9(TXgBGuGeBe^q$RXwn^AfOTnY@8ft6kA-qCfIFksOPds}0pRi;dqnG6tpGs!gizjkET0Rf^Tqyz--#-Tk_m{JT>$N|=!`Ry6RO6rn)cd(rc7<Q=(vwgZtzk}l?LZPbUv8>=RI-X&*KqU610wqPCaWuPVU4e9_wHa>r*Nlj#VJn-kAn=0UFXl3gSD7yv|kbM#!0_mCjt593XJk%Cc9^$tCGBfSm?4p7cKlN%)xMJA82WgDP>`lM;j^p#ky$Q>c7aUQI_PU`lCr|Lj6s&-cphN&xJ$8}Nh2DDn83+Yguc3B03A>J4WX@d)roXpc?s;LO!^Z$_c?dv!g5q281Z@u7b2i|2|fxESN>?IcdFkLN1cX7j?ACS;S^0Pp!y_9?oLWK5UKuW|m|9&l(+sz;Db|1e-}n8f`QZO4Rt_ACB*l~Q4$w9T3N0IzQmg5sywT%u41hMHUsp2<O;Bc6T_UY|oO$3G&yJyjnZM56EZ<Z(Jgnz*Kjg8$wDMLPU*NI~A_04kYU68G4dDckNW%ewijd1oaRtB1QbX=#ynZ~+tV&S-Zb@=||?-2g~jEJX#|))Brivy6`+2QW3S1qGv-e&2fsx@jH1iDsvNd!_Mexwz%WVvuMV5lGi%sPplGO_i=C+Y0UrB{w~1g9&7aK5Fo;XoR#9e14ey-(aR8`y;gr_*<|S7yY?mP5!T9-N|}O*{_7K+!Fi{ad%uz=-=f3Z0p79o!_45P%BToDm??#kR+3ojsWw~sdH-0rSm)K%SJXw`L4dJ_4_v*Odw@bPSM@6_InVY8Vi$Ol6ii{@h{uDaoC$1RH#U;d*gA4ypGoCgl6-LUu&sij;ZgDDI6iO^^u2mp9x5;F4TjWq(sr4rFnW33+JxJ(n#7r(-oTC_FAhGuM%{>L?lM`I#@(teG)oZrmGqb6y@rVI`~(p!E@)V@dHQG;VX`rE))9<nB!w@1m^!<urg{|1^6J`(M!vxAMDtdW6to=#Y3of_70Ys3nTqstNUF0IX+8SWM#G|x4?gIBY65{Oy5`T6gSi;i;pH@R-#EWA??I{tc#{b{Wfdr#qfRAmCjQ%t%6z8zTb}|X0eEWNpYq>9-&?*QELE(k9SDEX&spCerF1(dlQ~5Fp>S+?G2(b{2-sFq|qXzWbh@J$n_cif8xTG6_`^%#^1`vuOk6dK~Hbo39Oei=j(c_uHQ9J`BVk}I+z4apgB9~YTp)x;6~i=NP<tKdA{UT^F#;m7bp_t-y_CX=Joq0!rv(Vbk>r114s9R$gu!GBY?HQwW##-Sv)IH#)tOGvf?^59eDknw5PT#7*4TrrfM(e%t>@`)^&h(HZ}pi0cO_6eGE}Md#TF)v3Rfza~}yX!vbja`qJ!!85UgP_vI27@c@w3sJ4N`{WT0~2ySSAW2XkZi1V;I=m3)8mKuSOcCBYI>KiDeCb&>Q>tFcmo)QZqM|B`aczUQ71bAn_`{z4aR4k<T$#0+bI7YGjLw{HS9`c8k2nZ1;vmoXvP+t?t%)<uG6Lx|D27n$Fh89R0HW|(}w~zrdsou<$pdBZLbJ`8tzVj}mYsW|kFvbdC!HEWvG-o^;FOoGLTm_cxNkxT_A-Y8he%b?JGP)2ZPs58&nhxPla28guPiyVH-j^lFtI=mQ0sePSbAT(}DjmOCb&}ByTJya<eFw9jUKU8mjJDs*C9rmv@cZdzb@@AlNLhdC)0ia1)&db=kUKe@_ud<Zqb7BbQ7!7&IZ~Yh!`2mQ6HS^G61&@A)B#F+E!4a`ujwm{QTGl_e8*(~JHQtz1l;4^sfAe{9?51~SOEX<mWNw0?uBz<dGYZ7nf?)hsx^emN>?=yGaFLfB5drMR<CAjXSVhi4Rcm)tz_)U7H(qQ`xpz51HA*lr6>L?&X}6I-B#%!f8(miET=o)6P@JE4yQod{~nieI+n?rXj#qwzdQ6{8Vc-*JOC_eg3&B(P=?lVy^hhsfAxUqO*oe{e`WcrlVwvS!j%p?jIva3{s+r8%LlGf{KMec0)E!XHQAGd$^XC06zVM~lsr<xJK;Lxi}8%wbR{8rl8OIGD+UaQWDWa-;cfj)$VQxQ3KXX|R_?|+{Pz*N*K0RSRiO$pyYX-WM95Fg6@CweiAjxa*pQ@VU)ULQG1&-@^I_r#m^lPm!OIXJF{U)dV-~`h++W*53IPaY;2@VzTV2B9O5@W9kwSI$^TvB?qZM``alSk8tQdo2dUH4`F=0R=Oy_;i(gd!$nME%!N#^~SE*+n~UUbl8cTzLA6z`z8S$;VMZ4{z5_O#501fAqORFSxd%l{WHPVbk!i@YD0m&*@`5dGV@Mjo?TAF@Oer>YhMiMO90ZX<7<Pq*?m${<^O1;VjIzcod%@S~2#q|aTd8Pu6$!u3Fh2hy<^vqfPKy5LSheI(Z5pYm%I1Ty^^u>b(Bc;;K%NEE@lrvLQ<{ouF6YE0++|MYllaIET?9f3-N<xJb*Y3}tw%+KhjCYF(-r+1KfFwIVLf3WQWyvKL%gqeJ8py$mH^4%R&f;&zFhB_33CWHHU5QbRnshJ@NQaajtW|m1t$<F5aLpr-tR=)+W8hQe-upPiEiWf9^Ffs3&Ri<i;k8(;N`cIfJA?i<9(aR5(3=NgaBkbJ&MwpvC1*n;5{Bq?8t3(xr_DkjS%XebV!XF=%K%i@6>9cK_<_qkHpz>|`LZWg#Dm2Hsv;t$cqC~sZ<s@*ggbC+*XoL&XB4@jzD8xm7b;lmRYHu^)xwMsCV6qK-nrttjxw&!lQKU9O@JudBS8;QAYvTNcrAYf133iP{-6Ze8xkW1|TsE^WR$bL3S8XGHt{+o{KnB!t;nEPR5_;(4ZJXCOKr*rQdE3D!*m%OnEt8tk_H<lw1{TN6aMQW8IO}70JT2Y9SC?m(=q9E#6Hdee2s(h(Fl;@`;_IeU>rv$H62MoTKgHu|DNzvE{2&qRJjr6ypSYKqOwlytr1OKUY@%E82S8Pj2`n#>q*z@5ipujey16W*W!=shYtab8YlYuT4cdnlAS~;@Sw#L=XA$W#s2LSLF_<0G5cPx@PM2%GbJ1xtG77YzFTjepEQb848>4@=H1pLbQ5H5NAmL9`Y1JS)6=K&y(@UA4;WoMOF1k`^=vx;Pf2!pzb7qoV+add%HJ7a%rt~jtfX_sFx%~KCwT!l3352T`jL7YyQiO%K%u-2vViU7la@B!`5WnHH&;D>Z_5=K7m*JT50I0N{A?MrM*)VE|h^771D^Zu{sa=31a&ZYYB_4OlXIyf(CnlDF9j7p-su75On2i{-n_853xShy-(tau}QJx4qy(bauiv~ioZXR`T@uL50r-exgGH?!E`h`*L#zYT2U&a7cghh3|NSp!U9%BGXubxx}cBmA!^mK&W5xK&|UZhyfLl4un*89c1Sj-OzX}#w?`<H&{jVWszLph|R^C^p?@`1bOPLvI}#HRjNo8A6S#rk(_Vy?5Z-~4<}w(=&;mH^n`#puo~h!a^cu)q3EBVoZz9_>n@GMid#&yz3q>r_obi3a?xF@*QBzRP!)sWasvtIW*MMQ~>NI2{xhy=jY_!DLmGdC-J!tR$UdvW^V5hGsM`$88m=sJ&XG_np~?3ScK75X=P7=CmWocnpxiYUgPQp$|g?%qYTkr;J=bvqVjxSq);~F;e_=O-lPT2y!!`Yi7{^i7zb%U{m?p6daUgfLJ1^FcDGUaX`JIR6u$lSW75D;qsFm^1>iATQXqQn~1JU>9?Vzo2|W559FX3!mZm`4wWxd?+{a9#Y(NgAf=VOTgeaL9I*FCztvZ}n@)xQs+y(0q5QS~@ty?v)Mfd)M<FoY3r^gp=C6fQ;q0soRl!?Nb2o2i72y2G=bd35k>RA0PTZbk<>KtEY5oD8lqjQZzn;miY$kM1`mT5YfQZH2YZjJoXl`QT`uOe-3|In#4m<Mf_44lTFDu?mN+ABmkU2OM9J50nvu5eustOOz2Ja7JBbLobo8rj{$548C`~F}1fCF~xW&BScx$jm|A~|9xyOdC_w4!q!Guk&k^VNw$9{x^KqU`&%WZrRIEdT1Yar8Q-m8)x^7^GtRI3%Fn;VS}8Yy$8j8o1TbKha=i5q1q;oPOk}6vfRMI{0yzHvR3dHT?Fj5go=DLS!S<RB6N~Bi=SoO7lzYkD&P3hoUgPevYN1=`MN%E3p{wT)NMWAGH|ISJdXLKFF&81ox;a&D;;-Uk(pZu5MDFW*O+0mxkWoXVM8LhVe&lWL^1_#Il*DqA3LO7eSE3aIjFU@KNHDKMsIC5g^kIaudOn4nI~aq@@Pp-mJKh{r_R(og#Eb){>|8cN0?qsbnp&ysK<3Szc9csf{eSkA8#0z*6dafNN<4z(%F#HION4j;Ptq#H|_Q5X+frCScfR^!s*!bi8B&<DUGKF<{8DzyvB0>bJOe9L&N$p#G)(FKlvm$YBV)tr}t+v6+R!M2`$4gRuODVHBaY05^bNJ?A)?`{od7_LNIbJoOd#QNLxNZl^N@1q$Y;KoeJfnioZCJu`g0@kRVbz%l{IRp1#xL@=Yv1r4fvO^D0Ke==xzxrGz9bnco{lT$;b1d{UB61g3~G=oiOx{0JufWssOZ%&xw($VD*YR{<_l=0e5!eAZX^mqeGK<zg+;AoE9@HE2=Ga^`l4t?_HzWRj~r@oQt>RwAQ<h1+kPi7AhxoM}AiSAA!+Q<lCj4^uT!vT>4Rs%l+YDEZqMAQ<bpuaJy;*Mc-c82<C$S##7CG(mL7^C0~#RLP23C(D+F*k}sSbME1&23`(Pz#!DbdqK4=G`c|8rUOfGLe};&`lY|l@}XpCwra7{e=qJyf9O4Q`L?uLgRpZFF+tjufQ+Vum~JdUG_xn>QB`K#-j}cN}xnj%7&SgeN+qRjcRW%GWXzPAO21<NDSAcK;}icjeJIU4hac)Zry9I>xvxnsN5HHU0h8VK(E1&kHl=rwAxRG_!c7QNH?=DW&yO+^8ww=kB{qW8J;MT7hN}mjpNWYOMaIQdv~(?uU|&EZ>0eV8kAy!Ip2oI%yHe@225XENuu!Y*o{4M<R+^-Tz!2UMc$zEuNxrpwg=C3EEgZfR_};0v#ta=AYh<qAq9lY$wXCip+UexS;&P&C1EtCS}41)fTCsZ1q-BkaZyc+dC{8JtV=ndI^Y0_(j2hhfK}$vSWron^K^J2p|c)}Mn+<CE+Zor5fMw0rmIyh6bGeZp*AQLOJY(Nbg@_-j&fLZMs#C}RJxVNLS{!aDxtF>(8xoCB`|TW1f&Ew91dqDFjavwF|RNyaWWdm(`gopgaiX7@c~b!lOf4i7^`?P6i-Jf9#5x3l8NT#;=*HL(b2i_=%%9^l1u`Hja({;#AQgVkH=%7n3d7%x}*UvE-WnO!leRX`Y5I@*99@<Q0=H?B{01XC|n0H6qDZSvY-Wu329b5c%T^>GQyu0%%nV2NDmqJoFb!ODJrT&6$cAY7ML^QP?Q5P1~Dl_WI_N?Ot49V0i;N!sTPzBMw^$@jrK_E2JPNT3EMH;%Cqmw7vW3x3Pn1%Pp<nH<Gc6&&OI6XJ)~4(bkI2$*>$s9O6B!BZ(N3uotM(EzyR%lKI%aMX#z#IW}u=41NCheE+|c8F(DBMkpdT0!i=z!QqV9RlO1vJJfsM%_+&65{0HK_VarBTD2QH0_#nrX&OrzP93W5-;b5X7KF61H5HV5lxkM|%wrsOo)Dn3!6BHCMwr;Z%;CW;Aa`2$ZFld;Na1imJ8VNMiwIu^u`2f}l<>4VUW@GVr(mn3W-TvK=FQb2K_y4@FWBkV)W7G(F<%7=8>yX*KLCMm0AO1TjW9-PxuzwxGh3*}{i`);&*eo@2jFG*W-7S=lm!0M7_P6ZH?L10;cPyd9w(s3<{C3d0U;cdKU;1|MvUKb3_4#rJs)PTm{J5nzzjcn=pY^kq5<a>AVng2tx%pi`_ucSSD?d6*lJ_F~9mb6k%I58b`@hP%5H6kLw%fE-8x!@BYWlLRJA+-Vw~Nw244E`9rb-qO1{iMtx6MA4mNZzHQwFi6HYAPnC!176xbOM5``OEOfM{rK(#*c!k=;MPhSHlKd#iD~$@sj#-O=NAl<w}|EsL<_^PUPY`D90s|ApQ3<3@fR6~fMot`h~$P1Je&>zxnVMrIvfj8UI-PMykz4Z4_}=bu<|WBeS)|L2^Y;d>1(Pa)Is>i2pb!q{{whf11emK?s*q7F8u7{5_6f?$|CM8lK3?$Y%;+xU82POhxOqa6h-_-OBl+_U4O>}A~U^tFYRBVm6U9$n`=T}Q*?J=a<F9w~|SdsP=bUyn-n6fzT&uj%eG``Bz^ZD#ScN`gKgQ$NZvLiunD9{tcc*@T5`q?RP9B~WIFZe{}0NOx(Q&}U8-(%7db)M07ofm$xD_;vf>JVLk8?WPUZj`Nr^QbXj-;=jmHLT>Bwm-nH;fi1K2=wN$qN68q<B!uy`j|n4cfM|$@hjws|4h<5|#g}j21AK4~81@u4Cf=TH6IWuDIde1k>@F9&j13_^zQ<R|A>9`??BC{oU>PIi(C5bwQVsmfOwx;CdGNXIxXVmBZk0MVv65USMr8MGGri$TL_k37Z?A+h`a^d=N38UPaMGd=I+u<{j7>l+1k+t(zilaQ%fb2oH3-NA(a_Kbia=6`Ih~Njpl<s&CBZQC4s7eHl_-xVF3AN|qK=MF!qkm=HCua1`rvW$wjm|TE-L~8hKB$uRWO(#90nB(B8&?|=9(uB(51RykLse32TM<zXp%mbc<AQ8K$+O&mTCwyVS|WmnUx`EHFE3d4YK#E^1+sJm#Vr=h6x2UB@Br~w*~zKBNB6NCxeK{6cL$3W{3iVkipqZcU8+s8>><X%to5i!l4PdsA)L@7_<z@RT32WH-*iZ8LFW!EG#~%L0vSe%Tx_r;7TTBi7pyf6s($P8V!m*CLakD)oD>6KtnLKL4`tDJfZ~dx~C=j=*KyTB0(omA}X}vViOJusBkQnW+qoDif|y32Dw<Tkjc!BKItS&iL|jcDy>9CUaj6%FofSW{21*4%AJ=d>UpBzZp*0ydl&ivKS06<SchWH*`PjKqAkODPU+#oP)HLBX>POvMR~jwrDY^!Oz5+j6bL9B5?Ii&AVMmd_tF}rHI+7(__SR$T@$xnP*pK%!wjD5+GuBz>(}+Tv0eQynXxDJ-6q9}lmj^&#{MtVDF>=p<8Yv*SbPTA7#KE6AC^nuOYx59ggWM_-kjjyv{0=Nm<@yo=k%D<W80ZZ9K77#<l7$jWWgTB*CvWhQIaN1#l&=?yfFr=JeP~hz$}TXEM^UcG?`{ZHJVT~IUq(wWgwMCguU%b0cv9II_BjNN>t<%Gg&THpjZafGNg=51C0ff#{$NBs-{RK3q!g$Z)CR=Q+AbB-mr-)X?m|EZ>}t*0ce<Jr-uPM7d#+LSRJ+d!1AD~CEA*GC1EfR92oL5JAbP@C=5kiKBlFi9v&Kzjt7@arQfIpi)b>9vWRK7#b$)2VP}`#uUg(`UdMXnb9|0+Cma52jNP%hdpqcwIr>Hjqx7gS!q&bFn<3-pr&6|Djei@Wp-g_e*qDZ{wBvq|9hP?^{-u0zzq`e6m2UUTjq$yQ&Mbf5JC^;C`#Jo`&+qRge6sCwJPHz(z3&I;)SW%Pe)kAtg#5ko!FC+EV{iP&p5w?i`uH*Qk06xppt6SBw%Vvx{EOxJi~G<e<nO4@2z@&nE2I35@;!8L2c<h+fA5&Ri*MZ}6r*g>+p=dN-OEt6Txz>b7D|4b7A`+#k*G&K*c6SXvXr{AGGr(r0r3yId&&LV&)fAs2fb#Hn<NrO=OkR$sOw^}7{|viJHr2O*&C&^bnj;fA>96#&RO>M``EH2l-$g6W9qjX_c`V-9r{X-kC~gFS^a~;kj{7l0qOUT@E<yMUVr>tAtO=kZu)k->#Okk>dJ6m<ZV6^c-d^RuWbShgsPbti+uOiaeK?KU#t4LNxp!{#Op*RsE~mQ<3=Rp`nSzpJNDk#j?B9;UX|Po^y_Y3y}rJ^${r$`wL)ZWzKy$4P}2ayjp0HHw!9Ca><$>{^1xJXRVm8pR85gfW}<kiDBVgcW*|+T%cM!FXl2qGWn*%*ZA5I6nA_+WtO>zlP0du?<e<r66{l$%bECqR?QWZ!Sz$h_6DWc{s)3w~I5VoOG7e`MLaYr3hvw4Z+%8xyYE5V9S}afp0UH4<YjM_Gi#nZask5Tb?&YGp8l8^fD03sH;1jtSp=n4Ple@GHXhZry6aDDq^MJ7+kgO^4QRy=^W@T<LrWAk$MVRdIdn-4-W$aQzrKhuIlSDSIh5#N{Y({9-oE1ugpwT>j4qN5eSJTch#LvEunJw715w_OtqrMP&h=6E2xRKvIp3f0Nj()chD++*7noNSGk%2TbBtip%T;w1o|G`gu{m{9u^2Y9uGWO%xvt5jR*8Mv3t7=J$kv%7UOE7o8cGn39AU2t7B8^7#A5o>%opbX0Co0kLHAHkbu*1Y9JM`$2h}Vbcpu~sAguSJh#2CLP3AAg>y@r0^49r9ah{tb`57q`I(hIXF7?^9awt#6sMjludBu(Q|F)KJ%b-+XN*kndF8l46WOvZ90*la%W9pp#&@b*18yodI62lwKG?GO*{<4^bV7rz@C8Xh#F{mB>~B0@yzkO6Hl3wkMtVK$IvXu?vEH7$0rG(aF?A4`c!n~Oy&Rwk2afWU~zh*W7Vl&NErXrh{-7!H_ap|fCt)<FjdgbbT75V56Hp@xybAk7Td6a+==07IydiJ};0rlr|b_AxMbeh=k#H;T!3jL2<)HA8TFLyR&)dgz99k(YW-Voj^y@#>wFDm|8(j3tIj0}+HFmCU_Ln8Zs}rZh1sPs6bE!kUPhtdb--t*T=2JWs@xXHw>_fvR4xuo#PAHT303)mC6+JP2Tt8%6RM3L8)E&nwQwJ%K1N#bHo-z^OP>Bol14DjB9amG(Zyt{&E~eUog}OER_h)Nz;1n*1m00p;=ucI$T)iDDAlibW3QOq_2kN&h4j$O8#OxgO`@#mUiRC<arePJv1R5gid3nU+hMBUg2yG?k^&{C-i+HM`u{Cb!sXJrC-j48>D5Ee}Oej$}O-9%wrj9mt}#qps3IC>R(R5<86TZR2kLk@Y?K9Kz@y7$O@68EntBepheYjhQ#z?tqj{IwaLJbRdD?A;3#W4+tI@1@t2_5ZbV=ztVkcbKG4LSGgvT`)CP+m`V-_1i;$<m_1yVVgaY8sFZd(Mw<Zu008qq0303@2}A;UKpuy2I{9>>%8^M<WYjP<8d5PO#Edn_7=p+E3=9ke2?78BwQvlRTO96jsMwXA))l-iSw)r9Y^+ehau+MpG$j^;Ved`h$Z+i_c(UvqLGVL1KjF`i->^8HtEXEGuz;}F^FZp7#1D!wad?+&<Ni&2wb6L8GzDT{vFQJ*T#<^#m8|7t6p>jZf#P>|blod~J><NAE2r1F^+)ahhohP{GMw&7(jnWVuY7Q-Kj1ciZHc!9A;0EO_L#6vXvpHkRb9&DxcFqHLy+Gy4%)-HDX{kP$^AZ`Hn~23U5~n06@xXm9e0;LGr?Va<1pNWVF1WJLg6nDY&4-`hZpOv^fPFD^588wUg}vn`no%TKs-lzDJEwEqPO;!)~=~x{>6ajr1Xz-N9&(s-37?&FcVL9GAt#8SZ*|p+ktzZxb>iI2r2xm#g4_*XyY_f#4-&xjQVAH4YjU6^vP{aH53Bmu0Jp^k~0Muet?rSdy>|}B<@+;YT8H-?|KXVt%QHFBnL|FQ&!2EsbZHP>CR;b!cl?wkaSH)>ClOH<S%&KL`w%ONQ|jZT9Qu#{KvpIf74kHAD_^c%3<)U>OTJBt>Gm|uE(K`>qKIMJ!S-+c@J&l*=&RFy5w#Yb<u&^^|+)vt8?_C&|2Q3{G#F#Cgsh+IAs<P-Lf2uB4jf#2#Dy6T|I->a{x9A>r0BRLQsib)?O_Nn%{ANvQG7i0=^+D0yZs}BDR--kEzb^N`QyO;s+F)WYA?Pc|gH-eYpfD1+L~`C@qTl&fP&J1|2gq^LriU7cS>$Efp=D3Eh%=p%rN^5P!g=Id79WW|yB7)Nm)+GN%RsrUZh5R?u1A6BU5z@MuMYM_ei`bU;g#h|fklmER&pHT(f?<zsF){0s0rn!o`StHfT6<l-)Uz4*5{2~pVnV}*9srPAUZ<SVsydH$F$OqRauL7|jKQvdG71B2qEVtt?aMRraR`p-5ybE%N-^KYZJPyEi}Qd2RC%|G_rY}69EP!(FeBmB!SPa;DjW{a(utjCgDUpwc^Hon>`C+YSeu4P-J?WKsKYI6+>@zfgEQ(8a}!!~+q$tq^MR|HaMG$u5O@(r)|wx&H0bQI3{bM7VB4d6F|8zcvKM~v^?W$QhK(i}!dv#2S~;yqwnL{_>FlKlM@uzsH*Tk0x7hj~#M^9rskvX=eGBwb|Ny#~Rz4)V&l<Wk3&8h<fNxfd8>pRrEZHT^w>afS-z-osQhxFjh4ZSl3j_5-WA6BNNT;VRs*dWNG)tw$o>V77X?OARnKhwTlk?GS5k&sA5!D?q7sKB|aorsr*OO(!N#tw+LlArf}#f(yi9CL2xB5LX+MMoGAx%@uRkatb*nl9mi~(0->7sjie079bpHzqh!bWhp{5j?i^8ccvuM^M9#41m|RHwDvKPGmyF(gq?%;j`e^+6G1^saofi@!N2Qfm0F{(6+fzF`D;@{WwKMhS-N)|C2KORTo4b)t2JPGF#|v3GP}}5uN?S>`Y#n)i;eLLJBe}=8{~C)V<b;&RgkA;mNJ+bPEj8vm*2w(De8<8{_s5GB_o}`Qm9Cgn|j)%%h<RgF6P)JKY5??G0Iq>t+|y#FyVsYxNT}lCv#rP-}W@O)Y7Vs0v?C3kkA{m1zu02n<VTbLg@IcRRS=b(AoEcn=AU}_Zi$r!R_~pc_ijCU8Phg=><+V;3nj8fIK!L6F?1`GLYc<TUN0<9;>17wzC^K<|*WGrDgKl4H9r^=bgf%&M~xzC)}g1K8rXo=fqQFUa#J<3c+h}UDrC+5-~nGFatMeJ`Dvy(O+fc(YY1`%qqcH#W@#kaF0Z)WQh=nfKW_;+zs!-f=YeshbMKats7mgw1s9h2^poua6u|<?$PXB(7C4vRD^V<AuEEO?3LjG^ntc=MIRlw*x8mHjAz?7(;Ar7XY^X0rcb6zoJG%FV-D8TEzD*w7HTwC$$-n<Qn*e(N)vEB;XP`Ezf)4|4xrU0#`SHE$(@yzG?KFNvI2r(sK$6PWLMaEuW3<XSfwtrR8O_Zdk@*i6u@~J7{SNg+L+#`TRCYDm6)HU7T`*Voep_pPOz|9CvyhB_C2Ir>YhZ`6Uf0nYTIh}rc-bxikygNeVl~DN2e)-r){=o^7+M~z6!OL;pyY9WL8rAZBWRd#)uA|iX~6NZoBw)MOZXFsO1=bb<#K(6{3UsW`NyCpckCGFg~fk)@AwTV^+*p@w3V4FFt#NkB)WgdArERmdiFlh+9x1Sh>L0Pl-ZoZTkvs4XYH(QzttfO64QNjL7*ZOJm&1vWm-HS(zsGo9>egkc*&5?S@QPI$Ey@ZDr=#ttJr$`Q_>*$!VJT6WW7Du%8lO2kP#@P8UPnWhaq}FU^uW=Cr#_zpWhFWb~Wa#a9CeMhD+Om+z=`Dnz?A=egZww^x^*$@HHXT<<4@*TuIIo+}d~-hLZd=29Osyd{R9gi`#iEq?bBm1SAN6WaysUF)@_4Xv!M_*MzSQvc96{I5I2f6AcUS7E!=jYm(?Ro;ptZ3i2G`m^_}L2B))Sw30Yihn<7=}*Zvg*tuPn09yGNiv}T{#LFvx(XuK&wa>QkfP?vm5e>Px4951>nvlbJyM%{<y6|VU1OxEU{nP|Yaw)z9fB^xJkSc&PN=|m#I26GWF3`N$e~g<{5qmg46f5fbRZu`>Q6tSLuX@!^X&Q>6?ZNiB1sXaDEF@<E15YYuV>1CG;_*GTzfk+*Y=zjh)9~~u4d_Y&<+>9DBv!UNO1|c(?rsOg*wSg#j~#nA_O%=&~#ZL0LPPYs!G|}uqLIsxNyL}6VlMFLe3vP9XGzx<3X|LKnf3zho{@gN-UWo9gWJIr12It<AHZZPV+cyL|XQEav{c;cfZOI;!zgExfP8{x|j&^<5reFxt(U(z-Y8P?80r{a~8{feMx?2=)2}+4}Awue*TnFn^TqtG0FD=cxp<0@i}Ppd_G^eOZg@ci+XPquNUT-0lMGUy(7b^O4wKOy7w*+^e|c82QeMErqrSBN`llKKUvkUdB?D>qe*5roG*jhy)YY^f+nVgYZ~8fNgPoYiq}e5Pn2}>jYR(fxH7?_mU)E4U+?+NOBJ=XxK`Y9hcA^~9{OcP*vkA*%wmbx;o6zYs=DQp1cUPDmH<L;^4c-?KS{xyulG*;C!1HJp1XLkokzoWn_&Iw2jjr4ko}YX^FVSco1oAxS%^+paq%bjbt1K*VNu;>7qKoA#p48J`MWodtaUbHj$F-qF19P^IN3{0ZUZ;|452sM)nm*8`v0lhG{QFa0J;xZNnQThDpUqtlYdYC+aw1u2k=Cj2ym|t@y?s@2vvf!k=l`$$AHxWezkQ%>TQ9YIT{(OC;=4gR$#WirJDT?B4Z8G@%Dm1XY#Tuafz$g_Mo3dnl9QS-3YLyEQy$9Ggy%VT70JH{`_dRooad@H&#>xkKdK9E(5cmTO)yp=^}M{b&j`<)qyuTKSo47PDg8XL%-DVt9%ccopqtu1RPt1>KO|ALzQS-gafPOQ|ic7Q*=@+TJ*1a6cFTT)Bt!#rWR>2C$Dxvko5)H1%C1u5{Ln-2C4HSg&)X$at5;arYFUlCTt$;*(eW?If`a@Qt+ql;b=q1iS$@Gxg^AjX|qTxKA<{U%g>J<%+EsNlAn;54wWIAy>YsHwfzRf)#DT1M%I&WYXYl=ph#MAP<cJ4n<tkTr4_|Zpp6Zy6sKRJlz5d;VGh6mC{6QF+#e#I;OzN1b?XU`+ig96^9d66r&5~N^2+!u2cA{n#95k`)m~lIm8b-uWqn!DO<YKOgMnHSC$s~!^%Kfp9TH~Q$&`<4<N2?qa^`@*`k_GEdn^~(#89ydBLf`uYZh`ZuYK<v)dLdqG9{Fd9LIILOuiS3?`2)d>ww21WN-NYC`FLSD}z(QfFz);l$?I`=rvqPa!Jzp^DHiQMw243I+Q5Mr5glRXfKMs>;v?^Z>4jAL|G(|6<q>?U#`7^jS-Y;>{Voo`Q$=N#4~KxZJJNMAk7?f4K(*}9shhILW|MmS5O)aP$f(35~Y^<XJA)DMJG-2$+PKHtW}$BryDvV#z9QdLJ4~*UCcFdnBgEeaIy*=;b`voWKG1a-Op*fcug<5#ho?b5J!Wf9M*ZfO^$b<CW5Soz^EzirBl`LN$7U#OipByTp!?RqMB9^F%h#Ex0)uMt`)}dq~K-kmRuWrj$5u-ELN_9K`W%H0IE^CqU3&Dq$fImirGtvz~(fiMee&`uJ$5JNRdy}MoAma6J?JF>w#utrPvFnR9tG%!Bd~PTEdHHvRQaU&Ia3zCMGuykx_D@CYM|?L5;01g2X*2dDF`5so;g5Rklm_yxV(!={bd9o25BQXrkEVgi6hfN+pHKmeb45;GvL8t&8ODU}QaQuxzj(KVA>Gx3tKB*<1sY)OkKJ=TmRs2<JIZ=Bpr_QHEww3kA?O)mi$VH3ZN51^e({O*?`yflZ&IW$LN-I9MI-y9tLYdDe)-f3tD#9Y&5AO4fNZ?Ql8!khWvRBwVuccIb(TNXldesIf~EvOfLzks^v*l`8uz6Cs?fXug2OZIIvpBD@K$2Y^2i)3W;~Z15G<V*^Bvi3A?HPy|TJ=>Jk87Z44q12+?ZD`BnPxQ6ffW(-0+DOyTt#4=6^x8t(uH^j6N!<LbYVdVm{jbRM^?bfhEX`Ny{{Yb%6YR4La)dkDcPK?=cThNpL_0;dRObYhdbFY8`x#(XKIJ;>pi4wE323@7VGaC6ZQDzs29ZC}sfzSd=h+8?6A`lo+ToVzK==EM5d~?PX*g*nP+Pr|E-eP*oM?iQ2=H~U10X!u=V!`Kt9OiC9<%I#u0ZbV4{}K<r=;)o~<OHE_;<~m@z+ic1Ix=l3hnazRZT5!j+V~O&+qy}v+_pMzypIqvj48S0@u=m5X^NF?YbrYnQj%55o>k(*Lqb7@^eadA=TCm^d94uA)a0RCm&m5S@JY?9t5)*^h+2Gc)IJk8bZl>JKu_CE-fVm$?nOCA(AcvIQBBmUc%ngXxD}+UxfPH7Z>wo$cE?CYiac7IJq2XTZ>n-5y#mCqWnHfX;j3^(Rq4Sj+*P9Aw(HK+mn{UW#+1SO4XH)4U#NX;WStUKz=Zd?{8z4}AZ+L7qh8*v5kr;{$Dq*HF;@FpR(sT!+BOC>r=0d^QC!h5C4!BG^{EoZB}w;n5*qvJ0kH%@!sJc47+<{@<A|(;sgM{&eMpx9KKatick*qk6WKDDXH!XNn1iyf3ezfsCJ}jankJR<6e5=Ojage_7n+(cq&yihm@gWBC9{`8;nQ9+VS0NFrZ;`Dj1UVMs1hbhm_++6fLJ7?IKTRA;Y|?i<9@u(s{>%sPg6RpIn?+5-qV*yjHxNCEHa37w<Qu_ALcwj@n_aS5(=UDZt;X-%fg?aaaWe%U`JC_S%jTpo3-cHim~J?^=u9T{xJ~vyEUZsv35AyAT^HpTZGF^vzr>4;on+hWrTWNjI|F8$i?cJsko0Bg=CDU3|{2JV6Q>ZODD4u7Y2>(AQ;vcMNMHhAW6kJ%1B~E^StE!L&03(wU*4p2!yMkVVj_06RM6HzfOE*?j}aIoWs7zqf1(iojAbUR+R*n4vmO6R23Y7`n3i>RCE>-@e~Bg?ev~y+FEqciOocn+ByVFt^`pGv~-?aA_Bk=bc&0vasITHX6Ucx5pzIZz6;uNUshZc0QH3NL@{Oi;s=&<wCuV>DUGci83D6NUJygIQ{nEP#%}=2_{6RFdP5=XSo&b82^|&~5oNQn;FuWtr#Qt#18;pn{EfL>IAn-9eYT44%I1muvneg7TC{%MDyK?>;?(gc?d6n|GAE@BS?KfB%NMG+iy_s@&|5WXXG$h9H1aT}t2-P>Utq+WgVJlnaP;$zs+s?-lu{tHOT#J7tDi!POZYAfY{A@O)ZR35-;y^H;Tzr|*^@nvZvWmM0Sn;9>&RkMH4sVD+}3G+Msx9?xVR;ZK`S?a?~8ZmjB1aF1MMwENAM;m@@BaE)CjCZfW}4mE+r<_FEwCA?J}KTBBAiigbp2W+M=XN8e04nDaZW38Y74xdq{d!HP*z<M*y`Ma&~fqhJL`vW$ctvU{6&(7jOQ<Y|)G4hP2Gw?}dAxaYC`28Wp&hRopS(NHjYV1X}^b-`6N#hxgO<25|W9$pE!CJ&zLqdBw#yiJjkUFPn3X333;KN?Pk#Q+c(oo>i)qe04o<px-%h_^MD##-u$Uac;GW!dvpFTyRv<=rRHSp|v|wNq&-|%2^P=um-;I012NtcP#rYEd10UZRi{NJNE5i2y-rByqk%(ic#05;!kGVOw1V$prPm^wqX(6*|rZ+-T+>WKrg>N`@BQ^wk&9UssZo|0Y1$}4|jQXMuGw5=Znu1^CO{M_J8@e98w4LzxXedrp=OXo_L5-?nuo1D|F+L)#8{%yrx<*Cb*y)ZJ)X8(bIz^m%+DLZ882WNlBGOC?6{Yci^T%=b=3Sx7`@eSVff*#<jLt75KB&!nHpdqquum`jK;bU;mz`eag@-`eiBahCA-nD}`g;YEzCL6ZS~X4N~)_e1<l8X_&`_YF^pG<(uS~`pSq_xQNrq1}HickKN8a6IKePk@Ex>ccIYjx9!2&R>M)qmX#sjIlyX23@T_8|19hRRoBxoyc#U`O5!#MuGZ-q{&3Exb#MFF#6H>%m}!&CeA&lQh+K>@$#bVGS-(!|7rKNOLaC$%sX#XaQd^iFxnZOI)PgJJ8>|e}uEk(-tiI>GN^L6DO8nPAH5=HHRGt_58@E^ixh3WVdHlOi&EqMxH$QX3E8LHiu6^40y4S@vAjZnWRQf_%1eZP%3l$=M_m54C0f9i+?_5DsjX}G3Ld6&uK^7~VFG{a7mc4CEdAIP|O*1i{)q@;Nl5@(ypLN5#R%OfD|5&IiCw=ilf!1m+)tbl2r%eU_@RCL0lf{aUL1>9bRJhqw@J$0sJ$g)?cs?k+NF-qLZ+<~zMzRA^1yjUeF9Q`Pr)fD|hLs9$Y%Z3P`o)l&Tc?%JFZV9OymDTbwXD!5l8I;xa1d>kOF+}$02B_C6hUEqZG@QM_efSCgJBq9?|X7FI?5-dU1~)i-J>L(%kgn(kYMQmmW(;HC|aJ6F{()L#%0&;Qne%>a2(g-Vy%=rym<W{fwHJOBhb%`fq4=st0tt0{L_v3pqoyQzzQ_A;2*41HZnL)GV|h*(GITU>7jmAwMNoinE~&&$hFXTO&T&YPo^)*iu#W_EnywYvP6B--O$V6rhX58!s+`G<3b!Z#*+OA;5m2~4fasL;x&Tb4iGyFEpesXONLc?mpAwX8Wd(qn_+*cWMFaa$EZ~gyg38Z)c(STEn*mrW-7llWl=@oVp$iXt|B!OOa_;#WFI1mibTi{yC;xzu`IWi$XES*)lG07s%sVzOW;KYcGHXk>l&qiU6)|BG=LRU7?>4wyk^_nbiYrYmjy%<>Bg@%>pj!_koH0|`2-h`d2_KP(RkVJB7lw!I_xl>zsNNeo_f^!Rw_KRYJ!O_&2&`vzKhG!EX$?X@AW8~X>ig57)lI2L=rXr3~S9nY|&{(!Che!EB``?y+=Oz+#W9FNt~1#0c&eP3;IN<HKZ=&vQP6>A116+PFW{r4h7LOgW?hFTrUML!!$=GrdD{SaQazKdXsTdTAlxk!xn%}26!IOdDu@E;SW1T;jd|O<%MdU1v2Lf25K+oZ8&6HpW{O<EG0{EKB~b;xQAyNf+UZ#LlVhAUI@x0{SBDj_aG2dFTBcvf{A10SHa^^9e|#D@En|C$O$_DY+#{S;gY1>PvapX>pl+TNLa)Fq7D1wUU4)g6J`j!hW8tRX;rX5<q`x>K+bOlf)eMuOD6W=(?LQhR&eAb8vQ}pcW6^0#_y9G)y<J;WCObEaU7@<nh=eL93MS~xfH{hsiWv$3mv}SPvxwJ23CtXE_`*d%uXy~w&Wt=_7x8vCE6RI&HO{tGlWf_V83F{B>jp>)Mv7AY1Y6@l3~+;{W$@4p4CadthycT6%acpTHZ6X2go+u#MAX^sTKe)PHO4tXyREH00HG55{2}XH#6nl`LqE~vOn-)!RPK0G{WmLk)Etv_D%fay95E+TYfEL(_FwOz|9qvziFIdEE2?2JiFDOlaZwwKCS@;N_o3890}DPoW#m4eLZ@a5!M$^$V7<V?gg?mj_%${HQyN&_*R@%PzW<s0A2v=Skz0CD%s53wk4p<BlX%Us)(=CUOYKhs^a07i^`RLSS4#yhfzld4D4I@cS%4l+Tu7V!Ec@ReANaiea(VZzY(}Jq%ufX*$vpOt6JYW{Kh^zS+h#@>}uew^nVJvlgo`vxNavh60(8Z4=`xKsFl_dJSx((eBf%GMk>LK6A~>ARgBJ6JoYQeZ!)}5GsE{>O9FiMN>LVRb^82O4SZioYPeoI_I?Bi_-Z5--j-qog>j!WH5av!COTi(U31O}GR-7%oaui`9eY)OM$rsyj2tE&E{o#m-hfdn_T|P!0S8Ps)T?-9!r?}hJ*^;kOWmzRs7pXWi^Uew=3wvi(4tfZ1WQ;P7ipa*<Yu}|9CNY?HC9Hqq`ZBL;6XEd-~+!ixamqIFQPZKLeDFhT5B?XT%GSM*7sYZS6VQ2nnYy_2Uz`fP+HpVHcOT+X?IkRWvsFVB_-=bMPvrQ1J`&311w4WuRCx*2Ut8J6WCk2#XT52i-o<~iJD@pRF}UvbCqrp7olznBf!NR2PK(wo$DFjXqV6N8%(FwQNeVU!h#u)nuca*yatTTG_WChOng>t0Dl~xHUq4rA<55Ev(5TlgJCfDFkj;d#91pfie8{gZ;L1%q26njU*EWU7<)z<Btd7biu2I#yC&Z|jzQ014uk$B=DLK<=2#`61J^Q8YR9{VtIO@=(HWW%SwAhDTa7278G;kvkdX*a)^=66RtXi(CQQ02=vOT`Tv4rr`&=zVtZW(vjsyQHv&H2Q9UpC)z5)$|bql_r8}xZ{94WuE$hq;51yz_^)d?2f)j;Ji)>%U=Ni<qlsrjic#c?$tJOrb*UUi*5d}#ZLEgdowHZ91vLW!~hP**kPGT^RxN4J&8|4-ETodL5XVB$qIMDf2;%N2s25kGC8_xit3@StHJCPXCnh&SqOEdYCSP86Ya?ug6XD?yLeJ&4{WJ)i&M#&EtUvA$x$4_Lw8VSQdSh!NJG9^55Z|6?D5DRiheKHz2?^=+tFs27*U^{$5M5%I3RL-b^$DQSnjWI_uoD|O-q)r~B$!W_CUFRX0Ov>?x_MY7NhojQ*p>3w_U{Ze2LbMMWSf~dembnVc@(--T5w!CKAC=<>-h*=dtwm6Z>7#p@2VJ@_W3;i{E_@6jX7V=S&$NTQ<SR#&E@a*#Eo-tXeVw|oC2hVG3tA?V9DVm6bx5`O(QDY$RW(^)!m3u=!zMiyTGoURPx;J9U7WU%z${^6R7V0l%eX6{H7HW8zS1(EW4t0P+UMQ^)-+@WC^g7?0aR392Z4@)h$mmkcx}}Mlg33d-r>H<98V@qs_>Lhv`}!^-aAmbQky2{a>k4hdRx*ylE7Wt;$+&&5bw^&{)m62I=>&x!+hQX*ayq-|_2^=!9^;onoOz@cxfJ5a=L})@!rt!+yW>P)E5f}tama2?;MT1qGkb&dyP>o4akbc;1M}kVM<f29-2d-sb0qRwD5BHK`vMSXwPyuWKcD*>SS`6u<nGg8s3LG^)8^n_#gd27Lr~LoQnc-p6ZPbf)%PRO0u-FIr#LWG^2{C0eSrkQFFI%D_s;8jBuZIRr$#m^2@5KA%Op4He~t?#^e9i!4tI0M*r2U2VZ9G}hI6AvKq%;xAM*5htIocV_0nqnSiml`_zK0wC@W>l5L(~0{Nbah-G%s26Q|N4zO)k~wvIHA+o%dM(6#*-ylZ>wI>AMYiJ^;7Lq{liR@~aredL2qaFg5(CJF-U#07(%PnEG+wgI%*(e2GgHAL?zU5SD@=Szvj94Jhi-`_TNWlY}H5}*t6gD!3;hX)p&!UPvtGrDp=x#_a(^#}QJj4B)+kCDpOxe)o|*8qT_=xuB9nv`Vq7<N^11=PUMkKc25rE$|EKa$XEtS&0FlCQPPtS>pAG^rxP=_(hUc}JtYAdh$gTLo}MT8t$XUw2ENMN~#32^b1n7B^M{R1{}{A<MM&3=Wv}HXX{ED+pf?43w+jKoRS6GP{z`-62h;_ri3*QL7+F<Umku6BSJFD{C?q3xL5+YOjUKnV(JlegDl4@oY?Fb!Oporw_XrZ8J4X^nm@8HaBw$kuF)59sIfj5kqe!byM%LWyS!}oM%9{z{_r!6b5vG1`!LvgMVtn5jY^S^c-Iw&Z!laHHnj^V1d6ubxf5uC2a;?VSh4&(D*#E$7k<w1nX8fy8&6o<)^$aqMc@mL1263kl|hx=FM+fc1U$c&#-i9LKlW-4PaVt5M+!<4_K*gERpk~hd4qz-c~+pclipLzGc*2hxix}x9~F35m#k7Rkd}A3b7PZGrVr)cySaq{#w>!F1e_`%fl^wai@;hOD&!L+INNsgIw3K>sa87kA<5V2qDH8T%YkO6R0Z{P<Hg|2;s3t`y)|S)11sDvu-z(-(3@F@cUt2pZK@v8p<SyIFqCh-c1371qYodoh(RX7Vhb~Q{uUi`SQtXLFYmF;YF<C!4qSQ{7xzYUUUmA7mm;`j}@WiP$DCp5>ddMP>3R4u>L&`>-;Pl;EGBmbn*2f7;cJMurG3(mj^#aW%lV@zD)#&>$*zCfpX~})=nc?Dn!_@!?Hwb=z{t;<E1`by4k9(QgC-b-Y`}vNLIeeXGzB=NH{>CH@JVy&c6D+0sE)~5A%T_UpY=ExBU!V#gs>AwO~b)-UGIpasYS8Ug*75JS5vC=|n;dp~ih45|s#11ln5R;vmKDdOF(M8*y(BA6#P3zJSs~e{74SA{=?RYUtwH4r`W+x?F}Bn7Pq>v*~iO_J~P?sTNVWAH+NWEV1_efz3wy3!n;l;&E4V3Pdpv`?O*hYc6ESv9W+2|G75=%5|s>POOEef3+(BjhGjyuW>ZeE^jP-wqEK=D><vF#^I?kHsikW?nN?Tw^8ZjzN@gG<By6gT#gtU98q`a#^J$^q3+F%9%H|hZy);0{F;Ga>4Oqztpd5USE!_ST%!%Jb4D-Q#LwTUqgzDA61|4#GkTd%0%)Jy?s&(aZt`cVE2I-38<MC_7^!i=T8gORQl)`2Y8ujR@s4oF;-$H8F(}brccA)~&TTlWL2$1h$6bZDXNd_hSmzj~)m6Y4=Rle<Z)=98jkgZ2Oe%T7&n@%`Km$tm5aW0@htqxPmPe=7ED5yN-O}i&DmH|LCf|)l_@=>`g<vC30*k*?W1Q4z4~nvfh-I1K6sBa%kBnji2!*N^P$rI6eQ93Nc_?Wu$CL&ePfA0oRtWk?8m+YK-n0eY`fFY11bi#nOX=ZEq*v5c(J}T|xQ0B8XUE7p{Bx`TzqUyY2<oQKWK5}Ti7U-9g9?%?go8TRdPI;m9x9h{KoD}yhezjU3R5<gxzkJV{CPPtaD%SL3R!?>dXyz$wUxJw@W@(hL|}ZJGeWXT8B`fy_npgY1dE^QFBPg4Nf#f)DIEI2P4WmPR6n-Rq&KoT88W0_O>;$PdeThl{hQ$@g#LizYr!)Ng!Y|#f6$WZa>o*#CgloWfw^&syI+J6QMTS}3xyNP3+33lZzWe*(U~<umcZ69z0WeagI2NI{oJ98vm-Be5Z^pN1p+4WYGMcY*c4vCsW@{c0SLg46=Y0{Ot$<$SI{2_Iw&98a(17PNN?<hWvMg9CT{_(IHh^!M}w@1#$Z3v<=c#}C*v9;irN_vx3{l4q*E<l;@a?ng&e=b16f09V*an4k8&A>VjUQtX$bpqJq^QEjf$!(HBj!=g@Pfsv22~Wj66A~nXPE9B}xjpZTRTa;5u?BJ?_%SFVdghbt-FQrt_K(J^bz*?GJe<-Cpt#mm!{qx`{s-JTBZ96A(-0C%OtsW~}w1f@?x*$sj`rLiW@4aVsVrJeEu6zK0rYD`{Q+xtyEL+5OX=Z_CcSGLFI!l=H{}y381}7=#D&R;|FNHE9%sjWXJ;EXk3~=(Zn{C4b!j7}r3js_%C!h`oHks+h+Y5|5%Qpd!HJrj#>4KW_`uf1zN1;P+f(jeVFd%k6Xp{9uy^=2c#{$I#K5xCnv(0pX703#w{~kIs?vNo=r8ek$QfS=JzZ>$qZJr!JAaIj|OfYbq52t98WzfCYs&2DZC_U{&8gGSeBck$@X;Gg@ecj{qW++|}==z}!gS#*)Qs7TzzPl{_tb3k6@VI?t1wsWq4;1GYLGBV#9w9r-Q$(kNy%GO;}VdJVkiD(c^Z`LqcHvQSyVE$*$I!K7pzQas-EFTb&sjjS!--$2b}2Tn)t(^0RO0nFznYN1AZF@}jY^3m%@xbEW>3R%Wj@v|iXC*i#BVA+<sm?qpnM8Hg%@pMZ^j&#%L$60QF>+MyaD|;xuwtPL`4#YP`Ws?y;h45f^>-zV^JL${@z)}wGs~WsVXybC)XLH8;EqPlbKrm^kw>IbI)oi*@7uXet4rTmik8aaL`;6>ZHO&%d!8HaKk1;=WIQl4D789uY25DbFYMOC1%R7KV_JNaox1tWrv7vK+);DjE5)4{@=`9=;7&Y|#Hm#hv2@RmA737T3=OACTZWd-n2o~MmMK*ECX%8xFI|!G+b<Se1_*v60cww28ams=zSY`JUPPR}4##5f(Uh2RHjvr4;_XiVL&Ii;7It|0i)qmP?X%<qilR8f=;j-vE=F}GGkMl)&(qGvH{+8-&ru!FdlE&P1;6zY5AW+tE$Sj%A#lWaV6wUBxZ!|~1iW2+u=#<YuYZ8Vv8$~q2BMgM?Gyn3pzI1l1Cb`g5r68rWK2Ey}nP))kNQ6x@cYo*RFxJCqLQV$cvnl9_5TW(3G9VsLEAy&mvHELNq>7EN{oBTAK(o<xt}}10Ta?pQ7gdTWjgic*loPuOtY2j=yjG7ThAauN<=K;{e<_xgS}`as{gMx+z80>p^z|>nDDFTF?fEK})KU)LmJ_x)8gC|OzIHlHHyvZWmP*(K*U#odjyoZZv#K<x6+iPIS^bP<J+&VOHN8@2tcog)7Km1<2I>X%TG6UtbM9=C+`13^n5r-mCrh88_Hl!=(@rpxDBd7TeW9*gsqBhY@UBDV8GW5=b7l<U6&r^?6ZL|ZgRspXYTsmC*%wG+n^lvS0^XmyDv~hDtxe!S?br={y(xTq;|QWr0c{TpmMj18EHT<kT1+@i9}i0~t~F$pY*3{JE`VFVp$6a!AijeEEKN9aP?hGWZAUa8KO^j8T<`lL{vTdP`(+QaZ%>6N9r0FgD>Y|)Up^sZ;(}ZWG_;_TfUwd1R*G>)&qD@RT-;}@hJF;TWpk=*wH@>_{d$76Z2+Kr3;+)j_^;=K>zKYEy|*2iWm;`a|J8$J8!GZZ;i=1SOWjFscDSaHZkx?)Df$75t&sS9MAC~l8e|?Eh5Eh_HJl`Pk*6{X_BnGrAM0TII-;dKst!3l$2_DRK6cbG()?O8n>2E`|NYLJ=sff4F8QE(CPdK(09#Du$5Cpk!Ix1nivCBbV&Y*iP485E)$&*VZPQY*U3w`gAXcwN(e89w0&)EFp)MoD<vz2|;ZdpbHX9YBWls>R_=GBzfKxTOUzw&w3|a=GsL48e%lhhTm<7mRK;d9=7S9^;pM11k)+r;EumuV;eO=TwdpO~g7X?~*V1lo}l%QZYA%-oENG-v7MCoAwtoN8Ek&tJ8yl+w(_$ABK2Mardr*|ysx<19xLQV`ZEd)wh-A*&R#5NNi%-R**dTa|2jB~V2IN)*N({u*KMrJCwfvTI}g%NZcy0M1_q4$+88hHP}Bo<I;4iz7<Gu<A|3G$K$OkY$$fkIp|9YcgU=AlR%<0@sn0;t5O?7ox@ReQHfFN}LE2{Sy&AbiLi@aoHvWjR#q3g)81oJbdXV0dPnlujwj1<<@)A2#y1pQ|bOYhb?)+wAxncB+HqAu2(>>#~3-Eb1_u7!1__DC>m}^ovq2;NDbG^i{OlLO|yrZk1isRXQrlvdGS8yX?2$45;?T16e1c3%xj=dLcbhVVWor$mqAqy)8wurfKh4qcTljBRgeWz_^D*KzG5BJQ=3fXlwXDlLw#dgUSu1+6yl$cQ$z6#?Aq;Jh=4;s{IZBwu1+tiRUNx-+t3Z6_l)m1EX)Q0raJ|B<!EZxZk$L2gEona7{Lo4pA5QKUlL(z9);mJzmhuKcmb9(6k5Gf{0TfolV!twkjiSQ;X$(-{xa#WyMQbMg%7wuIAe+Xov?49h?PV`$$I%C&S+;uiw$xo`OxKU@y5*hO=Pw{iq~V$jJO`3Ko7_4}@xtd*X>2L+%`qa55~Ri#b~+uC5A-EE-YUf6$bCk$|t+1xNS6PHtO!Oa@d(Q;Lm`^x17ngmTW72Mvom;H&gz5s%J1&~6eXDrW#>QY89zP}(}M2|Lg<ckgH`;Vn9qE!j-5Tv!A=UWj<VtTsQq$hjiL1e9ZtpcymrG!jl1(8;sFyDi{ScSlTVY&E1Yl1A)Xln}B2^HJB^0ls#h?GuSJcq>?Jz+*2Xg_p*Q@W%$TV4u2sTVojZ5zu?NT#_#Is_O~Pbp`bHU*rt3EzJs$wSzaDPs_PVk(Q!lN3xW_yX3bJO}9X{+pE|@=T!*XVUVz?we<dX4LlAdu0@$yZRE0x^D);2w(_g{@VQeC8136k)qT3Gp(=6e0Y3QG-X>oll7gD$lJr)X*f5kG5yFGKM1g%U%86(NBc9Wj*FBL7bug^{j`g{`*&aVi#V_bxR0~I73L_T{O+W2jO`_nU;cNb^PW@$sBunGzk3@6dXp~<{lMV3yt)0cPx68p%izD-MdO+~n91)g9yYM3+dlbNXQ1>86ukXPx1*G^~NE{is_%ebjS|v&%P(TE=BK+>y?lSR%-Q6ybE~{-pch-6Dac0K1XgDD<jm3+(l(!p<UI?1kK8BYe{dac1(bUe;d{~eTE~@x8RF1dxQ;f-1zspwgunXlc;5ybN`%3(S$F|3@<QglNE&wVkf!NAbxo~<`muoH)w}`NJ`G-e+;zGUJK&#ai1U#$ahFD4!kx`I2HsGl@4MLFFP#^F@yInU4Rn`)`71QlL_<n{50N07RI~!S^tOh4{E|Mv?KD(J=A%!<w3w3kEUh2s0<%rjk0iPKyW4^T=ozvgr`k`YtT=>Pb?J9pHx#V1EKTRCAngT@R!I|Pq5{jQcL_haC|7G1N_M(<s*0;vaiwheW>Q{5xf590CI=8U+W<Ve$o4z&aJP%wHLqQ87Q6k}x!O(H}3E~7M=b|w@<k6y{ZvhOG3j(UK)EDnhCUk}&fO7C2bCL^D&+l$fHtYfuEc!8@{roeF<Gf9Io@*#12VmfZ#E^^#`$9_DoP+!PgcO!SE0?<8t+k?ql?C%5D~h(n)wcCX3P*H4P<Igi(Cz5=c>%$qc~tU9rXngY<Ep@vi;B(Eno!eE6uc$pKa#ZRV5~B+BeKx1QC;9B^%O__>`G0td%zGwQQFL;ykdG!aQqfYryr_;kz6H7Oi@(i!2tfsUioSg{Su;J6e$plD!WAq__IdLIADGTmL#)&n)sm=o#HR^{-5>VRBn)eXlY9)=RU$(j{{{N+!^nhzt@0RUf0f;t@{K@wgN(aES&_w98xzIC#1kocPf4_pv(WOGR7D&s2+=g0z?u5#E?r6$mPH98NkC>Mhz;;DN#U3e*)lP`5QimaKDJ6LA!so5MY#<LTk>fG^(T3^}H};px_y%$9vcd1k5q)m}1!vE$wynQS_Y<x@aEQ^(QUj&b|s)YD1WkJu#qAl57sJZJ})z$L%=nrXk5+CeikNB&J(F%UAcSY7!c3YZC-uQ|slJs_3eNE+Xo;iUR03Pxse+6Vn>Jc=8G=#^j5|r8}T^mlzF8=o2Tls1*S{H6)(Y)Y@R@ZrA3Tk1rT6ba|)u%-oV{(=7$nMCGRv5}SnR;)a740+@<-2e#2fV}X%lH|675ML-?+`M#q{f<JC39EAUwfJI?5R?RM_dCOfqBfHjb%ZG3WDY2N_mOL=2m5U21{wuJXUBEyd6d}_OlSjQSxg^>NT6LwFx8n;{QqtPmq{@j>m&EG5cCtYy!vs05+QG?s)Pd0S9HorMnc93XHesZBU*viO3y)fmWRVN+jJaR>CVcu(XAMn-p8H*Xd>aDo>FB7Pcc!+fm+8yA!Ihe{EpLo@h#JRX`7I-H*pX1cfuIz=UQkHV@Qxi+Bke1*k@9h@ZT2Gs)hI4zS4dWoIf?h>b(D@`37W;vRudYz0&F@FPa6Pn8V|xr@$@>^DQa5$-L;MsAz|rg;3Vy?E+qif&3CM2yYB82cAY`}I_XB57Qmj!mvy5Ql~k+qkx8(P@b;+TB5}HlVput>spVW1ivSfhmcKq2cmsbM=JL)<bZuzCg?p2Vq>v_{TL~Js6!i>VwHbjbWXI-0*=Y!Ul!V;w{6PVfa0uXCGl25m2jvC=<iuIUlee$4B6oy-rpTz!8e`fkavdzn_D;CI(t1vkLLiL%pO3zZac@E=I0@ZWuW~#1en+O)JiI@={nKAf*Z1O?*(AQZCfZE;oABcJhqLX1XY@&B+gqPgTPsv>xPHs*Oq%9M#^>cXp<1$Ne+fur@1d|3bfD#Z%2$p`#Wf_XMz&tJ20n?pIr5vlU(rrRnKEW^rZ<q7y0-mP$shtq$!Xm&^gVuZoP|4e-N3(;2QLJKT7&tvFY|FPIFW22_(1Nmqb8u96|Kv>okZjjmuET|{l51F0d8Oh(<jBOSZjg!8FLy<pX4wp5C&eBA?vZaTR+r>cQh?<OJlD_Dp>-6gXld)5?vtd7B+h2-!c8Y#v%98-?gT8wsdtYD)N`r$;*qE->7~oyc3PQe8S@0yV!*;A}j>kig<KjY*eq&d5uNfH;T9h^3U+dPggqY(5--n5cP4&EZ<{sFfF8t2Ghq%2EtY@_-R?s|KcoCP|!q_{7$ym{#^EbX=Acf$O}uw)q)!Wiji?UDDkX36CERR-}iacMm=6$Z5RZD_9iR#?_((sm?+WGmnl#$5RpF5L{(ZK7n|)=rGvRk(oh~puL{w_U@<?E09M(Iql6Jzt6l`L+Enk7p0=mIDztUXt%wxq-(G*Q*k7=52yp}?7*w_p+=v)L_1>Z^)+mAK2A5~)IZtV^sH|kRn}fD;Ldc2Qn4wLLl15fgZZo^gnw%f6LId{`CaHF1c-OgH56x|S7LaWA+PUh4E8)>ar<cn<#5#7P*nnJ9&U*WZ*(D~M7kaDlyH<#$>YQU6B4pvfLZqpm?J|th3IJ1sJjg_Z60C{Ybm@HS#2(4BVZ|7FVQWk1pvr;lZp*dfxP;R<!`E=xLC=dGzxYw*R0vKB4#9j0k5t)~HVDms341{A(P_}~>OX2=Nd4?L$TYoYB(&OnSi>E8gfsaoNnjfZz5s2M$3OUCwX{`j5mI8asU|3D0feSnq{Ma9Gf_&DZB|XQs&}|Uo4Ycsz_43C%|sOFH(W18(Ykj!;He-?$sL?8aIg5uHiIT5A4=C`G*J`(e2zF|nK_7HR3R6FI*r`0inv{vt<nJ}Y6O&B1aWlSuVKGn?$N)6ruLf(lbB<4E`vsV080a%n)6-Krr^^K?atom#yn7GvjLaOye00a^rB<Wm2mERle<h<-ysl{3?Jg{3Ak3c|9o1M{b~S00?_{{8bkHFg5hWcT@dS%u*uyBRvgkJGDrGbLVtszN;Y^P<#4g?u5&n9=~HQ?IPc844>^2@HYR;)Gq<=O;J%%P`ZVn<iJ<U=Yj9fv0F*4OTaH3go*Q!mxUf1o_F9c7Gs5}(OWmO`sBe|!efKkkNc;d9>?IWdAna2XcZuHy><ogsYfmC)<p3}`>w<p2<NB(=eQwI+tBiaBWo_dK?h-Zi@r?72_bNR#8nAO07Z_2|%%VCf$}ecMx4AFQMZ*p?K9obOU)VOE0dqy{^FZ`agQ;4VC#6iZKTKue;=dFtRA(cUk8{=n&i`(y-WW^<VZFaAQ)R*7o>S1!<%E`J5Jz<vVlj^Qa7T)x{DGg%d0s?lG$TlPQ5DfgSeU>4B_Ho3o#?TIv9Vx#7#G<$3J{UY|8Uh`gC1#lTt|TxRfYes5`h})olzT0qj44?b%tkxfGSw+aVNWJ%@S2TeIPS&n!%-nCth)w(i#E_0FVqnNgi@S6x=CeV5O7;#KikMAXVJN|NR-H0-M$@8B3<;Zrj9rD=c3>>OhHS^m0_dC-nJIZCHiGwj8twYsRfzhy=x2IK>w@wU?ky*U&=sMs5_pftFBkD-Y|)r*Ea`cj00v>-r#{e1z2wLc*y%m(~IfBwyk@Mcb0gpPul}bqWDcDsPVm`<s$g1KuZmBfgr9oJz!T9X;BKYjPT!LvIhBA*bY5U?V;FSiV*)xl~t2Gm#aS+en(WqBBB#gia8irk*8~w?5AUo&2v;olj5WIf;$c7TXCH=5msWrK5e(KYbr&!Qe@~>=`Eq;{6aoG|ACzRXK&%fxA9W6E8!_DZNhiFu_5dL$H-IPu3$&B>-6k44-5^@{hZ{i;Af<bE{Fq2LhH>-=dW*TcT1j+YR`c%c}5U&z0!;3ppN?4dilZ3VDC-4F}-}*=fM5(brIp6b|v6S@k5b^`$!WygJIjj{*jn{ddwEES;?<a(qC`%MfU?A{V=Wa7(M6lr@gEH*k#pGVBO6Y%-WWh*5((k}T}uZ3J2xn|1VVpO|tnq4WhJPUQ#|F|ux3jTQ1drgHU$xGnfLg#{uHmC1-vVB(1R5UJT(6ylB{CXSHw7QFIR!lfciuRg|&&!J~YZn|p$top=p!=Z%M4nY`UBORD=;BI)S)J#+_xbn0TUo|GUi58kDQF|hK)KleLZK!vdQdkEA(Q?P-HFLhSOwdFtow=ecFd!0g5NPrrg=T4`8@0M>xHQePE21o;@9zVnp8N>c7cGkzJaV}M#nj_uRd&LBV0t5R?loSq75?_+B0+{-C;e>M1W?l20cA!1=U)*|LwUpW2L=2Dml6k#wE?%H2pA<)F6j8<12k&pN)gTZ^1W<#hweDC?cHBQGL}Ii8$oQ7SAG2xOelRkKEaC*TL?@}!SstH01d|z@BYkwwaBq}@H;R6ChiU;=XPwtLi2XvJhzCtv5+Lj!}WXI9R#{~JmK6t7fijQ>PvB@khP1ACxSeGm@^Zz%)(SFfJ@a$Qz#md`dd~U<IPJ0UV`CIUn9wgprOl$fouScPu>FL^6Yf^^32S0%4?aoMREbsmo!wSk$Unk>=ArAA&_PdQ?$j<Tb4+n@to;Z%e+yGNdz{SNZR}7oxZZOkz4+uEvM0|VLW*0_8yOL%u>xW43ykKS%ZTcg$puX{dHuAH{IL{0TD{>Q0)Yp`h6Xg<iwdR2D{Sl{N_mB4UYRhGBO32Ymc@PgxBqvz0qRl#K$C{HtEZ$;_PDymy6-`7rMB{cS=<3Uu7CIa_s~4L$e2&7p821=<6QP3KDp?_@r?$MI&Jf9jyB|r0435C8kU9KPFc(f0W$fl>wMoOJC5N)h;l<t9@XAM3KWL>7;rdKsxZw4?hH{QE560(?lsMZ7k%#r`dR05CW@ol&1f%*f+G)sdD0yFx7^Y5dhpP7mJc5Ujam*tCiUK+0sAj4W1ElrO;*Tv$)pCHxV=M9T&##y=eZ-%f&W77;18Omoo~*bFz<Ck1Q_&K-BmRhZf5e%E6FrCf;~kPc#Mz;R-sIv;NcIoB$d?2CiO@#1@2}tl$w6pMjo0_X5Q?TAaajEaPCWmmu>ZgODf%FBS3i_dD5J6u5L*jyN_<?|Zw#VafC`A=Rmsys3~ecjZi`>8_v98Q)3iZ^tVKN4_Lrz~(Gz2!M#SnjNs2P-NbMz@!j@`J%_^3SLyp#ksTO|C9+bSD>sM1ZM5cmb8S}(2NqP-uzEQFO9BY^pxIsl$Vj)oG9#Xy=r@~)O3!-*iv_R8%RTJx;PTJ{?5C&?T)@Y$>F!={VNNjasNAr2$Xo;?$_mr@QRFVvH+8;Gs3@x;f&zGIon16(9(^KWQObGdoYGuTOuau{x}#le)XC+&U6<Nk1tEhKZsTtBy<>_=HP+aJ>t?87^O|hD*+AL%K}s;IBf{klL=;fQV**@!6Fo?+MW=&&WSVnXP1MZdi1w^V3Z;^Hsg&@JH+5NE<F_H{OHNy*=^hTZUmZn8_Z@HjL2;AVU4_Cm8<gfmkcrk94L~`m?ZHLOBE&t`ABdGvhI=nINwp@1QeO*<0jl0Lh|d0*wK{pOW`XkCZ1TPU7p1YY0z|eX7KBa6KIxa1^hn2of|D^m1l2=gFBS#PXhG$>ko6J6m0NAo+L5zPE7*XTbYw^*I~N#IQQwHkqTy#_?+`1z=wi1DO~N<byP9n8?@`8kt07CVsh_#-^Z`)1OsR(YK=_dZ8z}6&_mg51d2<^oa`$)2y|NHOwKoHkpl=C?41z*h#_cuSR)ib7txd0dnHx{9tv0vYz!Lg5O|LZtTB=;4zev~Crh4dGVer^KgAxF;mKDii}!0lZOG4H#wLyIStbg+a*{y!4i~uiqu|ZbkW_=*Dyb1S)$+v+BPJ%mMyqjz^Iv*9>Mz4@nx@wfjwenh$OJk61-nt=Zw(Deiode}<XMNZ;}^O}faV4KT1ya+K27Z5yeGp<BY>{|{|Y_%FZy`kJS7^1&b$Hv;5IeX#po<K_`ifSvlbXuB-__hSg60uQQgOf%RvmHWpQU@5i*97Y?0CL3WRepE<I2&K>rx>$udo75FPpgaI1|JGQL>iXwNWWYkT2F`lIv07)~9tJPc%j89+&k<F<i+RLi}U(lAgzoPOvUOZgg=WJ*bK4Jbw%!)qA%Snv|s<i{ZMZk7rcmkI=8xRihxP6qg<qC$U^+2GoS`~}nOMjZQMlhnjJN`H`=k6$$3v76q_LKi~AER)R^JZoV2fkVUU!4hSH8LdDR`+zWHea#0qJ0{LZHfdbzB4Ivtok!`;#cO0K1()klDY`3AvkMVKfhuJM1lwl6o$K|ygxuU{x@7@NzXNr%=xVd-Zi+)WB-8{?`v0qe1G}FDy*p{!xxuzULJ4!{iV`anF7Fb$J4BO!FIHOd!zNG5DVc!NL95p_6)Gs~Fzu?+fX7I-=KGoIyEC0;A}%#ubDN*|i4Or+?<ediCc+i9l7pvbOXDM-V)uVgF~1nQKo?`!!o@g}F{oEQS>j%OlyBJsxymxkT1=FrkZj{TDwOjo!Ko*wRoqxh{L`gUsBAKw)3tO<8Blra6p<4Zrq?!;>X{R;eB;FXiytPIU3&J4Hr6edAc4{ye0cvvIG$#RQXMIrvF<VAWL*+6F{Vd?eIH67n)i9g2^B^qy<(UVmVFqe(mBT^9wPc8*6~H$NcFk2d>%lB6&Iv&rdIH%qHZGk9K}RfB}@bpD=q9g$(DPdna7OFWSW_EU<<bND)OAJ$T;>5ntVSbRmf1W>hnOL!+<lKy`+#V5;IgPQld7{&)5mpq-VGeokNi#xZv$yz@0Upr891lG%}s?b!;6&JF^Wd$8~I%M!F@T7NMN91b`FCN3)-TNLk&?GSNW}lp3M_h{g|+`Z%$ZVWIo;hmc}VdbBo;j+ZOHzqp4?Bm^a4B?@3Z%zhNICy`P~g}ltHwaqc(rd}5Lc&a{e?>3$V-kDqs3|va4dM|K)ro3CFRC=VIf+M_1L4Z=UuV<XO?C3DirS1Xl?Z&JrO?^B&ay89N-ro>-IRjH{9>^#FJPJPfW&uZvSiqt8bk!YcFKReVoJHU=M{U_eOjve4k|!l&j^s0V8=}0`Ik>uvEhb~2oP59;dclqB_rdg<0>eUQQg_dx_N1x#n>(=uP19xiA6JQdd9oJ%DYI}zqcv;cAUF-WL%o9Vstez?KsnG1cR9s4R0MA6^A5er)w~(Ns_y4_95p)GbQnp6?H*F(+A&hFv2z_l^vgSn*LXCQc5vN8+G6oo6Cv=UBSuI7O+K@ib+n;l=l+IRe-wr{SS9S<w8}F)x!07<XsdcK<eI>HuV{sJ2=y6(p7)vIzd0pk$mvmZ=pRamB;$9jN~XD#nHD##4WfSnE%s8Tr5j#04W*)m&EQH3XjIyU7wQnW-6aiEu}n>_A88(*qR?|z#GuJmKzxn&&blU^LW>FzfqGiFAtK&LuAPQ`E97NQ2-?eJGL=;vH%_pq<nK)gN=(`kb(lR#k+AKmZ&Ghc?rrNcz?h9dws=^c;z=u|!1k@=WQi_V8;*!crYjE0Xt`5FR%6^&TiM4TdGKsN6`bHu2}pd-cm4F@b(W2tjP2qqO01VlKPj<Pv-lwo_y}j$O=fE=zlXvPh<7$<k*V&fQ(yB~g`Yp;LY=bvSDS^W@o;Vp?j<k&k3w0b?ksg{rg2e`%H<A|Wsq;<l{OJ25&SqiVJ-LjfDE(rf|I;Ze}vYYJVs$1MmC7PS0L@HVz3YExHXLtU>wEy<OkAw>tGj79z3Cy*v%HERRQQ_rzKd$+_U`$j_2hzf=@lwTzx4pnrc+(Gui$`-yJGTDX8=l0MnNk2~)pGEai&2v0NR1;`F{cyooB0IA9n*VUP@gMkJ{`Zy-{WCY(lZk1=VIbW>h>gzf&XgN4c}B5}dS$hm_-R{(72S#nr=b&gzuwgYzNQvo->VHjyo9x<=L=G=k>$eV>B1l$W`IRO%D0ir&J0DjKq4BU&ufx(ILrb@>d--qM6rdi!5{DEJv6V!_Lg{OtImQcvRNDt8n*-i^vt*RY$i@P9doPR>0ib?!Sa9nlIiBF_IB4(Uuny`MmTAML|gPRer>r#gle+firS_y!NKH68%K{8YWJ{=N;DDsI-md=Vr=|+Ui&;0Uv1DIe`>O^@rj98RXo&oy~${~KE0I+)kMJR`4Z~A6z74U^yGMnDtA4X*|*iD3o87M;6`8EL3Bu<j<KUmymFRnjtV#1T=2so0*KYyK_Roa^~vCP?LhFMsAzC0I88Vr3Jzi22q@Gg5ThdDY+v81R*i7jS+5P41z^2m#RFYrT~HN1HP9O6-Zo+0c~8RIMaAPpl_Yp^Ru7sp#eRZyV6ouFR06=1veQ_h1m>YRg|70tK4#NT=lKs`-6(grf3xkx+VL*L;W$4us>Ne3;WS7a$LJPuM&N5DL_x~b3MMF*<AdxHMKf(*E?f^uVokk(+;pmFX7${k>{3xC{)N{b>{gk_Ii_|-oGYq!5mLx<Dz<JH};&6ZgJTfyh331eV<UoOmcZC+(e3cOdgYsv;sm6<UEYLu}q<&F#*qv}crX_YmmtE5N)X|CRja$n4;)jumoY%u+b@}z=3NvNrbR=}iKSXnM3m@=vAP#H9Td|*$61~2c}(7edh*NE|hm^^VACT3z{t`J+8O``4!T&nCw<qp2<!l5_?MJz+>@BVI<atz%h2l6W4{NNyP9?EguS0}&L+AjsUCI5K?wdC-n@uP;7cF$DoU8`TE2~1?x<|=i_Bv*rt9bAChP!C{-GP8>AA7$RdZnK4^W0Ad>keJGCw(~1l$V&w(*rsSj{E>frp(vP-lce->q5Ug7Bp{p?wL0WR=>F&IS-7En5yrH?7GGE0+1)46N4?+yr#*|@k?3i%>NXR7YxNID72`Erv>2dK4<;f3XqHRDwW~r(R)j(5<izV%Bu>ZEiJqVJDn$6Ld+nWg4euD?VH6}(aEP<D+6&ZFOcZbUO8Nk;3wYjvKM`gQ5akN?xrUK3g(cw_fDf+du+qF}p0)cVsxvD|&?oJhW`i*DL@dc*8XAu1RQ`++P}(mr?BVl*5dXc9ZK_}P!yL`}SE>PwcsrAHL4UcDn-uC~C;-KA`%x5FUxJ-mv`abGHIj@MN@sfOY@2R_g9rK*KzAQ$G_jEjV4ew5Y$Y!A(W=b^@hNFSG4P2L{!E$+Fu8*Cr=keENQqzA^kz62l1PPdBuNej0J1tzo9==>1VQKMX1PO5qA}xym2BDBbI!go51OPvz*AW@CF41B%17lqSB_ycqPfDXun}az1QARh;PsfDRDK<W7p3LqCwmW$kyzK*ei&k=kB-?JTsF{uM2_W-oIXZ|1U1P=@FR{!a8Ld2A-XaYW0vsMk86u0{j1q$7oVMH!}gb2$c2ehLb^uL2KX(Tt?*`6h5+G6BZwo5rL;6g+4$mnS=W7wZzEaqhs!C#5$+G8tB0k-bE8P7JF8jpbn=6auMS-}EDb!zvv4QCjk{mYhC#+-8nyVWJ_HC9K}BLeL@5d-3I@RhH=HOyXPrp$TEMSA73G;I0vI;w&A4m#)#Ad)Ehu#+w*b7%f7!29HZdmG5b!H=jz{^C;C2YpdxvZ_&SpsH!Tp;BdVRJUTeRf?^2F#nkUogIH(URvR-?6C8PDme3}K-Q4Inon4zX@y!=SL$r~@*>W->WEtRN%mJo3OcPlU-f0i6{k@dlBFIR?#}*k6NXS>?9Y>Vq*Nx9NSW@n20fuW8bDV()pR?pC7tK?lKCMYE!Qo;LdHDc}^iYsEIDzT$e#(OZJ}k(tST;f?PC8feM64WE8B&cMs*nbq-E(NYCq9BZ_XJ^Ut9Xx+exo%?4Hx{4U(*fK<MMnQ}EtZ_f%r4+TW<1FAUm-jVA9S%6N;S9!xQxmof0yf-D*taVCUCKI(ZRO_U-iN-<`U<{YIy@1B+Mg7=;?B6J^)c3XiE`(Cym-vjiO<<^CS$?^!k*#(muSYJ-;UrjbiL~c=(@|HXAGu5Y_@e@?;v1Vw%iY6e25QB#CZmld{+W){)ukilzst=Qwm=?nrk5Xb8*77FbF&AE7Fu%M}DK9Z9e%=kYqkcafPXY=9vZNV02#du^CL!QCFg8v=ntQ8>pDUjwlUIc5PxjeoQ#*9DKpbgKz@uk$u#Fwai+fM0O&JpQI2jdM9&D=YRNjs}UH0OC$9m36=L*%ozbI77JG?`mMFO+b9YOb%j|UWhj_2H&s2{9Ck_V&+6xGg=PNZ{GOj@+yL}c@^7*gsz^a0%`Rn=VpQ?>3U6o#+_`Zs)n|L5M$p6GD!|ooM!(`*&7ZtpJ2QyDDwLnBAEQ?x>#I9EAxVBRZ$wsQL1mb#pc%QNJ#&{+?p#9T{=HpQ+&$*9G(92GY7P$1(_}m7cSX6Wn~s)~Sc$Rur^&b|idbtPTGt0~(AcGRG3SC+koc?4DwZe{yvol(8K~Nd37XEXJqaz@z*Cv;-CxVc5=91Xc)8AD)AoTl;fRvo!z0m@EW(8+nSNwWGOpIexpickt>(J{Cy<QOfFwTnr*xH`fxK=n%wJ^oj|`I8k~(N-SrNF{?8JaG@0AN^PV81Xv$kFl`c%6GAK?=Ob8n#Kll9TwB;#Kk!Gfel(>nm)1&s+1xFh-tB!yqlAIOKnV?KY`I2e{Rv{?gzNLc77Q&nQb!zK_j-{O`e;USF{ci9Pys|QCx;V?1!T8I^5X+a_&r^p}-APRuG1iYa&thRAriKAb<?!T(q1>vQBC!H#U0NjvjW%D1NV}C%uXotEjTbe=;Fex1*Zy3-*P!LFuw_;Pp4!EU|`zarbmvU4!jc(r0CV_Yl3?W@g4s=1|sEW>t3{Z{0q&$XfbcYc|Tm;;!NNN_O$x!TrX9g*|O3)>;cL#X08Bea`Ap&tR;3``YBuhpZpnnDMMctP1r5+<G-*08Iab-k0q;~TFCrM5m2x$p7MgMZS5cIiLX;{Pb;Oz*lMArJ*<77G^(#5N^=-GH_y*iMzUOh|Tfc!SXAleek!5zauR7FDHTZV*URjEvYl5R_}U*GdR*T<GfSa0t~mqTZ{oNF{0W~x)kGHhd3+?2saziS*nI7(TTWWPaMDB3B(E47=g+(ybT(t<u~4<9p1^S;k~DRwNBHeZ0PR}y>8ZDn=a<IA0qe`A^7;rF({ifDIQ!5(w0YYkHHyLBtC&-Mb8S%N$uJM1rJIBR;;Pla-rSC5aKGuFM)aM@bSQrD`w^v&|BxhCdV1{6q<@V_QK0PasbVL5T(n*e8n_qFSu!+SsJi~H>-p=l40%~*>0H*8Ri49}7EU@ui8{AyUxbqC+LFL%cs_1W;xqVyvIrWt%fh+N~!$8f9mhtbRssxh>8%r>SJ5)j<YJqkNSh8jyZ9}31X7ef?gK7Cx9j}#Fk`fyvP3nEL47g@D{Q+MyD<sGXg0awkYKm@o^lf}d2tbQKAtCBIlonc8#JIDBBlImm<Pth}abdl@-A2C(fRz3g`HZJ7Kr0k>RMrJG@*f9Dhe`7t;%|4vX#aqyxEIJzZw>-G$odl9+c67YPw3m-0?NA6UsU)04&<m*D({oNIQWzhpNLGnNt^YL;4wM>l0(Xe+Avw__jB;Z8m=hy7>pFqgTb4+;oi{NYn0FHxG_2PBhPrju&q;<JVllL?C^n4b==y?h(P7f;Lq=dz0+SxS6zQWEyvpiW!O(83TVB(pY>{)}EqzEdB<Di{XKAH;IxDX0i3|%@X)De^u23m?SvO-rJi_e|@Pkua6%|z;L0C~bi7v2oCrY^t&K;fv2>4iyVre2qy`dJ5O&@_0U=a+rq6nUObntGvi1{RDkD$jNw|Cbv0<-Kvkw%Cf&*Ob?C`lxz1!Lq6z*O`1!7{L0OG{Je#A<Hzd@TWM(qMl*IN7XWdQeqBJ3~xrM2lPS5xmOsf+pfZL@tKPn?j8I11WOaA3gtIR6ihndA~Cwbvh|LUDruFqQ{AGNfDnZvG}$qn@J9`DZ-;vf@**Eg2=070&FdkvC@b`4es<Je)d&b73$LF;r>LQ&Hr$os<?&)2((FB<AF%E<E45k2MTV^B%%zrX*vhOGW<%S12L!gc1nGB9>3p&e;Hv9YidR;UM2Xh0C>Or9T0iYDVZsGJxRagQ13*F@4m7tg+q^at?_2j#KARFE#}SYV7yR7svhc~0{!6SARJjunx_T{kW-6XQsU9D)De}}$5OG}sFu+hZG9>juQ4qXPYIl^>Z0X6<6)rI9WCp;%{NPi#2fp*3Yi7%^E|PI485FKg_xI}c&x$#uHc%%{IP51x!1ylH=I3}i`Q~qm|L%Cx$R`iO=%*AuRqLdDnpY)dtNenOA-NfK*hl+s)Us61U(8qQES{$YdB6EZ1gx0$(7)|3`Ig?e-}|)s61h9I#T){V?3HnVY(U1xoDNvkWJ5-LzP?7kax|??hA93NU=#YlTnq6iRYB*zGP)f+~&+=(GaY1#HwRn_3uBa_G$dF*jfIhG}~Hdl>T}FF#$JE=ombxMvfXoiGj$35@O|L<iF?|l*fkay87G5JghftB^KIrI{|{upP-!%8yoy3+<cjPCdW#1Hq`)g;Z@?G<~j>7P=4Nj=!cNFp?90mPjqx*a3Idd@i9ps*1cp~vLU!{aYjKnldR`+qR4bn@A_-KF5B~a7uR+0D8FnzM5e4WT3VAczr!oFnRda(X}lrOwJSDEucW%F8DmeQOT=x2JS8o>Zofjyz1~+Hp95<@<v-7%48K?)w1YcGoQwi<CyAv!vws}32gjb_kgcICg#RD$7UQZ1yrc2r4r1;!vGTzj(=4jDJeGYDQ9zq^GETJxiHpv_+)AnC_Z;w-ao)YQOxxY3gNqw#cCsde-j&*ZAJXd?qyZhCho5J_B7ye+2HOPzpj8v7XfS{`VEghbl+<u<$!QtqqbmC-;B<YZMv+4uNB$b9^^&8a*lgIJQd`ON6gxMO^t3%TI1vfLUCzj(^56z!2i$*y0xmltj;DFfFWf~G2ZU5~T8t~QK;L*4(o7ZIah0$)-r{%Z8Xjof%|9cqM>DuanoP6PriMK<5)DPl3`AvSH86exhce8R>22Fd6o=Vi#I97n3_f@KG=&Snwq=g;1Q2WV?oanOgM>@_oG=MTD9HNgHTup>;d$IFR$}qGj0uVUD#^aB5R}#7?JmOSb!_`qH#026pV)E%qg8%S&paIxAd#?3Q$H&n4K#y_Tq7G9V+j!$ja^PPC~!`KIHm$oXC6Wu!lGf0`ZqNq_qrIA7mt5B96&4J3S*^2$fLU37D<#r9dj8MUTQB6z8wzrEITB=#lO`KZCFcbmD(j@2P#%3sGBs9Gki*4IiRut3#jAB5XyU`Nk|6e-91`r#fW@-jq8#-t#RT`7TlO~;@4!hj+JTmuEoc8ps>2BMQ|F^9^=cgnRuiE3+ZqE{A6Sbh{v^k{-dP}22c#0(ecO!$XQFk2L#)BieMpCL5T<Xp{)n@W^4>d+K>bOEPoZmTfVb1(wcB-F;`bJ>s!qLSaGlgpkE)d;BnwQ|5B=w_5c+So&smthViWW=~mYoVDs+2u=z+K17DA(eBf=&mtcdZzwZ_f522JraN4v1W&PnAZpozCkN|28K^+>mk<b^Og>%{Dyw2X}nZ2o5@T6n!S<jzSC>k||f$?DR09A=oZOtHaRqw)SGEqNbS|qi1jeZ!b<iv?}JDqB3$J|K(G2zShn>JTVyKfO+YAGO{7OB4Vq%6mDXOeWzrR2#U)5-6AT6cgYVrh2bs!B?vi4?u^Lt1vjMK~-8@;%!IgZ;}c1?g#8ta&{v^x?4v8#CY4@|$+YvqiH<G$2SGjsJievzlWKgV@Qqyy-cWjsXJmW%kz8=gF&qiT!F=|E{@)!~w-Tt4wKC%-4hW+TY;(fiuO#jwd^4bW^#GJo$wdF#0Q^k(T2=b!!<qpkMQ0CPz(n#hCWu8*!k+!d`74N-EcT+Z)OU+)~*4%-L6;l4qB{?T{zH7TowI9;i4@9E#r-saJP4$}rVEO~*RDggR<9zVUr6bvP8t#v;(SFu282%N*myFowpli+ALlli>yij+|v2{`x+S=T^P~7}AOQZ(G1sEnK_G7H>UNu`M(mzTIkIBWc<f0iFttBR|ns5Rj^~8NYvIW=4n*S~-%d@5OW9x4rp7MIevp0}JGw!wdvC7$phRHV4-V)e2sN{<#{#0QKduJGJot;2O>L*6xKzzcF%LFqz@lIY_nA$Tn^6(R<V*peqSKeLttP>>QJ26Ey%#y|o{<(Iq`X^uscC2^`2Ajm#6CsBq5ksZBnxpcL51F}6FmTqH->BU|>JOdUw42IIB}z-Xm0EIG_+iwn}fAN-sQpn%?-!Z3B1W&;U5TyRg30u-I=My-rOE~f;RtembF$8Al-833d)%l){rb)*ZqtF&^QzB8vQfMYETJsuYD106C->2F8`AjIgCpUAFoq9!E#!_M7h8ww!M!W)xNueAf{SRw<)8AfiFz;msvIoSo*ZVTVyI@CF|vVJP$gMgL?MbQ5Z_unctzp!28tSLz7-ToR4)nS8mx1#56eNas^wiVYlMo-?>`b-kYy0=coRA)enDpO-^+SpRRJFo|R#T*~>t?9U}>)Y#_`o1rH2ZTxIS@UiS(V(`tZ-2>x7*E?j_Ok}t_OW^UH&Ki0#gl9yf`I-O|8j~+sogeqe`7Tg%VGl`r@^iU3~5jIng(Lq<8}e*qnTGrmmM{(fCr8+3Q42XE^)0^XGZr<=j6&qZiOq2AuI>kvs`O8xNRXSM{)GNR5O-YV_-N8larTdibThrKzQ?(LC2#*UB4Z!`tndhQnvlJ6l#1(-uvE18)N;`py$J%GAaH?Am7L;ToA7%i?FDDfuH>d<Rw7#pyXwYFR!GX9M<+6B(0lTbOT`K&g(84ZqWXr=|EXF@ONwXH2vx7TdYUj_1mJ%B_)io7BSSJbFx~VTOEdsN(>UkGy~*5vr_t$iQMSGqSd&gvi8wancv&z!Wnp$6XvX_JXz$$RmtGycS48eXv=aiDqqNUcAZo!>^ipj6?_BfE#JKD#rtp8`d|nPW^CiCCF_QCTnW@)+3#-?$CY-3&X@`*#JU3#wbB<ODF6&^C7I&ilpLL;MUK!DnB@-B0(&KiB)=twLW5e4aTI`aINqrnWg|jD#ek_{3T=AD^TuNvF>WJyu4@_qVSv!FqoZv_hiMs=ZqPJ9^fpJJh@@b_@F)_^KJLgN375=XQxjRW4NWHU^lw1@vJe{tEVWbE2|O8|;en(u5Ve_B^e)#l`v!GR>U*qA&Pf@f%e(K<BQ#ctSFMsU%kPqJ)o%o<>y<zsP~t)cWK}P&68VOl!F~KE_jl=J9D4(ds1eY=-N7!#%1u%#-%_s}?cHfOZc*XkDaY1G;|bxwGcLdv*HN0WFsXrZAj(51@CFq1ggD<%6~!e~^^QrCz&0?#@r^VkZ}2=4lG+rhvm5lFjJftIT_aGzuy;yd!bY7Gu~k1mIDCLO`{B)|Cug6U#UF8ckT)L)UXsc9^a2^jT0tuN?odF$AzuADxV%;gcBD8RdZmb>kb>NqD=O56??>i-+*HnzypHFhG;p$QyTG2-e?4t&?CHA^qE8@)|8a%A;1bRG{99z6h;#^*8iVQMP}n5$-UOj0kXU>H<PWMpicS;k4-kpc>&Kh%O-W=RC*Y|9A++7eAgbA;Qp>AL2+7BU6~rW6gYz0+o>xU6_Q^P^shD;+bY)O#JYaifKcg>ASQJe+O~NP7VZnza4D)WAXddit(z>Q7rxYc7Wgznoz{IpBgW5#eHC!@gfs%>^d~YRjD6LyI)EU5WelW+Ba)1qjn*Oe|C$`u!{U=RZ^Ct4iL-?q;D};z>qZ<;A>r_tL187?GX&&}zBJ%H#?q`X+{VZ6JrO|q@aW<bS)^10rh9}F&{)~4XRy0zcj6jYKNQ}lRm<%eY838F)KM3Rg;k!RY-9-=9^r)Zw^J|bY>zk0_g2Z<u0~(aXa=Sh~2kPf_d(?df2*w%I)QzsO82=Fz5CKLfuw3^c^hahH6(Yjyw4j4!-4RfY6@NSWay#NpsFd%BHrc)*Pv$P-c-y!AdmtZBtb){=$30^lb_yRZAQp??-!FcOH#Gq^f~li%Qv}JVBuYhnyDq2<%g-z6_u7q*cM1SUI%k(Ol?4D4s-M_sjWD@XiG`k+nvY;)Fky{2YsM(U%gXy0(I<ISV^gsbTI;B2bM<hfOy-KM6$n7CSY`&Nc>tofdL{@>RRfaXxe`JVWBvydm|!+a;o`q7_Z?q`2!X((dN>UH8F5%y3tqg{08+VII<@qaSgugCSRe%YZT%1c$50XNZ*qn`M`Pgm-oFoe%VidjXC9EPQJ|>P4n6ZV7v9kX=B!|T8!8+#oO4_%KL;E6YNUOHA5zMrTB-&>1NF_2P3SzM_f07FF)FOz6xxdHQO~?|le;0$?1;&3hQ>JX4cV<uX>>kTE*n1K@{hRj=eC*{o=@8-oe@zut8}7N*{V9zt(D`?VeV4Y%yR>MB1&<mO^`4lC;;Sp<d<Y|6n*C8Tf@wP7#Enxp?@~|2n4@fd>`Eu^&_+AHbu<jP`F-OH9$Ozs@F*(E|7Dyrd|>&cACYmL^SsyXZi)SAH2&(h0G#>Rx1*=5idrxXwc{2_PiCKypXL)QAhiH)M(Jx?E1&FrWZz6Y%PjoBWI!k3X;Tn_T_soCs#R&q*K_JpQ7uW5==Ex!;sTd3Fk$)9|Uy-BxHcqNJZ1#nQl@1?f}Q@n<;Q5-tp?&lpE4j>bJ76-UIeu4nqI$qFQwbfiRfKsH7GpcaYarmc=NVEZx3?66D9z0a&Pxt^a8kZKuE|p=yI9hru{goz1-qo}A)8BBS;yhXI>dr)Ro9vqpPS7Kj3$`e&|ooltZ#BP2wd?3ZJJN5k%{EEpYe_4P_VmCJxu#|h*FaUu~|?2v(QjTgWW&0|ZIP_#*op$T2dV4|Lup20Y@Jl3+#a={D|q6qnNG6|r@VEB-c0i6K`5gK$et!a?K`MeQr8g{yDDz8Wfl-1icyvVp|^_Q7_EnF(Vdb9Y5{xBA12k4=^Uo^It;euP&_HkJ~3p6bV<m-;sE^IF303<y0+)H|?G#n%`<f-T!PC_x6d@SOKjR3Mcz`cZUP(j%x=BajKGA_d9xCc68QXgc2Z<1I0TU$h~YBxqlYeLO>G2b{ECkN1IcxDO@rcu+=((EEE$2QI5s(tRjdM<z@V@*7!d6-~9yElO!%hUE<@r)jir8GY*T*I;@7-F7B^N>TmW(t%F=2+0<|LYCA?@sHj3T9G4bTPtlXM8}&3pCaQ8VyocMIcK==>QA>Hb596g#j)IIDw#1?9l(>Kf%z^X-i^5JYG)l1t*vW(1G@dF&ZJn;!PiuDW#NBiu`h?y|sc=qYwhn5hAt)Wd%J2s~HTSNsw73xy+{w=rMKTM1~{Ok*=eST)X6a(^kg8b!4n>=8;>#kQJwA=R|RhESkvFhMia{d?{6FFY|QBhr2);f-oyxsC>D0I_BE^h5*KA8xM!3E`78)P+cv(4X59eQ!$pAtPB(8Z|-p~r9z=(ciMC*0WF(6f5n$S%4iZjH*>|ADJTEjsGBB}$g&Dix00QR5t$EQKn8k66$l)N97rNk9X*ARvBTAGg>l%^x{4i>dqnXGD#>A--^In_kWj^7nunQ96w}u-#WXMP*_9$9Dt2sFi3)R7ULMv@RO*jE`MB&!G!mKZLt7?0)uv*}CKbx(ak8ZkJ*nEH`EWi*%rA|_wFW{L2bDp(G|f7rT1q8RUHY%ah3THmv+`0Z{L~F28udRnB|=}H>~h80)y*c9+<yq3RIuzxG|~4k!YWN+UzvEwq}2a;oNJv+)5_O5Zc#mpA~vb8?@Fuda<h!g1Q;gB+~q0AP$FR#ajWNzd9D8U*m~R@<7_Y*tJYn0%ydR!iq4FzcwMb$K5bQ8#eBarS@rc3;z!QRW2uWhom=lTkCl@m9#|kiAR*CXyU|y072EUkL`ChqwVXOiU+%s9#B8<L|3oc(mCy&SMEZR`Fjyhh2P1Q_UeZZH!pX&sDo9xpY-A=-qz?@>?J`yPl^S9UVyS7KOq-Ds0xlZ~t52VPOcVQr1_7njC>B;|Cj3HZ!$OK?Vi(#~49aM7FL`7_i41OKL2@l!GodAB;LXE~IKe1ZgA)_i91ATW)U<0K7DaR`ABYMPsc9IV=5ejk1FyNXC=`$yic=LJ2uTLld30#Fb_*;TMM@PG1W6>QIf-i?6Hxk~c!0q|hs9wmu;5(fcIBi3Hl*vI?I5MSDhM-9>LGhriHJ~3Y)>nRBq9QlI<(K`Gjw=7Z^5E%w1`L5XkZ*7bS1B+AzFSL;StRRh7kuuAV38qFaZD@03;F$P=Ej&E-(fqNi#u8(DOX0*-K=JhH=p-l}w5V!W~3UWHw3jWF(OaYEg_-0P#R+5D^BYUGvZ+F4wHYNl-_}Y7sIn?E?ghT<8#BAp~MQa1iM*J`Uq?(L69Ptzj;$T^<k-kjEeagK?OP%Yay5(J&V6au>D0qNS8i(=>-fLa15o(wi+KNu;$o!HS}z(evmI=v8iLy9%F)gn$NtG!vQ3=H`Qe0e$4Er?HTqs)@Ony>y!@)i8);Hs_>gqoMSZ8g1$1Wg<OmF$xjYKx$?IAJ^P}O_mQc-6n#c>ax%~C(H(d*gk;pTIH2&zkL&R6IX6(Ya&hiAi@wQMB358AVRLnkB85-)+C$`$Rh*vu<DQy5rM!qJ+?$!-K?6GHYFrdBDBfiVH6&c_WXp$lNJ*@9?;s`$dKtOI~9eKkSRwa87CZu(7A07l}OOiTgo7<b9pWsGMB9y=RpZG(74b+0fu8w)3~+XXRwi)kq=7Zu|dOyi-a*q0S5&SJUt-^Y%>mYXejZ3xWEn`66}ESfH({WgIQ_;`(#8#h6EDUC^8y6Fr?<<k`j)17y+q3L4klsIGP7Zx=1oyNb3@&OuGs&T7)N|U005TwRxZ?`C6^xVnQ>KS+&LRgC<t%K+Pk$q(+f0uBFVUp{T$jJ1!)cwo<C(RU2vJQo5*C=-_cp#$lBz*HuUh!RJ{NFdT-Ku5iMmNiq;4ysr}ZAT$-OONk1b#eo9}o#L8@i)Mj^B(v@kk6qvX0}n<F@S%P9aLq|gM8vv?3<uaAY*1RTk2_Ceqev~`MFT;>hE_2l+K^!v&BXu`#>4`PCXuk=7FbMhBOY#XLqwpV0c;l+G&D)NLja{^An1X3kZ(1Xy)LD6P_OoU==ryBaTg7Z2|OmaNYFGKbb#iuC``&YmvNGDHwwp6g>4lfVW#8nJOLUe`u)uyd|XAlI+L=`*|;1`<6el1xZX1tm-A)Ft?0jvd}5if#Yy9DV(gQ7dqg}D0=jhT43ZZPW2jD4unur>@R8gt&8+NW#9hCXly^0=KQX)qI;O3?jNjSdl(K0VEH)@xDk>=v)8Yh{nOv-`YF)WfRi3KWG5_QWRhHSBk!6yLuFAs3o`sCXNc%_X5VD7;=;7G9fN`-S%-*a&D;1Tb@NY#g4oE1NAX8e48P=0-MeoN|%#)3W$N=+TUP^Qb873{;+YQ!v*|G3JNRuf%*;3q(D3hh+gKU{>Wh=N=b7Q7kd)+une4K~)QiS|w9CJ5QExqC^AaydB$5mw#I{VzNnpefAh>RN<+nJ$TCW{yvlSOGtZfxXU!i|k(7M8J4vgm61GEYw)PTw7yHOF;*7EA9u`b(KktffeCadPFedRbyKzOyfMyI*-!%?SJ6xj-$$hVL@#b<<FJX3y4QpU)Aq+g3Nx)JDbh_4?rwb@xKInxS)nV3o<73frG1()V!+g`5US!nllV6K%vpGxx&ZhzU@{$|#kozyqRLSWu+HG>F0iLKw``FcTB~%0j!$MP3+@Y-X-k7zq`&wX8A`NESp&^*|I5F#^L{5}x2hwa~bWV2;b2>d4+8a3E@M5-N0|Vur&Sm!N-tGTlNuG!QUF-YJ!CMux|Rk!u)QhM6Tg?nHAj#l*}2^TF>gErXr{nJ;xKTnUl7*(XwBhTdgk^5DTm9XhlL$-~)ZfDRqn1c^rk`ucTE_TN_!X+fs*J9J<Nm96G?SnAPeR<kXKyNm>EdnGb;AQg@iU(#aL>X-PiOGM6$dwf=9TE4ZL0iEB6rc|q%eeKJ>=e+dmN~OYuiV9b;R3Q#$s*`wLA6C6CEiPOud^jjOn!BryuN#FQd&ilB94aV><j|~6P^geeIb3o$<Zu`m7#L|8#BxB&%j(&6oy5?UtF!T_rh0coo@ZEr!fn6_I5M<WVFAQ~2skM4(4?dx@!>4iD78~{fOL#Z7TtLkB{C!USV#{UnsF+)y9Zh!xlqQ3$^bPO0ws+HLz)$mkj6?#gJPeFkd_Ha9IbKS0HJ-jvoNBO9#~)jG2$V0(8%V+2@y1C8Y$$0!=oE3Dj?W!Q3q%s$z)PGw<JLXi~G#LFmb_XBkkkk(%SY+eO4kaWe`YnA|jUz5Djm3AmqbE<1(_kfvD7E92jXuXUyk(T>sz4MP;0cEBAjLYh0S^`I+K>=31D}&^gyKY+QY0eztu1zFD93|I$s>MBVpZ>zxcS*}ML)RF>SYxOhEV%^LqZ7xSfZy6$qb-%nSz*4c8+)%1nA&3bvN{wF%qf5xBc?T!ArtJglRrefx2E9P>xnz=LCb803-MO1B;sK5T*x=Z)<F*_6U-`QsO=3;Nf=EX~!y)O07%ayPB%&5zpvEEO0?bLQ$)LzE6U(>T+6A>{V_cJ@S^B1?X?&A2M!6SnLhzMfyS9>`k#H9%3^<7-<+1MaFAOtOFZ2^W#8!#?&>F5Oa|Kj{*T<e(#2o)V0844~LI8ZE?Ndpj#O&Db>xJ<t_h)W+8D1b1@G?ZP+c~t7qTx3XvtyOr{*eGyZ9%vAOg9i>O7GSAFl&C^ccmNSOqNT#ZyclCpaDl>uq>`k+R#Q+=3uqK6bwh{Mr`0=aJp$T>2GKOo1dxdkz(F8I<icOAw|=372=GQ&U>}lDtTs_0`3}mEA!Sapg8~B7tk!UVNUODuj9rSuN*E9+LR%*Rh6*EueoGi>EsG&RjD)J$t1}Sk;&JU!WlHNjdC@$N6G=jy6w0KP<%7?XX3hrmFL~a^)2E{sl(-5#+Fa7Z3!juo_Z?7&2E|S^9m^U?;(OymBelDN{Pp;Hua+GQGxh{pn;a$XmtwBg6?rmTNXO1@R%gr$avLmHCdRBQcp&guy16!+DXJ<$yql6YBm$zy_>QdC{z`;Wab>=CKdQJ~b@4S*sY_uQX|L+BJj_P6q4_+C5i$J}PvG%ex*3BW!XTmUvXI3GbL$iHF#a4vZRT8Tp0s%D_=C^qIu#s0yI0&;9{u@s^Rr7??jK_&&Q$724N47!AtxXTk&FwG`1s}_AuTIq)`<$fayiRie)Y)7{&1w7nh%|CyV~zxmd}~AJ>7peoSKux29nXJJ?Z6poQbvlos#fELLg>*LK=rwt?plJQ`zFiA?rk?zR?`s!^hMaPBK%k>`q*nu*zE0qh^zUJ7QkOWxli`)l;!t#g;vFRhJVgUCnngFkDexPL;ea24V|$(_?h%Wy{6J%$l9j6&POlY7u=glrWBCqq2M?$PNSp!rtwzT>Z06y1u{RAUp22>n>i=R-9db8Tz!cmwB80f3lT+yd*|n#>vc4HJm9P#?#YRv-|aC13fo0(>52@6=q&|yiLd~+Xto*dsL~2D8Vit^X|ee`YQM0Iwv!)>pscB5E=LEKcvP-XNR&|cP*zvrW>i7ac!fqIn-l!NR@^Ml?J6Dodpjz2%2Dm1?X%)Ik!jpi;F9Z*W7%~7k6=@WnAlM7>)==!;6;zAyUC%3nx+{twVem^BDVkWgxaH2FCL*tKw<eM@`Slu--!Yeg1S7SVTOK96$nrM8X3WNku}$S@7m&VHYhtG-+>D<L73kMrz55)K14#*6)mRw*t#o{93g2JfBZojKClgC1hqih3?ZtbwGF@ao9kQM$>X-+-k|~G$0Ty(1Ha62yH=YmZo$+N4sCq>)luXq=G`(XiYw1ZuyLm;bgT|sHG!k){CN(joz{rX12g$xlS;J$jS)`gg^6V-BOcDEGLyn9~oMrryQ@my=RZ|W_o@6GK-&>oH%90m`XJ>kN0>vQ)s-VlqevAsYFVK5*pHdojw^$w%l_m?u~0#qWSHopQ&p1c^6CTFwSZ#MTV25ui98??cC5z*)6E<ggJL}qRVqFOS!ySoH|ZQ%{uDjqfL`?+XAZG6h#tHkSXnL66i)zS~Oy|iZ>UZW{{LuN=!VLZA66>_O58<a9m<ntyGduB;xgsdMD2)TzLyetd$-aiJnC~v8?WA$tsvrd_`=c5v46rcf@ond{r>}oiO$uMUxGErI6z4qwzGymU4gUFFwtBOmj7uGhg2OO`gx3k47&(q^y%6^r`>b+0L(V8MhW0A;vJXU*Y57IvA=;>?_Qb!$brm<B~Lwp>5bQ6B!iDo%Fp<BPlhazpS#%mbaO|J7?}UpgeF;VTpj^zySvlL>5bg2qHwVNT4{75FtVX2n{F=z(4~MNo1MepaCU9Q~(Gdm^`pF5JiX@h;Yy#f&x5n5J3_-m>{7r!GVMb5d})r078TVSSSvnO7wulBH=7>fd>vAM1TN-$paLL0~Q4VMG}CBNa7#@NhGmISjK9Z|7Z7J#@?>;I+)eUj=3w^m$fo;E{K1q{)_jG{L9`ekydwdh8FQjNWz}oK(^&W%Mlq*6W#rll|`(Q*$`%EMVl8suei>ss-Ck$hj!~JjPW|0<AzLr`c>~f`CQI?U0)!?beP1Yfi_!+T3+w9Xu8t~-IAoV8kA=T+Y#<kl@d*Z!S=L?hT;4qG#t!DQcMxQ;yg!It6%Z*VrKr_2U^P1D+L6ndWA~^Vk)taxv^)$&@e2Jz&N_7I!V{YMD^svq%dP<-L=m$TGbM^4E5QGu1aKZG(JO8q+C6jV1=%NQYU|EYac8zT_}tPRXV&r5s(xU&qoIYBI1CET&T^a$W7D0xM&=ZM<nD4Q5%lK3Av}iSRco|Do=53SEwcAR*xS(=2{l>lVvY%MZb9=aH9U|B3|N3)(SHQnCCGOPb?p?6>XgVvPCF^lCA6aRXznhnVxDiX5`7t5flgvaEZ;!$Sfc8*s9H3c&rtg-l~5+k5{y-Q}LnX+CDrVi}~X)*P%Qc4vvJ4llZ(cM_tv95QQUFeq_pQIiKri6GtQAa2yBJFesHQ+_*alCRI?_Iv2*4Gl{-pH!h*l#D}GRgvg@B-UuYlk^@BWMQUzdXTn@<$^Qyfnwr%_EFd-)r1y7rsejL%?|QtFh2}PQL0VACenWiHCGD;J-_J&0T#G4Ok_ie#Zcl8om?qyZ)T?2opPhDR#Vw3AYn9lrWcmCMGG%`7RafCE;$1SXq|Z{W_iA_UZzhblT0Hj1o%iUO+N!RTTpW+;(48OSSas}3edTzVmzPon$I-GW1CBe5#Fk?{^TbEwxokHiVUFp{k7?0=G1d^pOHeT>a(L8nm4WhMr{qmSq+i5izxUqSu1ql@(v>OO*0jths9Ql2L1-Y6fPRT>L}84t7xL#}&&M)G21-PEU*}$z_A%-8CW4`ZkEPDU*YtHv%*C3x=X{SEoZp8RH9#6B6RlJbPnkRV_OktUWf=~3V}^1rtNR6`-#hmG(mi66q-5wMHyeBTxda)Og$?l>36Q{%01HO~CU7Lc0Y?HhT4pWkxXRhTr-_hC4g&txI|<cch{gpLn6x1Q2IP&al~lZ3l}1WiD$iI?7+ZF^71h_5*H*Gy0*s^iG$=ujLyEYfN#yE&RdxSo;$x#lI@dkq>`ULI9X4>WE$qF>bUDLen2{QvOUv1xn4Egq=&Dh`*&B}HgPW|KwJMTwn_smLEs?fSmjxN^)C(+{Q{oc&$&?)7oy^nowRtV5!`U|!3Kb7X9B4oyc>n<f5hyf(V5#6h0|^rYI6#p|3J`$-DiR`yB1j|=1=of1OqmlZDxTMmTiFK=9*|T#Da^tc!hG77Qlj@$&Ffz1mvbMpJC_UljPgA>KYM+`7u-!p_OScsKkJEeLdCn-kv2IWZB~n-$qA@?2q}8@!s}Fg4;~;`tB3Cyv9)h+_fs3aV9b*Wq(Fia<^9*FViIvfs}~N2<a^mBc8R%%RYaFAVI0l}*~P_mIGaz0lUjnIg1&L~!H$;LXrHjWY?=M7XCY(TRJJ6F*xD75Ql8SwxT8x%z3#_$P0H)<?WEK7m{+t;&#{>*<EQ_7w5Z<MNQ*JbPLP6~5hMnXSR%;-$l9UR5VGb4Vrie(#X<gkcFFlH>bT(dRE<AKcW&x0zuv`WR;*TYlB_pM{_Y4@F4f>vOoMrPDHXXib+INZ)4<_zpV8TzzTY7}AfAvG@)N8yUoy_oSgR4GQfX((M%&6-S;P+en;C>WO}et>5XSz$Lh;LH%PZ86IcZAjD@_TA)q@a+uB&Gz?yp|y3O%Y!9#u|42EqYh*0XU-*^06}h1?&dfFKP`i7RL-sNgV(afA%heluYoefP&+^i-xRH6itnxMGz9LL4vwwKJ&1HF{df2mk^C5G12O02msRi3AdXI35rLHO>#@Aqo~tPvo;WEuM*x5ORhBgA5P|fB+Bx00G;I5J(vpW0@E0+*ec^o6M$2pY?yN5>nh|4%fZnZSxa&wg`}O^zXOMtuecl5Y7Xq*hI+e;XFBp{sThaXhZm^tH%wTM!MV-6+tSE>@L?l7ENW_9%sJw{?BcJ7Oa(2G@`r;J~BU^k^km3Zr6{{V3&)C<2(j&n>ezB+a@e0C6%e<gm4|kUXYhbFepgD)!|0Adm_-N?2u7Oc|0yk1lKd|5LPRYh#eQ78&2h%!bLz3!u40aw6R%=EYXb$Eot}X`3ivRXKrP*gMSxOBs_NlIGC~U&V+;5U($Y(vQy}H$<9xu-%IJ8%vaTD4-1H~mz+!DFvoG#jWj`VcrRXk5yQY4Y0U>R0eL1>D{KLmBZv!0DC`&^3xkl{3Q4|roqEvmJ^Y307OkP{DTQf#=2hCFMaSuc6uZR&*Msx)jGP(S<<6>?{v#aR7=0cbAcCm4ky>0G#O&JSU4nI_*V<OqWY{INBH%$1`h&ua&?~5!F{ji9&D~#~t?s<NCJd9`dXJ~^FV1;&>D7G<94s?T*FO!+$GPQrgYaHqh+US?6DO01a6)N$LmQCJtVC9cZLjw!n3)c-%GpTgan@m7CuZg=9cdTVT=o9(YVB$H#o56iU4l(?s%^K6eE`h-IoPDKrvRL%G{Il(T6Le9#Msa5Q6+i;&uUjk(_C9t$H=-{)gEv#Hh6)-+SVLSx@WpmP(L9EsFvEi1%benNbe}87+dBV4WOH<#)M1b`Unm9UK6}8E|5}ck00SUv!?s$7gb)I1U@{|P%KbDKQAjN;CO+D<~uEoYq?D#F-m=pnLz+eD58<IFVY$wOd={l3(_l=I2NF^H7f)PMN3zX4w&wGzrw*7)#jeua}u0PvKt9piCT|l5FDkA{Fx&*AZB>fwMg8DuTOF2HgpEJo}!H_d8Yvjz~_$$*-Og&0IEiWV8q?-pcU3cAwovvKm_<2dW^V&*hfdQ#M;HoKM-ZN;Rizb$7=Iq@jYJTZ(1URq%ls(Onknm$ozWnpj){n&6KDj^Y?;(c$~f4CZGFZunv6ymra*3Okx$i^xE=fc{4XCRy_S;7=TjM`x(cI?xo3?q?Kf2t~Y|v=CPEUsV4->dteD}pkQm7sl20rk_Emc@br;}Kw7hlQ9(o#IBS%N+?cEWB!eRg(~(02Hh6e>G4(gvb3u48><YI2r$B?<8DB={J?1DP&a#HWo^JjB5M=+AQkvjbW27ry_?s04S?u*=V8{c^M(X97q5EW2PEmH$Cw$Z{v@*T@h@{yhlyDRJU7{Huq_5G1jvgS(SVs2t{VSQ*ybw5*_vQw6p1b|N4Z!W!6PmH9V{P8XSoTqTAFbtVRz#~ej4`H)>zZ7r`-6!F>nPLL9#z~Uk-PIvE{ezoRs;9knodZ3rZFFCy$19%RJh7;a&9d;Q=qZJf!Fc>4~XoJ(G<Y~h~_<V-#2f*<>URG*;kdiyRlm-RnG#0!L8{Wmr{uM;!l^@s$AkdKV4=Zh6wUjnrgm99G<&=EXTF!U$wMSHwaw)tqY-re#WH2pKpK}I(cazi@@lY-O*>VLQ#IO%iEl4W=|)=_8@~3?~-ZPwZMcs0+1}RC0W!EBv1_c6fjQjaN!~!K)%_wj)$%YHmLFmb2{b&p3N#fg;;sjXLE^j?N5dGWbotQ_8fp|in)7Ta7~BOZy~4*Eyp)4%l$GsZkm|tfH>vHJHqQP#)trhSJbf37))N!FAms!rXW3o(i=6!paQrNS_Dlx`8y}u@OhBI1MLLG7TsxIl;?wAz5LHtrZuDKO<6m`{cuVkP>O2Lpkbh?L=0$P2<~z#^XkETS!siR6-0sygGhHZS6g;*s3y~d`x5T9&0<nVX1f3j)nZ`vDS0_~06mkL%CSZj(a^I=@>{oHvxA;a^JA!fa4C0z50IwXVyxRh@e#A{5ce405yhQIm|gBlYBspY(s&Bo7Ag?EYZZ-)nqw{yM4&B6g~-3ctCu5y*5H(h>orW_bA{$TF8O~b(Lqg&Oq(30e|M@m%@>ibQM_%z5ntpJBBy<8mOK0<^VyhX<;~db_grZe*B78z1KxN4ODg9Eabe)9(pfi$jROBzyiqwNOv@?WoleeaoYb-riL`pf$MsG_<*b|}G81k+%xLM}q|><-sSsSJYt!XG51*b5Q)3QDE_~g7AB3Wqb7Qb7;8;!-;`%uDSEO464W(!%QPPXG#{g!hrI-ZZPY))6qBt%^lF-C`WCx&biY#6pu<fD*fWu1GeuVUYyTK&xE!Bpd;=a$t`6h<z1Nht53mkOvYtVaIu%)<F=E#ZujEhrK<Hw0{?fgiY*o(~C!m!3ttI)2N9p7T1T#hE4O17a!GBGHgS#`dne$*-M8bBBb@+|q0#Uk<Z7{pco`MEg$q2)Dys}G|6{2-+vVHN%m3XnaQ*<4OxkM^mM+2kiA7{{AxpE5_2^#RI9%a3u^!3Vl=?tR>DDdC9WNj)|`|6dZ!<n3mByL)}?3r<@G8DZajjahoW6%xlqB{E2oMC_q?(NzQTr@;CU#B{pA0V(_pWGDL;)cy&BpN=QjlARmt*^{{p<^@i5k4YMx2ncr1GT*{+B@$3)xY8Mx#;BvEghT~F3?eDu!^wOd=AH6Y=a~3bbH>&&9Y*^Q9Z}A%$AUNl91dU2i|F5IdU#h@CQq)b*gVwXDZxR+-*TTDr)4A%u>8e>dalffgs88Y4AHI6)lazrhHn-7LLbb}3OD+BNlHcJdLCjUuDG|Az2H>=+mz6&U?^-<Y8!uB=`ROCvT~l4r%eAmp=uIwWQ|hSP!s5SLzq!o8Z!mM#Q&0wCI+M9P-Q<Q!se`BoNsC)Dp1&^DrtlKQ~KM{+Em9wNDoB)VJBX9^=BVg<t08iJZun&+7?t}!pVShlob$ifPY_{<I8#&+hJJQv-}|v7;~R3UE?IX+=G4qjgPak`^J(L)9l?01Ui|%pKAXMMa|#2NT4(t_)_h8jJG5hfz{JzxlYlfWsn14i(-lLT9m_3KsT-Ie2#_!!Vb&%*^cOteJYH-I_eqdc2XxsmNR=akz*ahHs&g2YjAxQqgNZc8D8%T6KiT;eK7&+z%x<6b4%u@%<Z9mtad7^HZB5HnZoYmgd;H@M$zeasf_YKG2-h--DYq|P6JzhP1?{IKvhMz=bUpS`tAME6hp+-Fc7gvz=l@huiH@zEn=*{AlT<>(Ylu6AlDaa;a3)`U}3HGa%I1jps;%O&}SIsARVhZ6@sg3!I;w5GfhD^KUca!wpUnjMuFp8+P29+VLH!rF1ipSSz>#wY}QK^N^5;@^vOA~`yc5I$<H1`g>=O~MCzN_KU_yF<zlQO08$VDzt6PL$N(|6;zbP<nS~y#X^!%4&yQTvI525mVJCfV<~6$1x?@(Ikb6BQw5iRLUN&WP)mKrUSLlrBPJAT1%bvE3RgJt)=`;$7P!1#%k-S}QRe@_wT~JowW-NrJYrDV<_{9@$M}dtShy^~g<JBpTo{n~I_EaB|Twr4QnC470O~{_Xb=>=^tA~Cz8|QQRBuOGG=M}810W)BUt=uKw=??fUyF6cmE9vW)VG<xi(X)`mnV4Cdw{*prgQb4_f?54L)A^|n!0d0+?7H9ffVeE9lZ~7aqw_?)c>nr@^zokY@-(U*$OxpJ&)g;Jv>XKPCK4GpLEc7TFPDCLbSe0$MV@@_*E1$Q6xhgn`ZZ-JuoqN<7V#~-xKEO(9em9-w-jqWjcu(<jXZZr)RzD*s!rYS(H{^l4P{CqO{3b8Vs}M96;=NrWj7gU5JIl&rZ;mnCop}i0kL;=)s1}wIAIZM{~-AU4EE0W?6MPO*3Kz?5%|eNl&w&jmor_d?DPE#vmd*J(s=nGJomDcI~4d(=-8V+q$I#ip5(h3q>$OG<PL84`e`~9yxfy^5KXus$T8wU25$ziO?$ldY08%+pgttK>scuw@*7Xl>%&G=Zm64cF0q&H<))FWQqmdICE1hcs@RnC!bVT}F^e@aK7THlnpgRt3|3Ir1W<F*$DT+BdEp~4ZAyS<2Qn^EBZi1K{D!Q<#G*V?iVmIzQ!DV|4%~Rv{n+SP!miwT^<WXVe^nic479MGnZqTtr0?u{@ABuDI5-jozg`1Dp$AqET#oxHWNu;%9OBXZ*B*#pgsiy+`LBT}3T?H#cN{1LcZ5<};FY-jaD}KnnQnSGfosWiwagAixMRcubwE%#4qrLBb2WH(?o$NFXNFE8FsQ$D;>V~K00!X+<u?-m5A%_Vc8B4UTCUrn>A|X!LiWB38=va^7dbnzY&oSDvd=@JCf{KAHa;B3?Z+nga@nSf|E|1V9YmA8gq||QDo<7Eq6dky^B}k#x)?zmbYrr}_E=0BXD}1UuneWuI7F8t(}IPxf1XHMRRgk0IQ+nE;%H<~t`;%N?9MUbIiRWw<>fPmFT?3e(l7<y=UQYef^~CC9G+uLyG)5P@{24KpKg{nu!SjI;Tj$NL&xR68z${@=tc%?S&Vop5`Ztd#f!e-D~9P~7UH+9GKhfSRY0JyOymqyW;SQc&#U7X91<KAf!fR=bJ|9RPu0Vk+XdDj3UW|tg$Mz}Umj`l8KQ=>MaC@(+t;XtTay4)$=BkSt57}(<foc+0WmDNQ8X*2YPYsGE_8Z9SQtJ(_%T3)t+<jJ*pahnLWcd?StY|e%U0t8%vglq5ZFnS3zI0JZB{%I@dRaj7d9dQK~<7jVQoTz_GfT<=Th$~(r?}^I>?Al+Wju}Ca(YiVA<ZvoxvPby1%%j`_#Clv)dLJ{oehxreC9;n=!g@bwCaffI2u3U>(hjJeWY<OSgoE$SUt(4S1sOY{n{0E}Dc)rN=an2&Xy7z@mh@uY6}1aHf-Bz9l#?Dz3BE(84R7Cr?b$<DzH$0Vb`X{!lcZ>&yTIlCEA6Q|wY<5$n6Q42|i7?fco{8li;JTfGpn`Frf<Q01Fm$h_lr&eE6;>HuNCBX3Y|D&v73MLlH1q6d~6bOW_&E^#kF2`<e#0&?gkX+u}9al+|LY1PV@_|{XjD)!DvGwmP25LG==RU_Pp7sx>|JBZnp_Q_GT<p*-dqy+V8|LirKHdGJ!Ha#f*jE4T;exSWIKPIsa!0_|P+lyQ;yXCfS`G`q)=1^rg4=lVyjy$sKDxHE2KL1=8$1+((23k(oKpzQsB9uubif?>R96e5@B;@}F<+2`$@qkn?_Uir5#pp?7341iuQE`}#{6WgT4UZE15f;h@k(~!NyIBI4rk%!lH?`T+@|B~7lp1WBEBtwHA2>H`6%?dP!4{k3l;T>KrBto_bZ*e`(9)bX4Kld6=HL2u6fUk=0UMDbn6wjX{>XpP5`jN4j9@u(>?^9L?;of*$Pn@byC9d2-gq!|H6uT$nmrsH8WfwvY$h}8A7INGD}(@6&G*+d{SN+?R`B3OG1Wk~2CmRMv+9}{iWIn#?*ag6)<cTW0|qBM<rNU&EGOWvfe*W|6;f@5N!r+Bi9vOHC;ebE!l^m<QHGWJZ**lp>&i}4ex5N-o~9yfP<K_gICU9Myv1Csif9MxNwJ%XNmsw#plH7?<#1X8FZhv?1-;)+MVd_*y~^!`zFUQZkJ7BwzAx0{?E1lRSm<uX)|2xQvI^;TSDPmdx?n_WE&F0C${^@7mKTZP7cK8wJ&0gRgkuPh7Gr2nObCWnWONBgT-MWyu!)|c7@`$~(_@P8a=5YzwGnz;@`@#qx66{!lU92^9qo`q$?&;=y-l0iAsZQ4YJh7_Y*4(4`#iqw0|#n(*H+}3=r#VgP*17l`qA=YI>54_`cW()tI0%?ei)3{{QPpXWQi+d-8D^#G=Bw&+0y;vWCWeyY?VI#5BqHd*tg&!eAdJxK_;lBH5;@ZqE81_Nv*tPk6y{#c<ErrwDr`?OKvlx^G02c+(8bVkq)3e7KcvBLQBtrWjSkzQ*8}TG?-OW0((N&N@O0o{79mrm=`2ogeK${8o|F1kO&j}HPh$mCbH0Vke%gcL)jCmOY~Po7HT?;?Xd<@K2zd9(R3wXAIc?>%deT5B?yR6%h|R|z{G)h`0(w1Nl<u^PUIGH;-rwA`YrsF9+T`q)79W!>a8<Y%AGgbtjWU@LJEt)us{YHr|c;Tt&fwepfuR$z_4WsB3kt$K>iW~DGN*O56Cp>?s`iL-IymN40{4J_UGO&C1UC64n&tb|Jqc(+o+DPo3@S%9Y+H!M0J>cU0JgnTcq7e{DsL|u|&kLBA9prA_26R1wdTZ=bWe{b0YQb9nizn`=I$pQ(=Aa6$f<|hX#+5npNY&m&>CamKh^542Q59HHM=r1U5;p#(QyA3F<_E8!grmZ2?be8;L8%sdZIL-LnJE<0S$jwIC(xGrh2VjnZgZg|k5PTGa;#_<;y_-tAypUB5tIvF>7k9E5B2{d-87p?ZLHWScGisLgmHNtA_@NuX_8o(z;mnH<dpizyCO_!tA>nCLjL44v+_B$UGOrbFKqT(&04?OQ-N4=O`xvNEY@3Snv>@6At!Apn*4TA%*{JUa!i5EO9+CN|`OSn)JwKFF}LnOR4&fNH{#D;sV4AVez)7^xwjo13o^uR!1A9Np$mKk3yR`M!qZb346*Oc=){%>7V}kVTB>PRA8}!6m=wlb(p9elf?KOELPS(r`2NkQrh5qQ2oLZK>iC#0QGGQ~tgON9L`U$7=<i3>-Ue`apFSbmJqBz+Zekn*2cRH%igqNeb>cu@m8J@irLA+w+IP+$V!+FoQ*HQX03hc~_QSQ<q-TpKDRhTm&11_0Fh7v_;Tj#es>ryN^T78kYH;_#8mR*N)<sZ$*!D;f#4lz=RIgTBi=;GQRBY5C?Z|G95l^SfLDzW{V9H(%J)7rV|acZNY4-`4$s63%3@=GisH5G;AQ;Wz_)TC3J%;1aB$+wh#xsewZ#OcATHkz^R$mEzp=U6mMcEBZVV8DEL^gbF|T@>YMOlrf1zUJ)a<(4RN|QVt4{pJ)K0S>z>fC!}MstUfj}2KjO|YK#R!EfiaY3r<oBsL>Rpoi2zG2EH*L<aoGWT{>8X3m_h#NSld$($0sv{s*YNTKty!+r~sSbHt|p;#-kC_2s@+VtVcHf{5qU{F&=FgHgOW6ck6K$GQNg}R&A_-z>+$`h???-v7b?oOEZHW1U}zJ%Tb9Q^Be9RAo4F8^RmHN8*B!4VXR|;d+bC!U!R`4fpUVz&UQ(P!L>l~Cj{&B7Esjr!U{5WqUkGu9e3Nv%N1()05px;gT=Mh&TT8J!gR^C_41P?t^wmbE;gWjrjbPaSR7U!<OueKavcDWULQcJjLC@xIK3wXI~BUH*<V29Il9vW#8}Mmz@-Ie1knH8zX@M(qrc5QY8r_VM>w~c?*@XdoH+ZXw!wRZ>L0zND=V5%3kiT=-l?Fa6n*HE8kjmD)p?1W4qZcYr%Sx^9*w3|B^t+h<3)n$2n|Mp^&YQn>o5C$h2p0{M0kFf4XsvN5VPOtUYeshv6X|LXfv@2T`2CK6E(_M7+=w+(AK*ICVB)>H|3~Ao9Dhx<@ZZiNcLUh6HI5QX=FlIsVRs%M9di_ku7Sw0wxY}bV1^>8`&8CTxMzVxlnHm7)mx(xeKgiU~bs->275K5ZRMs8-@$?sEia_yt(Zo_hIs++e)vao@G6cre(vY9uPL`c8o#Y??r8!o@TG1C^NC4^gS$nj9!`^u4!n8DO}Gq3@~EgNKViJ;a0a^jfI}V9Eh;M;k!sr`qEhMse&WohItz=*_#+DAd#n3NAIj76L<H=?`ieDRyORYLII<6aFs&U+?dG+5S%R<(<OQT00McySk&zA)}S$GbS&7K-Y81RnsT!lC~{sI*bm7o*n3d^mD!LvLZJ(Z>ZN|C_>uY{Hy5)^)~!mzm2dTqs+{yu`l$?QH9;*9^x2Qq>M$cUv|y_wHz?iJ!`U%DO*9A9Gan;vy1w={z{nY`z*@6xxzIFWt1T3`fU$Z=JpRGm{d9+LGD2gIdY~~|Qq-@hI2m5*>%11l(Dcy-zOa+eU_fgmO=yFUA~8rk=9P_+mlfc{-)tW-<h>Y~d)?PAp~mw;^;{P0*Q5ZwRjW`N>7uHIof|$4u5&#HBBeWlJ#F3I>bssPjJ5k0e2{W`_<-ARrWaf?rC&EHzroF?A&kTh8wyJyB?Myhvaa$-BMZ6dZp;*Tg%)9Cmp0noy#bU69w?48p!@$gY(y}^^*gIK=e9BESTd4&SPjfSm;<8LcF|(Q)|smnA_G!5;S5tmp;(}L{ckjp_#lE;>lb#BsT*l<etMNQvkG0|xJseL;L4!1<;BhiC2(~+Kve28Tb3O2&SZ~HC}F!en8Q+}l$}4rq7rQRQWun!Efu2B;+U>5<x2`gM<;~CeD%LWrWOm5<y;{{N3MAQBq8n)&y8!jcMp(Yk@HIXP3Mw{u1H8yW}0RejtK`y_=Q8fzHl<!Px5zPi5@Xu8`g%!vc)qtjR61Wr;xR4C|c`~zjs3Rbkc_d3;I+tjt^>ZLw&Wx%1*=Y#(971WV0#@%y|RQTU#BM`brJ*rE|$H6S+zkRcFszWXJ(wqnJD0o7bxSM1Gb*?7#ht$5eS7ynT7mt}7L4D3B_bJ&DY3mT@&_L`E0brVc#@z`SG#MnvqQb8<mfg2e-10-9{!ma)w|$D@YRGYrgLzJx|GF<ZgPPZn-y1V10@K`!IBU#@<?KKrOZe)%V;<;@s=C0C)*qj39>+eu+5{V*c7x{`Q_!TE6)aWptsG?dEI+%1LZZemdifzyG|K!NpNHfPtOQ}M(G?ebr+8RwxDq#UJ*RuT?5*cuL%8+?=;6|~+uQB^4_p}P;zgQ6*3-@^JDF?Sm{?ZM-ZA&~&^57Ler3&?-J+~ZCDDG#)ZhtORT_*S^9mk28dhl48_!}K0=#fBqZ^>e{Wm#P{?N&eKLpTKd)Q5XMBxd7jKXzw+6p(Zf$*i0x3_qjB?t~?Sc>%+=gh!f#BHj!_>`T7S?i7vS2nzeHR=p(E3W1ZC_(L4k`(`fu3T?!)}yVJHOlU0G!Z^x36X-=BZTm=6Cm-eGz*sG$3bPoWKG|pN1tVl$-J*Pok-9n9W*ZCVrEUeWS7W80>`npm>XreZ1DPKk|0j_8^^cyn8bTKltILMy;C50-)AF$$J<4{!LpFJ#njq~NA^|v`|=U9G<tHAb^sCa=l%^j7T0)Tkwrnb%UA;8ZQx_|Zyg56&<0VT6gO85j<A1AtU=WltrrP}@q6h*l)5Yn>H^h%is2ux9`o4REgP)bOGL@KRU+vL%og>6Uc>nB1afecfVfeOPT(~rHDwTVbU<MLEYNVBhg2nE4gt^Kgl9@m_(pp05vI+YGhI^!go1CvBaP+7FpRuS>DkTgrFypF^>fAM@-?jn`T7x}O1F=|hQj2qMf^xbls4^`+@<gQOY#|pRDF?Y(Fjr^aAg4mU=fbH3W{C}9rACiN#5FR?Ap+79l0SDX1|5YtTqwns`IfQo-Xqi^?9I%rK_+s~X5k~`UKm{^Ca&!<UT?6GU+^B#?`y~GUYH+~LRe{ZhA6CLUcEr|w3<e>ehnV~`%Fc2IFQyi>!l(p!!hZ?oV49T4IaIEW#Nb=7|BgLSRquR8E$Jv$Te`{Q)po-#n1@E_AR6T#8YZHD!)O<61EXH-tpbWvqY+A36W|tj`nuIi&b*PT43^;5`HZ8$9rrSkGqeQ_2Z~UdC98JKRWo0tcg~klJLBGbdS66zHg7|225tc#WY1BZq9<vhn>5aPTos7dqG8{So*2CdlmU4lmx)2H)wg{9s>VFy`ae<R=Jc2dXY#JNQq`<i%a>0Ny4Q046|eE8Dyyy2-;%zq9ptkj%;7Id@6YGuOtAeAp!|*6bZ<mhEtB)qG#pJR<U`TdMw@IR2)R8z*U3iW?G|$LLJ=H4{Zz*tY3dz#A*%$kcBO#W2pWjpRr9DaCsrSIN>;N|Wy%pq;PDkl;oF!pLk#!s?5uAQPx1gn?T`Yf5#o{+VJ0CMA87m?pLrI{A6A=N#kRII+$%D&0@A+N)1;<9Jm`zrSxF+i_ZG>_$%pYVmH09nP4@f8lg(`mtEuJ4Y$BknFTF^UX`L4)+sDhv@J@TL$ccT`X-;-a@ec`f;gk6^Ns)LIKE2b|Cx-)RFhtNRUvjdPQydOGc%(3Id1-+!rO9*wXa$c;Z6^%{BUvGW!Kg{%g*%)Yv%*<Av|Z@o-?W|qbw{^abl;aHXDh~{4&Z`U)Q}|o6)+b`+v%B(8=I1~>SWl2J==0Wn|cC)VTPJE@{#~($1V@_FucOi=hCC6?ollWg0u06>QPPITFMq-JKoYa^n}Q}p{BFQY<`w+4urWKP5C>fGy>l?uc)>G?y^fznbP-}ztY2UK!s#<5<YP+hui!J(k{)LHvF>xco8xMG)fex#8ixYe)3wn6&|Jeb8=vTMB--d;n;Y_r{F!|*i8W47B#sA@MeJ7M3bvV!8HzJ-_D5&D31KvZcAMsXg`Ww?yNCzLA*7de%)HI_(hC&sT7sof#_7xNNgpG2*PP`8?bH`MW0`wQobAnRkeW4;#GqWe>0t3T4<d$l`m=5n9O&ZR4r<Cg;&5mo^2Xpt_<V}zM()9mcpfj0Pu+jSHl%0uPqKptZmW8p8sC&HR2Uv;-&Miy6Jsr)zyYbM_mq`lW$uxTp%Icg<w=YP2r^<@e=U}c&(c?Sshb;%yqB!dalQc4Zne(5+*fl_CHERH6{Rh_Ii^hK7wcZCQW1>M75$6P}}s?P-^%t-xVC2v|qkE#*igip=_Xz81jZRcEnd<TiKFcqQ<?LnpPtD+;l7&sc{piSR$aTnttfo{3t_+$Cd@~fMpXZLs)VIU@X#2$%n;~ukru0ha2*5&ms~c%^+UcFpGhRwdmqXwiqM`#PoI`3G7hXLJw_~!|?b=FGfOV4AD^>iZt|Z^hqh6>sy&ZTbzALm2{R~sdpH@VS_3dS5Mp4vd~3KmA5G4Ux;k9NUMC>e|0)c$!zMMIDPP_#ZA3ga?|6&t>`dY17X&zJ&3@Dia_AmE%Y({6e`D&2TAJ<TCNMe5cCAa3Hf-!Mi;`H%f&HZXbV+_!Syiz#s|>%CuM@~6d>`J<_goxoUwbRM*y+zVk;H?NZg`OjfNr)mwYs$?CS-C8k}sUox-}6U5F3n39V4A#DfDFP3m_s6zzEmU7@|Z`~sBtNvDx$!1u`ubew?|Veqnifos}XRvPdz*?jvAkapfo>vKvoe14B;<gf@)Hf4MPZo~=f_8{KG<i~|a$B2QEt(RXD+JtzHJiyVAng|v6Bs4~IMdnd066pUW!JzODykBVr2GJi}RK{X!PZ{+o!*?ZLV4X{SA#KwO3zh<bbzRyc8+PgaT#MpHBe#A@&c-f&Y(Lq;HTJ1Y>)gOw!#t4vAJdXIv<=cw1gVy7mdYttqCUR<Xz|k;d)TGSnjLf;JeqHME#YqHdH;oERHu!3N+QM2JOUs66bbx+lXH_qs=MGi$IYlvaQ)5&OX6{=TLIac$HkBI>Ri97n#>f|F0hkpdWoS)8Bw0<rfjw8_GE#uf$<Ei0zw|1V#dY|$U9*|>PnPpc-R{K(sp!U)?A5|Vt0auvsR;Ddy#fO_XP)(n)pG?V=62=^?IoH({NhTr2s2xvrJ#&G_Se#a3_bO+Z>9LP)s4Rd<u*^EDXM2CQ)J2OlPaVm)#@5GwNl`UXtaACUF=;Eq{Q%tsTiDEw>GVH53{MW@$`S;RwXYM=%`#cA8k~*HtVyv~g8&@GNeUf8g93<R~CGlv@ZiWV=##Ik3)@@G-qfC=90x8pQ-efOpOdfjY;Dk1}qzGN=FXG4?nfu_g=lZl3}G1%AwX9|nhFj-<5ON>!A}&Pe<|y@st+A8A0@q|>l05wGP)l#lvuRuh{?HbHt6YP@%s0siTyeyFTv-j`Oh7sK^UwrXAEZ$<v1A~)14G~#9q@A8h-7}veu;vBl8b<IqSf3Uwqdtj&s(Z%|qV>JB4|BVa7Arl~K2?}{;O_qH)17^o(pxC%~WY#@l1bx%$T*2fOY)YK^k>f|fcbDWDaWahkaer@SA=7iPgHRfAW}B-7@*`1XLvN9-zTK4K%_I4eZ&Kg&0Yik5AG8C!D}7)VUtppAPs)I*e}F=SIH3YaSQLtQv&Y+Wb-JyHt?YKV(@PW!umObzVNMeUMZHhaAx$Yz`6n`BKveQg+P_di(+AdIj)2m_g>G*+&3=M@NFNm89EBf3-^>4kcw^L{oQ*baLGu$IalXl<M`zbg`rqiy;!c@xa(i4GbVqoC9?lOep*>Jm>rIKTu<s%}icW3THOc5rsN=|i7_stLmc!PM<`ejcq7O#2<@Na>pVN6kXO!FgY^Sr79A>Rpn{AaEHMlh>VLt#9G@rT91S0GIwQ-iftGHr530ozsN#bWTXg|5`DO-`=tB)>Cxc||nFT@$c1#A9am4CrQ3Yvw@jifU$0IQ1&Q~D?i^}Ly9hcI*)!IG`~P~`v0ojX-7)bn$ksroFakN&;WJMtKKJU!2fKB@P<02#1uI5?+IM|sLSN-r2fc^B?O^~yI#uBZqVroW)wZLX917Ezv09sx~aFd;YH8R}x^dY$)?T^hknN>FcOXrtTQLDq!5vfEA3gZKsq-gboLEDdmPch{(vC`MJ@P!EFY_=56|L7(X;bb`iMP^l<58JeQ!m=uAX=DsgT35_rJNc5vFXsi7H-67`KDTfu_bM88Gh;XIj;RKmudEyp>W4@?d?O*iGMU(m{%F?5@b3R>McT}s8Z)P+Aq>U?1>dWd3Z><HE{i@ETN_IJRS_Ce_|I<q{Js1{7v^kp#z}|!?mX2z1ia-f88Jc?I@7k<5z#MYKzG|%pGNWfh6Nt%EJE+H4uSXP;;~omUoiRf@gb!vy$-xdQ2&dMB6z*fkE0>er0Q;IYu$Pe<#uQw?_h|`wvZIk#%>y|5P9R`zE>YGmbzGXT29`sYODG0;OYUE@>K=yB=q9NiTb@5HS+~-Xh;1s#Xr7?V!WR*fpe4rVK`5^bJ7NJBrGknk5#nwWRD@)G^j>pDbKk_FMr40+>UHqwB^B4No5}N^kh<=|BAh<<W*W`UonXdG%NT_@ck+phMi|XQ@Z|PF>e+-1l&S=X4W39W!f>3Vo23FQ5DYkbJe9=%ztxn_Mawirf3<fgwxEwV_=X7o4tn7JgqnSqqtVVorB~RvCf$+9b*>m5g|4l0&&r)Zkw3DiSRJjeUvgcCn4Tr^J2>OT?PQ~VH`(NmS-*`K=7;8XXb-3UX8!y4@l7OY5-!h0SR7mWM}xHz;GQ_nqqrW>+divK@5aOFy{T!QR;35B+3^>lUCLh4JuhseAuvU`dr@+F9z6Q)1>8VPTP0;0L4Yd>HT_n|gO;4d|I~qakJ=KIJ`dl`kx;l!YmG!YGom>iL543YYWIayc8QjWK<Ogf@uCNGWjtdC9U#%*2?)){d-SUQ$<0!=;CtXfW@&3%mD-;Mvpo|9gXfTdRl&bxxkcYXxiJ`U3I-_7BDHS^_ql%-k}yU(L=^)KTajq9Zp)PZ7eI#d6QpTy`WDVLgfSXd=|^{-1I61bNItW?j+bs9-kFACA7vW}Cthg9oUUXW3lm97E?^VTi11`%X0`qo#|}KUc}-95xBG~VNvO4wsyD9nYfSy0SY#oY2We46d6>#}aJqv6?}O7X2$&+kGA%tz{g{<MBbX_L*UJ6G2V@W{I6qoHr|~ws+re{H7A5OL^gS%eN-z+!-($$1r;wqh;A5O=XsC;YmW?%E3kC2HRViQVd~V1>zE6WT2&1%KgoyvgfFUdTW3YHIAGV0ApA1fLJT;!wkD*t|h3tH-R#B6Y@tlVX|Hc7iA{v?jf;3Q=8w5pWS8C#AFlAeQzbH8y>4t7+Luv>BqnYfbewpAk=73r8rRu2{k02mRC{(P}x~lc&HE$c<FX+qO!Ek}-cC|tQgyactDn+Zfc;_tuw7~0oTcaFkkysKQbGz)oHf0R(q<G+x-yon>V7Z*w2t*G)up*S@ZyH97i!<UahQ9KrGERVwf{kK0iCKvbe2BV7immm8Ge<Kgh~8OHT8qma3hTGdO{`RI5N7jPE0vR#dKvLNSr%kG=H{pm1T{u_K?F!0(c|{h-3wvqz^sZ+prFk6IcT14{ABK36e~%e$LyzRN9umt+bg*HRcd@6kV#(MaP9jKa6LYD$Ia<8A7p<jAEqfxt{i<jYu{=*nrlx*IKGg#eiQUky8RW$`T{xGA_YnLvt`2BBW_RwzWOiPx9X7Iq(mDoXF^o79P*<RJZ~@#Sx|K#!F9Uh@=0nK5idc!Tzr&UhI;~y0Ix*Np}!A3r5u_!OwFs<-|>hHJXF&B+s2m>S{x(eHeL`GWC8*cL%!5U=%oa8IZ8!^YI}+~+^Ugk9O6yFl$;M2K_HDlVtm~(CwskX@^VY;PlNM_)szjzPajsJ$n;f7Y=?&}4GBG{kkbrc3k+tpryi@$IfBDD181%Mw9Mthx*RAWEhplI!BxpTs>3UA0m!P$n{4qQM6JnWv?4$nyA<YKLJMy%_1gk~Wnl5eG|L}S1TXEjy(SYo;OmC)eV!y*j+tC}uO!5=o}bQGP#Oo1X8m5T1c|gL?_B!Q4%OBL=O&hOMyx#QN^fy)6LUnzPG+#5*ab?dsWHgMau~db9vF2TDJF$-@oXKIkQ_i-lJgkh5gWjDTB-%)<8oT2djZLavz8oG6EMj1wOX*67ypR8QQsVwK0;!y%h`awFf9`d<7}td#>Sct!qR{R_`I!jPw~9~p<p=|0BU&?;`i9LfE;xbe>_rV{RoLbm$rI=i=9Y@$xPMQgCxnOQ44w15QIRi!}9!%qt@k4gXUTI7o7xv`a3Ydsi`Q_%vrVNpr$qf`h+Z&b;kU)hEWWcse-`Wd*d#<9J7kKf5KCwubH)sgAd1R4D6)D5M#(PO04+%E(utJc2!mJ+XE5Ew}ws^Z{Zj$?II8b&(dmYT@ENNd_m@7VS%xB*n7!dsuyR|ykrq10W0x=WhAm^AOv6N`=S)$m)#R5$k2=FV}Ty0+iq&wuY=#XrLl@z>xh8|{caToGmVfyB`~BaXuLKje`SY?VTU4K<R{3b<rtpwl$CaO7LGuB)OT0!XlxQ4-y`fUd0uOMd&^dRNoNZZHH4z*5XvzI2u|yw@(1*5`H|*)1l_>!wnivPR4CDrfARlYRb&4+w~-KBS#H&c2cR($-sq|B4-Yg){T?elO11X#a`sLatl%}`<MnrJDPTTTw_I|_!c>G1DZ($fwcy#1z|jUNV*OtM6R{@dQqsslRNo;%OL?pN)On=I!fv_3w!yWkFm*zVW<~WxxY-8X5y&8{PydRRk)m{`&)&^OV2yuQ9a9Y%3S1tXAL)OgfN}S)IANfGgnV;jlPbJz2W`FL>38<0pm{;P-<NOa`|qgj&~!Um3nyACO(hCLZUxs7UL)w6Hq(%|oe-)j*VSMo;{ei_&_ysFAd6MzQnMfmr%>(MX{VJy%BE-vWb26vitHBnAI$DI1P4I^W9j9;G6IiUav|I6q@XnvQm<RwE#^6;N_gV+G9DSDGkKT3s;sC%M$9&DXuAGIS!i?vvX-d{iMDZKQ@gojqPI#v+`A~;J1qqLr{2c{PtJdvwELkoT6`1XGsd*lWnUs>Zx;ABx`E2wtm4TNYb(>8*dK*>wpa&(5P1)-fgeAC6`D1Qv0loyIW{(nj`ggfE}93af=xP$zAd)GWT!7APl0Q(PUd^to&`juCakq|xMoK=PuvXjL&Q^Kq#Bt>li@`+iO_%{$&Z+#?Q{SNq`B!gpEf9T2Nj<;0r4d(59mu2_90ql>!zV5;AsW##u|*(V~&1dFqjH!CW(U*pT-Kcdj^7D52|~X+JeG9Hdg^hZPE9^ejf?FOV_5Mg*9AAd#2z)Yd&MN`dXb#t=NbW$<4mKPF{==HQ(K*$wI=f;Rc{CAku&8e?1VD$_!+<^*($5b`|FoQSRtQ)s$gt^sDbb&GMxJ&^r0~mY}UI=nRyF;H`0NGWW|4&8C%Yc5!KVI+mTQGD)7s5UjRJYmJEeE%D&DI<mhQ+fO|qpE;;8+>Fo@@M|P;nQ(^;@)`;<xr`u~oJuVSyRvMmw3y2}eJ5aw2H=uZ|9|6F&G`fKQAxAF-vOn#sfHRAKG$ZBZ{!$5S<DD9Nwgmew2cQFw1Jol!eM=2^M(uD>|u^>nAsO6{~OI(0`e-k-8MYgB)}a1VZ?EqA04ob<3)W}JJ2E;ci22*6d#18T2qUU;Z{L=`7=qz;df1*9AKCg0{oKn$}o{UYyj5;2{>!}hyp{i1g7T%W{asW@g&vq|3L7{Rh0letR6=mq5H;*<V%}&H9V}uY_Nu>wUcRG$>?YN+W`<>Lvd^C4F_1JTzg(RNV9jr!oZ;~wkw_Beci;~ZK<$gEgXN?J()(NB~DlV#?HSM-?hzV!{n0mUo!uq2PqucqQwdc*7TpTSGgz&v{Fc=YaVwyRrAY{t13vkoLVYLZHW5ak<hE4lJ;k9v1=Rpb;#33>##J}%kr(=gUA$t{8d5p`TGTKO}l_o-~#X+22mytA0|UOS5M3!gOEr-%A!%oG*9(9t_Lw<u9Tp=wym9|g^1Dc&j2RUj4^R6`Kf!&b>GU=F@!@8K*}aB$XTs<N=DO3j;2#BO@hw~LnvcJDgct6#%N%RSv>q{yu%3rH_m>$v61D|lzfk8h#Xos|03DQge;3zO8yu%I3mi)pR!{qYD^g-R)fTL8=mhb6C0>sn+WI4ekl`&yVx9^35VsG4sht0pzh9&xECR8EgepdPV(yqlv;NDfSB?G^fxi1cp8O|H^XcT<;P<J-x9{>{YwoB1O<GF?sc@oa=aBRq`4KOf(vMw_8vO(hmk~(9|JfaXmMDdi^gxqw(HCb4>ystKt?@gX@1q^u#`j8YUku(_gu$VS3H;0t-hf_L)&VT<}=Kf@CtNSi=x*i4euGveIFG-aG1#{Uqk$;jAuyhF!x3D#TU+e>m9BbUL{L1#*%=VM8!bF(L8M$0!Jhbzs9oSmYZ~BTU<c6<}JnVO?a(!?SxBT2}o<0fR<IK6QG737Z$ZR(Bp$*GE$?{Lr4p579oHL%VR`3(+CY<^Qr;#sR3RIgP_%%|1>}dD?H*d8=Jte0hC_@rr4(q7RlY*;7*nUWc;l94OQc|4vmoRxJuRhP3~Se;C2PNW`0UY4=hHN5Fg3;*j`vG!GW3WEov8s?o=ad;R6rlEQuERdph~wHtkpE(5^0?isFNS&Ae4mwau_M#M|FNH?<DxtgKu^Wy&<SESjWML2!lQqgp`8<RgYjB#kp5Wb4(1psmE`J(voazAwn|0K)-cR8CfOvP1_tXm1@=8xBj|hUc=zU<c<y$H^elTwG?2Fef{v6^2mAQoCR)k%vKn_0cAQRYv@DUu)1_rj<0J0z=n06*oIxKnr<v>exn~=o~xsAYGWP&E#}6mf-OTK*9fXv%u3Ra6vrwO|}||IIF9xpK5zr)p66DSs9o*_?3Lrx&avEol?S_Ze<B%d9NujdHrl+I~Re>t;6L@2urw*btd{PAN|Av*7)wZ8#n}P37avc>AOn|l>tJYuV*E`{9=xkc?htOAkN|0TFQPSV<_@m4H}sbd0wzCiDkHqg`1c9pkpF{7KQ>X7ZFrtTbr@&GjbO1K4|YN1gluhQG?jW)>E@44k;`|Xltq4L`{sQoUbF{6-QJp4wM{!^B7vVJCm+~!MJvWQ%vj2fkdqux4dK$s?bO%gzm6<pu0-Z-O(iCGFQY7dd#u-<gA!cc#fKmHxx7djf&U9tPNF9UW$5XVuBhb`#L&Oq$o+Dh%l>}N?se0-nyI!CH3EPK;*_5f$9`8KcKBv)&E4!i%LsU;H!VUh?H<IMh9l&*iOY6?6%oEx@;(<NHm7{9HI```xE2jjo_0y@$_pZE%~BxSz(k36%;-LUKQxfe+Ju>5rC&>SzUpw7@ZAlGqN0}Nd&W;oaHbw(yh=NAN|Fl$L;F+vR?P43SA5E-g_%}=BOCg3*Rhs6~e+W;^Og~goYHq5?cd@YRx!BMfV!WRS@EEjd2qeMeu}&O9_3K$Tv}YOh9}7*>5Dn4H_*=vl6rdWdNX;^3!-Ekw$EmOxXt(GB^Ppg6)IDVUh;=JfIQj{&#<auMhYWYPs`(3+TdA{eW_vvG5pO4gwLvI<1`eTjcY@?GgozQJe$M0d9YLM*2*6L$uCJSSO@b20qX<3&h>+tyKWUYGy|?+Gjt<^cACC_WXayzJD37mDt<;Qq)W7l#YrlBEXqv+zOmIT40%#Y&y7tM+Rt^xZoP@29=ew%&!~+e}C}u%4r)lfEtFi4_!R?tcj1gRaj#J&K$eY?<Z{WdGhCwh_La%?!mUk7^CH`Gi(nNN-04U-myluRzeMiDeJ{KEKCzo)|Eq&pd>8xw5j~hvtLpPrvw7*#3(d0ov!+A7^Fj{;9B-)A^}&chxW*2uK6d;9USqxt|^Co5W+4-lHb9T)zh?*zf@LTyesp`&KTL;2=J>cJS60UG0=I6jY<5?tZidLiQnCHg1#hR&B6O_8||cBaf#*Mpy^GEF8TtV1MepGHqugH1{OfpziC8;)*F|t`7&7%GMQ?vOim6@i&0@vVJQj^i^78mvI#2FNCn@}0@kGh8G;M7!$Un0u(au2CDl*+5HvLdQ)%#|O~}2QweTYer&?9fq7^G{3C5=>k3|M?fWzP)!PXtC$)7Z3xKGNP`AM%H>bEnO015Xc1V{VvNPs&~%vA#oL%gjEqmV^Njj>h^8w$)I<UvsnP}qPHU512>k$1<oz50t&JI1M@UDAg+v&STKpGM{Db||pvLsji|#!9|P&Q1hqjz$`{D>0wZJISo8@U{EX>^cBQ`$j<83{ckh7|W7y>$SCbYQyXcX@`0S%B5beWA=TDuOQ!WV&wcSnXHw&orm_|yGS+@E^Gc?IiQ9O;3+96Ensr>I}~Z_7|F|ch9OKufNm$iMvidu_cE!%U&I;%%ZWgWmE=ZoUKWg`U>k6h(2Kws8oK*6x=ajO1>()>tv;dmZU|%}R`kw&wJ_gbSQhuIPnRwDN)TMY@v?uPZ{iiUzSfPCTp&{d<`{zWLrmTu@^3*p_3tw9gb}XaBP_7`z;tnM^p8QJYqovhx1$oyiMspV#DkrP9fS|W=xKV0S7f*`DdNUUbMwzn8{)f&xe6Z5E|I~hJlrgP@Ec7--L?+d(qMS;c&h<MF5DIeIX)xYM*^=31S6*!5>KYT7Zb&~v_p3ty40Fx)SJbvZR89G)T&<MEj{#c^=W<lGazVo7bS4KyYRA=eBwW}{z`{Uj?4}6v%C`G;whgk8hx1z!Oit-!B|aOm-FSqGGSKnvxTw^jUUb_b<H#gert{<(WaqYkQo)-7F@nPO#nvL7kkOwM`eCA))=6wA#kLqoTE82he+d^dgiS#?%NOz3FW+UEK+g#=P1T$)o5C2Q-kkC4HQNvGH;=GJW+0+_WcCPhO2mX0fWUGKD@6dYFXe4<ooM|brmjjMm+>1%#K{?eH!P+5z%mY;$l%_ZT{I>@d%=N>7Of(jYu=DP|RfAztR)^+j6MH45C1?w@U<OS$o(Zm|VStC5oG9O{-fDglk-Zoe^0IN5(`~wKsQMko<9^BEt&gBOhP3^a{0}YkeznHaw)n+7*gNf)c>RaCq0W?U+|QT*GTV5^ts~-4B6c?fIWkMS=WL)B-4EEW5<L8{1D;Vme`3t+F)2U{HEYgAWNRemhoWvwzUT5lk-vs>o2OFR%lFc&P_G$4_*L8wkba5KVQL;jgJ&P8~1rRLjY|?$A#=5~)HoFTU7|40Z0V%$gE3Qta%9fC$@J?Y%HBz3%DI&`6~%c+4=+<f{DBsDnv`hkHv&scM8BE-_NkaZ!&(zQ+n6RQe423)l0~lExBX+~40ZB;hP6`Mu9Iw4ubKnHH9sRqPrj?6E}w=tR~uGm-?0&3_xPdxFo-$e~Ny^bxeZGt594;DKO*Jz?gk9OV_^s6Cy$Ohw1-G9PV2;pFc7@?~QL1>hliFTm<vqP5G3wrS9lSV|_H1fiTc5Y-!W>Jdl76P^bb0|J2Qq&avKH;|YSXiZ^{5g4<nnQ`kJ{v9c$%@BD<)b}l*MAV8H-`oVGj|R})MD{BRE0Ufvot1z%XLDVtrvq1wSUEWjyL!^!fS`Pj+d~k($GxyTsX2e4oNu)JOwdBIB~9`XOQ#eL!zcDDFtZzQq!G^iIY{K&BRh-lbG=s)M-hUD*S+MJ3*Nj7>W&Uw)zbs6b}3cE9N;zDp3K1f8RS|95RY^R7~ECVZB+-f*@wY#*GS_`4w*UHgTJpa3Y-(d=Eq2vT^h8$nu}9+JrR~eK|JzgsVs<iwB_cYPH<o}$~N~cB%annkWrn8AGAI7f?(jSkpk8l{|P>V2Pgpf{#0sY2cq0IT`yE)ccy0yO-&V&^3fZvOGuu<O+GZG8S+;;8X7}x{?WCojh~$6fu3!{F{SIEnJ}q|t9vFL!};i~<WE&KTSfFmV?vr5M^}-nh?X&#IWh;MYUY)95zDjrA-;hQc+c@AbwF6GF%N@K%@`0bw!L&F-t0IB?R(}Wu~0{a+MjZ_QMdG{3|m89QM9FRljy`8xdisnK9eW+gza6S6gpkrl7p<FHz4&n&IWfPcC6tH%BcjI7(yLz29iLo8t*U(j?A<@Dfr$!%kSEnDY+CH?JWaEfD*ejd4%+#aB29d58?Fl>Ifg>YE7cHEM%p^SJ*l!onTMzkwQdERup;}CN3smxw5yCfl3ZCL@=A-BTPQE=}7ZISy{ryrHqfV0Du<nnl_!GX*8+61}-y78+A`-XAt?b&NDWb?!Tb{=@xSzW|JN{&6L@b_ey@Nr0~eX+ly0MaDasNQj~<xqFCnRUlkts-Tgy!N07UJh%v5F%=~>UJ8#TYITQ>SB?{XOJLAI_+9j@5?(`RBq_W$h&DnCOr}npFbP8CF#q}EWA!Hp|6sfG8IFE~_Zd^_2$*|n#8M6f-)!Ziw&Xx^H`@8v6^F&6+2~uU0A-3m~II6)}V{Z51Q$4FYoYIuYf}9>g9M||xgr!qaX#;1cA`d&r@xo1JHl-==w&fXS2mH^ec%oBD2llKIr(8e65jRvyyX2`$>K<|jX3!>-au_xD1nQV6Z2sc%OL7KhgKBKLwP}ehzrG1Kxuo@NcXb-dk%EIHPtkD(yrSsHV_7iY<>t>ycL8lX1fjwBOH2?^|EYrwhwZAb)KfLT4OBz3Hn)m9SAtg)kFcFj!;DV`tP~+tW74mq#%r7UiZ3=MBt&JRQ^@3D)Sea#F`%pA4!MfTgnD{dz^gKOX;I4rhOA^GhMw~Tdw03K^yJ?sy(+{?F_aM}(OE>VrPsNLlA{jX!QV$GY!E!>60=-O(zXMoMkz&Bj6s{0brN~E$CNO+P&oj-UV847u#$6RW5ep+Hjf1;$@uH+3_An*(DSwgtU7A7_NAX6@<jOxalBIW7q;kP#p2b)V!MJrY`%JU>usk3L7;^T`Oj{k3t#XZ31Xg3a7yp--Vz3&UR9U%@dvFY+4m_?I9DnB30a6`x+%OiMOaF<O49!7*QU8SZIX>vJIJ$smb$#vKl7uqw(93CRp4Yqe6$TAe2;Nq-mPOjp&EatV&&>{mK8!fa(w-l9Yo@p{d8hE7yU2SBqDgMIGYZ|%qDgtez9#AS*6dGqlD<8%u@vhmde)w`@vMcf`AN7@Q_>rXRQ3({g8g<Vq!aox6q75(4{pN<^ILzPBy}qk_dFoY~)l_I3mN$5|;g`Z>s$9!eP0o(#1qhixl|!UkRimq$w|*Y4XycpNa8pPJ8+)m4g6KGjGf-l^C>=$?VS#$FVt2sAIH0j94Aqc76Two{m?V2bd2Hs2SlHE~GXEd7s!ePS{63c*X)ZSiLk?C8xA65Ve|kA%vvDFQl))H*p;=yMGHgZIfc+<QF$6e==@3p{~TU6;KSfk<RK->9*Cduhh@wJNeX^6RS+29V<ua>KX70B0^3=5{B8#+xQh=0z_^=3y47v81oF-@RLAX#|EdD9QJK0ycyA^_>u8W#GC~Dhyo*j)E4eW_Q+BtCtp;>dwr`e@Y&#k6lT8w@|8gjag#hd_DM$4QBvZbOm~s4m3mwSm+nAMSWE17EmuNcl(Ne&tMIkVz2_Z9kBK)K7Nev+fq7?<V0*YOs_ZuYAK}Y~3=ha8u<9580K2W{p{B$GryMvwVDz4F<DQ51p0DslGt>4PF)73%8a7tq(n`-i8?YDz88p#GZ;3tk$kVT7(z6cUbmD0%Q_N(?->KjxWAT?w<CLMXgRaj5$+%6fLk|?ubB_8txjUmkP35!3?DE5N1pX=~4gpb9Hpe+Tkv)H0FIiHi9G9dPA@G@MRACbgIunQhSB;puzn+w)fW-A$y&V=`vdiXcZ>s~u{%hwX6B+8dEfUtdfT5WH#YThQu!>?vx<D|_4~*NQq9xMxU3imf*oP#0g>j1w8uf8rE*O%WgCV#$)L5KPf&qF#&UK^&eYQG`v~ezBb%VbfIemA+7?KBXWnhHziR+QHBJDNh@Gee1i;(&@|5TJLn>OTt)>49juto?jVlb#x#SSyr`V#m1@DPYy8d-1RhmUIJopXNbpERTc{y~@#g49P~-*S%u&Szbv2%ES$iOCOJ-N^5+N@o1(a@`GmO!~;4_@aR4<c8$+=mGqi_mI-pO9>7b|HcL;Poz=fqSK{rHdnV1NR|b{=7kj6`+&1Z?-^*T@3Ad>(Z^h0@^=dPaVQp?LQsl5drubceN~M^zOBFzniYG)`z}goj>+L`LnoOO?i+qgb^V=hVY`-%%koa~0oW9Ia^{UXPiKYWy|C7ifRucbNkwudgvP;OM3G@?!jZtJmWs)Je&V?~#HA)=%u-wRApek9kmEKkqTb81bG$l$q`x!uXH;pIf<|rJvP>W=S&m{7AQ8s{sdkkf=Q~s4+lk0d+W<nx31Msd7+)C{ewN2ItPSwD1cja7=Y^CpT=M6A;35AYF@#3MMlyu_#0&VvWz;=>a*2!ep~Y1!Gajclq6nv8D*#~7ycPsb`X}UF9E<X}2r_k6(31;SPuG#TE6#!0x~9PIsl?BUkE?H|B6gBW<L}HbZwJL4t)|5~s3S_mo@q|3ej<k<(kqQdc#!+S2NIt|g~{RTD#^!HeV22~tUA!aprN^4ZFDQ*V;Q>v6-P`3GGefx>Y?QMb4H?YRxf4p^aVr=d4}>8fvE(N=SE8mL`&G0>=3c<0p1gB?@Z|wn-26`b*ij^GwIbN98M;#bB~Qi6d{V;3X<|Jx@`J;-tni?qhhC9Z`TP!uNX63f|R${%NS=0b^=h?eP~KGC1PE!d|$5)$L`w;F(vs_LHZmvampo-yJ({4LU2Qa-P$LFlOOFGcMacK#pN*V@UF)UWHxyN7Jyrhh{q>4DZTNOP}v`ic&}1p&w4pslf+M9ZNE35<@tWo#zw_qe2ia@Hw`pYji1y12fu<@3!e-Sa83b%Wey17W;6(Ju0n<{C*j}ipAoZr=b`RQHuEKygW<>>(v>3N(&Wb62-3@v;1a0l_X7JE$k2_vq2KZnkyfs_2zsT)Rt$JFEPypv%Wl1K<)x^2Bzj$rB#EfuO_HH($!Ubsd`e}Mu%4t7@@u}xOgPS#imx(DnO~ulT+&Y?WPQ)LjSh1u&%GYKxHvJLeSt@Fy%32BouwCks5E0S;OgmumFQ*?lyLjO7HT^<<FciHJ+`Gezby<`MH-e8p`h89JHa`W76?P%v~}-PZ)#3zFZAY6J*?MAIiLSNTY6{Z*|;>Nxhwu*$8xUt`b@-{uL{e-Fs1Iv>=-h85d-@hHwqK5^aU}1BDNFg!ZaU?12m7}^aB6&LeT=g&;?>J$R3@t%cWR4$71unjb5s>2rL-My7SOdGd!L>9qU;M)3mXRdWJ(R8~hrn{qotejyE}~v@n+$6cp{gnhDfr<Zf|-Jt8mbPCX&Dku`|<W~NB5(frKlC^uslkh`*tnPslqM{y-VXVjmmYoW;jP*X$Qq#mKI(t5l9wya5=C{zkQs)Q!s4BuRGo=tlG{!Az(p}|5#if>Dcn(s3N#Q$K?tNrJPf<aDiTX@xl#JWROvUr9F=oNW+FbG1OLS|&}?g&+vC{L)1BIizgEJpYOZIlJ!I7Y@*t|p-{gex-VOiMNqWH-CCFV&EXFlF}f7BL#2#<qY`GF!XmGEvKFqHO&fgJmAQ+m)YS5?E-(pJs!0I09u>LQB4&N#g*C@oUU|p1QD7Z~q01l;W)zOwYt9+i5PJ`q;sbFh87Vhh1>M&$UExAE+=PyIC;CnvyV&0ZTQ%UcaOu^PFXKqF%beT90j`mNvfRg@8pUToe3Om%30b0Lk3&R^6rF7OESBd8yJKJ)F;nb6{OE;1|+BbSb~VIZ~`eB%9v*g>-X6Ix7FaEVvi|cE-EvoPitzL>8SjN4}BFARGX}zbfAJn_5T_fPA*t#83B&>Qf~`h0xpQsx%!A)x&Jr;bU464kCOr+%m#7=mp~u@ypfRopU_@b|utG3xKlbPHT%h!%=!+c-V3u*k-D8joOay{`mA~wM7EYZlSS|y1TjKecOQsGdhfj%g6MAVtb_V4c1rp8o>&}qkOSp{*P5Jwuacj)ORHzwGzJhrvwS%K@JCmy$txvX>i!*#$G*26AAacj}Y*6c%yTkMlmi5c+WkvN!`?G9&mlM4cG=CP@KysbuQ?~npTx#3apZH?GRE>4aYE3OK42fn_3+gl8)S{Jc+~b=jKscpLYgY;~!2RU7kMH^bpz`cw<I{sNg#Jcq1OEb>fTy)=(SW;XEvkA7CVJq0X^65LM;Q`Rl=na*o=Tq|~X(OGZF95H-Rqp<=Vaa-X7P;~foJ&CbIycFAhnyfWE0Pr#+7cq3P|$04I>3YV&kz9iNFtAb?y$pK7xGz~<G?@2&BUg5m9EJ^n8g=y$(|1S*h@XjO|ZJ!VrvTqWmn}^OnL@^!`Bd*w{)NqGUYkl;>0h!33XGT{>ajDV?idz9z69!@BK3uWF;9Mx4eTn*p#yMs+a+A<ZDKJ;6t%IbKaZVQs_));fEl0FJ!Ea3{Qa0vGBsQhZUW6nuC+`K$6!%idlzuDa;^UZU@{y%2Kmzc4II?|#lB(-z1gEi+x&KY%aN~tvzfxs6Pl*00n?FgNHlxDPB(*P~;K-|ehKyYL8#Bii2e7Tx)aYrw5OGd0vwL0fN(jCft6TPC@;M})OgBuj_L$%_WNrMU?hS&8V0Zqd0T6cDje7#ZXm0y=Kx4Ka`|3SMyo5m@OiSmiFJ;42;TAS`D*&8+SrlTRSxZ6yM4^FZ<<BffG)JF`QjNTue{Ztw3SY6N<>@!|QqB-KR;zC!r6g<$xA*L$Q|wya;8AC8=__b{rskG_JuU)bJ72vpH)r&oFT3T0pJOM4{uUET;I#2>m_BGJ&j=I2x|mxz)f1n8a(o3c2guOXA;k3|#4kCS@D;MwrvdJH1`u6s51Y?U%B%%GQMs%)6Ge1zCK!P+6BP3}hpyi`V?vT@NZAlg&?Msm&Q3cdFy2IDU0N|NL&^<@H$+fj0bT3>7m~%G#B4tlM<0*|>k#SXOod%WSnw1LCqF}tuqa6l-%jHmd7GGOUdq6>7c{Es#+Uur@?ykrQ&_Mf1wf?#*o;qEzaO^Wl?NWTgX>a1{x9;xIYh&q&(r(sE<QVhi}+<~o?!N+J21(o?KasmY77cMa<rrPqVh^8B<KU}DDX84;E5$H_6y;c9YxbG6)|$=BAiK-50`0^v##%uYI$`W0I&fBJQ3<Q)*zV}*zJsk1$iZ&VMdI%rd|({6&EmZk%r0<{FUj@IDk8(fsthkc1h|`E?R^qix3r4mXNc=nv?m@M_I(^k8uPDByhbblS_lUVvankB6ANrmtZ3Xxs5nPpAS!b17tQDiN})n!o{BtOKiTh4$zY^L{8eBA>%Y$qhZH|J@i*AB_Le%Bl|$cEebUi4P>lvze^tv%0HhusoE$X!|U{O4rDf&>n5+x6={K}BX}~M=)wYZ&PUn2bSix&h)_V!_U{EJL|`BVX&FWcf7aB19GmZjNfj{XJN_9sDkoyKh_y`qR$NC>>MVLF@X#1w=S57jiZ5}izrD@g#V{)5*cJ!M#3wzKggJ(Wa>=5Dw}|&b-Z_r}aBp~qD9E?i02labN{bkcC5IqH=Mo(bv2p9dr+Ffom6(JwB2iNT`SyYa)~5r#lAo}&m)Eaf>^HN&5a}a-{GMRwxpe%#G$v>nd`IVTwvd5~YZ`9LeI;*_)wxtHjo|uR8b^GHHmRQ5aFW7mkjrWYy=WGVK@V{Lg5fA+L%F5w#PTNj341y@gdXIRpmYvC#Ab+B&FeO)x()>Bx{-)+L(?{YLa;Swq2R9RE9}VlSW=n{7BY`huAEJ<dq^gdaSoR1aE-xM@33j@V7Wd^wHU#4vMwIjD#P93nbD>|c}^o-Kl1JT(jc1svPCB-uSJa$W@JnZa__pxnH$G+U1i-GRJFgCkzP2Y4!iLTE2r=4W45t_2I4pbyz87u#=h@Exg-9lkAql^yv&z07vm%AiMGVHyczP(S_R}~nuK%cVvW6<=N1hnALqF&xERKdqX0UAf=Yo%@`E=5;9`k3zs!N}Mjt$-jEg;a>QqZs+boztP0y|y=;IL~c5`s|Ij^-YeBv$5OdOGdcm%?(`K$-mZG$a`JZ`ZsXtK6w%wLroQW$&|V1DN2i2k8MxKr+EXN(U_zZ#@|b`{A^W-p|Q!;D04=ABybRNcN7Tz$nU1^9<G`sGeppd&o_4I+Qp-Py|`KYsk^a?_N3Ml10M0Z`&YQ+F&BV?N(Xp|Ip2zg8{8?;dHNZdFROF6p5iVU~&eJ-Kp$6y8pV>hX}%<)i2Qf&y8KV;%B#$%z8HU?6e2K>L&)QNPk2;jGPTPqG^6w2X)tgVh^*u|fmns{u1Xl1)5=;`x%kzB`<Wx}lM<E&)(eb#Mnqihl+tJX0AyPo-h_A{PU19$lye(G{Wm9kTyb1cXA3Jz>~yP(Z#|EpNEK?wVax#>OLa9Hv?BFr`XzTgwoN{i-pxi~j;o7+dQ#nvxlB@UJoH(0vC3gstx{L@Zk9elSkb%+iA3@XBxSpY?L5&WZIvJXc>>lj)zmtRSW{GaZe#%>^?Un){Wy6VzI=($`Axs1!q41RB#br@XE3>V-QQ7+Q`|%prv@i%XKSOI-r}5G?dqa_IrK>d@Vd?A&^Y;i4iWsi~f7(7fz&r$K#&R+jZAhVXN2+)RgjAlpAzW?bZYR~s=<Y?VJ<{Fz87{AG|}hWNcYNdZw!-%4m)X((d2oT_bp-vO$zvxJ!%3p^e2Td)?87-A(DURYNTXjyM>d}+O2vF$Yp=jur2ElP&fx}V9n@75AchEb12!`lr{>uIN=82G4V^G-sdAuW*=7svf^#l&zIhQ18r&<5K@k2J|yFtpb4mn`}UZOw}S^M+O*QSS~;WRhsLmD||~TCrVIkQFuDW>7`)bfcEMuBu_kJ1sm;9t~2J6!WH<*NSW}#PxMjWaX%on(1c@w$3$K6TLx+7aF)kat9W4h#BAOXAbO8$AL$twZQK-a^{lkSdjIC-nj6ADmm2@!NgM_4W{ItUe?6JM}@r&f=BJ+%tsZjMSyZh?}H{55G;Ms)Su+QIPZpeGol@8%N;M^C#AO)8V4NKf+(MCG+quQiNJ|tkcPd6Rt8i?0M|m`3Ta%M@oL{*ccnQh$N)ImwQPx7OhdG`e+Q#WuTq)<^pUe@33Q&wHzf?=${S6&msA#wIT`fAHkz9;Y2FEKtXVdWP;~k^34+Ozq4Ed_foMU!?mVz;mAR-vfBG{)AN@nHgq?r4k*}Br6wgOy0ik1BMVN-S=iwJlFv<a%AkRPmDQfL`r|?aSEGp9e9JGsQ15YZz0?_EUGaaIsWu4c~Fw)crQ~O9zp&uTE0Mpi!l-il}fqBg|0{xCFQ?drg8rI(kNJWg}U_B#abHX*?-TbR}0<+D5a-*EVg1)ik6<{UFf<pBtk8{A_C8$@Lf`Z7{5=1uy2L>IFk(fq1>1Jwqe5iFScK7^;#8vO5w`yDat18BLI~55GRDj|;rv6XtWoK2agH$MQ;%7FXXtIJu05pFJRGNx#-<0mE*pmBxcLDVzR3i?91qs~&MEqVqN4wQ<kh#1KaU!+PAjkB2&w|csk7cNCI}?reeogeDf~z7N1k9``Q6Vo?)pAJ|&kJ)su*!aGBJYir>R3Dg%)%jptw`(K-hzBi#cvqLTeT6KJX?XiaV%7}D{ZSxfqtPGt!-jJo(=ZFi>?o^F(3_RAz|A<F4tfg&zP<b^50Wk6H;<MGi}>ij|dF;5u|5mZ`96ydBsnP{yDCoAH>LYNTLe&K_Ui1kP`gzps+J2=lc{?2)gz_UoVr2U4wPI1H*PH+dbJeF?AeR%0=D0%;=r=qxZ#=s8vgR)mzAXqNmnO@>EvdP%w3nSO4=Jzkp#G%L+kglfzD{8zmG9AVKKzyXm0s->%3K>o@(%<goLSF97=o9-Q1&!AjR|x)Si?rwB`050%$`|5nWeEGo!QuN{q4ih3?)Y*?Cue7>GrXtgrZt-yRbHTsI~j3iQT1~kChec#q~k8&XDeLJ-*DOarqD|-Omu^j<3H(~W%5Kbz56HGo%9?0}Aq}|T|i`^|%lN~$*t5n@eUVM~u<>980)*m9CzSrM!Cn*~}6#_?!8COUjvai(=MH=~5UaaVIG_BY^Slc2l1>iWMnwF!7$|Tk95!54J<puseWC}bGW9>A2)NnCBWH3~1Hd;syR5w!Fg3MoYDF;bWX#P5{3%U^rj=@JtX-^!;Ls{)!4Rvnn%s>1wCw2;C{6xv<I#q{l>kpMLRE6k>U-1wkPQAr^+LDXe5a6y8Q1@IA!;Om#FV1QdtpMktHqCG>B&Nyj0uq9+ZBw<3ZuLOxVZ|36wl_Z)qbxAAJW0(fkc`rP3mS|;tqpCBJtv4~-X5XUn&xK6DEa7N8+;vp{Yq=f-Ue5XynP!Wp{|1{qrMs?d=ji_Et7Nw$%3ZF1{3p_A)(A2st^p73S682H26Xq4X65y0GPkTa=HUhHT%uUUD<+IUU_9<I$~p-zFUv0>VZWWEZ|K&@*WsBQSe?1HWloLc#r~Vd7;(XZJ`%Ayz1s39EWugll?Jwc7-Rhbw4ji7~1c6o*#YYX6r1NjRgR7kt)z4r|JTvxpntmSQB3k&&Lp+=ljuhi3(${rEIE6R7p7nlGngHzg}MAD&6b>vM&`jw`<l|KoOQ%c-p98p8$VnYT@c@-^#k*j@$`n?@bZ}+vwXgB)%?SrpytP)<W*ZtQur~Oq14kkNa6c0CI9kT`wCg@haU<=FHS_Ft$@yOlfRraY*wOkjy_*R)PIO(PLh6aCg(S#&>}2XD2c4P~oueIYt{HVxFryRdSV_o<K4&7My6uT=$}32Vl+!(F7CU^RU2ksd{9vouWP6@FvKJo8Gxe2P1hIG4=nzEf)HisGWxFM{(P$tyas6XM0-dx=7knH>0;pvvRP{VVx1$lrf(mJFM0rb9pLJHoKcWEE~Y3u;GX)1<KEGbiT>_X;R65Bqq&*-EgFSyD$H2D34%E>q^8mqtsd0OmNZ>`HAI6@<;(~*@8quKtSHuN`^M7v^nX{DjQEZ#d$4>GIDGM^IZN^Q3}?Tj17Q$cWqnkx$h{jC-NUB$idfDD(XlS=?DacPa*xFVK-1tNtZxtfSsx5=k~abCB{a5SV;}HT?+(opE}54={PjU3F}fl^=-iT6_tx^>kh}WU4-3OtA7miiEO<_s5o@&SH&V&MR!7kc>HYT1U-^XN)!hVDIOXqjw87)8wf6HKxkWN1C=O%;$<LG^*A^3*}Tcc$@TC{boYg8(?;d#C&GmD7`v-g$6B6kvX>@Dy?MeB4Z*@a>6=>8{bQK@`-{L|M_)4k&88({qDvo^TpwG!YIc6?o7{Q>BLLf>P)f>GoL7-$69`I3jvG8IZ+>1%c1k!?yE^R1xZw9cKCmVJq2ct(=g^xNqX&Iw>{q<DmJ$)PurI3CAf(q&NNSu~PSKH^<WOs-`<|acolStdN$b~Lg_)8gZRi4~wEa)S>kr&V5I#Sqmvc2PMSi&+D&9^FF1lUlEX7D@c^<u~2n-^aW)MTWnU>1h2?b6-)`uWPNYYF+17m|9@SuC)Hvj~pZ42>T38yB3{TJWn6z;(cH#Y@@E*w*-b)3Fa_7F@1tq;*>kXeX%AaM%pzody7mnX)FjzL-~Xz;3J(M?3v@(n$Whjec(L8yC=dz@DvWf=L7YPz8V$VgSi5><r3WR?5#W3k<<N8BQ7uEWKI3w86v%}loHt=AjslPumK_)MYEgxZ*k>3=6*kw_*GV5Goe6`Ii3ND1$P7okWsV?w)LL;lmT8}LvuO%%+{tjqyl&jCR*D6xSlLB_hL#g!X~piq*CWB~zb8u}pI+(wa+z3@y}As)OH^3G#LY)e`Lx3=*68M^k>B?73DNaZ!7*t$D_4KAV)>y&jWNSfsYe;%Ng;h6!)97y3Kusv3i9`3ckFsANh(2?*~lpZovI?da#FA`Or{QQviCdE*X<2xS0b)Gt(2m)Eyr66>L9072#kdM&7C)+0<I7ojx_gQ9yLbotzB2gu2OZZOV4(%+%nxUG0$?eZPTJ43D0SR+$p6is)DODqA<XJ0+E>WE}1qB3k1O?MJ!r##C5d)%9zd~;NVI0rP=nv+2M#$}!BL=ZH>O=P<u?Uv2c|yCbdZrJmxk7#?q0Hs+?Bf4@PaG)iDihg2Cc^-B;%d<7+o>Hr^TSsaE2!L;p(C<8kEnB)m=>1LQl(L!Z%9c9oHoaCAK2wsp#$T?*1al#T&SN!gE{a`fm&H=+53h-92bjhpR}}v0&#cjl3E42L0p@KwS>VhK!~>e{G&bpE&W=^8z+(i*P?CeaNI@D+{r<LZ)h7*yva6K&W>R31anP9Sppd4bd7oOi3&*Y;QYif%Sy`}OsyPVVmVT#fl6W{uv&vvqTVkLj$B;C(G?vBE`o>}DhQBrj5}md7}*-sLd>cb9QlF*&Wzbr=q+O?L<^leZEz^emp8IF3F{YU4iC{mh}+JdD(4xG%|2)H3Si%4n@DPs6X8sC6xTz2gtvZot2t&ww{{>}p&4saoCCH75fQGz$fyZrpZu!s9V=@UG$i>^q^MdvRoe><#p*9BmV_YANEtzFB2B@;6FI%$&Kd?fjobTdZ=Pqbc%R?4iuchb@FI4^<Dwk@KZL+UdCN8jy5g!Z@FfWjgE<2lc89~%<V)qE5-kRDB`P<7rZWWBn<=aMUId5#`@G3xEtUf=3x%63BC-0zwBN4#U-c&4aaN4Qd;T-j$#RI*9|1wRIsx{GoXIxtn%dX?qGA>0T!$urS-=U<U}8EN>_0&udno$4i(u1Kfi}!KgfJ=QsGu4kUT3qz-+#BGQ2t|89Rj*n5W1HtD$q=4%i?1!)|+vO1#b<iKw1H$;ADcI0jtPM1^i+QAWKk!f7<yq4pSmI=p8~>01UMDS_*X!EvP;?z$=q9&zeo-juhA}kitjdnvYPJM(`oa<!$70_IEZGXNc?T4+&D6`a!Q@kTy6IU#<PteR6B2h>|;!nX=r`Oi^ME&&MaBH3aXi715*3;Q8MBHa%=DU}g&aH&-cU+%IpkX?!1gQ^Rc!)-HuPJah;g4>c@YG<(cn1-!jUUe1cAgnL2rLj)OgP&LL6NILyoC_A-5+=!7cyV2fjzwMTgN@g7f`c1)-i}sqaUCqm3Uw%n<x|yxkVh>J|sx;o9<fG|}d9O;N9fNXMxQp6c!GZuZ1g^hQt#0&#OKG4vSDFD%fP=b3xJpP#Lpw4_-ca8{g>5QhX211S(41BL50hwtX_;kP--!9;Cs-sOiqx;q`uDYiLvrrnX)JrJ2+}pD{@r>Bi_PrgOsoO^%T4yEm~3`W1rv|2xk-0D7CP+DvYE1pue}$VbjbUC4Pe>l=;%&{*loUb)(a3lM_T<k;UqRY8@G4y)WKRRW>LWTbfB|6gBixR=KXb<hHtcL!htW=2O`YBiJul8q}q6&CO7Yn3<Ptkn&$74YVh8=FtPXn2c({Ce!n0A5FwC3!XkbT5B-VtB-qWCm_VC>GunA_algY*CEp2(s6>T~$M=bH`LCf8I$TKRZ!KdCOHtLc)Yxsv1dl^bivac*1{XpLY830q4;g;!PnJPOI3A~FJO+U{r(w0>(Uktaw?1m}=P?Ys1=8Ya0up|{viI4nUf$(3tsf62o5y)4?VV?9DPYfl>R4I^8xFzqo5u#1cr7O|6`2On>7kGo2m3L%+<X$-M)||dCKGc#)qZm3WGm0_ZNydlOdr=04L|TE676eL*q^HzW-G?5Aq)eRYA3x?i5*i4mI-}(s~uB<s#)$b8g^h)*fol|8`Gg2(3W5ipMaKbk(EFGia5;^*c#;A`Kdr|xl^EMa*bAxsc@@!G6eVDLe8>b!1=d0@Mf$+YpxDi?nqiknoip&h6=VCO1@^UWVRhvh1Of@X_>4OQr6*Bq2vKv#A$hB3p>B1@7LPtm~Kbhwld<+WT@qM0<0&YIb90!Nl=5@6{k+lq@u)QU{HPLp0ZI7uuqV+U_^x4Rj`Y=^Ij5k;Uo@2y@BC}<2VcBCk#=>5urG;jDf8KB(mTfs@-AT!+szazo9`>QSIh#NMjXj7czU1e90Qk%uH8Mh{Qpui(q^xkoJJ(1>1qn&Kg}?gF1U}PuzuONs`QJte=I0zWgHpHJ`fp^%hLSwaO#s8$i~Tv0YGxi}aMR7_dCy<7j3<h1+7XV-(CAbuR^q(;%JS3r=HqE0MZr_1~NTfz*-#sPqFUJIl)_rE?Ma%oO8!agHwjngNec-7>9q=}M%=z~zF>>g8an&O?E>hr6Z1iof;t`9bsVHegB>seHfBggHn%Qe^h?w$(}GCfOs{^I%iK?6uQvQ%dFyD0`}^O!Z2@it`i<XuKgy3UT&)Lzno!j4aA#*Dxk;2MLXwGw)hF7v!DU^gT*Y7{<`an79G=Rzg@n*)if)g=AJ|0R;}?S6Sr+$wqepyiDl>8=8pVzML!%1|i$Yh3ejSIXMazu{eWqpkyqwj@%eZVoJke2RqDSJ_TQqG*pb{qVlV5HlO?owg{HBxk%06Cmo_)xxZx&@JLreU%YrpF))6h>b{jk1OQxd5#wV&B<^kcWElaxQyC+BjPR9t)=djL=qfmw3tS$gZ`|y3JWqXG>HZ!huyhN?#V;!~&BX6-*XME)6BZv&r9Q|2BYDAgf|r&X0hGV$=s~5Pj!vZm{gRToqM3P>oG%_78o9^Uzp{M=JTSJ|;o2h9_gFISv?7Bvhm$HsA%=@$IrZVUNIK1*a(1)L8Nd7+bQmI(#|EU(eLoT(lZS)lhyS?`Q&$IxX!ur<#^=mp`eyf^*Jild4n$C@6);T5EF%4+Qr|`#-d99pjChT~il>gLVHJ)X+eua(4<iWY!4$`wn({OuNGsQJeXU6hwD=Q}B1GV_R2f71zTAT<f#gzMAv1O9KwS_^4@ZSZZC6`3i+D1rnMG%7RtW_Ig*Z0LB0nXj3d@nT3A|SzSFWC*rrnre!%f{V8F>#W#RG1*6?7pL!31uT0#Mr-qwF2R_wpZV9@|lsk<6Jh+{JXD13iyVEZziY!wtfQ4hiO1wDuCw#FuCc*U(c+M0H2tFT$YgK{d}7lV<347C05e!@D@xJRa;sIvfj&Pg*x`BjzdH=rD&h+Bq6(>q{Xr_8?hXHo@K^o6E1gqT|cJ^jq8wdY~eNa8pcXjY?>=X2=AljglgruM&X+pxRb=y06$n?6b?Mg3B9vn&9-GCdmi4H&`EPMm;l)vGwt1R6xUzCn-gE$?J=x9h}B@Y3Kz~c8bibsaQ<SM`1XD_@+E{Z%0qW|H}-)J##1?nQ<$Gv9Cl1@dkE+CwpNLqV|QYoXU)-5Nd;t<(5KnI|PlsJ!qyx+?DnP%}h!9ca%K2$`&Ibg=2=vv2PynZDPY>hU%uo088aA1m>(ns`2^k)sc9<e1BJ#^aUOY$9J8%YY;Ga!#Lc8U`sf)_nt9Zr6Ql$`3Dg6LG*!0WzywV<bUWvSQAk+Iy^QGq2_D99yy-qBv}}SNX}E3fyl_`!no#~a{y)~r}lY#5?RI;6;2-#j@F4QPTQ(Q9`E-#2I*q{hM{*8*thS=y$~F#SSJGp)g1M5d$lm^LWW?(XP18TjXrU%?!-qdDMl4T>JV0SkDK-qL0##+vp}k-;{1dm{^Xy%NO<0_&%vIFW6O=wDK?YnVnyWK@7WtL@FP^{!_Q2021Sc}5=qV1a>;iF+TPyl-bUIoomzz0tBmLinTsVgxKzNToZ3Mo_{T!63uK*4wE7;FL?uNoA{@KF=OgoglCc;WCmy@fEFt;iiao#p1uwWWXE6D`rAU^b`zok(7xSg&B>Y~{Voz?L!=gg1_oKIxiQ{J<(NFZc8h3@=HQ4Q@mkZK0?r6;*NS^|otBgEaDOMdOh3TCdg64z3NF4k>mK*H~ryONGpyRLFgfXQR0Oa=0ye+$*nltJeua5xi(NZlpphFy<o}t_@&bu^zWnyu`8iuR2<NKypc5;!9tKnFEILtb|fg;_Y`k-!G%cT~uzsr7yqh{%dsiMq_3TQdqeC7lUt8ygL9Ta#td0!!Re5TYp6dHoy&_LQ7)<cGSD-=ouXzi+TbG|k29E<k|MC==|vc>2{IvwJZxSErXirSmGxsg*ljf-b%B88BV2~59uJI|mjMb0Rpm(WsY**B8d!rZQhN$V?qSWI|^U}{byR=drSb-+ulz+y)`cnO9w&<mxvOvH472+@{<b{SL|B?Q-WlKk<zIHL}u)e!u=Mgq+;_fP&bgHBCcE~~}KeV7g{b=GsXvZYpjqSdHn0mzl(s)6?|N6prK!TE)aCFdzE#TipYGOgDP{qrZk_!NWeq`T>7OIlMfnap_!U%C?`87ZDa0Ex#OJoq&lDePp%X$$y-zzE0v-MHHf>4UKq_25O3O;x0(*gBfFVlkgAQ9_MKZS4;;A0;-*2MzHh+Tg;NWH0F)$Ev2>;7%>*#tU)>2+gP0PU{Kpf@WlC>h&i%PJ!~!IAZiw)o-`6JM{ce=ZqgPa>~`i`%GKO_B;=sKYwC>;$+zAj!Kp>>3Ig3J?y=?7guLttf*P#{B3yp?k-^3K}Pk3OepZIC0Yq{7@_d2bW{NqV<KEc9+VC=?-}W8drSp+?>NKpY*-_Gn|s3zK_~gd0Ad+<Ej`H4%2a(OXnhpJqEKzx@%NvXg(<*!g;^`OTn`HD8i|y3`Wbo&mMnq&G`8f_uD#fVdBc(|{2p9!Vf+9`jP})qcO3NN&v?T+uk~8x1}!fyXx^O{Z1b{h%XW+8B*;3KY%GB9ix=d*1bh6a-RUF=$M`D6){`LDRMF<n)>_Wi_C^T+isqtDrkfvA&Wqwv-_-C!Rgl~!dE#x9XHU6{v1*Re0Qwl`p?9Kqa~Wt@2|aG}O;SxuOc-w)Ip5ei<QIw;s*h7fU?~^Ff&C|j#tl#{^}HzW7MJ#2xvis1$t-Y*NGu|F)jOtjX3DnHkZF{fZg|v1Iu#qvfEg)G!A5gK`OPneKA-UkQ?5|2$q)wdQ#g>UFW$sv5G@AuZl#TO=@xKl4foe4^2Zf6U*Lq+fG%tb2Nx+~(B>L8<?2^YLHCc+dfoCk#s8&Ry~xxFG`_@o1y75E7s0!Z@LcX?1X@{B=3qJjU`PX!^|g8@ye)4la^dcYX2(D{d*i5$NmGoWvm?{sGXn80MQtC81zN3EC;jM5Vt+=j#E2P<abCdx0>n9EC>H*SaO^@VrRt_H&zbF~?}6c33+amXAQ);DuAFmQKNkmZ0(t=W5;5Yek4;2o<cV$+<p1BkiC9!9V9X)PaaPnMmOxvOeGa!3+LtpEbyglp7W|mnv2EWOPDAzmE;L~NnS1kbpZ~+`5UPl=6j|KMdtl04l+3#5SJV_}7lzcNKR6x?r!aDKU`@$RW;%f9dBKtWj2=|r9F2ZU(v-_QF3S0&SCjGqV<utL4h_r&l1{#ZqdK3vFs4@%29@gaiH8i*oCpa?@vuVmfJdgj64m<3sOt;Q;KHgpQ}GhvT_nTUc}^a84tajNEV4c*8br>Q+Op`4EkP)iUZY#pu3wrL&=VF3It-Pjxfh<O&Nz}@cyskf2M<L(Is1cXKDTUnh8}-xI}{U0scM^^F~`mYX7%y@W-&ycc_z?cCVn}_(6*0A4tID->DDgJBFL#A{ME{iFS6YGpzzIh`VAO24*(q4#l|qhr<y<R50_7krSts31E9c;bTNZXfsJ#9yYXGC)&bSEft);_c0DA37cmTB47>pb(h-9sphxZ%B3W*ijkCqg)80|jXv$(5O63`nA2u4vgs+1t^p}fZ1eMr5UqC5`7dOn6O^=5nN)CY%khqk$_At<TH6H#snhj3x=B0a94tyBc#A5_z-9+X;K=l`o<Cy{T45&C4>qJR1+Eyomit4CGXwE28bv2@nmMZe2HHSfSWdU?*5z7cwxZGDErjXP@tH^QO#T=izNToU(@KqdvSob4az5_p~fLBf3N>_SOXPa549PwM&#3fTNhZdYAJ{w1@rXoB$QR#Vdl68x<%LD>UImGYut$9-O6JrwlHi%lGw}Qcx&byacmMd<I4VYg{x(LYvnPlP!Uc~a_n{xS|f5TiKTZ!p#Ho6V2A2@xN2L_C4|7SdzqqefJitTAI8v|J(CK0ttZD|#34PiSJT4AM=1|L`u(Fdqq3_9U9`cX8+Hnh<+C~{2%E74{gxNFHM;hz2x0(!4#0*U1w$ftY}bqWt`2U<Ox?4J{&DFo3{py$whCNFpiv7vBLUUGk<=Y{z~xW-df$G(LUJ~a+5kB69-y8oiflIZzr0K*TMFX410^)vP#<X~n*s=sT{jAYr?6__43Hycwon?-vuoO}A};2%o%hcYRD6)YkLamf!4RXidq<8SGsXPDSihE`0>7^8-6nIR)3vE$J4U?lsU0*Vk6IZ4Y;wm{f;kJT$6+tkcbH>JXk(g$!`ipEJN|K1!fCfTF{=+uss8i{Yd)`d8LdSMDeD~KSz6S#MASN&LO-C2d}Tzx-4?TrqLr}CHh8Q=y-`l^ftEx}><)YdA?U4VSrx?_=4|00mAL>^ia`vUZ#qQI4ngj}kE-`#qhXTgUzE4S3&2ouLile&Slp5J&Z-Ga&hnU&(>(BM!fq0t{!5geA{pBrFQ|6G34X&E(Q#<1#9s(yL1*Zc9zlr}ULh0P7m8=-DOVqGE~vj%_iEA`IqOGTNizkD!^y>YwvUW-G})4X@bS5B1>gHY($p4m6R+a<LM5Yr2EfFNpVp|p{52WoSm`yz6vI8pA<HuMPKwPz2C-PJNbInAxRlp#zyN`+SEaY9-F3lLb9<Rd+@LxYGH;jeLu%}d)kmPC5G1Q4;D4<j0VUEu953rW@B$BS${kZ_u5+9r||Fk(aO2J5*p-u3C?5USV4<(uf+F~x{bxU`%SUQA2c%sX{GRYWI5Rsj;-IkuyE!*k>rE@_ew?rtt@&->ANsSZo~Otw-a&smsfEwB}!!eooPxDg9!s315u)--^@A+!9Uh6McaoNzpj!SI?ZENm0&VZCqWTo1&pt{Y%*BaH{ustTNK>}@uEIv0B*`H1@QJe_P#d7;M3?YK&m(@|qc=2|-iFDngrBW)hvM`1gGpc|v4!b;UWH_3Tr=1r$q`!=KV_$7Jgc-Mj9rQ$P5kABX(kz#1k#<JgEPa?zkP7@WKprvLDx*;Q@>_AyMsj2cpX8ZJHL8dKB=ivfZa8TPbcDnjH2j}N!$Cf)V7#gKj1w2*01)E6Jxx?jsbQZR{YW)OqSYn*M0-E%eVqP^Req6*qx;Ae7hAEO_nNbXDe~PG-`@;kjmP%*ZC6H`n`fPpL4b9mfO!5BV&OlNmPC1RjM<(S=?8O#o2g0G&Y!=<>C4Y+M4szYtQ5$tsWp43}mR9r>)%fc_;3;DPr1;Lqz*@m&tv+F}9cIy>Z!pPl;RpXq4v_z^qZTrGaUvb|QYOM8`2Y?TZN+)`)s3Nq!`kU=CU8J!<*ZuWGE;Lv&L<nfou$ii>->oKQyr`Q3qb@^2zI)|S!+X5A*f`L7A)Jmkc!G2y;nRud2HEe9t#Rrbz}@}a8FAeVXxMZ<es4;&~0to)I$YAjI%&I_q({(ZKuQdZ+W!Y)S1FWFJ3k1bcD+uCL4PqZ~mb-WxN>ywiOh!m4*|;7ot_ftQVF>(NPw@#178W+Rp<Mt4JsGwsUas_8&f5(pB$0A-hzTHGJHa{n(#N%s}h-nNR@1e*4Rb;4}XKlji*|(5nL`4vV<QcuQ?XQJL7Rb+6bilj)X2VZfLp_Gy(+Y<zHlE~r7(1n!wzQ8y}u`sIO~4KdXU)=^+R%h%b6unnMuXBgY}D(ZRYjU&za90NH2M|Ew4IKyPR?K&1bn#N-WzJQdhdPROBAfdQ>c6IIe;v6PzBgpD5!waIN32o3Ap(S`gGjQg^1x9&(=}38Uv-A!OO<M@X`;q7O>N~qI$09)m=XMYfA?!mtHT_>j>9Ru(X3!t1L2j^`b8ch0qrX?uY>?}djX?+}DR~P?T?44Ill3rceagtU_(|9wmxU5M<1XQS^|_uqt=GK!oyI12<9;p!ri|8e+~IYyNy74h^uUDRO~H~&SVO~gn57U&4y!`iNiIE-bbJgA>Ukq0y<KlTe%~f?5#vOr9HCiqX{wjU2HH2{y+Vn$$Z0E|$l+8BdYAh`$H#aVhPTTM2uQifh<uO>Ac}(Y`wsmoyl+IFtpE_WiplPyJw&RP%#6%}JC`YY7~U{s&GM-zvep&}+y|vHHY>nfJT>kAq*{=oWf$P@RtG6*SYsg$LZ4({PDLz>WkUo)MP4qP7}1R+1c}0-1;ZskuNMP{;>NgjVBfpzlwz7QM4}4d^4S_x1C8|R5M{-TkXUG(VtIc~A$j<n0X@BW_1BuVBs`2-m<}(y3P|CE(ilZ6Y9^SyQ9G4Rp~meWbX;}~;y7q<hkc)Wv7J|tq&${_sq9Zgb;R4M0U?+wBnhmBM84J)eU32bnIn`y$K68@>+uKx+5srDzK)fNXZ*%&qs=|vKWMSk-Aq7?_JK{{H7beFpdhq<7N$h9-ZEYX0+rx2bM2b_@9lf-`3vGKTo_rg>Rtjf=#_Gvfb%<B1H%Na2HqK=cof#@4l%D@>oTjT^T2W>$Eu;7($pY|JzG*E7$6Ayctm2&!s`;lllL3SXcOU7s0ZBW08T7kQhJpLoz8_lfqq<9=;%|Y%VOb5MMp1MhS5Xn3)MM%i{<)QiM*Q`gd$w}W<~Zvu9fp2)QN(#eI9u<6*XuEJm!V+F6!VG0#9SB<)}Js(Y!_z3tK)2R%N5p?tB86WwrSqKu5Bd{KFpTC&|6{#8%d7v@`tiGwH>T-WqS%OBWuLtNs-k*#w&$hRZ|-MOzao8gJoVDEY$!CE+dsV>Y9f0M}WBzYV=;-^b#Vb|*=i7E#0jaYBzgo#5Zo&TIH#4^4P%=u~^FN3H<dRCI4{+S9i-Ym*{a<`|yUgTe3;egM#Wq$Q=`*&Ya;C#eG#E~`#TOJib#^^8YuBcS#{{GuBEwK7QVG5a$eN&f{x%ZCOcc)^zJs7;xKOd6h6{7PP#ZZLsf=PPaE6Xw`(<$SMa-a(J^oW1GbHCLAxW?^pxN!M!%@%c=x8Sy3W@~coq{13Q_y(U<<6C45TFZUKXc6s)v+jNdeKb@eAdh2dG6+1#aXQlN(RZd38DghJcTHy?Y_jLM_YwS}<dga^?)tXxp@bEOcxn^!|j|pw{acoCeH6^Oj3-cG(E_`=c)<A7`+|q;d@yZRlQsP5CQ2Rtum?{Bxx%4j4HLMthd;FEJ)lGT<C#sdf*f^1HH0V7f%pQbC_ze?(b7KNI6%+S0KZ|+FP>(0I=FBWZsib}m)f6g#Pf3nN^?>haQ`$<HVNNx8Gs{OTRI6<@nf#H#N`xN-z)A{31RTvWTP=fr`rQ!~ogbcXY=Zj~o>iucE{;>3Czb}dh}awE+nYBY$2>g-GtT)t4AxBsQw<t}+x@vvbL~xh;vV*_z+>BCfis{*vi2dM5EMQ|h=B!ilIp2nld~gzlmN5d!^6^^dCE9u7Nyl<^bn|~TY|P{V-S3xqGGU#TOnovP?nMEZMI!!GAyRTipso{9jUOc%@izI`b=x1f1=(toW#pLOQV+aa))pDZQDAJ>QW^FYu5mH@M01wJ#o@d82>MvrVYst=F1;P1YOOQR}=fxg+bVGVjW^s%y?lSD_?Z{x*}Q#)mjMkV$qyR>a;l`Gla0~L2gP44s)ref0nx}_-2Pr7077BzfsUuVtgTmr}`o6C-yZk`SPEVd}+VV2wuYHvM%V$b(886VF=i>J5AW@gL|r=V;9WH*FFD29kTon4xI)^Oc1r5ziW_iO(hNTIpX;6xvgnl_+|1P{>~gu*MG&{b8O|z<1hdd6I0|4JY=k-Zaq)Dh{8O(A8Az<A=m=;KUR4r-lJ~&nn_NZ%RCfz0Nqk+^D^_uWx-_<YVmjO*8?Qas*p+&rATp>2Z@=lo&|=^;ONk;B-wrjVsT{y`D^%5qz#|u&;oggu{Vw^L2&F2yXL*kEt>JmOz`)<8`Ni{p;?zGQdej>QG%ty=gfKy?d5{d%N*JDyz&yyznTm_ePJ%Hi$<FVSS()tgMPB4M^B;v*m^(wUI@3%c=Y{uF9y;SYWJ|h@^=d1=37@%yvkWd|2JkHkkrLqf$oKnKg*x0*tDz+>97=%{r5%-o>Gs;{AqC__}Q}T*cEV(1~May<ra}r@17g=FqH{2(>tvdW0BB)u@pvZDfwSoP{)^0a*sQM94M+#CGpV%%nvp!Ycwd%c-O6DE3ucc{mzILo%4`ZorU$qf#rzyN2BQ)w>Y9DF+}rb$p9>9v<}lz<)aYq&b0Ke>vi<k7%}+rV3UB10k$Af6Zc9XQ27^HS2ol15bE4G*@3uAi~r~+U<lkt`=2xzOK&h}$CrD-*~Jh5<MXy9_@V_Dd{oqR^O<FN1OO7}0&Lp(DFM5DW&TujrqHyYH_X256xk=GLVz#$wiOi#50wVH9()`)V2I`U9%IQ#k098cT^fiZ&xI&W#(p<~+fedNUfk_kW*TC-Vl*y01DmC2eDoERv+{ao>ewn65yyoYOkg46gd5t&Fiw{VrmBA!4^ab4<%l6SN7c152*wBGnPb1LM4^wiyi|DL`mut3b<T)D1uT<7+1^1yA3_Obk*^of^SqC6bn2b?kRuAG(P?#^ktso-;9Fp_kL1LjN1Z61-VV|{rW%6hqc2})M&RDb%Cp~heCSBEc!@|Z^ymssYe1Y{X`o-!&<Zn!;m?xz0B|{jSoV)KxMUZVFfD$G4jT_e1Y4F1)uZsDfv>PsPdS{c{8&#kB?Cl^#jJP2P3#PRros&iaU;J#oz>pe>Cj@H985UoJC-M!n-&bZHpGWf(KChu+RXw<WdgR2nF}kafkw@_WJKTdfL55@=S?;Ba7dR_By|pzlSR@+Hw@q%=0F6|fz|44l$^vCE+nW`qt@qO6je`BnuMgB0pWD&7Pi3e1{ZUNk#2g1(ft_kjE$Rp5ZvC~F?TOH>{nRZf)+c29I1)6fBhn0+yDq8Vb%{wJ7Cyq2v=;Md}R2rc`DP4NpPqzE%Fw(i<~Zs471>?r`$%}Gu#m=z7l8jSaQlmjGnH{q(w>)I{>%0xkhf-v;X(YC>`Tr-=^X<2;lmJFp>rCo;gL~v6lCj#2oOcz-sw?UO>~C5~Sh=Nf_0yT!*9IchHJ$zM>5z{Eg3%LIeD5UB2#IW2S-ZUT=0b&z#t&CiX=MFR1X(dIr}ZFsqAm36!%tUD@2e4VJyV!^35;%mw$SO^WYc^V}-AJQxB_Xp-9?HA=QgALi5Mg%z$5h*%fn!E8Rk48tDrN;=`mb-naVs1?R?N<jCquxHXlpFMedfIPvNjY*F}gpoPZW;10Bf^w;a_g{domdGTzXLGj|-3P9EI&=`QH*S{SAe3#WOjBb+R0Y7|+v!CBvu(+ghUSDj@tER}O85Q4pBPK^4cBjFs*K?5$@@nBe9hyI{LSb?$X&ZW#DBw7wKjO9;7ELm`_xz){Vh1hy`a{JTn>|IxT2C3nxC@@j64K(4{f#9@QY%Vgu2yIAuSbm)lbGsgxgs>?7>Y8s9@z_&HX59pBI|-HI66+bgpX5MHHLms$bH8{xpq?*984V3AX;2IaqUi>77OLL2?~nz$sXhj)Dp!)Z&@Jpn(ycY<Ln3eCjmuP*UQjRpN-wvG^c$RgSy<4{^qBX(H+7_$Cge1yB@Tv9)LPQU}}Pgn@uR%~b_!d7<t0)skXU@ugvY#uf>m>aFk>pv8!C53usD%u1c|Ed?a`mBI_pHu{mJvr|u`NrU?WSlCYSS>yi&FXY3R${43)W8yN&k;E7(L`KcD3(HZh1mt|ML&6bIG&nzLB6JuVhQ@N^!?e-+@kp@-wa8f=Tb6RcZN&_S2P&he;E-N8>`O!cTIy4o^)0bB6%QozYkKi*ey?`cXewJSG;mpz@=1_?m5Tlmo?21hL=c~CC;{-OFNadolbyWuK!sz!bD@CwO4YMyXZbE)UHlN6oQO<*^4FmNCay-}t|q@~XrsYa1p{GO7w(tR<vNZACkz)NgO9V>?|u$_A5V33lGnbqE<=wA3c0r>A~iu63g&a<DS3dAIuI&JCUteXGgq|Xvmj^(!H@G-r|;xSvH@9BA=Z5Nx7$1l3&1;iV0deF{^|2z`j@^=>9{X%gNeSnLaM5mAbz%B5vpORkd|Nr1UiX-_HF0NGUvS}&2Yg7II0HIzXghCLM1Li`mOl2k=^I@`Z@El8SC=v7Nwn1;@TKGWo)c>U(+M>y5u^=XSD_q@@|S=zrU#Pz;W@YmP6;lCgmt##VOoQ`tfQkC=A7aqmy6v1s-l;SZ#--Hw92qfUIes`)pn^bz2L^<+XSMf+U?NY>sQJC~(>afRkZ}q6kJsEC@;1U|q}=e9b1*c?&aVqTnfqp_lP7eA$knyZ=VdfmBpNrO1$Re+>E*&0&+O;E<=oB%{D;jhsaG)_X^SC>IpOHkAc50qhi9K>&`{%I8|%&;6u`NR-BcDU3rrDBvO=PM<fjhO6t8O^9US1Z(I6YX_!`=*;<q(8LFJlDA#^moH2w#q!s6{3&x={`H`^aW#>xt+CDZRQ&@2IZBd0O@pZRK3v$_t7+THB}x-235z^(8bN>z>C|W25^9^5Q_TTfMO^ajm)AcDv_m9Q(kH*@puIX4l5JC=E)qzH{H*Nr8W56WEpia#;hL<Z7aB~Y=urA~!=~(Zb`mGLZgz@2c_gzFNT>%B7<`Wx73p|{{j3s-;-eG)eE*3RiBbEfH%D7+-%8x!q>JZGY6dB7K->-b_^;>~GRkRrRe%zi&NJ9eoiz}`YPK~K7<bM-b7QXOOy%*W9`k|n*2#Tu=m+q@{igy57D9X0Hf6P-_%s|#gQf^Ex*v;f?)C$~nHT@`k>*J?kn-*XEoZLw14KBiVdbv>8{htNR&yqbSPmv%w`bcezS5v<3+d}@2?f7FErbTlgwhZZ_;!Y@<ka|L%SDTW5)PxlmHipR_XC*~O@r$G0KGu7K@l(914<V<0AK_BgT6tn?izZS6(=UAPbIzohz<Xhq!OWHdzjRPHN297QxDzp7B^_<y^E~K;9itf2x#|n3DGDYKYVOlI22JqW_@CPk^0XyCAR(YGsF{Xm6}H6*-d*aX~eTD1J>i<)=SM`0E=U4y!58kr`syEVA9T-z>9-^0}eJ?Evc}`F@-h5ziA1o<~$y9jb5cKD+0t@1Zr3PJ3l~2;<N$7u*27J>)0V3!=5MfAFb#K{WsVj;#<<Q>+2Z`Pvv387&0B=4d(<Yi|p>+nbKR*rh+OxGK_J69JK?F1I+_hIt{BvKg?Wo99ytCv{GU|>`AN!3v-5d5ym67Je0xpxVw`pbj!fNfPi@n#mxR0VMk0?$6yR19^cvs{RF2F>`K1=%cqcsUKvh_<PoZL-sD8s+yxra5(X65VzI2~8w5n<YEbUGw{+(zzbEBQ?aqXP;#J<)6N?1wZ=XbYH<E_bGroNPC>IEK$!tatsy<zQYan>tOJfe&Bb|T~_$O%1I^sMFT*dQnVLYyspd(khF5OM<JwiH3lew@Ul$5~}V^&)i!|>|wT?Zs0Yug;Zn7>d(-FB>%Njt5iPK1yDq;)-}Tj3u}NW>;oi9?UTpLqAf_fcXHkzi1HXvcAQO%r^F;;?C8;EjVuUx&W+IbSZ#@<=R3MJxenkt@+ogh6gc8p6=lI#fjf+{<Meeq}O&pK%<D`yNGes!=q>2rcnOqb(5ZPAHS5P0(84I?llYgNH-Bl>j)rxfg*I;e=yckRl!!b0(9SDyE9n5)$nZZQY1zJ-AvAKTZ1a{Pb8@I9!$z4JkLKa8R`Mmo!}I6_NtRO_Ryx7kjcWFmFN)&F?k%Vyv&@L{0?3zZZ%o6=*s`o8(U^=~L%m!D%;v1rNXK(7n;6cr{K0Sa~lZg8YkVi>*!gD2c$A7b4;va?3tD-=pZjsib?qd77FX+<cvNFN3N_Y(cRDW)OhB+!O6IPn$kixZKl~aJn&Ml?ue9O4?woTFks88Pl}jI9PZjqzI}!f*k%9JO*0RUbSo1bTw7;qiUxjF)=hu`FG=PI84N}5I`xQ-~bqoR{neW@ZTFuUERJKiTr&3iSQH3D1kLn=ZDYsz4{mkf>$}+d@kSGhZ0h!(gJxHADvGfK3O4+?_veILlhvKvVXqV;2<%G2q8tFU*A4wOBHHutPqJ*uNKnz6xLZeLPs&`X>`_^Yz2?zf7<EZjP9tvJJB(;^h@BIFw)x7$efHR;3>Il!}pd$l)wb6M@|K=pf5uL`bHSDLaL<334urm!h4Jmh^$dYc)A&Dduy`7XkirrLk5S8!U>^M*^oe`^D#`wM=VFD03W^6f7*{fr?jps$Ljvoy+<Nc;#NZU4_;oWw9?ra+5_Y~L=Q8%=2Te5%9zLsp+2E?Dxt7K>9flBmDZ16t4pUJ-9J+K)TjGDe+3jlManrVjLwdAI{X-;ODLtwS-Wy2M(of*%6CNaV|>UZi<B*x)FWVcn5F_!XkQIwqe2d78B+V(@m|&ll|&=~5AA!~@t<NDql1>ZL-9a&jjh?W#nvyKoD)u4-Mh8%QSKAEH^&72<Tco#Ym&vfV>8C-=6m?>wsq6s=n#ICHO43(_{x1@;gpWj=W3>6GF0vp00RaJKoX$a4O}x`iDm2ExEFynqk*IV5QXVJPUi>|zyMX_N*cdE!lt%1K&k(>(rG8s7n~^T1Rn$AzF=T*CvPDkAx2yQD!i3Y2%M3^7$pc2Ap!DULK~}7_@b<DK6jj9$u&t5Ol5laF;<`UIcVXNU#s&e>2nX28WC^<1cRUMw$k|)&idToCWvs8ON;FJ?_tmSHA3k9u_2tc=cV9$Qo4fxulbDf9|8hMKyWB9fMfyIA)W5jKCRLLYlUBZHW{U*GP;x`M4p82e7cVG<$C;Uoz$^QS7Y@k<%DiAD=lSa3(>rxRyHI;B#cznW{8haKIq;2s+9311-8a2DxS4HEBL|a56r!+fP}K`Pqwmc$J!62LVQ%#Isf6y_^hjpPEIQm+`!=gN5`&Bu^3DHTr^)q(e@`@5{kCcL1~(>eX8h$1g7v}J@Y+ad_YSTe7?5`5-Nf6FT|WKA(7f~GWL@ngnpM(?Wy%(u=?&kKgFDyr2AAm_1qtd(ZSSDQ`0)<+X$mKDl6;gjB1S*!e;4g44GQ{rb}tsHYEkc^O4o~m3m9}n4n-SjPl_p!1*KvOK7`#ARt(THDVPMyzN`rw!#MMV_DE)zf6<#)aT4Tw+}|f@xS3@?_QkpoNQ%;S_mD4i2kTgt5ECHy!Z^_)%aB2t#@>Pc=+&uh){^b>Mxx)khfMsBQW9+e)X}3wTDP6tuRXYF+Q!ZA$<=$I%*x85jsUg;0*qzMkbXpCfI0W-5?;if`qe1ATI$TNvKrXDLwwQ6G9^GSRbVugLefC3=ome;j+GIqeIzmCGBdddxY<i_D={aY!%8{r-UpkZAqcz7eQFb&)<{}1XSQBmPVj(N~beUE2lH+lX|o{RD!7Je@*4W?;T--==iNG&xDbP2n*ju%92_M<@{!d=&(Bf|L^%wGz+~kkHg0FMVt_~(M=c^8l$%9%WxaPBH}LwBV`t(g&4=7^5v6Qg{NTO&T1oUxVZPaE%?X{tOc0mbnVT?GMPAeQVXh35p&dyn)361;c%@?>#LPI_k#*QA&YO3Yer|6vRw2?+n*y89*%Rdb@cHHrkie(k)z>me1tO5BQS!*AUT_Q8HO=rGSIb*Y+YkmP6{zJj_xs?)%fTNx!pUYBXUy3t8U<!YkVGLy(k$Wo^C~V!}a7~5zYy{RTnkXD@_$4#2_DTPo3ubQQmt`-paxv13j0xth*JPW-<1jwg<zaC$Je$?J`kQtIfhqQv>BV-tBaDUFsrc?!Kc?1raeghvQ+x;aKPwUxa$X?ikzWO!}|uv}6zfZ!A9D&~h9nx=5W}%%`LB-RwA7a1wB?b0;=vJCG|O5+f60ZGtO!rBK0Ihu`MxE@%cMD%AUdjg}uVD$RxS8^vcB4GRHm;5agsiKR$aBQ#lGb43>ow)La$S?DKxuyA8b1n=&0Gxu}L&@Enu2aSh1;m+#Q<VSum@Ct}8X%a9GYdoB4bD{dE+I4U=8jY4{SZqEYmS#&=s($ZJMKuv$=@%FMY^;rjMMVP}Tm_uYbfz_XUX3jB%E-7#`QTT~&fF?<Y1JD0z@5-ztdWMIDf(5_qghPT4|Z5U7)Lp9xP?ViD)%C=$Vdn#2MZNuVNckj)S>nJTuSKS>1cppP`34%amlzmey0*)ky#FAe{QuGxkkB-QM!TBGB>i|b#W7u16Wm6)ll=miM{6eiMi(S>3Ng$Rr{*qXY88x&tN-{d0<<>sefu-{b9KdRDT%^!Us*&;L|h+*L{GQOa^8&tQubS+RK0z<K}jGSRRMI^TC=;+{D4=Hl|_@l?+dwpY<?&riJo}P%eiy@O3P1!}Z%H77Y>-uO%E44FSVo*5vy#k&#-WXqtzw24jQKEg`M*$7JE1yUWn|w+2-gIatG1yBLXf@5IG~0?ARC)>x_#VA{b<-`vFi28{Ktl*dGC+QdVda8wK*C&AjZ@z)0n_eu>77x(VHZ{7Z-8$NAsjfM_q9Bn^<F}U|&p~40h43DTnHPw=KDy^BNi6?2XcQ%RN8jT}qWpHldw`R6r2=ao?DQDr}Zct5ibq};w<Pf)and8X|xHyV#LDun(Ayrj<F5~j#mq}30)3CGNM^>qjs8vazr*)Z_rpX;?(0~UpfSroQ>Aqhr_;<~{x2mf4$7|X(6@DH)=x$WC!K2FZ1>erVyA=W?c+(}FK%}Aom-n0ocdb9nK-`)nqwb|!^}JU~>Y#S8&=LTElZ(uP0|veBf`kMHfh%EX2?(a4n<A(+QczHoL|ODZx1IIH2)|*R)H&_%w(cC613rSsSlu5&bclb|&e_8#ACdrHLK*3ED@;S)A7b69q^|G*cT!p7^R;UCy&J#o#euw-B@{u9^Ds)_toMpyRaH@p*H`<|*L75QA8)O@CF<;Is(YU2|N2k!=h4P2?}HxOnw$D`ay_o-iq?*X@BQoY^Rw1DTQh#1!<T0^`u7sGsFG-!XYDtv_2Tr1YHCuH>%3dN1SSi&9UMZEbjzXKNZ|wLIvzqx4{V&D6ciNF1%K@K)Y)iUik2?Ld-k?-F&*@t1CsP;Ur;F0A5wJa!eMvLG~(%^<v35J!(zN{GmN)8iQTm%RVelJQ}j*MvGLRmY1SPa9QnMT)%u`6Vthz!t=}u}Q8w`(2?vMjvLq_U1Jm@wb2-BJyl2ZHio#I%VNaxCr-9Z^ThQ8JgWfE7v_Hw2@X@!VbbT4Xg1g|h`vcPYcdK_bEHUHDGFrx*6%`frsi=5HJ?+t_t;-t0p)a>(>dA7a*RMC0mK@KumucwUoo8<36BALxgC{Bv(L@A9dB5wKei_FaBLbsoOw)$a8jz%_wWiHAt^2M{^CNCEMhi4+!ca_c#A5sqXJkZJG%S|8VcA$57K_FC1zk2&cSTXm4WhyRys_kl-gLv2I!NJQ>S41SV9A<N8m3W{^RA#S?s`sZH2(2ePo#|*JBk-H21|F&;a1nd=!?+~SCzxMn#<&3;k@&FZEC!?9mlkN&JH#fi}MT&dOhnp1f4UDC3LNM0jJ;eOFcOJ?O=u;o$B#9^pW$bL-{?2kev&1cMiHzv|c~@kFG^dtI&zjQHXy&=)HCSSNF_W%4l9EL6tPJjt6;x#<fF-9M0uOAAHcmZ9UZM^!cESUQTz>Q<`#NY5HwF)3I40>9jGk?B|ZzYOy|^))m7<SR0PRcJ&jhKlBH)%uXjd8DnJMS+{#U)h9YQYwU*<Vp$<>6gKFAsd07EpRdMn9|z{$kT&K+p<HJ=e~%chTi0@TvMoBB6oS4YWYC3qN_M#p4Ig4h<*+!s9=s}AgG2chp>!u*ztJN{gQLL}GA{kry)s@%5_^xN^)BpD(ME&g0!mcvki?QiOg|qojud&|d6wQTE}r{cBaWVQ=8RcB6z^4sFdSXPJ)`I*$J4~tb2F@(YU?&tlnFC2v&AN4n0_df)|e}s61~lZqfk;eMO}(RQ54m>V$d*5_wZ)YR16jd!LDUfbnqT5ME6qiJB#+Jr{TLAU);S_1#`e~xS1VVWj*uZ;dz%?tY(Ym*P$qiaxl8zp^1VUv8Sl?clkNnfF7eT03aTciR9sUI2_FrJ(E6^fryhzP=)95Qb49+LI!3mF~|TT0wOR10D=Hu(kOA<k#d(Lpp~26^~Ye<RL4n?OSxjEP>NW8MC%-tNA30i%#s71j5hB>t8qZGqbM%vHhOJxksfjr4*GPWc-5dJQK3mMdD5gf^^8GozMzGa`sdW?sFeqq7L~--!bue(Dw+UK_eIGnq|&!(!EKvD-+BdVY)uo9%LOL3pA~R9PP%Pa@#R5P#87#5O&E&>rEe=^vdHjA)$j(&)gGq-2h2TlFEQys9deL&_tkcqz)ObOCX7wc`KSL&{xn2v$*?XGoICc1Vyin8Tj0;KK@7GZ08uVgJ)S?{l;UJM7uqo}yAKpd8WNc^u|_pB{6i*)B>8raeZu*iIY2ux<y1m43%z+mib#G!xw95!g2fnWx>VG!upcjeFFR1eKn)T^$|-PKPgtGR2|X4{mAznpA(%mDKsNndemjy3h*@mU>RB3%pwR0QXhs>}YtHVncTGIgXiDB?+w(GQdsv_e+IZcHuQRbRJOtH(N8fOuNhE$jp;D#jDe!G$cymwV6|9U!hiitx-r4F%FZi+H!Qe7qVAarWI+sAf<Ycg#fy5|kWzRU2n4u>H`9w8oo=_e0W?G?L;vB}~XTjX5(}6*oif$A4u#GzQc0Y<cFkSM`A_>$%ez_MUIkC~x(>X{1OBl)fX8jf3F;XPVUa{!Hqa;iwt_c$A$zotQ2-OduP$hI5!u*X~dC268mj<aRVe5>Fpu29(u?-c^N|^%JR8_S@V+DjgQTqTl3#zCR=u#2yYG)#j0DA)l#xMk86EP+WP9yg7%(nkQ#aV2s8<d^1;~z|H=twvI8K@9I`F&YyJqGPQ(>%y&mC<v?TEO=F$`#he?TK(T5mp<ffGCXUnGpTJx)g@pSlml($BZk=n1j29L8!lysdS|+F4-J(80Ou+@%9%%TDm>4D2Q}7UM&c&ekF@uIK6ekmyw}(iaJX|irnKk)_6$YSdniYn*u?AZ6H#KOLEYHzlBwUd&LDXya&XqtjX|rY0s`^6}kry=TVN?bOC|ypJ@P0;{l343P1&zKWeaGpl}3rW{qM9N3Kwm;7Sc@VIuh^-h$_<*YCFi($f_e76JpUPdT`jE$GB~L1sJjGL&so24qHfga{^tHQ*=0D~PO7W@Sp{Q$jd-UDjlNs~6N(p>bEtR4j3IT+9To^-Hr5>A1k)V*#bjTB4BGjm>ncb~;CQC0HSDO|sfe4S?k1On#{2Mm-t0%Gn{x+$j)<a_V=K-{=cIn_@0Sj80ZZLRhdCYI)!Z00h_Iv}e<TBA6G8x!Q!%Zu<LjxB8NS*=e{>9gES_sUea!W}`2ws49lg!qUR*7lg?cxBZ(hr+<*Z?sRt`;>PV!Ey#6b`5eMvkAe+eiE2j^6Sv=!{LvvBXIobhXf6fkKtP3nA?(b@Q%cR~EmW+ZyUUeC90n{pHte)3=X>~QPcPlOuTFXtAy^A2ENw@bJ&WF(Gy3n>dX3886?T*2fY1mc_R@SWf$5X9gL`nbIme_GF0h(j@5>nZqd^^%Nkv<>-iuSik9i7UR~dQ9z0<S?0y9=Sv`wAJu)1EHX3_v{N_-{YWzT+j%fZK0|AMF#+mjJ@5*_zXv75H`>ds*gUvKhi0eBaOKQ0oz^(-!qQVs!JvQu7a$0($JRCDe?rSb`u_sa(PQVt`j@;6swT<5UBK_n>GmMqYB0$}~jgwq*FI0!A;xa`mkGSZl{kFC~4C)#}4e2{)-5uRL*MA6aK!NP_+Z+ZlmO<H1At|F7nmXOWvJA%=5j|LJWGE`;4yWSDFX#LT7;}J^R?pW|nd{?(NDs}1f6NpH&f+gR$9#ZF`lRh&USs6lSGy!qn<@chH>mGvMYV>X>zvvt+3{Y!&)cBwW(1<TAyciGxJK%&mmM#iZ@24jLcEQu;Pd3LS1VhAtHAzo6{okX^i2oFWlxlA<rKZDO3^jOG74EqXR&CYdF+^N;ut8?_09jqn5$_(WMq&Y{K83yugepUrpM|%85nfDDeWSlFEq<@ld&{w@3#11pUTjeZZ3-QT>8fn(#wO;KVnJeu1gt1(wS{b^az>P@vP>72mM_8xx%ERgpxo3a6G`_f5nLU4DnUO`i)d4JNBq(c8cz-#I8!UDNyTtPA70BbEy@GYSX`CC@=J7RvPjKF!uH;Ist#Ft9@{0o;e|RJrfIE<kiuM%DI{k_w|B6}YcVBfM5-2ZboZN_y#qs?<vLM8FJ3xNFlE$(G)#K{WWWSny_dhWWjfB7_nTe&EYR@8dVdM6{KELTvM74R1Q-<xunE3bEP^PZA%?7Lj|ZY|(it`;(Sd$4_{u=Q7AcMX+9ins{iM%9k>Ohe(@M$UJa&8^urfN>wl{~E&2M}q{0QNmm+Jk_k1e*cWr?5HNCHkTndGkDX)S4pin^~bl-E0SKy^;AA-P+8Z2m)6O)JWWp%Cd;M(Rr=p4%SuxT&^I)&Qj1O8wsVZ#}%qwEt;G<8C56BJE;UrKWp=H*KdSg=6fqps#^>24&7&5=L?RBFnDWQ@2Y!g_F)MYzSC{vO<*(fQa0|9@K%6CN<04&a0NhnAPUKEL>)h(Eeez7jm7rY-TF+ewrOQIM3V&!V6Y@M}0Rd7KBt<%8^Pbjdh5<Ko(jD8+v7pdZzHJauYX|ah&nE>x=I}X{rQio2c+ctB|3JVR(lODv*RQ%c@;h9H4@r(}^k_HSCqK?~}XjY)3n+O!--&OTZr6iB3jv#O47S*2Q>WO&{oi1@bSuoysE&`cX6Y2+_4TbBB9ZUaUQFd=NCKz?ibL>CQKQi5L_eq_>GXMT942xs<$s)sVPv_`pQ6YY_5gsMu-X=L|)$OwoOQ1tiheq$<lTzL-!GoWPQ`vq+2>ly_vwY4T&##V!d!nkE7gMJjoZx!(G4VwG_71PtjJNA=jd@#M%7D*#txL0bqIKz+qrq++DlhU;nrU`$atT7kW)9qs@xnP$t!N_zN92I`!!0I_DTq>`?3V|x7kbVvuu#P%epxhsgTn)|_R=(eG3KH)^F_5v4h=opb(ny|QPOZxbTe#KDK{DwH|ef=#%{c6jm$=n<fv1MGZ3RujJ(fb+7u-X3hYkta^|0#gq&g6{RwW1*zz-j(ZOa?3|h(n!VPH?L`q>y?6DqS5aSxLg5xI;SuDZrG<Z3;y7^MfC0L~jwy!g+?`)lk`&=w;_lgALUmrHs%WG2&-3+CZ(8IRMOv$~yqcal|7%rDrPKs+*rU=#v(Yi3tmccM@}miZ;a3|F&_t@MlI$qY+dOR=9hdf>?%`2o<tdY22`n4@Gl&<551Fo=hCq@!3=n)=8izRPp;zw5JfZO*Dcumk}if&l~@*;?N)zK8jI9*Nx<fHUxuu?ZbQB_FT@VcBcMq>WJ@bq=!=sjJ{2Ynl;FYj$dEnOIxp$|DI$o=Xi@#!}A6JwW1Fb`~^!(J<DV_YXL}!mICz;7dFIE+@SgzMs*1)B3N%X9A?XgO4-|&ZbPxRwy3A#-b2GX?Vfb2gSc&|?35#{P2T>GAcAn0;Iuk*q(9;M0RCWCws<P0YED6&5)0#O5qHt9`!2Zsd{DA=@q5s9K4POf$Oo$~`iyGT)63ISOH7eEfw*;P?z=Fo_rv1U-Aiu^zxlS&qc0Y&oK>)Bs|id=8{9%fXkhL&VM$=#aDk}(V?z(sWOUo*<US7Kp7Iv@_F#;FVZrXO-GW<6P&Nk8c&i1Ko>`9~s!U2T`?rhY_^mbW13J*%QP#XU2HdfN4Ck#330zZ$9Kyq?fUmM(@u0&}<5TWfgs_L4{j$wWRqXflX?U|@3des+GA*WlmogTD3I;A|9%B+Q7I7OOdvf$mcZ`@TDERPN9q~X~njc5tD+PxspI}IC6ubQKHhaUI)$5k~OHFV`5C~<C1nnPT8q|Ql+gultLhVJyBn*hWo#FB3k7C>9=kRker_&ZU$U7REF1W<>3GiXO@bkIIg>(riZTd5D6WYtHhM_Wg!h-BMie*z6cj~`~XCtr#bN`u~z;xS)@R5Ar-u2WPqcxpcPZC}3V6}06JD4#LvmGo$p^3d7l~UyK<II>>2LE-A5=Z1%b0BwE=hody-j++l6WhDA+sh2Q8x-laqYA?GYZW2CH*fM1Lj{Tm-)NOs)^77WoxCkI$m`fZ72F|dN+NMUcKXd`0*%!tLs?hg*K+6wSfa;>R=J~TEd3)(sT(|1j_d&f=$>j_B*=Y{RB14ca(&xiHORr{$92|tvKnQpq@%?n&B}Xlbpi1q`A?<@dmZV>BJ9TFEe20H44Up6$z?X22n)@l1~t;pwZhXT7-K_t+Snbr;-^QOjI;+_L4p5U@6@LiPmUkKY#V{BlY}*ki5cuwlPJhSU8#udR&V7{Zo9%_^@N_f!p}{vS#-zfb*g0O&+6NFEJXV6xMT%xksmk66`=+uP@)TV>j~>fK9d_&A41!^vssIVWWj4d4ppIuA{Z4E(lOT^2{o{1NYE#}zYt*xl#mAzld7%=zn!F0)$Tz}AawH%T&8W+4{*2d0f>O@V55D#Pc@A>{cyjcC+dEMKffMhZ|1-$Ne%KUzl36a$-I%Zgq&$%*niBbyW7~wp&%ivHL>P#uc-5saUx|Nsy>|o*X6GG4SGQj+$|EOU_@vq1!Y1J>>GSyTXfzCq&fhKjc%CNo@8jVDa>HFEXic&8SQ6yOxz)-pIT0?#dj)_#gP3;!AGoLnE;1mZf!nTmaw1$iY8_^(ZXI1S28`h0%`!5AB%Np#D;h2`y-&)z^n2fgICQXMYq-fFm`3Z$m^1n?IE-Y5e;fJ0WHMJ0R~Mst;Hw&{sH0+@8JQYBXwXgtb=lD|18{2tk&-+Z_#SVyFp~i%BX<R{#SM_M!}e-3Fuakzp}@CxD%+-g8v?f=;PE`pvBv3LNY=Jx{p#CtxRs4Fx?i1Egs{lVm+JG`Rb0$)5Y>f3_>%)FD%Rdsw6jUYz#CJVCSjVO{9IaZ0W4pE!$T#R9CFI96Kq%EXNfh4*l6gL4u%)4A7{R2znGd!C`FnRffOnAbcAVK^V3;d#JOh+R-)vH+D)vE-aoG!4~W$@k#SG<?j*Hev5@gCv8U(39w%9f(yFx7hN>rZn^AI4FNh#0AkWqu1@Dr+)Jz`0{Fb+*jkb3Me@L78WV9zW*J95cEO0Hg;3<Ex{zNsz-pRbT78yaEjO6~z&Md+RWW{DaM^|3d@~;U+-W!*lK+5ok&BxTSF1kFXT~Ccc3+EKOV7Pz>ROD1mN2geIeLoW*${YVS;g+=4S@(aYNdCc*MdYh=oVw10Nf%7(|DvXa3%7UThwFwr=TSB;L?!GaZ;2Q6^(IvM?AM5g`!Un+YmOf(4Xp8N(2H)fF+Mm%FvVu(Yg&WEmAmmCH5!XjB~0KC$$94h64ypGW1PO4yewiM+EkO0grrrRr~U9BtCbgCJ|LBgiP=cMME=o;v~SEAq{yuI+=PkOX}G7!Ol!CPlSu2Y{{N$Y#hrP(-zA{bR}7U%y+6v#VJnVG4J<Mn}uy$YKML2)_Q=9r`AG{v6E$QXCtxOHxE4GKvU30&%^p^Wn$*ULD_hz_^9R^EyDJUr%09DN!kGjBD8dJq)!NAe!-+oG4`~-;oi*D1`h#{8yfsbN(+GGj8+`{Iypy%|1DvH+pj$7TpnsU_eIJB87mjiXTp{s!mrcb756;cqs5xUc0ww0W+5q?NW{LPirq0aGST64URIR+6wq2C@%zhKg66gZUy;=T#}IIQL!B}%89kyb+MVVLTHy!(9s2B^#sk|J<}I+q%I!@%r~fQPd_`4v9Sg9mh)X*miUG$doz(FqUEpI`Itk?os>cSDr}+K^`a718IEf~0*&b7Oj%HFvzcqUz#2;ELK%}f%QiP}gSrW@S03XMgVL`%6J&g&a#gzs!&U&VU#mj+v%S#cnsL5yI>Yz<ULy>W)CG+W60%G&OE~HsO+0k^ti>vY;Q|Q7YFvb|^CFZH{%Lf2oF2)lwnb+5^=V=x5bCK7^hYiXtxru&{&%O`M*WFG)#WX7X@kY!OtuZ5@9L~gC{NM+$VsqI+PXM-)d(+A%M*#HXj%LTiRgQMa-lG)+Tx@|}{%1Q|bP+QlozDW^+mWK9p1mlr9vdMaR0nsn1e)<ca@oj=61aXRr~zTA9ZY&j5xuY|KqCb8*61S8C^p>>Rak4+VJhGAVZgfrB5?|3p)b&**gzx}MLz)|r2zGrM9C;8QWD=PS#=}6#b!&^mhW<_v%^;mB@Z9`gM0UL4E0+pYO&S1ayd1sG*(o0=*$Pf$h~_ac3PV3Gm1f(<rEK_6sX5ZgRe)8jJDXgl?6vE3N-<VIxV$PV03wsEqTVnT{2Wwp$0PrwPW@vY;~}u=pUR0Kz4I@J6l(=8C9FwLH)Pa%O_XqM{V2374BmeGy_@OJG>7{on>+Q_3|Y<uZ(LOE&X~>(t!zu0H>_i*;;sOgI`&Ai{+PIZ|s||K|d<lUSjGQ;}cPz#?(f1;k|&>oM#TqpJLRh%f>BrSsn#F2-3$;`@kA!*6zTwqpK74$}S*G<SU0C{W^Vr!;)!=kxNja;F-^zgKVgs0E<jcR7=7%Mwn(65`&N0j1!&R-poteK+~sI`>5lb%0yDk`kE`6#afy>vuZ8OdUUn|DfbcMpR*Ko4;wwihq||5tV02}7AuGSUIn7^5zAuFGGZjB6me+CufC`B@WC>$yFI*NotGo$Ius^y!s?V1>|51Nesi)Qur|}eEeFP~FJahpQ2S;K4rb|dQwLXf*Z5!=^rQIUWTwvTW|MNpp8PD*M|^;97%>dq!P9NrF35on+GF)B25IEa;AgJ$HhZ9>fg5^Zc|p#yGB}7PSL0EjZ1}gxc%k63lB>|twc+G5PvhaD*Elac5+hlcb*%B_1&0)S3fTg(SIK7^O?mS+0VuSWQxN<@sGZ;&2NNk@@2%CS#TtP4-aw$j?0h7l+AZM58%5gz_H31ba+<@yS*~sIqW-y#$T#Ue^)_biY}yuih0&PNwN(2&R|{Y%f@u8AVII7SnVoF7b!hPSDrI=I1xO%T-lo%@woGDuLla6#n0z?wxiN2p_z(3;C)g<5Fmz_rw4;qRO0h)#M<qz+aFlx_`F%$^$e6$sL<Yt=P3h7!k=@@}VHk%KyCSf9DG@=#ItltJHiIz)^ooL;IYeYnlqRF%mjg+?7{^E8klm9?(B0B1lb{jc5&fkcfA*t-w8=txa7<k-NW%l(O<aH~P*XpH!qrhcfgW+8<^QOM*ypSyZEpZQkTf~uU$3H%rZ^6vFLG#InxkkNz?l|sq6uBH8q?5^mUQHU?cxJ9%fDcW7K1FMa5B{Hj{1=5Rm?xtr-$^-=mTD*a?T%fb)!qNLOJIqQA$p{w126PxLT{!Ux-#;MS5?Zq@G$*r<ujK%d|x*h2pU0QHOeoH^{p^PF=D7d-{#6`*%NKs{9h}zo@+9idBqx@NL7Rx8#;Oibe?TP9$D|ubu~_uz<C#Gtn^IswpNR4#E@@&}<W%>yOQ$R5#^K)0vR<QE-`>SjT-Tj~&BjxS$z28LDl6z@RFVqQ$l1fIc8Wx=^H@x^pdro*H6zzR*}%m@&#ze!(s$l|zQNATUp?)V~MyPT-t-JMB+p2~HlPl=J-;!Cz8GZ<Jg0@2_`7jNo7=pl*xM4e6`aif#UOeQ5?4-lPH!r~}!=#-|y^|G0xb4VD*|E98ujaG}0<cg!t|pjHbzSu+E^2Fb{vEA;Om`EGT9`4uD#baAToll>q%7oYridLeP0XX}{(<of=+jxw|`vtw&O?3pm(qaBVZ-%{u8BPN;(TZ}Upl4?u`8oG<M^4dZcMds;&Qz8dz=Z0fM_z2e#oC^s2<NO$%!WUiPo~#V|^U-Z<&E%Tg5j8=_S~+iSXXq4Z%c4@58Mo%lb>glwXj!8T=pV9cAVk)?f0;62Ryh`c3;>$sz<st8?3nrSS*f=4kRHpzX!Rk5oR>V&7GH6wI>|bnDITwnfV~q0#O<CyIA*PoccB)}eE_@iVD03So6@<b!yM5ZECA~5s6|x4T^`3%Bx}L6yQ-?Czjy?FDz(IO9o$Q}3BELm2-ogMs^FhfXyq?aTYz*Ob%G7WPl>j2NMG5@1}<`p$?KL#8MQOp8#sSxCoN4`liq?t4~UYe1B8>+#41P;(YahezAg+O**{EP;mnU^5!IF>A>(P0(;i{Ss<89cejLk-7=)7qBTnAzyO@iyID7R<U3s!0dd{Wmh#)~^SZQW;00U;ihd?Pp1MP;KN=R;ikr{M3<Yg}ucSA{)=gyf392kDXENzm(c@B93UagQFkgj2SOgF-Tn!T_b<r=AT^AVe7{fQo0H;5LH_@v){-VH1`E1r`7!*0yx-ni6*-W}17rZq2oFY9aKI<|nYmoA+Z^I9h+tA>i!j!YdO4R;2p`W!oJwcFDwyP3AcEFGqxS@PNdAC1&{b)gw=r?giYIydML8VM>-JE^OpurpCbKmDgAt+SmiIAiHxk*eeHZ<g~B(`5exqPA>G$IkV3g)fJk;t49NkU21!QZTV_A;GDc^jR(!Ve0yXZ`~}^zhs>Vw2j+lX1xkwIvuB!H}P@OFQ-U(Yn956L}`S{QAs_p1MN@oa)RE+b+d4Wxo;T}&%>v<--(H8w#&>EOHU}Scr+YL@u6bIN5LU3KrVxJ#JUQ9@<V0;THC=iLju07N6s2v%HD}v`i&rVB~(jQvcJ|^y=-2L>PgF=N{PdUG(ff@i{;MAfGtNwY&mibqB(Q#^>_pZ#k(KE<dJHaSN&o)yI}u>N!d$o`!j715Ga8gCuqZS=o!E1lT{(l&M9#^R=7#W{B#8`)NU{7ZGw{{ef3fJeMC~D>kmFPj-0GFh00#pRdb8HnX}jWa{V4KEl^T|2wl1$h4N{r7!u=l@|Hp5T*55RxNrGkW%J=(k>^5eQ0+K|R?m3L${lez7A)vhftOb*97mR?bW(-{ykT(Cy~cej{rRO{NV-FAf1CauvygKpIx(&_6BY|T&Yi;=|728BMtZoZGdLjrM@F$bg+K>zDf&=9QenW1Q#81Hdu%mcB6v{`FfZ;@9M$KEnkp9yC(yuwlO9lGIdR7=n^*#(mGJ638RVL%I)VprUw<yT02`)8MFWYwkV@;yXl{nglZcEZMG@bOvL`r`Thz4pvKFpzC74JNK+Q7w;;aO4dHr<yGE8be-h&$Ze8)Ll1{coB3Wij{cNg=bV{Mup?gjazj0}h3(hw?k*P$u&&624ZblWuR6^NVQ)O2r7v<*t#NLew$urWlb5kS$Oa>FBa`WH<&!anM?+!r{xZ4${Z@qEBKhEZmPO^OZSd7zX|6>fiRMXE~?)<>~l<-{kxjn^*kzu4djQ<K4YU}Z#TZV>#P<>^>e<R-vE^bXY_*UX1ytGyAe1?#O#8l56k5WpH7gbh;Z7*29T#`#Z|S=H-a+)={SYyKpw%1~|fWp=a-E=i%J_+l-hpo(afIO<W+Z@JPuo3wD{Y0VU76xT_BYKn<<Qp$caD922M(SZi)gvnjzyjB~(&L_P-f9CE5Y&X7c$4n1vXwnrZby~zTOB$5=@qnI3eWJMKr)yEG8rtmi$|XzRnan_>C%b`+t=+4Xkv4I-8lPu<kg2b(U*s;mqIK!#Wf`Ck)8WcEtaVjf3TVEtMat8wnmu5wmxR%+@gikw&H7JJP9NcMnG^j3Q)aXYX>HpqHOGlom<_|5fKv*O2+}tNtV|(|@7u9@X_zfgra=&FyPSV>%9Wsu+KAZO?~$gDkdAiJCaAY>V#P!b8iJ303fT?4sKwkoi`zk4-I$Z)G01{)<zri1Z|{>kuCu5I#EuJCCRdEhCkC(bA-|Epfwe}VV1Hh1%Sr5x<^2hr4)~lD8l^`u#IglkYei@?<?nM3FjmFC6w{%I4G$FHvhrtV{;5ua>PC~6owSZp3%H#DAiPI7dYb!2BS`d8e672{TXZNaaO&Y`Rl==$xG~)4mIc)ZHuh163rl`*HYi~=-csGy_4gbI7LPkjV(KL1J9p4tYB+1akDgT=jc+szT#4rfJeuj1!1ib8?=Mbki^)A;k7?rp0#DjprV1+}i8e6&1i5@+ivSCRZ$xYS7hxlOAPws@s3S;7RCOnzD!0VqO3x<;e4N+Ao$OKBN7p&)JeeF6r^FAXzWFttg@>1K2BGd`A}4m4t>f8x_i}+zlasM*ex|;5sQeLvGO*y$q+Li+72j5S`MQ*yaJiu~1I7l;^y0gxu8;zh3{8~l69FTa-+y#7!Wq>kUmv?k=sQ$03N~DvD7XLl?7gcB#Hrlv?*@jEj<o_7f_Tz7&_?Xz02sQgUOC;9(r;H^Fk4VI!G!NW^7zQT9RkjFbiFF_Z8iKK39jz&;jS$>2%1B^BV(GznPU|-V||w$qWI%N*%<IeLkEsGD&>*68@k}~1>I&*L{+qHpj*iP5DlA>+=+mOOo!G19Rt%tLCXEAez{M_6VQh8CE6|q2~pIy3s0iE|14;^!D6;&6v<|!+AIRxGjtU!bmS9gPi-~laKtJoK8%f>7Uo1Labc^#KgALT(euj9G^7O=4uV66#yU*WK7GGNa^A}^%jEK2@B3PyoGiERF8wwT2+$|sPr^Z~m*;co<5~a@`Ag!QDOBY|ApQpOQV%JFWu*AhhDxIe1ouILBYx%rlXFiS5Rih)aa1vZ3f2AXwy<-(_J5^Lg5qJO|7EcZN`4yhSa8%He`(}gDp^IZfso4Ug-5Uk*m>|t?%pUp)te-Ke?$X8Lnr%Rv7D)I3AjY}??-nG?*|8wW(u((f0?v`4Fh4tKt3t2^_Lh5;`~9eR-bR?+yKo*y^)eo$R{yQK!AuO5-w}sx&7f<SEC+yQjq&ziBP2J9f7ep<FbvC$)F-A70Vh;lqGR{c_nkf`}*j)Cf1YL+VgD)x{Q#q;O?EE1+)o63oZ!%0TJW#Xz`&C)ckep4A`(02+>%p2gFsz8%t!$kbf4GoZ7%KMz%Rz0{o>+|5lFH5+Egu<qkt-L=@|3Pv*$Uh#`;DAztRle$xFJZcGNTXg!qhg5Ir1aVO1hSxa)&tHv1#$kRV@_amnyAprd$PsVP<OST(J8Kses6!bUB7Dc_aInnLQy4mpqwuZ{VplE{0qLs;w;?_O40iM?&N;yv}fxCAuez!Ku2Q&X~>KZWZDic{4*vk96(2-b5akQccz<+l55Z6!?UA44V@90*Jw1kI+x>>4LZ$#gwOdm6a>T@hYhjDcJz>`4REN#I|o>>MqHbEx$57;;3<t+a>e^%Iu3<(xAq;In8tU9Vm{jofwq*cl^DDBJWnw|1;{~5!;$Hd)z#`Ywsox+ZKgQ8Q1mW(r!e97>X7)P;6dgx4$!-L2tzSx^PY)u1@%20IjagA!LH@|Kh)-u(Qmh>q{?3;;SOI~y%vEATx(Q=ZcMjy-Az;{cN897@3Ea3A+p9?14)ld0Psv#w#Qgr05xU(aSEPgpmvSDh*07GeJzE?>%h!O#i<Iowa1vPY8x~QO%#6)`+H1`r7C-i!!!Oi;yv-`Z(lS*6x+Znplu@`qfJuKmfd&Lu9vpTw3Q+<vKM!vj<=8-OcVynk`lEI`qUvAi%yv)tQpLNPfoWwL~wUGg--4ntzyQ~}+{GmCk`GWWd3(mqee0S0smd`M*i%Bg3$~Z{XBfc<a^)t@!xsX}SJNq41pOz8ZVP0&-^9)v1u$KYJc=pWzEj`*h@N-p{02EN*pPlQM)P{egv>BdT^!ZTA-NH~z$PF9Mcn^Wo*wR<cqyD?#tE(%ot*R1v@0We1qr$Y&EeZtp`zsdr0UFV+Dee|u5Xj0B@qffL^ApcVb8;RfO~|~H5uEHV5xJ}Pz`ijSrLHGG{O8VvI7=dj-$f`1v85>LeHv}Mq%c6Sk1*aqKzHYmzngoYtja<cT5b{;a;I>WL5w?9B@1ICR4q2Yv(XRFOg-n4y1EdfaEO1k)CIIACSn{*%v;<TnS*xh^11koV3{V(fKiw)R#4ATkFxmU!PAsFKa&rDKwaXyNjb#91EA7D&)V_{tHS2?PdzcmVho+_D6oP4fb}WR>)jQSw5oq^Kp8vDQM5xd9M(O+YqBsU0YAoif>WOOEIshtcqRb)jsO!J*ja+31MN%ltptZeb@GTAcaQE=aL{|S+=Pj{J@h_wY>}eLH847U=RM&n%J!yZd5-dPXVYNu43ugFfx}<KwjD`Ct$U)}-MduFA$zSBg%bW3**p>}nwO4#j?d%w`41s&OmlB4VumhXyMQ*ragBZ=CTI+uC_d3A&xl+kpeP9jMSoiR{%H`fH|_7r-byA(M%RHcZj5M|BiOzyEuVKPP`(*_7u@^ivO~N}=k2$Ua7CBOG>K3Sd_>$LkWiOQbab^zu!%yDJ3dZ5?~5-p{<3~qkTC>$aD|!-V0c})N1!ypzuVJ8el?SADDY>p3J9(G`V8rW*^2<hkaAFZLy%7;u@u+uiq6<;9<z~uL)lpr8uqY_&wz<EZnENGfliBs#!?l8K2@FcQ~sa^ldK@Q^&$k4mHn`aL11V){5K3@Q?ehY$fT)87r4YD=m5WvEQ0QuOO$7<X7vw~75*Ev{^nv)z`cr&oQ<rI@b$J2(=I4#{N>dn_2J@!;9)&!1PcWWHk@|kD3x3XWxV-wAaP=US_$^vOcB|T=tS+QY&0iAEfQwBAb~$PXq<?znBmb9z^7Vz50vq>`H|7bknmk0gOdk-2MS5w%k_QB)!ffUw>6kJZu_X5g)68h)8;T$OkT0Vjb#L}XpoPhN&Z(HKPvVh0D+0Ai4MuxgL0ZRLAthbj-bgwN(Z0=c~!$uj_7mj-I95ghBxCUvn@RX(TEKk(S`Gz1&TFwr(6?IdWsm&MvOV_CrAz4DD=dL3li|~pBZb^FDJ0|)-_DO2}%8}^MMAf@`F<dh{wSHYvNbRO?m|$Nn1(xmJl0k__AiO79(zUe(w!FBZ3qfPsFfw)JO^{-2TFa5u~yv#C(tp=sOxEGLk0O`7uG3us|CZaqE|THa@Z#2%u?h;?71L9|gCjF3igRjw*nIX#^ptRGqu(rn12;lhPAJU^DNal?W~sVE#?yV%bYS2eE0w7XwxeD6cc1=0T%*>#FT7xvMVmw`O-e>9si)uhG&DSb4Hy)96$(7~}P>Z#k&+1X!Pii)l`KI4n;wXJ=15-!*n$V6*}5NOLDz`SA}N-a8*k)(_`#qI3M$FM9c?!XL5A2aERqT=)JtpBOfIly@{6><qVx=*8q|rj-T*pn&K~@zq$SdcyZB__fQBB7iC#42tfa-j$o3|3Kl56+V2_gu`;?8$(?xBef4dzFFvtnOvVN=_ial0}NZG^*PF1-lIVR0P3&}EWc|Sw&#nXNAuA-1n$9SCEa^9@c{1^2$-Qtci;~JyX!a-fL~OYPb4SgMZp6Ac+CJA4wCYAEct_g>umC>g#PKH&+TG8lHZ{KGH+9R$Y;+#PeY11aV4A1iw&bbafB?c|9$p6usCF;yN7juH^$?0#v=JrGk*e|W?xb&?=2^}m9KF;qVAjeptxBT7%0icA(t7o0TZhLu^*2JRM!YNJ)>+%@Ies+k>KjUqB$JhK130X(W+>3(E7+>DT2KWLdB!nBsllG54*#g7}`bI+trDZ?UJeB7w?Ye%B}Yeh4G1jesH2rS;=@?h%-xvf3o;RtyZ0m4FJr~Yk)=QAA8EXo})EdE-hOUwSDQ`|I>3GCt7!Yeu0`%sCngkz?TlY?6?wBpB3gBxe#mllXqT<OZGzHJhJ&Me}F`qj0^<Kc79dd|4(<vOn8Aj=d$M|&eP-C#*Wf#w)*t(%9D!tUao;X*>b!4Ii5~pvFN(YEXfV1bfM29ji!>FA`YT0=MlLJ_!>Q86S`YYPnbH(Sq73mvueXA+_eU}019a;L#R2a3c1Pi5$q$o5KcGY(2qJZ&$N(Vz{hpM$cZ_&{B%zfATw;AaE&R~&-G&-B67|m)s;d>v0%7fR+(@(gIY1&%!AY5O?oM0%m<`cVf`5Bx4m%?A9Pou;{HFB-e1huV2&0Vb|MXsT*0eO>pQSe=+?acTv1G{Jj=eif)FrMuKJN!kXGuHsyOmgmG5?voa*57Ip{*GP;Me4qLMb6B%dZqQ_~UjOf*%BhOcVmGXLnP-$Q2}_@pDL<SHzN>C-Wh+67DcW(|f};8}+iP?ybDx4L1tCIYFsV|2gf3Nb^V(MJ=>7?k|I<Aw>j8V3{$f?2!j!84flvng?d|0f)m1X&iAEa6fk<FpY(IqGFKRSTIJ0sT_0sVv$k5+-xT6pSRv=;C<5$79R!8COXg*Ay*9j^3qqLXOg!ua(E57o<QJBp1sMyNQIX_3svd&Sj~m$HPjCpFbm*0#()=CfJQYhv7;)HEP=MKj{^Ko*c;nyiu6P#&X<PI>4^e?zZ?Mqp<92r1G`q#bHW{#$f#zY(zJ557SrH;gXb8R)NxVF9-^}PE0H7<@wcY@E5~lSbN2Tt}PH=FOZz!zvR}*EvS%Y)sN?kHMT}dut0-NPV@~J&bxeJDe<eSYE-t&xA{?(63U!nJMqdIJTOpS&iq6wJT132-iYt{qC4Yp7=~Se#!5Ml`IR&LVcqxk(tBwMpywnE`Y35bb=M2-lpO!>Wk$c-wNo{nH?JMi&bF$(mZ>B6pMp4u6hB*`dzB_LM%qfl<q|3Yfg&^2w?x8{q7dkUM1W^F>NF)P)B%V91PECx%@|`BW=v~>16g_Che%~vKzYXj&nkqlcB1{6sy0Q>BiAWUdIt%@Q?=@Hy`aN@H*Yuq&x~tgm+*BbQ8s=Oaqf`9EQE#Ff^+8dLBW}<g~*g!jMsxzlvL^BKxyF@p0s)@o26ufGGMqm$e_!HS{^!3Njd5k6c9_0#`y`2v4k5gIt)h#7MR_;(Dr{z8uRu@N*WbRfdN91(4TtCR5u(iAyU$1vM#L@whMYr=9cKyW8%I8g009YoK6#fX{=Bqqt{>rC}Wi*kd}{Ry+q=5U-quyRZL8RbHA%<a2ciu<%5Npzkk;Hz!gaqJ;B8C8-0g;1&^Y@H=|@1UU>G$%#U1BRyH_%CCE&@jpj3fY`|c|unxX*IyMpcYafny7nRPkBXQq<%f^^ERYb9-AYTL%5{#6m7PpC?(mJl=oq}WnOJi5iAvN^<5U&o@iqyE|LrPP!gPvJ3ibjR?LTgKDAzUXq$`-*>&|x`@Sn*oj=+(m0jG%|N|B#RQWW)-Gd}X&%3yk{SzzE3Sb<ZH(W#EJOsgU&TC4Zu&7V<fc^6w*SwOZUiGl*qD`A9egOU^%A*m}i%beZ5nH*}s9M<yr}_GQovQcckWQyFl)^QJ#XKg_T5?l>cENLa8H;8YfuD%uGZJ|(<rc;_!3ZP%=5W{_N3EFfRp#wqUpA1NU8C=toLyne2}<jUL$`};hF7jAmgt+t_fk-&LQs8{S^YdL#$pGkr>Qd;8w6AV*h|26k{WQ>90n<!7qVg{ys;)K+5KG~%`Qy{fX1eY~aQ0+rp*F-t$^U`-0cPD6z3BbBXRO)Zh532fw{Dn?H0cwfiarjI}r+7tOI5*2_9?Okvj|zK8@Uw@dt3@`-xv9;X=<%@J@>^MJefy(xZB53GxAsi{!n*gF%UL3xFIptG@aV4=hW-uy<<ycL(W#AtotJ(rWFBXP<cy{kG?`(UZX^I>x*aB|Wjn|wswIe-#yS9_3bSm`60I$|!h-~X9s-Z5yHwNTR#*ES1D+<f=;XX^8g6kzJgX?;2&u~=fAO6I)A^-UQ2s|G0j~}pEsjhSWC+kf^+8)3cy8JaK@M={w2tW=z^vGtn6nO6<UvK`%xC!eP@aKEb(K$m06W2BX7or|U&laimDfbAzz2+SVDvvz!vLfF-L<OSAL-r{KYE`wuyh*S!KZc~b?J=HFJoxb04kM^ei!YdDF|C|WmiWtR=ie@kLy%A+a89R>nMn7AQlZK``3zl`)FruVQYAy_&-1~=M5n_aA3Kfq})Q0(tb4$HuY?tyO5`gFgB!?SY6jLoP-8wHX!|{?|)4k1cE}h{`cq$+!*Ez>&e|m|D%N+y^dCs`zkKKUt0ipi90Z?*k3ZhEAUh9K)EVGCmYK8(r_(nqQh7ptIiNCCs;|dCmIzIC0SPEi%DVb(lyj-eE#X^m4>=a+7Okdf{*|lvQ+*;j(R*tkLcCHq*)@+c5%JS8_OTsRT~FX_1ZCq1Ww98@87Y<(ARFvMyXIauHH|XOK0T1``_-rwCv{T@76yL4$T36${y<<#q#8YqVf9LfRRIjnuXQ_ZH6E8fm?#~FO6|KsP=63WMwzR8fFLtLh{Nt8;_^qs%(B+gj#I%$1+IY2rN%9zv$8r-2PBDhIPEJ@xN<{ey9n`qf>V@+LIML!#>x|LZc?gI^$`?lG&o6WfW~$0DH1<^kz_rfr1}pt8!Drvgz%Z9zYr`oZVsb$(Vk~;0&YBG{PG#5}%b;$c7xXf3mKGAd|LNI2D3ObDA67i!mYyQko~a8zZUXhy4;hye|t(9dtg<675HfQDRSmi7dw{8hhfF_N?%ddwTJ4sJ$v{O$k4@_fz6Oy0MkLkQ1J(-WSan3``9<mno)(5xL-0c?LCo#G)+YBVRlMrkNeXj@vq4iPlUeT7jEDtpxUcMWVI;A8+VEw}bZ~G;ZHp9Jf1(Hz`bJp{OQuQn!n|w41zZS@wf(nHZ(8uw<Z$=+%g`P@xfh0NAp(%5f4qaMdw_Kj+U5F`<IyCoVJ@7E?A8<ut8GP6Aa%wEkEn%<+}Pny|nDLohYuEKGzP-6SovmTJW~2yD*&txuI9j3mA~iZLBZXNvJC;wvhIk47Cu#-qDFQO+h1+CEskj080PnK1lRit?e0h)|)2cm1Bq&r_Kt4?|<)D}-jm<EJE%d{NOQuJPr*MJDmjUd;}8h&hHjQ>~SJ#i9y~fR<Q~LSqc~bFT(i8fEcRGpoXt5MBeIS-B+|x!_Ua=bz>ULE;of_(4f!1H^yM$3=ax`ce3NZ~J>qz}-$v(IsAjWJR`mS{LS)UZufh&^fG?fsn{d6qBTF;ksX(c_pX$lXtv`bn@Ke-1g6W9n-IeY;+I;Ouzva?UleW_c7p2Hdlpx#kVz1XSX6(<L-jSF#v?Q&rAc*g(}b%2mI1t9b)DvgwpefOsicvve|LjVEXJAhU6UB$qY?n^498*TOk~eF07#Imm(?9Jk7sSjdCVIwML`bTeHMaJf&8(SRMW;KHz*Bh}gl^5w{kBR!e6Nn19g?dZ~<tCbvfn*!+?Vc(rHRIgI(zrfHTUykuHy29Y)yA%T4&5l$dy%y%&9APl8{u+M=*p2EVKtmI?FN)0$13JnNhHo1zb$u2FH_&N=PjAK*I@~j`r!j>auJWi^KLyKJ0$od+9XpriXoYfL^8tfGHcm}eH$3>D3)52b|iqKJaX))&inUJlJ&xK$e8vKVP1o>p+x_>iLsmRZA0Lf&emyek^LlJ%{5QthsaX~*VM9St$wqIR0Qte*lx-DLCUOU0pel5w?h{<KaF!EGy)Wb|jDn_bZxIhn#7s9OslnTz`*O}3>VM3k?;OyR!@HR<;B)#ol<DrPvMou{d`FCpU!!_~19&K;e5v=|IcKVnF6kP*(UZ0&ON8**VrxINnY(*!&>;i<hcr`5t>c}KZPFdI<&5HDdqM}(UR|HvRa1T?SVD&84Yy=B$Z=6~6OVx|_hlU0i<7xE5CtFNi746AD!^DPy!2VAqNHz($1SQ!J@z~e`=1PDfVROAX8Q+kBf&y@S{0nCt#G^tDNi`GpgIIpGiIlV$qF+C1MFd!j1EW{w#6syr7O;h;=mWStJa*zD2}mAym=C7PF5r|nT85F#MXeC^VuUj)`nM**!3pmZ^SOc!(Azg)o37ZCB*yX=EQTeObo2@AW6_K?s+F10DoN#+#@S#Li6^oxhgPT7P#D3UEVq<`F>FLfq;MFYu&pu@%w8VZUE2jx7z^d_X<?vH&tH)TiPLrp4p)uS>xs+pL|Y{WfpMmrJF&l@Pp2@zaxes<QvInc<pks$Lg^LUfRSXBmI=D@Zd1a1V~X)J;0y(uRWRtGa}vM4ZoumQuFCcd&UPoR1s0eNO&p)Mj|-igba{D@XPb1n9oiRBxZ;r3F*Yr9!qWl|m^yT`vC7)aF~rXkT-L{ZLO=e|*(GL@V1fp)XV~s;<tVh3<FHMa83P8*u!Q#3D}7TURFvLG#V5c7_)fst`t1~LF|QdT25f$+id%MFbdf$_1yu$?&Hkh@&{{o296dcOd7mPeQvIKfKL?U-j~<m~XclF+-X5OhDcZ$I4bG+CeN*Vm1U8A%FoUUMhyCcAtmrv$4BpPi%L<#|lk!w6hsNRb>^Uhtp-4Swd_WcuA1K11V+YWV>@No=s~$~o@0Qf9Mih*q@Q!E8v<(rD4YoLY<ONu8`ptNZ6#g|_0)ac-Rq9Q%$}do$^IDq)>2Ls?djAC4hQ5?mVdQ<bReuY|7mWG@1%iCJn3PH9NG<KPw<XRiqrElz*$MkbO8CaU&K8@Z+akLnNFlU+)63&F^hn?d84vUiAaPG57gcHZO*Kc77wV~>FBa-*+JhyLT|j1D()%x**Ro{Wal1534AG(sJ9@L?A<NZ?0Q!bA<Z?VEH#IT;4O}}sDp&8vudZ<)MN};mSti($w%D>fo#QeWQPOzI58tbglUXsVR!`tIw+g)3RX}&&g&?e8grF%k%pl}?o7M45!J4_;>;MY%?pj$%3U)v{05PSS>*1xsbX*$sODp!51PcY#iMs~6pFCjhr%{&dk8ZNX{kT~zMrzy;A$hm0SGOOBr2#7OR*d)u+#kfFk<6}?F(>lP0{_lE`i$9=m&kiMoOr@6V=DTTYC?K)tHBX&2}V#2_v&rIRe5IG5>2pAad&H!p(M=MAG43#`(p9DLv>axM@%f_7bvu=tPn|yzF@~kX;Ieo)u3{(k4`hVF%Wd+6rqM%aTp{OAW;#y(<@8dTZJj3ZJ7MA+0%L6xF&-9*D@2*z<S$%=ln!gr2^*Y-vH%6ccONBuSTXoLHLu)Q+tsPO<5Ng?PozxWb(dAp0$r!{?N^c8Z|G&bSXdMQpVl_!#`CUvn$?OwVIYEO<R9SDs4{@f~grQ#&SzH=Aip_8NbENXN_v_j(Fr~$KE`z;;lZjOH5V{|8UXq1S#YrWrozo;*}mz_{l2aT~q1dAKv>g!&TdgOjUlSaTd6J>w-7bA`x|dbO?8^yN}V`hNrz)lw=9fU(11y^@F5)5R{3kUFDy<{PooQc30i5WEH&7^0lGf1Xg&G+i<Zrqd*KZ1&_x!{u?TTuP@=iQ60<NUxp^O{FPa@Ae4afJ3JayhG9m~h$#7|j=*m-E_{6ZGv^z=k0JSs#DQ#=woNjy_!t1tscotbFjfZDbYMX6X7Y9J>R3+oqjf1DRytr$<gRrgj(HvNnPxZp%!2k}nL4cvNFw_zlhn7QD{re7{fWfPt$N_tsl<Ba0<+VAS}4hxQ9GMCI6_>#?-Hd}<7(0>EAfn~hP)8_GqTmJf`nXjHAr%goAH<>u5{i(k?3lht43djUrzqJL)@jo|Kj63gCK9lf4fhew-qC8FC|D^plVo2ni0$XG^QNE^3lZr!G+0+S#q+7EDs**pOW5pa)y)jO9<HjD|}`cbsJtcp}vPH4FbBjy6regkb06$WaGjmOS0Rob+%(kT7oT{>i}V3l)J*jhiXxl{T%iPg3j`u>Jk;BoY)g^C5Ata(;kKGCX6#lA3q{4303t=-UjLjj#u^l{miWzNFfU0VzOM=upuWtfqEl_fPS)6P+5dMZgDIWIy<q`dY5@=GzP7=pNEz|=Y63vMx~)V2lByWPppEWkFJD(cYLuO3T!*)=F~yAqu<*&$^kZE8cmQ@uIK=7E+|I5_LDZ325t>DETTz(0$lS+ZPr4e8<F@TdipC`kx*Wpm4Av?fk`9%W3OS8=<B)P6{LVdX<zbl@s5NDGu*)*tynU{FRdQcQB%)M7mPWpUcz+l&Hco1z;HY*5I}&r)*pgRVyD-)FbdaK2$0#2XBR-eCvr#=H}oz|)2w+!V+ig)+B(@N3(-z}R(qbZm_hw7+wzD2z<jvS;lh$(*>NT8?D$Xo7xLhyX}`1~8k>|wI*jT`p9`#M;R3<<t7I6!=F@=TF7j%1+{<kgu>1~CN_?pq2>RJm)sFsoiU)9xIhd%vxt;{VbcK%D<Rhd^)izfAC^Y(kNP7I^UbgYro++e%l_Ys(r3q%MU4BHe3MR^tIyn?49sV4d35Fb?USVG6NIc2zyf+U5IS@OsGyK)2VZjgedSCcLH>_^Z7|`=@oZZoJE;$`x4)W#lw6(g&L<;Nl>iE`{qh$Ae`KU1(?7EpJR)88z`ATIR$zG<u<^`gijsOgVntTP!9GfFhI6YCVYUc*ySH?`S>r??dsEOd~Hqiv4pZWG~gK31N3D}+tACpZ!YB~g2l_hFpb!8j7n$M6V$(FA&L_g)#%WuxzAWd|H7|=*_WLu*re3{!=tdv95V;jMz>MP;5EDQVf5-7y|)bD>kYyoS!EqshPo)YfYJ>HbbWe76>cs-%O!+$*{J~_`Qy37L7RS|dW>y(?O|94uE6kdJ8!;=f!#z2I>TbX~gPcv%Wo2k*dxARb&Fw^7zQJoq?)Fj%xjDg}Q?ghu44Xmuyyr<kY)N&+|8blPZY<asVds2aZ-tws@B;#R^=HQ*q{!KE9PQ?5Ji~)-JW3KD4<3UkZbCcS*D<f2$%Y+6O&rvQ(wkwSJ(ucqRgEMus`F>o*);LB~?Sh^2`Yh+IU_=fUlePYK)_T8YosMSxl-U7Z(JTuRRHl}mpQ5#Rd$#gIY7c$lwbu(mS8_x*t%0u8_&{^MHZTIy$S09ApG+}wxr$g&n;@KZzh>habnGkW=QvW};HWl2W#Mzos!sXIIi#E!Q-3;|9^@^i>kqb%HDfM>QOWi-CNoq;(ZW4HpT<229=^y9`0gIlwxj-H%k*w&zx1i81xM|nZ!YepRcck*EE1gj1O=R61@&-GHvyNeilicYN%e1RXtry7L64&iNjeHM!pw%yHdmbhi()i0OqIdpV5+1odI2V7ekM~bGu34V!A%Epj{<i8b}~zaR`3iv_-9(9MUxZ99+H#6Xb1=<#RFsICyY=}i2$?Yo`gx)47{y*1=Z6T6)k-)l<0$K&lnNcI##MG_0lP?+rQIKK#R*ztffGhErL!FgrBgf)k<u!Shpq(9a4;Mx3dNE_538ltQ3>Edvqk!WaO1qLuz2LD4#u1lK}k60+Lty^?@m2#Ki4leT%md3S0jWw@!0n)G|4NWX1ZB{BW2xoFO^uxYUlGXwJ?7B>LCQo{r1<F;5`HfQ&ydRw}4|xJ+2==*nq|;E{H<>mw3}#ox#DG<*UTe5shCmjp(Fv&PX>ozAiG2iJpmVwFkk*0Hr1BCT%h$+U@<zRL^Yg)cd=o>%3+Hvg1TFTB(rUQ8RG61=1VaWAMA+l?LcnFeH#hN@fRyZh!G%fSYC+5!(l%I$y^u#3tmrx<xLKm<`<t>v)$@?em(*F5u@0ZR+yefgF?aQu0c{|hkpgx&FCdWZz*0^=DX(E=zfVFi(bi{waV35H8#4CRXs^R$tvz(Ar5Kqd@~sTrG^#Ja+Q0ua(n5)%a?)Sp8!tA5BGXo0r))AmL+3crjt{sG``A{51e`A_{1IWl<QePVVICT`K(!$j;m;T4EDtV?jU_=g6LUbr~J?g7xM6BUWuVM{V4WcXl!6~#CZtYRBUI(k#w2o5ZhI)OGWAl`!|5!Y5T5vSN{{x+WEs8ha|t07aiEj67#6Mda3L=)$9)2Wu^1p9*)qQ`#siqD@Q4?E;G(UyEmsPeW|`#h^36rM2w?AhhddJ{_yS>i%?X+8TuI$etes-Oi0R0}7{fK&yp>$_Vw%yJ_DDW8a~Kf4|D1U_+7u@QzC_p3KK{E=9>%CMzHs13+axSLVdQsXgx=dIjzy;`O5%UjB`K>2<990~dt=8v=rcT_(-)qXoBR#u~3Y5tE+7~1FQQF6bz-Ypt(`<(@~&X%qq8xeXJg@<BkYl%3y6<GBzCQ^JMLp)l$h8no8Wd0wWdTqsA7%;UpJwBdiA8@16pO_P3U5Ymi%`^}rOAlJ2h^FBcU4M4Qkb<9S&<x2^6flnk_j*2|QdoCTsK6@w6Q8xJ)LCsI;cA!1FI2#OYE(lqN1s_c`WS{KH;&)=n~l&cEo3D8oqY%97Q#4Y!v4jT+9&oK<UnmXkSldj7AI)%@2QT<B?7)D&2okkSmfS^GOHdgF+QcgM+4{+GCX9pJnII*$~~KWfTcDOAk~?~x+fhKQajIXTHu6qk81KxKy{$i{`T*F0v86)&hY`Fh;wzUI29au`v6(+TL2O5wHIgek1-TdFPdO{?}17`2aGUBE{n;|2j$GI-Wl!f_IwD>3zm_~vNYkCCT5$7$fw47jk&*#{`UP7!#rBitncHf9z?i28GR?y0GdjY?)BP~4Xro!opAoo9as7j3EeZ%P<=;0=!6knv+n3YAUcfUxw|muq`s=k@ya#~BaO*XpgtV>r`kGwY}SS&6qt}DpfktRHPqgK&@T!DA)O4sFFTtnu*%7Og3cCyKq5?;4KeiH+j3>9ur1J)C}GM9K{xJ^6LGYtNkCh*Q)&R%l%38$Xc;q5@AutRZG)^|tN&OUDqG$V`7L=f8U1OKa)xZ(jwuV(Pf$y0y&vb=3F8f(!)oL0?xbFzG+f;{uTzbM(U;dAe?wk5EgOsj1rka#Wrz-IC5GJ#>XRG_g>NIu?rmFNjZGzU{kj5lN*|8>Zytfq)y-236PSw(v%Z<uEeiy6FL+<o*jg=E`swZt-ZwxHC437?f82xo=jV}L9rxEAmw!|C#-=Os4N#9ARI|-;^15w;N;af{0CVR#td<>tpu429-6)Vm-ZfDnYWA+t&>V?*sGf@0anC}Q=<m)Vq8k1zBIUdwctCoKCS$dRlMBF8(!~}KNjx5IaqBuHZx7`aA~FFLD!5xF6%nG@&&Oq$>PnA>Y{d-C8%Ig^mS7~Fw>3Bb?qR0U+gohbNvi&>lSiU9?1{mA^5Zz!<eAR9@99<Js`KEW<w;30jK#|()G*lkyo7r@Qx@v?ei+Q%8udREri3I`h2w|ozrPEYgDzW3A<ZNSSvkc^jxDW!fHx_4ncv<^>pf)FpvNe7`pVl56mYh`o{2>d7o((sxauh^L(?Bj_)-5Ri>4rueG1%i4M81Xr94+d$w9L<!zw1U(W7?v3sjEe9y*aw8p5JhZJ<^xF(cL-6!R>b;)am*_fDtZLib}&%<4K$jIE}@B7i!3{0)>x8#xv<hj(Ttb90Jm#P>})nb^4j7Emmlp9>wZyTJ0RdaBp{Wg-lcu&oQ1>kF2>K)a}f0&7=K^|=AjsjsTHs|)^f=*pom4<bSyIFvXo_QXe*t^Ryj$mn7+%&(s;-QOaZ7TxhqUQkN_1KjH`WG17PeJhERB!7Qb#B7Pvd5MAH<^t^{PEouks%iT;HEFX;72J{p^^}wFa=EoWD}P>NwDa<=kTBC@QYOp7NtiuK=Eb6iVNs{{<%4CzOyaMlC>>$L7O0+^l4y&61}ht)0u4@GDnnyi3Tpxnex-PDtO=!M@qOeeUQ%TTEAX&w;0=&*_UjSxHNO$m%*e~FEE%7JPsC^B=mW`iSH{}7R^j=;^q69;rC-xFp-%=d3G8#e#vj{$KRKg#CJr{k1`5x9G|^bhDERGu>JnwBl~7q}`4Z>@ivBtnXTJ^bCbVqjF=4Md-x1Q<KF0ab&7m5T9MK>(pg4PZV%a5z%KlTEUSPW`)7U-~*DO8#=~;U@MiO$mFTVm3gMQhmGODUPe%YacxF#WWIx{L2h?)`eiJVt@k8doXU<JsW&DP@1w5M3;P^oZ|&kRW(6L9`HSLBwDe|<g#JqW?aU%I2cp0LD{GdU5swa<RFX8p&ntBUZy528>63u+3|LxcY^MR13I7hn%&>CCIL|M}5f)Lt+$lqV}xprCp5chVyO$)0{eLbs<!c@z5|jEdF|t7|1-``G84E8_tANfXg98)br9t!C-9(jR33sD5DoRVn&25zX#UmrNzCCJ(GAdDZ|X{FoD}G-@Nh?Hc-+syfQcisxpfp*9a#A?4S}qA+RD0HL&w(FfLNKjV;2$j&Us_E(m!CZlQqF3yNG#^5vU5}cEB1>Xb~L7P??t3#95C|GOugAB;R*9Rgl(57J+#)i>@YkQ-%D9-Np=XIbWTdXw}hWb%yHbyxlKTtI8d_9N7k9=0jRlL?bpy;5pZVu{gS}_UnY%vCfRcp2?8#aaWj@8h$)Z7}VJOKYFV9e#^bitTECyf(L8{I~^$47#-T+5KC!uxuSsx6@_4lvsks}6r9lx7h}Zu-QN>9&9qB+cvm4Q-E*#UT=TM7_U+50>$>hkY`T4F+|<+4<Q+t|>NhV{=ZHr=oL0(!@EayoeNWlL1)LJ;(QZT_3B9`)~M?wI$AwiC(~6dq`4@LCQMcz_il%8&HgiGa(x3VYz<vm5yjs!@wy6SxDBZX~~CNc`yl#k+Qtc@pv{?0WxZ5k9%Zo0xm^0@C%NP8MPR(?@+pqAW5TV=DJseyGOhuHbyA=(Tm<*dJFW#n0GYZMiYjZl34R>v6wcY?d7chZR`~(Xa{ZcbEKO2unEq(XYU>?-80TiHluSq#P_A4mZ<Mym_d&S_jSsow?j4HeWDco0Ce#BGBNxENz6F!?Vr>XWqLkbC4OT=kr)w4ZhDilM*xQqYWeQacF_2@nL(Gi8kQtC%x!>`ichx9AH54n6Hw*C8qE%U>YI#3+}^Y>d8mS=JH>xWY-ayOe!2<?_H}aC>rsFNI#)1jSL_U<<!4~>P5dB>gpdA!K!SsOjks@7dKBcS@Bx{6oc~+_ZPSv4k-EGg_C}qf2#~sR)X4{G48pRob}`*{1pwE6Ni=gV0);~zlPN$=IjsfQENF$O9YgP0;^BkoL_JD3$H2Qgh)Mfwgep;m|40y%C%C4q3X-MxV9JJ2Yz`K6$5oa`>JY2FCuNYe?2ybzu0dXwMOAyZRzj9coAu)`M_YNKM<@C;n}J1Sg(kNuP(Czt&8cU*l3kadAr#vilVu$#HZs`1;0RydV;@hhPm$$b`62Kjce)ydS%8Sr6ym6P7h+|9Zg$9W4fdMJ9si9o*e&GDD`IV3NL>x^<Zw813%-JKWJp$&akQA>RAnuR{EQmPlFnxuxwMo`sx=0iEa-h`BkRjnsO*NZrc=Hm`9qhoJ#q{wQU(`0ox{NIB&8K^=8i72;#@Mm@HMrDLg1>2!`glaM%gLNf+Cl-ppW?z)oksAnp>7^jNn!k?t5nCbpBcU#5)m)aR_qE<?rveo@o%a@)7S7{SQ12%5-w`KK_Snb7?-%y?v6TqnD=qgup@JUT1V8ub`sdw62H^me+(L3TWav^VN#PW~QnE7(%Q%ePI%v@xo!RB2CYt04^YpOAX;uC4ib(immIjL}15xqeUbo$@dx?Cu$cSC=C%XqEybpVHrUopOGGJAReWO^~mO7Y9yr&J<h^-ZOPu{hg1B$FPeL}XWf%bcrHXC*0TlACV&orryv+J2xzVOVKe{Xp5$h_mL-ymjwBkosez}BYEAf9tLfzRoQ=?VkeeP<v@s=zTX=d75l6w>97y~H(0e$5TuMj^r1l+>i;uYtAFP>-zOXiF{QfiTK)v_3mz(jvHNhx;+);;wT`hO<VNT153+zNNeAuY^XegBQ0$%>+7<lNd+IW<}YUmawIfd3_XpPF<xnV0}r}M%?$-<R*mR|9OV0r~1rxWy4ULoN0H!=Y2^wNf0{*Mhjt#}N~{fl}HHvR<pBkezZ)w(pgY&I+e3kbi{NdH-eTF{ofDcW0on<ojEQ`8KdOvrxDec1hIuji3(6CQqGFGAo$$TOjDz)({5)h1F>RR`SNr0*NyU+t|jD}1}(KOWUldOHy7B**)1?lqaY++#l;^x(<fQdH)`aEGS!OD-8{0^Jq3jXe@Y^iQl(vx;RZjngabxS-Nm6JmE6{DpvUe0Wd}S*)q&=OU0~!UF-Kk1H7y^Sai`sj9vvqCy}9(K@g1e?Z&)S}z3@G`w%)4N|Scjf|$BgSA=HvGQpkPlimmv>bQ`XLkkWHg&%SwKA~r!z?}r>pWtpDNa+g<Ixc+cp?N{L373D%#npiM_=eJL}Ev_^ZE4-sJ<MF4WN)nv@<v(dh9N$PM>0)8#*Zcq{nt%TRbIi!Z<zwB1kj02gd1TP!ycyq-aiNtDc$zf2fil7#|%3yTB?dmnTG<8uQ7c2=r@brAxbKdzs|Ej)OBITug~dPv}0e<E;RK*a34RkD0$1<QYeIc~+t`JbE>4v{hZ}Xz{k#j=caW77*44Nz{Ny`hC1XMjo;P<}&`r3%ZgM27RAtQlkLg>}X21Dd@i+kE(=bI}ejAa*Vbe##H}usy7nWc+y;wUwS731=1Em`=x<^8P%(u7>wh)mHvRw($)T`9YKx)6Hp~LUUZz*461nM^P2+9DX!OmXb@?IaI;+WmI>g63do$4IcuT{QL%WKVGyhS@3c#vkq}2tK<Lp(p|45xIIpKn9w<6|R1pa?EF`W=JjI%;?#dS9;oW__vGM2SY!)sI@j@&_trc@tF4qvbX=(zHL<nD1voOT^@UnK|;lN<iZId<uI3_|9@9Qmp0gsnO45Ft?RY_c>*Gon5*M&*oin8fA9CY3hV`Kv|W~egW_)5^8K_<B=y>0cvx8<W&QMax~jcd)u8xVq?`AZRbDo8VW&OrvdU;m%C04gInThVmA5w&$UJbR+pUS3%?D8II)i%?C^XXMHUWkoL;qtz5H7|AY-=zdiVCVi^L8ug;)g6i2Mn*Uic_(F>Ow8GuoUs)o%0Qw-74^F`Q|3Z;|7$O*G3(6D8y&FNV)mCa<POd{vW@PU{XMSDbg|GAZiL|bzh3}i;hKL)S^l->{)Gwnh|2ELNiX~)?s6-5KBvUUUGk^X5!z3)OP{u=kJ%m^d!1}nL(WMTybOwe(hJ0>A7jygFPyCV@@ROXBCdL$6Bs1p!VupYJ(wE08k(Q*2wXI3dd9a*4EW+4b;_4*AdXY7qnvG%4k^?}r4S_jkF2Vwlo7puw)KlUq;4g47bqqFhE+NAtJOpGk>_DA32~*w&#yRYU{Buq_h*Ss1h1trGZ6N!Hm04vV_I%1sO|FuYG)k)kUj8u=&^qYU0#@-rFJY_bh%v|38wM}YCx#f<=+03kCHk^Xg=)nSldunrcG5zl*xRfijimkxba7R`tda4uWN8$Hy4dM&aZS49kIe4dV&ImR0l`_-B%JXYA-Hw)vq7y9*Ee|wZS@nQkSB@fI(l+PTq3HSb4!J9MtFnN*U+c8yK6i74v$B6nKQhAMj(Yi(?(rwA<dQap!W@2j^wkiahk^|v2it%QJx`EzsD;qZO1ZDt^j~si+i&_qt9~p>Is(H3l|ut=A=9>>X$C&8X2Ib{mNB`W<eO@X#WA6NA&D1ctF*{JJ#DwL2pmsa6e4rx-~Z;$fY!X>~G~<;f!k7&Cq_ht1Tf6+>fDnx#>%;Lc+7m0!&fg^uS3%7|7VbA+ymR^f#KGU7q|b#Xvl`CzagEQ*~2Vq|fkzo!3H7jkrqt@J=m@XFM+$`e^YsI8T-(k_H)o3bDXHAsBDQtoeZ44k{auEl=?2<y&>~M%eAz2+aTA?jkU|PJ|hH98NKgrz{l+t;xSpBoL}YQ4HIKe7$nofk^c+^NIZqtYl=Q=Ec=_kr+0A2Z<T~D!6oAophDBgyt*sU7$J{_Ef3-7U*OI|AHrHIqS~~Cn~h8F~#Gy1uTl=jZ+(gq{6ZPWh<>_Qh%!fPcEvMMSP6@3gQvoXVUJlvAkOHHyHL%o!$l$@mTBv>SfK_Z|s7`c*B?8P~iKDp-rWk@^Q|Yi|`4t!ApB2G(~>8dwB+*q4ULO33SGC34|9E8{a}^xm?L5Z$%<8a!=&^&51j$I&~2hgwA`{V0b5v8KR9~G`iI+>fchK*LEOG>wJ%U{|3K~a;WG+Q_zl}rkl5UY6D)OlkiJ=O^^ja28k!;PoKC{6;@W%puok!$NKRkyXJ5F<Wpy}weNPu+vwEQdn%{g4Hf`Ri|+$dYWMteU_0GyuIX3uzsohER$@LkPY--yWNpzsit7}v`Xd1esuO8YC$Bf#w?L`?6TUGlr@*XS!k7h~F?2!k#RGS2U6}tN91U`T#q03^w}Pa1u{l8G)qkfne>ohpeEADvksWp556{Sq5&1`2W6v`$?HGg%sV0-;R>Mt;Rq4w*v3))T8;ur3mRQKO3EMb|GfdW#c{bj6jeZXm4%bbPuPM@$r}&I$!r=gZ*<UlAle>A|5|(@y?z;4S>V|OF_{pxOZKuo)y;>OVIwyu{g&$Vq1<qN&wpPlp)><hAL4q>L3gF)2&MqcI%-ab1B31&VZ9J)Y<LfnAv?TWJeJ#xW@UsLs%3V;-N>IbI{StBl57iBAoAh_ws`!EoTWw@z{sJ4vp@qKP0c8%CJvzY4(~p8rjMZL^l=}4&H_LO{vD;QX$X$hi7l!n!V7W%kF+CVUMGvlB5!4D-8upT3GI%XF?v-S}qlN?HG6XsXk`_HG`-3mKz^zl*d!>mkW~7cTvV)+%0?3B_FEhoJBu)d!5!2i4`O5>Fz?@0x<`x0J>Wx=B<}=Rc+jtY2vjL9X*MBP|<WM-(7G5C@jmn@GuLkfRKW*qgjChXFra3zm0Y8*&)(woJmR16E^mlUNj_B>^5uQBmOSXJG7yZGl22qxIL%v0pcxdn#%PX|88>MHNq5WW;EtD*Du^l~PPp4{QgSl8+vK*@N>iDLQg4k=XkDk?pwYqdSea<<mp~(#^2|n$0hAR8^RxVE7vU+_7H9sbgxYz5pQzG)mPaT8#r)d$88K|!xzQ2M6-5%3za?DSGrnA|QN@RoN8^#C--Z@+#9Fa_ED(M#-1t&yuB)y(`nGLXU@CTmWlMlc`Khw?@5cEQ!dCo6`#nsI<+h_pLkzdNqf$zb1%uYZuTHq1A@+DzzK)9^i?h3bioN0sk<tA061gykUQVIdVIrAwDUjQ}$mILwdi9k3VJmFbD9VMyvPDgCu-L_}DgiHInjSHYF7;AScfJm^nbltL#0N2sQ8NQY;)_HPinc6O=SR3e!{a|6YU7IvN8nuy=W+|=LVpedCoOg0H8p(s%`m<*z&tP=mIpo7M5{`Thc=oC+dlBe%wr|23up+A7>hFeNh#rQSwr<`KPV0S-aRUk-MeaYKC6J~Jk($x)3hc|Q+T0bCJ%_T{{^?;q!I4spM6=QQ${yS}TmT%Yp1bZ60oPGimFh^>R%O_Sj#0d`2C7eZvqk6g5E%9SHkpFm#kAFvJ<a`1B#^Osx?!;ef@FN}%d`tKv6XK<o_LWU)RSsH|Ecv*bMy+>3N8lW<c?_r!O)fvg81ffd(cPDkn54NMN_QpQZK0(j(|}TZ`5umuw~>@2-cyKLi-kn1N0((M9)=GK5K#U8v?UkcaXK-x`sD9EeHmrkcXfLRn(Lp7%XSh``oaaIRDQnVDXWr$6QWlZVfJp8HFAwA0nICki#V8{5O3JK?w7dIFuEfe2OXs!AUw>LQz&EEO5F=AiptJld^No*mO=df$9})#jAUk^2Lqj4o?E|M2n)zc8UZ7Z&?jdDhL!zQsPL4#9r)PXX1!d6(GyIwh*p$=pt*GI;EQu*+?<Z-5~NJg)CbUt`-*k_AX(ELV?%>T|7l5$nA$<%>FdWA!upZUYL_|ur|y@QAJP6vfWP*tZLZFz9c1^l#d5ABc1srdsd8gSydR0h4J0D3H$6H-CO?Al(EwueNKO?*?0BRq_hfvi-7%Ra*Tgt90rOsu>7_Oxj;aw58S=QASql@>gcLxl1JK}3ET~0IfjcIPa9PjL`eXtZ<r=mir#1BrtqkPaK=ixN{Rsr2ybYQ+Ccc#30*<Z2K>;*%<bp@c;-Z*JM3&7YHWC#Rz-tX|5|(+F*@(r6W}?5oU4WmUO@Zfc4UdwwX=WnAO@q)b2pZ5;PXYHrrJtJm3+M72uBm&@)K*6R3maPB;ckH>v7kOw7g^JqDsznj4$fqu3EDTevKtf1Ui#wc~AiLVeSp+(ZB?^iq1L>IlqOIEg$3Iu#U~Fh^WC8pzR9q>!((sKr%#s9OLbg0JXO=%8hvU*|5^>j>cPoxv>eUL?43!iL6(gwZf#eLIXm`!(?XGpK0-IIFq`Ad5oTX<`x!XuX0M;EENt1KeeJJjmMT$1kutEZ!-m046VMoyPFSu$-yr%m0u8)4x6ZBFLvgGd1a1@i?7_$WCuM@25@sqqUx4@W?g_7$6j3wPdVYHCSF<vZxK{fLb$}*=FHjaSE0DGYm^JdkRS2|TxAu#<J6Tp{D%ovVd&b1QKpW{rLkZa6NtpRAfS<%#~x*Ig8Yklj)P1ySUhY=0m0NOwObXSyr4WFz#SlWUUVew>Q7#=RPcH>X=Sjkocg3V$xW-}=g(+m4zEsNJJHl5rL|g<TW-05u|!z5ayJ29Bh%ja{2{q+`8o?a9N}yLggy+Z)YXXC(_Giwit-F7ye86fDJg3hj|kI&q*&pa%nKV>;^dlY9F(j?t=G!6;h2lF?S|d|8rc)^*t{YYnDYS5#((DhstuNkB;H*peC6!pAy&?iLLU|&-u}E-$3+2o4#m78(@QWOVtO7vw_)s5rv6g*veZj?Y|CpStN0;Gt}}A&37|_=JfPP?Et-{3<J^XJla$-*S@Tw+pW0_VvoQLrE(;FGB@*`*;ZwL3=7uNxB!W=XXrj!c;>Lr4?MQpfevj+7eOAm56x8_59#&IEwhpOaGr3TQRc+%N5<CVMapE}U3%PQ_fp24}x0jmBwzL!!D$ra&EDlBDu!Xu|Miir>W9O<CuHj6^_T$HzRP3xT7a8}ZSubTBAtilt`%8vJLi(3&FheJkU%P;oAmbuHAW&LjhJInSBFn91FUEBX+C?-e4Ot#1(dwH!!_~prEXeRN)ck&z1k9te=y1w8x2#l0PV!b?nlcc}!%a;8T3EohApFr>+&C*747COC&G^Vz$>JeeAEGk)215o7x7f@)Ej5=DWz|Ek)=I+Q*PH44pTcd=XNb#0sF<P@K0v6{L8)wIg@Zu6*5;_~Q)WHC;_k{L4D8|5+2xIzt|E3X+%{41J4|bv`A@iq#oPT=B_gLdE@-1Hg@vnE2c500(T+{#SdJ0VE>kl#JHrFF%Y3*Tx;Er7mD_77)~;p`iyG3+;v(ux6h_C1w0(m&Y1uMU^7zpyjRhmMe#Jf-&#W}N`rFd|Mc>g<EbJ~uXgy+%t$Bg*XM!Vp_|D~QboCwtLSffv1&4@l{K`~pt1=FHW4(P_^l;6+vVrTz{X4t(^28_as}Kt3@R_~DCL|%&3U<iXfcANL)<dlHLWc4|eCeTs53w8lX+xzC)JEVWpf1S%q_2eeRX4jq9*up$;Xy<_lZSW^B{P@&kAt<b=9)ZrAfX%sQJ5fC<x7JZqDhdrYPQ}{fH7dJwm7%iys>h!3h$EbA{#v-P@VP|c~yeZu+V`%RlVSj;GdXeBtHdd^LWwaTZeEbTj6AIFGKd4^LOr!;10g!$0)@I^>@M)!WE?*I5&X`Tm6zCJGJ8QB;h?cJpfmT2{j1ZvWR;ssq7C9lVTGeH#`@2V=ku4e1X109Lrx<4G*GVS&(ZXq%Tzx>hc=Tq(BJ;S>tAE2g3<r{k{F%4Vm~^w&8c?MUb6CAL@l~tD~<M+NNymZy2@0?_R4YiYtLFun*}(Nr{ox={ATHbTGq$p}yOJ4JoUJYNpBDTM>PV50?oFo@)eo-zSF4{_llCz@1GcbjR09`NV)^bl+=8ShM@BxYY+&RlUMC2n^qFeQaq&On@v5OyDKHjlfAa4EA;ad*Z?pg1tOC<+u(&C}wcAB#=yYgjk0xGK<C|S0B<xPbwEiR^_FPE8~E_hX__|{PJ%c(XX)vu5>5N9BJH-C3QbsWB7sBPQuH0{HltEpMMMvu~u%Z+~+zBngF<4ToAY3aIAYn9D_;b55vo(G${GJ;k$w{;ZYy0Np2h?<<lxMdVg4R57Qfi*bJ}?o6ZJT@03VF@@=N4Z@o=ctKJ7o@fR(EE4tb>{|9b^z#3=O%MhTK4cshoI6hjK`a6&N!HjT|XD$b1@$m82-qOk;)s`Zg8`sVf8x&PaMVxMh5WVVy_32tXM%nP0o2woRa(HsU_HJF9-Voe8i|wqUC2f^J7$dZ#_Jwa8_895fX1r*`5i*Vh4HqCi-k$S@`F|`?;5EBf1J()I2V@hJ<x=~E+`F^Qm|W<mzG)v8wmy5!$W5uoHgOkgWo_|3)Za*ZSBexN;B@WK6uj&>dmx291r1%QJ9;(VLEd)je<=Mi%EnZ>JK(JdKW6c3NUw$~1dX5`wb(ZmR`UAmfTt`+4yFpe5$%}H-BpzmYMuaZL3XwxJ+v2d;d#ucxRE|)LcvMBIBrXSuLcAsDC?uBrXRYVTzY){mu1A-pNvopuwro%=@ImV7du{f2fK#TYw7X?p}_B>`E@o|G@$yhC@2U7!D@H^+!uoumA#3$#cP@+lRnm`LlpVrD^qfZt6c$?K{BU$wk2GDZ%`9Q-VLobyMvD<vM6G=k-3c@yqKgEr5?_jR1d@F=6=DITQSd8G~lxHIG4KjedKJZc>Uj#7%2`ds<CuH?^ak^h78fm|2oHlqMy8(9UqBRnuecjz(PfE3r6dg{B0_^TwKS&Nngd7O+0<jF(jng5I9dAp|_U+K1Y!1b`v{oQ(RNM$5QA`aJxAPu3AixY;~ihK-(?|AEKT-)chNF3p-b>MP?0-%bPV;Tv^G5^t|?XGDK1f?FIY6g9*7OpY{HCZ4|0Ih%&dK8&qcnp6%kFo0VH0<I-7Z4@8o5=L?o$M!WNaG}D0)sBS|XUWWr;>&{-Ojq?aZ#n3~EL+_$9y>N@aC%i&P9a4j;wpY-vb4u<Mx^zXrfP0`zt>5KuK;h7M({VLXp4k*DQZXL;r6J~@rMj`cko7l1TQG9Qe5VMb`;%n~hFy$OQn9MC^D(t4pUYy^ToWTSl3my^r51~=*p6D;;Uil&w$R0|*Ev>P7-?9Zt%qh8QH$8}wbc4v4B)Pon&F@}+8Sf=fWGG`XT4%CjHn~DUcHaHK%nG9n@t-BF@0d2-*1TZt~BMCh5>}tbETqMn7KnKS({_rCNoI2rq?O-wRI93GLG3qw0!>;_yw4Kw4K-LJT%DMv)punK*Z09lp}c%KsURjY|8suCk1(nRQBAPB=&h*;Ns>dHC8w&BESgjD9oEfv|YI_v?^3qQ<qP>?q(!=XbRL7PF~JMo=~JM3Z1LD=h$m<Y|nMzO}H50Sm?Edj$R6W3ySqT+5D<daj$PDMl&KZC&|TW3P-N+jWR+~SSeAS3DlR`;05F#HjN{hLdptN@iS3LMbAR}?U$puWt5V$Bua{VTblU%DR@B(D+Nk*jr7~X{O?&3!Ep1T3YPkhe>hi6t`$Z|z2f@SG!QLgOW1)XsccZKUns%RbmuTJG_FoL1eifPh6-%dk03(B7*tM2<XR(Wq;+DJ;{;-?{)9p3d9|MN8aN(6OvN_9i7wE?s+qch8r2uiba7z~A5l(I%pHRpqZ$r(g{{7u8FtDqeUW=zU4}EvYz4s3aG&Y7rYy&MCDSaVt3;jC(L|ra;t<1CDs(u^COV(W41y+W%GM@Ee9kJ2T|NiZEKl_C(|d2StTb6!Ez++qu_@AJ%*(U%K}}Z48>R+P2t?8v$+`|%LXapjDIu*Nv@EGnPjp_2Aao-U(P>hp3u*425%29OB4fd37m+iE{+24wA-#xEI(@hPj8aBrdn`37I{zwWPJV@x%?F|&suP3UQIYs`-}HDQI;_@Fd5<Abp_-yC5Nknl4pj+pM66j-!4{lqz>)$joy^Wn_c1oCNcionwn7YrUHH&m9L5A$B;eYCvQ{w@`TfB&SK})_CA(caxfU}`-xg3*mIf=bP{zOy8IZt+sXG>M01ANp+<RZ<y7<s+4{xJ1Gf-`0mZhq56KB(MJ0xSp6&HJQB-_NWat5Ig4G|8-=7ED=T27NRE#UppbAT$Y>V8|;NW{2pt;C*xE<N%ne-koEuf#_Tz&cT->5lFGL|sQH>i0xZp&Ui&Qrf<ga1m$tX5cWqf6{oeiOQn?W@}Oe8|#k`$W1>|yRsDav;Ivj=2s+z)qGgH%?^z^*kjCaHK}iibEnJnk`!oh6~pupg=hdhbf()B({P;FPc8bt`W*$%yi~J&#VV=*rO*CM&eN>J`GPR0DIy4DYN-r4V>m!x?KJB0*>F53iBwCoN-AUnA*f>qn54^;iWPrFn<<=9R&N-?t+)n>(z{Z{8(7(?ags<BO%l&N>{7v#R&$g_=-bH@+R)qFQL~{V9wIpJXu6^fWUj-jE;~_-4oQP^d@To*?1;Y$6BomJyFyg51Q9Z*5`1Hl4~7jHtG1qit}9=d{-VWmj${Q#P*_=C^jWPEDbt$NP3<L5SsEGXG})VK3P>jD3|V+U;!8D2Q}S%4#^J9_&Fk`F8;Ahx6rtH}kSV>k)CfhNlSfmGb9(uu2<V<Y8{QVkcnwt`XZReE9b;RGo}a|j3;x%;6~{sR+DlXTIg(Q0=RTU5zkn3}&m*9!xo}o&PjYMlcWl7aQ*-1wkGrKptLHz3SbHDtq$@evG>vcH)`SX|e#&W$g^N$S8Q(ibBCrX0k{OJVp9y32m_4pwos7zUGIw>0)`hd$e(~`-g_Gus`t|6hW@PWmY*#bzq*{exFtwIu?q8M@Uo&|ZNlP%2X34pCmlyO=oZhA8;3fSU8rN!kw686Q2cp9(X;lQ2I3P^Xh*keVGM$WcmeTG}6FJpkO{Dkm4Qs)H62bJN2po`URYoezaL~m%()m7vGZW8Yu9vq7oKQJfcRs-o$EeltVkn<N%9%smVB$W7;V3V9cK2O{UxT2?hL(A;D%qa)2a+#yZfok3h_&Q@T~6(Cr2j9Rh14o=qWqg9i|wi;o_Ibf4!CA`cyb>CN8`9$71Hjfq&x%pQ>V)PYW7FMWZr0yfZd1_vzIwgDu*Xi4)p{yk|}=_-FrrL*ah@L13o#aEhSLp=doFd7^V5Q@mRvU6gLGa{}rQ$5@e^d-2qw+S*tp?=SNCi%oH!}Rev5j7e6`oK0QRF9zXgr%`S5}zI2r@)ND=Gp9ZO!!M4me80%JgTb$@ABV@~bvn?Stb%hthd3AAu05Y72SgC|bosLe%X)rs?t*uolfE6ic-i9yckM4E7DY6+updw68YnZ4*!`D_DcdOTi<}RUG&;&H4`Cz+OCvDp(M1$Pb*pRv4Y-kX8`EdsJ+J=0!bl5EQ17u1FxLAzuFwxm6yj6ZOM=P$k4hc~tr1>6Z8MQZvriDEn=5+c34{Z9`fbUp!$TRyVk}(j^(4Nyz{1J*@Oh~}jNJeyd%zcd|VyPXm@Z)0vU}XzLHWkABL2Y?F{aUkPXw{g7|2JzsD*UkrsENUNEBV`WhbDPadGX*CMWhf3>W@w&6R1m696`RyGIs<x-jNczOH&ik>b;IiCD888Q}OJ|%bclCYy`;@jb|W=-nL0c5Gw;8DQ4uF23&fBSfum|D_g0A2eLGTN%X(ii|yI7gCz|hWrsQ1M*;%88JN^AM{o8lxy7%eb(%UyCrs=~=<E$$_62nf9s83v!!w#i!j~#F08rDP5sOWdu-uyuJX2tQP`(w@)*%YGX)2vBycawtGNeWY=AvP0PK3i*jr+gCgx>3tPaman$H3KJu2=&@<eC2hOBP&OG&vN&<<&4u_}~EvvS~342}d0R$#ohEn5s}}V3#-GFjxNDUnTj$HGc#(F7tpBN0+_3;HlFyC(W9!72%lx9dF3T%i`EPvhc4~9udGBr>5iMiVYRatw4^v3`=?2<H!4|rwa=pX8#vyD7Kem2-;U$;SPiBs$sSE9jSwPXM~y^q-(SAwxT7WLL3QB7$CaTP-}M=?pB9S_qDz8I9Etnpg4PmPSzA`>U^PaGdN1@O}D{d+!}1?jll;AEsuc`Ej-EKr8CfqXxNU2pD>S@tzNQ)=?ZKhwXd&sNQkCbeJ4Vw4l12BM3q7?H4qOi2eLWFN5mRUj#-%E&?1XhY92NTu3pe}o?hmkZXk!avj=pKCqfj1*zOT?!lkiIKhOH-sIx^I!rh9Dp)msMIAaOQJ6HOe5TTyFC;XKD>t&f}bTd(C#k%$@@;gN{MHd$8nW`Fx2*>rmZ@+P9Ya^hv9{F&ku>*c+K)r@LI(6@;(H(J>VqgrzdBM_iD1(GI2f-o_5U;^uh5kCQ><bM*J<lLjkcfwq<Xj*UzvlH|IxG1xWWN>ERREPfV3YWXTHq7YceG8PI_NKHv7HfGH6*npy2{hGv%<)`XG2${XM-!!|6l!spWCq0o(iw@LpM-)6)g1ZHd?V#!-&Z|lDPn?2bvQMP!!53!#Rsn-hvE3H@{Na0k_X(w%!F)D^$^x8GmKv&Y4EHZxklT@&Y1_f(t4^rQp)XB;$vsXy$&c4+<4ar61T)TMJzbC30jccD#0x+m+#zd3#8fM0+p~i-()GCFtJA(l3!R{Q`v+4Bcf&g|IoG0MGN`2OzAWYiV<lThLzixGaxpO5?J0#$x>kbkrfhB3)~PNJ!3RR~dD9SVk(8SmyC!D61f=kDX_#6$li^vUq4_;A^*R!-&&X%X|q<E~(KE^~1#D+E-4xYSVMt{Op&M)0Xq#uW))gI9lC=qJ7cvJ2#}eXp=bmu6KE;7s;xmJ#GsWuJvt#9uVHRWV-i^B;ks&hB3EU3+hP4E^(NIUIv%2Xp#;|9D?I3I?a(e3_`!-CLIz3ZG^3kN+M$wyIdV0PT|zTGDFoQ@(PU0p}(Ac8Q9?@a`IBV(~mp3Gl@+F5+HblM~iAca;b+$x}foKb58GdKQAB|HiE|sV)qNApo4dCh1Ch8aNRc&U9A7tnKyRZ!jyB*>Ss1NI}%>jM<D)B87X<V9pXV5M~^$a=E6+gPnK@UeAQ&4Jm9Pnv12ND%*>laET;4)D!bch-Gz$EMbLohJq${_8Y2Z%q!FOrb128DsY;I`o8Fj&^)79lP`tV*BBD_N`B|&oS(k*B+yF>Hp3%z+%8fuFpI``ab#yq|Ud<mXLn?Ne3_EhG0}xXEu}9Z(Lr>}#!aGTS6~T-`ip&Ko{0V6gW!;`t^ERS4dc2)eJ+KW{!DsnfFbPaO*twc>{nY6C#W|K<!E~P=tlM({jI`;}#8axb3CV`lt3ONk6ekkold4s5Gtrj;HkrfOW)b!gD#<Zi0>1Coee(+yV?RD@w3w>f#1uYWJBAZi{R!{+_~5clj=*uI>N5r)su7zDi#j8;fTX0uQMGx|(0g=qJrcr&pc;X=x$h||iB%cl)F*)WauMix9m+n*%cp4oIhjO3CytbJu0bhGc%c|C#aJzhaR3g9qZ95voYB(DY0F)(nX*&iHJ2aIB<c8J3&k2$yGZ?tdnAcDVC7lMz6q;-T)WJ=<*rR6-cx2=MJ{b`f&_`&4!cx}HOML%TwSUGnutB}0_ZOy_RHGxOk6g*KL)G$wuS9V<3Ykh<HGn#5n1qdnyE#TTsxkxo94Pg`LUexk)O}`Js5XDwC54Pi!LNdQj!lFwG%@l*d$GmZzEeXf6#V7zKu!AW00A*bpJBm!uf~;2lLwoFP~u)Wd;zc`$GRz)p#?1_>;o~6_wKUg7Y3y1fcCJ!KwhvpzwtEkJurw3aww_eF4A!T)L}Fy1x~P{mfdR?kL!JkwT*7f=TKUWrBG^TrVR#>LN;wi&-MEM|;F_y<*MjCRuat$0HQn-v8af3-E~X4<Rwi6fjh@454AZ-GQ-(h-oC>wNK7Z`^T~*9G0|UGMptuKv5HNTv*uqp*S=p_}I>iyHiFJQc{~oWsIXcKj6X}h5>RqBV>R9B^Z>By$wfJIaH-WY7@CB!@%-IM)nw$JerN>%|3DErN^oxe_c|aS(9C#o1zThx29Wd`dSioT0L*BaxOpimLg0h2cY?QXATX=5b_?3D%%UlHfr8JAz>o9j@gC{kkPoH<+=VqtD~hI9?eL)GFoB*5{DdBoO3mr!`xo5ITipS38R_%T5v?Typb;EpYX!7c{~q@AX}mcYldc35o~)U(kG^5%p0BNOpiu}Ply<AC0yb{L8|a~ax<mbE?840ysBd2!w+|y7Xd5cWu(SH#JiuKef(kTC^Mega$ZrM3P1r#QW}fV9S?O@{#T;<!b^7sb~K`?0`UiehEN5-^z;;)?*Z9=PRAzbstLlAQI4l&aDySQwx0%-LGs3eoV%~yaeA>YbfCN4Eqw22o<XmANo}NP$lv!*B5?U?6i1~Qq+|bFeym5hcqZH7@7`rxi009;csr3xCbmVrKjrfRjEECKqGe8QLAr5p{ke-uF-u4;w=`*vNs0Ax>_0Z8&!N(jwV5jhl%D^GIhnt$=NsSf0z3dM;ecdZ=_;No6@Vi-`jCLs^drkhQjzZs`5*7Q&+CPlUtA-HhA%8LhdVc?Xy0*Xn|8($c|7oAFeF}4kqu&|YL1!%Oa28rXfQfta$)4k#40A`koFC2_Z*xF1XzjSuxFkn@pVDSVyrqRdf&EdQyh`eZ3MN-^ayH`k&^T;EzCf`Uo&cJQ1k0`5-MdM93r^U!YnMa-Ny<}_5Z%U=|y(~aq3a~5nO`5%lTr|YHzlCK-Zbi;(=jQ!o*YPll53^NFcW{=W_KW8La%u^3Jcb;gAuAov~k>%bD?=7TAPemgIR}DX0#~!8sZc9d;1Jz0zHKXxr8Tmuv!_Lop*=#VIJ`Fg|minu2XVDR<rCqXj;*|50wWlm-85HY&0fR%01xn=;lU-vz~S53c`sc)=w#h|F&Pt=&X^gABu`vxK4?oy&Ok2MIj?|2;gk;-&AEAF!q^sI$ol$Kj_BYp#w9=XW{-aF-SSF*4`Bfdym<eplCrWMu+_2ai{7Hk1$Uq!E9zFg$w~fCwh0l7vMXD9a@jKHG}(o7S~!%)u3V6i-`Xj7)1NG^(t$@Jk>T7|(uZRSua_G@4$5`S4UON4;-=)Cl1&La7WC+nJBkmsw7u<8r9hj;Yke{!&_UG1sB&?Oz#o&s>&W+>655d}QjLmc6ra)&IpLoJbwi=YZ|QGx{}jq0uYaLD}%OcM}mQGWK8O%Z}5(_qXu-ulVs%+3x0sT|rC&-x(L5i@`4FJAWF0Kd~nU6Yxcotc!SDSW1l8dKgPOcM?QCykzZDHRiXD9M1>?jkrx7og*jkz<^eZ_6S1MiGjl(K#ogf+ZRuztL>tUCNM(`xE%Ua!<HsOLM2JO#_37-GT4nlE8*02jpxH4!(eedl>kq25AYn+Q?z}vmE4j*>#HGG{m_^^ep)#QLhM;vsGap|eM(I*ymDi|{L^f?kvtWea&Blq9~q@*b?ShiDo})~%!fhuOBSo@@-bD8rFFy#IQpkjy(T6kwM~dRFX%*j0D=_p0l|jxjxp)hL;(s&BiRI4vxHg!vXZs@9O|eQK{UzIkgs|Q=rjCJwF8m(F$D659+;1(0FVav`_C4&Xaey!2K<ET%4Eo@6#ttlW-0|6)B7hp8zVb4f(tz7{e&T4N#|>xNN4V)N<QmMUZIVSf?8z#VZ;5<eB?3=x$=W)o#`%s+kRG&qr!0sxON-gWK7@GWsei|AFptO04OeL+kpS>u1u~`84H!GZA0$dQlJ_m3^@53{svHYr}L{uQDi9<%U|~w$A3Qqrj>YdrFr?+Vgp;)_`o}qh$}}%#YQ+W7NQ*9_7;4;m4Bnc%Qm@qN{3~}A$Egv5Pg?S;ZKmQePOH)d@Lwq3whreGJW#Xv^2+daSQi~__;`jFI9L@T1gh!D)^S<wVFRDn4li!>9BWU-q*y)f2FBToP#hbvm!p?K52S#o*)pB!tbC3Xl8n0%fP(j=0t9mge9Ov<=9C=Z^v>9;SklrbJXZ7-1v9Nq$#7eF6TSo&WfL~gsCO;aXTc{foue!4sNm`i_z6#&S&bF%sO*`SbO%EA=*Cj&u`$XNIV65fk+|)!U_}+Aij?3Vd3{4-}^rlykenGm>&l~L=k(~0`=PB$=K^pmG^_XJ|TN0&^ybRQ||TeUCM$+y9Iqu`jFSsr-5~0!1i3vlmdRqae_(!UqMx>y8<sy>+vc52_N(1W%Rk<&R4-oDBtscI2GD0C6^`AcY*b-=Es!hGwHjROURS?ty}htN$>U`U8>GBj2pAv_T-+qJlnu$>URay{k=?gj&mTpC+u^K81L(mXXWmEQS>HtgBkw7<~<+Avd7&nhC-QsB6&iZ)D;1r)9x#JJdehGVa>Dmxf#qoB6-5cK7|Ooh2EZbi<^1)<l(sz`ITfctKE1*n}VJw!_+`NU2;;y>5gzie|;ybf@H&WeP*+Y?vs)&NfV!C@^I99s^$c!`|eIWZsK{O5?^nx*kI<_UMeq?2HDj&XP>QCJR%xZ@BEv`wND-v9vb<c?&x|}@5sc3#hvAHG-!I2V|R4fnfQWKl{(YBuKoVxv1I&U-<Nj_97}c;N*qUoUC#1C^yTe)z8M)l_FQ|z%cQm(KT$p5CoTjoc;l5!*^24Mut$1+L>T$uM$afQ!$38;W*!O_3r1=|ehrRUZP=o5ZUmMekbqivbx~Wv1L91iZ$fd@^0*N`pPOP~Q5_bNp*lQ9q6Pmcx>X)pS0=|~u78&_ssp8wY#ac3(78&&bF<E_R`){f`ab}by#Ticd1ptCk?M`Hj>Hn(aUSe8x0~@Rwzg6rFewt)M3|X+_{^;0e3?vfYB>TtGs>vFhRokb8HM1>wnU7R-q(HM*5q476I?ZWt_lt4Hd11txf1Eiwy`U(oU-*K@&Vv;86#y=4!6SJ>FsbzHPifATC9w{Z}lNy5aAD}qIl~WR*Rp)@p8oZa8fAFM(>;9fu?N)t0Y)nJp`img?WvnN9d{-4HJyIgZEFiJ{8;DAaxE@H*Fdp2h9AZ5Jno_;C$A(24w!;_3GMf7|jk#;Ch^E4Z04G>2d;)2<(|HYnee<g3VFgpz%1kIH1h8^z~Xg`&@_B7q+wX0i<sP3Q`?BN6=8HrUMXCh-W3eg=7o;2Y8NTjw7rzhDM_%F$u(IEqlMVwG6E|<?)fysw~}rfk%<Glv1XYQe>1n?d^!G-CsPwUweUPhy&XLvI7fan;~X}$W>G%?6jzn&J1BOVMGIF%&G5Ob*Z>f5mi~P>S5&TVZE@)LMP4J#Ui31sbbr=?SfxXmd4vl;~7`htk{NQ8ju+oS{)8stQwgZ^>B3X%#8~B(Ha`3;$3ST&Bo=z@ur2&n8(<3q-t-LWr{#(9Hhw+X;a3946JoyV<XB`D}CF@yeWhq|HggZn9J7K)Iqr4<Lc{|96e)RR^2TB03+$ecJ9G6gmHepY*n{xl0WR!F(o|Ha*EPgL<WeFi8(Sc(2!~{#iBZXw$u^|J#HAe)gf%MBYbXf<#V!|OXlsjFI$A&c-y^iGP?HV_s}`yS+;gEHB2WljR;+ks)n58IubWKUMHjXgU&^F|IYG3hq~@C%D5X@<xA+CJzC&>>7cvR2w%hZc4dWy4I%jK@}D>AlW^a2|L#F{ZTQc*^M;j+3e3hvy8yv$T*xQnM5Enb58ISL?PAKbCTV1N_WJNagMr6uYTnaIesP%{%I9PT*Di>_0cp_C$>m~Bj40#aV8CQXA~G&K*w|3LxHNcz0)@^53q{-bM4>q+2#z^1nF<m}KtSMdm_Q(z5=?><X=YlPiJcJ{Q#llS$5wR8Ip{uaINFK8+!6qSY}8s24k9#Igsqd|aj*E1C6xT6**vy??cNw$ujqIsE>@kpAK{R$BOKXx?w-HQzIWD8cO?0J$iFX-|KBYex9zF9g!aXz(=>S|nsA~2#rNE?bN$>(ZFOS^c0NLv%|G|QwMSm|#v9syZ5ZQ&`_kXS<>rr2w^^?HF8P2&3H4b<cTc~cd&~a#v9t8|@jbcSZ{3TKcVs2EQ}5`aZaa7Fo`dhfmyzAyJFoA{FuybO*OkowJhDf3Z=-XNAv-8bG93t+_x-o`eoj98x6e8F?Cvr?e;Q?!-~HCLxAyvTklnGu_|Ta>KDg{$E_9NeL&}xgV#|)d?J>7oUxyGzT?pHqs6ULbd;2})*!i4Hj^6Ka?}jnxL?Eo8hXIBVH@~>v+pS-6Y^$N@vtx=#6$;t>EIT^4Y$?G9|9LmNjtgf=#xkeQ3q+~JBr*9=Ix(G?PK|_-P?!!7XKp^d7MH+CE%B&{$WcDbqg2N18KP>9O_3&nWW)rN;U1(cCi79JCKw<Om7BlHIGhc$fI2`@MTe?JBqSh^iHXIo5(gV=l59Yh1rwJ}&4B~w7Gp&kTwsDasud*0!Lu1VNiw#Mie0o5ts`O?7)OYzWMP;I&f)@v3knP(1?V^!={Ub&4HlxXp~8j=5)wLPzz|{XS`$N+Xeu3LNm-!H1PEl6Y)Uqh;sHciB^@3e5+J22ls~io?RHSEV~;KEx3hE1n6_+%TmiDgq-6cN&lj~pI+tC6TxQ3fOZgasao^>RsyaBxkYAMR<mDKASOL3^G-4XPhHuv+J_(YEsS|U0kjzPvu|zG}cTtPFw6eu2lE_#@hN||)Wge_U!hK4s0a++83JM8fQosTnz$TFbOd3+a2vk30C>~&f5=a7IPC`a4Atn|`fe44Af)AvCgXHy2hZBH9Bc%jThYBo+@DUR7@hH()EFFx9MgvF#0uCTGz%3vjG?xyh!UDzv(;y!SZ6rnzj?a65FdlgAR=UiHX5#_^`IuNfGWY-?@o+967S0EU1<U5Mv0ykSLo^?p4$KGSk)goh$z<>#C)45nJuD#{9~zNQ#)AQ3VWQax(Oe>!c-k_&<j3OinG7!7%^407b`~5To=F3#NooRpKmu1$Au$gWQbh$Nx#l4f3ZxMzAUg5zQoKAgIzM#}?DjgA9w2$EI?DO=UIzF<oBDu6)t&e<N8NtvG#^+LX>{bAb#j0Ddf~>N9H3B70C(BHO3C@c*19NkIoW_N8_{FpayYoPUn7jLnb#Ng!dG7Tw)Ock_mlCG?rp34^Pb39QlIrY%j~AdI<dm2f%S>sdm1@nmEPzaEJ|dgGGsX~pc45%DH&a9b!Jx4*_t0XFziKe-*&&)S_bx#Y*x9kc-&40Bo08Jo1t@D-v0jRtq(tX^zS{WYO!!V9hS@vf`OkVI2R?@+#F9w@<OgyKR8Gl?)pv?=qOh@-;d9hBt@WkBR0L=hkb1z?lQpbvg&)68f*aaLf_}Fuen{sL!pvBK+@=30|reMxQJ~`t=>A<RZ2MbN@^#h9GJ)L2(KHryH}m}0!1MBtoyz03{^^~eCa#4x;HskNCS{AqzjS<Ns>BDx~=|LpFuMEEbCbezE`Qyp|^EWFN~N*;j(om9T5-PNaIn}Xf`N~W)rc<MUe%)Pzi0q1_$mrU=38F8&rdZ3lS*%p+5wR3JVH~2o?QM(J=OiWx|G%|BF$PliWMuT;!#6TK~pv6gPd0RjL8EdKG02AZoXFHz$6ADT|^%$n7OF`)ife`_mgsz}7Zc<M(RHlIVExNfIiepd{GUK}l9-qGLOnMnuM>bUZaXW;C%GB1DLJQPzwkgI;x`0+*$JMRBR$h*cD0pZQp;d8r3#MxX2Ai?z?^@ta^5C?ey+Fac>vbMf;TQ47_I={9x_*Evd${4ofdvwky;F4}y1-2OF((do8rktw_GYjl5d*?aA%4^AQ5(a`+Zt|5%;+(W3*zxMWtn6k}B`shv{a}=3B?gd8g9LG*bq|-rspg2U*PKWX9W0%<%WmA+Pjm(wUh{7EiVb3FxPSrW73T>$n>c0(R`rqM(usd8na3*CJR7E7s=weRQ3(e>-&xd{VGea6p^D}ue%Z#QzGe%K7(<#Pd;R<&`tr{uQ(ytiBoH2@B7!iAEMGlswk~x3rc1pU;!@tF-T)Wp5qdY1jCsUah<)Pm#qFhOIqI@Q$^O~rvd4Y74f6#;BRO+1Pv{0PtO)whEWn&Tf-D_U6WKv4h!KeS4J%wSExYm5A=^j!j91~QDayE*wrbfo3=tt+ogH&Z%lv%F!`Fu=Dvp%0sW1B`*)J5?*K{@TOEUXhpcP(qhYho-^=W(paB;l}-p6KL~vZ9KE#Kh32I8Z#CP?d_K9v*saPINQEK$ppKg*1BU_S!@qQJR~bmWG^T(I-WDrb?aJnV5<=sOY8pph6mxfm2adG($XPaVBgQ#m$OZiQl)F>N%qtF$$wPSteqi_Ms6|4M)Sd=qqC{bm#J)i&64Ie^UNS=jd^zVh|sE{400)`^6~bTgPv=nc}(k?iF?r!dCPK9^os$UGetV`xNfH;@`iH;1!pk>6Jqv1cu*k8%Hk;M=dI&G0$us<;)O=S>{JZYa*NsN+fdl9)t{6M&6SdEg%FBH2BHVTfWD(Fh&iP4jH5b7{K+#j_^hQ2ScFk@-gI&4!*{4x3wj|$C2B&4F5IPJUcogjj>%NeXvvGDbmnM#6rD};j&Bi<^~e!>&kBYE~;w>{Uo%GcWMUPyv=uOfj*v@k2=+#7}3B2NdgB+vdB>BKp|ZqX{cPpB0JZ?jcEY$Fqi<vnK2U+j}&<_I?}J@Z%!~LEB3KMgJ;S>v2HCuVHb)Dw~(=7v5tbh!fnCPVWX6|m#8XWh?s?)_|OhSJCC6ZW3$m<WQ>?pjwH`)CWUZNo7N<>kj$@7y_xJ{im1jTA_GL|<ie8dUSE$b=0V-NyTn|C66NC5G?)ZDR3r#e2Qm;DK;k7x4v;qB&9E@=fr$YV09iEHfph!Ofj@qYW#-IiqH5!gjKpfve+dP_22%jqBP7OLtk}igMM(shXojGyxc@V=dC^2<&e(0}L={erA=5E)EIBE$$w^hqiRAc-W@h6eYz|}WFP}f>?Qq^<!jVGnL<0c7+k7p)ez0}szaLZ!3j5q``Trqomyb}LH~rU4qg?qI_7-_3hCN?@&AaWfjZPH|?$ZDy3sOZp{;K2(gm59uz+&BXPy4ez98($Jzsi4=CoTGEgC2bu%2m0Kw<Fk(NlHHH(XorH&Z~EpDmS{@RsPGQ9Ng#LpgP*(Wkr5V5esNzBU9;6dZLQK&V820eY>;YSb=8IwSo{D9+N?~G9PST#BzJf(7U=-92y9X=`f7{VrPAp5gD<`23hpox60r8phpBl%kW{+h)v2jmXNYB3XUNG=4lagTumED64*eD^qQC~O>Whq8&x(#R3u3kWno~h$j@At>9m=8>1Y`m!a+$4zg-NnM{aXO5kcL_)Yhg9)`=ufrGvqqz^D)ZB)WbK@riSN(g{7lOp3%ySS}P(Bs?ArWpzx79lAn(*U7AK2(8Aw<SUHu#og_E;HuQO`<&;-Gs6Z87bqrZs9>mw&?2W{Gtr6A=tM*~?XcAjKjoS*rbr|~%Ecs-$s{Bmf`}N1IazhVcr6WaZF{ba!?YZ?-?oV&NpcMGs9bVVI;xjPRW};;ZQYfutgTpVUhf!*#19y$y!w;}|KE9n8$XSa5;5(#nA~Q?Z&Vej=-(ojLiy&GW9DY*M2yYv5&h>Zp^Ww=aol~lU?+Vk6iLCDvlHnB9S=3Bis?EbH!T~ne<M>ztPu=`;i#&lV^Y$IP@}_bz1c_(V}Yx|>Q1s;jSNWyih>H5-~a$PvA9qW4FUvpSs*4}Y<!VOjCop=hGDo115>dJBClFyQOgq532j_E(fjA%%XaM|bhjP9zhg5)>3%nE@9OF=yLMU`^OK>49%SjD7F15ABr#@UGAZ)yw%0t$C@i8(4U=8$T^;p&Ivk3_=}1zi8UoUQY*_1Sw}#iNm{acyFraQc6%pNpEV5CQDWh~^6LU*R{6%Am$((FtIv@`W4<c99ga?ylDscXPi7uC2-sojFfBn7A8ftXO?5tfiayvbw5ZT@vHTq<lXqw!z<Idbn3dMGYm?2c7u=2)K$=lWw6XfmjQqv@&a79@b3S&K%Sy|fexq53&%H7z%30o_^Mgg(COiHMB`D<?-faowYqx9PhiI{0D^oXNjRK}bk?CGjfE#xCZM8h4jI;bT0=(Q370001!KmZsXCKL(8@n|@jC0U&62jrnh6wJ>g)L11VPw^N9GtekxNPz(m7zly@04#FF#8+16X3%3F41rKxU#zv3KTJ`m52Bg*BkL&xcYf7+HTuc%%$coX`<5>BZ$<YWw(@|FGzv~v2rCN<9Ex_ZA3GUk<UG}vT)!3~e#u|~PX7pPo@PmJG;Fqg&lfCI9E@Q!`?J(z!W{p;rq-e_uaI1`kc#Btgu){%5d<h`p1@#;JekgD6(OTqeuf26+qN8(5&~vHW8=HGkf{eeLH}gXb_K$5WoBtf-AY(Un5krj7Xuu$xzr?;5$ao1No{<<TP>sBp{>eo@gk?mndZ^-L(|Bc_X3iWj<*;xh&<h~03(PX*LF>Oe7>h9b1A?*aK&29ecRkpt)6i0<5zAM>%r{45u*fm&BA3xvNFZFB3EK_POv}}EpWtMhp>`uXoFZRRclf~6k$B+Zo&KH&ow%3e0zrIX>7cn)zv9_<1+nCj58s;4zc1Wdn(8fuRL4M_tNU*N@vn~ahay<r;2jfLj=<A(bo~Xl;-Qu#kbEL&$1O~{r&?6zGK-_ZLCv*To$Dv>AbPVIB#(yucHAK8+z@*f`Vx==%*MuA6oTZQLuHs4}1cExWB?Si4IT^RO$UFR$I+=KX^eBSi!gB!dnn(S|A%bCvv1N#wW#9B68bt#Z#TCET#Qpg3m;CJ6BuJ$TP*M{Y802kb?2EaXLS;Q~p@I4$;6Ga>V13aTtc2B}8oS`%^+2!c<I37>V;<OI=|dE<Z!F_<zX{dcMIz*F<q8;?0DtgdHrUbZ1Hx*F56CR{x<x_g*A`*@OT+F*tMxs;GVH!=%iUsT;Oi@RVPl-0lH(GD_Vf1=*}Uwy3V8uEFNzAA^s}W<oD70p8SZ3$(<w37kq}pU$%BTJ6L8*gv+xu&byO2@Wc-4JuyVDuaj@?*us!lys_(1FO!aUC+Zmv521zd;N0Jt;`{bH5M7TzG56}(EDHG03r{Rvs0pW)MB8Xx9cw?p$&C`Z~~Tov(FU+IE_T&6Ll?j20Tb?vEC>%Vn}3WN=HzM8{s3fLWlP&>84%{aK2f#@!BVWorpZUKBS4HqJOb?PY&Ko%_wceK8+&30vt1qBCdBasDL0UP4VKJ@L8Bj=}qz(bn^;CTp3%xbJka7%7G6u`WB!AaM$YQ=%|_X8rkR-t~gmfilqbblF^(Noe9Y<SY)jMT-RJe<}mOI`H%)-n6>j&_Rqd`u`$I}`*pgx{XCTBtPrb^6uJn_qk$L_wul<6GP%kC(}ErGBq?(%Rc_zRlzi!WC>fWW+>OKB@NPmp)L+K0F@^-im8Pjf7h$DkK76H{DQvh9Y(%|R;rda);GIq*2B|{sX(v}RV9ldHDZ0*5Fs1Zg17%qkw~1}A`0lj99wi7?bO>n478<=;RF?SDbYs*aLZuU`7b-Y)(6m}C|DS;qOce02X}fVqO`Hbr1=D&nm2`EGqVk<VTRx*O@Ys_IQ0OIUig&4V->U7>d%_l(nno#lV~QmUNHTqC>SJs}Pp*3NT0u7ZDw(+7DA10lTp=KN2OtEPZQU!GV*{-ro>Q*!4tR>ZH|m)1sUc9@Lf>=fz;mKmWyuRrnN$fCOh!q;3z~|h)^(=T1gH_kbtVWC>Wa*%x?xKW10v&9FXA~n(8NTQxPr=@#BP8DL7~H@t)ZaKgW1F8RcM`sjS|`UR>Ns-9YAyMVpps24Ke9-TS3KrZUNMyNOSOA^Pl%vREfRv4K;VvxmD4W$boj}H2=DXQ63hWWmb;5vBC@SLO~rJ8>Rw^C?5g@8aXyZmE0-1ne;$G8$)JdfaUSdf4HyC5ZsO}q^1iEV0-%I&l7ncBh!>E^aFOHFbJcP2f$<;$tyZf=l`Ri)Y+V=&>-R#YR1)ZfPw>$;nQ;<{fgV)H-Z)m0v|F6rVRf%c3AZYc4+gp_0J_B6rVR61opL~?7kTFx@rxq3&nli3J*Dm=8a*$(KNm&GvPthR#}(MzZkRQotE~kcjleB@|m6;%@7khP`%L%z%%6}DivY{)|uEFtP{vm<BTiXD$w`hCZ3PaWWTmAv&yAp|K(cP<zE_GLOdVO1X^n?FPBnGCden%%SqJel4Pd?6G#8Qq|-L>;WIxa;ekGr+=*>KrWH)SzvWGiV|HNli;Q&A4+Us{9h}(123Jfw)loZfVa@Uv<k#v$zpYSO;QXnCweyQNcst|s-86jH+$v(5d%+n#-|p~ey$qk6C?6t7CI?o_i1xeRxJjR8lXO4g?1@GpXMp#E#V7%U9XX|P*o}7ybl}i#aiU<_fNCp}kh=^)J7GC9(9;A;Aw64xQqd6Pjko6OGV=CE?qZ@Nbk!fa4hGhl-kAWDCyjl(OlEQd0G>vo%+tjny?j)Cih@>Ub6GJ89uCG?DfGI1sUhX}X=j|tln953DXbmIZ&}vn<z~-fRwCcB+?lgZy9_0MPz_DB*LfQ0pf0uycl;QZ$_-?=XID5O;H@>4BU<+5=QdokhT6&{Q2#e`a9SHW3S52D9zcl?s*7k3wPf*%<Z&e}Xbq@+?4E41l#zL|aU?^$ldW5ek>I}0Kb8QsuYHh2lr1dO8tJy%=l65mcAT!^n~TQ)t9>FE0~m>m6(Us6P5U4gFVc{I(6%9^DzC9>GFY+E{aCa1<fYTb*u0Q!T|MH#+u^_BrR0H277BY#JjJUMN;ij>hYWDK5kLO$69>UoO&(W~29Y>5lHb<gNT4-eTyHg$hgXPoz)SRsi()h*e^rSu0cGrO7mIWr8Ed|geWmHWkxEE??Bg{P+5Mb$y}GVO`+J|gvVCY$p0=!(TM$lveyo=yEH67z=>wXgc_X-(sK_Cg)>Xgykg}Ce7DTT`Ycbk&J9VKtMy2zkP^A8O{eC5PlH5K{;&+M8Ixx_TZhGoDy87V+;a9fyW+4w1C=k?6h%``aN{6_CYV})^?hiXTiSGpJdBgcT!~z;R9!;X<DIe}dy^;2jxa3_CBkzC~=uN-u?;3Fp6^6=GzHJ~f^vTTbPT3in9W?}c$+aPW4qoqFpLDBi@b41CZok2Fv~=tVm=M8V^7)Yf<;ucH6ZtI&Ek7aVGE{yimC+$RD+weE8)XE}#xO`a3`FGk7)q7|Y_X?iL2Nk*&v>yLZLYdB1$G_o^G|srQmg*?ZdoAhGX)xV`>bXSJdcJ#MMdW2Lb0CVMGzy8+5`lJ79gJg;!faRa83+1bZO#JRW14Xn3<tu0|8J_90JG6`}r+h^)>)|nFuNXW0XG4OUw9`*+}3QWYfy!N>zd&Fk)+1wthhBt>1Ko(xkmE82I3lpjL>D4BJP}+FnrJHG)x=Dpi7u<Q%McB|uR8>GzcD1U<Z~+C2=i;Avyju0kWkWcR0bw&1c9FY54sKrFerp0}FS0*~-@+yGM31TD1t{`qql8GiE6PA`rSFs!_|Nv7O;5YZ(a+tEPXOtE-U+t72IDr9NN0v^J?XdN72R^UOrZ~mGx&<0i@OZg<Kn`8hz1rOj=5#(0eW#v0)R6${kHO^@@r?^dSYbbtlCczA1B`I-riIwP}j}6=p$Sas?Q^f!|{@vz_l6`hw&Gl})gTt8ed2AS=#$N6yiE;gVhUR;!@}YC9O=(oaK$Xu<4<IVsfUj>WTHECZDo(qbtL<aRvvz>WXRG2ov+lAKSe&0AHdNg1k6F3vPk+M`sgWJxd5cGCi6bNl-~RvsZc$c<RaIU~(wyTaIa4Iv_>=}%2tt6*j`7(ErK9gzuTD3?0{c(qHkb0qPc{W1KLyiOKUy$h{xb-1-)x2|O9_yw=D#pOUb=;G7OIPw(9P+e^qZ<&3Eir*1U$P$I0Rnbgwb&R!sE|sdSe}9=`}7(z%t=VHGjTRc(YAE+EUh64(ja8()!+4hl2yjM|9K5FGxroBInC*o8s4%;l>s+5wQh!wV$j&3!TjB)Dv7t)<j2)eZ(5{sljU|eSDOKO9bBA6noRzb|kNc%$3FI7>k*&&oAS6vd}4amHA*#1@T)P-MPRYGYxQV{*9?-zD8NgJ~CalSIc2(2~N+gla4|Zta4-xc>zvseHxYK{+DM<>J$+P!3v8ib6xL|%|7m?VNu_$$9vQ4)W4<Ak8!1nplb~+5rAR2>shWL4Y!<1SVA#HO%BA&HAPZ+Gfh!A*=J28Pws;f5yNrDL13Q7evpkp52Z{nXW|2<A|hCuEa8cR^{&}I0S~I#8G0_mqev)7uvmhzb`g^pL!bAZFTfvM1|lp*ctL{d6nxg06P}I~GEzCMsSpX;FZskN5?I2?q|Q;51-hatjhJG;nPIR-atH?fbi?a7jHN4)*TFYic^J-W58uRdJQHMLMIuRmbKnVXiaN3Pp=4OVFpjn^g(;&wI;6wxfq-=)Zl4?zN!WVmP2vFNLp!6()}^BI$s4~X^Orti+JgHBbN95g9A;l`r%1Gscmr+BrFA|rf+3Q69|LVb?C+PPC3(o4KGw|sDB6LQY|22n=>vcUzE>yR9g=Vau+DxDgMU!TWJxO|m*0Y;QaqYNMQHbFzPJ5t>fEbS8ou%L-u&gShO)0ZvNX@CKVTF)_Q)Q+cplh?{?^Xk^uF#GOOtdb#%-&A6AFUHL<GvEOvnf?X<jE|!h>!&jRy!CV08|hAPEbN$P_2(P*dG;0Wa<yjT=!!%C;1RVxA+U>DMuG0wzUlIDQ)}M?QPo0fwK2oIrSNEA^^l6Z+PPQLIw-c++*(Bn#CUHckQ}GnC5EwZsA*$P3CYL7Px!H3Cujbr%A!V{K;C=1{qIC=5rhL?>hfb=shtp_vmr8E&3Bb`Jr_14yIK8l$V&O#=cD>O~)rgecrv^6byE8*AAzh%d#dp5TJr=+n$h7$jO;3A(U@#~r971B1aD`9}R<nj~Xj5bKKI!4+GOny1$*2V2DOsSYh3^?Rto9N(RBZk@Sm(Nfx>4o~1YgFuiui!OxJTA@i+Ef~qVBNm2H{{%PN87qcBb`fNQb1y7PO#)wzKyMs_b-w*g5wVb$g4Qd9NLFzv9P;LSaX+B2EtAqY{cEW1u-h0F!N6=TVIOW}DSb1}9Q^s~0#GLojXHlNs%6J)RiLT&CN%M~lX$68EathCVvUx7YupLyn^2vlrSrEmY0n#4j>fgy!wlu<qx4{wZ&4|DMh=#Pe|BnUw}>#JV{6jJ-SisWptPdWwp*>VqH`LEsu=<+n?y+=Aj0ivMUJgHG&WjM25>J<l8jb_xBpLE9*AR4vTtCLQa}K9Y0XwWBZzD}t5{@b!#zOb8I^>SFZs!`$5P4%g>sP|)u6Q#P~tJFAB;qLksZ~3AiY$B!~Yij0OrTvvB#nL*5Rp^X2oH^V#vjw*OVf)3WmGIYR%w~&|i$3Bd9kvVUGmV8$Hoj9V`CISOS0W#((A7Euh_0aTyF>>_MD1G}(Rs0ejw_f`N54iwrXx@&|-nGbkAcfU%{abT1+{Nw!H*EHsONO-&_$Z$i>Bm^!1$)x$d>0X=eTxrw_ul_Qa%EAg0SnLK|u{YrAPen)J1k%izQ;)pAk#mGGdStobK>+vNPpW4`-3XMHq!0B9bmz3F4hkrB{jYz8`n1TUr8Y(iW7pt^Q?Q&bCssaDpi~O{Ka}C*A>Qyrj<`W2yBID5h+SP+yEeHtGKdtk_5YQQnf%bvMSXhlZGN+0Suz+#&ezV}BO&-9&dI57)z7)pt{Sgi=evTfb-lyCdU23X>JBr*!nIjLHE*aP0W6oBU-J1Bg8>;~wE``TtNNolq!UJyN9Ba5_BvV552hCrsf=+a0LEc?d&LrH7N#FI)80vlbHwm@y84`_cBTZIX4=fG)GT@1Z8p3g8TgfYJaXNkv1pr~c3*RHzXrqFZ>z&K-#@JgwxQs1p)Lth>-s2WvBX7})UYw$b_>&C@mxLf2k*#$|vBjx!vP7V{nKUDZfA4~xe8zZN`rW7&h!@sB@rDyaQUpiUAy^x0U`#2;^jY#9@eE5ZDw5T*a<h`Q`lx9I2)|d_C51-A;p42<#L=8)9N?RL`}9R0{2&dUyw-B;!PPHC7%w456hzm-nr81GSvG0shJ$t0rPP@6*$rc9_=Ph!WMT6n{8K2+Ow5ry@%|Blx&b(X*Kn6nQ!@NL>neM;z_;+gC65W<4{q8_9_%F-O9Co`RI!w7e9kZK^h0j=DXXZ&AEj_DcbhvRmn9k=_tyMyq{C|16k|5~9CRPGRnbdXmYam$B?qeW20!H2Q8X3bSiv5dbEKvrNK8_9@QK4+b-%ghrl(TV>J3T}^CtpD5IGjeJ3Pm9F==;^ag)xf0Br63{{6Lt*bj)_<~0ykmKg_K^0j7cO1ab0?5(dS4H4CELZ#!;vH06`p~=fH4&EWUp&VL%&o7fm7)iCR$EITFQW}P+qbv6D@c%NiQsrY1KIMl5@@gYs%`50qfHf%As|2!Xu2npvl`59WBz%`sgm`1F@Tb-?GF^0YjPIJ!X2srhQ5@q1ljtJ3lIVc)#DQXr)&Z;~$j^H|jOLx>LX@b3DY|73vymnhmLxon;ri|t$A>^BX_9bF4OYP=k;9MMnj}OMZ#1PQ>5FozXt6X&YRRO6Rk5ot?P@szULGI2#84XDr&{r)r>bbX$Vt}4*?Arj?y3c5>LO}((QV2>UJ0Nwh3=$^X7xO~E3;FOMA)%by^o7y-EgZi>K7uk(!P@vqbTfrpUtVOcw9a>gH(A^7SfmKQd;Xz)ZWI`j()@@de6pR?Cq@(cLa%ef>zOhWhRliv_#B6)d$?HWt?BudFp(D2xhGMkTEIKgt60aSTX9X%n4-)4G5ZAb}bzmV$#sr)nvh60Fr$nkBtY~qEJ*NKul_yPBWSmytyKCbW55rpwNoMaC3yd{{zpHp;FW&Yb$-=C0SZ?i0}V*)g|gBw=}S>v#K@V1TLoum)#PO!Y{oBjC}-xH*2wn<_*@|_LdvOI<39So(zo%+n1aM0i6&K(G25J|7JooWE=88D>d(&$7k~i1?;3>K<~JPR}Y@gl{|q8IQFVZsm0}Vl|;|3lCJ4JQB0N(1t3GKLU>?=*mLu}^f}_9W+kR#T4=Ft1WLW%&We$qK~zt!i4!Pi3W!0ZKsh&&3cU&32jI-<LyHovIv-pYLbtd&Xp<z8)KI=3rs?<9El?EGY~oVtQ5_d~l~ay3S&-|9AO)v{H$zM48;FTq$op4y{v76>G|SAOkfKO%Dv@QRKHKJwyLKCNwUdCHiVsL#G@Kt_^lsPE2{G0cuM!~&RhE^HKI%!`jcOEjVt1^ZKz+`~ak|Aqn53l$<+a$T9Mw2n)G4O_T;^-)gdIUbT|lMum_YG-ylSA+wbFY=k`n*FKyR4Vqu_0F7$yCnD{!W*YSCx^U_wze+XlN9)&5QThv>eYrf0}Lv@Pqy?ck>PL@6=5S=GTMBNtPj+8WdWb`z1?FsF$bH5fWvTnJ?2?Z4w^rzK~GfYhp9F)T04?ERXQ6@K_K%F8ENBMv3>tctiF0*@zx+aN<=DH>uOL3QXET6+EP{fsP>;*Z>FtSK&JRmyha>geYE9Jv`4xX1<5^O4^EUZ3D)m(=L;-ZoIJ0yDyCWthbP!Gxq$(|&K>H?#tv9mG8y82k%}NY*BVax7<Q247L*Z`n><CX4s<Oomnuc&<FAA#0jqPE#6Ep=mGXWOl0ciPt#;umESBAy#0soaP)%5;Qnz>KMb}L$MK==)d>+TF*Mo&xZFvFx*nuGLgjBThX?2JvBR97wu2gH{y0P`U}<XbTo#73E?QkpHC32?{#t9MDvSW*N1c4zSAipK##Ffg_8|7UPwEO-GacOXa0Vn(KweE@oKBt_t*Jh`8W!oVN1uy+pLJotFA2w$<s#iaYF!M5@5|CeSsgt^$L;JemiUUs98r_->yP`+tSPAXA`c2$=N<+#Umdpds>$PS>=vFSGxcVck^jDHA{Fs+}$me=?nt;8u!#E?bZgd0C=HE4R|cT&g8RAFop84v6GM}XLOO}E($Yp=E`<ieTv+#UID=K8(^CvpD}RXW=6LmKdcW;(Q7PWNRg|fsdB;LLxJu!65%vqH?KvI_l<o9zpAKXo_&J1FTU_WO1wA+_PW!TUMwHC@av&#)ALXwbzsVY@Ii)PQ7s>Ueu>keo$ij#*(D@e1S8FQPvU)4kJVmn#M1{m;q6lB;wZ6OV*AKymtLcI2T4rfO40Fl3gSfRa%f-E9g!xFP{!~}CUGCoGA1?oO}oxl=Xh4`Hx#k4Zlz)JG1F8@6Bylz|MU4vM(!l<%Y(hcGNd#cPaBw~OYK$fggTyjtSE70o*h3UmSTOSzS@S(x4x^^U=-G*#1?>wib^^_kR)+RD6gB{P4m>`y}gP*U}>WYm7heVO<a3&J<Q#^IGMSbZY%hph|eOro#~{7G}eO^g(#~bqi888ScHIW3#YnWktJT7nE1a+A3D!#zur{9IW&6FRGoBTjNvyHkQvZ$=4OO}fN!QJAUASa;A`NBG$qG4OjmX&l&n-@B^J}WC?9}2tz-l&sT;^9))^Hgh$k@y+$|!}3KHnmBZB`VA(t?5zN|kO)P5RVA6}hM)?jDWkxXLj2IR3pqN_>)5r=VD{soQ|?o~(u$hu_UE6D*!XTKJb6&>Emlh=SLtZhMqxK<!uP$Y2n@_~c*5_;<?G$gPMta=~02c!d;w~hCup)h7{f_ons)&lW-N*e*+UsW^_jFxyvj);PnV)shKq?yhgs^&k(BvN}@PiisICix(U08}WyA!-019+%%q6Rj|_y+bOmVP^?Xi=4NJ8A*@qr(J9{6I+^^O}b31$Rcei>t1-afog&%1<EvRbKbwyn1Hg8l%BYgZg!B6cEbAQM=D&uz3L4Gl6~(uKI>OFQ}7lBkko6h;0~T)YE2_NBOB>+)mc)K=gb>2QtNK&t3PxQFIoaPOb+^*OaJ8MzF<EQ-$0)6j<WLrABK%2s;?dD-qAcSp1)Cw4c9ryD){1djFM}P0&8&HcSPy|K+?;p%E2||Y5eA`^uGii@~58z*Q0sBOV?~WEntPjEKp}KI-MO2HJ$%Ulo33Rxs<Zt&#`guk=Pd)Hmhg_4TfJsj`NKp8ES!nF|1u(Ea_COE+G~pk=-gI-Ei9?f1Wo2LFM1f4h*`CU^{(k^`n7>Vv1r&kSuOO$KhBLE0aX(cMbxaP`r*y$pI2iE{MJ<4jEN5%hN%zI{<zo1Ieyq!cb(cHK5%E2QminIcglRbAuEa>Xw2x4Q>+CN!6*<lYn&2-vmlDj4o!dg(AepX7p<iaxucl7PYXGwf03=oJjVt#pJ;tG%eT3!NKcY=isb14NouiYEYrtJ(J$~&%7qZl{#yE>j-l&0aDr(!^TW(c_1p-=@ObP9-q2@Q1lrkF>rTjFMN@@e%)8gKOjiUVYZK)AV{Q7VYvWBc9GY)LPNo#yT4!aynOLEV5eWLMgBxdlfrM<PJJ_q<-)*DlvrX6v}9)`z;9%*H1kpKnTC7AP=OwxO!DrkeK-dbyr+%y0SNXu(1O+ln9Q~z0S-bFvXI%(5}<%tiD0;)gR(?0=|9iCW%Bat$^!{{74Qu0b0yJdcC|b>CL_q0fx|iseaydmNhYO|#-d+<4`8+(NHQDZ^o0T898N1KYG#`Vx}5OkOzAQYkmjG5A`a!snvel98`jC409fNxEn-<x>5~9I6A)+0kIFNw_Rml2P&!%y@i#h9O&7TVFN}CZ^@x<djC0;SM>ZAB{j@ZZqu;zWA)Uda(KpmOwveBH8>Eaxx*A=406{5fyDOb4O3=!da6)lQ)9O#^p?e5BV2NptzUSplbO+;P()r}V1rJ+1qIzDEg|hO7au<Jx7#UIwODLuP_;=8%J`?mVkSgwr#__9n#CV5sSj}qIq;9cw^RpNs54Y;_*;+fuyY1hA%V9OZ9H%)!VK*ygi$Our=q+!+u+Qj+nBeQ8MeB2)mHXUj39+ojPZn_$XFgBvk3Ce1Dw%Yxw5DKKbDP(2_c~i-Oxv?21~Pu-AEzvg;Sq>*7-Z^4Muj?IC<ddpoPCoQ?Zfb>l;nWgvTb`dB`xg^WQBr(6*K^fj=IcPPWd-p3$G2j<kjM_{m$p&j#OPK(zJ#cAEe+#6hX;BafEaw_W<Alew9cB=F788!;COd0E5rL%<@T5BUa(QT!@$34LAcLz07pMm{0H(R~j12+oP3H)pzCFCE6e$xvpm(XC>MMwbNZ=N)@NGR!A8A;`Yw^efseWh?!c=-9EtrE8nuzl(R7hb|^7T)^vd=mpH4Pa>G8gJrQt-7@#C_!zq;EbYhb`_CB~F`f^b)h*V=~nDK4f!tv8Ogj>k$A$=M!Tj*O)QWrBrXne(j7W|TY-P$FaEqyVLe(!2W=C@0gsYflHp<-C6FK|lI=#1g{Wh(LkmZRzS6pRriLi$CPY)0P23DfeEFp7zTo;>!O;_2)?7T%Bd%i|F=sbX0KME5ZY;{%2*WW+y1Ldn*T{1X<>pTuNF|3~ElLI$=F(e(K;9N$kxPSy<S?E|7NdB{{ca`ZTo{&WT{t=t#-un>K{>V(O|x{6Zh_vby_yyx59sssZ^OpTE*4~vD8Y3EzM&I&=5bM5us<DLNJXB#_Z<57nb8wW>T#j0|n*TUfyDX^#vFe^Cd)}5~iwY?QD6ot)BOkO`2dv*otzkyj9f+2@7lt6ze3BQYY^~qCQF}Irn=aL#VEhsd~QnWpF+Q9@MUr_w!%HB{M_lAJmaio3aYxKmr?$JukIsLtCFGmg5wZRZ~2;?PyJ_i~II0}B>^ko<v>oD_$SeCIrv~t=<alhyrW1ogNBDTN~M<fuy0wOyZB<XV5zcJO!6yr8vm5`4U$K5<}lzJ1RR)i4BK8|}kONNA<RJUQv+C<GIWgQ4*)AvPkyae+h-|8j?c`?Y_*xYR+0?_Z}B>eU^NSyjkk=I!PA-ZNA8yT#NI7}Slw)p8|txz;|&^i@1UEVSORisvkZS#0Fj~U4Gn2_xxKJz=Xoe3y~#H13;<3Z8frpb;a(JyHj1L*KVYdJ>!C3Y3~3upKdx4)C;$&v@KvwEA6{gH8!je`iTdAkdH>oymLde;a|*gcWgv(R@t=Xc3v&iU{PTHjzR$i;OEYn_wksjGDQ+Xc$LsRQoKD>uOSAqi|0L5iM74ha(Dpj=&Dn{u1ZIz@nCy)YtyX06Y|jzcGb;m0}?IqDc=Hxj-km|F=639(U1*v{CPL+(7-`73wG%z}oYo?D$A;~Wp|@^*7BJ|=BozxfPMMjSaZK2`#W21wmWJyy9?&wK-M6=kXsB!wBOA!9_3nhh?(*S`thhn?Du+4tlmTq2^r^Fv|ZAK=|ve!;G^4u&QF95?fydk%=5I&8cx7W=b<`oys(#gW}L^VmFed%m~VkCUT|KThNSSZ2KN$7Iu-#*ygH5CCcwAC#b%o%vM6Lsg;h+oe!jnlAMW%KpD|l6m4w*jQbvsKL%>CvQp(ip8~4sCm3GWe%`@>80PBxI_QdE<?0?!pYYBWjjx8WKU#);m6D_l&L!Sh)9$w_K^wT0m2H_LTaxTM7^r&Nj;nSb!7zMzW(Vz<2>bBd)8P{5RpyF!zP-__e&4BJWN*`9g%)!RtF2~fodj+b%uQQ%B|{vCcUw&%C<UIQMMB!x8_Em+gxq3M`NnO?Ne|{*ap4e6?dt{xN?HDGw4*J!P96?A@}wUIrO`9J|+!fv4;^%F0l(Fl1sSihK18eVw~i$NCg$0Y+jU2#3od~N=*A$EU|LqrllKMFMvk&>35{(#4V(QDfMM9VOVSkjx`Muw)t(9fgbbNjLL$my1`F$P}B!fOMDp%ClH!8Wglz$c&;tOJ{)Q$y_7tyG;ENV@SZ!8qcs5A!DY=QvldcWah(j}G9+b9cj(i8>)tZS%^PbG6b5C-*Lqo)sR=a^Oig;bna(%U^kxFTsc)G{CoOcrnSA+sia<$xim5~6Oyy2PD&E;45)o907A8~qJ6xMdtJa}{UO?v6)tPj^&QwdKfq_mVfOUCZq2&*YUChjnUg__D#vzhNUaS*}lHJxcNH8BZ!$xd{e@$MCN)<YQoCt9mPG8}~CTXY4LS~B->-401gLi0We!7Biw@USM*yti`VAB;Kb~w8<0exs_NOY&)qubdIgGTS;H6lgo+lN~^`qO+pc5Jk0r|bxt7R&L0EzowRt9-T$bnti9bLbDhjI<JiR|*+XpEOQw22Urb+$(4btzO$vPeW+~K6<tWx|<3eZ8J*YMSwh}uK+&tG3znFU#!Ms2TCCjJ792`l%O*+12yfzefKr8<1?;W5<!<Zn+4-Vxn&%)Ae2J*ngI5af~q${IWS`g4yhUw%Z7yG(A!8x89kP)Ybsdge3yjQV~RP~>Q!gk28m4{GcMS+9uM)-bG5;fl=lrr&dQ559*a)o-XaKe5wg$^kDA#@;)#%mr{doUq~%XhpI|=!fQcmh3^$eVoCnqN!(CI%#*V~rDAYCJ#M&W<UX7@~3#S4=hx3@~eyhBWCW=6+2Lt`kktAn9P^=+<rIqgybsx#xNuYC!`9=smHtw)(>(Rt^0mD>fXhc`Cbx6NUV(TxWj9pQWom~!r>g{!$w1q?1kc8*|6XStx4sNn@eq!Lf-71PiGT6#22K<2}`RX@cyjkuz>@cxpEg%e`tqBu*C5L(M-ts=0kgKn)lH7!-V3o|5Zf#i6HXXx7a@qoGv5g9R6bKjOstjUaO!r({krhh;IwAUC0nm^VUlYlFXr^i?71G6*U_$p96YC*1syMx&W%oc^V33YrcGO<6w(PJ1_>J^bK}fe%91A@8DrS>g509Fg0&mb5PzzFeeptu}wyd4w1Bv)CWOzIchJLs?_T#W${PpzOpi`PdgtTx{Wvncfd3_jI_6HZ}p9(D*JYAZHo3{F!+Z0-y{O0JPoyXd;G?T>6ms7}=>ylb>Jo0EOdE$by=v9~7BQ*cE8ds#Qn~R0M><_7XGicmSETjq<*~O$;Vpb;b^PQxPNyL4CK`0-i!DQBAV1OWEJRiNB+wNt%Q6h~aJ=8%L*6G+mF!`=w=M=;<GhFCqk$^8K4&<aF7RM{@j(>@3MX`eKN%Ao@KU^6VKxYprjfI2|_fo=#CB`E-n3v%QiF~q3<Rt*^BHnnVw+mGMCg5GSi=_IU$j5WmM{PtTSxml9Uxg2`Ri7y6xReUyWS5V$Y`)FXh#F}c_pli9w`$$9u;?^s{NVNa+yW)?sS8`6T5uY)>0qrg@B~BQ!o_)FBXG|Ji6o+99*?3qJ&5PoKpXb7>=XGqCYSM(#%yF~Y7o(lq~yv(-OSLe@0;#|tfnak(OW>a4F_GqrW#vo#JCpQnWs#o0R5oH2d{}c7W4$zFsSJNCqmpMS(HLJJM{!lWw6*NLr#R?0Uwnq(>N-yFCD<RJO@CY)yjEiiv2)faCmAIx2KWJJV)+Xd;W#^+km34Q37D$GRrZKC`W&|OhR77q+hm)$#3C(t~cWYQjr&G4_I<ClOzatePquA@`qD<kQTe&c!dqC=ual$`8EcT!2+7pUlCpH1(?3`(O(Gm?T}z19B-n^yb=&vCho6e`T;ao_TQf9?j17wg%H%}S8=g&dDu_FGXQ|j=oB|ef5N7qj{G?s2q593m6EW>({cb|QTc^7acO5i<reCja$UMjhha|c7@;v<2e1bd8YPQ>`f9jP)pE?Oh3!m_7VWM{O~0L>`a*~Kd&GZ=p+mXWFO>MfcRA&h<W5BR?3rFWzZ2IpKL&DyvTYy7x>=;=5?K-MG!atWh3LBLr~t|%DNT&?g{kD3jA55Us)RGW7p#*(L2e=I8_1Un>Rl#_#j13Mu8LDBQ-h44-%8&f$Q-(#Y~3Gy5__vl6d}lF*!qKJi!Bj`D(2?7#q5ys-vECec+!@HFlUELBw^9P!EpwKy!2lVJb5)+%NEmc!{EXoRW$l<TryizgwX%`3r1F@_!d5fWnmp$Af^+`%rVL^oTsqloAcFnRb1T^e*b=_qC|JvtWp>1t!(i=ci+fRkkzRm*ubXnUBC|`X&=`mwXm!^`&_is6qS^>%m{#GPa2zK@*<dHZ6$u|X@8|(5I%>q6mz6tN^xgntO=IB<y&?T_lXiu{Tb1OkQ8+4%8Xn(BWk+PDGFU!SMd^M#a~j>VSO+j3m5cb!FLtv&|jX7y8$+udA9qk^8oO@D!0_la%xfjF&*D@ZdCAK++-^t43tu@Vz|mXWT2VlN@PRaA?|waerO{0Ct>X|$UDYoU9zi(|IK+qo?p1%#O|-A-0Hv3_leL9sG70zo4$OmOfI~o(PT_6FUEH1INNb2qQsS)VQ1hGdedMVc}BbT-o;7z7g8;?t#(Rj7SrvuRTI;`aam65Z8PH<ux<98J&sqlPr#JH9Ams+PL)RG=U)y({~|PL^b;QIC-ze`K~`yZ8vmbsXDG2Slehh`LU4cSsGtD_*pv|&CI>*@g@l_$G|BTv$6r#0pZJ&GON4EBY0j593+Nrk<oQ5_Q=c04QFg#yV_k`1&4!I8ZG9x<m=Oyhg~fzYU#77@9le1EvI{ca>RB?w0rnvjF!BrmzbX%2)WrG7mWEJJ${0HriFXD>HgW8I6*O(J7T*n_!Ax1Kqh+Zu1=Ebjw^a044DH$_*5sJ(X(RIm<%mMk+xp9CrBFtfg>YrNYGM?5NMOp715r|B$>V^{us!VWbIN|+%BZ`d%B#R{bFd|s-U%EUL0GyoXqW!rPAxlq9z|Rw9*93XNry&P!JhLDWVdvEkT}^u)=|pKDP@A#hY)w1iU5sT88^&a45+s#E8g-BWT0k(l_g)y#l(HQ8YD6K+snsLe4&3@C$4Z82ud{?4r1oFPN!;V?vVZZD)bWc6Tg5uWFe$!YMBg(?*tnf#&&^1V1hEFxe=5CoebMo=?@h)1K|8rC)L>emMzHN+%cqKwUUUP5oY!zUr&~Z6KSDssP(A$4vd{0->5S7+bxwR#();Oak+b?>C78N80xVyHOrvF?gltld~>9#VmnELQU7#fx*oR<cPgVl=vS(3g-DfPew`^E;FBrJghAA}eJ>{VJwaX%)vrr9SaV0;oFybu70N>%@yM_$ob8|>pfH07BQauTfYrJFx78l-^8qda!lWvRp~C!n@?~f8SFvpm%*}2*H_^9ZR|d0Y&&}^R`u(y8z{OQzF1_laI6WmSXckXt<8!?u@Tk$J=`rWugiflB#&B=FE$x{xb=pSWJig5VFh>ff2PF^DkEwG7*}7G!jEabOiHr&hb0EpL+&=|xW4<QqrCRS+*{JZl((x5EO@s;%c%i;4Eyn8^*>79RHrg)hUFkObuAEqK0WiS&sp<;`fp@$5`R;>ORXK^(K$l!2YEP0lSISm<NcC+*kz-oy;Zqi*+b1;z{aKFtSu?1L*H4U@gAHww(xj@=gy$^yOvA2>$$pMKC+z8p-L@_GQ-0v5*HnYH7K9mQ^6=UY+TbAqWkUJJ_k0i<ae4x~^F32h-xEMolp5H%5{-r*1o_j9W6vr5+QV#CdKeiT1^qr!CBnDm$E=#fQSCdZD1xim?eA=$E5jE@%Hlt~bPg}z;<WH~HC{L?E`K-Yb`&DWra!Ait2AY2iDY{kFyomAduO}z<mx5qNR6jtzt3Xa1zm(Q1pVL}qD9ubW00*ho2?^5I*BO#D$N2-BHqbYS`>dWvml@Z4zqwF1`&_Z@;N2JmB4=KH-6m{f6#`A7rXl#<19_)1As=E$~@V&#+i@ZZjf}65uCUZL<Q+EnA7RcF7-2X>;rSeP$8p*P81u>_Mw;-Sg9sCu6{Z<7#6@S5P?Mry*dqOIhD8$?O3k<k*7;9ewH@@a4ZX&YJs*cwg*=fns!#sK^*-Tz-a9-rKXHjA4D38)wANX5j<Gs5d7@oB|7USxoj^ppUul%hf@6$3mI^8k?RzjlNU{Fy+s1a<)@D{fiOQ!67m`(7%9|#Wf5Iz<#Np2HNbLhLeJe_sfx1(k&tIVq4H}#9bJz`s{@jtbg&7V4I;-=VP1$u%<DLc6NJ+g0aR5;!Nz;3RR%4a@?J_YYqX*!X@wa(ySdyjN2J0pt)FQ4*y4FDvr_J(APjwbfus?Jf0A8eIO7Bn3;dxHOX}NTH;8~bDa!b1sS!pvkA2h@t*^>dj%qo@)%&Y)sp`{Wu81)jB(LbX%xA&sCX*ftSe-j>TuCGd@f^o08l)YyPQEw;ayfA2nt0v7qUCNwub2}RYd|g@*X6uXO-JJ$Be3g1D{KIhsc%QwTO^VQb4j$-C)Glrxsibf)N^RzA!|*UOX&ti2ozl-CN;1%46jwyCXdda12q`f%c)Cnr1VbH^bPrS3y~}IU>{cD>}g~#rvW~|B?x64ho-7%W(JQ&22=?Dx<Mk#APc$)>O2E~Myzf<KkbOl4FuLyWMI04O#>HP8ct$F;^cGeI+Z6V_&=2wm@hw)JE^z11g`a*3Afb+bZ=Wq5!`oJC()=Uq1dYJObECoCj$&1vECx^@{IVmn50!st}@uxkLen57Q{iYGV$X{;o>r4aOT*yG@@HG91?z?Y9-?M51Hy9ZLL|?is+A3wFt1`Z!|fWrP4!!sG-UrAD;_*1y)HpE=gyT2G<jm0WQrN$8#^f*E3}J1TXs8pgnOo49kK)Hq~4yQjvV3A)MV%{~L?`nhK5ky^$It3%y>du(ZtdW0t{^R=^RrCr4S*1HYVPQ^d{oxc3p%iAh1hx1BCW<%~E%%-@UaTlRd+r)On5oORmgBM>17#}VlkpUU_Q6XS_<m}RX0)wht$n@4x<MN5d{^xkmIe|g^n!7Y*?9~F-hF-8#wiDDgqC0Q?w&Oi0{cw?z&W+;)`y(wf{3tU`aOwR;FR$aXXZv+>1VSQn)qv5)$+c$iNbKP_VsE^$9S|h*~W~#?QYw!cP2^+msz%=pQCNRkef|w^tK?5w#TM|?Kp7x!FeAT14Oh=34OleR+S#&{wS!LP2Ylt_P6v1%nmW@i4ug%AuAmN<&04KWWfu&IT2yz{@8{HhwnS_YH+bA?QgBo)BxHF=v@4<*!%5HiG6)2ZTfJ}0wdFdo7(Uh4tIBfQ^Z=0-g-AP~!s;3o}eh8qZ&<-8MdBd-ymo~r%(d$Gsc#aLA!LOa>dH~|rk(%FjszYV0$CG%w+i;`+?q4D8@&L`WyFyWD3kT5wCn$C|09nbj9v+%muxe|F*<zay%7qcwMwGH~9?)d=I<$BI;%scvd{&j++AV__N<S!3+xZ_q(7`Sag@(opE>f-)F=akNwTs~AKqqpVl^O)MRM^!1eCCc3pvxr4Gy|jr!^KKUvh}rTJdU8`e0@Mf#M}Q~v5{mKUJ~g82^VgS@>PpaimWO|5}xobMtO;D3+lnY5s)Wq6Y$|a7MR$jFm$+oFiQ@&VkrShQhHK<G{muQ`{4yl?m~?ZeM4}aPMvi2&Z4}w&3N#0B)8G}Pa5>*tggxLNBO}q=uL4E=rGZgH6^olPw?JJc6q@d0NU~VYTvBPo&vH_L6UMIJxK~Vw*^J*>e*c{>wYCrg`;M+K#%Y|Fi=QEx<$I{lIaO}vWky_lzUr2$1W&0)(@w|>vn9pn4Eu7f(tFGQ#zR47afFosKDKuTNB4mi(*?qvRX&7Up??ly)Q31<CMkXDFZZs2EMrw#AbQIA@kd2@KJyD3a()dPkWBkrCDWeLb-X+b@Z5{cvr~jA>w--c~NqQ_Q4ZnXTPDNGy*r$+&)d|E;gw4z!+B?91k@SOQMDav>9n(0sY6nvBS;mKX~guzJN36T)TU`$Z)sbfa|6K)!U~SbV3lA_!3)T;ce`%zHpAmyh-S3WrP;?Uqis&!)#a#ELDQF6o*&R_LvFo`-A|A$04qp1c``1c532a<2Yx(nv!|!n5d8wC@o&TB(~-9o|k}~X4GGINU#`}apXIM*vghyJPCHIzbab?-<&G}0MPt7lEyaPp;-YhZp79~r`cWjYfbp;JP2<`p3`-$>|rZfaWE!hWRODDyj4@(Ci+rCiihV3j^Fa*fl%A5+(I>tvi?gL%AJ)<MpIHU-CDr`C5A*iqeRn+f`QX3bi#nRPXi-ObO}ovJwVx;Wbs6uC9QPg%q1w*U;@|fLp1Vf5KV}Oq$h=WT~}2sDNTfSK1jo~*kN$|-$EM+6bxFx9^IP6$ohQ@sfGfP{@X2Iw8Dp)vZy5PVbG`d?#k#jOQ-=#DOotKfi{iy*o0&usx^AWOi0D8R=J*bp_#-1{30_HvwN%1GbZcuQ6hoS;c<j>P~8;?S3a7IV&I;++z}9>`ihzL2*rc|Fa=I)e@%8z;0((Ql&i=p`uLJ8WGINWwOP0n-3_p0v(-}{Ajz_;8e<(*51cGKfOZ3WDO{l@cL2X6Ns*qgy=x9<ch(<|jXsYU6BuPN4Q$nnqF5x&UVk_VDQE?1`3t6Pv6;WzL5UdgwHBqmV%%-y7rhqondw0Uo;aMOjU-zguV8N^vai9W3E)6Zr#h)KBCV2|TVUZ;<U=u&5aNok+8l;jqyISqn{a5m#km{eo#bBp263x3AcH=$TL*MWK?9_OW(EO~DlrrBML>1ttLpWT+mnv#3>z_=gl+z)1?*N%B2CjYP&0ZenFuMYbmf$dO(F=xtClGi`U>ENcQzDDG6*TC#!;6;1X)y4v-fNwCYXc{2UQUG0nOjNun3t+?y<`wPRRv=x_sFXT4k9Xxg4(<(j@(8(0x%@f-^6`BM75|=S}<J2e^rI7{IeK27a%KAbM?`S9f<h{Xb7gam02{?|H_r7sqqL{0g#RWkO#Wro});0rBa9^p3;WclI3*px%qR9uHCqT@*+d@V9~BN~=ND>wG+7K+zL&r9^A0X>lsG@vy6%-^p@cVfjPe0ZiWSOG_^Mt6}E-btRUiMk6>UzVNL)S5SQZ1-vjP86<7l8-EJd!fDsnks%uvvK8bkfN~X-^3`1hh)+@j`^+`GIbiEM%V9s9B^O+4M8iG+Qwz)pt(nE+%<p2(agtIy%>cQbRN~F;B_<<fcV(MpKh?a@nL0N<@lmaO>F7u*G6{22A83(dqOmb(Zj$`m^u^(augBRrVau^m(4T=7{2m9c6Dr%`)3yT<a(d*opCB+qj6V^S?!rwD5Sj;aV}h<XwWAp*;W23o1dFZL++tmQxs9PnvKJx<K-2|{vfoY<Qw#h$<Y0&gMS^Tc-REm|qb5jU)Pf3Z=eaHYe5)~x?NDkibz4eg%FWpiKf&0Sxfldp{^(ekxaaMsKK9rmeze)HS_!)fm>s-e5aw-#3MN=3j5A9~Of2LKbqTf~C7n6Z0ZP4>4TO-5)29*}PLq8deM}r~5UFZp4waz`Q`0!SW7O)C`0VydtZwMlHj%k95hM{FWQ8{F{QyEqZfTiEap@YwetLY|8E;l%bTW=aG}m&cZE}jtr4_+*ZPGr7$mlgYH=d6Yl~9qNz>T4o<w~)aRBnN_W3Y;+z?d^$EOc=ybt%cLYvL&-Gb5CgS^ZZg$vW@yuPl5;v3wr3Sh=wrrcm=>BE5H-!%{g;a7jbja09dtxi$a{uR(E{&sMkqhgy&115R~m_q1^M3C?yYwa3*gY)}4HXM3>Q2+MID(-&3ChQzdi<{px+6=vqGXjq)){En=Q<NOLGy$cI<E?er%a^kBR=VL#;+G;7wX<y~ve=U<kaS1`}l5rRSUFl9AIcnO$BuC?00%oysF*x&lB>a=|*y`BvuH&IihC>rfl5EU!XLzs2ze=K#nmkBNba8p1AnA!}RA8Y1R<CA8IBUF4GE_7Spp{*WV`M8F*OP1d6#Gpk11#`v6q1qO3;+qv*mw@+6@OMc6IYP;2^l8Hm$GEInp#VvfdoP>y_f_#e$1FI*4ki0c*LI-Za^q9#`&lBxmpvB_4*%&-`;xcIURdnL86rns~;h$DoPTx_XLo>;%BsLC|qkMfTHdDxY8-kS5C^<vIH85NNbB=fz^^>a-}cEO9Hj5Nnh1e9U2HH6@d9h@+)ZfBzqkRB9>=1k=ERezmAXx<PBdud>Y$?h}s=MFWXkhr{va|t*jT68Ts9i4fLlpVDrSC4r@7NQw%w^I`R!dNJPZLK_&<)7C1L}uFj-ufK>0%;)p>FVzg9Ee-yHg|M^U?R2edpz}52(K^DYsvppN8xOzve_Hc=GLRF$bmjZdmAS?D8eCt_U(`m5WM5m+?q7Cl1&x0_{WjAG>IPRFbVZ-GDMHI1H(gk%Y{k}42l1T7X*diB8|9xQgzXtX|SPgNHK@OQM*>K1Q4q1g!SR8y9+t(~(PFi<k9I*3Qf#ZS{s(?oH?yrG{lQY#6_7wZJ>hAMO7wz%Lrq>HSAcyI@4<Ovk`C2Q}^6IeDP#zPj!CpTg><T%z!VNCVnOlELDTVM<W&q%i0G$XZdAlU07)7^cmVs}dtjYUX{gLlQ$}IHNAMaX+?{HCkMA;t(FFsVl0`Ahyz|2fN`p*E`$BGy`huEwqpu&Lwughc1C*Uc-sw-Wr#c9A037Vo2x!&ZC=0RkEfkd>24>qDLHXMD}C=J27ge032k0GK~DD7tqQ3<J5TqY}gQ=9K)D#`Wsdym4060l^LsjPVFBD)<?MEuQ1Uk~cq!si(uiK`yA&&wc#PR5^SE9G@e;p^1n9_So7;p+f7voXl{TlqeSPOR3~$LBL331fUdzv5D0EGqcq#_B%s73UYED#BFxujV`ipP1(ajJ3RIE*N-W9y}7<(fRB5H;!1_^D%pw;*h0>o)2d?C`r}E(TwIenU8*wNgO0Gk>5ZQ9OzL&?#MBz5iJ{HKTrKiF3h;i!?|QU_3MX~J(mH+K67{ba#`$|O{t48i>n4X-8&%FsN&bur9wGVsuMJ_X-Mw^B_fGU@mVvQBrxZ-rWT}{6K|*n%82L^I>=-kkY%;E0~ozdf@D>1#QVFHb&{Dr)GRCaE_=}q0Y7KhiCCVY8@x=wCru}RfbyV?Fi`0KX&bkWF*TngpJ@qmghd`4{ikS$S^Dmb&yY&*3Yh}H-bUsSa1$XNHmSkAe(UJ3bwt`h{#D(~(N%I?<b)<rVkbxs*8H#Dr6%jQHfU-!voU*$j=j52ZmT5djXbRrVQ;W7dL`3_BW9#tisxJ~6M6GN4JR6ByvDcvI8od$x(rL#ev4|&(3@b8-ASxD7A3DFpf|W~8xZTD6c*QJ?1HYhv9M0@U(hY3`1`;O015UmCF2AjOF)AhvnoeSQz8o&=gC9*>5XCIH-u*h;UW*%ss>V20RA&v-Pld>HXi@I3Xz%th*r=tHNp$0va^qgIX;|5NL++^DC2+0iy|)sI`<HfBF$fbO-7uD@q2zW%#A5wbw=PFLN1RH9%!&5TPA!MZx3WwaU_PtJ*of?2Kq+=N-}i{RDK0*Aq)3~&U4A@sv`8!DpQ{kH5jxORZyrB)j&QgQ*3kH9?|7>*ZtFy@KTrDLIyshc1^nc`#|QdU6MiiIs>?W^&!S1lKKM7DgS<}N4koA5~1RFnk#8Q(jfpM?h7F|%Pp<Hnhi-x92^s;^@g`wGpX|yWE0k#O0TqfCFzy6NuolEA=i#TtSHX>r69xYk)2q{GUSKW3+rHDP8=BY#)nce4UU04cle1TDH>Edhm%O;F@1~=De-Srrw|9EI+G`%;7N8lQjll5!l|+(l1!&j_|!#yWvpOtsaZGTJO|dT!Wp;i6@*Y{@=0x-Ui@vvO>RqSX>mD_?AnZh8FtH-+@WyIauo^WvIV6<N9V2;x+(*6h-pIXwsxL#nuFvFxz-NZ%#FrC{ZcA@45JrL!CU^xFg%h?p0utZe74X*l<ZQ(0aPg(sJbM}+}5jsAtFmPUiP`mLMbntccZTsWab_JuuaDU`CySXr_bn9>dB0L83`b{tocYM11w&e@%?{hx$8G%mo^m|W9b5L7{0tA=gc}ZVZdi02WkMt7Z-C*myflwEA!oqvxEVR6?}YaLr^?l(^b7G$2z94wz3|;@S|8{)<q5IzN}75I-Z)v>Ok|HX$}bg;wxRm!|M|vzlRV(Ywp3TwY4LS1-Xc{HBSm+qu&t`>W1vN7?!|7Y~vHV5(t;_VH}EXmDeNUpd`WBg#`_W8vn~D(ekL)Srj~L$c29Zwy|9MH7wSwEy1%XC5uHdv*wJJQIbG4xXVN(L>ODltJ%D~f)Zq1#%T<`CWeJkZ+eZ<7_D@0qLOPrE3(#WT$9z*l9o)FUP+?sfnQHg)d5&wL?S=sld!^p3R8G@80+Cgg`FoNzdZVY7^&#ZK;8(TBkdy)u9h&JAYRQNM49z5(ih!P{9bV3Eb_#J4`$`TWH>?@oYoRT@qwvinzXM&RPmy}j^2`Rkho|hXF!67g4zAZ*#kp|nAgDavy>F6i`O|2)<r`b(MqG9tMJ)Q;I%qEGyYbDDUP9#PP>jD&hje|M}iJyA3{ox8W77jhBM79n(+|>AL}FITDE?QPSGAR^u76wPb43qrC(3s=TiVqcSu7M;#iVuu00}319YMXTfLnWF#(e2SwD`|WixQm+Xz_?Yhe``2;K;Djb3~l_I#gANf8y4!m0=Mj{vc!E^EEXl^(T_0|rfNR0q}76kZj1BN=>idC=e;)+EvH8L$Wj`Z8Y}0Ke|aP!K7|m&$nZso4y9QPn<`SwHh9OjKU~nLkE^_1I{$fKw{Cl1es5zPz*q(LRj<b}Pf7M3Buz^CH{f;b=l*Q)gFj((|5puGsDHGiSwZk-!7D$`TDYM+YUS`{C^OMynG}gdl8*r6UYlYHgt)t#R-shnx;u=CD@1B0;#q-aUb%n>CmMAc4&x9j|fqe4^ZxR3JL8!jNpqv*18zW+b*vzAU(XcS~0(YD|>}X`+DQjQVcVVs=!q9l54z9gi^h`{F&G0mO8)3ST**th9H@iJn?L)G5LbG0AD_h75)T$>V7$AQ_dx&K@duqP|^YiPfYvFn~cB&*&wweW!!QJ#0eoRgj8&zekwxBER3lVnp4*hsf0As$dsXwnk$}$D4P-z)V4ZO(yUH&y%Qx2$4$;Q^+D-q-|Sh-`0Ve>?W++ay@w#n*M@v%>|Pq)WfWh`GQQJ0ebn8X#`fAZ!U*(FDsLh!E1)0B{e|F=J*<&i$6ExuOQ2|G(cI1@d#Ln?m1Alv+mn?Hk4}7HX_Y}AK0Tw3jogH)(u2i(nv;KyxfIPR{;dbx5VT+=W>qvgc}_=<)K@HNXx#)Qh?ogcmf9m&?8=OS?0blz@F3Krhbs0>OWnH-JbIlBNtSaRwLi)D(x4;2G49HpS_!@-VY>gG$2OhzQv4BwsaGkz4r^amh!9l8#Vsx*(OwdlK+E1Unx=_PwGT)7^N@B1&2HYO0Tl<&#Z+(FN{<ebN|^+q6wH=585d0_rQ`RyGUL=?0e#t<;l9)344Y58%6df8>zA+ix1^J{1E!;ff>II{4}8H><~hzow?LnFo#mlmUHlXl2Ry0^$D(yfS@GK@rsVeIo;yf`hG1m@L-qZ1sGyTmoiq`Z^{u1iH}mCHr{jga`eANPMPr%>SOOaOV#wW|3a^DH~=U-aY{4OjnaOQY{MaH%G53;-lI@}V#%lJZfY>~eJ8J(E4lY|eg&=#iTaD~f5%<gXBRsk+~5GDSRUN_Cbw4oHtlV#kabXU-n=Y^3Rz799uh}*CS3;P_4HZ9d%I?_Kskhj7`}*cB*Bx_l5WT$DZXhFc%l7=Hy8%25$8{ULX^j)9IEI5Xd9+@|9grLZeDZHk;a5JzZ(H!-z=$B*<0!(QTGXFcmnGLQ3HvFw#b4YmAqff#I4{x#m<(db?NiDXkr8KTCZ$nGRUp?_J>0dSG)H&I3?CKSE@M76S`KY?d`y3ND~#wxFq!-z3zJ<Hg>uOD<t2v7{3_4A|IG;(8=Egq<oeTv!x5@tXvD^<wt<0No0FcB>^8^rcM^~T^QIpl;ntSm~(=P553Kp9g%Hu9T{LRC!&vM;*%9~lW4xi6UkWJ&*aB7H>nUG=#82tOgg)G6!#Ak0;>2~p4eGISq!uNjm2V7s*Wr*en%r3ex262b_ER|3BuELn@iCDoafSkHN9cN@F`+&2vm^@LWY%LDL8O*R1i?aO2YI9D!@$kr=5X&XQ?{hOEZ`ioDDi0T>LxU(wc=@*$wA%O6|x2^?Y8`urGt*;BB7x!@=ocU=_A)d2z`*+j*2#h&q@sv~xfWaY)m)wiHpxh-(hW#^F?>z+{Z1r0gC{+HkT|{MAiFj?TslR^)~v)5IP_@Bt%Wi$TmSP~v|uHsV1vQ5e1llEv#Ho095h%4X<`C7w44BtC9g*N*g^Ny*DcjId(^iNp|F8v#Q~{$3zS;ttY4`Ky|~IvcRKDnW@eH$=5>!=C!2>^ON$#HrR|K}%R@(hO11rQVWTOZagWNC<qYiok~%Q`Wic4D;!@P?Wq~3<}(piX|U1<6MISjlB2(0xH-L6%>34#-^Xn@J6=6G1Ofwva1#W0lfNeq|(H|{>irqwDMTbbs)|x30Tb}m*(FcD<@8nbun9Q8NR<iCqf`_2?0wE8+t)LE~&_2TdO;EmZU-YDI#{`riWMN^t%k;vs%~9WdgN+I<kbZtUFt-=)#$Ga|As-R(Bg_pp1LPJ~_|*qZ2|tq4GOlfVHnXFsL5nKk`k@u5KmLWe-)Dis47Zz^{w`&~%>#S1uw|;tELRRjb*Z7nn`tMmYY^*(sd#@P{+(+CAn1A%PRK1eHnrMB}x_(*P^f9Plal^6(P`%R?+y;7%;}fsA4%$xaj3S+^awkCpmtZuNBpm2u#Y!p~QMlSJO}DiHRXVv~de=W<?ZqgG}D+C{<aJ4pYY?UjMt(M0=z=$V(qe+P$l%usMcsw53pQs~|q-X^hN`MPXKK$FQRyLXvE1U?ARC}0>6)-e%j`x1yzSQ~4B-yppyT`u<QUrD403lI!QYk>ahouj-T|HhFk9b8ZpS(j5d9h~Umabgv~><)9a`i#ACLiSb&gyPE%GXNa!%!jVzI%?0Tz+=Va20_7Nx(<Dse=BAuPbboF#H<Pt1`Zr>ZOs~MQUeLwiCXtqq%XLij@Ptu{Cs&md8~(fQ5^yyMnD>?4m1rdr8C99f>T^;(&s*x7XTg$n?+^g)iGF9NctDL=DY2B6IlEfowkgjSmRdG8Y4I-BK|BM07t_&7MG)HElx>I!0{~SA)qjkeuF~e*__JMaJ;eApqvpEVEirn5-OM;JO6-{;+@Z9jO~Zj&x=jyZU2;nQ_0*js2@f#1kKPq>UFWz3(XH^@HQ6bew|$|&fJ`P<?_FW=NvPx*q|UX2oEj517C$)m4s&O-ZQDMF(;7TqLbORlpkKJRVU&5Czj0=j7{gzw@My+n^b(CE~b$1V0`FPEm(@I){WdC5dF!`A2e$%Me;EZsQ72hPO}pcR}hP%@b{miCV|fY9v39g2$KwyfcNskzPx7?#?oq!aOTnHo72H*G8)~oz!rM<%N_#nKO~3<>!1!2V(TDNW{*OvRs!dVjh=i6APazGfj4-vP1omz8!lXPbxWyy<p!10i@j_f#vPh;8V95AI;wh3-oHp<OgcukHsTkuX^ePS1Ow%`y|nwKl`B^G8G`G+v1o2mK^+HVy#20a`XsP3kk@=aK3KMvBX5JvT&yEaUa_~>d9&+7tPiG5(<I}Rk}<d*VXDS1y=9#&96#BRKSs56HNhn1euwXpUg)lihd#XPnd>tU>nqc`$Qc=c=Q)&Mf~a~$Xp16@nQ<!oO7!N@Wi$9_>hWHEZI46`fhg7m`m8yCe&M)dr2=o9P$)ORbYI#+P0Zn-(@*eEOj2+3IHsm-*uSSn1TL)GRxDxM%6jq<`~v{Gko`Q4^J)Mu=xI`O_?|mM`Zlxq)!<YH(>_-(tm~cRgg{OTp43Ms`%72PdlYa9e+_0$>5^#=`}hPlw+xuf0S{5vXL0xv089iw&t?!STF%?na+0(he(+&2q7{&#Q&SNPCwhmF4Z(D)An}cjLICVL%;9~iTrdJCx+yM{e+rzkM<YcKmmyYSXTZZm(|dG2qu9(%G@TLqD1I`(NT$JWKA|CS7&HgOM}Ltg>sj^UhtN)bkeC36c=8I7Y(Z<SKiLcUgkosP45*DB+wq{CDkx8m{_B#{xqm<|<p+l565N7;19T<JdM5~6po8wG{P)m|lIj({sch@~<Cn>4=Jlb=LFkZzkWPs(MwY}~4Ao{QqO!!PgHTvl*ViDl#F=0T39VELJ7Z`IqiGlW#&?o-5KihFS_-;Wya`?;X2X*oK@RAM5A-Z7vNMY_GGHOlgD!+tGgn$VH^efh!l{Tft>mC_G4bGH7?`pGklkie%IFT8iSstcyXNM!)cYD`;n<2Ip`rpw4Y0{<&ZLc^>79_!X@_bWWF8q!0C=a7;u@1phzs%LW~(IW=9_QJ7A$JJ__}~P>I&L7J#!B-b#=EoR!LAy`0l|rP!?M)Svw<;b|ZLmfu|9;NMp6nhD?pEVLb%}tcVvo<-*2ztJ;A3@wekX?d>&sHZ1=Eb^R}04n>j4jH*Zs9HM>CqP5kIpK2dp4(d?43ve=EeeR-dm!x=BEk>Gm&(}+X9RV#4VFO}-(R(DX>OfdEqceoc69Lp)Tqo_DXr#Q!X#B)B+ZREa;xc&OrT#zulAxy0)t2R{t9%8Uh3r=ck~pux)gVUN8zK;m?YLB~@F9_0Xyr7YB~ekweU=keGUr~%>8KrH6gE^!wOMjWEAty3R^zncmxI=V2yrNdL{nrLm7;Zex*KYWL^@|eqF4;3)F86%%t_M-#V56`oUtLkX}khU1`w7oUETdcJXmpc@+^K{CECu?;YJINl9ZpFyvfcAy>Fl^+GsADKZ}nl7aaOPhIWFWrb(D;qGa!n{$*z6ggCdeFRn>*^MEg8VwsPLpjm*Cp9QjwJ=hHLY(}@lAJAD$L|e|P7ARH~@^Xgw7y`+@SRN4L?1_9?M6HqvhQmVjY3dO@5v6BY6*Ea71YI@%c5!7)o2}x)C9B3<6{%#CCG8es$GdvSY!IWP6DxiAG<@?hGVx0vkVXth$V8h3d&=9i`$o_f^=IeHRHAZ?k2@v*?>`7xeF#(>Jn3Wjjrz}`G$f512x7K!e<~};5N5_4m*I-Evsp|Ra8tV9#;el}F=jG<ffmm6H`M6DMmq9~In}d>^FX>;l*gaV4z}Y_aF9*7m(a0RD^nVh`2HX)dJeGVNJ!I=<-Z}kO<sN=JTM7L^-Nb;!=W!OqcQK4lP#b^^8c_B&d7hsw$aD-S@4k<WsV+BAkuJgE~8cKBnQ2y0oO6k7T%m7Ajj3ZVb7e*1kh%EM^EZDOsCk0VE^_S0^7;tt`M3FuExw|*uNBUs`IqSu!|7C$YOt)_M3T5oSa97v0vibG?O6{jK0e@1tNp$Rx3MV13zqoO^zHgi40MXc@=2r$&nGaQw2goeBtJgRdnmt>u)Scxgk|hgoiBTQ)~!;qHaF_*3F`1W+tKXR;^Tpc_@_7f(Fv4sE&X34rPnxb5vY~ZNT3NYe9jkK84s`DBNfbe!%$9bwPm+$y{KDS8sX2O8$IO3KY4eSkDKrH%<!37lAFX3FwDF6p|7mE`lfrnA3m!fWSPrLKN{b6?`X#E}Uf>?=1-cD`WEBM<JTj$bN#LoeRlV_g`F8y-vIAC=01)QosZV`uQs9X$VV`iYNXw`a?4^&(5i*Nk9-a5&SK%n~Sgyc$i>7nL$7@Q?NqBz-hbpQR_K-0%yoc$X8~+CkNCSqV211VWb!@7c$hRrr*<z1^y<*+<^!k^EB64uT0U^P2L#~(L+Q(64is`)!IZEY`t#3^!vTMLdfF<EIq?~B=7%n0dzd?+Evvm;i&5UaZmc;qMz0M>Xp&`1beL?l`rY-+eFxf7lPPQ@1mzZA15`sH(30{;s_-6#2Faehw&!$gVljF5o@FHR4*6#Z#SY;&fRaY<*auFA~3C@NuUFaX`xk5)=S`++7x){Q1O=yN9RlLW!+UoZF{wZnbZ7bRj9~XFLn$F3V>o<h=0KUpk?ASF-IQFvJT4eByi;-W*`T8Y!r-AB!`-CX0d3gl1p?psOcsPyc7&@KqY=%Xb)?TLV3q3&ZHThEibwV*f?gri240Qxf+fn5gVTox!i#5tqJ#Pi!v!V+1)Wv(lE8kbHX4NY)E$ObbN5uIi{OMy-#hVlGo-#KO_Fdpx{8R%AB87SwA#eicKy#cu7y*w}cPeXMo2ZJwU{N8i@9mrOJx_VmbW)pKb`BGd0mkA{Ik_FeR+YJEN@uB>vnoL;)VVo4fMw^93G?$s`Zy(W%Dmofy0?U!r)P0LbmOxJ{-be~0(QnL7F*u?c1G!+LPeB$3tom_k8K*$?3F0p#S={Kx-)o!S3SX%Ox!2=9Z7VUrHhw5dum?F6qBJ5i(9D;7nH_@86&E>i*g)|4yZJ~_;gd?sI#u!zxxiq4phGMABq$faPl%X|3(<!22m#bs%4%(adNLx*OiF~n4md)eO)Qvw>FCOG1=aVV%96$zI-4P-`>_r#hntQ#K<>&B`0b6ox2W(fvKErSQb-3Xzn<+22D%`DDXl<8~`KkV_TtZ7><lUQ77E!m&5zo;t0cWOBQHh9BD$X*gvusd(a)TRD~VSmve11C9HcR5cLv<nqz2F6YjNIVnx?M#a#H4m@>`R7)Hk-@D*vH8AEmdfBajU=kZS)9>t!u~=fFJGdN%O^c9&PB5&QcDsakGm`E9nzIBX|Oxu!AS|ROqeEK5HWRjU@tKTn8a3v+&ls;Bth=mHqGrp7E~~*ZiYJ$7E2K7K!;rbPs4ILY>HFjERr~gH#H8{p*<wrgMr>@P$a_YMF)CZp6=Iv(bdGQC>W;&7V1SJXU(SjbSM%l7Ce2(9}X%wn-6Wu>JSRlwu>uR7sn<G8qZ0;cJk!a5&Pmns4>xyfo3EeQ-&(3{cV_LtU{ZrGvsFmRv`VeHD`vorz1`Kx1XW*N3Ha1Jti3VapkL+umF0%5@Ag6O0iiBe-7Vb8`U$uZb5-^|FocRcg!KUVJPN)sO3*2%?F-2kD621%)5i+9j+K;p&q8JI2kgT1mP-75mBd(=`N#(+vVm~%X-egCQ;uH1!f*IwvKB-R#iA{!8fMHgghj!j^l>F;+9@BPAyx|j7!C`FGR`_nnu&X=8(}9fM>9D0z0!+M$?jTSXrEFx3gg1D7p_Cyk?4TdCIW+XHsmiZjXofF(e809st^(7`&#s4qMQ+7KUY2o(JHu=3Il3b1PCbYhkFjipYab;DoJMe!-#iuGQqSTd}P&93&On>{6JY6_BP9SG!~*b_Epe1W>iq5S%0x?vID<rp{=B8*wh}F<U_NM_ku2j(7YF1w$>M0ndns-l8T~!u6{!;Gt;$d;*|~_L<q32R56_9!{dHvXJ8G;wAF9Z-%zsc_E)Nv<l^C<|L%_w1(RCTqE@yl@)X1rl#MTVqx((cDKfhS*>;Z!vH+7VAjNnCdZmt8L(urYB|f+Awdhyr&!hH9iaOwd_f*$Ly*e4J7#D@*<=Bi-eWAQhH}nd6>O7|5O;sLtbD`=jb-h*1wlbv9?AE=kpFL0=pSQ>LitXpzigb*IgDIn$G_qYc%KBY)x6(3rf1$(`XuH}k6P~DTuLH<8MDNj%WGyGv(#U)?e^xH+f}HrQqu=OBHU&G8z~+0j9+Fy{kysw2HrIfR%o?Rg&dXP?>EfPb$XNT&@5Mo;tLv?dT6n*G?jFx5DjuZvE;Hl)5U~cUIqyet^sQQt7zMhNSj<7IGSj8UY`Rl*@K653cv%k*VtogUVA}eAU{bppoa>dASG@YQr??ZP(MRQ-h;P3EPAls1}gdKwq}RU&?N5odv7e^GztW^o^_$QZ3xng7(Sy&{oQAV(?Dsd7I|eqi5Va`LXIQ0`&3dGIbu2}yEX-@e|!R%_jyu{muJbsT=6rqy<{=_(PW!Unc`h&{pbv{hJ?i!wHYq253aE|b_JRjqbAHNc^ymvw6GQqH4{Lu3WHt>T3$Elf?xX=W&}Zp+U>#A9bev*M~?xx4-$n>oalpE#=CJ!G;*}SPUSpoM!@mEBZ=Z^>Xs&wS$d74W<#u7tHh(>CHldFNLfTx3=x0VCYxJV49t}T27_nO*^vU03<0hZldN|xm`L;Wb~*7}nv<;!F%StjGAR6>V+Y7LlD+I%3i<zeU!Ed~o43W7p&{GY#Jyu*><D@tYbyU%t8Ri&DVeM^&;$?GIT1Z+bxyC__l0$Gpf45D3~5jt)V*0V<0G%Vo0<mvOQ0aBB@GbXL8rOqLRHrGWvE(F)BUJWhpe)$%4DPtUG=)cCJ0nAe2h3KAtRU7@(YGc)TyI4_6>ISs&yomB`$RL@)07eik!L>Czu+#kWt=MA5$XB-59iFYm<{)exG~B(Qt-jq<yd!JB1g4z~=4H91f#lN*j>w|B&m&<iYfhw6}boC6|$6vW-m#|0)D`fb@tNm#1iw@ixv}&vK0PAKNNMg97$n!k!k(P2x_)$1>T|31C2z&G>vZaq$R~yBQvGqn@@x$=nfTB8~ewe8<|K9dL6DK4ea3PYUy?n-;x=-|K}YJ;}-$pXb?=q`~VXFbK$YN{}W*9qR?Ki1WiJ^x+$G3r^J|E7ZOTkzor&^Cf3vc6A2%wu3Q2l<u>Ef<9=}HwPr)dE<K+*;qgUIl@vgGlfGa$aNr(fuvwBm5FJ0<5Fcb+~i9(?PDv=n;<gan8$9eQK)`F-U?QGFDf9Sv37TTR=Yal$;FWqkK6dPA{}ooxfd?p)wJepyXqtk5_<>A46QJ2;^WN)1s3Vrp6P7#?2p5vloSW5=XVtQdD!I&%m#sPu}@I_(A+&ldRm0Ts!6T$Ur%Zxbnw0@eJ0g;)Y#pFVozl#%{V)vQaoP2_4u4qKZ%r2b+&C27*`&|dnNXf(1lcYs2?;rD~*s?s@lTJ!`=#n<y(lIJA`Ms`0-|=y&LQRBWFDyU^FS%^VACk6zB`BLPl;g<#o*OkXeIA>`QbuP$9@gn=^;d<{0`=ZK5L>;Y1^~Nt;&Y>9rNp)4VR-00s7CGep={3lhoCf?-D^LwhPT%z`aKA~iSy#H4LmO<6KxY<ND+7bkvcn7BNc^-m&Lo7PccBslxaSi_DGd6LB8L*X_;7*#mr7bLh#+RHc54yy4ZNcmww-(Ky~fx44uLLurW2vLwx$l5(a=e0nA3>9*cO`JLnl~#oNtVqdaEtZN#DOnfzA}z6MJS?*#rVgUSN+#i$BLUHLeGgp$k>x~(%tatC4@Xh373-h3aBFr7aaYO?b_srk0!30+7HmuZdyySwIu*{c!p+$^`qDHgXTPtAr*^FR24XM+0Zo@rcG`L1R@c^CFsi33(U(kOy=<^~7zas7lEErq5mnR@(@}12fDH6{Jfi-#a-e(9MJ_4~F=c1fu!gQRBwD;Q1ti84Szke*mXU{4%Z};$?wDAPImuxZ_}0&ufTS~bobpQN54OM@wMcFfu3SLvj^sxh0?fEEyf_$%^%NYF<<liPEjbqP^(m8iKow!B;jFKshY_f#uA<&j+if(AAuZY6`Dh>X2rm_`FrQRB_J`y0XYjWck;~Sg3tuLK&Ep0)X6&fSPNLtEAZKA<vTsz{yH=o6vJP@NO;fW-IDe=fy5sJL8q0qk$O4F%JXF2ZB$1Da)o%e_{5yz8DWG*T?mBY<Xn$bjAP&J?xYMYRsJP~+h!|-_i(9y2*;>GO3!$V`+zJ@ug=+G81`}ZQtP$T!j(d3m1jvzyaE(5wGx+F#kipbhE!V}>L)5;90Te`u0(X(HF#CV;1J>CiGNqhdRc!8PL`y8XmV6%`F6i6PiGN^8p!Du+BIqPkd579QMoKw~jWR#dzVta6vbtY}zdcjmCL0@w^jxQLix2pCf#=JXD<)H3$IKNc<hr5I5DafAJP6w8;t2i|yA$&T6cj|Y2O>xUf>wTlpanG$_F#1SN*s8r35*v;Ie)EIl9<RbX}`FYexVC?LwZDz_@?N#G>cl7Bn40(Y#1}ijwJf*XB@Q5bu&bDIoVK?nF1fBGsMI?Bv1VYSgdIQAW2Ln_6qr(U3#^Xf1_RD?A_K%t}bqsQ|6qtE<1s|-?5iw`=z?MNJ34sItV#qwrWh2uPs~WJ1akg5LKdMlvm%hSy`R_yn{5FTyklx)=)gK6H$1or)YY7F*CQ7r9>aSs7&leP!G+=!yCxpm1>P23G+Sfc6&3nxJL|m#70mY3!w<tBu&;cMamiaS2Kk%pf*Dq@V|$=$@XsAb;28d^Jk<es)fAT$ilEM_^Gp7jXFh3`cGIXhLkX^I8L+(BVj-Qj5ols!3-Nl3e_c;!eH^~Qn0^{9pkJG(BeU`%{mWG%(X0l??gKSWt_9ZGK2<hAMT5)EURn8?qpMZCvnkt9(ty`Sbi&qxJdh>>f39uUqQMG&V-e{h2u;k_7FpL)H7D>ed6ppK_^6594OL|JMD#<eMh$_xa>QR>f3h;%E5z%F6!6PF6RvVj!r%RAd*N&Srj4?=m*I=lL8q|;K1~fz)+FYr8F8?^APYm_XiuLjNYPlSlTybl2J;K8m#L%Sh0x6^*wzjywETh{|&boXY=xIVF*+1)dPjPeL0XPTUr+<-TkO;&=XX(wQbefdJxpsPzmxlu=vPWpd0)BUVTPDh;zDQdXg;ZiyEsjaj8lYcb)U@-4?f3d>NVe(~?!SBMO#fFaDg)B-a(W&dtVlY(`%kHGgASD8HHxZ_^cwC`C}*vJkEZbjG>e+T0jybZa{myH*~Tz^~ZRwUolEs{*02&fqP$5ElK=Y}MCGm^DCmyrut!cPz_nMrrkg=*iLfC;n`oA4$>u`{YV}<wJ&f1u?1(Nk^DH(8$TPb(|~OeHoUN!Q~y{;f=9MafN~v*Fb#v%GtZy3C}0~IH)OqtZF1U4_Ey>FWc?2rMR_3t)w}6w#8e`MK-PZLKP9U!znUy%oTLgCywbqM53~{rSvMTbFTwLWZlj-dClT{hofSC(rzS(v!29w&IG;R2~8WcLM7zW=^_Smb-3RAAsv)hIFy8<^qY30&QTzNv`B(T8M&5;RZ7E|0G?5lDj&pV3M4%gKKw51_+!9ejzQ&5rc;O>4G1<3e4WA^UWh}AuHJea1ug70A&N(3tCyaRM#FloR8fz#6#0(>^lD_jJ897TgU(8H^VMH-m&R}eyB#}T7Uh)-ViK`HtjY(io<DMp7;jiD{sxnP5FR_m{?!f!Cc-zZ(1STGxM{*xllfG=>|(u#aX4Q^=9NY<HIc+uw^Im0FK)$d7QP`rJ}*=TNLV-mY<4cznT$sIIuf~^CykbeGc-!05)O%mB{(p10E9w9vRXT&B!oh6Wd?b^#^*p<7XZCU$+Z9A5t6i{OsSdgj}8J1L^$jzJb>PPpSb8(EI2osYx>m|_+>Q09ngB_lIAk5M@ooy$yPV-CpM<?hleEB_A5|)(i8|rkwg^ANq!W{>S7BvWwBlb@*pyUy!daPYPzU(i&Dxcrcl-d9v;n~bpYI>Y{$qc)f6_c(XfNLf;SXO1Ls2LpYa|>vLwKL=8%&O4KNEsm=1rx1;iGBJ}U!(g86GN2Pw!G(vDy+sJYR_9$Hno4&otr164NodD1gQ1|T@>e2Pk-#pr5Uet`aX16sE*TENr)yAt-#EPt($TfBk<H~B8khu2lQx58}%7qo?-cC4M<*JkU;==%r$HG;m2u76k)obaTp{e_rDo;xjPL9UO_bd+0Lp8*wI#Uj@r>PkS^(|Fc;G|*+4vQHQzfL&S<PZzuO2Ev@J{SphZ?Kph67~y<ZFnsiD#|Ojsb~2FoRtmv)vk159b)@cLDQ(Tty#k5oh%?D(w0Cv3l_s+|-Qf$rSUQJCX;}`<L;!2krY4L;fOxW|MWRtXPI?H6q;lGe+I#gapc5xhdNYx+*TV`2864<mR2oC?K_j}92u8uSQRo6Ce%Y2v#RvUxf}d_-;YMimNIn1N@c7)+UVtf^VNh6~3NbE2`)Ds#vJ*}j=Bxu^GtQ%!;5?e!+#g7F)J_rD3$^5)U?KaUDzP`FS}f&VZ_WF7`<Q5YJ5=@lQjafMbG^84oiO2JHINL7YMC8?9p0M$8^KAeJ(7MS7GH|x|6MII)uO_$Oz_0Ii!Vn%YKP0-&wt0p-u|2z1(@(N6*x%NEB(Yx78`T^)}7#vo0tJq9Hp8Z_Wcyv$>p6a)W3lCy!o%A$(MoUje5j9V#lJ60J;K?kYWddYv?B3H#w&V8@P!$BO}o|^(k!13Y#b<TYnlZuD+G>1~<g=G>gMiv{Kx$Trw~6Y-cWMlL=MHtjTmBE0?2bIjd&<AyAj?(hu_ZkG*z(WU29D9oqD~ydYo<$*+G)UoCI1-=M;8_&LD)^6w&zEF1z{cNKISn>kM_*$_4a+O>d}muKJw&>Z@CIQP(?+)kU+DNMqZZ=qK=KT;4)b@hOI5IWgV&h{LWRDI_OBcjtXQq@Azrq$!An+LOIO7^aYKxK``Lr3lqQ7-p|;ws5QhN9;te4V*2I@kBClyCx<U^u4M5KoycT#a3|NoaQbGz*3m^>q*0H3`j`B6Y4TPZ;dw01JCRL$ZcWFRh>@*8j*hXJfUEw!>wJO=f><<MB6*RMVj)XpZg71j#tZ1B4x@2`nvqd-k6jm-3qEFdGhw2q%v>sK%A7SwoFPgjE|aZOt7gEuIxlk*gH?7(v19vr+iGy?fA_fee5h1KJJ*w<{r|EsbUY?=#CtT`S~6Ne+hKo@m?nZO;A{ZEPxAsx`dq-H@gcQBxX-*wK08qZPcaFm=UFtU*hNuO2L*4~DqGRo)`30~gxSWjTwzt`I<4G}0LmtI>hl4hBGU^2rJx3$@SF90tgk+ENeb6Xd)NUD&ARwA|gBSq?ap?Dv+`Y!XvL7%<M{7mKcWz&1v;J+z7!GW~g=%jirjNr47HNeE9E553)rhB7+ur{F#6Na#sjE$U=g1QXmfmY`jCy0}Saqy)A6%Pl*xgqw4=lid7NOzG9`sf`tfl`d`O7<styFJcs=UB}g^91l;V3UZYwqah=OD?om;qa5@N#)wfIARgWBhO4F^ci7V;h=Eyr96=-9LdXYLt=YP(i)&iGtq_)dA~v^W9wUT&WjKsKncr5k+xqkq<l3}+ze9;EuwA<>&mH^%RWa!OA(<axVeKOM026NLwC4BV{{+#P=q|1SkYfYY5^a-lKLB8bRAm#tQ{Eg!BPG-1dnv(on3@BJ2aw917_5|GJzqhJJ$#&j6X^;9NW+f+;>RAyz&mX*c;I(4u5QrPK9HMvaneo;)sRfH@kahB+KSO~Ky_iTw}fXYEXd^Rd*Ii`{c<1J-E&gg{99Jl9WTYA0j#n8!~vtWc!LrHcmuXCTJx2@Yy7qCCwf)1g%ziC<L;iCrZ#qN+5AKlw?92iJ`gpjMfucocTic&HbZ3eS?eMqc+OPy!oBEax9OAOw@0P)y=?59Mie5d8`@COWfu~!87^e;4Kv-BiOR$R&M%#>qFXK9IZEy#71;oWZOZR|HDimB5&S<h6VxgYO<A*!au~0c056nAWGOd75H0vRg*v|RJfmLgLN<lTIT2;ypbwt%biKi`F?m*bLQ{><*hxg58%a_LY9~OW5|I!%cQB!Xi^QZxLX932c70b+0}HX5XcY@9P$(!oG&l-s#Y-&sl6hyEMjov5icIp910~(;U>Hr_+g&<PU5;4@<<iN)veu#L`a~#aHi6|$Qqc5+mI^B&>`1~}^JI_tw6@b0YKou*#+y{T`WAc^&gP3gU%^2te5$2f2}Gx0(B%c_aB4CFf108*EGhMO;?<oKTF$;ms+@XN{}OrtN7-J8*lP3H6%H9VGeU;(aSeSBrodrjd(f*iQuV@M<0#43$-mQTkO~g}fvMe`_+Vl3L_HvHMxMHF^&8?<m>FBTOy3nIJOr;M7t5Z%70ZY`ag1I5t4o6^5`Q<q@|a1q$dL|qSO@e6<didtVK?osBXba{zR9-OFp?gky^HCxJ}c`6|3WIn6Eq<SAHs=-88A~15)ia4|N8KFnTS9ohWZ+lNw0SS{42i5)tIzh^F<V0XmD?s*wzsX#0>#s2FvGMrUa`<c$k!)5l);Wn0{@CzZ<Fz`U~ttHxe9o6{Pp)5|R=&+ZNqXjbI^!!#9EM<e^ZBxI<Od#kE7Gyz3xrOn7h48Wp>rI{(?Ow^$82KEsDtSE_U&>2L&zkp!rR08KR}$3-wKr>M#!2D&6sM0XAuVgy3`SO*reCWtPi`ia{FPdH~HT_n_NiD&Vh{9{-_OxV`_R1|~W!@QmncXV1sB}o-1H`<tlAWAQTSbIC1JPQ&!Kwtc7LrJ73WnWt8y#o^FZH+=hL0k}{<VVd6qA9+Go7Pg$Wu-RkFq%O1=(nQH$K6nJG#ivnWi-J?3Wgr*Q8p$J9wqok;|YfA!DDweyb@2(-6ARjM?E2Aer@dCdu6gtk?b*kov;*jJ0ndaVtx;d6T-*C(v#DXP&`S*h16Zo@|Y{yl?1E}A}y3^AJt`(F;?Wbs^Yk4o$aJ&S_yQut7+^H2i!y~P+w_rkiX7M06psNWt4t?4TfH(=&*SCqL5rt7wtByv$8TpAGpk^d_N6)>bd=sAcf<F*;r)4CY`^(qd?xY^0D`4Z!fb=f~eQ*ZKk-tZW@J&y8>3%i?&vn4}+)+DJ&33$+qXIhgYWlH1$z?!lv(WH6?5ZH+jin(4kxH%Gf3FKvnC;BG&uq8U<iPZXL&A$OP;v10{#E+&U4%EG^oYwxOud0k&Uk)7MBnfzI}ZR!RPp#J!|K>v5?2xl(h&`{C_fX9>=w0yERZ$u_Uf<#}BsFa<KZc^ycdd&p2FP<m_FEh6Qj3M0&*X*LY+0^8bA)E>jZQA2+z6gr$p^h))#%Ca-VbcJ7~U0MT*xpwbNG&sgSk=ce|+*_T)2!Ak#h0WCD@S+vnahQ(lPaLi~b2za%Y?ZL+ZpaueE@3Bc^*?-7QH8UGJydNMi%ybg(c#&LWAg=j?_>1?)enkd{rErDA(!j&@TR`(bhbKY=*8Alt@Jle;XiyOOLr8_WyB8{fFP<%h0afqZ*>EtO*uoT&<3*`0!f4zPs^Z0wynY`8(tm%Bqirv|K!w$94+MM7BZ@6iTiM?M2NwKw>R3Q0{F3oB^nhsQbRxv1pMRf7m^N*$8rk8ArG@r?(q=W1PVm_t0R}^lZOshraL;*{y*#A<XH3_BlcXHfua^RVVU8@`CyOzV?i+8ov#MZ*2rz=d>Q7VA)!V<G8KAma0F@@6WjJOw8!-xjO8UJ9{NHQ0>wsHlW!HnfWv<0@vocwy}$@p_#Y!1DWwJL7@C8WOAyeQVV4ufFeA4*W)isP3b8=hAUqLzWA{Z~NCpHOl&4D<trn<w&hI24nl90E>TLQo8hN@M1FYLHMu%D4Lx(-JOr5TJ@KaMfLQEh7KL`^om1hRQ_4}vK)etDk*>vujn3Uc`D!(HwmQ`XxRNl&@=dmD@jWo?z6m*`T52)XkwO_ar?Z%1TNZoNJmYIunpmj3x4*zz>nSHaX{!%G2JTe38q}gV+FsK!i?U-pr=o7#(mCaUHAHsgwZ9V}JC7B1p<Jx?4JgHHA7#ak98fo%a#bPRDpFIkDc2-O46F3W;H7uYbr4}<jjTU7J^vJE?(ruw!lr-65AfUoLKO-N~T^(9dBD8hrB3B5hZ!`7}G|+qMvjR3F9g<VC%;F{Hay?{s-(nDyE|EqL!Cetw{vJTJk)m`QxXva|UYa%IJEwndt^I`)!~~xfOtjZm%;#cn$B>x`X9;@qD$<76V$iyw{AcbTM#2WaK3-FI`w+^$G?19j_r*fx8XO~dCLnm5XX$n?q=m-H$u||yBuKK`J6ibEH-u4;^%2is@2pW;5FU1eNndUX7r~%_nD%Hunf?$vz))m=sCmMKcnnQkV6dk}>6w4{=Pj2J_sk#sR?l+>V1kni3f-1^a*%>0KB%Og6M;k~-et1P&9jFRkh_R5w`Nr5m&rQSKOA)GJ@@qI8#jH&#-<X2T{0iK$PrGIq-9u@e<YvBu$`S>qXJWS$)8Oi6n}F`{X#0vW51)~DskFq+HPioa<P*7wU|d0C#(o;w5;%te|E4Ci7^Si1r<N*_$4am<JD^9J6__Q)^hZtBOc>62w5vJ^RpW5bh@zAzxBC3<J<9rfsvW`%-oj`aZ^<XqIs(n;rqA@u*eP6o-^$qE~wFDG+A{`{2y!Zj3GJDMdL<IjQ1dF$e&@<FQU0O3naev^A2z@PkE@Oi#ig<qzX$|a$yJgBN)((?au5c<2M>F@uY|Z8!+wQC{vN!HTrG@!tjPJR<kfCu>jsJiL{I}rsMVM6Z(RaVQoU9b)dU>Mh)Y!C{tX|2;9<m5v6SY+6?Y<%|nBWrUE7omyruqG)`FQN^Ogpo)j93DE`L-?)AXB(IZOV9f-*^@?m3Z-4%$=!A~B91$RkXgkA=D{}Cn@lF~W(cIMV$sF^>uSNaF0vc;;{HB)0n&L2E;lPqh1c6SGQZEd=RWSRr37^wh11z7WKG{}#D5+j14s6Et6i>2aTKa>H1L>^O%8>5imH<2API*^$x<)au75IiEOIkDl!yYm5esWt@Ju^<$^U$S}NJ68A=t6SY&1t0pl)ZrxbpJ0l^1zkf#eW!KmT?<t!_AWV*UZDfZ#>;K-u$sLPqTK*{p?Q>Ru&k)>+@+V@ahM6^dr{!ve;QZc$d6`(Z-I9`pVbrXmsbNDs6;!yDQyygAzJ`A{y&vtTc$Q{3h8S3e1^B$3elYUU45BE*rw98&3PJ<KXV+yq>PwHxA{S^2F|KAMTX+jSoEAx;9MT2u6W9A#%^hL;?8Eh8!Q@`i<0Diiu0`3i!gGmaX7%Me8jEHM*O=9$vuwX#)C$J0v6iG$zl0Sr{M>=#y>^y-o16Yu!XEZqd<Xj=Tc>rOcT&{DH4f}MWb&-Li1Q-MkusE<9N973$gB;^9*85!zBBfoN(!#@X7A<$)U-U&mo5d$}J`gWkzR1Pkf3;q8cdTTq*oJYTVe~Kl$ka=I;ZSMghzIJadWokmVfbM!EBIkMJ%ts<iaLaihnzK441^c(2g~pbeiZXYk~k%5nO)m(uzq!A)^w7}0bE_(r|V=pKA}F6EFy?yYNOBkBO)fv<z_It6U)PGoJ#yR`C`jxjGpA23(P`S^y7fFnExW98lu9%1v`W)#b*TZ92A67t}*rb~Y^RTSpIVBKqH(8Y-I!9YS8k06x5O1IShp)()QWFyTAM1qXX`lx9?zi$6u>Ue74VjTxqKxc?<a?6t2*r;`BI2Y<H>Io?L?j2BW!7XPc|ESsGsFe^MFqLwusI34t5xp|czBlTDxB)*(jKzf(!QMi5*7-=C$0qIkJWgC8^4+*=wm`x4u`g;|Cj{kYIexH1Jj2t4V!J)us+<_zT-dL>cnPq?gIr%PxLgN`{D@}NKmpm>q+`Uw?AkUT`ZuYzB=V+1k8w%)E~6GAY;VvwX!)410+5R_N5DWyxB!Ombq2vL0~K%?Q7?41@+KQS@V=DIlz3*T_*EThtx(t<DUBQO`Is*lDQe3iC@b*o!PKNx#G~t>CZV6<QEA}{9ey@k_peY4yH6(_qSiXu!BR|u<4DXvj{k|RrC0Seel=f8=KmN%uzh4hm^}<S5P-M;qEq?UBn=^4-NjirQ5yv+s1-{#t%Y3GG6IoA2H4?gsHsC3&RA+Q)s#PJMOt}pwck8lun^ZOh{6!cSs#*vjCvIvW6Leo+EReeDcf8KKAyIpF&NQmjm)_cTL>F*2BdAwb?m?#3e5(7SwY~@h{yAD`rTeBOL)7?pTMVtm?|anQ)I0X!<;o_U6j#6TA_D4$VhTA{!moCcELrd@&nmIY56hULf^%k4-pPfg0eV(Z+qLVt>7pcXwjLy?0O(H5US7!VN}D#7rNjB3U%g9fhVD$frhFsGBqFfkVXb}xOhJC`NW0R>!4lv<Z}QMq-{g4P4#)dC;{U6sc|%FM=&~vJS0&TGL8#`@Dl&*ZLulV=ucuKi7i0nzpokrFRZ7ho~ZoremI@vP4sj&m_0)yaCiY&<N~AeyIQRkvmoZd159nettSi1M-#B@Wh%gXOxwzogBL2MUZ`|g{N^^)v}}kCUM|B>r$&pN5~QPghH$~q=Ev=B@9ao=p>?9V^ER+5xyH!X=?R$-hRF*=?339GP&9FGc&^=8h6?aHktWjR*h+;)_m?~IQvfsy_xv#JeK--9<0(oc0P?9W#2s><8<Ps+FD;qwVf`<L6bdi=VGwY>c6`9n<JFDz{~e3g=bb%}j{@O0Knw^LRbq3*v3Gn+KYd2MaNm>f8FHZMsE5-}Nw-QjdC_Q;z-^OGWl6Y~t-Ub&)T&Jd$-+e$)*SPV>gHns%z_X|@O0BP*5acQ{pJqcA><uA3?>`tO6A~!F)E|^)o(MkO}<z3aGy3j{RlkkK@VR=+ehE~F7MOe*R^uFa=3M&P3eyU#gqj@(V2uH6l>bzB$G#&5YtA}Z;T890hxf+P&G?tsMr59Ailk2N?##4`)t2plnNeMv`VpBe&Lq}dZsQKd2bXRZF10943DMUh}dF1Vw|)FPBN=P5R2!XD#42nr^sikuN7-&0Wz{8p;QY#u#APO7i{3cMuC@#ESj6pU<}k3+qIB|Nm!DeD~$ccgCD-}0^PSf+c;2`fb@5Vi-#f7vod;y3T7-?wyI`akMBezjXWa)+`mrFWT%0rcpB4rQo3Fg=I;m!gPBu7PsJq)V!i4gX>(lN7MrAOm8)w4+nfr=m}<e2Tgi-=6QhJ@0S3Y+2KJ5JvlESJHCX`SKo;Ra<hei)p1R@1p7~?OXlQOJDxY4eSh0x(0knOf_K<3t=!vbwI(Kf(_(6@kXC5?-*t0XjTG&K!@PwCEmO`VXsUc_yG{nwD*+g@zpT*7M;AM-I6>zWpZ9ub=I(H!RF(MY<t&>E<pj9DL7HQWkvCOjaDD3~>BvBffh)PdAoo?O`*kmE{cAIv;n2mRoqHHWh9N8Vk+=8`cYy*K+bgGxu(hoXZi;?Hd^_G<n_q?8B=!YNENddl;ocVO?(?;6e1t8g_=^2Dd%x-!ct>*W2Vo66Era|YBrCE(QLgAEXJi*ErTlZTidP-^I$qTKCQ8P#<&qk5I&Ve14E#h<=<q6Db8Edmt%;|z;F-J`^A406;C12sRbyQf><+UxNS~Ty3AUE4vK+OM6Rxo15AVcj8>NF494f<~O`*?-$UC@SGo|jtm(Z16P&IKUeoK?&pVzAgqdkFWxtag|K{TIG_%%Dr<pG%*Rsa}Am^diBvITZ0S`gNHK7$mH?J052i2qdlGU>%JNkU9eO9a$waDyFbHAEn~_HyoQpm4g~*U^QgJi^OzH!oHOu7Wb`yHJH5Zsr($XY5}nq@1nwr8Vcmn*E(d_`!s9bT1)iGgYK2R2+o{7BFHmw(D^6RTt8<O*Bap6_Ufy4M1|9lR6lOXWQDONxp5ERrpCp{rU!j*w(DTMg#R&E&hK*y-bRPDbh+dAMFv@0;xEdIOPD_z66wAR*V}8V0uNlV4>JR6RSTm}+!5UsyrPiZ4(kIzp^iN#zg!p9&R{JKjjfoBA9)Ifg=D!!@AVEHM8mN4A5sZ449P-RXw0*Kr6JN(sZSIU?PgF#0@suv6ZMcRIyVdWz^{GgaxV%xybi|~RJK+fe!jpcFh$9<*oE`y%WrrIpkpp(j*|a`+&pz$3Uixts%%%%rwxciVO&4Y?Rjl@`f<uj3-r)E(khNGZwe?Z_1OKRJ)v~8b4C-Vb|XYdwfh3g-=z=uD5OVlHl;swyc0mpkLHI$44tK$yj$I`99WP{<xQ#>gj7qX+9+w3*uI>tssP4Gac`g=w0#g+HmL3(AA!ahxzvhg0JZ0RPfb)&O<M6vQ8mC5ewn9Xu1@3XqF@s8)*@Ys@%(z3l;V9q6*pA#a=A|5spdec2w??A<-xMI`_eNStQcizxYQAaenAw6%i=7G9kU*fbAX5y0ZW5w@jY#dzXQGs!klk=uRa{ZrU51jiJx*j1Q#@Y6i7J%OuPcRuB0JO(2$7Q0AHEl3NN?<t0`oENc0~ia-05vw@+&p#(8jf2I#LDVZVl=|7gnk)Mf<dVFguqZ}Di4n9W6&R`%vfZ<&ZlK1j-dFCGdno**Cs^Z@|^BiuLkE?{Lr%LE0%lg~N82qNNeZ*LS!(#|Qt3K}j9wJ(+DBZA01za&#osP9vGh;>Erv&9-)knUSOW}In7@pS0Q<)0e_ynlV`uGH;1t+vvS{#@o<nScD;b!q;u?Em&&ryqDfZdswwi51%PUKt-7vHF|>Tmrag<txt{rS^#dKrp3fATCoh59Kae>R;DeL!%3#HEm-#WlW_sV4>~*a~${eB?s7UD3Vcyz=ahqicM;G)UhV-JSIU(ajgURR<3G~y>8UCy&%00bJmV^{Kp&#e~eoH!WGeD$ZWC2_PG{U9C`dY0f6qhe%J|bb!Xz7J&`T+tKyAX6|}}MW^fXEMc~&9FgiDOtm@nNkN`)<rt8HC!NGw6;Qz|ezyTUQLWKBf^%uk8j4ybQ0mD`n2I%1h3Xf6xKr?OA46VEa#(2S5xI&iKu@Bm&?Rh5x!x<VGRA-=FRA3(<!TP}A3<oH<8yFXS$Qj!O8@yQIV7nn?fT9EpR9LXl;7)AdK@E9RH<}4p(2!ZACPzGuSUN<{t#7qIXMgHgbgk58mKaZ`4qr+nkt{LPX&#4B3JmeS6cbvEBD7jaOjuMW6-ml+l8UJmiRm<=()=x&e<U18#MNIDcM*TH$Fh>tv<@Q@)H&R&ZN-1<SFNkA)xU46G{67GzdbZoJ7cry;Nbo7krC0s*@$pT@5Z&8t6@E6lwp|`G1EBB^~wCyCuzOf64vp~*iDmX{*$NL^$~|P4V&_Ht@&_Yf3B<JY^i*1q$PH1tMv`XtY70by5f58#g9K)`Y2Dew8~Ezbx~s)ys<XJZJJGUKWgCp%>Re_@k*;*v{<>?eo`F%pnu!8h`l#&G8!3J+vjxUtoDfMtQlLa{$8VN?yVihWtf|>^!7dD-yYq{_RQ8!jJGcl!qTo^X+}T4dmxtQbVS#Qr&dRwEKd!~U-7;eIc;xj(Ov1L^>b|oXLO|>HD)?pT?rB1MG|sn+$x+NWmKk!&Xeq~Mr#R?Y)hHBT(fAUXJP>m34)m@=~Pp+O_bmWqPGjp7-RloEa{wkT$d?6{1g8Z@jJC2t71AOXT6%>_$Ix1jl6m861fQ|o_KMsFsnMga_{KPi^<Mlp7~BW(XfAQf?XT1-YRyQxW`M-P5iEBw0-(StxP_56DvB%`YI{SV#M|>)M_1%1bopZZkSU9VT=?O-56X~iOF-82Z0#@^308`>ie_e_s1A|=wRzWGmMyuJXv7qaJINBwuNt@0tjcl>{}0oLRnjn7{YjcUK+)?+HsW~Cumz6I30nGczIkTCvCW6`y)NlT3&}l8ad41MZ_}PmXUAfYM%voP{oU-QP-gqKWxKt_wBwdcL%WpCmT|12yHn-p>2I{LzkFu>BY*<^0taQU+&UjkW3<dxB6QQ+$!I%e5(*&i|J%6ZA@unqGzMU`AaGHMebOdA-FM&ycZI&Q?0dJw#qgM(d>`|6JouHV*Tip=IufS3X17pP$)R87cY9G(Y*tso1(Tcms<4+xPonx)9qWukKdy2%sPtkTWp{7Q!7`o1c<>4>@os}x;4~(c_HmO^S)49EnC|w@M1P;1QjbDZl&>~%kZ`Szg;^ezjiTu?8abD)i&QGk(|TP`1r6&DpUy&-pHrCBInc{XY5kXxBDKgD8`nIF_2|3TjK4|VHwnMATe?*1HBJLVaK(CTK5yz^QOPv>ejK&DQwsOa_681{S8}AKX!US8X!S=sSWpy-CZ8M!h<(Y4C!Eat~om(ctD;j0{r<i<w02}4{F+v=RZD#CLF~b!qP55$il-46jpQ)vLZr`%e$Zm@$$G_+<)xkr%m#xfimqBElRjj&^VEc4I5IhtbM_4{rkv><uXc-!GkU!x9bIlkfLAIy2Y;vG>*H(I5msKa2xR}hM~X`7_m#m3MK`%^CDtJxX1U>?cYAl*ixE366NE;k1ft}qR&TBrdWcw_g;Eml<m!)W7aQG;;mRqihb4m-p}^+{T#Bm@4Z!a2f|0_Ox7B#=dIhsUgNe|5A&V6&9~b8+ZV0GYKQCGHe2=OV&~sh9YjSSetDyF#__`|*L>!z=hdf~RG2jVXJhT;4!S2So=zm%Ni$tclA@ewAGoE*@_2%wnVf6p-fVwfDsmEu*CL`_l?aK4OBR)!TAq8GnT?gA6j!NKqWFm@h>Bzdi8g2fkyDXlj`D~(j3&A95zfJJPKF{m*@<XQkLls_fYdx7Q>@wWSNh><GBytqg5!V;hiCXE1jok101(%+Ij3_UB_$>0&PUlEW93EUoGo&_btI7I7Qw->p~2alX~DZW9}ZsQYbH~tZf%=NvXYV#j_dle0;`EVhT6;T2l<-%xy`MzX&sr_amFl^ZrRpZN}zlM)*5}|W=3}e`3LkFfj)nNK4X-bW?7bXFat4aI?F5x42iV2TCnZib{S>YdBjqM`MST(Ppf+o(Rw<GGPc>r^mHi`{ai8bRrr~SrP(=S<S=r2*;mR~&qua;qII7>G0TfyOUl<6ON;Gmr<-r`{o0%_$AhDTb8$A;%-u^L<KHswQ2>@5oSqd;U^b<$%cE(B-DXZ&+2+4!_aQFiJsWpl+y8_@?<bqxKKXx!LN+9{T~}9geOqh2F6e$joV_#SpP&B+)obeRWZ4-{(E5`VVs(7(SP4^!ub8RYDoCpZXS@NXlTS`gq-A9Rp0~WzxSAymC=xlgt$-VLGZ$=MRXt}vM?pMCl(W=RuNcxh;bnRmOhdQ4cx5*GW3n4WTyS$+>q<R}+T|WTPN#Dyg8@mVb;6ltR3m!IdQ?6Yo&bD+l?Gf6C`}*P2hezE{H2io2SJ%g$N!nz=D85}_Aiw<(4y0Zcf`yN??uqHd+d2aIy$MzjF#w2Z4NA2T#dFhqk?wPGdbaXft0@&=gLPG#cc4^U7}#1iS8&pt?^_SJDLT%B#SN-kSr@mnKi6ed#<!Zk-{qq?pRova}=ERFMhEV&&I<QNI{nm_0N*-KqB^ncrbkUMPesNM>PWx;1>wYCo;tTI87lXS-gxnAzQM+iWRdEAfpJf)(TTz`L%}Q{NR!hj0zg^(UzDM9UXI9|E~w%{Jj;iK{D}5u9jzaQpaBb)>_?#?=lBQOR|c}+0lI+0)YiEkDF|9&ZWVeDNjOS8*px#Vg$$4*PPbh>ZZ!oVR|=~=+WomR2tP)rzD>2XtHojZwkwj<G(+&8;npl6RS<z{0Cf@PpNF3oi998!Q9K}OgJ=CcqWP`zgqMrLKf9=wB`DcN|>a1sXpk%Mbngo<d!edpQk{NM$0ZmrVDXa4Cq_|^jDSmoi<z?csb;S+5lWpFy-@$v#U_`6n^h=E@ZGYUj)G_jTjVTe;0GjSMeHjLj7g&rxeqLeQ<1W#HwmFe013Z)Uc9GsZ5Cn{KC{hLV~14t+l|&pq<{K1EO;<{zOrZ+!DDlbocJ3ag)i`ZFsl@vjD^j`?`R9-HUCnr|iQiw{&2=I*6ach_j^{qeuy=$jY6I&L&dxGO&h^Ktn$kB|wNu@5(zUk3RR(QC68VAWN9Y!|lRFMT7tkZZevn49bE%+;^Az#GEkruU0IaaVrf=_?8+FTkYXFF=yK`dXX-!hYVI$4gF^3vTLleY*Uo^rqsx$cRF$g&EgeE+{#hJ?0)=j%DMpI8CdlqtNv-8%M&pc%CL<MjyOsONR)tl%trb2FW&0mNZp(o;^30i3q;!V`CnVznzB3Sfd$La2J+9xR1w5fIUnP(f4P?~_|jbu=c|ywtZ1!uG9F#FO7?3}o@G$sm_Duuk9JN-yrtz?fdaDky8tSiHF=RHPMDBo&D50gA87xz&9$pwp1G&6Q@U$uywQpncP*j_DL+W0f1Pi*jzA}`ef8cruB#QHffjavvKB`(HbyXFPx#hffh3SX2okNZzwh3~7*$phrFuBL?wvSFdFao9^cYs_*p08u#SF5M$mg_6v<nMGvWUJbghPR+3H$^F0aIq9i3O{}Qe3D8-jYZuT$YWGAOR7-lz4<?t)1@mgQ(+ao}Tw?JS#Th%z^Is!p4sj5Qj9WFQd5}jZZvF@g;`aTt)g6i2t6Bi^sH8FfEYmu&sk2l*~eXQ+Tp$+86~y)c_zw(5im>=wT{J+wWt`N_nW#&B1}NnU2AK=h&u$31-m!e25d=J~f?4*LOCr2+4%(mr|HK)nsk(Uw9XF_1r#!@FUTlEtok`x@sbzKV-9JySm#Hp=vAi@_afND`O5}FNv4>sR5U~4bA08PzGSe$*UrKuQ*~D{YyoGZ&O)`t^Ni#s8?lzdgW@f=qKCR(>Hvc)s&lzWvftE@Op^sNWAd-D9kJVT`mKREK0%^2a2_&I+a6U%@Xm9Hfa_#3d5Vlg!`{HTvQR5t003PA`GM~NWHd&*AmC<_w!9_5GCz>M2~cZJzBA5T?aoc>H{$129i|C-T98V<{pOx(Nq=H==pVG#uHVQf-#JPa2#b~PYPID3fpWO(-82-Y9)Byh)HB1@>v36wW%=nG2;~U_umR0#avvCjs^u4-vA&Xitqtdr}liwCe-T72o$qnjFi+A^LL<w3-3z!N@*NIj=@BDCJcAuu93*29Cis-)oI(&Y4L^KtYo<khCiN$%W{H;O$CPjufZ5ctcu0KEz(0_oY|X@#?~T*Z7|COIdR%a>NqzoawnoVzRNWX`q9Rh9Co$<09}AdIcUg|h07yh>&-p+>n1orzgQKj#A}FBy7+XbRpe>Mb983-xws4Ky9R_taz0iPtCX#pYg{>ks8RIJ;A^Z%)L1XBU|%ECNU*o0o3n1Skp8&ushFI1qfKT_MCiXSh)=PibcJ#!rQG)MtGp%dIvnzEm^wzqP$Q!1t7XtK&NyY6^pbUbbwj<q2o7369xqs>0F6X?$*`@|GdbC#CT^KjqyAwAI~6<smzq!Ryttrg15r)gGr-5ubO-P*+A=T^77u8|c7*Es4xM)H(^1?$gm^v|hBtJ2x&EaE1VuH$MT5Hzn_%M3tq~o=lGH3fiHxnIaO9|qlw0T2Fh$k8_z^Z)(jBK%-6o<jeE(gIttLFoMO%i-fva$2D_)S43_VoJEYR>9br6HLySBG}pQ~sCqIsd}zd0KYj9x+d-FjMtE-cP5%?6m~r2ij-jGy{`k+4r%`z-BVryiRwmc<^-2w-x~nR9CKKO)GNCW&vjvmk&SQ>(e^4OA{4s_eR6su(tD5NTUF>f1vgYA}@Dq}}WiNDG|+Fq}bMXa~K{n$EsRH!9xFZblA7ZKjJnl5EeVB{n5RwmyH;<|WiB0k$bOV}lHAqr!R(6jW$`4Jhjp1YiOAc9#rPD%z>8X{h6&0|3HCXEjG?JpST*8;K!pLQ!pDs-ecOWbUcqbB=sQsx1y9zv2Pt%6~CwiSH|`t}hG&c*1Lq6QX15E`}hWhB2pI+&4Jhz(fHjIW495TvDa;g5I14u;Q1%78oW8j5kA}o=mKyp}<i8J?)M*7)J~dxXs?tU=)wk8j!YM-!;I{Tw({57$$6TN;zUMv;k2WNR%|vq?ijXXO5M>A}ydvBQmUEjhGT&99wl3!*#~stgW)aL|fQam6-3dTOD#Q%=S8p3V`3PUa{J6)VqiI1awU^j`=0+rM1i8!L=?Jlg$WyTj(pTwMWqh3q%<lD>NabYHggLQd!?@{m>1zLPeGS-g)8H%(g0PzG6emqVpL_i*#VG?DQu}1#Q;Blg`m1i6O+>ulk`F;^YWE*eiHq7B_477*Nz^ChH&z*n4Vx0Wwd7kRNYG76fGq8T9MvwxO<+?!bWg0MJOlLQ06Yw6_v%yysMSTk<mXz2{=nE4{z+BXV!;=5r8FRXpO1zHfOIPIJ@!yOU46dF0PJs&*U)qrTJxUWGsR6f2xoisf_)LXhbJjivcarxe&=ivdZvwd_jk`T^E0#*$A~K$Ih{ag8iVEO5~U(G9G|!p&Ag#aZr4Di|FZH{4iT(-cedgY+Nvf@n1|O~4+*1<hotjSHUV0giEr93gj$ipzlbf`)Tpr`9gKCL*Z=IcJy=*2%1Cuo9%DSz#FWSc(B77Wtcm<stH&Evfn2W+JNTXHdvj39X^SQIm4=W6~)Nob;#3=pt1Ol-rA1FC@Y1%TTP2n0u;C+7x5(@&ztAV1dSRNj`#9w&wA^$;ky~F>pD7Gr@)#*!^)Vwe2G`D;w>(W4L{nAuLqm+F`eF4^^?JTm-?Uu1C0;8|07nAyA4D3{eLZpzVuqQ8rbL*EP5q(IRE>G~<oNMCfhOL`?J#TG?)Pm6`V^XUhXu(2}9B@{b-Lk_qbO6OU8<`lAGeWpoj*zY^sEKSw<~_&NDX;pavHF({Y;6NJyk=BLf55;0mtJ@xx9j_?_rY-k={*y+EG(ND5}Dp4Rr{U`t7FKIphX{~&L+<&gu2WI#6%gCSy{%hjsCTSB|p|(P>{zQ;&Ailu-Vg48U=u_{W=GTx~esmR7@0g0HKbEI<QL-{n;$y?fU*M*H3n6(M8)TH*qzE&B5#909yzA9cqwZ{oU&RjO?=p1a3i7JTEVH7IjDIs>g!o;MnixXdW5X%^pq{6V#t(p5p1!c*C}&9!7@!fzHmp7<tUZ}6<w&b*R0_rVdv+d1ts#VDp!Ho<C2m!$s=`9hZg5;-Fx8vxCdQ9EI0m8<WY03b!8lh?J4Z4=s~V43Y9Y$2*FI0gEVN9Cdga8hCvF8%rSU^k20bAiY*udUzhf1vS6*O}AIx=|@L1*c6p``vRy;E0k*bdSv#BoWN4BoxPb^2fIeh4mZ*hQ(qXHSMCd+)*lp!Er`EV&(A~q$pTyh`=Ee_N>b-Es;I6-m3r@os}cHP;?JlSDYuO-&~Bs(B9my}3fY)q=o;8+8LBe~VdL5D=}e{53!V8}6Qj<Qc4S)?W+XeB4E5(p?FQXYR!#30|oK=Tg6i*@LskrJ}+m_B9Ez%H{slV?qanRt-Nf)+^-L3!i}wo^_DHcPHJPvs%0nPBJk=r&&JJnHQQhH2}T8=;fvy!L8(a&mzo*JGbH+jiFn@XbrtD>o|PLsFtHK5aGE`&r~H4$4n{YNOL_T0jXlb1}4iVm&P)Av-vnxIh@hNAwpz{SB{Z2fQT^{x73b)mdo`=+@o@*RKEfEyOvf2)QUzm}Zj-ZF^A-PvFrkdCdCS79qyflmha<_C#?XwUUI6Uy7ceqja!iL?#+9WC<MA4Gs*j3z)BROf<7kym0uFUpT!27>+V@b#&T&h;e~0AD{H<%=7LxStu<hcfcTc4it7!T7Gen2203E(|)zoO|g$6+(kkD$dnZBUfUwV$XAdSvL?TtD9`vBzrxvNjfDO$_G$>4*`uHAB<qv?`5D|(_h%H^&COYp*JYUE=eHH2Jqxq)*p%Y<To$$L=e)!1VCt^&TBYL}R)p;x*Xcvk#P3hVzXhoZF)>rRN=j90He}Lt88(gS2%FhOAa0|!10jTsd~Z)vrxQLxRdtU3ijp-(_~la?k{|~OISs2;r3UGtCCmV+6#8ss0wtXN5TbDJB;lLfJBQEMo&Q&S<^Htx`w;-ogBqGJrZ}_9*30#C9m%=!@VhxW8*m&EPGAs_TBbN2Oa;tN8RdL9;`-OuLmRW&YAg<+Ai(+(1~FSyTC%h{#fs|^kHZU##D&wAuqeS##_f2tLXawdDZqJ>+C&ui0g&ejZ{Wh0Z<IGQ(O5iM<kZUOQmq~rQell#>Agu)cutb-1(FybL#SSd6B<AnM5o4_>J-GWj@;p+`(53;2qUPKz)7tXg7ST5y*=mK>1tj;N%;2<6C;fOk*fZ1l<o-wIS75cn?@^Zy6)HA9h!iHoBxpnDcoz0Dfqk#qx5}EfnctY|12Sva7VD*1kki9R2G1#yb+<JT>@sUWvfB}S+!k8A#qHRTK=yJvjda-z<5y-<4d;p9kEEf`jnt}78#9lB^vkJSxju?TQ>S^VMO>6qBG0BIxjQ$C^mu#R8SWUa<MA3B`|qKNESCAp2`Kl9{{Pe;zw&~KDzhz!R;pIIKTiN?Ypbr3<4h)X&#a`A=Ff>6^}kR&NvvPn4m`J07!?xzWOx3XV``{`p}%z{FesP7`-+!$Td{tX;`bb#|@m!Z;jez4=v)r`71s_kUNX|N%_;m{A5U3mRyFy$0$_0rjO>{_&g8iPB6FBY0M9rKAQQfM!py?q$qtKkf^U?Cw(!}BJU=(s35*%)KBD#<+Pxzg^){mf8Kpz`o>uWk)u?&0tCoC_U{bo&OmS2XLrcV;mb&OKzo*-6$JCk#m<qdG$AIXm3>DE#&YR{<FDstc`ChW5MH@M>4JnM0*1-*PX@Q=k-8S+l|0O0B0S1W-~)C8R>5l;W?fU3XT(VP_WCtW*$~-?@GcXx*}aZI;j=|IRzBlS*Ef%CpjXg`u&aIYU4*iBb%3KD%NC1KjQt#WsZJzqOeQf`G>M3s^FFbTe>}L$+qX&=faV&0#UVg7_gUU8M)Id<B#Mp~LnG!GU2ZP4L{u~0Yr4~#tIpDOdnnzIGyw^%l@PgsgY9b&$%CznluXsg`HRXJLQdnL<68V=pW`xtq&edoLCi-)Z^NeQ)ivBN`-lL%PiH6iVlR_QP&XKVQF4!@zh;7`p@3Ja{YE2z#98`-iRs|$QPjz7C#b<O7iZ-pciJFXbn1U@3F&RxuKvW8Oq|yyLPYNQ<R|b6N=IqjRK5?D6R#?#{f3r!_*j_#CMF-g&5n{?Ao;;c0(XAhV$)#!J$nbT%!3{8`(KJS_oYy760>?i6X>z%9wvfnwh2q6`P4^h8gf&t(TYyFf8V^_CMuPIb%F#{z<SDke`iEK1j#ycyzZS`%^uLYk+hVffMKL~4t1RDoBX5x;LU%lH28X{Tz?*C4z!y+_k3L$#Fo$1k7dE=QysX&5q8lR3<<3v%YM0krG~pPWO=~?2S3VgwhQcL31G*a6-hNHB@KxYF5{VKx;V`5(WPSI7?v+V)oDs8x4tv2RY>LPwt(PqMNfcfVOc1O=mzmbL|QX~tcwD`emUQvXlY(!+F>?J33Qa8*opD_Lo};g<_cdFFp$AodpX98o#8JX;bJ52VV%^v2v>{2pTkL9e5ai;7G}6xlmv3G9GQA+Qlv=$y_^?~WH5GWV0tN6Yn)kr5qmD2XT9c;9sr0~8Hk9C=FAy~bNNZeaEf}w=O~ON6U|1i(qIK(uRB6tgkex9x_gt@5lHA=dpp7KlRNn&633QphpX6{v75`SfzOlvR7oyXbuRkxw=jkp*VD$(n>A}3e3%?rMKNJ&jtO*Uk#DDw2?F3JCe;4T_LKNvX5_igt~(~7gW;p88x^o~q0p}zMrezUmjbeH1PJBv7~K202c)T85Qy^}tT8w$&nomgwBL!M;6p8;!t<!Z+;$cPEygo4M3ZIpnhyJvOfNx$7R<@>R-Ms5>+=kNCxT&39l;$8XnyWmp)0T5&dv@Pu+llU#y66FjUF9>l+tWhm7F4}dV*MUoC5887y*e_DGXW(faKv=-FljPW*Z#O!u@F{N?XP$(>On**M$a?TACdozf=jtgiK+}9U|l15Qx@_s&6$NOb#lb^7|yIEP^ExDMIhguYeg$++7+^Uja2@cPe5REYYc0t6A~5jPJl|Dh#y4hHY&j_*{U9(Rbr7kh%&Y!kNRdSI7t-hHkD&?L{b1%X|_YrkcwSZ!RlVC|%BvbMzG<2O8VR;cE_Z9N;~q?QTVP1~Mk~E!QfV?;VA=qy)p<qd-bG9;4zD+jazFJGpwk)whlIx?hDs*#}Zi>^u=+ABn1k7|+eUOO-P2a@^)9loT+q`LTK5U3}dwN@5qvF{i}JtJ)=I;iYRBuhfBKeRL;O)ep;+5(_YmUa`#~=B&EZX0X#>T~!%Q4Q3nvo%$3G`jQL*Ogrv=B<4d`W|O$r=<ZM}#Eltes2(T_;hftMF9H4IRJ1$CElS*c2--4mTyV%-sV6v!-Rclwhy}_X!bY_BHj=v#{U$lG$|sRF-1hyHH<D(7*b#`r8}hQnM;d_Af+AD<`6C3^_Gso*jF&`@GE?Xa#92EKPGrcGqEa~?RYp=2b^zcI0tydLX}&mi<0Qf*Y(!KEh9|={z<iYX`HNeW>xw%+1g>sa_A^22$V1wE0yTtL!+p~OH(-l%_u<$d@H!l(NrA7&J<@;uWD-5}juKiCYaJA6#BYR66X;tw=7uzA1F);w`SPCr;e1fH0mBvX5xflT<oTV1VW;Z9e6QAcYXEo66WD5(brwm}Mf>y2h85t`Tj84KgUdbbf+k?{8D)J%k6VDvmTgds$r!BhT{^^IX6M7#65-0piMm4}M&<JX(}~{J<k<Qhl5-I@;W6kF-Ne)AniNg|;A-#I7;WHY%lo^uMr;8ck2Dsj|BgC>g<wh{U)BlXw2D7#P~?Vc4Kqr<E%=YizM7&xt10hfQ6Gs>Fsx0!C5$A=lsTPt3`wt8GUY9=^PtYf#{Zd$yd8iR1W8iIg%dWk_LVri{6YYKq9^D7ibnVpcqt*Jlw|s<Nf{rprct;7b4q!Y?=_BAsZ@ldvm1ND4T-#-^W&t3+YH)}jX1nBq4lYX1z<F6xLm`IxB|Q}f-a_5(|N<AEMl|J=OU5MGwNhu{@_4g=s^Vl;O(PYM;bB9F4|t*^zTJ%7NM4d+qZcKJ6!YecZO&vQM93qVt`9lE3-FR)7^OMUqA7*mdKe9Fim4uSs>Yo-!#q0<g#P|-I`T!1d!ASs(f<{>weX$E*PS9e(=zVCC(ik4YKhFpZ3>p=iH7NPqW(w7uIRPPc+B{?ul2#8RN&Vh&Kjm|L!wOZHQ*1Ty?wZYB_jj`vKG8L`268*;S~jK}l*$FW}=z4l|6}gPcxRQq9>fbYAFOD51PNG0q|_NLcwW{l{KWE2He4O`cQbX>FCer7%}%3FMEVC!fEI$@#XL1<voS*TEKBGwn;MX#v`@#UHY~lG|GEYtS%#PgR)^2vTMdfeIPezH~r@TENh%qe?{@I%9gEqS;F!BXEuJD%M|o!!YL+Tc8ir4nm|Q$OAQLJOgXsG5(K1Kc-cyzt6&D5O58^)8D{#d&XItk|0ya@DMVL^Z=0sGI?<_c49j>b!-FA?+~IvCubv}rM|(p%LWeZs6t#qoEin#0)xhw%=oF>T*6;fl5-rPB(~OnUCFDgoC<BE{=4s`Q_-_-zG@<@8Em7tMTiT|)U!{`3Mar*#zduGL2#Q-f!C71fHLw$<zuU?YLCxE5BA!_n#mv}TzoI;MLFPcYxHw1F~~3i?W-R!VLiCn`+xjTXdo*9!NCJ^3aP;uxW-S_J_!`>Ycn4m04RHW_IDqgX3+&{BZAH6Vb-FwlK1_>$s*<!$mt+qo_D+TK)~T}`n1|G0P8idEBOnq9_eA5Vb{VP$2y@axqd#jVjb~Fkhqth2Zx%INQQhS?<Pr=F@JE|tZwci1&L26TRvlX-_vO_^!xL;hS!y4b~Z8{f@NM2sX19g31m-E`od{FPGy68U;ChFh>CGjsD-JX(Y#Qu<TD$rt<&7n)iS;Bs6Z72o=SfV=HjF(%+vsg-&u;moET2e1<)$|<^{iIx2~!zn;!WGNaqQO!m?)lFGvyG&@_n-B+v%&b=dL%7j`z_xv8ZMm4h0g338<(vm;a)jJ-K%PGzlp%*=r8I=Z)b+f9vjKou`TD5&EV`yD;LHhKQO{bvr;+VYW{TL}SZs|rE;rNUsg(N6nlMWMwiSwDjannbks4rl5MwU1VLenZ~H6xbOE$3y@?_7#QY&xZUzjj5WTu#&@0)PgDY;aVC~_msTVh6@8?UcU%LXD~x;Blnrm`&D7kAddmofxb7MYH<}mV_bDX*a4XM8`}H;XS7=O(;vbwM`CC20Uj2EiYHmHz}QnP@0TQ-LV`R{qtF;prWaxe54Vma3$&SuU?o5}gJid*9gEDwgH+X$A_#u?lHlNjh@3;T^ZP>XxO`If_#?c#HMt!=U!5ou6@%QVn?Otyo9-}W;gY#(JW>(_HxEAyZU)uzJOgXRAWrK(E_aXrD;~zig3f-!WIa3+L)uy=_&Az5u<t46sMgcLv)|Kd7dy#s6i|%ARf>Yh_*sT!E#~?d1tWdN`m}jvhFf#x(J%6K(<#uJWSiu^GKh%I0=tq2XEzv%%*jA-Q}QGU-W3tDA^~bXQ}eanQVGaL{ghwDbTic-_Jmcz-?R<R34eZ<8#L7oCZxKx*5e#1PA87%6`-~SD8vgFX!<b+%xnQO%%}@s*Zi4}s6R61q1VjYw7=48ZhAu>%^mU&xtkjYR6yQs5;1xf6i|}G78g0ZW&|ANC1N+J985i995(wiP@O&!lxT}?R}GD=0cAg54MWrd4TQlZJjOeDu<4zr`=vieBo(LItsxzE5Nlj>stlfX_1q3ob*J|nhS}<MGXoePxQEV9+s(ERw>S&w5qeiB&SZM)VQWblrahl%oo7hSoDh1B0+0=6X3mhLBs)9w!~Fl#QtC^xyPjjXeato6rHN<BAmGhJoFSL5?AHLqLl-k|gzkwEaA%`lh#e|xTtSr3T%!y4sDJ6XpQl`2BLQL>OvgkGHB6<hTCt8Ww3dU{3m7`5zaJ7y1v$hXlUR>%;_6umX4B*a1Wq76gtI{g?K@`Gu$nK5(Yky@dx}CM<$?geHO|)wIu)@pIm+v0dksLZweUT>n*y<eb$e2_v*eKd>!R5w&KvaG^T`rxRG4a2Q^hZS!%KnXtx!dXXJ2I3au(ac5&jtO;IBW>6+kurcG-J=o`OvfU1ksIX}H_$dGi+noO#!FhF-6je*eGN_LMF402ILTW7lT%a$g9z=*8?xMe`V~$sz~WJc^+wO;45#>_v=~F{tZ{Z;2o_N&qNNa!Kg=0vy4XhZz&F3)5kNNU(7+)e2P2I>J7hCkpwx-hRPMC8lY9svp7WaV7<dmKm&fSqAhna9-AX>>L{Od9^r8YMW5!HfGWv2&TH~M=s2m@;9ylfpQB=r>Pe8C*lI@G`N3KPKG>R2&!|&efxTCBM)cAvf=Na^Z)-eq<eEV>GvHoqYJ*>9_JBBaMp0+rt~fuKz#gr+<$iAv7^W>jYG+PC+Zt$Ouf@b`=h58zX!KQun|tv-&^^_aa$LvU&bm=ImG$#GiM>WPwuWfc)CymDB5K%L&#@mx7nc=Ft|8+SjdKHs>UP*%)33JbJG(W`0W+510(Nk7HIv4HPuBNTAQE0GcNHF5?K?>accV3HW%KQ)VDDidC$x?QQzSrL*bA#p9$YntZBEIndg4T!GQ&!3dP+2b(!s48)cg=uf0fh;zI&o2CO=F8S8Aztj?~m^Yy$NZD?m)My4$wG%U<wWuj}C3<=fXAO6pX&@G`!0R`tr2z;_hQP@30LJf|HZQargc_cQ?Y&8#B5+FBiYTm>wRdV>;UGdNtfEcHGX}lWPtKv%IX_Cn%yrQ6@+{-+83mPvf(4~CBs7#jQXl82^5WOJur2Tm17Q}WN8-GEHilqa(3|=;{Owe4r7-VPy&&escA2eA<lWhc>j3R21i=nip;0oHj`3TNV<kj7KBC;noBLMu>$2pB`%q>5O-9m>FD`}OK!FLsEcr?<-y)=91LjH>R7@?o}Y0xm!-==NVK<z*4OCwN$H<I6#9#9OD+AreMN3OCPz(p60D=Yclz$;A5p<dTCS|1Io3t+n?GivQcGfq3x6aOchFT8$gbgYx=?qg;*bnd#w;ngb!MaU5;!GBQx)dUUK#Bf>y{_gNgG#U7d9Df#CRja>_8z#eDR`Ns&86KH^$}YFUARy5gd=PtE*_lTsmW+!`6DLVGUhTBxw=v8nB}oIW%qWZM1-I7-{9%OS3)D<D6w_S~!PhWQzNk$24T}epzfyOt*iaPFPd2xV1kCJb;F?H+#2vr6jsPPPHM|^?BAP=*&#E^fX>ijh=k46qA@4S1(Ucl~aolLSp1f;-2its=Lv4cXuG|qw$9v_2i%XhIla|^rmf3B8AS*B<I~Q0X1HN};(uXyDIr&&e=2y@~EHX_Np0TLbf@c~z)FwVs66KVmk)ad%w~*xlFojV3nhSTMXHtOWLv07=EY#+=q%YNCA$BpN`cR>f%y&ugndbX{YB5QD^2>`PE5iadX|~=9u<f&Foj*YGhN(r+#x3Ba#N(4997`Ic?Lwav%Siv348(z_cs88OwA<TjBplk9ZCZO@<P9-1UgRR|Q1^n_ldnAA2Gp;a9-jL}oFw>W2YOe48-%5sQo5b6wRJp;M4voJr0zv<VR=9}g-=uoJQ)S7V^tC^a4~oKK<LH{meI$+A|&rCYzC&xH|-qJwKz2XQO+53L=M9!sZ%fg+^2w6Cg~BA8E+-O#h|ofXmD7kSRng<2hu5IF{_%=inB{c<t5|=$?><bRm-cu0lvaXLEA&FN?Gd933N*$h3>1Ztoh_KWd6$3p}1JYQIUqqbkps;;T=#&u6=!xJKDWaBbXznD=iu$P32`q*{9|AS;)Om&M%7D=!Tr<K+?`4QnZ&kvmdd$-{iV#di64J!jJtxc8><-FI`tV-qK%&9Nb<x+Txn*;x_PQ5iFNa77W6+0_(VK^{o<C>JMn(nNWWxk5Pp2a(7Y*jAgoAl#Y#(tkjr2r<x3O(I{r6tF6j|HY}mtg(<#NiJk*kb)zUBTfAzcA(T^v)N`!0n?OuRa{j^-(%+`3`RmVmWmVI|B3?T7x_>*Or~|^V@M$iIK~hvDzZSO77hc4nIQV2!%Z&WUT<jVerzx_1W^F!+YQe24_X2wMB2zqc=8I^Xgay!3sj7MG-nIY~Tp_#*m1t9(GCTv{QrGY|C@k103&-?=3u(WdJ)>i68>KbALC?#JCaK&msz}A<@6o<_sW<<m`nur<+7=v0W4uG{u~<&Hcl23ey$rG1rkICRi2vZ0yIYbov~aX|Qhtbn!RTu!Cghjq<}JO}DfbT6-rSJZ>L*j|3=0ige*ijOM~%}Z+KIjSI%#Nz72w--Q+a8bMiq%**7sY0?a#4K4mMrP@^6wARu1}}N}wMnzDg5NEbP4VeK2&qHzt>RXna`D^sagnE=8q*$yWS%9rY9Uwb_%D@!V%kE&brJC8XmeR1ie>Hdx2!x*scPntc@#?UD~5#6eYqu&zN{Kn;YzIO`HzWD_!iPaKi{1-uTKPzO}(!EPfHoai8P6Te{HYkmYiqAy%+u94}`yBZ>R9-*?~BP(^+#0sztm~FYWiF3IP^8r8&-tJ)o=&2TkF@_A667BXj%yHJ9^zyhycBE*TE`0>DJS*$ge}tCwm(7t{m=}zTf_W<l-JYhmE$!@SqCJ|#2~Q2-eA}M$c_U~H#{>kFq>9<bk0kTSm#EF*Gp~LeZyV0+Iv@R*ZX0>v5TS#M(m3axJ^?UGIh%QQ74YleJoxk8;ccx>nUM4FHqx7ll6_uPVZ#)Lfm?s=0&K3npp`HMC(jqxIx5SqC@F(BlUc-Gj1x*Rkf{B~*~QxX7Z;M>%W3Gq_#0&fK^H%d6l<o&7L=lPkMCojm4Zt~8Rp4k+0J;&>v3j~n6#pbYp@I$Ox!I3_*&<*NkwUrcm8m}?Lv59VDc)2tDN+7!WN#h)%6C?)HC7M$=MkxN06n_Qp9Enq#u&eMP`aZ<IiOk1>UA<)FMe)s+wAm>sF%O)a`{`Dd$cLWkF;%|E3{r_#_nH17Yx<G~HO=D~Wbpk89n~Higa}!Txo(P%Vm>Em|IE`&?zfe#r_Mn*bH@xj$3=oj*my05Ngy7g4r~04)LmlDA|irpqR+f^>Zj?3SDEMey+~RY&sqV|A0Fwoi^U-kZ!(?pZHn43{p{D5sr<xiaZv459SO2Jde1t4G@sMbZZl1D=bK$2O^mdU<sa1XDJFzhjUGUZ4+04*X@TN*_|Z1MkQpm#vC8W!({3o1z&ypD1s;<0i-4$b1l?+>}&J7FV0#V-8dtrR@7UYYeLgi-IME9Ld={u+F}($v~=kDazcC(thyO`Tdus%fh1l5>eD2oi2jTH1#m3MDHFXG*9PR?9bob0UpLs|Ku2OzYS*RlX$~15{tdTNZ@_eO;HY7=Bc+;8kLB^xAPO}pvznJirYE<y5+X+k^B}Fn##RXp(D%AA>eu~yo1oVbfqtVGDBuiYB{NUo846J7cdB%HsHT+EJ0g}`V0fZRK`QgcjPZHp7&8;UrGnM*M;H{6m`^Yq5X6NH?2DCmG_(FMN;d2fB578P$85t0U{U+ShT$6w8cDLE<qAjFW}D<B_bG63t&1*h&ls?JgK>u#SCf@BA0+KSW`^nl(O4&nX4%(mRg4ORNE*Xt->y$@`p@r^A0q`zEKpqZg$Z;r)+cYh%&r&O;|yym&#ir^tr%sKPH5R83+E(<>-HehHN8d-6LzK;H2^<a&UxZTRf}(USiddn5B5vc{Ri|D~~c_{Vz|RjEf%Ay|F=mq@embR!!O7{@@KN9;GM4h5ZD&IGNUga;U)5^s&VEwp<1*e9|Ovxbe^6>O~-gDWszZjiV$EPi&~BdCe0W|F>Y9?CcBp5YFtk(*W2f5Xtqg>!Ns5KjVb{5AA)&r_)?3^95Um?&F8sm#qRI@f(+Cz)U3+TaT&%{mhTa_L-sUXt2Z6c6MqNG?Axbr<$E3kps|j{a~%4PtA6NUaJQ_wnvi0$EGvmw@I#rH}L|sm<TYb+ghdNj1wvA=V_Aj;y_5ss2j?D|0w~XSM4CO&o32`6*dR(=q05efyUZFe9L-}>}(Ic<b_L7cmk1bpUS#ch+8V(F0*i{O){PTvDHx6e^77bpc`<qP{i{s==-(^VZBrj_cLlyA$1V<qTW5`i&LSZSG?2X%OC)E26(wXQu0&yw!IO0dG_IZDM+i&4(;d*D|W^K2RkF925abnwEZ2@<HcR5(Ry9{t`9SonEt2Gt#YZyi0GY16M8)TTRmSWC^o5_dNfECEi^InfQT;J;MQRuA%AimjceHLGFwKB&rU~|X6Z!Qm=b<}B6c#cGfUKG-4Y%*5UsM}9*cfk?=|73oKx+(4gWZMag4!furn0N{KFxq4F6058+yERTOaf9QPK&>tN@W7z|DnX1QbATS0CH9@|}_P=ihNO8}I5JdNWW1(M!@m)_{I`#$OImHIxNVJp`S$ing*aiB`C_Y}mWX*t(WF^b+lWF<+i^*3oeK9&`lXU(7IEhMKnzq8IB|K|Rr%nR@MXrZ%13;c$+n=CRNiZ~POZa~02=020I>30bEx8SOvcMb?>(L?e$kFIaBF-szk*>vR?ZqalZqM+V8Jm$$2z*dbx<;6v@g4RZ7y>vXG>z8MyVQ!p%CC7D(Q3pa=0jEAyXj+KRU&&%F?2f)_ZLu{s&!3W}bYod{VsGghZ0p<!R5yG)PJiATDl+>4qp{)QoHvrVc-3KVqNX3P3#WPxSMOFn%Prq%Kh0|Ny95dT<Bzgi*alA)*-Wg+BTebA%5&>Em`}4bfZ_C*K)$CSyoJXiL_2&GcpKZc@J4ai30(RfLE0FaD>u*kApF3IM@N`?0R}JCFx!j8KJDIQx42Nf`?k%ku(Q3Xbilk=Pf76+#E8JYJlbSV%&`HC1U2DKFQ`SsY7+15^-7u5GJ<#X6<Ab4=VYEXCa>K)RP`GG=55LJhRP4DsJ2LA7mFsq(?fFRM2(9W?l?Y7~QWDS+nLscU;SQg&@dQngkJv;itF#3zkS(E!CPRLa6-b#<OaZV*lA#sDx63&!6;e<*ZmBPIwhc;sNh0?3l19G;1ohV?rWT~%i!CDnej~ramR45`WRCRqBuQ>`)8()?<`A0Kpqc$O_BT4OKnEi^OdT!bXbF@|D83v$!U2aoPB@Q9dk79!Q)A7(ynIMuE?8c_vDbEvZPaw&3Ze!fF)}viA<AOfbM#kt#zlZif7*Y>6muB4Xzo`s7BIKQ1X)b3OenSW+o)vfQ>x+VF|!4#=`0|B2~3oW$)F^9S<}h83W0bC;^KDMp!aHRw2}P+rc2_{R+Vd9`YQH}-fEPGop(%MF7aAz^g$5kmtS`{o)5bj2h^r9MG`?H*TBE^SoG`7N$IQ-FvE5*PqRWQD|AKHwhFly&Y-42_@dIAe6ynG3+Ur3%3yvg6(Q7O^Ti@94afbNCjv%;{{vfz$EZw7dckHj_g*GqhJFhsVr%Oh+)`O@@9FB?!!1UhnlJ;@OIfo|KFY*K0r8}|>|n*bDnUJ(9aB*Ege;B1{h$im#}d$4g<U*%7Wh^urNMnQ4fom28m$2#gnTD~&jqi_v*|@3C>GknDiqs~(rIkj6I98Q>v}h&oI!j>n@ki7W4km;&pI+)^BG485vUClt(ryfNSu~&ba6}yh_Uoy+E_z0_K?{J`(oxG#!p?q#f<ceq@{~(NU0K9$S|_o=`GI%tx5Mz5CMSJuDpdrNfyspijjE5|1ql`LD1`^#qRqW>eMT@lVh@f99)kW(Awk~wpjR42?a+Au#!Z8tpkbp(4<~PYwY02&bJ!t%11VvO5)YS^)HLISZ4BDao21=#0>e5bs_-b!WFwrP+!2!467Z5>tBbe2`kKvt`YbQ_BikdP9wFd28Z&PVdg*6kLk9H8SXT)5eBQ?U=tK~&ES)r-P{o+9>A(kOmbExZ-TUC<p;oQ1yie`e1p~g?2371QiA@+2BAf8g9KZLL@uK_Z+qc<rfJwq5~~2A3*}nbFfPMQ=vl?6E_5gM*bQO;(nHmze4hRz)XfUQfj194(P4?s32iE#$})$C1Jd%X#Y3?(lgw%pe@sAioC=odhiCX`yh)sRNe6kfP39dsN!jjOKLm|vz!IHzM?AK812+1j`teaot4ynfKKflB-&hl1Q!C8(apW)0-YShFy)8H%;NGZDz*|mI{k4fA%3WUjocTP$0!P|gmdq$14{g3B_O93$QrT%%CcjAq+)Nv1wdPZ2``Z4ZERkRLbPVv>VnLl){GC~a{Kn~3Zt|=};bn%~OOOUj9b^HBfS*@wpFaWELH4>wOS5{#y6@*yunX^D*~+PBjbVw&I+0*f@{!quTU+tWEsM(IkpGd$h_<!UJ21WAJ<4xuwe&~P;`S$UC<bSn<ZJzIN&{%=Y(Ua9lSrpGkxqEoe-)z2Fd&O69!V)9=h~v-t6tx84=6cGt2TeK@%-mo-tKm8=8RwG?X}GyRqLcpGp?6l2J-Rq9hx^NdDvFKskR)XXR)9=Y?Xh|OdjlffJNoGLjPe<d==a^8_NvFRL#n2_bU8RiM_YMqQjzBO+n)!7vuf2T7^zFP;yG;V&T}^kT40a8Rk8r&e)tQXe(4o65no?R!zYdA*`W$C)a>5W26_Np%Sw~SYH}jM0{RyJ4?Vm1LF_Q342t|<O~d#^u1z{sxdK}GlVg>fFVB;-Y&?8>B4>fXMn1<<VU~jT;D}c0R8ua1Ijnz4u+0v0;DZ?ob82<p7jmPn!#@d^$L=`syo<x9_aWIB2Xe?XGk3TvYUaii*E&z?L9&OP)8$>!fk&CMb0{n7dg9fZI_gBCI$&BUzU}6k5WtXWc?8ZaU-BCdOfMcVwPzf7cVGQN^BL%;*|2~W4_W(luAK6;#I4^slf$6fkDIzEwvTMv=Z`(>kq%eR-ds}`X7O%Y3P3y@?9U)wX0!rch#7jHK@J1vYGWy6iSQxktkq1@T&Z;l?~vzF*ps%`47=@QXFXH1Z>5}#~b$ma<V1c!b0WDV*wz}4dltAl86_;Q)AJdC#=6nr7)+;n1-mL$?cXZ*>y0UjPVk)Re}?B(tkmnA$s?n0_r0<U^wb)j6PFWd7Tfe@B7{wZ`>Xc(V?yum2+Ubl_;0ZeKNWiWV<;ZX4jGJf5n`4oC5SITCt;02eU<{a%Q$?q%XStzww#h!eee=;0(TGJ0B@@F{NZr$|Gh13L=XC{7E|l5S37+F;Vi)xzkxl`VZ(R9~}ao!CiGu#YeDY4D5o9sH0&87c<f_+v*n9p*>iD-%7q!jxgZi<tnc4L3~0<l*Mjgap)Z!-6PX2EWCh>``%(qJq6b*8%q0=WRqjKwi$F@aEU`aAH0hi&=tj>QGa?Vkaiv$8=@!_qL@NGYcP(tX9uM|mxqH3_<3OGpo|b)iv<gGQ0W9#jgsTQ1p0!1W*2*egofH-8IhzoMnxq-qFAYi_*lgSSXhn`P7Q&S^H$pvV=1RT)Y48I>jb?dWJ9+u^J(fS?<eux?nln}#L|<dXM^RXvkG6CE{TtYDg{N?vy$=}%9d`DrwVSF7?vkOzQ!m_Vf8aZzaIt@sl@Wheko8U%|Ry}r&2pMst7@@+HYV5XLJ)Zu(DtlQ^MO6Ay3R$bWI6tX-NC4K{TSEn)!<POnE4QaSWRlH(rD8c{U@CHIrYI;EpUo-B*3+=RKq7;klC)+c!<8ObK);naIWrjq{X-gJpMI)kr#W_%^K+_Any-Aqf`tqrJ9b!x9opDuAh&uf>x=Ui9bDfCsQAll;&;6>s1P*@Ky&xUN+1aP{@Z>v^PyzJY!AjOnxS7?efdc0$8csf_HA7aWzuU3<Xd^@h_>i*gnDmIG@pJUYI+5@}o^ah>cth%VsGa7U1zDK-lMHr%7rN$g^)vnGGlM8}h?>TuA?#L+oxfDI5mV7)Q^QVMiIp#aq6aK#!?a+MIF6c&!%WXwDUdqa`;r8!nOkr{i(LpFOWYS(9(!*Ire4%WkO8UvUzSf4qCRC3H!);=9G@nji;==~7PX`Q=3R!|b%&rDsRbq3{zAxl@B)f5T_X+T_ZxstD{pweNOFUWK80j#nBJ{P<!27m5lO7(RIUo_W|J~nv}5bBqnuKFPREoC9S>#+jM#PC%?BAkRP_$@dc*FmqOE!e1_PFCY{Mi>l0IWtr&$69+zeVRT1fvS|rILnu!oU8^-(YNAF^mXt=g>oUf&s)CM33pj-z@tY@W=x^R*IGiF2GnGnS`$9SkGGmR{iEX>Eiy)l--58N$(t&ETa{of@!o6-bcnX0v}2<M6N+>PoeJ;cTNpO=y#}|vHSXO2s(DWj)>EXEWvKjR`Hl)94bCRDD}HV~8(+fdcWZuiBU}o}0BE)DRK8MPUdPuc!ncZ1$JRzpK!v!#ydx5UtPp{~euCT>;4^&$7{<C>1;QAC^t_YdzThSCF?MKaqdY23TsTZ5YagcZ<hBh4E>#q^i|Fe{d!d1;ZEwuF*b@Z21C#@Cn5Nj~kjS84;`(~YWd@eUtX90#==%Sz2GZAr*27%VYv#^eAA9)fE}}TiFWQ+R{3-pqKGoy=@=XN!zeI$N2LrE3K%-^Pg=lP;iwp$r{ouM9#7IgQTk**UJ!n02amVlv4J=DUGX?V#P+=)F`}i}@3}U{Sv>y5~Do;+QufqrS9-2Ku)bbMd6`Xwo{VuBZt%q-$yV?6*$o%ihN^6mNTQ-XB^I8Mnx=$jf=1b!ba7D<|d#{n{u;Q>HSAa~f{$w%zIyTj}_suAI*NkS}xX3xB*!UMjZ(Wb`8#lJ^_){GmFxBEP&~+AeHiwRP$BJ$0qR=%n$_?0LO^x>O@n7b)9BcdLopDmWZpR#avlx}xZ^uwg_J&qR7(rE}Yc<6x@^j~}OouqYzKTUch&1qD-$(@H6#>XONsrg@kWm+E&b?fLIV3Kn?7?@{tj=Uyfl5pEc&UBb+a2W<Hf}`ctQVr+UQ3fJHQ9acTCLjYBw$HPEo)!KYVd#z$nxg$JxHq0e+^u$b*)n%WU8;D1UWG`syU6r7QTIXYU>k=t1G_UdU(7(G3(On1}yYtVgI-%QcCMG0#WAd`uyWV4k-sk2*f06!l?j=j+FUB<hhsqg^qLdG?D`b`n<GhF$sJN1|vVc1XJH*TVy6%LQi?)3)+V2QG(84Z=%3YF|Z}Af_k5^bV5Sx0dasbEh6c%7DQQ2&nbf|X2~(&@P!N&d)GCEbLf3kPE-jPF#y781*@4sC}0D>V<VbRxTU9`&Fa9W`1uuc8%wZSi(?uHilxdvnR_Iw5*BUjFwxq*pH=R(|C%T|3N9K0qlc>rJb>b`Q`d*ORARuS>aNi7;Mghp9~nmSR*%wkvNA<KmB*fV_mP&&^L~(0S7jG%ClqZazK3q3BKx#l{J&QI-tjH+_F}xVTL2jok8($c*AP0Of8L{{5NQHd0|6HHU-j`%Gy^0$>w#z7T}<n#kJqWvi3=YvBuy=VLQKtLJwb50Wrko<zP4bGK_EoC<h{+#eKm`=Kb+0B4LB)WwKoo)G@mG_vk)GG2NOM#Z9Lh+y&pYCn%H9qh0JLZvxG+4JbXx(>BG!mGkl+0(QY*s2@{Vt%;B6acd2uV;t<8tKr+jtlYQ24mH=FsM6b-H9I)naBtuRzN1N$A*ENV2yCVttysD#Tb<Sraz508GK40$Hn-X2ox~;IX!QhKmPLLo>eCFU{@UD`=f%tqQq*yHvURLYFCbt0Ey<Wu@i6$Yu+p*6fo7?yi&qX2TG@s$^*{=x9l^trlU4mNz`RZq~n45g~d=_{4o1Z(cb|?`dhDWAWHRozwLzyh?y&R8?h=pZoH0{-feDu)VNv>WMS&)v3spbu(Un~tUjM;l6?<=Az9e_p!j77eU>SjiW)bq=xRbL>%R}~jb5<VBEM#*ELtw3fygqM<tC_F+32proj&IT<Z4>ku;qQGoFLo}bdF?`7!5upQD<k0LYW=NFB1Gdn>WwTU>cf~`MKA7cH6VoO-LYC{S0_AW+vZw%e&twx3+mk~i_&mN1b^!=gUZ(yXoeEUF?-C<C7!R92$qKm(2*>edBv4U&=}NKUOLRZ`e8kkHJn2ywcwMP*N6t_$-87Q$8fl@gs63X!uGS8_${3PaPOf%8l`CG_X7wZJ6XY+119|RWi&Q_s!8#$B!_%6&J&?asH7&ADzMf3jeq?=Oq>+szV258s`mx`j|JECsKw4p%R+(a1r363rkSP>)j9QpYHwN5nAF2(*qM%YS$Xel6D>Nce!&sD0$@&&$Dey2q8a1Q8y{GB#X+Bze7Ead17$4UuSV_ID>Cj6Xqb-u-Q60=-RJJvRNzqy9w&uB^0wocK^}}E&PkZ$mBs4m>44Cp#J}`#ejSc+SSziu#NH1VPO}PN=@1GA$nSAImjH?o)pdzpL<I-mlmaD^133bP6edZ=UMt(_Xx+<rNAB0~IaR_Ya2SO|`+Wk39ku~5OD#Eh}C;Xes6h_Y~PuLltOzQxVYRK`V$F@!0+-j}8XYlH>lXbSSrwL{m<6N#(#TXI)S&NzhzS)v`Lzr!7!|_Rt{a{vbehj{s)Y-%Hi^SJc`!yembl!O|tpNvjnlL(;Q`4Ki#O?gb;^Tzg9UbO_aCCN8IKRviX<6kA`;q?J#*uZz3Z@pBQp^v}k=9*Q!%~|o51<)?SJM-IuhLIMSFJ@-VA{6`9c|V1#xr^>qSx@8o7j?%cH|=!<ZpPw&}LQI@vhcll*-wrGtb0Ilm}6p6ro`uUZ*;=W<_&!9cz_CCGcV0WBz%mM>z_Tz<lD{^IaS_o5$y~OXG|jR<lSyQyy`;g|C?bVFhx$Ac&<v{>GP`9wpG>X{a2fj6@pWkqTtViusm)Lz;_(-ERIcf(dAp`?(H|n+-)!$D`EFKu-dJj2}6Pz#5Hi0?1jOXG1~P9cdCQ#(s}5J0&ZEpwB7SgUzbWN#oLseTth+z0gwp^*tLR0od#GXbkIRemVRUSPu-7!MCx0EVl#-d!1&R|9O35tmExC1So-@mYa~ynTR4`<;+Ni``5c3bW`dXyhfm5W3IcDm(tTDT;AE~&Pi)HdOg^5{@`t!PM5P*^y-F4j@4ZO^7de!0whIW5%0Fw)7@P>y?GKi`SNYtK!e97>IG|qF@afB(hO<`uv`RN*%4754@wbC8Tr;oKN+P*Qq}7}(&$wMcTPWeKv&)Z-T%Mh;Vn3`10CfVlfKJ?MYM?STo|9rj<56?`1&k9!47iw3n)c{7U%*m!&>>dBDbWZm$V42s}X8~CNvXgAcT()j#XAW8SmF&^W`t8VxT_>H7j!Ymt-pjuMxSYhIWVTIj1-<kIOW|K9OVyOdGnYuhWn;@x-&M?br#8vPo!n%tY)yL92wh;ZOu3z`my-q}@gS913Yj&$_4PMgmb)iqNtWB0ee?-a>ETUP&f8jz<T?QeXU=Z^2jV0Rq<uU8cXAVI<Y7*UH4Kj?&W0I##C9giWNf>(4DmJ#(r;5iVuV^1@1N5{*1>8NbpNiY-YvBf@BJ=*aG!8<L95ZIXDc3SRrH%kDYy%o0jeby>oh$8*=KUqzUU?JkZ$qH@QQ@eLRb5aj(JbQ|kb&wPTSd9%7AtY2DjBd9C!o>aQg;T4*&hYP4TXo>Ywl}i%iDaICi+q>3Nv?{f3j7-5%IRH~>T=ya?=HJ@Vu&V5O7?HviV}@S9Ilwg7%r;OTBD?1nXgBcbv}x_U>XSCFS|98;pBqu1r*g0x6h<#W;?DMo_Y)%hYG`4!P>;hnWFK_2BoGf_LT9kZJ2y#9yV5Y8)4ir)g7{UaEqD&~6+HLI%1lO*z;nBQQ?eXsZ2itn2<*>XPn7krXE*}9aY>)Pa}Y{>6`|MZKX5gGNn_w@ciubwpSp8?Un>?izZna;4_s4tr_`Opd|Cg&yq8SAeoOwr#G)bP3%ZvL-$7A^2iKQTX0G*01CX|17_J%AsHo)GD3go$-dxsmDG;dJrEcs$IaHnt0l(YwCI`Ro(&(b^9=4+nFw5_fxa;x=4QIE;&VSODHZ`l-URoZ?&Fn;q*@<DCfO6?EsHwGglvb&mUJA@ny_%)2ZqfZnSmz^hXQ$2u0BOu%J-)P-!Tjs+%7AX03}zoSw~EYNoB~)i47zK=kHM&_y4McI-GKPII@SLOCEL)4YSoW%$YJdK24@uapiktpMq(hD>VtUa9M6#mFrzQf&9xp@<fW9U1AA}eVMexgi!)k*>~})21(XaHvPG?n9*6_<Um^lD;iKS2Xk28AYKl!9#DLf*`iDd3apjEJlgPVrR2>YlofGV1^q7IIY(*)JT+a3k7_sLjAT=Pdl+;MiT9+d=*gX<St{@hyQZnNJR%*Y8NCGihSo#)Vcs|3WXk&iD;)|gX4l+_WtM0`6y%!#Wd!{}R>86nsu{+Z@AKw>zl@K80XPmV+Ug9z2zyvY#{{*fQ#1}Br7+Vi)W0Ele!PNx7({asO4$vNj@071d%|&kStg7xIZBbqfGI&h^K_255JA1_hcf*y*jRH}#TQj;-C=@#4hl!Cf7G>cR>8|So6d(kLZR>a^siNWreXJmQ{Wos&VnyaK`x`>sF<QQKS)&Y^&>}bLE%;<dmWF1rVX*l^f0OreRV$KM(ewS<$``L+bf`Znbd!ZE%HiEW4z~@67D723!4ov_m{lV(99j_Ob#1{r<lUw%5ze^Vu66$7VOyd>{x<FuvP5pm-r{St3{xtMaU?(p<RM>R!V+e`ft4@-u$+gUbcX&pHEe>#Sb`yJ@bfvwUZXzDZjliAgaI^3H5yD|&I#8;(TA;Jh*cOM;M@m^k%4eC3=2@^@mA-YmndWctofsDS{TWA*)V4l5&9dA(;z(uMLz1)8CTRmRJWu-Q+k6~rp2GWUTD=XRZmYGF0d6qz%?PBnVtkL(6tQ%D1OgOEk6H%mV0GmE)KzZ#T1_I6RXzI(A*mDp=eaXM-gxfW=jMHf@x6#a#2%&rbA#?r7F5JO2K4eDH)+kF>FDVsU9u{he9}RXiL0!8TZ`ZkkpY7JA(-0iT-}V8R3V_N;>L#1bp4l@{O@B8A<UB0CidGUp0J_4YoxnQT6|jLEvC2${L6kkoFYXEH{NzeIbXtj_t~IbyFpnhduWswS2;0Mpkcl0U%Ryt^zZ`uF)AT0fCeRrU7kN7=$tOIin;pl&w1-#7wz~O3d9|R2EM~(L5CRnO|sVEywd);#v8x^1O=jJ<7^GVG~j6Fcu~TX$`UI15On!L|iWC1oP2YyI#N+^8QL_Y|=AR)$UO6dtuKdKDX$7jZS#zKOTW}MVU<(x#wd?{<=ME4tY{w#C$6>(+65JpRiP-<u9aO)XWipQ~GzhN>Hk)tWHm@ZdyoEh8K0mcy6jJ2UGlEDb+yh#u$fdZ`^HqJgkbAY`SeKY&BMZy+w@BMpzEB3eA>fx3-f@=p|}Nys%fj!H4^IeaY>t@JJ4oM|D5ws4@a2A&P^cW6v>I7({h@&Zoyv?x&q{4y+)kg<P_raXVgT>@Gz2hE5By2Mq8rWoJTp7dofiz&kSYqFBsoE79z4B~e<qBr5Dw(c^&2lm|F&+81(mzqO=yGJWczWY(m`rT3C16f}s!H^6?ZfO?Sb2k)hUJgQ+hbig)F-L>pSgx%z~C5Y-@Ix;`>IwCtT9!F0=unX}C55stJlSI<aZe6;4!-W5$l|~PJ?y)rTC<u@J`+<fS-)S2|o@V%>Jq3M-CA~wXwF!%+!^bhnTD}zQwM)OAKA#rhQ8u^Hor2VqO(<3NL4~o~L;h<9Rz2^nipUZS(jDv4cgzge;o#5AMIZD-#$7PAYT5eVb`Am;r&<kYl}B@(-r~SZN+l7@9?v+m1);*Z0t9upq+PD4%vqh$pFKrVbOdM`Yn(<K+E&9VPV4ket;-7ks&r!&)ZVA=_(m@|WG9{$o7e_KXw_ZjJP^LiS|NuP!@bdd4owr6s+^}Dka&jlcO<nLP=Z0Qy~_CBz@{tBJEL8iY#$^@7ZUP9J`ahio@V?PHE#jEZs#7&$%8cViGc)z<5R{I0=1+{{vfvm|H3R)x>-fu8e7X{fAO&;;oaIL#dD)yKJ-6!RfUgY2(?xO<0=uLj&l-oPXcY9<2}XHkXYdec=f<!shlQ0e_cM}4}2#$UY<uFr$h>xG>&CsB1u%RnVZZhL?Rw7Dqh4LMDn^OpRmrmD`@N*<GLsQiqYBQ;LR}q=nD7I@mY=(y~{mF)-?@|8yg)wF8`A9l_rS;0#5spZ`pIM)S>rX=0bc5Gp?nj_qB#qJ+%Jmy|JCs)~t=T1?e1)Pe9ArYqiuE`ztL(^;3Q0Qi^p=(R{hA86CVPN|-BA9and^;+pySjJXwStfkD~NC;g#GVv&z)(lj9XPv}jT#47b;S{513Zafwt~P8x2}Bp@^K9gwh`EvDV9*jj<-IgY=faJYB9$BE#%7}afFTd^R~^h6Y|iBb+k`o7I3jG{5S~`nN-d+M{|51kO&;Aa<`9tJdKQg?j4Di{K&_G61Qypg7C#><Ut1EVg?#6vk$%;?eeJfls>`|E;gHyUhgh;zEN26b04wF}D6_u}tD|~zCS&90TDsu`8Y0<7j^?}`>QqUxNS^&w+fBWuDF_MD-ekI(W!$F`MKTOPStwkQ>)6#Cej$AbN{z!jpNek8R69?X36Btb9)Y-AF=sRH?~aaEzdCcQ3c-M1UWqI7ko&v@RihVzS>>@(iry8kvvf*1EHObW3$KwTr?`asUq^AIiASH^He)r~BvWfH!-Csx7!J7cs>~~)0hG4u=I51Ie+u09D{i~2^cRv<5o!fMDY=*pHsLr{RSFBVeLd9V@Rw7n40mH&sVR6}{tf8GK!C#sy4s2oFCYB|zqPsIc{1em(OFP!S8ANOX+HFduAjSvumXkJiZc<P`83w(cp^i(phG{6dzgC_g50vJX;v=hePodiEOW`QYIZW)D%G)?X3|$GsoFh|4#8LfKcFoSmeCKVc`IEBAZvXqA9O@LFU#mA+?N{MmujpL#kGneI&s^BmAmvJj(2sA4LEv*d_4|qFGdMO9KO$MD&1u~4;shdAb4WG$CReoT=+Pfwih2Xc-SGl-0&?Yoy@DqY>PCRmpE_Ndj;scMm9>#b+}C-YY8H&c-Sdn?<_gWZl8_DMzDs{-J~y<$_g;<M*X9;{{+BqoAeF8Dg;n;I4*9&Ql>KQe5$WxK88oGD3KYy!_U$<t*X3DH7>__#svJefVK$ljv7sjT63ob$ln8w-U9zFR!egAls0;)FjfLst|fg(CNu+QtcC?h!mV;db+?8j&SPaD{tYDvYffc2iL~mKhT?UQ!aIsEG)t#*or9)BH5S+(<Pa<jKOD}i5gomf2I5Ll;kSh;S(yXSIsq<xmH<ooBQ*uGuPiA^@v=3&3p>By?}$My1@gkhhix(;RwCdBPXV`j6t6k=i93th!av4Fc&SOfxg(E!40+o=p6Plcnr6`Tu}Ewx=CR|KLGU1C;R|w6o<v9?w(xy3eQT<MA1oz2U458cApTVbdpn}=3h+lvrIO(deoNi%ugBnomX^gj%R0@nBUE9&g6!!fA(qbQU?!v?j+dE)nW&mDay9}To6YlgC&v+s_%IFq@wQt-aJ!C}7Muk_YzfkPWh@zC`jkHWuZ<ShI&e=UmA@wX{3p>W%mwSzv)-TvOU}@knL{C@T+97gxlXvH<MC5bI4*06Xyu;EFop7dwxynx+F=D92=bEuKhCZ}>?-OF1i8<qykPxX(c2#j$^}KNW{5m#a+h+Y+$QY%<t*0vv&f8nze^JSXb;Gp!$gaq0v_rOd)e#Cig<o5HWiT`bo&{h;Kww2HElvCFSi>avz%)An2xTB1_q`a^dQt5WLbin&9@gSd6bl60oa9cmU4|hexj(!L|v*xS1>s;?e9bu_-UW262Mi2l$=5MV9iA?T)=Ei5o?C!Qkw-)Tl&z^1g4k@zL1J-<dVdeIIDl8-<E|hqkd2ySVL_OZ|H!d?sWkv9DD&d)txSM^#(vJ052(CD~~QcvcOVQ3zF)nm*cEP!!2`@1SYq>TR*3tAOTH)q-u4)83P#hQ~A|9H3C(LkE!^%w60Y<Da?h{Dm)qY*KZ~fF%#=%0<i^8;+1b-#}NoN1YgmU<Gzc*NB}v8=X0O*jy92<aPW%iDDzS&B$*&M)Fijx=O!X8$!e~Nl5mL^P13fV81O+RDe<M_X}|2XlI_bzTM?2{qLx939><C|Df#xtUKdx;S^pFx?b1>NG_V2cr(hg3K#kJ@Gvg=?!|?VBLMRLL1DzuNi0LQw75g*(v|jhJY4~u-BvVQ$MSdxB6EW0vbmPtiy8*fZtpSyH*&dUP2{M2Rc)>yk8|I(nwA@Lmw;}>Ku1g}p7Rk$JVh~`Au_%MK<b8U&CqW_|>Hvs@(4UpFx>O3<Wavdb>ayA3B|}|gba-_((Pe`gvB_AS47|w5)qx3RB2X>6o7YsXjpk-~nLnEg7c1ICnsjLthm_L5%+&DUU?++?n@uZTi@w*WcoOkjG8ZAh_AlZ~ALF6*AavhCYeBA$@_)=Z5-)jSjxLk?ue3f_lEiMI>SSQX!yuB~*;qD%6ry)fbMd@;=QB|%#hDKlwMYa+wCNzGv-+SwgyEn$z{ViLT18Y5wF-sl-)(&(j~{c1@)UR31!ltl22OPV*V#uHn6)d*3HJ)@*sF{;UcL}TRhGMxO8VX{Bjlk3C9FbKp!$hD@=B|?e$<5fIQQgEb)MMfTFGD)j|!w&Rxncx@m2qpt=fRVm5q0C7^GmLYqIfVMyy6O(}+#=?9bN2to*U1{~nrvKK>(@*>WpuYMG^{YtP?Hc5l0_)#ZD-$@GJBAx?&pxnup3vUa<4&XYSTw{*4?f(4wtK9cPv1m5n=*RN%E>wD-S?zw#Wx}`U}4iJ8DpbIDBaKVW#Ab8>6g=eehgtUn(>1<bGU8Y;==-yI`=ce0eTT*xobtvGXpqIw2BkkZfr<u<w5>K-1<2JVZA-B6|Xd0NmN}$xuJulwn$!7XO08snQ0Z`CCO{jMxq6^cBI?zO^r4**4%U6U$N<DV`MgL(a3=CHc41R4(ad%PQ(IuiD&7+lnm$CA)qfpST;e$H)JFmH2DHOPuDwh*djug*E*{LO*WNBRzATl;sHA1sC9Br0eXs{n;cW>EZvzxdv7EsbSk|@e3H(*5u;~3(FzHW&Un}bNU2$u+~5E<GIT9AePn*ug8VK$IIQy*)qtEAc}l=Tg@dP`H(P45l^0kzIVf`EvFw|P5?!Ng#M2ohK=SWu}RR#f(a-!ot2)mBiAU#I8HH2haX+e-WrjWLxQyGBI0vSPX1P9pFB5;taQ%VgJ$F{j9>jBi&{o<vJHi)*913~GYFz^>`rkDF-)W<te6vAE_|t5hnS>TzH|$Sc#nvx9-j$>0O9lL{HADb(~eyKL;(_nT^eKSR#Sl4`#sxuzqH^rU{)>K=9YPAffyeX^lK1Z;G<A!1WVXOj?vTzDUh5Ti|E?>e=;tIemE+RWS<<=Oi;RXS%bw>xEA*42Nu4i7NS2VMHB{6mYMB0#!p3&@o*>!(>J`t%Gt`9Qbp&ycb3fk|x6Z9ER=J68EncBnPn$yYghm{I%T-^TJ$uKy(}{3w>tWBw@W%bOYu6A*Z7W}XFRPf5r8s*`JtVrgfF4t29~l-INKNp5Y2*{H_XjXkr6w#P0?Ab2llg;lLW;q;z)d~2C*FTvSUl^M}=bg0%~sAH+Y$h5SnJ*H-RI+H4sH3(~Jz5?6ns4SX>3{P@pJK1xlT7YkE|8Y%k`5IFexRwFvk9M}BW6y88#+JS7jVR4)7-o&eGda||FEVK0HnXP8A~ZPN#wmyZfvg1rMai)Y_-CQ~Vo-wKP0~<L++&@~balhnYf*h~tnAXB68>?<bz&%-i#|=S>CpvctPIjktIdYa3zX<bMpeKJ6Ed0$NF#cijZkCO{6La9^bGoE_R^hsF@!^HmipN8J6nc~9d`K;hoLA!0|&^fVLD1N&s24LG!ye|^OU-PTyWM!aV|gt)2_rXeT-RJZ>Hoj$5ujpn=UJR&C*8DxtF!MSCy0})wRA0L7;rhTbf+)rFZYx{9k*`-^$A(x#hZ)q}Q<~ASjtGv96K^*ygLigMpMiKc;P)bbK=7*3Y%MRvojCCMXDFc;4&n=9Pv`yDg4iD@|E9+o@yQFjW#^@I>XsWNQ;BcN}PuWJt>o9+1NuZ$=i%qii>KM<ls*ldsgC3!Rl?sTKv%`Oi;FO;?xb#_THJnr?Tql8pVbfPhMY#0iBIf+kc5goU6A&_W|D)<qLc0fYw%Ff4mOnkW=bvS?Gar0eHgc}mOsB;k|9o}1jJbcr$*@XG!)C2M9OsjFMjuTXR)r#mS{d7Y)#WQ-x)rdOs+uHq;z<h{q<d_xqal&h1&G&jlW%+fKXC{vF~MpTAwRemO+A(te_aFN+s*G$uaA>y;yN|u_(T%Rba6rgx0oT7q4IdrWYna44s8mh*DA(3Q0CKwnvkR!t~QAO0@5}-wq2PL9DpQmXwf%=qlA}3JtdNdcv(U2qJ5P(?_5N16%fikNDsm002P)Z>ZKs+y}mB?a4#G?vEEJB<&Bd-RN6s$D0Eq%5@0rOA*7!VSVBodKGrl?7%yboFx!Mf+$Y1jmdqw=wgUy~mRD=a``w+}C~zPmlf2Awl8xffzJb-8RAuG1lp!G^u44nuc%h|?PBrXu>0i&>=#N=uu;Hii=BGp4AHHDErL6!JI1fNE)ham{!6zJINQ8Tw6hW)u5*66JA`=94~15=7(pyQL-Vrf$BttN%mx3uo+kb`pAAb%P=<c)Za!tOdt?-aWJPlLJWephc97KD+AU^h(tlLCSy@1Y6K$jYQVgdr0$iHc1l;;>U4w!u2!+F915?oNQ0L7m<$ly2~{^{bGYEtFo)pwIiv3ACzO6i({SlgMNMjC~#d@){u~+?<NofdR$pGxv@vm0$uig2~<Mxc?S#)xKB*7uN${l5G3zAdw>nf?8BGbLIFpk-wpF#GYz7$+@k!ai*ApXS^^%Fb<55oc=~GZpd1s4p3z7qQV-4h5GiO-i;mvl=Mp#t;@<C{>_}NgNSr^4CF7yDqf>uJBb3Zg*<hecN)IYm?*CGyLzryoJY89#FHNOI?(5lS4{a*hwm%36Hz0rLEpim;X@~{9mHZ5e2JH`?XcPLx4$48Wd+S)6GkT3-{m;6UVBy<OEZ!e7HOZe?V4X}n8l67xkUh7W8FaIk8Xzu=TjZ|~6n1vv0J?MiaW{>*3^Kmm3>zi-#>0&z1-oP7$s^H-qFWh0K=lDSx~&JkbR+&h!c3-UK78T<*@xJ>e|%~!6yi{Dw&nvCFL`w0`w|&HpLPofmHT@$YTxd9dU(sW(95u7eM`jQS_Bjs18qHg6vso>nn?h!e_8{Rn5|MZ0zHvDx(ketSL{Iefcap`Cl)6S6kHYXIEC$Kmx{zbpInbh4^~yGVxU2nJmQFbt^Nu#w!%)Bs(i2POBlBWrou@<@o3#JF29vEv>s|}kG-1%<2eE&kaq%f%dwk~)fEK&15^-FD|v055}V@!CDrd-FhpmzjCUv%HR54Gx^VI4Gq*SuB?U~ka-Zm*q^7IVxoaptL@<BHT#fkV>Y~>@oY4)@l(dFka0`J{^3LjOxPvCxh|*i3P!rf~U=>S|lQb=i%?W8NrJDQqtoz##!bVH*pn7TYSb9#sq$b5Y!`_corim~6^MdeKAt3(9dp1a5H=LRrvUO~}-Z3zuY3Id~iS`y)E6YzQQvVq;`^_LY%lcKd0uTAX1p#!VL_sc?ZTJ&*=hdpz=*lw@=F_&kWskWMM)sxTh=iIsDPSo)F<A-z^tg_4;PJoxW1mk09_QvV9tL<le|`iCL~z%1bm`hLvorjnoTRJm@mj2Y8H4(PSt<!#@umh~L6u#r?(M1cqHBvfMyP8LaK|-4KLKjrqABIOdwM9{1?PXBoy?Z=f5r~%OmU8cJrFeiygL|DbzEoZbjrOmJ~_OI>IEB~z7E7t@}K>EG*b9c5Q-#1e&;+G3CLCLLd%RFy4h%z7{-0l8<&+{dXp94;+F3uDUZ}W0U1aTRDNk;zIeSM%n+^Go$#c(<fu{rs7a!KRs!6DYa6dd;L_hrEd~E6IFr-;*zCfPhP}PKPD|SpW@n3Mj<))(XP#V|@qdK*8RGB7)%F3z7-m#FDI#|jKJzCEEwJ_r=L#tDDIdUE4p*lw*TXX$tX<2RbBTGR{y*aoK3kw(&VwWY{U4=vvsF%;5aFz_@1^U6wp4#}yu_iMxN#YDcUs0|pv`NliHsKD?e0@U(5!q35m}a2!HAB{JFV@l;!5WkDDD7STpki9-scnK^2m7=@07#Tx)bRxWW<_pMMn|pgy9Ce_IS%#{M(rp#$$}2N9GHVatCva_$on3vc=#Fpe%UufIb-XNHwdRCHCAh|7;kh-r4-jDc50eB^UULh`pe@tw$>Pi=J<;Af45#B42^hd9GH~u%@7gBFI^>_DC^*E(`gna-@Vhhvg^x7j<}(cQMS|ppYDvDy<0|YUfBOSauG}H{=AziZJ%gG~HlrU6?_`q=pk&qFKXZd6g_@3zuhn!#_Ebea~Q6f@UP$DY;&sPe&2BnU?^;I<XPgE40os7UK=vqZ?vtG!X`f%TtO+YdutAwL#4uV~SB=n!d31TllE~Ic$i=Yf9HFMU{~$MVJX}1RCTzBJPah21fTli`o{xu^OmJa;*#pVXxQNxZy1hu7elZV@&79&WManTzB}oYm9FIrUB+yGephNIc5zq#*^NRW3(9_qg$M?bS<IZm5Y)Nl`FF$|2y{H(O&KNSq7)}iDEE6=mz^4iCf)SjdbT!+Yq2SI|@j(i14AjOm|GVL5l9VX%;4Sb)WBr@q|j07#hh&MouY5pJK(ybEfd6sDpdh$rggWl23muYbFLDBM?E3(N79ChZH505HL>4LQN|*a|1=?Um{cVrsm98V%?h$GuEj=rO@8tE2wfUy}eY_j_GDH9kggY=SKn4n+I3(XM*x^y+Ipo6By?k@|5ZQixlT8;G%Uv6<Cmmnwk#mM>m9y2iTXM*gbT$DwwIeg2Ge|&{h%2e6kz*nYFfyusdz~;}B2|Z5qWrta9LnEvNe{a$w~6PC*y7I8nG6i$7M!WdNjoH(QGJec*v~a4aS;R-b7n40^o!@Mv@3uT*W;8#YP$BhrdC8;gYOfkkqOT)$IM?FVC>Ej2CL&s#Y;>W}UTxjq3tmQ!U|lnBR4KI}`<HgQswFhA(Z3(;2b*<$MHKJr}})f;=`-3SVrgk_M}N0oC7`4UPT1HUAR=wweyZY1fLMk$o*ehQa3NS_Ocu8WRe3Q$Oi41KW?n^R%{<~K#7NMCbM85?B{IGb%SJkY~J0$e3yNT3+mmB5}Lz?G1%+Ih}~U}cZ*4n3yyYHJ`7Bp?{LQVF7GTv-BGkyc1r6XO~?UNAT6a7?ur8SeYj4VPn5fR2dKhtK6ldM#P@?#CVqW8j|}u;%5ZO6hIQIE*-i6-VH&@}%?g2F5Xi!{N*-%HxoJ<K`YYDfAHBpPPYKZ+ha8wDXWi8Do~t*R~dJHxUSwx_3vsmBUE3>0GE*&*T$kPjh5;k?j;hTEhR6JC<cMrLxNy3d#DGmb7U~IQ$nnqVm}l_^*}=7!&;TP=<w@M@A!gpPAAWMX?-`^}OK5WVxcIiBm_^&wIE<pCj|ZzalyQOeeuz=LD?oUL7J)&WMO?IXOfx@z$L%iJi4^{4+N3Ev6(<p+K7zBGC8!H(U$zJJl*Qo^Q~XwG*YcE62hEXoHH1c`FNm&I?z4h&jPxhb`@J&NqaT$+qGUp5fv!_j;h4*r%i>;O>REx-RH-?F;ax^@9fEyM-)1x$0_>IXYxFlQdoAs;y)+x#NiA$v?)xJ$Y<<@?cDW%gXZ{0n7`4CvDyFq%FB<ibY{Z1AU)FMS!k7tdeIJft!DvGJqIQe`=o)gJyDRJNs1XrSj9_sEuFM(TULJ0HmcB_%A`5D_`~Gdy4&z$Df~)RH3Kua?W7=e+e)-C=Q&Qp8g-qsldF+hJiTYg&E<e$<$xDI5Hit=QH~i1VKVIBX&Vlv1Yo}=&Y)}bH%NJFqduCzk7uocXbJ$FEBqajywT!YimiM|M1@}5%L})r=AJ=Rsi0%u+}k$F=5grmuBvnYA}ihM;V+L*Nz1FlpoJ}tp!k<VMg902z;z3J9e?u6FOBesfx?u2+Bw$Avi+>3P0YYz|7eMf!hCCZc&*zq~28i%20U0@)qh^nbu?y^TyisEw&xFW}elx&n{DNZ5aFEQ@qE4{L(DJ>GVF61A^%g7MIkX)#5T=F7#>y=KLmgp+&48JoIQ1Jq-QhM2k%x$VRqLnwsv&wgfiWnE%&d&NPkYeAkDzW51a;=1i84cZ)WyjEo2@-n&Cq{6H3E`KbKvqXs&L(&zar{2;u(1FfsEswu4{jzJsm^H{n6HHDImln26zM7g!^>wkpK6k4-A%~B3fMl-|Z`F#TvtCKi%bK8HQSj;6RjfwQuzX9CpS|$b4%1cYUIE;zjYk+<<M)1xe&2#azl5xnV={DyBpGqh+)7d3aT0J=P<o+L0^-=zCC7#nw*E=K{FOb%c_BUETq3JZ3nXCpZOI(FFBpDH^Rks5{>-7GwX#eMkOZu<NvTWJ!1!4tIjg+cetCC5vK%s|Q))K^+<P0{7&ZRBXw+X->TKhH(`3h!poaP!Y$?xPT9U<B^I$D_PRdl*Llyr1*hF>lsAg=HN0luQ;$5CDpTPrDL3bG2!SuUN~MR*<7Gk!~LuIblb*^>Q4E|p;$WW6@LL3xQ?&jjkUehYhXLcn)yA^`coFSU#w&mW*RgU|N5K8Hhx=4+!Ro3W)`czz^69X^wa9z_$bAmVH=Q4o`Ck`@xA;IK>}M+pPU^2>j16GhI}m+(fq<&c>r%Mg|WT__665?7p>qQeZ|-pc3OuhN3vw|61;+pCZM?M~1D_bViDH-ZQ57CL1}p@0Upf|U71=U91xQXhUaGHdf|`jB7Wv=T;`E~#@$WYYKj>9M}GG7-;lNtWAdHlnGQVe^x`8V9rrn@OerR(W$J#VXXmU3l?k%Aumj`Naw|)>>>Z`Y77<J))}V#TjOJ>a%>jPu&qR^Xr+?19yae@^KT!AFtWQ#29TKzQw{;I8w~G-VB*Y!B3}hJB6V1n@$>(FS}g$BMPQ$f*4u_Lx`|=2D+mPeDdh5L)=WoYrlt8g-58vHoZd>Kty+;G=U}#$#bta(@#p32``yGOuKvGj$AX?x2ml$7&SjOVSE!DgLZc@)*%dM<~g_xnUf6j_$xSU<nvnGQ}cg8-}P4Lgz45f@N~B}sT|*Qj;*|n9<GXWHWF#Si<bfcbmda<QqR2pot>dOK@bX$6OR$##W15UaN$wRX$it8s&|Q*UmfK(nPa5dSL%w}HUmh#*89!H00$@eE4S|~aqQ5eMNgK1QoFzIJ7EE}v+d2s0nA-7<p=cW2AzF0lLJC!6G~nMryg-USq?W<z9Quo>R4(rb1s>|)pBt#ke4}YJF$ktqO(SXXG=p7HWSLUJahda!D%6H!4U1ooXAMKL7xC>MmSsL;#-hO7Y!apP-}G#O)n6le0v2DuDzB-K&vM?4Mfq=hGoZ0FWx%#t*Y>tC(R4R+v895h{t;D*9Iu^EDzX~N_AD6WEss>v`A!^x4a{63aiAFFsp8m+kBtLsaM@S4IC{xcWNSKbC8qtZvRYjaQPrXXsJ<n?uMSxwl^Mz8E3oap77O2x*hi)`CmOq1eaEA4cue02T(?b*N;a8;ASGCk6r+<%}a^P{^gLpqXy551BmB;kqd0e7YRrp<d0w}(Ha<dKl|@uXM>}z%gh6s|53d^B`MNRSbp*$eX*?{zvI(iU?H3*5cg;zwcHuWC7BuP<NY@(XOxL}a<i*{Pt{E+gY7lm_MZ~aw)xN4GJHlpA%+YPY@DPS3^))9-;Jz_!N6$a_4$Rs%X8Jc>5>+Zn~pI>U3rTYrR-zq%Epc=;ZC*LrtnI!|4FfMhyxf`nTS`Znn-3AF@@OrLx8+Gw{R8EQ<1xn4<6`7$x>bK+$BE{fhXx5;4zC;^<xB4F5QF92W1d+^zl;g7zM~+pn+}y?%s2ti82wu@+qiA?cK1#z=owgC&YWQNz<h07>FWkEwH0DeZuHdDzt%oxrGZ$pX|Ja_!?0-!qap)<Rd`9;zbkDJGFmKbMFRZ*e|9+;5)3427>H_`fE+n8`Pi^sBG)dpl97yZuPpOn&Y|1CSz(V1mEAY3pw%et5{#GvrB>Em>`8sxVDF~t`P_yu9Np8D&Smo_g;>~SZ*1}r&vVM(W(&LM3;I(Q3*@$fAOKQ4(}CW_G5ni1<`flKt4Y(KR&b$@uP@!C+Mk+Mjj4~C^$Z2DmQOIS>8DbIp)HWHA^MV+k$7MCAmR8^n`&OL>!(mIV8-`o_E|Mv7KP3<!^VPQ;iM*(O`W&xO^#=->THYZ8#mtsH2txmdRbusF-D%mUJ?xAJmJKX!%Zy%OYo0+3a3P1OY)GmMdhuK-@+WlX#IZU77VE%Hk+_+-H9Op973X+CSU_?4ivo6*di#Fd{O9o(eDbdWk$~fA~}PoKe7E93ZdP_0_buScCZq&85f|!Hkxln9&rE7y-Bu#L?&~eYL^=Hhw3&#&e0Bc=^N$y3lD|jpkMT^6KAhU9gnKwFSZljZG`il5X4XD5~L41(lx8t1#n5t&ve6_6v9*ubjL0KpIhE#8)a#Dm{}G{uNqRBoKn*oS*{+$T%%8Kh8-i&42t~=mn@PKvG9;n`GS;M&PzAGv2HbEv{5lS>)n^#Z4yU=t6}U%K;-?5x?tTq^1YN*9OCoLLkz^m%fBh3;QYAF+GqA{^XoH&@WXp^*S;SmiXvV#YFUo`%rFKabpGM%aBIo-<t&3c(kq3n#d{?V<D8t0Q~{yX<+!)=QeB63SxXS%zfS}#pT3L6e1PCLO86hVxB$7-5rD>#zFDo#KVb$f^&C$so@5k);0?{*^wHlHxRXOr2j8AsVxW_K*_GA{7W5~DV&jMq=WM!XmN=sK^I3Nuz>msEixw#-x_<zShXqnSIF6d17!n0*+%o&w0Nxg2uY>Ft`?#TnTYVE1(F?}QY4BQ8G=U&9Qyg%xR$+Yyw*sPH=uj)EaYTICl;4Zza@~=^32UlsULrVfdGqsZtHivfSp3`esU=^wu2APDi8ApYuYWzH|8l{APN{;&~z`%Ig27&tT~{yW8cX_arw?sp<z4h$*MT)WCbS;R&qKWfHh+??Qx^>l<8E0gQqKuX%sQ4#w5dIZ<JF~OQ~4*hnq>2<+>dHKl`bMVw}=rFd&$DG%UjaSnAexoXToL7=|K*J(S(*N~-@lfg_0;GDX!^3%vfJ5k`tDa!=#J5Q&)-^<fsRbWBIo7y4%M#~P5cF4wM>AxhE1_M<O7UC9tv*o4R$-!g&COhwL*(yP>xQV4q-#b-KV!B~p}O=cfNZowC=nH}ifUpeCu!y(q=qElrofQlSODRW259@N^}b7QomNUyhSR;NFb1s*}jM*lK0wBvk`!K}&_lfuJwcu|v<-KZucB%l)XOp^bPR<M;dJMn=ky3k9LB!d4&YWxEv_PB5}R~w31SB55{=1(x^UIf5Q0K2+9<tDUXHbDR=Wf+z=m??MXNC0IN)9r@i|1=dlX&Y)}XPU<T1+28bF&7TFeaHJh4fo?y{chfpDnlhD0n3@Y0Xv>E)121#5<nTr!uiO#Rc6g18=)@$*Mp@uU`hv7xlVe<f%VgB{1q<VF)jv8>(FMS8e2G_0N8l;l_MZ-cJW7%`~xK72$5;zCRI!e{Y+iC0wUfvT)v1N&C2Xwflj6x@q{@09i>i?rZMQuy^l6Y!iUCb__)qGA+*CWwiP9H!2H<Xh$hN?_DG3WSdt}=fwE!wjRrLD$#|&wufoZ8BzKsSu*804Qld6YHE^hiZ`uf(iU~!4SOZ@LWG;;L`E*+3BN7BFhzEYr0mR4UBQ<bvD*V0g)Fh`!FY?;FyqIOr`5s}+Y-7@p&Y^>sYbD)g$1d_TG#mh^T)`}2!Iybe1~3y~oOJ5FFVm$=5xlSgyKR?b#EThYBl5Z4CYwtC*Rxm5O+FurtOp8#09yhY0nL#QJDNyE*X1;WvCwdhIxu(#_FmDEw{ALZEV4P8?^APh(Lga)Nv$$m7Gz{ccI7}C(;&K;>mQ4PgJ3JJM;MVj(#oSG+4zz|m3~OIdeWas_;RbfEzx1G<j4Cc2nY-Z!IO8NVLv@2G*MeT5N%s&K~+Hj<sLUXMMVX!o%=Xal3)EFv#Ne!^1bF~(9}%hnsqSdEV^vuOa+J&2bG}I=+#vVEVSGYC_F;bC^xg$N+xxk9`g+&y~qXKwy`;axW-Atd>|6AM!y88ffN$fR?Zk;#50M4PL#A|5T5mW+&~&+2ob=vt9x^sVALeQ;{N+!B%SAcfm1_(l*yLlYian@V#;EjBL`JFhNIZql&Yg8V~)^~h8aXXt@vg#Dv4tukyi|!8H!b0nhF~}F$!w2X0Yg}azyXscB#Y~nP^MQH{^iJTi;;^ma!Nt>Z6QA>1=NJyaQu9q~G8DV0I(%kg5fYHAz(BqX^)juy6w?44Fa_{y7Fw{K#*NEBRRu5MuSkk178Jyj_*zsq8(9*Yn@{N0uh%znAFeCwheqctiX-q%LNFTCWe-%}^v}XV#s^3j8TmQ0%AzeDLskXBXoTv3@Faa^iT8&+V=xh?e^DyN(egATn2qcS@AI7pA<4N4j*ID87n)p!Ad}gXoAmUh%{H5sg;iD}Y2NERoUaR<>7{4jfu3#9+Y2x|Ks!^ezFYkmA`41Gy`gc8aeFg;3x0UbA#SXPSuKu;^_HOPj8e^fo1l;BV``b6^zY7h5097H+h;fe-_-QH@E{5-sbVDo(;2Uf6N&&HCDzYKqEHQUumQ<9=GKTl18RUOR)9*yjHQ=WI%tcf#(Sm(>bi*F}k{?zh}L7nV=(4Xg+WSEyUt!erDO7T9BqU9)=jBrR+%+G)vT2~Ego+f3~&D*!X^OjRcACw~>;Qp9;}skCui1q=-oA%OE$3~!htzEH5BRBS;x+x3E>idD>hj*U>j^lHotN=<Vu)J%M7R~q;?unP%NM0-A$?aM*2_mG7pKS3<aXlbiw(EsWWhZ|ebcA12s_mA-ffb>->C3`*kL33iCW%h;nDL|mYGx(aAv2p{~F_c}bzq^I9Y7tM#+~W-d1rh)kE+O~VJ^t0ckmVC!(1t-Fe1yA5Z+;p;{PBw4r5i@@d{I=Izm+uQCjUwhuRo-Q7!(PZqQTIhBFfD2^?ahvu`&jSX4tENqx_=#YkgTo;(g)=TBAJC>PjI`P1s{_4q`VTz1vPjIj+xWD<KS;>~##yJawW+!X3RIE<s-_4rJFl<_**Vnd+ebkpW__`*TjsPzq{?T<ZBL91(#<d%jlu9EL!1TVzv$U0|?f3`nSF)g<9E#AL_8y<L`L1QMwGWOZ{V`c*B`zgq1+Hq~VwM;S6fNH`ChdjnU<Ty~T-2f_6r+98Fw;j}ccXcns`oc;H~09PP3nb2?0piDcw5J;ES&vd-<(mv1Qm)eiYO1Sg+R*V!`Bl~wD+g;uPj5pXC^*vlqM~Fb(F6uR2>9%R;{!$sv1*<pdY*Kh_+leKbT6U{=j#i|JueUVCY8eS(K=+*6PJf)GUpXFu5c~DH3O?!jeYWQZs(;<*IscR#y|1?QSO=v(SSZ5b5r}+~N6_c1+#5giI~`Wr5+k)Ia#<i^R&rjKc8rsgXH>*(ftKK+zkg>~OhzEM@2%e2eIRO}98Wso46+}48~E=>-F91_?7PER#6l3`|8Hkm)jLt3-yqUSbuIunG97yiPM@U@He3RPhZkw%rW|81P>1_EQH3_)bVn5Z_@lCZ=l)ba0(oZ_W)l7B9e12)Ke@jT%NO*r1}4N}i1bE34hu&6-Wp6DZhM*cNamnojLI8jx1saYnQ+25sBsS|Y>bCHUcGjVUEzw047tYK5Hlpn@}98Q=wRvF+_!6z@5wTO7!r6C*k)uTuVLKOXEG}$-?ZPEW9rFGl>Q=gVlkJc)Ndb0H5s+K$4bN5R)G{jrhdENHM$;w0Q7ci{k;^`2<Q4|u(=y=ETCHmR#7M||M;VruiQLoc0|K#AMQu-Cgg?nYzb^V0wT|eH##*@KA)anyiv+)cHae;=r(8p!d(e}b1C`Mamrc%3MdBcPkTdpUV2tP2g33|112!0Zno}HBRDgXoEi4+7^e)F$C-|?6iKlWvR`|PK@KNzM#c)~x~+g}RINoO!CS)uw4#!JlD`;$#{%6}COG|(IR*eZ5!i0b-b1-!&ve5&w?OiEFLS>FSB&Y!!9oQ(2<EGO+NMvUjnWDGuAhr!I5TJ48E^x=N?L`Z1`gofEO9+toloL9!Y(YmCgxUc8=5}TeAUcnFn4bQl(Of$KGD}VO@o&Z;wEOZVW=HMKLShvyJ6^Lh^2KY7HzzfxZv}}+FdQOYD9+7Nm?dlbeWd^M;&T@&S>!o%!sWa-~HrE-`avZB!B~5A@X?3g&>(!@isWm#cU@z!`#y#OI{?fxCaDf{#8Rx`GdMa8ha5#ql|J;fz%p3klFPHT2Oj({-6%3k)wbE?3TG;VA2`7M%1fy1L48u)P#pSl=Gi1=HT>wtXw6%(19xQIZRLi;uNPz7P(!qBlVH<Lo`Kmj2n?exMY)l^pcedXM{JwhE%|71^-B)1hw=3+UEthg~kW~ceug#{;cBY0?vgYx0e3<f~0zev!VQhLJ~%H^RXdR{7J$7X68&<mI@;UXowuS<1>hQ32yVphz;Ilyy>-op4J9Z--?{)5uzz0ys@Djw>)fG6Bkr>-iUCj37K(z&xxrTcx@WJhQTTt*ssKs8e!`+mxih$L=g;zS{PhqF-V`$1MvoY`~_STiQb@8CO7hwe#BM8l?P%u45~Vap>1IuzzAHv$GSiuT;_QBFq7v~`X%tnVU_qA$r(<A1A4aL6SW1<JIDzP0>9h3Fx44JX6QbB>gg8KN5giX*Sec6IGG-MvluCxWJZBu2|^TVG3@wiQ@C=_4VZpT*E;m!edygsOc0=aPzXqT!=Q@aUL>17wREs1Z<;~O#nQD6`W;AO_xfQFIo8M%;cUGp;CrDMm0^)bTOV^!V)MwIW2>yz)4xZ-FZ<!;Y`x0HHF9ITP;uu<pv?<QeJX8^j~xnznUv;4`Ig3_nX=;s@+Z`6`Uv8&nXUx3$T2RjtHO!M=NHej*q&O1(;qYft{rCfQ9SKp)&FuIk)(t;j%KLQtS2aG{z7B~9SS^mC#r{U0AS3`1M5h@0&Z)76hlw-?(hDVPK*=c3uVlB!tTr{)t3)S?KvGnVdpj6+Wgj=325vFLm*I?L*9lsU&d!dI^19c-l&u!hMY|hr0;0k_(`bMw*F}N$a&n_>U`4^No5sCJNxM0RNBQ)wIAx<;mm8pnG1tuD3kHdT{u>x-tv3X(ArlG=Ud@R49Hh5b*{x(Q0@T}*9gfN08<rK&OpM%Bk5`4Pl^bjJ+=Y)G+>|g{6D@Mwd&YSqqrwxh_Hj^0L}(T<QKz0b#i5BW5!zflE*4gV@xO9>tzJ-`O2Hgr1=8dLL>?s^L|UrF=8r@&h!8e9hf1uM<b0fsvvj;Cyt>!yDG=%Fz{wTLwOoK-T{MI9W>-3=YiqY&zd}=JH{r1vmU=1a6gI+_(`}{=8%v@kXbRI(<HWS%Rlh0-&S6(Dr{Xad&Q)$sCDv#77^7ivdrq703ZCqRZ!F<FKAB7qA0SoG8sDo6hFVukQnB$OrZ;vDY`^eI_g7vrsqFk+G3%x$<pX+#z9UE)L=MIvc|UlLVLj1P|TEq&s(C!QqZfUixRte&8T)q>Pf4bL2g?qG86n%)|%G)<KsqDv6l0>FSBCVHkimqy?r6hg%<d)7O@Ma2PpCN#(Fz*3nVu}ss>p=r4FQ2oM&;{Bp(Ckfz47(OO%Un*cnBN{Jju7GpJ;ct|!9~B}q!3&nL6$&D(E$sH8CfquwSK%Nd8QV#9cBzdv53oYtB*-+CqL(6G&P;%G);uQ!#bh!k&mN+RlANKRBLe5k^MRF?38poHnQt`W0_tLx?~Q$YB}vBDcK?!b+7UYZ49^uKOGhx_<3yE~_WVf6jn!Qo?(F7P~q<CK7PI~8w3M3w$0-IN|2WurP0Y`$bQR7Qng8qrKTe#+Mq)*4p#X8V0Hh>gV4X!=>c1UEVZMdp@Hg!sA97-!5G>@!oD?N_7su7e=~+Ae{sFo6$XccB&L@SHi-3e2A%0^tE^BEmKv{*V}a@N2%9PHzBME;See?)p!`s-0aEd7&yG20*nfj|$oHjXIbHUa3Ge!Tq7X(85)@67cUuZOtWSy?A;8$T4<IGc%;G+&KTdAA&ZI3xDa*b@gzzmja<}z+m%JY8CBjYQ7`(T|~{V1pZ^CC_@MscbA94eI*<~TtO*oh?7s4Ipz0=7vzZinIm=3fe$Vf%Ay~um-I4|+b9dfzvB==Ac$`$zP$5>uR3BH1?JokQvs`17(K~$E$kRkm%nWr#b(&G1E9lOFChbhwegfjv3)(F#O#J2pOf&7zfb4o8>8sN87GS3)TvJ}y0xl)>w{c|LfS=Y%Y<&(5YeM5LN!y^SruI#-5YpdlH)$k<)_@BB?mVLsoLGc=I4d;azbO$t=73qJpF`*uK|nji>gHF`am|2f}w8DFstVk)&IU$94?`tiD@HW#j>~7o7T~ICJKn3vYckP*iH52!IIPpxj&8LyCb=z$6#VJacuL`?|qf~X+gsS|At7>Zg-Z-%xTe+gJ!Q53!4mxI+d5A7dCQ$G43l<$QeMM)qwU?vj|!d8)InG|8$#um4c)ePz?4hN^G}Y0AsXj7J4i1?g5?L)EWGC(Ho7@+Hw~u!^X^y+KVc0R2Ybh$K{qnX6}(w_;s`BglEF^4%pCy=L9&^V=dqL9SVw(XvBVethj132w&sT<2oVmq>yI3d0NtnAkHsrs0QPdtO<-J1^0mzWpB&Fz5|3OVW&^_IlmZ@4{X8@Qz`#%xc%PQ$|O%n(D#jAvxlRB&*a0;Ac5cF?ng&pJqE93lu+1R?OYMLz}=u%ZXZkO4(WPnKy_}5&<|2pN&Llzq>5D(i)*43tj!d*bj`wQorSGI<s&K>jIR~OcbZ&cyFosW(NB#-e$_7<Ni3<W_q!$GwT(n>ElU4!_h;pl$XSr&L(U_*L`446YW4RMqi@$j$D+8hWnZ7y&qPxh8nEhW*t)+G28Jw;5oMDmxp9?7p=4?)BQb{12AOPwr-F)g=Y8E*PS5sCG)g(6(qd<h<X{+Wfqre%C*3-i)!Ueait$XByPOF;LI==%DLo%N(rEMqSYm7{Xk#XXG6yY>#-!?LtD1k-BI1iNr0kG(D7^<VQ`-+pGQk9!{xq_%Gblok8#~q6t#AA&6Fk04&%CO#nf-7Ky;9{jlR189FH4V8REEO@X7PNwd*3fx{VWXUO{mbSHEn11!p#9&hzJ&K5c7ekOGHO8{3Ep-3JxRaKcI>cq1)H2P^zeu+7Dd}l9$6mYHvR0pAXOgZ(n;7kdP%u64(Ys(;*U3r>X`p&-=5DLv%zxPPuX!>B@wWXhIfhBCks7pwCur#1K1$!V7o*XPa9S+DXbG2w3A#eBXYNuPzH?DtS)86VCtK-}p*-I4jEyPO}vUw7`VQNg|X|RNwLKz;2&_*|*UQ%h8VeN*gn`TXu?&<i5g>PZ`?FlbP&5Zr*oK5E5S50tvjuQJhxhATXJYr&sd2Si=D{4IhohW$e{qm9SI5y0YJmrBJp<iDU#qh8RErD@A3A;@?9XR5@_LR|YkK@tgbtlm|&|htn~hB3Fr8!kD6mf1bLeSG&Zu3b4ha9D&|>WkT6&2<4E2*yHpSta82GN5GpvytgSK+kg?$2-uMGMNGGzpQlZW{zlJ0EnY}SJMkd75jwny>C~Ele*>GZUeZpNjiJLDAH*L9q&f}QlsGl&b~?}6PmBd9g>+nsY&;^F7nCHlA3Ww%a1%Jf6Rr|Nm$cv>9IU;5tcNo$F}2b3a2IAAvt){c;SQr{q(vYlp+-`e$YmqI_Fvdz_C&~9suF|D9J@cb0iime*9W}_GMALOi(sWUfgUW&GzBHO5XNA&{=Y^2b^bYntqe)<=VE(20TWz%B_L(m-&+jWIudmy9+T)Y1;%}cD|V;RId$b{)YwFN2{eyt;$I-1bktBa8+-kbbpYHHNDnNKv&uZ%sJq$kPkBAX8zu|Sbg=?+C+mqx5=5r0bhT;Vl8bJ4n4I{g#)7@~sOw+Y#)VrBpV=Xc1Pkez9W<DLEx5-h3?#3sd6^-g1!>4FD~AY`_<frr)60F;w*DZ;Lf+c{q^XQOc(8}md1(>8H`{a0Iw1-e6l~pZCKD)%6GfdRkM&tl>~bjR+mD0&$3@o2;xTekvhgE?+}wDPHP~hOL{riP3K4a4>3Wl)r*<)Cg7~)j{-(+xcPzv1>c89Pl){@xX##2Hu$k4?L~;E;K0F=EEhZp55sN+Drl!3r6@*F|3nvhv{6@#2HdiTja^H991juFrFzMG@S`=lJ2`RRWa8oIY0`Z?T5C&{Enr;=xaidYG<hB)E5Nf7mD`1GG#v5+w?PSF~@s;HylZNl!h76~EOUk&zT=9>6n)C?m|NlA?RVQP-MU8=5pDJ;Cu?Ko)ww+#y7!^*@@;H7*YbZz{1)Ysp)Bps<g*DfpOPuO1DMxxYqC626xx5*{5D-olZ}apWuv*o6uI{W%bx<e(tbmFTe|WcE0e`I)DV%`>qmBzJkQC>)PH^WEHQT6YoT3gppzugQYzDuVIszFe8x-o}=I`HfmtQ8P_EFL=6&vU24Sz8uWyC9({7}hMlY(r}R@^mdSComex9W!5^?Z$UHcSTV5bh`v3*_HaDH0Tr5PiI`D+&;6(H`bTaui*(<JY!-ws9aqmOH4ERd?eWU^g+1siO79#VJpS7S(p*6y6d@U`VmCl>U|U5bnLB%pO4x9j|Rzh~7Ncd#*N&9%c>#x4<7XLj-gS6*_MLz>+_4XF*bP0dxsc78&^N$%?uksY2rVtRq^4kNN`r&`C8lmhr0&CE9;y{3!;8r&S=}jeLfU+_Qc>0z{*rTl0mttsMvTAOVNiYw?eOTh#I9&xmqZsk7`=QUSk&#ucA5%9!yRIkD<No9Vsas4!G4FQenjP7nd-??Z$jz2fnHN7aVOYzcNFUaY}4TIa*rUSHIcs4*@>A|5K;nEob9@>5jhw(T`>QlQ6p&C-XI?&KL7!h*i%Io<^`8fL>c^L9oGNF>6W(QRr2E&e_Dv56esV;WDodIXcmwBlX2Wi_>x*E-Xv;m!n_66Lh6O%ryb#tKoE2C#Bg?E_#sJLUNtNx-lUDH%nwV*rRCPpelPPTKI6xOxxZb2WPiW;Q}3I`e9x{m(#fEHqJhM1mUbG`=8>&9PyLXZgU=4Hck<U#KwiLTIUL11^bW*joEZr&FMRM5+=D*pah^q4e-X!`!Vg-3eK3;(SwL&m$7iZF)t1LSUv_;VTF*`2Sq4v_1B=rqnq`4uR~&CAJoapp{Xv9nJwvRIA@S&9?j2+XEHr-S=zri*p{0uGpn2FrCpZ`hQ5TjCvM~WzRuE#NKc3j&@OzA(0m(AvLz63KEOowh(b16Upl%$~HyaIBmR^&&dr0>#j0AS)F2fY2;^}1(F1zW;~2j&$j$8TztDrkBav4E=ua9@AyR<_<ZiKfun#=!Cujmaf#+puS?s*o)W_n3sQh|C4$;>h6B{6eITfyD}0k<P~|(q-i<VrP>7*q-_X08MmpbI^@#pMlD*FeRB=8kOpPD480bG_Np?bzEDXNoS34%R=r1Kyf{!sS4@i035XRh2bko~Bd=SLpa5dVfjSOW@JaC@z!F2@ywb3mN&}#Sm^Fh+SsU6d>*vU*?1oSwRsNeeAskvoGg?>_JL@D-$SKHg`qG`_3UIc(}na*lp-I5jg1-w>^uAXji2#VdvE?CvZWi2`RSkWI@X;P$r2q9`v%oy~yV=fT#)Ij4Xob~D^y7ZUF1SvNz5gixfevD25>U_`?E&#DK2mE(cRiKR}DE-e}yiNr54<h+}*saq<M1|#6L_|coDSKqq8v&@QfNEAX0Z;)l0qZn&Ys_1xwXx}_z--n&LTsybFB%wJ28dvM(a?yPP(+gq&L*KUBgy2{e3<8)jIX^QuD1<H=BeU3p07?us8T!CulGum+btC`IrA2dKMsyR)K-dXWP3%drX)+QmOc}6q9ESuefa5XoDcfALi+88hL8^x-w2UOOwm(<Fk9Mg{OxRYc0Ef^JKdQ&eFXIcLC>F?`wpuEu_;}7RU~ICzZ@P(;H<Tnl`duU3(OwJwUI$Flj<3Z3SF52nhl2UO#dhc*oMyfJaGr}1LYkjLO->{@KkATCWqsWGl?Q6i~M;KQHmPW@Ojs&pGfy$7K&W5QS)1d%C;@t7YT9L$tc=CR9?juvY^9Kw(MlYTZkuCRkgBweaL@RrJFOA8fsW3I-7xaF|ng<SbXW#%owN7*wz)7P8tspE|8&&FvY(2pd^=mGMh_r^f)Rb+63geQ9iq&K)$;j+L`ya|CBCz79<t^4Ptd(7f`?QCKg>pOrYvTHS--wPZm&SE2K8+sf6;gJzYDK`?loy@^ONG?GSIV*X57wj3#?fd^upTP!(LdAW0$#<6^tE8;b=JEp{20Hkhf~zt^4}8wxvDyl=yS(-72=v!5o$=#5o%(!}KDWp)tSUEJ49=XoHgq1Wjdt3NqG5lfELK22@X*Hy@!&TgiUO3R$;e1lj+|Ib6O-HsCH()P^==y9lt=+Z?^P;lVDfrAS10itj`8W|ZH8BAgUB)~jrZ2Pb>E+)&eXkaunGBPHXMg|DRY7B^h0x=XyqbLGMC~6rAP_Z#lHYy$h*issbqM&$C8YP0kfd_~}0`$nv*^Vr?6`KobgH4mkq`~9j!~wZTU}w`sM&w;*>dRg})cKRMT~b%^Qci2;v7cfxo()oRp<yz*;81#t;X|xhmL!%N>1KaAQj?%aqn;w2Xe<$7hG{U#Fbrnlg=s9A48tsmh_Nt?iismGTuXx*i)k#xSV~H^L8X?Fj707gXr1VS;poF;n#f^mbN#os`<mP0Vx!}l{{Gv}jCt`z29*cH71AnMmR4F~O}iCYe49(NfmpJTT-abG86unrigcT~qa&rwb8nViu`==hn!9tNV|TOXC0nL>U#IHGV)}f&470h_gs~&>zWexEJ5&N4ApCM-!DI{>k_-7yKhrz1T-;?kmnPG@nC$JR6N%w+SIPXL&)m#*--<ESt7h|k!wM6S$%pMyoir*tWIpxj^%g|*r8r+#djCc0sn@P;6UqmMNyvu|RcR(TAs->if}?3vNCg50s?u0YSZFRJ#KQVmK%tI9q|zZ93`YSr3nVaL05PV`MS}@z6Jf!Djf)2o1Os`xa-Hd+XVh+yBt6kO?bk_``fM_|GJ74#zh#B%jqn;_d%xJ8W@dKcdh2T4SWE3Vl%DG#OZLuBW$ivZb#`?n_AP_`aI<QZPWmG9G2-TCHij3++k9k_|8{q!h&5&rTo@D8b|Nk(<`gkDQRZI8kim$TcIa=WSO*-j7R60Ud@$>2H{)SZFaQ%2Gk=1aN7F#anwh1y%#8K>2Zep5m{6?Mo^7q2OE|S^sSDGkpzqGbTP_5HN%L(p7JaMz@pCT!jK{CEQ6IA_VE`_<dRb;6-#Q9Ohz=Ifl5iL;l%UpfV8ObdN%DwUk|sx!Vdkw2?delX$)L(k>_J6sj&7_(mTNjI5_AM3aR3kwjY_1!a6lZB?^1|4CRrFkU|DCNuvJI@$&bSnrgFBeAki=)goThpOOm)lA6cPiU4iWjSu4O|bb&2*7yOf7v2(z=iL+fg1%>m(xYsCZ=@D%@aR#PfEkwiRC&#>3ma4LtaCs0!R4~z3Q8IrIKYpl5aLdQ_<`=2#b<6t`#;}hrHr&5P5AdP=k(-GB=Mw!#E^nyab=`pf6=pH4cKo#7gaQQU$w1ciEk;*IbmyJApM!!_VzZ9@K7$o8%MXwSaK#1NEsF3FdO>IS2Im;t4O`ksLjN7y0nr&~2~JL)@>Y~`)p8v<mGRi2h$+cy*(*m`a--IE)|GZ|-s+~>yBeD=3vs^0lIY`gg{kLJ&zVHC`Qf4YF=`jNkrb`?$K%jYLS3SxoOe(9E<f;$b#B_Drn4h)(A}F=GwNH#ODY%ZUH@g8Nay(#(O1n+I1nO;$PQXqJQO~v2;wl5?W9z<yh|3P#0~iCot4)GojPKFWbo;ndoeN>LIzM;a`XiHhrnKlpzwdxwDklT6ZvV{WSDF*o+q&9mSQwy0mPI;826vZcmf$`3=!$#1r#y7F2+kd0_>~gg+cLbJxZ=<P%vz?y#A}^2+i@4Wfs2YOSR*CP$aN+*Ubn(-9O%4B@=>hz}5#>DHPYKt<gk)HkEpxxY_c*avNyY=5eI6JuP-6{ts-ufDgk_$Kk}nB6DVY84!3703jB$&<ozJ1gwF18=WU629Jw`FIQ95vOvw9aMfGZ7k8`Q0YC%O0_7R7VoeYe$YUAH*#G(!y<z?!X-MWQAUhWM-Q<)`v!6AB&K5LvL63xrmW=eaq05M&3j*Y*k)bXiz!4JqhZsv+qN}o(-bjocZxJdQSiEd{I)~0W8v%h1ydK=fcrKM%4&1|aeJT$VAcHM3YBJp{)ej4IJ!BPEU+-M~;?qKj_W4vAUy5lFFSO3?LPzGs7TA*%Gf4(Qge<s`t*cU7534a0-L`?mw%j)Q0==&w;|xwPItbp2x5glK1sI`!hlw}38Nhy3@ou(PjHowTmFvp0=-xlTdwExXqa!LKem|qAB(t8odbvN(eTFEMgQCjshMV@w)d{8Xuivr!8rj4+k8@jR6SCHQ4ZiK-V6YuGi-vY&3@l>L_+>9?>t{*0ia@E&;Chte1!=`mf>LajZ<6D9N20H`ZAi0W!s8bQ+2L@-Qkf|ew3D{2waEez9GIi2&7a@ega5PGj^JU1CdVhMZpvk~N|(Wn;CgRi18CXCT98#j)Slt?eN=+}%vE4SPIPByUM`gLT$c*y$B8WS<B0Cp>y7czK<ZkdPughZy{-8RErQXj7w1j`eQ^|`9}f#4m$^-8xNLbilEunkoV}s^k3AfT_bX&aht@XVY*cBDQZ%^JTrbw4WPZGi-^}PIY(WlpplB;>-<k_lsi^ag{kJj|gktH%0NJ2^H%>pKT-@T&SfE<i(NauA>*?|@(;y9#)LW(jB6_+uMlSTyU(3a-%!K;ypzw%bAzjtP7~UnU6onG|bNnS<W4OT_d$7`9zIrpkjn-bqu!jTN)j|u~;X2!!^-|xP`BWx<0V*+1dmLr^`RMQ8ioOF`V&XTe@Ce63J*{b#!A{#k=IhhGD3H{ZvY5<KGf0&?v<x(LO-Qfk!9pA7U!?lvySTphWwM??XtCxKq=XABEf-Fvd?9-hSs8@zoAHA@ppp$@?YNyQieu;W%_&FzF|5$MJVSG$XGw_8HO+1#{;*{3A0*P-e@l7k5IHh)q)f8>c4-<wno_bDw+a9qrUD1lC8s~B-F$nrTy<4vpfjRN?kG?Z%9VXhISU!XiA^dDR}!MWC!oW!s|<;0m1B3?r-PMYJeRcD-s?ZQcUVhY0TezK5}pN+Y#7GRY{|EzeyLL%KGks%IM|TAOU%z!>VB@L|H05*h6b5TAWqBt+#(;3XDZB{RnejmZPSy$sSIsx?XAr;@-p{RvJaiY?}|_Wr2+6E2o}*KA!79Npwtj4kKZxYN@UJiiu}3a7K+(eT4XT<DcP(D{<-t0kOvVa6jn6DP_6&GX8w9C8<0uoIW!A?S7iar*=vP}o+>Y<D0JW*xY;5a{kh7B9t=NRte->cuegfe-t!c@nbh<OQ|zW2zP-XMhlb5YqXgY%{0GrVv>$HHrX~~12;6Dg-|bn&{cKzXw-E6St}SfMkRPEBD=_8wyfFw02oU+-5a1#OyWvbtM9&b6l|s$S6FqlB(VEYrt~e~(>SlN1xSL_#47>NaFzO;v^^lwJdxro^z0i+?vuu*wSxx-{ssO?^R1jhA*Dwmeak`o`#!*Z*)l$N%EmCE(WF)XkE>PR9yLSAq(djJ!Y<g+NLv-E~+QbQ@j#qW)&Xj%=x~l~C{_1r1SwqU^ygxBcngkwp6Dw{A$2kF^fMd{*tj2j7`4a7d2=a2aAnPZk!jGu(T>=6Th@K7aAeUbt<nn@s5a)l|j=%a0@QstmwS}t7ZUY!;DvM5l2r)7RJ}WeUnw^-BUP4wAhB^}Eeth-G(;Zyk1lB52fTA_K|E*xe00RbXh0u)_`wg0+M3cX{`=)8B+$Idr?UG$RG}p+qq3@Rj+`3UFw`cvr48VV0>*2Ha&P8M(6+C6~HR9Ad6%7io1Oxr5FnQWxY(-SI4LP6uD1vB46B<0U$moIee%+%&fz?BvZV@@GO{ESY`+@9ee`f%DN9MnPe3!Ae9^cTzg{YtG;a;)r_e3Ezl-93|2^B6dS|`F<zYEsuSYphLYt6*=_KD}(;?NVkeuI_vd@kY}=6c`kBTj@n7gPGfARKTDR?W2+luF(Juuj(g^6kUiX8g%H|BtGWV}d(hVq5=BipBn?5|AE>6oq?iL1!=htP~l)qrpq%!&Lqw$+fZZ5-b+ZzZA9v<24xe=e^G}|Aq`OsPj=7H(1s<`M=gW)NiVH-H*`Rz*j#O70@Ybi-C(8ZO<iRhL_L~ZR;0Dyp=gj6WnYV$5k$;<&aBZ;r%YC&LEj_&4SQlhI`OZsSyy-AgCVboDzUNL!Sa(fla+}M92`5m*FS*7HY0_X@~>^FU)tsev2FfhG6$%JkbeXd)2iuZ?IThtK^?6-<gf39w25%M@3N6vT1vfS<%@=gaSWk;96zGhSX)a*z~AxuKd^0a@j)<b+|<O8J{}^+?eGf1&J1|<VRcNlENfrcBr^$*Fno5Y#92MYZ-Rfyk)_KS=#lou>pkoWu%W5a{2sW^nTQOqN->_u{t<yA-u}dXY#cjz$_S=)bOYd6gvrDA}sq2nVfkKV@iHz8OOLce9dle&I&KnE)ZzFoj_K92S@^0xm)oaxVIuZ5H!3d=YTfeH11-jn5K9<X<=i=obM{28FBH9a-TuG3Ov6oCf*WczeZ+MdyG|Z4~z4!`0MAq*CMd5Gn4Y8kK~|UCROVIW!Lzif}hZ7U8LY&rWZn$zl#p}Kay`8*93qkF<Jtx5LR1@0~~QV*D&<Hh{XG5b+MMa(?N%s%c2;;$b^J%`&q28%D=Gcm$|{o@(Y|;M>j4ag(gQu3N=M${nyX`SMa}SepVLvfBuROP?j`hKC&%al&hx*EH7=#$x^(>Mm0ce+Z)oa{LB;XwMKCr;I}klqz-rd?T*ZLz)#8H@=Cicz@@C`yf!TFoPrxa%|ze1y1|T4nGk{z1gq;HCQKc%{EdnfV+MUJZ10OI63ZVPn|?!hWp+6?P+p`hbUeTV)Px}w?hb2_>bhz1K{^pXf{Jr4a_PxYlcF!*tU6p@5-QfMY`dO=J{zRodKg%{BXl8F_^NiC7)IQ%Y9eb6qFcj15nnPM79hI@EB{v_KqJ2%UdZsGqw!~B7R3^~z$`nRnVu12<lZC?V~Mr4OFi;AFZuJgoIu)?=sl>WcT*pMlJOg35Z1j1<D-d8fr3EQTI1_E5<e-PmQQrG-tt%@C>VZP<c<~EhVx`b{y5AB^oX<6=XNg(B7c+p#3p3PCm78JvFMrQg?gV^P?J>smEa%6U^WSS4H(9faHlueE4B+#qC;-3tX}CiWjxchBmTS~6LzuB42qJ*p5Q|h8TuA_Q;Q}5#jVY&f3Esv^pB4CMC4&lCxXfqdvW@`x8PeJsFCdudL(%y13_O%1<b??XShpGZRZFwKjZ7ph4clWz^Z>$tk4W1#DUN)D<y0CY?}R3_`mNdo1dPxXqP**wTn{Nxe=38&s@#v<GD~W$9lXEWsKD(qWl)<Z5_HVA&V!Qmux5oZHf>xT*tJYS>9{S1-}{lz2S3IOjb1ptPRW$t+)%wbh(ajZ4dW)0OQsX5zG2@_+;EAS`Vy}_Y1^KDwG<YWv%%<;5r`5m9qPMoAmv*4zNt{(J{rC4>0s{UDO$cOHo^VO!S^t%p5^?R#PZp*hH$KC0+t`Mt|$w38If9z(r~M^5g@_aRLL$cl8&S)e;1l4L6=&n(?o(LmS_2bT<;rb@vlC3IhG!BkV{8B{h{(bmn!><+xsyOTdttSsHRR8oqHUaHu%kPO8(zuofvykBx&34VcKcj}(VR4-TM4F$}RGkEa1zfFvO}%_Vu{(J{g&I#b6Vtlw#TutOKjKDo{R3bI~#Fld0jk2kF$sodH7;UYyh`a1XnWw>~ym=BPAGU;YzdQm_L<H{zLj!VGrND>qI_2c0*;Pyt1W()`=-Dp3Jq~cAN9D+RIe{+hz`J$XZMh<Z!mds{EMQf^#)YxBkfsn}~_23T`|9o92inbvID-Cz~_O`fuu3P1kwb(fxJ{Y`EqJAylfgqo2?#CkIW$z8t7BJmas<>#=%DvY1Si*(1^7YK`G`fCpnDsf7e_X}=K{4Du$1~{_=WzkAp1);7TxzNcfM~aNxPm3_^@#TJ;-762lkv{m1#jSaeluCOnXA~=5}KU`EG$JzuONJS26oODXdW58g3CvI8uYbp0JRou@2c}ravt0Y)R~`AIa{D???n0u_b;kP{lj<f)^e{VG$8g6wZ4Jpb#4@PqIB17h}38h;la(xb|+?{E*Z}HAvv`$z>*Q~#N}M(9K-0K1@;e*A)k0yR+Ct#;z}1rXpSW;<#M{NY}RICvsfY0Wm5{6I#ygDhH|OBvGy~*)SP8?qT3!%U=YS=15)aL1EOLSr<xwOsMel)E=!o8&>J?Bcws%?c76k41nO9>f(z6pZwuJ2Fd$Sb{yD4@-{QK?j(2%Z<Edlra_eH;=t9)c&mPGb0dM3CoD}#iVo0y$(t~aG8e@+EX~2yeb^6{UuMDp8JcxqmgvwTeYU)IIWh#k`u?YsefXNigSj7Dao~6~qrfNG1^}NULU}e_4B(&kSp8)M&p91um*nVlNTaF$=_Ii4eoQ0CbPIm*M#|IXDjQVXPIKg+*o-h!>)Kg?~-gIy^mbtVaWVJ#$E4MR85P@xS=O9*tE}ww_Mkc<DN!fz-<wr-+weDGW!oue<!7irg$60D<<|2vjAdGvhsKosqPq;`V?OSU*9p5x-m0Z#}bVwX}mD^QU=G#PtQx9UOf3ei?rhhu}{onHWUS(7imr7tAqM0g3?3wu{mOVS<@`m*4QZPvJ>a~0BWbT)ShG#CsN+KD+{wcF&{UtT#`vG6hX}H!B9a<Uv=jfJF%WG`;?g$Bx1dj47aWtYku8U=JwD}*O!=;r3_zg(-+<)$fVSof!{~yf>kQ_KN7$ETqA+csi;(P2)chQ411BpUtV)WBW7H+7Ek2cgB-61K;>1xNOD^;7;@A3!s$nZvvY`U5dvX!u!7JSJ?Jg5GIhC(|mK@E>bWw7`K(Ow_(n44WFkCu_kS5hR9g`RnBUli4F_vXvkaM5QH>u`%8uVm`AW?E@{_Ic{wFeh1CVXc#?Di9-`3<e}%RBJd&N)?Af#yA2fqdbEpH)pQCcwojjG(~e}njI8Y&c}=xPgX<lK37xjko)tlyvNl{1Gs$)wMfc?ZHylCgV<OU3|!D>C}TsS7jo1pqke!#{}&aOtI6+M-E6@+eM-s9Kc|?OZkT)eBAY|!$^&_^2>>PTllepm!j_h~5|b$fEGR>Uvw_H=iHg)h$3EkqXF{9h<~3buiVKT1xfGjN>vHTO_hWD({cA=!L+08uqRcs_RLBEq-z)%wH*bGhjFxdXx_7a7V5{)zd*n&mthR*JKgn~voBfji9GH^IQh9gAcBmXa-_fpWC@H!whCyP(pjnZof)`UObUDMnyFY-eF=)?C3wgOJ$OH)#muJS=#2rs@xMp4)018AcE)dJpE?(uw+Ls+tg~b^7&CsqG7I$ZXgo<<53qdU!(-ov?Ei?Q#?r=g;fY|0oLo*!K<!PD)KPmzMbpizZeHL7hCDsK%Y+O~qw{qC4eOx5fu%n|G2V2x^JOf{Wl%tGlwOl;ilIT!bSKLrHA=Wx*yU8V9D3O8nK~5<U!%Hqd33tPbp{y0JY+8A7KZzYApi#adrdNsMM<sIYO~$NMi5H8%u>qQzi!4zaMe)D;$rq4SwYZwqp+Vk22W9AR2WVT##~q6BNl3F}qcCL=iLdhJ7j_^@ef{8X30jA++B7LisKIuI424T0tP>s#<*?G79>d5rr5F#r0hCuIZaUN=l=J-d!h8Vvr`f&4QNo-noyQdza@4oJbLMhd44z|r=zTQ$JhuiYDL)ihFyZs8i!f6D27Qu(MRcsCFA!!u3u+Gmb9cYzGq+qH-;As75>cr<d~GM85)!$epW|W?5UY`>1Kn^`X;mkKI0q@5wyYTEn8kcp&7_BuqA)X(h|haO-WY^<lB??-JCNChv&sP79NT?i<^Q!irqk<CDU@Go0-|YHjED1)ooh9{LVX`fTufenVpwUoI$fFP$PsH_R0OQ{ttgR0?#u+A`iZJ8l~ZI7TZY;R22QC{E-}W!SfSa-i;dWjEUYKBbW#+s7G14dSCMW%fE76;93=qww5Qn1o6~snCTj02qBa1`@Ni@tdozP1&06iivcH0?i1#3A!Gy=GO?3Cy2ZB|w<u=B~w-xjvNmEr2&UZ8T!OEgRdlpJ)n)od4gmro*)O!TG$4J_3ZfEviIIh+rHn9iRP()HhQyw{qyR6gPwwf1{EBysKJ1bbzJ$3Iu<ow`0DxH3&FAYp+fk-X5d;93>WGAIngd8j5#geEI=&mAXO5jq5xxtEgN?J5{Yqa4QJJ1?@?Et{SA-%PJD@;Dw5$xVIM`=DK*>txk@!cw}Q^37u>9E*Ycw$|<cPR}s%?wr&Msxl?S>si77!FaZxn9M707_(>Dm@|%^yu(=rvTcE!thS0Lu}-e9AKxv-`XNx8)6>v2yT3#@Lu_aM?ov6hV^G}JVG3SF<gvKBYLS<|8?Bod|(;&a*$|hfto_6-~Y3Wc;1DuftQN*00|y8#o7VGPXp81{3kL%76`*t@j-<F=;!A>)D#N5VIAvC!Pp&+W3|)U{vC)_ep<?20+P8_($P+ygPf%}0`X<-L%b=-j|;tq5cZ!E0TtYBp=e6bZGRlL+BG?>Le8oXY}-TN0<n79x}g&(kRX0ds|mQQ5iOHBAwvq8$Zud~<e?qA?gH1Qnrz%9fdbO$@yRlCZcs;vuvr|vgp>4zY@GP^*gBxjezH_~aw-1>cE(+L1Jp%tic9wYLYTcrt&z76x~ZwE$EYtQ5z<w~Rq5;xj}dn9N*c7nrb&-jSN-E+T%fp$l#EHdRpFZl9Zvh4y5~1^b)6Uhj}LawCheE(^QX%3&QL(!4paU6%r~I3_rmR&uQ%!vd{t#^NDf>U185?zps;Qt1J!a29`zU`rb2}|_t>h%3pJ(^thMBHWq{BiV;eKfc<>jL$N_V48vCn;7&N<cUuRGlLw+N!4S(B{M>NipaK_52OIh-T@`WTmL`48GBECBk!gU>y>xYPRUh)K}M!@2e1#7XZ>>6qh%czFD32`aBW;?3!6O9OXU$3IB?s_OoWGOpUm8(ea^H>`yL<d1aH84=;h5DUwMTGu163hwU)Z(c@`Mnx-94};^6oJI0!X3DZ>8cMzj3>1m9za$wxwX~hnB_Fgt76O9W&ofvcZ$vP!fUYyCd~Obh21MbrL^d@MnAX`n5U0YRf#QHv}HF7e;3QB@=WU5=JrP8!iZ?VMB@bTbs5SaoV;~UC{lk%1&ykykwKBQ#3lsQ=bqH8Pwql|mg^9@>QFjKNinT?v&i%!sf7~aUYsupAskCOkwzI-!3d~eKQoHM;C34I^=8`(&n(2s5*mbt`foO4fnA94wiTO2Qd|FN()i@3kv*LrOx;Lt>}S4EwHceqWQ_gVnWdOZ>X3SSLJ^CC`?G(F1(uxz;8!_+8Oh!=+=k!?K#<lxMe}|={D`(`wIRu(DpH>jzk-D9RAQ@KJ_oC@TqlRp)Q((P=;8LoNH4_YcZl-P-g2SaxHtCO(QbEPg|j@jPzJlZNweNn)e6Zk)&jSJ7z?{ScFFvI88Jt%KpjzXd3@hd?H-{v;HCCAp=)WPl^Vavd$CgLM&L7YYpxJb@j-#P=)}s*akSh3hXdjZ%kwOj#-e@Nwlc;AU?uI#Z6X)Y*`juX<o%oazhZH0CdG_Ngne=7UDG}W1E?-AHzE!{rDQY$fW{kFW5^&VkIQu#gA9n0Skyq>u1R@U0=hV?)qL*0r^7U)R+)3a%I>gG$aLvVOnR7I%?|pW6;DImsZTSJ48AN~a56)@ENnV}Y>UKgkNDMzw@A7Mb4?W~hA8*%n~-GYifMXECp(z~G!%q+F35M&t1|5D80^Y<$eNrQetZ?m#)8J{i|yZO!n6rHvn*9E7RJ+g_z>j2X(Cl8xX8u><_=el2Mg)}h{l7iHRHipkY_m3PgX4Rz$4hd=+E4~bpLt(rWFeAA(Ft|3{wXxT>BANT?-$j9{~lBgd!v1&AB6mL<;<o*I~;Nwi##x;xF}dB`55Es;QHw)x(n#k94e7wt13siVvK|>*w-sjF@6y(dzqnzMo*%!6EXdJ<r%Mu(bvA9O){F-w{a}5iBX=uSC3L&|1?$w^f8Un_`DQQNNL*Wwd5_fd-U9;`50$>Snnm|633g(IXfzMR>>Z^}HHjoEahAV#(?SDg5}Pv1#^Mf!&DIlTu*|TChTPTLRt<^~4JRtX95jO3VvB)Plk4yk3cC>YATAwp_nAA~Dg=!60eDBKMv8JASYa?sP=2&7y0cpXG49HSCx&bi2mehRLT{auXd3-!=TA@hlLM`tvZuFil9ZY<}%TovK24LZw1SGXKR?brWJFpVri~R-G?hbMZUjRNw>Ji4WTLw80^21}rt+@$1Bew4UYq{g0?IZ^^z2WBb<8S-?|3nfeGrZ35LeAXRM*C$iFMXi1gY?y|(r@kBkw?==I}+QY-@ZX*4bfGs=#i#2q!&59hu?Pd}84`3>h>l#D31Agd5GyA<`c?dP{dR^3??T>e93IqmQz`Dr~fPAu=;k#u`YphQb<;qrVD`W5gDaI~C<`M_6mrjdGsmISL_=5<=OieCLXp2(Xpi~EFobYFT<<8gzeKJvr#!{N)lX9;7UDKOGyqOv0dq+;BN|5>k55bcHHo-h~=Jd0-M~s&THesM;aT&<4b-!H-crp|IZnkc={?x(Bg1L3q$E{Oez#<r}b$4$k=mhoiD|#c&78=QcHCeedi*D5R>NK~e!r%)PweU^Y5;fDX$~4>Ir2-JO?>w7yUOZ3>t=t$FK&{1|L8iHvcul|f?ICceAu#iMYoVIz*opu%;!t)9`br?h?$1xjjW2Ws7qQ5y({ML6fV)Z;=s;k?4h$?HrE*FutAP=}U^%3Ocw8fqY{jw$>1x&tD^Ld@-2zq7y>IwYdk%8)e77oMSz4N8a~MM6V3%>$ZVk~a)06rRTrv%O&EB!uCJY>uBc&43^}{c$C3KI}g<v)zMPS5V1)$V0r}EwyhohMrYD*sOkj?Xwe={Uv-_f|KE8HI-VgIA-5mh745ZEEE9TlbGcPqk!eDfa$h<DZMY#>$vH_C12?O60J(C>n_9<iYW<BuK>Dzkux{2MyS6%Oi!FzrW-aoM_rBJkQ2v;O^yC`K*G7R<-_2{2M>561sT!!;=}B7+Q}qH+~2z|r1Pp6asJ1M>>mbJizhUjy_EpyJ8o-RQQ{f_IUWF#Xz$xlz5B+^{<&;_Pdl{TdF#N4N9WiS7J~8rX%XPD(9YbZo}XS050=j5FU-ABWK_?HM3NH3;k%Yh0Ml_O|XxBXLyQ5XsyDU9@Txdl5rf(sLndIMeIa#&5>bI4Gy;j$BDiQMqbXTJVWRhTQd~WfL{PpSR+f5%+#rd8i{5vRvanyGJnfHGGfnI|d;$OQP7H)X?<pjf5&>k5-4~faQ$o@nvF)Cl`aPuvRVV!XK#E5+nOyr&tQTv-J1X?JO$}6&bf(cSi~%obwN9V-6;f&(Ulj`{#8mQ`}dE%vdi{Y2PdBAi7sM$|&kpc^Pqu*}I(Eg&7(*C2xM5B#DNo@}L(~f{mLsQzqZb;fJL(;s|y}gxjg|xQVu`fUn<j{<HYIEK1%}x+z9+B{AS>LklV<#eJp@HqWvjpB4(M0SzH;-|)pG>>OD%qH<+?{+4e-s%F%SgSm8Dlj=)VXVoGjtp}mHYBH}aP29|f&4Bwr76IA8#&50#yLuSaaj(qO<hx$JLxl;Feb-jcxYx6m6uhBMy>a$kr?W!yJ6O}q>(z|r(Et-|xjaA1(?h;I!jCp0aSxu-D!EyzGRSh?Y5m(nf0)gNK&z0%?@l07EV3%E8?0|O8`l<w1BmqIh6_Fnjc5>b!})z1uvCWUB%2s*atMcV)U1{gNa!#?H^ZH+y>797#Pq6?FmT~o^D@coQRcbl$vl}IF*BIyFpJysmPt@FKn~voTJpEBl!Lb`#Mqy5){b++y_;mSeg?&zB#&4O$>enPT31Ce*aZqJb5~6;tLb<}(n)9JrxN88loyF8%Pf8=vnu9!TDbZK->~EYGT1_GBwRR+HK5aWeGBbS6`8Gx9z;SLCr_?@VPid;Z9cy>1KlQr!E2c<_Ak`DTn%LSj7pUpr3e2s@V^0^t<sNimNseb2!v+}_ycT8Q>&Ltx9sXh-NsM(X-g3QFAP`i*PXPsn4(|I5@~E01N5PPlo)al+bb*FuLnDKs})SW<tBY)T+41GMaho>&CTkvQepblqwt2-lPLjU=>XGdnf}?!h~F^yHR$X{8<M#I<6d0F(~iy)K7nyyT7#GSf`mJCu!ohim-_UrW(Fkfk2`(SDk))a_T8=;g|N+{e3>w?0G>PSnM$BJ$g<5~29M4pM6M9>T-1VxQ(<u2?My6yC^^KJk?6fU(bZK=4snN1Bn3WvstELo2(kzg#P(W|;%T2m&30%c3`sp22@qc#xk0=J{);w*;-^f_ofl-#!5ZmODT<S_>eqAKW$np%9Z7P%sw7@Hqq6ju9R;qa$2f*>(hr3#D%+hV=EuBG>k7@zIngnKGI|>5nF%%vqAXfVfPj@s_t!91(*$gvP-4qmu{GQ$zbF*V<WL}kJ8jr`q(`|dk>_6*8i`^pAPwc4r3_^cGmq{Lxi@3aW}gKsyf%%B0=)CK&Hai~?29@lyAJRQa4H_ky8>TyLj3Dgayn~oT#G@03|gX$sQuE4zg%U5+LLff{RErF!KKgcH=!K`sif#C6)^@C39?*pD^~d9xgfD=;UBs;{yG#|!liOpK(6XrIJa@n!~lM_(WPP!?1>w%^fG&r8>I;rhTE{>2As4ZVpOF7u~N!<J$j<;iVkxiX?iiK)!T-O87?7V@D^v42aR^y6h-(u1%;j}NFZGu9;RP_-m;dzZqd^j(BZrT_EH%n!hz1(nJvI8U{K22v+>+gfaVHWvly)mf1WLdL7i0(Jb$!EWiT!Yw_6LiE-AADSwj1V_PW49l)QeFLF0*8*X1@=cE2u=MsBaT)qnh%?EDdpioaV$g~0I56x*vchh!v8h^fFhj%>xqh~kc@8#qHxq=~0RwFufeYENYKiiN|(%MML>L-Mh;C3z5?J-J^z64&lk1oJrbbNns%-zb3s<tsA4&JWvtWIlN?ZJtFk&^z4zZx2s4j(C#w-aUni7T@ax7<h^Rl9OkO8gM5#Ckl~x2R6cAb4JSJb~>CK#SVIaw2)f{MR$vBukbC|&rRejw2;D~x5pa+<7LtJ_q@wE0rXn|wl}afAd_<dOo1DSYCy@NXu`@2sTAe0-~Qob%d*b3GS!{Uzj+pY-MW#GE%xPkR9__p1P+A-0-pe+0HOdFbHYdY$8t={Z{)c|42My;+peX*zrXZ@1&M?NhkagkU6tg#_(9Lz|JJnYc}?Ry=i-l_wVmVd>A`mGnRQ2Yy#jwAYnG#8IQ{+IAJ$D}Q*;F>{SW~)Y6aPyg8!V=l0@$!AUxqC#Q;XXYFW9IK)irXmoE?lbYn&TW8GdecF~&Fzjq~hOo@uh{E#;=LelCA3W&L;3QP*=6T~G_%@{F7T}dyBf%tU<6p#8szcia9`y2GpVLv+fFOTpKrS$I0@ACjoNKzoSpZb&+z$RQO$LJ0`8l&y47MDYw4yoj;j1NmJ@6-+wBgfY84YlXW*9b$fB?KwWm_+h=`g!s~Mc;}1Gkjs7tl8FgzIUYx>j&e8E(k*uIam5X?<xBwADzQL%27MYQoJ}?sTf3-BBin{*3{^)sCHFO#XzrDziNXi1VK_5ejchh07ha>i6BH(W;;8YbY(PUu}#w^gfrFl=Cs~iIROLM4@zofoW`W)=M42e<aL_c(cK-|sjIsw?P~LPMd)<4tbOp!DU|xp&$DfL>wG%C&(x8-?40J^8GJPQq-ki`wi(=fxea4{=lqYkjA$*ZMzv;$1=&;TnY)9lDE%#CoMD+cvd^>~fM4tvh5C&VrqFc(RL=ey;bEMy0LST1Nc`(<kRUm-xzNWv!=7dEZrp>bZpa)<e$BXnug1DJVa~5uXGRHc8m@K}Evr3VSsO-UF6&sF#*MS}^%|`OLr;HPIKW8u2Wo?yZD@4Y1GPB2vx2gZ&k^<<xwR?EQ8sRQOMcmxH}8ntuylL06zb&K$)lma+Njy6DN*kSt=8x+z1xmrqPJT0pk*OO_pddN%c%5vXKes;FaR7lJRT2<1OjP5OVV_%4`d+*&&ZO5$U^2IaTqeh@d(bK3^S4-qJShAC}C8RQ3ON2VTX$Yzv}?MHGE$*Wi9nl5*DZp%w>VFFfBe#QJ8h$n0!T@Z3y&!jy!V5u9k=~=a%)ckNOa|{u()1&f9~h968p39C8Dlm+S@_$+<+syYpf~?hUEHj)6QlU~pC`#%2a{K_xT~909DgkU%#k<jE1O3Scb+P24e(%KP9d%YyzoYbMRE&Ud^Yh0`nzt2vHtU#my~Z5W_`e0sO`P{-Z;az++1f{KuUzV^EB;)MK+gB&PZvl6==_?J&67e}AZse<XumiT%wUVI@yI;)QLRpK?61&>qCW1~6*1?ZrNBP^zBu3g;&!G}EuND>t&56A5zbY{z|0^XCdfvZ^xc^U7NQWyVNwQGV^(_xSu7KxxM1=XTNM51w1N_9friZT!w205Jdf?81Ns*`oD_U#}@n=`T$Q_N<WT@+!?Qi_$CgOL+|{kB<HwLulUJE#Wciri7i#QOs{P9F06yowt-6d9jtqd2-X6f+SFoRN3S;Xj_9*85+?x6zGI@fxMUjKMxen)5Gey{ZRt*?Ci6^i9FmYX-fAmh5Irn`flgM7YRuWA9}r!Gg{Q*4I4hZepw0U&85FrUONjy}ZQnb9w#PERnkfE6$>2!y|}E6_CF7s_SrQHLo|JQKVXQ7}b)-m~YxbZK(EP7B1C3$KOgO(N2Rd93B?)zZrwF=KLO)xkKC8$6#9M7+=$Ex0es=et$lhgSD0?<QoEM>!Q<`21Y80u%bw{%0>b6-42{{c6cB>%{%!al*J(acQ8<wMwLk$|L!MOlcQm9pCS+fM=b(q5ZlfFjzA8AF?*y@;PtRj&CHuxrsKojUOz-BlAb{yq#1Un@-~bc+Q72<qMfFj?^US&PaRE@0#!&1tL7TX;gzGf$Ey4iXYL$O75Dy`(asCHl*;0HVCAcjXeUy+4Tl0OA$YUY88k>LQD5w=7Z;gzujAZl)<U+yGOvy<M1$^-QC19a7)3qg#lfv-b^i&GSb&>&BzEyX-kkWeM`{K(jzJ48SuA^>5qR->BWxGd@2MR2vb*#|l6*W!76gSlw>50rEjgJF_(za|43J#-!LQs~4w1aNh5r*c5d7`HTxM3>slZJl^T;EP=W29!^MG}vyJ&pGF%fn{f@<L;bHpZ*ZL&T4{#FZ9`p)5-NUz%MfZEa6qqT7T>E||R+lsWY7-&@-7(dch_q5dDC#ES4bQqx^!Wt{`(GYhbM=F+ASy_`QiZcaR1p=&Pphy;Av`4bnMQ8r+(lnq@0-?)ko6iq`grumFx&N3W1bNogr-?w747ITx7EHt6Is1l2=pXq>Y4H3yr;&1aJ7#1qzfv^c+MFf-)F+yuIUgged&a(88nr3cHG_R#^nZaR)Nfj{Kb&o)`UioLaVo@oMt1s#D0Ud~OT=FacbLt!hh4L?Xq$70Dtl|30Wo3mG~j}K|4YHQf60Hi3-JL1E?Q;1;A#V0W`FsC)Za;U4N8Fx^YMUv%slRct+d^nH{rJg=SUW5F6)Ll;B*#@LL?x#_)(mA=f#m(%KNZ0?tsYAz+ocsKsI8VsA?{!PXS&;^AP$^07xLGoJH)nSKwJo+zqs>$_J{0+$*6s0yG^^M2zf4J06HW!c7`NhAzWYsnu}m)L$CXS2cuv(e}c5S{iN3*;L<Xt3SsGc!Hm6yZ(U4mh`X#uZoo0GvYwF#tJxtgJgf|lxlFMwVN8l0$bpqaH*pHU&rD!mj(SHQxrb?3A?0Q@`t4?lxP}J)~t0_Gum1u8fvDP7w<v*EFK3gH4(9^@()>79Ynq}BF`(`{>*z>3eitHe;ce=KvPhrX7K1s7iU{bo!?H&B6i<*V^4CNqY)zd3mE3Hvi~Wjg6?xd<n=8UA2VObo8X!REBalAy+bV)wEYf4i+y6)S36aa3>o&sza(VjTlfa&Yb&&MGP;sswq4z4WvfW($Y8abGE&@R7RTJ~QV!F6zBhO9FMb{txRT{WQsm>CJWEpkJq$O!+#U`cWr*X$)HKkQ5JhYcq1w>}&NJ8ZER8Rk&`PW*K^FFpYx?1FLzlevQS#O-V?-ku0-;P2Egzl*=;*P=?3Ez9y*)<(2{2;xp}`M%|4Al$`EacBy~*k<L6V%Mgfib?#=?BwM3wpT*vb5P_($w=E|h!u<nf%MGs6c7f>aseG>U<^N&b>Wf6|2GCZax$-k5e`>q5GBH(W5oPWhS(-<vpPqiP&x@@ncWAaGSW^cjm4GQP<4rXYcP{0c%s$P}LJ;IgQEHEEj<5(GHE?N)Q9x+x@M`yP}6RZ2E2D7GfFjYrTLqqUd_*rny2RumP@fp^Z=B0qw_7??;`A<F%>aG{?-eIadhyDwt^-OXZ*(e@Bg8r5v<&xyqUX4F-M2}Vyzk3pFM)_86AUKJHlmJ?<psgn^=u3l#i6cfKsH_Rjp+RErGP7G|5W1?z4h1hfh(3}~bW73&!<;f@UOm-urFI9ktHl6)xX*5L6WUNl^TK}^2rMvIGwTRz2()vQsgW@eZAzbShL?YNO?`8~8*bVr1+Q3UPn`i^jM_gJMKF|{9hGf}j(g0?`Jj|$CnV4g&c(+Cq1SlEJTDd71H`<~@7t|wN*p3x^mT)~1(yuRzO?mP!8;bwJrt0wC(cKW)AfXVFS}?x+koKTJ9-4|n$UE50XKJoRN|S5;5?XR^8$cIw0$FuJ9W|^p@<p97p#lg^M}wbRuK+sULk1<Vq;sjXqLr#ed}Re_mB@t4VMm7kbs<-rpd2iXo5-U9N5NgHndMxykOe9YWhsD|Z6_GvPN-~Blm~QuL&xz`IG5x+KocDSCefOm&9Fu}IW)*n)qdsfHgc_Ia=2}*$zVV#IJP$%-A=<HuIhC7OMksta(sl3zoZO-YW&*Sxo|`e`oGy6l6--}nEx|X;N|~vlwR5QXJdJJ9(tt)(rOkz0?PbpD1xo4#fj+3rVbH-8`dEr+yqi503+{`2*ZF`;_~6jo<pS3PTM&KFft`hfL0_L63EamgRvx|VFkZvlsH5i0?3sG0R(!Bn(P21^*l|7uF8n0Q|h8g^$pDbP~V^|YKUKMz82SP28OmWt!6ukV}g9$5m~yLK_@c?=SFh~C8M#oon~GzLYBBB9-5aDi{_z3$Yklx$&64>Ine;-3?-?WwCxTHZhC<Z;~p?nQzCpx?=<<&GOAvx$r!vS?67Nm(A|$zip_{}d7Fh^xJ2%}z`^%;m&w6(U4Mwy4M-cEgvIiHPy$bbs(33{HUHEgA&Yf`9R3;gl%d3{lFm~xKs;i<T7z9`%kV>`52(X>9o<aoc|HCtp+1Hq|EKERxxN(da85gEG{l9<8VyH5;uy-WYJQLNu&0n3(7*dJn}}97&;*b1Sni2HS-|H50{z&C!BAQ{+j@XmgN&^=?KG<+3U=Jep67wZU%ZYVmd}TCNdZf(Pw5eh_2hM~mZeAsg47nG`6K*n{d@jGj84yOL#Le)fGVjMWrc7kLsG^9a(?F*3L~Q6ySyDX<1jB4b6uHiFz+TKGEks^$H+j5=Q+P~5)T@G#An_y1>w@Mp~wA7`@UoKvch4Kdh8;{io=qhAxBHraDrhu($*Ga{Ov?OXr+q0J@>c7V~rP_5aDQMQ9l^0`20X~t|APJBX=bqao?Q^=(2V$O&H@$m}fN3%rJ#$p@sDp-t16=9!Yy>S?=gU5MRfUDt^eqZK?~gYuHOlXI=9jQNG0~##G6Vy(c4icsPV+grg*9!%XQ}h~H(Wm@F2w&$Yn*R0N}BQSS+^u(_CPH9Suf9ColaF~_)#*Q9-Y7JEGl@Wd?yMH@XTLUgO?F$D^m#kC&?9eFoiL1*bIx5^db3PVl~WD)PY8=)ofO^IoTo`E-+C}-ShkRgp#Mcp>hCr{nhQlF0?>N3%}DkvR`RgAKrdvB9mln!8)h{r@^;6hT5-klp#c;RXTcvpnHOaH``g|M*ejfW;(!LLyW-d+uiM<U-zW5MQ-VZlg<QM5NkAj+e5L)_IMpv$;}=g|R52YeT^(WzF53Nd6Fj=(BWP7%&><Iv1tW=b#ANh`o4Bc>WdIA&O>9Hs-xowAV|&EqfKS-%!yZdbdz3vRLeucg2wxEL66UNyEw<Ts9<<y8Uu@s(}su9POsqzKu(pe*u__Q_1FFFDdPDS)(DI)JFp%eX9H8H0@N{|9u`v3~2qqZNl#U=%jpc-_OW<Pkc+=4b5<y!pYg#?cs%r>V>UlnRS5wE3K2%W)jOF4xYNR3Ye8S>@Cf+jofG9IV>SOM!zu=t4nE^%~$FN!x>m8^YXF^rpw-=;vw7ZaZPf^j$hvL3P@m{V`J*3(UH5$mw)Ii}M0kxt?`$lu*V<+?gnhhN65LyaQ$_?N}(4L8-K+MJa!T)M^GK3I7CFoL>W!`=veCO)^mAUpkZ<+fWb707pB&Lw$M1kM<!#3GgNXUFsRpA95IWQgs99aKcrrK^5=<`$ycqtzEfyiu*)%N<nrF8xq00+OAOFQ6fmp9wGCnv!N^wuB-~xhbxxbFSVPUfU(v@t*dkS;I*G(r5GQmF*uMzi-8x$a+Pl9?5+KN(|47@kC&t`b@_LL%*07i0gIw=vdhgf;2Ohey8swP5fv!9%PUom%`4EHM7{TAjhu#OJ4Tj)DPb^BQ^%V6A?>_)vjBTM_C2D<t|eHR7UK*$V(5ZhJe$Ze>;ewO;Fa=lbU#A(2p8ovE6NIL2I`hDpl@lOF}J|dIQ;|1xC{czGtYYkWm@{kG^e0bW4gm*1;uPKIykR6Ok-406GOr=&l=`;BqqnS^1)Ozgc*W{mm*;spE&OS*^A%aEgDhqi)xBb%mn}<U4Hlgo&{tQ#vOPEyiqTAWM}#gQLW?frG^vla^pD8)x(RP0!u?<cpT8TW2#=bKBr8IJ~)v`Z%s|KaukJ2?^!849L6rYj%5tNGO^g|L7PgkwGe)-XwZR1rA1ejs$hFTCkL#fh`HDS_!4%)1BiS?0N-DHEhj%Au&Ir%e#qRclAtkAq4!oI@f>Q@&dRq3oE+qOM`ZfrAAu-YV`Z*T{$F`nw_aFd>fQToJ8@|T2dglWgdyR%9wxFYVVurMHDb}YRzH<m$4i*Zc2{m%T&zCfPc~t)DX7JgD#io~k)@Et5Nw-QH6Tw-k~@TCjWT#TOf*3;sf&H%lldQIhP-U5{~)(+?hMDiuu{^6rpLqLkc-;W&`cI-8y>QPiwrs!LuncOp-sr6cGx*h$qLL{L)~MODW;#7tfmnKVY(SFUE*!u!<Br`kAakuub`Mpm<420*-Z@wfW(=VJ1YowT!a^vbB^a4(lFn`3N}8tJAf4&%N4mGD=;aum@h*uhuHBrM-=4MI446KqyYBiFhH8Ymih(F!Y^O_g1%I>oxoK|ZpaQb`I1^jC}iYbM)l}3xo^Cj5@%1slWO2szjk)7^w%<<)Ig3mx-F_svC+NC|8rWmCxRpz;z)~&0g5C9kZ1zziU(w2YGijdCmmHlj6}#&X1Qv-#0ewhgSx>XZ$)k}YvFbEI&5;?uiNZV<H>?6=^cifG8h^JGXETc2<%1`u>K?1+0J*=lvD%}d(Fe(QOnjYB=zz_SY>Jb<C-oAJcplz(!M<r3OEA~^O?!6z^Pkmo=5i(whrb_ci+G4LTO((7-y6rN?-;|rzADS=Z<c{#WEs3cb{<*!_R1eqZT9{rlcOrxk0NU!3?33!eaDUwHkGYHt14I<P8~@9Mb!HFX`}Bv%cw4zXpin|8C3y0B&e^>=@SFf&+x9{AoH<rBf)H#8)QR=b=T?)<J&{R0?`e1h_CF;2sTWm5m?8$=V9lY{BT&>4sYryC57UFS2MKkjF6d5rGBu$w!YaHJX#fLkcOjs0Z}yfPHo?JD2NDQL+wp(NGAg8&WCAqAqh#m#TEn9mq>5!n~pcGn|eF<#%x(^1#V4Q)(5UOq<P|kYb2`k`JC5T8@psHdyo(MVZA(%pvrwcu0f?xvy`;RxEU43LCgAWJhOR-dGmP#ReF6OFMA2?35o|vYXpVoh~Xdegi@4Sc~IEwOk>3qe~6{dj4q;%{I<(<Uw&nPnltl3>?>|O(lV*--_(O%F8^rE;+FE!l0%hD_mBN7%tw%F{bU$TQ^=uTd{ArdI>m)4%4pWE(bK4CD^x<#zjH9A}3m=kHi!VD}}p__eK}iWbX>(pm391LwkeFv*cR^2g-{GgFj&!A$5D;xDs4Y<Q2%9qG;P=DJv`M(<!gDl)0+4jLTF?Cwdn~q^?Y)**6!--?h3iBy1mtQzXmuWnF!oL!4A9mZIxMA_i7mLKNlr%HTe1B*N+mz(OM~IJhk@xaMHSalm~OvCZ{$FA&bUN8*|0!zG4v1XXdy&+gUkhRNDWE(a@K+B%3d<P0V==)cMH>d7pISa;5J$L_=+?r%X&6WW1@44(537*p;Dm!rTbG2%zVz0uoUq`v|zPp*Kt9Uf(N3^fJ*6m+!^=++cdx=&^v?wlb7A#8uO->B1MglenyuntIQV?q6U5q|(|z+C_*K=WRwe@~6;v%*y@yNH-$!F@U@CitZnfGAckI!Gae{r@^Eo7I~K+;`yNmo1<#L|wT%e#i=Zqcsdjj>GBQTKqqeKtYIZ+OB54_tyBYuLMCl1gHvy@S$#fhAJ0aaQ1666Ja~h(tUFa7AD`Kic=2@y<Len3jDqf!@DBreQvFw)p;4J@0X27@U!Z;gsElI5By{r(EpRlvp|8!rP~z{4*aWXD8!mco@bje@WP+$CLWNFmdHmFO8!h^%-z=pp|W=?;k|Yov_N^*tRtOXISf2yiT%7;_{1S-(oo|i(*WvNEq}xA+QX<2+Cbxtb8`$ZaCNC~8?c6x0uRm=o7Gd#k+}#1^3sChm0)v3%MGk6l?Q%yJk>kd2}%XXoN<9lKlL!i>i^?F6!;xYh&@&F%zPeu=e<M?A8!QEHeScI9EIvxNOpsS){3g@0m!CE>Sx()5_}-<lAaO`tJ`0Y>WSbQp)0RaP5y+{#t0FiHV=Qo+Tn>M$rt=nU0*=;kzd%XUOzH%FMsVgk)H9R^LA^wku9wu^ICGP64?kEJmN-oE4p?G+ZPeqkc(233JQe#hfFR2Q%#jq&aw^xesZoCvIDv7Sq({=((7_fBm0)jAxqZ^Cdh5e))Vx&Lqqbk_n@PV$-`tHWQt6i{+rzzy`nXhU7uAH>5&|Y`(tHuA<L<+xrfCG5eC@d3S_g$2W6mDlnIA%i0%_20P0480_|@)$JxO2hM@1cV1q5)^A0?$>4Fr(H!OAWnpA6IB4FGnfzdMl^S_oh3mqK(>g2d?BQHugEg0;6xU!4uC~?<U$zM6%yOQ(qORq>3rFe5iry{HQ#AM0yhyv<-TEk6e+5sWbK%?A<152om%pEWiw&v?@yR=JBKv?84Gi#@781Q2`P#8=9lZ%2lKwD~%!^t-8R@-_EXQZ@ZXeRIHOA{`suqUul%jBMo5zue~*NB}N;}bYVtc2@NxYc>Nth$<HDcN#zAnbV~&c)+>*od2Jc5wNCT}6=VXA7e_ECuUr7(Fh5M$h=F$fhdjs&LPvfkdK$DrR#j`j$$216JgV;;NV(Ajv<w_NIp^`!AtcoV0Fkt~2f&B(+1xujYk#PN^cNb=q{d#y^4&BjT2DVWZN%zylu(jv_g*-$soI53`K)xV2hyz5=j%3UL8X;ppO7m6#kl0BPRT;NmQhYK#(EUBFQ3p<ool7_Vq0q+rl+U_=5z<{<<A68Kw+KO=cE9M!;%eO66CJp*#v`v4foeU@YITg8XWO+T7vWz)Fk47zSm!l<@%51%Q+?U!BHgi+tN-6YviuaE3*%>Z%Th;oZNCF)G_KZNJ|Eu51PwL_KL+e$Y4t$LNW$FqYmRokHvt+!1;3Qo$^K}^5n!Frn`#snS)r;jl@!)9nf;;2xFMX4n)<)<^f>lyrF1g{ks9~ED_puix23qUKwu9`FAty!ewoyPjY1FGH0$B(;lg85!a^D)QmrH~<lK~gJo-$}U$`7~)5WWxj-E>Yyi0&A4~rOOuqniT(YC@gfGrgbYx|DWweBD<uesU=9!8rcQlV}t_WIg^nT6TE8-VCpwy0Ob?H$l3Bg!sEApYVjl!`Vkd0q8UJ5q{GbvHH4SU>AsvKfWF!)WOpJD`0Bw#5!8eB?&()ff!RFM*Tid^GX>)zR(q2vQ|QKGelTQJA7yqg=dg+2YMvU-0M~NaG|4c@Sr_ivd@z9fp?EW0j)a?v_mjNj_ejXA33v4-hl6xaUQyhWK{fravnLa}iBuU!H-ao?7;XEdmQqC7SX?f>jy5INm{*>HbR(hu(#ttWyHFjdlFWpFt!+rl1v`Maox;IkkEGG|Ck<@qV{9(_qL6DSBt^?h&<QjQpduCp8U2woGS=$WL*Myw&#GW!0tX2)4PMhOC#UO$>N-v3*vuYvLUc+0^sCCokcMd3B;JuXJorOy7|#&`IYmN`n9d1IpGZ-<$BL_2HCPNy*5Cj+$+NSO#7OL~zC)3%^I}q>UR;(W1N`a}_@N9#5mCgAk_s37i7UsNZz#a-J&Yht1yc-QZDG7g(}6z@F)C2CR3-+J$TxWCX)gH3OiG^C91j~~D-X6SG4ieZ*GktMf69=B1D&Z@Q5=Z)+iKv>ahngp@T42&UjYYeBX|+xAGkSL8xVhituNO^9c!7Iuw}62EJZ`E2*K)mLGWd*E235CDoeNE*Mzj$7oho}8qJsGQ8fSIrSb_HIIg;LuFo<$#<c-^yF!E~&0ivQ3<KTApq4)w59(raJz*q3>&5tR#R&0+btWe-+X#Q@WP5S+w2%9wFjauH>l&EMeMOHIoQk0!R#gmVdI=5$T%6!VcMy(#%Nl#;=xdB`G_DBf4QqD}y2~>1y&4@lEj(Au@Pxam4kXql0M$kLx<1Bf>=dQ2|DNSrQ0@iZprG}dX_>t;v$x#y<8%txyYydh`{|9XHy4BMZ!ZMEtR)#7KCM897oxXoWyVEH!`~pNH@v){Fjjni@<sqNj?nhyTN%|R@`L9Y;=_9eS*6e-Cucw3JD?H~x@2K+0^K?XlA8vu06B+X3m!Bli6Zi)JMxhV3Tfh3;!%`U>=D{zPnfVLBy&h9^tDwtJ5YSvbc1{O)<tFYU2i|T=Fc>^nm?49n)JsP&gv|<nCz0%XLrdG;{ZkqpfX0W6nK(|&#AVdKltMdWkY(!*Rnq4p6CDZ?4x$b0QGI{Q1=(1c7LLjZR+WS@Cy%Bi7*<rdO4is`qFl%Z}ng~r(1ttbG>)Q@QQQyY$(u)2g={7g}2y7nq}}He~zFD%Us(9JmBuS01MGhZ$7^_l`q5ua8nq4Ai<yn;G^BI6R;h7qr0()tGSS-=aYXnDwJ?(b4EbA)*`dRBjTawxp2Mf)2%vGhbRBi#D6A^95WM!XBe*8ony5*-q^Dao<33P>Ro!XWWl{&>_@=<?7MVoKClWK8gS>kzh0b0ml`6G1i7ttx=jW^xdzDgvSyk86P7q=ok!_z?TSwi=z%h&MZ`)wvl~;5SCf6g*|=?>&8P%QzKD&Go7c`P6HBHL$_f~t6kastF<#8Fz$F*_{HVyxYZA(_W!)5ol|%{=twF7U4vX3gBaGQJUeyxNzNqP4S_{C_gGK#{Z2YW({KV7bU<Zl}nS3q{DvogpC@xj!y&LN)gT)+Tv$cq&B1FV+hMsIXoYv78;S^3SmOsX%&s<yUGdvlzmo#6z8z(5Y-iNU^1Ge0Mh|S>$w=~SI@3_36ph0AKK_U|m>SAZa<9`mXpx&xnL<jqQK^qHmVhZ!9f2{y+jJuomC%c5t_n@5)FTN>C9IqnUX~PCX|DW*zoa*o>o&gcx7&USqj<{x}f~~JGXEiKk=-{8;-|dEB7+$a-C@j0i)WHE7oTBym2RKQgBEqWOycx8JoJmW39d@r4&MP}V@fu^Su#_6IafMI8IwQ?IpJcLz?m3#afrD6m2swGmd#jiI@*%?h`=A|=)+(speBfaVSrE;>mFn0BZ6#hy5`>yb5-km$;U0hj8sK}-K}Lm`(B=-kO&oYvJ|`GeUhZauw64D1j-6ddkJ4jN3JHcEMA<YjiJWm}MEPo(!t~4d4sG(08wQPpQU`8Dp5_Nhhlj7F7GE-wjx@z|A8L~g>*6L3?e^lC+cMd7_^eJG0Vz*=OLR0$%~aJ!?_X3!`VQ=a)m|pp=;`PC>OmBLz9)UE*5jdQ{;>@ch$?kyBPxS&F3Nn3k+Mt`c4)?ybZ<0e!q*tLOqolXU0P3S3{@~U$j-r}hFQ{-)3!hd;!Mim6?0tj=THVTOwk>k_;tqtP5SmpBLyy|#y_*0ze-_I7lreankQ!AO#Wk~;h`}4ao}~$5-XLug{S+2#NHg+J)=GH2am+ch^gx*=3oOU(@DFmf3#mF5t7$J@2;AhAPrO<f>x9N4YFNn^g)?bK?4W~@bLAe(irT@zquG|q}A5cr4R+!#Q?KiV8&W%3AMCdbHRFmE941RY{oJ6n(L8+piw%(6a5%&OBMTEl;9wUto!qGra3U(X*~Suhb<;@rQ?%a?5F2Gk<(Ww|8bNRcoRy1s(G^Q#;zrGKG`?sQSNa?X1?fM`!I7jZu4ojaNboy$<Z#49YZROC~9CLvDtEN-w}<bVnW;=cjdS&gtuwV>*aVm5Gaw)Kyf_QqxQVqJUi{f0s(gM#i5Z@RMIUE@(J=)n}&<vQq@xW%isd?kl{Y3m*|EDf<FjmZ@;6B%;t7Ep~MsV_@N|l`hU*AM*dpxDHI2Z&%iwG!x<){1XBt0qiLg*@au|EA>tR(wHU<md0l!vX049Di$9$UmS*0&T5gL2BAiGH>G$+V&GaCWv4flf{l_EUIzOmqciXkaOXhZB3^Wn%haWStgz2NKLj{5PF0LWTUyD?8UETm#`1ff#kP$u?C;a)(GA}gIkPUK3tKZ?;GQmQ`Rb5~O?E3?WtRiYhVz8laW#unR&nqyc{uzcO0tY`axt5N>GS?XFEgyVn+>B=SGo%5?ihd{u7k8B0P8TU6__H^bKB5RN{S$>%L0#aFuTX>|&CGpRKp@(RL>Luu<jikTX3}+$6{#<uDqrLotEjySO5O?FBN{!;KKAuFp;(_*(EtMUJOub!H{Vqv9jds!x}Fg$l$^1RFNpVkzA1?_cF_!z9|PI2qjC;h?NFux${Ju~Q)e~>Q{ROnPEr|66X;K)eK9N;pQh~uP-`24>GfrPH+&Rh{qZW9BjBM->#k-rr-Fqvx?!qx?EISKZ^Vl%xwtIPht`@nCNo`@Sb~W}o48me61U*M`Xmq<%@AbAfCh`WR1UN4sS|mK_5YEXhUY-sFW~xjCF@%*4a4tBU~@@Qz05D;X%L?l=%!jnUq^~B-V8h_`W9Zil?Ks0#^Q^-;I4M!IcBdL0Kj9Iu+Zt^Pw%i(E-G(?k(aI~2?BElS0Lq4-HsI0fYp(>o0C`eWGqYdP&j*_LFXEDUmYBTah{r|u@fadp+eeVlfa#&1s3n6T={gUsHvxev#FGa;2DNc{lzfJpKDj_Eb_QN{~E#^%NU=vC@02s81|=3bbThV8f%_^8t}Clrp-mV(oScjB-5<K$y-!Z>_E9?3*UcjS_o3WG4VmQiNZs^m@~S$pIS|wc@bH*wZcf}AJ+GdyQc0L4v1Bxk-!*0A_x(>qE&kjSM&b7@Km{|kNOzL#N&IQW$#K<rnOa*j{5y@h}72VKB?nZF<K8k;!vP_rJfixVyxOjbOnJwU#gMlSO3<TATe$+xcXcbpxsW89-wS(<q;C0^-S)u#11a3oTBr}282oB(y5j#lEkte?n6sThqa(zK|)Jq0O;I+a9!ID1lD;Ff?u-bINBUIj)7eg#F!6e*EvD9TT2Xa=pBmTCC*m1{UlbX!x<~b166ZJY1Wnp|H4DO&l)3RD+`mfumzeWaB|_NAMaDNQyNIy_LJ-g2zY@ftrvOcj<w^#;vpcQjOBHj9}qHn_tM#6w_*|&jaMjqm_{p7bg0@tbeiM$w2!Gy<S1M3NaH~lEGW8`XO=`kJK|3;0&TS#glCyq{H94X0=;F)QesI6AN~OGDLO8i<&mvo=zg}|dWVia#!vm-jjJgi^QsCjPjp4%$$_2%xq3EsT?Bo?CdR;dapuP!tflpiGwfCd6EU+U?_J%1o<H}TEPNCga?7v7Jo?t{i6PSW;z{g(yPQ>m`xJG!x#xSwY?lWOHB2B~pf@52QRDlJeW_3sQ@!7t4disEOeW<QpOQpf;gregK|M-4PVW-wRacSGn*&tEmX6+tQK!ODhtBlMX%~#zoKw`<MRj*!!5*+dzkR%y?HdYxjdknFRmacqPS4H3t0}V?Ha)n9Z(<WL+U34PMHEB01`O`}2}Ews=M}ZyRWgyh1n}1Dqmx(DG6r6N^sY{M5Z`bCB$L|MWsX2zqdX=wk;rB&Y7tnab`y>iw6XzoRDyVJ-EgkKMT^MC316-}dCJ`IuzKHxUPH?%sBNx%x(HHx*0>#MEc}w7F_TUQiMIhj5?PvI`6lRzXeg>p?`x`kBDx9`ga{@C2fzL+;K4^6Bta}%_==G->29PxHo0uHT03%{+=uISosje1rNGS3d<~iyl^S1GjJa0!Yfkdyn=5tKhZ!p(Nx8)=SryrFEvT&9ZPuChkn2Asw~@pTezkOJ08+v_|8Cro&4C@{3?J>=PoP>RQ@C2i)$gwfI(rl{=N=i5hzo>1c%a#dGB38y?!X>J(w^y0wxUeWgbSTHE6#|{jq$h+RWz;$*!eh<(NU(^*Mp?~1rkQpOuFl9aK+z`LsCr8{#P+DH6RyYBLLi>BLw%P!La0Wxfdj^mAXVH`BYei$b9EhxZrF9SZY~Jv9UbZbRym!Cpfp=fJxi?B$T2M>@QH8p%wfu0R}uoD{KJR_M+o!UddPNl-0f+CF_W%^I2apA!Q5N>akH;ng0x^%kQ@bDm&^(<@|$>pbv0B3p&37`!Sbigmr@ngf%W6;S!OlH1A#8R<(ty{yitF){Da{>*~{wfb`sG=%3ouSgSBkJW|w@{TlaAo`6&6;g5L?;)>Aj%ANhn>faQ$$Bgde05v}mO%`w^#y0yg1B6$+{7lb1jGi;R51b$(Ec?Qyn8v~pHyi{rX)~R8KEC4z@GRT{VN!z5%)&_~{o-4A+&daEuj_Q7E^E=VtNtqb`c0WX*&CqxW!VJXqTZUh^GBN1iV8a);o{FT+NH*-`kzljJ^j^$TvBUR-j04ZH2)mD!-pa-!`%gv$grbM)Y_}}p*}>xk=rc3bo9T7swaGY_4*%U<K`ef%h>8!`;33bf{vBLQm_FgH+enP2FDJ9$1cM03|lQ&D@{K>LRjHKjQ2Qp$P$ZJ)8WAx>*u(~_nk|k^PF%d3_usCt0!q4tjo-!3_dr=jH=Hhy4KU@TUX(R#$CZ4Y59BsT-jxP!2*150V;@e7(cKS)#O444NyrYoH;!F`>>9-FY6^%)H>2X<1<uMut)@IR!g1h^Zqu2%Q@wyq@<)FUA&2CGT~3@Po*E63rPW#0bv0uCe5V!aDYVG5WsM}w<2f%>i*#>AO9`(xai0L1DFC@T09UurnC1k^=Fp7*{Hn9UhllWmHYNLu{FMF5F8gyh!cqHddHGAd*5G(oBMd4>$q_P<Dq&d`?CJE>~xd!x7Ydf8M|iQxT(i@F})gA5h5@dNdU=XL}%l3GNQV<*9;l!_Gf$k*!u6z->Q$l_}MY<Yddo)`{rjlCX+6-=%x3!+Pv6$bDsM0#AAHQcvX?DOk)1B!3U?~@&TeFrGzARfALu}&O2Pp?Q2$L>~0^Kk1f}A$Mf^V%-nzH<!j$tyiI0TLqQB11TYD3Iv|^lFK;Fy?!Ef@e<S*zyJF(5?kcY4#6Q-rp3Ro-tM<Qk=PRz{PG45Wj@i@OEEqDFR$Npin}$)LtX_@m#WGR6nVx`<a%KGaP?)<yN!}XF8qFw?&lLF>a_*-hGmqnMB4<7>W1Gv2PdBB1zn3`=Gm&?*OPFjjMBdLlclMu%kGPw@7sfc^a2x=l@@UluYGuS>t=3QhPKXSrBe9TDps0Pk46v7rMM837u~1rNP#u>{;KG8DnHm&DvOx7=u>|S5UTA3SQpvhPpY}30ys*H*=}OE@4eGv89D9p>QE}mHnb%tgQU_^WP|J7OQ37S9vZ01`RRtb8KsX$b&4>`0lLk&2sHAng_N$O*=!DZIY6Ap@6j}_0)=d$h@Hn1kURWq)>Jp>1l|CX8j>AN?CJHT4<w4;ZtpFe+6lx=q)Yi$iUw7!Rx)^5SO5NzL{gjr7Zw7~TA}W`AQROko@Bs@FJRBUk!Lc6?rN9Wxk|wP|s$fM68<V1zXYOhrNfhGDHr$CtN~Ne02~S#7NsdNJR49x#<%P$^3dXde-Qguwrj_CYXhe;CJOh}Nti}g$0FNhy2jl@jLnQ!D^IS9%Ar!8NFl#yRdQ=}27a<I_1h7iu(j4#*ny86{NB|)LKSRrjh<AgVQMA`J-*@7}%)2HFG#rx#ADeQ*QV~MF9wrz;Nh$f<-7rE4(6hUh!iDW@Zf6H3C`7*|;O+|^xQNOxyr8I5ikv4(Oj4!p%j|8D!iN$ljRA?s10bA@1th0J3*Xhn>3HzSbRCb5Br*}PceWt0@W8~%NVDUY7755*R|^&**fpaH&WGx*U$7mhd{Ua_V+k2t{FQrkE!LVaCq^(#6AcrH2P~uzP)3)j?X3*iYbT~}>-wMb9io1JqjGk$#cTX@WX-sb$*Y;kseX)eySdkdhkYg^{`>DT&1c$ode@1Mo5`~8I5nq!Ztq)EWDGAGS3Mtdvl;rDzB%`udHH+y(1GU?(ux*hv%&FbjHAZh70!FcT2ONFk`M9sucQS<-gk1cWliVy&F95^U%aW#oUQ)HMfLohdnd!!R#i;Q5+&=e8I!SW@9i|<S)Sd=`N$rhagqd*x}q>TO{zX{VOVOqa*BCU*Plx|K~c`GX*Ma%>U(97GgFu1BEv;Zvfh+2$pAHLAxW`VQmhq>%3{Ve2gB@XF4J0WtW2v?PC8iee5PrVVVW)<CMG08q=m66(Gn4%FcA@H@pP&PLUeRYoso(G(|J^GbSorr^N_e;a3p9{=EI^u8J!FbXBB8=LaLB;%fmp0ak=1lswN>-g{HPfC!X~{qgdm)%Fxg%;{?OWTw5ob2Z$!4wUiXk!q%#jC1Ge(-o2u27TAPb@>;})R~c3<tz2p-RObR)^MsVF7Hv_HDoRQ|qgTerR&T`4)#d>1!|I}!cNJDy@nJG2&7_%V>s5!0mccTapi-JE7O7&nSS;;i@_+*3G!TUt87UuawL+{AaUrX`+9VJ%5ut0u-Tc=IYK_*2&eUs~Fe^j?!emC%G)>b40)k_jR<seFCHjy=qL7hhQ#UUqWNvCaMYECN4n#yHA4g1X8is7m_zA{4<BH+N<QTD8EsTPYS|tk3!sM`8o6cp4NW(|7H6D-5sARYKu_6)x00IF)0>e-M7#a>qsPcF$jj|v}1^EG_g31+(&m`0+9Zy0yV;qr&0R##F2*8M703-lZ;5W1++SE5-!b-12EZfnxE9p5Wc4Y=DN3dQBXu}P8MV(q67Zyx~gsU0S=TheXYRxr%N`&tmnRBT`=uKF^w`;FL5x2&L6pv#1OeWu}5{43tKyHqxlXlfJhtH2%jAQ#qyOIDiXQ%le7io~P+(uM*;c9T3$V2`^|9-s`Wx4bmBDPEojD(_HcT5g|ZBb_Sq`#JxzsXqFEoZ{7nqCkDMa7OOP!I(*^am3zD=C^Cp9sgYV2nGsn~wkU(vb02aFxfPB(3yVqo}=?$zu=!779>zcRUA+vrs68AvYXrv04*gRBw<SfdX!Xx$t(?i*#-432_=vzi+KBwVFjued&;h6i|4g5uT1WMfoEY-PRbYTGyfpf@)cjX`N;XA;*O!N0s(C5`1(O{}6;sZ+8<|(2s$AS1%;rh$Ys$;izNUm(}ZlYoA}6x`dH>JaFhj1av~6GN9YRdthGlCHDXwGT+VTMG6pwFBTGlScE=8$K0gEVXMNAkzO3Zk-6_Wy1yGW2EdD`k0}FAZ8+WR)p&Z%1@}`$3YQ+==LAL?T$7VzcjCh_(YwirLPLPLeLxBzfcYxS0pOe^l44e*c;HyimBnlpDG>jG$cj>d1RQd<G#d{%v6q!K5u+|dw;j-^@5BJ*GiYR4a2krQ=SP$Xj+d)V8^|Y2&MQO841ES=i%p8?P?|AmI3INSl}}{iXbUWt#78yXIN*3!F(m>!$J4`$8dCNgY=uWnc<`Sap5LAA(18`U7JD<RN(2X>h)=2WT3v>1h4Z$)+NL##myE;eb#P5*a&^`4m)4!-C5Y+GHpEynwc>^}Ok#C_odLKp>wcP7(#ZKOAHj-fkjNn_as`T^5U}jd$ew2|)^nw2W8A9)_p%nEmuI)-jCw;rwZ_f6Z|d;v7pamNJM+czEfL2-`AR|0A`3X2%Y~aaa<(dw2b%+~QbD9);grJlwO38yVt&*E?VQU!PD42QyoN1sY~PY7E+_<a+h_%Ke=B92i8^1*`zHGz_9AU`W=f$*?va{yyQ?8gpG<E1%Owf3PU?I|Lp9D^Ys75Nw*LW-Z@3(4suDgK&QgkYQ6FNVaDT%fV3{FuyNtUn5u>uB_K>mBlr$+IR!n!jOv?JHXaFu^JXa2ryxHpmRoN4wZb={T(g@G)%|`Ebdp4%;U*wqlXUQk{4&@ZZ;b167RA0OKsoBu}q`q%~kwzb3u1@bP7)uFNXOmCTNimMTYNPU-Swd4}-h(|c{3o2ex@Z%`9kji%rS%oCRY^`Ee76Vu0cX?bnpPCOA5ng`3Vh;j<jh4i>j*~iP?Xl!I>hr8<`Fx<_Q)11wnobEFof47cJPB0qh}a>PFX9_s?GQD+<@u^V&I%f;<vfvJ$RfNY>7f+qsg9aNCQ~cp(FPn)NwjRIWXBY0w`Vq;ja4m&gg~1ZMI`^xj5XpUgR|Va9DVf<3Vl?aKvjbsR_?k6`6~kP4P%U?0hv(2uP>3FcBDdp=x131l6^wyW7l2<iJ#c0#czbE!gO&D3JePb6ki4SoQ`z2?yE`CSP+5{;v)OHtt*u67>2t+#j;vpJN)oMbm1vsC<9W0=oOmv5lDEXEs|eRY|6rEghZi8+Se&kPJf5B&~NkSqUOwd4wB`dXH%@fOw!aR?2P&Z(ZjHH6vGhnU~E27PkftcRDrm=-$j&ecDw=#q-Fy(7g5_^ag*ZDu(oLI4+=(q{MBJY77ROKMDX-(E)WQ=!dd~hi6y_!G+iHd3)WE!+l3v1AAvFjOQFXEXadc&T<qPXxMRJ73APzk}98<6QQlAjbZB21w7l$BqkX8pc@*E5IfoEPu#03KyWe2f_9ZDblwXZBU%D-CDg|9%f^`}rZR69Dxq@-qgqC0s1Y<$c+(NgkLQN}(bFzs1dr}Z`BfOqJ@bnTY{QM$cYExRX-W48JJTJ#*H6=R4*n7Mo5(E7yR}6Ori=wK8i9lc_jN|)n3bKs&Gitp^@WH?8*2xqUgxuM`^z<#sg0CQ*Wh~e|Mr99T0<xbk7C}DPz=`X!t*KNaTx4f^nEq|8?neO#@e@J%e-H*twpc1>{btI`IwgtX^3mI_BK)#c-nIgoi~Wx<9UQlp*6_ew8y~8Cksx{ue?&SxIYf||6%X`aaDT(fP@;Z8UDRFer7aal)^raNcymcj|X@>M419s^UiUbBIo(cB#>A8r6x|_iL8u5%4|KaA*bw9Lj~F<x-HQ)oe9O`W)8?11&GHuw5YP9L0MiPO6jpx-wFnz{ca5K4^`co>s&;^@obGO)hz+qSx~AU2sBvlfW$IQ^DJAJ#q)~rcj<BiseMSQI-&=3bfk+~#ww_;t)7orQP6vXcJ|gSmGL&WjrO4-lvhl&Bp?_pQl3*D@7E3U{vzEUV7*Mx;nIt^L33g*DysF_KtxrXmvVPvW)fQ&c(D5Ad*mAcCjcuqw~o}?->#*G3npf(kKsq_j+8<07PRh3Y$(OKd^*oqt3XK|hw|cTd<rbmf-;3|{#$aJ(qP;WA+$VC?3UMt6KC9;lBT0H`l9I;6WT8gPPg^H8A_2g5<K)$d<xyG9bgia_de4zBIXrMfc^t1kUCAbj^IysibL`|QB(&YM2)&?&nlEZcSMeEKC|mvUY6IjpypbUPujba!&-T@pB2_8APJ6&3W9YvtNeRbf<``h=9_HNoFv4xTC!r-ji16UVEM#HS4yx<l?a-uvCGweQ=bwt)=h_kfg%KL<Q0qrKetWu|EsT-=+z4>rKT}K#G6x;`F~@1K<y|PCBHH<VJ?teqYml@=o94%EzE=+j16eK=6KhCLoj!-c;Pj2fqF++euNZdN3+a-xG=07KP~Pn0%HTC=}fTQ+8n|OonSsgE(EF&ay&s|kg@p|g})pJi3M%CWyUNh*Wpsn@io}YJmzQyPj6Og?s(6=R+nLQE{C_JA7QewE}ZyVx&VOzB0_r;JIYXCzO~~<Ptjlz{DL9^moh_Ggk>CHrxh}N;AN)#$lrBZzU%$nOCcm~{LTbQr)i0EPMI}9Qp?fyEU{!i#}yP~p)z+W0Mk2=3SkNiQ~}ZyYmR~tzPD2Lj}dPr@bLZ-(=>v)<x>~io@qZ}o>~|EONs@{P%tF|y1yr1u80e9-m;kVnnmAwYWw)9GmpoR^R2cd2X7!Sq?vgDttJl{qA|j*lrYgtZ&hPG%LcMPvG*o%kwjqGBz~+c8`@va4Zf>pWIvcO)SpYR|IQW5&$j5hbK}GzS${-|EA;naSk_fa4w6xFvWXPLOKwr!{*sMHz|xIztmmY@*GZt9J3J>~++tihuwtW`3*^U7IY7w9e6tKv__0SnDL%uf4^^PXyS0JVyR7y^Ba0*W;LM2O10yP|;#Fc^fYKOdLP=c89A^UHT-V=(70ALb=J2m7jlm0taC}=ZBp|rJfAD$ocU&`~ZrG6UuI&fP1Z)ZdDWfEZ=plQ5GLzZ3s3a^o5-2<fG!^67K|X%Ai7`!!@B)OcW3hWHln@UsvOml>%Azd~zv;G^pKwdtYkkQw|F|xhI*X8+a8XK#%YsIVPvW-I=ekA<v<nKzW`oV3d&W{FQgCy^wovtOdwa-^ID$^$D-+u;(2I#i{M`Rp%u^MmQ5fb5Mpar;+Eu9k35C#**|CbOz57i=zWjFcJ@I}i4Wpl0MyP>Wc-Tx-G3bTc#HXvM%{Sk4FX+mu_sI%f1xk4xXw#v>Y3$0FgMq56(2FkjNV)+owQNe#$$md@BxJOryOp1VuLkGpCj;Rete-`jq46{bjR7yw_(JqoNegRIf^g1<C#a$Ysg;)J0bV`=AbpXn9R+6G?$tmIl-w8zz!`*!DSOPQ2;isCAKf~OgEYAHLEmMLj$%rXC$*1{xRIpo9^PbuHRXc!2UXpr!gCBGD+l74Ap`*Gq$J#4(Sm!DFD<|o!w+Cb4iH@5Q$p)rXdz+LmeJOSd1LY(Z%1dp3&54Y4bV1K(V&|^IhL^KkjE0=`=%a9$XP;AJDo(o3jn2u#`-kK69!x>vi9zW`ie$65JB#3Oh1ZBSYW}PW#@VRN{pz#6hv35%w4KEN`;${_AHNqs^PP)!*=sLaAyCEvng^#J43VqKZAy~HHSFt4I>H0NI_x2`UK+3?9+B84^l3&<7u<8*s8ZVK`=frq;;!zu@+B2N{^06-?`Sd6iX2bbfyFdab6P>$|5sSUbS*5_)+5f8M^Wi$e5fqP)L_w6KoqfcC<DBsi1%P^#uR8eCcR(_5)ngvZ8+VGHAmg$nYEotqzoHn$rA8o7PZsYz8*;3}R+a;`qz2Q9X!W;kLjy+Na&|YtRjh3(-&Bm0o&SyK?{+#Ms(;=0QbTU$DpCpB>hqRxXIWW_2Uvq%{C4)(K&0yt>`gM{?#~%A{V1%;w`uz;{w;l0FiYw0ZJ*)5{pc3zx7Ihe>on_Z4tBVioN6<H^(U4HD90z~7JW0$lr1aYp`Fy|tGUWLFSi5TQo>a%}<pftrKT#c1geRro9;D@bGvoTltUaa4)C3Ozj}os=7WtN9k}vjuDdX4Utg{6VRRx623?Rp4lq_sS2nkRb9B7pX|C9jE!c@=$W|AVj^QT`ieG|1ks5CqEplQ`@XxK~n(}au6QuW>-n9BeOJ|YP9T!Z}wRb;C{g2G-+yAMcFI#=(2LtujfDp$`{wyWl9JlU2S596*krSSK%rzY$aZd&8(u*v5Skq(c<%%-hX_oQTStMteRt}3D!OcKI_)qz+3`LpDRnCf%?t!B53M0>eMGZc?H56G+fBpa)OM+IHG$}SYMg*4#C^gF*U8xgn@+06Jaye!lq-i)P>zeL_PsEab}Qad6{H;#`0QGU7?F5QK{Jiw%<=Jk@u)*vFU~;5MN)!@7+r1mmG}gCzZ=WxI+hsO+3ACO#1)h`x5St1HuN7Dz9|j>QUBzC_ojRdLd-MIu{dQ3I>?NYX|k`L4r)0k}XBLPb5?McI{IaKNh^(7qC;4iH59nfcgNRI=+M}2wl>ZqO?>ld{HRuuCmdQwSG+HeRGwK4OJA{r2;==_zRvm^ng&#D1$>y;p42U{=UbsRFigh1-}S{J}liQwEp1Nwfs{Dcp3k@*2Zg~NScJIvR>4M_b>PpGh#P@(FiX1P`<QMCHsC9dN3voTuz24jt{X8f}7}*Mm`(NXym_624O|k(;kI#P#9CsxP~nOmAi{eDyYGnV$qE0xy(ull30e=Gts(+1x^zcbe%!8S{u&bi&-OtzxCtO43cdsBdGF%l}-ktc-nDdo-&Ucw6w%%3{D8WD;qe%)4M+X2D>GHU<vtUZQf|zg7C;vy)#;vHuPJx!Ecg7OsCg9nI)T;Fe&krPaC0(&UxGWpaB$US_di4qKt^d3M0l+3%aUP?{gd0{4J-wte;Au=TzGAkvvp8<B^TcXduHtEHOxFv7ZxxAuUh6i<n`ATL$KuiKw%!`ai5sC`-zG{bPC`YzraR9@Y(+My5xrndFKGL4Na|dd*PQcy;D@#uI}PcqB-lf)Z3JV`JdkbMnX5x@aSy%D!L1#c?g7%OpvlT}t=6LRgSthG5<~nmIG(*;#!yP(-I~_ZPnqs!*pnP;4AS{m1~Ut~l*bdyneMDlqd^=46URhbMHyzf_b0#9rqHT~Z%G#Vrqj;J1W&ASC}h-=4IQ*v!R?+C0pQIrW;+#H-5=(|3zY0Dk@zBv|CH9m6m&l=8n*p4<8Z9Yrege!=nJm;(Y|X%Z-nm^+s^x5JW1DIjbN1OcaPgwcSg3#VqJzot!g^M++fL|4JyByWt8JR281vL%=)6Mv-RoC1ZSwZRoi|LaWx8_aqYvgrA8M2+}zu~F7?!=^NwFv+WfWyqZaU8T19!0NG|(2gXrOYANHJum{Ceu9f1wRv<O7}x8dejh_+=0fNr+or1K1SG&0iOodstrqYi?^v5Vtm+pXfR3FNumMLPb4gBTp3W#RO2plB;ha*UBBND%p5Hqybe=4ZYq4!hS(mQSW3M2Z>r~sP?$^o$LEt+F1U{cC<oz$G8@6X@23Kqe;qF`5U}t>zKkhWw!fGScsQ33W(*8GGxK^b-3g8yBLPQHQVGAczvm6d=e4wgeV_@f!nw*5I1hA;#$x)LhG(B$eK`U5Y#6wx!mnR!Zh9?3fGGWH7zr2=<s4eEXLHvwxpp5%pOISu5CFwhUGz4Kq>0op>lO}glxhF<5<ziDrq5?z~?T=&cC9C5MNCtJ=iU|>{QH&w(A8}s=QL1d3&r`WdgVg=QD(Hqe8s3Ye8LG4sl6)=UfhIF-84XB!LFb$f<EN=EHRnKUDW-C87E}_4m0{XggDGk{K3o6ggYrwG7xFP^_$-}1zng!oyrBQb4_yxZFBAx7l@Yz*r!#qaFf!5%<Y-#@JX8RAi{lh~+(v7$W5*79<WjW?ubTvn-LIPyeWk%gh+NP{PKLpi^X=hPdF%@#PV6mnxyQ22Dgo~?tu?F>aBJ;-4f$NnGxte8C7KpT2tIL+XXS%p*22NXr|@K^iae_~uD2jE0k~Eq(T>Gw(8lCtk`B3hlLJSQv7AXa3K-)}md4pFV`)(~!)tvXsWlG)3w|JKk<h4klYhqD@o@j&hR#_k+aNV}*T0F;6<`*DsG1)s8&6IjEqf1ShJYWn9(u~=lt!8ZH|1WXJ>JKB8?PZax;B5z0<&M-p5YYozpfQZUVsnhZqSsu4=e>DxNqa4G?Chy)@mYTh{n}*G%y+_u$6fN$Z4Fb@h@XFZQ`K%?p~4)Ts}m9;2)#`s$X$HSGy{h@=6r;^3;$0_rts=W;#iPFT8;Jn^=1vul@DM0!cCjgAcz<6Nti)1u->Hl@*2^FyGDdL$?KA{u?GWF|3UkP283E>VGE?wqgm>f=SBNbuLVfC>LM@$4w#;#2C9KLktv-cNeE6^t&K4>D7r>hR%Y6B8UMM5JRKQLUaj(0k^(-(6L=#*U%vQF}vL3i#5$bLIOQn-Atl?eKrGyUFOdz8iWx1g&9&{zsacbGLz#&Z9uquG5BsFS84nVSK_&<SqMYTnp=SjR8J~yIplpP?N)+3%;jJKxg5^YVhEG>4Q<wHR<r`4fK~xqg?4ah&P@B|M99sM7ph%Xwl$Z6xrccmQl!jO2s42@>ZI)hbGO^m%&-=z+QO*uGQ2-}cmeumBe{i@)h9!M2F1Oi5+5z(P|i>5U(#hX+^B~MCm@1KL`2vsXg7utNmjy3aA9aY^iC`ttw8r5g4GzsK!YR?LB&ImFap@3u*xfRb+JJD6n{vUP)p%PD9brYj(Rbj-sLi@MIn_MV<E&8KTCEG)G-!Aa_5e?@m}X7{fHf0fF*1AzXE{q51Wenz@8bQTcZwJfEF<`M>>Dmzp~1pVurIso2B*mQR(!3-E0{-I5NXgKorhwnWXQ)Bg93Ic~ZwX7p+E?-N>|H8bALjNHq`MaH1sz{zzP}I?bDyT^5%c!S9E7%G$+1&OX6+wP(b<V8SYG(=ePhl^sy!NNa7!#+Jgpq@XBI-o&0=w(?<f%ct_1cO630G&!Ym3%}MeXNL491S}G#k3Mia$R<lV*30zx7^gtwNn3%a`T*IvRQbMm?r5|~U_edl$Ay@0q;cG`#n~(rE=wvzOO`FqP(yE_C6DKfl$-YyGB!2+<t)*{us!tKGlc><Z?$W;o>+xl7kN3sn<-mF5-tD!v=Y&^>l*SIe9|mieneCpMqZXZFZcV3Y9GR84v*h*64uNE<MA2vFFOgzDCfmT7Zv8nZ@N_9dIVsR<U84RYUI_!5u<m8>s@sd-1)~@wd^n<>8kWw``Sphb`ZcIwm1-wlvm*?$%Mf)UIe9|LD7s*op^=EEJFg`McptssU#48(@C5lB%&>X0=>uK@6p4w<KlAuSvo)cX)V;Z?`@2pTQ-|A>xQOnuG>sbg|&q3jlz!yHXLq714JPD=mGjbL#O3oL$&dzH>p6%%x=g+Ki6W*g3k#HOMB5Yc5y_OS`}yo3M73em~|<)<5UE*w~eGLzYkA^M|TiM%8&x?28|->V8Yhhd%=I5Lw1->{_V7QnhW58S=s@2(&w?g$N_x~A1WP@tkso@y!=tIK*@&l)W_V%<66Ld1Zbu59_UEob=ABs6_(-k<3YN-1{5sV6MfWH<NM=w`XSQA>%dVJS}=|PG#<GkRi0gi_Hl<2M5R~-08myzz}U{KR5m)$-%nZc>jmIv)=AoW%>T#q#Jm$74GsVcG^jbY0PcoPLv}a^Og$JubcIAV7Z9xYAbcPg##i?}pFP67DmMkfX_E^F$#I#YMh|luNCUq;iG5R$V(ol$IG|n9ZCUhu>En3=s`a_g;fdFoX+`dercdaxoWQovP6(rvR2j5LS5VTc*fuiuM4ui_A|}2cv?SY!%;K+SQnZOYfxZJM;hrZ1MaN%4_sRSj<ir7a5QQPvNF1R1Y~lnUt7(_=<xx2W5@W%cq8ZvDIwQsI3K>F_SRt05kb4sa@#yO(>Bm!3D*o*IvhX@Cye(|BN@dh%NYvPp_{RIp{T+0+-blu6Do~QIfqW-sgiP(ke*mA5d~zp!M3#@cD`X1rzp1zg5Z|TlAal9_JOkGIH;vh{%h4ujm8upOu8k-IEt&Gmg36`>v~AZIYm&IkUa+zzdT8;*h#v2>yJBT(6$A<5#3cLPJ$>#3wZ=QQ4DtEi*v8+pQ)m1oALz3ep)BvXd~V4CCz~xW9mTu#Ck6V%*X9;YG~#|>9)%9CktW+b2dc#CjQY~v)L)A~qOc;y%sp%v9JqQ1Lw&8!5`p`F`ozTd-M$O{sAeWNQyFqsC?4dNS@EKc(h}N7lp{kilXIes*l-Z54G6ycGC<zdr^cMz?$C)b$4o9j3M)oCrL50#<aMh}uiWnp-!=6apLqc|($h~md?WJke7PU7Fz3P1t$5Ys?c%oLIH>8Py84L*^>`|0mhZ3s4%k0!lHKzxhP5yALcq%D-g+5v{Rjo`NvAvPk*Ly<!2=2hTY>&K3EK9?$zfcmq2YqRDdk=wNh(Y{o-I3WkOgw5mNSfixeYyqn>Pc>F4}jm5aOjB;pNtTF-IvQiN-r}H{%K0Kne<wTr?x(i<~I&MfHS<>*7yTg5>X10^p|1K4aZ8=U^)l`ji|j-F*U><@tlNggqcf-$}Cm%YDAzWwqOr5MK;Yd8|QY|0F)E4^?M1TUI<u3_*!=nr4j;9P6RK$?IlPa>~C(msP4ehb(QC<VGB}jGI&UK<0f}+o1`Sdj-?M_f~(tbObAA&!F-P_KYZcw96~J8ZL(!VgYThdFzZSLa0=e^{PK-)x4Xnf|TkKbn`@{Ug&NpPsEQt8i)XzaVI%8I1Td(O6xz}Pu{9WNH>XPG0hte(Hl)-voYa)gABN_M(M%d-}hFwbJO(Y-~O2BAp1i8R0C8X{JR4z*#T;meUy<rVSw3!sin73nlvX?2*w}*RD72tv)-`|b(aST%`<@>o@UB@DKU52NeQUiPW+^+62xN5!!fxM&J&X^+MPq=`aK_RniN-r{hUtf;@Gga1fhoYXJDh8-^t_j#|{Yrhw11hgp7;tTZV+*w<|dpft@p5$&<dEe60L;_fF^IF!{O-<qiB~YMPv>v1W?^zzS)>c$qxtdp9%)=(tD?Y$Q=mY;WggKEjW)9GBsPN-D^|>?c2dMYG$JDY}EH?R!WX=;Mu;7;?wQC;yu^hqOEjl?u0>HPuWgg1v2K@b_BNG;B7L=pDoeR?%;sYtt0DvlC>9M8Fyfj<+EM;}ZkKsY*u933>BIbmoez{#-4LWAtNezkCS(m#Ye!CRcNL7BYyPXWRCbMDBG&OWSz?lNGS!W0IKMQtUVWEF~xfPW%}r&Z4LkXrU^(`eDq1+~<GlmIf=5rTPUz$shG@s*iWtkA=^oXi3s|+8(3k+v+)CK0>TAY#-S1QBTWb_*R`FfgZi{G-MG*5(a-lc(|=Kt*8P{Wa|;2OG^=GWP74A?)qm=17$sYy<+c_QgnyhqV;y`6Y%IdheA0^WIJ6qL{p4hVvI;>gxk(IMECK<v7Md;XF!uK&c<ZH&$Vl#hEq4uuB)Hi3Ty6{NnAj>`7stJr;PEO7_CKJPX9NRjcNe=Y)5dlh)~VL+llw|s2YEB8YpFdi6rAUHv&KlAQcL;FYJRXVUCfCkuac$GKZ-0lNp?^WLTwCMw9%G-kx71@#&}SMG^wZi|A(L<{3)b-X~XKS|DnIuDhbeLt#0A8B0`DsipEhWaKJqM4bgpKCKqNIJ<?A7CgsN<ELB65GQoAn`Kpd#R=yR!)vX7k6EqV#-O*YOS|N=K(BDWO!_+NGea=ACEVD^d-F{c#H{y!^L3juMHXYl_jGNf9bS;?YdU3gq{uu@%-rJu2q7}dVq>EF1YcETo)X74XV+VLtE^$acG<BZ2^tii*5jZwt^hNLms{tjtlmiEq-`QwA@xNmlN>J`nZuh1B$#)+O;oK!Y&WO+^y?AuDb%!a12xxpJg|mW4-Hp3u*awFhn_*-G<N&k5-07JZ-pXy;%=U93*1!w6kIb_+|+ND@K}+z@t?3`6fTz;?#pl=Z-stg&#3a!lYu(0VKm_bJ^XAgL=&1SXVA2keHsRzN@kI%Q2f+EZwYzkTa9<o^E*|m#8Ykm8ZNWur59;2k|oho_f0r~9(QWs=JgNoROx;7RJ+ff`g`L&RilK0vx34QBG#KX=#Z*bDh4l+#W`L-Yp5!G-1#w2Xc|CYvZtb68sg-pe4CfJ@!h4|ojJCc!MA+N^>?%Y_%(R&H-j;c*6Rrm`|Z0$mMGa$7rF0}!=_poTIsuYqA1RiywB~$?I~r_A?a^GR_Jt)^33?DqiEM&0M;h6IE=jE)j?IhqF+wy(r)i@UQ<M5wRWDJtKc=e7wn#<nFX#1wW?xOi&ZWF$%kNK&xYCLUO?-JU$6Whr)!kWOK50>a5F4ed5G8EyUdll%SL^p_@=hud3z>oAJjL62V_)9V7&piOF^z4T?H7A-y=}1b`6mE>t5y#Apos~=|ncUCO9%HUO6Q+$X0F5!1D=qK`lV(K-Pb26a08j8RTemx?qJCY@-wn7A*zd`7mM^e(JU`l3I`};HLRA&;6mL-XT8-c*D)*>E{wdTG?L!z$BkQDOP@TVo~6YsdLDsWTCIuLx$HJtem;U;)8)g4@Cb_h+1Hr8GGYbWR)P<VBC`NAo%oI1GueRbn8}{fJg1h^D&4@rBR@RSrw{tEGz}(;7_LP;v<7eQPcSzVl0Je(O@h%xaC-Eetb6-&ii|Uh^;O4L8(W@8AodC;~X9%FndNRMkSWOOc*JRoBwln1bM;n(L=o(^O@9cyG%h#d#EA2_h@pyJ})%kJFVK6TznRiNUY1~CC{dE-_~%Vp{42dEorhHJSAh@f%~l6=BWObCu;k`!p$QXE*HBW)rf+bJVjJUu1q9NAA&3W+wCS#kw4jX5zEb6ENFp2G(_xb;Dv6V8h<j3!>$UO=jroA@vEjf(ycS1YTGi;H?c-}At<#6)nbyOJ0d7TCG-&C#c1csDU~jI;3=RPLD<N643naOu2J^sG5~@@Rz?6kUlMtwk{I2B#tO>BjI~!n*4%KLE-D^Gb)3wHfnsY&hprdF`LW=373Yc1U;PRUpi$m`mAlN*x*6J0fTg}jg7H;}7XoY+rZ!znbBkeKhzBx09<8<0)Bz;_;%jY%PE$Z}-C@WIR}H?G4EZr#dn~+)G|Nvdkn$r2aDjRHVnNBu@#MjY1<|StdGL@!)+R0%m6yR;A3@fJgIA4ssFF2v?D#f2?RBWXxZpr7ct5U1MH6((zP~)FkRsS}8(o{qX!@||Rj7ou@eowV4nm$^*afecuVs%kSIIj#=POe3L<IbX1_?>9#4WBe@XwLwS}Tg))2~^}xzx49$-71$=TE>=fce*kvjOx*kp7a0s>JOoHaC|8&l9O7zsnzLClvuuX<at+I5J(22oPFUQ+BpVnhB){D+4}q7W3@{;fj$bM89gPr+5R#kK#Ok7>QE~gdUCa^(th!JH@2~KB3#*Gq|TLNLbhd{GM>@#A!UjHw>J%VIhrNmArj|_o*kjLT^eO`0L7QL0QTT9Z<)oprM+x)>6Pm9fcZm<DskK6>~TFK|_YrqkVbU$HnH#dVXYoCbK|V%yxLIou(&C@@WuXy~eiR@24=nX$Ok#{?7L9)hnK*he%N7ATkP<Mz{gJ|2q#t)P0);{eFAf8oZ2Hvmym#c=~!5B*GpONP+%%-vjNbluiN>#{|y_d`W|0twx8g3@Wyz1+P*@qB>^W`|2DPDWcY+6sL|xZS}3zG?p-L3KK(Rd&RVs-Lay&$+9NOVbbe88vOHCh<kE>=rlCQ1}7%r^LH>@7g$tq7h(cnbmC~LZ07+HlXrXn*V1!9k3IgHcQmJ?jhkdDg+dt@8RV8NXvwJ}3H97lewJVa@61lp4R!at`UhX+nul|=NoKxJoh5Idh^GGIZuvS|DFm^ZUdX}(!>eLWCm<D)E0qb`P4Lr6*fF4$CQq1YfR_&=cC2H^4y_z&xflrd#<ba-QKsw{Nc<^N+v)nr*xh_Eq-s*Wg+Qnq54-@~zoOju!L+1vb-KuE*hjxZi>v`i&aY9Zle(5ew1uJue5AE9fE<=hGmsGrEhKfkNK)3Ac%1u4EVZN3rBs*+x`DO6*d{r+eEkAAgj>s~1!^6@n*mN8YBnCImJe)3Q@zF~6)CtmFFjmRW%{Ng3anp`3JaaBI8zM6mutGnP$Yx3qxsKrj6o)Bp(1}96;r6Di8ARvA=o1S%pB!Q!POj5*6Cb3WyJM3D4*0ZTg44IE&fSo+n)hf=E3qS$Jf-GI>mPekLxfN4n3Q}d3nm>+{?KB<g!=M&G(tVsBvIqrtw);+U@+kGsbdH;i4(3D3AX1n{8~_GkuB)_&7@yst%FQnP(U}#Ej<*7I`xy)n={?&LC@6)@Zm<%&aE4j{U+OtKb^XIPQC1DL&SAtPB+agRBymXjXG`h&EIfu^P)n;ra!l6NteUVzt?6@0vX%SP!#;c6*!lLQH`1PyGC?O1GR?i_emQ>_4^CKx|M(N9I@iF*H2&qEWzsRCj68;8cA=9u@qcek4sCMjM28`k50l7OXhkXvI$!b^NpjOjH93>jW!6@QjGsEXw4&<E?m?SsPZ?lAj9Iz782F-wM^izI&UCm?~Cs<?`6f?hHi-N*Kt}%HA3Iy=jxI{@t)RyfW|*n*x*qr~=iJv3JJ?2ExjyQo)E1f!esurq#=(K@aFLdi6gMJ@4kz!IVE@Lc;cSVTuHWR#kq4jW3KM<?0bMMm&X;^=-d}oUwFTn^u-pRasAA3>11-jk1i*Z*fN=M0(`Sxj9bIynOJ~CZ)6Kd~Rp6AbZ)UM1WJq$<X;w@iX&*y?z`wl~WoevqNzCq7)s++~Amgnotr#yg!FfQU7`J<6eSM7)HI%f1H0LpUnGE9q$RL|6J*x`z<5sd{BSgs(+a*tMdAlx~*chX7yT4ciXgjoYY1uEm>LrZdLXDZAIzZNiD6Fj8>GATIr*RbXw(GZ{1c)rBhaq()wA|=#<)sHK$wavf3a~DBLX9I`1OMj5kL2UJjWkl%HrUUMIe9Xprt@irwDrLTOOrhD<E_JvT`-rPE!v#(FI_ycC<cMmfzX%B*#GdYb3lB$>iXVc={)jn6gu_-OY-dXMN~zoUggg9L?v$fmWO)J|X7IAxU$av$j8NL{QK<QGJwI|pI9Arm~%KwzW!LNvzY&E}r%yr;9KJD$!?Pr@JFO<gNpJ=@7xYCe!k<}_#r+T>I=NT;u?^np4c4y40@7z6^f2?EisAhvY>+phgqHqC#aN88T}!sh#TwEkp;!ZSZgrcUFTDt*<?I<Mw>Fqkg)b~fb2Od6OBo(RY`_>3qUe|1kRp6hz93qu18ZuUX?@P7aT`u(-1*SBoj$t&>NXJ@tDks^^ROLDX-4Ty({#)E}L)6UI0d_OQSg#tlGCWy4liC8k(g_Mg10WFQBqyakPPZ3&86vXK9CC??XR?;OB=QusW2!sf5tXvZD3CKjDUl0%2S3`jmrwLg+i;fUCw@4G}j!=XW(m0~g2}~{10n%j-4*%ZtE_CiL$aUc}<~SKA%Ub7~Cys<wc|mS$i2*mGGwRCaR4h2jvT0s3UKk~DnNAFA%z6J!^YyMxXu=#upTZ{h*u$a4*Uixrsf3v%!+ip@4pc>j`>3dJqV_DN4X@&T$_o7<1eKb1H_bBu02)d%Q4ihRtDA8qsop1zxxVo7WD02_k>#~TWZAR}b@A2L>+9oDH)9q+fa^S51Za=q$$hwwimR5kkSrH70UA6g8$UiiAkM=Jy-ZKnff$P}E-Wl2YQz0}K1|&Qay^zfQ3zHfesMQwsCKRMVSyDpD{0Z`l|^Z^p2*L`G){}c;svp&Esp|eQK&so9E;=WQk+qw@`Az@Sx}%hP>7H*kEi2IkF5&U%jDnj?*)anpwJsAw6{1^rFp6v%9|%D6Y0Cw-0oO$Jcram1UQ*Y2Y^wz*Fy@MzO_ATn^mRnp9^zCCQ}tm1kAfy*-*HdzzztrmNudO-cZPXiI<PdrFpz$&`0N2c{icg9C5_)K{j=74CBi~@YA%{(ae(9E(XGm&@V^c9Vx?B7}KT8g?+x#INz%7O{cu@TSngJ&uUI;(HJQxS4u49eCM;8?z~cNO4uE`<vKWUptvy@392F~UvzJfu6r@UN~@sc^G4O2{aI!y)+v@D#=>F#B>A+O!nbNqi3p!>A^lhdupq4TJu3cu_vtG+1g3mFN@vvh8RfL-?57k;L1R_>q3mFleweIA|Ep<~-AhVH30q}N-Dyjf@CnCo)siut4%;}hj`BT&A7DUsj#7H8E}?aYvcegqvtRX;7LD|!6(z)|CGo>|m{}Hkd^u4W7#tyUs%Q0Mg_G;s9>hjDb@fK^R92r(N<3Lc1k%1&{PgRb98Z`3nB%GRNu_EzPODOwshonB{+SnMV7suqR9&UR4GdQ&HNDIE9GIz|hfRqR@jX7hy2NDbUq(o)TAr4ztdIDA3Ab#FAYa{mWXjh1oK^jZIYBFn(qAc-wX!RZl0wGXQ+~BE+Q^hz7R6H7=p7F*ng_+iPgD}~vE0aHaazxu#Loy+R#i`1tGBe@Ct^gbno0?ZuCwEkE?ppp!+{x?xtYcQD;oy1PZBN(B2h$kJYY*Kr7Xjh<_l}?c?b%PT2CQ3)_;+g#XGU?<T0HPQ%e-PNwg|JOu~;J#|lwaYO8mz7C}0T85k8r8UL%KutN8n&57Z|)m)E8b3d))b2~V<BQ@sDhvN*4sZ#kD*o6x>(nK${zf30?BInWkAn#-}Awu(=&=LA}NM9S{(g9Qqpt9H5yUgyGooI%xhP#7#V4pkUbXcljsF2QRX~OeDq9FZgz84#HA|07Hi0kPNiw(@7u@U587#IkJhKdOv?x@*fVg8VVnpuWKqpA^!untEkgmpS}sKa+&28MMoCN5~x6C6$y+BE2LMWBh$yCIR~HV?_2I9K)le<=F$!%n>r$5^dM<D~pTAe3~}<#MS_Y3~fwpA^aO&^)}uQ<<v*Q!2X-bdfR+n+}kGrb=BG%21RGX{Zc!J<&y~Fg^4N7xO57q6!#(cg>R8T-l+&LwkpMLm(gLhaO}JC4{Jdj8Nu=LLER8K3j8=WTqy{&|IlhKp6^@p(`Xjy#pi@6<zZ2K$B>qLlX^}xRNN8dGLVJ5k#TBqDy6BeK-<+^QR>!1cCzs-H9Ww=+ND(Qub!6AH}Yn`CZb-%8!(lQhmWs8%-GLNRQ;r-T_o5x**ZiT!|*a1hd1rfx$2c1Y%IEq@0ePRmwS~tgO4Ns%S;&_N_=`we+KFxW@bRua#PFqs#g}?a!|~`m8a=N~?~4YOO`(du1z2Wmjw2O6$kUR?%{3SX8639$UFr@hwWNq}H0$@}HJk7L6aNwPv-^Evq9MvU;_(vKUH4TaXuyD8Q8n_`()UXYf>#k%+EV{5MfnS`e{zXRc%Uc=DTg)DQoLz>CzFC1#`kW$Ie9z~OLsnl6L{r57iyMHiie?bMo&D|K7w4DPGrqe&f)CNy1^c1;#~bgSuF`+nhuu;tnw&9m}Dz)Wve2p>3}%V7>@#Ir+gcDX+HC6nj5w_*Wa63x`36X9?;ZDf6D9_(=;2ZKGVe2o){NL^uR7>3=xY;blVafe|%x+d3*P47|TxF4ihCG-&EXmS@AE2a^6&mB!X&WlI4g^kUJHB@v<tl_~L#M()PW4$!!nK)c3l>XH^ja?RW8pAN6oP=;-7@aHeMQ7Vguy--ucwAgqShRaRc(jM<fC!-sn=n{)$Q3D<d9%^jgfX!B7_@LfEEtAi*a(AbGF~@noclPBr%QW?#*^dEMRGqIuWT~j>*!{f?#5OSFrk7)1_CTlTsWXJP%Kd;VX1jO&t|UZKXYSIh&D&bm6}n}WKihBvZ$I?-{>i^es|4jm)m+4RUyg@^0a)*U&>iA?bSup#z{R9K_OwnYYq-d(kMwKDXq8qgs!e3IvTzCLuxbGTKiZ&T5Hr+>g3Q`qo}AKrMwa(EFvmUO!WJ`kN_>yogk$7&F|e{3(;al#mPzc(7s6DittvCGzg~K_6p735=1)WEw=DU1m3UX=6)_tE@F~0JbenFP_!Fzfr7IPW0*tlhNuZ5M1?FY_(hp(xWGh<fE;vCK?fLMP|;aqq}`|_n8_&`00;m;1G6vy92^oz<nd@Y7)!D!4~0K;;s}$<Pes&7As$N+5ye7~Frx@F0s}xG7yu9eRRMh78qN_IjZuFUF>Tvkh~>1H_d;T2Bt8c$H87<E;nlBhWgPa+GO~CKQ1Q2BwSJWjZzig9&@I@Pr5mn(WB;0CQw}dL&ZOI*{@HW8yDreO%NgOMX#sT!v<28~S#OcbPzXYaAi_TVqRJV9(c|Go&`%B(<nQ3;EJI9P5pvp~&Tc{M7FaGp=M&l&G!A5*o2HIH&2e6?j231K@QDO)`=eOC(R&4Qa73r+u@af%WA*8XU;nDR-5l&n{>x@ckjq4Sbe18&U1;9G>uZ!tu94M&SQ2sT8kv9)mOwbszE@Ahd83NSowSf621)WjxB{Hq9?(3@gB5w$O=VNy4|&ldS_9!E$p#dc#aV+#zff7IW)M_j5e~tT`DiKdQ-TWO&Daea>x!}pcX(A`D=2Bzh>=(A@tfa@rVTwosMB^*oin)ezfn<{t!VxH8;5~xmL4tBdiyNY-@=az$d>PVm`c=`K;QPLD%+Ku;qbz|FoX6*0Z?&x+2&yzz1PVr4@CGOQxYtbxIDXBErSjal2=J%^e3_L7{ok>cojgMo>4*}-!2fqLiJt<qW9vg*eLMVBwh_LfbGOQQKC1m3Q}_ZwFZqw0IAY{v+tEjJ@;Uyapfg6?iVf4H`l6T>n0{1sXyojT2zS@CF@9tYE;oaRVvKv5AjABkQ|eVCVm(IUOn5ljFks3<u{92C>R622wv-p01J2Xqa{N1IXB&Dz${uRF^ev3M>nFVvgQOUBnA&~3$GL=DA5SvU&6b&u9>H1SfF!KqEgf1wHb?wN|{TZR<D8RL94bj&^hYawSXw932;Hp!C1$%%WFqIGAs(ZKxZ!?e!Xwi00NNc;-mTZa-AWwuMyJlrKU&<IfJPdysS?;i)s1blFDsI6jdF}>1I5cmaD<X_~tl|N)44V0Rqxme0Tmt&i8g{!}%iFn<)w>g#@`l9$3w6bUrD-i)A~^sQ|yX320(jNqp3qPtEq1LG<MV`6j|#Oq1<SVzzs9%J!@!mGL$03h<!?CW5CLXB{Tn+Q?*E+GtAyfAs@42;N{(b+n;qVyV+sl#r_c*9m5=q#XJb_L#0BViT}|nzyN;rS3mX<`*?Q2t?)Y)F_7fbWraT!m1T~67D5)ch@}SZXgF%cim>5=th>p0n#<y<-SqS4)+0Uqf%&cp>P6tlKMejqHpwLwMxdTfAT_JOc}K(bSPOjfwYaD04RRJ*fzDVHA$2~9QnN&3DNwZd@9&NKp|Vep`HGxSWIc&6qK}X4Jpze*dtNniMWeY-n+3!K?(QhPQ0Sc-Z3acJl-OY!vS;G!QU>ZNhXYG!kQI$IjYi|f+h1@3>>&Pr4iq%Wb$qfIOY-MZ~ahGH>9tc#?Of?ojzaP4a9PfCjQjU6sryXQnVJ)psv0pmAqX<ts4Z|?45Htz=mu4zf7x&YvTarLh9n}{PPrC8$d8P%!*wYHp?65H-p9jz@sB-=4wjN?OFmS9e!m;cPKS?&V51d5SZo?rsHGpA2~WS7tm7NylH4iT4_0^FZpB2FHp_1;Pagd-BvuTT$F+??W)$j&I*P(3tnQbux!P~19xwvi>d0KWk@8a*A~N8?;+2LFPkN}IBC<4k=QlajZsY@>$?++oa`G*{C_E5PaORD-a9^!7LU|`o-Mz%sI@h%obCvy;-SuHtht-zg^AdG+N3AV<Qwrkxk}x9<9~hYrnS2XF*1#j@SKOAW7hua3bnw$kPhZGI|yEfsvI^KHU3jy%nLxmvmmQS8{qYnPa|pyzLOepeVw5~M1Z$!WI^pR+&r+R_xhlMqY=HzsjCkMUR92MC2Ug}YyN8prAY3rQ*##HHaTItFxIv2|5A#geoLmft@&1@d7MO)N85(S`%SUl;j!Xu!FA9p(1JSx#p1mbwI7Uroh64oKf)t-<`a|RAS)-!d!$m*mAF7%Orrkt_wF<@#SaVI<H;A-FZiI=>F+#!bGws#K)(t+ZIgclm*`bjV@06>rTSi@F>ub405m)-z|4ss%1r!%i=xTgp=Gagi1F3@X+0j*|Cg#QOh?s@<n>Co{?Co0M^RT*015tY`_xnwXL}my<0%iyqY^Ta4-2|+S8c0Ht-<|Gv&|bBm+sT+;xn&yXlVbrw3=iKy!DS52Acy^2NMuIgjfxm#jsom#|-2Y-WPKX-+OX;7RQ`Fyn%^+D$G}ska~~?F{ji_i1Gmb<0wGES?SYE)=<~9ZyknFlB?-pl9e7IpBU38@5Q?u#T^Nlu6DH2sNX3PL4ei<&Xl|zEUBt;pvE=02>~Lk1;)=}%*`noBN8J=qd1DWJ$4+!*1WfN(K&Fx#3Fyv|KTtpCn)=#b}2G(Wp~k7x)`6tNic$NDWI*V(=U#F3awrya=4BQyv<L$#~7dkCpd;6D{9GFGAfWri3MbGINZENI*+3y#(9sP47t4*7pfpeReKN?nLUAJC!AR?O#loEKa-Wb=oH6~CxWm`cR%g5uGjB3obxjfXzdt<(W?8kYDX^7uSxd#T}=rhYqv9@E{&RJ?JRJYvy`$6Zn$O0TLESN=?X`JOJDc%;4bhjs?ti{b&vqB{fg+!O0Xz$Dc&E!Ga(sS8)%0<#4#7MVCbNEuJdjTN1&lXn=ImH-Gl}YEQdUQZaXnf_@O&*mAh^4E6Y&$qnzT*fb*mD!tp57$W2<oo0LCA0w8(t5?Mr_h~EK5AQAmau{;UL6Vte8dk6)#IxqHZ02qy|liGqb#Qkb@G(MP8$3{B}egCDpNxn;<<@<ebGTM*%u7#fB+EpaQxO+aL_>iJux!k%k(aG+du&0}!$xlwlit-ID+Hj*Ih&qNOKor{6{$Hj2dnt?gRd;QFD0tb#`o&1czB`;r(XFvhQ1T${#0e~^UU|ES<_r-6iI@4_p!lSlHa?av56Y6&9!VgLpRVHO@ZkjU=^lJ1=>bK`+Y0h5p2aZ1Q{gINnqnNR4*#6$g{>MEl+tjQ<c;c?Qu>fMzFqtZpl*2#M~o@lT}zd7iRtwlM*#7oR?Df=Bi1bz_{(D=^2>|NQwr@%6^Js4SYNCGkOomQOS~0v;WlA*bK*@p`}Hz{TU0iO>BX^HfIP!Lqem@UMry=VN*lIVs#7&kn%WOcuWD$XgFFBSasqGN!GuRGZy%vSFj8CD_tr+%$sOO|bArvNdv%K9EzEpTxO;rEPQBU6KRYEQ<{rObglM^*FI}ORJ4X_xYUc8@{Yi)K>wp9$DEb?xm%M+Fq*<Y?<e-(&8!^5S^dXQCh|Mtdt@sKekuJd8d#ewk$d=ep&taE5h{jdj3KwbZ;12o?HSlc~M!BW+D<5(oXei@8Io)<lZZWfVV3rzW;xf9&SI}FEeP0K?h5J(;+?KE)ul{L9g83+<ZIq{q<8c3BJrs))pjjglkC3J^5W7Np-T_gdZ3l7^J<mj=RD<fDnM9+il?)vY9~nReS%F8m-_vp)qD&Y~-jelqRJZBIfZqW1Eyy-*sRJZ%xeVy0L$?5xxFLjf+otV?x6$Z#(}P%DZ&3I=XIp?bfpSL+)s~Els~qQcS}K@z!SOQm*r)&*DK8O7UrYY%6)ir9_5R%<s_rAVZHWk7T|+`Do->tDfgVdhnqNh-x?t$C!4W0^fYoZ;O<1h)*kFw)W0@hH<lRPL;+*G?D-{w!q1Ytll0PC~S0yx;^PIEIGtpHHg7+Gr)tdAjlv#a}A5f52!rIs!@sVG?&We92?y<wIo8K-aUP!gIQdy2qcJWZ%A6GR6ZF6WeiQF+R^LL(*uQQCN^NU^0CGP{4`|msue(-Q0eNkVZU<p4@uMfl#a+;bQv_q1tDFYAc5Nqg7<dm3_e%_Io(AsK7B0|rYjDK(MhY96X-Um!?C3Baj7kdfn6hl*T`mJm(nzt&rM5)UQk(=%kMkYoGl1L(8A9#x@)4$4_CK;)bUN9(uFpO!ie=Gw4Kde*cx1SKu7ss@IkAN6LWB#82Q;ZMfdt+V;kqtrUTfMCH0}7db)8l8@BF^I<U18VPKX8@|d=t|5u7Hd~*stC0Te`1>M_V8r*UvoV$n9Q(SI~f4;K~!Hj;Zrw?<L`%n-P&$<^}}|O<*<j-O(Z9H2F(vV~cF1V(|=?;*_la7JoveQ9+5oy<g=_!{Fi?+f_jhe$R}=E%=|~)L1!FYZ|CpjU((Rk87{fsTVcR`=OwQQ1P5(hu%U+ApNpBP8Q`A63ssUi>ToBGljHRdcQIDARl`Y4OUBTeht68-v&C-t8Wt>qNY~WRC#DionxFO&9~q@%>g#6_lOW)^~fvkgoD!>Qr9lG(4zAYM(xw+oD`ZZCY!*{WUk(}AiGcpa)z06DuKOyq4wsv{Lae|5J0%liT7zytxY+r(u9anD<FysJ5E<QO+uk@S(?>Kv!TQSx{Yt#52wX$+AvliUwTBf9CNt$;Mo&$u$!J-o~9j_Sg=?4)8&1LdB3L?5=uDZ9wX~|*!_By0;Yiq<2w`}R6--Se?hRP`1+L3Urx?=MhkzbG0`+m6+*yy8UQg$aMch3nokCh|CNY0eS*_Jg21_*Q^<Z|C0A*wzLVs>SAlVBR&FF6doTlM2qiI5T)xT9VgjSZ?V(^+e=oqw7KR-~6du-}guU5+4B;)++T+d3fj+p-Y<jT=Vi0D63fr}Y`fF^P>c^TXKT@uSC4!?PA*R=P_m*SkpQh?a3iGc-+oUG=S4IeDlN<*!oeiK1$F3^5i?s1t_;ul0p-?UrgYbF<fRv3-{OKLoLJUz<N~g?QXJ+uqK(&tE-_$(NTb^Iz>+qR62jOF060GQ>+x^xI@D)uu!N^?bF4`Lg)ox)FUGqua#C0UwP*$wHqC;IqJGn2t$GAod^-r{KX+6LE#e{}@luffKDJ)AMx4B5##M1i*#1Gj@*+oVv4CGJzX!)$p2r6AqYg@2JU|$c81pnb$?!}NCCtfC-l<!DM$_IgnP^`l!zZBaW*s7Gy1;Y6TCoZ;+bA@v0&vrAm!M{o}?2K$!ZRV%?TOjq)wxMu}cqtms)aD9AY2@*0ych;dV3|Q>I#_utYLTrXcfmsr|Bh}#Rtk5IGeu|Cq}4stf+*L`k_$LMTIk3Pp-;FB4`-TiQR03$KxLWj^KsrP6rnl$cw)iUgh`8F_1?mk@z~nx<*)}+*40#trl2IX$y!uc>2L>=?+cs@?4FZ1zCQac63;)}IuuDk^n!Gt^q%!GC(C7ExAtB5WyAY5!e$~m!v=*%64&;2LW9q1iB;mMjii=Ld$JH4r;ZL~ZUPYTnWls=<{7CWH$?NQj3>LYB}}HnF5q~^g(g(;B<$<8fTGUE%)q%AayQmMxEoAZ9!!eiBTO)efVI;BT(GtMv57RNjb~)+1w_ZuN(`Z9=Lo6PBWZZ$^2kF$&U@}xXcEYU0Ag0NQ1-#;*Z|5{8BzS4w$9HFFd#wi8Wu9{jgMymFZP0knFH7ad>mJrV9|Ty1IPJo#QHIPgOXurN60@9$k!{oJ|LI)grL&LsuhF1FhYyF^Pd2E4DMN%+?~aAV_=41kzocH2v+JpSQv?XK`UIs^a~5|8HIz!dBQIi%9C2eVi4?m4O1Y9H&{eBh%~A4rN0w~=njt?y=?r*&(jj#{a=Wi>XFyU5*Z(t{aN?A^T1}{B<6n~hfr!AWs!&`ENv8ni^Bj|EfXLi54!=Kk4CW5hD-~Y0zh90ffjd4LhAj9=sz4sBYLh>2lvL)6Z1_8U>GCxBpX3|^k7i-+U7HoVy@!+?hTgMAm>F+-1FW5@6iqPX?n1uuo1tUg)Re-m2}(bsEcm+cyA45?Be)6wY%{e#j<b@{Rr;Bv8#oyjTn+sYvATWQ-d(LwdCyCL+Yz~7nY<0&>1>XOy8w(byr?3m>5G(*H<^eU^c3bRD7-=Eo-I&Z4xuM<C%&`)fo<n*-_(&+BREg<rpp^S>r@mpI+?Jws3Lr3l~n(&yx87*$&q-N{ojLiC^QLMmGkcdQmYT@gjc5Yl!F_iULbDWN+$<YkxJg0_4Fs@143%aXKbobZSSDaAPd?tzWoS_ZYCXv;+=7LL9J-u~^bDbH^QX4J->xal8KpJoy;B5=M0C&v!9?L;85nBS$UjXE;#KC<k*!$9>kAH22Yz1$DN?6K}*+)28s6YvO6iN6ndR{rHHw9HJ@mts9fyj9SeTgS^5Nrflx&29emwo&M-IruI%9ne)()VZ?g#ob?L894Ou$J&SRBQh?Z?SPSKSPI#qtdyI|~I~%nywjE?Ls-!NJl)Ckg!(kuU3QyaDHCSMZ=lOmH;@u{Q=xy+%bj{2LRDe|J=+9S!r?LD@zNs*>o?7r5YXy0|GD!(&47<=X!(trn!*5?9DZCu2l~LqNU<8WGRr-RNg;>`jbVuhqoa3N>!09v*yHT(vY@tGD-RqQRGWd&qhnI|J@liRjPjyK-Qg#JG`@w%)>z7E#G-%L%Vgkb|R0v61KP2sA2|0*#7#9yk*qeR-!%uvh1R(|o%a0>cFuf#r)lJobS^tn#WyFBX%#rV8N?xQc6MEH&f{7Y!W$?b`xz<u4Jh&5C;Z{EAQLHe80nq&h!_LAkyZ=ys@c#b9IyaHu$1V^I=~-QvDS)Rj5Gd@>b@T}VyU%;4wVU=9$b|us-&hv<Fe-%X=1tj6Q2GhIE5Ahi?FKS=sY1YrpjxBM<q3pQS+*?v*LljR1~2{hDQ(w|QtUKHS+}fj6M0ObB(Cp8E6{35#rgRVfWHH9Du&d2TTnh(CzL9U+gln(FyKhzewmy#tDrW1S3Y6QRp6F-bckR2LK3q5Zj=cD;Zb{D>;6kg2W=qo%$Ym?53yHz9xtX;E|`%g$-LLy`=Iyf@rsn($g?-s5dyn1mJlDQP~W5ot{d>tn~$kKnmEJmXpYp{vydYbu9}0=&8OZiJ`GH|D+ags1fc<*eNX;S=8oGAC#09Wx)2NBa;v}@@vh6yI%c6kX+E*z!~)_2`H6TxQjkhImxOvHK#qcQs?u;vBnY{C)+pDjVVkV?q|e6|qy}ou<=h<g=LZ3bWsf_`)<QhvHKzdzs`QUwR5LLaDhPjTEP&3x>tdaSqesaadkvHtgN;Wx5DhYz)XC;y&Yh3+@%7TAA+dTF1&^Ogumth$u5P$zEs}&p<HCE)=UAxzQYwN}l;<&5k}&mm*_Splvl;llGBxKKjLWVdV`l1pCcz1ih&CEa);YKs)S5WRR#&6qz5N!hRt@c*pBDkK;A^(J$ENSgf;X01@OExTcYFYz%X{&RWCjw(uSgqKstB^wwcX=atMKldOLMG92QG7gY!a5rB49#*kUXPQ2)W3O&e0B^l1AJ>FY~+p>FSDp61<DwJxHy<^{od6LYpnr=A&&Hj(}unAW4Rn0SspNF(6q6GThxLjvEkK=9s}ShK_=qtlU|+{aJzb^EOV%C%;<V8smBs&!CM9;qMO~)Dj8JT+<#VBP9Zdah>R+!Xvp?O<C9-&hd&{3X}ov)e#(chm$-~Q1ws2L3fUiww!Xj`}k?55%RiWy)>nhl@J6SMS|f)0jU>WLBzy#a%Xwmi>{m79M3qkx+`7=dL%;=^EkkEtEfYQwNrdWbnGc7(c;i;J&K4h=%fJ$)&a4jb_g9g4g86cXU@rfZ7<O+YGbrl`QfmJ)PM(`|Jm(D<?yj*#)-Hk*fC+caB<wUDSY=I^R<wIs4+QCPIB?plg>)Zh2GWi-&k->BKGt0ZU_gB)Mr^z93_0-*&=N-hffAPk$ez&+Cm2$kYF28bA9W@P8W(%u0(Qu-Scaq6SHe|s+9EjkP*}Q6L3UoV(OO|ifP6P!inXqrNCAfXslZ0I7kuRT=7r+1gDMx*oF&B%>+QY23|Ujs#Zm&B0RGxDoI*w<Skn(3-!do7F!rK*d~G`QS=d@W}fjIO2~x)OsuEkrd}jkr7FO(#mf3rlmmf%#u6&_3Fxv;I;)NRNjt?)51^Y>aNf+^DXTd}UuceGDGo7EPK^;*yCRfMSY_hErMQYz$8|_@Fqx%o;i(ke#Q*i7l-^%C?=YwrFCZZ$h4L_kaY{|~pt-$HNDBNuR@!sagHBM*7?iN0={+`~5S1;+MY)bWwvYA9fpb|E9dl0H$Iy>R_UC{fxJo@>sft32h@NE%qQdrus4P)HhdGDH(od<75wIyufOvaGY#X#KvnGI1%#`KUg@jUog>0MFU|Oh4nxIf>=zDNe{_}Ve4dvui7LECzKnI61v}Sg^7l$Vi++<oogWTIOe8Tw^ysH#@l1?7p1@9s~iI4o-c@oNm?ebwuXQv_l9_ce>xWMd6X+&85HuzM0g)BNCOyyaIVIv2l^T3`g6@fiR-TB9MMN8-?xrh~0a?x>0Pu0Xqcgzgv+uJy-R<@UH?<XJRvFw>T<&B^!1&9t@+=O=1NU;GW<e;%-w)-0sO`+*AS3A-&C~<3KKvoy+hC6!OsL9b1=pV}#_#GZL$pzi)hl+y&Hi^42QgteN1J;?VCR4wTs5MXA3u@(I^<lhJT1vdvzXo~$v}W;CZRiX!$8uJ{<QSwRlMWqquKX;i_vx{hj13VzTg8TZPs=1;1AB+Go_!zmg)n||Suui|{mjM-8FO1Z-CD@M&<JThH5JuHTPi;(rsXAKj!NFnOQ&!8wsI-McgTjl$4ylt8<xl!EvA2B0|PJqqv?<SD1vN*r4O>WvMJagAlM%eE@kOgW-Iijfr$<f7a}iLB5cWgrO_j{N=w<Sd`nmg<tMmyQm7UmE~-OLOv!MUAq(?l3{xN&t<uVQDA}pADk&G;JE1O+RZK6dmzHgINu%JP%-`xYcDq#4uwaPT&poMh0CCrI9SEW0k<N=P`$iv4a)Z%Hx!<J0X~sRBu6(oetY<37hKCv2)q#99K@epIdsue(i{-;Uwy*l6(2dn;=MUz&1|=PtXUufW-`7tUnPNRVWTc6^rwZW>vvg0G&*&P9M-B4|C;Dhc68_5t6r0NxZi$!%BR?3?<3lU-7*oY|nlf%iV-cJaTlxI}N|b<%-x@DJc5y;tMXHMUeG%YofOVXVM1hS8GdJ^OJ7BFHw6rdNH2!M`z2m7JP(!tY)tV;=MTElornQ56CJ};kevjsZbnFWO)z4@Liv@}#K?%&!k|9E3zs^fva|bA+u|{;pRTisq0J?&~zJQp?_9wJ|*MTm9>(!^W#KCw(^3Fr_-`r(s+H)Z4Od-ahHzQ){f`y)aKl0N>WbzZMwgW`uG%5Jgl4q6Q=aRit-P<n#^EOUH3}s18%a5?3I`9RWD0rW>c2fzr$r@8qOFJtAz>PAW=KqTX)ij`wLjQ~M@m`IYG16v73$H-jHf#>N_JS*FF9$EuHQLyjX9?L*o&&LqcnKz>{d!C$9xIaxGDxgSjc64ywjRrSXF{SVBX|#k3srMe)_R+ki=7bS`Gs8K(16D8{It;7(3b<p@bcl0zOPIMib+wa$J6e<%p_3oWt2TBZ_hwo`A3LK86!L^`)sC9>%QVfoC%w?d`Mjr_Px4>6K<Jw&nesnVbHC&LXV55<-qpwV+VK=N^W!cD4dI1w1kH3DnaJM{EQztL)?%0aUsj86{ytM=hwLyft1*{aJLxR(z{B{LxB)AP@Kk_R`v27tFxRRk@@8{W*ddfDZKE27LT~Jp%YJ`j7~aRk-myZpd2t3_?_iopOc6<RXVD46vCiyouSnV@e3co75D&9r^V%A`~Hp@gvwF66_zc1qvi2t%c+w_j~OGcc@jQwG}~n0_nj>maLodpUp3{HtO#RB!>PF^C6pFkF!}5da<E}ltebL}a>0T|1Zh-1W&yr#3h`pQQN!6}pX5>dr8}*NIo>r)IZ-PNk$9Hzk(SK3Ig_mM&F5}Joq0x5qin0{aSCDA2PeB=VqnbPE}H+Il3dT_;rl8>qJb!8&62Qg?MvCP27StN$C+XUTu>j9fl#eI-D$)<{3B^uiM;(XwWrBy4(SqQh1NBgzmH8Q+Odx&`k*-KYpU0yV(wSOM-OFTNO83E=b+$w-kLq1I8WDq^W?ga5=5bO6tdD6Tj;xmoH>bb{u^-{q_c@tEK&Uk@7V*C1*<=9G<M5Y1hh|IU#<<lBv<!3)<|tOCT&Zh?&%F0cKIKIVr&310s$u#dpLxq@8_OL?)6d5;F*=gaIAS8nWJJReyT`H7zdEHzLN;;$(7*g(+M6DLye<niX%_MIO^7SBVi$nrfX@S$O9)n)^IiKb*#;Dr~|rR%~*P>7t)lBe2<8HH2f_n_yH<3i*2gMud~`2F&x%GjGmdOE_!+AcqEl6H%lzj47mg3?=hPkHJBZ2<o}5^9j>Jd4#hM0UfJ@{Kaqkvx^|fy6G?Dhut%jw8O@)E>=KAAI{dyv`kp)S9eQ|(FNTRUitRlZI&`^zAOy)N$ypRVJO4=suZ7+|AYy~AlkK@T`^k^xIrMzz3tyc`26KQG96MJ)dxgYu-QIuKAkMy|`fn3?l<t%LC0O~)LU~Migg7L_vPz;kf6g;b>i3#urRG4+F-lgdQGM@4?Gf}=oniooLM#1-BG~AOy8(z!$(8UBu-+%!q2OZt9hRm(y*H<d42R^(rQF~H%FsbP&+v9TV%vYI;V6&i>=I8jr#gNVJ50_yd^XU}erC~cNp~&fmHZ#ty7ct$ng;E^>Uu)1!}TAb{VKe;4tE(+TnE=L-1u+rqu0Tmzx<{0zmLIDtB>lpIL}-i8!?QRrFz0w{VMUVO#F7Qt2dUO!M%bAfD=)(IJV?pm+|+Z43-dyL85*rWT2vl-X@16fHg_s;)aqwSo!jg3N9n4nJqz(2hP0Gy}3~7LJVlnk@(08G$L47yIK|19tLziOu)ms#{myob$y$YVujG{8wkyyd8Z#)CFM8$$c3NN(c9LFc+m2W6{ekNc#VS?a7S?HzJu9H;)WpnJ`9o`>&fz0akrWLpE`gtC?bbw8b(Qze;#C<KAZvqO`01YGBiN41+R$cwKifT@alpikIm(^5be>EEq}+GbEYsynQ`M>Dvf<rKax3Em{Mdi{wM*F5Selb9$K?J0H^UT{0xUPw-wqc)eAI@EvoIHbbZaE@Q5IXU;t_Is!?Q6KXGtS37gK)jvWCp7$dR-gl-(yWPdlR2)b^&k3Ez!z0+k)EtvRC3pqp<F^rWa?;7K3XVbDOLwbbVRCUnZv%;G{CTg6jJ#klX9df~|cVE5F7`g@+P9{!tdQ6tgROnf|&1lIl3d*{Ooe`%t$3DUY3wcw4xxAgO)H#HSTsQx2U_ZO0w2^^BK5|*{9xx<c2%ZrzdZAS)Rf*7(yK%Ul7lJee)U<_Pq!}2jvDAt2Xy&WKpp`e*2!z#3KgD<-t|WipZ&0_1#MS|t8s&~lu&9hmduA`}25c^H1YnYeioEn>=i73{$9p-ebpzKoQx~#hNAYbbP`m*9K&kH~O5&i18;7+0)TB8i1>5?j$}4D%k}H#nuL#=k>@wfL=a-1M=BvWAxqZQbF=YjK5?NT#Ob{E0Vp!(6MBrd7aU?|jwqiM2kb2a8Ox@0$BH?wbeO#xh>64`Il;EfAUovFhn$v@35G@RTM>qxvLhUK)&ODVc;DNsniMvR$<wAm5<~vw_LHNe}h;;LpNO<(~3kyDNx(xAtMse+uD3uU|sRCQjZn{q>0{OqSZY0NWCmE*OKq&w_B7fulmEMEa_cwHON)C<B_)FzDN`DAGX*I&|gU$(H;$$zJ&v)eWRaiy+09)+rIvFoH%>rd(ARlMOSd-qAN%vx&Zwt%=vk>&u+O)08Fu8LF<qE&lW}Lkb6|oj-=q2cFtFrD>0gKaU-<AkiYCGY+V`khDl2we#!;~qICD9o`e+5#ZC`c8HYy>{}S6dWSey(DBHBC*-Hv~Lv7*_Q(MUZH<Cp41dGfnks-H@L!cKK#Rdxz1SEL=2~NyOwXUaeaD=#BsrPu_}UKVfFY!{==m+%^UDhVYE7_|i7vzFoUhKAgxj1F>XeKnxvf3x@g1$Rjp&74yAl1c7gZPwVVG-f<cnVSxYQkidcxny+=PFP(YMD}fJG!+L&z{K^oVaj8^?*cq+7anR%;ynHaAJHFR;n3*pMJ0U33(BBWUmvImf2W8@@9IQ*h%slU#QnP@h=vi6G+1{cZK12u~t|#V%h7z!^@frQ5LeQ4)J6%yFEPAQYGf?~{{CG{i+^souP=UnZ-q$O)c?3nK=uzQ5FNM|tUAD62I0&nC-Rk@sPpRSDg}zCpl;ET-8fA@|l(e(t8-0?Ia8kuSaZ=GcPP(JeP8Q^(tCe;>D*QM^?MLKqjZP^X5G<2C3v*7f1OYA}v7rzd?IMBUozr-q%H?YYQq@Iaeu9wH@(?^p9#v(vz6eQQ)LK~%;a%F<J$RIW4~G2&1g?4Cg9)QRb-_!!>O-6aABN$@JWNd-#Fw=?a$`Fsf2~pv27~gZlOXuaK%@p{EU5Q|`I*3hxM)2s*c*!bdg$!aEUVVt^46!MA5;Ys3Z}T4vguNvI1?sTouLQ!T)hi*wz31Vz2PY{KqM!$*%t0q!H=;QF_cocYAG5@b*|L{l#x{gt%?EQkK2t|yF-nP=PZpulL2iGtD6sZh1UQ7TJR@MFaciGSK*}Y$6B!nSM<NPq6o1jQBJPhk5!D=<yEMs_=L?Uc_mfCf)Sg{Vx|ee=v4~H4Zr1_l?XacNQCq^u*R)WQ?(cNe6N0snPV^U4S!Olr?(F<q_QBP6-o;Fg|s6UnRTW6G?|_edUeBJnGHn)5%7aYCFEQ9_z{<_U<P0P3zaCXShk8ip!mSQfC&K~#f<*UZE>NPx$Kct-DX+EU3c<R&Or_4Tx^Qc8;)D}VN#4_zVO<|=i22)bNZ7T-hpC?)KJ=ik4^lLw%Q!1c~ZJRR@`Qy14y)0y=hKo@050t&)1e#M3m>iqr{|MUP$)P3#W(5{n1OagEf(yX|a$%$+4u6Kn1{BIM7us&clOht#5yA=G$?IN$s1x$5TEa3JO6i@!$@|xjU6+Qy8vKIt{V@p)-fC%YhiFAjdZwrY~Tt3D}1~po?<90mP@K#5#K84h_8-Z41WzJ~XQaKk?0;uYLFoc3&orxfPzg12YRpn*lRf;UjK#`=*Tf#?MpdjwibWSz7qgL2x!~wk<aEgu9{9`W^!)2x0`$L7|s7ibe;o6z43nN^;7X7l0yGVVBWkV+0?V(zE*NW5%Cr5;7O&vtg*$SDo$)PY1u()^x^3=mspqYwUR+23*12=+@Okez=g_`6H==e;e|Cd!*7Wh9#UcZIKaz2soTtg952vs+0BUa4=)+yUm@|ePXZs6pGJy0o?ZcgwNH6i8Hvx$#^^*Zi#oXQUp8qAkP5<Fp7tb9<XI-GZLIVe@iT$Mxw!(mDQ#=1q8*b;ko+d-F#L9^V4&Na(BK*8kX=x%=UxJ<q;@z4OR;vZ0^8|PWKBxZRD9zp7uBg7XLkhyxO(T-YbGra+pX!t7J=rahxqswCy~#2UAPW?Cb`LxI0_5O_s=}6#Y=#HGbYsd%-9bSKx{%niOqT^9(^k2T@e>!nc_!-JwK0|2&4>!fmIPZg3IR<{k>v7gN#GnaXhoFfqk|O$xRb8{lV$7Cu((-$k290c8o%LgP<t_ED+ZdOzFbB8{$I%IXlBOIyiazT<Wnhx&shMqpBbUX^*g)wm0vLzU(P(-Z$L_j=_ItTk}nqjvUT3GZwq_k+2(gG#k*IgXx1$bQxVK{6H4BSrH|6k29*26~5rZQhs|nGrIz=-CAqhAJzu&T?eFKffzTFfQ&<oc{Ent*qpY3Hs~GidqNj@ne<IHmaL>8sSF&;`vcO>ClQ3GPlpB<=*GnVk@<;wAZ7IU#Wz1N4P_I_z#L;M^l5gT{4EOlKzZQ7>dfIxqA}Gi5~xXf9V6+mCaNsiZk08=V7UHjz3AEmvfqsBU~r#y|<)y!N#Bb5TKYiA8MQnRn|uG3V*Ew)zK~(<>KppKaYKco?uX+wHVRRoZDxCo-n?9W9u1u&9^$k%!pU8@JHf~g^*8A7S8m$;Tez&@RxbEJXhit>!GcV(wZUl_jHflzWbQEGcQt2HYuX-K+O6a(ag5#iLx%kcXsD+SnD>J$Y!W)Lsllgj^UzOXZW+<rA!Cm1mCK@x2)0$fRn}YyBH6`5yObsP4RIw#ROLJ;-#8wGH3nUY>S&p;?V`=&qOLT+?AUG91SlUkcH+|elRhK@YXYf1Vog#0b!1y`@pp`A~d%vPE{=jfi{^vM!L_eI59C~EFssOxNL`w8`;b(RQ1P*)JX{eVaZQiQed34Yi6UsFxq1Fd+PC1xpsYpHME(>Z0Zq*WgA162|IfUg&qZk($F11=Ot2!WyL_RKSR^kQR)rdxCIHvrH%SB@BpgRBfj{zo#lvGp6<~S^78P_glJQ_4f2~`93im61%>#g7j^k_K%Yp0IB)z7>|gMrvhy__XJEJ{%rexI`z;?;YD^(RDbP6gpxGKRLk;Az`gB)p369h^6JNdB!leonLoU;1z|Ssh!gu5M9Qua*z6?yK9xEf0S7=O9g@AtOn2URXnEN?+*@Cs51HXf{YR=kuU)~T~vuQ`C)Gm%>ZA@7O0~h<lV<}h=*4Cr%X2zB47t(=Jo|f{U&?Z$~2mYAI;;5`3MM*Ct@s2&E=zW@N83`$yHR?R8r4=06#ktKy7JKKyo+KVZ2~Qqik2^|*crL6`jsQ6w-0mgSW)Y$PMZ8G_3ct=B=*Mk|%70;W*T4TGV3F+|QtIEyX_HS#p$KDgzc};A)7iPe6xO$FD8aX+0z6v<)=CR5?K4n)_t;j1Q?7%kY@LggIa1;0-mYluJ9Ltn`pL+0z9AhQbah3-8GsVv{II{e{Q**OXvQ&^v}|(EYjm^@Q04ow2K;M^wkZ;5$)h=(9rtIr>81dAMFcI{ZKT3=q*Mwyd-@I7CYUuA?^1$6nU!U0opggI1+xjz!_g?(_m!06aYFO)s9AUuDaUxr)cKDy@uT>#PB_c}CVNFk2DfcLK6-;1#m@*T2Pn24PrJ_JMVz$)cU=f>-pp+mS*%8@Go<l>LYP9zcvQ2E`~2ToqhPF2_#1KZjy00y-KQOg$u*0q=?c3G?^QmKvv-kV`Xj*+z`YH}b&x~r%CN<;Lq33#LhrvA@+=+1;kp@`^x4kZ6B=ru{XJVcp=1Ci%pfvCT}Mt93n0Xw<R+#QLBLG?A$|aE68md(gFHFkw{Dqc&GMdN|KmN#Gf56PmcNGN%JVAN?KawsgE2Gu;y>~jG}&R@6ei?n7!4mc6A+L|zHe_u%g)jTMZle+o%0J41O_+gpx|`FxPhf(F=AMdD4B+H{IUTaSaYIDF3+(H>^@JWV=l{hRRi6ibd3@~2!Dy03S@lYtiOhbG2a>L?dHONm1JwPXXs3ieUn~5lJc4nbT>@xH06Ia5P|~zfZri!Uh&VLR1=UU+9J8_#`oA_yZmtng<tRKo^aDnNPDI91IB25IFtu=&oV;wXw<`J8y3QO;ojc%F;n&g?1Zq-FY)4xf=A^oW*U~F2aty_29F2rH+TkSphy|RM63^%HpCQ{ZScvtSBR&M@_M1rGnB@xaBL{}wnK+tBa&DyKq56LnW=ZXiL8n=dsO-uYaSOS!n=ScY4!{SQicm`x^D_LOuem1QW#1Ol@BfEum)>y=UyOXLvnLMYCh~|Yvip0!k{fXSi^c1@bkJGFnHOs7Gy{GG<*F{8a5gp*_UBdZ5qRH9Zg{^*Pug0Vv?FZOOn1oK+F@jyKO*4KV*@>63s=Y3k8ysji=CkVlHYyxNB>|Jd!xyn6Pb+EK-{kxWMc2#Kn`rYyNb!KfhcLj^@%JuzHPB%wZI*zF-`@EhTe}e7p@s|DA04d(Fr^=?DbjOK)r8t`grlY&T2K;cPWM6qIJS&TK1+umXMaRXoT`ATT#p38aj<ES1<g!Vy?OCRXv-XJH0mPZ?^ZW$uZ{%OL)gvfYh96on@G5}zAT`Bhi+!%>q-nfUu*CsAE-sWjOa!M+A2QlkGgm^N?euE}CiO;UlO>xG~GyU_}Lp{ou;AIhRlVp~)vvWwJo#GiZFAqBxmxj1#nHkx34#{;Nsz7AFqbB#{Y?sC8vJlc_CEtn7PsOTo7!fO#y4#G}PsDQ+WvB3sqbZ`<px3xh^uuHkjv70MrvB{=_!FLqs^RCa<&FYZlXj=gFTw>dGF)TtTfqpM{$+=nC(XGaoyhT-#JHT2P6|5VdI0AhB$MXVQqWaI=7%Dt_`Bg2ZUQp24|NKgTyZ+)F4I3Tb2k%y7Z(lG(srs+2SMv)yuiP^k5{?1VObao^l3{>!Ajs!G3HsK21H^r36U)Cx0{~AC4$!MhG~tVKbGqZWsd=!14?^XUnZaP#BiRw*>dS^CcM119{0iGF2Tn4Vi1h!c#1<VQHuxLT;mQ3-Tf*M&)gw^ax@wn%0Fyl~_(GnHJHEv#LmHa|+Ss~B*F}L4CYeIXOz=#%6T>M*m6tI}r4BUn#EPX<{iKV46r(Msq9TGtea|$lqiZ&vn*`=z2KL}-OKPz<*?K{kU)>8lADu7^s5vEQY+|)E3_y@TO&b(~J%yQxE-O1H-0m%f6%*QoDzJLH3|!=er3+TA3@D1I_NOAW&d&gvP{j%Lkgy;^+%tBn=mfU`e8s#l%dI@W-6AZu`>Xe6M_zRR|7yQe8s7tYdazN2m}09RB$*tO?*_|>zSZUV`8}kc*n`-ngJp^)yh7t-y%!HRc&iHiO6b4w@HgIk2#!a`b{IV8Ympn@Sj$1jq~GyLbf5>O3-Wn=M-((bn-_%Ch<0yU!vxK&A$_rS4<^A&&7S@KM06T1F)E7~<fiaKKs7RK&ms;0hFMC99d0FP_7}9_8e<C(2zOD(+TJ?GoYX=b0WJ&^s$|d*H4(AP%xDxEG>zOL;R_T2ZnxF?kL+lGesZ(M(l-j}O5cEPT&IH_V$Qn^X|N)-gYv;+$@m&+9>%e+%L+S<*Jz9Y1#Gu4&S0u42DBi*X5kQjcraUFyv!GlRX7y`;%p7FN4u;k9zCiU1Z6}ba1ey$yF5Nkm6n*BB?^!C&A$5tqr3M+f^}Wed~br_w7=XVZF#H1v^cNhx2xCcyVS|pz%-YL?3k@pU$cAY-4^k5`&RPNGJ2k09`q9iWA#Cu2i3PXuk=b<K5W+AaFJpF!^)vP_8u{bXBrMSEKevufK*(EWp6QNH+g@5q5Xb4@n`r-G6kwqB(=o1B|IGhqbxT57_tJmHAVyzbO?%Qw(S6#R1gi$i`4xK!MGkjSDFS{CA6y$=zTD;JyAFQwQroCw5-6)f{n5FLoZcGg7mbhU#k=nKv~1?V;KA^xm=cKcz8bS6^WEq%GAqtZ<yy|sCi>Bn_VDGoRacvHM}bMf~%_l{Kob)sbJtP$C~3v@zrT<Y%jOYY=b&vA^8S3=*2r2RP&>v(b1qU*W62gR-|EYJt$tSgZR>b+M-^>yon&@-Dp~NT|+*%vYWif-ms2B;GI8-H6HD5B+0h5wPK{S;s^+2LPb01C6Gqdt(2={Va8?i(p76k%2pM&`kolxaRODHU%pPV%2b`DwZf+34*-Se(Yj$4yzCxZG`VzeYmG>ab!RQ1^>oNd1v9;vz0IUipXDtelEICwtiE6%-`ly?X1mX|uhe;)tkYIcmiK?`M%Sd*)jeWW&W2A&(pPB&2Lb#Xzt1$`h0kZO`3XRnr`5+9-hjx}{+NV%y)KE83jf3yv_5!1rHeSR-p<y|?@+o@=B(e_DmW*gYaPG(oX_>U6gnLP1xk$d4(zDOpJ1DwErl$&Ad<5*j}hB6sKi@tdZ9tTB4F;x-(vo3EZ-u-kMDLGfEpHDqr@QMc81$~4uQ<j=HG3zYP-1Zi?3rg1cnd{#OD583Jg5)RjmuH+$nSlpo4Bu7q3fysR>t15V_ZFN9`dRx7e7UXIuC<DlH1VBtg`328-StovnGzMELEdjFA)8b?P+m+A|{-t4lbEbdkJ{f+I4$Y^)&Q6j#HCgWV4Y?wdX*@8^=>Yjzyb{rIcg=%EkS{%#L?m!GpNBjL>=cK0iAW5km+l7Tk2DQq(w0<2?6FMv)|fEplz^=Zx1b5d=@z0!!ggB8hHiDAIb#OIkatf<<g;+J-ihp9k{m;enwHd(WqfQ*E+rb6aZ;}Bd5jDo^!9>Lj2o;YpjAOa_^C`uYuJj>Gh>C5jj71qan+BdFAyX4<g3;DS;Offnv2_SQK3vs*V9zZs<_})q^cs-a`^HlBM0hX^5E<s`Q4gXuA0Z4yoR6CTguBJ-HBOP=jG)*|!KuCtBfFxWzc8=*Kl-P$kBaD$XINVQKddxeA6Mdoc@0=iFo@C^?K2R;C*MewM0_<%|F3qXw8L(woYd7yk`zZK5@l<Dj0;7j9aHz0wU*i1KsVb125y|~)P`cw>QFh>5Y1%HxOB4Oac26TdmleiUIQSZVS+wCY?Z+*Zq&dw`6G`t19PC{R8N!;cT1JqzyTalq)EXe<z3sw{ydiN>m$3{%Xu2*`4wk_=5J+LH?7vlAox+XN0y42kDas`a>1U5ls`*e*0R>2ewO09Iz+=!?t(^WFJb`^l7)*9WFVJ%HU@IUeVxu{GoGm3-AqOxY8`ytLNm4{1DL8s!0|_!@Vgn<|Aks>Cvd~_l2%ph{{;3uHW^LX4pn%d{D`YRZj%B#a4!DYi^n6L`;RQ2tM*O;&)A3)T5Bp&9KBYXfKmegUFO-8X0~A;Gy_O&0={eNO0EZhd_2aH|B$Z@}^}wtG0UC1)(1dhI%|yYRy2fIxm#@_2Ud12&hQzHDjU8mYC+!QG)KyI9i)+IT@r?@_t^5YOEBRjpcs8>wMOI_?{~(g{#bCa_4*(c?5wAk58Uk<*2F8?zQJ!<pc|H>~$IHr1!YD03jF$wRDV$GHb~6C1nBmKWt-gC?QNwT6C{H!931F6BXzM!Md+swN%4*6q4R+N!_!mGzrk-OOSDK%$37PUBDOkszobh(iMPbd*#`t*F9R7?UB9dcK1rJTlcQ-wFgt;ya6r%(NkU69q-4-o4*F0YDx+F!~7DgzB<Z^)|nfM(E?a{W;slQ=1Kj~%UA6V1_(eoU8Te0x>R;;`R3y2~oiDuwBMH&!Z$+>tRN+EJqBChAb1Gjj$>CBmZJ|zSmg4(oDmCsTxLUketN}|+ZV|Z(A4|#4QDjt|@lD(u2$7R^{UJ0<Pw2)H*H0b^0s47w{XftxYXk*eqG;o`K4Y+R8v?PQ^v|9ZCkC8ZGM2tmv*IJ)~CT%+fVlGbPXImby?fH>bQ2?TH=8j8$mJe+sci-JbZM%AeyZu`EB6xE=ZVFy)>np+ELN;pk>liLb=eug&sg399KLQHFog;uZKIR^Q-Oz_gps0djjv$UX{hwiR%UNoLPFXE`HF)_jv{XX#@j^`p&wD1{ioQdB>2(oB>wmwr4<sd0J(ZVubu8woiIY46O|OTV5OgPLj^eIKp=6U6PKW1RIqD3jBK$$DoBbUMK|{NBF%3OS2&oAYqp44~u5WDaN<O<<^-h6b)8!S6%!smxwej_&Z-)GZ0D9lVYxB*UmyI)Xme196QY9IWjq~^Hi|mvF5YC_(%Nd6ECd9ka7AD0u{~ZvAo@{~MC-+wx1cG|bup`Lb#Oeps<<RB<h-?iKb4}EaRJ)KG)PvP*PA#(TpgP(DQ9^HK7qhqIl@B0!V&~%VwjO#{aLoo?{qvL#7iX$HNcea&>6V4X!Q&80H88|P=?AF~7{scPCVosIa__}7>a<`S;F_w|7Zy99(!|#Wbw_A!WnH}@4ngzw=<M8q`)biqjTeZ>oeSu1w(98S2A6kxhu<hNc?_bFrWvI{wn%xrM*>9>op@DA6>z~*uEG2a(h~6S<@=ib8Q5(YIN0qMLt4|goT8P48HgL3^ui$Rb-uDtTo64@j}!waH7`DL)rDY)N#VZEjC;uiYRES5thah9Rb=8|aX4(2J^MwQfGj)KnuUT6OUIg#1_5qGTj5Qy*QPfTz*|LN%$}?mWmWbzby#s@38$-AFazCm@`R`HNMag64CGDerMY0jK+29|9ajFhYd*+W#Tb&he3wLkSvC}W^N<-=h&7=V?|k<~J`KZHKaQEF{+)KN(Pf_Eo-wiKy1(q&Y>qm@=wAtlJCc7T7;A^k_5HPH;zKRuXHp)!y_;nNl7}<zx87}tqHANb6`ttO38WIQa<x5SODk5t(3(_9ea(rgLK;78bg?pp_}n853y6@w4Aqk4WrtNa1J)hT28oJ<-}6m42zy7?b?}gkZV{%zzl!-LprHG%D2^yT$n!D$H`Rh?gA?t2W<k<=<k_{sFmF0gBo$)^y$VUe7cDQlo92Fb7c-N<^yZ;arKxu^FC!tFlR9A+n<#WC9X61GnjpcHywNtxaw#U=XIM80doB-}XVsnKe!F}x7V~2aX;bCq>kz+_#UBo$;P%Y6$?;=DK(-`G*=#jnfuQaK<V%>he+-T-(7VQ_g5$al`i57wKoM?QKtPX2a8%HhAqQkML`eS=$N{?gbJQB-r6&?Jy{X>n8=*FT6eO;@b_}>MA@q@KwNKAfo8TWHDpNzp@+l}wYD{w$FJU|XL1cCGnC#aSbOk=H%xh)uGv%%|T8^)AY~RtpJCkm4thH5xM#vu)8o)J((XZSv4h9V+t@mlz0VZRY*p|lQai{ln8~Cu2AER#Tob<}79LN|m?3)~Di9^fQztyqI>Oz*egoaTZ|7#%j{_82$CX3>3Ok%O6g5`Tq2DSK_DNKGBvaD4Jq4ZPAHckz!)IN-!!a*wodKTo=_6t~Gl^ourPo?V)dsPt69D6SX?rnNbiVTL-M6;~BBkCf~QntH7TqB)kahym73D4v`(8L#fHYG7Y<T)Ge&I++l-9$8yZJE}qp{QIO)k+@-T;qBzFgdhYbdby`yGA}&l#vGHlif7FW{t3dO@<DJP-GkT3ybmtgS4_#(2~#_9<6S5pi*|UcV9^2QSI$l$lLzI7M75jUEr6<kQDZ)x4!W3p4d&nfaP9(9@=kz1qK4Ks2tJWdy}UjWV7;GmRC78E4HH{iW6AFNMw>;K?L`QuSu^pay0C4R|J>-O!e&7AXr%;sHQBUPgV9POBHgI#V{FE_PU@a2@bhacAVZ%Q<~RHDP<jf6P4|2AS<YhXBGx+NOVsnM7n{Jnnf!4%AZg|p^Yz3V=pi}OTTVv`?#-M%-@g%<Lcgvssv1IBeeL}F6yI6C;7l6WGIBLk;l^&WVi=#fQ$ws;Xk)5nmy({>j~yBc@Yu&q+~4`2~-u??PMU9+y`JZDFzI+T0Za35pkH__U(GAn5L!pp4J?R1c6<|{|UX#b}g3rwaq$=LK&y)9v}JlnGI(1*r(VCWM?kEl_P<x8&bCl?rinL#AfLbkW^sOl3ueP%~0|2!z^MR?ktr~2<K*Tao2U|1=`a=PNIZk$`)FlNCU<dZ-S4hO}cWaDIy;EzS&xIouYcksImIz#Zsx;ouv<aE5%PZEvUQmW&L`62h)<s0*2_-MV~|P&17UOe1M#pgR-vJqMfcke1GpdakOoCiiGc)`+1#pG=GNRJha-m0X4ZrF;)D$^VQI-rWgoqmqgv*6$VVb;~c+lqYY!9+Kr_?5!CrcnwujJUfGDfX%JIBjO#J+l9*OoMUpj!l&x{}b^?)CJB=;A?K)JDHH91rh26bauD>kvvr9P6UCS#sUZJbe`v^^8K*+}aioV0l?ZL>*_`RAuQ08_Hjk_REPT%Ts^HnthKNmSL^L|AjE5hYe%Z|k+6uWBH7|V@D;;L3WmX&v(S?oKWgnH3u^V_he?4<;K`rhm|4Ip8*k1-mPJ;xK~b7SsGVCh?bsJk?l=NZ&{*bVp&zh|FdVo@%#0`(5q;YdpA^nTxgJ(H|l@;9P07j<sJQ(Xb2DHvN)p+Lp{qJ?o7){iud;xKrlzlCU59VL|L%o26~8U9W$WJFFWUs*8wQ)X8+mI3P!pt#*9-+71~Wh!DlZm9t!^)TRGPXNSrdsd+ZZY-AK$2Trnv?!mRlmx&ZP0$e_hi4Sls-4+EutjbvGpxE?L^Eg=$iJ&UV(f~+B=yV58O&+`tM(GRwCN1aEa2%EVUJt5uIx>5_7#juzbi#x-F8o;4lNlpWNWc9<<hBkRSN?dWPxAF#TfD>r#=MS59AX=GCsJxttbs!8Aw4-Sq;^Fb{>S`!RMk-L^2{jdOANpkhp<81q9enGu`WD9G<e-eC3<dqgv7XH!3;SS(;y5A0$`y0e5;Z=1K+um^6P>F-xQF<{0Q(F*;K?YRIZo&&FZ5M1w09N(}_ap9SSCCk(Jq5)^xLKEM&2X9a@kkq5t<GYqvNfm>fi1R1bhme7`tHpS9Pmx4(@GemH(xoYHy+uhB>h%~i;5u#oUOI&Y;;(u|S4wPj*<5<tV5`~Le(%>IALCpB*5hF<;h<78?GV}^x)uDX4=+Da`dEWB=mLR2v2`-?H0;UE59}fF8ykHd8{{P2gIA<<6pKX+HMrIuifo6|fpr90p;J<>z7yA-CJ(IaEh&VT@<hp3MZSU^=2WMX^k>q3C5N^CodS*Efik6ZjmC}q^Z$L8rOGH(1JIi(P%%aI^XPC`&L&-08?#}Ex!D(*83%XLGGFT}qRuuZ%qyzVr1*OjbwK?9nZHbjFIT7rudfAx214&1qmJzJXk~0-eOq#WECzONR5DP`<Sj!X$H7;p$K?mpnbS9*6I=t5*SqqU*l51G&Mu7-Wwlc|F#dj~D*?d7&T4Cs4gg$(HtY$#!Gx=y8snYhUHvrM}c+tdb^@cj?52Q5T5%N}y{Wc2SQ~PLd+$bV4SZ);e4Z&I^-YE2)JC`Rl^K_Gsj#;al@?Fn*tN9~-RzEx4dpsUV^q-nY>KG=3>$jsmTxn7LJ7ujLgJd=lCA)G}PQrwQU+O{tv@le1xLGVDjNQA?_|<io_+)k1j@0It!rx+NGQ=i7Vaok2cB1&EN@H8Hf9u?F62w>S)JOEZ!G%SIHdtNt)w;hF2p=YFo#=+}l1716sn@nXd|TXYNnfm6T7a=mi-?0m7`rH5il?AeO$4l{#<qv?Dn)-Vq|KKXI|&ymCp1kUCjAZOTlvI@_-PwdDZ+M;5=qPS7)Xub2V(^9#KV9OwhC_;_03fOX{T(>f^)>tDtkZEv1nyamv_3QZ(nw1@)~rKokY@sQNQjDlb%Kj_WawDnE&A~pg$FDg~p;S3aV6$lgEf0*3QlEux@{YK7Y04>S+R#w<jVPo7_Rddq%U;E|JTx8QOZ*+)jj<MyU>C75NLCw}0>n#*8sga8oQ^z(C?jt}N7=aHImq`f!wa&7R&3V>(i3X4QG5Qdycv2VhJP$aF2qY}Xi|etvUkY%!(HtHHb{>=D=$tZgY&_V8QG4VfYflATh4-a0>s{`~HX1@aZ<W5X9oR@iIZn1LHAu5Bfgp~aHGp5jZ1P5+8<!!8D@O1yJ!L$!3c(I^(B4UPo2`Q@Crwz?|f9XFY}l7IU_H7i7z&2YFuGCd7f<(%wCasLsd_!QdT<OqZ~zUAFa>cUz}-suge$I&s*iouq*LC^pF_hfF8pyq1J(B#7FHlL&9M<TAM!RG&gM(}FlWcKOQxDbwPJ+y4J6Hn@IS0HmjJSX`M__KC&BpI`BW64k`T)=WCgTYQn9V3FhklE~@k6JBRM=fZaUsEZ6DAq6S$w;G+?jtP9I*LSwuecO;Zy1CYsO$PGd`D~2!TBK^-!al=X8&(mw9pl~Vn>sulU|-gq`&Lueoz-+YqE-idAP~-I~yE*Gy!6`F!lFhaQ24VIph-~v~XlKLUO75uR7l3DsJZGXQxJi%&bI`6xbM+7*NHd7Xh#qIEdP(#O5Q$(HV{hOc~U{+L=rCY$R4@!w~H$*J%|c_rL1KUPMD5y)3g_CdCl7AtTvnK$1`k@mVuz6}&a?mzp;Bi%@e!zyqQlP<28ox=fAAKq!ZgXK5`kL;G2`t6=4dM-l@ur<e`?W3^SaVQl#WWEu7WL+%HQv_X@7bFw^bzfgkts*N08(9cmq*&qgmNQU|hn2g%Ub0QMAbtFoD1}nQ`%ca(HoRZAYFG?i;D)7i2*_s!CIBak<hSUZJkI9d6z;*Mng+gBd7Y<ZdA3f;krLcJh=Hu0V7b;F+(sBe0q$C4k3kl4KcDp2u1g_V`gP!z<Lw_a7Q;s^Un&4J6^!|vq(ys}6_F{b(f3BK^UZR~<`g!Im^dvTR@9r?w6PvWU0=m#)ae=?3RA5!NLb&LqmCl?IM&e}W(&((;2^MI;kUdh?KXpRBiBSTen8z}J_22Ht@jf42BkuP=6yaw71Cu&=A0cB^)}Q6Y^rt4t)M{2RjK+^8$&t1)3_#IcfX9*{`(=ycJ&mVMaO8gG+z9R2pF)_VIcYd%Hv$FSBLCK_Q4>uSrV;0)H7Oz`y9X5rtd(oyv)b;t-XI_v_-vEwL<J+YC{itqK<mjH_<XM@Uew?#*Cgy$EOK(Y#|v`za}CXK<q|dh3dhJAy#wl3r&iMG%)g5F<kWKb(s^)(0&3dmm=!DfkR_cX6$(g#aRiek35UBII1G7d4*#2D3MmldaCn|4C)pi)!kfr&k{lKBlfC{wMlA$u^IOLNIZB`sYW904NJ85ZvRCcckGa)ipo6OZl5ZMhae1}$UvDgHtu2Ep^Ue{b7Xc7rC+~0BfsXgEEWY4%vWKq$2LD_}8VjMzTtWUVW(yOg6#}DYjPy-At^}eWO?d|MV}H3>Sa2cXiv`^ohYjbW!jL#wY#a7ab9UGZiU{5d_M}7lFx}xrEF&arL+rBnJC#XI4z%hu>n(%dJ!V#RxzHa-K*h@1sw|q_R1P7>MOJ1;p&WbgB?KkaK*=g}>_G8np0>;XkS5|~bm~A)zsPPvhb~NVxI2I_29KIWvJp4C!WhEa8Y3QJ!!#aRtWQ^<nGg&hhYcY^@-YC2WY`-AWnp~Vq}W@}bfTeU1lclh`@DGs)@v8)S<R;dfr+lB&L#yHlm4J)dmh$S2S4>zFqVgE(<4Fz76ffgzCF7C9j`@EDWqPx86cbaCoQV7pYR+<&-Ec3eQSVP)Fgu^C<bgB|6P;Q4soYss)FjMRrz6HDd$y}5G+_qhj&a^D^|+ykrU3xt4tQJ9D+9>*!T>Z0RkJX-X2LI8uueWA4sMSrh#3N2*DKAEoyRYH{x)+O}55qeJGCEB1IQYmwb?I;5yaXUnd;5GkV2w2WLsLfK4!{(MNB^_}3V(`8UGM+LThP!2l&PJlG&7yrg%Wy2WAGYnGnK95he@bj_^r#D{Ez?!QLUFp(XCYG0H}&7)nDLb6#4QrReV`1c9s?K;4#isCwUJyn>F1Ir-n<rkJ1itt8?=K|u+cJw$~&J}@nX2%y4jxJB$BHh4Hiy~{=CLYPv>dRUnbvXCoVj23E?>MqPU??p0b*%a-n3xT5;m*1QC3DlO5k@K!3Z<HIUyfTnRoOvT8zYyzOZ$B%*2iLaB$_`pOsUf3N7ah0jVT>5k><m;idruZ2G=P^j2qU)7k=)6=knlIz7DgxM7re=cE#~yqg1A%LO6<o=4(A#Nk5mU-&n#kq(0P}uQT4LqGFP-D0CLs05D8#e#CBlWEPxp&X3WO3ebK66|jV%!Hm~kk2AN}@5cY$Lg}$9OTALR+5h8#W5HyfwQSH9{P0;gY@So(Q|47@sFJfLDHLiSn+(5B=W@@&=`Fw1$vwW*noE5cWAc#;7>j)aOfS7K^G7Q7UGI^oZNq(kEkx8v|K3CNl*_?%J24U>B>cO*&|X7T%_T^d2%)fx6jNYHN2MzgH}c0A(WhC6J&C0B&NCBN*D5PRr_K2ufK6?DQ!b*%x9_mArOW1&f`S!2f{rHg4+Bcon;q)5uh3C9pnkocn?5NcdG0>d>Z0jP+|4(vi7zq{Q=fT2UQe%$$F|>YY6u-jUEBH=xbDkyR-#N*Z|ibDA>_wP%D7qReC}He55}g9`t<7n90LcMGax4U4Tj}KjAmOI0N(PkVf>(pttEnO(_wjZZ%!n67iP*W?N^w6XoTysqPToR+pB*v1bUy`P(5Pt;G>4;KiH{w@^49|0OBPw=Gx5I+0S0+ZP?eGds0D=v==R~>d<0KT`4vr4_5v?&q(OigX>hMt2vD_P1z=8!#l=E==g4dc2<iPuw+D32?4T}qXqjBf#fdAKDOFP`&%}4Ki?|=_>+m6py|;fbaW&JNLS5kmyq@ZLHmc;SOcr|(@ew4#5li0v^wx;Wm7?E$YL79Fg!b;3G#?Fn2fJ!hhNv1@pDsLW#4_5^@7}u8OamZ+sOsJ@{{r}Jr_UWZh%3ZEbZ+AL|?K+wpumDstd2xb?89IxaS?c+LF>M^|t@coVd6{np$q(UKgWpriZNt+6wJg<<!7FhJ!UdbvwT1Bvh6`qU%~}F)rq)%c!P>_&=VcA<OGj_*5-1Q0(ViBMaOi!-<wU))TA{Y#uWuC!T0wdjcYp!CWQ9M)f{I<U0l`v<aA#s{Z>G5WH3`XK?$tgrpf-W6b(XbLM|cS1^QwXQBgr6%%T;x9Ubg`8@zN`3iftRv1T&-Hdb7j)7Y+H1u)aN-~V;FS8?@r7pz-%KcG-V*P?C8YKv`9C-sFZf!k(m;Gxfiq4f72-F+d^3qaE;Jmm@D&GMdoIC<$uU94vdF~j)fxpo;7kzn*_}7)VT_Ue3=wzk}L<+}sbNa}J=9h9isP!PK7~jWq9-Cfbz(th9u;<y`b}qUmD8G1GV;QZ7P{P9!9?*M|bO+1yN#ubnp-~&3U!ia=FKqv}+qq+;Ki`9FVB0StQ$)RhLUUq@=#4-Ku+x7sCr>Xdih(l`Tp=@weLTUTuyx8BDVNJU@d60>3Pa$B1SW*M>LBF%`!qyeZHTPjc?r!Gr-XRKVW@x%YJB~i6Cq#o4u>fTk6fLfcv;bqc~0;X@}zz=f#xm|D#<LJcX2qWn<4gGZY1m0d2uJ$QHngk*$>xG0#sLG%vd!Kgpr$~(~$4rL7bJ#OV+sxA<J0nU`&SSXo={o8kP3E2m6brV<@CmuvrP_4HxDZzEyG7eI^@eN!9d2DB6;vjU}CSOT`gouI|}7a)^nck=+TeKoLB-iShE!=roB7LHZ9aB;&o>EuooXH(N<$AvmfczDD74@D-)4uZ<?~imbma*hkdn2-)HnKP3jBS`Qg1>gEbVT_R~oG^L&jUH`c<Njar!3Q0r`;Y7n^6*?LXy+F&Xzk83zmgT=DIL<xha;1deQROpnkJO|sBZw7Pg+?aOS&l^rVm6Qb3c`^D5P)bAL0>w!{!xJSfWppEK*A4)rjnT^#h@+XH`YGkG5(Lnr+o<AbadTTA{$wequDwjd=-T7W%bOE(S~XK>oqQ{SEQ?>zq0Oddj((RP<l_p2<OE;pn1Ew7aV%F@S-v1LF=e{o>$E*m4q_zh(%73j(^bbGauF_8elHvu*WXiX&q$m;-_Nk-OTp4md5R;&FgP`O~P9J^$zhXo(vg$wf9t$t}nH~t_;emqww=JaIaJyHGX^qyUguf8uZf%Q!T^!3!~<-G@z(<XnUAU44LT-#ngv+uQtr5Nx?g!6E@!bS|O81`-MDwc}z~8z+#?|%oK0-b9e}|2>!Lz?trD2@^p6#+nQv9=l%kOH2|F9Q0Up5HaXA}rs{sg^li(V**flF##7NcS<=J^C{3Z>=#=9TfQ`~Gy-e3LJiup8p&Y<Jaj@~cPb$IXz+Pi}zz0(MZ@?Z@hCVcM4$zHs!i#^vFH?++Db%w(1Y{c7bHlg>>{oa2kmWn%jEjfE;rZQ;lhcNA+D7m(opgi$I)(I7YlGmceaKbw`Z6R(C8M@DzL0hO*+x=Nl0K?-nTi0mnjwU+6vF|{#dr@plpXBEoPRS((@cmiics5EYAIT@0v^CBA#Y*zk0)0~60YwIPx%3FVJ5V)Y9X4#QD2FF^Or;JkNq{7yNsz$iCEM->}fMS!=wo{Bb&dbXjH3~iP?7arg2A*kdZ<jzK2JjVTneYL~0!J0y(#)hiVKS&dB{U3k*l4k@%Q-IUtxZf+CWihFNaCUz+oy7j~f}P$eo5L3M(9OcDhnST|o-g<G=95kzy!Qw~)cAA<fEMT(L|L|K2dm@z&6-HbAfH(LEE2?)7l*BHTjI@OiEq^7W27k}hc<X(b&x0P)(0X4HWaa)H=SQiW?Ah0;mk^);2Is$0<abNYX0{_M<$=I6v0|O!nqV1f~d$`uZp@L`--JtQGejmyPYi-Xta9KU`usuT|t~t<SL0sPu0p-0(y3#_b8<Z4#kn1r0@^@1e#*PyxIT1{0(H&GC<TD0dw+=Edq_JC_Q|7}<yc;ZA<&;sBWnbuRF14pjV_KC7RU(z65vxw8c%6_U5u{`|Mv3RsP<E~!*amt`+S85n{Mz2Q-lzYM%*eT>rONEPPm;wVnPGT_v7x=Pg!&^8f=GYpfr!GlOGpJUurmyM1L9Hfw2ljfB{vjzQa{E{UQ`EtY4FDiqh}R`CCp8}6R1wWkte1ezO0;>WJT-|u(h5IFlQqYf-NRS+4VJn8ePg+PFfc)V@!f7dIouekt<t@gdPj^6QTS<OF!p~(S5_l5cI<%K_LZG-di;IBd-PE*a$f6wl*uR8cdJR)E}f<z`N%UcPs&)Imccn`Y-}DUw`$T+)&VNtgpAr_%0Zx;4L&9WxX618BVTYsF))sxzG!zN?2N*9j14GT|ywNd%}0lnDv<1U^8=Nkd55Cv>wj5<b<j&^JDE8L_+MF2KNv=PJ-GG)=MR>nBN=b)uu1ZzZ7e=WGlIvSMj0^lZ~&$+K_NVCCczMH?Hb&d@PWQEwk$G8DJ_|i%ta(aZ-ce;d&z)_h(%A0Snlgz>#>23_^ZH##)yve`v0SKD)rLT6nsKd=>%2sEI&X6yyPis6_zrFPacvm4)DLf=?VKFl)UMXJXt)Y45-mGPFW(^kY=Iby;=1jws-7WS~{h15CUp61c`B{T~p>9}$A<Yd6G3@a#Lb6dA-GnpBDnDD(Q<gcx#NBdPA&P&k9PQhS7Idg*g8r6VX^U~bD2=%tb>E*=L6Q}E-2Xq4djTuRYJ54b3EDEXw>Y1+hr!jjID26s@a^}c9B=_Na@oD@@ayD-x(5iUKvg{zX}8)AZEhU@xaZ9J7CGyV;sf4Y=uHmPz*hB#yLigngCF*3B6(!%UCzaWpC_6v%<v)2BUqo2_FSZFOM(UMuHz6Lp9iKH4Df{{d-0wXfE83qms=;Os_piWJYin6RwY~99_wnZ3_Yk~GkaQD(CV}KU58X2X*e3iI4P+oaw^=TSS83BWmb4I+8Y^is2=Kr7vb`OjZTyCkoKydiqxP&yc7dQtO(_Se|;rt?KX*sJ8aBDB5O8T<)wFJYPM+1$FGW+*0Oo3ST$F>mGB}+6bXuYoFZ#|xtJc@?+iB=J)3@$acFs1!VMs%>ufUQgT_DCTW>Oma8fU%<b;==Ze^TA5WL5xTRXDkt$O%z;7PGO#TS1nyPcr*}~qS$Q=LknCY@L+Bx8(HGhE@j7*A1~o`#8Dd)Ab=p<NT%N~^G%7>wWLjnuHov0Dxv2*pFM%!1q%T#r0Z=!+(D6jC^AdR^`I9iBz^K3%5R8+Ij|2MqG9LE-|)b~BSdkE62Zvof`Bnb%1(ux;ZEa%{^xNB&tH<LjoMvc(EM?N?==auY51kZ%@E|^9cPS$X?r&wdhjMiR|mryG0GO=c{E&YwTNaK&{PBuXt)PJpp7`1K@!VJM&2etb-1`=u2_S)^f7|qEW>b?E5~H$*4_qx+$G&gW<@@OjJYjSxtm~5Suv6~4G*N5#2Jj+A3c%6wU;qkGm3Np$R+|ax<vS?9P|)Lm4Uy;e%P?U(~+5xX-jX#f+5^#QX-r3sGHU%XVymkL9pBWIJIA;7)gIcg?;Uocln9HEg{&N57z!RC#5t6h-P1n1?`rtKYV@6gXy{Z0Sg3a=~(m!vx|#7J42O7hYIM#Kn(%Hog*5A#sR6FtTr60K(TUDSX^*$4%8HMbD9|-2t$Qa=Wb?HYOZWB-0-H@0(44jWe86R%vn8Df~AOf+&qY~g-i4We&M@h&5@G;#UzjAZ2X2c_YKptWGcMK5<Nb$!LK%hTydq69*}Gwo)v;U>zi1jdoz?u%?@Ph5&+5?#&K>uwO)5uthqTC$e|JqTL22G*P7{*0=O`GX7o-wZrz}HrS>eGcDnxBP<{^q5h~P;MX|fV;=}}+Ea>e%pjtVo=A7-zXB7x)Jc%3Uc1t4Edr`8ZOvzoitWNNo2n=ea$M}L?3k2f;ikj)cwK};R#59>4TW(@96~|~K1FqkN$BwFDf}NILq_B(Kp|>)H;zK%cZvv#M1gJPsT`T;7<yU*}5gBJs?BA~|d^erTbd(DHq@xD8cns=WXS};hd5v3hu_xa(?6avSj9spZ1&_fN%u&JQOEvkg+hqja8iKA&69p3qO`JUctuf+r3iEv7f8O)Z*$w3yrfveAioGo5EV~rj+a(&bZ6aBq7d9M?Zlc>GHX>}<+UC^)B2gxFk)H!}Hu*Fu#gq8}#nXaBFn)x7ydBem5>pqp#$B9Lr()Nko>kSoQQ#N|b1?TTc*v6*0?{CegKVsZfgGy4T=(jeEAhKO0Jdnyhm@w=24a@-g(#^cASq49phB!Vn3A)``%C#)L6c2gHB@eyY$PC5ozz#!M-D2+kMWap4FxCvp(&WR_e-wYq+slo&HyYtKhF>_4YgQi4`X7j#rxv2!bQcdbfHX{al5#U7jY#%{BB&NbYT$&6o#r6-rb_BGp3RT(Zh{H$X9@QG%91S9T5qT@Jacq`M!XX_1Lhk7J&)|&PvB2kI^%eC7AUxmwVeite<R4iFU>tCpf~KnLSi4_e(E>55)!emda_cRK_H>o9Tsu<;4qM+rc<8F4^|Zh_DzWq>Sdk@7niDmxlHfANj*dtYt&=;9Q3gAPKh@`@SRlb>Sfo7$)Bfl5gX|A&)mf8F9Z3CA_VK-b*7a5SmTjKP#`lL)1jkZ&1q1hVu<75Ec^MT=v6Q5cUOptbYhTO1Dz0II^Y_>*ND_jFpaS9`Sr7kM}gm0RyTDD?zX!LwaxJmvF$GqQN$e5qxg!<5OLu!cTZEZu%RPr6|nV<Iw`_Wn+_uJTKoHBp(;0c}swiBj_0t5a(Mz25}_9RVZ=%Zy-b5i+pViPsj%RoWD^<=0q`*f5(tn>Hf!`XNlhfF3V?itRjH{6W~?bjAiX+DtAOiHG%8%WaI&QarPxIjV5idld`hUfkl%xF$Rk63Ljm15*@GqUw5i2uY4p$!0-}7Lu0Id7{l9#A0k|>lsr<brpAuHWE=XiO)5*-&F8e&!ZYJ@=MF9`=Q86a*A>Bl_+?DDAw0iS2Gs3z6OWFRY5&JY>8%?dV+UMda%LIr4xdFuS0Y4UErjeA5#p0RPt~MbnS>_K_b>-v13OJXSxJ78^#JVTa$xo;(Z;uB|HSLxZ?18uLF13{rDdoqm7z1En-KRUz?weOKZDI~Q;o)}mNldn1S>HAQs}33kUC<GV(jEil=X{{cQ2o7$h|BWX@;ZA+OBM_32Oc_*Ou-R>`3fag=1tWkvy#nYlGx`X+rB9k;<81w=cT`Uvajah0rfKtv5mJ?_s<!Vk;7>!8ioQJ(3HN6eVrC$pJFv8$rAFrk<7od;tMQHLNo5n79G3CR8;pi0`VB9gwj*9z)OAJSx`=%cZ``p}r-bv4;?e?Cy&g6gVq~#o=I4A(8;20Hgrl{Yn~_K9Acb4s#F|6m`p;$<$%*cBHJyOWND*-cCxiw2?I4IK64clvca7&F1<F5)rD5x7C^M%GK1Zm~OaMP3gV&Zuq1c5uM!f-Fu_e?aiF!a<#NW1mSkJmue^R&34;OQt&dxI_Ih})tYX9xr*_I?|#c|nX@$O-|EIYW6DvTt-iN@-Yl+|>Rq|V0s3yav~iEk81LKSm*j1x4#zraYpy!NZw|URr*e1461CXG<XTC1UpgBH^J5*0xNg=mKEqS({RzqhE-8<fFWX9V^uvKKOO1d#Toevj;^JI(F3i7<>uAMgyNwFD4RmAjwj1H>nA?OF`^r~EVv<58+lOYt;v&BuIQJofOQgGe9K$T^-Eqf7S*&Vo89M;DvT~EIpC#e%>$YnzyIX7l1}G?bbBinEVt!f6lI%4=Zz4>A?5}_AuQ{i7jh~HKLn=(z05{yE1RoV<VHk!VGU0WkEQn$WM7SpQapF?-Pnz1glIe+K+B{cQ9G-geM-7F#X2w)t2F%Qw*>@WMH84!mKoAqH{4N+CvJTZ1aCrojlwb!Xr3+2d0H5KZ!MpFGRPo(t|5EK{p^3Yf|DlI9AF!|J{tN!{D4+%Ik>h)%?rqX0Ma;}mp-4i3`3z9O@Re%7EdkW8rX84BN3y9#|Fad9)yikt&+*51fS{m&&;Z9LT@=ADr)X2ty8g*>oEzW<$b=|n2rr?P*2s~XV%`cRg$ad<Ij5C@I5|$t(y+V>GOC^0>W=ac+-=_b)U5XpcgsmtY4BkIcA8(>YyAbU*VO>T$?;t)FDIEeNqz1pN6nSWQ`5T{^aG29yfk|JaDt!#0n=~`(;mp$N*(<6BQndkhu@%ub{lTd=D5_j_dV;_zI}sbSd4Fhor>=P(I3Y%^?^PXt<_apFkcRPSN*0@T~g6wAsWF*A8X+2uXTmlsuRW45)^b3mJ3w|v^a*TUje_jDTX(6(JZRUYs7>aV4E9BbtSl2J<b8|Tk~78u+$PDe9PXMaajWf&o{v_5%C`<gL^TkP)Z(a-ZkrHp*W5{V6l!1(wxM)I%%Bc>=vH4jYG|>5oyb`=e14kdW<2M(HsbzJBIkZiaM#z_+TD=Q==UHD#~rS!pFLRMfJ#$KS9KrpSbJ*bMw?;vha6lr5WIt4>Kkyh5T7bt=WJVF2%q}I#y72w?$*eB|}T~$^J^ccDjElsggh3x)hs-I0F1TyCy=42lxWLi7)%<iWhjY$%uAWZO#;BmtMuWUsaqnqdy6qDb4yWh7+0;4Y&J4J!0?X6|-bPo}Rz>0DCsp?p~4@VH|Z4TjKl6{!o?f1!M=LegSxK&SQ<ks&X96M&-x8(*L_@uCYmKe311kzC93sw@d?^%PtgSd4iV>NL2S{5tU!2eE-E<86EggffRPbYcUUF<CYU-WiLue$M2$*=sW;;XV7l6)4TCnK7B_7;w)FE*HnUaTe#+Mu-00<t4w81U0~-CMqzmM3xN4`&wzZrq@gZBc&n-<D7RK)mv#~@<q9;o5)mC?9ib{1OGYd?jkdB$f;)K5@c<Qn%CIQcWu+%;rJ7nS2+UZ5<=XWzd>rvpOwhS9TP8?u5L{}TZ9o!$uHtKu6@zncd=!@MM#P024bQmvxs0Lwhr1h;HrKoLB?Ljjll*|G;CbTIamL{aJi>1O2uBT=bQx{ToiTv5MFl`lwt<Rahw__x=`pL#a2xbpDl8R7Ym$@KE>L*n#RU@S1#MugVFh007m7CdSlbVVfDK$;6j}07x~du=h3mM9(Ebu49PMXlvxvqZMe{Mn4}O_+jdVHxO~q#Vl`^x4BD!28of_NV+PQ_IgK=(NpZNSv1(|A3PXdJk!yENg7Lp#Rwv86MGn`wY$$l%rO25$(K805K0&=L8zNZSKC@X(PE@K+wW9#`9EXJsLp5jUdGBr8eWkzV|;<^`~Zx~0F>dxwas+ECT|0H7UO>I}Bxl?wEgGoo%{=UvL%*s32W6*Igz{2MGdu8cEcl%NB<S|(K1XDndtQ!S(%s8)14t3etxLxzjV*-mauVbLD?}%?<QGz4z?(;L={<2QP38WwZ>^|hlvT!-x*jbBSmj7FD4-S&y{{p?|W?`!wwwEux`YA8Lxdsj>{QOFj))<PGsz^){S&sZXJ|pL+B*<vgkX&dq3?5*p|NG?Ayo@Sm0brTy1Mi;_!8moupfQ<QWf2SXn)&>9!JZ+k+)a^FtDxiHgc%t*N~Yj7LL+hy?*SOEU;#`ax0)25k<9)1<5V(c>1kzQX*Gy1o{Nalbm64!1qTRuJvw5V9RVL_N9SNZ@%ut)pRMG~8y3VR-&azN2OK-Mgy3a_vQW(UswBKC4n4R)suFlBoy{UA64_y+rvZ15+FTP_+{CK|8TxoQu^L-M2z21J()P`z{U+*4x3^o&-c#I24o@hMcM6+=!`4|$7bSGslWjZN9q+`3w$9VjpWV{#g^6&P(9>537);-no>c30_>2gchpUi|7_nu;;L5-SfiM&33YgXH*JLZRdmpjqm@p;zI(N+wQy9@%iK6HKdpqK+6Yw^j!QSs!V9nlL0&vfV(O2ZtGu!jU$Ye-ahPcnQ{PR3t+d_aQb}C%>K6Nh41_J&e!aJc*oOOUg>VL|!os1eZ8myg^+@~114dhBuZY(z=6_^TSWIovq`q!3E5brI)BhIq*wfGO-W`EJgL0I6O2+4UXpd?ogfAaym6fJp>{S8(y+y`9pAR7!*o6toJ)kqkm(-=^O3^AHvG)zjA&X3>MA&em%^4l!0P+5a2tpHuOXhKWTS31H|>7HflOd9m^3l5u*pe<v>flKgH^g_+9A~-yO`w@`GM0p5)@;+Zy0ixn>LY$!%`Y6~_%s*U}jT3B{!Ms>O^ijP3Tu9HWD8(y#j53Po(s;7aAxDnG)HbV)yT)x1O)aA|WH3Q2te{i;6oT=aF?0;|LVV>Jd;;M&FZfMokjUj{Hk19czcgXpmaY|SBc^kWWl?=>P%=)&T_)BB8^Jh5&=z~i<=r$UCi(7u+XtxG+z;orGN=-SK12}SWTe4jIL<8q(Hk&j%ocP*+0OVHg(tBFJ?JgJ^fD@L-noeq3*8)kUIXh354;Fu9|&aLjNR9~op?WRFIk66XAof~W#Y2FR-Y8e!a+o|d|+^fYlqM8oBwtpHRB19uS?!%A$YzRDGe$Mg+A&4qiy7JB4bMjIc54^H&W%ltt07n!N_&xjG9;be60mBzvB(u)&+tCR9D}!Z%mCwnrJ9pPF7rnvUN=`(|7=O!?p4t5LjV5gDk?<-P;<Qb<iI0$D)Th)GcU`I9pClWD7Maq%wz84gI$^)fZohsd>;1xm8S7EMSx2@!MAa6U~){Ey_kx`bV<_ozbe`OxA0;r;-;WJVzoq&8QAs5OA7hn)@Omg4t^1xDegNjzJBwVK$c%KGjEQtjP|Kjp21rS7w2ptGWtt`s^of*a)cT2Q*<UO8-eSOA2r`w+a*!i=;)yR(6F5;X}<QHB2wI0A}{K=)Q{{=dYi#nMFfFL2?Arv@9}88+>K*?QIxt;c$QPAiX71p!&$dp-wSC8%{n@yeFqBhP{XhzM4r*3n&(PC|Iw!Wn)fge!s)9JKBp?wL(0}t05}pFu8F?WNh&ZhGDNZKE)w6d=$|Hi4u*QwXJ2Y>!_CQ|3IST_SY<2tOlEmwgy{y7~1kc&J80aOm0Ob7p*lwgLDY5Bhq)2X-YBKC0GXT(rW604@QVy?{l=?QrfurOSqRLE4r<v!I_==^=z}ek*y;-T!M1wFk9&~0Ikn{;MV|XzCIz+0Ez--=$!tzcV1aEMY)ztLMQ8jg@YPf`ww8^MLgg$^G7LuMN$$*0Z*Oh|LXkQ+eizhk9%``$+u3X$PEW0Uqt)}e-VotQcr{;P~nI}{S0f5S{m*QOzS_sXr$my8AN}o)XWxOjm*o&%vTkwv*)el<Us=jN+B!9fv9DWwWJ`_;#ex-YjEccGyrAznFZC<+gOb&Aypq3vk=ak#CA?+4Ru9#M3gJ&{jmHtr_EcXq;P@S;^C&)4=t9h5E1t*zyaDiy|OCx@Q_z1HVg96uQ+a78s(Or-p`@$)qfF%fi8I|E`~v6@k@grVQU<mDx0a;a<Y`G;V>&d2WL>c@V+m3l=ipr*+Tlb;#0SXfe;kRH1vYnF+K%EK-_T&b7;G?ou}#WCmZL;I#)6>k2fJ5OB5cs!RY#D{o2iNxXb*^I<e0@VfZP$Z0G}}3mLT8yT=eQb^X)F7{Oj|5%#{BHsCuJKI>nj`hf+i5Hu#B2f`dkRg8%P&k~;ppqj*vgIvwiDRsXnYd|txv@u~QX0+ywRo9VdSbfRJ<Z94l2!nY{%)(Ef5aw7lR#32QUPosdD-N5|ND);4zdawTapm|nC-H(y#{1Ap;~QzR?2{ILZmb?Tv#YF_86aP4{#?;w?nw=vB7AoVpsCk<Ck=SRb0^Y7kk}Y8Fv4DcK8=n{kTW`>IzJ%emf~3+B_$DsM=B>by&6v}f8e3n?^Y=&;Jg0&7~eUXJ;SB(hnU@~OaCdq3rFhPde`nM4a#k+5D;T*@$o-^q#-ZZwEAUBHBjjKcZQblvWe9p(71#m)=w>(e;bq(Jq7hx{c**(>{*g-^^#%Slbt=ed;ZL&<XR_t5UpaPJ87~%vWvew*jTG~2Y5;7Lu7I0xnh#Hz*36AbhC*>8SW<@1XsAlWhaW5M{Q=-QC7v9&nzRy+<Nkp#wN+Cp>0d?(IUe`2zG!<?@ZjB>^1Lf-*yVu>Q-*_$HuLOW;n``)J71hJkjrB<{Yau^?*r_;L4JI0@;z*Hx%S83;tkU=7P*YC{H5=zNc11WzoBK6Jjj0B|v1J97T-@9u7*q67HiOngrD?oq(Yp#FeRznaw7rrXft7t*TI21{TT`LBl#=Al7F}vD>Y>qS^7+*efIygg^?+GoymGkX)0Q_oRn@O&9sD7xH*ajH>={UD9NW$CS`hf##d#zisuYGROr2n<h9+6rk$*V2kJGB1_VhPApzLzJq>v7t?F0<q-WVLWx(>tU&Wt2qTGzdy7+lnDi=?SCVnuOPFT|3LVciq;NMP6%z&GuHrs}5w5a~daWNnDbTlyyQ1*tYhX3eemhXL1ewn-yG1ReAU0t;(`<KD=8C4RrXM2WGoR6W)UIf;-I>Ob$xiagx@_X5f)QvSu{6^z^f@AKm%MGqeMS`fq8as{&ZK)YM1fg|=GV|Gte_OI!O6&Y7}S?DAq@{LW<eAwV!X`JE@Is+&9;R3buR9c>1q3M>t6AvkN+(I921dxGUg8yM8AHOSJqiP`Z2qefL{u6{=i4X6sL@nWTaRq8QF*psk2Rq6oVQlA~4{Q>(vb4&To0_erepBx}Yv8q@x6g+QS_=fgz<4Qo;q|(8hr8_7-&+1<CO!5g;h&7z3u8gtvc~=J1~2#zaH;q0@$Fa#8hNU?s{EBVgzD<YN5dCmr;{>N1)eQ)nRBLWvSN7W0Da(#rcg|1@rmtIy(Q?35I<GWv0WRK|~yCRgTG_uED+q?tU6J#)YDh3!319NMK&_$I2z9pHu}oVP|p@FU<ipVTmb^Q1&A<2Yho@H!D|$bcKHLaoF{s2&G_qWD&m!d^KzH($KwL_d=2!4VC7pnXDTkU6><LLRPt{{l(eqptU`ESQJq3GCeTfWI_YuiA&%vUAwNlG^XM^U~<TA{SJA&JVf_LZL2h^8qAvWQRqpAR6^wqTS=fJ-aDWZhLjz6dz2saU-=_;MI_qK<iXbK@myLOkEGB^_)a-oKC+*XW5eo^hP_Am4v?7T5wXw9cN373r<ZZ_fB%uCfA>axTZW;3~_CTxW|ZmK-;JygN9P~)ru?2LLt|S`;x|bEinkoass_DTn|YESeGQy020g{jNPO(D8lmKqV-@PSX$F<<VAHDLasW4LnA%b1wyhO6gVlAFQ)pY_)>NVo`1tBR2MD~d`TjU$035%4p=g2fC1Cb9`qas@(2Qn%woWsQHTJjbD@YuLA4k+@heUc%7R>y<0>3Yx4yLs*Xyv4h-yoNcbrfi)YYSCgrQIB!&5KFc^AgJaKo|&)m>C9kL)<r6ZNuJd&{3VS&TRii}&!X7zX&d5##O0nC5q`C06^2KqHVwWPvX`cq84a$z=;H#N{e-$i(Y?)A~_4Pq1T8Dupf_gDg<D6iF>ru+#}y-HzV9ZMu7(l-{u0tLvawB5C3IZ`hlU15@%Cqv_jxFBDZmaZuDG8aX{y3e8Xg*7%}mL2xvBC*-WjETk#qbX^c`H5ml38@WRpoejX>Mp(sSTY%4|Z+Ks4&a77QpB=RDW|xSGVHuv&+0-$vNdO_dw}!40YrWPeWrY>E({%|u2#Y<S&<k=!3F|_ci87oP?`j{NgbRj#prjcc_mRl-sKng@^?2V_pmS|BHn4s&ia?88_XPPCYee8P{g&S%NgQ|r<Qc)IMQ8rQER|tVHRJk6h&J0%nfyc@pk>Lg!0@rzAJzUTbWYzBLTQT813p^%Eh3?zxUB8`KneA7LzY?5o=08V<<ex7VEbp=fnX)blE@TppDqm(&C@k+W%g7m(k=UQpw)LwI6@L=wbQjns2UI-%prQ=`Bl#gI3luJYlyYuu{xd|tvhpV+Ys5~gqg=S<xgN(Bxt$}+pN1ays<*1y_=n766zz+$7`J~gi(j@_8Sl>yjx!Cf`yzeRgh*rxwV~tf4^Rxpt<67B0#fZ{>(V2{TNnWC|$j$y@RlONS1veQsOhf0h$8Ujj!k`9x9Q{*R`>fhhLjE?h^V@X0q+qR|6{B`*-V=(BrY}px`Vc5|m@jc%f@S+ZL`Nt$3d-e-;vhCZ35&TP-oT*QqhKuy4z@mJMAnO5bziegH<%BWxd~w+ZYvO$C7xjzM)RE0)<5E4m1u8PYWmqX;@Mc&4o8eYLD4?_}82o~rq^2i8&ef6LZu_0j0_@1hNOnBZDL1|d{!b%fUdSS$|(>Rlv!af-s6%Xb&IO|8M-s)=-H1C<KD!F*5P*37!eLY8+9d5IGj`JSus-4rHy15&=CZ;mo<UpgRY-OfMiLEap0rUBpK*4XZxKC$WWNk9nZma~&49ehGt&$d)(u7eQKTV5m`HLU`X7jZc(iP!ZR5FuC^yUQ5+$JznlZeE#J*+&o=(3#cqutmnKq+hP?HYB#c)S}@f`4CJqs&w1xx~f9<mxkhGLmX_i4}e|ZLsfA$y*4DS%Ir57phn1t#tS!-yPzZ_nt$-YpLaqID>Cc<LtrvznMOdi&!<&`6<2#NbzU&7t@AOgmcdG<*t9xK`h-=R!yr6fk^`grI^=fr77{dOGGJ4q^6RGX=eQ-@LrREU1xv{Of0y(ZQox273Ez_92WngKs!yW(8H15rK88hRPvS0<`aWPQsJjgaFAP{A$O1uHKHttfT#2Q#krF^sDTo*wVR<@<lQ^tqVJa2__Hxb+xF79ZtI(z4Z7bpe(RBLcCY=zyYIk*_VM|~9Rc{|XB(m<Lp-+i@YY!$>_<{_G$}fX*S5t{SVCG>d2NRVKz}^sq-<AHa_gOK^FlAQ;m+;=Po>G3s9bZD9_kJTFl%Y@oe)a@h$Vc1mVct4mK&VBm%_<EJ!gQS{X5Tzd+byh|zO=3?OdYD56iM^X;5OPfC!&Cf)_3_*Y5?GYNER@E{5mjAWs%Q#<wzLin>p_t^wvV@bsuU4xo?OKw=1%Ts>BE|Dk&T~usp$I3FmDto@o{qDP?*l00prOsAqC(<Q#x&zr&LNn=R3i^XLs%$N8t|(!4>fRPcF2=!+G}$`h2d?ym#RmlcaZ#|=hqB<-RU)3eNJtwsb>ea<VgJKM}WfsFmLk`nDF%#w<`WWqnmW@3$^Arj>)+@fBeSWyh$Zwd#5BXV<`?m8h7C^^mjVPk5Or5Jej^rT?~prMS<H64>cx9>5Py`Hi#Oih4rS^4UAp@?5-hZD}Vl`t75e`mCXJWgpyZgXos7&IHf%M}lKOyR?O&`dk`tLiN{ChtMq4YK<jpCZSZCDinD#coGjb&i!qrySY04;lC~R3VCleC6=Z*4d=BCznBZLB{&{cBMdUr`jxq!2AsDUFK#1sQvekW-AU&7B%2Kn@k&P&}d;=ia?NPEgEq8x2ez2M0vF4xlu}3;QB1E#qHh&W<M>B1eygk{{(|$mJ0;kXq=|HcO!V#g1`H%8gs*+$UN4Sge_ci2E**OU8VkHfQMjQko^Gs(4_g-OTO4Dy&0Wb7rC{yadYjE+(!D6FDm!hZvzk7uBk|voC3)3_&0b*ZDN!z1@2YDNrn_ACRa?z{m#!x0hI(j(SmGuF>wypQ8p73abNn~WD9?!pTd$gUL%r4cyK0ct?FS^aOD*$kdPy(-Zm9*jNJ;Ql^epE43tsqyLu7`X$tC!OFsv<Fq8PpR7&D)P`t!%Y)vWdDUOK(EY?!GU&q#TiZ!vZ<&``ZG1)OYWA>fHx2gj@FBI%SAsuttcjJW=l0@+QqL9Eq>chiO)wxSU>2|11k`3W#EDhX2F$Hd);fzh`@&*$l^`EqsTidoWG4tfk4f_n5V=;H~a;znFn(k#lYq85LI?>FE9A#=_^Sgk;>7I@?hnx?Ao#ouhVM4ZBOZd9zTpUac{x8pqlO}v?#5#)sBecquGTC%X_+^rv<rHl|7i7t>21aQ=2{@rXKPifJDNZFVos(+&wgD;kz=_SBH9EHK_Ym99+m6QxK|`V4{#bGlJ*fg3UXtc0k@10BdNhosg;+z5$fdns#a$%3W9E6aG16>9howU)?v>1<#Sm(JRwfoH=Y{WFaC&ntj5p)c5a%mN1{*HqC-KYSU>7!L|7fssLVLAO6$pV?mna?3FRcpWIl}8_=j*wEv>W!hcNO^hQ91xeZyt8igNgX^iCto1fIw#@beOd@!Pqr34>?Gqick=8ATE`#X360Jo(~18$`l>8oR8OY;53i%=eMqPrXb)gl}?%rC)BTbG3t%Z$U|3eQsFM_f7mN*XBB=}MIB_NnpTY2w(7uXxgG9JPxJ$B39sv8x5@oGE%;)_@|@7W0kH&x2O^or4)3a`Nr-Op^v+;hSB_%J(9Zm^&(tK@#15R7(?cBG;Cv3~EH(|oIb6XjbgHpl9sj0qaARm3DB2%a2^X5nK$(~NLKsRON6L9tuk<R!og+D(Gm3{uSdvAP6Jo^=D$Tyhgwsi~L0*;JvMm!E%7i>z!jB7V5lRk(OOMq6G1ifZD%Qmd>2J^P9Y4~gMFTL{!C*9M!+?BW29IT03Y9Yo>6nHyqVubtio^yk>vTvSC0SbyD>&0E8HlvSE_SG39bL@M5|w;UE;;DE?jNM#W0-|_!y@%uN$NM#FGl7Q&X$kT3hK<+$>g<QYjcQpsh{jPc$ujO+{GJg`=9-k;M@LJbXhtoIPwa~Qzo0Xm3v|;6q%Z+uQD9~8r@+?OZyNEm7{T?-#mhYEbNpN)?HnEB&AJx2+N)GaKKhtW4jMpcq?RCmY-W)2Y9RLE0O=11OX3p)qS)i4TvZr#{)?oU7?S6XWryd?j2-1Y7q+cTvngXi>_C(e>=DGN7T2rvK|Kfz$Zs|s(nxK>zKFDtA84o$b1fTg20Wrn4#dNFI|Dm0nl0u;tGu-3>c7=+#RgpX$AF5B%Fa4C;&QaH&6T>73OK+uvJc_pinrr_<1R1^FDb&fgMq($uQlP)#JM|dFl_4U{dTTBP>RURczw`xCvIE+%7W%!UXe)ZpmG<MwY(SLP9}HK^K7YTFLUuJBz0R%;vh17|WwzuzX{L=1PHBZUZLa7-W6wcEP<8P#~OeGVcRW0xeu!j0Y#*1f+3gO!(IS0L4mMxu;rbUM4bvoG+V=^aY#m<+p3{OT6I^=lWDLeY$i~jYwCC%i=NLtz1%oD@02t)Js_jCIm%0RJ_%^3T?u$aMhk(;i|@D%jt5^9ADW@M3z_Snv`$=l(MyK-1|Bdut%Ii^vqdNYXnx{yQUuKU=^0~rj`9nIyWH%k=mYBGhkKs94OwdxiSPDYne~N-<OD{4p1S6CKbt3z&N=ph<qoG;|GmU`<7&LdyS~Rs*i6CJ5cW|-<FbDek|p<XqL5jDvcFKh~QZr_nt}qc)>Z+HRD4H(Vb-`Ykw+E-|t`1cas+VJY8uy8guhtG6BD`&}<6_y`Sf=@0%Q7Ma~Km4ulyZFN$BaSCv*b8L!5fJ<|6R5gm%=H=Jdp<<Y&KgZnAM`GNEW;(1H|To_PU?DOZ0!GcG>8fKzx$*E5JmV_Y^r0hf|GOTr5I^&Po?LzScHvkvo6gvQo9E-0qgZkx1dkxA>FR^kOdk;y5VD3_!`hvs81JGxQ+O-=2+XF9%o@wP8lmT66DAA*bb-K(D7bbU}S6WUkY7K`!m*Mr(<zz6U;U5~X|C&d7zg-`ns6p<km2b{&c2JsUT(3qpD}>MS8dfB)QkK;TLt!B?8$5Uddt_eg2nc6;b)ki;GA@EQ41DiZ%+fN=A^b><D;M66=Y3O1NB<60<OSNl)*(cqGIM%Lr~k?BwfK2)atdq_a2}dnuK~tPYtuZLBsdY6Dn;NkY8Fb{e}S3kmRhd<N6KbmvIev=1ga7#F+=c5hPVwh{`bQ@QHkPv)!;dQKOc%v#nEE0$6hc+eSvjtv3cQM%7@8xP+oxko_HW4ySsNvzU(BFlRv2pJi|OpRrvx00|EmT7zPrsO%OqV__l+O4?b*!^V@s>+UTrmQtz*ZZDp<(8Wy#Lu+C8!p+|qLpF<JZXXmjajmdv*$?`#8_+|v3gYK#<xGC-NqmRR(P+<GJ^a*3N;0sDWc<e_9AK!4+O8H9V<#Uj};|bR(&!6y7>D;d}J230Ny_9_^bST+kp>BDP<@3b#nf{XRC-QWAGLXahY9X9JXDxIU;(VV{3}v66!a2m}qvc20{8gaX%jI&BFv_`S@^jSV@pM;KZE)v6(6B6f7FNrIT8gPE#@3?d%Bh@+6rZ7N6C!FaIMU@3E6$lzU`6U^GMSy7uYUOP`n@959SDgKhs9>Y3LzRFAm!fIP889Iyl-uf1QI^afg1XJIP^9Db9jMaq!j{U0R##5U<eQn9Js*(2oX3?fH4R~*Rn&;wS2DOdp{$U?h=xbI&?A4Cmo$oLU%gl$9Kvz(kP{L2zx@XfPn)D=TjM{Y@bgZ#u=Z^{^=ZqE`EglE=~ujd)be=2Y=H4HzlMU-}j{QNh;sH_?r5QQTjWFa?<Cri8SGgy0H_o3`<S&FWHR3s+47&<y6fC39VBxt<$2em<{v80tO5r0)dDk8CljsQA%6Hr*23f_+Sl^Y(7F9<iRI-)`+ehi)&ak8TOEoH44>cGHfU`XVvFZo11bHTovf<V_fPjPQtsz!XfGWWy1+6zl;9#&GwF^N7pVyC<{{3T1in0tApBF)r^M1%=5uu0R|z08$|GcA%MUH5F_MQGyLq({V#~P@ZbRmp=^?wOw%;+G+n4I`UgwE&VlMM*R7wWuu<Km%Z9Wa>iyBQ^F5k@2@*DB0Rz;HC`7qNwN{{Vg?(~H_pnhKq3k%b))oK~)qo6(-DIWbocMa{p5%TL15wJy?A?zFjsm<}-D08(hki*s+{*F1aovgidVnh*JvD_7zKi%N^DuCM3A6J#yrd4k&UjT6<NWB{bMZ+Hn7~gD2;uWfp1R?OdUrY<Y&#uH)qD)r!r3f1l|wa-g;aGWo6u4dwMJAXGhHeJNa7+RQ8^w7(DAHMSzZP!Q?H9bQr#xO6KvKn2n}m(GT~IXshdl>r9%5n;Y!(nn22g6Q58oXOw;FK0Y?+i*FE?iG!P}U{T7GfqMS2`avwUbeldPVweqbaWUWQz7sLb6#-+HStk|Uqt*6j}vao;@UcT*SY`M`TAPP%{=J>RQ1;5^(l3!mzI9*q}lPF3^VUOm^+KWH!?Sc`y=G2)osUF0jDzm7n!J3UvHlI7bl1y~{T(CcdqG%|Z`l0Y%9C>`;J}{Xli0Rx9doAhPgfsd^o1+l(2XdW=_-8LL2hAL@K=YZ?cKqE5&l@hVXVC5z{j*Q`vRA4XJK>+n*6bDs(x<$3F>ki-B^LLw1q%&Gun@Yy{9)>Vup_k?){5DG(nZBI(|Wt{DeA4RRpL1(hv2)#&^?Cl*Q^O)yWm)ORi;Oh(Y^(@<o}8VJC@q!>8c7hsM)2%nh<DHv79MOZ70JMi%l?xE6~-9s-AVy!e_B;mIdlySiH`8r*{YASMqqmKDEvC!Og(VOc6VEFgW7XtY6Fxl8L?WGXH~(%67`6b(uu7csgpKRVy6f?CG>|wBan_Y%I)Eo8;TXd{Lu|G!46$fIvVPRJJ4zXj3bbhXw?*_R4C*tGvdLVIYu1WoTJwH$se=bc1ucRz~^bro7l6Kfl>5Y?L$3O>*~>EtUyN{oIeaa?~rEt%}ajaLFDzcKLZTU`w?D2@_FmlISC~)fD!ktcBA-ziO9|XbM&oL4qS#kN`<sdgZHZrpY4XWmmyJ+4OPq^O2BIpz9r%MkBywu~2HIU~rlx+E-?ugFM&e%D7bO^1GyGMOH^QFVTZFLq4Pn;(foUU-8{f>z#VPBP06s>Y?BXy-K?UoqMvfR6m3|R?vGI&p+-@+$GqPSqaW$HaxXj$kdCiw9bMoPeol9_Ec9!<>GniW{eFNUX2NpusW?%)C$RbmBm7)ppbF~a6Vq7Y5e#eoK55V*-znv&WS}Jv0-D6*%E?1$b-$vCLJE``{jGsoc(CT{lTZ~$83tpCt-Z~v&Duu_zpT?G=e>%l>c<b_Sg-=$m6*P>HO&Q<AcoD?jjD4Vh=QSZ22BvLpc9^`#U@~Ddd4YJmhr*YxthZpHCz30Ya#2GrH*BuDjbq*e3Rf*nD&Z(g=YsTe?Rfa!L$7gwW%+2*D;cANsrX`<9Nz_<#-%N-=lY@U;UrA+w)8iNy*3L0mU~4$k-5;}BLq^SNvH6=Te`hr<SgAJAd2>*YcQ!ycEf1nL1eB-Ls6r@mZz2R6(bW{x%y7D;M}tF*Bbwv>8zsk*8A-0Y|)H@zrpFG*3+yIQI_T5xF6=@u`ico+W5=C0Qy#S~?SweT;Mt3}d@AU#Oqpz+eQ22GV7_=>MFfi1!Y!=N?^C{yWHs#<<gSH)beoph?#DpWP06hY!dy%y!T{6kHAYHP3{TJCpoQCa(5D@a1wuNvNY`%O?>lvgJxHd+#XT{D`BSu?PwPm_c#6mtb{1!bC+ni>Kcb~h7qOOHEIEfxyjja<9<)9_*Ve0Z0eI};TQ2s@qT)y8t{wQ0b-YYehEP&Yz~60m+1py5?%Bk)qw0($FD*eCm<#0!YcO=G`mQ7v}jX<i!u1vo%zfTK|!0`8FruFo$EibGxsPg96eI}YFu24$_RVI4WE(7;o<aP6Gb#PRZEa(yC>T5?Qz$~h@RibzpwlUAc)p8hg*FeaYh{MbGsf~u;KL;$H?b;6YZ7MvPl4Ml*^&*lo2&IW0;k0TY4w&+o9#k(1*YDnFaQAUQ!^l!#3RNc6O>+ae)Es7@=rr`aEVXxI-9M2<4s=N~>1sz2|>Z45=OuXC#x0ZFyU}9%owI-KzLA8WJIjGAk(1bSc$kxfI5gw`;YjH`ePIMy3G-ufA(tbRWU;-yOJT3@#kS2Hl@ex!U8U#yyC`#Z5^C~CeJ_7;-60DUTqWf=%Z?O_99RU>O+1D-N0lTqqIGjvI;&9%ZOr4_pDg3=dXMmd+_?o|L@mqRm-^B|F;Lrj(_M30fusrA9BypG_)=?F04M=bm97dC5lFM>hD0r*Qs_*?*=`s8mV@0f@qN2K7gH;XnZUgKWLv3&jPbxeMZ^2?{kQ}fX!Io0jvaE$Hszn15d}h1Yx3>fDzjIlZW!X*=<zZ2+tLny98eHxEcQ?zuD=FiPwkocQwpP(;A=o_3PE|zC)rt*Q6Us(i@!LZROo!U5Nn>*~zbNpgQFznODBn}tkKtl5b?TmKx7}LkSA{B4)h-1o=48?GRu@)OU06$HT-9C{C}uP~Rb5_be0$brENkCvu)WLImZGFpT|CiN)nDJ7i%#jc3suG%Kt)**yetQ!qa|0Ls%7@tYF$1x7gf2&jeAK9m4#mWva&uIjk6d8w~Eo-)qY);H5;y1ciq*o(nt;0zH6gK)39s7+HD%@(x{n?1L3m~FYjl9N4474AgR%UDAwTKkoGq$ivn>tjX}gj0)z2@!FZUk2JQVF#@9$F+jn!1&0WI3w+aD~fFtQxxdZEoK!f$Nd0$1~rm)lfYk%>;xKnbB(yQoFmlUTvow|Xl6jZMpA6s;{6r|9bBrUtNkrYW%mPMD1x>2R-pnxNh$b=t#w$;y8E8f;kdc$??omNm@zt^0fNWutyTW~F$T~{jwQI#|avr8gXdhbA`st1Enl7`K@`$5;F-pTQs<l9T_<U$1xNZl@J(OEbWpYFi5tQn_*L}eUgs2X*QQmYU_Ks{-a=E!cYwN89C5CzR~I1Dxqoe0_k3q-~t5~-2Q6c@<X6&gtJeHLj^WO49dgCTK%Ja{>pdO;!WTKkp5Lzk^m(5MVsxUyKHMp<_2(r|&O5L7mayg_fcP!qN&6u;_hmZO&Ym-N;3OQzCT4GI_&W}0fq(FZ&B$9D2LH)jWfzg<)6qKgo^d*prWpOM)Pp+ER=)AgGU|M*59^wEaQ*YDFk{TK<atf*A@si^?~1ONcDKmZ&b90>&CU^Et`X&wpU2LxisQOb@*NrRP;GzC=<%SeP7W*8taAO(Zb0028`p;HQTcr1U7$AOq7lRQKi-BW`jzZFehz}4^#VfsiCL+m{DIx_1h)9HZnWwCYrhAu^Oi&O9EcokfDM0}GfqmE2SWqx=$^vM}Rh5&yU>S3b6jPEcP@RDKQFY1`^fyqVxOWvqF=E&O%90e$Cs`5H0*PrUCpTZN`c*?~Vk`2ai<rb^a!!FhQL3z5r!LTSND8B)Q1oOR13<m&Pk+U#Sae{wx8fH}U6V;_B{E$CCi3Kpn+)=(pVvs2B-u^H#_J=bL@?$wBX4T>(wgYJIs&%k)b3E|&EiwE6V>UDl0%St^_1WRF<vDTJkYoANkRr@4TR`yoB)EkjcP0Hj`FAaw7Hwfs8mYa;H?7te$Ew<FSf5yfIEUcA&08`sz)r#TB5fSMC1w$`WDxZQ-x1lo;hJqQL&dQx?2UE&YWN7p`t#KoqPD)Oe6^0Dxc_I+O;8W~_%yJo=W&QjiN;=nfJq)zc6Re<S>VW;te(r!B*K6`dvL23B%Uojk@xv})LxQ0YUKCMp2U*FcDp6V7zn4oU_h$uU2Osjwg(I`YK}R0367xdh}~dPL{y;t_k0ON{TS-divx1vwDI$fKEtr~{G(xe)!M*uO7Wysvf*^KMNkai006ii<w9|3c~WzzJ4usaL&fgRS<#ggyRQu0U~e~QXhq1m^?XX^!zloUaH?R}XT9=fnD#*JWBs(oMg5pH0t0gO&GPXu<7_V3<{H@3x{rAJ-)5;|HlzyFKW0N@5=!N`5+%|&SGs73-Z~JHLSIKBA;&!_=6A)Hh!r&;Tr>oz1=NZ{8*-<75M#B2gqV`ce|T`SX@W7iZ@gzc0n{s0g~6HcqD-k?0T%+E=oXdde~3c4$NOX|KHY-SMooWe7wsI(uvg*i|H~|$DZq<;gea$w@-p5R=lk;}92C+qy1TB@#p)QbePHw*;*e>ZU{i%}5?<oSa2t@H^;S6s94c6Vff%)~cBI*cXu$W;GhN`l-1)Pv#8R_zU{2x%s-}yIP!1BUaY$;-dUx#5)S6BXN})Sb5)B++cVsE6!nrk}p#K$u{Zb?r9;w;W0SII>{25@hOV2XSqx_FE@JU0f>6&Oypcyq?v~2n}UvVe-iZE#Y2@Kq7X=3UG2A5eq{nzOo@q7kum$o*_X8&OiOVS{fg~nki&9IPFxNmQShx8Zg->#kd1E$1PWIW}D@B~#+S+`v|rpH)9<CKsR7X(PA&|PaefG0#3uR9J5h2E&B$J;0+(Kf^7R88Sq^P%6bAU*Px=C`Jiqdg|K{;|mu5BRs`dCVKWCYgaBN#l|Qt|b2_z)h_Hzs~G`XgopafHsU(m_*@e`)8=Sj07stDp}m+!eVL6S+lHz;WReU8pGNgtANxus<I*;c!)5tJ&3w4!!kvd6hrp0AcNMx3V@e}VY-C7`F>H3p;S_LOW;w^pK~jadXot>GcT_>*r~o;Tldeg01{O<PMP=DyFLq-Kpl(KKBT#`A8EjXB2J@7CX&|45s^}`<ypDBIa6tnB6MT(4M56lu0W!Ck(jK#dEhY!1W4K6r@%23QYx8l^ZwToldOP4mu*Z5JvNUKX;{@o$>x)#RVE&d8P#&@%dk~wP;#bY7sJs~_~<-xT_uE*wgg$K+-k)vQXycPeOp+%UR;gh-3u71hYDcl+5ru}u9MQTcKI4q)4iAg>|PbGQs*Kkku5~j%F-kw;N((FG(z=em<xZwBOiJs+x(gKuc*k{CmEym7i!%@bjNJ@^;+nQ&i&95v#bs2u+rl<f;k|5Ibg+dp}2@?^pMmHAzj1u)j+qy_1;dJ4i{x#E6lR5OHHG~C`F%5dhN!O(NN>;W=z8KO8b}9h~R2cPG~DI_%oG2tZ6Bm8dQ)C!9s%Wo!svj-cD<%6f4S6ZA1C~N~3xPFO9AGl}+-7R<eowIda-#V$hnX73t(K0WC?4;fAq>_SeLza*N_mZPr}J9cpH&a~~u|+YJ8>xls=R(}x0mXUfa?j^MWo6EQE^0R0;WTC9ii-vNn!W0N(>j{X?h&t#1s8<CM?KX;K>-E&TY7bgawOf$egL6x%XLK<LaD1sOc_pxB1a;B(*FA=+snz?w%ZOWJn^$iA=E+NVod<OTYi5!Nubfsq(ZM>$ksC|;F0#cE0X54m%sXS?*628dDvWm09FEs5z;&g?rvHuo4XC97HnrR4yK#xFq$*qM%xSD{fnE>&RQ^$H_r?s~=(EqX-V?97*MRL2eyM!3*n~uVR_6q<k+hI-=oVk28nt;-Cu}RN%O6QgjB94Tu3|n1;L@irhl_qM_TV3&@&M;T>(C;2L#r@1wr|6Y5+7$=1TSp*|@`v@*#oYovR{fj<(2u@|)wIH~7KBF4l2o?iEO?S8^GwOxAz*lcogNN5iBvJA`*05(ef<9wi$UJf%x4o12>3z8o1*|h2e0IU&F`w^Zi$K>r?y(wH1ajSoJS{yz&1WhDq18B!u!!cn1pEK=74B20GGJ4MX0j$+pxfE%!kC+H#D)dzb8HG8_Vf5cw6rkrr9a;s(}C=hXW*WE6loYN(2S~<R20;2dzAAhB;|Z+D8-M<gmSMJwg7BhmWKl8V;XOkoKNfz7%R!w0gq@BY|=Q^~D8l57F={P3ZvHbJ222FX!nZNQ8)XtI9GKxYy?ff`8>2tFxkLt!o35X>r-oc@gT>9)^wo91>@m`a}{yoAX><FwF-HS}YY$B-gMwYFPX%IB?#G05HUqpARj=KGd9^Zob7LhYBN<R-OUD1I6Tp6du-lsKHmV?^`OVo#rK1@S4o%{B)6jBI_$w5E5=T)@=5(&OZZe&sO&q`O|ul1j9`Te}+$54ro{x9qe2C)(xa<q$r5~ZXRm#L%%92(SAfTQ#@O+uN5ySE0`%A8PN5@AAU7WKY^gHK0NKcD=hP%IfG$M@{h?)x`PSqJt2_@0E=;afOceybB95lPSgz4gF+xTm|D@Kx%dgX6?m94Hxoc<EpZGB`%FU>sxy^nTd;02S*)7+T+nfzcHbxl)07+T9`Un_$v8V-(FT8>+Zs0kGUH#KkcswVBLA5_lJLkDbSVx^Kgoqx=!G6rnw2ZRfE34YoDe~1HT$=xn;+;zEpQ7~VgI31Th2o?GrCD<I^z#eg{)jWx!q1L9hS|4?sitmlE&3vcJ*1VfFw-A8yRDiazZx>$E-t>6|R-Uo*`C6UQ8fPgE*NkqwXj42ZLd8he_47DVk1~7||s+umrZ8awlow)rE*cOIQtG93WZqT~f^B7aexsi$;*50|4lmsP(PRy7N)0(>CyOzc1IZVYX?fftU}@`&mB;SA3q-?2Z#S!-axG5nvk4sZHvqUcj3dsZmR_>P18fO~BxwLDB%*cynYqX0VfqzoRwT>TF^U<-*SNlSzEi+lmr?7ON(Gon}j3A*oYmuy)+SGn0Y7<Or8bt{$-sObzrRXo#V+oFWyVy!4Gh%=TeJ<z2Wbm80WUkXxk0h~Zu*2XnJIU>ochh3p;*&z;T*I~Ydf9f@S(|2yJW5f<)pum~+m4#kcesRZ|dl*V5h8oXqxk+_^&isvBkAFgiz{yh)MeS<~eL6KjyM=r<=R(mYh-j?#Rl5j9_xO^Tm^)WbA(iw;v;jihw+M+NLZ*Z;mEv{8{8+oK{h~H_#X3_R>v`&L{$761HGSj<r_i7gPYA7bXqb?dcviSVt)$G)%iTv5Eh6vc=F7d1mWW1kSPY=NRJ3assL;XtDCmJ~;R1L&`lFrrr5K9gDwq!ujBM{}(g3M9Lsc$%c4r3CDyw5v8ZRh5AJ7N?G!=m0qpK2scD^O|mNx+4Wt18YMFWiuwRUG+RngWx_X<?~;kD-z_$1NI;TU=cTESVqj<YlO6BJ!nbqWVO9_Ym)d>mz6!2dgq%r{H?;33=r{N3!OIEF7F)b=s-2fz#;Rl7`mIRC|%T9XwSNo&_c+Y7&v)(Nh=I#x_PQS6mEOfkYokpb@MJU*1(yB0@|h;`pSRq!5qs7UxUxlw^u7YY+Kg)FJxzmfn{i;&Eq*fh_meSP<&rm|)A!8?tKgpH>DYEco+dS`9&l$Jqgx*`GZymaqzDHu^u%8bNABuP??#-#Y|DWuK$k13(}l?81`V2}aGXguU+U&D}=S?A|hiG~rwg0y1T^yhz!C5%<UldtT0tzC&7{%qIlens2zCn#&5AE@6T=Tm~rzDho6OYy*Dmq>mfANGw125L<VFDgbUe&Kxq60O=uU;d!e>dt*=L5wa*7`TEy6JhbsB`g3N294P!FR&dQ#67*TFF_TQaMx{Ae4@8c#lC7G0t+@kbrXXxVRnN(FEY1?<WN=kCL7QhH=u^ghNH$M-qxZsn6|1fNjgTOr^3$R3X2wU77?J1g_O`^>?E=eF=PGs0@!YGzuK~N0>s(h5*l=zKLn4=YA!sIc#LB{yqB3RhH<IGsprIv{h+Pyjg_%aiN<<=#pv&MN=pG1`TU7-*qI+M1R|2Y(f&<hWWJh2sxe~cS$D}CStY7UvpEIOMMON*MSq+@2YOn{0u|odg%L<SAg$tv}TG|DY{h5L#^i-54wu)dw7nl1*^jL2?9~KIL#8|!pAbWrs`XdHH03nAXC;`Ha5Wx_Hks1BkSW}COsDu(gEhUV(OACs-``$<OL)R$X>s0vd?5cdIOl}rV{%I1ErYQ1X0(~usx=EwVE_cgmi<^J=A!4So`lv2z9P8@%@D@w#nXG%|V_NDbBvhYC$&$h9!ZZyqr+f)qjEcc)0cC^b#AJ4gj@MW5jAF0yxWFQTG4V08Ez~2eQZQ^Qf0i4nkjETUs_d?n1TKwV14}A6`@yWRdHO`V`1H>=MDHnMTDXD^tG+>&g|%(qtZk^(#1ro}JOjW#G(*!{r&gMzH>%n>EZWIC2^SHRvM@EASL7kCi4}4oH$s^-<%2&5BTY&eS(KBJn)=&9Di2Fly#1^zAj+u)Br1Ft5Oj-1D&Lw57LzV)6qb3Fa0C0Tfdmgd5RDriw^dJe8s3HuJ~!TmqO6BSV90JN2ruTyUJJ{boZ>tnK=!JgX~Ob3xlqBaIErJLD~sw6K%fO0?F06Yp1PJBw)nn@`O|itjm6m&w0K7~KGyUpii7m@qNrT7lrHOKGCNIrH=z_MQ%44G;#vet;E5B{^{LksA4M~O7RaQDK|Vla6_PsDw#uI~&k7X{Y!x#%_lIW}FwDJG8?1A2v+*rH)Ak2`VN?%1YzzvnH&Q;JeLMjzpgE4!fd+#S?d?{n2Uo5eybcTVd4srHJ#k>8v#gs@K~-h1`{L_pg+QE}aB~{HI}o>-Hc<h^g<Fw0x~3j+U-dWqxd#&^J(fIUJ@M0>Ms^)TFR8v$z$n)c7xqbVFM+bYYm-n?E;N<?UTVVLEilZa-V5LDRre6yMn5rU#T#iFj!tmdhYu51s+9joYbjN$0Lx&Ir&m=6q@9U8eSc?3m{5grYHbF!&^LLAY!Z~1yAh#{N5dHjgNBX*D776y_wv?~-U~f|3f_W#H)f<QwT#NdBf93s(45qBSjPdK3!PiJBtMW{P{QI%F|R|rVBrJ?=Y#Z$$x;tOZ0iDY%rkk1RSeUmlHb$>Cz<iV6$ma_x0s3M*SIykpg0uZd`i4o)*}?+0w)yYBkhN?$SgHqm_J&)44&f+5$eK4=&NP0lg`n?lyA;zgMheoM+`?QV~lVYd~&2RFB5x3oNa$Gdg~`HuFMSSF|mo`-#@|S29)~EHfM@07hnhA0ND7HM~LaR66*Nhu^jeo@FQIn+vKZ*RECcYHH|}n4>sDtY*Jm5x-uUytrl3o(ONJefmeZFW&h>jo=xeqSj?zmH7m6)?u=xEK}|u``cSijRNE39uf*!r9y(ry$B>a6HR!W({*WN3I4%S2srdSH6@_=$sE$-HCg&N^AV(8T8jZ_fB!L9d7t?8Pjl*ly3|9(1<sMFH2kjN_QnjATH0TE$84om_I$I4=-P{kcv>c!T;-$T%PY9hVwfs1qu9)2Cpj>61j>Kp|?I{!v@)>_LmDWz4!?3Bux4sDVOqh;!O19y`VzlZYO@nqBge<8Jnrn%oiaQVlx}~zbP-yeCTypRLNQCD{OCze|4JTfTdh~L=OngYKWKR?EM)#GtZ)ga4BpNnad764*EbMN-<Tq=&vU-Pl$tPS7Q5w<%xK>4)iKg8J;a<=ux&?U|OmLOkU!!P9VwF~Ndmiy#&98)F?%`L6&?QN~RqNaY_*tb^)6`7RkSN0iK#+x}V-By_LmYe{zxq2vBh7{VF>LfIAJk4;6(TS#RR!huZeTQvRB13{I$B3c2zc{=_h5dU5M=yQdU4dIt?7jYsog!?m$Xrr2n=Ui#<0RQ6tCqLq>F4OvxTJj#23m&rxn(vl?M?e&yDK8ru`WhBz`)Gf>+cbWEp`e84ovFU{v<v8t4>s`d{LRnoJtFi_NI(PE+mN3Ymc8Lb5)^@D%nK23Fo2)s6ljPbMp}42CBk68w!9h*3B&<ao9!vPVa7P%AF&<8UAFEx#VCi5&b02|t~FFLEJ>RJY>2-^hytMSckf*~6^)-J->iOG*UkBa&4V>2BWQax9r(L?X`WM-RrC$o#{fIjxuwV~+YSw81fGMSiE^%lY+T;cXQ-)3D%pk!|pC8y;(0@!h;GEob){1k)>SSeom4E_SN|K?SSzZR0$jg(K|6r|&+#)lmza^c?X_W_VxL)tqP)u2cKjtCaI))X0*gnjmhf4Z1svD@QnPV17mesNnODu}jWRq#Qx)tM&4lD0k5eF2W9#*!J_2jp(SG__Y(J3-5X%k7%`u{m08vH1GJ<qlKq%<KL1y;T1swvl3oW8$<`)mpT4nGqd<Xy`gb3rVpB-W!ZMTBXn=Xi^^QlpFrHM-XxBwtK2@NW_FlBiZY4+I0|1OD>Q%mNWh(;dhyfGqL=OI;+Oo@tY$3Np++|0SzNt0@lc}|?khKsrIA>+8o9@CD(r{}#GV6&Y<CSCgj``Yvf);c_OJQ4TcR+fW9SS;e}OKoRXKisWE&bZ42Q0?3PDWctanVDhoqxMD#v|9@(Ghtfr!%?5x~V7ZAK_PqLXTq?b0OCHa&<%BiJ5{rYc=v2)kx<G&zw7kTm}&^-njo$R@~4F9lkJg%7X6xOBVVgl)Wl_0^X}$?&uJk@|JMGStDn1{SgnkYeG=W{?fkO_eN5Q~}7j-QJyPD3XK`Jp0v$FjLWVwq6~A=astIxvP(9%;`E`IVUD9?3DO{J|)<bH6)x#zehLQtf|4z`W1bt*oF(%>A6iT&cd5SO`wD*%1Kk)23E3O$V<IJRf8>j{&J->ae`=>^4tnO>bD<NC*@mfMmUc`K1e;agqB+bIrp_1AGPT8LHN&gCGeO4I$e}K+kwmzkH`CnbV@%@LE#fKJlTGFqqBaZ`hxV6D!c_^;6vP~#+RnAr!h(?Xt7Z<GjfMMoU7Yg<xBT$H7i6MlyZCiO4yYo48rwxnbFxe-IUR~=`8Bx)Cm(1sO``GE(TwO+C$Xnl;nxLszLin)R<N{ZvN?w?m^4F3RdJzI%{IYb(uU1&tc<A0<sW7AVjBjp#PfvV#VLk@WH6|n3;R8DnNhg1<3Nvwd*uZD3`gkbcP?mM5L9HP)P-7!x_Bl<T+%}1#|(5My5&to!lMs>$hkCGio+Mtj%swE+zwik$OnALCE&=LN8=gN{U{UHcsv-jA=<IR_zuhZmRwb7X8qeWHN`C>Nt?&k*1ywS!P8jmNyC(<}JYKgcRMopG85n^y?$$noS7EUv86$Qu#;u9!<_8G=0mhWjd8lg3{ihX?VwAFcty0*{9k8UB)e7>=eJH+E+sK8=T=R|73<3octt#K#feOsWl$TqkYQ_YnS$^09%PZDnOz^x426Xq|0hmHTli{*8m8`3cQNwCO{7g5DzaEfKBKI!4?eoKsg%mvNh2(R=rAM4GCko;m5In3!nWyUh@LIhJ`|QwZsaMxLed}#55GYnI#%85?)y8oxl}1mH4EwWM798X0MG4GB++P?tG)LRSio!nQAs;q+F#>`*qi0lR1>C{0GtF1fThd;eG+LNmP^%!viXVN@hnv!82Z6#Udx}f!i(uz(#o#1uED&O&p~zh_V$Jy=!UBUF0UQaln0+VMn#~`S#@y%01<H^J9Yh%E4)k6}r*gQ=$}>le{imQMYU_=+jVWBYin*F_2!KnxOfUb$twJE<u#tfehY)#f^;vFFgD_LbzHFq@Yb45Z}plKPPq`q#B@9beeU~0cp?`_-_CD=nW<uz>MU{zA{$zJ}75cZ+^U@0s&e)1uTIplsgr89a8}tOF)u}$SO^$0v|xTk~r}*1iMGN;fC;VlLWJ=H5ck<t_{~IEr^H84UO^!1pHt~bz0ibI~k;*%*WROisQU76DR~|tB2rfDfIpERfSUbELXDrRRwg3;SUkat3ISO+qhQ{GY*zT1bmQskZ>A9$&)+qv`TlV=?Rr9Gb^>TMzNTXs`&Y^lDhNd%j4wUX-V@Rstm-F?2j8W;v*0Z-_Rpn0~8-N32_sc;*{59jR63YLXfJLoIC!v8%5q3igw#C4nX1n+xRmv^o(_0(FVW$4ybD+e`Lb~-td*lSdz>#K}$$&$TebkZ`7MU?_`98TWhr4bw~utk@j6@wOMG-3lq%bujIP}b`C~95*)TR#@=Fl*ZC9lcgdDjb)5HuVSv=YnmVK{Zpi+DiCm04<O_8A)1tj>@W7GD`hiNxk5ck|_xq-xCkN}jrSOK}yJZO$_)5Q&=_qFk{Q#?-uB;wB{WmIAr`|u_n-ZBKa5%yW6ilfth{ZH5^ugZ?^P!$Ofq4XZXX7&1foE>ODcMM7|3-u>KMpf55ALC!WJqtsID*LEhqgh|@oZ#(M{61OZ{F@^5ySEiVtd&vM1t(}m^^GV43r^((Fvjck9<=NHZS_ixok3f{OUe)1EP-mH|&FAewW?|y^5Ku*)=6yOeZ3**|#<aqfK~+i>9IrSO#`FTmB)1zaLuQH~b(*A1yJ&CiX~J!7y4EP7`!)g|2Lg1JrBr$St+Tm9~j$c(Bff>GaU<a{CowuiRjgPih^9JS7b@yReQ>2(njz3Flwf)6fN4aGfSFMzN&Q6&QW}N)I&VyWe%v4Lc<ELG)QKo8~5=t1|R_J%QVMf~8}6c*6_OE~wZeOsq^+c!K(_@gooAs90h4BOB4O&lInYL8>0F+Tz|OPl3+Zi~$Kk#U^Ipk>G7T2dppiGjS&`&LW&~DbSjS@+60g*t#>L!=$tbUnur|gIiR+s$+0ZIxdrC-7|Ta>3Qtf+I#4#Sph|H$8z*yeKY~4)Y^HKfd*u9cIu@Df1DJ^-aRC<gCQ>y30LlTQakG}SK`jB{I<b~QkP}NlK+iCzqzeWusc7~^Elnb9pl(NgQ4(Q3_cglMsx(ga<ST%%jF9~PSrOlv$oLso<dveI}L}MY*?#?6M>yJ#eT=)qW*jgHn2i=JR5HMJSLGh<GZsDYnbf&>5eUqHw7qmZIbM&tAT-+?w(@%jH4cp&S9i#8MtDA>94`hYKC+8hds~incJIqKhL;F8oQ&Rm;ObOsFfgx!H~NMOc?K@=e<qRnGGq=w+p#Ej?#MJtaZq$xFT<O4%W@}M)S-@NPMkH8RWaNU54^m&2mro3ChAijoixsi(UcrnNc$I-^?WlkO9uE9UC%BbJUu`C8-Zb1>txe$fgKO3*6*6dOb$T@a;lhGpMA6kS2j(#+EQpo1!-F6RX;H5zBC>$w5&}Sa-nUydDb9xq0Y)Tk8v7iV%UC?v!|ZQJ1*D(bD73Ud00WW}iWvO_(a^d_}zz&Wkt_av|1Qwa4(`$e%@B9lB2BD{kMVhA~y?eN|X@znU;aAz1DDuMi7ejb&>5%~&3Z)N>kV+IM|q)(a2Nmd*F3(#`s)YkMgdI#b=5{?~aSjZ)FYO)?r<ZiUsEODOoTd^kBSOcCI|CvXu#N_yo^W(o?$j;A%+|0GsN>>Xu&2YN%EgV%G1jfB|nmzXQ?ATM?3L^tf|%grU&VLQ*fu8-zCLQHtM5mdD}{jo)<K;=07%{<q$)p^M2lPR(=LI+mT&;MDNd|E)6)BN=i)%7jTNX!OC@$ksyb}YisOSn1|Hj$#%A;A;?LizsS)BUKS1pd54t5Z!b()EmXl%saZ$7>ctiAWoyEiWk!3Gk6@@&d{GPp+lHlJ?B&o(Ue_=(Cy)`uIeOO>4JUU%+&*e35IFxfosvj^+12Njr#V>bPzTO^UGu!4^SFO;${z66vauF*6y~A5wKArO=!mHp8%bME+rx9b4N)KD9!Q;ZA?FeI0MI-vY%&EUeaVZ(yKts@YC4k)sk#;OD@*;}*~)GKiKHovNfKznX4p>)gnc=E=}Q;m1EnR*T}rbK$`t?fRD=70y9j#?Nlee5$8-{mhN;UqHG@pdv}SjZHW4YdoH0Ooi~-XuM`br8G7IPOi^Lx{pAg0O>|^c0bP>-$y)n3%LR$CrUyn*iEQmNh27W%?lYu;Mu=W-!%OIPv?VC-3;fL(EgL{4o90hhSs0#VuNI9{}FHKQ181@kC1V@db%m8v=)V+IYCoL%cB>i&H?INB^D%LjX1p|VZtTpgx$eM)G-B3jUXBfFbb$uyw8X{{Fi?q)j1)G8~|f~`wK)HCQjmm|4w%^pn#WPuqM~6eYwvWh5nTs8c;x}Z?yR5PH8X#v0!Zd9=s1#9H<Pu^EXXb?bY|69;H@;W1$89W$T>Me+hJsX}<!Wc}DH}vPRM|6i@-tl{ZqPnE)KS4DHsH(>N{Z1*eZ#>0;j1L0dWE*7P0(lrMJH+PL=DFaI_f98}JjqRhvnobW5~meglPV>j6=VstNOn79nKHtA$>3>pV`u$G#xO#~g^tFk`_%RrPPJ(JLD{M@eV(=)5Of_ZjRGYADs^fl{33+LE3?X91ap+2n=%*$6ygwLVQ+u;Bv&XkdC(JpFerhsmuzpGGESP51jyOiRBjTDqXtxc!T;OkmS6e{U-nNr8lv{6t9Y?VEH1l;6gAf<13$;r5S9AF50XK~=-AE{DT(tkUV!O;0bzFwm$QnpdG{y}hVg~EEW%i}fD@z4SIEt+L~Cg=TtIfBqoQdx}z#UWH|4E?VZ;SPr*)tV9%MMYeFJb-VQ-?Id(iiotZ-M+MYk`cqT`@;15B)H5|ByoHTiWw0$tGs&29TK(iS2To*%X^2ied7K&<&{_}1rGS>k4yRh4ilH4xC{MHH_ER%aDeI;i+=#?0VR<?zOlCcz_S6wfR=5~lmtE`8eIkQ0<y!lhJqhloHb~OGQh4#cYOk^C@<lkq7Gu)|9UQ?{imB0!H4lUB=tm&azYui{-JFsSAX8-*JFWO1pDn6ZpTdIK%J@nac)cS!9+tq*dU=|-eE%eOid#w0WC>N2LFB2bzJ1+PvNnt)zkI(HXYw8@>a}XjMsPx?_V^iPB3?s%vz%hRr*g`!)s-$++u=)>0W;uyxM6-O%~O`LtUU#Abyd!S51T<9+KMOZ(xvON+``|a?txaD_`(9v-=|TN<bz3aH}ZlLPo?_aOc{Oib?pB%S0WPUGXj2tOLQz^s3^BPLb%**?Igc?L50Qz1W!s|4C9y`p&#|0C_?}<J*HM<Te~KdbO&9PNXPe1iJC$^nh!z+0Pe_V9NAyWXlMR_^b$N2BSqg8gN4x>V7=ok<fkT=YhkKAzQo|?yQ76T<Tm<%of0s2Xy=$WC{yPVNR$OnT@`YQEOYsXyY*%8qh*pX*?vjv6wfq-IwfbNu2#kHZu>jU+<v2s8g2}4KE{p<5$uZt5IEcNlrlZ*8h;#{$9c~V~#JIvq6jE8TUAMs0h;pihO~<Bt8N<fWLx%OoVVmz#8?k(CN4pNX0Y1r*OSIbR7fP;Wwr<IejQOdpYXTSs4>UZ<&e|e#356U5&F^{vKHDsG^K!R2v45+a#?@Tp+Tj5Y1&k5ZuxR!hOxPKjQt&()S-i9jJ)Up>{ENm&{@@PKX%VK~91DQ$wI^%;i(5gf{ayv*cY%J|epipbyq>8NKyu^t@;A%pIMBnlCN0oM<9?qcuayl_*<Q(ZHNt6Y&A^?3Yzi05r}&<Ra`;kl5&r>XM|3p9VR?gL!J<s(&T@5GIvy<CGB0UDJuq0RuY+LEZ$%n*-zD<3*~LVrlDG<qZa5&MEZb5HKeB#G9*JWEOSn`ORC9ztZgNaL$4cz*Pt(1ZGF;+tMt_1`!{p=`G|l*3}z1s6~xpeFNnHrq%(>CuyK7s@Uo5F?Z9H0V&rakbyO%)kjvCdh{lR_~pB<!&1KB)T`m`)c%=pVn5tp+s#7(O!WuB@Wcv4zyhO5*pi19k5D#{QBFNXrs!741##HCtpKZ%fcm2_&~of^cYtqMD?qSmm$Dq(Hjv{^0!Xl&?v039RA-wnIU8HFsxqv29d!=#UpSucV^c1m;<M(AxC^#aaUoVu;a%~GwOWIecB~9sMDl4ueq}(C^Cm5<AOr(!lIX<5zDJ08O*O4P=vE2iSz_(e45t9JD-VFeVluuHSS$+gM)K$mjRJ~pNUBKC6~ZlfdN05~mj(t^@h%8q&TmZ3vWOf==D$AEo~!WNtg-wCn{U}%Fk{dREr7gW!@i4Rb7Nql7+&NEYiEhXLj;jL#|p@vFL|PRv4b5wZC1>&H!CmXLSNu#e(}eRB&A~o@x`;xwGk%3X8!4X=a$JvSSk>ArnFUA8+uRnoR}|~Em4WnghW4P5dB1#nd49my}Uic`Uo>g{JmV~WUndV^M+or@+5*d|D)L#Fbj)hG(^EW$nKv5Yx~`^&DYyUd+>YeyK-~@5x|{dQ5d+d?Z*EP2~b#2s9-o;O6VSIWilx*Bp8ErV_B)ZP~P~~%1OsAAlq*HaiLn?;@+K(Bz#bpBDmM*Y<^IQMDWR@4TX~zn<?6wd-LrX#MU+*+IYYSQICzEB}c{777ehNVrooSX)Sg3ucDZp=JC4_vc6|Pw2wa}cY=_}^sd`4XM)%gr5V_tAYC>_HxVXy*=99X-*0$<+B2-t8p83*xPu7$kPf>|2TXj1cmi_5Zg^ZMVF+gj6O3`vDXblp6@2sz!4RqtPR5diDtDymCScT5(dbURZd;`Y@X|;OaF1CE4s_8=!7*cE8uw|0?h#Ms9cn=IXIhyWeM1l4y64skeTtEdrUv!9uM(#*BO%n@trQtIt(TEaV0!Ud4`;Wb+A}Hl02gaT4<sRoGYcq6C`oXBJ5?H(GI^;Gd(MC-8eFIe?It*=oojZzt>WOe7v*)GmO|<H5n?Td4w<*bThMeS@e`YF^Zr-iH}!FF^Pk_2-4b^G%e&Ro1m;ET45MGNEYPbz-?m3q%f>gNtWt96(ecB6+w$81EtnX0FRm<m#8Cb*Mu06iZ9_Hp3RrNxqwgmozE<6_9Cd1i9c+9@J=T)H0Z6UM>s)m7`&9v`^p6xP?8*||rH>M%h-!FN_U*jjx|Q>ufezjR^kQCB-Wl-=ZV%hHWRa@1|AXNhaQ;T=M)rcYczKrsYyUU3r$X;NiYnWfpl|EtGD$YNCc+z!v{W&T#aXhddWLQZIyVC$Qd85CpA8RJchUH)w;rD(RO`^q7y#uQVB>1=7aJ*OA@$+O88ZGjTdKpM4lBzX?5FEX-9H2x>Bm%Jz`4hBLf>#WOMWqVdC5jxmX%4er7>wJl>Y0`_z^S|=@zL6d$8dM=1&Wuh74ZrK$$KnUEE{jsD+H7Ew~gl=ZSomZN{5E%9nOrooTOTPr)}U?T81ka7kifg~d&Vz4u#Lob8fRzu&lN1$1kM<9>pXOpvYi|B+(}1pt+jx3X4rh_w!Mp3IyL&xLR4eSGXVNavZmrlfXS2G_XcbOw5N4=4!qNfwqb+1B{>aqcOgq>1*VptByt;%PPr6e9wDgd1wcxW2@tvm_sPtOTI##p{<x+G(h~2@5qX`nnY3Cj`)MfgZxdgwx9hKuVzkA(QFQ{>2_uc2>0XTaF8TSHt8NDS1_lj)v4$Qa4ZL_lT-Vmt|3!)SU+u%v#`eErO*@L7EJ679prXt~<S2m(i+zy<7Iqp_GEV?2g$UfU#JjT9=3zi0^~!@J&kR9q*Zpk?p~R+uV#ff}XHn0IMw}BE_JRKLu%jo+&(WTt9g@D*{b4wug3QPO)YjgjCSvN(ES?G($HnO45Wnjr}>J2q@_moK>)`N(<XTH>@sr+@4iz4848>p5kDeA<(1UVb0+LGAu(ZdNUI^AP?5b6LcS#+Q5IVQpGDNcns!`p`FJgbrWf*X?+oCx%l`?>RT;q6ilg{h!)M<uYt~$H|0NM5rxOPs2Y8`b8s5;RL`4<{3KNPH-%fapNrbR(riC&<rixBMlymX%Z|U3d7+k-8qyiW=z(dOoR)w2-##9&*1FbfOw(i^E8<eMMvH|=J(A9mZ6ROd{Rr)vR&%sTT???i<K@q~kKGY%-j`35duj>dfF|*{yhN!hFNc=@>7X?J<Ie6rZ=iM2;Pt4M?}w%IdAq!Pq@K+!vjVAWfhb@SoH&sn>Ak~hs)MH~z$3WASL>q2f*M3}%^-VX9G1XAsyNC15zw!^B%cY1G)Hh;u3~Z0-_nhJ8DDTF`g-x6$5Px?>?60*s68Yzje6w340bN8d1gTZOyNgQ@t^|`GX<7l`U}B`Tu9Ikvm_PY!IJ{GtPmaQ@T-4*20z^5$w%B6+*GAm1aBcK0wz>pEmxm|a=n4<JAcf9$3|NaBouCUs+O_wSx)?<ufbukmW#IKhy3+`yN%?su^{!3(%Rx|`owaLH5n|(A^8^9&#4&FdL~1NSXZiwB^ptSHpx~X)!_+D`_}JXt3AI?h})H?N|c+EckMBRp%{#Jt}!2jVH3<38&AmM=&pD-C4h9=k?=CAqaaHxn-)NPMC{Wl?AfyI10CCAJdeg_OX8D6)4bjr2cw?Ix$(-=xS@!|F>c4)(v-m9&@cLi%+Eo{FfOfOaITtkufUN83IL1C+&p5n%fX>VuBW_TkQ(ZO$17T5-vkxw2swo~S(iP%O6jK)1Rbjq^nhOFeBRyOS{Yd;(a_F@pcbWNxRDLl$Ismg7+jt6u<kx~7+*?(=ZY7Kj^HWoec22tlyz`uPi|)-Ob>!r#hBmF<9iLR>r&U#z6)b2agl@;G2nK3KyZ3p57`^ynvp1-u$XyIYJ+$Ve1vKg1-BqA&QFG}!*C2ju*^ShXx~RF*MXtX>i2~KgzOt8Bs3?|Mblj%?OeD5_P(KYy>B0(M*z$4L0%x^gT!_9Ju$6z1Q`2g3tlbJ>AoREny?_-CU~rP8sMscy8V?sGHB3LS?Fg4F-BCCVsGE!!ckeq-2_=Tjb^&~1NZ71ImW!ep%X=DoOW2p6@Ts?Et{nJyDpI)4$9zUP{(U+OpGi2@@uXl>ZT9$$&@By-_i<aWeBm8Fi~nd!szmI$$*4OjVelsw5P&!so-DyOJ}jU?5hE;AU2n%ZNMI?<=8fooLHDQOP7;iUx4nx3~?PVSjfb)`si(YG`8UBFab7k1T!!J;P3f3v6Hs+@1U9Ja5w6PwF>UUv1^mpLXh)tBI_}Yk&TVcyCnhG>9pFWA8-PoE)lyFdvb4}gj#%@$@ZFN0|g@Q+D`g?u)Gr6hLbWbYrDV`98fDEmQ9whXVRx+g_#?~Nj4ERNbN8BiYxD?zX|@|DM(0DTCdDRCQKKX3KAQ~NHE*-2&QT812l$6IE&D_Pa(Em*ZX8N0m*KU-E|2fz<WD(3ux84<!x$6CEWiw6Hslu<U>PC(WoB+m7f4Px64TrRXAK(gL?68L%71kr&8dX+l%K9NIYzC!M-rOm}Q&3Ui=WDZ62J0_}BR~KSpf7VRm`!V1R=6;*<DxZ@7XxK3pFe=hNfpMBz-Ay19c;3rH#iTkPB)1nZ#Z{G$d2A5>aV5=jnDX$gYW(HV~8_;Ap0(=z}w9YXsVM=W7csh=r95SyQ>WxUQ7Luyy)AaW!S4xu}CS;--Ih_xrILQ^^G^gL(crhJsMkh|=NkSN+!lTEyp?c~+0g_sf9<hEjgHYJ+qND6;m<lj3^Jh|~|PQ)`eSk}{elbU6;YfZb>6N!@`70Fb|&dM_sQaA|QkL78r`));O%gSaBC=3YhZSG(jlFku3`71)%KhQ(ilL2-fPnH!7nxag4+i{04J@R5)iFT`E>q9E)7tZydztPH?;)?sxIONEy9mj9@v`KA&B~_idNX)qwX6$N-1jc*Q<GE-f7$@6xH8zu%gqY4?Q;)b}x0#js8lmwO(J4pJF?{Hd-;kPwgFvp1r!DHgu1Vtl7f??E<>QVE=T>*h(I_ow*Hji2pQ*A+FHM92X+^h!GTkzTH@-94?$|i~1y17`;c?4Ml^cF$B`>869LCKH;`T=r5s3I^I)R@FWq#7Xd7Q^N@P%k-07B(iia{(gcv=E3cuv(X6OJ=gn-1Pwq_u4?f-1fjIDzJ1FNvge3t+Diy|1p)A<P0wPC&brIEDM|%?rS+M03D?b(a}>v2Kzr;)`RtQm}Z1^P9u$3`QTwYg*P+R{or)*vC8tGU@E1h1O-p2n?<#QGi(YOeC#L66*24Gq*MsBS0P}I<|cIcHRg4E+yHaauHTTQwxGL!!>n7vlaXX`N_t#87uDeVsAzlGa`KK<c%O5!ghH+J{;}CWzLm6m>ic}$IUBm!V(xfq=#(9FCA)N6g*_!sg;>DFP&5U8F<e8WN=8%&7X&<cj>Lif83e&nWHbbqWosVg-Xl`Bj^jtD-8{9NY|`@KieS^P~+D}R*2P@QiPoyp~h~gI8CHbdUOz${|ku_G1Zf%W1P^?IK!jqA7Mdzt<TXkTLv^*3wuI|Wa(%Wh3JfE8q}9j@nx}ULIG}BFkM{7a(850(aT%9QW~QtuYm%rv}hf8><IvSxmM4Q)WjeLFZCNnR$CA>OTHXJJ{e-&yeq>2xpqjs6&GU{C|TYeJ4DvkFxTiN>@l}Y$lho`>Zw+>(@?i2u=rkx1F>;jig{6#Sy8{TTn8yYGN>(jw;5`3wC8r?qkd*`YD)Z@FB?g?eQtlvn|iVowIJx=4A_*Tm0AC87Jc;i1P#(~pd&IA<_}9D4{)Vm4w%1@?M`izF)^a%9BE`dfNIyBZc?LmJM~5=joyV+H4V;yCfT(ctA;3ys`@RtomDm8vK55^Txb#W*axJl#0pb2nL_SZS8zHtu9F+`$|E)iPjqf2+g<BTdRZ%@>|CJjPZyA5qAYauy6$wlGK5mE=X4r9q){~5%9JErIU<!Q>I#3QJc<ha>)XHW0%-wKszAJO!|5n(&U2m7jm!FHsU9bUM}VWjTa6lbHSEU^?uICZ=cLFC#g<UOi;4|LFRD0yQ27Ku`l%EN29b~Orqa709lD6b_H|tQh=y~7)_~&y2;&;bU~J~Xud1LKzqQtublDaeZWQ6)Cu1Q&(d1h8h8+H0O9u_U4ysA;rrR>yDmF}ayhiSVm3{eR7P9l<zf1G!SiFR^bgwJRUxnYy_k>xFiIcQ+r&<)#1k-3uW{m``?)mJ$0R^@*h&1JcNYq>$_g8=+$>rOM&6Cqb(V3bFsB#2Jkwnbn8Z-9}z|HCZgy>VAHD)~Ju!vBX`FdG#fV+iHdacwDY$+?;`yf7h{Zj;+1xV&Fg6tinQ*1sq)HdvcQy8>Jw+fdH%&n)O!aETj@d<^wYuU%UhUS&7Wbup1UeyX8+*NefFpR^|>^%<wMc|wnOqjxJ8lATi!CkwhjU|n-dx+?qfq^a{AV6(s_3s4l{IP@VFTV!T?SNOKcR@q4S%Lq}+@ntpZ*C^6&g1b7BEN)W?p<0PN!xrHp_~xWwp!)oQ@<`#_y}=tiaH|Oidi^VtJHU93zp#%tXhsK!}FLDPZ`8W`ak>uuB(~im%8B!UTK>gK3^qiRj<kGY`UyNfQ-ovvB6MaSn#MUUY_<lZIF^ZgruX)0pkyL>xDzZ&$8BS;xskKjba>3{K(IktB)UJ{gCOS`fHWw(*$FZa^_Q}(lvySOBZGmBP}LKx4sE`zFYFRz#iv$b-vsJHTX&RPKV)eVUlM!QO#DNH>UG2<nU1-(A-o&9C6v-!w)PIu3sS#2q!eaFN9;}k?%kqE1n91q9K7pMC?DMZ?alJ0W?Y}Z!YI%2-MBSo>_e^vI-|nawqSr{Pb@t==svgRM_&_REKlwJn(!pQR_xf+Qd#glMeFcAE8m?g)w!PB4eD&$d@Xr25Wq^lm4~`n>hA-W%9U7F|`PNu5@O&2UZ}_um4eKiK1jR`F9gx5>?h%Kw{Yjzq``|*V$FY<|Op0#lR7btT*S<C6xUpCR369aJ)R58)~~H$#N6xKLKD+0&lICOtgc#%@j_i6vfzb-u%-GWP>NH$9|D6*4{#?-WcLyQ%aXbkzQl+kvSyhsEV<x^`H(Qs#7^>W*?i_|NZ0~Qy?MZTB^i;1~Y26k{|2n4GBD2H?0<9eK~j5OFNufMt0c|b)s7I?_wy4W2LS!^PTI?Jzor;Hm9%UAzwi@oy3cop=;Ns9ApR>!{k|{UV>U(_UtM)8)$nB31CFkih8o>;5!*HlUTnD4J*rLTH89HZ*O1u=Wv?r8YQa^f<3U~IxR7C;^VEWKRx)wMDG(3kFTK_)c`Yh1#iL%(0?Q3@HJh954-6~Y_PL{KP+3yA1hnq<#-$r5*O&1cmH~>xVOi^U2a}`d;z@xzDJp%oKyle;Car#D=uZNG5GUv1L_lTedlBTPgXfB)%nU+uA1mG@;7wyZ@`>y`Ic6b+4eQ)Ev$*|$^vY_T4tC4Yr_WIfMqzJx-?8)-}%~g*3utJVOtoAmdoP(9PS?;iK12y#sU-6e04Wx8FbVqh~FSJYawal5$%n8hydV&LUT6l%Q5BZ)g92jaP?~+zONp%XL717{^3$DC@S(!`Odh06!pEZT|8Gd{5m@c7)JG#1JKwq&<DVuqtey{orV5$HRcksB%8pO86x$g@|A*s@JJD=-DM(nA!rO6q9xDOktEckuyaSdoIeJzj?dEGi1Y*@CM0k^VEavID=3*-rAkC~A44jA1N1hJQ}KxQlxE>{jqxR1r2w!HLYk<Bi(<H%8e5S2B)fI)*jvhw3>F<12ta$w7CDfL_mMaZ@0#;-S9~HS>f=WoulmygFzp&5ol-T%HM8&M*EOwrG)vVO%BA3W7pV{kL`6VKZq)A_Hcc#Z@J$B|?cWzTF4@3<>zU=vtZuU^+6}}u&g^g2AR3%?qZLlQbQjUh`X)GL5z)JsRp|O8Z&{|69GsE@r^2T`Vs?#4Vbm-r5cyz?F{cNE+tg*wEHYP!H^X{3xA4nUMQIRNf!9L5Yx#xBw!xFUCj;L7CK1o$PT*G(3vxs8Ms5Vp!9n^~r7{}WPwG&~`Ten7eV)5=t*(-W2`vNqGg4_<<t+w@lZrgfLVSwmen2{G0c;ko1XVcIfLm$`!?#R#PRf+DtG%idi)Fm&19sh=LyY>-6w*VuGRX&NLPW;=cvQ!qUw>~};$v$-C{6Er_DB=5;IUx(ezL7@%bC>p$wpa;hsMkAb8egRn0Nb@pgc>)dS4Mc`|zzYKr56?j#G3WnKp@i8gji6`=Xjoi2n@i>P~#W`OVomCa5b!vMYn3bW=0qfj<_$QBCjKV8c!>CFt*4LFAK1j!^R;#i*tKjrRVj49{dZ!>&6MYIFT4ZA;HX5Q9*q8tC8&YD7<yGBmc(w>>E+B0K0uR6ChV^u%UdXdN%mA*cQxB2cF~BJ#FSSy5O;N>=jkxgaiA42IJd5~C!iY|?|nm5B2)qlD=XUrMZ3UiSsTaqYy<Rxqx{83>vr;Ltx6*YG<=1wBav^Y`8R#A2IU)(C^Hh0yRtQyj~d{o$@CM-`FJ0iEJ&K~l$}ua;M~(*r`3hYBM207bdx^{5iPAfdSS{XV^uTsH{haXj-<Qh?tdXwWc9SRcEG?lcGdR36lme~(?C$c$(Qm-O9<1TbJ+a!)!GMxx}r4lq6bsrtnm<WE)wT)-A*3f&bd*uJPUjaQk25j*fwMqL<tHS&o-@Of|J>`_US<QjF99u#+*PH=a%i{3?tgCq67^s50#CMSn$?iwoS=wK;!hVJY%6H^?OW@GxHrl}R0K;!HZ?A>MgHllCg*Qd9^M2vmz)F+F@oLh@+k~v<N0Y>e2Qh;L*!j*xGk{rA=HxDYA(ATFx)d7&Ipnw>`ZdJC{{x+h{eA0}!yg{DRIqdy{DybBK8&aqZ4PJa)7nP0w>KcUcmmC|0<J?w-XUoWuJ5`*xa?z}1vvt<So#@=?p~8JyH#0UbrN;4{%+w2}W$Y*1SkwH=UZnaOcgnTg{i^k)upB`3*9h5>({7DkmmVNBc1!~z2Fa6W1e2dk1dq!g*vHrDi0=onXs$Hh+gXkeQ@;-h2jv5chTOMKqPMm*P&8g?dwLN`%|6j>U$HMM%V|A50Ul&Eh3^gOr)+J*_ndsw4?o3bAamjID9;Bez{ZasmZyvFns2jO<{vx~Su->mw6+|Ld{k-B(UFc^3-IRt5uPXz1fex1CK8Nj-##;<oePVbL-8^%&!aesJ<Ah!N8yUJ2Q|=c9~Nsk4J{7Z_+L}5IJND3-C9KE#dw3FoHDX0j*h!O8?|$kPK(AJ_z)dROg5~besVL@6x02;=igl)R&;767s_3SkgIpEc{k=KmH*-Yjva3X;o?zDKY`>?S^ogwTLmaohZcV;v)JV{Y5??vVRU14h1gq88I}T&4N0T>YbLkM-1G6*y06W|E}%H`5iw~@T~_~V^tOzTis!gJHp8xJ{UfjbDDC{HE@B+n{QLK)&1Ph7gU2@t$L_GDn6MOL7(g*yA{6zOKt_WC<tRuL!1nK$&P7?eYQLlhsBPL=tGLQNi&6m%zztyCq+$7>svh~*c`PmZrzX4)oI&FU3L(;{G}NWw)kDN^V{C~BI_~Ct8R;EwZ*%Mne0*^wTy=Wu^ijeH(3<x%S*kRXN^+h2`AGJEMN(}U<!Kj9rlt3VAVZmeP&R;(V@iGE+16>YW)U!`bdqhbBI{4A`0ygq^!>4_hn$P;Gfm;il?v%M2#QCuWBb!i+<bTTEN7xQm`cN_%zSm(4ifP6EI4tvi0b!qVuq(}&hl&~JPDYgElk-FginlOUkG+Lq_r>RBN-?N9f?C2s9)^6>-=zQ5~D+g`<WIXic^cn3}D8gjt58*uVGn(3p2cZbt_2mbapo4+Sp~gt4$#`5f4aQ0SZ`&Ewa#5(G?b+ThSO|n6eh1k>af%Vy1FzzS|s)(C6t;rgmPIn_J5D9{)WlbJhfyG}S7~g)<rhE0rD;sYI_qg3;mO9bz5T;wpy${QDHyOjQ6DQ<}7#e*!AO2rbhAPUzzdq5wWBRzu8v$UhO~^%Gt2*T}q*%P^7k@HwPabD^3K=5&mQfLb~CD8^a9X)##@`V>tq{3rHQ2yPXf$g^*Km=j>Z(l8lMkXA8lsjIFi-fu)UNZ9%SG4w^`=28~BV*WPT6btc+6?ydB<Tad3*0(PW(W$)RV`%A%PP>ss?^P(`W>iq5BccO*YC79Aaje}xsFYbDFcC@7R_txDu9(-+E^)?gl^yK7^@p*H>{DqhEh=P>?{Gscog7;EuU<K_boaR+k9KU2gH+Y<%&A2o*Ec5=ObGu4<(A`974munQpkB$k$6$$QLPKV&X5I=iS@dZ5?A1lguewA3mAzeoZhqs*G_lD_MABF40FgIDmCMmWF`YoiI>J+O_RWkummWTQ<HEIRK9rE8=1B}H`(cvPt}vTReWd!dC^^1B%uZm6b~7CI~zWg!sGJ_jX_1dFgJ1RFfAc%BfpxPz_7#llb6wMh>sD5*(*tKBCxpeukr}=C1I0L=C9SRa$h5<y99NHzpU1;Bg`OjexRdh+hI0)G7d_b_7`|b>bVXTzh1=VXRzI2Zm@wV@vGkNQh>PJr?X!>KDTakoVy06n;0I_b+1+pc)>>r13KBBS-|RxLQwO5!EaNUB3UzN5BA>-JRPs~Ld*FzF>M1dCVSV6E`Hjtd7^r>p*QOY1n!oD0uC8PQlJs8=klzYtA$5riXlHjd5*2n$H(R<;*OJWXfY*yK~~wfBv`^l&e4|(<_w#64?KI_vq~>X0fhq%k$EKO)ocNqh>SOa2ytRRH~Iv|(9jPQ5%Q|hI7YQ!Y6^M`8{AJ?fH4iHJX0<AZU*Xm$Oy^&Gh>S#gGxuAGh6>%s}~KzhgYFBmM8E*7fYGfO1XE-41l8@2*^WNRcwiWUPP1Ez86|#l*44h5Jd#-5rq&Gr0?%ni{I!+O_!*Yu0)hBOzvPybafiG?E*&ICtbiOE&Snfj=fHn&fu!orLaWbq^nc;VKmll;NO6o<}h56D4oM#KRp^|DW|uX3mEn%Bi9;iY8pIWJG#Mtxt%5}Rrk2lZVwDd(_TMGrGf_SRABpJO$2vaHoj?7$c#oxAf1GgBBj^kB<)NbVyHRc&)S;IFs9YL%z0a1BA+&&r~$baa+YB6o7B(|FU1;>C?o{s<9#d`$J<`O0HHiRtnY}LIyemXvQ)iC0IOTsaf430ZlTxo$2M(7;Ht_VQ_X0n6F<Wil%t@bO!QBUf~Di}0Fhu_ksk>je^+a=<Q9(xS$r)TQILVwxdZCXp+Aw3G0mMM_sh?qpm6L72mCw`*OPaXOdTt!8G4N40gP%6M0JEE+R7BMEeEJ2q>qn=sMtRBIjToZYwy(EUX#rrdVoc22aA}ej+q>*x7ccmiCsb)4yFCl!iTr)AD4E5)&tcl!mUo?`JuG&8i#&+x*)@0xbmCnx<z`6U2^oA-$Lq6Z*rkRrQn+&gKnXC>5d8|NQ0M>C(95F9NwvxWb7ss5*uSe(qA1_Eb{Csg#wq{#AV3LJL5wEN};dkYcB-V)}rq2A`i-=Ce<ld0imdAo^8@-Kl4ZDP{`vcnp-A`*#Ox#Em#(rHC+mE9NB%1qZ-G%v0D=|j`{-UsqwSQLr1MBs#f3$BKj}oW>-l~qt2Ns9PW+FSmXe!V2wA@Ndt3$>mU2%qiD}l6Mk}xcrqJ%nFUO?+n=kqzSbl|cSp^p&ee?5G4?mX)L2f!$s>1o!SM~>EhBLhmhaDzus}>ydE2xMVS~TsU^uq52)-N@^o0@!t!34Mu!s+U8sdqAi)G8^H^B||2<VDLx^-L3)hZkH_+8^c1E0Ji-g0U$F(&J}+Yb>jPbkW;Bpwt&j?SN(-%HQb0Q0qIehor_VN<a2Bt1e#6lvjn``8QIqYVa_DNAFA$AX=P8KUYMVFf`6K4b&mOLwRz<Q0RXF09(_8F1j^+tZD+Mb^FCl~V(z+jlk{2?P`L3%TywT%CR-7@8lq=PRQ=QOphnu{CNcdBLzYpWqdmN16>;Kn&1eX`WI_+<#_$OQD%XEJ(!b%5%(&vy-SmDt5y^)0Ce>6Rj?38V3&L!tUW|feai@h+&mM%w=O!8(|3u7ZYBI6lFjpnFPv7c7pSqFoH8N3Pk~pC){fc5oo}U(XSUl1k0@Wddc8KfVC;U*GZS;pM*>%u@&493%)}Q@oF>a<kRq_H(0vslR!FAa%5`Yt{873W_SumgNnM*pQ)qYG#(x!&Jdx^rMie~;<Dc@hXjeg%6A@xaKv52(xN(F&HASA87#F9`%y*)ki{FVAC=|pPJqZ7pH6$=f7)$CSspjNhj+aVu}Ylxa^QjUSStGlWHecqJ(FB`6O`DonF$p*%!x$Q`zy4kceHXr(Q+Ax=RXvOoKHU&<-)jK4Jldms^t9@O*sS>&bgmGOpJl`eLl`8Ekze+LIhfneq@Hk>?qE?FVv`?U}NSwt!%4^EcWYXk*0rBLlt5<3+Dg=|9=Pysxg=)I{Str7fK}}Pnr)*qhxiQQg%?*>F0^|6D92I=^{TilU@Nj+0|pI^4+3rSwxm<E+pe1QsN9}PFWdZ{RDhZT)z={Y>9mXgIj?4TM$mHNHFJ`RD=oB+tfiA;|u4k(EL|l0Q}18Op)q-qvv=KDV~)DA??#oQ91U<oj6A1uRJ%1fDWZl?yET?>sPr=6myVK(h)m7_Fv-EDI0f{M+5f6hQ{p(H73moAj2&Qu9y3baE+Gtn)6rgp$F2qKin$OIIm0&a9`wEC^B_}boaA(1EcUIFD|I#_Uku~jI3}7t;{f~rHF-UM8;#3A=pAV2x@4lm15<~iWMiUHwa7Fknd~!CxHYqkunR<K^$(Jjd~e40gTPHS+#Kpf_AUEke%E#t>+_x%5vtWQW{l-yqV`^J6PlSL(OtY(GkCh&e@ZYV$v$|dKN4q!EmRQ8zRxaYzRmM%Tah^;~9$epgDh*MYk2=1KL5Vdmc>uiZ8BL!LHzmb2mC-U8}W?vcaS(`d9$ClT1Q?zl1lxP0V&N6_~AI36{dZ6wtHZQUZR=BML=6DSV2&0vHGYIP_yx8*=kRX+Zg}kdcr<?O2;i+`x5kbjuO+az_^sc02intIC*n&0+@p(x&{6D`k6W?SYm#mjm;t<llviDjb512Dz~>e_N=@A|qda%WfYeO-L-gKMQBpQVB3^OaeVhyEMoVlFS-+l-cGQYunn;a?Nn<E;{kaBMAyF3GVlzT&m*7sGl@;z3^#fMGWKRCEW8QvKUcvpS){#VKjR*!D)td<bnKVn7xvfy*9u&5nnG&<2dCt=n$9En4eoI4j5wo?xrN65*DSBy1v3LNIqDBD>gESn{p@kyG7sLrkF_>?ef*ZV?hhYL^#-!Gw>M-ME%dA@j&J$`$L@-alL5wi)ZFt`}GKjNnl4(4X_DooPJgP=O<mb1Zo1U_|u8oS4ELn^m%aOZKV4c@+w^k4W_>tC2OyKj_y^nM=XSoX%9<cbkEBc404J%t$sFP*ZC%Y)dDRj>G7Fk&Ji30M)Ti6nex2KfRF0<TgFjFsc@O+P0a3LBm?ZEt+)i#eC263f2t;l%RDXOG0w~l%)euqd|E_ONzpUVWGeT9Pyn&CM6@EVoWm*hinQu-crMT4OEXp&_#%?J@Q8mFpG6k5jxI)qZ_%)jrd|1Reg)9FSdad-Xt+;Uk46^7w4m}RE@W*Y9@Dedfv!cth217OJ~)}(E+PNAfy<zT^-mSt#M5yhg8Yy&h_d4W8)H^vwGTvya*Oelw|H6tCemeesVH)j#)S8>kEScYV9~St5KWzRF>Q9OsJ#Kgd78R0A;$K5sHJS56%3iQN4R8!fd3{>2~qvDVQhU6yNJ4e?uLI{hcwgg!i=pAY}ZDG$GFh`Ma*0f4Mt$18ngoivYB>g2$fP@uAJVxoJj@}s#GZ#Fr)%j6@`mZ-otHOK_-WPS5~1-S~oTU{6{kFSdod~QpiRTKSTbpN0^nMvj$2wXbMOTzOQ7XRsD%J)YQf%o-?;kPF@i}5eYDj>k{&=o&pv7visl$-x*bRh#IxWru<R4HB{imI*kQ~N`=WW9aJ(h_>uK|M(WKIU8se05Nd>T@!T|oh%p`6yVZ|A^7w#j476sDa7YoK36_u>2v(A8ED7nNI_TRMun?oJ$@QOzD?sB`F>D+il0`1(5K(C%3o&G8`Z5y6Z|tpw#=*QnSrfXf#fh`wxHO7DW@xKB)d`b<RApF62M-ZU3N2H7Bw(XMr8wI2C6U^VTu-wrx#QR>MXp3d$D1)egoPQ0TJLgO2izH!70lP3CBCi19++t*johA{DTW883nzaB%&n~2X#Bo*XWMZCD1-UY@+R8<-+w$Nw3(j`#WLlVWGR%$36ZE7fG9DjQ=q$JfcTF-hxfSCn;u&{A_Av6a~n<+kXZhY>#mZ`619-b)PaR9AkJba4(62og_XrUZAndP3F@o0D^jAa?#a>2vM|3^5c8S+OT9n9zD1gVeD8PhyYKzikDoHU{)W~xF0e|>%3AfaQRBH-_!OFrS<a?SwZCDi#NkIBY%-AQGKrLSPJVaP-z~z)IoMr6iLDunO6e&*doE;_jYKnAyOE>wd9R@qz+hKHrEK~)DB1p7p<pAj0U<Y{tz*WqalUPjC0fc&yvu3m;R+ecWOVK84ckSInmJ+`Y42Y^-Sl&J$Z$><$@UiZ%5g~R&623)`_iBu8Gui54z;1U9!NV*NxKLWh3`<n|FH%nHG7?^0r&U<kEAG22d-_VpG_8d12*35xu9=YZU9B=5JLC-rC9;BR*B%|TXgQUvuWsQ5jbh%wL<)!UYsO8k;<auZC3L^?*BYYq?MF)GzCQ056&K>5SnG0kZ!NZzYZC>gVcCu3fM-9+)vY0en$lrZ2@ZW7!Wh8zjdg{059>=YxN(_%<5_p_?K_R3Hh9FO5c3&eYYd%`H#}h?I#USC89kWy15iWhifw4h>#StNI3-uNC4+{W1P#TUOhK=FahK>K75bVo0(4#mvmeL!S*0Tpb%0mb_Z{UDhdX#O3P4vxC`%@l2WXz%Q~EqxrgOD#dh;&3#tJf|0c8pjswsBXSlT`Syg>-a!9c0w1UC}d>Ah}yu<Z>=*?$n&t84$p$*?=iOU|~7HCLNTKaVfLI@eEjNE(>g@mZ+ftLYj&r<yxM8?dBf1XyZb7*Iw7^IeLKJIX(5rKZS5LnJwH@f^MhZ8@Ar9&A!-4_9nD#%~BzrsLIV!We>cDV7oJ^-%XDnxa5tQIVXy!=ZYeG61|u)}f#GesF-L{ZTQBq=#F7)TI08y^(S(a1+?8uG+bJeN}I@+7XvoCnHF15HWU2^0_#RQcCP(K`|<2=U{tn}~%PpB9}gV~9uo>N3{^<2{4e(SH|!6EXMrJo!U2r<7~;xEbuhr{!?xbV7qniA;i;#17RXQYL(@g&^GQo6tqnUmbM}<l$D$(W()^g7cgh(21-OKQ(S;agFwZgo`D%zmMv(nkjdrajfw4bN*#T@HE@ok4XH@OKvGRLd?DtX5`N2_zu5rO-yp)1>&*ppjKtOBQ16&FJfg9KiDz5olVUFVQbLyIKGwv00up;%RwAsB-cM!J&S9cqqBVn>T*(pthJ)|zDRYd&%-o+I3(sL%o$S<rGl~8wQdU`RcG}q9|RzAPvE~{G=NFPTDWapH2@_v5&JZjm>{}%#@oVq!huO<){h$-YSMCG-m;z4f_k1wa30@TU}g^-22SRwa^Nudx8f?=Vyp<fl|qAny{@u!Ng$j)MyP<EAQ$^#z`0M^_T%9TW1d|3TnGRJ9HIf%j<77lqJu032Q157I(Mx7&K)5+(B5|E(J6Uxdxb1}G7VuPPDT}uaji4d75BgG61v%o>icoNcl)Tn$*7T7+|Ik8@^zgb<r@eff!FaXp1M1sc`V8;*?dh)mvp&Kg|0!PDWf0OKbAyY_Hro}r3o@ip$n7IY@ESJWPh1TQ2?SIl_}`^4vc)F_O%;gS2zFDt7e10Dh#&us7O77d%CMQ-G)Zh>I&@`vBxU@`}w^iu0XSMNi8g`p*}stSK_k9UkRlZ!UYKT5UK6jDu~$<*Z1E5?Eo5JI8e>=(4X=<27l+162n4ZfGQxt?wlDqv6I=BT-|f5cp(&T*tj%!_Q!A|U6R_{P%Nz#jq>M54g|iV_o*Zt7{Qx?8ajiM3ilD*qO<)-Y5C$oc1__TJM8;HuoW6a0$kE`dG;#Oh=^<4RU~v%z45wANMKv|b`>`$$k+UHQ*hkXE}VxHkvrS3RY&>X&pWR4_wV9_!G>%xJ%(L^Hdb=a2n8eV-f}!gNz(af|3vCCS9RIUnT^mqVN_f|<wRC6Oc+pLmuA(kV_6Qtt=umi^2G=t;1=5hmnuXU(57@I`^eRMX=R4PH%g^Z=&nJoIV*ZV2PlPOL;-X@84RzoYvuxKA_L&2Niz21{L3UP+Z@;LWLKL_q95>F+ucnP#uT+sHr0$1Wd>ce@^t9%-MvhG3OFnD<+OIz!~n}pUJnF}&+sSV_4%Uk-6qvPhvB2MNuUO9$iBZthO~cLYBNW<j!tbr)UHwUGrt$pkz?}pF-B_j%NPYx%B~Z>i+Iuk6v<J*Pn2%W$&!>@^Y7~EB<qYB?O4Wgb_n}*INt2Qx}9L;Lv}a|f&VBLr9GCT4k=ApjIV})kV5=)ejT}sNW!5`U2%Cxx9<CA9<nS^ybk~fmzZQdTEhs8sYKP`)S;*Nx7B5eSiehe5o(MDdP&);@IMnQaq#XLGgQ0}4nF^@Kvorz>y_-;k*-SIp=twoo>4+%)UiytAaKTg$~(;jkb{A!w}6<rLzt1bSHfhu-`DpbZI0<sc4hr5vb&iEgSF01@hC0#8xdsbQjVP0!1s|xnFqA*mqGvzm65$#-3AnDviu{nwak^4JIVFjE%2<9bB?hQ4j*!Y8HKf3kN<{O6(l9vy??h5owr8iQlyO#7#19TM)-MTp)@Z?foJBBfE&qS0T7jOGj|U6&WpI1hMOPK_P>egJ*(VadJY#t9+Z4;8`J|oq$dE+6NANKIJ5WqTjfb)5R_EX`BH8p*lBBW;F{ZP^0p6vOxQmUfCDXVk7e`wf02DW3KRDzJ1gS;+Ra+^GY|%W$gUoGLVby5l>%lUN@-z>BJt4GO=Z&+PBH$xQL1GjS9wr>%ktbN86j9y_&8H(oGug$4WQUeH3fX?0J7kN0r=!_I=@|2KRLLSYIHvC6(DpO57`1}L-x9c2W4-ka)Ax(O=B-ptJ(#gr3gqP`!R!>F4UBY{fJj|jl>hA5s@IN-C=I}D6}#0kO{5rp*c<nnCj7jaZ2xXja4f>FG$Y7AdI(Wx?wgPL`B1@5HOBE4UNJ<1B~ei_O-4_52{%yHvH!rc4w#oDtKP>?g+?KA{^sFHjrI;I%iOk&faO+nEk47n90-n6xuW^#8e-(eJEPQZ$1ua#<OzCt6dx5XXQxFGlA;80Pp`_h|@yM8%7f$f@7+kvT~~o?Hw!6s{7uHB^>GlV6~EQo+bjs)N8g>9w|tm!j95i)Pa?V&x8##R)q=fFTuGZ42Y1L+`-buz7>#JN#t}^&5!^jovi|8v8IEVb~uEhaKJyIT+fgsUItpR!C!T`+?&d^>;&-&!nUb~%ZLMGfT<e}PEWN5%^yy{@B{306c{{gSX6F98c}u=#+z{U2)ySD`jV#xP<AgY1T*&?fMUTeIY=bSU@vXcNz?)JCis{n$q9(NsEbUYjbO<Ktx-rZq1_&>_mY)}xNRIb$UdNQM1B*nt~e|?bH-Za?3|?)$cTUKk+_FJ_O)Bwt<Kqi10`N{8~f1AnSwUNq)-C$oF@k+f@G7YbnsFw)JifmOs-)2b(ZT8V&SAf)RGrsFCYuA3ToIU5lIRw=KO-91gwif7>4HMM=+bNm|dFm%{GBN9L})w`(lE~h!b4p!xce*2^2!#1Lc49`r%Z5WnN9u-$R)fl74WcEKJF}2R86{fjW4>7jQYv%>n|L5N^k~R-)1oCl{#mu&)un(D$FL06t1k<sKoEf#hu)Dn`qxeDLf^;o*vHY#s*z$*B+UXzEIvV4w8VyjA3WP)nl}Gwn4oKD_lSp!ZL>Ry<!A76+4O$oC&ep&x>>e<Hil%b)y1P6TL)wV7Px@)&8|=L1gB@h8<!d%yjDj81NLGB{z`s`K?Jhn$J2WuLY?GKOs^MZr;~RCzy7=)*GkWDD^ZP7l;6DsRLd)1QTN1LCy>kO6rv+BlH_P)?R>{%q()pJh7)e?Z;l&pP>Z?%NooJ<e}yBn@U0sEi^j%JY<*uXB@;85^Rah@Z+HmzrCLOWJiP{t`+g<x2pxev)m4cxagML*tRlM#(U{*A7&`DQZ5-85wokgl-Sc$#s>P&luG<bk4NDL%NeNeVJZdS?6JF%f`;_Q%NK14}GG@sRK|{PQnkn8lls~e7Gm1k1R<$%GDDdIl1)e7Q^X%`h2+gbKDQK!G}386*hwzZxXTQ22_7aUDys<L6u;A#*03%sb@d;PtvRfhY@&;%#V$5??dD)X=~%IkMwy}0KC*HKybzxIu6}Qt|z(1zW@5qq()UXs(rk@_~0<aohi;<r&E2}A&A<nbX12Vjd<rUkcnxYRb%z-_%@;89OAZ6gdkyDgag&@(fAmq03Fd;ko4UItQ=FILD~#6<SuMGmX|=G_5OrYm#MQW1C9d$G;zj5`#viUnq3{gVRw;#4PYN|)Bl!RNXNXP=!K9a8$XvLNJU_GCn5*t7SF`R(;#iGw8TC(tOraI4r5Jj+%#sW;@ow-c8U&BLHw;JYBF;}G6w?xkk3pgQ{|S2eyuAy)AGE6xdjczKL(4+{Xbso`OpkIjOYd6a_8OA988G~f<_&CA?;&sah3BwwdK>J)rt8B#G;%VvE%Za22V0IutG5;p1L)MEByBad8#XBB6dsXz~{eByKkBWUXNThAe-15<*ef-(;IQx(h{X>gboVv(?Hs!-z+=e#?}OcsGNyq%}1lXxCK}`k*f$vEsf}MUIOI6ir#CeN|iXckr%}Flnj>|%D57TY2mRU_-69jS^AqPfcE*lOK*y}<#jcEZMznIqBLZaEkQdo`dWqLKz%8h8E7)gf6(RT5YlZ?u*HzOd`c(McEi2>-E#N_E4~euhxfBoieSFi!G!cps?b@hV*w=Lg%82gi_7EgG0%;;N54^*EMWi?sj7goOB3dDgA9>cCJnPszH=ew5!)Mkk{KhU_HpAs-}&*lQDBfTh(oA0b6)?NPJZ(rdc+6ffqLc*;gsZ9QV^;258-`8{Fjq%P{AXETw^u}q^NH2@2ftGN6oQK;w~F~wlY&N=QE$<;G@?j*Wzc1RBw4)8(OZ|hFVWIf+^rJnX#nE&i@gZa}dU9n8=h9eRAT-Oyj%)p+a@lzedky{d7}-&TTD@c_)DfM-1w);TVEX8OrGcrR>^%4N06zsk_QW3Ie+s=0Kdjc2WpXcfeKjk3dk7FKcMVU_H6rvL*W1WQEP)3~T9s5L+FOXTBUXJC9-L=&-Knpx!jT25Tcta*!YqjWzJ{=%Sh^`hqm&O^tuW%2Mv+uuFM0aJGY1qhKIf#sIcjwPRv_bWQNxgvLm|1chQBN1FtvK=MWez7tqx8(}VQPB?;C<u0LcC$5_+E@)eP+%dHToKZWPqN7b9NP%kRD5EiQ6bvT|1`?h<Esj@YMU2Af3m}{5CPHMmDC6kg0wJ@|r<56ViR6u417(eZQGWMhKeol0IfRkQqA+3&+T@;TW-U_6cuT4DZo@F_3&4)~fB?5j-i%-uehzt{Eak%_?UBVp(M7|;8*7!2P1RSBd7USw<D?+9m(NAbbI-`5NIy%W8x_QBjsQOA7L%3<_UDzwYjoGr!lTUKl-f{TfU{!@9EAff&m0}jaA{I~e5LsA;{nN<VdInXFhtaMhx^5!G|1p3#vxhE9mF=;0Mx=8HCYY>FO&qK&}aYuu89Z2St2#&Q)CM-MAr$BB}uIIOQe*7kgpxdhZ-USm5F6JNw@9FnR_kdy_-o!rR;&X*kSb*q0*sVZtcBBt2(&Twb-NXzHq@%JN3bW=5#b~vv!fN-Zsy_CWiF=YFwCaux35|6I$>k4*lqT9;(0KbUGM^|7i$Mi#-59r@x5Zb3je{VU!AIsb%*L%I!%`8fzIG%f;jC!Cw#OEN5GnJqT<4T6d3sWnL&)hDFB3OES%ZO>`!CiHR<=!>4xV;C8ME4b5av0|2#%qf^sY+pklb_BwE)-c^!)f;p7r9C<19OaN78!Nf5p-|niNP61qeMW*O0yXJi&V#0&0M69y1Rv?wco}U~m+$^RS>xMv>fyasjQl+iAgBc>u<61{iwk==MXy(4DMcxy3k31m85b+1s$=kSZw0!=A)_JqkD#|LneUndpi9Nt}pXvjUgR5Qx*I>I}6Ym{=P(!>R>1`VA@S!fE;O_Adj2c7f!CX1z(_jOE!WxUbvOPFS-L!L`0h+#Wc7V)r+=eUF5(Wx-9TL>+HL~0Q2B_Y%bGZgehc0OZR2{Kpc}bTU-|i8MJ`dRX<H;CMV{fNrfo-z3rR=Xd5>1Enn1?4M`kq{=%)SbC>jy6SCg}q>Ri$tvndqPM<TA4WSWi42q>z|^H_H6{K_I=>PR{zhMEoVNz%Z%T)n3IeJD&+jpQ;7fnk%)$P^~gzVai2G)6j+rraC>+H@bZABK`AlLz&8+bIee#Bbsu2C)!ME<m9LdQ~fPB)}Yi|ff2Hi#%eH%vYdQ%3-5EP&}kLUsA2U#l;P|JNj>2$Vfia3NWBFZyX2nMhA~UmEf;JWaYGAAxseXNjXtCQ)-$rp=A~O;ZVgYPYGm`ZFs_U#PAI)T*Udjk3AWG4ht}Y+p-+NUSE9)EzR@mehJx%~XDS7Q-DRZPncwY`$FuhIeiI|1pxS%y#Yc-*Fak0xd0=gEV}u9YjGAUFsX*BK;$3U0QZf!`+~06Gd0!E4eY{NKg?0Eknpae2<11>yH=KAI+cmDlO@=#FW)g0d`O)I`hes(-B3-pdv8OUKQ347pFb<z~PKil!`(8g#fXb1!j?yY`<Zmq@6W(`0{3?s>Z_hbyJ2SO!f|k9{Uo@k(5+QjtVR0Wm^0l}``#LhdMvNRhDVmutseE&Lqv<FB_wblzI0pr_f9@4%3FD73cGy=-$`lI`HmVBrwngIec|<uDI()P(y~m=%x@pKDS2Q7NZIJ*Q;@D}F2pY`Zq+ISP9cW8h=+uaaF?hnJGMO}}_P_v6C#M|A`35(rBIFMPpP)+CO<-)GCb7Ued`z-$nR(aqau>{<GL-|xZ94q)OAyDEic_nu50JGPQo3wQ3$F{IIt5C#X;FV`=|a<KbUBG8E(5Hj^J4cIK}P4|he5Pa+11<TO+wf9&em@I7KsnT9#|xFqe?}+F~JAoy^q=A0ym3lWH$CQ?xY@4ln6VRoe3W0mLN$<KJTc7)BlRvAUKeA3t>Cd*DXf0R4qP3E~Nk55G4V~B?I=R{p|}N3epg{gh6I(BIeFYSIL}1qQv;CL&cgCCGAJuCG3|$t3O6tVCB@0F)WTWH(scr{+m*t@-IdW)?%&iq^Z?|J2c;=H}+TLbh!I*25MtHPJF9%@U`7y&*2N@1HOW323V6C>9DHjJ3@~I8)_phf>^n62jVts@W`NFD`6npx*t6hQ>Jp1${Fmae%&?VnrdwA57t7ihSfJ9F$iX0K3Piz=dsksq*yXfE}K#1nlMBvEWvU3@>NV1bVp>DM%jBQtVV3u$S(Jm{wkP$Xmx~l(6&5;%3L@Fcgc?q2HC1eXkj#mvJNL0cuVD=XUO&?{!-jH|L6v$4s{UmC|nbU)akr_m{)KDm!kwdhWfXF75Y%6{ARO}BT$LDMvkc6wkrpV4~e>ro%=JEdd>0zyD+GX5%fpzRfo%oa58Mulx27}hm$0p;8N@G)SS++A4#q8{StScjQGB#XB7}63S_z}`fYRkxPJ#8`U_x!R9##a$gHz~ijd_`apj#P`=o*VibTPnmLZ5W{Fg*zmRReHphCp@Lws06V6`5J6^?cIq*W0>AQ;U4N0Ow>%IM`If9P~Kxtvbs%9prq(S1v_I#DX>gu8b07O;fHx?lUOJ&5BSuAK#%!*JOl{AhxNenw-lZi8Ico%4X*NkO<h^vZr}gzVWZjcazY?-E?)Vh{ob$?&iMe=^oh4A<;F_LY?b)!AJ(YT6_&O<ZI@)^u;p4kkDhd={i79DpQNk79jucdZ<Gc$3-G1$y+I6ogB`uR%iv(Pi>*_}ey{A`=-_GYr$m1Us1O<QuB8KkC@_N`errCQcZ4vKK4SWfWQl&fWuqfLUq_AF8DH(bn6}%MQ`0jfxKw`f|ADZX33rsP(LiI2wXUL4X{&{&wL+cQ&_A1Uhq6{_2+NV>Z3wk2kB-wl}cZ`#zjQnKbG|ZNyM=96|TY1P>c$&~9pDM7T3N>FcaH9;_V?!{`5b5JH}`wmqC`r#5Y#MmuTAc><&62sGA55@0J+&sbvBGIP9lb&y#Z1G<H=8p8YsNq&*4>wCxH6@+A30HPbyqP;O?d83vwP&xGcsxrqaRIY64$J2Tw1t^{G`TC>t4jUiw)d_p!Y|6berzo3)9vS3*H~YtWmfs^iE)^MK=sNB~?u)!d4^=RnD}{LZoDqOaonRDqA30hyrd1jpsxWmx^NyuP`d8_W%6%M5h-rc53Xdn;xB(9qWWMW<qv2>LDDy(Z_mPw6*|=@_dbs*V=W^W|W!#*1s&)_!c+PECSCf}D%Nv<$*y_5OX@V}s$xhep9-nODlMknu7rPK$Z~B%cT%rX1A@#Lyngl>a!8$Unjb;sQL`LQ8swIy%Sk;U<Oj<dCf!$h#b~-D)`s~nn3lopCPLUmTc#VIuxOSN*<6)&eZS_O3U^qx_mD;8n&+dT-o@FVl3<c#oeWTLE^K3l2FpNW8qfYyJo>-~Fu{z}ern0mCrc9=??re<v^Ox}){v|A0k-k~39;Ub|O>gOtUYP_$lS_M|Pl<Bjtf@1Mb(-4wj^zysY?YIwYO$H&2oWVl$jA8{TWA)Q69E10VMV#)(_pI{P6-j+|B-)Q|9;0DK3cCY@*!^8zUd$q_o)qYT-Jnp{el9RqwGSTC32`(LBpEo&|7im6irltz_-XSpX0prX;fglD%!G*b@Y|zk0`bc-qsaAnPV=Rw@mO&UE1)P04=Wh)}6akOTO;5_9kWd;x*~A&qD|2s9^$1r2<u><-0h}gA}hnTm)H%IF)%Ji%Pi~(#7*&3P<>X>TUwcE-yvt;0=_6byotuA-sEOD+!YXh#gvL`|}7u&_gyZGT`#|kO9Z-kpbtf>K4n0qOG9OgrrDWkbBzZxGTB$<%}*)NKHY8L_Y#5BnLF(|3)ky@KAkS?jiBC^!~L04u#`DniuY$L^YnYm15~*`-f@<2M-Me*J8M8)bcL-H-f2FlnYZvodDC1X8mJ1CJ=a&az%0Ni%pfpgD@xWl8xl5H3+epRm)BD<B<PKfA=T?K@3K3CS8pF#p}eSlVRtOM+G#d;`~VG=YwM<(;=*VV&*sewhrLr=Xt-%bK+^yBP7E48raW}uHVoyQFL+qE2+@aFHlD>Ia3h@Q>1p+AY%+J!r3?$96PLR)?Ll`WR&&`oD{K@j<e2{mJ5g%sg5ZD0;b@nWw?#$KsU<uMOgv<x>pRyDpRT8>}a;O&~%DK=n(EM!`7Jb2-@^Bt&tv>AHi6<oGWtq$2W`si(72WQXy4Kn*}BNB{1kA<?n52r&CKxqJ`)nVLnlvd)flCrL=}PMcmU4T^CQPdG$J^Xlx~29VAa*TkWZes(hr;l%o(deIIR&tEAqQO;peU^6;FxVJeV;KwwP{Dh?GCsisK$g$`Hwu}7&!`8qZpkWj2OiO&*`?Zc?@5p?WDyP%q$fjj=}zY)D*5rEC8dacE~zKRmGNTkqCnI=T$KABPZ0RX+IHw{pLs<3*XYcZq>U3M>5kVJJ!y^7Zf4R^qLhFB{`+whj%lD9);tcH2MTeIMXa2G?MsQTcVt!72@piy7tbw>sxpV;+vc1QYWqUZOl23lwrqbC(%WbI2}Q~BWIGGaRoyX~Ly_+wq_AO9VEXlG5sFq%WBdn;;N_7Ztze}~xJj5#&$-7oa8-gk&$wG|$%?JmhI)erp0_OG{w56oCbP|!>@^AG6A-m`-b=j0G`t2GLMXAZ&RS&yh7SWMhYkt7~jgQ(LgFKLKqxn3%4XSU;_2=X^l)c2ai+7({}`IN3wXSB7r37syzzjCMGw;!tflZcUh)E78`@U>Rq`0EKcsj91{2;6Pwvg4gj7=$!<r`r5II%F6T3?IOUWESe4hY4q1!7#{SA3p8tf}IAa&@DNht0=-T#<TXJWjAJS#ihmU6)ct$Y6SSQNsWh|f(*K1c`~Exx&~)%33t4Oz~160V~!q;B1PQes?nrlymj)D5mT-%S2+$w^?IaO9ZoUw7<z?9IDN(+EFN&x@4%eJlpT+&OM|LpXw{?R!SO|YA4xo5)^8}$arTkuxMZY-Ln72AL&R~&XrRdhX+na2%n5;Y5U2IK`_c?d<#`<WFWd-rry~%B=vM&_B6+^<!5JcV)*0hz+U~Dl90rfrjG~$A7+$*hgX*)~b+Ni+v`DncNxLU-bUhbZ9=6exl}%j%1FSUZ-%iH1OP%Y06NzY(<!{|Y^qGlh_@1SS8~M=>9x7w}Fh2@}Er~J{ti`A-ge1xZ!cbdyU?PE~oCN(na6y!U(*O}DNQ?esTr>X|sz?|A1}UB)z)^gE`$y3*#S_IU8D+Hqn6nKe#SgDR$OPX<*3aT<1r_$gUp8znB26K7%w$vD1;m!2oBm)9&wJ!Sr@w1sWU0uR%?BV2(b#Z`!g*Mb`ZZPx`XvFz5Ic!iQ%u0N7fGw^i7n;R+=<mci%ZE=s0J9LKG<oB^zd*IF=SgON(sIYFMTk5iVlA8P3#+A174IHE5r@m<xb3)A~q{2w{0cGL1T!b1`(|v+MQ&r3K@e|e=S6;8OEL3?qDw(?N2U4^@2e?(u@k^iDDww$>D4xK80Sz*Q|FJ-HF0z7(gT7TXHp!6I4o|4Leo908e|b-TM+`hVETeAja{R8v<|Ee9KDgBXimZ42@>yA^i2g@u<p*<~>%i^CL7lxN^1Ak$STq?|_1=;=|fGZ~0hwN5hD{jB)gGnI9@{nE!ALcg}Q!KDWh$0k(FM04bMNNdK8DK}eM}nQhfpas%bk>?B%gx2jtU5oMt9v@!fxyf6Z(QmO)<prh8*=>VkekTlSp$ke%%v>Wn(xHA5$B;_2<W!<#@kMh7VKCGafib2`YKD?8U#??Q=<esUx1^%iU8jnE(HTXI7t;<X{8Udc~BSHc8g*dw>mtlRmW?1P~Bz_H&Ilar7WSc{afj(o3H!Hzqm6@&=?dOcvu=}{o|4q>fs_;*F6&Z%f`Z8hRItPb`^t4anxJ-z?xM819qQpU8zVu71($mP13Tg)E)xnv#RAgu%#<#B57c^p;%{sFQKou0OF|r57%v<<UlgNd<lL~nnEj%O+C^3W&tc^mPi<yfQB>P;N!emY|@FH`y$mw!j$1Z>OQ$0I*SS*TUIk$xH6!xRU5=qr(HeG^Y&1~H|Si6hDb=hNAh_8z533*hnk<cMKfjh-#o6h2FAj;Mnf@ut)`yr?)@#DyRe2HaRfc2DNLIAV)Q5Jzqln1XHuCN~>3n+cU^(~_^q!|WIAf<r@7<x|UKUgSON%+!SwMfFn1&=E`ij%cCcufe`K^D;ih!eu(O>bQSiR^y&s`bjbvABT=mK(>_EC*Y&oENJtfFzs!Ex~h5FY*cMG*rIe#HM`PXl$`rasrk;jI+jC%j;0C5(hRnCTR4hW`$ttSqtcTlT}rW+~iOta7SSqQZdL%*op_|L_k#X;*jH2j)hBzo{0jNV~tRZn+_xa<a%|aKgqVP3viu`o0%K*)$5o9pBpZ^{sSBn4Ahx$*qI+Vdc%(FXv1YkX-`M>HR8*1LLkdEmUhlwwR4PyD1|C%s<Tfx6M!z?a(9|i)J>XdKer&;ogma6-6ZNCibe+y{~hu<bjHzN#_=i}Qw5esUr0|pLw_P`6gj(u|I~-7Nh?{BSO$#pJv*1kWPjI;m(3(QCx;t5@Wa`Apz1j11{j-i2*uzVp_+p^{nenY4Z)iTx-)<NxF!+^`#LL=qYiCGD(oKK7K>YiaTY;cENdfYmR@woA5tBJ1Vebaw+98Oo)DT=cSmKULP?s9PcSgR%Y$M>HLVgdS+gG=TK4_<Qx5?N{ju?==i+0;r&rMHo{wBKmm|U(fpJ+j(TVH1B+v{nrn!4g2SMV|^j$pywTcj8v`881HWWR2i|4?(8E&c6f^c@hIS~45nVm;Ou)_zyo-$=<g^d^5%=pqQ&a@vInfUYsO|D>iINu3@zc%bK_#^54yy<HIh35dhM&%E))S#Q&f2hd6Cl{SV@4`%ZJ-In4Z4k76O?L*-0oNH8Y>@bkq3@_=wJWGDKVK)W9GejXvYIz98i;(zny=q}Gx1^(nByj$^)<F}d&HwWw$EXABm)Q`RZv>Hg;2$x)MG$bAtIjAdq8QNHR4&ojI0Yt2HpSLL)IdG!m&SUWaN6YRuT8E^u-?IEb)lNEQ2notghfbgr86;vcB<w21w3Rk#VTKgN_iwe32sK2%30r)`cNZ{RQ5<@tM^Nxu3}#oB6VTfpaeABOj5M$rHpB8yNp}glu0({8g6~vXHQ6PhiB~u32_(x(w5C^yP`mSk%<%oLsx-Cq!o<s<5<Lt|jePxL>Z()R*3^RWV6MnJ<cY7)8lUk&c(>*pgYYxbB^v(kAW$UZK?&IoQn3ws(RrVP;ytVaXpE`yEc+;O8@cwb#iZSkyXJb~o@vt)6;Ub!ql_GS8`E*FsU^d;LuXT4-e!4xwYBe)kyN#Z{7P<N0tV9rcaMn=MJ9l!{;`nn+{2raL*Lv*wTCSN#D<zfcv44%Ir;vXyNp%p-%m{6TBk7ulFPl8)Ex<#wuK7<U&?$4g`An3VRWiBG~~hNusQNhpwibOGnKhid6b&8q)I;P!E4unS@$&x*@59PhP=avEl;_XuCm(ragC61>uf5x-H!XHjcTh+kfX70P>jphW{|NFmAr!xuR~fUixG@C=!~Qn8zRRocRnhh5kCsl70?@ZG{53wyEm$A!D<KmEtP@-;c}m}zI+`DQ|KV7E^QbFdXcuZ|`)lh@+5{=pL2rp>su5rh97%Gf6P9N^Wx@;_6xMaU;TCzumC$~eMc<UK|!S!18}UJVP<rH|o@vZK?#0oIGqssWzFlbgiq;uvpo%QyY~x!^yPa}}kxBQ~10OlleaB`J^>%?x-hse1eL#DVABswgqq1cu4&1w;lZ$}-g_y8=DCS1^%Zge7$u$JlmyfF!A)UeVGVBs>-SZU=JCZluQY)-e=^Qa+>ui<OnKtw~3=9$%>3zR^Y!5&f@v<#o1LAhfr|nZQC?oEx2FWfA**tT3lXwgN#oRe`)2X2?jZPsE6YKwDlT9&JCkg>*Q5-`|W)qoQk(&&B94e*H$^8R*S7t9~!ov51n{F>Z8UF)G02ItJ_!YYU`@@y^1NQ;vYxiB|(ugb&?KWyfe*y9-Gnhj-Rk;->HgGNw1Ng`$o0Srfq$ct~RTP{s##RKxL25m(qbj{d}_si2YolpYgjMF_og$f$m=6}CnhUPRVXj6a?yN!?n(cp)T|$7TEMF5mO7=M2^WA4bByVICDm%r{)a9+>ErwdDY6gEkIGkvJGB3;83~iznBsO(2LJSWgBH5}2>bt<%-MR+gb0FpV&uLmADh)sGttx`MBfqXprfrbEFCtn0Gq&hS?3le^%lxS1q98Vt2LQ>_cc5RmMHRKo-jv;S8Z<jpfAOdl0B4rDR0EFW#$vA)!piIJSxI$<_OK2VoaIbxHSL{7O%O$qW61HE0W<y<caf#pDcQAZ<+Z{DqoQm_ABV$xQU6FW+FfY{i}&HYPQBo<7_zl_Ql_K0_;r#XfGc?bKrR})s&eNDpIkiPWXNwnd&8zMVk$3g~zQov0HY)W^Jp}VIfS7dERw`9sShHi%-!~jI|w5o)@eM&=mXUO=hl0o6*yHyIw1v~)@n9R|b1Wt(K)4~E1=Ry_mLk1hDtXUz$6-u`bkRZ~5w3(LAwBh*jx#rP*6KKZ+!00kPUy=yrmrwYP|3UXmBL5(A*Z<kV7fI~XfQuInldH-cH2$ZJ4IUj%<VAZm%1i1g^InR<lC!D#ze1k{i%aJaDZxFMDwR|2Va^ht?h$I(eaR~+s@6aU*~Drc2jKMm%LXg>nKYGn&JlSGU*qCKm~1<|pfs1Ur!&I69JiklMxA;^xe6Gda9(!onu{GOlXMq^c2I;qvD_Qh$J^JpaZWyp)+m8vDY!p1ty=(>7AEwwA4nd7EugfakcLb~Lz%8XhTtBw$fvX2J42{aI@<U$MU~wzqlZCTKt|6arKpfPwu$YkQ(21Y1B9sg;0JwZ$L^5z;!hoMgSIy|_XB9K``*+L;xx}%nc?ncDaMH05ATKK1bdjA`J*1h;YJ=j@*-n01X`&WJ`T;sq{1h=tjWU{Q1E;0fRmtzEs^2I2S8-vU4}M-2ub0cyTNBixQEFuj?1jDv)tLgYH6fBt>@(JXT$@I08~5y;2->86$t#d)@S2)VDAT}Spwt^J!_R7G`2vi_-qlH+C3oJDWwce4N}9*<JzldfV4>sUgQ|41fwTwt~JsH%#AR{IvFENEbY)qEdx1nk4AvGY&OQ5p~vtAebvG~LO}A7CVSspckcJ2^(3-Gz(mo{)rc;Jjh3F&L{4mHSw%r1A0gV!{nqgG&D4F0nNjQB?K;-4A+i8ShOgmiiHr0#kc+xn+2aT+3U@6GU?C^K(!uu#sgZIUU6UX&Gw99G>8NqNdgs6qSw~ewlM?kaZ>oQ>O&5<>?_}Xze-u>n&E>FivIP^&k01&~>VS_D9$eAT%E<*kXImIOBLgJoYF9`+(*fFfP!>QCZ8&WJKtKQxiPeC1tvAg`sj0OhcIPy;zxY#ZTcO3x=_24S;@*A&=ZF8+2X=RF+L_W@(k96RLIwZ;2ml0I0Zaj10hWm`F1w$-EexZrx-h9uU7mG*hRicPp1G6#`_Z<rc&{xMOJ6)byN)}$j`HKbxsscB5Pbl`1p66~q(yAuXrUD#Ls3D`OMxT>aDj3`k|s$9v=RoprUo#S`cW}_8c|N6c70G1pz5Vk%a+8_z7J*92aZK!5A}nxQ$!Rk&>&(CGGLxeD$7JPO(bwTxQr<Td~~ChO$cg~iIeGYG8LjYg~BNNuY;X42sya2Ra@02a$#W9N+tT38UqJ~Q%NvqF=Tu;)SB676NYgJduI$g#g^SIhFNy*YN5h%(I<9t_Ucs5;{4a~Nf@ce_!vX+o&5E^KneTZ#5nrCb9v}gOq(!d@uunk@L;f#1`s?`(<TlTDr`NT$)n-*%Kk$7=6Y9}Wv2-dg>tBHu&w)kZDIdp=Uw^uTzs&Z;m_CWT&l4ryHM_)VSeso5?Hf6Ob~C5@`Vrr)8b_r+NHCF|BAnSEB75f^O&oGVtE?M>Eh0R3JzC07e|XFW`N+$cvPllCcs9id;7SbHz%b)wC%y1rBh%jA;CaLI0nOc*Q&G?OHc;m3>u5EQyDs)7HKB0u3FO`UX~6E%dl_<Kku&9jQ>p;11ui=6vm1y6Y21<U|2dT^un-M*dMabs*3(%>ml{2We?Ht2T<4to9w62M`*M5P5m*8<laGAvW`vUpoWcxO=Q!ZOA+Jcy4{TJ9jL&?j<m4{*<`F*wX<h`d$cWug<Sb*MdEUNbfVbt<f<?Ci1tH_c${>P;f?KJ<~V$7h^j#I{f6u3^R+TLR#g?-b1zawk9EJ(nHrRk#7HGPOGpT)6@u2oHUYc}@J=X2|EPwB24~&Vj*aYEN_YA16FTg6-+n*TBkZOV$_F2m@!xxJN^k1sQkw}9(c%AV3DH@Ii$8j#Uf$AJ;G%l4TVP#4JX6#YLTAbB>ExR;M)wiu`v~bjCH$-SS{(agl)#ARUVI->v=6SeF0suKp1=7IN!!k2-399l))iBnEkAD7$7*jPgimn;vQrorXI{q_#@f4OmOn#Z@huCLVGlQMC2egUv@HuBR(T+dc{Hno)sBrkxB&Laq~6Eq&N4W)l8~JkLJop58Kz`18Fz7s5QgDjgkfikWI*<UQVWL)lh{~uSVuOX4UG&F_^qK6piQ83vQdm>Fj~Z+q4Af9UAwQ`tE$>Wnr*9@I<&?0ve`kS0wmR1r~0vP@=*EIs)=lxY?y<ia(tu>Bw(q72Uvn2f(e$OGK55`5(}wX@MNQ@bv*>2iP%)lr#m{76<96hIcJ=eot1qUJ34NOLe?5d2V(?gStCqHBKUj51?&D{<YHE!`B>z$ft{UAM*y<S1FmBDNl2xP?<JKkwwn&+r0yl0wBhU7{a(B5))M}s4?am}bPiJI^j-F(boTR07o0vBWo(u*K2G{D(&_E1&(9YpOZjNK_;FJD5>7lxV|*%Ibdf^Y?5TSb+=D%z{5iR$cQbVwzx$nQu3|bfc6exv54xKZuRrb+(n<sW-rQ5HLBXCNAR-nKjDq4}GqIV7K(-=+O_;duM*ZMuEhBr1(C>#18Sy9peW$~kkH_YL!x3=F@k8<j$Du;wTqX(*muG-N#=qouV{Ls=M#jF$bHX?ymWf&qtCP%zTpkeUx^Z@)3Ng=C7=^)>xduhh*-Dl>+*y^W!ZKE)sc07!6!@RRUVbhkpwuj1Z0QR*{*(-RM(F(WzQNxBv6tBTIgoRf;7jzpD+E*UW@1i$v|2=PMa1NdAaPVOtpV0+H2~%NVEmLMthCs<H3L8Zqd)*09Fqy8;aDgTiDhXZYkqqn{A*0S-{B*wZ4pa^=yS%UZtsbhDD+1C^Pdafy$sfpijYVc1DDhkraEaF${LPUx&t+@|JBD2uh|0`F8>Tj?1!YGrKtb)$t$g1H?@W-;6}-lHbe>8SE6IEYo!%9Pgv+~V-Yzm={cz*qQFtk4#m#k!j`vc5-*_49Q|%!vHH8mW;Bp|BI62XAD8@zO}kLoUu5irKpq0HlCBRiw+erPq*_5|gsXoG-kgHJ1D}LmzlI$hm=z^r4%h>1XOS`^C8<{92<el;jD`{j#JC)}-!VOV4}}XbN2{QsZ?(jzPCivBM@i(d!O(1rW`nWixtXgCW+}UrpnJ?3ic%tn%xUqh3{SbHE{o(6G(a%hXhSLo3Ck23Sy(ki(d}+|YfS8&#3xKNwafJ6!+XKrpq|k-=Qe*hYzu{0f&dskg(%8$e;coW&*bVbqYgW^C5iQAiF_Qa$g7+SzK>j~nI_q-fk_#OrX&#@)iAA|)G9Anwq+#CavB=Z9yoy*2xcoADDXiZE}Fr3eO5!zK)Kq6U*09iCPAx3^TB#P9w*M;nPnd@+cL^itp^l6Ja)eoDsa6?jELA(**6GYG^WrJ@ycZ9)iu{A6O_UZ4h+WxPzWJWDnj!g(*QGtA&DL>+NMymM0RCNq2MSDv7{_e8!?Z$g3u=Iw5-60-!fB(v!v>6CbZ{Z0g_tXI~tc5^mc5e=|2=69{vzcQ5^&o#Om~cvaoanN@TKt_#9I6aL^V{j;^rk5Qff=HDhEK6KDOSwe=`rAL*mHQLjlj8#AUz#YLzN*zm4JP)mwuf02)KrCJBz#S&DJ0H1g_jJ`3u@5y-|g~}@;caa!M@RjF>UoP6C6C+cMbrUUveltsuv3@)<AyFIhE*@|1OHaemM*uQ1)gm8#H~OhG_L>@kHx~p4*EYY3s0@;Yi%i2;+kr7`gziuT`?W;aGIAi4RudmSTDw$9*<m|*N@Day3ZlbE2{KQc`<2wPyv{79v%7Jx;W&#a#%L|dl+S8dY}b$haL0@lgxxU$XLTS#h4DazF<O4Y&HnY2J9AMK>M=JkP3;V$_!?_ogkhe>O%nS|OF&v)o9i8d{Ikw+&Xv1S8?Wh^N;8IwrfXz&-q1<Vj97Vt*NL&*rVGC1tk4ae*rC)g8QlCw){Z#IrTYNfJ513%w^7Lp<kLOC#EMuEXiTZ+K48v}&4OZ~u)De52ufKa_I)(DD^Cpmyy%>bC`AY1>p(p~uZ#Z?OT+$`e)nn=enq3T&mFmzwK7@JWanWVe7vQ(M%N9_b`BZk>DPo>tUlzR#TzJa5-y?^KmR)37*Gq*5>Iv)4628!Ok{ACcmSgnAXbRp+%pze<(DV;eA3JO<kl9N{T(y6ta?z+?7`3>(SifB&{vkh!gnzZPh4g@z@8%RD97b7E&tz%w=7|D!>xBbcRH<^@ymn*&*hm8?;wq2G)DoP4#KjhsOA#xWq|WE99DMS2Q;ZXU#k)aqN;y?RR@px#U^u>W1It&)()m6iN&fTrVqI3)|%|zH~WSBMBst3;!N6yd}1%E=OFBvuZlt^zRE`^+9ny{B8kQHQ8;<NzrkK-q}4@~_q`7WsH0im{0`&?A=o9mp+~kgj-7W<Z5ee<p-RAuktRhM!O9hOdjXV+Wn<ml#bQV`D#Mhd7E(PVRer?Ll67T*vR!8D<h7rW%w9kt1XNe!X`ex1mR*>)C>LrK_=aT;*J!@96nnN2%1myL-#<B!0;F4#_Y06+kFON?OB6+H;>@;PPo|c5Eu*lshz&Cfo~`0=5lZUCx)3|X_`2nJ&S2@R7Qsh`X1Zi4HwdpT(awgjXcQu{F(@-`J@OaxjDj#mRVd)H#-B;-14vb(G8Myrq#@Z1o(hz`D&vcOjuM8mpEhzR`b5)8FE_xC>8J1oKy28*YDS@TUQ>ZMCf=+KTHO{fAsY?Ih9FC;4Y_$dy@zTpw8@@d6%~a|yKJeY0eHZ6vA3l>(=*Z105(!(m3tcLMyaH-Q4m5VPzs2hLyIB#u(BLEz1hwRA5SV-Lm@pyo!#i8yMr+@Y;bFXIh5k>ORV-{iF4c&jd{MzDh?e{`Hw99aFXQqKlcWw<|bfwhp<JyttK(iXh|AJ_yFGmDxd&F^*5{jS!qG<mVJXoP*I65Bf|uM<hQU36mf+imN=7|A+V;Pkr2R@D);K(C|@Z>1PU6{bx51XPE<p#pn%a#P~Yr?QZ6zu$Ps_2KK>Wo&Ea9%h8FjwM|Y&6F@X+%e--vJU6SCuuuz0gM|l?pPB6;1_$mZF#S;c{E|m8twc%3>d3X9RpaBJpRLE1rK1xLZ&J8tM?{BfvTW+PasFf*m(Bv^)8ea;dwf>o+Jp%0P;-ZP{U?Cr6f%(Af42i0o<c1zSj{F*D4cfU42mo<($dcUeH;tZ_ELQo>0MZrYLBjRaWih%4V_+y$#VPzqq|q9E?$NcW0^kr-;%*=F3g_Gth7}g=q24Tga&xL{V*AEkv0sNCM^_5>>B%u1Cm!V{?HG-pkQX0#6ZBESVYVbe)G5)KLhr0cr<fpn#1||M#aSrWswxQK`Ag*_C!yA=4@ZZR^ahcxJ@gB<w@;zp2FFyrdqGqma7ETH{U0$SeZR!KPUZKm^J~q6Jct)>Qh_KwqZ9c&(GZcGn6n=+Y@FA6q8_<6l}K!S#x{=6N=gF%t-P9@YAjG`7&GC!<Kf5FTaw$Hbk!`nD=F?&EYdtdK9UmK>A`6u2z_`Moa6=QFnp(eOw6wJ>Jef!w{dljunv?g%5n-@64MSLgAMnCbM82bGh@<*cy&aRg8XLZti$<0Uj;xS*mI>$9MGuE?Jgt-Lp05xF89(WkM7Wj_J>z38jxe8n2AFV52=gOk0+L5E9aN7>ok(dF>z2-G7a)dq+||L**4`vm;(G4CkGJpB@TSOHAd*NJa*w_qq39%`Ph>{-efQTf=?$(@T|;6HLW0SO6&Xw7cEZeo-4M>+-|v1Orcv<UZV(B`EX<6XM&(g`rd9&p`Kp%WqlTx|2k7su10@do3Str<|-#|J4X@@u*Mo_0{0WLXn22Ryr4o^)rA1B{}&NX>`31yBzD!}acK-B)HeXckJ0eYpzj77*Ize2RmyZH;-AlkM6TC&Oe`d(6u5wBn>bCj8XiIxsSqEkg;__Wv293Xq5?9V#xfm*OEXkfJX!|7zQ2Ngza^RheLKN~IwbE(qg3wn=biL<LlpI+65+!T_1hO!XZulUdx`D^57PWcg);v~#U=NDrmxiPAno6t>}qf1|Ah~$Q{V3GsoG0jQt4dyRU}`^yPpxj7g6&;``~r<*sLC$d$Nq9LRSRzQ7VPhA8^^V?@d@L(Ji!S4*VZM3NEvK$|qG<FAv^S!;-AV9KmM@LjD+eGm)b$u8|KRG=Fz!Rojc^Rnl#y5>9)|@ty0JmikPOfG&O^)7}^%)fmv*G}b><cv6CMK<2(s-a(k6F3zXQF+K!u89T2j?Q}pA4<nQQH(Tm&ts>1ONm2{TPFQ9Dic2y?zSSte#Nend7xruB_4hXDs*WurKA6X@K)yy0Zx?;40pDH>r!<<JX&N#EU|=##CqZerAu)dIn}y7I(?{vvDh6Q74m5Rl!C+W7UZ#+EwB-Phc@kh*Dgq5W46ISqmh=w3sP?2<662%UWv#I7{W|w^uC+ES3>)j6b)M16nVb_}g?j2S%$afu=mAlLAt&kM@X&=g7;$zxz#Z?ft)GbVM`SocQ%*!@lp={fIWix$ji^CuUM~;w`XL^srbpj`4{|!>;(G-?Y1;??|EzoDDh!93+DJ#rg$^zkVvBm4@mwM1KuM?g_cI}pfjC2gTX_%&nNNYN^|*Tya>2T9iQtAXlLj}!$q%@vV?Q=FB`Y1%M+Fb9I>3MimR?a64#z5uDk>k9^fs_0>Y^wzZ?0&dUq|@=P6T2ZG6a=>SDri43gxHLfwBg6;;c#)STNzqEmWCwOBvLZy=r0Un2J9hqC4J=<vBJNc03?>R~6%qC<FobE#Oj5QnVVsQGSeriY$QPTEgx0cYzQW(_uNp0`vd^6Cyzo;>YmbUnGx&kmvj}YZF8dD*!eOUnLg^zMu+_!p#@3Qjm&SRsB^NK5FKCT_M(A7B(%~QVlWWcN>X!xk{t(5QYe==fH;sbJSXXhwEkv`IU=QjsdpJvOd`}iA9+EYhv_RP&m`DVWD|jz<la}Xq{>5%52YBfwUzkY3RXTbe_oIs!c)sfKQFid|%Nw<7ZvQ?0zUB$|oRsMhL6!g#pOqVUTdd0d!ErPJIRZSY{CK5khV>E0a00x{sV&`_L?*DlOUSALEF&v?Qko$Sk``ffYAZvNRn^n3eVUEBd`z71|;o$^*e3Kd7B3{yR}DAqZJQ_t2Vc^xh0B(ll5mcnG>{Hsl-hg5-$1Lw-FW5)^CG<KqhF&7Ok^W^CqjY`DnJf5I^h?}}OE(%Ccs?Y0=E+3Iw`0-N)y<|`tYpVbsvC?EscQ%;xg$D-J}%|m!8Z&l|9f_T9aXt*>0e(oE;tf4+ID^G_Avl>u&yKvtFT{od2&H(Fp=QXI7^E9o|YW(G)x)G+qBP4;FW0MAKR!KapRn6h%0&EKICuc04WJXF^01X?4Y-L;)$s#w@!XUvD!~PEE1pD+1PoinLNdX5Rv0-@unl~N)k`<6-K|37;bkBT4sR%V5%A9xnJijUQu?kwhi_KIvR#0%!y|P)AHDIAd*+&R#5<u#}mzG@{<vq&#W1P)BS|&5)EUkfYlWEXQhU_Rve#i;JmKW7{O2*=ts%xd(K(MkNu(Jbtm}7MHu_0ts|K1z%PFSV`=vc$85}1<_0EE0GNt&Vj%{go$s$DA$BuqeMp{(MoN<>B~%SW#auj8CG%Tjj#+Tyz6DLcLE*j_42ebx~rO2v5F3Y<Sw*++m#zNt*E6%)krzX&&_2{10%_i*buU>y6PkuB(kaB{6{U^8M+N`x!#binsnA@%jru*@<>&t%cjEepUZznr*U@<2t^Z3wdJyC{B4c=(15**t)s5ik%daf_6{A_K8bco)Z{Y38D>U>yz^7Xb$HAyG<byR6fkKpEL5sF0ee+s81@QR-U0@wTq@TeLc1!FW-#&>+E!d@nk{@+Yv6NH(qjM)sHz>HrDG^fby>O2<qsj>s{%9pl$?LSpJa5d~s%+Cga;D=_E2PK(oxqh9%+v^<6A=PN0w)vrKd8K1S0y=6_`f=OV^xvaj7fVSJ15IY~%1Zz<^k2#?u!BZHl9DiKmK{2N8^SpgtsucBEKGa)>?0JQ(s5%-v%$xOup<sK8N-Qev=EUf?MP!wR$xY^xfEsdw4?B5e_NJ^%oLo1<BX1V=G=p(enn^pGTq7X0Wku&L8SLemF&B?-<!6{A&%U%iK!`ZN2GdrComh-%>z}|Ok9y9P(zo&+3I+Y6=XUH?-x_TVihZz<8&o^k>v+q04WewCB*0g|g-DmgjtKLhWa+fZxWu2kf4E1i9L<ePMatp6k|)qL6l?nTj3^kIh<ZEiH0Gcpaz;AzgTNdn$jxw0$!9fYIMs)&8ZD7Ii>^ya*szR*e>f{IpGCfpN9T}yV;5{s=E_f5pO=@>T_pfbJ=Fw#M4|9NsFkurkM7Gl3Nn)!RGikPhfA~k?o_DfHs?o!gfVSxj5c0Ot!FGU!0k?P(R|p9Wi)>B6oDR8!7`6+p_Wwieq|i6lTT<^E_X4rI6T3PSLa8TTu$(CGp^rN$4by=d1vKkN;Ui+rT>0+)^2${8ej*TVcR*7cVZ!5sN<wD7a`~O`j!=-AY_mqki>Q-mEKYqcx(v4{kW2O?1$oarUSV;v>(kBNATd1FjjG+C;^EOV1pwXs4kz-!ah4x9KNOFDwi-PN5oe2KJxCS0PPdkI0Ux>(GkUi1>-|$mv9f24^{5GObje=3PQS8$6B+`LZFwI(Korv_>g^vEVn(4G<e0lFx8^b(kf9hfop=J=gi>)745M47y#(}h?DZ<^w(?S2m29eQqf}Wr(e~=I}U!~q+eQ1f&-*`{n=&GGwVT<@4lc3?$tnBnewcL_|w{^%uiLHR0@EK)8ptkJj;`hihdG{us(kV3+(`8aWi^EWSh|F2+-hIob4z8FIXHWqDIBF4hYevd^429R%?NIe7j$5N0yB@*e0`izq-kcgdb=AFo?n^+!6vt(c@wkiZgiNqIN*nz=K1=xqTf{gb8>52hiscwDBBah}-n>@rs`2MGYlQu&1g@zUo&TP7$Ce?c~4CEv|s<uQGij$VAmQd_qYN3jp*VO){gr_@%+PNyrV*(7n(SB;Q6&vMa_T?k*R`j|<@wSI4&iR$HP|=dI4m!tp#BMI*}c6&Nhw+)x27YHB1?b+)0OknwNkzr^fAtpzKUjC4+7wSvkkZ43{JqaQ^N{X&#m%LFG`3w(CXn|9f=7Gajve$HhoH~nBsq*xN_{;kR)M9L#XKF_5lYfmr}ftTn8s5;`L2-VhBkh=r>CEgD67p?511?*8V7#!qD?Q56b)WO<H0r0OTbX$}P#gZkl(6F2T9o$~suMJN{K%PID6HSZ$odSORum^!7#U7jDuHE}cY<P+CwnDIPO**XsbZq&O3@1mP{0j|RU$TbydjD3?lu#9Bf3NiP33#6^hY8USlu1by2#bxFH$Ccle&RCOF=<7^kz!!Z)<rGiwTRY(LU~jY^APL=fPB;Ah>%~&r>TNYVQ5;mHCzVSp*E-wL{pdMpnqfnAqcKAVTTL#OK>1Co#%C)lGLhOz#9x<ApDn#mIobo%77`0m^fx3+w1{-(o}4WE$Ml<f`;$Fuzwb3l#JA_gtOW)3>2s*mo2D3J?;Y)fQ--&Yprwv2-79g??902=Wv|IJ1(`N?#`Wq8oDx*hWTc@$}}$z&#GK3|M4Ar!9C={6e*e=yJLC~U+!_{Y=+$<Adv~{F*HxIt0I94kFG@^u{c6xXy$YbFR;u}tWU@?Y{m-D*0C`!Q9D8wxlDy&K_Y=q>y}q)f{(3-r0D(OV1nHoEPHlp9kMSiY>DuR!{k+xoTPYppj}$_*7T;1g~iTC7yN?iXaSQcNRR7kk7E`pu7zWXA8INK*p>o@Rx#?-v4nwBKXQq4DoEK#DxTLtd@e5H7aY%%o~OZPjlD&#A7Oe6A&6c8jA&r=+!^sY*M10b5=P-%6NbR|{XoDYx9SG~2;!-wJRJju`6BaB3xAxlDm9+R0gKXZKfqi@dlq+;JTOY93Z~PhdhDiQ6jIXo(V6NGboiIRJ$gLy1}j+`WVOp-;Pl|7Bug+$Bb<?z7a4LDea#x)WbJ0y$N#+x+McMHvmkh2_Y(hlK(sCWkp)~*D^n(21;28=kiM$r&g|=1Lm!36d95tMacf5eu;7Pwa2PB0b6t4pv;VQ5RJKJEG&;}XWUzJE-$ogr#Xoy8A+=p^X-@I=4U-}<UGAa#`{?TlaLx)#9mowGM^U1ImUF09eL<os=k(Go(Xcpf9tvxWk+6zm)`5%OZ01n0B~6;=Z$!EA0%3Vyg?`s@dzLZdjoFpG%2jY{xde1f<)X&z{aTz)*$p$o>Blon8CS@&8m>>388p;;G)Mfho5Ez9nw9$qY2gQ@_myo{q91@TOk4J_hodkUfbRWDPCz)5P4H2bSWl5rDE9;Ba)#8Z-;Ik*76H*ip%{xV#hAE{4hR5?(>$=axr2JUtZ<Lo8RiLnVq1lkHtIA;C7ulVFaU0BjfUvM{ZO6b6!JFBJo$vL$YMbW4NOm)k1(znw5&IjjB!tX(F>Z`{b;J(EUwi5a`#J>7tZg?SuYT~5t}6*u*om<24W5k-MAOF`yqky<sB$*puS@o2pyD<BdLSj9<_2IJo=y(@C%!$IsADD0bmQaD$ThNX11Ex8Q{gobp}D*?)J^4@0ISN$!qWT*aB9KA3gqu>-%KAvp<{KH$}0_nQSLCgSxwrw&|~}aLM9ii&B*IUz-{0jLhS>p|<h7b47Iq!R4Yd#0`s<(OafY@esrs*PdgAAeG9Ymn3)sDKkYNBw2+o64VkxSt8{<=i1Z_a{djzhI$%j|NlGJVM=1);*PC}>K3Rm)`thAr6GIK3f!be-y_gXx#aF!kZ$PLEFM)Bm*e$d<|huQ@acZYq2c;d?aZ239D_Ew0?Y1FFVY#>dSZ1|tU5f7Ih?JSq>SH}iyU}if$0j#LuQ>D8s`|PB{Y<1O$OG0;QUjlsv&V*qsw%|o467_T-f8|J5ilRBYO{QX@pq85$h0-A*BemWuuo9(nG5$7&-X>fkg#Q!i3#75#0C0W8l`9b5ZEez-Br1A7kM|NpoU4)_`b4LZQNGZ<*H=j3Y&Gs*nJ2L<2-45?8P%q7*!z2!}M}&wWS1m@X?8<|wmB#-8CJzSrYfC@Z;?nQ$Zy_#4Hxw##9ojX>X)d+SLO$RsS|I4423^HqrdKHi+4zX`_UT>LQ31bhEd#lHjx=v@C0>OeEC7$ipuviAunJ`fEdT=V?%jXsLy%z@MCY%1?I=X9S$uYj{4jAL)!UUj!<B??TbfHp;S#drS)SQ&I{@j;7*&|7|jG8`Q@Z`Hi8a0w2)*0n+;ND6*Jw}NR38*boTZIO6i(z+GT5AFm|1TnL~?Vg88f%Dw;<3la~oiF4V15Pd#PGpXjbeb0?N;1`be(hslF#s93X4Kw+?7*p^ZN19n(s?8$+Q5|R8VRq?o<DgGA*S&QCFe4`O<Qr$YhZV-wx<jGMSY&b1;OEK6%&~M%;^o@?O{?~9Jrga-wi)J`lG^fYY>{HrtlZ|jOa$)et?ZgLZ`%VLxKWGdd!A=lJtoCDcrdH+h6SYff>n>a<>A_97{~qsn180u!~~m)hY`J8z}c=(cl_pfEerY8LzUBg8}V6Xv+OCM7mB<xkO4(4PldfboPA|EP9B1dEE6%#zJ>{?8Ia7#<32r<wdjY813b>>=y`*NCJZ5|7kA+Ci#6%WZ(aq(nUwan*lMGQEefs)Jnf7(vg={g@S%}0*u%QEy2Xh$U(y)_*_`fQKCDlKjaC><1_9C0k;<(IUd&z2d^4iwj73BrU7!U!)#utI!FQ?jue!-hXbrf;k)7Cr-4T5O8(5{Q4qzwi)SQU3eQ*IZFedhJRAhDcKRo|R=n;!8m{JfWM2U-$~hwMDeYim>m92JY6U?^`6F<Z{cl9{LEcTOGJ8?ikM!mY2r;;|qDGqQczSD`B2p+UC2Y2LAEC<`P@9%6G^JsIBEf_`#6_SZ(b_BDY#@4SpJ;84ohk{PN6WGa2&AQ@GGV_ki2+#f5t_X&RoppUt_Jbl{CASw_4ZiwEUGKB(y?dNgZDZy5=~S!&)UWBcNOUL8p+YZR{RbNMr>Yi7zQ-8m5Fjm+$I0#t~9Y>XO$+dZ3lik#A}#eHJT*tn!9NmaWjOkR$GJ&e#qfX%AREhIs%;yQD@Q$axWsZ%XTma319VMCku!ll(kyRDQ`G}>o^3;gwJ9WQZk&(nMJv=`4l*J!IDhUW|aO)i<b#${3>dEMhoLjhb4!gF{-9xtVtc>$@wQp@^9gN#{(EVewct_lBkV3X9li<>>DM-4D!C2V!7x&qmk(?C{Bqb>SHDX&8BtR*^A8hOvhg<0+*xFbCklEQj$C*69d=~eMl;<5B3K_mn;mvh!U2(s~X8hv`G|Or1kaJ;63{wqhqWRLqmAN7yX1J#@5heCl9=b;EpyYeTt5TD=LOO9&6nel*XY~z2<~CRuYU~M7(S90TGFCBe5O=CRhuMvwyynz*A~Zmj+K8M$Qb4PDlFoqctWN^O*V=ej^yNudyylDi~DuZ_PdLHi-O!$QSeB3`b%CtF@m0@#;^5s+5$z@65cTJctIxA^4}owbY!bz*fFfd|<b@UeiV)x1E(|?UdK)J&dDZXpxXyOjiH|Oz{iIZ7l~=lGSxo*3Y6;3rf1KQt3V#Y_?E&xe`4NN&{+Ej5-rU-2t}YBg*$mnzF-~%0T*E7A%RJOVq<{MDSS4Tn#Z!#l;HTrzW9d>KD52L54K<EI=>_eB{G=Ai^OiSn)W{V(e5PjDnb?IL3%?v(y3{BE~_~#Z7dcp=pTNvRotv>L5{VW+m7e(cEbilpYR*2A7imzss}QXqAmn74rfCYqzfwp&@cH=u9pK0y?ynlg^~mQHG?`e5ogm0P^ZbQcQ&@m|EplN&RvUwxL41QiHS3ewqj*m)AjuF`k7Dm+}V<IZAg^CEpc<tnH)?r37A`c4sD5yv8(>yhsAKoxI8hRb;_-edQuV8#qmOq6)?N?sX*~xoA?~y4|9yd@wmpV}uvz1LBWPn+)EAG1Bk4dVr2Sgbz}KSJR-nfI);>PI>dfv#XdoAc*Fc^nA|VEWjpZkPsO6H#seXawiKG)rSC{GUQi9<AsYR7Qtv}9&7S++$L|<jfLJ6<h>*2{&@pN4+BApLVNj5PJ*IiDr`&B6w#6w*nHCuvoO@_mtJdUZ@Tzr;UzD?eJ(LGccAp<9wjCf4v5l%q1I3EPk+fAnKUY0Sz5)~j0r(=N7dN^lYMsD8ibI>&BD-hv~J~?o1!^+u$!lA9DyIk?$p=f1|IJKBbtZOU;sfVigNF*yZlR*Y)Mo;m02RoTqj|6*731opEB%x{Hj66LX{-i=qZygRr*6htdx&o(@v6&1PR@Dt)nCaYK8@Y_tOOnveFZU$`yW-9j!FxeAbYJ${ddL_lGj-Q9Q)&uuRRohl3&!2tbUA5|Fg@dkE-2O$vr3C`xyQp<Rx>?s3+MFKW6>$Hr}%$D1ybOvY?wxfgyXFM!N8oR-`Sccg#Fnf;;eO>gb-(STX7*k#fl9StJJdtzDk5Yxo^K^x`;Jha_WnFN1iRUhvk=Flm`;$)_dYr7h8Hphk;h#@ui3>}~hr%RaOgF?M8DRM_+B1zhXS}0zLJYXK=1d7_XyPG8sWw(R&p4v0-_#kx6=&|R((QExi%lfp7+cBO4iV_C+TiVT&4`y|1j@E^&p+Wp<EaBporX-DkipCC64%^s6DM)(9IA6xdem}a5;;5n}v{ns6<<>R<5Pj(_y$0&4bsKz8p{;uD?;#QdZcS->z%;PxbC}HVdj0MWqTgv&LIAusA<A@(ZF&V%*k!h*+%1=-=OrioFK+}c)tVXjc>#_H3(IjmFQ!_}wT-WMZpoF1B5{6vd$rW<hu47JvZ_h|2X~zJ-{&BZ!C(3`@JmbEECpJ3m-lJ!=fV1jm6y^3d?Gm~w8fQE34PMk;)Ro>tsmTXaD70(u8lWjzIJ*u$k|scbO>GRYv*rT|6xlJNc@l`XN3av@0Xf^F*pJD(|SemrTT3iOZZ%K!h3(U48>N2f@ffs`(0Br3xJrILImbF#^8Ei4ZVBZ@<LA3EBjUj)5B#5pO)f9gJtU{qyNU5<qksHQIu%@!iUe(npJMqa<%lZbOa06c^8tiD=^hzGuv*^W_2|re4ok@@AjktgmqHrV2n#8{=R62^Lo4lB}m28RMHGWM`lMm*N`NyZsht>--E&OWnm`t7flg5wHKaLP43HNziGi52cK=g3}g}k1grP4m{BHo<!VaMovmJH9SCqF65Ocd74N#Zv$4#Of|aD#?&?yf)d#i%Mt-dv_3KXISHD*A{S+W{dM!3`!DDH+#W~`8Pia>Obf3Horpv2*z&DBsbx(SDbD@3ecT;-Thttx(WU4ffBLq##p*Vap{2ik?fB%S9)GL61|B)iB?+=fO?Cod|l+op+m!Jc$l2U*88Dau~(lDmrlS;e@B`Gg4nx&}JUct>gK8+GMKPVEMCpRG?S)CQPGow=@zJ%s5Lu$H0cMw^jSe%}yqiLe6a7zMLw&~1z<VJ;^6{<xWQM~Eg3f>PJxVn`k;jICDvnarq?J^x;-@%)}p7K!5ay{0fqnM)UBmfnM8wSgvlbw~Lf*KGQuHMI~xEu$Yc&92a7&-U(;^|&6AQ<kKH6)x=)}>l>M?gD-Se|&VN|;PA>Hzor-Uo*`9S3qS&Q*;7akzG8$0@A1^I^D#(>V?~x0zND7zhmv4&B3h`lUFkG;k6A9L4y1s7-}DlF)gRSP3g}xrjaMVA3s}!;gh7rt<)>Kapyu-x-2NaK8ChR5*oHta=hHn1pfYt!7Os(w_vLZ`sP~9yns8>B(u;fdQ3MRIS!Pf&%C;mg<x_S*K4?jsb<n4AvUEzi!dL@$+yHk`l<$lLgr(w-dJBe1JN2l$51)-=Sfm#;m&nB**H7Q?hzUP^JFnvInmU49S26vZBs1CdED>v?Oj0EjVcA<Y49q^^6;l9Oocg*(FC*n@h@wpWZgXeycI@^%<97qkH^olH3X14$i1Yk3OB@iNB8)iTb$mX@v{B>QRwT&|_b7vxB;X1HT@H;Hmi7LF4?xy1-+gV>OEef<1lmj%;=D&FG@vpe;2QX~1>PO`N9~3(y3&Is~eq@X9h&F+=OMz@G~;%Or}fQeOih8+Qw|lETwSewgdF!So?$Lg5F&386#?iH+8UTI4Q9pStG7SlZ$`o0Av-mLq{rBJS3Vn$$r|<k&z{$z{2J?6^4u4sG<+wlQL!V>N=?smcYBwp9swbOWm2t-=j+$0Z@V07IOP`qT&U*11e8IJOQ}j-Es&bboX@Y&gx7b8e|;y@wx*p}GW@qDYSfXfrvk1jPAgCYjMsEd}!mOHLIz<mBg|QW}LvfkEW;TUAmkhQ*1X1NBj7Fhia}kgY(3X$#FMpaw{w)|hO<C7xijwx{R#1MKA^dsz(IGtU6auwXdS_0!r}^kG%IAo3cR^(|G^(D?N<@S=b-Le{8mw>e+q>%^W`S9RgyGP-dHk{ZVe{YyQ#yWDe`f)kMiwI~_7BzaQ+TC92JU&T2$GT3}#!4Q#1aK5TC0<L<|NrGD&VJw1czc7-7Yr`-)%`C_Vw1N)+L3=+Rxkg*g!adLIBw2Bkc>EvGVD-oI-9c$!@&3EPP9(1JKQ2LS{pae~>8q^k*9ydf8=D??6}Pi%E&xDQN}&}<5D?`)KMQxTJSVnM$uCz`yP<^*5v)SJ$TQ|az$@sq$7Ky$voF=>Kl*1H&+@VaVI}hPV(rZ%Yv0Qvt~#c!-nY4|4iAcY)>nymVNVf6uZRRlFVBV}DPs+=QfyZhCp`gQWkY7VFOzLGA(?F%`G-oFks45Oi*A*u@k36Ao^9x|9wi&=kRsM(zA|D>#HNQ%$Kk-)2DaUPvda?gQ|w7q&>aWz-FP)-&S<+V9`guJ)!vN7<9sqL2&?Au(Ns4%5C{bW?wYAFlp!T<mI+%S4r$QKLg3{YUgO_9O7S7zQ1o^LCTyD!bW}tbZY_2#5?NDtn-QxK#nvJ8jg#Mr!~jq2Ief*=9RDF%vgn84+Hm|vy}nwKj8PJv846Sac;(m{k;_}q%OZ<`FG$}G>qhwOiI8C3X0Fl*;dMXoqOm-N-tsq_y!mHmBvXCu0az0%(`+ygxjy79zt9xmP)C~7I%Sian+6Sml@2UWa-#?ZXN%SKddjf>Qe##HBxH4M^%GezGi(SXR5Ovdw=}t0h1FT<AH)njj`<5@on!2-x`=;J=0Ufj+ma`4T&QaLT;k)nv<iQ=d1@tT4qU|bv^sw;QNdu(V&L6xj|;V0KMg(XKo+cm7t!*S64rqnbe$H0%u0D)-ZlkabQzFH(4TX(yPQ<g8~sC281~GukIVX@lUUtRWF4U5^pX%#X0Sv?C?CcoM)TgSTmXi-3&prXB&vt!w0Y4hl<89sXo&Z>)-O(vppeJ87m}TmX=D;{M<jmRq6v;k&1)`qiOY_IGg+O&u#JuDQ=_b<mor93Lwb>;I5znjG05*daFs?ZjmWR%iH6Mh#p%Wpz$-1&#!Ha-BEm%2l|zdY-xO!?4-2xG9@|UI(jPX>J@3Sz=!&P^wnbKJ2=<a-if!f$X#i&#SnWewRjJx04rL(&au|yDdJOC<pOu7qynGoJ{dSM^5$uB&F;UGxpAtRkQ)MY6t?KL6q_C;l{q`5n#u(KxiB>E0Q|(QD4sL7dBdq?h&n+q;<EGJdD*D^w%cz&s!R|<a1r?S*b9uao&k6UjLc_VW^;SRBNP*`Ij+fHLPIqvIIK9GbuqlaNelE2B8AZWMKL0y9NBuMRB-^wiBu`^b&@LeQn%tm?Eb+cwnpBfZ#7yK0c;Si}I`m!ObHW*oiX|y=f;y9pbfT;2WVzm?@Or8o{ZdFG*5xE<d%Gr+c><qQRP05EmV$=S8P#w-c~&%grP)a!m~ibH;wvi-5GU2L-Mv(QzXh@mkUBnQjvhM{Rbk2}bmuoK<81~pdz!J_L4U{hP^8u+$qjwc)j*WyNi@!cF2?EqY=>k4af>&5)Zbweg*#-{wDgK$a1h>2WiJC3eY#O0!q8Zwp_ok|hw>G=xi#xKu`y;Mx}|qQ^Po_3(Y~wOpl8+IEO=?KUIU}-@CyWYqzMVZWiUrkwoexsGe&Bd%ra<$P1zb%CHl`-(c$UOv0MCEQ`V{=6^|@o5-BjaQAo${qlFG^S%SxU!buFl=dI}!f`i??+?8Kua(LbqUaiXiw8x)00p&sXO#Ca)<aQ6Jszlt`K*pq6?M&Uj@#x3@;SVBPbyIv8tc(8${LD&`Z;1>G<P}*qVE*t&QZkYDbvODw;okfoq?H#j*LStm>OhkaQke7+V(fYr-`T2A6cKTtWs3uIEKsI*gAruv_)@iOkzRBnu3lxN@Op*`r+Ous$Nmm1Ninr9;0B9D1vRA%MNZ!$@X`$H4QsoR%|_4K4i!Y(hevMI!3~*S17>-1CszESxRE=sbt-p<3kG<8!E9x`<1ymLWE*!`mZ(7{Wrj#uck#cag7b*pIvXu5{Hy8Zl7xEs{yfFe0wss<qyk8XDiq3h`Ll4<XmLZHv;{xx$cAzmY}!}DSC8M6F1NL@s@2g*$HSL{*E90JktPBoMJqe!A;on9>R493-fFhV*(sXxi5DI(``nDb;H8et+~F-bEHe;93bNl~n^}Tgz?4rAI0-i&7}LG(t`6a}t9^Vo1aBct`jdU1y}P1bJN+IsESShd;lw<a2&jQ~bY)=$oR7+UbdM+YB7Nn1yxX^$t8KF5@wUDO5s4F+Uq2SW89mSA?Qfz$`~L?MV8LB1&~kqi;3Qd0E41#kr6R@8G2C<l_>wZR8ozlHngbe<76T_vtH1OK-j6NP2Wfn*;{hI<nY=oo%wSMzKw28slJ|I2;xQR<CoVv|xe0d}NR|yCQX2+021#8_F9U&hp08FMDlONs9V-7!5=MXy<)++S8{;&simHh(?Z&iJjIXQop&PcYM2wELkCIrBg$2V2KN(qY%@~{M=84z5d;v9$=(l9DagdeJlkn&=YOc8{03l_$3s7tyoWYC&^vFrw(c~N>c9D6i6Pwn@HU%-Lkb$lO?-MCr&6MB(V#_PmHAvD56)eEBp%(PO#g|ektqPx0ZL^$HKs#N0Z7!AU`!52qdkN5mm}xf=r!^PkpAtI14&I`&8P)<stWmwM<p_dLQBk>|LSIxQ3=egqC#3$Z5B7wN*<xYCOCTq;O?L=w3t&o`veIK*VR*^JtwnDt*A1_P-^2koD<QZEu@bc#Ezz7w^cPnE4!jf{IIEAbQJIMt`>fK_&W@B74c8RAaahoq1<H&IP~C}y=}o@gs$-;roA{RsG)5!o^BPWMswHBakO<U8Msc{cxN2}G!dMjoa#09zzq{}-a}Wx6(9=X1lwaMLtTUX#jsdN%$<oEs^bzaOm6@zvzjG3q>6a*ab6jhHcWexAS;xgxGR16J6*NmPo0}_mOXp~MTN;kMZQQtJQvYLE(xyZ@)F_~k%6J9odN=^x%qDO{e~beRX}h^Va3ZVlc@YFSC?4eXm(Gjb_78bkOm{ojajh$%z5uMN8#kmZu{nu#HD9s{Y{(uNgE)TIEWL&fz_<wjrVAd<K<l_5r5Jm4La4jfNT=r)zF{i1??Sd0n`z>3Q~I%C#_6v?8O{r2swOW;)5-~EB#dHv#J&Q@aQvxp0Og4}@OBmeQh|~jNuNW?febHoc`?S8<4RVmYw8C8F>G$wK_{xZ?}Cy5Zx9xTl=^^d$X7no!n`c8+1A{-7RQK4k1T!%lsv|-C*-WSL#50T!Se;H^8tgaA5z70kx?<?$daA~xJtJKS98wmq8+3jZ%_ql*csbQro|KpDS8cHo9b*1oSfy42<Y!=1RF2q({EOn*t7%Rd6=wtNjQOz)4}hfEqjuXnVqe<tp+wicw{7iL=8yZKl$WntJ``u_wzMQ1K>UOkn(%lhjx|R276k<SfcHIQ$`B_>lVHQH{IG8Ly%dKmMD=jLV%19o&ZUcA732~{?PL^k{hcH2W+Di$%*)#Oo`9auMUK@KFdXce1e=x=uk&dB5&2wC-{$A{ajFSWR9Y@6A-!<ai#D}@qCpcwmyf+FDNO|1CCLzhqnp|xj2TPbrC02Js|P_E)60a3_L7cSf5)hl~M<JyUFf+Y;6!PIyBgd(`(~bLJJ)5xlK5|ytgarK{Eq~c7_V{4%0@@h=p@Bmp>g={shUGAZNnPw0uO?rd;Qj0}eszP*$?I9k$i$#7%SrC&o7qiDFFHSum=2gxJz(-gA?Rv{!=$cR9M68(1>N{&eZBUj(!h?q=W5zYXSxo%XT=f2^n}eZoEdfkHT@|7Bq+=MMH67WBUv|G*X2)FL!ncNWdVQ|X4WS9p&K^_{@@WwpI%n<FE>;G_d10(o5qB#l)DfMrtX<r=$~1L=h&fsBjq_o*Mc9^KEs`TkuJo}G<|^tCqXoSRIV(d|w4%qI5NK0fMtThl3PH{B(afPW$3BdGFL52qjoI|s)~QLe7;N!ps5#*A^1->THjPC}@QK;!Lwv@#B6UZ><rh2(r!Go~Vt=r{{9J+~lZ?t!|hVdQc)gHo#*){qCTecP*Hv<*VTLrWBpo^&eg+ytUPI*8I8J!{ynk(vnFDWZCnVj5&DOG%oNWsgHk2%dz#iHC0!6s_XdQ*CNggZ=Z%{lFLTR9Rg0UjP`{GIA^l3CO`)>O!V)`(n?2GN5GHPg|SO9!zd;ge5K;0jHBJ38HhiAH@GdzF4{tV=x910}(~dDbX%VQFyi71<+8S&8L2v-Vv+QT(^h-83IIpZejCN?&{SHzPov#LO6pk{U{o{>0nC^nD9#1K}q?H#vTzWglV&e;3}|)H&9d+=S{K{dynvOa1YUs)B*AtH8=;F=etiS1nArS350|yI)iwPhflTvWn=MwutYY+!Q4DL^=3beI3#2No~|_;Wij#PCFkXnr=6`CqW^rl(`G9jF<#NPqubKX<wrFG-^KTkPIT5BOxzgCEfEz7=h9p0d`-1*Vf=&&S2pY|WI)(|y`8}n#Og3lT4r7zi~VF9?<I+pErVqhFGIHoPC-$*hDd`A@~1MHM8gfh%E5<LJ17p5Ghs%G({0k!Z_8N0N!IGdZR_ZO!Zh@-&gu=(R8&AHhz8;jsYrfxeywQsX#$;JPp=nU0le`5%IHKI9bie4LJkw%FmwS1Susqhz<lqDh)BfPmsLTKfB~fenE{po5%y%YRF+FGVHh3C434m7`KBX*(%{wObThg%VQ8`!7O(LPT0rVCgw+y7c;s?7(1Z=6v1YnJ#+(jQZ5<-`7I$&L0JO^X!?^O<-&l9xgvMC)f@eh0J}itxGLnY&6<|diJ|mquwQXQAY$kkQk^l!R8j6TutKdPz9z@3Di>#;=162<cJ)bZW{II)88?tDFObCNSHx6S61r1oOR`=eaUZY!Ns?QW+7e1CIF2SRbRD6(uz<>aZ`CVjyv*1pqX7Ku=|4=5ih}6v_gpcYqSYpi2O2XkqFFz3`0{|dUTm%bvup0rmF|y-Pe24HVsm#*M&=)R_;bB`Bd889jhzE|KL0t<C_WlTE!V!l5EzMvo^u?Pw&3>i`QF83wLu#$e!<fu3Vd1<=<%#yP1?rqeEDPq;ksio~SU$+2;zHAw5E8ue00t<4YSQ)W&<8$b?b1D`EYWpl&h_haX@!p358tPwAP**Jj5`1V7KX^h6ScRWfh@a3*yjr4tG6<DHsK<jFyao6W(8_C&S=336bPappkOE>y><R(bNb%?mVF_yU2cjp|GPQT&ph{jYj7bbQs9~qQ3sB^;jbgE(ddq<1=|JsvQ5nKKI2O~B2@5WA=q7I!Vt7ppP4ti)Dj*MB;k4eiH}1^F2V){ru76)<M09#H$k0H`9!w`D^!Frz7U~+!K_Y%^1InW-t@c0pQ#7sVe((L52&d)GC^8I71<j&M|^xI&>>RjJYk#xX)MyhFgjgG;6v(oe!k;LD-PPUgv~Lhhc#lz72vcMV=hN$riQHvg^=!`H)aBP;3JId2t7;l>{Kr#b;LLp5suIelT8G13^Wod^b<I@3~&mZk$>?dh^E(X@g?OvNat!2@sM-W+Qn>KYvP3Tw4cQxM@-!z8yZphc%T9*h1)NB#K#|vrK2>|#hicy_>m`jRasOFiM1EGAyCBhEZl``St(=H+IxF32J>)GNQ`0=BQOafhlLV{&JSHA)t4<56Z4Qu>(@@xr1Z$rQ^Suqkl+^7urII!!NUqVB38|VGco$xg6;0Q6aTHxNF1h5JRw2|1~E8zK?3_bJ~$)EkI3aiTtkweT`)0vXi`l}j-tjZ91@$5aj@nv=W#>`O2)qO;Bfe<iedtWz|fd<%Ph#*)8s^t@|9CT&qmHHa8a$Hz87<R&sZeO{HbDiQQa%SQdh1OkZ3AgP%jb|4r>s(7o*0dSL@I2t72a<R>u;COn5Lvbfj8o!6`@{gafQ2XrD*@1aTN;oYg|aV#ku=zsdcK2`<7+Bk7v;l|x{JE@olC0*_(Vc}|7!=Vsi#C!t9v%<jvG$i!--oRJARQjI6rp@QI$_dH@`9+HUr*&Z2*CX^B(&NRwr8Un<f=)D{fmpdYx#|o29B9bCzl^ql&tUQgvKyMf`RyTqL{q6Lf2<LSuJdV+h{Z*^=Gq>2Tg@axvnAs3kB!RB95)_p9M=WRMo=C8|%O@grr(>#M2AN0#?)~VE$G9FRA>3;TLAW;b#i9>Y^PfQ|pO1q_%m{^3^p{}`xC|fIf_P(og)}ya2-lX`3zQidR>Y?kY3Ni;LpmH?k6ER`(1Q%ZGr*ZZq|#81J28h1qK?C8;l)Joo0Z`+0~Cm2uANx8EGp?0%rh5XTE{4aUr`9-Ek!iKFg0`;tD%a=#A8^`#=#JKAH9Ojg*wCwF~3YJA-+pQ=ACdOEaI3@w9px-Mi4XGwgx%|($A93F`a(S&o7)>i^@g#_ac$7Eg>sZ$UACTsHPyegx40$L&|_f{Kyg#o=Etd5DKz8Z-^|PkqCw*loVqe?5WJViz6(?@Kv66H3vR;5ZQ~!a;Rd&sNCUBM4<Q_2~-HWuO&n~jc+rRo>yf=Dw|BA!Lq~~J9f1oGZy0(gEM2Bpg3tfq@ydt=(JS`O-YD`;5q~m>qt;v<Ds02Dj~JPg&k3T;(X8^K|5B5co2zVHr@|vL^W{~dtnyME8jI|s9n$H1-+N1CL&YO5uC9ll_w-9_7GI-9C7}08Hw@5c5tR`FiFf5cF8TG-$=68n1oN)R2BJ)Fb@KUFG7$D6ZyP~)whJH14qqpR28P21v8E4NF|rMlliwT12sC-I0mZafeqs@r1epAO)v{nb#~c<bTrR;E{jyCq)d$r+yUdn0RR*PieYG+NP0>DG7t11h?Afh2o49v5NQ-FhH)6rU>wdkpa1}X00029p&RCca1<XvLz8nqdCi(iuzsNZJUw|B={vo(UdbWA2dr`R6Bz4Jy?}zBW!yYaXp>REF5NQsc?@#_>qq?BD5X2BKN=X`9}L%M3~ASEH?Mk#r=a8L4NJG7Lm?>BMk0nwaSf`WOHR(15&e^Cn1NmpsLP{{-mp{SC(xJlhUupz<CC}b#@C2<#mk85DwmOF{T^?Hb!T}#^`A>6cUfWcpE|ddzgYSr+C6McE@Fj5)FrditV#%l8|zRwJBAvVyaQAC+_{g~5&pvc>8|+uG%HDyobwM;w=m+ahIs?0{D^|kKqJl>5<GadN$9f27h)dkrh=xgg<{UCh8nZRCbB_Z6)&Y@gVh7j&^K0qxCzA{ZvmY;Dt%6o3k#pUL_Z6C|7L;YqKJ)M3;=&bniPhXIpj$r>`aF8qNVEEeJNx#vjfN%ovX3c-iL5^RuR&fftQpKe}2aj5d)kEKM?B>1w7ChK{0)Ewe7n-x`QR_9fn1qETEv^Z)5>54(b3RRv>~`>Nu_kMLq%KV;>M2dK4UfCjG53!z2Kx5uXsi$-7&v6io<Hex4F{8Wf#N4)K!A(+YA!>tr9|66cyT>b(Gg`NM%S;ssRC%Z8zA1a>z|l=iP*p8C-{kIx*spaodW6OTSASDgAbPovHLy&wUp1{i=CcDe9}U@4AeQ^gyqvCM|R@{oQ~3$ZYD#{h(sW(WhZ4m*P;tdM3!T9895SS-iugBRS8lz8zH-|q^B=mPCJfbK)|^LT0o8fBs?`TkIaiAG&`(HGpJSJRZS<9A-!)-zO?!m$)jbpQ#JT2ptwB;oN(<|0fV*Ca8QtiVc1r9l#Hx|Kg4X4f0~15dn+H|`LM%*?IHe~_^gL9Q2gr<i0IT1fg5K?SPr$KOk#;+eROle@Bm<ADd$1j8p~a#ocx-OS?kfipNPY$<6<05$kTc3=dcCqan1)vE(v4eZsv8`jOM012#%eJ&Nxzs-Qh;|0JZm<QmBFlt1?O;AD)c6XReGI~}qWpZN3APu1)8quL2DIq4CT+t!kpiZ^#ePQPB4R<VjTJ>zn2UN}_^dI@nWtQ~*)@5HJ(#AT5de}~XA8EDTmg-^sdcURQy(^>#PY7cddXXEo3<XH8_jyHfdfMu)dC3~G?^h`o0=LLcl64%_rj#+pM%AY8RlFEAmq)<_CAzR9$SQC$Hu<Fffgp7nMuJEq0a7<Z(s3YYR0)83nr8Lpj-6mgky>G>Q`L_^J-gaIaNs-wJy@DFQLu!e43vetwJjDJqe-M8elKNp6a-<P5WtH<4NaVS*Fvn(;$ygzg82M{Z>|3a3ml9srLe~jeM1M}Gmwgb^zUyp<ov}(_B0AzOIxqiLcl4<#rzXO4_(Ime+?c^ZZvye^`9_VQNlQ=Z!+(Qb8SDL$0E#%P)2d-d@Ouf7I^~VVI;5@oqMa~-@dJ&Kk9wF>KDrB_n;8sVnFwVQ?~gz^0`Fags9P6tt(%0SfKW`frEb3Zt#J2uWAY0eHWO%!_}J&T~vf--T|g?Kaq1jAcdHhDz2cxgbKW1G>6MC9+n*vYT+REHHfYrWauHK9u)6MydG)JT`<i=G!$aXH*4|C&0H^;2VALbI#@{6rR;8lsP<EQI4|mJhUQ)4MF_D%%90PMpFSHxq<CFZY(gObp9osdY`t8rpG8yY=VkXW!r^~RuiOA+GZ8-fk>ZZJxBRo8i1*+E@ztZ825(s3#t4WkDpK|NMTKp0Dgz`ej;aznJ>iV)RYB|`fC@z>G*+7;Y!KZTUF}oNL0(@Gl%gqIn}*~7YyZBF`kq!+BN+oIU3KenzfUCOqZtPg_KNlY0O|)#|LAhs<Tt%;xvw?Y=PIuY85rk+B%ZP!f>_VWtsEkY_pI6dDDmiBa8?CvJrEOCfdm9vIT}<D)u~9~YT(UYOK+VUpPi$BxbVE`2oog11HZcW-AJiaHIQVwOEUg$!D6kv!<C<7dNVfeO&Uq+wyUcPzBCuz@Yen}s?NfoY?0<JW)T~)m8-52ND_#cd2z#fNLvTO>vUQ^u0d1o_dFQJ#w5b`lm<8YF>q!X)K6c{f;l@7iI~&;IR>CJwt=PL54g^>5&D(Ib6h(k+Sk{}29-3Ifcuw^=+!Zmm&WiKnLDx3$gz!&NpnlzW}^!bx(vBU?x8<6Q2-XQeGPNzSk4kgk6P+ynQ!4LLpxwg;fj69w`U9PX!pplf6TRhz2#LX(4*$wuBj0H&Ab{>))#XJRW%;VOoXM8-BI6~oX(m$JVhefXbIJdq%rm=K$Rz^8vvX5zZqcLNFG8!=KFQAA>nq>VclbI77i<>%1ehdNv%WQ)d<)IUU<IR%OFxCJQ_eht+Tq<8+hcQg}Cp04{_p!g;NRe7h6$k3k_HHZhO++Jj&bwVUCi&9Wc&z-;BKuL;X*U*5kqm;h+6b-a%tIdv51H6@Pv<n)>H+M5OXDMhlV6#XN$_fy;Rw*-~~P#HF$T!;NUIUr)WCBleG_gmju|x>yc=mGp-m>C9^~md~Sh?l)5Tl(vUGf8bqC8HuDOEYaHMc0w|5Y+Gg+`M?TC571^Ckom3=@St$k&!etp#5J5aty<jjaHUH`gZq;Js4-AGt+jbAqm~R-PyjRn9d^_ZNLTaKv#@Q%Uv+PA<c(mHl8^{R;Nbi7fgxT<Uud)D>Ee^(dMDITbZZ8P<{|y;97TSt^Y5gUhm@^ysr(f)uQbVWTvTrYK|gS|tFaUa_K&P;=FE|Ol0?v=*_5er<)g3_3bD~MxqO!9Rpm9#33zfCVX@WO4tG+~9DpuCcy~t7nS$`!9V>h%{dwp&-*@Bu7+~qeKRR~@7f*cY*P!8I7G4(Sj@|nxRx|9QS*EQoenbfmk(n4^_-@+weHZszB4zN7WO5JuD=?AEhspt5^uZ{XXXW^}7So=jo6MiuqM%?9hTX6SX)btY%|}D}HUSEyw40|hW5kyFoN)jbD;h*WdDH3wrj;h_>ITV$MSXxQmJEV%`?wqbZ?CORN*-?)5fD7>kLU|DR}LL$7Zb6DhEW(x&JB`L-J|!L+8w0;Z`j}s$pS7Ff&K@@D)Av6iD?nl$DG35H|M_tEKd~>V}XTk2J7VbCHXb=ubn0RfdJ^+>R**(%{5t>lBb2mA7WB2UIZ$1QNcuzaKr~N7(ozV5L*zz`GVu6?n6*+;nbXl=h<oy5KJ4~p6@XN$dceT2R93f)==wp2SOD#yZ``8Yz3e9Ban;e9g+vNHqCT#>;5_c)m2ER;jlxGcNIdOzv_8q0yKI7C@nl#pjiy`CtBsl11KFbzyfZqtx71!yF(i&j~LLlw3!YBrm3g{1RevZb0;IZN{W~&H}!0VkZQz(&m}TO#Fb*cNK1E>fPPw_bgbC#umUa}i4vC_MP%B#s~@$${WVxf?4??x8GQzLjiyX>5e~)DSUMu~S_rJ@0%DNZVQMx<^(pjd&@>Ou<UGx4->X)3b_MtnN1<mxvZVMO3$jd1%t2H*+*rB+Uxa^~ZzY{BiDG{(OGa$JijfZj)d#!$aSzemY>92yoU;3n|5=jh%kFNj`I4@KS>XZ2Ll*EZjdt82Xp(=3mF;J3wZW3+I?)>&E&Mv83$?Qz_6aN$1~FO<h9be$7l%;uA|loNPJSVR(7+u-z_(frM*(i>YKsAB*e<$Q#O1^-+I1(Kb}dK3eQnK)u(CQCydH(nGYxQ9ctGd_gMbTbjbe1W7myCX{*)Vs8NdZDpd=j}Pzb-w8aPxcFhUqd*d#tVcWgyV>6N;qmS_nTqVttAd{`OPIWp4^OBuJl&?S1vH%Df@gGcx?4g5(FzH#xs${1^odRVZC%j9ix*_F<D!1OW>!t|dHB8?_Q@nI-^X<FrbJEG-HaEouH2+)oDckGf7pZuE#^9XPk?b7^cbUF16H2xGbj--&UVR)8B8U~)h?M$~|pJ*4YL}x^Z7Cs%Fsuq=m=u_&VfHgm$v{|Bv{@<g7*y(k<SnsMvt}E-Vx&uCj$45ODly72mGhhq;oWPVcOw<NkJ)z$Kc>)Z84$zY+7cBiDGkEa=LdriB&V_C+$=nv&8$g@9h%XRPBqNRoz$TD1ik3?gLL3lc|B*MS<Y<hB699<rXBIyyyId(8Q~E6AWk)45K+RcuNYOD9H^53p;_~t<4w<zC)8m0~ytL%TN}9vXe+)JJM^JhLaO;|eJnAl5QsD8E$@>LQjiUW3P29P_)$Gz$cy&~y*iiGWOy3c#fwV^wbZqXs@Yw3ztlB)|YUB*#q3vE2w4RR+;<A`<IV*W`tOWc&yWDUuNjIiRdlpbQIC*5+m}jZd0tS^fBN6@h7qtW-Q;OsTG4Uc{J<_Bef3n0*U@dCN<U0<^2=S-{A@Cvn^q2cDMe%Nsk1V5SiPwMS5r5?Xr7;@6Jl(@;G#5%p#+8X6FEmr0ZSOAI^tTub>&gK<rchAp%cGE&B`ye!5w81RcB*9?BCwDS{7TpGA7zvXy;5rdCK&4HL*o;52lr<(izysiPxn1=TK)Rj2{PZ@d)?Np*5Br_D=Yq7l{w*W0->9gxg8aNgq<w^Wp}{7u@R=Z5jdsZ<SnYdvH9S6NBI5*o3ak5Z%VT*toc7wxF@?Q+Y9gRb~P`+qsVKxuf%Kv3K354R;>ZI$R1$jzKGm;*&9Zf1Tx(nKK*AWPy(UFUmRbfIdg;Naq*(|z{TXHy;0NkWVE{Vn4j*2iU`=qXXu#p?>Txc&=@vCFz|5EtxN!Vq!?R!sH82SZk!4eX0~X%o%Uu>)rAg#i%rYAJ0wV-U}#O^K%J$1K2cN)z;TlTT{LPN_hox@5gLf9SYVxx7i#9tATtL0*NXxzIi<x)hB{Tt@jM^cQD0$xyE&AM>0;}hk=tbGOL#{EvV9H>;1_>KCmtherQ^Ih+rJ9RlI_00xi$fKO8^-EH1m>$aQ_hJ)+s}hm0KsvdL$r4xWgwi;v3o_`k_q98ChbMg~N7^GHtk}7cj>%fug^^bD_ZiYQD|1wKN1r{(5bWjv)>@&FJ#;48{#{9PM~_jyDrs_DY7s0A}B@&byH*eD0mn%mS+f_2qvnwMo-V(<{%wW@`5|NsB>}gxvh6_Vf%qg(bYhzT1;7y~wDE{w)c~5n3;wO5R9JYI08$KLoXFwq?T+E^wQi5-3Y61}ag$+Vhz}EXOz--r_9?iFS|Y8B|bfCjQm%NxQ)PYAED67Vh7m6o4$Y=V9MPQdg@kfXNZ->sdYv6E3!~8UC%tRT{U*Wj{5Z7W8p<KPxLpp;+x!aF`4ou4h(KP5X^Q&|aSLGO`z>n;^n`s#K1+Tki-2JnlFV@KGM|+g;w`Rc<^g2R@qOL3**_G=)rO5nfJ;3f2bAE7N#f%T;3Fd4V7^gGmhr!>Oc(Mw?qlh4g?-0CrKi4P8_uigJtDeJghA+12{>JHxa7w7B%esxxyY@`0}n*B}qrY0IIz;81Ns%I{@g#d-F5a!KxZz*{B9x18()u&XRo4uneEyb4%$t$HkkTq4RyEMjgWYWXS)zj%YI8Ij_mG?4+I4hGI&ft>>gRmWkeqZ!erbZVCf)d%TIx$dr&EG^_fXBK3?ISfC%oN20W4c2QgG5>6si;0OAekJbUFpPf#(to)%m}+pc3V*)1A7*rUq%UBR`?sHn^{QlW#;)oJ{#wIMh#MbH4*3F^kY?Pn^@UE{?q*zjFN)8J)8+Sg3;%GbFnhr$-_a*Cgsou}ne0tNo9E(5#wH{Rm_JHl^Wd_m_OQlSs8hKC-^awtxO06?@%}4iJWA?S0C{FL<#wC$AN2`k!}t<V64lIrTZcqyqFV1<dt|B^OU;H@{}H?A<6SeS49KF-FIE{pl4<j7vR8~#E*nP0p*WX37Hkn5QHX4DD9xRQ5YEe*4QQG$%n`Q$I)5&WBNrlZ=2*Wm{IW@f9hFrCv2nmy_S{PEl35uRKV;=HM-hT~Tv}c_xib-@C!tUMq`jZGFcG(@-Ra9L@b5m=xUY0|IokwxQW}@cz_6od4}hH%p#ni45BT>};Rr!xJo?9UpehSHFvQM!v3~kwPfI<5r&gh{_7PHJaxFoPq$1PE|EQ}~?SPH%nOYK_3?o^81>1=Jt0To?c>m?@gB8A24%OG1(gxKl6zwC>f(=`zH*lQdk~aO>T-k%V(sWYLkE*X%#m}ni$V&wRI1Q0<H-epLCgTiV;W0#Wa(hPdda2}ByTHE-RJKlY&9T@~xC<TbFYn8%EV8AjO{bh0!IUJHMHI>Hwq5H8wwIboq>y%311o3HfNd8*eFgizR9(fbmWn)j?<Ns^wz7s^R^>4aSdg{yPzMKf*{h=t9&UM*a4K8ZE|gg|fXcTxD$g1&xuuSNk5BkiP=w^R9`8`#xV7SmyCQ(MAmpAA@pl5X;Aq{5#-)Pf`92i*p|-RqgDecWGvvnOr&~R@wxGf~#^f#Ck*BCYHS5ill=2TG@J=u(tx7p05T0aI1Q1py8^=y{he2XZ58PS^RRhYqeyX8Lb}=Ka>FBMwKV3<PX~MVKqRqvE)_rn?rd1~_)t>>QU`juxA>Q-RLqqbQ6&TqDn!goc!Awn55!Uf`@?1b=%ydj2%jjAwMUASUJLH2#QKcsc$h1ueOrs}BcV8l6q=QRI5NivmB(dLVCu{R@Ac4C(p@D8<WRVa<r6M193xfw57yVs*i3*3GJz|J1%?E519i+Nq9%{Al;f*2Zm2T$_8*M(%!Or|zVqZdG&V&aqpq=vWw};8(_ia0FIzFo&NBS!6D1}rZm2Us4M`fgk=))LM0hTNecD5v~V0P0(?6h4+jQ_MJ^Uuzp?R<E2#k12pRoKNh5%|?I16tSmfd+h*#vQ;QHiuSCTfbc;OD1R|kpq@##2TmkX_2*^r#vzwwMw^QUOi4MV5PPr$;aWsthLm;f#2dLL34pTE$*_2K$`Zm?kjGPd%M|(jHpRpd{}9t$BcKOqQr&IJxjx_#)qP4ZC;LmU&FYc*a-1vyPclC>kw%HH<f3&ympDrO_2;a?B#=`)v@GOYYOPk!KjU!vt*oNLm0}ml2HR(_BuK$gGOTk;a|O4b0EJ$FYf3H=gpHg;wPR3Z*WETb>h9u@XXHC9|moi*aX6{vJk&LToU+BYB`)@nVeGlWq<Hr2Ywu_0&bE|xhj#Q?TOj9g7MhoN9jU$^GB99zND`xJM&+V6zoG_w=;XPfaxyls;r)fT4?CZUgaZDhrs)4B6g(!HQjghXVO4sBKgRzXSE0?7&!ZDSZ0`77GD6iLGjEMRqGaTT0yTM%Odp})E6Pql>_}+5BE?5$J-Av^c|^Yu%NlT{((DT(VBH%^GM@pJl=Z!qZg1W0rmd7oAzzh5xXP&)^x!US)Vt^T742EykDMj`xQ8tN()%ppC||DRe%Xp<`6zU#XeedNm=14#cj$ZXxrlQL88vTH*Nhg>%J-~sy@<CTgB|#!h*Hf0pAw1XIlu;ki;Fbww6JO3&v<S>fRl~dVrU^y(eF_sbcll4DOQok(^Zkl4jVGGh2K9`kdSCkEV=dO?)w3t`t!Yvu~KyeqUsb$Y%V;{LxvWTiP@_ym(hp;S?D?AS}n7`(E1*!(tAKALlG|=ULCBq;qyTZMLG~Q?56dV3t3oopo*Uy7+d!C-i}yB-h_eEsFB_*#Y%DOaZ=g8=ovgAsDSeZYw^3plZ71Vr+%WxvLOCj56Eqg9~!#jpm78@(QeAK~>vf`Cec!TifkW_z1OgRE%s<u&2RAu?|Yu@+tyC^6I|whSRY;6=}_r67T_(1p%6Us1qr`l2O{DY6uU$rli1bZ7YVTn<}k{xCRi}-Mu*(4gAL793TjSU>StF`~Xz}JOL<S-EuM+4GD#cw3waOn)TJ{>&hQ>_t<;IH)@|D7GK`DIFGew+^OAm%QQ=DzRuMyJSMN<Z7P}s)eN~&bu(FSjW2C%yS8O!D_f!=U;DY6Ysji;`Q$}q*0USme_MLo{}N5^vpXw2R4i89#a=8%E#u{vbycdCW0)j;cxSEsrrJCAbyl{<yDn<wb?GK5+G5(d5E<`s>+F|?;m*~@)H3E~Gu6&+WW38$=6so^o!Vcx$(OgXui*>dhrN4+X!h&;_Fn1LTA#hDn2VQ%r)J!mx<}qhL_@>u%DdsNB}&kiPZ6_q`|eQHTKN?9y781xt!r;scOBj8a3yc0Hq}at8S5GFtZ-y$aDzD$3Nss0P=`!}+F_ew=~2=l!&s|}f1O#9UPVUPy(}ZCA|6%f+Ns^+SZpB2B0vR;2!wUBTT)9mjZrJ3!ILnMj95ZaRs}P{PxU;HqJ5%6l0Y0Gc;_+0kB!7cf}qSL;|cLxP(RM)@?0n;Qc9HxtUGu|%a+DgYnx|>*mY%w_v=+i07&%mZ0V{)zcXPwW+o+*us|77CIg2>%AgIC4OT%O6tn>uO*~Y_Qx1A7IuyhY^gA1c@<Pygr6qkM%RA>-1(PtOnPU_bsibsS921mR36Wwf8cc-qfuY#s!eVuyH~{mZVM3`+#;}yXa6URrnCsq|G!yF8FdayV!hnO0j*5<sjt&h=mN1A?12jpZ6rTx_yj8A6{(}e<PQ-`?hKvgs4hmpvEMw@5y`UI*!GUQfS;!^nG9m#J{J$J37s>Y5yYq11kTy1whSFg{rb%@ajx~hVG0FrbB7`U*W`F%@`s8a;YicUBvD8!iR3eJr5=#*Wg)48*Li}l3S&A#)I3Ma=?-djsGDpvY$@(>}8FmDQrp|=;tg5|zGGK7milo(_V+f)W&w99sse4X(s@6ZH^pKh_&u*_CJ{FX9rhowi1q?W#fFZ$WGT?cxqUZ>yp5S#JRG3O3X^@Xc1|3NdN|c1r_oq|nXNjg}4RAZRDqB^5#fr%koQN1QfM7tVkW%4Qc0#0M*;M4h^YwLvs=Cf8M;4+Wo8^`~v=D8paDP4?*Vc}(ZSJ?s+SD|YmS!rfr$Tx^!b>9w)Az9;aJgJAlT1R+-dK1bo~1l6NtJ^+J`fZ*1%o6evA~g6LGub4%Y+7$2a_b6j1LRnd=S|@A1;C%jY@_roRjf92c9Q^b0AJeg$L-tTr_6XhPUYBc4I`;%+#D1vn%DFSZh!33@>%{hit~2?`N~U>v~Pk@7zm0t*s*`tD=@!p1SDFKPlep=!;)utY4}I&GM`fOe|1fmP)VrA79^4^0O=_@3-Vdo0%Yw++%6Iwk##uwY_$44kmP-|FYwHucfxtU03n0S}M18A|u*^x{ciIm%2`??&TR<(+G&+-d*1zNRUV}zg$&Z*~%0TE|SHO*PIcIJ9ykRl$t@C4a#IR981W64Q1naY>+vY;do4>vlNfV<AUPR_z-PUEd2(&Sp-jLA~Z}fOT@?>Cf%f+>ep5LA!JEtw#nFlNNhkHRC^AH9>XF+xdf<y5MFNMcxluk8y2(?i&d<&v#fVnKmc=+02mgH$^&A7Jj_xU%wp{Uc30JY!dTGqrN$ESoBTdtu*ax>ZX+l+Q|4}Yqb>e9vjD8MF1vnT0REU4Xhn#*ENOtT&N3c(e?1DbfkEsjg}I1;g&lZ~pV;zBEXFSmMO*B775OX`HfNI`ta63cr|wl(ev1O@*S^YB56;XHS`A*KrhOOUY$Ymf8EIS}gosBD+x&AtXTJq#`(R(s@I@W7uZd<9qeW4LTOoG3k@)x}qyY~<(k5InArVEFFBYXHgpOyJNUj`2=nIB|3lS=eA>9b6usg_UXD4G1f(;&@gfcK($r`ah%4h?790s$e%>X0>D}5}!v8^8t#+WdZ%`aiXhEeGKUJME=DsffBca3mQnD5ZDh@B|WDN+1v8EK@I)G26EKf=fZe2imb{juscLZZ|Bsw|1{lHJTUISGNgd;GvC+ty9aTiDlAg9JA7{8s~42NxtBfuiPuuMm%=Oxg-;Qx{Nk`>~TK4Sf=KWWX4lP8h?urjhCFNk$zNHX*=5a{z~~sPLx$^~L|B$xH=p+-lPmahyHy0_UzWC8A|$zw+78M1=*Gui(9nMwl`h*P*s%p75$@E4x(C>p~2OS%77SG$s9gc)y_`X%N<^(p>QVATQZMPlV3Y2eHOLVp+#T=(@jJ5ihNzBS0N~zd&-BQLAj&72(9oGW*oy<?o(9_AQG&I8`H9_S**n<JXu?hE%ZbUO1MhWs4j_d~hU_=Zd5J{1NKdHP9DEa@vhiUR^sR&da@4dEOwRJP{{tiAXQq#Unx8Cr)%B7xJK{JsUBZni;4$#I0K0L7?K8CuC#3h<3Bm{Sz1%azS%NB;*Snu?!_{T8uFI#f9{g7P8Xdax_cF6MDPC7TAr7Zl|S;ak;2M{l&r%88hYFg)v|hAR%0!z{(XLB_nOLLChn~w~iN(cy4n85nn221TQGGs;&!#Kvxqjp_xvo%={;ir)`UMW15uWcih#^P15)e{2;R>yVh}+z@dWDI<iNWrm`o-TdkAG6o0cc>HO^G@+n=_&l=lXkB}Y#;s<fAQ@2tJekZh?^hB(NP1cl6O7^cnQ!%jzzj&7w?XvavisO!u#fJVvc}sFtoMo01le>|&=!OnynbTC1ei-PJapl@Vp3X-4+yg1215!3#VnS~S3z#HO7vF%#-cAiwBd!F6JVpk{i-GF;ykQJ_LmVOFXc4#B;tMiF5n&|`(+59bCrpx#C~M#o<0gRA6he|E;)y;NXQLb=sGRyMEp^g)l1qnc!cd?rZHu+2F)liUW*4e}oZK3dOMm1!+oY44vSDrf(i$=ab7mb(_UmXXRR+fI?B3P|x3Icbi5p1j+1Xr(RH2`nOc7Q1zRwo1|ES@zmqzK`mA#;HT&8PH&i=iw2?F__MW|%L%D_AD+5oL(p#Wqgpd@86YPit17ao5nW9lss)g*gek27OysJ(tEWvWZ#K^p$%fUXhrP|B(a{bjXQa;b-j-`NR!guwA+34%1!&FAZcOpGwV*;bq@nb$MdWsarKv-^@Vyp?er2=qR5{LY0RJTI?P$uTt-&=isd?Jw%t8uCZq$kYuaneTt#%2z@Z9KD*71upy0?H~m+lpS8-;^!Xa19DV>e4aTOYwQ&42w5XEoclP&P_20eF4N6+H_4+wwgElN=?kyDXUbLLDpe4g=oJ|vTz=u8C@3ezlMBSY(Ze_8R_)homF9K2$;1fN_JdNXk}|_oR?PBYa2Ph85IxlI!(xthJj1kuaaNr=++^PvBM>QY$RHHqb9CvJ9gX8uvRg&+Na>RjsCDgp#PWzSqqULnyEq-vH8KGkch8DRq9ECkrD_ELQYX$12nl|Y3{tb2odbcFtD4j_P60YVDJ-|*db(E@U1;&L5y{-2T?~WTuflM{4tIyz>v$2Gumd<ML!!XXLV*nm*MY6*7AE-h42w|OW(E%kQp2k)bO=aq`cQM}bAZ`}G13|3Ao5AC583?+#Q<-7!sWSqcvuX!Hto8Ah#FReK*`7KNdInbB3cLC|0o1zk(hgJz5qzotA`_TB1dU~F~G@juHt6!FueVa>D!f5Fv%iAsCIi;qSHh?_d>~BMY(e_;tsi-7@omubMjW&2%5pLq1>Ir9aX#5Cf6x=Z7gAh9t?bGTaNF!7iHMB1B=W?1sFRYTI;O=1E$OfNad}_<&3h&h`fl?Z-rR1G>|n+j>g3TQXydT9L+lF{^a!f>B9!mNdUbqC0oc2*n^Tz-^Xe&WrP~dkU2|LK@uzJu78J9)96+Zz=)BRDh>rOcd67c5$oATkn7raq=h4BUNp_n2&fY=-~zGxBpE)XX;W4d@n8MD$=lO=31@!^&6ArebD|&&87P~%F4#FR_yTg5TgTullGMWd=?q8zsU=_qCg${<sAH#<2R=u^?|1g`_%)ll>40}*Iy8ZL;X#R%g^jWZ{rMWNsfNl6nZaNtiX(fHq5s_9$m7)y+PKfqTgl2$^TxWd3%!wanz>Lw1DkZO78^$~Vq6Fk!qH&xb-eTv&Bz9ARne{UgGdk?(@p>GgM#cH%RfzK`mifJu<h!f;G`cb^N$A3bla@&l{Cs*9rLWj0NZYhLo>^&ft={W*S|`*;iapCX**yx?07>L*eN-=JU14Kn?F*jz6d#9OT{TtS<4>7wASrx1!UHdJs;!jWR8yq-jZJg<zdky^eBP40crv08eB%JtUH~+c?fo5wm*MQ4N*K+!}QuzbugcS9a<kO(t`wEF6^1?$Gh;39;$L0;7_~7Tn9Y``hYLb-2=O^MI=qT3t%X<>n$+c=#-v}%!Gdh#G_~3cn=0nlT^DD_Y`n9prAh>(xkTlH2l+%FvbODHpWZK{y0GMoxihbO6Bgh8h43q1P?x<$Q2YNmRR5f6BZ12B<f0dc?=R&-YzQf#C$%F#2c)3jJsilo4{Tc6}8eOR=&5?AHCp9x8v*l7`Nx$!1;akNWq4!loo8{)DO4vh`$Z#G`qD~xL^tXWTj*@<|{Dv8gfUkzjg6`=--FXo=p6D72O&V@ND$ZFSE~(U4ox^Sw8Hjm<L(C{jdC{X|!~kG!V@GfbZ~ylE-(&_m|knF$i>0iCC{}gS*4~M1HK!+Ff&TFjnFqGT}5+*sAIvaj(z--Yi2gKy3#o<aRa|2zRz3U~w`+5tYJK?X736X^)o4u|?jx$qZurLZ1!$c&VUieT0OPXtXD;K7TD0Vuk(DiCga&hHFN&G*BcW@aL>sM7P}%PqDz~AeuT2*h1?FeMw~FLTq#Cnz!n-AjtBvg-;&{qvJdW!%|Q~LH<2bk@|*Utq{53u`X_Us0IM<8miTxP1zRprde3|Zd@wjF%~ChC{xhB=Ea&)Mdlq4AMcrBLv=*W(o}eacQpORu=bVl$DmA?GYD`}_kq%Ri~3?a=T}!eP_DE7pJ13ZIGsPAw8duZ)V>wza6<`iF8-$<kq7O>G*_QO6GNjjLs2Owa!e2)5tycGwa*&6iZz%g(Jn9o`7kR<us^9j5=3>0QrmqTU7b_-a0kv3%o#LGq|({Jh`^LX@-J$v4L{{ydPrwk=x2OgWKAv5u6b9=l>OrLd}5qs;F3tmKSStQ6cdHr?8gTtXGzraiPDBPc^qdSQ*ST)>q9$<F=FWzLK$e!&GQMtuUU3^s0O{N6X-yg5OZz&?7TBE{S8&dx+cOI=y0)6hDK>bxGz(=Iuc8~fWZJ`UYTSU4jf2+@#L#yP}Wz@K(4|_t-`zqYYKD<G<SVWxQ9Po_op`O<h~17ACyLK1h>YOai(TD(;)|-f5QN;$+{7XJZ^AmW?i0|Qhn0ZQzPv=GbPDtJM7{-sUc+6G1)Tu_+vtzJFlkPk7p`ED`|C)JYQm1WD{<@b&_d>E~O&<x~TyWVM^pf7%xqdBi_Sw%k|Rr8cLBKxHh45n@#D(7ad}_h6G3H#(C4rI4~TYvr3r#`hrAJBP#~|NITW3F3~Ai#apG^TLhK$b)E-C&!Dtgf3)SfEbwItSW#_!#TJCn$tfAmL!WB^Ai?$M+*}R`hNAd|sg&+k*(Q>xECABqqr#Vc2bPlon?cnUM28qjy&n_KyyaOL=M=p%bPWRIC<n;C`yZ*!ZDsEx_ATw9pAnz}&l0}8h)>D2db)VFVIKLcPZ`)E0EZzu1w9Q75-G*$4w(Ef(G=gPchh(AK_NqNV_YV~p{RZbWhumn`;DFJfZoWMp>z^5>}TwCm+MSv9rhf!t{ERlR}KzdG3c<>L~R_#C?q7vKg_1*CO_!VdpEqO{6th;?8tNsiLX;aWv49g7%UtiUoE*(7_5=kWu0;Zl|<lmfI1yjT>=4KZA7tyYx>!Q(<(vHlCgspp1JP1B7Iw^+8|)LVmw|{5sG&*OtSYF6dkcTGFB=)=p*8YSy5|)lD(o}x3hwpL8Q-_#M?-4yZIU5I_WxkF2yhH=YMypY-ZFO5196156r!ZIpB-&XcUu~=X#%0*+D|_jP`!h<5C+q>s3=ux)KJ0P@@X}J*>P{&U{Zl(tRE)LH`u&42*c^O1!+t6-gZ<&>Hg5AWApr?B4oAJVZMP9*W_wQG&X8+&pp}Rx#Z2e*ujTrSlCnJCjP)=aDZ1C-l!i0lJdSXArq#JS|Y#e-7G%!2&;197D`RUj^jvIr3#{LoiEa?nVU}?53XTtu17Fkjr$J0Rualy1Mb+PcI@j@oSNUOUohIiF+9WX{eeYo(FCh54{gt?^nggGMKar7Hzr8Eu6yOl1YDp=_^H1!Ev{GSOf#osB21Gve`2gF#~+IO_A7u2s3%MK-e2LBg(56N}Dru)BEEqYI!PyLbF5Aw*LPMfYI4q2y*d0YfTYe@;ooydTS}m$%X%-!q~v+B@>7-K*2bv8;)HO;J?}2@0ZXLc|D(*s$IM=#+Gj0nm3QdW+kuRI^evW=~=rV=-xrnkGh&idw?f?B4{x~pjmx7yqmh;ZTTd}>B)&b&+x6rVq5n#Hm_TY;6YVfc*G|f0*l0i)v4Kbm_zU+wUT7j|H<E|G-x`UQy@|4M5MmZ#K*GJjFAYN-A#n4WGl95a+w9{yP_txYwOZ-2?k}}h73VNJTgHd=FU2qKYM}ci`*bI6(6SRMnZgp5wrZUOJ5G}d~G449w;9EztoeIX&utKd3v}&M(M}XM@SFaxq_xc6{rlfo>BQPBllKbS3P9M?YFGRDg!|Ww@D7pYJnHrh|rMsHE*Q<mAG0hp1--^V#1wZ&-mZ{mn}S(9?zKJJgspNV(l1UQQ=2vE~DT)y&d+jfsi-!P`UW$2ZRzE4c+ujh@`=Z?F4;t2Iuf69`IZdz6mnxTnoT><d`9FNn8_xRu;)gFmL3K?KcVJKnspQ7_kRf9XhBqesUA>#h2>r>RMFaUKy1+c8lZFqPEYN09g0gOfa=G_vC0%MqH-$D44(vbKc0&SYzi`Mv37BWgn1}vhe^Yxc5fL!IC}u6)%Ug{={Q@aw`|!;<tLay>V+Wk{M4;1nDF0j>KGxq!Zkh#T-7Y^Vh3h6V+5gA1@EUOOda`>V&v=!085M=BDd{#&yojwpO25d5+<MMhYw-F?LFM)FP68=&l3deY3uT-P0yS(a-Hb{i1jS>$=Redj75VA3k%5;~3=0sWoBU-&&KXDI6!gj9xnku-uj1h8?21I9Vl|R$b8!0Wsa9N_9Yx1-EC|Te2!E#FI7+Hb94{#kS$G79_J6x&)PCEoGxWESm+vr$|KOw5=I|%3#ErzU#4ew`6_@YYR;h?mWXSA(*_@zquRfZx|044!Ic`T0B0q7_y{kBVg|k(M6OL3JS;j5D}-eyr58RAHD`z?8m`gHf%xl`%D94n`#pqFX4&|zLOu<G)i?_sf{uvZ1yg=ob4{UcDCItjEj+Hb!%iqhqJu?!<O(C77S3^(x9Ae;ELHk;P|rxj-Y~#&###{t`^9UydXXn>4_@5;9o-|{6xH+tj6UCTJ^q1v0s8r++TGkVJMls_b7un8ZNK%noR~O7s|xYv@R=o%Ll<4y0}?Te{j$hHMaSwC=k7W#XCtkC>keqYM!bfUUoIyPV&iuI2^W@RCifr8QMv-V^~t&3?s@t=1FV3u*}1WPV$guGB)dW0$pL_$`}*SG|)bVCMK;(pts<_h<KL3Q^TG4k--9*wv_1iXa#181cBLv^`XLH!soO4>^3%{G%xmN0{Bs<3RD5I2Z;X-=iUUm#-!BzG@&F%x(t(JD<s39j)fHcva6t#2tqgnn~-pe^lOfuCZ<;d_`I#m%pczCGoW;qqXDDiX0|@`&YJp{dgM9~MP!Egji1_vdQ^*tIOu{PKtA))cH+n~i+ITRCg+AZ_CA*A9p7jHRPzO<n-DwG&^bV1yq)VoSVF0=!}biokVX1T0PB)>Bg9z0skze{>cub!7R3wf_`a?xlAM-f8=x9G|6sJBBJ$cC=7Aro5KN;KktxC|jL(x+aAUwUn8EoI=`Chd45iOePMxus#8Y^DM@Z*QXf%<OM%O-g9Mc`2)anZz6r+7ADv6N551L&4MivIyj03k++(akeVuESj)JpoonGh3GN?v=@!_xIgU}(ShRBTm!0(sKYn#V6aqpNGj%W&O?%jM#kGyT+k^AG>#kPlDNV2xNtI6rr&HhesX#YS6$3kdeU1$zHG1j3|9aNxmRBz--iBJTt9nc`u?=|xanBRFHmYVJrnO3T4?l8J5Gqcdo+ON5qk6f<cd89I~Q6uUXZ7NPGe=Av2~3HB!pb|Yj_NTqSc!b9DnK3w%cHZ1@&Wg{vNHH02bil0jVtCSM6C^G7iB@>;XyYIm8;WDZ2R6c2h)favvf&DVBl}z$6KeVhByQU_nayLU#4{V}6{Ymk(i13rssj#}Nn^K2DDG_oz=2whhknQ1Pdfjh0!H6-na5_ekP+aE7j%U{xmgo>I-n8ja;M_^L?jmT-Eqx}zl-Fd)cg}fke!V;gDT=SYvcy)jk|&NLatM{hCSRIBad|vFeQO@Ye&U-6!g+R0;~}zy<nU3+v#|v=Ay`w4zP0UgDt_lY0GAu%59Alfg?X3JPIDoo7bFY(3%3Z2vKZ7X_xnOLH?fFS--c{^f4PScu6nS5rb`460VUtQ!RZV8A~KZtn%t0^e{I%N9irJatdbf(bw5uc^y|0)2`9tVu`wgSaKRqx-NP`4sY)|u57Oo|CHK3!@Znd~IRT!d4I7S>Su>VwS4#YO|J(({R%Z(IucpgHRsgI7Z5D%a06^N6Q<=pqH5mNvL#7h;9CLC-r9_)_onk~Hg>@Bv=SrQdwDTUPa-`g=0GmfF+KYo3>=H)jS(fS|>1{*Q2Oj0z_@8hmNf1s}L9j}(m%LFF(rUPA)D$F%C$HYa^A)-#wY4fF`())$_<r@oTq<g#pp#_5$WqBj#&Ww=){}vUDEDMRH4<i1(A-MC(<e_MTO3!^6avEILv4ejrDl9~2)_l)K<0;26?=iB|3bh~7IBH}a5WvgSWCX4)t%;ejZh+g+A3#}Dm4<LlB)jpya>|$s+!aD@89wwU(*b|U}P2I2Q4zparVJ%{LDn82-aizD1p}=1$L2SebQfowSw;q`>}#%0Y?*w7R_QAYO*1ZD~?`pq-YVYb0LwO=Gj5}lZU7&#97nF@|z{-WeB1Mp_F0Z^%y9FedZB$F=3V*Xl2m^-X9?Dmw^E<(1O&lcisZcw2AtU0x1D%b!_qU^j0b*XJ?(L+{ellW{Q0PY}Oudjl(EE_s1_$nsgm6fl^SY{D^K|DBD$Gv3yML{4?5lmXk=AFe}4!F6#6c5zoT%`vm^OYrH5u_IfNLcE=v!GE)hepVbEuH_P1%2*>a2-7Ih#ECLh7Qj}yN+y8q5;>zGS==uyHO%f2l!7#w}c+3;XCLNm_$fh5@j7(78OpOUxB{WYjw1Y7&<+xJ=cx4HAydOQ9;CUs~u!Y9D9OgNTBtUFz%AKaDobJ9nG$8i-`|1h=luMQ<pgp@w$PMEzdC>li;N;<XTcoP!_`5ynCWB`zQ{5y~8T9hg(vrv7fmQ0AUP9K|=`L0GpLG%NFft2vS;cW<=Ki+As`<?SzY+6abkUc3XYaBX%&gv4em25Ciri*^vltJmgwt<_U!>L)>hyq!T8>C^v!A>kD;cySJ)kgrTiq~!Te1nwptjiwfCjavEP2P>7ny=$hv0`Y-RsrtUH%siLVj!CkK+u>4%rW^qMHHvcS~1N)PJWceqFTR0=0x|f6_T{M$*!SCV&QzCLSxXqlFBcs1Z~~NtbgBKJK&dQZ?^KJWaSAV`|OpySF*Q9xrp|G$Ep;8ILO(Gt8)s%mkhclIj4RG`;*fH*z7WN$Z#AYFvwE#<TX1q6?XV%Xo;!iIbhRakls<QmBE@BBBG!^9P#bBr;Oed@oSuvAAjMTd2i<J!DS+>gs3kct4urs}g358SbS1IIO&9)A)(NMTn(T#_~0Mh9rx8C6d4HtxLJc&rk{#tqv}MxmCMZ=5Prz76DUNYfKb6GDoKrSka0HUNWQ5z>SpTlR~CD5%hkvMTtIbc%=or8C1BVyK;9eV?;H21udi~r_Z)=QNS6%y$CH%_a%J~w}M7yAb$KO#)dbuKrcO3@YX`zKzgXr9fCk6Y%}tSC>EsOG}mAn;k{we5jX#u>)Q<)K)Z)Ce!gIn3heX+>Q{i?#$C;wXy75OYVs#WKmaI%?w{|QPIWZ1tCGC!7M=^LPQcuM^010zkUzXpUyKG8g$tW}46e*c!h*o9m$FQJ#4-uJ*#!;Y(`_hRllD(r6+~^SQe*9e!Wt1@;R!s|`Yc~ua8vOUy3{!q-UxpvrNBAd^X8gj6?<c5VGy84xKPkgq4OYEX@<$IAj<$;j#EreSrrH#_78{XJ(u`)u2ko>ebQK1Y5D1SRGbItm9)Y6n?1is&Lauw=re^-^fKm2MJW$ZVBS88N=xgsAbF{X8D0G&yV3GY*3P8vUSN5S;Qo?#?^h$KfTgr38%^D@dvxvRS$b=8#68|-!t>JL5Noq&D#|*N81dytncAeLMrN;9;c$`w)UO*lpG753`s9~yJ85-kKhP|+=++_+5Y<Fu)u9IpU1JuWxS1v!HVQ>I$V{>9fqKocfEHtB{CvR_6)+_O&KwFD-cT@yphSHIhXQBQOBVBI%;womj}LWmP`r<o9E9spS?($tpmtK2UPfbVW>1@iIkO=FzwLVu)Oo>tK+F;XY>om7xkMsH@J>YA2F$>FWJDhxQ!n#&zDyalV{+2~q=s+bPc=o58eYF&dI;=b;Qe?AN`DnY0W~lItD8i2_vXvZO*sg|kvOc-goYjh1_Jc~nWkOW=1hCtS7%vN6T3@uL9z3wsTa{Fykk=EGLdYXZ+X)+=dvzpqBD0@5s9Re#7HT8&S~T%?UMw%U@y0w;AIVoLI`3Q$pi-D6byy&iC>Q;Cpk-!=zWF%lMSD2yf0K^BF43>Vg3Sh*L4r}CQXi;n3u>^E-<+4a6$<Q3nihz;q!4NAt8}H+;e_;w%jMAlakqG^9tmg=CrPJPSZBHUA#AHi`7M=v}oavGq*XXY5r)8YqY44^MqFQSX`Q0RC5>>&LNu#ZIzbIyKkNYZd?L!HkfAxh`+QMV#*N<5z@^M16Xh{abEpP8ca$mEMp=AOQ?$)Oeu=kRop2*cgR~Mt}^~*kQgZbg?F$|v(Dn<D=dS98Ysb&P?=aNlPoO{0Nw9?_Jjnkg1&g@H1n&bTki|WSffiJ_%gl`y7xV%(q=HIv(s|RIrA5C!l}&`&l!xSGJ{8Ijm$x~D@hi#0p0-~Dj)#2;055w87NTP>Mi+a24AqOj*x-WyhihAG@OQm+}I~J$&E=2@|?+2QQ_U)m&;@(Eti(WHLyIfxu7+#Xw4lgSH1=ZhywvYG*CF^739l(4G0elwgF<o{vV9LrwTC2<wcrybc1SIq8_L*!37PFm$m2R%pE<eC$xLUe?yTSlC?>l)+w)*2@DuZKYVYEeomFn3#Q*YBTMUilScuWOd36npr?7X$~hRtXN3_AzfRWnG#^txQCzeZqR#&mYgd1c_UM@Qk=IY>R}L31w8&|d>v(#cKBWmEm$1jmwd9UbnK%02Hm~bl|4SIUv+4Xlf-W9V14E&V;k<&XjG4pHX2|_tmsGAo|A%uoa~Mp<vMhI4SbWVIiR|l1D|=c*jELwApPqA^)88wc&$-31v5O{!t1ipzv{+t@74tUt=4`&!sLDUh?2kEeCKJh-jc4hNCZ_)sZ?eXjB3Gd-VC(wGgNtR(P$D^Z^s2#{`e`=RQC%h%zx1X1pL*BD%TxH1y2Y(Y?3{y|+-0tz*0FpR$kG-}g5`!HP+a8<48@xQQE)#0G-V14E*TQZ(`CQO-XA@URCFV3r^1V^R#wVBsKl``>T9eOwZ)69z{ktTN~~B|No%BF+Zs3ML4g~bBvZ5Iw9ZZc%7(--=ksRUwv1ue)=%#PVOEBdla6Jn=e*f)dE)$3f2FY>j`<QV*qc-)KFJWm=S413^n9n_9KOycC=r?B4|+R|-QJI^FY9s%S~v!cz{nZ1>*fW%MqZjL!pU1dv@BwFxy$)Ao;e^i1PJa8B?=)%xCkQ?Gj5Ou$b)_{cGm?vH&7x(zyN~>R9_0VZkvW<tgTLi0;EABdtNlSKL#HJAVLNNgLi-60oeG4gU(CrB$ud>yls2wU4rjb9M@eP5=WETx3=0YZ@5i(bXIqw-c!yOk(e*xotDCurj060UN~Dyv&s39zU6;JWquv|vvuAoJJ;vjpA*B`yHEv+XLk1)0R!!wj{N+ytY80w+$UeG#*q$Z=9@2_Kt?j20&I=f#{WiEHd$CikDeBM>vEX?$~rZo_g8E2_R}_18<rcsa^n8z>ys*q-IrzAmaC1H$0;2Yh$S+wobh5>)P*(uE3DDuQ_t4d-G<}Wby=FL*#A+!G8skN_{(kG*>risyW7Ze-h5VBmRXZ0J_#sRjXnBxnUj&RlS!qyky|8RYqq>jR-UTSb(vU+&gG}W&|tt!DV1SB9R{Sy5$$-~U!oPRx{H)1Be!eZvt<W@=!De1yir7uG))O*r=r5C$Q-$%rAOOGS0deA)BoG+b==5cdR=|xOii=$9wn{J-$=XnN3pBRnPFdBsrM>7RsG_O&vdCr#PeyUI7T}wm!w0Kdz8zi-RtDjgxFd{kC49W*n9pb@2?btQsM7T=Sl@8Wu=mF)!4-oaur8$nNo2qnwZtnmC-3J#Yw%}t>q4FI`uyhRVl{R+xQ^pSgNgkZ0_pK>938L7BAINlG2rPUdNQGkV{n7ypdd^FzuPt$|=@p<1``Imp-aF>tFMoE>-F$oDq{Sj!*53Tp}pJ2tXho|4TXWcn7j3fksqfpn&uN=Sr60P7e}<^}q!z4F}UZH8@Nxsm=ul23##|un?Ca%D~1|!BITW$X<qrzz!5IOc>>%)(B(iVWC#w0#E6IQoMl-%=KVr1BIwl<bb7y34&6<y5NP2HBD246fsns?Q)5f2s-mG)PKNl8NM#yAtWk&!~X-Yv~W2pkVzyO446PA1SCj!2t3!Pjp_y)B=|%VCf(q{fCeIKff)hGuLcP|p}!RV--&CQSiy3oQFF$O2i*w%osz#91BnCCKe=08aVs;#X=LQ~Y#WC;*Zz2x(^Eo~Qqr7{{;zaaDpKS{YDe>lCK;)q=w-}MUP;~<fmX&yeDw1hRUVwQddkR)ZaI~alMv2H2<}>$?N4tgBOI5PiEaglsF2FMRYp6>DY;Ha;D9nB;<*YW(*$H-><CAAx*Aw2O=>B1TpdsW4IUr?>Ez9IUGm~QLy=|fzM;|O2NCS+7IJKZW&Lu;b4|;cV>#BG9B4H6tQ(LZ;k71gSkw_<@trRHYp3JVyJyGl;6TFB*vP(HTEXa)5k8mu9g`Smow|`hAE)0&4INjSp96=4Y^5p#3=A;r{MYqOJ5lLQ+LYc28lZ^?aREYs1r!*7g6BQ+;tj|Bjwr>J`Ubwi5`tWi7sy#N87u3IIcpSKdOfN8ZN;SDWX;hmO`yCfqkY_49a~!e>4g}T@SigQxumnPRFcyaoQtS5nAy1!Pz1v;03ad|i39R@G#rgW98Cm&w800{&CSJ%1eK^XMMM+`QDBTR2nIl4Fc2UB<Bf?#!OtNJS>7cxoR8OuB75HfzmOffm^A<;No$%h!)firc7<c{Gh%akctn1oWKP%&+p<Q&?KB{vJ!NT;1918Q0cR-zyfzC52F7Fxv|IU5VvYg?!nMpj6R*ds7oI?GZubvppGfr>lMR_EV(VyM=n}%FHVR+c4MYA|2lhXRCap;iO%O-q7h4xfMI0pEA~o44)d&4`LzW!~@3ppWtUFN-${EAS%v_g%qp>8IGg>Re298}z7O<RZh2Wm(&6)+w)0S8Dzp`8mI>kYP++l34GoA>`k%6-u(dp^#1wi)8^h4dq(^IoP!qX!Umcp;$%seiMf#NFldb-w4E2w3<EbkS@?Bvh!7Ue7hEx4Bva6VC76n>of=!(h9o5-xUWpPP2m#k{-Pp?-+Hy<JiYyMq02iYYu|M&2~P8K&zOD{!N>|FuPrPvVsS*9$Wc#_bQyORrKUs=L4xI;_I>B<S7cL23t;S4E+V!xxBXf(ns?|kPrZ;R@&O=8Zu=2-1~{upOy2bR`~k23;>6i|V$(`J;f1-I+?R|_^-z>MrC_5w9Dq`RVlAm0Ze#6nsQnW)|-e-3`v3U<FB@@v+8=F&J%YZ_Nf0CrpAJzG$;NP^vbP?fs4vS@XI2e5N@NPMtE%1{vQ$^1cnkMwhylX#*?%v=%{>k<>uTlU(+OCA7Vr(=^>Q?*Uv?}H_`J15*_43eGjAG(jU5SkVt0t$|P!nKfS___6*`nH#Oc7l@@B+bfK$nh*a^kox*?^kY`dNe0=3yr(r?Bkq?Rl&@3y%OrvDQhtrekfEC#+R#cvB*)wSqo8*Ej1h+(855u2d7XVC13e{e}YM^qY*YC`IyLW<Z>=lM}zgM*8lLv(mY12hEhLra9+A<>9&3X7`p&VX54WRmM*7wg#fZ<FsjjkP0eo$7M6H~W9StaA|>28lj(rH9GHS1gA{O+vW(y;q1F$KlO%s#fgH<`uNSuM@=*eaEc^WeGv69?00=1yE%U-uON`r6@FLa?G)|GdvxDlPE)pS3ruX?z(7aofBkRWI;7NrKdt6O(jXKh0E^%^f4d5-QVf3)B<eH{@)tSQ#miB6z9Gp4k<j<RRWSDXtnEHw$`il$mmDJOX8V8xGbu<|zT#W@y1&le=w}x|Gy@qg7zfD+YB%rpA>s2|8ur><6!l;p~;{_4ph@pXYTD~uARA1n?0%<{C(gz@ACGBY1Hwx@U)LV;^3dTQ*5b~&S_Dwx{fRUD;%m^}G>pZo@%qte=(#R!XMF)@C4sBw{Vq!koT86AVImK3UHn4*WHQPEdl6xQqJ#|VSWoAFKLK2FfE_4*x`HlVFWts}U$ly0*cq&PRHQ`*FmZnhbTAGLviq63N0E*oOIB;5FvWe>tsz#yN%<vnX8)HLIL7adC8wy-ir*j;~5E3}VsrbSH<&}^T(i$!MM?$-Yk~=>W33O7>gqriDf0u8%Cr>N}*gIYIm=qv0TGNKpKO!D1!^368gbria;c`}T@1&TPq1}YGSa{Slg$23$G;U|YG2v&LQkEu-nc!~oT8QStO6JdSScHvXV@mTUA&{Dz5f4{VACkIx$Du61IBQ2jr7eV1RMQ&ua>?66ba=6;7*7>mT)n-1(ZS+-c#CO|K4oK2aE(Fy#svh+;<yZWZh$S$a>$i{C3yNq|GtYt@RBM|>CWn?NFD1N)XopJX*W@<CetW&>re;V20)o=U#i$HSw$CmQ_C6w;61^R=4)F`$NvWjCm8YX?Np{)(y450^@GE^^W|uLr|oJY2U;oIo#x#J(M8PEFmu~VYt9W_Tc{oSY1lD~T2|3m8_aZ7pTJ>(wOC(F!PHT(9^6PaYcd%vV7Pi_5kZ3F%c3O!wN5}ay`W;CtU8?}UJ)O<35dkH?^y{D!Hj0DeQ|u=RQZZF%9*d1>#UZPEZYJ~lbUvVdj8Z{WhG0n7z!eK6x^jTN(fTF@zG6VOcQ}lu91pq$EI6neI8Llu@{kefka?4OfmTy{uM095wM~hz{dT!D?0Q6^Yb9p!&QMfg3RxuuZ{e;T!m;m7P>mq)~+@H(=fiF;DdO~jK|g`hh3;-D{6l3wn0?a=TFvE0HrrpE6E!vI`0m=Jk_}px-_4SI%w^cnRYW3<8ZpLOqNbU$(Xc*wb9+gskDwX3{s`<`&-2ZaN$6dZ3Rr=hUfnlzqFjRqv$@mIWwp%K7UeYa=XmDZcY$^SXH^4k49{EI;nckw_*!5?KUuUl)>qzHjueKO0aI;o75gtV*eW<GzaZ4C1=(0lUGANnGP(~#SCHH4J|?n3JfFN8B^`#7E8y_bjEfR%rog4>DnT<&UTt6{R)+euaZBf3?{qdKwIGBr5~=Zmg7%|dc}3zh;PpEA_H+rLyeo1>IxJ5F9kaw>a6?*R3JT<fFv`k^dS;onwW|bSzU2cFe9ccqWZOZ2xeRN#lmFo#}zmYOe`Gj!zM0W>bYukeuxGdZ1GU+5zwtJbFKIS7XwP>DM|ip$E;FXJ?4&&^!q~z$A(?qF!NF@Nvh~Lz9mAbe*g6CXryqsMr&2BrwVN64cA99L2aWm<sNIVm5{w>*u_9+2Vdt4tI<^V6P+Lor?W51e*c6SxL9yQ^Bze_(6$Mfa2xWKl0_bsRbyUq!)w0GG1E!1`xE;xMhnUqLANqsTmDuPasvY{>I&6F0{*T)QGoweUYL5NX&us=Yazefz(t;FCXb`2FD<5wyo<#3iwwI!3~bnChLPn;6|n-%o@3igZcT=Slnl)N2JXb>56sUw&c(*6+Rm_=RpAA3|D}u<`#vR^{Hn54tC$;MFBvA<Dvf6{EYg$e4SKQidcH0i8H>L^VqaA=#v7EFUc-e24+T5s$n$TqrJ}x;*j>@h6sJfs*Mh~3pg1W0J-Qy|r9FP_Jei<2w<xI>6qw6ezB|~Uq%J(KbX>?<^|oQ25$t>D{jI&aJBHSAk@UIKoRDxp(F7!l23B;T;PFul8R6eoGX-h0xs-%#p7bbDjI=~mAFo>2lTc|^0Cl>#O9XK2xr3QD=}`qH`x$UCu&wApj{D;y($Ibhpm@SJnh1~GMPM_OsnQyGg;44T2&#9u5RJO&!>_EHaz&=L66Y`NmGVfZrk}-DMJwgmhEA+pE0T8ZDX0I>gQpEi&yL!otZwengi6s$4X!mogt7TcBuq2Ag?*y}Xq+;??FO;>_sfI>6N~?hFdh-7<3&W$lpm4?HR_M~?}0|(ZjhE-vaQlxYF1^H_*Hk?IYh8Eul&^&1eb$HJjq^kA-B2Ivr{#eyRx+iZLBw;k(utwH3VIWrh}jTl=>5}%E-nKhFj(WbO+We4s+V|*A>}9fFD!Aq-Shh;i9xycVgp5Bl(MprB!r}H%i!aB1S@Hj_=BM<%ncSE)3ps1^;6>j#++uu*rq3DwwZ1gAHlSm`$rjmpE}eAPb<y_)}Q*)fqv@m~^aX1>!`u>Q|vgmO<nL)?9xG;GYCG%5ZR}GdmO4G=90jTupD-n>uL0Uv#QR-##3}{j>X<1pqNAMzFTRffw_LK;;#Z=61uNi!|3=0*Vc#!Z+^SfuX(2vp5=eM~HFU2GS21Lz=8Vh4a&;1-ojLTfCh?<-wBi$TChi<yx#ldz1=XxQ1m+-$zab)JPj<)L<Jm?Mc`hHC*Zn&@kOmR)2z^=e>sjhZHpIb9n-p@OQAXadM2_Imj&A^U+m>*b`>tt9>%KZX3I~`V^`@H1!S4A7x0`+g5NC1kO|u$6>0?=(~WigA-x0sQb0`sanjAAZqLa5kWu+qK6bqDPm5Bh+mwvxIokhd`l$@hlGn7e^i!bC^;gw3u7u!J3mp}EpTztm>wA<AF`Y`6;G%^D)Ya#i-*9Nm$&A0;;6-1H|)Q)EKL?zfu|1wxG}8^kWEu7-{Ylvq>!-Q`CA>&DgT$B)bgS4QaI*w{O-<rNwO8BZ7zR)us|(ES5dNsy~4C;@ILdcRu`#3VG2HuS4Og6Whr$tGZTW8WQuGMj>tWT&UCW#6#EInXMoJ-Lp0MO`Z>INJm|9sU$6V}mg4#q(Lf~Nz^dgUn$7UGLrr?aSAI$SHv5<(Y<W{S*I!qkpoU4PCk^UfDB@yo)Yd7)U?@_1%~MW5QNb!rDej^L97S0+iug&{tz_7xbwTl!&LAfI&<0S(#IVG4;XOBlJXKLVpV~N1#Kg<kog{9&^JEPF1}oxoO(X6%<;tH@-`$`QaR9*(uTO6A3<R-nPK9i<N$+U-t6CTeoQ|+4+v=oxmAc^#mZNYzfJ}HzFBip^P$j7-+6^KL#uLg;9EzBShdAlzsIzl}*{^q|_J()ku%K0Sb1JyS#QNWN60_6+LzKY{Pe1?+2CJGcD&op4lWFc3p1tT$E{@LpNu^zpO!ZE_K-K?zXmibL-fCYR$#Qj5j=?MufLcS~-NIdz!GEV$7Kz%4nI;G_BoVbeQ_4V=BdGE?NaBs+P1Ibiq|GB&^0d`D-qUX{;bT^5Jrb)+{=)OWLAW<;+~O*fvTYP=7shDA!B3UY9}t<XZ{jbbg^!TW!nWbzqNBn8ZcS~9y7ru&#NSPCX>im+Asn^VPBd(wD~z)l-N>^4RJ-e6D2^ek_EOgz*|hQWRf^{~tbkNZOsLo0LP<~U&He6B@J3*ba-wy6Un+R9_m!zP5ZEh_q+REgk2@csRCF3m{Lf-9#C+6gMqgy<CjT4J09qy&Wwiq?%HFMu{X3&w5XOX&eG92T<5^P;y7+%Sa&7=;9xfVTaas!nTJmBX!r=jo^2wIeb`Kn1j0^?p`+pT8N%o5r+YhmbI&udsI;02qpvjXq9*7J2L3avypl4y}h@|UYa13OIQyi@t7bk@~-y3vx`0Pa+i(nKyefRttmbp-pGNAoWu3QgLM{)gH6RZ&i{K1v*ySJ4~GODDSCX8h~w{il^kJaD-%G$V}X)#D2Du-2VOz|Zr;S@i}=P?m0dx`<@@<ZWNM!uWKhcyDACx{y=vHXC59=f15?8S}#BUfw{d*3|Y)^9@379%eeEulMnYS)rGG)@VvlR33ac(Y{>_aIk;FgyPjj&bQ0WfK&p@be3c=Me;c+=gL?`yItcV}h4AWq_-k4RXv0T7boNt`6N441sYXFKoLJ?V^5?gl8GwYa>tLiYN=Pz-q{cElp|;Zy*{f0(4Ls&34Hk;Tg#jMj!k9+Yq4-NQAV`Mk*8tW*XyQg_L;y>@?nZTc<`47nGsXH1z74YuKxb@*=3t{1v;NyU58oeE_0n8}>Y`1MBdG#!=-Fq(%+~R!DJ6@Bk_aN<fa%hk%FGOGxlhG>7|&3$7O3f!dNRY6qE@rJ@6m-cGf67*RZCJ+r8bmG~LN7;nE97xIa&1LE9`yB`xq0n0u#z0gdgL7@wc6Hs&mdN?+y8@ThtGPredlIhngG9bJ0ky9NLjP$T%V;W&O@D$2g8djowf7KbRDha|vT!pwm%#AJPqD4`M4h+dJy_C;k^2NAmeW%R_Nq)}M5W_$L1Z!#Z8AJ{RG&+0?ElXd^(p@r|cn4xT*REdKAf@n+*)L{bG0-bJKYvchxp6?O&cQAh{cxp9I!eVU+hzAC4~kT9WXYmG?=fS-H1sy192t0MbZ|lN|GJU!t|vVh4^0Le8*%NN+ACIDiRu78BHI+IgUy!^a@iPh1e&8|2e2q$Q%&PsM01e5E?ACa53Kw|UrC;yxm|Xv3901Ycjj;02+pL*#;<1X{kw)3O)TCYpdEuUX6Jf;`3Fm8NKRaUPd0h$nb{{$u_A4T>5te}OOvHe@Q(2G5AP+8u~MxTT(uY)>H({=>VpQ`C|C2dZ8f*yoQQ~2AbJnoZlP@D@DM=t6g+h6+SgW6>3tLc9|WqPH;Asao#~AbTo`*0Metc<HpJ5TC};--mt9vJ^X|f_BN7ew^VX>^j#!DJQD>psgi5y>wP24Cx~r<7<>TGigc=zwR-CKbRtB6{+A&;WD-q>Z$XQP><ov^mPzH`FVx?tkem=`BJ$aEzIVupt<6~t6Ja^4)+{P$O8MdzvBiLK8Cv=@uiF24EMxEc^!lc~eW3x;sItnr}owBk7H_;ofl7RY%>fA{rs>!tk2URnw!r_=9n9`q8I}Z%@S_6J*2Ud$Hip$q&3vGACddM#!BwNgtWJA9zC`aA5y(-;9hK9}`Fs#ZzfI4(n;;lrv_PX+S`Lfj4eGES<2V|`!3qR63d0Pv;F%*y|6;O~!uK_xv1ZRa;4y*A4eV2Q)Yu~~Qy+<?2trzSo9G^by@ECt8@Z*yum>B>FfEd<KK)>XFP58-WyG)45u{H`AZlK$%ff%Vh!Fw2i0nOoifq?4T_Xkj6VyEr#I7K25?~*#3s<<v+)_DD<2RO}aUe752>i4A^kcGiSg~S%{kB3Han0FqFz+SG%wfioF4OZmT<d9ACV2z?5t0#!$YS-RpyP+a+v=u`Fns$8fka)gr`la<UJH}%3N1DOJIT^+SKzl*7_GPOm?fiR@ik;6oW=X-ax{dQ)+Tyk>7PLjzZeF;rlKG8kWu;p1K%N4TJDhG`E_|C+RxkBs39T_w)gQhia2$l$ou6zF;ceVVr+On}3(YNhHuFu^L;3zMfF^4DgBk}i5yvw#7g*{Ls@OKFM9a-d(7=XHqO~zz=+|1X@&C9yn}l6Cd^d@-`gZpO5f7amvFI3B-WJ@7fVG#*aR}Pbh|U~WPw{$O(j7RM7QeZD^o_^A_Bp>VUA|JpEwJU|vqhuNVYxEENK$0+WetgCoRiXK&&^GgIt#0~V9w&XE$%}%>SWz=Z~wjmSHQgR9#Z7#IgF@Jfn|#bhzO7>?@5+{zX@(RhY!&es)3fDbr{aL%W%l+AxSg;F(uZof~RFI7=k+c7{_p?4s=GRBc0Z#2i5-~C&qI+tUbxc^r*a*2>bPXxF`M`ob#O9WPTpC_^_2Vul|v<AYevL&}2-=L+6Bc`{}TRrb&Q!oR-W_%eBdEO(Ry!GQqfZnW5b62+0v$BIg~+;w~(WYylYe)|R05r`5c1s>Q>g#JPRt)^oGYKF~Dn+ifcfJEpJYZg_!odLyeq;*Q@@SiDU~>m=PFj~mjYYxCc+>~sm@t+hd^6uq{UXwWnVCl?cEtun>j>@d%kgv<PX8;;z9=nf#a${(SL87$?HkytqRhAwyrYmJoeBeXIA0$LTPoUh58j}65(v;7Kadgi_@`5vqz|NNuLP(ALjO1vVKLF^96iVgMxyFR3@kb>Y*i3WGhv?L>_#+>e$>vywJqhZ4(G`sEeo*VeJE<xOK1dVo6*{~YGqOuI>d(H|wCM6($Tnzo62y}(*jBLN8f{uI1SXrRa7)lp=kV9xdmK~Zpn<II9t4N_&F1_3d)oY1HD<oYBG&`mVk#`|1!T{MeO~JLAJ)l>jMp)$fT}PI*&`?Ab(oR%`YdEQkXA=tWd$AFozMqXsUR_CINTXPq+0|_|sg&-}ZH!`Ugz|8Vh(u&DdpXPQ#Fyg|Obx~3v1-D~6urHpSWL3eR@CuJ0#J#F3v+VG_X!!u;0mJ!9&Tyze~;jD`kbnTL8nerdJ_R(FnR>Y#>=xwcQf{U)(9x751EQsXCIQ5*tmdE6obLbp;YH!MBe#U=eV`E6xbll@N5{!6#Sb0;5^HEz~YeJ42g#p%P4Sub>2~#=Z#T=+d^cse)%@PWHy47MzJ2%ph}Ub(W+YJ)ykSveXYxL1lLOZfJI8<LC7sDKmpbg0_^$LZ-06q_EI)TWIKC!2ulr3G}|FEaLxO8vhU`N0`-4lBqcd|A;dxCITPhG+;m&&m*Gt-Aldvsdzq6FAQYp#0_4V;T$)eHdW<|sfHB)A^%}HXoPj;nozL1veT%pC0eiRxq1A5*zBQ;HF@xByzgvUs7MWCuv_YcVpQ8<`H2=~P&7oz63g{9NbbU8e)%-VoWSZKb4kYw?Vrh9tO%Cli3QVkJMQ;AK-K31>Td!ISP|4<<ekbo3DEL+TiXlCYE~<nN36mc(Dq2WqHrh4^Q5R($Y{+2gI1l?rrV@I38MKUZ<HS}eeK7g(9d8ebbL~|!Y`wZi$dMmenWB&-V0(d>XgMg&(e~pO{BeU}O1+h!s#H^+^8sFvZ1z2<Hv0eD65F)g_MnR_wZNTLNA%}H3UCzZ2r)e`3RkJO=SzWl6q7%)%C<IX7X--a+S_gG0G2ac>Hb;Hlmm4q7SGI_2Y&d@BBt9wayQX`Kb#NyE5zD>nYLM5J=akoG#&XujU7oDfSgA(Z%-qMSeXmV+kE`-?#jPrJ2(h~3h0RE{6h#U8fz;%&XFcO-Wc39U_K0@RE~Ru&z-y6)q?+D%20YlItZNu>$WE^&hKI`N}S)Rx7(HK#;tb)5{_G94SN&_`@YM$NXXGu6P+_nd(??1bJn##)&u|G9+Rxh-q|WV_F<-A>pBo`y{fy{>+2vmtkI#sbj`dAHyC9HQ*v>cpYI72fH4ZR-i``7wTVj^d}k>Hmyy{^29Iv~5t(zX4`e-GZeycvx#Xgln%F0cyn4H6G=;U3+tDgagPkTn-t}n8v;#;eLl)X8KE5w$r~0@ckB#pwL$w+w?)ip|XY>HdYz{6zvePeBl|BEO_3%pCM^^+Uj;lE7+8QIR^?YboD@5)D)Vin?Us~f4e)k_wMeeN*(}F`0^CHmS1(-$+2>Erxk(+!1mUZ51<LU=k3h!O<$R#)qB^-Jusz*B_@*LiO8le@52CnI^Y`gwfX1`|Fk*o^M^Pg1*Z)WUY>d%rn7z1PBZsIILGY|9AW27#<mY~W_WDvB>hv~or;m!Q9z}y1^O&~?-J45a7j4vZdnT%4ZYx~cD#=_DYuiqJZgX$2JR<sD>gvj0Ut<2E5FI9EfmUW1TM~usTs4y-8!9wvi?>zyj6+k%laq5Bjlrk37B)BvIb{Rxi*X>%Rc>I4)pfmyy<QLfC0m=`>oo?3Wd+0SIre>V2!0)^kyS9l+SgulVuE(V;I8+#u#GonRvUsqVFKL2$y~ui@S@4hhIBxMZ!vs<wL)u)&i~W5<at&oq+h!*1*&yP@qj)@bfJsbIM}47dA@Dlt4AWs^DS%l8@^9#ytS%dzN-{Gy0c^og6CJM#{RU6DMi$d|ow|*>d7u)Tb~^Y_Hk`}1;na}B1J$E(W3kcEpC;D$IWv$ca0dl2c+MeY^RC}*=jJ&ldVK7hGhkz=&N<cR2)=TmamKUFq)3}UlBs!NsGKt``G?LK3FM%2u8XxwC*zzjg9?%Iu^66nmIs}arOfdHC|Vfh?-G9p?>RA)C^-Pui-$!$=j`RqNm2Biw1)zq9~FQE$C-(qKVZ3dOf;^5AE-@~ZpQ$B-)Uo$QfPPp(L>!|<PK^=ZdaxxPON*L>yzNLB!8})@Ag;*Nl*fjerL>$Pkp<7boI~+Px{bSC<+J^u&pR%&wLJ2O__((^Jk->ql!!%>;@I(h1}?rYuRPyLLV!k-k;iIlJZ#_s{(!6<5n5|$hoj6c@V@}Lr2=#{Vj}E68pNUflVRYrG=GIUKH>MdMYC@!39oaEW{Q`|5_u|eHNG0=PVbg9O^CvhJSP)gw)d<!o6by_~Q)W0PYmbI}}r{6(${61QVOO$2E3d#PXh4j<$}Ag%`iA5<LOk;Kfd$2;-|8dcgl0EbA!&WCnr>O8`iAa3el}5x_JI&%DR4Fil`5fdK@d=f)>RejZ+f{6P>M#exqe75@Alh2yI>sQjK&nDn-);x1sRATGzQ83h<HXL3dUY;7EHNb+@Tb5h=w;xC=v_vwa7RV*fqX_Y(S-(<qL_yl3NEy%TSIRpLiK|gxjdHz#UTd1EFaipq}vYM{W6AtTanVXY5iRtxGK~}A}ds6ZX$ZP+_d#AjCyWsw*=;TA3tAS47E7TOmB!C$uz@!=O<+rOQJC>+%dwJSj*@7NxktDD-2wYg?)6?lgqs4mEGEk3h(sqiVis?7UT;3*Ik`I0G@pnEDy}J?ygg+;$U6*qS$^TDygC(qE$p_gnWYjlzfmy*A&$=qh%~HWL4Qb@eh8Gmm$3d?SSkQx7W;8!IVkjpU5wmkwhj_C&;H7~L+n5$s7A!`sM0pb&hrp8afz%O#n>fW2W1R=aMFTAG8*cr(LWkjw4$8ZUM9Jpl$m$WW?3DyMo`FxkTa8#8{9}NKzq4u?#|k%m3tw}1q`^#Ebnypa_*8{W{o+s8bA)95c1r4}xTmGaU($dstMDUR48E2Vy6o=|9W;1OS&)IMq^Eh7%0jSr<v=-0j*7A#M?9Yo_otIsFUhgu6RB`|C<~b07m)iua<KeTw0n7+RKyiIa|*!`mNE!olcGlP#8cxJLDqEO@mSW0z8{<)(?W7tW3bsLv)<MZuZ*b4d}MV1lL~|u@AvG<Ylc<9JbT*IaXHFM=oXruA=d7)&*z@!hnwtUwn$v=i?1kRfH@98sQrqRt9<rr+w;}){BSWErlBddI)D1&a14C05Jjp8KokpR=MC^=R8$Wi1rSObFpLuJghlZvUh9KA>H#0Id*6JhLR4*WEw48`pnJ)LfneR$*G#MU*y9Pb0sVhkKn>`CQM;YJ8rPo+2GlG^|0{gDI&l4D7?CB}J_6;fmaQCd?Y6#5?LhQe)Q#3O!NwklGCI6tLmFAMJro5ydfobL7onrZKO!`IDJaz<feW|Cl!nQO4@qB)M0pIwKNf9_YQ#^hmQzf?I{<AkA3&@>qzRO{a>otYXRF>10=+brsCUlXcM=IXl;JqODIP3Xn1w#Z-4YU0t^9=7dGYQa8}Hs);zr|sxuPZx3NrnyV^oDciBpd~e)>FaY|Q!$HeO1_Hj@p?)66IuF$3wnfkZJd(flqEcJx{|&=PNTq8svNyU(sXv(AV01XkV!E7NQDBW;`@(fLW${4X`sEjbcVLlaClNGndqr6v%XCBa)ahrsRt$S;<ruxGs=^u@QPl(rb&sALnhpbpz^Wa-own;WH<>CQ)Kg&I#ZhJs9^cUQ;?s^7tM=0-#>HrjrCW&ej@?*<!KF-<gmup58L&Db#~KPyoilx2pGhJ@f*x&L(P0RiMWED^I7w6K09%c2$FBhJHsom=7DDJlrAiSuy4ivoT}Y9$^9a~@##LMzgkXNX`~KMF<$-U0tT)h1hMl(0YSehIT6ElVH=YYrt?b7Cgn7By@Mpzp}ax&TkGZx+XOL}5UFgjeUfj-C&XJiWf(BF9YPLatcauEw*h{Terdz+)U>z)F_c$y)jkStKPmXs%iF3m{Z@+4Y7hX812nkrP8p88>u(PpwU7x<)Eb0n^ZxnWDZq#6PsSHyTh7S&ljWF+r&;xo9XaqpPrwH<|9_ASZ3Fp)q5MBZ`(Oyjm>SWPwY!iLZNZqXs4qvg3;54IwC(Qg*<=y%GWqz&L)FX}P$rwJ%UG9AQh@5$`79nMVv-Y8e&>OLM{Bnw;U<h09c^TeHTv5@OBiP&*JSF=!2%|2<5Of}vS-gbuPZq)WO@UEQ8TrWv|B&{$hvzhXbFky!@l==d}%enp!FR#^(Y5|1tes%7+;1sXf=qGc6qlH$X`W5B6Cer+)p*d2BIr$8;T&5A}~yW~BqUMR-a9b=A>_HmCRAVSS^UbGGC+AU+3N1IsEsD;t3-DB$Buu&4;%Z;~Z@W4txLz|e(_Qr{VOpgKqk`X(B6OGx70X!}9EDoLP5YWbf1Z~~naHA~<k<i{x;PNgOOuN_+@7TM5wd+};mRHD+DA~<WqWZH(NUWaehmy$L5R6AXGYc!LyZvi`eri;1l36OTq)0M=fb~s1W<(_T;p+j1t*!t<=9{dhvZVHa;c!E-fuG0S$;J-vlPc13oi`iB=oGU7SLlGzwFl~9F?uGS1h}c0ufaXE^+L&hJW4~>W2#eB&;Ysixuf|ne=d~SwrAz6!tYhSx%ZB5@n_+(9*%w$_G<!M8CI;J5yDCtCOTT_3LcrG0uP7tL}fqx-RHOZAxLbqOYc_42nMfeS|?mX_#E+oat?AzJqgMfi-kHY?UvRr1vrZTyDZ?APEbR*-=0Ir+3=0^L%qqo(UUU(AxD^u&ub!)f}$+J&{5rsJTVa~N$|qZcf=x~nR=MpQ;4KLj2kH~aknW&cx(2{18TGGnd-?$nTlrKBB%UA`Rc<=nzO%^3Mr5tcYAP6hs>~^UHf|>&-TkczsvH>bbTWJwBE7=5<CJoCRkC@!YHRHqtHt}%=b51QM#S|+K+bpkzA8Q#)(;H*-@axlIdQ7T||JMaeNsr1a%+X9RG(FzP!8$f(Eeg=Y)6|X4*xOfqu`lNMwNa!$`BA`1X%TDA})Y;4+_`x;an+9Gp0aRcVYY@>fpKYF3GvY_#cESOb5|2JO$Oaq@uPc-0s7eU-F%g0neoth8S%4qy9|S#Kk70ct+eNMowwO!;!&7)8l))?8^d^2#G~%wb#>=US~;(VGz`saPVUMbx4%E9j@zlltibbeCzsLMt_!G!v;T{_1r1*&`u-X&0uD#go!rsUuldew+31xx?YR_Ty7A*uyF=JkSY}A#uFyuhEIllJI+CCQjuw6Yw;bmM9XVE0Tgh3Dch9+{yDBV*OpxEw6o-o|n4U=PXF=DtNHq(>ThMv2>jSt2gl5xioHnN%mgKQp=Zf&E<P!@m>u~_|EpWv~5j-YmK}td6_9Dy^lh3X1F@s!E}oC21UjkQGiz{(}^IU%F_Bp*%<GV%?+Y<9itY0APUbE)T?dxPEZp+%lyoj@^eQ0XL<{xGiGOam$fX}t_@HlJK=G+n#~@cO(SdRvg1n~VZbqbe>kiWHk>eoWCl?<Y<}PbfsRLEhlae}bwavbVE;OTW559o!ozukCtPLhAyOCA;ON@;x87LnZnuV$B5oeMg)~{6mQ(|WHsur_!_4DyJ^~P1pO<9+n4(p}hDZYo3bkjN7dJS{eG()l)$|+E-U}X~xGgBPdz*O>8%`nii&x``41qPP^L%{^T-r383DD*S_qE2E-L!xqM#8xTZ9_l;!^p#1gvC3xIHTAapymvZyASFn)=a<WJ7^dM;J)WOBNQnkh*krK>F1JJDBT$@{>}MavbL1J8?ZLYgHHlmK4n#w%_$|wMZkxNz18(ISj34Ux{&D-+AsY)%3bs`@&EF^oeI`x#nx9?r?%&}fR~d`3D$c~8?%!cjwna@nuMyG&98<=4)&cUmsecz-g2_sZK5qsniZ!YEXJJUZ)`ObBXqni1xJ*)pXF9PZNol1U5z2g!Jr)`sMuQ2ILZ4sE4{-F$nk%`sJ&=Ak{R2NB|z4bs<TTT`We^Rdf)TQ;d|DD^^JAkP@r6qiC~U?=zD3Co$Hk2$)t%%cLnti<?q7H_X#kXn`MjZM$`%L`-A*O53TSQsCNre4NW<C-aNW*izk6r%kd><6gdVx-tT*THkCPO(jMO|sByBXkWO`DwlSQfT4Jp7q9c)3T&$i4Og^3a#d+8QP=x7ZPlWv`GL2Ab)`aNSZUub+VX~J$LY2E?xJ#+5W!y`?B(ZdJt;3#}Ce|^j|Ls~C3F!dD{o8&`Skd1BA9;9GqO>K%DLm@S=UK5K$iz(kLBpTG&@ujjMFcxy7F+~1C>frjj&x(4vW6YUA$ZwR=xGiEas%umR@|m_4*>rj(RpM`g7mOe%>-`0feO$Tas^yn$ewfjR`NB>#?vjiv#N90+yYYxpTrPSq?2cMXdVEZ<_rQd8o!sQcFM2g$DMvgl8C5f8z2@AZnh41QzK=tc~Qc!<%WSRrUI+b<Q{Y)2Dd4JJ=?<y;qg}dc4eEc;vt`aGE}b3RG>x~`<VJ}r7`L1@W+oAf?T7H)0xAJ*cROQK}P1zRmarWwK66<M6GR6jJ72#?#tr;F|-44L^qUmaXuwCH_Jat$Wh+K<qJ42Aaq}6jBWIV(i9IA-h0<OD$+h~DI&kiQ=l>A4|3QN$X<lBr1NVVoOb#zq8$v=8XWzQpe~69GHn)2UFk2Z{QwG5`oMFBR;@1>L@V)+fYSmR$-!Z^X=UT_dJZ&b&=GqPL2@gery2=su>7FIH9TALlpJsiw!4cAdYJY85`XPB{k59Bmv~`ADiU}Gb#Ap-=)%SPDZMK97uZ%in#_HF@Vsr1(5%R<U%(H{xz0f;Ky>PFlSEFjzziPN;yKQbi%*bptl5jK$ald-mbh$WoiyT>Z0ko0f=U-sLmyHRf?4tIJ+mGd-fC6ua%cy=bZt7KfG-uHz~TchG-Jagb=dXYfbK3Yc`j5H_-btEE8Vo3&C6WPODoRLg}{#qL)G5!q|2Cpr=%kqA}Xb`0sbHaPD#ppK;md-NNLNXuZ%6ap7X|a&iaLxjFlhVOTPai#x5tf;S$gZ7CJAr$sd3!V^s?UZW(8l14*}ePQV9P#g_p?uap@$GqtYSlND9;^#%%-rSn5?z$0`Cw#7EKpQ%eeMIZW8Y8jC^UL=Z=`XhjeyqdpC!HJPr>>PvE5O@}h)Si+$`G=5ep1n27qsnt0l$`zT&V?S<P=C$XTVSJiSG@nmhH)I~UJFKWR7+HAD;2z}%Z(n?cct5s<GmMWztQk8xu5s~7=ha10GOw(ZfS}Wy{$X%?HwrczAq(#`ni>iBZwV4dooCBOtC1M6kpu&42tI0`4W)N1zTFtcQ*xY*+g|YP~!d%YJs>`EX($zOXo45+Z@R;4iv7W12mw~Tr*j&b0(|hf^f#!GQ0v1wgtFA8!madOb5&`noI5LZ#`W?Da7gWjSgvdSgmQVG1`pWV|!0Ia1aa4Nqdhu3384475M5g{)<MT(`XbLrBsGsm=|tLC2nvE50f;q0zttlbdWV>DBiwvQaa9}mzWK0LiPwenx`oi^gWL4@Xdjx5UqM2RyiOO=VI6(<wzZK3&+5`G%D|?-s!AwK%GL;qkuipIX?Xhu|}YQ;PcOO;Ff+c4T%K0nph=paXq%q{BZi(7IkT~CU_fn)!Qwjv-fgPAgm5U7b5@_3KMe+?~c%<lcwibbC<-zXt?^76|PuA+EsR1nEd;q2B$9Ap#6{g$l$97xxFM`l77AdOgvvl@f#fKKh*@L{b%$DjVQc+TJqabQ&ovgijf{7FM&}Gm5!=zhEZ+;QkC9i5Kg4*lVH!cO4wRCEZb#dI#|t|EyUOgFiZ_$3*(IX;>t#n@XWcr-=bj2Jr4uR=SZD_rV}*eIR4m=OE5p}f4){}O<h9D$jiw0ZSQaKZUJrX_8}Svx6Au^JzPkL?ps*%tVX7AFIL|fWFoN}o&VeI4;j6vjG`)4eyzUNnIlGaRJhjUV|%jyZ}lFO`<Ci9vnowGWzPH2H{<96wL7t#tnGIn_E?dB+x&1D+(2)L6vPlQpp0TK#|slfW3*7|r@K@4d8mF2l_qr0zHv&PqQ<AJHK5YUoMZ)~D@u76Zd^>N15@<YoMf1;oeTiO|1z9>5S6f~Uc>nEXGl<FMB^1G;EW6_)!?>JL)K74L-5+cmrp&9+ghj&f9-N$p<jEc*mLRRm}+xiJ!efrL@7Eq^VBJTE%zKD5lKgUlgcR;Rba5qw<pT%v^3QKmVSxsSC)^UW*wH}Z%2LcRNx7w)maTn;<0~U=(tSgQQuK9H&>t`f*o8TodNl^9;^B33Ezl^nt(vcpxdono>{ZcN(#H1n|RkTWHxv51F+t%-DC69*E12g2u@H>6wMgfhVJ~6SxFCx*|s}MSJJTO=xF-XltIHAGBR7Z=yPR|^*|>w=YC#U!c6^I+Gls>6(r3F9>+O~69=?B^-#n_&R~Djj18Z4%NA1~73hZ1W(1j*|B&KpGL|AG$6D#E6Tqi<i?1Zb?6XK2-FZx_`huquX>Yn`x`RHVBO2zur<=<1s}E|^e|V_Mwtqw@*#0BazXZggZaPwr^g|}y+m~cSqWi!dKq`_O=1?o2L)CWb^`(B*!z-4$i-c6|?WNPD>1%IEuQ;c}%(2FV%!44^_P0^`#kUcK2rUz~E-7=+Y#VCSrR%X3PUa;ZFb(3!Ro~mp2`E-Ih<j9uy&`(9T<a;3Q$a-%KUkJwy@Shq<$vQ9uXLHVg|9P=-V23}zaoPX&^v7kc?6aLMpdi5sOeC6$jV_+x6ysf{4*W>x|jEfp6|(lvvMw{f*haz?kg#zzm+T+jdhN>d4?8!(`kCgZ8TrN{A&>k3Vto_XguO>e()V>z7X5cs+AKGI<M-i{BSl5h=ym`81#S1ur>IG14sZTzHr^L4bp|e>q-)ig7{H1LeRr2Mc>9#a~HZ{iUl4>DN`c%t91#213HT1`br_0h4Ijv2M&=IKutwlX=%VJ0Uo$OmzJUT{<}f6GHl?q&z2DX46_6{p^WFVT|G>F)-3SH{a>%{qKLVqw=-81*vr1DewVBwvVjiYWRS%{XVO2kX-KQBBzwOGd__gx|BqvOdV1r?FW<m5)T$+^Rhjm@g$Kh`eFe`p@{Cxpj(Q+U#|te~KI~Feh;kWW1(<<wil$)}ENrZKdIJ?a`t_DYA~4h=1sd_be%hTU9fBur({ZVUgJ&`xHAB7tdO$m23c;EAbwMT)ui{BL$Z<Y`=svwy>YI(NI}C=<6ivYDppq6`w>DCgMvCE#^ccsOKD(Ttr@rl>0VxQ$oK>PH*XcCus&02U0R}4IhDCPRujel^&O=J-kMJ10Iq6#3Cfl!ZN&#~Av~j3Sp>TNnua`8hmTSKw5nwrHKc?7EoC)nAiE&6#0<j0!ywNaOuIKOfB_)!r_}Fr;57YO=*X~75u$a(K)G(X?^$0Ym;a%HgiqJ0#zIa!z+mNg)50^YBbKvySxg%Ab_$ZO^E~-7DRD$_i{w~ly+QEmSlK*WS>^DwHL;F^b`}a|J;|Okj(7_`=z9-!dlI;|RtesbvS{#!&h7+}lzEyL0{X;+?=8Eq%CBKw47K|d>qdIhj^}0Z_7EWmvB`qk=Xqau}F7;t8aMhKy5$Da5F<KHjNjfmnpTj2LdBbiisVeq;MA}uSp_tCtLRmcteL=VBgaV*uQ9%bu(mRh)?33FnAw6w{95P5iSH6jL6#3aid%nN}1D!4y=#-V)D;lh8@}`S?Deu?u3Gv3+U-+80Y=VzbAzQ^0vwOq?ipEgkraLPHdfg7q^{)BB_&%%So@1cMn81!h?uK&=Q+S|GhXLGFv5o(I83#vot{<+4@hM%i655vS6QHmcGFxDQoajm(D~Fk!nFv<U31BZ{Sp2U*<;=0MPa{ogLwxl;RBRu^G%a8?2j~uPg6`Q&D1%sz#|jUK;DWfG3`?Y8qpWm{y6%Q=D9_#BLt~Sc;_Ve8umgC{;t`QB1}1T%LC7~nrflx=7J?cFy9{%FWFA#9f{u&|<1FpJRe#K!HC=K%N!TIMqBlXxgv4Sh1_1F>ZU5$Nka6^pVC9re&+WY_3l1rV{rITvIWd#e$i_0S=}^9rMcN942m3q*FUCxUo@1-$HEslEg)vjPv0~<U_c8-x(p--^c@7M4?z&_YKk2qRpD1DQd{rsvY)^6(z~5*>aUcx?efhO*RcI+Ut<I8n5JST6sVeXPs+4pzr~UF7jwTscy69eH0q|^jy$IywcQ{tc&chWncKs<3j7>RlUrF@(2b=rHQ;$1Gm@0n-kzYb0_R%Dfak?Ns?r|>|G|R9gXJ63Q)z=JvjWNjrcOAYatM}=+&wLhel591BaMDmMS%J(xhsez;)C0<y)JL@YNuV@~i~aXOa9sw8iXNM5652LO1qzft1x9<n&;R_;^>AO|tj)RU%+;Lo*jiQP5S6r`RvJ<2lM7^}Az@FwAbxB<wf%*{T5-RG3U6wc17=iv4m)Zc<xpP~k<SqxL!!+bmWv!Qk<vez_rn-Np^6(_A_)p6=vgDJ)XT4D91qo-I^&Y1LiG9k26A&MGYvT>UfA4kya%AMpyqjvLO?hm5#+57HsDdlmx(X%zgvN7Z**1afUGVgbvc9UB*w4msJ#WUM2ki&OdQNR03zr<1~^(F{x~4^gi02BSTe&gsoawd8c5Vas6Pga<Zz*DxE}na0QeH$%a~791=1T3xk69Y610?7KR$3Tql`L=)QoG+B<X_jg3iurl19i<><A*9r|WR<9>*2|nV#-klqoLM5t^27553Cayg+{VeB)Q3qIoY{s>PFPd5$3BDIn?nEgLX->H}Cd-+DVT4czIXo;bCyqb7A}^(OookxtvvY=v2_Z=f6pE7*mYq44p+!Gp4W%V~c@)Kw5W8+B6Za(a&b1|c<HrT6?%9^5q6<3CtFV$1^Yck9R-2OBedx!l^u&679%Tw4<#LzZCXW8g|wWAk^nB&Hz(<e(h>>iWnj&Y8gI39vbr++acA;X1tComoVP$E`^Ts}s>s3JUe<FY*rMf23{5fEU7k)oP*!%3U?fQXPM?JE&=y=}T=d^ziT|BZa}^R1%UTWh70m)leQ+m5~ln2+PUt<-Gh7`^bL+U<>~98Phrxw3|)EOg4!XQ-<;xM_!u-0sv{nQ}6ngKPa`S0CG<wK76x!CZ&TinA<nRI;7V`jyl|QgAX?~5)W3>6M$g6#Ia<F7GyWcAJ~p}@S}dI>~Y4pOxkvF(lJklCgKv1u?u097VK3<0CamC5khQjo}784NmbZuYAF>il<xLHaB!OD>25x<1AVwk3xyJ%Xl}|0mKB!<9_Dl)JUo;ilX9o#b+m#;XX^xM4ToU*x_h#^>FV9jktEHIB*9b5;PH(kgdaSp8G|UTH>(2kIVinGa4g%2ON1DJun(UUa5Xh<{3?k#I&yOpH@#v+Pd0`((fuYwnu}aQy_*L{{(~~{0>Yhxe*iyy>#z6nW(s0BZ%bM%>K2jME-JZ07k(Bl79s)XY>f5Cb9CMM1bNY$(;pyyIN1Q<We*{7I$2038_l-+bUw<Fvg(e~!TK`_d#elDK}KSmL`*gl;kR@GaiaYb>2KMg+8v_?wR^~^pv5Wo0N^(z-Ct3Pv_2wV!N-7XRfF!2{qM4$v#hsp0N{4tLlpVaFr9q$R#H_J+HVwl-y;Eq$3Ptv%6`py%wYvyf_7#^+Ca!}OeHbbAR&z_TCe(jJbe%<C56qtNstkMMhGc`w^Wh5r^xepRakF~cHBM?{~IF|>5q}8QM=nJYjEK%Bb9q&2)&#=a*|Y$>4aWt<K9KM;7lSuh(V^fvWg7DDQ<grF7O&m?wrOZ7dDgz0tG2X6n+*olbj(CoHZ=v2>8N|M)Dko=8vv-dtjq9#DV6t596p|YYObh|B|z=3!--AZ`9ggbJPGn&HpGI!13SP#~ro}F&yw^!LGEYJ3+@Hq4{*swBWHk2IqxV^|+mEv09fcKZqCAsSZzhkAfYWOlECBHZ6VNA$!XRpoGgv#xRBRNdU3zJ`)Zd?{!qu6HX7!RPW#}nSMT4g<;l?*1#K`-aqUBLK9&1!lcg&%2B72UO_(G3s|t6Cid016<#k)u;^Uym<RVMvVx83c5rh&aP(nX5d_E5PiuWXAQ-nhnBw!DWSCzGX)WnlHDBG`>AeY2GB?o@r%u9ysv_6Bzt*SU2(i5c-2%svG(DXIU;>MY2jaRx+I98;gKtgPkxd<%Z|QK14fh;KvzO5wen-iYQBWv7-Sn-H4vp=aFVMZpEJ2TG!c|VFP&4s!FYdc2Fe*LTMxWVartJOa%08Yg%rD#6u@Yvwg|V^6Y-QH#ej1l`F~+cG)3mHTyU1sr7Z6^TgT>K%6>65NW~~XRJc<S=@P<yr4i0MV(<6T?OYbu#+2>==UDm^CvXVlqm6b)}k0UGI<bhAijEiD7_8br;g!O__Rd|P@qHNeW!<|Go4MczQ!BIv4Ss_`TA8^Ta0=tOlFwe&*kV<v?X7o5c`RVl@41g=(O`4$sO*eJ6dC8r6vCkM10F<>_ZLV^(BE7L_k<_TLx1+~NhtxI9p=Pc?mq(I4OYtR&0CY;p-t@^iFQP;I{>?iavrapd*Q3SlWbb1~Y0Mv*NW2)h-ekud9nezIY|W88gfhNBJ?2Y5afiJ^N&oaLY#q1L#ZR{^`ZlMuI12-2ltwlS7?P<v2_?rfqm9QQ#F>f<f3dbrXgt(6OU3}6%sTQx;h9v@;8-Kmh~b8Ok#GNXAl5QSh9Bi9TGfUlSN1WUS1+7Ze@)^VHo(>U^acZqm^1z@o6xYPQYdsO?@ufqt;EZ<KtZ*!Y5N#lV?eBO++s{QBf?q>T&c{PTDk~MIRN_hOslP6RR8?R0~Rh#M+0Va%kMpdLTGLegJ>!yf|(;PzY8SY>Z8gbKI|u<-pqMwbq9!?gfiNRkYPQJJ&4n>#>;1ts1(C<cq=Qwvkb5(_1GS#azJyNE2$<c>;EUZOQbVD6f`TKtID);2W0jxk4P+6*B4XAZ(!BwMHkbcUTP`Eu_q~_R+sbFUa<tORdCYd)`8@{3LwvLkvkSHYq8gMN==sWcoI+R>)uM%&k5REW;-?lSY3uZCXG%RsGE2*r^hPrpmDMD=M#Vd-&Ywiu<3|`OUfacc*h-<4Kzimi>f-#U$)-Zz;gw?SK2vB`?~`e#Fa*ce}I;y?*XX_&M{}4_)#az4tZ6)I+hR~HNL3y(XQ#FU;-P8snBD%uvYMhdV}OIokYfmgLK+!-b#xsa4;x0NETe&#-dQRu#Fc$(@FwYI9g?owZR*J_)V{jx}I`7=TFe3Sw^!S)(p5+@=nK<HmJrQ#&dv}jXpR!u~#Ih){V%?a3_!cm%uA7KCrFi1U|2yCDz<|XpHN$yz}%OyrKp&(OJEmYz~*Fs4d2|4Hs*xjH2&#Fj|%oPlA*83b9DsIs`M5nb=cYYv}9MTV~yN%3w-C|3d~^#vW034#upc6)`LrvoL0vD&rhC18SPg*p&vtn!&F{P_rhjwOGkD3n-!>gAN(N66AEC1G%h3lEYx<3#9EH55v@`5BuO@h+0dN@D4*IDH%yx=V<%q(P-OpKA0yty)^&^A{;-666HxuJW)i5OemWy#W3jHD?>6sJAL>;Y-<yIc*6O27&)%}fI-AF<A-u-)KK^ePSu99{W2crw84}?R}m6gh;x!{L?Hm(;r$TQ<&-`#(O2llM1ZVdy_|O_)z*W1QY$i_L;Hgn?)qM}2~w>FhbAm21D1>B(n4y4He_dtyq})UqdIuEP3eIpAT-ZH@uSm2PyTIn?}e)Ra+Fm-xqrm8K6nJAt0eV+E7*jR%YVrLSE@e}AWLM#0JHFZ-c1^z=n=bwOTbT*Hcj+M%wV7VKK(F>f+s2`TbZ}~$-{{%-fVV_8xbf)VLpN<xC86dQS{$LBqRm+h+yk=S```$1#kty4rrzlDg={HsI#dq3+(XUXa_$t)P{0;s0~lt3`nYwIuSXe)=$cb)l+E{Z_aZKO7kPQgkG72ZR7X^oV9#PcPR#n-H=9lTa?TFi5@A7VwT1CY7|JftR~h~Co`<gzpQ;^VP|To*BEut=2BSuorLJ#?3fDHW}sOrz%E;Z&a{AQRxS6hU49O=)A^4>=$L<ID7*5Mf8C^WW6uuo6F<)u(jhU}^GAo{qH8T}68Ymy*i5She<zL8m0fD?1R_YD_=IamG1tHYL<P8`R34SM7MRyCjDcSY9RRgwnP6xX{iE&>8~_@oJL^7nNe(2UlzT<PA7i-<FeTL|s-e*BreBVbiC|E$loHWa{_sG0782f@*&A+Nv_3X3#%!~?%m50{#9z#N(bJDymt6Gy#B*45p@-5MY8YeUD-&FBxlf6YRhYil0Dh>z!^KcUf~2RK<T0<jsffSy@?~zR$}7$%G;Qg;IU(3y(V71boD+smD&803AEE1R{|Rp!?D$a)(ehkACGPW6stL3bpaX*Jp!7oIs%YceNo?@`T%Du#7Q8K2KdWCt^n>A60T4pOq^KtkBX8-glv*@`#v7l}Gwj0QmG<A_iiaJ+0`n%|h}RG)`B}^n7^g_LZse{coHw_trnOCIF-TZTis1d10smv@>i*DZMxX%-gCw1tUD3u71}fP{<m=i1c7J#D(J81#N>?MExb;e=SyY=5E03hg0f%PH;wwxau=Y7$?)hJhUX`oAOqU4TrG&-7{c{Cf=Hgi(xpXV*+RU+5Wxk?1tbOn-jwZ=_dYLbsA_MH3Ne@r-zU#e!$f3XyV<ND$ma(AUTzPBz-D#9yyzGQnmY{tE086E#^7uxV2P<?zZY|Z^cfeV9u0Vo_>9F!reX{`cWyl><t1bLA_zDB`LnqUPE@Ks_PzuD><Tac%xT7Vrm=SRS{S2!ZMhK<m2acRQuQ7`eEP+Q_<Y3vGH<k^F9;IH4hFBLV6$Z&}tti>M`esq+kpc;Za{Jd@pBFi#y+Z6|t##}lCMCQm0pK`p9p2t^Pv>;Y0N?X}>$Ws+kPMN4c@{Hf*CAvXDCoB>X<#E>jOG$ybqo>v7-6hx+`YQf7Vk_`7aWs+YyS+nUy92LVOr`HY$^!oE>|*93%&*Zt@(>LaEsjw3><ANA7SKvw;NYAxZR^GM6Vel#CTIIx=Vp7+)7rFGo}VMJ;YdBx99}ci{$!nH)XgJ1PT4ZBWb!9E>+_nO(}hd!9>8cE$DFKHrf`k;U{1AhN5Z!6E;*So9Unc(JsKx5DSBs0F-j)ZghEU)T7XG`#Zl38s|X?JZdox2<AmA69#>%u8S@yHE7@^7LSUNY$3vvl5e+wb`$p+VS>HQl}kJE77rj7`6EeyPb%`2pT;5uz5ZM~Cu$|P0eX%Mo5_APnQShztX8dR5&lLj#{YgbU<i{>m5U7&q7Ny@Aa*nW2I`nUBkCtb<x_E^8_vVS1ei$lpq;Gmt>qZ4!F98Qn}r7`kzMFPXb{`c^39HL8(!(g8(ol%5DhwBVMU-77TPNT>oy0!aYwoD_>4km)0%uga;^x-)3nKi1koy6Drg5Kdat5IAcC>487w?<{&2&}RTsyUtuEZtdbKIpthEM@k_a{^%#<>y<X-`?mv8gsYhNnZOJplt+%VidfK@CP#Rz%{Q4cGVl5E#tjaZq9f>?-|W<HtxfXennYTbx79N|o*lRRlQJ}VtufK9yQp`4RYilta&b2UG7pAz@MOFd*DJ=6_tO^85IIpmp7V$jMd7bNx>yg7BlzkZ_mS`5l?Akn;CG~S*eW2)HMtdIB^L<|PZ6zs>v5EGFTiCu2S@DhDelaj!SIH(ET+R%E_CMG9ZSCYP_s4`hqezh%NqsJDP=p+&g3-QKJBcebBW=cQQ472ZblwG_04SF^0t?OH%#^SCprEc#hBg|9YySbHWInd`wKL+?1#rG&5b%|tqqJDa=DzCpj256^=pZwbnM%hgo9E^21jV%sj-he&7&tcEFINm`agc0qde2hlP7)d2TW7s>m;p`zbN+c**s9L#KB%C=Ht=UvEbR-$%OO*mkXHt>H;<Jjyw^yt*=%)@8W1r-Gg6s{(%&iUZ8CGRJ&}M5Dcc_AWC!<zP*9h;mt@88?mnx)pQvMj{6InnRbMJ#=Y2S#w&m6I*cexN!e)MGM{L4`W?D*C7^?3n28Q@&%0}csJMRNez++tp1qP}<FJo<IUF)V;MbE~8~?w23dyjbETK}aPpDv<?YxLWD0?2GCk(RdxGeyqJ=GU32b7YUt{z0lp>Gh_>PKFmg~65^W;9?RZuc{gEy5^V*8<j<QS=`l$RI5+wUk#2KU8$vTKa9Q-b!M-n-#^dXnJnKy8XI*ohe#lwrm14#w;vp1*#L5^-v6`kfJvVJ>r`VZ{VSCykDG#+508i+qB=aOx2jF^E$!a?bqxglGe$~$EX1L~VG+vi@wNj|Z^vMCS=>gU6y?XTMjH#lyb}Ja@Kp}Dw;Or@x(je!U1o5~+T=Fn4Qu&l4U?lo*wNal-o;XXE*?>;SX<uJ?%_kL&fO|E%Mwlmeol)W%A1iW;90J4F)P&SwsT3_OQk55S;%nkdGTc%j5k$)N*7gJcSS6*jPWQ9>llt9~y~~8<qgdwJ$R;HYx!`mJi;sBhWtN_3Uscl4hIB)w3?cw$I?kyf`QL}%R~yygYYsbEpEu)B%>pAFup8|zR-l^`id|<nI-J7<eDhZIj5hF)w%u~F%2@M8Dzi3fPBI|r<P?qw`g&(ps&eKF(C|YUa}CXAk9~EKHCF;q4ykDeajl_qurGdSc-$goFVD6JbQHls?t()NVc9YOVJtZU)?Tu@NbfLj*@tH$t79~s6=6$b6TIBENKf^>c$YdN06p6XYf@LCT~DF})W}Q?xM@0qByV)}AQgb1Ag8CgqiLrw*W5!}BrxpMu4c7H!Y=sDFGNkO<oEz~BX~9-lhOeIoc)NHo|_Bwyrb&c;BQMJ5Ft@{3BYKwFre{{6#$r-!%a5XdlPxzE-9eIUjRsO5N7~u0B8VH<G8k(Vp3j2?wk#pR9${W`4S2|*^Cj|e9>caT`_!I!McZ2JnA4)9Cd!L<AEACpQX1bVXi5`W#lI>vMJLX)wG|bJk}F9Kan-DBji8bc<~ueI=4p&yLOAX(u7R3aEm%E_*CJGE5Du*V;q7%i=<~;QCc3%S<&-Yy_HtgtmZIkksOo%uGoiacD>)%N@%$7gdQBvNyqy3owO6Bhe{NJsCmXE%d;VWOC*>IZRLGTj9gZ*=aeuc)-0|pLwlnU+Y)Vjdupxn?-?YS0b6tJu}r5Upj%5R#gwaWj87TtcB{A3vDIE86d&hyx$MIAoYuuUIeN>zO9BH12N3|D08;$40qD~qfIf}zA;{TFSkcq+B#g{5CM$*3^n0Z^o}vk(MSC5nRWj{~ZPla_W;rFTSC_|iYN!~Ct=t1d2;Ob`q}u2Kq*u$hZx|E9y4_C0NHj5PU(A5aO$D-&?bWt+d1O`FDB-M~xY7_q3U2AX#;qEOY4^TzeJLpL9s+GV_EurpG`rgQ6W`YAMTl&AQ@9$pqBLue!2yf=sI;42HG%?T000aO2!+HF(rh-D0mPWz2h>0d7K@W4mcSKJLf9AtjsOe*002k;0#yvU$|>tOcBVewlnQ~u65VlUsN4*J(I!{81q2o_PDv3sOli=F0l8gPgo#Ti>tUr83{5TS)yxiblNf*yJ`0s*xHRam+aJ|#7jI&?yxqHWTQZOz*41)kBZs}vvZAS!n=NLlgUf}&Per{Av4Gbd0SX6w^)#SZY7*Mzd&K_v2ROXLot-*~fa2e|tr5)E&hPx1=5;mNE9AbJ8=qsHM`Piv0<l%Y3H>Q_^I4}j_Ng9%4Vn-Ih{<A|*|iTQiwHO@W|o$?b(V$wgO-3DUAme5+DZ~A?wU_X6;zVytC+=XwdDmb>Lpm}uK*u6OahIK<^4?l>0Ka1p8v_&FRTd1GQ&Xx?1wd=<R0;{;I4j?WkKr*Y_pu5oN%(u3%W9^q_pTd(vkhRolvCM)n<m?_)o=NGIMHRJ+2XxupWE8@y2T^DvsCgK;5;@w}RN#F4Ap;7+Ve4e;38xif0c00H^;0Yeq1|RJ7ZKpFy!4t_B)AX}rqH<sJmmUj%VwC*bkRT*lbQ`Zlu;wDu*JlRzC~K39|8Z&UBtANmHzFj(T=5J4JQX-4|@Bg`YwW0HF|a(c?2+`?g>)xcekqLicJQb_ha@HmA?Kx7sd1d5x@Qze`uZQNCopi_8>f}!QZZPvZ86%mF>4Vb__6yM|0(l4?=+NjfKpjrhT{m)MgeS|3$OtON?#bAMUu<<|oB7x-x6Ez=FF2P(o?TScS8E$?I6S7eU+5~|`Qf*xwcDUVRtM<!1QE|2ePm&b@xTGQ<XPAvSOWuqu`Ve@@i0eOy-a7&-Ow|y)cTX63uX7sl;oQv*e;ttxQ41C<-(zlxHl$h}7_E`t04u(_?y_o#>Lky3%_sH@vI{F5vHAODVX-x@u6bNo)ibS?KEEX>QN~S;wFyQwDB>f8+_VFG182f53AD_Q7}lySzv938IMonm+LW!s`DE=ZZF0UZGu8CoCcp#9za08&w=;f%>H&w5@$;M?c~qwIj6+JfwJPoRnTsWE>2%n&u(6v}p(cNQkjt<olYGr0nul-q327p+!0g^%-+oWgI07*7;kShL#lo;F&+jK<2B_7DYNIvx>Ow5yl<bCIbpYoR?e_te&$V4gf9E}ND*&}bvp>~=L<_+YqN6d+G@q1en3<8MbZO9*1<bO>WI6rce+FeFXUKo$xz_cpQi5h;U?EaOE+GrjEot<~o8*ut;9bSII0eakx}vJ`Y^CVjn_aL(wy;PERv%@Ufn%uu%hAzf0)TJi8+hpdcnOzR;zC;+fWZYvNApOZ`qsS-;2eIplv&)WEyrHoqNb=>a$Q-iK*Io6XR(d%W+b66-u}TOC^pP_pqoyM<CK*%uSsX`X-`+;?|J7~O58x6<O;}A3UT9hV?eJ&Nn*3vGJO5dWkK4(!=Nr`2RySIvAKJMzHwKYRR#p^4gG~*8E0FrciQt0kS(f&0)R8^B~fWC941u`1GUGGD%c0<UG_Gp<q-DyNLuX6AQmveDN>a+lvczC#lZX!KG0BGm~|1wN=qJvM;_{x;|DZniikW5Ig^-k38V!_3EZMPNLkZT2a7mOijnORa^-Gp_v`r8T#N2Ih3ktdx|2gt3`s4$4<Z$g8mkpVyRAIwFG9~vGyOrV4A&E$aT`D}mrtvy3xFrrm3*cX>j!fp7~U>SJ$A9Dd|-0Sse>@oFby+#Ey6uf7W_*js*Pj0-A~v^)npU<Uq_YoKi<{L4pVmNiGS2~tDzBH6Ir#!;bXs}<Q&CA8aMzjHQ;z?Xuky#Jdc74`yYLGo#Q8}Ppx|e8Fbzo3K4n$uH`CX;O?3Sl)w*aGw1xXe}1GE0^eeFc9+~g>gNKiv|oochz&NfS?XDbDOFr$T(W;6h0h@0#Rb?{hqb0yPo#|za+UG?2&r0psza`{`{+Y<PP@1hm)hMp&T6gEuvf06woMijN@t#~9BP_h?3ul2lNAgW^8J)p?0HxDQ`YgzbcWoel>MW|xbpQI+J>W~=gs%9rt*NEVw<Rc^F+<(V<U7a$twQTMvo>iFgaP7w}D*PBP|jjjFCp$|HHM|m_!@hH&|BI!qx2{=oXNDJ=M}i7`4V=XiC5fqcCYjG7)k34(1}DwYqI`juVc0EV3D19aO=fp`dNqW-?}vsX1(0w1vw0kcIT)KXK5rJai5?ht*NRk<E(z8tI+T5O%OI600Vd%Ik>-NuM-nwIE~Ls(uqJvuIK=n)CvUH16SvC|=gapDJTVcj>wE8aHM^>~xi$E7z?80dlR_g;ee29|K}kV;T6zzF;bu!YETSiBZF5FG%;qFlyxzAUo-qT}bux%nF3NsBiqZNf>pSO>%VwH7GR_S=TiW^%`?zG{9FwVyLuv8QAi$7N!Np1g4n+mW=jo*9q`e3t6^WISR@KxW>qiD#LKS>u=DIFfvdZp+2CW2MiJEW%GtWbyw{{VQl(mQnJHh@07b#n#x~ti^L$!V{>erdLh@hZo?tvIMxg=lZK(d=km$9U&v-Jc6-^}>{^ry1lgRH|I_;6MwUt2=7#m!Rr_bb&A(L-?6#Km2odO@D(!lu^>2X6<t=s{){J6SXMZ!pZhsLGio(6!;d_B$pSji*Lv%8UU6-?}x6NDwA&;L=LUh&Z)a-`CRE$F5aypb`<w5ia75&x;Qk-kFhynUk6{AAW1MW%hqPV=V@@oy>4BC>|TYd}xZ<k((O-{_(U+BU+!aR)vI{*0vstV!WbMv=6y~!BJQ>L@uQ>108Vv0>GX;iE}0n7J=7F!@TlGhRr8Sem-5_h)MXeq!f56-4B$u`P_n`sG<_z2@+rT^xZr=DE7{gV?OiV>L;Ckek$*gPr3rU2`M7ZBi~UrWAFZp3i2H&{vC8|skpitsZyX>3Ykc$pq85ILFd(lD;L`&XV-@^cKpSiUz}u!Ql8gk7She63`3-Y8C<Dg8uID`44U7VYc9UaTdy%Q1AYhf`8flJT@CVLKA#fAlPX$8-yNK?Xf~qj-Cu$5muvCYA9*ne}-VFK3$0zqz){$fI$JT4=;$m(eaJqk87<0#~|K=3ARJbjZbkPL={U7+6cKD{^bNuCRrUj%)tSn*v@~{qmo1a$-uMKv9BzgBnSS<)hwvj7;?VGU_p~@r^(7aEg=HU?p4M{DOe#8r7Rr2IRCcdSJ?CA|mJM8isaz8e&OQ;_Tc$H+25KcO21jfklZulu5EuKJ<v$`gM&?QQPVxBKMlA&L~P$ReVpMIf#Ak)f|Zsz%hC?LEv`G4uYZJkb{J!ljvY`JeF{5qFizS6f5p`limD*x-0(a5TgYAgui8+xT$&S0KoqKv%bN7IOg|Zq51+Bg<h~ZR9+1Zi3W(a1_t)TY@~LBU-mkXz6c<B^h(7Yx#6)0b0$Hr+e(ymPH}ZowRyHBDRSmYtjis>|C!(r4pAO9mbs&u^rmArKRP^fg0V_}3alZqd*0xzmcM#FE{2$KsxwW*Fo~sIy3p)S_EvLJ2Pv-Msww^<R5>0DWJnc3%~v0K%@DnHa--U~<-qoz96|Ja!t&)b!(&pJuMpXWUw}?@2cv?;{Ast|qaYuN^ify7V(UnjpYom!+O#3)rX5wSFV80s&IOc;fEs;2K>K*mgvXha6!|$4LGxA4v;91t_%{v0hH@H+k6J;}$(vNsXIefKNqrw^m_cC3jJy5Qx(=n&4b1>ocKqFqo)%<NQJeJPyj4&DBC3%cuguT`DHgJD4h}9%(#h^w(ju>8UIy;~$thZ%W8P8W<*ex?-ic8zeVC-KBvXyQ*|rw-(Z$;*T6aUuE;P!BVDc5j2Rfjp&aj0FhF{d+O0u#D2p1f`K$>oE>oXA=ZR{zTl-?8*ad5>{$QeqQQi)RPSvkNdGRz>zk8!FRyGfwZ9%g1@R{aV&80|2pYIc(R77L)43(f9@Is)U@0bvA?0KFopS41?Mz%IJphOz%0_bs@AWrGf=Z+4(vnHkD>wSAC(<s&6hec-B&Uv<bFhNHZjzO2(!%zwQY+hYbbOFvT;{>AiVIP2opa{o1~<P$o*5#AE#E37&9o~l{5_E(bL&iPN6MIRFbvS-0@9E_mQXkaXz;x-czT`pn%E7S%re{6iH5ovrd|J6b`W(Wi*#d2C;9BEDLN_!p-6nsnO$AGB;_t)aD1=*ZFP~a(~6y+4Zck)shQi`>pQQiDp#_Ry93%emPL9iHR+LmxE-o@aB3S?sfvAU)t@_~tf4wdEPR@Sgcy-NLM0!{}$LvCDyD8!s6wKy;|9SuI8%=en5Y*`1+l^Y0+uKSy{xj0u7g1L;+^KR%<<);LTHw6<qbdjG@;A{rs`hj*%#?3w5uj4%TwS)oj9b~6QhfQTX9yuoBx(*#M$q!RTf+RTY!IqKZEsMq|8-7`z(u#*#vN>A4bi1!daWBlYH$FY2J*KDQCMHGN1kSh$0QbTfx_P5!@--BFZ4!DAob;wsk(X)&Z5<!<KlK6nmYv%>pV)p<JVUE~VNdY7$KmcaldUn-*7Jpd^4@f!uDVf6YGm?TCr4#1b6&@6kAUl%fH9aAa^Zq}uU6zy<c5HR_IWVDUnjl;I!>5Q&W?OY@fT09=T<ublaLr`<lKJmCC>tBbxxv(DQ9~#00}k-w;x_=K9uF$#U%E~BN4~5Nex8^d%G@@q7Zj1ZKHH<O*VemE7J+wN(NbM<KeC2QnWzkVH0Hw3<^P_Q0oNXp8H!;l<!al*Uvfo($bvek3T70Wnpc^?AvwyHKE3qbtVpJx$6Y7mveMatOzGNKPxDA5rW4O{hn%==cS!pJUQ<<yEVKz@s_1WS@wkzc_i)0fox(CB6^=9ArCHvV~HXpQX{S~HKt8W6eH{#E?zdS74>vo8VKdzGIYr0$ux|g3f;^R8V{pvELa^wz&Jo-lO3BIKgW<+V^x?pBWo}9PeL>KPB4v4p3XaPZcfYLfVmuT@B(J76S<3x$QH@6R1k{0gvPGBc?v<fagvlZy#UO@b$5Y>Ka7?+3@Qw#J~`DHJbo~G@kPI92Fns`n8I)zdJV@&-d9pc9!0<D{jNx~k1F_LJ3SU$=Jfm34;oB{NNQi)H9PdT#!JjTFIrt{o)n0~3?<muGb3f}1_Glocv(k?`TBudQVL;gZQLA2v>>`rr)}_-n`g-2eh8_K>Yy+IVA8A77g{f>jxbiNe_XV&<!T|05hCU3Zm8Q~dlxT#qZ)1H&cK2rJk01l0*n<ir<06bju+5`0whT(34)z(liRY1VJ3cheesD6kDLd`A4pzY6vY)2<QB4+!vqkpaki>=P0{<*{7L~k+w+K6yt(+tw5*j6WlMZhKwk7Us}g=nKWX%Oc9gQ5KFL@qQj%qoo7n@Vp0nPe6m3QiCF}#c?2H8aj}Dyx=o`D0Kkd=Va4QI4)Ww4Q;4BK_euOa+NX{*#b*w3;y~cyR2I;NP0N+dG>A?linFS6U-14-q*eE55FTo9XzO8|>BDo?&Bf7ePdn7Nkwzmx$*DVP2vYWli6J`$g#9Y*bU6vM-;inNnD&+<@vT_7r^wmq6XO*GCD~@m*@sZbesOM8K?oUf~`=l*eauQpA>A_M6n?IGWc0{T`MIUm6LsE5|4APCpC*r7#w)%~OWgH@%euG#cX&e*aB|YZ7@b)KuW|LDq6NTO44|!UciV4Lfn;y(5Bs_Kh$sSRQ>gw<^)M~M)Wmu=YLXw97d;GnM;c=L>lOzdCwF=l2LnKvyQtDjWPZ!fpvYNxLbNe3uiFO_y4^SRcjWGUSXCEI7Jr*}L@>X1h>g?s*n`!ext|j!ftKGiqKq*rLQib7=vr{IhmUM~MHN{u{%sj%IWh1E_aiZ={S%eku2u_^bQ#+qaGN3WEcPi9YPpTg8KGSY6r!@s;HHvQ*2zV8jx<Zpky_|Hnjd&GFx!F@P_zEZYaU%sv3=DDrM{Xtg_Wor<zErD+x20&6h)U2-{U2^pu5tCh9_k;l*(jMQIBSLzK>#zq#X-}hmAdr=s+*oUSodQ|@Xewh9-*k*VjGlfX!@Y`K)_F$Qrotp=BwW|E}odQr3!~xVlW0yj?yKZz`Y4^o(;7##n6?-0pNYOlIF)cqX8QaX;CS=yCFj@llD#RRAJ3KR(~z&IaYFt+XdqLnPtCuX}DaoYogcj5O&3N(u=uTWWT((K7~fh@e8LLtmE~7eT9$2V81YDzH53)OfYEUo#Ud^!r*bqB4lv-D8Q@Di0^Zl9vwNUZ1mKKw_b(~q4d)DJWAEuj7s`03dzWKf0UPX;^g0(aRUm#KIi&=c=)kqOH=QqGKG!)`1MN;zANiDBZqPFqau;C!*Rv<a@8+Ui=1?Hiuv=DH-LdBBT66zCXQW34N0Z7f9S0QAo_n8fsuMqbk2!hZ~-IiTJZ5rD2t3^j3Z$HX+HEQoU%m&uwm^DI$WNUSx|LkZTN&jV0Bbpa$oJ-;_5*Sxu3b2V4&rni&~+pOx~m{xx4V;>6#&O@PUwzflQeicQ^4p^&m-p;eNi!xKr0|8g--5X@dUY`YO6eHux(r4^VNCJ+y=;SkIKitB$4W=emGA4PFfiNl?)abo50TH0ybBkQOxg%xUuwI$sy8uA!(PK5})aao95%y26gK?`mlD>`@90-vc*SKTmQ}2WHHz{8wdzqx|72@jp8orKvW|lwRXFXZJ3Sh5`jY{)k&@jCK79wU5OoEPfApzS`ZAUt(CB*2B*14U2%QMQ}`rw`F)_|L~rn<YFizicY4Ao_sZ-hH)%1_oT-2nP^ElHX}#<Y?BY8w>2ekXe=&G?b6tk1Y*x5r4xSV4_$=G^EQirTodiEp<D=T8=Pyc596f1!6&9Y>5;u<>$p%jr^X0BMdfK_9o@%US}P&{$k>HV&q>I&?mPjUVi@`(P|HZ+8-sMx8xgxS*KQ~ik29^cm6PbGbxKYZz!k*BL$xvJ5QsB&FqQUpg><BB3kf(v%%v1;>C|RhT}y3i4`IdZ+NP5z4aHn7rqU&JN$f3QU=8(ue`7rZa*aAR=!RO;ohXng1Re7kS26Os!I-3^8I?4h#K&~20y);JK!9mVWY8<y7or3^(I=ECyEwgo1z)U9YgU?AJzrglZat}jZBVi-n6&F2o+}^)HP%cD5n~@EHP5+aoC`A8`zEjo8R{n?9Rhum4Qh5ACyl>Dscb%wG;*IS+C9a>$AHn{BE}kL{ArZ~xp63h|9dmRHog9a$Eyst<jEG$88GW6*)@9gr2rr*MoYtV<^dZ!ir`m@)y&$GcRMH|R893Q+MKViGIY-qF5xhmU}j*TU;t9_ZFtR04Z+A`*awOSpnkX};t0v>{WmJCtqA4U=ZVu2vS7Yp)Wo_R1v!+@D~yP=*BC1X{y^w^f#Vf20PPszWe_`Q<==%e*rwm)#tuZg+>nLrE)F6Q*_BK*kcZ@-a)*{Bs=WANlk>Yt3lSKHIMnD{7Xdag6Vbk3N_O?mI5*n(*h^gD7y+(;W0#*Ayp#7i8c1H?+(l3oQg3Q6oqm_{vL|CiXqk@lJW%&ftck*wqeiyewa<PH6Pym1^J?Jt=Am4~NFCK_Z2{RHBQzIaA4T9z7kE{)x-4LXTnzG#8|Lhtx<og3DF~a{@VMO@DglZ(@3)6iBO8G#PHKavysG6)401;hHI&XXsw==tb^<>gdE{acd^;s~*-n0)r?}asr-T+oa0~@>I;C*PmdM6bZ)}_pr}zeSHcCnDdNDqB8*@o>Q<A&DpOm(C)YtVcPHO(^K5aC*gzXTE2TMnkN@-v~u)oI1N)5;ClgR9fqey|1@={Gyb^shzIKW{!ZuHF9k<`>EUz=&*qg-1Kz#K58fJ(~3_wWZMX%ll))0i?x0=~Ag!2kbBWmw7&_}dTwMe49TL~Op4hUs{FhzH|Zf$&<<|J=-9$vzx72DChDF*FrqkWI(JXoj5~>V!}Xny9>0`mEkvP#V@?zsZix4XtiIr?EuuGb(78Ey329UbbA;cx9P|q_@t07C;~?brCBgPgNn8xd6*CTMptbVF45&PQb)|4uvStM4fIHPT0jWji|@W05LkvrU+^ZeS599ng$`uCiERM$Qeu4010|i!6#~0cJRoYYdNFvNH}@SltQ<;vLBnKRYK#>cs0#v=E_Jkrf<)gy!2CMO(|S?mDIpW?gf|!iNgDHbdzoeYh<FB?<gdmOD6YRXOQ{OW|}35Iz{A3Bka{07DJxQokJr=gZ5sQlwZ-hJU6`moc9nx!l^JrNeu4Kd@LMMqZ$S#x&8CW>y73m{0au`i{;go6kFKQH&ZcemN5%6*!V|`PF`+}KGrrf#Af>*6vi`Ctn@;>BI9g8OW6MH=nfBBc-hf#+FiSwK9&5%<sFahj-9b6V--AQrdq+-@FWvu@*8|xP2S<2A=i^>tt8#D0G;|aQ04?7E}u?CTp+Gew^uP#DEN9SBFSs$DN^_o=TV|w<BXWXc?8P}iLD*Vzeo5(LP8yu07E0r$b<5UdIZZgjSAGNbMqpJ+*<zUfIjOdK-T%8!QM9%>}#BgV@X?j_{cK8-n?dj5r2D4?(}j`5mwh`-;*c)fxPcW-gF@{7=7{GD9Nk^YaTk;n^)CLNB#Yr|J4hEKnaDT98-q{c@ZBCQqc*7e<$RpmYi&OkVahEcBWh*?6}aFJKD4ethdWoec<}FbnNi@K&z0qU}vrdNYv+o8MNhPX=LzvYsVL>whe&h@)D;;AS0Ig`~m->AWn)18^(7ASaK;^ilIG9;{)wh;2=0JlX7r{!co(jfi##i0~9(BR_yDUk;G7o`E3b9KK+8h*UH1Bum$8^V_IruYW{>+k)@gLRYFJA&7xps_b*tOBn@aYvc}BJSwLj+u&SAOfPRol(LgN_{WTQPB{cFGLQ$c~SO;UufysI{51ZH|wK=QrzsTd}Ql(%p<7+{Z@w6cLY~#{(`Z#R~EL|DwQ2aYcJ}w~>lg$K=AtyF`d$<)*uQsw-%pR6iJWQ&bYTx}U$GjA|q#P0(WAvj0ptVS>3u|pBT|n^?MTAD&Up?Sv3*fe3Rlv_Ne79lYHTnn#E{ymw#bKGx*g;)j6$}JpA`7CPEMTaB{Q%K^WlOeKrpmeJ+YaNqL1&<0&=>?dj?oG^AQi0+<V9f57sSO32f9RqZc~k)j^#SfjTca>i8phKQyVI+LwW>er8kZ%6%5yBjS|L)dZ$ffwl}$4Ky0k?_XEz8bH;FnQf9AFn7%L80?pY?_jC_!MRP0j=#k1h0p&%+0axr#*Q_WBQ{{zBeL>Q2=M?`Yvcbcu?W%w8;K#fZz640GWfsdZ3jwkoCj06;AY<sPMoQL_@q^}o!%t;f!cmR71!9BZqq_E+8Zzc3%@Mo6#4Dh|f$!aeSOYOI=sK5`Ce^mqL~nN5{s;ePji};-nQ{h_=lS0X2ml&|4aSf=#ny)%St=oAEu!%R5GDp^!P@k&GfA0W7EdeTA&i6Zp4INi?9eMg5m*EDbi`s3a^#$_`f0$}K8r=p$v!}4Hc6!cv7v1qqlga!36~~mNC*qXLogxot-Newgk<z&19TEt7U?AGAn_UFyKD`PAz5W8F^7=kV%M7p)##0|!E$@s6OiGW+h9ZUn$IVmw(x-c35mU!6piL<dU6O`65|(OaBI+7%N$^6qixz1Ce#OX2LT4}lra!>brHe<9XmG_2_G$nfliCj8<GO<4Y6-=q;IeEgWVcilTu2_Z`SUS&915j1ONhu0E+;I0CwACRp|#ySDFDTNMwKmmttD2^=6ghuoG?0*6SU5a&EE192*^Q&6@64<2Dv1qCQ;UJ!S|>x^!$o5DC_8rg7gij>OjcB9m2GsmjJV_KLHr{n#LF<7ji6jBgr8fH!+v+^V!(nxavTR=Qyg3%RvkTCoyrK}4$5yz8B@np0|LYFb+f^3>Vlz{gQEmaaRk-?%<ZxL*!)wYFdC8m<%cF=>Um<|wDgB(9eDa^Ok--KBSqd=HbCb49+uph%aBnqzllAduIfo}5s{^&X9jEw@>nka9xO#35=((|df`bEpuN5DpeN401zU7d>yS_Mscv2zVYK;NuZlxx>R@;1pk*`y?xE!5lYof@w_jI~OHN5H&mA@v?mSgUJ!m?vu~yV6;|$zK2O<eX=T4d0K|yIOpgw=>>j|U{`<TnPp!__+V!#zn}BT)APE{#2fG%cV2r<OQUynrLi;;m@4{Wb&)e<RW*r35;K;pG<pes8vp&AmNn}B*D&FHvbD7iQ^{|8%Sp4IUKh%A%b&9+2P3N@G@9;|5`7Krd2jtw9Y%;hjx%hAszVv0zPlTuJ9$^oUgxYZ9)aM%WjmX|R_V_cK>!k|>J3l#Y^RvJTb}{`MG}$heQeV2SfOjwM)X<eA>E9udB6J9*Vd0H?W+6#Y2n-L2~4jNXF<PbeQumROjO%<T3#PpuMZXH*HzU4i~Oj>T32rbb1(oH93YTMB=U$vqQ*Fkh<@b2$B;@<1Wkfw&^$#&9LHb=0caE$5P<<8Y(N08DGWd`0FQfMAU>_fD189y=BDkdFhlG%PO}m^=lgcMqivp{f@SF1wd9~?MKKcfnhW%bx+tfL^!c(EPfv5{$!tj%*h|E2*`5ef>mIXWTiPQi0b`S!+(fjq$4Ifc!P8G&T#)<VvI`aflysS{OiR&tJNrPB(E;*5<6{x%iXOC}gi%k4Ds-gN_}osih5Z3nldNsR!eFzhr^CF9Cdk8}5Huw=YkPP2{h+BTd?(wfeg<_=6((NMpyE|>-qKF6%ik#Vj3#~5_h9<KD2<vVB7?A*&fzRFSZd{ecAw=Uvio3z90O~jE2&<J@C$~`nLLLb5r+i;C!eZgT`-f;C)2E;;X5WzLF)l?Y>K^L0s<hyt>sPwEcgKkCh`~KGWi}^A%|WC;AQ0|SibdGnotMLtUs^U3P;5cr`1g~*al5Hw6qwOsk>fYiyQ&w;v-4KSl`$ii#-$~k$vUzUF2FAFCc!PQO^0Wco(umJxZg*WLlXx9Yn<Wt@vl;F5WeF+KI$}@G?Fr0=nFctfU6U%AU8P|B5i6nZq|u87DGB4KZk1&gP1723VC(=JbQ4HbJ*xkV}00)~ih4WpdCM|Bo<iVsqKdn=_H6X!L751>1^;tVM4e5Bsv<U3hM)8tmvx5lt0*KFbreJUGxn{k-Wi!G%r4*Rf_$wf%%gsr2_-#`}M{OlQo5yz}tb;5@Hn>#?uMw0>n_BaF|aD=V>*(XpTy7}?T+NURKYB_$prtZ<fYPaG20`BeyvXZqG5<rbtec7SzQA>`J`z(b)h?epXJfJxNJWMaHk>?F9dd~X%)Sa|N_Ai<4uj+hm9Br<pGWhp+Sew8<gG6&PZ5&&8`VGD2}1n9}@s$RBL(=1qWvdjM&0+)r7Q9vxl=8al_nin9oF#*g%pqXhktWNINvdXqyTRsJ`|1IT06zn`>oCkrW6dZAw+SY@T|7BZ<<&9TrPlze0&+L>`b*h~@=H7FJ&o#2;x*U%=+b`K>WC$9nNb>CU)Hnd%zy^B4K+kG^O0_rLjz9o+e;WzOeG_l*;4fofyZR|h<lZ{)i%Re|3NDkxSrPQPu-WSuDyhv<P?icR7Ga9}DIrp1q`WAIj%&)Mbp4Xji?PiRy5)}k5(-5bkL{L=+mWhDXY8Oo!@Oxp;blP$o5J3%ql!N?a#a<x;grIa-PQn*9v%m1wqE;MJ#LVOcIu3JSTC@liLtEm!O)-ETmnV6ofzJl9}iC6_oX)s-4H=&e<Du2?3(cWhy2~{wX`o@(*bEUI5&Pvm`jW50_7jvlIaEdg|Cza(pnLxn}agCO03t_>o3o&m{(xAKFiECQp30>#p-Y-^9F|{U4=sPm<Zejw^M`J)4wNL4qj8_p~*{j3o4+Iw09CYJs+sMzef&gHBs8-YH~J_t+>onEw!vQFu#>6;O9t!_yw!9?~$4TJ>d>wc+U47*E7(T>3(9A*Ei;?hyFOsvJcX7*5qi2h))^EW_}2=RoRY&v2RexxGmbcO@#5}BbooAkskL_mySXFK2qnH2<VE%iw_5<=!qz~z{p1ctBN(|=m}@3t=B!1HUnczx{(!^Dgn$cpvZLTJm7kqnLE^k&4@j6P+NS~-+R09`q?$<S!A~a1jT*cO->IJYrgICV%k>$T)U|@<dJ#PEJvYQaL<Ay@YA6U(A=u5Hu9c8nWb})k&-Et#_)I#VR1KGo*ejqOBFpWtD+i-JBU0nuAPD=VTm+3FoNqPd68|}SXV0^CH>A`(}3S(Pc#4n|NpSNC@Yew#37MufD{wWm^-ED5T6DMkp}Nt%f_pwVdt#gn3w{e&WJWNs0pIOgu^k`FIV9vQ6H4eeUPo^W;*Yd5K5{ulm#Hvj^;yD{YHYg;dFwI1|?`?uLVChP&UU;eQEM(KA(*g39?l!t()0zYN(gW({-fL(<SYXP=eeUv^%{FlB9W9l9kOPz14g|Vs<)#ByF_%T12w1poc*I0X4dQG6l@b!hpyq7CX1Eqb+NKv;uu1NCrz)C2GtJHR`ZuiRfPfY4Ke86jbGnJ$@SYd#+o~*idA>i^}@h1Q1vK-}V5BWaa_o#a9??l|h+ew%o>+Q@dso$}v2@W`pBtjs8x?d&))47-rBrS)2<j$1AV;`4W^Hv!j-$ay_1Jp-Sh02^;xx)&adgv||EChCzINJv(k{XrC@ayx~@Qa`%J`JDa=SJP)#Zkp=1rA4;Gk(r&zq7MWcAUK_zl7CsM~6`Q$y!p`mc-o+m!|1P#&M%#aF`?`JUG?3G#qvsLP_*fuQsqqMU3Lt(E=u))yCqS<l(0c%2G)+NEAf|c3(<6Xg4U&{<5_7}+{*E#pi<K?l%^I!PXh%WKJeUsQ!$)E0bqV}_^=#708P0G(n~)a`7DJ1m1@QQlXf@%I0tn5WdOJG8heyb67*;W1=lwOPD@=+TkssIpiW=Or%%UXN%JN?4^~Hs67>#&+a^DwbBQYx*nJ^)UB3DmoLXT3a=S!_dbf*qVZZ&Y}_*kn)d!-2lajm7t);fheS9G(#CJ4YJ#$SUN>c?IuVQ;trGNPLck#QvYfyQD4b5ZzQ0{UHF#adtS&8y&Nhdh~MG{VXXjh|#^d!=HGoro)R5dc%P^K33(+)G3$pxX5_^DTO?!Uu6~aexv9^Nr$(T}7C<@NUfXprj$kB@xIG#glfAewgyy|2i1((H(zQQ~Zen1pB(s*3%k+`jMa0k%LP^1d6VrP;UZ@9K0pANv2<W@`o-pCZe<y@u^IEi`nt50~*YPf=d>#*{|6~b+S)z)ob#sMk@FBDqO`{AQaSq6-Lk1{?V-Upc>R}g*{<DpPxx_jym0b>SxH!Ft}W~)%Ive;IoM^@D+^$E_i{!42@D<LaEe^Xd20_0UdFF1$q+E0d-JxjgPaC9Rn7t#9bgT4<r5~G!%w-TNMmftHg9ZheF8x^nygZcLVk8_O4~7vCT0d1fXOLVzd#}PWb;$REDXyF(4cp&pS12oe}4#weMx)JcRb63@1ac;V-9~liVM}olr7z_5KUa0k=@`(FGB7^cW9y6Gb3o;gV|N=59TGI>Q=%p8A&0IphLqgai+KJE`A#u+(DU8erjWw>Z7P54NN^CX99pbRQPB-fdMKA{6lj{JD;P`V>ZvYZD!%2sJ4pIb2#7=a+A~wUaH_2XQMAj07AT1AN*f+7>xuGUSPV+X=#i!`7s<`VVs1N!&AOi&N8c#2!revOmZ#C^WIEG|Ln{PPUd4>_7o<JYiWYsj0P8s&ksW7-TwQ?vL1hI_7XSnGW6YO?(`4PZ2oT_0`FkK?ycv!wJ2^74l?E;;6N*QFQgE2r5~>0GG`ZSCKJ^!pQj&5Sl+tmSZLSY}{%i{&$uijh~H2Xzme$mD2@=*T>1dCB)%V;hU;8M~X)ojiC|e_bLnRUPUw7j=lmjAU$+e3^9XCKqZyuq|pTx`-&@;>S?B!Fd@&2CW$NRqK6Yr6@oM(7S=AHU@d1gno~i+_<0Y$L01WEno)yGkMC-(-VcPE-|Zeyuv11i0q}J;Y}Di7l$R~vwb~3sy0B%&UXfm_aHh2vspz23fy*IL*pe%CRA%D&7H{e?cddBtL<aH-!q&41ZlZDirL@-Qz)OXQJTF^$wD&(+=8sH$^jd>ptxJ_?gJB~^@n_U?qY3BPe24^bJ8k!B7djj0)gN~nG^3U^;ovR09BfUX62d!<)Nfj$H|631r)8Ir=%(0fAogu50V!w39Ava9q2Sj2J(f9S$VqTfxz*B|aR89hsM7Q$^7sPk>#Rzay;jQsT~7_lCUnxA{%Tf0;D)|B7cVcwEeR+ed@Op=+2n&U;gO_WSb-bFQHyl=Ssx3A;R+^=&a3t899Gpp*Q!(S@o%pS{!y_(5|m#RHN(+hCZY}fv{LG<QHg)>SF=b(dd<IpQ7}y3%<iabx~?LMI0MQa$ER++DGn#YYKS;W>J1ir25jRb;g}k(#1yL}IP#Thy;dp~p%fL%AZ+Nk3Ya-V2UYR};*4#N7}VD`X2w`=V~l$HWE^F#T$vQjy+OutH1;V%$i#IF-mp|gZ}%O#GgTE)uK)k_P}sb)iXlhbayfp@F*Who&Q*gEmFiih{^iRD*ts{Ypd^x<22>vy30(uJ*2bKCLg=t0;v~?|eP`tj6GM0SIL)-R%Y0)S$f4%^vd5m)vz><IuC^1DQKL>}g=I3Ih|K>3E5f0QLEM@61UW;4g1=l}EL(-C66<XEVy0!t*)A8*Ha^nG@gFRQm2?rJ7pMH3cS-`s<mX`zL|=OjeMDG}_>N$GW}IBXMC?Tg<sDCGs7e9#mTW2<PcW=znhh9$-}!FqAKUOXE;bfv1#6|BD1ZVld@Z6DxGG|=MYmB%+Fkf|%mdbS{{nlfnL;6b{H5w!jzu$lT>vq0E;T2G0(x&r6*Tt}s05&bl!-;il27o1O>9^`K_^#>g^@H}8SiSErin#24JDZyfqO3z9O(?THhnv}k?#OMJi+l2NrjVy)JA(?M#3xmXm1~{08D`}*z6>)>c7LCQL~nzU1FcL&y%A)3m0MTW?eRwLFR`o!t!^^)Dx(**4bwmbj7Jqq*x8iVBaMR7rUHH*-*n0WO`DdS*?)K(w7<O0gvZ5?2Qiv(6N_I7j3f<Vb*R}WB_6T*9KutghCbS?uANX!S!>$QdWfskcGFLzR$=pqL-rs1D|=8M<m0yOH(N_?Omcqi@U71`jkTI#PJ^kv!&&zxIZ<UsCD9iMY#PU<Ehw#OLo#x8UVa<14W2&135JcYUc0-Q)dEh=n(~x2wys({q`$E4nvY9m~5Tn1qfHG?IlSPqoPIa0r6ovh|=(3k%CK3xIy&ZBvEB;VJdP>D3%FXOs|6Dq%udtub9<#tClSAS9{89!?Lz>lv(s({G_2p##l6JjmXDMvMEnznU^eD<LXyg4FDl}!vt#1g*f!HLc9XFOKJVA10<ea3w<w(pRskBadun~``YhbsC<R3g;9g^#xN3fi2r#Q!-hJ<Qu0n+G)fN?>mWx*_BzDmI==k+I>h~HPSzP+U?sabzoSms$TltVAQ(PN`a208l_!!2bbkco^F7tzp9R3*)HHphL?jBIcl>Y_zWgNHo>i1zRAZEbdv3$i^kJKpNNOdi<|}ND7_e!EbfJy2&+U7)7U*4PbsbfUZu^!x<Qld`%V0Jc^3v71y2wAZFe+WEd3QU@{AnRHy{QW(Sq+>Elu<WwiK_<WO;wLR_R)zokYXPgLFSpk=-*+;PX0H;>+`3Y9k}XfvxnUyLz!xvNCS~*#qGPO8-7k(V56=>IASY$8974=Pt0WyH7?A&*(?O4$<BFcRs*_e)}~tQEFK4DJVWz8RYM0w4SBm8l&d@K(v0-I&qkLgrYVb=uwT4zrQK)=qTEgvQU;xYz(?R2umD>uA><pPl8*X=B>Lu%cj^KTi6YX8g{y}RcHqWv4_FG5GX*)aB_W<<E-JtaZ|y((&g#z|*<!~Fm1Cn7Un!TD${72hhHWc@@q&@XvN`zG5Ni*N4G@!|ep3Xf`Y&S7fU>?iH)RriL6_^a044PdZM3ABY{FP*B(8z1wuq;UVPjJ}vZbl5AXJm7W8dsF0przJalBmfc$X3wn1X&TiX?Qb46KNJL=a}{++3$s^Zb){@n`;bM4Tf#(@&HV80j!jK#ow|A$lqPj%_%l=4!7&E6@N>ZJ+}yGRE`qV{;d>e@fT)fnv91SVoW?IkBrs3Pn3-*#^LKc$V-VibB@{P1#J=abcrbnfTD7khH2@@fanp!H7_{=ED3)V#vo7D5x3?B*6Jq8nvAqSA(WB)fkH@ZzWdGH8wCAZGo=hx`rQFn2QOVxapjuC>Uh(3p5{$v3eVYR^1<B5TRMfA<;brA=K@=pEaiO>M&BcIHz4nFCXZ`evINV6?N&P1#n&|i;n<|Cp#9NK<1f>(W&p%SHRcwH~v$WX=f90$9`*Jm1@f?$R7SMvp26bAW4?SyI?LW+kU=JkTNgdzpg5S90qB4BXU#Slna`W^HA1i9^)GEktw{DSz^sV`;_EHt9o{{j-RF#XZ+rg(UkzA=ge`7D*FnxxhbE6E`z&Gs%^jas&N4aROwvp0EFxhFPfjnaZ^=2W8-rLZ*38a;FTnG<^Fh9Cv(_xEu>75xZe4T&KXq{+@~;68gGe!qM!g|2y!8qz6_zT_zeMC4NV3p)aLFciL4-ls37+J$v)BMh`_*bH%u07<L-izHdrjjms1uzP9DRukrN?nl^e0pAUTMzrD)$n);jaQq*Ci{lzJGpA7hh94ms?xH;&CiG2d2UD+{3s7+H6eqF<X+q3t=;`k5!udt7TQvqn`t1wVvd5Oklz7fC~U7VV5b&4f76|0Qef@zPL=)&6QfKU6V@SZ3GVmN-MB)70I2sXle5>K8qbTFypt>t_g8uPFPrXH;M$U6grT!)^5KUci%)cMH`MrwPp-nXo=LGDo74O$A$on4;a>>?{V2%S)EcBCZA^9Bqf8Ma<N#HM?-yH#sr8xGd7;5cUUlm>Xn4oS4kTE#Ox+EG6}t1r5ekc52)j^lN#QTlvShrU@!h^v6z=iei+pkTI%<i0bNaA<s~b7{1Uzve=(GdsN6Lm(sio)*+fmf#=s$M0D$wB?+)-`JDaXS3bJJ;sgKY_zRw00C|7DaHXM%)QEH7sl*6@#VVlmG_X($_Re)fjkw3=%8H4yg`=^xTsY3|gB&Gnj2AT=1@mUFFh;Edfue~nu1z{-jmR-q8Su!3v6FM71EZqW%7m@>lb!S=CkJYQN{$@ME4!{7!qRBHouXOq^o)g2L6wxH8fGo{n4W<-0bZ#&eH$pGU|V!wsO6(;9H=gcUs{1=7niEC{x+1Z7_aIdQbMceQAl(1v2h=a(8%A$l%W7ak#jQG-N%-5gBxw39J`F=onfu76g{(B#I}c*Px-eVj~uI}Umbp!)mgL@xmyij@*hCUM_fUZJAru3Q&!9qT>y=466k^oMmDe=pG~Iej?(@Ru;OqLlSniNX|=^*1y|33NzoM=$VZ5r$k#{dj!2SfahTHCdehL2<v?k@6W#6`cU6@)59GLmt+t|#9Sp4It)6F|W``mIR>6Ty2F<M&u&qDaTif>rTDW4aa#oQJaJq3`D-{FQeV-=u_Jc-rey8QgP5$E5?}z<J&u1=Hmhk!9@INRL3@(fsG*1dmeL=KI_>5TMnHt*^9usbBAGlSJqb^zsQqa(S(EK7R2Ux^CM2du<c;OiRr574dm?_lU=&YPZ?0_hX*6LkGpERS}wtomp9o0XzR#POq!ftTCDlac;sX{umSU7g<@Cs9^3$Ef4uXEN}vf?b#7zzLZUV1YBi3{YEl5FnkjOATKqLgx0wb9mxTX{HfwkF*L-rpBY4(aKq)q1@%d;I*MpC3yZkuXKTSKx&y5bs-(ccO|P1St}dR^XMa&E6FD66>#u!hQMipet%U2pC)_7=}8j9FO2T0j{;ty4*Z8Z*!elCAAGryeZ8Enh^@8Aa9(hZZ<Xc!yVvBu_BHpo=j5XoJ+T)re+%J*WsF*k<FE@t`P-hd}&;)WRDKW8b8fB1MxYy`|cq~o(s|38ixZTU}I_*;KSQgiGm9mT$}xJ`n*efq|4*vd5RD!-Dh(A4#d^6k6CX-r3m3~-o0ZiCsUu0-n>!PxZOKr@vF4GS~kokvXsBCa8!*4?NYQvn|6z*5-7nHx!%(nh<k1*Iz~LCMV#v|0)Q}-6e%$mHds=Cvax`J%&_PMwO9-$OQ@+{NM{}8aD}cEX6K@VWe!w?S}bPeKq`5T%&p?RdM?2L^g2`lw!k!cmfc?Vz=_!#03ikApy(f!`!X%CQ&yk>;dbt2-0fuwWw}y*tALAy7A=Veo#v}NLLMrk_5<m0nL(a2Y@7c9e><d<e;wp}k{4#P>z+&|(>L5nh2>qtaR;h0>}451cm&Y5-L~lsb`LcZ-8&di_wt+7J!eqMpIqX$!AP7QS+snN)Zrd0hC&w$7>iEV+x^1VdzFBTVJ{En;&j=rO<paigw1DxJ6sdncJ?{kh6D;N%KSZJ9MPJ>CjT9iO~qdL6MBg&Y`ALZ4$)#pS90)NJRuFB`zT();HUM5T1VuWo^?z2MTvuOD%{Im);U`5@G}vL76x!gk7S<+TPfc@&LVG$|K3>1r1Rycd^bIw=UcOtDyJO^w*S7-DLiS&pqtg0(|}7%Ur~~2p-S=Xh&W{-70JPK1loHAnHI1Y#3z$^t#NXA<nOQNZ{E-mf9VCFBja%`lCdMEcjdR0;$nEg`ZO{-TRny$=O9XiMSKd|ae96bq7K~n6Ezu8K$>vtw9P`u<QnPs1`M4WEK-@!-L*m3(n3-8JsS{!no!-75ri)=Ujl@{?yz7F0~|?ip$MIT)r06Fy@{$eYj<~i=`b&DP@Hh+z%1%y=XwcvoJ0f|Y`8*uMR)h6m!<Sl%_D?f=wNiN$9agoKN|9CYtLmv%^*zJED==oIn{QfLa2hmXy%f`6sUxpkBjx{CX-Fz)sb8SDvI2_l0=p{@Zr-K8+52$^zabXamRmFwN8uB9?oK&7^X50P@R7O)pE5E5UR~-gj{m?xZa2YUlzaV^4Q{i?u~y!gFu;`#-L%=XdNzI2b83Y4^Wl=Y@+njVYBOhs3_>e;7+O3&M+<tCvp~KpYkq*eg-D^9`8Yj{##&~>aC3t@Keh6C)UP-4@-;f;+VG_#kYE46O>sDte^P?)C+ppwD&Fs=?gZEf9K<AU}qiPR;2UZ;KT?&Pn-jUuBmC-?{{-q?ZxGry)aPRWg#pWwm=|DwS~5xR0LYx;C_S<=Edi6inylca!+-x<GZu~mvTID#kCjmAhphf;=K97_$+$|=J4}X?!p?A=R;}exjhw@4A{!zR|#?@&9P1m$F7c3=GaFkdzU<z8{j3%V+#QLtmN#}GmtK;UNf6e_Yg4mr-xtj_&l>FUW)1lm_A?<)oyf7d#7;N0D#MKe2bJb%Lb`9E#EnXgn5Sv3<=JTDkhM-!>$w?SPzg(kzE=3G;^V3vUQk5=mF+gU$vVF<r>g2uAphnIq%f@|C$!-Tv8oJk0=ucn0d>HmqG~HYRFcLq=m5FLV&exH%Rmr#UI5x_c(FlB*<{}Jrmu|yIX3fZ6Ir7-bsU<s#0Wjz<*XWCu-{44wzv^0Z_e%wmjRvTIj(nN5YT06pif{d=guImTNn-*EL~qmr%8V<BtV5uXOmeKCAu0S!)Cbvh=nku`cuJn;6jI$7|l70_~|b@I!jmYxvyqO%5D}FV8MZm^@x%)h#DGa@3_9pz2@A2~svS8>)DzvM2L~LAo+sB4LbJMcS4hk$Scak_1qs)xG}_VI19{tE)##Sq_DQ^fPLart094+!G|J=uYXRum(pK7v&wc_-1{Im0a?Zphw8w6I_AW!}cxOA!MWh%$dvF<1KzRQ^gp7_43yg5476aZwTlS78Sl+nKV8I)tq#ppLp22*R|To;*0sCId8jwUUSbwkB2CdejOm=)hIMA(kR38{AJirsS)Y!C`|3wslyfnxmw;XXo8RKNcGmN{<ypNa6%@?dUy=22QcN%BnGNZ0yC5Vma;+H??#2qji*EupsfF6GTwZ-hkQv%`Z<^UU_-zvs(<Q3A*l;RU107MrmGSg*s*)B9wwATAs*JPjW=6dD3GCe5^JP8(WBlU>0Qc8Yo?yYK%=%>XpsG#p_{jwxx+8WV!q3FBv5No@2;qOE2@nrUoW*l30Ga?X=T9hGU`6fZ41O0x=fa~P1^*Qu3L?{s>Fd}Oer8^25Cv+@bzhh|930*LL!=|w{}h)4#3ldR>s^8OVBZ2UH$0&hW5op-+N>&>?}T6BY!y$&eOi*eWq3PccX&wLRZ+WLM7~7n8+IK@mzueUK5!~WltH2Ks2*wK&Zt1vLq9DTRX4!;2|6ByucaTWRLVPwU^z-g$2l?ef%4A^u3J#D54t9p3P(Ln3(Z;&=DYh!5F5x;Gpn}tw1?fA?yi$fTbgCsa9wsA$uL-<t2^v3TzxJQ;MD8&(|#xCgVC7&_;sFE6vC=KQV24Ojv+KocjY>#&je|&~j>X0AD-;U;0o=0H&R=ySp(5#FRpSKx2vr+AvWYVXN`=Z){g#DSMD>@*6)IVoqyBSMDT}Oqoq6Neg9OTg@Q%TyOyaC;}P+NCJ<lUVm?xtCk<Kp1pTKL3y)A&)B=;liV7L+PZbTtZ(}1lpnS8z3Rd;o?HBw03KqVRJNuGtF*6$4?BQsT8+^tncD|h<@PA!SjJ(Z2esC}R#y0VOHa3T)IU)l7;oj;nZc`FB(0R_Qs@N+6e#TSLIk?<Ql!!H;m)zp8THJNT6XX3>1yv!CF~DOltdRprI_fL{Uov<Z^TG_3BA|jW`uEhv{ok28E&`%n;TmcX4Gx<#adBqww}ziS%VS2>`PO>5J{27<1&T2Lv9YHh1`f^jW{68lh>r#yx&_hsyrFghZE1HGdY_N65D60x@{^&O=_|z$Asz!kNDNbZJtsi5;|=r2XLt7dnT$X+@u`GaZ;xp<g__uZmLLr2)(&k0m{S%E%ev7+}TRmz-#&-thUQ$upRSsg(QPPGM%ety}H#;N$nbqxP11_sc=)jW;rr)Nvlh&H)>74?aGocV%CW147ua9+O6tUE6*$+b9pbdI9EnoHliQ^b=5;Vi!YT^L}I+Sqw<K4?&?>wj2gM=KPEUQ8_hUxxgOvCmM>qkiHb7m-7lh4p~#ViA&f6B<dHvaY?M_cqmhk{G;PB`-bkNl;}K?i8cC2(oRi_i%xYDAG}8rvP~Jm%EGQq(m#6gfc~>@DCy|-Q``f0UC(T)TX2(-8d5TKr(&dWiosHRXtY?cRgn^L}OeagldlbvZre}KQ^q9p4st74j!=Q{QDOd>nXvb|Z%*8)573)=e-t~)8)y9YdCCw9)2-bv88FQH)ip+?oLy4tP<MTs=rsK~fz3yV=d!sjP6bJ#?_$)Pj+6ZUp{&6|fp%?!h`)qlJLa$>#hqBit<b~R?b@{cdF3nmwQ$J_66@r5VM?)<{wZ6`wBseG!79R_rxkKPSzvMvHINSI4-VHew-OO|}Z`e}8PASdCq5)CwKD!RZ>r1p!pEqArwJ>hS)t;wINO&>zpXbu(Fg5xw8XcJ5gl%K~{k>~uyfr#R3q*sY1M6tklxk96DC?)O?q4Ags4}D;_gVhp@KKafoQi{*)Ao}ryIq8JCP_en3+=rru*&dJUn469RJS(ED}l)$!b$S}<S-<=wWEx1U&f1U=#%7BOrcOn;b$o%2|zs67)-ZECv((r+x3HG*v?Y#|5MuW|1aF#qPLd&46RZ(jQ83tkC$KnC`Bj>+uGKmHVqF*&y*Pj2wR22nY_7~KYW~5N&Jl(yl-Te(A}f*{!L+5>^Ph_fFOs44|;D6DJBT{7`I<z{JXDgX>OWv>|Pj|;&?o?oSp4;Nypmvei?EH!-z0pQC>2W?Qv2Rb$JZ68ye7guO*!ron5;wMCm5f-yI6c&~sHvqiYk);90xHmspibckc-KIS#!o+156ipIy@A`cY(R0k!K<a<8R;UAZo$M1rR8WeW)vs@hQx3=!(_!Lb29Mi?PW*Ri3oanWfy67X<WIAM3UGLI})!P{sGt7F-a$c3?E@%>IzKsXQ%4j}>I2whIFYd5ROh2yhv92F8}Rnf`uiN4%&Rb%n2*)!P6ER&;y8sY^T{!xe^_a!(X`Yya6iz5^hV9bDHh@HjN5;kpw_)%v2nguFB2qW-6*8ISv7yJq@6}kuViZOBungIyj8OA7J(7qCW_pap0u}cN&<!f0#gf1goxi3k4Pzza$`<qFbVSE75v0*@`nb_7yhAI(Y+viAtkO16f!UGqgAzdPDUP!Ug<2qP6yO_cFkh!_(#X1xUwTD8X(1lCM9eY`WaVkI{P=*82>6xOHjGrToj?tYTGF-<XS5xm>E7b*c;^ERYb7sV>>mTE*!fegW6cZXAjj2S$R%63Ohfv1X&9JG_DSgJQzrky}^d$dUQ5d?s%*sNcOK65LCa+C;eHJ#qw_O}s?bln{wwdV2)OC{uggYY~XGCPnn47BVw9ON9YF@^SA`y&NlQgB+o{JTltUNQ8WX^K8KF;Q<qzX$-EENkb@Jy~MGfkv@O?s85BE)91eLeZ0C8NyvN_nqW-Wo-oE=i1#v}H~cR12GGGi?w-q)o`C>u@%+1ISxdC_T<prKo^9fPkhJ0;X*V;cz&eG)WU@!j#KU3bIm^G*NRievYZbxHE{-7pw0ZkXgtmFSs#0yooyTbccXEs9R}U@dDB}H|wgRBXxZLu?)8K0f3sH&q5tJi9XT~9&{%vC4;3%5Bu;$EG9}>m?j5GDP_V$P1T@-O{Hs^AQKur=hR4ZfQ-!vr8*)|K6*)STG5OR6W!$WVxmMcAeE0dMJXZFYnh2FsE%h^n8h`9wzR0Vg;c3cgDsU4Dj_F8PK;oPz$`FPr(+Y@iCF~jt_sYer-z3|<-|bX!$$%Z9V0Mw;oRlPVQ~>LM6gUHVTJc9iAj&M>2yl!(P_l9NpECiKAqjiy131@X|<uvmPe`{g<)6))a8Dm5FC+sPlSRZ(rJWOVX$se=!&YIa@>@p2_tWW%-@k8vT7Mi#tfrEsTzCRxpVk&(S<~ZA>DDq&Y^cy_s?M0d9Ze1v&Ys^#{BJ4SGQ&jb~i`k-b}I#8H6CnQJ>Q<!b-w<l(yeKH`06#b-sP)I$9!uNUt@*=}mmi{Yc$QY0AW83QbrE5Xa5WXu94<-<w33NK{oVCuVmc!eirNo07h6vq?JVoKvLr0;02y+kWAp@|M`;gg&VyuN(hC=ud9LjF0!*0kXAl(#hlw(D-qIeLQ#o0pikum3Z9bDojM=Ljz}wEE^pkEPUCuSBsnV`l|<o<07knd^jNX!*{8!QltG<X3rVFl$gQMWpv4Qv&LdJw+Zrh?0T18>>-A^QYuW!#q*wFoJNe*qnjSDO)iXC*m45GGAWJb!-t2)MhK1(8U-#aI_KRq?3CzmG|s{jy>a<2)!7-A_>CRA(;Uw{$`RQ4j&tPBCT=*|`*xn1PBc6l7M6)XM}+jStwN|2T8G^L5D)-^FaQ)55=aE%a6A|dhhY*(ek7p>P>E55i^6ueER4%2l))JVBv4>LMhFIjNeIB4Yc}cOVZdZq?MCO+CU$m`*}+s~=%Pe?N)K-b;Z>n*>mh-wb(3)x3Evy(#)&V&%s@O;A*aOH7-fuo?Iy;S90`LJQ)X^QGRQxYUF$qs@6Di6G*x^fQ_a#8O)RF{-Du#1OWQ%wJP@~ez@?-u1G%yBfgqpdm6kj?tPwyxW{x!t*Kp>mRG(e1#m7_CD&1@TD)k*734fe_i6e{TM|2akxP~hgv^_;kM<b{5<1NKvf65o)dgwMec`v$ItLhs<31nE8lgGra{U!}N^eX<S72PUx-WcI}Duoq@Dn>pO!o7js-sR5>EcSy_gb7OrMvibDJkC1QBD}fw2{yJ6Zl3ajIOEt0ZT;f1eYMexXacIJ{p93{+C1tA3K^gx{Y^#(E8RO`a;x@yrbYA%uqpi_RDJ!Gm06eG$6zhMAGd?}AX1-Z_O4y^A!ncnc{&*M=D)B2$JC`?y-qdizQ88Yw3OLgiyQwC5u-QNe>$d?LXF%;`yoFSyc=1uOA6y5n_T*&80Y}A`q;!Jd>pM?KQ2yL45OQ%td%bra8IYNqKvaB(v`12$|J#2jEMY0*>?JD9oWj_HY=VmzPtMIj<jJ#+S0ixEBA@_kc^H5m10vd=i<1l^h5KZ&fn}y2HPfjTiCl<;-y=!++4~@kLXT57k>7@zA#Xb<A_T(B3>SxhUV;!&D}%ssnsfZ=co`EUA*Tz;a3?H&|h4DRc&azHxy1$iW%ZxG8SA%rd(#gn5&#>eSm}E*j4n<wLJ{<R?*&_YpOKVp5Atwr|`d_BC9yA>srdiYA{jfPW~v!pW#@?*VeLao&>RO|C7VAsNk{}2q0^zmRhBCdh&tHb6y1%g_guztUG<drzQ}J6g-~&-G!KKzwm17xVGd)<CM`%iUf?yF1`DgF+zK)>Z3Y34|0UBSE<O7wEJ*0#hI!12JbxkbeIM7%p5ac!<wUdeLaJLh7ix9zMf7e4$Jas$!aIBBsS`OzHiQr((Zm09xPfLzg}}rbp4oci+UCi*ii`L;U)v2nEL3knFYQ#(<V0VWyJMqNd(qQhRY3q4=22&@MM#{w8m_;`1=^o+N^33$kJ40&ra5hD7T7o4Nc(0Yv@G@cEG!ocj2LW<`WT$UKAvlF<6lc;fy7X^}ED;!?kMXug1&3sELhMU_hpY19GsG)u**<aA~Ag&s#q6&Djq;vB0QX4I~V~5e^>yvqQwo^On9<bDuLmA5qVPp*`kIPQX7Mdnh;!hi?j~2;b*ygB7?4gVa84Dl%Ib?-f#1b&@i`L9%}3ZEWJl{0iqEn~kpk+d((?V6$$(8r$XKqzj8hUpcsAY?0DS!G*nN$ioaaSizg7C^CoVZ(*m(o54VxvShRrPfi`Q<|ZDK4Dt<cRpd|^=>xRs@sFh?owp_J6hIhmZ7JWooP~rTMRa=dboxLZY4Z!z>|}dlK^qNQ676cO0PE(9U}euo&nm$@2=&r$&^+-KsCGVEf);ZBrTv>6>(nv1d`9kI?D8LARD^N|Q8P<K1;}VM>Y#eeU$x017j4~i$%gMsqnrk6t!_sC*wrj2w1>K{lL9`sSxO*qz5`I$9&5J`ODAq0r+1QMy~xq*)Iq9qEXUz_mDM8+fUkVt#Y2pddoKLP`C<T}r^9Jh34>I0#1%Zvw$++r1heDkf?1?uTaxI3bZ`dRv1FUp2^JPhEzGFY6qit7Sn4NOCb}su(pw2EPrL!9Hq?nzTp<`4IAmliV!Kv^FM%S{0>O?H5E9L$S-FXU8z12<EC<a3k_E5=UA!Lw5*o&T=HVReO;8W5U%*n$(+ATwBd_hRt<GN+pGd#t0_2qC@&P=tdP0v1F#)hL)h!|-1-+yEd7TGX%&Cn@PcU%%UOuSd)bqr%gZX+9UQW>yyurGICT||LrJ9#Xdu^MST6J&2MZhInxZD;7bCSe>uab+Kc~|WZddCyg?E#!S08EI({<qU@1$7FsqM~c?hP9MI8_RR;5jEG>fu<}DO<aOF==G*JwMBCyOotnuY3qVGLf}(l_3L%M3i;&tA}_AZSkC}|yTW8T4{iSl?@3l$$GdarO9*Pv`qiuRzy#{8G2AfM_{9mtlQ){>Cq4SHM12sW@Ho}4t5w(#aiIHx=B#WV3}B2ytw*zYg%<K;G|N)@v7xSa6D3t%CDK6uO706*&TDAVz55Es03Lx-cKU+UA>LuVXy<Xt@~9D<;@;cemXHZVP=#?+K&@4=!C?GI3@_k6jp*5qa>6h`@55f(dIx%%6_RY5)M5xf8}v7DD8nd3kxgx-Vtr`tq!q2WV%&n^lyk(*QT+)}6WJ_*A2(j*LB`GwV^jV#hAqByBw^GnPfk000^>NBAa8Q@G0&8GG)8+8R1Y0DfH$wmz1*n!Cn+AOWq|{!eiCQC=el)bz#=B%U_CjGJ~XC?5*JUrAwWzZs#yaCXueLp+B1OmGc>DhSH}Tm^Ue*Rv}3C(|7Lpx9o&>;7}-Ut1$#jVO)$k|TXc_z)oSe9O6Ysw>0=W5nt}qg{nLCpZ-GvgeMm*&gd)0ne0BV!S1~Er_Qc(eC7BIzM+=Ek_?3G}EWg<a7m3x&toE7AYhUQs#8)Vpsu1JNuZtLu*wQ`FxAJTN!@k+x)mne=TYj4KD@KPE_TJPM4`$REC+M2GE)VQ=uoBzolt~u@i<<SS#P~k>hDMQy)vn&W?%>5eN^Jn#zVo^fxfTqv(x_JzI3bs&>BFoJvfYN*1{O&~svanFT@L^?@p7B?uo1=t-6pz|EVt5AHP+^h1$!|IEP=?t!69h3k_j4oIjueQ72hoFvW!hm^4%o@)=cSB78*rzA=8{)k_cyWa4U2d+Wn@08(B;7VYIvr_il^)iFFnhSt?fpWfP5ec9uMg1^ZP+d|)Go0&IYpBOp(yZVf}9^@t@H&q|eyApZJz-9mp@&BDRH@n2q1vv+W?k>Ec!gQLn6w=|FSP<uN)7PkIVRC`*YnX?mrvjs)@!Pnsa!Ydm|VHRKWtiI+`FF$h({Qs?S?q2uvijJeL)|M#gq-wI?iJ81^9{OBK>86dp#*7{6VXEj$nmy9Og<pU_dkMq4#0S=y<nml$*ZFy$Gp~Ao`ALE~`*cZARXPz4juP9hU<bXyl4&Ge^<5l^?C&2f6NioVHht?^;wY`{G0nJC!aMl7s3e2G0bIJC+Ws~MGXZ16xYONE`VB=m)wE>hNOx9?3U`)TE>|OIcWr-}kn6o2Dl-JsH@QmVzeG{yUk0#T=}m>M)w9XUNUJtKN{BK3)H-sNEiF{%?U6We<l@<iu2YO(16gLM3;0EYYN*$iytDYM+?n<?2sRi%z@)O!vct*n?@FZF^$c~VZ%D+k#M|>bm&DY`0#0&51^IKL4W(!sFSx!#0a-=YN>+nD^i^wiCL)>WFM%!;B2ibvg2v_~`8vU@{j&&9JB|$kls=mn9K=*v1c_$Y<>Mv9!4dY@kEv88S0>~~(MNb-vsU1M6EWo+Hiy{1_AHC4HXHj`*?)gUVs`*CIvi@H7ejIiBSH%jrT-J(e$Azr4}fOdUMY~;g*M}dx3-Ecrm@^|cGQ2(5BIoq{XhHnyhzS=z@uwo>8zIkvO@h4;!0Q+!W{;MYUw&+0XED3wn|GYBpapT76kp}^=hZyvzb~1R!f#{u4_)3RZI_<=6$&${Y2jeLllZ<4EHyar}I7!ITMhBQT&mPOM{qld?~QkEGVl!)Zgz-QNc|4@a|~PVmW|Ql4QZm>#8&OB%|w=w`@XZy*g^w2{G5EdV$I%_u)?MU|!xl+%#YluOu01{d8SX*22+hXwO;p2c<Dz<P))Cn{cV04alkv<a?uC!0}ExE3(lAhny=BF53Oxk6UXHkiz2etY{;RCxw;3g6XY`hRqZ6eiT~6<QY6$!c>Z`N{^Podc%h(|Exy|RggXP1&0RgSK>RRlO$7?ys*66qa6!P8F<Gh8fVD5u|fc9QbBg2tR#2usc2UBOf#J!6D9r9Mgo0Bx&*U6v!%06=@^7*VFQKvD3*Cd{tlI??k(|%0feeQzDTneEJ{X`K)guC^nl*?Bs8q0Zy+K@$3%}8=1WcPSm<zOI3~Hrx3H%K#!zB26G1Ue)gc2~6|6Lw3~&ny)RNk{T0l0RZ_nZ1kLeDuV42|}K4=$0DiT_B8+@JR;}Qh`FAR9e0X>BC93k;+x3ePHHr^9@zb^DncPC4}^KDv8DsZ#459j+U7;N9c+<qgZ10xJjVFUKy1P?eqR?Q1@(>+&X)|b^q%r_Q;YBaz_1mB;|&~hAU)s{Hzum3bD>|M8bj__K~Ho&<h43$IMV54}dZLSGQBalM81T@(s2^M!KY3BX}k6(#u6fd2FDa5(n<OImtaMLyC5*W-z-@M*7)-{_N=P4hub-WpN;(!bI!E_ISV9IXM%&{y+dw>g3QuNDtF{+L~B-C34d)W!plzE1-rCvQqB#)spYDx8Mp5bJ-%-{Cg^<V=WJP+v&sSmUkIS3qZFLZWcO^-9<wYNbs6(iSTP0>G5jFyny2S;v=E4~r4;z#Uj?o0%50-H{%R8uzUk`X?x0L@p~GlWZt&X*&gNGQHR@O)V?v^pUa1y|&~Ur*Oc-vuzDZFH@Tghvizi;5+s)y|JU5)Pi1a@=4eht!ur#NNTtw_#w!=~MB%c?n(TJoohzn@!%@jtvnLvtqB%I9k4Q1rb>GiY>o^uw%m0eS}|E@4PQVi>(znjuXvJYV)Pc_sMkJ9l$z{0ILj)fMuO;5y~-nUl87C0XN889q!2{P+~!H@eZ5N1N0s!d>5RNF7*eFroW&NXi~V;R^s4eZYJUp?3oi~)mufn7p7}MOgb+GGoDQcly}__`xQHCz+{}c(N-q&EN#_ST>j6m4+R!+IA038=eS<62sHyrhNdu5b)}~g*GWccTr|d472}Ue6_iQ0PN1=dai5b@m#x5tzuZ@yM-?1rW{O+G`15(VCNgJ|K{S$G!FEH?ECJ>bFM+g9uXtX=ji^Os5oMJm3RsHM5*^g^)pldFiJZD6zvFFaS6%X`EEy<_u3?@x*D2zBmL7U?x5{T%a<*e?_De%v<u=oyj;uZJDb5oPxu~uqV{i`WZyn@9>u!UGFv7QjMDt??ysv-N2*>(o;oW8`!4LRgEy5NpB%B458+_X8m~^$H*jj1lj~4UF>4XCg5}fxuhTcJq`mGfJ;UnL!x_?kn{uonj_TkZ{SLEY0dSZGuq(Tfu5hDuut*;;u+tII$7q>maDP~@2;$~gA)}65bClas)GIk^hFcPgQ0zgj-kf@m%20`nAd;z&&#Z(M#`uJ9k5J+n1yFct@-}n4UK6u%wK}&CvpFc#{!@!}9rCu)KDrRROfN?Atb#ezlmX!2bg7mnT+1~(3F#pHJ_nck1p79e+!L1g>-CDAr>Kpf`Rccb!NrKk~UfkZ&A%fr*=2Rq*4HiyCOHT~ygN)`at~@XJEBn@Y+vbtBV?#$M?gefO1y@^i@d6aNq0S%vCm++b`%2)YpJrD((@4#PC89eCOp>#E-4RR1L)<pch9yAvfuZZFgz9$5y+XL<v=jY@k{CTx9ShN=1ut4z=Y9~wg_$jadQ4R#zH(#5b6ZILbNJ7zJy(Eei6Lps5(t5GA9mI`qt3A4=%<;(G=ulDJq4ywU{P9AzP-rg{bts~XRK9%QH6OBLE9o3PYtaT0TUbVtUO;z=IAval+ohF!^i1ehbUZtVko&)Zq7M)7tHU+JM($j<>#9A>%=rWFkfT0Y_TPE%bd$%pY@uG8Sq8MyYI6V8?+r?MWJ$N=2nGjO`nUbr$+6kKq?Urm-`{H@Aq8LHFBJovRn$u_L2IhB^cPbF&Rm!C>4kcwF68+mKgv<Ph<+VF)c}ENKcXqR4<t`fanaIXt(J(Tgh(7@weN`CE=sJ0f7bj_xrXT!Glh4q`bWa|NF#ivzq@r^2XO>a}wJ?0YA*xzM2!VP1SeF*+_giuo66nZ#O#czu;gdy|27Jm;!p3-!uF5(pXP+pEhZ2Fp}|L(;1K?Lbmhbv;XdF)-Ldr$;`UN7s#(i%8TQ_fwHR<=sN!NJd|Slm)iTnxR99-v;0E%h~8CIaS0dEB#+CO44U&aXYTM+6s-jlR#MurIJq{!G{k*=gTZH0moIbCtB7djZ;D!N)Xm{CPB*#|3&xnq_Tit>D|(2Pda_oq7s}ixrN`kMa2P>??y8URI3d=;=mPtC01d4iL<OkCEl>Sr<h1u?Jlvr_OLz7%S3JK<6Mm?L7Fk_QO9_GaUXoYP7mCKIh2V8Ot{>pLGR_dr=Y;=4fNCb_fwy#Y*y-&f1|V$l4ECy|j7V_t^TePlvlFwal01AOWL`?@^5~x|C6ZS(?}_0_li*W$ibc6>CDA^^qqy0oRroBdeKO1NOAWptrKg2x>#-n{#-A4op?FC7c_-P~oa*{(g8a<96yV^?GC{`pE?NEtw#4&eSGPi_?R#O)65bs!Q>A602|-aX&V))Qgnnc8u<oJjyW~a%9Yh{bwjd<duq8%u?h)fXwFrBV*uF}bRkyY=Ghc6QCv{8U+71QR3X6?1+JUA4fH@&BX&=aSs!`vKjNb2^5|lTpkASw&Tanv~%~O1*gC_lP02!UqCe@+G9ayw#av(YV|5SueRJ;IuZfQ|?^kel-Y}YUBW>)hj-D~I|3BCSVt_vp%71GGSA;;IfPr&54$NiIAG>R(y0jDU5IPBLWWvXp)rZyQ7%Q_ePFx)PBXX=*gUJA{%FsiNEGRZ@wF<WznsAjNkx5rQ(ItQYj2T%E1NU1xj$_<g{X~VD0b+@x=5fqF7{!N;sXKYWN_e~B`cd%+snNNJx0nzOH`mrR&M$@cFZzjT^mKDKVFCU?=N1b3i`#Nbm54s;gu9XUaXMbB{<)$i2#5T=fP0Yw5@04Rq{yPEN(i?l~VPAR5L0_Z^j4jMCIr21pkH&--Ay405>d^L?lHQ77MK5$=?w3=IB@6W)K`K<_62N(cB-qH2T)69-=3#8Mw5hHRHY;vroWRTM%RfZ_m!j>c(z<46WO>D2QkKHpR_>q?Z#s_&{?!^E!SJz&I_*t+J-RvTy=FqHRZs)8xS8n+Y<`?G$mCE>7n27GlQSe9OpAAZL?K-JAR<PE!~9bBX+%_Hj(Mhxs_HTS%IACKXR$6kb>Bo4d|6;!;Rgn2k)u@^Doj<aX6K1e)uBat^#ddSa#24`37ydFfk&?Acr!JF1tm0G**=X{pm>~Fr3f~1u<5EQNxgbu_e~RoEZ`8~<s=+@GFV2Ag*$Igd)L2!4q`mi0ofg##|qLw$=vEZ06(@+R$LKU;r-pQ{&JCa>m}pSVFXV!M5H4MnC=Pv+pokXQR}@^Dm}72)mSlXWXL<v^6rloc&gMa1;~3!4vZj+e(_^0lfgnj`VJY3CuWigPb-bFQ)eW`ekKo>dd8Od(j2O`casRLNsa-fpLh^^b%X9qCh<9*)O+H+jcu;RML2EP+{SPouf1gRyh2SA);Z#)6&c7L2M`?T7I0&GWxj3{#e;o3L|#-8_DKAcH{;;pMu1tBW<QTVB$6&7nA;F~9SSEK^)M0=Z7e?I%$T)Qufw{XEz=+NSOqSBYoLyG*Sy}IoHF7^O+fpdA)U@4Us}^>o_7p4)d>fcl8>Q}vo4)<i;^5_AVSo_C-w?qic@G=x*2d$SK|UC3;1#uwL1-BaQoF(W@8Abx<3}nwl_Ddgq@T7n>r6skF_xVP6J-u>aPEQa2o?|6o8$|nf(2%j^f2RNDJOc)97k66jgu%)m(&4>x=0A?W&4kBY&-1^4t-Jp{ckP8t%&f&af^>!pH_MbkeaOYCI4Cs7`KuDMF+s{2Lz+M`J1s@Fb_f@kX2D63!F4H1MW2I(}VkKMX2sBaZC=+cJ&2y7?rdhG6A%CrTC@>PTX4a4}3TMvvDh$N~!`r~YGwG{=}fBZq*Z5j4K6-2Cu(dH{+^&5!b8JRkHQ1qM%@u7MgTtnH!yCX2j=V5BMV0CoUEqDxELLLbJ!YFB0AC_PHAR{s$RBH4xRZwUT_I};FjmA_IhQx~AJe1+gDD$AL2slAc8K+apd7rC4eJUKWi_9m-Whfyk91zf{(fKzyP4%gzetW`V9$(k>(QOgoLL>G7&(jLVOH%&6;ZYVR6L0rS0K@-h^XZ0ZV7_`8UELRu)U{p!P=R6Ysryw6}lF>}`0ZDKpRFvL!Xpsy><C*W8QZd6RrcPwppQ3lEHV2hOFqcCFx@@N~LZ(Uo$ErnI;@Vm~yj-!AC5kLm2rl+Su}8d0u!Qy^^a|2ae<}GYmN_1TfX`CG8x~92RKo$4EG=tnG~B5;k|mttubk!3*0eWKgV&1ZeDjTr;?RY37)nxNmXtmwBfV)p9N~zL-)g+s=9Ef`^&O@x@lvAgafE3J^zx+)087g#matW<`gIV6tYCXI^@;vbsT9-J*aK^%%p~R;!3-5fk`zFa+^I~^smdj(E}{NJjuAtW<r2s2-P9h<RGA{{j33(iF6IM*Um8M>2Xs&|pJYxeQ-<h56~k+3Aa>|lx@O#2RX8jR!IP{&VdV3w587R`QfovfmifiT|B@-ap_UzMv0Ob(qIh30tKp`FiNZlWkib-GaOlB_LD`<LD(o0VvBi1PK<5y*=-S}H0if5YTkLDCw9=hnK8@Yk)+_L~OjXru%<Pd@x|#`}%+rz1-A+ipEXCY*pFw+c^G{BQY3$_0-^y)5Q^y8XDpMIm0?Wv3M1T&tcBUH`p(bGVD}<(-kzR@#l*mYw%3iNz{4UA-cf-+o`_8udr=AyEJy>S#y4t8sKK#g5Tx)^D8iO5*HWO@h*dCX7#BmA}5Z%n_Ua#z`Z*h*@CwDH-u%}})XTX{BsDNwUc*)h`5!+cf)vs6QF4s!KNyD{|qu9;~THw&#H-gE%6jomm_4N`*A$($GltY4?ds1d7g0Xh47`j)UK#5g_TC&9#=6~+}g|kzz!&u5P9PR!rHtFFvb6e~rT@~y6jnn_Xn44*c<x|{wvJ=9Z#)-(&U=*AR*+x-B+*X_ENhf=T%vgozH>-7I&e%qS6fPt3kY+J(mg~z3NFGR;gcc_HI664nc!AGdGgtl;d9g||ko){M;j+$fF8cuIdDM-+5oIQ1wG$K!iMG_ZrTaa>hD<qg@soWuV4<{8F^Z@T*2~$zz14xx73iZUWG??54bOARqq*53IA)WUc@4h+Bec`|o00`8OV?0860^RTJ~?5`vMS20&#5bjpqo|6v)jh!$QDZrrZ;a15AdkORmpNz-cZG!2QaD2-cRQW1gEo`O5T*1;*}Q2MrMsgGF}yuZitIyx^gUX@ErMcdGS9P<qL-2E;HK-LB^9jC8=|bm^f^VGD@uOHU2Q21O_MPkw2JK2K~F-X}EEaWid@<9}l&D$+Zo^VlDYsu?J?_0nTDlSO#<9wvc2<dC~iVc>UX|vdD(A^Wnn|tk$RwTHR{rHHgxzp5}@{Y_!+-*gJGopU}k0QY|8d!DZuN6trIu&xf8}M8s9pCLUng37{d!d`8G3)+vW*@XQtde?&R-VerC`=PhcpWwq`_B6LGL2i!ZfBK-IG_zD8pUV(M3N|lFwMS+BnY-YrA7&H=VtJh{_*||)$MO3?_!{SVqLjv7AS?jaFnxUIoFZ>5iGyjK}+Ibm3aD`dCs_BGX7?XAVIp?vMLd^Wl1pNJzk5%=WvKQPQM@*|dMZC?y0V5)e!s2kkfB4qBw33sQrBCvbc-E!{LTCI=8169i{T{QvDxmq<cc_xVBC@rRGv<pM{CeM!6zicy-t;OKp}@Tk02;>~hk`#<<tmHeZccI<+<EmSAJ1=rl2$8VmCjPCw!HK9by=^R@FjT;p76z%J2&|q9bO!KVsW1u3H{6ELhwq(tX<+g9li92Chc=@8zR#z#3_trjmq}mAfVEQoPoAu)FZhmFpozK&f`lhS#w?>`!w_7#><$QSGIc)P{J9@z$@Bgcqxh9jK8PQ7|KiIm5~xdsdu6Y-WwSKjOBtw9$^kS7z~Htd|Y)5AsCOR1xhQx5=og`tBbO!<IC1SH&_{8=au0w+G-<UK-uMRJNf$ol@3S{^v{UeRp}uJ$-d+uOom<GV2X+-PR#6AdK-Hs<_;g6?6OHJDVYr`{n&D+jqPHKNur}K^f<+aC_xzen@Ic2ib_paK^YA~x>C_C`E6Ooa&;k7o6bzH=gcC;zX-@gq@&myr4#2@gTipI#KXJV<<$}Xchr8m!99d+%6RTEsnA;%!A1=+ne)<?Qkdo(h8A=q%AY<ZDS9iC-I2avC`~iUJG29odt=Fv7TK1*i?Tj|+6b|Zmu#Z*f3)_zRP(U791QO2-c{TNovw-a#{p&;o>lUaRxOk$mSgu{5_N6NCVQzcZnX!BzN3f*ni`GNtSJO-*5(eAGSGZsDnPZ|j|n(Fc)A;z2tHo5045GKCR+)*@=Tmpk+6ulMtv%XR-@;BDz-j`+u!nPyaoisfy^`~uv{gF+6)wgOOEq)h!=Au3E>`rj85!dR`uH^?_gD`0Cu4X2wBjM#SrW$*U%hakCdXQd|J`VIjoqMdJ9v{zIi3=Yq88yz95%W>~xmeSi|3BgV|wpTWgx&5(%}gm>>|zw;@*l^{*YxT=@NvS{o(ktwz~@XBgqJVxa;7f4`#!y*_V)=GYfKRC<Q(I6Lxw=3x#0=D!S^z%<>`&))xKq5g{0I3!30n!n+V8<8J02H2F1X^ff;71d9I`4nZGhws5<8#JbSp#T|>o*4_eRcbkUxqyiQ+E@i2?F%gD{atHoW&s08m>Q&|uAowwB`Wl2RS>7QMP|wsu}1gPb5q(=EZTjf9OSPK>Cva8CAv4#p)0(v`;_3{QxO<UOk0E#reQ%>b_5FJex4P+++#Rl3k8&!K0~aPf9Oer)lgf;P@3GSqk}cs8Dq4+y3@Nl`JUO&&O*X;K-0jC_Xv1Bk!1I)O}nnI;)L(}_|DTB^pfw#zQn9FuQGv5c4j}W6F*|I9!+J=1(Q(eLtUH(i9w0O$F213K&SFNbkshQN=-yHjauzns96PFb^FKBJ1K$nP!s0t^tDL>w=8FTjfW^W!V9aj;>0d2*(eSv<)VKtriL1m40o8jAcG`loO;=G9d;GtWUmJR@TP2!@D1ZRyG6h5SP2at@UcQX>&D0LWmvT&U8k-jaiq6O=H17fOqdbkEb1r<n9&Ab-vIh65Fa8cRG=5ZUM{3D`3~20M%V$uTCbEQL&gb=`~cYyv63Q8d{svVq^X!yaEusw#;6#3!L)UOFBauaq<=L<4RAK`*w)AZK<LT&VD7MPXV_yNC@VnK1aHb8+q=AX$ZMKotbZSQKl-q4z-w%!f<c@Hk4i_HQxo&dh8$T%k<qX3RPPUBH-3@yK7C7c`NUMN7}58K$RVudKn9ptjV|+DVsuT)fnKGR6t}?~NteivP$*!;D9UmBv|Pl3fL;t(*}O4T7(*=AFE>C~8f52j#B8M{vvu{+&nCW#|8MBC%x6rZJ8M+?4ZIaG!e(YQUub5}ZXDl)pn=SiMS5$~XsM@!R>=nr#*eAp0EJm9`iGCBmlNDmh5k15MCkibm9{gWAqt^(y`Iq3YTVPs?z50*lgx1T;+SAGE36<$fZmb7hN%Pv4TQ?c4y7oPhJIcyi(0&lIKnYTR!IxQBE{YG;A$V$w;<?P28;TY4Q}F-5$qrG9eAM+yE}K(IBo5(9lWyV!`>KCYp@syWedD%1>P0y04t6{TRHa{AKF0J5A2e-lWILELt+j_!4&PixMwS4{*(JKLWK)!TW_*dl<dpG=S&uq;k)!XUyrN~aqfeP!dRHV@RM4~Z~eT*eV&|hE-CYmvWGg^FoR9PB5JVyTno+nVAgV?b^=yjs6w8s$a_J}1iy3S!7+J?BW`|du<cWD>!^ZkZirz9EvF}&<rieJKn8`^dKAPA`Z6Jo7U{)eYaV@`lc&0yD!M<G*XSxyP9zZNkFT&v;jU;C;n;OgUuEdYOvw6(JnM@_9pHeYXKBMRCeR~PT)*))Rv8<BkLtKj*3|G(MkYQA>&_uuXE8aI^)teG3fz_idwNI(i!5?5_QLo_J#rxCh@)0PZ}Vle?IJ+`<oW!5kP6rmw%}lU7{5w#f$w?{#q+u%RPK>3BP_&dZnoiRW5S>fg3^Jd6j5dRlF5VDu6$93kVaA!0r6QuA3#m1J*?9h7^s<@!UUK4blmdwKZZ*0porEA=P`b($WExJHsiVW!WMSqUkRLWiH>#U3WZbIWeb5b8osbLQL_M-D!SilKUUL!$Z;Qn2SwaZNNGHO5XYl7a$~`k&vhT1PgMIQgBgVwP5OQf8E@Ke4Gpesg0Q?~>(N_!U6ji~wshGGJWLo72_Rpx*EDIHC8wP9PWbW8Ei^S`zR5crcb}m}v|!}}&7#K49$f0o_vWm5kSeM`RZ^1sk)*K-75=mH%>SAO2fA@3MdoIWtgU2}5RPOHgAqDGffDJGqDLO45lQg#{Do2~p4>$zq%FkIdQr_E(&knG2yfWfq;K_V0+=IZG)z+&vmj_%QFOZi*@-Ro_xTC8L)>D7=Hv*Kpi_v+$*KB!*CI&Tr=`*~o;m@HgDU&&`p19hsCcx6^H6tg!vMz*Z81{>1I0zvU21Cr41Jue^cUoF!y$|1k#XodM1k+q^ef&cG5%IZ$SD&<QEe2$%kP+vt$ga`p}1{EG!JaeW~`M6_AKBGUh=Ezy5;fU2Rsp_-XH(nND!4kopb;KZ%!eSf;p8Z&2%9c1_l;*B*4bxz7$SQ5Jn}JAuQ58Q1(xhx$gx=IFteIIsD}a4#eIMMlHtGgNsMt(i^Qe8RJ>S)Vu)RAXf0M_@ka!-4Rzz0*B>D(d;qy$b$sj=4otzF><Av@;ZXW?m?WYhK<+f8Hs?hNx~E;n<p{!|8##E*i3Sz<F;fC2x0~ev=SyGv3Y75`<^Bi&(s$p`a#Ol&i7r|G$&0Gv0-G0H8xEseAw7DF!fzhG?`u%1Y<aVhXSOHtic+PZr&;(MR!ThGzbDNwAi20Yauom4YDqaxe3G^u&}q?&gH+Zzo%O>SMQbWX*%ohSGv~|)Eg4x=O>leb9CgsSI6E#tr^^pFe&(px9QVt6Vo(olasQ7o_^BmJd~9^)X;qI$D0I^G3E21kDL;ET`xjElc2fXb;eAPgPO{@qCgrfQ6;nvl$>CJKO<<r>X8TKG>$h%4_sF4EQyS>61Ap}#t^VMBGRzLeLk$;_n<WhNMEMQ27b0lAY#!Heg{)vr_^iXJe;X)VJ4LS_d(x{pJo2qADC7rB#L0Aw7Ma3GXf(V`vl*+6inle^a_MQ5zs_=%lhN%TP$CFxQMH0WP&4*Qs^uuQ|7aS^TsEJpQo}Ru~b^S5S=!D?fw?%5BOM>yk5wlu;EMZK!BRjC4F4ol7T0Qc3pyAUyUw~-HB9SFF^ZMTpE7B`~oHkrWUjK&KcZ+6<<WdrtKbae?+fan=<qs204d-<|F5fhL;%b(9A@#5@Lr6#{6=~O*7Jv&}$U%U+(#Z;Gw)EgSBEvs05r<ueo`HQnO@DbY@_>njTB|X<|$v8kqwx*$Oe<R@eHX4NR8<0FWGN$I^e0?Vf1iqvm_SD7<+}dzW|LjV*aT3akR=WqV%>N2Gm~?GOV-|A=qNSNcRxUM$KW+tsjVWUaRQ58+vA{H=Z;qrsRMPbm{Ex`RB!pV=WN*$f`B<NaGkFuN9g<AigZS@gDF3PWD?FgOBJ!g&qg!-k-F40<rs7w`>wQD_cqe>~KVM3jW})hsO=#>E$-4>!^j8_&_j?oZgRn>XYA462XjET*&~nX$BVU*EZ>W|nlqGgc~Mf}wBG+Xs|$XrkTFSTD&UAXQah!FJFPL02C7b30aIIuA7pX3*Aa4TY2*R`Jj`AmoOQfbar<u=I&r`Lig|segZ{Zcj1!cmI9-N?tg^rc=NG9ULvSd&^xvW<p!`{}|2DCmvta5G)x*5>|T$wT7yu`vD<zvc_ra7R+o&gn1-}U0sBsh!|RrB~bHWtck;RV82C{jC=b1{xLjOJ3Uz3bGz(eNq*Geo|)NqFZlt1E2YJ)Iy<kpU;H8TI{6dpjCNhx-6K6jan_?y>(EGSM~%M`^H*yv2taBZAV}9ay?40}zO-b_8&3^7UP#JloERN`*x$N#5xTNinky8@pwiiHjPK`q)qF_F3hi;lQB|6DClmtZFP{6yxayd#$(R7(xsQg5M2gd*qC?Ye^O5=gKgWs1v!i_O@z4ok*YmFSO#fp_@B~;zY}0&xCGp@h&GNZ|N6b+`kiBr5Sy2pfzyOKNfR0BET%Udy2-%bsK=aWDd0N}Bqe&|y^2R)Blb_dzf~iuv$M#*4^vhI`hLddu`wDyIF`!FlJ*jcEB0#imVwjP2!oS;quNb$P{Hz0@?7JeYjx8eFiKkd!7ETomRDJ8ghm(Mvi)@vL(v!B3w2n#{M`j0pG%<9}udtUHPo?!ICF-Ca<D`nY5FK3ohTPZrnjR@-u8m#<v>pEgN5h=7A1$j9^yyFQYpw;xxcC_fI&LS+pK4g73Z@;I`y@K+#|MQ<mIf4UyeCGqj%~^!!MJJUt9$fggbDJ`!I&T7Jowc@k8OwomECCmxbq65&Zgjy$yl{R*Pw++INeBon9t$y|IiI8R2W$g5Rktr-K3TRI^5L@rB!t0@0nM7WjNG{cJNQ}LC`76tK&N{2QqGGN7F%E=(`J4WaO&F(l9lbTxsKAPaQ0zAG{;qPIDb@#KmmR8;%Z*=_|ZVxKyWBAS?6TMal*d7dGy+KV5F)S-!aygu)u&9a>ScP@e;9_dn=xBm#Wp;74$S<sJ29I1*|QOK)dv#1w}KK@E>+!;~TtvaW@oOPFK23H+uz2^qLJ-U;PJssDhV4FM2uAa%dt_hf4CATeU*EEDJ+I<c8f(Zb*Lh$H%3%1`MuQ>G>$)R+}U0Sj=y$Pkr##Az#k9wq1*0r>xd@4GU~r+S92n5EvsubHBCt8`}=btqOco$wxk4s{5SEwy=%fPX?<H|6cxC;s`c61W}9K8f*CL%)bh&Oag!s&@T5UqNXc_9*d5dpUgCukny=g40#};|@?D+bJcb1|*crD3?IY1}7xrnzISfqsBWXF5-Z@cAfEeu+!6-baA5U&{f~b@J@Z(z=OX1<VSskU}0{S9kBx)I(M&Gj=X`|v(2>`yY*VOc&rt)#vh#uiB=%!dR%a)FqSZD^||Vb9Tw)jEqBpa7a%4`7*^13@B=F}sh8H9zE^&$GiA%v{-}Xv(VZDo@e>3=7H@^(Pdvw12oR>u^jSQ#Lw&Zyi`sfX>y4EQJ2M?e1Nh9!1C>!q>v%q+%$;ibhc5!f+*?^>5S3AG!rtuP)|Ref#y7I#tO7zs@@MfL$BofG7o&4&OC1@@hXo)o?CD4DNEFyrDn{k~bBoK>)*ALCg%7B#Vs=9o4_7@hu2aOt%;i!xmm~*b>uhYEpQFu7bQCFZBe+PmDLn@ae`h6RzhCG8pDm=<@)xc5c&?F2H*={7$XG-N#BCCWXPU#pD0S|T^L_B=wi%-q82U0&IZlxi+)C%?%<V>*iu~N;n3bNTjj*tKfvb6FlgrFIrL!^YSU_Gwn=#ncdNf=8eqBrqQGEDnoj+FA`FVED<n*Icc}w!ysi@hy(m)AA4K!H`X@@Utp_E5*ufP%L#|!A)&5spaVK=V?55dMFNFFTxYIn;R8dxSXo9wl~77#=Xh&xx^B|icA`!Hl^vrca33dMXe5GSf>7(gkOVKGBm32Bu8MM?PZoV4uxW5(IZ(I>i|dAe-p#q~HsejD!I7SG*qCceYZU-&ejLKnubM=V%(HKXDc<^>^J@P=K>o%&^tWmxWdSs^||LO53OoZpB+;QXDwQhQ%P)e%LKw`aSMO~#9snZ;?;C|<m0bok4Cd%B<pR!t=s{w-AH8+L0bsG7g5Y1&+W?WqCatc5PY3ZXQqS=UjBk`Z1Y^%OprZ3)7g&gz9>)NH1|8jzT55UiEu7o#e&?bW-)qHK?~qVR0TWb*OOL8TDGdvc)z7J2>!GM;(!9Di@cTv~u8g$IkKzOuX41I4&<>U$@&<4uTUWg2S8u6trD7q>y|dX0ZJmi!9rbiW1aTHYgOpG`nz_VF6h|0~I&M`QM#4=XzR_{Jlied1o8?K2K%=y3*#nx&TIUz6#)?EBD+4O$do85Yb2JP6Y*!OXVsMus%xm;JZ;Q+~|;y9eOfpVxm`RB_I9{dX%2`;S-m$&d@9Ye5Lv46q_V5&`CN9wXa-(KDeT98g)MBHWNK6V<EEUFrWX%bou}GmHoD94W}Y=v?oTHvfNo+E6r*?EZg-xBnl%n&&_9o(%fWFyd#aaAb~zkJ8@A66~4OdU#6C88AZqx9$*e7v@D!l;$MrCAx2VC7QXoc|twR;_F;7W3~S}Kf3-CzL97xQFuCowsyWi|07K+M6gui8Sh(*D*@t|jY{|N`9156<A2Pty>=YO9XT98aW8%->wgh5@i)5$flrC(u5R#?o!jbiY1daSL<eLkW+7C^{4HtF36NY;<YF-CewZ5Pv$G1L!nzZb0|=bZ5K#j)6>j2|>7ESQtg@I}ssnfu`jW9(d)f`ulNr(0URO}u_$?3oZx+@~oH4)2h^SCihuj@WwG>c?CxHKrpGI4cIid5H=B>?i8e}9}NKkmS@IyjA7J@N3KE%~>_zk*_?6f9EG*RSh;fb@*7a<3BPp{@0rx^$Uoq<y!N=v?EQ;Cvg0YZcMzuAWy3N#CTn5eoEGY~Y(Ig@(@=>aLBVG>l-K~IuIpD-{jIr8n#qJV>Xo~DcD5(-^CPEGlLI&MhmZ^RTIPkDWa8}TLa{MFYq3jk>`I=Lhptf7H8>3&+2s$mPFJ2yt~eDEKCFj*BXV|X(PrP9t2GERVpzac6o438@>&NQW-xu%v1*JC&3V;D?KYtH<{W8f0i$sZHxHFV7Q3#8`fY}jRsJVa2B@$2&%0PAU<`>bvfFqaDaNkEJL54sQ+Hoy)3z#sjYMZzrBs4dx1A}-myCJfs)HVzU^Z=WnX!Gi5R*|`Hq45#du_Z#s`nyjQuHirR8L~L+Ror0M<ls6^y*1_MIot_58l#<?Eh^W+!Ax*^zR*G22ivnT<cmT3An%M+_-z&P>%7{?2K34F!kV$K3&Ws4(P<w_<)^<d=@d{bBxvJ?V7UOPW;<kH)+!6$m5N-b72U;T~vYu!o(voD==_av+&#4TxPBMC+UmW|dD8dc>lODFAY1`Mp?_lph=T|k{C3F+G({2(lV-6eWM7oxwvF;>s7!Ke_$Ys`7jpA^@XDec`5^24nH&1GCyg-Jr0=~LW3e?7_j&Y60Wj;dZZ7mGPiZhz7!|`p&tHNHj2333Rq+S`4CMtuv%Ew#JVHIaeT-m`+<Lc^uAhnFD6%Em95Jd>W(~UXNM*}Ikeqp6!C%_@s3$5q*vjZJD2G@Zd=TCsVxNnxpbV~o&1!q;CJnzVni1L>1R2cHPGefTseT)Jt9#lg_GFs)w8ack(%C5-hj3o6-kQ~vY)=?c(7Di0pVtP14R}L6DfEYmyKa;jvq9+$c<K*mNfRh{PQ2L{P?UC&AI$RQX_)#I(n#-A)9at1YVBsk!s`D~9b~zERjy-pBB}`G0-X&RIQTEGal_j1nz#VZ?pYB!j8zZ)CfWE=@v}(#7`~tL~f{I(A7O1Z9KcGKBXkh0<ZdgCf@N5rqQ4)nqh*p<J)bk7@YAMSJ15B(?cA&ON?%$HU*C>wp5l&HZ6W#?>I0@5~?Z4%Ol*RAh{3N4Lt}p<4Or~7{;?i!~LB*f&)j<8!s7=z|vW$p4=rSx|w?j)1jbHKJ-(XJ4$&1#<5AQP379iKiQzd2dyf_(q*G5es7HF%bsYH40&eth$vjq8f{l2M@KlbLU2|*p=Hdp3(Ma26F{IInRH)ZMJ5z_k4%bYgeTGY;Vi>kb|%Wm-`lZ_5tI1Hn5-0==IKF6$vL|Q`s{*+vZ0r#HC{O8nD7yy9_ATe0YpRYUA%<eF*2DBY6im4QN$`vg+fX0|@!jmMqvB3MykJ;DO!AxkdPq(BBn1rf3I>5x_*utkkLbJ4eGr|j0<b66#q3cH0X==fbCS+u=R2MBt`<5WhyUB7m#5XyDBlH{b7!`tH4^pj1Nkd#ra57xT6J{Yoe{|=tnk!|90G=(!qC?9)f{}~nU18L{O6>@e=SIjBj#dU;uO!YUiWIx321X{rhqTkx!+dP5xqX$(@fP#Q!fE=gLO$bV)DB;BMm~jj|AB3My0z8ur1MDR7xH+^tbO7i$I^`g=4cBjz9sAqljuk?4_BX&ZR`A$)!C*!)|TdScAz7MhLGcoG*@hd=lU?y(?>z1eT?pb!7UW%kz>UqN63G@{*5<%6QG-U4YWnbM@vY6>Cq+tEz1N(-qFe%lqI93EWC(i-hH8e>7fqePg=k_DU>*|7Udj-e2%n`BVH*JSdkaw<^DH8_Me8$AjfZt)!%j^3<J&1)viHmLcR-_{RT}YNe$G&<@OkXg%@bdH&A^%c%0!WpSj#7v2&CIZ=+L}G_S8)s;;nfI^84!p!vFxHMGZMf~<JqsTps2))oZA9i8osqa93Sou2t;*xFrX);KK#RjN|B%5RV-CL)C8*oE5v@I^_IMssk1I~nnfB=AIDC_IUS-!u?K5<&RRO)+aLIm_#kqabJuK8|=5bS<VMCNb+eD|@)Ak(MkZrzKL}g#YZ4Pk}LhV8t%NH;56Np*sO}D3JQ<4>)sI%|3>vsMK|Ci?AWENGs`4$iOyn5u*q#F3Qg5oV~w&{+H=vk9tgsX`-OV0M(N~DD0r9zlXmNXvo<=3jj)aFYOq|4TW{qv52zw_%j+b(c~n&2b^m{I88@OBZQ!5!9><6Gz?Dl)s0a;qp}_KmSa)%8#Kw3$v{I>Q;!YDB3V?$00dV2y<DV+yTrL9lM16~Upo#g1x#;Wf*Q2`!HGZ3sm~mNLTm?IPy6XK(rAE3gRr7Dn6~HxiRpKu6}~yS1K0RKK6I9YNmX5H<ye@@C<{X{B~<CAk1WlwyvAZ49f)8O2qS{r%xZF?bZV?P4zG0o&9b&QLcO$0Ew$yrl)YXSUSO1sZaCp{Q>Crcp8e-Kpqj#Wet+r4!iZbsxD-5}pu*}#*TZlbAbVYIMDz-OQPI6Gbc`&p@_HOmS`aM8vpy2AB#9aqi9vpd190?5Yx8=4vx=os%u49Zj4v~?!?Nsvb5gUlqnNJ^zf_1j(~%hidx><5)|P~{Vr!>ijtn600?X^86J^-*7V%z|V}a=YXjHy?r4>0Tx?uJP^As7y8gdj>FzQb)V@T<JJqeL^HiM~eFP2u;;QTHQ+XB{HbNbo1!%O;U6snM$o@4r0zJCKFYs{`*Q)OF9_fJ7>j%9U=2z)yt04#GNSqkIM^Vo`Nw52gbD;20a!!D~juvnedhHg1>n3w2=ov}E+zl|J&X8A@f@<wC4GtV>xkJG>bktj%{Kuw;>ob}<y0fi5B=Kl+}>c_<F$3~VKv$q1ZC?)bBtZ!sM(&u~)<o67<OP}V`h?!dkbG}@LN@J?cXk7{eVqKVZktWEib-oYLa&%-<Q&mUkN_Ky4>Wx}NQhn1{z%m|=su|>D6>g!y-KpXV(9ZM_&o9LprzJ_h4|%>yFMwtsU(g;V5hc{pUjpMK#Hn}ad0_2C4FB$EVjY$j+-Rtg$3X?N`WK=LM1Sp?E~LV^Pv^j8Hag3lQ?{?Ig)c-n+M@WIxUvOejbt&@!Kx*v20U-XG@}{@nQipWyF62w$xrCBr`8UIT5-FbmBUFgU_5EUI@`?>iAGeBdB?i2d@DiB(>q#^GoG1;V^@H>{`fV|8eBU(-FpX3F{WNIzpZD9ha_$KEZ8{BW~y5BS4>FI2$h38yaU&e^`I~{Ev_?=*B@5d8S7H0%6SWGITUyl7(eo|Xk0%bE-VIuBywEVHp~ox(R}d*QS`Zo5>9e*Km(52n84`}oMLgG8O+4UFfx#${Ix4q=Ly`Y5WB_LyDJgm!*a9hFos-;Fe|<|+KvltFzp#zh6*Mu4)>tUPdYH%VIs8$kXI?dD`mto<+tp_ODMs?wiy_xtOHI*7JbucsD@756N{Ldj`ly))H8bUi@gFm4jc{&Vg`9L0JfJyt*{*OPv?KbXq?Ls9<%&e&U*tBX+2*hDdj#_u-v4Ddh};-v}>kUfoYH%b3A1=6#-b7G{-k~a~BJjP*>;2dvv)EO%ij7_7N^zYVn9`J-s2qilNHmb40J$?s9;TtOj6{cEMTXrLQY=r5S=GM>GtmVpDvq2on$Z@1tooE+(mpIrXyua4|y}8^yjwn)?b-F!Cd!0`|OQY~GVdD62gEfq<q2jYhmcZDm&uF9CTe#l7Nu17chzBvkGq2~6K6_h2VIuR3;~`W59X^!R?1#y=&c(ysq5^X14AmOe)D3opB%95Y5c_M>$2NvJOE$|zq{pFGth$%`6~@_mN~yAJw1J7SM3@qw8Io$2+`%B2!F7|fa-yOq&ss1Ia#(|iFxS#ZratS-&Pkyu1l{6=lj2?B*H6tcZ(0*$SF7L{keSwcpDQ-|(NE_C}W{xN<oDH0jd^^d{rTX=qeFRHK)>adOlrQc$FDjl9U#IV4gC5^zTjmGqtVvEF&e2gt0o(O*h5`K{ADbDTyrO)k7Ct75Il}qaHxVY%KU9*_=e}D3X4ZzUE4tNXus|{vxgGkuIk*A6rHi$tp`&rFd(ShnFRvVV{9Yb||cgf+ubIY9`i7Ta)d&w-Mg-769Yns2xezW1R6SNmcSgmfm@>E?Q!ha*Pz!uPP+-$+&-UksX$t^kPWF!1R7?d(rgG{&fy$TQ3;zX>c6?hBtYqg_i+kpZg!#d0fhKc5x&UHzklc1k9u?Z!w-nKtr!nVLrN7sr56?Yo-_LP!e83=V2lCfT?$ynb{gbIo<f}JcO2l^Tw0vq?mTJ$cWLPWE$8f~c&m%+Aod|#}+(fko-9*xm?h*X(N*g{hVkR%U2%$>4EX|Q!FON4-R_<A2C0@;01&bvKAp;%Pm+@x-CYBYnFiDgN>g?Ef8*lRcqDzv1++EI)IHLPWrbsVl%p+)jJY>O_Yt?&9mM(fw}53iKTMahAwXfC!ECkOBE0q8mbk6}m%JfkvL(%L3|a62Cbl3Z^}88*$2L*Yz_eq<IcElPt%8cd7gKH=MaJ+rVTT2RDIa#Kp6iEM<d!sa-;2_2{86w*S_nXP4zivS{5MSnG1o7L~|K`!wC+e>6qB<&@+!2P{#mjGsnEz&_EcmT2lXEPAH+GHi!m80vUsBcGK308U+MB!eC*VIOV+dMqVdfap*Wq8F&2}f<D7(fe0%F=FxKyAMvih$}2h0K$7VKtNrV9^sRbwlpB@u;@_#7&nuEthRM83Kt@p)Y~TbYI-%#&dA+Q(=z?XAli|Vv4bx?HwoC@V;?bEP-7IUEw5dxf5AQV{0OljWEUWn1?^CWh(Fr@48U#u`Bqn2})3@`85`kfn>UUglusIBoNxUT|<hd?~p+m0x4cBYCFM9jQK@>37ou((}2{K4$KAa3A4F-aG5ntj3RLdb=sW{djZ^tyc2U;OQUaM?ZvqBOb8_!UTJR!wlABBKq+!8ep%%nHprkO<h8WMW)B-Zg^?S&1BMcZNf*_N5SAoNsxQ%U!Ljt`qCe(dyq6d(a*Jw@SKQ{ed?pquV<@e&e{Fbh1F9klJTe54{1l1oP0agT^!p&7oH`A7H5ynP`!uw@Jwi@6$=Z+-IC2E{YsQiUXr)|+sQt|QT0BJ0au@)+5WPpXRm?O~?wYpE>xv!wQu1R~L|doLC4c}s34fdaQnR1m=G3SQ(fOO`uIb9X%BeuzY;&WhBJgITReqG0X>)Ru!X^As24Y5>Xu0Ifana`lkURdA!feBE|0jrpTy1_@LTXBU3T2#Il_eL9j_;zh+%Mi$S?8S^&m%O;iFcIdMu6jmCudMd(fWW11X!MlpEMtw?LG=?THRIxFl$R+Sf3ik^g;Djm4i!n2g#8mTcC~gc~GO8y}Nl{Jz$Z6-|0XtTfDgYq-j(5ya=STTvy(>ZC+9S&l4<{ut-u3A$aqlq_VXd{Wc=?*XoQK;p6C_t8Uuadn{CkIWC1;OtdtO*Kdn-bktNXJ&yeH8&~dp>4Zi$U!`mU%XKFY!Hg-1AZTCpCmA}%+cU)M$Mu=$VhxtU9TSzcQ6Y;)#58cx72-qQ53J2THyX)4Pns3{CtOmm0T>ora|ie(xY%wFUI*i5sJSDSsm2f91le9x-U)GmxMLwdr2%=zzzf{ri?-gN1EDM+jhIQc%`OjV<adNtoMch+GP_cZxvCD^aEYcnCX+p~@KnOS!Q+&CuL53Jx;HgKORz^l4(n82I74Zj8%%=>J4<Rlm=ZA|$r!pJ#Z|3CxS~1Z1vf|@l1^jy-?O$crqmpvn#iLdMMfPg8Kg1<!<^HH+FdMFpjp#uhH=P9P~wN+`RW6?ikpfP%cf^O^Iyneil}`Z1*jW5l+xgAu{q-dIU56I8m3WLxX+R>wX?TvLKJ6V6O~;NUncWMOc_oPL_b!LmCZ0<k`VM~FVLan2moELj?4Iy9Jl%1%RX2rPPVL&%#zb5*GpfxlN=&_^u5fp(hy+{b`9C>NjOBViwAXz@F!{}sA8=w)C<o2s0z;o?g2G;K;ur?SbC%ra$0pC@9=U7`N}t=pI??G?6Q!2#F$21<M@f0(S1xPD69*D+S!sPCw_@uQPyl)M!uz!982k|EuMbhrrvvz@T_Q(kfSWhup*Irf@zG1{=V);Rf+?TMMNR)c0&9oZHP|_l`d`SqjWAn=MzQYr<~6cM{aw^+Q%c#KsQM%giHKiG1}zew>)3+x%<N^2f?)}U>kGv)iuGL-}^?PwO*Ljk$2|c>$yKPHiha7i~$+=4SdrKC?Hq7=h*>q0q5juu@Hh5bRH#8H=S3!`Vf>POPQDP1(Q+sq)I+pt6LDI94;Zg3<5aVlFqx>QA4z5cmXux{LEWHqN|Z5ajXhM9~a7#`!Bz``Chm)J74TmO;A#9im7)O{>8_r=>Ez_J@(U0-qkdz(+;?!MA~U=r@@7vE+OO~yFqBK4VOSS<sBi6C))!e?0@ic5s=gPpSA1g;^&CbbAw1gC<_itt#yfm_2zlKWm+FpvP&Uu5{?(d`T%oTk#*^%Z(5RG@&~c@;Hg4)FFBC>gsLkk(xDN#2+Jd4QHg6xKBZiiP%e%dzG2F#dw=B?=?RaW?6>Mxs3vNPP-6~dnY-MO)dYZ~NgG7W8#aQ-KsFEL^-o1KhhpAYCII8<aTTX7MGXoEy+qEe6M}U9dVQ76$ztOVe=GP!{@_)|+wZlb!Zp1z1h||=ihjcT{od#1G=7k|)_IqpMO~6!_w4U}b1N4;J@52B0TYlq_%uc0A@|{4zxY9SP@wJ2yPRC~jM})uyrKxvFE#Ce_N#SpHp-qu!ibs82&gak_$ss-x>q@ZNf>nXQDlPhMmd&{1dSCGMiQVvWL!;(-*=2?9xsBk)?ruMIzH{Ed)Wq!6tCH+6!9CoX@GdunAdI!{y!{?lJZA;YPHB7lU2+#(AI)2!(Ce#fi8`brBe))XseL9A5#Wuw>^;{=z&CulK?f7ZFv07;;bY9^N~&OafXXCYQZstxxCyi6x<WOsuoy;+%KVG80?|Cd?S3-(~u^!*y;K1RUqR9u@)m{W;Q)v$nk-FKy~0(#mh1yD(<sl)TqZOe$qv7I8g+{d%HwQ8w3LP$_}N}ub)A8)o`Htsi6a*q{i%yR!&QD?Z_@0JI87FYOS0ID%`nA)}yO+YaRCH4$;i3BeDdw5wHg8dN)C*h9P*PsV)m!H*O-`-5x_xNg4#G5cReyqv%tRBu&jv1W(rc`QWwTHq6WC(j;mE_Dtz(F_|HMrrvLCf^cOYRb6sG8X2WG#@oh?mnTudYXy|I0BBH`aakawP-jh;-y)nJ30YvY{6PSZpb$ATAURIt#Ay8O+_Lsy1c2T>l@uVE_s~KJF9dJ6=gB}H8j3Z7arCDK3$d*x6-iy~VlXuOwbZxv;mW@u1`lN^WWy56vM8Sv&B2nXgtHHg%1BJQImJ6;d_+&ksy#N+Q}N!ve=nMK78kd@+CEKrNJ;)AI&WRt4m9VenvXkm&-^~tZ=Eo6iD3Y5_)p_fb!y%97X;s<WE`LRpfV+jzde21L68doI-=0$=ERFYPcYfcEM-XaQ^2B`#EiTL=4oZp6Fozo572+2@iDm}T9U>2xvK^Gh(RO-EQaoWGcJpAN}NgyZYGnoaJ(Y>k{nV%OS{}u4&)k)4JJ(w53dF%p2ff~3pthQ5Vl4_f4C5MS-n1y_@`Z7g-y~r%Ot{@2BJ0<t662M@O%$rvWaDH6UfER2{}AZmNH0~?eN{pxVUJ{uOCV0XS~}dL3wd=-H;P%8Cg2vph=Jj3=!|=2+kYqH<4p>R7Zv3*|$+Y3Aq)ToR`+DgOnzVww5NgL(f$Aja#;1nEdj&)ApVl?l7Gg7`r2j#R8^1&gn#4c@K=2{XsVCI{l`z2`06or|iR>f%?e?9)r)Vo{99z7LAaaSax~fV>iAVi*1pC%P|kk#DR9jqu)PnQojR%8I`NfdK}RTkH$R%eG59TtES0|GOsT{$kefcKICj-Hjgcr((3w`r{E|l4WXk=5c8h%?s!zfi|;vNu8MA42!N*R`1Ztv5!htiCbTg3yLCk9<tK+~u_G8o23*Q8$i0o(Bq|&D6;bDSh{0E-;AM@a&~;P@_>$`?pkR|?^R!DqTz@G`K(Ai{dZ2Eob9j@897;%SMLi&It%lad)CK^FA|a=Eull;ytuQCGYSnFUF7Npf3sv0*8r9Owuj-!$*&yk0u;*kmae+f_3tBQvJ>aq@1P<bKa#wN%DE)$ux&F4%YjTqmf>^4KoE{dLOd}-S2?Gb8nOokjFK1q3e#d4iu+TJCPcxs9l_MP7>=nG9xZsd{?taJMhq%QeTYoh<p)<(W<@ke8Fnj5++iB1c?+%6{6SQ4uM7ACifOJaEShdhmzUxWPp(n{nHRQ510eYVqzeJUy(5>T1{!C+*F)edTE-;7@p`S_#<hzhKs<zUbmA7bdNWF4?iMWW_1~a?;+l!SO%$&=%XOAUt>zjwE3!wrg8I(-ptF*Vej;k7NJZp4b6dNRxnWjW1f;qAQZbMzV0Zs^IAzjp%Ee@zyjI$1lPI!P3B1(F+4$lWqff=4rhc6kTVC8r`xG@gpRA5sEpdbY(QkMSN!LX5n@~XHh0g6bVtPCtT5I`#fEDyEK4h{>@b3_6xZ9mB?O|a(r@|&y|$`MS$PpIl>b23pVZ$oBT)box5bVDkwtH{;?Lvfr05Ref-db0j?GHw6=i!^Q+-Fib9n+XhTA#k%KVz*RWbZc!0p$^Dp@BJ~}HBsMVf+;aKafftU{u&Y{-x3T6b@51EX1~{quPT$ni9~rxM<?Pr#XEBDXieevV@qy>l-tiN@@&}2nr+uywlNbaQ+!~q(x7uzce6uz{UV9Jl$`xk-N^8;_3iqr*Z$3e)h{|h;NMU-SR!sZeDCendU5!nN*g7l%q8Eg5`_>czgI0(I&=PGg#bZw&s|j(GdGEt2^xds))Rq7oP0HtzT(Ui9Rl8^8PvJt0C?1pis5)&KP03XhR=$2NKJX(I3rtqP6FnSGNWx-7%B>f7<3nYs)ov%fq93$1*hf2gH_)30WG<4T=<H?_M7m-Cq^*&Nwr=<4UohS=l+ZlV!1tURqdlCO^J4)*_+*OPVJ$r%|TSfITj@wh3_D&c*l3iJTsJZ?Ab$D0f)2#2eo^!czOP`C;bQP2Dr!Q0E14aXq#x_4oqYnPQNN`*jA&h$iuMVN&9_x|9YtNXu+TG-n90F{Ry!-@Z8;guZ?6Q4E4<Sq``xzF>gxo;%!9*6mmuLVl!zaeVO>8PsGvLd_1WqavP{{?lpg<n8tn1<DDYmC+6i-xX!jIhT*xN9DjkD9QMs2j4;f3ce!($b$zgwQtHlR2gWhR;6>2@1JEwKMOPag>dZLv`%xMg!-{F=c2twJK?nyZR>j8o*Dt+1>P;G|!_qw+AG3Og3Un~_!iutqSQ=*Ds>kVB6P@&k{<eI00^HKeb71QG8*t49mqztki3HUJi@Q1|6Z`K(GlciE|CR7rUz&?J+WHi~%AZ+unK^J;vG9sx)e&Nv#lbnDZD100_$$GGNN>%}Q!lXIjV@mmKwAb1Vyn&sJn2Rg+>c-GBN>iayBC~;A4lf5jADinu1djz!yI&7JPLoNtmn^)uP?=*DP2V`Or}0&dPVaB*atf)Dq}Mh$t)D!iqMOoWfvT+F&n)LfZGiS$}B5~rVXl_KbsUbA=RRbw-t|(gz86QA<0E<goS~EZ`1@?hm_~sU~xQJh=yd##ltlir!FKi_YJo~NNm~hLEjQ5XcBX4q;WndxO&{E7vfGqO5U)a89a>2x~!H&-S54Oz=5!#z@^Slk4<jU*)cu@9(1Wi2{Sg3-7MRltlLY<?<mC-tNs=u*<e@>DXyU_^+JJLl*Myk)kQnv_l+OsLf;n=nlkYRXL#f3F`QbyCU(c%U3+Ui7rZLsSGrgi=3=M(<e6;a=OSdFKK5{0BTC>QTi}t3a!@WYQJg~*?Y!JX64gUt+$*vYZFk7Mnire&D8#Fi7O)Zb<z<cv#Mk4+V+9H&C&WUE!^`n>6?>9a(+m9JLI6Fe_e;&Q%8=vp_Oo>HFDbEDoBXklEnyt;ibX!0Fzy-4i=`TogPbt=-`JRLEq(162|DSUBR<zZK~%l0@4U0(_vR4N38|gMudRm>bxYjsQn4J+KI#P->E+&acQ`-VK{GXfX9SPkvOJ~IM`JLLSw&1PWGl~W13h8sg#w5p7U-y4crw}$iXh~3O7#owyPFUwf)<~+DUK<cZ&1a=nYdna`q3`nfUJ%FJ9fljY$=5gf2+NL-0X<WlN+xy#fYmxUasd9o=z+Qu4{!VaBF|wxZG3TIWmsN<OorX%+E8(B9xu_%nQi~4nt43=1p1L&;2;gPY1Yg>KAZnKzz{^&vr87TNcO>j_xzANV1A7{Eew<PMOfV=<S!wrY}e`&^&;nO*Yh`d)lqX7R$4WNLgSaw!*w-Eaehd;}Um~NyuHlaw9N13bqPnvT7_5s3U-!vpr<i@4xpQOON16aX?s1B`$~6TX&Z2mxWLv706GH;bV*nmypl44w6!2P>QP@d?$iwt8F57(_WRZD7hvp9#8ggg#Tcc)*rI)&uFur48&tHZn#{p4tXjjdIAQfr)rRB5_J*poOjk)iK4M?l_==?75FWNHN0@9hVgXn=B^TYETbR|JG7<{G()2G4+}WStsl4Bi;#oIxumShmVjR-e;V4*ss~Z0ltmrEX>v{SI9PS55@Xk$Wl^SR`M24#@hXZs174|!DHf7RY$pFpx{xhgN0S+4L*%a~h|S#>Zen}V1os}bfxqBa@I|vu0rf!4l@<le9%~@&_B?mapYY6BZ@Sci;4`4(Kt%v?<?zzsJV*$?gvD8%e+<yEY`lR^JzX+g(##d>4oS(7?C^`Tq5xDUr4wfw83XBkggHWIpS!^0kuziJvbH${$j+lh3t)Zh8v?7c1XwrdXyD+q7yHbH(3EkYyFv*`5o}^yw&8z@RGM+?<^1;2aATk(>Q5#2vL*!;M_w}5A<X$v;rLOr1W0K?!szGx0k6Vn85s0i)P3~G*N+}d1_1VUYKzR+s!L*KLnOY}1o&*T{5(~VJriuKlKs)0^Vt`n3Na`P%5=U?rQ}eVkm3?K_5X>$=qq)AgtRy-3Ne2ixl!457b3eBr1(pX9b&@qW-zRty;RQRV{99m*Gn%Tk?51ekxykeegKUs2=M{=^J>?zOMCh?qnk?=BraZ+{J#v5{6cDml#oh<WR^P#p>9Ds>n~zZkw#mmrw43RXQl)&s~4^*Dkt}ESa7YI?t~_yyZGwuRJM@;pIIlkn4to!A>RwZ&V&Yaj#-eo$sCPf@a+uli^Zp$!ZT<7OYey>_n<}A5E5kPv1n~cUcG{yUg9EVAtTYK@{P$NQr6w;`_BOXfVghQpkmyPh%*(SU*iIv5am3^Bc`BCoL-(LLv7YX^C*(7nA4+dYEzmDQTM3-PLxGeV#UHLF<Vt$>s+A~VLxMt!ND-b3)(_sScu*n!lvFtpw~TuGIOT6D6uV+E|nZSg<22bef{i;*LRQ2Y1D8ZK<0p<usbq7Ob~Jiwz(88c-Sf_Xzq(7+q{IJe(_+UA|XrJrQ9q?yGOtpehHe{sED%SA=h>0<GhRxPF)mviQwsx2wZJkqb(Lzjv@uHA*^x7=gVd}3LP5+<9;SDfmd?ig7jL0R1Sg+#~l|AS_8J&rWRf?eE5{@^B!PU6($!njocL|ed$CWUHbJvcu&HgngVleDcCXwqq6LU1SK)z4g<3);t^aU=&^DSLIL(+d@;NC2{FSc`1yjn=JqtLl8C%9FnG{BVidk^@t0J3bk@t94*0cu=73?&pukf?ah(wcBtZ+9_mIWMkV8K4xaQ#bXz1<>IcWq2?oU!(%J`#3<(d-xefm3z+8bQ{VWbuQ>0`!VP6K)9;RZR2ef?Sor?Dmwqy<7E^|iv^&uurqNU3vRadMB;u;m(BIvysNgoPYD9=*1FpbdL<$aDyRt+h57&{D@C(3dJG+DB+rPf8jd7z5LL@AY?TyTLQ6rya6qYHo8|NyB51AUeby3_vkl`USs70qcD2=LS+3!{s=3yitkKWeM|gb0W{PSCeJR^R&#gn122@1X5TeDZ@t!`0aTRqr^<t!=5j3X+xCKFV8gx%Xb6ccYRT(-2e6qf9}FB$A-S?R&O7LEyz{(`M08MkH>B&nJX^F;^im#`ySG!fgV_-FvT>#CDtS+?}7q%cF5hkzoN=sh7@l-%S11j51M%J45NMX9H!G7UC`^(;_>933Bm=)HTFI|0*m6lL0>O0@gT}>9O;<&n$yRSX+q0LESk*P0}Es*RN2WjPob)@@kRYU(cgG%BhyC3XGipmN0><<JV@?zI$DGSZK=P4&QX^Wqx)UKlXI@Hlcl=VQDc;QTq0M3f%q2DX&pG6NuKe7Z(q8p>ZFV3N3t-w)Y3uFr}qGMzzm+NfT-Yv-3s?$ORx%OX+}hWI>bx-dOWwW`GOlc_IGL<(hC`A@)~|tMHmIvmnHydr2E8zxx&?6c4-=DhUYDuoF&eMfI_Sqek64_Yqbk7Nv=p?)Za3|y9%Gpv_K-%xB1l}_5~Ou3G%xf)Xh5odd$+f(z+^s_D_ex#bOr9L+npfBav>+sQl6g($Y+!C8yTNI(ZEKvwyVi!?-G>9x)z;YOj}_ihE%tE96#GW8-`{Xl%(#Nz11E3lgLgMOJg~B9#Kw0_;G!Qh=voSOTSLVH+DI0<9$~v><3%+omYv0g{REaJ6x9>;LZ2=5D`<2$nU6&Dq>dL#*=PIR@gf%FV!&?({GoTQ+UB2KG0-LH;&;3DgJqe*Bn9$DkM-`vB&c>8gBtEDBp?R9jtwkXCDE!EY)yg$qlCFDE{PizyQx;0+AH*%jyS1hOiy3_2WqgG}+@@z8WlQ6k$6!*P}cF|`muWVw$wT}lNT*qt05CRXvaq%$WLk>quPh$<*!P$zkDW_LF53_>YQ<YD?Ss8pDUIOt0`?RG_KY|t$Zw7Odei8&4E%YGJ-xWQquF~XPnL+hBLVd|caw=Afl5(uPCApc;}-_c)t`M;zQzN#55r=u)snIDnftE76r5g=wrj(378u<Ox-?D1)?7!go0$tMsA($#Ks&F-t}<Qa`s)Tz8kWm(9)+69^AemQ7(zaF}9I*+Sv2QFU^_o&yIlP8G1`gez73}u~T_K2_9llOWUVSneLjYMgd0)D_u*e@|=yl0PH8)22<41)zK@w^eo-7Up~*&QcEZH@u!p_mMjXkfdbI1;?3vQ`T|hKG|2%jk^|nMLvt+%UQ@FgeE1r22Pu!c$PALReJlh!wk~l(>|EqAl$xnaJrMH!}<tgFKQ4o1J|Zeuz+xPl)md#hC6lUOjB|pA+}<?GmC7Vh!?Io)bhI<;Ns&*zZg(B5ZrO_=K()E@L-RC)+VL?emCESW8BrB&%_A*Fr?mVOUgvL<;dn`t>n4dJ$BI#0=|<_hJmn1Ht;v{U70Ac@n`MI-{jQ*==&n<(8qb_khvMe~=@-*F!9<4L&w<wVe;v#N*-GnDzjEtu)<iCe!5z9ug|mRNNNQq_q+eeB&fl$0M=;Bma&l4eOMT)dJySoN!T3cg9~l268%v<jUj<{zWpw>rC6x$Yt>w@aU1t8H-Fsl@{Z*+44-Du=XKNO|b+afwi@?h5@$4eMO$A#3z;n*Q?L-mH7?@)^`{!n!6Zeeovv0B%%q?0Y46sDjC40z>jnnXHp{7;c_%S=VSSE$1LVOe4d$>Gol<3piQUm*%NvYlA)ZQ@iQcA4_^vHztPWYU~Vw(FxGz1`PpqTcQRZHVBal)?2sf84yIjjaLDhdKa(hbS4ASih`S4122>EPAthD=Mst7rypxRd8Tr<^V_<{7e`kzinhNLj{r}e4uCnpaz&N^Gw68+!XvXC&3WR3<_>V?W|JjsfcA`==Vs0VcD}w=+`q%E7NdAIdnyxXViC4ma#Q{Q~{%Emk<=*bg8S4DElnwO@f9P!;4gJ9z<RD3`nCbv4l`w~clcN$v^FH{swARM{d2^&fzhhdXxnUAyEh^JxYTepBOM_8%ffieR!cJrNbMWc8JxXfu3V_XcCpqqmB0YvNlBs-%j3tZ0yuD40PvNx9JqgOYmo-Enbo3s=$sJa3A*7Yei=HTq)XF*Nxtaj@1UVz|e?H(Sfdq3rl3$~}KtIDV9?BT)CGunA5Brer{r7{<qrNT4`<}^=N>7m5*Br}wY>5<%N+ZmtT+7VD{pLE9HNCn^&d%+MbaK=9X?)t8J={JIG{Iz$ju3aehzI)UsiH+~U_1opU2WaN@{gtiqRM8;mqUb$!6hvn&lVB{L=BW@D6k>2aNA57W5b%Tv#e9BEVmQR{7bA)W9c1EO%Ry8o;lC?&I!bxYl}LNhgZFiwH(_OAE+6kznzZsw|i?tSgt<-7sfK)9rMc;EC*OOT>}DXFpwkZC<0IEA9HE&2t7@MNLrH3Rot7yNRN0NQV~i?_o~XV4Agzo7z@zgWtB&{B?K?|Dmw9d!All=p1A)A+@R%v2=#!;T3FCiOBJIFg60urW3>Z#H-YT3m1n6%S!_#SRa#X9(mQ%?P!&=WsxdgHkn6}<Kk`XO)c|~rykPxMBLa;h_8?KQg<Ol1y^RN{9BJ8EMUY$mb@@&1jLNt(ie|jHL}yO9pc`{C2p=ihy-G31ED{9Q-US?YR+C9b{k@-1PgHUPGKNcriH&VRMNDWBZ5El1MusvvxwfW=M^akIkXt(wl>&yjqS30>3^sTF#q6P6Fe4F+(luGqU+X}2{50rfk}*t|4w58U=veCVbZ)Ov_S2&Loc0@3jh13;Cz%~3Wu1wRN7^A)%l8NiA+xY@rq(|EFxW5)MmuX-6I=W;h@VOzj4@LL%H2pCXGo{@=PdYZwQbA{=xjPEm?d&30w)9;c5hH)2ZDF*^<p5ouDTqCK&^8%)2B1I3tznTYfVUt9HW5nP4X?u0$Mj=9e<F)%(AXFbs#R%E<~07adrTAWhwVOE~N{Zw}~Qsi9oyQ*ldUT9_)(eS9_g-J#QkVXj2KMy5q<f94J6Cq7idB98Z8dF^3TiT-=>=$lA#^irrw;EuBKfdmV1Z{<g*vmfpgMdKht;M@b=C>rw<4DSCy#jxLZ^jgRYDZwRD!KV#LE1PT{S7cyqOQN=3bYEYLV9zOC42#Q_ISTfR97wBj%=3mAVE+Klqkg#69JLdIN4^*lb{H<_Bb<uFs=C4(hJk|$Ou+`Tw9|Fp3IvN30l8~A+E#ozz+1U;U!__jJZ4OWl0>h~r&}qt2jqnue%AllkdaYI}B0iMM-LMz77klG!m|(<|PJSrNVC5kIASPR(l31Cqx}4ChF5QsNGuBAjeyOfgr9ZZ?Ten}PtusU$LAFkNOM01=$=98@;VR6n%qd51f!4$mOIhx)V$*(;G6WK8fQ^%X8XmJ3GLn?wF)3v2N?j+JPw3y0ya)~>VtoMQyLbvd^xy#+&%07q=NrI8E8d=uxXKXk9e-M^#vFB6&GILoj99i4-;KC-96Sk_h;m&k<RKmNLwNBK-;Vb|1<Fv<6lI>V^61d2Z3V#u(={cOgSptZFFN^K79kDs*N*rES&b0S+$~%^B#|i2o#l+Q*T)9~sjwq?lO)_h8%i9jgK$~GnQrr2fys#~nu5%!xf^u|ERKr!gRmG3K)8hfJS|MGejXVp|DYC1c8$+<FCv`<BkO1&kvBHRoL7@C))y##&?pgUUAL)F!uQ}cA%)j$xxU>FrWK7SB>(xX1g%*oS85;WFIEv!`_F3n>cF3xwERg6APcHIC@=%*+20;i&)<t_{vZIs>rF768HHVhQ2B4E`Z^ok%Ym_>W#ZOT4o33@)tG%0pD=&yj320w!!S<=o6$_9=rCWosNIuC7rXU$`N1X_n%Rn3Lv07XY0=j+kSYA$VQ5KBB;Cc#>G7LCRt__kfj}#~=}Ybua!?RhF}=%clE}j4@vz5?wqXNM1zbe2eyUUM8G!~dJq}}N5Q4eC=#V7GmYd6l-}2DQIgc;BvvuOyBS`wt-VX!}x5tiC7Ig$DqDETZ6tOaL5&-q|3htCqDkivDggSfh$>9_JY_qI2Pg%$61D$q>SnyR=^bLkEWp8cxZ@W7BJ%us68nlR`F-V^J?5-d%(v?;lE#3MEOD_3fcNK2mhp`+csM)}(pU+IAtsJCYRC+)uaz8qaB5rX>1RkfdrIMoza*GbAnfTpC_Dy{X?)(q~qe{`ulU9IjIpDvU*D2@Ma+Cf1tP3E78Zqp}m>eX#kk+i_E1*N7<V6djhMCDQ9%Aogsshu#O-T6|aK8My3O*JLT87!fz%8Hr8+m%!+O4us)0{PU92^8SMZIADM+l9&=R;sHS;<4}kt?2&gu6g=8wpxr$PO})7J|(h4&(|Y&EH4{F&U5yc}kK&{3pW*NS+KNKt3x9OfwLEhfe~zZpkbVZ0Mb@-&fc>>!lrb4E_MXgekwueXb|+D6SC*MUJ3uk6QC?rCsa-VTsfd41l_n=h-_z1E#t9sWccL6fX^+Mh55u#^*{*qhYKS2+Mf*lHmJQ$$)B$dxRS;?Bd7rsUE5XB7ri*Efpuiw0eAIa9Bim<v*177k1~kf+<+4p*Z)4E-pa?)b^?Ij=xZ-qo`-TxZ<z~(D#dl&vz}n^l%9*xOv;e8;YqyeH<>nfKy~f04=kL2DppM3uVEWQBMRQ2s!K9ZGTLL934V|h#LBjPQoPzUYQ7_J(hd}!W5#%ql*3%Lx2hM+trOIk<%cp7Z;2l9N%6mE6VI7jr#e7OvJc7=N8!s16W%hm!-65@++HP*N{5Xy0BSslR&}T>Jw~)E%L}9tDC}o0{sEYtx^nN4kK%qi&!y+7skIc$4PV!hQU$!Se}N|&k_I~WR<cJmHYJ~nkryl)@W~H5>q_*1yh(IkQ0%V(*&~RON#U`37lA#t2s@4Qa~?J_d$UaKtS{f!2&Ziw~KJ2XFEtBStl;2jtwg=g9e$A9{31zWi@2ocnEqsl7Q>EeI$V~z*CC3<k8J2<qRD_OC%WynFEqk%S7#<&H9NXo2+0(k}?oo^oZ?J;-GpUk~AF;Sacs23x-Ln^h{huM}jfJ$mPILjY$p@#$Q?txUvR9Ok4$-k*kV}dC>*x(No(BIj8G3|I)$?^*^}PCB6xoXG(W}W9(0Qw7&9I{SccL<Lf?II=xL6Ut#=3`JO&(%IRASST2-DR$xT~BK#ERj$4s{^(#r1Fpul>+AfMEL@6hfWK8PF>b3TxW?|t^pUJd8!%j$vqhy)&pK3enl<lqfzoXy)fbi3uE5^xg>u88lS8;vWrta$15NfjHBzeQwL<Fq5!7)$}`oX-Jzlz5SL9npqvaBEgQ>`8oo9f99H3lKGwp|;(kUAk^(YtuD0L6GNt3ju6(%tO&1O2MI75$L9ix<VkvTj~2+*3EHhFac&OF0STcl3$xN0-qaR(wy&9m~<oafO<$<Yb_cbPY`1yYVpIXne_Iap}kKCa=#t(Wx$A>68kAIa?KO@@S!DqG5)LY95-vBszntyP^VHiq@=f*q_7_wq60cfvYby125r1>|*Ii4;<&SzdEN~6FdY=odBbTq-KZv+AcfCpWd%8R7`OB5{=FH8qVDzU$gC*%30YSBW6!Y2C<>Wuc<WAgc)^lDiz%<)l|LtnS+|q{|DX%{cJFseLl_BQm*W$nJd@YG9hG0dq9FH(gRLU{aX<A4a;4M&U`%lkTVI?ENpNJ!f<zloH<@@E-0eoZa2Gx55ryJtkoq5iG<*3CN(wV8%-0LEqw+V9~T@Jkut`&8Bo2YL$2q<qsa);72V0TC#1o!7h)<-R44BU%u$9Bi&2I~)XVB^E`Kln=a*<ju4)@JNm)Lko20}z>Q)bLjnVooU;q=zd95Pzw8{-`7uR1ovt^0v*ajf36NU)|*PFAzwT%O=10jN-U|C#hwvMnB`^HWbvF;ccKv%4eCQlT|K|p(o_v5-u3e@ps4?k869{6$NejYc$DNq2=uy$tcgHx}QB5xZL(yOdNkqjTCluGvd313rx0+86k>ki}?N<90oj93~JyPpapu=fjU_;~tK-8gKrdGQR=+u4%yxY8**;y45LlCKU_@D*KqtQGg_=6<}ah}8~Hg#$sYv%r-|z)t{$J7Z^)<0#{00=vv?Ct#x67-mekqnLsN8%(19LnH;Rb3%pq?<X5`0B<7}ON<{6;MqU#wF3V|{~>_c-f7Nru-NYq(?{LR88!d`(pT@$ixVP11i;wm|KOYNMP}=c(k7gXeYmNXb;E`zhPe8KTuqH2uO4U{He#@?udM<bHqL)Xj9~i{8hhIa<n8&M6ClU#gg=JNri5q`;!f#tFS82(sr$+o;Q!?*xb|MD5N<jmW2B2$jc!PN31p;n`OiYd&~#5zC{6ocgg&=I-Grqe8Ko+4_tcVIC_eQ1mZAX~<3gIYoav4oXL#o+q}FvTAJXxokG>*ovlkAzsah;sWMpiGt-Bdw4QN^88LqL~^h4`=pb&H?&6F%PLnm&6LVTu4E%I4V!v9S$ae1yj@JYb((I+l$9y~&1dR52&NsQ;94oSs12{QO_Sb!wl-yW8rpvgb*<53KSZ*edbE#Zyf(?xWAC>0<L(}*4ELyP$5jUYm$e##EP6uI>iVD1@*@K8UUWWI7$)Gyc2LWt%~KE;a%j^{?9i)n~H(zcNJ)h!at6s&E<upNclA92KN?3ybQ`ang~mnvao!}O6QY46@#=JV}RA<Y4zq>H1oy}McPTe_-$JqEae<SKfCLq}nVW^f1p$KhGP(1=y)BZi|)N{=eXt0T;P|IJM*y{=jyQnS-rIO?>nAbnSQF05^QvNBR@M!jNzo;Il_D7vM6Q$c;cu8c*Dhefl>SuE6mZ$!O&+)5*sw&HQs_5TZUC=8Uak#mUm`2*kg{)8>Sd|Mv%eE}Na%tPS{;iIgXV_$B}*BN813`V%^x5+J2pfxrRb4c*vw;;Zy-n=`MEyNI;qRY-)A#I)WvB2#b><OBlG*2pGOCAB>4Za^5pLyf%%$D%@N#ftPUB;@L*akd9oE~}&Cu~2#;|<i)q9qQ)D%KGm27g4t>Szy}{~&>WYcIO(@c=KmIB%DLs`@KGhEP)8{uqWSprv&H0&n__4`;KMoK5E-$Vq#f$%c5d{Oq`cGms6m<9YWd6%NLO4a|Q5std|>I;ew9uzuy7wAtVHITJmmYt7CQO!Pw1GMXJpK|k=tFrTkz5zWF7-R|I@@F?*j%H;{Hg-+^P9_a<7I}|8|);IjEzf$<JU>Kp<2PrJ{hWurLkT^T7oZ8lgb}H(+)<$c%jDCpG0^U;brD6e01A^g7-bbw3ygUCwuO?LvroC?rA-=JGEj1Zt)y~H<QtuOf<x)JNaYMB*(X#d@U<gF(D5pLE(lO06sNhEJ(>)La9V35Y9}Wu<veEn_P>;j+m-uoPD3(4DfC8jCz%`<%Sav&Rm9EHi6VD`1#ipock(=-a%W$cWEN@eo^O=1)GdnS{&O_?Q$b*aP7K7{tCdZ!sdISyxCw4YCOzL0dUVA1-7vzrS)KgymvqF{uHVy_-EhrTZ#C9PTo8z}%DhvZR#fBGLSLBE%!P<4ty~ZF2ab+8p`e$Ck!%kxHX{_R*SFrz$<3d<OQ2S|rj|(MK-2lV<#iC1atv=^rh;6|Vk<}h`20C|=NYd{15j%={W{KNV#7p<{X0I7fR8vm=<YwR(<hXGzGf6gcVY~RAySbW#7d+TPGit~WAJg}|{3}cg_)xr>UC>Gh9W6u%RcLJK0?T!`SVBT8!~^QKwYLzwf-ZNTK;OyV3a!T2Phx?cou=V{_PayRn}9SBRmbcrBQ~LHXFp{!wI~nl>)sbO0v(^i49vklvjp)&Yk}S_XlI;uzi)WL_}&_xLPG~Z>&uSWYO>Q0mD**X6l`n?M4vfJ4vsm8ck5ljUvcf6Z&B|fDoOZki74^`;+7Pwjf^|~mDWO|<r(ldgXCf2Hr`ciy1a~ao#6d`y69Q)Z8(66I1yU<5c;UoO!z3<rywnE@8C24)M7@XNOttH3i8yj1R6lwVZCaXYlEs7A3S2r%Qb@t8j7;EqOS^{6|pvPbTxm4jH04%STsf3cvgGH-Qko6JJg)i?UD8sx7cU@Ukj9)2MZXUn8w(m@n(f=LipW%!^vb5r2l@rma+p%lpgyd(4MIrXHx!P$_xm*yCxviZ1lJ<t2g$~&umieYk$Su=X>Tp%$l&8xUNg*#rE^=p~au)8yYY7!9F!=LJFgMvnG9(4wF|e&SQ7wgs8K@Z|jO}ySVDw31YKh{|jyAXzP7oDO4pRem}G!XOZAxIW5Kj8CRK)*61m(f(!H()`{Ko0TldFzuTMl`csrKU{yH2G-2^FSljoZJiJ;cmEQ%5LqxP-ZocBHv19mM!m^In6fP-Qd;jqRVsO<8l(h(JsLxKY9gfL)O6Icc!~Y8uAMu(OqhcoaF&(jj<xcz8f`zf*&vvjJjYleU;FdBsA*5fBeV}&)UzeMk$Se_5nnnSGJ4O^+_MAoofiK{!?7PK)EaDTVne9V4pab0unfpC~8?2!)=do~ThFI3=MGiO$`FSGzm6*%MHBD`5<3o;zf>7~9!To1$GIXy<Lj6!3Luk|`ou6|>*fkAkFqlWoy?%4x9HYy5?#_F}nZ|}GC7D`NwV9n&96cp$bdH2Lrv?pY0%s3_8K4s;ps6iiT16oO+Q{GL1%=BLac>IMrFt^{beM-gvhof?xqBR(d4#8nwtJ$?B`Y02o33la_5-otircegs<1_tVCAybOX9F``TM1aq^g<oM&CiJ?uh_Kz?_`N?P_s+^2pUp{4Q>a58v<ZR)>2Mb)I%kV1oQQ0K2s&xSoYaBnG*HQUSXyCohkX5u>n!X%zOj(|LsUVu33~YkkAy0+KP!>!vi4O*;wzs*#*i+#qW>N~f4T57P33DI{n%hjjNu_h@w|Wl1(fY{L2`p94CT79cu;OTnRYZ8&r2l7OtKRcj+W5ivyqnaY$?eIESL6tV+xvRqj+zYcT;UcVk74IYsz;4e(};`s}kTLr+CF(f>di9Ia;1a|@}ldj~V#{sG~lyZLp{lih$+j@KOYE*Pa<a!~Z@h1HUC$k%hl@Qnp3`}bTPz_*Kdd38^=Q`&pm1URKEKikim21h7;XI*?kHPd}Er7o7`9M&kROZNjb_5xufPes#jx0IHn^@^O7aX}9*}Qs^s9^gHW50gXiHNb0jAhiJ*LwVgSVcA%qCeK8atl4dwJ=aq1*@pL8xp42r1{$Xq<8h*Xb|S$bF1Vf7)k6IaJ><ad{>rojAEu$ghn#Em;o+n4-t1f>IW{f$eRVkB|JZp-6_QUngSQgQ%S}H9PIUr{{1T+hWZt|yHI1t1{`K85(V1Jr?iy;x1Yaoa_~KA9CQyJYi+L+QG%g<pq;K{fXEDQ0Df`}@x`!)u$(y{$(sD1TnOR%Dfa;p77oK9hln(B$#-|OQd12&=?28}hBw3!NkxuOdX8R3t-BylQq6)xWa0j6Fy10410i;Wy!F)xvezS9e#fFLLXJS&*ae}|b+;VoT;B?X{_E$!P`W0V(6h7R{n#`)VOPC}PHrhqukr_W17)9;h6P4bzJl4j$*v0tR^~s<r`$tU^dZ|5eB@co!o|0W!Jg0g$ph|k1Eo=tALC=pREYae{-}_~^$f^5!bRUCwZ`i0$e_65v5^!s;4PN5AUYE-$Qr2wXP0VBPI?WXs-h;!s-8hikZb>!V%mTnaN~}=mctNnyW+@cWC_A<8Mnfq{8pIIwO!u7&nr~zi;N)3_5ivsu(&U+CF${a#n+aGsXB$6C*BPLE(FrjqT+I3${(+gyF<%BO3E$=9}WCtvDaDD`7jSeT46XJa8!OZMnx&7Obr+m<q-n~F^1kC?||GBi>UQBWu)O<F9bsL%{xr8oxl`}V{(pQw{zEov3d4woA8zdnd4IFe77)}ZiCAY;sjCVinAy2eKj<$i?D9uUqCU*auU*uzPIa^CExxeqCYqCb$d3}1+L}g8Yrrfp;|dYnZN#Hy)w<ZGXHk-!9Q4VA!wt$7Z?ELwMqV^pCxHbIG#Yo9vg{ie#Ad3A=U?^k?U8+G(=e6bE-w%TUjWcZ_h-F8qTr8ltEp+W$ix4pq&grleWvhKuqgh2n(Rf8FRj@agNcGO{v-oBO35FP2XQCjtB|})(hdaOerBCY!BnpUlu_cVfOY7p|E{LW0HW(`Z%J92nzFNacObek7I#(<*_PKkZdQwxQ5=?pUKbgni?X;GR3JXgqo>vX_z<8IT*+4Yd;Mm?|%JQ<0$H!R+0nD{HwQ$WAOs(4C**_jmYG^rsBY)V$1n#<9OLXK27vR7XqwL0HTa29e~>b>ta<i^UiMtu8!aEoS6jUmZr@eBrnN~3<h7T;{>q?g5a-CH|2Ks@e_07L3aUkuw?*twqTS+sFkKbHjS;Ve;-?lYqiM#aa2EWrTE^fe1aAGjV-=?yi?%#XD<5qep7rL*R7=p(RJ-fZ$*?a1Z72Y{-73u47byoLCB$yf{}mRlZ+9kuVMHixO1TA793~?y#pQEG6~2*&K-lHywYx*4t)j{W|9!WR~!z6`U_pys-U!gENm*5)jOjdnj9C0Jvt!>TBcnArz~COFbFSXLRo?*ol5sh8B%R*R~Pr}BDI;^KSc|T!ICedW+iIT-V~kXY0$?5DLqxbL~aXX6}tgcl`xh0tJD(G!Y>e)4Mm7RwE|zJ=E!O;0*6uj{<7RNLFzVX|Eih=y^e<7qFSu^;`PO9TAUlei0T{Dh%wN%d?Kh(ECKP?V2bOU_JyiAq$?l(RpR@@hE$YU*>S2Nc~`mA&BM-;WAD(n7*pMSB!P(TVlj&JRTS5WG?FJPIS9L={UJ|#8&aBc24twP?Oy`_P4Q4vljs6;uPhO?@Qp@xB)B!7>@s!&tzUn3%poS0=dLL|uYk&oZpvHG7SBT`=>SS~Z*UrTi*B%^WUOEibVrL#F3>AF_KFhFZEQqgOccsDSse@j%;u)uzqdFMUenGBywG@tcR-k~(OC7nL$I`<qk%gFjFrh31xkQt1<HB#X5XN@C;&V{ip$0v{{%+4D6mozCPt)0H%oP>{5Rk@eM_p(PUGwl#<OxJ8+Wl}@qRVBd<VszPvD7QCP|xu3YrB8(6ZPEYn*=&?QXeRRM;m4XKXiNZ8+l6Ly)BE8cxfvsSV&5x}&}0ou^sRxdGykD;LE5=?{|NPBdn+Wx~>$si=f0-o+rQINw;h<%o9Lo@W`X=AIKoVt|%U9Nq$c3{c}-tGN}~iNtSsQCJLSa2U&Hnw;*}JoOaYd!AW9n2-tfzZlXB6R5x?q&;LKjaI~k?cwjfs7chmUc4g`EA<sX`YD~I1EjN@5{@VlNP4gqNnNYM)hmJ7I?FUYypGX`!^xSI^h5mK4)VIG5jnS+Cf)`S`lGBOW4aw$p2`q^lh#QQU53)i5UNbv=;%PtOj&ralSCJOwsj?A`=Qhle8Yz7px!jdl}+NfYM~G8)6hw*`WNX{$&zcbJ-;AgIx%Iu6E+nE2|8%5{BDDm^Ks2!jSRa`*Q@gL(|0`gtF5Jzg2i7k?3^953><eJfxR+M{aO=zYskFSe5W|;QL`I%q8BD#EY4_+DE<Xh06TP6qquTYpD*=%-5NV3!qN!gDA8Hm$E*p2s9{z-ySOycPMYJH^|V0pY#k)%Jzy80_20-RuPV$U)XDajb)I3Vj5~AnvRb)JL@J$Pa%4;aH(HjjSzD<Tg`G$_K)WYfM)mevI7NV<I$+D-lc{0vmNFh`Um=U=OaxJ>xz;=W!JGMiw-G=`iALMook-EAfhfBbKALq3Z{%~$&{)~to8B=tcX@yN_;4A4r-!C6_>6i@1`tp(YvrdTVdQa+X;}nrz82-K%k0TsXaP9i3X_jk693<H^6!_;Qa;dNT}i)~jS&p--kVlcI1FpB*91cM&<q<Gzxo^m3@R{wPT;8G&;+0I{rAbg))?6@!V45pEKJ5H*dnIIgKsP!@Qb3T;G%~C<Bf-9k9X`KY}?>fI2T+3>BxbXsestrfO0WNDLWTss@DO#e_17)BefX4d0v?QOQNy(P{tkKrCF?%??<}!o8VAntg`N|JsZvk#xpph#NA*{eX}yyFm#oC4v7p=4hS2GN;e%!Tb^9#Ef;Q+!lTWtWCizj$2HL}1y|C(s%<VBrryEA#G9nkLolUY)H|eZ=vwN>>zZ&ShV22Y6|yR(9H1e5(DAFb6uUX!QK=GwF7xdcVtrFCUvqj6!fzgjhUl5Ef*>8U+Ya&VlZM+0u)7VglMupcJp}+=Sc6C&A8N&~<22;xgi9HU6#s01Pr(GqeUekSu(&gEp^7stqLdO6ixx={Rg~fa=<F4M&w%auT#O3b37Nctib;|9!i;`#GZ2j+(&`4pZ`6B=dW^dN3E{CxI!fqT#Ed>nd&?kbP)92IB!R6yaBmZ{m?F15l|U1>w)_3p`cMWuZDJLWncjyC{+(9Hq%Q{%P<p6FB+E$b9{CK0=KI49K7c1Hy6JR5nAAOk1uDfoUfE?iHL$@*^Xa8|R6%q4SRwYBWNhzK@>@>rNpo2s6K6Nhz8@d3ViQqoui}?`RknCs%I%NbIzWc%6C`2UoYDjx46&!vp;GeJauWs7m<Z^12?B^#>iIFaJ$s;2nCj5K-e`4mRIA6Dn0ZK&7jPq+R9FAk{?}xifIrRqof>WDp)c=OUV7S--M0On3uPK))y*3N4&Vj4b#b{XsF%BS2aWCOqq)NC<gOB4<G6#xVYi=J;()u&Ilwj?XYGGEfXkbt?z}<tlB<Rn*W9B-AePCB4bsNkmE6|y5;)ABbY{@_cVlktob>u5+|)bUBHGzPD$`ndKqU9+U-pvbVD!RN22V1qjZa~gT}ma9rutW@9;i(eY{JwQRr=6Pi-pG0Crv)C%d$v&X&^q1MtGoZ{_zjE{T{wy*0@<KjA*+x>CHi{N~nxPBg*D3TiVBQTaa{)z3jQez{MTtvsBWuBGG-9!qQC)fMItvF~v1UzreQ|sMg^>gk(G~YTd?REGlQ?fW2Dubqz_KX}V~FJxzf0gf=2V$867Dhb34y*k=OtR7CfCi;^3aHc^WUQ6S16d)mb=+rABL_`7V`_`VULmqY}NwT?PCH8{M)oZ%fa77y<ON~$55eP>O+?2>4yXuD|OCp4-5p$`+{p-Z&uHqnmO3-a+=ZUwtzw%Qrkfp&j+4~A4($L6aVU%Fa41gYq2XrzF_mAP+AwT0jka>Y@3SE0-1O{6sroRZcZ-4r;zJFvzx)5&1du()9whUp=nr=q}NGEZhZNP7ur!~JUqCzbWYA49N@ig3kXh(z-_<$+u1$Lss!@)*0*ILA?`CXh8?Zw_miU^(b%xt-Unf9Ey(cp;y88v1bZJGZ<yGGT-^UyiP)W94g{z;@TW#*A2_V7z*M$eOK~i|XwbR<b}MR`rQ3(|lj?kpz&$ocYoKC^d@tOAO939s`ao@Kyth{7xd{c`jTK6>{K*8&UzIcvvt-GGbf>P{F?nE;ei3BRUCs0p~zYU|A)^8r~2rmxz&kP_$i0ZhdcaP8g~fZaY5sh?^ZB$<~1il&Nt<If%qwS(3?JzK?RS$|3&Rx|;=P66seb&EN$r2%$-#bPMH90Hzl{8gNZI`~yhGv_?9dF953P$R@klOh}Ij01z-X05bqG0PoMM@SZ*XD?8F{^=}r&&BjJ(i>WTmptCYf!gSpEZqfEE6nS}tYUm2i_@l`aFN}yMX=wqC$G4EiCZmSSqTh8#Uy`Opxz9#sR+SN}-0~OO_uFxk^ZWYlP9H0Jl^qtJ<E+zmbq=VkrjE$UiHFM+bW6Q;PhLOfbAMO|>u{qtOVp}~*!O)b`7~M6>-leLuDiv_oMnpvgNQ>p5(#5L0f9mfK2m}JASdxyyf?2NBrt%*2^6VdKo}0l5)r0fRaI40CiAafTW`ASG1oJgW|}_^gQ2LR^=vxQI06J>S`dS2kP%`KN_%pUG|EC4gCdF$MF=5?5Q2yyh=>S@h=@@-BH5C9B?J_nT^yoZ`JKSaG%V{KHzDEk3etk{#X_-TPXf}cpl7`Dsw1}#+uf3aSikT-PrYtywW)o^6%58VHI{IW8e3?Zd4+PTmM2^w12D`5E4CmAxAH`wCXl(deaOiwNt9A4jpin+7m$=4U62hWkXBd3xt?fsf0pf0TV1gY1>rR2Kh-j5{t}$>))-DG{*(C@<iWX#z#jVP3iw)uYp%(&;x>O`ux9hl9mwOZ%=f{NIak@0bPVwjNXB?Bg2b6Qy>!m*ZYt$_nXx#2_kjn1Km#G(wdFbeLke>0il&u?C>ZCQJ`v>g3|=JQAYblKHWs3e;xbKkQ^*gX2?o|sW0J`QuCbIHq(BgkQALpaLB{*Cx+iqN&512yR-w6)Mu>pW^z#_P3a<|(yN@o05Jmy<K=qXqLM|Qe1V1qEjd+xVl2~?NR5OrN)vNX@vxI2)x3t9Eg=|@7UO18~947%`aG9T%1voD}<9iB{Ki)b`)9s(*Tu^|v86akvV(gedRpB4_CSNmbySX%|_wF(!!n6k%N-J#?V2UKUaQX|Sx&$WEl9zOUC=kpibqb-DEm-63rx33+@(6)aTnPqzcJLyg(_<e)dfA=Jt3vWU5q78gLD^o<;ifE>OYj2=Oe4Y{*r=WZ5TZUH3pOWipqn##9}X($%l?5??Sjo|MXHsfhR3K09{emnNruR;>j-Aw`>C|74u-TiqU7;h4Yw{{X86i9BpuZykyq_Ceia3M`Sy~cNO5X69M7Ykr2;mOES^^v)7!t_BX*mE>wMB;*jnOQ&N-<F^<Gq<Yzs!DQl#&*+^E)oqMk$0Ac!A6S>HTl#1`;WS!$3Y+-&5Q_^+}PR=&6h9a7MF0kn4_Tq09Iv<bjR!0UYc0Dsw`oOGNw=YA#+PE5$XM#tXiGnJ6qVP-3NgcF_MycRRhT;`L?`g7XgF*NR(aS?z4Hhn)!#iR76KaKDZGWY=Cijj<fl(<SebEuY3r{tOO<^wGC;PN+RiXQcb%b+R-NH(A`FM>-vF5ot_Bkp4`HI*ueI7@?!SXWueFWl3lG4I{PVckY2ye%(k)qVLaCBn>|4tqow?o<_IJ6;SqjJPXm50xKJw7Bg3;Jaiu+GBWiyZSiP2F@(kpJ=J^U5;C~Kmj~7P$#nZNeeSuauRofmR~^R0%veu$&C0+L(K0_urUm}5nZmTlzM*={9ziq-w!XLIN`sjPb5XAR7c_=pw1&oWSX@JVG2rWJPGwEpz3-Hcl}0O^u?jWD|ix#izmh?#Q}aAa0sw`Hky8M{_7Z!U;)qs<sTQB1My%Dvu#)f^x)&~5}EuXz&c8uCyq23DhLtrWNNrCvXph1uwxxLy@4M9`=l|i($qrC04P8gyx`7vwgmunl@JsA_yMNt@9S7g7br5sg&}zNV6l-`hakWWm@1&>UH^dG<TBVuhdDx3GJI9$m(D)J$fgM+CHL}}m9*S<TC3no-^vu4I}^8V_lO=d-Y>8z+erDJR}O1Z{K#pC&r4kDu<mIS5?0-KX<zpGNPH;Ml-rC!T9_^PhKCxEA7Kol)41uDk&bW=j<>4aR6)=zimuU$tZ=ZA7ihut7}36)j!)+D&B2=w-!uYepLz;iRlQH>wj+?9Wri#KU_(#;Va9@}v|wkj3meyV7Lu}zF~$i;<|t4Rqbl`9+pFU<`gI^wn~~&fs1DELksm0jK4d3tH4Myes#KOTcJVv-W1%z@fjG)JR4b7Tc%VgT+)w~bN0!ap%^NCrrqDBa<cD7gc#ztOQ!MnEKVW-kiUv2oyj}hoTPsq4tZ-%a)Uc2DdYpd9{RNNE571MGZvzj|sz@z6vKqi3WPJgOc{X;xs<1B|(Zau_^AsFIdBfb#hpf?*3RK!qd5QC*x61uOi!Wp}a>sV}Cldy88Av+0#!DjCq%$XMg@}@+O7F}fj2fId#(^8f6^>K=7RusaU&eDMlsV51bO?2(T<^M>U4`v*O2azo(X|_TffliZcdD%@gIasr4SDuOy_?fFsxhXtls~E*J#q&QRpc+Kq0GeYtOX;=N+6zza)WX*FV+soLScFV+)mC*7m{#XT;SrXEC4YB-uug^6FewiDOdPx`KTbD4Qww<=!v(FdZHN#1CX%lPHEiFn|)n<jLn$^m(ar)+}Z0>>{p?%{h-syi-MQ`kAji8=%_C=6@p<bss-}M{wtC<T99FsusDf~hVMv`J+E??aVHB}_+=wj?8rY<pg5vF--DgR-D8v?-#N~RWCrXcl@1Nju%ZK=Th`Tzmk;O>O_s;T;EFMDYO{H{<&AplLWGWW`pVKQp9N+<*qNO`uZg-bOOdV@jIr}d^Y$wU3F@XgO3YGp-Di!;6YMzKMv7?TW@}FS174$3H!j2iLIy6P=^}S07MY*<!0u}*BwJ8!)NhZW>j{)f%i-Uty*^$B=MrR^hkjl^+J%4br9*2T0^8tj|8;9<IlM}czb72j3m#Z?P*FDbD+$>}!cIzYsS*pLSEDql;cU?PEc~gxT9QJ#Blj-!Oh)+UN$D|42v)VYX+4zY96<(kID}W4kP^@*7sD;i6W+XuwB>qo3MAiR4Z3vk#z@Zkc60i)(C;{~U!feqg&_Y9P;>8@mJz&;mOx91v?eZ+nLt>Ut1-5yygu>9Mlt74t{$6I#2W$u;{tdkGbccFOYGJxvP;hV8``Um&t3i$24xd+IPl=T*e($1_!9o475$`I4yg*DaLxK>_y$RlKwSsI<?@A!<rZh&7r`_lFf^>^ID!Bwf!m{%HZl?m#2u@NveceDvrS_6WEjM0+!aAXC^Q|U7VPImSmiK8UUePf#vrQO8k?fK=6Y~8L}m(|pC7|F@Pzc=_rvjYOOl{wILHj0*L(P;3jhEB",512197),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",20421},{"Region",55701},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15795},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88441},{"Mix",23637},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",108891},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",43669},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758},{"RoomsData",11765},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R86"versionTag.Parent=hud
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
local function marcher(ch)
local group=workspace:FindFirstChild("MidtownPatrol")local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={group,ch}rp.FilterType=Enum.RaycastFilterType.Exclude
return function(dt)for _,m in ipairs(group:GetChildren())do local h,r=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart")if h and r and h.Health>0 then
local at,to=r.Position,h.WalkToPoint local d=Vector3.new(to.X-at.X,0,to.Z-at.Z)local way=math.min(d.Magnitude,h.WalkSpeed*dt)
if way>.02 then local dir=d.Unit local hit=workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=Vector3.new(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end end at+=dir*way end
local f=r:FindFirstChildOfClass("AlignOrientation")local look=f and f.Enabled and f.CFrame.LookVector or d.Magnitude>.2 and d.Unit or r.CFrame.LookVector
m:PivotTo(CFrame.lookAt(at,at+Vector3.new(look.X,0,look.Z)))end end end
end
guard("boutiques87",function() 
local V=Vector3.new local B,Ro=module("Boutique"),module("Rooms")local X=V(R.origin,0,0)local pr=H.profile[me]local f=invokes.BoutiqueNet
player:SetAttribute("Wanted",0)player:SetAttribute("InStore",false)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)
local t0=os.clock()while(B.texturesPending>0 or not B.wearSource()or not B.watchData("frost")or not B.watchData("marine_gold",true))and os.clock()-t0<120 do task.wait(.5)end
local miss={}for _,i in ipairs(B.ITEMS)do if not B.available(i)then miss[#miss+1]=i.id end end report("BOUTIQUES87 goods",#B.ITEMS,"ready after",math.floor(os.clock()-t0),"s, missing",#miss,table.concat(miss," "))
local own0,gear0,box0,cash0=table.clone(pr.owned),table.clone(pr.gear),pr.life.boutique,pr.cash local shot,pics=shooter()
for _,site in ipairs(R.salons)do local key=site.boutique
local m=workspace.NYDBoutiques:FindFirstChild("Boutique_"..key)assert(m,"no shop "..key)local function q_(n)local q=m:FindFirstChild(n.."Spot")return q and q:FindFirstChildOfClass("ProximityPrompt"),q end
local fr,rm=Ro.DATA["front_"..key],Ro.DATA["room_"..key]assert(fr and rm,"no data "..key)
local op=OverlapParams.new()op.FilterDescendantsInstances={m,player.Character}local seen={}for _,p in ipairs(workspace:GetPartBoundsInBox(site.front*CFrame.new(0,6.5,1.4),V(key=="palisade"and 25 or 110,11,4.6),op))do if p.Transparency<.95 and not p.Name:find("Boutique")then seen[p.Name..(p.Parent and "/"..p.Parent.Name or "")]=(seen[p.Name..(p.Parent and "/"..p.Parent.Name or "")]or 0)+1 end end
local list={}for k,n in pairs(seen)do list[#list+1]=k.." x"..n end report("BOUTIQUES87",key,"in the front:",table.concat(list,", "))
local out=Ro.mark("front_"..key,site.front,"out")local ch=onFoot(out.Position)live_(.6)
local enter,door=q_("BoutiqueDoor")assert((door.Position-ch.HumanoidRootPart.Position).Magnitude<13,"door too far "..(door.Position-ch.HumanoidRootPart.Position).Magnitude)assert(math.abs(ch.HumanoidRootPart.Position.Y-out.Position.Y)<2.5,"no floor at the door")
player:SetAttribute("Wanted",2)prompts[enter](me)assert(not player:GetAttribute("InStore"),"wanted people are let in")player:SetAttribute("Wanted",0)
prompts[enter](me)live_(.4)assert(player:GetAttribute("InStore")==true and player:GetAttribute("Room")==key and B.inside(player,site),"not in the room "..key)
ch=player.Character local at=ch.HumanoidRootPart.Position local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}rp.RespectCanCollide=true local floor=workspace:Raycast(at,V(0,-8,0),rp)assert(floor and floor.Distance<4,"no floor in "..key)
local o=OverlapParams.new()o.FilterDescendantsInstances={ch}o.RespectCanCollide=true for _,q in ipairs({V(0,3.2,9),V(5.2,3.2,-4.8),V(-5.2,3.2,-4.8),V(0,3.2,-5.6)})do local hits=workspace:GetPartBoundsInBox(site.room*CFrame.new(q),V(1.8,4.6,1.8),o)assert(#hits==0,"way blocked in "..key.." at "..tostring(q).." by "..(hits[1]and hits[1]:GetFullName()or ""))end
for _,d in ipairs({V(1,0,0),V(-1,0,0),V(0,0,1),V(0,0,-1)})do local w=workspace:Raycast((site.room*CFrame.new(0,5.4,-5.4)).Position,site.room:VectorToWorldSpace(d)*60,rp)assert(w and w.Distance<26,"hole in the wall of "..key)end
local clerk,t=nil,os.clock()while not clerk and os.clock()-t<30 do clerk=m:FindFirstChild("Продавец")task.wait(.2)end assert(clerk,"nobody behind the counter "..key)
local figs=0 t=os.clock()while figs<#(B.LOOKS[key]or{})and os.clock()-t<40 do figs=0 for _,w in ipairs(m:GetChildren())do if w.Name:find("^Lookbook_")then figs+=1 end end task.wait(.3)end assert(figs==#(B.LOOKS[key]or{}),"figures "..figs)
ch:PivotTo(site.room*CFrame.new(0,3.2,-5.4))live_(.3)local count,spent=0,0 pr.cash=2000000 player:SetAttribute("Cash",2000000)task.wait(.4)
local shopItems={}for _,i in ipairs(B.ITEMS)do if i.shop==key then shopItems[#shopItems+1]=i if i.gear then pr.owned[i.id]=nil if pr.gear[i.gear]==i.id then pr.gear[i.gear]=nil end else local s=B.state(pr)s.owned[i.id]=nil if s.equipped[i.slot]==i.id then s.equipped[i.slot]=nil end end end end
for _,vw in ipairs({V(844,390),V(390,844)})do VIEW=Vector2.new(vw.X,vw.Y)frames(2)prompts[(q_("BoutiqueCounter"))](me)task.wait(.4)frames(2)local ui=pg:FindFirstChild("NYDBoutique")assert(ui,"no catalogue "..key)shot(key.."_"..vw.X)G.boutique.close()frames(2)task.wait(.35)end
local C0=pr.cash for _,i in ipairs(shopItems)do task.wait(.25)local a,token=f(me,"buy",key,i.id)assert(a=="confirm"and token,"no question before paying "..i.id.." "..tostring(a))task.wait(.25)local b=f(me,"buy",key,i.id,token)assert(type(b)=="table"and B.has(pr,i)and B.worn(pr,i),"not bought "..i.id.." "..tostring(b))spent+=i.price count+=1
local c=player.Character if i.slot=="shirt"or i.slot=="pants"then local x=c:FindFirstChildOfClass(i.slot=="shirt"and "Shirt"or "Pants")assert(x and x[(i.slot=="shirt"and "Shirt"or "Pants").."Template"]=="rbxassetid://"..B.TEXTURES[i.id],"not on the body "..i.id)
elseif i.slot=="watch"then local w=c:FindFirstChild("NYDWristwatch")assert(w and w:GetAttribute("BoutiqueItem")==i.id,"no watch on the wrist "..i.id)local pic=false for _,q in ipairs(w:GetChildren())do if q:IsA("MeshPart")and q.TextureID=="rbxassetid://"..B.DIALS[i.id][1]then pic=true end end assert(pic,"dial of another watch "..i.id)
else local bag=c:FindFirstChild("NYDStyle")local n,base=0,c:FindFirstChild(i.slot=="chain"and "UpperTorso"or "Head")for _,q in ipairs(bag:GetChildren())do if(q.Position-base.Position).Magnitude<base.Size.Magnitude then n+=1 end end assert(n>=2,"nothing worn "..i.id.." "..n)end end
assert(C0-pr.cash==spent,"paid "..(C0-pr.cash).." for "..spent)report("BOUTIQUES87",key,"bought and worn",count,"for",spent,"figures",figs,"clerk",clerk:FindFirstChildOfClass("Shirt")and clerk:FindFirstChildOfClass("Shirt").ShirtTemplate or "own suit")
ch:PivotTo(site.room*CFrame.new(0,3.2,site.inner[3]/2-4))live_(.2)prompts[(q_("BoutiqueOut"))](me)live_(.5)assert(not player:GetAttribute("InStore"),"no way out")local p=player.Character.HumanoidRootPart.Position assert((p-out.Position).Magnitude<4,"left somewhere else")assert(#workspace:GetPartBoundsInBox(CFrame.new(p+V(0,.4,0)),V(1.6,4,1.6),o)==0,"stuck at the door of "..key)
end
assert(B.state(pr).equipped.shirt==nil and pr.gear.style1=="look_1_4"and B.dressed(pr,"shirt")=="look_1_4")B.put(pr,B.byID.relic_jacket,true)assert(pr.gear.style1==nil and B.dressed(pr,"shirt")=="relic_jacket"and pr.owned.look_1_4)
pr.owned,pr.gear,pr.life.boutique,pr.cash=own0,gear0,box0,cash0 player:SetAttribute("Cash",cash0)H.atelier.style(pr,player.Character,me)_G.DUMP=table.concat(pics,"\n")live_(1)report("BOUTIQUES87 PASS")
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
